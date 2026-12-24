// X86 vector truncation with PACKSS / PACKUS. Ports from llvm/lib/Target/X86/X86ISelLowering.cpp:
// X86TargetLowering::LowerTRUNCATE's type-legalizer branch (reached through DAGTypeLegalizer::CustomLowerNode when
// TRUNCATE is Custom for the illegal operand type), LowerTruncateVecPackWithSignBits, LowerTruncateVecPack,
// matchTruncateWithPACK, truncateVectorWithPACK / PACKUS / PACKSS and the helpers collectConcatOps,
// isUpperSubvectorUndef, isFreeToSplitVector, splitVector, extractSubVector, widenSubVector (undef form).
// Not ported: the AVX-512 forms; computeKnownBits is scalar-only here, so matchTruncateWithPACK's known-zero test
// (PACKUS for inputs with leading zero bits) never fires on a vector and those inputs take the PACKSS or
// LowerTruncateVecPack route (same values, possibly different instructions than llc).

// collectConcatOps: the subvectors V is made of, if it is a concatenation (CONCAT_VECTORS, INSERT_SUBVECTOR of
// halves, EXTRACT_SUBVECTOR of a concatenation)
xl_collect_concat_ops :: (dag: *Sel_Dag, v: SDValue, ops: *[..] SDValue) -> bool {
    assert(ops.count == 0, "Expected an empty ops vector");
    n := v.node;
    opc := sd_opc(dag, n);
    if opc == ISD.CONCAT_VECTORS {
        for i: 0..cast(s64) sd_nops(dag, n) - 1 array_add(ops, sd_op(dag, n, cast(u32) i));
        return true;
    }
    if opc == ISD.INSERT_SUBVECTOR {
        src := sd_op(dag, n, 0);
        sub := sd_op(dag, n, 1);
        idx := dag.n_aux[sd_op(dag, n, 2).node];
        vt := sd_vt(dag, src);
        sub_vt := sd_vt(dag, sub);
        if mvt_size_in_bits(vt) == mvt_size_in_bits(sub_vt) * 2 {
            // insert_subvector(undef, x, lo)
            if idx == 0 && sd_is_undef(dag, src) {
                array_add(ops, sub);
                array_add(ops, sd_get_undef(dag, sub_vt));
                return true;
            }
            if idx == cast(u64) (mvt_vector_num_elements(vt) / 2) {
                // insert_subvector(insert_subvector(undef, x, lo), y, hi)
                if sd_opc(dag, src.node) == ISD.INSERT_SUBVECTOR && sd_vt(dag, sd_op(dag, src.node, 1)) == sub_vt &&
                   sd_is_null_constant(dag, sd_op(dag, src.node, 2)) {
                    // Attempt to recurse into inner (matching) concats.
                    lo := sd_op(dag, src.node, 1);
                    hi := sub;
                    lo_ops: [..] SDValue; lo_ops.allocator = temp;
                    hi_ops: [..] SDValue; hi_ops.allocator = temp;
                    if xl_collect_concat_ops(dag, lo, *lo_ops) && xl_collect_concat_ops(dag, hi, *hi_ops) && lo_ops.count == hi_ops.count {
                        for lo_ops array_add(ops, it);
                        for hi_ops array_add(ops, it);
                        return true;
                    }
                    array_add(ops, lo);
                    array_add(ops, hi);
                    return true;
                }
                // insert_subvector(x, extract_subvector(x, lo), hi)
                if sd_opc(dag, sub.node) == ISD.EXTRACT_SUBVECTOR && sd_op(dag, sub.node, 0) == src && sd_is_null_constant(dag, sd_op(dag, sub.node, 1)) {
                    array_add(ops, sub);
                    array_add(ops, sub);
                    return true;
                }
                // insert_subvector(undef, x, hi)
                if sd_is_undef(dag, src) {
                    array_add(ops, sd_get_undef(dag, sub_vt));
                    array_add(ops, sub);
                    return true;
                }
            }
        }
    }
    if opc == ISD.EXTRACT_SUBVECTOR {
        vt := sd_node_vt(dag, n, 0);
        src := sd_op(dag, n, 0);
        idx := dag.n_aux[sd_op(dag, n, 1).node];
        // Collect all the subvectors from the source vector and slice off the extraction.
        src_ops: [..] SDValue; src_ops.allocator = temp;
        if xl_collect_concat_ops(dag, src, *src_ops) {
            s0 := sd_vt(dag, src_ops[0]);
            s0_bits := mvt_size_in_bits(s0);
            s0_n := cast(u64) mvt_vector_num_elements(s0);
            if mvt_size_in_bits(vt) > s0_bits && (mvt_size_in_bits(vt) % s0_bits) == 0 && (idx % s0_n) == 0 {
                sub_idx := cast(s64) (idx / s0_n);
                num_subs := cast(s64) (mvt_size_in_bits(vt) / s0_bits);
                for k: sub_idx..sub_idx + num_subs - 1 array_add(ops, src_ops[k]);
                return true;
            }
        }
    }
    assert(ops.count == 0, "Expected an empty ops vector");
    return false;
}

// isUpperSubvectorUndef: if V splits into subvectors whose upper half is all undef, the lower half (else SD_NULL)
xl_is_upper_subvector_undef :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
    sub_ops: [..] SDValue; sub_ops.allocator = temp;
    if !xl_collect_concat_ops(dag, v, *sub_ops) return SD_NULL;
    num := sub_ops.count;
    half := num / 2;
    assert((num % 2) == 0, "Unexpected number of subvectors");
    for k: half..num - 1 if !sd_is_undef(dag, sub_ops[k]) return SD_NULL;
    half_vt := xl_half_vt(sd_vt(dag, v));
    return sd_get_concat_vectors(dag, half_vt, array_view(sub_ops, 0, half));
}

// isFreeToSplitVector: all the constituent subvectors are accessible without extract ops
xl_is_free_to_split_vector :: (dag: *Sel_Dag, v: SDValue) -> bool {
    ops: [..] SDValue; ops.allocator = temp;
    return xl_collect_concat_ops(dag, v, *ops);
}

// extractSubVector(Vec, IdxVal, DAG, dl, vectorWidth)
xl_x86_extract_sub_vector :: (dag: *Sel_Dag, vec: SDValue, idx_in: u64, vector_width: u32) -> SDValue {
    vt := sd_vt(dag, vec);
    el_vt := mvt_vector_element_type(vt);
    result_n := (mvt_vector_num_elements(vt) * vector_width) / cast(u32) mvt_size_in_bits(vt);
    result_vt := mvt_get_vector_vt(el_vt, result_n);
    assert(mvt_size_in_bits(result_vt) == vector_width, "Illegal subvector extraction");
    // Extract the relevant vectorWidth bits. Generate an EXTRACT_SUBVECTOR
    elems_per_chunk := cast(u64) (vector_width / cast(u32) mvt_size_in_bits(el_vt));
    assert((elems_per_chunk & (elems_per_chunk - 1)) == 0, "Elements per chunk not power of 2");
    // This is the index of the first element of the vectorWidth-bit chunk we want.
    idx := idx_in & ~(elems_per_chunk - 1);
    // If the input is a buildvector just emit a smaller one.
    if sd_opc(dag, vec.node) == ISD.BUILD_VECTOR {
        ops := sd_node_ops(dag, vec.node);
        return sd_get_build_vector(dag, result_vt, array_view(ops, cast(s64) idx, cast(s64) elems_per_chunk));
    }
    // Check if we're extracting the upper undef of a widening pattern.
    if sd_opc(dag, vec.node) == ISD.INSERT_SUBVECTOR && sd_is_undef(dag, sd_op(dag, vec.node, 0)) &&
       cast(u64) mvt_vector_num_elements(sd_vt(dag, sd_op(dag, vec.node, 1))) <= idx &&
       sd_is_null_constant(dag, sd_op(dag, vec.node, 2))
        return sd_get_undef(dag, result_vt);
    return sd_get_extract_subvector(dag, result_vt, vec, idx);
}

// splitVector(Op, DAG, dl)
xl_x86_split_vector :: (dag: *Sel_Dag, op: SDValue) -> SDValue, SDValue {
    vt := sd_vt(dag, op);
    num_elems := cast(u64) mvt_vector_num_elements(vt);
    size_in_bits := cast(u32) mvt_size_in_bits(vt);
    assert((num_elems % 2) == 0 && (size_in_bits % 2) == 0, "Can't split odd sized vector");
    sub_ops: [..] SDValue; sub_ops.allocator = temp;
    if xl_collect_concat_ops(dag, op, *sub_ops) {
        assert((sub_ops.count % 2) == 0, "Can't split odd sized vector concat");
        half_ops := sub_ops.count / 2;
        half_vt := xl_half_vt(vt);
        lo := sd_get_concat_vectors(dag, half_vt, array_view(sub_ops, 0, half_ops));
        hi := sd_get_concat_vectors(dag, half_vt, array_view(sub_ops, half_ops, half_ops));
        return lo, hi;
    }
    // If this is a splat value (with no-undefs) then use the lower subvector, which should be a free extraction.
    lo := xl_x86_extract_sub_vector(dag, op, 0, size_in_bits / 2);
    if xl_is_splat_value(dag, op, false) return lo, lo;
    hi := xl_x86_extract_sub_vector(dag, op, num_elems / 2, size_in_bits / 2);
    return lo, hi;
}

// widenSubVector(Vec, ZeroNewElements = false, ..., WideSizeInBits): insert into an undef vector of that size
xl_widen_sub_vector_undef :: (dag: *Sel_Dag, vec: SDValue, wide_size_in_bits: u32) -> SDValue {
    vec_vt := sd_vt(dag, vec);
    svt := mvt_vector_element_type(vec_vt);
    wide_n := wide_size_in_bits / cast(u32) mvt_size_in_bits(svt);
    vt := mvt_get_vector_vt(svt, wide_n);
    v := vec;
    // If the upper 128-bits of a build vector are already undef/zero, then try to widen from the lower 128-bits.
    if sd_opc(dag, v.node) == ISD.BUILD_VECTOR && mvt_size_in_bits(vec_vt) == 256 {
        nsrc := cast(s64) sd_nops(dag, v.node);
        all_undef := true;
        for k: nsrc / 2..nsrc - 1 if !sd_is_undef(dag, sd_op(dag, v.node, cast(u32) k)) all_undef = false;
        if all_undef v = xl_x86_extract_sub_vector(dag, v, 0, 128);
    }
    if sd_vt(dag, v) == vt return v;   // (getInsertSubvector of a whole vector into undef folds to the vector)
    return sd_get_insert_subvector(dag, sd_get_undef(dag, vt), v, 0);
}

// truncateVectorWithPACK: truncate a power-of-2 vector with PACKSS / PACKUS, recursively
xl_truncate_vector_with_pack :: (dag: *Sel_Dag, st: *X86_Lowering, opcode: u32, dst_vt: MVT, in_in: SDValue) -> SDValue {
    assert(opcode == X86ISD.PACKSS || opcode == X86ISD.PACKUS, "Unexpected PACK opcode");
    assert(mvt_is_vector(dst_vt), "VT not a vector?");
    // Requires SSE2 for PACKSS (SSE41 PACKUSDW is handled below).
    if !st_hasSSE2(st) return SD_NULL;
    in := in_in;
    src_vt := sd_vt(dag, in);
    // No truncation required, we might get here due to recursive calls.
    if src_vt == dst_vt return in;
    num_elems := mvt_vector_num_elements(src_vt);
    if num_elems < 2 || (num_elems & (num_elems - 1)) != 0 return SD_NULL;
    dst_size := cast(u32) mvt_size_in_bits(dst_vt);
    src_size := cast(u32) mvt_size_in_bits(src_vt);
    assert(mvt_vector_num_elements(dst_vt) == num_elems, "Illegal truncation");
    assert(src_size > dst_size, "Illegal truncation");
    src_ebits := cast(u32) mvt_size_in_bits(mvt_vector_element_type(src_vt));
    packed_svt := mvt_get_integer_vt(src_ebits / 2);
    packed_vt := mvt_get_vector_vt(packed_svt, num_elems);
    // Pack to the largest type possible: vXi64/vXi32 -> PACK*SDW and vXi16 -> PACK*SWB.
    in_svt := MVT.i16; out_svt := MVT.i8;
    if src_ebits > 16 && (opcode == X86ISD.PACKSS || st_hasSSE41(st)) { in_svt = .i32; out_svt = .i16; }
    // Sub-128-bit truncation - widen to 128-bit src and pack in the lower half. On pre-AVX512, pack the src in
    // both halves to help value tracking.
    if src_size <= 128 {
        in_vt := mvt_get_vector_vt(in_svt, 128 / cast(u32) mvt_size_in_bits(in_svt));
        out_vt := mvt_get_vector_vt(out_svt, 128 / cast(u32) mvt_size_in_bits(out_svt));
        in = xl_widen_sub_vector_undef(dag, in, 128);
        lhs := xl_bitcast(dag, in_vt, in);
        rhs := ifx st_hasAVX512(st) then sd_get_undef(dag, in_vt) else lhs;
        res := sd_get_node(dag, opcode, out_vt, lhs, rhs);
        res = xl_x86_extract_sub_vector(dag, res, 0, src_size / 2);
        res = xl_bitcast(dag, packed_vt, res);
        return xl_truncate_vector_with_pack(dag, st, opcode, dst_vt, res);
    }
    // Split lower/upper subvectors.
    lo, hi := xl_x86_split_vector(dag, in);
    // If Hi is undef, then don't bother packing it and widen the result instead.
    if sd_is_undef(dag, hi) {
        dst_half_vt := xl_half_vt(dst_vt);
        r := xl_truncate_vector_with_pack(dag, st, opcode, dst_half_vt, lo);
        if !sd_is_null(r) return xl_widen_sub_vector_undef(dag, r, dst_size);
    }
    sub_size := src_size / 2;
    in_vt := mvt_get_vector_vt(in_svt, sub_size / cast(u32) mvt_size_in_bits(in_svt));
    out_vt := mvt_get_vector_vt(out_svt, sub_size / cast(u32) mvt_size_in_bits(out_svt));
    // 256bit -> 128bit truncate - PACK lower/upper 128-bit subvectors.
    if src_size == 256 && dst_size == 128 {
        l := xl_bitcast(dag, in_vt, lo);
        h := xl_bitcast(dag, in_vt, hi);
        res := sd_get_node(dag, opcode, out_vt, l, h);
        return xl_bitcast(dag, dst_vt, res);
    }
    // AVX2: 512bit -> 256bit truncate - PACK lower/upper 256-bit subvectors. AVX2: 512bit -> 128bit truncate -
    // PACK(PACK, PACK).
    if src_size == 512 && st_hasAVX2(st) {
        l := xl_bitcast(dag, in_vt, lo);
        h := xl_bitcast(dag, in_vt, hi);
        res := sd_get_node(dag, opcode, out_vt, l, h);
        // 256-bit PACK(ARG0, ARG1) leaves us with ((LO0,LO1),(HI0,HI1)), so we need to shuffle to get
        // ((LO0,HI0),(LO1,HI1)). Scale shuffle mask to avoid bitcasts and help ComputeNumSignBits.
        scale := 64 / cast(s32) mvt_size_in_bits(out_svt);
        base := s32.[0, 2, 1, 3];
        mask: [..] s32; mask.allocator = temp;
        for m: base for k: 0..scale - 1 array_add(*mask, m * scale + k);   // narrowShuffleMaskElts
        res = sd_get_vector_shuffle(dag, out_vt, res, res, mask);
        if dst_size == 256 return xl_bitcast(dag, dst_vt, res);
        // If 512bit -> 128bit truncate another stage.
        res = xl_bitcast(dag, packed_vt, res);
        return xl_truncate_vector_with_pack(dag, st, opcode, dst_vt, res);
    }
    // Recursively pack lower/upper subvectors, concat result and pack again.
    assert(src_size >= 256, "Expected 256-bit vector or greater");
    if mvt_size_in_bits(packed_vt) == 128 {
        // Avoid CONCAT_VECTORS on sub-128bit nodes as these can fail after type legalization.
        res := xl_truncate_vector_with_pack(dag, st, opcode, packed_vt, in);
        return xl_truncate_vector_with_pack(dag, st, opcode, dst_vt, res);
    }
    half_packed_vt := mvt_get_vector_vt(packed_svt, num_elems / 2);
    l := xl_truncate_vector_with_pack(dag, st, opcode, half_packed_vt, lo);
    h := xl_truncate_vector_with_pack(dag, st, opcode, half_packed_vt, hi);
    res := sd_get_concat_vectors(dag, packed_vt, .[l, h]);
    return xl_truncate_vector_with_pack(dag, st, opcode, dst_vt, res);
}
// truncateVectorWithPACKUS: zero_extend_inreg (AND mask) then PACKUS
xl_truncate_vector_with_packus :: (dag: *Sel_Dag, st: *X86_Lowering, dst_vt: MVT, in: SDValue) -> SDValue {
    masked := xl_get_zero_extend_in_reg(dag, in, mvt_vector_element_type(dst_vt));
    return xl_truncate_vector_with_pack(dag, st, X86ISD.PACKUS, dst_vt, masked);
}
// truncateVectorWithPACKSS: sign_extend_inreg then PACKSS
xl_truncate_vector_with_packss :: (dag: *Sel_Dag, st: *X86_Lowering, dst_vt: MVT, in: SDValue) -> SDValue {
    src_vt := sd_vt(dag, in);
    ext := sd_get_node(dag, ISD.SIGN_EXTEND_INREG, src_vt, in, sd_get_value_type(dag, dst_vt));
    return xl_truncate_vector_with_pack(dag, st, X86ISD.PACKSS, dst_vt, ext);
}

// matchTruncateWithPACK: the PACK opcode (PACKSS / PACKUS) that truncates In to DstVT without changing the values,
// with the source to pack (In), or SD_NULL
xl_match_truncate_with_pack :: (dag: *Sel_Dag, st: *X86_Lowering, pack_opcode: *u32, dst_vt: MVT, in: SDValue, flags: u32) -> SDValue {
    // Requires SSE2.
    if !st_hasSSE2(st) return SD_NULL;
    src_vt := sd_vt(dag, in);
    dst_svt := mvt_vector_element_type(dst_vt);
    src_svt := mvt_vector_element_type(src_vt);
    num_dst_bits := cast(u32) mvt_size_in_bits(dst_svt);
    num_src_bits := cast(u32) mvt_size_in_bits(src_svt);
    // Check we have a truncation suited for PACKSS/PACKUS.
    if !((src_svt == .i16 || src_svt == .i32 || src_svt == .i64) && (dst_svt == .i8 || dst_svt == .i16 || dst_svt == .i32))
        return SD_NULL;
    assert(num_src_bits > num_dst_bits, "Bad truncation");
    num_stages := cast(u32) xl_log2(cast(s64) (num_src_bits / num_dst_bits));
    // Truncation from 128-bit to vXi32 can be better handled with PSHUFD. Truncation to sub-64-bit vXi16 can be
    // better handled with PSHUFD/PSHUFLW. Truncation from v2i64 to v2i8 can be better handled with PSHUFB.
    if (dst_svt == .i32 && mvt_size_in_bits(src_vt) <= 128) || (dst_svt == .i16 && mvt_size_in_bits(src_vt) <= 64 * num_stages) ||
       (dst_vt == .v2i8 && src_vt == .v2i64 && st_hasSSSE3(st))
        return SD_NULL;
    // Prefer to lower v4i64 -> v4i32 as a shuffle unless we can cheaply split this for packing.
    if src_vt == .v4i64 && dst_vt == .v4i32 && !xl_is_free_to_split_vector(dag, in) &&
       (!st_hasAVX(st) || sd_compute_num_sign_bits(dag, in) != 64)
        return SD_NULL;
    // Don't truncate AVX512 targets as multiple PACK nodes stages.
    if st_hasAVX512(st) && num_stages > 1 return SD_NULL;
    num_packed_sign_bits := min(num_dst_bits, 16);
    num_packed_zero_bits := ifx st_hasSSE41(st) then num_packed_sign_bits else 8;
    // Truncate with PACKUS if we are truncating a vector with leading zero bits that extend all the way to the
    // packed/truncated value. e.g. Masks, zext_in_reg, etc. Pre-SSE41 we can only use PACKUSWB.
    // (computeKnownBits is scalar-only here: a vector's known leading zeros count as 0)
    known := sd_compute_known_bits(dag, in);
    min_lz: u32 = ifx known.bits != 0 then kb_count_min_leading_zeros(known) else 0;
    if ((flags & SDF_NUW) && num_dst_bits <= num_packed_zero_bits) || (num_src_bits - num_packed_zero_bits) <= min_lz {
        pack_opcode.* = X86ISD.PACKUS;
        return in;
    }
    // Truncate with PACKSS if we are truncating a vector with sign-bits that extend all the way to the
    // packed/truncated value. e.g. Comparison result, sext_in_reg, etc.
    num_sign_bits := sd_compute_num_sign_bits(dag, in);
    // Don't use PACKSS for vXi64 -> vXi32 truncations unless we're dealing with a sign splat (or AVX512 VPSRAQ
    // support).
    if dst_svt == .i32 && num_sign_bits != num_src_bits && !st_hasAVX512(st) return SD_NULL;
    min_sign_bits := num_src_bits - num_packed_sign_bits;
    if ((flags & SDF_NSW) && dst_svt != .i32) || min_sign_bits < num_sign_bits {
        pack_opcode.* = X86ISD.PACKSS;
        return in;
    }
    // Truncate with PACKUS/PACKSS of masked/sign-extended (and shifted) inputs is left to LowerTruncateVecPack.
    return SD_NULL;
}

// LowerTruncateVecPackWithSignBits
xl_lower_truncate_vec_pack_with_sign_bits :: (dag: *Sel_Dag, st: *X86_Lowering, dst_vt: MVT, in: SDValue, flags: u32 = 0) -> SDValue {
    src_vt := sd_vt(dag, in);
    dst_svt := mvt_vector_element_type(dst_vt);
    src_svt := mvt_vector_element_type(src_vt);
    if !((src_svt == .i16 || src_svt == .i32 || src_svt == .i64) && (dst_svt == .i8 || dst_svt == .i16 || dst_svt == .i32))
        return SD_NULL;
    // If the upper half of the source is undef, then attempt to split and only truncate the lower half.
    if mvt_size_in_bits(dst_vt) >= 128 {
        lo := xl_is_upper_subvector_undef(dag, in);
        if !sd_is_null(lo) {
            dst_half_vt := xl_half_vt(dst_vt);
            r := xl_lower_truncate_vec_pack_with_sign_bits(dag, st, dst_half_vt, lo);
            if !sd_is_null(r) return xl_widen_sub_vector_undef(dag, r, cast(u32) mvt_size_in_bits(dst_vt));
        }
    }
    pack_opcode: u32;
    src := xl_match_truncate_with_pack(dag, st, *pack_opcode, dst_vt, in, flags);
    if !sd_is_null(src) return xl_truncate_vector_with_pack(dag, st, pack_opcode, dst_vt, src);
    return SD_NULL;
}

// LowerTruncateVecPack: lowers a vector truncation from vXi32/vXi64 to vXi8/vXi16 into PACKUS/PACKSS operations
xl_lower_truncate_vec_pack :: (dag: *Sel_Dag, st: *X86_Lowering, dst_vt: MVT, in: SDValue) -> SDValue {
    src_vt := sd_vt(dag, in);
    dst_svt := mvt_vector_element_type(dst_vt);
    src_svt := mvt_vector_element_type(src_vt);
    num_elems := mvt_vector_num_elements(dst_vt);
    if !((src_svt == .i16 || src_svt == .i32 || src_svt == .i64) && (dst_svt == .i8 || dst_svt == .i16) &&
         (num_elems & (num_elems - 1)) == 0 && num_elems >= 8)
        return SD_NULL;
    // SSSE3's pshufb results in less instructions in the cases below.
    if st_hasSSSE3(st) && num_elems == 8 {
        if src_svt == .i16 return SD_NULL;
        if src_svt == .i32 && (dst_svt == .i8 || !st_hasSSE41(st)) return SD_NULL;
    }
    // If the upper half of the source is undef, then attempt to split and only truncate the lower half.
    if mvt_size_in_bits(dst_vt) >= 128 {
        lo := xl_is_upper_subvector_undef(dag, in);
        if !sd_is_null(lo) {
            dst_half_vt := xl_half_vt(dst_vt);
            r := xl_lower_truncate_vec_pack(dag, st, dst_half_vt, lo);
            if !sd_is_null(r) return xl_widen_sub_vector_undef(dag, r, cast(u32) mvt_size_in_bits(dst_vt));
        }
    }
    // SSE2 provides PACKUS for only 2 x v8i16 -> v16i8 and SSE4.1 provides PACKUS for 2 x v4i32 -> v8i16. For
    // SSSE3 and below, we need to use PACKSS to truncate 2 x v4i32 to v8i16.
    if st_hasSSE41(st) || dst_svt == .i8 return xl_truncate_vector_with_packus(dag, st, dst_vt, in);
    if src_svt == .i16 || src_svt == .i32 return xl_truncate_vector_with_packss(dag, st, dst_vt, in);
    // Special case vXi64 -> vXi16, shuffle to vXi32 and then use PACKSS.
    if dst_svt == .i16 && src_svt == .i64 {
        trunc_vt := mvt_get_vector_vt(.i32, num_elems);
        trunc := sd_get_node(dag, ISD.TRUNCATE, trunc_vt, in);
        return xl_truncate_vector_with_packss(dag, st, dst_vt, trunc);
    }
    return SD_NULL;
}

// X86TargetLowering::LowerTRUNCATE, the branch for an illegal result or operand type (the type legalizer's
// CustomLowerNode). SD_NULL: let default legalization handle it.
xl_lower_truncate_illegal_types :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    in := sd_op(dag, n, 0);
    in_vt := sd_vt(dag, in);
    assert(mvt_vector_num_elements(vt) == mvt_vector_num_elements(in_vt), "Invalid TRUNCATE operation");
    if (in_vt == .v8i64 || in_vt == .v16i32 || in_vt == .v16i64) && mvt_size_in_bits(vt) == 128 && st_hasAVX512(st)
        xl_fatal("unsupported: AVX-512 vector truncation in the type legalizer");
    // Pre-AVX512 (or prefer-256bit) see if we can make use of PACKSS/PACKUS.
    if !st_hasAVX512(st) || (mvt_size_in_bits(in_vt) == 512 && mvt_size_in_bits(vt) == 256) {
        sign_pack := xl_lower_truncate_vec_pack_with_sign_bits(dag, st, vt, in, dag.n_flags[n]);
        if !sd_is_null(sign_pack) return sign_pack;
    }
    // Pre-AVX512 see if we can make use of PACKSS/PACKUS.
    if !st_hasAVX512(st) return xl_lower_truncate_vec_pack(dag, st, vt, in);
    // Otherwise let default legalization handle it.
    return SD_NULL;
}
