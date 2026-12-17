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

      case X86ISD.VPTERNLOG;
        isel_fatal("unsupported: vector X86 nodes in instruction selection");
      case X86ISD.ANDNP;
        // tryVPTERNLOG needs AVX-512 (VLX for 128-bit): without it the table selects PANDN
        if st_hasAVX512(st.sub.st) isel_fatal("unsupported: tryVPTERNLOG (AVX-512)");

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

// PreprocessISelDAG: of its rewrites only the x87 FP_ROUND/FP_EXTEND-through-memory one matters for scalar
// SSE2 code; it is not ported yet, so those nodes stop with an error here instead of being mis-selected.
x86_isel_preprocess_dag :: (st: *Isel_State) {
    dag := st.dag;
    made_change := false;
    defer if made_change sd_remove_dead_nodes(dag);
    for n: sd_all_nodes(dag) {
        if isel_use_empty(dag, n) continue;
        o := isel_opcode(dag, n);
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
    // (a foldable load operand takes the TESTmi form in LLVM: left to the matcher table here)
    if isel_opcode(dag, reg.node) == ISD.LOAD return false;
    vt: MVT; sub_reg: u32; ropc: u32;
    if mask <= 0xFF && ((mask & 0x80) == 0 || cmp_vt == .i8 || isel_x86_has_no_sign_flag_uses(st, .{node, 0})) {
        // For example, convert "testl %eax, $8" to "testb %al, $8"
        vt = .i8; sub_reg = X86.sub_8bit; ropc = X86.TEST8ri;
    } else if mask <= 0xFFFF_FFFF && isel_value_type(dag, n0) != .i16 &&
              (((mask & 0x8000_0000) == 0 && (cmp_vt != .i16 || (mask & 0x8000) == 0)) || cmp_vt == .i32 ||
               isel_x86_has_no_sign_flag_uses(st, .{node, 0})) {
        // (the min-size TESTW form is skipped: no minsize here)
        if fn_has_fn_attr(mfn.ir_func, .MinSize) return false;
        // For example, "testq %rax, $268468232" to "testl %eax, $268468232".
        vt = .i32; sub_reg = X86.sub_32bit; ropc = X86.TEST32ri;
    } else return false;
    imm := isel_get_signed_target_constant(dag, cast,no_check(s64) mask, node, vt);
    // Extract the subregister if necessary.
    if isel_value_type(dag, n0) != vt reg = isel_get_target_extract_subreg(st, sub_reg, node, vt, reg);
    new_node := isel_machine(st, ropc, node, .[MVT.i32], .[reg, imm]);
    // Replace CMP with TEST.
    isel_replace_uses(st, .{node, 0}, .{new_node, 0});
    isel_remove_dead_node(dag, node);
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
