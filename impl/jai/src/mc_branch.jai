// Branch analysis and CFG editing on machine blocks.
// Ported from llvm/lib/Target/X86/X86InstrInfo.cpp (analyzeBranchImpl, analyzeBranch, removeBranch, insertBranch,
// reverseBranchCondition, getFallThroughMBB, isUnconditionalTailCall, getCondFromBranch) and
// llvm/lib/CodeGen/MachineBasicBlock.cpp (updateTerminator, getFallThrough, canFallThrough, isLayoutSuccessor,
// replaceSuccessor, ReplaceUsesOfBlockWith, transferSuccessors, moveBefore/moveAfter, findBranchDebugLoc,
// getFirstTerminator / getFirstNonDebugInstr / getLastNonDebugInstr).
//
// X86 branch conditions have at most one component (an X86::CondCode), so LLVM's
// SmallVector<MachineOperand> Cond is `cond: s64` here, MC_COND_NONE = empty.

MC_COND_NONE :: -1;

Mc_Branch :: struct {
    tbb: Mbb = MI_NONE;
    fbb: Mbb = MI_NONE;
    cond: s64 = MC_COND_NONE;
}

// X86::getCondFromBranch
mc_cond_from_branch :: (i: Mi) -> s64 {
    if mfn.instrs[i].opcode != X86.JCC_1 return X86.COND_INVALID;
    return mi_op(i, 1).imm;
}

// MachineBasicBlock::isLayoutSuccessor
mbb_is_layout_successor :: (b: Mbb, s: Mbb) -> bool { return s != MI_NONE && mbb(b).next == s; }

// is the instruction a terminator that analyzeBranch can see (isUnpredicatedTerminator: X86 never predicates)
mc_is_terminator :: inline (i: Mi) -> bool { return mcid_is_terminator(mfn.instrs[i].opcode); }

// X86InstrInfo::analyzeBranchImpl / analyzeBranch: returns true when the block can't be analyzed.
// `cond_branches` (optional) collects the conditional branch instructions (CondBranches).
mc_analyze_branch :: (b: Mbb, r: *Mc_Branch, allow_modify := false, cond_branches: *[..] Mi = null) -> bool {
    r.* = .{};
    i := mbb(b).last;
    while i != MI_NONE {
        cur := i;
        i = mfn.instrs[cur].prev;
        if mi_is_debug_instr(cur) continue;
        if !mc_is_terminator(cur) break;
        if !mcid_is_branch(mfn.instrs[cur].opcode) return true;
        if mfn.instrs[cur].opcode == X86.JMP_1 {
            if !allow_modify { r.tbb = cast(Mbb) mi_op(cur, 0).index; continue; }
            // If the block has any instructions after a JMP, delete them.
            n := mfn.instrs[cur].next;
            while n != MI_NONE { nn := mfn.instrs[n].next; mi_erase(n); n = nn; }
            r.cond = MC_COND_NONE;
            r.fbb = MI_NONE;
            if cond_branches cond_branches.count = 0;
            target := cast(Mbb) mi_op(cur, 0).index;
            // Delete the JMP if it's equivalent to a fall-through.
            if mbb_is_layout_successor(b, target) {
                r.tbb = MI_NONE;
                mi_erase(cur);
                i = mbb(b).last;   // I = MBB.end()
                continue;
            }
            r.tbb = target;
            continue;
        }
        code := mc_cond_from_branch(cur);
        if code == X86.COND_INVALID return true;   // Can't handle indirect branch.
        // an undef EFLAGS use: not prepared to preserve the flag
        for k: 0..mi_num_operands(cur)-1 {
            o := mi_op(cur, k);
            if o.kind == .REGISTER && o.reg == X86.EFLAGS && !(o.flags & MO_DEF) { if o.flags & MO_UNDEF return true; break; }
        }
        if r.cond == MC_COND_NONE {
            r.fbb = r.tbb;
            r.tbb = cast(Mbb) mi_op(cur, 0).index;
            r.cond = code;
            if cond_branches array_add(cond_branches, cur);
            continue;
        }
        old := r.cond;
        new_tbb := cast(Mbb) mi_op(cur, 0).index;
        if old == code && r.tbb == new_tbb continue;
        if r.tbb == new_tbb && ((old == X86.COND_P && code == X86.COND_NE) || (old == X86.COND_NE && code == X86.COND_P)) {
            code = X86.COND_NE_OR_P;
        } else if (old == X86.COND_NP && code == X86.COND_NE) || (old == X86.COND_E && code == X86.COND_P) {
            want := ifx r.fbb != MI_NONE then r.fbb else mc_get_fall_through_mbb(b, r.tbb);
            if new_tbb != want return true;
            code = X86.COND_E_AND_NP;
        } else return true;
        r.cond = code;
        if cond_branches array_add(cond_branches, cur);
    }
    return false;
}

// getFallThroughMBB (X86InstrInfo.cpp)
mc_get_fall_through_mbb :: (b: Mbb, tbb: Mbb) -> Mbb {
    ft: Mbb = MI_NONE;
    for s: mbb(b).succs {
        if mbb(s).is_eh_pad || (s == tbb && ft != MI_NONE) continue;
        if ft != MI_NONE && ft != tbb return MI_NONE;
        ft = s;
    }
    return ft;
}

// X86InstrInfo::removeBranch: returns the number of branches removed
mc_remove_branch :: (b: Mbb) -> s64 {
    count := 0;
    i := mbb(b).last;
    while i != MI_NONE {
        cur := i;
        i = mfn.instrs[cur].prev;
        if mi_is_debug_instr(cur) continue;
        if mfn.instrs[cur].opcode != X86.JMP_1 && mc_cond_from_branch(cur) == X86.COND_INVALID break;
        mi_erase(cur);
        i = mbb(b).last;
        count += 1;
    }
    return count;
}

// BuildMI(&MBB, DL, get(Opc)) at the end of the block (with the MCID's implicit operands)
mc_build_at_end :: (b: Mbb, opc: u32, dl: Md_Id) -> Mi {
    i := mi_build(b, MI_NONE, opc, dl);
    for r: mcid_implicit_defs(opc) mi_add_reg(i, r, MO_IMPLICIT_DEF);
    for r: mcid_implicit_uses(opc) mi_add_reg(i, r, MO_IMPLICIT);
    return i;
}
// BuildMI(MBB, Before, DL, get(Opc)) (with the MCID's implicit operands)
mc_build_before :: (b: Mbb, before: Mi, opc: u32, dl: Md_Id) -> Mi {
    i := mi_build(b, before, opc, dl);
    for r: mcid_implicit_defs(opc) mi_add_reg(i, r, MO_IMPLICIT_DEF);
    for r: mcid_implicit_uses(opc) mi_add_reg(i, r, MO_IMPLICIT);
    return i;
}
mc_build_jcc :: (b: Mbb, target: Mbb, cc: s64, dl: Md_Id) {
    i := mc_build_at_end(b, X86.JCC_1, dl);
    mi_add_mbb(i, target);
    mi_add_imm(i, cc);
}
mc_build_jmp :: (b: Mbb, target: Mbb, dl: Md_Id) {
    i := mc_build_at_end(b, X86.JMP_1, dl);
    mi_add_mbb(i, target);
}

// X86InstrInfo::insertBranch: returns the number of branches inserted
mc_insert_branch :: (b: Mbb, tbb: Mbb, fbb_in: Mbb, cond: s64, dl: Md_Id = NONE) -> s64 {
    assert(tbb != MI_NONE, "insertBranch must not be told to insert a fallthrough");
    fbb := fbb_in;
    if cond == MC_COND_NONE {
        assert(fbb == MI_NONE, "Unconditional branch with multiple successors!");
        mc_build_jmp(b, tbb, dl);
        return 1;
    }
    fall_thru := fbb == MI_NONE;
    count := 0;
    if cond == {
        case X86.COND_NE_OR_P;
            mc_build_jcc(b, tbb, X86.COND_NE, dl);
            mc_build_jcc(b, tbb, X86.COND_P, dl);
            count += 2;
        case X86.COND_E_AND_NP;
            if fbb == MI_NONE {
                fbb = mc_get_fall_through_mbb(b, tbb);
                assert(fbb != MI_NONE, "MBB cannot be the last block in function when the false body is a fall-through.");
            }
            mc_build_jcc(b, fbb, X86.COND_NE, dl);
            mc_build_jcc(b, tbb, X86.COND_NP, dl);
            count += 2;
        case;
            mc_build_jcc(b, tbb, cond, dl);
            count += 1;
    }
    if !fall_thru { mc_build_jmp(b, fbb, dl); count += 1; }
    return count;
}

// X86InstrInfo::reverseBranchCondition (GetOppositeBranchCondition; NE_OR_P <-> E_AND_NP): always succeeds
mc_reverse_branch_condition :: (cond: *s64) -> bool {
    if cond.* == X86.COND_NE_OR_P cond.* = X86.COND_E_AND_NP;
    else if cond.* == X86.COND_E_AND_NP cond.* = X86.COND_NE_OR_P;
    else cond.* = xl_opposite_cc(cond.*);
    return false;
}

// X86InstrInfo::isUnconditionalTailCall
mc_is_unconditional_tail_call :: (i: Mi) -> bool {
    o := mfn.instrs[i].opcode;
    return o == X86.TCRETURNdi || o == X86.TCRETURNri || o == X86.TCRETURNmi || o == X86.TCRETURNdi64 ||
           o == X86.TCRETURNri64 || o == X86.TCRETURNri64_ImpCall || o == X86.TCRETURNmi64;
}

// MachineBasicBlock::findBranchDebugLoc (the first branch's location; LLVM merges the locations of several)
mbb_find_branch_debug_loc :: (b: Mbb) -> Md_Id {
    i := mbb_first_terminator(b);
    while i != MI_NONE && !mcid_is_branch(mfn.instrs[i].opcode) i = mfn.instrs[i].next;
    if i == MI_NONE return NONE;
    return mfn.instrs[i].debug_loc;
}

// MachineBasicBlock::updateTerminator(PreviousLayoutSuccessor)
mbb_update_terminator :: (b: Mbb, prev_layout_succ: Mbb) {
    if mbb(b).succs.count == 0 return;
    r: Mc_Branch;
    dl := mbb_find_branch_debug_loc(b);
    failed := mc_analyze_branch(b, *r);
    assert(!failed, "UpdateTerminators requires analyzable predecessors!");
    if r.cond == MC_COND_NONE {
        if r.tbb != MI_NONE {
            if mbb_is_layout_successor(b, r.tbb) mc_remove_branch(b);
        } else {
            if prev_layout_succ == MI_NONE || !mbb_is_successor(b, prev_layout_succ) || mbb(prev_layout_succ).is_eh_pad return;
            if !mbb_is_layout_successor(b, prev_layout_succ) mc_insert_branch(b, prev_layout_succ, MI_NONE, MC_COND_NONE, dl);
        }
        return;
    }
    if r.fbb != MI_NONE {
        if mbb_is_layout_successor(b, r.tbb) {
            if mc_reverse_branch_condition(*r.cond) return;
            mc_remove_branch(b);
            mc_insert_branch(b, r.fbb, MI_NONE, r.cond, dl);
        } else if mbb_is_layout_successor(b, r.fbb) {
            mc_remove_branch(b);
            mc_insert_branch(b, r.tbb, MI_NONE, r.cond, dl);
        }
        return;
    }
    assert(prev_layout_succ != MI_NONE);
    if prev_layout_succ == r.tbb {
        mc_remove_branch(b);
        if !mbb_is_layout_successor(b, r.tbb) mc_insert_branch(b, r.tbb, MI_NONE, MC_COND_NONE, dl);
        return;
    }
    if mbb_is_layout_successor(b, r.tbb) {
        if mc_reverse_branch_condition(*r.cond) {
            mc_insert_branch(b, prev_layout_succ, MI_NONE, MC_COND_NONE, dl);
            return;
        }
        mc_remove_branch(b);
        mc_insert_branch(b, prev_layout_succ, MI_NONE, r.cond, dl);
    } else if !mbb_is_layout_successor(b, prev_layout_succ) {
        mc_remove_branch(b);
        mc_insert_branch(b, r.tbb, prev_layout_succ, r.cond, dl);
    }
}

// MachineBasicBlock::getFallThrough(JumpToFallThrough)
mbb_get_fall_through :: (b: Mbb, jump_to_fall_through := true) -> Mbb {
    ft := mbb(b).next;
    if ft == MI_NONE return MI_NONE;
    if !mbb_is_successor(b, ft) return MI_NONE;
    r: Mc_Branch;
    if mc_analyze_branch(b, *r) {
        l := mbb(b).last;
        return ifx (l == MI_NONE || !mcid_is_barrier(mfn.instrs[l].opcode)) then ft else MI_NONE;
    }
    if r.tbb == MI_NONE return ft;
    if jump_to_fall_through && (r.tbb == ft || r.fbb == ft) return ft;
    if r.cond == MC_COND_NONE return MI_NONE;
    return ifx r.fbb == MI_NONE then ft else MI_NONE;
}
mbb_can_fall_through :: (b: Mbb) -> bool { return mbb_get_fall_through(b) != MI_NONE; }

// MachineBasicBlock::replaceSuccessor(Old, New)
mbb_replace_successor :: (b: Mbb, old: Mbb, new: Mbb) {
    if old == new return;
    bb := mbb(b);
    old_i := -1; new_i := -1;
    for s, k: bb.succs {
        if s == old { old_i = k; if new_i >= 0 break; }
        if s == new { new_i = k; if old_i >= 0 break; }
    }
    assert(old_i >= 0, "Old is not a successor of this block");
    if new_i < 0 {
        mbb_remove_predecessor(old, b);
        array_add(*mbb(new).preds, b);
        bb.succs[old_i] = new;
        return;
    }
    if bb.succ_probs.count {
        if bb.succ_probs[new_i] != MBB_PROB_UNKNOWN bb.succ_probs[new_i] = bp_add(bb.succ_probs[new_i], bb.succ_probs[old_i]);
    }
    mbb_remove_successor_at(b, old_i);
}

// MachineBasicBlock::removePredecessor (searches from the back)
mbb_remove_predecessor :: (b: Mbb, pred: Mbb) {
    p := *mbb(b).preds;
    k := p.count - 1;
    while k >= 0 { if p.*[k] == pred { array_ordered_remove_by_index(p, k); return; } k -= 1; }
    assert(false, "Pred is not a predecessor of this block!");
}

// MachineBasicBlock::removeSuccessor(succ_iterator, NormalizeSuccProbs)
mbb_remove_successor_at :: (b: Mbb, k: s64, normalize := false) {
    bb := mbb(b);
    s := bb.succs[k];
    if bb.succ_probs.count {
        array_ordered_remove_by_index(*bb.succ_probs, k);
        if normalize mbb_normalize_succ_probs(b);
    }
    mbb_remove_predecessor(s, b);
    array_ordered_remove_by_index(*bb.succs, k);
}
mbb_remove_successor_norm :: (b: Mbb, s: Mbb, normalize := false) {
    for mbb(b).succs if it == s { mbb_remove_successor_at(b, it_index, normalize); return; }
    assert(false, "Not a current successor!");
}

// MachineBasicBlock::ReplaceUsesOfBlockWith
mbb_replace_uses_of_block_with :: (b: Mbb, old: Mbb, new: Mbb) {
    i := mbb(b).last;
    while i != MI_NONE {
        if !mc_is_terminator(i) break;
        for k: 0..mi_num_operands(i)-1 {
            o := mi_op(i, k);
            if o.kind == .MBB && cast(Mbb) o.index == old o.index = new;
        }
        i = mfn.instrs[i].prev;
    }
    mbb_replace_successor(b, old, new);
}

// MachineBasicBlock::transferSuccessors(FromMBB)
mbb_transfer_successors :: (b: Mbb, from: Mbb) {
    if b == from return;
    while mbb(from).succs.count {
        s := mbb(from).succs[0];
        if mbb(from).succ_probs.count mc_add_successor(b, s, mbb(from).succ_probs[0]);
        else mc_add_successor_without_prob(b, s);
        mbb_remove_successor_at(from, 0);
    }
}

// MachineBasicBlock::addSuccessor(Succ, Prob): the probability list is empty (disabled) or as long as Successors
mc_add_successor :: (b: Mbb, s: Mbb, prob: u32) {
    bb := mbb(b);
    if !(bb.succ_probs.count == 0 && bb.succs.count != 0) array_add(*bb.succ_probs, prob);
    array_add(*bb.succs, s);
    array_add(*mbb(s).preds, b);
}
// addSuccessorWithoutProb
mc_add_successor_without_prob :: (b: Mbb, s: Mbb) {
    bb := mbb(b);
    bb.succ_probs.count = 0;
    array_add(*bb.succs, s);
    array_add(*mbb(s).preds, b);
}

// MachineBasicBlock::moveBefore / moveAfter (MachineFunction::splice: the block keeps its number)
mbb_move_before :: (b: Mbb, new_after: Mbb) {
    if b == new_after return;
    mc_unlink_block(b);
    bb := mbb(b);
    p := mbb(new_after).prev;
    bb.prev = p; bb.next = new_after;
    mbb(new_after).prev = b;
    if p != MI_NONE mbb(p).next = b; else mfn.first_block = b;
}
mbb_move_after :: (b: Mbb, new_before: Mbb) {
    if b == new_before return;
    mc_unlink_block(b);
    bb := mbb(b);
    n := mbb(new_before).next;
    bb.prev = new_before; bb.next = n;
    mbb(new_before).next = b;
    if n != MI_NONE mbb(n).prev = b; else mfn.last_block = b;
}
mc_unlink_block :: (b: Mbb) {
    bb := mbb(b);
    if bb.prev != MI_NONE mbb(bb.prev).next = bb.next; else mfn.first_block = bb.next;
    if bb.next != MI_NONE mbb(bb.next).prev = bb.prev; else mfn.last_block = bb.prev;
    bb.prev = MI_NONE; bb.next = MI_NONE;
}

// getFirstNonDebugInstr / getLastNonDebugInstr (MI_NONE = end())
mbb_first_non_debug :: (b: Mbb) -> Mi {
    i := mbb(b).first;
    while i != MI_NONE && mi_is_debug_instr(i) i = mfn.instrs[i].next;
    return i;
}
mbb_last_non_debug :: (b: Mbb) -> Mi {
    i := mbb(b).last;
    while i != MI_NONE && mi_is_debug_instr(i) i = mfn.instrs[i].prev;
    return i;
}
