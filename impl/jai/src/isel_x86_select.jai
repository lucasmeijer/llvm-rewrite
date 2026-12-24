// X86DAGToDAGISel::Select (the custom selection cases before the matcher table) and
// Pre/PostprocessISelDAG. Ported from llvm/lib/Target/X86/X86ISelDAGToDAG.cpp (LLVM 23.1.5).
// Ported: the -O0-relevant cases (BITCAST of vectors, SMUL/UMUL with overflow, [SU]MUL_LOHI, [SU]DIVREM,
// x87 FCMP without CMOV, SETCC_CARRY, SBB 0,0, POP_FROM_X87_REG). The remaining cases are optimizations
// that only produce better code (matchBitExtract, tryShiftAmountMod, shrinkAndImmediate, tryShrinkShlLogicImm,
// foldLoadStoreIntoMemOperand needs load folding which is off at -O0) and are skipped:
// the matcher table selects those nodes correctly. Vector/AVX-512/AMX/intrinsic cases stop with "unsupported".

isel_has_sse_unaligned_mem :: (st: *Isel_State) -> bool { return xs_has(st.sub.st, X86F_FeatureSSEUnalignedMem); }
// X86Subtarget::canUseCMOV: hasCMOV() || hasSSE1() || is64Bit()
isel_can_use_cmov :: (st: *Isel_State) -> bool { return st_canUseCMOV(st.sub.st); }
isel_has_sbb_dep_breaking :: (st: *Isel_State) -> bool { return xs_has(st.sub.st, X86F_TuningSBBDepBreaking); }

isel_copy_from_reg :: (st: *Isel_State, chain: SDValue, at: u32, reg: u32, vt: MVT, glue: SDValue) -> SDValue {
    st.dag.cur_order = st.dag.n_order[at];
    return sd_get_copy_from_reg(st.dag, chain, reg, vt, glue);
}

isel_copy_to_reg :: (st: *Isel_State, chain: SDValue, at: u32, reg: u32, v: SDValue, glue: SDValue) -> SDValue {
    return isel_get_copy_to_reg_glued(st.dag, chain, at, reg, v, glue);
}

isel_machine :: (st: *Isel_State, opc: u32, at: u32, vts: [] MVT, ops: [] SDValue) -> u32 {
    return isel_get_machine_node(st.dag, opc, at, isel_get_vt_list(st.dag, vts), ops);
}

// SelectionDAG::getTargetExtractSubreg
isel_get_target_extract_subreg :: (st: *Isel_State, sr_idx: u32, at: u32, vt: MVT, operand: SDValue) -> SDValue {
    idx := isel_get_signed_target_constant(st.dag, sr_idx, at, .i32);
    return SDValue.{isel_machine(st, X86.EXTRACT_SUBREG, at, .[vt], .[operand, idx]), 0};
}

// orderRegForMul: put the operand that already lives in LoReg first
isel_order_reg_for_mul :: (st: *Isel_State, n0: *SDValue, n1: *SDValue, lo_reg: u32) {
    get_phys_reg :: (dag: *Sel_Dag, v: SDValue) -> u32 {
        if isel_opcode(dag, v.node) != ISD.CopyFromReg return 0;
        reg := sd_reg(dag, isel_operand(dag, v.node, 1).node);
        if isel_is_virtual_reg(reg) return mri_live_in_phys_reg(reg);
        return reg;
    }
    if get_phys_reg(st.dag, n1.*) == lo_reg && get_phys_reg(st.dag, n0.*) != lo_reg {
        t := n0.*; n0.* = n1.*; n1.* = t;
    }
}

// MachineRegisterInfo::getLiveInPhysReg
mri_live_in_phys_reg :: (virt: u32) -> u32 {
    for mfn.live_ins if it.virt == virt return it.phys;
    return 0;
}

// getSBBZero: "sbb %r, %r" materializing 0 or -1 from the carry flag (MOV32r0 as the undef-free input)
isel_get_sbb_zero :: (st: *Isel_State, n: u32) -> SDValue {
    dag := st.dag;
    vt := isel_node_vt(dag, n, 0);
    // Create zero.
    vts := isel_get_vt_list(dag, .[MVT.i32, MVT.i32]);
    zero := SDValue.{isel_get_machine_node(dag, X86.MOV32r0, n, vts, .[]), 0};
    if vt == .i64 {
        zero = SDValue.{isel_machine(st, X86.SUBREG_TO_REG, n, .[MVT.i64], .[zero, isel_get_signed_target_constant(dag, X86.sub_32bit, n, .i32)]), 0};
    }
    // Copy flags to the EFLAGS register and glue it to next node.
    eflags := isel_copy_to_reg(st, isel_entry_node(dag), n, X86.EFLAGS, isel_operand(dag, n, isel_num_operands(dag, n) - 1), ISEL_NULL_SDV);
    // Create a 64-bit instruction if the result is 64-bits otherwise use the 32-bit version.
    opc := cast(u32) (ifx vt == .i64 then X86.SBB64rr else X86.SBB32rr);
    sbb_vt := ifx vt == .i64 then MVT.i64 else MVT.i32;
    return SDValue.{isel_machine(st, opc, n, .[sbb_vt, MVT.i32], .[zero, zero, eflags, SDValue.{eflags.node, 1}]), 0};
}

x86_isel_select :: (st: *Isel_State, node: u32) {
    dag := st.dag;
    nvt := isel_node_vt(dag, node, 0);
    opcode := isel_opcode(dag, node);
    if isel_is_machine_opcode(opcode) {
        isel_set_node_id(dag, node, -1);
        return;   // Already selected.
    }
    if opcode == {
      case ISD.INTRINSIC_W_CHAIN; #through; case ISD.INTRINSIC_VOID;
        // The custom cases are x86 target intrinsics (encodekey, AMX tiles, monitor, clzero): not supported.
        isel_fatal("unsupported: X86 target intrinsics in instruction selection");

      case ISD.BITCAST;
        // Just drop all 128/256/512-bit bitcasts.
        if mvt_is_vector(nvt) && (mvt_size_in_bits(nvt) == 128 || mvt_size_in_bits(nvt) == 256 || mvt_size_in_bits(nvt) == 512) || nvt == .f128 {
            isel_replace_uses(st, SDValue.{node, 0}, isel_operand(dag, node, 0));
            isel_remove_dead_node(dag, node);
            return;
        }

      case ISD.SRL; #through; case ISD.SRA; #through; case ISD.SHL;
        // matchBitExtract (SRL) needs BMI/BMI2: not ported, it returns false without them
        if x86_try_shift_amount_mod(st, node) return;

      case X86ISD.VPTERNLOG;
        isel_fatal("unsupported: vector X86 nodes in instruction selection");
      case X86ISD.ANDNP;
        // tryVPTERNLOG needs AVX-512 (VLX for 128-bit): without it the table selects PANDN
        if st_hasAVX512(st.sub.st) isel_fatal("unsupported: tryVPTERNLOG (AVX-512)");

      case ISD.AND; #through; case ISD.OR; #through; case ISD.XOR; #through; case ISD.ADD; #through; case ISD.SUB;
        // AND: tryVPTESTM (AVX-512 masks), matchBEXTRFromAndImm and matchBitExtract need AVX-512/TBM/BMI/BMI2:
        // not ported, they return false without them. OR/XOR: tryMatchBitSelect and tryVPTERNLOG need AVX-512.
        // ADD: matchBitExtract needs BMI/BMI2.
        if opcode == ISD.AND || opcode == ISD.OR || opcode == ISD.XOR {
            if opcode == ISD.AND && x86_shrink_and_immediate(st, node) return;
            if x86_try_shrink_shl_logic_imm(st, node) return;
            if st_hasAVX512(st.sub.st) && mvt_is_vector(nvt) isel_fatal("unsupported: tryVPTERNLOG (AVX-512)");
        }
        if x86_select_imm_for_size(st, node, opcode, nvt) return;

      case X86ISD.SMUL; #through; case X86ISD.UMUL;
        if opcode == X86ISD.SMUL && nvt != .i8 { /* handled by the table (IMUL) */ }
        else { isel_select_mul_with_overflow(st, node, opcode, nvt); return; }

      case ISD.SMUL_LOHI; #through; case ISD.UMUL_LOHI;
        isel_select_mul_lohi(st, node, opcode, nvt);
        return;

      case ISD.SDIVREM; #through; case ISD.UDIVREM;
        isel_select_divrem(st, node, opcode, nvt);
        return;

      case X86ISD.FCMP; #through; case X86ISD.STRICT_FCMP; #through; case X86ISD.STRICT_FCMPS;
        if !isel_can_use_cmov(st) isel_fatal("unsupported: x87 compares without CMOV");

      case X86ISD.SETCC_CARRY;
        vt := nvt;
        result: SDValue;
        if isel_has_sbb_dep_breaking(st) {
            eflags := isel_copy_to_reg(st, isel_entry_node(dag), node, X86.EFLAGS, isel_operand(dag, node, 1), ISEL_NULL_SDV);
            opc := cast(u32) (ifx vt == .i64 then X86.SETB_C64r else X86.SETB_C32r);
            set_vt := ifx vt == .i64 then MVT.i64 else MVT.i32;
            result = SDValue.{isel_machine(st, opc, node, .[set_vt], .[eflags, SDValue.{eflags.node, 1}]), 0};
        } else {
            result = isel_get_sbb_zero(st, node);
        }
        // For less than 32-bits we need to extract from the 32-bit node.
        if vt == .i8 || vt == .i16 {
            sub_index := cast(u32) (ifx vt == .i16 then X86.sub_16bit else X86.sub_8bit);
            result = isel_get_target_extract_subreg(st, sub_index, node, vt, result);
        }
        isel_replace_uses(st, SDValue.{node, 0}, result);
        isel_remove_dead_node(dag, node);
        return;

      case X86ISD.SBB;
        op0 := isel_operand(dag, node, 0).node;
        op1 := isel_operand(dag, node, 1).node;
        if isel_is_constant(dag, op0) && isel_constant_zext(dag, op0) == 0 && isel_is_constant(dag, op1) && isel_constant_zext(dag, op1) == 0 {
            result := isel_get_sbb_zero(st, node);
            // Replace the flag use.
            isel_replace_uses(st, SDValue.{node, 1}, SDValue.{result.node, 1});
            // Replace the result use.
            if isel_has_any_use_of_value(dag, node, 0) {
                // For less than 32-bits we need to extract from the 32-bit node.
                if nvt == .i8 || nvt == .i16 {
                    sub_index := cast(u32) (ifx nvt == .i16 then X86.sub_16bit else X86.sub_8bit);
                    result = isel_get_target_extract_subreg(st, sub_index, node, nvt, result);
                }
                isel_replace_uses(st, SDValue.{node, 0}, result);
            }
            isel_remove_dead_node(dag, node);
            return;
        }

      case ISD.PREALLOCATED_SETUP; #through; case ISD.PREALLOCATED_ARG;
        isel_fatal("unsupported: preallocated calls");

      case X86ISD.CMP;
        if st.opt_level != 0 && isel_x86_select_cmp_as_test(st, node) return;

      case ISD.STORE;
        if x86_fold_load_store_into_mem_operand(st, node) return;

    }
    isel_select_code_common(st, node, X86_MATCHER_TABLE, X86_MATCHER_OPERAND_LISTS);
}

// X86ISD::SMUL (i8) / X86ISD::UMUL: MUL/IMUL with the low half in AL/AX/EAX/RAX (load folding is off at -O0)
isel_select_mul_with_overflow :: (st: *Isel_State, node: u32, opcode: u32, nvt: MVT) {
    dag := st.dag;
    n0 := isel_operand(dag, node, 0);
    n1 := isel_operand(dag, node, 1);
    lo_reg, ropc: u32;
    if nvt == {
        case .i8;  lo_reg = X86.AL;  ropc = cast(u32) (ifx opcode == X86ISD.SMUL then X86.IMUL8r else X86.MUL8r);
        case .i16; lo_reg = X86.AX;  ropc = X86.MUL16r;
        case .i32; lo_reg = X86.EAX; ropc = X86.MUL32r;
        case .i64; lo_reg = X86.RAX; ropc = X86.MUL64r;
        case; isel_fatal("Unsupported VT!");
    }
    // tryFoldLoad is never profitable at -O0.
    isel_order_reg_for_mul(st, *n0, *n1, lo_reg);
    in_glue := isel_copy_to_reg(st, isel_entry_node(dag), node, lo_reg, n0, ISEL_NULL_SDV);
    in_glue.res = 1;
    cnode: u32;
    if nvt == .i8 cnode = isel_machine(st, ropc, node, .[nvt, MVT.i32], .[n1, in_glue]);
    else cnode = isel_machine(st, ropc, node, .[nvt, nvt, MVT.i32], .[n1, in_glue]);
    isel_replace_uses(st, SDValue.{node, 0}, SDValue.{cnode, 0});
    isel_replace_uses(st, SDValue.{node, 1}, SDValue.{cnode, ifx nvt == .i8 then cast(u32) 1 else 2});
    isel_remove_dead_node(dag, node);
}

// ISD::SMUL_LOHI / UMUL_LOHI (MULX needs BMI2, not used: no BMI2 in the default x86-64 target)
isel_select_mul_lohi :: (st: *Isel_State, node: u32, opcode: u32, nvt: MVT) {
    dag := st.dag;
    n0 := isel_operand(dag, node, 0);
    n1 := isel_operand(dag, node, 1);
    is_signed := opcode == ISD.SMUL_LOHI;
    if !is_signed && xs_has(st.sub.st, X86F_FeatureBMI2) isel_fatal("unsupported: MULX (BMI2) selection");
    opc, lo_reg, hi_reg: u32;
    if nvt == {
        case .i32; opc = cast(u32) (ifx is_signed then X86.IMUL32r else X86.MUL32r); lo_reg = X86.EAX; hi_reg = X86.EDX;
        case .i64; opc = cast(u32) (ifx is_signed then X86.IMUL64r else X86.MUL64r); lo_reg = X86.RAX; hi_reg = X86.RDX;
        case; isel_fatal("Unsupported VT!");
    }
    isel_order_reg_for_mul(st, *n0, *n1, lo_reg);
    in_glue := isel_copy_to_reg(st, isel_entry_node(dag), node, lo_reg, n0, ISEL_NULL_SDV);
    in_glue.res = 1;
    cnode := isel_machine(st, opc, node, .[MVT.Glue], .[n1, in_glue]);
    in_glue = SDValue.{cnode, 0};
    // Copy the low half of the result, if it is needed.
    if isel_has_any_use_of_value(dag, node, 0) {
        res_lo := isel_copy_from_reg(st, isel_entry_node(dag), node, lo_reg, nvt, in_glue);
        in_glue = SDValue.{res_lo.node, 2};
        isel_replace_uses(st, SDValue.{node, 0}, res_lo);
    }
    // Copy the high half of the result, if it is needed.
    if isel_has_any_use_of_value(dag, node, 1) {
        res_hi := isel_copy_from_reg(st, isel_entry_node(dag), node, hi_reg, nvt, in_glue);
        in_glue = SDValue.{res_hi.node, 2};
        isel_replace_uses(st, SDValue.{node, 1}, res_hi);
    }
    isel_remove_dead_node(dag, node);
}

// ISD::SDIVREM / UDIVREM: (I)DIV with the dividend in AX / DX:AX / EDX:EAX / RDX:RAX
isel_select_divrem :: (st: *Isel_State, node: u32, opcode: u32, nvt: MVT) {
    dag := st.dag;
    n0 := isel_operand(dag, node, 0);
    n1 := isel_operand(dag, node, 1);
    is_signed := opcode == ISD.SDIVREM;
    ropc: u32;
    if !is_signed {
        if nvt == {
            case .i8;  ropc = X86.DIV8r;
            case .i16; ropc = X86.DIV16r;
            case .i32; ropc = X86.DIV32r;
            case .i64; ropc = X86.DIV64r;
            case; isel_fatal("Unsupported VT!");
        }
    } else {
        if nvt == {
            case .i8;  ropc = X86.IDIV8r;
            case .i16; ropc = X86.IDIV16r;
            case .i32; ropc = X86.IDIV32r;
            case .i64; ropc = X86.IDIV64r;
            case; isel_fatal("Unsupported VT!");
        }
    }
    lo_reg, hi_reg, clr_reg, sext_opcode: u32;
    if nvt == {
        case .i8;  lo_reg = X86.AL;  clr_reg = X86.AH; hi_reg = X86.AH; sext_opcode = 0;   // Not used.
        case .i16; lo_reg = X86.AX;  hi_reg = X86.DX; clr_reg = X86.DX; sext_opcode = X86.CWD;
        case .i32; lo_reg = X86.EAX; clr_reg = X86.EDX; hi_reg = X86.EDX; sext_opcode = X86.CDQ;
        case .i64; lo_reg = X86.RAX; clr_reg = X86.RDX; hi_reg = X86.RDX; sext_opcode = X86.CQO;
    }
    sign_bit_is_zero := sd_sign_bit_is_zero(dag, n0);
    in_glue: SDValue;
    // Special case for div8, just use a move with zero extension to AX to clear the upper 8 bits (AH).
    if nvt == .i8 {
        // Special case for div8, just use a move with zero extension to AX to clear the upper 8 bits (AH).
        opc := cast(u32) (ifx is_signed && !sign_bit_is_zero then X86.MOVSX16rr8 else X86.MOVZX16rr8);
        move := isel_machine(st, opc, node, .[MVT.i16], .[n0]);
        chain := isel_entry_node(dag);
        chain = isel_copy_to_reg(st, chain, node, X86.AX, SDValue.{move, 0}, ISEL_NULL_SDV);
        in_glue = SDValue.{chain.node, 1};
    } else {
        in_glue = isel_copy_to_reg(st, isel_entry_node(dag), node, lo_reg, n0, ISEL_NULL_SDV);
        in_glue.res = 1;
        if is_signed && !sign_bit_is_zero {
            // Sign extend the low part into the high part.
            in_glue = SDValue.{isel_machine(st, sext_opcode, node, .[MVT.Glue], .[in_glue]), 0};
        } else {
            // Zero out the high part, effectively zero extending the input.
            clr_node := SDValue.{isel_machine(st, X86.MOV32r0, node, .[MVT.i32, MVT.i32], .[]), 0};
            if nvt == {
                case .i16;
                    clr_node = SDValue.{isel_machine(st, X86.EXTRACT_SUBREG, node, .[MVT.i16], .[clr_node, isel_get_signed_target_constant(dag, X86.sub_16bit, node, .i32)]), 0};
                case .i32;
                case .i64;
                    clr_node = SDValue.{isel_machine(st, X86.SUBREG_TO_REG, node, .[MVT.i64], .[clr_node, isel_get_signed_target_constant(dag, X86.sub_32bit, node, .i32)]), 0};
            }
            in_glue = isel_copy_to_reg(st, isel_entry_node(dag), node, clr_reg, clr_node, in_glue);
            in_glue.res = 1;
        }
    }
    in_glue = SDValue.{isel_machine(st, ropc, node, .[MVT.Glue], .[n1, in_glue]), 0};

    // Prevent use of AH in a REX instruction by explicitly copying it to an ABCD_L register.
    // The current assumption of the register allocator is that isel won't generate explicit references to the
    // GR8_ABCD_H registers. If the allocator and/or the backend get enhanced to be more robust in that regard,
    // this can be, and should be, removed.
    if hi_reg == X86.AH && isel_has_any_use_of_value(dag, node, 1) {
        ah_copy := isel_get_register(dag, X86.AH, .i8);
        ah_ext_opcode := cast(u32) (ifx is_signed then X86.MOVSX32rr8_NOREX else X86.MOVZX32rr8_NOREX);
        rnode := isel_machine(st, ah_ext_opcode, node, .[MVT.i32, MVT.Glue], .[ah_copy, in_glue]);
        result := SDValue.{rnode, 0};
        in_glue = SDValue.{rnode, 1};
        result = isel_get_target_extract_subreg(st, X86.sub_8bit, node, .i8, result);
        isel_replace_uses(st, SDValue.{node, 1}, result);
    }
    // Copy the division (low) result, if it is needed.
    if isel_has_any_use_of_value(dag, node, 0) {
        result := isel_copy_from_reg(st, isel_entry_node(dag), node, lo_reg, nvt, in_glue);
        in_glue = SDValue.{result.node, 2};
        isel_replace_uses(st, SDValue.{node, 0}, result);
    }
    // Copy the remainder (high) result, if it is needed.
    if isel_has_any_use_of_value(dag, node, 1) {
        result := isel_copy_from_reg(st, isel_entry_node(dag), node, hi_reg, nvt, in_glue);
        in_glue = SDValue.{result.node, 2};
        isel_replace_uses(st, SDValue.{node, 1}, result);
    }
    isel_remove_dead_node(dag, node);
}

// moveBelowOrigChain: replace the original chain operand of the call with the load's chain operand and move the
// load below the call's chain operand.
x86_move_below_orig_chain :: (dag: *Sel_Dag, load: SDValue, call: SDValue, orig_chain: SDValue) {
    ops: [..] SDValue; ops.allocator = temp;
    chain := sd_op(dag, orig_chain.node, 0);
    if chain.node == load.node {
        array_add(*ops, sd_op(dag, load.node, 0));
    } else {
        assert(sd_vopc(dag, chain) == ISD.TokenFactor, "Unexpected chain operand");
        for i: 0..cast(s64) sd_nops(dag, chain.node) - 1 {
            c := sd_op(dag, chain.node, cast(u32) i);
            array_add(*ops, ifx c.node == load.node then sd_op(dag, load.node, 0) else c);
        }
        saved := dag.cur_order; dag.cur_order = dag.n_order[load.node];
        new_chain := sd_get_node_vts(dag, ISD.TokenFactor, sd_get_vt_list(dag, .Other), ops);
        dag.cur_order = saved;
        ops.count = 0;
        array_add(*ops, new_chain);
    }
    for i: 1..cast(s64) sd_nops(dag, orig_chain.node) - 1 array_add(*ops, sd_op(dag, orig_chain.node, cast(u32) i));
    sd_update_node_operands(dag, orig_chain.node, ops);
    lops: [3] SDValue;
    lops[0] = sd_op(dag, call.node, 0); lops[1] = sd_op(dag, load.node, 1); lops[2] = sd_op(dag, load.node, 2);
    sd_update_node_operands(dag, load.node, lops);
    ops.count = 0;
    array_add(*ops, SDValue.{load.node, 1});
    for i: 1..cast(s64) sd_nops(dag, call.node) - 1 array_add(*ops, sd_op(dag, call.node, cast(u32) i));
    sd_update_node_operands(dag, call.node, ops);
}

// isCalleeLoad: the call address is a load that can be moved below CALLSEQ_START and the chains leading up to the
// call (`chain` becomes the CALLSEQ_START). A tail call has no callseq node between the call chain and the load.
x86_is_callee_load :: (dag: *Sel_Dag, callee: SDValue, chain_io: *SDValue, has_call_seq: bool) -> bool {
    // After moveBelowOrigChain the load sits between the call and the chain: it must be folded, or there is a cycle.
    chain := chain_io.*;
    if callee.node == chain.node || !sd_value_has_one_use(dag, callee) return false;
    ld := callee.node;
    if dag.n_opc[ld] != ISD.LOAD || !xl_mmo_is_simple(dag, ld) || sd_indexed_mode(dag, ld) != ISD.UNINDEXED ||
       sd_load_ext_type(dag, ld) != ISD.NON_EXTLOAD
        return false;
    // If the load's outgoing chain has more than one use, we can't (currently) move the load.
    if !sd_value_has_one_use(dag, .{ld, 1}) return false;
    // Now let's find the callseq_start.
    while has_call_seq && sd_vopc(dag, chain) != ISD.CALLSEQ_START {
        if !sd_value_has_one_use(dag, chain) return false;
        chain = sd_op(dag, chain.node, 0);
    }
    chain_io.* = chain;
    while true {
        if sd_nops(dag, chain.node) == 0 return false;
        // It's not safe to move the callee (a load) across e.g. a store.
        o := sd_vopc(dag, chain);
        if o != ISD.CALLSEQ_START && o != ISD.CopyToReg && o != ISD.LOAD return false;
        op0 := sd_op(dag, chain.node, 0);
        if op0.node == ld return true;
        if sd_vopc(dag, op0) == ISD.TokenFactor && sd_value_has_one_use(dag, .{op0.node, 0}) &&
           isel_is_operand_of(dag, .{ld, 1}, op0.node) && sd_value_has_one_use(dag, .{ld, 1})
            return true;
        // Look past CopyToRegs. We only walk one path, so the chain mustn't branch.
        if sd_vopc(dag, op0) == ISD.CopyToReg && sd_value_has_one_use(dag, .{op0.node, 0}) {
            chain = op0;
            chain_io.* = chain;
            continue;
        }
        return false;
    }
    return false;
}

// X86DAGToDAGISel::checkTCRetEnoughRegs: there are enough volatile registers to load the callee address.
x86_check_tcret_enough_regs :: (st: *Isel_State, n: u32) -> bool {
    dag := st.dag;
    if !st_is64Bit(st.sub.st) isel_fatal("unsupported: 32-bit tail calls through a loaded callee");
    tc_rc: u32 = ifx x86pp_isCallingConvWin64(st.sub, st.sub.calling_conv) then cast(u32) X86.GR64_TCW64RegClassID else X86.GR64_TCRegClassID;
    // Can't use RSP or RIP for the load in general.
    avail := x86_rc_num_regs(tc_rc) - 2;
    // The load's base and index need up to two registers.
    load_gprs: u32 = 2;
    // X86tcret args: (*chain, ptr, imm, regs..., glue)
    arg_gprs: u32 = 0;
    for i: 3..cast(s64) sd_nops(dag, n) - 1 {
        r := sd_op(dag, n, cast(u32) i);
        if dag.n_opc[r.node] != ISD.Register continue;
        reg := sd_reg(dag, r.node);
        // isGeneralPurposeRegister: the GeneralPurposeRegisters category (GR64, GR32, GR16, GR8)
        if !x86_reg_is_physical(reg) continue;
        if !x86_rc_contains(X86.GR64RegClassID, reg) && !x86_rc_contains(X86.GR32RegClassID, reg) &&
           !x86_rc_contains(X86.GR16RegClassID, reg) && !x86_rc_contains(X86.GR8RegClassID, reg)
            continue;
        arg_gprs += 1;
        if arg_gprs + load_gprs > avail return false;
    }
    return true;
}

// X86DAGToDAGISel::PreprocessISelDAG. Not ported: the CET ENDBR-immediate split (cf-protection-branch) and the
// AVX/AVX-512 vector rewrites (they stop with an error).
x86_isel_preprocess_dag :: (st: *Isel_State) {
    dag := st.dag;
    made_change := false;
    defer if made_change sd_remove_dead_nodes(dag);
    for n: sd_all_nodes(dag) {
        o := isel_opcode(dag, n);
        // (LLVM visits dead nodes too; their rewrites are removed again by RemoveDeadNodes. The use-less root, a
        // TC_RETURN, must be visited.)
        if isel_use_empty(dag, n) && o != X86ISD.TC_RETURN continue;
        vt := isel_node_vt(dag, n, 0);
        // If this is a target specific AND node with no flag usages, turn it back into ISD::AND to enable test
        // instruction matching.
        if o == X86ISD.AND && !isel_has_any_use_of_value(dag, n, 1) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n];
            res := sd_get_node(dag, ISD.AND, vt, isel_operand(dag, n, 0), isel_operand(dag, n, 1));
            dag.cur_order = saved;
            sd_replace_all_uses_with(dag, .{n, 0}, res);
            made_change = true;
            continue;
        }
        // Convert vector increment or decrement to sub/add with an all-ones constant (materialized by pcmpeq):
        // add X, <1, 1...> --> sub X, <-1, -1...>; sub X, <1, 1...> --> add X, <-1, -1...>
        // (mayPreventLoadFold needs AVX: never here)
        if (o == ISD.ADD || o == ISD.SUB) && mvt_is_vector(vt) {
            op0 := isel_operand(dag, n, 0);
            p0 := op0; while sd_vopc(dag, p0) == ISD.BITCAST p0 = sd_op(dag, p0.node, 0);
            if !xl_is_build_vector_of_constants(dag, p0) && xl_is_constant_splat_one(dag, isel_operand(dag, n, 1)) {
                saved := dag.cur_order; dag.cur_order = dag.n_order[n];
                nelts := cast(u32) (mvt_size_in_bits(vt) / 32);
                all_ones := sd_get_all_ones_constant(dag, mvt_get_vector_vt(.i32, nelts));
                all_ones = sd_get_bitcast(dag, vt, all_ones);
                new_opc: u32 = ifx o == ISD.ADD then cast(u32) ISD.SUB else ISD.ADD;
                res := sd_get_node(dag, new_opc, vt, op0, all_ones);
                dag.cur_order = saved;
                sd_replace_all_uses_with(dag, .{n, 0}, res);
                made_change = true;
                continue;
            }
        }
        if mvt_is_vector(vt) {
            // ISD::LOAD: the "XMM load of the lower bits of a YMM/ZMM load" rewrite needs 256/512-bit loads (AVX)
            if o == ISD.LOAD && !st_hasAVX(st.sub.st) continue;
            if o == ISD.FP_TO_SINT || o == ISD.FP_TO_UINT {
                // vector fp_to_s/uint -> X86ISD::CVTTP2SI / CVTTP2UI (one set of patterns)
                nopc: u32 = ifx o == ISD.FP_TO_SINT then cast(u32) X86ISD.CVTTP2SI else X86ISD.CVTTP2UI;
                saved := dag.cur_order; dag.cur_order = dag.n_order[n];
                r := sd_get_node(dag, nopc, vt, sd_op(dag, n, 0));
                dag.cur_order = saved;
                sd_replace_all_uses_with(dag, .{n, 0}, r);
                made_change = true;
                continue;
            }
            if o == ISD.FP_ROUND || o == ISD.FP_TO_SINT || o == ISD.FP_TO_UINT || o == ISD.SHL || o == ISD.SRA ||
               o == ISD.SRL || o == ISD.ANY_EXTEND || o == ISD.VSELECT || o == X86ISD.VBROADCAST ||
               o == X86ISD.VBROADCAST_LOAD
                isel_fatal(tprint("unsupported: vector PreprocessISelDAG rewrites (%)", isd_node_name(o)));
            // LOAD: a 128/256-bit load sharing its address with a wider load becomes an EXTRACT_SUBVECTOR of it;
            // wider loads only exist with AVX, so 128-bit loads are left alone here.
            if o == ISD.LOAD && mvt_size_in_bits(vt) > 128 isel_fatal("unsupported: vector PreprocessISelDAG rewrites (wide loads)");
        }
        if o == X86ISD.FAND || o == X86ISD.FOR || o == X86ISD.FXOR || o == X86ISD.FANDN {
            // Widen scalar fp logic ops to vector to reduce isel patterns (integer vector ops with SSE2).
            if mvt_is_vector(vt) || vt == .f128 continue;
            if !st_hasSSE2(st.sub.st) isel_fatal("unsupported: FP logic ops without SSE2");
            vec_vt := ifx vt == .f64 then MVT.v2f64 else ifx vt == .f32 then MVT.v4f32 else MVT.v8f16;
            int_vt := ifx vt == .f64 then MVT.v2i64 else ifx vt == .f32 then MVT.v4i32 else MVT.v8i16;
            saved := dag.cur_order; dag.cur_order = dag.n_order[n];
            op0 := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vec_vt, isel_operand(dag, n, 0));
            op1 := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vec_vt, isel_operand(dag, n, 1));
            op0 = sd_get_bitcast(dag, int_vt, op0);
            op1 = sd_get_bitcast(dag, int_vt, op1);
            iopc: u32;
            if o == X86ISD.FANDN iopc = X86ISD.ANDNP;
            else if o == X86ISD.FAND iopc = ISD.AND;
            else if o == X86ISD.FOR iopc = ISD.OR;
            else iopc = ISD.XOR;
            res := sd_get_node(dag, iopc, int_vt, op0, op1);
            res = sd_get_bitcast(dag, vec_vt, res);
            res = sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, res, sd_get_int_ptr_constant(dag, 0));
            dag.cur_order = saved;
            sd_replace_all_uses_with(dag, SDValue.{n, 0}, res);
            made_change = true;
            continue;
        }
        if o == ISD.FCEIL || o == ISD.FFLOOR || o == ISD.FTRUNC || o == ISD.FROUNDEVEN || o == ISD.FNEARBYINT || o == ISD.FRINT
            isel_fatal("unsupported: FP rounding nodes in PreprocessISelDAG");
        if st.opt_level != 0 &&
           // Only do this when the target can fold the load into the call or jmp.
           !x86pp_useIndirectThunkCalls(st.sub) &&
           ((o == X86ISD.CALL && !x86pp_slowTwoMemOps(st.sub) && !x86pp_slowIndirectCall(st.sub)) ||
            (o == X86ISD.TC_RETURN && (st_is64Bit(st.sub.st) || !st.sub.position_independent))) {
            // Also try moving the call address load from outside callseq_start to just before the call to allow it
            // to be folded.
            has_call_seq := o == X86ISD.CALL;
            chain := sd_op(dag, n, 0);
            load := sd_op(dag, n, 1);
            if !x86_is_callee_load(dag, load, *chain, has_call_seq) continue;
            if o == X86ISD.TC_RETURN && !x86_check_tcret_enough_regs(st, n) continue;
            x86_move_below_orig_chain(dag, load, SDValue.{n, 0}, chain);
            made_change = true;
            continue;
        }
        if o == ISD.STRICT_FP_ROUND || o == ISD.STRICT_FP_EXTEND {
            src_vt := isel_value_type(dag, isel_operand(dag, n, 1));
            if src_vt == .f80 || vt == .f80 isel_fatal("unsupported: x87 STRICT_FP_ROUND/STRICT_FP_EXTEND (PreprocessISelDAG)");
        }
        if o == ISD.FP_ROUND || o == ISD.FP_EXTEND {
            // FP stack <-> SSE conversions (and FP stack truncations) go through a stack temporary
            src_vt := isel_value_type(dag, isel_operand(dag, n, 0));
            dst_vt := vt;
            if mvt_is_vector(src_vt) || mvt_is_vector(dst_vt) continue;
            sub := st.sub.st;
            src_sse := xl_is_scalar_fp_in_sse_reg(sub, src_vt);
            dst_sse := xl_is_scalar_fp_in_sse_reg(sub, dst_vt);
            if src_sse && dst_sse continue;
            if !src_sse && !dst_sse {
                if o == ISD.FP_EXTEND continue;   // an FPStack extension is a noop
                if sd_const_zext(dag, isel_operand(dag, n, 1).node) != 0 continue;   // value-preserving truncation
            }
            mem_vt := ifx o == ISD.FP_ROUND then dst_vt else src_vt;
            saved := dag.cur_order; dag.cur_order = dag.n_order[n];
            tmp := xl_create_stack_temporary(dag, mem_vt);
            fi := sd_frame_index(dag, tmp.node);
            store := sd_get_trunc_store(dag, isel_entry_node(dag), isel_operand(dag, n, 0), tmp, mem_vt, xl_mmo_fixed_stack(dag, fi, 0, mem_vt, true));
            result := sd_get_ext_load(dag, ISD.EXTLOAD, dst_vt, store, tmp, mem_vt, xl_mmo_fixed_stack(dag, fi, 0, mem_vt, false));
            dag.cur_order = saved;
            sd_replace_all_uses_with(dag, SDValue.{n, 0}, result);
            made_change = true;
        }
    }
}

// PostprocessISelDAG: peepholes (tryOptimizeRem8Extend, AND/TEST and mask register folds) that are only run
// when optimizing; at -O0 it does nothing.
// X86DAGToDAGISel::PostprocessISelDAG: tryOptimizeRem8Extend and the AND + TEST -> TEST folds (the AVX-512 mask
// (KORTEST) and VEX-move (SUBREG_TO_REG) peepholes: not ported, no AVX here).
x86_isel_postprocess_dag :: (st: *Isel_State) {
    // Skip peepholes at -O0.
    if st.opt_level == 0 return;
    dag := st.dag;
    made_change := false;
    pos := ISEL_NO_NODE;   // allnodes_end
    while true {
        n := ifx pos == ISEL_NO_NODE then dag.last else isel_all_nodes_prev(dag, pos);
        if n == ISEL_NO_NODE break;
        pos = n;
        // Skip dead nodes and any non-machine opcodes.
        if isel_use_empty(dag, n) || !isel_is_machine_node(dag, n) continue;
        if x86_try_optimize_rem8_extend(st, n) { made_change = true; continue; }
        opc := isel_machine_opc(dag, n);
        if opc == X86.TEST8rr || opc == X86.TEST16rr || opc == X86.TEST32rr || opc == X86.TEST64rr {
            // ANDrr/rm + TESTrr -> TESTrr/TESTmr
            op0 := isel_operand(dag, n, 0);
            if op0 != isel_operand(dag, n, 1) || !sd_has_n_uses_of_value(dag, op0.node, 2, op0.res) || !isel_is_machine_node(dag, op0.node) continue;
            ando := isel_machine_opc(dag, op0.node);
            if ando == X86.AND8rr || ando == X86.AND16rr || ando == X86.AND32rr || ando == X86.AND64rr {
                if isel_has_any_use_of_value(dag, op0.node, 1) continue;
                ops: [..] SDValue; ops.allocator = temp;
                for i: 0..cast(s64) isel_num_operands(dag, n) - 1 array_add(*ops, isel_operand(dag, n, cast(u32) i));
                ops[0] = isel_operand(dag, op0.node, 0);
                ops[1] = isel_operand(dag, op0.node, 1);
                dag.cur_order = dag.n_order[n];
                test := sd_get_machine_node(dag, opc, sd_get_vt_list(dag, .i32), ops);
                isel_rauw_node(dag, n, test);
                made_change = true;
                continue;
            }
            new_opc: u32 = 0;
            if ando == {
                case X86.AND8rm; new_opc = X86.TEST8mr;
                case X86.AND16rm; new_opc = X86.TEST16mr;
                case X86.AND32rm; new_opc = X86.TEST32mr;
                case X86.AND64rm; new_opc = X86.TEST64mr;
            }
            if new_opc == 0 continue;
            if isel_has_any_use_of_value(dag, op0.node, 1) continue;
            a := op0.node;
            // Need to swap the memory and register operand.
            ops: [7] SDValue;
            ops[0] = isel_operand(dag, a, 1); ops[1] = isel_operand(dag, a, 2); ops[2] = isel_operand(dag, a, 3);
            ops[3] = isel_operand(dag, a, 4); ops[4] = isel_operand(dag, a, 5); ops[5] = isel_operand(dag, a, 0);
            ops[6] = isel_operand(dag, a, 6);   // Chain of memory load
            dag.cur_order = dag.n_order[n];
            test := sd_get_machine_node(dag, new_opc, sd_get_vt_list(dag, .i32, .Other), ops);
            mmos: [..] u32; mmos.allocator = temp;
            for k: 0..cast(s64) dag.n_nmmo[a] - 1 array_add(*mmos, dag.memref_pool[dag.n_mmo[a] + cast(u32) k]);
            sd_set_node_mem_refs(dag, test, mmos);
            isel_rauw_value(dag, .{a, 2}, .{test, 1});
            isel_rauw_value(dag, .{n, 0}, .{test, 0});
            made_change = true;
            continue;
        }
    }
    if made_change sd_remove_dead_nodes(dag);
}

// X86DAGToDAGISel::tryOptimizeRem8Extend: a movzx/movsx of the low byte of a MOVZX32rr8_NOREX / MOVSX32rr8_NOREX
// (the 8-bit divide's remainder extension) reuses that extend
x86_try_optimize_rem8_extend :: (st: *Isel_State, n: u32) -> bool {
    dag := st.dag;
    opc := isel_machine_opc(dag, n);
    if opc != X86.MOVZX32rr8 && opc != X86.MOVSX32rr8 && opc != X86.MOVSX64rr8 return false;
    n0 := isel_operand(dag, n, 0);
    // We need to be extracting the lower bit of an extend.
    if !isel_is_machine_node(dag, n0.node) || isel_machine_opc(dag, n0.node) != X86.EXTRACT_SUBREG return false;
    idx := isel_operand(dag, n0.node, 1);
    if !sd_is_constant(dag, idx) || dag.n_aux[idx.node] != X86.sub_8bit return false;
    // We're looking for either a movsx or movzx to match the original opcode.
    expected: u32 = ifx opc == X86.MOVZX32rr8 then cast(u32) X86.MOVZX32rr8_NOREX else X86.MOVSX32rr8_NOREX;
    n00 := isel_operand(dag, n0.node, 0);
    if !isel_is_machine_node(dag, n00.node) || isel_machine_opc(dag, n00.node) != expected return false;
    if opc == X86.MOVSX64rr8 {
        // If we had a sign extend from 8 to 64 bits. We still need to go from 32 to 64.
        dag.cur_order = dag.n_order[n];
        ops: [1] SDValue; ops[0] = n00;
        ext := sd_get_machine_node(dag, X86.MOVSX64rr32, sd_get_vt_list(dag, .i64), ops);
        isel_rauw_node(dag, n, ext);
    } else {
        // Ok we can drop this extend and just use the original extend.
        isel_rauw_node(dag, n, n00.node);
    }
    return true;
}

// ISD::isBuildVectorOfConstantSDNodes
xl_is_build_vector_of_constants :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR return false;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        o := sd_vopc(dag, sd_op(dag, v.node, cast(u32) i));
        if o != ISD.Constant && o != ISD.UNDEF && o != ISD.POISON return false;
    }
    return true;
}

// X86::isConstantSplat(V, SplatVal) with SplatVal == 1: a BUILD_VECTOR (through bitcasts of the same element
// width) whose elements are all the constant 1
xl_is_constant_splat_one :: (dag: *Sel_Dag, v_in: SDValue) -> bool {
    v := v_in;
    ebits := mvt_size_in_bits(mvt_vector_element_type(sd_vt(dag, v_in)));
    while sd_vopc(dag, v) == ISD.BITCAST v = sd_op(dag, v.node, 0);
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR || mvt_size_in_bits(mvt_vector_element_type(sd_vt(dag, v))) != ebits return false;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        e := sd_op(dag, v.node, cast(u32) i);
        if sd_vopc(dag, e) != ISD.Constant || (dag.n_aux[e.node] & xl_mask(ebits)) != 1 return false;
    }
    return true;
}

// X86DAGToDAGISel::hasNoSignFlagUses
isel_x86_has_no_sign_flag_uses :: (st: *Isel_State, flags: SDValue) -> bool {
    dag := st.dag;
    u := dag.n_first_use[flags.node];
    while u != SD_NULL_NODE {
        defer u = dag.uses[u].next;
        if dag.uses[u].res != flags.res continue;
        user := dag.uses[u].user;
        if isel_opcode(dag, user) != ISD.CopyToReg || isel_register_of(dag, isel_operand(dag, user, 1).node) != X86.EFLAGS return false;
        fu := dag.n_first_use[user];
        while fu != SD_NULL_NODE {
            defer fu = dag.uses[fu].next;
            if dag.uses[fu].res != 1 continue;
            fuser := dag.uses[fu].user;
            if !isel_is_machine_node(dag, fuser) return false;
            cc := isel_x86_cond_from_node(dag, fuser);
            if cc == X86.COND_A || cc == X86.COND_AE || cc == X86.COND_B || cc == X86.COND_BE || cc == X86.COND_E ||
               cc == X86.COND_NE || cc == X86.COND_O || cc == X86.COND_NO || cc == X86.COND_P || cc == X86.COND_NP continue;
            return false;
        }
    }
    return true;
}

// Select's X86ISD::CMP case: (X86cmp (and $op, $imm), 0) with a smaller TEST encoding (register forms; the BEXTR,
// shifted-mask SHR/SHL forms and the folded-load TESTmi form go to the matcher table instead)
isel_x86_select_cmp_as_test :: (st: *Isel_State, node: u32) -> bool {
    dag := st.dag;
    n0 := isel_operand(dag, node, 0);
    n1 := isel_operand(dag, node, 1);
    // Optimizations for TEST compares.
    if !isel_is_constant(dag, n1.node) || isel_constant_zext(dag, n1.node) != 0 return false;
    cmp_vt := isel_value_type(dag, n0);
    // (matchBEXTRFromAndImm with BMI/TBM is not ported: leave those compares to the matcher table)
    if xs_has(st.sub.st, X86F_FeatureBMI) || xs_has(st.sub.st, X86F_FeatureTBM) return false;
    // We can peek through truncates, but we need to be careful below.
    if isel_opcode(dag, n0.node) == ISD.TRUNCATE && sd_has_one_use(dag, n0.node) n0 = isel_operand(dag, n0.node, 0);
    if isel_opcode(dag, n0.node) != ISD.AND || !sd_has_one_use(dag, n0.node) || isel_value_type(dag, n0) == .i8 return false;
    mask_c := isel_operand(dag, n0.node, 1);
    if !isel_is_constant(dag, mask_c.node) return false;
    // We may have looked through a truncate so mask off any bits that shouldn't be part of the compare.
    mask := isel_constant_zext(dag, mask_c.node) & kb_mask(cast(u32) mvt_size_in_bits(cmp_vt));
    reg := isel_operand(dag, n0.node, 0);
    // Check if we can replace AND+IMM{32,64} with a shift. This is possible for masks like 0xFF000000 or
    // 0x00FFFFFF and if we care only about the zero flag.
    is_int32 :: (m: u64) -> bool { return m <= 0x7FFF_FFFF || m >= 0xFFFF_FFFF_8000_0000; }
    if cmp_vt == .i64 && !(mask <= 0x7F || mask >= 0xFFFF_FFFF_FFFF_FF80) && x86_is_shifted_mask_64(mask) && isel_x86_only_uses_zero_flag(st, .{node, 0}) {
        shift_opc: u32 = 0; shift_amt: u32; sub_idx: u32 = 0; sub_vt: MVT; test_opc: u32;
        lz := cast(u32) x86_clz64(mask);
        tz := cast(u32) x86_ctz64(mask);
        // With leading/trailing zeros, the transform is profitable if we can eliminate a movabsq or shrink a
        // 32-bit immediate to 8-bit without incurring any extra register moves.
        saves_bytes := !is_int32(mask) || sd_has_one_use(dag, reg.node);
        if lz == 0 && saves_bytes {
            shift_opc = X86.SHR64ri; shift_amt = tz; test_opc = X86.TEST64rr;
        } else if tz == 0 && saves_bytes {
            shift_opc = X86.SHL64ri; shift_amt = lz; test_opc = X86.TEST64rr;
        } else if sd_has_one_use(dag, mask_c.node) && !is_int32(mask) {
            pop := 64 - lz - tz;
            if pop == 8       { shift_opc = X86.SHR64ri; shift_amt = tz; sub_idx = X86.sub_8bit;  sub_vt = .i8;  test_opc = X86.TEST8rr; }
            else if pop == 16 { shift_opc = X86.SHR64ri; shift_amt = tz; sub_idx = X86.sub_16bit; sub_vt = .i16; test_opc = X86.TEST16rr; }
            else if pop == 32 { shift_opc = X86.SHR64ri; shift_amt = tz; sub_idx = X86.sub_32bit; sub_vt = .i32; test_opc = X86.TEST32rr; }
        }
        if shift_opc != 0 {
            shift_c := isel_get_signed_target_constant(dag, shift_amt, node, .i64);
            shift := SDValue.{isel_machine(st, shift_opc, node, .[MVT.i64, MVT.i32], .[reg, shift_c]), 0};
            if sub_idx != 0 shift = isel_get_target_extract_subreg(st, sub_idx, node, sub_vt, shift);
            test := isel_machine(st, test_opc, node, .[MVT.i32], .[shift, shift]);
            isel_replace_uses(st, .{node, 0}, .{test, 0});
            isel_remove_dead_node(dag, node);
            return true;
        }
    }
    opt_for_min_size := fn_has_fn_attr(mfn.ir_func, .MinSize);
    vt: MVT; sub_reg, ropc, mopc: u32;
    if mask <= 0xFF && ((mask & 0x80) == 0 || cmp_vt == .i8 || isel_x86_has_no_sign_flag_uses(st, .{node, 0})) {
        // For example, convert "testl %eax, $8" to "testb %al, $8"
        vt = .i8; sub_reg = X86.sub_8bit; ropc = X86.TEST8ri; mopc = X86.TEST8mi;
    } else if opt_for_min_size && mask <= 0xFFFF &&
              ((mask & 0x8000) == 0 || cmp_vt == .i16 || isel_x86_has_no_sign_flag_uses(st, .{node, 0})) {
        // For example, "testl %eax, $32776" to "testw %ax, $32776" (only for min size).
        vt = .i16; sub_reg = X86.sub_16bit; ropc = X86.TEST16ri; mopc = X86.TEST16mi;
    } else if mask <= 0xFFFF_FFFF && isel_value_type(dag, n0) != .i16 &&
              (((mask & 0x8000_0000) == 0 && (cmp_vt != .i16 || (mask & 0x8000) == 0)) || cmp_vt == .i32 ||
               isel_x86_has_no_sign_flag_uses(st, .{node, 0})) {
        // For example, "testq %rax, $268468232" to "testl %eax, $268468232".
        vt = .i32; sub_reg = X86.sub_32bit; ropc = X86.TEST32ri; mopc = X86.TEST32mi;
    } else return false;
    imm := isel_get_signed_target_constant(dag, cast,no_check(s64) mask, node, vt);
    // Emit a testl or testw.
    new_node: u32;
    am: [5] Isel_Recorded;
    if x86_try_fold_load(st, node, n0.node, reg, am) {
        ld := reg.node;
        if !xl_mmo_is_simple(dag, ld) {
            num_vol_bits := mvt_size_in_bits(isel_node_vt(dag, ld, 0));
            if (mopc == X86.TEST8mi && num_vol_bits != 8) || (mopc == X86.TEST16mi && num_vol_bits != 16) ||
               (mopc == X86.TEST32mi && num_vol_bits != 32)
                return false;
        }
        new_node = isel_machine(st, mopc, node, .[MVT.i32, MVT.Other], .[am[0].v, am[1].v, am[2].v, am[3].v, am[4].v, imm, sd_op(dag, ld, 0)]);
        // Update the chain.
        isel_replace_uses(st, .{ld, 1}, .{new_node, 1});
        // Record the mem-refs
        mmos: [1] u32; mmos[0] = dag.n_mmo[ld];
        sd_set_node_mem_refs(dag, new_node, mmos);
    } else {
        // Extract the subregister if necessary.
        if isel_value_type(dag, n0) != vt reg = isel_get_target_extract_subreg(st, sub_reg, node, vt, reg);
        new_node = isel_machine(st, ropc, node, .[MVT.i32], .[reg, imm]);
    }
    // Replace CMP with TEST.
    isel_replace_node(st, node, new_node);
    return true;
}

// isShiftedMask_64: a non-empty contiguous run of ones
x86_is_shifted_mask_64 :: (v: u64) -> bool {
    if v == 0 return false;
    t := v | (v - 1);   // fill trailing zeros
    return ((t + 1) & t) == 0;
}

x86_clz64 :: (v: u64) -> s32 { n: s32 = 0; while n < 64 && (v & ((cast(u64) 1) << cast(u64) (63 - n))) == 0 n += 1; return n; }
x86_ctz64 :: (v: u64) -> s32 { n: s32 = 0; while n < 64 && (v & ((cast(u64) 1) << cast(u64) n)) == 0 n += 1; return n; }

// X86DAGToDAGISel::tryShiftAmountMod: shifting by X+/-/^N with N == 0 mod Size shifts by X; (Size*N-1) -/^ X becomes
// a NOT; N-X becomes a NEG. The new amount gets an explicit (and Size-1) mask that the patterns remove.
x86_try_shift_amount_mod :: (st: *Isel_State, n: u32) -> bool {
    dag := st.dag;
    vt := isel_node_vt(dag, n, 0);
    // Only handle scalar shifts.
    if mvt_is_vector(vt) return false;
    // Narrower shifts only mask to 5 bits in hardware.
    size: u64 = ifx vt == .i64 then cast(u64) 64 else 32;
    orig_shift_amt := sd_op(dag, n, 1);
    shift_amt := orig_shift_amt;
    dag.cur_order = dag.n_order[n];
    // Skip over a truncate of the shift amount.
    if sd_vopc(dag, shift_amt) == ISD.TRUNCATE shift_amt = sd_op(dag, shift_amt.node, 0);
    new_shift_amt: SDValue;
    so := sd_vopc(dag, shift_amt);
    if so != ISD.ADD && so != ISD.SUB && so != ISD.XOR return false;
    add0 := sd_op(dag, shift_amt.node, 0);
    add1 := sd_op(dag, shift_amt.node, 1);
    add0c := sd_is_constant(dag, add0);
    add1c := sd_is_constant(dag, add1);
    // APInt urem on the constant (wider than 64 bits never reaches here: the amount is a legal scalar)
    add0v := ifx add0c then sd_const_zext(dag, add0.node) else 0;
    add1v := ifx add1c then sd_const_zext(dag, add1.node) else 0;
    if add1c && add1v % size == 0 {
        // If we are shifting by X+/-/^N where N == 0 mod Size, then just shift by X to avoid the ADD/SUB/XOR.
        new_shift_amt = add0;
    } else if so != ISD.ADD && sd_value_has_one_use(dag, shift_amt) &&
              ((add0c && add0v % size == size - 1) || (add1c && add1v % size == size - 1)) {
        // A NOT on just the lower bits with (Size*N-1) -/^ X: replace it with a NOT.
        assert(!add0c || !add1c);
        // We can only do N-X, not X-N
        if so == ISD.SUB && !add0c return false;
        op_vt := sd_vt(dag, shift_amt);
        all_ones := sd_get_all_ones_constant(dag, op_vt);
        new_shift_amt = sd_get_node(dag, ISD.XOR, op_vt, ifx !add0c then add0 else add1, all_ones);
        isel_insert_dag_node(st, orig_shift_amt, all_ones);
        isel_insert_dag_node(st, orig_shift_amt, new_shift_amt);
    } else if so == ISD.SUB && add0c && add0v != 0 {
        // Shifting by N-X where N == 0 mod Size: shift by -X to generate a NEG instead of a SUB of a constant.
        sub_vt := sd_vt(dag, shift_amt);
        x: SDValue;
        if add0v % size == 0 {
            x = add1;
        } else if sd_value_has_one_use(dag, shift_amt) && size == 64 && add0v % 32 == 0 {
            // We have a 64-bit shift by (n*32-x), turn it into -(x+n*32).
            if sd_vopc(dag, add1) == ISD.TRUNCATE {
                add1 = sd_op(dag, add1.node, 0);
                sub_vt = sd_vt(dag, add1);
            }
            if sd_vt(dag, add0) != sub_vt {
                add0 = sd_get_zext_or_trunc(dag, add0, sub_vt);
                isel_insert_dag_node(st, orig_shift_amt, add0);
            }
            x = sd_get_node(dag, ISD.ADD, sub_vt, add1, add0);
            isel_insert_dag_node(st, orig_shift_amt, x);
        } else {
            return false;
        }
        // Insert a negate op.
        zero := sd_get_constant(dag, 0, sub_vt);
        neg := sd_get_node(dag, ISD.SUB, sub_vt, zero, x);
        new_shift_amt = neg;
        // Insert these operands into a valid topological order so they can get selected independently.
        isel_insert_dag_node(st, orig_shift_amt, zero);
        isel_insert_dag_node(st, orig_shift_amt, neg);
    } else {
        return false;
    }
    if sd_vt(dag, new_shift_amt) != .i8 {
        // Need to truncate the shift amount.
        new_shift_amt = sd_get_node(dag, ISD.TRUNCATE, .i8, new_shift_amt);
        isel_insert_dag_node(st, orig_shift_amt, new_shift_amt);
    }
    // Insert a new mask to keep the shift amount legal. This should be removed by isel patterns.
    new_shift_amt = sd_get_node(dag, ISD.AND, .i8, new_shift_amt, sd_get_constant(dag, size - 1, .i8));
    isel_insert_dag_node(st, orig_shift_amt, new_shift_amt);
    ops: [2] SDValue;
    ops[0] = sd_op(dag, n, 0); ops[1] = new_shift_amt;
    updated := sd_update_node_operands(dag, n, ops);
    if updated != n {
        // An existing node: replace ourselves with it and wait for it to be selected after its other users.
        isel_replace_node(st, n, updated);
        return true;
    }
    // If the original shift amount is now dead, delete it so that we don't run it through isel.
    if sd_use_empty(dag, orig_shift_amt.node) isel_remove_dead_node(dag, orig_shift_amt.node);
    // Defer to normal isel to get load folding and legacy vs BMI2 selection.
    isel_select_code_common(st, n, X86_MATCHER_TABLE, X86_MATCHER_OPERAND_LISTS);
    return true;
}

// X86DAGToDAGISel::tryShrinkShlLogicImm: (x << C1) op C2 -> (x op (C2>>C1)) << C1 when C2>>C1 has a smaller encoding
x86_try_shrink_shl_logic_imm :: (st: *Isel_State, n: u32) -> bool {
    dag := st.dag;
    nvt := isel_node_vt(dag, n, 0);
    opcode := dag.n_opc[n];
    shift := sd_op(dag, n, 0);
    n1 := sd_op(dag, n, 1);
    if !sd_is_constant(dag, n1) return false;
    val := sd_const_sext(dag, n1.node);
    // If we have an any_extend feeding the AND, look through it to see if there is a shift behind it. But only if
    // the AND doesn't use the extended bits.
    found_any_extend := false;
    if sd_vopc(dag, shift) == ISD.ANY_EXTEND && sd_value_has_one_use(dag, shift) &&
       sd_vt(dag, sd_op(dag, shift.node, 0)) == .i32 && ((cast,no_check(u64) val) >> 32) == 0 {
        found_any_extend = true;
        shift = sd_op(dag, shift.node, 0);
    }
    if sd_vopc(dag, shift) != ISD.SHL || !sd_value_has_one_use(dag, shift) return false;
    // i8 is unshrinkable, i16 should be promoted to i32.
    if nvt != .i32 && nvt != .i64 return false;
    shl_cst := sd_op(dag, shift.node, 1);
    if !sd_is_constant(dag, shl_cst) return false;
    sh_amt := sd_const_zext(dag, shl_cst.node);
    // Make sure that we don't change the operation by removing bits. This only matters for OR and XOR.
    removed_bits_mask := ((cast(u64) 1) << sh_amt) - 1;
    if opcode != ISD.AND && ((cast,no_check(u64) val) & removed_bits_mask) != 0 return false;
    is_int8 :: (v: s64) -> bool { return v >= -128 && v <= 127; }
    is_int32 :: (v: s64) -> bool { return v >= -0x8000_0000 && v <= 0x7FFF_FFFF; }
    is_uint32 :: (v: s64) -> bool { return ((cast,no_check(u64) v) >> 32) == 0; }
    // Check the minimum bitwidth for the new constant.
    shifted_val: s64;
    can_shrink := false;
    while true {
        if opcode == ISD.AND {
            // AND32ri is the same as AND64ri32 with zext imm. Try this before sign extended immediates below.
            shifted_val = cast,no_check(s64) ((cast,no_check(u64) val) >> sh_amt);
            if nvt == .i64 && !is_uint32(val) && is_uint32(shifted_val) { can_shrink = true; break; }
            // Also swap order when the AND can become MOVZX.
            if shifted_val == 0xFF || shifted_val == 0xFFFF { can_shrink = true; break; }
        }
        shifted_val = val >> sh_amt;
        if (!is_int8(val) && is_int8(shifted_val)) || (!is_int32(val) && is_int32(shifted_val)) { can_shrink = true; break; }
        if opcode != ISD.AND {
            // MOV32ri+OR64r/XOR64r is cheaper than MOV64ri64+OR64rr/XOR64rr
            shifted_val = cast,no_check(s64) ((cast,no_check(u64) val) >> sh_amt);
            if nvt == .i64 && !is_uint32(val) && is_uint32(shifted_val) { can_shrink = true; break; }
        }
        break;
    }
    if !can_shrink return false;
    // But, its possible the original immediate allowed an AND to become MOVZX.
    if opcode == ISD.AND {
        // Find the smallest zext this could possibly be.
        cval := sd_const_zext(dag, n1.node);
        active := 64 - count_leading_zeroes_u64(cval);   // getActiveBits
        zext_width: u32 = 8;
        while zext_width < active zext_width *= 2;
        nbits := cast(u32) mvt_size_in_bits(nvt);
        needed_mask := isel_low_mask(zext_width) & isel_low_mask(nbits);
        needed_mask &= ~cval;
        if sd_masked_value_is_zero(dag, sd_op(dag, n, 0), needed_mask) return false;
    }
    dag.cur_order = dag.n_order[n];
    x := sd_op(dag, shift.node, 0);
    if found_any_extend {
        new_x := sd_get_node(dag, ISD.ANY_EXTEND, nvt, x);
        isel_insert_dag_node(st, .{n, 0}, new_x);
        x = new_x;
    }
    new_cst := sd_get_signed_constant(dag, shifted_val, nvt);
    isel_insert_dag_node(st, .{n, 0}, new_cst);
    new_bin_op := sd_get_node(dag, opcode, nvt, x, new_cst);
    isel_insert_dag_node(st, .{n, 0}, new_bin_op);
    new_shl := sd_get_node(dag, ISD.SHL, nvt, new_bin_op, sd_op(dag, shift.node, 1));
    isel_replace_node(st, n, new_shl.node);
    isel_select_code_common(st, new_shl.node, X86_MATCHER_TABLE, X86_MATCHER_OPERAND_LISTS);
    return true;
}

// X86DAGToDAGISel::shrinkAndImmediate: when the top bits of the variable operand are known zero, set them in the
// mask too if the resulting negative constant has a smaller encoding
x86_shrink_and_immediate :: (st: *Isel_State, and: u32) -> bool {
    dag := st.dag;
    // i8 is unshrinkable, i16 should be promoted to i32, and vector ops don't have immediate operands.
    vt := isel_node_vt(dag, and, 0);
    if vt != .i32 && vt != .i64 return false;
    and1 := sd_op(dag, and, 1);
    if !sd_is_constant(dag, and1) return false;
    // Bail out if the mask constant is already negative. If the upper 32 bits of a 64 bit mask are all zeros, the
    // 32-bit and patterns apply, so check if the lower 32 bits are negative too.
    width: u32 = cast(u32) mvt_size_in_bits(vt);
    mask_val := sd_const_zext(dag, and1.node);
    mask_lz := ifx mask_val == 0 then width else width - (64 - cast(u32) count_leading_zeroes_u64(mask_val));
    if mask_lz == 0 || (vt == .i64 && mask_lz == 32) return false;
    // Don't extend into the upper 32 bits of a 64 bit mask.
    mwidth := width;
    if vt == .i64 && mask_lz >= 32 {
        mask_lz -= 32;
        mask_val &= 0xFFFF_FFFF;
        mwidth = 32;
    }
    and0 := sd_op(dag, and, 0);
    high_zeros := isel_low_mask(mwidth) & ~isel_low_mask(mwidth - mask_lz);
    neg_mask_val := mask_val | high_zeros;
    // If a negative constant would not allow a smaller encoding, there's no need to continue.
    sig_bits :: (v: u64, w: u32) -> u32 {
        // APInt::getSignificantBits: BitWidth - getNumSignBits() + 1
        sv := (cast,no_check(s64) (v << (64 - w))) >> (64 - w);
        x := cast,no_check(u64) (ifx sv < 0 then ~sv else sv);
        return (64 - cast(u32) count_leading_zeroes_u64(x)) + 1;
    }
    min_width := sig_bits(neg_mask_val, mwidth);
    if min_width > 32 || (min_width > 8 && sig_bits(mask_val, mwidth) <= 32) return false;
    // (Extending the masks back to 64 bits is a no-op on the u64 values.)
    // The variable operand must be all zeros in the top bits to allow using the new, negative constant as the mask.
    known0 := sd_compute_known_bits(dag, and0);
    full := isel_low_mask(width);
    if known0.bits == 0 return false;
    if ((known0.zero | known0.one) & full) == full return false;   // Known0.isConstant()
    if (high_zeros & ~known0.zero) != 0 return false;
    // Check if the mask is -1. In that case, this is an unnecessary instruction that escaped earlier analysis.
    if neg_mask_val == full {
        isel_replace_node(st, and, and0.node);
        return true;
    }
    // A negative mask allows a smaller encoding. Create a new 'and' node.
    dag.cur_order = dag.n_order[and];
    new_mask := sd_get_constant(dag, neg_mask_val, vt);
    isel_insert_dag_node(st, .{and, 0}, new_mask);
    new_and := sd_get_node(dag, ISD.AND, vt, and0, new_mask);
    isel_replace_node(st, and, new_and.node);
    isel_select_code_common(st, new_and.node, X86_MATCHER_TABLE, X86_MATCHER_OPERAND_LISTS);
    return true;
}

// isFusableLoadOpStorePattern: the chain ending in the store is suitable for the {load; op; store} to modify
// transformation. Returns the load and the new input chain.
x86_is_fusable_load_op_store_pattern :: (st: *Isel_State, store: u32, stored_val: SDValue, load_op_no: u32) -> bool, u32, SDValue {
    dag := st.dag;
    // Is the stored value result 0 of the operation?
    if stored_val.res != 0 return false, 0, ISEL_NULL_SDV;
    // Are there other uses of the operation other than the store?
    if !sd_has_n_uses_of_value(dag, stored_val.node, 1, 0) return false, 0, ISEL_NULL_SDV;
    // Is the store non-extending and non-indexed?
    if sd_is_trunc_store(dag, store) || sd_indexed_mode(dag, store) != ISD.UNINDEXED || isel_mem_is_non_temporal(dag, store)
        return false, 0, ISEL_NULL_SDV;
    load := sd_op(dag, stored_val.node, load_op_no);
    // Is the stored value a non-extending and non-indexed load?
    ld := load.node;
    if dag.n_opc[ld] != ISD.LOAD || sd_load_ext_type(dag, ld) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, ld) != ISD.UNINDEXED
        return false, 0, ISEL_NULL_SDV;
    // Is store the only read of the loaded value?
    if !sd_value_has_one_use(dag, load) return false, ld, ISEL_NULL_SDV;
    // Is the address of the store the same as the load?
    if sd_op(dag, ld, 1) != sd_op(dag, store, 2) || sd_op(dag, ld, 2) != sd_op(dag, store, 3) return false, ld, ISEL_NULL_SDV;
    found_load := false;
    chain_ops: [..] SDValue; chain_ops.allocator = temp;
    loop_worklist: [..] u32; loop_worklist.allocator = temp;
    visited: Table(u32, bool); visited.allocator = temp;
    MAX :: 1024;
    // Gather X elements in ChainOps.
    chain := sd_op(dag, store, 0);
    if chain == SDValue.{ld, 1} {
        found_load = true;
        array_add(*chain_ops, sd_op(dag, ld, 0));
    } else if sd_vopc(dag, chain) == ISD.TokenFactor {
        for i: 0..cast(s64) sd_nops(dag, chain.node) - 1 {
            op := sd_op(dag, chain.node, cast(u32) i);
            if op == SDValue.{ld, 1} {
                found_load = true;
                // Drop Load, but keep its chain. No cycle check necessary.
                array_add(*chain_ops, sd_op(dag, ld, 0));
                continue;
            }
            array_add(*loop_worklist, op.node);
            array_add(*chain_ops, op);
        }
    }
    if !found_load return false, ld, ISEL_NULL_SDV;
    // Worklist is currently Xn. Add Yn to worklist.
    for i: 0..cast(s64) sd_nops(dag, stored_val.node) - 1 {
        op := sd_op(dag, stored_val.node, cast(u32) i);
        if op.node != ld array_add(*loop_worklist, op.node);
    }
    // Check (a) if Load is a predecessor to Xn + Yn
    if isel_has_predecessor_helper(dag, ld, *visited, *loop_worklist, MAX, true) return false, ld, ISEL_NULL_SDV;
    dag.cur_order = dag.n_order[chain.node];
    input_chain := sd_get_node_vts(dag, ISD.TokenFactor, sd_get_vt_list(dag, .Other), chain_ops);
    return true, ld, input_chain;
}

// X86DAGToDAGISel::foldLoadStoreIntoMemOperand: a chain of {load; op; store} of the same value becomes an op through
// memory when the op's EFLAGS are used (the tablegen memory patterns cannot transfer the flags).
x86_fold_load_store_into_mem_operand :: (st: *Isel_State, node: u32) -> bool {
    dag := st.dag;
    store := node;
    stored_val := sd_op(dag, store, 1);
    opc := sd_vopc(dag, stored_val);
    // Before we try to select anything, make sure this is memory operand size and opcode we can handle.
    mem_vt := isel_mem_vt(dag, store);
    if mem_vt != .i64 && mem_vt != .i32 && mem_vt != .i16 && mem_vt != .i8 return false;
    is_commutable := false;
    is_negate := false;
    if opc == {
      case X86ISD.SUB;
        a := sd_op(dag, stored_val.node, 0);
        is_negate = sd_is_constant(dag, a) && sd_const_zext(dag, a.node) == 0;
      case X86ISD.SBB;
      case X86ISD.ADD; #through; case X86ISD.ADC; #through; case X86ISD.AND; #through; case X86ISD.OR; #through; case X86ISD.XOR;
        is_commutable = true;
      case;
        return false;
    }
    load_op_no: u32 = ifx is_negate then cast(u32) 1 else 0;
    ok, load, input_chain := x86_is_fusable_load_op_store_pattern(st, store, stored_val, load_op_no);
    if !ok {
        if !is_commutable return false;
        // This operation is commutable, try the other operand.
        load_op_no = 1;
        ok, load, input_chain = x86_is_fusable_load_op_store_pattern(st, store, stored_val, load_op_no);
        if !ok return false;
    }
    am: [5] Isel_Recorded;
    if !x86_select_addr(st, load, sd_op(dag, load, 1), am, 0) return false;
    base := am[0].v; scale := am[1].v; index := am[2].v; disp := am[3].v; segment := am[4].v;
    select_opcode :: (vt: MVT, o64: u32, o32: u32, o16: u32, o8: u32) -> u32 {
        if vt == .i64 return o64;
        if vt == .i32 return o32;
        if vt == .i16 return o16;
        return o8;
    }
    result: u32;
    done := false;
    if opc == X86ISD.SUB && is_negate {
        // Handle negate.
        new_opc := select_opcode(mem_vt, X86.NEG64m, X86.NEG32m, X86.NEG16m, X86.NEG8m);
        result = isel_machine(st, new_opc, node, .[MVT.i32, MVT.Other], .[base, scale, index, disp, segment, input_chain]);
        done = true;
    }
    if !done && (opc == X86ISD.SUB || opc == X86ISD.ADD) {
        // Try to match inc/dec.
        if !x86pp_slowIncDec(st.sub) || st.sub.opt_for_size {
            op1 := sd_op(dag, stored_val.node, 1);
            is_one := sd_is_constant(dag, op1) && sd_const_zext(dag, op1.node) == 1;
            is_neg_one := sd_is_constant(dag, op1) && sd_const_sext(dag, op1.node) == -1;
            // ADD/SUB with 1/-1 and carry flag isn't used can use inc/dec.
            if (is_one || is_neg_one) && isel_x86_has_no_carry_flag_uses(st, .{stored_val.node, 1}) {
                new_opc: u32;
                if (opc == X86ISD.ADD) == is_one new_opc = select_opcode(mem_vt, X86.INC64m, X86.INC32m, X86.INC16m, X86.INC8m);
                else new_opc = select_opcode(mem_vt, X86.DEC64m, X86.DEC32m, X86.DEC16m, X86.DEC8m);
                result = isel_machine(st, new_opc, node, .[MVT.i32, MVT.Other], .[base, scale, index, disp, segment, input_chain]);
                done = true;
            }
        }
    }
    if !done {
        select_reg_opcode :: (o: u32, vt: MVT) -> u32 {
            if o == {
              case X86ISD.ADD; return select_opcode(vt, X86.ADD64mr, X86.ADD32mr, X86.ADD16mr, X86.ADD8mr);
              case X86ISD.ADC; return select_opcode(vt, X86.ADC64mr, X86.ADC32mr, X86.ADC16mr, X86.ADC8mr);
              case X86ISD.SUB; return select_opcode(vt, X86.SUB64mr, X86.SUB32mr, X86.SUB16mr, X86.SUB8mr);
              case X86ISD.SBB; return select_opcode(vt, X86.SBB64mr, X86.SBB32mr, X86.SBB16mr, X86.SBB8mr);
              case X86ISD.AND; return select_opcode(vt, X86.AND64mr, X86.AND32mr, X86.AND16mr, X86.AND8mr);
              case X86ISD.OR;  return select_opcode(vt, X86.OR64mr, X86.OR32mr, X86.OR16mr, X86.OR8mr);
              case X86ISD.XOR; return select_opcode(vt, X86.XOR64mr, X86.XOR32mr, X86.XOR16mr, X86.XOR8mr);
            }
            isel_fatal("Invalid opcode!");
            return 0;
        }
        select_imm_opcode :: (o: u32, vt: MVT) -> u32 {
            if o == {
              case X86ISD.ADD; return select_opcode(vt, X86.ADD64mi32, X86.ADD32mi, X86.ADD16mi, X86.ADD8mi);
              case X86ISD.ADC; return select_opcode(vt, X86.ADC64mi32, X86.ADC32mi, X86.ADC16mi, X86.ADC8mi);
              case X86ISD.SUB; return select_opcode(vt, X86.SUB64mi32, X86.SUB32mi, X86.SUB16mi, X86.SUB8mi);
              case X86ISD.SBB; return select_opcode(vt, X86.SBB64mi32, X86.SBB32mi, X86.SBB16mi, X86.SBB8mi);
              case X86ISD.AND; return select_opcode(vt, X86.AND64mi32, X86.AND32mi, X86.AND16mi, X86.AND8mi);
              case X86ISD.OR;  return select_opcode(vt, X86.OR64mi32, X86.OR32mi, X86.OR16mi, X86.OR8mi);
              case X86ISD.XOR; return select_opcode(vt, X86.XOR64mi32, X86.XOR32mi, X86.XOR16mi, X86.XOR8mi);
            }
            isel_fatal("Invalid opcode!");
            return 0;
        }
        new_opc := select_reg_opcode(opc, mem_vt);
        operand := sd_op(dag, stored_val.node, 1 - load_op_no);
        // See if the operand is a constant that we can fold into an immediate operand.
        if sd_is_constant(dag, operand) {
            operand_v := sd_const_sext(dag, operand.node);
            is_int8 :: (v: s64) -> bool { return v >= -128 && v <= 127; }
            is_int32 :: (v: s64) -> bool { return v >= -0x8000_0000 && v <= 0x7FFF_FFFF; }
            // Shrink the operand to fit in an immediate (or a smaller immediate) by negating it and switching the
            // operation.
            if (opc == X86ISD.ADD || opc == X86ISD.SUB) &&
               ((mem_vt != .i8 && !is_int8(operand_v) && is_int8(-operand_v)) ||
                (mem_vt == .i64 && !is_int32(operand_v) && is_int32(-operand_v))) &&
               isel_x86_has_no_carry_flag_uses(st, .{stored_val.node, 1}) {
                operand_v = -operand_v;
                opc = ifx opc == X86ISD.ADD then cast(u32) X86ISD.SUB else X86ISD.ADD;
            }
            if mem_vt != .i64 || is_int32(operand_v) {
                operand = isel_get_signed_target_constant(dag, operand_v, node, mem_vt);
                new_opc = select_imm_opcode(opc, mem_vt);
            }
        }
        if opc == X86ISD.ADC || opc == X86ISD.SBB {
            copy_to := isel_get_copy_to_reg_glued(dag, input_chain, node, X86.EFLAGS, sd_op(dag, stored_val.node, 2), ISEL_NULL_SDV);
            result = isel_machine(st, new_opc, node, .[MVT.i32, MVT.Other], .[base, scale, index, disp, segment, operand, copy_to, SDValue.{copy_to.node, 1}]);
        } else {
            result = isel_machine(st, new_opc, node, .[MVT.i32, MVT.Other], .[base, scale, index, disp, segment, operand, input_chain]);
        }
    }
    mmos: [2] u32;
    mmos[0] = dag.n_mmo[store];
    mmos[1] = dag.n_mmo[load];
    sd_set_node_mem_refs(dag, result, mmos);
    // Update Load Chain uses as well.
    isel_replace_uses(st, .{load, 1}, .{result, 1});
    isel_replace_uses(st, .{store, 0}, .{result, 1});
    isel_replace_uses(st, .{stored_val.node, 1}, .{result, 0});
    isel_remove_dead_node(dag, node);
    return true;
}

// X86DAGToDAGISel::tryFoldLoad: N is a non-extending load that can be folded into Root (through its user P)
x86_try_fold_load :: (st: *Isel_State, root: u32, p: u32, n: SDValue, am: [] Isel_Recorded) -> bool {
    dag := st.dag;
    if dag.n_opc[n.node] != ISD.LOAD || sd_load_ext_type(dag, n.node) != ISD.NON_EXTLOAD ||
       !isel_is_profitable_to_fold(st, n, p, root) || !isel_is_legal_to_fold(st, n, p, root, st.opt_level, false)
        return false;
    return x86_select_addr(st, n.node, sd_op(dag, n.node, 1), am, 0);
}

// The ADD/SUB/AND/OR/XOR case of X86DAGToDAGISel::Select under shouldOptForSize: an immediate with several uses is
// not folded (the register form is selected directly, with a load fold when possible)
x86_select_imm_for_size :: (st: *Isel_State, node: u32, opcode: u32, nvt: MVT) -> bool {
    if !st.sub.opt_for_size return false;
    // Only handle i8/i16/i32/i64.
    if nvt != .i8 && nvt != .i16 && nvt != .i32 && nvt != .i64 return false;
    dag := st.dag;
    n0 := sd_op(dag, node, 0);
    n1 := sd_op(dag, node, 1);
    if dag.n_opc[n1.node] != ISD.Constant return false;
    val := sd_const_sext(dag, n1.node);
    // Make sure its an immediate that is considered foldable.
    if !(val >= -0x8000_0000 && val <= 0x7FFF_FFFF) return false;
    // If this can match to INC/DEC, let it go.
    if opcode == ISD.ADD && (val == 1 || val == -1) return false;
    // Check if we should avoid folding this immediate.
    if !isel_x86_should_avoid_immediate_inst_forms_for_size(st, n1.node) return false;
    // We should not fold the immediate. So we need a register form instead.
    pick :: (vt: MVT, o8: u32, o16: u32, o32: u32, o64: u32) -> u32 {
        if vt == .i8 return o8;
        if vt == .i16 return o16;
        if vt == .i32 return o32;
        return o64;
    }
    ropc, mopc: u32;
    if opcode == {
      case ISD.ADD; ropc = pick(nvt, X86.ADD8rr, X86.ADD16rr, X86.ADD32rr, X86.ADD64rr); mopc = pick(nvt, X86.ADD8rm, X86.ADD16rm, X86.ADD32rm, X86.ADD64rm);
      case ISD.SUB; ropc = pick(nvt, X86.SUB8rr, X86.SUB16rr, X86.SUB32rr, X86.SUB64rr); mopc = pick(nvt, X86.SUB8rm, X86.SUB16rm, X86.SUB32rm, X86.SUB64rm);
      case ISD.AND; ropc = pick(nvt, X86.AND8rr, X86.AND16rr, X86.AND32rr, X86.AND64rr); mopc = pick(nvt, X86.AND8rm, X86.AND16rm, X86.AND32rm, X86.AND64rm);
      case ISD.OR;  ropc = pick(nvt, X86.OR8rr, X86.OR16rr, X86.OR32rr, X86.OR64rr);     mopc = pick(nvt, X86.OR8rm, X86.OR16rm, X86.OR32rm, X86.OR64rm);
      case ISD.XOR; ropc = pick(nvt, X86.XOR8rr, X86.XOR16rr, X86.XOR32rr, X86.XOR64rr); mopc = pick(nvt, X86.XOR8rm, X86.XOR16rm, X86.XOR32rm, X86.XOR64rm);
      case; isel_fatal("Unexpected opcode!");
    }
    if xs_has(st.sub.st, X86FLD_HasNDD) isel_fatal("unsupported: APX NDD forms in the optsize immediate rewrite");
    // If this is a not a subtract, we can still try to fold a load.
    if opcode != ISD.SUB {
        am: [5] Isel_Recorded;
        if x86_try_fold_load(st, node, node, n0, am) {
            cnode := isel_machine(st, mopc, node, .[nvt, MVT.i32, MVT.Other], .[n1, am[0].v, am[1].v, am[2].v, am[3].v, am[4].v, sd_op(dag, n0.node, 0)]);
            // Update the chain.
            isel_replace_uses(st, .{n0.node, 1}, .{cnode, 2});
            // Record the mem-refs
            mmos: [1] u32; mmos[0] = dag.n_mmo[n0.node];
            sd_set_node_mem_refs(dag, cnode, mmos);
            isel_replace_uses(st, .{node, 0}, .{cnode, 0});
            isel_remove_dead_node(dag, node);
            return true;
        }
    }
    isel_select_node_to(dag, node, ropc, isel_get_vt_list(dag, .[nvt, MVT.i32]), .[n0, n1]);
    return true;
}
