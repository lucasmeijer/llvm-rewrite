// LoopTermFold (loop-term-fold): replace a loop's exit test on an otherwise dead IV by one on another affine IV.
// Port of llvm/lib/Transforms/Scalar/LoopTermFold.cpp (canFoldTermCondOfLoop, RunTermFold, LoopTermFoldPass::run)
// with isAlmostDeadIV (LoopUtils.cpp, indvars.goose) and matchSimpleRecurrence(BinaryOperator) (ValueTracking.cpp).
// llc has the legacy pass in its pipeline behind -enable-loop-term-fold (off); opt runs it as a loop pass.
import std;
import ir;
import irutil;
import instinfo;
import analyses;
import flags;
import loopinfo;
import domtree;
import loop_md;
import cfgutil;
import vt;
import scev;
import scev_create;
import scev_range;
import scev_eval;
import scev_btc;
import scev_expander;
import constfold;
import indvars;

// matchSimpleRecurrence(I, P, Start, Step): the phi or -1
fn ltf_match_recurrence(i: i32) -> i32 {
    var p = op(i, 0);
    if !(is_inst(p) && iop(p) == OP_PHI) {
        p = op(i, 1);
        if !(is_inst(p) && iop(p) == OP_PHI) { return -1; }
    }
    if !match_simple_recurrence(p) || rec_bo != i { return -1; }
    return p;
}

// canFoldTermCondOfLoop: (ok, ToFold, ToHelpFold, TermValueS, MustDropPoison)
fn ltf_can_fold(l: i32) -> bool, i32, i32, i32, bool {
    if !loop_is_innermost(l) { return false, -1, -1, -1, false; }
    if !loop_is_simplify_form(l) { return false, -1, -1, -1, false; }
    if sc_is_cnc(sc_get_backedge_taken_count(l, BTC_EXACT)) { return false, -1, -1, -1, false; }
    let latch = loop_latch(l);
    let bi = block_terminator(latch);
    if iop(bi) != OP_CONDBR { return false, -1, -1, -1, false; }
    let tc = op(bi, 0);
    if !(is_inst(tc) && iop(tc) == OP_ICMP) { return false, -1, -1, -1, false; }
    let u = vals[tc].first_use;
    if u < 0 || uses[u].next >= 0 { return false, -1, -1, -1, false; }
    let lhs = op(tc, 0);
    let rhs = op(tc, 1);
    if !(is_inst(lhs) && is_binary_op(iop(lhs))) || !sx_loop_invariant_v(l, rhs) { return false, -1, -1, -1, false; }
    let to_fold = ltf_match_recurrence(lhs);
    if to_fold < 0 { return false, -1, -1, -1, false; }
    if inst_parent(to_fold) != loop_header(l) { return false, -1, -1, -1, false; }
    if !ivs_is_almost_dead_iv(to_fold, latch, tc) { return false, -1, -1, -1, false; }
    var budget = 2 * sx_cheap_budget();
    let small = sc_get_small_constant_max_trip_count(l);
    if small != 0 { budget = if small < budget { small } else { budget }; }
    else {
        let ok, etc = get_loop_estimated_trip_count(l);
        if ok { budget = if (etc as i64) < budget { etc as i64 } else { budget }; }
    }
    let bec = sc_get_backedge_taken_count(l, BTC_EXACT);
    sx_begin("lsr_fold_term_cond", true);
    var help: i32 = -1;
    var term_s: i32 = -1;
    var must_drop = false;
    let ip = block_terminator(loop_preheader(l));
    var p = block_first(loop_header(l));
    while p >= 0 && iop(p) == OP_PHI {
        let pn = p;
        p = inst_next(p);
        if pn == to_fold { continue; }
        if !sc_is_scevable(vals[pn].ty as i32) { continue; }
        let ar = sc_get_scev(pn);
        if !sc_is_addrec(ar) || !sc_is_affine(ar) { continue; }
        if !sc_has_nw(ar) || !sc_is_known_non_zero(sc_get_step_recurrence(ar)) { continue; }
        // AddRec->getPostIncExpr(SE)->evaluateAtIteration(BECount, SE)
        let post = sc_add(ar, sc_get_step_recurrence(ar));
        let tv = sc_evaluate_at_iteration(post, bec);
        if !sx_is_safe_to_expand(tv) { continue; }
        if sx_is_high_cost_expansion([tv], l, budget, ip) { continue; }
        if !ivs_must_execute_ub_if_poison_on_path_to(pn, block_terminator(latch)) { continue; }
        var md = false;
        let piv = sx_phi_in(pn, latch);
        if !ivs_must_execute_ub_if_poison_on_path_to(piv, block_terminator(latch)) {
            if op(piv, 0) != pn { continue; }
            md = inst_has_poison_generating_flags_ltf(piv);
        }
        help = pn;
        term_s = tv;
        must_drop = md;
    }
    sx_end();
    if help < 0 { return false, -1, -1, -1, false; }
    return true, to_fold, help, term_s, must_drop;
}
// Instruction::hasPoisonGeneratingFlags
fn inst_has_poison_generating_flags_ltf(i: i32) -> bool {
    let o = iop(i);
    let f = insts[inst_of(i)].flags;
    if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_SHL { return (f & (FL_NUW | FL_NSW)) != 0; }
    if o == OP_UDIV || o == OP_SDIV || o == OP_LSHR || o == OP_ASHR { return f != 0; }
    if o == OP_OR || o == OP_ZEXT || o == OP_UITOFP || o == OP_TRUNC || o == OP_GEP || o == OP_ICMP { return f != 0; }
    if o == OP_FADD || o == OP_FSUB || o == OP_FMUL || o == OP_FDIV || o == OP_FREM || o == OP_FNEG || o == OP_FCMP {
        fatal("loop-term-fold: fast-math poison flags are not ported yet");
    }
    return false;
}

// RunTermFold(L, SE, DT, LI, TTI, TLI, MSSA)
fn ltf_run(l: i32) -> bool {
    let ok, to_fold, help, term_s, must_drop = ltf_can_fold(l);
    if !ok { return false; }
    let ph = loop_preheader(l);
    let latch = loop_latch(l);
    let loopv = sx_phi_in(help, latch);
    if must_drop { drop_poison_generating_flags(loopv); }
    sx_begin("lsr_fold_term_cond", true);
    let termv = sx_expand_code_for_at(term_s, vals[help].ty as i32, block_terminator(ph));
    let bi = block_terminator(latch);
    let old = op(bi, 0);
    // IRBuilder<> LatchBuilder(LoopLatch->getTerminator()); CreateICmp(EQ, LoopValue, TermValue, name)
    var nc: i32 = -1;
    if is_constant(loopv) && is_constant(termv) { nc = cf_compare(P_EQ, loopv, termv); }
    if nc < 0 {
        nc = create_inst(OP_ICMP, ltf_cmp_ty(vals[loopv].ty as i32), [loopv, termv]);
        insts[inst_of(nc)].pred = P_EQ as u8;
        inst_insert_before(nc, bi);
        set_name(nc, "lsr_fold_term_cond.replaced_term_cond");
        let dl = inst_get_md(bi, 0);
        if dl >= 0 { inst_set_md(nc, 0, dl); }
    }
    if op(bi, 1) == loop_header(l) { cu_swap_successors(bi); }
    set_op(bi, 0, nc);
    sx_clear();
    inst_erase_from_parent(old);
    ivs_delete_dead_phis(loop_header(l));
    sx_end();
    return true;
}
fn ltf_cmp_ty(t: i32) -> i32 { if ty_is_vector(t) { ty_vector(T_I1, ty_count(t), types[t].kind == TK_SVEC) } else { T_I1 } }

// LoopTermFoldPass::run: getLoopPassPreservedAnalyses() when changed
fn loop_term_fold_loop_pass_run(l: i32) -> u32 {
    scev_get(block_func(loop_header(l)));
    if !ltf_run(l) { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
}
