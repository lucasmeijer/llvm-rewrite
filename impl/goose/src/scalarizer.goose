// Scalarizer: port of llvm/lib/Transforms/Scalar/Scalarizer.cpp (ScalarizerPass, ScalarizerVisitor, Scatterer,
// concatenate, VectorSplit/VectorLayout).
//
// The ScatterMap (std::map<pair<Value *, Type *>, ValueVector>) is a hash map from (value id, split type id) to an
// entry of sz_ents; an entry's ValueVector is a run in sz_pool (-1 = nullptr), moved to the end of the pool when
// it grows, so the entry id is the stable pointer the GatherList and the Scatterers keep. A Scatterer without a
// cache (its local Tmp vector) gets an entry that isn't in the map. PotentiallyDeadInstrs are WeakTrackingVHs
// (wvh.goose). The IRBuilder<> (ConstantFolder) is sroa.goose's irb_* plus the folds it doesn't have.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import intrinsics;
import autoupgrade;
import constfold;
import cfold;
import datalayout;
import domtree;
import analyses;
import scev;
import wvh;
import local;
import instsimplify;
import vecutils;
import sroa;
import loads;
import pm;

struct SzSplit { ok: bool, vecty: i32, npacked: i64, nfrag: i64, splitty: i32, remty: i32 }
fn sz_none() -> SzSplit { SzSplit { ok: false, vecty: -1, npacked: 0, nfrag: 0, splitty: -1, remty: -1 } }
fn sz_frag_ty(vs: SzSplit, i: i64) -> i32 { if vs.remty >= 0 && i == vs.nfrag - 1 { vs.remty } else { vs.splitty } }

struct SzEnt { at: i64, n: i64 }
var sz_ents: SzEnt[>..<];
var sz_pool: i32[>..<];
var sz_map = hm_new();                  // (value << 16 | type) -> entry
struct SzGather { op: i32, ent: i32 }
var sz_gathered: SzGather[>..<];
var sz_scalarized: bool = false;
var sz_dead_h: i32[>..<];               // PotentiallyDeadInstrs (WeakTrackingVH handles)

var sz_var_ie: bool = true;             // ScalarizeVariableInsertExtract
var sz_load_store: bool = false;        // ScalarizeLoadStore
var sz_min_bits: i64 = 0;               // ScalarizeMinBits

fn sz_not_ported(what: const u8[:]) { fatal(str("Scalarizer: ", what, " is not ported yet")); }

fn sz_new_ent(n: i64) -> i32 {
    let e = sz_ents.len as i32;
    sz_ents.push(SzEnt { at: sz_pool.len, n: n });
    for k in n { sz_pool.push(-1); }
    return e;
}
fn sz_get(e: i32, k: i64) -> i32 { sz_pool[sz_ents[e].at + k] }
fn sz_put(e: i32, k: i64, v: i32) { sz_pool[sz_ents[e].at + k] = v; }
fn sz_len(e: i32) -> i64 { sz_ents[e].n }
// ValueVector::resize(n, nullptr) (only grows here)
fn sz_resize(e: i32, n: i64) {
    let old = sz_ents[e];
    if n <= old.n { sz_ents[e].n = n; return; }
    let at = sz_pool.len;
    for k in old.n { let x = sz_pool[old.at + k]; sz_pool.push(x); }
    for k in n - old.n { sz_pool.push(-1); }
    sz_ents[e] = SzEnt { at: at, n: n };
}
// Scattered[{V, Ty}] (default-constructed empty vector)
fn sz_scattered(v: i32, t: i32) -> i32 {
    let key = ((v as u64) << 16) | (t as u64);
    let e = hm_get(sz_map, key, -1);
    if e >= 0 { return e as i32; }
    let ne = sz_new_ent(0);
    hm_put(sz_map, key, ne as i64);
    return ne;
}
fn sz_dead_push(v: i32) { sz_dead_h.push(wvh_new(v, WVH_WEAK_TRACKING)); }

// ---------------------------------------------------------------- IRBuilder<> (ConstantFolder) additions

fn sz_irb_at(bb: i32, it: i32, head: bool) { irb_dl = -1; irb_set_at(bb, it, head); }
fn sz_irb_before(i: i32) { irb_set_before(i); }

fn sz_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let f = cf_compare(p, a, b);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_ICMP, cmp_result_ty(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, name, true);
}
fn sz_fcmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let f = cf_compare(p, a, b);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_FCMP, cmp_result_ty(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, name, true);
}
fn sz_unop(o: i64, a: i32, name: const u8[:]) -> i32 {
    if is_constant(a) {
        let f = cf_unary(o, a);
        if f >= 0 { return f; }
    }
    let c = create_inst(o, vals[a].ty, [a]);
    return irb_insert(c, name, true);
}
fn sz_select(c: i32, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(c) && is_constant(a) && is_constant(b) {
        let f = cf_select(c, a, b);
        if f >= 0 { return f; }
    }
    let iv = create_inst(OP_SELECT, vals[a].ty, [c, a, b]);
    return irb_insert(iv, name, true);
}
fn sz_freeze(a: i32, name: const u8[:]) -> i32 {
    let iv = create_inst(OP_FREEZE, vals[a].ty, [a]);
    return irb_insert(iv, name, true);
}
fn sz_insertvalue(agg: i32, v: i32, idx: i32, name: const u8[:]) -> i32 {
    if is_constant(agg) && is_constant(v) {
        let f = cf_insertvalue(agg, v, [idx]);
        if f >= 0 { return f; }
    }
    return irb_insertvalue(agg, v, [idx], name);
}
// CreateCall(Function *, Args, Name)
fn sz_call(f: i32, argsv: const i32[:], name: const u8[:]) -> i32 {
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    return irb_insert(iv, name, true);
}

fn sz_name(base: i32, suffix: const u8[:], k: i64) -> u8[>..] {
    var nm: u8[>..] = [];
    nm.append(val_name(base));
    nm.append(suffix);
    nm.append(str(k));
    return nm;
}

// ---------------------------------------------------------------- helpers

fn sz_is_fvec(t: i32) -> bool { types[t].kind == TK_FVEC }

fn sz_struct_of_matching_fixed_vectors(t: i32) -> bool {
    if !ty_is_struct(t) { return false; }
    let n = ty_count(t);
    if n < 1 { return false; }
    let v0 = ty_field(t, 0);
    if !sz_is_fvec(v0) { return false; }
    let sz = ty_count(v0);
    for k in 1..n {
        let vk = ty_field(t, k);
        if !sz_is_fvec(vk) || ty_count(vk) != sz { return false; }
    }
    return true;
}

// Type::getScalarSizeInBits (byte types bN included)
fn sz_scalar_bits(t: i32) -> i64 {
    let s = ty_scalar(t);
    if ty_kind(s) == TK_BYTE { return ty_bits(s); }
    return ty_scalar_bits(s);
}
// Type::getPrimitiveSizeInBits
fn sz_prim_bits(t: i32) -> i64 {
    if ty_is_vector(t) { return ty_count(t) * sz_scalar_bits(t); }
    return sz_scalar_bits(t);
}

// BasicBlock::getFirstInsertionPt
fn sz_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}

// getVectorSplit(Ty)
fn sz_get_vector_split(t: i32) -> SzSplit {
    var s = sz_none();
    if !sz_is_fvec(t) { return s; }
    s.vecty = t;
    let ne = ty_count(t);
    let et = ty_elem(t);
    if ne == 1 || ty_kind(et) == TK_PTR || 2 * sz_scalar_bits(et) > sz_min_bits {
        s.npacked = 1;
        s.nfrag = ne;
        s.splitty = et;
    } else {
        s.npacked = sz_min_bits / sz_scalar_bits(et);
        if s.npacked >= ne { return sz_none(); }
        s.nfrag = (ne + s.npacked - 1) / s.npacked;
        s.splitty = ty_vector(et, s.npacked, false);
        let rem = ne % s.npacked;
        if rem > 1 { s.remty = ty_vector(et, rem, false); }
        else if rem == 1 { s.remty = et; }
    }
    s.ok = true;
    return s;
}

// concatenate(Builder, Fragments, VS, Name)
fn sz_concatenate(frags: const i32[:], vs: SzSplit, name: const u8[:]) -> i32 {
    let ne = ty_count(vs.vecty);
    var ext: i32[>..<] = [];
    var ins: i32[>..<] = [];
    if vs.npacked > 1 {
        for k in ne { ext.push(if k < vs.npacked { k as i32 } else { -1 }); }
        for k in ne { ins.push(k as i32); }
    }
    var res = c_poison(vs.vecty);
    for i in vs.nfrag {
        var frag = frags[i];
        var np = vs.npacked;
        if i == vs.nfrag - 1 && vs.remty >= 0 {
            if sz_is_fvec(vs.remty) { np = ty_count(vs.remty); } else { np = 1; }
        }
        var nm: u8[>..] = [];
        nm.append(name);
        nm.append(".upto");
        nm.append(str(i));
        if np == 1 {
            res = irb_insertelement(res, frag, c_int(T_I64, i * vs.npacked), nm);
        } else {
            if np < vs.npacked {
                // ExtendMask.truncate(NumPacked); ExtendMask.resize(NumElements, -1)
                for k in np..ne { ext[k] = -1; }
            }
            frag = irb_shuffle(frag, -1, ext, "", false);
            if i == 0 {
                res = frag;
            } else {
                for j in np { ins[i * vs.npacked + j] = (ne + j) as i32; }
                res = irb_shuffle(res, frag, ins, nm, true);
                for j in np { ins[i * vs.npacked + j] = (i * vs.npacked + j) as i32; }
            }
        }
    }
    return res;
}

// ---------------------------------------------------------------- Scatterer

struct SzScat { bb: i32, pos: i32, head: bool, v: i32, vs: SzSplit, is_ptr: bool, ent: i32 }

fn sz_scat_new(bb: i32, pos: i32, head: bool, v: i32, vs: SzSplit, cache: i32) -> SzScat {
    let isp = ty_kind(vals[v].ty) == TK_PTR;
    var e = cache;
    if e < 0 {
        e = sz_new_ent(vs.nfrag);
    } else {
        if !(sz_len(e) == 0 || vs.nfrag == sz_len(e) || isp) { fatal("internal: Scalarizer: inconsistent vector sizes"); }
        if vs.nfrag > sz_len(e) { sz_resize(e, vs.nfrag); }
    }
    return SzScat { bb: bb, pos: pos, head: head, v: v, vs: vs, is_ptr: isp, ent: e };
}

// Scatterer::operator[](Frag)
fn sz_at(s: SzScat&, frag: i64) -> i32 {
    let e = s.ent;
    let cur = sz_get(e, frag);
    if cur >= 0 { return cur; }
    sz_irb_at(s.bb, s.pos, s.head);
    if s.is_ptr {
        if frag == 0 { sz_put(e, frag, s.v); }
        else {
            let nm = sz_name(s.v, ".i", frag);
            sz_put(e, frag, irb_gep(s.vs.splitty, s.v, [c_int(T_I32, frag)], 0, nm, true));
        }
        return sz_get(e, frag);
    }
    let fty = sz_frag_ty(s.vs, frag);
    if sz_is_fvec(fty) {
        var mask: i32[>..<] = [];
        for j in ty_count(fty) { mask.push((frag * s.vs.npacked + j) as i32); }
        let nm = sz_name(s.v, ".i", frag);
        sz_put(e, frag, irb_shuffle(s.v, -1, mask, nm, true));
    } else {
        // Search through a chain of InsertElementInsts looking for element Frag.
        loop {
            let ins = s.v;
            if !is_inst(ins) || iop(ins) != OP_INSERTELEMENT { break; }
            let idx = op(ins, 2);
            if !is_cint(idx) || ty_is_vector(vals[idx].ty) { break; }
            let j = cint_lo(idx) as i64;
            s.v = op(ins, 0);
            if frag * s.vs.npacked == j {
                sz_put(e, frag, op(ins, 1));
                return sz_get(e, frag);
            }
            if s.vs.npacked == 1 && sz_get(e, j) < 0 { sz_put(e, j, op(ins, 1)); }
        }
        let nm = sz_name(s.v, ".i", frag);
        sz_put(e, frag, irb_extractelement(s.v, c_int(T_I64, frag * s.vs.npacked), nm));
    }
    return sz_get(e, frag);
}

// ScalarizerVisitor::scatter(Point, V, VS)
fn sz_scatter(point: i32, v: i32, vs: SzSplit) -> SzScat {
    if is_arg(v) {
        let f = args_parent[vals[v].sub];
        let bb = func_entry(f);
        return sz_scat_new(bb, block_first(bb), true, v, vs, sz_scattered(v, vs.splitty));
    }
    if is_inst(v) {
        let vbb = inst_parent(v);
        if !dt_has_node(DT_DOM, vbb) {
            return sz_scat_new(inst_parent(point), point, false, c_poison(vals[v].ty), vs, -1);
        }
        // skipPastPhiNodesAndDbg(std::next(VOp))
        var it = inst_next(v);
        var head = false;
        if it >= 0 && iop(it) == OP_PHI { it = sz_first_insertion_pt(vbb); head = true; }
        return sz_scat_new(vbb, it, head, v, vs, sz_scattered(v, vs.splitty));
    }
    return sz_scat_new(inst_parent(point), point, false, v, vs, -1);
}

// ---------------------------------------------------------------- gather / replaceUses / metadata

fn sz_can_transfer_md(k: i32) -> bool { k == 1 || k == 3 || k == 5 || k == 6 || k == 7 || k == 8 || k == 10 || k == 25 }

// transferMetadataAndIRFlags(Op, CV)
fn sz_transfer_md_and_flags(o: i32, cv: const i32[:]) {
    var mk: i32[>..<] = [];
    var mn: i32[>..<] = [];
    let oi = inst_of(o);
    for k in insts[oi].nmd {
        let kind = md_att[insts[oi].md + 2 * k];
        if kind == 0 { continue; }
        mk.push(kind);
        mn.push(md_att[insts[oi].md + 2 * k + 1]);
    }
    let odl = inst_get_md(o, 0);
    for v in cv {
        if !is_inst(v) { continue; }
        for j in mk.len { if sz_can_transfer_md(mk[j]) { inst_set_md(v, mk[j], mn[j]); } }
        vu_copy_ir_flags(v, o, true);
        if odl >= 0 && inst_get_md(v, 0) < 0 { inst_set_md(v, 0, odl); }
    }
}

// gather(Op, CV, VS)
fn sz_gather(o: i32, cv: const i32[:], vs: SzSplit) {
    sz_transfer_md_and_flags(o, cv);
    let sv = sz_scattered(o, vs.splitty);
    if sz_len(sv) > 0 {
        for i in sz_len(sv) {
            let v = sz_get(sv, i);
            if v < 0 || v == cv[i] { continue; }
            if is_inst(cv[i]) { sz_take_name(cv[i], v); }
            rauw(v, cv[i]);
            sz_dead_push(v);
        }
    }
    // SV = CV
    if cv.len > sz_len(sv) { sz_resize(sv, cv.len); } else { sz_ents[sv].n = cv.len; }
    for i in cv.len { sz_put(sv, i, cv[i]); }
    sz_gathered.push(SzGather { op: o, ent: sv });
}

// replaceUses(Op, CV)
fn sz_replace_uses(o: i32, cv: i32) {
    if cv != o {
        rauw(o, cv);
        sz_dead_push(o);
        sz_scalarized = true;
    }
}

// Value::takeName(V)
fn sz_take_name(dst: i32, src: i32) {
    if dst == src { return; }
    if vals[src].name < 0 { if vals[dst].name >= 0 { set_name(dst, ""); } return; }
    var buf: u8[>..] = [];
    buf.append(sbytes(vals[src].name));
    set_name(src, "");
    if is_constant(dst) { return; }   // getSymTab fails: a constant gets no name, V still loses its own
    set_name(dst, buf);
}

// ---------------------------------------------------------------- visitors

// splitUnary / splitBinary: kind 0 unary operator, 1 freeze, 2 binary operator, 3 icmp, 4 fcmp
fn sz_split_op(i: i32, kind: i64) -> bool {
    let vs = sz_get_vector_split(vals[i].ty);
    if !vs.ok { return false; }
    var ovs = vs;
    if vals[op(i, 0)].ty != vals[i].ty {
        ovs = sz_get_vector_split(vals[op(i, 0)].ty);
        if !ovs.ok || vs.npacked != ovs.npacked { return false; }
    }
    sz_irb_before(i);
    var res: i32[>..<] = [];
    if kind <= 1 {
        var s0 = sz_scatter(i, op(i, 0), ovs);
        for f in vs.nfrag {
            let a = sz_at(s0, f);
            sz_irb_before(i);
            let nm = sz_name(i, ".i", f);
            res.push(if kind == 0 { sz_unop(iop(i), a, nm) } else { sz_freeze(a, nm) });
        }
    } else {
        var s0 = sz_scatter(i, op(i, 0), ovs);
        var s1 = sz_scatter(i, op(i, 1), ovs);
        for f in vs.nfrag {
            let a = sz_at(s0, f);
            let b = sz_at(s1, f);
            sz_irb_before(i);
            let nm = sz_name(i, ".i", f);
            let p = insts[inst_of(i)].pred as i64;
            var r: i32 = -1;
            if kind == 2 { r = irb_binop(iop(i), a, b, nm, true); }
            else if kind == 3 { r = sz_icmp(p, a, b, nm); }
            else { r = sz_fcmp(p, a, b, nm); }
            res.push(r);
        }
    }
    sz_gather(i, res, vs);
    return true;
}

// Intrinsic::isTriviallyScalarizable is set only on DirectX intrinsics (IntrTriviallyScalarizable)
fn sz_is_trivially_scalarizable(id: i32) -> bool {
    if is_trivially_vectorizable(id) { return true; }
    if starts_with(intr_name(id as i64), "llvm.dx.") { sz_not_ported("DirectX intrinsics (Intrinsic::isTriviallyScalarizable)"); }
    return false;
}

fn sz_split_call(ci: i32) -> bool {
    let ct: i32 = vals[ci].ty;
    let all = sz_struct_of_matching_fixed_vectors(ct);
    let vs = if all { sz_get_vector_split(ty_field(ct, 0)) } else { sz_get_vector_split(ct) };
    if !vs.ok { return false; }
    let f = called_function(ci);
    if f < 0 { return false; }
    let id = func_iid(f) as i32;
    if id == 0 || !sz_is_trivially_scalarizable(id) { return false; }
    let na = cb_nargs(ci);
    var scalar_ops: i32[>..<] = [];
    var scats: SzScat[>..<] = [];
    var has_scat: bool[>..<] = [];
    var ovl: i64[>..<] = [];
    for k in na { scalar_ops.push(-1); has_scat.push(false); ovl.push(-1); scats.push(SzScat { bb: -1, pos: -1, head: false, v: -1, vs: sz_none(), is_ptr: false, ent: -1 }); }
    var tys: i32[>..<] = [];
    if vu_overload_type_at_arg(id, -1, true) { tys.push(vs.splitty); }
    if all {
        for k in 1..ty_count(ct) {
            let cvs = sz_get_vector_split(ty_field(ct, k));
            if !cvs.ok || cvs.npacked != vs.npacked { return false; }
            if vu_struct_return_overload_at_field(id, k, true) { tys.push(cvs.splitty); }
        }
    }
    for k in na {
        let a = cb_arg(ci, k);
        let at: i32 = vals[a].ty;
        if sz_is_fvec(at) {
            let ovs = sz_get_vector_split(at);
            if !ovs.ok || ovs.npacked != vs.npacked { return false; }
            scats[k] = sz_scatter(ci, a, ovs);
            has_scat[k] = true;
            if vu_overload_type_at_arg(id, k, true) { ovl[k] = tys.len; tys.push(ovs.splitty); }
        } else {
            scalar_ops[k] = a;
            if vu_overload_type_at_arg(id, k, true) { tys.push(at); }
        }
    }
    var res: i32[>..<] = [];
    var callops: i32[>..<] = [];
    var nf = au_get_declaration(id as i64, tys);
    for i in vs.nfrag {
        let isrem = i == vs.nfrag - 1 && vs.remty >= 0;
        callops.clear();
        if isrem { tys[0] = vs.remty; }
        for j in na {
            if vu_scalar_op_at_arg(id, j, true) {
                callops.push(scalar_ops[j]);
            } else {
                if !has_scat[j] { fatal("internal: Scalarizer: scalar operand of a vector intrinsic"); }
                let x = sz_at(scats[j], i);
                callops.push(x);
                if isrem && ovl[j] >= 0 { tys[ovl[j]] = vals[x].ty; }
            }
        }
        if isrem { nf = au_get_declaration(id as i64, tys); }
        sz_irb_before(ci);
        res.push(sz_call(nf, callops, sz_name(ci, ".i", i)));
    }
    sz_gather(ci, res, vs);
    return true;
}

fn sz_visit_select(si: i32) -> bool {
    let vs = sz_get_vector_split(vals[si].ty);
    if !vs.ok { return false; }
    let c = op(si, 0);
    var cvs = sz_none();
    if sz_is_fvec(vals[c].ty) {
        cvs = sz_get_vector_split(vals[c].ty);
        if !cvs.ok || cvs.npacked != vs.npacked { return false; }
    }
    var s1 = sz_scatter(si, op(si, 1), vs);
    var s2 = sz_scatter(si, op(si, 2), vs);
    var res: i32[>..<] = [];
    if cvs.ok {
        var s0 = sz_scatter(si, c, cvs);
        for i in vs.nfrag {
            let a = sz_at(s0, i);
            let b = sz_at(s1, i);
            let d = sz_at(s2, i);
            sz_irb_before(si);
            res.push(sz_select(a, b, d, sz_name(si, ".i", i)));
        }
    } else {
        for i in vs.nfrag {
            let b = sz_at(s1, i);
            let d = sz_at(s2, i);
            sz_irb_before(si);
            res.push(sz_select(c, b, d, sz_name(si, ".i", i)));
        }
    }
    sz_gather(si, res, vs);
    return true;
}

fn sz_visit_gep(g: i32) -> bool {
    let vs = sz_get_vector_split(vals[g].ty);
    if !vs.ok { return false; }
    let n = nops(g);
    var scalar_ops: i32[>..<] = [];
    var scats: SzScat[>..<] = [];
    for k in n {
        let o = op(g, k);
        let ot: i32 = vals[o].ty;
        if sz_is_fvec(ot) {
            let ovs = sz_get_vector_split(ot);
            if !ovs.ok || ovs.npacked != vs.npacked { return false; }
            scalar_ops.push(-1);
            scats.push(sz_scatter(g, o, ovs));
        } else {
            scalar_ops.push(o);
            scats.push(SzScat { bb: -1, pos: -1, head: false, v: -1, vs: sz_none(), is_ptr: false, ent: -1 });
        }
    }
    var res: i32[>..<] = [];
    let inb = (insts[inst_of(g)].flags & GEP_INBOUNDS) != 0;
    for i in vs.nfrag {
        var sops: i32[>..<] = [];
        for j in n { sops.push(if scalar_ops[j] >= 0 { scalar_ops[j] } else { sz_at(scats[j], i) }); }
        sz_irb_before(g);
        let r = irb_gep(insts[inst_of(g)].ty2, sops[0], sops[1..], 0, sz_name(g, ".i", i), true);
        if inb && is_inst(r) && iop(r) == OP_GEP { insts[inst_of(r)].flags |= GEP_INBOUNDS | GEP_NUSW; }
        res.push(r);
    }
    sz_gather(g, res, vs);
    return true;
}

fn sz_visit_cast(ci: i32) -> bool {
    let dvs = sz_get_vector_split(vals[ci].ty);
    if !dvs.ok { return false; }
    let svs = sz_get_vector_split(vals[op(ci, 0)].ty);
    if !svs.ok || svs.npacked != dvs.npacked { return false; }
    var s0 = sz_scatter(ci, op(ci, 0), svs);
    var res: i32[>..<] = [];
    for i in dvs.nfrag {
        let a = sz_at(s0, i);
        sz_irb_before(ci);
        res.push(irb_cast(iop(ci), a, sz_frag_ty(dvs, i), sz_name(ci, ".i", i), true));
    }
    sz_gather(ci, res, dvs);
    return true;
}

fn sz_visit_bitcast(bci: i32) -> bool {
    let dvs = sz_get_vector_split(vals[bci].ty);
    let svs = sz_get_vector_split(vals[op(bci, 0)].ty);
    if !dvs.ok || !svs.ok || dvs.remty >= 0 || svs.remty >= 0 { return false; }
    let isptr = ty_kind(ty_elem(dvs.vecty)) == TK_PTR;
    var s0 = sz_scatter(bci, op(bci, 0), svs);
    var res: i32[>..<] = [];
    for k in dvs.nfrag { res.push(-1); }
    let dbits = sz_prim_bits(dvs.splitty);
    let sbits = sz_prim_bits(svs.splitty);
    if isptr || dbits == sbits {
        for i in dvs.nfrag {
            let a = sz_at(s0, i);
            sz_irb_before(bci);
            res[i] = irb_cast(OP_BITCAST, a, sz_frag_ty(dvs, i), sz_name(bci, ".i", i), true);
        }
    } else if sbits % dbits == 0 {
        var mid = sz_none();
        mid.ok = true;
        mid.npacked = dvs.npacked;
        mid.nfrag = sbits / dbits;
        mid.vecty = ty_vector(ty_elem(dvs.vecty), mid.npacked * mid.nfrag, false);
        mid.splitty = dvs.splitty;
        var ri: i64 = 0;
        for i in svs.nfrag {
            var v = sz_at(s0, i);
            while is_inst(v) && iop(v) == OP_BITCAST { v = op(v, 0); }
            sz_irb_before(bci);
            var nm: u8[>..] = [];
            nm.append(val_name(v));
            nm.append(".cast");
            v = irb_cast(OP_BITCAST, v, mid.vecty, nm, true);
            var m = sz_scatter(bci, v, mid);
            for j in mid.nfrag { res[ri] = sz_at(m, j); ri++; }
        }
    } else if dbits % sbits == 0 {
        var mid = sz_none();
        mid.ok = true;
        mid.nfrag = dbits / sbits;
        mid.npacked = svs.npacked;
        mid.vecty = ty_vector(ty_elem(svs.vecty), mid.npacked * mid.nfrag, false);
        mid.splitty = svs.splitty;
        var si: i64 = 0;
        var cops: i32[>..<] = [];
        for k in mid.nfrag { cops.push(-1); }
        for i in dvs.nfrag {
            for j in mid.nfrag { cops[j] = sz_at(s0, si); si++; }
            sz_irb_before(bci);
            let nm = sz_name(bci, ".i", i);
            let v = sz_concatenate(cops, mid, nm);
            res[i] = irb_cast(OP_BITCAST, v, sz_frag_ty(dvs, i), nm, true);
        }
    } else {
        return false;
    }
    sz_gather(bci, res, dvs);
    return true;
}

// ConstantInt::get(InsIdx->getType(), I) without ImplicitTrunc: a release build keeps the bits above the width
// (no clearUnusedBits), so an i1 index compares with a ConstantInt that prints `true` for every I >= 1.
fn sz_index_const(t: i32, i: i64) -> i32 {
    let b = ty_bits(t);
    if b >= 63 || i < (1 << b) { return c_int(t, i); }
    if b == 1 { return c_int(t, 1); }
    sz_not_ported("a variable insert/extractelement index type too narrow for the element count");
    return -1;
}

fn sz_visit_insertelement(iei: i32) -> bool {
    let vs = sz_get_vector_split(vals[iei].ty);
    if !vs.ok { return false; }
    var s0 = sz_scatter(iei, op(iei, 0), vs);
    let ne = op(iei, 1);
    let idx = op(iei, 2);
    var res: i32[>..<] = [];
    if is_cint(idx) && !ty_is_vector(vals[idx].ty) {
        let ix = (cint_lo(idx) as i64) & 0xFFFFFFFF;   // unsigned Idx = CI->getZExtValue() (low word in a release build)
        let fr = ix / vs.npacked;
        for i in vs.nfrag {
            if i == fr {
                var packed = vs.npacked > 1;
                if fr == vs.nfrag - 1 && vs.remty >= 0 && !ty_is_vector(vs.remty) { packed = false; }
                if packed {
                    let a = sz_at(s0, i);
                    sz_irb_before(iei);
                    res.push(irb_insertelement(a, ne, c_int(T_I64, ix % vs.npacked), ""));
                } else {
                    res.push(ne);
                }
            } else {
                res.push(sz_at(s0, i));
            }
        }
    } else {
        if !sz_var_ie || vs.npacked > 1 { return false; }
        for i in vs.nfrag {
            sz_irb_before(iei);
            let should = sz_icmp(32, idx, sz_index_const(vals[idx].ty, i), sz_name(idx, ".is.", i));
            let old = sz_at(s0, i);
            sz_irb_before(iei);
            res.push(sz_select(should, ne, old, sz_name(iei, ".i", i)));
        }
    }
    sz_gather(iei, res, vs);
    return true;
}

fn sz_visit_extractvalue(evi: i32) -> bool {
    let o = op(evi, 0);
    let ot: i32 = vals[o].ty;
    if !sz_struct_of_matching_fixed_vectors(ot) { return false; }
    if !(is_inst(o) && iop(o) == OP_CALL) { return false; }
    let f = called_function(o);
    if f < 0 { return false; }
    let id = func_iid(f) as i32;
    if id == 0 || !sz_is_trivially_scalarizable(id) { return false; }
    let vs = sz_get_vector_split(ty_field(ot, 0));
    if !vs.ok { return false; }
    for k in 1..ty_count(ot) {
        let cvs = sz_get_vector_split(ty_field(ot, k));
        if !cvs.ok || cvs.npacked != vs.npacked { return false; }
    }
    var s0 = sz_scatter(evi, o, vs);
    let index = ints[insts[inst_of(evi)].aux];
    var res: i32[>..<] = [];
    for k in s0.vs.nfrag {
        let a = sz_at(s0, k);
        sz_irb_before(evi);
        res.push(irb_extractvalue(a, [index], sz_name(evi, ".elem", index as i64)));
    }
    let avs = sz_get_vector_split(ty_field(ot, index as i64));
    sz_gather(evi, res, avs);
    return true;
}

fn sz_visit_extractelement(eei: i32) -> bool {
    let vs = sz_get_vector_split(vals[op(eei, 0)].ty);
    if !vs.ok { return false; }
    var s0 = sz_scatter(eei, op(eei, 0), vs);
    let idx = op(eei, 1);
    if is_cint(idx) && !ty_is_vector(vals[idx].ty) {
        let ix = (cint_lo(idx) as i64) & 0xFFFFFFFF;   // unsigned Idx = CI->getZExtValue() (low word in a release build)
        if ix < 0 || ix >= ty_count(vs.vecty) { return false; }
        let fr = ix / vs.npacked;
        var r = sz_at(s0, fr);
        var packed = vs.npacked > 1;
        if fr == vs.nfrag - 1 && vs.remty >= 0 && !ty_is_vector(vs.remty) { packed = false; }
        if packed {
            sz_irb_before(eei);
            r = irb_extractelement(r, c_int(T_I64, ix % vs.npacked), "");
        }
        sz_replace_uses(eei, r);
        return true;
    }
    if !sz_var_ie || vs.npacked > 1 { return false; }
    var r = c_poison(ty_elem(vs.vecty));
    for i in vs.nfrag {
        sz_irb_before(eei);
        let should = sz_icmp(32, idx, sz_index_const(vals[idx].ty, i), sz_name(idx, ".is.", i));
        let e = sz_at(s0, i);
        sz_irb_before(eei);
        r = sz_select(should, e, r, sz_name(eei, ".upto", i));
    }
    sz_replace_uses(eei, r);
    return true;
}

fn sz_visit_shuffle(svi: i32) -> bool {
    let vs = sz_get_vector_split(vals[svi].ty);
    let vso = sz_get_vector_split(vals[op(svi, 0)].ty);
    if !vs.ok || !vso.ok || vs.npacked > 1 || vso.npacked > 1 { return false; }
    var s0 = sz_scatter(svi, op(svi, 0), vso);
    var s1 = sz_scatter(svi, op(svi, 1), vso);
    var res: i32[>..<] = [];
    let n0 = s0.vs.nfrag;
    for i in vs.nfrag {
        let sel = ints[insts[inst_of(svi)].aux + i] as i64;
        if sel < 0 { res.push(c_poison(ty_elem(vs.vecty))); }
        else if sel < n0 { res.push(sz_at(s0, sel)); }
        else { res.push(sz_at(s1, sel - n0)); }
    }
    sz_gather(svi, res, vs);
    return true;
}

fn sz_visit_phi(pn: i32) -> bool {
    let vs = sz_get_vector_split(vals[pn].ty);
    if !vs.ok { return false; }
    let n = nops(pn);
    var res: i32[>..<] = [];
    for i in vs.nfrag {
        sz_irb_before(pn);
        res.push(irb_phi(sz_frag_ty(vs, i), n, sz_name(pn, ".i", i)));
    }
    for i in n {
        var s = sz_scatter(pn, phi_value(pn, i), vs);
        let ib = phi_block(pn, i);
        for j in vs.nfrag { let x = sz_at(s, j); phi_add_incoming(res[j], x, ib); }
    }
    sz_gather(pn, res, vs);
    return true;
}

// getVectorLayout(Ty, Alignment, DL)
fn sz_layout_ok(vs: SzSplit) -> bool {
    if dl_size_bits(vs.splitty) != dl_store_size(vs.splitty) * 8 { return false; }
    if vs.remty >= 0 && dl_size_bits(vs.remty) != dl_store_size(vs.remty) * 8 { return false; }
    return true;
}
// commonAlignment(VecAlign, Frag * SplitSize)
fn sz_frag_align(va: i64, off: i64) -> i64 {
    if off == 0 { return va; }
    let lowbit = off & (-off);
    return if lowbit < va { lowbit } else { va };
}

fn sz_visit_load(li: i32) -> bool {
    if !sz_load_store { return false; }
    if !ld_is_simple(li) { return false; }
    let vs = sz_get_vector_split(vals[li].ty);
    if !vs.ok || !sz_layout_ok(vs) { return false; }
    let va = inst_align_sz(li);
    let ss = dl_store_size(vs.splitty);
    var p = sz_scatter(li, op(li, 0), vs);
    var res: i32[>..<] = [];
    for i in vs.nfrag {
        let pi = sz_at(p, i);
        sz_irb_before(li);
        res.push(irb_load(sz_frag_ty(vs, i), pi, sz_frag_align(va, i * ss), false, sz_name(li, ".i", i), true));
    }
    sz_gather(li, res, vs);
    return true;
}

fn sz_visit_store(si: i32) -> bool {
    if !sz_load_store { return false; }
    if !ld_is_simple(si) { return false; }
    let full = op(si, 0);
    let vs = sz_get_vector_split(vals[full].ty);
    if !vs.ok || !sz_layout_ok(vs) { return false; }
    let va = inst_align_sz(si);
    let ss = dl_store_size(vs.splitty);
    var vp = sz_scatter(si, op(si, 1), vs);
    var vv = sz_scatter(si, full, vs);
    var stores: i32[>..<] = [];
    for i in vs.nfrag {
        let v = sz_at(vv, i);
        let p = sz_at(vp, i);
        sz_irb_before(si);
        stores.push(irb_store(v, p, sz_frag_align(va, i * ss), false));
    }
    sz_transfer_md_and_flags(si, stores);
    return true;
}

fn inst_align_sz(i: i32) -> i64 { let a = insts[inst_of(i)].align; return if a == 0 { 1 } else { 1 << (a - 1) as i64 }; }

// InstVisitor::visit
fn sz_visit_inst(i: i32) -> bool {
    let o = iop(i);
    if o == OP_SELECT { return sz_visit_select(i); }
    if o == OP_ICMP { return sz_split_op(i, 3); }
    if o == OP_FCMP { return sz_split_op(i, 4); }
    if o == OP_FNEG { return sz_split_op(i, 0); }
    if o >= OP_ADD && o <= OP_XOR { return sz_split_op(i, 2); }
    if o == OP_GEP { return sz_visit_gep(i); }
    if o == OP_BITCAST { return sz_visit_bitcast(i); }
    if is_cast_op(o) { return sz_visit_cast(i); }
    if o == OP_INSERTELEMENT { return sz_visit_insertelement(i); }
    if o == OP_EXTRACTELEMENT { return sz_visit_extractelement(i); }
    if o == OP_EXTRACTVALUE { return sz_visit_extractvalue(i); }
    if o == OP_SHUFFLEVECTOR { return sz_visit_shuffle(i); }
    if o == OP_PHI { return sz_visit_phi(i); }
    if o == OP_LOAD { return sz_visit_load(i); }
    if o == OP_STORE { return sz_visit_store(i); }
    if o == OP_CALL { return sz_split_call(i); }
    if o == OP_FREEZE { return sz_split_op(i, 1); }
    return false;
}

// finish()
fn sz_finish() -> bool {
    if sz_gathered.len == 0 && hm_count_sz() == 0 && !sz_scalarized { return false; }
    for g in sz_gathered {
        let o = g.op;
        let e = g.ent;
        if vals[o].first_use >= 0 {
            var cv: i32[>..<] = [];
            for k in sz_len(e) { cv.push(sz_get(e, k)); }
            let ot: i32 = vals[o].ty;
            var res: i32 = -1;
            if sz_is_fvec(ot) {
                let bb = inst_parent(o);
                sz_irb_before(o);
                if iop(o) == OP_PHI { irb_set_at(bb, sz_first_insertion_pt(bb), true); }
                let vs = sz_get_vector_split(ot);
                if vs.nfrag != cv.len { fatal("internal: Scalarizer: fragment count mismatch"); }
                var nm: u8[>..] = [];
                nm.append(val_name(o));
                res = sz_concatenate(cv, vs, nm);
                sz_take_name(res, o);
            } else if ty_is_struct(ot) {
                let bb = inst_parent(o);
                sz_irb_before(o);
                if iop(o) == OP_PHI { irb_set_at(bb, sz_first_insertion_pt(bb), true); }
                let ne = ty_count(ot);
                var elem: i32[>..<] = [];     // ElemCV[I][K] at I * cv.len + K
                for i in ne {
                    for c in cv {
                        var nm: u8[>..] = [];
                        nm.append(val_name(o));
                        nm.append(".elem");
                        nm.append(str(i));
                        elem.push(irb_extractvalue(c, [i as i32], nm));
                    }
                }
                res = c_poison(ot);
                for i in ne {
                    let vs = sz_get_vector_split(ty_field(ot, i));
                    if vs.nfrag != cv.len { fatal("internal: Scalarizer: fragment count mismatch"); }
                    var nm: u8[>..] = [];
                    nm.append(val_name(o));
                    let cc = sz_concatenate(elem[i * cv.len..(i + 1) * cv.len], vs, nm);
                    var nm2: u8[>..] = [];
                    nm2.append(val_name(o));
                    nm2.append(".insert");
                    res = sz_insertvalue(res, cc, i as i32, nm2);
                }
            } else {
                if cv.len != 1 || vals[o].ty != vals[cv[0]].ty { fatal("internal: Scalarizer: bad gathered value"); }
                res = cv[0];
                if o == res { continue; }
            }
            rauw(o, res);
        }
        sz_dead_push(o);
    }
    sz_gathered.clear();
    hm_clear(sz_map);
    sz_scalarized = false;
    // RecursivelyDeleteTriviallyDeadInstructionsPermissive(PotentiallyDeadInstrs)
    var dead: i32[>..<] = [];
    for h in sz_dead_h {
        let v = wvh_get(h);
        if v >= 0 && is_inst(v) { dead.push(v); }
    }
    recursively_delete_trivially_dead(dead);
    return true;
}
fn hm_count_sz() -> i64 { sz_map.n }

// ScalarizerPass::run
fn scalarizer_run(fv: i32, var_ie: bool, load_store: bool, min_bits: i64) -> u32 {
    sz_var_ie = var_ie;
    sz_load_store = load_store;
    sz_min_bits = min_bits;
    dt_get(fv, DT_DOM);
    sz_ents.clear();
    sz_pool.clear();
    hm_clear(sz_map);
    sz_gathered.clear();
    sz_scalarized = false;
    let mark = wvh_mark();
    sz_dead_h.clear();
    irb_set_prefix("");
    var rpot: i32[>..<] = [];
    sz_rpo(fv, rpot);
    for bb in rpot {
        var i = block_first(bb);
        while i >= 0 {
            let done = sz_visit_inst(i);
            let nx = inst_next(i);
            if done && vals[i].ty == T_VOID {
                inst_erase_from_parent(i);
                sz_scalarized = true;
            }
            i = nx;
        }
    }
    let changed = sz_finish();
    wvh_release(mark);
    sz_dead_h.clear();
    if !changed { return PA_ALL; }
    return (1 as u32) << A_DOMTREE;
}

// ReversePostOrderTraversal<BasicBlock *>(&F.getEntryBlock())
fn sz_rpo(fv: i32, out: i32[>..<]&) {
    var seen = hm_new();
    var stk: i32[>..<] = [];
    var idx: i64[>..<] = [];
    var po: i32[>..<] = [];
    let entry = func_entry(fv);
    hm_put(seen, entry as u64, 1);
    stk.push(entry);
    idx.push(0);
    while stk.len > 0 {
        let t = stk.len - 1;
        let bb = stk[t];
        if idx[t] < block_nsucc(bb) {
            let s = block_succ(bb, idx[t]);
            idx[t]++;
            if !hm_has(seen, s as u64) { hm_put(seen, s as u64, 1); stk.push(s); idx.push(0); }
            continue;
        }
        po.push(bb);
        stk.pop();
        idx.pop();
    }
    var k = po.len - 1;
    while k >= 0 { out.push(po[k]); k--; }
}
