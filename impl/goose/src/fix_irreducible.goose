// FixIrreducible: port of llvm/lib/Transforms/Utils/FixIrreducible.cpp (reconnectChildLoops, updateLoopInfo,
// fixIrreducible, FixIrreducibleImpl, FixIrreduciblePass::run). The hub is control_flow_hub.goose's,
// SplitCallBrEdge unify_loop_exits.goose's.
import std;
import ir;
import irutil;
import domtree;
import dtu;
import loopinfo;
import cycleinfo;
import analyses;
import clone_function;
import control_flow_hub;
import unify_loop_exits;

fn fi_loop_has_block(l: i32, bb: i32) -> bool {
    for k in loop_nblocks(l) { if loop_block(l, k) == bb { return true; } }
    return false;
}

// reconnectChildLoops(LI, ParentLoop, NewLoop, OldHeader)
fn fi_reconnect_child_loops(fv: i32, parent: i32, nl: i32, old_header: i32) {
    var cand: i32[>..<] = [];
    if parent >= 0 { for k in loop_nsubs(parent) { cand.push(loop_sub(parent, k)); } }
    else { for k in li_ntop(fv) { cand.push(li_top(fv, k)); } }
    // llvm::partition = std::partition (libstdc++'s bidirectional __partition)
    fn keep(nl: i32, l: i32) -> bool { nl == l || !fi_loop_has_block(nl, loop_header(l)) }
    var first: i64 = 0;
    var last = cand.len;
    while true {
        var done = false;
        while true {
            if first == last { done = true; break; }
            if keep(nl, cand[first]) { first++; } else { break; }
        }
        if done { break; }
        last--;
        while true {
            if first == last { done = true; break; }
            if !keep(nl, cand[last]) { last--; } else { break; }
        }
        if done { break; }
        let t = cand[first]; cand[first] = cand[last]; cand[last] = t;
        first++;
    }
    var kept = lrun_empty();
    for k in first { kept = lrun_push(kept, cand[k]); }
    if parent >= 0 { loops[parent].subs = kept; } else { li_heads[glob_of(fv)].top = kept; }
    for k in first..cand.len {
        let child = cand[k];
        if loop_header(child) == old_header {
            for j in loop_nblocks(child) {
                let bb = loop_block(child, j);
                if li_loop_for(bb) == child { li_change_loop_for(bb, nl); }
            }
            var gcs: i32[>..<] = [];
            for j in loop_nsubs(child) { gcs.push(loop_sub(child, j)); }
            loops[child].subs = lrun_empty();
            for g in gcs { loops[g].parent = -1; loop_add_child(nl, g); }
            // LI.destroy(Child): unreferenced from here on
            loops[child].parent = -1;
            continue;
        }
        loops[child].parent = -1;
        loop_add_child(nl, child);
    }
}

// updateLoopInfo(LI, C, GuardBlocks)
fn fi_update_loop_info(fv: i32, c: i32, guards: i32[>..<]&) {
    let ch = cycle_header(c);
    var parent = li_loop_for(ch);
    if parent >= 0 && loop_header(parent) == ch { parent = loop_parent(parent); }
    let nl = li_allocate_loop(fv);
    if parent >= 0 { loop_add_child(parent, nl); } else { li_add_top_level_loop(fv, nl); }
    for g in guards { loop_add_basic_block_to_loop(nl, g); }
    for k in cycle_nblocks(c) {
        let bb = cycle_block(c, k);
        loop_add_block_entry(nl, bb);
        if li_loop_for(bb) == parent { li_change_loop_for(bb, nl); }
    }
    fi_reconnect_child_loops(fv, parent, nl, ch);
}

fn fi_set_insert(xs: i32[>..<]&, v: i32) { for x in xs { if x == v { return; } } xs.push(v); }

fn fi_unsupported() {
    write_stderr("LLVM ERROR: unsupported block terminator: fix-irreducible only supports br and callbr instructions\n");
    exit(1);
}

// fixIrreducible(C, CI, DT, LI)
fn fi_fix(fv: i32, c: i32, use_li: bool) -> bool {
    if cycle_is_reducible(c) { return false; }
    dtu_begin(fv, true, false, false);
    cfh_begin();
    var preds: i32[>..<] = [];
    let header = cycle_header(c);
    each_pred(header) { p => if cycle_contains(c, p) { fi_set_insert(preds, p); } };
    for p in preds {
        let t = block_terminator(p);
        if iop(t) == OP_BR {
            cfh_add_branch(p, header, -1);
        } else if iop(t) == OP_CONDBR {
            let s0 = if term_succ(t, 0) == header { header } else { -1 };
            let s1 = if term_succ(t, 1) == header { header } else { -1 };
            cfh_add_branch(p, s0, s1);
        } else if iop(t) == OP_CALLBR {
            var ns: i32 = -1;
            for i in term_nsucc(t) {
                if term_succ(t, i) != header { continue; }
                let r, upd = split_callbr_edge_ci(fv, p, header, i, ns, use_li, true);
                ns = r;
            }
            if ns >= 0 { cfh_add_branch(ns, header, -1); }
        } else { fi_unsupported(); }
    }
    preds.clear();
    for k in cycle_nentries(c) {
        let e = cycle_entry(c, k);
        each_pred(e) { p => if !cycle_contains(c, p) { fi_set_insert(preds, p); } };
    }
    for p in preds {
        let t = block_terminator(p);
        if iop(t) == OP_BR {
            let s = op(t, 0);
            cfh_add_branch(p, if cycle_contains(c, s) { s } else { -1 }, -1);
        } else if iop(t) == OP_CONDBR {
            let s0 = term_succ(t, 0);
            let s1 = term_succ(t, 1);
            cfh_add_branch(p, if cycle_contains(c, s0) { s0 } else { -1 }, if cycle_contains(c, s1) { s1 } else { -1 });
        } else if iop(t) == OP_CALLBR {
            var tk: i32[>..<] = [];
            var tv: i32[>..<] = [];
            for i in term_nsucc(t) {
                let s = term_succ(t, i);
                if !cycle_contains(c, s) { continue; }
                let ki = cfh_index_of(tk, s);
                let existing = if ki >= 0 { tv[ki] } else { -1 };
                let ns, upd = split_callbr_edge_ci(fv, p, s, i, existing, use_li, true);
                if existing < 0 { cfh_add_branch(ns, s, -1); tk.push(s); tv.push(ns); }
            }
        } else { fi_unsupported(); }
    }
    var guards: i32[>..<] = [];
    cfh_finalize(fv, true, guards, "irr", -1);
    dtu_end();
    if use_li { fi_update_loop_info(fv, c, guards); }
    for g in guards { ci_add_block_to_cycle(g, c); }
    // setSingleEntry(GuardBlocks[0])
    var en = crun_empty();
    en = crun_push(en, guards[0]);
    cycles[c].entries = en;
    return true;
}

// depth_first(TopCycle): preorder
fn fi_preorder(c: i32, out: i32[>..<]&) {
    var stk: i32[>..<] = [];
    stk.push(c);
    while stk.len > 0 {
        let x = stk.pop();
        out.push(x);
        var k = cycle_nchildren(x);
        while k > 0 { k--; stk.push(cycle_child(x, k)); }
    }
}

// FixIrreduciblePass::run
fn fix_irreducible_run(fv: i32) -> u32 {
    let use_li = li_valid(fv);
    ci_get(fv);
    dt_get(fv, DT_DOM);
    var changed = false;
    var tops: i32[>..<] = [];
    for k in ci_ntop(fv) { tops.push(ci_top(fv, k)); }
    for t in tops {
        var order: i32[>..<] = [];
        fi_preorder(t, order);
        for c in order { if fi_fix(fv, c, use_li) { changed = true; } }
    }
    if !changed { return PA_ALL; }
    return ((1 as u32) << A_LOOPS) | ((1 as u32) << A_CYCLES) | ((1 as u32) << A_DOMTREE);
}
