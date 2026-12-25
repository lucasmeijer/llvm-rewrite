// X86 vector lowering for SSE2 128-bit vectors, and LegalizeDAG's generic vector expansions.
// Ports from llvm/lib/Target/X86/X86ISelLowering.cpp: lowerVECTOR_SHUFFLE (undef/zeroable handling, mask widening
// canWidenShuffleElements without zeroable, canonicalizeShuffleMaskWithCommute), lower128BitShuffle for v2f64 /
// v2i64 / v4f32 / v4i32 (lowerV2F64Shuffle, lowerV2I64Shuffle, lowerV4F32Shuffle, lowerV4I32Shuffle with their
// SSE2 paths), lowerShuffleWithUNPCK, lowerShuffleWithSHUFPS, getV4X86ShuffleImm, LowerBUILD_VECTOR (the SSE2
// paths below), LowerEXTRACT_VECTOR_ELT, LowerINSERT_VECTOR_ELT, LowerSCALAR_TO_VECTOR, getZeroVector; and from
// llvm/lib/CodeGen/SelectionDAG/LegalizeDAG.cpp: ExpandBUILD_VECTOR, ExpandINSERT_VECTOR_ELT,
// ExpandInsertToVectorThroughStack, ExpandExtractFromVectorThroughStack, ExpandVectorBuildThroughStack and the
// VECTOR_SHUFFLE / CONCAT_VECTORS / SCALAR_TO_VECTOR expansions.
//
// Not ported (fail loudly): v8i16 / v16i8 shuffles that cannot be widened to 32-bit elements, 256/512-bit vectors
// (AVX), vXi1 mask vectors (AVX-512), SSE4.1+ paths. The optional "better instruction" matchers of the shuffle
// lowering (lowerShuffleAsElementInsertion, shifts, zero-extension, bit masks, broadcasts) are skipped: every
// mask still reaches the general SHUFPS / PSHUFD / SHUFPD fallbacks, which handle all masks of their types.

// DAG.getBitcast
xl_bitcast :: (dag: *Sel_Dag, vt: MVT, v: SDValue) -> SDValue {
    if sd_vt(dag, v) == vt return v;
    return sd_get_node(dag, ISD.BITCAST, vt, v);
}

// X86::isZeroNode: integer 0 or FP +0.0
xl_is_zero_node :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := dag.n_opc[v.node];
    if o == ISD.Constant return sd_const_is_zero(dag, v.node);
    if o == ISD.ConstantFP return xl_cfp_bits_zero(sd_const_fp_value(dag, v.node));
    return false;
}
xl_cfp_bits_zero :: (c: Value_Id) -> bool {
    if vkind(c) == .C_ZERO return true;
    if vkind(c) != .C_FP return false;
    for const_fp_value(c) if it != 0 return false;
    return true;
}

// ISD::isBuildVectorAllZeros (looks through bitcasts; undef elements allowed, not all undef)
xl_is_build_vector_all_zeros :: (dag: *Sel_Dag, v_in: SDValue) -> bool {
    v := v_in;
    while dag.n_opc[v.node] == ISD.BITCAST v = sd_op(dag, v.node, 0);
    if dag.n_opc[v.node] != ISD.BUILD_VECTOR return false;
    any := false;
    for i: 0..sd_nops(dag, v.node) - 1 {
        o := sd_op(dag, v.node, i);
        if sd_is_undef(dag, o) continue;
        if !xl_is_zero_node(dag, o) return false;
        any = true;
    }
    return any;
}

// getZeroVector: a zero BUILD_VECTOR of VT (matched by immAllZerosV -> V_SET0)
xl_get_zero_vector :: (dag: *Sel_Dag, vt: MVT) -> SDValue {
    evt := mvt_vector_element_type(vt);
    if mvt_is_floating_point(vt) {
        et := type_simple(ifx evt == .f32 then Type_Kind.FLOAT else .DOUBLE);
        return sd_get_splat_build_vector(dag, vt, sd_get_constant_fp(dag, const_null_value(et), evt));
    }
    return sd_get_constant(dag, 0, vt);
}

xl_shuffle_imm8 :: (mask: [] s32) -> u64 {
    // getV4X86ShuffleImm
    first := -1;
    for mask if it >= 0 { first = it; break; }
    assert(first >= 0, "All undef shuffle mask");
    all_same := true;
    for mask if it >= 0 && it != first all_same = false;
    f := cast(u64) first;
    if all_same return (f << 6) | (f << 4) | (f << 2) | f;
    imm: u64 = 0;
    imm |= (cast(u64) (ifx mask[0] < 0 then 0 else mask[0])) << 0;
    imm |= (cast(u64) (ifx mask[1] < 0 then 1 else mask[1])) << 2;
    imm |= (cast(u64) (ifx mask[2] < 0 then 2 else mask[2])) << 4;
    imm |= (cast(u64) (ifx mask[3] < 0 then 3 else mask[3])) << 6;
    return imm;
}
xl_imm8 :: (dag: *Sel_Dag, v: u64) -> SDValue { return sd_get_target_constant(dag, cast(s64) v, .i8); }

// isShuffleEquivalent (the plain mask comparison; undef matches anything)
xl_shuffle_equivalent :: (mask: [] s32, expected: [] s32) -> bool {
    if mask.count != expected.count return false;
    for mask if it >= 0 && it != expected[it_index] return false;
    return true;
}

// createUnpackShuffleMask (128-bit lanes, binary)
xl_unpack_mask :: (n: s32, lo: bool) -> [] s32 {
    m := NewArray(n, s32,, allocator = temp);
    half := n / 2;
    for i: 0..n - 1 {
        pos := (i / 2) + (ifx lo then 0 else half);
        m[i] = pos + (ifx (i & 1) != 0 then n else 0);
    }
    return m;
}
xl_commute_mask :: (m: [] s32) {
    n := cast(s32) m.count;
    for * m { if it.* >= n it.* -= n; else if it.* >= 0 it.* += n; }
}

// lowerShuffleWithUNPCK
xl_lower_shuffle_with_unpck :: (dag: *Sel_Dag, vt: MVT, v1: SDValue, v2: SDValue, mask: [] s32) -> SDValue {
    n := cast(s32) mask.count;
    lo := xl_unpack_mask(n, true);
    if xl_shuffle_equivalent(mask, lo) return sd_get_node(dag, X86ISD.UNPCKL, vt, v1, v2);
    hi := xl_unpack_mask(n, false);
    if xl_shuffle_equivalent(mask, hi) return sd_get_node(dag, X86ISD.UNPCKH, vt, v1, v2);
    xl_commute_mask(lo);
    if xl_shuffle_equivalent(mask, lo) return sd_get_node(dag, X86ISD.UNPCKL, vt, v2, v1);
    xl_commute_mask(hi);
    if xl_shuffle_equivalent(mask, hi) return sd_get_node(dag, X86ISD.UNPCKH, vt, v2, v1);
    return SD_NULL;
}

// lowerShuffleWithSHUFPS
xl_lower_shuffle_with_shufps :: (dag: *Sel_Dag, vt: MVT, mask: [] s32, v1_in: SDValue, v2_in: SDValue) -> SDValue {
    v1 := v1_in; v2 := v2_in;
    low_v := v1; high_v := v2;
    new_mask := array_copy(mask,, temp);
    num_v2 := 0; for mask if it >= 4 num_v2 += 1;
    if num_v2 == 1 {
        v2_index := 0; for mask if it >= 4 { v2_index = it_index; break; }
        v2_adj := v2_index ^ 1;
        if mask[v2_adj] < 0 {
            if v2_index < 2 { t := low_v; low_v = high_v; high_v = t; }
            new_mask[v2_index] -= 4;
        } else {
            v1_index := v2_adj;
            blend: [4] s32 = .[mask[v2_index] - 4, 0, mask[v1_index], 0];
            v2 = sd_get_node(dag, X86ISD.SHUFP, vt, v2, v1, xl_imm8(dag, xl_shuffle_imm8(blend)));
            if v2_index < 2 { low_v = v2; high_v = v1; }
            else high_v = v2;
            new_mask[v1_index] = 2;
            new_mask[v2_index] = 0;
        }
    } else if num_v2 == 2 {
        if mask[0] < 4 && mask[1] < 4 {
            new_mask[2] -= 4; new_mask[3] -= 4;
        } else if mask[2] < 4 && mask[3] < 4 {
            new_mask[0] -= 4; new_mask[1] -= 4;
            high_v = v1; low_v = v2;
        } else {
            blend: [4] s32 = .[ifx mask[0] < 4 then mask[0] else mask[1],
                               ifx mask[2] < 4 then mask[2] else mask[3],
                               (ifx mask[0] >= 4 then mask[0] else mask[1]) - 4,
                               (ifx mask[2] >= 4 then mask[2] else mask[3]) - 4];
            v1 = sd_get_node(dag, X86ISD.SHUFP, vt, v1, v2, xl_imm8(dag, xl_shuffle_imm8(blend)));
            low_v = v1; high_v = v1;
            new_mask[0] = ifx mask[0] < 4 then cast(s32) 0 else 2;
            new_mask[1] = ifx mask[0] < 4 then cast(s32) 2 else 0;
            new_mask[2] = ifx mask[2] < 4 then cast(s32) 1 else 3;
            new_mask[3] = ifx mask[2] < 4 then cast(s32) 3 else 1;
        }
    } else if num_v2 == 3 {
        xl_commute_mask(new_mask);
        return xl_lower_shuffle_with_shufps(dag, vt, new_mask, v2, v1);
    }
    return sd_get_node(dag, X86ISD.SHUFP, vt, low_v, high_v, xl_imm8(dag, xl_shuffle_imm8(new_mask)));
}

// canWidenShuffleElements (without the zeroable refinement): pairs (2k, 2k+1) / undef
xl_can_widen_shuffle_elements :: (mask: [] s32) -> bool, [] s32 {
    if mask.count % 2 return false, .[];
    w := NewArray(mask.count / 2, s32,, allocator = temp);
    for i: 0..w.count - 1 {
        a := mask[2 * i]; b := mask[2 * i + 1];
        if a < 0 && b < 0 { w[i] = -1; continue; }
        if a < 0 && b % 2 == 1 { w[i] = b / 2; continue; }
        if b < 0 && a % 2 == 0 { w[i] = a / 2; continue; }
        if a >= 0 && b >= 0 && a % 2 == 0 && b == a + 1 { w[i] = a / 2; continue; }
        return false, .[];
    }
    return true, w;
}

// canonicalizeShuffleMaskWithCommute
xl_should_commute_shuffle :: (mask: [] s32) -> bool {
    n := cast(s32) mask.count;
    nv1 := 0; nv2 := 0;
    for mask { if it < 0 continue; if it < n nv1 += 1; else nv2 += 1; }
    if nv2 > nv1 return true;
    if nv2 == 0 return false;
    if nv1 == nv2 {
        lv1 := 0; lv2 := 0;
        for i: 0..n / 2 - 1 { m := mask[i]; if m >= n lv2 += 1; else if m >= 0 lv1 += 1; }
        if lv2 > lv1 return true;
        if lv2 == lv1 {
            s1 := 0; s2 := 0;
            for mask { if it >= n s2 += it_index; else if it >= 0 s1 += it_index; }
            if s2 < s1 return true;
            if s2 == s1 {
                o1 := 0; o2 := 0;
                for mask { if it >= n o2 += it_index % 2; else if it >= 0 o1 += it_index % 2; }
                if o2 < o1 return true;
            }
        }
    }
    return false;
}

// lowerVECTOR_SHUFFLE
xl_lower_vector_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    orig_mask := sd_shuffle_mask(dag, n);
    v1 := sd_op(dag, n, 0); v2 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    ne := cast(s32) mvt_vector_num_elements(vt);
    if mvt_size_in_bits(vt) != 128 xl_fatal(tprint("unsupported: % shuffle (only 128-bit SSE vectors)", mvt_name(vt)));
    v1u := sd_is_undef(dag, v1); v2u := sd_is_undef(dag, v2);
    if v1u && v2u return sd_get_undef(dag, vt);
    if v1u {
        m := array_copy(orig_mask,, temp); xl_commute_mask(m);
        return sd_get_vector_shuffle(dag, vt, v2, v1, m);
    }
    if v2u {
        any := false; for orig_mask if it >= ne any = true;
        if any {
            m := array_copy(orig_mask,, temp);
            for * m if it.* >= ne it.* = -1;
            return sd_get_vector_shuffle(dag, vt, v1, v2, m);
        }
    }
    // computeZeroableShuffleElements (xl_shuffle_insert.jai)
    known_undef, known_zero := xl_compute_zeroable_shuffle_elements(dag, orig_mask, v1, v2);
    zeroable := known_undef | known_zero;
    if zeroable == xl_db_mask(ne) return xl_get_zero_vector(dag, vt);

    // widen to fewer, wider elements (not beyond 64 bits)
    if mvt_size_in_bits(mvt_vector_element_type(vt)) < 64 {
        ok, wm := xl_can_widen_shuffle_elements(orig_mask);
        if ok {
            ebits := mvt_size_in_bits(mvt_vector_element_type(vt)) * 2;
            nevt := ifx mvt_is_floating_point(vt) then mvt_get_fp_vt(ebits) else mvt_get_integer_vt(ebits);
            nvt := mvt_get_vector_vt(nevt, cast(u32) ne / 2);
            if xl_is_type_legal(st, nvt) {
                return xl_bitcast(dag, vt, sd_get_vector_shuffle(dag, nvt, xl_bitcast(dag, nvt, v1), xl_bitcast(dag, nvt, v2), wm));
            }
        }
    }

    mask := array_copy(orig_mask,, temp);
    if xl_should_commute_shuffle(mask) {
        xl_commute_mask(mask);
        t := v1; v1 = v2; v2 = t;
    }
    if vt == .v8i16 || vt == .v16i8 {
        // lowerV8I16Shuffle / lowerV16I8Shuffle: zero / any extension first (xl_shuffle_insert.jai), then the shift
        // path (lowerShuffleAsShift)
        zx := xl_lower_shuffle_as_zero_or_any_extend(dag, st, vt, v1, v2, mask, zeroable);
        if !sd_is_null(zx) return zx;
        sh := xl_lower_shuffle_as_shift(dag, vt, v1, v2, mask, xl_zeroable_bools(zeroable, mask.count));
        if !sd_is_null(sh) return sh;
        u := xl_lower_shuffle_with_unpck(dag, vt, v1, v2, mask);
        if !sd_is_null(u) return u;
        single := true; for mask if it >= ne single = false;
        if single && vt == .v16i8 {
            d := xl_v16i8_widen_via_duplication(dag, v1, mask);
            if !sd_is_null(d) return d;
        }
        if single && vt == .v8i16 {
            // lowerV8I16GeneralSingleInputShuffle, the case where both halves stay in place: PSHUFLW + PSHUFHW
            in_place := true;
            for m, i: mask if m >= 0 && (m < 4) != (i < 4) in_place = false;
            if in_place {
                r := v1;
                lo: [4] s32; hi: [4] s32;
                lo_id := true; hi_id := true;
                for i: 0..3 {
                    lo[i] = mask[i]; hi[i] = ifx mask[i + 4] < 0 then -1 else mask[i + 4] - 4;
                    if lo[i] >= 0 && lo[i] != i lo_id = false;
                    if hi[i] >= 0 && hi[i] != i hi_id = false;
                }
                if !lo_id r = sd_get_node(dag, X86ISD.PSHUFLW, .v8i16, r, xl_imm8(dag, xl_shuffle_imm8(lo)));
                if !hi_id r = sd_get_node(dag, X86ISD.PSHUFHW, .v8i16, r, xl_imm8(dag, xl_shuffle_imm8(hi)));
                return r;
            }
        }
    }
    if vt == {
      case .v2f64; return xl_lower_v2f64_shuffle(dag, st, mask, v1, v2, zeroable);
      case .v2i64; return xl_lower_v2i64_shuffle(dag, st, mask, v1, v2, zeroable);
      case .v4f32; return xl_lower_v4f32_shuffle(dag, st, mask, v1, v2, zeroable);
      case .v4i32; return xl_lower_v4i32_shuffle(dag, st, mask, v1, v2, zeroable);
    }
    if vt == .v8i16 return xl_lower_v8i16_shuffle_rest(dag, v1, v2, mask);   // xl_vector_i8i16.jai
    if vt == .v16i8 return xl_lower_v16i8_shuffle_rest(dag, v1, v2, mask);
    xl_fatal(tprint("unsupported: % shuffle with mask %", mvt_name(vt), mask));
    return SD_NULL;
}

xl_zeroable_bools :: (zeroable: u64, n: s64) -> [] bool {
    z := NewArray(n, bool,, allocator = temp);
    for i: 0..n - 1 z[i] = (zeroable & ((cast(u64) 1) << cast(u64) i)) != 0;
    return z;
}

xl_lower_v2f64_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask: [] s32, v1: SDValue, v2: SDValue, zeroable: u64) -> SDValue {
    if st_hasAVX(st) xl_fatal("unsupported: AVX shuffle lowering");
    if sd_is_undef(dag, v2) {
        imm: u64 = (ifx mask[0] == 1 then cast(u64) 1 else 0) | ((ifx mask[1] == 1 then cast(u64) 1 else 0) << 1);
        a := ifx mask[0] < 0 then sd_get_undef(dag, .v2f64) else v1;
        b := ifx mask[1] < 0 then sd_get_undef(dag, .v2f64) else v1;
        return sd_get_node(dag, X86ISD.SHUFP, .v2f64, a, b, xl_imm8(dag, imm));
    }
    assert(mask[0] >= 0 && mask[0] < 2 && mask[1] >= 2);
    // If we have a single input from V2 insert that into V1 if we can do so cheaply.
    ins := xl_lower_shuffle_as_element_insertion(dag, st, .v2f64, v1, v2, mask, zeroable);
    if !sd_is_null(ins) return ins;
    // Try inverting the insertion since for v2 masks it is easy to do and we can't reliably sort the mask one way
    // or the other.
    inverse: [2] s32 = .[ifx mask[0] < 0 then -1 else mask[0] ^ 2, ifx mask[1] < 0 then -1 else mask[1] ^ 2];
    ins = xl_lower_shuffle_as_element_insertion(dag, st, .v2f64, v2, v1, inverse, zeroable);
    if !sd_is_null(ins) return ins;
    // Try to use one of the special instruction patterns to handle two common blend patterns if a zero-blend
    // above didn't work.
    if xl_shuffle_equivalent(mask, s32.[0, 3]) || xl_shuffle_equivalent(mask, s32.[1, 3]) {
        v1s := xl_get_scalar_value_for_vector_element(dag, v1, mask[0]);
        // We can either use a special instruction to load over the low double or to move just the low double.
        if !sd_is_null(v1s) return sd_get_node(dag, X86ISD.MOVSD, .v2f64, v2, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v2f64, v1s));
    }
    u := xl_lower_shuffle_with_unpck(dag, .v2f64, v1, v2, mask);
    if !sd_is_null(u) return u;
    imm: u64 = (ifx mask[0] == 1 then cast(u64) 1 else 0) | ((ifx mask[1] - 2 == 1 then cast(u64) 1 else 0) << 1);
    return sd_get_node(dag, X86ISD.SHUFP, .v2f64, v1, v2, xl_imm8(dag, imm));
}

xl_lower_v2i64_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask: [] s32, v1: SDValue, v2: SDValue, zeroable: u64) -> SDValue {
    if st_hasAVX(st) xl_fatal("unsupported: AVX shuffle lowering");
    if sd_is_undef(dag, v2) {
        w: [4] s32 = .[ifx mask[0] < 0 then -1 else mask[0] * 2, ifx mask[0] < 0 then -1 else mask[0] * 2 + 1,
                       ifx mask[1] < 0 then -1 else mask[1] * 2, ifx mask[1] < 0 then -1 else mask[1] * 2 + 1];
        p := sd_get_node(dag, X86ISD.PSHUFD, .v4i32, xl_bitcast(dag, .v4i32, v1), xl_imm8(dag, xl_shuffle_imm8(w)));
        return xl_bitcast(dag, .v2i64, p);
    }
    // Try to use shift instructions.
    sh := xl_lower_shuffle_as_shift(dag, .v2i64, v1, v2, mask, xl_zeroable_bools(zeroable, mask.count));
    if !sd_is_null(sh) return sh;
    // When loading a scalar and then shuffling it into a vector we can often do the insertion cheaply.
    ins := xl_lower_shuffle_as_element_insertion(dag, st, .v2i64, v1, v2, mask, zeroable);
    if !sd_is_null(ins) return ins;
    // Try inverting the insertion since for v2 masks it is easy to do and we can't reliably sort the mask one way
    // or the other.
    inverse: [2] s32 = .[mask[0] ^ 2, mask[1] ^ 2];
    ins = xl_lower_shuffle_as_element_insertion(dag, st, .v2i64, v2, v1, inverse, zeroable);
    if !sd_is_null(ins) return ins;
    u := xl_lower_shuffle_with_unpck(dag, .v2i64, v1, v2, mask);
    if !sd_is_null(u) return u;
    s := sd_get_vector_shuffle(dag, .v2f64, xl_bitcast(dag, .v2f64, v1), xl_bitcast(dag, .v2f64, v2), mask);
    return xl_bitcast(dag, .v2i64, s);
}

xl_lower_v4f32_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask: [] s32, v1: SDValue, v2: SDValue, zeroable: u64) -> SDValue {
    if st_hasSSE41(st) xl_fatal("unsupported: SSE4.1+ shuffle lowering");
    num_v2 := 0; for mask if it >= 4 num_v2 += 1;
    if num_v2 == 0 {
        if st_hasSSE3(st) {
            if xl_shuffle_equivalent(mask, XL_DUP_EVEN_V4) return sd_get_node(dag, X86ISD.MOVSLDUP, .v4f32, v1);
            if xl_shuffle_equivalent(mask, XL_DUP_ODD_V4) return sd_get_node(dag, X86ISD.MOVSHDUP, .v4f32, v1);
        }
        return sd_get_node(dag, X86ISD.SHUFP, .v4f32, v1, v1, xl_imm8(dag, xl_shuffle_imm8(mask)));
    }
    // lowerShuffleAsZeroOrAnyExtend as v4i32 (LLVM passes the v4f32 inputs unchanged; bitcast here so the node types
    // agree)
    zx := xl_lower_shuffle_as_zero_or_any_extend(dag, st, .v4i32, xl_bitcast(dag, .v4i32, v1), xl_bitcast(dag, .v4i32, v2), mask, zeroable);
    if !sd_is_null(zx) return xl_bitcast(dag, .v4f32, zx);
    // Use INSERTPS if we can complete the shuffle efficiently (SSE4.1: fails loudly above); else a single-element
    // insertion.
    if num_v2 == 1 && mask[0] >= 4 {
        ins := xl_lower_shuffle_as_element_insertion(dag, st, .v4f32, v1, v2, mask, zeroable);
        if !sd_is_null(ins) return ins;
    }
    u := xl_lower_shuffle_with_unpck(dag, .v4f32, v1, v2, mask);
    if !sd_is_null(u) return u;
    return xl_lower_shuffle_with_shufps(dag, .v4f32, mask, v1, v2);
}

XL_UNPCK_LO_V4 :: s32.[0, 0, 1, 1];
XL_UNPCK_HI_V4 :: s32.[2, 2, 3, 3];
XL_DUP_EVEN_V4 :: s32.[0, 0, 2, 2];
XL_DUP_ODD_V4 :: s32.[1, 1, 3, 3];
xl_lower_v4i32_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask_in: [] s32, v1: SDValue, v2: SDValue, zeroable: u64) -> SDValue {
    if st_hasSSE41(st) xl_fatal("unsupported: SSE4.1+ shuffle lowering");
    mask := mask_in;
    // Whenever we can lower this as a zext, that instruction is strictly faster than any alternative.
    zx := xl_lower_shuffle_as_zero_or_any_extend(dag, st, .v4i32, v1, v2, mask, zeroable);
    if !sd_is_null(zx) return zx;
    num_v2 := 0; for mask if it >= 4 num_v2 += 1;
    if num_v2 == 0 {
        // isSingleElementRepeatedMask
        first := -1; single := true;
        for mask { if it < 0 continue; if first < 0 first = it; else if it != first single = false; }
        if !single {
            if xl_shuffle_equivalent(mask, XL_UNPCK_LO_V4) mask = XL_UNPCK_LO_V4;
            else if xl_shuffle_equivalent(mask, XL_UNPCK_HI_V4) mask = XL_UNPCK_HI_V4;
        }
        return sd_get_node(dag, X86ISD.PSHUFD, .v4i32, v1, xl_imm8(dag, xl_shuffle_imm8(mask)));
    }
    // Try to use shift instructions.
    sh := xl_lower_shuffle_as_shift(dag, .v4i32, v1, v2, mask, xl_zeroable_bools(zeroable, mask.count));
    if !sd_is_null(sh) return sh;
    // There are special ways we can lower some single-element blends.
    if num_v2 == 1 {
        ins := xl_lower_shuffle_as_element_insertion(dag, st, .v4i32, v1, v2, mask, zeroable);
        if !sd_is_null(ins) return ins;
    }
    bm := xl_lower_shuffle_as_bit_mask(dag, .v4i32, v1, v2, mask, zeroable);
    if !sd_is_null(bm) return bm;
    u := xl_lower_shuffle_with_unpck(dag, .v4i32, v1, v2, mask);
    if !sd_is_null(u) return u;
    // Assume that a single SHUFPS is faster than an alternative sequence of multiple instructions; otherwise try to
    // lower by permuting the inputs into an unpack instruction.
    if !xl_is_single_shufps_mask(mask) {
        pu := xl_lower_shuffle_as_permute_and_unpack(dag, .v4i32, v1, v2, mask);
        if !sd_is_null(pu) return pu;
    }
    s := sd_get_vector_shuffle(dag, .v4f32, xl_bitcast(dag, .v4f32, v1), xl_bitcast(dag, .v4f32, v2), mask);
    return xl_bitcast(dag, .v4i32, s);
}

// getShuffleVectorZeroOrUndef: a shuffle that puts element 0 of V2 at Idx and zero (or undef) elsewhere
xl_shuffle_vector_zero_or_undef :: (dag: *Sel_Dag, v2: SDValue, idx: s32, is_zero: bool) -> SDValue {
    vt := sd_vt(dag, v2);
    v1 := ifx is_zero then xl_get_zero_vector(dag, vt) else sd_get_undef(dag, vt);
    ne := cast(s32) mvt_vector_num_elements(vt);
    m := NewArray(ne, s32,, allocator = temp);
    for i: 0..ne - 1 m[i] = ifx i == idx then ne else i;
    return sd_get_vector_shuffle(dag, vt, v1, v2, m);
}

// ---------------------------------------------------------------- BUILD_VECTOR

// LowerBUILD_VECTOR (SSE2, 128-bit): returns SD_NULL to let LegalizeDAG expand it
xl_lower_build_vector :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    evt := mvt_vector_element_type(vt);
    ne := sd_nops(dag, n);
    if mvt_size_in_bits(vt) != 128 xl_fatal(tprint("unsupported: % BUILD_VECTOR (only 128-bit SSE vectors)", mvt_name(vt)));
    // materializeVectorConstant: all zeros / all ones are legal as they are
    if xl_is_build_vector_all_zeros(dag, op) return op;
    if mvt_is_integer(vt) && xl_is_build_vector_all_ones(dag, op) {
        if vt == .v4i32 return op;
        return xl_bitcast(dag, vt, sd_get_all_ones_constant(dag, .v4i32));   // getOnesVector
    }
    ebits := mvt_size_in_bits(evt);
    num_undef := 0; num_zero := 0; num_nonzero := 0; num_constants := ne;
    nonzero_first: s32 = -1;
    is_all_constants := true;
    values: [..] SDValue; values.allocator = temp;
    for i: 0..ne - 1 {
        e := sd_op(dag, n, i);
        if sd_is_undef(dag, e) { num_undef += 1; continue; }
        if dag.n_opc[e.node] == ISD.FREEZE xl_fatal("unsupported: BUILD_VECTOR with freeze(undef) elements");
        found := false; for values if it == e found = true;
        if !found array_add(*values, e);
        o := dag.n_opc[e.node];
        if o != ISD.Constant && o != ISD.ConstantFP { is_all_constants = false; num_constants -= 1; }
        if xl_is_zero_node(dag, e) num_zero += 1;
        else { num_nonzero += 1; if nonzero_first < 0 nonzero_first = cast(s32) i; }
    }
    if num_undef == cast(s64) ne return sd_get_undef(dag, vt);
    if num_undef + num_zero == cast(s64) ne return xl_get_zero_vector(dag, vt);
    // (lowerToAddSubOrFMAddSub, broadcasts, bit ops and blends need SSE3+/AVX or are optimizations: skipped)
    // one variable element among constants: load the constants and insert the variable (optimization; the
    // generic paths below handle this as well)
    if num_nonzero == 1 {
        idx := nonzero_first;
        item := sd_op(dag, n, cast(u32) idx);
        if idx == 0 {
            if num_zero == 0 return sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, item);
            if evt == .i32 || evt == .f32 || evt == .f64 || evt == .i64 {
                item = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, item);
                return xl_shuffle_vector_zero_or_undef(dag, item, 0, true);
            }
            if evt == .i16 || evt == .i8 {
                item = sd_get_node(dag, ISD.ZERO_EXTEND, .i32, item);
                item = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v4i32, item);
                item = xl_shuffle_vector_zero_or_undef(dag, item, 0, true);
                return xl_bitcast(dag, vt, item);
            }
        }
        if is_all_constants return SD_NULL;
        if ebits == 32 {
            item = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, item);
            return xl_shuffle_vector_zero_or_undef(dag, item, idx, num_zero > 0);
        }
    }
    if values.count == 1 return SD_NULL;   // splat: let the legalizer expand it to a shuffle
    if is_all_constants return SD_NULL;    // constant pool load
    // (LowerBUILD_VECTORAsVariablePermute / EltsFromConsecutiveLoads: optimizations, skipped)
    if ebits == 64 {
        if num_nonzero == 1 {
            idx := nonzero_first;
            v2 := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, sd_op(dag, n, cast(u32) idx));
            return xl_shuffle_vector_zero_or_undef(dag, v2, idx, true);
        }
        return SD_NULL;
    }
    // (v16i8 / v8i16: LowerBuildVectorv16i8 / v8i16 insert sequences are not ported; v4i32 / v4f32: the
    // "two shuffles" path below)
    if ebits == 32 {
        // If element VT is == 32 bits, turn it into a number of shuffles.
        ops: [4] SDValue;
        for i: 0..3 {
            e := sd_op(dag, n, cast(u32) i);
            if sd_is_undef(dag, e) ops[i] = sd_get_undef(dag, vt);
            else ops[i] = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, e);
        }
        // (the zero-element special cases of the "NumZero" loop are an optimization; with no zero handling the
        // generic unpack sequence below is used, as LLVM does when NumZero == 0)
        if num_zero != 0 return SD_NULL;
        // Next, we iteratively mix elements, e.g. for v4f32:
        //   Step 1: unpcklps 0, 1 ==> X: <?, ?, 1, 0>
        //         : unpcklps 2, 3 ==> Y: <?, ?, 3, 2>
        //   Step 2: unpcklpd X, Y ==>    <3, 2, 1, 0>
        // (the scaled UNPCKL masks: <0,4,u,u>, then <0,1,4,5>)
        m1: [4] s32 = .[0, 4, -1, -1];
        lo := sd_get_vector_shuffle(dag, vt, ops[0], ops[1], m1);
        hi := sd_get_vector_shuffle(dag, vt, ops[2], ops[3], m1);
        m: [4] s32 = .[0, 1, 4, 5];
        return sd_get_vector_shuffle(dag, vt, lo, hi, m);
    }
    return SD_NULL;
}

// ISD::isBuildVectorAllOnes (integer constants)
xl_is_build_vector_all_ones :: (dag: *Sel_Dag, v_in: SDValue) -> bool {
    v := v_in;
    while dag.n_opc[v.node] == ISD.BITCAST v = sd_op(dag, v.node, 0);
    if dag.n_opc[v.node] != ISD.BUILD_VECTOR return false;
    ebits := sd_scalar_bits(sd_node_vt(dag, v.node, 0));
    any := false;
    for i: 0..sd_nops(dag, v.node) - 1 {
        o := sd_op(dag, v.node, i);
        if sd_is_undef(dag, o) continue;
        if dag.n_opc[o.node] != ISD.Constant return false;
        if sd_trunc_to_bits(dag.n_aux[o.node], ebits) != sd_trunc_to_bits(0xFFFF_FFFF_FFFF_FFFF, ebits) return false;
        any = true;
    }
    return any;
}

// ---------------------------------------------------------------- element access

// LowerEXTRACT_VECTOR_ELT (SSE2, 128-bit)
xl_lower_extract_vector_elt :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vec := sd_op(dag, n, 0);
    idx := sd_op(dag, n, 1);
    vec_vt := sd_vt(dag, vec);
    if mvt_vector_element_type(vec_vt) == .i1 xl_fatal("unsupported: extract from a vXi1 mask vector");
    if !sd_is_constant(dag, idx) return SD_NULL;   // through the stack
    idx_val := dag.n_aux[idx.node];
    if mvt_size_in_bits(vec_vt) != 128 xl_fatal(tprint("unsupported: EXTRACT_VECTOR_ELT of % (only 128-bit)", mvt_name(vec_vt)));
    vt := sd_node_vt(dag, n, 0);
    if vt == .i16 {
        // (mayFoldIntoZeroExtend is not checked: the PEXTRW path is used for index 0 only when it folds)
        if idx_val == 0 {
            e := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, .i32, xl_bitcast(dag, .v4i32, vec), idx);
            return sd_get_node(dag, ISD.TRUNCATE, .i16, e);
        }
        e := sd_get_node(dag, X86ISD.PEXTRW, .i32, vec, xl_imm8(dag, idx_val));
        return sd_get_node(dag, ISD.TRUNCATE, vt, e);
    }
    if st_hasSSE41(st) xl_fatal("unsupported: SSE4.1 EXTRACT_VECTOR_ELT lowering");
    if vt == .i8 {
        // (getExtractedDemandedElts: assume every element is demanded, so the word path applies)
        word_idx := idx_val / 2;
        e := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, .i16, xl_bitcast(dag, .v8i16, vec), sd_get_vector_idx_constant(dag, word_idx));
        shift := (idx_val % 2) * 8;
        if shift != 0 e = sd_get_node(dag, ISD.SRL, .i16, e, sd_get_constant(dag, shift, .i8));
        return sd_get_node(dag, ISD.TRUNCATE, vt, e);
    }
    if mvt_size_in_bits(vt) == 32 {
        if idx_val == 0 return op;
        ne := mvt_vector_num_elements(vec_vt);
        m := NewArray(ne, s32,, allocator = temp);
        for * m it.* = -1;
        m[0] = cast(s32) idx_val;
        v := sd_get_vector_shuffle(dag, vec_vt, vec, sd_get_undef(dag, vec_vt), m);
        return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, v, sd_get_vector_idx_constant(dag, 0));
    }
    if mvt_size_in_bits(vt) == 64 {
        if idx_val == 0 return op;
        m: [2] s32 = .[1, -1];
        v := sd_get_vector_shuffle(dag, vec_vt, vec, sd_get_undef(dag, vec_vt), m);
        return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, v, sd_get_vector_idx_constant(dag, 0));
    }
    return SD_NULL;
}

// LowerINSERT_VECTOR_ELT (SSE2, 128-bit)
xl_lower_insert_vector_elt :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    evt := mvt_vector_element_type(vt);
    if evt == .i1 xl_fatal("unsupported: insert into a vXi1 mask vector");
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); n2 := sd_op(dag, n, 2);
    if !sd_is_constant(dag, n2) {
        if st_hasSSE41(st) || st_hasAVX512(st) xl_fatal("unsupported: variable-index INSERT_VECTOR_ELT with SSE4.1/AVX-512");
        return SD_NULL;
    }
    ne := mvt_vector_num_elements(vt);
    idx_val := dag.n_aux[n2.node];
    if idx_val >= ne return SD_NULL;
    if mvt_size_in_bits(vt) != 128 xl_fatal(tprint("unsupported: INSERT_VECTOR_ELT into % (only 128-bit)", mvt_name(vt)));
    is_all_ones_elt := mvt_is_integer(vt) && dag.n_opc[n1.node] == ISD.Constant && sd_mask_all_ones(dag, n1.node);
    if is_all_ones_elt && vt == .v16i8 && !st_hasSSE41(st) {
        cst := NewArray(ne, SDValue,, allocator = temp);
        for i: 0..ne - 1 cst[i] = ifx (cast(u64) i) == idx_val then sd_get_all_ones_constant(dag, .i8) else sd_get_constant(dag, 0, .i8);
        return sd_get_node(dag, ISD.OR, vt, n0, sd_get_build_vector(dag, vt, cst));
    }
    if idx_val == 0 && xl_is_build_vector_all_zeros(dag, n0) {
        if evt == .i32 || evt == .f32 || evt == .f64 || evt == .i64 {
            s := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, n1);
            return xl_shuffle_vector_zero_or_undef(dag, s, 0, true);
        }
        if evt == .i16 || evt == .i8 {
            s := sd_get_node(dag, ISD.ZERO_EXTEND, .i32, n1);
            s = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v4i32, s);
            s = xl_shuffle_vector_zero_or_undef(dag, s, 0, true);
            return xl_bitcast(dag, vt, s);
        }
    }
    if vt == .v8i16 {
        e := sd_get_node(dag, ISD.ANY_EXTEND, .i32, n1);
        return sd_get_node(dag, X86ISD.PINSRW, vt, n0, e, xl_imm8(dag, idx_val));
    }
    if st_hasSSE41(st) xl_fatal("unsupported: SSE4.1 INSERT_VECTOR_ELT lowering");
    return SD_NULL;
}

// LowerSCALAR_TO_VECTOR (128-bit integer types)
xl_lower_scalar_to_vector :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    if xl_is_zero_node(dag, sd_op(dag, n, 0)) return xl_get_zero_vector(dag, vt);
    if mvt_size_in_bits(vt) != 128 xl_fatal("unsupported: 256/512-bit SCALAR_TO_VECTOR");
    if vt == .v4i32 return op;
    any := sd_get_node(dag, ISD.ANY_EXTEND, .i32, sd_op(dag, n, 0));
    return xl_bitcast(dag, vt, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v4i32, any));
}

// ---------------------------------------------------------------- LegalizeDAG expansions

// a stack temporary for a vector (CreateStackTemporary(VT)) and its frame index
xl_vec_stack_temp :: (dag: *Sel_Dag, vt: MVT) -> SDValue, s32 {
    p := xl_create_stack_temporary(dag, vt);
    return p, sd_frame_index(dag, p.node);
}
// getVectorElementPointer: clamp the index (power of two: AND with NumElts - 1) and scale by the element size
xl_vector_element_pointer :: (dag: *Sel_Dag, base: SDValue, vec_vt: MVT, idx_in: SDValue) -> SDValue {
    ne := cast(u64) mvt_vector_num_elements(vec_vt);
    esize := cast(u64) mvt_store_size(mvt_vector_element_type(vec_vt));
    idx := sd_get_zext_or_trunc(dag, idx_in, .i64);
    if sd_is_constant(dag, idx) {
        c := dag.n_aux[idx.node];
        if c >= ne c = ne - 1;
        if c == 0 return base;
        return sd_get_node(dag, ISD.ADD, .i64, base, sd_get_constant(dag, c * esize, .i64));
    }
    if (ne & (ne - 1)) != 0 xl_fatal("unsupported: dynamic index into a non-power-of-two vector");
    idx = sd_get_node(dag, ISD.AND, .i64, idx, sd_get_constant(dag, ne - 1, .i64));
    idx = sd_get_node(dag, ISD.MUL, .i64, idx, sd_get_constant(dag, esize, .i64));
    return sd_get_node(dag, ISD.ADD, .i64, base, idx);
}

xl_mmo_fi_unknown_offset :: (dag: *Sel_Dag, fi: s32, vt: MVT, flags: u32) -> u32 {
    // MachinePointerInfo::getUnknownStack: no offset information
    m: Sd_Mem_Operand;
    m.fi = -0x8000_0000; m.flags = flags; m.size = xl_store_size(vt); m.align = mvt_store_size(vt);
    return sd_new_mmo(dag, m);
}

// ExpandExtractFromVectorThroughStack (EXTRACT_VECTOR_ELT with a variable index)
xl_expand_extract_through_stack :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vec := sd_op(dag, n, 0); idx := sd_op(dag, n, 1);
    vec_vt := sd_vt(dag, vec);
    vt := sd_node_vt(dag, n, 0);
    evt := mvt_vector_element_type(vec_vt);
    ptr, fi := xl_vec_stack_temp(dag, vec_vt);
    ch := sd_get_store(dag, dag.entry, vec, ptr, xl_mmo_fixed_stack(dag, fi, 0, vec_vt, true));
    sp := xl_vector_element_pointer(dag, ptr, vec_vt, idx);
    mmo := xl_mmo_fi_unknown_offset(dag, fi, evt, SD_MMO_LOAD);
    if vt == evt return sd_get_load(dag, vt, ch, sp, mmo);
    return sd_get_ext_load(dag, ISD.EXTLOAD, vt, ch, sp, evt, mmo);
}

// ExpandInsertToVectorThroughStack
xl_expand_insert_through_stack :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vec := sd_op(dag, n, 0); val := sd_op(dag, n, 1); idx := sd_op(dag, n, 2);
    vt := sd_node_vt(dag, n, 0);
    evt := mvt_vector_element_type(vt);
    ptr, fi := xl_vec_stack_temp(dag, vt);
    ch := sd_get_store(dag, dag.entry, vec, ptr, xl_mmo_fixed_stack(dag, fi, 0, vt, true));
    sp := xl_vector_element_pointer(dag, ptr, vt, idx);
    ch = sd_get_trunc_store(dag, ch, val, sp, evt, xl_mmo_fi_unknown_offset(dag, fi, evt, SD_MMO_STORE));
    return sd_get_load(dag, vt, ch, ptr, xl_mmo_fixed_stack(dag, fi, 0, vt));
}

// ExpandVectorBuildThroughStack (BUILD_VECTOR / CONCAT_VECTORS)
xl_expand_build_through_stack :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    ptr, fi := xl_vec_stack_temp(dag, vt);
    stores: [..] SDValue; stores.allocator = temp;
    is_concat := dag.n_opc[n] == ISD.CONCAT_VECTORS;
    for i: 0..sd_nops(dag, n) - 1 {
        o := sd_op(dag, n, i);
        if sd_is_undef(dag, o) continue;
        evt := ifx is_concat then sd_vt(dag, o) else mvt_vector_element_type(vt);
        off := cast(u64) i * mvt_store_size(evt);
        addr := ifx off == 0 then ptr else sd_get_node(dag, ISD.ADD, .i64, ptr, sd_get_constant(dag, off, .i64));
        mmo := xl_mmo_fixed_stack(dag, fi, cast(s64) off, evt, true);
        if sd_vt(dag, o) != evt array_add(*stores, sd_get_trunc_store(dag, dag.entry, o, addr, evt, mmo));
        else array_add(*stores, sd_get_store(dag, dag.entry, o, addr, mmo));
    }
    ch := ifx stores.count then sd_get_token_factor(dag, stores) else dag.entry;
    return sd_get_load(dag, vt, ch, ptr, xl_mmo_fixed_stack(dag, fi, 0, vt));
}

// ExpandBUILD_VECTOR
xl_expand_build_vector :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    ne := sd_nops(dag, n);
    only_low := true; more_than_two := false; all_const := true;
    value1 := SD_NULL; value2 := SD_NULL;
    for i: 0..ne - 1 {
        v := sd_op(dag, n, i);
        if sd_is_undef(dag, v) continue;
        if i > 0 only_low = false;
        o := dag.n_opc[v.node];
        if o != ISD.Constant && o != ISD.ConstantFP all_const = false;
        if sd_is_null(value1) value1 = v;
        else if sd_is_null(value2) { if !(v == value1) value2 = v; }
        else if !(v == value1) && !(v == value2) more_than_two = true;
    }
    if sd_is_null(value1) return sd_get_undef(dag, vt);
    if only_low return sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, sd_op(dag, n, 0));
    if all_const {
        // a load from the constant pool (ConstantVector of the elements; integers truncated to the element type)
        evt := mvt_vector_element_type(vt);
        et := xl_type_for_mvt(evt);
        elts := NewArray(ne, Value_Id,, allocator = temp);
        for i: 0..ne - 1 {
            v := sd_op(dag, n, i);
            o := dag.n_opc[v.node];
            if o == ISD.ConstantFP elts[i] = sd_const_fp_value(dag, v.node);
            else if o == ISD.Constant elts[i] = const_int(et, sd_trunc_to_bits(dag.n_aux[v.node], mvt_size_in_bits(evt)));
            else elts[i] = const_undef(et);
        }
        cv := const_aggregate(.C_VECTOR, xl_type_for_mvt(vt), elts);
        cp := sd_get_constant_pool(dag, cv, xl_ptr_vt(dag));
        align := (cast(u64) 1) << sd_cp_align_log2(dag, cp.node);
        return sd_get_load(dag, vt, dag.entry, cp, xl_mmo_constant_pool(dag, vt, align));
    }
    if !more_than_two && xl_is_type_legal(st, vt) {
        sv := NewArray(ne, s32,, allocator = temp);
        for i: 0..ne - 1 {
            v := sd_op(dag, n, i);
            sv[i] = -1;
            if sd_is_undef(dag, v) continue;
            sv[i] = ifx v == value1 then cast(s32) 0 else cast(s32) ne;
        }
        vec1 := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, value1);
        vec2 := ifx sd_is_null(value2) then sd_get_undef(dag, vt) else sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, value2);
        return sd_get_vector_shuffle(dag, vt, vec1, vec2, sv);
    }
    // (ExpandBVWithShuffles: an optimization, skipped)
    return xl_expand_build_through_stack(dag, n);
}

// ExpandINSERT_VECTOR_ELT
xl_expand_insert_vector_elt :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vec := sd_op(dag, n, 0); val := sd_op(dag, n, 1); idx := sd_op(dag, n, 2);
    vt := sd_vt(dag, vec);
    evt := mvt_vector_element_type(vt);
    if sd_is_constant(dag, idx) {
        if sd_vt(dag, val) == evt || (mvt_is_integer(evt) && mvt_size_in_bits(sd_vt(dag, val)) >= mvt_size_in_bits(evt)) {
            sc := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, val);
            ne := cast(s32) mvt_vector_num_elements(vt);
            m := NewArray(ne, s32,, allocator = temp);
            for i: 0..ne - 1 m[i] = ifx (cast(u64) i) != dag.n_aux[idx.node] then i else ne;
            return sd_get_vector_shuffle(dag, vt, vec, sc, m);
        }
    }
    return xl_expand_insert_through_stack(dag, n);
}

// the vector cases of X86TargetLowering::LowerOperation; returns (result, handled)
xl_lower_vector_operation :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue, bool {
    opc := sd_opc(dag, op.node);
    if opc == {
        case ISD.VECTOR_SHUFFLE;
            r := xl_lower_vector_shuffle(dag, st, op);
            if r == op xl_fatal("unsupported: vector shuffle lowering made no progress (a combine LLVM would have done is missing)");
            return r, true;
        case ISD.BUILD_VECTOR; return xl_lower_build_vector(dag, st, op), true;
        case ISD.EXTRACT_VECTOR_ELT; return xl_lower_extract_vector_elt(dag, st, op), true;
        case ISD.INSERT_VECTOR_ELT; return xl_lower_insert_vector_elt(dag, st, op), true;
        case ISD.SCALAR_TO_VECTOR; return xl_lower_scalar_to_vector(dag, st, op), true;
        case ISD.VSELECT; return SD_NULL, true;   // LowerVSELECT: no blends before SSE4.1 -> expand
        case ISD.ABS;
            // LowerABS: no SSE2 vector form (BLENDV needs SSE4.1) -> expandABS
            if mvt_is_vector(sd_node_vt(dag, op.node, 0)) return SD_NULL, true;
    }
    vt := sd_node_vt(dag, op.node, 0);
    if opc == ISD.SETCC && mvt_is_vector(sd_vt(dag, sd_op(dag, op.node, 0)))
        return xl_lower_vsetcc(dag, st, op), true;
    if !mvt_is_vector(vt) return SD_NULL, false;
    if opc == {
        case ISD.MUL;
            if vt == .v4i32 && !st_hasSSE41(st) return xl_lower_mul_v4i32(dag, st, op), true;
            if vt == .v2i64 && !st_hasAVX512(st) {
                // LowerMUL v2i64: PMULUDQ of the 32-bit halves (known-zero halves are not skipped: no known bits)
                a := sd_op(dag, op.node, 0); b := sd_op(dag, op.node, 1);
                imm32 := xl_imm8(dag, 32);
                alo_blo := sd_get_node(dag, X86ISD.PMULUDQ, vt, a, b);
                alo_bhi := sd_get_node(dag, X86ISD.PMULUDQ, vt, a, sd_get_node(dag, X86ISD.VSRLI, vt, b, imm32));
                ahi_blo := sd_get_node(dag, X86ISD.PMULUDQ, vt, sd_get_node(dag, X86ISD.VSRLI, vt, a, imm32), b);
                hi := sd_get_node(dag, ISD.ADD, vt, alo_bhi, ahi_blo);
                hi = sd_get_node(dag, X86ISD.VSHLI, vt, hi, imm32);
                return sd_get_node(dag, ISD.ADD, vt, alo_blo, hi), true;
            }
            if vt == .v16i8 && !st_hasAVX2(st) {
                // LowerMUL v16i8: unpack to v8i16 halves, PMULLW, mask the low bytes and PACKUS (getPack)
                a := sd_op(dag, op.node, 0); b := sd_op(dag, op.node, 1);
                u := sd_get_undef(dag, vt);
                lo := xl_unpack_mask(16, true); hi := xl_unpack_mask(16, false);
                alo := xl_bitcast(dag, .v8i16, sd_get_vector_shuffle(dag, vt, a, u, lo));
                ahi := xl_bitcast(dag, .v8i16, sd_get_vector_shuffle(dag, vt, a, u, hi));
                blo := xl_bitcast(dag, .v8i16, sd_get_vector_shuffle(dag, vt, b, u, lo));
                bhi := xl_bitcast(dag, .v8i16, sd_get_vector_shuffle(dag, vt, b, u, hi));
                rlo := sd_get_node(dag, ISD.MUL, .v8i16, alo, blo);
                rhi := sd_get_node(dag, ISD.MUL, .v8i16, ahi, bhi);
                m := sd_get_constant(dag, 0xFF, .v8i16);
                rlo = sd_get_node(dag, ISD.AND, .v8i16, rlo, m);
                rhi = sd_get_node(dag, ISD.AND, .v8i16, rhi, m);
                return sd_get_node(dag, X86ISD.PACKUS, vt, rlo, rhi), true;
            }
            xl_fatal(tprint("unsupported: vector MUL of %", mvt_name(vt)));
        case ISD.SHL; #through; case ISD.SRL; #through; case ISD.SRA;
            return xl_lower_vector_shift(dag, st, op), true;
        case ISD.FABS; #through; case ISD.FNEG;
            return xl_lower_vector_fabs_fneg(dag, st, op), true;
        case ISD.SMAX; #through; case ISD.SMIN; #through; case ISD.UMAX; #through; case ISD.UMIN;
            // LowerMINMAX: the known-bits narrowing is not ported; default to expand (xl_vecreduce.jai)
            return SD_NULL, true;
        case ISD.FP_TO_SINT; #through; case ISD.FP_TO_UINT;
            // LowerFP_TO_INT: isLegalConversion (v4i32 signed from v4f32 with SSE2)
            src_vt := sd_vt(dag, sd_op(dag, op.node, 0));
            if opc == ISD.FP_TO_SINT && vt == .v4i32 && src_vt == .v4f32 return op, true;
            // Generate optimized instructions for pre AVX512 unsigned conversions from vXf32 to vXi32.
            if opc == ISD.FP_TO_UINT && !st_hasAVX512(st) &&
               ((vt == .v4i32 && src_vt == .v4f32) || (vt == .v4i32 && src_vt == .v4f64) || (vt == .v8i32 && src_vt == .v8f32))
                return xl_expand_fp_to_uint_sse(dag, st, vt, sd_op(dag, op.node, 0)), true;
            // the other forms (v2i64, AVX-512) are not ported: per-element conversions (same values)
            return xl_unroll_vector_op(dag, op.node), true;
        case ISD.SINT_TO_FP;
            // LowerSINT_TO_FP: v4i32 -> v4f32 is legal (CVTDQ2PS)
            src_vt := sd_vt(dag, sd_op(dag, op.node, 0));
            if vt == .v4f32 && src_vt == .v4i32 return op, true;
            return xl_unroll_vector_op(dag, op.node), true;   // (CVTDQ2PD & co. not ported: per element, same values)
        case ISD.UINT_TO_FP;
            src_vt := sd_vt(dag, sd_op(dag, op.node, 0));
            if vt == .v4f32 && src_vt == .v4i32 && !st_hasAVX512(st) && !st_hasSSE41(st) return xl_lower_uint_to_fp_v4i32(dag, sd_op(dag, op.node, 0)), true;
            // (the other lowerUINT_TO_FP_vXi32 / vXi64 forms are not ported: per-element conversions, same values)
            return xl_unroll_vector_op(dag, op.node), true;
    }
    fr, fh := xl_lower_vector_operation_fp(dag, st, op);   // the vector FP cases (xl_lower_fp.jai)
    if fh return fr, true;
    xl_fatal(tprint("unsupported: custom lowering of vector % (%)", isd_node_name(opc), mvt_name(vt)));
    return SD_NULL, false;
}

// the vector cases of SelectionDAGLegalize::ExpandNode; SD_NULL = not handled here
xl_expand_vector_node :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    if opc == {
        case ISD.BUILD_VECTOR; return xl_expand_build_vector(dag, st, n);
        case ISD.EXTRACT_VECTOR_ELT; return xl_expand_extract_through_stack(dag, n);
        case ISD.INSERT_VECTOR_ELT; return xl_expand_insert_vector_elt(dag, n);
        case ISD.CONCAT_VECTORS; return xl_expand_build_through_stack(dag, n);
        case ISD.VSELECT; return xl_expand_vselect(dag, n);
        case ISD.UINT_TO_FP; return xl_expand_legal_uint_to_fp(dag, st, n);   // ExpandUINT_TO_FLOAT (xl_lower_fp.jai)
        case ISD.ANY_EXTEND_VECTOR_INREG; #through;
        case ISD.ZERO_EXTEND_VECTOR_INREG; return xl_expand_extend_vector_inreg(dag, n);
        case ISD.ABS;
            // TargetLowering::expandABS (vectors)
            vt := sd_node_vt(dag, n, 0);
            if !mvt_is_vector(vt) return SD_NULL;
            x := sd_get_node(dag, ISD.FREEZE, vt, sd_op(dag, n, 0));
            zero := sd_get_constant(dag, 0, vt);
            if xl_is_operation_legal(st, ISD.SMAX, vt) return sd_get_node(dag, ISD.SMAX, vt, x, sd_get_node(dag, ISD.SUB, vt, zero, x));
            if xl_is_operation_legal(st, ISD.UMIN, vt) return sd_get_node(dag, ISD.UMIN, vt, x, sd_get_node(dag, ISD.SUB, vt, zero, x));
            sh := sd_get_node(dag, ISD.SRA, vt, x, sd_get_constant(dag, mvt_size_in_bits(mvt_vector_element_type(vt)) - 1, vt));
            return sd_get_node(dag, ISD.SUB, vt, sd_get_node(dag, ISD.XOR, vt, x, sh), sh);
        case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through; case ISD.UMAX;
            vt := sd_node_vt(dag, n, 0);
            if !mvt_is_vector(vt) return SD_NULL;
            // TargetLowering::expandIntMINMAX for vectors (the SignBitIsZero and umax(x,1) folds need known bits)
            a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
            if opc == ISD.UMIN && xl_is_operation_legal(st, ISD.USUBSAT, vt)
                return sd_get_node(dag, ISD.SUB, vt, a, sd_get_node(dag, ISD.USUBSAT, vt, a, b));
            if opc == ISD.UMAX && xl_is_operation_legal(st, ISD.USUBSAT, vt)
                return sd_get_node(dag, ISD.ADD, vt, a, sd_get_node(dag, ISD.USUBSAT, vt, b, a));
            if !xl_is_operation_legal_or_custom(st, ISD.VSELECT, vt) return sd_unroll_vector_op(dag, n, 0);
            cc: u32;
            if opc == { case ISD.SMAX; cc = ISD.SETGT; case ISD.SMIN; cc = ISD.SETLT; case ISD.UMAX; cc = ISD.SETUGT; case ISD.UMIN; cc = ISD.SETULT; }
            c := sd_get_setcc(dag, xl_vector_setcc_result_type(vt), a, b, cc);
            return sd_get_node(dag, ISD.VSELECT, vt, c, a, b);
        case;
            // VectorLegalizer::Expand's default: "Otherwise go ahead and unroll" (element-wise ops with no vector
            // expansion: integer division, FP_TO_SINT v2i64, ...)
            vt := sd_node_vt(dag, n, 0);
            // (restricted to division and conversions: other element-wise ops have dedicated expansions in their
            // owners' files, which run after this hook)
            if mvt_is_vector(vt) && sd_nvals(dag, n) == 1 &&
               (xl_is_conversion(opc) || opc == ISD.SDIV || opc == ISD.UDIV || opc == ISD.SREM || opc == ISD.UREM || opc == ISD.FREM)
                return sd_unroll_vector_op(dag, n, 0);
        case ISD.SCALAR_TO_VECTOR;
            // ExpandSCALAR_TO_VECTOR: store the scalar to a stack slot and load the vector
            vt := sd_node_vt(dag, n, 0);
            evt := mvt_vector_element_type(vt);
            ptr, fi := xl_vec_stack_temp(dag, vt);
            o := sd_op(dag, n, 0);
            mmo := xl_mmo_fixed_stack(dag, fi, 0, evt, true);
            ch := ifx sd_vt(dag, o) != evt then sd_get_trunc_store(dag, dag.entry, o, ptr, evt, mmo) else sd_get_store(dag, dag.entry, o, ptr, mmo);
            return sd_get_load(dag, vt, ch, ptr, xl_mmo_fixed_stack(dag, fi, 0, vt));
        case ISD.VECTOR_SHUFFLE;
            // shuffle -> extract + build_vector
            vt := sd_node_vt(dag, n, 0);
            evt := mvt_vector_element_type(vt);
            ne := cast(s32) mvt_vector_num_elements(vt);
            m := sd_shuffle_mask(dag, n);
            ops := NewArray(ne, SDValue,, allocator = temp);
            for i: 0..ne - 1 {
                if m[i] < 0 { ops[i] = sd_get_undef(dag, evt); continue; }
                src := ifx m[i] < ne then sd_op(dag, n, 0) else sd_op(dag, n, 1);
                ops[i] = sd_get_extract_vector_elt(dag, evt, src, cast(u64) (m[i] % ne));
            }
            return sd_get_build_vector(dag, vt, ops);
    }
    return SD_NULL;
}

// ---------------------------------------------------------------- vector compares, selects, arithmetic

// X86TargetLowering::getSetCCResultType for vectors without AVX-512: the same-width integer vector
xl_vector_setcc_result_type :: (vt: MVT) -> MVT {
    evt := mvt_vector_element_type(vt);
    return mvt_get_vector_vt(mvt_get_integer_vt(mvt_size_in_bits(evt)), mvt_vector_num_elements(vt));
}

// translateX86FSETCC: SSE condition code (0..7, 8 = UEQ, 12 = ONE) and whether the operands are swapped
xl_translate_x86_fsetcc :: (cc: u32) -> u64, bool {
    if cc == {
        case ISD.SETOEQ; #through; case ISD.SETEQ; return 0, false;
        case ISD.SETOGT; #through; case ISD.SETGT; return 1, true;
        case ISD.SETLT; #through; case ISD.SETOLT; return 1, false;
        case ISD.SETOGE; #through; case ISD.SETGE; return 2, true;
        case ISD.SETLE; #through; case ISD.SETOLE; return 2, false;
        case ISD.SETUO; return 3, false;
        case ISD.SETUNE; #through; case ISD.SETNE; return 4, false;
        case ISD.SETULE; return 5, true;
        case ISD.SETUGE; return 5, false;
        case ISD.SETULT; return 6, true;
        case ISD.SETUGT; return 6, false;
        case ISD.SETO; return 7, false;
        case ISD.SETUEQ; return 8, false;
        case ISD.SETONE; return 12, false;
    }
    xl_fatal("unexpected SETCC condition");
    return 0, false;
}

// LowerVSETCC (SSE2 subset: FP CMPP, integer PCMPEQ / PCMPGT with inversion, swapping and sign flipping)
xl_lower_vsetcc :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    cc := sd_cond_code(dag, sd_op(dag, n, 2));
    vt := sd_node_vt(dag, n, 0);
    op_vt := sd_vt(dag, op0);
    if st_hasAVX512(st) || st_hasAVX(st) xl_fatal("unsupported: AVX vector compares");
    if mvt_is_floating_point(op_vt) {
        cmp_vt := op_vt;
        ssecc, swap := xl_translate_x86_fsetcc(cc);
        a := op0; b := op1;
        if swap { t := a; a = b; b = t; }
        cmp: SDValue;
        if ssecc >= 8 {
            // two compares: UEQ = UNORD | EQ, ONE = ORD & NEQ
            cc0: u64; cc1: u64; comb: u32;
            if ssecc == 8 { cc0 = 3; cc1 = 0; comb = X86ISD.FOR; } else { cc0 = 7; cc1 = 4; comb = X86ISD.FAND; }
            c0 := sd_get_node(dag, X86ISD.CMPP, cmp_vt, a, b, xl_imm8(dag, cc0));
            c1 := sd_get_node(dag, X86ISD.CMPP, cmp_vt, a, b, xl_imm8(dag, cc1));
            // X86ISD::FOR/FAND on the FP vector type, then lowerX86FPLogicOp's integer form
            cmp = xl_fp_logic_as_int(dag, st, comb, cmp_vt, c0, c1);
        } else {
            cmp = sd_get_node(dag, X86ISD.CMPP, cmp_vt, a, b, xl_imm8(dag, ssecc));
        }
        if mvt_size_in_bits(vt) != mvt_size_in_bits(cmp_vt) xl_fatal("unsupported: vector FP compare with a differently sized result");
        return xl_bitcast(dag, vt, cmp);
    }
    // integer
    if vt != op_vt xl_fatal(tprint("unsupported: vector integer compare % -> %", mvt_name(op_vt), mvt_name(vt)));
    evt := mvt_vector_element_type(vt);
    // translate: EQ/NE -> PCMPEQ (+invert); signed/unsigned orderings -> PCMPGT (+swap, +invert, +flip signs)
    opc: u32; swap := false; invert := false; flip := false;
    if cc == {
        case ISD.SETNE; invert = true; #through;
        case ISD.SETEQ; opc = X86ISD.PCMPEQ;
        case ISD.SETLT; swap = true; #through;
        case ISD.SETGT; opc = X86ISD.PCMPGT;
        case ISD.SETGE; swap = true; #through;
        case ISD.SETLE; opc = X86ISD.PCMPGT; invert = true;
        case ISD.SETULT; swap = true; #through;
        case ISD.SETUGT; opc = X86ISD.PCMPGT; flip = true;
        case ISD.SETUGE; swap = true; #through;
        case ISD.SETULE; opc = X86ISD.PCMPGT; flip = true; invert = true;
        case; xl_fatal("unsupported: vector integer condition code");
    }
    a := op0; b := op1;
    if swap { t := a; a = b; b = t; }
    if evt == .i64 {
        if st_hasSSE41(st) xl_fatal("unsupported: v2i64 compares with SSE4.1+");
        a = xl_bitcast(dag, .v2i64, a); b = xl_bitcast(dag, .v2i64, b);
        result: SDValue;
        if opc == X86ISD.PCMPGT {
            // emulate PCMPGTQ: (hi1 > hi2) | ((hi1 == hi2) & (lo1 >u lo2))
            sb := sd_get_constant(dag, ifx flip then cast(u64) 0x8000_0000_8000_0000 else 0x0000_0000_8000_0000, .v2i64);
            a = xl_bitcast(dag, .v4i32, sd_get_node(dag, ISD.XOR, .v2i64, a, sb));
            b = xl_bitcast(dag, .v4i32, sd_get_node(dag, ISD.XOR, .v2i64, b, sb));
            gt := sd_get_node(dag, X86ISD.PCMPGT, .v4i32, a, b);
            eq := sd_get_node(dag, X86ISD.PCMPEQ, .v4i32, a, b);
            mhi: [4] s32 = .[1, 1, 3, 3];
            mlo: [4] s32 = .[0, 0, 2, 2];
            eqhi := sd_get_vector_shuffle(dag, .v4i32, eq, eq, mhi);
            gtlo := sd_get_vector_shuffle(dag, .v4i32, gt, gt, mlo);
            gthi := sd_get_vector_shuffle(dag, .v4i32, gt, gt, mhi);
            result = sd_get_node(dag, ISD.OR, .v4i32, sd_get_node(dag, ISD.AND, .v4i32, eqhi, gtlo), gthi);
        } else {
            // emulate PCMPEQQ: PCMPEQD and both halves
            r := sd_get_node(dag, X86ISD.PCMPEQ, .v4i32, xl_bitcast(dag, .v4i32, a), xl_bitcast(dag, .v4i32, b));
            m: [4] s32 = .[1, 0, 3, 2];
            result = sd_get_node(dag, ISD.AND, .v4i32, r, sd_get_vector_shuffle(dag, .v4i32, r, r, m));
        }
        if invert result = sd_get_node(dag, ISD.XOR, .v4i32, result, sd_get_all_ones_constant(dag, .v4i32));
        return xl_bitcast(dag, vt, result);
    }
    if flip {
        sb := sd_get_constant(dag, (cast(u64) 1) << (mvt_size_in_bits(evt) - 1), vt);
        a = sd_get_node(dag, ISD.XOR, vt, a, sb);
        b = sd_get_node(dag, ISD.XOR, vt, b, sb);
    }
    r := sd_get_node(dag, opc, vt, a, b);
    if invert r = sd_get_node(dag, ISD.XOR, vt, r, sd_get_all_ones_constant(dag, vt));
    return r;
}

// LowerMUL for v4i32 without SSE4.1 (PMULUDQ of the even and odd lanes)
xl_lower_mul_v4i32 :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
    um: [4] s32 = .[1, -1, 3, -1];
    aodds := sd_get_vector_shuffle(dag, .v4i32, a, a, um);
    bodds := sd_get_vector_shuffle(dag, .v4i32, b, b, um);
    evens := sd_get_node(dag, X86ISD.PMULUDQ, .v2i64, xl_bitcast(dag, .v2i64, a), xl_bitcast(dag, .v2i64, b));
    odds := sd_get_node(dag, X86ISD.PMULUDQ, .v2i64, xl_bitcast(dag, .v2i64, aodds), xl_bitcast(dag, .v2i64, bodds));
    sm: [4] s32 = .[0, 4, 2, 6];
    return sd_get_vector_shuffle(dag, .v4i32, xl_bitcast(dag, .v4i32, evens), xl_bitcast(dag, .v4i32, odds), sm);
}


// VectorLegalizer::ExpandANY_EXTEND_VECTOR_INREG / ExpandZERO_EXTEND_VECTOR_INREG: a shuffle placing the low source
// lanes at every ExtLaneScale-th position (of poison, or of a zero vector for zext), bitcast to the result
xl_expand_extend_vector_inreg :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    num_elements := cast(s32) mvt_vector_num_elements(vt);
    src := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, src);
    num_src := cast(s32) mvt_vector_num_elements(src_vt);
    // *_EXTEND_VECTOR_INREG SrcVT can be smaller than VT - so insert the vector into a larger vector type.
    if mvt_size_in_bits(src_vt) < mvt_size_in_bits(vt) xl_fatal("unsupported: *_EXTEND_VECTOR_INREG from a narrower vector");
    ext_lane_scale := num_src / num_elements;
    m := NewArray(num_src, s32,, allocator = temp);
    if dag.n_opc[n] == ISD.ANY_EXTEND_VECTOR_INREG {
        for * m it.* = -1;
        for i: 0..num_elements - 1 m[i * ext_lane_scale] = i;   // (little endian: EndianOffset 0)
        return sd_get_node(dag, ISD.BITCAST, vt, sd_get_vector_shuffle(dag, src_vt, src, sd_get_poison(dag, src_vt), m));
    }
    // Build up a zero vector to blend into this one; shuffle the incoming lanes into the correct position, and pull
    // all other lanes from the zero vector.
    zero := sd_get_splat_build_vector(dag, src_vt, sd_get_constant(dag, 0, mvt_vector_element_type(src_vt)));
    for i: 0..num_src - 1 m[i] = i;
    for i: 0..num_elements - 1 m[i * ext_lane_scale] = num_src + i;
    return sd_get_node(dag, ISD.BITCAST, vt, sd_get_vector_shuffle(dag, src_vt, zero, src, m));
}

// TargetLowering::expandUINT_TO_FP for i64 -> f64 elements (__floatundidf in compiler_rt): the low and high 32-bit
// halves as doubles via the 2^52 / 2^84 exponent tricks, (hi - (2^84 + 2^52)) + lo
xl_expand_uint_to_fp_i64_f64 :: (dag: *Sel_Dag, vt: MVT, src: SDValue) -> SDValue {
    src_vt := sd_vt(dag, src);
    k :: (dag: *Sel_Dag, t: MVT, v: u64) -> SDValue { return sd_get_splat_build_vector(dag, t, sd_get_constant(dag, v, mvt_vector_element_type(t))); }
    two_p52 := k(dag, src_vt, 0x4330000000000000);
    two_p84_plus_two_p52 := sd_get_splat_build_vector(dag, vt, sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(.f64), .[0x4530000000100000]), .f64));
    two_p84 := k(dag, src_vt, 0x4530000000000000);
    lo_mask := k(dag, src_vt, 0x00000000FFFFFFFF);
    hi_shift := k(dag, src_vt, 32);   // getShiftAmountConstant (vector shift amounts have the vector type)
    lo := sd_get_node(dag, ISD.AND, src_vt, src, lo_mask);
    hi := sd_get_node(dag, ISD.SRL, src_vt, src, hi_shift);
    lo_or := sd_get_node(dag, ISD.OR, src_vt, lo, two_p52);
    hi_or := sd_get_node(dag, ISD.OR, src_vt, hi, two_p84);
    lo_flt := xl_bitcast(dag, vt, lo_or);
    hi_flt := xl_bitcast(dag, vt, hi_or);
    hi_sub := sd_get_node(dag, ISD.FSUB, vt, hi_flt, two_p84_plus_two_p52);
    return sd_get_node(dag, ISD.FADD, vt, lo_flt, hi_sub);
}

// expandFP_TO_UINT_SSE: the converted result for 0 .. 2^31-1 ("Small", CVTTP2SI) and for 2^31 .. 2^32-1 ("Big",
// CVTTP2SI of x - 2^31); CVTTP2SI sets the sign bit iff the value was out of range, so Small | (Big & (Small >>s 31))
xl_expand_fp_to_uint_sse :: (dag: *Sel_Dag, st: *X86_Lowering, vt: MVT, src: SDValue) -> SDValue {
    src_vt := sd_vt(dag, src);
    if mvt_size_in_bits(mvt_vector_element_type(vt)) != 32 xl_fatal("expandFP_TO_UINT_SSE - only vXi32 supported");
    small := sd_get_node(dag, X86ISD.CVTTP2SI, vt, src);
    k := sd_get_splat_build_vector(dag, src_vt, xl_fp_constant(dag, mvt_vector_element_type(src_vt), 2147483648.0));
    big := sd_get_node(dag, X86ISD.CVTTP2SI, vt, sd_get_node(dag, ISD.FSUB, src_vt, src, k));
    // AVX1 can't use the signsplat masking for 256-bit vectors - we have to use the slightly slower blendv select.
    if vt == .v8i32 && !st_hasAVX2(st) {
        overflow := sd_get_node(dag, ISD.OR, vt, small, big);
        return sd_get_node(dag, X86ISD.BLENDV, vt, small, overflow, small);
    }
    is_overflown := sd_get_node(dag, X86ISD.VSRAI, vt, small, xl_imm8(dag, 31));   // getTargetVShiftByConstNode
    return sd_get_node(dag, ISD.OR, vt, small, sd_get_node(dag, ISD.AND, vt, big, is_overflown));
}

// LowerShift: shifts by a uniform constant amount -> VSHLI / VSRLI / VSRAI (other amounts fail loudly)
xl_lower_vector_shift :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    r := sd_op(dag, n, 0); amt := sd_op(dag, n, 1);
    evt := mvt_vector_element_type(vt);
    ebits := cast(u64) mvt_size_in_bits(evt);
    undefs: [..] bool;
    splat := SD_NULL;
    if dag.n_opc[amt.node] == ISD.BUILD_VECTOR splat = sd_build_vector_splat_value(dag, amt.node, *undefs);
    if sd_is_null(splat) && dag.n_opc[amt.node] == ISD.VECTOR_SHUFFLE {
        // DAG.getSplatValue through a splat shuffle: the element it repeats
        m := sd_shuffle_mask(dag, amt.node);
        k: s32 = -1; same := true;
        for m { if it < 0 continue; if k < 0 k = it; else if it != k same = false; }
        if same && k >= 0 {
            ne := cast(s32) mvt_vector_num_elements(vt);
            src := ifx k < ne then sd_op(dag, amt.node, 0) else sd_op(dag, amt.node, 1);
            splat = sd_get_extract_vector_elt(dag, evt, src, cast(u64) (k % ne));
        }
    }
    if !sd_is_null(splat) && dag.n_opc[splat.node] != ISD.Constant {
        // LowerShiftByScalarVariable: X86ISD::VSHL/VSRL/VSRA with the amount in the low 64 bits of an XMM register
        // (getTargetVShiftNode: zero-extend to i32, SCALAR_TO_VECTOR v4i32 + VZEXT_MOVL)
        if evt == .i8 xl_fatal("unsupported: v16i8 shift by a variable amount");
        if opc == ISD.SRA && evt == .i64 return sd_unroll_vector_op(dag, n, 0);   // (no PSRAQ before AVX-512)
        a := sd_get_zext_or_trunc(dag, splat, .i32);
        sv := sd_get_node(dag, X86ISD.VZEXT_MOVL, .v4i32, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v4i32, a));
        x86opc: u32 = ifx opc == ISD.SHL then cast(u32) X86ISD.VSHL else ifx opc == ISD.SRL then cast(u32) X86ISD.VSRL else X86ISD.VSRA;
        return sd_get_node(dag, x86opc, vt, r, xl_bitcast(dag, vt, sv));
    }
    if sd_is_null(splat) {
        // non-uniform amounts: LLVM's per-type sequences (multiply by 2^amt for v4i32 SHL, blends of splat shifts)
        // are not ported; the element-wise unrolled shifts compute the same values
        return sd_unroll_vector_op(dag, n, 0);
    }
    c := dag.n_aux[splat.node];
    if vt == .v16i8 {
        if c >= 8 {
            if opc != ISD.SRA return sd_get_constant(dag, 0, vt);
            c = 7;
        }
        return xl_lower_v16i8_shift_by_imm(dag, opc, r, amt, c);   // xl_vector_i8i16.jai (LowerShiftByScalarImmediate)
    }
    if c >= ebits {
        // out of range: shl/srl give 0 (poison in IR), sra fills with the sign
        if opc != ISD.SRA return sd_get_constant(dag, 0, vt);
        c = ebits - 1;
    }
    // getTargetVShiftByConstNode: a zero amount is the source itself
    vshift :: (dag: *Sel_Dag, o: u32, t: MVT, v: SDValue, amt: u64) -> SDValue {
        if amt == 0 return v;
        return sd_get_node(dag, o, t, v, xl_imm8(dag, amt));
    }
    if opc == ISD.SRA && vt == .v2i64 {
        if st_hasAVX512(st) || st_hasSSE42(st) || st_hasXOP(st) xl_fatal("unsupported: v2i64 SRA with SSE4.2/XOP/AVX-512");
        // ArithmeticShiftRight64 (SSE2): shift the i32 halves and interleave them
        ex := xl_bitcast(dag, .v4i32, r);
        upper, lower: SDValue;
        if c >= 32 {
            upper = vshift(dag, X86ISD.VSRAI, .v4i32, ex, 31);
            lower = vshift(dag, X86ISD.VSRAI, .v4i32, ex, c - 32);
        } else {
            upper = vshift(dag, X86ISD.VSRAI, .v4i32, ex, c);
            lower = xl_bitcast(dag, .v4i32, vshift(dag, X86ISD.VSRLI, .v2i64, r, c));
        }
        m: [4] s32 = .[5, 1, 7, 3];
        if c < 32 m = .[4, 1, 6, 3];
        return xl_bitcast(dag, .v2i64, sd_get_vector_shuffle(dag, .v4i32, upper, lower, m));
    }
    x86opc: u32 = ifx opc == ISD.SHL then cast(u32) X86ISD.VSHLI else ifx opc == ISD.SRL then cast(u32) X86ISD.VSRLI else X86ISD.VSRAI;
    return sd_get_node(dag, x86opc, vt, r, xl_imm8(dag, c));
}

// LowerFABSorFNEG for vectors: FAND / FXOR with a splat sign mask
xl_lower_vector_fabs_fneg :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    evt := mvt_vector_element_type(vt);
    is_fabs := sd_opc(dag, n) == ISD.FABS;
    bits := mvt_size_in_bits(evt);
    sign: u64 = (cast(u64) 1) << (bits - 1);
    m := ifx is_fabs then sign - 1 else sign;
    ivt := xl_vector_setcc_result_type(vt);
    mask := xl_bitcast(dag, vt, sd_get_constant(dag, m, ivt));
    // (combineFAnd/FXor -> lowerX86FPLogicOp at every opt level: integer logic ops with SSE2)
    return xl_fp_logic_as_int(dag, st, ifx is_fabs then cast(u32) X86ISD.FAND else X86ISD.FXOR, vt, sd_op(dag, n, 0), mask);
}

// ExpandVSELECT: (Mask & Op1) | (~Mask & Op2) in the integer domain
xl_expand_vselect :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    mask := sd_op(dag, n, 0); a := sd_op(dag, n, 1); b := sd_op(dag, n, 2);
    mvt := sd_vt(dag, mask);
    if mvt_size_in_bits(mvt) != mvt_size_in_bits(vt) xl_fatal("unsupported: VSELECT with a differently sized mask");
    ivt := mvt;
    a = xl_bitcast(dag, ivt, a); b = xl_bitcast(dag, ivt, b);
    not_mask := sd_get_node(dag, ISD.XOR, ivt, mask, sd_get_all_ones_constant(dag, ivt));
    r := sd_get_node(dag, ISD.OR, ivt, sd_get_node(dag, ISD.AND, ivt, a, mask), sd_get_node(dag, ISD.AND, ivt, b, not_mask));
    return xl_bitcast(dag, vt, r);
}

// matchShuffleAsShift + lowerShuffleAsShift: whole-element shifts within wider integers (VSHLI / VSRLI) or byte
// shifts of the whole register (VSHLDQ / VSRLDQ), with the shifted-in elements zeroable
xl_lower_shuffle_as_shift :: (dag: *Sel_Dag, vt: MVT, v1: SDValue, v2: SDValue, mask: [] s32, zeroable: [] bool) -> SDValue {
    size := cast(s32) mask.count;
    sbits := cast(s32) mvt_size_in_bits(mvt_vector_element_type(vt));
    size_bits := size * sbits;
    seq_or_undef :: (mask: [] s32, pos: s32, len: s32, low: s32) -> bool {
        for i: 0..len - 1 { m := mask[pos + i]; if m >= 0 && m != low + i return false; }
        return true;
    }
    for input: 0..1 {
        offset := ifx input == 0 then cast(s32) 0 else size;
        scale: s32 = 2;
        while scale * sbits <= 128 {
            for shift: 1..scale - 1 {
                for left_i: 0..1 {
                    left := left_i == 0;
                    ok := true;
                    i: s32 = 0;
                    while ok && i < size {
                        for j: 0..shift - 1 if !zeroable[i + j + (ifx left then 0 else scale - shift)] { ok = false; break; }
                        i += scale;
                    }
                    if !ok continue;
                    i = 0;
                    while ok && i < size {
                        pos := ifx left then i + shift else i;
                        low := ifx left then i else i + shift;
                        if !seq_or_undef(mask, pos, scale - shift, low + offset) ok = false;
                        i += scale;
                    }
                    if !ok continue;
                    shift_elt_bits := sbits * scale;
                    byte_shift := shift_elt_bits > 64;
                    opc: u32;
                    if left opc = ifx byte_shift then cast(u32) X86ISD.VSHLDQ else X86ISD.VSHLI;
                    else opc = ifx byte_shift then cast(u32) X86ISD.VSRLDQ else X86ISD.VSRLI;
                    amt := shift * sbits / (ifx byte_shift then cast(s32) 8 else 1);
                    sc := ifx byte_shift then scale / 2 else scale;
                    svt := ifx byte_shift then mvt_get_vector_vt(.i8, cast(u32) (size_bits / 8))
                           else mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) (sbits * sc)), cast(u32) (size / sc));
                    if amt <= 0 continue;
                    v := ifx input == 0 then v1 else v2;
                    r := sd_get_node(dag, opc, svt, xl_bitcast(dag, svt, v), xl_imm8(dag, cast(u64) amt));
                    return xl_bitcast(dag, vt, r);
                }
            }
            scale *= 2;
        }
    }
    return SD_NULL;
}

// lowerV16I8Shuffle's tryToWidenViaDuplication: duplicate bytes with UNPCKL/H around two v8i16 shuffles
xl_v16i8_widen_via_duplication :: (dag: *Sel_Dag, v1_in: SDValue, mask: [] s32) -> SDValue {
    v1 := v1_in;
    i: s32 = 0;
    while i < 16 { if mask[i] >= 0 && mask[i + 1] >= 0 && mask[i] != mask[i + 1] return SD_NULL; i += 2; }
    lo_in: [..] s32; lo_in.allocator = temp;
    hi_in: [..] s32; hi_in.allocator = temp;
    add_sorted_unique :: (a: *[..] s32, v: s32) {
        for a.* if it == v return;
        array_add(a, v);
        // insertion sort
        k := a.count - 1;
        while k > 0 && a.*[k - 1] > a.*[k] { t := a.*[k]; a.*[k] = a.*[k - 1]; a.*[k - 1] = t; k -= 1; }
    }
    for mask { if it >= 0 && it < 8 add_sorted_unique(*lo_in, it); else if it >= 8 add_sorted_unique(*hi_in, it); }
    target_lo := lo_in.count >= hi_in.count;
    in_place := ifx target_lo then lo_in else hi_in;
    moving := ifx target_lo then hi_in else lo_in;
    pre: [8] s32 = .[-1, -1, -1, -1, -1, -1, -1, -1];
    lane_map: [16] s32;
    for in_place { pre[it / 2] = it / 2; lane_map[it] = it; }
    j: s32 = ifx target_lo then cast(s32) 0 else 4;
    je := j + 4;
    for mv: moving {
        if pre[j] != mv / 2 {
            while j < je && pre[j] >= 0 j += 1;
            if j == je return SD_NULL;
            pre[j] = mv / 2;
        }
        lane_map[mv] = 2 * j + mv % 2;
    }
    v1 = xl_bitcast(dag, .v16i8, sd_get_vector_shuffle(dag, .v8i16, xl_bitcast(dag, .v8i16, v1), sd_get_undef(dag, .v8i16), pre));
    even := false; odd := false;
    i = 0;
    while i < 16 { even |= mask[i] >= 0; odd |= mask[i + 1] >= 0; i += 2; }
    u := sd_get_undef(dag, .v16i8);
    v1 = sd_get_node(dag, ifx target_lo then cast(u32) X86ISD.UNPCKL else X86ISD.UNPCKH, .v16i8, ifx even then v1 else u, ifx odd then v1 else u);
    post: [8] s32 = .[-1, -1, -1, -1, -1, -1, -1, -1];
    for m, k: mask {
        if m < 0 continue;
        mapped := lane_map[m] - (ifx target_lo then cast(s32) 0 else 8);
        if post[k / 2] < 0 post[k / 2] = mapped;
    }
    return xl_bitcast(dag, .v16i8, sd_get_vector_shuffle(dag, .v8i16, xl_bitcast(dag, .v8i16, v1), sd_get_undef(dag, .v8i16), post));
}

// X86 combineBitcast, the vXi1 part before legalization: (iN bitcast (vNi1 x)) -> (iN movmsk (sext x))
// (combineBitcastvxi1 for SSE2 without AVX: v2i1 / v4i1 / v8i1 / v16i1 sources)
xl_combine_bitcast_x86 :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    if c.level != .BeforeLegalizeTypes return SD_NULL;
    src := sd_op(dag, n, 0);
    svt := sd_vt(dag, src);
    vt := sd_node_vt(dag, n, 0);
    if !mvt_is_vector(svt) || mvt_vector_element_type(svt) != .i1 return SD_NULL;
    if !st_hasSSE2(st) || st_hasAVX512(st) || st_hasAVX(st) return SD_NULL;
    sext_vt: MVT;
    if svt == {
        case .v2i1; sext_vt = .v2i64;
        case .v4i1; sext_vt = .v4i32;
        case .v8i1; sext_vt = .v8i16;
        case .v16i1; sext_vt = .v16i8;
        case; return SD_NULL;
    }
    v := sd_get_node(dag, ISD.SIGN_EXTEND, sext_vt, src);
    if sext_vt == .v8i16 {
        // widenSubVector to 256 bits (upper half undef), then truncate to v16i8 for PMOVMSKB
        v = sd_get_concat_vectors(dag, .v16i16, .[v, sd_get_undef(dag, .v8i16)]);
        v = sd_get_node(dag, ISD.TRUNCATE, .v16i8, v);
    }
    v = sd_get_node(dag, X86ISD.MOVMSK, .i32, v);
    ivt := mvt_get_integer_vt(mvt_vector_num_elements(svt));
    v = sd_get_zext_or_trunc(dag, v, ivt);
    return xl_bitcast(dag, vt, v);
}

// DAGCombiner combineShuffleOfScalars (from visitVECTOR_SHUFFLE): a shuffle of BUILD_VECTOR / SCALAR_TO_VECTOR
// inputs becomes one BUILD_VECTOR
xl_combine_shuffle_of_scalars :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if c.level == .AfterLegalizeDAG return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    ne := cast(s32) mvt_vector_num_elements(vt);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    if !sd_has_one_use(dag, n0.node) return SD_NULL;
    is_any_const_bv :: (dag: *Sel_Dag, v: SDValue) -> bool {
        if dag.n_opc[v.node] != ISD.BUILD_VECTOR return false;
        for i: 0..sd_nops(dag, v.node) - 1 {
            o := dag.n_opc[sd_op(dag, v.node, i).node];
            if o == ISD.Constant || o == ISD.ConstantFP return true;
        }
        return false;
    }
    if !sd_is_undef(dag, n1) {
        if !sd_has_one_use(dag, n1.node) return SD_NULL;
        c0 := is_any_const_bv(dag, n0); c1 := is_any_const_bv(dag, n1);
        if c0 && !c1 && !xl_is_build_vector_all_zeros(dag, n0) return SD_NULL;
        if !c0 && c1 && !xl_is_build_vector_all_zeros(dag, n1) return SD_NULL;
    }
    is_splat := false;
    if dag.n_opc[n0.node] == ISD.BUILD_VECTOR && dag.n_opc[n1.node] == ISD.BUILD_VECTOR {
        s0 := sd_build_vector_splat_value(dag, n0.node, null);
        all0 := true; for i: 0..sd_nops(dag, n0.node) - 1 if !sd_is_undef(dag, sd_op(dag, n0.node, i)) all0 = false;
        if !sd_is_null(s0) && !all0 {
            s1 := sd_build_vector_splat_value(dag, n1.node, null);
            is_splat = s0 == s1;
        }
    }
    evt := mvt_vector_element_type(vt);
    ops := NewArray(ne, SDValue,, allocator = temp);
    seen: [..] SDValue; seen.allocator = temp;
    for m, i: sd_shuffle_mask(dag, n) {
        op := sd_get_poison(dag, evt);
        if m >= 0 {
            idx := ifx m < ne then m else m - ne;
            src := ifx m < ne then n0 else n1;
            so := dag.n_opc[src.node];
            if so == ISD.BUILD_VECTOR op = sd_op(dag, src.node, cast(u32) idx);
            else if so == ISD.SCALAR_TO_VECTOR {
                o0 := sd_op(dag, src.node, 0);
                op = ifx idx == 0 then o0 else sd_get_poison(dag, sd_vt(dag, o0));
            } else return SD_NULL;
        }
        oo := dag.n_opc[op.node];
        if !sd_is_undef(dag, op) && oo != ISD.Constant && oo != ISD.ConstantFP && !is_splat {
            for seen if it == op return SD_NULL;
            array_add(*seen, op);
        }
        ops[i] = op;
    }
    svt := evt;
    if mvt_is_integer(svt) for ops if mvt_size_in_bits(sd_vt(dag, it)) > mvt_size_in_bits(svt) svt = sd_vt(dag, it);
    if svt != evt {
        for * ops {
            if sd_is_undef(dag, it.*) { it.* = sd_get_undef(dag, svt); continue; }
            ovt := sd_vt(dag, it.*);
            // X86 isZExtFree: i32 -> i64 only
            if ovt == .i32 && svt == .i64 it.* = sd_get_zext_or_trunc(dag, it.*, svt);
            else it.* = sd_get_sext_or_trunc(dag, it.*, svt);
        }
    }
    return sd_get_build_vector(dag, vt, ops);
}

// lowerUINT_TO_FP_vXi32 for v4i32 -> v4f32 without SSE4.1 / AVX-512:
//   lo = (v & 0xffff) | 0x4b000000; hi = (v >> 16) | 0x53000000; return (float4) lo + ((float4) hi - (0x1.0p39f + 0x1.0p23f))
xl_lower_uint_to_fp_v4i32 :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
    vec_cst_low := sd_get_constant(dag, 0x4b00_0000, .v4i32);
    vec_cst_high := sd_get_constant(dag, 0x5300_0000, .v4i32);
    vec_cst_shift := sd_get_constant(dag, 16, .v4i32);
    high_shift := sd_get_node(dag, ISD.SRL, .v4i32, v, vec_cst_shift);
    vec_cst_mask := sd_get_constant(dag, 0xffff, .v4i32);
    low_and := sd_get_node(dag, ISD.AND, .v4i32, v, vec_cst_mask);
    low := sd_get_node(dag, ISD.OR, .v4i32, low_and, vec_cst_low);
    high := sd_get_node(dag, ISD.OR, .v4i32, high_shift, vec_cst_high);
    // the vector constant for (0x1.0p39f + 0x1.0p23f)
    c := sd_get_constant_fp(dag, const_fp_words(type_simple(.FLOAT), .[0x5300_0080]), .f32);
    vec_cst_fsub := sd_get_splat_build_vector(dag, .v4f32, c);
    high_bitcast := xl_bitcast(dag, .v4f32, high);
    low_bitcast := xl_bitcast(dag, .v4f32, low);
    fhigh := sd_get_node(dag, ISD.FSUB, .v4f32, high_bitcast, vec_cst_fsub);
    return sd_get_node(dag, ISD.FADD, .v4f32, low_bitcast, fhigh);
}
