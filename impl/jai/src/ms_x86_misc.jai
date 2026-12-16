// Small X86 SSA machine passes: X86FixupSetCC ("x86-fixup-setcc").
// Ported from llvm/lib/Target/X86/X86FixupSetCC.cpp.

// BuildMI(MBB, I, DL, MCID): a new instruction with the description's implicit defs and uses, inserted before
// `before` (MI_NONE = block end)
ms_build :: (b: Mbb, before: Mi, opc: u32, dl: Md_Id = NONE) -> Mi {
    i := isel_create_mi(opc);
    mfn.instrs[i].debug_loc = dl;
    mbb_insert(b, before, i);
    return i;
}

// MachineInstr::definesRegister(Reg, TRI = nullptr): an explicit or implicit def of exactly Reg
mi_defines_register :: (i: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && (op.flags & MO_DEF) && op.reg == reg return true;
    }
    return false;
}

ms_fixup_setcc_run :: () -> bool {
    changed := false;
    to_erase: [..] Mi; to_erase.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        flags_def := MI_NONE;
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            if mi_defines_register(i, X86.EFLAGS) flags_def = i;
            if mi_opc(i) != X86.SETCCr && mi_opc(i) != X86.SETZUCCr continue;
            zext := MI_NONE;
            reg0 := mi_op(i, 0).reg;
            o := mri_reg_list_head(reg0);
            while o != MI_NONE {
                u := *mfn.operands[o];
                if !(u.flags & MO_DEF) && mi_opc(u.parent) == X86.MOVZX32rr8 zext = u.parent;
                o = u.reg_next;
            }
            if zext == MI_NONE || flags_def == MI_NONE continue;
            // no ZU (APX): insert a MOV32r0 before the flags def, which must not read EFLAGS
            if mi_reads_register(flags_def, X86.EFLAGS) continue;
            if !mri_constrain_reg_class(mi_op(zext, 0).reg, X86.GR32RegClassID) continue;
            changed = true;
            zero := mri_create_vreg(X86.GR32RegClassID);
            z := ms_build(b, flags_def, X86.MOV32r0, mfn.instrs[i].debug_loc);
            mi_add_reg(z, zero, MO_DEF);
            ins := ms_build(mfn.instrs[zext].parent, zext, X86.INSERT_SUBREG, mfn.instrs[zext].debug_loc);
            mi_add_reg(ins, mi_op(zext, 0).reg, MO_DEF);
            mi_add_reg(ins, zero);
            mi_add_reg(ins, reg0);
            mi_add_imm(ins, X86.sub_8bit);
            array_add(*to_erase, zext);
        }
        b = mfn.blocks[b].next;
    }
    for to_erase mi_erase(it);
    return changed;
}
