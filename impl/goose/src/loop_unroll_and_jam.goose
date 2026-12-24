// LoopUnrollAndJam: port of llvm/lib/Transforms/Scalar/LoopUnrollAndJamPass.cpp (hasAnyUnrollPragma,
// hasUnrollAndJamEnablePragma, unrollAndJamCountPragmaValue, getUnrollAndJammedLoopSize, computeUnrollAndJamCount,
// tryToUnrollAndJamLoop (both), LoopUnrollAndJamPass::run) and llvm/lib/Transforms/Utils/LoopUnrollAndJam.cpp
// (partitionLoopBlocks, partitionOuterLoopBlocks (both), processHeaderPhiOperands, moveHeaderPhiOperandsToForeBlocks,
// UnrollAndJamLoop, getLoadsAndStores, preservesForwardDependence, preservesBackwardDependence, checkDependency,
// checkDependencies, isEligibleLoopForm, getInnerMostLoop, isSafeToUnrollAndJam; the FullyUnrolled / PartialUnrolled
// remarks for -pass-remarks=loop-unroll-and-jam), with
// hasIterationCountInvariantInParent (llvm/lib/Transforms/Utils/LoopUtils.cpp), appendLoopsToWorklist and
// MergeBlockSuccessorsIntoGivenBlocks (llvm/lib/Transforms/Utils/BasicBlockUtils.cpp).
// UnrollAndJamLoop passes its Loop** EpilogueLoop argument as UnrollRuntimeLoopRemainder's bool
// RuntimeUnrollMultiExit (and no ResultLoop), as LLVM 23 does: multi-exit is on and no epilogue loop comes back.
import std;
import ir;
import irutil;
import instinfo;
import pm;
import flags;
import domtree;
import dtu;
import loopinfo;
import loopsimplify;
import loop_md;
import loop_utils;
import unroll_utils;
import loop_unroll;
import loop_unroll_pass;
import loop_unroll_runtime;
import loop_peel;
import loop_idiom;
import clone_function;
import value_mapper;
import analyses;
import aa;
import lpm;
import assume;
import cfgutil;
import scev;
import scev_create;
import scev_eval;
import scev_btc;
import scev_update;
import dependence_analysis;
import bpi;
import loop_versioning;
import gen_iids;
import dinfo;
import mem2reg;
import inline_function;

let LUJ_UINT_MAX: i64 = 0xFFFFFFFF;

// ---------------------------------------------------------------------------------------------
// Block sets (SmallPtrSet<BasicBlock *, 4>: only membership and "any block" are used)

fn luj_has(xs: const i32[:], b: i32) -> bool { for x in xs { if x == b { return true; } } return false; }
fn luj_add(xs: i32[>..<]&, b: i32) { if !luj_has(xs, b) { xs.push(b); } }

// partitionLoopBlocks(L, ForeBlocks, AftBlocks, DT)
fn luj_partition_loop_blocks(l: i32, fore: i32[>..<]&, aft: i32[>..<]&) -> bool {
    let sub = loop_sub(l, 0);
    let sl = loop_latch(sub);
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        if !loop_contains(sub, bb) {
            if dt_dominates_block(DT_DOM, sl, bb) { luj_add(aft, bb); } else { luj_add(fore, bb); }
        }
    }
    let sph = loop_preheader(sub);
    for bb in fore {
        if bb == sph { continue; }
        let t = block_terminator(bb);
        for j in term_nsucc(t) { if !luj_has(fore, term_succ(t, j)) { return false; } }
    }
    return true;
}

// processHeaderPhiOperands(Header, Latch, AftBlocks, Visit): visit 0 = moveHeaderPhiOperandsToForeBlocks (move to
// luj_insert_loc), 1 = isSafeToUnrollAndJam's check
var luj_visited = hm_new();
var luj_aft: i32[>..<];
var luj_sub: i32 = -1;
var luj_insert_loc: i32 = -1;
recursive fn luj_process_instr(i: i32, visit: i64) -> bool {
    if hm_has(luj_visited, i as u64) { return true; }
    hm_put(luj_visited, i as u64, 1);
    if luj_has(luj_aft, inst_parent(i)) {
        for k in nops(i) {
            let o = op(i, k);
            if o >= 0 && is_inst(o) { if !luj_process_instr(o, visit) { return false; } }
        }
    }
    if visit == 0 {
        if luj_has(luj_aft, inst_parent(i)) { inst_move_before(i, luj_insert_loc); }
        return true;
    }
    if loop_contains(luj_sub, inst_parent(i)) { return false; }
    if luj_has(luj_aft, inst_parent(i)) {
        if iop(i) == OP_PHI { return false; }
        if inst_may_have_side_effects(i) || inst_may_read_or_write_memory(i) { return false; }
    }
    return true;
}
fn luj_process_header_phi_operands(header: i32, latch: i32, visit: i64) -> bool {
    hm_clear(luj_visited);
    var p = block_first(header);
    while p >= 0 && iop(p) == OP_PHI {
        let v = phi_value_for_block(p, latch);
        if v >= 0 && is_inst(v) { if !luj_process_instr(v, visit) { return false; } }
        p = inst_next(p);
    }
    return true;
}

// hasIterationCountInvariantInParent(InnerLoop, SE)
fn luj_iteration_count_invariant_in_parent(il: i32) -> bool {
    let ol = loop_parent(il);
    if ol < 0 { return true; }
    let ec = sc_get_exit_count(il, loop_latch(il), BTC_EXACT, false);
    if sc_is_cnc(ec) || ty_kind(sc_ty(ec)) != TK_INT { return false; }
    return sc_is_loop_invariant(ec, ol);
}

// getLoadsAndStores(Blocks, MemInstr)
fn luj_get_loads_and_stores(bbs: const i32[:], out: i32[>..<]&) -> bool {
    for bb in bbs {
        var i = block_first(bb);
        while i >= 0 {
            let o = iop(i);
            if o == OP_LOAD || o == OP_STORE {
                if (insts[inst_of(i)].bits & 1) != 0 || insts[inst_of(i)].ord != 0 { return false; }
                out.push(i);
            } else if inst_may_read_or_write_memory(i) { return false; }
            i = inst_next(i);
        }
    }
    return true;
}

// preservesForwardDependence / preservesBackwardDependence (on the last depends() result)
fn luj_preserves_forward(unroll_level: i64, jam_level: i64) -> bool {
    for d in unroll_level + 1..jam_level + 1 {
        let jd = da_direction(d);
        if jd == DV_LT { return true; }
        if (jd & DV_GT) != 0 { return false; }
    }
    return true;
}
fn luj_preserves_backward(unroll_level: i64, jam_level: i64, seq: bool) -> bool {
    for d in unroll_level + 1..jam_level + 1 {
        let jd = da_direction(d);
        if jd == DV_GT { return true; }
        if (jd & DV_LT) != 0 { return false; }
    }
    return seq;
}

// checkDependency(Src, Dst, UnrollLevel, JamLevel, Sequentialized, DI)
fn luj_check_dependency(src: i32, dst: i32, unroll_level: i64, jam_level: i64, seq: bool) -> bool {
    if src == dst { return true; }
    if iop(src) == OP_LOAD && iop(dst) == OP_LOAD { return true; }
    da_depends(src, dst, false);
    if da_res_kind == 0 { return true; }
    if da_res_kind == 1 { return false; }
    for d in 1..unroll_level { if (da_direction(d) & DV_EQ) == 0 { return true; } }
    let ud = da_direction(unroll_level);
    if ud == DV_EQ { return true; }
    if (ud & DV_LT) != 0 && !luj_preserves_forward(unroll_level, jam_level) { return false; }
    if (ud & DV_GT) != 0 && !luj_preserves_backward(unroll_level, jam_level, seq) { return false; }
    return true;
}

// The per-loop Fore / Aft block sets of isSafeToUnrollAndJam (ForeBlocksMap / AftBlocksMap): runs in luj_sets
var luj_set_loop: i32[>..<];
var luj_set_fore_at: i64[>..<];
var luj_set_fore_n: i64[>..<];
var luj_set_aft_at: i64[>..<];
var luj_set_aft_n: i64[>..<];
var luj_sets: i32[>..<];

// checkDependencies(Root, SubLoopBlocks, ForeBlocksMap, AftBlocksMap, DI, LI)
fn luj_check_dependencies(root: i32, sub_blocks: const i32[:]) -> bool {
    // AllBlocks: the Fore sets in preorder, the SubLoop blocks, the Aft sets in preorder (runs of luj_all)
    var all: i32[>..<] = [];
    var all_at: i64[>..<] = [];
    var all_n: i64[>..<] = [];
    var pre: i32[>..<] = [];
    loop_loops_in_preorder(root, pre);
    for l in pre {
        for k in luj_set_loop.len {
            if luj_set_loop[k] != l { continue; }
            all_at.push(all.len); all_n.push(luj_set_fore_n[k]);
            for j in luj_set_fore_n[k] { all.push(luj_sets[luj_set_fore_at[k] + j]); }
        }
    }
    all_at.push(all.len); all_n.push(sub_blocks.len);
    for b in sub_blocks { all.push(b); }
    for l in pre {
        for k in luj_set_loop.len {
            if luj_set_loop[k] != l { continue; }
            all_at.push(all.len); all_n.push(luj_set_aft_n[k]);
            for j in luj_set_aft_n[k] { all.push(luj_sets[luj_set_aft_at[k] + j]); }
        }
    }
    let depth = loop_depth(root);
    var earlier: i32[>..<] = [];
    var cur: i32[>..<] = [];
    for s in all_at.len {
        cur.clear();
        if !luj_get_loads_and_stores(all[all_at[s]..all_at[s] + all_n[s]], cur) { return false; }
        if all_n[s] == 0 { fatal("internal: LoopUnrollAndJam: an empty block set (Blocks.begin() of an empty set)"); }
        let cl = li_loop_for(all[all_at[s]]);
        let cdepth = loop_depth(cl);
        for e in earlier {
            let ed = loop_depth(li_loop_for(inst_parent(e)));
            let common = if ed < cdepth { ed } else { cdepth };
            for x in cur { if !luj_check_dependency(e, x, depth, common, false) { return false; } }
        }
        for i in cur.len {
            for j in i..cur.len {
                if !luj_check_dependency(cur[i], cur[j], depth, cdepth, true) { return false; }
            }
        }
        for x in cur { earlier.push(x); }
    }
    return true;
}

// isEligibleLoopForm(Root)
fn luj_is_eligible_loop_form(root: i32) -> bool {
    if loop_nsubs(root) != 1 { return false; }
    var l = root;
    while l >= 0 {
        if !loop_is_simplify_form(l) { return false; }
        if !lver_is_rotated_form(l) { return false; }
        if cu_has_address_taken(loop_header(l)) { return false; }
        let n = loop_nsubs(l);
        if n == 0 { return true; }
        if n != 1 { return false; }
        if loop_exit_block(l) < 0 { return false; }
        if loop_exiting_block(l) < 0 { return false; }
        l = loop_sub(l, 0);
    }
    return true;
}

fn luj_innermost(l0: i32) -> i32 { var l = l0; while loop_nsubs(l) != 0 { l = loop_sub(l, 0); } return l; }

// isSafeToUnrollAndJam(L, SE, DT, DI, LI)
fn luj_is_safe(l: i32) -> bool {
    if !luj_is_eligible_loop_form(l) { return false; }
    let jam = luj_innermost(l);
    var sub_blocks: i32[>..<] = [];
    for k in loop_nblocks(jam) { luj_add(sub_blocks, loop_block(jam, k)); }
    luj_set_loop.clear(); luj_set_fore_at.clear(); luj_set_fore_n.clear(); luj_set_aft_at.clear(); luj_set_aft_n.clear(); luj_sets.clear();
    var pre: i32[>..<] = [];
    loop_loops_in_preorder(l, pre);
    var aft_l: i32[>..<] = [];
    for x in pre {
        if x == jam { break; }
        var fore: i32[>..<] = [];
        var aft: i32[>..<] = [];
        let ok = luj_partition_loop_blocks(x, fore, aft);
        luj_set_loop.push(x);
        luj_set_fore_at.push(luj_sets.len); luj_set_fore_n.push(fore.len);
        for b in fore { luj_sets.push(b); }
        luj_set_aft_at.push(luj_sets.len); luj_set_aft_n.push(aft.len);
        for b in aft { luj_sets.push(b); }
        if x == l { for b in aft { aft_l.push(b); } }
        if !ok { return false; }
    }
    if aft_l.len != 1 { return false; }
    for x in pre { if !luj_iteration_count_invariant_in_parent(x) { return false; } }
    if lir_any_block_may_throw(l) { return false; }
    luj_aft.clear();
    for b in aft_l { luj_aft.push(b); }
    luj_sub = loop_sub(l, 0);
    if !luj_process_header_phi_operands(loop_header(l), loop_latch(l), 1) { return false; }
    if !luj_check_dependencies(l, sub_blocks) { return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// UnrollAndJamLoop

fn luj_new_uncond_br(dest: i32, before: i32) { inst_insert_before(create_inst(OP_BR, T_VOID, [dest]), before); }

// updatePHIBlocksAndValues(BB, OldBB, NewBB, LastValueMap)
fn luj_update_phi_blocks_and_values(bb: i32, old: i32, nw: i32, lvm: i32) {
    var p = block_first(bb);
    while p >= 0 && iop(p) == OP_PHI {
        for b in nops(p) {
            if phi_block(p, b) == old {
                let ov = phi_value(p, b);
                let lv = vmm_get(lvm, ov);
                if lv >= 0 { set_op(p, b, lv); }
                phi_set_block(p, b, nw);
                break;
            }
        }
        p = inst_next(p);
    }
}

// movePHIs(Src, Dest)
fn luj_move_phis(src: i32, dest: i32) {
    let ip = first_non_phi(dest);
    while block_first(src) >= 0 && iop(block_first(src)) == OP_PHI {
        let p = block_first(src);
        if ip >= 0 { inst_move_before(p, ip); } else { fatal("internal: LoopUnrollAndJam: movePHIs into a block with no non-PHI"); }
    }
}

// MergeBlockSuccessorsIntoGivenBlocks(MergeBlocks, L, DTU, LI): MergeBlocks is a SmallPtrSet<BasicBlock *, 16>
// (small: begin() is the first slot, erase moves the last element into the hole)
fn luj_merge_block_successors(mb: i32[>..<]&, l: i32) {
    fn erase(mb: i32[>..<]&, b: i32) {
        for k in mb.len {
            if mb[k] == b { mb[k] = mb[mb.len - 1]; mb.pop(); return; }
        }
    }
    while mb.len > 0 {
        let bb = mb[0];
        let dest = cu_single_succ(bb);
        if dest >= 0 && (l < 0 || loop_contains(l, dest)) {
            if ul_merge_block_into_predecessor(dest, true) { erase(mb, dest); }
            else { erase(mb, bb); }
        } else {
            erase(mb, bb);
        }
    }
}

// UnrollAndJamLoop(L, Count, TripCount, TripMultiple, UnrollRemainder, LI, SE, DT, AC, TTI, ORE, EpilogueLoop)
fn luj_unroll_and_jam_loop(l0: i32, count: i64, trip_count: i64, trip_multiple: i64, unroll_remainder: bool) -> i64 {
    var l = l0;
    let header = loop_header(l);
    let fv = block_func(header);
    let sub = loop_sub(l, 0);
    if trip_count == 0 && count < 2 { return LUR_UNMODIFIED; }
    let complete = count == trip_count;
    if trip_multiple % count != 0 {
        let ok, rl, unroll_rem = unroll_runtime_loop_remainder(l, count, false, true, unroll_remainder, false, true,
                                                               lu_flag_uint("scev-cheap-expansion-budget", 4), true,
                                                               false, 0, BP_UNKNOWN);
        if !ok { return LUR_UNMODIFIED; }
        if rl >= 0 && unroll_rem {
            let ro = UnrollLoopOpts { count: count - 1, force: false, allow_expensive_trip_count: false, unroll_remainder: false,
                                      runtime: false, forget_all_scev: false, heart: -1, scev_budget: lu_flag_uint("scev-cheap-expansion-budget", 4),
                                      runtime_multi_exit: false, add_accumulators: false };
            unroll_loop_no_runtime(rl, ro, true);
        }
    }
    sc_forget_loop(l);
    sc_forget_block_and_loop_dispositions_all();
    if flag_str("pass-remarks") == "loop-unroll-and-jam" {
        // OptimizationRemark(DEBUG_TYPE, "FullyUnrolled" / "PartialUnrolled", L->getStartLoc(), L->getHeader())
        var r: u8[>..] = [];
        r.append("remark: ");
        let dl = loop_start_loc(l);
        if dl < 0 { r.append("<unknown>:0:0"); }
        else { r.append(di_str(di_scope_file(dil_scope(dl)), "filename")); r.append(str(":", dil_line(dl), ":", dil_col(dl))); }
        if complete { r.append(str(": completely unroll and jammed loop with ", trip_count, " iterations\n")); }
        else if trip_multiple != 1 { r.append(str(": unroll and jammed loop by a factor of ", count, " with ", trip_multiple, " trips per branch\n")); }
        else { r.append(str(": unroll and jammed loop by a factor of ", count, " with run-time trip count\n")); }
        errbuf.append(r);
    }
    if func_subprogram(fv) >= 0 && di_debug_info_for_profiling(func_subprogram(fv)) { fatal("LoopUnrollAndJam: FS discriminators (debug-info-for-profiling) are not ported yet"); }
    let preheader = loop_preheader(l);
    let latch = loop_latch(l);
    let bi = block_terminator(latch);
    let cont_on_true = loop_contains(l, term_succ(bi, 0));
    let loop_exit = term_succ(bi, if cont_on_true { 1 } else { 0 });
    let sub_cont_on_true = loop_contains(sub, term_succ(block_terminator(loop_latch(sub)), 0));
    var sub_blocks: i32[>..<] = [];
    for k in loop_nblocks(sub) { luj_add(sub_blocks, loop_block(sub, k)); }
    var fore: i32[>..<] = [];
    var aft: i32[>..<] = [];
    luj_partition_loop_blocks(l, fore, aft);
    var fore_first: i32[>..<] = [];
    var fore_last: i32[>..<] = [];
    var sub_first: i32[>..<] = [];
    var sub_last: i32[>..<] = [];
    var aft_first: i32[>..<] = [];
    var aft_last: i32[>..<] = [];
    fore_first.push(header);
    fore_last.push(loop_preheader(sub));
    sub_first.push(loop_header(sub));
    sub_last.push(loop_exiting_block(sub));
    aft_first.push(loop_exit_block(sub));
    aft_last.push(loop_exiting_block(l));
    let lvm_mark = vmm_mark();
    let lvm = vmm_new();     // LastValueMap
    luj_aft.clear();
    for b in aft { luj_aft.push(b); }
    luj_insert_loc = block_terminator(fore_last[0]);
    luj_process_header_phi_operands(header, latch, 0);
    var rpo: i32[>..<] = [];
    loop_blocks_rpo(l, rpo);
    for it in 1..count {
        var new_blocks: i32[>..<] = [];
        var prev = hm_new();      // PrevItValueMap
        var nl_o: i32[>..<] = [];
        var nl_n: i32[>..<] = [];
        nl_o.push(l); nl_n.push(l);
        nl_o.push(sub); nl_n.push(sub);
        var suffix: u8[>..] = [];
        format(suffix, ".", it);
        for bb in rpo {
            let vmark = vmm_mark();
            let vm = vmm_new();
            let nb = clone_basic_block_insert(bb, vm, suffix, -1, false);
            add_cloned_block_to_loop_info(bb, nb, nl_o, nl_n);
            if luj_has(fore, bb) {
                if bb == fore_first[0] { fore_first.push(nb); }
                if bb == fore_last[0] { fore_last.push(nb); }
            } else if luj_has(sub_blocks, bb) {
                if bb == sub_first[0] { sub_first.push(nb); }
                if bb == sub_last[0] { sub_last.push(nb); }
            } else if luj_has(aft, bb) {
                if bb == aft_first[0] { aft_first.push(nb); }
                if bb == aft_last[0] { aft_last.push(nb); }
            } else {
                fatal("internal: LoopUnrollAndJam: BB being cloned should be in Fore/Sub/Aft");
            }
            let last = vmm_get(lvm, bb);
            hm_put(prev, nb as u64, (if it == 1 { bb } else { last }) as i64);
            vmm_set(lvm, bb, nb);
            var e = vmm_first(vm);
            while e >= 0 {
                let k = vmm_ent_key(e);
                if !vmm_is_md_key(k) {
                    let v = vmm_ent_val(e);
                    let lv = vmm_get(lvm, k);
                    hm_put(prev, v as u64, (if it == 1 { k } else { lv }) as i64);
                    vmm_set(lvm, k, v);
                }
                e = vmm_next(e);
            }
            new_blocks.push(nb);
            if bb == fore_first[0] { dt_add_new_block(fv, DT_DOM, nb, fore_last[it - 1]); }
            else if bb == sub_first[0] { dt_add_new_block(fv, DT_DOM, nb, sub_last[it - 1]); }
            else if bb == aft_first[0] { dt_add_new_block(fv, DT_DOM, nb, aft_last[it - 1]); }
            else {
                let idom = dt_idom(DT_DOM, bb);
                let m = vmm_get(lvm, idom);
                if m < 0 { fatal("internal: LoopUnrollAndJam: the idom of a cloned block has no clone"); }
                dt_add_new_block(fv, DT_DOM, nb, m);
            }
            vmm_release(vmark);
        }
        remap_instructions_in_blocks(new_blocks, lvm);
        for nb in new_blocks {
            var i = block_first(nb);
            while i >= 0 { if inst_iid(i) == IID_assume { ac_register_assumption(i); } i = inst_next(i); }
        }
        var p = block_first(fore_first[it]);
        while p >= 0 && iop(p) == OP_PHI {
            let np = inst_next(p);
            let ov = phi_value_for_block(p, aft_last[it]);
            if ov < 0 { fatal("internal: LoopUnrollAndJam: should have incoming edge from Aft[It]"); }
            var nv = ov;
            let pv = hm_get(prev, ov as u64, -1);
            if pv >= 0 { nv = pv as i32; }
            if nops(p) != 2 { fatal("internal: LoopUnrollAndJam: a header PHI without two incoming values"); }
            phi_set_block(p, 0, fore_last[it - 1]);
            set_op(p, 0, nv);
            phi_remove_incoming(p, 1);
            p = np;
        }
    }
    luj_update_phi_blocks_and_values(loop_exit, aft_last[0], aft_last[aft_last.len - 1], lvm);
    term_set_succ(block_terminator(fore_last[fore_last.len - 1]), 0, sub_first[0]);
    if complete {
        while block_first(fore_first[0]) >= 0 && iop(block_first(fore_first[0])) == OP_PHI {
            let p = block_first(fore_first[0]);
            rauw(p, phi_value_for_block(p, preheader));
            inst_erase_from_parent(p);
        }
    } else {
        luj_update_phi_blocks_and_values(fore_first[0], aft_last[0], aft_last[aft_last.len - 1], lvm);
    }
    vmm_release(lvm_mark);
    for it in 1..count { term_set_succ(block_terminator(fore_last[it - 1]), 0, fore_first[it]); }
    let st = block_terminator(sub_last[sub_last.len - 1]);
    term_set_succ(st, if sub_cont_on_true { 0 } else { 1 }, sub_first[0]);
    term_set_succ(st, if sub_cont_on_true { 1 } else { 0 }, aft_first[0]);
    block_replace_phi_uses_with(sub_first[0], fore_last[0], fore_last[fore_last.len - 1]);
    block_replace_phi_uses_with(sub_first[0], sub_last[0], sub_last[sub_last.len - 1]);
    for it in 1..count {
        let t = block_terminator(sub_last[it - 1]);
        luj_new_uncond_br(sub_first[it], t);
        inst_erase_from_parent(t);
        block_replace_phi_uses_with(sub_first[it], fore_last[it], fore_last[fore_last.len - 1]);
        block_replace_phi_uses_with(sub_first[it], sub_last[it], sub_last[sub_last.len - 1]);
        luj_move_phis(sub_first[it], sub_first[0]);
    }
    let at = block_terminator(aft_last[aft_last.len - 1]);
    if complete {
        luj_new_uncond_br(loop_exit, at);
        inst_erase_from_parent(at);
    } else {
        term_set_succ(at, if cont_on_true { 0 } else { 1 }, fore_first[0]);
    }
    block_replace_phi_uses_with(aft_first[0], sub_last[0], sub_last[sub_last.len - 1]);
    for it in 1..count {
        let t = block_terminator(aft_last[it - 1]);
        luj_new_uncond_br(aft_first[it], t);
        inst_erase_from_parent(t);
        block_replace_phi_uses_with(aft_first[it], sub_last[it], sub_last[sub_last.len - 1]);
        luj_move_phis(aft_first[it], aft_first[0]);
    }
    dtu_begin(fv, true, false, true);
    if count != 1 {
        var ups: DTUpdate[>..<] = [];
        ups.push(DTUpdate { kind: DT_DELETE, from: fore_last[0], to: sub_first[0] });
        ups.push(DTUpdate { kind: DT_DELETE, from: sub_last[0], to: aft_first[0] });
        ups.push(DTUpdate { kind: DT_INSERT, from: fore_last[fore_last.len - 1], to: sub_first[0] });
        ups.push(DTUpdate { kind: DT_INSERT, from: sub_last[sub_last.len - 1], to: aft_first[0] });
        dtu_apply_updates_permissive(ups);
    }
    var mb: i32[>..<] = [];
    for b in fore_last { luj_add(mb, b); }
    for b in sub_last { luj_add(mb, b); }
    for b in aft_last { luj_add(mb, b); }
    // Above 16 blocks the SmallPtrSet iterates in pointer-hash order; the IR it produces does not depend on the
    // order (each block's single-successor chain ends up merged into the chain's first block either way), so the
    // small-set order is used throughout.
    luj_merge_block_successors(mb, l);
    dtu_end();
    var blocks: i32[>..<] = [];
    for k in loop_nblocks(l) { blocks.push(loop_block(l, k)); }
    if complete {
        li_erase_loop(l);
        l = -1;
    }
    var sbs: i32[>..<] = [];
    for k in loop_nblocks(sub) { sbs.push(loop_block(sub, k)); }
    simplify_loop_after_unroll(sub, true, sbs, false);
    simplify_loop_after_unroll(l, !complete && count > 1, blocks, false);
    return if complete { LUR_FULL } else { LUR_PARTIAL };
}

// ---------------------------------------------------------------------------------------------
// The pass

// hasAnyUnrollPragma(L, Prefix)
fn luj_has_any_unroll_pragma(l: i32, prefix: const u8[:]) -> bool {
    let lid = loop_id(l);
    if lid < 0 { return false; }
    for k in 1..mds[lid].nops as i64 {
        let m = md_op(lid, k);
        if m < 0 || !md_is_node(m) { continue; }
        if mds[m].nops < 1 { fatal("internal: LoopUnrollAndJam: a loop option node with no operands"); }
        let s = md_op(m, 0);
        if s < 0 || mds[s].kind != MK_STRING { continue; }
        if starts_with(sbytes(mds[s].extra), prefix) { return true; }
    }
    return false;
}

// unrollAndJamCountPragmaValue(L)
fn luj_count_pragma_value(l: i32) -> i64 {
    let md = lmd_unroll_md(l, "llvm.loop.unroll_and_jam.count");
    if md < 0 { return 0; }
    let o = md_op(md, 1);
    return (cint_lo(mds[o].extra) as i64) & LUJ_UINT_MAX;
}

// getUnrollAndJammedLoopSize(LoopSize, UP)
fn luj_jammed_size(size: i64, up: UnrollPrefs) -> i64 { ((size - up.be_insns) & LUJ_UINT_MAX) * up.count + up.be_insns }

// computeUnrollAndJamCount(L, SubLoop, TTI, DT, LI, AC, SE, EphValues, ORE, OuterTripCount, OuterTripMultiple,
// OuterUCE, InnerTripCount, InnerLoopSize, UP, PP)
fn luj_compute_count(l: i32, sub: i32, otc: i64, otm: i64, ou: UnrollCostEst, itc: i64, inner_size: i64, up: UnrollPrefs&, pp: PeelPrefs&) -> bool {
    let outer_size = ou.loop_size & LUJ_UINT_MAX;
    compute_unroll_count(l, otc, 0, false, otm, ou, up, pp);
    let user = flag_given("unroll-and-jam-count");
    if user {
        up.count = lu_flag_uint("unroll-and-jam-count", 0);
        up.force = true;
        if up.allow_remainder && luj_jammed_size(outer_size, up) < up.threshold && luj_jammed_size(inner_size, up) < up.unroll_and_jam_inner_threshold { return true; }
    }
    let pc = luj_count_pragma_value(l);
    if pc > 0 {
        up.count = pc;
        up.runtime = true;
        up.force = true;
        if (up.allow_remainder || otm % pc == 0) && luj_jammed_size(outer_size, up) < up.threshold && luj_jammed_size(inner_size, up) < up.unroll_and_jam_inner_threshold { return true; }
    }
    let pragma_enable = lmd_unroll_md(l, "llvm.loop.unroll_and_jam.enable") >= 0;
    let explicit_count = pc > 0 || user;
    let explicit_uaj = pragma_enable || explicit_count;
    if explicit_uaj { up.unroll_and_jam_inner_threshold = lu_flag_uint("pragma-unroll-and-jam-threshold", 1024); }
    if !up.allow_remainder && luj_jammed_size(inner_size, up) >= up.unroll_and_jam_inner_threshold {
        up.count = 0;
        return false;
    }
    if !explicit_count && up.allow_remainder {
        while up.count != 0 && luj_jammed_size(inner_size, up) >= up.unroll_and_jam_inner_threshold { up.count--; }
    }
    if explicit_uaj { return true; }
    if itc != 0 && ((inner_size * itc) & LUJ_UINT_MAX) < up.threshold {
        up.count = 0;
        return false;
    }
    if loop_nblocks(sub) != 1 {
        up.count = 0;
        return false;
    }
    var ninv: i64 = 0;
    for k in loop_nblocks(sub) {
        var i = block_first(loop_block(sub, k));
        while i >= 0 {
            if iop(i) == OP_LOAD {
                let s = sc_get_scev_at_scope(sc_get_scev(op(i, 0)), l);
                if sc_is_loop_invariant(s, l) { ninv++; }
            }
            i = inst_next(i);
        }
    }
    if ninv == 0 {
        up.count = 0;
        return false;
    }
    return false;
}

// tryToUnrollAndJamLoop(L, DT, LI, SE, TTI, AC, DI, ORE, OptLevel)
fn luj_try_loop(l: i32, opt_level: i64) -> i64 {
    var up = gather_unrolling_preferences(l, opt_level, -1, -1, -1, -1, -1, -1);
    var pp = gather_peeling_preferences(l, -1, -1, false);
    let em = has_unroll_and_jam_transformation(l);
    if (em & TM_DISABLE) != 0 { return LUR_UNMODIFIED; }
    if (em & TM_FORCED_BY_USER) != 0 { up.unroll_and_jam = true; }
    if flag_given("allow-unroll-and-jam") { up.unroll_and_jam = flag_bool("allow-unroll-and-jam", false); }
    if flag_given("unroll-and-jam-threshold") { up.unroll_and_jam_inner_threshold = lu_flag_uint("unroll-and-jam-threshold", 60); }
    if !up.unroll_and_jam || up.unroll_and_jam_inner_threshold == 0 { return LUR_UNMODIFIED; }
    if luj_has_any_unroll_pragma(l, "llvm.loop.unroll.") && !luj_has_any_unroll_pragma(l, "llvm.loop.unroll_and_jam.") { return LUR_UNMODIFIED; }
    if !luj_is_safe(l) { return LUR_UNMODIFIED; }
    cm_collect_ephemeral_values(l);
    let sub = loop_sub(l, 0);
    let iu = uce_new(sub, up.be_insns, false);
    let ou = uce_new(l, up.be_insns, false);
    if !uce_can_unroll(iu) || !uce_can_unroll(ou) { return LUR_UNMODIFIED; }
    let inner_size = iu.loop_size & LUJ_UINT_MAX;
    if iu.num_inline_candidates != 0 || ou.num_inline_candidates != 0 { return LUR_UNMODIFIED; }
    if iu.convergence != CK_NONE || ou.convergence != CK_NONE { return LUR_UNMODIFIED; }
    let orig_outer = loop_id(l);
    let orig_sub = loop_id(sub);
    let fa = "llvm.loop.unroll_and_jam.followup_all";
    let o1: const u8[:][2] = [fa, "llvm.loop.unroll_and_jam.followup_remainder_inner"];
    let h1, id1 = make_followup_loop_id(orig_outer, o1, "", false);
    if h1 { lmd_set_loop_id(sub, id1); }
    let latch = loop_latch(l);
    let sl = loop_latch(sub);
    let otc = lu_small_constant_trip_count(l, latch);
    let otm = lu_small_constant_trip_multiple(l, latch);
    let itc = lu_small_constant_trip_count(sub, sl);
    let explicit = luj_compute_count(l, sub, otc, otm, ou, itc, inner_size, up, pp);
    if up.count <= 1 { return LUR_UNMODIFIED; }
    if otc != 0 && up.count > otc { up.count = otc; }
    let r = luj_unroll_and_jam_loop(l, up.count, otc, otm, up.unroll_remainder);
    // EpilogueOuterLoop stays nullptr (see the header)
    let o3: const u8[:][2] = [fa, "llvm.loop.unroll_and_jam.followup_inner"];
    let h3, id3 = make_followup_loop_id(orig_outer, o3, "", false);
    if h3 { lmd_set_loop_id(sub, id3); } else { lmd_set_loop_id(sub, orig_sub); }
    if r == LUR_PARTIAL {
        let o4: const u8[:][2] = [fa, "llvm.loop.unroll_and_jam.followup_outer"];
        let h4, id4 = make_followup_loop_id(orig_outer, o4, "", false);
        if h4 {
            lmd_set_loop_id(l, id4);
            return r;
        }
    }
    if r != LUR_FULL && explicit { loop_set_already_unrolled(l); }
    return r;
}

// appendLoopsToWorklist(LN.getLoops(), Worklist) into a SmallPriorityWorklist; pops come from the back
fn luj_build_worklist(root: i32, out: i32[>..<]&) {
    var loops: i32[>..<] = [];   // LoopNest::getLoops: breadth_first(&Root)
    loops.push(root);
    var h: i64 = 0;
    while h < loops.len { let x = loops[h]; h++; for k in loop_nsubs(x) { loops.push(loop_sub(x, k)); } }
    var v: i32[>..<] = [];
    var idx = hm_new();
    for r in loops {
        var pre: i32[>..<] = [];
        var wl: i32[>..<] = [];
        wl.push(r);
        while wl.len > 0 {
            let x = wl.pop();
            for k in loop_nsubs(x) { wl.push(loop_sub(x, k)); }
            pre.push(x);
        }
        let start = v.len;
        for x in pre { v.push(x); }
        var i = v.len - 1;
        while i >= start {
            let x = v[i];
            let at = hm_get(idx, x as u64, -1);
            if at < 0 { hm_put(idx, x as u64, i); }
            else if at < start { v[at] = -1; hm_put(idx, x as u64, i); }
            else { v[i] = -1; }
            i--;
        }
    }
    for x in v { out.push(x); }
}

// LoopUnrollAndJamPass::run(LN, AM, AR, U)
fn loop_unroll_and_jam_run(root: i32, use_mssa: bool) -> u32 {
    let fv = block_func(loop_header(root));
    aa_begin(fv);
    var wl: i32[>..<] = [];
    luj_build_worklist(root, wl);
    var did = false;
    while wl.len > 0 {
        let l = wl.pop();
        if l < 0 { continue; }
        let r = luj_try_loop(l, 2);
        if r != LUR_UNMODIFIED { did = true; }
        if r == LUR_FULL {
            if l == root { lpm_mark_loop_as_deleted(l); }
        }
    }
    if !did { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
}
