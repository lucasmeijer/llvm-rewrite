// BranchFolder ("branch-folder", Control Flow Optimizer).
// Ported from llvm/lib/CodeGen/BranchFolding.cpp: OptimizeFunction, OptimizeBranches, OptimizeBlock,
// RemoveDeadBlock, IsBetterFallthrough, the dead-jump-table sweep.
// Tail merging: TailMergeBlocks, TryTailMergeBlocks, ComputeSameTails, ProfitableToMerge, CreateCommonTailOnlyBlock,
// SplitMBBAt, mergeCommonTails, replaceTailWithBranchTo, setCommonTailEdgeWeights (live-ins via pr_live_phys.jai).
// HoistCommonCode / HoistCommonCodeInSuccs / findHoistingInsertPosAndDeps; conditional tail calls
// (X86InstrInfo::canMakeTailCallConditional / replaceBranchWithTailCall).
// (replaceBranchWithTailCall), EH scope membership (funclets only). Compare against
// llc's default.
// Also used by MachineBlockPlacement after placement (bf_optimize_function(after_placement = true)).

Bf :: struct {
    enable_tail_merge: bool;
    enable_hoist_common_code: bool;
    enable_block_reordering := true;
    after_block_placement: bool;
    min_common_tail_length: u32;
    mloops: bool;                     // MLI is passed (MachineBlockPlacement): keep mloops up to date
    merge_potentials: [..] Bf_Mp;
    same_tails: [..] Bf_Same_Tail;
    tried_merging: [] bool;           // TriedMerging, by block id (grown when blocks are added)
    reserved: [..] bool;
}

bf_optimize_function :: (bf: *Bf) -> bool {
    made_change := false;
    bf.merge_potentials.allocator = temp; bf.same_tails.allocator = temp; bf.reserved.allocator = temp;
    ra_init_reserved(*bf.reserved);
    if bf.min_common_tail_length == 0 bf.min_common_tail_length = BF_TAIL_MERGE_SIZE;
    again := true;
    while again {
        // TriedMerging is indexed by block id: size it for blocks created by the previous iteration
        if bf.tried_merging.count < mfn.blocks.count {
            n := NewArray(mfn.blocks.count + 64, bool,, allocator = temp);
            for bf.tried_merging n[it_index] = it;
            bf.tried_merging = n;
        }
        again = bf_tail_merge_blocks(bf);
        if !bf.after_block_placement || again again |= bf_optimize_branches(bf);
        if bf.enable_hoist_common_code again |= bf_hoist_common_code(bf);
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
bf_remove_dead_block :: (bf: *Bf, b: Mbb) {
    while mbb(b).succs.count mbb_remove_successor_at(b, mbb(b).succs.count - 1);
    if bf.mloops li_remove_block(mloops, b);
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
            bf_remove_dead_block(bf, b);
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

        // a block that is only a tail call: fold it into the conditional branches of its predecessors
        if !bf_is_empty_block(b) {
            tail_call := mbb_first_non_debug(b);
            if mc_is_unconditional_tail_call(tail_call) {
                preds_changed: [..] Mbb; preds_changed.allocator = temp;
                for pred: mbb(b).preds {
                    pr: Mc_Branch;
                    analyzable := !mc_analyze_branch(pred, *pr, allow_modify = true);
                    if analyzable && pr.cond != MC_COND_NONE && pr.tbb == b && pr.tbb != pr.fbb {
                        if mc_can_make_tail_call_conditional(pr.cond, tail_call) {
                            mc_replace_branch_with_tail_call(pred, pr.cond, tail_call);
                            array_add(*preds_changed, pred);
                        }
                    }
                }
                if preds_changed.count {
                    for preds_changed mbb_remove_successor_norm(it, b);
                    return true;
                }
            }
        }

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
    // TargetPassConfig::getEnableTailMerge (on above -O0 unless -enable-tail-merge=false); common hoisting is not
    // ported
    bf.enable_tail_merge = !pr_opts.no_tail_merge;
    bf.enable_hoist_common_code = !pr_opts.no_hoist_common_code;   // BranchFolderLegacy(EnableCommonHoist = true)
    mbfi_compute();   // MBFIWrapper (setBlockFreq on blocks created by tail merging)
    bf_optimize_function(*bf);
}

// ---------------------------------------------------------------- tail merging (TailMergeBlocks)

Bf_Mp :: struct { hash: u32; b: Mbb; dl: Md_Id; }          // MergePotentialsElt
Bf_Same_Tail :: struct { mp: s64; tail_start: Mi; }         // SameTailElt (MPIter as an index into merge_potentials)

BF_TAIL_MERGE_THRESHOLD :: 150;   // -tail-merge-threshold
BF_TAIL_MERGE_SIZE :: 3;          // -tail-merge-size (TII->getTailMergeSize: 3)

// HashMachineInstr (unsigned 32-bit arithmetic)
bf_hash_machine_instr :: (i: Mi) -> u32 {
    hash: u32 = mfn.instrs[i].opcode;
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        oh: u32 = 0;
        if o.kind == {
            case .REGISTER; oh = o.reg;
            case .IMMEDIATE; oh = cast,trunc(u32) o.imm;
            case .MBB; oh = cast,trunc(u32) mbb(cast(Mbb) o.index).number;
            case .FRAME_INDEX; #through;
            case .CONSTANT_POOL_INDEX; #through;
            case .JUMP_TABLE_INDEX; oh = cast,trunc(u32) o.index;
            case .GLOBAL_ADDRESS; #through;
            case .EXTERNAL_SYMBOL; oh = cast,trunc(u32) o.imm;
        }
        hash += ((oh << 3) | cast(u32) o.kind) << cast(u32) (k & 31);
    }
    return hash;
}

// HashEndOfMBB: getLastNonDebugInstr(SkipPseudoOp = false)
bf_hash_end_of_mbb :: (b: Mbb) -> u32 {
    i := mbb_last_non_debug(b);
    if i == MI_NONE return 0;
    return bf_hash_machine_instr(i);
}

bf_counts_as_instruction :: (i: Mi) -> bool { return !mi_is_debug_instr(i) && mfn.instrs[i].opcode != X86.CFI_INSTRUCTION; }

// skipBackwardPastNonInstructions: from `i` (MI_NONE = end) backwards; MI_NONE when none
bf_skip_backward :: (b: Mbb, i: Mi) -> Mi {
    cur := ifx i == MI_NONE then mbb(b).last else mfn.instrs[i].prev;
    while cur != MI_NONE {
        if bf_counts_as_instruction(cur) return cur;
        cur = mfn.instrs[cur].prev;
    }
    return MI_NONE;
}

// ComputeCommonTailLength
bf_compute_common_tail_length :: (b1: Mbb, b2: Mbb, i1: *Mi, i2: *Mi) -> u32 {
    m1: Mi = MI_NONE; m2: Mi = MI_NONE;   // end()
    len: u32 = 0;
    started := false;
    while true {
        m1 = bf_skip_backward(b1, ifx started then m1 else MI_NONE);
        m2 = bf_skip_backward(b2, ifx started then m2 else MI_NONE);
        started = true;
        if m1 == MI_NONE || m2 == MI_NONE break;
        if !mi_is_identical_to(m1, m2) || mi_is_inline_asm(m1) break;
        if (mfn.instrs[m1].flags & MIF_NO_MERGE) || (mfn.instrs[m2].flags & MIF_NO_MERGE) break;
        len += 1;
        i1.* = m1; i2.* = m2;
    }
    return len;
}

// CountTerminators
bf_count_terminators :: (b: Mbb) -> u32 {
    n: u32 = 0;
    i := mbb(b).last;
    while i != MI_NONE && mcid_is_terminator(mfn.instrs[i].opcode) { n += 1; i = mfn.instrs[i].prev; }
    return n;
}

// blockEndsInUnreachable
bf_block_ends_in_unreachable :: (b: Mbb) -> bool {
    if mbb(b).succs.count != 0 return false;
    l := mbb(b).last;
    if l == MI_NONE return true;
    opc := mfn.instrs[l].opcode;
    return !(mcid_is_return(opc) || mcid_has(opc, MCID.IndirectBranch));
}

// ProfitableToMerge
bf_profitable_to_merge :: (bf: *Bf, b1: Mbb, b2: Mbb, min_len: u32, len: *u32, i1: *Mi, i2: *Mi, succ_bb: Mbb, pred_bb: Mbb) -> bool {
    len.* = bf_compute_common_tail_length(b1, b2, i1, i2);
    if len.* == 0 return false;
    if mbb_first_non_debug(b1) == i1.* i1.* = mbb(b1).first;
    if mbb_first_non_debug(b2) == i2.* i2.* = mbb(b2).first;
    full1 := i1.* == mbb(b1).first;
    full2 := i2.* == mbb(b2).first;
    if (b1 == pred_bb || b2 == pred_bb) && (!bf.after_block_placement || mbb(b1).succs.count == 1) {
        nt := bf_count_terminators(ifx b1 == pred_bb then b2 else b1);
        if len.* > nt return true;
    }
    if full1 && full2 && bf_block_ends_in_unreachable(b1) && bf_block_ends_in_unreachable(b2) return true;
    if mbb_is_layout_successor(b1, b2) && full2 return true;
    if mbb_is_layout_successor(b2, b1) && full1 return true;
    if bf.after_block_placement && full1 && full2 {
        both_fall_through :: (b: Mbb) -> bool {
            if mbb(b).succs.count != 0 && !mbb_can_fall_through(b) return false;
            return b != mfn.first_block && mbb_can_fall_through(mbb(b).prev);
        }
        if !both_fall_through(b1) || !both_fall_through(b2) return true;
    }
    eff := len.*;
    if succ_bb != MI_NONE && b1 != pred_bb && b2 != pred_bb && (mbb(b1).succs.count == 1 || !bf.after_block_placement) &&
       !mcid_is_barrier(mfn.instrs[mbb(b1).last].opcode) && !mcid_is_barrier(mfn.instrs[mbb(b2).last].opcode)
        eff += 1;
    if eff >= min_len return true;
    opt_size := fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize);
    return eff >= 2 && opt_size && (full1 || full2);
}

// ComputeSameTails
bf_compute_same_tails :: (bf: *Bf, cur_hash: u32, min_len: u32, succ_bb: Mbb, pred_bb: Mbb) -> u32 {
    mp := bf.merge_potentials;
    max_len: u32 = 0;
    bf.same_tails.count = 0;
    highest := mp.count - 1;
    cur := mp.count - 1;
    while cur != 0 && mp[cur].hash == cur_hash {
        i := cur - 1;
        while mp[i].hash == cur_hash {
            len: u32; t1, t2: Mi;
            if bf_profitable_to_merge(bf, mp[cur].b, mp[i].b, min_len, *len, *t1, *t2, succ_bb, pred_bb) {
                if len > max_len {
                    bf.same_tails.count = 0;
                    max_len = len;
                    highest = cur;
                    array_add(*bf.same_tails, .{cur, t1});
                }
                if highest == cur && len == max_len array_add(*bf.same_tails, .{i, t2});
            }
            if i == 0 break;
            i -= 1;
        }
        cur -= 1;
    }
    return max_len;
}

// FixTail
bf_fix_tail :: (cur: Mbb, succ_bb: Mbb, branch_dl: Md_Id) {
    i := mbb(cur).next;
    dl := mbb_find_branch_debug_loc(cur);
    if dl == NONE dl = branch_dl;
    r: Mc_Branch;
    if i != MI_NONE && !mc_analyze_branch(cur, *r, allow_modify = true) {
        if r.tbb == i && r.cond != MC_COND_NONE && r.fbb == MI_NONE {
            c := r.cond;
            if !mc_reverse_branch_condition(*c) {
                mc_remove_branch(cur);
                mc_insert_branch(cur, succ_bb, MI_NONE, c, dl);
                return;
            }
        }
    }
    mc_insert_branch(cur, succ_bb, MI_NONE, MC_COND_NONE, dl);
}

// RemoveBlocksWithHash
bf_remove_blocks_with_hash :: (bf: *Bf, cur_hash: u32, succ_bb: Mbb, pred_bb: Mbb, branch_dl: Md_Id) {
    mp := *bf.merge_potentials;
    cur := mp.count - 1;
    while mp.*[cur].hash == cur_hash {
        b := mp.*[cur].b;
        if succ_bb != MI_NONE && b != pred_bb bf_fix_tail(b, succ_bb, branch_dl);
        if cur == 0 break;
        cur -= 1;
    }
    if mp.*[cur].hash != cur_hash cur += 1;
    mp.count = cur;
}

// EstimateRuntime(begin, end)
bf_estimate_runtime :: (from: Mi, to: Mi) -> u32 {
    t: u32 = 0;
    i := from;
    while i != MI_NONE && i != to {
        if bf_counts_as_instruction(i) {
            if mi_is_call(i) t += 10;
            else if mi_may_load(i) || mi_may_store(i) t += 2;
            else t += 1;
        }
        i = mfn.instrs[i].next;
    }
    return t;
}

// SplitMBBAt (TII->isLegalToSplitMBBAt is true on X86)
bf_split_mbb_at :: (bf: *Bf, cur: Mbb, at: Mi, ir_bb: Value_Id) -> Mbb {
    nb := mbb_create(ir_bb);
    mf_insert_block(mbb(cur).next, nb);
    mbb_transfer_successors(nb, cur);
    mc_add_successor_without_prob_if_none(cur, nb);
    i := at;
    while i != MI_NONE { n := mfn.instrs[i].next; mi_move_before(i, nb, MI_NONE); i = n; }
    if bf.mloops {
        l := mloop_for(cur);
        if l != NONE li_add_basic_block_to_loop(mloops, l, nb);
    }
    if mbfi mbfi_set_block_freq(nb, mbfi_get_block_freq(cur));
    lpr2_compute_and_add_live_ins(nb, bf.reserved);
    return nb;
}

// CreateCommonTailOnlyBlock
bf_create_common_tail_only_block :: (bf: *Bf, pred_bb: *Mbb, succ_bb: Mbb, common_tail_index: *s64) -> bool {
    common_tail_index.* = 0;
    time_estimate: u32 = 0xFFFF_FFFF;
    for st, k: bf.same_tails {
        b := bf.merge_potentials[st.mp].b;
        if b == pred_bb.* { common_tail_index.* = k; break; }
        t := bf_estimate_runtime(mbb(b).first, st.tail_start);
        if t <= time_estimate { time_estimate = t; common_tail_index.* = k; }
    }
    st := bf.same_tails[common_tail_index.*];
    b := bf.merge_potentials[st.mp].b;
    ir_bb := ifx succ_bb != MI_NONE && mbb(b).succs.count == 1 then mbb(succ_bb).ir_block else mbb(b).ir_block;
    nb := bf_split_mbb_at(bf, b, st.tail_start, ir_bb);
    bf.merge_potentials[st.mp].b = nb;
    bf.same_tails[common_tail_index.*].tail_start = mbb(nb).first;
    if pred_bb.* == b pred_bb.* = nb;
    return true;
}

// mergeOperations: memory operands and undef flags of the common tail
bf_merge_operations :: (start: Mi, common: Mbb) {
    b := mfn.instrs[start].parent;
    len := 0;
    i := start;
    while i != MI_NONE { len += 1; i = mfn.instrs[i].next; }
    mi_ := mbb(b).last;
    mc := mbb(common).last;
    while len > 0 {
        len -= 1;
        if !bf_counts_as_instruction(mi_) { mi_ = mfn.instrs[mi_].prev; continue; }
        while mc != MI_NONE && !bf_counts_as_instruction(mc) mc = mfn.instrs[mc].prev;
        if mi_may_load(mc) || mi_may_store(mc) bf_clone_merged_mem_refs(mc, mi_);
        // mergeUndefFlag
        for k: 0..mi_num_operands(mc)-1 {
            o := mi_op(mc, k);
            if o.kind == .REGISTER && (o.flags & MO_UNDEF) && !(mi_op(mi_, k).flags & MO_UNDEF) o.flags &= ~MO_UNDEF;
        }
        mi_ = mfn.instrs[mi_].prev;
        mc = mfn.instrs[mc].prev;
    }
}

// cloneMergedMemRefs(MF, {Common, Other})
bf_clone_merged_mem_refs :: (common: Mi, other: Mi) {
    a := *mfn.instrs[common].mem_ops;
    if a.count == 0 return;
    b := mfn.instrs[other].mem_ops;
    same := a.count == b.count;
    if same for k: 0..a.count-1 if !bf_mmo_equal(mfn.mem_operands[a.*[k]], mfn.mem_operands[b[k]]) { same = false; break; }
    if same return;
    if b.count == 0 { a.count = 0; return; }
    for b array_add(a, it);
}
bf_mmo_equal :: (x: Mach_Mem_Operand, y: Mach_Mem_Operand) -> bool {
    return x.flags == y.flags && x.ptr_kind == y.ptr_kind && x.ptr_value == y.ptr_value && x.ptr_fi == y.ptr_fi &&
           x.ptr_sym == y.ptr_sym && x.offset == y.offset && x.addrspace == y.addrspace && x.mem_ty.kind == y.mem_ty.kind &&
           x.mem_ty.bits == y.mem_ty.bits && x.mem_ty.elems == y.mem_ty.elems && x.size_unknown == y.size_unknown &&
           x.base_align_log2 == y.base_align_log2 && x.tbaa == y.tbaa && x.tbaa_struct == y.tbaa_struct &&
           x.scope == y.scope && x.noalias == y.noalias && x.ranges == y.ranges && x.sync_scope == y.sync_scope &&
           x.ordering == y.ordering && x.failure_ordering == y.failure_ordering;
}

// mergeCommonTails
bf_merge_common_tails :: (bf: *Bf, common_tail_index: s64) {
    b := bf.merge_potentials[bf.same_tails[common_tail_index].mp].b;
    for st, k: bf.same_tails if k != common_tail_index bf_merge_operations(st.tail_start, b);
    // debug locations: getMergedLocation (kept as the common block's; no line tables are compared)
    // UpdateLiveIns
    new_live_ins: Ra_Live_Phys;
    lpr2_compute_live_ins(*new_live_ins, b);
    for pred: mbb(b).preds {
        live: Ra_Live_Phys; ra_lpr_init(*live);
        lpr2_add_live_outs(*live, pred);
        insert_before := mbb_first_terminator(pred);
        for r: new_live_ins.dense {
            if !lpr2_available(*live, bf.reserved, r) continue;
            skip := false;
            for s: x86_reg_superregs(r) if ra_lpr_contains(*new_live_ins, s) && !bf.reserved[s] { skip = true; break; }
            if skip continue;
            d := mi_build(pred, insert_before, X86.IMPLICIT_DEF);
            mi_add_reg(d, r, MO_DEF);
        }
    }
    mbb(b).live_ins.count = 0;
    ra_add_live_ins_from(b, *new_live_ins, bf.reserved);
}

// setCommonTailEdgeWeights
bf_set_common_tail_edge_weights :: (bf: *Bf, tail: Mbb) {
    n := mbb(tail).succs.count;
    edge_freqs := NewArray(n, u64,, allocator = temp);
    acc: u64 = 0;
    for st: bf.same_tails {
        src := bf.merge_potentials[st.mp].b;
        f := mbfi_get_block_freq(src);
        acc = bf_add(acc, f);
        if n <= 1 continue;
        for s, k: mbb(tail).succs edge_freqs[k] = bf_add(edge_freqs[k], bp_scale(mbpi_get_edge_prob(src, s), f));
    }
    mbfi_set_block_freq(tail, acc);
    if n <= 1 return;
    sum: u64 = 0;
    for edge_freqs sum += it;
    if sum > 0 {
        bb := mbb(tail);
        if bb.succ_probs.count == 0 { for 0..n-1 array_add(*bb.succ_probs, MBB_PROB_UNKNOWN); }
        for k: 0..n-1 bb.succ_probs[k] = bp_get(edge_freqs[k], sum);
    }
}

// replaceTailWithBranchTo + TargetInstrInfo::ReplaceTailWithBranchTo
bf_replace_tail_with_branch_to :: (bf: *Bf, old_inst: Mi, new_dest: Mbb) {
    old := mfn.instrs[old_inst].parent;
    live: Ra_Live_Phys; ra_lpr_init(*live);
    lpr2_add_live_outs(*live, old);
    i := mbb(old).last;
    while true {
        lpr2_step_backward(*live, i);
        if i == old_inst break;
        i = mfn.instrs[i].prev;
    }
    for li: mbb(new_dest).live_ins {
        if !lpr2_available(*live, bf.reserved, li.reg) continue;
        d := mi_build(old, old_inst, X86.IMPLICIT_DEF);
        mi_add_reg(d, li.reg, MO_DEF);
    }
    // TargetInstrInfo::ReplaceTailWithBranchTo
    while mbb(old).succs.count mbb_remove_successor_at(old, 0);
    dl := mfn.instrs[old_inst].debug_loc;
    t := old_inst;
    while t != MI_NONE { n := mfn.instrs[t].next; mi_erase(t); t = n; }
    if mbb(old).next != new_dest mc_insert_branch(old, new_dest, MI_NONE, MC_COND_NONE, dl);
    mc_add_successor_without_prob_if_none(old, new_dest);
}

// TryTailMergeBlocks
bf_try_tail_merge_blocks :: (bf: *Bf, succ_bb: Mbb, pred_bb_in: Mbb, min_len: u32) -> bool {
    pred_bb := pred_bb_in;
    made_change := false;
    mp := *bf.merge_potentials;
    // array_pod_sort by (hash, block number)
    for i: 1..mp.count-1 {
        x := mp.*[i]; j := i - 1;
        while j >= 0 && (mp.*[j].hash > x.hash || (mp.*[j].hash == x.hash && mbb(mp.*[j].b).number > mbb(x.b).number)) { mp.*[j + 1] = mp.*[j]; j -= 1; }
        mp.*[j + 1] = x;
    }
    while mp.count > 1 {
        cur_hash := mp.*[mp.count - 1].hash;
        branch_dl := mp.*[mp.count - 1].dl;
        max_len := bf_compute_same_tails(bf, cur_hash, min_len, succ_bb, pred_bb);
        if bf.same_tails.count == 0 {
            bf_remove_blocks_with_hash(bf, cur_hash, succ_bb, pred_bb, branch_dl);
            continue;
        }
        entry := mfn.first_block;
        st := bf.same_tails;
        whole :: (bf: *Bf, k: s64) -> bool { e := bf.same_tails[k]; return e.tail_start == mbb(bf.merge_potentials[e.mp].b).first; }
        blk :: (bf: *Bf, k: s64) -> Mbb { return bf.merge_potentials[bf.same_tails[k].mp].b; }
        common_tail_index := st.count;
        if st.count == 2 && mbb_is_layout_successor(blk(bf, 0), blk(bf, 1)) && whole(bf, 1) && !mbb(blk(bf, 1)).is_eh_pad
            common_tail_index = 1;
        else if st.count == 2 && mbb_is_layout_successor(blk(bf, 1), blk(bf, 0)) && whole(bf, 0) && !mbb(blk(bf, 0)).is_eh_pad
            common_tail_index = 0;
        else {
            for k: 0..st.count-1 {
                b := blk(bf, k);
                if (b == entry || mbb(b).is_eh_pad) && whole(bf, k) continue;
                if b == pred_bb { common_tail_index = k; break; }
                if whole(bf, k) common_tail_index = k;
            }
        }
        if common_tail_index == st.count || (blk(bf, common_tail_index) == pred_bb && !whole(bf, common_tail_index)) {
            if !bf_create_common_tail_only_block(bf, *pred_bb, succ_bb, *common_tail_index) {
                bf_remove_blocks_with_hash(bf, cur_hash, succ_bb, pred_bb, branch_dl);
                continue;
            }
        }
        b := blk(bf, common_tail_index);
        bf_set_common_tail_edge_weights(bf, b);
        bf_merge_common_tails(bf, common_tail_index);
        // erase the merged elements (SameTails are in descending MergePotentials order, so indices stay valid)
        for k: 0..bf.same_tails.count-1 {
            if k == common_tail_index continue;
            bf_replace_tail_with_branch_to(bf, bf.same_tails[k].tail_start, b);
            array_ordered_remove_by_index(mp, bf.same_tails[k].mp);
        }
        made_change = true;
    }
    return made_change;
}

// TailMergeBlocks
bf_tail_merge_blocks :: (bf: *Bf) -> bool {
    made_change := false;
    if !bf.enable_tail_merge return false;
    mp := *bf.merge_potentials;
    mp.count = 0;
    b := mfn.first_block;
    while b != MI_NONE {
        if mp.count == BF_TAIL_MERGE_THRESHOLD break;
        if !bf_tried(bf, b) && mbb(b).succs.count == 0 array_add(mp, .{bf_hash_end_of_mbb(b), b, mbb_find_branch_debug_loc(b)});
        b = mbb(b).next;
    }
    if mp.count == BF_TAIL_MERGE_THRESHOLD for mp.* bf_set_tried(bf, it.b);
    if mp.count >= 2 made_change |= bf_try_tail_merge_blocks(bf, MI_NONE, MI_NONE, bf.min_common_tail_length);

    ib := mbb(mfn.first_block).next;
    while ib != MI_NONE {
        defer ib = mbb(ib).next;
        if mbb(ib).preds.count < 2 continue;
        unique: [..] Mbb; unique.allocator = temp;
        pred_bb := mbb(ib).prev;
        mp.count = 0;
        ml: Loop_Id = NONE;
        if bf.after_block_placement && bf.mloops {
            ml = mloop_for(ib);
            if ml != NONE && ib == mloop_header(ml) continue;
        }
        for pbb: mbb(ib).preds {
            if mp.count == BF_TAIL_MERGE_THRESHOLD break;
            if bf_tried(bf, pbb) continue;
            if pbb == ib continue;
            dup := false;
            for unique if it == pbb { dup = true; break; }
            if dup continue;
            array_add(*unique, pbb);
            if mbb_has_eh_pad_successor(pbb) continue;
            if bf.after_block_placement && bf.mloops && ml != mloop_for(pbb) continue;
            r: Mc_Branch;
            if !mc_analyze_branch(pbb, *r, allow_modify = true) {
                new_cond := r.cond;
                if r.cond != MC_COND_NONE && r.tbb == ib {
                    if mc_reverse_branch_condition(*new_cond) continue;
                    if r.fbb == MI_NONE {
                        nx := mbb(pbb).next;
                        if nx != MI_NONE r.fbb = nx;
                    }
                }
                dl := mbb_find_branch_debug_loc(pbb);
                if r.tbb != MI_NONE && (r.cond == MC_COND_NONE || r.fbb != MI_NONE) {
                    mc_remove_branch(pbb);
                    if r.cond != MC_COND_NONE mc_insert_branch(pbb, ifx r.tbb == ib then r.fbb else r.tbb, MI_NONE, new_cond, dl);
                }
                array_add(mp, .{bf_hash_end_of_mbb(pbb), pbb, dl});
            }
        }
        if mp.count == BF_TAIL_MERGE_THRESHOLD for mp.* bf_set_tried(bf, it.b);
        if mp.count >= 2 made_change |= bf_try_tail_merge_blocks(bf, ib, pred_bb, bf.min_common_tail_length);
        pred_bb = mbb(ib).prev;
        if mp.count == 1 && mp.*[0].b != pred_bb bf_fix_tail(mp.*[0].b, ib, mp.*[0].dl);
    }
    return made_change;
}

bf_tried :: (bf: *Bf, b: Mbb) -> bool { return b < bf.tried_merging.count && bf.tried_merging[b]; }
bf_set_tried :: (bf: *Bf, b: Mbb) {
    if b >= bf.tried_merging.count {
        n := NewArray(mfn.blocks.count + 64, bool,, allocator = temp);
        for bf.tried_merging n[it_index] = it;
        bf.tried_merging = n;
    }
    bf.tried_merging[b] = true;
}

// ---------------------------------------------------------------- HoistCommonCode

// addRegAndItsAliases into a set (physical registers only after register allocation)
bf_set_add_aliases :: (set: *[..] Mreg, r: Mreg) { for a: x86_reg_aliases(r) array_add_if_unique(set, a); }
bf_set_has :: (set: [] Mreg, r: Mreg) -> bool { for set if it == r return true; return false; }
bf_set_erase :: (set: *[..] Mreg, r: Mreg) -> bool {
    for set.* if it == r { array_unordered_remove_by_index(set, it_index); return true; }
    return false;
}

// findHoistingInsertPosAndDeps: MI_NONE + false = MBB->end()
bf_find_hoisting_insert_pos :: (b: Mbb, uses: *[..] Mreg, defs: *[..] Mreg) -> Mi, bool {
    loc := mbb_first_terminator(b);
    if loc == MI_NONE return MI_NONE, false;   // isUnpredicatedTerminator(end()) is not reached: a block with Cond has one
    for k: 0..mi_num_operands(loc)-1 {
        o := mi_op(loc, k);
        if o.kind != .REGISTER || o.reg == 0 continue;
        if !(o.flags & MO_DEF) bf_set_add_aliases(uses, o.reg);
        else {
            if !(o.flags & MO_DEAD) return MI_NONE, false;
            bf_set_add_aliases(defs, o.reg);
        }
    }
    if uses.count == 0 return loc, true;
    if loc == mbb(b).first return loc, true;
    pi := mfn.instrs[loc].prev;
    while pi != MI_NONE && mi_is_debug_instr(pi) && pi != mbb(b).first pi = mfn.instrs[pi].prev;   // prev_nodbg
    is_def := false;
    for k: 0..mi_num_operands(pi)-1 {
        o := mi_op(pi, k);
        if o.kind == .REGISTER_MASK return loc, true;
        if o.kind != .REGISTER || !(o.flags & MO_DEF) || o.reg == 0 continue;
        if bf_set_has(uses.*, o.reg) { is_def = true; break; }
    }
    if !is_def return loc, true;
    dont_move_across_store := true;
    if !mi_is_safe_to_move(pi, *dont_move_across_store) return MI_NONE, false;
    for k: 0..mi_num_operands(pi)-1 {
        o := mi_op(pi, k);
        if o.kind != .REGISTER || o.reg == 0 continue;
        if !(o.flags & MO_DEF) bf_set_add_aliases(uses, o.reg);
        else {
            if bf_set_erase(uses, o.reg) for s: x86_reg_subregs(o.reg) bf_set_erase(uses, s);
            bf_set_add_aliases(defs, o.reg);
        }
    }
    return pi, true;
}

// recomputeLiveIns: true when the live-ins changed
bf_recompute_live_ins :: (b: Mbb, reserved: [] bool) -> bool {
    old: [..] Mbb_Live_In; old.allocator = temp;
    for mbb(b).live_ins array_add(*old, it);
    mbb(b).live_ins.count = 0;
    lpr2_compute_and_add_live_ins(b, reserved);
    mbb_sort_unique_live_ins(b);
    nl := mbb(b).live_ins;
    if nl.count != old.count return true;
    for nl if it.reg != old[it_index].reg || it.lane_mask != old[it_index].lane_mask return true;
    return false;
}

// HoistCommonCodeInSuccs
bf_hoist_common_code_in_succs :: (bf: *Bf, b: Mbb) -> bool {
    r: Mc_Branch;
    if mc_analyze_branch(b, *r, allow_modify = true) || r.tbb == MI_NONE || r.cond == MC_COND_NONE return false;
    tbb := r.tbb; fbb := r.fbb;
    if fbb == MI_NONE for s: mbb(b).succs if s != tbb { fbb = s; break; }
    if fbb == MI_NONE return false;
    if mbb(tbb).preds.count > 1 || mbb(fbb).preds.count > 1 return false;
    uses: [..] Mreg; uses.allocator = temp;
    defs: [..] Mreg; defs.allocator = temp;
    loc, ok := bf_find_hoisting_insert_pos(b, *uses, *defs);
    if !ok return false;
    has_dups := false;
    active_defs: [..] Mreg; active_defs.allocator = temp;
    all_defs: [..] Mreg; all_defs.allocator = temp;
    tib := mbb(tbb).first; fib := mbb(fbb).first;
    while tib != MI_NONE && fib != MI_NONE {
        while tib != MI_NONE && mi_is_debug_instr(tib) tib = mfn.instrs[tib].next;
        while fib != MI_NONE && mi_is_debug_instr(fib) fib = mfn.instrs[fib].next;
        if tib == MI_NONE || fib == MI_NONE break;
        if !mi_is_identical_to(tib, fib, .CHECK_KILL_DEAD) break;
        safe := true;
        for k: 0..mi_num_operands(tib)-1 {
            o := mi_op(tib, k);
            if o.kind == .REGISTER_MASK { safe = false; break; }
            if o.kind != .REGISTER || o.reg == 0 continue;
            if o.flags & MO_DEF {
                if bf_set_has(uses, o.reg) { safe = false; break; }
                if bf_set_has(defs, o.reg) && !(o.flags & MO_DEAD) { safe = false; break; }
            } else if !bf_set_has(active_defs, o.reg) {
                if bf_set_has(defs, o.reg) { safe = false; break; }
                if (o.flags & MO_KILL) && bf_set_has(uses, o.reg) o.flags &= ~MO_KILL;
            }
        }
        if !safe break;
        dont_move_across_store := true;
        if !mi_is_safe_to_move(tib, *dont_move_across_store) break;
        for k: 0..mi_num_operands(tib)-1 {
            o := mi_op(tib, k);
            if o.kind != .REGISTER || (o.flags & MO_DEF) || !(o.flags & MO_KILL) || o.reg == 0 continue;
            if !bf_set_has(all_defs, o.reg) continue;
            for a: x86_reg_aliases(o.reg) bf_set_erase(*active_defs, a);
        }
        for k: 0..mi_num_operands(tib)-1 {
            o := mi_op(tib, k);
            if o.kind != .REGISTER || !(o.flags & MO_DEF) || (o.flags & MO_DEAD) || o.reg == 0 continue;
            bf_set_add_aliases(*active_defs, o.reg);
            bf_set_add_aliases(*all_defs, o.reg);
        }
        has_dups = true;
        tib = mfn.instrs[tib].next;
        fib = mfn.instrs[fib].next;
    }
    if !has_dups return false;
    // move [TBB->begin(), TIB) before Loc (no debug instructions reach here), merging the undef flags of FBB's copy
    fi := mbb(fbb).first;
    ti := mbb(tbb).first;
    while ti != tib {
        n := mfn.instrs[ti].next;
        if tbb != fbb {
            for k: 0..mi_num_operands(ti)-1 {
                o := mi_op(ti, k);
                if o.kind == .REGISTER && (o.flags & MO_UNDEF) && !(mi_op(fi, k).flags & MO_UNDEF) o.flags &= ~MO_UNDEF;
            }
            fi = mfn.instrs[fi].next;
        }
        mi_move_before(ti, b, loc);
        ti = n;
    }
    // FBB->erase(FBB->begin(), FIB)
    e := mbb(fbb).first;
    while e != MI_NONE && e != fib { n := mfn.instrs[e].next; mi_erase(e); e = n; }
    // fullyRecomputeLiveIns({TBB, FBB})
    while true {
        any := false;
        if bf_recompute_live_ins(tbb, bf.reserved) any = true;
        if bf_recompute_live_ins(fbb, bf.reserved) any = true;
        if !any break;
    }
    return true;
}

// HoistCommonCode
bf_hoist_common_code :: (bf: *Bf) -> bool {
    made_change := false;
    b := mfn.first_block;
    while b != MI_NONE { n := mbb(b).next; made_change |= bf_hoist_common_code_in_succs(bf, b); b = n; }
    return made_change;
}

// X86InstrInfo::canMakeTailCallConditional (small code model: no kernel thunks)
mc_can_make_tail_call_conditional :: (cond: s64, tail_call: Mi) -> bool {
    opc := mfn.instrs[tail_call].opcode;
    if opc != X86.TCRETURNdi && opc != X86.TCRETURNdi64 return false;
    if cond > X86.LAST_VALID_COND return false;
    if mfn.x86.tc_return_addr_delta != 0 || mi_op(tail_call, 1).imm != 0 return false;
    return true;
}

// X86InstrInfo::replaceBranchWithTailCall
mc_replace_branch_with_tail_call :: (b: Mbb, cond: s64, tail_call: Mi) {
    i := mbb(b).last;
    while i != MI_NONE {
        if mi_is_debug_instr(i) { i = mfn.instrs[i].prev; continue; }
        assert(mcid_is_branch(mfn.instrs[i].opcode), "Can't find the branch to replace!");
        if mc_cond_from_branch(i) == cond break;
        i = mfn.instrs[i].prev;
    }
    opc := ifx mfn.instrs[tail_call].opcode == X86.TCRETURNdi then cast(u32) X86.TCRETURNdicc else X86.TCRETURNdi64cc;
    // findDebugLoc(I): the first non-debug instruction's location from I on
    dl := mfn.instrs[i].debug_loc;
    n := mc_build_before(b, i, opc, dl);
    src := mfn.operands[mi_op_id(tail_call, 0)];
    src.parent = MI_NONE; src.reg_prev = MI_NONE; src.reg_next = MI_NONE; src.tied_to = 0;
    mi_add_operand(n, src);
    mi_add_imm(n, 0);
    mi_add_imm(n, cond);
    // copyImplicitOps(TailCall): implicit registers and register masks beyond the MCID operands
    for k: cast(s64) mcid_num_operands(mfn.instrs[tail_call].opcode)..mi_num_operands(tail_call)-1 {
        o := mfn.operands[mi_op_id(tail_call, k)];
        if !((o.kind == .REGISTER && (o.flags & MO_IMPLICIT)) || o.kind == .REGISTER_MASK) continue;
        o.parent = MI_NONE; o.reg_prev = MI_NONE; o.reg_next = MI_NONE; o.tied_to = 0;
        mi_add_operand(n, o);
    }
    live: Ra_Live_Phys; ra_lpr_init(*live);
    lpr2_add_live_outs(*live, b);
    clobbers: [..] Lpr_Clobber; clobbers.allocator = temp;
    lpr2_step_forward(*live, n, *clobbers);
    for c: clobbers {
        mi_add_reg(n, c.reg, MO_IMPLICIT);
        mi_add_reg(n, c.reg, MO_IMPLICIT_DEF);
    }
    mi_erase(i);
}
