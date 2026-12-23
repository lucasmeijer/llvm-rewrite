// InductiveRangeCheckElimination: port of llvm/lib/Transforms/Scalar/InductiveRangeCheckElimination.cpp (IRCEPass,
// InductiveRangeCheck parsing, computeSafeIterationSpace, Intersect{Signed,Unsigned}Range, calculateSubRanges,
// estimatedTripCount, InductiveRangeCheckElimination::run) and llvm/lib/Transforms/Utils/LoopConstrainer.cpp
// (LoopStructure::parseLoopStructure, isSafe{Increasing,Decreasing}Bound, DisableAllLoopOptsOnLoop,
// LoopConstrainer: cloneLoop, changeIterationSpaceEnd, rewriteIncomingValuesForPHIs, createPreheader,
// addToParentLoopIfNeeded, createClonedLoopStructure, run), plus LoopUtils' isKnown{Non,}NegativeInLoop and
// cannotBe{Min,Max}InLoop.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import apint;
import cfold;
import constfold;
import implied;
import pm;
import domtree;
import loopinfo;
import loopsimplify;
import loopsimplify_pass;
import lcssa;
import loop_md;
import analyses;
import scev;
import scev_create;
import scev_pred;
import scev_btc;
import scev_eval;
import scev_lt;
import scev_range;
import scev_guards;
import scev_update;
import scev_expander;
import scev_print;
import value_mapper;
import clone_function;
import bpi;
import bfi;
import tti;
import cfgutil;
import flags;
import sroa;
import ic_common;

// InductiveRangeCheck: Begin + Step * I checked against End; the check is operand `ck` of `cu`
struct IRC { begin: i32, step: i32, end: i32, cu: i32, ck: i64 }

// LoopStructure
struct IrLS {
    ok: bool, header: i32, latch: i32, latch_br: i32, latch_exit: i32, exit_idx: i64,
    start: i32, step: i32, base: i32, increasing: bool, exit_at: i32, signed: bool, exit_count_ty: i32,
}
fn ir_ls_none() -> IrLS {
    IrLS { ok: false, header: -1, latch: -1, latch_br: -1, latch_exit: -1, exit_idx: 0, start: -1, step: -1, base: -1,
           increasing: false, exit_at: -1, signed: false, exit_count_ty: -1 }
}
// RewrittenRangeInfo
struct IrRRI { pseudo_exit: i32, exit_selector: i32, phis_at: i64, nphis: i64, ind_var_end: i32 }
fn ir_rri_none() -> IrRRI { IrRRI { pseudo_exit: -1, exit_selector: -1, phis_at: 0, nphis: 0, ind_var_end: -1 } }

var ir_fn: i32 = -1;
var ir_loop_size_cutoff: i64 = 64;
var ir_print_changed: bool = false;
var ir_print_checks: bool = false;
var ir_skip_profitability: bool = false;
var ir_min_eliminated: i64 = 10;
var ir_allow_unsigned_latch: bool = true;
var ir_allow_narrow_latch: bool = true;
var ir_max_type_size: i64 = 32;
var ir_print_scaled: bool = false;
var ir_phi_pool: i32[>..<];        // RRI.PHIValuesAtPseudoExit runs

fn ir_read_flags() {
    ir_loop_size_cutoff = flag_int("irce-loop-size-cutoff", 64);
    ir_print_changed = flag_bool("irce-print-changed-loops", false);
    ir_print_checks = flag_bool("irce-print-range-checks", false);
    ir_skip_profitability = flag_bool("irce-skip-profitability-checks", false);
    ir_min_eliminated = flag_int("irce-min-eliminated-checks", 10);
    ir_allow_unsigned_latch = flag_bool("irce-allow-unsigned-latch", true);
    ir_allow_narrow_latch = flag_bool("irce-allow-narrow-latch", true);
    ir_max_type_size = flag_int("irce-max-type-size-for-overflow-check", 32);
    ir_print_scaled = flag_bool("irce-print-scaled-boundary-range-checks", false);
}

fn ir_smax_const(bits: i64) -> i32 { sc_get_constant(ap_ones_lo(bits, bits - 1)) }
fn ir_smin_const(bits: i64) -> i32 { sc_get_constant(ap_one_bit(bits, bits - 1)) }
fn ap_ones_lo(w: i64, n: i64) -> AP { ap_sub(ap_one_bit(w, n), ap_u64(1, w)) }

// LoopUtils
fn ir_known_negative_in_loop(s: i32, l: i32) -> bool {
    sc_is_available_at_loop_entry(s, l) && sc_is_loop_entry_guarded_by_cond(l, P_SLT, s, sc_get_zero(sc_ty(s)))
}
fn ir_known_non_negative_in_loop(s: i32, l: i32) -> bool {
    sc_is_available_at_loop_entry(s, l) && sc_is_loop_entry_guarded_by_cond(l, P_SGE, s, sc_get_zero(sc_ty(s)))
}
fn ir_cannot_be_min_in_loop(s: i32, l: i32, signed: bool) -> bool {
    let w = sc_bits(s);
    let mn = if signed { ap_one_bit(w, w - 1) } else { ap_zero(w) };
    return sc_is_available_at_loop_entry(s, l) &&
           sc_is_loop_entry_guarded_by_cond(l, if signed { P_SGT } else { P_UGT }, s, sc_get_constant(mn));
}
fn ir_cannot_be_max_in_loop(s: i32, l: i32, signed: bool) -> bool {
    let w = sc_bits(s);
    let mx = if signed { ap_ones_lo(w, w - 1) } else { ap_ones(w) };
    return sc_is_available_at_loop_entry(s, l) &&
           sc_is_loop_entry_guarded_by_cond(l, if signed { P_SLT } else { P_ULT }, s, sc_get_constant(mx));
}

fn ir_is_loop_invariant_value(v: i32, l: i32) -> bool { sc_is_loop_invariant(sc_get_scev(v), l) }

// parseIvAgaisntLimit: ok, index (addrec), end
fn ir_parse_iv_against_limit(lhs: i32, rhs: i32, p: i64) -> bool, i32, i32 {
    let ar = sc_get_scev(lhs);
    if !sc_is_addrec(ar) { return false, -1, -1; }
    let bits = sc_bits(ar);
    if p == P_SGE {
        if is_cint(rhs) && ap_is_zero(ci_ap(rhs)) { return true, ar, ir_smax_const(bits); }
        return false, -1, -1;
    }
    if p == P_SGT {
        if is_cint(rhs) && ap_is_all_ones(ci_ap(rhs)) { return true, ar, ir_smax_const(bits); }
        return false, -1, -1;
    }
    if p == P_SLT || p == P_ULT { return true, ar, sc_get_scev(rhs); }
    if p == P_SLE || p == P_ULE {
        let one = sc_get_one(vals[rhs].ty);
        let rs = sc_get_scev(rhs);
        if sc_will_not_overflow(OP_ADD, p == P_SLE, rs, one, -1) { return true, ar, sc_add(rs, one); }
        return false, -1, -1;
    }
    return false, -1, -1;
}

// getExprScaledIfOverflow(BinOp, LHS, RHS): -1 = nullptr
fn ir_expr_scaled_if_overflow(o: i64, lhs: i32, rhs: i32, signed: bool, cx: i32) -> i32 {
    if sc_will_not_overflow(o, signed, lhs, rhs, cx) {
        return if o == OP_ADD { sc_add(lhs, rhs) } else { sc_minus(lhs, rhs) };
    }
    let w = sc_bits(lhs);
    if w > ir_max_type_size { return -1; }
    let wt = ty_int(w * 2);
    let a = sc_get_sign_extend(lhs, wt, 0);
    let b = sc_get_sign_extend(rhs, wt, 0);
    return if o == OP_ADD { sc_add(a, b) } else { sc_minus(a, b) };
}

// reassociateSubLHS
fn ir_reassociate_sub_lhs(l: i32, vlhs: i32, irhs: i32, p0: i64) -> bool, i32, i32 {
    if !(is_inst(vlhs) && iop(vlhs) == OP_SUB) && !(vals[vlhs].kind == VK_CEXPR && iop(vlhs) == OP_SUB) { return false, -1, -1; }
    var iv = sc_get_scev(op(vlhs, 0));
    var off = sc_get_scev(op(vlhs, 1));
    var limit = sc_get_scev(irhs);
    var p = p0;
    var off_sub = false;
    if sc_is_loop_invariant(iv, l) { let t = iv; iv = off; off = t; }
    else if sc_is_loop_invariant(off, l) { off_sub = true; }
    else { return false, -1, -1; }
    if !sc_is_addrec(iv) { return false, -1, -1; }
    let signed = pred_is_signed(p0);
    let cx = if is_inst(vlhs) { vlhs } else { -1 };
    if off_sub {
        limit = ir_expr_scaled_if_overflow(OP_ADD, off, limit, signed, cx);
    } else {
        limit = ir_expr_scaled_if_overflow(OP_SUB, off, limit, signed, cx);
        p = pred_swapped(p);
    }
    if p == P_SLT || p == P_SLE {
        if p == P_SLE && limit >= 0 {
            limit = ir_expr_scaled_if_overflow(OP_ADD, limit, sc_get_one(sc_ty(limit)), signed, cx);
        }
        if limit >= 0 { return true, iv, limit; }
    }
    return false, -1, -1;
}

// parseRangeCheckICmp
fn ir_parse_range_check_icmp(l: i32, ici: i32) -> bool, i32, i32 {
    var p = insts[inst_of(ici)].pred as i64;
    var lhs = op(ici, 0);
    var rhs = op(ici, 1);
    if !ty_is_int(vals[lhs].ty) { return false, -1, -1; }
    if ir_is_loop_invariant_value(lhs, l) {
        let t = lhs; lhs = rhs; rhs = t;
        p = pred_swapped(p);
    } else if !ir_is_loop_invariant_value(rhs, l) {
        return false, -1, -1;
    }
    let ok, idx, e = ir_parse_iv_against_limit(lhs, rhs, p);
    if ok { return true, idx, e; }
    let ok2, idx2, e2 = ir_reassociate_sub_lhs(l, lhs, rhs, p);
    if ok2 { return true, idx2, e2; }
    return false, -1, -1;
}

// m_LogicalAnd(m_Value(), m_Value()): `and` of i1 (or of i1 vectors) or `select c, x, false`
fn ir_is_logical_and(v: i32) -> bool {
    if !is_inst(v) { return false; }
    if iop(v) == OP_AND { return ty_bits(ty_scalar(vals[v].ty)) == 1 && ty_is_int(ty_scalar(vals[v].ty)); }
    if iop(v) == OP_SELECT {
        let f = op(v, 2);
        return vals[op(v, 0)].ty == vals[v].ty && is_constant(f) && is_null_value(f) && ty_bits(ty_scalar(vals[v].ty)) == 1;
    }
    return false;
}

// extractRangeChecksFromCond(L, SE, ConditionUse, Checks, Visited)
recursive fn ir_extract_from_cond(l: i32, cu: i32, ck: i64, checks: IRC[>..<]&, visited: i32[>..<]&) {
    let c = op(cu, ck);
    for x in visited { if x == c { return; } }
    visited.push(c);
    if ir_is_logical_and(c) {
        ir_extract_from_cond(l, c, 0, checks, visited);
        ir_extract_from_cond(l, c, 1, checks, visited);
        return;
    }
    if !(is_inst(c) && iop(c) == OP_ICMP) { return; }
    let ok, idx, e = ir_parse_range_check_icmp(l, c);
    if !ok { return; }
    if sc_loop(idx) != l || !sc_is_affine(idx) { return; }
    checks.push(IRC { begin: sc_op(idx, 0), step: sc_get_step_recurrence(idx), end: e, cu: cu, ck: ck });
}

// extractRangeChecksFromBranch(BI, L, SE, BPI, EstimatedTripCount, Checks, Changed): returns Changed
fn ir_extract_from_branch(bi: i32, l: i32, has_etc: bool, etc: u64, checks: IRC[>..<]&) -> bool {
    if inst_parent(bi) == loop_latch(l) { return false; }
    let idx: i64 = if loop_contains(l, term_succ(bi, 0)) { 0 } else { 1 };
    if !ir_skip_profitability {
        let sp = bpi_edge_prob_idx(inst_parent(bi), idx);
        if has_etc {
            let eec = bp_scale(sp, etc);
            if eec < (ir_min_eliminated as u64) { return false; }
        } else {
            if sp < bp_new(15, 16) { return false; }
        }
    }
    var changed = false;
    if idx != 0 {
        cu_invert_branch(bi);
        bpi_swap_succ_edges(inst_parent(bi));
        changed = true;
    }
    var visited: i32[>..<] = [];
    ir_extract_from_cond(l, bi, 0, checks, visited);
    return changed;
}
// BranchProbabilityInfo::swapSuccEdgesProbabilities
fn bpi_swap_succ_edges(bb: i32) {
    let p = bpi_edges(bb);
    if p < 0 { return; }
    let t = bpi_probs[p];
    bpi_probs[p] = bpi_probs[p + 1];
    bpi_probs[p + 1] = t;
}

fn ir_noop_or_extend(s: i32, t: i32, signed: bool) -> i32 {
    if signed { sc_get_noop_or_sign_extend(s, t) } else { sc_get_noop_or_zero_extend(s, t) }
}

// computeSafeIterationSpace(SE, IndVar, IsLatchSigned): ok, begin, end
fn ir_safe_iteration_space(rc: IRC, ivar: i32, latch_signed: bool, l: i32) -> bool, i32, i32 {
    let ivt = sc_ty(ivar);
    let rct = sc_ty(rc.begin);
    let et = sc_ty(rc.end);
    if !ty_is_int(ivt) || !ty_is_int(rct) { return false, -1, -1; }
    if ty_bits(ivt) > ty_bits(rct) { return false, -1, -1; }
    if !sc_is_affine(ivar) { return false, -1, -1; }
    let a = ir_noop_or_extend(sc_op(ivar, 0), rct, latch_signed);
    let b = ir_noop_or_extend(sc_get_step_recurrence(ivar), rct, latch_signed);
    if !sc_is_const(b) { return false, -1, -1; }
    let c = rc.begin;
    let d = rc.step;
    if !sc_is_const(d) || d != b { return false, -1, -1; }
    let w = ty_bits(rct);
    let simax = ir_smax_const(w);
    let simin = ir_smin_const(w);
    let m = sc_minus(c, a);
    let zero = sc_get_zero(sc_ty(m));
    var rend = rc.end;
    var ewno = sc_get_one(rct);
    if ty_bits(et) > w {
        if ir_print_scaled { ir_print_range_check_scaled(rc, l); }
        ewno = sc_get_truncate(ir_check_will_not_overflow(rend, simax, simin, l), rct, 0);
        rend = sc_get_truncate(rend, rct, 0);
    }
    let rt = sc_mul(ir_check_non_negative(rend, l), ewno);
    let bg = sc_mul(ir_clamped_subtract(zero, m, latch_signed, simax), rt);
    let en = sc_mul(ir_clamped_subtract(rend, m, latch_signed, simax), rt);
    return true, bg, en;
}
// ClampedSubtract(X, Y)
fn ir_clamped_subtract(x: i32, y: i32, latch_signed: bool, simax: i32) -> i32 {
    if latch_signed {
        let xm = sc_minus(x, simax);
        return sc_get_minus(x, sc_smax(y, xm), SF_NSW, 0);
    }
    return sc_get_minus(x, sc_smin(x, y), SF_NUW, 0);
}
// SCEVCheckNonNegative(X)
fn ir_check_non_negative(x: i32, l: i32) -> i32 {
    let zero = sc_get_zero(sc_ty(x));
    let one = sc_get_one(sc_ty(x));
    if ir_known_non_negative_in_loop(x, l) { return one; }
    if ir_known_negative_in_loop(x, l) { return zero; }
    let neg_one = sc_get_negative(one, SF_ANY);
    return sc_add(sc_smax(sc_smin(x, zero), neg_one), one);
}
// SCEVCheckWillNotOverflow(X)
fn ir_check_will_not_overflow(x: i32, simax: i32, simin: i32, l: i32) -> i32 {
    let smax_ext = sc_get_sign_extend(simax, sc_ty(x), 0);
    let ov = ir_check_non_negative(sc_minus(smax_ext, x), l);
    let smin_ext = sc_get_sign_extend(simin, sc_ty(x), 0);
    let un = ir_check_non_negative(sc_minus(x, smin_ext), l);
    return sc_mul(ov, un);
}

// Range::isEmpty
fn ir_range_empty(b: i32, e: i32, signed: bool) -> bool {
    if b == e { return true; }
    return sc_is_known_predicate(if signed { P_SGE } else { P_UGE }, b, e);
}
// Intersect{Signed,Unsigned}Range(SE, R1, R2): ok, begin, end
fn ir_intersect(signed: bool, has1: bool, b1: i32, e1: i32, b2: i32, e2: i32) -> bool, i32, i32 {
    if ir_range_empty(b2, e2, signed) { return false, -1, -1; }
    if !has1 { return true, b2, e2; }
    if sc_ty(b1) != sc_ty(b2) { return false, -1, -1; }
    let nb = if signed { sc_smax(b1, b2) } else { sc_umax(b1, b2) };
    let ne = if signed { sc_smin(e1, e2) } else { sc_umin(e1, e2) };
    if ir_range_empty(nb, ne, signed) { return false, -1, -1; }
    return true, nb, ne;
}

// calculateSubRanges: ok, low limit (-1 = none), high limit (-1 = none)
fn ir_calculate_sub_ranges(rb: i32, re: i32, ls: IrLS) -> bool, i32, i32 {
    let rty = sc_ty(rb);
    if !ir_allow_narrow_latch && rty != ls.exit_count_ty { return false, -1, -1; }
    if ty_bits(rty) < ty_bits(ls.exit_count_ty) { return false, -1, -1; }
    let sp = ls.signed;
    let start = ir_noop_or_extend(sc_get_scev(ls.start), rty, sp);
    let end = ir_noop_or_extend(sc_get_scev(ls.exit_at), rty, sp);
    let one = sc_get_one(rty);
    var smallest: i32 = -1;
    var greatest: i32 = -1;
    var gseen: i32 = -1;
    if ls.increasing {
        smallest = start;
        greatest = end;
        gseen = sc_minus(end, one);
    } else {
        smallest = sc_add(end, one);
        greatest = sc_add(start, one);
        gseen = start;
    }
    let ple = if sp { P_SLE } else { P_ULE };
    let plt = if sp { P_SLT } else { P_ULT };
    var lo: i32 = -1;
    var hi: i32 = -1;
    if !sc_is_known_predicate(ple, rb, smallest) { lo = ir_clamp(rb, smallest, greatest, sp); }
    if !sc_is_known_predicate(plt, gseen, re) { hi = ir_clamp(re, smallest, greatest, sp); }
    return true, lo, hi;
}
fn ir_clamp(s: i32, smallest: i32, greatest: i32, signed: bool) -> i32 {
    if signed { sc_smax(smallest, sc_smin(greatest, s)) } else { sc_umax(smallest, sc_umin(greatest, s)) }
}

// ---------------------------------------------------------------------------------------------
// LoopConstrainer.cpp

// isLoopEntryGuardedByCond with the loop-guards retry
fn ir_entry_guarded(l: i32, p: i64, start: i32, bound: i32) -> bool {
    if sc_is_loop_entry_guarded_by_cond(l, p, start, bound) { return true; }
    let sg = sc_apply_loop_guards(start, l);
    let bg = sc_apply_loop_guards(bound, l);
    return sc_is_loop_entry_guarded_by_cond(l, p, sg, bg);
}
fn ir_is_relational_strict(p: i64) -> bool { p == P_SLT || p == P_SGT || p == P_ULT || p == P_UGT }

// isSafeDecreasingBound
fn ir_safe_decreasing_bound(start: i32, bound: i32, step: i32, p: i64, exit_idx: i64, l: i32) -> bool {
    if !ir_is_relational_strict(p) { return false; }
    if !sc_is_available_at_loop_entry(bound, l) { return false; }
    let signed = pred_is_signed(p);
    let bp = if signed { P_SGT } else { P_UGT };
    if exit_idx == 1 { return ir_entry_guarded(l, bp, start, bound); }
    let spo = sc_add(step, sc_get_one(sc_ty(step)));
    let w = sc_bits(bound);
    let mn = if signed { ap_one_bit(w, w - 1) } else { ap_zero(w) };
    let limit = sc_minus(sc_get_constant(mn), spo);
    let mo = sc_minus(bound, sc_get_one(sc_ty(bound)));
    return ir_entry_guarded(l, bp, start, mo) && ir_entry_guarded(l, bp, bound, limit);
}
// isSafeIncreasingBound
fn ir_safe_increasing_bound(start: i32, bound: i32, step: i32, p: i64, exit_idx: i64, l: i32) -> bool {
    if !ir_is_relational_strict(p) { return false; }
    if !sc_is_available_at_loop_entry(bound, l) { return false; }
    let signed = pred_is_signed(p);
    let bp = if signed { P_SLT } else { P_ULT };
    if exit_idx == 1 { return ir_entry_guarded(l, bp, start, bound); }
    let smo = sc_minus(step, sc_get_one(sc_ty(step)));
    let w = sc_bits(bound);
    let mx = if signed { ap_ones_lo(w, w - 1) } else { ap_ones(w) };
    let limit = sc_minus(sc_get_constant(mx), smo);
    return ir_entry_guarded(l, bp, start, sc_add(bound, step)) && ir_entry_guarded(l, bp, bound, limit);
}

// getNarrowestLatchMaxTakenCountEstimate
fn ir_narrowest_latch_max_taken_count(l: i32) -> i32 {
    let fb = sc_get_exit_count(l, loop_latch(l), BTC_SYMBOLIC_MAX, false);
    if sc_is_cnc(fb) { return sc_get_symbolic_max_backedge_taken_count(l); }
    return fb;
}

// HasNoSignedWrap(AR)
fn ir_has_no_signed_wrap(ar: i32) -> bool {
    if sc_has_nsw(ar) { return true; }
    let w = sc_bits(ar);
    let wt = ty_int(w * 2);
    let ext = sc_get_sign_extend(ar, wt, 0);
    if sc_is_addrec(ext) {
        let es = sc_get_sign_extend(sc_op(ar, 0), wt, 0);
        let est = sc_get_sign_extend(sc_get_step_recurrence(ar), wt, 0);
        if sc_op(ext, 0) == es && sc_get_step_recurrence(ext) == est { return true; }
    }
    return sc_has_nsw(ar);
}

let IR_CLONED_TAG: const u8[:] = "loop_constrainer.loop.clone";

// LoopStructure::parseLoopStructure(SE, L, AllowUnsignedLatchCond, FailureReason)
fn ir_parse_loop_structure(l: i32) -> IrLS {
    if !loop_is_simplify_form(l) { return ir_ls_none(); }
    let latch = loop_latch(l);
    if inst_get_md(block_terminator(latch), md_kind_id(IR_CLONED_TAG)) >= 0 { return ir_ls_none(); }
    if !loop_is_exiting(l, latch) { return ir_ls_none(); }
    let header = loop_header(l);
    let ph = loop_preheader(l);
    if ph < 0 { return ir_ls_none(); }
    let lbr = block_terminator(latch);
    if iop(lbr) != OP_CONDBR { return ir_ls_none(); }
    let exit_idx: i64 = if term_succ(lbr, 0) == header { 1 } else { 0 };
    let ici = op(lbr, 0);
    if !(is_inst(ici) && iop(ici) == OP_ICMP) || !ty_is_int(vals[op(ici, 0)].ty) { return ir_ls_none(); }
    let maxbe = ir_narrowest_latch_max_taken_count(l);
    if sc_is_cnc(maxbe) { return ir_ls_none(); }
    var p = insts[inst_of(ici)].pred as i64;
    var lv = op(ici, 0);
    var ls = sc_get_scev(lv);
    let ivty: i32 = vals[lv].ty;
    var rv = op(ici, 1);
    var rs = sc_get_scev(rv);
    if !sc_is_addrec(ls) {
        if sc_is_addrec(rs) {
            let t = ls; ls = rs; rs = t;
            let tv = lv; lv = rv; rv = tv;
            p = pred_swapped(p);
        } else { return ir_ls_none(); }
    }
    let base = ls;
    if sc_loop(base) != l { return ir_ls_none(); }
    if !sc_is_affine(base) { return ir_ls_none(); }
    let steprec = sc_get_step_recurrence(base);
    if !sc_is_const(steprec) { return ir_ls_none(); }
    let step_ci = sc_value(steprec);
    let is_eq = p == P_EQ || p == P_NE;
    if is_eq && !ir_has_no_signed_wrap(base) { return ir_ls_none(); }
    let step_ap = ci_ap(step_ci);
    let increasing = !ap_is_neg(step_ap);
    var signed = false;
    let start_next = sc_op(base, 0);
    let addend = sc_get_negative(sc_get_step_recurrence(base), SF_ANY);
    let ivstart = sc_add(start_next, addend);
    let step = sc_get_scev(step_ci);
    var fixed_right: i32 = -1;
    if is_inst(rv) && loop_contains(l, inst_parent(rv)) { fixed_right = rs; }
    if increasing {
        var decreased = false;
        if ap_is_one(step_ap) {
            if p == P_NE && exit_idx == 1 {
                if ir_known_non_negative_in_loop(ivstart, l) && ir_known_non_negative_in_loop(rs, l) { p = P_ULT; }
                else { p = P_SLT; }
            } else if p == P_EQ && exit_idx == 0 {
                if sc_has_nuw(base) && ir_cannot_be_min_in_loop(rs, l, false) {
                    p = P_UGT;
                    rs = sc_minus(rs, sc_get_one(sc_ty(rs)));
                    decreased = true;
                } else if ir_cannot_be_min_in_loop(rs, l, true) {
                    p = P_SGT;
                    rs = sc_minus(rs, sc_get_one(sc_ty(rs)));
                    decreased = true;
                }
            }
        }
        let ltp = p == P_SLT || p == P_ULT;
        let gtp = p == P_SGT || p == P_UGT;
        if !((ltp && exit_idx == 1) || (gtp && exit_idx == 0)) { return ir_ls_none(); }
        signed = pred_is_signed(p);
        if !signed && !ir_allow_unsigned_latch { return ir_ls_none(); }
        if !ir_safe_increasing_bound(ivstart, rs, step, p, exit_idx, l) { return ir_ls_none(); }
        if exit_idx == 0 && !decreased { fixed_right = sc_add(rs, sc_get_one(sc_ty(rs))); }
    } else {
        var increased = false;
        if ap_is_all_ones(step_ap) {
            if p == P_NE && exit_idx == 1 {
                p = P_SGT;
            } else if p == P_EQ && exit_idx == 0 {
                if sc_has_nuw(base) && ir_cannot_be_max_in_loop(rs, l, false) {
                    p = P_ULT;
                    rs = sc_add(rs, sc_get_one(sc_ty(rs)));
                    increased = true;
                } else if ir_cannot_be_max_in_loop(rs, l, true) {
                    p = P_SLT;
                    rs = sc_add(rs, sc_get_one(sc_ty(rs)));
                    increased = true;
                }
            }
        }
        let ltp = p == P_SLT || p == P_ULT;
        let gtp = p == P_SGT || p == P_UGT;
        if !((gtp && exit_idx == 1) || (ltp && exit_idx == 0)) { return ir_ls_none(); }
        signed = p == P_SLT || p == P_SGT;
        if !signed && !ir_allow_unsigned_latch { return ir_ls_none(); }
        if !ir_safe_decreasing_bound(ivstart, rs, step, p, exit_idx, l) { return ir_ls_none(); }
        if exit_idx == 0 && !increased { fixed_right = sc_minus(rs, sc_get_one(sc_ty(rs))); }
    }
    let latch_exit = term_succ(lbr, exit_idx);
    sx_begin("loop-constrainer", true);
    let ins = block_terminator(ph);
    if fixed_right >= 0 { rv = sx_expand_code_for_at(fixed_right, sc_ty(fixed_right), ins); }
    let ivs_v = sx_expand_code_for_at(ivstart, ivty, ins);
    sx_end();
    if !is_constant(ivs_v) { set_name(ivs_v, "indvar.start"); }
    return IrLS { ok: true, header: header, latch: latch, latch_br: lbr, latch_exit: latch_exit, exit_idx: exit_idx,
                  start: ivs_v, step: step_ci, base: lv, increasing: increasing, exit_at: rv, signed: signed,
                  exit_count_ty: sc_ty(maxbe) };
}

// DisableAllLoopOptsOnLoop(L)
fn ir_disable_all_loop_opts(l: i32) {
    let f = c_int(T_I1, 0);
    let s1: i32[1] = [md_string("llvm.loop.unroll.disable")];
    let n1 = md_get(MK_TUPLE, -1, s1, false);
    let s2: i32[2] = [md_string("llvm.loop.vectorize.enable"), md_value(f)];
    let n2 = md_get(MK_TUPLE, -1, s2, false);
    let s3: i32[1] = [md_string("llvm.loop.licm_versioning.disable")];
    let n3 = md_get(MK_TUPLE, -1, s3, false);
    let s4: i32[2] = [md_string("llvm.loop.distribute.enable"), md_value(f)];
    let n4 = md_get(MK_TUPLE, -1, s4, false);
    var ops: i32[>..] = [];
    ops.push(-1); ops.push(n1); ops.push(n2); ops.push(n3); ops.push(n4);
    lmd_set_loop_id(l, lmd_new_loop_id(ops));
}

// ClonedLoop: blocks + map (vmm)
struct IrCL { blocks_at: i64, nblocks: i64, map: i32, s: IrLS }
var ir_cl_blocks: i32[>..<];

fn ir_map_get(m: i32, v: i32) -> i32 { if v < 0 { return -1; } let r = vmm_get(m, v); return if r < 0 { v } else { r }; }

// LoopConstrainer::cloneLoop(Result, Tag)
fn ir_clone_loop(l: i32, main: IrLS, tag: const u8[:]) -> IrCL {
    let m = vmm_new();
    let at = ir_cl_blocks.len;
    var suffix: u8[>..] = [];
    suffix.append(".");
    suffix.append(tag);
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        let c = clone_basic_block(bb, m, suffix, ir_fn, true);
        ir_cl_blocks.push(c);
        vmm_set(m, bb, c);
    }
    let n = loop_nblocks(l);
    let cl = ir_map_get(m, loop_latch(l));
    let e: i32[0] = [];
    inst_set_md(block_terminator(cl), md_kind_id(IR_CLONED_TAG), md_get(MK_TUPLE, -1, e, false));
    var s = main;
    s.header = ir_map_get(m, main.header);
    s.latch = ir_map_get(m, main.latch);
    s.latch_br = ir_map_get(m, main.latch_br);
    s.latch_exit = ir_map_get(m, main.latch_exit);
    s.start = ir_map_get(m, main.start);
    s.base = ir_map_get(m, main.base);
    s.exit_at = ir_map_get(m, main.exit_at);
    for i in n {
        let cbb = ir_cl_blocks[at + i];
        let obb = loop_block(l, i);
        var ii = block_first(cbb);
        while ii >= 0 {
            remap_dbg_record_range(ii, m, RF_NO_MODULE_LEVEL_CHANGES | RF_IGNORE_MISSING_LOCALS);
            remap_instruction(ii, m, RF_NO_MODULE_LEVEL_CHANGES | RF_IGNORE_MISSING_LOCALS);
            ii = inst_next(ii);
        }
        let t = block_terminator(obb);
        for k in term_nsucc(t) {
            let sbb = term_succ(t, k);
            if loop_contains(l, sbb) { continue; }
            var pn = block_first(sbb);
            while pn >= 0 && iop(pn) == OP_PHI {
                let old = phi_value_for_block(pn, obb);
                phi_add_incoming(pn, ir_map_get(m, old), cbb);
                sc_forget_lcssa_phi_with_new_predecessor(l, pn);
                pn = inst_next(pn);
            }
        }
    }
    return IrCL { blocks_at: at, nblocks: n, map: m, s: s };
}

fn ir_name_cat(a: const u8[:], b: const u8[:]) -> u8[>..] { var r: u8[>..] = []; r.append(a); r.append(b); return r; }

// IRBuilder::CreateCondBr / CreateBr at the builder position
fn ir_create_condbr(c: i32, t: i32, f: i32) -> i32 { irb_insert(create_inst(OP_CONDBR, T_VOID, [c, t, f]), "", false) }

// changeIterationSpaceEnd(LS, Preheader, ExitSubloopAt, ContinuationBlock)
fn ir_change_iteration_space_end(ls: IrLS, tag: const u8[:], ph: i32, exit_at: i32, cont: i32, rty: i32) -> IrRRI {
    var rri = ir_rri_none();
    let ins_before = block_next(ls.latch);
    let es_name = ir_name_cat(tag, ".exit.selector");
    let pe_name = ir_name_cat(tag, ".pseudo.exit");
    rri.exit_selector = if ins_before >= 0 { create_block_before(ir_fn, ins_before, es_name) } else { create_block_after(ir_fn, func_last_block(ir_fn), es_name) };
    rri.pseudo_exit = if ins_before >= 0 { create_block_before(ir_fn, ins_before, pe_name) } else { create_block_after(ir_fn, func_last_block(ir_fn), pe_name) };
    let pj = block_terminator(ph);
    let inc = ls.increasing;
    let sp = ls.signed;
    irb_set_before(pj);
    irb_set_prefix("");
    let p = if inc { if sp { P_SLT } else { P_ULT } } else { if sp { P_SGT } else { P_UGT } };
    let ivs = ir_noop_or_ext(ls.start, rty, sp);
    let enter = ir_create_icmp(p, ivs, exit_at);
    ir_create_condbr(enter, ls.header, rri.pseudo_exit);
    inst_erase_from_parent(pj);
    term_set_succ(ls.latch_br, ls.exit_idx, rri.exit_selector);
    irb_set_before(ls.latch_br);
    let ivb = ir_noop_or_ext(ls.base, rty, sp);
    let take = ir_create_icmp(p, ivb, exit_at);
    let cond = if ls.exit_idx == 1 { take } else { ir_create_not(take) };
    set_op(ls.latch_br, 0, cond);
    irb_set_end(rri.exit_selector);
    let lea = ir_noop_or_ext(ls.exit_at, rty, sp);
    let left = ir_create_icmp(p, ivb, lea);
    ir_create_condbr(left, rri.pseudo_exit, ls.latch_exit);
    let btc = create_inst(OP_BR, T_VOID, [cont]);
    block_append_inst(rri.pseudo_exit, btc);
    rri.phis_at = ir_phi_pool.len;
    var pn = block_first(ls.header);
    while pn >= 0 && iop(pn) == OP_PHI {
        let np = new_phi(vals[pn].ty, 2);
        inst_insert_before(np, btc);
        set_name(np, ir_name_cat(val_name(pn), ".copy"));
        phi_add_incoming(np, phi_value_for_block(pn, ph), ph);
        phi_add_incoming(np, phi_value_for_block(pn, ls.latch), rri.exit_selector);
        ir_phi_pool.push(np);
        pn = inst_next(pn);
    }
    rri.nphis = ir_phi_pool.len - rri.phis_at;
    let ie = new_phi(vals[ivb].ty, 2);
    inst_insert_before(ie, btc);
    set_name(ie, "indvar.end");
    phi_add_incoming(ie, ivs, ph);
    phi_add_incoming(ie, ivb, rri.exit_selector);
    rri.ind_var_end = ie;
    block_replace_phi_uses_with(ls.latch_exit, ls.latch, rri.exit_selector);
    return rri;
}
// NoopOrExt(V): CreateSExt / CreateZExt(V, RangeTy, "wide." + name)
fn ir_noop_or_ext(v: i32, rty: i32, signed: bool) -> i32 {
    if vals[v].ty == rty { return v; }
    return irb_cast(if signed { OP_SEXT } else { OP_ZEXT }, v, rty, ir_name_cat("wide.", val_name(v)), true);
}
fn ir_create_icmp(p: i64, l: i32, r: i32) -> i32 {
    if is_constant(l) && is_constant(r) { let f = cf_compare(p, l, r); if f >= 0 { return f; } }
    let c = create_inst(OP_ICMP, cmp_result_ty(vals[l].ty), [l, r]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", true);
}
// CreateNot(V) = CreateXor(V, all ones)
fn ir_create_not(v: i32) -> i32 { irb_binop(OP_XOR, v, c_int(vals[v].ty, -1), "", true) }

// rewriteIncomingValuesForPHIs(LS, ContinuationBlock, RRI)
fn ir_rewrite_incoming_values_for_phis(ls: IrLS&, cont: i32, rri: IrRRI) {
    var k: i64 = 0;
    var pn = block_first(ls.header);
    while pn >= 0 && iop(pn) == OP_PHI {
        let bi = phi_block_index(pn, cont);
        set_op(pn, bi, ir_phi_pool[rri.phis_at + k]);
        k++;
        pn = inst_next(pn);
    }
    ls.start = rri.ind_var_end;
}

// createPreheader(LS, OldPreheader, Tag)
fn ir_create_preheader(ls: IrLS, old_ph: i32, tag: const u8[:]) -> i32 {
    let ph = create_block_before(ir_fn, ls.header, tag);
    block_append_inst(ph, create_inst(OP_BR, T_VOID, [ls.header]));
    block_replace_phi_uses_with(ls.header, old_ph, ph);
    return ph;
}

// createClonedLoopStructure(Original, Parent, VM, IsSubloop)
recursive fn ir_create_cloned_loop_structure(orig: i32, parent: i32, m: i32) -> i32 {
    let nl = li_allocate_loop(ir_fn);
    if parent >= 0 { loop_add_child(parent, nl); } else { li_add_top_level_loop(ir_fn, nl); }
    // LPMAddNewLoop(&New, IsSubloop): NL has no subloops yet, so nothing joins the worklist
    for k in loop_nblocks(orig) {
        let bb = loop_block(orig, k);
        if li_loop_for(bb) == orig { loop_add_basic_block_to_loop(nl, ir_map_get(m, bb)); }
    }
    for k in loop_nsubs(orig) { ir_create_cloned_loop_structure(loop_sub(orig, k), nl, m); }
    return nl;
}

fn ir_canonicalize_loop(l: i32, is_original: bool) {
    let s = lcssa_se;
    lcssa_se = true;
    form_lcssa_recursively(l);
    lcssa_se = s;
    let s2 = ls_se;
    ls_se = true;
    simplify_loop(l, true);
    ls_se = s2;
    if !is_original { ir_disable_all_loop_opts(l); }
}

// LoopConstrainer::run()
fn ir_constrainer_run(l: i32, main0: IrLS, rty: i32, lo: i32, hi: i32) -> bool {
    var main = main0;
    let ph = loop_preheader(l);
    let orig_ph = ph;
    var main_ph = ph;
    let sp = main.signed;
    let inc = main.increasing;
    let needs_pre = if inc { lo >= 0 } else { hi >= 0 };
    let needs_post = if inc { hi >= 0 } else { lo >= 0 };
    var exit_pre_at: i32 = -1;
    var exit_main_at: i32 = -1;
    let minus_one = sc_get_minus_one(rty);
    sx_begin("loop-constrainer", true);
    let ip = block_terminator(orig_ph);
    if needs_pre {
        var s: i32 = -1;
        if inc { s = lo; }
        else if ir_cannot_be_min_in_loop(hi, l, sp) { s = sc_add(hi, minus_one); }
        else { sx_end(); return false; }
        if !sx_is_safe_to_expand_at(s, ip) { sx_end(); return false; }
        exit_pre_at = sx_expand_code_for_at(s, rty, ip);
        if !is_constant(exit_pre_at) { set_name(exit_pre_at, "exit.preloop.at"); }
    }
    if needs_post {
        var s: i32 = -1;
        if inc { s = hi; }
        else if ir_cannot_be_min_in_loop(lo, l, sp) { s = sc_add(lo, minus_one); }
        else { sx_end(); return false; }
        if !sx_is_safe_to_expand_at(s, ip) { sx_end(); return false; }
        exit_main_at = sx_expand_code_for_at(s, rty, ip);
        if !is_constant(exit_main_at) { set_name(exit_main_at, "exit.mainloop.at"); }
    }
    sx_end();
    var pre: IrCL = IrCL { blocks_at: 0, nblocks: 0, map: -1, s: ir_ls_none() };
    var post: IrCL = IrCL { blocks_at: 0, nblocks: 0, map: -1, s: ir_ls_none() };
    if needs_pre { pre = ir_clone_loop(l, main, "preloop"); }
    if needs_post { post = ir_clone_loop(l, main, "postloop"); }
    var pre_rri = ir_rri_none();
    if needs_pre {
        term_replace_successor_with(block_terminator(ph), main.header, pre.s.header);
        main_ph = ir_create_preheader(main, ph, "mainloop");
        pre_rri = ir_change_iteration_space_end(pre.s, "preloop", ph, exit_pre_at, main_ph, rty);
        ir_rewrite_incoming_values_for_phis(main, main_ph, pre_rri);
    }
    var post_ph: i32 = -1;
    var post_rri = ir_rri_none();
    if needs_post {
        post_ph = ir_create_preheader(post.s, ph, "postloop");
        post_rri = ir_change_iteration_space_end(main, "main", main_ph, exit_main_at, post_ph, rty);
        ir_rewrite_incoming_values_for_phis(post.s, post_ph, post_rri);
    }
    let new_main_ph = if main_ph != ph { main_ph } else { -1 };
    let nbs: i32[6] = [post_ph, pre_rri.pseudo_exit, pre_rri.exit_selector, post_rri.pseudo_exit, post_rri.exit_selector, new_main_ph];
    let parent = loop_parent(l);
    if parent >= 0 { for b in nbs { if b >= 0 { loop_add_basic_block_to_loop(parent, b); } } }
    dt_recalculate(ir_fn, DT_DOM);
    var pre_l: i32 = -1;
    var post_l: i32 = -1;
    if pre.nblocks > 0 { pre_l = ir_create_cloned_loop_structure(l, parent, pre.map); }
    if post.nblocks > 0 { post_l = ir_create_cloned_loop_structure(l, parent, post.map); }
    if pre_l >= 0 { ir_canonicalize_loop(pre_l, false); }
    if post_l >= 0 { ir_canonicalize_loop(post_l, false); }
    ir_canonicalize_loop(l, true);
    let b = main.base;
    if (is_inst(b) || vals[b].kind == VK_CEXPR) && (iop(b) == OP_ADD || iop(b) == OP_SUB || iop(b) == OP_MUL || iop(b) == OP_SHL) {
        if sp && is_inst(b) { ic::set_nsw(b, true); }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// InductiveRangeCheckElimination

// estimatedTripCount(L): ok, count
fn ir_estimated_trip_count(l: i32) -> bool, u64 {
    bfi_get(ir_fn);
    let hf = bfi_freq(loop_header(l));
    let pf = bfi_freq(loop_preheader(l));
    if pf == 0 || hf == 0 { return false, 0; }
    return true, hf / pf;
}

fn ir_print_range_check(rc: IRC) {
    errs("InductiveRangeCheck:\n");
    errs("  Begin: "); sc_print(rc.begin);
    errs("  Step: "); sc_print(rc.step);
    errs("  End: "); sc_print(rc.end);
    errs("\n  CheckUse: ");
    errs_inst(rc.cu, ir_fn);
    errs(" Operand: "); errs_int(rc.ck); errs("\n");
}
fn ir_print_range_check_scaled(rc: IRC, l: i32) {
    errs("irce: in function ");
    errs(val_name(ir_fn));
    errs(", in ");
    loop_print(l, 0);
    errs("there is range check with scaled boundary:\n");
    ir_print_range_check(rc);
}

// InductiveRangeCheckElimination::run(L, LPMAddNewLoop)
fn ir_run_loop(l: i32) -> bool {
    if loop_nblocks(l) >= ir_loop_size_cutoff { return false; }
    let ph = loop_preheader(l);
    if ph < 0 { return false; }
    let has_etc, etc = ir_estimated_trip_count(l);
    if !ir_skip_profitability && has_etc && etc < (ir_min_eliminated as u64) { return false; }
    var checks: IRC[>..<] = [];
    var changed = false;
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_CONDBR {
            if ir_extract_from_branch(t, l, has_etc, etc, checks) { changed = true; }
        }
    }
    if checks.len == 0 { return changed; }
    if ir_print_checks {
        errs("irce: looking at loop "); loop_print(l, 0);
        errs("irce: loop has "); errs_int(checks.len); errs(" inductive range checks: \n");
        for rc in checks { ir_print_range_check(rc); }
    }
    let ls = ir_parse_loop_structure(l);
    if !ls.ok { return changed; }
    let ivar = sc_minus(sc_get_scev(ls.base), sc_get_scev(ls.step));
    if !sc_is_addrec(ivar) { fatal("internal: IRCE: the induction variable is not an add recurrence"); }
    var has_safe = false;
    var sb: i32 = -1;
    var se: i32 = -1;
    var elim: IRC[>..<] = [];
    for rc in checks {
        let ok, b, e = ir_safe_iteration_space(rc, ivar, ls.signed, l);
        if ok {
            let iok, nb, ne = ir_intersect(ls.signed, has_safe, sb, se, b, e);
            if iok {
                elim.push(rc);
                has_safe = true;
                sb = nb;
                se = ne;
            }
        }
    }
    if !has_safe { return changed; }
    let sok, lo, hi = ir_calculate_sub_ranges(sb, se, ls);
    if !sok { return false; }
    if ir_constrainer_run(l, ls, sc_ty(sb), lo, hi) {
        changed = true;
        if ir_print_changed {
            errs("irce: in function ");
            errs(val_name(ir_fn));
            errs(": constrained ");
            loop_print(l, 0);
        }
        for rc in elim { set_op(rc.cu, rc.ck, c_int(T_I1, 1)); }
    }
    return changed;
}

// IRCE's SmallPriorityWorklist<Loop *, 4>
var ir_wl: i32[>..<];
fn ir_wl_insert_seq(seq: const i32[:]) {
    let start = ir_wl.len;
    for x in seq { ir_wl.push(x); }
    var i = ir_wl.len - 1;
    while i >= start {
        let x = ir_wl[i];
        var found: i64 = -1;
        for j in i { if j != i && ir_wl[j] == x { found = j; } }
        if found >= 0 {
            if found < start { ir_wl[found] = -1; } else { ir_wl[i] = -1; }
        }
        i--;
    }
}

// IRCEPass::run(F, AM)
fn irce_run(fv: i32) -> u32 {
    ir_read_flags();
    ir_fn = fv;
    dt_get(fv, DT_DOM);
    li_get(fv);
    if li_ntop(fv) == 0 { return PA_ALL; }
    scev_get(fv);
    tti_init_function(fv, globs[glob_of(fv)].module);
    bpi_get(fv);
    var changed = false;
    var cfg_changed = false;
    for k in li_ntop(fv) {
        let l = li_top(fv, k);
        ls_se = true;
        if simplify_loop(l, false) { cfg_changed = true; }
        ls_se = false;
        let s = lcssa_se;
        lcssa_se = true;
        // `for (const auto &L : LI)`: L refers to the TopLevelLoops slot, which separateNestedLoop may have
        // pointed at a new outer loop
        if form_lcssa_recursively(li_top(fv, k)) { changed = true; }
        lcssa_se = s;
    }
    if cfg_changed { changed = true; }
    if cfg_changed && !ir_skip_profitability { bfi_invalidate(fv); }
    ir_wl.clear();
    ir_phi_pool.clear();
    ir_cl_blocks.clear();
    // appendLoopsToWorklist(LI, Worklist)
    for k in li_ntop(fv) {
        var pre: i32[>..<] = [];
        var stk: i32[>..<] = [];
        stk.push(li_top(fv, k));
        while stk.len > 0 {
            let x = stk.pop();
            for c in loop_nsubs(x) { stk.push(loop_sub(x, c)); }
            pre.push(x);
        }
        ir_wl_insert_seq(pre);
    }
    let mark = vmm_mark();
    while ir_wl.len > 0 {
        let l = ir_wl.pop();
        while ir_wl.len > 0 && ir_wl[ir_wl.len - 1] < 0 { ir_wl.pop(); }
        if l < 0 { continue; }
        if ir_run_loop(l) {
            changed = true;
            if !ir_skip_profitability { bfi_invalidate(fv); }
        }
    }
    vmm_release(mark);
    if !changed { return PA_ALL; }
    // getLoopPassPreservedAnalyses
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
}
