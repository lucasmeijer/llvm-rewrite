// DAGCombiner::visitFCEIL, visitFTRUNC (with "ftrunc (known rounded int x) -> x"), visitFFLOOR and visitFMinMax
// (FMINNUM / FMAXNUM / FMINIMUM / FMAXIMUM / FMINIMUMNUM / FMAXIMUMNUM: constant folds, constant to the RHS, the
// NaN / infinity folds under nnan / ninf), with the matching cases of SelectionDAG::FoldConstantArithmetic
// (APFloat::roundToIntegral, minnum / maxnum / minimum / maximum / minimumnum / maximumnum from APFloat.h).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitFCEIL, visitFTRUNC, visitFFLOOR, visitFMinMax) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (getNode unary FP folds, FoldConstantArithmetic FP cases).
// Constant folding: f32 / f64 scalars, and BUILD_VECTORs of them for the unary rounding ops (no undef elements).
// reassociateReduction is not needed: x86 expands VECREDUCE_* in the IR (shouldExpandReduction), so no
// VECREDUCE_FMIN/FMAX node ever reaches the combiner.

// the IEEE classification of an f32 / f64 constant's bits
Xl_Fp_Class :: struct { nan: bool; signaling: bool; inf: bool; zero: bool; neg: bool; largest: bool; }
xl_fp_classify :: (b: u64, vt: MVT) -> Xl_Fp_Class {
    r: Xl_Fp_Class;
    if vt == .f32 {
        e := (b >> 23) & 0xff; m := b & 0x7f_ffff;
        r.neg = (b & 0x8000_0000) != 0;
        r.nan = e == 0xff && m != 0; r.signaling = r.nan && (m & 0x40_0000) == 0;
        r.inf = e == 0xff && m == 0; r.zero = e == 0 && m == 0;
        r.largest = e == 0xfe && m == 0x7f_ffff;
    } else {
        e := (b >> 52) & 0x7ff; m := b & 0xf_ffff_ffff_ffff;
        r.neg = (b & 0x8000_0000_0000_0000) != 0;
        r.nan = e == 0x7ff && m != 0; r.signaling = r.nan && (m & 0x8_0000_0000_0000) == 0;
        r.inf = e == 0x7ff && m == 0; r.zero = e == 0 && m == 0;
        r.largest = e == 0x7fe && m == 0xf_ffff_ffff_ffff;
    }
    return r;
}
// APFloat::makeQuiet
xl_fp_make_quiet :: (b: u64, vt: MVT) -> u64 { return b | (ifx vt == .f32 then cast(u64) 0x40_0000 else 0x8_0000_0000_0000); }
xl_fp_from_bits :: (b: u64, vt: MVT) -> float64 {
    if vt == .f32 { u := cast(u32) b; return cast(float64) (cast(*float32) *u).*; }
    u := b; return (cast(*float64) *u).*;
}
xl_fp_to_bits :: (x: float64, vt: MVT) -> u64 {
    if vt == .f32 { f := cast(float32) x; return cast(u64) (cast(*u32) *f).*; }
    f := x; return (cast(*u64) *f).*;
}

// APFloat::roundToIntegral(rmTowardPositive / rmTowardZero / rmTowardNegative): (ok, bits); not ok for a signaling
// NaN (opInvalidOp). The result keeps the sign of the input (so ceil(-0.5) = -0.0).
xl_fp_round_to_integral :: (b: u64, vt: MVT, opc: u32) -> bool, u64 {
    k := xl_fp_classify(b, vt);
    if k.signaling return false, 0;
    if k.nan || k.inf || k.zero return true, b;
    x := xl_fp_from_bits(b, vt);
    if x >= 4503599627370496.0 || x <= -4503599627370496.0 return true, b;   // |x| >= 2^52: already integral
    t := cast(float64) cast(s64) x;   // toward zero
    if opc == ISD.FCEIL && t < x t += 1;
    if opc == ISD.FFLOOR && t > x t -= 1;
    r := xl_fp_to_bits(t, vt);
    if t == 0 r = ifx k.neg then xl_fp_to_bits(-0.0, vt) else xl_fp_to_bits(0.0, vt);
    return true, r;
}

// the FCEIL / FTRUNC / FFLOOR case of FoldConstantArithmetic (scalar or BUILD_VECTOR of constants)
xl_fold_fp_round_constant :: (dag: *Sel_Dag, opc: u32, vt: MVT, n0: SDValue) -> SDValue {
    evt := mvt_scalar_type(vt);
    if evt != .f32 && evt != .f64 return SD_NULL;
    one :: (dag: *Sel_Dag, opc: u32, evt: MVT, e: SDValue) -> SDValue {
        ok, b := xl_fp_constant_bits(dag, e);
        if !ok return SD_NULL;
        ok2, r := xl_fp_round_to_integral(b, evt, opc);
        if !ok2 return SD_NULL;
        return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(evt), .[r]), evt);
    }
    if !mvt_is_vector(vt) return one(dag, opc, evt, n0);
    if sd_vopc(dag, n0) != ISD.BUILD_VECTOR return SD_NULL;
    ops := NewArray(sd_nops(dag, n0.node), SDValue,, allocator = temp);
    for i: 0..ops.count - 1 {
        r := one(dag, opc, evt, sd_op(dag, n0.node, cast(u32) i));
        if sd_is_null(r) return SD_NULL;
        ops[i] = r;
    }
    return sd_get_build_vector(dag, vt, ops);
}

// visitFCEIL / visitFTRUNC / visitFFLOOR
xl_visit_fp_to_integral :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := dag.n_opc[n];
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    // fold (fceil / ftrunc / ffloor c1) -> c2
    r := xl_fold_fp_round_constant(dag, opc, vt, n0);
    if !sd_is_null(r) return r;
    // fold ftrunc (known rounded int x) -> x
    if opc == ISD.FTRUNC {
        o := sd_vopc(dag, n0);
        if o == ISD.FRINT || o == ISD.FTRUNC || o == ISD.FNEARBYINT || o == ISD.FROUND || o == ISD.FROUNDEVEN ||
           o == ISD.FFLOOR || o == ISD.FCEIL return n0;
    }
    return SD_NULL;
}

// minnum / maxnum / minimum / maximum / minimumnum / maximumnum (APFloat.h) on f32 / f64 bits
xl_fp_min_max_bits :: (opc: u32, a: u64, b: u64, vt: MVT) -> u64 {
    ka := xl_fp_classify(a, vt); kb := xl_fp_classify(b, vt);
    is_min := opc == ISD.FMINNUM || opc == ISD.FMINIMUM || opc == ISD.FMINIMUMNUM;
    if opc == ISD.FMINNUM || opc == ISD.FMAXNUM {
        if ka.signaling return xl_fp_make_quiet(a, vt);
        if kb.signaling return xl_fp_make_quiet(b, vt);
        if ka.nan return b;
        if kb.nan return a;
    } else if opc == ISD.FMINIMUM || opc == ISD.FMAXIMUM {
        if ka.nan return xl_fp_make_quiet(a, vt);
        if kb.nan return xl_fp_make_quiet(b, vt);
    } else {
        if ka.nan return ifx kb.nan then xl_fp_make_quiet(b, vt) else b;
        if kb.nan return a;
    }
    if ka.zero && kb.zero && ka.neg != kb.neg return ifx ka.neg == is_min then a else b;
    x := xl_fp_from_bits(a, vt); y := xl_fp_from_bits(b, vt);
    if is_min return ifx y < x then b else a;
    return ifx x < y then b else a;
}

// visitFMinMax
xl_visit_fmin_max :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := dag.n_opc[n];
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    flags := dag.n_flags[n];   // (FlagInserter: new nodes take N's flags)
    prop_all_nans := opc == ISD.FMINIMUM || opc == ISD.FMAXIMUM;
    prop_only_snans := opc == ISD.FMINNUM || opc == ISD.FMAXNUM;
    is_min := opc == ISD.FMINNUM || opc == ISD.FMINIMUM || opc == ISD.FMINIMUMNUM;
    // Constant fold.
    if !mvt_is_vector(vt) && (vt == .f32 || vt == .f64) {
        ok0, a := xl_fp_constant_bits(dag, n0); ok1, b := xl_fp_constant_bits(dag, n1);
        if ok0 && ok1 return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(vt), .[xl_fp_min_max_bits(opc, a, b, vt)]), vt);
    }
    // Canonicalize to constant on RHS.
    if xl_is_fp_const_or_bv(dag, n0) && !xl_is_fp_const_or_bv(dag, n1) return sd_get_node_flags(dag, opc, vt, .[n1, n0], flags);
    evt := mvt_scalar_type(vt);
    ok, bits := xl_fp_splat_constant_bits(dag, n1);
    if ok && (evt == .f32 || evt == .f64) {
        k := xl_fp_classify(bits, evt);
        // minnum(X, qnan) -> X; minnum(X, snan) -> qnan; minimum(X, nan) -> qnan; minimumnum(X, nan) -> X (and max)
        if k.nan {
            if prop_all_nans || (k.signaling && prop_only_snans) {
                if k.signaling {
                    q := sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(evt), .[xl_fp_make_quiet(bits, evt)]), evt);
                    if mvt_is_vector(vt) return sd_get_splat_build_vector(dag, vt, q);
                    return q;
                }
                return n1;
            }
            return n0;
        }
        // In the following folds, inf can be replaced with the largest finite float, if the ninf flag is set.
        if k.inf || ((flags & SDF_NINF) && k.largest) {
            // minnum(X, -inf) -> -inf; maxnum(X, +inf) -> +inf; minimum(X, -inf) -> -inf if nnan; ...
            if is_min == k.neg && (!prop_all_nans || (flags & SDF_NNAN)) return n1;
            // minnum(X, +inf) -> X if nnan; minimum(X, +inf) -> X; ...
            if is_min != k.neg && (prop_all_nans || (flags & SDF_NNAN)) return n0;
        }
    }
    return SD_NULL;
}
