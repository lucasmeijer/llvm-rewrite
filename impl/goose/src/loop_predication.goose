// LoopPredication: port of llvm/lib/Transforms/Scalar/LoopPredication.cpp (LoopPredicationPass::run, LoopPredication:
// parseLoopICmp, expandCheck, isSafeToTruncateWideIVType, generateLoopLatchCheck, findInsertPt, isLoopInvariantValue,
// widenICmpRangeCheck{Incrementing,Decrementing}Loop, normalizePredicate, widenChecks, widenGuardConditions,
// widenWidenableBranchGuardConditions, parseLoopLatchICmp, isLoopProfitableToPredicate,
// FindWidenableTerminatorAboveLoop, getMinAnalyzeableBackedgeTakenCount, predicateLoopExits, runOnLoop).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import apint;
import cfold;
import constfold;
import implied;
import pm;
import domtree;
import loopinfo;
import analyses;
import memloc;
import aa;
import memoryssa;
import mssaupdater;
import local;
import salvage;
import scev;
import scev_create;
import scev_pred;
import scev_btc;
import scev_eval;
import scev_update;
import scev_expander;
import profdata;
import bpi;
import tti;
import cfgutil;
import jt;
import flags;
import guard_utils;
import sroa;

struct LpICmp { ok: bool, pred: i64, iv: i32, limit: i32 }
fn lp_none() -> LpICmp { LpICmp { ok: false, pred: 0, iv: -1, limit: -1 } }

var lp_loop: i32 = -1;
var lp_fn: i32 = -1;
var lp_preheader: i32 = -1;
var lp_latch_check: LpICmp;
var lp_mssau: bool = false;
var lp_enable_iv_trunc: bool = true;
var lp_enable_count_down: bool = true;
var lp_skip_profitability: bool = false;
var lp_scale: i64 = 2;                  // LatchExitProbabilityScale as the uint32 operator* sees it
var lp_predicate_wb: bool = true;
var lp_insert_assumes: bool = true;

fn lp_read_flags() {
    lp_enable_iv_trunc = flag_bool("loop-predication-enable-iv-truncation", true);
    lp_enable_count_down = flag_bool("loop-predication-enable-count-down-loop", true);
    lp_skip_profitability = flag_bool("loop-predication-skip-profitability-checks", false);
    lp_predicate_wb = flag_bool("loop-predication-predicate-widenable-branches-to-deopt", true);
    lp_insert_assumes = flag_bool("loop-predication-insert-assumes-of-predicated-guards-conditions", true);
    // cl::opt<float>, default 2.0. `LatchExitProbability * ScaleFactor` converts the float to uint32_t
    // (BranchProbability::operator*(uint32_t)); a value below 1 is replaced by 1.0.
    lp_scale = 2;
    if flag_given("loop-predication-latch-probability-scale") {
        let s = flag_str("loop-predication-latch-probability-scale");
        var ip: i64 = 0;
        var k: i64 = 0;
        var any = false;
        while k < s.len && s[k] >= '0' && s[k] <= '9' { ip = ip * 10 + (s[k] - '0') as i64; k++; any = true; }
        if k < s.len && s[k] == '.' {
            k++;
            while k < s.len && s[k] >= '0' && s[k] <= '9' { k++; any = true; }
        }
        if !any || k != s.len {
            fatal(str("opt: for the --loop-predication-latch-probability-scale option: '", s, "' value is not supported by the Goose opt"));
        }
        if ip > 0xFFFFFFFF { fatal("opt: -loop-predication-latch-probability-scale too large"); }
        lp_scale = if ip < 1 { 1 } else { ip };
    }
}

fn lp_is_supported_step(step: i32) -> bool { sc_is_one(step) || (sc_is_all_ones(step) && lp_enable_count_down) }

// Loop::isLoopInvariant(V)
fn lp_value_invariant(v: i32) -> bool { !is_inst(v) || !loop_contains(lp_loop, inst_parent(v)) }

// parseLoopICmp(ICI)
fn lp_parse_loop_icmp(ici: i32) -> LpICmp {
    var p = insts[inst_of(ici)].pred as i64;
    var ls = sc_get_scev(op(ici, 0));
    if sc_is_cnc(ls) { return lp_none(); }
    var rs = sc_get_scev(op(ici, 1));
    if sc_is_cnc(rs) { return lp_none(); }
    if sc_is_loop_invariant(ls, lp_loop) {
        let t = ls; ls = rs; rs = t;
        p = pred_swapped(p);
    }
    if !sc_is_addrec(ls) || sc_loop(ls) != lp_loop { return lp_none(); }
    return LpICmp { ok: true, pred: p, iv: ls, limit: rs };
}

// findInsertPt(User, Ops) over values
fn lp_find_insert_pt(user: i32, opsv: const i32[:]) -> i32 {
    for o in opsv { if !lp_value_invariant(o) { return user; } }
    return block_terminator(lp_preheader);
}
// findInsertPt(Expander, User, Ops) over SCEVs
fn lp_find_insert_pt_sc(user: i32, opsv: const i32[:]) -> i32 {
    let pt = block_terminator(lp_preheader);
    for o in opsv {
        if !sc_is_loop_invariant(o, lp_loop) || !sx_is_safe_to_expand_at(o, pt) { return user; }
    }
    return pt;
}

// Builder.CreateICmp(Pred, L, R) (ConstantFolder) at the builder's insertion point
fn lp_create_icmp(p: i64, l: i32, r: i32) -> i32 {
    if is_constant(l) && is_constant(r) {
        let f = cf_compare(p, l, r);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_ICMP, cmp_result_ty(vals[l].ty), [l, r]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", true);
}
fn lp_create_freeze(v: i32) -> i32 {
    let f = create_inst(OP_FREEZE, vals[v].ty, [v]);
    return irb_insert(f, "", true);
}
fn lp_create_and_list(cs: const i32[:]) -> i32 {
    var a = cs[0];
    for k in 1..cs.len { a = irb_binop(OP_AND, a, cs[k], "", false); }
    return a;
}

// expandCheck(Expander, Guard, Pred, LHS, RHS)
fn lp_expand_check(gd: i32, p: i64, lhs: i32, rhs: i32) -> i32 {
    let ty = sc_ty(lhs);
    if sc_is_loop_invariant(lhs, lp_loop) && sc_is_loop_invariant(rhs, lp_loop) {
        if sc_is_loop_entry_guarded_by_cond(lp_loop, p, lhs, rhs) { return c_int(T_I1, 1); }
        if sc_is_loop_entry_guarded_by_cond(lp_loop, pred_inverse(p), lhs, rhs) { return c_int(T_I1, 0); }
    }
    let lv = sx_expand_code_for_at(lhs, ty, lp_find_insert_pt_sc(gd, [lhs]));
    let rv = sx_expand_code_for_at(rhs, ty, lp_find_insert_pt_sc(gd, [rhs]));
    irb_set_before(lp_find_insert_pt(gd, [lv, rv]));
    return lp_create_icmp(p, lv, rv);
}

// isSafeToTruncateWideIVType(DL, SE, LatchCheck, RangeCheckType)
fn lp_safe_to_truncate(lc: LpICmp, rt: i32) -> bool {
    if !lp_enable_iv_trunc { return false; }
    let start = sc_op(lc.iv, 0);
    if !sc_is_const(lc.limit) || !sc_is_const(start) { return false; }
    if sc_get_monotonic_predicate_type(lc.iv, lc.pred) == SC_MONO_NONE { return false; }
    let bits = ty_bits(rt);
    return ap_active_bits(sc_ap(start)) < bits && ap_active_bits(sc_ap(lc.limit)) < bits;
}

// generateLoopLatchCheck(DL, SE, LatchCheck, RangeCheckType)
fn lp_generate_latch_check(lc: LpICmp, rt: i32) -> LpICmp {
    let lt = sc_ty(lc.iv);
    if rt == lt { return lc; }
    if sc_type_bits(lt) < sc_type_bits(rt) { return lp_none(); }
    if !lp_safe_to_truncate(lc, rt) { return lp_none(); }
    let niv = sc_get_truncate(lc.iv, rt, 0);
    if !sc_is_addrec(niv) { return lp_none(); }
    return LpICmp { ok: true, pred: lc.pred, iv: niv, limit: sc_get_truncate(lc.limit, rt, 0) };
}

// isLoopInvariantValue(S)
fn lp_is_loop_invariant_value(s: i32) -> bool {
    if sc_is_loop_invariant(s, lp_loop) { return true; }
    if sc_is_unknown(s) {
        let v = sc_value(s);
        if is_inst(v) && iop(v) == OP_LOAD && inst_is_unordered(v) {
            var inv = true;
            for k in nops(v) { if !lp_value_invariant(op(v, k)) { inv = false; } }
            if inv {
                aa_begin(lp_fn);
                if !mr_is_mod(aa_mod_ref_mask_simple(ml_before_or_after(op(v, 0)), false)) { return true; }
                if inst_get_md(v, md_kind_id("invariant.load")) >= 0 { return true; }
            }
        }
    }
    return false;
}
// LoadInst::isUnordered: not volatile, and not atomic stronger than unordered
fn inst_is_unordered(v: i32) -> bool {
    let x = insts[inst_of(v)];
    if (x.bits & 1) != 0 { return false; }
    return x.ord <= 1;
}

fn lp_invariant4(a: i32, b: i32, c: i32, d: i32) -> bool {
    lp_is_loop_invariant_value(a) && lp_is_loop_invariant_value(b) && lp_is_loop_invariant_value(c) && lp_is_loop_invariant_value(d)
}

// widenICmpRangeCheckIncrementingLoop
fn lp_widen_incrementing(lc: LpICmp, rc: LpICmp, gd: i32) -> i32 {
    let ty = sc_ty(rc.iv);
    let gs = sc_op(rc.iv, 0);
    let gl = rc.limit;
    let ls = sc_op(lc.iv, 0);
    let ll = lc.limit;
    if !lp_invariant4(gs, gl, ls, ll) { return -1; }
    if !sx_is_safe_to_expand_at(ls, gd) || !sx_is_safe_to_expand_at(ll, gd) { return -1; }
    let rhs = sc_add(sc_minus(gl, gs), sc_minus(ls, sc_get_one(ty)));
    let lcp = sc_pred_flip_strictness(lc.pred);
    let limit_check = lp_expand_check(gd, lcp, ll, rhs);
    let first = lp_expand_check(gd, rc.pred, gs, gl);
    irb_set_before(lp_find_insert_pt(gd, [first, limit_check]));
    return lp_create_freeze(irb_binop(OP_AND, first, limit_check, "", false));
}

// widenICmpRangeCheckDecrementingLoop
fn lp_widen_decrementing(lc: LpICmp, rc: LpICmp, gd: i32) -> i32 {
    let ty = sc_ty(rc.iv);
    let gs = sc_op(rc.iv, 0);
    let gl = rc.limit;
    let ls = sc_op(lc.iv, 0);
    let ll = lc.limit;
    if !lp_invariant4(gs, gl, ls, ll) { return -1; }
    if !sx_is_safe_to_expand_at(ls, gd) || !sx_is_safe_to_expand_at(ll, gd) { return -1; }
    let post = sc_get_post_inc(lc.iv);
    if rc.iv != post { return -1; }
    let lcp = sc_pred_flip_strictness(lc.pred);
    let first = lp_expand_check(gd, P_ULT, gs, gl);
    let limit_check = lp_expand_check(gd, lcp, ll, sc_get_one(ty));
    irb_set_before(lp_find_insert_pt(gd, [first, limit_check]));
    return lp_create_freeze(irb_binop(OP_AND, first, limit_check, "", false));
}

// normalizePredicate(SE, L, RC)
fn lp_normalize_predicate(rc: LpICmp&) {
    if (rc.pred == P_EQ || rc.pred == P_NE) && sc_is_one(sc_get_step_recurrence(rc.iv)) &&
       sc_is_known_predicate(P_ULE, sc_op(rc.iv, 0), rc.limit) {
        rc.pred = if rc.pred == P_NE { P_ULT } else { P_UGE };
    }
}

// widenICmpRangeCheck(ICI, Expander, Guard): -1 = std::nullopt
fn lp_widen_icmp_range_check(ici: i32, gd: i32) -> i32 {
    let rc = lp_parse_loop_icmp(ici);
    if !rc.ok { return -1; }
    if rc.pred != P_ULT { return -1; }
    if !sc_is_affine(rc.iv) { return -1; }
    let step = sc_get_step_recurrence(rc.iv);
    if !lp_is_supported_step(step) { return -1; }
    let ty = sc_ty(rc.iv);
    let cur = lp_generate_latch_check(lp_latch_check, ty);
    if !cur.ok { return -1; }
    if step != sc_get_step_recurrence(cur.iv) { return -1; }
    if sc_is_one(step) { return lp_widen_incrementing(cur, rc, gd); }
    return lp_widen_decrementing(cur, rc, gd);
}

// widenChecks(Checks, WidenedChecks, Expander, Guard)
fn lp_widen_checks(checks: i32[>..<]&, widened: i32[>..<]&, gd: i32) {
    for k in checks.len {
        let c = checks[k];
        if !(is_inst(c) && iop(c) == OP_ICMP) { continue; }
        let nc = lp_widen_icmp_range_check(c, gd);
        if nc >= 0 {
            widened.push(c);
            checks[k] = nc;
        }
    }
}

// RecursivelyDeleteTriviallyDeadInstructions(V, /*TLI=*/nullptr, MSSAU)
fn lp_recursively_delete_dead(v: i32) {
    if !is_inst(v) || !is_instruction_trivially_dead(v) { return; }
    var wl: i32[>..<] = [];
    wl.push(v);
    while wl.len > 0 {
        let i = wl.pop();
        if i < 0 || is_dead(i) { continue; }
        salvage_debug_info(i);
        for k in nops(i) {
            let ov = op(i, k);
            set_op(i, k, -1);
            if ov < 0 || !has_use_list(ov) || vals[ov].first_use >= 0 { continue; }
            if is_inst(ov) && is_instruction_trivially_dead(ov) { wl.push(ov); }
        }
        if lp_mssau { msu_remove_inst_access(i, false); }
        inst_erase_from_parent(i);
    }
}

// Builder.CreateAssumption(Cond)
fn lp_create_assumption(c: i32) { irb_intrinsic_call(IID_assume, [], [c], []); }

// widenGuardConditions(Guard, Expander)
fn lp_widen_guard_conditions(gd: i32) -> bool {
    var checks: i32[>..<] = [];
    var widened: i32[>..<] = [];
    gu_parse_widenable_guard(gd, checks);
    lp_widen_checks(checks, widened, gd);
    if widened.len == 0 { return false; }
    irb_set_before(lp_find_insert_pt(gd, checks));
    let all = lp_create_and_list(checks);
    let oldc = op(gd, 0);
    set_op(gd, 0, all);
    if lp_insert_assumes {
        irb_set_before(inst_next(gd));
        lp_create_assumption(oldc);
    }
    lp_recursively_delete_dead(oldc);
    return true;
}

// widenWidenableBranchGuardConditions(BI, Expander)
fn lp_widen_widenable_branch(bi: i32) -> bool {
    var checks: i32[>..<] = [];
    var widened: i32[>..<] = [];
    gu_parse_widenable_guard(bi, checks);
    let wc = gu_extract_widenable_condition(bi);
    checks.push(wc);
    lp_widen_checks(checks, widened, bi);
    if widened.len == 0 { return false; }
    irb_set_before(lp_find_insert_pt(bi, checks));
    let all = lp_create_and_list(checks);
    let oldc = op(bi, 0);
    set_op(bi, 0, all);
    if lp_insert_assumes {
        let tb = term_succ(bi, 0);
        irb_set_at(tb, first_insertion_pt(tb), false);
        var ac = lp_create_and_list(widened);
        if cu_unique_pred(tb) < 0 {
            let gbb = inst_parent(bi);
            let pn = irb_phi(vals[ac].ty, pred_count(tb), "assume.cond");
            var ps: i32[>..<] = [];
            cu_preds(tb, ps);
            for p in ps { phi_add_incoming(pn, if p == gbb { ac } else { c_int(T_I1, 1) }, p); }
            ac = pn;
        }
        lp_create_assumption(ac);
    }
    lp_recursively_delete_dead(oldc);
    return true;
}

// parseLoopLatchICmp()
fn lp_parse_loop_latch_icmp() -> LpICmp {
    let latch = loop_latch(lp_loop);
    if latch < 0 { return lp_none(); }
    let bi = block_terminator(latch);
    if bi < 0 || iop(bi) != OP_CONDBR { return lp_none(); }
    let td = term_succ(bi, 0);
    let ici = op(bi, 0);
    if !(is_inst(ici) && iop(ici) == OP_ICMP) { return lp_none(); }
    var r = lp_parse_loop_icmp(ici);
    if !r.ok { return lp_none(); }
    if td != loop_header(lp_loop) { r.pred = pred_inverse(r.pred); }
    if !sc_is_affine(r.iv) { return lp_none(); }
    let step = sc_get_step_recurrence(r.iv);
    if !lp_is_supported_step(step) { return lp_none(); }
    lp_normalize_predicate(r);
    var unsupported = false;
    if sc_is_one(step) {
        unsupported = r.pred != P_ULT && r.pred != P_SLT && r.pred != P_ULE && r.pred != P_SLE;
    } else {
        unsupported = r.pred != P_UGT && r.pred != P_SGT && r.pred != P_UGE && r.pred != P_SGE;
    }
    if unsupported { return lp_none(); }
    return r;
}

// ComputeBranchProbability(ExitingBlock, ExitBlock)
fn lp_branch_probability(eb: i32, xb: i32) -> u32 {
    let t = block_terminator(eb);
    let ns = term_nsucc(t);
    let m = pd_valid_md(t);
    if m >= 0 {
        var ws: u64[>..<] = [];
        pd_extract_md(m, ws);
        var num: u64 = 0;
        var den: u64 = 0;
        for k in ws.len {
            if term_succ(t, k) == xb { num += ws[k] & 0xFFFFFFFF; }
            den += ws[k] & 0xFFFFFFFF;
        }
        if den == 0 { return bp_get(1, ns as u64); }
        return bp_get(num, den);
    }
    return bp_get(1, ns as u64);
}

// isLoopProfitableToPredicate()
fn lp_is_profitable() -> bool {
    if lp_skip_profitability { return true; }
    // getExitEdges
    var ef: i32[>..<] = [];
    var et: i32[>..<] = [];
    for i in loop_nblocks(lp_loop) {
        let bb = loop_block(lp_loop, i);
        let t = block_terminator(bb);
        if t < 0 { continue; }
        for k in term_nsucc(t) {
            let s = term_succ(t, k);
            if !loop_contains(lp_loop, s) { ef.push(bb); et.push(s); }
        }
    }
    if ef.len == 1 { return true; }
    let latch = loop_latch(lp_loop);
    let lt = block_terminator(latch);
    let idx: i64 = if term_succ(lt, 0) == loop_header(lp_loop) { 1 } else { 0 };
    let lxb = term_succ(lt, idx);
    if iop(lt) == OP_UNREACHABLE || gu_terminating_deoptimize_call(lxb) >= 0 { return false; }
    if pd_valid_md(lt) < 0 { return true; }
    let lp = lp_branch_probability(latch, lxb);
    // LatchExitProbability * ScaleFactor (uint32_t): saturates at D
    let thr: u64 = if (lp as u64) * (lp_scale as u64) > BP_D { BP_D } else { (lp as u64) * (lp_scale as u64) };
    for k in ef.len {
        let p = lp_branch_probability(ef[k], et[k]);
        if (p as u64) > thr { return false; }
    }
    return true;
}

// FindWidenableTerminatorAboveLoop(L, LI)
fn lp_find_widenable_terminator_above_loop() -> i32 {
    var bb = loop_preheader(lp_loop);
    if bb < 0 { return -1; }
    while true {
        let p = single_pred(bb);
        if p >= 0 && cu_single_succ(p) == bb { bb = p; continue; }
        break;
    }
    let p = single_pred(bb);
    if p >= 0 {
        let bi = block_terminator(p);
        if bi >= 0 && iop(bi) == OP_CONDBR && term_succ(bi, 0) == bb && gu_is_widenable_branch(bi) { return bi; }
    }
    return -1;
}

// getMinAnalyzeableBackedgeTakenCount(SE, DT, L)
fn lp_min_analyzeable_btc() -> i32 {
    var ebs: i32[>..<] = [];
    loop_exiting_blocks(lp_loop, ebs);
    let b = ss.len;
    for eb in ebs {
        let ec = sc_get_exit_count(lp_loop, eb, BTC_EXACT, false);
        if sc_is_cnc(ec) { continue; }
        ss.push(ec);
    }
    if ss.len - b < 2 { ss.resize(b); return SCEV_CNC; }
    return sc_get_umin_from_mismatched_n(b, false);
}

// predicateLoopExits(L, Rewriter)
fn lp_predicate_loop_exits() -> bool {
    var ebs: i32[>..<] = [];
    loop_exiting_blocks(lp_loop, ebs);
    if ebs.len == 0 { return false; }
    let latch = loop_latch(lp_loop);
    if latch < 0 { return false; }
    let wbr = lp_find_widenable_terminator_above_loop();
    if wbr < 0 { return false; }
    let lec = sc_get_exit_count(lp_loop, latch, BTC_EXACT, false);
    if sc_is_cnc(lec) { return false; }
    var changed_loop = false;
    for eb in ebs {
        if li_loop_for(eb) != lp_loop { continue; }
        let bi = block_terminator(eb);
        if bi < 0 || iop(bi) != OP_CONDBR { continue; }
        let wc = gu_extract_widenable_condition(bi);
        if wc >= 0 && loop_contains(lp_loop, term_succ(bi, 0)) {
            // WC->user_back()->replaceUsesOfWith(WC, true)
            let u = uses[vals[wc].first_use].user;
            for k in nops(u) { if op(u, k) == wc { set_op(u, k, c_int(T_I1, 1)); } }
            changed_loop = true;
        }
    }
    if changed_loop { sc_forget_loop(lp_loop); }
    let ip = op(wbr, 0);
    let minec = lp_min_analyzeable_btc();
    if sc_is_cnc(minec) || sc_is_ptr(minec) || !sc_is_loop_invariant(minec, lp_loop) ||
       !sx_is_safe_to_expand_at(minec, ip) {
        return changed_loop;
    }
    sx_set_insert_point(ip);
    var invalidate = false;
    var minecv: i32 = -1;
    for eb in ebs {
        if li_loop_for(eb) != lp_loop { continue; }
        let bi = block_terminator(eb);
        if bi < 0 || iop(bi) != OP_CONDBR { continue; }
        if is_constant(op(bi, 0)) { continue; }
        let ec = sc_get_exit_count(lp_loop, eb, BTC_EXACT, false);
        if sc_is_cnc(ec) || sc_is_ptr(ec) || !sx_is_safe_to_expand_at(ec, wbr) { continue; }
        let exit_if_true = !loop_contains(lp_loop, term_succ(block_terminator(eb), 0));
        let xb = term_succ(bi, if exit_if_true { 0 } else { 1 });
        if gu_postdominating_deoptimize_call(xb) < 0 { continue; }
        var ecv = sx_expand_code_for(ec, -1);
        if minecv < 0 { minecv = sx_expand_code_for(minec, -1); }
        var rhs = minecv;
        irb_set_before(ip);
        if vals[ecv].ty != vals[rhs].ty {
            let wt = sc_get_wider_type(vals[ecv].ty, vals[rhs].ty);
            ecv = irb_cast(OP_ZEXT, ecv, wt, "", true);
            rhs = irb_cast(OP_ZEXT, rhs, wt, "", true);
        }
        var nc = lp_create_icmp(P_UGT, ecv, rhs);
        nc = lp_create_freeze(nc);
        gu_widen_widenable_branch(wbr, nc);
        let oldc = op(bi, 0);
        set_op(bi, 0, c_int(vals[oldc].ty, if exit_if_true { 0 } else { 1 }));
        invalidate = true;
    }
    if invalidate { sc_forget_loop(lp_loop); }
    return true;
}

// LoopPredication::runOnLoop(L)
fn lp_run_on_loop(l: i32) -> bool {
    lp_loop = l;
    let h = loop_header(l);
    lp_fn = block_func(h);
    let m = globs[glob_of(lp_fn)].module;
    let gdecl = gu_decl_if_exists(m, IID_experimental_guard);
    let has_guards = gdecl >= 0 && vals[gdecl].first_use >= 0;
    let wdecl = gu_decl_if_exists(m, IID_experimental_widenable_condition);
    let has_wc = lp_predicate_wb && wdecl >= 0 && vals[wdecl].first_use >= 0;
    if !has_guards && !has_wc { return false; }
    lp_preheader = loop_preheader(l);
    if lp_preheader < 0 { return false; }
    let lc = lp_parse_loop_latch_icmp();
    if !lc.ok { return false; }
    lp_latch_check = lc;
    if !lp_is_profitable() { return false; }
    var gs: i32[>..<] = [];
    var wbs: i32[>..<] = [];
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        var i = block_first(bb);
        while i >= 0 { if gu_is_guard(i) { gs.push(i); } i = inst_next(i); }
        let t = block_terminator(bb);
        if lp_predicate_wb && t >= 0 && gu_is_guard_as_widenable_branch(t) { wbs.push(t); }
    }
    sx_begin("loop-predication", true);
    irb_set_prefix("");
    var changed = false;
    for g in gs { if lp_widen_guard_conditions(g) { changed = true; } }
    for b in wbs { if lp_widen_widenable_branch(b) { changed = true; } }
    if lp_predicate_loop_exits() { changed = true; }
    sx_end();
    return changed;
}

// LoopPredicationPass::run(L, AM, AR, U)
fn loop_predication_run(l: i32, use_mssa: bool) -> u32 {
    lp_read_flags();
    let fv = block_func(loop_header(l));
    tti_init_function(fv, globs[glob_of(fv)].module);
    lp_mssau = use_mssa;
    if use_mssa { msu_reset(); }
    let changed = lp_run_on_loop(l);
    lp_mssau = false;
    if !changed { return PA_ALL; }
    var pa = ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
    if use_mssa { pa |= (1 as u32) << A_MEMORYSSA; }
    return pa;
}
