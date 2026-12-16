// Folding a load into its user (TargetInstrInfo::optimizeLoadInstr / foldMemoryOperand with a LoadMI, the X86
// foldMemoryOperandImpl variants, fuseInst, foldMemoryOperandCustom) and unfolding a load out of an instruction
// (X86InstrInfo::getOpcodeAfterMemoryUnfold / unfoldMemoryOperand on MachineInstrs).
// Ported from llvm/lib/CodeGen/TargetInstrInfo.cpp and llvm/lib/Target/X86/X86InstrInfo.cpp, over the fold
// tables of x86_fold_tables.jai. Subtarget: x86-64 SSE2 (no AVX/AVX-512/APX, no slowTwoMemOps/slowIndirectCall).
// Not ported (no fold, never wrong): folding the constant-materializing pseudos (V_SET0, FsFLD0SD, ...) as a new
// constant-pool load, broadcast folds, INSERTPS (SSE4.1).

X86_ADDR_NUM_OPERANDS :: 5;
MS_NO_FI :: -0x8000_0000;

// X86 isFrameOperand + isLoadFromStackSlot: the frame index, or -2^31 when MI is not a plain stack-slot load
ms_is_load_from_stack_slot :: (i: Mi) -> s64 {
    if !ms_is_frame_load_opcode(mi_opc(i)) || mi_op(i, 0).sub_reg return MS_NO_FI;
    if mi_num_operands(i) < 6 return MS_NO_FI;
    b := mi_op(i, 1); s := mi_op(i, 2); x := mi_op(i, 3); d := mi_op(i, 4);
    if b.kind == .FRAME_INDEX && s.kind == .IMMEDIATE && x.kind == .REGISTER && d.kind == .IMMEDIATE &&
       s.imm == 1 && x.reg == 0 && d.imm == 0 return b.index;
    return MS_NO_FI;
}

// hasPartialRegUpdate(Opcode, Subtarget, ForLoadFold = true) for SSE2
ms_has_partial_reg_update_for_load_fold :: (o: u32) -> bool {
    if o == {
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

ms_opt_for_size :: () -> bool { return fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize); }

// isNonFoldablePartialRegisterLoad (SSE subset: MOVSS/MOVSD loads into a register wider than the load, whose
// user is not a scalar _Int instruction)
ms_is_non_foldable_partial_register_load :: (load: Mi, user: Mi) -> bool {
    o := mi_opc(load);
    reg_size := x86_rc_reg_size_bits(mri_reg_class(mi_op(load, 0).reg));
    uname := x86_opcode_name(mi_opc(user));
    if (o == X86.MOVSSrm || o == X86.MOVSSrm_alt) && reg_size > 32 {
        for string.["CVTSS2SDrr_Int", "CVTSS2SIrr_Int", "CVTSS2SI64rr_Int", "CVTTSS2SIrr_Int", "CVTTSS2SI64rr_Int",
                    "RCPSSr_Int", "RSQRTSSr_Int", "ROUNDSSri_Int", "COMISSrr_Int", "UCOMISSrr_Int", "ADDSSrr_Int",
                    "CMPSSrri_Int", "DIVSSrr_Int", "MAXSSrr_Int", "MINSSrr_Int", "MULSSrr_Int", "SQRTSSr_Int", "SUBSSrr_Int"]
            if uname == it return false;
        return true;
    }
    if (o == X86.MOVSDrm || o == X86.MOVSDrm_alt) && reg_size > 64 {
        for string.["CVTSD2SSrr_Int", "CVTSD2SIrr_Int", "CVTSD2SI64rr_Int", "CVTTSD2SIrr_Int", "CVTTSD2SI64rr_Int",
                    "ROUNDSDri_Int", "COMISDrr_Int", "UCOMISDrr_Int", "ADDSDrr_Int", "CMPSDrri_Int", "DIVSDrr_Int",
                    "MAXSDrr_Int", "MINSDrr_Int", "MULSDrr_Int", "SQRTSDr_Int", "SUBSDrr_Int"]
            if uname == it return false;
        return true;
    }
    return false;
}

// updateOperandRegConstraints
ms_update_operand_reg_constraints :: (i: Mi) {
    n := cast(s64) mcid_num_operands(mi_opc(i));
    for k: 0..min(n, mi_num_operands(i))-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !mreg_is_virtual(op.reg) continue;
        rc := mcid_op_reg_class(mi_opc(i), cast(u32) k, 1);
        if rc >= 0 mri_constrain_reg_class(op.reg, cast(u32) rc);
    }
}

// addOperands(MIB, MOs, PtrOffset)
ms_add_address_operands :: (n: Mi, mos: [] Mach_Operand, ptr_offset: s64 = 0) {
    if mos.count < 4 {
        for mos { o := it; o.tied_to = 0; mi_add_operand(n, o); }
        // addOffset: scale 1, no index, the offset, no segment
        mi_add_imm(n, 1); mi_add_reg(n, 0); mi_add_imm(n, ptr_offset); mi_add_reg(n, 0);
        return;
    }
    for mo, k: mos {
        o := mo; o.tied_to = 0;
        if k == 3 && ptr_offset != 0 {
            // MachineInstrBuilder::addDisp
            if o.kind == .IMMEDIATE o.imm += ptr_offset;
            else o.imm += ptr_offset;   // global / constant pool / symbol offsets live in imm
        }
        mi_add_operand(n, o);
    }
}

// fuseInst: MI's operands with operand op_num replaced by the address, inserted before MI
ms_fuse_inst :: (opc: u32, op_num: s64, mos: [] Mach_Operand, i: Mi, ptr_offset: s64 = 0) -> Mi {
    n := mi_create(opc, mfn.instrs[i].debug_loc);
    for k: 0..mi_num_operands(i)-1 {
        if k == op_num { ms_add_address_operands(n, mos, ptr_offset); continue; }
        o := mfn.operands[mi_op_id(i, k)];
        o.tied_to = 0;
        mi_add_operand(n, o);
    }
    ms_update_operand_reg_constraints(n);
    if mfn.instrs[i].flags & MIF_NO_FP_EXCEPT mfn.instrs[n].flags |= MIF_NO_FP_EXCEPT;
    mbb_insert(mfn.instrs[i].parent, i, n);
    return n;
}

// foldMemoryOperandCustom (SSE2 cases)
ms_fold_memory_operand_custom :: (i: Mi, op_num: s64, mos: [] Mach_Operand, size: s64, align: u64) -> Mi {
    o := mi_opc(i);
    rc_size :: (i: Mi, k: s64) -> s64 {
        rc := mcid_op_reg_class(mi_opc(i), cast(u32) k, 1);
        if rc < 0 return 0;
        return cast(s64) x86_rc_reg_size_bits(cast(u32) rc) / 8;
    }
    if o == X86.MOVHLPSrr && op_num == 2 {
        if (size == 0 || size >= 16) && rc_size(i, op_num) >= 16 && align >= 8
            return ms_fuse_inst(X86.MOVLPSrm, op_num, mos, i, 8);
    }
    if o == X86.UNPCKLPDrr && op_num == 2 {
        if (size == 0 || size >= 16) && rc_size(i, op_num) >= 16 && align < 16
            return ms_fuse_inst(X86.MOVHPDrm, op_num, mos, i);
    }
    return MI_NONE;
}

// X86InstrInfo::commuteOperandsForFold
ms_commute_operands_for_fold :: (i: Mi, idx1: s64) -> s64 {
    a := idx1; b := TII_COMMUTE_ANY_OPERAND_INDEX;
    if !tii_find_commuted_op_indices(i, *a, *b) return idx1;
    has_def := mcid_num_defs(mi_opc(i)) != 0;
    r0: Mreg = ifx has_def then mi_op(i, 0).reg else 0;
    r1 := mi_op(i, a).reg; r2 := mi_op(i, b).reg;
    tied1 := mcid_tied_to(mi_opc(i), cast(u32) a) == 0;
    tied2 := mcid_tied_to(mi_opc(i), cast(u32) b) == 0;
    if (has_def && r0 == r1 && tied1) || (has_def && r0 == r2 && tied2) return idx1;
    return ifx tii_commute_instruction(i, a, b) then b else idx1;
}

// X86InstrInfo::foldMemoryOperandImpl(MF, MI, OpNum, MOs, InsertPt, Size, Alignment, AllowCommute, CopyMI)
ms_fold_memory_operand_impl_mos :: (i: Mi, op_num: s64, mos: [] Mach_Operand, size: s64, align: u64, allow_commute: bool) -> Mi {
    o := mi_opc(i);
    if !ms_opt_for_size() && ms_has_partial_reg_update_for_load_fold(o) return MI_NONE;
    num_ops := cast(s64) mcid_num_operands(o);
    is_two_addr := num_ops > 1 && op_num < 2 && mi_op(i, 0).kind == .REGISTER && mi_op(i, 1).kind == .REGISTER &&
                   mi_op(i, 0).reg == mi_op(i, 1).reg;
    if o == X86.ADD32ri && mi_op(i, 2).target_flags == X86II_MO_GOT_ABSOLUTE_ADDRESS return MI_NONE;
    if mos.count == X86_ADDR_NUM_OPERANDS && mos[3].target_flags == X86II_MO_GOTTPOFF && o != X86.ADD64rr return MI_NONE;
    custom := ms_fold_memory_operand_custom(i, op_num, mos, size, align);
    if custom != MI_NONE return custom;
    e := ifx is_two_addr then x86_lookup_two_addr_fold_table(o) else x86_lookup_fold_table(o, cast(u32) op_num);
    if e {
        need := (cast(u64) 1) << ((e.flags & TB_ALIGN_MASK) >> TB_ALIGN_SHIFT);
        if align < need return MI_NONE;
        opcode := cast(u32) e.dst_op;
        narrow := false;
        if size {
            rc := mcid_op_reg_class(o, cast(u32) op_num, 1);
            rcs := ifx rc >= 0 then cast(s64) x86_rc_reg_size_bits(cast(u32) rc) / 8 else 0;
            if (e.flags & TB_FOLDED_LOAD) && size < rcs {
                if opcode != X86.MOV64rm || rcs != 8 || size != 4 return MI_NONE;
                if mi_op(i, 0).sub_reg || mi_op(i, 1).sub_reg return MI_NONE;
                opcode = X86.MOV32rm;
                narrow = true;
            }
            if (e.flags & TB_FOLDED_STORE) && size != rcs return MI_NONE;
        }
        n: Mi;
        if is_two_addr ra_fatal("unsupported: two-address memory fold in SSA form");
        n = ms_fuse_inst(opcode, op_num, mos, i);
        if narrow {
            d := mi_op(n, 0);
            if mreg_is_physical(d.reg) mo_set_reg(mi_op_id(n, 0), x86_get_sub_reg(d.reg, X86.sub_32bit));
            else d.sub_reg = X86.sub_32bit;
        }
        return n;
    }
    if allow_commute {
        idx2 := ms_commute_operands_for_fold(i, op_num);
        if idx2 == op_num return MI_NONE;
        n := ms_fold_memory_operand_impl_mos(i, idx2, mos, size, align, false);
        if n != MI_NONE return n;
        tii_commute_instruction(i, op_num, idx2);
    }
    return MI_NONE;
}

// X86InstrInfo::foldMemoryOperandImpl(MF, MI, Ops, FrameIndex, CopyMI)
ms_fold_memory_operand_impl_fi :: (i: Mi, ops: [] s64, fi: s64) -> Mi {
    if !ms_opt_for_size() && ms_has_partial_reg_update_for_load_fold(mi_opc(i)) return MI_NONE;
    for k: ops {
        op := mi_op(i, k);
        if mi_opc(i) == X86.MOV32r0 && op.sub_reg == X86.sub_32bit continue;
        if op.sub_reg && ((op.flags & MO_DEF) || op.sub_reg == X86.sub_8bit_hi) return MI_NONE;
    }
    size := mfi_object(fi).size;
    align := (cast(u64) 1) << mfi_object(fi).align_log2;
    // no stack realignment: clamp to the stack alignment (16)
    if !ra_has_stack_realignment() && align > 16 align = 16;
    mos: [1] Mach_Operand;
    mos[0].kind = .FRAME_INDEX; mos[0].index = fi;
    if ops.count == 2 && ops[0] == 0 && ops[1] == 1 {
        new_opc: u32; rcs: s64;
        if mi_opc(i) == {
            case X86.TEST8rr; new_opc = X86.CMP8ri; rcs = 1;
            case X86.TEST16rr; new_opc = X86.CMP16ri; rcs = 2;
            case X86.TEST32rr; new_opc = X86.CMP32ri; rcs = 4;
            case X86.TEST64rr; new_opc = X86.CMP64ri32; rcs = 8;
            case; return MI_NONE;
        }
        if size < rcs return MI_NONE;
        mfn.instrs[i].opcode = new_opc;
        mo_change_to_immediate(mi_op_id(i, 1), 0);
    } else if ops.count != 1 return MI_NONE;
    return ms_fold_memory_operand_impl_mos(i, ops[0], mos, size, align, true);
}

// X86InstrInfo::foldMemoryOperandImpl(MF, MI, Ops, LoadMI, CopyMI)
ms_fold_memory_operand_impl_load :: (i: Mi, ops: [] s64, load: Mi) -> Mi {
    for k: ops if mi_op(i, k).sub_reg return MI_NONE;
    fi := ms_is_load_from_stack_slot(load);
    if fi != MS_NO_FI {
        if ms_is_non_foldable_partial_register_load(load, i) return MI_NONE;
        return ms_fold_memory_operand_impl_fi(i, ops, fi);
    }
    if !ms_opt_for_size() && ms_has_partial_reg_update_for_load_fold(mi_opc(i)) return MI_NONE;
    align: u64;
    lo := mi_opc(load);
    if mfn.instrs[load].mem_ops.count == 1 {
        m := *mfn.mem_operands[mfn.instrs[load].mem_ops[0]];
        al := m.base_align_log2;
        if m.offset != 0 { tz: u8 = 0; while tz < al && ((cast,no_check(u64) m.offset >> tz) & 1) == 0 tz += 1; al = tz; }
        align = (cast(u64) 1) << al;
    } else {
        // the constant-materializing pseudos (V_SET0, FsFLD0SD, ...) would become constant-pool loads: not ported
        return MI_NONE;
    }
    if ops.count == 2 && ops[0] == 0 && ops[1] == 1 {
        new_opc: u32;
        if mi_opc(i) == {
            case X86.TEST8rr; new_opc = X86.CMP8ri;
            case X86.TEST16rr; new_opc = X86.CMP16ri;
            case X86.TEST32rr; new_opc = X86.CMP32ri;
            case X86.TEST64rr; new_opc = X86.CMP64ri32;
            case; return MI_NONE;
        }
        mfn.instrs[i].opcode = new_opc;
        mo_change_to_immediate(mi_op_id(i, 1), 0);
    } else if ops.count != 1 return MI_NONE;
    if mi_op(load, 0).sub_reg != mi_op(i, ops[0]).sub_reg return MI_NONE;
    if lo == X86.MMX_SET0 || lo == X86.V_SET0 || lo == X86.V_SETALLONES || lo == X86.FsFLD0SH || lo == X86.FsFLD0SD ||
       lo == X86.FsFLD0SS || lo == X86.FsFLD0F128 return MI_NONE;
    if ms_is_non_foldable_partial_register_load(load, i) return MI_NONE;
    num_ops := cast(s64) mcid_num_operands(lo);
    mos: [X86_ADDR_NUM_OPERANDS] Mach_Operand;
    for k: 0..X86_ADDR_NUM_OPERANDS-1 mos[k] = mfn.operands[mi_op_id(load, num_ops - X86_ADDR_NUM_OPERANDS + k)];
    return ms_fold_memory_operand_impl_mos(i, ops[0], mos, 0, align, true);
}

// TargetInstrInfo::foldMemoryOperand(MI, Ops, LoadMI, CopyMI)
ms_fold_memory_operand_load :: (i: Mi, ops: [] s64, load: Mi) -> Mi {
    n := ms_fold_memory_operand_impl_load(i, ops, load);
    if n == MI_NONE return MI_NONE;
    if !mfn.instrs[i].mem_ops.count {
        for mfn.instrs[load].mem_ops array_add(*mfn.instrs[n].mem_ops, it);
    } else {
        for mfn.instrs[i].mem_ops array_add(*mfn.instrs[n].mem_ops, it);
        for mfn.instrs[load].mem_ops array_add(*mfn.instrs[n].mem_ops, it);
    }
    return n;
}

// TargetInstrInfo::optimizeLoadInstr(MI, MRI, FoldAsLoadDefReg, DefMI, CopyMI): the new instruction or MI_NONE
ms_optimize_load_instr :: (i: Mi, fold_reg: Mreg, def_mi: *Mi) -> Mi {
    def_mi.* = mri_get_vreg_def(fold_reg);
    saw_store := false;
    if !mi_is_safe_to_move(def_mi.*, *saw_store) return MI_NONE;
    ops: [..] s64; ops.allocator = temp;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || op.reg != fold_reg continue;
        if op.sub_reg || (op.flags & MO_DEF) return MI_NONE;
        array_add(*ops, k);
    }
    if !ops.count return MI_NONE;
    return ms_fold_memory_operand_load(i, ops, def_mi.*);
}

// ---------------------------------------------------------------- unfolding

// X86InstrInfo::getOpcodeAfterMemoryUnfold(Opc, UnfoldLoad = true, UnfoldStore = false): (reg opcode, load index)
ms_get_opcode_after_memory_unfold_load :: (opc: u32) -> u32, s64 {
    e := x86_lookup_unfold_table(opc);
    if !e || !(e.flags & TB_FOLDED_LOAD) return 0, -1;
    return cast(u32) e.dst_op, cast(s64) (e.flags & TB_INDEX_MASK);
}

// X86InstrInfo::unfoldMemoryOperand(MF, MI, Reg, UnfoldLoad = true, UnfoldStore = false, NewMIs): the two new
// (uninserted) instructions, load first
ms_unfold_memory_operand_load :: (i: Mi, reg: Mreg) -> bool, Mi, Mi {
    e := x86_lookup_unfold_table(mi_opc(i));
    if !e return false, MI_NONE, MI_NONE;
    opc := cast(u32) e.dst_op;
    index := cast(s64) (e.flags & TB_INDEX_MASK);
    folded_load := (e.flags & TB_FOLDED_LOAD) != 0;
    folded_store := (e.flags & TB_FOLDED_STORE) != 0;
    if !folded_load return false, MI_NONE, MI_NONE;
    rc := mcid_op_reg_class(opc, cast(u32) index, 1);
    if rc < 0 return false, MI_NONE, MI_NONE;
    // isUnalignedMem16Slow: false for x86-64 generic tuning
    addr: [..] Mach_Operand; addr.allocator = temp;
    before: [..] Mach_Operand; before.allocator = temp;
    after: [..] Mach_Operand; after.allocator = temp;
    imps: [..] Mach_Operand; imps.allocator = temp;
    for k: 0..mi_num_operands(i)-1 {
        o := mfn.operands[mi_op_id(i, k)];
        o.tied_to = 0;
        if k >= index && k < index + X86_ADDR_NUM_OPERANDS array_add(*addr, o);
        else if o.kind == .REGISTER && (o.flags & MO_IMPLICIT) array_add(*imps, o);
        else if k < index array_add(*before, o);
        else if k > index array_add(*after, o);
    }
    // the load (extractLoadMMOs: the load memory operands; store+load ones become plain loads)
    load_mmos: [..] u32; load_mmos.allocator = temp;
    for mfn.instrs[i].mem_ops {
        m := mfn.mem_operands[it];
        if !(m.flags & MMO_LOAD) continue;
        if !(m.flags & MMO_STORE) array_add(*load_mmos, it);
        else { m.flags &= ~MMO_STORE; array_add(*load_mmos, cast(u32) mfn.mem_operands.count); array_add(*mfn.mem_operands, m); }
    }
    spill := cast(u64) x86_rc_spill_size(cast(u32) rc);
    want := max(spill, 16);
    aligned := false;
    if load_mmos.count {
        m := *mfn.mem_operands[load_mmos[0]];
        al := m.base_align_log2;
        if m.offset != 0 { tz: u8 = 0; while tz < al && ((cast,no_check(u64) m.offset >> tz) & 1) == 0 tz += 1; al = tz; }
        aligned = ((cast(u64) 1) << al) >= want;
    }
    lopc := ra_load_store_reg_opcode(reg, cast(u32) rc, aligned, true);
    load := isel_create_mi(lopc);
    mi_add_reg(load, reg, MO_DEF);
    for addr mi_add_operand(load, it);
    for load_mmos array_add(*mfn.instrs[load].mem_ops, it);
    // the data instruction (no implicit operands from the description; MI's own implicit ones are re-added)
    data := mi_create(opc, mfn.instrs[i].debug_loc);
    if folded_store mi_add_reg(data, reg, MO_DEF);
    for before mi_add_operand(data, it);
    mi_add_reg(data, reg);
    for after mi_add_operand(data, it);
    for imps {
        f := it.flags & (MO_DEF | MO_KILL | MO_DEAD | MO_UNDEF);
        mi_add_reg(data, it.reg, f | MO_IMPLICIT);
    }
    d := mi_opc(data);
    if d == X86.CMP64ri32 || d == X86.CMP32ri || d == X86.CMP16ri || d == X86.CMP8ri {
        if mi_op(data, 1).kind == .IMMEDIATE && mi_op(data, 1).imm == 0 {
            new_opc: u32;
            if d == {
                case X86.CMP64ri32; new_opc = X86.TEST64rr; case X86.CMP32ri; new_opc = X86.TEST32rr;
                case X86.CMP16ri; new_opc = X86.TEST16rr; case X86.CMP8ri; new_opc = X86.TEST8rr;
            }
            mfn.instrs[data].opcode = new_opc;
            o := mi_op(data, 1);
            o.kind = .REGISTER; o.reg = mi_op(data, 0).reg; o.flags = 0; o.imm = 0;
        }
    }
    return true, load, data;
}
