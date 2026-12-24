// UnifyLoopExits: port of llvm/lib/Transforms/Utils/UnifyLoopExits.cpp (restoreSSA, unifyLoopExits, runImpl,
// UnifyLoopExitsPass::run). The hub is control_flow_hub.goose's; callbr exits (SplitCallBrEdge) fail loudly.
import std;
import ir;
import irutil;
import domtree;
import dtu;
import loopinfo;
import cycleinfo;
import analyses;
import flags;
import clone_function;
import control_flow_hub;

// restoreSSA(DT, L, Incoming, LoopExitBlock)
fn ule_restore_ssa(l: i32, incoming: i32[>..<]&, exit: i32) {
    var defs: i32[>..<] = [];
    var urun_at: i64[>..<] = [];
    var users: i32[>..<] = [];     // per def, appended in order; runs are rebuilt below
    var udef: i32[>..<] = [];
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        var i = block_first(bb);
        while i >= 0 {
            var u = vals[i].first_use;
            while u >= 0 {
                let ui = uses[u].user;
                let ub = inst_parent(ui);
                if ub != exit && !loop_contains(l, ub) {
                    if cfh_index_of(defs, i) < 0 { defs.push(i); }
                    users.push(ui);
                    udef.push(i);
                }
                u = uses[u].next;
            }
            i = inst_next(i);
        }
    }
    for d in defs {
        let np = new_inst(OP_PHI, vals[d].ty, incoming.len);
        vals[np].nops = 0;
        inst_insert_before_head(np, block_first(exit));
        var nm: u8[>..] = [];
        nm.append(val_name(d));
        nm.append(".moved");
        set_name(np, nm);
        for inb in incoming {
            if inst_parent(d) == inb || dt_inst_dominates_block(d, inb) { phi_add_incoming(np, d, inb); }
            else { phi_add_incoming(np, c_poison(vals[d].ty), inb); }
        }
        for k in users.len {
            if udef[k] != d { continue; }
            let ui = users[k];
            for j in nops(ui) { if op(ui, j) == d { set_op(ui, j, np); } }
        }
    }
    urun_at.clear();
}

// LoopInfo::getSmallestCommonLoop(A, B)
fn ule_smallest_common_loop(a0: i32, b0: i32) -> i32 {
    var a = li_loop_for(a0);
    var b = li_loop_for(b0);
    if a < 0 || b < 0 { return -1; }
    while loop_depth(a) > loop_depth(b) { a = loop_parent(a); }
    while loop_depth(b) > loop_depth(a) { b = loop_parent(b); }
    while a != b { a = loop_parent(a); b = loop_parent(b); }
    return a;
}

fn split_callbr_edge(fv: i32, cbb: i32, succ: i32, idx: i64, target0: i32, use_li: bool) -> i32, bool {
    let t, u = split_callbr_edge_ci(fv, cbb, succ, idx, target0, use_li, false);
    return t, u;
}
// SplitCallBrEdge(CallBrBlock, Succ, SuccIdx, CallBrTarget, DTU, CI, LI, UpdatedLI): (target, UpdatedLI)
fn split_callbr_edge_ci(fv: i32, cbb: i32, succ: i32, idx: i64, target0: i32, use_li: bool, use_ci: bool) -> i32, bool {
    let cb = block_terminator(cbb);
    var target = target0;
    var updated = false;
    let reuses = target0 >= 0;
    if !reuses {
        var nm: u8[>..] = [];
        nm.append(val_name(cbb));
        nm.append(".target.");
        nm.append(val_name(succ));
        target = create_block_after(fv, func_last_block(fv), nm);
        block_append_inst(target, create_inst(OP_BR, T_VOID, [succ]));
        var pn = block_first(succ);
        while pn >= 0 && iop(pn) == OP_PHI {
            let bi = phi_block_index(pn, cbb);
            if bi < 0 { fatal("internal: SplitCallBrEdge: expected incoming value from the callbr block"); }
            phi_set_block(pn, bi, target);
            pn = inst_next(pn);
        }
        if use_li {
            let lc = ule_smallest_common_loop(cbb, succ);
            if lc >= 0 { loop_add_basic_block_to_loop(lc, target); updated = true; }
        }
        if use_ci {
            let cc = ci_smallest_common_cycle(ci_cycle_for(cbb), ci_cycle_for(succ));
            if cc >= 0 { ci_add_block_to_cycle(target, cc); }
        }
    } else {
        var pn = block_first(succ);
        while pn >= 0 && iop(pn) == OP_PHI {
            let nx = inst_next(pn);
            phi_remove_incoming_block(pn, cbb, false);
            pn = nx;
        }
    }
    term_set_succ(cb, idx, target);
    if !reuses {
        let u1: DTUpdate[1] = [DTUpdate { kind: DT_INSERT, from: cbb, to: target }];
        dtu_apply_updates(u1);
    }
    if dt_dominates_block(DT_DOM, cbb, succ) {
        var still = false;
        for k in term_nsucc(cb) { if term_succ(cb, k) == succ { still = true; } }
        if !still {
            let u2: DTUpdate[1] = [DTUpdate { kind: DT_DELETE, from: cbb, to: succ }];
            dtu_apply_updates(u2);
        }
        if !reuses {
            let u3: DTUpdate[1] = [DTUpdate { kind: DT_INSERT, from: target, to: succ }];
            dtu_apply_updates(u3);
        }
    }
    return target, updated;
}

// unifyLoopExits(DT, LI, L)
fn ule_unify(fv: i32, l: i32, max_bools: i64) -> bool {
    var ebs: i32[>..<] = [];
    loop_exiting_blocks(l, ebs);
    if ebs.len == 0 { return false; }
    dtu_begin(fv, true, false, false);
    cfh_begin();
    var changed0 = false;
    var to_fix: i32[>..<] = [];
    let n = ebs.len;
    for i in n {
        let bb = ebs[i];
        let t = block_terminator(bb);
        if iop(t) == OP_BR {
            var s0 = op(t, 0);
            if loop_contains(l, s0) { s0 = -1; }
            cfh_add_branch(bb, s0, -1);
        } else if iop(t) == OP_CONDBR {
            var s0 = term_succ(t, 0);
            if loop_contains(l, s0) { s0 = -1; }
            var s1 = term_succ(t, 1);
            if loop_contains(l, s1) { s1 = -1; }
            cfh_add_branch(bb, s0, s1);
        } else if iop(t) == OP_CALLBR {
            var tk: i32[>..<] = [];   // CallBrTargets keys
            var tv: i32[>..<] = [];
            for j in term_nsucc(t) {
                let succ = term_succ(t, j);
                if loop_contains(l, succ) { continue; }
                let ki = cfh_index_of(tk, succ);
                let existing = if ki >= 0 { tv[ki] } else { -1 };
                let ns, upd = split_callbr_edge(fv, bb, succ, j, existing, true);
                if existing < 0 {
                    changed0 = true;
                    if !upd { to_fix.push(ns); }
                    if tk.len == 0 { ebs[i] = ns; } else { ebs.push(ns); }
                    cfh_add_branch(ns, succ, -1);
                    tk.push(succ);
                    tv.push(ns);
                }
            }
        } else {
            fatal("UnifyLoopExits: unsupported block terminator");
        }
    }
    var guards: i32[>..<] = [];
    let exit, changed1 = cfh_finalize(fv, true, guards, "loop.exit", max_bools);
    dtu_end();
    if !changed1 && !changed0 { return false; }
    ule_restore_ssa(l, ebs, exit);
    let parent = loop_parent(l);
    if parent >= 0 {
        for g in guards { loop_add_basic_block_to_loop(parent, g); }
        for c in to_fix { loop_add_basic_block_to_loop(parent, c); }
    }
    return true;
}

// UnifyLoopExitsPass::run
fn unify_loop_exits_run(fv: i32) -> u32 {
    li_get(fv);
    dt_get(fv, DT_DOM);
    let max_bools = flag_int("max-booleans-in-control-flow-hub", 32);
    // LI.getLoopsInPreorder(): the top-level loops in reverse LoopInfo order, each in preorder
    var all: i32[>..<] = [];
    var k = li_ntop(fv);
    while k > 0 { k--; loop_loops_in_preorder(li_top(fv, k), all); }
    var changed = false;
    for l in all { if ule_unify(fv, l, max_bools) { changed = true; } }
    if !changed { return PA_ALL; }
    return ((1 as u32) << A_LOOPS) | ((1 as u32) << A_DOMTREE);
}
