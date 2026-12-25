// PlaceSafepoints (place-safepoints): port of llvm/lib/Transforms/Scalar/PlaceSafepoints.cpp (PlaceSafepointsPass::runImpl
// with PlaceBackedgeSafepointsLegacyPass: runOnLoop, mustBeFiniteCountedLoop, containsUnconditionalCallSafepoint;
// findLocationForEntrySafepoint, InsertSafepointPoll). The runtime calls InsertSafepointPoll collects are not used
// by the new pass manager's pass, so scanInlinedCode is not needed.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import cfgutil;
import flags;
import scev;
import scev_btc;
import scev_range;
import apint;
import loopinfo;
import loop_utils;
import domtree;
import inline_function;
import rs4gc;
import tli;

fn psp_np(what: const u8[:]) { fatal(str("place-safepoints: ", what, " is not ported yet")); }

// needsStatepoint(Call, TLI)
fn psp_needs_statepoint(c: i32) -> bool {
    if rs_calls_gc_leaf(c) { return false; }
    if iop(c) == OP_CALL && vals[cb_callee(c)].kind == VK_INLINEASM { return false; }
    let id = call_iid(c);
    return !(id == IID_experimental_gc_statepoint || id == IID_experimental_gc_relocate || id == IID_experimental_gc_result);
}

// containsUnconditionalCallSafepoint(L, Header, Pred, DT, TLI)
fn psp_contains_unconditional_call(header: i32, pred: i32) -> bool {
    var cur = pred;
    loop {
        var i = block_first(cur);
        while i >= 0 {
            if is_callbase(i) && psp_needs_statepoint(i) { return true; }
            i = inst_next(i);
        }
        if cur == header { break; }
        cur = dt_idom(DT_DOM, cur);
        if cur < 0 { fatal("internal: place-safepoints: the loop latch is not dominated by the header"); }
    }
    return false;
}

// APInt::isIntN of the unsigned range's maximum
fn psp_max_fits(s: i32, width: i64) -> bool { ap_active_bits(sc_get_unsigned_range_max(s)) <= width }

// mustBeFiniteCountedLoop(L, SE, Pred)
fn psp_must_be_finite(l: i32, pred: i32, width: i64) -> bool {
    let mt = sc_get_constant_max_backedge_taken_count(l);
    if !sc_is_cnc(mt) && psp_max_fits(mt, width) { return true; }
    if loop_is_exiting(l, pred) {
        let me = sc_get_exit_count(l, pred, BTC_EXACT, false);
        if !sc_is_cnc(me) && psp_max_fits(me, width) { return true; }
    }
    return false;
}

// runOnLoop for L and its subloops (subloops first)
recursive fn psp_run_on_loop_and_subloops(l: i32, call_safepoints: bool, all_backedges: bool, width: i64, polls: i32[>..<]&) {
    // (runOnLoop changes no IR: the subloop list stays)
    for k in loop_nsubs(l) { psp_run_on_loop_and_subloops(loop_sub(l, k), call_safepoints, all_backedges, width, polls); }
    let header = loop_header(l);
    var latches: i32[>..<] = [];
    loop_latches(l, latches);
    for pred in latches {
        if !all_backedges {
            if psp_must_be_finite(l, pred, width) { continue; }
            if call_safepoints && psp_contains_unconditional_call(header, pred) { continue; }
        }
        polls.push(block_terminator(pred));
    }
}

// doesNotRequireEntrySafepointBefore(Call): an IntrinsicInst (any llvm.* callee) other than statepoints and
// patchpoints
fn psp_no_entry_safepoint_before(c: i32) -> bool {
    let callee = cb_callee(c);
    if iop(c) != OP_CALL || vals[callee].kind != VK_FUNC { return false; }
    let nm = val_name(callee);
    if nm.len < 5 || nm[..5] != "llvm." { return false; }
    let id = func_iid(callee) as i32;
    return !(id == IID_experimental_gc_statepoint || id == IID_experimental_patchpoint_void || id == IID_experimental_patchpoint);
}
fn psp_unique_successor(bb: i32) -> i32 {
    let t = block_terminator(bb);
    if t < 0 || term_nsucc(t) == 0 { return -1; }
    let s0 = term_succ(t, 0);
    for k in 1..term_nsucc(t) { if term_succ(t, k) != s0 { return -1; } }
    return s0;
}
// findLocationForEntrySafepoint
fn psp_entry_location(fv: i32) -> i32 {
    var cur = block_first(func_entry(fv));
    loop {
        // HasNextInstruction
        var has_next = true;
        var next: i32 = -1;
        if !is_terminator(cur) { next = inst_next(cur); }
        else {
            let nb = psp_unique_successor(inst_parent(cur));
            has_next = nb >= 0 && rs_unique_pred(nb) >= 0;
            if has_next { next = block_first(nb); }
        }
        if !has_next { break; }
        if is_callbase(cur) {
            if !psp_no_entry_safepoint_before(cur) { break; }
        }
        cur = next;
    }
    return cur;
}

// InsertSafepointPoll(InsertBefore)
fn psp_insert_poll(before: i32) {
    let fv = inst_func(before);
    let m = globs[glob_of(fv)].module;
    let poll = symtab_lookup(modules[m].symtab, intern("gc.safepoint_poll"));
    if poll < 0 || vals[poll].kind != VK_FUNC || func_is_decl(poll) { fatal("place-safepoints: gc.safepoint_poll function is missing"); }
    let fty = globs[glob_of(poll)].vty;
    let pc = create_inst(OP_CALL, ty_fn_ret(fty), [poll]);
    insts[inst_of(pc)].ty2 = fty;
    inst_insert_before(pc, before);
    if !inline_function(pc, false, true, false, false, false, -1) { fatal("place-safepoints: inline must succeed"); }
}

// PlaceSafepointsPass::run / runImpl
fn place_safepoints_run(fv: i32) -> u32 {
    if func_is_decl(fv) { return PA_ALL; }
    if val_name(fv) == "gc.safepoint_poll" { return PA_ALL; }
    if globs[glob_of(fv)].gc < 0 { return PA_ALL; }
    let gc = rs_gc_name(fv);
    if gc != "statepoint-example" && gc != "coreclr" { return PA_ALL; }
    let width = flag_int("spp-counted-loop-trip-width", 32);
    let all_backedges = flag_bool("spp-all-backedges", false);
    let split_backedge = flag_bool("spp-split-backedge", false);
    var modified = cu_remove_unreachable_blocks(fv);
    tli_cur_fn = fv;
    tli_init(globs[glob_of(fv)].module);
    dt_recalculate(fv, DT_DOM);
    var polls_needed: i32[>..<] = [];
    if !flag_bool("spp-no-backedge", false) {
        let call_safepoints = !flag_bool("spp-no-call", false);
        // the legacy pass manager run: fresh DominatorTree, LoopInfo and ScalarEvolution
        li_compute(fv);
        scev_invalidate(fv);
        scev_get(fv);
        var locs: i32[>..<] = [];
        var tops: i32[>..<] = [];
        for k in li_ntop(fv) { tops.push(li_top(fv, k)); }
        for l in tops { psp_run_on_loop_and_subloops(l, call_safepoints, all_backedges, width, locs); }
        dt_recalculate(fv, DT_DOM);
        psp_sort_by_block_name(locs);
        var uniq: i32[>..<] = [];
        for x in locs { if uniq.len == 0 || uniq[uniq.len - 1] != x { uniq.push(x); } }
        for term in uniq {
            modified = true;
            if split_backedge {
                var headers: i32[>..<] = [];
                let bb = inst_parent(term);
                for k in term_nsucc(term) {
                    let s = term_succ(term, k);
                    if dt_dominates_block(DT_DOM, s, bb) && position(headers, s) < 0 { headers.push(s); }
                }
                for h in headers {
                    let nb = lu_split_edge(bb, h, false);
                    polls_needed.push(block_terminator(nb));
                }
            } else {
                polls_needed.push(term);
            }
        }
    }
    if !flag_bool("spp-no-entry", false) {
        let loc = psp_entry_location(fv);
        if loc >= 0 { polls_needed.push(loc); modified = true; }
    }
    for p in polls_needed { psp_insert_poll(p); }
    return if modified { PA_NONE } else { PA_ALL };
}

// llvm::sort by the parent block's name: std::sort is an insertion sort below 17 elements (stable for the unnamed
// blocks' ties); above that the order of equal names is the introsort's, so ties fail loudly
fn psp_sort_by_block_name(xs: i32[>..<]&) {
    if xs.len > 16 {
        for i in xs.len {
            for j in i + 1..xs.len {
                if inst_parent(xs[i]) != inst_parent(xs[j]) && val_name(inst_parent(xs[i])) == val_name(inst_parent(xs[j])) {
                    psp_np("sorting more than 16 poll locations with equal block names");
                }
            }
        }
    }
    var k: i64 = 1;
    while k < xs.len {
        let x = xs[k];
        var j = k - 1;
        while j >= 0 && psp_name_less(inst_parent(x), inst_parent(xs[j])) { xs[j + 1] = xs[j]; j--; }
        xs[j + 1] = x;
        k++;
    }
}
fn psp_name_less(a: i32, b: i32) -> bool {
    let x = val_name(a);
    let y = val_name(b);
    var k: i64 = 0;
    while k < x.len && k < y.len {
        if x[k] != y[k] { return x[k] < y[k]; }
        k++;
    }
    return x.len < y.len;
}
