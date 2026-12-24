// LoopFusion: port of llvm/lib/Transforms/Scalar/LoopFuse.cpp (FusionCandidate, LoopDepthTree, LoopFuser:
// fuseLoops, collectFusionCandidates, calculateTripCountDiff, peelFusionCandidate, fuseCandidates, canHoistInst,
// canSinkInst, collectMovablePreheaderInsts, dependencesAllowFusion, isStrictlyAdjacent, isEmptyPreheader,
// movePreheaderInsts, haveIdenticalGuards, simplifyLatchBranch, mergeLatch, rewireFusedHeaderPHIsAndLatches,
// finalizeFusedLoop, performFusion, fuseGuardedLoops; LoopFusePass::run) and
// llvm/lib/Transforms/Utils/CodeMoverUtils.cpp (isSafeToMoveBefore, moveInstructionsToTheBeginning/End,
// nonStrictlyPostDominate, isReachedBefore, collectInstructionsInBetween, domTreeLevelBefore).
// Remarks (ORE) are not emitted (opt prints none without -pass-remarks).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_attrs;
import domtree;
import dtu;
import loopinfo;
import loopnest;
import loopsimplify_pass;
import loopsimplify;
import loop_peel;
import cfgutil;
import analyses;
import scev;
import scev_btc;
import scev_eval;
import scev_update;
import dependence_analysis;
import aa;
import speculate;
import local;
import flags;
import tti;
import memloc;
import gen_iids;
import apint;
import pm;
import value_mapper;
import loop_utils;
import ic_combining;

struct FCand {
    preheader: i32, header: i32, exiting: i32, exit: i32, latch: i32, l: i32,
    reads_at: i64, reads_n: i64, writes_at: i64, writes_n: i64,
    valid: bool, gbr: i32, peel_count: i64, able_to_peel: bool, peeled: bool,
}
var fc_pool: i32[>..<];            // MemReads / MemWrites runs
var lfu_fn: i32 = -1;
var lfu_peel_max: i64 = 0;

fn lfu_exiting_block(l: i32) -> i32 {
    var ebs: i32[>..<] = [];
    loop_exiting_blocks(l, ebs);
    return if ebs.len == 1 { ebs[0] } else { -1 };
}
fn lfu_exit_block(l: i32) -> i32 {
    var xs: i32[>..<] = [];
    loop_exit_blocks(l, xs);
    if xs.len == 0 { return -1; }
    for x in xs { if x != xs[0] { return -1; } }
    return xs[0];
}

// FusionCandidate(L, DT, PDT, ORE, PP)
fn fc_new(l: i32, peel_count: i64) -> FCand {
    var c = FCand { preheader: loop_preheader(l), header: loop_header(l), exiting: lfu_exiting_block(l),
                    exit: lfu_exit_block(l), latch: loop_latch(l), l: l, reads_at: 0, reads_n: 0, writes_at: 0,
                    writes_n: 0, valid: true, gbr: ln_loop_guard_branch(l), peel_count: peel_count,
                    able_to_peel: can_peel(l), peeled: false };
    var reads: i32[>..<] = [];
    var writes: i32[>..<] = [];
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        if cu_has_address_taken(bb) { c.valid = false; return c; }
        var i = block_first(bb);
        while i >= 0 {
            if inst_may_throw(i) || inst_is_volatile(i) || inst_is_atomic(i) { c.valid = false; return c; }
            if inst_may_write_memory(i) { writes.push(i); }
            if inst_may_read_memory(i) { reads.push(i); }
            i = inst_next(i);
        }
    }
    c.reads_at = fc_pool.len;
    for x in reads { fc_pool.push(x); }
    c.reads_n = reads.len;
    c.writes_at = fc_pool.len;
    for x in writes { fc_pool.push(x); }
    c.writes_n = writes.len;
    return c;
}
fn fc_is_valid(c: FCand) -> bool { c.preheader >= 0 && c.exiting >= 0 && c.exit >= 0 && c.latch >= 0 && c.l >= 0 && c.valid }
fn fc_entry_block(c: FCand) -> i32 { if c.gbr >= 0 { inst_parent(c.gbr) } else { c.preheader } }
fn fc_update_after_peeling(c: FCand&) {
    c.preheader = loop_preheader(c.l);
    c.header = loop_header(c.l);
    c.exiting = lfu_exiting_block(c.l);
    c.exit = lfu_exit_block(c.l);
    c.latch = loop_latch(c.l);
}
fn fc_non_loop_block(c: FCand) -> i32 {
    if c.peeled { return term_succ(c.gbr, 1); }
    return if term_succ(c.gbr, 0) == c.preheader { term_succ(c.gbr, 1) } else { term_succ(c.gbr, 0) };
}
// isEligibleForFusion(SE)
fn fc_is_eligible(c: FCand) -> bool {
    if !fc_is_valid(c) { return false; }
    if !sc_has_loop_invariant_btc(c.l) { return false; }
    if !ln_is_loop_simplify_form(c.l) { return false; }
    if !loop_is_exiting(c.l, loop_latch(c.l)) { return false; }   // isRotatedForm
    return true;
}
// ScalarEvolution::hasLoopInvariantBackedgeTakenCount
fn sc_has_loop_invariant_btc(l: i32) -> bool {
    let b = sc_get_backedge_taken_count(l, BTC_EXACT);
    return !sc_is_cnc(b) && sc_is_loop_invariant(b, l);
}


// ---------------------------------------------------------------------------------------------
// CodeMoverUtils

fn lfu_dominates_use(def: i32, u: i32) -> bool { ic::dt_dominates_use(lfu_fn, def, u) }

// domTreeLevelBefore
fn lfu_dom_tree_level_before(a: i32, b: i32) -> bool {
    if inst_parent(a) == inst_parent(b) { return lfu_comes_before(a, b); }
    return dt_level(DT_DOM, inst_parent(a)) < dt_level(DT_DOM, inst_parent(b));
}
fn lfu_comes_before(a: i32, b: i32) -> bool { var i = inst_next(a); while i >= 0 { if i == b { return true; } i = inst_next(i); } return false; }

// collectInstructionsInBetween(StartInst, EndInst, InBetweenInsts): a set (the order doesn't matter)
fn lfu_collect_in_between(start: i32, end: i32, out: i32[>..<]&) {
    var wl: i32[>..<] = [];
    fn next_insts(i: i32, wl: i32[>..<]&) {
        let n = inst_next(i);
        if n >= 0 { if !lfu_has(wl, n) { wl.push(n); } return; }
        let t = i;
        for k in term_nsucc(t) { let f = block_first(term_succ(t, k)); if !lfu_has(wl, f) { wl.push(f); } }
    }
    next_insts(start, wl);
    while wl.len > 0 {
        let cur = wl[wl.len - 1];
        wl.pop();
        if cur == end { continue; }
        if lfu_has(out, cur) { continue; }
        out.push(cur);
        next_insts(cur, wl);
    }
}
fn lfu_has(xs: i32[>..<]&, v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }

// nonStrictlyPostDominate(ThisBlock, OtherBlock, DT, PDT)
fn lfu_non_strictly_post_dominate(this_bb: i32, other: i32) -> bool {
    let cd = dt_find_ncd(DT_DOM, this_bb, other);
    if cd < 0 { return false; }
    var wl: i32[>..<] = [];
    var visited: i32[>..<] = [];
    wl.push(this_bb);
    while wl.len > 0 {
        let cur = wl[wl.len - 1];
        wl.pop();
        visited.push(cur);
        if dt_dominates_block(DT_POST, cur, other) { return true; }
        each_pred(cur) { p => if p != cd && !lfu_has(visited, p) { wl.push(p); } };
    }
    return false;
}
// isReachedBefore(I0, I1, DT, PDT)
fn lfu_is_reached_before(i0: i32, i1: i32) -> bool {
    let b0 = inst_parent(i0);
    let b1 = inst_parent(i1);
    if b0 == b1 { return dt_value_dominates_inst(i0, i1); }
    return lfu_non_strictly_post_dominate(b1, b0);
}

// isSafeToMoveBefore(I, InsertPoint, DT, PDT, DI, CheckForEntireBlock)
fn lfu_safe_to_move_before(i: i32, ip: i32, entire: bool) -> bool {
    if i == ip { return false; }
    if inst_next(i) == ip { return true; }
    if iop(i) == OP_PHI || iop(ip) == OP_PHI { return false; }
    if is_terminator_op(iop(i)) { return false; }
    if lfu_is_reached_before(i, ip) {
        var u = vals[i].first_use;
        while u >= 0 {
            let ui = uses[u].user;
            let un = uses[u].next;
            if is_inst(ui) {
                if inst_parent(i) == inst_parent(ip) && ui == block_terminator(inst_parent(i)) { return false; }
                if ui != ip && !lfu_dominates_use(ip, u) {
                    if !(entire && inst_parent(i) == inst_parent(ui) && dt_value_dominates_inst(i, ui)) { return false; }
                }
            }
            u = un;
        }
    }
    if lfu_is_reached_before(ip, i) {
        for k in nops(i) {
            let o = op(i, k);
            if !is_inst(o) { continue; }
            if ip == o { return false; }
            if entire && inst_parent(i) == inst_parent(o) && dt_value_dominates_inst(o, i) { continue; }
            if !dt_value_dominates_inst(o, ip) { return false; }
        }
    }
    dt_update_dfs_numbers(lfu_fn, DT_DOM);
    let fwd = lfu_dom_tree_level_before(i, ip);
    let st = if fwd { i } else { ip };
    let en = if fwd { ip } else { i };
    var check: i32[>..<] = [];
    lfu_collect_in_between(st, en, check);
    if !fwd && !lfu_has(check, ip) { check.push(ip); }
    if !spec_safe(i, -1, false) {
        for x in check {
            if inst_may_throw(x) { return false; }
            if is_callbase(x) {
                if !call_has_fn_attr(x, AK_WillReturn) { return false; }
                if !call_has_fn_attr(x, AK_NoSync) { return false; }
            }
        }
    }
    for x in check {
        da_depends(i, x, false);
        if da_res_kind != 0 && (da_is_output() || da_is_flow() || da_is_anti()) { return false; }
    }
    return true;
}
// isSafeToMoveBefore(BB, InsertPoint, DT, PDT, DI)
fn lfu_safe_to_move_block_before(bb: i32, ip: i32) -> bool {
    var i = block_first(bb);
    while i >= 0 {
        if i != block_terminator(bb) && !lfu_safe_to_move_before(i, ip, true) { return false; }
        i = inst_next(i);
    }
    return true;
}
// moveInstructionsToTheBeginning(FromBB, ToBB, DT, PDT, DI, SE)
fn lfu_move_insts_to_beginning(from: i32, to: i32) {
    // make_early_inc_range(drop_begin(reverse(FromBB))): from the instruction before the terminator up
    var i = block_last(from);
    if i >= 0 { i = inst_prev(i); }
    while i >= 0 {
        let pv = inst_prev(i);
        let mp = first_non_phi_or_dbg_lfu(to);
        if lfu_safe_to_move_before(i, mp, false) {
            sc_forget_value(i);
            inst_move_before_preserving(i, mp);
        }
        i = pv;
    }
}
// moveInstructionsToTheEnd(FromBB, ToBB, DT, PDT, DI, SE)
fn lfu_move_insts_to_end(from: i32, to: i32) {
    let mp = block_terminator(to);
    while lfu_block_size(from) > 1 {
        let i = block_first(from);
        if !lfu_safe_to_move_before(i, mp, false) {
            fatal("LoopFusion: moveInstructionsToTheEnd would loop forever (an instruction that cannot be moved)");
        }
        sc_forget_value(i);
        inst_move_before_preserving(i, mp);
    }
}
fn lfu_block_size(bb: i32) -> i64 { var n: i64 = 0; var i = block_first(bb); while i >= 0 { n++; i = inst_next(i); } return n; }
// BasicBlock::getFirstNonPHIOrDbg (skips llvm.pseudoprobe too)
fn first_non_phi_or_dbg_lfu(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_iid(i) == IID_pseudoprobe) { i = inst_next(i); }
    return i;
}

// ---------------------------------------------------------------------------------------------
// LoopFuser

// calculateTripCountDiff(FC0, FC1): ok, diff
fn lfu_trip_count_diff(a: FCand, b: FCand) -> bool, i64 {
    let t0 = sc_get_backedge_taken_count(a.l, BTC_EXACT);
    if sc_is_cnc(t0) { return false, 0; }
    let t1 = sc_get_backedge_taken_count(b.l, BTC_EXACT);
    if sc_is_cnc(t1) { return false, 0; }
    if t0 == t1 { return true, 0; }
    let tc0 = sc_small_constant_trip_count_l(a.l);
    let tc1 = sc_small_constant_trip_count_l(b.l);
    if tc0 == 0 || tc1 == 0 { return false, 0; }
    return true, tc0 - tc1;
}
// ScalarEvolution::getSmallConstantTripCount(L): the exact BTC + 1 if it is a constant that fits 32 bits
fn sc_small_constant_trip_count_l(l: i32) -> i64 {
    let ec = sc_get_backedge_taken_count(l, BTC_EXACT);
    return sc_constant_trip_count(ec);
}

// dependencesAllowFusion(FC0, FC1, I0, I1)
fn lfu_dep_allows(a: FCand, i0: i32, i1: i32) -> bool {
    da_depends(i0, i1, false);
    if da_res_kind == 0 { return true; }
    let levels = if da_res_kind == 2 { da_res_levels } else { 0 };
    let ssd = if da_res_kind == 2 { da_res_samesd } else { 0 };
    let cur = loop_depth(a.l);
    if cur > levels + ssd { return false; }
    let upto = if cur - 1 < levels { cur - 1 } else { levels };
    for lv in 1..upto + 1 {
        let d = if da_res_kind == 2 { da_direction(lv) } else { 7 };
        if (d & 2) == 0 { return true; }   // !(Direction & EQ)
    }
    let scal = if da_res_kind == 2 { da_is_scalar(cur) } else { false };
    if scal {
        if da_is_input() || da_is_output() { return true; }
        return false;
    }
    let cd = if da_res_kind == 2 { da_direction(cur) } else { 7 };
    if (cd & 4) == 0 { return true; }       // !(CurDir & GT)
    return false;
}
// dependencesAllowFusion(FC0, FC1)
fn lfu_deps_allow(a: FCand, b: FCand) -> bool {
    for k in loop_nblocks(b.l) {
        let bb = loop_block(b.l, k);
        var i = block_first(bb);
        while i >= 0 {
            for j in nops(i) {
                let d = op(i, j);
                if is_inst(d) && loop_contains(a.l, inst_parent(d)) { return false; }
            }
            i = inst_next(i);
        }
    }
    for w0 in a.writes_n {
        let wl0 = fc_pool[a.writes_at + w0];
        for w1 in b.writes_n { if !lfu_dep_allows(a, wl0, fc_pool[b.writes_at + w1]) { return false; } }
        for r1 in b.reads_n { if !lfu_dep_allows(a, wl0, fc_pool[b.reads_at + r1]) { return false; } }
    }
    for r0 in a.reads_n {
        let rl0 = fc_pool[a.reads_at + r0];
        for w1 in b.writes_n { if !lfu_dep_allows(a, rl0, fc_pool[b.writes_at + w1]) { return false; } }
    }
    return true;
}

// isStrictlyAdjacent(FC0, FC1)
fn lfu_strictly_adjacent(a: FCand, b: FCand) -> bool {
    if a.gbr >= 0 {
        return dt_dominates_block(DT_DOM, fc_entry_block(a), fc_entry_block(b)) && cu_single_succ(a.exit) == fc_entry_block(b);
    }
    return a.exit == fc_entry_block(b);
}
fn lfu_empty_preheader(c: FCand) -> bool { lfu_block_size(c.preheader) == 1 }

// canHoistInst(I, SafeToHoist, NotHoisting, FC0)
fn lfu_can_hoist(i: i32, hoist: i32[>..<]&, nothoist: i32[>..<]&, a: FCand) -> bool {
    let target = cu_single_succ(a.preheader);
    for k in nops(i) {
        let o = op(i, k);
        if is_inst(o) {
            let hoisted = lfu_has(hoist, o);
            if !(hoisted || dt_inst_dominates_block(o, target)) { return false; }
        }
    }
    if iop(i) == OP_PHI { return false; }
    if !inst_may_read_or_write_memory(i) { return true; }
    for x in nothoist {
        da_depends(i, x, false);
        if da_res_kind != 0 && (da_is_flow() || da_is_anti() || da_is_output()) { return false; }
    }
    for r in a.reads_n {
        da_depends(fc_pool[a.reads_at + r], i, false);
        if da_res_kind != 0 && da_is_anti() { return false; }
    }
    for w in a.writes_n {
        da_depends(fc_pool[a.writes_at + w], i, false);
        if da_res_kind != 0 && (da_is_flow() || da_is_output()) { return false; }
    }
    return true;
}
// canSinkInst(I, FC1)
fn lfu_can_sink(i: i32, b: FCand) -> bool {
    var u = vals[i].first_use;
    while u >= 0 {
        let ui = uses[u].user;
        if is_inst(ui) && loop_contains(b.l, inst_parent(ui)) { return false; }
        u = uses[u].next;
    }
    if !inst_may_read_or_write_memory(i) { return true; }
    for r in b.reads_n {
        da_depends(i, fc_pool[b.reads_at + r], false);
        if da_res_kind != 0 && da_is_flow() { return false; }
    }
    for w in b.writes_n {
        da_depends(i, fc_pool[b.writes_at + w], false);
        if da_res_kind != 0 && (da_is_output() || da_is_anti()) { return false; }
    }
    return true;
}
// collectMovablePreheaderInsts(FC0, FC1, SafeToHoist, SafeToSink)
fn lfu_collect_movable(a: FCand, b: FCand, hoist: i32[>..<]&, sink: i32[>..<]&) -> bool {
    var nothoist: i32[>..<] = [];
    var i = block_first(b.preheader);
    while i >= 0 {
        if i == block_terminator(b.preheader) { i = inst_next(i); continue; }
        if inst_may_throw(i) || !inst_will_return(i) { return false; }
        if inst_is_atomic(i) || inst_is_volatile(i) { return false; }
        if lfu_can_hoist(i, hoist, nothoist, a) { hoist.push(i); }
        else {
            nothoist.push(i);
            if lfu_can_sink(i, b) { sink.push(i); } else { return false; }
        }
        i = inst_next(i);
    }
    return true;
}
// movePreheaderInsts(FC0, FC1, HoistInsts, SinkInsts)
fn lfu_move_preheader_insts(a: FCand, b: FCand, hoist: i32[>..<]&, sink: i32[>..<]&) {
    for i in hoist { inst_move_before(i, block_terminator(a.preheader)); }
    var k = sink.len;
    while k > 0 {
        k--;
        let i = sink[k];
        if iop(i) == OP_PHI {
            rauw(i, op(i, 0));
            inst_erase_from_parent(i);
        } else {
            inst_move_before_head(i, first_insertion_pt_lfu(b.exit));
        }
    }
}
fn first_insertion_pt_lfu(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}

// haveIdenticalGuards(FC0, FC1)
fn lfu_identical_guards(a: FCand, b: FCand) -> bool {
    let c0 = op(a.gbr, 0);
    let c1 = op(b.gbr, 0);
    let i0 = is_inst(c0);
    let i1 = is_inst(c1);
    if (!i0 || !i1) && c0 != c1 { return false; }
    if i0 && i1 && !cu_identical(c0, c1) { return false; }
    if term_succ(a.gbr, 0) == a.preheader { return term_succ(b.gbr, 0) == b.preheader; }
    return term_succ(b.gbr, 1) == b.preheader;
}

// peelFusionCandidate(FC0, FC1, PeelCount)
fn lfu_peel_candidate(a: FCand&, b: FCand, count: i64) {
    let m = vmm_new_lfu();
    peel_loop(a.l, count, false, false, m);
    a.peeled = true;
    a.peel_count += count;
    dt_recalculate(lfu_fn, DT_POST);
    fc_update_after_peeling(a);
    let bb = if a.gbr >= 0 { cu_unique_succ(a.exit) } else { b.preheader };
    if bb >= 0 {
        var ups: DTUpdate[>..<] = [];
        var wl: i32[>..<] = [];
        each_pred(bb) { p => if p != a.exit { wl.push(block_terminator(p)); ups.push(DTUpdate { kind: DT_DELETE, from: p, to: bb }); } };
        for cb in wl {
            var s = term_succ(cb, 0);
            if s == bb { s = term_succ(cb, 1); }
            // ReplaceInstWithInst(CurrentBranch, UncondBrInst::Create(Succ))
            let nb = create_inst(OP_BR, T_VOID, [s]);
            inst_insert_before(nb, cb);
            let dl = inst_get_md(cb, 0);
            if dl >= 0 && inst_get_md(nb, 0) < 0 { inst_set_md(nb, 0, dl); }
            inst_erase_from_parent(cb);
        }
        dtu_apply_updates(ups);
        dtu_flush();
    }
}
fn vmm_new_lfu() -> i32 { vmm_new() }

// simplifyLatchBranch(FC)
fn lfu_simplify_latch_branch(c: FCand) {
    let t = block_terminator(c.latch);
    if iop(t) != OP_CONDBR { return; }
    let nb = create_inst(OP_BR, T_VOID, [term_succ(t, 0)]);
    inst_insert_before(nb, t);
    let dl = inst_get_md(t, 0);
    if dl >= 0 && inst_get_md(nb, 0) < 0 { inst_set_md(nb, 0, dl); }
    inst_erase_from_parent(t);
}
// mergeLatch(FC0, FC1)
fn lfu_merge_latch(a: FCand, b: FCand) {
    lfu_move_insts_to_beginning(a.latch, b.latch);
    let succ = cu_unique_succ(a.latch);
    if succ >= 0 {
        cu_dtu = true;
        let merged = cu_merge_block_into_predecessor(succ);
        cu_dtu = false;
        if merged { li_remove_block(succ); }
        dtu_flush();
    }
}

fn lfu_replace_uses_of_with(t: i32, from: i32, to: i32) {
    if from == to { return; }
    for k in nops(t) { if op(t, k) == from { set_op(t, k, to); } }
}

// rewireFusedHeaderPHIsAndLatches(FC0, FC1, OriginalFC0PHIs, TreeUpdates)
fn lfu_rewire_header_phis_and_latches(a: FCand, b: FCand, orig: i32[>..<]&, ups: DTUpdate[>..<]&) {
    while true {
        let phi = block_first(b.header);
        if phi < 0 || iop(phi) != OP_PHI { break; }
        sc_forget_value(phi);
        if vals[phi].first_use >= 0 { inst_move_before_head(phi, first_insertion_pt_lfu(a.header)); }
        else { inst_erase_from_parent(phi); }
    }
    let ip = block_first(b.header);
    for lc in orig {
        let li = phi_block_index(lc, b.latch);
        if li < 0 { fatal("internal: LoopFusion: expected loop carried value to be rewired"); }
        let lcv = op(lc, li);
        let np = new_inst(OP_PHI, vals[lcv].ty, 2);
        vals[np].nops = 0;
        inst_insert_before_head(np, ip);
        var nm: u8[>..] = [];
        nm.append(val_name(lc));
        nm.append(".afterFC0");
        set_name(np, nm);
        phi_add_incoming(np, lcv, a.latch);
        phi_add_incoming(np, c_poison(vals[lcv].ty), a.exiting);
        set_op(lc, li, np);
    }
    lfu_replace_uses_of_with(block_terminator(a.latch), a.header, b.header);
    lfu_replace_uses_of_with(block_terminator(b.latch), b.header, a.header);
    lfu_simplify_latch_branch(a);
    if a.latch != a.exiting { ups.push(DTUpdate { kind: DT_INSERT, from: a.latch, to: b.header }); }
    ups.push(DTUpdate { kind: DT_DELETE, from: a.latch, to: a.header });
    ups.push(DTUpdate { kind: DT_INSERT, from: b.latch, to: a.header });
    ups.push(DTUpdate { kind: DT_DELETE, from: b.latch, to: b.header });
}

// finalizeFusedLoop(FC0, FC1)
fn lfu_finalize(a: FCand, b: FCand) -> i32 {
    sc_forget_loop(b.l);
    sc_forget_loop(a.l);
    var bbs: i32[>..<] = [];
    for k in loop_nblocks(b.l) { bbs.push(loop_block(b.l, k)); }
    for bb in bbs {
        loop_add_block_entry(a.l, bb);
        loop_remove_block_from_loop(b.l, bb);
        if li_loop_for(bb) != b.l { continue; }
        li_change_loop_for(bb, a.l);
    }
    while !loop_is_innermost(b.l) {
        let c = loop_sub(b.l, 0);
        loop_remove_child(b.l, c);
        loop_add_child(a.l, c);
    }
    lu_li_erase_lfu(b.l);
    sc_forget_block_and_loop_dispositions_all();
    lfu_merge_latch(a, b);
    return a.l;
}
fn lu_li_erase_lfu(l: i32) { lu_li_erase(lfu_fn, l); }

fn lfu_replace_successors_phi_uses_with(bb: i32, nw: i32) { block_replace_successors_phi_uses_with(bb, bb, nw); }

fn lfu_set_unreachable(bb: i32) {
    inst_erase_from_parent(block_terminator(bb));
    block_append_inst(bb, create_inst(OP_UNREACHABLE, T_VOID, []));
}

// performFusion(FC0, FC1)
fn lfu_perform_fusion(a: FCand, b: FCand) -> i32 {
    lfu_move_insts_to_end(b.preheader, a.preheader);
    if a.gbr >= 0 { return lfu_fuse_guarded(a, b); }
    var orig: i32[>..<] = [];
    if a.exiting != a.latch {
        var p = block_first(a.header);
        while p >= 0 && iop(p) == OP_PHI { orig.push(p); p = inst_next(p); }
    }
    lfu_replace_successors_phi_uses_with(b.preheader, a.preheader);
    lfu_replace_successors_phi_uses_with(a.latch, b.latch);
    var ups: DTUpdate[>..<] = [];
    if !a.peeled {
        lfu_replace_uses_of_with(block_terminator(a.exiting), b.preheader, b.header);
        ups.push(DTUpdate { kind: DT_DELETE, from: a.exiting, to: b.preheader });
        ups.push(DTUpdate { kind: DT_INSERT, from: a.exiting, to: b.header });
    } else {
        ups.push(DTUpdate { kind: DT_DELETE, from: a.exit, to: b.preheader });
        lfu_replace_uses_of_with(block_terminator(a.exiting), a.exit, b.header);
        ups.push(DTUpdate { kind: DT_DELETE, from: a.exiting, to: a.exit });
        inst_erase_from_parent(block_terminator(a.exit));
        ups.push(DTUpdate { kind: DT_INSERT, from: a.exiting, to: b.header });
        block_append_inst(a.exit, create_inst(OP_UNREACHABLE, T_VOID, []));
    }
    lfu_set_unreachable(b.preheader);
    ups.push(DTUpdate { kind: DT_DELETE, from: b.preheader, to: b.header });
    lfu_rewire_header_phis_and_latches(a, b, orig, ups);
    dtu_apply_updates(ups);
    li_remove_block(b.preheader);
    dtu_delete_bb(b.preheader);
    if a.peeled {
        li_remove_block(a.exit);
        dtu_delete_bb(a.exit);
    }
    dtu_flush();
    return lfu_finalize(a, b);
}

// fuseGuardedLoops(FC0, FC1)
fn lfu_fuse_guarded(a: FCand, b: FCand) -> i32 {
    let g0 = inst_parent(a.gbr);
    let g1 = inst_parent(b.gbr);
    let nl0 = fc_non_loop_block(a);
    let nl1 = fc_non_loop_block(b);
    let es = cu_unique_succ(a.exit);
    lfu_move_insts_to_beginning(if a.peeled { es } else { a.exit }, b.exit);
    lfu_move_insts_to_end(g1, g0);
    var ups: DTUpdate[>..<] = [];
    block_replace_phi_uses_with(nl1, g1, g0);
    lfu_replace_uses_of_with(a.gbr, nl0, nl1);
    let bbu = if a.peeled { es } else { a.exit };
    lfu_replace_uses_of_with(block_terminator(bbu), g1, b.header);
    inst_erase_from_parent(b.gbr);
    block_append_inst(g1, create_inst(OP_UNREACHABLE, T_VOID, []));
    ups.push(DTUpdate { kind: DT_DELETE, from: g1, to: b.preheader });
    ups.push(DTUpdate { kind: DT_DELETE, from: g1, to: nl1 });
    ups.push(DTUpdate { kind: DT_DELETE, from: g0, to: g1 });
    ups.push(DTUpdate { kind: DT_INSERT, from: g0, to: nl1 });
    if a.peeled {
        ups.push(DTUpdate { kind: DT_DELETE, from: a.exit, to: es });
        ups.push(DTUpdate { kind: DT_DELETE, from: es, to: g1 });
        lfu_set_unreachable(es);
    }
    var orig: i32[>..<] = [];
    if a.exiting != a.latch {
        var p = block_first(a.header);
        while p >= 0 && iop(p) == OP_PHI { orig.push(p); p = inst_next(p); }
    }
    if orig.len != 0 { fatal("internal: LoopFusion: expecting OriginalFC0PHIs to be empty"); }
    lfu_replace_successors_phi_uses_with(b.preheader, a.preheader);
    lfu_replace_successors_phi_uses_with(a.latch, b.latch);
    lfu_replace_uses_of_with(block_terminator(a.exiting), a.exit, b.header);
    ups.push(DTUpdate { kind: DT_DELETE, from: a.exiting, to: a.exit });
    ups.push(DTUpdate { kind: DT_INSERT, from: a.exiting, to: b.header });
    lfu_set_unreachable(a.exit);
    lfu_set_unreachable(b.preheader);
    ups.push(DTUpdate { kind: DT_DELETE, from: b.preheader, to: b.header });
    lfu_rewire_header_phis_and_latches(a, b, orig, ups);
    dtu_apply_updates(ups);
    li_remove_block(g1);
    li_remove_block(b.preheader);
    li_remove_block(a.exit);
    if a.peeled {
        li_remove_block(es);
        dtu_delete_bb(es);
    }
    dtu_delete_bb(g1);
    dtu_delete_bb(b.preheader);
    dtu_delete_bb(a.exit);
    dtu_flush();
    return lfu_finalize(a, b);
}

// fuseCandidates() over one candidate list (in place); returns Fused
fn lfu_fuse_list(list: FCand[>..<]&) -> bool {
    var fused = false;
    if list.len < 2 { return false; }
    var it: i64 = 0;
    while it + 1 < list.len {
        let a = list[it];
        let b = list[it + 1];
        let ok, diff = lfu_trip_count_diff(a, b);
        let will_peel = a.able_to_peel && ok && diff > 0 && diff <= lfu_peel_max;
        if !will_peel && (!ok || diff != 0) { it++; continue; }
        if (a.gbr < 0 && b.gbr >= 0) || (a.gbr >= 0 && b.gbr < 0) { it++; continue; }
        if !ok || diff == 0 {
            if a.gbr >= 0 && b.gbr >= 0 && !lfu_identical_guards(a, b) { it++; continue; }
        }
        if a.gbr >= 0 {
            if !lfu_safe_to_move_block_before(a.exit, first_non_phi_or_dbg_lfu(b.exit)) { it++; continue; }
            if !lfu_safe_to_move_block_before(inst_parent(b.gbr), block_terminator(inst_parent(a.gbr))) { it++; continue; }
        }
        if !lfu_deps_allow(a, b) { it++; continue; }
        var hoist: i32[>..<] = [];
        var sink: i32[>..<] = [];
        if !lfu_empty_preheader(b) {
            if !lfu_collect_movable(a, b, hoist, sink) { it++; continue; }
        }
        lfu_move_preheader_insts(a, b, hoist, sink);
        var a_copy = a;
        let peel = ok && diff > 0;
        if peel { lfu_peel_candidate(a_copy, b, diff); }
        let fl = lfu_perform_fusion(if peel { a_copy } else { a }, b);
        let nc = fc_new(fl, a_copy.peel_count);
        lfu_removed.push(b.l);
        // erase both, insert the fused candidate; continue from it
        list[it] = nc;
        var k = it + 1;
        while k + 1 < list.len { list[k] = list[k + 1]; k++; }
        list.pop();
        fused = true;
    }
    return fused;
}

var lfu_removed: i32[>..<];        // LoopDepthTree::RemovedLoops

// collectFusionCandidates(LV) + fuseCandidates()
fn lfu_process_level(lv: i32[>..<]&) -> bool {
    // FusionCandidates: lists of candidates; flattened as (list id per candidate)
    var lists_n: i64 = 0;
    var cands: FCand[>..<] = [];
    var cand_list: i64[>..<] = [];
    for l in lv {
        let c = fc_new(l, gather_peeling_preferences(l, -1, -1, false).peel_count);
        if !fc_is_eligible(c) { continue; }
        var found = false;
        for li in lists_n {
            // CurrCandList.back()
            var back: i64 = -1;
            for k in cands.len { if cand_list[k] == li { back = k; } }
            if back >= 0 && lfu_strictly_adjacent(cands[back], c) {
                cands.push(c); cand_list.push(li);
                found = true;
                break;
            }
        }
        if !found { cands.push(c); cand_list.push(lists_n); lists_n++; }
    }
    var fused = false;
    for li in lists_n {
        var list: FCand[>..<] = [];
        for k in cands.len { if cand_list[k] == li { list.push(cands[k]); } }
        if lfu_fuse_list(list) { fused = true; }
    }
    return fused;
}

// LoopFusePass::run(F, AM)
fn loop_fusion_run(fv: i32) -> u32 {
    lfu_fn = fv;
    lfu_peel_max = flag_int("loop-fusion-peel-max-count", 0) & 0xFFFFFFFF;
    li_get(fv);
    dt_get(fv, DT_DOM);
    aa_begin(fv);
    scev_get(fv);
    da_read_options();
    dt_get(fv, DT_POST);
    tti_init_function(fv, globs[glob_of(fv)].module);
    var changed = false;
    for k in li_ntop(fv) {
        ls_se = true;
        if simplify_loop(li_top(fv, k), false) { changed = true; }
        ls_se = false;
    }
    if changed { dt_recalculate(fv, DT_POST); }
    fc_pool.clear();
    lfu_removed.clear();
    dtu_begin(fv, true, true, true);
    // LoopDepthTree(LI): the top-level loops in reverse LoopInfo order
    var level: i32[>..<] = [];
    var lvs_at: i64[>..<] = [];
    var lvs_n: i64[>..<] = [];
    var k = li_ntop(fv);
    if k > 0 {
        lvs_at.push(0);
        while k > 0 { k--; level.push(li_top(fv, k)); }
        lvs_n.push(level.len);
    }
    var fused = false;
    while lvs_at.len > 0 {
        for v in lvs_at.len {
            var lv: i32[>..<] = [];
            for j in lvs_n[v] { lv.push(level[lvs_at[v] + j]); }
            if lv.len == 1 { continue; }
            if lfu_process_level(lv) { fused = true; }
        }
        // descend()
        var nlevel: i32[>..<] = [];
        var nat: i64[>..<] = [];
        var nn: i64[>..<] = [];
        for v in lvs_at.len {
            for j in lvs_n[v] {
                let l = level[lvs_at[v] + j];
                if lfu_has(lfu_removed, l) || loop_nsubs(l) == 0 { continue; }
                nat.push(nlevel.len);
                for s in loop_nsubs(l) { nlevel.push(loop_sub(l, s)); }
                nn.push(loop_nsubs(l));
            }
        }
        level.clear(); for x in nlevel { level.push(x); }
        lvs_at.clear(); for x in nat { lvs_at.push(x); }
        lvs_n.clear(); for x in nn { lvs_n.push(x); }
        lfu_removed.clear();
    }
    dtu_end();
    if fused { changed = true; }
    if !changed { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_POSTDOMTREE) | ((1 as u32) << A_SCEV) | ((1 as u32) << A_LOOPS);
}
