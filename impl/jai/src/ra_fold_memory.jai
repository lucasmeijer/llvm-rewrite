// Folding a stack slot into an instruction for the spiller: TargetInstrInfo::foldMemoryOperand(MI, Ops, FI)
// (llvm/lib/CodeGen/TargetInstrInfo.cpp) and X86InstrInfo::foldMemoryOperandImpl (the frame index form and the
// operand form with foldMemoryOperandCustom, fuseInst, fuseTwoAddrInst, commuteOperandsForFold, hasPartialRegUpdate;
// llvm/lib/Target/X86/X86InstrInfo.cpp) over jai_l5_combine's fold tables (x86_fold_tables.jai).
// Subtarget: x86-64 generic (no slow two-mem-ops / slow indirect calls, no NDD, no AVX: the undef-register-update
// rule never blocks a load fold, POPCNT/LZCNT/TZCNT false deps are off).

// hasPartialRegUpdate(Opcode, Subtarget, ForLoadFold = true)
x86_has_partial_reg_update_for_load_fold :: (opc: u32) -> bool {
    if opc == {
        case X86.CVTSD2SSrr; #through; case X86.CVTSD2SSrm; #through; case X86.CVTSS2SDrr; #through;
        case X86.CVTSS2SDrm; #through; case X86.MOVHPDrm; #through; case X86.MOVHPSrm; #through;
        case X86.MOVLPDrm; #through; case X86.MOVLPSrm; #through; case X86.RCPSSr; #through; case X86.RCPSSm; #through;
        case X86.RCPSSr_Int; #through; case X86.RCPSSm_Int; #through; case X86.ROUNDSDri; #through;
        case X86.ROUNDSDmi; #through; case X86.ROUNDSSri; #through; case X86.ROUNDSSmi; #through;
        case X86.RSQRTSSr; #through; case X86.RSQRTSSm; #through; case X86.RSQRTSSr_Int; #through;
        case X86.RSQRTSSm_Int; #through; case X86.SQRTSSr; #through; case X86.SQRTSSm; #through;
        case X86.SQRTSSr_Int; #through; case X86.SQRTSSm_Int; #through; case X86.SQRTSDr; #through;
        case X86.SQRTSDm; #through; case X86.SQRTSDr_Int; #through; case X86.SQRTSDm_Int;
            return true;
    }
    return false;
}

fn_has_opt_size :: () -> bool { return fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize); }

// addOperands(MIB, MOs, PtrOffset): a frame index gets addOffset (scale 1, no index, displacement, no segment);
// a full address (5 operands) gets PtrOffset added to its displacement
fold_add_operands :: (n: Mi, mos: [] Mach_Operand, ptr_offset: s64 = 0) {
    if mos.count < 4 {
        for mos { op := it; op.tied_to = 0; mi_add_operand(n, op); }
        mi_add_imm(n, 1);
        mi_add_reg(n, 0, 0);
        mi_add_imm(n, ptr_offset);
        mi_add_reg(n, 0, 0);
        return;
    }
    for mos {
        op := it;
        op.tied_to = 0;
        if it_index == 3 && ptr_offset != 0 op.imm += ptr_offset;   // addDisp (immediate or symbol offset)
        mi_add_operand(n, op);
    }
}
fold_fi_operands :: (fi: s32) -> [1] Mach_Operand {
    r: [1] Mach_Operand;
    r[0].kind = .FRAME_INDEX;
    r[0].index = fi;
    return r;
}

// updateOperandRegConstraints
fold_update_operand_reg_constraints :: (n: Mi) {
    opc := mfn.instrs[n].opcode;
    for k: 0..mi_num_operands(n)-1 {
        op := mi_op(n, k);
        if op.kind != .REGISTER || !mreg_is_virtual(op.reg) continue;
        if k >= mcid_num_operands(opc) continue;
        rc := mcid_op_reg_class(opc, cast(u32) k, 0);
        if rc < 0 continue;
        cur := mri_reg_class(op.reg);
        if x86_rc_has_sub_class_eq(cast(u32) rc, cur) continue;
        c := x86_rc_common_sub_class(cur, cast(u32) rc);
        if c >= 0 mri_set_reg_class(op.reg, cast(u32) c);
    }
}

fold_copy_operand :: (n: Mi, src: Mi, k: s64) {
    op := mfn.operands[mfn.instrs[src].ops_start + cast(u32) k];
    op.tied_to = 0;
    mi_add_operand(n, op);
}

// fuseInst
fold_fuse_inst :: (opc: u32, op_no: s64, mos: [] Mach_Operand, before: Mi, m: Mi, ptr_offset: s64 = 0) -> Mi {
    n := mi_create(opc, mfn.instrs[m].debug_loc);
    for k: 0..mi_num_operands(m)-1 {
        if k == op_no fold_add_operands(n, mos, ptr_offset);
        else fold_copy_operand(n, m, k);
    }
    fold_update_operand_reg_constraints(n);
    if mfn.instrs[m].flags & MIF_NO_FP_EXCEPT mfn.instrs[n].flags |= MIF_NO_FP_EXCEPT;
    mbb_insert(mfn.instrs[before].parent, before, n);
    return n;
}

// fuseTwoAddrInst
fold_fuse_two_addr_inst :: (opc: u32, mos: [] Mach_Operand, before: Mi, m: Mi) -> Mi {
    n := mi_create(opc, mfn.instrs[m].debug_loc);
    fold_add_operands(n, mos);
    num_ops := cast(s64) mcid_num_operands(mfn.instrs[m].opcode) - 2;
    for i: 0..num_ops-1 fold_copy_operand(n, m, i + 2);
    for k: num_ops + 2..mi_num_operands(m)-1 fold_copy_operand(n, m, k);
    fold_update_operand_reg_constraints(n);
    mbb_insert(mfn.instrs[before].parent, before, n);
    return n;
}

// foldMemoryOperandImpl(MF, MI, OpNum, MOs = {FI}, InsertPt, Size, Alignment, AllowCommute)
fold_memory_operand_impl_op :: (m: Mi, op_num: s64, mos: [] Mach_Operand, before: Mi, size: s64, align_log2: u8, allow_commute: bool) -> Mi {
    opc := mfn.instrs[m].opcode;
    if !fn_has_opt_size() && x86_has_partial_reg_update_for_load_fold(opc) return MI_NONE;
    num_ops := cast(s64) mcid_num_operands(opc);
    is_two_addr := num_ops > 1 && op_num < 2 && mi_op(m, 0).kind == .REGISTER && mi_op(m, 1).kind == .REGISTER &&
                   mi_op(m, 0).reg == mi_op(m, 1).reg;
    // foldMemoryOperandCustom
    if opc == X86.MOV32r0 {
        n := mi_build(mfn.instrs[before].parent, before, ifx size == 4 then cast(u32) X86.MOV32mi else cast(u32) X86.MOV64mi32, mfn.instrs[m].debug_loc);
        fold_add_operands(n, mos);
        mi_add_imm(n, 0);
        return n;
    }
    if opc == X86.MOVHLPSrr && op_num == 2 {
        rc := mcid_op_reg_class(opc, 2, 0);
        rc_size := ifx rc >= 0 then x86_rc_reg_size_bits(cast(u32) rc) / 8 else 0;
        if (size == 0 || size >= 16) && rc_size >= 16 && align_log2 >= 3 return fold_fuse_inst(X86.MOVLPSrm, op_num, mos, before, m, 8);
    }
    if opc == X86.UNPCKLPDrr && op_num == 2 {
        rc := mcid_op_reg_class(opc, 2, 0);
        rc_size := ifx rc >= 0 then x86_rc_reg_size_bits(cast(u32) rc) / 8 else 0;
        if (size == 0 || size >= 16) && rc_size >= 16 && align_log2 < 4 return fold_fuse_inst(X86.MOVHPDrm, op_num, mos, before, m);
    }
    entry := ifx is_two_addr then x86_lookup_two_addr_fold_table(opc) else x86_lookup_fold_table(opc, cast(u32) op_num);
    if entry {
        new_opc := cast(u32) entry.dst_op;
        need_align_log2 := cast(u8) ((entry.flags & TB_ALIGN_MASK) >> TB_ALIGN_SHIFT);
        if align_log2 < need_align_log2 return MI_NONE;
        narrow := false;
        if size {
            rc := mcid_op_reg_class(opc, cast(u32) op_num, 0);
            rc_size := ifx rc >= 0 then cast(s64) x86_rc_reg_size_bits(cast(u32) rc) / 8 else 0;
            if (entry.flags & TB_FOLDED_LOAD) && size < rc_size {
                if new_opc != X86.MOV64rm || rc_size != 8 || size != 4 return MI_NONE;
                if mi_op(m, 0).sub_reg || mi_op(m, 1).sub_reg return MI_NONE;
                new_opc = X86.MOV32rm;
                narrow = true;
            }
            if (entry.flags & TB_FOLDED_STORE) && size != rc_size return MI_NONE;
        }
        n := ifx is_two_addr then fold_fuse_two_addr_inst(new_opc, mos, before, m) else fold_fuse_inst(new_opc, op_num, mos, before, m);
        if narrow {
            d := mi_op(n, 0);
            if mreg_is_physical(d.reg) mo_set_reg(mi_op_id(n, 0), x86_get_sub_reg(d.reg, X86.sub_32bit));
            else d.sub_reg = cast(u16) X86.sub_32bit;
        }
        return n;
    }
    if allow_commute {
        // commuteOperandsForFold
        idx1 := op_num;
        r1 := idx1; r2: s64 = TII_COMMUTE_ANY_OPERAND_INDEX;
        if !tii_find_commuted_op_indices(m, *r1, *r2) return MI_NONE;
        idx2 := r2;
        has_def := mcid_num_defs(opc) != 0;
        reg0 := ifx has_def then mi_op(m, 0).reg else 0;
        reg1 := mi_op(m, idx1).reg;
        reg2 := mi_op(m, idx2).reg;
        tied1 := mcid_tied_to(opc, cast(u32) idx1) == 0;
        tied2 := mcid_tied_to(opc, cast(u32) idx2) == 0;
        if (has_def && reg0 == reg1 && tied1) || (has_def && reg0 == reg2 && tied2) return MI_NONE;
        if !tii_commute_instruction(m, idx1, idx2) return MI_NONE;
        n := fold_memory_operand_impl_op(m, idx2, mos, before, size, align_log2, false);
        if n != MI_NONE return n;
        tii_commute_instruction(m, idx1, idx2);
    }
    return MI_NONE;
}

// X86InstrInfo::foldMemoryOperandImpl(MF, MI, Ops, FrameIndex)
fold_memory_operand_impl_fi :: (m: Mi, ops: [] u32, fi: s32) -> Mi {
    opc := mfn.instrs[m].opcode;
    if !fn_has_opt_size() && x86_has_partial_reg_update_for_load_fold(opc) return MI_NONE;
    for k: ops {
        op := mi_op(m, k);
        if opc == X86.MOV32r0 && op.sub_reg == X86.sub_32bit continue;
        if op.sub_reg && ((op.flags & MO_DEF) || op.sub_reg == X86.sub_8bit_hi) return MI_NONE;
    }
    size := mfi_object(fi).size;
    align_log2 := min(mfi_object(fi).align_log2, cast(u8) 4);   // no stack realignment: capped at the stack alignment
    if ops.count == 2 && ops[0] == 0 && ops[1] == 1 {
        new_opc: u32 = 0;
        rc_size: s64 = 0;
        if opc == {
            case X86.TEST8rr; new_opc = X86.CMP8ri; rc_size = 1;
            case X86.TEST16rr; new_opc = X86.CMP16ri; rc_size = 2;
            case X86.TEST32rr; new_opc = X86.CMP32ri; rc_size = 4;
            case X86.TEST64rr; new_opc = X86.CMP64ri32; rc_size = 8;
            case; return MI_NONE;
        }
        if size < rc_size return MI_NONE;
        // change to CMPxxri r, 0
        mfn.instrs[m].opcode = new_opc;
        o1 := mi_op_id(m, 1);
        mri_remove_from_use_list(o1);
        mfn.operands[o1].kind = .IMMEDIATE;
        mfn.operands[o1].imm = 0;
        mfn.operands[o1].reg = 0;
        mfn.operands[o1].flags = 0;
        mfn.operands[o1].sub_reg = 0;
    } else if ops.count != 1 return MI_NONE;
    fi_ops := fold_fi_operands(fi);
    return fold_memory_operand_impl_op(m, ops[0], fi_ops, m, size, align_log2, true);
}

// TargetInstrInfo::foldMemoryOperand(MI, Ops, FI): returns (FoldMI, CopyMI)
tii_fold_memory_operand :: (m: Mi, ops: [] u32, fi: s32) -> Mi {
    is_store := false;
    for k: ops if mi_op(m, k).flags & MO_DEF is_store = true;
    is_load := false;
    for k: ops if !(mi_op(m, k).flags & MO_DEF) is_load = true;
    mem_size: s64 = 0;
    if is_store mem_size = mfi_object(fi).size;
    else for k: ops {
        op_size := mfi_object(fi).size;
        sub := mi_op(m, k).sub_reg;
        if sub {
            sz := cast(s64) x86_sub_reg_idx_size(sub);
            if sz > 0 && !(sz % 8) op_size = sz / 8;
        }
        mem_size = max(mem_size, op_size);
    }
    opc := mfn.instrs[m].opcode;
    if opc == X86.STACKMAP || opc == X86.PATCHPOINT || opc == X86.STATEPOINT || opc == X86.INLINEASM || opc == X86.INLINEASM_BR
        return MI_NONE;   // foldPatchpoint / foldInlineAsmMemOperand: not supported (no folding)
    n := fold_memory_operand_impl_fi(m, ops, fi);
    if n != MI_NONE {
        // setMemRefs(MI.memoperands()) + the fixed-stack memory operand
        mfn.instrs[n].mem_ops.count = 0;
        for mfn.instrs[m].mem_ops array_add(*mfn.instrs[n].mem_ops, it);
        mmo: Mach_Mem_Operand;
        if is_store mmo.flags |= MMO_STORE;
        if is_load mmo.flags |= MMO_LOAD;
        mmo.ptr_kind = .FIXED_STACK;
        mmo.ptr_fi = fi;
        mmo.mem_ty = llt_scalar(cast(u32) (mem_size * 8));
        mmo.base_align_log2 = mfi_object(fi).align_log2;
        mi_add_mem_operand(n, mmo);
        mfn.instrs[n].pre_sym = mfn.instrs[m].pre_sym;
        mfn.instrs[n].post_sym = mfn.instrs[m].post_sym;
        return n;
    }
    return tii_fold_copy_to_stack(m, ops, fi);
}

// isNonFoldablePartialRegisterLoad (SSE2 user opcodes)
x86_is_non_foldable_partial_register_load :: (load_mi: Mi, user: Mi) -> bool {
    opc := mfn.instrs[load_mi].opcode;
    uopc := mfn.instrs[user].opcode;
    reg_size := x86_rc_reg_size_bits(mri_reg_class(mi_op(load_mi, 0).reg));
    if (opc == X86.MOVSSrm || opc == X86.MOVSSrm_alt) && reg_size > 32 {
        if uopc == {
            case X86.CVTSS2SDrr_Int; #through; case X86.CVTSS2SIrr_Int; #through; case X86.CVTSS2SI64rr_Int; #through;
            case X86.CVTTSS2SIrr_Int; #through; case X86.CVTTSS2SI64rr_Int; #through; case X86.RCPSSr_Int; #through;
            case X86.RSQRTSSr_Int; #through; case X86.ROUNDSSri_Int; #through; case X86.COMISSrr_Int; #through;
            case X86.UCOMISSrr_Int; #through; case X86.ADDSSrr_Int; #through; case X86.CMPSSrri_Int; #through;
            case X86.DIVSSrr_Int; #through; case X86.MAXSSrr_Int; #through; case X86.MINSSrr_Int; #through;
            case X86.MULSSrr_Int; #through; case X86.SQRTSSr_Int; #through; case X86.SUBSSrr_Int;
                return false;
        }
        return true;
    }
    if (opc == X86.MOVSDrm || opc == X86.MOVSDrm_alt) && reg_size > 64 {
        if uopc == {
            case X86.CVTSD2SSrr_Int; #through; case X86.CVTSD2SIrr_Int; #through; case X86.CVTSD2SI64rr_Int; #through;
            case X86.CVTTSD2SIrr_Int; #through; case X86.CVTTSD2SI64rr_Int; #through; case X86.ROUNDSDri_Int; #through;
            case X86.COMISDrr_Int; #through; case X86.UCOMISDrr_Int; #through; case X86.ADDSDrr_Int; #through;
            case X86.CMPSDrri_Int; #through; case X86.DIVSDrr_Int; #through; case X86.MAXSDrr_Int; #through;
            case X86.MINSDrr_Int; #through; case X86.MULSDrr_Int; #through; case X86.SQRTSDr_Int; #through;
            case X86.SUBSDrr_Int;
                return false;
        }
        return true;
    }
    return false;
}

// TargetInstrInfo::foldMemoryOperand(MI, Ops, LoadMI) with X86's foldMemoryOperandImpl(..., LoadMI, ...).
// The V_SET0 / FsFLD0 constant-pool materialization is not ported (no fold for those).
tii_fold_memory_operand_load :: (m: Mi, ops: [] u32, load_mi: Mi) -> Mi {
    opc := mfn.instrs[m].opcode;
    if opc == X86.STACKMAP || opc == X86.PATCHPOINT || opc == X86.STATEPOINT || opc == X86.INLINEASM || opc == X86.INLINEASM_BR
        return MI_NONE;
    for k: ops if mi_op(m, k).sub_reg return MI_NONE;
    n: Mi = MI_NONE;
    fi: s32;
    if tii_is_load_from_stack_slot(load_mi, *fi) {
        if x86_is_non_foldable_partial_register_load(load_mi, m) return MI_NONE;
        n = fold_memory_operand_impl_fi(m, ops, fi);
    } else {
        if !fn_has_opt_size() && x86_has_partial_reg_update_for_load_fold(opc) return MI_NONE;
        load_opc := mfn.instrs[load_mi].opcode;
        align_log2: u8;
        if mfn.instrs[load_mi].mem_ops.count == 1 align_log2 = mfn.mem_operands[mfn.instrs[load_mi].mem_ops[0]].base_align_log2;
        else if load_opc == {
            case X86.V_SET0; #through; case X86.V_SETALLONES; #through; case X86.FsFLD0F128; align_log2 = 4;
            case X86.MMX_SET0; #through; case X86.FsFLD0SD; align_log2 = 3;
            case X86.FsFLD0SS; align_log2 = 2;
            case X86.FsFLD0SH; align_log2 = 1;
            case; return MI_NONE;
        }
        if ops.count == 2 && ops[0] == 0 && ops[1] == 1 {
            new_opc: u32 = 0;
            if opc == {
                case X86.TEST8rr; new_opc = X86.CMP8ri;
                case X86.TEST16rr; new_opc = X86.CMP16ri;
                case X86.TEST32rr; new_opc = X86.CMP32ri;
                case X86.TEST64rr; new_opc = X86.CMP64ri32;
                case; return MI_NONE;
            }
            mfn.instrs[m].opcode = new_opc;
            o1 := mi_op_id(m, 1);
            mri_remove_from_use_list(o1);
            mfn.operands[o1].kind = .IMMEDIATE;
            mfn.operands[o1].imm = 0; mfn.operands[o1].reg = 0; mfn.operands[o1].flags = 0; mfn.operands[o1].sub_reg = 0;
        } else if ops.count != 1 return MI_NONE;
        if mi_op(load_mi, 0).sub_reg != mi_op(m, ops[0]).sub_reg return MI_NONE;
        mos: [5] Mach_Operand;
        if load_opc == X86.MMX_SET0 || load_opc == X86.V_SET0 || load_opc == X86.V_SETALLONES || load_opc == X86.FsFLD0SH ||
           load_opc == X86.FsFLD0SD || load_opc == X86.FsFLD0SS || load_opc == X86.FsFLD0F128 {
            // fold a V_SET0 / V_SETALLONES / FsFLD0 as a load of a constant-pool entry (RIP-relative, small code model)
            ty: Type_Id;
            all_ones := false;
            if load_opc == {
                case X86.FsFLD0SS; ty = type_simple(.FLOAT);
                case X86.FsFLD0SD; ty = type_simple(.DOUBLE);
                case X86.FsFLD0F128; ty = type_simple(.FP128);
                case X86.FsFLD0SH; ty = type_simple(.HALF);
                case X86.MMX_SET0; ty = type_vector(2, ir.t_i32, false);
                case X86.V_SETALLONES; all_ones = true; ty = type_vector(4, ir.t_i32, false);
                case; ty = type_vector(4, ir.t_i32, false);
            }
            c := ifx all_ones then cf_all_ones(ty) else const_null_value(ty);
            cpi := mf_constant_pool_index(c, align_log2);
            mos[0].kind = .REGISTER; mos[0].reg = X86.RIP;
            mos[1].kind = .IMMEDIATE; mos[1].imm = 1;
            mos[2].kind = .REGISTER; mos[2].reg = 0;
            mos[3].kind = .CONSTANT_POOL_INDEX; mos[3].index = cpi; mos[3].imm = 0;
            mos[4].kind = .REGISTER; mos[4].reg = 0;
        } else {
            if x86_is_non_foldable_partial_register_load(load_mi, m) return MI_NONE;
            num_ops := cast(s64) mcid_num_operands(load_opc);
            for k: 0..4 mos[k] = mfn.operands[mfn.instrs[load_mi].ops_start + cast(u32) (num_ops - 5 + k)];
        }
        n = fold_memory_operand_impl_op(m, ops[0], mos, m, 0, align_log2, true);
    }
    if n == MI_NONE return MI_NONE;
    // setMemRefs: MI's memory operands plus LoadMI's
    mfn.instrs[n].mem_ops.count = 0;
    for mfn.instrs[m].mem_ops array_add(*mfn.instrs[n].mem_ops, it);
    for mfn.instrs[load_mi].mem_ops array_add(*mfn.instrs[n].mem_ops, it);
    return n;
}
