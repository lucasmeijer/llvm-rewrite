// TailDuplicator and the post-RA "tailduplication" pass.
// Ported from llvm/lib/CodeGen/TailDuplicator.cpp (shouldTailDuplicate, isSimpleBB, canCompletelyDuplicateBB,
// duplicateSimpleBB, canTailDuplicate, tailDuplicate, tailDuplicateAndUpdate, tailDuplicateBlocks,
// duplicateInstruction, removeDeadBlock) and llvm/lib/CodeGen/TailDuplication.cpp (TailDuplicateLegacy).
// Only the after-register-allocation mode (PreRegAlloc = false) is ported: no PHIs, no SSA updating. A pre-RA
// caller (early-tailduplication) fails loudly in td_init.
// Also used by MachineBlockPlacement in layout mode (TailDupPlacement).

TD_TAIL_DUPLICATE_SIZE :: 2;    // -tail-dup-size

Td :: struct {
    pre_reg_alloc: bool;
    layout_mode: bool;
    tail_dup_size: u32;          // 0 = -tail-dup-size
}

td_init :: (td: *Td, pre_reg_alloc: bool, layout_mode: bool, tail_dup_size: u32 = 0) {
    if pre_reg_alloc fatal("unsupported: TailDuplicator before register allocation (PHI/SSA updating not ported)");
    td.pre_reg_alloc = pre_reg_alloc;
    td.layout_mode = layout_mode;
    td.tail_dup_size = tail_dup_size;
}

mbb_has_eh_pad_successor :: (b: Mbb) -> bool { for mbb(b).succs if mbb(it).is_eh_pad return true; return false; }

// MachineBasicBlock::terminatorIsComputedGotoWithSuccessors
mbb_terminator_is_computed_goto_with_successors :: (b: Mbb) -> bool {
    l := mbb(b).last;
    if l == MI_NONE || !mcid_has(mfn.instrs[l].opcode, MCID.IndirectBranch) || mbb(b).succs.count == 0 return false;
    for mbb(b).succs if mbb(it).address_taken_ir_block == NONE return false;
    return true;
}

// TII->duplicate / MachineFunction::cloneMachineInstr: a copy of `src` inserted before `before` in `b`
mc_clone_instr :: (b: Mbb, before: Mi, src: Mi) -> Mi {
    s := mfn.instrs[src];
    i := mi_build(b, before, s.opcode, s.debug_loc);
    for k: 0..cast(s64) s.num_ops-1 {
        op := mfn.operands[s.ops_start + cast(u32) k];
        op.parent = MI_NONE; op.reg_prev = MI_NONE; op.reg_next = MI_NONE; op.tied_to = 0;
        mi_add_operand(i, op);
    }
    // replicate the ties (addOperand was not able to do it reliably)
    for k: 0..cast(s64) s.num_ops-1 mi_op(i, k).tied_to = mfn.operands[s.ops_start + cast(u32) k].tied_to;
    d := mi(i);
    d.flags = s.flags;
    for s.mem_ops array_add(*d.mem_ops, it);
    d.pre_sym = s.pre_sym; d.post_sym = s.post_sym;
    return i;
}

// shouldTailDuplicate
td_should_tail_duplicate :: (td: *Td, is_simple: bool, tail: Mbb) -> bool {
    if !td.layout_mode && mbb_can_fall_through(tail) return false;
    if mbb_is_successor(tail, tail) return false;
    max_dup: u32 = ifx td.tail_dup_size == 0 then TD_TAIL_DUPLICATE_SIZE else td.tail_dup_size;
    if fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize) max_dup = 1;
    r: Mc_Branch;
    if mc_analyze_branch(tail, *r) && mbb_can_fall_through(tail) return false;
    has_indirect_br := false;
    has_computed_goto := false;
    if mbb(tail).last != MI_NONE {
        has_indirect_br = mcid_has(mfn.instrs[mbb(tail).last].opcode, MCID.IndirectBranch);
        has_computed_goto = mbb_terminator_is_computed_goto_with_successors(tail);
    }
    if has_computed_goto && !td.pre_reg_alloc max_dup = max(max_dup, 10);
    instr_count: u32 = 0;
    i := mbb(tail).first;
    while i != MI_NONE {
        opc := mfn.instrs[i].opcode;
        // CFI instructions are NotDuplicable but may be duplicated for DWARF (not Darwin)
        if mcid_has(opc, MCID.NotDuplicable) && opc != X86.CFI_INSTRUCTION return false;
        if mi_is_convergent(i) return false;
        if opc == X86.INLINEASM_BR return false;
        if opc != X86.PHI && !mcid_is_meta(opc) instr_count += 1;
        if instr_count > max_dup return false;
        i = mfn.instrs[i].next;
    }
    // (PHI operand sub-register check: no PHIs after register allocation)
    if is_simple return true;
    if !td.pre_reg_alloc return true;
    return false;
}

// isSimpleBB
td_is_simple_bb :: (tail: Mbb) -> bool {
    if mbb(tail).succs.count != 1 return false;
    if mbb(tail).preds.count == 0 return false;
    i := mbb_first_non_debug(tail);
    if i == MI_NONE return true;
    opc := mfn.instrs[i].opcode;
    // isUnconditionalBranch: isBranch && isBarrier && !isIndirectBranch
    return mcid_is_branch(opc) && mcid_is_barrier(opc) && !mcid_has(opc, MCID.IndirectBranch);
}

// duplicateSimpleBB
td_duplicate_simple_bb :: (td: *Td, tail: Mbb, tdbbs: *[..] Mbb) -> bool {
    preds: [..] Mbb; preds.allocator = temp;
    for mbb(tail).preds array_add(*preds, it);
    changed := false;
    succs_of_tail := mbb(tail).succs;
    for pred: preds {
        if mbb_has_eh_pad_successor(pred) continue;
        // bothUsedInPHI: no PHIs after register allocation
        r: Mc_Branch;
        if mc_analyze_branch(pred, *r) continue;
        changed = true;
        new_target := mbb(tail).succs[0];
        next_bb := mbb(pred).next;
        tbb := r.tbb; fbb := r.fbb; cond := r.cond;
        if cond == MC_COND_NONE fbb = tbb;
        if tbb == MI_NONE tbb = next_bb;
        if fbb == MI_NONE fbb = next_bb;
        if fbb == tail fbb = new_target;
        if tbb == tail tbb = new_target;
        if tbb == fbb { cond = MC_COND_NONE; fbb = MI_NONE; }
        if fbb == next_bb fbb = MI_NONE;
        if tbb == next_bb && fbb == MI_NONE tbb = MI_NONE;
        dl := mbb_find_branch_debug_loc(pred);
        mc_remove_branch(pred);
        if !mbb_is_successor(pred, new_target) mbb_replace_successor(pred, tail, new_target);
        else {
            mbb_remove_successor_norm(pred, tail, normalize = true);
            assert(mbb(pred).succs.count <= 1);
        }
        if tbb != MI_NONE mc_insert_branch(pred, tbb, fbb, cond, dl);
        array_add(tdbbs, pred);
    }
    return changed;
}

// canTailDuplicate
td_can_tail_duplicate :: (tail: Mbb, pred: Mbb) -> bool {
    if mbb(pred).succs.count > 1 return false;
    r: Mc_Branch;
    if mc_analyze_branch(pred, *r) return false;
    if r.cond != MC_COND_NONE return false;
    if mbb(tail).is_inline_asm_br_indirect_target return false;
    return true;
}

// duplicateInstruction (after register allocation: a plain clone; CFI_INSTRUCTION is rebuilt with the same index)
td_duplicate_instruction :: (i: Mi, pred: Mbb) {
    opc := mfn.instrs[i].opcode;
    if opc == X86.CFI_INSTRUCTION {
        first := mbb(pred).first;
        dl := ifx first != MI_NONE then mfn.instrs[first].debug_loc else NONE;   // findDebugLoc(begin())
        n := mi_build(pred, MI_NONE, X86.CFI_INSTRUCTION, dl);
        mi_add_cfi_index(n, cast(s32) mi_op(i, 0).index);
        mi(n).flags = mfn.instrs[i].flags;
        return;
    }
    mc_clone_instr(pred, MI_NONE, i);
}

// tailDuplicate
td_tail_duplicate :: (td: *Td, is_simple: bool, tail: Mbb, forced_layout_pred: Mbb, tdbbs: *[..] Mbb, candidates: [] Mbb = .[]) -> bool {
    should_update_terminators := mbb_can_fall_through(tail);
    if is_simple return td_duplicate_simple_bb(td, tail, tdbbs);
    changed := false;
    preds: [..] Mbb; preds.allocator = temp;
    if candidates.count { for candidates array_add_if_unique(*preds, it); }
    else for mbb(tail).preds array_add_if_unique(*preds, it);
    has_profile, _ := fn_entry_count(mfn.ir_func);
    for pred: preds {
        assert(tail != pred, "Single-block loop should have been rejected earlier!");
        if !td_can_tail_duplicate(tail, pred) continue;
        if !(has_profile && td.layout_mode) {
            is_layout_successor := false;
            if forced_layout_pred != MI_NONE is_layout_successor = forced_layout_pred == pred;
            else if mbb_is_layout_successor(pred, tail) && mbb_can_fall_through(pred) is_layout_successor = true;
            if is_layout_successor continue;
        }
        array_add(tdbbs, pred);
        mc_remove_branch(pred);
        i := mbb(tail).first;
        while i != MI_NONE { n := mfn.instrs[i].next; td_duplicate_instruction(i, pred); i = n; }
        mbb_remove_successor_at(pred, 0);
        assert(mbb(pred).succs.count == 0, "TailDuplicate called on block with multiple successors!");
        for s: mbb(tail).succs mc_add_successor(pred, s, mbpi_get_edge_prob(tail, s));
        if should_update_terminators mbb_update_terminator(pred, mbb(tail).next);
        changed = true;
    }
    prev := forced_layout_pred;
    if prev == MI_NONE prev = mbb(tail).prev;
    pr: Mc_Branch;
    if mbb(prev).succs.count == 1 && mbb(prev).succs[0] == tail && !mc_analyze_branch(prev, *pr) &&
       pr.cond == MC_COND_NONE && (pr.tbb == MI_NONE || pr.tbb == tail) && mbb(tail).preds.count == 1 && !mbb_has_address_taken(tail) {
        removed_branches := mc_remove_branch(prev) != 0;
        if mbb_first_terminator(prev) == MI_NONE {
            mc_remove_branch(prev);
            i := mbb(tail).first;
            while i != MI_NONE { n := mfn.instrs[i].next; mi_move_before(i, prev, MI_NONE); i = n; }
            mbb_remove_successor_at(prev, 0);
            assert(mbb(prev).succs.count == 0);
            mbb_transfer_successors(prev, tail);
            if should_update_terminators mbb_update_terminator(prev, mbb(tail).next);
            array_add(tdbbs, prev);
            changed = true;
        } else {
            if !changed return removed_branches;
        }
        changed |= removed_branches;
    }
    return changed;
}

// removeDeadBlock (RemovalCallback: MachineBlockPlacement's bookkeeping, passed in by the caller)
td_remove_dead_block :: (b: Mbb) {
    assert(mbb(b).preds.count == 0, "MBB must be dead!");
    while mbb(b).succs.count mbb_remove_successor_at(b, mbb(b).succs.count - 1);
    mf_erase_block(b);
}

// tailDuplicateAndUpdate: returns whether it changed anything; *removed is set when `b` was deleted (the caller's
// RemovalCallback runs before the block goes away: `on_remove`)
td_tail_duplicate_and_update :: (td: *Td, is_simple: bool, b: Mbb, forced_layout_pred: Mbb, dup_preds: *[..] Mbb = null,
                                 on_remove: (rem: Mbb, data: *void) -> () = null, cb_data: *void = null, candidates: [] Mbb = .[]) -> bool {
    tdbbs: [..] Mbb; tdbbs.allocator = temp;
    if !td_tail_duplicate(td, is_simple, b, forced_layout_pred, *tdbbs, candidates) return false;
    is_dead := mbb(b).preds.count == 0 && !mbb_has_address_taken(b);
    if is_dead {
        if on_remove on_remove(b, cb_data);
        td_remove_dead_block(b);
    }
    if dup_preds { dup_preds.count = 0; for tdbbs array_add(dup_preds, it); }
    return true;
}

// tailDuplicateBlocks
td_tail_duplicate_blocks :: (td: *Td) -> bool {
    made_change := false;
    b := mbb(mfn.first_block).next;
    while b != MI_NONE {
        next := mbb(b).next;
        is_simple := td_is_simple_bb(b);
        if td_should_tail_duplicate(td, is_simple, b) made_change |= td_tail_duplicate_and_update(td, is_simple, b, MI_NONE);
        b = next;
    }
    return made_change;
}

// TailDuplicateLegacy::runOnMachineFunction (PreRegAlloc = false)
pr_tail_duplication_run :: () {
    if mfn.first_block == MI_NONE return;
    td: Td;
    td_init(*td, pre_reg_alloc = false, layout_mode = false);
    while td_tail_duplicate_blocks(*td) {}
}
