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
