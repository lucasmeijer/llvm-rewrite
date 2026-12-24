// DAGCombiner::visitADD and visitADDLike for scalars, with foldAddSubBoolOfMaskedVal, foldAddSubOfSignBit and the
// UADDO_CARRY folds of visitADDLikeCommutative (getAsCarry). visitADDLikeCommutative's other folds and
// foldAddSubMasked1 stay in xl_combine_x86.jai.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp. Not ported (marked in place): the vector folds,
// foldBinOpIntoSelect, reassociateReduction, foldAddToAvg (no legal AVG* for X86 scalars), the vscale/step_vector
// folds; reassociationCanBreakAddressingModePattern is xl_reassoc_can_break_addressing's approximation.

// fold (add (sext i1 ...)) etc. need these: m_Neg(X) = (sub 0, X)
xl_add_is_neg :: (dag: *Sel_Dag, v: SDValue) -> bool { return sd_vopc(dag, v) == ISD.SUB && xl_is_null_constant(dag, sd_op(dag, v.node, 0)); }

// visitADDLike (N is an ADD here; visitOR's add-like call is not ported)
xl_visit_add_like :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    // fold (add x, undef) -> undef
    if sd_is_undef(dag, n0) return n0;
    if sd_is_undef(dag, n1) return n1;
    // (fold (add c1, c2) and the constant canonicalization happen in getNode)
    if mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;   // (vectors: not ported)
    bits := cast(u32) mvt_size_in_bits(vt);
    all := kb_mask(bits);
    if (xl_db_is_bitwise_not(dag, n0) && sd_op(dag, n0.node, 0) == n1) || (xl_db_is_bitwise_not(dag, n1) && sd_op(dag, n1.node, 0) == n0)
        return sd_get_all_ones_constant(dag, vt);
    // fold (add x, 0) -> x
    if xl_is_null_constant(dag, n1) return n0;
    if sd_vopc(dag, n0) == ISD.SUB {
        // fold ((A-c1)+c2) -> (A+(c2-c1))
        k := xl_fold_const_arith(dag, ISD.SUB, vt, n1, sd_op(dag, n0.node, 1));
        if !sd_is_null(k) return sd_get_node(dag, ISD.ADD, vt, sd_op(dag, n0.node, 0), k);
        // fold ((c1-A)+c2) -> (c1+c2)-A
        k = xl_fold_const_arith(dag, ISD.ADD, vt, n1, sd_op(dag, n0.node, 0));
        if !sd_is_null(k) return sd_get_node(dag, ISD.SUB, vt, k, sd_op(dag, n0.node, 1));
    }
    // add (sext i1 X), 1 -> zext (not i1 X)
    if sd_vopc(dag, n0) == ISD.SIGN_EXTEND && sd_value_has_one_use(dag, n0) && xl_is_one_constant(dag, n1) {
        x := sd_op(dag, n0.node, 0);
        if (!c.legal_operations || (xl_is_operation_legal(st, ISD.XOR, sd_vt(dag, x)) && xl_is_operation_legal(st, ISD.ZERO_EXTEND, vt))) &&
           xl_scalar_value_bits(dag, x) == 1
            return sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_get_not(dag, x, sd_vt(dag, x)));
    }
    // Fold (add (or x, c0), c1) -> (add x, (c0 + c1)) and (add (xor x, c0), c1) iff the or / xor is an add.
    if isel_is_add_like(dag, n0, false) {
        k := xl_fold_const_arith(dag, ISD.ADD, vt, n1, sd_op(dag, n0.node, 1));
        if !sd_is_null(k) return sd_get_node(dag, ISD.ADD, vt, sd_op(dag, n0.node, 0), k);
    }
    // (foldBinOpIntoSelect: not ported)
    // reassociate add
    if !xl_reassoc_can_break_addressing(dag, n0, n1) {
        ra := xl_reassociate_ops(c, ISD.ADD, n0, n1, dag.n_flags[n]);
        if !sd_is_null(ra) return ra;
        // (X + Y) + X --> Y + (X + X)  (m_Add is commutative: both outer and inner operand orders)
        for k: 0..1 {
            inner := sd_op(dag, n, cast(u32) k); x := sd_op(dag, n, cast(u32) (1 - k));
            if sd_vopc(dag, inner) != ISD.ADD || !sd_value_has_one_use(dag, inner) continue;
            y := SD_NULL;
            if sd_op(dag, inner.node, 0) == x y = sd_op(dag, inner.node, 1);
            else if sd_op(dag, inner.node, 1) == x y = sd_op(dag, inner.node, 0);
            if sd_is_null(y) continue;
            if x != y {
                // Redistribute shared NUW flag.
                new_flags := dag.n_flags[n] & dag.n_flags[inner.node] & SDF_NUW;
                x2 := sd_get_node_flags(dag, ISD.ADD, vt, .[x, x], new_flags);
                return sd_get_node_flags(dag, ISD.ADD, vt, .[y, x2], new_flags);
            }
            break;
        }
        // Reassociate (add (or x, c), y) -> (add add(x, y), c)) if (or x, c) is equivalent to (add x, c) (and the xor
        // form), when adding c does not introduce instructions for adding carries.
        reassociate_add_or :: (c: *Xl_Combiner, a: SDValue, b: SDValue, vt: MVT) -> SDValue {
            dag := c.dag; st := c.st;
            if isel_is_add_like(dag, a, false) && sd_value_has_one_use(dag, a) && sd_vopc(dag, sd_op(dag, a.node, 1)) == ISD.Constant &&
               !sd_is_opaque(dag, sd_op(dag, a.node, 1).node) {
                // If N0's type does not split or is a sign mask, it does not introduce add carry. (TypeLegal or
                // TypePromoteInteger for the scalar types of at most 64 bits)
                return sd_get_node(dag, ISD.ADD, vt, sd_get_node(dag, ISD.ADD, vt, b, sd_op(dag, a.node, 0)), sd_op(dag, a.node, 1));
            }
            return SD_NULL;
        }
        r := reassociate_add_or(c, n0, n1, vt);
        if !sd_is_null(r) return r;
        r = reassociate_add_or(c, n1, n0, vt);
        if !sd_is_null(r) return r;
        // (reassociateReduction: vectors)
    }
    // fold ((0-A) + B) -> B-A
    if xl_add_is_neg(dag, n0) return sd_get_node(dag, ISD.SUB, vt, n1, sd_op(dag, n0.node, 1));
    // fold (A + (0-B)) -> A-B
    if xl_add_is_neg(dag, n1) return sd_get_node(dag, ISD.SUB, vt, n0, sd_op(dag, n1.node, 1));
    // fold (A+(B-A)) -> B
    if sd_vopc(dag, n1) == ISD.SUB && sd_op(dag, n1.node, 1) == n0 return sd_op(dag, n1.node, 0);
    // fold ((B-A)+A) -> B
    if sd_vopc(dag, n0) == ISD.SUB && sd_op(dag, n0.node, 1) == n1 return sd_op(dag, n0.node, 0);
    // fold ((A-B)+(C-A)) -> (C-B)
    if sd_vopc(dag, n0) == ISD.SUB && sd_vopc(dag, n1) == ISD.SUB && sd_op(dag, n1.node, 1) == sd_op(dag, n0.node, 0)
        return sd_get_node(dag, ISD.SUB, vt, sd_op(dag, n1.node, 0), sd_op(dag, n0.node, 1));
    // fold ((A-B)+(B-C)) -> (A-C)
    if sd_vopc(dag, n0) == ISD.SUB && sd_vopc(dag, n1) == ISD.SUB && sd_op(dag, n1.node, 0) == sd_op(dag, n0.node, 1)
        return sd_get_node(dag, ISD.SUB, vt, sd_op(dag, n0.node, 0), sd_op(dag, n1.node, 1));
    // fold (A+(B-(A+C))) to (B-C) and (A+(B-(C+A))) to (B-C)
    if sd_vopc(dag, n1) == ISD.SUB {
        inner := sd_op(dag, n1.node, 1);
        if sd_vopc(dag, inner) == ISD.ADD {
            if sd_op(dag, inner.node, 0) == n0 return sd_get_node(dag, ISD.SUB, vt, sd_op(dag, n1.node, 0), sd_op(dag, inner.node, 1));
            if sd_op(dag, inner.node, 1) == n0 return sd_get_node(dag, ISD.SUB, vt, sd_op(dag, n1.node, 0), sd_op(dag, inner.node, 0));
        }
    }
    // fold (A+((B-A)+or-C)) to (B+or-C)
    o1 := sd_vopc(dag, n1);
    if o1 == ISD.ADD {
        // (m_Add is commutative)
        for k: 0..1 {
            s := sd_op(dag, n1.node, cast(u32) k);
            if sd_vopc(dag, s) == ISD.SUB && sd_op(dag, s.node, 1) == n0
                return sd_get_node(dag, ISD.ADD, vt, sd_op(dag, s.node, 0), sd_op(dag, n1.node, cast(u32) (1 - k)));
        }
    } else if o1 == ISD.SUB {
        s := sd_op(dag, n1.node, 0);
        if sd_vopc(dag, s) == ISD.SUB && sd_op(dag, s.node, 1) == n0 return sd_get_node(dag, ISD.SUB, vt, sd_op(dag, s.node, 0), sd_op(dag, n1.node, 1));
    }
    // fold (A-B)+(C-D) to (A+C)-(B+D) when A or C is constant
    if sd_vopc(dag, n0) == ISD.SUB && sd_value_has_one_use(dag, n0) && o1 == ISD.SUB && sd_value_has_one_use(dag, n1) {
        a := sd_op(dag, n0.node, 0); b := sd_op(dag, n0.node, 1); cc := sd_op(dag, n1.node, 0); d := sd_op(dag, n1.node, 1);
        if xl_is_constant_or_constant_vector(dag, a) || xl_is_constant_or_constant_vector(dag, cc) {
            saved := dag.cur_order;
            dag.cur_order = dag.n_order[n0.node];
            ac := sd_get_node(dag, ISD.ADD, vt, a, cc);
            dag.cur_order = dag.n_order[n1.node];
            bd := sd_get_node(dag, ISD.ADD, vt, b, d);
            dag.cur_order = saved;
            return sd_get_node(dag, ISD.SUB, vt, ac, bd);
        }
    }
    // fold (add (umax X, C), -C) --> (usubsat X, C)
    if sd_vopc(dag, n0) == ISD.UMAX && xl_cmb_legal_or_custom(c, ISD.USUBSAT, vt) {
        okm, mx := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        oko, ov := xl_sh_const(dag, n1);
        if okm && oko && sd_vt(dag, sd_op(dag, n0.node, 1)) == sd_vt(dag, n1) && (mx & all) == ((~ov + 1) & all)
            return sd_get_node(dag, ISD.USUBSAT, vt, sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1));
    }
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    if xl_is_one_constant(dag, n1) {
        // fold (add (xor a, -1), 1) -> (sub 0, a)
        if xl_db_is_bitwise_not(dag, n0) return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), sd_op(dag, n0.node, 0));
        // fold (add (add (xor a, -1), b), 1) -> (sub b, a)
        if sd_vopc(dag, n0) == ISD.ADD {
            a, xor: SDValue;
            if xl_db_is_bitwise_not(dag, sd_op(dag, n0.node, 0)) { a = sd_op(dag, n0.node, 1); xor = sd_op(dag, n0.node, 0); }
            else if xl_db_is_bitwise_not(dag, sd_op(dag, n0.node, 1)) { a = sd_op(dag, n0.node, 0); xor = sd_op(dag, n0.node, 1); }
            if !sd_is_null(xor) return sd_get_node(dag, ISD.SUB, vt, a, sd_op(dag, xor.node, 0));
        }
        // (add (add x, y), 1 -> sub y, (xor x, -1): preferIncOfAddToSubOfNot is TargetLowering's default, true)
    }
    // (x - y) + -1  ->  add (xor y, -1), x
    if sd_vopc(dag, n0) == ISD.SUB && sd_value_has_one_use(dag, n0) && xl_is_all_ones_constant(dag, n1) {
        not := sd_get_not(dag, sd_op(dag, n0.node, 1), vt);
        return sd_get_node(dag, ISD.ADD, vt, not, sd_op(dag, n0.node, 0));
    }
    // Fold add(mul(add(A, CA), CM), CB) -> add(mul(A, CM), CM*CA+CB). This can help if the inner add has multiple uses.
    if sd_vopc(dag, n1) == ISD.Constant {
        cb := dag.n_aux[n1.node] & all;
        match_mul_add :: (dag: *Sel_Dag, m: SDValue) -> bool, SDValue, SDValue, u64, u64 {
            if sd_vopc(dag, m) != ISD.MUL || !sd_value_has_one_use(dag, m) return false, SD_NULL, SD_NULL, 0, 0;
            okm, cm := xl_sh_const(dag, sd_op(dag, m.node, 1));
            inner := sd_op(dag, m.node, 0);
            if !okm || sd_vopc(dag, inner) != ISD.ADD return false, SD_NULL, SD_NULL, 0, 0;
            oka, ca := xl_sh_const(dag, sd_op(dag, inner.node, 1));
            if !oka return false, SD_NULL, SD_NULL, 0, 0;
            return true, sd_op(dag, inner.node, 0), inner, ca, cm;
        }
        legal_add_imm :: (v: s64) -> bool { return v >= -0x8000_0000 && v <= 0x7FFF_FFFF; }
        ok, a, inner_add, ca, cm := match_mul_add(dag, n0);
        if ok {
            nc := (ca * cm + cb) & all;
            if legal_add_imm(kb_sext_val(nc, bits)) {
                // If all the inputs are nuw, the outputs can be nuw. If all the input are _also_ nsw the outputs can be too.
                flags: u32 = 0;
                if (dag.n_flags[n] & SDF_NUW) && (dag.n_flags[n0.node] & SDF_NUW) && (dag.n_flags[inner_add.node] & SDF_NUW) {
                    flags |= SDF_NUW;
                    if (dag.n_flags[n] & SDF_NSW) && (dag.n_flags[n0.node] & SDF_NSW) && (dag.n_flags[inner_add.node] & SDF_NSW) flags |= SDF_NSW;
                }
                saved := dag.cur_order; dag.cur_order = dag.n_order[n1.node];
                mul := sd_get_node_flags(dag, ISD.MUL, vt, .[a, sd_get_constant(dag, cm & all, vt)], flags);
                dag.cur_order = saved;
                return sd_get_node_flags(dag, ISD.ADD, vt, .[mul, sd_get_constant(dag, nc, vt)], flags);
            }
        }
        // Also look in case there is an intermediate add.
        if sd_vopc(dag, n0) == ISD.ADD && sd_value_has_one_use(dag, n0) {
            for k: 0..1 {
                m := sd_op(dag, n0.node, cast(u32) k); b := sd_op(dag, n0.node, cast(u32) (1 - k));
                ok2, a2, inner2, ca2, cm2 := match_mul_add(dag, m);
                if !ok2 continue;
                nc := (ca2 * cm2 + cb) & all;
                if !legal_add_imm(kb_sext_val(nc, bits)) break;
                flags: u32 = 0;
                omul := ifx sd_op(dag, n0.node, 0) == b then sd_op(dag, n0.node, 1) else sd_op(dag, n0.node, 0);
                if (dag.n_flags[n] & SDF_NUW) && (dag.n_flags[n0.node] & SDF_NUW) && (dag.n_flags[omul.node] & SDF_NUW) &&
                   (dag.n_flags[sd_op(dag, omul.node, 0).node] & SDF_NUW) {
                    flags |= SDF_NUW;
                    if (dag.n_flags[n] & SDF_NSW) && (dag.n_flags[n0.node] & SDF_NSW) && (dag.n_flags[omul.node] & SDF_NSW) &&
                       (dag.n_flags[sd_op(dag, omul.node, 0).node] & SDF_NSW) flags |= SDF_NSW;
                }
                saved := dag.cur_order; dag.cur_order = dag.n_order[n1.node];
                mul := sd_get_node_flags(dag, ISD.MUL, vt, .[a2, sd_get_constant(dag, cm2 & all, vt)], flags);
                add := sd_get_node_flags(dag, ISD.ADD, vt, .[mul, b], flags);
                dag.cur_order = saved;
                return sd_get_node_flags(dag, ISD.ADD, vt, .[add, sd_get_constant(dag, nc, vt)], flags);
            }
        }
    }
    r := xl_visit_add_like_commutative(c, n0, n1, n);
    if !sd_is_null(r) return r;
    r = xl_visit_add_like_commutative(c, n1, n0, n);
    if !sd_is_null(r) return r;
    return SD_NULL;
}

// foldAddSubBoolOfMaskedVal: add (zext i1 (seteq (X & 1), 0)), C --> sub C+1, (zext (X & 1)) and the sub form
xl_fold_add_sub_bool_of_masked_val :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    is_add := sd_opc(dag, n) == ISD.ADD;
    cv := sd_op(dag, n, cast(u32) (ifx is_add then 1 else 0));
    z := sd_op(dag, n, cast(u32) (ifx is_add then 0 else 1));
    okc, cn := xl_sh_const(dag, cv);
    if !okc || sd_vopc(dag, z) != ISD.ZERO_EXTEND return SD_NULL;
    s := sd_op(dag, z.node, 0);
    if sd_vt(dag, s) != .i1 return SD_NULL;
    // Match the compare as: setcc (X & 1), 0, eq.
    if sd_vopc(dag, s) != ISD.SETCC || sd_cond_code(dag, sd_op(dag, s.node, 2)) != ISD.SETEQ || !xl_is_null_constant(dag, sd_op(dag, s.node, 1)) return SD_NULL;
    a := sd_op(dag, s.node, 0);
    if sd_vopc(dag, a) != ISD.AND || !xl_is_one_constant(dag, sd_op(dag, a.node, 1)) return SD_NULL;
    vt := sd_vt(dag, cv);
    bits := cast(u32) mvt_size_in_bits(vt);
    low_bit := sd_get_zext_or_trunc(dag, a, vt);
    c1 := sd_get_constant(dag, (ifx is_add then cn + 1 else cn - 1) & kb_mask(bits), vt);
    return sd_get_node(dag, ifx is_add then cast(u32) ISD.SUB else ISD.ADD, vt, c1, low_bit);
}

// foldAddSubOfSignBit: add (srl (not X), 31), C --> add (sra X, 31), (C + 1); sub C, (srl (not X), 31) --> add (srl X, 31), (C - 1)
xl_fold_add_sub_of_sign_bit :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    is_add := sd_opc(dag, n) == ISD.ADD;
    constant_op := sd_op(dag, n, cast(u32) (ifx is_add then 1 else 0));
    shift_op := sd_op(dag, n, cast(u32) (ifx is_add then 0 else 1));
    is_ci := (sd_vopc(dag, constant_op) == ISD.Constant && !sd_is_opaque(dag, constant_op.node)) || sd_is_foldable_global_address(dag, constant_op);
    if !is_ci || sd_vopc(dag, shift_op) != ISD.SRL return SD_NULL;
    // The shift must be of a 'not' value.
    not := sd_op(dag, shift_op.node, 0);
    if !sd_value_has_one_use(dag, not) || !xl_db_is_bitwise_not(dag, not) return SD_NULL;
    // The shift must be moving the sign bit to the least-significant-bit.
    vt := sd_vt(dag, shift_op);
    sh_amt := sd_op(dag, shift_op.node, 1);
    ok, sa := xl_sh_const(dag, sh_amt);
    if !ok || sa != cast(u64) mvt_size_in_bits(vt) - 1 return SD_NULL;
    new_c := xl_fold_const_arith(dag, ifx is_add then cast(u32) ISD.ADD else ISD.SUB, vt, constant_op, sd_get_constant(dag, 1, vt));
    if sd_is_null(new_c) return SD_NULL;
    new_shift := sd_get_node(dag, ifx is_add then cast(u32) ISD.SRA else ISD.SRL, vt, sd_op(dag, not.node, 0), sh_amt);
    return sd_get_node(dag, ISD.ADD, vt, new_shift, new_c);
}

// getAsCarry: the carry result of a UADDO/USUBO(_CARRY) behind TRUNCATE / ZERO_EXTEND / (and x, 1) (scalars)
xl_get_as_carry :: (c: *Xl_Combiner, v_in: SDValue, force_carry_reconstruction := false) -> SDValue {
    dag := c.dag; st := c.st;
    v := v_in;
    masked := false;
    // First, peel away TRUNCATE/ZERO_EXTEND/AND nodes due to legalization.
    while true {
        if force_carry_reconstruction && sd_vt(dag, v) == .i1 return v;
        o := sd_vopc(dag, v);
        if o == ISD.TRUNCATE || o == ISD.ZERO_EXTEND { v = sd_op(dag, v.node, 0); continue; }
        if o == ISD.AND && xl_is_one_constant(dag, sd_op(dag, v.node, 1)) {
            if force_carry_reconstruction return v;
            masked = true; v = sd_op(dag, v.node, 0); continue;
        }
        break;
    }
    // If this is not a carry, return.
    if v.res != 1 return SD_NULL;
    o := sd_vopc(dag, v);
    if o != ISD.UADDO_CARRY && o != ISD.USUBO_CARRY && o != ISD.UADDO && o != ISD.USUBO return SD_NULL;
    vt := sd_node_vt(dag, v.node, 0);
    if !xl_is_operation_legal_or_custom(st, o, vt) return SD_NULL;
    // If the result is masked, then no matter what kind of bool it is we can return; otherwise the bool type must be
    // 0/1 (ZeroOrOne for scalars, ZeroOrNegativeOne for vectors).
    if mvt_is_vector(sd_vt(dag, v)) && !masked return SD_NULL;
    return v;
}

// the UADDO_CARRY folds at the end of visitADDLikeCommutative
xl_add_like_carry_folds :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_vt(dag, n0);
    // (add X, (uaddo_carry Y, 0, Carry)) -> (uaddo_carry X, Y, Carry)
    if sd_vopc(dag, n1) == ISD.UADDO_CARRY && xl_is_null_constant(dag, sd_op(dag, n1.node, 1)) && n1.res == 0
        return sd_get_node_vts(dag, ISD.UADDO_CARRY, dag.n_vts[n1.node], .[n0, sd_op(dag, n1.node, 0), sd_op(dag, n1.node, 2)]);
    // (add X, Carry) -> (uaddo_carry X, 0, Carry)
    if xl_is_operation_legal_or_custom(st, ISD.UADDO_CARRY, vt) {
        carry := xl_get_as_carry(c, n1);
        if !sd_is_null(carry)
            return sd_get_node_vts(dag, ISD.UADDO_CARRY, sd_get_vt_list(dag, vt, sd_vt(dag, carry)), .[n0, sd_get_constant(dag, 0, vt), carry]);
    }
    return SD_NULL;
}

// visitADD (scalars)
xl_visit_add :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    r := xl_visit_add_like(c, n);
    if !sd_is_null(r) return r;
    if mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    r = xl_fold_add_sub_bool_of_masked_val(c, n);
    if !sd_is_null(r) return r;
    r = xl_fold_add_sub_of_sign_bit(c, n);
    if !sd_is_null(r) return r;
    r = xl_match_rotate(c, n0, n1, true);   // (xl_visit_logic.jai)
    if !sd_is_null(r) return r;
    // (foldAddToAvg: AVGFLOOR*/AVGCEIL* are not legal for X86 scalars)
    // fold (a+b) -> (a|b) iff a and b share no bits.
    if (!c.legal_operations || xl_is_operation_legal(st, ISD.OR, vt)) && sd_have_no_common_bits_set(dag, n0, n1)
        return sd_get_node_flags(dag, ISD.OR, vt, .[n0, n1], SDF_DISJOINT);
    // (the vscale / step_vector folds: not applicable)
    return SD_NULL;
}
