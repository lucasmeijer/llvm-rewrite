// SimplifyDemandedBits for scalars.
// Ported from llvm/lib/CodeGen/SelectionDAG/TargetLowering.cpp (SimplifyDemandedBits, ShrinkDemandedConstant,
// ShrinkDemandedOp), llvm/lib/Target/X86/X86ISelLowering.cpp (targetShrinkDemandedConstant,
// SimplifyDemandedBitsForTargetNode's CMOV case, isTruncateFree, isZExtFree, isNarrowingProfitable,
// isTypeDesirableForOp, isTargetCanonicalConstantNode) and llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp
// (SimplifyDemandedBits(SDValue Op)).
//
// Subset: scalar integer and floating-point values of at most 64 bits, with the DAG known bits of
// sd_known_bits.jai (Sd_Known; a smaller answer than LLVM's computeKnownBits only makes the folds below fire less
// often). Vector values return "no change" at once (with all elements demanded, as before). Not ported (marked at
// each place): SimplifyMultipleUseDemandedBits (the "avoid multi-use ops" rebuilds), combineShiftToAVG (AVG nodes are
// vector-only on X86), the vector cases (SCALAR_TO_VECTOR, BUILD_VECTOR, SPLAT_VECTOR, INSERT_*/EXTRACT_SUBVECTOR,
// CONCAT_VECTORS, VECTOR_SHUFFLE, VSELECT, *_EXTEND_VECTOR_INREG), FGETSIGN (not legal on X86), PDEP, and the X86
// target nodes other than CMOV (they take computeKnownBits, like the default case).

xl_db_mask :: inline (bits: s64) -> u64 { if bits >= 64 return ~cast(u64) 0; return ((cast(u64) 1) << cast(u64) bits) - 1; }
xl_db_high :: inline (n: s64, bits: s64) -> u64 { if n <= 0 return 0; if n >= bits return xl_db_mask(bits); return xl_db_mask(bits) & ~xl_db_mask(bits - n); }
xl_db_active_bits :: (v: u64) -> s64 { n := 0; x := v; while x { x >>= 1; n += 1; } return n; }
xl_db_clz :: (v: u64, bits: s64) -> s64 { return bits - xl_db_active_bits(v & xl_db_mask(bits)); }
xl_db_ctz :: (v: u64, bits: s64) -> s64 { if v == 0 return bits; n := 0; while !((v >> cast(u64) n) & 1) n += 1; return min(n, bits); }
xl_db_clo :: (v: u64, bits: s64) -> s64 { return xl_db_clz(~v & xl_db_mask(bits), bits); }
xl_db_is_pow2 :: inline (v: u64) -> bool { return v != 0 && (v & (v - 1)) == 0; }
// bit_ceil / NextPowerOf2 for the narrowing loops
xl_db_bit_ceil :: (v: s64) -> s64 { r := 1; while r < v r *= 2; return r; }

// KnownBits operators (Sd_Known): <<=, >>= (raw shifts of both masks), &=, |=, ^=, unionWith
xl_kb_shl_raw :: (k: Sd_Known, s: s64) -> Sd_Known { m := kb_mask(k.bits); if s >= 64 return .{0, 0, k.bits}; return .{(k.zero << cast(u64) s) & m, (k.one << cast(u64) s) & m, k.bits}; }
xl_kb_lshr_raw :: (k: Sd_Known, s: s64) -> Sd_Known { if s >= 64 return .{0, 0, k.bits}; return .{k.zero >> cast(u64) s, k.one >> cast(u64) s, k.bits}; }
xl_kb_and_op :: (a: Sd_Known, b: Sd_Known) -> Sd_Known { return .{a.zero | b.zero, a.one & b.one, a.bits}; }
xl_kb_or_op :: (a: Sd_Known, b: Sd_Known) -> Sd_Known { return .{a.zero & b.zero, a.one | b.one, a.bits}; }
xl_kb_xor_op :: (a: Sd_Known, b: Sd_Known) -> Sd_Known { return .{(a.zero & b.zero) | (a.one & b.one), (a.zero & b.one) | (a.one & b.zero), a.bits}; }
xl_kb_union_with :: (a: Sd_Known, b: Sd_Known) -> Sd_Known { return .{a.zero | b.zero, a.one | b.one, a.bits}; }
xl_kb_is_zero :: (k: Sd_Known) -> bool { return k.bits != 0 && k.zero == kb_mask(k.bits); }

// computeKnownBits for scalars, integer or floating point (FP values know only their constants)
xl_db_known :: (dag: *Sel_Dag, v: SDValue, bits: s64, depth: s64) -> Sd_Known {
    vt := sd_vt(dag, v);
    if mvt_is_integer(vt) {
        k := sd_compute_known_bits(dag, v, depth);
        if k.bits == cast(u32) bits return k;
    }
    return kb_unknown(cast(u32) bits);
}

// isConstOrConstSplat for scalars: the constant node (also opaque ones) or SD_NULL_NODE
xl_db_const :: (dag: *Sel_Dag, v: SDValue) -> u32 { return ifx sd_vopc(dag, v) == ISD.Constant then v.node else SD_NULL_NODE; }
xl_db_cval :: inline (dag: *Sel_Dag, n: u32, bits: s64) -> u64 { return dag.n_aux[n] & xl_db_mask(bits); }

// isBitwiseNot
xl_db_is_bitwise_not :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) != ISD.XOR return false;
    c := xl_db_const(dag, sd_op(dag, v.node, 1));
    bits := xl_scalar_value_bits(dag, v);
    return c != SD_NULL_NODE && xl_db_cval(dag, c, bits) == xl_db_mask(bits);
}

// X86TargetLowering::isTruncateFree(EVT, EVT) / isZExtFree / isNarrowingProfitable / isTypeDesirableForOp
xl_is_truncate_free_vt :: (vt1: MVT, vt2: MVT) -> bool {
    if !mvt_is_scalar_integer(vt1) || !mvt_is_scalar_integer(vt2) return false;
    return mvt_size_in_bits(vt1) > mvt_size_in_bits(vt2);
}
xl_is_zext_free_vt :: (vt1: MVT, vt2: MVT) -> bool { return vt1 == .i32 && vt2 == .i64; }
xl_is_zext_free_val :: (dag: *Sel_Dag, v: SDValue, vt2: MVT) -> bool {
    vt1 := sd_vt(dag, v);
    if xl_is_zext_free_vt(vt1, vt2) return true;
    if sd_vopc(dag, v) != ISD.LOAD return false;
    if !mvt_is_integer(vt1) || !mvt_is_integer(vt2) return false;
    return vt1 == .i8 || vt1 == .i16 || vt1 == .i32;
}
xl_is_narrowing_profitable :: (src: MVT, dst: MVT) -> bool { return !(src == .i32 && dst == .i16); }
xl_is_type_desirable_for_op :: (st: *X86_Lowering, opc: u32, vt: MVT) -> bool {
    if !xl_is_type_legal(st, vt) return false;
    if opc == ISD.SHL && mvt_is_vector(vt) && mvt_vector_element_type(vt) == .i8 return false;
    if (opc == ISD.MUL || opc == ISD.SHL) && vt == .i8 return false;
    if vt == .i16 {
        if opc == {
          case ISD.LOAD; #through; case ISD.SIGN_EXTEND; #through; case ISD.ZERO_EXTEND; #through;
          case ISD.ANY_EXTEND; #through; case ISD.MUL;
            return false;
          case ISD.SHL; #through; case ISD.SRA; #through; case ISD.SRL; #through; case ISD.SUB; #through;
          case ISD.ADD; #through; case ISD.AND; #through; case ISD.OR; #through; case ISD.XOR;
            return xs_has(st, X86F_FeatureNDD);
        }
    }
    return true;
}

// X86TargetLowering::isTargetCanonicalConstantNode (the scalar forms: a constant-pool load)
xl_is_target_canonical_constant_node :: (dag: *Sel_Dag, v: SDValue) -> bool {
    return sd_vopc(dag, v) == ISD.LOAD && xl_target_constant_from_node(dag, v) != NONE;
}

// X86TargetLowering::targetShrinkDemandedConstant (scalar part: AND masks become zero-extension masks)
xl_target_shrink_demanded_constant :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, demanded: u64) -> bool {
    dag := c.dag;
    vt := sd_vt(dag, op);
    if mvt_is_vector(vt) return false;   // (the vector sign-extension form: vectors aren't simplified here)
    if sd_vopc(dag, op) != ISD.AND return false;
    cn := sd_op(dag, op.node, 1);
    if sd_vopc(dag, cn) != ISD.Constant return false;
    elt := xl_scalar_value_bits(dag, op);
    mask := xl_db_cval(dag, cn.node, elt);
    shrunk := mask & demanded;
    width := xl_db_active_bits(shrunk);
    if width == 0 return false;
    width = xl_db_bit_ceil(max(width, 8));
    width = min(width, elt);
    zext_mask := xl_db_mask(width);
    // If we aren't changing the mask, just return true to keep it and prevent the caller from optimizing.
    if zext_mask == mask return true;
    if (zext_mask & ~(mask | ~demanded)) != 0 return false;
    r := sd_get_node(dag, ISD.AND, vt, sd_op(dag, op.node, 0), sd_get_constant(dag, zext_mask, vt));
    return xl_tlo_combine_to(tlo, op, r);
}

// ShrinkDemandedConstant
xl_shrink_demanded_constant :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, demanded: u64) -> bool {
    dag := c.dag;
    if demanded == 0 return false;
    saved := dag.cur_order; dag.cur_order = dag.n_order[op.node]; defer dag.cur_order = saved;
    // Do target-specific constant optimization.
    if xl_target_shrink_demanded_constant(c, tlo, op, demanded) return !sd_is_null(tlo.new);
    opc := sd_vopc(dag, op);
    if opc == ISD.XOR || opc == ISD.AND || opc == ISD.OR {
        cn := sd_op(dag, op.node, 1);
        if sd_vopc(dag, cn) != ISD.Constant || sd_is_opaque(dag, cn.node) return false;
        bits := xl_scalar_value_bits(dag, op);
        cv := xl_db_cval(dag, cn.node, bits);
        // If this is a 'not' op, don't touch it because that's a canonical form.
        if opc == ISD.XOR && (demanded & ~cv) == 0 return false;
        if (cv & ~demanded) != 0 {
            vt := sd_vt(dag, op);
            r := sd_get_node_flags(dag, opc, vt, .[sd_op(dag, op.node, 0), sd_get_constant(dag, demanded & cv, vt)], dag.n_flags[op.node]);
            return xl_tlo_combine_to(tlo, op, r);
        }
    }
    return false;
}

// ShrinkDemandedOp: x+y -> (VT)((SmallVT)x+(SmallVT)y) if the casts are free
xl_shrink_demanded_op :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, bits: s64, demanded: u64) -> bool {
    dag := c.dag;
    vt := sd_vt(dag, op);
    if mvt_is_vector(vt) return false;
    if !sd_has_one_use(dag, op.node) return false;
    dsize := xl_db_active_bits(demanded);
    small := xl_db_bit_ceil(dsize);
    while small < bits {
        defer small *= 2;
        svt := mvt_get_integer_vt(cast(u32) small);
        if svt == .INVALID_SIMPLE_VALUE_TYPE continue;
        // (isTruncateFree(SDValue, VT) falls back to the type form on X86)
        if xl_is_truncate_free_vt(vt, svt) && xl_is_zext_free_vt(svt, vt) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[op.node]; defer dag.cur_order = saved;
            flags: u32 = dag.n_flags[op.node] & SDF_DISJOINT;
            opc := sd_vopc(dag, op);
            if opc == ISD.PTRADD opc = ISD.ADD;
            x := sd_get_node_flags(dag, opc, svt, .[sd_get_node(dag, ISD.TRUNCATE, svt, sd_op(dag, op.node, 0)), sd_get_node(dag, ISD.TRUNCATE, svt, sd_op(dag, op.node, 1))], flags);
            return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ANY_EXTEND, vt, x));
        }
    }
    return false;
}

// getValidShiftAmount (scalars): the constant amount, or a known-bits constant, below the bit width
xl_db_valid_shift_amount :: (dag: *Sel_Dag, sh: SDValue, depth: s64) -> bool, s64 {
    bits := xl_scalar_value_bits(dag, sh);
    amt := sd_op(dag, sh.node, 1);
    if sd_vopc(dag, amt) == ISD.Constant {
        a := dag.n_aux[amt.node];
        if dag.n_aux2[amt.node] != 0 || a >= cast(u64) bits return false, 0;
        return true, cast(s64) a;
    }
    k := sd_compute_known_bits(dag, amt, depth);
    if k.bits == 0 || kb_max_value(k) >= cast(u64) bits return false, 0;
    if kb_is_constant(k) return true, cast(s64) k.one;
    return false, 0;
}
// getValidMaximumShiftAmount (scalars)
xl_db_valid_max_shift_amount :: (dag: *Sel_Dag, sh: SDValue, depth: s64) -> bool, s64 {
    bits := xl_scalar_value_bits(dag, sh);
    amt := sd_op(dag, sh.node, 1);
    if sd_vopc(dag, amt) == ISD.Constant {
        a := dag.n_aux[amt.node];
        if dag.n_aux2[amt.node] != 0 || a >= cast(u64) bits return false, 0;
        return true, cast(s64) a;
    }
    k := sd_compute_known_bits(dag, amt, depth);
    if k.bits == 0 || kb_max_value(k) >= cast(u64) bits return false, 0;
    return true, cast(s64) kb_max_value(k);
}

xl_db_shift_amount_constant :: (dag: *Sel_Dag, amt: u64, vt: MVT) -> SDValue { return sd_get_constant(dag, amt, xl_shift_amount_ty(vt)); }

// (SimplifyMultipleUseDemandedBits: not ported yet)
xl_smudb_stub :: (c: *Xl_Combiner, op: SDValue, demanded: u64, depth: s64) -> SDValue { return xl_smudb(c, op, demanded, 1, depth); }   // (xl_demanded_multi.jai)

// TargetLowering::SimplifyDemandedBits (scalars)
xl_sdb :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, orig_demanded: u64, known: *Sd_Known, depth: s64, assume_single_use := false) -> bool {
    dag := c.dag; st := c.st;
    vt := sd_vt(dag, op);
    bits := xl_scalar_value_bits(dag, op);
    known.* = kb_unknown(cast(u32) min(bits, 64));
    if mvt_is_vector(vt) || bits > 64 || bits == 0 return false;
    all := xl_db_mask(bits);
    demanded := orig_demanded & all;
    n := op.node;
    opc := sd_vopc(dag, op);
    // Undef operand.
    if sd_is_undef(dag, op) return false;
    // We can't simplify target constants.
    if opc == ISD.TargetConstant return false;
    if opc == ISD.Constant { known.* = kb_constant(dag.n_aux[n], cast(u32) bits); return false; }
    if opc == ISD.ConstantFP {
        cv := sd_const_fp_value(dag, n);
        b: u64 = 0;
        if vkind(cv) == .C_FP b = const_fp_value(cv)[0];
        known.* = kb_constant(b, cast(u32) bits);
        return false;
    }
    // Other users may use these bits.
    has_multi_use := false;
    if !assume_single_use && !sd_has_one_use(dag, n) {
        if depth >= XL_SD_MAX_RECURSION_DEPTH return false;
        demanded = all;
        has_multi_use = true;
    } else if orig_demanded & all == 0 {
        // Not demanding any bits from Op.
        return xl_tlo_combine_to(tlo, op, sd_get_undef(dag, vt));
    } else if depth >= XL_SD_MAX_RECURSION_DEPTH {
        return false;
    }
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(Op)
    k2 := kb_unknown(cast(u32) bits);
    op0 := ifx sd_nops(dag, n) > 0 then sd_op(dag, n, 0) else SD_NULL;
    op1 := ifx sd_nops(dag, n) > 1 then sd_op(dag, n, 1) else SD_NULL;
    drop_flags :: (dag: *Sel_Dag, n: u32, f: u32) { dag.n_flags[n] &= ~f; }

    if opc == {
      case ISD.FREEZE;
        if xl_db_not_undef_or_poison_scalar(dag, op0) return xl_tlo_combine_to(tlo, op, op0);

      case ISD.LOAD;
        if xl_target_constant_from_node(dag, op) != NONE { known.* = xl_db_known(dag, op, bits, depth); return false; }
        if sd_load_ext_type(dag, n) == ISD.ZEXTLOAD && op.res == 0 {
            mem_bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(dag.n_mem_vt[n]));
            known.zero |= all & ~xl_db_mask(mem_bits);
            return false;
        }

      case ISD.AND;
        // If the RHS is a constant, check to see if the LHS would be zero without using the bits from the RHS.
        rc := xl_db_const(dag, op1);
        if rc != SD_NULL_NODE {
            lk := xl_db_known(dag, op0, bits, depth);   // (Depth is not incremented here)
            rv := xl_db_cval(dag, rc, bits);
            // If the LHS already has zeros where RHSC does, this 'and' is dead.
            if (lk.zero & demanded) == (~rv & demanded) return xl_tlo_combine_to(tlo, op, op0);
            // If any of the set bits in the RHS are known zero on the LHS, shrink the constant.
            if xl_shrink_demanded_constant(c, tlo, op, ~lk.zero & demanded) return true;
            // and (xor (srl X, 31), -1), 1 --> xor (srl X, 31), 1
            if xl_db_is_bitwise_not(dag, op0) && sd_value_has_one_use(dag, op0) && lk.one == (~rv & all)
                return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.XOR, vt, sd_op(dag, op0.node, 0), op1));
        }
        // (X +/- Y) & Y --> ~X & Y when Y is a power of 2 (or zero).
        for side: 0..1 {
            y := ifx side == 0 then op0 else op1;
            o := ifx side == 0 then op1 else op0;
            oo := sd_vopc(dag, o);
            if (oo == ISD.ADD || oo == ISD.SUB) && sd_value_has_one_use(dag, o) && sd_op(dag, o.node, 1) == y {
                if xl_db_is_known_pow2_or_zero(dag, y, depth) {
                    x := sd_op(dag, o.node, 0);
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.AND, vt, sd_get_not(dag, x, vt), y));
                }
            }
            if oo == ISD.ADD && sd_value_has_one_use(dag, o) && sd_op(dag, o.node, 0) == y {   // (m_Add is commutative)
                if xl_db_is_known_pow2_or_zero(dag, y, depth) {
                    x := sd_op(dag, o.node, 1);
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.AND, vt, sd_get_not(dag, x, vt), y));
                }
            }
        }
        // (AND(INSERT_SUBVECTOR(...)): vectors)
        if xl_sdb(c, tlo, op1, demanded, known, depth + 1) return true;
        if xl_sdb(c, tlo, op0, ~known.zero & demanded, *k2, depth + 1) return true;
        // If all of the demanded bits are known one on one side, return the other.
        if (demanded & ~(k2.zero | known.one)) == 0 return xl_tlo_combine_to(tlo, op, op0);
        if (demanded & ~(known.zero | k2.one)) == 0 return xl_tlo_combine_to(tlo, op, op1);
        // If all of the demanded bits in the inputs are known zeros, return zero.
        if (demanded & ~(known.zero | k2.zero)) == 0 return xl_tlo_combine_to(tlo, op, sd_get_constant(dag, 0, vt));
        // If the RHS is a constant, see if we can simplify it.
        if xl_shrink_demanded_constant(c, tlo, op, ~k2.zero & demanded) return true;
        // If the operation can be done in a smaller type, do so.
        if xl_shrink_demanded_op(c, tlo, op, bits, demanded) return true;
        // Attempt to avoid multi-use ops if we don't need anything from them.
        if demanded != all {
            if xl_db_multi_use_binop(c, tlo, op, demanded, depth) return true;
        }
        known.* = xl_kb_and_op(known.*, k2);

      case ISD.OR;
        if xl_sdb(c, tlo, op1, demanded, known, depth + 1) { drop_flags(dag, n, SDF_DISJOINT); return true; }
        if xl_sdb(c, tlo, op0, ~known.one & demanded, *k2, depth + 1) { drop_flags(dag, n, SDF_DISJOINT); return true; }
        // If all of the demanded bits are known zero on one side, return the other.
        if (demanded & ~(k2.one | known.zero)) == 0 return xl_tlo_combine_to(tlo, op, op0);
        if (demanded & ~(known.one | k2.zero)) == 0 return xl_tlo_combine_to(tlo, op, op1);
        if xl_shrink_demanded_constant(c, tlo, op, demanded) return true;
        if xl_shrink_demanded_op(c, tlo, op, bits, demanded) return true;
        // Attempt to avoid multi-use ops if we don't need anything from them.
        if demanded != all {
            if xl_db_multi_use_binop(c, tlo, op, demanded, depth) return true;
        }
        // (or (and X, C1), (and (or X, Y), C2)) -> (or (and X, C1|C2), (and Y, C2))
        if sd_vopc(dag, op0) == ISD.AND && sd_vopc(dag, op1) == ISD.AND && sd_has_one_use(dag, op0.node) && sd_has_one_use(dag, op1.node) {
            for i: 0..1 {
                ai := sd_op(dag, n, cast(u32) i); bi := sd_op(dag, n, cast(u32) (1 - i));
                x := sd_op(dag, ai.node, 0); c1 := sd_op(dag, ai.node, 1);
                alt := sd_op(dag, bi.node, 0); c2 := sd_op(dag, bi.node, 1);
                if sd_vopc(dag, alt) != ISD.OR continue;
                for j: 0..1 {
                    if !(x == sd_op(dag, alt.node, cast(u32) j)) continue;
                    y := sd_op(dag, alt.node, cast(u32) (1 - j));
                    // FoldConstantArithmetic(OR, C1, C2)
                    if sd_vopc(dag, c1) == ISD.Constant && sd_vopc(dag, c2) == ISD.Constant && !sd_is_opaque(dag, c1.node) && !sd_is_opaque(dag, c2.node) {
                        c12 := sd_get_constant(dag, (dag.n_aux[c1.node] | dag.n_aux[c2.node]) & all, vt);
                        mx := sd_get_node(dag, ISD.AND, vt, x, c12);
                        my := sd_get_node(dag, ISD.AND, vt, y, c2);
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.OR, vt, mx, my));
                    }
                }
            }
        }
        known.* = xl_kb_or_op(known.*, k2);

      case ISD.XOR;
        if xl_sdb(c, tlo, op1, demanded, known, depth + 1) return true;
        if xl_sdb(c, tlo, op0, demanded, *k2, depth + 1) return true;
        // If all of the demanded bits are known zero on one side, return the other.
        if (demanded & ~known.zero) == 0 return xl_tlo_combine_to(tlo, op, op0);
        if (demanded & ~k2.zero) == 0 return xl_tlo_combine_to(tlo, op, op1);
        if xl_shrink_demanded_op(c, tlo, op, bits, demanded) return true;
        // If all of the unknown bits are known to be zero on one side or the other turn this into an *inclusive* or.
        if (demanded & ~(known.zero | k2.zero)) == 0 return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.OR, vt, op0, op1));
        cn := xl_db_const(dag, op1);
        if cn != SD_NULL_NODE {
            cv := xl_db_cval(dag, cn, bits);
            // (X | C1) ^ C2 --> (X | C1) & ~C2 iff (C1&C2) == C2
            if cv == k2.one return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.AND, vt, op0, sd_get_constant(dag, ~cv & demanded, vt)));
            // If the RHS is a constant, see if we can change it (not a -1 constant: that's a 'not').
            if cv != all && (demanded & ~cv) == 0 return xl_tlo_combine_to(tlo, op, sd_get_not(dag, op0, vt));
            o0 := sd_vopc(dag, op0);
            if (o0 == ISD.SRL || o0 == ISD.SHL) && sd_value_has_one_use(dag, op0) {
                sc := xl_db_const(dag, sd_op(dag, op0.node, 1));
                if sc != SD_NULL_NODE && dag.n_aux2[sc] == 0 && dag.n_aux[sc] < cast(u64) bits {
                    sh := cast(s64) dag.n_aux[sc];
                    ones := ifx o0 == ISD.SHL then (all << cast(u64) sh) & all else all >> cast(u64) sh;
                    // (isDesirableToCommuteXorWithShift is true)
                    if (demanded & cv) == (demanded & ones) {
                        nt := sd_get_not(dag, sd_op(dag, op0.node, 0), vt);
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, o0, vt, nt, sd_op(dag, op0.node, 1)));
                    }
                }
            }
        }
        // If we can't turn this into a 'not', try to shrink the constant.
        if cn == SD_NULL_NODE || xl_db_cval(dag, cn, bits) != all
            if xl_shrink_demanded_constant(c, tlo, op, demanded) return true;
        // Attempt to avoid multi-use ops if we don't need anything from them.
        if demanded != all {
            if xl_db_multi_use_binop(c, tlo, op, demanded, depth) return true;
        }
        known.* = xl_kb_xor_op(known.*, k2);

      case ISD.SELECT;
        if xl_sdb(c, tlo, sd_op(dag, n, 2), demanded, known, depth + 1) return true;
        if xl_sdb(c, tlo, op1, demanded, *k2, depth + 1) return true;
        if xl_shrink_demanded_constant(c, tlo, op, demanded) return true;
        known.* = kb_intersect(known.*, k2);

      case ISD.SELECT_CC;
        if xl_sdb(c, tlo, sd_op(dag, n, 3), demanded, known, depth + 1) return true;
        if xl_sdb(c, tlo, sd_op(dag, n, 2), demanded, *k2, depth + 1) return true;
        if xl_shrink_demanded_constant(c, tlo, op, demanded) return true;
        known.* = kb_intersect(known.*, k2);

      case ISD.SETCC;
        cc := sd_cond_code(dag, sd_op(dag, n, 2));
        if mvt_is_integer(sd_vt(dag, op1)) {
            obits := xl_scalar_value_bits(dag, op0);
            null1 := xl_is_null_constant(dag, op1);
            ones1 := sd_vopc(dag, op1) == ISD.Constant && xl_db_cval(dag, op1.node, obits) == xl_db_mask(obits);
            if ((cc == ISD.SETLT || cc == ISD.SETGE) && null1) || ((cc == ISD.SETLE || cc == ISD.SETGT) && ones1) {
                ko: Sd_Known;
                if xl_sdb(c, tlo, op0, (cast(u64) 1) << cast(u64) (obits - 1), *ko, depth + 1) return true;
                // (the bypass needs ZeroOrNegativeOne booleans: scalar X86 setcc results are ZeroOrOne)
            }
        }
        // getBooleanContents of a scalar integer is ZeroOrOne on X86.
        if bits > 1 known.zero |= all & ~cast(u64) 1;

      case ISD.SHL;
        shift_vt := sd_vt(dag, op1);
        ok, sh := xl_db_valid_shift_amount(dag, op, depth + 1);
        if ok {
            if sh == 0 return xl_tlo_combine_to(tlo, op, op0);
            // If this is ((X >>u C1) << ShAmt), see if we can simplify this into a single shift.
            if sd_vopc(dag, op0) == ISD.SRL && (demanded & xl_db_mask(sh)) == 0 {
                ok2, c1 := xl_db_valid_shift_amount(dag, op0, depth + 2);
                if ok2 {
                    nopc: u32 = ISD.SHL; diff := sh - c1;
                    if diff < 0 { diff = -diff; nopc = ISD.SRL; }
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, nopc, vt, sd_op(dag, op0.node, 0), sd_get_constant(dag, cast(u64) diff, shift_vt)));
                }
            }
            // Convert (shl (anyext x, c)) to (anyext (shl x, c)) if the high bits are not demanded.
            if sd_vopc(dag, op0) == ISD.ANY_EXTEND {
                inner := sd_op(dag, op0.node, 0);
                ivt := sd_vt(dag, inner);
                ibits := xl_scalar_value_bits(dag, inner);
                if sh < ibits && xl_db_active_bits(demanded) <= ibits && xl_is_type_desirable_for_op(st, ISD.SHL, ivt) {
                    nshl := sd_get_node(dag, ISD.SHL, ivt, inner, xl_db_shift_amount_constant(dag, cast(u64) sh, ivt));
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ANY_EXTEND, vt, nshl));
                }
                // (shl (anyext (shr x, c1)), c2) to (shl (anyext x), c2-c1)
                if sd_vopc(dag, inner) == ISD.SRL && sd_value_has_one_use(dag, op0) && sd_value_has_one_use(dag, inner) {
                    ok3, ish := xl_db_valid_shift_amount(dag, inner, depth + 2);
                    if ok3 && ish < sh && ish < ibits && xl_db_active_bits(demanded) <= ibits - ish + sh && xl_db_ctz(demanded, bits) >= sh {
                        next := sd_get_node(dag, ISD.ANY_EXTEND, vt, sd_op(dag, inner.node, 0));
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SHL, vt, next, sd_get_constant(dag, cast(u64) (sh - ish), shift_vt)));
                    }
                }
            }
            in_demanded := demanded >> cast(u64) sh;
            if xl_sdb(c, tlo, op0, in_demanded, known, depth + 1) { drop_flags(dag, n, SDF_NUW | SDF_NSW); return true; }
            known.* = xl_kb_shl_raw(known.*, sh);
            known.zero |= xl_db_mask(sh);   // low bits known zero
            // Attempt to avoid multi-use ops if we don't need anything from them.
            if in_demanded != all {
                d0 := xl_smudb(c, op0, in_demanded, 1, depth + 1);
                if !sd_is_null(d0) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SHL, vt, d0, op1));
            }
            // Try shrinking the operation as long as the shift amount will still be in range.
            if sh < xl_db_active_bits(demanded) && sd_has_one_use(dag, n) {
                dsize := xl_db_active_bits(demanded);
                small := xl_db_bit_ceil(dsize);
                while small < bits {
                    defer small *= 2;
                    svt := mvt_get_integer_vt(cast(u32) small);
                    if svt == .INVALID_SIMPLE_VALUE_TYPE continue;
                    if xl_is_narrowing_profitable(vt, svt) && xl_is_type_desirable_for_op(st, ISD.SHL, svt) &&
                       xl_is_truncate_free_vt(vt, svt) && xl_is_zext_free_vt(svt, vt) &&
                       (!tlo.legal_ops || xl_is_operation_legal(st, ISD.SHL, svt)) {
                        nshl := sd_get_node(dag, ISD.SHL, svt, sd_get_node(dag, ISD.TRUNCATE, svt, op0), xl_db_shift_amount_constant(dag, cast(u64) sh, svt));
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ANY_EXTEND, vt, nshl));
                    }
                }
            }
            // Narrow shift to lower half - similar to ShrinkDemandedOp.
            half := bits / 2;
            if bits % 2 == 0 && sh < half && xl_db_clo(demanded, bits) >= half {
                hvt := mvt_get_integer_vt(cast(u32) half);
                if hvt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_narrowing_profitable(vt, hvt) && xl_is_type_desirable_for_op(st, ISD.SHL, hvt) &&
                   xl_is_truncate_free_vt(vt, hvt) && xl_is_zext_free_vt(hvt, vt) && (!tlo.legal_ops || xl_is_operation_legal(st, ISD.SHL, hvt)) {
                    if cast(s64) kb_count_min_leading_zeros(known.*) >= half {
                        flags: u32 = SDF_NUW;
                        if xl_db_min_sign_bits(known.*) > half flags |= SDF_NSW;
                        nop := sd_get_node(dag, ISD.TRUNCATE, hvt, op0);
                        nsh := sd_get_node_flags(dag, ISD.SHL, hvt, .[nop, xl_db_shift_amount_constant(dag, cast(u64) sh, hvt)], flags);
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ZERO_EXTEND, vt, nsh));
                    }
                }
            }
        } else {
            // This is a variable shift: if we are not demanding high bits, then we are not demanding those bits
            // from the pre-shifted operand either.
            ctlz := xl_db_clz(demanded, bits);
            if ctlz != 0 {
                if xl_sdb(c, tlo, op0, xl_db_mask(bits - ctlz), known, depth + 1) { drop_flags(dag, n, SDF_NUW | SDF_NSW); return true; }
                known.* = kb_unknown(cast(u32) bits);
            }
        }
        // If we are only demanding sign bits then we can use the shift source directly.
        okm, msh := xl_db_valid_max_shift_amount(dag, op, depth + 1);
        if okm {
            nsb := cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1);
            upper := bits - xl_db_ctz(demanded, bits);
            if nsb > msh && nsb - msh >= upper return xl_tlo_combine_to(tlo, op, op0);
        }

      case ISD.SRL;
        shift_vt := sd_vt(dag, op1);
        ok, sh := xl_db_valid_shift_amount(dag, op, depth + 1);
        if ok {
            if sh == 0 return xl_tlo_combine_to(tlo, op, op0);
            // If this is ((X << C1) >>u ShAmt), see if we can simplify this into a single shift.
            if sd_vopc(dag, op0) == ISD.SHL && (demanded & xl_db_high(sh, bits)) == 0 {
                ok2, c1 := xl_db_valid_shift_amount(dag, op0, depth + 2);
                if ok2 {
                    nopc: u32 = ISD.SRL; diff := sh - c1;
                    if diff < 0 { diff = -diff; nopc = ISD.SHL; }
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, nopc, vt, sd_op(dag, op0.node, 0), sd_get_constant(dag, cast(u64) diff, shift_vt)));
                }
            }
            // If this is (srl (sra X, C1), ShAmt), see if we can combine this into a single sra.
            if sd_vopc(dag, op0) == ISD.SRA && sd_value_has_one_use(dag, op0) && (demanded & xl_db_high(sh, bits)) == 0 {
                ok2, c1 := xl_db_valid_shift_amount(dag, op0, depth + 2);
                if ok2 {
                    combined := min(c1 + sh, bits - 1);
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRA, vt, sd_op(dag, op0.node, 0), sd_get_constant(dag, cast(u64) combined, shift_vt)));
                }
            }
            in_demanded := (demanded << cast(u64) sh) & all;
            // If the shift is exact, then it does demand the low bits (and knows that they are zero).
            if dag.n_flags[n] & SDF_EXACT in_demanded |= xl_db_mask(sh);
            // Narrow shift to lower half - similar to ShrinkDemandedOp.
            if bits % 2 == 0 {
                hi_bits := xl_db_high(bits / 2, bits);
                hvt := mvt_get_integer_vt(cast(u32) (bits / 2));
                if hvt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_narrowing_profitable(vt, hvt) && xl_is_type_desirable_for_op(st, ISD.SRL, hvt) &&
                   xl_is_truncate_free_vt(vt, hvt) && xl_is_zext_free_vt(hvt, vt) && (!tlo.legal_ops || xl_is_operation_legal(st, ISD.SRL, hvt)) &&
                   (xl_db_clz(in_demanded, bits) >= bits / 2 || sd_masked_value_is_zero(dag, op0, hi_bits)) {
                    nop := sd_get_node(dag, ISD.TRUNCATE, hvt, op0);
                    nsh := sd_get_node(dag, ISD.SRL, hvt, nop, xl_db_shift_amount_constant(dag, cast(u64) sh, hvt));
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ZERO_EXTEND, vt, nsh));
                }
            }
            // Compute the new bits that are at the top now.
            if xl_sdb(c, tlo, op0, in_demanded, known, depth + 1) return true;
            known.* = xl_kb_lshr_raw(known.*, sh);
            known.zero |= xl_db_high(sh, bits);   // High bits known zero.
            // Attempt to avoid multi-use ops if we don't need anything from them.
            if in_demanded != all {
                d0 := xl_smudb(c, op0, in_demanded, 1, depth + 1);
                if !sd_is_null(d0) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRL, vt, d0, op1));
            }
        } else {
            known.* = xl_db_known(dag, op, bits, depth);
        }
        // If we are only demanding sign bits then we can use the shift source directly.
        okm, msh := xl_db_valid_max_shift_amount(dag, op, depth + 1);
        if okm && xl_db_clz(demanded, bits) >= msh {
            nsb := cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1);
            if xl_db_ctz(demanded, bits) >= bits - nsb return xl_tlo_combine_to(tlo, op, op0);
        }
        // (combineShiftToAVG: vector-only on X86)

      case ISD.SRA;
        shift_vt := sd_vt(dag, op1);
        // If we only want bits that already match the signbit then we don't need to shift.
        num_hi := bits - xl_db_ctz(demanded, bits);
        if cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1) >= num_hi return xl_tlo_combine_to(tlo, op, op0);
        // If this is an arithmetic shift right and only the low-bit is set, we can always convert this into a logical shr.
        if demanded == 1 return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRL, vt, op0, op1));
        ok, sh := xl_db_valid_shift_amount(dag, op, depth + 1);
        if ok {
            if sh == 0 return xl_tlo_combine_to(tlo, op, op0);
            // fold (sra (shl x, c1), c1) -> sext_inreg for some c1 and target supports sext_inreg.
            if sd_vopc(dag, op0) == ISD.SHL {
                ok2, ish := xl_db_valid_shift_amount(dag, op0, depth + 2);
                if ok2 && ish == sh {
                    low_bits := bits - sh;
                    ext_vt := mvt_get_integer_vt(cast(u32) low_bits);
                    if ext_vt != .INVALID_SIMPLE_VALUE_TYPE && (!tlo.legal_ops || xl_operation_action(st, ISD.SIGN_EXTEND_INREG, ext_vt) == LA_LEGAL)
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SIGN_EXTEND_INREG, vt, sd_op(dag, op0.node, 0), sd_get_value_type(dag, ext_vt)));
                    // Even if we can't convert to sext_inreg, we might be able to remove this shift pair if the input
                    // is already sign extended.
                    if cast(s64) sd_compute_num_sign_bits(dag, sd_op(dag, op0.node, 0)) > sh return xl_tlo_combine_to(tlo, op, sd_op(dag, op0.node, 0));
                }
            }
            in_demanded := (demanded << cast(u64) sh) & all;
            if dag.n_flags[n] & SDF_EXACT in_demanded |= xl_db_mask(sh);
            // If any of the demanded bits are produced by the sign extension, we also demand the input sign bit.
            if xl_db_clz(demanded, bits) < sh in_demanded |= (cast(u64) 1) << cast(u64) (bits - 1);
            if xl_sdb(c, tlo, op0, in_demanded, known, depth + 1) return true;
            known.* = xl_kb_lshr_raw(known.*, sh);
            // If the input sign bit is known to be zero, or if none of the top bits are demanded, turn this into an
            // unsigned shift right.
            sign_pos := cast(u64) (bits - sh - 1);
            if ((known.zero >> sign_pos) & 1) != 0 || xl_db_clz(demanded, bits) >= sh {
                flags := dag.n_flags[n] & SDF_EXACT;
                return xl_tlo_combine_to(tlo, op, sd_get_node_flags(dag, ISD.SRL, vt, .[op0, op1], flags));
            }
            if xl_db_is_pow2(demanded) {
                lg := xl_db_ctz(demanded, bits);
                // The bit must come from the sign.
                return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRL, vt, op0, sd_get_constant(dag, cast(u64) (bits - 1 - lg), shift_vt)));
            }
            if ((known.one >> sign_pos) & 1) != 0 known.one |= xl_db_high(sh, bits);   // New bits are known one.
            // Attempt to avoid multi-use ops if we don't need anything from them.
            if in_demanded != all {
                d0 := xl_smudb(c, op0, in_demanded, 1, depth + 1);
                if !sd_is_null(d0) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRA, vt, d0, op1));
            }
        }
        // (combineShiftToAVG: vector-only on X86)

      case ISD.FSHL; #through; case ISD.FSHR;
        op2 := sd_op(dag, n, 2);
        is_fshl := opc == ISD.FSHL;
        sa := xl_db_const(dag, op2);
        if sa != SD_NULL_NODE {
            amt := cast(s64) (dag.n_aux[sa] % cast(u64) bits);
            if amt == 0 {
                if xl_sdb(c, tlo, ifx is_fshl then op0 else op1, demanded, known, depth + 1) return true;
            } else {
                d0 := demanded >> cast(u64) (ifx is_fshl then amt else bits - amt);
                d1 := (demanded << cast(u64) (ifx is_fshl then bits - amt else amt)) & all;
                if xl_sdb(c, tlo, op0, d0, *k2, depth + 1) return true;
                if xl_sdb(c, tlo, op1, d1, known, depth + 1) return true;
                k2 = xl_kb_shl_raw(k2, ifx is_fshl then amt else bits - amt);
                known.* = xl_kb_lshr_raw(known.*, ifx is_fshl then bits - amt else amt);
                known.* = xl_kb_union_with(known.*, k2);
                // (SimplifyMultipleUseDemandedBits of the operands: not ported)
            }
        }
        if sa == SD_NULL_NODE || (dag.n_aux[sa] % cast(u64) bits) != 0 {
            if xl_db_is_pow2(cast(u64) bits) {
                // Fold FSHR(Op0,Op1,Op2) -> SRL(Op1,Op2) iff we're guaranteed not to use Op0.
                if !is_fshl && demanded != all && (!tlo.legal_ops || xl_is_operation_legal(st, ISD.SRL, vt)) {
                    ka := sd_compute_known_bits(dag, op2, depth + 1);
                    max_sh := ifx ka.bits == 0 then cast(s64) (bits - 1) else cast(s64) min(kb_max_value(ka), cast(u64) (bits - 1));
                    if xl_db_clz(demanded, bits) >= max_sh {
                        avt := sd_vt(dag, op2);
                        namt := sd_get_node(dag, ISD.AND, avt, op2, sd_get_constant(dag, cast(u64) (bits - 1), avt));
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRL, vt, op1, namt));
                    }
                }
                // For pow-2 bitwidths we only demand the bottom modulo amt bits.
                ka2: Sd_Known;
                if xl_sdb(c, tlo, op2, cast(u64) (bits - 1), *ka2, depth + 1) return true;
            }
        }

      case ISD.ROTL; #through; case ISD.ROTR;
        is_rotl := opc == ISD.ROTL;
        // If we're rotating an 0/-1 value, then it stays an 0/-1 value.
        if cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1) == bits return xl_tlo_combine_to(tlo, op, op0);
        sa := xl_db_const(dag, op1);
        if sa != SD_NULL_NODE {
            amt := cast(s64) (dag.n_aux[sa] % cast(u64) bits);
            rev := bits - amt;
            rot := ifx is_rotl then amt else rev;
            d0 := ifx rot == 0 || rot == bits then demanded else ((demanded >> cast(u64) rot) | (demanded << cast(u64) (bits - rot))) & all;   // rotr
            if xl_sdb(c, tlo, op0, d0, *k2, depth + 1) return true;
            if amt == 0 return xl_tlo_combine_to(tlo, op, op0);
            if (!tlo.legal_ops || xl_is_operation_legal(st, ISD.SHL, vt)) && xl_db_ctz(demanded, bits) >= (ifx is_rotl then amt else rev)
                return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SHL, vt, op0, sd_get_constant(dag, cast(u64) (ifx is_rotl then amt else rev), sd_vt(dag, op1))));
            if (!tlo.legal_ops || xl_is_operation_legal(st, ISD.SRL, vt)) && xl_db_clz(demanded, bits) >= (ifx is_rotl then rev else amt)
                return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRL, vt, op0, sd_get_constant(dag, cast(u64) (ifx is_rotl then rev else amt), sd_vt(dag, op1))));
        }
        // For pow-2 bitwidths we only demand the bottom modulo amt bits.
        if xl_db_is_pow2(cast(u64) bits) {
            ka2: Sd_Known;
            if xl_sdb(c, tlo, op1, cast(u64) (bits - 1), *ka2, depth + 1) return true;
        }

      case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through; case ISD.UMAX;
        // If we're only demanding signbits, then we can simplify to OR/AND node.
        bit_op: u32 = ifx opc == ISD.SMIN || opc == ISD.UMAX then cast(u32) ISD.OR else ISD.AND;
        nsb := min(sd_compute_num_sign_bits(dag, op0, depth + 1), sd_compute_num_sign_bits(dag, op1, depth + 1));
        if cast(s64) nsb >= bits - xl_db_ctz(demanded, bits) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, bit_op, vt, op0, op1));
        // (the KnownBits::sle/ult/... comparisons and min/max known bits: computeKnownBits below)
        known.* = xl_db_known(dag, op, bits, depth);

      case ISD.BSWAP;
        src := op0;
        nlz := (xl_db_clz(demanded, bits) / 8) * 8;
        ntz := (xl_db_ctz(demanded, bits) / 8) * 8;
        if bits - nlz - ntz == 8 {
            sopc: u32 = ifx nlz > ntz then cast(u32) ISD.SRL else ISD.SHL;
            if !tlo.legal_ops || xl_is_operation_legal(st, sopc, vt) {
                amt := ifx nlz > ntz then nlz - ntz else ntz - nlz;
                return xl_tlo_combine_to(tlo, op, sd_get_node(dag, sopc, vt, src, xl_db_shift_amount_constant(dag, cast(u64) amt, vt)));
            }
        }
        dsrc: u64 = 0;
        for b: 0..bits / 8 - 1 dsrc |= ((demanded >> cast(u64) (8 * b)) & 0xFF) << cast(u64) (bits - 8 - 8 * b);
        if xl_sdb(c, tlo, src, dsrc, *k2, depth + 1) return true;
        bs :: (v: u64, bits: s64) -> u64 { r: u64 = 0; for b: 0..bits / 8 - 1 r |= ((v >> cast(u64) (8 * b)) & 0xFF) << cast(u64) (bits - 8 - 8 * b); return r; }
        known.* = .{bs(k2.zero, bits), bs(k2.one, bits), cast(u32) bits};

      case ISD.BITREVERSE;
        rv :: (v: u64, bits: s64) -> u64 { r: u64 = 0; for b: 0..bits - 1 if (v >> cast(u64) b) & 1 r |= (cast(u64) 1) << cast(u64) (bits - 1 - b); return r; }
        if xl_sdb(c, tlo, op0, rv(demanded, bits), *k2, depth + 1) return true;
        known.* = .{rv(k2.zero, bits), rv(k2.one, bits), cast(u32) bits};

      case ISD.CTPOP;
        // If only 1 bit is demanded, replace with PARITY as long as we're before op legalization.
        if demanded == 1 && !tlo.legal_ops return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.PARITY, vt, op0));
        known.* = xl_db_known(dag, op, bits, depth);

      case ISD.SIGN_EXTEND_INREG;
        ex_bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(xl_db_vt_operand(dag, op1)));
        // If we only care about the highest bit, don't bother shifting right.
        if demanded == (cast(u64) 1) << cast(u64) (bits - 1) {
            min_signed := bits - cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1) + 1;
            if !(ex_bits >= min_signed)
                return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SHL, vt, op0, xl_db_shift_amount_constant(dag, cast(u64) (bits - ex_bits), vt)));
        }
        // If none of the extended bits are demanded, eliminate the sextinreg.
        if xl_db_active_bits(demanded) <= ex_bits return xl_tlo_combine_to(tlo, op, op0);
        in_dem := (demanded & xl_db_mask(ex_bits)) | ((cast(u64) 1) << cast(u64) (ex_bits - 1));
        if xl_sdb(c, tlo, op0, in_dem, known, depth + 1) return true;
        // If the input sign bit is known zero, convert this into a zero extension.
        if (known.zero >> cast(u64) (ex_bits - 1)) & 1
            return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.AND, vt, op0, sd_get_constant(dag, xl_db_mask(ex_bits), vt)));
        mask := xl_db_mask(ex_bits);
        if (known.one >> cast(u64) (ex_bits - 1)) & 1 { known.one |= all & ~mask; known.zero &= mask; }
        else { known.zero &= mask; known.one &= mask; }

      case ISD.BUILD_PAIR;
        hbits := xl_scalar_value_bits(dag, op0);
        klo: Sd_Known; khi: Sd_Known;
        if xl_sdb(c, tlo, op0, demanded & xl_db_mask(hbits), *klo, depth + 1) return true;
        if xl_sdb(c, tlo, op1, (demanded >> cast(u64) hbits) & xl_db_mask(hbits), *khi, depth + 1) return true;
        known.* = .{(khi.zero << cast(u64) hbits) | klo.zero, (khi.one << cast(u64) hbits) | klo.one, cast(u32) bits};

      case ISD.ZERO_EXTEND;
        src := op0;
        in_bits := xl_scalar_value_bits(dag, src);
        // If none of the top bits are demanded, convert this into an any_extend.
        if xl_db_active_bits(demanded) <= in_bits {
            if !tlo.legal_ops || xl_is_operation_legal(st, ISD.ANY_EXTEND, vt) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ANY_EXTEND, vt, src));
        }
        if xl_sdb(c, tlo, src, demanded & xl_db_mask(in_bits), known, depth + 1) { drop_flags(dag, n, SDF_NONNEG); return true; }
        known.* = kb_zext(known.*, cast(u32) bits);
        // Attempt to avoid multi-use ops if we don't need anything from them.
        {
            ns := xl_smudb(c, src, demanded & xl_db_mask(in_bits), 1, depth + 1);
            if !sd_is_null(ns) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, opc, vt, ns));
        }

      case ISD.SIGN_EXTEND;
        src := op0;
        in_bits := xl_scalar_value_bits(dag, src);
        in_dem := (demanded & xl_db_mask(in_bits)) | ((cast(u64) 1) << cast(u64) (in_bits - 1));
        // If none of the top bits are demanded, convert this into an any_extend (scalar booleans are ZeroOrOne).
        if xl_db_active_bits(demanded) <= in_bits {
            if !tlo.legal_ops || xl_is_operation_legal(st, ISD.ANY_EXTEND, vt) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ANY_EXTEND, vt, src));
        }
        if xl_sdb(c, tlo, src, in_dem, known, depth + 1) return true;
        known.* = kb_sext(known.*, cast(u32) bits);
        // If the sign bit is known zero, convert this to a zero extend.
        if kb_is_non_negative(known.*) {
            if !tlo.legal_ops || xl_is_operation_legal(st, ISD.ZERO_EXTEND, vt)
                return xl_tlo_combine_to(tlo, op, sd_get_node_flags(dag, ISD.ZERO_EXTEND, vt, .[src], SDF_NONNEG));
        }
        // Attempt to avoid multi-use ops if we don't need anything from them.
        {
            ns := xl_smudb(c, src, in_dem, 1, depth + 1);
            if !sd_is_null(ns) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, opc, vt, ns));
        }

      case ISD.ANY_EXTEND;
        src := op0;
        in_bits := xl_scalar_value_bits(dag, src);
        if xl_sdb(c, tlo, src, demanded & xl_db_mask(in_bits), known, depth + 1) return true;
        known.* = kb_anyext(known.*, cast(u32) bits);
        // Attempt to avoid multi-use ops if we don't need anything from them.
        {
            ns := xl_smudb(c, src, demanded & xl_db_mask(in_bits), 1, depth + 1);
            if !sd_is_null(ns) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, opc, vt, ns));
        }

      case ISD.TRUNCATE;
        src := op0;
        obits := xl_scalar_value_bits(dag, src);
        if !mvt_is_vector(sd_vt(dag, src)) && obits <= 64 {
            if xl_sdb(c, tlo, src, demanded, known, depth + 1) { drop_flags(dag, n, SDF_NUW | SDF_NSW); return true; }
            known.* = kb_trunc(known.*, cast(u32) bits);
            // Attempt to avoid multi-use ops if we don't need anything from them.
            ns := xl_smudb(c, src, demanded, 1, depth + 1);
            if !sd_is_null(ns) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.TRUNCATE, vt, ns));
            // If the input is only used by this truncate, see if we can shrink it based on the known demanded bits.
            if sd_vopc(dag, src) == ISD.SRL && !(tlo.legal_types && !xl_is_type_desirable_for_op(st, ISD.SRL, vt)) && sd_has_one_use(dag, src.node) {
                // (isTruncateFree(SDValue Src, VT) is the type form on X86, so the "free only at trunc(srl)" case
                //  never applies)
                ok, sv := xl_db_valid_shift_amount(dag, src, depth + 2);
                if ok && sv < bits {
                    high := (xl_db_high(obits - bits, obits) >> cast(u64) sv) & all;
                    if (high & demanded) == 0 {
                        ntr := sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, src.node, 0));
                        return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SRL, vt, ntr, xl_db_shift_amount_constant(dag, cast(u64) sv, vt)));
                    }
                }
            }
        }

      case ISD.AssertZext;
        zbits := cast(s64) mvt_size_in_bits(xl_db_vt_operand(dag, op1));
        in_mask := xl_db_mask(zbits);
        if xl_sdb(c, tlo, op0, (~in_mask | demanded) & all, known, depth + 1) return true;
        known.zero |= ~in_mask & all;
        known.one &= ~known.zero;

      case ISD.EXTRACT_VECTOR_ELT;
        // (SimplifyDemandedBits of the vector source: vectors are not simplified here)
        known.* = xl_db_known(dag, op, bits, depth);

      case ISD.BITCAST;
        src := op0;
        svt := sd_vt(dag, src);
        // (FP->Int sign-bit FGETSIGN: not legal on X86)
        if mvt_is_vector(svt) {
            // Bitcast from a vector: SimplifyDemandedVectorElts of the source elements, then SimplifyDemandedBits
            // of them (vectors: not simplified here).
            nseb := xl_scalar_value_bits(dag, src);
            nse := xl_num_elts(dag, src);
            if bits % nseb == 0 && nse <= 64 {
                tu: u64; tz: u64;
                if xl_sdve(c, tlo, src, xl_low_bits(nse), *tu, *tz, depth + 1) return true;
            } else if nseb % bits == 0 && nse <= 64 {
                tu: u64; tz: u64;
                if xl_sdve(c, tlo, src, 1, *tu, *tz, depth + 1) return true;
            }
        } else if xl_scalar_value_bits(dag, src) == bits && bits <= 64 {
            // (IsLE, NumSrcEltBits % BitWidth == 0, scalar source)
            ks: Sd_Known;
            if xl_sdb(c, tlo, src, demanded, *ks, depth + 1) return true;
            // (SimplifyMultipleUseDemandedBits of the source: not ported)
        }
        // If this is a bitcast, let computeKnownBits handle it.
        if depth > 0 { known.* = xl_db_known(dag, op, bits, depth); return false; }

      case ISD.MUL; #through; case ISD.PTRADD; #through; case ISD.ADD; #through; case ISD.SUB;
        if opc == ISD.MUL {
            if xl_db_is_pow2(demanded) {
                ctz := xl_db_ctz(demanded, bits);
                cn := xl_db_const(dag, op1);
                if cn != SD_NULL_NODE && xl_db_ctz(xl_db_cval(dag, cn, bits), bits) == ctz
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SHL, vt, op0, xl_db_shift_amount_constant(dag, cast(u64) ctz, vt)));
            }
            // For a squared value "X * X", the bottom 2 bits are 0 and X[0].
            if op0 == op1 && demanded < 4 return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.AND, vt, op0, sd_get_constant(dag, 1, vt)));
        }
        if opc == ISD.PTRADD && sd_vt(dag, op0) != sd_vt(dag, op1) { known.* = xl_db_known(dag, op, bits, depth); }
        else {
            flags := dag.n_flags[n];
            dlz := xl_db_clz(demanded, bits);
            lo_mask := xl_db_mask(bits - dlz);
            ko0: Sd_Known; ko1: Sd_Known;
            if xl_sdb(c, tlo, op1, lo_mask, *ko1, depth + 1) { drop_flags(dag, n, SDF_NUW | SDF_NSW); return true; }
            lhs_mask := lo_mask;
            if opc == ISD.MUL { tz := cast(s64) kb_count_min_trailing_zeros(ko1); lhs_mask &= xl_db_mask(max(bits - tz, 0)); }
            if xl_sdb(c, tlo, op0, lhs_mask, *ko0, depth + 1) { drop_flags(dag, n, SDF_NUW | SDF_NSW); return true; }
            if xl_shrink_demanded_op(c, tlo, op, bits, demanded) { drop_flags(dag, n, SDF_NUW | SDF_NSW); return true; }
            // neg x with only low bit demanded is simply x.
            if opc == ISD.SUB && demanded == 1 && xl_is_null_constant(dag, op0) return xl_tlo_combine_to(tlo, op, op1);
            // Attempt to avoid multi-use ops if we don't need anything from them.
            if lo_mask != all {
                d0 := xl_smudb(c, op0, lo_mask, 1, depth + 1);
                d1 := xl_smudb(c, op1, lo_mask, 1, depth + 1);
                if !sd_is_null(d0) || !sd_is_null(d1) {
                    r := sd_get_node_flags(dag, opc, vt, .[ifx sd_is_null(d0) then op0 else d0, ifx sd_is_null(d1) then op1 else d1], flags & ~cast(u32) (SDF_NUW | SDF_NSW));
                    return xl_tlo_combine_to(tlo, op, r);
                }
            }
            // If we have a constant operand, we may be able to turn it into -1 if we do not demand the high bits.
            cn := xl_db_const(dag, op1);
            high_mask := xl_db_high(dlz, bits);
            if cn != SD_NULL_NODE {
                cv := xl_db_cval(dag, cn, bits);
                if cv != all && cv != 1 && (cv | high_mask) == all {
                    r := sd_get_node_flags(dag, opc, vt, .[op0, sd_get_all_ones_constant(dag, vt)], flags & ~cast(u32) (SDF_NUW | SDF_NSW));
                    return xl_tlo_combine_to(tlo, op, r);
                }
            }
            // Match a multiply with a disguised negated-power-of-2 and convert to an equivalent shift-left amount.
            shl_amt :: (dag: *Sel_Dag, m: SDValue, high_mask: u64, bits: s64) -> s64 {
                if sd_vopc(dag, m) != ISD.MUL || !sd_value_has_one_use(dag, m) return 0;
                mc := xl_db_const(dag, sd_op(dag, m.node, 1));
                if mc == SD_NULL_NODE || sd_is_opaque(dag, mc) return 0;
                v := xl_db_cval(dag, mc, bits);
                if v == 0 || xl_db_is_pow2(v) return 0;
                u := (v | high_mask) & xl_db_mask(bits);
                neg := (0 - u) & xl_db_mask(bits);
                if xl_db_is_pow2(neg) return xl_db_ctz(neg, bits);   // isNegatedPowerOf2 (non-zero -u, power of two)
                return 0;
            }
            if xl_is_operation_legal_or_custom(st, ISD.SHL, vt) {
                fold_mul :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, nt: u32, x: SDValue, y: SDValue, amt: s64, vt: MVT) -> bool {
                    dag := c.dag;
                    shl := sd_get_node(dag, ISD.SHL, vt, x, xl_db_shift_amount_constant(dag, cast(u64) amt, vt));
                    return xl_tlo_combine_to(tlo, op, sd_get_node(dag, nt, vt, y, shl));
                }
                if opc == ISD.ADD {
                    a := shl_amt(dag, op0, high_mask, bits);
                    if a return fold_mul(c, tlo, op, ISD.SUB, sd_op(dag, op0.node, 0), op1, a, vt);
                    a = shl_amt(dag, op1, high_mask, bits);
                    if a return fold_mul(c, tlo, op, ISD.SUB, sd_op(dag, op1.node, 0), op0, a, vt);
                }
                if opc == ISD.SUB {
                    a := shl_amt(dag, op1, high_mask, bits);
                    if a return fold_mul(c, tlo, op, ISD.ADD, sd_op(dag, op1.node, 0), op0, a, vt);
                }
            }
            if opc == ISD.MUL known.* = kb_mul(ko0, ko1);
            else known.* = kb_add_sub(opc != ISD.SUB, (flags & SDF_NSW) != 0, (flags & SDF_NUW) != 0, ko0, ko1);
        }

      case ISD.FABS;
        sign := (cast(u64) 1) << cast(u64) (bits - 1);
        if (demanded & sign) == 0 return xl_tlo_combine_to(tlo, op, op0);
        if xl_sdb(c, tlo, op0, demanded, known, depth + 1) return true;
        if kb_is_non_negative(known.*) return xl_tlo_combine_to(tlo, op, op0);
        if kb_is_negative(known.*) return xl_tlo_combine_to(tlo, op, sd_get_node_flags(dag, ISD.FNEG, vt, .[op0], dag.n_flags[n]));
        known.zero |= sign; known.one &= ~sign;

      case ISD.FCOPYSIGN;
        b0 := xl_scalar_value_bits(dag, op0); b1 := xl_scalar_value_bits(dag, op1);
        s0 := (cast(u64) 1) << cast(u64) (b0 - 1); s1 := (cast(u64) 1) << cast(u64) (b1 - 1);
        if (demanded & s0) == 0 return xl_tlo_combine_to(tlo, op, op0);
        if b1 > 64 { known.* = kb_unknown(cast(u32) bits); }
        else {
            if xl_sdb(c, tlo, op0, ~s0 & demanded, known, depth + 1) return true;
            if xl_sdb(c, tlo, op1, s1, *k2, depth + 1) return true;
            if kb_is_non_negative(k2) return xl_tlo_combine_to(tlo, op, sd_get_node_flags(dag, ISD.FABS, vt, .[op0], dag.n_flags[n]));
            if kb_is_negative(k2) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.FNEG, vt, sd_get_node(dag, ISD.FABS, vt, op0)));
            known.zero &= ~s0; known.one &= ~s0;
        }

      case ISD.FNEG;
        sign := (cast(u64) 1) << cast(u64) (bits - 1);
        if (demanded & sign) == 0 return xl_tlo_combine_to(tlo, op, op0);
        if xl_sdb(c, tlo, op0, demanded, known, depth + 1) return true;
        if ((known.zero | known.one) & sign) != 0 { known.zero ^= sign; known.one ^= sign; }

      case;
        if opc >= ISD.BUILTIN_OP_END || opc == ISD.INTRINSIC_WO_CHAIN {
            if xl_x86_sdb_for_target_node(c, tlo, op, demanded, known, depth) return true;
        } else {
            // Just use computeKnownBits to compute output bits.
            known.* = xl_db_known(dag, op, bits, depth);
        }
    }

    // If we know the value of all of the demanded bits, return this as a constant.
    if !xl_is_target_canonical_constant_node(dag, op) && known.bits == cast(u32) bits && (demanded & ~(known.zero | known.one)) == 0 {
        // Avoid folding to a constant if any OpaqueConstant is involved.
        for i: 0..cast(s64) sd_nops(dag, n) - 1 {
            o := sd_op(dag, n, cast(u32) i);
            if sd_vopc(dag, o) == ISD.Constant && sd_is_opaque(dag, o.node) return false;
        }
        if mvt_is_integer(vt) return xl_tlo_combine_to(tlo, op, sd_get_constant(dag, known.one, vt));
        if mvt_is_floating_point(vt) && (vt == .f32 || vt == .f64) {
            w: [1] u64 = .[known.one];
            return xl_tlo_combine_to(tlo, op, sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(vt), w), vt));
        }
    }
    // (the multi-use retry for the original demanded elements: scalars have one element)
    return false;
}

xl_db_min_sign_bits :: (k: Sd_Known) -> s64 {
    // KnownBits::countMinSignBits
    if kb_is_non_negative(k) return cast(s64) kb_count_min_leading_zeros(k);
    if kb_is_negative(k) return cast(s64) kb_count_min_leading_ones(k);
    return 1;
}

// isKnownToBeAPowerOfTwo(Y, OrZero = true) (the constant and known-bits forms)
xl_db_is_known_pow2_or_zero :: (dag: *Sel_Dag, y: SDValue, depth: s64) -> bool {
    if sd_vopc(dag, y) == ISD.Constant {
        bits := xl_scalar_value_bits(dag, y);
        v := xl_db_cval(dag, y.node, bits);
        return v == 0 || xl_db_is_pow2(v);
    }
    // (shl 1, x) / (srl signmask, x) and the other recursive forms: not ported
    return false;
}

// isGuaranteedNotToBeUndefOrPoison for scalars (constants only)
xl_db_not_undef_or_poison_scalar :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    return o == ISD.Constant || o == ISD.ConstantFP;
}

// the VT operand of SIGN_EXTEND_INREG / AssertZext
xl_db_vt_operand :: (dag: *Sel_Dag, v: SDValue) -> MVT { return cast(MVT) dag.n_aux[v.node]; }

// X86TargetLowering::SimplifyDemandedBitsForTargetNode (the scalar CMOV case; the default takes
// computeKnownBitsForTargetNode)
xl_x86_sdb_for_target_node :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, demanded: u64, known: *Sd_Known, depth: s64) -> bool {
    dag := c.dag;
    n := op.node;
    bits := xl_scalar_value_bits(dag, op);
    if sd_opc(dag, n) == X86ISD.CMOV {
        k2: Sd_Known;
        if xl_sdb(c, tlo, sd_op(dag, n, 1), demanded, *k2, depth + 1) return true;
        if xl_sdb(c, tlo, sd_op(dag, n, 0), demanded, known, depth + 1) return true;
        // Check whether we can fold away a cond ? 0 : 1 cmov after shrinking operands based on demanded bits.
        kd := kb_constant(demanded, cast(u32) bits);
        kf := xl_kb_and_op(known.*, kd);
        kt := xl_kb_and_op(k2, kd);
        if xl_kb_is_zero(kf) && kb_is_constant(kt) && kt.one == 1 && mvt_is_scalar_integer(sd_vt(dag, op)) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
            cc := cast(s64) xl_imm_operand(dag, n, 2);
            setcc := xl_get_setcc(dag, cc, sd_op(dag, n, 3));
            return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.ZERO_EXTEND, sd_vt(dag, op), setcc));
        }
        known.* = kb_intersect(known.*, k2);
        return false;
    }
    // TargetLowering::SimplifyDemandedBitsForTargetNode: computeKnownBitsForTargetNode
    known.* = xl_db_known(dag, op, bits, depth);
    return false;
}

// DAGCombiner::SimplifyDemandedBits(Op) (all bits, all elements)
xl_cmb_simplify_demanded_bits :: (c: *Xl_Combiner, op: SDValue) -> bool {
    bits := xl_scalar_value_bits(c.dag, op);
    return xl_cmb_simplify_demanded_bits_mask(c, op, xl_db_mask(bits));
}
// DAGCombiner::SimplifyDemandedBits(Op, DemandedBits)
xl_cmb_simplify_demanded_bits_mask :: (c: *Xl_Combiner, op: SDValue, demanded: u64, assume_single_use := false) -> bool {
    tlo: Xl_Tlo;
    tlo.legal_types = c.legal_types; tlo.legal_ops = c.legal_operations;
    k: Sd_Known;
    if !xl_sdb(c, *tlo, op, demanded, *k, 0, assume_single_use) return false;
    // Revisit the node.
    xl_cmb_add(c, op.node);
    xl_commit_tlo(c, *tlo);
    return true;
}

// visitOR / visitSRA: only their SimplifyDemandedBits step is ported so far (the folds before and after
// it in DAGCombiner.cpp are not)
xl_visit_demanded_bits_only :: (c: *Xl_Combiner, n: u32) -> SDValue {
    vt := sd_node_vt(c.dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    return SD_NULL;
}

// LowerPARITY (X86ISelLowering.cpp; PARITY is created by SimplifyDemandedBits' CTPOP case)
xl_lower_parity :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    x := sd_op(dag, op.node, 0);
    vt := sd_vt(dag, op);
    bits := cast(s64) mvt_size_in_bits(vt);
    // Special case. If the input fits in 8-bits we can use a single 8-bit TEST.
    if vt == .i8 || sd_masked_value_is_zero(dag, x, xl_db_mask(bits) & ~cast(u64) 0xFF) {
        x = sd_get_node(dag, ISD.TRUNCATE, .i8, x);
        flags := sd_get_node(dag, X86ISD.CMP, .i32, x, sd_get_constant(dag, 0, .i8));
        // Copy the inverse of the parity flag into a register with setcc.
        setnp := xl_get_setcc(dag, X86.COND_NP, flags);
        return sd_get_node(dag, ISD.ZERO_EXTEND, vt, setnp);
    }
    // If we have POPCNT, use the default expansion.
    if st_hasPOPCNT(st) return SD_NULL;
    if vt == .i64 {
        // Xor the high and low 16-bits together using a 32-bit operation.
        hi := sd_get_node(dag, ISD.TRUNCATE, .i32, sd_get_node(dag, ISD.SRL, .i64, x, sd_get_constant(dag, 32, .i8)));
        lo := sd_get_node(dag, ISD.TRUNCATE, .i32, x);
        x = sd_get_node(dag, ISD.XOR, .i32, lo, hi);
    }
    if vt != .i16 {
        // Xor the high and low 16-bits together using a 32-bit operation.
        hi16 := sd_get_node(dag, ISD.SRL, .i32, x, sd_get_constant(dag, 16, .i8));
        x = sd_get_node(dag, ISD.XOR, .i32, x, hi16);
    } else {
        // If the input is 16-bits, we need to extend to use an i32 shift below.
        x = sd_get_node(dag, ISD.ANY_EXTEND, .i32, x);
    }
    // Finally xor the low 2 bytes together and use a 8-bit flag setting xor.
    hi := sd_get_node(dag, ISD.TRUNCATE, .i8, sd_get_node(dag, ISD.SRL, .i32, x, sd_get_constant(dag, 8, .i8)));
    lo := sd_get_node(dag, ISD.TRUNCATE, .i8, x);
    xr := sd_get_node_vts(dag, X86ISD.XOR, sd_get_vt_list(dag, .i8, .i32), .[lo, hi]);
    setnp := xl_get_setcc(dag, X86.COND_NP, .{xr.node, 1});
    return sd_get_node(dag, ISD.ZERO_EXTEND, vt, setnp);
}

// the "Attempt to avoid multi-use ops" rebuild of AND/OR/XOR (getNode without the node's flags, like LLVM)
xl_db_multi_use_binop :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, demanded: u64, depth: s64) -> bool {
    dag := c.dag;
    op0 := sd_op(dag, op.node, 0); op1 := sd_op(dag, op.node, 1);
    d0 := xl_smudb(c, op0, demanded, 1, depth + 1);
    d1 := xl_smudb(c, op1, demanded, 1, depth + 1);
    if sd_is_null(d0) && sd_is_null(d1) return false;
    r := sd_get_node(dag, sd_vopc(dag, op), sd_vt(dag, op), ifx sd_is_null(d0) then op0 else d0, ifx sd_is_null(d1) then op1 else d1);
    return xl_tlo_combine_to(tlo, op, r);
}
