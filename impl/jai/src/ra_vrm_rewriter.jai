// VirtRegRewriter: port of the VirtRegRewriter part of llvm/lib/CodeGen/VirtRegMap.cpp (ClearVirtRegs = true).
// No sub-register liveness on X86 (subRegLivenessEnabled is false), no copy bundles (SplitKit only bundles copies
// with sub-register liveness), no LiveDebugVariables.

ra_virt_reg_rewriter_run :: () {
    lis_add_kill_flags_vrm();
    vrr_add_mbb_live_ins();
    vrr_rewrite();
    // ClearVirtRegs: VRM->clearAllVirt(), MRI->clearVirtRegs()
    ra_mri_clear_virt_regs();
}

// LiveIntervals::addKillFlags(VRM): the callback maps a vreg to its assigned register
lis_add_kill_flags_vrm :: () { lis_add_kill_flags(vrm_get_phys); }

vrr_add_mbb_live_ins :: () {
    // MBB start indexes in slot order (= layout order)
    starts: [..] Mbb; starts.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE { array_add(*starts, b); b = mfn.blocks[b].next; }
    for i: 0..mri_num_vregs()-1 {
        vreg := mreg_from_virt_index(cast(u32) i);
        if !ra_vreg_has_nodbg_refs(vreg) continue;
        li := lis_get_interval(vreg);
        if !li.segments.count || lis_interval_is_in_one_mbb(li) != MI_NONE continue;
        phys := vrm_get_phys(vreg);
        if !phys fatal("register allocation: unmapped virtual register %", i);
        k := 0;
        for seg: li.segments {
            // getMBBLowerBound(I, Seg.start): first block whose start index >= seg.start
            while k < starts.count && si_lt(sl_get_mbb_start_idx(starts[k]), seg.start) k += 1;
            while k < starts.count && si_lt(sl_get_mbb_start_idx(starts[k]), seg.end) {
                mbb_add_live_in(starts[k], phys);
                k += 1;
            }
        }
    }
    b = mfn.first_block;
    while b != MI_NONE { mbb_sort_unique_live_ins(b); b = mfn.blocks[b].next; }
}

// MachineInstr::isIdentityCopy
vrr_is_identity_copy :: (m: Mi) -> bool {
    if mfn.instrs[m].opcode != X86.COPY return false;
    return mi_op(m, 0).reg == mi_op(m, 1).reg && mi_op(m, 0).sub_reg == mi_op(m, 1).sub_reg;
}

vrr_handle_identity_copy :: (m: Mi, rewrite_regs: *[..] bool) {
    if !vrr_is_identity_copy(m) return;
    dst := mi_op(m, 0).reg;
    if mreg_is_virtual(dst) return;
    rewrite_regs.*[dst] = true;
    if (mi_op(m, 1).flags & MO_UNDEF) || mi_num_operands(m) > 2 {
        mfn.instrs[m].opcode = X86.KILL;
        return;
    }
    sl_remove_single_machine_instr_from_maps(m);
    mi_erase(m);
}

// subRegLiveThrough
vrr_sub_reg_live_through :: (m: Mi, super_phys: Mreg) -> bool {
    idx := sl_get_instruction_index(m);
    before_uses := si_base_index(idx);
    after_defs := si_boundary_index(idx);
    for u: x86_reg_regunits(super_phys) {
        ur := lis_get_reg_unit(u);
        if lr_live_at(ur, after_defs) && lr_live_at(ur, before_uses) return true;
    }
    return false;
}

vrr_rewrite :: () {
    rewrite_regs: [..] bool; rewrite_regs.allocator = temp;
    array_resize(*rewrite_regs, X86.NUM_TARGET_REGS);
    super_deads: [..] Mreg; super_deads.allocator = temp;
    super_defs: [..] Mreg; super_defs.allocator = temp;
    super_kills: [..] Mreg; super_kills.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        m := mfn.blocks[b].first;
        while m != MI_NONE {
            next := mfn.instrs[m].next;
            for k: 0..mi_num_operands(m)-1 {
                o := mi_op_id(m, k);
                op := *mfn.operands[o];   // (a pointer: the row is 72 bytes; is_def / sub are read before it changes)
                if op.kind == .REGISTER_MASK ra_mri_add_phys_regs_used_from_regmask(o);
                if op.kind != .REGISTER || !mreg_is_virtual(op.reg) continue;
                vreg := op.reg;
                phys := vrm_get_phys(vreg);
                if !phys continue;
                rewrite_regs[phys] = true;
                sub := cast(u32) op.sub_reg;
                if sub {
                    // NoSubRegLiveness
                    is_def := (op.flags & MO_DEF) != 0;
                    if (ra_mo_reads_reg(o) && (is_def || (op.flags & MO_KILL))) || (is_def && vrr_sub_reg_live_through(m, phys))
                        array_add(*super_kills, phys);
                    if is_def {
                        if op.flags & MO_DEAD array_add(*super_deads, phys);
                        else array_add(*super_defs, phys);
                    }
                    if is_def mfn.operands[o].flags &= ~(MO_UNDEF | MO_INTERNAL_READ);
                    phys = x86_get_sub_reg(phys, sub);
                    mfn.operands[o].sub_reg = 0;
                }
                mo_set_reg(o, phys);
                mfn.operands[o].flags |= MO_RENAMABLE;
            }
            while super_kills.count ra_mi_add_register_killed(m, pop(*super_kills), true);
            while super_deads.count ra_mi_add_register_dead(m, pop(*super_deads), true);
            while super_defs.count ra_mi_add_register_defined(m, pop(*super_defs));
            vrr_handle_identity_copy(m, *rewrite_regs);
            m = next;
        }
        b = mfn.blocks[b].next;
    }
    for r: 1..X86.NUM_TARGET_REGS-1 {
        if !rewrite_regs[r] continue;
        for u: x86_reg_regunits(cast(u32) r) lis_remove_reg_unit(u);
    }
}
