// instrprof_promote: the counter register promotion of the instrprof lowering (-do-counter-promotion). Port of
// llvm/lib/Transforms/Instrumentation/InstrProfiling.cpp (InstrLowerer::promoteCounterLoadStores, makeAtomic,
// PGOCounterPromoter: isPromotionPossible, getMaxNumOfPromotionsInLoop, promoteCandidates, run;
// PGOCounterPromoterHelper::doExtraRewritesBeforeFinalDeletion) with LoadAndStorePromoter::run
// (llvm/lib/Transforms/Utils/SSAUpdater.cpp) for its one load / store pair in one block, and
// LoopInfoBase::getLoopsInPreorder (llvm/include/llvm/Support/GenericLoopInfoImpl.h).
// With InstrProfOptions::UseBFIInPromotion (the CS-PGO pipelines) the promotions follow a fresh BFI.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import domtree;
import loopinfo;
import sroa;
import ssaupdater;
import clone_function;
import gcov;
import bpi;
import bfi;
import psi;
import tli;
import instrprof;

// LoopToCandidates: (loop, load, store) in insertion order; a promoted candidate has load = -1
var ipp_loop: i32[>..<];
var ipp_ld: i32[>..<];
var ipp_st: i32[>..<];
var ipp_total_promoted: i64 = 0;   // TotalCountersPromoted (per lowering)
var ipp_bfi: bool = false;          // a BFI is used (UseBFIInPromotion)

fn ipp_ncands(l: i32) -> i64 { var n: i64 = 0; for x in ipp_loop { if x == l { n++; } } return n; }
fn ipp_add(l: i32, ld: i32, st: i32) { ipp_loop.push(l); ipp_ld.push(ld); ipp_st.push(st); }

// makeAtomic(Load, Store)
fn ipp_make_atomic(ld: i32, st: i32) {
    let add = op(st, 0);
    if !is_inst(add) || iop(add) != OP_ADD { fatal("internal: instrprof: a promotion candidate store of something other than an add"); }
    let addend = op(add, 1);
    ipl_irb_before(ld);
    ipl_atomicrmw(1, op(st, 1), addend);
    inst_erase_from_parent(st);
    inst_erase_from_parent(add);
    inst_erase_from_parent(ld);
}

// isPromotionPossible(LP, LoopExitBlocks)
fn ipp_promotion_possible(l: i32, exits: const i32[:]) -> bool {
    for e in exits { if iop(block_terminator(e)) == OP_CATCHSWITCH { return false; } }
    if !loop_has_dedicated_exits(l) { return false; }
    return loop_preheader(l) >= 0;
}

// getMaxNumOfPromotionsInLoop(LP) (BFI = nullptr). Recursive over the exit blocks' loops: the target loops
// sit on the shared stack ipp_stk (no growable local may live across the recursive call).
var ipp_stk: i32[>..<];
var ipp_tmp: i32[>..<];
fn ipp_promotion_possible_l(l: i32) -> bool {
    ipp_tmp.clear();
    loop_exit_blocks(l, ipp_tmp);
    return ipp_promotion_possible(l, ipp_tmp[..]);
}
fn ipp_num_exiting(l: i32) -> i64 { ipp_tmp.clear(); loop_exiting_blocks(l, ipp_tmp); return ipp_tmp.len; }
fn ipp_push_targets(l: i32) -> i64 {
    ipp_tmp.clear();
    loop_exit_blocks(l, ipp_tmp);
    var n: i64 = 0;
    for e in ipp_tmp { let tl = li_loop_for(e); if tl >= 0 { ipp_stk.push(tl); n++; } }
    return n;
}
recursive fn ipp_max_promotions(l: i32) -> i64 {
    if !ipp_promotion_possible_l(l) { return 0; }
    if ipp_bfi { return 0xFFFFFFFF; }
    let nexiting = ipp_num_exiting(l);
    let per_loop = flag_int("max-counter-promotions-per-loop", 20);
    if nexiting == 1 { return per_loop; }
    if nexiting > flag_int("speculative-counter-promotion-max-exiting", 3) { return 0; }
    if flag_bool("speculative-counter-promotion-to-loop", false) { return per_loop; }
    var maxp = per_loop;
    let base = ipp_stk.len;
    let n = ipp_push_targets(l);
    for k in n {
        let tl = ipp_stk[base + k];
        let for_target = ipp_max_promotions(tl);
        let pending = ipp_ncands(tl);
        let m = (if for_target > pending { for_target } else { pending }) - pending;
        if m < maxp { maxp = m; }
    }
    ipp_stk.resize(base);
    return maxp;
}

// PGOCounterPromoter(LoopToCands, L, LI, BFI = nullptr, IsAtomic).run(&TotalCountersPromoted)
fn ipp_promote_loop(l: i32, is_atomic: bool) {
    var exits_all: i32[>..<] = [];
    loop_exit_blocks(l, exits_all);
    var exits: i32[>..<] = [];
    var ipts: i32[>..<] = [];
    if ipp_promotion_possible(l, exits_all[..]) {
        for e in exits_all {
            if position(exits, e) >= 0 { continue; }
            var coro = false;
            each_pred(e) { p => if gcv_presplit_coro_suspend_exit_edge(p, e) { coro = true; } };
            if coro { continue; }
            exits.push(e);
            ipts.push(gcv_first_insertion_pt(e));
        }
    }
    ipp_promote_candidates(l, exits[..], ipts[..], is_atomic);
    if is_atomic {
        for k in ipp_loop.len {
            if ipp_loop[k] == l && ipp_ld[k] >= 0 && ipp_st[k] >= 0 { ipp_make_atomic(ipp_ld[k], ipp_st[k]); }
        }
    }
}

// promoteCandidates
fn ipp_promote_candidates(l: i32, exits: const i32[:], ipts: const i32[:], is_atomic: bool) {
    if exits.len == 0 { return; }
    if flag_bool("skip-ret-exit-block", true) {
        for e in exits { if iop(block_terminator(e)) == OP_RET { return; } }
    }
    let maxp = ipp_max_promotions(l);
    if maxp == 0 { return; }
    let ph = loop_preheader(l);
    let max_total = flag_int("max-counter-promotions", -1);
    var promoted: i64 = 0;
    let n0 = ipp_loop.len;
    for k in n0 {
        if ipp_loop[k] != l { continue; }
        let ld = ipp_ld[k];
        let st = ipp_st[k];
        if ipp_bfi {
            let ok, ic = bfi_block_profile_count(inst_parent(ld));
            if !ok { continue; }
            let pok, pc = bfi_block_profile_count(ph);
            if pok && pc * 3 >= ic * 2 { continue; }
        }
        // PGOCounterPromoterHelper(L, S, SSA, Init = 0, PH, ...): LoadAndStorePromoter({L, S}, SSA)
        ssa_init(vals[ld].ty, val_name(ld));
        ssa_add_available_value(ph, c_int(vals[ld].ty, 0));
        // LoadAndStorePromoter::run({L, S}): one block, the load first
        let bb = inst_parent(ld);
        if inst_parent(st) != bb { fatal("internal: instrprof: a promotion candidate load and store in different blocks"); }
        ssa_add_available_value(bb, op(st, 0));
        var nv = ssa_get_value_in_middle_of_block(bb);
        if nv == ld { nv = c_poison(vals[ld].ty); }
        rauw(ld, nv);
        // doExtraRewritesBeforeFinalDeletion
        for j in exits.len {
            let e = exits[j];
            let live_in = ssa_get_value_in_middle_of_block(e);
            var addr = op(st, 1);
            let ty = vals[live_in].ty;
            ipl_irb_before(ipts[j]);
            if is_inst(addr) && iop(addr) == OP_INTTOPTR {
                let bias = op(addr, 0);
                if !is_inst(bias) || iop(bias) != OP_ADD { fatal("internal: instrprof: a relocated counter address that is not an add"); }
                let bi = irb_insert(inst_clone(bias), "", false);
                addr = irb_cast(OP_INTTOPTR, bi, ty_ptr(0), "", false);
            }
            let tl = if flag_bool("iterative-counter-promotion", true) { li_loop_for(e) } else { -1 };
            if (is_atomic && tl < 0) || flag_bool("atomic-counter-update-promoted", false) {
                ipl_atomicrmw(1, addr, live_in);
            } else {
                let old = ipl_load(ty, addr, "pgocount.promoted");
                let nw = irb_binop(OP_ADD, old, live_in, "", false);
                let ns = ipl_store(nw, addr);
                if tl >= 0 { ipp_add(tl, old, ns); }
            }
        }
        // delete the load, then the store
        inst_erase_from_parent(ld);
        inst_erase_from_parent(st);
        ipp_ld[k] = -1;
        ipp_st[k] = -1;
        promoted++;
        if promoted >= maxp { break; }
        ipp_total_promoted++;
        if max_total != -1 && ipp_total_promoted >= max_total { break; }
    }
}

// promoteCounterLoadStores(F): the candidates are (load, store) pairs in program order of lowering
fn ipp_promote_counter_load_stores(f: i32, cand_ld: const i32[:], cand_st: const i32[:], is_atomic: bool) {
    // DominatorTree DT(*F); LoopInfo LI(DT)
    dt_invalidate(f, DT_DOM);
    li_invalidate(f);
    li_get(f);
    ipp_bfi = ipl_opt(2);
    if ipp_bfi {
        // BranchProbabilityInfo(*F, LI, &TLI); BlockFrequencyInfo(*F, BPI, LI)
        tli_cur_fn = f;
        bpi_invalidate(f);
        bfi_invalidate(f);
        bpi_get(f);
        bfi_get(f);
    }
    ipp_loop.clear(); ipp_ld.clear(); ipp_st.clear();
    for k in cand_ld.len {
        let ld = cand_ld[k];
        let st = cand_st[k];
        let pl = li_loop_for(inst_parent(ld));
        if pl < 0 {
            if is_atomic { ipp_make_atomic(ld, st); }
            continue;
        }
        ipp_add(pl, ld, st);
    }
    // LI.getLoopsInPreorder(): the top-level loops in reverse LoopInfo order, each in preorder
    var order: i32[>..<] = [];
    var t = li_ntop(f);
    while t > 0 { t--; loop_loops_in_preorder(li_top(f, t), order); }
    var k = order.len;
    while k > 0 { k--; ipp_promote_loop(order[k], is_atomic); }
    // the CFG did not change, but the cached LoopInfo / DominatorTree (and BPI / BFI) of this function are dropped
    dt_invalidate(f, DT_DOM);
    li_invalidate(f);
    if ipp_bfi { bpi_invalidate(f); bfi_invalidate(f); }
}
