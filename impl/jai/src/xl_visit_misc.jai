// Smaller DAGCombiner visitors for scalars: visitIMINMAX, visitABS, visitADDO / visitUADDOLike, visitSUBO,
// visitFP_ROUND, visitFP_EXTEND, visitFABS, visitFCOPYSIGN, visitFDIV (the constant and simple folds), with
// SelectionDAG::simplifyFPBinop and the overflow queries willNotOverflowAdd / willNotOverflowSub
// (computeOverflowFor{Signed,Unsigned}{Add,Sub} on known bits / sign bits).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp and SelectionDAG.cpp. Not ported (marked in place): the
// vector folds, PerformMinMaxFpToSatCombine / PerformUMinFpToSatCombine, reassociateReduction, foldABSToABD,
// foldBinOpIntoSelect, combineRepeatedFPDivisors, the reciprocal / rsqrt estimates (fast-math only),
// getNegatedExpression, combineFMulOrFDivWithIntPow2, foldSignChangeInBitcast, the fp16 / bf16 folds and
// eliminateFPCastPair's fast-math case.

// a ConstantFP of f32 / f64 classified: (ok, is_nan, is_inf, is_neg_zero, is_pos_zero, is_one)
xl_fp_const_class :: (dag: *Sel_Dag, v: SDValue) -> bool, bool, bool, bool, bool, bool {
    ok, b := xl_fp_constant_bits(dag, v);
    if !ok return false, false, false, false, false, false;
    vt := sd_vt(dag, v);
    if vt == .f32 {
        x := b & 0xFFFF_FFFF;
        e := (x >> 23) & 0xFF; m := x & 0x7F_FFFF;
        return true, e == 0xFF && m != 0, e == 0xFF && m == 0, x == 0x8000_0000, x == 0, x == 0x3F80_0000;
    }
    e := (b >> 52) & 0x7FF; m := b & 0xF_FFFF_FFFF_FFFF;
    return true, e == 0x7FF && m != 0, e == 0x7FF && m == 0, b == 0x8000_0000_0000_0000, b == 0, b == 0x3FF0_0000_0000_0000;
}

// SelectionDAG::simplifyFPBinop (scalars)
xl_simplify_fp_binop :: (dag: *Sel_Dag, opc: u32, x: SDValue, y: SDValue, flags: u32) -> SDValue {
    okx, xnan, xinf := xl_fp_const_class(dag, x);
    oky, ynan, yinf, yneg0, ypos0, yone := xl_fp_const_class(dag, y);
    has_nan := (okx && xnan) || (oky && ynan);
    has_inf := (okx && xinf) || (oky && yinf);
    if (flags & SDF_NNAN) && (has_nan || sd_is_undef(dag, x) || sd_is_undef(dag, y)) return sd_get_undef(dag, sd_vt(dag, x));
    if (flags & SDF_NINF) && (has_inf || sd_is_undef(dag, x) || sd_is_undef(dag, y)) return sd_get_undef(dag, sd_vt(dag, x));
    if !oky return SD_NULL;
    // X + -0.0 --> X
    if opc == ISD.FADD && yneg0 return x;
    // X - +0.0 --> X
    if opc == ISD.FSUB && ypos0 return x;
    // X * 1.0 --> X; X / 1.0 --> X
    if (opc == ISD.FMUL || opc == ISD.FDIV) && yone return x;
    // X * 0.0 --> 0.0
    if opc == ISD.FMUL && (flags & SDF_NNAN) && (flags & SDF_NSZ) && (yneg0 || ypos0) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[y.node]; defer dag.cur_order = saved;
        return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(sd_vt(dag, y)), .[0]), sd_vt(dag, y));
    }
    return SD_NULL;
}

// the unsigned [min, max] of a value from its known bits (ConstantRange::fromKnownBits(Known, false))
xl_kb_umin_umax :: (k: Sd_Known) -> u64, u64 { return k.one, ~k.zero & kb_mask(k.bits); }
// the signed [min, max] (ConstantRange::fromKnownBits(Known, true))
xl_kb_smin_smax :: (k: Sd_Known) -> s64, s64 {
    sign := (cast(u64) 1) << (k.bits - 1);
    mn := k.one; mx := ~k.zero & kb_mask(k.bits);
    // the sign bit unknown: min sets it, max clears it
    if !(k.zero & sign) && !(k.one & sign) { mn |= sign; mx &= ~sign; }
    return kb_sext_val(mn, k.bits), kb_sext_val(mx, k.bits);
}

// SelectionDAG::willNotOverflowAdd
xl_will_not_overflow_add :: (dag: *Sel_Dag, is_signed: bool, n0: SDValue, n1: SDValue) -> bool {
    // X + 0 never overflow
    if xl_is_null_constant(dag, n1) return true;
    if is_signed {
        // If both operands each have at least two sign bits, the addition cannot overflow.
        return sd_compute_num_sign_bits(dag, n0) > 1 && sd_compute_num_sign_bits(dag, n1) > 1;
    }
    k1 := sd_compute_known_bits(dag, n1);
    k0 := sd_compute_known_bits(dag, n0);
    if k0.bits == 0 || k1.bits == 0 return false;
    // mulhi + 1 never overflow
    _, max1 := xl_kb_umin_umax(k1);
    _, max0 := xl_kb_umin_umax(k0);
    if sd_vopc(dag, n0) == ISD.UMUL_LOHI && n0.res == 1 && max1 < 2 return true;
    if sd_vopc(dag, n1) == ISD.UMUL_LOHI && n1.res == 1 && max0 < 2 return true;
    // ConstantRange::unsignedAddMayOverflow: never when max0 + max1 doesn't wrap
    m := kb_mask(k0.bits);
    return max0 <= m - max1;
}

// SelectionDAG::willNotOverflowSub
xl_will_not_overflow_sub :: (dag: *Sel_Dag, is_signed: bool, n0: SDValue, n1: SDValue) -> bool {
    // X - 0 never overflow
    if xl_is_null_constant(dag, n1) return true;
    k0 := sd_compute_known_bits(dag, n0);
    k1 := sd_compute_known_bits(dag, n1);
    if k0.bits == 0 || k1.bits == 0 return false;
    if is_signed {
        // If both operands each have at least two sign bits, the subtraction cannot overflow.
        if sd_compute_num_sign_bits(dag, n0) > 1 && sd_compute_num_sign_bits(dag, n1) > 1 return true;
        // ConstantRange::signedSubMayOverflow
        mn, mx := xl_kb_smin_smax(k0);
        omn, omx := xl_kb_smin_smax(k1);
        bits := k0.bits;
        smax := cast(s64) (kb_mask(bits) >> 1); smin := -smax - 1;
        // (a s- b overflows high iff a s>= 0 && b s< 0 && a s> smax + b; low iff a s< 0 && b s>= 1 && a s< smin + b)
        if mn >= 0 && omx < 0 && mn > smax + omx return false;
        if mx < 0 && omn > 0 && mx < smin + omn return false;
        if mx >= 0 && omn < 0 && mx > smax + omn return false;
        if mn < 0 && omx > 0 && mn < smin + omx return false;
        return true;
    }
    // ConstantRange::unsignedSubMayOverflow: never when min0 u>= max1
    mn0, _ := xl_kb_umin_umax(k0);
    _, mx1 := xl_kb_umin_umax(k1);
    return mn0 >= mx1;
}

// visitIMINMAX (scalars)
xl_visit_iminmax :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    opc := sd_opc(dag, n);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;   // (vectors: not ported)
    // fold operation with constant operands.
    k := xl_fold_const_arith(dag, opc, vt, n0, n1);
    if !sd_is_null(k) return k;
    // If the operands are the same, this is a no-op.
    if n0 == n1 return n0;
    // (canonicalize constant to RHS: getNode)
    // reassociate minmax
    r := xl_reassociate_ops(c, opc, n0, n1, dag.n_flags[n]);
    if !sd_is_null(r) return r;
    bits := cast(u32) mvt_size_in_bits(vt);
    // Fold sign-extension masks using arithmetic shift: smax(X, -1) -> or(X, ashr(X, BW-1)); smin(X, 0) ->
    // and(X, ashr(X, BW-1)) when the target has no native SMAX/SMIN for this type.
    okc, cv := xl_sh_const(dag, n1);
    if xl_is_type_legal(st, vt) && okc {
        cv &= kb_mask(bits);
        if opc == ISD.SMAX && xl_operation_action(st, ISD.SMAX, vt) == LA_EXPAND && sd_vopc(dag, n0) != ISD.SMIN && sd_vopc(dag, n0) != ISD.SIGN_EXTEND &&
           cv == kb_mask(bits) {
            shift := sd_get_node(dag, ISD.SRA, vt, n0, sd_get_constant(dag, cast(u64) bits - 1, xl_shift_amount_ty(vt)));
            return sd_get_node(dag, ISD.OR, vt, n0, shift);
        }
        if opc == ISD.SMIN && xl_operation_action(st, ISD.SMIN, vt) == LA_EXPAND && sd_vopc(dag, n0) != ISD.SMAX && cv == 0 {
            shift := sd_get_node(dag, ISD.SRA, vt, n0, sd_get_constant(dag, cast(u64) bits - 1, xl_shift_amount_ty(vt)));
            return sd_get_node(dag, ISD.AND, vt, n0, shift);
        }
    }
    // If both operands are known to have the same sign, flip between UMIN/UMAX and SMIN/SMAX when the current op isn't
    // legal and the flipped is (or the saturation pattern is broken by canonicalization in InstCombine).
    is_op_illegal := !xl_is_operation_legal(st, opc, vt);
    is_sat_broken := opc == ISD.UMIN && sd_vopc(dag, n0) == ISD.SMAX;
    if is_sat_broken || is_op_illegal {
        same_sign :: (dag: *Sel_Dag, a: SDValue, b: SDValue) -> bool {
            if sd_is_undef(dag, a) || sd_is_undef(dag, b) return true;
            ka := sd_compute_known_bits(dag, a);
            if ka.bits == 0 || (!kb_is_non_negative(ka) && !kb_is_negative(ka)) return false;
            kb := sd_compute_known_bits(dag, b);
            if kb.bits == 0 return false;
            if kb_is_non_negative(ka) return kb_is_non_negative(kb);
            return kb_is_negative(kb);
        }
        if same_sign(dag, n0, n1) {
            alt: u32;
            if opc == {
              case ISD.SMIN; alt = ISD.UMIN; case ISD.SMAX; alt = ISD.UMAX;
              case ISD.UMIN; alt = ISD.SMIN; case ISD.UMAX; alt = ISD.SMAX;
            }
            if (is_sat_broken && is_op_illegal) || xl_is_operation_legal(st, alt, vt) return sd_get_node(dag, alt, vt, n0, n1);
        }
    }
    // (PerformMinMaxFpToSatCombine / PerformUMinFpToSatCombine, reassociateReduction: not ported)
    // Simplify the operands using demanded-bits information.
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    return SD_NULL;
}

// visitABS (scalars)
xl_visit_abs :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    // (fold (abs c1) -> c2: getNode)
    // fold (abs (abs x)) -> (abs x); fold (abs (abs_min_poison x)) -> (abs_min_poison x)
    if sd_vopc(dag, n0) == ISD.ABS || sd_vopc(dag, n0) == ISD.ABS_MIN_POISON return n0;
    // fold (abs x) -> x iff not-negative
    if sd_sign_bit_is_zero(dag, n0) return n0;
    // (foldABSToABD: not ported)
    // fold (abs (sign_extend_inreg x)) -> (zero_extend (abs (truncate x))) iff zero_extend/truncate are free.
    if sd_vopc(dag, n0) == ISD.SIGN_EXTEND_INREG {
        ext_vt := xl_db_vt_operand(dag, sd_op(dag, n0.node, 1));
        if xl_is_truncate_free_vt(vt, ext_vt) && xl_is_zext_free_vt(ext_vt, vt) && xl_is_type_desirable_for_op(st, ISD.ABS, ext_vt) &&
           xl_cmb_legal_or_custom(c, ISD.ABS, ext_vt)
            return sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_get_node(dag, ISD.ABS, ext_vt, sd_get_node(dag, ISD.TRUNCATE, ext_vt, sd_op(dag, n0.node, 0))));
    }
    return SD_NULL;
}

// visitUADDOLike
xl_visit_uaddo_like :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_vt(dag, n0);
    // (uaddo X, (uaddo_carry Y, 0, Carry)) -> (uaddo_carry X, Y, Carry) If Y + 1 cannot overflow.
    if sd_vopc(dag, n1) == ISD.UADDO_CARRY && xl_is_null_constant(dag, sd_op(dag, n1.node, 1)) {
        y := sd_op(dag, n1.node, 0);
        one := sd_get_constant(dag, 1, sd_vt(dag, y));
        if xl_will_not_overflow_add(dag, false, y, one)
            return sd_get_node_vts(dag, ISD.UADDO_CARRY, dag.n_vts[n], .[n0, y, sd_op(dag, n1.node, 2)]);
    }
    // (uaddo X, Carry) -> (uaddo_carry X, 0, Carry)
    if xl_is_operation_legal_or_custom(st, ISD.UADDO_CARRY, vt) {
        carry := xl_get_as_carry(c, n1);   // (xl_visit_add.jai)
        if !sd_is_null(carry) return sd_get_node_vts(dag, ISD.UADDO_CARRY, dag.n_vts[n], .[n0, sd_get_constant(dag, 0, vt), carry]);
    }
    return SD_NULL;
}

// visitADDO (SADDO / UADDO, scalars)
xl_visit_addo :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    is_signed := sd_opc(dag, n) == ISD.SADDO;
    carry_vt := sd_node_vt(dag, n, 1);
    // If the flag result is dead, turn this into an ADD.
    if !sd_has_any_use_of_value(dag, .{n, 1}) return xl_cmb_combine_to2(c, n, sd_get_node(dag, ISD.ADD, vt, n0, n1), sd_get_undef(dag, carry_vt));
    // canonicalize constant to RHS.
    is_ci :: (dag: *Sel_Dag, v: SDValue) -> bool { return (sd_vopc(dag, v) == ISD.Constant && !sd_is_opaque(dag, v.node)) || sd_is_foldable_global_address(dag, v); }
    if is_ci(dag, n0) && !is_ci(dag, n1) return sd_get_node_vts(dag, sd_opc(dag, n), dag.n_vts[n], .[n1, n0]);
    // fold (addo x, 0) -> x + no carry out
    if xl_is_null_constant(dag, n1) return xl_cmb_combine_to2(c, n, n0, sd_get_constant(dag, 0, carry_vt));
    // If it cannot overflow, transform into an add.
    if xl_will_not_overflow_add(dag, is_signed, n0, n1)
        return xl_cmb_combine_to2(c, n, sd_get_node(dag, ISD.ADD, vt, n0, n1), sd_get_constant(dag, 0, carry_vt));
    if is_signed {
        // fold (saddo (xor a, -1), 1) -> (ssub 0, a).
        if xl_db_is_bitwise_not(dag, n0) && xl_is_one_constant(dag, n1)
            return sd_get_node_vts(dag, ISD.SSUBO, dag.n_vts[n], .[sd_get_constant(dag, 0, vt), sd_op(dag, n0.node, 0)]);
    } else {
        // fold (uaddo (xor a, -1), 1) -> (usub 0, a) and flip carry.
        if xl_db_is_bitwise_not(dag, n0) && xl_is_one_constant(dag, n1) {
            sub := sd_get_node_vts(dag, ISD.USUBO, dag.n_vts[n], .[sd_get_constant(dag, 0, vt), sd_op(dag, n0.node, 0)]);
            // getLogicalNOT of the carry (ZeroOrOne booleans: xor 1)
            not := sd_get_node(dag, ISD.XOR, carry_vt, .{sub.node, 1}, sd_get_constant(dag, 1, carry_vt));
            return xl_cmb_combine_to2(c, n, .{sub.node, 0}, not);
        }
        r := xl_visit_uaddo_like(c, n0, n1, n);
        if !sd_is_null(r) return r;
        r = xl_visit_uaddo_like(c, n1, n0, n);
        if !sd_is_null(r) return r;
    }
    return SD_NULL;
}

// visitSUBO (SSUBO / USUBO, scalars)
xl_visit_subo :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    is_signed := sd_opc(dag, n) == ISD.SSUBO;
    carry_vt := sd_node_vt(dag, n, 1);
    bits := cast(u32) mvt_size_in_bits(vt);
    // If the flag result is dead, turn this into an SUB.
    if !sd_has_any_use_of_value(dag, .{n, 1}) return xl_cmb_combine_to2(c, n, sd_get_node(dag, ISD.SUB, vt, n0, n1), sd_get_undef(dag, carry_vt));
    // fold (subo x, x) -> 0 + no borrow
    if n0 == n1 return xl_cmb_combine_to2(c, n, sd_get_constant(dag, 0, vt), sd_get_constant(dag, 0, carry_vt));
    // fold (ssubo x, c) -> (saddo x, -c)
    okc, cv := xl_sh_const(dag, n1);
    if okc && !sd_is_opaque(dag, n1.node) && is_signed && (cv & kb_mask(bits)) != (cast(u64) 1) << (bits - 1)
        return sd_get_node_vts(dag, ISD.SADDO, dag.n_vts[n], .[n0, sd_get_constant(dag, (~cv + 1) & kb_mask(bits), vt)]);
    // fold (subo x, 0) -> x + no borrow
    if xl_is_null_constant(dag, n1) return xl_cmb_combine_to2(c, n, n0, sd_get_constant(dag, 0, carry_vt));
    // If it cannot overflow, transform into an sub.
    if xl_will_not_overflow_sub(dag, is_signed, n0, n1)
        return xl_cmb_combine_to2(c, n, sd_get_node(dag, ISD.SUB, vt, n0, n1), sd_get_constant(dag, 0, carry_vt));
    // Canonicalize (usubo -1, x) -> ~x, i.e. (xor x, -1) + no borrow
    if !is_signed && xl_is_all_ones_constant(dag, n0)
        return xl_cmb_combine_to2(c, n, sd_get_node(dag, ISD.XOR, vt, n1, n0), sd_get_constant(dag, 0, carry_vt));
    return SD_NULL;
}

// visitFP_ROUND (scalars)
xl_visit_fp_round :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;
    // (fold (fp_round c1fp): getNode)
    // fold (fp_round (fp_extend x)) -> x
    if sd_vopc(dag, n0) == ISD.FP_EXTEND && vt == sd_vt(dag, sd_op(dag, n0.node, 0)) return sd_op(dag, n0.node, 0);
    // fold (fp_round (fp_round x)) -> (fp_round x)
    if sd_vopc(dag, n0) == ISD.FP_ROUND {
        n_is_trunc := dag.n_aux[n1.node] == 1;
        n0_is_trunc := dag.n_aux[sd_op(dag, n0.node, 1).node] == 1;
        // Avoid folding legal fp_rounds into non-legal ones.
        if !xl_cmb_legal_or_custom(c, ISD.FP_ROUND, vt) return SD_NULL;
        // Skip this folding if it results in an fp_round from f80 to f16.
        if sd_vt(dag, sd_op(dag, n0.node, 0)) == .f80 && vt == .f16 return SD_NULL;
        // If the first fp_round isn't a value preserving truncation, it might introduce a tie in the second fp_round.
        if ((dag.n_flags[n] & SDF_CONTRACT) && (dag.n_flags[n0.node] & SDF_CONTRACT)) || n0_is_trunc
            return sd_get_node(dag, ISD.FP_ROUND, vt, sd_op(dag, n0.node, 0), sd_get_int_ptr_constant(dag, ifx n_is_trunc && n0_is_trunc then cast(u64) 1 else 0, true));
    }
    // fold (fp_round (copysign X, Y)) -> (copysign (fp_round X), Y)
    if sd_vopc(dag, n0) == ISD.FCOPYSIGN && sd_has_one_use(dag, n0.node) && xl_can_combine_fcopysign_extend_round(st, vt, sd_vt(dag, n0)) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
        tmp := sd_get_node(dag, ISD.FP_ROUND, vt, sd_op(dag, n0.node, 0), n1);
        dag.cur_order = saved;
        xl_cmb_add(c, tmp.node);
        return sd_get_node(dag, ISD.FCOPYSIGN, vt, tmp, sd_op(dag, n0.node, 1));
    }
    return SD_NULL;
}

// CanCombineFCOPYSIGN_EXTEND_ROUND(XTy, YTy): neither f80 nor f128 (and not ppc_fp128) on either side
xl_can_combine_fcopysign_extend_round :: (st: *X86_Lowering, xvt: MVT, yvt: MVT) -> bool {
    if xvt == .f80 || yvt == .f80 return false;
    if xvt == .f128 || yvt == .f128 return false;
    return true;
}

// visitFP_EXTEND (scalars)
xl_visit_fp_extend :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;   // (SimplifyVCastOp: not ported)
    // If this is fp_round(fpextend), don't fold it, allow ourselves to be folded.
    if sd_has_one_use(dag, n) {
        u := sd_users(dag, n)[0];
        if u != SD_NULL_NODE && sd_opc(dag, u) == ISD.FP_ROUND return SD_NULL;
    }
    // (fold (fp_extend c1fp): getNode; the FP16_TO_FP fold: not ported)
    // Turn fp_extend(fp_round(X, 1)) -> x since the fp_round doesn't affect the value of X.
    if sd_vopc(dag, n0) == ISD.FP_ROUND && dag.n_aux[sd_op(dag, n0.node, 1).node] == 1 {
        in := sd_op(dag, n0.node, 0);
        if sd_vt(dag, in) == vt return in;
        if mvt_size_in_bits(vt) < mvt_size_in_bits(sd_vt(dag, in)) return sd_get_node(dag, ISD.FP_ROUND, vt, in, sd_op(dag, n0.node, 1));
        return sd_get_node(dag, ISD.FP_EXTEND, vt, in);
    }
    // fold (fpext (load x)) -> (fpext (fptrunc (extload x)))
    if xl_ext_is_normal_unindexed_load(dag, n0) && sd_value_has_one_use(dag, n0) {
        ln0 := n0.node;
        a := xl_load_ext_action_mvt(st, ISD.EXTLOAD, vt, sd_vt(dag, n0));
        if a == LA_LEGAL || a == LA_CUSTOM {
            ext_load := sd_get_ext_load(dag, ISD.EXTLOAD, vt, sd_op(dag, ln0, 0), sd_op(dag, ln0, 1), sd_vt(dag, n0), dag.n_mmo[ln0]);
            xl_cmb_combine_to1(c, n, ext_load);
            if dag.n_opc[ln0] != ISD.DELETED_NODE {
                saved := dag.cur_order; dag.cur_order = dag.n_order[ln0];
                rnd := sd_get_node(dag, ISD.FP_ROUND, sd_vt(dag, n0), ext_load, sd_get_int_ptr_constant(dag, 1, true));
                dag.cur_order = saved;
                xl_cmb_combine_to2(c, ln0, rnd, .{ext_load.node, 1});
            }
            return .{n, 0};   // Return N so it doesn't get rechecked!
        }
    }
    // eliminateFPCastPair: fp_extend (fp_round X) -> X with nnan, ninf and contract on both
    if sd_vopc(dag, n0) == ISD.FP_ROUND && sd_vt(dag, sd_op(dag, n0.node, 0)) == vt {
        wf := dag.n_flags[n]; nf := dag.n_flags[n0.node];
        if (wf & SDF_NNAN) && (wf & SDF_NINF) && (nf & SDF_CONTRACT) && (wf & SDF_CONTRACT) return sd_op(dag, n0.node, 0);
    }
    return SD_NULL;
}

// visitFABS
xl_visit_fabs :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    // (fold (fabs c1): getNode)
    if mvt_is_vector(sd_node_vt(dag, n, 0)) return SD_NULL;
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // (foldSignChangeInBitcast: not ported)
    return SD_NULL;
}

// visitFCOPYSIGN (scalars)
xl_visit_fcopysign :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;
    // (fold (fcopysign c1, c2): getNode)
    // copysign(x, fp_extend(y)) -> copysign(x, y); copysign(x, fp_round(y)) -> copysign(x, y)
    o1 := sd_vopc(dag, n1);
    if (o1 == ISD.FP_EXTEND || o1 == ISD.FP_ROUND) && xl_can_combine_fcopysign_extend_round(st, vt, sd_vt(dag, sd_op(dag, n1.node, 0)))
        return sd_get_node(dag, ISD.FCOPYSIGN, vt, n0, sd_op(dag, n1.node, 0));
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // (the disjoint-or form for a sign-mask Y: not ported)
    return SD_NULL;
}

// visitFDIV (scalars: simplifyFPBinop and the exact-reciprocal multiply)
xl_visit_fdiv :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    flags := dag.n_flags[n];
    if mvt_is_vector(vt) || (vt != .f32 && vt != .f64) return SD_NULL;
    r := xl_simplify_fp_binop(dag, ISD.FDIV, n0, n1, flags);
    if !sd_is_null(r) return r;
    // (fold (fdiv c1, c2): getNode; foldBinOpIntoSelect, combineRepeatedFPDivisors: not ported)
    // fold (fdiv X, c2) -> (fmul X, 1/c2) if there is no loss in precision, or the loss is acceptable with
    // AllowReciprocal.
    ok, b := xl_fp_constant_bits(dag, n1);
    if ok && !c.legal_operations {
        recip_ok, recip_exact, rb := xl_fp_recip(b, vt);
        if recip_ok && (recip_exact || (flags & SDF_ARCP)) {
            return sd_get_node_flags(dag, ISD.FMUL, vt, .[n0, sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(vt), .[rb]), vt)], flags);
        }
    }
    // (the reciprocal / rsqrt estimates, X/Sqrt(X), getNegatedExpression and combineFMulOrFDivWithIntPow2: not ported)
    return SD_NULL;
}

// APFloat 1.0 / C (round to nearest even): (ok, exact, bits). ok: the status is opOK with a non-denormal result, or
// opInexact alone (no overflow / underflow / division by zero / NaN operand).
xl_fp_recip :: (b: u64, vt: MVT) -> bool, bool, u64 {
    if vt == .f64 {
        x := cast(float64) 0; y: u64 = b;
        memcpy(*x, *y, 8);
        if x != x || x == 0 return false, false, 0;   // NaN, division by zero
        r := 1.0 / x;
        rb: u64; memcpy(*rb, *r, 8);
        e := (rb >> 52) & 0x7FF;
        if e == 0x7FF return false, false, 0;   // overflow
        if e == 0 return false, false, 0;       // a denormal (or zero) result: underflow or rejected
        exact := (b & 0xF_FFFF_FFFF_FFFF) == 0;   // 1/c is exact iff c is a power of two (given a normal result)
        return true, exact, rb;
    }
    x32 := cast(float32) 0; y32: u32 = cast(u32) (b & 0xFFFF_FFFF);
    memcpy(*x32, *y32, 4);
    if x32 != x32 || x32 == 0 return false, false, 0;
    r32 := (cast(float32) 1.0) / x32;
    rb32: u32; memcpy(*rb32, *r32, 4);
    e := (rb32 >> 23) & 0xFF;
    if e == 0xFF || e == 0 return false, false, 0;
    exact := (y32 & 0x7F_FFFF) == 0;
    return true, exact, cast(u64) rb32;
}
