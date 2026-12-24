// TargetLowering::SimplifySetCC for scalars, with its helpers (foldSetCCWithRotate, foldSetCCWithFunnelShift,
// simplifySetCCWithCTPOP, optimizeSetCCOfSignedTruncationCheck, foldSetCCWithBinOp, foldSetCCWithAnd,
// foldSetCCWithOr, isConstFalseVal, isExtendedTrueVal), DAGCombiner::visitSETCC and rebuildSetCC, and
// SelectionDAG::isKnownNeverZero / isKnownToBeAPowerOfTwo for scalars.
// Ported from llvm/lib/CodeGen/SelectionDAG/TargetLowering.cpp, DAGCombiner.cpp and SelectionDAG.cpp; X86 hooks from
// llvm/lib/Target/X86/X86ISelLowering.cpp / .h (isLegalICmpImmediate, isXAndYEqZeroPreferableToXAndYEqY,
// hasAndNotCompare, shouldTransformSignedTruncationCheck, preferedOpcodeForCmpEqPiecesOfOperand, isIntDivCheap;
// isCtpopFast / getCustomCtpopCost / shouldAvoidTransformToShift are TargetLowering's defaults).
// optimizeSetCCByHoistingAndByConstFromLogicalShift stays in xl_combine.jai.
// Not ported (marked in place): vector setccs, the shortened-load fold of '(and load, const) ==/u 0', IS_FPCLASS for
// infinities (X86 has no legal IS_FPCLASS for scalars). buildUREMEqFold / buildSREMEqFold are ported for scalars.

// isLegalICmpImmediate (X86: a sign-extended 32-bit immediate)
xl_ssc_legal_icmp_imm :: (v: s64) -> bool { return v >= -0x8000_0000 && v <= 0x7FFF_FFFF; }

// APInt::getNumSignBits / getSignificantBits of a bits-wide constant
xl_ssc_num_sign_bits :: (v: u64, bits: u32) -> s64 {
    x := v & kb_mask(bits);
    top := (x >> (bits - 1)) & 1;
    if top x = ~x & kb_mask(bits);
    return xl_db_clz(x, cast(s64) bits);
}
xl_ssc_significant_bits :: (v: u64, bits: u32) -> s64 { return cast(s64) bits - xl_ssc_num_sign_bits(v, bits) + 1; }

// SelectionDAG::isKnownNeverZero (scalar integers)
xl_is_known_never_zero :: (dag: *Sel_Dag, op: SDValue, depth := 0) -> bool {
    if depth >= XL_SD_MAX_RECURSION_DEPTH return false;
    vt := sd_vt(dag, op);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return false;
    bits := cast(u32) mvt_size_in_bits(vt);
    // If the value is a constant, we can obviously see if it is a zero or not.
    if sd_vopc(dag, op) == ISD.Constant return (dag.n_aux[op.node] & kb_mask(bits)) != 0 || dag.n_aux2[op.node] != 0;
    n := op.node;
    o := sd_vopc(dag, op);
    if o == {
      case ISD.OR;
        return xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1) || xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
      case ISD.VSELECT; #through; case ISD.SELECT;
        return xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1) && xl_is_known_never_zero(dag, sd_op(dag, n, 2), depth + 1);
      case ISD.SHL;
        if dag.n_flags[n] & (SDF_NSW | SDF_NUW) return xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
        vk := sd_compute_known_bits(dag, sd_op(dag, n, 0), depth + 1);
        // 1 << X is never zero.
        if vk.one & 1 return true;
        // If max shift cnt of known ones is non-zero, result is non-zero.
        mc := kb_max_value(sd_compute_known_bits(dag, sd_op(dag, n, 1), depth + 1));
        if vk.bits != 0 && mc < cast(u64) vk.bits && ((vk.one << mc) & kb_mask(vk.bits)) != 0 return true;
      case ISD.UADDSAT; #through; case ISD.UMAX;
        return xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1) || xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
      case ISD.UMIN;
        return xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1) && xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
      case ISD.SMAX; #through; case ISD.SMIN;
        // For smin/smax: If either operand is known negative/positive respectively we don't need the other.
        k1 := sd_compute_known_bits(dag, sd_op(dag, n, 1), depth + 1);
        strictly_positive :: (k: Sd_Known) -> bool { return k.bits != 0 && kb_is_non_negative(k) && k.one != 0; }
        if o == ISD.SMAX && strictly_positive(k1) return true;
        if o == ISD.SMIN && k1.bits != 0 && kb_is_negative(k1) return true;
        k0 := sd_compute_known_bits(dag, sd_op(dag, n, 0), depth + 1);
        if o == ISD.SMAX && strictly_positive(k0) return true;
        if o == ISD.SMIN && k0.bits != 0 && kb_is_negative(k0) return true;
        if k1.one != 0 && k0.one != 0 return true;
        return xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1) && xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
      case ISD.ROTL; #through; case ISD.ROTR; #through; case ISD.BITREVERSE; #through; case ISD.BSWAP; #through;
      case ISD.CTPOP; #through; case ISD.ABS; #through; case ISD.ABS_MIN_POISON;
        return xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
      case ISD.SRA; #through; case ISD.SRL;
        if dag.n_flags[n] & SDF_EXACT return xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
        vk := sd_compute_known_bits(dag, sd_op(dag, n, 0), depth + 1);
        if vk.bits != 0 && kb_is_negative(vk) return true;
        mc := kb_max_value(sd_compute_known_bits(dag, sd_op(dag, n, 1), depth + 1));
        if vk.bits != 0 && mc < cast(u64) vk.bits && (vk.one >> mc) != 0 return true;
      case ISD.UDIV; #through; case ISD.SDIV;
        // div exact can only produce a zero if the dividend is zero.
        if dag.n_flags[n] & SDF_EXACT return xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
      case ISD.ADD;
        if dag.n_flags[n] & SDF_NUW {
            if xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1) || xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1) return true;
        }
      case ISD.SUB;
        if xl_is_null_constant(dag, sd_op(dag, n, 0)) return xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1);
        // KnownBits::ne: some bit known to differ
        ka := sd_compute_known_bits(dag, sd_op(dag, n, 0), depth + 1);
        kb := sd_compute_known_bits(dag, sd_op(dag, n, 1), depth + 1);
        return ka.bits != 0 && ((ka.one & kb.zero) | (ka.zero & kb.one)) != 0;
      case ISD.MUL;
        if dag.n_flags[n] & (SDF_NSW | SDF_NUW) {
            if xl_is_known_never_zero(dag, sd_op(dag, n, 1), depth + 1) && xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1) return true;
        }
      case ISD.ZERO_EXTEND; #through; case ISD.SIGN_EXTEND;
        return xl_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
    }
    return sd_compute_known_bits(dag, op, depth).one != 0;
}

// SelectionDAG::isKnownToBeAPowerOfTwo (scalars)
xl_is_known_to_be_a_power_of_two :: (dag: *Sel_Dag, v: SDValue, or_zero := false, depth := 0) -> bool {
    if depth >= XL_SD_MAX_RECURSION_DEPTH return false;
    vt := sd_vt(dag, v);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return false;
    bits := cast(u32) mvt_size_in_bits(vt);
    if sd_vopc(dag, v) == ISD.Constant {
        x := dag.n_aux[v.node] & kb_mask(bits);
        return (or_zero && x == 0) || (x != 0 && (x & (x - 1)) == 0);
    }
    n := v.node;
    o := sd_vopc(dag, v);
    if o == {
      case ISD.AND;
        // Looking for `x & -x` pattern: x & -x is 0 for x == 0, a non-zero pow2 otherwise.
        for k: 0..1 {
            x := sd_op(dag, n, cast(u32) k); s := sd_op(dag, n, cast(u32) (1 - k));
            if sd_vopc(dag, s) == ISD.SUB && sd_op(dag, s.node, 1) == x && sd_masked_value_is_zero(dag, sd_op(dag, s.node, 0), kb_mask(bits), depth + 1)
                return or_zero || xl_is_known_never_zero(dag, x, depth);
        }
      case ISD.SHL;
        // A left-shift of a constant one will have exactly one bit set because shifting the bit off the end is undefined.
        if xl_is_one_constant(dag, sd_op(dag, n, 0)) return true;
        return (or_zero || xl_is_known_never_zero(dag, v, depth)) && xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 0), or_zero, depth + 1);
      case ISD.SRL;
        // A logical right-shift of a constant sign-bit will have exactly one bit set.
        c0 := sd_op(dag, n, 0);
        if sd_vopc(dag, c0) == ISD.Constant && (dag.n_aux[c0.node] & kb_mask(bits)) == (cast(u64) 1) << (bits - 1) return true;
        return (or_zero || xl_is_known_never_zero(dag, v, depth)) && xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 0), or_zero, depth + 1);
      case ISD.TRUNCATE;
        return (or_zero || xl_is_known_never_zero(dag, v, depth)) && xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 0), or_zero, depth + 1);
      case ISD.ROTL; #through; case ISD.ROTR; #through; case ISD.BSWAP; #through; case ISD.BITREVERSE; #through; case ISD.ZERO_EXTEND;
        return xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 0), or_zero, depth + 1);
      case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through; case ISD.UMAX;
        return xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 1), or_zero, depth + 1) && xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 0), or_zero, depth + 1);
      case ISD.SELECT; #through; case ISD.VSELECT;
        return xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 2), or_zero, depth + 1) && xl_is_known_to_be_a_power_of_two(dag, sd_op(dag, n, 1), or_zero, depth + 1);
    }
    // (the vector opcodes: not ported)
    return false;
}

// TargetLowering::isConstFalseVal (scalars: ZeroOrOne booleans)
xl_is_const_false_val :: (dag: *Sel_Dag, v: SDValue) -> bool {
    return sd_vopc(dag, v) == ISD.Constant && (dag.n_aux[v.node] & kb_mask(cast(u32) mvt_size_in_bits(sd_vt(dag, v)))) == 0;
}

// TargetLowering::isExtendedTrueVal (scalars: ZeroOrOne booleans)
xl_is_extended_true_val :: (dag: *Sel_Dag, c: SDValue, vt: MVT, sext: bool) -> bool {
    one := xl_is_one_constant(dag, c);
    if vt == .i1 return one;
    // An extended value of 1 is always true, unless its original type is i1, in which case it will be sign extended to -1.
    return (one && !sext) || (sext && sd_vt(dag, c) != .i1);
}

// foldSetCCWithRotate: (rot X, Y) ==/!= 0/-1 --> X ==/!= 0/-1, and the or-of-rotate form against 0
xl_fold_setcc_with_rotate :: (c: *Xl_Combiner, vt: MVT, n0: SDValue, n1: SDValue, cond: u32) -> SDValue {
    dag := c.dag;
    if cond != ISD.SETEQ && cond != ISD.SETNE return SD_NULL;
    is_zero := xl_is_null_constant(dag, n1);
    if !is_zero && !xl_is_all_ones_constant(dag, n1) return SD_NULL;
    rot_src :: (dag: *Sel_Dag, x: SDValue) -> SDValue {
        if sd_vopc(dag, x) == ISD.ROTL || sd_vopc(dag, x) == ISD.ROTR return sd_op(dag, x.node, 0);
        return SD_NULL;
    }
    r := rot_src(dag, n0);
    if !sd_is_null(r) return sd_get_setcc(dag, vt, r, n1, cond);
    // or (rot X, Y), Z ==/!= 0 --> (or X, Z) ==/!= 0
    op_vt := sd_vt(dag, n0);
    if sd_value_has_one_use(dag, n0) && sd_vopc(dag, n0) == ISD.OR && is_zero {
        r = rot_src(dag, sd_op(dag, n0.node, 0));
        if !sd_is_null(r) return sd_get_setcc(dag, vt, sd_get_node(dag, ISD.OR, op_vt, r, sd_op(dag, n0.node, 1)), n1, cond);
        r = rot_src(dag, sd_op(dag, n0.node, 1));
        if !sd_is_null(r) return sd_get_setcc(dag, vt, sd_get_node(dag, ISD.OR, op_vt, r, sd_op(dag, n0.node, 0)), n1, cond);
    }
    return SD_NULL;
}

// foldSetCCWithFunnelShift: fshl (or X, Y), X, C ==/!= 0 --> or (shl Y, C), X ==/!= 0 (and the mirrored form)
xl_fold_setcc_with_funnel_shift :: (c: *Xl_Combiner, vt: MVT, n0: SDValue, n1: SDValue, cond: u32) -> SDValue {
    dag := c.dag;
    if cond != ISD.SETEQ && cond != ISD.SETNE return SD_NULL;
    if !xl_is_null_constant(dag, n1) return SD_NULL;
    o := sd_vopc(dag, n0);
    if !sd_value_has_one_use(dag, n0) || (o != ISD.FSHL && o != ISD.FSHR) return SD_NULL;
    bits := cast(u64) xl_scalar_value_bits(dag, n0);
    ok, amt := xl_sh_const(dag, sd_op(dag, n0.node, 2));
    if !ok || bits == 0 return SD_NULL;
    sh := amt % bits;
    if sh == 0 return SD_NULL;
    // Canonicalize fshr as fshl to reduce pattern-matching.
    if o == ISD.FSHR sh = bits - sh;
    match_or :: (dag: *Sel_Dag, or: SDValue, other: SDValue) -> bool, SDValue, SDValue {
        if sd_vopc(dag, or) != ISD.OR || !sd_value_has_one_use(dag, or) return false, SD_NULL, SD_NULL;
        if sd_op(dag, or.node, 0) == other return true, sd_op(dag, or.node, 0), sd_op(dag, or.node, 1);
        if sd_op(dag, or.node, 1) == other return true, sd_op(dag, or.node, 1), sd_op(dag, or.node, 0);
        return false, SD_NULL, SD_NULL;
    }
    op_vt := sd_vt(dag, n0);
    sh_vt := sd_vt(dag, sd_op(dag, n0.node, 2));
    f0 := sd_op(dag, n0.node, 0); f1 := sd_op(dag, n0.node, 1);
    ok1, x1, y1 := match_or(dag, f0, f1);
    if ok1 {
        shift := sd_get_node(dag, ISD.SHL, op_vt, y1, sd_get_constant(dag, sh, sh_vt));
        return sd_get_setcc(dag, vt, sd_get_node(dag, ISD.OR, op_vt, shift, x1), n1, cond);
    }
    ok2, x2, y2 := match_or(dag, f1, f0);
    if ok2 {
        shift := sd_get_node(dag, ISD.SRL, op_vt, y2, sd_get_constant(dag, bits - sh, sh_vt));
        return sd_get_setcc(dag, vt, sd_get_node(dag, ISD.OR, op_vt, shift, x2), n1, cond);
    }
    return SD_NULL;
}

// simplifySetCCWithCTPOP
xl_simplify_setcc_with_ctpop :: (c: *Xl_Combiner, vt: MVT, n0: SDValue, c1: u64, cond: u32) -> SDValue {
    dag := c.dag; st := c.st;
    // Look through truncs that don't change the value of a ctpop.
    ctpop := n0;
    if sd_vopc(dag, n0) == ISD.TRUNCATE && sd_value_has_one_use(dag, n0) && !mvt_is_vector(vt) {
        inner_bits := cast(u64) xl_scalar_value_bits(dag, sd_op(dag, n0.node, 0));
        lg := cast(u64) (63 - xl_db_clz(inner_bits, 64));   // Log2_32
        if cast(u64) xl_scalar_value_bits(dag, n0) > lg ctpop = sd_op(dag, n0.node, 0);
    }
    if sd_vopc(dag, ctpop) != ISD.CTPOP || !sd_value_has_one_use(dag, ctpop) return SD_NULL;
    ctvt := sd_vt(dag, ctpop);
    ct_op := sd_op(dag, ctpop.node, 0);
    // Expand a power-of-2-or-zero comparison based on ctpop: (ctpop x) u< 2 -> (x & x-1) == 0, u> 1 -> != 0
    if cond == ISD.SETULT || cond == ISD.SETUGT {
        // (isCtpopFast for vectors; getCustomCtpopCost: 1)
        cost_limit: u64 = 1;
        if c1 > cost_limit + cast(u64) (ifx cond == ISD.SETULT then 1 else 0) return SD_NULL;
        if c1 == 0 && cond == ISD.SETULT return SD_NULL;   // This is handled elsewhere.
        passes := c1 - cast(u64) (ifx cond == ISD.SETULT then 1 else 0);
        neg_one := sd_get_all_ones_constant(dag, ctvt);
        result := ct_op;
        for i: 0..cast(s64) passes - 1 {
            add := sd_get_node(dag, ISD.ADD, ctvt, result, neg_one);
            result = sd_get_node(dag, ISD.AND, ctvt, result, add);
        }
        cc: u32 = ifx cond == ISD.SETULT then cast(u32) ISD.SETEQ else ISD.SETNE;
        return sd_get_setcc(dag, vt, result, sd_get_constant(dag, 0, ctvt), cc);
    }
    // Expand a power-of-2 comparison based on ctpop
    if (cond == ISD.SETEQ || cond == ISD.SETNE) && c1 == 1 {
        // Keep the CTPOP if it is cheap. (isCtpopFast: CTPOP is legal)
        if xl_is_operation_legal(st, ISD.CTPOP, ctvt) return SD_NULL;
        zero := sd_get_constant(dag, 0, ctvt);
        neg_one := sd_get_all_ones_constant(dag, ctvt);
        add := sd_get_node(dag, ISD.ADD, ctvt, ct_op, neg_one);
        if xl_is_known_never_zero(dag, ct_op) {
            // (ctpop x) ==/!= 1 --> (x & x-1) ==/!= 0
            and := sd_get_node(dag, ISD.AND, ctvt, ct_op, add);
            return sd_get_setcc(dag, vt, and, zero, cond);
        }
        // (ctpop x) == 1 --> (x ^ x-1) >  x-1; (ctpop x) != 1 --> (x ^ x-1) <= x-1
        xor := sd_get_node(dag, ISD.XOR, ctvt, ct_op, add);
        return sd_get_setcc(dag, vt, xor, add, ifx cond == ISD.SETEQ then cast(u32) ISD.SETUGT else ISD.SETULE);
    }
    return SD_NULL;
}

// optimizeSetCCOfSignedTruncationCheck: (add %x, (1 << (KeptBits-1))) srccond (1 << KeptBits) -> sext_inreg(%x) ==/!= %x
xl_optimize_setcc_of_signed_truncation_check :: (c: *Xl_Combiner, scc_vt: MVT, n0: SDValue, n1: SDValue, cond: u32) -> SDValue {
    dag := c.dag;
    if sd_vopc(dag, n1) != ISD.Constant || sd_vopc(dag, n0) != ISD.ADD return SD_NULL;
    c01 := sd_op(dag, n0.node, 1);
    if sd_vopc(dag, c01) != ISD.Constant return SD_NULL;
    x := sd_op(dag, n0.node, 0);
    xvt := sd_vt(dag, x);
    bits := cast(u32) mvt_size_in_bits(xvt);
    m := kb_mask(bits);
    i1 := dag.n_aux[n1.node] & m;
    new_cond: u32;
    if cond == ISD.SETULT new_cond = ISD.SETEQ;
    else if cond == ISD.SETULE { new_cond = ISD.SETEQ; i1 = (i1 + 1) & m; }
    else if cond == ISD.SETUGT { new_cond = ISD.SETNE; i1 = (i1 + 1) & m; }
    else if cond == ISD.SETUGE new_cond = ISD.SETNE;
    else return SD_NULL;
    i01 := dag.n_aux[c01.node] & m;
    pow2 :: (v: u64) -> bool { return v != 0 && (v & (v - 1)) == 0; }
    check :: (i1: u64, i01: u64) -> bool { return i1 > i01 && pow2(i1) && pow2(i01); }
    if !check(i1, i01) {
        // What if we invert constants? (and the target predicate)
        i1 = (~i1 + 1) & m; i01 = (~i01 + 1) & m;
        new_cond = xl_cc_inverse(new_cond, xvt);
        if !check(i1, i01) return SD_NULL;
    }
    // They are power-of-two, so which bit is set?
    kept_bits := cast(u32) xl_db_ctz(i1, 64);
    kept_bits_minus_one := cast(u32) xl_db_ctz(i01, 64);
    if kept_bits != kept_bits_minus_one + 1 return SD_NULL;
    // X86 shouldTransformSignedTruncationCheck: scalars, XVT and the kept type each i8/i16/i32/i64 (what MOVS supports)
    vt_ok :: (b: u32) -> bool { return b == 8 || b == 16 || b == 32 || b == 64; }
    if mvt_is_vector(xvt) || !vt_ok(bits) || !vt_ok(kept_bits) return SD_NULL;
    sext_in_reg := sd_get_node(dag, ISD.SIGN_EXTEND_INREG, xvt, x, sd_get_value_type(dag, mvt_get_integer_vt(kept_bits)));
    return sd_get_setcc(dag, scc_vt, sext_in_reg, x, new_cond);
}

// foldSetCCWithBinOp: (X op Y) ==/!= X --> Y ==/!= 0 and the related forms (op is add/sub/xor)
xl_fold_setcc_with_binop :: (c: *Xl_Combiner, vt: MVT, n0: SDValue, n1: SDValue, cond: u32) -> SDValue {
    dag := c.dag;
    bopc := sd_vopc(dag, n0);
    op_vt := sd_vt(dag, n0);
    x := sd_op(dag, n0.node, 0); y := sd_op(dag, n0.node, 1);
    // (X + Y) == X --> Y == 0; (X - Y) == X --> Y == 0; (X ^ Y) == X --> Y == 0
    if x == n1 return sd_get_setcc(dag, vt, y, sd_get_constant(dag, 0, op_vt), cond);
    if y != n1 return SD_NULL;
    // (X + Y) == Y --> X == 0; (X ^ Y) == Y --> X == 0
    if bopc == ISD.ADD || bopc == ISD.XOR return sd_get_setcc(dag, vt, x, sd_get_constant(dag, 0, op_vt), cond);
    // The shift would not be valid if the operands are boolean (i1).
    if !sd_value_has_one_use(dag, n0) || xl_scalar_value_bits(dag, n0) == 1 return SD_NULL;
    // (X - Y) == Y --> X == Y << 1
    one := sd_get_constant(dag, 1, xl_shift_amount_ty(op_vt));
    y_shl1 := sd_get_node(dag, ISD.SHL, sd_vt(dag, n1), y, one);
    xl_cmb_add(c, y_shl1.node);
    return sd_get_setcc(dag, vt, x, y_shl1, cond);
}

// foldSetCCWithAnd
xl_fold_setcc_with_and :: (c: *Xl_Combiner, vt: MVT, n0_in: SDValue, n1_in: SDValue, cond_in: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := n0_in; n1 := n1_in; cond := cond_in;
    if sd_vopc(dag, n1) == ISD.AND && sd_vopc(dag, n0) != ISD.AND { t := n0; n0 = n1; n1 = t; }
    op_vt := sd_vt(dag, n0);
    if sd_vopc(dag, n0) != ISD.AND || !mvt_is_integer(op_vt) || (cond != ISD.SETEQ && cond != ISD.SETNE) return SD_NULL;
    bits := cast(u32) xl_scalar_value_bits(dag, n0);
    // (X & Y) != 0 --> zextOrTrunc(X & Y) iff everything but LSB is known zero (ZeroOrOne booleans):
    if cond == ISD.SETNE && xl_is_null_constant(dag, n1) && !mvt_is_vector(op_vt) && bits <= 64 {
        if sd_masked_value_is_zero(dag, n0, kb_mask(bits) & ~cast(u64) 1) return sd_get_zext_or_trunc(dag, n0, vt);
    }
    // Try to eliminate a power-of-2 mask constant by converting to a signbit test in a narrow type that we can truncate to:
    // (i32 X & 32768) == 0 --> (trunc X to i16) >= 0; (i32 X & 32768) != 0 --> (trunc X to i16) < 0
    and_c := sd_op(dag, n0.node, 1);
    if sd_vopc(dag, and_c) == ISD.Constant && xl_is_null_constant(dag, n1) && xl_is_type_legal(st, op_vt) && sd_value_has_one_use(dag, n0) && bits <= 64 {
        av := dag.n_aux[and_c.node] & kb_mask(bits);
        if av != 0 && (av & (av - 1)) == 0 {
            active := cast(u32) (64 - xl_db_clz(av, 64));
            narrow_vt := mvt_get_integer_vt(active);
            if narrow_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_truncate_free_vt(op_vt, narrow_vt) && xl_is_type_legal(st, narrow_vt) {
                trunc := sd_get_zext_or_trunc(dag, sd_op(dag, n0.node, 0), narrow_vt);
                zero := sd_get_constant(dag, 0, narrow_vt);
                return sd_get_setcc(dag, vt, trunc, zero, ifx cond == ISD.SETEQ then cast(u32) ISD.SETGE else ISD.SETLT);
            }
        }
    }
    // Match (X & Y) == Y / (X & Y) != Y in any of their permutations:
    x, y: SDValue;
    if sd_op(dag, n0.node, 0) == n1 { x = sd_op(dag, n0.node, 1); y = sd_op(dag, n0.node, 0); }
    else if sd_op(dag, n0.node, 1) == n1 { x = sd_op(dag, n0.node, 0); y = sd_op(dag, n0.node, 1); }
    else return SD_NULL;
    zero := sd_get_constant(dag, 0, op_vt);
    // (X86 isXAndYEqZeroPreferableToXAndYEqY: scalars, or vectors with SETNE)
    if (!mvt_is_vector(op_vt) || cond != ISD.SETEQ) && xl_is_known_to_be_a_power_of_two(dag, y) {
        // Simplify X & Y == Y to X & Y != 0 if Y has exactly one bit set.
        cond = xl_cc_inverse(cond, op_vt);
        if !c.legal_operations || xl_is_cond_code_legal(st, cond, op_vt) return sd_get_setcc(dag, vt, n0, zero, cond);
    } else if sd_value_has_one_use(dag, n0) && mvt_is_scalar_integer(sd_vt(dag, y)) {
        // (X86 hasAndNotCompare: scalar integers) Bail out if the compare operand that we want to turn into a zero is
        // already a zero (otherwise, infinite loop).
        if xl_is_null_constant(dag, y) return SD_NULL;
        // Transform this into: ~X & Y == 0.
        saved := dag.cur_order;
        dag.cur_order = dag.n_order[x.node];
        not_x := sd_get_not(dag, x, op_vt);
        dag.cur_order = dag.n_order[n0.node];
        new_and := sd_get_node(dag, ISD.AND, op_vt, not_x, y);
        dag.cur_order = saved;
        return sd_get_setcc(dag, vt, new_and, zero, cond);
    }
    return SD_NULL;
}

// foldSetCCWithOr: (X | Y) ==/!= Y --> X & ~Y ==/!= 0
xl_fold_setcc_with_or :: (c: *Xl_Combiner, vt: MVT, n0_in: SDValue, n1_in: SDValue, cond: u32) -> SDValue {
    dag := c.dag;
    n0 := n0_in; n1 := n1_in;
    if sd_vopc(dag, n1) == ISD.OR && sd_vopc(dag, n0) != ISD.OR { t := n0; n0 = n1; n1 = t; }
    op_vt := sd_vt(dag, n0);
    if !sd_value_has_one_use(dag, n0) || !mvt_is_integer(op_vt) || (cond != ISD.SETEQ && cond != ISD.SETNE) return SD_NULL;
    if sd_vopc(dag, n0) != ISD.OR return SD_NULL;
    // (m_Or is commutative)
    x: SDValue;
    if sd_op(dag, n0.node, 1) == n1 x = sd_op(dag, n0.node, 0);
    else if sd_op(dag, n0.node, 0) == n1 x = sd_op(dag, n0.node, 1);
    else return SD_NULL;
    if !mvt_is_scalar_integer(sd_vt(dag, x)) return SD_NULL;   // (hasAndNotCompare)
    if xl_is_null_constant(dag, n1) return SD_NULL;
    saved := dag.cur_order;
    dag.cur_order = dag.n_order[n1.node];
    not_y := sd_get_not(dag, n1, op_vt);
    dag.cur_order = dag.n_order[n0.node];
    new_and := sd_get_node(dag, ISD.AND, op_vt, x, not_y);
    dag.cur_order = saved;
    return sd_get_setcc(dag, vt, new_and, sd_get_constant(dag, 0, op_vt), cond);
}

// TargetLowering::SimplifySetCC (scalars)
xl_simplify_setcc :: (c: *Xl_Combiner, vt: MVT, n0_in: SDValue, n1_in: SDValue, cond_in: u32, fold_booleans: bool) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := n0_in; n1 := n1_in; cond := cond_in;
    op_vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) || mvt_is_vector(op_vt) return SD_NULL;   // (vector setccs: not ported)
    before_legalize_ops := !c.legal_operations;
    before_legalize := c.level == .BeforeLegalizeTypes;
    // Constant fold or commute setcc.
    fold := sd_fold_setcc(dag, vt, n0, n1, cond);
    if !sd_is_null(fold) return fold;
    n0c := sd_vopc(dag, n0) == ISD.Constant;
    n1c := sd_vopc(dag, n1) == ISD.Constant;
    // Canonicalize toward having the constant on the RHS.
    swapped := sd_cc_swapped(cond);
    if n0c && !n1c && (before_legalize_ops || xl_is_cond_code_legal(st, swapped, op_vt)) return sd_get_setcc(dag, vt, n1, n0, swapped);
    // If we have a subtract with the same 2 non-constant operands as this setcc -- but in reverse order -- then try to
    // commute the operands of this setcc to match.
    if !n0c && !n1c && (before_legalize_ops || xl_is_cond_code_legal(st, swapped, op_vt)) {
        vts := sd_get_vt_list(dag, op_vt);
        if sd_get_node_if_exists(dag, ISD.SUB, vts, .[n1, n0]) != SD_NULL_NODE && sd_get_node_if_exists(dag, ISD.SUB, vts, .[n0, n1]) == SD_NULL_NODE
            return sd_get_setcc(dag, vt, n1, n0, swapped);
    }
    v := xl_fold_setcc_with_rotate(c, vt, n0, n1, cond);
    if !sd_is_null(v) return v;
    v = xl_fold_setcc_with_funnel_shift(c, vt, n0, n1, cond);
    if !sd_is_null(v) return v;
    is_int := mvt_is_integer(op_vt);
    bits := cast(u32) mvt_size_in_bits(op_vt);
    if is_int && bits > 64 return SD_NULL;   // (wider than 64 bits: not ported)
    all := kb_mask(bits);
    if n1c && is_int {
        c1 := dag.n_aux[n1.node] & all;
        // Optimize some CTPOP cases.
        v = xl_simplify_setcc_with_ctpop(c, vt, n0, c1, cond);
        if !sd_is_null(v) return v;
        // For equality to 0 of a no-wrap multiply, decompose and test each op:
        // X * Y == 0 --> (X == 0) || (Y == 0); X * Y != 0 --> (X != 0) && (Y != 0)
        if c1 == 0 && (cond == ISD.SETEQ || cond == ISD.SETNE) && sd_vopc(dag, n0) == ISD.MUL && sd_value_has_one_use(dag, n0) &&
           (dag.n_flags[n0.node] & (SDF_NUW | SDF_NSW)) && !xl_has_min_size(dag) {
            is_x_zero := sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), n1, cond);
            is_y_zero := sd_get_setcc(dag, vt, sd_op(dag, n0.node, 1), n1, cond);
            return sd_get_node(dag, ifx cond == ISD.SETEQ then cast(u32) ISD.OR else ISD.AND, vt, is_x_zero, is_y_zero);
        }
        // If the LHS is '(srl (ctlz x), 5)', the RHS is 0/1, and this is an equality comparison, then we're just
        // comparing whether X itself is zero.
        if sd_vopc(dag, n0) == ISD.SRL && (c1 == 0 || c1 == 1) && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.CTLZ && (bits & (bits - 1)) == 0 {
            ok, sh := xl_sh_const(dag, sd_op(dag, n0.node, 1));
            if ok && (cond == ISD.SETEQ || cond == ISD.SETNE) && sh == cast(u64) xl_db_ctz(cast(u64) bits, 64) {
                new_cond: u32 = ifx (c1 == 0) == (cond == ISD.SETEQ) then cast(u32) ISD.SETNE else ISD.SETEQ;
                return sd_get_setcc(dag, vt, sd_op(dag, sd_op(dag, n0.node, 0).node, 0), sd_get_constant(dag, 0, op_vt), new_cond);
            }
        }
    }
    // setcc X, 0, setlt/setne --> X (when X is all sign bits): needs ZeroOrNegativeOne booleans (vectors only on X86)
    if n1c && is_int {
        c1 := dag.n_aux[n1.node] & all;
        // (zext x) == C --> x == (trunc C); (sext x) == C --> x == (trunc C)
        if (cond == ISD.SETEQ || cond == ISD.SETNE) && before_legalize && sd_has_one_use(dag, n0.node) {
            min_bits := xl_value_bits(dag, n0);
            pre_ext := SD_NULL;
            signed := false;
            o0 := sd_vopc(dag, n0);
            if o0 == ISD.ZERO_EXTEND {
                min_bits = xl_value_bits(dag, sd_op(dag, n0.node, 0)); pre_ext = sd_op(dag, n0.node, 0);
            } else if o0 == ISD.AND {
                // DAGCombine turns costly ZExts into ANDs
                okc, cv := xl_sh_const(dag, sd_op(dag, n0.node, 1));
                cv &= all;
                if okc && cv != all && ((cv + 1) & cv) == 0 { min_bits = xl_db_ctz(~cv, 64); pre_ext = sd_op(dag, n0.node, 0); }
                else if okc && cv == all { min_bits = cast(s64) bits; }   // ((C+1) is 0 in APInt: not a power of 2)
            } else if o0 == ISD.SIGN_EXTEND {
                min_bits = xl_value_bits(dag, sd_op(dag, n0.node, 0)); pre_ext = sd_op(dag, n0.node, 0); signed = true;
            } else if o0 == ISD.LOAD && n0.res == 0 {
                et := sd_load_ext_type(dag, n0.node);
                if et == ISD.ZEXTLOAD { min_bits = cast(s64) mvt_size_in_bits(dag.n_mem_vt[n0.node]); pre_ext = n0; }
                else if et == ISD.SEXTLOAD { signed = true; min_bits = cast(s64) mvt_size_in_bits(dag.n_mem_vt[n0.node]); pre_ext = n0; }
            }
            // Figure out how many bits we need to preserve this constant.
            reqd_bits := ifx signed then xl_ssc_significant_bits(c1, bits) else cast(s64) bits - xl_db_clz(c1, cast(s64) bits);
            // Make sure we're not losing bits from the constant.
            if !sd_is_null(pre_ext) && min_bits > 0 && min_bits < cast(s64) bits && min_bits >= reqd_bits {
                min_vt := mvt_get_integer_vt(cast(u32) min_bits);
                if min_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_type_desirable_for_op(st, ISD.SETCC, min_vt) {
                    // Will get folded away.
                    trunc := sd_get_node(dag, ISD.TRUNCATE, min_vt, pre_ext);
                    if min_bits == 1 && c1 == 1
                        return sd_get_setcc(dag, vt, trunc, sd_get_constant(dag, 0, .i1), ifx cond == ISD.SETEQ then cast(u32) ISD.SETNE else ISD.SETEQ);
                    return sd_get_setcc(dag, vt, trunc, sd_get_constant(dag, c1 & kb_mask(cast(u32) min_bits), min_vt), cond);
                }
                // If truncating the setcc operands is not desirable, we can still simplify the expression in some cases:
                // setcc ([sz]ext (setcc x, y, cc)), 0, setne/seteq) -> setcc (x, y, cc / inv(cc)) and the 1 / -1 forms
                top := sd_op(dag, n0.node, 0);
                sext := o0 == ISD.SIGN_EXTEND;
                if sd_vt(dag, top) == .i1 && vt == .i1 && sd_vopc(dag, top) == ISD.SETCC && (o0 == ISD.ZERO_EXTEND || o0 == ISD.SIGN_EXTEND) &&
                   (xl_is_const_false_val(dag, n1) || xl_is_extended_true_val(dag, n1, sd_vt(dag, n0), sext)) {
                    inverse := (c1 == 0 && cond == ISD.SETEQ) || (c1 != 0 && cond == ISD.SETNE);
                    if !inverse return top;
                    inv := xl_cc_inverse(sd_cond_code(dag, sd_op(dag, top.node, 2)), sd_vt(dag, sd_op(dag, top.node, 0)));
                    return sd_get_setcc(dag, vt, sd_op(dag, top.node, 0), sd_op(dag, top.node, 1), inv);
                }
            }
        }
        // (If the LHS is '(and load, const)' with an RHS of 0, LLVM may shorten the load: not ported)
        o0 := sd_vopc(dag, n0);
        if o0 == ISD.ZERO_EXTEND {
            // If the LHS is a ZERO_EXTEND, perform the comparison on the input.
            in_size := cast(u32) xl_value_bits(dag, sd_op(dag, n0.node, 0));
            // If the comparison constant has bits in the upper part, the zero-extended value could never match.
            if in_size < bits && (c1 & ~kb_mask(in_size)) != 0 {
                neg := (c1 >> (bits - 1)) & 1;
                if cond == {
                  case ISD.SETUGT; #through; case ISD.SETUGE; #through; case ISD.SETEQ; return sd_get_constant(dag, 0, vt);
                  case ISD.SETULT; #through; case ISD.SETULE; #through; case ISD.SETNE; return sd_get_constant(dag, 1, vt);
                  // True if the sign bit of C1 is set.
                  case ISD.SETGT; #through; case ISD.SETGE; return sd_get_constant(dag, neg, vt);
                  // True if the sign bit of C1 isn't set.
                  case ISD.SETLT; #through; case ISD.SETLE; return sd_get_constant(dag, 1 - neg, vt);
                }
            }
            // Otherwise, we can perform the comparison with the low bits.
            if cond == ISD.SETEQ || cond == ISD.SETNE || cond == ISD.SETUGT || cond == ISD.SETUGE || cond == ISD.SETULT || cond == ISD.SETULE {
                new_vt := sd_vt(dag, sd_op(dag, n0.node, 0));
                if before_legalize_ops || (xl_is_operation_legal(st, ISD.SETCC, new_vt) && xl_is_cond_code_legal(st, cond, new_vt) &&
                                           xl_is_type_desirable_for_op(st, ISD.SETCC, new_vt)) {
                    new_setcc_vt := xl_setcc_result_type(st, new_vt);
                    new_const := sd_get_constant(dag, c1 & kb_mask(in_size), new_vt);
                    new_setcc := sd_get_setcc(dag, new_setcc_vt, sd_op(dag, n0.node, 0), new_const, cond);
                    // getBoolExtOrTrunc (ZeroOrOne booleans): zext or trunc
                    return sd_get_zext_or_trunc(dag, new_setcc, vt);
                }
            }
        } else if o0 == ISD.SIGN_EXTEND_INREG && (cond == ISD.SETEQ || cond == ISD.SETNE) {
            ext_src_ty := xl_db_vt_operand(dag, sd_op(dag, n0.node, 1));
            ext_src_bits := cast(u32) mvt_size_in_bits(ext_src_ty);
            ext_dst_ty := sd_vt(dag, n0);
            // If the constant doesn't fit into the number of bits for the source of the sign extension, it is
            // impossible for both sides to be equal.
            significant := cast(u32) xl_ssc_significant_bits(c1, bits);
            if significant > ext_src_bits return sd_get_bool_constant(dag, cond == ISD.SETNE, vt, op_vt);
            imm := kb_mask(ext_src_bits);
            zext_op := sd_get_node(dag, ISD.AND, ext_dst_ty, sd_op(dag, n0.node, 0), sd_get_constant(dag, imm, ext_dst_ty));
            xl_cmb_add(c, zext_op.node);
            // Otherwise, make this a use of a zext.
            return sd_get_setcc(dag, vt, zext_op, sd_get_constant(dag, c1 & imm, ext_dst_ty), cond);
        } else if (c1 == 0 || c1 == 1) && (cond == ISD.SETEQ || cond == ISD.SETNE) {
            // SETCC (X), [0|1], [EQ|NE]  -> X if X is known 0/1. i1 types are excluded as they are handled below whilst
            // checking for foldBooleans.
            if (o0 == ISD.SETCC || mvt_scalar_type(vt) != .i1) && xl_is_type_legal(st, vt) && mvt_size_in_bits(vt) <= mvt_size_in_bits(op_vt) &&
               sd_masked_value_is_zero(dag, n0, all & ~cast(u64) 1) {
                true_when_true := (cond == ISD.SETEQ) != (c1 != 1);
                if true_when_true return sd_get_node(dag, ISD.TRUNCATE, vt, n0);
                // Invert the condition.
                if o0 == ISD.SETCC {
                    cc := xl_cc_inverse(sd_cond_code(dag, sd_op(dag, n0.node, 2)), sd_vt(dag, sd_op(dag, n0.node, 0)));
                    if before_legalize_ops || xl_is_cond_code_legal(st, cc, sd_vt(dag, sd_op(dag, n0.node, 0)))
                        return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1), cc);
                }
            }
            if (o0 == ISD.XOR || (o0 == ISD.AND && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.XOR &&
                                  sd_op(dag, n0.node, 1) == sd_op(dag, sd_op(dag, n0.node, 0).node, 1))) && xl_is_one_constant(dag, sd_op(dag, n0.node, 1)) {
                // If this is (X^1) == 0/1, swap the RHS and eliminate the xor.  We can only do this if the top bits are
                // known zero.
                if sd_masked_value_is_zero(dag, n0, all & ~cast(u64) 1) {
                    val: SDValue;
                    if o0 == ISD.XOR val = sd_op(dag, n0.node, 0);
                    else val = sd_get_node(dag, ISD.AND, sd_vt(dag, n0), sd_op(dag, sd_op(dag, n0.node, 0).node, 0), sd_op(dag, n0.node, 1));   // ((X^1)&1)^1 -> X & 1
                    return sd_get_setcc(dag, vt, val, n1, ifx cond == ISD.SETEQ then cast(u32) ISD.SETNE else ISD.SETEQ);
                }
            } else if c1 == 1 {
                op0 := n0;
                if sd_vopc(dag, op0) == ISD.TRUNCATE op0 = sd_op(dag, op0.node, 0);
                if sd_vopc(dag, op0) == ISD.XOR && sd_vopc(dag, sd_op(dag, op0.node, 0)) == ISD.SETCC && sd_vopc(dag, sd_op(dag, op0.node, 1)) == ISD.SETCC {
                    // (xor (setcc), (setcc)) == / != 1 -> (setcc) != / == (setcc) (ZeroOrOne booleans)
                    return sd_get_setcc(dag, vt, sd_op(dag, op0.node, 0), sd_op(dag, op0.node, 1), ifx cond == ISD.SETEQ then cast(u32) ISD.SETNE else ISD.SETEQ);
                }
                if sd_vopc(dag, op0) == ISD.AND && xl_is_one_constant(dag, sd_op(dag, op0.node, 1)) {
                    // If this is (X&1) == / != 1, normalize it to (X&1) != / == 0.
                    ob := mvt_size_in_bits(sd_vt(dag, op0)); vb := mvt_size_in_bits(vt);
                    if ob > vb op0 = sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, op0.node, 0)), sd_get_constant(dag, 1, vt));
                    else if ob < vb op0 = sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.ANY_EXTEND, vt, sd_op(dag, op0.node, 0)), sd_get_constant(dag, 1, vt));
                    return sd_get_setcc(dag, vt, op0, sd_get_constant(dag, 0, sd_vt(dag, op0)), ifx cond == ISD.SETEQ then cast(u32) ISD.SETNE else ISD.SETEQ);
                }
                if sd_vopc(dag, op0) == ISD.AssertZext && xl_db_vt_operand(dag, sd_op(dag, op0.node, 1)) == .i1
                    return sd_get_setcc(dag, vt, op0, sd_get_constant(dag, 0, sd_vt(dag, op0)), ifx cond == ISD.SETEQ then cast(u32) ISD.SETNE else ISD.SETEQ);
            }
        }
        // icmp eq/ne (urem %x, %y), 0: iff %x has 0 or 1 bits set, and %y has at least 2 bits set, omit 'urem'
        if o0 == ISD.UREM && c1 == 0 && (cond == ISD.SETEQ || cond == ISD.SETNE) {
            xk := sd_compute_known_bits(dag, sd_op(dag, n0.node, 0));
            yk := sd_compute_known_bits(dag, sd_op(dag, n0.node, 1));
            popcnt :: (v: u64) -> s64 { n := 0; x := v; while x != 0 { x &= x - 1; n += 1; } return n; }
            if xk.bits != 0 && popcnt(~xk.zero & kb_mask(xk.bits)) == 1 && popcnt(yk.one) >= 2 return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), n1, cond);
        }
        // Fold set_cc seteq (ashr X, BW-1), -1 -> set_cc setlt X, 0 and setne -> setge
        if (cond == ISD.SETEQ || cond == ISD.SETNE) && o0 == ISD.SRA && c1 == all {
            ok, sh := xl_sh_const(dag, sd_op(dag, n0.node, 1));
            if ok && sh == cast(u64) bits - 1
                return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_get_constant(dag, 0, op_vt), ifx cond == ISD.SETEQ then cast(u32) ISD.SETLT else ISD.SETGE);
        }
        // fold (setcc (trunc x) c) -> (setcc x c)
        if o0 == ISD.TRUNCATE {
            fl := dag.n_flags[n0.node];
            signed_cc := sd_cc_is_signed(cond);
            unsigned_cc := cond == ISD.SETUGT || cond == ISD.SETUGE || cond == ISD.SETULT || cond == ISD.SETULE;
            new_vt := sd_vt(dag, sd_op(dag, n0.node, 0));
            if (((fl & SDF_NUW) && !signed_cc) || ((fl & SDF_NSW) && !unsigned_cc)) && xl_is_type_desirable_for_op(st, ISD.SETCC, new_vt) &&
               mvt_size_in_bits(new_vt) <= 64 {
                nb := cast(u32) mvt_size_in_bits(new_vt);
                nc := ifx (fl & SDF_NSW) && !unsigned_cc then (cast,no_check(u64) kb_sext_val(c1, bits)) & kb_mask(nb) else c1;
                return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_get_constant(dag, nc, new_vt), cond);
            }
        }
        v = xl_optimize_setcc_of_signed_truncation_check(c, vt, n0, n1, cond);
        if !sd_is_null(v) return v;
    }
    if n1c && is_int {
        c1 := dag.n_aux[n1.node] & all;
        opaque := sd_is_opaque(dag, n1.node);
        signed := sd_cc_is_signed(cond);
        sign_bit := (cast(u64) 1) << (bits - 1);
        min_val := ifx signed then sign_bit else 0;
        max_val := ifx signed then all ^ sign_bit else all;
        imm_ok :: (v: u64, bits: u32) -> bool { return xl_ssc_legal_icmp_imm(kb_sext_val(v, bits)); }
        // Canonicalize GE/LE comparisons to use GT/LT comparisons.
        if cond == ISD.SETGE || cond == ISD.SETUGE {
            // X >= MIN --> true
            if c1 == min_val return sd_get_bool_constant(dag, true, vt, op_vt);
            // X >= C0 --> X > (C0 - 1)
            cm := (c1 - 1) & all;
            new_cc: u32 = ifx cond == ISD.SETGE then cast(u32) ISD.SETGT else ISD.SETUGT;
            if (before_legalize_ops || xl_is_cond_code_legal(st, new_cc, op_vt)) && (!opaque || imm_ok(cm, bits))
                return sd_get_setcc(dag, vt, n0, sd_get_constant(dag, cm, sd_vt(dag, n1)), new_cc);
        }
        if cond == ISD.SETLE || cond == ISD.SETULE {
            // X <= MAX --> true
            if c1 == max_val return sd_get_bool_constant(dag, true, vt, op_vt);
            // X <= C0 --> X < (C0 + 1)
            cp := (c1 + 1) & all;
            new_cc: u32 = ifx cond == ISD.SETLE then cast(u32) ISD.SETLT else ISD.SETULT;
            if (before_legalize_ops || xl_is_cond_code_legal(st, new_cc, op_vt)) && (!opaque || imm_ok(cp, bits))
                return sd_get_setcc(dag, vt, n0, sd_get_constant(dag, cp, sd_vt(dag, n1)), new_cc);
        }
        if cond == ISD.SETLT || cond == ISD.SETULT {
            if c1 == min_val return sd_get_bool_constant(dag, false, vt, op_vt);   // X < MIN --> false
            // Canonicalize setlt X, Max --> setne X, Max
            if c1 == max_val return sd_get_setcc(dag, vt, n0, n1, ISD.SETNE);
            // If we have setult X, 1, turn it into seteq X, 0
            if c1 == ((min_val + 1) & all) return sd_get_setcc(dag, vt, n0, sd_get_constant(dag, min_val, op_vt), ISD.SETEQ);
        }
        if cond == ISD.SETGT || cond == ISD.SETUGT {
            if c1 == max_val return sd_get_bool_constant(dag, false, vt, op_vt);   // X > MAX --> false
            // Canonicalize setgt X, Min --> setne X, Min
            if c1 == min_val return sd_get_setcc(dag, vt, n0, n1, ISD.SETNE);
            // If we have setugt X, Max-1, turn it into seteq X, Max
            if c1 == ((max_val - 1) & all) return sd_get_setcc(dag, vt, n0, sd_get_constant(dag, max_val, op_vt), ISD.SETEQ);
        }
        if cond == ISD.SETEQ || cond == ISD.SETNE {
            // (X & (C l>>/<< Y)) ==/!= 0  -->  ((X <</l>> Y) & C) ==/!= 0  (xl_combine.jai)
            if c1 == 0 {
                r := xl_optimize_setcc_by_hoisting_and_by_const_from_logical_shift(c, vt, n0, n1, cond);
                if !sd_is_null(r) return r;
            }
            // For all/any comparisons, replace or(x,shl(y,bw/2)) with and/or(x,y).
            cmp_zero := c1 == 0;
            cmp_neg_one := c1 == all;
            if (cmp_zero || cmp_neg_one) && sd_value_has_one_use(dag, n0) {
                is_concat :: (dag: *Sel_Dag, v: SDValue) -> bool, SDValue, SDValue {
                    elt_bits := cast(u32) xl_scalar_value_bits(dag, v);
                    if sd_vopc(dag, v) != ISD.OR || (elt_bits % 2) != 0 || elt_bits > 64 return false, SD_NULL, SD_NULL;
                    lhs := sd_op(dag, v.node, 0); rhs := sd_op(dag, v.node, 1);
                    hi_bits := kb_mask(elt_bits) & ~kb_mask(elt_bits / 2);
                    // Unshifted element must have zero upperbits.
                    if sd_vopc(dag, rhs) == ISD.SHL {
                        okr, rs := xl_sh_const(dag, sd_op(dag, rhs.node, 1));
                        if okr && rs == cast(u64) (elt_bits / 2) && sd_masked_value_is_zero(dag, lhs, hi_bits) return true, lhs, sd_op(dag, rhs.node, 0);
                    }
                    if sd_vopc(dag, lhs) == ISD.SHL {
                        okl, ls := xl_sh_const(dag, sd_op(dag, lhs.node, 1));
                        if okl && ls == cast(u64) (elt_bits / 2) && sd_masked_value_is_zero(dag, rhs, hi_bits) return true, rhs, sd_op(dag, lhs.node, 0);
                    }
                    return false, SD_NULL, SD_NULL;
                }
                merge_concat :: (dag: *Sel_Dag, lo: SDValue, hi: SDValue, op_vt: MVT, vt: MVT, bits: u32, cmp_zero: bool, cond: u32) -> SDValue {
                    hi_bits := kb_mask(bits) & ~kb_mask(bits / 2);
                    lo_bits := sd_get_constant(dag, ~hi_bits & kb_mask(bits), op_vt);
                    hi_mask := sd_get_node(dag, ISD.AND, op_vt, hi, lo_bits);
                    new_n0 := sd_get_node(dag, ifx cmp_zero then cast(u32) ISD.OR else ISD.AND, op_vt, lo, hi_mask);
                    new_n1 := ifx cmp_zero then sd_get_constant(dag, 0, op_vt) else lo_bits;
                    return sd_get_setcc(dag, vt, new_n0, new_n1, cond);
                }
                okc, lo, hi := is_concat(dag, n0);
                if okc return merge_concat(dag, lo, hi, op_vt, vt, bits, cmp_zero, cond);
                if sd_vopc(dag, n0) == ISD.AND || sd_vopc(dag, n0) == ISD.OR {
                    ok0, lo0, hi0 := is_concat(dag, sd_op(dag, n0.node, 0));
                    ok1, lo1, hi1 := is_concat(dag, sd_op(dag, n0.node, 1));
                    if ok0 && ok1 {
                        o := sd_vopc(dag, n0);
                        return merge_concat(dag, sd_get_node(dag, o, op_vt, lo0, lo1), sd_get_node(dag, o, op_vt, hi0, hi1), op_vt, vt, bits, cmp_zero, cond);
                    }
                }
            }
        }
        // If we have "setcc X, C0", check to see if we can shrink the immediate by changing cc.
        // SETUGT X, SINTMAX -> SETLT X, 0; SETUGE X, SINTMIN -> SETLT X, 0
        if (cond == ISD.SETUGT && c1 == (all >> 1)) || (cond == ISD.SETUGE && c1 == sign_bit)
            return sd_get_setcc(dag, vt, n0, sd_get_constant(dag, 0, sd_vt(dag, n1)), ISD.SETLT);
        // SETULT X, SINTMIN -> SETGT X, -1; SETULE X, SINTMAX -> SETGT X, -1
        if (cond == ISD.SETULT && c1 == sign_bit) || (cond == ISD.SETULE && c1 == (all >> 1))
            return sd_get_setcc(dag, vt, n0, sd_get_all_ones_constant(dag, sd_vt(dag, n1)), ISD.SETGT);
    }
    // Back to non-vector simplifications.
    if n1c && is_int {
        c1 := dag.n_aux[n1.node] & all;
        sh_val_ty := sd_vt(dag, n0);
        // Fold bit comparisons when we can (ZeroOrOne booleans for scalars).
        if (cond == ISD.SETEQ || cond == ISD.SETNE) && (vt == sh_val_ty || (xl_is_type_legal(st, vt) && mvt_size_in_bits(vt) <= mvt_size_in_bits(sh_val_ty))) &&
           sd_vopc(dag, n0) == ISD.AND {
            ok, and_rhs := xl_sh_const(dag, sd_op(dag, n0.node, 1));
            and_rhs &= all;
            if ok {
                if cond == ISD.SETNE && c1 == 0 {
                    // (X & 8) != 0  -->  (X & 8) >> 3, if the AND RHS is a single bit.
                    if and_rhs != 0 && (and_rhs & (and_rhs - 1)) == 0 {
                        sh_ct := cast(u64) xl_db_ctz(and_rhs, 64);
                        return sd_get_node(dag, ISD.TRUNCATE, vt, sd_get_node(dag, ISD.SRL, sh_val_ty, n0, sd_get_constant(dag, sh_ct, xl_shift_amount_ty(sh_val_ty))));
                    }
                } else if cond == ISD.SETEQ && c1 == and_rhs {
                    // (X & 8) == 8  -->  (X & 8) >> 3, if C1 is a single bit.
                    if c1 != 0 && (c1 & (c1 - 1)) == 0 {
                        sh_ct := cast(u64) xl_db_ctz(c1, 64);
                        return sd_get_node(dag, ISD.TRUNCATE, vt, sd_get_node(dag, ISD.SRL, sh_val_ty, n0, sd_get_constant(dag, sh_ct, xl_shift_amount_ty(sh_val_ty))));
                    }
                }
            }
        }
        if !xl_ssc_legal_icmp_imm(kb_sext_val(c1, bits)) {
            if (cond == ISD.SETEQ || cond == ISD.SETNE) && sd_vopc(dag, n0) == ISD.AND && sd_value_has_one_use(dag, n0) {
                // (X & -256) == 256 -> (X >> 8) == 1
                ok, and_rhs := xl_sh_const(dag, sd_op(dag, n0.node, 1));
                and_rhs &= all;
                neg := (~and_rhs + 1) & all;
                if ok && and_rhs != 0 && neg != 0 && (neg & (neg - 1)) == 0 && (c1 & ~and_rhs) == 0 {
                    shift_bits := cast(u64) xl_db_ctz(and_rhs, 64);
                    // If using an unsigned shift doesn't yield a legal compare immediate, try using sra instead.
                    new_c := c1 >> shift_bits;
                    if !xl_ssc_legal_icmp_imm(kb_sext_val(new_c, bits)) {
                        signed_c := kb_sext_val(c1, bits) >> cast(s64) shift_bits;
                        if xl_ssc_legal_icmp_imm(signed_c) {
                            shift := sd_get_node(dag, ISD.SRA, sh_val_ty, sd_op(dag, n0.node, 0), sd_get_constant(dag, shift_bits, xl_shift_amount_ty(sh_val_ty)));
                            return sd_get_setcc(dag, vt, shift, sd_get_constant(dag, (cast,no_check(u64) signed_c) & all, sh_val_ty), cond);
                        }
                    }
                    shift := sd_get_node(dag, ISD.SRL, sh_val_ty, sd_op(dag, n0.node, 0), sd_get_constant(dag, shift_bits, xl_shift_amount_ty(sh_val_ty)));
                    return sd_get_setcc(dag, vt, shift, sd_get_constant(dag, new_c, sh_val_ty), cond);
                }
            } else if cond == ISD.SETULT || cond == ISD.SETUGE || cond == ISD.SETULE || cond == ISD.SETUGT {
                adj_one := cond == ISD.SETULE || cond == ISD.SETUGT;
                // X <  0x100000000 -> (X >> 32) <  1; X >= 0x100000000 -> (X >> 32) >= 1
                // X <= 0x0ffffffff -> (X >> 32) <  1; X >  0x0ffffffff -> (X >> 32) >= 1
                shift_bits: u64;
                new_c := c1;
                new_cond := cond;
                if adj_one {
                    shift_bits = cast(u64) xl_db_ctz(~c1, 64);
                    new_c = (new_c + 1) & all;
                    new_cond = ifx cond == ISD.SETULE then cast(u32) ISD.SETULT else ISD.SETUGE;
                } else shift_bits = cast(u64) xl_db_ctz(c1, cast(s64) bits);
                if shift_bits >= cast(u64) bits new_c = 0; else new_c >>= shift_bits;
                if shift_bits != 0 && xl_ssc_legal_icmp_imm(kb_sext_val(new_c, bits)) {
                    shift := sd_get_node(dag, ISD.SRL, sh_val_ty, n0, sd_get_constant(dag, shift_bits, xl_shift_amount_ty(sh_val_ty)));
                    return sd_get_setcc(dag, vt, shift, sd_get_constant(dag, new_c, sh_val_ty), new_cond);
                }
            }
        }
    }
    if sd_vopc(dag, n0) != ISD.ConstantFP && sd_vopc(dag, n1) == ISD.ConstantFP {
        // Otherwise, we know the RHS is not a NaN. Prefer SETO(x,x) / SETUO(x,x) to comparing with 0.0.
        if cond == ISD.SETO || cond == ISD.SETUO return sd_get_setcc(dag, vt, n0, n0, cond);
        // setcc (fneg x), C -> setcc swap(pred) x, -C
        if sd_vopc(dag, n0) == ISD.FNEG {
            swap_cond := sd_cc_swapped(cond);
            if before_legalize_ops || xl_is_cond_code_legal(st, swap_cond, op_vt) {
                neg_n1 := sd_get_node(dag, ISD.FNEG, op_vt, n1);
                return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), neg_n1, swap_cond);
            }
        }
        // (setueq/setoeq X, (fabs Inf) -> is_fpclass X, fcInf: IS_FPCLASS is not legal or custom for X86 scalars)
        // If the condition is not legal, see if we can find an equivalent one which is legal.
        if !xl_is_cond_code_legal(st, cond, op_vt) {
            // If the comparison was an awkward floating-point == or != and one of the comparison operands is infinity
            // or negative infinity, convert the condition to a less-awkward <= or >=.
            okf, fb := xl_fp_constant_bits(dag, n1);
            is_inf, is_neg := xl_ssc_fp_inf(fb, op_vt);
            is_inf &= okf;
            if is_inf {
                new_cond: u32 = ISD.SETCC_INVALID;
                if cond == {
                  case ISD.SETOEQ; new_cond = ifx is_neg then cast(u32) ISD.SETOLE else ISD.SETOGE;
                  case ISD.SETUEQ; new_cond = ifx is_neg then cast(u32) ISD.SETULE else ISD.SETUGE;
                  case ISD.SETUNE; new_cond = ifx is_neg then cast(u32) ISD.SETUGT else ISD.SETULT;
                  case ISD.SETONE; new_cond = ifx is_neg then cast(u32) ISD.SETOGT else ISD.SETOLT;
                }
                if new_cond != ISD.SETCC_INVALID && xl_is_cond_code_legal(st, new_cond, op_vt) return sd_get_setcc(dag, vt, n0, n1, new_cond);
            }
        }
    }
    if n0 == n1 && !is_int {
        // FP: isTrueWhenEqual / getUnorderedFlavor
        eq_true := (cond & 1) != 0;   // ISD::isTrueWhenEqual
        uof := (cond >> 3) & 3;       // ISD::getUnorderedFlavor
        if uof == 2 return sd_get_bool_constant(dag, eq_true, vt, op_vt);   // FP operators that are undefined on NaNs.
        if uof == cast(u32) eq_true return sd_get_bool_constant(dag, eq_true, vt, op_vt);
        // Otherwise, we can't fold it.  However, we can simplify it to SETUO/SETO if it is not already.
        new_cond: u32 = ifx uof == 0 then cast(u32) ISD.SETO else ISD.SETUO;
        if new_cond != cond && (before_legalize_ops || xl_is_cond_code_legal(st, new_cond, op_vt)) return sd_get_setcc(dag, vt, n0, n1, new_cond);
    }
    signed_cc := sd_cc_is_signed(cond);
    unsigned_cc := cond == ISD.SETUGT || cond == ISD.SETUGE || cond == ISD.SETULT || cond == ISD.SETULE;
    // ~X > ~Y --> Y > X; ~X < ~Y --> Y < X; ~X < C --> X > ~C; ~X > C --> X < ~C
    if (signed_cc || unsigned_cc) && is_int {
        if xl_db_is_bitwise_not(dag, n0) {
            if xl_db_is_bitwise_not(dag, n1) return sd_get_setcc(dag, vt, sd_op(dag, n1.node, 0), sd_op(dag, n0.node, 0), cond);
            is_ci :: (dag: *Sel_Dag, v: SDValue) -> bool { return (sd_vopc(dag, v) == ISD.Constant && !sd_is_opaque(dag, v.node)) || sd_is_foldable_global_address(dag, v); }
            if is_ci(dag, n1) && !is_ci(dag, sd_op(dag, n0.node, 0)) {
                not := sd_get_not(dag, n1, op_vt);
                return sd_get_setcc(dag, vt, not, sd_op(dag, n0.node, 0), cond);
            }
        }
    }
    if (cond == ISD.SETEQ || cond == ISD.SETNE) && is_int {
        o0 := sd_vopc(dag, n0);
        if o0 == ISD.ADD || o0 == ISD.SUB || o0 == ISD.XOR {
            // Simplify (X+Y) == (X+Z) -->  Y == Z
            if o0 == sd_vopc(dag, n1) {
                if sd_op(dag, n0.node, 0) == sd_op(dag, n1.node, 0) return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 1), sd_op(dag, n1.node, 1), cond);
                if sd_op(dag, n0.node, 1) == sd_op(dag, n1.node, 1) return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_op(dag, n1.node, 0), cond);
                if sd_is_commutative_binop(o0) {
                    // If X op Y == Y op X, try other combinations.
                    if sd_op(dag, n0.node, 0) == sd_op(dag, n1.node, 1) return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 1), sd_op(dag, n1.node, 0), cond);
                    if sd_op(dag, n0.node, 1) == sd_op(dag, n1.node, 0) return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_op(dag, n1.node, 1), cond);
                }
            }
            // If RHS is a legal immediate value for a compare instruction, we need to be careful about increasing
            // register pressure needlessly.
            legal_rhs_imm := false;
            if n1c {
                rhsc := dag.n_aux[n1.node] & all;
                okl, lhsr := xl_sh_const(dag, sd_op(dag, n0.node, 1));
                if okl && sd_vopc(dag, sd_op(dag, n0.node, 1)) == ISD.Constant {
                    // Turn (X+C1) == C2 --> X == C2-C1
                    if o0 == ISD.ADD && sd_has_one_use(dag, n0.node)
                        return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_get_constant(dag, (rhsc - lhsr) & all, op_vt), cond);
                    // Turn (X^C1) == C2 --> X == C1^C2
                    if o0 == ISD.XOR && sd_has_one_use(dag, n0.node)
                        return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_get_constant(dag, (lhsr ^ rhsc) & all, op_vt), cond);
                }
                // Turn (C1-X) == C2 --> X == C1-C2
                oks, subc := xl_sh_const(dag, sd_op(dag, n0.node, 0));
                if oks && o0 == ISD.SUB && sd_has_one_use(dag, n0.node)
                    return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 1), sd_get_constant(dag, (subc - rhsc) & all, op_vt), cond);
                // Could RHSC fold directly into a compare?
                legal_rhs_imm = xl_ssc_legal_icmp_imm(kb_sext_val(rhsc, bits));
            }
            // (X+Y) == X --> Y == 0 and similar folds. Don't do this if X is an immediate that can fold into a cmp
            // instruction and X+Y has other uses.
            if !legal_rhs_imm || sd_value_has_one_use(dag, n0) {
                v = xl_fold_setcc_with_binop(c, vt, n0, n1, cond);
                if !sd_is_null(v) return v;
            }
        }
        o1 := sd_vopc(dag, n1);
        if o1 == ISD.ADD || o1 == ISD.SUB || o1 == ISD.XOR {
            v = xl_fold_setcc_with_binop(c, vt, n1, n0, cond);
            if !sd_is_null(v) return v;
        }
        v = xl_fold_setcc_with_and(c, vt, n0, n1, cond);
        if !sd_is_null(v) return v;
        v = xl_fold_setcc_with_or(c, vt, n0, n1, cond);
        if !sd_is_null(v) return v;
    }
    // Fold remainder of division by a constant.
    o0r := sd_vopc(dag, n0);
    if (o0r == ISD.UREM || o0r == ISD.SREM) && sd_value_has_one_use(dag, n0) && (cond == ISD.SETEQ || cond == ISD.SETNE) {
        // When division is cheap or optimizing for minimum size, fall through to DIVREM creation by skipping this fold.
        // (X86 isIntDivCheap: minsize and a scalar type)
        if !xl_has_min_size(dag) {
            folded := ifx o0r == ISD.UREM then xl_build_urem_eq_fold(c, vt, n0, n1, cond) else xl_build_srem_eq_fold(c, vt, n0, n1, cond);
            if !sd_is_null(folded) return folded;
        }
    }
    // Fold away ALL boolean setcc's.
    if mvt_scalar_type(op_vt) == .i1 && fold_booleans {
        temp: SDValue;
        if cond == {
          case ISD.SETEQ;   // X == Y  -> ~(X^Y)
            temp = sd_get_node(dag, ISD.XOR, op_vt, n0, n1);
            n0 = sd_get_not(dag, temp, op_vt);
            xl_cmb_add(c, temp.node);
          case ISD.SETNE;   // X != Y   -->  (X^Y)
            n0 = sd_get_node(dag, ISD.XOR, op_vt, n0, n1);
          case ISD.SETGT; #through; case ISD.SETULT;   // ~X & Y
            temp = sd_get_not(dag, n0, op_vt);
            n0 = sd_get_node(dag, ISD.AND, op_vt, n1, temp);
            xl_cmb_add(c, temp.node);
          case ISD.SETLT; #through; case ISD.SETUGT;   // ~Y & X
            temp = sd_get_not(dag, n1, op_vt);
            n0 = sd_get_node(dag, ISD.AND, op_vt, n0, temp);
            xl_cmb_add(c, temp.node);
          case ISD.SETULE; #through; case ISD.SETGE;   // ~X | Y
            temp = sd_get_not(dag, n0, op_vt);
            n0 = sd_get_node(dag, ISD.OR, op_vt, n1, temp);
            xl_cmb_add(c, temp.node);
          case ISD.SETUGE; #through; case ISD.SETLE;   // ~Y | X
            temp = sd_get_not(dag, n1, op_vt);
            n0 = sd_get_node(dag, ISD.OR, op_vt, n0, temp);
          case; return SD_NULL;
        }
        if mvt_scalar_type(vt) != .i1 {
            xl_cmb_add(c, n0.node);
            // getExtendForContent(ZeroOrOne) = ZERO_EXTEND
            n0 = sd_get_node(dag, ISD.ZERO_EXTEND, vt, n0);
        }
        return n0;
    }
    // Fold (setcc (trunc x) (trunc y)) -> (setcc x y)
    if sd_vopc(dag, n0) == ISD.TRUNCATE && sd_vopc(dag, n1) == ISD.TRUNCATE && sd_vt(dag, sd_op(dag, n0.node, 0)) == sd_vt(dag, sd_op(dag, n1.node, 0)) {
        f0 := dag.n_flags[n0.node]; f1 := dag.n_flags[n1.node];
        if ((!signed_cc && (f0 & SDF_NUW) && (f1 & SDF_NUW)) || (!unsigned_cc && (f0 & SDF_NSW) && (f1 & SDF_NSW))) &&
           xl_is_type_desirable_for_op(st, ISD.SETCC, sd_vt(dag, sd_op(dag, n0.node, 0)))
            return sd_get_setcc(dag, vt, sd_op(dag, n0.node, 0), sd_op(dag, n1.node, 0), cond);
    }
    // (Fold (setcc (sub nsw a, b), zero, s??): vectors only)
    // Could not fold it.
    return SD_NULL;
}

// is the FP constant +-infinity? (APFloat::isInfinity / isNegative of a ConstantFP's bits)
xl_ssc_fp_inf :: (b: u64, vt: MVT) -> bool, bool {
    if vt == .f32 { x := b & 0xFFFF_FFFF; return (x & 0x7FFF_FFFF) == 0x7F80_0000, (x >> 31) != 0; }
    if vt == .f64 return (b & 0x7FFF_FFFF_FFFF_FFFF) == 0x7FF0_0000_0000_0000, (b >> 63) != 0;
    return false, false;
}

// DAGCombiner::rebuildSetCC: recreate a SETCC for a BRCOND user from an SRL of a single-bit AND or from an XOR
xl_rebuild_setcc :: (c: *Xl_Combiner, n_in: SDValue) -> SDValue {
    dag := c.dag; st := c.st;
    n := n_in;
    if sd_vopc(dag, n) == ISD.SRL || (sd_vopc(dag, n) == ISD.TRUNCATE && sd_value_has_one_use(dag, sd_op(dag, n.node, 0)) && sd_vopc(dag, sd_op(dag, n.node, 0)) == ISD.SRL) {
        // Look pass the truncate.
        if sd_vopc(dag, n) == ISD.TRUNCATE n = sd_op(dag, n.node, 0);
        // (srl (and a, 2), 1) -> (setcc (and a, 2), 0, ne) when the AND constant has one bit set and the SRL constant
        // is its log2.
        op0 := sd_op(dag, n.node, 0); op1 := sd_op(dag, n.node, 1);
        if sd_vopc(dag, op0) == ISD.AND && sd_vopc(dag, op1) == ISD.Constant {
            ok, and_c := xl_sh_const(dag, sd_op(dag, op0.node, 1));
            vb := cast(u32) xl_scalar_value_bits(dag, op0);
            and_c &= kb_mask(vb);
            if ok && sd_vopc(dag, sd_op(dag, op0.node, 1)) == ISD.Constant && and_c != 0 && (and_c & (and_c - 1)) == 0 && dag.n_aux[op1.node] == cast(u64) xl_db_ctz(and_c, 64)
                return sd_get_setcc(dag, xl_setcc_result_type(st, sd_vt(dag, op0)), op0, sd_get_constant(dag, 0, sd_vt(dag, op0)), ISD.SETNE);
        }
    }
    // Transform (brcond (xor x, y)) -> (brcond (setcc, x, y, ne)); (brcond (xor (xor x, y), -1)) -> (setcc x, y, eq)
    if sd_vopc(dag, n) == ISD.XOR {
        // Because we may call this on a speculatively constructed SimplifiedSetCC Node, we need to simplify this node
        // first.
        guard := 0;
        while sd_vopc(dag, n) == ISD.XOR && guard < 16 {
            guard += 1;
            tmp := xl_visit_xor(c, n.node);
            // No simplification done.
            if sd_is_null(tmp) break;
            // Returning N is form in-visit replacement that may invalidated N.
            if tmp.node == n.node { if dag.n_opc[n.node] == ISD.DELETED_NODE return SD_NULL; }
            else n = tmp;   // Node simplified. Try simplifying again.
        }
        if sd_vopc(dag, n) != ISD.XOR return n;
        op0 := sd_op(dag, n.node, 0); op1 := sd_op(dag, n.node, 1);
        if sd_vopc(dag, op0) != ISD.SETCC && sd_vopc(dag, op1) != ISD.SETCC {
            equal := false;
            // (brcond (xor (xor x, y), -1)) -> (brcond (setcc x, y, eq))
            if xl_db_is_bitwise_not(dag, n) && sd_value_has_one_use(dag, op0) && sd_vopc(dag, op0) == ISD.XOR && sd_vt(dag, op0) == .i1 {
                n = op0;
                op0 = sd_op(dag, n.node, 0); op1 = sd_op(dag, n.node, 1);
                equal = true;
            }
            setcc_vt := sd_vt(dag, n);
            if c.legal_types setcc_vt = xl_setcc_result_type(st, setcc_vt);
            // Avoid this transformation if it would introduce illegal operations post-legalization.
            cc: u32 = ifx equal then cast(u32) ISD.SETEQ else ISD.SETNE;
            if !c.legal_operations || xl_is_cond_code_legal(st, cc, sd_vt(dag, op0)) {
                saved := dag.cur_order; dag.cur_order = dag.n_order[n.node]; defer dag.cur_order = saved;
                return sd_get_setcc(dag, setcc_vt, op0, op1, cc);
            }
        }
    }
    return SD_NULL;
}

// X86TargetLowering::preferedOpcodeForCmpEqPiecesOfOperand (scalars)
xl_x86_prefered_opcode_for_cmp_eq_pieces :: (st: *X86_Lowering, vt: MVT, shift_opc: u32, may_transform_rotate: bool, amt: u64, and_mask: u64, has_mask: bool) -> u32 {
    if !mvt_is_integer(vt) || mvt_is_vector(vt) return shift_opc;
    // For scalar, if we have bmi prefer rotate for rorx. Otherwise prefer rotate unless we have a zext mask+shr.
    prefer_rotate := st_hasBMI2(st);
    if !prefer_rotate {
        mask_bits := cast(u64) mvt_size_in_bits(vt) - amt;
        prefer_rotate = mask_bits != 8 && mask_bits != 16 && mask_bits != 32;
    }
    if shift_opc == ISD.SHL || shift_opc == ISD.SRL {
        if prefer_rotate && may_transform_rotate return ISD.ROTL;
        bits := cast(u32) mvt_size_in_bits(vt);
        // See if the beneficial to swap shift type.
        if shift_opc == ISD.SHL {
            // If the current setup has imm64 mask, then inverse will have at least imm32 mask (or be zext i32 -> i64).
            if vt == .i64 return ifx xl_ssc_significant_bits(and_mask, bits) > 32 then cast(u32) ISD.SRL else shift_opc;
            // We can only benefit if req at least 7-bit for the mask. We don't want to replace shl of 1,2,3 as they can
            // be implemented with lea/add.
            return ifx amt >= 7 then cast(u32) ISD.SRL else shift_opc;
        }
        // Keep exactly 32-bit imm64, this is zext i32 -> i64 which is extremely efficient.
        if vt == .i64 return ifx xl_ssc_significant_bits(and_mask, bits) > 33 then cast(u32) ISD.SHL else shift_opc;
        // Keep small shifts as shl so we can generate add/lea.
        return ifx amt < 7 then cast(u32) ISD.SHL else shift_opc;
    }
    // We prefer rotate for vectors of if we won't get a zext mask with SRL (PreferRotate will be set in the latter case).
    if prefer_rotate || !may_transform_rotate return shift_opc;
    // Non-vector type and we have a zext mask with SRL.
    return ISD.SRL;
}

// DAGCombiner::visitSETCC (scalars)
xl_visit_setcc :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    // setcc is very commonly used as an argument to brcond; keep the argument to a brcond as a setcc as much as possible.
    prefer_setcc := false;
    if sd_has_one_use(dag, n) {
        u := sd_users(dag, n)[0];
        prefer_setcc = u != SD_NULL_NODE && (sd_opc(dag, u) == ISD.BRCOND);
    }
    cond := sd_cond_code(dag, sd_op(dag, n, 2));
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    combined := xl_simplify_setcc(c, vt, n0, n1, cond, !prefer_setcc);
    if !sd_is_null(combined) {
        // If we prefer to have a setcc, and we don't, we'll try our best to recreate one using rebuildSetCC.
        if prefer_setcc && sd_vopc(dag, combined) != ISD.SETCC {
            new_setcc := xl_rebuild_setcc(c, combined);
            // We don't have anything interesting to combine to.
            if !sd_is_null(new_setcc) && new_setcc.node == n return SD_NULL;
            if !sd_is_null(new_setcc) return new_setcc;
        }
        return combined;
    }
    // Optimize (icmp eq/ne (and X, C0), (shift X, C1)) or (icmp eq/ne X, (rotate X, C1)) by the target's preferred form.
    if cond == ISD.SETNE || cond == ISD.SETEQ {
        is_and_with_shift :: (dag: *Sel_Dag, a: SDValue, b: SDValue) -> bool {
            return sd_vopc(dag, a) == ISD.AND && (sd_vopc(dag, b) == ISD.SRL || sd_vopc(dag, b) == ISD.SHL) && sd_op(dag, a.node, 0) == sd_op(dag, b.node, 0);
        }
        is_rotate_with_op :: (dag: *Sel_Dag, a: SDValue, b: SDValue) -> bool {
            return (sd_vopc(dag, b) == ISD.ROTL || sd_vopc(dag, b) == ISD.ROTR) && sd_op(dag, b.node, 0) == a;
        }
        and_or_op, shift_or_rotate: SDValue;
        is_rotate := false;
        if is_and_with_shift(dag, n0, n1) { and_or_op = n0; shift_or_rotate = n1; }
        else if is_and_with_shift(dag, n1, n0) { and_or_op = n1; shift_or_rotate = n0; }
        else if is_rotate_with_op(dag, n0, n1) { is_rotate = true; and_or_op = n0; shift_or_rotate = n1; }
        else if is_rotate_with_op(dag, n1, n0) { is_rotate = true; and_or_op = n1; shift_or_rotate = n0; }
        if !sd_is_null(and_or_op) && !sd_is_null(shift_or_rotate) && sd_value_has_one_use(dag, shift_or_rotate) && (is_rotate || sd_value_has_one_use(dag, and_or_op)) {
            op_vt := sd_vt(dag, n0);
            num_bits := cast(u64) xl_scalar_value_bits(dag, n0);
            okm := false; and_mask: u64 = 0;
            if !is_rotate okm, and_mask = xl_sh_const(dag, sd_op(dag, and_or_op.node, 1));
            oka, amt := xl_sh_const(dag, sd_op(dag, shift_or_rotate.node, 1));
            if oka && (is_rotate || okm) && amt < num_bits && num_bits <= 64 && !mvt_is_vector(op_vt) {
                and_mask &= kb_mask(cast(u32) num_bits);
                shift_opc := sd_vopc(dag, shift_or_rotate);
                popcnt :: (v: u64) -> u64 { n: u64 = 0; x := v; while x != 0 { x &= x - 1; n += 1; } return n; }
                is_mask :: (v: u64) -> bool { return v != 0 && (v & (v + 1)) == 0; }
                // Check that the constants meet the constraints.
                can_transform := is_rotate;
                if !can_transform {
                    not_mask := ~and_mask & kb_mask(cast(u32) num_bits);
                    // Check that mask and shift compliment eachother
                    can_transform = amt == popcnt(not_mask);
                    // Check that we are comparing all bits
                    can_transform &= amt + popcnt(and_mask) == num_bits;
                    // Check that the and mask is correct for the shift
                    can_transform &= ifx shift_opc == ISD.SHL then is_mask(not_mask) else is_mask(and_mask);
                }
                // See if target prefers another shift/rotate opcode.
                new_shift_opc := xl_x86_prefered_opcode_for_cmp_eq_pieces(st, op_vt, shift_opc, amt != 0 && (amt & (amt - 1)) == 0, amt, and_mask, !is_rotate);
                // Transform is valid and we have a new preference.
                if can_transform && new_shift_opc != shift_opc {
                    new_sor := sd_get_node(dag, new_shift_opc, op_vt, sd_op(dag, shift_or_rotate.node, 0), sd_op(dag, shift_or_rotate.node, 1));
                    new_and_or_op: SDValue;
                    if new_shift_opc == ISD.SHL || new_shift_opc == ISD.SRL {
                        nb := cast(u32) num_bits;
                        new_mask := ifx new_shift_opc == ISD.SHL then kb_mask(nb) & ~kb_mask(cast(u32) amt) else kb_mask(cast(u32) (num_bits - amt));
                        new_and_or_op = sd_get_node(dag, ISD.AND, op_vt, sd_op(dag, shift_or_rotate.node, 0), sd_get_constant(dag, new_mask, op_vt));
                    } else new_and_or_op = sd_op(dag, shift_or_rotate.node, 0);
                    return sd_get_setcc(dag, vt, new_and_or_op, new_sor, cond);
                }
            }
        }
    }
    return SD_NULL;
}

// APInt::multiplicativeInverse of an odd value modulo 2^bits (Newton's iteration)
xl_ssc_mul_inverse :: (d: u64, bits: u32) -> u64 {
    x := d;   // correct to 3 bits for odd d
    for 1..6 x *= 2 - d * x;   // (wrapping u64 arithmetic: each step doubles the correct low bits)
    return x & kb_mask(bits);
}

// TargetLowering::buildUREMEqFold / prepareUREMEqFold (scalars):
// (seteq/ne (urem N, D), C) -> (setule/ugt (rotr (mul (sub N, C), P), K), Q)
xl_build_urem_eq_fold :: (c: *Xl_Combiner, setcc_vt: MVT, rem: SDValue, comp_target: SDValue, cond: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_vt(dag, rem);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    sh_vt := xl_shift_amount_ty(vt);
    // If MUL is unavailable, we cannot proceed in any case.
    if c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.MUL, vt) return SD_NULL;
    n := sd_op(dag, rem.node, 0);
    dv := sd_op(dag, rem.node, 1);
    // (matchBinaryPredicate: both constants of the same type)
    okd, d := xl_sh_const(dag, dv);
    okc, cmp := xl_sh_const(dag, comp_target);
    if !okd || !okc || sd_vt(dag, dv) != sd_vt(dag, comp_target) return SD_NULL;
    w := cast(u32) mvt_size_in_bits(vt);
    d &= kb_mask(w); cmp &= kb_mask(w);
    // Division by 0 is UB. Leave it to be constant-folded elsewhere.
    if d == 0 return SD_NULL;
    comparing_with_all_zeros := cmp == 0;
    // `x u% C1` is *always* less than C1: if C2 is not less than C1, the comparison is always false.
    tautological_inverted := d <= cmp;
    tautological := d == 1 || tautological_inverted;
    // If all lanes are tautological, the result can be constant-folded.
    if tautological return SD_NULL;
    all_comparisons_with_non_zeros_are_tautological := cmp == 0 || tautological;
    // Decompose D into D0 * 2^K
    k := cast(u64) xl_db_ctz(d, 64);
    d0 := d >> k;
    had_even_divisor := k != 0;
    // If this is a urem by a powers-of-two, avoid the fold since it can be best implemented as a bit test.
    if d0 == 1 return SD_NULL;
    // P = inv(D0, 2^W)
    p := xl_ssc_mul_inverse(d0, w);
    // Q = floor((2^W - 1) u/ D), R = ((2^W - 1) u% D)
    q := kb_mask(w) / d;
    r := kb_mask(w) % d;
    // If we are comparing with zero, then that comparison constant is okay, else it may need to be one less than that.
    if cmp > r q -= 1;
    pval := sd_get_constant(dag, p, vt);
    kval := sd_get_constant(dag, k, sh_vt);
    qval := sd_get_constant(dag, q, vt);
    if !comparing_with_all_zeros && !all_comparisons_with_non_zeros_are_tautological {
        if c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.SUB, vt) return SD_NULL;
        n = sd_get_node(dag, ISD.SUB, vt, n, comp_target);
    }
    // (mul N, P)
    op0 := sd_get_node(dag, ISD.MUL, vt, n, pval);
    xl_cmb_add(c, op0.node);
    // Rotate right only if any divisor was even.
    if had_even_divisor {
        if c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.ROTR, vt) return SD_NULL;
        op0 = sd_get_node(dag, ISD.ROTR, vt, op0, kval);
        xl_cmb_add(c, op0.node);
    }
    // UREM: (setule/setugt (rotr (mul N, P), K), Q)
    return sd_get_setcc(dag, setcc_vt, op0, qval, ifx cond == ISD.SETEQ then cast(u32) ISD.SETULE else ISD.SETUGT);
}

// TargetLowering::buildSREMEqFold / prepareSREMEqFold (scalars, Hacker's Delight 10-17):
// (seteq/ne (srem N, D), 0) -> (setule/ugt (rotr (add (mul N, P), A), K), Q)
xl_build_srem_eq_fold :: (c: *Xl_Combiner, setcc_vt: MVT, rem: SDValue, comp_target: SDValue, cond: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_vt(dag, rem);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    sh_vt := xl_shift_amount_ty(vt);
    if c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.MUL, vt) return SD_NULL;
    // TODO (LLVM): Could support comparing with non-zero too.
    if !xl_is_null_constant(dag, comp_target) return SD_NULL;
    n := sd_op(dag, rem.node, 0);
    okd, dc := xl_sh_const(dag, sd_op(dag, rem.node, 1));
    if !okd return SD_NULL;
    w := cast(u32) mvt_size_in_bits(vt);
    dc &= kb_mask(w);
    // Division by 0 is UB. Leave it to be constant-folded elsewhere.
    if dc == 0 return SD_NULL;
    // WARNING: this fold is only valid for positive divisors! `rem %X, -C` is equivalent to `rem %X, C`
    d := dc;
    if (dc >> (w - 1)) & 1 d = (~dc + 1) & kb_mask(w);   // APInt::abs (INT_MIN stays INT_MIN)
    // If all divisors are ones, we will prefer to avoid the fold.
    if d == 1 return SD_NULL;
    // Decompose D into D0 * 2^K
    k := cast(u64) xl_db_ctz(d, 64);
    d0 := d >> k;
    had_even_divisor := k != 0;
    // If this is a srem by a powers-of-two (including INT_MIN), avoid the fold since it can be best implemented as a
    // bit test.
    if d0 == 1 return SD_NULL;
    p := xl_ssc_mul_inverse(d0, w);
    // A = floor((2^(W - 1) - 1) / D0) & -2^K
    a := (kb_mask(w) >> 1) / d0;
    a &= ~kb_mask(cast(u32) k);
    // Q = floor((2 * A) / (2^K))
    q := ((2 * a) & kb_mask(w)) >> k;
    pval := sd_get_constant(dag, p, vt);
    aval := sd_get_constant(dag, a, vt);
    kval := sd_get_constant(dag, k, sh_vt);
    qval := sd_get_constant(dag, q, vt);
    // (mul N, P)
    op0 := sd_get_node(dag, ISD.MUL, vt, n, pval);
    xl_cmb_add(c, op0.node);
    // We need ADD to do this.
    if c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.ADD, vt) return SD_NULL;
    // (add (mul N, P), A)
    op0 = sd_get_node(dag, ISD.ADD, vt, op0, aval);
    xl_cmb_add(c, op0.node);
    // Rotate right only if any divisor was even.
    if had_even_divisor {
        if c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.ROTR, vt) return SD_NULL;
        op0 = sd_get_node(dag, ISD.ROTR, vt, op0, kval);
        xl_cmb_add(c, op0.node);
    }
    // SREM: (setule/setugt (rotr (add (mul N, P), A), K), Q)
    return sd_get_setcc(dag, setcc_vt, op0, qval, ifx cond == ISD.SETEQ then cast(u32) ISD.SETULE else ISD.SETUGT);
}

// DAGCombiner::visitBRCOND (BR_CC is Expand for X86, so the brcond-of-setcc -> BR_CC fold never applies)
xl_visit_brcond :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    chain := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); n2 := sd_op(dag, n, 2);
    flags := dag.n_flags[n];
    // BRCOND(FREEZE(cond)) is equivalent to BRCOND(cond) (both are nondeterministic jumps).
    if sd_vopc(dag, n1) == ISD.FREEZE && sd_value_has_one_use(dag, n1)
        return sd_get_node_flags(dag, ISD.BRCOND, .Other, .[chain, sd_op(dag, n1.node, 0), n2], flags);
    // BRCOND(SETCC(FREEZE(X), CONST, Cond)) => BRCOND(SETCC(X, CONST, Cond)) when the setcc isn't always true / false.
    if sd_vopc(dag, n1) == ISD.SETCC && sd_value_has_one_use(dag, n1) {
        s0 := sd_op(dag, n1.node, 0); s1 := sd_op(dag, n1.node, 1);
        cond := sd_cond_code(dag, sd_op(dag, n1.node, 2));
        always :: (dag: *Sel_Dag, cond: u32, cv: SDValue) -> bool {
            bits := cast(u32) xl_scalar_value_bits(dag, cv);
            v := dag.n_aux[cv.node] & kb_mask(bits);
            smin := (cast(u64) 1) << (bits - 1); smax := smin - 1; all := kb_mask(bits);
            f := (cond == ISD.SETULT && v == 0) || (cond == ISD.SETLT && v == smin) || (cond == ISD.SETUGT && v == all) || (cond == ISD.SETGT && v == smax);
            t := (cond == ISD.SETULE && v == all) || (cond == ISD.SETLE && v == smax) || (cond == ISD.SETUGE && v == 0) || (cond == ISD.SETGE && v == smin);
            return t || f;
        }
        updated := false;
        if sd_vopc(dag, s0) == ISD.FREEZE && sd_value_has_one_use(dag, s0) && sd_vopc(dag, s1) == ISD.Constant && xl_scalar_value_bits(dag, s1) <= 64 {
            if !always(dag, cond, s1) { s0 = sd_op(dag, s0.node, 0); updated = true; }
        }
        if sd_vopc(dag, s1) == ISD.FREEZE && sd_value_has_one_use(dag, s1) && sd_vopc(dag, s0) == ISD.Constant && xl_scalar_value_bits(dag, s0) <= 64 {
            if !always(dag, sd_cc_swapped(cond), s0) { s1 = sd_op(dag, s1.node, 0); updated = true; }
        }
        if updated {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n1.node];
            setcc := sd_get_setcc(dag, sd_vt(dag, n1), s0, s1, cond);
            dag.cur_order = saved;
            return sd_get_node_flags(dag, ISD.BRCOND, .Other, .[chain, setcc, n2], flags);
        }
    }
    if sd_value_has_one_use(dag, n1) {
        new_n1 := xl_rebuild_setcc(c, n1);
        // (the chain operand of N doesn't change: no STRICT_FSETCC here)
        if !sd_is_null(new_n1) && dag.n_opc[n] != ISD.DELETED_NODE
            return sd_get_node_flags(dag, ISD.BRCOND, .Other, .[sd_op(dag, n, 0), new_n1, sd_op(dag, n, 2)], flags);
    }
    return SD_NULL;
}
