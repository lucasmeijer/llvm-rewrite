// DAGCombiner: division and remainder by constants, and the multiply-high nodes they produce.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitSDIV, visitSDIVLike, visitUDIV, visitUDIVLike,
// visitREM, simplifyDivRem, visitMULHS, visitMULHU, visitSMUL_LOHI, visitUMUL_LOHI, SimplifyNodeWithTwoResults),
// TargetLowering.cpp (BuildSDIV, BuildUDIV, buildSDIVPow2WithCMov), X86ISelLowering.cpp (BuildSDIVPow2,
// isIntDivCheap) and llvm/lib/Support/DivisionByConstantInfo.cpp (the magic numbers).
//
// Scalars up to 64 bits only (APInt arithmetic is done in u64 with explicit masking); wider divisions keep their
// libcalls. Not ported: the known-bits parts (SignBitIsZero -> udiv, computeKnownBits leading zeros for the
// unsigned magic, isKnownToBeAPowerOfTwo beyond constants, SimplifyDemandedBits), foldBinOpIntoSelect,
// buildOptimizedSREM, BuildExactSDIV/UDIV (exact divisions keep the generic magic path, which is also correct),
// useDivRem, the nested urem/srem folds. Each missing fold only changes code shape.

// Function::hasMinSize of the function being selected
xl_has_min_size :: (dag: *Sel_Dag) -> bool {
    #if SD_USE_MIR { f := mfn.ir_func; return f != NONE && fn_has_fn_attr(f, .MinSize); }
    else return false;
}

xl_mask :: inline (bits: s64) -> u64 { return ifx bits >= 64 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << cast(u64) bits) - 1; }
xl_const_val :: (dag: *Sel_Dag, v: SDValue) -> (bool, u64) {
    if sd_vopc(dag, v) != ISD.Constant return false, 0;
    bits := mvt_size_in_bits(sd_vt(dag, v));
    if bits > 64 return false, 0;
    return true, dag.n_aux[v.node] & xl_mask(bits);
}

// CombineTo(N, Lo, Hi) for a two-result node: both results replaced, N deleted; returns N (= "handled")
xl_cmb_combine_to2 :: (c: *Xl_Combiner, n: u32, r0: SDValue, r1: SDValue) -> SDValue {
    dag := c.dag;
    mark := dag.deleted_log.count;
    xl_cmb_add_with_users(c, r0.node);
    xl_cmb_add_with_users(c, r1.node);
    sd_replace_all_uses_with(dag, .{n, 0}, r0);
    sd_replace_all_uses_with(dag, .{n, 1}, r1);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    for sd_users(dag, r0.node) if it != SD_NULL_NODE xl_cmb_add(c, it);
    for sd_users(dag, r1.node) if it != SD_NULL_NODE xl_cmb_add(c, it);
    if dag.n_opc[n] != ISD.DELETED_NODE xl_cmb_delete_unused(c, n);
    return .{n, 0};
}

// ---------------------------------------------------------------- magic numbers (DivisionByConstantInfo.cpp)

// SignedDivisionByConstantInfo::get (W >= 3)
xl_sdiv_magic :: (d_in: u64, w: s64) -> (magic: u64, shift: s64) {
    m := xl_mask(w);
    d := d_in & m;
    sign_min := (cast(u64) 1) << cast(u64) (w - 1);
    neg := (d & sign_min) != 0;
    ad := ifx neg then (0 - d) & m else d;
    t := (sign_min + (d >> cast(u64) (w - 1))) & m;
    anc := (t - 1 - (t % ad)) & m;
    p := w - 1;
    q1 := sign_min / anc; r1 := sign_min % anc;
    q2 := sign_min / ad;  r2 := sign_min % ad;
    delta: u64;
    while true {
        p += 1;
        q1 = (q1 << 1) & m; r1 = (r1 << 1) & m;
        if r1 >= anc { q1 = (q1 + 1) & m; r1 = (r1 - anc) & m; }
        q2 = (q2 << 1) & m; r2 = (r2 << 1) & m;
        if r2 >= ad { q2 = (q2 + 1) & m; r2 = (r2 - ad) & m; }
        delta = (ad - r2) & m;
        if !(q1 < delta || (q1 == delta && r1 == 0)) break;
    }
    magic := (q2 + 1) & m;
    if neg magic = (0 - magic) & m;
    return magic, p - w;
}

// UnsignedDivisionByConstantInfo::get (d != 0, 1)
Xl_Udiv_Magic :: struct { magic: u64; is_add: bool; widen: bool; pre_shift: s64; post_shift: s64; }
xl_udiv_magic :: (d_in: u64, w: s64, leading_zeros: s64, allow_even := true, allow_widen := false) -> Xl_Udiv_Magic {
    m := xl_mask(w);
    d := d_in & m;
    r: Xl_Udiv_Magic;
    all_ones := xl_mask(w - leading_zeros);
    sign_min := (cast(u64) 1) << cast(u64) (w - 1);
    sign_max := sign_min - 1;
    nc := (all_ones - ((all_ones + 1 - d) & m) % d) & m;
    p := w - 1;
    q1 := sign_min / nc; r1 := sign_min % nc;
    q2 := sign_max / d;  r2 := sign_max % d;
    delta: u64;
    while true {
        p += 1;
        if r1 >= ((nc - r1) & m) {
            q1 = ((q1 << 1) + 1) & m;
            r1 = ((r1 << 1) - nc) & m;
        } else {
            q1 = (q1 << 1) & m;
            r1 = (r1 << 1) & m;
        }
        if ((r2 + 1) & m) >= ((d - r2) & m) {
            if q2 >= sign_max r.is_add = true;
            q2 = ((q2 << 1) + 1) & m;
            r2 = ((r2 << 1) + 1 - d) & m;
        } else {
            if q2 >= sign_min r.is_add = true;
            q2 = (q2 << 1) & m;
            r2 = ((r2 << 1) + 1) & m;
        }
        delta = (d - 1 - r2) & m;
        if !(p < w * 2 && (q1 < delta || (q1 == delta && r1 == 0))) break;
    }
    if r.is_add && (d & 1) == 0 && allow_even {
        pre := 0;
        while ((d >> cast(u64) pre) & 1) == 0 pre += 1;
        r2r := xl_udiv_magic(d >> cast(u64) pre, w, leading_zeros + pre);
        r2r.pre_shift = pre;
        return r2r;
    }
    r.magic = (q2 + 1) & m;
    r.post_shift = p - w;
    if r.is_add r.post_shift -= 1;
    r.pre_shift = 0;
    if r.is_add && allow_widen {
        // (2^W + Magic) << (2W - OriginalShift), a 2W-bit constant (W = 32 here)
        assert(w * 2 <= 64);
        original := r.post_shift + w + 1;
        r.magic = ((((cast(u64) 1) << cast(u64) w) + r.magic) << cast(u64) (w * 2 - original)) & xl_mask(w * 2);
        r.is_add = false;
        r.post_shift = 0;
        r.widen = true;
    }
    return r;
}

// ---------------------------------------------------------------- visitors

// simplifyDivRem (the scalar folds without undef divisors)
xl_simplify_div_rem :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    is_div := opc == ISD.SDIV || opc == ISD.UDIV;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    // X / undef, X / 0 -> undef (isUndef)
    k1ok, k1 := xl_const_val(dag, n1);
    if xl_is_undef(dag, n1) || (k1ok && k1 == 0) return sd_get_undef(dag, vt);
    // undef / X -> 0
    if xl_is_undef(dag, n0) return sd_get_constant(dag, 0, vt);
    // 0 / X -> 0
    k0ok, k0 := xl_const_val(dag, n0);
    if k0ok && k0 == 0 return n0;
    // X / X -> 1, X % X -> 0
    if n0 == n1 return sd_get_constant(dag, ifx is_div then cast(u64) 1 else 0, vt);
    // X / 1 -> X, X % 1 -> 0 (and every i1 division)
    if (k1ok && k1 == 1) || vt == .i1 return ifx is_div then n0 else sd_get_constant(dag, 0, vt);
    return SD_NULL;
}

xl_get_select :: (dag: *Sel_Dag, vt: MVT, cond: SDValue, t: SDValue, f: SDValue) -> SDValue {
    return sd_get_node(dag, ISD.SELECT, vt, cond, t, f);
}

// visitSDIV
xl_visit_sdiv :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    bits := mvt_size_in_bits(vt);
    ccvt := xl_setcc_result_type(c.st, vt);
    k1ok, k1 := xl_const_val(dag, n1);
    // fold (sdiv X, -1) -> 0-X
    if k1ok && k1 == xl_mask(bits) return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), n0);
    // fold (sdiv X, MIN_SIGNED) -> select(X == MIN_SIGNED, 1, 0)
    if k1ok && k1 == (cast(u64) 1) << cast(u64) (bits - 1)
        return xl_get_select(dag, vt, sd_get_setcc(dag, ccvt, n0, n1, ISD.SETEQ), sd_get_constant(dag, 1, vt), sd_get_constant(dag, 0, vt));
    v := xl_simplify_div_rem(c, n);
    if !sd_is_null(v) return v;
    v = xl_visit_sdiv_like(c, n0, n1, n);
    if !sd_is_null(v) {
        // If the corresponding remainder node exists, update its users with (Dividend - (Quotient * Divisor).
        rem := sd_get_node_if_exists(dag, ISD.SREM, dag.n_vts[n], .[n0, n1]);
        if rem != SD_NULL_NODE && !(dag.n_flags[n] & SDF_EXACT) {
            mul := sd_get_node(dag, ISD.MUL, vt, v, n1);
            sub := sd_get_node(dag, ISD.SUB, vt, n0, mul);
            xl_cmb_add(c, mul.node); xl_cmb_add(c, sub.node);
            xl_cmb_combine_to1(c, rem, sub);
        }
        return v;
    }
    return SD_NULL;
}

// CombineTo(N, Res) for a one-result node other than the one being combined
xl_cmb_combine_to1 :: (c: *Xl_Combiner, n: u32, r: SDValue) {
    dag := c.dag;
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, .{n, 0}, r);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    xl_cmb_add_with_users(c, r.node);
    if dag.n_opc[n] != ISD.DELETED_NODE xl_cmb_delete_unused(c, n);
}

// visitSDIVLike
xl_visit_sdiv_like :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    bits := mvt_size_in_bits(vt);
    if bits > 64 return SD_NULL;
    k1ok, k1 := xl_const_val(dag, n1);
    if !k1ok return SD_NULL;
    opaque := sd_is_opaque(dag, n1.node);
    m := xl_mask(bits);
    is_pow2 :: (x: u64) -> bool { return x != 0 && (x & (x - 1)) == 0; }
    neg := (0 - k1) & m;
    // fold (sdiv X, pow2) -> simple ops after legalize (non-exact; MaxDivRemBitWidthSupported is 128)
    if !(dag.n_flags[n] & SDF_EXACT) && k1 != 0 && !opaque && (is_pow2(k1) || is_pow2(neg)) {
        // X86TargetLowering::BuildSDIVPow2: CMOV form for i16/i32/i64 unless the divisor is 2 or -2
        if xl_has_min_size(dag) return .{n, 0};   // isIntDivCheap: lower SDIV as SDIV
        if (vt == .i16 || vt == .i32 || vt == .i64) && k1 != 2 && k1 != ((0 - cast(u64) 2) & m) && st_canUseCMOV(c.st)
            return xl_build_sdiv_pow2_with_cmov(c, n, k1, bits);
        // the generic expansion: sign splat, add the bias, shift (the IsOne/IsAllOnes/IsNeg selects fold away for a
        // constant divisor)
        sat := xl_shift_amount_ty(vt);
        lg: u64 = 0; a := ifx is_pow2(k1) then k1 else neg;
        while (a >> lg) > 1 lg += 1;
        c1 := sd_get_constant(dag, lg, sat);   // CTTZ(N1), a constant
        inexact := sd_get_constant(dag, cast(u64) bits - lg, sat);
        sign := sd_get_node(dag, ISD.SRA, vt, n0, sd_get_constant(dag, cast(u64) bits - 1, sat));
        xl_cmb_add(c, sign.node);
        srl := sd_get_node(dag, ISD.SRL, vt, sign, inexact);
        xl_cmb_add(c, srl.node);
        add := sd_get_node(dag, ISD.ADD, vt, n0, srl);
        xl_cmb_add(c, add.node);
        sra := sd_get_node(dag, ISD.SRA, vt, add, c1);
        xl_cmb_add(c, sra.node);
        if is_pow2(k1) && !(k1 == m) return sra;   // divisor > 0
        return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), sra);
    }
    // If integer divide is expensive and we satisfy the requirements, emit an alternate sequence.
    if xl_has_min_size(dag) return SD_NULL;   // isIntDivCheap / BuildSDIV's hasMinSize
    return xl_build_sdiv(c, n);
}

// TargetLowering::buildSDIVPow2WithCMov
xl_build_sdiv_pow2_with_cmov :: (c: *Xl_Combiner, n: u32, divisor: u64, bits: s64) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    m := xl_mask(bits);
    a := divisor; neg := (divisor >> cast(u64) (bits - 1)) & 1 != 0;
    lg2: u64 = 0;
    while ((a >> lg2) & 1) == 0 lg2 += 1;   // countr_zero
    n0 := sd_op(dag, n, 0);
    zero := sd_get_constant(dag, 0, vt);
    pow2_minus_one := sd_get_constant(dag, ((cast(u64) 1) << lg2) - 1, vt);
    ccvt := xl_setcc_result_type(c.st, vt);
    cmp := sd_get_setcc(dag, ccvt, n0, zero, ISD.SETLT);
    add := sd_get_node(dag, ISD.ADD, vt, n0, pow2_minus_one);
    cmov := sd_get_node(dag, ISD.SELECT, vt, cmp, add, n0);
    xl_cmb_add(c, cmp.node); xl_cmb_add(c, add.node); xl_cmb_add(c, cmov.node);
    sra := sd_get_node(dag, ISD.SRA, vt, cmov, sd_get_constant(dag, lg2, xl_shift_amount_ty(vt)));
    if !neg return sra;
    xl_cmb_add(c, sra.node);
    _ = m;
    return sd_get_node(dag, ISD.SUB, vt, zero, sra);
}

// TargetLowering::BuildSDIV (scalar, non-exact; exact divisions use the same sequence)
xl_build_sdiv :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    bits := mvt_size_in_bits(vt);
    if bits > 64 || bits < 3 return SD_NULL;
    mul_vt := MVT.INVALID_SIMPLE_VALUE_TYPE;
    if !xl_is_type_legal(st, vt) {
        if xl_type_action_mvt(st, vt) != TA_PROMOTE_INTEGER return SD_NULL;
        mul_vt = xl_type_to_transform_to_mvt(st, vt);
        if mvt_size_in_bits(mul_vt) < 2 * bits || !xl_is_operation_legal(st, ISD.MUL, mul_vt) return SD_NULL;
    }
    has_mulhs := xl_cmb_legal_or_custom(c, ISD.MULHS, vt);
    has_smul_lohi := xl_cmb_legal_or_custom(c, ISD.SMUL_LOHI, vt);
    if xl_is_type_legal(st, vt) && !has_mulhs && !has_smul_lohi && mul_vt == .INVALID_SIMPLE_VALUE_TYPE {
        wide := mvt_get_integer_vt(cast(u32) (bits * 2));
        if wide != .INVALID_SIMPLE_VALUE_TYPE && xl_is_operation_legal_or_custom(st, ISD.MUL, wide) mul_vt = wide;
    }
    if !has_mulhs && !has_smul_lohi && mul_vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    ok, divisor := xl_const_val(dag, n1);
    if !ok || divisor == 0 return SD_NULL;
    m := xl_mask(bits);
    sign_min := (cast(u64) 1) << cast(u64) (bits - 1);
    magic, shift := xl_sdiv_magic(divisor, bits);
    numerator_factor: s64 = 0;
    shift_mask: s64 = -1;
    d_neg := (divisor & sign_min) != 0;
    m_neg := (magic & sign_min) != 0;
    if divisor == 1 || divisor == m {
        numerator_factor = ifx divisor == 1 then cast(s64) 1 else -1;
        magic = 0; shift = 0; shift_mask = 0;
    } else if !d_neg && m_neg {
        numerator_factor = 1;   // If d > 0 and m < 0, add the numerator.
    } else if d_neg && magic != 0 && !m_neg {
        numerator_factor = -1;  // If d < 0 and m > 0, subtract the numerator.
    }
    sat := xl_shift_amount_ty(vt);
    magic_factor := sd_get_constant(dag, magic, vt);
    factor := sd_get_constant(dag, (cast,no_check(u64) numerator_factor) & m, vt);
    shift_c := sd_get_constant(dag, cast(u64) shift, sat);
    shift_mask_c := sd_get_constant(dag, (cast,no_check(u64) shift_mask) & m, vt);
    // Multiply the numerator (operand 0) by the magic value.
    q: SDValue;
    if has_mulhs q = sd_get_node(dag, ISD.MULHS, vt, n0, magic_factor);
    else if has_smul_lohi { lohi := sd_get_node_vts(dag, ISD.SMUL_LOHI, sd_get_vt_list(dag, vt, vt), .[n0, magic_factor]); q = .{lohi.node, 1}; }
    else {
        x := sd_get_node(dag, ISD.SIGN_EXTEND, mul_vt, n0);
        y := sd_get_node(dag, ISD.SIGN_EXTEND, mul_vt, magic_factor);
        y = sd_get_node(dag, ISD.MUL, mul_vt, x, y);
        y = sd_get_node(dag, ISD.SRL, mul_vt, y, sd_get_constant(dag, cast(u64) bits, xl_shift_amount_ty(mul_vt)));
        q = sd_get_node(dag, ISD.TRUNCATE, vt, y);
    }
    xl_cmb_add(c, q.node);
    // (Optionally) Add/subtract the numerator using Factor.
    f := sd_get_node(dag, ISD.MUL, vt, n0, factor);
    xl_cmb_add(c, f.node);
    q = sd_get_node(dag, ISD.ADD, vt, q, f);
    xl_cmb_add(c, q.node);
    // Shift right algebraic by shift value.
    q = sd_get_node(dag, ISD.SRA, vt, q, shift_c);
    xl_cmb_add(c, q.node);
    // Extract the sign bit, mask it and add it to the quotient.
    t := sd_get_node(dag, ISD.SRL, vt, q, sd_get_constant(dag, cast(u64) bits - 1, sat));
    xl_cmb_add(c, t.node);
    t = sd_get_node(dag, ISD.AND, vt, t, shift_mask_c);
    xl_cmb_add(c, t.node);
    return sd_get_node(dag, ISD.ADD, vt, q, t);
}

// isOperationLegalOrCustom(Op, VT, IsAfterLegalization = LegalOperations)
xl_cmb_legal_or_custom :: (c: *Xl_Combiner, op: u32, vt: MVT) -> bool {
    if c.legal_operations return xl_is_operation_legal(c.st, op, vt);
    return xl_is_operation_legal_or_custom(c.st, op, vt);
}

// visitUDIV
xl_visit_udiv :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return xl_visit_udiv_urem_vector(c, n);
    if mvt_size_in_bits(vt) > 64 return SD_NULL;
    bits := mvt_size_in_bits(vt);
    ccvt := xl_setcc_result_type(c.st, vt);
    k1ok, k1 := xl_const_val(dag, n1);
    // fold (udiv X, -1) -> select(X == -1, 1, 0)
    if k1ok && k1 == xl_mask(bits)
        return xl_get_select(dag, vt, sd_get_setcc(dag, ccvt, n0, n1, ISD.SETEQ), sd_get_constant(dag, 1, vt), sd_get_constant(dag, 0, vt));
    v := xl_simplify_div_rem(c, n);
    if !sd_is_null(v) return v;
    v = xl_visit_udiv_like(c, n0, n1, n);
    if !sd_is_null(v) {
        rem := sd_get_node_if_exists(dag, ISD.UREM, dag.n_vts[n], .[n0, n1]);
        if rem != SD_NULL_NODE && !(dag.n_flags[n] & SDF_EXACT) {
            mul := sd_get_node(dag, ISD.MUL, vt, v, n1);
            sub := sd_get_node(dag, ISD.SUB, vt, n0, mul);
            xl_cmb_add(c, mul.node); xl_cmb_add(c, sub.node);
            xl_cmb_combine_to1(c, rem, sub);
        }
        return v;
    }
    // (useDivRem: not ported) Simplify the operands using demanded-bits information; this just enables constant
    // folding based on known bits.
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    return SD_NULL;
}

// visitUDIVLike
xl_visit_udiv_like :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    if mvt_size_in_bits(vt) > 64 return SD_NULL;
    k1ok, k1 := xl_const_val(dag, n1);
    if !k1ok return SD_NULL;
    // fold (udiv x, (1 << c)) -> x >>u c
    if !sd_is_opaque(dag, n1.node) && k1 != 0 && (k1 & (k1 - 1)) == 0 {
        lg: u64 = 0; while (k1 >> lg) > 1 lg += 1;
        return sd_get_node(dag, ISD.SRL, vt, n0, sd_get_constant(dag, lg, xl_shift_amount_ty(vt)));
    }
    // (fold (udiv x, (shl c, y)): N1 is a constant here)
    // fold (udiv x, c) -> alternate
    if xl_has_min_size(dag) return SD_NULL;
    return xl_build_udiv(c, n);
}

// TargetLowering::BuildUDIV (scalar)
xl_build_udiv :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    bits := mvt_size_in_bits(vt);
    if bits > 64 || bits < 2 return SD_NULL;
    mul_vt := MVT.INVALID_SIMPLE_VALUE_TYPE;
    if !xl_is_type_legal(st, vt) {
        if xl_type_action_mvt(st, vt) != TA_PROMOTE_INTEGER return SD_NULL;
        mul_vt = xl_type_to_transform_to_mvt(st, vt);
        if mvt_size_in_bits(mul_vt) < 2 * bits || !xl_is_operation_legal(st, ISD.MUL, mul_vt) return SD_NULL;
    }
    has_mulhu := xl_cmb_legal_or_custom(c, ISD.MULHU, vt);
    has_umul_lohi := xl_cmb_legal_or_custom(c, ISD.UMUL_LOHI, vt);
    if xl_is_type_legal(st, vt) && !has_mulhu && !has_umul_lohi && mul_vt == .INVALID_SIMPLE_VALUE_TYPE {
        wide := mvt_get_integer_vt(cast(u32) (bits * 2));
        if wide != .INVALID_SIMPLE_VALUE_TYPE && xl_is_operation_legal_or_custom(st, ISD.MUL, wide) mul_vt = wide;
    }
    if !has_mulhu && !has_umul_lohi && mul_vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    ok, divisor := xl_const_val(dag, n1);
    if !ok || divisor == 0 return SD_NULL;
    // Try to use leading zeros of the dividend to reduce the multiplier and avoid expensive fixups.
    known_leading_zeros := 0;
    { k := sd_compute_known_bits(dag, n0); if k.bits known_leading_zeros = cast(s64) kb_count_min_leading_zeros(k); }
    // Allow i32 to be widened to i64 for uncooperative divisors if i64 MULHU or UMUL_LOHI is supported.
    has_wide_mulhu := vt == .i32 && xl_cmb_legal_or_custom(c, ISD.MULHU, .i64);
    has_wide_umul_lohi := vt == .i32 && xl_cmb_legal_or_custom(c, ISD.UMUL_LOHI, .i64);
    allow_widen := has_wide_mulhu || has_wide_umul_lohi;
    allow_even_to_widen := allow_widen;   // isZExtFree(i32, i64) on x86-64
    if divisor == 1 return n0;   // (the select on IsOne folds for a constant divisor)
    clz := 0; while clz < bits && ((divisor >> cast(u64) (bits - 1 - clz)) & 1) == 0 clz += 1;
    mg := xl_udiv_magic(divisor, bits, min(known_leading_zeros, clz), !allow_even_to_widen, allow_widen);
    sat := xl_shift_amount_ty(vt);
    if mg.widen {
        // (WideSVT(x) * MagicFactor) >> WideSVTBits
        magic := sd_get_constant(dag, mg.magic, .i64);
        wide_n0 := sd_get_node(dag, ISD.ZERO_EXTEND, .i64, n0);
        high: SDValue;
        if has_wide_mulhu high = sd_get_node(dag, ISD.MULHU, .i64, wide_n0, magic);
        else { lohi := sd_get_node_vts(dag, ISD.UMUL_LOHI, sd_get_vt_list(dag, .i64, .i64), .[wide_n0, magic]); high = .{lohi.node, 1}; }
        xl_cmb_add(c, high.node);
        return sd_get_node(dag, ISD.TRUNCATE, vt, high);
    }
    q := n0;
    if mg.pre_shift != 0 {
        q = sd_get_node(dag, ISD.SRL, vt, q, sd_get_constant(dag, cast(u64) mg.pre_shift, sat));
        xl_cmb_add(c, q.node);
    }
    get_mulhu :: (c: *Xl_Combiner, x_in: SDValue, y_in: SDValue, vt: MVT, mul_vt: MVT, has_mulhu: bool, has_umul_lohi: bool) -> SDValue {
        dag := c.dag;
        if has_mulhu return sd_get_node(dag, ISD.MULHU, vt, x_in, y_in);
        if has_umul_lohi { lohi := sd_get_node_vts(dag, ISD.UMUL_LOHI, sd_get_vt_list(dag, vt, vt), .[x_in, y_in]); return .{lohi.node, 1}; }
        x := sd_get_node(dag, ISD.ZERO_EXTEND, mul_vt, x_in);
        y := sd_get_node(dag, ISD.ZERO_EXTEND, mul_vt, y_in);
        y = sd_get_node(dag, ISD.MUL, mul_vt, x, y);
        y = sd_get_node(dag, ISD.SRL, mul_vt, y, sd_get_constant(dag, cast(u64) mvt_size_in_bits(vt), xl_shift_amount_ty(mul_vt)));
        return sd_get_node(dag, ISD.TRUNCATE, vt, y);
    }
    q = get_mulhu(c, q, sd_get_constant(dag, mg.magic, vt), vt, mul_vt, has_mulhu, has_umul_lohi);
    xl_cmb_add(c, q.node);
    if mg.is_add {
        npq := sd_get_node(dag, ISD.SUB, vt, n0, q);
        xl_cmb_add(c, npq.node);
        npq = sd_get_node(dag, ISD.SRL, vt, npq, sd_get_constant(dag, 1, sat));
        xl_cmb_add(c, npq.node);
        q = sd_get_node(dag, ISD.ADD, vt, npq, q);
        xl_cmb_add(c, q.node);
    }
    if mg.post_shift != 0 {
        q = sd_get_node(dag, ISD.SRL, vt, q, sd_get_constant(dag, cast(u64) mg.post_shift, sat));
    }
    return q;
}

// visitREM
xl_visit_rem :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return ifx opc == ISD.UREM then xl_visit_udiv_urem_vector(c, n) else SD_NULL;
    if mvt_size_in_bits(vt) > 64 return SD_NULL;
    bits := mvt_size_in_bits(vt);
    is_signed := opc == ISD.SREM;
    ccvt := xl_setcc_result_type(c.st, vt);
    k1ok, k1 := xl_const_val(dag, n1);
    // fold (urem X, -1) -> select(FX == -1, 0, FX)
    if !is_signed && k1ok && k1 == xl_mask(bits) {
        f0 := sd_get_node(dag, ISD.FREEZE, vt, n0);
        eq := sd_get_setcc(dag, ccvt, f0, n1, ISD.SETEQ);
        return xl_get_select(dag, vt, eq, sd_get_constant(dag, 0, vt), f0);
    }
    v := xl_simplify_div_rem(c, n);
    if !sd_is_null(v) return v;
    if !is_signed && k1ok && k1 != 0 && (k1 & (k1 - 1)) == 0 {
        // fold (urem x, pow2) -> (and x, pow2-1)
        add := sd_get_node(dag, ISD.ADD, vt, n1, sd_get_all_ones_constant(dag, vt));
        xl_cmb_add(c, add.node);
        return sd_get_node(dag, ISD.AND, vt, n0, add);
    }
    // If X/C can be simplified by the division-by-constant logic, lower X%C to the equivalent of X-X/C*C.
    if k1ok && k1 != 0 && !xl_has_min_size(dag) {
        div := ifx is_signed then xl_visit_sdiv_like(c, n0, n1, n) else xl_visit_udiv_like(c, n0, n1, n);
        if !sd_is_null(div) && div.node != n {
            div_opc: u32 = ifx is_signed then cast(u32) ISD.SDIV else ISD.UDIV;
            dn := sd_get_node_if_exists(dag, div_opc, dag.n_vts[n], .[n0, n1]);
            if dn != SD_NULL_NODE xl_cmb_combine_to1(c, dn, div);
            mul := sd_get_node(dag, ISD.MUL, vt, div, n1);
            sub := sd_get_node(dag, ISD.SUB, vt, n0, mul);
            xl_cmb_add(c, div.node); xl_cmb_add(c, mul.node);
            return sub;
        }
    }
    return SD_NULL;
}

// SimplifyNodeWithTwoResults (the first two cases)
xl_simplify_two_results :: (c: *Xl_Combiner, n: u32, lo_op: u32, hi_op: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    ops := sd_node_ops(dag, n);
    hi_exists := !xl_value_unused(dag, .{n, 1});
    if !hi_exists && (!c.legal_operations || xl_is_operation_legal_or_custom(c.st, lo_op, vt)) {
        r := sd_get_node(dag, lo_op, vt, ..ops);
        return xl_cmb_combine_to2(c, n, r, r);
    }
    lo_exists := !xl_value_unused(dag, .{n, 0});
    if !lo_exists && (!c.legal_operations || xl_is_operation_legal_or_custom(c.st, hi_op, vt)) {
        r := sd_get_node(dag, hi_op, vt, ..ops);
        return xl_cmb_combine_to2(c, n, r, r);
    }
    return SD_NULL;
}
xl_value_unused :: (dag: *Sel_Dag, v: SDValue) -> bool {
    for u: sd_users(dag, v.node) {
        if u == SD_NULL_NODE continue;
        for i: 0..cast(s64) sd_nops(dag, u) - 1 { o := sd_op(dag, u, cast(u32) i); if o.node == v.node && o.res == v.res return false; }
    }
    // a handle (the root) also counts as a use
    if dag.root.node == v.node && dag.root.res == v.res return false;
    return true;
}

// visitSMUL_LOHI / visitUMUL_LOHI
xl_visit_mul_lohi :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    signed := sd_opc(dag, n) == ISD.SMUL_LOHI;
    r := xl_simplify_two_results(c, n, ISD.MUL, ifx signed then cast(u32) ISD.MULHS else ISD.MULHU);
    if !sd_is_null(r) return r;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;
    if !signed {
        ok, k := xl_const_val(dag, n1);
        // (umul_lohi N0, 0) -> (0, 0); (umul_lohi N0, 1) -> (N0, 0)
        if ok && k == 0 && !xl_is_constant_node(dag, n0) { z := sd_get_constant(dag, 0, vt); return xl_cmb_combine_to2(c, n, z, z); }
        if ok && k == 1 && !xl_is_constant_node(dag, n0) { z := sd_get_constant(dag, 0, vt); return xl_cmb_combine_to2(c, n, n0, z); }
    }
    // If the type twice as wide is legal, transform the mulhu to a wider multiply plus a shift.
    size := mvt_size_in_bits(vt);
    new_vt := mvt_get_integer_vt(cast(u32) (size * 2));
    if new_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_operation_legal(c.st, ISD.MUL, new_vt) {
        ext: u32 = ifx signed then cast(u32) ISD.SIGN_EXTEND else ISD.ZERO_EXTEND;
        lo := sd_get_node(dag, ext, new_vt, n0);
        hi := sd_get_node(dag, ext, new_vt, n1);
        lo = sd_get_node(dag, ISD.MUL, new_vt, lo, hi);
        hi = sd_get_node(dag, ISD.SRL, new_vt, lo, sd_get_constant(dag, cast(u64) size, xl_shift_amount_ty(new_vt)));
        hi = sd_get_node(dag, ISD.TRUNCATE, vt, hi);
        lo = sd_get_node(dag, ISD.TRUNCATE, vt, lo);
        return xl_cmb_combine_to2(c, n, lo, hi);
    }
    return SD_NULL;
}

// visitMULHS / visitMULHU (scalar)
xl_visit_mulh :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    signed := opc == ISD.MULHS;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) {
        // fold (mulhu x, (1 << c)) -> x >> (bitwidth - c), here for a splat BUILD_VECTOR of one power of two > 1
        // (the other vector folds are not ported)
        if signed || mvt_is_extended(vt) || sd_opc(dag, n1.node) != ISD.BUILD_VECTOR return SD_NULL;
        if c.legal_operations && !xl_is_operation_legal_or_custom(c.st, ISD.SRL, vt) return SD_NULL;
        ebits := mvt_size_in_bits(mvt_vector_element_type(vt));
        if ebits > 64 return SD_NULL;
        k0: u64 = 0;
        for i: 0..cast(s64) sd_nops(dag, n1.node) - 1 {
            e := sd_op(dag, n1.node, cast(u32) i);
            if sd_vopc(dag, e) != ISD.Constant || sd_is_opaque(dag, e.node) || mvt_size_in_bits(sd_vt(dag, e)) > 64 return SD_NULL;
            k := dag.n_aux[e.node] & xl_mask(ebits);
            if i == 0 k0 = k; else if k != k0 return SD_NULL;
        }
        if k0 <= 1 || (k0 & (k0 - 1)) != 0 return SD_NULL;
        lg: u64 = 0; while (k0 >> lg) > 1 lg += 1;
        return sd_get_node(dag, ISD.SRL, vt, n0, sd_get_constant(dag, cast(u64) ebits - lg, vt));
    }
    size := mvt_size_in_bits(vt);
    ok, k := xl_const_val(dag, n1);
    if ok && k == 0 return n1;
    if ok && k == 1 {
        if signed return sd_get_node(dag, ISD.SRA, vt, n0, sd_get_constant(dag, cast(u64) size - 1, xl_shift_amount_ty(vt)));
        return sd_get_constant(dag, 0, vt);
    }
    if xl_is_undef(dag, n0) || xl_is_undef(dag, n1) return sd_get_constant(dag, 0, vt);
    if !signed && ok && !sd_is_opaque(dag, n1.node) && k != 0 && (k & (k - 1)) == 0 {
        // mulhu x, (1 << c) -> x >> (bitwidth - c)
        lg: u64 = 0; while (k >> lg) > 1 lg += 1;
        return sd_get_node(dag, ISD.SRL, vt, n0, sd_get_constant(dag, cast(u64) size - lg, xl_shift_amount_ty(vt)));
    }
    if !xl_is_operation_legal_or_custom(c.st, opc, vt) {
        new_vt := mvt_get_integer_vt(cast(u32) (size * 2));
        if new_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_operation_legal(c.st, ISD.MUL, new_vt) {
            ext: u32 = ifx signed then cast(u32) ISD.SIGN_EXTEND else ISD.ZERO_EXTEND;
            a := sd_get_node(dag, ext, new_vt, n0);
            b := sd_get_node(dag, ext, new_vt, n1);
            b = sd_get_node(dag, ISD.MUL, new_vt, a, b);
            b = sd_get_node(dag, ISD.SRL, new_vt, b, sd_get_constant(dag, cast(u64) size, xl_shift_amount_ty(new_vt)));
            return sd_get_node(dag, ISD.TRUNCATE, vt, b);
        }
    }
    return SD_NULL;
}

// ---------------------------------------------------------------- (sext/zext (load x)) -> extload

// visitSIGN_EXTEND / visitZERO_EXTEND, only the tryToFoldExtOfLoad step (the folds before it in LLVM never apply
// when the operand is a load). Loads whose value also feeds a SETCC are left alone (ExtendSetCCUses is not
// ported), as are frozen loads.
xl_visit_ext :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0);
    if mvt_is_vector(vt) || sd_vopc(dag, n0) != ISD.LOAD || n0.res != 0 return SD_NULL;
    ld := n0.node;
    if sd_load_ext_type(dag, ld) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, ld) != ISD.UNINDEXED return SD_NULL;
    ext_type: u32 = ifx opc == ISD.SIGN_EXTEND then cast(u32) ISD.SEXTLOAD else ISD.ZEXTLOAD;
    ext_opc := opc;
    // zext nneg: a sext if a signed SETCC uses the load
    if opc == ISD.ZERO_EXTEND && (dag.n_flags[n] & SDF_NONNEG) {
        for u: sd_users(dag, ld) if u != SD_NULL_NODE && sd_opc(dag, u) == ISD.SETCC && sd_cc_is_signed(sd_cond_code(dag, sd_op(dag, u, 2))) {
            ext_type = ISD.SEXTLOAD; ext_opc = ISD.SIGN_EXTEND; break;
        }
    }
    m := dag.mmos[dag.n_mmo[ld]];
    simple := !(m.flags & SD_MMO_VOLATILE) && m.ordering == 0;
    if (c.legal_operations || !simple) && xl_load_ext_action_mvt(c.st, ext_type, vt, sd_vt(dag, n0)) != LA_LEGAL return SD_NULL;
    // ExtendUsesToFormExtLoad (without SETCC rewriting): other users of the loaded value
    one_use := true;
    for u: sd_users(dag, ld) {
        if u == SD_NULL_NODE || u == n continue;
        uses_val := false;
        for i: 0..cast(s64) sd_nops(dag, u) - 1 { o := sd_op(dag, u, cast(u32) i); if o.node == ld && o.res == 0 uses_val = true; }
        if !uses_val continue;
        one_use = false;
        if sd_opc(dag, u) == ISD.SETCC return SD_NULL;
        // (isTruncateFree(VT, N0VT) is true for x86 scalar integers; both-live-out CopyToReg case: no SETCCs to
        //  extend, so LLVM declines)
        if sd_opc(dag, u) == ISD.CopyToReg {
            for nu: sd_users(dag, n) if nu != SD_NULL_NODE && sd_opc(dag, nu) == ISD.CopyToReg return SD_NULL;
        }
    }
    saved := dag.cur_order;
    dag.cur_order = dag.n_order[ld];   // SDLoc(Load)
    ext_load := sd_get_ext_load(dag, ext_type, vt, sd_op(dag, ld, 0), sd_op(dag, ld, 1), sd_vt(dag, n0), dag.n_mmo[ld]);
    dag.cur_order = saved;
    if one_use {
        mark := dag.deleted_log.count;
        sd_replace_all_uses_with(dag, .{ld, 1}, .{ext_load.node, 1});
        for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
        xl_cmb_combine_to1(c, n, ext_load);
        if dag.n_opc[ld] != ISD.DELETED_NODE xl_cmb_delete_unused(c, ld);
    } else {
        xl_cmb_combine_to1(c, n, ext_load);
        saved2 := dag.cur_order;
        dag.cur_order = dag.n_order[ld];
        trunc := sd_get_node(dag, ISD.TRUNCATE, sd_vt(dag, n0), ext_load);
        dag.cur_order = saved2;
        // CombineTo(Load, Trunc, ExtLoad.getValue(1))
        if dag.n_opc[ld] != ISD.DELETED_NODE xl_cmb_combine_to2(c, ld, trunc, .{ext_load.node, 1});
    }
    return .{n, 0};   // Return N so it doesn't get rechecked!
}

// ---------------------------------------------------------------- known bits (a small computeKnownBits)

// SelectionDAG::computeKnownBits, the Zero half (sd_known_bits.jai)
xl_known_zero :: (dag: *Sel_Dag, v: SDValue, depth := 0) -> u64 {
    return sd_compute_known_bits(dag, v, depth).zero;
}

// visitAND: (and x, c) -> x when the bits c clears are known zero in x (what SimplifyDemandedBits concludes for an
// AND whose demanded bits are all known: "all of the demanded bits are known one on one side")
xl_visit_and :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    m := xl_mask(mvt_size_in_bits(vt));
    ok, k := xl_const_val(dag, n1);
    if ok {
        // fold (and x, 0) -> 0, (and x, -1) -> x (getNode does these too)
        if k == 0 return n1;
        if k == m return n0;
        if (xl_known_zero(dag, n0) | k) & m == m return n0;
        // fold (and (any_ext V), c) -> (zero_ext V) if 'and' only clears top bits.
        if sd_vopc(dag, n0) == ISD.ANY_EXTEND {
            v := sd_op(dag, n0.node, 0);
            vb := mvt_size_in_bits(sd_vt(dag, v));
            if !mvt_is_vector(sd_vt(dag, v)) && vb <= 64 && sd_masked_value_is_zero(dag, v, ~k & xl_mask(vb))
                return sd_get_node(dag, ISD.ZERO_EXTEND, vt, v);
        }
    }
    // fold (and (sign_extend_inreg x, i16 to i32), 1) -> (and x, 1)
    // fold (and (sra)) -> (and (srl)) when possible. (xl_demanded_bits.jai)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    return SD_NULL;
}

// visitUDIV / visitREM (UREM) for a vector divided by a BUILD_VECTOR of constants: the pow2 folds
// (udiv x, pow2) -> srl, (urem x, pow2) -> and, and BuildUDIV's vector form (the remainder as X - X/C*C).
// Narrower than LLVM, which keeps the vector forms here only when the legalised code needs no custom lowering
// we lack; everything else returns no change (the division then unrolls to scalars in LegalizeVectorOps):
//   - every divisor element is a constant other than 0, 1 and all-ones (no select for 1 / -1 lanes);
//   - MULHU is Legal (not Custom) for the legal vector type (v8i16 with SSE2, v16i16 with AVX2);
//   - the pre/post shifts are uniform (non-uniform vXi16 shifts need LowerShift's MULHU/blend forms);
//   - the dividend's known leading zeros are not used (KnownLeadingZeros = 0 always gives a correct magic).
xl_visit_udiv_urem_vector :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    opc := sd_opc(dag, n);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_extended(vt) || sd_opc(dag, n1.node) != ISD.BUILD_VECTOR return SD_NULL;
    elt_bits := mvt_size_in_bits(mvt_vector_element_type(vt));
    if elt_bits > 64 return SD_NULL;
    m := xl_mask(elt_bits);
    nops := sd_nops(dag, n1.node);
    divs: [..] u64; divs.allocator = temp;
    all_pow2 := true;
    for i: 0..cast(s64) nops - 1 {
        e := sd_op(dag, n1.node, cast(u32) i);
        if sd_vopc(dag, e) != ISD.Constant || mvt_size_in_bits(sd_vt(dag, e)) > 64 return SD_NULL;
        d := dag.n_aux[e.node] & m;   // (AllowTruncation)
        if d == 0 || d == 1 || d == m return SD_NULL;
        if (d & (d - 1)) != 0 all_pow2 = false;
        array_add(*divs, d);
    }
    log2 :: (d: u64) -> u64 { lg: u64 = 0; while (d >> lg) > 1 lg += 1; return lg; }
    if all_pow2 {
        if opc == ISD.UREM {
            // fold (urem x, pow2) -> (and x, pow2-1)
            add := sd_get_node(dag, ISD.ADD, vt, n1, sd_get_all_ones_constant(dag, vt));
            xl_cmb_add(c, add.node);
            return sd_get_node(dag, ISD.AND, vt, n0, add);
        }
        // fold (udiv x, (1 << c)) -> x >>u c (uniform shift amounts only, see above)
        for divs if it != divs[0] return SD_NULL;
        return sd_get_node(dag, ISD.SRL, vt, n0, sd_get_constant(dag, log2(divs[0]), vt));
    }
    if xl_has_min_size(dag) return SD_NULL;
    // BuildUDIV: QueryVT = getLegalTypeToTransformTo(VT), the same element type
    qvt := vt;
    while !xl_is_type_legal(st, qvt) {
        if xl_type_action_mvt(st, qvt) != TA_WIDEN_VECTOR return SD_NULL;
        qvt = xl_type_to_transform_to_mvt(st, qvt);
    }
    if !mvt_is_vector(qvt) || mvt_vector_element_type(qvt) != mvt_vector_element_type(vt) return SD_NULL;
    if !xl_is_operation_legal(st, ISD.MULHU, qvt) return SD_NULL;
    if dag.n_flags[n] & SDF_EXACT return SD_NULL;   // (BuildExactUDIV not ported)
    pre: s64 = -1; post: s64 = -1; use_npq := false;
    magics: [..] SDValue; magics.allocator = temp;
    npqs: [..] SDValue; npqs.allocator = temp;
    elt_vt := mvt_vector_element_type(vt);
    for d: divs {
        mg := xl_udiv_magic(d, elt_bits, 0);
        if mg.widen return SD_NULL;
        if (pre >= 0 && pre != mg.pre_shift) || (post >= 0 && post != mg.post_shift) return SD_NULL;
        pre = mg.pre_shift; post = mg.post_shift;
        array_add(*magics, sd_get_constant(dag, mg.magic, elt_vt));
        array_add(*npqs, sd_get_constant(dag, ifx mg.is_add then (cast(u64) 1) << cast(u64) (elt_bits - 1) else 0, elt_vt));
        use_npq |= mg.is_add;
    }
    magic := sd_get_build_vector(dag, vt, magics);
    npq_factor := sd_get_build_vector(dag, vt, npqs);
    q := n0;
    if pre != 0 {
        q = sd_get_node(dag, ISD.SRL, vt, q, sd_get_constant(dag, cast(u64) pre, vt));
        xl_cmb_add(c, q.node);
    }
    q = sd_get_node(dag, ISD.MULHU, vt, q, magic);
    xl_cmb_add(c, q.node);
    if use_npq {
        npq := sd_get_node(dag, ISD.SUB, vt, n0, q);
        xl_cmb_add(c, npq.node);
        // For vectors we might have a mix of non-NPQ/NPQ paths, so use MULHU to act as a SRL-by-1 for NPQ, else
        // multiply by zero.
        npq = sd_get_node(dag, ISD.MULHU, vt, npq, npq_factor);
        xl_cmb_add(c, npq.node);
        q = sd_get_node(dag, ISD.ADD, vt, npq, q);
        xl_cmb_add(c, q.node);
    }
    if post != 0 {
        q = sd_get_node(dag, ISD.SRL, vt, q, sd_get_constant(dag, cast(u64) post, vt));
        xl_cmb_add(c, q.node);
    }
    // (the select on IsOne folds: no divisor element is 1)
    if opc == ISD.UDIV {
        rem := sd_get_node_if_exists(dag, ISD.UREM, dag.n_vts[n], .[n0, n1]);
        if rem != SD_NULL_NODE {
            mul := sd_get_node(dag, ISD.MUL, vt, q, n1);
            sub := sd_get_node(dag, ISD.SUB, vt, n0, mul);
            xl_cmb_add(c, mul.node); xl_cmb_add(c, sub.node);
            xl_cmb_combine_to1(c, rem, sub);
        }
        return q;
    }
    // X % C -> X - X/C*C
    dn := sd_get_node_if_exists(dag, ISD.UDIV, dag.n_vts[n], .[n0, n1]);
    if dn != SD_NULL_NODE xl_cmb_combine_to1(c, dn, q);
    mul := sd_get_node(dag, ISD.MUL, vt, q, n1);
    sub := sd_get_node(dag, ISD.SUB, vt, n0, mul);
    xl_cmb_add(c, q.node); xl_cmb_add(c, mul.node);
    return sub;
}
