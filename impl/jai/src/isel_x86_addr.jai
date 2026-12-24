// X86 address-mode matching for instruction selection: X86ISelAddressMode, matchAddress /
// matchAddressRecursively / matchAdd / matchWrapper / matchIndexRecursively / matchAddressBase /
// foldOffsetIntoAddress, getAddressOperands, and the complex patterns built on them (selectAddr, selectLEAAddr,
// selectLEA64_Addr, selectMOV64Imm32, selectRelocImm).
// Ported from llvm/lib/Target/X86/X86ISelDAGToDAG.cpp (LLVM 23.1.5). Small code model, non-PIC x86-64 only.
// Also the AND / SRL / ZERO_EXTEND cases of matchAddressRecursively with foldMaskAndShiftToExtract,
// foldMaskAndShiftToScale, foldMaskedShiftToBEXTR and foldMaskedShiftToScaledMask. Not ported (without them the
// value is used as a plain base/index register, which is correct): isADDLike's known-bits test for OR (only
// `or disjoint` is treated as an add).

X86_Addr_Mode :: struct {
    is_frame_index_base: bool;     // BaseType == FrameIndexBase
    base_reg := ISEL_NULL_SDV;
    base_frame_index: s32;
    scale: u32 = 1;
    index_reg := ISEL_NULL_SDV;
    disp: s32;
    segment := ISEL_NULL_SDV;
    gv: Value_Id = NONE;
    cp: Value_Id = NONE;
    cp_align: u64;
    block_addr: Value_Id = NONE;
    es: string;
    has_es: bool;
    mc_sym: string;
    has_mc_sym: bool;
    jt: s32 = -1;
    symbol_flags: u8;              // X86II::MO_*
    negate_index: bool;
}

x86am_has_symbolic_displacement :: (am: *X86_Addr_Mode) -> bool {
    return am.gv != NONE || am.cp != NONE || am.has_es || am.has_mc_sym || am.jt != -1 || am.block_addr != NONE;
}

x86am_has_base_or_index_reg :: (am: *X86_Addr_Mode) -> bool {
    return am.is_frame_index_base || !isel_is_null(am.index_reg) || !isel_is_null(am.base_reg);
}

x86am_is_rip_relative :: (dag: *Sel_Dag, am: *X86_Addr_Mode) -> bool {
    if am.is_frame_index_base return false;
    if isel_is_null(am.base_reg) return false;
    if isel_opcode(dag, am.base_reg.node) != ISD.Register return false;
    return sd_reg(dag, am.base_reg.node) == X86.RIP;
}

isel_is_disp_safe_for_frame_index_or_reg_base :: (val: s64) -> bool { return isel_is_int_n(31, val); }

// X86::isOffsetSuitableForCodeModel (small code model)
isel_x86_is_offset_suitable_for_code_model :: (offset: s64, has_symbolic_displacement: bool) -> bool {
    // Offset should fit into 32 bit immediate field.
    if !isel_is_int_n(32, offset) return false;
    // If we don't have a symbolic displacement - we don't have any extra restrictions.
    if !has_symbolic_displacement return true;
    // For small code model we assume that latest object is 16MB before end of 31 bits boundary.
    return offset < 16 * 1024 * 1024;
}

// foldOffsetIntoAddress: true = failed (LLVM's convention)
x86_fold_offset_into_address :: (st: *Isel_State, offset: u64, am: *X86_Addr_Mode) -> bool {
    val := cast,no_check(s64) ((cast,no_check(u64) (cast(s64) am.disp)) + offset);
    // Cannot add an offset to an external symbol or an MCSymbol.
    if val != 0 && (am.has_es || am.has_mc_sym) return true;
    // 64-bit
    if val != 0 && !isel_x86_is_offset_suitable_for_code_model(val, x86am_has_symbolic_displacement(am)) return true;
    // In addition to the checks required for a register base, check that we do not try to use an unsafe Disp
    // with a frame index.
    if am.is_frame_index_base && !isel_is_disp_safe_for_frame_index_or_reg_base(val) return true;
    am.disp = cast,no_check(s32) val;
    return false;
}

// matchLoadInAddress: `load gs:0` / `load fs:0` (the GNU TLS thread pointer, which holds its own address) becomes
// the GS / FS segment (glibc target, LP64).
x86_match_load_in_address :: (st: *Isel_State, n: u32, am: *X86_Addr_Mode) -> bool {
    address := isel_operand(st.dag, n, 1);
    if isel_opcode(st.dag, address.node) == ISD.Constant && isel_constant_zext(st.dag, address.node) == 0 && isel_is_null(am.segment) {
        as := isel_mem_addrspace(st.dag, n);
        if as == 256 { am.segment = isel_get_register(st.dag, X86.GS, .i16); return false; }
        if as == 257 { am.segment = isel_get_register(st.dag, X86.FS, .i16); return false; }
    }
    return true;
}

// matchWrapper: try to match X86ISD::Wrapper and X86ISD::WrapperRIP nodes into an addressing mode.
x86_match_wrapper :: (st: *Isel_State, n: SDValue, am: *X86_Addr_Mode) -> bool {
    dag := st.dag;
    // If the addressing mode already has a symbol as the displacement, we can never match another symbol.
    if x86am_has_symbolic_displacement(am) return true;
    is_rip_rel := isel_opcode(dag, n.node) == X86ISD.WrapperRIP;
    // We can't use an addressing mode in the 64-bit large code model. (small model only here)
    // We can't use an addressing mode if we already have a base or index register for RIP-relative.
    if is_rip_rel && x86am_has_base_or_index_reg(am) return true;
    // Make a local copy in case we can't do this fold.
    backup := am.*;
    offset: s64 = 0;
    n0 := isel_operand(dag, n.node, 0).node;
    o := isel_opcode(dag, n0);
    if o == ISD.TargetGlobalAddress || o == ISD.GlobalAddress || o == ISD.TargetGlobalTLSAddress || o == ISD.GlobalTLSAddress {
        am.gv = sd_global(dag, n0);
        am.symbol_flags = sd_target_flags(dag, n0);
        offset = sd_global_offset(dag, n0);
    } else if o == ISD.TargetConstantPool || o == ISD.ConstantPool {
        am.cp = sd_cp_value(dag, n0);
        am.cp_align = sd_cp_align_log2(dag, n0);   // log2
        am.symbol_flags = sd_target_flags(dag, n0);
        offset = sd_cp_offset(dag, n0);
    } else if o == ISD.TargetExternalSymbol || o == ISD.ExternalSymbol {
        am.es = sd_symbol(dag, n0);
        am.has_es = true;
        am.symbol_flags = sd_target_flags(dag, n0);
    } else if o == ISD.MCSymbol {
        am.mc_sym = sd_symbol(dag, n0);
        am.has_mc_sym = true;
    } else if o == ISD.TargetJumpTable || o == ISD.JumpTable {
        am.jt = cast(s32) dag.n_aux[n0];
        am.symbol_flags = sd_target_flags(dag, n0);
    } else if o == ISD.TargetBlockAddress || o == ISD.BlockAddress {
        am.block_addr = cast(Value_Id) dag.n_aux[n0];
        am.symbol_flags = sd_target_flags(dag, n0);
        offset = cast,no_check(s64) dag.n_aux2[n0];
    } else isel_fatal("Unhandled symbol reference node.");

    if x86_fold_offset_into_address(st, cast,no_check(u64) offset, am) {
        am.* = backup;
        return true;
    }
    if is_rip_rel am.base_reg = isel_get_register(dag, X86.RIP, .i64);
    // Commit the changes now that we know this fold is safe.
    return false;
}

// matchAddress: add the specified node to the specified addressing mode, returning true if it cannot be done.
x86_match_address :: (st: *Isel_State, n: SDValue, am: *X86_Addr_Mode) -> bool {
    if x86_match_address_recursively(st, n, am, 0) return true;
    // Post-processing: Convert lea(,%reg,2) to lea(%reg,%reg), which has a smaller encoding and avoids a scaled
    // index.
    if am.scale == 2 && !am.is_frame_index_base && isel_is_null(am.base_reg) {
        am.base_reg = am.index_reg;
        am.scale = 1;
    }
    // Post-processing: Convert foo to foo(%rip), even in non-PIC mode, because it has a smaller encoding.
    if am.scale == 1 && !am.is_frame_index_base && isel_is_null(am.base_reg) && isel_is_null(am.index_reg) &&
       am.symbol_flags == 0 && x86am_has_symbolic_displacement(am) {
        // However, when GV is a local function symbol and in the same section as the current instruction, and
        // AM.Disp is negative and near INT32_MIN, referencing GV+Disp generates a relocation referencing the
        // section symbol with an even smaller offset, which might underflow. We should bail out if the negative
        // offset is too close to INT32_MIN.
        if am.gv != NONE && vkind(am.gv) == .FUNCTION && am.disp < -16 * 1024 * 1024 return true;
        am.base_reg = isel_get_register(st.dag, X86.RIP, .i64);
    }
    return false;
}

// matchAdd
x86_match_add :: (st: *Isel_State, n: *SDValue, am: *X86_Addr_Mode, depth: u32) -> bool {
    dag := st.dag;
    // Add an artificial use to this node so that we can keep track of it if it gets CSE'd with a different node.
    h := isel_make_handle(dag, n.*);
    defer isel_remove_handle(dag, h);
    backup := am.*;
    if !x86_match_address_recursively(st, isel_operand(dag, n.node, 0), am, depth + 1) &&
       !x86_match_address_recursively(st, isel_operand(dag, isel_handle_value(dag, h).node, 1), am, depth + 1)
        return false;
    am.* = backup;
    // Try again after commutating the operands.
    hv := isel_handle_value(dag, h);
    if !x86_match_address_recursively(st, isel_operand(dag, hv.node, 1), am, depth + 1) &&
       !x86_match_address_recursively(st, isel_operand(dag, isel_handle_value(dag, h).node, 0), am, depth + 1)
        return false;
    am.* = backup;
    // If we couldn't fold both operands into the address at the same time, see if we can just put each operand
    // into a register and fold at least the add.
    if !am.is_frame_index_base && isel_is_null(am.base_reg) && isel_is_null(am.index_reg) {
        n.* = isel_handle_value(dag, h);
        am.base_reg = isel_operand(dag, n.node, 0);
        am.index_reg = isel_operand(dag, n.node, 1);
        am.scale = 1;
        return false;
    }
    n.* = isel_handle_value(dag, h);
    return true;
}

// SelectionDAG::isBaseWithConstantOffset: (add x, C) or (or disjoint x, C)
isel_is_base_with_constant_offset :: (dag: *Sel_Dag, n: SDValue) -> bool {
    o := isel_opcode(dag, n.node);
    if (o != ISD.ADD && o != ISD.OR) || !isel_is_constant(dag, isel_operand(dag, n.node, 1).node) return false;
    if o == ISD.OR && !isel_is_add_like(dag, n, false) return false;
    return true;
}

// SelectionDAG::isADDLike (partial: the known-bits test for OR is not available, see the file comment)
isel_is_add_like :: (dag: *Sel_Dag, n: SDValue, no_wrap: bool) -> bool {
    o := isel_opcode(dag, n.node);
    if o == ISD.OR return (dag.n_flags[n.node] & SDF_DISJOINT) != 0 || sd_have_no_common_bits_set(dag, isel_operand(dag, n.node, 0), isel_operand(dag, n.node, 1));
    if o == ISD.XOR {
        // isMinSignedConstant(Op1)
        if no_wrap return false;
        c := isel_operand(dag, n.node, 1).node;
        if !isel_is_constant(dag, c) return false;
        bits := mvt_size_in_bits(isel_value_type(dag, n));
        if bits > 64 return false;
        return isel_constant_zext(dag, c) == ((cast(u64) 1) << (bits - 1));
    }
    return false;
}

// matchIndexRecursively: the index expression, folding constant offsets and doublings into the address
x86_match_index_recursively :: (st: *Isel_State, n: SDValue, am: *X86_Addr_Mode, depth: u32) -> SDValue {
    dag := st.dag;
    assert(isel_is_null(am.index_reg), "IndexReg already matched");
    if depth >= SD_MAX_RECURSION_DEPTH return n;
    // index: add(x,c) -> index: x, disp + c
    if isel_is_base_with_constant_offset(dag, n) {
        add_val := isel_operand(dag, n.node, 1).node;
        offset := (cast,no_check(u64) sd_const_sext(dag, add_val)) * am.scale;
        if !x86_fold_offset_into_address(st, offset, am)
            return x86_match_index_recursively(st, isel_operand(dag, n.node, 0), am, depth + 1);
    }
    // index: add(x,x) -> index: x, scale * 2
    if isel_opcode(dag, n.node) == ISD.ADD && isel_sdv_eq(isel_operand(dag, n.node, 0), isel_operand(dag, n.node, 1)) {
        if am.scale <= 4 {
            am.scale *= 2;
            return x86_match_index_recursively(st, isel_operand(dag, n.node, 0), am, depth + 1);
        }
    }
    if isel_opcode(dag, n.node) == X86ISD.VSHLI isel_fatal("unsupported: vector index in address matching");
    opc := isel_opcode(dag, n.node);
    vt := isel_value_type(dag, n);
    // index: sext(add_nsw(x,c)) -> index: sext(x), disp + sext(c)
    if opc == ISD.SIGN_EXTEND && !mvt_is_vector(vt) && sd_has_one_use(dag, n.node) {
        src := isel_operand(dag, n.node, 0);
        if isel_opcode(dag, src.node) == ISD.ADD && (dag.n_flags[src.node] & SDF_NSW) && isel_value_has_one_use(dag, src) &&
           isel_is_base_with_constant_offset(dag, src) {
            add_src := isel_operand(dag, src.node, 0);
            offset := sd_const_sext(dag, isel_operand(dag, src.node, 1).node);
            if !x86_fold_offset_into_address(st, (cast,no_check(u64) offset) * am.scale, am) {
                dag.cur_order = dag.n_order[n.node];
                ext_src := sd_get_node(dag, opc, vt, add_src);
                ext_val := sd_get_signed_constant(dag, offset, vt);
                ext_add := sd_get_node(dag, ISD.ADD, vt, ext_src, ext_val);
                isel_insert_dag_node(st, n, ext_src);
                isel_insert_dag_node(st, n, ext_val);
                isel_insert_dag_node(st, n, ext_add);
                isel_rauw_value(dag, n, ext_add);
                isel_remove_dead_node(dag, n.node);
                return ext_src;
            }
        }
    }
    // index: zext(add_nuw(x,c)) -> index: zext(x), disp + zext(c); index: zext(addlike(x,c)) likewise
    if opc == ISD.ZERO_EXTEND && !mvt_is_vector(vt) && sd_has_one_use(dag, n.node) {
        src := isel_operand(dag, n.node, 0);
        src_opc := isel_opcode(dag, src.node);
        if ((src_opc == ISD.ADD && (dag.n_flags[src.node] & SDF_NUW)) || isel_is_add_like(dag, src, true)) && isel_value_has_one_use(dag, src) &&
           isel_is_base_with_constant_offset(dag, src) {
            add_src := isel_operand(dag, src.node, 0);
            offset := isel_constant_zext(dag, isel_operand(dag, src.node, 1).node);
            if !x86_fold_offset_into_address(st, offset * am.scale, am) {
                dag.cur_order = dag.n_order[n.node];
                res := SD_NULL;
                // If we're also scaling, see if we can use that as well.
                if isel_opcode(dag, add_src.node) == ISD.SHL && isel_is_constant(dag, isel_operand(dag, add_src.node, 1).node) {
                    sh_val := isel_operand(dag, add_src.node, 0);
                    sh_amt := isel_constant_zext(dag, isel_operand(dag, add_src.node, 1).node);
                    sbits := cast(u32) mvt_size_in_bits(isel_value_type(dag, add_src));
                    scale_amt := (cast(u64) 1) << sh_amt;
                    if sh_amt < 4 && (cast(u64) am.scale) * scale_amt <= 8 &&
                       ((dag.n_flags[add_src.node] & SDF_NUW) || sd_masked_value_is_zero(dag, sh_val, kb_high_bits(cast(u32) sh_amt, sbits))) {
                        am.scale *= cast(u32) scale_amt;
                        ext_sh_val := sd_get_node(dag, opc, vt, sh_val);
                        ext_shift := sd_get_node(dag, ISD.SHL, vt, ext_sh_val, isel_operand(dag, add_src.node, 1));
                        isel_insert_dag_node(st, n, ext_sh_val);
                        isel_insert_dag_node(st, n, ext_shift);
                        add_src = ext_shift;
                        res = ext_sh_val;
                    }
                }
                ext_src := sd_get_node(dag, opc, vt, add_src);
                ext_val := sd_get_constant(dag, offset, vt);
                ext_add := sd_get_node(dag, src_opc, vt, ext_src, ext_val);
                isel_insert_dag_node(st, n, ext_src);
                isel_insert_dag_node(st, n, ext_val);
                isel_insert_dag_node(st, n, ext_add);
                isel_rauw_value(dag, n, ext_add);
                isel_remove_dead_node(dag, n.node);
                if sd_is_null(res) return ext_src;
                return res;
            }
        }
    }
    return n;
}

// insertDAGNode (X86ISelDAGToDAG.cpp): place a new node before Pos in the topological order used by selection
isel_insert_dag_node :: (st: *Isel_State, pos: SDValue, n: SDValue) {
    dag := st.dag;
    if isel_node_id(dag, n.node) == -1 || isel_get_uninvalidated_node_id(st, n.node) > isel_get_uninvalidated_node_id(st, pos.node) {
        sd_allnodes_remove(dag, n.node);
        sd_allnodes_insert_before(dag, pos.node, n.node);
        // Mark Node as invalid for pruning as after this it may be a successor to a selected node but otherwise be in
        // the same position of Pos. Conservatively mark it with the same -abs(Id) to assure node id invariant is
        // preserved.
        isel_set_node_id(dag, n.node, isel_node_id(dag, pos.node));
        id := isel_node_id(dag, n.node);
        if id > 0 isel_set_node_id(dag, n.node, -(id + 1));
    }
}

SD_MAX_RECURSION_DEPTH :: 6;   // SelectionDAG::MaxRecursionDepth

x86_match_address_recursively :: (st: *Isel_State, n_in: SDValue, am: *X86_Addr_Mode, depth: u32) -> bool {
    dag := st.dag;
    n := n_in;
    // Limit recursion.
    if depth >= SD_MAX_RECURSION_DEPTH return x86_match_address_base(st, n, am);

    // If this is already a %rip relative address, we can only merge immediates into it. Instead of handling this
    // in every case, we handle it here.
    if x86am_is_rip_relative(dag, am) {
        // FIXME: JumpTable and ExternalSymbol address currently don't like displacements. It isn't very important,
        // but this should be fixed for consistency.
        if !(am.has_es || am.has_mc_sym) && am.jt != -1 return true;
        if isel_opcode(dag, n.node) == ISD.Constant
            if !x86_fold_offset_into_address(st, cast,no_check(u64) sd_const_sext(dag, n.node), am) return false;
        return true;
    }

    o := isel_opcode(dag, n.node);
    if o == {
      case ISD.LOCAL_RECOVER;
        isel_fatal("unsupported: llvm.localrecover");
      case ISD.Constant;
        val := cast,no_check(u64) sd_const_sext(dag, n.node);
        if !x86_fold_offset_into_address(st, val, am) return false;
      case X86ISD.Wrapper; #through; case X86ISD.WrapperRIP;
        if !x86_match_wrapper(st, n, am) return false;
      case ISD.LOAD;
        if !x86_match_load_in_address(st, n.node, am) return false;
      case ISD.FrameIndex;
        if !am.is_frame_index_base && isel_is_null(am.base_reg) && isel_is_disp_safe_for_frame_index_or_reg_base(am.disp) {
            am.is_frame_index_base = true;
            am.base_frame_index = sd_frame_index(dag, n.node);
            return false;
        }
      case ISD.SHL;
        if !isel_is_null(am.index_reg) || am.scale != 1 {}
        else {
            c := isel_operand(dag, n.node, 1).node;
            if isel_is_constant(dag, c) {
                val := isel_constant_zext(dag, c);
                // Scale must be 1, 2, 4 or 8: shift amount 1..3
                if val == 1 || val == 2 || val == 3 {
                    sh_val := isel_operand(dag, n.node, 0);
                    am.scale = (cast(u32) 1) << (cast(u32) val);
                    am.index_reg = x86_match_index_recursively(st, sh_val, am, depth + 1);
                    return false;
                }
            }
        }
      case ISD.SMUL_LOHI; #through; case ISD.UMUL_LOHI; #through; case ISD.MUL; #through; case X86ISD.MUL_IMM;
        // A mul_lohi where we need the low part can be folded as a plain multiply.
        if (o == ISD.SMUL_LOHI || o == ISD.UMUL_LOHI) && n.res != 0 {}
        else if !am.is_frame_index_base && isel_is_null(am.base_reg) && isel_is_null(am.index_reg) {
            // X*[3,5,9] -> X+X*[2,4,8]
            c := isel_operand(dag, n.node, 1).node;
            if isel_is_constant(dag, c) {
                cv := isel_constant_zext(dag, c);
                if cv == 3 || cv == 5 || cv == 9 {
                    am.scale = (cast(u32) cv) - 1;
                    mul_val := isel_operand(dag, n.node, 0);
                    reg: SDValue;
                    // Okay, we know that we have a scale by now. However, if the scaled value is an add of
                    // something and a constant, we can fold the constant into the disp field here.
                    if isel_opcode(dag, mul_val.node) == ISD.ADD && isel_value_has_one_use(dag, mul_val) &&
                       isel_is_constant(dag, isel_operand(dag, mul_val.node, 1).node) {
                        reg = isel_operand(dag, mul_val.node, 0);
                        disp := cast,no_check(u64) sd_const_sext(dag, isel_operand(dag, mul_val.node, 1).node) * cv;
                        if x86_fold_offset_into_address(st, disp, am) reg = isel_operand(dag, n.node, 0);
                    } else {
                        reg = isel_operand(dag, n.node, 0);
                    }
                    am.index_reg = reg;
                    am.base_reg = reg;
                    return false;
                }
            }
        }
      case ISD.SUB;
        // Given A-B, if A can be completely folded into the address and the index field with the index field
        // unused, use -B as the index. This is a win if a has multiple parts that can be folded into the address.
        // Also, this saves a mov if the base register has other uses, since it avoids a two-address sub
        // instruction, however it costs an additional mov if the index register has other uses.
        // Add an artificial use to this node so that we can keep track of it if it gets CSE'd with a different node.
        h := isel_make_handle(dag, n);
        backup := am.*;
        failed := x86_match_address_recursively(st, isel_operand(dag, n.node, 0), am, depth + 1);
        n = isel_handle_value(dag, h);
        isel_remove_handle(dag, h);
        if failed { am.* = backup; }
        else if !isel_is_null(am.index_reg) || x86am_is_rip_relative(dag, am) { am.* = backup; }
        else {
            cost := 0;
            rhs := isel_operand(dag, n.node, 1);
            // If the RHS involves a register with multiple uses, this transformation incurs an extra mov, due to
            // the neg instruction clobbering its operand.
            ro := isel_opcode(dag, rhs.node);
            if !sd_has_one_use(dag, rhs.node) || ro == ISD.CopyFromReg || ro == ISD.TRUNCATE || ro == ISD.ANY_EXTEND ||
               (ro == ISD.ZERO_EXTEND && isel_value_type(dag, isel_operand(dag, rhs.node, 0)) == .i32)
                cost += 1;
            // If the base is a register with multiple uses, this transformation may save a mov.
            if (!am.is_frame_index_base && !isel_is_null(am.base_reg) && !sd_has_one_use(dag, am.base_reg.node)) || am.is_frame_index_base
                cost -= 1;
            // If the folded LHS was interesting, this transformation saves address arithmetic.
            k := 0;
            if x86am_has_symbolic_displacement(am) && !x86am_has_symbolic_displacement(*backup) k += 1;
            if am.disp != 0 && backup.disp == 0 k += 1;
            if !isel_is_null(am.segment) && isel_is_null(backup.segment) k += 1;
            if k >= 2 cost -= 1;
            // If it doesn't look like it may be an overall win, don't do it.
            if cost >= 0 { am.* = backup; }
            else {
                // Ok, the transformation is legal and appears profitable. Go for it.
                // Negation will be emitted later to avoid creating dangling nodes if this was an unprofitable LEA.
                am.index_reg = rhs;
                am.negate_index = true;
                am.scale = 1;
                return false;
            }
        }
      case ISD.OR; #through; case ISD.XOR; #through; case ISD.ADD;
        // See if we can treat the OR/XOR node as an ADD node.
        if o == ISD.ADD || isel_is_add_like(dag, n, false) {
            if !x86_match_add(st, *n, am, depth) return false;
        }
      case ISD.SRL;
        // Scale must not be used already.
        if !isel_is_null(am.index_reg) || am.scale != 1 {}
        else {
            and := isel_operand(dag, n.node, 0);
            if isel_opcode(dag, and.node) == ISD.AND {
                x := isel_operand(dag, and.node, 0);
                // The mask used for the transform is expected to be post-shift, but we found the shift first so just
                // apply the shift to the mask before passing it down.
                c1 := isel_operand(dag, n.node, 1).node; c2 := isel_operand(dag, and.node, 1).node;
                if isel_is_constant(dag, c1) && isel_is_constant(dag, c2) {
                    sh := isel_constant_zext(dag, c1);
                    mask := ifx sh >= 64 then cast(u64) 0 else isel_constant_zext(dag, c2) >> sh;
                    // Try to fold the mask and shift into the scale, and return false if we succeed.
                    if !x86_fold_mask_and_shift_to_scale(st, n, mask, n, x, am) return false;
                }
            }
        }
      case ISD.AND;
        // Perform some heroic transforms on an and of a constant-count shift with a constant to enable use of the
        // scaled offset field. Scale must not be used already.
        if !isel_is_null(am.index_reg) || am.scale != 1 {}
        else if isel_is_constant(dag, isel_operand(dag, n.node, 1).node) {
            if isel_opcode(dag, isel_operand(dag, n.node, 0).node) == ISD.SRL {
                shift := isel_operand(dag, n.node, 0);
                x := isel_operand(dag, shift.node, 0);
                mask := isel_constant_zext(dag, isel_operand(dag, n.node, 1).node);
                // Try to fold the mask and shift into an extract and scale.
                if !x86_fold_mask_and_shift_to_extract(st, n, mask, shift, x, am) return false;
                // Try to fold the mask and shift directly into the scale.
                if !x86_fold_mask_and_shift_to_scale(st, n, mask, shift, x, am) return false;
                // Try to fold the mask and shift into BEXTR and scale.
                if !x86_fold_masked_shift_to_bextr(st, n, mask, shift, x, am) return false;
            }
            // Try to swap the mask and shift to place shifts which can be done as a scale on the outside of the mask.
            if !x86_fold_masked_shift_to_scaled_mask(st, n, am) return false;
        }
      case ISD.ZERO_EXTEND;
        // Try to widen a zexted shift left to the same size as its use, so we can match the shift as a scale factor.
        if !isel_is_null(am.index_reg) || am.scale != 1 {}
        else {
            src := isel_operand(dag, n.node, 0);
            // See if we can match a zext(addlike(x,c)).
            so := isel_opcode(dag, src.node);
            if so == ISD.ADD || so == ISD.OR {
                index := x86_match_index_recursively(st, n, am, depth + 1);
                if !isel_sdv_eq(index, n) { am.index_reg = index; return false; }
            }
            // Peek through mask: zext(and(shl(x,c1),c2))
            src_bits := cast(u32) mvt_size_in_bits(isel_value_type(dag, src));
            mask := kb_mask(src_bits);
            if isel_opcode(dag, src.node) == ISD.AND && isel_value_has_one_use(dag, src) && isel_is_constant(dag, isel_operand(dag, src.node, 1).node) {
                mask = isel_constant_zext(dag, isel_operand(dag, src.node, 1).node);
                src = isel_operand(dag, src.node, 0);
            }
            if isel_opcode(dag, src.node) == ISD.SHL && isel_value_has_one_use(dag, src) && sd_has_one_use(dag, n.node) {
                // Give up if the shift is not a valid scale factor [1,2,3].
                shl_src := isel_operand(dag, src.node, 0);
                shl_amt := isel_operand(dag, src.node, 1);
                if isel_is_constant(dag, shl_amt.node) && isel_constant_zext(dag, shl_amt.node) <= 3 {
                    sh_v := cast(u32) isel_constant_zext(dag, shl_amt.node);
                    // The narrow shift must only shift out zero bits (it must be 'nuw'). That makes it safe to widen
                    // to the destination type.
                    sbits := cast(u32) mvt_size_in_bits(isel_value_type(dag, shl_src));
                    high_zeros := kb_high_bits(sh_v, sbits);
                    if (dag.n_flags[src.node] & SDF_NUW) || sd_masked_value_is_zero(dag, shl_src, high_zeros & mask) {
                        // zext (shl nuw i8 %x, C1) to i32 --> shl (zext i8 %x to i32), (zext C1)
                        // zext (and (shl nuw i8 %x, C1), C2) to i32 --> shl (zext i8 (and %x, C2 >> C1) to i32), (zext C1)
                        src_vt := isel_value_type(dag, shl_src);
                        vt := isel_value_type(dag, n);
                        dag.cur_order = dag.n_order[n.node];   // SDLoc(N)
                        res := shl_src;
                        if mask != kb_mask(sbits) {
                            res = sd_get_constant(dag, mask >> sh_v, src_vt);
                            isel_insert_dag_node(st, n, res);
                            res = sd_get_node(dag, ISD.AND, src_vt, shl_src, res);
                            isel_insert_dag_node(st, n, res);
                        }
                        zext := sd_get_node(dag, ISD.ZERO_EXTEND, vt, res);
                        isel_insert_dag_node(st, n, zext);
                        new_shl := sd_get_node(dag, ISD.SHL, vt, zext, shl_amt);
                        isel_insert_dag_node(st, n, new_shl);
                        isel_rauw_value(dag, n, new_shl);
                        isel_remove_dead_node(dag, n.node);
                        // Convert the shift to scale factor.
                        am.scale = (cast(u32) 1) << sh_v;
                        am.index_reg = x86_match_index_recursively(st, zext, am, depth + 1);
                        return false;
                    }
                }
            } else if isel_opcode(dag, src.node) == ISD.SRL && mask != kb_mask(src_bits) {
                // Try to fold the mask and shift into an extract and scale.
                if !x86_fold_mask_and_shift_to_extract(st, n, mask, src, isel_operand(dag, src.node, 0), am) return false;
                // Try to fold the mask and shift directly into the scale.
                if !x86_fold_mask_and_shift_to_scale(st, n, mask, src, isel_operand(dag, src.node, 0), am) return false;
                // Try to fold the mask and shift into BEXTR and scale.
                if !x86_fold_masked_shift_to_bextr(st, n, mask, src, isel_operand(dag, src.node, 0), am) return false;
            }
        }
    }
    return x86_match_address_base(st, n, am);
}

// isShiftedMask_64(Value, MaskIdx, MaskLen): (ok, index of the lowest set bit, run length)
x86_shifted_mask_64_idx_len :: (m: u64) -> bool, u32, u32 {
    if m == 0 return false, 0, 0;
    idx: u32 = 0; while ((m >> idx) & 1) == 0 idx += 1;
    v := m >> idx;
    if (v & (v + 1)) != 0 return false, 0, 0;   // not a contiguous run
    len: u32 = 0; while len < 64 && ((v >> len) & 1) != 0 len += 1;
    return true, idx, len;
}

// foldMaskAndShiftToExtract: "(X >> (8-C1)) & (0xff << C1)" -> "((X >> 8) & 0xff) << C1" for an h-register
// extract and a scaled index. Returns false if the simplification is performed.
x86_fold_mask_and_shift_to_extract :: (st: *Isel_State, n: SDValue, mask: u64, shift: SDValue, x: SDValue, am: *X86_Addr_Mode) -> bool {
    dag := st.dag;
    if isel_opcode(dag, shift.node) != ISD.SRL || !isel_is_constant(dag, isel_operand(dag, shift.node, 1).node) || !isel_value_has_one_use(dag, shift) return true;
    scale_log := 8 - cast(s64) isel_constant_zext(dag, isel_operand(dag, shift.node, 1).node);
    if scale_log <= 0 || scale_log >= 4 || mask != ((cast(u64) 0xff) << cast(u64) scale_log) return true;
    xvt := isel_value_type(dag, x);
    vt := isel_value_type(dag, n);
    dag.cur_order = dag.n_order[n.node];   // SDLoc(N)
    eight := sd_get_constant(dag, 8, .i8);
    new_mask := sd_get_constant(dag, 0xff, xvt);
    srl := sd_get_node(dag, ISD.SRL, xvt, x, eight);
    and := sd_get_node(dag, ISD.AND, xvt, srl, new_mask);
    ext := sd_get_zext_or_trunc(dag, and, vt);
    shl_count := sd_get_constant(dag, cast(u64) scale_log, .i8);
    shl := sd_get_node(dag, ISD.SHL, vt, ext, shl_count);
    // Insert the new nodes into the topological ordering, before N in sequence.
    for v: SDValue.[eight, new_mask, srl, and, ext, shl_count, shl] isel_insert_dag_node(st, n, v);
    isel_rauw_value(dag, n, shl);
    isel_remove_dead_node(dag, n.node);
    am.index_reg = ext;
    am.scale = (cast(u32) 1) << cast(u32) scale_log;
    return false;
}

// foldMaskAndShiftToScale: (and (srl x, c1), mask) with a shifted mask whose low zeros (1..3) become the scale:
// (shl (srl x, c1 + k), k) with the index (srl x, c1 + k), when the masked-out high bits of x are known zero
x86_fold_mask_and_shift_to_scale :: (st: *Isel_State, n: SDValue, mask: u64, shift: SDValue, x_in: SDValue, am: *X86_Addr_Mode) -> bool {
    dag := st.dag;
    x := x_in;
    if isel_opcode(dag, shift.node) != ISD.SRL || !isel_value_has_one_use(dag, shift) || !isel_is_constant(dag, isel_operand(dag, shift.node, 1).node) return true;
    // We need to ensure that mask is a continuous run of bits.
    ok, mask_idx, mask_len := x86_shifted_mask_64_idx_len(mask);
    if !ok return true;
    mask_lz := 64 - cast(s64) (mask_idx + mask_len);
    shift_amt := cast(s64) isel_constant_zext(dag, isel_operand(dag, shift.node, 1).node);
    // The amount of shift we're trying to fit into the addressing mode is taken from the shifted mask index.
    am_shift_amt := cast(s64) mask_idx;
    // There is nothing we can do here unless the mask is removing some bits. Also, the addressing mode can only
    // represent shifts of 1, 2, or 3 bits.
    if am_shift_amt == 0 || am_shift_amt > 3 return true;
    // Scale the leading zero count down based on the actual size of the value and the size of the shift.
    scale_down := (64 - cast(s64) mvt_size_in_bits(isel_value_type(dag, x))) + shift_amt;
    if mask_lz < scale_down return true;
    mask_lz -= scale_down;
    // The final check is to ensure that any masked out high bits of X are already known to be zero. Look through
    // an any-extend (it can be replaced by a zero-extend cheaply).
    replacing_any_extend := false;
    if isel_opcode(dag, x.node) == ISD.ANY_EXTEND {
        extend_bits := cast(s64) mvt_size_in_bits(isel_value_type(dag, x)) - cast(s64) mvt_size_in_bits(isel_value_type(dag, isel_operand(dag, x.node, 0)));
        x = isel_operand(dag, x.node, 0);
        mask_lz = ifx extend_bits > mask_lz then 0 else mask_lz - extend_bits;
        replacing_any_extend = true;
    }
    xbits := cast(u32) mvt_size_in_bits(isel_value_type(dag, x));
    if !sd_masked_value_is_zero(dag, x, kb_high_bits(cast(u32) mask_lz, xbits)) return true;
    // We've identified a pattern that can be transformed into a single shift and an addressing mode.
    vt := isel_value_type(dag, n);
    if replacing_any_extend {
        // We looked through an ANY_EXTEND node, insert a ZERO_EXTEND.
        dag.cur_order = dag.n_order[x.node];   // SDLoc(X)
        new_x := sd_get_node(dag, ISD.ZERO_EXTEND, vt, x);
        isel_insert_dag_node(st, n, new_x);
        x = new_x;
    }
    xvt := isel_value_type(dag, x);
    dag.cur_order = dag.n_order[n.node];   // SDLoc(N)
    new_srl_amt := sd_get_constant(dag, cast(u64) (shift_amt + am_shift_amt), .i8);
    new_srl := sd_get_node(dag, ISD.SRL, xvt, x, new_srl_amt);
    new_ext := sd_get_zext_or_trunc(dag, new_srl, vt);
    new_shl_amt := sd_get_constant(dag, cast(u64) am_shift_amt, .i8);
    new_shl := sd_get_node(dag, ISD.SHL, vt, new_ext, new_shl_amt);
    for v: SDValue.[new_srl_amt, new_srl, new_ext, new_shl_amt, new_shl] isel_insert_dag_node(st, n, v);
    isel_rauw_value(dag, n, new_shl);
    isel_remove_dead_node(dag, n.node);
    am.scale = (cast(u32) 1) << cast(u32) am_shift_amt;
    am.index_reg = new_ext;
    return false;
}

// foldMaskedShiftToBEXTR: like foldMaskAndShiftToScale with the mask kept (matched as BEXTR); only with TBM or a
// fast BMI BEXTR
x86_fold_masked_shift_to_bextr :: (st: *Isel_State, n: SDValue, mask: u64, shift: SDValue, x: SDValue, am: *X86_Addr_Mode) -> bool {
    dag := st.dag;
    if isel_opcode(dag, shift.node) != ISD.SRL || !isel_is_constant(dag, isel_operand(dag, shift.node, 1).node) ||
       !isel_value_has_one_use(dag, shift) || !sd_has_one_use(dag, n.node) return true;
    // Only do this if BEXTR will be matched by matchBEXTRFromAndImm.
    sub := st.sub.st;
    if !xs_has(sub, X86FLD_HasTBM) && !(st_hasBMI(sub) && st_hasFastBEXTR(sub)) return true;
    ok, mask_idx, mask_len := x86_shifted_mask_64_idx_len(mask);
    if !ok return true;
    shift_amt := isel_constant_zext(dag, isel_operand(dag, shift.node, 1).node);
    am_shift_amt := cast(u64) mask_idx;
    if am_shift_amt == 0 || am_shift_amt > 3 return true;
    xvt := isel_value_type(dag, x);
    vt := isel_value_type(dag, n);
    dag.cur_order = dag.n_order[n.node];   // SDLoc(N)
    new_srl_amt := sd_get_constant(dag, shift_amt + am_shift_amt, .i8);
    new_srl := sd_get_node(dag, ISD.SRL, xvt, x, new_srl_amt);
    new_mask := sd_get_constant(dag, mask >> am_shift_amt, xvt);
    new_and := sd_get_node(dag, ISD.AND, xvt, new_srl, new_mask);
    new_ext := sd_get_zext_or_trunc(dag, new_and, vt);
    new_shl_amt := sd_get_constant(dag, am_shift_amt, .i8);
    new_shl := sd_get_node(dag, ISD.SHL, vt, new_ext, new_shl_amt);
    for v: SDValue.[new_srl_amt, new_srl, new_mask, new_and, new_ext, new_shl_amt, new_shl] isel_insert_dag_node(st, n, v);
    isel_rauw_value(dag, n, new_shl);
    isel_remove_dead_node(dag, n.node);
    am.scale = (cast(u32) 1) << cast(u32) am_shift_amt;
    am.index_reg = new_ext;
    return false;
}

// foldMaskedShiftToScaledMask: "(X << C1) & C2" -> "(X & (C2>>C1)) << C1" if safe and the shift folds into the
// addressing mode. Returns false if the transform succeeded.
x86_fold_masked_shift_to_scaled_mask :: (st: *Isel_State, n: SDValue, am: *X86_Addr_Mode) -> bool {
    dag := st.dag;
    shift := isel_operand(dag, n.node, 0);
    // Use a signed mask so that shifting right will insert sign bits (removed again by the shift left).
    mask := sd_const_sext(dag, isel_operand(dag, n.node, 1).node);
    // If we have an any_extend feeding the AND, look through it to see if there is a shift behind it, but only if
    // the AND doesn't use the extended bits.
    found_any_extend := false;
    if isel_opcode(dag, shift.node) == ISD.ANY_EXTEND && isel_value_has_one_use(dag, shift) &&
       isel_value_type(dag, isel_operand(dag, shift.node, 0)) == .i32 && (cast,no_check(u64) mask) <= 0xFFFF_FFFF {
        found_any_extend = true;
        shift = isel_operand(dag, shift.node, 0);
    }
    if isel_opcode(dag, shift.node) != ISD.SHL || !isel_is_constant(dag, isel_operand(dag, shift.node, 1).node) return true;
    x := isel_operand(dag, shift.node, 0);
    // Not likely to be profitable if either the AND or SHIFT node has more than one use.
    if !sd_has_one_use(dag, n.node) || !isel_value_has_one_use(dag, shift) return true;
    // Verify that the shift amount is something we can fold.
    shift_amt := isel_constant_zext(dag, isel_operand(dag, shift.node, 1).node);
    if shift_amt != 1 && shift_amt != 2 && shift_amt != 3 return true;
    vt := isel_value_type(dag, n);
    dag.cur_order = dag.n_order[n.node];   // SDLoc(N)
    if found_any_extend {
        new_x := sd_get_node(dag, ISD.ANY_EXTEND, vt, x);
        isel_insert_dag_node(st, n, new_x);
        x = new_x;
    }
    new_mask := sd_get_signed_constant(dag, mask >> cast(s64) shift_amt, vt);
    new_and := sd_get_node(dag, ISD.AND, vt, x, new_mask);
    new_shift := sd_get_node(dag, ISD.SHL, vt, new_and, isel_operand(dag, shift.node, 1));
    for v: SDValue.[new_mask, new_and, new_shift] isel_insert_dag_node(st, n, v);
    isel_rauw_value(dag, n, new_shift);
    isel_remove_dead_node(dag, n.node);
    am.scale = (cast(u32) 1) << cast(u32) shift_amt;
    am.index_reg = new_and;
    return false;
}

// matchAddressBase: helper for MatchAddress. Add the specified node to the specified addressing mode without any
// further recursion.
x86_match_address_base :: (st: *Isel_State, n: SDValue, am: *X86_Addr_Mode) -> bool {
    // Is the base register already occupied?
    if am.is_frame_index_base || !isel_is_null(am.base_reg) {
        // If so, check to see if the scale index register is set.
        if isel_is_null(am.index_reg) {
            am.index_reg = n;
            am.scale = 1;
            return false;
        }
        // Otherwise, we cannot select it.
        return true;
    }
    // Default, generate it as a register.
    am.is_frame_index_base = false;
    am.base_reg = n;
    return false;
}

// getAddressOperands: Base, Scale, Index, Disp, Segment into result[at .. at+5)
x86_get_address_operands :: (st: *Isel_State, am: *X86_Addr_Mode, at_node: u32, vt: MVT, result: [] Isel_Recorded, at: s64) {
    dag := st.dag;
    base: SDValue;
    if am.is_frame_index_base base = sd_get_frame_index(dag, am.base_frame_index, .i64, is_target = true);
    else if !isel_is_null(am.base_reg) base = am.base_reg;
    else base = isel_get_register(dag, 0, vt);
    scale := isel_get_i8_imm(st, am.scale, at_node);
    // Negate the index if needed.
    if am.negate_index {
        neg_opc: u32;
        if vt == {
            case .i64; neg_opc = X86.NEG64r;
            case .i32; neg_opc = X86.NEG32r;
            case .i16; neg_opc = X86.NEG16r;
            case .i8;  neg_opc = X86.NEG8r;
            case; isel_fatal("Unsupported VT!");
        }
        neg := isel_get_machine_node(dag, neg_opc, at_node, isel_get_vt_list(dag, .[vt, MVT.i32]), .[am.index_reg]);
        am.index_reg = SDValue.{neg, 0};
    }
    index: SDValue;
    if !isel_is_null(am.index_reg) index = am.index_reg;
    else index = isel_get_register(dag, 0, vt);
    // These are 32-bit even in 64-bit mode since RIP-relative offset is 32-bit.
    disp: SDValue;
    if am.gv != NONE disp = sd_get_global_address(dag, am.gv, .i32, am.disp, is_target = true, tflags = am.symbol_flags);
    else if am.cp != NONE disp = sd_get_constant_pool(dag, am.cp, .i32, cast(u8) am.cp_align, am.disp, is_target = true, tflags = am.symbol_flags);
    else if am.has_es { assert(am.disp == 0, "Non-zero displacement is ignored with ES."); disp = sd_get_target_external_symbol(dag, am.es, .i32, am.symbol_flags); }
    else if am.has_mc_sym isel_fatal("unsupported: MCSymbol displacement");
    else if am.jt != -1 disp = sd_get_jump_table(dag, am.jt, .i32, true, am.symbol_flags);
    else if am.block_addr != NONE disp = sd_get_block_address(dag, am.block_addr, .i32, am.disp, true, am.symbol_flags);
    else disp = isel_get_signed_target_constant(dag, am.disp, at_node, .i32);
    segment: SDValue;
    if !isel_is_null(am.segment) segment = am.segment;
    else segment = isel_get_register(dag, 0, .i16);
    result[at + 0].v = base;
    result[at + 1].v = scale;
    result[at + 2].v = index;
    result[at + 3].v = disp;
    result[at + 4].v = segment;
    for k: 0..4 result[at + k].parent = ISEL_NO_NODE;
}

// selectAddr: returns true if it is able to pattern match an addressing mode. Parent is the parent node of the
// addr operand that is being matched; it is always a load, store, atomic node, or null.
x86_select_addr :: (st: *Isel_State, parent: u32, n: SDValue, result: [] Isel_Recorded, at: s64) -> bool {
    dag := st.dag;
    am: X86_Addr_Mode;
    if parent != ISEL_NO_NODE {
        po := isel_opcode(dag, parent);
        // This list of opcodes are all the nodes that have an "addr:$ptr" operand but are not MemSDNode, and
        // thus don't have proper addrspace info.
        if po != ISD.INTRINSIC_W_CHAIN && po != ISD.INTRINSIC_VOID && po != X86ISD.TLSCALL && po != X86ISD.ENQCMD &&
           po != X86ISD.ENQCMDS && po != X86ISD.EH_SJLJ_SETJMP && po != X86ISD.EH_SJLJ_LONGJMP {
            as := isel_mem_addrspace(dag, parent);
            if as == 256 am.segment = isel_get_register(dag, X86.GS, .i16);
            if as == 257 am.segment = isel_get_register(dag, X86.FS, .i16);
            if as == 258 am.segment = isel_get_register(dag, X86.SS, .i16);
        }
    }
    vt := isel_value_type(dag, n);
    if x86_match_address(st, n, *am) return false;
    x86_get_address_operands(st, *am, n.node, vt, result, at);
    return true;
}

// The address space of a memory node's pointer (MachinePointerInfo::getAddrSpace)
isel_mem_addrspace :: (dag: *Sel_Dag, n: u32) -> u32 {
    if !sd_is_mem_opcode(dag.n_opc[n]) return 0;
    m := sd_mmo(dag, n);
    if m.ptr == NONE return 0;
    t := vtype(m.ptr);
    if type_kind(t) != .PTR return 0;
    return cast(u32) type_count(t);
}

// selectMOV64Imm32
x86_select_mov64_imm32 :: (st: *Isel_State, n_in: SDValue, imm: *SDValue) -> bool {
    dag := st.dag;
    // Cannot use 32 bit constants to reference objects in kernel/large code model.
    cm := x86_code_model();
    if cm == CM_KERNEL || cm == CM_LARGE return false;
    // In static codegen with small code model, we can get the address of a label into a register with 'movl'
    if isel_opcode(dag, n_in.node) != X86ISD.Wrapper return false;
    n := isel_operand(dag, n_in.node, 0);
    // At least GNU as does not accept 'movl' for TPOFF relocations.
    if isel_opcode(dag, n.node) == ISD.TargetGlobalTLSAddress return false;
    imm.* = n;
    // Small/medium code model can reference non-TargetGlobalAddress objects with 32 bit constants.
    if isel_opcode(dag, n.node) != ISD.TargetGlobalAddress return cm == CM_SMALL || cm == CM_MEDIUM;
    gv := sd_global(dag, n.node);
    has_cr, cr := isel_absolute_symbol_range(gv);
    if has_cr return ap_ult(cr_umax(cr), ap_from_u64(cr.lo.bits, (cast(u64) 1) << 32));
    return !x86_is_large_global_value(st.sub.st, gv);
}

// selectLEA64_Addr
x86_select_lea64_addr :: (st: *Isel_State, n: SDValue, result: [] Isel_Recorded, at: s64) -> bool {
    dag := st.dag;
    if !x86_select_lea_addr(st, n, result, at) return false;
    base := result[at].v;
    base_type := isel_value_type(dag, base);
    sub_reg: u32;
    if base_type == .i8 sub_reg = X86.sub_8bit;
    else if base_type == .i16 sub_reg = X86.sub_16bit;
    else sub_reg = X86.sub_32bit;
    bo := isel_opcode(dag, base.node);
    if bo == ISD.Register && sd_reg(dag, base.node) == 0 {
        result[at].v = isel_get_register(dag, 0, .i64);
    } else if (base_type == .i8 || base_type == .i16 || base_type == .i32) && bo != ISD.FrameIndex && bo != ISD.TargetFrameIndex {
        // Base could already be %rip, particularly in the x32 ABI.
        impl_def := isel_get_machine_node(dag, X86.IMPLICIT_DEF, n.node, isel_get_vt_list(dag, .[MVT.i64]), .[]);
        result[at].v = isel_get_target_insert_subreg(st, sub_reg, n.node, .i64, SDValue.{impl_def, 0}, base);
    }
    index := result[at + 2].v;
    if isel_opcode(dag, index.node) == ISD.Register && sd_reg(dag, index.node) == 0 {
        result[at + 2].v = isel_get_register(dag, 0, .i64);
    } else {
        impl_def := isel_get_machine_node(dag, X86.IMPLICIT_DEF, n.node, isel_get_vt_list(dag, .[MVT.i64]), .[]);
        result[at + 2].v = isel_get_target_insert_subreg(st, sub_reg, n.node, .i64, SDValue.{impl_def, 0}, index);
    }
    return true;
}

// SelectionDAG::getTargetInsertSubreg
isel_get_target_insert_subreg :: (st: *Isel_State, sr_idx: u32, at: u32, vt: MVT, operand: SDValue, subreg: SDValue) -> SDValue {
    idx := isel_get_signed_target_constant(st.dag, sr_idx, at, .i32);
    r := isel_get_machine_node(st.dag, X86.INSERT_SUBREG, at, isel_get_vt_list(st.dag, .[vt]), .[operand, subreg, idx]);
    return SDValue.{r, 0};
}

// selectLEAAddr: calls SelectAddr and determines if the maximal addressing mode it matches can be cost
// effectively emitted as an LEA instruction.
x86_select_lea_addr :: (st: *Isel_State, n: SDValue, result: [] Isel_Recorded, at: s64) -> bool {
    dag := st.dag;
    am: X86_Addr_Mode;
    vt := isel_value_type(dag, n);
    // Save the DL and VT before calling matchAddress, it can invalidate N.
    at_node := n.node;
    // Set AM.Segment to prevent MatchAddress from using one. LEA doesn't support segments.
    copy := am.segment;
    t := isel_get_register(dag, 0, .i32);
    am.segment = t;
    if x86_match_address(st, n, *am) return false;
    assert(isel_sdv_eq(t, am.segment));
    am.segment = copy;

    complexity := 0;
    if !am.is_frame_index_base && !isel_is_null(am.base_reg) complexity = 1;
    else if am.is_frame_index_base complexity = 4;
    if !isel_is_null(am.index_reg) complexity += 1;
    // Don't match just leal(,%reg,2). It's cheaper to do addl %reg, %reg, or with a shift.
    if am.scale > 1 complexity += 1;
    // FIXME: We are artificially lowering the criteria to turn ADD %reg, $GA to a LEA. This is determined with
    // some experimentation but is by no means optimal (especially for code size consideration). LEA is nice
    // because of its three-address nature. Tweak the cost function again when we can run convertToThreeAddress()
    // at register allocation time.
    if x86am_has_symbolic_displacement(*am) complexity = 4;   // 64-bit: always use LEA to materialize RIP-relative addresses.
    // Heuristic: try harder to form an LEA from ADD if the operands set flags. Unlike ADD, LEA does not affect
    // flags, so we will avoid creating a dependency between the add and the flag-setting user.
    if isel_opcode(dag, at_node) == ISD.ADD {
        is_math_with_flags :: (dag: *Sel_Dag, v: SDValue) -> bool {
            o := isel_opcode(dag, v.node);
            if o == X86ISD.ADD || o == X86ISD.SUB || o == X86ISD.ADC || o == X86ISD.SBB || o == X86ISD.SMUL || o == X86ISD.UMUL
                return isel_has_any_use_of_value(dag, v.node, 1);
            return false;
        }
        // matchAddress may have replaced N (handles keep it alive); its operands are read as LLVM does.
        if is_math_with_flags(dag, isel_operand(dag, at_node, 0)) || is_math_with_flags(dag, isel_operand(dag, at_node, 1))
            complexity += 1;
    }
    if am.disp complexity += 1;
    // If it isn't worth using an LEA, reject it.
    if complexity <= 2 return false;
    x86_get_address_operands(st, *am, at_node, vt, result, at);
    return true;
}

// selectRelocImm
x86_select_reloc_imm :: (st: *Isel_State, n_in: SDValue, op: *SDValue) -> bool {
    dag := st.dag;
    n := n_in;
    was_truncated := false;
    if isel_opcode(dag, n.node) == ISD.TRUNCATE {
        was_truncated = true;
        n = isel_operand(dag, n.node, 0);
    }
    if isel_opcode(dag, n.node) != X86ISD.Wrapper return false;
    // We can only use non-GlobalValues as immediates if they were not truncated, as we do not have any range
    // information. If we have a GlobalValue and the range of the global value is known, we can use it.
    opc := isel_opcode(dag, isel_operand(dag, n.node, 0).node);
    if opc != ISD.TargetGlobalAddress || !was_truncated {
        op.* = isel_operand(dag, n.node, 0);
        return !was_truncated;
    }
    // Check that the global's range fits into VT.
    ga := isel_operand(dag, n.node, 0).node;
    has_cr, cr := isel_absolute_symbol_range(sd_global(dag, ga));
    vt := isel_value_type(dag, n_in);
    vbits := mvt_size_in_bits(vt);
    if !has_cr || vbits >= 64 || ap_uge(cr_umax(cr), ap_from_u64(cr.lo.bits, (cast(u64) 1) << cast(u64) vbits)) return false;
    // Okay, we can use a narrow reference.
    op.* = sd_get_global_address(dag, sd_global(dag, ga), vt, sd_global_offset(dag, ga), is_target = true, tflags = sd_target_flags(dag, ga));
    return true;
}
