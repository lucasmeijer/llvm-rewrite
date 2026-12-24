// X86 combineExtractWithShuffle: an extract from a (target) shuffle reads the shuffle's source element directly
// (or zero / undef), with the broadcast, scalar_to_vector and truncate special cases, ending in a legal extract or
// combineExtractFromVectorLoad. Called first by xl_x86_combine_extract_vector_elt (xl_demanded_elts.jai).
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (combineExtractWithShuffle, extract128BitVector /
// extractSubVector, isUndefOrZeroInRange) and llvm/lib/Target/X86/X86ShuffleDecodeConstantPool / X86ISelLowering
// (canWidenShuffleElements with the zero sentinel).

// canWidenShuffleElements(Mask, WidenedMask) with SM_SentinelZero
xl_can_widen_shuffle_elements_z :: (mask: [] s32) -> bool, [..] s32 {
    w: [..] s32; w.allocator = temp;
    if mask.count % 2 return false, w;
    i := 0;
    while i < mask.count {
        defer i += 2;
        m0 := mask[i]; m1 := mask[i + 1];
        // If both elements are undef, its trivial.
        if m0 == XL_SM_UNDEF && m1 == XL_SM_UNDEF { array_add(*w, XL_SM_UNDEF); continue; }
        // An undef mask and a mask value properly aligned to fit with a pair of values: use the non-undef value.
        if m0 == XL_SM_UNDEF && m1 >= 0 && (m1 % 2) == 1 { array_add(*w, m1 / 2); continue; }
        if m1 == XL_SM_UNDEF && m0 >= 0 && (m0 % 2) == 0 { array_add(*w, m0 / 2); continue; }
        // When zeroing, we need to spread the zeroing across both lanes to widen.
        if m0 == XL_SM_ZERO || m1 == XL_SM_ZERO {
            if xl_sm_undef_or_zero(m0) && xl_sm_undef_or_zero(m1) { array_add(*w, XL_SM_ZERO); continue; }
            return false, w;
        }
        // Finally check if the two mask values are adjacent and aligned with a pair.
        if m0 != XL_SM_UNDEF && (m0 % 2) == 0 && m0 + 1 == m1 { array_add(*w, m0 / 2); continue; }
        return false, w;
    }
    return true, w;
}

// extract128BitVector(Vec, IdxVal) = extractSubVector(Vec, IdxVal, 128): the 128-bit chunk holding element IdxVal
xl_extract_128bit_vector :: (dag: *Sel_Dag, vec: SDValue, idx_val: u32) -> SDValue {
    vt := sd_vt(dag, vec);
    el := mvt_vector_element_type(vt);
    factor := mvt_size_in_bits(vt) / 128;
    if factor == 0 xl_fatal("extract128BitVector of a vector narrower than 128 bits");
    rvt := mvt_get_vector_vt(el, mvt_vector_num_elements(vt) / factor);
    // Extract from UNDEF is UNDEF.
    if sd_is_undef(dag, vec) return sd_get_undef(dag, rvt);
    // This is the index of the first element of the vectorWidth-bit chunk we want. Since ElemsPerChunk is a power
    // of 2 just need to clear bits.
    elems_per_chunk := 128 / mvt_size_in_bits(el);
    first := idx_val & ~(elems_per_chunk - 1);
    // If the input is a buildvector just emit a smaller one.
    if sd_vopc(dag, vec) == ISD.BUILD_VECTOR {
        ops := NewArray(elems_per_chunk, SDValue,, allocator = temp);
        for i: 0..cast(s64) elems_per_chunk - 1 ops[i] = sd_op(dag, vec.node, first + cast(u32) i);
        return sd_get_build_vector(dag, rvt, ops);
    }
    return sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, rvt, vec, sd_get_vector_idx_constant(dag, first));
}

// combineExtractWithShuffle
xl_x86_combine_extract_with_shuffle :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    if c.level < .AfterLegalizeVectorOps return SD_NULL;   // DCI.isBeforeLegalizeOps()
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(N)
    src := sd_op(dag, n, 0); idx := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    src_vt := sd_vt(dag, src);
    if !mvt_is_vector(src_vt) return SD_NULL;
    src_svt := mvt_vector_element_type(src_vt);
    src_elt_bits := cast(s64) mvt_size_in_bits(src_svt);
    num_src_elts := cast(s64) mvt_vector_num_elements(src_vt);
    // Don't attempt this for boolean mask vectors or unknown extraction indices.
    if src_svt == .i1 || sd_vopc(dag, idx) != ISD.Constant return SD_NULL;
    if dag.n_aux2[idx.node] != 0 || dag.n_aux[idx.node] >= cast(u64) num_src_elts return SD_NULL;
    idx_c := cast(s64) dag.n_aux[idx.node];
    src_bc := xl_peek_through_bitcasts(dag, src);
    // Handle extract(bitcast(broadcast(scalar_value))).
    if sd_vopc(dag, src_bc) == X86ISD.VBROADCAST {
        src_op := sd_op(dag, src_bc.node, 0);
        src_op_vt := sd_vt(dag, src_op);
        if mvt_is_scalar_integer(src_op_vt) && mvt_is_integer(vt) && (cast(s64) mvt_size_in_bits(src_op_vt) % src_elt_bits) == 0 {
            scale := cast(s64) mvt_size_in_bits(src_op_vt) / src_elt_bits;
            offset := (idx_c % scale) * src_elt_bits;
            // TODO (LLVM): support non-zero offsets.
            if offset == 0 {
                src_op = sd_get_zext_or_trunc(dag, src_op, src_svt);
                return sd_get_zext_or_trunc(dag, src_op, vt);
            }
        }
    }
    // If we're extracting a single element from a broadcast load and there are no other users, just create a
    // single load.
    one_use_bc := src;
    while sd_vopc(dag, one_use_bc) == ISD.BITCAST && sd_value_has_one_use(dag, one_use_bc) one_use_bc = sd_op(dag, one_use_bc.node, 0);   // peekThroughOneUseBitcasts
    if sd_vopc(dag, one_use_bc) == X86ISD.VBROADCAST_LOAD && sd_value_has_one_use(dag, src_bc) {
        mi := src_bc.node;
        bc_width := xl_scalar_value_bits(dag, src_bc);
        if cast(s64) mvt_size_in_bits(dag.n_mem_vt[mi]) == bc_width && cast(s64) mvt_size_in_bits(vt) == bc_width && src_elt_bits == bc_width {
            m := sd_mmo(dag, mi).*;   // (PointerInfo, BaseAlign, Flags; no AA info)
            m.size = mvt_store_size(vt);
            m.ranges = NONE; m.aa_tbaa = NONE;
            load := sd_get_load(dag, vt, sd_op(dag, mi, 0), sd_op(dag, mi, 1), sd_new_mmo(dag, m));
            mark := dag.deleted_log.count;
            sd_replace_all_uses_with(dag, .{mi, 1}, .{load.node, 1});
            for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
            return load;
        }
    }
    // Handle extract(bitcast(scalar_to_vector(scalar_value))) for integers.
    if sd_vopc(dag, src_bc) == ISD.SCALAR_TO_VECTOR && mvt_is_integer(vt) && mvt_is_integer(sd_vt(dag, src_bc)) {
        bc_bits := xl_scalar_value_bits(dag, src_bc);
        scl := sd_op(dag, src_bc.node, 0);
        if (bc_bits % src_elt_bits) == 0 && bc_bits == xl_value_bits(dag, scl) {
            scale := bc_bits / src_elt_bits;
            if idx_c < scale {
                offset := idx_c * src_elt_bits;
                scl_vt := sd_vt(dag, scl);
                if offset != 0 scl = sd_get_node(dag, ISD.SRL, scl_vt, scl, sd_get_constant(dag, cast(u64) offset, xl_shift_amount_ty(scl_vt)));
                scl = sd_get_zext_or_trunc(dag, scl, src_svt);
                return sd_get_zext_or_trunc(dag, scl, vt);
            }
        }
    }
    // Handle extract(truncate(x)) for 0'th index.
    if sd_vopc(dag, src) == ISD.TRUNCATE && idx_c == 0 && (mvt_size_in_bits(src_vt) % 128) == 0 {
        s128 := xl_extract_128bit_vector(dag, sd_op(dag, src.node, 0), 0);
        extract_vt := mvt_get_vector_vt(src_svt, cast(u32) (128 / src_elt_bits));
        return sd_get_node(dag, dag.n_opc[n], vt, xl_bitcast(dag, extract_vt, s128), idx);
    }
    // We can only legally extract other elements from 128-bit vectors and in certain circumstances, depending on
    // SSE-level.
    get_legal_extract :: (dag: *Sel_Dag, st: *X86_Lowering, vec_in: SDValue, vec_vt_in: MVT, idx_in: s64) -> SDValue {
        vec := vec_in; vec_vt := vec_vt_in; i := idx_in;
        svt := mvt_scalar_type(vec_vt);
        if (mvt_size_in_bits(vec_vt) == 256 || mvt_size_in_bits(vec_vt) == 512) && (svt == .i8 || svt == .i16 || svt == .i32 || svt == .i64) {
            ebits := cast(s64) mvt_size_in_bits(svt);
            per_lane := 128 / ebits;
            lane_offset := (i & ~(per_lane - 1)) * ebits;
            lane_idx := lane_offset / xl_scalar_value_bits(dag, vec);
            vec_vt = mvt_get_vector_vt(svt, cast(u32) per_lane);
            vec = xl_extract_128bit_vector(dag, vec, cast(u32) lane_idx);
            i &= per_lane - 1;
        }
        if (vec_vt == .v4i32 || vec_vt == .v2i64) && ((i == 0 && st_hasSSE2(st)) || st_hasSSE41(st))
            return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, mvt_scalar_type(vec_vt), xl_bitcast(dag, vec_vt, vec), sd_get_vector_idx_constant(dag, cast(u64) i));
        if (vec_vt == .v8i16 && st_hasSSE2(st)) || (vec_vt == .v16i8 && st_hasSSE41(st)) {
            o: u32 = ifx vec_vt == .v8i16 then cast(u32) X86ISD.PEXTRW else X86ISD.PEXTRB;
            return sd_get_node(dag, o, .i32, xl_bitcast(dag, vec_vt, vec), sd_get_target_constant(dag, i, .i8));
        }
        return SD_NULL;
    }
    // Resolve the target shuffle inputs and mask.
    bc_vt := sd_vt(dag, src_bc);
    if !mvt_is_vector(bc_vt) || mvt_vector_num_elements(bc_vt) > 64 return SD_NULL;
    ok, mask_in, ops := xl_get_target_shuffle_inputs(c, src_bc, xl_db_mask(cast(s64) mvt_vector_num_elements(bc_vt)), 0, true);
    if !ok return SD_NULL;
    // Shuffle inputs must be the same size as the result.
    for ops if xl_value_bits(dag, it) != cast(s64) mvt_size_in_bits(src_vt) return SD_NULL;
    mask: [..] s32; mask.allocator = temp;
    for mask_in array_add(*mask, it);
    // Attempt to narrow/widen the shuffle mask to the correct size.
    if mask.count != num_src_elts {
        if (num_src_elts % mask.count) == 0 {
            mask = narrow_shuffle_mask_elts(num_src_elts / mask.count, mask);   // (vector_utils.jai)
        } else if (mask.count % num_src_elts) == 0 {
            // Simplify Mask based on demanded element.
            scale := mask.count / num_src_elts;
            lo := scale * idx_c; hi := scale * (idx_c + 1);
            for * mask if it_index < lo || hi <= it_index it.* = XL_SM_UNDEF;
            while mask.count > num_src_elts {
                wok, widened := xl_can_widen_shuffle_elements_z(mask);
                if !wok break;
                mask = widened;
            }
        }
    }
    // If narrowing/widening failed, see if we can extract+zero-extend.
    extract_idx: s32;
    extract_vt: MVT;
    if mask.count == num_src_elts {
        extract_idx = mask[idx_c];
        extract_vt = src_vt;
    } else {
        if (mask.count % num_src_elts) != 0 || mvt_is_floating_point(src_vt) return SD_NULL;
        scale := mask.count / num_src_elts;
        scaled_idx := scale * idx_c;
        for k: scaled_idx + 1..scaled_idx + scale - 1 if !xl_sm_undef_or_zero(mask[k]) return SD_NULL;   // isUndefOrZeroInRange
        extract_idx = mask[scaled_idx];
        extract_vt = mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) (src_elt_bits / scale)), cast(u32) mask.count);
    }
    // If the shuffle source element is undef/zero then we can just accept it.
    if extract_idx == XL_SM_UNDEF return sd_get_undef(dag, vt);
    if extract_idx == XL_SM_ZERO {
        if mvt_is_floating_point(vt) return xl_fp_constant(dag, vt, 0);
        return sd_get_constant(dag, 0, vt);
    }
    src_op := ops[extract_idx / cast(s32) mask.count];
    extract_idx = extract_idx % cast(s32) mask.count;
    v := get_legal_extract(dag, st, src_op, extract_vt, extract_idx);
    if !sd_is_null(v) return sd_get_zext_or_trunc(dag, v, vt);
    if dag.n_opc[n] == ISD.EXTRACT_VECTOR_ELT && extract_vt == src_vt {
        r := xl_x86_combine_extract_from_vector_load(c, n, src_vt, xl_peek_through_bitcasts(dag, src_op), cast(u64) extract_idx);   // (xl_demanded_elts.jai)
        if !sd_is_null(r) return r;
    }
    return SD_NULL;
}
