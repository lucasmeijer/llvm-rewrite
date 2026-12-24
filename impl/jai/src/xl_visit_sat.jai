// DAGCombiner's saturating-arithmetic, multiply-with-overflow, abs_min_poison and merge_values visitors:
// visitADDSAT, visitSUBSAT, visitMULO (with willNotOverflowMul), visitABS_MIN_POISON and visitMERGE_VALUES.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitADDSAT, visitSUBSAT, visitMULO,
// visitABS_MIN_POISON, visitMERGE_VALUES) and llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp
// (computeOverflowForSignedMul / computeOverflowForUnsignedMul, the saturating cases of FoldConstantArithmetic).
// Vectors: the folds before SimplifyVBinOp run; SimplifyVBinOp and the later folds are not ported for vectors
// (as in the other scalar visitors). foldABSToABD is not ported (as in visitABS).

// a scalar non-opaque Constant of up to 64 bits: (ok, value masked to the width)
xl_sat_const :: (dag: *Sel_Dag, v: SDValue) -> bool, u64 {
    if sd_vopc(dag, v) != ISD.Constant || sd_is_opaque(dag, v.node) return false, 0;
    bits := cast(s64) mvt_size_in_bits(sd_vt(dag, v));
    if bits > 64 return false, 0;
    return true, dag.n_aux[v.node] & xl_db_mask(bits);
}
xl_sext_bits :: (v: u64, bits: s64) -> s64 {
    if bits >= 64 return cast,no_check(s64) v;
    sh := cast(u64) (64 - bits);
    return (cast,no_check(s64) (v << sh)) >> sh;
}

// FoldConstantArithmetic for [SU]ADDSAT / [SU]SUBSAT on two scalar constants
xl_fold_sat_constant :: (dag: *Sel_Dag, opc: u32, vt: MVT, a: SDValue, b: SDValue) -> SDValue {
    oka, x := xl_sat_const(dag, a);
    okb, y := xl_sat_const(dag, b);
    if !oka || !okb return SD_NULL;
    bits := cast(s64) mvt_size_in_bits(vt);
    m := xl_db_mask(bits);
    r: u64;
    if opc == ISD.UADDSAT { r = x + y; if r < x || r > m r = m; }   // (r < x: the 64-bit sum wrapped)
    else if opc == ISD.USUBSAT { r = ifx x < y then cast(u64) 0 else x - y; }
    else {
        sx := xl_sext_bits(x, bits); sy := xl_sext_bits(y, bits);
        smax := cast(s64) (m >> 1); smin := -smax - 1;
        s: s64;
        if opc == ISD.SADDSAT {
            if sy > 0 && sx > smax - sy s = smax;
            else if sy < 0 && sx < smin - sy s = smin;
            else s = sx + sy;
        } else {
            if sy < 0 && sx > smax + sy s = smax;
            else if sy > 0 && sx < smin + sy s = smin;
            else s = sx - sy;
        }
        r = (cast,no_check(u64) s) & m;
    }
    return sd_get_constant(dag, r, vt);
}

// isConstantIntBuildVectorOrConstantInt (scalars: a Constant)
xl_is_const_int_or_bv :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    if o == ISD.Constant || o == ISD.TargetConstant return true;
    return o == ISD.BUILD_VECTOR && xl_bv_is_constant_int(dag, v);
}

// visitADDSAT / visitSUBSAT
xl_visit_add_sub_sat :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := dag.n_opc[n];
    is_add := opc == ISD.SADDSAT || opc == ISD.UADDSAT;
    is_signed := opc == ISD.SADDSAT || opc == ISD.SSUBSAT;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    // fold (add_sat x, undef) -> -1; fold (sub_sat x, undef) -> 0
    if sd_is_undef(dag, n0) || sd_is_undef(dag, n1) return sd_get_constant(dag, ifx is_add then cast(u64) 0xFFFF_FFFF_FFFF_FFFF else 0, vt);
    // fold (sub_sat x, x) -> 0
    if !is_add && n0 == n1 return sd_get_constant(dag, 0, vt);
    // fold ([as]_sat c1, c2) -> c3
    if !mvt_is_vector(vt) {
        r := xl_fold_sat_constant(dag, opc, vt, n0, n1);
        if !sd_is_null(r) return r;
    }
    // canonicalize constant to RHS (add only)
    if is_add && xl_is_const_int_or_bv(dag, n0) && !xl_is_const_int_or_bv(dag, n1) return sd_get_node(dag, opc, vt, n1, n0);
    // (vector ops: SimplifyVBinOp and the splat-zero fold are not ported)
    if mvt_is_vector(vt) return SD_NULL;
    // fold ([as]_sat x, 0) -> x
    if xl_is_null_constant(dag, n1) return n0;
    // If it cannot overflow, transform into an add / sub.
    if is_add {
        if xl_will_not_overflow_add(dag, is_signed, n0, n1) return sd_get_node(dag, ISD.ADD, vt, n0, n1);
    } else {
        if xl_will_not_overflow_sub(dag, is_signed, n0, n1) return sd_get_node(dag, ISD.SUB, vt, n0, n1);
    }
    return SD_NULL;
}

// SelectionDAG::willNotOverflowMul (computeOverflowForSignedMul / computeOverflowForUnsignedMul == OFK_Never)
xl_will_not_overflow_mul :: (dag: *Sel_Dag, is_signed: bool, n0: SDValue, n1: SDValue) -> bool {
    // X * 0 and X * 1 never overflow.
    if xl_is_null_constant(dag, n1) || xl_is_one_constant(dag, n1) return true;
    bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, n0)));
    if bits > 64 return false;
    if is_signed {
        sign_bits := cast(s64) sd_compute_num_sign_bits(dag, n0) + cast(s64) sd_compute_num_sign_bits(dag, n1);
        // If we have enough sign bits, then there's no overflow.
        if sign_bits > bits + 1 return true;
        if sign_bits == bits + 1 {
            // The overflow occurs when the true multiplication is the minimum negative number: none if one of the
            // operands is non-negative.
            k0 := sd_compute_known_bits(dag, n0); k1 := sd_compute_known_bits(dag, n1);
            sign := (cast(u64) 1) << cast(u64) (bits - 1);
            if (k0.bits != 0 && (k0.zero & sign)) || (k1.bits != 0 && (k1.zero & sign)) return true;
        }
        return false;
    }
    k0 := sd_compute_known_bits(dag, n0); k1 := sd_compute_known_bits(dag, n1);
    if k0.bits == 0 || k1.bits == 0 return false;
    // ConstantRange::unsignedMulMayOverflow: NeverOverflows when max0 * max1 doesn't overflow
    _, max0 := xl_kb_umin_umax(k0);
    _, max1 := xl_kb_umin_umax(k1);
    if max0 == 0 || max1 == 0 return true;
    return max0 <= xl_db_mask(bits) / max1;
}

// visitMULO
xl_visit_mulo :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    is_signed := dag.n_opc[n] == ISD.SMULO;
    carry_vt := sd_node_vt(dag, n, 1);
    splat :: (dag: *Sel_Dag, v: SDValue) -> SDValue {   // isConstOrConstSplat
        if sd_vopc(dag, v) == ISD.BUILD_VECTOR { s := sd_build_vector_splat_value(dag, v.node, null); if !sd_is_null(s) && sd_vopc(dag, s) == ISD.Constant return s; return SD_NULL; }
        if sd_vopc(dag, v) == ISD.Constant return v;
        return SD_NULL;
    }
    c0 := splat(dag, n0); c1 := splat(dag, n1);
    bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(vt));
    bool_const :: (dag: *Sel_Dag, b: bool, vt: MVT) -> SDValue {
        // getBoolConstant(.., CarryVT, CarryVT): ZeroOrOne for scalars, ZeroOrNegativeOne for x86 vectors
        if !b return sd_get_constant(dag, 0, vt);
        return sd_get_constant(dag, ifx mvt_is_vector(vt) then cast(u64) 0xFFFF_FFFF_FFFF_FFFF else 1, vt);
    }
    // fold operation with constant operands.
    if !sd_is_null(c0) && !sd_is_null(c1) && bits <= 64 && !mvt_is_vector(vt) {
        x := dag.n_aux[c0.node] & xl_db_mask(bits); y := dag.n_aux[c1.node] & xl_db_mask(bits);
        overflow: bool; result: u64;
        if is_signed {
            // smul_ov at the width: the low bits of the wrapping 64-bit product are the result; overflow when the
            // true product does not fit in 64 bits or not in the width
            sx := xl_sext_bits(x, bits); sy := xl_sext_bits(y, bits);
            wrapped := cast,no_check(s64) ((cast,no_check(u64) sx) * (cast,no_check(u64) sy));
            s64_min := cast,no_check(s64) 0x8000_0000_0000_0000;
            s64_ovf := false;
            if sx == -1 s64_ovf = sy == s64_min;
            else if sx != 0 s64_ovf = wrapped / sx != sy;
            smax := cast(s64) (xl_db_mask(bits) >> 1); smin := -smax - 1;
            overflow = s64_ovf || wrapped < smin || wrapped > smax;
            result = (cast,no_check(u64) wrapped) & xl_db_mask(bits);
        } else {
            result = (x * y) & xl_db_mask(bits);
            overflow = x != 0 && (y > xl_db_mask(bits) / x);
        }
        xl_cmb_combine_to2(c, n, sd_get_constant(dag, result, vt), bool_const(dag, overflow, carry_vt));
        return .{n, 0};
    }
    // canonicalize constant to RHS.
    if xl_is_const_int_or_bv(dag, n0) && !xl_is_const_int_or_bv(dag, n1)
        return sd_get_node_vts(dag, dag.n_opc[n], dag.n_vts[n], .[n1, n0]);
    // fold (mulo x, 0) -> 0 + no carry out
    if !sd_is_null(c1) && dag.n_aux[c1.node] & xl_db_mask(min(bits, 64)) == 0 && dag.n_aux2[c1.node] == 0 {
        xl_cmb_combine_to2(c, n, sd_get_constant(dag, 0, vt), sd_get_constant(dag, 0, carry_vt));
        return .{n, 0};
    }
    // (mulo x, 2) -> (addo x, x)
    if !sd_is_null(c1) && dag.n_aux[c1.node] == 2 && dag.n_aux2[c1.node] == 0 && (!is_signed || bits > 2)
        return sd_get_node_vts(dag, ifx is_signed then cast(u32) ISD.SADDO else ISD.UADDO, dag.n_vts[n], .[n0, n0]);
    // A 1 bit SMULO overflows if both inputs are 1.
    if is_signed && bits == 1 {
        a := sd_get_node(dag, ISD.AND, vt, n0, n1);
        cmp := sd_get_setcc(dag, carry_vt, a, sd_get_constant(dag, 0, vt), ISD.SETNE);
        xl_cmb_combine_to2(c, n, a, cmp);
        return .{n, 0};
    }
    // If it cannot overflow, transform into a mul.
    if !mvt_is_vector(vt) && xl_will_not_overflow_mul(dag, is_signed, n0, n1) {
        xl_cmb_combine_to2(c, n, sd_get_node(dag, ISD.MUL, vt, n0, n1), sd_get_constant(dag, 0, carry_vt));
        return .{n, 0};
    }
    return SD_NULL;
}

// visitABS_MIN_POISON (scalars)
xl_visit_abs_min_poison :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    // fold (abs_min_poison c1) -> c2 (or poison if c1 == INT_MIN)
    ok, x := xl_sat_const(dag, n0);
    if ok {
        bits := cast(s64) mvt_size_in_bits(vt);
        if x == (cast(u64) 1) << cast(u64) (bits - 1) return sd_get_poison(dag, vt);
        s := xl_sext_bits(x, bits);
        return sd_get_constant(dag, (cast,no_check(u64) (ifx s < 0 then -s else s)) & xl_db_mask(bits), vt);
    }
    // fold (abs_min_poison (abs[_min_poison] x)), possibly through a freeze -> N0
    p := n0;
    if sd_vopc(dag, p) == ISD.FREEZE p = sd_op(dag, p.node, 0);
    if sd_vopc(dag, p) == ISD.ABS || sd_vopc(dag, p) == ISD.ABS_MIN_POISON return n0;
    // fold (abs_min_poison x) -> x iff not-negative
    if sd_sign_bit_is_zero(dag, n0) return n0;
    // (foldABSToABD: not ported)
    // fold (abs_min_poison (sign_extend_inreg x)) -> (zero_extend (abs (truncate x))) iff zext/trunc are free
    if sd_vopc(dag, n0) == ISD.SIGN_EXTEND_INREG {
        ext_vt := xl_db_vt_operand(dag, sd_op(dag, n0.node, 1));
        if xl_is_truncate_free_vt(vt, ext_vt) && xl_is_zext_free_vt(ext_vt, vt) && xl_is_type_desirable_for_op(st, ISD.ABS, ext_vt) &&
           xl_cmb_has_operation(c, ISD.ABS, ext_vt)
            return sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_get_node(dag, ISD.ABS, ext_vt, sd_get_node(dag, ISD.TRUNCATE, ext_vt, sd_op(dag, n0.node, 0))));
    }
    return SD_NULL;
}

// visitMERGE_VALUES
xl_visit_merge_values :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    // First add the users of this node to the work list so that they can be tried again once they have new operands.
    for sd_users(dag, n) if it != SD_NULL_NODE xl_cmb_add(c, it);
    mark := dag.deleted_log.count;
    // Replacing results may cause a different MERGE_VALUES to be CSE'd with N: iterate until no uses remain.
    while !sd_use_empty(dag, n) {
        ops := NewArray(sd_nops(dag, n), SDValue,, allocator = temp);
        for i: 0..ops.count - 1 ops[i] = sd_op(dag, n, cast(u32) i);
        sd_rauw_node_values(dag, n, ops);
    }
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    // deleteAndRecombine
    xl_cmb_delete_unused(c, n);
    return .{n, 0};   // Return N so it doesn't get rechecked!
}
