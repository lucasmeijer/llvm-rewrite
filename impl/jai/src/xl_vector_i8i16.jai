// v8i16 / v16i8 shuffle lowering for SSE2 (no SSSE3 PSHUFB, no SSE4.1 blends): the parts of
// llvm/lib/Target/X86/X86ISelLowering.cpp lowerV8I16Shuffle / lowerV16I8Shuffle that come after the shift, unpack
// and widen-via-duplication cases handled in xl_vector.jai's xl_lower_vector_shuffle:
//   lowerV8I16GeneralSingleInputShuffle (ported in full), lowerShuffleAsBitBlend, canLowerByDroppingElements +
//   the PACKUS compaction paths, lowerShuffleAsDecomposedShuffleMerge (without the permute-and-unpack /
//   blend-and-permute / unpack-and-permute / rotate-and-permute shortcuts: the decomposition into single-input
//   shuffles plus a bit blend or unpack is always correct), and the single-input v16i8 unpack-to-v8i16 + PACKUS
//   path.
// Not ported (different instruction choice, same result): lowerShuffleAsZeroOrAnyExtend, lowerShuffleWithPACK,
// lowerShuffleAsBitMask, lowerShuffleAsByteShiftMask, lowerShuffleAsElementInsertion, lowerShuffleAsByteRotate,
// lowerShuffleAsBitRotate.

xl_is_undef_or_in_range :: (m: [] s32, lo: s32, hi: s32) -> bool {
    for m if it >= 0 && (it < lo || it >= hi) return false;
    return true;
}
// isSequentialOrUndefInRange(Mask, Pos, Size, Low)
xl_is_sequential_or_undef_in_range :: (m: [] s32, pos: s32, size: s32, low: s32) -> bool {
    for i: 0..size - 1 { v := m[pos + i]; if v >= 0 && v != low + i return false; }
    return true;
}
xl_is_noop_shuffle_mask :: (m: [] s32) -> bool {
    for m if it >= 0 && it != it_index return false;
    return true;
}
// ShuffleVectorSDNode::isSplatMask (all defined elements equal; an all-undef mask is a splat)
xl_is_splat_mask :: (m: [] s32) -> bool {
    v: s32 = -1;
    for m { if it < 0 continue; if v < 0 v = it; else if it != v return false; }
    return true;
}
xl_splat_mask_index :: (m: [] s32) -> s32 { for m if it >= 0 return it; return 0; }

xl_pshuf_node :: (dag: *Sel_Dag, opc: u32, vt: MVT, v: SDValue, m: [] s32) -> SDValue {
    return sd_get_node(dag, opc, vt, v, xl_imm8(dag, xl_shuffle_imm8(m)));
}

xl_sorted_unique :: (src: [] s32) -> [..] s32 {
    out: [..] s32; out.allocator = temp;
    for src if it >= 0 array_add(*out, it);
    // insertion sort + unique
    for i: 1..out.count - 1 { j := i; while j > 0 && out[j - 1] > out[j] { t := out[j]; out[j] = out[j - 1]; out[j - 1] = t; j -= 1; } }
    k := 0;
    for i: 0..out.count - 1 { if k > 0 && out[k - 1] == out[i] continue; out[k] = out[i]; k += 1; }
    out.count = k;
    return out;
}
xl_lower_bound :: (a: [] s32, v: s32) -> s64 { i := 0; while i < a.count && a[i] < v i += 1; return i; }
xl_contains :: (a: [] s32, v: s32) -> bool { for a if it == v return true; return false; }
xl_count :: (a: [] s32, v: s32) -> s64 { n := 0; for a if it == v n += 1; return n; }
xl_replace :: (a: [] s32, from: s32, to: s32) { for * a if it.* == from it.* = to; }
xl_slice :: (a: [] s32, start: s64, count: s64) -> [] s32 { r: [] s32; r.data = a.data + start; r.count = count; return r; }

// lowerV8I16GeneralSingleInputShuffle (mask is modified, like LLVM's MutableArrayRef)
xl_lower_v8i16_general_single_input_shuffle :: (dag: *Sel_Dag, vt: MVT, v_in: SDValue, mask: [] s32) -> SDValue {
    v := v_in;
    pshufd_vt := mvt_get_vector_vt(.i32, mvt_vector_num_elements(vt) / 2);
    lo_mask := xl_slice(mask, 0, 4);
    hi_mask := xl_slice(mask, 4, 4);

    if xl_is_undef_or_in_range(lo_mask, 0, 4) && xl_is_sequential_or_undef_in_range(hi_mask, 0, 4, 4)
        return xl_pshuf_node(dag, X86ISD.PSHUFLW, vt, v, lo_mask);
    if xl_is_undef_or_in_range(hi_mask, 4, 8) && xl_is_sequential_or_undef_in_range(lo_mask, 0, 4, 0) {
        for i: 0..3 if hi_mask[i] >= 0 hi_mask[i] -= 4;
        return xl_pshuf_node(dag, X86ISD.PSHUFHW, vt, v, hi_mask);
    }

    lo_inputs := xl_sorted_unique(lo_mask);
    hi_inputs := xl_sorted_unique(hi_mask);
    num_l_to_l := xl_lower_bound(lo_inputs, 4);
    num_h_to_l := lo_inputs.count - num_l_to_l;
    num_l_to_h := xl_lower_bound(hi_inputs, 4);
    num_h_to_h := hi_inputs.count - num_l_to_h;
    l_to_l := xl_slice(lo_inputs, 0, num_l_to_l);
    l_to_h := xl_slice(hi_inputs, 0, num_l_to_h);
    h_to_l := xl_slice(lo_inputs, num_l_to_l, num_h_to_l);
    h_to_h := xl_slice(hi_inputs, num_l_to_h, num_h_to_h);

    shuffle_dword_pairs :: (dag: *Sel_Dag, vt: MVT, pshufd_vt: MVT, v: SDValue, half: [] s32, dmask: [] s32, op: u32) -> SDValue {
        r := xl_pshuf_node(dag, op, vt, v, half);
        r = xl_bitcast(dag, pshufd_vt, r);
        r = xl_pshuf_node(dag, X86ISD.PSHUFD, pshufd_vt, r, dmask);
        return xl_bitcast(dag, vt, r);
    }

    if (num_h_to_l + num_h_to_h) == 0 || (num_l_to_l + num_l_to_h) == 0 {
        pshufd_mask: [4] s32 = .[-1, -1, -1, -1];
        pairs: [4][2] s32; npairs := 0;
        d_offset: s32 = ifx (num_h_to_l + num_h_to_h) == 0 then cast(s32) 0 else 2;
        for dword: 0..3 {
            m0 := mask[2 * dword]; m1 := mask[2 * dword + 1];
            if m0 >= 0 m0 = m0 % 4;
            if m1 >= 0 m1 = m1 % 4;
            if m0 < 0 && m1 < 0 continue;
            matched := false;
            for j: 0..npairs - 1 {
                p := *pairs[j];
                if (m0 < 0 || p.*[0] < 0 || p.*[0] == m0) && (m1 < 0 || p.*[1] < 0 || p.*[1] == m1) {
                    if m0 >= 0 p.*[0] = m0;
                    if m1 >= 0 p.*[1] = m1;
                    pshufd_mask[dword] = d_offset + cast(s32) j;
                    matched = true;
                    break;
                }
            }
            if !matched {
                pshufd_mask[dword] = d_offset + cast(s32) npairs;
                pairs[npairs] = .[m0, m1];
                npairs += 1;
            }
        }
        if npairs <= 2 {
            while npairs < 2 { pairs[npairs] = .[-1, -1]; npairs += 1; }
            half: [4] s32 = .[pairs[0][0], pairs[0][1], pairs[1][0], pairs[1][1]];
            if xl_is_splat_mask(pshufd_mask) && xl_is_splat_mask(half) {
                s := xl_splat_mask_index(half);
                for * half it.* = s;
                pshufd_mask[0] = d_offset; pshufd_mask[2] = d_offset;
                pshufd_mask[1] = d_offset + 1; pshufd_mask[3] = d_offset + 1;
            }
            if (num_h_to_l + num_h_to_h) == 0 return shuffle_dword_pairs(dag, vt, pshufd_vt, v, half, pshufd_mask, X86ISD.PSHUFLW);
            if (num_l_to_l + num_l_to_h) == 0 return shuffle_dword_pairs(dag, vt, pshufd_vt, v, half, pshufd_mask, X86ISD.PSHUFHW);
        }
    }

    // balanceSides
    balance_sides :: (dag: *Sel_Dag, vt: MVT, pshufd_vt: MVT, v_in: SDValue, mask: [] s32, a_to_a: [] s32, b_to_a: [] s32,
                      b_to_b: [] s32, a_to_b: [] s32, a_offset: s32, b_offset: s32) -> SDValue {
        v := v_in;
        three_a := a_to_a.count == 3;
        a_dword: s32 = 0; b_dword: s32 = 0;
        triple_offset := ifx three_a then a_offset else b_offset;
        triple_inputs := ifx three_a then a_to_a else b_to_a;
        one_input := ifx three_a then b_to_a[0] else a_to_a[0];
        triple_sum: s32 = 0 + 1 + 2 + 3 + 4 * triple_offset;
        for triple_inputs triple_sum -= it;
        triple_non_input_idx := triple_sum;
        if three_a { a_dword = triple_non_input_idx / 2; b_dword = (one_input / 2) ^ 1; }
        else       { b_dword = triple_non_input_idx / 2; a_dword = (one_input / 2) ^ 1; }

        if b_to_b.count == 2 && a_to_b.count == 2 {
            nfa := xl_count(a_to_b, 2 * a_dword) + xl_count(a_to_b, 2 * a_dword + 1);
            nfb := xl_count(b_to_b, 2 * b_dword) + xl_count(b_to_b, 2 * b_dword + 1);
            if (nfa == 1 && (nfb == 0 || nfb == 2)) || (nfb == 1 && (nfa == 0 || nfa == 2)) {
                fix_flipped :: (dag: *Sel_Dag, v: *SDValue, mask: [] s32, pinned: s32, dword: s32, inputs: [] s32) {
                    fix_idx := pinned ^ 1;
                    is_fix_idx_input := xl_contains(inputs, pinned ^ 1);
                    fix_free_idx: s32 = 2 * (dword ^ (ifx pinned / 2 == dword then cast(s32) 1 else 0));
                    is_fix_free := xl_contains(inputs, fix_free_idx);
                    if is_fix_idx_input == is_fix_free fix_free_idx += 1;
                    half: [4] s32 = .[0, 1, 2, 3];
                    t := half[fix_free_idx % 4]; half[fix_free_idx % 4] = half[fix_idx % 4]; half[fix_idx % 4] = t;
                    nvt := mvt_get_vector_vt(.i16, cast(u32) (mvt_size_in_bits(sd_vt(dag, v.*)) / 16));
                    v.* = xl_pshuf_node(dag, cast(u32) ifx fix_idx < 4 then X86ISD.PSHUFLW else X86ISD.PSHUFHW, nvt, v.*, half);
                    for * mask {
                        if it.* >= 0 && it.* == fix_idx it.* = fix_free_idx;
                        else if it.* >= 0 && it.* == fix_free_idx it.* = fix_idx;
                    }
                }
                if nfb != 0 {
                    pinned := ifx b_to_a.count == 3 then triple_non_input_idx else one_input;
                    fix_flipped(dag, *v, mask, pinned, b_dword, b_to_b);
                } else {
                    pinned := ifx three_a then triple_non_input_idx else one_input;
                    fix_flipped(dag, *v, mask, pinned, a_dword, a_to_b);
                }
            }
        }
        dmask: [4] s32 = .[0, 1, 2, 3];
        dmask[a_dword] = b_dword;
        dmask[b_dword] = a_dword;
        v = xl_bitcast(dag, vt, xl_pshuf_node(dag, X86ISD.PSHUFD, pshufd_vt, xl_bitcast(dag, pshufd_vt, v), dmask));
        for * mask {
            if it.* >= 0 && it.* / 2 == a_dword it.* = 2 * b_dword + it.* % 2;
            else if it.* >= 0 && it.* / 2 == b_dword it.* = 2 * a_dword + it.* % 2;
        }
        return xl_lower_v8i16_general_single_input_shuffle(dag, vt, v, mask);
    }
    if (num_l_to_l == 3 && num_h_to_l == 1) || (num_l_to_l == 1 && num_h_to_l == 3)
        return balance_sides(dag, vt, pshufd_vt, v, mask, l_to_l, h_to_l, h_to_h, l_to_h, 0, 4);
    if (num_h_to_h == 3 && num_l_to_h == 1) || (num_h_to_h == 1 && num_l_to_h == 3)
        return balance_sides(dag, vt, pshufd_vt, v, mask, h_to_h, l_to_h, l_to_l, h_to_l, 4, 0);

    pshufl: [4] s32 = .[-1, -1, -1, -1];
    pshufh: [4] s32 = .[-1, -1, -1, -1];
    pshufd: [4] s32 = .[-1, -1, -1, -1];

    fix_in_place :: (pshufd: [] s32, in_place: [] s32, incoming: [] s32, source_half: [] s32, half_mask: [] s32, half_offset: s32) {
        if in_place.count == 0 return;
        if in_place.count == 1 {
            source_half[in_place[0] - half_offset] = in_place[0] - half_offset;
            pshufd[in_place[0] / 2] = in_place[0] / 2;
            return;
        }
        if incoming.count == 0 {
            for input: in_place {
                source_half[input - half_offset] = input - half_offset;
                pshufd[input / 2] = input / 2;
            }
            return;
        }
        assert(in_place.count == 2, "Cannot handle 3 or 4 inputs!");
        source_half[in_place[0] - half_offset] = in_place[0] - half_offset;
        adj := in_place[0] ^ 1;
        source_half[adj - half_offset] = in_place[1] - half_offset;
        xl_replace(half_mask, in_place[1], adj);
        pshufd[adj / 2] = adj / 2;
    }
    fix_in_place(pshufd, l_to_l, h_to_l, pshufl, lo_mask, 0);
    fix_in_place(pshufd, h_to_h, l_to_h, pshufh, hi_mask, 4);

    move_inputs :: (pshufd: [] s32, incoming: [] s32, existing: [] s32, source_half: [] s32, half_mask: [] s32,
                    final_source_half: [] s32, source_offset: s32, dest_offset: s32) {
        is_word_clobbered :: (sh: [] s32, w: s32) -> bool { return sh[w] >= 0 && sh[w] != w; }
        is_dword_clobbered :: (sh: [] s32, w: s32) -> bool { return is_word_clobbered(sh, w & ~cast(s32) 1) || is_word_clobbered(sh, w | 1); }
        if incoming.count == 0 return;
        if existing.count == 0 {
            for * input_p: incoming {
                input := input_p.*;
                if is_word_clobbered(source_half, input - source_offset) {
                    s := source_half[input - source_offset];
                    if source_half[s] < 0 {
                        source_half[s] = input - source_offset;
                        for * half_mask {
                            if it.* == s + source_offset it.* = input;
                            else if it.* == input it.* = s + source_offset;
                        }
                    }
                    input = source_half[input - source_offset] + source_offset;
                }
                k := (input - source_offset + dest_offset) / 2;
                if pshufd[k] < 0 pshufd[k] = input / 2;
            }
            for * half_mask if it.* >= source_offset && it.* < source_offset + 4 it.* = it.* - source_offset + dest_offset;
            return;
        }
        if incoming.count == 1 {
            if is_word_clobbered(source_half, incoming[0] - source_offset) {
                free: s32 = 0; while free < 4 && source_half[free] >= 0 free += 1;
                input_fixed := free + source_offset;
                source_half[input_fixed - source_offset] = incoming[0] - source_offset;
                xl_replace(half_mask, incoming[0], input_fixed);
                incoming[0] = input_fixed;
            }
        } else if incoming.count == 2 {
            if incoming[0] / 2 != incoming[1] / 2 || is_dword_clobbered(source_half, incoming[0] - source_offset) {
                f: [2] s32 = .[incoming[0] - source_offset, incoming[1] - source_offset];
                if !is_word_clobbered(source_half, f[0]) && source_half[f[0] ^ 1] < 0 {
                    source_half[f[0]] = f[0];
                    source_half[f[0] ^ 1] = f[1];
                    f[1] = f[0] ^ 1;
                } else if !is_word_clobbered(source_half, f[1]) && source_half[f[1] ^ 1] < 0 {
                    source_half[f[1]] = f[1];
                    source_half[f[1] ^ 1] = f[0];
                    f[0] = f[1] ^ 1;
                } else if source_half[2 * ((f[0] / 2) ^ 1)] < 0 && source_half[2 * ((f[0] / 2) ^ 1) + 1] < 0 {
                    source_half[2 * ((f[0] / 2) ^ 1)] = f[0];
                    source_half[2 * ((f[0] / 2) ^ 1) + 1] = f[1];
                    f[0] = 2 * ((f[0] / 2) ^ 1);
                    f[1] = 2 * ((f[0] / 2) ^ 1) + 1;   // (uses the updated f[0], as LLVM does)
                } else {
                    source_half[f[0] ^ 1] = f[1];
                    source_half[f[1]] = f[0] ^ 1;
                    for * final_source_half {
                        if it.* == (f[0] ^ 1) + source_offset it.* = f[1] + source_offset;
                        else if it.* == f[1] + source_offset it.* = (f[0] ^ 1) + source_offset;
                    }
                    f[1] = f[0] ^ 1;
                }
                for * half_mask {
                    if it.* == incoming[0] it.* = f[0] + source_offset;
                    else if it.* == incoming[1] it.* = f[1] + source_offset;
                }
                incoming[0] = f[0] + source_offset;
                incoming[1] = f[1] + source_offset;
            }
        } else {
            xl_fatal("lowerV8I16GeneralSingleInputShuffle: unhandled input size");
        }
        free_dword := (ifx pshufd[dest_offset / 2] < 0 then cast(s32) 0 else 1) + dest_offset / 2;
        assert(pshufd[free_dword] < 0, "DWord not free");
        pshufd[free_dword] = incoming[0] / 2;
        for * half_mask {
            for input: incoming if it.* == input { it.* = free_dword * 2 + input % 2; break; }
        }
    }
    move_inputs(pshufd, h_to_l, l_to_l, pshufh, lo_mask, hi_mask, 4, 0);
    move_inputs(pshufd, l_to_h, h_to_h, pshufl, hi_mask, lo_mask, 0, 4);

    if !xl_is_noop_shuffle_mask(pshufl) v = xl_pshuf_node(dag, X86ISD.PSHUFLW, vt, v, pshufl);
    if !xl_is_noop_shuffle_mask(pshufh) v = xl_pshuf_node(dag, X86ISD.PSHUFHW, vt, v, pshufh);
    if !xl_is_noop_shuffle_mask(pshufd)
        v = xl_bitcast(dag, vt, xl_pshuf_node(dag, X86ISD.PSHUFD, pshufd_vt, xl_bitcast(dag, pshufd_vt, v), pshufd));
    for lo_mask assert(it < 4, "Failed to lift all the high half inputs to the low mask!");
    for hi_mask assert(it < 0 || it >= 4, "Failed to lift all the low half inputs to the high mask!");
    if !xl_is_noop_shuffle_mask(lo_mask) v = xl_pshuf_node(dag, X86ISD.PSHUFLW, vt, v, lo_mask);
    for * hi_mask if it.* >= 0 it.* -= 4;
    if !xl_is_noop_shuffle_mask(hi_mask) v = xl_pshuf_node(dag, X86ISD.PSHUFHW, vt, v, hi_mask);
    return v;
}

// lowerShuffleAsBitBlend: V1 & M | V2 & ~M (getBitSelect with X86ISD::ANDNP)
xl_lower_shuffle_as_bit_blend :: (dag: *Sel_Dag, vt: MVT, v1: SDValue, v2: SDValue, mask: [] s32) -> SDValue {
    n := cast(s32) mask.count;
    evt := mvt_vector_element_type(vt);
    ops: [..] SDValue; ops.allocator = temp;
    for m, i: mask {
        if m >= 0 && m != i && m != i + n return SD_NULL;
        array_add(*ops, ifx m < n then sd_get_all_ones_constant(dag, evt) else sd_get_constant(dag, 0, evt));
    }
    m := sd_get_build_vector(dag, vt, ops);
    a := sd_get_node(dag, ISD.AND, vt, v1, m);
    b := sd_get_node(dag, X86ISD.ANDNP, vt, m, v2);
    return sd_get_node(dag, ISD.OR, vt, a, b);
}

// canLowerByDroppingElements(Mask, MatchEven, IsSingleInput)
xl_can_lower_by_dropping_elements :: (mask: [] s32, match_even: bool, is_single_input: bool) -> s32 {
    modulus := cast(u64) mask.count * (ifx is_single_input then cast(u64) 1 else 2);
    mod_mask := modulus - 1;
    offset: s64 = ifx match_even then 0 else 1;
    viable: [3] bool = .[true, true, true];
    for m, i: mask {
        if m < 0 continue;
        any := false;
        for j: 0..2 if viable[j] {
            n := cast(u64) (j + 1);
            if cast,no_check(u64) (cast(s64) m - offset) == (((cast(u64) i) << n) & mod_mask) any = true;
            else viable[j] = false;
        }
        if !any break;
    }
    for j: 0..2 if viable[j] return cast(s32) (j + 1);
    return 0;
}

// lowerShuffleAsDecomposedShuffleMerge (decomposition only; see the file header)
xl_lower_shuffle_as_decomposed_merge :: (dag: *Sel_Dag, vt: MVT, v1: SDValue, v2: SDValue, mask: [] s32) -> SDValue {
    n := cast(s32) mask.count;
    ebits := mvt_size_in_bits(mvt_vector_element_type(vt));
    is_alternating := true;
    v1m := NewArray(n, s32,, allocator = temp); v2m := NewArray(n, s32,, allocator = temp); fm := NewArray(n, s32,, allocator = temp);
    for i: 0..n - 1 { v1m[i] = -1; v2m[i] = -1; fm[i] = -1; }
    for i: 0..n - 1 {
        m := mask[i];
        if m >= 0 && m < n { v1m[i] = m; fm[i] = i; is_alternating &&= (i & 1) == 0; }
        else if m >= n { v2m[i] = m - n; fm[i] = i + n; is_alternating &&= (i & 1) == 1; }
    }
    if is_alternating && ebits < 32 {
        for i: 0..n - 1 { v1m[i] = -1; v2m[i] = -1; fm[i] = -1; }
        for j: 0..n - 1 {
            m := mask[j];
            if m >= 0 && m < n { v1m[j / 2] = m; fm[j] = j / 2; }
            else if m >= n { v2m[j / 2] = m - n; fm[j] = j / 2 + n; }
        }
    }
    a := sd_get_vector_shuffle(dag, vt, v1, sd_get_undef(dag, vt), v1m);
    b := sd_get_vector_shuffle(dag, vt, v2, sd_get_undef(dag, vt), v2m);
    return sd_get_vector_shuffle(dag, vt, a, b, fm);
}

// The rest of lowerV8I16Shuffle (after shift / unpack / in-place PSHUFLW+PSHUFHW in xl_vector.jai)
xl_lower_v8i16_shuffle_rest :: (dag: *Sel_Dag, v1: SDValue, v2: SDValue, mask: [] s32) -> SDValue {
    num_v2 := 0; for mask if it >= 8 num_v2 += 1;
    if num_v2 == 0 {
        m := array_copy(mask,, temp);
        return xl_lower_v8i16_general_single_input_shuffle(dag, .v8i16, v1, m);
    }
    bb := xl_lower_shuffle_as_bit_blend(dag, .v8i16, v1, v2, mask);
    if !sd_is_null(bb) return bb;
    // compaction (pre-SSE4.1, no SSSE3): sign-extend the kept words in place, then PACKSS
    shl_sra :: (dag: *Sel_Dag, v: SDValue, shl: bool) -> SDValue {
        r := xl_bitcast(dag, .v4i32, v);
        if shl r = sd_get_node(dag, X86ISD.VSHLI, .v4i32, r, xl_imm8(dag, 16));
        return sd_get_node(dag, X86ISD.VSRAI, .v4i32, r, xl_imm8(dag, 16));
    }
    even := xl_can_lower_by_dropping_elements(mask, true, false);
    if even == 1 return sd_get_node(dag, X86ISD.PACKSS, .v8i16, shl_sra(dag, v1, true), shl_sra(dag, v2, true));
    odd := xl_can_lower_by_dropping_elements(mask, false, false);
    if odd == 1 return sd_get_node(dag, X86ISD.PACKSS, .v8i16, shl_sra(dag, v1, false), shl_sra(dag, v2, false));
    return xl_lower_shuffle_as_decomposed_merge(dag, .v8i16, v1, v2, mask);
}

// The rest of lowerV16I8Shuffle for SSE2 (after shift / unpack / widen-via-duplication in xl_vector.jai)
xl_lower_v16i8_shuffle_rest :: (dag: *Sel_Dag, v1_in: SDValue, v2_in: SDValue, mask: [] s32) -> SDValue {
    v1 := v1_in; v2 := v2_in;
    num_v2 := 0; for mask if it >= 16 num_v2 += 1;
    bb := xl_lower_shuffle_as_bit_blend(dag, .v16i8, v1, v2, mask);
    if !sd_is_null(bb) return bb;
    is_single_input := sd_is_undef(dag, v2);
    num_even_drops := xl_can_lower_by_dropping_elements(mask, true, is_single_input);
    if num_even_drops {
        ops: [8] SDValue;
        for i: 0..7 ops[i] = sd_get_constant(dag, 0, .i16);
        step := cast(s32) 1 << (num_even_drops - 1);
        i: s32 = 0;
        while i < 8 { ops[i] = sd_get_constant(dag, 0xFF, .i16); i += step; }
        word_clear := sd_get_build_vector(dag, .v8i16, ops);
        v1 = sd_get_node(dag, ISD.AND, .v8i16, xl_bitcast(dag, .v8i16, v1), word_clear);
        if !is_single_input v2 = sd_get_node(dag, ISD.AND, .v8i16, xl_bitcast(dag, .v8i16, v2), word_clear);
        result := sd_get_node(dag, X86ISD.PACKUS, .v16i8, v1, ifx is_single_input then v1 else v2);
        for 1..num_even_drops - 1 {
            r16 := xl_bitcast(dag, .v8i16, result);
            result = sd_get_node(dag, X86ISD.PACKUS, .v16i8, r16, r16);
        }
        return result;
    }
    num_odd_drops := xl_can_lower_by_dropping_elements(mask, false, is_single_input);
    if num_odd_drops == 1 {
        v1 = sd_get_node(dag, X86ISD.VSRLI, .v8i16, xl_bitcast(dag, .v8i16, v1), xl_imm8(dag, 8));
        if !is_single_input v2 = sd_get_node(dag, X86ISD.VSRLI, .v8i16, xl_bitcast(dag, .v8i16, v2), xl_imm8(dag, 8));
        return sd_get_node(dag, X86ISD.PACKUS, .v16i8, v1, ifx is_single_input then v1 else v2);
    }
    if num_v2 > 0 return xl_lower_shuffle_as_decomposed_merge(dag, .v16i8, v1, v2, mask);

    // single input: unpack to two v8i16 halves (or mask the even bytes), shuffle the words, PACKUS
    v := v1;
    lo_blend: [8] s32 = .[-1, -1, -1, -1, -1, -1, -1, -1];
    hi_blend: [8] s32 = .[-1, -1, -1, -1, -1, -1, -1, -1];
    for i: 0..15 if mask[i] >= 0 { if i < 8 lo_blend[i] = mask[i]; else hi_blend[i % 8] = mask[i]; }
    v_lo, v_hi: SDValue;
    any_odd := false;
    for lo_blend if it >= 0 && it % 2 == 1 any_odd = true;
    for hi_blend if it >= 0 && it % 2 == 1 any_odd = true;
    if !any_odd {
        v_lo = sd_get_node(dag, ISD.AND, .v8i16, xl_bitcast(dag, .v8i16, v), sd_get_splat_build_vector(dag, .v8i16, sd_get_constant(dag, 0x00FF, .i16)));
        v_hi = sd_get_undef(dag, .v8i16);
        for * lo_blend if it.* >= 0 it.* /= 2;
        for * hi_blend if it.* >= 0 it.* /= 2;
    } else {
        zero := xl_get_zero_vector(dag, .v16i8);
        v_lo = xl_bitcast(dag, .v8i16, sd_get_node(dag, X86ISD.UNPCKL, .v16i8, v, zero));
        v_hi = xl_bitcast(dag, .v8i16, sd_get_node(dag, X86ISD.UNPCKH, .v16i8, v, zero));
    }
    lo_v := sd_get_vector_shuffle(dag, .v8i16, v_lo, v_hi, lo_blend);
    hi_v := sd_get_vector_shuffle(dag, .v8i16, v_lo, v_hi, hi_blend);
    return sd_get_node(dag, X86ISD.PACKUS, .v16i8, lo_v, hi_v);
}

// ---------------------------------------------------------------- vector BSWAP / BITREVERSE (LegalizeVectorOps.cpp)

// createBSWAPShuffleMask
xl_bswap_shuffle_mask :: (vt: MVT) -> [] s32 {
    bytes := cast(s32) (mvt_size_in_bits(mvt_vector_element_type(vt)) / 8);
    ne := cast(s32) mvt_vector_num_elements(vt);
    m := NewArray(ne * bytes, s32,, allocator = temp);
    k := 0;
    for i: 0..ne - 1 { j := bytes - 1; while j >= 0 { m[k] = i * bytes + j; k += 1; j -= 1; } }
    return m;
}
xl_vec_bit_ops_legal :: (st: *X86_Lowering, vt: MVT) -> bool {
    return xl_is_operation_legal_or_custom(st, ISD.SHL, vt) && xl_is_operation_legal_or_custom(st, ISD.SRL, vt)
        && xl_is_operation_legal_or_custom_or_promote(st, ISD.AND, vt) && xl_is_operation_legal_or_custom_or_promote(st, ISD.OR, vt);
}
// X86TargetLowering::isShuffleMaskLegal: any mask of a legal, non-64-bit, non-i1 vector type
xl_is_shuffle_mask_legal :: (st: *X86_Lowering, vt: MVT) -> bool {
    return mvt_size_in_bits(vt) != 64 && mvt_vector_element_type(vt) != .i1 && xl_is_type_legal(st, vt);
}

// TargetLowering::expandBITREVERSE for a vector (splat masks, shift amounts of the vector type)
xl_expand_bitreverse_vector :: (dag: *Sel_Dag, vt: MVT, x: SDValue) -> SDValue {
    evt := mvt_vector_element_type(vt);
    sz := mvt_size_in_bits(evt);
    if sz < 8 || (sz & (sz - 1)) != 0 xl_fatal(tprint("unsupported: vector BITREVERSE of %", mvt_name(vt)));
    t := ifx sz > 8 then sd_get_node(dag, ISD.BSWAP, vt, x) else x;
    splat :: (dag: *Sel_Dag, vt: MVT, evt: MVT, c: u64) -> SDValue { return sd_get_splat_build_vector(dag, vt, sd_get_constant(dag, c, evt)); }
    swap :: (dag: *Sel_Dag, vt: MVT, evt: MVT, t: SDValue, amt: u64, mask: u64) -> SDValue {
        m := splat(dag, vt, evt, mask);
        a := sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.SRL, vt, t, splat(dag, vt, evt, amt)), m);
        b := sd_get_node(dag, ISD.SHL, vt, sd_get_node(dag, ISD.AND, vt, t, m), splat(dag, vt, evt, amt));
        return sd_get_node(dag, ISD.OR, vt, a, b);
    }
    t = swap(dag, vt, evt, t, 4, xl_splat_byte(0x0F, sz));
    t = swap(dag, vt, evt, t, 2, xl_splat_byte(0x33, sz));
    t = swap(dag, vt, evt, t, 1, xl_splat_byte(0x55, sz));
    return t;
}

// VectorLegalizer::ExpandBSWAP / ExpandBITREVERSE (SD_NULL: unroll, not ported)
xl_expand_vector_bits :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if opc == ISD.BSWAP {
        m := xl_bswap_shuffle_mask(vt);
        bvt := mvt_get_vector_vt(.i8, cast(u32) m.count);
        if xl_is_shuffle_mask_legal(st, bvt) {
            o := xl_bitcast(dag, bvt, sd_op(dag, n, 0));
            o = sd_get_vector_shuffle(dag, bvt, o, sd_get_poison(dag, bvt), m);
            return xl_bitcast(dag, vt, o);
        }
        xl_fatal(tprint("unsupported: vector BSWAP of %", mvt_name(vt)));
    }
    if opc == ISD.BITREVERSE {
        evt := mvt_vector_element_type(vt);
        if xl_is_operation_legal_or_custom(st, ISD.BITREVERSE, evt) xl_fatal(tprint("unsupported: unrolling vector BITREVERSE of %", mvt_name(vt)));
        bits := mvt_size_in_bits(evt);
        if bits > 8 && bits % 8 == 0 {
            m := xl_bswap_shuffle_mask(vt);
            bvt := mvt_get_vector_vt(.i8, cast(u32) m.count);
            if xl_is_shuffle_mask_legal(st, bvt) && (xl_is_operation_legal_or_custom(st, ISD.BITREVERSE, bvt) || xl_vec_bit_ops_legal(st, bvt)) {
                o := xl_bitcast(dag, bvt, sd_op(dag, n, 0));
                o = sd_get_vector_shuffle(dag, bvt, o, sd_get_poison(dag, bvt), m);
                o = sd_get_node(dag, ISD.BITREVERSE, bvt, o);
                return xl_bitcast(dag, vt, o);
            }
        }
        if xl_vec_bit_ops_legal(st, vt) return xl_expand_bitreverse_vector(dag, vt, sd_op(dag, n, 0));
        xl_fatal(tprint("unsupported: unrolling vector BITREVERSE of %", mvt_name(vt)));
    }
    return SD_NULL;
}

// LowerShiftByScalarImmediate, v16i8 (SSE2): shift as v8i16 and mask, SHL 1 = ADD, SRA 7 = PCMPGT(0, R),
// SRA = sub(xor(lshr(R, Amt), M), M)
xl_lower_v16i8_shift_by_imm :: (dag: *Sel_Dag, opc: u32, r_in: SDValue, amt: SDValue, c: u64) -> SDValue {
    vt := MVT.v16i8;
    r := r_in;
    splat8 :: (dag: *Sel_Dag, v: u64) -> SDValue { return sd_get_splat_build_vector(dag, .v16i8, sd_get_constant(dag, v & 0xFF, .i8)); }
    if opc == ISD.SHL && c == 1 {
        r = sd_get_node(dag, ISD.FREEZE, vt, r);
        return sd_get_node(dag, ISD.ADD, vt, r, r);
    }
    if opc == ISD.SRA && c == 7 return sd_get_node(dag, X86ISD.PCMPGT, vt, xl_get_zero_vector(dag, vt), r);
    if opc == ISD.SHL {
        shl := sd_get_node(dag, X86ISD.VSHLI, .v8i16, xl_bitcast(dag, .v8i16, r), xl_imm8(dag, c));
        return sd_get_node(dag, ISD.AND, vt, xl_bitcast(dag, vt, shl), splat8(dag, ((cast(u64) 0xFF) << c) & 0xFF));
    }
    if opc == ISD.SRL {
        srl := sd_get_node(dag, X86ISD.VSRLI, .v8i16, xl_bitcast(dag, .v8i16, r), xl_imm8(dag, c));
        return sd_get_node(dag, ISD.AND, vt, xl_bitcast(dag, vt, srl), splat8(dag, (cast(u64) 0xFF) >> c));
    }
    // SRA
    res := sd_get_node(dag, ISD.SRL, vt, r, amt);
    m := splat8(dag, (cast(u64) 128) >> c);
    res = sd_get_node(dag, ISD.XOR, vt, res, m);
    return sd_get_node(dag, ISD.SUB, vt, res, m);
}
