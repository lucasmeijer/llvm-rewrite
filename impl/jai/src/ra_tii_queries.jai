// TargetInstrInfo / MachineInstr / MachineBasicBlock helpers the register allocator needs:
//   X86InstrInfo::isLoadFromStackSlot / isStoreToStackSlot / isReMaterializableImpl / reMaterialize
//     (llvm/lib/Target/X86/X86InstrInfo.cpp), TargetInstrInfo::isReMaterializable(Impl)
//     (llvm/lib/CodeGen/TargetInstrInfo.cpp, include/llvm/CodeGen/TargetInstrInfo.h)
//   MachineInstr::readsWritesVirtualRegister, substituteRegister, clearRegisterDeads, CloneMachineInstr
//   AnalyzePhysRegInBundle / AnalyzeVirtRegInBundle (llvm/lib/CodeGen/MachineInstrBundle.cpp; no bundles here)
//   MachineBasicBlock::computeRegisterLiveness (llvm/lib/CodeGen/MachineBasicBlock.cpp)
// The generic MachineInstr predicates (mayLoad, isSafeToMove, ...) are jai_l5_ssa's ra_mi_queries.jai.

X86_ADDR_BASE_REG :: 0;
X86_ADDR_SCALE_AMT :: 1;
X86_ADDR_INDEX_REG :: 2;
X86_ADDR_DISP :: 3;
X86_ADDR_SEGMENT_REG :: 4;
// X86_ADDR_NUM_OPERANDS (5): ms_fold.jai

// X86InstrInfo::isFrameOperand
tii_is_frame_operand :: (i: Mi, op: u32, fi: *s32) -> bool {
    if cast(u32) mi_num_operands(i) < op + 5 return false;
    base := mi_op(i, op + X86_ADDR_BASE_REG);
    scale := mi_op(i, op + X86_ADDR_SCALE_AMT);
    index := mi_op(i, op + X86_ADDR_INDEX_REG);
    disp := mi_op(i, op + X86_ADDR_DISP);
    if base.kind == .FRAME_INDEX && scale.kind == .IMMEDIATE && index.kind == .REGISTER && disp.kind == .IMMEDIATE &&
       scale.imm == 1 && index.reg == 0 && disp.imm == 0 {
        fi.* = cast(s32) base.index;
        return true;
    }
    return false;
}

tii_is_frame_load_opcode :: (opc: u32) -> bool {
    if opc == {
        case X86.MOV8rm; #through; case X86.MOV16rm; #through; case X86.MOV32rm; #through; case X86.MOVSSrm; #through;
        case X86.MOVSSrm_alt; #through; case X86.MOV64rm; #through; case X86.LD_Fp64m; #through; case X86.MOVSDrm; #through;
        case X86.MOVSDrm_alt; #through; case X86.MMX_MOVD64rm; #through; case X86.MMX_MOVQ64rm; #through;
        case X86.MOVAPSrm; #through; case X86.MOVUPSrm; #through; case X86.MOVAPDrm; #through; case X86.MOVUPDrm; #through;
        case X86.MOVDQArm; #through; case X86.MOVDQUrm;
            return true;
    }
    return false;
}

tii_is_frame_store_opcode :: (opc: u32) -> bool {
    if opc == {
        case X86.MOV8mr; #through; case X86.MOV16mr; #through; case X86.MOV32mr; #through; case X86.MOVSSmr; #through;
        case X86.MOV64mr; #through; case X86.ST_FpP64m; #through; case X86.MOVSDmr; #through; case X86.MMX_MOVD64mr; #through;
        case X86.MMX_MOVQ64mr; #through; case X86.MMX_MOVNTQmr; #through;
        case X86.MOVAPSmr; #through; case X86.MOVUPSmr; #through; case X86.MOVAPDmr; #through; case X86.MOVUPDmr; #through;
        case X86.MOVDQAmr; #through; case X86.MOVDQUmr;
            return true;
    }
    return false;
}

// isLoadFromStackSlot: the loaded register (0 = not a plain stack slot load)
tii_is_load_from_stack_slot :: (i: Mi, fi: *s32) -> Mreg {
    if tii_is_frame_load_opcode(mfn.instrs[i].opcode) && mi_op(i, 0).sub_reg == 0 && tii_is_frame_operand(i, 1, fi)
        return mi_op(i, 0).reg;
    return 0;
}

tii_is_store_to_stack_slot :: (i: Mi, fi: *s32) -> Mreg {
    if tii_is_frame_store_opcode(mfn.instrs[i].opcode) && mi_num_operands(i) > X86_ADDR_NUM_OPERANDS &&
       mi_op(i, X86_ADDR_NUM_OPERANDS).sub_reg == 0 && tii_is_frame_operand(i, 0, fi)
        return mi_op(i, X86_ADDR_NUM_OPERANDS).reg;
    return 0;
}

// MachineRegisterInfo::isConstantPhysReg: no defs anywhere of any alias (X86: none are constant except via
// TRI::isConstantPhysReg, which is false for every X86 register)

// TargetInstrInfo::isReMaterializable
tii_is_rematerializable :: (i: Mi) -> bool {
    opc := mfn.instrs[i].opcode;
    if opc == X86.IMPLICIT_DEF && mi_num_operands(i) == 1 return true;
    if !mcid_has(opc, MCID.Rematerializable) return false;
    return tii_is_rematerializable_impl(i);
}

// X86InstrInfo::isReMaterializableImpl (SSE2 subset of the opcode lists; no PIC base register in the static
// relocation model, so regIsPICBase is always false)
tii_is_rematerializable_impl :: (i: Mi) -> bool {
    opc := mfn.instrs[i].opcode;
    if opc == {
        case X86.IMPLICIT_DEF;
        case X86.LOAD_STACK_GUARD; #through; case X86.LD_Fp032; #through; case X86.LD_Fp064; #through;
        case X86.LD_Fp080; #through; case X86.LD_Fp132; #through; case X86.LD_Fp164; #through; case X86.LD_Fp180; #through;
        case X86.FsFLD0SD; #through; case X86.FsFLD0SS; #through; case X86.FsFLD0SH; #through; case X86.FsFLD0F128; #through;
        case X86.MMX_SET0; #through; case X86.MOV32ImmSExti8; #through; case X86.MOV32r0; #through; case X86.MOV32r1; #through;
        case X86.MOV32r_1; #through; case X86.MOV32ri64; #through; case X86.MOV64ImmSExti8; #through; case X86.V_SET0; #through;
        case X86.V_SETALLONES; #through; case X86.MOV16ri; #through; case X86.MOV32ri; #through; case X86.MOV64ri; #through;
        case X86.MOV64ri32; #through; case X86.MOV8ri; #through;
        case X86.AVX_SET0; #through; case X86.AVX1_SETALLONES; #through; case X86.AVX2_SETALLONES;
            return true;
        case X86.MOV8rm; #through; case X86.MOV8rm_NOREX; #through; case X86.MOV16rm; #through; case X86.MOV32rm; #through;
        case X86.MOV64rm; #through; case X86.MOVSSrm; #through; case X86.MOVSSrm_alt; #through; case X86.MOVSDrm; #through;
        case X86.MOVSDrm_alt; #through; case X86.MOVAPSrm; #through; case X86.MOVUPSrm; #through; case X86.MOVAPDrm; #through;
        case X86.MOVUPDrm; #through; case X86.MOVDQArm; #through; case X86.MOVDQUrm; #through; case X86.MMX_MOVD64rm; #through;
        case X86.MMX_MOVQ64rm;
            base := mi_op(i, 1 + X86_ADDR_BASE_REG);
            if base.kind == .REGISTER && mi_op(i, 1 + X86_ADDR_SCALE_AMT).kind == .IMMEDIATE &&
               mi_op(i, 1 + X86_ADDR_INDEX_REG).kind == .REGISTER && mi_op(i, 1 + X86_ADDR_INDEX_REG).reg == 0 &&
               mi_is_dereferenceable_invariant_load(i) {
                if base.reg == 0 || base.reg == X86.RIP return true;
            }
        case X86.LEA32r; #through; case X86.LEA64r;
            if mi_op(i, 1 + X86_ADDR_SCALE_AMT).kind == .IMMEDIATE && mi_op(i, 1 + X86_ADDR_INDEX_REG).kind == .REGISTER &&
               mi_op(i, 1 + X86_ADDR_INDEX_REG).reg == 0 && mi_op(i, 1 + X86_ADDR_DISP).kind != .REGISTER {
                base := mi_op(i, 1 + X86_ADDR_BASE_REG);
                if base.kind != .REGISTER return true;
                if base.reg == 0 return true;
            }
    }
    return tii_generic_is_rematerializable_impl(i);
}

// TargetInstrInfo::isReMaterializableImpl
tii_generic_is_rematerializable_impl :: (i: Mi) -> bool {
    if !mi_num_operands(i) || mi_op(i, 0).kind != .REGISTER return false;
    def_reg := mi_op(i, 0).reg;
    if mreg_is_virtual(def_reg) && mi_op(i, 0).sub_reg {
        reads, writes := mi_reads_writes_virtual_register(i, def_reg);
        if reads return false;
    }
    fi: s32;
    if tii_is_load_from_stack_slot(i, *fi) && mfi_object(fi).is_immutable return true;
    opc := mfn.instrs[i].opcode;
    if mcid_has(opc, MCID.NotDuplicable) || mi_may_store(i) || mi_may_raise_fp_exception(i) || mi_has_unmodeled_side_effects(i)
        return false;
    if opc == X86.INLINEASM || opc == X86.INLINEASM_BR return false;
    if mi_may_load(i) && !mi_is_dereferenceable_invariant_load(i) return false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER continue;
        r := op.reg;
        if r == 0 continue;
        if mreg_is_physical(r) {
            if !(op.flags & MO_DEF) {
                if !mri_is_constant_phys_reg(r) return false;
            } else return false;
            continue;
        }
        if (op.flags & MO_DEF) && r != def_reg return false;
    }
    return true;
}

// MachineInstr::readsWritesVirtualRegister
mi_reads_writes_virtual_register :: (i: Mi, reg: Mreg, ops: *[..] u32 = null) -> reads: bool, writes: bool {
    part_def, full_def, use := false, false, false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || op.reg != reg continue;
        if ops array_add(ops, cast(u32) k);
        if !(op.flags & MO_DEF) use |= !(op.flags & MO_UNDEF);
        else if op.sub_reg && !(op.flags & MO_UNDEF) part_def = true;
        else full_def = true;
    }
    return use || (part_def && !full_def), part_def || full_def;
}

// AnalyzeVirtRegInBundle
Virt_Reg_Info :: struct { reads, writes, tied: bool; }
analyze_virt_reg :: (i: Mi, reg: Mreg, ops: *[..] u32 = null) -> Virt_Reg_Info {
    ri: Virt_Reg_Info;
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op_id(i, k);
        op := *mfn.operands[o];
        if op.kind != .REGISTER || op.reg != reg continue;
        if ops array_add(ops, cast(u32) k);
        if ra_mo_reads_reg(o) {
            ri.reads = true;
            if op.flags & MO_DEF ri.tied = true;
        }
        if op.flags & MO_DEF ri.writes = true;
        else if !ri.tied {
            d: u32;
            if ra_mi_is_reg_tied_to_def_operand(i, cast(u32) k, *d) ri.tied = true;
        }
    }
    return ri;
}

// AnalyzePhysRegInBundle, computeRegisterLiveness: ra_mi_queries.jai (jai_l5_ssa)

// MachineFunction::CloneMachineInstr (not inserted)
mi_clone :: (orig: Mi) -> Mi {
    o := mfn.instrs[orig];
    n := mi_create(o.opcode, o.debug_loc);
    for k: 0..mi_num_operands(orig)-1 {
        op := mfn.operands[mfn.instrs[orig].ops_start + cast(u32) k];
        op.reg_prev = MI_NONE; op.reg_next = MI_NONE;
        tied := op.tied_to;
        op.tied_to = 0;
        mi_add_operand(n, op);
    }
    // re-tie (tied_to is stored on both operands of a pair)
    for k: 0..mi_num_operands(orig)-1 {
        t := mfn.operands[mfn.instrs[orig].ops_start + cast(u32) k].tied_to;
        if t mfn.operands[mfn.instrs[n].ops_start + cast(u32) k].tied_to = t;
    }
    mfn.instrs[n].flags = o.flags & ~(MIF_BUNDLED_PRED | MIF_BUNDLED_SUCC);
    for m: o.mem_ops array_add(*mfn.instrs[n].mem_ops, m);
    return n;
}

// MachineInstr::substituteRegister(FromReg, ToReg, SubIdx) for a virtual ToReg


// X86InstrInfo::reMaterialize: insert a copy of `orig` before `before` in `b` defining dest_reg. Returns it.
tii_remat :: (b: Mbb, before: Mi, dest_reg: Mreg, sub_idx: u32, orig: Mi) -> Mi {
    clobbers_eflags := mi_modifies_register(orig, X86.EFLAGS);
    n: Mi;
    if clobbers_eflags && mbb_compute_register_liveness(b, X86.EFLAGS, before) != .DEAD {
        value: s64;
        opc := mfn.instrs[orig].opcode;
        if opc == X86.MOV32r0 value = 0;
        else if opc == X86.MOV32r1 value = 1;
        else if opc == X86.MOV32r_1 value = -1;
        else fatal("unexpected instruction in reMaterialize");
        n = mi_build(b, before, X86.MOV32ri, mfn.instrs[orig].debug_loc);
        op0 := mfn.operands[mfn.instrs[orig].ops_start];
        mi_add_reg(n, op0.reg, op0.flags & ~(MO_KILL), op0.sub_reg);
        mi_add_imm(n, value);
    } else {
        n = mi_clone(orig);
        mbb_insert(b, before, n);
    }
    mi_substitute_register(n, mi_op(orig, 0).reg, dest_reg, sub_idx);
    return n;
}
