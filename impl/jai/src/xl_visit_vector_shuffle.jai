// DAGCombiner::visitVECTOR_SHUFFLE, in LLVM's order: operand canonicalization, shuffle-of-insert, splat folds,
// demanded elements, shuffle-of-shuffle, extend/truncate-in-reg shuffles, concat partitions, insert_subvector
// matching, clear masks, shuffles of scalars (xl_vector.jai), bitcast shuffles, and merging shuffles of shuffles
// (MergeInnerShuffle, also through binops).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitVECTOR_SHUFFLE, replaceShuffleOfInsert,
// getShuffleMaskIndexOfOneElementFromOp0IntoOp1, combineShuffleOfSplatVal, formSplatFromShuffles,
// simplifyShuffleOfShuffle, canCombineShuffleToExtendVectorInreg, combineShuffleToAnyExtendVectorInreg,
// combineShuffleToZeroExtendVectorInReg, combineTruncationShuffle, partitionShuffleOfConcats,
// combineShuffleOfBitcast, foldShuffleOfConcatUndefs), llvm/lib/Analysis/VectorUtils.cpp
// (getShuffleMaskWithWidestElts) and llvm/lib/Target/X86/X86ISelLowering.cpp (isVectorClearMaskLegal).

// MVT::changeVectorElementTypeToInteger
xl_vector_to_integer_vt :: (vt: MVT) -> MVT {
    if mvt_is_integer(vt) return vt;
    return mvt_get_vector_vt(mvt_get_integer_vt(mvt_size_in_bits(mvt_vector_element_type(vt))), mvt_vector_num_elements(vt));
}

// getCommutedVectorShuffle
xl_commuted_vector_shuffle :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    m := sd_shuffle_mask(dag, n);
    mask := NewArray(m.count, s32,, allocator = temp);
    for m mask[it_index] = it;
    xl_commute_mask(mask);
    return sd_get_vector_shuffle(dag, vt, sd_op(dag, n, 1), sd_op(dag, n, 0), mask);
}

// X86TargetLowering::isVectorClearMaskLegal
xl_is_vector_clear_mask_legal :: (st: *X86_Lowering, vt: MVT) -> bool {
    // vpblendw and vpshufb for 256-bit vectors are not available on AVX1.
    if !st_hasAVX2(st) && (vt == .v32i8 || vt == .v16i16) return false;
    return xl_is_shuffle_mask_legal(st, vt);
}

// getShuffleMaskWithWidestElts
xl_shuffle_mask_with_widest_elts :: (mask: [] s32) -> [..] s32 {
    input: [..] s32; input.allocator = temp;
    for mask array_add(*input, it);
    scale := 2;
    while scale <= input.count {
        while true {
            ok, out := widen_shuffle_mask_elts(scale, input);
            if !ok break;
            input = out;
        }
        scale += 1;
    }
    return input;
}

// DAGCombiner::hasOperation (isOperationLegalOrCustom with LegalOnly = LegalOperations)
xl_cmb_has_operation :: (c: *Xl_Combiner, opc: u32, vt: MVT) -> bool {
    if c.legal_operations return xl_is_operation_legal(c.st, opc, vt);
    return xl_is_operation_legal_or_custom(c.st, opc, vt);
}

// visitVECTOR_SHUFFLE
xl_visit_vector_shuffle :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    // Canonicalize shuffle undef, undef -> undef
    if sd_is_undef(dag, n0) && sd_is_undef(dag, n1) return sd_get_undef(dag, vt);
    mask := sd_shuffle_mask(dag, n);
    // Canonicalize shuffle v, v -> v, poison
    if n0 == n1 return sd_get_vector_shuffle(dag, vt, n0, sd_get_poison(dag, vt), create_unary_mask(mask, num_elts));
    // Canonicalize shuffle undef, v -> v, undef. Commute the shuffle mask.
    if sd_is_undef(dag, n0) return xl_commuted_vector_shuffle(dag, n);
    // Remove references to rhs if it is undef
    if sd_is_undef(dag, n1) {
        changed := false;
        new_mask := NewArray(num_elts, s32,, allocator = temp);
        for i: 0..num_elts - 1 {
            idx := mask[i];
            if idx >= cast(s32) num_elts { idx = -1; changed = true; }
            new_mask[i] = idx;
        }
        if changed return sd_get_vector_shuffle(dag, vt, n0, n1, new_mask);
    }
    r := xl_replace_shuffle_of_insert(c, n);
    if !sd_is_null(r) return r;
    // A shuffle of a single vector that is a splatted value can always be folded.
    r = xl_combine_shuffle_of_splat_val(c, n);
    if !sd_is_null(r) return r;
    r = xl_form_splat_from_shuffles(c, n);
    if !sd_is_null(r) return r;

    // If it is a splat, check if the argument vector is another splat or a build_vector.
    if xl_is_splat_mask(mask) && xl_splat_mask_index(mask) < cast(s32) num_elts {
        splat_index := cast(s64) xl_splat_mask_index(mask);
        o0 := sd_vopc(dag, n0);
        if sd_value_has_one_use(dag, n0) && xl_is_extract_vec_elt_cheap(vt, cast(u64) splat_index) &&
           xl_x86_is_bin_op(o0) && sd_nvals(dag, n0.node) == 1 {
            // splat (vector_bo L, R), Index --> splat (scalar_bo (extelt L, Index), (extelt R, Index))
            l := sd_op(dag, n0.node, 0); rr := sd_op(dag, n0.node, 1);
            elt_vt := mvt_vector_element_type(vt);
            index := sd_get_vector_idx_constant(dag, cast(u64) splat_index);
            ext_l := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, elt_vt, l, index);
            ext_r := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, elt_vt, rr, index);
            new_bo := sd_get_node_flags(dag, o0, elt_vt, .[ext_l, ext_r], dag.n_flags[n0.node]);
            insert := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, new_bo);
            zero_mask := NewArray(num_elts, s32,, allocator = temp);   // (all zeros)
            return sd_get_vector_shuffle(dag, vt, insert, sd_get_poison(dag, vt), zero_mask);
        }
        // splat(scalar_to_vector(x), 0) -> build_vector(x,...,x)
        // splat(insert_vector_elt(v, x, c), c) -> build_vector(x,...,x)
        if (!c.legal_operations || xl_is_operation_legal(st, ISD.BUILD_VECTOR, vt)) && sd_value_has_one_use(dag, n0) {
            if o0 == ISD.SCALAR_TO_VECTOR && splat_index == 0 return sd_get_splat_build_vector(dag, vt, sd_op(dag, n0.node, 0));
            if o0 == ISD.INSERT_VECTOR_ELT {
                ok, iv := xl_bv_const_index(dag, sd_op(dag, n0.node, 2));
                if ok && iv == cast(u64) splat_index return sd_get_splat_build_vector(dag, vt, sd_op(dag, n0.node, 1));
            }
            // Look through a bitcast if LE and splatting lane 0, through to a scalar_to_vector or a build_vector.
            if o0 == ISD.BITCAST && sd_value_has_one_use(dag, sd_op(dag, n0.node, 0)) && splat_index == 0 {
                n00 := sd_op(dag, n0.node, 0);
                o00 := sd_vopc(dag, n00);
                if o00 == ISD.SCALAR_TO_VECTOR || o00 == ISD.BUILD_VECTOR {
                    n00_vt := sd_vt(dag, n00);
                    if mvt_size_in_bits(mvt_vector_element_type(vt)) <= mvt_size_in_bits(mvt_scalar_type(n00_vt)) &&
                       mvt_is_integer(vt) && mvt_is_integer(n00_vt) {
                        in_vt := xl_type_to_transform_to_mvt(st, mvt_vector_element_type(vt));
                        op := sd_get_zext_or_trunc(dag, sd_op(dag, n00.node, 0), in_vt);
                        return sd_get_splat_build_vector(dag, vt, op);
                    }
                }
            }
        }
        // Look through a bitcast that changes the element type but not the number of elements.
        v := n0;
        if sd_vopc(dag, v) == ISD.BITCAST {
            conv := sd_op(dag, v.node, 0);
            if mvt_is_vector(sd_vt(dag, conv)) && cast(s64) mvt_vector_num_elements(sd_vt(dag, conv)) == num_elts v = conv;
        }
        if sd_vopc(dag, v) == ISD.BUILD_VECTOR {
            base := SD_NULL;
            for i: 0..num_elts - 1 {
                o := sd_op(dag, v.node, cast(u32) i);
                if !sd_is_undef(dag, o) { base = o; break; }
            }
            // Splat of <u, u, u, u>, return <u, u, u, u>
            if sd_is_null(base) return n0;
            all_same := true;
            for i: 0..num_elts - 1 if sd_op(dag, v.node, cast(u32) i) != base { all_same = false; break; }
            // Splat of <x, x, x, x>, return <x, x, x, x>
            if all_same return n0;
            // Canonicalize any other splat as a build_vector, but avoid defining any undefined elements in the mask.
            splatted := sd_op(dag, v.node, cast(u32) splat_index);
            ops := NewArray(num_elts, SDValue,, allocator = temp);
            for i: 0..num_elts - 1 ops[i] = ifx mask[i] < 0 then sd_get_poison(dag, sd_vt(dag, splatted)) else splatted;
            nbv := sd_get_build_vector(dag, sd_vt(dag, v), ops);
            // We may have jumped through bitcasts.
            if sd_vt(dag, v) != vt nbv = sd_get_bitcast(dag, vt, nbv);
            return nbv;
        }
    }

    // Simplify source operands based on shuffle mask.
    if num_elts <= 64 && xl_cmb_simplify_demanded_vector_elts(c, .{n, 0}, xl_db_mask(cast(u32) num_elts), false) return .{n, 0};
    if dag.n_opc[n] == ISD.DELETED_NODE return .{n, 0};
    n0 = sd_op(dag, n, 0); n1 = sd_op(dag, n, 1); mask = sd_shuffle_mask(dag, n);

    // This is intentionally placed after demanded elements simplification because it could eliminate knowledge of
    // undef elements created by this shuffle.
    r = xl_simplify_shuffle_of_shuffle(dag, n);
    if !sd_is_null(r) return r;
    // Match shuffles that can be converted to any_vector_extend_in_reg.
    r = xl_combine_shuffle_to_any_extend_vector_inreg(c, n);
    if !sd_is_null(r) return r;
    // Combine "truncate_vector_in_reg" style shuffles.
    r = xl_combine_truncation_shuffle(dag, n);
    if !sd_is_null(r) return r;

    if sd_vopc(dag, n0) == ISD.CONCAT_VECTORS && c.level < .AfterLegalizeVectorOps &&
       (sd_is_undef(dag, n1) || (sd_vopc(dag, n1) == ISD.CONCAT_VECTORS && sd_vt(dag, sd_op(dag, n0.node, 0)) == sd_vt(dag, sd_op(dag, n1.node, 0)))) {
        r = xl_partition_shuffle_of_concats(dag, n);
        if !sd_is_null(r) return r;
    }

    // shuf (concat X, X), undef, Mask --> shuf (concat X, undef), undef, Mask'
    if sd_vopc(dag, n0) == ISD.CONCAT_VECTORS && sd_is_undef(dag, n1) && sd_nops(dag, n0.node) == 2 &&
       sd_op(dag, n0.node, 0) == sd_op(dag, n0.node, 1) {
        half := cast(s32) (num_elts / 2);
        new_mask := NewArray(num_elts, s32,, allocator = temp);
        for i: 0..num_elts - 1 {
            idx := mask[i];
            if idx >= half idx -= half;
            new_mask[i] = idx;
        }
        if xl_is_shuffle_mask_legal(st, vt) {
            undef_vec := sd_get_poison(dag, sd_vt(dag, sd_op(dag, n0.node, 0)));
            new_cat := sd_get_concat_vectors(dag, vt, .[sd_op(dag, n0.node, 0), undef_vec]);
            return sd_get_vector_shuffle(dag, vt, new_cat, n1, new_mask);
        }
    }

    // See if we can replace a shuffle with an insert_subvector, e.g. v2i32 into v8i32:
    // shuffle(lhs,concat(rhs0,rhs1,rhs2,rhs3),0,1,2,3,10,11,6,7) --> insert_subvector(lhs,rhs1,4).
    if c.level < .AfterLegalizeVectorOps && xl_is_type_legal(st, vt) && xl_is_operation_legal_or_custom(st, ISD.INSERT_SUBVECTOR, vt) {
        shuffle_to_insert :: (dag: *Sel_Dag, st: *X86_Lowering, lhs: SDValue, rhs: SDValue, m: [] s32, num_elts: s64) -> SDValue {
            sub_vt := sd_vt(dag, sd_op(dag, rhs.node, 0));
            num_sub_vecs := cast(s64) sd_nops(dag, rhs.node);
            num_sub_elts := cast(s64) mvt_vector_num_elements(sub_vt);
            if !xl_is_type_legal(st, sub_vt) return SD_NULL;
            // Don't bother if we have an unary shuffle (matches undef + LHS elts).
            unary := true;
            for m if it >= cast(s32) num_elts { unary = false; break; }
            if unary return SD_NULL;
            insertion := NewArray(num_elts, s32,, allocator = temp);
            for sub_vec: 0..num_sub_vecs - 1 {
                sub_idx := 0;
                while sub_idx != num_elts {
                    defer sub_idx += num_sub_elts;
                    for i: 0..num_elts - 1 insertion[i] = cast(s32) i;
                    for i: 0..num_sub_elts - 1 insertion[sub_idx + i] = cast(s32) (num_elts + sub_vec * num_sub_elts + i);
                    matching := true;
                    for i: 0..num_elts - 1 if m[i] >= 0 && insertion[i] != m[i] { matching = false; break; }
                    if matching return sd_get_insert_subvector(dag, lhs, sd_op(dag, rhs.node, cast(u32) sub_vec), cast(u64) sub_idx);
                }
            }
            return SD_NULL;
        }
        if sd_vopc(dag, n1) == ISD.CONCAT_VECTORS {
            r = shuffle_to_insert(dag, st, n0, n1, mask, num_elts);
            if !sd_is_null(r) return r;
        }
        if sd_vopc(dag, n0) == ISD.CONCAT_VECTORS {
            cm := NewArray(mask.count, s32,, allocator = temp);
            for mask cm[it_index] = it;
            xl_commute_mask(cm);
            r = shuffle_to_insert(dag, st, n1, n0, cm, num_elts);
            if !sd_is_null(r) return r;
        }
    }

    // If we're not performing a select/blend shuffle, see if we can convert the shuffle into a AND node, with all
    // the out-of-lane elements are known zero.
    if c.level < .AfterLegalizeDAG && xl_is_type_legal(st, vt) && num_elts <= 64 {
        is_in_lane := true;
        clear_mask := NewArray(num_elts, s32,, allocator = temp);
        demanded_lhs: u64 = 0; demanded_rhs: u64 = 0;
        for i: 0..num_elts - 1 {
            clear_mask[i] = -1;
            m := cast(s64) mask[i];
            if m < 0 continue;
            clear_mask[i] = cast(s32) (ifx m == i then i else i + num_elts);
            is_in_lane = is_in_lane && (m == i || m == i + num_elts);
            if m != i {
                if m < num_elts demanded_lhs |= xl_bit(m % num_elts);
                else demanded_rhs |= xl_bit(m % num_elts);
            }
        }
        if !is_in_lane && (demanded_lhs != 0 || demanded_rhs != 0) &&
           (demanded_lhs == 0 || xl_masked_vector_is_zero(dag, n0, demanded_lhs)) &&
           (demanded_rhs == 0 || xl_masked_vector_is_zero(dag, n1, demanded_rhs)) {
            int_vt := xl_vector_to_integer_vt(vt);
            int_svt := mvt_vector_element_type(int_vt);
            // Transform the type to a legal type so that the buildvector constant elements are not illegal.
            if !xl_is_type_legal(st, int_svt) && c.legal_types int_svt = xl_type_to_transform_to_mvt(st, int_svt);
            if mvt_size_in_bits(int_svt) >= mvt_size_in_bits(mvt_vector_element_type(int_vt)) {
                zero_elt := sd_get_constant(dag, 0, int_svt);
                all_ones := sd_get_constant(dag, 0xFFFF_FFFF_FFFF_FFFF, int_svt);
                and_mask := NewArray(num_elts, SDValue,, allocator = temp);
                for i: 0..num_elts - 1 {
                    and_mask[i] = sd_get_poison(dag, int_svt);
                    if mask[i] >= 0 and_mask[i] = ifx mask[i] == cast(s32) i then all_ones else zero_elt;
                }
                // See if a clear mask is legal instead of going via XformToShuffleWithZero which loses UNDEF mask
                // elements.
                if xl_is_vector_clear_mask_legal(st, int_vt)
                    return sd_get_bitcast(dag, vt, sd_get_vector_shuffle(dag, int_vt, sd_get_bitcast(dag, int_vt, n0), sd_get_constant(dag, 0, int_vt), clear_mask));
                if xl_is_operation_legal_or_custom(st, ISD.AND, int_vt)
                    return sd_get_bitcast(dag, vt, sd_get_node(dag, ISD.AND, int_vt, sd_get_bitcast(dag, int_vt, n0), sd_get_build_vector(dag, int_vt, and_mask)));
            }
        }
    }

    // Attempt to combine a shuffle of 2 inputs of 'scalar sources' - BUILD_VECTOR or SCALAR_TO_VECTOR into a single
    // BUILD_VECTOR.
    if c.level < .AfterLegalizeDAG && xl_is_type_legal(st, vt) {
        r = xl_combine_shuffle_of_scalars(c, n);
        if !sd_is_null(r) return r;
    }

    // If this shuffle only has a single input that is a bitcasted shuffle, attempt to merge the 2 shuffles and
    // suitably bitcast the inputs/output back to their original types.
    if sd_vopc(dag, n0) == ISD.BITCAST && sd_value_has_one_use(dag, n0) && sd_is_undef(dag, n1) &&
       c.level < .AfterLegalizeVectorOps && xl_is_type_legal(st, vt) {
        bc0 := n0;
        while sd_vopc(dag, bc0) == ISD.BITCAST && sd_value_has_one_use(dag, bc0) bc0 = sd_op(dag, bc0.node, 0);   // peekThroughOneUseBitcasts
        if sd_vopc(dag, bc0) == ISD.VECTOR_SHUFFLE && sd_value_has_one_use(dag, bc0) {
            svt := mvt_vector_element_type(vt);
            inner_vt := sd_vt(dag, bc0);
            inner_svt := mvt_vector_element_type(inner_vt);
            // Determine which shuffle works with the smaller scalar type.
            scale_vt := ifx mvt_size_in_bits(svt) < mvt_size_in_bits(inner_svt) then vt else inner_vt;
            scale_svt := mvt_vector_element_type(scale_vt);
            ss := mvt_size_in_bits(scale_svt);
            if xl_is_type_legal(st, scale_vt) && mvt_size_in_bits(inner_svt) % ss == 0 && mvt_size_in_bits(svt) % ss == 0 {
                inner_scale := cast(s64) (mvt_size_in_bits(inner_svt) / ss);
                outer_scale := cast(s64) (mvt_size_in_bits(svt) / ss);
                // Scale the shuffle masks to the smaller scalar type.
                inner_mask := narrow_shuffle_mask_elts(inner_scale, sd_shuffle_mask(dag, bc0.node));
                outer_mask := narrow_shuffle_mask_elts(outer_scale, mask);
                // Merge the shuffle masks.
                new_mask := NewArray(outer_mask.count, s32,, allocator = temp);
                for outer_mask new_mask[it_index] = ifx it < 0 then -1 else inner_mask[it];
                // Test for shuffle mask legality over both commutations.
                sv0 := sd_op(dag, bc0.node, 0); sv1 := sd_op(dag, bc0.node, 1);
                legal := xl_is_shuffle_mask_legal(st, scale_vt);
                if !legal {
                    sv0, sv1 = sv1, sv0;
                    xl_commute_mask(new_mask);
                    legal = xl_is_shuffle_mask_legal(st, scale_vt);
                }
                if legal {
                    sv0 = sd_get_bitcast(dag, scale_vt, sv0);
                    sv1 = sd_get_bitcast(dag, scale_vt, sv1);
                    return sd_get_bitcast(dag, vt, sd_get_vector_shuffle(dag, scale_vt, sv0, sv1, new_mask));
                }
            }
        }
    }

    // Match shuffles of bitcasts, so long as the mask can be treated as the larger type.
    r = xl_combine_shuffle_of_bitcast(c, n);
    if !sd_is_null(r) return r;

    if c.level < .AfterLegalizeDAG && xl_is_type_legal(st, vt) {
        // Canonicalize shuffles according to rules:
        //  shuffle(A, shuffle(A, B)) -> shuffle(shuffle(A,B), A)
        //  shuffle(B, shuffle(A, B)) -> shuffle(shuffle(A,B), B)
        //  shuffle(B, shuffle(A, Undef)) -> shuffle(shuffle(A, Undef), B)
        if sd_vopc(dag, n1) == ISD.VECTOR_SHUFFLE && sd_vopc(dag, n0) != ISD.VECTOR_SHUFFLE {
            sv0 := sd_op(dag, n1.node, 0); sv1 := sd_op(dag, n1.node, 1);
            if n0 == sv0 || sd_is_undef(dag, sv1) || n0 == sv1 return xl_commuted_vector_shuffle(dag, n);
        }
        // Canonicalize splat shuffles to the RHS to improve merging below.
        if sd_vopc(dag, n0) == ISD.VECTOR_SHUFFLE && sd_vopc(dag, n1) == ISD.VECTOR_SHUFFLE &&
           xl_is_splat_mask(sd_shuffle_mask(dag, n0.node)) && !xl_is_splat_mask(sd_shuffle_mask(dag, n1.node))
            return xl_commuted_vector_shuffle(dag, n);

        // Try to fold according to rules:
        //   shuffle(shuffle(A, B, M0), C, M1) -> shuffle(A, B, M2)
        //   shuffle(shuffle(A, B, M0), C, M1) -> shuffle(A, C, M2)
        //   shuffle(shuffle(A, B, M0), C, M1) -> shuffle(B, C, M2)
        // Only fold if this shuffle is the only user of the other shuffle; try the commuted patterns as well.
        for i: 0..1 {
            opi := sd_op(dag, n, cast(u32) i);
            if sd_vopc(dag, opi) == ISD.VECTOR_SHUFFLE && xl_is_only_user_of(dag, n, opi.node) {
                ok, sv0, sv1, m := xl_merge_inner_shuffle(dag, st, i != 0, mask, num_elts, opi.node, sd_op(dag, n, cast(u32) (1 - i)), vt);
                if ok {
                    // Check if all indices in Mask are poison. In case, propagate poison.
                    all_poison := true; for m if it >= 0 { all_poison = false; break; }
                    if all_poison return sd_get_poison(dag, vt);
                    return sd_get_vector_shuffle(dag, vt, ifx sd_is_null(sv0) then sd_get_poison(dag, vt) else sv0,
                                                 ifx sd_is_null(sv1) then sd_get_poison(dag, vt) else sv1, m);
                }
            }
        }

        // Merge shuffles through binops if we are able to merge it with at least one other shuffles.
        // shuffle(bop(shuffle(x,y),shuffle(z,w)),undef)
        // shuffle(bop(shuffle(x,y),shuffle(z,w)),bop(shuffle(a,b),shuffle(c,d)))
        src_opc := sd_vopc(dag, n0);
        if xl_x86_is_bin_op(src_opc) && xl_is_only_user_of(dag, n, n0.node) &&
           (sd_is_undef(dag, n1) || (src_opc == sd_vopc(dag, n1) && xl_is_only_user_of(dag, n, n1.node) && n0.res == n1.res)) {
            op00 := sd_op(dag, n0.node, 0); op01 := sd_op(dag, n0.node, 1);
            op10 := ifx sd_is_undef(dag, n1) then n1 else sd_op(dag, n1.node, 0);
            op11 := ifx sd_is_undef(dag, n1) then n1 else sd_op(dag, n1.node, 1);
            if sd_vt(dag, op00) == vt && sd_vt(dag, op10) == vt && sd_vt(dag, op01) == vt && sd_vt(dag, op11) == vt &&
               (sd_vopc(dag, op00) == ISD.VECTOR_SHUFFLE || sd_vopc(dag, op10) == ISD.VECTOR_SHUFFLE ||
                sd_vopc(dag, op01) == ISD.VECTOR_SHUFFLE || sd_vopc(dag, op11) == ISD.VECTOR_SHUFFLE) {
                can_merge :: (dag: *Sel_Dag, st: *X86_Lowering, mask: [] s32, num_elts: s64, vt: MVT, n0: SDValue, n1: SDValue,
                              op00: SDValue, op01: SDValue, op10: SDValue, op11: SDValue, left_op: bool, commute: bool) -> bool, SDValue, SDValue, [] s32 {
                    inner_n := ifx commute then n1 else n0;
                    op0 := ifx left_op then op00 else op01;
                    op1 := ifx left_op then op10 else op11;
                    if commute op0, op1 = op1, op0;
                    // Only accept the merged shuffle if we don't introduce undef elements, or the inner shuffle
                    // already contained undef elements.
                    if sd_vopc(dag, op0) != ISD.VECTOR_SHUFFLE || !xl_is_only_user_of(dag, inner_n.node, op0.node) return false, SD_NULL, SD_NULL, .[];
                    ok, sv0, sv1, m := xl_merge_inner_shuffle(dag, st, commute, mask, num_elts, op0.node, op1, vt);
                    if !ok return false, SD_NULL, SD_NULL, .[];
                    inner_has_undef := false; for sd_shuffle_mask(dag, op0.node) if it < 0 { inner_has_undef = true; break; }
                    m_has_undef := false; for m if it < 0 { m_has_undef = true; break; }
                    if !(inner_has_undef || !m_has_undef) return false, SD_NULL, SD_NULL, .[];
                    return true, sv0, sv1, m;
                }
                // Ensure we don't increase the number of shuffles - we must merge a shuffle from at least one of the
                // LHS and RHS ops.
                merged_left, lsv0, lsv1, lmask := can_merge(dag, st, mask, num_elts, vt, n0, n1, op00, op01, op10, op11, true, false);
                if !merged_left merged_left, lsv0, lsv1, lmask = can_merge(dag, st, mask, num_elts, vt, n0, n1, op00, op01, op10, op11, true, true);
                if !merged_left { lmask = mask; lsv0 = op00; lsv1 = op10; }
                merged_right, rsv0, rsv1, rmask := can_merge(dag, st, mask, num_elts, vt, n0, n1, op00, op01, op10, op11, false, false);
                if !merged_right merged_right, rsv0, rsv1, rmask = can_merge(dag, st, mask, num_elts, vt, n0, n1, op00, op01, op10, op11, false, true);
                if !merged_right { rmask = mask; rsv0 = op01; rsv1 = op11; }
                if merged_left || merged_right {
                    pz :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue { if sd_is_null(v) return sd_get_poison(dag, vt); return v; }
                    lhs := sd_get_vector_shuffle(dag, vt, pz(dag, lsv0, vt), pz(dag, lsv1, vt), lmask);
                    rhs := sd_get_vector_shuffle(dag, vt, pz(dag, rsv0, vt), pz(dag, rsv1, vt), rmask);
                    bo := sd_get_node_vts(dag, src_opc, dag.n_vts[n0.node], .[lhs, rhs]);
                    return .{bo.node, n0.res};
                }
            }
        }
    }

    r = xl_fold_shuffle_of_concat_undefs(c, n);
    if !sd_is_null(r) return r;
    // Match shuffles that can be converted to ISD::ZERO_EXTEND_VECTOR_INREG. Perform this really late, because it
    // could eliminate knowledge of undef elements created by this shuffle.
    if c.level < .AfterLegalizeTypes {
        r = xl_combine_shuffle_to_zero_extend_vector_inreg(c, n);
        if !sd_is_null(r) return r;
    }
    return SD_NULL;
}

// MergeInnerShuffle: (ok, SV0, SV1, Mask). Merge SVN(OtherSVN, N1) -> shuffle(SV0, SV1, Mask) iff Commute = false,
// SVN(N1, OtherSVN) -> shuffle(SV0, SV1, Mask') iff Commute = true.
xl_merge_inner_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, commute: bool, svn_mask: [] s32, num_elts: s64, other: u32, n1: SDValue, vt: MVT) -> bool, SDValue, SDValue, [] s32 {
    // Don't try to fold splats; they're likely to simplify somehow, or they might be free.
    other_mask := sd_shuffle_mask(dag, other);
    if xl_is_splat_mask(other_mask) return false, SD_NULL, SD_NULL, .[];
    sv0 := SD_NULL; sv1 := SD_NULL;
    m: [..] s32; m.allocator = temp;
    ne := cast(s32) num_elts;
    for i: 0..num_elts - 1 {
        idx := svn_mask[i];
        if idx < 0 { array_add(*m, idx); continue; }   // Propagate Undef.
        if commute idx = ifx idx < ne then idx + ne else idx - ne;
        current: SDValue;
        if idx < ne {
            // This shuffle index refers to the inner shuffle. Look up which vector is actually referenced.
            idx = other_mask[idx];
            if idx < 0 { array_add(*m, idx); continue; }
            current = ifx idx < ne then sd_op(dag, other, 0) else sd_op(dag, other, 1);
        } else {
            // This shuffle index references an element within N1.
            current = n1;
        }
        // Simple case where 'CurrentVec' is UNDEF.
        if sd_is_undef(dag, current) { array_add(*m, -1); continue; }
        // Canonicalize the shuffle index. We don't know yet if CurrentVec will be the first or second operand.
        idx = idx % ne;
        if sd_is_null(sv0) || sv0 == current { sv0 = current; array_add(*m, idx); continue; }
        if sd_is_null(sv1) || sv1 == current { sv1 = current; array_add(*m, idx + ne); continue; }
        // Last chance - see if the vector is another shuffle and if it uses one of the existing candidate shuffle
        // ops.
        if sd_vopc(dag, current) == ISD.VECTOR_SHUFFLE {
            inner_idx := sd_shuffle_mask(dag, current.node)[idx];
            if inner_idx < 0 { array_add(*m, -1); continue; }
            inner_vec := ifx inner_idx < ne then sd_op(dag, current.node, 0) else sd_op(dag, current.node, 1);
            if sd_is_undef(dag, inner_vec) { array_add(*m, -1); continue; }
            inner_idx = inner_idx % ne;
            if inner_vec == sv0 { array_add(*m, inner_idx); continue; }
            if inner_vec == sv1 { array_add(*m, inner_idx + ne); continue; }
        }
        // Bail out if we cannot convert the shuffle pair into a single shuffle.
        return false, SD_NULL, SD_NULL, .[];
    }
    all_undef := true; for m if it >= 0 { all_undef = false; break; }
    if all_undef return true, sv0, sv1, m;
    // Avoid introducing shuffles with illegal mask.
    if xl_is_shuffle_mask_legal(st, vt) return true, sv0, sv1, m;
    sv0, sv1 = sv1, sv0;
    xl_commute_mask(m);
    return xl_is_shuffle_mask_legal(st, vt), sv0, sv1, m;
}

// getShuffleMaskIndexOfOneElementFromOp0IntoOp1
xl_shuffle_mask_index_of_one_element_from_op0_into_op1 :: (mask: [] s32) -> s64 {
    size := cast(s64) mask.count;
    elt_from_op0 := -1;
    for i: 0..size - 1 {
        if mask[i] >= 0 && mask[i] < cast(s32) size {
            // We're looking for a shuffle of exactly one element from operand 0.
            if elt_from_op0 != -1 return -1;
            elt_from_op0 = i;
        } else if mask[i] != cast(s32) (i + size) {
            // Nothing from operand 1 can change lanes.
            return -1;
        }
    }
    return elt_from_op0;
}

// replaceShuffleOfInsert: a shuffle inserting exactly one element of a vector into another, when that element is
// available as a scalar, becomes an insert_vector_elt.
xl_replace_shuffle_of_insert :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    m := sd_shuffle_mask(dag, n);
    mask := NewArray(m.count, s32,, allocator = temp);
    for m mask[it_index] = it;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    idx0 := xl_shuffle_mask_index_of_one_element_from_op0_into_op1(mask);
    if idx0 == -1 {
        // Commute mask and check again.
        xl_commute_mask(mask);
        idx0 = xl_shuffle_mask_index_of_one_element_from_op0_into_op1(mask);
        if idx0 == -1 return SD_NULL;
        op0, op1 = op1, op0;
    }
    // shuffle (insertelt v1, x, C), v2, mask --> insertelt v2, x, C'
    if sd_vopc(dag, op0) == ISD.INSERT_VECTOR_ELT {
        ok, iv := xl_bv_const_index(dag, sd_op(dag, op0.node, 2));
        if ok && iv == cast(u64) mask[idx0]
            return sd_get_node(dag, ISD.INSERT_VECTOR_ELT, sd_vt(dag, op0), op1, sd_op(dag, op0.node, 1), sd_get_vector_idx_constant(dag, cast(u64) idx0));
    }
    if !xl_cmb_has_operation(c, ISD.INSERT_VECTOR_ELT, sd_vt(dag, op0)) return SD_NULL;
    if sd_vopc(dag, op0) == ISD.SCALAR_TO_VECTOR && mask[idx0] == 0
        return sd_get_node(dag, ISD.INSERT_VECTOR_ELT, sd_vt(dag, op0), op1, sd_op(dag, op0.node, 0), sd_get_vector_idx_constant(dag, cast(u64) idx0));
    return SD_NULL;
}

// combineShuffleOfSplatVal: shuffle (shuffle V, undef, splat-mask), undef, M, and unary shuffles whose demanded
// elements are a splat
xl_combine_shuffle_of_splat_val :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    if !sd_is_undef(dag, sd_op(dag, n, 1)) return SD_NULL;
    mask := sd_shuffle_mask(dag, n);
    op0 := sd_op(dag, n, 0);
    // See if this unary non-splat shuffle actually *is* a splat shuffle, in disguise, with all demanded elements
    // being identical.
    if !xl_is_splat_mask(mask) && num_elts <= 64 {
        demanded: u64 = 0;
        for mask if it >= 0 demanded |= xl_bit(it);
        undef_elts: u64 = 0;
        if xl_is_splat_value_demanded(dag, op0, demanded, *undef_elts) {
            // Even if all demanded elements are splat, some of them could be undef. Which lowest demanded element is
            // *not* known-undef?
            min_non_undef: s64 = -1;
            for mask {
                if it < 0 || (undef_elts & xl_bit(it)) continue;
                if min_non_undef == -1 || it < min_non_undef min_non_undef = it;
            }
            if min_non_undef == -1 return sd_get_undef(dag, vt);   // All undef - result is undef.
            splat_mask := NewArray(mask.count, s32,, allocator = temp);
            for mask {
                splat_mask[it_index] = it;
                if it < 0 continue;
                // Otherwise, just pick the lowest demanded non-undef element (or undef for a known-undef element).
                splat_mask[it_index] = ifx undef_elts & xl_bit(it) then -1 else cast(s32) min_non_undef;
            }
            return sd_get_vector_shuffle(dag, vt, op0, sd_op(dag, n, 1), splat_mask);
        }
    }
    // If the inner operand is a known splat with no undefs, just return that directly.
    if xl_is_splat_value(dag, op0, false) return op0;
    if sd_vopc(dag, op0) != ISD.VECTOR_SHUFFLE return SD_NULL;
    splat_mask := sd_shuffle_mask(dag, op0.node);
    if !xl_is_splat_mask(splat_mask) return SD_NULL;
    // Prefer simplifying to the splat-shuffle, if possible: legal if every undef mask element in the splat-shuffle
    // has a corresponding undef element in the user-shuffle's mask or the composition would be undef.
    can_simplify := true;
    for i: 0..mask.count - 1
        if mask[i] != -1 && splat_mask[i] == -1 && splat_mask[mask[i]] != -1 { can_simplify = false; break; }
    if can_simplify return op0;
    // Create a new shuffle with a mask that is composed of the two shuffles' masks.
    new_mask := NewArray(mask.count, s32,, allocator = temp);
    for mask new_mask[it_index] = ifx it == -1 then -1 else splat_mask[it];
    saved := dag.cur_order; dag.cur_order = dag.n_order[op0.node]; defer dag.cur_order = saved;   // SDLoc(Splat)
    return sd_get_vector_shuffle(dag, sd_vt(dag, op0), sd_op(dag, op0.node, 0), sd_op(dag, op0.node, 1), new_mask);
}

// formSplatFromShuffles: shuf (shuf X, undef, InnerMask), undef, OuterMask --> splat X
xl_form_splat_from_shuffles :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if !sd_is_undef(dag, sd_op(dag, n, 1)) return SD_NULL;
    inner := sd_op(dag, n, 0);
    if sd_vopc(dag, inner) != ISD.VECTOR_SHUFFLE || !sd_is_undef(dag, sd_op(dag, inner.node, 1)) return SD_NULL;
    outer_mask := sd_shuffle_mask(dag, n);
    inner_mask := sd_shuffle_mask(dag, inner.node);
    combined := NewArray(outer_mask.count, s32,, allocator = temp);
    splat_index: s32 = -1;
    for i: 0..outer_mask.count - 1 {
        combined[i] = -1;
        ome := outer_mask[i];
        if ome == -1 continue;   // Undef lanes remain undef.
        ime := inner_mask[ome];
        if ime == -1 continue;
        if splat_index == -1 splat_index = ime;
        // Non-matching index - this is not a splat.
        if splat_index != ime return SD_NULL;
        combined[i] = ime;
    }
    vt := sd_node_vt(dag, n, 0);
    if !xl_is_shuffle_mask_legal(c.st, vt) return SD_NULL;
    return sd_get_vector_shuffle(dag, vt, sd_op(dag, inner.node, 0), sd_op(dag, inner.node, 1), combined);
}

// simplifyShuffleOfShuffle: shuf (shuf0 X, Y, Mask0), undef, Mask --> shuf0 when every chosen element matches
xl_simplify_shuffle_of_shuffle :: (dag: *Sel_Dag, n: u32) -> SDValue {
    shuf0 := sd_op(dag, n, 0);
    if sd_vopc(dag, shuf0) != ISD.VECTOR_SHUFFLE || !sd_is_undef(dag, sd_op(dag, n, 1)) return SD_NULL;
    mask := sd_shuffle_mask(dag, n);
    mask0 := sd_shuffle_mask(dag, shuf0.node);
    for i: 0..mask.count - 1 {
        if mask[i] == -1 continue;
        if mask0[mask[i]] != mask0[i] return SD_NULL;
    }
    return shuf0;
}

// canCombineShuffleToExtendVectorInreg: the extended vector type, or INVALID
xl_can_combine_shuffle_to_extend_vector_inreg :: (c: *Xl_Combiner, opc: u32, vt: MVT, legal_types: bool, match: (scale: s64, data: *void) -> bool, data: *void) -> MVT {
    if !mvt_is_integer(vt) return .INVALID_SIMPLE_VALUE_TYPE;
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    elt_bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
    // Search for power-of-2 extensions as they are the most likely.
    scale := 2;
    while scale < num_elts {
        defer scale *= 2;
        if num_elts % scale != 0 continue;
        out_svt := mvt_get_integer_vt(cast(u32) (elt_bits * scale));
        if out_svt == .INVALID_SIMPLE_VALUE_TYPE continue;
        out_vt := mvt_get_vector_vt(out_svt, cast(u32) (num_elts / scale));
        if out_vt == .INVALID_SIMPLE_VALUE_TYPE continue;   // (an extended EVT: never type-legal)
        if (legal_types && !xl_is_type_legal(c.st, out_vt)) || (c.legal_operations && !xl_is_operation_legal_or_custom(c.st, opc, out_vt)) continue;
        if match(scale, data) return out_vt;
    }
    return .INVALID_SIMPLE_VALUE_TYPE;
}

// combineShuffleToAnyExtendVectorInreg: shuffle<0,-1,1,-1> == (v2i64 anyextend_vector_inreg(v4i32))
xl_combine_shuffle_to_any_extend_vector_inreg :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    if !mvt_is_integer(vt) return SD_NULL;
    mask := sd_shuffle_mask(dag, n);
    is_any_extend :: (scale: s64, data: *void) -> bool {
        mask := (cast(*[] s32) data).*;
        for i: 0..mask.count - 1 {
            if mask[i] < 0 continue;
            if i % scale == 0 && mask[i] == cast(s32) (i / scale) continue;
            return false;
        }
        return true;
    }
    // Never create an illegal type. Only create unsupported operations if we are pre-legalization.
    out_vt := xl_can_combine_shuffle_to_extend_vector_inreg(c, ISD.ANY_EXTEND_VECTOR_INREG, vt, true, is_any_extend, *mask);
    if out_vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
    return sd_get_bitcast(dag, vt, sd_get_node(dag, ISD.ANY_EXTEND_VECTOR_INREG, out_vt, sd_op(dag, n, 0)));
}

// combineShuffleToZeroExtendVectorInReg: e.g. v4i32 <0,z,1,u> -> (v2i64 zero_extend_vector_inreg(v4i32 src))
xl_combine_shuffle_to_zero_extend_vector_inreg :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    elt_bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
    if !mvt_is_integer(vt) || num_elts > 64 return SD_NULL;
    m := sd_shuffle_mask(dag, n);
    mask: [..] s32; mask.allocator = temp;
    for m array_add(*mask, it);
    // Which elements of which operand does this shuffle demand?
    demanded: [2] u64;
    for mask {
        if it < 0 continue;
        op_idx := ifx it < cast(s32) num_elts then 0 else 1;
        demanded[op_idx] |= xl_bit(ifx op_idx == 0 then cast(s64) it else cast(s64) it - num_elts);
    }
    // Element-wise(!), which of these demanded elements are known to be zero?
    known_zero: [2] u64;
    for k: 0..1 {
        op := sd_op(dag, n, cast(u32) k);
        for e: 0..num_elts - 1 if (demanded[k] & xl_bit(e)) && xl_masked_vector_is_zero(dag, op, xl_bit(e)) known_zero[k] |= xl_bit(e);
    }
    // Manifest zeroable element knowledge in the shuffle mask (-2: a local sentinel).
    had_zeroable := false;
    for * mask {
        if it.* < 0 continue;
        op_idx := ifx it.* < cast(s32) num_elts then 0 else 1;
        e := ifx op_idx == 0 then cast(s64) it.* else cast(s64) it.* - num_elts;
        if known_zero[op_idx] & xl_bit(e) { it.* = -2; had_zeroable = true; }
    }
    // Don't proceed unless we've refined at least one zeroable mask indice (else: endless combine loops).
    if !had_zeroable return SD_NULL;
    // The shuffle may be more fine-grained than we want. Widen elements first.
    scaled := xl_shuffle_mask_with_widest_elts(mask);
    prescale := mask.count / scaled.count;
    num_elts = scaled.count;
    elt_bits *= prescale;
    psvt := mvt_get_integer_vt(cast(u32) elt_bits);
    prescaled_vt := ifx psvt == .INVALID_SIMPLE_VALUE_TYPE then MVT.INVALID_SIMPLE_VALUE_TYPE else mvt_get_vector_vt(psvt, cast(u32) num_elts);
    if prescaled_vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;   // (an extended EVT)
    if !xl_is_type_legal(st, prescaled_vt) && xl_is_type_legal(st, vt) return SD_NULL;
    // shuffle<0,z,1,-1> == (v2i64 zero_extend_vector_inreg(v4i32)), but not shuffle<z,z,1,-1> nor shuffle<0,z,z,-1>.
    is_zero_extend :: (scale: s64, data: *void) -> bool {
        sm := (cast(*[..] s32) data).*;
        ne := sm.count;
        for src_elt: 0..(ne / scale) - 1 {
            chunk := array_view(sm, src_elt * scale, scale);
            // The first indice in this chunk must be SrcElt, but not zero!
            if chunk[0] < 0 || cast(s64) chunk[0] != src_elt return false;
            // The rest of the indices in this chunk must be zeros.
            for k: 1..scale - 1 if chunk[k] != -2 return false;
        }
        return true;
    }
    for commuted: 0..1 {
        op := sd_op(dag, n, cast(u32) commuted);
        if commuted == 1 xl_commute_mask(scaled);
        out_vt := xl_can_combine_shuffle_to_extend_vector_inreg(c, ISD.ZERO_EXTEND_VECTOR_INREG, prescaled_vt, true, is_zero_extend, *scaled);
        if out_vt != .INVALID_SIMPLE_VALUE_TYPE
            return sd_get_bitcast(dag, vt, sd_get_node(dag, ISD.ZERO_EXTEND_VECTOR_INREG, out_vt, sd_get_bitcast(dag, prescaled_vt, op)));
    }
    return SD_NULL;
}

// combineTruncationShuffle: a 'truncate_vector_inreg' style shuffle of a *_extend_vector_inreg node at the same
// scale -> the extension's source
xl_combine_truncation_shuffle :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    if !mvt_is_integer(vt) return SD_NULL;
    n0 := xl_peek_through_bitcasts(dag, sd_op(dag, n, 0));
    o := sd_vopc(dag, n0);
    if o != ISD.ANY_EXTEND_VECTOR_INREG && o != ISD.SIGN_EXTEND_VECTOR_INREG && o != ISD.ZERO_EXTEND_VECTOR_INREG return SD_NULL;
    n00 := sd_op(dag, n0.node, 0);
    mask := sd_shuffle_mask(dag, n);
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    elt_bits := mvt_size_in_bits(mvt_vector_element_type(vt));
    ext_src_bits := mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, n00)));
    ext_dst_bits := mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, n0)));
    if ext_dst_bits % ext_src_bits != 0 return SD_NULL;
    ext_scale := cast(s64) (ext_dst_bits / ext_src_bits);
    // At the moment we just handle the case where we've truncated back to the same size as before the extension.
    if elt_bits != ext_src_bits return SD_NULL;
    if mvt_size_in_bits(vt) != mvt_size_in_bits(sd_vt(dag, n00)) return SD_NULL;
    // We can remove *extend_vector_inreg only if the truncation happens at the same scale as the extension.
    for i: 0..num_elts - 1 {
        if mask[i] < 0 continue;
        if i * ext_scale < num_elts && cast(s64) mask[i] == i * ext_scale continue;
        return SD_NULL;
    }
    return sd_get_bitcast(dag, vt, n00);
}

// partitionShuffleOfConcats: a shuffle of two CONCAT_VECTORS into a single concat, or a shuffle of a single concat
// into a simpler shuffle then concat
xl_partition_shuffle_of_concats :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    mask := sd_shuffle_mask(dag, n);
    concat_vt := sd_vt(dag, sd_op(dag, n0.node, 0));
    per := cast(s64) mvt_vector_num_elements(concat_vt);
    num_concats := num_elts / per;
    // Special case: shuffle(concat(A,B)) -> concat(shuffle(A,B),UNDEF) if the shuffle doesn't set any of the high
    // half vector elements.
    if per * 2 == num_elts && sd_is_undef(dag, n1) {
        high_undef := true;
        for i: per..2 * per - 1 if mask[i] != -1 { high_undef = false; break; }
        if high_undef {
            nn0 := sd_get_vector_shuffle(dag, concat_vt, sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1), array_view(mask, 0, per));
            return sd_get_concat_vectors(dag, vt, .[nn0, sd_get_poison(dag, concat_vt)]);
        }
    }
    // Look at every vector that's inserted. We're looking for exact subvector-sized copies from a concatenated
    // vector.
    ops := NewArray(num_concats, SDValue,, allocator = temp);
    for k: 0..num_concats - 1 {
        sub := array_view(mask, k * per, per);
        all_undef := true; for sub if it != -1 { all_undef = false; break; }
        if all_undef { ops[k] = sd_get_undef(dag, concat_vt); continue; }
        op_idx := -1;
        for i: 0..per - 1 {
            if sub[i] == -1 continue;
            if cast(s64) sub[i] % per != i return SD_NULL;
            elt_op_idx := cast(s64) sub[i] / per;
            if op_idx >= 0 && elt_op_idx != op_idx return SD_NULL;
            op_idx = elt_op_idx;
        }
        if op_idx < cast(s64) sd_nops(dag, n0.node) ops[k] = sd_op(dag, n0.node, cast(u32) op_idx);
        else ops[k] = sd_op(dag, n1.node, cast(u32) (op_idx - cast(s64) sd_nops(dag, n0.node)));
    }
    return sd_get_concat_vectors(dag, vt, ops);
}

// combineShuffleOfBitcast: a shuffle of bitcasts becomes a shuffle of the bitcast type when the mask can be treated
// as the larger type
xl_combine_shuffle_of_bitcast :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if sd_vopc(dag, op0) != ISD.BITCAST return SD_NULL;
    in_vt := sd_vt(dag, sd_op(dag, op0.node, 0));
    if !mvt_is_vector(in_vt) || (!sd_is_undef(dag, op1) && (sd_vopc(dag, op1) != ISD.BITCAST || sd_vt(dag, sd_op(dag, op1.node, 0)) != in_vt)) return SD_NULL;
    if xl_is_any_constant_build_vector(dag, sd_op(dag, op0.node, 0)) && (sd_is_undef(dag, op1) || xl_is_any_constant_build_vector(dag, sd_op(dag, op1.node, 0)))
        return SD_NULL;
    vt_lanes := cast(s64) mvt_vector_num_elements(vt);
    in_lanes := cast(s64) mvt_vector_num_elements(in_vt);
    if vt_lanes <= in_lanes || vt_lanes % in_lanes != 0 || (c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.VECTOR_SHUFFLE, in_vt))
        return SD_NULL;
    factor := vt_lanes / in_lanes;
    // Check that each group of lanes in the mask are either undef or make a valid mask for the wider lane type.
    ok, new_mask := widen_shuffle_mask_elts(factor, sd_shuffle_mask(dag, n));
    if !ok return SD_NULL;
    if !xl_is_shuffle_mask_legal(st, in_vt) return SD_NULL;
    a := sd_op(dag, op0.node, 0);
    b := ifx sd_is_undef(dag, op1) then sd_get_undef(dag, in_vt) else sd_op(dag, op1.node, 0);
    return sd_get_bitcast(dag, vt, sd_get_vector_shuffle(dag, in_vt, a, b, new_mask));
}

// foldShuffleOfConcatUndefs: shuffle (concat X, undef), (concat Y, undef), Mask -->
// concat (shuffle X, Y, Mask0), (shuffle X, Y, Mask1)
xl_fold_shuffle_of_concat_undefs :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    if sd_vopc(dag, n0) != ISD.CONCAT_VECTORS || sd_nops(dag, n0.node) != 2 || sd_vopc(dag, n1) != ISD.CONCAT_VECTORS || sd_nops(dag, n1.node) != 2 ||
       !sd_is_undef(dag, sd_op(dag, n0.node, 1)) || !sd_is_undef(dag, sd_op(dag, n1.node, 1))
        return SD_NULL;
    mask := sd_shuffle_mask(dag, n);
    vt := sd_node_vt(dag, n, 0);
    num_elts := cast(s64) mvt_vector_num_elements(vt);
    half := num_elts / 2;
    mask0 := NewArray(half, s32,, allocator = temp);
    mask1 := NewArray(half, s32,, allocator = temp);
    for * mask0 it.* = -1;
    for * mask1 it.* = -1;
    for i: 0..num_elts - 1 {
        if mask[i] == -1 continue;
        // If we reference the upper (undef) subvector then the element is undef.
        if cast(s64) mask[i] % num_elts >= half continue;
        m := ifx cast(s64) mask[i] < num_elts then mask[i] else mask[i] - cast(s32) half;
        if i < half mask0[i] = m; else mask1[i - half] = m;
    }
    half_vt := mvt_get_vector_vt(mvt_vector_element_type(vt), cast(u32) half);
    if half_vt == .INVALID_SIMPLE_VALUE_TYPE || !xl_is_shuffle_mask_legal(c.st, half_vt) return SD_NULL;
    x := sd_op(dag, n0.node, 0); y := sd_op(dag, n1.node, 0);
    s0 := sd_get_vector_shuffle(dag, half_vt, x, y, mask0);
    s1 := sd_get_vector_shuffle(dag, half_vt, x, y, mask1);
    return sd_get_concat_vectors(dag, vt, .[s0, s1]);
}
