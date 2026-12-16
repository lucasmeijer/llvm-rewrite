// BranchFolder ("branch-folder", Control Flow Optimizer).
// Ported from llvm/lib/CodeGen/BranchFolding.cpp: OptimizeFunction, OptimizeBranches, OptimizeBlock,
// RemoveDeadBlock, IsBetterFallthrough, the dead-jump-table sweep.
// NOT ported yet (each is an optimization only, the CFG stays correct without it): tail merging (TailMergeBlocks /
// TryTailMergeBlocks with LivePhysRegs live-in recomputation), HoistCommonCode, conditional tail calls
// (replaceBranchWithTailCall), EH scope membership (funclets only). Compare against
// `llc -enable-tail-merge=false -branch-folder-hoist-common-code=false`.
// Also used by MachineBlockPlacement after placement (bf_optimize_function(after_placement = true)).

Bf :: struct {
    enable_tail_merge: bool;          // not ported: only false is supported
    enable_hoist_common_code: bool;   // not ported
    enable_block_reordering := true;
    after_block_placement: bool;
}

bf_optimize_function :: (bf: *Bf) -> bool {
    made_change := false;
    again := true;
    while again {
        again = false;   // TailMergeBlocks (not ported)
        if !bf.after_block_placement || again again |= bf_optimize_branches(bf);
        made_change |= again;
    }
    // remove dead jump tables
    if mfn.jump_tables.count {
        live := NewArray(mfn.jump_tables.count, bool,, allocator = temp);
        b := mfn.first_block;
        while b != MI_NONE {
            i := mbb(b).first;
            while i != MI_NONE {
                for k: 0..mi_num_operands(i)-1 if mi_op(i, k).kind == .JUMP_TABLE_INDEX live[mi_op(i, k).index] = true;
                i = mfn.instrs[i].next;
            }
            b = mbb(b).next;
        }
        for * jt, k: mfn.jump_tables if !live[k] {
            // RemoveJumpTable: MBBs.clear() (counts as a change even when already empty, like LLVM)
            jt.blocks.count = 0;
            made_change = true;
        }
    }
    return made_change;
}

// RemoveDeadBlock
bf_remove_dead_block :: (b: Mbb) {
    while mbb(b).succs.count mbb_remove_successor_at(b, mbb(b).succs.count - 1);
    mf_erase_block(b);
}

// OptimizeBranches
bf_optimize_branches :: (bf: *Bf) -> bool {
    made_change := false;
    mf_renumber_blocks();
    b := mbb(mfn.first_block).next;   // drop_begin
    while b != MI_NONE {
        next := mbb(b).next;
        made_change |= bf_optimize_block(bf, b);
        bb := mbb(b);
        if bb.preds.count == 0 && !bb.machine_block_address_taken && !bb.is_eh_pad {
            bf_remove_dead_block(b);
            made_change = true;
        }
        b = next;
    }
    return made_change;
}

bf_is_empty_block :: (b: Mbb) -> bool { return mbb_first_non_debug(b) == MI_NONE; }
bf_is_branch_only_block :: (b: Mbb) -> bool { return mcid_is_branch(mfn.instrs[mbb_first_non_debug(b)].opcode); }

// IsBetterFallthrough
bf_is_better_fallthrough :: (b1: Mbb, b2: Mbb) -> bool {
    i1 := mbb_last_non_debug(b1); i2 := mbb_last_non_debug(b2);
    if i1 == MI_NONE || i2 == MI_NONE return false;
    if mbb_is_successor(b1, b2) return true;
    if mbb_is_successor(b2, b1) return false;
    return mcid_is_call(mfn.instrs[i2].opcode) && !mcid_is_call(mfn.instrs[i1].opcode);
}

// MachineJumpTableInfo::ReplaceMBBInJumpTables
bf_replace_mbb_in_jump_tables :: (old: Mbb, new: Mbb) {
    for * jt: mfn.jump_tables for * jt.blocks if it.* == old it.* = new;
}

// MachineBasicBlock::copySuccessor(Orig, I)
mbb_copy_successor :: (b: Mbb, orig: Mbb, k: s64) {
    s := mbb(orig).succs[k];
    if mbb(orig).succ_probs.count mc_add_successor(b, s, mbpi_get_edge_prob_idx(orig, k));
    else mc_add_successor_without_prob(b, s);
}

// OptimizeBlock
bf_optimize_block :: (bf: *Bf, b: Mbb) -> bool {
    made_change := false;
    while true {   // ReoptimizeBlock:
        fall_through := mbb(b).next;
        // EHScopeMembership is empty without funclets: SameEHScope = true
        cur: Mc_Branch;
        cur_unanalyzable := mc_analyze_branch(b, *cur, allow_modify = true);

        bb := mbb(b);
        if bf_is_empty_block(b) && !bb.is_eh_pad && !mbb_has_address_taken(b) {
            // salvageDebugInfoFromEmptyBlock: no debug instructions reach here
            if bb.preds.count == 0 return made_change;
            if fall_through == MI_NONE {
            } else if mbb(fall_through).is_eh_pad {
            } else if mbb_is_successor(b, fall_through) {
                while mbb(b).preds.count {
                    pred := mbb(b).preds[mbb(b).preds.count - 1];
                    mbb_replace_uses_of_block_with(pred, b, fall_through);
                }
                for s, k: mbb(b).succs {
                    if s != fall_through && !mbb_is_successor(fall_through, s) {
                        assert(mbb(s).is_eh_pad, "Bad CFG");
                        mbb_copy_successor(fall_through, b, k);
                    }
                }
                bf_replace_mbb_in_jump_tables(b, fall_through);
                made_change = true;
            }
            return made_change;
        }

        prev_bb := bb.prev;
        prior: Mc_Branch;
        prior_unanalyzable := mc_analyze_branch(prev_bb, *prior, allow_modify = true);
        if !prior_unanalyzable {
            if prior.tbb != MI_NONE && prior.tbb == prior.fbb {
                dl := mbb_find_branch_debug_loc(prev_bb);
                mc_remove_branch(prev_bb);
                if prior.tbb != b mc_insert_branch(prev_bb, prior.tbb, MI_NONE, MC_COND_NONE, dl);
                made_change = true;
                continue;
            }
            if prior.cond == MC_COND_NONE && prior.tbb == MI_NONE && mbb(b).preds.count == 1 &&
               mbb(prev_bb).succs.count == 1 && mbb_is_successor(prev_bb, b) && !mbb_has_address_taken(b) && !mbb(b).is_eh_pad {
                // splice MBB into PrevBB
                i := mbb(b).first;
                while i != MI_NONE { n := mfn.instrs[i].next; mi_move_before(i, prev_bb, MI_NONE); i = n; }
                mbb_remove_successor_at(prev_bb, 0);
                assert(mbb(prev_bb).succs.count == 0);
                mbb_transfer_successors(prev_bb, b);
                made_change = true;
                return made_change;
            }
            if prior.tbb == b && prior.fbb == MI_NONE {
                mc_remove_branch(prev_bb);
                made_change = true;
                continue;
            }
            if prior.fbb == b {
                dl := mbb_find_branch_debug_loc(prev_bb);
                mc_remove_branch(prev_bb);
                mc_insert_branch(prev_bb, prior.tbb, MI_NONE, prior.cond, dl);
                made_change = true;
                continue;
            }
            if prior.tbb == b {
                new_cond := prior.cond;
                if !mc_reverse_branch_condition(*new_cond) {
                    dl := mbb_find_branch_debug_loc(prev_bb);
                    mc_remove_branch(prev_bb);
                    mc_insert_branch(prev_bb, prior.fbb, MI_NONE, new_cond, dl);
                    made_change = true;
                    continue;
                }
            }
            if bf.enable_block_reordering && mbb(b).succs.count == 0 && prior.cond != MC_COND_NONE &&
               prior.fbb == MI_NONE && prior.tbb == fall_through && !mbb_can_fall_through(b) {
                do_transform := true;
                if fall_through == mfn.last_block && !bf_is_better_fallthrough(prior.tbb, b) do_transform = false;
                if do_transform {
                    new_cond := prior.cond;
                    if !mc_reverse_branch_condition(*new_cond) {
                        dl := mbb_find_branch_debug_loc(prev_bb);
                        mc_remove_branch(prev_bb);
                        mc_insert_branch(prev_bb, b, MI_NONE, new_cond, dl);
                        mbb_move_after(b, mfn.last_block);
                        made_change = true;
                        return made_change;
                    }
                }
            }
        }

        // conditional tail calls (TII->isUnconditionalTailCall + canMakeTailCallConditional +
        // replaceBranchWithTailCall) are not ported

        if !cur_unanalyzable {
            if cur.tbb != MI_NONE && cur.fbb != MI_NONE && cur.fbb == b && cur.tbb != b {
                new_cond := cur.cond;
                if !mc_reverse_branch_condition(*new_cond) {
                    dl := mbb_find_branch_debug_loc(b);
                    mc_remove_branch(b);
                    mc_insert_branch(b, cur.fbb, cur.tbb, new_cond, dl);
                    made_change = true;
                    continue;
                }
            }
            if cur.tbb != MI_NONE && cur.cond == MC_COND_NONE && cur.fbb == MI_NONE && bf_is_branch_only_block(b) &&
               cur.tbb != b && !mbb_has_address_taken(b) && !mbb(b).is_eh_pad {
                dl := mbb_find_branch_debug_loc(b);
                mc_remove_branch(b);
                if bf_is_empty_block(b) {
                    i := mbb(b).first;
                    while i != MI_NONE { n := mfn.instrs[i].next; mi_erase(i); i = n; }
                }
                if mbb(b).first == MI_NONE {
                    pred_has_no_fall_through := !mbb_can_fall_through(prev_bb);
                    if pred_has_no_fall_through || !prior_unanalyzable || !mbb_is_successor(prev_bb, b) {
                        if !pred_has_no_fall_through && mbb_is_successor(prev_bb, b) && prior.tbb != b && prior.fbb != b {
                            if prior.tbb == MI_NONE {
                                assert(prior.cond == MC_COND_NONE && prior.fbb == MI_NONE, "Bad branch analysis");
                                prior.tbb = b;
                            } else {
                                assert(prior.fbb == MI_NONE, "Machine CFG out of date!");
                                prior.fbb = b;
                            }
                            prev_dl := mbb_find_branch_debug_loc(prev_bb);
                            mc_remove_branch(prev_bb);
                            mc_insert_branch(prev_bb, prior.tbb, prior.fbb, prior.cond, prev_dl);
                        }
                        pi := 0;
                        did_change := false;
                        has_branch_to_self := false;
                        while pi != mbb(b).preds.count {
                            pmbb := mbb(b).preds[pi];
                            if pmbb == b {
                                pi += 1;
                                has_branch_to_self = true;
                            } else {
                                did_change = true;
                                mbb_replace_uses_of_block_with(pmbb, b, cur.tbb);
                                for s, k: mbb(b).succs {
                                    if s != cur.tbb && !mbb_is_successor(cur.tbb, s) {
                                        assert(mbb(s).is_eh_pad, "Bad CFG");
                                        mbb_copy_successor(cur.tbb, b, k);
                                    }
                                }
                                nc: Mc_Branch;
                                if !mc_analyze_branch(pmbb, *nc, allow_modify = true) && nc.tbb != MI_NONE && nc.tbb == nc.fbb {
                                    prev_dl := mbb_find_branch_debug_loc(pmbb);
                                    mc_remove_branch(pmbb);
                                    mc_insert_branch(pmbb, nc.tbb, MI_NONE, MC_COND_NONE, prev_dl);
                                    made_change = true;
                                }
                            }
                        }
                        bf_replace_mbb_in_jump_tables(b, cur.tbb);
                        if did_change {
                            made_change = true;
                            if !has_branch_to_self return made_change;
                        }
                    }
                }
                mc_insert_branch(b, cur.tbb, MI_NONE, cur.cond, dl);
            }
        }

        if bf.enable_block_reordering && !mbb_can_fall_through(prev_bb) {
            cur_falls_thru := mbb_can_fall_through(b);
            moved := false;
            if !mbb(b).is_eh_pad {
                for pred_bb: mbb(b).preds {
                    pr: Mc_Branch;
                    if pred_bb != b && !mbb_can_fall_through(pred_bb) &&
                       !mc_analyze_branch(pred_bb, *pr, allow_modify = true) &&
                       (pr.tbb == b || pr.fbb == b) &&
                       (!cur_falls_thru || cur.tbb == MI_NONE || cur.fbb == MI_NONE) &&
                       (!cur_falls_thru || mbb(b).number >= mbb(pred_bb).number) {
                        if cur_falls_thru {
                            next_bb := mbb(b).next;
                            cur.cond = MC_COND_NONE;
                            mc_insert_branch(b, next_bb, MI_NONE, MC_COND_NONE, NONE);
                        }
                        mbb_move_after(b, pred_bb);
                        made_change = true;
                        moved = true;
                        break;
                    }
                }
            }
            if moved continue;
            if !cur_falls_thru {
                if !cur_unanalyzable {
                    moved2 := false;
                    for succ_bb: Mbb.[cur.fbb, cur.tbb] {
                        if succ_bb == MI_NONE continue;
                        succ_prev := mbb(succ_bb).prev;
                        if succ_bb != b && succ_prev != b && !mbb_can_fall_through(succ_prev) {
                            mbb_move_before(b, succ_bb);
                            made_change = true;
                            moved2 = true;
                            break;
                        }
                    }
                    if moved2 continue;
                }
                pv: Mc_Branch;
                if fall_through != MI_NONE && !mbb(fall_through).is_eh_pad && !mbb(fall_through).is_inline_asm_br_indirect_target &&
                   !mc_analyze_branch(prev_bb, *pv, allow_modify = true) && mbb_is_successor(prev_bb, fall_through) {
                    mbb_move_after(b, mfn.last_block);
                    made_change = true;
                    return made_change;
                }
            }
        }
        return made_change;
    }
    return made_change;
}

pr_branch_folder_run :: () {
    bf: Bf;
    // TargetPassConfig: tail merging is enabled at -O2 (getEnableTailMerge) and common hoisting by default, but
    // neither is ported: see the file comment
    bf_optimize_function(*bf);
}
