// The IR linker: ports of llvm/lib/Linker/IRMover.cpp (TypeMapTy, IdentifiedStructTypeSet, IRLinker, IRMover),
// llvm/lib/Linker/LinkModules.cpp (ModuleLinker, Linker::linkInModule) and the half of
// llvm/lib/Transforms/Utils/ValueMapper.cpp the IRLinker uses (Mapper with a type remapper, materializers, two
// mapping contexts, the scheduled worklist, MDNodeMapper with RF_ReuseAndMutateDistinctMDs).
//
// Every module lives in the same global tables (DESIGN.md §2), so "moving" a module into the composite means:
// new prototypes are created in the destination module, function bodies are spliced over (blocks, arguments and
// the local symbol table change owner), and the mapper rewrites operands, types and metadata in place.
//
// Not ported (fail loudly): DelayedBBs (a blockaddress of a function whose body is not linked yet),
// remangleIntrinsicFunction for overloaded struct types, uniqued metadata cycles whose operands change
// (MDNodeMapper's placeholders), copyModuleAttrToFunctions (ARM/AArch64 module attributes), importing
// (IsPerformingImport), pseudo probes.
import std;
import os;
import ir;
import irutil;
import ipoutil;
import ipo_globals;
import ipo_args;
import instinfo;
import calls;
import dinfo;
import salvage;
import parser;
import printer;
import datalayout;
import inline_function;
import intrinsics;
import value_mapper;

fn lk_fail(what: const u8[:]) { fatal(str("llvm-link: ", what, " is not supported yet")); }

// Diagnostics go through LLVMLinkDiagnosticHandler: "error: " / "warning: " + message.
var lk_suppress_warnings = false;
var lk_error_text: u8[>..];
fn lk_warn(msg: const u8[:]) {
    if lk_suppress_warnings { return; }
    write_stderr(str("warning: ", msg, "\n"));
}
// stringErr / emitError: remembered; the caller reports it and stops
var lk_has_error = false;
fn lk_error(msg: const u8[:]) -> bool {
    if !lk_has_error { lk_error_text.clear(); lk_error_text.append(msg); }
    lk_has_error = true;
    return true;
}

// ---------------------------------------------------------------------------------------------
// The modules of one IRLinker run

var lk_dst: i32 = -1;           // the composite (IRMover::Composite)
var lk_src: i32 = -1;           // SrcM
var lk_comdat_mod: i32[>..];    // comdat id -> module whose ComdatSymTab holds it

fn lk_note_comdats(m: i32, from: i64) {
    while lk_comdat_mod.len < comdats.len { lk_comdat_mod.push(-1); }
    for c in from..comdats.len { if lk_comdat_mod[c] < 0 { lk_comdat_mod[c] = m; } }
}
// Module::getComdatSymbolTable().find(Name)
fn lk_find_comdat(m: i32, name: i32) -> i32 {
    for c in comdats.len { if c < lk_comdat_mod.len && lk_comdat_mod[c] == m && comdats[c].name == name { return c as i32; } }
    return -1;
}
// Module::getOrInsertComdat
fn lk_get_or_insert_comdat(m: i32, name: i32) -> i32 {
    let c = lk_find_comdat(m, name);
    if c >= 0 { return c; }
    let id = comdats.len as i32;
    comdats.push(Comdat { name: name, kind: 0 });
    lk_note_comdats(m, id as i64);
    return id;
}

fn lk_module_of(v: i32) -> i32 { globs[glob_of(v)].module }
// Module::getNamedValue
fn lk_named_value(m: i32, name: i32) -> i32 {
    if name < 0 { return -1; }
    let v = symtab_lookup(modules[m].symtab, name);
    if v < 0 || is_dead(v) { return -1; }
    return v;
}

// ---------------------------------------------------------------------------------------------
// IRMover::IdentifiedStructTypeSet (lives as long as the IRMover: every link into the composite)

var lk_opaque_set: bool[>..];        // type id -> in OpaqueStructTypes
var lk_nonopaque: i32[>..];          // NonOpaqueStructTypes (at most one type per body)
var lk_nonopaque_tab: i32[>..<];     // open addressing over lk_nonopaque by body hash

fn lk_body_hash_run(at: i32, n: i64, packed: bool) -> u32 {
    var h: u32 = if packed { 7 } else { 3 };
    for k in n { h = (h ^ (ints[at + k] as! u32)) * 16777619; }
    return h;
}
fn lk_is_opaque(t: i32) -> bool { types[t].kind == TK_STRUCT && (types[t].flags & TF_OPAQUE) != 0 }
fn lk_is_packed(t: i32) -> bool { (types[t].flags & TF_PACKED) != 0 }
fn lk_is_literal(t: i32) -> bool { types[t].kind == TK_STRUCT && (types[t].flags & TF_NAMED) == 0 }
fn lk_same_body(t: i32, at: i32, n: i64, packed: bool) -> bool {
    if lk_is_packed(t) != packed || types[t].cnt != n { return false; }
    for k in n { if ints[types[t].a + k] != ints[at + k] { return false; } }
    return true;
}
fn lk_nonopaque_rehash() {
    var cap: i64 = 64;
    while cap < (lk_nonopaque.len + 1) * 2 { cap *= 2; }
    lk_nonopaque_tab.clear();
    lk_nonopaque_tab.resize(cap, -1);
    for t, i in lk_nonopaque {
        var j = (lk_body_hash_run(types[t].a, types[t].cnt, lk_is_packed(t)) as i64) & (cap - 1);
        while lk_nonopaque_tab[j] >= 0 { j = (j + 1) & (cap - 1); }
        lk_nonopaque_tab[j] = i as i32;
    }
}
// findNonOpaque(ETypes, IsPacked): the elements are the run ints[at, at + n)
fn lk_find_nonopaque(at: i32, n: i64, packed: bool) -> i32 {
    if lk_nonopaque_tab.len == 0 { return -1; }
    let mask = lk_nonopaque_tab.len - 1;
    var j = (lk_body_hash_run(at, n, packed) as i64) & mask;
    loop {
        let e = lk_nonopaque_tab[j];
        if e < 0 { return -1; }
        let t = lk_nonopaque[e];
        if lk_same_body(t, at, n, packed) { return t; }
        j = (j + 1) & mask;
    }
}
fn lk_add_nonopaque(t: i32) {
    if lk_find_nonopaque(types[t].a, types[t].cnt, lk_is_packed(t)) >= 0 { return; }   // DenseSet keeps the first
    lk_nonopaque.push(t);
    if (lk_nonopaque.len + 1) * 2 > lk_nonopaque_tab.len { lk_nonopaque_rehash(); return; }
    let mask = lk_nonopaque_tab.len - 1;
    var j = (lk_body_hash_run(types[t].a, types[t].cnt, lk_is_packed(t)) as i64) & mask;
    while lk_nonopaque_tab[j] >= 0 { j = (j + 1) & mask; }
    lk_nonopaque_tab[j] = (lk_nonopaque.len - 1) as i32;
}
fn lk_add_opaque(t: i32) {
    while lk_opaque_set.len <= t { lk_opaque_set.push(false); }
    lk_opaque_set[t] = true;
}
fn lk_set_has_type(t: i32) -> bool {
    if lk_is_opaque(t) { return t < lk_opaque_set.len && lk_opaque_set[t]; }
    return lk_find_nonopaque(types[t].a, types[t].cnt, lk_is_packed(t)) == t;
}

// ---------------------------------------------------------------------------------------------
// TypeMapTy (one per IRLinker)

var lk_tm: i32[>..];             // source type -> mapped type; -1 = no entry, -2 = entry created but null
var lk_tm_touched: i32[>..<];

fn lk_tm_reset() {
    for t in lk_tm_touched { lk_tm[t] = -1; }
    lk_tm_touched.clear();
}
fn lk_tm_entry(t: i32) -> i32 { if t < lk_tm.len { lk_tm[t] } else { -1 } }
fn lk_tm_set(t: i32, v: i32) {
    while lk_tm.len <= t { lk_tm.push(-1); }
    if lk_tm[t] == -1 { lk_tm_touched.push(t); }
    lk_tm[t] = v;
}

// The contained types of a type (Type::getContainedType), in order
fn lk_ty_ncontained(t: i32) -> i64 {
    let k = types[t].kind;
    if k == TK_STRUCT { return types[t].cnt; }
    if k == TK_FUNC { return types[t].cnt; }      // return type, then parameters
    if k == TK_ARRAY || k == TK_FVEC || k == TK_SVEC { return 1; }
    if k == TK_TARGETEXT { return ty_target_ntypes(t); }
    return 0;
}
fn lk_ty_contained(t: i32, i: i64) -> i32 {
    let k = types[t].kind;
    if k == TK_STRUCT || k == TK_FUNC { return ints[types[t].a + i]; }
    if k == TK_TARGETEXT { return ty_target_type(t, i); }
    return types[t].a;
}

// TypeMapTy::recursivelyAddMappingIfTypesAreIsomorphic. As in LLVM 23, `MappedTypes[SrcTy]` creates a null entry
// that the final insert does not overwrite, so only identity mappings are recorded; an isomorphic named struct
// loses its name, and TypeMapTy::get later maps it by body.
recursive fn lk_tm_add_mapping(dst: i32, src: i32) -> bool {
    if types[dst].kind != types[src].kind { return false; }
    let e = lk_tm_entry(src);
    if e >= 0 { return e == dst; }
    if e == -1 { lk_tm_set(src, -2); }
    if dst == src { lk_tm_set(src, dst); return true; }
    let k = types[dst].kind;
    if k == TK_STRUCT && (lk_is_opaque(src) || lk_is_opaque(dst)) { return false; }
    if lk_ty_ncontained(src) != lk_ty_ncontained(dst) { return false; }
    if k == TK_INT || k == TK_BYTE { return false; }
    if k == TK_PTR { if types[dst].n != types[src].n { return false; } }
    else if k == TK_FUNC { if ty_fn_vararg(dst) != ty_fn_vararg(src) { return false; } }
    else if k == TK_STRUCT { if lk_is_literal(dst) != lk_is_literal(src) || lk_is_packed(dst) != lk_is_packed(src) { return false; } }
    else if k == TK_ARRAY || k == TK_FVEC || k == TK_SVEC { if types[dst].cnt != types[src].cnt { return false; } }
    else if k == TK_TARGETEXT { if dst != src { return false; } }
    for i in lk_ty_ncontained(src) {
        if !lk_tm_add_mapping(lk_ty_contained(dst, i), lk_ty_contained(src, i)) { return false; }
    }
    if k == TK_STRUCT && types[src].name >= 0 { ty_set_struct_name(src, ""); }
    return true;
}

var lk_tstack: i32[>..<];

// TypeMapTy::get
recursive fn lk_tm_get(t: i32) -> i32 {
    if t < 0 { return t; }
    let e = lk_tm_entry(t);
    if e >= 0 { return e; }
    let k = types[t].kind;
    let uniqued = k != TK_STRUCT || lk_is_literal(t);
    let n = lk_ty_ncontained(t);
    if n == 0 && uniqued { lk_tm_set(t, t); return t; }
    let mark = lk_tstack.len;
    var any_change = false;
    for i in n {
        let c = lk_ty_contained(t, i);
        let mc = lk_tm_get(c);
        lk_tstack.push(mc);
        if mc != c { any_change = true; }
    }
    if !any_change && uniqued { lk_tstack.resize(mark); lk_tm_set(t, t); return t; }
    var r: i32 = -1;
    if k == TK_ARRAY { r = ty_array(lk_tstack[mark], types[t].cnt); }
    else if k == TK_FVEC || k == TK_SVEC { r = ty_vector(lk_tstack[mark], types[t].cnt, k == TK_SVEC); }
    else if k == TK_FUNC {
        let at = ints_push_run(lk_tstack[mark..]);
        r = ty_func_run(at, n, ty_fn_vararg(t));
    } else if k == TK_STRUCT {
        let packed = lk_is_packed(t);
        if uniqued {
            let at = ints_push_run(lk_tstack[mark..]);
            r = ty_struct_run(at, n, packed);
        } else if lk_is_opaque(t) {
            lk_add_opaque(t);
            r = t;
        } else {
            let at = ints_push_run(lk_tstack[mark..]);
            let old = lk_find_nonopaque(at, n, packed);
            if old >= 0 {
                ty_set_struct_name(t, "");
                r = old;
            } else if !any_change {
                lk_add_nonopaque(t);
                r = t;
            } else {
                let d = ty_named_struct(-1);
                ty_set_body(d, at, n, packed);
                if types[t].name >= 0 {
                    var nm: u8[>..] = [];
                    nm.append(sbytes(types[t].name));
                    ty_set_struct_name(t, "");
                    ty_set_struct_name(d, nm);
                }
                lk_add_nonopaque(d);
                r = d;
            }
        }
    } else {
        lk_fail("remapping the contained types of a target extension type");
    }
    lk_tstack.resize(mark);
    lk_tm_set(t, r);
    return r;
}

// IRLinker::mapAttributeTypes / the attribute half of Mapper::remapInstruction: in every attribute set, the
// first type attribute (FirstTypeAttr..LastTypeAttr, i.e. in kind order) gets the mapped type
fn lk_map_aset_types(s: i32) -> i32 {
    if s == 0 { return s; }
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        let ak = attrs[a].kind as i64;
        if ak <= 0 || ATTR_CLASSES[ak] as i64 != ATTR_CLASS_TYPE || attrs[a].ty < 0 { continue; }
        let nt = lk_tm_get(attrs[a].ty);
        if nt == attrs[a].ty { return s; }
        var xs: i32[>..<] = [];
        for j in aset_n(s) { xs.push(if j == k { attr_type(ak, nt) } else { aset_attr(s, j) }); }
        return aset_get(xs);
    }
    return s;
}
fn lk_map_attr_types(l: i32) -> i32 {
    if l == 0 { return l; }
    var xs: i32[>..<] = [];
    var changed = false;
    for k in alists[l].n {
        let s = alist_runs[alists[l].at + k];
        let ns = lk_map_aset_types(s);
        if ns != s { changed = true; }
        xs.push(ns);
    }
    if !changed { return l; }
    return alist_get(xs);
}

// ---------------------------------------------------------------------------------------------
// Mapper (ValueMapper.cpp) as the IRLinker configures it: flags RF_ReuseAndMutateDistinctMDs |
// RF_IgnoreMissingLocals (+ RF_NullMapMissingGlobalValues once the bodies are linked), the TypeMapTy as type
// remapper, mapping context 0 = ValueMap + GlobalValueMaterializer, context 1 = IndirectSymbolValueMap +
// LocalValueMaterializer.

var lk_null_map_missing = false;   // RF_NullMapMissingGlobalValues
var lk_mcid: i64 = 0;              // CurrentMCID

// The two ValueToValueMapTys: value id -> mapped value (-1 = no entry). Per IRLinker (reset by touched lists).
var lk_vm0: i32[>..];
var lk_vm1: i32[>..];
var lk_vm_touched0: i32[>..<];
var lk_vm_touched1: i32[>..<];
// Their MD() maps: md id -> mapped md (-3 = no entry, -1 = mapped to null). Context 0's is SharedMDs, which
// outlives the IRLinker (IRMover::SharedMDs); context 1's is per IRLinker.
var lk_md0: i32[>..];
var lk_md1: i32[>..];
var lk_md_touched1: i32[>..<];

fn lk_vm_find(ctx: i64, v: i32) -> i32 {
    if ctx == 0 { return if v < lk_vm0.len { lk_vm0[v] } else { -1 }; }
    return if v < lk_vm1.len { lk_vm1[v] } else { -1 };
}
fn lk_vm_lookup(v: i32) -> i32 { lk_vm_find(lk_mcid, v) }
fn lk_vm_put(ctx: i64, v: i32, x: i32) {
    if ctx == 0 {
        while lk_vm0.len <= v { lk_vm0.push(-1); }
        if lk_vm0[v] < 0 { lk_vm_touched0.push(v); }
        lk_vm0[v] = x;
    } else {
        while lk_vm1.len <= v { lk_vm1.push(-1); }
        if lk_vm1[v] < 0 { lk_vm_touched1.push(v); }
        lk_vm1[v] = x;
    }
}
fn lk_vm_set(v: i32, x: i32) -> i32 { lk_vm_put(lk_mcid, v, x); return x; }
fn lk_md_find(m: i32) -> i32 {
    if lk_mcid == 0 { return if m < lk_md0.len { lk_md0[m] } else { -3 }; }
    return if m < lk_md1.len { lk_md1[m] } else { -3 };
}
// Mapper::mapToMetadata
fn lk_md_set(m: i32, x: i32) -> i32 {
    if lk_mcid == 0 {
        while lk_md0.len <= m { lk_md0.push(-3); }
        lk_md0[m] = x;
    } else {
        while lk_md1.len <= m { lk_md1.push(-3); }
        if lk_md1[m] == -3 { lk_md_touched1.push(m); }
        lk_md1[m] = x;
    }
    return x;
}
fn lk_maps_reset() {
    for v in lk_vm_touched0 { lk_vm0[v] = -1; }
    for v in lk_vm_touched1 { lk_vm1[v] = -1; }
    for m in lk_md_touched1 { lk_md1[m] = -3; }
    lk_vm_touched0.clear();
    lk_vm_touched1.clear();
    lk_md_touched1.clear();
}

// Worklist entries (WorklistEntry)
let LW_GLOBAL_INIT = 0;
let LW_APPENDING_VAR = 1;
let LW_ALIAS_OR_IFUNC = 2;
let LW_REMAP_FUNCTION = 3;
struct LkWork { kind: i32, mcid: i32, gv: i32, x: i32, old_ctor: bool, nnew: i32 }
var lk_work: LkWork[>..<];
var lk_appending_inits: i32[>..<];
var lk_vstack: i32[>..<];

fn lk_schedule_global_init(gv: i32, init: i32, mcid: i64) {
    lk_work.push(LkWork { kind: LW_GLOBAL_INIT, mcid: mcid as i32, gv: gv, x: init, old_ctor: false, nnew: 0 });
}
fn lk_schedule_appending(gv: i32, old_gv: i32, old_ctor: bool, members: const i32[:], mcid: i64) {
    lk_work.push(LkWork { kind: LW_APPENDING_VAR, mcid: mcid as i32, gv: gv, x: old_gv, old_ctor: old_ctor, nnew: members.len as i32 });
    for m in members { lk_appending_inits.push(m); }
}
fn lk_schedule_alias_or_ifunc(gv: i32, target: i32, mcid: i64) {
    lk_work.push(LkWork { kind: LW_ALIAS_OR_IFUNC, mcid: mcid as i32, gv: gv, x: target, old_ctor: false, nnew: 0 });
}
fn lk_schedule_remap_function(f: i32, mcid: i64) {
    lk_work.push(LkWork { kind: LW_REMAP_FUNCTION, mcid: mcid as i32, gv: f, x: -1, old_ctor: false, nnew: 0 });
}

// Mapper::mapValue (-1 = nullptr)
recursive fn lk_map_value(v: i32) -> i32 {
    if v < 0 { return -1; }
    let found = lk_vm_lookup(v);
    if found >= 0 { return found; }
    // both mapping contexts have a materializer
    let nv = lk_materialize(v, lk_mcid == 1);
    if nv >= 0 { return lk_vm_set(v, nv); }
    let k = vals[v].kind;
    if k <= VK_GVAR {
        if lk_null_map_missing { return -1; }
        return lk_vm_set(v, v);
    }
    if k == VK_INLINEASM {
        let fty = vals[v].ty;
        let nty = lk_tm_get(fty);
        var r = v;
        if nty != fty {
            let a = asms[vals[v].sub];
            r = get_inline_asm(nty, a.asm_, a.cons, a.side != 0, a.align != 0, a.dialect != 0, a.unwind != 0);
        }
        return lk_vm_set(v, r);
    }
    if k == VK_MDVAL {
        let md = vals[v].sub;
        if mds[md].kind == MK_VALUE && !is_constant(mds[md].extra) {
            // LocalAsMetadata: look through to the local value
            let lv = lk_map_value(mds[md].extra);
            if lv >= 0 {
                if lv == mds[md].extra { return v; }
                return get_md_as_value(md_value(lv));
            }
            return -1;   // RF_IgnoreMissingLocals
        }
        if mds[md].kind == MK_DIARGLIST {
            let mark = lk_vstack.len;
            for j in mds[md].nops as i64 {
                let vam = md_op(md, j);
                let x = mds[vam].extra;
                let lv = lk_map_value(x);
                if lv >= 0 { lk_vstack.push(if lv == x { vam } else { md_value(lv) }); }
                else if !is_constant(x) { lk_vstack.push(vam); }
                else { lk_vstack.push(md_value(c_poison(vals[x].ty))); }
            }
            let nmd = md_get(MK_DIARGLIST, -1, lk_vstack[mark..], false);
            lk_vstack.resize(mark);
            return get_md_as_value(nmd);
        }
        let mm = lk_map_metadata(md);
        if mm == md { return lk_vm_set(v, v); }
        return lk_vm_set(v, get_md_as_value(mm));
    }
    if !is_constant(v) { return -1; }
    if k == VK_BLOCKADDR { return lk_map_block_address(v); }
    if k == VK_DSOLOCAL || k == VK_NOCFI {
        let g = lk_map_value(op(v, 0));
        if g >= 0 && vals[g].kind <= VK_GVAR {
            return lk_vm_set(v, cst_get(k, vals[v].ty, csts[vals[v].sub], [g]));
        }
        if k == VK_NOCFI { fatal("internal: llvm-link: no_cfi of a non-global"); }
        lk_fail("dso_local_equivalent of a global mapped to a constant expression");
    }
    // any other constant: identity unless an operand or the type maps elsewhere
    let n = nops(v);
    var opno: i64 = 0;
    var mapped: i32 = -1;
    while opno < n {
        let o = op(v, opno);
        mapped = lk_map_value(o);
        if mapped < 0 { return -1; }
        if mapped != o { break; }
        opno++;
    }
    let ty = vals[v].ty as i32;
    let nty = lk_tm_get(ty);
    if opno == n && nty == ty { return lk_vm_set(v, v); }
    let mark = lk_vstack.len;
    for j in opno { lk_vstack.push(op(v, j)); }
    if opno != n {
        lk_vstack.push(mapped);
        for j in (opno + 1)..n {
            let m2 = lk_map_value(op(v, j));
            if m2 < 0 { lk_vstack.resize(mark); return -1; }
            lk_vstack.push(m2);
        }
    }
    var r: i32 = -1;
    if k == VK_CEXPR {
        var cs = csts[vals[v].sub];
        if cs.op as i64 == OP_GEP { cs.ty2 = lk_tm_get(cs.ty2); }
        r = cst_get(VK_CEXPR, nty, cs, lk_vstack[mark..]);
    } else if k == VK_CARRAY || k == VK_CSTRUCT || k == VK_CVECTOR || k == VK_CDARRAY || k == VK_CDVECTOR {
        r = c_aggregate(nty, lk_vstack[mark..]);
    } else if k == VK_PTRAUTH {
        r = cst_get(VK_PTRAUTH, nty, csts[vals[v].sub], lk_vstack[mark..]);
    } else if k == VK_POISON { r = c_poison(nty); }
    else if k == VK_UNDEF { r = c_undef(nty); }
    else if k == VK_AGGZERO || k == VK_CTARGETNONE || k == VK_CNULL { r = c_null(nty); }
    else { lk_fail("remapping the type of this constant kind"); }
    lk_vstack.resize(mark);
    return lk_vm_set(v, r);
}

// Mapper::mapBlockAddress
recursive fn lk_map_block_address(ba: i32) -> i32 {
    let f = lk_map_value(op(ba, 0));
    if f < 0 || vals[f].kind != VK_FUNC { fatal("internal: llvm-link: blockaddress of a function mapped to a non-function"); }
    if func_is_decl(f) { lk_fail("a blockaddress of a function whose body is not linked yet (DelayedBBs)"); }
    let bb = op(ba, 1);
    var nbb = lk_map_value(bb);
    if nbb < 0 { nbb = bb; }
    let r = cst_get(VK_BLOCKADDR, vals[ba].ty, cst_none(), [f, nbb]);
    return lk_vm_set(ba, r);
}

// wrapConstantAsMetadata
fn lk_wrap_cam(cmd: i32, mapped: i32) -> i32 {
    if mds[cmd].extra == mapped { return cmd; }
    if mapped >= 0 { return md_value(mapped); }
    return -1;
}

// Mapper::mapSimpleMetadata: -3 = "not simple" (an MDNode to map), otherwise the result (-1 = null)
recursive fn lk_map_simple_md(m: i32) -> i32 {
    let e = lk_md_find(m);
    if e != -3 { return e; }
    let k = mds[m].kind as i64;
    if k == MK_STRING || k == MK_INTLIT { return m; }
    if k == MK_VALUE {
        // ConstantAsMetadata (not memoized)
        return lk_wrap_cam(m, lk_map_value(mds[m].extra));
    }
    if k == MK_TEMP { fatal("internal: llvm-link: mapping a temporary metadata node"); }
    return -3;
}

// Mapper::mapMetadata
recursive fn lk_map_metadata(m: i32) -> i32 {
    if m < 0 { return -1; }
    let s = lk_map_simple_md(m);
    if s != -3 { return s; }
    return lk_mdn_map(m);
}

// ---------------------------------------------------------------------------------------------
// MDNodeMapper

// The metadata operands of a node, as (field index) list in MDNode operand order
fn lk_md_op_fields(m: i32, out: i32[>..<]&) {
    let k = mds[m].kind as i64;
    if k == MK_DIEXPR { return; }
    if k == MK_DI {
        let kind = di_kind(m);
        let spec = DIK_OPORDER[kind];
        if spec.len == 0 { return; }
        each_split(spec, ',') { out.push(di_field_index(kind, it) as i32); };
        return;
    }
    for j in mds[m].nops { out.push(j as i32); }
}

var lk_distinct_wl: i32[>..<];     // DistinctWorklist
// UniquedGraph: per node in the current POT: changed flag and POT id
var lk_ug_id: i32[>..];            // md id -> POT index (-1 = not in G)
var lk_ug_changed: bool[>..];
var lk_ug_pot: i32[>..<];
var lk_ug_members: i32[>..<];      // every node with lk_ug_id set (to reset)
struct LkPotEnt { n: i32, at: i32, nf: i32, opi: i32, changed: bool }
var lk_pot_wl: LkPotEnt[>..<];
var lk_fields: i32[>..<];          // operand field lists of the POT worklist entries

fn lk_ug_has(m: i32) -> bool { m < lk_ug_id.len && lk_ug_id[m] != -1 }
fn lk_ug_add(m: i32) {
    while lk_ug_id.len <= m { lk_ug_id.push(-1); lk_ug_changed.push(false); }
    lk_ug_id[m] = -2;    // in Info, not yet in the POT
    lk_ug_changed[m] = false;
    lk_ug_members.push(m);
}

// MDNodeMapper::tryToMapOperand: -3 = an unmapped uniqued node
recursive fn lk_try_map_operand(o: i32) -> i32 {
    if o < 0 { return -1; }
    let s = lk_map_simple_md(o);
    if s != -3 { return s; }
    if mds[o].distinct != 0 { return lk_map_distinct(o); }
    return -3;
}

// MDNodeMapper::mapDistinctNode with RF_ReuseAndMutateDistinctMDs: mapped to itself, operands remapped later
fn lk_map_distinct(n: i32) -> i32 {
    lk_md_set(n, n);
    lk_distinct_wl.push(n);
    return n;
}

// MDNodeMapper::getMappedOp: -3 = none
fn lk_get_mapped_op(o: i32) -> i32 {
    if o < 0 { return -1; }
    let e = lk_md_find(o);
    if e != -3 { return e; }
    let k = mds[o].kind as i64;
    if k == MK_STRING || k == MK_INTLIT { return o; }
    if k == MK_VALUE { return lk_wrap_cam(o, lk_vm_lookup(mds[o].extra)); }
    return -3;
}

// MDNodeMapper::createPOT (+ visitOperands)
recursive fn lk_create_pot(first: i32) -> bool {
    var any = false;
    lk_ug_add(first);
    lk_pot_push(first);
    while lk_pot_wl.len > 0 {
        let top = lk_pot_wl.len - 1;
        var pushed = false;
        while lk_pot_wl[top].opi < lk_pot_wl[top].nf {
            let fi = lk_fields[lk_pot_wl[top].at + lk_pot_wl[top].opi];
            lk_pot_wl[top].opi += 1;
            let o = md_op(lk_pot_wl[top].n, fi as i64);
            let mo = lk_try_map_operand(o);
            if mo != -3 {
                if mo != o { lk_pot_wl[top].changed = true; }
                continue;
            }
            if !lk_ug_has(o) {
                lk_ug_add(o);
                lk_pot_push(o);
                pushed = true;
                break;
            }
        }
        if pushed { continue; }
        let e = lk_pot_wl[top];
        lk_ug_changed[e.n] = e.changed;
        if e.changed { any = true; }
        lk_ug_id[e.n] = lk_ug_pot.len as i32;
        lk_ug_pot.push(e.n);
        lk_fields.resize(e.at);
        lk_pot_wl.resize(top);
    }
    return any;
}
fn lk_pot_push(n: i32) {
    let at = lk_fields.len as i32;
    lk_md_op_fields(n, lk_fields);
    lk_pot_wl.push(LkPotEnt { n: n, at: at, nf: (lk_fields.len as i32) - at, opi: 0, changed: false });
}

// UniquedGraph::propagateChanges
fn lk_propagate_changes() {
    var fl: i32[>..<] = [];
    loop {
        var any = false;
        for n in lk_ug_pot {
            if lk_ug_changed[n] { continue; }
            fl.clear();
            lk_md_op_fields(n, fl);
            var hit = false;
            for fi in fl {
                let o = md_op(n, fi as i64);
                if o >= 0 && lk_ug_has(o) && lk_ug_changed[o] { hit = true; break; }
            }
            if !hit { continue; }
            lk_ug_changed[n] = true;
            any = true;
        }
        if !any { break; }
    }
}

// MDNodeMapper::mapNodesInPOT
fn lk_map_nodes_in_pot() {
    var fl: i32[>..<] = [];
    var nops: i32[>..<] = [];
    for n in lk_ug_pot {
        if !lk_ug_changed[n] { lk_md_set(n, n); continue; }
        // clone the uniqued node and remap the operands
        nops.clear();
        for j in mds[n].nops { nops.push(md_op(n, j as i64)); }
        fl.clear();
        lk_md_op_fields(n, fl);
        for fi in fl {
            let o = nops[fi];
            let mo = lk_get_mapped_op(o);
            if mo == -3 {
                // a forward reference into the graph: a uniquing cycle
                lk_fail("uniqued metadata cycles whose operands change (MDNodeMapper placeholders)");
            }
            nops[fi] = mo;
        }
        let nn = md_get(mds[n].kind as i64, mds[n].extra, nops, false);
        lk_md_set(n, nn);
    }
}

// MDNodeMapper::mapTopLevelUniquedNode
recursive fn lk_map_top_uniqued(first: i32) -> i32 {
    let saved_pot = lk_ug_pot.len;
    if saved_pot != 0 { fatal("internal: llvm-link: nested uniqued graphs"); }
    var r = first;
    if !lk_create_pot(first) {
        for n in lk_ug_pot { lk_md_set(n, n); }
    } else {
        lk_propagate_changes();
        lk_map_nodes_in_pot();
        r = lk_get_mapped_op(first);
    }
    for m in lk_ug_members { lk_ug_id[m] = -1; }
    lk_ug_members.clear();
    lk_ug_pot.clear();
    return r;
}

// MDNodeMapper::map
recursive fn lk_mdn_map(n: i32) -> i32 {
    if lk_distinct_wl.len != 0 { fatal("internal: llvm-link: MDNodeMapper::map is not recursive"); }
    let r = if mds[n].distinct == 0 { lk_map_top_uniqued(n) } else { lk_map_distinct(n) };
    while lk_distinct_wl.len > 0 {
        let d = lk_distinct_wl[lk_distinct_wl.len - 1];
        lk_distinct_wl.resize(lk_distinct_wl.len - 1);
        let mark = lk_fields.len;
        lk_md_op_fields(d, lk_fields);
        let end = lk_fields.len;
        for q in mark..end {
            let fi = lk_fields[q];
            let o = md_op(d, fi as i64);
            var mo = lk_try_map_operand(o);
            if mo == -3 { mo = lk_map_top_uniqued(o); }
            if mo != o { lk_md_replace_operand(d, fi as i64, mo); }
        }
        lk_fields.resize(mark);
    }
    return r;
}

// MDNode::replaceOperandWith on a distinct node
fn lk_md_replace_operand(n: i32, k: i64, nw: i32) {
    md_ops[mds[n].ops + k] = nw;
}

// ---------------------------------------------------------------------------------------------
// Mapper: instructions, functions, globals, the worklist

// Mapper::remapDbgRecord (RF_IgnoreMissingLocals)
recursive fn lk_remap_dbg_record(r: i32) {
    if dbgrecs[r].dl >= 0 { dbgrecs[r].dl = lk_map_metadata(dbgrecs[r].dl); }
    let kind = dbgrecs[r].kind as i64;
    if kind == DR_LABEL {
        dbgrecs[r].dvar = lk_map_metadata(dbgrecs[r].dvar);
        return;
    }
    dbgrecs[r].dvar = lk_map_metadata(dbgrecs[r].dvar);
    if kind == DR_ASSIGN { lk_fail("remapping #dbg_assign records"); }
    let mark = lk_vstack.len;
    dbg_location_ops(r, lk_vstack);
    let n = lk_vstack.len - mark;
    var same = true;
    for j in n {
        let v = lk_vstack[mark + j];
        let nv = lk_map_value(v);
        lk_vstack.push(nv);
        if nv != v { same = false; }
    }
    if !same {
        for j in n {
            let nv = lk_vstack[mark + n + j];
            if nv >= 0 { dbg_replace_location_op_idx(r, j, nv); }
        }
    }
    lk_vstack.resize(mark);
}

// Mapper::remapInstruction
recursive fn lk_remap_instruction(i: i32) {
    for k in nops(i) {
        let o = op(i, k);
        if o < 0 { continue; }
        let nv = lk_map_value(o);
        if nv >= 0 && nv != o { set_op(i, k, nv); }
    }
    if is_callbase(i) {
        if inst_get_md(i, MDK_CALLEE_TYPE) >= 0 && called_operand_is_direct(i) { inst_set_md(i, MDK_CALLEE_TYPE, -1); }
    }
    if iop(i) == OP_PHI {
        for k in nops(i) {
            let nb = lk_map_value(phi_block(i, k));
            if nb >= 0 { phi_set_block(i, k, nb); }
        }
    }
    // attached metadata (getAllMetadata order: !dbg first, then by kind)
    let ii = inst_of(i);
    let nmd = insts[ii].nmd;
    for k in nmd {
        let kind = md_att[insts[ii].md + 2 * k];
        let old = md_att[insts[ii].md + 2 * k + 1];
        let nw = lk_map_metadata(old);
        if nw != old { inst_set_md(i, kind, nw); }
    }
    // the type remapper
    let opc = iop(i);
    if is_call_base_op(opc) {
        insts[ii].ty2 = lk_tm_get(insts[ii].ty2);
        insts[ii].attrs = lk_map_attr_types(insts[ii].attrs);
        vals[i].ty = lk_tm_get(vals[i].ty) as TyId;
        return;
    }
    if opc == OP_ALLOCA || opc == OP_GEP { insts[ii].ty2 = lk_tm_get(insts[ii].ty2); }
    vals[i].ty = lk_tm_get(vals[i].ty) as TyId;
}

// Mapper::remapGlobalObjectMetadata
recursive fn lk_remap_global_object_metadata(g: i32) {
    let gi = glob_of(g);
    let at = globs[gi].md;
    let n = globs[gi].nmd;
    if n == 0 { return; }
    let nat = md_att.len as i32;
    for k in n { md_att.push(md_att[at + 2 * k]); md_att.push(md_att[at + 2 * k + 1]); }
    globs[gi].md = nat;
    for k in n {
        let nw = lk_map_metadata(md_att[nat + 2 * k + 1]);
        md_att[nat + 2 * k + 1] = nw;
    }
}

// Mapper::remapFunction
recursive fn lk_remap_function(f: i32) {
    for k in nops(f) {
        let o = op(f, k);
        if o >= 0 { let nv = lk_map_value(o); if nv != o { set_op(f, k, nv); } }
    }
    lk_remap_global_object_metadata(f);
    for k in func_nargs(f) { let a = func_arg(f, k); vals[a].ty = lk_tm_get(vals[a].ty) as TyId; }
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            lk_remap_instruction(i);
            var r = inst_first_dbg(i);
            while r >= 0 { let nx = dbgrecs[r].next; lk_remap_dbg_record(r); r = nx; }
            i = inst_next(i);
        }
        b = block_next(b);
    }
}

// Constant::getAggregateElement(I) of an array initializer
fn lk_aggregate_element(c: i32, i: i64) -> i32 {
    let k = vals[c].kind;
    let et = types[vals[c].ty].a;
    if k == VK_AGGZERO { return c_null(et); }
    if k == VK_UNDEF { return c_undef(et); }
    if k == VK_POISON { return c_poison(et); }
    if k == VK_CARRAY || k == VK_CDARRAY { return op(c, i); }
    lk_fail("an appending variable whose initializer is not an array constant");
    return -1;
}

// Mapper::mapAppendingVariable
recursive fn lk_map_appending_variable(gv: i32, old_gv: i32, old_ctor: bool, mark: i64, n: i64) {
    let elems_mark = lk_vstack.len;
    if old_gv >= 0 && !ig_is_declaration(old_gv) {
        let prefix = ig_init(old_gv);
        let ne = types[vals[prefix].ty].cnt;
        for k in ne { lk_vstack.push(lk_aggregate_element(prefix, k)); }
        ig_set_initializer(old_gv, -1);
        if has_use_list(prefix) && first_use(prefix) < 0 && is_constant(prefix) && !is_global(prefix) { ig_destroy_constant(prefix); }
    }
    var elt_ty: i32 = -1;
    if old_ctor {
        let st = vals[lk_appending_inits[mark]].ty;
        let at = ints_push_run([ty_field(st, 0), ty_field(st, 1), ty_ptr(0)]);
        elt_ty = ty_struct_run(at, 3, false);
    }
    for j in n {
        let v = lk_appending_inits[mark + j];
        var nv: i32 = -1;
        if old_ctor {
            let e1 = lk_map_value(op(v, 0));
            let e2 = lk_map_value(op(v, 1));
            nv = c_aggregate(elt_ty, [e1, e2, c_null(ty_ptr(0))]);
        } else {
            nv = lk_map_value(v);
        }
        lk_vstack.push(nv);
    }
    let init = c_aggregate(globs[glob_of(gv)].vty, lk_vstack[elems_mark..]);
    lk_vstack.resize(elems_mark);
    ig_set_initializer(gv, init);
}

// Mapper::flush
recursive fn lk_flush() {
    while lk_work.len > 0 {
        let e = lk_work[lk_work.len - 1];
        lk_work.resize(lk_work.len - 1);
        lk_mcid = e.mcid as i64;
        if e.kind == LW_GLOBAL_INIT {
            let c = lk_map_value(e.x);
            ig_set_initializer(e.gv, c);
            lk_remap_global_object_metadata(e.gv);
        } else if e.kind == LW_APPENDING_VAR {
            // the new members are the tail of AppendingInits; move them to a private range first
            let prefix = lk_appending_inits.len - e.nnew as i64;
            let mark = lk_appending_inits.len;
            for j in e.nnew { lk_appending_inits.push(lk_appending_inits[prefix + j]); }
            // AppendingInits.resize(PrefixSize) happens logically: entries pushed by nested schedules go after ours
            lk_map_appending_variable(e.gv, e.x, e.old_ctor, mark, e.nnew as i64);
            // drop our copy and the members (everything nested scheduled in between is kept)
            lk_appending_erase(prefix, mark, e.nnew as i64);
        } else if e.kind == LW_ALIAS_OR_IFUNC {
            let t = lk_map_value(e.x);
            set_op(e.gv, 0, t);
        } else {
            lk_remap_function(e.gv);
        }
    }
    lk_mcid = 0;
}
// Remove [prefix, prefix + n) (the members, already copied) and [mark, mark + n) (the copy) from AppendingInits,
// keeping whatever was appended after them while mapping.
fn lk_appending_erase(prefix: i64, mark: i64, n: i64) {
    var w = prefix;
    for r in prefix..lk_appending_inits.len {
        if (r >= prefix && r < prefix + n) || (r >= mark && r < mark + n) { continue; }
        lk_appending_inits[w] = lk_appending_inits[r];
        w++;
    }
    lk_appending_inits.resize(w);
}

// ValueMapper::mapValue / mapMDNode (FlushingMapper)
recursive fn lk_map_value_flush(v: i32) -> i32 { let r = lk_map_value(v); lk_flush(); return r; }
recursive fn lk_map_md_flush(m: i32) -> i32 { let r = lk_map_metadata(m); lk_flush(); return r; }

// ---------------------------------------------------------------------------------------------
// IRLinker

var lk_values_to_link: bool[>..];   // ValuesToLink (a DenseSet)
var lk_vtl_touched: i32[>..<];
var lk_worklist: i32[>..<];         // Worklist
var lk_rauw_old: i32[>..<];         // RAUWWorklist
var lk_rauw_new: i32[>..<];
var lk_unmapped_md: i32[>..<];      // UnmappedMetadata (insertion order; a DenseSet in LLVM)
var lk_done_linking_bodies = false;

fn lk_vtl_has(v: i32) -> bool { v < lk_values_to_link.len && lk_values_to_link[v] }
// IRLinker::maybeAdd
fn lk_maybe_add(v: i32) {
    if lk_vtl_has(v) { return; }
    while lk_values_to_link.len <= v { lk_values_to_link.push(false); }
    lk_values_to_link[v] = true;
    lk_vtl_touched.push(v);
    lk_worklist.push(v);
}

fn lk_is_intrinsic_fn(v: i32) -> bool { vals[v].kind == VK_FUNC && vals[v].name >= 0 && starts_with(sbytes(vals[v].name), "llvm.") }

// IRLinker::getLinkedToGlobal
recursive fn lk_linked_to_global(sgv: i32) -> i32 {
    if vals[sgv].name < 0 || gv_has_local_linkage(sgv) { return -1; }
    let dgv = lk_named_value(lk_dst, vals[sgv].name);
    if dgv < 0 { return -1; }
    if gv_has_local_linkage(dgv) { return -1; }
    if lk_is_intrinsic_fn(dgv) && vals[sgv].kind == VK_FUNC {
        if globs[glob_of(dgv)].vty != lk_tm_get(globs[glob_of(sgv)].vty) { return -1; }
    }
    return dgv;
}

// forceRenaming
fn lk_force_renaming(gv: i32, name: i32) {
    if gv_has_local_linkage(gv) || vals[gv].name == name { return; }
    let m = lk_module_of(gv);
    let conflict = if name >= 0 { lk_named_value(m, name) } else { -1 };
    if conflict >= 0 {
        ig_take_name(gv, conflict);
        set_name(conflict, sbytes(name));   // gets renamed
        if vals[conflict].kind == VK_FUNC { func_update_iid(conflict); }
    } else {
        set_name(gv, if name >= 0 { sbytes(name) } else { "" });
    }
    if vals[gv].kind == VK_FUNC { func_update_iid(gv); }
}

// GlobalObject::copyMetadata(Src, 0): every attachment
fn lk_copy_metadata(dst: i32, src: i32) {
    let s = globs[glob_of(src)];
    for k in s.nmd { glob_add_md(dst, md_att[s.md + 2 * k], md_att[s.md + 2 * k + 1]); }
}

// new GlobalVariable(DstM, Ty, isConstant, Linkage, nullptr, Name, InsertBefore, TLMode, AddrSpace)
fn lk_new_gvar(ty: i32, is_const: bool, linkage: i64, name: i32, before: i32, tls: u8, as_: i64) -> i32 {
    let gv = ig_new_gvar(lk_dst, ty, is_const, linkage, -1, tls, as_);
    if before >= 0 { ig_insert_global_before(gv, before); } else { module_append_global(gv); }
    if name >= 0 { set_name(gv, sbytes(name)); }
    return gv;
}
// Function::Create(Ty, ExternalLinkage, AddrSpace, Name, &DstM)
fn lk_new_function(fty: i32, as_: i64, name: i32) -> i32 {
    let f = ig_new_function(lk_dst, fty, LK_EXTERNAL, as_);
    module_append_global(f);
    if name >= 0 { set_name(f, sbytes(name)); }
    func_update_iid(f);
    return f;
}
// GlobalAlias::create / GlobalIFunc::create (no aliasee / resolver yet)
fn lk_new_indirect(kind: i64, ty: i32, as_: i64, name: i32) -> i32 {
    let v = new_glob(kind, ty_ptr(as_), -1, 1);
    let g = glob_of(v);
    globs[g].module = lk_dst;
    globs[g].vty = ty;
    globs[g].addrspace = as_ as i32;
    uses[vals[v].ops].val = -1;
    ig_set_linkage(v, LK_EXTERNAL);
    module_append_global(v);
    if name >= 0 { set_name(v, sbytes(name)); }
    return v;
}

// GlobalValue::copyAttributesFrom for the kind of the destination
fn lk_copy_attributes_from(dst: i32, src: i32) {
    if vals[dst].kind == VK_FUNC && vals[src].kind == VK_FUNC { ig_fn_copy_attributes_from(dst, src); return; }
    ig_copy_attributes_from(dst, src);
}

// IRLinker::copyGlobalVariableProto
recursive fn lk_copy_gvar_proto(s: i32) -> i32 {
    let sg = globs[glob_of(s)];
    let d = lk_new_gvar(lk_tm_get(sg.vty), sg.is_const != 0, LK_EXTERNAL, vals[s].name, -1, sg.tls, sg.addrspace as i64);
    globs[glob_of(d)].align = sg.align;
    ig_copy_attributes_from(d, s);
    return d;
}
// IRLinker::copyFunctionProto
recursive fn lk_copy_fn_proto(s: i32) -> i32 {
    let sg = globs[glob_of(s)];
    let f = lk_new_function(lk_tm_get(sg.vty), sg.addrspace as i64, vals[s].name);
    ig_fn_copy_attributes_from(f, s);
    globs[glob_of(f)].attrs = lk_map_attr_types(globs[glob_of(f)].attrs);
    return f;
}
// IRLinker::copyIndirectSymbolProto
recursive fn lk_copy_indirect_proto(s: i32) -> i32 {
    let sg = globs[glob_of(s)];
    let ty = lk_tm_get(sg.vty);
    let d = lk_new_indirect(vals[s].kind as i64, ty, ptr_as(vals[s].ty), vals[s].name);
    ig_copy_attributes_from(d, s);
    return d;
}

// IRLinker::copyGlobalValueProto
recursive fn lk_copy_global_value_proto(s: i32, for_definition: bool) -> i32 {
    var ngv: i32 = -1;
    let k = vals[s].kind;
    if k == VK_GVAR { ngv = lk_copy_gvar_proto(s); }
    else if k == VK_FUNC { ngv = lk_copy_fn_proto(s); }
    else if for_definition { ngv = lk_copy_indirect_proto(s); }
    else if types[globs[glob_of(s)].vty].kind == TK_FUNC {
        ngv = lk_new_function(lk_tm_get(globs[glob_of(s)].vty), ptr_as(vals[s].ty), vals[s].name);
    } else {
        ngv = lk_new_gvar(lk_tm_get(globs[glob_of(s)].vty), false, LK_EXTERNAL, vals[s].name, -1, globs[glob_of(s)].tls, ptr_as(vals[s].ty));
    }
    if for_definition { ig_set_linkage(ngv, gv_linkage(s)); }
    else if gv_linkage(s) == LK_EXTERN_WEAK { ig_set_linkage(ngv, LK_EXTERN_WEAK); }
    let nk = vals[ngv].kind;
    if nk == VK_GVAR || nk == VK_FUNC {
        // metadata of variables and function declarations is copied eagerly
        if k == VK_GVAR || ig_is_declaration(s) {
            lk_copy_metadata(ngv, s);
            if ig_is_declaration(s) && globs[glob_of(ngv)].nmd > 0 { lk_unmapped_md.push(ngv); }
        }
    }
    if nk == VK_FUNC && nops(ngv) > 0 {
        // setPersonalityFn / setPrefixData / setPrologueData(nullptr)
        let g = glob_of(ngv);
        for j in nops(ngv) { set_op(ngv, j, -1); }
        globs[g].has_personality = 0;
        globs[g].has_prefix = 0;
        globs[g].has_prologue = 0;
    }
    return ngv;
}

// IRLinker::shouldLink
recursive fn lk_should_link(dgv: i32, sgv: i32) -> bool {
    if lk_vtl_has(sgv) || gv_has_local_linkage(sgv) { return true; }
    if dgv >= 0 && !ig_is_declaration_for_linker(dgv) { return false; }
    if ig_is_declaration(sgv) || lk_done_linking_bodies { return false; }
    // AddLazyFor: ModuleLinker::addLazyFor
    return ml_add_lazy_for(sgv);
}

// ConstantExpr::getPointerBitCastOrAddrSpaceCast
fn lk_ptr_cast(v: i32, ty: i32) -> i32 {
    if vals[v].ty as i32 == ty { return v; }
    if ptr_as(vals[v].ty) != ptr_as(ty) { return c_expr(OP_ADDRSPACECAST, ty, [v], 0, 0, -1, -1); }
    return c_expr(OP_BITCAST, ty, [v], 0, 0, -1, -1);
}

// IRLinker::linkGlobalValueProto
recursive fn lk_link_global_value_proto(sgv: i32, for_indirect: bool) -> i32 {
    var dgv = lk_linked_to_global(sgv);
    let should_link = lk_should_link(dgv, sgv);
    if should_link {
        let a = lk_vm_find(0, sgv);
        if a >= 0 { return a; }
        let b = lk_vm_find(1, sgv);
        if b >= 0 { return b; }
    }
    if !should_link && for_indirect { dgv = -1; }
    if gv_linkage(sgv) == LK_APPENDING || (dgv >= 0 && gv_linkage(dgv) == LK_APPENDING) {
        return lk_link_appending_var_proto(dgv, sgv);
    }
    var needs_renaming = false;
    var ngv: i32 = -1;
    if dgv >= 0 && !should_link {
        ngv = dgv;
        if vals[sgv].kind == VK_FUNC && ig_is_declaration(dgv) && gv_has_exact_definition(sgv) && !lk_done_linking_bodies {
            ngv = lk_copy_global_value_proto(sgv, false);
            needs_renaming = true;
        }
    } else {
        if lk_done_linking_bodies { return -1; }
        ngv = lk_copy_global_value_proto(sgv, should_link || for_indirect);
        if should_link || !for_indirect { needs_renaming = true; }
    }
    // remangleIntrinsicFunction: the overloaded types' names are part of the name
    if vals[ngv].kind == VK_FUNC && lk_is_intrinsic_fn(ngv) { lk_check_intrinsic_mangling(ngv); }
    if needs_renaming { lk_force_renaming(ngv, vals[sgv].name); }
    if should_link || for_indirect {
        let sc = ig_comdat(sgv);
        if sc >= 0 {
            let nk = vals[ngv].kind;
            if nk == VK_GVAR || nk == VK_FUNC {
                let dc = lk_get_or_insert_comdat(lk_dst, comdats[sc].name);
                comdats[dc].kind = comdats[sc].kind;
                globs[glob_of(ngv)].comdat = dc;
            }
        }
    }
    if !should_link && for_indirect { ig_set_linkage(ngv, LK_INTERNAL); }
    var c = ngv;
    if dgv >= 0 && ngv != sgv { c = lk_ptr_cast(ngv, lk_tm_get(vals[sgv].ty)); }
    if dgv >= 0 && ngv != dgv {
        lk_rauw_old.push(dgv);
        lk_rauw_new.push(lk_ptr_cast(ngv, vals[dgv].ty));
    }
    return c;
}

// Intrinsic::remangleIntrinsicFunction: only a problem when an overloaded type is a renamed struct
fn lk_check_intrinsic_mangling(f: i32) {
    let fty = globs[glob_of(f)].vty;
    for k in lk_ty_ncontained(fty) {
        let t = lk_ty_contained(fty, k);
        if types[t].kind == TK_STRUCT && (types[t].flags & TF_NAMED) != 0 {
            lk_fail("intrinsics whose name may mangle a named struct type (remangleIntrinsicFunction)");
        }
    }
}

// IRLinker::linkAppendingVarProto
recursive fn lk_link_appending_var_proto(dst_gv: i32, src_gv: i32) -> i32 {
    let s = globs[glob_of(src_gv)];
    if dst_gv >= 0 && !ig_is_declaration(dst_gv) && !ig_is_declaration(src_gv) {
        let d = globs[glob_of(dst_gv)];
        if gv_linkage(src_gv) != LK_APPENDING || gv_linkage(dst_gv) != LK_APPENDING {
            lk_error(str("Linking globals named '", sbytes(vals[src_gv].name), "': can only link appending global with another appending global!"));
            return -1;
        }
        if d.is_const != s.is_const { lk_error("Appending variables linked with different const'ness!"); return -1; }
        if d.align != s.align { lk_error("Appending variables with different alignment need to be linked!"); return -1; }
        if d.vis != s.vis { lk_error("Appending variables with different visibility need to be linked!"); return -1; }
        if (d.unnamed == 2) != (s.unnamed == 2) { lk_error("Appending variables with different unnamed_addr need to be linked!"); return -1; }
        if d.section != s.section { lk_error("Appending variables with different section name need to be linked!"); return -1; }
        if ptr_as(vals[dst_gv].ty) != ptr_as(vals[src_gv].ty) { lk_error("Appending variables with different address spaces need to be linked!"); return -1; }
    }
    if ig_is_declaration(src_gv) { return dst_gv; }
    var elt_ty = types[lk_tm_get(s.vty)].a;
    let name = if vals[src_gv].name >= 0 { sbytes(vals[src_gv].name) } else { "" };
    var new_structor = false;
    var old_structor = false;
    if name == "llvm.global_ctors" || name == "llvm.global_dtors" {
        if types[elt_ty].cnt == 3 { new_structor = true; } else { old_structor = true; }
    }
    if old_structor {
        let at = ints_push_run([ty_field(elt_ty, 0), ty_field(elt_ty, 1), ty_ptr(0)]);
        elt_ty = ty_struct_run(at, 3, false);
    }
    var dst_n: i64 = 0;
    if dst_gv >= 0 && !ig_is_declaration(dst_gv) {
        let dty = globs[glob_of(dst_gv)].vty;
        dst_n = types[dty].cnt;
        if elt_ty != types[dty].a { lk_error("Appending variables with different element types!"); return -1; }
    }
    let mark = lk_vstack.len;
    let init = ig_init(src_gv);
    let ne = types[vals[init].ty].cnt;
    for k in ne { lk_vstack.push(lk_aggregate_element(init, k)); }
    if new_structor {
        // erase_if: drop structors whose key is a global the linker won't link
        var w = mark;
        for r in mark..lk_vstack.len {
            let e = lk_vstack[r];
            let key = ig_strip_pointer_casts(lk_aggregate_field(e, 2));
            var drop = false;
            if key >= 0 && ig_is_gv(key) {
                let dgv = lk_linked_to_global(key);
                drop = !lk_should_link(dgv, key);
            }
            if !drop { lk_vstack[w] = e; w++; }
        }
        lk_vstack.resize(w);
    }
    let nsrc = lk_vstack.len - mark;
    let new_ty = ty_array(elt_ty, dst_n + nsrc);
    let ng = lk_new_gvar(new_ty, s.is_const != 0, gv_linkage(src_gv), -1, dst_gv, s.tls, ptr_as(vals[src_gv].ty));
    ig_copy_attributes_from(ng, src_gv);
    lk_force_renaming(ng, vals[src_gv].name);
    lk_schedule_appending(ng, dst_gv, old_structor, lk_vstack[mark..], 0);
    lk_vstack.resize(mark);
    if dst_gv >= 0 { lk_rauw_old.push(dst_gv); lk_rauw_new.push(ng); }
    return ng;
}
fn lk_aggregate_field(c: i32, i: i64) -> i32 {
    let k = vals[c].kind;
    if k == VK_CSTRUCT { return op(c, i); }
    let t = ty_field(vals[c].ty, i);
    if k == VK_AGGZERO { return c_null(t); }
    if k == VK_UNDEF { return c_undef(t); }
    if k == VK_POISON { return c_poison(t); }
    lk_fail("a structor entry that is not a struct constant");
    return -1;
}
fn ig_strip_pointer_casts(v0: i32) -> i32 {
    var v = v0;
    loop {
        if v < 0 || vals[v].kind != VK_CEXPR { return v; }
        let o = csts[vals[v].sub].op as i64;
        if o == OP_BITCAST || o == OP_ADDRSPACECAST { v = op(v, 0); continue; }
        if o == OP_GEP && lk_gep_all_zero(v) { v = op(v, 0); continue; }
        return v;
    }
}
fn lk_gep_all_zero(g: i32) -> bool {
    for k in 1..nops(g) { let o = op(g, k); if vals[o].kind != VK_CINT || !cint_is_zero(o) { if !is_null_value(o) { return false; } } }
    return true;
}

// IRLinker::materialize
recursive fn lk_materialize(v: i32, for_indirect: bool) -> i32 {
    if vals[v].kind > VK_GVAR { return -1; }
    let m = lk_module_of(v);
    if m == lk_dst { return -1; }
    if m != lk_src { return -1; }
    let nproto = lk_link_global_value_proto(v, for_indirect);
    if nproto < 0 { return -1; }
    if vals[nproto].kind > VK_GVAR { return nproto; }
    let nw = nproto;
    let nk = vals[nw].kind;
    if nk == VK_FUNC { if !func_is_decl(nw) { return nw; } }
    else if nk == VK_GVAR { if ig_has_init(nw) || gv_linkage(nw) == LK_APPENDING { return nw; } }
    else { if op(nw, 0) >= 0 { return nw; } }
    if (for_indirect && lk_vm_find(0, v) == nw) || (!for_indirect && lk_vm_find(1, v) == nw) { return nw; }
    if for_indirect || lk_should_link(nw, v) { lk_link_global_value_body(nw, v); }
    lk_update_attributes(nw);
    return nw;
}

// IRLinker::linkFunctionBody: steal the arguments and splice the body, then schedule the remap
fn lk_link_function_body(dst: i32, src: i32) {
    let dg = glob_of(dst);
    let sg = glob_of(src);
    // prefix / prologue / personality operands without remapping
    if globs[sg].has_prefix != 0 || globs[sg].has_prologue != 0 || globs[sg].has_personality != 0 {
        if nops(dst) == 0 { for k in 3 { add_op_slot(dst); } }
        if globs[sg].has_prefix != 0 { set_op(dst, 1, op(src, 1)); globs[dg].has_prefix = 1; }
        if globs[sg].has_prologue != 0 { set_op(dst, 2, op(src, 2)); globs[dg].has_prologue = 1; }
        if globs[sg].has_personality != 0 { set_op(dst, 0, op(src, 0)); globs[dg].has_personality = 1; }
    }
    lk_copy_metadata(dst, src);
    // Function::stealArgumentListFrom: the arguments (with their names) move to Dst; Dst's own are dropped
    for k in func_nargs(dst) {
        let a = func_arg(dst, k);
        if first_use(a) >= 0 { fatal("internal: llvm-link: stealing arguments over used ones"); }
    }
    globs[dg].args = globs[sg].args;
    globs[dg].nargs = globs[sg].nargs;
    for k in func_nargs(dst) { args_parent[vals[func_arg(dst, k)].sub] = dst; }
    // the symbol table holds the argument and local names: it moves with them
    globs[dg].symtab = globs[sg].symtab;
    globs[sg].symtab = new_symtab();
    let np = func_nargs(dst);
    let at = ints.len as i32;
    for k in np { ints.push(new_arg(src, vals[func_arg(dst, k)].ty, k)); }
    globs[sg].args = at;
    // Dst.splice(Dst.end(), &Src)
    globs[dg].first_block = globs[sg].first_block;
    globs[dg].last_block = globs[sg].last_block;
    globs[sg].first_block = -1;
    globs[sg].last_block = -1;
    globs[sg].is_decl = 1;
    globs[dg].is_decl = 0;
    var b = func_first_block(dst);
    while b >= 0 { block_set_parent(b, dst); b = block_next(b); }
    lk_schedule_remap_function(dst, 0);
}

// IRLinker::linkGlobalValueBody
fn lk_link_global_value_body(dst: i32, src: i32) {
    let k = vals[src].kind;
    if k == VK_FUNC { lk_link_function_body(dst, src); return; }
    if k == VK_GVAR { lk_schedule_global_init(dst, ig_init(src), 0); return; }
    lk_schedule_alias_or_ifunc(dst, op(src, 0), 1);
}

// IRLinker::updateAttributes: nocallback goes from functions (not intrinsics) and from call sites
fn lk_update_attributes(gv: i32) {
    if vals[gv].kind != VK_FUNC { return; }
    if !lk_is_intrinsic_fn(gv) { globs[glob_of(gv)].attrs = lk_alist_remove_fn_attr(globs[glob_of(gv)].attrs, AK_NoCallback); }
    var b = func_first_block(gv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            if is_callbase(i) { insts[inst_of(i)].attrs = lk_alist_remove_fn_attr(insts[inst_of(i)].attrs, AK_NoCallback); }
            i = inst_next(i);
        }
        b = block_next(b);
    }
}
fn lk_alist_remove_fn_attr(l: i32, kind: i64) -> i32 {
    let s = alist_fn(l);
    if s == 0 || !aset_has(s, kind) { return l; }
    var xs: i32[>..<] = [];
    for j in aset_n(s) { let a = aset_attr(s, j); if attrs[a].kind as i64 != kind { xs.push(a); } }
    let ns = aset_get(xs);
    return alist_with_fn(l, ns);
}

// IRLinker::flushRAUWWorklist
fn lk_flush_rauw() {
    for k in lk_rauw_old.len {
        let old = lk_rauw_old[k];
        ig_rauw(old, lk_rauw_new[k]);
        ig_erase_global(old, false);
    }
    lk_rauw_old.clear();
    lk_rauw_new.clear();
}

// ---------------------------------------------------------------------------------------------
// Named metadata

fn lk_find_nmd(m: i32, name: const u8[:]) -> i32 {
    let id = intern(name);
    for x, i in named_mds { if x.module == m && x.name == id { return i as i32; } }
    return -1;
}
// Module::getOrInsertNamedMetadata
fn lk_get_or_insert_nmd(m: i32, name: const u8[:]) -> i32 {
    let e = lk_find_nmd(m, name);
    if e >= 0 { return e; }
    named_mds.push(NamedMd { name: intern(name), ops: md_ops.len as i32, nops: 0, module: m });
    return (named_mds.len - 1) as i32;
}
fn lk_nmd_op(n: i32, k: i64) -> i32 { md_ops[named_mds[n].ops + k] }
// NamedMDNode::addOperand
fn lk_nmd_add(n: i32, md: i32) {
    let x = named_mds[n];
    if (x.ops + x.nops) as i64 != md_ops.len {
        let at = md_ops.len as i32;
        for k in x.nops { md_ops.push(md_ops[x.ops + k]); }
        named_mds[n].ops = at;
    }
    md_ops.push(md);
    named_mds[n].nops = x.nops + 1;
}
fn lk_nmd_set(n: i32, k: i64, md: i32) { md_ops[named_mds[n].ops + k] = md; }

// IRMover::NamedMDNodes: per destination named node, the operands already in it (a SmallSetVector)
var lk_nmd_ins_tab: u64[>..<];      // open addressing of (named node + 1) << 32 | md; 0 = empty
var lk_nmd_ins_n: i64 = 0;
var lk_nmd_ins_inited: bool[>..];   // named node -> Inserted is non-empty
fn lk_nmd_key(n: i32, md: i32) -> u64 { (((n + 1) as u64) << 32) | ((md as! u32) as u64) }
fn lk_hash64(x0: u64) -> u64 { var x = x0 * 0x9E3779B97F4A7C15; x ^= x >> 31; return x; }
fn lk_nmd_ins_rehash() {
    var cap: i64 = 64;
    while cap < (lk_nmd_ins_n + 1) * 2 { cap *= 2; }
    var old: u64[>..<] = [];
    for x in lk_nmd_ins_tab { if x != 0 { old.push(x); } }
    lk_nmd_ins_tab.clear();
    lk_nmd_ins_tab.resize(cap, 0);
    for x in old {
        var j = (lk_hash64(x) as i64) & (cap - 1);
        while lk_nmd_ins_tab[j] != 0 { j = (j + 1) & (cap - 1); }
        lk_nmd_ins_tab[j] = x;
    }
}
// Inserted.insert(MD).second
fn lk_nmd_insert(n: i32, md: i32) -> bool {
    if (lk_nmd_ins_n + 1) * 2 > lk_nmd_ins_tab.len { lk_nmd_ins_rehash(); }
    let key = lk_nmd_key(n, md);
    let mask = lk_nmd_ins_tab.len - 1;
    var j = (lk_hash64(key) as i64) & mask;
    loop {
        let e = lk_nmd_ins_tab[j];
        if e == 0 { break; }
        if e == key { return false; }
        j = (j + 1) & mask;
    }
    lk_nmd_ins_tab[j] = key;
    lk_nmd_ins_n += 1;
    while lk_nmd_ins_inited.len <= n { lk_nmd_ins_inited.push(false); }
    lk_nmd_ins_inited[n] = true;
    return true;
}

// IRLinker::linkNamedMDNodes
fn lk_link_named_md_nodes() {
    let nsrc = named_mds.len;
    for i in nsrc {
        let x = named_mds[i];
        if x.module != lk_src { continue; }
        let nm = sbytes(x.name);
        if nm == "llvm.module.flags" { continue; }
        var buf: u8[>..] = [];
        buf.append(nm);
        let d = lk_get_or_insert_nmd(lk_dst, buf);
        let first = !(d < lk_nmd_ins_inited.len && lk_nmd_ins_inited[d]);
        if first {
            for k in named_mds[d].nops { lk_nmd_insert(d, lk_nmd_op(d, k)); }
        }
        for k in named_mds[i].nops {
            let md = lk_map_md_flush(lk_nmd_op(i as i32, k));
            if lk_nmd_insert(d, md) { lk_nmd_add(d, md); }
        }
    }
}

// ---------------------------------------------------------------------------------------------
// IRLinker::linkModuleFlagsMetadata

let MF_ERROR = 1;
let MF_WARNING = 2;
let MF_REQUIRE = 3;
let MF_OVERRIDE = 4;
let MF_APPEND = 5;
let MF_APPEND_UNIQUE = 6;
let MF_MAX = 7;
let MF_MIN = 8;

fn lk_md_cint(m: i32) -> i32 {
    if m < 0 || mds[m].kind as i64 != MK_VALUE || vals[mds[m].extra].kind != VK_CINT { fatal("llvm-link: a module flag operand is not a ConstantInt"); }
    return mds[m].extra;
}
fn lk_flag_behavior(op_: i32) -> i64 { cint_lo(lk_md_cint(md_op(op_, 0))) as! i64 }
fn lk_mod_id(m: i32) -> const u8[:] { if modules[m].module_id >= 0 { sbytes(modules[m].module_id) } else { "" } }
fn lk_md_str(m: i32) -> const u8[:] { if m >= 0 && mds[m].kind as i64 == MK_STRING { sbytes(mds[m].extra) } else { "" } }
// MDTuple::push_back on a distinct tuple
fn lk_md_push_back(t: i32, o: i32) {
    let n = mds[t].nops;
    let at = md_ops.len as i32;
    for k in n { md_ops.push(md_ops[mds[t].ops + k]); }
    md_ops.push(o);
    mds[t].ops = at;
    mds[t].nops = n + 1;
}

// Flags: ID (string md) -> (op, index) for the destination; a small linear map is enough (module flags are few)
var lk_flag_ids: i32[>..<];
var lk_flag_ops: i32[>..<];
var lk_flag_idx: i32[>..<];
fn lk_flag_find(id: i32) -> i64 { for x, k in lk_flag_ids { if x == id { return k; } } return -1; }
fn lk_flag_put(id: i32, o: i32, idx: i64) {
    let k = lk_flag_find(id);
    if k >= 0 { lk_flag_ops[k] = o; lk_flag_idx[k] = idx as i32; return; }
    lk_flag_ids.push(id); lk_flag_ops.push(o); lk_flag_idx.push(idx as i32);
}

fn lk_link_module_flags() -> bool {
    let sf = lk_find_nmd(lk_src, "llvm.module.flags");
    if sf < 0 { return false; }
    let df = lk_get_or_insert_nmd(lk_dst, "llvm.module.flags");
    if named_mds[df].nops == 0 {
        for k in named_mds[sf].nops { lk_nmd_add(df, lk_nmd_op(sf, k)); }
        return false;
    }
    lk_flag_ids.clear(); lk_flag_ops.clear(); lk_flag_idx.clear();
    var requirements: i32[>..<] = [];
    var mins: i64[>..<] = [];
    var seen_min: i32[>..<] = [];
    for i in named_mds[df].nops {
        let o = lk_nmd_op(df, i);
        let b = lk_flag_behavior(o);
        let id = md_op(o, 1);
        if b == MF_REQUIRE {
            let r = md_op(o, 2);
            var has = false;
            for x in requirements { if x == r { has = true; } }
            if !has { requirements.push(r); }
        } else {
            if b == MF_MIN { mins.push(i); }
            lk_flag_put(id, o, i);
        }
    }
    for i in named_mds[sf].nops {
        let src_op = lk_nmd_op(sf, i);
        let sb = lk_flag_behavior(src_op);
        let id = md_op(src_op, 1);
        let fk = lk_flag_find(id);
        var dst_op: i32 = -1;
        var dst_index: i64 = 0;
        if fk >= 0 { dst_op = lk_flag_ops[fk]; dst_index = lk_flag_idx[fk] as i64; }
        var sm = false;
        for x in seen_min { if x == id { sm = true; } }
        if !sm { seen_min.push(id); }
        if sb == MF_REQUIRE {
            let r = md_op(src_op, 2);
            var has = false;
            for x in requirements { if x == r { has = true; } }
            if !has { requirements.push(r); lk_nmd_add(df, src_op); }
            continue;
        }
        if dst_op < 0 {
            if sb == MF_MIN {
                mins.push(named_mds[df].nops as i64);
                var w = 0;
                for x in seen_min { if x != id { seen_min[w] = x; w++; } }
                seen_min.resize(w);
            }
            lk_flag_put(id, src_op, named_mds[df].nops as i64);
            lk_nmd_add(df, src_op);
            continue;
        }
        let db = lk_flag_behavior(dst_op);
        if db == MF_OVERRIDE {
            if sb == MF_OVERRIDE && md_op(src_op, 2) != md_op(dst_op, 2) {
                return lk_error(str("linking module flags '", lk_md_str(id), "': IDs have conflicting override values in '", lk_mod_id(lk_src), "' and '", lk_mod_id(lk_dst), "'"));
            }
            continue;
        } else if sb == MF_OVERRIDE {
            lk_nmd_set(df, dst_index, src_op);
            lk_flag_put(id, src_op, dst_index);
            continue;
        }
        if sb != db {
            let min_warn = (sb == MF_MIN && db == MF_WARNING) || (db == MF_MIN && sb == MF_WARNING);
            let max_warn = (sb == MF_MAX && db == MF_WARNING) || (db == MF_MAX && sb == MF_WARNING);
            if !(max_warn || min_warn) {
                return lk_error(str("linking module flags '", lk_md_str(id), "': IDs have conflicting behaviors in '", lk_mod_id(lk_src), "' and '", lk_mod_id(lk_dst), "'"));
            }
        }
        if (db == MF_WARNING || sb == MF_WARNING) && md_op(src_op, 2) != md_op(dst_op, 2) {
            lk_warn(str("linking module flags '", lk_md_str(id), "': IDs have conflicting values ('<value>' from ", lk_mod_id(lk_src), " with '<value>' from ", lk_mod_id(lk_dst), ")"));
        }
        if db == MF_MIN || sb == MF_MIN {
            let dv = cint_lo(lk_md_cint(md_op(dst_op, 2)));
            let sv = cint_lo(lk_md_cint(md_op(src_op, 2)));
            let b0 = md_op(if db != MF_MIN { src_op } else { dst_op }, 0);
            let v2 = md_op(if sv < dv { src_op } else { dst_op }, 2);
            let flag = md_get(MK_TUPLE, -1, [b0, id, v2], false);
            lk_nmd_set(df, dst_index, flag);
            lk_flag_put(id, flag, dst_index);
            continue;
        }
        if db == MF_MAX || sb == MF_MAX {
            let dv = cint_lo(lk_md_cint(md_op(dst_op, 2)));
            let sv = cint_lo(lk_md_cint(md_op(src_op, 2)));
            let b0 = md_op(if db != MF_MAX { src_op } else { dst_op }, 0);
            let v2 = md_op(if sv > dv { src_op } else { dst_op }, 2);
            let flag = md_get(MK_TUPLE, -1, [b0, id, v2], false);
            lk_nmd_set(df, dst_index, flag);
            lk_flag_put(id, flag, dst_index);
            continue;
        }
        if sb == MF_ERROR {
            if md_op(src_op, 2) != md_op(dst_op, 2) {
                return lk_error(str("linking module flags '", lk_md_str(id), "': IDs have conflicting values: '<value>' from ", lk_mod_id(lk_src), ", and '<value>' from ", lk_mod_id(lk_dst)));
            }
            continue;
        }
        if sb == MF_APPEND || sb == MF_APPEND_UNIQUE {
            // ensureDistinctOp
            var dv = md_op(dst_op, 2);
            if mds[dv].distinct == 0 {
                var xs: i32[>..<] = [];
                for k in mds[dv].nops { xs.push(md_op(dv, k as i64)); }
                let nw = md_get(MK_TUPLE, -1, xs, true);
                let flag = md_get(MK_TUPLE, -1, [md_op(dst_op, 0), id, nw], true);
                lk_nmd_set(df, dst_index, flag);
                lk_flag_put(id, flag, dst_index);
                dv = nw;
            }
            let sv = md_op(src_op, 2);
            if sb == MF_APPEND {
                for k in mds[sv].nops { lk_md_push_back(dv, md_op(sv, k as i64)); }
            } else {
                var elts: i32[>..<] = [];
                for k in mds[dv].nops { let e = md_op(dv, k as i64); var has = false; for x in elts { if x == e { has = true; } } if !has { elts.push(e); } }
                for k in mds[sv].nops { let e = md_op(sv, k as i64); var has = false; for x in elts { if x == e { has = true; } } if !has { elts.push(e); } }
                for j in (mds[dv].nops as i64)..elts.len { lk_md_push_back(dv, elts[j]); }
            }
            continue;
        }
        // Warning, Max: nothing more
    }
    for idx in mins {
        let o = lk_nmd_op(df, idx);
        let id = md_op(o, 1);
        var seen = false;
        for x in seen_min { if x == id { seen = true; } }
        if !seen {
            let v = lk_md_cint(md_op(o, 2));
            let z = md_value(c_int(vals[v].ty, 0));
            lk_nmd_set(df, idx, md_get(MK_TUPLE, -1, [md_op(o, 0), id, z], false));
        }
    }
    for r in requirements {
        let fl = md_op(r, 0);
        let rv = md_op(r, 1);
        let k = lk_flag_find(fl);
        let o = if k >= 0 { lk_flag_ops[k] } else { -1 };
        if o < 0 || md_op(o, 2) != rv {
            return lk_error(str("linking module flags '", lk_md_str(fl), "': does not have the required value"));
        }
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// IRLinker::computeTypeMapping, run; IRMover::move

// getTypeNamePrefix
fn lk_type_name_prefix(name: const u8[:]) -> const u8[:] {
    var dot: i64 = -1;
    for c, k in name { if c == '.' { dot = k; } }
    if dot <= 0 || name[name.len - 1] == '.' || !(name[dot + 1] >= '0' && name[dot + 1] <= '9') { return name; }
    return name[..dot];
}

fn lk_compute_type_mapping() {
    var g = modules[lk_src].first_gvar;
    while g >= 0 {
        let d = lk_linked_to_global(g);
        if d >= 0 {
            if gv_linkage(d) != LK_APPENDING || gv_linkage(g) != LK_APPENDING {
                lk_tm_add_mapping(vals[d].ty, vals[g].ty);
            } else {
                lk_tm_add_mapping(types[globs[glob_of(d)].vty].a, types[globs[glob_of(g)].vty].a);
            }
        }
        g = globs[glob_of(g)].next;
    }
    var f = modules[lk_src].first_func;
    while f >= 0 {
        let d = lk_linked_to_global(f);
        if d >= 0 && vals[d].ty != vals[f].ty { lk_tm_add_mapping(vals[d].ty, vals[f].ty); }
        f = globs[glob_of(f)].next;
    }
    var a = modules[lk_src].first_alias;
    while a >= 0 {
        let d = lk_linked_to_global(a);
        if d >= 0 { lk_tm_add_mapping(vals[d].ty, vals[a].ty); }
        a = globs[glob_of(a)].next;
    }
    // incorporate types by name: SrcM->getIdentifiedStructTypes()
    type_finder(lk_src);
    var sts: i32[>..<] = [];
    for t in tf_identified { sts.push(t); }
    for st in sts {
        if types[st].name < 0 { continue; }
        if lk_set_has_type(st) { continue; }
        let nm = sbytes(types[st].name);
        let prefix = lk_type_name_prefix(nm);
        if prefix.len == nm.len { continue; }
        let dst = ty_struct_named(intern(prefix));
        if dst < 0 { continue; }
        if lk_set_has_type(dst) { lk_tm_add_mapping(dst, st); }
    }
}

// Triple pieces
fn lk_triple_part(t: const u8[:], k: i64) -> const u8[:] {
    var st: i64 = 0;
    var n = 0;
    for j in 0..t.len + 1 {
        if j < t.len && t[j] != '-' { continue; }
        if n == k { return t[st..j]; }
        n++;
        st = j + 1;
    }
    return "";
}
fn lk_triple_str(m: i32) -> const u8[:] { if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" } }
fn lk_dl_str(m: i32) -> const u8[:] { if modules[m].datalayout >= 0 { sbytes(modules[m].datalayout) } else { "" } }

// Triple::merge (this = Src, Other = Dst): Dst's triple unless Src is Apple and Dst's OS version is older
fn lk_os_version(os: const u8[:], out: i64[>..<]&) {
    var k: i64 = 0;
    while k < os.len && !(os[k] >= '0' && os[k] <= '9') { k++; }
    var cur: i64 = 0;
    var any = false;
    while k < os.len {
        let c = os[k];
        if c >= '0' && c <= '9' { cur = cur * 10 + (c - '0') as i64; any = true; }
        else if c == '.' { out.push(cur); cur = 0; any = false; }
        else { break; }
        k++;
    }
    if any { out.push(cur); }
    while out.len < 3 { out.push(0); }
}
fn lk_triple_merge(src: const u8[:], dst: const u8[:]) -> const u8[:] {
    if lk_triple_part(src, 1) == "apple" {
        var sv: i64[>..<] = [];
        var dv: i64[>..<] = [];
        lk_os_version(lk_triple_part(src, 2), sv);
        lk_os_version(lk_triple_part(dst, 2), dv);
        for k in 3 {
            if dv[k] < sv[k] { return src; }
            if dv[k] > sv[k] { break; }
        }
    }
    let a = lk_triple_part(src, 0);
    if starts_with(a, "amdgcn") { lk_fail("merging amdgcn triples"); }
    return dst;
}

fn lk_is_arm_triple(t: const u8[:]) -> bool {
    let a = lk_triple_part(t, 0);
    return starts_with(a, "arm") || starts_with(a, "thumb") || starts_with(a, "aarch64") || starts_with(a, "arm64");
}

// IRLinker::run. -> true on error
fn lk_irlinker_run() -> bool {
    // inherit the data layout and triple
    if lk_dl_str(lk_dst).len == 0 && lk_dl_str(lk_src).len > 0 { modules[lk_dst].datalayout = modules[lk_src].datalayout; }
    if lk_triple_str(lk_dst).len == 0 && lk_triple_str(lk_src).len > 0 { modules[lk_dst].triple = modules[lk_src].triple; }
    if lk_dl_str(lk_src) != lk_dl_str(lk_dst) {
        lk_warn(str("Linking two modules of different data layouts: '", lk_mod_id(lk_src), "' is '", lk_dl_str(lk_src),
            "' whereas '", lk_mod_id(lk_dst), "' is '", lk_dl_str(lk_dst), "'\n"));
    }
    if lk_triple_str(lk_src).len > 0 && lk_triple_str(lk_src) != lk_triple_str(lk_dst) {
        lk_warn(str("Linking two modules of different target triples: '", lk_mod_id(lk_src), "' is '", lk_triple_str(lk_src),
            "' whereas '", lk_mod_id(lk_dst), "' is '", lk_triple_str(lk_dst), "'\n"));
    }
    var merged: u8[>..] = [];
    merged.append(lk_triple_merge(lk_triple_str(lk_src), lk_triple_str(lk_dst)));
    if merged.len > 0 || modules[lk_dst].triple >= 0 { modules[lk_dst].triple = intern(merged); }
    lk_compute_type_mapping();
    // copyModuleAttrToFunctions only acts on ARM / AArch64 modules
    if lk_is_arm_triple(lk_triple_str(lk_src)) { lk_fail("linking ARM/AArch64 modules (copyModuleAttrToFunctions)"); }
    // std::reverse(Worklist); pop from the back
    var lo: i64 = 0;
    var hi = lk_worklist.len - 1;
    while lo < hi { let t = lk_worklist[lo]; lk_worklist[lo] = lk_worklist[hi]; lk_worklist[hi] = t; lo++; hi--; }
    while lk_worklist.len > 0 {
        let gv = lk_worklist[lk_worklist.len - 1];
        lk_worklist.resize(lk_worklist.len - 1);
        if lk_vm_find(0, gv) >= 0 || lk_vm_find(1, gv) >= 0 { continue; }
        lk_map_value_flush(gv);
        if lk_has_error { return true; }
        lk_flush_rauw();
    }
    lk_done_linking_bodies = true;
    lk_null_map_missing = true;
    lk_link_named_md_nodes();
    for ngo in lk_unmapped_md {
        if is_dead(ngo) { continue; }
        if ig_is_declaration(ngo) { lk_remap_global_object_metadata(ngo); lk_flush(); }
    }
    // module inline asm: every fragment, with its properties (appendModuleInlineAsm merges equal neighbours);
    // adjustInlineAsm only changes ARM / Thumb asm, which fails loudly above
    let sa = modules[lk_src].asm_;
    if sa >= 0 && strs[sa].len > 0 {
        var frags: i64[>..<] = [];
        for x, i in masm_mod { if x == lk_src { frags.push(i as i64); } }
        for i in frags { module_append_asm(lk_dst, sbytes(masm_text[i]), sbytes(masm_feat[i]), sbytes(masm_cpu[i])); }
    }
    // reorder the globals just added to match the source order
    var g = modules[lk_src].first_gvar;
    while g >= 0 {
        let next = globs[glob_of(g)].next;
        if gv_linkage(g) != LK_APPENDING {
            let nv = lk_map_value_flush(g);
            if lk_has_error { return true; }
            if nv >= 0 {
                let ng = ig_strip_pointer_casts(nv);
                if ng >= 0 && vals[ng].kind == VK_GVAR {
                    module_remove_global(ng);
                    module_append_global(ng);
                }
            }
        }
        g = next;
    }
    return lk_link_module_flags();
}

// IRMover::move: one IRLinker over (Composite, Src). values = ValuesToLink in order.
fn lk_irmover_move(src: i32, values: const i32[:]) -> bool {
    lk_src = src;
    lk_tm_reset();
    lk_maps_reset();
    for v in lk_vtl_touched { lk_values_to_link[v] = false; }
    lk_vtl_touched.clear();
    lk_worklist.clear();
    lk_rauw_old.clear();
    lk_rauw_new.clear();
    lk_unmapped_md.clear();
    lk_done_linking_bodies = false;
    lk_null_map_missing = false;
    lk_mcid = 0;
    for v in values { lk_maybe_add(v); }
    return lk_irlinker_run();
}

// ---------------------------------------------------------------------------------------------
// ModuleLinker (LinkModules.cpp)

let LF_DST = 0;
let LF_SRC = 1;
let LF_BOTH = 2;

let LKF_OVERRIDE_FROM_SRC: i64 = 1;
let LKF_LINK_ONLY_NEEDED: i64 = 2;

var ml_flags: i64 = 0;
var ml_internalize_cb = false;          // InternalizeCallback given
var ml_internalize: i32[>..<];          // Internalize (a StringSet; names)
var ml_values: i32[>..<];               // ValuesToLink (a SetVector)
var ml_in_values: bool[>..];
var ml_chosen_kind: i32[>..];           // ComdatsChosen: src comdat -> kind (-1 = not chosen)
var ml_chosen_from: i32[>..];
var ml_lazy_c: i32[>..<];               // LazyComdatMembers as (comdat, global) pairs in insertion order
var ml_lazy_g: i32[>..<];

fn ml_should_override() -> bool { (ml_flags & LKF_OVERRIDE_FROM_SRC) != 0 }
fn ml_only_needed() -> bool { (ml_flags & LKF_LINK_ONLY_NEEDED) != 0 }

fn ml_values_insert(v: i32) -> bool {
    if v < ml_in_values.len && ml_in_values[v] { return false; }
    while ml_in_values.len <= v { ml_in_values.push(false); }
    ml_in_values[v] = true;
    ml_values.push(v);
    return true;
}
fn ml_internalize_insert(name: i32) {
    for x in ml_internalize { if x == name { return; } }
    ml_internalize.push(name);
}

// ModuleLinker::getLinkedToGlobal
fn ml_linked_to_global(sgv: i32) -> i32 {
    if vals[sgv].name < 0 || gv_has_local_linkage(sgv) { return -1; }
    let dgv = lk_named_value(lk_dst, vals[sgv].name);
    if dgv < 0 || gv_has_local_linkage(dgv) { return -1; }
    return dgv;
}

fn ml_min_visibility(a: u8, b: u8) -> u8 {
    if a == 1 || b == 1 { return 1; }    // hidden
    if a == 2 || b == 2 { return 2; }    // protected
    return 0;
}
// GlobalValue::getMinUnnamedAddr (None 0, Local 1, Global 2)
fn ml_min_unnamed(a: u8, b: u8) -> u8 {
    if a == 0 || b == 0 { return 0; }
    if a == 1 || b == 1 { return 1; }
    return 2;
}

// ModuleLinker::getComdatLeader: -1 = error
fn ml_comdat_leader(m: i32, name: i32) -> i32 {
    var gval = lk_named_value(m, name);
    if gval >= 0 && vals[gval].kind == VK_ALIAS {
        gval = ig_aliasee_object(gval);
        if gval < 0 {
            lk_error(str("Linking COMDATs named '", sbytes(name), "': COMDAT key involves incomputable alias size."));
            return -1;
        }
    }
    if gval < 0 || vals[gval].kind != VK_GVAR {
        lk_error(str("Linking COMDATs named '", sbytes(name), "': GlobalVariable required for data dependent selection!"));
        return -1;
    }
    return gval;
}
fn ml_global_size(m: i32, v: i32) -> i64 {
    dl_parse(lk_dl_str(m));
    return dl_alloc_size(globs[glob_of(v)].vty);
}

// ModuleLinker::computeResultingSelectionKind: -> error
fn ml_resulting_selection_kind(name: i32, src_k: i64, dst_k: i64, out_kind: i64&, out_from: i64&) -> bool {
    // Any 0, ExactMatch 1, Largest 2, NoDeduplicate 3, SameSize 4
    let dst_any_or_largest = dst_k == 0 || dst_k == 2;
    let src_any_or_largest = src_k == 0 || src_k == 2;
    var result: i64 = 0;
    if dst_any_or_largest && src_any_or_largest {
        result = if dst_k == 2 || src_k == 2 { 2 } else { 0 };
    } else if src_k == dst_k {
        result = dst_k;
    } else {
        return lk_error(str("Linking COMDATs named '", sbytes(name), "': invalid selection kinds!"));
    }
    out_kind = result;
    if result == 0 { out_from = LF_DST; }
    else if result == 3 { out_from = LF_BOTH; }
    else {
        let dgv = ml_comdat_leader(lk_dst, name);
        if dgv < 0 { return true; }
        let sgv = ml_comdat_leader(lk_src, name);
        if sgv < 0 { return true; }
        let dsize = ml_global_size(lk_dst, dgv);
        let ssize = ml_global_size(lk_src, sgv);
        if result == 1 {
            if ig_init(sgv) != ig_init(dgv) { return lk_error(str("Linking COMDATs named '", sbytes(name), "': ExactMatch violated!")); }
            out_from = LF_DST;
        } else if result == 2 {
            out_from = if ssize > dsize { LF_SRC } else { LF_DST };
        } else {
            if ssize != dsize { return lk_error(str("Linking COMDATs named '", sbytes(name), "': SameSize violated!")); }
            out_from = LF_DST;
        }
    }
    return false;
}

// ModuleLinker::getComdatResult
fn ml_comdat_result(sc: i32, out_kind: i64&, out_from: i64&) -> bool {
    let ssk = comdats[sc].kind as i64;
    let dc = lk_find_comdat(lk_dst, comdats[sc].name);
    if dc < 0 { out_from = LF_SRC; out_kind = ssk; return false; }
    return ml_resulting_selection_kind(comdats[sc].name, ssk, comdats[dc].kind as i64, out_kind, out_from);
}

// ModuleLinker::shouldLinkFromSource: -> error
fn ml_should_link_from_source(link_from_src: bool&, dest: i32, src: i32) -> bool {
    if ml_should_override() { link_from_src = true; return false; }
    if gv_linkage(src) == LK_APPENDING || gv_linkage(dest) == LK_APPENDING { link_from_src = true; return false; }
    let src_decl = ig_is_declaration_for_linker(src);
    let dest_decl = ig_is_declaration_for_linker(dest);
    if src_decl {
        if globs[glob_of(src)].dll == 1 { link_from_src = dest_decl; return false; }   // dllimport
        if gv_linkage(dest) == LK_EXTERN_WEAK { link_from_src = true; return false; }
        link_from_src = !ig_is_declaration(src) && ig_is_declaration(dest);
        return false;
    }
    if dest_decl { link_from_src = true; return false; }
    if gv_linkage(src) == LK_COMMON {
        let dl = gv_linkage(dest);
        if dl == LK_LINKONCE_ANY || dl == LK_LINKONCE_ODR || dl == LK_WEAK_ANY || dl == LK_WEAK_ODR { link_from_src = true; return false; }
        if dl != LK_COMMON { link_from_src = false; return false; }
        // Dest.getDataLayout(): the composite's
        let dsize = ml_global_size(lk_dst, dest);
        let ssize = ml_global_size(lk_dst, src);
        link_from_src = ssize > dsize;
        return false;
    }
    if ig_is_weak_for_linker(src) {
        let dl = gv_linkage(dest);
        let sl = gv_linkage(src);
        if (dl == LK_LINKONCE_ANY || dl == LK_LINKONCE_ODR) && (sl == LK_WEAK_ANY || sl == LK_WEAK_ODR) { link_from_src = true; return false; }
        link_from_src = false;
        return false;
    }
    if ig_is_weak_for_linker(dest) { link_from_src = true; return false; }
    return lk_error(str("Linking globals named '", sbytes(vals[src].name), "': symbol multiply defined!"));
}

fn ml_is_linkonce(v: i32) -> bool { let l = gv_linkage(v); l == LK_LINKONCE_ANY || l == LK_LINKONCE_ODR }

// ModuleLinker::linkIfNeeded: -> error
fn ml_link_if_needed(gv: i32, to_clone: i32[>..<]&) -> bool {
    let dgv = ml_linked_to_global(gv);
    if ml_only_needed() {
        if gv_linkage(gv) != LK_APPENDING {
            if dgv < 0 { return false; }
            if !ig_is_declaration(dgv) { return false; }
        }
    }
    if dgv >= 0 && !gv_has_local_linkage(gv) && gv_linkage(gv) != LK_APPENDING {
        if vals[dgv].kind == VK_GVAR && vals[gv].kind == VK_GVAR {
            let dg = glob_of(dgv);
            let sg = glob_of(gv);
            if ig_is_declaration(dgv) && ig_is_declaration(gv) && (globs[dg].is_const == 0 || globs[sg].is_const == 0) {
                globs[dg].is_const = 0;
                globs[sg].is_const = 0;
            }
            if gv_linkage(dgv) == LK_COMMON && gv_linkage(gv) == LK_COMMON {
                let da = globs[dg].align;
                let sa = globs[sg].align;
                var al: u8 = 0;
                if da != 0 || sa != 0 { al = if da > sa { da } else { sa }; if al == 0 { al = 1; } }
                globs[sg].align = al;
                globs[dg].align = al;
            }
        }
        let vis = ml_min_visibility(globs[glob_of(dgv)].vis, globs[glob_of(gv)].vis);
        ig_set_visibility(dgv, vis);
        ig_set_visibility(gv, vis);
        let ua = ml_min_unnamed(globs[glob_of(dgv)].unnamed, globs[glob_of(gv)].unnamed);
        globs[glob_of(dgv)].unnamed = ua;
        globs[glob_of(gv)].unnamed = ua;
    }
    if dgv < 0 && !ml_should_override() && (gv_has_local_linkage(gv) || ml_is_linkonce(gv) || gv_linkage(gv) == LK_AVAILABLE_EXTERNALLY) { return false; }
    if ig_is_declaration(gv) { return false; }
    var comdat_from = LF_DST;
    let sc = ig_comdat(gv);
    if sc >= 0 {
        comdat_from = if sc < ml_chosen_from.len { ml_chosen_from[sc] as i64 } else { LF_DST };
        if comdat_from == LF_DST { return false; }
    }
    var link_from_src = true;
    if dgv >= 0 && ml_should_link_from_source(link_from_src, dgv, gv) { return true; }
    if dgv >= 0 && comdat_from == LF_BOTH { to_clone.push(if link_from_src { dgv } else { gv }); }
    if link_from_src { ml_values_insert(gv); }
    return false;
}

// ModuleLinker::addLazyFor (through IRLinker::shouldLink's AddLazyFor): -> LazilyAdded
recursive fn ml_add_lazy_for(gv: i32) -> bool {
    if !ml_is_linkonce(gv) && gv_linkage(gv) != LK_AVAILABLE_EXTERNALLY && !ml_only_needed() { return false; }
    if ml_internalize_cb { ml_internalize_insert(vals[gv].name); }
    lk_maybe_add(gv);
    let sc = ig_comdat(gv);
    if sc < 0 { return true; }
    for k in ml_lazy_c.len {
        if ml_lazy_c[k] != sc { continue; }
        let gv2 = ml_lazy_g[k];
        let dgv = ml_linked_to_global(gv2);
        var link_from_src = true;
        if dgv >= 0 && ml_should_link_from_source(link_from_src, dgv, gv2) { return true; }
        if !link_from_src { continue; }
        if ml_internalize_cb { ml_internalize_insert(vals[gv2].name); }
        lk_maybe_add(gv2);
    }
    return true;
}

// ModuleLinker::dropReplacedComdat
fn ml_drop_replaced_comdat(gv: i32, replaced: bool[>..<]&) {
    let c = ig_comdat(gv);
    if c < 0 || c >= replaced.len || !replaced[c] { return; }
    if ig_use_empty(gv) && first_use(gv) < 0 { ig_erase_global(gv, false); return; }
    let k = vals[gv].kind;
    if k == VK_FUNC { ig_delete_body(gv); return; }
    if k == VK_GVAR { ig_set_initializer(gv, -1); return; }
    // an alias becomes a declaration of its value type
    let vt = globs[glob_of(gv)].vty;
    var decl: i32 = -1;
    if types[vt].kind == TK_FUNC {
        decl = ig_new_function(lk_dst, vt, LK_EXTERNAL, 0);
    } else {
        decl = ig_new_gvar(lk_dst, vt, false, LK_EXTERNAL, -1, 0, 0);
    }
    module_append_global(decl);
    ig_take_name(decl, gv);
    if vals[decl].kind == VK_FUNC { func_update_iid(decl); }
    ig_rauw(gv, decl);
    ig_erase_global(gv, false);
}

// ModuleLinker::run: -> error
fn ml_run(src: i32) -> bool {
    lk_src = src;
    ml_values.clear();
    for k in ml_in_values.len { ml_in_values[k] = false; }
    ml_internalize.clear();
    ml_lazy_c.clear();
    ml_lazy_g.clear();
    ml_chosen_kind.clear();
    ml_chosen_from.clear();
    ml_chosen_kind.resize(comdats.len, -1);
    ml_chosen_from.resize(comdats.len, -1);
    var replaced: bool[>..<] = [];
    replaced.resize(comdats.len, false);
    var non_prevailing: i32[>..<] = [];
    for c in comdats.len {
        if c >= lk_comdat_mod.len || lk_comdat_mod[c] != src { continue; }
        var sk: i64 = 0;
        var from: i64 = 0;
        if ml_comdat_result(c as i32, sk, from) { return true; }
        ml_chosen_kind[c] = sk as i32;
        ml_chosen_from[c] = from as i32;
        if from == LF_DST { non_prevailing.push(c as i32); }
        if from != LF_SRC { continue; }
        let dc = lk_find_comdat(lk_dst, comdats[c].name);
        if dc >= 0 { replaced[dc] = true; }
    }
    var a = modules[lk_dst].first_alias;
    while a >= 0 { let n = globs[glob_of(a)].next; ml_drop_replaced_comdat(a, replaced); a = n; }
    var g = modules[lk_dst].first_gvar;
    while g >= 0 { let n = globs[glob_of(g)].next; ml_drop_replaced_comdat(g, replaced); g = n; }
    var f = modules[lk_dst].first_func;
    while f >= 0 { let n = globs[glob_of(f)].next; ml_drop_replaced_comdat(f, replaced); f = n; }
    if non_prevailing.len > 0 {
        var aliased: i32[>..<] = [];
        var sa = modules[src].first_alias;
        while sa >= 0 {
            let go = ig_aliasee_object(sa);
            if go >= 0 && globs[glob_of(go)].comdat >= 0 { aliased.push(go); }
            sa = globs[glob_of(sa)].next;
        }
        for c in non_prevailing {
            // C->getUsers(): the global objects of the source module in it
            var to_update: i32[>..<] = [];
            var x = modules[src].first_gvar;
            while x >= 0 { if globs[glob_of(x)].comdat == c { to_update.push(x); } x = globs[glob_of(x)].next; }
            x = modules[src].first_func;
            while x >= 0 { if globs[glob_of(x)].comdat == c { to_update.push(x); } x = globs[glob_of(x)].next; }
            for go in to_update {
                if gv_linkage(go) != LK_PRIVATE { continue; }
                var is_aliased = false;
                for y in aliased { if y == go { is_aliased = true; } }
                if is_aliased { continue; }
                ig_set_linkage(go, LK_AVAILABLE_EXTERNALLY);
                globs[glob_of(go)].comdat = -1;
            }
        }
    }
    g = modules[src].first_gvar;
    while g >= 0 { if ml_is_linkonce(g) { let sc = globs[glob_of(g)].comdat; if sc >= 0 { ml_lazy_c.push(sc); ml_lazy_g.push(g); } } g = globs[glob_of(g)].next; }
    f = modules[src].first_func;
    while f >= 0 { if ml_is_linkonce(f) { let sc = globs[glob_of(f)].comdat; if sc >= 0 { ml_lazy_c.push(sc); ml_lazy_g.push(f); } } f = globs[glob_of(f)].next; }
    a = modules[src].first_alias;
    while a >= 0 { if ml_is_linkonce(a) { let sc = ig_comdat(a); if sc >= 0 { ml_lazy_c.push(sc); ml_lazy_g.push(a); } } a = globs[glob_of(a)].next; }
    var to_clone: i32[>..<] = [];
    g = modules[src].first_gvar;
    while g >= 0 { if ml_link_if_needed(g, to_clone) { return true; } g = globs[glob_of(g)].next; }
    f = modules[src].first_func;
    while f >= 0 { if ml_link_if_needed(f, to_clone) { return true; } f = globs[glob_of(f)].next; }
    a = modules[src].first_alias;
    while a >= 0 { if ml_link_if_needed(a, to_clone) { return true; } a = globs[glob_of(a)].next; }
    var i = modules[src].first_ifunc;
    while i >= 0 { if ml_link_if_needed(i, to_clone) { return true; } i = globs[glob_of(i)].next; }
    for gv in to_clone {
        if vals[gv].kind != VK_GVAR {
            lk_error(str("linking '", sbytes(vals[gv].name), "': non-variables in comdat nodeduplicate are not handled"));
            continue;
        }
        let m = lk_module_of(gv);
        let sg = globs[glob_of(gv)];
        let nv = ig_new_gvar(m, sg.vty, sg.is_const != 0, gv_linkage(gv), ig_init(gv), 0, 0);
        module_append_global(nv);
        ig_copy_attributes_from(nv, gv);
        ig_set_visibility(nv, 0);
        ig_set_linkage(nv, LK_PRIVATE);
        globs[glob_of(nv)].dso_local = 1;
        globs[glob_of(nv)].comdat = sg.comdat;
        if m != lk_dst { ml_values_insert(nv); }
    }
    if lk_has_error { return true; }
    var k: i64 = 0;
    while k < ml_values.len {
        let gv = ml_values[k];
        k++;
        let sc = ig_comdat(gv);
        if sc < 0 { continue; }
        for j in ml_lazy_c.len {
            if ml_lazy_c[j] != sc { continue; }
            let gv2 = ml_lazy_g[j];
            let dgv = ml_linked_to_global(gv2);
            var link_from_src = true;
            if dgv >= 0 && ml_should_link_from_source(link_from_src, dgv, gv2) { return true; }
            if link_from_src { ml_values_insert(gv2); }
        }
    }
    if ml_internalize_cb { for gv in ml_values { ml_internalize_insert(vals[gv].name); } }
    var vs: i32[>..<] = [];
    for v in ml_values { vs.push(v); }
    if lk_irmover_move(src, vs) { return true; }
    if ml_internalize_cb { ml_internalize_module(lk_dst); }
    return false;
}

// internalizeModule(DstM, [&GVS](GV) { return !GV.hasName() || !GVS.count(GV.getName()); })
fn ml_internalize_module(m: i32) {
    in_preserve_gv.clear();
    in_preserve_gv.push(-1);
    var lists: i32[3] = [modules[m].first_func, modules[m].first_gvar, modules[m].first_alias];
    for h in lists {
        var x = h;
        while x >= 0 {
            let nm = vals[x].name;
            if nm >= 0 {
                var in_set = false;
                for y in ml_internalize { if y == nm { in_set = true; } }
                if !in_set { in_preserve_gv.push(nm); }
            }
            x = globs[glob_of(x)].next;
        }
    }
    in_has_preserve_param = true;
    internalize_run(m);
    in_has_preserve_param = false;
    in_preserve_gv.clear();
}
