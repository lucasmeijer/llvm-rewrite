// Accessors the ra_* passes use over the machine IR tables of mi_core.jai and the X86 tables of cgt_*.jai, plus the
// MachineInstr / MachineRegisterInfo helpers LLVM has and mi_core does not (yet): addRegisterKilled/Dead/Defined,
// readsRegister, isRegTiedToDefOperand, constrainRegClass, isReserved (X86RegisterInfo::getReservedRegs).

MBB_NONE :: MI_NONE;

ra_fatal :: (msg: string) {
    log_error("llc: error: %", msg);
    fatal_cleanup();
    exit(1);
}

// ---------------------------------------------------------------- registers
ra_is_virtual :: inline (r: Mreg) -> bool { return mreg_is_virtual(r); }
ra_is_physical :: inline (r: Mreg) -> bool { return mreg_is_physical(r); }
ra_vreg_index :: inline (r: Mreg) -> u32 { return mreg_virt_index(r); }
ra_vreg_class :: inline (r: Mreg) -> u32 { return mri_reg_class(r); }
ra_num_vregs :: inline () -> s64 { return mri_num_vregs(); }

ra_mri_create_vreg :: (rc: u32) -> Mreg { return mri_create_vreg(rc); }

// MachineRegisterInfo::constrainRegClass: getCommonSubClass of the two classes
ra_mri_constrain_reg_class :: (r: Mreg, rc: u32) {
    cur := mri_reg_class(r);
    if cur == rc return;
    if x86_rc_has_sub_class_eq(rc, cur) return;          // cur is already a subclass of rc
    if x86_rc_has_sub_class_eq(cur, rc) { mri_set_reg_class(r, rc); return; }
    common := x86_rc_common_sub_class(cur, rc);
    if common < 0 ra_fatal("register class constraint failed in two-address pass");
    mri_set_reg_class(r, cast(u32) common);
}

ra_vreg_def_instrs :: (r: Mreg, limit := -1) -> [..] Mi {   // limit >= 0: only the first `limit` (LLVM's iterator is lazy)
    out: [..] Mi; out.allocator = temp;
    o := mri_reg_list_head(r);
    while o != MI_NONE && out.count != limit {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) break;   // defs are at the front of the list
        array_add(*out, op.parent);
        o = op.reg_next;
    }
    return out;
}

// use_nodbg_instructions: one entry per use operand (LLVM's iterator visits instructions once per operand only when
// not ByInstr... MRI->use_nodbg_instructions is ByInstr=true: consecutive operands of one instruction are merged)
ra_vreg_use_nodbg_instrs :: (r: Mreg) -> [..] Mi {
    out: [..] Mi; out.allocator = temp;
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) && !(op.flags & MO_DEBUG) {
            if !out.count || out[out.count - 1] != op.parent array_add(*out, op.parent);
        }
        o = op.reg_next;
    }
    return out;
}

ra_vreg_use_nodbg_operands :: (r: Mreg) -> [..] Mo {
    out: [..] Mo; out.allocator = temp;
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) && !(op.flags & MO_DEBUG) array_add(*out, o);
        o = op.reg_next;
    }
    return out;
}

ra_vreg_has_nodbg_uses :: (r: Mreg) -> bool { return ra_vreg_use_nodbg_operands(r).count != 0; }

// getUniqueVRegDef: the def instruction if there is exactly one defining instruction
ra_vreg_unique_def :: (r: Mreg) -> Mi {
    defs := ra_vreg_def_instrs(r);
    if !defs.count return MI_NONE;
    for defs if it != defs[0] return MI_NONE;
    return defs[0];
}
// getVRegDef (asserts a single def in LLVM; returns the first)
ra_vreg_unique_def_any :: (r: Mreg) -> Mi { return mri_vreg_def(r); }

ra_mri_clear_virt_regs :: () {
    // MachineRegisterInfo::clearVirtRegs: the use lists of virtual registers must be empty now
    for * mfn.vregs { it.head = MI_NONE; it.tail = MI_NONE; }
    mfn.properties |= MFP_NO_VREGS;
}

// UsedPhysRegMask: registers clobbered by a regmask count as modified for determineCalleeSaves
ra_used_phys_reg_mask: [..] bool;
ra_used_phys_reg_masks_applied: [..] [] u32;   // copies of the masks applied since ra_used_phys_reg_mask was reset
ra_mri_add_phys_regs_used_from_regmask :: (mo: Mo) {
    mask_idx := mfn.operands[mo].index;
    mask := mfn.reg_masks[mask_idx];
    if ra_used_phys_reg_mask.count < X86.NUM_TARGET_REGS {
        // (re)started (the users reset the count to 0 per function): no mask applied yet
        array_resize(*ra_used_phys_reg_mask, X86.NUM_TARGET_REGS);
        for ra_used_phys_reg_masks_applied array_free(it);
        ra_used_phys_reg_masks_applied.count = 0;
    }
    // setBitsNotInMask is idempotent: a mask equal to one already applied (every call of a function has its own copy
    // of the few distinct masks; they are immutable and live as long as the function) adds nothing
    for a: ra_used_phys_reg_masks_applied
        if a.count == mask.count && memcmp(a.data, mask.data, mask.count * size_of(u32)) == 0 return;
    if !ra_used_phys_reg_masks_applied.allocator.proc ra_used_phys_reg_masks_applied.allocator = context.default_allocator;
    array_add(*ra_used_phys_reg_masks_applied, array_copy(mask,, allocator = context.default_allocator));
    for r: 1..X86.NUM_TARGET_REGS-1 if !((mask[r / 32] >> (r % 32)) & 1) ra_used_phys_reg_mask[r] = true;
}

// MachineOperand::clobbersPhysReg
ra_regmask_clobbers :: (mo: Mo, reg: u32) -> bool {
    mask := mfn.reg_masks[mfn.operands[mo].index];
    return !((mask[reg / 32] >> (reg % 32)) & 1);
}

// ---------------------------------------------------------------- operands
ra_nops :: inline (i: Mi) -> u32 { return mfn.instrs[i].num_ops; }
ra_op :: inline (i: Mi, k: u32) -> Mo { return mfn.instrs[i].ops_start + k; }
ra_mo_reg :: inline (o: Mo) -> Mreg { return mfn.operands[o].reg; }
ra_mo_subreg :: inline (o: Mo) -> u32 { return mfn.operands[o].sub_reg; }
ra_mo_imm :: inline (o: Mo) -> s64 { return mfn.operands[o].imm; }
ra_mo_mbb :: inline (o: Mo) -> Mbb { return cast(Mbb) mfn.operands[o].index; }
ra_mo_is_reg :: inline (o: Mo) -> bool { return mfn.operands[o].kind == .REGISTER; }
ra_mo_is_regmask :: inline (o: Mo) -> bool { return mfn.operands[o].kind == .REGISTER_MASK; }
ra_mo_flag :: inline (o: Mo, f: u16) -> bool { return (mfn.operands[o].flags & f) != 0; }
ra_mo_is_def :: inline (o: Mo) -> bool { return ra_mo_flag(o, MO_DEF); }
ra_mo_is_kill :: inline (o: Mo) -> bool { return ra_mo_flag(o, MO_KILL); }
ra_mo_is_dead :: inline (o: Mo) -> bool { return ra_mo_flag(o, MO_DEAD); }
ra_mo_is_undef :: inline (o: Mo) -> bool { return ra_mo_flag(o, MO_UNDEF); }
ra_mo_is_implicit :: inline (o: Mo) -> bool { return ra_mo_flag(o, MO_IMPLICIT); }
ra_mo_is_early_clobber :: inline (o: Mo) -> bool { return ra_mo_flag(o, MO_EARLY_CLOBBER); }
ra_mo_is_tied :: inline (o: Mo) -> bool { return mfn.operands[o].tied_to != 0; }
// MachineOperand::readsReg
ra_mo_reads_reg :: (o: Mo) -> bool {
    op := *mfn.operands[o];
    if op.flags & (MO_UNDEF | MO_INTERNAL_READ) return false;
    return !(op.flags & MO_DEF) || op.sub_reg != 0;
}
ra_mo_set_flag :: inline (o: Mo, f: u16, b: bool) {
    if b mfn.operands[o].flags |= f; else mfn.operands[o].flags &= ~f;
}
ra_mo_set_kill :: inline (o: Mo, b: bool) { ra_mo_set_flag(o, MO_KILL, b); }
ra_mo_set_dead :: inline (o: Mo, b: bool) { ra_mo_set_flag(o, MO_DEAD, b); }
ra_mo_set_undef :: inline (o: Mo, b: bool) { ra_mo_set_flag(o, MO_UNDEF, b); }
ra_mo_set_renamable :: inline (o: Mo, b: bool) { ra_mo_set_flag(o, MO_RENAMABLE, b); }
ra_mo_set_subreg :: inline (o: Mo, s: u32) { mfn.operands[o].sub_reg = cast(u16) s; }
// MachineOperand::setReg clears IsRenamable when the register changes
ra_mo_set_reg :: (o: Mo, r: Mreg) { if mfn.operands[o].reg == r return; mfn.operands[o].flags &= ~MO_RENAMABLE; mo_set_reg(o, r); }

// MachineOperand::isIdenticalTo (the fields our operands carry)
ra_mo_identical :: (a: Mo, b: Mo) -> bool {
    x := *mfn.operands[a]; y := *mfn.operands[b];
    if x.kind != y.kind || x.target_flags != y.target_flags return false;
    if x.kind == {
        case .REGISTER; return x.reg == y.reg && x.sub_reg == y.sub_reg && ((x.flags & MO_DEF) == (y.flags & MO_DEF));
        case .IMMEDIATE; return x.imm == y.imm;
        case .EXTERNAL_SYMBOL; #through;
        case .MC_SYMBOL; return x.sym == y.sym && x.imm == y.imm;
    }
    return x.index == y.index && x.imm == y.imm && x.value == y.value;
}

RA_DEFINE :: MO_DEF;
RA_KILL :: MO_KILL;
RA_UNDEF :: MO_UNDEF;
RA_DEAD :: MO_DEAD;
RA_IMPLICIT :: MO_IMPLICIT;

ra_add_reg :: (i: Mi, reg: Mreg, flags: u16, sub: u32 = 0) -> Mo { return mi_add_reg(i, reg, flags, cast(u16) sub); }
ra_add_imm :: (i: Mi, v: s64) -> Mo { return mi_add_imm(i, v); }
// MachineInstrBuilder::add(MO): a copy of an existing operand (tied flag dropped, as addOperand does for a new MI)
ra_add_copy_of_operand :: (i: Mi, o: Mo) -> Mo {
    op := mfn.operands[o];
    op.tied_to = 0;
    return mi_add_operand(i, op);
}

// ---------------------------------------------------------------- instructions
ra_mi_opcode :: inline (i: Mi) -> u32 { return mfn.instrs[i].opcode; }
ra_mi_parent :: inline (i: Mi) -> Mbb { return mfn.instrs[i].parent; }
ra_mi_next :: inline (i: Mi) -> Mi { return mfn.instrs[i].next; }
ra_mi_prev :: inline (i: Mi) -> Mi { return mfn.instrs[i].prev; }
ra_mi_set_opcode :: inline (i: Mi, opc: u32) { mfn.instrs[i].opcode = opc; }
ra_mi_set_flag :: inline (i: Mi, f: u32) { mfn.instrs[i].flags |= f; }
ra_mi_has_flag :: inline (i: Mi, f: u32) -> bool { return (mfn.instrs[i].flags & f) != 0; }
ra_mi_remove_operand :: (i: Mi, k: u32) { mi_remove_operand(i, k); }
ra_mi_erase :: (i: Mi) { mi_erase(i); }
ra_mi_remove_from_parent :: (i: Mi) { mi_remove_from_parent(i); }
ra_mi_delete :: (i: Mi) { mfn.instrs[i].erased = true; }
// `before` = MI_NONE appends to the block
ra_build_mi :: (b: Mbb, before: Mi, opcode: u32) -> Mi { return mi_build(b, before, opcode); }

ra_mi_is_implicit_def :: inline (i: Mi) -> bool { return ra_mi_opcode(i) == X86.IMPLICIT_DEF; }
ra_mi_is_label :: (i: Mi) -> bool {
    op := ra_mi_opcode(i);
    return op == X86.EH_LABEL || op == X86.GC_LABEL || op == X86.ANNOTATION_LABEL;
}
ra_mi_is_debug_instr :: (i: Mi) -> bool { return mi_is_debug_instr(i); }
// MachineInstr::isFullCopy
ra_mi_is_full_copy :: (i: Mi) -> bool {
    return ra_mi_opcode(i) == X86.COPY && !ra_mo_subreg(ra_op(i, 0)) && !ra_mo_subreg(ra_op(i, 1));
}
ra_mi_find_tied_operand_idx :: (i: Mi, k: u32) -> u32 { return cast(u32) mi_find_tied_operand_idx(i, k); }

// MachineInstr::isRegTiedToDefOperand
ra_mi_is_reg_tied_to_def_operand :: (i: Mi, k: u32, def_idx: *u32) -> bool {
    o := ra_op(i, k);
    if !ra_mo_is_reg(o) || ra_mo_is_def(o) || !ra_mo_is_tied(o) return false;
    def_idx.* = ra_mi_find_tied_operand_idx(i, k);
    return true;
}

// MachineInstr::readsRegister(Reg, TRI) for a physical register: any reading operand overlapping it
ra_mi_reads_register :: (i: Mi, reg: u32) -> bool {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if !ra_mo_is_reg(o) || !ra_mo_reads_reg(o) continue;
        r := ra_mo_reg(o);
        if r && ra_is_physical(r) && x86_regs_overlap(r, reg) return true;
    }
    return false;
}

ra_is_super_register :: (reg: u32, super: u32) -> bool {
    for x86_reg_superregs(reg) if it == super return true;
    return false;
}
ra_has_aliases :: (reg: u32) -> bool { return x86_reg_aliases(reg).count > 1; }

// MachineInstr::addRegisterKilled
ra_mi_add_register_killed :: (i: Mi, reg: u32, add_if_not_found: bool) -> bool {
    is_phys := ra_is_physical(reg);
    has_aliases := is_phys && ra_has_aliases(reg);
    found := false;
    dead_ops: [..] u32; dead_ops.allocator = temp;
    // the operands are scanned through a local pointer (nothing below adds or removes operands before the loop ends)
    n := ra_nops(i);
    start := mfn.instrs[i].ops_start;
    ops := mfn.operands.data + start;
    for k_: 0..cast(s64) n-1 {
        k := cast(u32) k_;
        op := *ops[k_];
        if op.kind != .REGISTER || (op.flags & (MO_DEF | MO_UNDEF | MO_DEBUG)) continue;
        r := op.reg;
        if !r continue;
        o := start + k;
        if r == reg {
            if !found {
                if ra_mo_is_kill(o) return true;
                d: u32;
                if is_phys && ra_mi_is_reg_tied_to_def_operand(i, k, *d) return true;
                ra_mo_set_kill(o, true);
                found = true;
            }
        } else if has_aliases && ra_mo_is_kill(o) && ra_is_physical(r) {
            if ra_is_super_register(reg, r) return true;   // a super-register is killed already
            if ra_is_super_register(r, reg) array_add(*dead_ops, k);
        }
    }
    while dead_ops.count {
        k := pop(*dead_ops);
        if ra_mo_is_implicit(ra_op(i, k)) ra_mi_remove_operand(i, k);
        else ra_mo_set_kill(ra_op(i, k), false);
    }
    if found || !add_if_not_found return found;
    ra_add_reg(i, reg, MO_IMPLICIT | MO_KILL);
    return true;
}

// MachineInstr::addRegisterDead
ra_mi_add_register_dead :: (i: Mi, reg: u32, add_if_not_found: bool) -> bool {
    is_phys := ra_is_physical(reg);
    has_aliases := is_phys && ra_has_aliases(reg);
    found := false;
    dead_ops: [..] u32; dead_ops.allocator = temp;
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        if !r continue;
        if r == reg { ra_mo_set_dead(o, true); found = true; }
        else if has_aliases && ra_mo_is_dead(o) && ra_is_physical(r) {
            if ra_is_super_register(reg, r) return true;
            if ra_is_super_register(r, reg) array_add(*dead_ops, k);
        }
    }
    while dead_ops.count {
        k := pop(*dead_ops);
        if ra_mo_is_implicit(ra_op(i, k)) ra_mi_remove_operand(i, k);
        else ra_mo_set_dead(ra_op(i, k), false);
    }
    if found || !add_if_not_found return found;
    ra_add_reg(i, reg, MO_DEF | MO_IMPLICIT | MO_DEAD);
    return true;
}

// MachineInstr::addRegisterDefined (physical register): findRegisterDefOperand(Reg, TRI, isDead=false, Overlap=false)
ra_mi_add_register_defined :: (i: Mi, reg: u32) {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        if r == reg || (r && ra_is_physical(r) && ra_is_super_register(reg, r)) return;
    }
    ra_add_reg(i, reg, MO_DEF | MO_IMPLICIT);
}

// ---------------------------------------------------------------- blocks
ra_mf_first_block :: () -> Mbb { return mfn.first_block; }
ra_mbb_next :: inline (b: Mbb) -> Mbb { return mfn.blocks[b].next; }
ra_mbb_first :: inline (b: Mbb) -> Mi { return mfn.blocks[b].first; }
ra_mbb_last :: inline (b: Mbb) -> Mi { return mfn.blocks[b].last; }
ra_mbb_succs :: inline (b: Mbb) -> [] Mbb { return mfn.blocks[b].succs; }
ra_mbb_preds :: inline (b: Mbb) -> [] Mbb { return mfn.blocks[b].preds; }
ra_mbb_succ_count :: inline (b: Mbb) -> s64 { return mfn.blocks[b].succs.count; }
ra_mbb_pred_count :: inline (b: Mbb) -> s64 { return mfn.blocks[b].preds.count; }
ra_mbb_is_successor :: (b: Mbb, s: Mbb) -> bool { return mbb_is_successor(b, s); }
ra_mbb_is_eh_pad :: inline (b: Mbb) -> bool { return mfn.blocks[b].is_eh_pad; }
ra_mbb_first_terminator :: (b: Mbb) -> Mi { return mbb_first_terminator(b); }
ra_mbb_live_ins :: (b: Mbb) -> [..] u32 {
    out: [..] u32; out.allocator = temp;
    for mfn.blocks[b].live_ins array_add(*out, it.reg);
    return out;
}

// ---------------------------------------------------------------- frame
ra_mfi_create_spill_stack_object :: (size: s64, align: s64) -> s32 {
    return mfi_create_spill_stack_object(size, log2_of_align(cast(u64) align));
}

// ---------------------------------------------------------------- X86RegisterInfo
// X86RegisterInfo::getCalleeSavedRegs for the C calling convention on x86-64 SysV (CSR_64_SaveList)
ra_callee_saved_regs :: () -> [] u16 { return X86_CSR_64_SAVE_LIST; }

// X86RegisterInfo::getReservedRegs (x86-64, no AVX-512, no APX, no user-reserved registers). It depends only on
// hasFP and hasBasePointer, so the four possible sets are
// computed once and copied (LLVM computes it once per function, MRI::freezeReservedRegs; our passes ask again,
// ~11 times per function, and each computation was ~17K instructions).
ra_reserved_rows: [4] [..] bool;
ra_init_reserved :: (reserved: *[..] bool) {
    has_fp := ra_tfl_has_fp();
    has_bp := ra_tfl_has_base_pointer();
    row := *ra_reserved_rows[(cast(s64) has_fp) | ((cast(s64) has_bp) << 1)];
    if row.count == 0 {
        row.allocator = context.default_allocator;
        ra_compute_reserved(row, has_fp, has_bp);
    }
    if reserved.count == 0 {
        array_resize(reserved, X86.NUM_TARGET_REGS, initialize = false);
        memcpy(reserved.data, row.data, X86.NUM_TARGET_REGS * size_of(bool));
        return;
    }
    // an array that already has entries keeps them (true stays true), as before
    array_resize(reserved, X86.NUM_TARGET_REGS);
    for row.* if it reserved.*[it_index] = true;
}
ra_compute_reserved :: (reserved: *[..] bool, has_fp: bool, has_bp: bool) {
    array_resize(reserved, X86.NUM_TARGET_REGS);
    set_with_subs :: (reserved: *[..] bool, r: u32) {
        reserved.*[r] = true;
        for x86_reg_subregs(r) reserved.*[it] = true;
    }
    reserved.*[X86.FPCW] = true;
    reserved.*[X86.FPSW] = true;
    reserved.*[X86.MXCSR] = true;
    set_with_subs(reserved, X86.RSP);
    reserved.*[X86.SSP] = true;
    set_with_subs(reserved, X86.RIP);
    if has_fp set_with_subs(reserved, X86.RBP);
    if has_bp set_with_subs(reserved, RA_BASE_PTR);   // Set the base-pointer register and its aliases as reserved
    for r: u32.[X86.CS, X86.SS, X86.DS, X86.ES, X86.FS, X86.GS] reserved.*[r] = true;
    for n: 0..7 reserved.*[X86.ST0 + cast(u32) n] = true;
    // !hasAVX512: XMM16-31 and their aliases (YMM/ZMM16-31)
    for n: 0..15 for a: x86_reg_aliases(X86.XMM16 + cast(u32) n) reserved.*[a] = true;
    // !hasEGPR: R16 .. R31WH
    for r: X86.R16..X86.R31WH reserved.*[r] = true;
}

ra_sel :: inline (c: bool, a: u32, b: u32) -> u32 { return ifx c then a else b; }

// TargetRegisterInfo::getSubRegIndexLaneMask, as a mask with one bit per byte of the sub-register's bit range
// (only overlap tests use it here, which this encoding answers exactly)
ra_sub_reg_lane_mask :: (idx: u32) -> u64 {
    off := x86_sub_reg_idx_offset(idx) / 8;
    size := x86_sub_reg_idx_size(idx) / 8;
    if size >= 64 return 0xFFFF_FFFF_FFFF_FFFF;
    return ((cast(u64) 1 << size) - 1) << off;
}
