// SeparateConstOffsetFromGEP: port of llvm/lib/Transforms/Scalar/SeparateConstOffsetFromGEP.cpp
// (ConstantOffsetExtractor: Extract, Find, find, findInEitherOperand, canTraceInto, extractDisjointBitsFromXor,
// applyCasts, rebuildWithoutConstOffset, distributeCastsAndCloneChain, removeConstOffset; canReorderAddSextToGEP,
// allowsPreservingNUW; SeparateConstOffsetFromGEP: run, splitGEP, reorderGEP, lowerToSingleIndexGEPs,
// accumulateByteOffset, canonicalizeArrayIndicesToIndexSize, reuniteExts (both), findClosestMatchingDominator,
// isLegalToSwapOperand, hasMoreThanOneUseInLoop, swapGEPOperand; SeparateConstOffsetFromGEPPass::run).
import std;
import ir;
import irutil;
import instinfo;
import apint;
import pm;
import vt;
import datalayout;
import domtree;
import loopinfo;
import analyses;
import knownbits;
import local;
import poison;
import memorybuiltins;
import memloc;
import cfold;
import constfold;
import tti;
import tti_x86;
import sroa;
import reassociate;

// ConstantOffsetExtractor state: UserChain (-1 = nullptr), CastInsts, IP, NonDisjointXorConstantBits
var scg_chain: i32[>..<];
var scg_casts: i32[>..<];
var scg_ip: i32 = -1;
var scg_nondisjoint: i32 = -1;

fn scg_reset(ip: i32) { scg_chain.clear(); scg_casts.clear(); scg_ip = ip; scg_nondisjoint = -1; }

// isKnownNonNegative(V, DL): no context instruction
fn scg_known_non_negative(v: i32) -> bool {
    let sv = kb_cxt;
    kb_cxt = -1;
    let r = kb_is_nonneg(kb_compute_all(v, 0));
    kb_cxt = sv;
    return r;
}

fn scg_has_nuw(v: i32) -> bool { (op_flags(v) & FL_NUW) != 0 }
fn scg_has_nsw(v: i32) -> bool { (op_flags(v) & FL_NSW) != 0 }
fn scg_is_alloca(v: i32) -> bool { is_inst(v) && iop(v) == OP_ALLOCA }
fn scg_is_global_object(v: i32) -> bool { vals[v].kind == VK_FUNC || vals[v].kind == VK_GVAR }
fn scg_idx_width(g: i32) -> i64 { dl_ptr(ptr_as(ty_scalar(vals[g].ty))).idx }

// gep_type_iterator step for operand k (1-based): (indexed type, isSequential, sequential element stride)
fn scg_gti(g: i32, k: i64, agg: i32) -> i32, bool, i64 {
    if k == 1 { let s = gep_src_ty(g); return s, true, dl_alloc_size(s); }
    if ty_kind(agg) == TK_STRUCT { return ty_field(agg, cint_lo(op(g, k)) as i64), false, 0; }
    let e = ty_elem(agg);
    return e, true, dl_gep_stride(agg, e);
}

// canReorderAddSextToGEP(GEP, Idx, Add, DL)
fn scg_can_reorder_add_sext_to_gep(g: i32, idx: i32, add: i32) -> bool {
    if scg_known_non_negative(idx) { return true; }
    if (gep_flags(g) & GEP_INBOUNDS) == 0 { return false; }
    let ptr = op(g, 0);
    // GetPointerBaseWithConstantOffset(Ptr, Offset, DL)
    var base = strip_and_accumulate_offsets(ptr, true, false, false);
    let offset = vt_off;
    var ci = op(add, 0);
    if !is_cint(ci) { ci = op(add, 1); }
    if !is_cint(ci) { return false; }
    let n = ty_bits(vals[add].ty);
    let est = gep_src_ty(g);
    if ty_size_scalable(est) { return false; }
    let stride = dl_alloc_size(est) as u64;
    let mk = ap_mark();
    let cv = ci_ap(ci);
    let cneg = ap_is_neg(cv);
    var thr = ap_zero(128);
    if !cneg {
        thr = ap_mul(ap_add(ap_sub(ap_zext(ap_smin_val(n), 128), ap_zext_or_trunc(cv, 128)), ap_u64(1, 128)), ap_u64(stride, 128));
    } else {
        thr = ap_mul(ap_add(ap_zext(ap_smin_val(n), 128), ap_sext_or_trunc(cv, 128)), ap_u64(stride, 128));
    }
    var r = false;
    var decided = false;
    if (scg_is_alloca(base) || scg_is_global_object(base)) && !cneg {
        if offset == 0 || offset < 0 { r = true; decided = true; }
        else if ap_ult(ap_u64(offset as u64, 128), thr) { r = true; decided = true; }
    } else {
        base = get_underlying_object(ptr, 6);
        if !(scg_is_alloca(base) || scg_is_global_object(base)) { decided = true; }
    }
    if !decided {
        var obj: u64 = 0;
        if scg_is_alloca(base) {
            let sz, ok, sc = ml_alloca_size(base);
            if ok && !sc { obj = sz; }
        } else if vals[base].kind == VK_GVAR {
            let vt = globs[glob_of(base)].vty;
            if !ty_size_scalable(vt) { obj = dl_alloc_size(vt) as u64; }
        }
        if obj > 0 && ap_ult(ap_u64(obj, 128), thr) { r = true; }
    }
    ap_release(mk);
    return r;
}

// canTraceInto(SignExtended, ZeroExtended, BO, GEP, Idx)
fn scg_can_trace_into(se: bool, ze: bool, bo: i32, g: i32, idx: i32) -> bool {
    let o = iop(bo);
    if o != OP_ADD && o != OP_SUB && o != OP_OR { return false; }
    if o == OP_OR && (op_flags(bo) & FL_DISJOINT) == 0 { return false; }
    if ze && !se && o == OP_SUB { return false; }
    if o == OP_ADD && !ze && g >= 0 {
        if scg_can_reorder_add_sext_to_gep(g, idx, bo) { return true; }
    }
    let inb_nuw = g >= 0 && (gep_flags(g) & GEP_INBOUNDS) != 0 && (gep_flags(g) & GEP_NUW) != 0;
    if o == OP_ADD && se && !ze && inb_nuw && scg_has_nuw(bo) { return true; }
    if o == OP_ADD || o == OP_SUB {
        if se && !scg_has_nsw(bo) { return false; }
        if ze && !scg_has_nuw(bo) { return false; }
    }
    return true;
}

// extractDisjointBitsFromXor(XorInst)
fn scg_extract_disjoint_bits_from_xor(x: i32) -> AP {
    let bw = ty_bits(ty_scalar(vals[x].ty));
    let base = op(x, 0);
    let c = op(x, 1);
    if !is_cint(c) { return ap_zero(bw); }
    let sv = kb_cxt;
    kb_cxt = -1;
    let kb = kb_compute_all(base, 0);
    kb_cxt = sv;
    let cv = ci_ap(c);
    let dis = ap_and(cv, kb.z);
    if ap_is_zero(dis) { return dis; }
    if ap_is_neg(dis) { return ap_zero(bw); }
    let nd = ap_and(cv, ap_not(dis));
    scg_nondisjoint = c_int_ap(vals[x].ty, nd);
    scg_chain.push(c);
    return dis;
}

// findInEitherOperand(BO, SignExtended, ZeroExtended)
recursive fn scg_find_in_either_operand(bo: i32, se: bool, ze: bool) -> AP {
    let len = scg_chain.len;
    let c0 = scg_find(op(bo, 0), -1, -1, se, ze);
    if !ap_is_zero(c0) { return c0; }
    scg_chain.resize(len);
    var c1 = scg_find(op(bo, 1), -1, -1, se, ze);
    if iop(bo) == OP_SUB { c1 = ap_neg(c1); }
    if ap_is_zero(c1) { scg_chain.resize(len); }
    return c1;
}

// find(V, GEP, Idx, SignExtended, ZeroExtended)
recursive fn scg_find(v: i32, g: i32, idx: i32, se: bool, ze: bool) -> AP {
    let bw = ty_bits(vals[v].ty);
    if !is_inst(v) && !is_constant(v) { return ap_zero(bw); }
    var c = ap_zero(bw);
    if vals[v].kind == VK_CINT {
        c = ci_ap(v);
    } else if is_inst(v) && is_binary_op(iop(v)) {
        if scg_can_trace_into(se, ze, v, g, idx) { c = scg_find_in_either_operand(v, se, ze); }
        else if iop(v) == OP_XOR { c = scg_extract_disjoint_bits_from_xor(v); }
    } else if is_inst(v) && iop(v) == OP_TRUNC {
        c = ap_trunc(scg_find(op(v, 0), g, idx, se, ze), bw);
    } else if is_inst(v) && iop(v) == OP_SEXT {
        c = ap_sext(scg_find(op(v, 0), g, idx, true, ze), bw);
    } else if is_inst(v) && iop(v) == OP_ZEXT {
        c = ap_zext(scg_find(op(v, 0), g, idx, false, true), bw);
    }
    if !ap_is_zero(c) { scg_chain.push(v); }
    return c;
}

// applyCasts(V)
fn scg_apply_casts(v: i32) -> i32 {
    var cur = v;
    var k = scg_casts.len;
    while k > 0 {
        k--;
        let ci = scg_casts[k];
        if is_constant(cur) {
            let f = cf_fold_cast_operand(iop(ci), cur, vals[ci].ty);
            if f >= 0 { cur = f; continue; }
        }
        let nc = inst_clone(ci);
        set_op(nc, 0, cur);
        if iop(nc) == OP_TRUNC { drop_poison_generating_flags(nc); }
        inst_insert_before(nc, scg_ip);
        cur = nc;
    }
    return cur;
}

fn scg_create_binop(o: i64, a: i32, b: i32) -> i32 {
    let nb = create_inst(o, vals[a].ty, [a, b]);
    inst_insert_before(nb, scg_ip);
    return nb;
}

// distributeCastsAndCloneChain(ChainIndex)
recursive fn scg_distribute(ci: i64) -> i32 {
    let u = scg_chain[ci];
    if ci == 0 {
        let r = scg_apply_casts(u);
        if !is_cint(r) { fatal("internal: SeparateConstOffsetFromGEP: the chain's constant did not fold to a ConstantInt"); }
        scg_chain[0] = r;
        return r;
    }
    if is_inst(u) && (iop(u) == OP_SEXT || iop(u) == OP_ZEXT || iop(u) == OP_TRUNC) {
        scg_casts.push(u);
        scg_chain[ci] = -1;
        return scg_distribute(ci - 1);
    }
    let opno: i64 = if op(u, 0) == scg_chain[ci - 1] { 0 } else { 1 };
    let other = scg_apply_casts(op(u, 1 - opno));
    let next = scg_distribute(ci - 1);
    var nb: i32 = -1;
    if opno == 0 { nb = scg_create_binop(iop(u), next, other); } else { nb = scg_create_binop(iop(u), other, next); }
    set_name_from(nb, u);
    scg_chain[ci] = nb;
    return nb;
}

// removeConstOffset(ChainIndex)
recursive fn scg_remove_const_offset(ci: i64) -> i32 {
    if ci == 0 { return c_null(vals[scg_chain[0]].ty); }
    let bo = scg_chain[ci];
    let opno: i64 = if op(bo, 0) == scg_chain[ci - 1] { 0 } else { 1 };
    var next = scg_remove_const_offset(ci - 1);
    let other = op(bo, 1 - opno);
    if iop(bo) == OP_XOR {
        if scg_nondisjoint < 0 { fatal("internal: SeparateConstOffsetFromGEP: XOR in UserChain without recorded non-disjoint bits"); }
        next = scg_apply_casts(scg_nondisjoint);
    }
    if is_cint(next) && cint_is_zero(next) && !(iop(bo) == OP_SUB && opno == 0) { return other; }
    var no = iop(bo);
    if no == OP_OR { no = OP_ADD; }
    var nb: i32 = -1;
    if opno == 0 { nb = scg_create_binop(no, next, other); } else { nb = scg_create_binop(no, other, next); }
    scg_take_name(nb, bo);
    return nb;
}

fn scg_take_name(dst: i32, src: i32) {
    if vals[src].name < 0 { return; }
    var buf: u8[>..] = [];
    buf.append(sbytes(vals[src].name));
    set_name(src, "");
    set_name(dst, buf);
}

// rebuildWithoutConstOffset()
fn scg_rebuild_without_const_offset() -> i32 {
    scg_distribute(scg_chain.len - 1);
    var n: i64 = 0;
    for k in scg_chain.len {
        let x = scg_chain[k];
        if x >= 0 { scg_chain[n] = x; n++; }
    }
    scg_chain.resize(n);
    return scg_remove_const_offset(scg_chain.len - 1);
}

// allowsPreservingNUW(U)
fn scg_allows_preserving_nuw(u: i32) -> bool {
    if is_inst(u) && is_binary_op(iop(u)) {
        if iop(u) == OP_OR { return true; }
        return iop(u) == OP_ADD && scg_has_nuw(u);
    }
    if is_inst(u) && iop(u) == OP_TRUNC { return scg_has_nuw(u); }
    return true;
}

// ConstantOffsetExtractor::Extract(Idx, GEP, UserChainTail, PreservesNUW): (new index or -1, tail or -1, nuw)
fn scg_extract(idx: i32, g: i32) -> i32, i32, bool {
    scg_reset(g);
    let c = scg_find(idx, g, idx, false, false);
    if ap_is_zero(c) { return -1, -1, true; }
    var nuw = true;
    for u in scg_chain { if !scg_allows_preserving_nuw(u) { nuw = false; } }
    let ni = scg_rebuild_without_const_offset();
    return ni, scg_chain[scg_chain.len - 1], nuw;
}

// ConstantOffsetExtractor::Find(Idx, GEP)
fn scg_find_top(idx: i32, g: i32) -> AP {
    scg_reset(g);
    return scg_find(idx, g, idx, false, false);
}

// RecursivelyDeleteTriviallyDeadInstructions(V) (no TLI)
fn scg_delete_dead(v: i32) {
    if v < 0 || !is_inst(v) || is_dead(v) || !is_instruction_trivially_dead(v) { return; }
    var wl: i32[>..<] = [];
    wl.push(v);
    while wl.len > 0 {
        let i = wl.pop();
        if is_dead(i) { continue; }
        salvage_debug_info(i);
        for k in nops(i) {
            let ov = op(i, k);
            set_op(i, k, -1);
            if ov < 0 || !has_use_list(ov) || vals[ov].first_use >= 0 { continue; }
            if is_inst(ov) && is_instruction_trivially_dead(ov) { wl.push(ov); }
        }
        inst_erase_from_parent(i);
    }
}

// canonicalizeArrayIndicesToIndexSize(GEP)
fn scg_canonicalize_array_indices(g: i32) -> bool {
    var changed = false;
    let pit = ty_int(scg_idx_width(g));
    var agg: i32 = -1;
    for k in 1..nops(g) {
        let it, seq, st = scg_gti(g, k, agg);
        if seq {
            let x = op(g, k);
            if vals[x].ty != pit {
                // CastInst::CreateIntegerCast(*I, PtrIdxTy, true, "idxprom", GEP)
                let o = if ty_bits(vals[x].ty) > ty_bits(pit) { OP_TRUNC } else { OP_SEXT };
                let c = create_inst(o, pit, [x]);
                inst_insert_before(c, g);
                set_name(c, "idxprom");
                set_op(g, k, c);
                changed = true;
            }
        }
        agg = it;
    }
    return changed;
}

// accumulateByteOffset(GEP, NeedsExtraction, SignedOverflow)
fn scg_accumulate_byte_offset(g: i32, lower: bool) -> AP, bool, bool {
    var needs = false;
    var ovf = false;
    let iw = scg_idx_width(g);
    var acc = ap_zero(iw);
    var agg: i32 = -1;
    for k in 1..nops(g) {
        let prev = agg;
        let it, seq, st = scg_gti(g, k, agg);
        agg = it;
        if seq {
            if vt_is_scalable_ty(it) { continue; }
            let c = ap_sext_or_trunc(scg_find_top(op(g, k), g), iw);
            if !ap_is_zero(c) {
                needs = true;
                let bo, o1 = ap_smul_ov(c, ap_i64(st, iw));
                if o1 { ovf = true; }
                let na, o2 = ap_sadd_ov(acc, bo);
                acc = na;
                if o2 { ovf = true; }
            }
        } else if lower {
            let f = cint_lo(op(g, k)) as i64;
            if f != 0 {
                needs = true;
                acc = ap_add(acc, ap_i64(dl_struct_offset(prev, f), iw));
            }
        }
    }
    return acc, needs, ovf;
}

fn scg_is_loop_invariant(l: i32, v: i32) -> bool { !is_inst(v) || !loop_contains(l, inst_parent(v)) }

// hasMoreThanOneUseInLoop(V, L)
fn scg_has_more_than_one_use_in_loop(v: i32, l: i32) -> bool {
    if is_constant(v) { return false; }
    var n = 0;
    var u = vals[v].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) && loop_contains(l, inst_parent(us)) {
            n++;
            if n > 1 { return true; }
        }
        u = uses[u].next;
    }
    return false;
}

fn scg_has_one_use(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }
fn scg_is_gep_inst(v: i32) -> bool { v >= 0 && is_inst(v) && iop(v) == OP_GEP }

// isLegalToSwapOperand(FirstGEP, SecondGEP, CurLoop)
fn scg_is_legal_to_swap_operand(first: i32, second: i32, l: i32) -> bool {
    if !scg_is_gep_inst(first) || !scg_has_one_use(first) { return false; }
    if !scg_is_gep_inst(second) || inst_parent(first) != inst_parent(second) { return false; }
    if first == second { return false; }
    if nops(first) != nops(second) || nops(first) != 2 { return false; }
    let fb = op(first, 0);
    let sb = op(second, 0);
    let fo = op(first, 1);
    if scg_is_loop_invariant(l, fo) { return false; }
    if vals[fb].ty != vals[sb].ty { return false; }
    var def: i32 = if is_inst(fo) { fo } else { -1 };
    if def >= 0 && (iop(def) == OP_SHL || iop(def) == OP_LSHR || iop(def) == OP_ASHR) && is_cint(op(def, 1)) {
        let d0 = op(def, 0);
        def = if is_inst(d0) { d0 } else { -1 };
    }
    if def >= 0 && is_binary_op(iop(def)) {
        let o = iop(def);
        if (o == OP_ADD || o == OP_SUB) && (is_cint(op(def, 0)) || is_cint(op(def, 1))) { return false; }
    }
    return true;
}

fn scg_set_gep_flags(g: i32, f: u8) { insts[inst_of(g)].flags = f; }

// swapGEPOperand(First, Second)
fn scg_swap_gep_operand(first: i32, second: i32) {
    let o1 = op(first, 1);
    let o2 = op(second, 1);
    set_op(first, 1, o2);
    set_op(second, 1, o1);
    let bits = scg_idx_width(first);
    let ok, foff = gep_accumulate_constant_offset(first);
    if !ok { scg_set_gep_flags(first, 0); scg_set_gep_flags(second, 0); return; }
    // stripAndAccumulateInBoundsConstantOffsets
    let nb = strip_and_accumulate_offsets(op(first, 0), false, false, false);
    let boff = vt_off;
    let tot, ov = ap_uadd_ov(ap_i64(boff, bits), ap_i64(foff, bits));
    let sok, osz = mb_get_object_size(nb, OSM_EXACT_SIZE_FROM_OFFSET, false, false, false);
    if ov || !sok || ap_ugt_u64(tot, osz) { scg_set_gep_flags(first, 0); scg_set_gep_flags(second, 0); return; }
    scg_set_gep_flags(first, gep_flags(first) | GEP_INBOUNDS | GEP_NUSW);
}

// lowerToSingleIndexGEPs(Variadic, AccumulativeByteOffset)
fn scg_lower_to_single_index_geps(g: i32, acc: AP) {
    irb_set_before(g);
    irb_set_prefix("");
    let pit = ty_int(scg_idx_width(g));
    var rp = op(g, 0);
    let l = li_loop_for(inst_parent(g));
    var swap = l >= 0 && scg_is_loop_invariant(l, rp) && !scg_has_more_than_one_use_in_loop(rp, l);
    var first: i32 = -1;
    var agg: i32 = -1;
    for k in 1..nops(g) {
        let it, seq, st = scg_gti(g, k, agg);
        agg = it;
        if !seq { continue; }
        var idx = op(g, k);
        if is_cint(idx) && cint_is_zero(idx) { continue; }
        let es = ap_u64(st as u64, ty_bits(pit));
        if !ap_is_one(es) {
            if ap_is_pow2(es) { idx = irb_binop(OP_SHL, idx, c_int(pit, ap_log2(es)), "", true); }
            else { idx = irb_binop(OP_MUL, idx, c_int_ap(pit, es), "", true); }
        }
        rp = irb_gep(T_I8, rp, [idx], 0, "uglygep", true);
        if first < 0 { first = rp; }
    }
    if !ap_is_zero(acc) {
        let off = c_int_ap(pit, acc);
        rp = irb_gep(T_I8, rp, [off], 0, "uglygep", true);
    } else {
        swap = false;
    }
    let fg = if scg_is_gep_inst(first) { first } else { -1 };
    let sg = if scg_is_gep_inst(rp) { rp } else { -1 };
    if swap && scg_is_legal_to_swap_operand(fg, sg, l) { scg_swap_gep_operand(fg, sg); }
    rauw(g, rp);
    inst_erase_from_parent(g);
}

// reorderGEP(GEP, TTI)
fn scg_reorder_gep(g: i32, lower: bool) -> bool {
    let pg = op(g, 0);
    if !scg_is_gep_inst(pg) { return false; }
    let nbo, nneeds, novf = scg_accumulate_byte_offset(pg, lower);
    if !nneeds { return false; }
    let as_ = ptr_as(ty_scalar(vals[pg].ty)) as i64;
    if !tti_legal_addressing_mode(ic::gep_result_elem_ty(g), -1, ap_sext64(nbo), true, 0, as_) { return false; }
    var inb = (gep_flags(g) & GEP_INBOUNDS) != 0 && (gep_flags(pg) & GEP_INBOUNDS) != 0;
    if inb {
        for k in 1..nops(g) { if !scg_known_non_negative(op(g, k)) { inb = false; break; } }
        if inb { for k in 1..nops(pg) { if !scg_known_non_negative(op(pg, k)) { inb = false; break; } } }
    }
    let fl: u8 = if inb { GEP_INBOUNDS | GEP_NUSW } else { 0 };
    irb_set_before(g);
    irb_set_prefix("");
    var gi: i32[>..<] = [];
    for k in 1..nops(g) { gi.push(op(g, k)); }
    var pi: i32[>..<] = [];
    for k in 1..nops(pg) { pi.push(op(pg, k)); }
    let ns = irb_gep(gep_src_ty(g), op(pg, 0), gi, fl, "", true);
    let ng = irb_gep(gep_src_ty(pg), ns, pi, fl, "", true);
    rauw(g, ng);
    scg_delete_dead(g);
    return true;
}

fn scg_has_all_constant_indices(g: i32) -> bool {
    for k in 1..nops(g) { if !is_cint(op(g, k)) { return false; } }
    return true;
}

// splitGEP(GEP)
fn scg_split_gep(g: i32, lower: bool) -> bool {
    if ty_is_vector(vals[g].ty) { return false; }
    // m_PtrAdd(m_Value(NewBase), m_APInt(BaseOffset))
    let p = op(g, 0);
    var extract_base = false;
    var new_base: i32 = -1;
    let iw = scg_idx_width(g);
    var base_off = ap_zero(iw);
    if opcode_of(p) == OP_GEP {
        let st = gep_src_ty(p);
        if ty_kind(st) == TK_INT && ty_bits(st) == 8 && nops(p) >= 2 && is_cint(op(p, 1)) {
            extract_base = true;
            new_base = op(p, 0);
            base_off = ap_sext_or_trunc(ci_ap(op(p, 1)), iw);
        }
    }
    if scg_has_all_constant_indices(g) && !extract_base { return false; }
    var changed = scg_canonicalize_array_indices(g);
    let nbo, needs0, ovf0 = scg_accumulate_byte_offset(g, lower);
    var needs = needs0;
    let acc0, aov = ap_sadd_ov(base_off, nbo);
    var acc = acc0;
    var offset_ovf = ovf0 || aov;
    if !needs && !extract_base {
        if scg_reorder_gep(g, lower) { changed = true; }
        return changed;
    }
    if !lower {
        let as_ = ptr_as(vals[g].ty) as i64;
        let rty = ic::gep_result_elem_ty(g);
        if !tti_legal_addressing_mode(rty, -1, ap_sext64(acc), true, 0, as_) {
            if !extract_base { return changed; }
            extract_base = false;
            base_off = ap_zero(iw);
            acc = nbo;
            if !tti_legal_addressing_mode(rty, -1, ap_sext64(acc), true, 0, as_) { return changed; }
            needs = true;
        }
    }
    var all_nonneg = ap_is_nonneg(acc) && !offset_ovf;
    var all_nuw = (gep_flags(g) & GEP_NUW) != 0;
    var new_inb = (gep_flags(g) & GEP_INBOUNDS) != 0;
    var new_nusw = (gep_flags(g) & GEP_NUSW) != 0;
    var agg: i32 = -1;
    for k in 1..nops(g) {
        let it, seq, st = scg_gti(g, k, agg);
        agg = it;
        if !seq { continue; }
        if vt_is_scalable_ty(it) { continue; }
        var idx = op(g, k);
        let ni, tail, pnuw = scg_extract(idx, g);
        if ni >= 0 {
            set_op(g, k, ni);
            scg_delete_dead(tail);
            scg_delete_dead(idx);
            idx = ni;
            all_nuw = all_nuw && pnuw;
        }
        all_nonneg = all_nonneg && scg_known_non_negative(idx);
    }
    if extract_base {
        let b = op(g, 0);
        all_nuw = all_nuw && (gep_flags(b) & GEP_NUW) != 0;
        new_inb = new_inb && (gep_flags(b) & GEP_INBOUNDS) != 0;
        new_nusw = new_nusw && (gep_flags(b) & GEP_NUSW) != 0;
        all_nonneg = all_nonneg && ap_is_nonneg(base_off);
        set_op(g, 0, new_base);
        scg_delete_dead(b);
    }
    var nf: u8 = 0;
    var can_inb_nusw = all_nonneg;
    if all_nuw {
        nf |= GEP_NUW;
        can_inb_nusw = can_inb_nusw || new_nusw;
    }
    if can_inb_nusw {
        if new_inb { nf |= GEP_INBOUNDS | GEP_NUSW; }
        else if new_nusw { nf |= GEP_NUSW; }
    }
    scg_set_gep_flags(g, nf);
    if lower {
        scg_lower_to_single_index_geps(g, acc);
        return true;
    }
    if ap_is_zero(acc) { return true; }
    let ng0 = inst_clone(g);
    inst_insert_before(ng0, g);
    irb_set_before(g);
    irb_set_prefix("");
    let pit = ty_int(iw);
    var nm: u8[>..] = [];
    nm.append(val_name(g));
    let ng = irb_gep(T_I8, ng0, [c_int_ap(pit, acc)], nf, nm, true);
    ic::inst_copy_metadata(ng, g);
    rauw(g, ng);
    inst_erase_from_parent(g);
    return true;
}

// DominatingAdds / DominatingSubs: (LHS, RHS) -> candidate stack
var scg_dom_k1: i32[>..<];
var scg_dom_k2: i32[>..<];
var scg_dom_sub: bool[>..<];
var scg_dom_at: i64[>..<];
var scg_dom_v: i32[>..<];
var scg_dom_next: i64[>..<];
var scg_dom_map = hm_new();

fn scg_dom_key(a: i32, b: i32, sub: bool) -> u64 {
    ((a as u32 as u64) << 33) | ((b as u32 as u64) << 1) | (if sub { 1 as u64 } else { 0 as u64 })
}
fn scg_dom_clear() {
    scg_dom_k1.clear(); scg_dom_k2.clear(); scg_dom_sub.clear(); scg_dom_at.clear(); scg_dom_v.clear();
    scg_dom_next.clear(); hm_clear(scg_dom_map);
}
fn scg_dom_push(a: i32, b: i32, sub: bool, v: i32) {
    let key = scg_dom_key(a, b, sub);
    let k = hm_get(scg_dom_map, key, -1);
    var row: i64 = k;
    if k < 0 {
        row = scg_dom_at.len;
        scg_dom_k1.push(a); scg_dom_k2.push(b); scg_dom_sub.push(sub);
        scg_dom_at.push(-1);
        hm_put(scg_dom_map, key, row);
    }
    scg_dom_v.push(v);
    scg_dom_next.push(scg_dom_at[row]);
    scg_dom_at[row] = scg_dom_v.len - 1;
}
// createNormalizedCommutablePair: the order only matters for the key
fn scg_norm(a: i32, b: i32) -> i32, i32 { if a < b { return a, b; } return b, a; }

// findClosestMatchingDominator(Key, Dominatee, DominatingExprs)
fn scg_find_closest_matching_dominator(a: i32, b: i32, sub: bool, dominatee: i32) -> i32 {
    let row = hm_get(scg_dom_map, scg_dom_key(a, b, sub), -1);
    if row < 0 { return -1; }
    while scg_dom_at[row] >= 0 {
        let it = scg_dom_at[row];
        let c = scg_dom_v[it];
        if !is_dead(c) && dt_value_dominates_inst(c, dominatee) { return c; }
        scg_dom_at[row] = scg_dom_next[it];
    }
    return -1;
}

fn scg_is_sext_inst(v: i32) -> bool { is_inst(v) && iop(v) == OP_SEXT }

// reuniteExts(I)
fn scg_reunite_exts_inst(i: i32) -> bool {
    let t = vals[i].ty;
    if ty_kind(ty_scalar(t)) != TK_INT { return false; }
    let o = iop(i);
    if (o == OP_ADD || o == OP_SUB) && scg_is_sext_inst(op(i, 0)) && scg_is_sext_inst(op(i, 1)) {
        let lhs = op(op(i, 0), 0);
        let rhs = op(op(i, 1), 0);
        if vals[lhs].ty == vals[rhs].ty {
            var dom: i32 = -1;
            if o == OP_ADD { let a, b = scg_norm(lhs, rhs); dom = scg_find_closest_matching_dominator(a, b, false, i); }
            else { dom = scg_find_closest_matching_dominator(lhs, rhs, true, i); }
            if dom >= 0 {
                let ns = create_inst(OP_SEXT, t, [dom]);
                inst_insert_before(ns, i);
                scg_take_name(ns, i);
                rauw(i, ns);
                let dl = inst_get_md(i, 0);
                if dl >= 0 { inst_set_md(ns, 0, dl); }
                scg_delete_dead(i);
                return true;
            }
        }
    }
    if (o == OP_ADD || o == OP_SUB) && scg_has_nsw(i) {
        if program_undefined_if_undef_or_poison(i, true) {
            if o == OP_ADD { let a, b = scg_norm(op(i, 0), op(i, 1)); scg_dom_push(a, b, false, i); }
            else { scg_dom_push(op(i, 0), op(i, 1), true, i); }
        }
    }
    return false;
}

// reuniteExts(F): depth_first(DT)
fn scg_reunite_exts(fv: i32) -> bool {
    var changed = false;
    scg_dom_clear();
    var stk: i32[>..<] = [];
    var nxt: i32[>..<] = [];
    let root = func_entry(fv);
    stk.push(root); nxt.push(dt_first_child(fv, DT_DOM, root));
    var visit = true;
    while stk.len > 0 {
        if visit {
            let bb = stk[stk.len - 1];
            var i = block_first(bb);
            while i >= 0 {
                let n = inst_next(i);
                if scg_reunite_exts_inst(i) { changed = true; }
                i = n;
            }
        }
        let t = stk.len - 1;
        let c = nxt[t];
        if c >= 0 {
            nxt[t] = dt_next_sibling(DT_DOM, c);
            stk.push(c); nxt.push(dt_first_child(fv, DT_DOM, c));
            visit = true;
        } else {
            stk.pop(); nxt.pop();
            visit = false;
        }
    }
    return changed;
}

// SeparateConstOffsetFromGEPPass::run(F, AM)
fn separate_const_offset_from_gep_run(fv: i32, lower: bool) -> u32 {
    dt_get(fv, DT_DOM);
    li_get(fv);
    tti_init_function(fv, globs[glob_of(fv)].module);
    tli_cur_fn = fv;
    let sv_tli = local_have_tli;
    local_have_tli = false;   // RecursivelyDeleteTriviallyDeadInstructions without TLI
    var changed = false;
    if !flag_bool("disable-separate-const-offset-from-gep", false) {
        var rpo: i32[>..<] = [];
        ra_rpo(fv, rpo);
        for b in rpo {
            var i = block_first(b);
            while i >= 0 {
                let n = inst_next(i);
                if iop(i) == OP_GEP { if scg_split_gep(i, lower) { changed = true; } }
                i = n;
            }
        }
        if scg_reunite_exts(fv) { changed = true; }
        if flag_bool("reassociate-geps-verify-no-dead-code", false) {
            // verifyNoDeadCode(F)
            var bb = func_first_block(fv);
            while bb >= 0 {
                var i = block_first(bb);
                while i >= 0 {
                    if is_instruction_trivially_dead(i) { fatal("Dead instruction detected!"); }
                    i = inst_next(i);
                }
                bb = block_next(bb);
            }
        }
    }
    local_have_tli = sv_tli;
    if !changed { return PA_ALL; }
    return PA_CFG;
}
