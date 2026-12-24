// DAGCombiner's integer <-> FP conversion visitors (visitSINT_TO_FP, visitUINT_TO_FP, visitFP_TO_SINT,
// visitFP_TO_UINT with FoldIntToFPToInt and the constant folds of FoldConstantArithmetic) and
// visitSCALAR_TO_VECTOR.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitSINT_TO_FP, visitUINT_TO_FP, foldFPToIntToFP,
// FoldIntToFPToInt, visitFP_TO_SINT, visitFP_TO_UINT, visitSCALAR_TO_VECTOR) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (the [SU]INT_TO_FP / FP_TO_[SU]INT cases of
// FoldConstantArithmetic, isSafeToSpeculativelyExecute).
//
// Constant folding covers f32 / f64 and integers up to 64 bits (scalars and BUILD_VECTORs of them); other widths
// are left unfolded. foldFPToIntToFP needs a legal FTRUNC (SSE4.1 roundsd); with it, the fold is not ported yet
// (canIgnoreSignBitOfZero), so it never fires.

// an f32 / f64 ConstantFP of value x
xl_fp_constant :: (dag: *Sel_Dag, vt: MVT, x: float64) -> SDValue {
    bits: u64;
    if vt == .f32 { f := cast(float32) x; bits = cast(u64) (cast(*u32) *f).*; }
    else { f := x; bits = (cast(*u64) *f).*; }
    return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(vt), .[bits]), vt);
}

// the IEEE bits of an integer converted to f32 / f64 with round-to-nearest-even (APFloat::convertFromAPInt)
xl_int_to_fp_bits :: (v_in: u64, bits: u32, is_signed: bool, vt: MVT) -> u64 {
    v := v_in & xl_db_mask(cast(s64) bits);
    neg := false;
    if is_signed && bits < 64 && (v & ((cast(u64) 1) << (bits - 1))) { v = (~v + 1) & xl_db_mask(cast(s64) bits); neg = true; }
    else if is_signed && bits == 64 && (v & 0x8000_0000_0000_0000) { v = ~v + 1; neg = true; }
    // v is the magnitude (unsigned); convert with one rounding: halve with a sticky bit when the top bit is set
    if vt == .f32 {
        f: float32;
        if v & 0x8000_0000_0000_0000 { f = cast(float32) cast,no_check(s64) ((v >> 1) | (v & 1)); f *= 2; }
        else f = cast(float32) cast,no_check(s64) v;
        if neg f = -f;
        return cast(u64) (cast(*u32) *f).*;
    }
    f: float64;
    if v & 0x8000_0000_0000_0000 { f = cast(float64) cast,no_check(s64) ((v >> 1) | (v & 1)); f *= 2; }
    else f = cast(float64) cast,no_check(s64) v;
    if neg f = -f;
    return (cast(*u64) *f).*;
}

// APFloat::convertToInteger(.., rmTowardZero): (ok, value); not ok for NaN and out-of-range values (opInvalidOp)
xl_fp_bits_to_int :: (fbits: u64, fvt: MVT, bits: u32, is_signed: bool) -> bool, u64 {
    x: float64;
    if fvt == .f32 { u := cast(u32) fbits; f := (cast(*float32) *u).*; x = cast(float64) f; }
    else { u := fbits; x = (cast(*float64) *u).*; }
    if x != x return false, 0;   // NaN
    // truncate toward zero (|x| >= 2^52 is already integral)
    t := x;
    if t < 4503599627370496.0 && t > -4503599627370496.0 t = cast(float64) cast(s64) t;
    if is_signed {
        lo := -cast(float64) ((cast(u64) 1) << (bits - 1));
        if t < lo || t >= -lo return false, 0;
        return true, (cast,no_check(u64) (cast(s64) t)) & xl_db_mask(cast(s64) bits);
    }
    hi := ifx bits >= 64 then 18446744073709551616.0 else cast(float64) ((cast(u64) 1) << bits);
    if t < 0 || t >= hi return false, 0;
    if t >= 9223372036854775808.0 return true, (cast(u64) (cast(s64) (t - 9223372036854775808.0))) + 0x8000_0000_0000_0000;
    return true, cast(u64) cast(s64) t;
}

// FoldConstantArithmetic for SINT_TO_FP / UINT_TO_FP (scalar or BUILD_VECTOR of constants)
xl_fold_int_to_fp_constant :: (dag: *Sel_Dag, vt: MVT, n0: SDValue, is_signed: bool) -> SDValue {
    evt := mvt_scalar_type(vt);
    if evt != .f32 && evt != .f64 return SD_NULL;
    one :: (dag: *Sel_Dag, evt: MVT, c: SDValue, is_signed: bool) -> SDValue {
        if sd_vopc(dag, c) != ISD.Constant || mvt_size_in_bits(sd_vt(dag, c)) > 64 return SD_NULL;
        b := xl_int_to_fp_bits(dag.n_aux[c.node], mvt_size_in_bits(sd_vt(dag, c)), is_signed, evt);
        return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(evt), .[b]), evt);
    }
    if !mvt_is_vector(vt) return one(dag, evt, n0, is_signed);
    if sd_vopc(dag, n0) != ISD.BUILD_VECTOR return SD_NULL;
    ops := NewArray(sd_nops(dag, n0.node), SDValue,, allocator = temp);
    for i: 0..ops.count - 1 {
        e := sd_op(dag, n0.node, cast(u32) i);
        if sd_is_undef(dag, e) { ops[i] = sd_get_undef(dag, evt); continue; }   // ([us]itofp(undef) folds to 0 in LLVM)
        r := one(dag, evt, e, is_signed);
        if sd_is_null(r) return SD_NULL;
        ops[i] = r;
    }
    return sd_get_build_vector(dag, vt, ops);
}

// FoldConstantArithmetic for FP_TO_SINT / FP_TO_UINT (scalar f32 / f64 constants)
xl_fold_fp_to_int_constant :: (dag: *Sel_Dag, vt: MVT, n0: SDValue, is_signed: bool) -> SDValue {
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 || sd_vopc(dag, n0) != ISD.ConstantFP return SD_NULL;
    fvt := sd_vt(dag, n0);
    if fvt != .f32 && fvt != .f64 return SD_NULL;
    ok, v := xl_fp_bits_to_int(xl_const_bits(dag, n0), fvt, mvt_size_in_bits(vt), is_signed);
    if !ok return SD_NULL;   // (opInvalidOp: no fold)
    return sd_get_constant(dag, v, vt);
}

// visitSINT_TO_FP / visitUINT_TO_FP
xl_visit_int_to_fp :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    is_signed := dag.n_opc[n] == ISD.SINT_TO_FP;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    op_vt := sd_vt(dag, n0);
    // [us]itofp(undef) = 0, because the result value is bounded.
    if sd_is_undef(dag, n0) {
        if mvt_is_vector(vt) return sd_get_splat_build_vector(dag, vt, xl_fp_constant(dag, mvt_scalar_type(vt), 0));
        if vt == .f32 || vt == .f64 return xl_fp_constant(dag, vt, 0);
        return SD_NULL;
    }
    // fold ([su]int_to_fp c1) -> c1fp, but only if the target supports immediate floating-point values
    if !c.legal_operations || xl_is_operation_legal_or_custom(st, ISD.ConstantFP, vt) {
        r := xl_fold_int_to_fp_constant(dag, vt, n0, is_signed);
        if !sd_is_null(r) return r;
    }
    // If the input is a legal type, and this conversion is not legal on this target, but the other one is, try to
    // convert: if the sign bit is known to be zero, the conversions agree.
    this_op: u32 = ifx is_signed then cast(u32) ISD.SINT_TO_FP else ISD.UINT_TO_FP;
    other_op: u32 = ifx is_signed then cast(u32) ISD.UINT_TO_FP else ISD.SINT_TO_FP;
    if !xl_cmb_has_operation(c, this_op, op_vt) && xl_cmb_has_operation(c, other_op, op_vt) {
        sbits := cast(s64) mvt_size_in_bits(mvt_scalar_type(op_vt));
        if sbits <= 64 && sd_masked_value_is_zero(dag, n0, (cast(u64) 1) << cast(u64) (sbits - 1))
            return sd_get_node(dag, other_op, vt, n0);
    }
    fp_ok := !mvt_is_vector(vt) && (vt == .f32 || vt == .f64) && (!c.legal_operations || xl_is_operation_legal_or_custom(st, ISD.ConstantFP, vt));
    if is_signed {
        // fold (sint_to_fp (setcc x, y, cc)) -> (select (setcc x, y, cc), -1.0, 0.0)
        if sd_vopc(dag, n0) == ISD.SETCC && op_vt == .i1 && fp_ok
            return sd_get_node(dag, ISD.SELECT, vt, n0, xl_fp_constant(dag, vt, -1), xl_fp_constant(dag, vt, 0));
        // fold (sint_to_fp (zext (setcc x, y, cc))) -> (select (setcc x, y, cc), 1.0, 0.0)
        if sd_vopc(dag, n0) == ISD.ZERO_EXTEND && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.SETCC && fp_ok
            return sd_get_node(dag, ISD.SELECT, vt, sd_op(dag, n0.node, 0), xl_fp_constant(dag, vt, 1), xl_fp_constant(dag, vt, 0));
    } else {
        // fold (uint_to_fp (setcc x, y, cc)) -> (select (setcc x, y, cc), 1.0, 0.0)
        if sd_vopc(dag, n0) == ISD.SETCC && fp_ok
            return sd_get_node(dag, ISD.SELECT, vt, n0, xl_fp_constant(dag, vt, 1), xl_fp_constant(dag, vt, 0));
    }
    // foldFPToIntToFP: only with a legal or custom FTRUNC (SSE4.1); see the file header.
    // fold ([su]int_to_fp (trunc nsw/nuw x)) -> ([su]int_to_fp x)
    wrap_flag := ifx is_signed then SDF_NSW else SDF_NUW;
    if sd_vopc(dag, n0) == ISD.TRUNCATE && (dag.n_flags[n0.node] & wrap_flag) &&
       xl_is_type_desirable_for_op(st, this_op, sd_vt(dag, sd_op(dag, n0.node, 0)))
        return sd_get_node(dag, this_op, vt, sd_op(dag, n0.node, 0));
    return SD_NULL;
}

// visitFP_TO_SINT / visitFP_TO_UINT (with FoldIntToFPToInt)
xl_visit_fp_to_int :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    is_output_signed := dag.n_opc[n] == ISD.FP_TO_SINT;
    // fold (fp_to_[su]int undef) -> undef
    if sd_is_undef(dag, n0) return sd_get_undef(dag, vt);
    // fold (fp_to_[su]int c1fp) -> c1
    r := xl_fold_fp_to_int_constant(dag, vt, n0, is_output_signed);
    if !sd_is_null(r) return r;
    // FoldIntToFPToInt: (fp_to_{s/u}int ({s/u}int_to_fp x)) -> zext x, sext x, trunc x, or x
    o0 := sd_vopc(dag, n0);
    if o0 != ISD.UINT_TO_FP && o0 != ISD.SINT_TO_FP return SD_NULL;
    src := sd_op(dag, n0.node, 0);
    src_vt := sd_vt(dag, src);
    is_input_signed := o0 == ISD.SINT_TO_FP;
    // The conversion can't overflow the output range (that would be UB), so the input must only fit the minimum of
    // the input and output ranges exactly.
    input_size := cast(s64) mvt_size_in_bits(mvt_scalar_type(src_vt)) - ifx is_input_signed then 1 else 0;
    output_size := cast(s64) mvt_size_in_bits(mvt_scalar_type(vt));
    actual := min(input_size, output_size);
    fsvt := mvt_scalar_type(sd_vt(dag, n0));
    precision: s64 = 0;   // APFloat::semanticsPrecision
    if fsvt == {
        case .f16; precision = 11;
        case .bf16; precision = 8;
        case .f32; precision = 24;
        case .f64; precision = 53;
        case .f80; precision = 64;
        case .f128; precision = 113;
    }
    if precision < actual return SD_NULL;
    vbits := mvt_size_in_bits(mvt_scalar_type(vt)); sbits := mvt_size_in_bits(mvt_scalar_type(src_vt));
    if vbits > sbits {
        ext_op: u32 = ifx is_input_signed && is_output_signed then cast(u32) ISD.SIGN_EXTEND else ISD.ZERO_EXTEND;
        return sd_get_node(dag, ext_op, vt, src);
    }
    if vbits < sbits return sd_get_node(dag, ISD.TRUNCATE, vt, src);
    return sd_get_bitcast(dag, vt, src);
}

// visitSCALAR_TO_VECTOR
xl_visit_scalar_to_vector :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    if !mvt_is_vector(vt) return SD_NULL;
    scalar := sd_op(dag, n, 0);
    opc := sd_vopc(dag, scalar);
    vec_elt_vt := mvt_scalar_type(vt);
    ne := cast(s64) mvt_vector_num_elements(vt);
    // Try to convert a scalar binop with an extracted vector element to a vector binop (fewer register moves).
    safe_to_speculate := opc != ISD.SDIV && opc != ISD.SREM && opc != ISD.SDIVREM && opc != ISD.UDIV && opc != ISD.UREM && opc != ISD.UDIVREM;
    if sd_value_has_one_use(dag, scalar) && sd_nvals(dag, scalar.node) == 1 && xl_x86_is_bin_op(opc) && sd_vt(dag, scalar) == vec_elt_vt &&
       sd_vt(dag, sd_op(dag, scalar.node, 0)) == vec_elt_vt && sd_vt(dag, sd_op(dag, scalar.node, 1)) == vec_elt_vt &&
       xl_is_only_user_of(dag, scalar.node, sd_op(dag, scalar.node, 0).node) && xl_is_only_user_of(dag, scalar.node, sd_op(dag, scalar.node, 1).node) &&
       safe_to_speculate && xl_cmb_has_operation(c, opc, vt) {
        for i: 0..1 {
            // s2v (bo (extelt V, Idx), C) --> shuffle (bo V, C'), {Idx, -1, -1...}
            // s2v (bo C, (extelt V, Idx)) --> shuffle (bo C', V), {Idx, -1, -1...}
            ee := sd_op(dag, scalar.node, cast(u32) i);
            cn := sd_op(dag, scalar.node, cast(u32) (1 - i));
            if sd_vopc(dag, cn) == ISD.Constant && sd_vopc(dag, ee) == ISD.EXTRACT_VECTOR_ELT && sd_vt(dag, sd_op(dag, ee.node, 0)) == vt {
                ok, idx := xl_bv_const_index(dag, sd_op(dag, ee.node, 1));
                if !ok continue;
                mask := NewArray(ne, s32,, allocator = temp);
                for * mask it.* = -1;
                mask[0] = cast(s32) idx;
                // Make sure the shuffle is legal if we are crossing lanes.
                if xl_is_shuffle_mask_legal(st, vt) {
                    v0 := sd_op(dag, ee.node, 0);
                    v1 := sd_get_constant(dag, dag.n_aux[cn.node], vt, hi = dag.n_aux2[cn.node]);
                    vec_bo := ifx i == 0 then sd_get_node(dag, opc, vt, v0, v1) else sd_get_node(dag, opc, vt, v1, v0);
                    return sd_get_vector_shuffle(dag, vt, vec_bo, sd_get_poison(dag, vt), mask);
                }
            }
        }
    }
    // Replace a SCALAR_TO_VECTOR(EXTRACT_VECTOR_ELT(V,C0)) pattern with a VECTOR_SHUFFLE and possible truncate.
    if opc != ISD.EXTRACT_VECTOR_ELT || !mvt_is_vector(sd_vt(dag, sd_op(dag, scalar.node, 0))) return SD_NULL;
    // If we have an implicit truncate, truncate here if it is legal.
    if vec_elt_vt != sd_vt(dag, scalar) && mvt_is_scalar_integer(sd_vt(dag, scalar)) && (!c.legal_types || xl_is_type_legal(st, vec_elt_vt)) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[scalar.node];   // SDLoc(Scalar)
        val := sd_get_node(dag, ISD.TRUNCATE, vec_elt_vt, scalar);
        dag.cur_order = saved;
        return sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, val);
    }
    ok, ext_idx := xl_bv_const_index(dag, sd_op(dag, scalar.node, 1));
    if !ok return SD_NULL;
    src_vec := sd_op(dag, scalar.node, 0);
    src_vt := sd_vt(dag, src_vec);
    src_ne := cast(s64) mvt_vector_num_elements(src_vt);
    if vec_elt_vt == mvt_scalar_type(src_vt) && ne <= src_ne {
        // Create a shuffle equivalent for scalar-to-vector: {ExtIndex, -1, -1, ...}
        mask := NewArray(src_ne, s32,, allocator = temp);
        for * mask it.* = -1;
        mask[0] = cast(s32) ext_idx;
        legal := xl_build_legal_vector_shuffle(c, src_vt, src_vec, sd_get_poison(dag, src_vt), mask);
        if sd_is_null(legal) return SD_NULL;
        // If the initial vector is the same size, the shuffle is the result.
        if vt == src_vt return legal;
        // If not, shorten the shuffled vector.
        if ne != src_ne {
            sub_vt := mvt_get_vector_vt(mvt_vector_element_type(src_vt), cast(u32) ne);
            return sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, sub_vt, legal, sd_get_vector_idx_constant(dag, 0));
        }
    }
    return SD_NULL;
}
