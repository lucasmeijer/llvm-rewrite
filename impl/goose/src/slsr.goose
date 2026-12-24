// StraightLineStrengthReduce: port of llvm/lib/Transforms/Scalar/StraightLineStrengthReduce.cpp
// (Candidate::getComputationEfficiency, isProfitableRewrite, getRewriteEfficiency, isHighEfficiency;
// CandidateDictTy; getAndRecordSCEV, getNearestValueOfSCEV, getDelta, isSimilar, candidatePredicate, searchFrom,
// setBasisAndDeltaFor, compressPath, addDependency, sortCandidateInstructions, pickRewriteCandidate, isFoldable,
// allocateCandidatesAndFindBasis (all forms), emitBump, rewriteCandidate, runOnFunction,
// StraightLineStrengthReducePass::run).
import std;
import ir;
import irutil;
import instinfo;
import apint;
import pm;
import vt;
import datalayout;
import domtree;
import analyses;
import local;
import salvage;
import overflow;
import scev;
import scev_create;
import scev_update;
import tti;
import tti_x86;
import sroa;
import nary_reassociate;

let SK_ADD = 1;
let SK_MUL = 2;
let SK_GEP = 3;
let SD_INVALID = 0;
let SD_INDEX = 1;
let SD_BASE = 2;
let SD_STRIDE = 3;
// EfficiencyLevel
let SE_UNKNOWN = 0;
let SE_TWO_INST_TWO_VAR = 1;
let SE_TWO_INST_ONE_VAR = 2;
let SE_ONE_INST_TWO_VAR = 3;
let SE_ONE_INST_ONE_VAR = 4;
let SE_ZERO_INST = 5;

// Candidate (std::list Candidates; indices are stable). DropList = sl_drop[drop_at .. drop_at + drop_n].
struct SCand { kind: i64, base: i32, index: i32, stride: i32, ins: i32, basis: i32, dkind: i64, sscev: i32, delta: i32, drop_at: i64, drop_n: i64 }
var sl_cands: SCand[>..];
var sl_drop: i32[>..<];

// CandidateDict: (delta kind, key a, key b, type) -> tuple id; (tuple id, BB) -> candidate stack
var sl_tup1 = hm_new();
var sl_tup2 = hm_new();
var sl_tup_n: i64 = 0;
var sl_dict = hm_new();
var sl_dict_at: i64[>..<];
var sl_dict_v: i32[>..<];
var sl_dict_next: i64[>..<];

// SCEVToInsts: SCEV -> SetVector of instructions (stack, most recent first)
var sl_s2i = hm_new();
var sl_s2i_set = hm_new();
var sl_s2i_at: i64[>..<];
var sl_s2i_v: i32[>..<];
var sl_s2i_next: i64[>..<];

// RewriteCandidates: instruction -> candidates (in order)
var sl_rc = hm_new();
var sl_rc_head: i64[>..<];
var sl_rc_tail: i64[>..<];
var sl_rc_v: i32[>..<];
var sl_rc_next: i64[>..<];

// DependencyGraph (MapVector): keys in insertion order, edges per key in order
var sl_dg = hm_new();
var sl_dg_keys: i32[>..<];
var sl_dg_head: i64[>..<];
var sl_dg_tail: i64[>..<];
var sl_dg_v: i32[>..<];
var sl_dg_next: i64[>..<];

fn sl_reset() {
    sl_cands.resize(0); sl_drop.clear();
    hm_clear(sl_tup1); hm_clear(sl_tup2); sl_tup_n = 0;
    hm_clear(sl_dict); sl_dict_at.clear(); sl_dict_v.clear(); sl_dict_next.clear();
    hm_clear(sl_s2i); hm_clear(sl_s2i_set); sl_s2i_at.clear(); sl_s2i_v.clear(); sl_s2i_next.clear();
    hm_clear(sl_rc); sl_rc_head.clear(); sl_rc_tail.clear(); sl_rc_v.clear(); sl_rc_next.clear();
    hm_clear(sl_dg); sl_dg_keys.clear(); sl_dg_head.clear(); sl_dg_tail.clear(); sl_dg_v.clear(); sl_dg_next.clear();
}

fn sl_is_cint(v: i32) -> bool { v >= 0 && vals[v].kind == VK_CINT }
fn sl_cint_is(v: i32, x: i64) -> bool { ap_eq(ci_ap(v), ap_i64(x, ty_bits(vals[v].ty))) }

// getComputationEfficiency(CandidateKind, Index, Stride, Base)
fn sl_computation_efficiency(kind: i64, index: i32, stride: i32, base: i32) -> i64 {
    var cbase = false;
    var zbase = false;
    if base >= 0 && sc_is_const(base) { cbase = true; zbase = cint_is_zero(sc_value(base)); }
    let cstride = sl_is_cint(stride);
    let zstride = cstride && cint_is_zero(stride);
    if cbase && cstride { return SE_ZERO_INST; }
    if kind == SK_MUL {
        if zstride { return SE_ZERO_INST; }
        if cint_is_zero(index) { return if cstride || cbase { SE_ONE_INST_ONE_VAR } else { SE_ONE_INST_TWO_VAR }; }
        if cbase { return if zbase && (sl_cint_is(index, 1) || sl_cint_is(index, -1)) { SE_ZERO_INST } else { SE_ONE_INST_ONE_VAR }; }
        if cstride { return if sl_cint_is(stride, 1) || sl_cint_is(stride, -1) { SE_ONE_INST_ONE_VAR } else { SE_TWO_INST_ONE_VAR }; }
        return SE_TWO_INST_TWO_VAR;
    }
    if cint_is_zero(index) || zstride { return SE_ZERO_INST; }
    let simple = sl_cint_is(index, 1) || sl_cint_is(index, -1);
    if cbase {
        if zbase { return if simple { SE_ZERO_INST } else { SE_ONE_INST_ONE_VAR }; }
        return if simple { SE_ONE_INST_ONE_VAR } else { SE_TWO_INST_ONE_VAR };
    }
    if cstride { return if zstride { SE_ZERO_INST } else { SE_ONE_INST_ONE_VAR }; }
    if simple { return SE_ONE_INST_TWO_VAR; }
    return SE_TWO_INST_TWO_VAR;
}

// getRewriteEfficiency(Delta, DeltaKind)
fn sl_rewrite_efficiency_of(c: i64, delta: i32, dk: i64) -> i64 {
    let cd = sl_cands[c];
    if dk == SD_BASE { return sl_computation_efficiency(cd.kind, c_int(vals[delta].ty, 1), delta, -1); }
    if dk == SD_STRIDE { return sl_computation_efficiency(cd.kind, cd.index, delta, -1); }
    if dk == SD_INDEX { return sl_computation_efficiency(cd.kind, delta, cd.stride, -1); }
    return SE_UNKNOWN;
}
fn sl_rewrite_efficiency(c: i64) -> i64 {
    if sl_cands[c].basis < 0 { return SE_UNKNOWN; }
    return sl_rewrite_efficiency_of(c, sl_cands[c].delta, sl_cands[c].dkind);
}
fn sl_is_profitable_rewrite(c: i64, delta: i32, dk: i64) -> bool {
    let cd = sl_cands[c];
    return sl_computation_efficiency(cd.kind, cd.index, cd.stride, cd.base) <= sl_rewrite_efficiency_of(c, delta, dk);
}
fn sl_is_high_efficiency(c: i64) -> bool {
    let cd = sl_cands[c];
    return sl_computation_efficiency(cd.kind, cd.index, cd.stride, cd.base) >= SE_ONE_INST_ONE_VAR;
}

// CandidateDictTy keys: IndexDelta (Base, StrideSCEV, Ty), BaseDelta (StrideSCEV, Index, Ty),
// StrideDelta (Base, Index, Ty)
fn sl_dict_tuple(dk: i64, c: i64, create: bool) -> i64 {
    let cd = sl_cands[c];
    var a: i32 = cd.base;
    var b: i32 = cd.sscev;
    if dk == SD_BASE { a = cd.sscev; b = cd.index; }
    else if dk == SD_STRIDE { a = cd.base; b = cd.index; }
    let k1 = hk2(a, b);
    var t1 = hm_get(sl_tup1, k1, -1);
    if t1 < 0 {
        if !create { return -1; }
        t1 = sl_tup_n; sl_tup_n++;
        hm_put(sl_tup1, k1, t1);
    }
    let k2 = hk2(t1 as i32, vals[cd.ins].ty) ^ ((dk as u64) << 62);
    var t2 = hm_get(sl_tup2, k2, -1);
    if t2 < 0 {
        if !create { return -1; }
        t2 = sl_tup_n; sl_tup_n++;
        hm_put(sl_tup2, k2, t2);
    }
    return t2;
}
fn sl_dict_push(t: i64, bb: i32, c: i64) {
    let k = hk2(t as i32, bb);
    var row = hm_get(sl_dict, k, -1);
    if row < 0 { row = sl_dict_at.len; sl_dict_at.push(-1); hm_put(sl_dict, k, row); }
    sl_dict_v.push(c as i32);
    sl_dict_next.push(sl_dict_at[row]);
    sl_dict_at[row] = sl_dict_v.len - 1;
}
// CandidateDict.add(C)
fn sl_dict_add(c: i64) {
    let bb = inst_parent(sl_cands[c].ins);
    let ti = sl_dict_tuple(SD_INDEX, c, true);
    let tb = sl_dict_tuple(SD_BASE, c, true);
    let ts = sl_dict_tuple(SD_STRIDE, c, true);
    sl_dict_push(ti, bb, c);
    sl_dict_push(tb, bb, c);
    sl_dict_push(ts, bb, c);
}

// getAndRecordSCEV(V)
fn sl_get_and_record_scev(v: i32) -> i32 {
    let s = sc_get_scev(v);
    if is_inst(v) && !(sc_is_cnc(s) || sc_is_unknown(s) || sc_is_const(s)) {
        let sk = hk2(s, v);
        if !hm_has(sl_s2i_set, sk) {
            hm_put(sl_s2i_set, sk, 1);
            var row = hm_get(sl_s2i, s as u64, -1);
            if row < 0 { row = sl_s2i_at.len; sl_s2i_at.push(-1); hm_put(sl_s2i, s as u64, row); }
            sl_s2i_v.push(v);
            sl_s2i_next.push(sl_s2i_at[row]);
            sl_s2i_at[row] = sl_s2i_v.len - 1;
        }
    }
    return s;
}

// getNearestValueOfSCEV(S, CI): -1 = nullptr
fn sl_nearest_value_of_scev(s: i32, ci: i32) -> i32 {
    if sc_is_cnc(s) { return -1; }
    if sc_is_unknown(s) || sc_is_const(s) { return sc_value(s); }
    let row = hm_get(sl_s2i, s as u64, -1);
    if row < 0 { return -1; }
    var it = sl_s2i_at[row];
    while it >= 0 {
        let i = sl_s2i_v[it];
        if dt_value_dominates_inst(i, ci) { return i; }
        it = sl_s2i_next[it];
    }
    return -1;
}

fn sl_may_have_signed_wrap(v: i32) -> bool {
    // OverflowingBinaryOperator: add, sub, mul, shl (instructions and constant expressions)
    if !(is_inst(v) || vals[v].kind == VK_CEXPR) { return true; }
    let o = opcode_of(v);
    if o != OP_ADD && o != OP_SUB && o != OP_MUL && o != OP_SHL { return true; }
    return (op_flags(v) & FL_NSW) == 0;
}
fn sl_gep_index_bits(g: i32) -> i64 { dl_ptr(ptr_as(ty_scalar(vals[g].ty))).idx }
// isSafeToFactorGepIndex(Idx, GEP, DL)
fn sl_is_safe_to_factor_gep_index(idx: i32, g: i32) -> bool {
    let sext = ty_bits(vals[idx].ty) < sl_gep_index_bits(g);
    return !sext || !sl_may_have_signed_wrap(idx);
}

// getDelta(C, Basis, K): -1 = nullptr
fn sl_get_delta(c: i64, b: i64, k: i64) -> i32 {
    if k == SD_INDEX {
        var x = ci_ap(sl_cands[c].index);
        var y = ci_ap(sl_cands[b].index);
        if x.w < y.w { x = ap_sext(x, y.w as i64); } else if x.w > y.w { y = ap_sext(y, x.w as i64); }
        let d = ap_sub(x, y);
        return c_int_ap(ty_int(d.w as i64), d);
    }
    if k == SD_BASE || k == SD_STRIDE {
        let bp = if k == SD_BASE { sl_cands[b].base } else { sl_cands[b].sscev };
        let cp = if k == SD_BASE { sl_cands[c].base } else { sl_cands[c].sscev };
        let diff = sc_minus(cp, bp);
        return sl_nearest_value_of_scev(diff, sl_cands[c].ins);
    }
    return -1;
}

// isSimilar(C, Basis, K)
fn sl_is_similar(c: i64, b: i64, k: i64) -> bool {
    var same = false;
    if k == SD_STRIDE { same = sc_ty(sl_cands[c].sscev) == sc_ty(sl_cands[b].sscev); }
    else if k == SD_BASE { same = sc_ty(sl_cands[c].base) == sc_ty(sl_cands[b].base); }
    else if k == SD_INDEX { same = true; }
    return same && sl_cands[b].ins != sl_cands[c].ins && sl_cands[b].kind == sl_cands[c].kind;
}

// candidatePredicate(Basis, C, K)
fn sl_candidate_predicate(b: i64, c: i64, k: i64) -> bool {
    if !sl_is_similar(c, b, k) { return false; }
    let delta = sl_get_delta(c, b, k);
    if delta < 0 { return false; }
    if k == SD_STRIDE && sl_cands[c].kind == SK_GEP && sl_is_cint(delta) {
        if !sl_is_safe_to_factor_gep_index(sl_cands[b].stride, sl_cands[b].ins) { return false; }
    }
    if k == SD_INDEX && !sl_is_profitable_rewrite(c, delta, SD_INDEX) { return false; }
    let da = sl_cands[b].drop_at;
    for j in sl_cands[b].drop_n { drop_poison_generating_annotations(sl_drop[da + j]); }
    if sl_cands[c].delta < 0 || sl_is_cint(delta) {
        sl_cands[c].delta = delta;
        sl_cands[c].basis = b as i32;
        sl_cands[c].dkind = k;
    }
    return sl_is_cint(sl_cands[c].delta);
}

// searchFrom(BBToCands, C, K)
fn sl_search_from(t: i64, c: i64, k: i64) -> bool {
    if sl_cands[c].kind == SK_MUL && k != SD_INDEX { return false; }
    var bb = inst_parent(sl_cands[c].ins);
    while bb >= 0 {
        let row = hm_get(sl_dict, hk2(t as i32, bb), -1);
        if row >= 0 {
            var it = sl_dict_at[row];
            while it >= 0 {
                if sl_candidate_predicate(sl_dict_v[it] as i64, c, k) { return true; }
                it = sl_dict_next[it];
            }
        }
        if !dt_has_node(DT_DOM, bb) { break; }
        bb = dt_idom(DT_DOM, bb);
    }
    return false;
}

// setBasisAndDeltaFor(C)
fn sl_set_basis_and_delta_for(c: i64) {
    let tb = sl_dict_tuple(SD_BASE, c, false);
    if tb >= 0 && sl_search_from(tb, c, SD_BASE) { return; }
    let ts = sl_dict_tuple(SD_STRIDE, c, false);
    if ts >= 0 && sl_search_from(ts, c, SD_STRIDE) { return; }
    let ti = sl_dict_tuple(SD_INDEX, c, false);
    if ti >= 0 && sl_search_from(ti, c, SD_INDEX) { return; }
}

// compressPath(C, Basis): (root, kind, delta); root -1 = no compression
fn sl_compress_path(c: i64, basis: i64) -> i64, i64, i32 {
    if basis < 0 || sl_cands[basis].basis < 0 || sl_cands[c].kind == SK_MUL { return -1, SD_INVALID, -1; }
    var root = basis;
    var nd: i32 = -1;
    var nk = SD_INVALID;
    while sl_cands[root].basis >= 0 {
        let nr = sl_cands[root].basis as i64;
        let cc = sl_cands[c];
        let nn = sl_cands[nr];
        if cc.base == nn.base && cc.sscev == nn.sscev && sl_is_similar(c, nr, SD_INDEX) {
            let ci = sl_get_delta(c, nr, SD_INDEX);
            if cint_is_zero(ci) || sl_cint_is(ci, 1) || sc_is_const(cc.sscev) {
                root = nr; nk = SD_INDEX; nd = ci;
                continue;
            }
        }
        var cp: i32 = -1;
        var bp: i32 = -1;
        var ck = SD_INVALID;
        if cc.base == nn.base && cc.index == nn.index { cp = cc.sscev; bp = nn.sscev; ck = SD_STRIDE; }
        else if cc.sscev == nn.sscev && cc.index == nn.index { cp = cc.base; bp = nn.base; ck = SD_BASE; }
        else { break; }
        if !sl_is_similar(c, nr, ck) { break; }
        if ck == SD_STRIDE && cc.kind == SK_GEP && !sl_is_safe_to_factor_gep_index(nn.stride, nn.ins) { break; }
        let d = sc_minus(cp, bp);
        if sc_is_const(d) { root = nr; nd = sc_value(d); nk = ck; } else { break; }
    }
    if root != basis { return root, nk, nd; }
    return -1, SD_INVALID, -1;
}

// isFoldable(C, TTI)
fn sl_is_foldable(c: i64) -> bool {
    let cd = sl_cands[c];
    if cd.kind == SK_ADD {
        // isAddFoldable(Base, Index, Stride, TTI)
        let iw = ty_bits(vals[cd.index].ty);
        return iw <= 64 && tti_legal_addressing_mode(sc_ty(cd.base), -1, 0, true, ap_sext64(ci_ap(cd.index)), 0xFFFFFFFF);
    }
    if cd.kind == SK_GEP {
        let g = cd.ins;
        return tti_gep_cost(gep_src_ty(g), op(g, 0), g, -1, TCK_SIZE_AND_LATENCY) == TCC_FREE;
    }
    return false;
}

// allocateCandidatesAndFindBasis(CT, B, Idx, S, I)
fn sl_allocate(kind: i64, b: i32, idx: i32, s: i32, i: i32) {
    let safe = kind != SK_GEP || sl_is_safe_to_factor_gep_index(s, i);
    let ss_ = sl_get_and_record_scev(s);
    let c = sl_cands.len;
    sl_cands.push(SCand { kind: kind, base: b, index: idx, stride: s, ins: i, basis: -1, dkind: SD_INVALID, sscev: ss_, delta: -1, drop_at: 0, drop_n: 0 });
    if safe && !sl_is_foldable(c) && !sl_is_high_efficiency(c) {
        sl_set_basis_and_delta_for(c);
        let r, rk, rd = sl_compress_path(c, sl_cands[c].basis as i64);
        if r >= 0 {
            sl_cands[c].basis = r as i32;
            sl_cands[c].dkind = rk;
            sl_cands[c].delta = rd;
        }
    }
    // RewriteCandidates[C.Ins].push_back
    var row = hm_get(sl_rc, i as u64, -1);
    if row < 0 { row = sl_rc_head.len; sl_rc_head.push(-1); sl_rc_tail.push(-1); hm_put(sl_rc, i as u64, row); }
    sl_rc_v.push(c as i32);
    sl_rc_next.push(-1);
    let e = sl_rc_v.len - 1;
    if sl_rc_tail[row] >= 0 { sl_rc_next[sl_rc_tail[row]] = e; } else { sl_rc_head[row] = e; }
    sl_rc_tail[row] = e;
    var drop: i32[>..<] = [];
    let reuse = !flag_bool("enable-poison-reuse-guard", true) || sc_can_reuse_instruction(sc_get_scev(i), i, drop);
    sl_cands[c].drop_at = sl_drop.len;
    sl_cands[c].drop_n = drop.len;
    for d in drop { sl_drop.push(d); }
    if reuse { sl_dict_add(c); }
}

// m_ConstantInt on an operand
fn sl_binop_with_cint(v: i32, o: i64) -> bool { opcode_of(v) == o && sl_is_cint(op(v, 1)) }

// allocateCandidatesAndFindBasisForAdd(LHS, RHS, I)
fn sl_allocate_add_lr(lhs: i32, rhs: i32, i: i32) {
    if sl_binop_with_cint(rhs, OP_MUL) {
        sl_allocate(SK_ADD, sc_get_scev(lhs), op(rhs, 1), op(rhs, 0), i);
    } else if sl_binop_with_cint(rhs, OP_SHL) {
        let sh = op(rhs, 1);
        let w = ty_bits(vals[sh].ty);
        let sa = ci_ap(sh);
        // APInt::operator<<(const APInt &): a shift amount >= the width gives zero
        var r = ap_zero(w);
        if ap_ult_u64(sa, w as u64) { r = ap_shl(ap_u64(1, w), ap_zext64(sa) as i64); }
        sl_allocate(SK_ADD, sc_get_scev(lhs), c_int_ap(vals[sh].ty, r), op(rhs, 0), i);
    } else {
        sl_allocate(SK_ADD, sc_get_scev(lhs), c_int(vals[i].ty, 1), rhs, i);
    }
}

// m_c_Add(m_Value(B), m_ConstantInt(C)) / m_c_Or: (B, C) or (-1, -1)
fn sl_match_commutative_cint(a: i32, o: i64) -> i32, i32 {
    if !(opcode_of(a) == o) { return -1, -1; }
    if sl_is_cint(op(a, 1)) { return op(a, 0), op(a, 1); }
    if sl_is_cint(op(a, 0)) { return op(a, 1), op(a, 0); }
    return -1, -1;
}

// allocateCandidatesAndFindBasisForMul(LHS, RHS, I)
fn sl_allocate_mul_lr(lhs: i32, rhs: i32, i: i32) {
    let b1, c1 = sl_match_commutative_cint(lhs, OP_ADD);
    if b1 >= 0 { sl_allocate(SK_MUL, sc_get_scev(b1), c1, rhs, i); return; }
    let b2, c2 = sl_match_commutative_cint(lhs, OP_OR);
    if b2 >= 0 && have_no_common_bits_set(b2, c2, -1) { sl_allocate(SK_MUL, sc_get_scev(b2), c2, rhs, i); return; }
    sl_allocate(SK_MUL, sc_get_scev(lhs), c_int(vals[i].ty, 0), rhs, i);
}

// allocateCandidatesAndFindBasisForGEP(GEP)
fn sl_allocate_gep(g: i32) {
    if ty_is_vector(vals[g].ty) { return; }
    var ie: i32[>..<] = [];
    for k in 1..nops(g) { let e = sc_get_scev(op(g, k)); ie.push(e); }
    let iw = sl_gep_index_bits(g);
    let pit = ty_int(iw);
    var agg: i32 = gep_src_ty(g);
    for k in 1..nops(g) {
        var ity: i32 = -1;
        var stride: i64 = 0;
        var is_struct = false;
        if k == 1 { ity = agg; stride = dl_alloc_size(agg); }
        else if ty_kind(agg) == TK_STRUCT { is_struct = true; ity = ty_field(agg, cint_lo(op(g, k)) as i64); }
        else { ity = ty_elem(agg); stride = dl_gep_stride(agg, ity); }
        if k > 1 { agg = ity; }
        if is_struct { continue; }
        let orig = ie[k - 1];
        let z = sc_get_zero(sc_ty(orig));
        ie[k - 1] = z;
        // the operand stack must not be held across calls that use it
        let b = ss.len;
        for e in ie { ss.push(e); }
        let base = nr_get_gep_expr(g, b);
        ss.resize(b);
        let ai = op(g, k);
        let esz = c_int(pit, stride);
        if ty_bits(vals[ai].ty) <= iw { sl_allocate(SK_GEP, base, esz, ai, g); }
        if is_inst(ai) && iop(ai) == OP_SEXT && ty_bits(vals[op(ai, 0)].ty) <= iw {
            sl_allocate(SK_GEP, base, esz, op(ai, 0), g);
        }
        ie[k - 1] = orig;
    }
}

// allocateCandidatesAndFindBasis(I)
fn sl_allocate_inst(i: i32) {
    let o = iop(i);
    if o == OP_ADD || o == OP_MUL {
        if ty_kind(vals[i].ty) != TK_INT { return; }
        let l = op(i, 0);
        let r = op(i, 1);
        if o == OP_ADD { sl_allocate_add_lr(l, r, i); if l != r { sl_allocate_add_lr(r, l, i); } }
        else { sl_allocate_mul_lr(l, r, i); if l != r { sl_allocate_mul_lr(r, l, i); } }
    } else if o == OP_GEP {
        sl_allocate_gep(i);
    }
}

// DependencyGraph[I] (creating the key)
fn sl_dg_row(i: i32) -> i64 {
    var row = hm_get(sl_dg, i as u64, -1);
    if row < 0 {
        row = sl_dg_keys.len;
        sl_dg_keys.push(i); sl_dg_head.push(-1); sl_dg_tail.push(-1);
        hm_put(sl_dg, i as u64, row);
    }
    return row;
}
fn sl_dg_add_edge(from: i32, to: i32) {
    let row = sl_dg_row(from);
    sl_dg_v.push(to);
    sl_dg_next.push(-1);
    let e = sl_dg_v.len - 1;
    if sl_dg_tail[row] >= 0 { sl_dg_next[sl_dg_tail[row]] = e; } else { sl_dg_head[row] = e; }
    sl_dg_tail[row] = e;
}

// addDependency(C, Basis)
fn sl_add_dependency(c: i64) {
    let cd = sl_cands[c];
    if cd.basis >= 0 { sl_dg_add_edge(sl_cands[cd.basis].ins, cd.ins); }
    fn propagate(inst: i32, ci: i32) {
        let row = hm_get(sl_rc, inst as u64, -1);
        if row < 0 { return; }
        var it = sl_rc_head[row];
        var any = false;
        while it >= 0 { if sl_cands[sl_rc_v[it]].basis >= 0 { any = true; } it = sl_rc_next[it]; }
        if any { sl_dg_add_edge(inst, ci); }
    }
    if cd.delta >= 0 && is_inst(cd.delta) { propagate(cd.delta, cd.ins); }
    if is_inst(cd.stride) { propagate(cd.stride, cd.ins); }
}

// sortCandidateInstructions()
fn sl_sort_candidate_instructions(out: i32[>..<]&) {
    out.clear();
    var indeg = hm_new();
    for k in sl_dg_keys.len {
        let key = sl_dg_keys[k];
        if !hm_has(indeg, key as u64) { hm_put(indeg, key as u64, 0); }
        var it = sl_dg_head[k];
        while it >= 0 {
            let ch = sl_dg_v[it];
            hm_put(indeg, ch as u64, hm_get(indeg, ch as u64, 0) + 1);
            it = sl_dg_next[it];
        }
    }
    var wl: i32[>..<] = [];
    for k in sl_dg_keys.len { if hm_get(indeg, sl_dg_keys[k] as u64, 0) == 0 { wl.push(sl_dg_keys[k]); } }
    var visited = hm_new();
    var h: i64 = 0;
    while h < wl.len {
        let i = wl[h];
        h++;
        if hm_has(visited, i as u64) { continue; }
        hm_put(visited, i as u64, 1);
        out.push(i);
        let row = sl_dg_row(i);
        var it = sl_dg_head[row];
        while it >= 0 {
            let nx = sl_dg_v[it];
            let d = hm_get(indeg, nx as u64, 0) - 1;
            hm_put(indeg, nx as u64, d);
            if d == 0 { wl.push(nx); }
            it = sl_dg_next[it];
        }
    }
    if out.len != sl_dg_keys.len { fatal("internal: StraightLineStrengthReduce: the dependency graph has a cycle"); }
}

// pickRewriteCandidate(I): -1 = nullptr
fn sl_pick_rewrite_candidate(i: i32) -> i64 {
    let row = hm_get(sl_rc, i as u64, -1);
    if row < 0 { return -1; }
    var lst: i32[>..<] = [];
    var it = sl_rc_head[row];
    while it >= 0 { lst.push(sl_rc_v[it]); it = sl_rc_next[it]; }
    var best: i64 = -1;
    var be = SE_UNKNOWN;
    var k = lst.len;
    while k > 0 {
        k--;
        let c = lst[k] as i64;
        if sl_cands[c].basis >= 0 {
            let e = sl_rewrite_efficiency(c);
            if e > be { be = e; best = c; }
        }
    }
    return best;
}

fn sl_sext_or_trunc(v: i32, t: i32) -> i32 {
    if vals[v].ty == t { return v; }
    let o = if ty_bits(vals[v].ty) < ty_bits(t) { OP_SEXT } else { OP_TRUNC };
    return irb_cast(o, v, t, "", true);
}
fn sl_neg(v: i32) -> i32 { irb_binop(OP_SUB, c_null(vals[v].ty), v, "", true) }

// emitBump's CreateMul(LHS, RHS)
fn sl_create_mul(l: i32, r: i32) -> i32 {
    if sl_is_cint(r) {
        let cr = ci_ap(r);
        let dt = ty_int(cr.w as i64);
        if ap_is_pow2(cr) { return irb_binop(OP_SHL, l, c_int(dt, ap_log2(cr)), "", true); }
        if ap_is_neg_pow2(cr) {
            let s = irb_binop(OP_SHL, l, c_int(dt, ap_log2(ap_neg(cr))), "", true);
            return sl_neg(s);
        }
    }
    return irb_binop(OP_MUL, l, r, "", true);
}

// emitBump(Basis, C, Builder, DL): -1 = nullptr
fn sl_emit_bump(c: i64) -> i32 {
    let cd = sl_cands[c];
    let delta = cd.delta;
    if sl_is_cint(delta) && cint_is_zero(delta) { return -1; }
    if cd.dkind == SD_INDEX {
        let d = ci_ap(delta);
        if ap_is_one(d) { return cd.stride; }
        if ap_is_all_ones(d) { return sl_neg(cd.stride); }
        let es = sl_sext_or_trunc(cd.stride, ty_int(d.w as i64));
        return sl_create_mul(es, delta);
    }
    var bump = delta;
    if cd.dkind == SD_STRIDE {
        if cd.kind == SK_GEP {
            let g = cd.ins;
            bump = sl_sext_or_trunc(bump, ty_int(dl_ptr(ptr_as(ty_scalar(vals[op(g, 0)].ty))).idx));
        }
        if !sl_cint_is(cd.index, 1) {
            let ei = sl_sext_or_trunc(cd.index, vals[bump].ty);
            bump = sl_create_mul(bump, ei);
        }
    }
    return bump;
}

// RecursivelyDeleteTriviallyDeadInstructions(V) (no TLI); ScalarEvolution's value handles drop deleted values
fn sl_delete_dead(v: i32) {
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
        sc_erase_value_from_map(i);
        inst_erase_from_parent(i);
    }
}

// rewriteCandidate(C)
fn sl_rewrite_candidate(c: i64, dead: i32[>..<]&) {
    let ins = sl_cands[c].ins;
    let basis_ins = sl_cands[sl_cands[c].basis].ins;
    irb_set_before(ins);
    irb_set_prefix("");
    let bump = sl_emit_bump(c);
    var red: i32 = -1;
    if bump < 0 {
        red = basis_ins;
    } else {
        let k = sl_cands[c].kind;
        if k == SK_ADD || k == SK_MUL {
            // m_Neg(m_Value(NegBump))
            if opcode_of(bump) == OP_SUB && sl_is_cint(op(bump, 0)) && cint_is_zero(op(bump, 0)) {
                red = irb_binop(OP_SUB, basis_ins, op(bump, 1), "", true);
                sl_delete_dead(bump);
            } else {
                red = irb_binop(OP_ADD, basis_ins, bump, "", true);
            }
        } else {
            let inb = (gep_flags(ins) & GEP_INBOUNDS) != 0;
            let fl: u8 = if inb { GEP_INBOUNDS | GEP_NUSW } else { 0 };
            red = irb_gep(T_I8, basis_ins, [bump], fl, "", true);
        }
        if vals[ins].name >= 0 {
            var buf: u8[>..] = [];
            buf.append(sbytes(vals[ins].name));
            set_name(ins, "");
            if !is_constant(red) { set_name(red, buf); }
        }
    }
    rauw(ins, red);
    dead.push(ins);
}

// StraightLineStrengthReducePass::run(F, AM)
fn slsr_run(fv: i32) -> u32 {
    dt_get(fv, DT_DOM);
    scev_get(fv);
    tti_init_function(fv, globs[glob_of(fv)].module);
    let sv_tli = local_have_tli;
    local_have_tli = false;
    sl_reset();
    // depth_first(DT)
    var stk: i32[>..<] = [];
    var nxt: i32[>..<] = [];
    let root = func_entry(fv);
    stk.push(root); nxt.push(dt_first_child(fv, DT_DOM, root));
    var visit = true;
    while stk.len > 0 {
        if visit {
            let bb = stk[stk.len - 1];
            var i = block_first(bb);
            while i >= 0 { sl_allocate_inst(i); i = inst_next(i); }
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
    for c in sl_cands.len {
        sl_dg_row(sl_cands[c].ins);
        sl_add_dependency(c);
    }
    var sorted: i32[>..<] = [];
    sl_sort_candidate_instructions(sorted);
    var dead: i32[>..<] = [];
    var k = sorted.len;
    while k > 0 {
        k--;
        let c = sl_pick_rewrite_candidate(sorted[k]);
        if c >= 0 { sl_rewrite_candidate(c, dead); }
    }
    for d in dead { if !is_dead(d) { sl_delete_dead(d); } }
    let changed = dead.len > 0;
    sl_reset();
    local_have_tli = sv_tli;
    if !changed { return PA_ALL; }
    return PA_CFG | ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_SCEV);
}
