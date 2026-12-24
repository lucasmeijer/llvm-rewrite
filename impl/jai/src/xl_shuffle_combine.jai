// X86 target shuffle combining: combineShuffle's target-shuffle path, combineX86ShufflesRecursively,
// combineX86ShuffleChain and what they use.
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (combineShuffle, combineX86ShufflesRecursively,
// combineX86ShuffleChain, combineX86ShufflesConstants, matchUnaryShuffle, matchUnaryPermuteShuffle,
// matchBinaryShuffle, matchBinaryPermuteShuffle, matchShuffleWithUNPCK, matchShuffleAsShift, matchShuffleWithSHUFPD,
// matchShuffleAsByteRotate, matchShuffleAsElementRotate, getTargetShuffleMask, getTargetShuffleAndZeroables,
// getFauxShuffleMask, getTargetShuffleInputs, resolveTargetShuffleInputsAndMask, resolveTargetShuffleFromZeroables,
// resolveZeroablesFromTargetShuffle, getTargetConstantBitsFromNode, isTargetShuffleEquivalent, IsElementEquivalent,
// isRepeatedShuffleMask, isRepeatedTargetShuffleMask, canWidenShuffleElements, scaleShuffleElements, getConstVector,
// getSHUFPDImm, the isUndef*/isSequential* mask predicates),
// llvm/lib/Target/X86/MCTargetDesc/X86ShuffleDecode.cpp (the Decode*Mask procedures used below) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (isSplatValue).
//
// Scope: 128-bit roots on SSE2/SSE3 subtargets (every ::run test). With SSSE3 or later the combine is not run at
// all (PSHUFB, PALIGNR, BLENDI, INSERTPS and the extension matches of matchUnaryShuffle are not ported; the
// lowering in xl_vector.jai fails loudly on SSE4.1+ anyway). A missing fold only costs code quality:
// - getFauxShuffleMask: VECTOR_SHUFFLE, AND/ANDNP by constant bytes, OR of zero-blended shuffles,
//   SCALAR_TO_VECTOR / INSERT_VECTOR_ELT / PINSRW (zero insert and extract-insert), SHL/SRL and VSHLI/VSRLI by
//   whole bytes, ZERO/ANY_EXTEND(_VECTOR_INREG). Not ported (return "no shuffle"): PACKSS/PACKUS, VSELECT/BLENDV,
//   SIGN_EXTEND_VECTOR_INREG, ROTL/ROTR, CONCAT_VECTORS/INSERT_SUBVECTOR (no wider vectors), VBROADCAST.
// - SimplifyMultipleUseDemandedVectorElts on the combined inputs and canonicalizeShuffleMaskWithHorizOp (HADD/HSUB
//   are SSE3 nodes we never create) are not ported; matchShuffleWithPACK and the PACKUS/PACKSS v4i32 forms of
//   matchBinaryShuffle are not ported.
// - The DAG queries are conservative where our analyses are smaller than LLVM's: MaskedVectorIsZero uses
//   constant bits and the splat known bits of sd_vector_known_bits, isGuaranteedNotToBeUndefOrPoison is true only
//   for constants without undef lanes.
//
// Masks are temp-allocated [..] s32 with LLVM's sentinels (XL_SM_UNDEF -1, XL_SM_ZERO -2). Masks have at most 16
// elements here, so the APInt element masks of LLVM are u64 bit masks.

XL_SM_UNDEF :: -1;
XL_SM_ZERO :: -2;
XL_MAX_SHUFFLE_COMBINE_DEPTH :: 8;   // X86::MaxShuffleCombineDepth
XL_SD_MAX_RECURSION_DEPTH :: 6;      // SelectionDAG::MaxRecursionDepth

// ---------------------------------------------------------------- mask predicates

xl_sm_undef_or_zero :: inline (m: s32) -> bool { return m == XL_SM_UNDEF || m == XL_SM_ZERO; }
xl_sm_in_range :: inline (m: s32, lo: s32, hi: s32) -> bool { return m >= lo && m < hi; }
xl_sm_undef_or_equal :: inline (m: s32, v: s32) -> bool { return m == XL_SM_UNDEF || m == v; }
xl_sm_undef_or_in_range :: inline (m: s32, lo: s32, hi: s32) -> bool { return m == XL_SM_UNDEF || xl_sm_in_range(m, lo, hi); }
xl_sm_all_undef_or_in_range :: (mask: [] s32, lo: s32, hi: s32) -> bool { for mask if !xl_sm_undef_or_in_range(it, lo, hi) return false; return true; }
xl_sm_all_undef_or_zero_or_in_range :: (mask: [] s32, lo: s32, hi: s32) -> bool {
    for mask if !xl_sm_undef_or_zero(it) && !xl_sm_in_range(it, lo, hi) return false;
    return true;
}
xl_sm_any_zero :: (mask: [] s32) -> bool { for mask if it == XL_SM_ZERO return true; return false; }
xl_sm_undef_in_range :: (mask: [] s32, pos: s64, size: s64) -> bool { for i: pos..pos + size - 1 if mask[i] != XL_SM_UNDEF return false; return true; }
xl_sm_undef_or_zero_in_range :: (mask: [] s32, pos: s64, size: s64) -> bool { for i: pos..pos + size - 1 if !xl_sm_undef_or_zero(mask[i]) return false; return true; }
xl_sm_undef_or_equal_in_range :: (mask: [] s32, v: s32, pos: s64, size: s64) -> bool { for i: pos..pos + size - 1 if !xl_sm_undef_or_equal(mask[i], v) return false; return true; }
// isSequentialOrUndefInRange
xl_sm_sequential_or_undef :: (mask: [] s32, pos: s64, size: s64, low_in: s32, step: s32 = 1) -> bool {
    low := low_in;
    for i: pos..pos + size - 1 { if !xl_sm_undef_or_equal(mask[i], low) return false; low += step; }
    return true;
}
// isSequentialOrUndefOrZeroInRange
xl_sm_sequential_or_undef_or_zero :: (mask: [] s32, pos: s64, size: s64, low_in: s32, step: s32 = 1) -> bool {
    low := low_in;
    for i: pos..pos + size - 1 { if !xl_sm_undef_or_zero(mask[i]) && mask[i] != low return false; low += step; }
    return true;
}
xl_sm_push :: inline (m: *[..] s32, v: s64) { array_add(m, cast(s32) v); }
xl_sm_copy :: (m: [] s32) -> [..] s32 { r: [..] s32; r.allocator = temp; array_copy(*r, m); return r; }
xl_sm_new :: (n: s64, v: s32) -> [..] s32 { r: [..] s32; r.allocator = temp; array_resize(*r, n, false); for * r it.* = v; return r; }
xl_sm_equal :: (a: [] s32, b: [] s32) -> bool { if a.count != b.count return false; for a if it != b[it_index] return false; return true; }
xl_sm_log2 :: (x: s64) -> s64 { assert(x > 0 && (x & (x - 1)) == 0, "Non-power-of-2 shuffle mask sizes"); r := 0; while (x >> cast(u64) r) > 1 r += 1; return r; }
xl_popcount :: (x: u64) -> s64 { n := 0; y := x; while y { y &= y - 1; n += 1; } return n; }
xl_bit :: inline (i: s64) -> u64 { return (cast(u64) 1) << cast(u64) i; }
xl_low_bits :: inline (n: s64) -> u64 { if n >= 64 return ~cast(u64) 0; return xl_bit(n) - 1; }

// ShuffleVectorSDNode::commuteMask (sentinels stay)
xl_sm_commute :: (m: [] s32) {
    n := cast(s32) m.count;
    for * m { if it.* < 0 continue; if it.* >= n it.* -= n; else it.* += n; }
}

// narrowShuffleMaskElts (llvm/lib/Analysis/VectorUtils.cpp)
xl_sm_narrow :: (scale: s64, mask: [] s32) -> [..] s32 {
    r: [..] s32; r.allocator = temp;
    if scale == 1 { array_copy(*r, mask); return r; }
    for m: mask {
        for s: 0..scale - 1 {
            if m >= 0 array_add(*r, cast(s32) (scale * m + s));
            else array_add(*r, m);
        }
    }
    return r;
}

// canWidenShuffleElements (target masks: SM_SentinelZero spreads across both lanes)
xl_sm_can_widen :: (mask: [] s32) -> bool, [..] s32 {
    w: [..] s32; w.allocator = temp;
    if mask.count % 2 != 0 return false, w;
    array_resize(*w, mask.count / 2, false);
    for k: 0..mask.count / 2 - 1 {
        i := 2 * k;
        m0 := mask[i]; m1 := mask[i + 1];
        if m0 == XL_SM_UNDEF && m1 == XL_SM_UNDEF { w[i / 2] = XL_SM_UNDEF; continue; }
        if m0 == XL_SM_UNDEF && m1 >= 0 && (m1 % 2) == 1 { w[i / 2] = m1 / 2; continue; }
        if m1 == XL_SM_UNDEF && m0 >= 0 && (m0 % 2) == 0 { w[i / 2] = m0 / 2; continue; }
        if m0 == XL_SM_ZERO || m1 == XL_SM_ZERO {
            if xl_sm_undef_or_zero(m0) && xl_sm_undef_or_zero(m1) { w[i / 2] = XL_SM_ZERO; continue; }
            return false, w;
        }
        if m0 != XL_SM_UNDEF && (m0 % 2) == 0 && m0 + 1 == m1 { w[i / 2] = m0 / 2; continue; }
        return false, w;
    }
    return true, w;
}

// scaleShuffleElements
xl_sm_scale :: (mask: [] s32, num_dst: s64) -> bool, [..] s32 {
    if num_dst >= mask.count return true, xl_sm_narrow(num_dst / mask.count, mask);
    ok, scaled := xl_sm_can_widen(mask);
    if !ok return false, scaled;
    while scaled.count > num_dst {
        ok2, w := xl_sm_can_widen(scaled);
        if !ok2 return false, w;
        scaled = w;
    }
    return true, scaled;
}

// isLaneCrossingShuffleMask(128, ...)
xl_sm_is_128_lane_crossing :: (scalar_bits: s64, mask: [] s32) -> bool {
    lane := 128 / scalar_bits;
    size := mask.count;
    for m, i: mask if m >= 0 && (m % size) / lane != i / lane return true;
    return false;
}

// isRepeatedShuffleMask(LaneSizeInBits, VT, Mask, RepeatedMask) (sentinel-free masks; zero sentinels fail)
xl_sm_repeated :: (lane_bits: s64, scalar_bits: s64, mask: [] s32) -> bool, [..] s32 {
    lane := lane_bits / scalar_bits;
    rep := xl_sm_new(lane, -1);
    size := cast(s32) mask.count;
    for m, i: mask {
        if m < 0 { if m != XL_SM_UNDEF return false, rep; continue; }
        if (m % size) / lane != i / lane return false, rep;
        local := ifx m < size then m % cast(s32) lane else m % cast(s32) lane + cast(s32) lane;
        if rep[i % lane] < 0 rep[i % lane] = local;
        else if rep[i % lane] != local return false, rep;
    }
    return true, rep;
}

// isRepeatedTargetShuffleMask (respects SM_SentinelZero)
xl_sm_repeated_target :: (lane_bits: s64, elt_bits: s64, mask: [] s32) -> bool, [..] s32 {
    lane := lane_bits / elt_bits;
    rep := xl_sm_new(lane, XL_SM_UNDEF);
    size := cast(s32) mask.count;
    for m, i: mask {
        if m == XL_SM_UNDEF continue;
        if m == XL_SM_ZERO {
            if !xl_sm_undef_or_zero(rep[i % lane]) return false, rep;
            rep[i % lane] = XL_SM_ZERO;
            continue;
        }
        if (m % size) / lane != i / lane return false, rep;
        lane_m := m / size;
        local := (m % cast(s32) lane) + (lane_m * cast(s32) lane);
        if rep[i % lane] == XL_SM_UNDEF rep[i % lane] = local;
        else if rep[i % lane] != local return false, rep;
    }
    return true, rep;
}

// getV4X86ShuffleImm (sentinel-free 4-element mask)
xl_v4_shuffle_imm :: (mask: [] s32) -> u64 {
    first := -1;
    for mask if it >= 0 { first = it; break; }
    assert(first >= 0, "All undef shuffle mask");
    all_same := true;
    for mask if it >= 0 && it != first all_same = false;
    f := cast(u64) first;
    if all_same return (f << 6) | (f << 4) | (f << 2) | f;
    imm: u64 = 0;
    for i: 0..3 imm |= (cast(u64) (ifx mask[i] < 0 then cast(s32) i else mask[i])) << cast(u64) (2 * i);
    return imm;
}

// getSHUFPDImm
xl_shufpd_imm :: (mask: [] s32) -> u64 {
    first := -1;
    for mask if it >= 0 { first = it; break; }
    assert(first >= 0, "All undef shuffle mask");
    all_same := true; count := 0;
    for mask { if it >= 0 && it != first all_same = false; if it == first count += 1; }
    imm: u64 = 0;
    if all_same && count > 1 {
        for i: 0..mask.count - 1 imm |= (cast(u64) first) << cast(u64) i;
        return imm;
    }
    for m, i: mask imm |= (cast(u64) (ifx m < 0 then cast(s32) (i & 1) else m)) << cast(u64) i;
    return imm;
}

// createUnpackShuffleMask (128-bit vectors: one lane)
xl_create_unpack_mask :: (n: s32, lo: bool, unary: bool) -> [..] s32 {
    m: [..] s32; m.allocator = temp;
    for i: 0..n - 1 {
        pos := (i / 2) + (ifx lo then 0 else n / 2);
        pos += ifx unary then 0 else (n * (i % 2));
        array_add(*m, pos);
    }
    return m;
}

// ---------------------------------------------------------------- DAG helpers

xl_peek_bitcasts :: (dag: *Sel_Dag, v_in: SDValue) -> SDValue {
    v := v_in;
    while sd_vopc(dag, v) == ISD.BITCAST v = sd_op(dag, v.node, 0);
    return v;
}
// peekThroughOneUseBitcasts
xl_peek_one_use_bitcasts :: (dag: *Sel_Dag, v_in: SDValue) -> SDValue {
    v := v_in;
    while sd_vopc(dag, v) == ISD.BITCAST && sd_value_has_one_use(dag, v) v = sd_op(dag, v.node, 0);
    return v;
}
xl_value_bits :: inline (dag: *Sel_Dag, v: SDValue) -> s64 { return cast(s64) mvt_size_in_bits(sd_vt(dag, v)); }
xl_scalar_value_bits :: inline (dag: *Sel_Dag, v: SDValue) -> s64 { return cast(s64) mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, v))); }
xl_num_elts :: inline (dag: *Sel_Dag, v: SDValue) -> s64 { return cast(s64) mvt_vector_num_elements(sd_vt(dag, v)); }
xl_imm_operand :: inline (dag: *Sel_Dag, n: u32, i: u32) -> u64 { return dag.n_aux[sd_op(dag, n, i).node]; }

// SDNode::areOnlyUsersOf(Nodes, N): every user of N is in Nodes
xl_are_only_users_of :: (dag: *Sel_Dag, nodes: [] u32, n: u32) -> bool {
    seen := false;
    for u: sd_users(dag, n) {
        if u == SD_NULL_NODE continue;
        if !array_find(nodes, u) return false;
        seen = true;
    }
    return seen;
}

// isTargetShuffle
xl_is_target_shuffle :: (opc: u32) -> bool {
    if opc == {
      case X86ISD.BLENDI; #through; case X86ISD.PSHUFB; #through; case X86ISD.PSHUFD; #through;
      case X86ISD.PSHUFHW; #through; case X86ISD.PSHUFLW; #through; case X86ISD.SHUFP; #through;
      case X86ISD.INSERTPS; #through; case X86ISD.EXTRQI; #through; case X86ISD.INSERTQI; #through;
      case X86ISD.VALIGN; #through; case X86ISD.PALIGNR; #through; case X86ISD.VSHLDQ; #through;
      case X86ISD.VSRLDQ; #through; case X86ISD.MOVLHPS; #through; case X86ISD.MOVHLPS; #through;
      case X86ISD.MOVSHDUP; #through; case X86ISD.MOVSLDUP; #through; case X86ISD.MOVDDUP; #through;
      case X86ISD.MOVSS; #through; case X86ISD.MOVSD; #through; case X86ISD.MOVSH; #through;
      case X86ISD.UNPCKL; #through; case X86ISD.UNPCKH; #through; case X86ISD.VBROADCAST; #through;
      case X86ISD.VPERMILPI; #through; case X86ISD.VPERMILPV; #through; case X86ISD.VPERM2X128; #through;
      case X86ISD.SHUF128; #through; case X86ISD.VPERMIL2; #through; case X86ISD.VPERMI; #through;
      case X86ISD.VPPERM; #through; case X86ISD.VPERMV; #through; case X86ISD.VPERMV3; #through;
      case X86ISD.VZEXT_MOVL; #through; case X86ISD.COMPRESS; #through; case X86ISD.EXPAND;
        return true;
    }
    return false;
}

// isTargetShuffleVariableMask
xl_is_target_shuffle_variable_mask :: (opc: u32) -> bool {
    if opc == {
      case X86ISD.PSHUFB; #through; case X86ISD.VPERMILPV; #through; case X86ISD.VPERMIL2; #through;
      case X86ISD.VPPERM; #through; case X86ISD.VPERMV; #through; case X86ISD.VPERMV3; #through;
      case ISD.OR; #through; case ISD.AND; #through; case X86ISD.ANDNP;
        return true;
    }
    return false;
}

// ---------------------------------------------------------------- constant bits

// getTargetConstantFromNode / getTargetConstantFromBasePtr: the IR constant a normal load reads from the constant
// pool at offset 0 (NONE if it isn't one)
xl_target_constant_from_node :: (dag: *Sel_Dag, v_in: SDValue) -> Value_Id {
    v := xl_peek_bitcasts(dag, v_in);
    if sd_vopc(dag, v) != ISD.LOAD || v.res != 0 return NONE;
    if sd_load_ext_type(dag, v.node) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, v.node) != 0 return NONE;
    ptr := sd_op(dag, v.node, 1);
    po := sd_vopc(dag, ptr);
    if po == X86ISD.Wrapper || po == X86ISD.WrapperRIP ptr = sd_op(dag, ptr.node, 0);
    if !xl_is_cp_node(dag, ptr.node) || sd_cp_offset(dag, ptr.node) != 0 return NONE;
    return sd_cp_value(dag, ptr.node);
}

// The raw bits of a constant of at most 128 bits, as a bit string with an undef bit string beside it.
Xl_Raw_Bits :: struct { bits: [2] u64; undef: [2] u64; }
xl_raw_insert :: (r: *Xl_Raw_Bits, v: u64, width: s64, offset: s64) {
    m := xl_low_bits(width);
    w := offset / 64; s := cast(u64) (offset % 64);
    r.bits[w] |= (v & m) << s;
    if s != 0 && s + cast(u64) width > 64 r.bits[w + 1] |= (v & m) >> (64 - s);
}
xl_raw_set_undef :: (r: *Xl_Raw_Bits, width: s64, offset: s64) {
    for b: offset..offset + width - 1 r.undef[b / 64] |= xl_bit(b % 64);
}
xl_raw_extract :: (a: [2] u64, width: s64, offset: s64) -> u64 {
    w := offset / 64; s := cast(u64) (offset % 64);
    v := a[w] >> s;
    if s != 0 && s + cast(u64) width > 64 v |= a[w + 1] << (64 - s);
    return v & xl_low_bits(width);
}

// The bits of one element of an IR constant (CollectConstantBits on Cst->getAggregateElement(i)):
// ok false if it can't be decoded, undef true for an undef element.
xl_ir_constant_elt_bits :: (c: Value_Id, i: s64, ebits: s64) -> (ok: bool, undef: bool, bits: u64) {
    k := vkind(c);
    if k == .C_UNDEF || k == .C_POISON return true, true, 0;
    if k == .C_ZERO return true, false, 0;
    if k == .C_DATA return true, false, const_data_elt(c, cast(u64) i) & xl_low_bits(ebits);
    if k == .C_INT { if ebits > 64 return false, false, 0; return true, false, const_int_zext(c) & xl_low_bits(ebits); }   // splat
    if k == .C_FP { if ebits > 64 return false, false, 0; return true, false, const_fp_value(c)[0] & xl_low_bits(ebits); }
    if k == .C_VECTOR {
        e := op(c, cast(u32) i);
        ek := vkind(e);
        if ek == .C_UNDEF || ek == .C_POISON return true, true, 0;
        if ek == .C_ZERO return true, false, 0;
        if ek == .C_INT && ebits <= 64 return true, false, const_int_zext(e) & xl_low_bits(ebits);
        if ek == .C_FP && ebits <= 64 return true, false, const_fp_value(e)[0] & xl_low_bits(ebits);
    }
    return false, false, 0;
}

// getTargetConstantBitsFromNode: the constant bits of Op split into elements of elt_bits (at most 64 bits).
// Returns ok, the undef element mask and the element bits (temp).
xl_get_target_constant_bits :: (dag: *Sel_Dag, op_in: SDValue, elt_bits: s64, allow_whole_undefs := true, allow_partial_undefs := false) -> (ok: bool, undefs: u64, elts: [] u64) {
    op := xl_peek_bitcasts(dag, op_in);
    vt := sd_vt(dag, op);
    size := cast(s64) mvt_size_in_bits(vt);
    if elt_bits <= 0 || elt_bits > 64 || size > 128 || size % elt_bits != 0 return false, 0, .[];
    num_elts := size / elt_bits;

    // CastBitData: the source elements (src_bits wide, src_count of them) to elements of elt_bits
    cast_bit_data :: (raw: Xl_Raw_Bits, src_undef: u64, src_count: s64, src_bits: s64, num_elts: s64, elt_bits: s64, aw: bool, ap: bool) -> (bool, u64, [] u64) {
        if src_undef != 0 && !(aw || ap) return false, 0, .[];
        elts := NewArray(num_elts, u64,, allocator = temp);
        undefs: u64 = 0;
        if src_count == num_elts {
            for i: 0..num_elts - 1 elts[i] = xl_raw_extract(raw.bits, elt_bits, i * elt_bits);
            return true, src_undef, elts;
        }
        for i: 0..num_elts - 1 {
            u := xl_raw_extract(raw.undef, elt_bits, i * elt_bits);
            if u == xl_low_bits(elt_bits) {
                if !aw return false, 0, .[];
                undefs |= xl_bit(i);
                continue;
            }
            if u != 0 && !ap return false, 0, .[];
            elts[i] = xl_raw_extract(raw.bits, elt_bits, i * elt_bits);
        }
        return true, undefs, elts;
    }

    raw: Xl_Raw_Bits;
    o := sd_vopc(dag, op);
    // Handle UNDEFs.
    if o == ISD.UNDEF || o == ISD.POISON {
        xl_raw_set_undef(*raw, size, 0);
        { r_ok, r_u, r_e := cast_bit_data(raw, xl_low_bits(num_elts), num_elts, elt_bits, num_elts, elt_bits, allow_whole_undefs, allow_partial_undefs); return r_ok, r_u, r_e; }
    }
    // Extract scalar constant bits.
    if o == ISD.Constant || o == ISD.TargetConstant {
        if size > 64 return false, 0, .[];
        xl_raw_insert(*raw, dag.n_aux[op.node], size, 0);
        { r_ok, r_u, r_e := cast_bit_data(raw, 0, 1, size, num_elts, elt_bits, allow_whole_undefs, allow_partial_undefs); return r_ok, r_u, r_e; }
    }
    if o == ISD.ConstantFP || o == ISD.TargetConstantFP {
        if size > 64 return false, 0, .[];
        c := sd_const_fp_value(dag, op.node);
        b: u64 = 0;
        if vkind(c) == .C_FP b = const_fp_value(c)[0];
        else if vkind(c) != .C_ZERO return false, 0, .[];
        xl_raw_insert(*raw, b, size, 0);
        { r_ok, r_u, r_e := cast_bit_data(raw, 0, 1, size, num_elts, elt_bits, allow_whole_undefs, allow_partial_undefs); return r_ok, r_u, r_e; }
    }
    // Extract constant bits from build vector (BuildVectorSDNode::getConstantRawBits).
    if o == ISD.BUILD_VECTOR {
        src_bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
        n := cast(s64) sd_nops(dag, op.node);
        src_undef: u64 = 0;
        all_const := true;
        for i: 0..n - 1 {
            e := sd_op(dag, op.node, cast(u32) i);
            eo := sd_vopc(dag, e);
            if eo == ISD.UNDEF || eo == ISD.POISON { src_undef |= xl_bit(i); xl_raw_set_undef(*raw, src_bits, i * src_bits); continue; }
            if eo == ISD.Constant { xl_raw_insert(*raw, dag.n_aux[e.node], src_bits, i * src_bits); continue; }
            if eo == ISD.ConstantFP {
                c := sd_const_fp_value(dag, e.node);
                if vkind(c) == .C_FP xl_raw_insert(*raw, const_fp_value(c)[0], src_bits, i * src_bits);
                else if vkind(c) != .C_ZERO { all_const = false; break; }
                continue;
            }
            all_const = false; break;
        }
        if all_const { r_ok, r_u, r_e := cast_bit_data(raw, src_undef, n, src_bits, num_elts, elt_bits, allow_whole_undefs, allow_partial_undefs); return r_ok, r_u, r_e; }
    }
    // Extract constant bits from constant pool vector.
    cst := xl_target_constant_from_node(dag, op);
    if cst != NONE {
        ct := vtype(cst);
        if type_kind(ct) != .VECTOR return false, 0, .[];
        et := scalar_type(ct);
        src_bits := cast(s64) type_bits(et);
        cst_size := src_bits * cast(s64) type_count(ct);
        if cst_size % size != 0 || size % src_bits != 0 return false, 0, .[];
        ek := type_kind(et);
        if ek != .INT && ek != .FLOAT && ek != .DOUBLE && ek != .HALF return false, 0, .[];
        num_src := size / src_bits;
        src_undef: u64 = 0;
        for i: 0..num_src - 1 {
            ok, u, b := xl_ir_constant_elt_bits(cst, i, src_bits);
            if !ok return false, 0, .[];
            if u { src_undef |= xl_bit(i); xl_raw_set_undef(*raw, src_bits, i * src_bits); continue; }
            xl_raw_insert(*raw, b, src_bits, i * src_bits);
        }
        { r_ok, r_u, r_e := cast_bit_data(raw, src_undef, num_src, src_bits, num_elts, elt_bits, allow_whole_undefs, allow_partial_undefs); return r_ok, r_u, r_e; }
    }
    // Extract a rematerialized scalar constant insertion.
    if o == X86ISD.VZEXT_MOVL {
        s := sd_op(dag, op.node, 0);
        if sd_vopc(dag, s) == ISD.SCALAR_TO_VECTOR && sd_vopc(dag, sd_op(dag, s.node, 0)) == ISD.Constant {
            src_bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
            num_src := size / src_bits;
            xl_raw_insert(*raw, dag.n_aux[sd_op(dag, s.node, 0).node], src_bits, 0);
            { r_ok, r_u, r_e := cast_bit_data(raw, 0, num_src, src_bits, num_elts, elt_bits, allow_whole_undefs, allow_partial_undefs); return r_ok, r_u, r_e; }
        }
    }
    // (INSERT_SUBVECTOR, EXTRACT_SUBVECTOR, the broadcast loads and the target shuffle cases: not ported)
    return false, 0, .[];
}

// getConstVector(Bits, Undefs, VT): FP elements become ConstantFP of the raw bits
xl_get_const_vector :: (dag: *Sel_Dag, bits: [] u64, undefs: u64, vt: MVT) -> SDValue {
    evt := mvt_vector_element_type(vt);
    ops := NewArray(bits.count, SDValue,, allocator = temp);
    for b, i: bits {
        if undefs & xl_bit(i) { ops[i] = sd_get_undef(dag, evt); continue; }
        if mvt_is_floating_point(evt) {
            w: [1] u64 = .[b];
            ops[i] = sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(evt), w), evt);
        } else ops[i] = sd_get_constant(dag, b, evt);
    }
    return sd_get_build_vector(dag, vt, ops);
}

// SelectionDAG::MaskedVectorIsZero (conservative: constant elements, or splat known bits)
xl_masked_vector_is_zero :: (dag: *Sel_Dag, v: SDValue, demanded: u64) -> bool {
    if demanded == 0 return true;
    vt := sd_vt(dag, v);
    if !mvt_is_vector(vt) return false;
    ne := cast(s64) mvt_vector_num_elements(vt);
    ebits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
    ok, undefs, elts := xl_get_target_constant_bits(dag, v, ebits, true, false);
    if ok {
        // (computeKnownBits of an undef element knows nothing)
        for i: 0..ne - 1 if demanded & xl_bit(i) { if (undefs & xl_bit(i)) || elts[i] != 0 return false; }
        return true;
    }
    if mvt_is_integer(vt) {
        k := sd_vector_known_bits(dag, v);
        return k.bits != 0 && k.zero == kb_mask(k.bits);
    }
    return false;
}

// SelectionDAG::isGuaranteedNotToBeUndefOrPoison(V, DemandedElts) (conservative: constants only)
xl_not_undef_or_poison :: (dag: *Sel_Dag, v: SDValue, demanded: u64) -> bool {
    vt := sd_vt(dag, v);
    ebits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
    ok, undefs, elts := xl_get_target_constant_bits(dag, v, ebits, true, false);
    return ok && (undefs & demanded) == 0;
}

// SelectionDAG::isSplatValue(V, DemandedElts, UndefElts) (no target nodes: VBROADCAST and the X86 shifts of a
// splat are not created on SSE2)
xl_is_splat_value_demanded :: (dag: *Sel_Dag, v: SDValue, demanded: u64, undef_elts: *u64, depth := 0) -> bool {
    if demanded == 0 return false;
    if depth >= XL_SD_MAX_RECURSION_DEPTH return false;
    opc := sd_vopc(dag, v);
    vt := sd_vt(dag, v);
    if opc == {
      case ISD.ADD; #through; case ISD.SUB; #through; case ISD.AND; #through; case ISD.XOR; #through; case ISD.OR;
        ul: u64; ur: u64;
        if xl_is_splat_value_demanded(dag, sd_op(dag, v.node, 0), demanded, *ul, depth + 1) &&
           xl_is_splat_value_demanded(dag, sd_op(dag, v.node, 1), demanded, *ur, depth + 1) &&
           (demanded & ul) == (demanded & ur) {
            undef_elts.* = ul | ur;
            return true;
        }
        return false;
      case ISD.ABS; #through; case ISD.TRUNCATE; #through; case ISD.SIGN_EXTEND; #through; case ISD.ZERO_EXTEND;
        return xl_is_splat_value_demanded(dag, sd_op(dag, v.node, 0), demanded, undef_elts, depth + 1);
    }
    if !mvt_is_vector(vt) return false;
    ne := cast(s64) mvt_vector_num_elements(vt);
    undef_elts.* = 0;
    if opc == {
      case ISD.BUILD_VECTOR;
        scl := SD_NULL;
        for i: 0..ne - 1 {
            o := sd_op(dag, v.node, cast(u32) i);
            if sd_is_undef(dag, o) { undef_elts.* |= xl_bit(i); continue; }
            if !(demanded & xl_bit(i)) continue;
            if !sd_is_null(scl) && !(scl == o) return false;
            scl = o;
        }
        return true;
      case ISD.VECTOR_SHUFFLE;
        dl: u64 = 0; dr: u64 = 0;
        mask := sd_shuffle_mask(dag, v.node);
        for i: 0..ne - 1 {
            m := mask[i];
            if m < 0 { undef_elts.* |= xl_bit(i); continue; }
            if !(demanded & xl_bit(i)) continue;
            if m < ne dl |= xl_bit(m); else dr |= xl_bit(m - ne);
        }
        if (dl == 0 && dr == 0) || (dl != 0 && dr != 0) return false;
        check :: (dag: *Sel_Dag, src: SDValue, elts: u64, depth: s64) -> bool {
            if xl_popcount(elts) == 1 return true;
            su: u64;
            return xl_is_splat_value_demanded(dag, src, elts, *su, depth + 1) && (elts & su) == 0;
        }
        if dl != 0 return check(dag, sd_op(dag, v.node, 0), dl, depth);
        return check(dag, sd_op(dag, v.node, 1), dr, depth);
      case ISD.ANY_EXTEND_VECTOR_INREG; #through; case ISD.SIGN_EXTEND_VECTOR_INREG; #through; case ISD.ZERO_EXTEND_VECTOR_INREG;
        src := sd_op(dag, v.node, 0);
        nse := xl_num_elts(dag, src);
        su: u64;
        if xl_is_splat_value_demanded(dag, src, demanded & xl_low_bits(nse), *su, depth + 1) {
            undef_elts.* = su & xl_low_bits(ne);
            return true;
        }
      case ISD.BITCAST;
        src := sd_op(dag, v.node, 0);
        svt := sd_vt(dag, src);
        if !mvt_is_vector(svt) || !mvt_is_integer(svt) || !mvt_is_integer(vt) return false;
        sbw := cast(s64) mvt_size_in_bits(mvt_vector_element_type(svt));
        bw := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
        if bw % sbw == 0 {
            scale := bw / sbw;
            nse := cast(s64) mvt_vector_num_elements(svt);
            scaled := xl_scale_bit_mask(demanded, ne, nse);
            for i: 0..scale - 1 {
                sub: u64 = 0;
                j := i; while j < nse { sub |= xl_bit(j); j += scale; }
                sub &= scaled;
                su: u64;
                if !xl_is_splat_value_demanded(dag, src, sub, *su, depth + 1) return false;
                if su != 0 return false;
            }
            return true;
        }
    }
    return false;
}
xl_is_splat_value :: (dag: *Sel_Dag, v: SDValue, allow_undefs: bool) -> bool {
    ne := xl_num_elts(dag, v);
    u: u64;
    return xl_is_splat_value_demanded(dag, v, xl_low_bits(ne), *u) && (allow_undefs || u == 0);
}

// APIntOps::ScaleBitMask (MatchAllBits = false)
xl_scale_bit_mask :: (a: u64, src_width: s64, new_width: s64) -> u64 {
    if src_width == new_width return a;
    r: u64 = 0;
    if new_width > src_width {
        scale := new_width / src_width;
        for i: 0..src_width - 1 if a & xl_bit(i) r |= xl_low_bits(scale) << cast(u64) (i * scale);
    } else {
        scale := src_width / new_width;
        for i: 0..new_width - 1 if (a >> cast(u64) (i * scale)) & xl_low_bits(scale) r |= xl_bit(i);
    }
    return r;
}

// ---------------------------------------------------------------- target shuffle masks

// getTargetShuffleMask (the opcodes we can meet on SSE2/SSE3; the others decode nothing)
xl_get_target_shuffle_mask :: (dag: *Sel_Dag, v: SDValue, allow_sentinel_zero: bool) -> (ok: bool, mask: [..] s32, ops: [..] SDValue, is_unary: bool) {
    mask: [..] s32; mask.allocator = temp;
    ops: [..] SDValue; ops.allocator = temp;
    n := v.node;
    opc := sd_opc(dag, n);
    if !xl_is_target_shuffle(opc) return false, mask, ops, false;
    vt := sd_node_vt(dag, n, 0);
    ne := cast(s32) mvt_vector_num_elements(vt);
    ebits := cast(s32) mvt_size_in_bits(mvt_vector_element_type(vt));
    is_unary := false; fake_unary := false;
    same01 := sd_nops(dag, n) >= 2 && sd_op(dag, n, 0) == sd_op(dag, n, 1);
    imm0 := xl_imm_operand(dag, n, cast(u32) sd_nops(dag, n) - 1);
    if opc == {
      case X86ISD.BLENDI;
        im := imm0;
        for i: 0..ne - 1 xl_sm_push(*mask, ifx ((im >> cast(u64) (i % 8)) & 1) != 0 then ne + i else i);
        is_unary = same01; fake_unary = is_unary;
      case X86ISD.SHUFP;
        // DecodeSHUFPMask
        lane_elts := 128 / ebits;
        new_imm := imm0;
        l: s32 = 0;
        while l != ne {
            s: s32 = 0;
            while s != ne * 2 {
                for i: 0..lane_elts / 2 - 1 { xl_sm_push(*mask, cast(s32) (new_imm % cast(u64) lane_elts) + s + l); new_imm /= cast(u64) lane_elts; }
                s += ne;
            }
            if lane_elts == 4 new_imm = imm0;
            l += lane_elts;
        }
        is_unary = same01; fake_unary = is_unary;
      case X86ISD.INSERTPS;
        im := imm0;
        for i: 0..3 xl_sm_push(*mask, i);
        mask[(im >> 4) & 3] = 4 + cast(s32) ((im >> 6) & 3);
        for i: 0..3 if ((im >> cast(u64) i) & 1) != 0 mask[i] = XL_SM_ZERO;
        is_unary = same01; fake_unary = is_unary;
      case X86ISD.UNPCKH; #through; case X86ISD.UNPCKL;
        lo := opc == X86ISD.UNPCKL;
        for i: 0..ne / 2 - 1 {
            e := i + (ifx lo then 0 else ne / 2);
            xl_sm_push(*mask, e); xl_sm_push(*mask, e + ne);
        }
        is_unary = same01; fake_unary = is_unary;
      case X86ISD.MOVHLPS;
        for i: ne / 2..ne - 1 xl_sm_push(*mask, ne + i);
        for i: ne / 2..ne - 1 xl_sm_push(*mask, i);
        is_unary = same01; fake_unary = is_unary;
      case X86ISD.MOVLHPS;
        for i: 0..ne / 2 - 1 xl_sm_push(*mask, i);
        for i: 0..ne / 2 - 1 xl_sm_push(*mask, ne + i);
        is_unary = same01; fake_unary = is_unary;
      case X86ISD.PALIGNR;
        im := cast(s32) imm0;
        for i: 0..15 { base := i + im; if base >= 16 base += ne - 16; xl_sm_push(*mask, base); }
        is_unary = same01; fake_unary = is_unary;
        array_add(*ops, sd_op(dag, n, 1)); array_add(*ops, sd_op(dag, n, 0));
      case X86ISD.VSHLDQ;
        im := cast(s32) imm0;
        for i: 0..15 xl_sm_push(*mask, ifx i >= im then i - im else XL_SM_ZERO);
        is_unary = true;
      case X86ISD.VSRLDQ;
        im := cast(s32) imm0;
        for i: 0..15 { base := i + im; xl_sm_push(*mask, ifx base >= 16 then XL_SM_ZERO else base); }
        is_unary = true;
      case X86ISD.PSHUFD; #through; case X86ISD.VPERMILPI;
        // DecodePSHUFMask (one 128-bit lane)
        splat := (imm0 & 0xff) * 0x01010101;
        for i: 0..ne - 1 { xl_sm_push(*mask, cast(s32) (splat % cast(u64) ne)); splat /= cast(u64) ne; }
        is_unary = true;
      case X86ISD.PSHUFHW;
        im := imm0;
        for i: 0..3 xl_sm_push(*mask, i);
        for i: 4..7 { xl_sm_push(*mask, 4 + cast(s32) (im & 3)); im >>= 2; }
        is_unary = true;
      case X86ISD.PSHUFLW;
        im := imm0;
        for i: 0..3 { xl_sm_push(*mask, cast(s32) (im & 3)); im >>= 2; }
        for i: 4..7 xl_sm_push(*mask, i);
        is_unary = true;
      case X86ISD.VZEXT_MOVL;
        xl_sm_push(*mask, 0);
        for i: 1..ne - 1 xl_sm_push(*mask, XL_SM_ZERO);
        is_unary = true;
      case X86ISD.VBROADCAST;
        if sd_vt(dag, sd_op(dag, n, 0)) != vt return false, mask, ops, false;
        for i: 0..ne - 1 xl_sm_push(*mask, 0);
        is_unary = true;
      case X86ISD.MOVSS; #through; case X86ISD.MOVSD; #through; case X86ISD.MOVSH;
        // DecodeScalarMoveMask (not a load)
        xl_sm_push(*mask, ne);
        for i: 1..ne - 1 xl_sm_push(*mask, i);
      case X86ISD.MOVSLDUP;
        for i: 0..ne / 2 - 1 { xl_sm_push(*mask, 2 * i); xl_sm_push(*mask, 2 * i); }
        is_unary = true;
      case X86ISD.MOVSHDUP;
        for i: 0..ne / 2 - 1 { xl_sm_push(*mask, 2 * i + 1); xl_sm_push(*mask, 2 * i + 1); }
        is_unary = true;
      case X86ISD.MOVDDUP;
        l: s32 = 0;
        while l < ne { xl_sm_push(*mask, l); xl_sm_push(*mask, l); l += 2; }
        is_unary = true;
      case;
        // (PSHUFB, VPERMILPV, VPERMIL2, VPPERM, VPERMV/V3 need the constant mask operand decoded; EXTRQI/INSERTQI,
        //  VALIGN, VPERM2X128, SHUF128, VPERMI, COMPRESS, EXPAND are AVX/SSE4A: none is created here)
        return false, mask, ops, false;
    }
    if mask.count == 0 return false, mask, ops, false;
    if !allow_sentinel_zero && xl_sm_any_zero(mask) return false, mask, ops, false;
    if fake_unary for * mask if it.* >= cast(s32) mask.count it.* -= cast(s32) mask.count;
    if ops.count == 0 {
        array_add(*ops, sd_op(dag, n, 0));
        if !is_unary || fake_unary array_add(*ops, sd_op(dag, n, 1));
    }
    return true, mask, ops, is_unary;
}

// getTargetShuffleAndZeroables
xl_get_target_shuffle_and_zeroables :: (dag: *Sel_Dag, v: SDValue) -> (ok: bool, mask: [..] s32, ops: [..] SDValue, known_undef: u64, known_zero: u64) {
    ok, mask, ops, is_unary := xl_get_target_shuffle_mask(dag, v, true);
    if !ok return false, mask, ops, 0, 0;
    vt := sd_vt(dag, v);
    size := mask.count;
    v1 := ops[0];
    v2 := ifx is_unary then v1 else ops[1];
    ku: u64 = 0; kz: u64 = 0;
    v1 = xl_peek_bitcasts(dag, v1);
    v2 = xl_peek_bitcasts(dag, v2);
    elt_bits := cast(s64) mvt_size_in_bits(vt) / size;
    c_ok: [2] bool; c_undef: [2] u64; c_elts: [2] [] u64;
    c_ok[0], c_undef[0], c_elts[0] = xl_get_target_constant_bits(dag, v1, elt_bits, true, false);
    c_ok[1], c_undef[1], c_elts[1] = xl_get_target_constant_bits(dag, v2, elt_bits, true, false);
    for i: 0..size - 1 {
        m := mask[i];
        if m < 0 {
            if m == XL_SM_UNDEF ku |= xl_bit(i);
            if m == XL_SM_ZERO kz |= xl_bit(i);
            continue;
        }
        src_idx := m / cast(s32) size;
        sv := ifx m < cast(s32) size then v1 else v2;
        mm := m % cast(s32) size;
        // We are referencing an UNDEF input.
        if sd_is_undef(dag, sv) { ku |= xl_bit(i); continue; }
        // SCALAR_TO_VECTOR - only the first element is defined, and the rest UNDEF.
        so := sd_vopc(dag, sv);
        if so == ISD.SCALAR_TO_VECTOR && size % xl_num_elts(dag, sv) == 0 {
            scale := cast(s32) (size / xl_num_elts(dag, sv));
            idx := mm / scale;
            if idx != 0 && !mvt_is_floating_point(vt) ku |= xl_bit(i);
            else if idx == 0 && xl_is_zero_node(dag, sd_op(dag, sv.node, 0)) kz |= xl_bit(i);
            continue;
        }
        // INSERT_SUBVECTOR - to widen vectors we often insert them into UNDEF base vectors.
        if so == ISD.INSERT_SUBVECTOR {
            vec := sd_op(dag, sv.node, 0);
            if sd_is_undef(dag, vec) && size == xl_num_elts(dag, vec) {
                idx := cast(s32) xl_imm_operand(dag, sv.node, 2);
                nsub := cast(s32) xl_num_elts(dag, sd_op(dag, sv.node, 1));
                if mm < idx || idx + nsub <= mm ku |= xl_bit(i);
            }
            continue;
        }
        // Attempt to extract from the source's constant bits.
        if c_ok[src_idx] {
            if c_undef[src_idx] & xl_bit(mm) ku |= xl_bit(i);
            else if c_elts[src_idx][mm] == 0 kz |= xl_bit(i);
        }
    }
    return true, mask, ops, ku, kz;
}

// resolveTargetShuffleFromZeroables
xl_resolve_from_zeroables :: (mask: [] s32, known_undef: u64, known_zero: u64, resolve_zeros := true) {
    for i: 0..mask.count - 1 {
        if known_undef & xl_bit(i) mask[i] = XL_SM_UNDEF;
        else if resolve_zeros && (known_zero & xl_bit(i)) mask[i] = XL_SM_ZERO;
    }
}
// resolveZeroablesFromTargetShuffle
xl_zeroables_from_mask :: (mask: [] s32) -> (known_undef: u64, known_zero: u64) {
    ku: u64 = 0; kz: u64 = 0;
    for m, i: mask { if m == XL_SM_UNDEF ku |= xl_bit(i); if m == XL_SM_ZERO kz |= xl_bit(i); }
    return ku, kz;
}

// getFauxShuffleMask (the cases listed at the top of the file)
xl_get_faux_shuffle_mask :: (c: *Xl_Combiner, v: SDValue, demanded: u64, depth: s64, resolve_known_elts: bool) -> (ok: bool, mask: [..] s32, ops: [..] SDValue) {
    dag := c.dag;
    mask: [..] s32; mask.allocator = temp;
    ops: [..] SDValue; ops.allocator = temp;
    n := v.node;
    vt := sd_vt(dag, v);
    ne := cast(s32) mvt_vector_num_elements(vt);
    size_bits := cast(s32) mvt_size_in_bits(vt);
    bits_per_elt := cast(s32) mvt_size_in_bits(mvt_vector_element_type(vt));
    if bits_per_elt % 8 != 0 || size_bits % 8 != 0 return false, mask, ops;
    size_bytes := size_bits / 8;
    bytes_per_elt := bits_per_elt / 8;
    opc := sd_opc(dag, n);
    if opc == {
      case ISD.VECTOR_SHUFFLE;
        sm := sd_shuffle_mask(dag, n);
        if !xl_sm_all_undef_or_in_range(sm, 0, 2 * ne) return false, mask, ops;
        array_copy(*mask, sm);
        array_add(*ops, sd_op(dag, n, 0)); array_add(*ops, sd_op(dag, n, 1));
        return true, mask, ops;
      case ISD.AND; #through; case X86ISD.ANDNP;
        // Attempt to decode as a per-byte mask.
        is_andn := opc == X86ISD.ANDNP;
        zero_mask: u64 = ifx is_andn then cast(u64) 255 else 0;
        ok, undefs, elts := xl_get_target_constant_bits(dag, sd_op(dag, n, ifx is_andn then cast(u32) 0 else 1), 8, false, false);
        if !ok return false, mask, ops;
        for b, i: elts {
            if b != 0 && b != 255 return false, mask, ops;
            xl_sm_push(*mask, ifx b == zero_mask then cast(s32) XL_SM_ZERO else cast(s32) i);
        }
        array_add(*ops, sd_op(dag, n, ifx is_andn then cast(u32) 1 else 0));
        return true, mask, ops;
      case ISD.OR;
        // Handle OR(SHUFFLE,SHUFFLE) case where one source is zero and the other is a valid shuffle index.
        n0 := xl_peek_bitcasts(dag, sd_op(dag, n, 0));
        n1 := xl_peek_bitcasts(dag, sd_op(dag, n, 1));
        if !mvt_is_vector(sd_vt(dag, n0)) || !mvt_is_vector(sd_vt(dag, n1)) return false, mask, ops;
        ok0, m0, _i0 := xl_get_target_shuffle_inputs(c, n0, xl_low_bits(xl_num_elts(dag, n0)), depth + 1, true);
        if !ok0 return false, mask, ops;
        ok1, m1, _i1 := xl_get_target_shuffle_inputs(c, n1, xl_low_bits(xl_num_elts(dag, n1)), depth + 1, true);
        if !ok1 return false, mask, ops;
        msize := max(m0.count, m1.count);
        mask0 := xl_sm_narrow(msize / m0.count, m0);
        mask1 := xl_sm_narrow(msize / m1.count, m1);
        for i: 0..msize - 1 {
            if mask0[i] == XL_SM_ZERO && mask1[i] == XL_SM_ZERO xl_sm_push(*mask, XL_SM_ZERO);
            else if mask1[i] == XL_SM_ZERO xl_sm_push(*mask, cast(s32) i);
            else if mask0[i] == XL_SM_ZERO xl_sm_push(*mask, cast(s32) (i + msize));
            else if msize == ne && !(demanded & xl_bit(i)) xl_sm_push(*mask, XL_SM_UNDEF);
            else return false, mask, ops;
        }
        array_add(*ops, sd_op(dag, n, 0)); array_add(*ops, sd_op(dag, n, 1));
        return true, mask, ops;
      case X86ISD.PINSRW; #through; case X86ISD.PINSRB; #through; case ISD.SCALAR_TO_VECTOR; #through; case ISD.INSERT_VECTOR_ELT;
        scl := sd_op(dag, n, ifx opc == ISD.SCALAR_TO_VECTOR then cast(u32) 0 else 1);
        dst_idx: s32 = 0;
        if opc != ISD.SCALAR_TO_VECTOR {
            idx := sd_op(dag, n, 2);
            io := sd_vopc(dag, idx);
            if (io != ISD.Constant && io != ISD.TargetConstant) || dag.n_aux[idx.node] >= cast(u64) ne return false, mask, ops;
            dst_idx = cast(s32) dag.n_aux[idx.node];
            // Attempt to recognise an INSERT*(VEC, 0, DstIdx) shuffle pattern.
            if xl_is_zero_node(dag, scl) {
                array_add(*ops, sd_op(dag, n, 0));
                for i: 0..ne - 1 xl_sm_push(*mask, ifx i == dst_idx then cast(s32) XL_SM_ZERO else i);
                return true, mask, ops;
            }
        }
        // Peek through trunc/aext/zext/bitcast.
        min_bits := xl_scalar_value_bits(dag, scl);
        while true {
            so := sd_vopc(dag, scl);
            if so == ISD.TRUNCATE || so == ISD.ANY_EXTEND || so == ISD.ZERO_EXTEND ||
               (so == ISD.BITCAST && xl_scalar_value_bits(dag, scl) == xl_scalar_value_bits(dag, sd_op(dag, scl.node, 0))) {
                scl = sd_op(dag, scl.node, 0);
                min_bits = min(min_bits, xl_scalar_value_bits(dag, scl));
            } else break;
        }
        if min_bits % 8 != 0 return false, mask, ops;
        so := sd_vopc(dag, scl);
        if !(so == ISD.EXTRACT_VECTOR_ELT || so == X86ISD.PEXTRW || so == X86ISD.PEXTRB) return false, mask, ops;
        if xl_value_bits(dag, sd_op(dag, scl.node, 0)) != size_bits return false, mask, ops;
        ix := sd_op(dag, scl.node, 1);
        if sd_vopc(dag, ix) != ISD.Constant && sd_vopc(dag, ix) != ISD.TargetConstant return false, mask, ops;
        src_vec := sd_op(dag, scl.node, 0);
        src_ebits := xl_scalar_value_bits(dag, src_vec);
        if src_ebits % 8 != 0 return false, mask, ops;
        src_idx := cast(s32) dag.n_aux[ix.node];
        src_byte := src_idx * cast(s32) (src_ebits / 8);
        dst_byte := dst_idx * bytes_per_elt;
        min_bits = min(min_bits, src_ebits);
        if opc == ISD.SCALAR_TO_VECTOR {
            array_add(*ops, src_vec);
            for i: 0..size_bytes - 1 xl_sm_push(*mask, XL_SM_UNDEF);
        } else {
            array_add(*ops, src_vec);
            array_add(*ops, sd_op(dag, n, 0));
            for i: 0..size_bytes - 1 xl_sm_push(*mask, size_bytes + i);
        }
        min_bytes := min(cast(s32) (min_bits / 8), bytes_per_elt);
        for i: 0..min_bytes - 1 mask[dst_byte + i] = src_byte + i;
        for i: min_bytes..bytes_per_elt - 1 mask[dst_byte + i] = XL_SM_ZERO;
        return true, mask, ops;
      case ISD.SHL; #through; case ISD.SRL;
        ok, undefs, elts := xl_get_target_constant_bits(dag, sd_op(dag, n, 1), bits_per_elt, true, false);
        if !ok return false, mask, ops;
        // We can only decode 'whole byte' bit shifts as shuffles.
        for i: 0..ne - 1 if (demanded & xl_bit(i)) && !(undefs & xl_bit(i)) && (elts[i] % 8 != 0 || elts[i] >= cast(u64) bits_per_elt) return false, mask, ops;
        for i: 0..size_bytes - 1 xl_sm_push(*mask, XL_SM_UNDEF);
        array_add(*ops, sd_op(dag, n, 0));
        for i: 0..ne - 1 {
            if !(demanded & xl_bit(i)) || (undefs & xl_bit(i)) continue;
            byte_shift := cast(s32) (elts[i] / 8);
            lo := i * bytes_per_elt; hi := lo + bytes_per_elt;
            for k: lo..hi - 1 mask[k] = XL_SM_ZERO;
            if opc == ISD.SHL { for k: lo + byte_shift..hi - 1 mask[k] = lo + (k - lo - byte_shift); }
            else { for k: lo..hi - byte_shift - 1 mask[k] = lo + byte_shift + (k - lo); }
        }
        return true, mask, ops;
      case X86ISD.VSHLI; #through; case X86ISD.VSRLI;
        shift_val := xl_imm_operand(dag, n, 1);
        // Out of range bit shifts are guaranteed to be zero.
        if cast(u64) bits_per_elt <= shift_val {
            for i: 0..ne - 1 xl_sm_push(*mask, XL_SM_ZERO);
            return true, mask, ops;
        }
        // We can only decode 'whole byte' bit shifts as shuffles.
        if shift_val % 8 != 0 return false, mask, ops;
        byte_shift := cast(s32) (shift_val / 8);
        array_add(*ops, sd_op(dag, n, 0));
        for i: 0..size_bytes - 1 xl_sm_push(*mask, XL_SM_ZERO);
        i: s32 = 0;
        while i != size_bytes {
            for j: byte_shift..bytes_per_elt - 1 {
                if opc == X86ISD.VSHLI mask[i + j] = i + j - byte_shift;
                else mask[i + j - byte_shift] = i + j;
            }
            i += bytes_per_elt;
        }
        return true, mask, ops;
      case ISD.ZERO_EXTEND; #through; case ISD.ANY_EXTEND; #through; case ISD.ZERO_EXTEND_VECTOR_INREG; #through; case ISD.ANY_EXTEND_VECTOR_INREG;
        src := sd_op(dag, n, 0);
        svt := sd_vt(dag, src);
        if !mvt_is_vector(svt) || mvt_size_in_bits(svt) % 128 != 0 || mvt_size_in_bits(mvt_vector_element_type(svt)) % 8 != 0 return false, mask, ops;
        is_any := opc == ISD.ANY_EXTEND || opc == ISD.ANY_EXTEND_VECTOR_INREG;
        // DecodeZeroExtendMask
        scale := bits_per_elt / cast(s32) mvt_size_in_bits(mvt_vector_element_type(svt));
        sentinel := ifx is_any then cast(s32) XL_SM_UNDEF else XL_SM_ZERO;
        for i: 0..ne - 1 { xl_sm_push(*mask, i); for k: 1..scale - 1 xl_sm_push(*mask, sentinel); }
        array_add(*ops, src);
        return true, mask, ops;
    }
    return false, mask, ops;
}

// getTargetShuffleInputs(Op, DemandedElts, Inputs, Mask, KnownUndef, KnownZero, DAG, Depth, ResolveKnownElts)
xl_get_target_shuffle_inputs_z :: (c: *Xl_Combiner, v: SDValue, demanded: u64, depth: s64, resolve_known_elts: bool) -> (ok: bool, mask: [..] s32, ops: [..] SDValue, known_undef: u64, known_zero: u64) {
    dag := c.dag;
    if depth >= XL_SD_MAX_RECURSION_DEPTH { m: [..] s32; o: [..] SDValue; return false, m, o, 0, 0; }
    vt := sd_vt(dag, v);
    if !mvt_is_vector(vt) { m: [..] s32; o: [..] SDValue; return false, m, o, 0, 0; }
    ok, mask, ops, ku, kz := xl_get_target_shuffle_and_zeroables(dag, v);
    if ok {
        if resolve_known_elts xl_resolve_from_zeroables(mask, ku, kz);
        return true, mask, ops, ku, kz;
    }
    ok2, mask2, ops2 := xl_get_faux_shuffle_mask(c, v, demanded, depth, resolve_known_elts);
    if ok2 {
        ku2, kz2 := xl_zeroables_from_mask(mask2);
        return true, mask2, ops2, ku2, kz2;
    }
    return false, mask2, ops2, 0, 0;
}
xl_get_target_shuffle_inputs :: (c: *Xl_Combiner, v: SDValue, demanded: u64, depth: s64, resolve_known_elts: bool) -> (ok: bool, mask: [..] s32, ops: [..] SDValue) {
    ok, mask, ops := xl_get_target_shuffle_inputs_z(c, v, demanded, depth, resolve_known_elts);
    return ok, mask, ops;
}

// resolveTargetShuffleInputsAndMask: removes unused/repeated shuffle source inputs and adjusts the mask
xl_resolve_inputs_and_mask :: (dag: *Sel_Dag, inputs: *[..] SDValue, mask: [] s32) {
    width := cast(s32) mask.count;
    used: [..] SDValue; used.allocator = temp;
    for inp: inputs.* {
        lo := cast(s32) used.count * width;
        hi := lo + width;
        // Strip UNDEF input usage.
        if sd_is_undef(dag, inp) for * mask if lo <= it.* && it.* < hi it.* = XL_SM_UNDEF;
        // Check for unused inputs.
        any := false; for mask if lo <= it && it < hi { any = true; break; }
        if !any {
            for * mask if lo <= it.* it.* -= width;
            continue;
        }
        // Check for repeated inputs.
        is_repeat := false;
        for u, j: used {
            if !(xl_peek_bitcasts(dag, u) == xl_peek_bitcasts(dag, inp)) continue;
            for * mask if lo <= it.* it.* = ifx it.* < hi then (it.* - lo) + cast(s32) j * width else it.* - width;
            is_repeat = true;
            break;
        }
        if is_repeat continue;
        array_add(*used, inp);
    }
    inputs.* = used;
}

// ---------------------------------------------------------------- equivalence

// IsElementEquivalent
xl_is_element_equivalent :: (dag: *Sel_Dag, mask_size: s64, op_v: SDValue, expected: SDValue, idx: s64, expected_idx: s64) -> bool {
    if sd_is_null(op_v) || sd_is_null(expected) || sd_vopc(dag, op_v) != sd_vopc(dag, expected) return false;
    vt := sd_vt(dag, op_v); evt := sd_vt(dag, expected);
    if !mvt_is_vector(vt) || !mvt_is_vector(evt) || cast(s64) mvt_vector_num_elements(vt) != mask_size || cast(s64) mvt_vector_num_elements(evt) != mask_size return false;
    if idx == expected_idx && op_v == expected return true;
    o := sd_vopc(dag, op_v);
    if o == {
      case ISD.BUILD_VECTOR;
        return sd_op(dag, op_v.node, cast(u32) idx) == sd_op(dag, expected.node, cast(u32) expected_idx);
      case ISD.BITCAST;
        src := xl_peek_bitcasts(dag, op_v);
        svt := sd_vt(dag, src);
        if op_v == expected && mvt_is_vector(svt) {
            sbits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(svt));
            bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
            nse := cast(s64) mvt_vector_num_elements(svt);
            if sbits % bits == 0 {
                scale := sbits / bits;
                return (idx % scale) == (expected_idx % scale) && xl_is_element_equivalent(dag, nse, src, src, idx / scale, expected_idx / scale);
            }
            if bits % sbits == 0 {
                scale := bits / sbits;
                for k: 0..scale - 1 if !xl_is_element_equivalent(dag, nse, src, src, idx * scale + k, expected_idx * scale + k) return false;
                return true;
            }
        }
      case ISD.VECTOR_SHUFFLE;
        m := sd_shuffle_mask(dag, op_v.node);
        return op_v == expected && m[idx] == m[expected_idx];
      case X86ISD.VBROADCAST; #through; case X86ISD.VBROADCAST_LOAD;
        return op_v == expected;
      case X86ISD.HADD; #through; case X86ISD.HSUB; #through; case X86ISD.FHADD; #through; case X86ISD.FHSUB; #through;
      case X86ISD.PACKSS; #through; case X86ISD.PACKUS;
        if op_v == expected && sd_op(dag, op_v.node, 0) == sd_op(dag, op_v.node, 1) {
            num_elts := cast(s64) mvt_vector_num_elements(vt);
            lanes := cast(s64) mvt_size_in_bits(vt) / 128;
            per_lane := num_elts / lanes;
            half := per_lane / 2;
            return (idx / per_lane) == (expected_idx / per_lane) && (idx % half) == (expected_idx % half);
        }
    }
    return false;
}

// isTargetShuffleEquivalent
xl_is_target_shuffle_equivalent :: (dag: *Sel_Dag, vt: MVT, mask: [] s32, expected: [] s32, v1_in := SD_NULL, v2_in := SD_NULL) -> bool {
    size := cast(s32) mask.count;
    if size != cast(s32) expected.count return false;
    if !xl_sm_all_undef_or_zero_or_in_range(mask, 0, 2 * size) return false;
    v1 := v1_in; v2 := v2_in;
    vbits := cast(s64) mvt_size_in_bits(vt);
    if !sd_is_null(v1) && (xl_value_bits(dag, v1) != vbits || !mvt_is_vector(sd_vt(dag, v1))) v1 = SD_NULL;
    if !sd_is_null(v2) && (xl_value_bits(dag, v2) != vbits || !mvt_is_vector(sd_vt(dag, v2))) v2 = SD_NULL;
    zero_v1: u64 = 0; zero_v2: u64 = 0;
    for i: 0..size - 1 {
        mi := mask[i]; ei := expected[i];
        if mi == XL_SM_UNDEF || mi == ei continue;
        if ei < 0 return false;
        if mi == XL_SM_ZERO {
            ev := ifx ei < size then v1 else v2;
            if !sd_is_null(ev) && size == cast(s32) xl_num_elts(dag, ev) {
                bit := ifx ei < size then ei else ei - size;
                if ei < size zero_v1 |= xl_bit(bit); else zero_v2 |= xl_bit(bit);
                continue;
            }
        }
        if mi >= 0 {
            mv := ifx mi < size then v1 else v2;
            ev := ifx ei < size then v1 else v2;
            mx := ifx mi < size then mi else mi - size;
            ex := ifx ei < size then ei else ei - size;
            if xl_is_element_equivalent(dag, size, mv, ev, mx, ex) continue;
        }
        return false;
    }
    return (zero_v1 == 0 || (xl_masked_vector_is_zero(dag, v1, zero_v1) && xl_not_undef_or_poison(dag, v1, zero_v1))) &&
           (zero_v2 == 0 || (xl_masked_vector_is_zero(dag, v2, zero_v2) && xl_not_undef_or_poison(dag, v2, zero_v2)));
}

// ---------------------------------------------------------------- matchers

Xl_Shuffle_Match :: struct {
    opc: u32;
    src_vt: MVT;
    dst_vt: MVT;
    imm: u64;
}

// matchUnaryShuffle (SSE2/SSE3, 128-bit)
xl_match_unary_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask_vt: MVT, mask: [] s32, allow_float: bool, allow_int: bool, v1: SDValue) -> bool, Xl_Shuffle_Match {
    r: Xl_Shuffle_Match;
    ne := mask.count;
    esize := cast(s64) mvt_size_in_bits(mvt_vector_element_type(mask_vt));
    // Match against a foldable vXi32/vXi16 VZEXT_MOVL zero-extending instruction.
    v1o := sd_vopc(dag, v1);
    if esize == 32 && (v1o == ISD.SCALAR_TO_VECTOR || sd_is_mem_opcode(v1o)) && mask[0] == 0 && xl_sm_undef_or_zero_in_range(mask, 1, ne - 1) {
        r.opc = X86ISD.VZEXT_MOVL; r.src_vt = mask_vt; r.dst_vt = mask_vt;
        return true, r;
    }
    // (ANY/SIGN/ZERO_EXTEND_VECTOR_INREG: SSE4.1)
    // Match against a VZEXT_MOVL instruction, SSE1 only supports 32-bits (MOVSS).
    if (esize == 32 || esize == 64) && mask[0] == 0 && xl_sm_undef_or_zero_in_range(mask, 1, ne - 1) {
        r.opc = X86ISD.VZEXT_MOVL; r.src_vt = mask_vt; r.dst_vt = mask_vt;
        return true, r;
    }
    // Check if we have SSE3 which will let us use MOVDDUP etc.
    if st_hasSSE3(st) && allow_float {
        if xl_is_target_shuffle_equivalent(dag, mask_vt, mask, s32.[0, 0], v1) { r.opc = X86ISD.MOVDDUP; r.src_vt = .v2f64; r.dst_vt = .v2f64; return true, r; }
        if xl_is_target_shuffle_equivalent(dag, mask_vt, mask, s32.[0, 0, 2, 2], v1) { r.opc = X86ISD.MOVSLDUP; r.src_vt = .v4f32; r.dst_vt = .v4f32; return true, r; }
        if xl_is_target_shuffle_equivalent(dag, mask_vt, mask, s32.[1, 1, 3, 3], v1) { r.opc = X86ISD.MOVSHDUP; r.src_vt = .v4f32; r.dst_vt = .v4f32; return true, r; }
    }
    return false, r;
}

// matchShuffleAsShift
xl_match_shuffle_as_shift :: (scalar_bits: s64, mask: [] s32, mask_offset: s32, zeroable: u64) -> (amt: s64, opc: u32, vt: MVT) {
    size := mask.count;
    size_bits := size * scalar_bits;
    max_width := 128;
    scale := 2;
    while scale * scalar_bits <= max_width {
        for shift: 1..scale - 1 {
            for left_i: 0..1 {
                left := left_i == 0;
                // CheckZeros
                ok := true;
                i := 0;
                while ok && i < size {
                    for j: 0..shift - 1 if !(zeroable & xl_bit(i + j + (ifx left then 0 else scale - shift))) { ok = false; break; }
                    i += scale;
                }
                if !ok continue;
                // MatchShift
                i = 0;
                while ok && i != size {
                    pos := ifx left then i + shift else i;
                    low := ifx left then i else i + shift;
                    if !xl_sm_sequential_or_undef(mask, pos, scale - shift, cast(s32) low + mask_offset) ok = false;
                    i += scale;
                }
                if !ok continue;   // (MatchShift returned -1)
                shift_elt_bits := scalar_bits * scale;
                byte_shift := shift_elt_bits > 64;
                opc: u32;
                if left opc = ifx byte_shift then cast(u32) X86ISD.VSHLDQ else X86ISD.VSHLI;
                else opc = ifx byte_shift then cast(u32) X86ISD.VSRLDQ else X86ISD.VSRLI;
                amt := shift * scalar_bits / (ifx byte_shift then 8 else 1);
                sc := ifx byte_shift then scale / 2 else scale;
                vt := ifx byte_shift then mvt_get_vector_vt(.i8, cast(u32) (size_bits / 8))
                      else mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) (scalar_bits * sc)), cast(u32) (size / sc));
                if amt > 0 return amt, opc, vt;
            }
        }
        scale *= 2;
    }
    return -1, 0, .INVALID_SIMPLE_VALUE_TYPE;
}

// matchUnaryPermuteShuffle (SSE2/SSE3, 128-bit; preferLowerShuffleAsShift is false for the generic CPUs)
xl_match_unary_permute_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask_vt: MVT, mask: [] s32, zeroable: u64, allow_float: bool, allow_int: bool) -> bool, Xl_Shuffle_Match {
    r: Xl_Shuffle_Match;
    ne := mask.count;
    in_bits := cast(s64) mvt_size_in_bits(mask_vt);
    scalar_bits := in_bits / ne;
    contains_zeros := xl_sm_any_zero(mask);
    // (VPERMI / VPERMILPD vXi64: AVX)
    for order: 0..1 {
        if order == 0 {
            // Handle PSHUFD/VPERMILPI vXi32/vXf32 repeated patterns.
            if (scalar_bits == 64 || scalar_bits == 32) && !contains_zeros && allow_int {
                ok, rep := xl_sm_repeated(128, scalar_bits, mask);
                if ok {
                    word := ifx scalar_bits == 64 then xl_sm_narrow(2, rep) else rep;
                    r.opc = X86ISD.PSHUFD;
                    r.dst_vt = mvt_get_vector_vt(.i32, cast(u32) (in_bits / 32));
                    r.imm = xl_v4_shuffle_imm(word);
                    return true, r;
                }
            }
            // Handle PSHUFLW/PSHUFHW vXi16 repeated patterns.
            if !contains_zeros && allow_int && scalar_bits == 16 {
                ok, rep := xl_sm_repeated(128, scalar_bits, mask);
                if ok {
                    lo := array_view(rep, 0, 4); hi := array_view(rep, 4, 4);
                    if xl_sm_all_undef_or_in_range(lo, 0, 4) && xl_sm_sequential_or_undef(hi, 0, 4, 4) {
                        r.opc = X86ISD.PSHUFLW; r.dst_vt = mvt_get_vector_vt(.i16, cast(u32) (in_bits / 16)); r.imm = xl_v4_shuffle_imm(lo);
                        return true, r;
                    }
                    if xl_sm_all_undef_or_in_range(hi, 4, 8) && xl_sm_sequential_or_undef(lo, 0, 4, 0) {
                        off: [4] s32;
                        for i: 0..3 off[i] = ifx hi[i] < 0 then hi[i] else hi[i] - 4;
                        r.opc = X86ISD.PSHUFHW; r.dst_vt = mvt_get_vector_vt(.i16, cast(u32) (in_bits / 16)); r.imm = xl_v4_shuffle_imm(off);
                        return true, r;
                    }
                }
            }
        }
        // (bit rotates: XOP / AVX-512)
        // Attempt to match against byte/bit shifts.
        if allow_int {
            amt, opc, vt := xl_match_shuffle_as_shift(scalar_bits, mask, 0, zeroable);
            if amt > 0 {
                // Byte shifts can be slower so only match them on second attempt.
                if order == 0 && (opc == X86ISD.VSHLDQ || opc == X86ISD.VSRLDQ) continue;
                r.opc = opc; r.dst_vt = vt; r.imm = cast(u64) amt;
                return true, r;
            }
        }
    }
    return false, r;
}

// matchShuffleWithUNPCK
xl_match_shuffle_with_unpck :: (dag: *Sel_Dag, st: *X86_Lowering, vt: MVT, v1: *SDValue, v2: *SDValue, is_unary: bool, mask: [] s32) -> bool, u32 {
    ne := cast(s32) mvt_vector_num_elements(vt);
    undef1 := true; undef2 := true; zero1 := true; zero2 := true;
    i: s32 = 0;
    while i != ne {
        m1 := mask[i]; m2 := mask[i + 1];
        undef1 &= m1 == XL_SM_UNDEF; undef2 &= m2 == XL_SM_UNDEF;
        zero1 &= xl_sm_undef_or_zero(m1); zero2 &= xl_sm_undef_or_zero(m2);
        i += 2;
    }
    unpckl := xl_create_unpack_mask(ne, true, is_unary);
    if xl_is_target_shuffle_equivalent(dag, vt, mask, unpckl, v1.*, ifx is_unary then v1.* else v2.*) {
        v2.* = ifx undef2 then sd_get_undef(dag, vt) else (ifx is_unary then v1.* else v2.*);
        v1.* = ifx undef1 then sd_get_undef(dag, vt) else v1.*;
        return true, X86ISD.UNPCKL;
    }
    unpckh := xl_create_unpack_mask(ne, false, is_unary);
    if xl_is_target_shuffle_equivalent(dag, vt, mask, unpckh, v1.*, ifx is_unary then v1.* else v2.*) {
        v2.* = ifx undef2 then sd_get_undef(dag, vt) else (ifx is_unary then v1.* else v2.*);
        v1.* = ifx undef1 then sd_get_undef(dag, vt) else v1.*;
        return true, X86ISD.UNPCKH;
    }
    // If an unary shuffle, attempt to match as an unpack lo/hi with zero.
    if is_unary && (zero1 || zero2) {
        // Don't bother if we can blend instead.
        if (st_hasSSE41(st) || vt == .v2i64 || vt == .v2f64) && xl_sm_sequential_or_undef_or_zero(mask, 0, ne, 0) return false, 0;
        match_lo := true; match_hi := true;
        for k: 0..ne - 1 {
            if !match_lo && !match_hi break;
            m := mask[k];
            if ((k & 1) == 0 && zero1) || ((k & 1) == 1 && zero2) || m == XL_SM_UNDEF continue;
            match_lo &= m == unpckl[k];
            match_hi &= m == unpckh[k];
        }
        if match_lo || match_hi {
            v2.* = ifx zero2 then xl_get_zero_vector(dag, vt) else v1.*;
            v1.* = ifx zero1 then xl_get_zero_vector(dag, vt) else v1.*;
            return true, ifx match_lo then cast(u32) X86ISD.UNPCKL else X86ISD.UNPCKH;
        }
    }
    // If a binary shuffle, commute and try again.
    if !is_unary {
        xl_sm_commute(unpckl);
        if xl_is_target_shuffle_equivalent(dag, vt, mask, unpckl) {
            t := v1.*; v1.* = v2.*; v2.* = t;
            return true, X86ISD.UNPCKL;
        }
        xl_sm_commute(unpckh);
        if xl_is_target_shuffle_equivalent(dag, vt, mask, unpckh) {
            t := v1.*; v1.* = v2.*; v2.* = t;
            return true, X86ISD.UNPCKH;
        }
    }
    return false, 0;
}

// matchBinaryShuffle (SSE2/SSE3, 128-bit; the PACK forms are not ported)
xl_match_binary_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask_vt: MVT, mask: [] s32, allow_float: bool, allow_int: bool, v1: *SDValue, v2: *SDValue, is_unary: bool) -> bool, Xl_Shuffle_Match {
    r: Xl_Shuffle_Match;
    ne := mask.count;
    ebits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(mask_vt));
    size_bits := cast(s64) mvt_size_in_bits(mask_vt);
    if size_bits == 128 {
        if xl_is_target_shuffle_equivalent(dag, mask_vt, mask, s32.[0, 0]) && allow_float {
            v2.* = v1.*;
            v1.* = ifx mask[0] == XL_SM_UNDEF then sd_get_undef(dag, .v4f32) else v1.*;
            r.opc = X86ISD.UNPCKL; r.src_vt = .v2f64; r.dst_vt = .v2f64;
            return true, r;
        }
        if xl_is_target_shuffle_equivalent(dag, mask_vt, mask, s32.[1, 1]) && allow_float {
            v2.* = v1.*;
            r.opc = X86ISD.UNPCKH; r.src_vt = .v2f64; r.dst_vt = .v2f64;
            return true, r;
        }
        if xl_is_target_shuffle_equivalent(dag, mask_vt, mask, s32.[0, 3]) && (allow_float || !st_hasSSE41(st)) {
            t := v1.*; v1.* = v2.*; v2.* = t;
            r.opc = X86ISD.MOVSD; r.src_vt = .v2f64; r.dst_vt = .v2f64;
            return true, r;
        }
        if xl_is_target_shuffle_equivalent(dag, mask_vt, mask, s32.[4, 1, 2, 3]) && (allow_float || !st_hasSSE41(st)) {
            r.opc = X86ISD.MOVSS; r.src_vt = .v4f32; r.dst_vt = .v4f32;
            return true, r;
        }
    }
    // (PACKSS/PACKUS: matchShuffleWithPACK and the v4i32 {0,2,4,6} forms are not ported)
    // Attempt to match against either a unary or binary UNPCKL/UNPCKH shuffle.
    if size_bits == 128 {
        ok, opc := xl_match_shuffle_with_unpck(dag, st, mask_vt, v1, v2, is_unary, mask);
        if ok {
            r.opc = opc; r.src_vt = mask_vt; r.dst_vt = mask_vt;
            return true, r;
        }
    }
    // Attempt to match against a OR if we're performing a blend shuffle and the non-blended source element is zero
    // in each case.
    if size_bits == xl_value_bits(dag, v1.*) && size_bits == xl_value_bits(dag, v2.*) &&
       ebits % xl_scalar_value_bits(dag, v1.*) == 0 && ebits % xl_scalar_value_bits(dag, v2.*) == 0 {
        is_blend := true;
        nv1 := xl_num_elts(dag, v1.*); nv2 := xl_num_elts(dag, v2.*);
        scale1 := nv1 / ne; scale2 := nv2 / ne;
        dz1: u64 = 0; dz2: u64 = 0;
        for i: 0..ne - 1 {
            m := mask[i];
            if m == XL_SM_UNDEF continue;
            if m == XL_SM_ZERO {
                dz1 |= xl_low_bits(scale1) << cast(u64) (i * scale1);
                dz2 |= xl_low_bits(scale2) << cast(u64) (i * scale2);
                continue;
            }
            if m == cast(s32) i { dz2 |= xl_low_bits(scale2) << cast(u64) (i * scale2); continue; }
            if m == cast(s32) (i + ne) { dz1 |= xl_low_bits(scale1) << cast(u64) (i * scale1); continue; }
            is_blend = false;
            break;
        }
        if is_blend {
            if xl_masked_vector_is_zero(dag, v1.*, dz1) && xl_masked_vector_is_zero(dag, v2.*, dz2) {
                r.opc = ISD.OR;
                r.src_vt = mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) ebits), cast(u32) ne); r.dst_vt = r.src_vt;
                return true, r;
            }
            if nv1 == nv2 && nv1 == ne {
                // computeKnownBitsElementWise
                k1z: u64 = 0; k2z: u64 = 0;
                for e: 0..ne - 1 {
                    if xl_masked_vector_is_zero(dag, v1.*, xl_bit(e)) k1z |= xl_bit(e);
                    if xl_masked_vector_is_zero(dag, v2.*, xl_bit(e)) k2z |= xl_bit(e);
                }
                // (the all-ones element checks: our known bits never know an all-ones element without knowing the
                //  whole constant, which MaskedVectorIsZero already covers)
                for i: 0..ne - 1 {
                    if !is_blend break;
                    m := mask[i];
                    if m == XL_SM_UNDEF continue;
                    if m == XL_SM_ZERO { is_blend &= (k1z & xl_bit(i)) != 0 && (k2z & xl_bit(i)) != 0; continue; }
                    if m == cast(s32) i { is_blend &= (k2z & xl_bit(i)) != 0; continue; }
                    if m == cast(s32) (i + ne) { is_blend &= (k1z & xl_bit(i)) != 0; continue; }
                }
                if is_blend {
                    r.opc = ISD.OR;
                    r.src_vt = mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) ebits), cast(u32) ne); r.dst_vt = r.src_vt;
                    return true, r;
                }
            }
        }
    }
    return false, r;
}

// matchShuffleWithSHUFPD
xl_match_shuffle_with_shufpd :: (vt: MVT, v1: *SDValue, v2: *SDValue, mask: [] s32, zeroable: u64) -> (ok: bool, force_v1_zero: bool, force_v2_zero: bool, imm: u64) {
    ne := mask.count;
    zero_lane: [2] bool = .[true, true];
    for i: 0..ne - 1 zero_lane[i & 1] &= (zeroable & xl_bit(i)) != 0;
    is_shufpd := true; is_commutable := true;
    sm := xl_sm_new(ne, -1);
    for i: 0..ne - 1 {
        if mask[i] == XL_SM_UNDEF || zero_lane[i & 1] continue;
        if mask[i] < 0 return false, false, false, 0;
        val := cast(s32) ((i & 6) + ne * (i & 1));
        commut := cast(s32) ((i & 0xe) + ne * ((i & 1) ^ 1));
        if mask[i] < val || mask[i] > val + 1 is_shufpd = false;
        if mask[i] < commut || mask[i] > commut + 1 is_commutable = false;
        sm[i] = mask[i] % 2;
    }
    if !is_shufpd && !is_commutable return false, false, false, 0;
    if !is_shufpd && is_commutable { t := v1.*; v1.* = v2.*; v2.* = t; }
    return true, zero_lane[0], zero_lane[1], xl_shufpd_imm(sm);
}

// matchShuffleAsElementRotate
xl_match_shuffle_as_element_rotate :: (dag: *Sel_Dag, v1: *SDValue, v2: *SDValue, mask: [] s32) -> s64 {
    ne := cast(s32) mask.count;
    rotation: s32 = 0;
    lo := SD_NULL; hi := SD_NULL;
    for i: 0..ne - 1 {
        m := mask[i];
        if m < 0 continue;
        start := i - (m % ne);
        if start == 0 return -1;
        cand := ifx start < 0 then -start else ne - start;
        if rotation == 0 rotation = cand;
        else if rotation != cand return -1;
        mv := ifx m < ne then v1.* else v2.*;
        target := ifx start < 0 then *hi else *lo;
        if sd_is_null(target.*) target.* = mv;
        else if !(target.* == mv) return -1;
    }
    if sd_is_null(lo) lo = hi;
    else if sd_is_null(hi) hi = lo;
    v1.* = lo; v2.* = hi;
    return rotation;
}

// matchBinaryPermuteShuffle (SSE2/SSE3: SHUFPD and SHUFPS; VALIGN, PALIGNR, VSHLD, BLENDI, INSERTPS need
// AVX-512 / SSSE3 / SSE4.1)
xl_match_binary_permute_shuffle :: (dag: *Sel_Dag, st: *X86_Lowering, mask_vt: MVT, mask: [] s32, zeroable: u64, allow_float: bool, allow_int: bool, v1: *SDValue, v2: *SDValue) -> bool, Xl_Shuffle_Match {
    r: Xl_Shuffle_Match;
    ebits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(mask_vt));
    size_bits := cast(s64) mvt_size_in_bits(mask_vt);
    // Attempt to combine to SHUFPD.
    if allow_float && ebits == 64 && size_bits == 128 {
        ok, fz1, fz2, imm := xl_match_shuffle_with_shufpd(mask_vt, v1, v2, mask, zeroable);
        if ok {
            if fz1 v1.* = xl_get_zero_vector(dag, mask_vt);
            if fz2 v2.* = xl_get_zero_vector(dag, mask_vt);
            r.opc = X86ISD.SHUFP; r.dst_vt = .v2f64; r.imm = imm;
            return true, r;
        }
    }
    // Attempt to combine to SHUFPS.
    if allow_float && ebits == 32 && size_bits == 128 {
        ok, rep := xl_sm_repeated_target(128, ebits, mask);
        if ok {
            // MatchHalf
            shuf: [4] s32 = .[-1, -1, -1, -1];
            match_half :: (dag: *Sel_Dag, rep: [] s32, offset: s64, s0: *s32, s1: *s32, mask_vt: MVT, v1: SDValue, v2: SDValue) -> SDValue {
                m0 := rep[offset]; m1 := rep[offset + 1];
                if xl_sm_undef_in_range(rep, offset, 2) return sd_get_undef(dag, mask_vt);
                if xl_sm_undef_or_zero_in_range(rep, offset, 2) {
                    s0.* = ifx m0 == XL_SM_UNDEF then cast(s32) -1 else 0;
                    s1.* = ifx m1 == XL_SM_UNDEF then cast(s32) -1 else 1;
                    return xl_get_zero_vector(dag, mask_vt);
                }
                if xl_sm_undef_or_in_range(m0, 0, 4) && xl_sm_undef_or_in_range(m1, 0, 4) {
                    s0.* = ifx m0 == XL_SM_UNDEF then cast(s32) -1 else m0 & 3;
                    s1.* = ifx m1 == XL_SM_UNDEF then cast(s32) -1 else m1 & 3;
                    return v1;
                }
                if xl_sm_undef_or_in_range(m0, 4, 8) && xl_sm_undef_or_in_range(m1, 4, 8) {
                    s0.* = ifx m0 == XL_SM_UNDEF then cast(s32) -1 else m0 & 3;
                    s1.* = ifx m1 == XL_SM_UNDEF then cast(s32) -1 else m1 & 3;
                    return v2;
                }
                return SD_NULL;
            }
            lo := match_half(dag, rep, 0, *shuf[0], *shuf[1], mask_vt, v1.*, v2.*);
            hi := match_half(dag, rep, 2, *shuf[2], *shuf[3], mask_vt, v1.*, v2.*);
            if !sd_is_null(lo) && !sd_is_null(hi) {
                v1.* = lo; v2.* = hi;
                r.opc = X86ISD.SHUFP; r.dst_vt = .v4f32; r.imm = xl_v4_shuffle_imm(shuf);
                return true, r;
            }
        }
    }
    return false, r;
}

// ---------------------------------------------------------------- combineX86ShuffleChain

// CanonicalizeShuffleInput (same-size inputs only: wider roots are not combined)
xl_canonicalize_shuffle_input :: (dag: *Sel_Dag, vt: MVT, v: SDValue) -> SDValue {
    assert(mvt_size_in_bits(vt) == mvt_size_in_bits(sd_vt(dag, v)), "shuffle input size mismatch");
    return xl_bitcast(dag, vt, v);
}

// combineX86ShuffleChain (128-bit roots, SSE2/SSE3)
xl_combine_x86_shuffle_chain :: (c: *Xl_Combiner, inputs: [] SDValue, root_opc: u32, root_vt: MVT, base_mask: [] s32, depth: s64, src_nodes: [] u32, allow_var_cross_lane: bool, allow_var_per_lane: bool) -> SDValue {
    dag := c.dag; st := c.st;
    root_bits := cast(s64) mvt_size_in_bits(root_vt);
    unary := inputs.count == 1;
    v1 := xl_peek_bitcasts(dag, inputs[0]);
    v2 := ifx unary then sd_get_undef(dag, sd_vt(dag, v1)) else xl_peek_bitcasts(dag, inputs[1]);
    vt1 := sd_vt(dag, v1); vt2 := sd_vt(dag, v2);
    nbase := base_mask.count;
    if nbase == 1 {
        assert(base_mask[0] == 0, "Invalid shuffle index found!");
        return xl_canonicalize_shuffle_input(dag, root_vt, v1);
    }
    base_elt_bits := root_bits / nbase;
    float_domain := mvt_is_floating_point(vt1) || mvt_is_floating_point(vt2) || (mvt_is_floating_point(root_vt) && depth >= 1);

    // If we are shuffling a splat (and not introducing zeros) then we can just use it directly.
    if unary && !xl_sm_any_zero(base_mask) && xl_value_bits(dag, v1) >= root_bits &&
       base_elt_bits % xl_scalar_value_bits(dag, v1) == 0 && xl_is_splat_value(dag, v1, false)
        return xl_canonicalize_shuffle_input(dag, root_vt, v1);

    mask := xl_sm_copy(base_mask);

    // See if the shuffle is a hidden identity shuffle - repeated args in HOPs etc. can be simplified.
    if vt1 == vt2 && cast(s64) mvt_size_in_bits(vt1) == root_bits && mvt_is_vector(vt1) {
        ne1 := cast(s64) mvt_vector_num_elements(vt1);
        if mask.count <= ne1 {
            ok, scaled := xl_sm_scale(mask, ne1);
            if ok {
                identity := xl_sm_new(ne1, 0);
                for i: 0..ne1 - 1 identity[i] = cast(s32) i;
                if xl_is_target_shuffle_equivalent(dag, root_vt, scaled, identity, v1, v2)
                    return xl_canonicalize_shuffle_input(dag, root_vt, v1);
            }
        }
    }
    // (512/256-bit lane shuffles: no wider vectors here)
    // For masks that have been widened to 128-bit elements or more, narrow back down to 64-bit elements.
    if base_elt_bits > 64 mask = xl_sm_narrow(base_elt_bits / 64, mask);

    nmask := mask.count;
    mask_elt_bits := root_bits / nmask;
    // Determine the effective mask value type.
    float_domain &= 32 <= mask_elt_bits;
    mask_svt := ifx float_domain then mvt_get_fp_vt(cast(u32) mask_elt_bits) else mvt_get_integer_vt(cast(u32) mask_elt_bits);
    mask_vt := mvt_get_vector_vt(mask_svt, cast(u32) nmask);
    // Only allow legal mask types.
    if !xl_is_type_legal(st, mask_vt) return SD_NULL;

    // Which shuffle domains are permitted? Permit domain crossing at higher combine depths.
    allow_float := float_domain || depth >= 3;
    allow_int := !float_domain || depth >= 3;   // (SSE2 is always there on x86-64)

    // Determine zeroable mask elements.
    ku, kz := xl_zeroables_from_mask(mask);
    zeroable := ku | kz;

    res: SDValue;
    if unary {
        // (broadcast from vector: AVX)
        ok, m := xl_match_unary_shuffle(dag, st, mask_vt, mask, allow_float, allow_int, v1);
        if ok {
            if depth == 0 && root_opc == m.opc return SD_NULL;   // Nothing to do!
            res = xl_canonicalize_shuffle_input(dag, m.src_vt, v1);
            res = sd_get_node(dag, m.opc, m.dst_vt, res);
            return xl_bitcast(dag, root_vt, res);
        }
        ok2, p := xl_match_unary_permute_shuffle(dag, st, mask_vt, mask, zeroable, allow_float, allow_int);
        if ok2 {
            if depth == 0 && root_opc == p.opc return SD_NULL;   // Nothing to do!
            res = xl_canonicalize_shuffle_input(dag, p.dst_vt, v1);
            res = sd_get_node(dag, p.opc, p.dst_vt, res, xl_imm8(dag, p.imm));
            return xl_bitcast(dag, root_vt, res);
        }
    }
    // (INSERTPS: SSE4.1)
    nv1 := v1; nv2 := v2;
    okb, b := xl_match_binary_shuffle(dag, st, mask_vt, mask, allow_float, allow_int, *nv1, *nv2, unary);
    if okb {
        if depth == 0 && root_opc == b.opc return SD_NULL;   // Nothing to do!
        nv1 = xl_canonicalize_shuffle_input(dag, b.src_vt, nv1);
        nv2 = xl_canonicalize_shuffle_input(dag, b.src_vt, nv2);
        res = sd_get_node(dag, b.opc, b.dst_vt, nv1, nv2);
        return xl_bitcast(dag, root_vt, res);
    }
    nv1 = v1; nv2 = v2;
    okp, p := xl_match_binary_permute_shuffle(dag, st, mask_vt, mask, zeroable, allow_float, allow_int, *nv1, *nv2);
    if okp {
        if depth == 0 && root_opc == p.opc return SD_NULL;   // Nothing to do!
        nv1 = xl_canonicalize_shuffle_input(dag, p.dst_vt, nv1);
        nv2 = xl_canonicalize_shuffle_input(dag, p.dst_vt, nv2);
        res = sd_get_node(dag, p.opc, p.dst_vt, nv1, nv2, xl_imm8(dag, p.imm));
        return xl_bitcast(dag, root_vt, res);
    }
    int_mask_vt := mvt_get_vector_vt(mvt_get_integer_vt(cast(u32) mask_elt_bits), cast(u32) nmask);
    // (SSE4A EXTRQ/INSERTQ, AVX-512 truncations)

    // Don't try to re-form single instruction chains under any circumstances now that we've done encoding
    // canonicalization for them.
    if depth < 1 return SD_NULL;

    num_variable_masks := 0;
    for src_nodes if xl_is_target_shuffle_variable_mask(sd_opc(dag, it)) num_variable_masks += 1;
    // Depth threshold above which we can efficiently use variable mask shuffles (hasFastVariable*Shuffle is false
    // for the generic CPUs).
    allow_cross := allow_var_cross_lane && (depth >= 2 || num_variable_masks > 0);
    allow_per_lane := allow_var_per_lane && (depth >= 2 || num_variable_masks > 0);
    mask_contains_zeros := xl_sm_any_zero(mask);

    if xl_sm_is_128_lane_crossing(mask_elt_bits, mask) {
        // (VPERMV / VPERMV3: AVX2 / AVX-512; combineX86ShuffleChainWithExtract: no extracts of wider vectors)
        return SD_NULL;
    }

    // See if we can combine a single input shuffle with zeros to a bit-mask, which is much simpler than any shuffle.
    if unary && mask_contains_zeros && allow_per_lane && xl_sm_sequential_or_undef_or_zero(mask, 0, nmask, 0) && xl_is_type_legal(st, mask_vt) {
        elts := NewArray(nmask, u64,, allocator = temp);
        undefs: u64 = 0;
        for i: 0..nmask - 1 {
            m := mask[i];
            if m == XL_SM_UNDEF { undefs |= xl_bit(i); continue; }
            if m == XL_SM_ZERO continue;
            elts[i] = xl_low_bits(mask_elt_bits);
        }
        bit_mask := xl_get_const_vector(dag, elts, undefs, mask_vt);
        res = xl_canonicalize_shuffle_input(dag, mask_vt, v1);
        and_opc := ifx mvt_is_floating_point(mask_vt) then cast(u32) X86ISD.FAND else ISD.AND;
        res = sd_get_node(dag, and_opc, mask_vt, res, bit_mask);
        return xl_bitcast(dag, root_vt, res);
    }
    // (VPERMILPS variable, XOP VPERMIL2/VPPERM, SSSE3 PSHUFB, VPERMV3: not available on SSE2/SSE3)
    return SD_NULL;
}

// combineX86ShufflesConstants
xl_combine_x86_shuffles_constants :: (c: *Xl_Combiner, vt: MVT, ops: [] SDValue, mask: [] s32, src_nodes: [] u32) -> SDValue {
    dag := c.dag;
    size_bits := cast(s64) mvt_size_in_bits(vt);
    nmask := mask.count;
    mask_bits := size_bits / nmask;
    undef_ops := NewArray(ops.count, u64,, allocator = temp);
    raw_ops := NewArray(ops.count, [] u64,, allocator = temp);
    for o, i: ops {
        ok: bool;
        ok, undef_ops[i], raw_ops[i] = xl_get_target_constant_bits(dag, o, mask_bits, true, true);
        if !ok return SD_NULL;
    }
    // (shouldOptForSize: the -Os/-Oz constant pool bloat check is not ported; llc -O2 doesn't optimize for size)
    undefs: u64 = 0; zeros: u64 = 0;
    data := NewArray(nmask, u64,, allocator = temp);
    for i: 0..nmask - 1 {
        m := mask[i];
        if m == XL_SM_UNDEF { undefs |= xl_bit(i); continue; }
        if m == XL_SM_ZERO { zeros |= xl_bit(i); continue; }
        src_op := m / cast(s32) nmask; src_idx := m % cast(s32) nmask;
        if undef_ops[src_op] & xl_bit(src_idx) { undefs |= xl_bit(i); continue; }
        b := raw_ops[src_op][src_idx];
        if b == 0 { zeros |= xl_bit(i); continue; }
        data[i] = b;
    }
    // Attempt to create a zero vector.
    if (undefs | zeros) == xl_low_bits(nmask) return xl_get_zero_vector(dag, vt);
    // Create the constant data.
    mask_svt := ifx mvt_is_floating_point(vt) && (mask_bits == 32 || mask_bits == 64) then mvt_get_fp_vt(cast(u32) mask_bits) else mvt_get_integer_vt(cast(u32) mask_bits);
    mask_vt := mvt_get_vector_vt(mask_svt, cast(u32) nmask);
    if !xl_is_type_legal(c.st, mask_vt) return SD_NULL;
    cst := xl_get_const_vector(dag, data, undefs, mask_vt);
    return xl_bitcast(dag, vt, cst);
}

// ---------------------------------------------------------------- combineX86ShufflesRecursively

xl_combine_x86_shuffles_recursively :: (c: *Xl_Combiner, src_ops: [] SDValue, src_op_index: s64, root_opc: u32, root_vt: MVT, root_mask: [] s32, src_nodes: [] u32, depth: s64, max_depth: s64, allow_var_cross_lane: bool, allow_var_per_lane: bool) -> SDValue {
    dag := c.dag;
    root_bits := cast(s64) mvt_size_in_bits(root_vt);
    // Bound the depth of our recursive combine because this is ultimately quadratic in nature.
    if depth >= max_depth return SD_NULL;
    // Directly rip through bitcasts to find the underlying operand.
    op := xl_peek_one_use_bitcasts(dag, src_ops[src_op_index]);
    vt := sd_vt(dag, op);
    if !mvt_is_vector(vt) return SD_NULL;   // Bail if we hit a non-simple non-vector.
    if mvt_vector_element_type(vt) == .f16 return SD_NULL;
    // (Ops smaller than the root: no 64-bit vectors on x86-64 SSE2)
    if cast(s64) mvt_size_in_bits(vt) != root_bits return SD_NULL;

    // Create a demanded elts mask from the referenced elements of Op.
    op_demanded: u64 = 0;
    base_idx := cast(s32) (root_mask.count * src_op_index);
    for m: root_mask if xl_sm_in_range(m, base_idx, base_idx + cast(s32) root_mask.count) op_demanded |= xl_bit(m - base_idx);
    op_demanded = xl_scale_bit_mask(op_demanded, root_mask.count, cast(s64) mvt_vector_num_elements(vt));

    // Extract target shuffle mask and resolve sentinels and inputs.
    ok, op_mask, op_inputs, op_undef, op_zero := xl_get_target_shuffle_inputs_z(c, op, op_demanded, depth, false);
    if ok {
        // Shuffle inputs must not be larger than the shuffle result.
        for op_inputs if xl_value_bits(dag, it) > cast(s64) mvt_size_in_bits(vt) return SD_NULL;
    } else {
        // (EXTRACT_SUBVECTOR of a wider vector: no wider vectors here)
        return SD_NULL;
    }

    mask: [..] s32; mask.allocator = temp;
    ops: [..] SDValue; ops.allocator = temp;
    // We don't need to merge masks if the root is empty.
    empty_root := depth == 0 && root_mask.count == 1;
    if empty_root {
        // Only resolve zeros if it will remove an input, otherwise we might end up in an infinite loop.
        resolve_known_zeros := true;
        if op_zero != 0 {
            used: u64 = 0;
            all_used := xl_low_bits(op_inputs.count);
            for i: 0..op_mask.count - 1 {
                m := op_mask[i];
                if (op_undef & xl_bit(i)) || (op_zero & xl_bit(i)) || xl_sm_undef_or_zero(m) continue;
                used |= xl_bit(m / cast(s32) op_mask.count);
                if used == all_used { resolve_known_zeros = false; break; }
            }
        }
        xl_resolve_from_zeroables(op_mask, op_undef, op_zero, resolve_known_zeros);
        mask = op_mask;
        array_copy(*ops, op_inputs);
    } else {
        xl_resolve_from_zeroables(op_mask, op_undef, op_zero);
        // Add the inputs to the Ops list, avoiding duplicates.
        array_copy(*ops, src_ops);
        add_op :: (dag: *Sel_Dag, ops: *[..] SDValue, input: SDValue, insertion_point: s64) -> s64 {
            ibc := xl_peek_bitcasts(dag, input);
            for o, i: ops.* if ibc == xl_peek_bitcasts(dag, o) return i;
            if insertion_point >= 0 { ops.*[insertion_point] = input; return insertion_point; }
            array_add(ops, input);
            return ops.count - 1;
        }
        op_input_idx: [..] s64; op_input_idx.allocator = temp;
        for op_inputs array_add(*op_input_idx, add_op(dag, *ops, it, ifx op_input_idx.count == 0 then src_op_index else -1));

        root_log2 := xl_sm_log2(root_mask.count);
        op_log2 := xl_sm_log2(op_mask.count);
        width := max(op_mask.count, root_mask.count);
        root_ratio := max(1, op_mask.count >> cast(u64) root_log2);
        op_ratio := max(1, root_mask.count >> cast(u64) op_log2);
        root_ratio_log2 := xl_sm_log2(root_ratio);
        op_ratio_log2 := xl_sm_log2(op_ratio);
        array_resize(*mask, width, false);
        for * mask it.* = XL_SM_UNDEF;
        // Merge this shuffle operation's mask into our accumulated mask.
        for i: 0..width - 1 {
            root_idx := i >> cast(u64) root_ratio_log2;
            if root_mask[root_idx] < 0 { mask[i] = root_mask[root_idx]; continue; }   // a zero or undef lane
            root_masked := ifx root_ratio == 1 then cast(s64) root_mask[root_idx]
                           else (cast(s64) root_mask[root_idx] << cast(u64) root_ratio_log2) + (i & (root_ratio - 1));
            // Just insert the scaled root mask value if it references an input other than the SrcOp we're
            // currently inserting.
            if root_masked < src_op_index * width || (src_op_index + 1) * width <= root_masked {
                mask[i] = cast(s32) root_masked;
                continue;
            }
            root_masked &= width - 1;
            op_idx := root_masked >> cast(u64) op_ratio_log2;
            if op_mask[op_idx] < 0 { mask[i] = op_mask[op_idx]; continue; }   // zero or undef lanes
            op_masked := ifx op_ratio == 1 then cast(s64) op_mask[op_idx]
                         else (cast(s64) op_mask[op_idx] << cast(u64) op_ratio_log2) + (root_masked & (op_ratio - 1));
            op_masked &= width - 1;
            input_idx := op_mask[op_idx] / cast(s32) op_mask.count;
            op_masked += op_input_idx[input_idx] * width;
            mask[i] = cast(s32) op_masked;
        }
    }

    // Peek through any free bitcasts to insert_subvector vector widenings or extract_subvector nodes back to root
    // size (only the bitcasts matter here).
    // (only INSERT_SUBVECTOR / EXTRACT_SUBVECTOR change an op there: no wider vectors)

    // Remove unused/repeated shuffle source ops.
    xl_resolve_inputs_and_mask(dag, *ops, mask);

    // Handle the all undef/zero/ones cases early.
    all_undef := true; all_neg := true; any_zero := false;
    for mask { if it != XL_SM_UNDEF all_undef = false; if it >= 0 all_neg = false; if it == XL_SM_ZERO any_zero = true; }
    if all_undef return sd_get_undef(dag, root_vt);
    if all_neg return xl_get_zero_vector(dag, root_vt);
    if ops.count == 1 && xl_is_build_vector_all_ones(dag, ops[0]) && !any_zero
        return xl_bitcast(dag, root_vt, sd_get_all_ones_constant(dag, .v4i32));   // getOnesVector
    assert(ops.count > 0, "Shuffle with no inputs detected");

    // Update the list of shuffle nodes that have been combined so far.
    combined: [..] u32; combined.allocator = temp;
    array_copy(*combined, src_nodes);
    array_add(*combined, op.node);

    // See if we can recurse into each shuffle source op (if it's a target shuffle).
    if ops.count < max_depth - depth {
        for i: 0..ops.count - 1 {
            resolved := xl_sm_copy(mask);
            if empty_root xl_resolve_from_zeroables(resolved, op_undef, op_zero);
            allow_cross := false; allow_per := false;
            if sd_has_one_use(dag, ops[i].node) || xl_are_only_users_of(dag, combined, ops[i].node) {
                allow_cross = allow_var_cross_lane;
                allow_per = allow_var_per_lane;
            }
            r := xl_combine_x86_shuffles_recursively(c, ops, i, root_opc, root_vt, resolved, combined, depth + 1, max_depth, allow_cross, allow_per);
            if !sd_is_null(r) return r;
        }
    }

    // Attempt to constant fold all of the constant source ops.
    cst := xl_combine_x86_shuffles_constants(c, root_vt, ops, mask, combined);
    if !sd_is_null(cst) return cst;

    // If constant fold failed and we only have constants - then we have multiple uses by a single non-variable
    // shuffle - just bail.
    if depth == 0 {
        all_const := true;
        elt_bits := root_bits / mask.count;
        for ops { ok2 := xl_get_target_constant_bits(dag, it, elt_bits, true, true); if !ok2 { all_const = false; break; } }
        if all_const return SD_NULL;
    }

    // (canonicalizeShuffleMaskWithHorizOp: no HADD/HSUB/PACK nodes are created; SimplifyMultipleUseDemandedVectorElts
    //  of the inputs: not ported)

    // Reresolve - we might have repeated subvector sources.
    xl_resolve_inputs_and_mask(dag, *ops, mask);
    all_undef = true; all_neg = true; any_zero = false;
    for mask { if it != XL_SM_UNDEF all_undef = false; if it >= 0 all_neg = false; if it == XL_SM_ZERO any_zero = true; }
    if all_undef return sd_get_undef(dag, root_vt);
    if all_neg return xl_get_zero_vector(dag, root_vt);
    if ops.count == 1 && xl_is_build_vector_all_ones(dag, ops[0]) && !any_zero
        return xl_bitcast(dag, root_vt, sd_get_all_ones_constant(dag, .v4i32));
    assert(ops.count > 0, "Shuffle with no inputs detected");

    // We can only combine unary and binary shuffle mask cases.
    if ops.count <= 2 {
        // Minor canonicalization of the accumulated shuffle mask to make it easier to match below.
        while mask.count > 1 {
            okw, w := xl_sm_can_widen(mask);
            if !okw break;
            mask = w;
        }
        // Canonicalization of binary shuffle masks to improve pattern matching by commuting the inputs.
        if ops.count == 2 && xl_should_commute_shuffle(mask) {
            xl_sm_commute(mask);
            t := ops[0]; ops[0] = ops[1]; ops[1] = t;
        }
        // Try to combine into a single shuffle instruction.
        return xl_combine_x86_shuffle_chain(c, ops, root_opc, root_vt, mask, depth, combined, allow_var_cross_lane, allow_var_per_lane);
        // (combineX86ShuffleChainWithExtract: AVX2 extracts of wider vectors only)
    }
    return SD_NULL;
}

// combineX86ShufflesRecursively(Op, DAG, Subtarget): the helper entry
xl_combine_x86_shuffles_recursively_root :: (c: *Xl_Combiner, op: SDValue) -> SDValue {
    ops: [1] SDValue = .[op];
    root_mask: [1] s32 = .[0];
    // (isMaskableNode: AVX-512 only)
    return xl_combine_x86_shuffles_recursively(c, ops, 0, sd_vopc(c.dag, op), sd_vt(c.dag, op), root_mask, .[], 0, XL_MAX_SHUFFLE_COMBINE_DEPTH, true, true);
}

// combineShuffle, the target shuffle part (narrowShuffle, combineShuffleToAddSubOrFMAddSub and
// combineToConsecutiveLoads are not ported; nor are combineTargetShuffle, the per-opcode peepholes, and
// canonicalizeShuffleWithOp)
xl_x86_combine_target_shuffle_node :: (c: *Xl_Combiner, n: u32) -> SDValue {
    st := c.st;
    // (SSSE3+ and AVX targets: see the file header)
    if st_hasSSSE3(st) || st_hasAVX(st) return SD_NULL;
    vt := sd_node_vt(c.dag, n, 0);
    if !mvt_is_vector(vt) || mvt_size_in_bits(vt) != 128 return SD_NULL;
    r := xl_combine_x86_shuffles_recursively_root(c, .{n, 0});
    if !sd_is_null(r) return r;
    // Simplify source operands based on shuffle mask (xl_demanded_elts.jai).
    if xl_cmb_simplify_demanded_vector_elts(c, .{n, 0}, xl_low_bits(cast(s64) mvt_vector_num_elements(vt))) return .{n, 0};
    // (canonicalizeShuffleWithOp: not ported)
    return SD_NULL;
}
