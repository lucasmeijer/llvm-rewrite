// MachineBasicBlock::SplitCriticalEdge / canSplitCriticalEdge, X86InstrInfo::getJumpTableIndex.
// Ported from llvm/lib/CodeGen/MachineBasicBlock.cpp and llvm/lib/Target/X86/X86InstrInfo.cpp, on top of
// mc_branch.jai (analyzeBranch & co.). Analyses are not updated incrementally: callers recompute
// MachineDominatorTree / MachineLoopInfo / MBFI (mdt_compute, mloop_compute, mbfi_compute) after splitting.
// LiveVariables is updated when it is valid (lv_add_new_block); LiveIntervals / SlotIndexes are not.

// X86InstrInfo::getJumpTableIndex: -1 when the terminator is not a jump-table jump
x86_get_jump_table_index :: (i: Mi) -> s64 {
    o := mi_opc(i);
    from_addr :: (i: Mi, disp_idx: s64) -> s64 {
        if disp_idx >= mi_num_operands(i) return -1;
        d := mi_op(i, disp_idx);
        if d.kind != .JUMP_TABLE_INDEX return -1;
        return d.index;
    }
    if o == X86.JMP64m || o == X86.JMP32m return from_addr(i, 3);
    if o == X86.JMP64r || o == X86.JMP32r {
        r := mi_op(i, 0).reg;
        if !mreg_is_virtual(r) return -1;
        add := mri_get_vreg_def(r);
        if add == MI_NONE return -1;
        if mi_opc(add) != X86.ADD64rr && mi_opc(add) != X86.ADD32rr return -1;
        from_reg :: (r: Mreg) -> s64 {
            if !mreg_is_virtual(r) return -1;
            d := mri_get_vreg_def(r);
            if d == MI_NONE return -1;
            if mi_opc(d) != X86.LEA64r && mi_opc(d) != X86.LEA32r return -1;
            return from_addr(d, 4);
        }
        j1 := from_reg(mi_op(add, 1).reg);
        if j1 >= 0 return j1;
        j2 := from_reg(mi_op(add, 2).reg);
        if j2 >= 0 return j2;
    }
    return -1;
}

ms_find_jump_table_index :: (b: Mbb) -> s64 {
    t := mbb_first_terminator(b);
    if t == MI_NONE return -1;
    return x86_get_jump_table_index(t);
}

ms_jump_table_has_other_uses :: (ignore: Mbb, jti: s64) -> bool {
    some := MI_NONE;
    for mfn.jump_tables[jti].blocks if it != MI_NONE { some = it; break; }
    if some == MI_NONE return true;
    for p: mfn.blocks[some].preds {
        if p == ignore continue;
        r: Mc_Branch;
        if !mc_analyze_branch(p, *r) continue;
        pj := ms_find_jump_table_index(p);
        if pj >= 0 { if pj == jti return true; continue; }
        return true;
    }
    return false;
}

// MachineBasicBlock::canSplitCriticalEdge (X86 does not require a structured CFG)
mbb_can_split_critical_edge :: (b: Mbb, succ: Mbb) -> bool {
    if mfn.blocks[succ].is_eh_pad return false;
    if mfn.blocks[succ].is_inline_asm_br_indirect_target return false;
    jti := ms_find_jump_table_index(b);
    if jti >= 0 && !ms_jump_table_has_other_uses(b, jti) return true;
    r: Mc_Branch;
    if mc_analyze_branch(b, *r) return false;
    if r.tbb != MI_NONE && r.tbb == r.fbb return false;
    return true;
}

// MachineBasicBlock::SplitCriticalEdge(Succ, Analyses = {LV if valid}); MI_NONE when the edge can't be split
mbb_split_critical_edge :: (b: Mbb, succ: Mbb) -> Mbb {
    if !mbb_can_split_critical_edge(b, succ) return MI_NONE;
    prev_fallthrough := mfn.blocks[b].next;
    nb := mbb_create(NONE);
    mfn.blocks[nb].call_frame_size = mfn.blocks[succ].call_frame_size;
    changed_indirect_jump := false;
    jti := ms_find_jump_table_index(b);
    if jti >= 0 {
        // MachineJumpTableInfo::ReplaceMBBInJumpTable
        for * mfn.jump_tables[jti].blocks if it.* == succ it.* = nb;
        changed_indirect_jump = true;
    }
    mf_insert_block(mfn.blocks[b].next, nb);
    // LiveVariables: kills of virtual registers by the terminators (none on X86 branches; LLVM collects them
    // only for targets whose branches read vregs, which the jump-table JMP64r does)
    killed: [..] Mreg; killed.allocator = temp;
    if lv.valid {
        t := mbb_first_terminator(b);
        while t != MI_NONE {
            for k: 0..mi_num_operands(t)-1 {
                op := mi_op(t, k);
                if op.kind != .REGISTER || (op.flags & MO_DEF) || op.reg == 0 || !(op.flags & MO_KILL) || (op.flags & MO_UNDEF) continue;
                if mreg_is_physical(op.reg) || lv_remove_kill(lv_get_var_info(op.reg), t) {
                    array_add(*killed, op.reg);
                    op.flags &= ~MO_KILL;
                }
            }
            t = mfn.instrs[t].next;
        }
    }
    mbb_replace_uses_of_block_with(b, succ, nb);
    if succ == prev_fallthrough prev_fallthrough = nb;
    if !changed_indirect_jump mbb_update_terminator(b, prev_fallthrough);
    mbb_add_successor(nb, succ);
    if !mbb_is_layout_successor(nb, succ) {
        dl := mbb_find_branch_debug_loc(b);
        mc_insert_branch(nb, succ, MI_NONE, MC_COND_NONE, dl);
    }
    // replacePhiUsesWith(this, NMBB)
    p := mfn.blocks[succ].first;
    while p != MI_NONE && mi_is_phi(p) {
        k := 2;
        while k < mi_num_operands(p) {
            o := mi_op(p, k);
            if o.kind == .MBB && cast(Mbb) o.index == b o.index = nb;
            k += 2;
        }
        p = mfn.instrs[p].next;
    }
    for mfn.blocks[succ].live_ins mbb_add_live_in(nb, it.reg, it.lane_mask);
    if lv.valid {
        while killed.count {
            r := killed[killed.count - 1];
            killed.count -= 1;
            i := mfn.blocks[b].last;
            while i != MI_NONE {
                if ra_mi_add_register_killed(i, r, false) {
                    if mreg_is_virtual(r) array_add(*lv_get_var_info(r).kills, i);
                    break;
                }
                i = mfn.instrs[i].prev;
            }
        }
        lv_add_new_block(nb, b, succ);
    }
    return nb;
}
