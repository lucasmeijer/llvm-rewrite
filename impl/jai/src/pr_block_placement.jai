// MachineBlockPlacement ("block-placement", Branch Probability Basic Block Placement).
// Ported from llvm/lib/CodeGen/MachineBlockPlacement.cpp: chain building (buildCFGChains, buildLoopChains,
// buildChain, fillWorkLists, markChainSuccessors), successor selection (selectBestSuccessor, collectViableSuccessors,
// hasBetterLayoutPredecessor, isTrellis / getBestTrellisSuccessor / getBestNonConflictingEdges,
// selectBestCandidateBlock, getFirstUnplacedBlock), loop layout (findBestLoopTop with FallThroughGains /
// TopFallThroughFreq / canMoveBottomBlockToTop, findBestLoopExit, rotateLoop, hasViableTopFallthrough,
// collectLoopBlockSet), optimizeBranches and alignBlocks (X86 PrefLoopAlignment 16).
// Tail duplication during placement (TailDupPlacement: precomputeTriangleChains, repeatedlyTailDuplicateBlock,
// maybeTailDuplicateBlock, canTailDuplicateUnplacedPreds, isProfitableToTailDup) uses pr_tail_dup.jai.
// NOT ported yet: profile-driven parts (findDuplicateCandidates, isBestSuccessor,  (rotateLoopWithProfile, cold loop blocks, ext-TSP: all need profile data or flags), and the
// BranchFolder tail merging after placement. Compare against
// `llc -branch-fold-placement=0`.

Mbp_Chain :: struct {
    blocks: [..] Mbb;
    unscheduled_preds: u32;
}

Mbp_Edge :: struct { weight: u64; src: Mbb; dest: Mbb; }

Mbp :: struct {
    chains: [..] Mbp_Chain;
    chain_of: [] s32;              // BlockToChain (-1 = none)
    computed: [] Mbb;              // ComputedEdges: block -> chosen successor (MI_NONE = none)
    computed_dup: [] bool;         //   ... and its ShouldTailDup
    allow_tail_dup: bool;          // allowTailDupPlacement
    td: Td;                        // TailDup (layout mode)
    tail_dup_size: u32;
    // buildChain's PrevUnplacedBlockIt / PrevUnplacedBlockInFilterIt (the removal callback adjusts them)
    prev_unplaced: Mbb;
    prev_unplaced_in_filter: s64;
    block_work_list: [..] Mbb;
    eh_pad_work_list: [..] Mbb;
    preferred_loop_exit: Mbb = MI_NONE;
    // the current BlockFilterSet (loop blocks in block-number order) and its membership; null = no filter
    filter: *[..] Mbb;
    in_filter: [] bool;
}

MBP_PREDECESSOR_LIMIT :: 1000;    // -block-placement-predecessor-limit
MBP_EXIT_BLOCK_BIAS :: 0;         // -block-placement-exit-block-bias
MBP_TAIL_DUP_PLACEMENT_PENALTY :: 2;   // -tail-dup-placement-penalty
MBP_TRIANGLE_CHAIN_COUNT :: 2;    // -triangle-chain-count
X86_PREF_LOOP_ALIGN_LOG2 :: 4;    // setPrefLoopAlignment(Align(16))

mbp_chain :: inline (m: *Mbp, b: Mbb) -> *Mbp_Chain { return *m.chains[m.chain_of[b]]; }
mbp_chain_id :: inline (m: *Mbp, b: Mbb) -> s32 { return m.chain_of[b]; }
mbp_chain_head :: inline (m: *Mbp, c: s32) -> Mbb { return m.chains[c].blocks[0]; }
mbp_chain_tail :: inline (m: *Mbp, c: s32) -> Mbb { bl := m.chains[c].blocks; return bl[bl.count - 1]; }
mbp_in_filter :: inline (m: *Mbp, b: Mbb) -> bool { return m.filter == null || m.in_filter[b]; }

mbp_new_chain :: (m: *Mbp, b: Mbb) -> s32 {
    c: Mbp_Chain; c.blocks.allocator = temp;
    array_add(*c.blocks, b);
    array_add(*m.chains, c);
    id := cast(s32) (m.chains.count - 1);
    m.chain_of[b] = id;
    return id;
}

// BlockChain::merge
mbp_merge :: (m: *Mbp, into: s32, b: Mbb, from: s32) {
    if from < 0 {
        array_add(*m.chains[into].blocks, b);
        m.chain_of[b] = into;
        return;
    }
    for cb: m.chains[from].blocks {
        array_add(*m.chains[into].blocks, cb);
        m.chain_of[cb] = into;
    }
}

bf_mul :: inline (f: u64, p: u32) -> u64 { return bp_scale(p, f); }   // BlockFrequency * BranchProbability

// markBlockSuccessors
mbp_mark_block_successors :: (m: *Mbp, chain: s32, b: Mbb, loop_header: Mbb) {
    for s: mbb(b).succs {
        if !mbp_in_filter(m, s) continue;
        sc := mbp_chain_id(m, s);
        if chain == sc || s == loop_header continue;
        c := *m.chains[sc];
        if c.unscheduled_preds == 0 continue;
        c.unscheduled_preds -= 1;
        if c.unscheduled_preds > 0 continue;
        nb := c.blocks[0];
        if mbb(nb).is_eh_pad array_add(*m.eh_pad_work_list, nb); else array_add(*m.block_work_list, nb);
    }
}
mbp_mark_chain_successors :: (m: *Mbp, chain: s32, loop_header: Mbb) {
    // the chain's block list doesn't change while marking
    for b: m.chains[chain].blocks mbp_mark_block_successors(m, chain, b, loop_header);
}

// collectViableSuccessors: returns AdjustedSumProb
mbp_collect_viable_successors :: (m: *Mbp, b: Mbb, chain: s32, out: *[..] Mbb) -> u32 {
    adjusted: u32 = cast(u32) BP_D;
    for s: mbb(b).succs {
        skip := false;
        if mbb(s).is_eh_pad || !mbp_in_filter(m, s) {
            skip = true;
        } else {
            sc := mbp_chain_id(m, s);
            if sc == chain skip = true;
            else if s != mbp_chain_head(m, sc) continue;
        }
        if skip adjusted = bp_sub(adjusted, mbpi_get_edge_prob(b, s));
        else array_add(out, s);
    }
    return adjusted;
}

// getAdjustedProbability
mbp_adjusted_prob :: (orig: u32, adjusted_sum: u32) -> u32 {
    if orig >= adjusted_sum return cast(u32) BP_D;
    return bp_make(orig, adjusted_sum);
}

// getLayoutSuccessorProbThreshold (without profile data: StaticLikelyProb)
mbp_layout_successor_prob_threshold :: (b: Mbb) -> u32 {
    has_profile, _ := fn_entry_count(mfn.ir_func);
    if !has_profile return bp_make(mbpi_static_likely_prob, 100);
    if mbb(b).succs.count == 2 {
        s1 := mbb(b).succs[0]; s2 := mbb(b).succs[1];
        if mbb_is_successor(s1, s2) || mbb_is_successor(s2, s1) {
            p := cast(u64) bp_make(mbpi_profile_likely_prob, 150) * 2;   // BranchProbability * 2 (saturating)
            return cast(u32) min(p, BP_D);
        }
    }
    return bp_make(mbpi_profile_likely_prob, 100);
}

// hasBetterLayoutPredecessor
mbp_has_better_layout_predecessor :: (m: *Mbp, b: Mbb, succ: Mbb, succ_chain: s32, real_succ_prob: u32, chain: s32) -> bool {
    if m.chains[succ_chain].unscheduled_preds == 0 return false;
    if mbb(succ).preds.count > MBP_PREDECESSOR_LIMIT return false;
    hot := mbp_layout_successor_prob_threshold(b);
    candidate_edge_freq := bf_mul(mbfi_get_block_freq(b), real_succ_prob);
    compl := cast(u32) BP_D - hot;
    for pred: mbb(succ).preds {
        pc := mbp_chain_id(m, pred);
        if pred == succ || pc == succ_chain || !mbp_in_filter(m, pred) || pc == chain || pred != mbp_chain_tail(m, pc) || pred == b continue;
        pred_edge_freq := bf_mul(mbfi_get_block_freq(pred), mbpi_get_edge_prob(pred, succ));
        if bf_mul(pred_edge_freq, hot) >= bf_mul(candidate_edge_freq, compl) return true;
    }
    return false;
}

// hasSameSuccessors
mbp_has_same_successors :: (b: Mbb, succs: [] Mbb) -> bool {
    if mbb(b).succs.count != succs.count return false;
    for succs if it == b return false;
    for s: mbb(b).succs { found := false; for succs if it == s { found = true; break; } if !found return false; }
    return true;
}

// isTrellis
mbp_is_trellis :: (m: *Mbp, b: Mbb, viable: [] Mbb, chain: s32) -> bool {
    if mbb(b).succs.count != 2 || viable.count != 2 return false;
    successors := mbb(b).succs;   // SmallPtrSet of BB's successors
    in_succs :: (successors: [] Mbb, x: Mbb) -> bool { for successors if it == x return true; return false; }
    seen: [..] Mbb; seen.allocator = temp;
    for succ: viable {
        if mbb(succ).preds.count > MBP_PREDECESSOR_LIMIT return false;
        pred_count := 0;
        for sp: mbb(succ).preds {
            if in_succs(successors, sp) {
                for cs: mbb(sp).succs if !in_succs(successors, cs) return false;
                continue;
            }
            pc := mbp_chain_id(m, sp);
            if sp == b || !mbp_in_filter(m, sp) || pc == chain || pc == mbp_chain_id(m, succ) continue;
            pred_count += 1;
            already := false;
            for seen if it == sp { already = true; break; }
            if already continue;
            array_add(*seen, sp);
            if !mbp_has_same_successors(sp, successors) return false;
        }
        if pred_count < 1 return false;
    }
    return true;
}

// getBestNonConflictingEdges
mbp_best_non_conflicting_edges :: (b: Mbb, e0: *[..] Mbp_Edge, e1: *[..] Mbp_Edge) -> Mbp_Edge, Mbp_Edge {
    stable_sort_desc :: (e: *[..] Mbp_Edge) {
        for i: 1..e.count-1 {
            x := e.*[i];
            j := i - 1;
            while j >= 0 && e.*[j].weight < x.weight { e.*[j + 1] = e.*[j]; j -= 1; }
            e.*[j + 1] = x;
        }
    }
    stable_sort_desc(e0); stable_sort_desc(e1);
    a := 0; bi := 0;
    best_a := e0.*[0]; best_b := e1.*[0];
    if best_a.src == best_b.src {
        // SecondBestA/B may be end() in LLVM when a list has one edge; both lists have >= 2 here (isTrellis)
        sa := e0.*[1]; sb := e1.*[1];
        a_score := bf_add(best_a.weight, sb.weight);
        b_score := bf_add(best_b.weight, sa.weight);
        if a_score < b_score best_a = sa; else best_b = sb;
    }
    if best_b.src == b { t := best_a; best_a = best_b; best_b = t; }
    return best_a, best_b;
}

// getBestTrellisSuccessor
mbp_best_trellis_successor :: (m: *Mbp, b: Mbb, viable: [] Mbb, adjusted: u32, chain: s32) -> Mbb, bool {
    if mbb(b).succs.count != 2 || viable.count != 2 return MI_NONE, false;
    edges: [2] [..] Mbp_Edge;
    edges[0].allocator = temp; edges[1].allocator = temp;
    for succ, si: viable {
        for sp: mbb(succ).preds {
            if sp != b {
                if !mbp_in_filter(m, sp) continue;
                spc := mbp_chain_id(m, sp);
                if spc == chain || spc == mbp_chain_id(m, succ) continue;
            }
            f := bf_mul(mbfi_get_block_freq(sp), mbpi_get_edge_prob(sp, succ));
            array_add(*edges[si], .{f, sp, succ});
        }
    }
    best_a, best_b := mbp_best_non_conflicting_edges(b, *edges[0], *edges[1]);
    if best_a.src != b return MI_NONE, false;
    if best_a.dest == best_b.src {
        succ1 := best_a.dest; succ2 := best_b.dest;
        if m.allow_tail_dup && mbp_should_tail_duplicate(m, succ2) && mbp_can_tail_duplicate_unplaced_preds(m, b, succ2, chain) &&
           mbp_is_profitable_to_tail_dup(m, b, succ2, mbpi_get_edge_prob(b, succ1), chain)
            return succ2, true;
    }
    m.computed[best_b.src] = best_b.dest; m.computed_dup[best_b.src] = false;
    return best_a.dest, false;
}

// selectBestSuccessor: (BestSucc, ShouldTailDup)
mbp_select_best_successor :: (m: *Mbp, b: Mbb, chain: s32) -> Mbb, bool {
    best: Mbb = MI_NONE;
    best_prob: u32 = 0;
    succs: [..] Mbb; succs.allocator = temp;
    adjusted := mbp_collect_viable_successors(m, b, chain, *succs);
    if m.computed[b] != MI_NONE {
        r := m.computed[b]; dup := m.computed_dup[b];
        m.computed[b] = MI_NONE; m.computed_dup[b] = false;
        sc := mbp_chain_id(m, r);
        if mbb_is_successor(b, r) && mbp_in_filter(m, r) && sc != chain && r == mbp_chain_head(m, sc) return r, dup;
    }
    if mbp_is_trellis(m, b, succs, chain) {
        t, d := mbp_best_trellis_successor(m, b, succs, adjusted, chain);
        return t, d;
    }
    Dup :: struct { prob: u32; b: Mbb; }
    dups: [..] Dup; dups.allocator = temp;
    for s: succs {
        real := mbpi_get_edge_prob(b, s);
        prob := mbp_adjusted_prob(real, adjusted);
        sc := mbp_chain_id(m, s);
        if mbp_has_better_layout_predecessor(m, b, s, sc, real, chain) {
            if m.allow_tail_dup && mbp_should_tail_duplicate(m, s) array_add(*dups, .{prob, s});
            continue;
        }
        if best != MI_NONE && best_prob >= prob continue;
        best = s;
        best_prob = prob;
    }
    for i: 1..dups.count-1 {
        x := dups[i]; j := i - 1;
        while j >= 0 && dups[j].prob < x.prob { dups[j + 1] = dups[j]; j -= 1; }
        dups[j + 1] = x;
    }
    for d: dups {
        if d.prob < best_prob break;
        if mbp_can_tail_duplicate_unplaced_preds(m, b, d.b, chain) && mbp_is_profitable_to_tail_dup(m, b, d.b, best_prob, chain)
            return d.b, true;
    }
    return best, false;
}

// MachineBlockPlacement::shouldTailDuplicate
mbp_should_tail_duplicate :: (m: *Mbp, b: Mbb) -> bool {
    is_simple := td_is_simple_bb(b);
    if mbb(b).succs.count == 1 return false;
    return td_should_tail_duplicate(*m.td, is_simple, b);
}

// greaterWithBias
mbp_greater_with_bias :: (a: u64, b: u64, entry_freq: u64) -> bool {
    threshold := bp_make(MBP_TAIL_DUP_PLACEMENT_PENALTY, 100);
    gain := bf_sub(a, b);
    return bp_scale_nd(gain, cast(u32) BP_D, threshold) >= entry_freq;   // Gain / ThresholdProb (scaleByInverse)
}

// isProfitableToTailDup
mbp_is_profitable_to_tail_dup :: (m: *Mbp, b: Mbb, succ: Mbb, qprob: u32, chain: s32) -> bool {
    pdom: Mbb = MI_NONE;
    succ_succs: [..] Mbb; succ_succs.allocator = temp;
    adjusted_succ_sum := mbp_collect_viable_successors(m, succ, chain, *succ_succs);
    pprob := mbpi_get_edge_prob(b, succ);
    bb_freq := mbfi_get_block_freq(b);
    succ_freq := mbfi_get_block_freq(succ);
    p := bf_mul(bb_freq, pprob);
    qout := bf_mul(bb_freq, qprob);
    entry_freq := mbfi_entry_freq();
    if succ_succs.count == 0 return mbp_greater_with_bias(p, qout, entry_freq);
    best_succ_succ: u32 = 0;
    for ss: succ_succs {
        prob := mbpi_get_edge_prob(succ, ss);
        if prob > best_succ_succ best_succ_succ = prob;
        if pdom == MI_NONE && mpdt_dominates(ss, succ) { pdom = ss; break; }
    }
    succ_best_pred: u64 = 0;
    for sp: mbb(succ).preds {
        if sp == succ || sp == b || mbp_chain_id(m, sp) == chain || !mbp_in_filter(m, sp) continue;
        f := bf_mul(mbfi_get_block_freq(sp), mbpi_get_edge_prob(sp, succ));
        if f > succ_best_pred succ_best_pred = f;
    }
    qin := succ_best_pred;
    if pdom == MI_NONE || !mbb_is_successor(succ, pdom) {
        uprob := best_succ_succ;
        vprob := bp_sub(adjusted_succ_sum, uprob);
        f := bf_sub(succ_freq, qin);
        v := bf_mul(succ_freq, vprob);
        qin_u := bf_mul(min(qin, f), uprob);
        base_cost := bf_add(p, v);
        dup_cost := bf_add(bf_add(qout, qin_u), bf_mul(max(qin, f), vprob));
        return mbp_greater_with_bias(base_cost, dup_cost, entry_freq);
    }
    uprob := mbpi_get_edge_prob(succ, pdom);
    vprob := bp_sub(adjusted_succ_sum, uprob);
    u := bf_mul(succ_freq, uprob);
    v := bf_mul(succ_freq, vprob);
    f := bf_sub(succ_freq, qin);
    if uprob > adjusted_succ_sum / 2 && !mbp_has_better_layout_predecessor(m, succ, pdom, mbp_chain_id(m, pdom), uprob, chain)
        return mbp_greater_with_bias(bf_add(p, v), bf_add(bf_add(qout, bf_mul(max(qin, f), vprob)), bf_mul(min(qin, f), uprob)), entry_freq);
    return mbp_greater_with_bias(bf_add(p, u), bf_add(bf_add(qout, bf_mul(min(qin, f), adjusted_succ_sum)), bf_mul(max(qin, f), uprob)), entry_freq);
}

// canTailDuplicateUnplacedPreds
mbp_can_tail_duplicate_unplaced_preds :: (m: *Mbp, b: Mbb, succ: Mbb, chain: s32) -> bool {
    if !mbp_should_tail_duplicate(m, succ) return false;
    duplicate := true;
    num_dup: u32 = 0;
    successors := mbb(b).succs;
    num_unique_succs := 0;   // SmallPtrSet size
    for x, xi: successors { dup := false; for k: 0..xi-1 if successors[k] == x dup = true; if !dup num_unique_succs += 1; }
    for pred: mbb(succ).preds {
        if pred == b || !mbp_in_filter(m, pred) || (mbp_chain_id(m, pred) == chain && mbb(succ).succs.count != 0) continue;
        if !td_can_tail_duplicate(succ, pred) {
            if num_unique_succs > 1 && mbp_has_same_successors(pred, successors) continue;
            duplicate = false;
            continue;
        }
        num_dup += 1;
    }
    if num_dup == 0 return false;
    has_profile, _ := fn_entry_count(mfn.ir_func);
    if has_profile return true;
    if mbb(succ).succs.count == 0 return true;
    num_dup += 1;
    if num_dup > cast(u32) mbb(succ).succs.count || !duplicate return false;
    return true;
}

// precomputeTriangleChains
mbp_precompute_triangle_chains :: (m: *Mbp) {
    if MBP_TRIANGLE_CHAIN_COUNT == 0 return;
    key_of := NewArray(mfn.blocks.count, s32,, allocator = temp);   // TriangleChainMap: chain keyed by its last block
    for * key_of it.* = -1;
    chains: [..] [..] Mbb; chains.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        cur := b;
        b = mbb(b).next;
        if mbb(cur).succs.count != 2 continue;
        pdom: Mbb = MI_NONE;
        for s: mbb(cur).succs { if !mpdt_dominates(s, cur) continue; pdom = s; break; }
        if pdom == MI_NONE continue;
        if mbpi_get_edge_prob(cur, pdom) < bp_make(50, 100) continue;
        if !mbp_should_tail_duplicate(m, pdom) continue;
        can := true;
        for pred: mbb(pdom).preds {
            if pred == cur continue;
            if !td_can_tail_duplicate(pdom, pred) { can = false; break; }
        }
        if !can continue;
        found := key_of[cur];
        if found >= 0 {
            key_of[cur] = -1;
            array_add(*chains[found], pdom);
            key_of[pdom] = found;
        } else {
            e: [..] Mbb; e.allocator = temp;
            array_add(*e, cur); array_add(*e, pdom);
            array_add(*chains, e);
            key_of[pdom] = cast(s32) (chains.count - 1);
        }
    }
    for k: key_of {
        if k < 0 continue;
        edges := chains[k];
        if edges.count - 1 < MBP_TRIANGLE_CHAIN_COUNT continue;
        dst := edges[edges.count - 1];
        i := edges.count - 2;
        while i >= 0 {
            src := edges[i];
            m.computed[src] = dst; m.computed_dup[src] = true;
            dst = src;
            i -= 1;
        }
    }
}

// the RemovalCallback of maybeTailDuplicateBlock
Mbp_Removal :: struct { m: *Mbp; removed: bool; }
mbp_on_remove :: (rem: Mbb, data: *void) {
    r := cast(*Mbp_Removal) data;
    m := r.m;
    r.removed = true;
    c := m.chain_of[rem];
    if c >= 0 {
        bl := *m.chains[c].blocks;
        for bl.* if it == rem { array_ordered_remove_by_index(bl, it_index); break; }
        m.chain_of[rem] = -1;
    }
    if m.prev_unplaced == rem m.prev_unplaced = mbb(rem).next;
    wl := ifx mbb(rem).is_eh_pad then *m.eh_pad_work_list else *m.block_work_list;
    k := 0;
    for wl.* if it != rem { wl.*[k] = it; k += 1; }
    wl.count = k;
    if m.filter {
        for f, idx: m.filter.* if f == rem {
            array_ordered_remove_by_index(m.filter, idx);
            m.in_filter[rem] = false;
            if idx < m.prev_unplaced_in_filter m.prev_unplaced_in_filter -= 1;
            break;
        }
    }
    li_remove_block(mloops, rem);   // MLI->removeBlock
    if rem == m.preferred_loop_exit m.preferred_loop_exit = MI_NONE;
}

// maybeTailDuplicateBlock: returns (Removed, DuplicatedToLPred)
mbp_maybe_tail_duplicate_block :: (m: *Mbp, b: Mbb, lpred: Mbb, chain: s32) -> bool, bool {
    if !mbp_should_tail_duplicate(m, b) return false, false;
    rr: Mbp_Removal; rr.m = m;
    dup_preds: [..] Mbb; dup_preds.allocator = temp;
    is_simple := td_is_simple_bb(b);
    td_tail_duplicate_and_update(*m.td, is_simple, b, lpred, *dup_preds, mbp_on_remove, *rr);
    dup_to_lpred := false;
    for pred: dup_preds {
        pc := mbp_chain_id(m, pred);
        if pred == lpred dup_to_lpred = true;
        if pred == lpred || !mbp_in_filter(m, pred) || pc == chain continue;
        for ns: mbb(pred).succs {
            if !mbp_in_filter(m, ns) continue;
            nc := mbp_chain_id(m, ns);
            if nc != chain && nc != pc m.chains[nc].unscheduled_preds += 1;
        }
    }
    return rr.removed, dup_to_lpred;
}

// repeatedlyTailDuplicateBlock: updates *lpred; returns true if BB was removed
mbp_repeatedly_tail_duplicate_block :: (m: *Mbp, b: Mbb, lpred: *Mbb, loop_header: Mbb, chain: s32) -> bool {
    removed, dup_to_lpred := mbp_maybe_tail_duplicate_block(m, b, lpred.*, chain);
    if !removed return false;
    dup_to_orig := dup_to_lpred;
    while dup_to_lpred && removed {
        bl := m.chains[chain].blocks;
        if bl.count <= 1 break;
        dup_bb := bl[bl.count - 1];
        dup_pred := bl[bl.count - 2];
        removed, dup_to_lpred = mbp_maybe_tail_duplicate_block(m, dup_bb, dup_pred, chain);
    }
    lpred.* = mbp_chain_tail(m, chain);
    if dup_to_orig mbp_mark_block_successors(m, chain, lpred.*, loop_header);
    return true;
}

// selectBestCandidateBlock
mbp_select_best_candidate_block :: (m: *Mbp, chain: s32, wl: *[..] Mbb) -> Mbb {
    k := 0;
    for wl.* if mbp_chain_id(m, it) != chain { wl.*[k] = it; k += 1; }
    wl.count = k;
    if wl.count == 0 return MI_NONE;
    is_eh_pad := mbb(wl.*[0]).is_eh_pad;
    best: Mbb = MI_NONE;
    best_freq: u64 = 0;
    for b: wl.* {
        if mbp_chain_id(m, b) == chain continue;
        f := mbfi_get_block_freq(b);
        if best != MI_NONE && (is_eh_pad != (best_freq >= f)) continue;
        best = b;
        best_freq = f;
    }
    return best;
}

// fillWorkLists
mbp_fill_work_lists :: (m: *Mbp, b: Mbb, updated: *[] bool) {
    c := mbp_chain_id(m, b);
    if updated.*[c] return;
    updated.*[c] = true;
    ch := *m.chains[c];
    for cb: ch.blocks for p: mbb(cb).preds {
        if !mbp_in_filter(m, p) continue;
        if mbp_chain_id(m, p) == c continue;
        ch.unscheduled_preds += 1;
    }
    if ch.unscheduled_preds != 0 return;
    hb := ch.blocks[0];
    if mbb(hb).is_eh_pad array_add(*m.eh_pad_work_list, hb); else array_add(*m.block_work_list, hb);
}

// buildChain
mbp_build_chain :: (m: *Mbp, head: Mbb, chain: s32) {
    m.prev_unplaced = mfn.first_block;      // PrevUnplacedBlockIt
    m.prev_unplaced_in_filter = 0;           // PrevUnplacedBlockInFilterIt
    loop_header := head;
    mbp_mark_chain_successors(m, chain, loop_header);
    b := mbp_chain_tail(m, chain);
    while true {
        best, should_dup := mbp_select_best_successor(m, b, chain);
        if m.allow_tail_dup should_dup |= (best != MI_NONE && mbp_can_tail_duplicate_unplaced_preds(m, b, best, chain));
        if best == MI_NONE best = mbp_select_best_candidate_block(m, chain, *m.block_work_list);
        if best == MI_NONE best = mbp_select_best_candidate_block(m, chain, *m.eh_pad_work_list);
        if best == MI_NONE {
            if m.filter {
                while m.prev_unplaced_in_filter < m.filter.count {
                    c := mbp_chain_id(m, m.filter.*[m.prev_unplaced_in_filter]);
                    if c != chain { best = mbp_chain_head(m, c); break; }
                    m.prev_unplaced_in_filter += 1;
                }
            } else {
                it := m.prev_unplaced;
                while it != MI_NONE {
                    c := mbp_chain_id(m, it);
                    if c != chain { m.prev_unplaced = it; best = mbp_chain_head(m, c); break; }
                    it = mbb(it).next;
                }
            }
            if best == MI_NONE break;
        }
        if m.allow_tail_dup && best != MI_NONE && should_dup {
            mbp_repeatedly_tail_duplicate_block(m, best, *b, loop_header, chain);
            if !mbb_is_successor(b, best) continue;
        }
        sc := mbp_chain_id(m, best);
        m.chains[sc].unscheduled_preds = 0;
        mbp_mark_chain_successors(m, sc, loop_header);
        mbp_merge(m, chain, best, sc);
        b = mbp_chain_tail(m, chain);
    }
}

// canMoveBottomBlockToTop
mbp_can_move_bottom_block_to_top :: (bottom: Mbb, old_top: Mbb) -> bool {
    if mbb(bottom).preds.count != 1 return true;
    pred := mbb(bottom).preds[0];
    if mbb(pred).succs.count != 2 return true;
    other := mbb(pred).succs[0];
    if other == bottom other = mbb(pred).succs[mbb(pred).succs.count - 1];
    if other == old_top return false;
    return true;
}

// TopFallThroughFreq
mbp_top_fall_through_freq :: (m: *Mbp, top: Mbb) -> u64 {
    max_freq: u64 = 0;
    for pred: mbb(top).preds {
        pc := mbp_chain_id(m, pred);
        if !m.in_filter[pred] && (pc < 0 || pred == mbp_chain_tail(m, pc)) {
            top_prob := mbpi_get_edge_prob(pred, top);
            ok := true;
            for s: mbb(pred).succs {
                sp := mbpi_get_edge_prob(pred, s);
                sc := mbp_chain_id(m, s);
                if !m.in_filter[s] && sp > top_prob && (sc < 0 || s == mbp_chain_head(m, sc)) { ok = false; break; }
            }
            if ok {
                f := bf_mul(mbfi_get_block_freq(pred), mbpi_get_edge_prob(pred, top));
                if f > max_freq max_freq = f;
            }
        }
    }
    return max_freq;
}

// FallThroughGains
mbp_fall_through_gains :: (m: *Mbp, new_top: Mbb, old_top: Mbb, exit_bb: Mbb) -> u64 {
    ft2top := mbp_top_fall_through_freq(m, old_top);
    ft2exit: u64 = 0;
    if exit_bb != MI_NONE ft2exit = bf_mul(mbfi_get_block_freq(new_top), mbpi_get_edge_prob(new_top, exit_bb));
    back_edge := bf_mul(mbfi_get_block_freq(new_top), mbpi_get_edge_prob(new_top, old_top));
    best_pred: Mbb = MI_NONE;
    ft_from_pred: u64 = 0;
    for pred: mbb(new_top).preds {
        if !m.in_filter[pred] continue;
        pc := mbp_chain_id(m, pred);
        if pc < 0 || pred == mbp_chain_tail(m, pc) {
            f := bf_mul(mbfi_get_block_freq(pred), mbpi_get_edge_prob(pred, new_top));
            if f > ft_from_pred { ft_from_pred = f; best_pred = pred; }
        }
    }
    new_freq: u64 = 0;
    if best_pred != MI_NONE {
        for s: mbb(best_pred).succs {
            if s == new_top || s == best_pred || !m.in_filter[s] continue;
            if m.computed[s] != MI_NONE continue;   // ComputedEdges.contains(Succ)
            sc := mbp_chain_id(m, s);
            if (sc >= 0 && s != mbp_chain_head(m, sc)) || sc == mbp_chain_id(m, best_pred) continue;
            f := bf_mul(mbfi_get_block_freq(best_pred), mbpi_get_edge_prob(best_pred, s));
            if f > new_freq new_freq = f;
        }
        orig := bf_mul(mbfi_get_block_freq(best_pred), mbpi_get_edge_prob(best_pred, new_top));
        if new_freq > orig { new_freq = 0; ft_from_pred = 0; }
    }
    gains := bf_add(back_edge, new_freq);
    lost := bf_add(bf_add(ft2top, ft2exit), ft_from_pred);
    if gains > lost return gains - lost;
    return 0;
}

// findBestLoopTopHelper
mbp_find_best_loop_top_helper :: (m: *Mbp, old_top: Mbb, l: Loop_Id) -> Mbb {
    hc := mbp_chain_id(m, old_top);
    if !m.in_filter[mbp_chain_head(m, hc)] return old_top;
    if old_top != mbp_chain_head(m, hc) return old_top;
    best_gains: u64 = 0;
    best_pred: Mbb = MI_NONE;
    for pred: mbb(old_top).preds {
        if !m.in_filter[pred] continue;
        if pred == mloop_header(l) continue;
        if mbb(pred).succs.count > 2 continue;
        other: Mbb = MI_NONE;
        if mbb(pred).succs.count == 2 {
            other = mbb(pred).succs[0];
            if other == old_top other = mbb(pred).succs[1];
        }
        if !mbp_can_move_bottom_block_to_top(pred, old_top) continue;
        gains := mbp_fall_through_gains(m, pred, old_top, other);
        if gains > 0 && (gains > best_gains || (gains == best_gains && mbb_is_layout_successor(pred, old_top))) {
            best_pred = pred;
            best_gains = gains;
        }
    }
    if best_pred == MI_NONE return old_top;
    while mbb(best_pred).preds.count == 1 && mbb(mbb(best_pred).preds[0]).succs.count == 1 && mbb(best_pred).preds[0] != mloop_header(l)
        best_pred = mbb(best_pred).preds[0];
    return best_pred;
}

// findBestLoopTop
mbp_find_best_loop_top :: (m: *Mbp, l: Loop_Id) -> Mbb {
    if fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize) return mloop_header(l);
    old_top: Mbb = MI_NONE;
    new_top := mloop_header(l);
    while new_top != old_top {
        old_top = new_top;
        new_top = mbp_find_best_loop_top_helper(m, old_top, l);
        if new_top != old_top m.computed[new_top] = old_top;
    }
    return new_top;
}

// findBestLoopExit
mbp_find_best_loop_exit :: (m: *Mbp, l: Loop_Id, exit_freq: *u64) -> Mbb {
    hc := mbp_chain_id(m, mloop_header(l));
    if !m.in_filter[mbp_chain_head(m, hc)] return MI_NONE;
    best_exit_edge_freq: u64 = 0;
    best_exit_loop_depth: u32 = 0;
    exiting: Mbb = MI_NONE;
    exiting_to_outer: [..] Mbb; exiting_to_outer.allocator = temp;
    for b: mloop_blocks(l) {
        c := mbp_chain_id(m, b);
        if b != mbp_chain_tail(m, c) continue;
        old_exiting := exiting;
        old_best := best_exit_edge_freq;
        has_looping_succ := false;
        for s: mbb(b).succs {
            if mbb(s).is_eh_pad continue;
            if s == b continue;
            if mbp_chain_id(m, s) == c continue;
            sp := mbpi_get_edge_prob(b, s);
            if m.in_filter[s] { has_looping_succ = true; continue; }
            succ_depth: u32 = 0;
            el := mloop_for(s);
            if el != NONE {
                succ_depth = li_depth(mloops, el);
                if li_contains_loop(mloops, el, l) array_add_if_unique(*exiting_to_outer, b);
            }
            f := bf_mul(mbfi_get_block_freq(b), sp);
            bias := bp_make(100 - MBP_EXIT_BLOCK_BIAS, 100);
            if exiting == MI_NONE || succ_depth > best_exit_loop_depth || f > best_exit_edge_freq ||
               (mbb_is_layout_successor(b, s) && !(f < bf_mul(best_exit_edge_freq, bias))) {
                best_exit_edge_freq = f;
                exiting = b;
            }
        }
        if !has_looping_succ {
            exiting = old_exiting;
            best_exit_edge_freq = old_best;
        }
    }
    if exiting == MI_NONE return MI_NONE;
    if mloop_blocks(l).count == 1 return MI_NONE;
    if exiting_to_outer.count {
        found := false;
        for exiting_to_outer if it == exiting { found = true; break; }
        if !found return MI_NONE;
    }
    exit_freq.* = best_exit_edge_freq;
    return exiting;
}

// hasViableTopFallthrough
mbp_has_viable_top_fallthrough :: (m: *Mbp, top: Mbb) -> bool {
    for pred: mbb(top).preds {
        pc := mbp_chain_id(m, pred);
        if !m.in_filter[pred] && (pc < 0 || pred == mbp_chain_tail(m, pc)) {
            top_prob := mbpi_get_edge_prob(pred, top);
            ok := true;
            for s: mbb(pred).succs {
                sp := mbpi_get_edge_prob(pred, s);
                sc := mbp_chain_id(m, s);
                if (sc < 0 || s == mbp_chain_head(m, sc)) && sp > top_prob { ok = false; break; }
            }
            if ok return true;
        }
    }
    return false;
}

// rotateLoop
mbp_rotate_loop :: (m: *Mbp, chain: s32, exiting: Mbb, exit_freq: u64) {
    if exiting == MI_NONE return;
    bl := *m.chains[chain].blocks;
    top := bl.*[0];
    bottom := bl.*[bl.count - 1];
    if bottom == exiting return;
    if top == mfn.first_block return;   // isEntryBlock
    viable_top_ft := mbp_has_viable_top_fallthrough(m, top);
    if viable_top_ft {
        for s: mbb(bottom).succs {
            sc := mbp_chain_id(m, s);
            if !m.in_filter[s] && (sc < 0 || s == mbp_chain_head(m, sc)) return;
        }
        ft2top := mbp_top_fall_through_freq(m, top);
        if ft2top >= exit_freq return;
    }
    exit_it := -1;
    for bl.* if it == exiting { exit_it = it_index; break; }
    if exit_it < 0 return;
    if viable_top_ft {
        next_in_chain := bl.*[exit_it + 1];
        if mbb_is_successor(exiting, next_in_chain) && !mbb_is_successor(bottom, top) return;
    }
    // std::rotate(begin, next(ExitIt), end)
    rotated: [..] Mbb; rotated.allocator = temp;
    for k: exit_it+1..bl.count-1 array_add(*rotated, bl.*[k]);
    for k: 0..exit_it array_add(*rotated, bl.*[k]);
    for rotated bl.*[it_index] = it;
}

// collectLoopBlockSet (without profile data: all loop blocks, ordered by block number)
mbp_collect_loop_block_set :: (m: *Mbp, l: Loop_Id, out: *[..] Mbb) {
    has_profile, _ := fn_entry_count(mfn.ir_func);
    if has_profile fatal("unsupported: block-placement with profile data (cold loop blocks)");
    for mloop_blocks(l) array_add(out, it);
    // std::set ordered by getNumber()
    for i: 1..out.count-1 {
        x := out.*[i]; j := i - 1;
        while j >= 0 && mbb(out.*[j]).number > mbb(x).number { out.*[j + 1] = out.*[j]; j -= 1; }
        out.*[j + 1] = x;
    }
}

// buildLoopChains
mbp_build_loop_chains :: (m: *Mbp, l: Loop_Id) {
    for li_subloops(mloops, l) mbp_build_loop_chains(m, it);
    set: [..] Mbb; set.allocator = temp;
    mbp_collect_loop_block_set(m, l, *set);
    in_filter := NewArray(mfn.blocks.count, bool,, allocator = temp);
    for set in_filter[it] = true;
    m.filter = *set;
    m.in_filter = in_filter;
    loop_top := mbp_find_best_loop_top(m, l);
    m.preferred_loop_exit = MI_NONE;
    exit_freq: u64 = 0;
    if loop_top == mloop_header(l) m.preferred_loop_exit = mbp_find_best_loop_exit(m, l, *exit_freq);
    loop_chain := mbp_chain_id(m, loop_top);
    updated := NewArray(m.chains.count, bool,, allocator = temp);
    updated[loop_chain] = true;
    for b: set mbp_fill_work_lists(m, b, *updated);
    mbp_build_chain(m, loop_top, loop_chain);
    mbp_rotate_loop(m, loop_chain, m.preferred_loop_exit, exit_freq);
    m.block_work_list.count = 0;
    m.eh_pad_work_list.count = 0;
    m.filter = null;
}

// buildCFGChains
mbp_build_cfg_chains :: (m: *Mbp) {
    fi := mfn.first_block;
    while fi != MI_NONE {
        b := fi;
        c := mbp_new_chain(m, b);
        while true {
            r: Mc_Branch;
            if !mc_analyze_branch(b, *r) || !mbb_can_fall_through(fi) break;
            next := mbb(fi).next;
            assert(next != MI_NONE, "Can't fallthrough past the last block.");
            mbp_merge(m, c, next, -1);
            fi = next;
            b = next;
        }
        fi = mbb(fi).next;
    }
    m.preferred_loop_exit = MI_NONE;
    for mloops.top_level mbp_build_loop_chains(m, it);
    updated := NewArray(m.chains.count, bool,, allocator = temp);
    b := mfn.first_block;
    while b != MI_NONE { mbp_fill_work_lists(m, b, *updated); b = mbb(b).next; }
    fc := mbp_chain_id(m, mfn.first_block);
    mbp_build_chain(m, mfn.first_block, fc);

    // OriginalLayoutSuccessors by block number
    orig_succ := NewArray(mfn.numbering.count, Mbb,, allocator = temp);
    for * orig_succ it.* = MI_NONE;
    last: Mbb = MI_NONE;
    b = mfn.first_block;
    while b != MI_NONE { if last != MI_NONE orig_succ[mbb(last).number] = b; last = b; b = mbb(b).next; }
    orig_succ[mbb(mfn.last_block).number] = MI_NONE;

    insert_pos := mfn.first_block;   // MachineFunction::iterator (MI_NONE = end)
    chain_blocks := m.chains[fc].blocks;
    for cb: chain_blocks {
        if insert_pos != cb {
            // F->splice(InsertPos, ChainBB): move ChainBB before InsertPos
            if insert_pos == MI_NONE mbb_move_after(cb, mfn.last_block);
            else mbb_move_before(cb, insert_pos);
        } else insert_pos = mbb(insert_pos).next;
        if cb == chain_blocks[0] continue;
        prev := mbb(cb).prev;
        r: Mc_Branch;
        if !mc_analyze_branch(prev, *r) mbb_update_terminator(prev, orig_succ[mbb(prev).number]);
    }
    r: Mc_Branch;
    if !mc_analyze_branch(mfn.last_block, *r) {
        prev := mfn.last_block;
        mbb_update_terminator(prev, orig_succ[mbb(prev).number]);
    }
    m.block_work_list.count = 0;
    m.eh_pad_work_list.count = 0;
}

// optimizeBranches
mbp_optimize_branches :: (m: *Mbp) {
    fc := mbp_chain_id(m, mfn.first_block);
    opt_size := fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize);
    for cb: m.chains[fc].blocks {
        r: Mc_Branch;
        if mc_analyze_branch(cb, *r, allow_modify = true) continue;
        if r.tbb == MI_NONE || r.fbb == MI_NONE || r.cond == MC_COND_NONE continue;
        if opt_size continue;
        if mbpi_get_edge_prob(cb, r.tbb) >= mbpi_get_edge_prob(cb, r.fbb) continue;
        if mc_reverse_branch_condition(*r.cond) continue;
        dl := mbb_find_branch_debug_loc(cb);
        mc_remove_branch(cb);
        mc_insert_branch(cb, r.fbb, r.tbb, r.cond, dl);
    }
}

// MachineLoop::getLoopID: the !llvm.loop of the latches' IR terminators (all must agree)
mbp_loop_align_md :: (l: Loop_Id) -> u64 {
    // llvm.loop.align is not produced by clang without pragmas; reading it needs the IR terminators' !llvm.loop
    return 1;
}

// alignBlocks
mbp_align_blocks :: (m: *Mbp) {
    if fn_has_fn_attr(mfn.ir_func, .MinSize) || fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) return;   // !alignLoopsWithOptSize
    fc := mbp_chain_id(m, mfn.first_block);
    cold_prob := bp_make(1, 5);
    entry_freq := mbfi_get_block_freq(mfn.first_block);
    weighted_entry := bf_mul(entry_freq, cold_prob);
    blocks := m.chains[fc].blocks;
    for cb: blocks {
        if cb == blocks[0] continue;
        l := mloop_for(cb);
        if l == NONE continue;
        align_log2: u8 = X86_PREF_LOOP_ALIGN_LOG2;   // max(TLIAlign, MDAlign) with MDAlign 1
        if align_log2 == 0 continue;
        f := mbfi_get_block_freq(cb);
        if f < weighted_entry continue;
        header_freq := mbfi_get_block_freq(mloop_header(l));
        if f < bf_mul(header_freq, cold_prob) continue;
        layout_pred := mbb(cb).prev;
        if !mbb_is_successor(layout_pred, cb) {
            mbb(cb).align_log2 = align_log2;
            mbb(cb).max_bytes_for_alignment = 0;   // getMaxPermittedBytesForAlignment: MaxBytesForAlignment = 0
            continue;
        }
        layout_edge_freq := bf_mul(mbfi_get_block_freq(layout_pred), mbpi_get_edge_prob(layout_pred, cb));
        if layout_edge_freq <= bf_mul(f, cold_prob) {
            mbb(cb).align_log2 = align_log2;
            mbb(cb).max_bytes_for_alignment = 0;
        }
    }
}

pr_block_placement_run :: () {
    if mfn.first_block == MI_NONE || mbb(mfn.first_block).next == MI_NONE return;
    mbfi_compute();   // MachineBlockFrequencyInfo + MachineLoopInfo (+ dominator tree) for the current CFG
    m := New(Mbp,, temp);
    m.chains.allocator = temp; m.block_work_list.allocator = temp; m.eh_pad_work_list.allocator = temp;
    m.chain_of = NewArray(mfn.blocks.count, s32,, allocator = temp);
    for * m.chain_of it.* = -1;
    m.computed = NewArray(mfn.blocks.count, Mbb,, allocator = temp);
    for * m.computed it.* = MI_NONE;
    m.computed_dup = NewArray(mfn.blocks.count, bool,, allocator = temp);
    m.in_filter = NewArray(mfn.blocks.count, bool,, allocator = temp);
    // initTailDupThreshold (no profile data: DupThreshold 0; TII->getTailDuplicateSize)
    m.tail_dup_size = ifx llc_opts.opt_level >= 3 then cast(u32) 4 else 2;
    m.allow_tail_dup = !pr_opts.no_tail_dup_placement;
    if m.allow_tail_dup {
        if fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize) m.tail_dup_size = 1;
        td_init(*m.td, pre_reg_alloc = false, layout_mode = true, tail_dup_size = m.tail_dup_size);
        mpdt_compute();
        mbp_precompute_triangle_chains(m);
    }
    mbp_build_cfg_chains(m);
    // BranchFolder after placement: tail merging only (CommonHoist = false), MinTailLength = TailDupSize + 1
    num_blocks := 0;
    { b := mfn.first_block; while b != MI_NONE { num_blocks += 1; b = mbb(b).next; } }
    if !pr_opts.no_tail_merge && !pr_opts.no_branch_fold_placement && num_blocks > 3 {
        bf: Bf;
        bf.enable_tail_merge = true;
        bf.after_block_placement = true;
        bf.min_common_tail_length = m.tail_dup_size + 1;
        bf.mloops = true;
        if bf_optimize_function(*bf) {
            if m.allow_tail_dup mpdt_compute();   // MPDT->recalculate
            for * m.chain_of it.* = -1;
            if m.chain_of.count < mfn.blocks.count m.chain_of = NewArray(mfn.blocks.count, s32,, allocator = temp);
            for * m.chain_of it.* = -1;
            m.chains.count = 0;
            m.computed = NewArray(mfn.blocks.count, Mbb,, allocator = temp);
            for * m.computed it.* = MI_NONE;
            m.computed_dup = NewArray(mfn.blocks.count, bool,, allocator = temp);
            m.in_filter = NewArray(mfn.blocks.count, bool,, allocator = temp);
            mbp_build_cfg_chains(m);
        }
    }
    mbp_optimize_branches(m);
    mbp_align_blocks(m);
}
