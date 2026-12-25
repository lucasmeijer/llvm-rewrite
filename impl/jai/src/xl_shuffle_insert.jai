// X86 128-bit shuffle lowering helpers: computeZeroableShuffleElements (per element, through BUILD_VECTOR operands),
// getScalarValueForVectorElement and lowerShuffleAsElementInsertion (VZEXT_MOVL / MOVSS / MOVSD of a single
// inserted element), called from xl_vector.jai's lowerV2F64 / V2I64 / V4F32 / V4I32 shuffle lowering.
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (computeZeroableShuffleElements,
// getScalarValueForVectorElement, lowerShuffleAsElementInsertion). The i8 / i16 element paths of the insertion are
// not reached: v8i16 / v16i8 shuffles have their own lowering (xl_vector_i8i16.jai).

// computeZeroableShuffleElements: (KnownUndef, KnownZero) bit masks per mask element
xl_compute_zeroable_shuffle_elements :: (dag: *Sel_Dag, mask: [] s32, v1_in: SDValue, v2_in: SDValue) -> u64, u64 {
    known_undef: u64 = 0; known_zero: u64 = 0;
    size := cast(s32) mask.count;
    if size > 64 return 0, 0;
    v1 := xl_peek_through_bitcasts(dag, v1_in); v2 := xl_peek_through_bitcasts(dag, v2_in);
    v1_is_zero := xl_is_build_vector_all_zeros(dag, v1);
    v2_is_zero := xl_is_build_vector_all_zeros(dag, v2);
    vector_bits := xl_value_bits(dag, v1);
    scalar_bits := vector_bits / size;
    for m, i: mask {
        bit := (cast(u64) 1) << cast(u64) i;
        // Handle the easy cases.
        if m < 0 { known_undef |= bit; continue; }
        if (m < size && v1_is_zero) || (m >= size && v2_is_zero) { known_zero |= bit; continue; }
        // Determine shuffle input and normalize the mask.
        v := ifx m < size then v1 else v2;
        mm := m % size;
        // Currently we can only search BUILD_VECTOR for UNDEF/ZERO elements.
        if sd_vopc(dag, v) != ISD.BUILD_VECTOR continue;
        nops := cast(s32) sd_nops(dag, v.node);
        if (size % nops) == 0 {
            // If the BUILD_VECTOR has fewer elements then the bitcasted portion of the (larger) source element must
            // be UNDEF/ZERO.
            scale := size / nops;
            op := sd_op(dag, v.node, cast(u32) (mm / scale));
            if sd_is_undef(dag, op) known_undef |= bit;
            if xl_is_zero_node(dag, op) known_zero |= bit;
            else {
                o := sd_vopc(dag, op);
                if o == ISD.Constant || o == ISD.ConstantFP {
                    bits: u64;
                    ok := true;
                    if o == ISD.Constant { bits = dag.n_aux[op.node]; if mvt_size_in_bits(sd_vt(dag, op)) > 64 ok = false; }
                    else { ok, bits = xl_fp_constant_bits(dag, op); }
                    if ok {
                        sh := cast(u64) ((mm % scale) * scalar_bits);
                        val := ifx sh >= 64 then cast(u64) 0 else (bits >> sh) & xl_db_mask(scalar_bits);
                        if val == 0 known_zero |= bit;
                    }
                }
            }
            continue;
        }
        if (nops % size) == 0 {
            // If the BUILD_VECTOR has more elements then all the (smaller) source elements must be UNDEF or ZERO.
            scale := nops / size;
            all_undef := true; all_zero := true;
            for j: 0..scale - 1 {
                op := sd_op(dag, v.node, cast(u32) (mm * scale + j));
                all_undef &= sd_is_undef(dag, op);
                all_zero &= xl_is_zero_node(dag, op);
            }
            if all_undef known_undef |= bit;
            if all_zero known_zero |= bit;
        }
    }
    return known_undef, known_zero;
}

// getScalarValueForVectorElement: the scalar for element Idx of a BUILD_VECTOR (or element 0 of a
// SCALAR_TO_VECTOR), as the vector's element type; null if bitcasts change the element size
xl_get_scalar_value_for_vector_element :: (dag: *Sel_Dag, v_in: SDValue, idx: s32) -> SDValue {
    vt := sd_vt(dag, v_in);
    evt := mvt_vector_element_type(vt);
    v := xl_peek_through_bitcasts(dag, v_in);
    nvt := sd_vt(dag, v);
    if !mvt_is_vector(nvt) || mvt_size_in_bits(mvt_vector_element_type(nvt)) != mvt_size_in_bits(evt) return SD_NULL;
    o := sd_vopc(dag, v);
    if o == ISD.BUILD_VECTOR || (idx == 0 && o == ISD.SCALAR_TO_VECTOR) {
        // Ensure the scalar operand is the same size as the destination.
        s := sd_op(dag, v.node, cast(u32) idx);
        if mvt_size_in_bits(evt) == mvt_size_in_bits(sd_vt(dag, s)) return xl_bitcast(dag, evt, s);
    }
    return SD_NULL;
}

// lowerShuffleAsElementInsertion: a single element of V2 inserted into a zeroable (or in-place) V1
xl_lower_shuffle_as_element_insertion :: (dag: *Sel_Dag, st: *X86_Lowering, vt: MVT, v1_in: SDValue, v2_in: SDValue, mask: [] s32, zeroable: u64) -> SDValue {
    v1 := v1_in; v2 := v2_in;
    ext_vt := vt;
    evt := mvt_vector_element_type(vt);
    num_elts := cast(s32) mvt_vector_num_elements(vt);
    elt_bits := cast(s32) mvt_size_in_bits(evt);
    if evt == .f16 return SD_NULL;   // isSoftF16 (no FP16 on SSE2)
    size := cast(s32) mask.count;
    v2_index: s32 = size;
    for m, i: mask if m >= size { v2_index = cast(s32) i; break; }
    if v2_index == size return SD_NULL;   // (no V2 element: callers only get here with one)
    is_v1_zeroable := true;
    for i: 0..size - 1 if i != v2_index && !(zeroable & ((cast(u64) 1) << cast(u64) i)) { is_v1_zeroable = false; break; }
    // Bail if a non-zero V1 isn't used in place.
    if !is_v1_zeroable {
        for m, i: mask { if i == v2_index continue; if m >= 0 && m != i return SD_NULL; }   // isNoopShuffleMask
    }
    // Check for a single input from a SCALAR_TO_VECTOR node.
    v2s := xl_get_scalar_value_for_vector_element(dag, v2, mask[v2_index] - size);
    if !sd_is_null(v2s) && xl_is_type_legal(st, sd_vt(dag, v2s)) {
        // We need to zext the scalar if it is smaller than an i32.
        v2s = xl_bitcast(dag, evt, v2s);
        if evt == .i8 || evt == .i16 xl_fatal("unsupported: lowerShuffleAsElementInsertion of an i8/i16 element");
        v2 = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, ext_vt, v2s);
    } else if mask[v2_index] != size || evt == .i8 || evt == .i16 {
        // Either not inserting from the low element of the input or the input element size is too small to use
        // VZEXT_MOVL to clear the high bits.
        return SD_NULL;
    }
    if !is_v1_zeroable {
        // If V1 can't be treated as a zero vector we have fewer options to lower this. We can't support integer
        // vectors or non-zero targets cheaply.
        if !mvt_is_floating_point(vt) || v2_index != 0 return SD_NULL;
        if mvt_size_in_bits(vt) != 128 return SD_NULL;
        // Otherwise, use MOVSD or MOVSS.
        mov_opc: u32;
        if evt == .f32 mov_opc = X86ISD.MOVSS;
        else if evt == .f64 mov_opc = X86ISD.MOVSD;
        else xl_fatal("Unsupported floating point element type to handle!");
        return sd_get_node(dag, mov_opc, ext_vt, v1, v2);
    }
    // This lowering only works for the low element with floating point vectors.
    if mvt_is_floating_point(vt) && v2_index != 0 return SD_NULL;
    v2 = sd_get_node(dag, X86ISD.VZEXT_MOVL, ext_vt, v2);
    if ext_vt != vt v2 = xl_bitcast(dag, vt, v2);
    if v2_index != 0 {
        // If we have 4 or fewer lanes we can cheaply shuffle the element into the desired position. Otherwise it is
        // more efficient to do a vector shift left (all the inputs are zero).
        if mvt_is_floating_point(vt) || num_elts <= 4 {
            v2_shuffle := NewArray(size, s32,, allocator = temp);
            for * v2_shuffle it.* = 1;
            v2_shuffle[v2_index] = 0;
            v2 = sd_get_vector_shuffle(dag, vt, v2, sd_get_undef(dag, vt), v2_shuffle);
        } else {
            v2 = xl_bitcast(dag, .v16i8, v2);
            v2 = sd_get_node(dag, X86ISD.VSHLDQ, .v16i8, v2, sd_get_target_constant(dag, v2_index * elt_bits / 8, .i8));
            v2 = xl_bitcast(dag, vt, v2);
        }
    }
    return v2;
}

// lowerShuffleAsBitMask: a blend of one input with zeros as an AND with a constant mask
xl_lower_shuffle_as_bit_mask :: (dag: *Sel_Dag, vt: MVT, v1: SDValue, v2: SDValue, mask: [] s32, zeroable: u64) -> SDValue {
    ebits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
    size := cast(s32) mask.count;
    ops := NewArray(size, u64,, allocator = temp);
    v := SD_NULL;
    for m, i: mask {
        if zeroable & ((cast(u64) 1) << cast(u64) i) continue;
        if m % size != i return SD_NULL;   // Not a blend.
        src := ifx m < size then v1 else v2;
        if sd_is_null(v) v = src;
        else if v != src return SD_NULL;   // Can only let one input through the mask.
        ops[i] = xl_db_mask(ebits);
    }
    if sd_is_null(v) return SD_NULL;   // No non-zeroable elements!
    logic_vt := mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) ebits), cast(u32) size);   // changeTypeToInteger
    vmask := xl_get_const_vector(dag, ops, 0, logic_vt);
    and := sd_get_node(dag, ISD.AND, logic_vt, xl_bitcast(dag, logic_vt, v), vmask);
    return xl_bitcast(dag, vt, and);
}

// lowerShuffleAsSpecificExtension (SSE2, 128-bit): zero / any extension of the elements at Offset by Scale
xl_lower_shuffle_as_specific_extension :: (dag: *Sel_Dag, st: *X86_Lowering, vt: MVT, scale_in: s32, offset_in: s32, ext_opc: u32, input_in: SDValue, mask: [] s32) -> SDValue {
    scale := scale_in; offset := offset_in; input_v := input_in;
    elt_bits := cast(s32) mvt_size_in_bits(mvt_vector_element_type(vt));
    num_elements := cast(s32) mvt_vector_num_elements(vt);
    num_elts_per_lane := 128 / elt_bits;
    offset_lane := offset / num_elts_per_lane;
    safe_offset :: (idx: s32) -> bool #expand { return `offset_lane == idx / `num_elts_per_lane; }
    if st_hasSSE41(st) xl_fatal("unsupported: SSE4.1 shuffle extension lowering");
    if mvt_size_in_bits(vt) != 128 xl_fatal("Only 128-bit vectors can be extended.");
    input_v = xl_bitcast(dag, vt, input_v);
    any_ext := ext_opc == ISD.ANY_EXTEND;
    // TODO (LLVM): Add pre-SSE41 SIGN_EXTEND_VECTOR_INREG handling.
    if ext_opc == ISD.SIGN_EXTEND return SD_NULL;
    // For any extends we can cheat for larger element sizes and use shuffle instructions that can fold with a load
    // and/or copy.
    if any_ext && elt_bits == 32 {
        m: [4] s32 = .[offset, -1, ifx safe_offset(offset + 1) then offset + 1 else -1, -1];
        return xl_bitcast(dag, vt, sd_get_node(dag, X86ISD.PSHUFD, .v4i32, xl_bitcast(dag, .v4i32, input_v), xl_imm8(dag, xl_shuffle_imm8(m))));
    }
    if any_ext && elt_bits == 16 && scale > 2 {
        m: [4] s32 = .[offset / 2, -1, ifx safe_offset(offset + 1) then (offset + 1) / 2 else -1, -1];
        input_v = sd_get_node(dag, X86ISD.PSHUFD, .v4i32, xl_bitcast(dag, .v4i32, input_v), xl_imm8(dag, xl_shuffle_imm8(m)));
        w: [4] s32 = .[1, -1, -1, -1];
        odd_even: u32 = ifx (offset & 1) != 0 then cast(u32) X86ISD.PSHUFLW else X86ISD.PSHUFHW;
        return xl_bitcast(dag, vt, sd_get_node(dag, odd_even, .v8i16, xl_bitcast(dag, .v8i16, input_v), xl_imm8(dag, xl_shuffle_imm8(w))));
    }
    // The SSE4A EXTRQ instruction can efficiently extend the first 2 lanes to 64-bits.
    if scale * elt_bits == 64 && elt_bits < 32 && st_hasSSE4A(st) xl_fatal("unsupported: SSE4A EXTRQ shuffle extension");
    // If this would require more than 2 unpack instructions to expand, use pshufb when available.
    if scale > 4 && elt_bits == 8 && st_hasSSSE3(st) xl_fatal("unsupported: SSSE3 PSHUFB shuffle extension");
    // If we are extending from an offset, ensure we start on a boundary that we can unpack from.
    align_to_unpack := offset % (num_elements / scale);
    if align_to_unpack {
        sh := NewArray(num_elements, s32,, allocator = temp);
        for * sh it.* = -1;
        for i: align_to_unpack..num_elements - 1 sh[i - align_to_unpack] = i;
        input_v = sd_get_vector_shuffle(dag, vt, input_v, sd_get_undef(dag, vt), sh);
        offset -= align_to_unpack;
    }
    // Otherwise emit a sequence of unpacks.
    while true {
        unpack: u32 = X86ISD.UNPCKL;
        if offset >= num_elements / 2 { unpack = X86ISD.UNPCKH; offset -= num_elements / 2; }
        input_vt := mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) elt_bits), cast(u32) num_elements);
        ext := ifx any_ext then sd_get_undef(dag, input_vt) else xl_get_zero_vector(dag, input_vt);
        input_v = xl_bitcast(dag, input_vt, input_v);
        input_v = sd_get_node(dag, unpack, input_vt, input_v, ext);
        scale /= 2; elt_bits *= 2; num_elements /= 2;
        if scale <= 1 break;
    }
    return xl_bitcast(dag, vt, input_v);
}

// lowerShuffleAsZeroOrAnyExtend (128-bit)
xl_lower_shuffle_as_zero_or_any_extend :: (dag: *Sel_Dag, st: *X86_Lowering, vt: MVT, v1: SDValue, v2: SDValue, mask: [] s32, zeroable: u64) -> SDValue {
    bits := cast(s32) mvt_size_in_bits(vt);
    num_lanes := bits / 128;
    num_elements := cast(s32) mvt_vector_num_elements(vt);
    num_elts_per_lane := num_elements / num_lanes;
    zb :: (i: s64) -> bool #expand { return (`zeroable & ((cast(u64) 1) << cast(u64) i)) != 0; }
    lower :: (scale: s32) -> SDValue #expand {
        input_v := SD_NULL;
        any_ext := true;
        offset: s32 = 0;
        matches := 0;
        for m_in, i: `mask {
            m := m_in;
            if m < 0 continue;   // Valid anywhere but doesn't tell us anything.
            if i % scale != 0 {
                // Each of the extended elements need to be zeroable.
                if !zb(i) return SD_NULL;
                any_ext = false;   // We no longer are in the anyext case.
                continue;
            }
            // Each of the base elements needs to be consecutive indices into the same input vector.
            v := ifx m < `num_elements then `v1 else `v2;
            m = m % `num_elements;
            if sd_is_null(input_v) { input_v = v; offset = m - cast(s32) (i / scale); }
            else if input_v != v return SD_NULL;   // Flip-flopping inputs.
            // Offset must start in the lowest 128-bit lane or at the start of an upper lane.
            if !((0 <= offset && offset < `num_elts_per_lane) || (offset % `num_elts_per_lane) == 0) return SD_NULL;
            // If we are offsetting, all referenced entries must come from the same lane.
            if offset != 0 && (offset / `num_elts_per_lane) != (m / `num_elts_per_lane) return SD_NULL;
            if m != offset + cast(s32) (i / scale) return SD_NULL;   // Non-consecutive strided elements.
            matches += 1;
        }
        // If we fail to find an input, we have a zero-shuffle which should always have already been handled.
        if sd_is_null(input_v) return SD_NULL;
        // If we are offsetting, don't extend if we only match a single input.
        if offset != 0 && matches < 2 return SD_NULL;
        ext_opc: u32 = ifx any_ext then cast(u32) ISD.ANY_EXTEND else ISD.ZERO_EXTEND;
        return xl_lower_shuffle_as_specific_extension(`dag, `st, `vt, scale, offset, ext_opc, input_v, `mask);
    }
    // Match against a foldable v4i32 VZEXT_MOVL zero-extending instruction.
    if vt == .v4i32 {
        v1o := sd_vopc(dag, v1);
        lead := 0;   // Zeroable.countLeadingOnes()
        k := num_elements - 1;
        while k >= 0 && zb(k) { lead += 1; k -= 1; }
        if (v1o == ISD.SCALAR_TO_VECTOR || (dag.n_mmo[v1.node] != NONE && !sd_is_machine_opcode(v1o))) && mask[0] == 0 && num_elements - 1 == lead
            return sd_get_node(dag, X86ISD.VZEXT_MOVL, vt, v1);
    }
    // The widest scale possible for extending is to a 64-bit integer. Each iteration, try extending the elements
    // half as much, but into twice as many elements.
    num_ext := bits / 64;
    while num_ext < num_elements {
        r := lower(num_elements / num_ext);
        if !sd_is_null(r) return r;
        num_ext *= 2;
    }
    // General extends failed, but 128-bit vectors may be able to use MOVQ.
    if bits != 128 return SD_NULL;
    // A MOVQ copies the lower 64-bits and zero-extends the upper 64-bits.
    can := SD_NULL;
    all_hi_zero := true;
    for i: num_elements / 2..num_elements - 1 if !zb(i) { all_hi_zero = false; break; }
    if all_hi_zero {
        if xl_is_sequential_or_undef_in_range(mask, 0, num_elements / 2, 0) can = v1;
        else if xl_is_sequential_or_undef_in_range(mask, 0, num_elements / 2, num_elements) can = v2;
    }
    if !sd_is_null(can) {
        v := xl_bitcast(dag, .v2i64, can);
        v = sd_get_node(dag, X86ISD.VZEXT_MOVL, .v2i64, v);
        return xl_bitcast(dag, vt, v);
    }
    // No viable ext lowering found.
    return SD_NULL;
}

// isSingleSHUFPSMask: the low and the high half each need a single input
xl_is_single_shufps_mask :: (mask: [] s32) -> bool {
    if mask[0] >= 0 && mask[1] >= 0 && (mask[0] < 4) != (mask[1] < 4) return false;
    if mask[2] >= 0 && mask[3] >= 0 && (mask[2] < 4) != (mask[3] < 4) return false;
    return true;
}

// lowerShuffleAsPermuteAndUnpack: permute each input so a single UNPCKL/UNPCKH (at the widest element size that
// fits) produces the mask, or unpack first and permute the result (128-bit integer dual-input shuffles)
xl_lower_shuffle_as_permute_and_unpack :: (dag: *Sel_Dag, vt: MVT, v1: SDValue, v2: SDValue, mask: [] s32) -> SDValue {
    size := cast(s32) mask.count;
    // This routine only supports 128-bit integer dual input vectors.
    if mvt_is_floating_point(vt) || mvt_size_in_bits(vt) != 128 || sd_is_undef(dag, v2) return SD_NULL;
    num_lo := 0; num_hi := 0;
    for m: mask { if m >= 0 && m % size < size / 2 num_lo += 1; if m % size >= size / 2 num_hi += 1; }
    unpack_lo := num_lo >= num_hi;
    try_unpack :: (scalar_size: s32, scale: s32) -> SDValue #expand {
        v1_mask := NewArray(`size, s32,, allocator = temp); v2_mask := NewArray(`size, s32,, allocator = temp);
        for * v1_mask it.* = -1;
        for * v2_mask it.* = -1;
        for m, i: `mask {
            if m < 0 continue;
            // Each element of the unpack contains Scale elements from this mask.
            unpack_idx := cast(s32) i / scale;
            // We only handle the case where V1 feeds the first slots of the unpack.
            if (unpack_idx % 2 == 0) != (m < `size) return SD_NULL;
            vm := ifx unpack_idx % 2 == 0 then v1_mask else v2_mask;
            vm[(unpack_idx / 2) * scale + cast(s32) i % scale + (ifx `unpack_lo then 0 else `size / 2)] = m % `size;
        }
        // If we will have to shuffle both inputs to use the unpack, check whether we can just unpack first and
        // shuffle the result. If so, skip this unpack.
        if (`num_lo == 0 || `num_hi == 0) && !xl_is_noop_shuffle_mask(v1_mask) && !xl_is_noop_shuffle_mask(v2_mask) return SD_NULL;
        // Shuffle the inputs into place.
        a := sd_get_vector_shuffle(`dag, `vt, `v1, sd_get_undef(`dag, `vt), v1_mask);
        b := sd_get_vector_shuffle(`dag, `vt, `v2, sd_get_undef(`dag, `vt), v2_mask);
        // Cast the inputs to the type we will use to unpack them.
        unpack_vt := mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) scalar_size), cast(u32) (`size / scale));
        a = xl_bitcast(`dag, unpack_vt, a); b = xl_bitcast(`dag, unpack_vt, b);
        o: u32 = ifx `unpack_lo then cast(u32) X86ISD.UNPCKL else X86ISD.UNPCKH;
        return xl_bitcast(`dag, `vt, sd_get_node(`dag, o, unpack_vt, a, b));
    }
    // We try each unpack from the largest to the smallest to try and find one that fits this mask.
    orig_scalar := cast(s32) mvt_size_in_bits(mvt_vector_element_type(vt));
    scalar_size: s32 = 64;
    while scalar_size >= orig_scalar {
        r := try_unpack(scalar_size, scalar_size / orig_scalar);
        if !sd_is_null(r) return r;
        scalar_size /= 2;
    }
    // If we're shuffling with a zero vector then we're better off not doing VECTOR_SHUFFLE(UNPCK()) as we lose track
    // of those zero elements.
    if xl_is_build_vector_all_zeros(dag, v1) || xl_is_build_vector_all_zeros(dag, v2) return SD_NULL;
    // If none of the unpack-rooted lowerings worked (or were profitable) try an initial unpack.
    if num_lo == 0 || num_hi == 0 {
        half_offset := ifx num_lo == 0 then size / 2 else 0;
        perm := NewArray(size, s32,, allocator = temp);
        for * perm it.* = -1;
        for m, i: mask {
            if m < 0 continue;
            perm[i] = 2 * ((m % size) - half_offset) + (ifx m < size then cast(s32) 0 else 1);
        }
        o: u32 = ifx num_lo == 0 then cast(u32) X86ISD.UNPCKH else X86ISD.UNPCKL;
        return sd_get_vector_shuffle(dag, vt, sd_get_node(dag, o, vt, v1, v2), sd_get_undef(dag, vt), perm);
    }
    return SD_NULL;
}
