// LivePhysRegs (llvm/lib/CodeGen/LivePhysRegs.cpp) on top of ra_post_ra.jai's SparseSet (Ra_Live_Phys): the parts
// the post-RA passes need — addLiveOuts / addLiveOutsNoPristines / addPristines, stepBackward, available,
// removeRegsInMask (SparseSet erase order), computeLiveIns / addLiveIns / computeAndAddLiveIns.

// MachineBasicBlock::liveouts(): every successor's live-ins, in successor order
lpr2_add_block_live_outs :: (l: *Ra_Live_Phys, b: Mbb) {
    for s: mbb(b).succs for li: mbb(s).live_ins {
        if li.lane_mask != 0xFFFF_FFFF_FFFF_FFFF fatal("unsupported: LivePhysRegs with partial live-in lane masks");
        ra_lpr_add_reg(l, li.reg);
    }
}

// addPristines (a non-empty set gets the pristine registers added, like LLVM's second branch)
lpr2_add_pristines :: (l: *Ra_Live_Phys) {
    if !mfn.frame.csi_valid return;
    if l.dense.count == 0 {
        for ra_callee_saved_regs() ra_lpr_add_reg(l, it);
        for mfn.frame.csi ra_lpr_remove_reg(l, it.reg);
        return;
    }
    p: Ra_Live_Phys; ra_lpr_init(*p);
    for ra_callee_saved_regs() ra_lpr_add_reg(*p, it);
    for mfn.frame.csi ra_lpr_remove_reg(*p, it.reg);
    for p.dense ra_lpr_add_reg(l, it);
}

// addLiveOutsNoPristines
lpr2_add_live_outs_no_pristines :: (l: *Ra_Live_Phys, b: Mbb) {
    lpr2_add_block_live_outs(l, b);
    if mbb_is_return_block(b) && mfn.frame.csi_valid {
        for mfn.frame.csi if it.restored ra_lpr_add_reg(l, it.reg);
    }
}

// addLiveOuts
lpr2_add_live_outs :: (l: *Ra_Live_Phys, b: Mbb) {
    lpr2_add_pristines(l);
    lpr2_add_live_outs_no_pristines(l, b);
}

// removeRegsInMask: walk the dense array, erase-by-swap keeps the position
lpr2_remove_regs_in_mask :: (l: *Ra_Live_Phys, mo: Mo) {
    k := 0;
    while k < l.dense.count {
        r := l.dense[k];
        if ra_regmask_clobbers(mo, r) ra_lpr_erase(l, r);
        else k += 1;
    }
}

// stepBackward: removeDefs, then addUses (physical registers and masks; debug operands are skipped by
// phys_regs_and_masks)
lpr2_step_backward :: (l: *Ra_Live_Phys, i: Mi) {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER_MASK { lpr2_remove_regs_in_mask(l, mi_op_id(i, k)); continue; }
        if o.kind != .REGISTER || (o.flags & MO_DEBUG) || !mreg_is_physical(o.reg) continue;
        if o.flags & MO_DEF ra_lpr_remove_reg(l, o.reg);
    }
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || (o.flags & MO_DEBUG) || !mreg_is_physical(o.reg) continue;
        if !ra_mo_reads_reg(mi_op_id(i, k)) continue;
        ra_lpr_add_reg(l, o.reg);
    }
}

// available(MRI, Reg)
lpr2_available :: (l: *Ra_Live_Phys, reserved: [] bool, r: Mreg) -> bool {
    if ra_lpr_contains(l, r) return false;
    if reserved[r] return false;
    for a: x86_reg_aliases(r, include_self = false) if ra_lpr_contains(l, a) return false;
    return true;
}

// computeLiveIns
lpr2_compute_live_ins :: (l: *Ra_Live_Phys, b: Mbb) {
    ra_lpr_init(l);
    lpr2_add_live_outs_no_pristines(l, b);
    i := mbb(b).last;
    while i != MI_NONE { lpr2_step_backward(l, i); i = mfn.instrs[i].prev; }
}

// computeAndAddLiveIns
lpr2_compute_and_add_live_ins :: (b: Mbb, reserved: [] bool) {
    l: Ra_Live_Phys;
    lpr2_compute_live_ins(*l, b);
    ra_add_live_ins_from(b, *l, reserved);
}

// stepForward(MI, Clobbers): the (register, operand) pairs, a regmask entry for every live register it clobbers
Lpr_Clobber :: struct { reg: Mreg; mo: Mo; }
lpr2_step_forward :: (l: *Ra_Live_Phys, i: Mi, clobbers: *[..] Lpr_Clobber) {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        mo := mi_op_id(i, k);
        if o.kind == .REGISTER {
            if o.flags & MO_DEBUG continue;
            if !mreg_is_physical(o.reg) continue;
            if o.flags & MO_DEF array_add(clobbers, .{o.reg, mo});
            else if o.flags & MO_KILL ra_lpr_remove_reg(l, o.reg);
        } else if o.kind == .REGISTER_MASK {
            // removeRegsInMask(MO, &Clobbers)
            j := 0;
            while j < l.dense.count {
                r := l.dense[j];
                if ra_regmask_clobbers(mo, r) { array_add(clobbers, .{r, mo}); ra_lpr_erase(l, r); }
                else j += 1;
            }
        }
    }
    for c: clobbers.* {
        if mfn.operands[c.mo].kind == .REGISTER && (mfn.operands[c.mo].flags & MO_DEAD) continue;
        if mfn.operands[c.mo].kind == .REGISTER_MASK && ra_regmask_clobbers(c.mo, c.reg) continue;
        ra_lpr_add_reg(l, c.reg);
    }
}
