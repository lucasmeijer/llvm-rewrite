// SelectionDAG::computeKnownBits / ComputeNumSignBits / SignBitIsZero / MaskedValueIsZero for scalar integers up
// to 64 bits, with the KnownBits arithmetic they use.
// Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (computeKnownBits, ComputeNumSignBits),
// llvm/lib/Support/KnownBits.cpp (computeForAddCarry, computeForAddSub, udiv, urem, umin/umax, shifts by a
// constant) and X86TargetLowering::computeKnownBitsForTargetNode / ComputeNumSignBitsForTargetNode
// (X86ISelLowering.cpp: X86ISD::SETCC, SETCC_CARRY, CMOV).
//
// Subset: vectors, wider integers and the node kinds not listed in sd_known_bits_impl know nothing (a smaller
// answer than LLVM's is always safe: folds that need known bits just don't fire). Shifts by a non-constant amount
// use only the minimum amount (LLVM also intersects every possible amount).

Sd_Known :: struct {
    zero: u64;
    one: u64;
    bits: u32;   // 0: not a scalar integer of at most 64 bits (nothing known)
}

kb_mask :: inline (bits: u32) -> u64 { if bits >= 64 return ~cast(u64) 0; return ((cast(u64) 1) << bits) - 1; }
kb_unknown :: (bits: u32) -> Sd_Known { return .{0, 0, bits}; }
kb_constant :: (v: u64, bits: u32) -> Sd_Known { m := kb_mask(bits); return .{~v & m, v & m, bits}; }
kb_is_unknown :: (k: Sd_Known) -> bool { return k.zero == 0 && k.one == 0; }
kb_is_constant :: (k: Sd_Known) -> bool { return k.bits != 0 && (k.zero | k.one) == kb_mask(k.bits); }
kb_sign :: inline (k: Sd_Known) -> u64 { return (cast(u64) 1) << (k.bits - 1); }
kb_is_non_negative :: (k: Sd_Known) -> bool { return k.bits != 0 && (k.zero & kb_sign(k)) != 0; }
kb_is_negative :: (k: Sd_Known) -> bool { return k.bits != 0 && (k.one & kb_sign(k)) != 0; }
kb_min_value :: (k: Sd_Known) -> u64 { return k.one; }
kb_max_value :: (k: Sd_Known) -> u64 { return ~k.zero & kb_mask(k.bits); }
// countl_zero / countl_one / countr_zero of a `bits`-wide value
kb_clz :: (v: u64, bits: u32) -> u32 { n: u32 = 0; i := cast(s32) bits - 1; while i >= 0 && ((v >> cast(u64) i) & 1) == 0 { n += 1; i -= 1; } return n; }
kb_clo :: (v: u64, bits: u32) -> u32 { n: u32 = 0; i := cast(s32) bits - 1; while i >= 0 && ((v >> cast(u64) i) & 1) == 1 { n += 1; i -= 1; } return n; }
kb_ctz :: (v: u64, bits: u32) -> u32 { n: u32 = 0; while n < bits && ((v >> n) & 1) == 0 n += 1; return n; }
kb_count_min_leading_zeros :: (k: Sd_Known) -> u32 { return kb_clo(k.zero, k.bits); }
kb_count_min_leading_ones :: (k: Sd_Known) -> u32 { return kb_clo(k.one, k.bits); }
kb_count_max_leading_zeros :: (k: Sd_Known) -> u32 { return kb_clz(k.one, k.bits); }
kb_count_min_trailing_zeros :: (k: Sd_Known) -> u32 { return kb_ctz(~k.zero, k.bits); }
kb_count_max_trailing_zeros :: (k: Sd_Known) -> u32 { return kb_ctz(k.one, k.bits); }
// setHighBits(n) / setLowBits(n) of a `bits`-wide mask
kb_high_bits :: (n: u32, bits: u32) -> u64 { if n == 0 return 0; if n >= bits return kb_mask(bits); return kb_mask(bits) & ~kb_mask(bits - n); }
kb_intersect :: (a: Sd_Known, b: Sd_Known) -> Sd_Known { return .{a.zero & b.zero, a.one & b.one, a.bits}; }
kb_zext :: (k: Sd_Known, bits: u32) -> Sd_Known { return .{k.zero | (kb_mask(bits) & ~kb_mask(k.bits)), k.one, bits}; }
kb_anyext :: (k: Sd_Known, bits: u32) -> Sd_Known { return .{k.zero, k.one, bits}; }
kb_trunc :: (k: Sd_Known, bits: u32) -> Sd_Known { m := kb_mask(bits); return .{k.zero & m, k.one & m, bits}; }
kb_sext :: (k: Sd_Known, bits: u32) -> Sd_Known {
    ext := kb_mask(bits) & ~kb_mask(k.bits);
    r := Sd_Known.{k.zero, k.one, bits};
    if k.zero & kb_sign(k) r.zero |= ext;
    if k.one & kb_sign(k) r.one |= ext;
    return r;
}

// ::computeForAddCarry (KnownBits.cpp)
kb_add_carry :: (lhs: Sd_Known, rhs: Sd_Known, carry_zero: bool, carry_one: bool) -> Sd_Known {
    m := kb_mask(lhs.bits);
    possible_sum_zero := (kb_max_value(lhs) + kb_max_value(rhs) + (ifx carry_zero then cast(u64) 0 else 1)) & m;
    possible_sum_one := (kb_min_value(lhs) + kb_min_value(rhs) + (ifx carry_one then cast(u64) 1 else 0)) & m;
    carry_known_zero := ~(possible_sum_zero ^ lhs.zero ^ rhs.zero) & m;
    carry_known_one := (possible_sum_one ^ lhs.one ^ rhs.one) & m;
    known := (lhs.zero | lhs.one) & (rhs.zero | rhs.one) & (carry_known_zero | carry_known_one);
    return .{~possible_sum_zero & known & m, possible_sum_one & known, lhs.bits};
}

// KnownBits::computeForAddSub
kb_add_sub :: (add: bool, nsw: bool, nuw: bool, lhs: Sd_Known, rhs: Sd_Known) -> Sd_Known {
    bits := lhs.bits;
    m := kb_mask(bits);
    out := kb_unknown(bits);
    if kb_is_unknown(lhs) && kb_is_unknown(rhs) return out;
    if !kb_is_unknown(lhs) && !kb_is_unknown(rhs) {
        if add out = kb_add_carry(lhs, rhs, true, false);
        else out = kb_add_carry(lhs, .{rhs.one, rhs.zero, bits}, false, true);
    }
    sign := (cast(u64) 1) << (bits - 1);
    if nuw {
        if add {
            a := kb_min_value(lhs); b := kb_min_value(rhs);
            min_val := a + b; if min_val < a || min_val > m min_val = m;   // uadd_sat
            if nsw {
                nb := kb_clo(min_val & (m >> 1), bits - 1);
                out.one |= kb_high_bits(nb, bits - 1);
            }
            out.one |= kb_high_bits(kb_clo(min_val, bits), bits);
        } else {
            a := kb_max_value(lhs); b := kb_min_value(rhs);
            max_val := ifx a > b then a - b else cast(u64) 0;   // usub_sat
            if nsw {
                nb := kb_clz(max_val & (m >> 1), bits - 1);
                out.zero |= kb_high_bits(nb, bits - 1);
            }
            out.zero |= kb_high_bits(kb_clz(max_val, bits), bits);
        }
    }
    if nsw {
        smin :: (k: Sd_Known) -> s64 { v := k.one; if !(k.zero & kb_sign(k)) v |= kb_sign(k); return kb_sext_val(v, k.bits); }
        smax :: (k: Sd_Known) -> s64 { v := kb_max_value(k); if !(k.one & kb_sign(k)) v &= ~kb_sign(k); return kb_sext_val(v, k.bits); }
        lo, hi: s64;
        if bits == 64 { lo = cast,no_check(s64) 0x8000_0000_0000_0000; hi = 0x7FFF_FFFF_FFFF_FFFF; }
        else { hi = ((cast(s64) 1) << (bits - 1)) - 1; lo = -hi - 1; }
        sat :: (a: s64, b: s64, add: bool, lo: s64, hi: s64) -> s64 {
            // saturating add/sub in `bits` bits (inputs are in range; compute in 128 bits through overflow checks)
            r: s64; ov: bool;
            if add { r = a + b; ov = (b > 0 && r < a) || (b < 0 && r > a); if ov return ifx b > 0 then hi else lo; }
            else { r = a - b; ov = (b < 0 && r < a) || (b > 0 && r > a); if ov return ifx b < 0 then hi else lo; }
            if r > hi return hi;
            if r < lo return lo;
            return r;
        }
        min_val, max_val: s64;
        if add { min_val = sat(smin(lhs), smin(rhs), true, lo, hi); max_val = sat(smax(lhs), smax(rhs), true, lo, hi); }
        else { min_val = sat(smin(lhs), smax(rhs), false, lo, hi); max_val = sat(smax(lhs), smin(rhs), false, lo, hi); }
        if min_val >= 0 {
            nb := kb_clo((cast,no_check(u64) min_val) & (m >> 1), bits - 1);
            out.one |= kb_high_bits(nb, bits - 1);
            out.zero |= sign;
        }
        if max_val < 0 {
            nb := kb_clz((cast,no_check(u64) max_val) & (m >> 1), bits - 1);
            out.zero |= kb_high_bits(nb, bits - 1);
            out.one |= sign;
        }
    }
    return out;
}
kb_sext_val :: (v: u64, bits: u32) -> s64 {
    if bits >= 64 return cast,no_check(s64) v;
    sh := 64 - bits;
    return (cast,no_check(s64) (v << sh)) >> sh;
}

// the high `bits` bits of the 2*bits-bit product a*b (a, b < 2^bits)
kb_umul_hi :: (a: u64, b: u64, bits: u32) -> u64 {
    // 64x64 -> 128 via 32-bit halves
    al := a & 0xFFFF_FFFF; ah := a >> 32; bl := b & 0xFFFF_FFFF; bh := b >> 32;
    ll := al * bl; lh := al * bh; hl := ah * bl; hh := ah * bh;
    mid := (ll >> 32) + (lh & 0xFFFF_FFFF) + (hl & 0xFFFF_FFFF);
    hi64 := hh + (lh >> 32) + (hl >> 32) + (mid >> 32);
    lo64 := (ll & 0xFFFF_FFFF) | (mid << 32);
    if bits == 64 return hi64;
    // the product is below 2^(2*bits) <= 2^128: shift the 128-bit value right by `bits`
    return ((lo64 >> bits) | (hi64 << (64 - bits))) & kb_mask(bits);
}

// KnownBits::mul (a sound subset: the leading zeros of the largest possible product when it can't wrap, and the
// trailing zeros of the factors)
kb_mul :: (a: Sd_Known, b: Sd_Known) -> Sd_Known {
    bits := a.bits;
    r := kb_unknown(bits);
    if kb_is_constant(a) && kb_is_constant(b) return kb_constant(a.one * b.one, bits);
    // trailing zeros add up
    tz := kb_count_min_trailing_zeros(a) + kb_count_min_trailing_zeros(b);
    if tz > bits tz = bits;
    r.zero |= kb_mask(tz);
    // no wrap: the maximum product bounds the leading zeros
    if kb_umul_hi(kb_max_value(a), kb_max_value(b), bits) == 0 {
        maxp := (kb_max_value(a) * kb_max_value(b)) & kb_mask(bits);
        r.zero |= kb_high_bits(kb_clz(maxp, bits), bits);
    }
    return r;
}

// KnownBits::udiv (not exact)
kb_udiv :: (lhs: Sd_Known, rhs: Sd_Known) -> Sd_Known {
    bits := lhs.bits;
    m := kb_mask(bits);
    if lhs.zero == m || rhs.zero == m return .{m, 0, bits};   // Result is either known Zero or UB.
    min_denom := kb_min_value(rhs);
    max_num := kb_max_value(lhs);
    max_res := ifx min_denom == 0 then max_num else max_num / min_denom;
    return .{kb_high_bits(kb_clz(max_res, bits), bits), 0, bits};
}
// KnownBits::remGetLowBits
kb_rem_low_bits :: (lhs: Sd_Known, rhs: Sd_Known) -> Sd_Known {
    bits := lhs.bits;
    if rhs.zero != kb_mask(bits) && (rhs.zero & 1) {
        mask := kb_mask(kb_count_min_trailing_zeros(rhs));
        return .{lhs.zero & mask, lhs.one & mask, bits};
    }
    return kb_unknown(bits);
}
// KnownBits::urem
kb_urem :: (lhs: Sd_Known, rhs: Sd_Known) -> Sd_Known {
    known := kb_rem_low_bits(lhs, rhs);
    if kb_is_constant(rhs) && rhs.one != 0 && (rhs.one & (rhs.one - 1)) == 0 {
        known.zero |= ~(rhs.one - 1) & kb_mask(lhs.bits);
        return known;
    }
    leaders := max(kb_count_min_leading_zeros(lhs), kb_count_min_leading_zeros(rhs));
    known.zero |= kb_high_bits(leaders, lhs.bits);
    return known;
}
// KnownBits::umax (via makeGE)
kb_make_ge :: (k: Sd_Known, val: u64) -> Sd_Known {
    // Count the number of leading bit positions where our underlying value is known to be less than or equal to Val.
    n := kb_clo((k.zero | val) & kb_mask(k.bits), k.bits);
    masked := val & kb_high_bits(n, k.bits);
    return .{k.zero, k.one | masked, k.bits};
}
kb_umax :: (lhs: Sd_Known, rhs: Sd_Known) -> Sd_Known {
    if kb_min_value(lhs) >= kb_max_value(rhs) return lhs;
    if kb_min_value(rhs) >= kb_max_value(lhs) return rhs;
    return kb_intersect(kb_make_ge(lhs, kb_min_value(rhs)), kb_make_ge(rhs, kb_min_value(lhs)));
}
kb_umin :: (lhs: Sd_Known, rhs: Sd_Known) -> Sd_Known {
    flip :: (k: Sd_Known) -> Sd_Known { return .{k.one, k.zero, k.bits}; }
    return flip(kb_umax(flip(lhs), flip(rhs)));
}
kb_flip_sign :: (k: Sd_Known) -> Sd_Known {
    s := kb_sign(k);
    r := k;
    r.zero = (k.zero & ~s) | (k.one & s);
    r.one = (k.one & ~s) | (k.zero & s);
    return r;
}

// The shift amount of `v` when it is a constant (isConstOrConstSplat; scalars only)
sd_kb_const_amount :: (dag: *Sel_Dag, v: SDValue) -> (bool, u64) {
    if !sd_is_constant(dag, v) return false, 0;
    return true, dag.n_aux[v.node];
}

// SelectionDAG::computeKnownBits(Op, Depth)
sd_compute_known_bits :: (dag: *Sel_Dag, v: SDValue, depth := 0) -> Sd_Known {
    vt := sd_vt(dag, v);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return .{};
    bits := cast(u32) mvt_size_in_bits(vt);
    if bits == 0 || bits > 64 return .{};
    return sd_known_bits_impl(dag, v, bits, depth);
}


sd_known_bits_impl :: (dag: *Sel_Dag, v: SDValue, bits: u32, depth: s64) -> Sd_Known {
    n := v.node;
    opc := sd_opc(dag, n);
    if opc == ISD.Constant || opc == ISD.TargetConstant return kb_constant(dag.n_aux[n], bits);
    known := kb_unknown(bits);
    if depth >= SD_MAX_RECURSION_DEPTH return known;
    kb :: (i: u32) -> Sd_Known #expand { return sd_compute_known_bits(dag, sd_op(dag, n, i), depth + 1); }
    m := kb_mask(bits);
    if opc == {
      case ISD.MERGE_VALUES;
        return sd_compute_known_bits(dag, sd_op(dag, n, v.res), depth + 1);
      case ISD.AND;
        k1 := kb(1); k0 := kb(0);
        return .{k1.zero | k0.zero, k1.one & k0.one, bits};
      case ISD.OR;
        k1 := kb(1); k0 := kb(0);
        return .{k1.zero & k0.zero, k1.one | k0.one, bits};
      case ISD.XOR;
        k1 := kb(1); k0 := kb(0);
        return .{(k1.zero & k0.zero) | (k1.one & k0.one), (k1.zero & k0.one) | (k1.one & k0.zero), bits};
      case ISD.SELECT;
        known = kb(2);
        if kb_is_unknown(known) return known;
        return kb_intersect(known, kb(1));
      case ISD.SELECT_CC;
        known = kb(3);
        if kb_is_unknown(known) return known;
        return kb_intersect(known, kb(2));
      case ISD.SETCC;
        // ZeroOrOneBooleanContent for scalars on x86
        if bits > 1 known.zero = m & ~cast(u64) 1;
      case ISD.SMULO; #through; case ISD.UMULO;
        if v.res == 1 && bits > 1 known.zero = m & ~cast(u64) 1;
      case ISD.UADDO; #through; case ISD.SADDO; #through; case ISD.USUBO; #through; case ISD.SSUBO;
        if v.res == 1 { if bits > 1 known.zero = m & ~cast(u64) 1; return known; }
        k0 := kb(0); k1 := kb(1);
        if opc == ISD.UADDO || opc == ISD.SADDO return kb_add_carry(k0, k1, true, false);
        return kb_add_carry(k0, .{k1.one, k1.zero, bits}, false, true);   // computeForSubBorrow, borrow 0
      case ISD.SHL;
        k0 := kb(0);
        ok, amt := sd_kb_const_amount(dag, sd_op(dag, n, 1));
        if ok {
            if amt >= bits return known;   // poison: know nothing (LLVM returns zero)
            r := Sd_Known.{((k0.zero << amt) | kb_mask(cast(u32) amt)) & m, (k0.one << amt) & m, bits};
            nuw := (dag.n_flags[n] & SDF_NUW) != 0; nsw := (dag.n_flags[n] & SDF_NSW) != 0;
            if nsw {
                // ushl_ov: some shifted-out bit is known (zero / one) ... LLVM: ShiftedOut* = the ushl overflowed,
                // i.e. a set bit of the Zero / One mask was shifted out
                top := kb_high_bits(cast(u32) amt, bits);
                shifted_out_zero := (k0.zero & top) != 0;
                shifted_out_one := (k0.one & top) != 0;
                if nuw && amt != 0 shifted_out_zero = true;
                if shifted_out_zero { r.zero |= kb_sign(r); r.one &= ~kb_sign(r); }
                else if shifted_out_one { r.one |= kb_sign(r); r.zero &= ~kb_sign(r); }
            }
            return r;
        }
        // Minimum shift low bits are known zero.
        k1 := kb(1);
        mn := kb_min_value(k1);
        if mn > 0 && mn < bits known.zero |= kb_mask(cast(u32) mn);
      case ISD.SRL;
        k0 := kb(0);
        ok, amt := sd_kb_const_amount(dag, sd_op(dag, n, 1));
        if ok {
            if amt >= bits return known;
            return .{(k0.zero >> amt) | kb_high_bits(cast(u32) amt, bits), k0.one >> amt, bits};
        }
        k1 := kb(1);
        mn := kb_min_value(k1);
        if mn > 0 && mn < bits known.zero |= kb_high_bits(cast(u32) mn, bits);
      case ISD.SRA;
        k0 := kb(0);
        ok, amt := sd_kb_const_amount(dag, sd_op(dag, n, 1));
        if ok {
            if amt >= bits return known;
            ashr :: (x: u64, a: u64, bits: u32) -> u64 { r := cast,no_check(u64) (kb_sext_val(x, bits) >> cast(s64) a); return r & kb_mask(bits); }
            return .{ashr(k0.zero, amt, bits), ashr(k0.one, amt, bits), bits};
        }
      case ISD.SIGN_EXTEND_INREG;
        k0 := kb(0);
        eb := cast(u32) mvt_size_in_bits(cast(MVT) dag.n_aux[sd_op(dag, n, 1).node]);
        return kb_sext(kb_trunc(k0, eb), bits);
      case ISD.CTTZ; #through; case ISD.CTTZ_ZERO_POISON;
        k0 := kb(0);
        possible := kb_count_max_trailing_zeros(k0);
        low_bits := 64 - kb_clz(possible, 64);   // bit_width
        known.zero = m & ~kb_mask(low_bits);
      case ISD.CTLZ; #through; case ISD.CTLZ_ZERO_POISON;
        k0 := kb(0);
        possible := kb_count_max_leading_zeros(k0);
        low_bits := 64 - kb_clz(possible, 64);
        known.zero = m & ~kb_mask(low_bits);
      case ISD.CTPOP;
        k0 := kb(0);
        possible: u32 = 0;
        for i: 0..bits - 1 if !((k0.zero >> i) & 1) possible += 1;   // countMaxPopulation
        low_bits := 64 - kb_clz(possible, 64);
        known.zero = m & ~kb_mask(low_bits);
      case ISD.LOAD;
        if v.res != 0 return known;
        // (constant-pool loads and !range metadata: not ported)
        ext := sd_load_ext_type(dag, n);
        mb := cast(u32) mvt_size_in_bits(dag.n_mem_vt[n]);
        if mb == 0 || mb > bits return known;
        if ext == ISD.ZEXTLOAD return kb_zext(kb_unknown(mb), bits);
        return known;
      case ISD.ZERO_EXTEND;
        src := sd_op(dag, n, 0);
        sb := cast(u32) mvt_size_in_bits(sd_vt(dag, src));
        k0 := sd_compute_known_bits(dag, src, depth + 1);
        if k0.bits == 0 k0 = kb_unknown(sb);
        return kb_zext(k0, bits);
      case ISD.SIGN_EXTEND;
        k0 := kb(0);
        if k0.bits == 0 return known;
        return kb_sext(k0, bits);
      case ISD.ANY_EXTEND;
        k0 := kb(0);
        if k0.bits == 0 return known;
        return kb_anyext(k0, bits);
      case ISD.TRUNCATE;
        k0 := kb(0);
        if k0.bits == 0 return known;
        return kb_trunc(k0, bits);
      case ISD.AssertZext;
        ab := cast(u32) mvt_size_in_bits(cast(MVT) dag.n_aux[sd_op(dag, n, 1).node]);
        k0 := kb(0);
        known.zero = k0.zero | (m & ~kb_mask(ab));
        known.one = k0.one & ~known.zero;
        return known;
      case ISD.ADD;
        k0 := kb(0); k1 := kb(1);
        f := dag.n_flags[n];
        // (SelfAdd needs isGuaranteedNotToBeUndefOrPoison: not ported, treated as false)
        return kb_add_sub(true, (f & SDF_NSW) != 0, (f & SDF_NUW) != 0, k0, k1);
      case ISD.SUB;
        k0 := kb(0); k1 := kb(1);
        f := dag.n_flags[n];
        return kb_add_sub(false, (f & SDF_NSW) != 0, (f & SDF_NUW) != 0, k0, k1);
      case ISD.MUL;
        return kb_mul(kb(0), kb(1));
      case ISD.MULHU;
        // KnownBits::mulhu: the high half of the full product's bound (leading zeros only)
        k0 := kb(0); k1 := kb(1);
        hi := kb_umul_hi(kb_max_value(k0), kb_max_value(k1), bits);
        known.zero = kb_high_bits(kb_clz(hi, bits), bits);
        return known;
      case ISD.UDIV;
        if dag.n_flags[n] & SDF_EXACT return known;   // (divComputeLowBit for exact: not ported)
        return kb_udiv(kb(0), kb(1));
      case ISD.UREM;
        return kb_urem(kb(0), kb(1));
      case ISD.UMIN; return kb_umin(kb(0), kb(1));
      case ISD.UMAX; return kb_umax(kb(0), kb(1));
      case ISD.SMAX; return kb_flip_sign(kb_umax(kb_flip_sign(kb(0)), kb_flip_sign(kb(1))));
      case ISD.SMIN;
        flip :: (k: Sd_Known) -> Sd_Known { s := kb_sign(k); return .{(k.one & ~s) | (k.zero & s), (k.zero & ~s) | (k.one & s), k.bits}; }
        return flip(kb_umax(flip(kb(0)), flip(kb(1))));
      // X86TargetLowering::computeKnownBitsForTargetNode
      case X86ISD.SETCC;
        if bits > 1 known.zero = m & ~cast(u64) 1;
      case X86ISD.CMOV;
        k1 := kb(1);
        if kb_is_unknown(k1) return known;
        return kb_intersect(k1, kb(0));
      case X86ISD.BSF; #through; case X86ISD.BSR;
        // (jai_codegen) the result value; operand 0 is the pass-through for a zero input
        if v.res != 0 return known;
        lg: u32 = 0; while ((cast(u32) 1) << (lg + 1)) <= bits lg += 1;   // Log2_32(BitWidth)
        known.zero = m & ~kb_mask(lg);
        k_in := kb(1);
        never_zero := k_in.bits != 0 && k_in.one != 0;   // (isKnownNeverZero: the known-bits form only)
        if opc == X86ISD.BSF && never_zero {
            // If we have a known 1, its position is our upper bound.
            possible_tz := kb_count_max_trailing_zeros(k_in);
            low_bits: u32 = 0; while (cast(u64) possible_tz >> low_bits) != 0 low_bits += 1;   // bit_width
            known.zero |= m & ~kb_mask(low_bits);
        } else if !never_zero && !sd_is_undef(dag, sd_op(dag, n, 0)) {
            known = kb_intersect(known, kb(0));
        }
        return known;
    }
    return known;
}

// SelectionDAG::MaskedValueIsZero (scalar)
sd_masked_value_is_zero :: (dag: *Sel_Dag, v: SDValue, mask: u64, depth := 0) -> bool {
    k := sd_compute_known_bits(dag, v, depth);
    if k.bits == 0 return false;
    return (mask & kb_mask(k.bits) & ~k.zero) == 0;
}
// SelectionDAG::SignBitIsZero (scalar)
sd_sign_bit_is_zero :: (dag: *Sel_Dag, v: SDValue, depth := 0) -> bool {
    k := sd_compute_known_bits(dag, v, depth);
    if k.bits == 0 return false;
    return (k.zero & kb_sign(k)) != 0;
}

// SelectionDAG::ComputeNumSignBits(Op, Depth) (scalar integers up to 64 bits; the subset below, then the known-bits
// fallback)
sd_compute_num_sign_bits :: (dag: *Sel_Dag, v: SDValue, depth := 0) -> u32 {
    vt := sd_vt(dag, v);
    n := v.node;
    opc := sd_opc(dag, n);
    if mvt_is_vector(vt) && mvt_is_integer(vt) {
        // (vectors: only the compares, whose boolean contents are ZeroOrNegativeOne)
        ebits := cast(u32) mvt_size_in_bits(mvt_vector_element_type(vt));
        if opc == ISD.SETCC || opc == X86ISD.PCMPEQ || opc == X86ISD.PCMPGT return ebits;
        if depth >= SD_MAX_RECURSION_DEPTH return 1;
        if opc == ISD.VECTOR_SHUFFLE {
            // (every element demanded: the minimum over both inputs; an undef input knows nothing)
            // (every element demanded; getShuffleDemandedElts fails on an undef mask element)
            mask := dag.shuffle_masks[dag.n_aux[n]];
            ne := cast(s32) mask.count;
            used: [2] bool;
            for mask { if it < 0 return 1; used[ifx it < ne then 0 else 1] = true; }
            r: u32 = ebits;
            for k: 0..1 {
                if !used[k] continue;
                r = min(r, sd_compute_num_sign_bits(dag, sd_op(dag, n, cast(u32) k), depth + 1));
                if r == 1 return 1;
            }
            return r;
        }
        if opc == ISD.BITCAST {
            src := sd_op(dag, n, 0);
            svt := sd_vt(dag, src);
            if !mvt_is_integer(svt) return 1;
            src_bits := cast(u32) mvt_size_in_bits(mvt_scalar_type(svt));
            // Fast case - sign splat can be simply split across the small elements.
            if sd_compute_num_sign_bits(dag, src, depth + 1) == src_bits return ebits;
            return 1;
        }
        if opc == ISD.AND || opc == ISD.OR || opc == ISD.XOR {
            t := sd_compute_num_sign_bits(dag, sd_op(dag, n, 0), depth + 1);
            if t == 1 return 1;
            return min(t, sd_compute_num_sign_bits(dag, sd_op(dag, n, 1), depth + 1));
        }
        if opc == ISD.SIGN_EXTEND {
            src := sd_op(dag, n, 0);
            sbits := cast(u32) mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, src)));
            return ebits - sbits + sd_compute_num_sign_bits(dag, src, depth + 1);
        }
        if opc == ISD.SIGN_EXTEND_INREG {
            // Max of the input and what this extends.
            t := ebits - cast(u32) mvt_size_in_bits(mvt_scalar_type(cast(MVT) dag.n_aux[sd_op(dag, n, 1).node])) + 1;
            return max(t, sd_compute_num_sign_bits(dag, sd_op(dag, n, 0), depth + 1));
        }
        if opc == ISD.TRUNCATE {
            // Check if the sign bits of source go down as far as the truncated value.
            src := sd_op(dag, n, 0);
            src_bits := cast(u32) mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, src)));
            nsb := sd_compute_num_sign_bits(dag, src, depth + 1);
            if nsb > src_bits - ebits return nsb - (src_bits - ebits);
            return 1;
        }
        if opc == ISD.CONCAT_VECTORS || opc == ISD.INSERT_SUBVECTOR {
            // (every element demanded) the minimum over the operand vectors
            r: u32 = ebits;
            nv := ifx opc == ISD.CONCAT_VECTORS then cast(s64) sd_nops(dag, n) else 2;
            for i: 0..nv - 1 {
                r = min(r, sd_compute_num_sign_bits(dag, sd_op(dag, n, cast(u32) i), depth + 1));
                if r == 1 return 1;
            }
            return r;
        }
        if opc == ISD.EXTRACT_SUBVECTOR {
            // (every element of the source demanded)
            return sd_compute_num_sign_bits(dag, sd_op(dag, n, 0), depth + 1);
        }
        if opc == X86ISD.PACKSS {
            // PACKSS is just a truncation if the sign bits extend to the packed size.
            src_bits := cast(u32) mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, sd_op(dag, n, 0))));
            t := min(sd_compute_num_sign_bits(dag, sd_op(dag, n, 0), depth + 1), sd_compute_num_sign_bits(dag, sd_op(dag, n, 1), depth + 1));
            if t > src_bits - ebits return t - (src_bits - ebits);
            return 1;
        }
        if opc == ISD.BUILD_VECTOR {
            // constant all-ones / zero elements
            m: u32 = ebits;
            for i: 0..cast(s64) sd_nops(dag, n) - 1 {
                e := sd_op(dag, n, cast(u32) i);
                if !sd_is_constant(dag, e) return 1;
                c := dag.n_aux[e.node] & kb_mask(ebits);
                nsb := ifx (c >> (ebits - 1)) & 1 then kb_clo(c, ebits) else kb_clz(c, ebits);
                m = min(m, nsb);
            }
            return m;
        }
        return 1;
    }
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return 1;
    bits := cast(u32) mvt_size_in_bits(vt);
    if bits == 0 || bits > 64 return 1;
    if opc == ISD.Constant || opc == ISD.TargetConstant {
        c := dag.n_aux[n] & kb_mask(bits);
        if (c >> (bits - 1)) & 1 return kb_clo(c, bits);
        return kb_clz(c, bits);
    }
    if depth >= SD_MAX_RECURSION_DEPTH return 1;
    tmp: u32;
    nsb :: (i: u32) -> u32 #expand { return sd_compute_num_sign_bits(dag, sd_op(dag, n, i), depth + 1); }
    if opc == {
      case ISD.AssertSext;
        tmp = cast(u32) mvt_size_in_bits(cast(MVT) dag.n_aux[sd_op(dag, n, 1).node]);
        return bits - tmp + 1;
      case ISD.AssertZext;
        tmp = cast(u32) mvt_size_in_bits(cast(MVT) dag.n_aux[sd_op(dag, n, 1).node]);
        return bits - tmp;
      case ISD.SIGN_EXTEND;
        sb := cast(u32) mvt_size_in_bits(sd_vt(dag, sd_op(dag, n, 0)));
        return bits - sb + nsb(0);
      case ISD.SIGN_EXTEND_INREG;
        // Max of the input and what this extends.
        tmp = cast(u32) mvt_size_in_bits(cast(MVT) dag.n_aux[sd_op(dag, n, 1).node]);
        tmp = bits - tmp + 1;
        return max(nsb(0), tmp);
      case ISD.SRA;
        tmp = nsb(0);
        ok, amt := sd_kb_const_amount(dag, sd_op(dag, n, 1));
        if ok && amt < bits { tmp += cast(u32) amt; if tmp > bits tmp = bits; }
        return tmp;
      case ISD.SHL;
        ok, amt := sd_kb_const_amount(dag, sd_op(dag, n, 1));
        if ok && amt < bits {
            tmp = nsb(0);
            if amt < tmp return tmp - cast(u32) amt;
        }
      case ISD.AND; #through; case ISD.OR; #through; case ISD.XOR;
        // Logical binary ops preserve the number of sign bits at the worst.
        tmp = nsb(0);
        if tmp != 1 return min(tmp, nsb(1));
      case ISD.ADD;
        // Add can have at most one carry bit. Thus we know that the output is, at worst, one more bit than the inputs.
        tmp = nsb(0);
        if tmp == 1 return 1;
        // Special case decrementing a value (ADD X, -1)
        c1 := sd_op(dag, n, 1);
        if sd_is_constant(dag, c1) && (dag.n_aux[c1.node] & kb_mask(bits)) == kb_mask(bits) {
            k := sd_compute_known_bits(dag, sd_op(dag, n, 0), depth + 1);
            // If the input is known to be 0 or 1, the output is 0/-1, which is all sign bits set.
            if (k.zero | 1) == kb_mask(bits) return bits;
            // If we are subtracting one from a positive number, there is no carry out of the result.
            if kb_is_non_negative(k) return tmp;
        }
        tmp2 := nsb(1);
        if tmp2 == 1 return 1;
        return min(tmp, tmp2) - 1;
      case ISD.SUB;
        tmp2 := nsb(1);
        if tmp2 == 1 return 1;
        // Handle NEG.
        c0 := sd_op(dag, n, 0);
        if sd_is_constant(dag, c0) && (dag.n_aux[c0.node] & kb_mask(bits)) == 0 {
            k := sd_compute_known_bits(dag, sd_op(dag, n, 1), depth + 1);
            if (k.zero | 1) == kb_mask(bits) return bits;
            if kb_is_non_negative(k) return tmp2;
        }
        tmp = nsb(0);
        if tmp == 1 return 1;
        return min(tmp, tmp2) - 1;
      case ISD.MUL;
        // The output of the Mul can be at most twice the valid bits in the inputs.
        s0 := nsb(0);
        if s0 != 1 {
            s1 := nsb(1);
            if s1 != 1 {
                out_valid := (bits - s0 + 1) + (bits - s1 + 1);
                return ifx out_valid > bits then cast(u32) 1 else bits - out_valid + 1;
            }
        }
      case ISD.SELECT;
        tmp = nsb(1);
        if tmp != 1 return min(tmp, nsb(2));
      case ISD.SETCC; #through; case X86ISD.SETCC;
        // ZeroOrOneBooleanContent: no sign bits beyond the known-zero top bits (the fallback below)
      case X86ISD.SETCC_CARRY;
        // SETCC_CARRY sets the dest to ~0 for true or 0 for false.
        return bits;
      case X86ISD.CMOV;
        tmp = nsb(0);
        if tmp != 1 return min(tmp, nsb(1));
        return 1;
      case ISD.TRUNCATE;
        src := sd_op(dag, n, 0);
        sb := cast(u32) mvt_size_in_bits(sd_vt(dag, src));
        num_src_sign_bits := sd_compute_num_sign_bits(dag, src, depth + 1);
        if num_src_sign_bits > sb - bits return num_src_sign_bits - (sb - bits);
      case ISD.LOAD;
        if v.res == 0 {
            ext := sd_load_ext_type(dag, n);
            mb := cast(u32) mvt_size_in_bits(dag.n_mem_vt[n]);
            if ext == ISD.SEXTLOAD return bits - mb + 1;
            if ext == ISD.ZEXTLOAD return bits - mb;
        }
    }
    // Finally, if we can prove that the top bits of the result are 0's or 1's, use this information.
    k := sd_compute_known_bits(dag, v, depth);
    if k.bits == 0 return 1;
    if k.zero & kb_sign(k) return kb_clo(k.zero, bits);
    if k.one & kb_sign(k) return kb_clo(k.one, bits);
    return 1;
}

// SelectionDAG::haveNoCommonBitsSet (the known-bits test; the masked-merge pattern (X & ~M) op (Y & M) of
// haveNoCommonBitsSetCommutative is not ported)
sd_have_no_common_bits_set :: (dag: *Sel_Dag, a: SDValue, b: SDValue) -> bool {
    ka := sd_compute_known_bits(dag, a);
    if ka.bits == 0 return false;
    kb := sd_compute_known_bits(dag, b);
    if kb.bits == 0 return false;
    return (ka.zero | kb.zero) == kb_mask(ka.bits);
}

// ---------------------------------------------------------------- vector known bits (splat model)

// What is known about every element of an integer vector (or a scalar): a Sd_Known over the element width that
// holds for all elements at once. A subset of computeKnownBits with all elements demanded: constant BUILD_VECTORs,
// constant-pool loads (getTargetConstantFromLoad), AND/OR/XOR, bitcasts between element sizes, the X86 immediate
// shifts VSHLI/VSRLI. Anything else knows nothing.
sd_vector_known_bits :: (dag: *Sel_Dag, v: SDValue, depth := 0) -> Sd_Known {
    vt := sd_vt(dag, v);
    if !mvt_is_vector(vt) return sd_compute_known_bits(dag, v, depth);
    evt := mvt_vector_element_type(vt);
    if !mvt_is_integer(evt) return .{};
    bits := cast(u32) mvt_size_in_bits(evt);
    if bits > 64 return .{};
    known := kb_unknown(bits);
    if depth >= SD_MAX_RECURSION_DEPTH return known;
    n := v.node;
    opc := sd_opc(dag, n);
    if opc == {
      case ISD.BUILD_VECTOR;
        first := true;
        for i: 0..cast(s64) sd_nops(dag, n) - 1 {
            e := sd_op(dag, n, cast(u32) i);
            o := sd_vopc(dag, e);
            // (computeKnownBits of an UNDEF operand knows nothing, so it ends the intersection like LLVM's)
            if o != ISD.Constant return kb_unknown(bits);   // (not the partly intersected value)
            k := kb_constant(dag.n_aux[e.node], bits);
            if first { known = k; first = false; } else known = kb_intersect(known, k);
        }
        return known;
      case ISD.LOAD;
        if v.res != 0 || sd_load_ext_type(dag, n) != ISD.NON_EXTLOAD return known;
        ptr := sd_op(dag, n, 1);
        if sd_vopc(dag, ptr) != X86ISD.Wrapper return known;
        cp := sd_op(dag, ptr.node, 0);
        if sd_vopc(dag, cp) != ISD.TargetConstantPool || sd_cp_offset(dag, cp.node) != 0 return known;
        return sd_ir_constant_splat_known(sd_cp_value(dag, cp.node), bits);
      case ISD.AND;
        a := sd_vector_known_bits(dag, sd_op(dag, n, 0), depth + 1); b := sd_vector_known_bits(dag, sd_op(dag, n, 1), depth + 1);
        if a.bits != bits || b.bits != bits return known;
        return .{a.zero | b.zero, a.one & b.one, bits};
      case ISD.OR;
        a := sd_vector_known_bits(dag, sd_op(dag, n, 0), depth + 1); b := sd_vector_known_bits(dag, sd_op(dag, n, 1), depth + 1);
        if a.bits != bits || b.bits != bits return known;
        return .{a.zero & b.zero, a.one | b.one, bits};
      case ISD.XOR;
        a := sd_vector_known_bits(dag, sd_op(dag, n, 0), depth + 1); b := sd_vector_known_bits(dag, sd_op(dag, n, 1), depth + 1);
        if a.bits != bits || b.bits != bits return known;
        return .{(a.zero & b.zero) | (a.one & b.one), (a.zero & b.one) | (a.one & b.zero), bits};
      case ISD.BITCAST;
        src := sd_op(dag, n, 0);
        svt := sd_vt(dag, src);
        if !mvt_is_vector(svt) || !mvt_is_integer(mvt_vector_element_type(svt)) return known;
        s := sd_vector_known_bits(dag, src, depth + 1);
        if s.bits == 0 return known;
        if s.bits == bits return s;
        if bits > s.bits && bits % s.bits == 0 {
            // a wider element is several source elements side by side
            r := Sd_Known.{0, 0, bits};
            sh: u32 = 0;
            while sh < bits { r.zero |= s.zero << sh; r.one |= s.one << sh; sh += s.bits; }
            return r;
        }
        if s.bits > bits && s.bits % bits == 0 {
            // a narrower element is any slice of a source element
            r := kb_trunc(s, bits);
            sh := bits;
            while sh < s.bits { r = kb_intersect(r, .{(s.zero >> sh) & kb_mask(bits), (s.one >> sh) & kb_mask(bits), bits}); sh += bits; }
            return r;
        }
        return known;
      case X86ISD.VSHLI; #through; case X86ISD.VSRLI;
        a := sd_vector_known_bits(dag, sd_op(dag, n, 0), depth + 1);
        if a.bits != bits return known;
        amt := dag.n_aux[sd_op(dag, n, 1).node];
        if amt >= bits return kb_constant(0, bits);
        if opc == X86ISD.VSHLI return .{((a.zero << amt) | kb_mask(cast(u32) amt)) & kb_mask(bits), (a.one << amt) & kb_mask(bits), bits};
        return .{(a.zero >> amt) | kb_high_bits(cast(u32) amt, bits), a.one >> amt, bits};
    }
    return known;
}

// the splat known bits of an IR vector constant, per element of `bits` (the constant's elements may be wider or
// narrower than `bits`: they are treated as a little-endian bit string)
sd_ir_constant_splat_known :: (c: Value_Id, bits: u32) -> Sd_Known {
    t := vtype(c);
    if type_kind(t) != .VECTOR return .{};
    et := scalar_type(t);
    if type_kind(et) != .INT return .{};
    ebits := cast(u32) type_bits(et);
    if ebits > 64 || ebits == 0 return .{};
    count := cast(s64) type_count(t);
    elt_known :: (c: Value_Id, i: s64, ebits: u32) -> (bool, Sd_Known) {
        k := vkind(c);
        if k == .C_ZERO return true, kb_constant(0, ebits);
        if k == .C_INT return true, kb_constant(const_int_zext(c), ebits);   // a splat ConstantInt of vector type
        if k == .C_DATA return true, kb_constant(const_data_elt(c, cast(u64) i), ebits);
        if k == .C_VECTOR {
            e := op(c, cast(u32) i);
            if vkind(e) == .C_INT return true, kb_constant(const_int_zext(e), ebits);
            if vkind(e) == .C_UNDEF || vkind(e) == .C_POISON return true, kb_unknown(ebits);
        }
        return false, .{};
    }
    // per source element, then regroup into `bits`-wide pieces
    if bits % ebits == 0 {
        per := cast(s64) (bits / ebits);
        r: Sd_Known; first := true;
        i := 0;
        while i + per <= count {
            g := Sd_Known.{0, 0, bits};
            for j: 0..per - 1 {
                ok, k := elt_known(c, i + j, ebits);
                if !ok return .{};
                g.zero |= k.zero << (cast(u64) j * ebits);
                g.one |= k.one << (cast(u64) j * ebits);
            }
            if first { r = g; first = false; } else r = kb_intersect(r, g);
            i += per;
        }
        if first return .{};
        return r;
    }
    if ebits % bits == 0 {
        r: Sd_Known; first := true;
        for i: 0..count - 1 {
            ok, k := elt_known(c, i, ebits);
            if !ok return .{};
            sh: u32 = 0;
            while sh < ebits {
                g := Sd_Known.{(k.zero >> sh) & kb_mask(bits), (k.one >> sh) & kb_mask(bits), bits};
                if first { r = g; first = false; } else r = kb_intersect(r, g);
                sh += bits;
            }
        }
        if first return .{};
        return r;
    }
    return .{};
}

// SelectionDAG::isKnownNeverZero (SelectionDAG.cpp). Scalar values only: our known bits are scalar, so for a vector
// value (BUILD_VECTOR, SPLAT_VECTOR, EXTRACT_VECTOR_ELT's source, VECTOR_SHUFFLE with demanded elements) this answers
// "not known" (false), which callers treat as the conservative case.
sd_is_known_never_zero :: (dag: *Sel_Dag, op: SDValue, depth := 0) -> bool {
    if depth >= SD_MAX_RECURSION_DEPTH return false;   // Limit search depth.
    vt := sd_vt(dag, op);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return false;
    n := op.node;
    // If the value is a constant, we can obviously see if it is a zero or not (ISD::matchUnaryPredicate).
    if sd_is_constant(dag, op) return !sd_const_is_zero(dag, n);
    nz :: (i: u32) -> bool #expand { return sd_is_known_never_zero(dag, sd_op(dag, n, i), depth + 1); }
    kb :: (i: u32) -> Sd_Known #expand { return sd_compute_known_bits(dag, sd_op(dag, n, i), depth + 1); }
    flags := dag.n_flags[n];
    opc := sd_opc(dag, n);
    if opc == {
      case ISD.OR;
        return nz(1) || nz(0);
      case ISD.VSELECT; #through;
      case ISD.SELECT;
        return nz(1) && nz(2);
      case ISD.SHL;
        if (flags & SDF_NSW) || (flags & SDF_NUW) return nz(0);
        val := kb(0);
        // 1 << X is never zero.
        if val.one & 1 return true;
        // If max shift cnt of known ones is non-zero, result is non-zero.
        max_cnt := kb_max_value(kb(1));
        if val.bits != 0 && max_cnt < cast(u64) val.bits && ((val.one << max_cnt) & kb_mask(val.bits)) != 0 return true;
      case ISD.UADDSAT; #through;
      case ISD.UMAX;
        return nz(1) || nz(0);
      case ISD.UMIN;
        return nz(1) && nz(0);
      // For smin/smax: If either operand is known negative/positive respectively we don't need the other to be
      // known at all.
      case ISD.SMAX;
        op1 := kb(1);
        if kb_is_non_negative(op1) && op1.one != 0 return true;   // isStrictlyPositive
        op0 := kb(0);
        if kb_is_non_negative(op0) && op0.one != 0 return true;
        if op1.one != 0 && op0.one != 0 return true;               // isNonZero
        return nz(1) && nz(0);
      case ISD.SMIN;
        op1 := kb(1);
        if kb_is_negative(op1) return true;
        op0 := kb(0);
        if kb_is_negative(op0) return true;
        if op1.one != 0 && op0.one != 0 return true;
        return nz(1) && nz(0);
      case ISD.ROTL; #through; case ISD.ROTR; #through; case ISD.BITREVERSE; #through; case ISD.BSWAP; #through;
      case ISD.CTPOP; #through; case ISD.ABS; #through; case ISD.ABS_MIN_POISON;
        return nz(0);
      case ISD.SRA; #through;
      case ISD.SRL;
        if flags & SDF_EXACT return nz(0);
        val := kb(0);
        if kb_is_negative(val) return true;
        // If max shift cnt of known ones is non-zero, result is non-zero.
        max_cnt := kb_max_value(kb(1));
        if val.bits != 0 && max_cnt < cast(u64) val.bits && (val.one >> max_cnt) != 0 return true;
      case ISD.UDIV; #through;
      case ISD.SDIV;
        // div exact can only produce a zero if the dividend is zero.
        if flags & SDF_EXACT return nz(0);
      case ISD.ADD;
        if flags & SDF_NUW { if nz(1) || nz(0) return true; }
      case ISD.SUB;
        if sd_is_constant(dag, sd_op(dag, n, 0)) && sd_const_is_zero(dag, sd_op(dag, n, 0).node) return nz(1);   // isNullConstant
        k0 := kb(0); k1 := kb(1);
        // KnownBits::ne: definitely different when some bit is known one on one side and known zero on the other
        return k0.bits != 0 && k1.bits == k0.bits && ((k0.one & k1.zero) | (k0.zero & k1.one)) != 0;
      case ISD.MUL;
        if (flags & SDF_NSW) || (flags & SDF_NUW) { if nz(1) && nz(0) return true; }
      case ISD.ZERO_EXTEND; #through;
      case ISD.SIGN_EXTEND;
        return nz(0);
    }
    return sd_compute_known_bits(dag, op, depth).one != 0;   // isNonZero
}
