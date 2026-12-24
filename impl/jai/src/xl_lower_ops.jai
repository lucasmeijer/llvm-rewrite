// X86TargetLowering::LowerOperation: the custom lowerings LegalizeDAG asks for.
// Ports from llvm/lib/Target/X86/X86ISelLowering.cpp: LowerOperation (dispatch), TranslateIntegerX86CC, LowerSETCCCARRY,
// TranslateX86CC, EmitTest (the CMP-with-0 fallback only), EmitCmp (the X86ISD::SUB form), emitFlagsForSetcc
// (SETCC-of-SETCC reuse + the generic path), LowerSETCC, LowerConditionalBranch (BRCOND), LowerSELECT (integer and
// FP CMOV, i8 widened to i32), LowerGlobalAddress / LowerExternalSymbol (xl_lower.jai), GetOppositeBranchCondition.
//
// Simplifications (they only change the shape of the selected code, not its behaviour): no FP SELECT via
// FSETCC/blend (FP selects use CMOV pseudos). BT formation (LowerAndToBT) is in xl_lower_bt.jai.

xl_lower_operation :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    opc := sd_opc(dag, n);
    saved := dag.cur_order;
    dag.cur_order = dag.n_order[n];
    defer dag.cur_order = saved;
    vr, handled := xl_lower_vector_operation(dag, st, op);   // the vector cases (xl_vector.jai)
    if handled return vr;
    if opc == {
        case ISD.GlobalAddress;  return xl_lower_global_or_external(dag, op, false);
        case ISD.ExternalSymbol; return xl_lower_global_or_external(dag, op, false);
        case ISD.BlockAddress;   return xl_lower_block_address(dag, st, op);
        case ISD.JumpTable;      return xl_lower_jump_table(dag, st, op);
        case ISD.SETCC;          return xl_lower_setcc(dag, st, op);
        case ISD.BRCOND;         return xl_lower_conditional_branch(dag, st, op);
        case ISD.SELECT;         return xl_lower_select(dag, st, op);
        case ISD.VASTART;        return xl_lower_vastart(dag, st, op);
        case ISD.VACOPY;         return xl_lower_vacopy(dag, st, op);
        case ISD.UADDO; #through;
        case ISD.USUBO; #through;
        case ISD.SADDO; #through;
        case ISD.SSUBO; #through;
        case ISD.SMULO; #through;
        case ISD.UMULO;          return xl_lower_xaluo(dag, st, op);
        case ISD.UADDO_CARRY; #through;
        case ISD.USUBO_CARRY; #through;
        case ISD.SADDO_CARRY; #through;
        case ISD.SSUBO_CARRY;    return xl_lower_addsubo_carry(dag, st, op);
        case ISD.SETCCCARRY;     return xl_lower_setcccarry(dag, st, op);
        case ISD.DYNAMIC_STACKALLOC; return xl_lower_dynamic_stackalloc(dag, st, op);   // xl_lower_mem.jai
        case ISD.FRAMEADDR;      return xl_lower_frameaddr(dag, st, op);
        case ISD.RETURNADDR;     return xl_lower_returnaddr(dag, st, op);
        case ISD.PREFETCH;       return xl_lower_prefetch(dag, st, op);
        case ISD.CTLZ; #through;
        case ISD.CTLZ_ZERO_POISON; return xl_lower_ctlz(dag, st, op);   // xl_lower_bits.jai
        case ISD.CTTZ;           return xl_lower_cttz(dag, st, op);
        case ISD.ABS;            return xl_lower_abs(dag, st, op);
        case ISD.CTPOP;          return xl_lower_ctpop(dag, st, op);
        case ISD.PARITY;         return xl_lower_parity(dag, st, op);   // (xl_demanded_bits.jai)
        case ISD.FSHL; #through;
        case ISD.FSHR;           return xl_lower_funnel_shift(dag, st, op);
        case ISD.SSUBSAT;        return xl_lower_ssubsat(dag, st, op);
        case ISD.VECREDUCE_SMAX; #through; case ISD.VECREDUCE_SMIN; #through;
        case ISD.VECREDUCE_UMAX; #through; case ISD.VECREDUCE_UMIN;
            return xl_lower_vecreduce_minmax(dag, st, op);   // xl_vecreduce.jai
        case ISD.VECREDUCE_AND; #through; case ISD.VECREDUCE_OR; #through;
        case ISD.VECREDUCE_XOR; #through; case ISD.VECREDUCE_MUL;
            return xl_lower_vecreduce(dag, st, op, true);
        case ISD.EH_SJLJ_SETJMP; #through;
        case ISD.EH_SJLJ_LONGJMP; return xl_lower_eh_sjlj(dag, op);   // xl_sjlj.jai
        case ISD.GlobalTLSAddress; return xl_lower_global_tls_address(dag, st, op);
        case ISD.ATOMIC_FENCE;   return xl_lower_atomic_fence(dag, op);
        case ISD.ATOMIC_CMP_SWAP_WITH_SUCCESS; return xl_lower_cmp_swap(dag, op);
        case ISD.ATOMIC_LOAD_ADD; #through;
        case ISD.ATOMIC_LOAD_SUB; #through;
        case ISD.ATOMIC_LOAD_OR; #through;
        case ISD.ATOMIC_LOAD_XOR; #through;
        case ISD.ATOMIC_LOAD_AND; return xl_lower_atomic_arith(dag, op);
        case ISD.ATOMIC_STORE;   return xl_lower_atomic_store(dag, op);
    }
    fp_res, fp_handled := xl_lower_operation_fp(dag, st, op);
    if fp_handled return fp_res;
    xl_fatal(tprint("unsupported: custom lowering of % (%)", isd_node_name(opc), mvt_name(sd_node_vt(dag, n, 0))));
    return SD_NULL;
}

// LowerBlockAddress (classifyBlockAddressReference: no flags in the static relocation model)
xl_lower_block_address :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    if xl_reloc_model != .Static xl_fatal("unsupported: blockaddress outside the static relocation model");
    n := op.node;
    ptr_vt := sd_vt(dag, op);
    r := sd_get_block_address(dag, cast(Value_Id) dag.n_aux[n], ptr_vt, cast,no_check(s64) dag.n_aux2[n], true, 0);
    return sd_get_node(dag, xl_global_wrapper_kind(xl_reloc_model, 0), ptr_vt, r);
}

// LowerJumpTable (classifyLocalReference(nullptr): no flags in the static relocation model)
xl_lower_jump_table :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    if xl_reloc_model != .Static xl_fatal("unsupported: jump tables outside the static relocation model");
    ptr_vt := sd_vt(dag, op);
    r := sd_get_jump_table(dag, cast(s32) dag.n_aux[op.node], ptr_vt, true, 0);
    return sd_get_node(dag, xl_global_wrapper_kind(xl_reloc_model, 0), ptr_vt, r);
}

xl_is_null_constant :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    return (o == ISD.Constant || o == ISD.TargetConstant) && sd_const_zext(dag, v.node) == 0 && dag.n_aux2[v.node] == 0;
}
xl_is_one_constant :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    return (o == ISD.Constant || o == ISD.TargetConstant) && sd_const_zext(dag, v.node) == 1 && dag.n_aux2[v.node] == 0;
}
xl_is_all_ones_constant :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    if o != ISD.Constant && o != ISD.TargetConstant return false;
    bits := mvt_size_in_bits(sd_vt(dag, v));
    mask: u64 = ifx bits >= 64 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << bits) - 1;
    return (sd_const_zext(dag, v.node) & mask) == mask;
}

// X86::GetOppositeBranchCondition
xl_opposite_cc :: (cc: s64) -> s64 {
    if cc == {
        case X86.COND_E;  return X86.COND_NE;  case X86.COND_NE; return X86.COND_E;
        case X86.COND_L;  return X86.COND_GE;  case X86.COND_LE; return X86.COND_G;
        case X86.COND_G;  return X86.COND_LE;  case X86.COND_GE; return X86.COND_L;
        case X86.COND_B;  return X86.COND_AE;  case X86.COND_BE; return X86.COND_A;
        case X86.COND_A;  return X86.COND_BE;  case X86.COND_AE; return X86.COND_B;
        case X86.COND_S;  return X86.COND_NS;  case X86.COND_NS; return X86.COND_S;
        case X86.COND_P;  return X86.COND_NP;  case X86.COND_NP; return X86.COND_P;
        case X86.COND_O;  return X86.COND_NO;  case X86.COND_NO; return X86.COND_O;
    }
    xl_fatal("Illegal condition code!");
    return 0;
}

// TranslateIntegerX86CC
xl_translate_integer_x86cc :: (cc: u32) -> s64 {
    if cc == {
        case ISD.SETEQ;  return X86.COND_E;  case ISD.SETGT;  return X86.COND_G;
        case ISD.SETGE;  return X86.COND_GE; case ISD.SETLT;  return X86.COND_L;
        case ISD.SETLE;  return X86.COND_LE; case ISD.SETNE;  return X86.COND_NE;
        case ISD.SETULT; return X86.COND_B;  case ISD.SETUGT; return X86.COND_A;
        case ISD.SETULE; return X86.COND_BE; case ISD.SETUGE; return X86.COND_AE;
    }
    xl_fatal("Invalid integer condition!");
    return 0;
}

// TranslateX86CC (may rewrite lhs/rhs)
xl_translate_x86cc :: (dag: *Sel_Dag, cc_in: u32, is_fp: bool, lhs: *SDValue, rhs: *SDValue) -> s64 {
    cc := cc_in;
    if !is_fp {
        if sd_vopc(dag, rhs.*) == ISD.Constant {
            if cc == ISD.SETGT && xl_is_all_ones_constant(dag, rhs.*) { rhs.* = sd_get_constant(dag, 0, sd_vt(dag, rhs.*)); return X86.COND_NS; }
            if cc == ISD.SETLT && xl_is_null_constant(dag, rhs.*) return X86.COND_S;
            if cc == ISD.SETGE && xl_is_null_constant(dag, rhs.*) return X86.COND_NS;
            if cc == ISD.SETLT && xl_is_one_constant(dag, rhs.*) { rhs.* = sd_get_constant(dag, 0, sd_vt(dag, rhs.*)); return X86.COND_LE; }
        }
        return xl_translate_integer_x86cc(cc);
    }
    // First determine if it is required or is profitable to flip the operands.
    is_plain_load :: (dag: *Sel_Dag, v: SDValue) -> bool { return sd_vopc(dag, v) == ISD.LOAD && sd_load_ext_type(dag, v.node) == ISD.NON_EXTLOAD && sd_indexed_mode(dag, v.node) == ISD.UNINDEXED; }
    if is_plain_load(dag, lhs.*) && !is_plain_load(dag, rhs.*) {
        cc = sd_cc_swapped(cc);
        t := lhs.*; lhs.* = rhs.*; rhs.* = t;
    }
    if cc == ISD.SETOLT || cc == ISD.SETOLE || cc == ISD.SETUGT || cc == ISD.SETUGE {
        t := lhs.*; lhs.* = rhs.*; rhs.* = t;
    }
    if cc == {
        case ISD.SETUEQ; #through; case ISD.SETEQ; return X86.COND_E;
        case ISD.SETOLT; #through; case ISD.SETOGT; #through; case ISD.SETGT; return X86.COND_A;
        case ISD.SETOLE; #through; case ISD.SETOGE; #through; case ISD.SETGE; return X86.COND_AE;
        case ISD.SETUGT; #through; case ISD.SETULT; #through; case ISD.SETLT; return X86.COND_B;
        case ISD.SETUGE; #through; case ISD.SETULE; #through; case ISD.SETLE; return X86.COND_BE;
        case ISD.SETONE; #through; case ISD.SETNE; return X86.COND_NE;
        case ISD.SETUO; return X86.COND_P;
        case ISD.SETO;  return X86.COND_NP;
        case ISD.SETOEQ; #through; case ISD.SETUNE; return X86.COND_INVALID;
    }
    xl_fatal("Condcode should be pre-legalized away");
    return 0;
}

xl_cc_const :: (dag: *Sel_Dag, cc: s64) -> SDValue { return sd_get_target_constant(dag, cc, .i8); }

// hasNonFlagsUse: Op has a use that doesn't just read flags (looking past a one-use truncate)
xl_has_non_flags_use :: (dag: *Sel_Dag, op: SDValue) -> bool {
    u := dag.n_first_use[op.node];
    while u != SD_NULL_NODE {
        defer u = dag.uses[u].next;
        user := dag.uses[u].user;
        uop := u - dag.n_ops[user];   // the operand number
        if sd_opc(dag, user) == ISD.TRUNCATE && sd_has_one_use(dag, user) {
            uu := dag.n_first_use[user];
            uop = uu - dag.n_ops[dag.uses[uu].user];
            user = dag.uses[uu].user;
        }
        o := sd_opc(dag, user);
        if o != ISD.BRCOND && o != ISD.SETCC && !(o == ISD.SELECT && uop == 0) return true;
    }
    return false;
}

// isProfitableToUseFlagOp: every user is a CopyToReg, SETCC or STORE
xl_is_profitable_to_use_flag_op :: (dag: *Sel_Dag, op: SDValue) -> bool {
    for sd_users(dag, op.node) {
        o := sd_opc(dag, it);
        if o != ISD.CopyToReg && o != ISD.SETCC && o != ISD.STORE return false;
    }
    return true;
}

// EmitTest: flags for `op` compared with zero; reuses the flags of the arithmetic op that computes it when CF/OF
// are not needed
xl_emit_test :: (dag: *Sel_Dag, op: SDValue, x86cc: s64) -> SDValue {
    // CF and OF aren't always set the way we want. Determine which of these we need.
    need_cf := false;
    need_of := false;
    if x86cc == X86.COND_A || x86cc == X86.COND_AE || x86cc == X86.COND_B || x86cc == X86.COND_BE need_cf = true;
    else if x86cc == X86.COND_G || x86cc == X86.COND_GE || x86cc == X86.COND_L || x86cc == X86.COND_LE || x86cc == X86.COND_O || x86cc == X86.COND_NO {
        // Check if we really need to set the Overflow flag. If NoSignedWrap is present that is not actually needed.
        o := sd_vopc(dag, op);
        if !((o == ISD.ADD || o == ISD.SUB || o == ISD.MUL || o == ISD.SHL) && (dag.n_flags[op.node] & SDF_NSW)) need_of = true;
    }
    vt := sd_vt(dag, op);
    // See if we can use the EFLAGS value from the operand instead of doing a separate TEST. TEST always sets OF and CF
    // to 0, so unless we prove that the arithmetic won't overflow, we can't use OF or CF.
    if op.res != 0 || need_of || need_cf return sd_get_node(dag, X86ISD.CMP, .i32, op, sd_get_constant(dag, 0, vt));
    opcode: u32 = 0;
    o := sd_vopc(dag, op);
    if o == {
      case ISD.AND;
        // If the primary 'and' result isn't used, don't bother using X86ISD::AND, because a TEST instruction will be
        // better.
        if !xl_has_non_flags_use(dag, op) {}
        else if xl_is_profitable_to_use_flag_op(dag, op) opcode = X86ISD.AND;
      case ISD.ADD; #through; case ISD.SUB; #through; case ISD.OR; #through; case ISD.XOR;
        if xl_is_profitable_to_use_flag_op(dag, op) {
            if o == {
                case ISD.ADD; opcode = X86ISD.ADD;
                case ISD.SUB; opcode = X86ISD.SUB;
                case ISD.OR;  opcode = X86ISD.OR;
                case ISD.XOR; opcode = X86ISD.XOR;
            }
        }
      case X86ISD.ADD; #through; case X86ISD.SUB; #through; case X86ISD.OR; #through; case X86ISD.XOR; #through; case X86ISD.AND;
        return .{op.node, 1};
      case ISD.SSUBO; #through; case ISD.USUBO;
        // USUBO/SSUBO will become a X86ISD::SUB and we can use its Z flag.
        sub := sd_get_node_vts(dag, X86ISD.SUB, sd_get_vt_list(dag, vt, .i32), .[sd_op(dag, op.node, 0), sd_op(dag, op.node, 1)]);
        return .{sub.node, 1};
    }
    if opcode == 0 return sd_get_node(dag, X86ISD.CMP, .i32, op, sd_get_constant(dag, 0, vt));
    nw := sd_get_node_vts(dag, opcode, sd_get_vt_list(dag, vt, .i32), .[sd_op(dag, op.node, 0), sd_op(dag, op.node, 1)]);
    sd_replace_all_uses_with(dag, .{op.node, 0}, .{nw.node, 0});
    return .{nw.node, 1};
}

xl_is_x86cc_signed :: (cc: s64) -> bool { return cc == X86.COND_G || cc == X86.COND_GE || cc == X86.COND_L || cc == X86.COND_LE; }

// X86::mayFoldLoad (scalars: a one-use normal load)
xl_may_fold_load :: (dag: *Sel_Dag, op: SDValue) -> bool {
    if !sd_value_has_one_use(dag, op) return false;
    if sd_vopc(dag, op) != ISD.LOAD || op.res != 0 return false;
    if sd_load_ext_type(dag, op.node) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, op.node) != ISD.UNINDEXED return false;
    // (an unaligned 128-bit load without AVX / SSEUnalignedMem is not foldable)
    if mvt_size_in_bits(sd_vt(dag, op)) == 128 && sd_mmo(dag, op.node).align < 16 return false;
    return true;
}

// EmitCmp
xl_emit_cmp :: (dag: *Sel_Dag, op0_in: SDValue, op1_in: SDValue, x86cc: s64) -> SDValue {
    op0 := op0_in; op1 := op1_in;
    if xl_is_null_constant(dag, op1) return xl_emit_test(dag, op0, x86cc);
    cmp_vt := sd_vt(dag, op0);
    if cmp_vt != .i8 && cmp_vt != .i16 && cmp_vt != .i32 && cmp_vt != .i64 xl_fatal(tprint("unsupported: compare of %", mvt_name(cmp_vt)));
    st := dag.xl;
    // Only promote the compare up to I32 if it is a 16 bit operation with an immediate (unless the target isn't
    // slowed down by length changing prefixes, we're optimizing for size or the comparison is with a folded load).
    min_size := mfn.ir_func != NONE && fn_has_fn_attr(mfn.ir_func, .MinSize);
    if cmp_vt == .i16 && !(st && xs_has(st, X86F_TuningFastImm16)) && !xl_may_fold_load(dag, op0) && !xl_may_fold_load(dag, op1) && !min_size {
        not_s8 :: (dag: *Sel_Dag, v: SDValue) -> bool {
            if sd_vopc(dag, v) != ISD.Constant return false;
            x := sd_const_sext(dag, v.node);
            return x < -128 || x > 127;
        }
        if not_s8(dag, op0) || not_s8(dag, op1) {
            ext_op: u32 = ifx xl_is_x86cc_signed(x86cc) then cast(u32) ISD.SIGN_EXTEND else ISD.ZERO_EXTEND;
            if x86cc == X86.COND_E || x86cc == X86.COND_NE {
                // For equality comparisons try to use SIGN_EXTEND if the input was truncate from something with enough
                // sign bits (ComputeMaxSignificantBits <= 16).
                max_sig :: (dag: *Sel_Dag, v: SDValue) -> s64 { return mvt_size_in_bits(sd_vt(dag, v)) - cast(s64) sd_compute_num_sign_bits(dag, v) + 1; }
                if sd_vopc(dag, op0) == ISD.TRUNCATE { if max_sig(dag, sd_op(dag, op0.node, 0)) <= 16 ext_op = ISD.SIGN_EXTEND; }
                else if sd_vopc(dag, op1) == ISD.TRUNCATE { if max_sig(dag, sd_op(dag, op1.node, 0)) <= 16 ext_op = ISD.SIGN_EXTEND; }
            }
            cmp_vt = .i32;
            op0 = sd_get_node(dag, ext_op, cmp_vt, op0);
            op1 = sd_get_node(dag, ext_op, cmp_vt, op1);
        }
    }
    high32 :: 0xFFFF_FFFF_0000_0000;
    // Try to shrink i64 compares if the input has enough zero bits.
    if cmp_vt == .i64 && !xl_is_x86cc_signed(x86cc) && sd_value_has_one_use(dag, op0) &&
       sd_masked_value_is_zero(dag, op1, high32) && sd_masked_value_is_zero(dag, op0, high32) {
        cmp_vt = .i32;
        op0 = sd_get_node(dag, ISD.TRUNCATE, cmp_vt, op0);
        op1 = sd_get_node(dag, ISD.TRUNCATE, cmp_vt, op1);
    }
    // Try to shrink all i64 compares if the inputs are representable as signed i32.
    if cmp_vt == .i64 && sd_value_has_one_use(dag, op0) && sd_compute_num_sign_bits(dag, op1) > 32 && sd_compute_num_sign_bits(dag, op0) > 32 {
        cmp_vt = .i32;
        op0 = sd_get_node(dag, ISD.TRUNCATE, cmp_vt, op0);
        op1 = sd_get_node(dag, ISD.TRUNCATE, cmp_vt, op1);
    }
    eq := x86cc == X86.COND_E || x86cc == X86.COND_NE;
    // 0-x == y --> x+y == 0
    if sd_vopc(dag, op0) == ISD.SUB && xl_is_null_constant(dag, sd_op(dag, op0.node, 0)) && sd_value_has_one_use(dag, op0) && eq {
        add := sd_get_node_vts(dag, X86ISD.ADD, sd_get_vt_list(dag, cmp_vt, .i32), .[sd_op(dag, op0.node, 1), op1]);
        return .{add.node, 1};
    }
    // x == 0-y --> x+y == 0
    if sd_vopc(dag, op1) == ISD.SUB && xl_is_null_constant(dag, sd_op(dag, op1.node, 0)) && sd_value_has_one_use(dag, op1) && eq {
        add := sd_get_node_vts(dag, X86ISD.ADD, sd_get_vt_list(dag, cmp_vt, .i32), .[op0, sd_op(dag, op1.node, 1)]);
        return .{add.node, 1};
    }
    // If we already have an XOR of the ops, use that to check for equality. Else use SUB instead of CMP to enable CSE
    // between SUB and CMP.
    x86_opc: u32 = X86ISD.SUB;
    if eq {
        vl := sd_get_vt_list(dag, cmp_vt);
        if sd_get_node_if_exists(dag, ISD.XOR, vl, .[op0, op1]) != SD_NULL_NODE || sd_get_node_if_exists(dag, ISD.XOR, vl, .[op1, op0]) != SD_NULL_NODE
            x86_opc = X86ISD.XOR;
    }
    r := sd_get_node_vts(dag, x86_opc, sd_get_vt_list(dag, cmp_vt, .i32), .[op0, op1]);
    return .{r.node, 1};
}

// emitFlagsForSetcc: returns (EFLAGS, X86CC target constant)
xl_emit_flags_for_setcc :: (dag: *Sel_Dag, st: *X86_Lowering, op0_in: SDValue, op1_in: SDValue, cc: u32) -> SDValue, SDValue {
    op0 := op0_in; op1 := op1_in;
    if cc == ISD.SETEQ || cc == ISD.SETNE {
        // Optimize to BT if possible: (X & (1 << N)) == 0, ((X >>u N) & 1) != 0, ... (xl_lower_bt.jai)
        if sd_vopc(dag, op0) == ISD.AND && sd_value_has_one_use(dag, op0) && xl_is_null_constant(dag, op1) {
            bt, x86cc := xl_lower_and_to_bt(dag, st, op0, cc);
            if !sd_is_null(bt) return bt, xl_cc_const(dag, x86cc);
        }
        // Try to use the flags of an X86ISD::SETCC being compared with 0 or 1
        if (xl_is_one_constant(dag, op1) || xl_is_null_constant(dag, op1)) && sd_vopc(dag, op0) == X86ISD.SETCC {
            invert := (cc == ISD.SETNE) != xl_is_null_constant(dag, op1);
            x86cc := sd_op(dag, op0.node, 0);
            if invert x86cc = xl_cc_const(dag, xl_opposite_cc(cast(s64) sd_const_zext(dag, x86cc.node)));
            return sd_op(dag, op0.node, 1), x86cc;
        }
    }
    code := xl_translate_x86cc(dag, cc, false, *op0, *op1);
    flags := xl_emit_cmp(dag, op0, op1, code);
    return flags, xl_cc_const(dag, code);
}

// LowerSETCC (scalar)
xl_lower_setcc :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector setcc");
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    cc := sd_cond_code(dag, sd_op(dag, n, 2));
    if xl_is_soft_f16(st, sd_vt(dag, op0)) return SD_NULL;
    if sd_vt(dag, op0) == .f128 xl_fatal("unsupported: fp128 compare (softenSetCCOperands)");
    if mvt_is_integer(sd_vt(dag, op0)) {
        if sd_vopc(dag, op1) == ISD.Constant && !xl_is_null_constant(dag, op1) {
            // X > C -> X >= C+1 when the new immediate is no larger
            bits := mvt_size_in_bits(sd_vt(dag, op1));
            v := sd_const_sext(dag, op1.node);
            uv := sd_const_zext(dag, op1.node);
            max_signed: s64 = ifx bits >= 64 then 0x7FFF_FFFF_FFFF_FFFF else ((cast(s64) 1) << (bits - 1)) - 1;
            max_u: u64 = ifx bits >= 64 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << bits) - 1;
            if (cc == ISD.SETGT && v != max_signed) || (cc == ISD.SETUGT && uv != max_u) {
                // Op1ValPlusOne as an APInt of `bits`, read signed
                plus := cast,no_check(s64) (uv + 1);
                if bits < 64 { sh := 64 - bits; plus = (plus << sh) >> sh; }
                fits8 :: (x: s64) -> bool { return x >= -128 && x <= 127; }
                if plus >= -0x8000_0000 && plus <= 0x7FFF_FFFF && (!fits8(v) || fits8(plus)) {
                    op1 = sd_get_constant(dag, uv + 1, sd_vt(dag, op0));
                    cc = ifx cc == ISD.SETGT then cast(u32) ISD.SETGE else cast(u32) ISD.SETUGE;
                }
            }
        }
        flags, x86cc := xl_emit_flags_for_setcc(dag, st, op0, op1, cc);
        return sd_get_node(dag, X86ISD.SETCC, .i8, x86cc, flags);
    }
    code := xl_translate_x86cc(dag, cc, true, *op0, *op1);
    if code == X86.COND_INVALID return SD_NULL;   // SETOEQ / SETUNE: expanded by LegalizeDAG
    flags := sd_get_node(dag, X86ISD.FCMP, .i32, op0, op1);
    return sd_get_node(dag, X86ISD.SETCC, .i8, xl_cc_const(dag, code), flags);
}

// LowerConditionalBranch (BRCOND)
xl_lower_conditional_branch :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    chain := sd_op(dag, n, 0);
    cond := sd_op(dag, n, 1);
    dest := sd_op(dag, n, 2);
    lowered :: (dag: *Sel_Dag, chain: SDValue, dest: SDValue, cc: SDValue, flags: SDValue, nflags: u32) -> SDValue {
        return sd_get_node_flags(dag, X86ISD.BRCOND, .Other, .[chain, dest, cc, flags], nflags);
    }
    nflags := dag.n_flags[n];
    if sd_vopc(dag, cond) == ISD.SETCC && sd_vt(dag, sd_op(dag, cond.node, 0)) != .f128 && !xl_is_soft_f16(st, sd_vt(dag, sd_op(dag, cond.node, 0))) {
        lhs := sd_op(dag, cond.node, 0); rhs := sd_op(dag, cond.node, 1);
        cc := sd_cond_code(dag, sd_op(dag, cond.node, 2));
        if mvt_is_integer(sd_vt(dag, lhs)) {
            flags, ccv := xl_emit_flags_for_setcc(dag, st, lhs, rhs, cc);
            return lowered(dag, chain, dest, ccv, flags, nflags);
        }
        if cc == ISD.SETOEQ {
            // jne false; jp false; (needs the BR user to be retargeted)
            users := sd_users(dag, n);
            if users.count == 1 && sd_opc(dag, users[0]) == ISD.BR {
                user := users[0];
                false_bb := sd_op(dag, user, 1);
                sd_update_node_operands(dag, user, .[sd_op(dag, user, 0), dest]);
                cmp := sd_get_node(dag, X86ISD.FCMP, .i32, lhs, rhs);
                c1 := lowered(dag, chain, false_bb, xl_cc_const(dag, X86.COND_NE), cmp, nflags);
                return lowered(dag, c1, false_bb, xl_cc_const(dag, X86.COND_P), cmp, nflags);
            }
        } else if cc == ISD.SETUNE {
            cmp := sd_get_node(dag, X86ISD.FCMP, .i32, lhs, rhs);
            c1 := lowered(dag, chain, dest, xl_cc_const(dag, X86.COND_NE), cmp, nflags);
            return lowered(dag, c1, dest, xl_cc_const(dag, X86.COND_P), cmp, nflags);
        } else {
            code := xl_translate_x86cc(dag, cc, true, *lhs, *rhs);
            cmp := sd_get_node(dag, X86ISD.FCMP, .i32, lhs, rhs);
            return lowered(dag, chain, dest, xl_cc_const(dag, code), cmp, nflags);
        }
    }
    // Look past the truncate if the high bits are known zero (isTruncWithZeroHighBitsInput): not modelled.
    cond_vt := sd_vt(dag, cond);
    if !(sd_vopc(dag, cond) == ISD.AND && xl_is_one_constant(dag, sd_op(dag, cond.node, 1)))
        cond = sd_get_node(dag, ISD.AND, cond_vt, cond, sd_get_constant(dag, 1, cond_vt));
    flags, ccv := xl_emit_flags_for_setcc(dag, st, cond, sd_get_constant(dag, 0, cond_vt), ISD.SETNE);
    return lowered(dag, chain, dest, ccv, flags, nflags);
}

// LowerSELECT (scalar integer / FP via CMOV)
xl_lower_select :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    cond := sd_op(dag, n, 0);
    op1 := sd_op(dag, n, 1);
    op2 := sd_op(dag, n, 2);
    vt := sd_vt(dag, op1);
    // vector SELECTs (scalar condition) take the generic CMOV path below (CMOV_VR128 pseudo)
    if mvt_is_vector(vt) && mvt_size_in_bits(vt) != 128 xl_fatal("unsupported: vector select wider/narrower than 128 bits");
    if xl_is_soft_f16(st, vt) {
        // a soft f16 select is an i16 select of the bit patterns
        r := sd_get_node(dag, ISD.SELECT, .i16, cond, sd_get_bitcast(dag, .i16, op1), sd_get_bitcast(dag, .i16, op2));
        return sd_get_bitcast(dag, vt, r);
    }
    fp_sel := xl_lower_fp_select(dag, st, op);   // SSE FP select of an FP setcc: CMPSS + AND/ANDN/OR (xl_lower_fp.jai)
    if !sd_is_null(fp_sel) return fp_sel;
    cc, flags: SDValue;
    if sd_vopc(dag, cond) == ISD.SETCC {
        // lower the setcc first, then reuse its flags
        lowered := xl_lower_setcc(dag, st, cond);
        if !sd_is_null(lowered) cond = lowered;
    }
    if sd_vopc(dag, cond) == X86ISD.SETCC {
        cc = sd_op(dag, cond.node, 0);
        flags = sd_op(dag, cond.node, 1);
    } else {
        // We know the result of AND is compared against zero. Try to match it to BT (looking past a truncate whose
        // high bits are known zero). (xl_lower_bt.jai)
        bt_cond := cond;
        if sd_vopc(dag, bt_cond) == ISD.TRUNCATE {
            in0 := sd_op(dag, bt_cond.node, 0);
            ib := cast(u32) xl_value_bits(dag, in0); ob := cast(u32) xl_value_bits(dag, bt_cond);
            if ib <= 64 && sd_masked_value_is_zero(dag, in0, kb_mask(ib) & ~kb_mask(ob)) bt_cond = in0;
        }
        if sd_vopc(dag, bt_cond) == ISD.AND && sd_value_has_one_use(dag, bt_cond) {
            bt, x86cc := xl_lower_and_to_bt(dag, st, bt_cond, ISD.SETNE);
            if !sd_is_null(bt) {
                flags = bt;
                cc = xl_cc_const(dag, x86cc);
            }
        }
    }
    if sd_is_null(flags) {
        // AddTest: EmitTest(Cond, COND_NE) on the (ZeroOrOne) boolean, looking past a truncate whose high bits are
        // known zero (isTruncWithZeroHighBitsInput)
        c := cond;
        if sd_vopc(dag, c) == ISD.TRUNCATE {
            in0 := sd_op(dag, c.node, 0);
            ib := cast(u32) xl_value_bits(dag, in0); ob := cast(u32) xl_value_bits(dag, c);
            if ib <= 64 && sd_masked_value_is_zero(dag, in0, kb_mask(ib) & ~kb_mask(ob)) c = in0;
        }
        flags = xl_emit_test(dag, c, X86.COND_NE);
        cc = xl_cc_const(dag, X86.COND_NE);
    }
    // X86 doesn't have an i8 cmov: widen to i32 and truncate
    if vt == .i8 {
        a := sd_get_node(dag, ISD.ANY_EXTEND, .i32, op1);
        b := sd_get_node(dag, ISD.ANY_EXTEND, .i32, op2);
        cmov := sd_get_node(dag, X86ISD.CMOV, .i32, b, a, cc, flags);
        return sd_get_node(dag, ISD.TRUNCATE, .i8, cmov);
    }
    return sd_get_node(dag, X86ISD.CMOV, vt, op2, op1, cc, flags);
}

// getSETCC
xl_get_setcc :: (dag: *Sel_Dag, cc: s64, flags: SDValue) -> SDValue {
    return sd_get_node(dag, X86ISD.SETCC, .i8, xl_cc_const(dag, cc), flags);
}

// LowerXALUO via getX86XALUOOp ([SU]ADDO / [SU]SUBO; the MUL forms are not done yet)
xl_lower_xaluo :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    x86_opc: u32; cc: s64;
    if opc == {
        case ISD.SADDO; x86_opc = X86ISD.ADD; cc = X86.COND_O;
        case ISD.UADDO; x86_opc = X86ISD.ADD; cc = ifx xl_is_one_constant(dag, sd_op(dag, n, 1)) then X86.COND_E else X86.COND_B;
        case ISD.SSUBO; x86_opc = X86ISD.SUB; cc = X86.COND_O;
        case ISD.USUBO; x86_opc = X86ISD.SUB; cc = X86.COND_B;
        case ISD.SMULO; x86_opc = X86ISD.SMUL; cc = X86.COND_O;
        case ISD.UMULO; x86_opc = X86ISD.UMUL; cc = X86.COND_O;
    }
    v := sd_get_node_vts(dag, x86_opc, sd_get_vt_list(dag, vt, .i32), .[sd_op(dag, n, 0), sd_op(dag, n, 1)]);
    setcc := xl_get_setcc(dag, cc, .{v.node, 1});
    return sd_get_node_vts(dag, ISD.MERGE_VALUES, dag.n_vts[n], .[SDValue.{v.node, 0}, setcc]);
}

// LowerSETCCCARRY: SBB of the high parts with the carry recreated in EFLAGS, then a SETCC
xl_lower_setcccarry :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    lhs := sd_op(dag, op.node, 0); rhs := sd_op(dag, op.node, 1); carry := sd_op(dag, op.node, 2);
    if !mvt_is_integer(sd_vt(dag, lhs)) xl_fatal("SETCCCARRY is integer only");
    cc := xl_translate_integer_x86cc(sd_cond_code(dag, sd_op(dag, op.node, 3)));
    // Recreate the carry if needed.
    carry_vt := sd_vt(dag, carry);
    carry = sd_get_node_vts(dag, X86ISD.ADD, sd_get_vt_list(dag, carry_vt, .i32), .[carry, sd_get_all_ones_constant(dag, carry_vt)]);
    cmp := sd_get_node_vts(dag, X86ISD.SBB, sd_get_vt_list(dag, sd_vt(dag, lhs), .i32), .[lhs, rhs, .{carry.node, 1}]);
    return xl_get_setcc(dag, cc, .{cmp.node, 1});
}

// LowerADDSUBO_CARRY
xl_lower_addsubo_carry :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    carry := sd_op(dag, n, 2);
    carry_vt := sd_vt(dag, carry);
    // Set the carry flag: carry + all-ones overflows iff carry != 0
    c := sd_get_node_vts(dag, X86ISD.ADD, sd_get_vt_list(dag, carry_vt, .i32), .[carry, sd_get_all_ones_constant(dag, carry_vt)]);
    is_add := opc == ISD.UADDO_CARRY || opc == ISD.SADDO_CARRY;
    sum := sd_get_node_vts(dag, ifx is_add then cast(u32) X86ISD.ADC else cast(u32) X86ISD.SBB, sd_get_vt_list(dag, vt, .i32),
                           .[sd_op(dag, n, 0), sd_op(dag, n, 1), SDValue.{c.node, 1}]);
    is_signed := opc == ISD.SADDO_CARRY || opc == ISD.SSUBO_CARRY;
    setcc := xl_get_setcc(dag, ifx is_signed then X86.COND_O else X86.COND_B, .{sum.node, 1});
    return sd_get_node_vts(dag, ISD.MERGE_VALUES, dag.n_vts[n], .[SDValue.{sum.node, 0}, setcc]);
}
