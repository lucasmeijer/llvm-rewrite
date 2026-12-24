// DAGCombiner::visitBUILD_VECTOR and its helpers: splats of bitcast vectors to concats, subvector extracts,
// extends of extracted subvectors, zero-extend granularization, any/zero-extend build vectors to wider-element
// build vectors, truncate/shift parts to a bitcast, and build vectors of extracted elements to (trees of)
// shuffles.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitBUILD_VECTOR, convertBuildVecExtToExt,
// convertBuildVecZextToBuildVecWithZeros, reduceBuildVecExtToExtBuildVec, reduceBuildVecTruncToBitCast,
// reduceBuildVecToShuffle, reduceBuildVecToShuffleWithZero, createBuildVecShuffle) and
// llvm/lib/Target/X86/X86ISelLowering.cpp (isExtractVecEltCheap, isExtractSubvectorCheap).
//
// Types: LLVM may build extended EVTs here before type legalization (an input vector type with no simple MVT);
// we have only MVTs, so those cases give up instead (less simplified, never wrong).

// X86TargetLowering::isExtractVecEltCheap
xl_is_extract_vec_elt_cheap :: (vt: MVT, index: u64) -> bool {
    elt := mvt_vector_element_type(vt);
    return (elt == .f32 || elt == .f64) && index == 0;
}

// X86TargetLowering::isExtractSubvectorCheap
xl_is_extract_subvector_cheap :: (st: *X86_Lowering, res_vt: MVT, src_vt: MVT, index: u64) -> bool {
    if !xl_is_operation_legal_or_custom(st, ISD.EXTRACT_SUBVECTOR, res_vt) return false;
    rne := cast(u64) mvt_vector_num_elements(res_vt);
    // Mask vectors support all subregister combinations and operations that extract half of vector.
    if mvt_vector_element_type(res_vt) == .i1
        return index == 0 || (mvt_size_in_bits(res_vt) * 2 == mvt_size_in_bits(src_vt) && index == rne);
    return index % rne == 0;
}

// ISD::allOperandsUndef
xl_all_operands_undef :: (dag: *Sel_Dag, n: u32) -> bool {
    if sd_nops(dag, n) == 0 return false;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 if !sd_is_undef(dag, sd_op(dag, n, cast(u32) i)) return false;
    return true;
}

// an extract_vector_elt index operand that is a ConstantSDNode: (ok, value)
xl_bv_const_index :: (dag: *Sel_Dag, v: SDValue) -> bool, u64 {
    o := sd_vopc(dag, v);
    if o != ISD.Constant && o != ISD.TargetConstant return false, 0;
    return true, dag.n_aux[v.node];
}

// visitBUILD_VECTOR
xl_visit_build_vector :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    nops := cast(s64) sd_nops(dag, n);
    // A vector built entirely of undefs is undef.
    if xl_all_operands_undef(dag, n) return sd_get_undef(dag, vt);

    // If this is a splat of a bitcast from another vector, change to a concat_vector:
    //   (build_vector (i64 (bitcast (v2i32 X))), (i64 (bitcast (v2i32 X)))) ->
    //     (v2i64 (bitcast (concat_vectors (v2i32 X), (v2i32 X))))
    if !c.legal_operations {
        splat := sd_build_vector_splat_value(dag, n, null);
        // Only change build_vector to a concat_vector if the splat value type is same as the vector element type.
        if !sd_is_null(splat) && sd_vt(dag, splat) == mvt_vector_element_type(vt) {
            splat = xl_peek_through_bitcasts(dag, splat);
            src_vt := sd_vt(dag, splat);
            if mvt_is_vector(src_vt) {
                ne := cast(u32) nops * mvt_vector_num_elements(src_vt);
                new_vt := mvt_get_vector_vt(mvt_vector_element_type(src_vt), ne);
                if new_vt != .INVALID_SIMPLE_VALUE_TYPE && (!c.legal_types || xl_is_type_legal(st, new_vt)) {
                    ops := NewArray(nops, SDValue,, allocator = temp);
                    for * ops it.* = splat;
                    return sd_get_bitcast(dag, vt, sd_get_concat_vectors(dag, new_vt, ops));
                }
            }
        }
    }

    // Check if we can express BUILD VECTOR via subvector extract.
    if !c.legal_types && nops > 1 {
        op0 := sd_op(dag, n, 0);
        check_elem :: (dag: *Sel_Dag, op0: SDValue, op: SDValue) -> s64 {
            if sd_vopc(dag, op) == ISD.EXTRACT_VECTOR_ELT && sd_vopc(dag, op0) == ISD.EXTRACT_VECTOR_ELT &&
               sd_op(dag, op0.node, 0) == sd_op(dag, op.node, 0) {
                ok, v := xl_bv_const_index(dag, sd_op(dag, op.node, 1));
                if ok return cast,no_check(s64) v;
            }
            return -1;
        }
        offset := check_elem(dag, op0, op0);
        for i: 0..nops - 1 {
            if offset + i != check_elem(dag, op0, sd_op(dag, n, cast(u32) i)) { offset = -1; break; }
        }
        if offset == 0 && sd_vt(dag, sd_op(dag, op0.node, 0)) == vt return sd_op(dag, op0.node, 0);
        // IDX must be multiple of output size.
        if offset != -1 && offset % cast(s64) mvt_vector_num_elements(vt) == 0
            return sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, vt, sd_op(dag, op0.node, 0), sd_op(dag, op0.node, 1));
    }

    r := xl_convert_build_vec_ext_to_ext(c, n);
    if !sd_is_null(r) return r;
    r = xl_convert_build_vec_zext_to_build_vec_with_zeros(c, n);
    if !sd_is_null(r) return r;
    r = xl_reduce_build_vec_ext_to_ext_build_vec(c, n);
    if !sd_is_null(r) return r;
    r = xl_reduce_build_vec_trunc_to_bitcast(c, n);
    if !sd_is_null(r) return r;
    r = xl_reduce_build_vec_to_shuffle(c, n);
    if !sd_is_null(r) return r;
    // (A splat of a single element becomes SPLAT_VECTOR only where that is not Expand: never for x86's fixed-width
    // vectors.)
    return SD_NULL;
}

// convertBuildVecExtToExt: (build_vector (ext (extract_vector_elt X, C)), (ext (extract_vector_elt X, C+1)), ...)
// -> (ext (extract_subvector X, C))
xl_convert_build_vec_ext_to_ext :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if c.legal_operations return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    found_zero_extend := false;
    found_sign_extend := false;
    op0 := sd_op(dag, n, 0);
    check_elem :: (dag: *Sel_Dag, op0: SDValue, op: SDValue, fz: *bool, fs: *bool) -> s64 {
        opc := sd_vopc(dag, op);
        if opc == ISD.ZERO_EXTEND fz.* = true;
        if opc == ISD.SIGN_EXTEND fs.* = true;
        if (opc == ISD.ZERO_EXTEND || opc == ISD.SIGN_EXTEND || opc == ISD.ANY_EXTEND) &&
           sd_vopc(dag, sd_op(dag, op.node, 0)) == ISD.EXTRACT_VECTOR_ELT &&
           sd_op(dag, sd_op(dag, op0.node, 0).node, 0) == sd_op(dag, sd_op(dag, op.node, 0).node, 0) {
            ok, v := xl_bv_const_index(dag, sd_op(dag, sd_op(dag, op.node, 0).node, 1));
            if ok return cast,no_check(s64) v;
        }
        return -1;
    }
    // Make sure the first element matches (zext (extract_vector_elt X, C)); the offset must be a multiple of the
    // result's element count.
    offset := check_elem(dag, op0, op0, *found_zero_extend, *found_sign_extend);
    if offset < 0 || offset % cast(s64) mvt_vector_num_elements(vt) != 0 return SD_NULL;
    num_elems := cast(s64) sd_nops(dag, n);
    in := sd_op(dag, sd_op(dag, op0.node, 0).node, 0);
    in_svt := mvt_scalar_type(sd_vt(dag, in));
    in_vt := mvt_get_vector_vt(in_svt, cast(u32) num_elems);
    if in_vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;   // (an extended EVT: see the file header)
    // Don't create an illegal input type after type legalization.
    if c.legal_types && !xl_is_type_legal(c.st, in_vt) return SD_NULL;
    // Ensure all the elements come from the same vector and are adjacent.
    for i: 1..num_elems - 1
        if offset + i != check_elem(dag, op0, sd_op(dag, n, cast(u32) i), *found_zero_extend, *found_sign_extend) return SD_NULL;
    // Can't mix zero and sign extends in the same build_vector.
    if found_zero_extend && found_sign_extend return SD_NULL;
    ext_opc: u32 = ISD.ANY_EXTEND;
    if found_sign_extend ext_opc = ISD.SIGN_EXTEND;
    else if found_zero_extend ext_opc = ISD.ZERO_EXTEND;
    in = sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, in_vt, in, sd_op(dag, sd_op(dag, op0.node, 0).node, 1));
    return sd_get_node(dag, ext_opc, vt, in);
}

// convertBuildVecZextToBuildVecWithZeros: a BUILD_VECTOR whose first element is a ZERO_EXTEND and whose other
// elements are constant zeros becomes a BUILD_VECTOR of narrower elements (absorbing the zero extension).
xl_convert_build_vec_zext_to_build_vec_with_zeros :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    // Don't run this after legalization. Targets may have other preferences.
    if c.level >= .AfterLegalizeDAG return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    op_vt := sd_vt(dag, sd_op(dag, n, 0));
    op_int_vt := mvt_get_integer_vt(mvt_size_in_bits(op_vt));
    if op_int_vt == .INVALID_SIMPLE_VALUE_TYPE || !xl_is_type_legal(st, op_int_vt) ||
       (c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.BITCAST, op_int_vt)) return SD_NULL;
    elt_bitwidth := mvt_size_in_bits(mvt_vector_element_type(vt));
    // What is the largest number of active bits all operands have?
    active_bits: u32 = 0;
    nops := cast(s64) sd_nops(dag, n);
    known_zero_ops := NewArray(nops, bool,, allocator = temp);
    for i: 0..nops - 1 {
        op := sd_op(dag, n, cast(u32) i);
        o := sd_vopc(dag, op);
        if o == ISD.Constant || o == ISD.TargetConstant {
            v := dag.n_aux[op.node];
            if elt_bitwidth < 64 v &= ((cast(u64) 1) << elt_bitwidth) - 1;
            if elt_bitwidth > 64 && dag.n_aux2[op.node] != 0 return SD_NULL;
            // Profitability check: don't allow non-zero constant operands.
            if v != 0 return SD_NULL;
            known_zero_ops[i] = true;
            continue;
        }
        // Profitability check: there must only be a single non-zero operand, and it must be the first operand.
        if i != 0 return SD_NULL;
        // The operand must be a zero-extension itself.
        if o != ISD.ZERO_EXTEND return SD_NULL;
        active_bits = mvt_size_in_bits(sd_vt(dag, sd_op(dag, op.node, 0)));
        // We want to at least halve the element size.
        if 2 * active_bits > elt_bitwidth return SD_NULL;
    }
    // This BUILD_VECTOR must have at least one non-constant-zero operand.
    if active_bits == 0 return SD_NULL;
    // Find the largest split factor for which the element width is a multiple of it and the chunk types are legal.
    factor: u32 = 0;
    new_scalar_int_vt, new_int_vt: MVT;
    scale := elt_bitwidth / active_bits;
    while scale >= 2 {
        defer scale -= 1;
        if elt_bitwidth % scale != 0 continue;
        chunk := elt_bitwidth / scale;
        new_scalar_int_vt = mvt_get_integer_vt(chunk);
        new_int_vt = mvt_get_vector_vt(new_scalar_int_vt, scale * cast(u32) nops);
        if new_scalar_int_vt == .INVALID_SIMPLE_VALUE_TYPE || new_int_vt == .INVALID_SIMPLE_VALUE_TYPE continue;
        if !xl_is_type_legal(st, new_scalar_int_vt) || !xl_is_type_legal(st, new_int_vt) ||
           (c.legal_operations && !(xl_is_operation_legal_or_custom(st, ISD.TRUNCATE, new_scalar_int_vt) &&
                                    xl_is_operation_legal_or_custom(st, ISD.BUILD_VECTOR, new_int_vt))) continue;
        factor = scale;
        break;
    }
    if factor == 0 return SD_NULL;
    zero_op := sd_get_constant(dag, 0, new_scalar_int_vt);
    // Recreate the BUILD_VECTOR, with elements now being Factor times smaller.
    new_ops: [..] SDValue; new_ops.allocator = temp;
    for i: 0..nops - 1 {
        if known_zero_ops[i] {
            for 1..factor array_add(*new_ops, zero_op);
            continue;
        }
        op := sd_get_bitcast(dag, op_int_vt, sd_op(dag, n, cast(u32) i));
        op = sd_get_node(dag, ISD.TRUNCATE, new_scalar_int_vt, op);
        array_add(*new_ops, op);
        for 1..factor - 1 array_add(*new_ops, zero_op);
    }
    nbv := sd_get_build_vector(dag, new_int_vt, new_ops);
    return sd_get_bitcast(dag, vt, nbv);
}

// reduceBuildVecExtToExtBuildVec: a BUILD_VECTOR of any/zero extends of one source type becomes a bitcast
// BUILD_VECTOR of the narrow values (zeros or poison in between), which other combines can turn into a shuffle.
xl_reduce_build_vec_ext_to_ext_build_vec :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    // Only after type legalization (the type legalizer scalarizes promoted vectors) and before operation
    // legalization.
    if c.level != .AfterLegalizeVectorOps && c.level != .AfterLegalizeTypes return SD_NULL;
    num_in := cast(s64) sd_nops(dag, n);
    vt := sd_node_vt(dag, n, 0);
    source_type := MVT.Other;
    all_any_ext := true;
    for i: 0..num_in - 1 {
        in := sd_op(dag, n, cast(u32) i);
        if sd_is_undef(dag, in) continue;
        any_ext := sd_vopc(dag, in) == ISD.ANY_EXTEND;
        zero_ext := sd_vopc(dag, in) == ISD.ZERO_EXTEND;
        // Abort if the element is not an extension.
        if !zero_ext && !any_ext { source_type = .Other; break; }
        in_ty := sd_vt(dag, sd_op(dag, in.node, 0));
        // Check that all of the widened source types are the same.
        if source_type == .Other source_type = in_ty;
        else if in_ty != source_type { source_type = .Other; break; }
        all_any_ext = all_any_ext && any_ext;
    }
    out_scalar_ty := mvt_vector_element_type(vt);
    is_pow2 :: (x: u32) -> bool { return x != 0 && (x & (x - 1)) == 0; }
    valid := source_type != .Other && is_pow2(mvt_size_in_bits(out_scalar_ty)) && is_pow2(mvt_size_in_bits(source_type));
    if !valid return SD_NULL;
    // If we already have a splat buildvector, then don't fold it if it means introducing zeros.
    if !all_any_ext && xl_is_splat_value(dag, .{n, 0}, true) return SD_NULL;
    elem_ratio := mvt_size_in_bits(out_scalar_ty) / mvt_size_in_bits(source_type);
    filler := ifx all_any_ext then sd_get_poison(dag, source_type) else sd_get_constant(dag, 0, source_type);
    new_elems := elem_ratio * mvt_vector_num_elements(vt);
    vec_vt := mvt_get_vector_vt(source_type, new_elems);
    // Check if the new vector type is legal. (BUILD_VECTOR is Custom, never Legal, for x86's vector types.)
    if vec_vt == .INVALID_SIMPLE_VALUE_TYPE || !xl_is_type_legal(st, vec_vt) ||
       (!xl_is_operation_legal(st, ISD.BUILD_VECTOR, vec_vt) && xl_is_operation_legal(st, ISD.BUILD_VECTOR, vt)) return SD_NULL;
    ops := NewArray(new_elems, SDValue,, allocator = temp);
    for * ops it.* = filler;
    // Populate the new build_vector (little endian).
    for i: 0..num_in - 1 {
        cst := sd_op(dag, n, cast(u32) i);
        in := ifx sd_is_undef(dag, cst) then sd_get_undef(dag, source_type) else sd_op(dag, cst.node, 0);
        ops[cast(u32) i * elem_ratio] = in;
    }
    bv := sd_get_build_vector(dag, vec_vt, ops);
    // The new BUILD_VECTOR node has the potential to be further optimized.
    xl_cmb_add(c, bv.node);
    return sd_get_bitcast(dag, vt, bv);
}

// reduceBuildVecTruncToBitCast: (build_vec (trunc $1), (trunc (srl $1 half-width)), ...) -> (bitcast $1)
xl_reduce_build_vec_trunc_to_bitcast :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    // Don't run this before LegalizeTypes if VT is legal.
    if c.level < .AfterLegalizeTypes && xl_is_type_legal(c.st, vt) return SD_NULL;
    scalar_bits := cast(u64) mvt_size_in_bits(mvt_vector_element_type(vt));
    // Only for power of two types to be sure that bitcast works well.
    if scalar_bits == 0 || (scalar_bits & (scalar_bits - 1)) != 0 return SD_NULL;
    peek :: (dag: *Sel_Dag, v: SDValue) -> SDValue { if sd_vopc(dag, v) == ISD.BITCAST return sd_op(dag, v.node, 0); return v; }
    src := SD_NULL;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 {
        in := peek(dag, sd_op(dag, n, cast(u32) i));
        if sd_is_undef(dag, in) continue;
        if sd_vopc(dag, in) != ISD.TRUNCATE return SD_NULL;
        in = peek(dag, sd_op(dag, in.node, 0));
        if sd_vopc(dag, in) != ISD.SRL {
            // For now only build_vec without shuffling.
            if i != 0 return SD_NULL;
            src = in;
        } else {
            part := peek(dag, sd_op(dag, in.node, 0));
            if sd_is_null(src) src = part;
            else if src != part return SD_NULL;   // Vector parts do not stem from the same variable
            ok, sh := xl_bv_const_index(dag, sd_op(dag, in.node, 1));
            if !ok return SD_NULL;
            // The extracted value is not extracted at the right position
            if sh != cast(u64) i * scalar_bits return SD_NULL;
        }
    }
    // Only cast if the size is the same
    if sd_is_null(src) || mvt_size_in_bits(sd_vt(dag, src)) != mvt_size_in_bits(vt) return SD_NULL;
    return sd_get_bitcast(dag, vt, src);
}

// reduceBuildVecToShuffleWithZero: buildvec undef, ..., (zext (extractelt V, IndexC)), undef... ->
// bitcast (shuffle V, ZeroVec, VectorMask)
xl_reduce_build_vec_to_shuffle_with_zero :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    num_ops := cast(s64) sd_nops(dag, n);
    zext_elt := -1;
    for i: 0..num_ops - 1 {
        if sd_is_undef(dag, sd_op(dag, n, cast(u32) i)) continue;
        if zext_elt == -1 zext_elt = i;
        else return SD_NULL;
    }
    // Bail out if there's no non-undef element.
    if zext_elt == -1 return SD_NULL;
    // The other element must be a zero-extended scalar extracted from a vector at a constant index, and the build
    // vector must not implicitly truncate/extend its elements.
    vt := sd_node_vt(dag, n, 0);
    zext := sd_op(dag, n, cast(u32) zext_elt);
    if sd_vopc(dag, zext) != ISD.ZERO_EXTEND || !sd_value_has_one_use(dag, zext) return SD_NULL;
    extract := sd_op(dag, zext.node, 0);
    if sd_vopc(dag, extract) != ISD.EXTRACT_VECTOR_ELT return SD_NULL;
    ok, ext_idx := xl_bv_const_index(dag, sd_op(dag, extract.node, 1));
    if !ok || mvt_size_in_bits(sd_vt(dag, zext)) != mvt_size_in_bits(mvt_vector_element_type(vt)) return SD_NULL;
    // The zero-extend must be a multiple of the source size, and we must be building a vector of the same size as
    // the source of the extract element.
    dest_size := mvt_size_in_bits(sd_vt(dag, zext));
    src_size := mvt_size_in_bits(sd_vt(dag, extract));
    vec := sd_op(dag, extract.node, 0);
    if dest_size % src_size != 0 || mvt_size_in_bits(sd_vt(dag, vec)) != mvt_size_in_bits(vt) return SD_NULL;
    // Create a shuffle mask that will combine the extracted element with zeros and undefs.
    zext_ratio := cast(s64) (dest_size / src_size);
    num_mask_elts := num_ops * zext_ratio;
    mask := NewArray(num_mask_elts, s32,, allocator = temp);
    for i: 0..num_mask_elts - 1 {
        mask[i] = -1;
        if i / zext_ratio == zext_elt {
            // The low bits map to the source vector, the high bits to element 0 of the zero vector (little endian).
            mask[i] = ifx i % zext_ratio == 0 then cast(s32) ext_idx else cast(s32) num_mask_elts;
        }
    }
    vec_vt := sd_vt(dag, vec);
    zero_vec := sd_get_constant(dag, 0, vec_vt);
    shuf := xl_build_legal_vector_shuffle(c, vec_vt, vec, zero_vec, mask);
    if sd_is_null(shuf) return SD_NULL;
    return sd_get_bitcast(dag, vt, shuf);
}

// getFirstIndexOf
xl_bv_first_index_of :: (vs: [] SDValue, v: SDValue) -> s64 {
    for vs if it == v return it_index;
    return -1;
}

// isNullConstant || isNullFPConstant
xl_bv_is_zero_elt :: (dag: *Sel_Dag, v: SDValue) -> bool {
    return xl_is_null_constant(dag, v) || xl_is_null_fp_constant(dag, v);
}

// reduceBuildVecToShuffle
xl_reduce_build_vec_to_shuffle :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    // Only type-legal BUILD_VECTOR nodes are converted to shuffle nodes.
    if !xl_is_type_legal(st, vt) return SD_NULL;
    v := xl_reduce_build_vec_to_shuffle_with_zero(c, n);
    if !sd_is_null(v) return v;
    // May only combine to shuffle after legalize if shuffle is legal.
    if c.legal_operations && !xl_is_operation_legal(st, ISD.VECTOR_SHUFFLE, vt) return SD_NULL;

    uses_zero_vector := false;
    num_elems := cast(s64) sd_nops(dag, n);
    // For each element: -1 undef, 0 the zero vector, >0 an index into vec_in (vec_in[0] is a placeholder).
    vector_mask := NewArray(num_elems, s64,, allocator = temp);
    vec_in: [..] SDValue; vec_in.allocator = temp;
    array_add(*vec_in, SD_NULL);
    one_const_extract_index: u64 = 0xFFFF_FFFF;
    num_extracts := 0;
    elt_vt := mvt_vector_element_type(vt);
    for i: 0..num_elems - 1 {
        vector_mask[i] = -1;
        op := sd_op(dag, n, cast(u32) i);
        if sd_is_undef(dag, op) continue;
        // See if we can use a blend with a zero vector.
        if xl_bv_is_zero_elt(dag, op) { uses_zero_vector = true; vector_mask[i] = 0; continue; }
        // Not an undef or zero: it must be an EXTRACT_VECTOR_ELT with an in-range constant index.
        if sd_vopc(dag, op) != ISD.EXTRACT_VECTOR_ELT return SD_NULL;
        from := sd_op(dag, op.node, 0);
        ok, idx := xl_bv_const_index(dag, sd_op(dag, op.node, 1));
        if !ok return SD_NULL;
        from_vt := sd_vt(dag, from);
        if idx >= cast(u64) mvt_vector_num_elements(from_vt) || dag.n_aux2[sd_op(dag, op.node, 1).node] != 0 return SD_NULL;
        // All inputs must have the same element type as the output.
        if elt_vt != mvt_vector_element_type(from_vt) return SD_NULL;
        one_const_extract_index = idx;
        num_extracts += 1;
        // Have we seen this input vector before?
        k := xl_bv_first_index_of(vec_in, from);
        if k == -1 { k = vec_in.count; array_add(*vec_in, from); }
        vector_mask[i] = k;
    }
    // If we didn't find at least one input vector, bail out.
    if vec_in.count < 2 return SD_NULL;

    // If all the operands extract from the same vector, split the vector based on the maximum access index.
    did_split_vec := false;
    if vec_in.count == 2 {
        // A single cheap constant-index extract with other constant/undef elements: no shuffle.
        if num_extracts == 1 && xl_is_operation_legal_or_custom(st, ISD.EXTRACT_VECTOR_ELT, vt) &&
           xl_is_type_legal(st, elt_vt) && xl_is_extract_vec_elt_cheap(vt, one_const_extract_index) return SD_NULL;
        max_index: u64 = 0;
        vec := vec_in[vec_in.count - 1];
        in_vt := sd_vt(dag, vec);
        index_vec := NewArray(num_elems, u64,, allocator = temp);
        for i: 0..num_elems - 1 {
            if vector_mask[i] <= 0 continue;
            index := dag.n_aux[sd_op(dag, sd_op(dag, n, cast(u32) i).node, 1).node];
            index_vec[i] = index;
            max_index = max(max_index, index);
        }
        nearest_pow2: u64 = 1;   // PowerOf2Ceil (0 -> 0)
        if max_index == 0 nearest_pow2 = 0;
        else while nearest_pow2 < max_index nearest_pow2 <<= 1;
        if nearest_pow2 > 2 && max_index < nearest_pow2 && cast(u64) num_elems * 2 < nearest_pow2 {
            split_size := nearest_pow2 / 2;
            split_vt := mvt_get_vector_vt(mvt_vector_element_type(in_vt), cast(u32) split_size);
            if split_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_type_legal(st, split_vt) &&
               split_size + cast(u64) mvt_vector_num_elements(split_vt) <= cast(u64) mvt_vector_num_elements(in_vt) {
                vec_in2 := sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, split_vt, vec, sd_get_vector_idx_constant(dag, split_size));
                vec_in1 := sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, split_vt, vec, sd_get_vector_idx_constant(dag, 0));
                pop(*vec_in);
                array_add(*vec_in, vec_in1);
                array_add(*vec_in, vec_in2);
                did_split_vec = true;
                for i: 0..num_elems - 1 {
                    if vector_mask[i] <= 0 continue;
                    vector_mask[i] = ifx index_vec[i] < split_size then cast(s64) 1 else 2;
                }
            }
        }
    }

    // Sort input vectors by decreasing vector element count (stable; the placeholder stays first).
    sorted: [..] SDValue; sorted.allocator = temp;
    array_add(*sorted, vec_in[0]);
    {
        rest: [..] SDValue; rest.allocator = temp;
        for 1..vec_in.count - 1 array_add(*rest, vec_in[it]);
        // insertion sort: stable
        for i: 1..rest.count - 1 {
            x := rest[i];
            xn := mvt_vector_num_elements(sd_vt(dag, x));
            j := i - 1;
            while j >= 0 && mvt_vector_num_elements(sd_vt(dag, rest[j])) < xn { rest[j + 1] = rest[j]; j -= 1; }
            rest[j + 1] = x;
        }
        for rest array_add(*sorted, it);
    }
    // Rebuild the vector mask against the sorted order.
    for * vector_mask {
        if it.* <= 0 continue;
        it.* = xl_bv_first_index_of(sorted, vec_in[it.*]);
    }
    vec_in = sorted;

    // Shuffle phase: take pairs of vectors and shuffle them so that the result has elements from these vectors in
    // the correct places.
    shuffles: [..] SDValue; shuffles.allocator = temp;
    for in: 0..(vec_in.count / 2) - 1 {
        left_idx := 2 * in + 1;
        vec_left := vec_in[left_idx];
        vec_right := ifx left_idx + 1 < vec_in.count then vec_in[left_idx + 1] else SD_NULL;
        shuffle := xl_create_build_vec_shuffle(c, n, vector_mask, vec_left, vec_right, left_idx, did_split_vec);
        if sd_is_null(shuffle) return SD_NULL;
        array_add(*shuffles, shuffle);
    }
    // If we need the zero vector as an "ingredient" in the blend tree, add it to the list of shuffles.
    if uses_zero_vector {
        if mvt_is_integer(vt) array_add(*shuffles, sd_get_constant(dag, 0, vt));
        else array_add(*shuffles, sd_get_splat_build_vector(dag, vt, sd_get_constant_fp(dag, const_null_value(xl_type_for_mvt(elt_vt)), elt_vt)));
    }
    // If we only have one shuffle, we're done.
    if shuffles.count == 1 return shuffles[0];

    // Update the vector mask to point to the post-shuffle vectors.
    for * vector_mask {
        if it.* == 0 it.* = shuffles.count - 1;
        else it.* = (it.* - 1) / 2;   // (undef: (-1 - 1) / 2 == -1, truncating division as in C++)
    }
    // More than one shuffle: generate a binary tree of blends. Make sure the initial size is even.
    if shuffles.count % 2 array_add(*shuffles, sd_get_poison(dag, vt));
    cur_size := shuffles.count;
    while cur_size > 1 {
        defer cur_size /= 2;
        if cur_size % 2 {
            if cur_size >= shuffles.count array_add(*shuffles, sd_get_poison(dag, vt));
            else shuffles[cur_size] = sd_get_poison(dag, vt);
            cur_size += 1;
        }
        for in: 0..(cur_size / 2) - 1 {
            left := 2 * in;
            right := 2 * in + 1;
            mask := NewArray(num_elems, s32,, allocator = temp);
            for * mask it.* = -1;
            l := shuffles[left];
            lmask: [] s32;
            is_left_shuffle := sd_vopc(dag, l) == ISD.VECTOR_SHUFFLE && sd_use_empty(dag, l.node) && sd_is_undef(dag, sd_op(dag, l.node, 1)) &&
                               sd_vt(dag, sd_op(dag, l.node, 0)) == sd_vt(dag, l);
            if is_left_shuffle { lmask = sd_shuffle_mask(dag, l.node); l = sd_op(dag, l.node, 0); }
            r := shuffles[right];
            rmask: [] s32;
            is_right_shuffle := sd_vopc(dag, r) == ISD.VECTOR_SHUFFLE && sd_use_empty(dag, r.node) && sd_is_undef(dag, sd_op(dag, r.node, 1)) &&
                                sd_vt(dag, sd_op(dag, r.node, 0)) == sd_vt(dag, r);
            if is_right_shuffle { rmask = sd_shuffle_mask(dag, r.node); r = sd_op(dag, r.node, 0); }
            for i: 0..num_elems - 1 {
                if vector_mask[i] == left {
                    mask[i] = cast(s32) i;
                    if is_left_shuffle mask[i] = lmask[i];
                    vector_mask[i] = in;
                } else if vector_mask[i] == right {
                    mask[i] = cast(s32) (i + num_elems);
                    if is_right_shuffle mask[i] = rmask[i] + cast(s32) num_elems;
                    vector_mask[i] = in;
                }
            }
            shuffles[in] = sd_get_vector_shuffle(dag, vt, l, r, mask);
        }
    }
    return shuffles[0];
}

// createBuildVecShuffle
xl_create_build_vec_shuffle :: (c: *Xl_Combiner, n: u32, vector_mask: [] s64, vec_in1_in: SDValue, vec_in2_in: SDValue, left_idx: s64, did_split_vec: bool) -> SDValue {
    dag := c.dag; st := c.st;
    vec_in1 := vec_in1_in; vec_in2 := vec_in2_in;
    vt := sd_node_vt(dag, n, 0);
    in_vt1 := sd_vt(dag, vec_in1);
    in_vt2 := ifx sd_is_null(vec_in2) then in_vt1 else sd_vt(dag, vec_in2);
    num_elems := cast(s64) mvt_vector_num_elements(vt);
    shuffle_num_elems := num_elems;
    // If we artificially split a vector in two already, then the offsets in the operands will all be based off of
    // VecIn1, even those in VecIn2.
    vec2_offset := ifx did_split_vec then 0 else cast(s64) mvt_vector_num_elements(in_vt1);
    vt_size := mvt_size_in_bits(vt);
    in_vt1_size := mvt_size_in_bits(in_vt1);
    in_vt2_size := mvt_size_in_bits(in_vt2);
    // We can't generate a shuffle node with mismatched input and output types: make the types match the output.
    if in_vt1 != vt || in_vt2 != vt {
        if vt_size % in_vt1_size == 0 && in_vt1 == in_vt2 {
            // If the output vector length is a multiple of both input lengths, concatenate them and pad with poison.
            num_concats := vt_size / in_vt1_size;
            ops := NewArray(num_concats, SDValue,, allocator = temp);
            for * ops it.* = sd_get_poison(dag, in_vt1);
            ops[0] = vec_in1;
            ops[1] = ifx sd_is_null(vec_in2) then sd_get_poison(dag, in_vt1) else vec_in2;
            vec_in1 = sd_get_concat_vectors(dag, vt, ops);
            vec_in2 = SD_NULL;
        } else if in_vt1_size == vt_size * 2 {
            if !xl_is_extract_subvector_cheap(st, vt, in_vt1, cast(u64) num_elems) return SD_NULL;
            if sd_is_null(vec_in2) {
                // One input vector, twice the size of the output: split it in two.
                vec_in2 = sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, vt, vec_in1, sd_get_vector_idx_constant(dag, cast(u64) num_elems));
                vec_in1 = sd_get_extract_subvector(dag, vt, vec_in1, 0);
                vec2_offset = num_elems;
            } else {
                // VecIn1 is wider than the output: pad the smaller input with undefs, shuffle at the input width,
                // and extract the output. The shuffle type is different than VT, so check legality again.
                if c.legal_operations && !xl_is_operation_legal(st, ISD.VECTOR_SHUFFLE, in_vt1) return SD_NULL;
                // Legalizing INSERT_SUBVECTOR is tricky; if the inserted type is illegal, don't even try.
                if in_vt1 != in_vt2 {
                    if !xl_is_type_legal(st, in_vt2) return SD_NULL;
                    vec_in2 = sd_get_insert_subvector(dag, sd_get_poison(dag, in_vt1), vec_in2, 0);
                }
                shuffle_num_elems = num_elems * 2;
            }
        } else if in_vt2_size * 2 == vt_size && in_vt1_size == vt_size {
            ops := NewArray(2, SDValue,, allocator = temp);
            ops[0] = vec_in2; ops[1] = sd_get_poison(dag, in_vt2);
            vec_in2 = sd_get_concat_vectors(dag, vt, ops);
        } else if in_vt1_size / vt_size > 1 && in_vt1_size % vt_size == 0 {
            if !xl_is_extract_subvector_cheap(st, vt, in_vt1, cast(u64) num_elems) || !xl_is_type_legal(st, in_vt1) || !xl_is_type_legal(st, in_vt2)
                return SD_NULL;
            // If dest vector has less than two elements, then use shuffle and extract from larger regs will cost
            // even more.
            if num_elems <= 2 || sd_is_null(vec_in2) return SD_NULL;
            if c.legal_operations && !xl_is_operation_legal(st, ISD.VECTOR_SHUFFLE, in_vt1) return SD_NULL;
            if in_vt1 != in_vt2 vec_in2 = sd_get_insert_subvector(dag, sd_get_poison(dag, in_vt1), vec_in2, 0);
            shuffle_num_elems = cast(s64) (in_vt1_size / vt_size) * num_elems;
        } else {
            return SD_NULL;
        }
    }
    // Initialize mask to undef; only the used elements are set (the high lanes of a wider shuffle stay undef).
    mask := NewArray(shuffle_num_elems, s32,, allocator = temp);
    for * mask it.* = -1;
    for i: 0..num_elems - 1 {
        if vector_mask[i] <= 0 continue;
        ext_index := cast(s64) dag.n_aux[sd_op(dag, sd_op(dag, n, cast(u32) i).node, 1).node];
        if vector_mask[i] == left_idx mask[i] = cast(s32) ext_index;
        else if vector_mask[i] == left_idx + 1 mask[i] = cast(s32) (vec2_offset + ext_index);
    }
    // The type the input vectors may have changed above.
    in_vt1 = sd_vt(dag, vec_in1);
    // If we already have a VecIn2, it should have the same type as VecIn1; otherwise use poison.
    if sd_is_null(vec_in2) vec_in2 = sd_get_poison(dag, in_vt1);
    shuffle := sd_get_vector_shuffle(dag, in_vt1, vec_in1, vec_in2, mask);
    if shuffle_num_elems > num_elems shuffle = sd_get_extract_subvector(dag, vt, shuffle, 0);
    return shuffle;
}
