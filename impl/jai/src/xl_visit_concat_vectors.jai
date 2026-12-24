// DAGCombiner::visitCONCAT_VECTORS with its helpers: undef/single-operand folds, concat(x, undef...) of a concat
// or a scalar, BUILD_VECTOR merging, concats of bitcast scalars, of concats, of extracted subvectors (to a
// shuffle), of casts, of a unary shuffle and its operand, and the identity-extract concat.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitCONCAT_VECTORS, combineConcatVectorOfScalars,
// combineConcatVectorOfConcatVectors, combineConcatVectorOfExtracts, combineConcatVectorOfCasts,
// combineConcatVectorOfShuffleAndItsOperands). combineConcatVectorOfSplats needs SPLAT_VECTOR, which x86's
// fixed-width vectors never have.

xl_visit_concat_vectors :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    nops := cast(s64) sd_nops(dag, n);
    // If we only have one input vector, we don't need to do any concatenation.
    if nops == 1 return sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    // Check if all of the operands are undefs.
    if xl_all_operands_undef(dag, n) return sd_get_undef(dag, vt);

    // Optimize concat_vectors where all but the first of the vectors are undef.
    rest_undef := true;
    for i: 1..nops - 1 if !sd_is_undef(dag, sd_op(dag, n, cast(u32) i)) { rest_undef = false; break; }
    if rest_undef {
        in := sd_op(dag, n, 0);
        // If the input is a concat_vectors, just make a larger concat by padding with smaller undefs.
        if sd_vopc(dag, in) == ISD.CONCAT_VECTORS && sd_value_has_one_use(dag, in) {
            in_ops := cast(s64) sd_nops(dag, in.node);
            ops := NewArray(nops * in_ops, SDValue,, allocator = temp);
            for i: 0..ops.count - 1 ops[i] = ifx i < in_ops then sd_op(dag, in.node, cast(u32) i) else sd_get_poison(dag, sd_vt(dag, sd_op(dag, in.node, 0)));
            return sd_get_concat_vectors(dag, vt, ops);
        }
        scalar := in;
        while sd_vopc(dag, scalar) == ISD.BITCAST && sd_value_has_one_use(dag, scalar) scalar = sd_op(dag, scalar.node, 0);   // peekThroughOneUseBitcasts
        // concat_vectors(scalar_to_vector(scalar), undef) -> scalar_to_vector(scalar)
        if !c.legal_operations && sd_vopc(dag, scalar) == ISD.SCALAR_TO_VECTOR && sd_value_has_one_use(dag, scalar) {
            if mvt_vector_element_type(sd_vt(dag, scalar)) == sd_vt(dag, sd_op(dag, scalar.node, 0)) scalar = sd_op(dag, scalar.node, 0);
        }
        // concat_vectors(scalar, undef) -> scalar_to_vector(scalar)
        if !mvt_is_vector(sd_vt(dag, scalar)) && sd_value_has_one_use(dag, in) {
            // concat_vectors(trunc(scalar), undef) -> scalar_to_vector(scalar) (little endian)
            if sd_vopc(dag, scalar) == ISD.TRUNCATE && !xl_is_type_legal(st, sd_vt(dag, scalar)) && xl_is_type_legal(st, sd_vt(dag, sd_op(dag, scalar.node, 0)))
                scalar = sd_op(dag, scalar.node, 0);
            scl_ty := sd_vt(dag, scalar);
            if !mvt_is_floating_point(scl_ty) && !mvt_is_integer(scl_ty) return SD_NULL;
            // Bail out if the vector size is not a multiple of the scalar size.
            if mvt_size_in_bits(vt) % mvt_size_in_bits(scl_ty) != 0 return SD_NULL;
            vnt := mvt_size_in_bits(vt) / mvt_size_in_bits(scl_ty);
            if vnt < 2 return SD_NULL;
            nvt := mvt_get_vector_vt(scl_ty, vnt);
            if nvt == .INVALID_SIMPLE_VALUE_TYPE || !xl_is_type_legal(st, nvt) || !xl_is_type_legal(st, scl_ty) return SD_NULL;
            res := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, nvt, scalar);
            return sd_get_bitcast(dag, vt, res);
        }
    }

    // Fold any combination of BUILD_VECTOR or UNDEF nodes into one BUILD_VECTOR.
    all_bv := true;
    for i: 0..nops - 1 { o := sd_op(dag, n, cast(u32) i); if !sd_is_undef(dag, o) && sd_vopc(dag, o) != ISD.BUILD_VECTOR { all_bv = false; break; } }
    if all_bv {
        svt := mvt_scalar_type(vt);
        min_vt := svt;
        if !mvt_is_floating_point(svt) {
            // BUILD_VECTORs built from integers may have different operand types: truncate all to the smallest.
            found := false;
            for i: 0..nops - 1 {
                o := sd_op(dag, n, cast(u32) i);
                if sd_vopc(dag, o) != ISD.BUILD_VECTOR continue;
                ovt := sd_vt(dag, sd_op(dag, o.node, 0));
                if !found || mvt_size_in_bits(ovt) <= mvt_size_in_bits(min_vt) min_vt = ovt;
                found = true;
            }
        }
        opnds: [..] SDValue; opnds.allocator = temp;
        for i: 0..nops - 1 {
            o := sd_op(dag, n, cast(u32) i);
            ne := cast(s64) mvt_vector_num_elements(sd_vt(dag, o));
            if sd_is_undef(dag, o) { for 1..ne array_add(*opnds, sd_get_poison(dag, min_vt)); continue; }
            for k: 0..ne - 1 {
                e := sd_op(dag, o.node, cast(u32) k);
                if mvt_is_floating_point(svt) array_add(*opnds, e);
                else array_add(*opnds, sd_get_node(dag, ISD.TRUNCATE, min_vt, e));
            }
        }
        return sd_get_build_vector(dag, vt, opnds);
    }

    // (combineConcatVectorOfSplats: needs SPLAT_VECTOR, never on x86's fixed-width vectors)
    r := xl_combine_concat_vector_of_scalars(c, n);
    if !sd_is_null(r) return r;
    if c.level <= .AfterLegalizeVectorOps && xl_is_type_legal(st, vt) {
        r = xl_combine_concat_vector_of_concat_vectors(c, n);
        if !sd_is_null(r) return r;
        r = xl_combine_concat_vector_of_extracts(c, n);
        if !sd_is_null(r) return r;
    }
    r = xl_combine_concat_vector_of_casts(c, n);
    if !sd_is_null(r) return r;
    r = xl_combine_concat_vector_of_shuffle_and_its_operands(c, n);
    if !sd_is_null(r) return r;

    // Type legalization and shuffle canonicalization often generate nop CONCAT_VECTORS: look for a concat placing the
    // incoming vectors at the exact same location.
    single := SD_NULL;
    part := cast(u64) mvt_vector_num_elements(sd_vt(dag, sd_op(dag, n, 0)));
    for i: 0..nops - 1 {
        o := sd_op(dag, n, cast(u32) i);
        if sd_is_undef(dag, o) continue;
        // Check if this is the identity extract.
        if sd_vopc(dag, o) != ISD.EXTRACT_SUBVECTOR return SD_NULL;
        if !sd_is_null(single) {
            if sd_op(dag, o.node, 0) != single return SD_NULL;
        } else {
            single = sd_op(dag, o.node, 0);
            // If the source type differs from the result's, this concat may extend the vector.
            if sd_vt(dag, single) != vt return SD_NULL;
        }
        // Check that we are reading from the identity index.
        ok, idx := xl_bv_const_index(dag, sd_op(dag, o.node, 1));
        if !ok || idx != cast(u64) i * part return SD_NULL;
    }
    if !sd_is_null(single) return single;
    return SD_NULL;
}

// combineConcatVectorOfScalars: CONCAT_VECTORS of bitcast scalars (or undef) -> bitcast BUILD_VECTOR
xl_combine_concat_vector_of_scalars :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    op_vt := sd_vt(dag, sd_op(dag, n, 0));
    // If the operands are legal vectors, leave them alone.
    if xl_is_type_legal(st, op_vt) return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    svt := mvt_get_integer_vt(mvt_size_in_bits(op_vt));
    if svt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
    ops: [..] SDValue; ops.allocator = temp;
    any_fp := MVT.INVALID_SIMPLE_VALUE_TYPE;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 {
        o := sd_op(dag, n, cast(u32) i);
        if sd_vopc(dag, o) == ISD.BITCAST && !mvt_is_vector(sd_vt(dag, sd_op(dag, o.node, 0)))
            array_add(*ops, sd_op(dag, o.node, 0));
        else if sd_is_undef(dag, o)
            array_add(*ops, sd_get_node(dag, sd_vopc(dag, o), svt));
        else
            return SD_NULL;
        // Note whether we encounter an integer or floating point scalar (else something weird like x86mmx).
        last := sd_vt(dag, ops[ops.count - 1]);
        if mvt_is_floating_point(last) any_fp = last;
        else if !mvt_is_integer(last) return SD_NULL;
    }
    // If any of the operands is a floating point scalar bitcast to a vector, use floating point types throughout.
    if any_fp != .INVALID_SIMPLE_VALUE_TYPE {
        svt = any_fp;
        for * ops {
            if sd_vt(dag, it.*) == svt continue;
            if sd_is_undef(dag, it.*) it.* = sd_get_node(dag, sd_vopc(dag, it.*), svt);
            else it.* = sd_get_bitcast(dag, svt, it.*);
        }
    }
    vec_vt := mvt_get_vector_vt(svt, mvt_size_in_bits(vt) / mvt_size_in_bits(svt));
    if vec_vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
    return sd_get_bitcast(dag, vt, sd_get_build_vector(dag, vec_vt, ops));
}

// combineConcatVectorOfConcatVectors: concat(concat(x,y,z,w),u,u,concat(a,b,c,d)) -> one flat concat
xl_combine_concat_vector_of_concat_vectors :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    sub_vt: MVT;
    first := SD_NULL;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 {
        o := sd_op(dag, n, cast(u32) i);
        if sd_is_undef(dag, o) continue;
        if sd_vopc(dag, o) != ISD.CONCAT_VECTORS return SD_NULL;
        if sd_is_null(first) {
            sub_vt = sd_vt(dag, sd_op(dag, o.node, 0));
            if !xl_is_type_legal(c.st, sub_vt) return SD_NULL;
            first = o;
            continue;
        }
        if sub_vt != sd_vt(dag, sd_op(dag, o.node, 0)) return SD_NULL;
    }
    if sd_is_null(first) return SD_NULL;
    ops: [..] SDValue; ops.allocator = temp;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 {
        o := sd_op(dag, n, cast(u32) i);
        if sd_is_undef(dag, o) { for 1..sd_nops(dag, first.node) array_add(*ops, sd_get_poison(dag, sub_vt)); continue; }
        for k: 0..cast(s64) sd_nops(dag, o.node) - 1 array_add(*ops, sd_op(dag, o.node, cast(u32) k));
    }
    return sd_get_concat_vectors(dag, vt, ops);
}

// combineConcatVectorOfExtracts: CONCAT_VECTORS of EXTRACT_SUBVECTORs from at most two vectors of the result's size
// -> a legal shuffle
xl_combine_concat_vector_of_extracts :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    op_vt := sd_vt(dag, sd_op(dag, n, 0));
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    num_op_elts := cast(s64) mvt_vector_num_elements(op_vt);
    sv0 := sd_get_poison(dag, vt); sv1 := sd_get_poison(dag, vt);
    mask: [..] s32; mask.allocator = temp;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 {
        o := xl_peek_through_bitcasts(dag, sd_op(dag, n, cast(u32) i));
        // UNDEF nodes convert to UNDEF shuffle mask values.
        if sd_is_undef(dag, o) { for 1..num_op_elts array_add(*mask, -1); continue; }
        if sd_vopc(dag, o) != ISD.EXTRACT_SUBVECTOR return SD_NULL;
        ext_vec := sd_op(dag, o.node, 0);
        ok, ext_idx_u := xl_bv_const_index(dag, sd_op(dag, o.node, 1));
        if !ok return SD_NULL;
        ext_idx := cast(s64) ext_idx_u;
        // We want the type of the original extraction to correctly scale the extraction index.
        ext_vt := sd_vt(dag, ext_vec);
        ext_vec = xl_peek_through_bitcasts(dag, ext_vec);
        if sd_is_undef(dag, ext_vec) { for 1..num_op_elts array_add(*mask, -1); continue; }
        // Ensure that we are extracting a subvector from a vector the same size as the result.
        if mvt_size_in_bits(ext_vt) != mvt_size_in_bits(vt) return SD_NULL;
        // Scale the subvector index to account for any bitcast.
        num_ext_elts := cast(s64) mvt_vector_num_elements(ext_vt);
        if num_ext_elts % num_elts == 0 ext_idx /= (num_ext_elts / num_elts);
        else if num_elts % num_ext_elts == 0 ext_idx *= (num_elts / num_ext_elts);
        else return SD_NULL;
        // At most we can reference 2 inputs in the final shuffle.
        if sd_is_undef(dag, sv0) || sv0 == ext_vec {
            sv0 = ext_vec;
            for k: 0..num_op_elts - 1 array_add(*mask, cast(s32) (k + ext_idx));
        } else if sd_is_undef(dag, sv1) || sv1 == ext_vec {
            sv1 = ext_vec;
            for k: 0..num_op_elts - 1 array_add(*mask, cast(s32) (k + ext_idx + num_elts));
        } else {
            return SD_NULL;
        }
    }
    return xl_build_legal_vector_shuffle(c, vt, sd_get_bitcast(dag, vt, sv0), sd_get_bitcast(dag, vt, sv1), mask);
}

// combineConcatVectorOfCasts: concat (cast X), (cast Y)... -> cast (concat X, Y...) for [SU]INT_TO_FP / FP_TO_[SU]INT
xl_combine_concat_vector_of_casts :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    cast_opc := sd_vopc(dag, sd_op(dag, n, 0));
    if cast_opc != ISD.SINT_TO_FP && cast_opc != ISD.UINT_TO_FP && cast_opc != ISD.FP_TO_SINT && cast_opc != ISD.FP_TO_UINT return SD_NULL;
    src_vt := sd_vt(dag, sd_op(dag, sd_op(dag, n, 0).node, 0));
    if !mvt_is_vector(src_vt) return SD_NULL;
    // All operands of the concat must be the same kind of cast from the same source type.
    src_ops: [..] SDValue; src_ops.allocator = temp;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 {
        o := sd_op(dag, n, cast(u32) i);
        if sd_vopc(dag, o) != cast_opc || !sd_value_has_one_use(dag, o) || sd_vt(dag, sd_op(dag, o.node, 0)) != src_vt return SD_NULL;
        array_add(*src_ops, sd_op(dag, o.node, 0));
    }
    vt := sd_node_vt(dag, n, 0);
    concat_src_vt := mvt_get_vector_vt(mvt_vector_element_type(src_vt), mvt_vector_num_elements(src_vt) * cast(u32) sd_nops(dag, n));
    if concat_src_vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
    // The wider cast must be supported by the target (the operation type parameter depends on the opcode).
    if cast_opc == ISD.SINT_TO_FP || cast_opc == ISD.UINT_TO_FP {
        if !xl_is_operation_legal_or_custom(st, cast_opc, concat_src_vt) || !xl_is_type_legal(st, vt) return SD_NULL;
    } else {
        if !xl_is_operation_legal_or_custom(st, cast_opc, vt) || !xl_is_type_legal(st, concat_src_vt) return SD_NULL;
    }
    new_concat := sd_get_concat_vectors(dag, concat_src_vt, src_ops);
    return sd_get_node(dag, cast_opc, vt, new_concat);
}

// combineConcatVectorOfShuffleAndItsOperands: concat of a unary shuffle (only used by us) and its operand -> one
// wider shuffle
xl_combine_concat_vector_of_shuffle_and_its_operands :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    op_vt := sd_vt(dag, sd_op(dag, n, 0));
    // For now, only allow simple 2-operand concatenations.
    if sd_nops(dag, n) != 2 return SD_NULL;
    // Don't create illegal types/shuffles when not allowed to.
    if (c.legal_types && !xl_is_type_legal(st, vt)) || (c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.VECTOR_SHUFFLE, vt)) return SD_NULL;
    svn: u32 = SD_NULL_NODE;
    for i: 0..1 {
        o := sd_op(dag, n, cast(u32) i);
        if sd_vopc(dag, o) != ISD.VECTOR_SHUFFLE || !sd_is_undef(dag, sd_op(dag, o.node, 1)) || !xl_is_only_user_of(dag, n, o.node) continue;
        all := true;
        for k: 0..1 {
            p := sd_op(dag, n, cast(u32) k);
            if sd_is_undef(dag, p) { all = false; break; }
            if !(p.node == o.node || p == sd_op(dag, o.node, 0) || p == sd_op(dag, o.node, 1)) { all = false; break; }
        }
        if all { svn = o.node; break; }
    }
    if svn == SD_NULL_NODE return SD_NULL;
    one := cast(s64) mvt_vector_num_elements(op_vt);
    wide := cast(s64) mvt_vector_num_elements(vt);
    svn_mask := sd_shuffle_mask(dag, svn);
    mask: [..] s32; mask.allocator = temp;
    for k: 0..1 {
        p := sd_op(dag, n, cast(u32) k);
        if p.node == svn { for svn_mask array_add(*mask, it); continue; }
        if p == sd_op(dag, svn, 0) { for e: 0..one - 1 array_add(*mask, cast(s32) e); continue; }
        // p == the (undef) second shuffle operand: impossible, undef operands were rejected above
        for e: 0..one - 1 array_add(*mask, cast(s32) (wide + e));
    }
    // Don't create illegal shuffle masks.
    if !xl_is_shuffle_mask_legal(st, vt) return SD_NULL;
    // Pad the shuffle operands with poison.
    shuf_ops: [2] SDValue;
    for k: 0..1 {
        sop := sd_op(dag, svn, cast(u32) k);
        if sd_is_undef(dag, sop) shuf_ops[k] = sd_get_poison(dag, vt);
        else shuf_ops[k] = sd_get_concat_vectors(dag, vt, .[sop, sd_get_poison(dag, op_vt)]);
    }
    return sd_get_vector_shuffle(dag, vt, shuf_ops[0], shuf_ops[1], mask);
}
