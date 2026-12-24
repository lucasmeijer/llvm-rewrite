// DAGCombiner's carry visitors: visitUADDO_CARRY (with visitUADDO_CARRYLike and combineUADDO_CARRYDiamond),
// visitSADDO_CARRY (visitSADDO_CARRYLike), visitUSUBO_CARRY, visitSSUBO_CARRY and visitSETCCCARRY, plus
// combineCarryDiamond (called from visitAND / visitOR / visitXOR) and combineOrOfSetCCToUSUBOCarry (visitOR).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (those functions, extractBooleanFlip with Force) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (getBoolExtOrTrunc, getLogicalNOT; X86 booleans are
// ZeroOrOneBooleanContent for scalars).

// SelectionDAG::getBoolExtOrTrunc (ZeroOrOne booleans): zext or trunc
xl_bool_ext_or_trunc :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {
    from := mvt_size_in_bits(sd_vt(dag, v)); to := mvt_size_in_bits(vt);
    if from == to return v;
    return sd_get_node(dag, ifx to < from then cast(u32) ISD.TRUNCATE else ISD.ZERO_EXTEND, vt, v);
}
// SelectionDAG::getLogicalNOT (ZeroOrOne booleans): xor v, 1
xl_logical_not :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {
    return sd_get_node(dag, ISD.XOR, vt, v, sd_get_constant(dag, 1, vt));
}
// extractBooleanFlip(V, DAG, TLI, Force = true)
xl_extract_boolean_flip_force :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
    if sd_vopc(dag, v) == ISD.Constant return xl_logical_not(dag, v, sd_vt(dag, v));
    if sd_vopc(dag, v) != ISD.XOR return SD_NULL;
    if xl_is_bool_constant(dag, sd_op(dag, v.node, 1)) == 1 return sd_op(dag, v.node, 0);
    k := sd_op(dag, v.node, 1);
    if sd_vopc(dag, k) == ISD.Constant || (sd_vopc(dag, k) == ISD.BUILD_VECTOR && !sd_is_null(sd_build_vector_splat_value(dag, k.node, null)))
        return xl_logical_not(dag, v, sd_vt(dag, v));   // isConstOrConstSplat(V.getOperand(1), false)
    return SD_NULL;
}

// combineUADDO_CARRYDiamond: (uaddo_carry X, 0, (uaddo_carry A, B, Z):Carry) for the diamond carry patterns
xl_combine_uaddo_carry_diamond :: (c: *Xl_Combiner, x: SDValue, carry0: SDValue, carry1: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    if carry1.res != 1 || carry0.res != 1 return SD_NULL;
    if sd_vopc(dag, carry1) != ISD.UADDO return SD_NULL;
    z: SDValue;
    // First look for a suitable Z: (uaddo_carry Y, 0, Z) or its equivalent (uaddo Y, 1) for Z = true
    if sd_vopc(dag, carry0) == ISD.UADDO_CARRY && xl_is_null_constant(dag, sd_op(dag, carry0.node, 1)) {
        z = sd_op(dag, carry0.node, 2);
    } else if sd_vopc(dag, carry0) == ISD.UADDO && xl_is_one_constant(dag, sd_op(dag, carry0.node, 1)) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[sd_op(dag, carry0.node, 1).node];   // SDLoc(Carry0.getOperand(1))
        z = sd_get_constant(dag, 1, sd_node_vt(dag, carry0.node, 1));
        dag.cur_order = saved;
    } else return SD_NULL;
    cancel_diamond :: (c: *Xl_Combiner, a: SDValue, b: SDValue, z: SDValue, x: SDValue, carry0: SDValue, n: u32) -> SDValue {
        dag := c.dag;
        new_y := sd_get_node_vts(dag, ISD.UADDO_CARRY, dag.n_vts[carry0.node], .[a, b, z]);
        xl_cmb_add(c, new_y.node);
        return sd_get_node_vts(dag, ISD.UADDO_CARRY, dag.n_vts[n], .[x, sd_get_constant(dag, 0, sd_vt(dag, x)), .{new_y.node, 1}]);
    }
    c0 := carry0.node; c1 := carry1.node;
    if sd_op(dag, c0, 0) == SDValue.{c1, 0} return cancel_diamond(c, sd_op(dag, c1, 0), sd_op(dag, c1, 1), z, x, carry0, n);
    if sd_op(dag, c1, 0) == SDValue.{c0, 0} return cancel_diamond(c, sd_op(dag, c0, 0), sd_op(dag, c1, 1), z, x, carry0, n);
    if sd_op(dag, c1, 1) == SDValue.{c0, 0} return cancel_diamond(c, sd_op(dag, c1, 0), sd_op(dag, c0, 0), z, x, carry0, n);
    return SD_NULL;
}

// visitUADDO_CARRYLike
xl_visit_uaddo_carry_like :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, carry_in: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    // fold (uaddo_carry (xor a, -1), b, c) -> (usubo_carry b, a, !c) and flip carry.
    if xl_db_is_bitwise_not(dag, n0) {
        not_c := xl_extract_boolean_flip_force(dag, carry_in);
        if !sd_is_null(not_c) {
            sub := sd_get_node_vts(dag, ISD.USUBO_CARRY, dag.n_vts[n], .[n1, sd_op(dag, n0.node, 0), not_c]);
            return xl_cmb_combine_to2(c, n, sub, xl_logical_not(dag, .{sub.node, 1}, sd_node_vt(dag, sub.node, 1)));
        }
    }
    // Iff the flag result is dead: (uaddo_carry (add|uaddo X, Y), 0, Carry) -> (uaddo_carry X, Y, Carry), unless the
    // Carry comes from the uaddo.
    o0 := sd_vopc(dag, n0);
    if (o0 == ISD.ADD || (o0 == ISD.UADDO && n0.res == 0 && SDValue.{n0.node, 1} != carry_in)) &&
       xl_is_null_constant(dag, n1) && !sd_has_any_use_of_value(dag, .{n, 1})
        return sd_get_node_vts(dag, ISD.UADDO_CARRY, dag.n_vts[n], .[sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1), carry_in]);
    // When one of the uaddo_carry arguments is itself a carry, we may be facing a diamond carry propagation.
    y := xl_get_as_carry(c, n1);
    if !sd_is_null(y) {
        // Because both are carries, Y and Z can be swapped.
        r := xl_combine_uaddo_carry_diamond(c, n0, y, carry_in, n);
        if !sd_is_null(r) return r;
        r = xl_combine_uaddo_carry_diamond(c, n0, carry_in, y, n);
        if !sd_is_null(r) return r;
    }
    return SD_NULL;
}

// visitUADDO_CARRY
xl_visit_uaddo_carry :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); carry_in := sd_op(dag, n, 2);
    // canonicalize constant to RHS
    if sd_vopc(dag, n0) == ISD.Constant && sd_vopc(dag, n1) != ISD.Constant
        return sd_get_node_vts(dag, ISD.UADDO_CARRY, dag.n_vts[n], .[n1, n0, carry_in]);
    // fold (uaddo_carry x, y, false) -> (uaddo x, y)
    if xl_is_null_constant(dag, carry_in) {
        if !c.legal_operations || xl_is_operation_legal_or_custom(st, ISD.UADDO, sd_node_vt(dag, n, 0))
            return sd_get_node_vts(dag, ISD.UADDO, dag.n_vts[n], .[n0, n1]);
    }
    // fold (uaddo_carry 0, 0, X) -> (and (ext/trunc X), 1) and no carry.
    if xl_is_null_constant(dag, n0) && xl_is_null_constant(dag, n1) {
        vt := sd_vt(dag, n0); carry_vt := sd_vt(dag, carry_in);
        carry_ext := xl_bool_ext_or_trunc(dag, carry_in, vt);
        xl_cmb_add(c, carry_ext.node);
        return xl_cmb_combine_to2(c, n, sd_get_node(dag, ISD.AND, vt, carry_ext, sd_get_constant(dag, 1, vt)), sd_get_constant(dag, 0, carry_vt));
    }
    r := xl_visit_uaddo_carry_like(c, n0, n1, carry_in, n);
    if !sd_is_null(r) return r;
    r = xl_visit_uaddo_carry_like(c, n1, n0, carry_in, n);
    if !sd_is_null(r) return r;
    // We want to avoid useless duplication.
    e := sd_get_node_if_exists(dag, ISD.UADDO_CARRY, dag.n_vts[n], .[n1, n0, carry_in], dag.n_flags[n]);
    if e != SD_NULL_NODE return .{e, 0};
    return SD_NULL;
}

// visitSADDO_CARRY (with visitSADDO_CARRYLike)
xl_visit_saddo_carry :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); carry_in := sd_op(dag, n, 2);
    // canonicalize constant to RHS
    if sd_vopc(dag, n0) == ISD.Constant && sd_vopc(dag, n1) != ISD.Constant
        return sd_get_node_vts(dag, ISD.SADDO_CARRY, dag.n_vts[n], .[n1, n0, carry_in]);
    // fold (saddo_carry x, y, false) -> (saddo x, y)
    if xl_is_null_constant(dag, carry_in) {
        if !c.legal_operations || xl_is_operation_legal_or_custom(st, ISD.SADDO, sd_node_vt(dag, n, 0))
            return sd_get_node_vts(dag, ISD.SADDO, dag.n_vts[n], .[n0, n1]);
    }
    // fold (saddo_carry (xor a, -1), b, c) -> (ssubo_carry b, a, !c)
    like :: (dag: *Sel_Dag, a: SDValue, b: SDValue, carry_in: SDValue, n: u32) -> SDValue {
        if !xl_db_is_bitwise_not(dag, a) return SD_NULL;
        not_c := xl_extract_boolean_flip_force(dag, carry_in);
        if sd_is_null(not_c) return SD_NULL;
        return sd_get_node_vts(dag, ISD.SSUBO_CARRY, dag.n_vts[n], .[b, sd_op(dag, a.node, 0), not_c]);
    }
    r := like(dag, n0, n1, carry_in, n);
    if !sd_is_null(r) return r;
    return like(dag, n1, n0, carry_in, n);
}

// visitUSUBO_CARRY / visitSSUBO_CARRY
xl_visit_subo_carry :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); carry_in := sd_op(dag, n, 2);
    is_unsigned := dag.n_opc[n] == ISD.USUBO_CARRY;
    // fold (usubo_carry x, y, false) -> (usubo x, y); fold (ssubo_carry x, y, false) -> (ssubo x, y)
    if xl_is_null_constant(dag, carry_in) {
        o: u32 = ifx is_unsigned then cast(u32) ISD.USUBO else ISD.SSUBO;
        if !c.legal_operations || xl_is_operation_legal_or_custom(st, o, sd_node_vt(dag, n, 0))
            return sd_get_node_vts(dag, o, dag.n_vts[n], .[n0, n1]);
    }
    // Iff the flag result is dead: (usubo_carry (sub X, Y), 0, Carry) -> (usubo_carry X, Y, Carry)
    if is_unsigned && sd_vopc(dag, n0) == ISD.SUB && xl_is_null_constant(dag, n1) && !sd_has_any_use_of_value(dag, .{n, 1})
        return sd_get_node_vts(dag, ISD.USUBO_CARRY, dag.n_vts[n], .[sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1), carry_in]);
    return SD_NULL;
}

// visitSETCCCARRY: if Carry is false, fold to a regular SETCC.
xl_visit_setcccarry :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if xl_is_null_constant(dag, sd_op(dag, n, 2))
        return sd_get_node_vts(dag, ISD.SETCC, dag.n_vts[n], .[sd_op(dag, n, 0), sd_op(dag, n, 1), sd_op(dag, n, 3)]);
    return SD_NULL;
}

// combineCarryDiamond: {AddCarrySum, CarryOut} = (uaddo_carry A, B, CarryIn) (or usubo_carry) from two
// uaddo / usubo whose carries are merged by N (and / or / xor)
xl_combine_carry_diamond :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    carry0 := xl_get_as_carry(c, n0);
    if sd_is_null(carry0) return SD_NULL;
    carry1 := xl_get_as_carry(c, n1);
    if sd_is_null(carry1) return SD_NULL;
    opc := sd_vopc(dag, carry0);
    if opc != sd_vopc(dag, carry1) return SD_NULL;
    if opc != ISD.UADDO && opc != ISD.USUBO return SD_NULL;
    // Guarantee identical type of CarryOut
    carry_out_vt := sd_node_vt(dag, n, 0);
    if carry_out_vt != sd_node_vt(dag, carry0.node, 1) || carry_out_vt != sd_node_vt(dag, carry1.node, 1) return SD_NULL;
    // Canonicalize the add/sub of A and B as Carry0 and the add/sub of the carry in as Carry1.
    is_operand_of :: (dag: *Sel_Dag, a: u32, b: u32) -> bool {
        for i: 0..cast(s64) sd_nops(dag, b) - 1 if sd_op(dag, b, cast(u32) i).node == a return true;
        return false;
    }
    if is_operand_of(dag, carry1.node, carry0.node) { t := carry0; carry0 = carry1; carry1 = t; }
    // Check if nodes are connected in expected way.
    sum0 := SDValue.{carry0.node, 0};
    if sd_op(dag, carry1.node, 0) != sum0 && sd_op(dag, carry1.node, 1) != sum0 return SD_NULL;
    // The carry in value must be on the righthand side for subtraction.
    carry_in_op: u32 = ifx sd_op(dag, carry1.node, 0) == sum0 then cast(u32) 1 else 0;
    if opc == ISD.USUBO && carry_in_op != 1 return SD_NULL;
    carry_in := sd_op(dag, carry1.node, carry_in_op);
    new_op: u32 = ifx opc == ISD.UADDO then cast(u32) ISD.UADDO_CARRY else ISD.USUBO_CARRY;
    if !xl_is_operation_legal_or_custom(st, new_op, sd_node_vt(dag, carry0.node, 0)) return SD_NULL;
    // (jai's type legalizer has no UADDO_CARRY / USUBO_CARRY expansion: legal types only)
    if !xl_is_type_legal(st, sd_node_vt(dag, carry0.node, 0)) return SD_NULL;
    // Verify that the carry/borrow in is plausibly a carry/borrow bit.
    carry_in = xl_get_as_carry(c, carry_in, true);
    if sd_is_null(carry_in) return SD_NULL;
    carry_in = xl_bool_ext_or_trunc(dag, carry_in, sd_node_vt(dag, carry1.node, 1));
    merged := sd_get_node_vts(dag, new_op, dag.n_vts[carry1.node], .[sd_op(dag, carry0.node, 0), sd_op(dag, carry0.node, 1), carry_in]);
    // The first UADDO/USUBO overflowing means the second can't, so OR and XOR merge the carries and AND is 0.
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, .{carry1.node, 0}, .{merged.node, 0});
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    if dag.n_opc[n] == ISD.AND return sd_get_constant(dag, 0, carry_out_vt);
    return .{merged.node, 1};
}

// combineOrOfSetCCToUSUBOCarry: carry_out = or(icmp ult A, B, and(icmp eq A, B, carry_in)) -> usubo_carry A, B, carry_in
xl_combine_or_of_setcc_to_usubo_carry :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    is_setcc :: (dag: *Sel_Dag, v: SDValue, cc: u32) -> bool {
        return sd_vopc(dag, v) == ISD.SETCC && sd_cond_code(dag, sd_op(dag, v.node, 2)) == cc;
    }
    // m_Or (commutative) of m_SetCC(A, B, ult) and m_And (commutative) of m_c_SetCC(A, B, eq) and CarryIn
    for i: 0..1 {
        ult := sd_op(dag, n, cast(u32) i); an := sd_op(dag, n, cast(u32) (1 - i));
        if !is_setcc(dag, ult, ISD.SETULT) || sd_vopc(dag, an) != ISD.AND continue;
        a := sd_op(dag, ult.node, 0); b := sd_op(dag, ult.node, 1);
        for j: 0..1 {
            eq := sd_op(dag, an.node, cast(u32) j); carry_in := sd_op(dag, an.node, cast(u32) (1 - j));
            if !is_setcc(dag, eq, ISD.SETEQ) continue;
            e0 := sd_op(dag, eq.node, 0); e1 := sd_op(dag, eq.node, 1);
            if !((e0 == a && e1 == b) || (e0 == b && e1 == a)) continue;
            int_vt := sd_vt(dag, a);
            // Skip vectors: USUBO_CARRY on a vector type has no legalization path.
            if mvt_is_vector(int_vt) return SD_NULL;
            // (LLVM asks about getLegalTypeToTransformTo(IntVT) and lets ExpandIntRes_UADDSUBO_CARRY split a wide one;
            // jai's type legalizer has no USUBO_CARRY expansion, so only legal types)
            if !xl_is_type_legal(st, int_vt) || !xl_is_operation_legal_or_custom(st, ISD.USUBO_CARRY, int_vt) return SD_NULL;
            // USUBO_CARRY's carry-in must match boolean contents (ZeroOrOne for X86 scalars).
            cbits := cast(s64) mvt_size_in_bits(sd_vt(dag, carry_in));
            if cbits > 64 || !sd_masked_value_is_zero(dag, carry_in, xl_db_mask(cbits) & ~cast(u64) 1) return SD_NULL;
            r := sd_get_node_vts(dag, ISD.USUBO_CARRY, sd_get_vt_list(dag, int_vt, sd_node_vt(dag, n, 0)), .[a, b, carry_in]);
            return .{r.node, 1};
        }
    }
    return SD_NULL;
}
