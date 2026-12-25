// tysan: port of llvm/lib/Transforms/Instrumentation/TypeSanitizer.cpp (TypeSanitizerPass::run, TypeSanitizer:
// initializeCallbacks, instrumentGlobals, encodeName, getAnonymousStructIdentifier, generateBaseTypeDescriptor,
// generateTypeDescriptor, getShadowBase, getAppMemMask, collectMemAccessInfo, sanitizeFunction,
// convertToShadowDataInt, instrumentWithShadowUpdate, instrumentMemInst and the -tysan-* cl::opts) with
// IRBuilderBase::CreateAllocationSize / CreateTypeSize (llvm/lib/IR/IRBuilder.cpp) and
// SplitBlockAndInsertIfThenElse (llvm/lib/Transforms/Utils/BasicBlockUtils.cpp).
// Not ported (fail loudly): malformed TBAA nodes LLVM would crash on (a member without an offset operand, an offset
// that is not a ConstantInt), llvm.tysan.globals entries for globals outside address space 0, a module that already
// has a tysan.module_ctor or a non-variable named __tysan_shadow_memory_address / __tysan_app_memory_mask.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import datalayout;
import triple;
import gen_triple;
import tli;
import constfold;
import sroa;
import simplifycfg;
import analyses;
import ipoutil;
import ipo_globals;
import ipo_args;
import build_libcalls;
import wpd;
import ltt;
import sancov;
import tsan;
import code_extractor;
import autoupgrade;
import md5;
import vt;

fn tys_fail(what: const u8[:]) { fatal(str("opt: tysan: ", what, " is not supported by the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// cl::opts (ClOutlineInstrumentation is toggled by -tysan-verify-outlined-instrumentation)

var tys_outline: bool = true;
var tys_writes_always_set_type: bool = false;

// ---------------------------------------------------------------------------------------------
// The TypeSanitizer state

var tys_intptr: i32 = -1;
var tys_ptr_shift: i64 = 0;
var tys_check_f: i32 = -1;
var tys_check_t: i32 = -1;
var tys_ctor_f: i32 = -1;
var tys_mem_f: i32 = -1;
var tys_mem_t: i32 = -1;
var tys_swu_f: i32 = -1;
var tys_swu_t: i32 = -1;
var tys_sst_f: i32 = -1;
var tys_sst_t: i32 = -1;
var tys_globals_fn: i32 = -1;
var tys_is_elf: bool = true;

// TypeDescriptorsMapTy (MDNode -> GlobalVariable) and TypeNameMapTy (MDNode -> interned name)
var tys_td_key: i32[>..<];
var tys_td_val: i32[>..<];
var tys_tn_key: i32[>..<];
var tys_tn_val: i32[>..<];

fn tys_maps_clear() { tys_td_key.clear(); tys_td_val.clear(); tys_tn_key.clear(); tys_tn_val.clear(); }
fn tys_td_find(md: i32) -> i32 {
    for k in tys_td_key.len { if tys_td_key[k] == md { return tys_td_val[k]; } }
    return -1;
}
fn tys_td_has(md: i32) -> bool {
    for k in tys_td_key.len { if tys_td_key[k] == md { return true; } }
    return false;
}
fn tys_td_set(md: i32, gv: i32) {
    for k in tys_td_key.len { if tys_td_key[k] == md { tys_td_val[k] = gv; return; } }
    tys_td_key.push(md);
    tys_td_val.push(gv);
}
fn tys_tn_find(md: i32) -> i32 {
    for k in tys_tn_key.len { if tys_tn_key[k] == md { return tys_tn_val[k]; } }
    return -2;
}
fn tys_tn_set(md: i32, name: i32) {
    for k in tys_tn_key.len { if tys_tn_key[k] == md { tys_tn_val[k] = name; return; } }
    tys_tn_key.push(md);
    tys_tn_val.push(name);
}

// TypeSanitizer::initializeCallbacks(M)
fn tys_initialize_callbacks() {
    let attr = alist_get([aset_get([attr_enum(AK_NoUnwind)])]);
    let pt = ty_ptr(0);
    let none: i32[0] = [];
    let f1, t1 = san_get_or_insert_fn("__tysan_check", T_VOID, [pt, T_I32, pt, T_I32], attr);
    tys_check_f = f1; tys_check_t = t1;
    let f2, t2 = san_get_or_insert_fn("tysan.module_ctor", T_VOID, none[..], attr);
    tys_ctor_f = f2;
    let f3, t3 = san_get_or_insert_fn("__tysan_instrument_mem_inst", T_VOID, [pt, pt, T_I64, T_I1], attr);
    tys_mem_f = f3; tys_mem_t = t3;
    let f4, t4 = san_get_or_insert_fn("__tysan_instrument_with_shadow_update", T_VOID, [pt, pt, T_I1, T_I64, T_I32], attr);
    tys_swu_f = f4; tys_swu_t = t4;
    let f5, t5 = san_get_or_insert_fn("__tysan_set_shadow_type", T_VOID, [pt, pt, T_I64], attr);
    tys_sst_f = f5; tys_sst_t = t5;
}

// The TypeSanitizer constructor
fn tys_init(m: i32) {
    tys_intptr = ty_int(dl_ptr(0).bits);
    var bytes = dl_ptr(0).bits / 8;
    tys_ptr_shift = 0;
    while bytes > 0 && (bytes & 1) == 0 { bytes = bytes >> 1; tys_ptr_shift++; }
    let g = symtab_lookup(modules[m].symtab, intern("__tysan_set_globals_types"));
    tys_globals_fn = if g >= 0 && vals[g].kind == VK_FUNC { g } else { -1 };
    tys_is_elf = triple_parse(tli_triple_str(m)).fmt == TOF_ELF;
    tys_initialize_callbacks();
}

// ---------------------------------------------------------------------------------------------
// Type descriptors

// encodeName(Name)
fn tys_encode_name(name: const u8[:], out: u8[>..]&) {
    let lut = "0123456789abcdef";
    out.clear();
    out.append("__tysan_v1_");
    for c in name {
        let alnum = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
        if alnum { out.push(c); continue; }
        if c == 95 { out.append("__"); continue; }
        out.push(95);
        out.push(lut[(c >> 4) as i64]);
        out.push(lut[(c & 15) as i64]);
    }
}

fn tys_encode_id(name: const u8[:]) -> i32 {
    var enc: u8[>..] = [];
    tys_encode_name(name, enc);
    return intern(enc);
}

// dyn_cast<MDString>(N->getOperand(k)): the interned string, -1 if empty, -2 if not a string
fn tys_md_string_op(n: i32, k: i64) -> i32 {
    let o = md_op(n, k);
    if o < 0 || mds[o].kind != MK_STRING { return -2; }
    if sbytes(mds[o].extra).len == 0 { return -1; }
    return mds[o].extra;
}
// dyn_cast<MDNode>(N->getOperand(k))
fn tys_md_node_op(n: i32, k: i64) -> i32 {
    if k >= mds[n].nops as i64 { return -1; }
    let o = md_op(n, k);
    if o < 0 || !md_is_node(o) { return -1; }
    return o;
}
// mdconst::extract<ConstantInt>(N->getOperand(k))->getZExtValue()
fn tys_md_offset(n: i32, k: i64) -> u64 {
    if k >= mds[n].nops as i64 { tys_fail("a TBAA type node member without an offset operand"); }
    let o = md_op(n, k);
    if o < 0 || mds[o].kind != MK_VALUE || !is_cint(mds[o].extra) { tys_fail("a TBAA offset that is not a ConstantInt"); }
    let v = mds[o].extra;
    if ty_bits(vals[v].ty) > 64 { tys_fail("a TBAA offset wider than 64 bits"); }
    return cint_lo(v);
}

// The MD5 input of getAnonymousStructIdentifier calls in progress (a stack: the recursion appends past its caller)
var tys_hbuf: u8[>..];

// getAnonymousStructIdentifier(MD, TypeNames): the interned name, -1 for ""
recursive fn tys_anon_struct_id(md: i32) -> i32 {
    let base = tys_hbuf.len;
    let n = mds[md].nops as i64;
    var i: i64 = 1;
    while i < n {
        let mn = tys_md_node_op(md, i);
        if mn < 0 { tys_hbuf.resize(base, 0); return -1; }
        var name = tys_tn_find(mn);
        if name == -2 {
            if mds[mn].nops < 1 { tys_hbuf.resize(base, 0); return -1; }
            name = tys_md_string_op(mn, 0);
            if name == -2 { tys_hbuf.resize(base, 0); return -1; }
            if name == -1 { name = tys_anon_struct_id(mn); }
            if name == -1 { tys_hbuf.resize(base, 0); return -1; }
            tys_tn_set(mn, name);
        }
        // Hash.update(MemberName); Hash.update("\0") (an empty StringRef); Hash.update(utostr(Offset)); ...
        tys_hbuf.append(sbytes(name));
        let off = tys_md_offset(md, i + 1);
        tys_hbuf.append(str(off));
        i += 2;
    }
    md5_init();
    md5_update(tys_hbuf[base..tys_hbuf.len]);
    md5_final();
    tys_hbuf.resize(base, 0);
    var out: u8[>..] = [];
    out.append("__anonymous_");
    md5_hex(out);
    return intern(out);
}

// AnonNameRegex: ^_ZTS.*N[1-9][0-9]*_GLOBAL__N
fn tys_anon_name_match(s: const u8[:]) -> bool {
    if s.len < 4 || s[0..4] != "_ZTS" { return false; }
    var start: i64 = 4;
    while start < s.len {
        if s[start] == 78 {
            var k = start + 1;
            if k < s.len && s[k] >= 49 && s[k] <= 57 {
                while k < s.len && s[k] >= 48 && s[k] <= 57 { k++; }
                if s.len - k >= 10 && s[k..k + 10] == "_GLOBAL__N" { return true; }
            }
        }
        start++;
    }
    return false;
}

// StructType::get(C, Elts): a literal, not packed
fn tys_struct_of(es: const i32[:]) -> i32 {
    let at = ints.len as i32;
    for e in es { ints.push(e); }
    return ty_struct_run(at, es.len, false);
}

// new GlobalVariable(TDTy, true, Linkage, TD, Name) (address space 0) + M.insertGlobalVariable; the comdat and
// appendToUsed for the linkonce_odr ones
fn tys_new_descriptor(m: i32, ty: i32, init: i32, name: const u8[:], comdat: bool) -> i32 {
    let gv = ig_new_gvar(m, ty, true, if comdat { LK_LINKONCE_ODR } else { LK_INTERNAL }, init, 0, 0);
    module_append_global(gv);
    set_name(gv, name);
    if comdat {
        if tys_is_elf { globs[glob_of(gv)].comdat = wpd_get_or_insert_comdat(m, name); }
        lt_append_to_used(m, "llvm.used", [gv]);
    }
    return gv;
}

// M.getNamedValue(Name) as a GlobalVariable
fn tys_named_gvar(m: i32, name: const u8[:]) -> i32 {
    let v = symtab_lookup(modules[m].symtab, intern(name));
    if v >= 0 && vals[v].kind == VK_GVAR { return v; }
    return -1;
}

// The members of the base type descriptors in progress: (descriptor, offset) (a stack, like tys_hbuf)
var tys_mem_gv: i32[>..<];
var tys_mem_off: u64[>..<];

// generateBaseTypeDescriptor(MD, TypeDescriptors, TypeNames, M)
recursive fn tys_gen_base_descriptor(m: i32, md: i32) -> bool {
    if mds[md].nops < 1 { return false; }
    let raw = tys_md_string_op(md, 0);
    if raw == -2 { return false; }
    var name = raw;
    if name == -1 { name = tys_anon_struct_id(md); }
    if name == -1 { return false; }
    tys_tn_set(md, name);
    let enc_id = tys_encode_id(sbytes(name));
    let ex = tys_named_gvar(m, sbytes(enc_id));
    if ex >= 0 { tys_td_set(md, ex); return true; }
    let base = tys_mem_gv.len;
    let n = mds[md].nops as i64;
    var i: i64 = 1;
    while i < n {
        let mn = tys_md_node_op(md, i);
        if mn < 0 { tys_mem_gv.resize(base, 0); tys_mem_off.resize(base, 0); return false; }
        var member = tys_td_find(mn);
        if !tys_td_has(mn) {
            if !tys_gen_base_descriptor(m, mn) { tys_mem_gv.resize(base, 0); tys_mem_off.resize(base, 0); return false; }
            member = tys_td_find(mn);
        }
        let off = tys_md_offset(md, i + 1);
        tys_mem_gv.push(member);
        tys_mem_off.push(off);
        i += 2;
    }
    // [2, member count, [type pointer, offset]..., name]
    let raw_bytes = if raw >= 0 { sbytes(raw) } else { "" };
    var els: i32[>..<] = [];
    for c in raw_bytes { els.push(c_int(T_I8, c as i64)); }
    els.push(c_int(T_I8, 0));
    let name_data = c_aggregate(ty_array(T_I8, els.len), els);
    var tys: i32[>..<] = [];
    var data: i32[>..<] = [];
    let c2 = c_int(tys_intptr, 2);
    tys.push(tys_intptr); data.push(c2);
    let cn = c_int(tys_intptr, (tys_mem_gv.len - base) as i64);
    tys.push(tys_intptr); data.push(cn);
    let comdat = !tys_anon_name_match(raw_bytes);
    for k in tys_mem_gv.len - base {
        let g = tys_mem_gv[base + k];
        tys.push(vals[g].ty); data.push(g);
        let co = c_int(tys_intptr, tys_mem_off[base + k] as i64);
        tys.push(tys_intptr); data.push(co);
    }
    tys.push(vals[name_data].ty); data.push(name_data);
    tys_mem_gv.resize(base, 0);
    tys_mem_off.resize(base, 0);
    let tdty = tys_struct_of(tys);
    let td = c_aggregate(tdty, data);
    let gv = tys_new_descriptor(m, tdty, td, sbytes(enc_id), comdat);
    tys_td_set(md, gv);
    return true;
}

// generateTypeDescriptor(MD, TypeDescriptors, TypeNames, M): a struct tag (element-access) node
fn tys_gen_descriptor(m: i32, md: i32) -> bool {
    if mds[md].nops < 3 { return false; }
    let bn = tys_md_node_op(md, 0);
    if bn < 0 { return false; }
    let an = tys_md_node_op(md, 1);
    if an < 0 { return false; }
    if !tys_td_has(bn) { if !tys_gen_base_descriptor(m, bn) { return false; } }
    let base = tys_td_find(bn);
    if !tys_td_has(an) { if !tys_gen_base_descriptor(m, an) { return false; } }
    let access = tys_td_find(an);
    let off = tys_md_offset(md, 2);
    var enc: u8[>..] = [];
    enc.append(val_name(base));
    enc.append("_o_");
    enc.append(str(off));
    let ex = tys_named_gvar(m, enc);
    if ex >= 0 { tys_td_set(md, ex); return true; }
    // [1, base-type pointer, access-type pointer, offset]
    let tdty = tys_struct_of([tys_intptr, vals[base].ty, vals[access].ty, tys_intptr]);
    let c1 = c_int(tys_intptr, 1);
    let co = c_int(tys_intptr, off as i64);
    let td = c_aggregate(tdty, [c1, base, access, co]);
    let comdat = gv_linkage(base) == LK_LINKONCE_ODR;
    let gv = tys_new_descriptor(m, tdty, td, enc, comdat);
    tys_td_set(md, gv);
    return true;
}

// ---------------------------------------------------------------------------------------------
// IR building helpers

// SplitBlockAndInsertIfThenElse(Cond, SplitBefore, &ThenTerm, &ElseTerm, BranchWeights): (then term, else term)
fn tys_split_if_then_else(cond: i32, before: i32, weights: i32) -> i32, i32 {
    let head = inst_parent(before);
    let fv = block_func(head);
    let sdl = inst_get_md(before, 0);
    let tail = split_block(head, before, "");
    let thenb = create_block_before(fv, tail, "");
    let tbr = create_inst(OP_BR, T_VOID, [tail]);
    block_append_inst(thenb, tbr);
    if sdl >= 0 { inst_set_md(tbr, 0, sdl); }
    let elseb = create_block_before(fv, tail, "");
    let ebr = create_inst(OP_BR, T_VOID, [tail]);
    block_append_inst(elseb, ebr);
    if sdl >= 0 { inst_set_md(ebr, 0, sdl); }
    let hbr = block_terminator(head);
    let nt = create_inst(OP_CONDBR, T_VOID, [cond, thenb, elseb]);
    if weights >= 0 { inst_set_md(nt, MDK_PROF, weights); }
    let odl = inst_get_md(hbr, 0);
    inst_insert_before(nt, hbr);
    if odl >= 0 && inst_get_md(nt, 0) < 0 { inst_set_md(nt, 0, odl); }
    scf_erase(hbr);
    return tbr, ebr;
}

// CreateICmp(P, LHS, RHS, Name) on non-constant operands
fn tys_icmp(p: u8, a: i32, b: i32, name: const u8[:]) -> i32 {
    let iv = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(iv)].pred = p;
    return irb_insert(iv, name, name.len > 0);
}
let TYS_EQ: u8 = 32;
let TYS_NE: u8 = 33;
let TYS_SGE: u8 = 39;

fn tys_call(f: i32, t: i32, argsv: const i32[:]) -> i32 { san_call(f, t, argsv) }

// IRBuilder<> IRB(I): before I, I's debug location, no name prefix
fn tys_irb_before(i: i32) {
    irb_set_before(i);
    irb_set_prefix("");
    irb_prefixed = false;
}

// Module::getOrInsertGlobal(Name, IntptrTy)
fn tys_get_or_insert_global(m: i32, name: const u8[:]) -> i32 {
    let v = symtab_lookup(modules[m].symtab, intern(name));
    if v >= 0 {
        if vals[v].kind != VK_GVAR { tys_fail(str("a non-variable named ", name)); }
        return v;
    }
    let gv = ig_new_gvar(m, tys_intptr, false, LK_EXTERNAL, -1, 0, dl_globals_as);
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

// getShadowBase(F) / getAppMemMask(F): a load at the front of the entry block
fn tys_front_load(f: i32, gname: const u8[:], lname: const u8[:]) -> i32 {
    let m = globs[glob_of(f)].module;
    tys_irb_before(block_first(func_entry(f)));
    let g = tys_get_or_insert_global(m, gname);
    return irb_load(tys_intptr, g, dl_align(tys_intptr, true), false, lname, true);
}
fn tys_get_shadow_base(f: i32) -> i32 { tys_front_load(f, "__tysan_shadow_memory_address", "shadow.base") }
fn tys_get_app_mem_mask(f: i32) -> i32 { tys_front_load(f, "__tysan_app_memory_mask", "app.mem.mask") }

// convertToShadowDataInt(IRB, Ptr, IntptrTy, PtrShift, ShadowBase, AppMemMask)
fn tys_shadow_data_int(p: i32, sb: i32, amm: i32, named: bool) -> i32 {
    let pi = irb_cast(OP_PTRTOINT, p, tys_intptr, "app.ptr.int", named);
    let ma = irb_binop(OP_AND, pi, amm, "app.ptr.masked", named);
    let sc = c_int(tys_intptr, tys_ptr_shift);
    let sh = irb_binop(OP_SHL, ma, sc, "app.ptr.shifted", named);
    return irb_binop(OP_ADD, sh, sb, "shadow.ptr.int", named);
}

// MDBuilder::createBranchWeights(1, 100000)
fn tys_unlikely_bw() -> i32 {
    let a = md_string("branch_weights");
    let b = md_value(c_int(T_I32, 1));
    let c = md_value(c_int(T_I32, 100000));
    return md_get(MK_TUPLE, -1, [a, b, c], false);
}

// The SetType lambda of instrumentWithShadowUpdate
fn tys_set_type(td: i32, sd: i32, sdi: i32, size: u64) {
    let pt = ty_ptr(0);
    let al = dl_align(pt, true);
    irb_store(td, sd, al, false);
    var i: u64 = 1;
    while i < size {
        let oc = c_int(tys_intptr, (i << (tys_ptr_shift as u64)) as i64);
        let off = irb_binop(OP_ADD, sdi, oc, str("shadow.byte.", i, ".offset"), true);
        let bad = irb_cast(OP_INTTOPTR, off, pt, str("shadow.byte.", i, ".ptr"), true);
        let neg = c_int(tys_intptr, 0 - (i as i64));
        let btd = irb_cast(OP_INTTOPTR, neg, pt, str("bad.descriptor", i), true);
        irb_store(btd, bad, al, false);
        i++;
    }
}

// (inttoptr (add ShadowDataInt, i << PtrShift)): the unnamed address of the shadow of byte i
fn tys_shadow_byte_ptr(sdi: i32, i: u64) -> i32 {
    let oc = c_int(tys_intptr, (i << (tys_ptr_shift as u64)) as i64);
    let a = irb_binop(OP_ADD, sdi, oc, "", false);
    return irb_cast(OP_INTTOPTR, a, ty_ptr(0), "", false);
}

// instrumentWithShadowUpdate(IRB, TBAAMD, Ptr, AccessSize, IsRead, IsWrite, ShadowBase, AppMemMask, ForceSetType,
// SanitizeFunction, TypeDescriptors, DL); the builder is positioned by the caller
fn tys_instrument_with_shadow_update(tbaa: i32, p: i32, size: u64, is_read: bool, is_write: bool, sb: i32, amm: i32,
                                     force_set_type: bool, sanitize: bool) -> bool {
    let pt = ty_ptr(0);
    var tdgv = c_null(pt);
    if tbaa >= 0 {
        // TypeDescriptors[TBAAMD]: a missing entry is a null GlobalVariable *
        let g = tys_td_find(tbaa);
        if g < 0 { tys_fail("an access whose TBAA tag has no type descriptor"); }
        tdgv = g;
    }
    let td = irb_bitcast(tdgv, pt);
    let flags_v: i64 = (if is_read { 1 } else { 0 }) | (if is_write { 2 } else { 0 });
    if tys_outline {
        if !force_set_type && (!tys_writes_always_set_type || is_read) {
            let sf = if sanitize { c_true() } else { c_false() };
            let sz = c_int(T_I64, size as i64);
            let fl = c_int(T_I32, flags_v);
            tys_call(tys_swu_f, tys_swu_t, [p, td, sf, sz, fl]);
        } else if force_set_type || is_write {
            let sz = c_int(T_I64, size as i64);
            tys_call(tys_sst_f, tys_sst_t, [p, td, sz]);
        }
        return true;
    }
    let sdi = tys_shadow_data_int(p, sb, amm, true);
    let sd = irb_cast(OP_INTTOPTR, sdi, pt, "shadow.ptr", true);
    if force_set_type || (tys_writes_always_set_type && is_write) {
        tys_set_type(td, sd, sdi, size);
        return true;
    }
    let ubw = tys_unlikely_bw();
    let al = dl_align(pt, true);
    let nullp = c_null(pt);
    if !sanitize {
        let ltd = irb_load(pt, sd, al, false, "shadow.desc", true);
        let ncmp = tys_icmp(TYS_EQ, ltd, nullp, "desc.set");
        let term = split_block_and_insert_if_then(ncmp, irb_pos, false, ubw);
        tys_irb_before(term);
        set_name(inst_parent(term), "set.type");
        tys_set_type(td, sd, sdi, size);
        return true;
    }
    let flags = c_int(T_I32, flags_v);
    let ltd = irb_load(pt, sd, al, false, "shadow.desc", true);
    let bad_cmp = tys_icmp(TYS_NE, ltd, td, "bad.desc");
    let bad_term, good_term = tys_split_if_then_else(bad_cmp, irb_pos, ubw);
    tys_irb_before(bad_term);
    let null_cmp = tys_icmp(TYS_EQ, ltd, nullp, "");
    let null_term, mismatch_term = tys_split_if_then_else(null_cmp, irb_pos, -1);
    tys_irb_before(null_term);
    let size_v = c_int(T_I32, size as i64);
    var not_all_unk = c_false();
    var i: u64 = 1;
    while i < size {
        let usd = tys_shadow_byte_ptr(sdi, i);
        let ild = irb_load(pt, usd, al, false, "", false);
        let nn = tys_icmp(TYS_NE, ild, nullp, "");
        not_all_unk = irb_binop(OP_OR, not_all_unk, nn, "", false);
        i++;
    }
    let before_set = irb_pos;
    let but = split_block_and_insert_if_then(not_all_unk, before_set, false, ubw);
    tys_irb_before(but);
    let p1 = irb_bitcast(p, pt);
    tys_call(tys_check_f, tys_check_t, [p1, size_v, td, flags]);
    tys_irb_before(before_set);
    tys_set_type(td, sd, sdi, size);
    tys_irb_before(mismatch_term);
    let p2 = irb_bitcast(p, pt);
    tys_call(tys_check_f, tys_check_t, [p2, size_v, td, flags]);
    tys_irb_before(good_term);
    var not_all_bad = c_false();
    i = 1;
    while i < size {
        let bsd = tys_shadow_byte_ptr(sdi, i);
        let ld = irb_load(pt, bsd, al, false, "", false);
        let ild = irb_cast(OP_PTRTOINT, ld, tys_intptr, "", false);
        let z = c_int(tys_intptr, 0);
        let ge = tys_icmp(TYS_SGE, ild, z, "");
        not_all_bad = irb_binop(OP_OR, not_all_bad, ge, "", false);
        i++;
    }
    let bit = split_block_and_insert_if_then(not_all_bad, irb_pos, false, ubw);
    tys_irb_before(bit);
    let p3 = irb_bitcast(p, pt);
    tys_call(tys_check_f, tys_check_t, [p3, size_v, td, flags]);
    return true;
}

// ---------------------------------------------------------------------------------------------
// Memory type resets

// CreateZExtOrTrunc(V, DestTy)
fn tys_zext_or_trunc(v: i32, t: i32) -> i32 {
    let vb = ty_bits(vals[v].ty);
    let tb = ty_bits(t);
    if vb < tb { return irb_cast(OP_ZEXT, v, t, "", false); }
    if vb > tb { return irb_cast(OP_TRUNC, v, t, "", false); }
    return v;
}

// IRBuilderBase::CreateAllocationSize(DestTy, AI)
fn tys_allocation_size(t: i32, ai: i32) -> i32 {
    let at = insts[inst_of(ai)].ty2;
    let min = dl_alloc_size(at);
    var size = c_int(t, min);
    if dl_ty_scalable(at) && min != 0 {
        // CreateTypeSize -> CreateVScaleMultiple: vscale, times the minimum with nuw
        let none: i32[0] = [];
        let vs = irb_intrinsic_call(IID_vscale as i64, [t], none[..], []);
        size = vs;
        if min != 1 {
            let mc = c_int(t, min);
            let mul = create_inst(OP_MUL, t, [vs, mc]);
            insts[inst_of(mul)].flags = FL_NUW;
            size = irb_insert(mul, "", false);
        }
    }
    let n = op(ai, 0);
    if !(is_cint(n) && cint_lo(n) == 1 && ty_bits(vals[n].ty) <= 64) {
        let nz = tys_zext_or_trunc(n, t);
        size = irb_binop(OP_MUL, nz, size, "", false);
    }
    return size;
}

// (add (shl (and (ptrtoint P), AppMemMask), PtrShift), ShadowBase) as an unnamed inttoptr
fn tys_shadow_ptr_unnamed(p: i32, sb: i32, amm: i32) -> i32 {
    let sdi = tys_shadow_data_int(p, sb, amm, false);
    return irb_cast(OP_INTTOPTR, sdi, ty_ptr(0), "", false);
}

// instrumentMemInst(V, ShadowBase, AppMemMask, DL)
fn tys_instrument_mem_inst(v: i32, sb0: i32, amm0: i32) -> bool {
    var sb = sb0;
    var amm = amm0;
    var f: i32 = -1;
    irb_set_prefix("");
    irb_prefixed = false;
    if vals[v].kind == VK_ARG {
        f = args_parent[vals[v].sub];
        let bb = func_entry(f);
        // getFirstInsertionPt (head bit), then past ShadowBase and AppMemMask
        var ip = block_first(bb);
        while ip >= 0 && (iop(ip) == OP_PHI || inst_is_eh_pad(ip)) { ip = inst_next(ip); }
        var head = true;
        if ip >= 0 && sb >= 0 && comes_before(ip, sb) { ip = inst_next(sb); head = false; }
        if ip >= 0 && amm >= 0 && comes_before(ip, amm) { ip = inst_next(amm); head = false; }
        irb_set_at(bb, ip, head);
        if ip < 0 { irb_dl = -1; }
    } else {
        f = block_func(inst_parent(v));
        irb_set_before(v);
    }
    var dest: i32 = -1;
    var size: i32 = -1;
    var src: i32 = -1;
    var needs_memmove = false;
    if vals[v].kind == VK_ARG {
        dest = v;
        let a = aset_find(arg_attrs(v), AK_ByVal);
        let bt = attrs[a].ty;
        if dl_ty_scalable(bt) { tys_fail("a byval argument of a scalable type"); }
        size = c_int(tys_intptr, dl_alloc_size(bt));
    } else {
        let id = call_iid(v);
        if iop(v) == OP_CALL && is_mem_intrinsic_id(id) {
            if ptr_as(vals[op(v, 0)].ty) != 0 { return false; }
            dest = strip_pointer_casts(op(v, 0));
            size = op(v, 2);
            if id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove {
                if ptr_as(vals[op(v, 1)].ty) == 0 {
                    src = strip_pointer_casts(op(v, 1));
                    needs_memmove = id == IID_memmove;
                }
            }
        } else if id == IID_lifetime_start || id == IID_lifetime_end {
            let ai = op(v, 0);
            if !is_inst_op(ai, OP_ALLOCA) { return false; }
            size = tys_allocation_size(tys_intptr, ai);
            dest = ai;
        } else if is_inst_op(v, OP_ALLOCA) {
            let nx = inst_next(v);
            irb_set_before(nx);
            // SetInstDebugLocation(I): the builder's location (the next instruction's) goes onto the alloca
            if irb_dl >= 0 { inst_set_md(v, 0, irb_dl); }
            size = tys_allocation_size(tys_intptr, v);
            dest = v;
        } else {
            return false;
        }
    }
    let pt = ty_ptr(0);
    if tys_outline {
        if src < 0 { src = c_null(pt); }
        let s64 = tys_zext_or_trunc(size, T_I64);
        let mm = if needs_memmove { c_true() } else { c_false() };
        tys_call(tys_mem_f, tys_mem_t, [dest, src, s64, mm]);
        return true;
    }
    if sb < 0 || amm < 0 {
        // getShadowBase / getAppMemMask move the builder; restore it afterwards
        let sbb = irb_bb; let spos = irb_pos; let shead = irb_head; let sdl = irb_dl;
        if sb < 0 { sb = tys_get_shadow_base(f); }
        if amm < 0 { amm = tys_get_app_mem_mask(f); }
        irb_bb = sbb; irb_pos = spos; irb_head = shead; irb_dl = sdl;
        irb_set_prefix(""); irb_prefixed = false;
    }
    let sd = tys_shadow_ptr_unnamed(dest, sb, amm);
    let al: i64 = 1 << tys_ptr_shift;
    let shc = c_int(vals[size].ty, tys_ptr_shift);
    if src < 0 {
        let len = irb_binop(OP_SHL, size, shc, "", false);
        let z = c_int(T_I8, 0);
        irb_memset(sd, z, len, al, false);
        return true;
    }
    let ssd = tys_shadow_ptr_unnamed(src, sb, amm);
    let len = irb_binop(OP_SHL, size, shc, "", false);
    if needs_memmove {
        let a1 = align_attr_set(al);
        let a2 = align_attr_set(al);
        let t1: i32 = vals[sd].ty;
        let t2: i32 = vals[ssd].ty;
        let t3: i32 = vals[len].ty;
        let fv = c_false();
        irb_intrinsic_call(IID_memmove, [t1, t2, t3], [sd, ssd, len, fv], [a1, a2]);
    } else {
        irb_memcpy(sd, al, ssd, al, len, false);
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// Functions

var tys_accesses: i32[>..<];
var tys_tbaas: i32[>..<];
var tys_resets: i32[>..<];

fn tys_access_ptr(i: i32) -> i32 { if iop(i) == OP_STORE { op(i, 1) } else { op(i, 0) } }
// MemoryLocation::get(I).Size: the store size of the accessed type
fn tys_access_size(i: i32) -> u64 {
    let o = iop(i);
    var t = vals[i].ty;
    if o == OP_STORE { t = vals[op(i, 0)].ty; }
    else if o == OP_CMPXCHG { t = vals[op(i, 2)].ty; }
    else if o == OP_ATOMICRMW { t = vals[op(i, 1)].ty; }
    return dl_store_size(t) as u64;
}

// collectMemAccessInfo(F, TLI, MemoryAccesses, TBAAMetadata, MemTypeResetInsts)
fn tys_collect(f: i32) {
    tys_accesses.clear();
    tys_tbaas.clear();
    tys_resets.clear();
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let o = iop(i);
            if inst_get_md(i, MDK_NOSANITIZE) >= 0 {
                // inserted by another instrumentation
            } else if o == OP_LOAD || o == OP_STORE || o == OP_CMPXCHG || o == OP_ATOMICRMW {
                let p = tys_access_ptr(i);
                if !ce_is_swift_error(p) && ptr_as(vals[p].ty) == 0 {
                    let tag = inst_get_md(i, MDK_TBAA);
                    if tag >= 0 {
                        var seen = false;
                        for x in tys_tbaas { if x == tag { seen = true; } }
                        if !seen { tys_tbaas.push(tag); }
                    }
                    tys_accesses.push(i);
                }
            } else if o == OP_CALL || o == OP_INVOKE {
                if o == OP_CALL { tsn_maybe_mark_nobuiltin(i); }
                let id = call_iid(i);
                if (o == OP_CALL && is_mem_intrinsic_id(id)) || id == IID_lifetime_start || id == IID_lifetime_end {
                    tys_resets.push(i);
                }
            } else if o == OP_ALLOCA {
                tys_resets.push(i);
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// TypeSanitizer::sanitizeFunction(F, TLI)
fn tys_sanitize_function(f: i32) -> bool {
    if func_is_decl(f) { return false; }
    if f == tys_ctor_f || f == tys_globals_fn { return false; }
    tys_initialize_callbacks();
    let m = globs[glob_of(f)].module;
    tli_cur_fn = f;
    tli_init(m);
    tys_collect(f);
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        if arg_has_attr(a, AK_ByVal) { tys_resets.push(a); }
    }
    tys_maps_clear();
    var res = false;
    for md in tys_tbaas {
        if tys_td_has(md) { continue; }
        if !tys_gen_descriptor(m, md) { return res; }
        res = true;
    }
    let sanitize = func_has_fn_attr(f, AK_SanitizeType);
    let none_needed = tys_resets.len == 0 && tys_accesses.len == 0;
    let sb = if none_needed { -1 } else { tys_get_shadow_base(f) };
    let amm = if none_needed { -1 } else { tys_get_app_mem_mask(f) };
    for i in tys_accesses {
        tys_irb_before(i);
        let p = tys_access_ptr(i);
        let size = tys_access_size(i);
        let rd = inst_may_read_memory(i);
        let wr = inst_may_write_memory(i);
        if tys_instrument_with_shadow_update(inst_get_md(i, MDK_TBAA), p, size, rd, wr, sb, amm, false, sanitize) { res = true; }
    }
    for v in tys_resets { if tys_instrument_mem_inst(v, sb, amm) { res = true; } }
    irb_dl = -1;
    return res;
}

// TypeSanitizer::instrumentGlobals(M)
fn tys_instrument_globals(m: i32) {
    tys_globals_fn = -1;
    var nm: i64 = -1;
    for x, k in named_mds { if x.module == m && sbytes(x.name) == "llvm.tysan.globals" { nm = k; } }
    if nm < 0 { return; }
    let none: i32[0] = [];
    let fty = ty_func_of(T_VOID, none[..], false);
    if symtab_lookup(modules[m].symtab, intern("__tysan_set_globals_types")) >= 0 {
        tys_fail("a module that already has a value named __tysan_set_globals_types");
    }
    let f = ig_new_function(m, fty, LK_INTERNAL, dl_prog_as);
    module_append_global(f);
    set_name(f, "__tysan_set_globals_types");
    func_update_iid(f);
    let bb = create_block_after(f, -1, "");
    globs[glob_of(f)].is_decl = 0;
    block_append_inst(bb, create_inst(OP_RET, T_VOID, []));
    tys_globals_fn = f;
    let sb = tys_get_shadow_base(f);
    let amm = tys_get_app_mem_mask(f);
    tys_maps_clear();
    let n = named_mds[nm].nops as i64;
    for k in n {
        let gmd = md_ops[named_mds[nm].ops + k];
        if gmd < 0 || mds[gmd].nops < 2 { tys_fail("an llvm.tysan.globals entry with fewer than two operands"); }
        let o0 = md_op(gmd, 0);
        if o0 < 0 || mds[o0].kind != MK_VALUE || vals[mds[o0].extra].kind != VK_GVAR { continue; }
        let gv = mds[o0].extra;
        let tbaa = md_op(gmd, 1);
        if tbaa < 0 || !md_is_node(tbaa) { tys_fail("an llvm.tysan.globals entry whose type is not a node"); }
        if !tys_gen_base_descriptor(m, tbaa) { continue; }
        if ptr_as(vals[gv].ty) != 0 { tys_fail("an llvm.tysan.globals entry for a global outside address space 0"); }
        tys_irb_before(block_terminator(func_entry(f)));
        let size = dl_store_size(globs[glob_of(gv)].vty) as u64;
        tys_instrument_with_shadow_update(tbaa, gv, size, false, false, sb, amm, true, false);
    }
    tys_irb_before(block_terminator(func_entry(tys_ctor_f)));
    tys_call(f, fty, none[..]);
}

// TypeSanitizerPass::run(M, MAM)
fn tysan_run(m: i32) -> u32 {
    tys_outline = flag_bool("tysan-outline-instrumentation", true);
    tys_writes_always_set_type = flag_bool("tysan-writes-always-set-type", false);
    let verify = flag_bool("tysan-verify-outlined-instrumentation", false);
    if symtab_lookup(modules[m].symtab, intern("tysan.module_ctor")) >= 0 {
        tys_fail("a module that already has a value named tysan.module_ctor");
    }
    let none: i32[0] = [];
    let ctor = san_create_ctor_and_init(m, "tysan.module_ctor", "__tysan_init", none[..], none[..], false);
    tys_init(m);
    tys_instrument_globals(m);
    san_append_to_global_array(m, "llvm.global_ctors", ctor, 0, -1);
    var f = modules[m].first_func;
    while f >= 0 {
        tys_sanitize_function(f);
        if verify && tys_outline {
            tys_outline = false;
            tys_sanitize_function(f);
            tys_outline = true;
        }
        f = globs[glob_of(f)].next;
    }
    irb_dl = -1;
    return PA_NONE;
}
