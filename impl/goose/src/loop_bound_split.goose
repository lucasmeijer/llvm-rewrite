// LoopBoundSplit: port of llvm/lib/Transforms/Scalar/LoopBoundSplit.cpp (analyzeICmp, calculateUpperBound,
// hasProcessableCondition, isProcessableCondBI, canSplitLoopBound, isProfitableToTransform, findSplitCandidate,
// splitLoopBound, LoopBoundSplitPass::run).
import std;
import ir;
import irutil;
import instinfo;
import apint;
import pm;
import implied;
import domtree;
import loopinfo;
import loopsimplify;
import loopsimplify_pass;
import loop_utils;
import unroll_utils;
import loop_versioning;
import clone_function;
import value_mapper;
import analyses;
import lpm;
import scev;
import scev_create;
import scev_eval;
import scev_pred;
import scev_btc;
import scev_update;
import scev_expander;
import sroa;
import funcspec;
import gen_attrs;

// ConditionInfo
struct LbsCond { bi: i32, icmp: i32, pred: i64, addrec_v: i32, nonphi_addrec_v: i32, bound_v: i32, addrec: i32, bound: i32 }
fn lbs_cond_empty() -> LbsCond { LbsCond { bi: -1, icmp: -1, pred: -1, addrec_v: -1, nonphi_addrec_v: -1, bound_v: -1, addrec: -1, bound: -1 } }

// analyzeICmp(SE, ICmp, Cond, L)
fn lbs_analyze_icmp(ic: i32, c: LbsCond&, l: i32) {
    c.icmp = ic;
    c.pred = insts[inst_of(ic)].pred as i64;
    c.addrec_v = op(ic, 0);
    c.bound_v = op(ic, 1);
    var ars = sc_get_scev(c.addrec_v);
    var bs = sc_get_scev(c.bound_v);
    if !sc_is_addrec(ars) && sc_is_addrec(bs) {
        let t = c.addrec_v; c.addrec_v = c.bound_v; c.bound_v = t;
        let u = ars; ars = bs; bs = u;
        c.pred = pred_swapped(c.pred);
    }
    c.addrec = if sc_is_addrec(ars) { ars } else { -1 };
    c.bound = bs;
    c.nonphi_addrec_v = c.addrec_v;
    if c.addrec >= 0 && is_inst(c.addrec_v) && iop(c.addrec_v) == OP_PHI {
        c.nonphi_addrec_v = phi_value_for_block(c.addrec_v, loop_latch(l));
    }
}

// calculateUpperBound(L, SE, Cond, IsExitCond)
fn lbs_calculate_upper_bound(l: i32, c: LbsCond&, is_exit: bool) -> bool {
    if is_exit {
        let ec = sc_get_exit_count(l, inst_parent(c.icmp), BTC_EXACT, false);
        if sc_is_cnc(ec) { return false; }
        c.bound = ec;
        return true;
    }
    if c.pred == P_SLT || c.pred == P_ULT { return true; }
    if c.pred != P_ULE && c.pred != P_SLE { return false; }
    let bt = sc_ty(c.bound);
    if ty_kind(bt) == TK_INT {
        let bw = ty_bits(bt);
        let signed = pred_is_signed(c.pred);
        let mx = if signed { ap_smax_val(bw) } else { ap_umax_val(bw) };
        let ms = sc_get_constant(mx);
        let p = if signed { P_SLT } else { P_ULT };
        if sc_is_known_predicate(p, c.bound, ms) {
            c.bound = sc_add(c.bound, sc_get_one(bt));
            c.pred = p;
            return true;
        }
    }
    return false;
}

// hasProcessableCondition(L, SE, ICmp, Cond, IsExitCond)
fn lbs_has_processable_condition(l: i32, ic: i32, c: LbsCond&, is_exit: bool) -> bool {
    lbs_analyze_icmp(ic, c, l);
    if !sc_is_available_at_loop_entry(c.bound, l) { return false; }
    if c.addrec < 0 { return false; }
    if sc_nops(c.addrec) != 2 { return false; }
    let step = sc_get_step_recurrence(c.addrec);
    if !sc_is_const(step) { return false; }
    let sv = ci_ap(sc_value(step));
    if ap_is_neg(sv) || ap_is_zero(sv) { return false; }
    if !lbs_calculate_upper_bound(l, c, is_exit) { return false; }
    return true;
}

// isProcessableCondBI(SE, BI)
fn lbs_is_processable_cond_bi(bi: i32) -> bool {
    if iop(bi) != OP_CONDBR { return false; }
    let cnd = op(bi, 0);
    if !is_inst(cnd) || iop(cnd) != OP_ICMP { return false; }
    if !sc_is_scevable(vals[op(cnd, 0)].ty) { return false; }
    if term_succ(bi, 0) == term_succ(bi, 1) { return false; }
    return true;
}

// canSplitLoopBound(L, DT, SE, Cond)
fn lbs_can_split_loop_bound(l: i32, c: LbsCond&) -> bool {
    if fs_has_opt_size(block_func(loop_header(l))) { return false; }
    if loop_nsubs(l) != 0 { return false; }
    if !loop_is_simplify_form(l) { return false; }
    if !lver_is_lcssa_form(l) { return false; }
    if !loop_is_safe_to_clone(l) { return false; }
    let ex = loop_exiting_block(l);
    if ex < 0 { return false; }
    let bi = block_terminator(ex);
    if iop(bi) != OP_CONDBR { return false; }
    if !lbs_is_processable_cond_bi(bi) { return false; }
    if !lbs_has_processable_condition(l, op(bi, 0), c, true) { return false; }
    c.bi = bi;
    return true;
}

fn lbs_single_succ(bb: i32) -> i32 { if block_nsucc(bb) == 1 { block_succ(bb, 0) } else { -1 } }

// isProfitableToTransform(L, BI)
fn lbs_is_profitable(bi: i32) -> bool {
    let s0 = lbs_single_succ(term_succ(bi, 0));
    let s1 = lbs_single_succ(term_succ(bi, 1));
    if s0 < 0 || s1 < 0 || s0 != s1 { return false; }
    return true;
}

fn lbs_is_loop_invariant(l: i32, v: i32) -> bool { !is_inst(v) || !loop_contains(l, inst_parent(v)) }

// findSplitCandidate(L, SE, ExitingCond, SplitCandidateCond)
fn lbs_find_split_candidate(l: i32, ec: LbsCond&, sc: LbsCond&) -> i32 {
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        if loop_latch(l) == bb { continue; }
        let bi = block_terminator(bb);
        if iop(bi) != OP_CONDBR { continue; }
        if !lbs_is_processable_cond_bi(bi) { continue; }
        if lbs_is_loop_invariant(l, op(bi, 0)) { continue; }
        if !lbs_has_processable_condition(l, op(bi, 0), sc, false) { continue; }
        if sc_ty(ec.bound) != sc_ty(sc.bound) { continue; }
        if !sc_is_loop_entry_guarded_by_cond(l, sc.pred, sc_op(sc.addrec, 0), sc.bound) { continue; }
        sc.bi = bi;
        return bi;
    }
    return -1;
}

fn lbs_create_phi_named(t: i32, base: i32, dlfrom: i32) -> i32 {
    var nm: u8[>..] = [];
    nm.append(val_name(base));
    nm.append(".lcssa");
    let p = irb_phi(t, 1, nm);
    let dl = inst_get_md(dlfrom, 0);
    if dl >= 0 { inst_set_md(p, 0, dl); } else { inst_erase_md(p, 0); }
    return p;
}

// splitLoopBound(L, DT, LI, SE, U)
fn lbs_split_loop_bound(l: i32) -> bool {
    var sc = lbs_cond_empty();
    var ec = lbs_cond_empty();
    if !lbs_can_split_loop_bound(l, ec) { return false; }
    if lbs_find_split_candidate(l, ec, sc) < 0 { return false; }
    if !lbs_is_profitable(sc.bi) { return false; }
    let fv = block_func(loop_header(l));
    let ph = loop_preheader(l);
    let split_ph = lu_split_edge(ph, loop_header(l), false);
    let vmark = vmm_mark();
    let m = vmm_new();
    var post_blocks: i32[>..<] = [];
    let post = clone_loop_with_preheader(loop_exit_block(l), split_ph, l, m, ".split", post_blocks);
    remap_instructions_in_blocks(post_blocks, m);
    let post_ph = loop_preheader(post);
    irb_set_before(block_first(post_ph));
    irb_set_prefix("");
    let exiting = loop_exiting_block(l);
    if loop_exit_block(l) == term_succ(ec.bi, 0) { term_set_succ(ec.bi, 0, post_ph); } else { term_set_succ(ec.bi, 1, post_ph); }
    dt_change_idom(fv, DT_DOM, post_ph, exiting);
    let is_exiting_latch = exiting == loop_latch(l);
    var ec_lcssa: i32 = -1;
    var pn = block_first(loop_header(l));
    while pn >= 0 && iop(pn) == OP_PHI {
        let lp = lbs_create_phi_named(vals[pn].ty, pn, pn);
        phi_add_incoming(lp, if is_exiting_latch { phi_value_for_block(pn, loop_latch(l)) } else { pn }, exiting);
        let ppn = vmm_get(m, pn);
        let k = phi_block_index(ppn, post_ph);
        set_op(ppn, k, lp);
        if sc_is_scevable(vals[pn].ty) {
            let ps = sc_get_scev(pn);
            if sc_is_addrec(ps) && ec.nonphi_addrec_v == phi_value_for_block(pn, loop_latch(l)) { ec_lcssa = lp; }
        }
        pn = inst_next(pn);
    }
    if ec_lcssa < 0 { fatal("internal: LoopBoundSplit: no LCSSA phi for the exiting condition's AddRec"); }
    let orig_bi = block_terminator(post_ph);
    let cmp = create_inst(OP_ICMP, cmp_result_ty(vals[ec_lcssa].ty), [ec_lcssa, ec.bound_v]);
    insts[inst_of(cmp)].pred = P_NE as u8;
    irb_insert(cmp, "", true);
    irb_insert(create_inst(OP_CONDBR, T_VOID, [cmp, loop_header(post), loop_exit_block(post)]), "", false);
    inst_erase_from_parent(orig_bi);
    dt_change_idom(fv, DT_DOM, loop_exit_block(post), post_ph);
    var nb = ec.bound;
    let sb = sc.bound;
    nb = if pred_is_signed(ec.pred) { sc_smin(nb, sb) } else { sc_umin(nb, sb) };
    sx_begin("split", true);
    let nbv = sx_expand_code_for_at(nb, sc_ty(nb), block_terminator(split_ph));
    sx_end();
    if !is_constant(nbv) { set_name(nbv, "new.bound"); }
    set_op(ec.icmp, 1, nbv);
    set_op(sc.bi, 0, c_true());
    let csbi = vmm_get(m, sc.bi);
    set_op(csbi, 0, c_false());
    irb_set_at(post_ph, block_first(post_ph), false);
    irb_set_prefix("");
    let pexit = loop_exit_block(post);
    let pexiting = loop_exiting_block(post);
    var ep = block_first(pexit);
    while ep >= 0 && iop(ep) == OP_PHI {
        let n = nops(ep);
        for i in n {
            if phi_block(ep, i) != exiting { continue; }
            let iv = phi_value(ep, i);
            let lp = lbs_create_phi_named(vals[ep].ty, ep, ep);
            phi_add_incoming(lp, iv, phi_block(ep, i));
            phi_set_block(ep, i, post_ph);
            set_op(ep, i, lp);
            let mv = vmm_get(m, iv);
            if mv < 0 { fatal("internal: LoopBoundSplit: an exit block phi's incoming value has no clone (VMap lookup inserts null)"); }
            phi_add_incoming(ep, mv, pexiting);
        }
        ep = inst_next(ep);
    }
    vmm_release(vmark);
    sc_forget_loop(l);
    simplify_loop(l, true);
    simplify_loop(post, true);
    lpm_add_sibling_loops([post]);
    return true;
}

// LoopBoundSplitPass::run(L, AM, AR, U)
fn loop_bound_split_run(l: i32, use_mssa: bool) -> u32 {
    if !lbs_split_loop_bound(l) { return PA_ALL; }
    // getLoopPassPreservedAnalyses()
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
}
