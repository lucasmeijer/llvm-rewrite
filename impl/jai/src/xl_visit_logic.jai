// DAGCombiner::visitOR for scalars (with visitORLike and visitORCommutative) and hoistLogicOpWithSameOpcodeHands.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitOR, visitORLike, visitORCommutative,
// hoistLogicOpWithSameOpcodeHands, getBitwiseNotOperand). Not ported (marked in place): the vector folds,
// foldBinOpIntoSelect, combineCarryDiamond, combineOrOfSetCCToUSUBOCarry,
// MatchBSwapHWord(Low), the FSHL/FSHR folds, MatchRotate, MatchLoadCombine, visitADDLike for add-like ORs and the
// VECTOR_SHUFFLE hands of hoistLogicOpWithSameOpcodeHands. (foldLogicOfShifts, foldLogicTreeOfShifts,
// foldMaskedMerge, foldLogicOfSetCCs and foldAndOrOfSETCC live in xl_visit_and.jai.)

// getBitwiseNotOperand(V, Mask, AllowUndefs = false) (SelectionDAG.cpp): X when V is (xor X, -1), or the
// any_extend (not (truncate X)) form when Mask only sets bits in the non-extended part
xl_bitwise_not_operand :: (dag: *Sel_Dag, v: SDValue, mask: SDValue) -> SDValue {
    if xl_db_is_bitwise_not(dag, v) return sd_op(dag, v.node, 0);
    if sd_vopc(dag, mask) != ISD.Constant || sd_vopc(dag, v) != ISD.ANY_EXTEND return SD_NULL;
    ext_arg := sd_op(dag, v.node, 0);
    mbits := xl_db_active_bits(dag.n_aux[mask.node] & kb_mask(cast(u32) min(xl_scalar_value_bits(dag, mask), 64)));
    if xl_scalar_value_bits(dag, ext_arg) >= mbits && xl_db_is_bitwise_not(dag, ext_arg) &&
       sd_vopc(dag, sd_op(dag, ext_arg.node, 0)) == ISD.TRUNCATE && sd_vt(dag, sd_op(dag, sd_op(dag, ext_arg.node, 0).node, 0)) == sd_vt(dag, v)
        return sd_op(dag, sd_op(dag, ext_arg.node, 0).node, 0);
    return SD_NULL;
}

// visitORLike
xl_visit_or_like :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_vt(dag, n1);
    // fold (or x, undef) -> -1
    if !c.legal_operations && (sd_is_undef(dag, n0) || sd_is_undef(dag, n1)) return sd_get_all_ones_constant(dag, vt);
    v := xl_fold_logic_of_setccs(c, false, n0, n1);   // (xl_visit_and.jai)
    if !sd_is_null(v) return v;
    if sd_vopc(dag, n0) == ISD.AND && sd_vopc(dag, n1) == ISD.AND && (sd_has_one_use(dag, n0.node) || sd_has_one_use(dag, n1.node)) {
        // (or (and X, C1), (and Y, C2))  -> (and (or X, Y), C3) if possible.
        c1 := sd_op(dag, n0.node, 1); c2 := sd_op(dag, n1.node, 1);
        if sd_vopc(dag, c1) == ISD.Constant && !sd_is_opaque(dag, c1.node) && sd_vopc(dag, c2) == ISD.Constant && !sd_is_opaque(dag, c2.node) {
            bits := cast(u32) mvt_size_in_bits(vt);
            lm := dag.n_aux[c1.node] & kb_mask(bits); rm := dag.n_aux[c2.node] & kb_mask(bits);
            if sd_masked_value_is_zero(dag, sd_op(dag, n0.node, 0), rm & ~lm) && sd_masked_value_is_zero(dag, sd_op(dag, n1.node, 0), lm & ~rm) {
                saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
                x := sd_get_node(dag, ISD.OR, vt, sd_op(dag, n0.node, 0), sd_op(dag, n1.node, 0));
                dag.cur_order = saved;
                return sd_get_node(dag, ISD.AND, vt, x, sd_get_constant(dag, lm | rm, vt));
            }
        }
        // (or (and X, M), (and X, N)) -> (and X, (or M, N))
        if sd_op(dag, n0.node, 0) == sd_op(dag, n1.node, 0) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
            x := sd_get_node(dag, ISD.OR, vt, sd_op(dag, n0.node, 1), sd_op(dag, n1.node, 1));
            dag.cur_order = saved;
            return sd_get_node(dag, ISD.AND, vt, sd_op(dag, n0.node, 0), x);
        }
    }
    return SD_NULL;
}

// visitORCommutative (the and/xor folds)
xl_visit_or_commutative :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_vt(dag, n0);
    resize :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
        o := sd_vopc(dag, v);
        if o == ISD.ZERO_EXTEND || o == ISD.TRUNCATE return sd_op(dag, v.node, 0);
        return v;
    }
    n0r := resize(dag, n0);
    if sd_vopc(dag, n0r) == ISD.AND {
        n1r := resize(dag, n1);
        n00 := sd_op(dag, n0r.node, 0); n01 := sd_op(dag, n0r.node, 1);
        // fold or (and x, y), x --> x
        if n00 == n1r || n01 == n1r return n1;
        // fold (or (and X, (xor Y, -1)), Y) -> (or X, Y)
        no := xl_bitwise_not_operand(dag, n01, n00);
        if !sd_is_null(no) && resize(dag, no) == n1r return sd_get_node(dag, ISD.OR, vt, sd_get_zext_or_trunc(dag, n00, vt), n1);
        // fold (or (and (xor Y, -1), X), Y) -> (or X, Y)
        no = xl_bitwise_not_operand(dag, n00, n01);
        if !sd_is_null(no) && resize(dag, no) == n1r return sd_get_node(dag, ISD.OR, vt, sd_get_zext_or_trunc(dag, n01, vt), n1);
    }
    if sd_vopc(dag, n0) == ISD.XOR {
        x := sd_op(dag, n0.node, 0); y := sd_op(dag, n0.node, 1);
        // fold or (xor X, N1), N1 --> or X, N1  (m_Xor is commutative)
        if y == n1 return sd_get_node(dag, ISD.OR, vt, x, n1);
        if x == n1 return sd_get_node(dag, ISD.OR, vt, y, n1);
        // fold or (xor x, y), (x and/or y) --> or x, y
        o1 := sd_vopc(dag, n1);
        if (o1 == ISD.AND || o1 == ISD.OR) {
            a := sd_op(dag, n1.node, 0); b := sd_op(dag, n1.node, 1);
            if (a == x && b == y) || (a == y && b == x) return sd_get_node(dag, ISD.OR, vt, x, y);   // (m_And/m_Or are commutative)
        }
    }
    r := xl_fold_logic_of_shifts(dag, n, n0, n1);   // (xl_visit_and.jai)
    if !sd_is_null(r) return r;
    // (the FSHL/FSHR folds: not ported)
    return SD_NULL;
}

// visitOR (scalars)
xl_visit_or :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n1);
    if mvt_is_vector(vt) return SD_NULL;   // (the vector folds: not ported)
    // x | x --> x
    if n0 == n1 return n0;
    // (constant folding and canonicalization happen in getNode)
    if mvt_size_in_bits(vt) > 64 return SD_NULL;
    // fold (or x, 0) -> x
    if xl_is_null_constant(dag, n1) return n0;
    // fold (or x, -1) -> -1
    if xl_is_all_ones_constant(dag, n1) return n1;
    // (foldBinOpIntoSelect: not ported)
    // fold (or x, c) -> c iff (x & ~c) == 0
    if sd_vopc(dag, n1) == ISD.Constant && sd_masked_value_is_zero(dag, n0, ~dag.n_aux[n1.node] & kb_mask(cast(u32) mvt_size_in_bits(vt))) return n1;
    r := xl_fold_and_or_of_setcc(c, n);   // (xl_visit_and.jai)
    if !sd_is_null(r) return r;
    r = xl_visit_or_like(c, n0, n1, n);
    if !sd_is_null(r) return r;
    // (combineCarryDiamond, combineOrOfSetCCToUSUBOCarry, MatchBSwapHWord(Low): not ported)
    // reassociate or
    r = xl_reassociate_ops(c, ISD.OR, n0, n1, dag.n_flags[n]);
    if !sd_is_null(r) return r;
    // Canonicalize (or (and X, c1), c2) -> (and (or X, c2), c1|c2) iff (c1 & c2) != 0
    if sd_vopc(dag, n0) == ISD.AND && sd_has_one_use(dag, n0.node) {
        c1 := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, c1) == ISD.Constant && sd_vopc(dag, n1) == ISD.Constant && !sd_is_opaque(dag, c1.node) && !sd_is_opaque(dag, n1.node) &&
           (dag.n_aux[c1.node] & dag.n_aux[n1.node]) != 0 {
            m := kb_mask(cast(u32) mvt_size_in_bits(vt));
            saved := dag.cur_order; dag.cur_order = dag.n_order[n1.node];
            cor := sd_get_constant(dag, (dag.n_aux[n1.node] | dag.n_aux[c1.node]) & m, vt);
            dag.cur_order = dag.n_order[n0.node];
            ior := sd_get_node(dag, ISD.OR, vt, sd_op(dag, n0.node, 0), n1);
            dag.cur_order = saved;
            xl_cmb_add(c, ior.node);
            return sd_get_node(dag, ISD.AND, vt, cor, ior);
        }
    }
    r = xl_visit_or_commutative(c, n0, n1, n);
    if !sd_is_null(r) return r;
    r = xl_visit_or_commutative(c, n1, n0, n);
    if !sd_is_null(r) return r;
    // Simplify: (or (op x...), (op y...))  -> (op (or x, y))
    if sd_vopc(dag, n0) == sd_vopc(dag, n1) {
        r = xl_hoist_logic_op_with_same_opcode_hands(c, n);
        if !sd_is_null(r) return r;
    }
    // (MatchRotate, MatchLoadCombine: not ported)
    // Simplify the operands using demanded-bits information. (xl_demanded_bits.jai)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // (visitADDLike for add-like ORs: not ported)
    // Postpone until legalization completed to avoid interference with bswap folding
    if c.legal_operations {
        r = xl_fold_logic_tree_of_shifts(dag, n, n0, n1);
        if !sd_is_null(r) return r;
    }
    if mvt_is_scalar_integer(vt) && vt != .i1 {
        r = xl_fold_masked_merge(c, n);
        if !sd_is_null(r) return r;
    }
    return SD_NULL;
}

// hoistLogicOpWithSameOpcodeHands: logic_op (hand_op X...), (hand_op Y...) --> hand_op (logic_op X, Y)...
// (the VECTOR_SHUFFLE hands: not ported)
xl_hoist_logic_op_with_same_opcode_hands :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    lopc := sd_opc(dag, n);
    hopc := sd_vopc(dag, n0);
    // Bail early if none of these transforms apply.
    if sd_nops(dag, n0.node) == 0 return SD_NULL;
    // Handle size-changing casts (or sign_extend_inreg).
    x := sd_op(dag, n0.node, 0);
    y := sd_op(dag, n1.node, 0);
    xvt := sd_vt(dag, x);
    is_ext := hopc == ISD.ANY_EXTEND || hopc == ISD.ZERO_EXTEND || hopc == ISD.SIGN_EXTEND;
    is_ext_vec_in_reg := hopc == ISD.ANY_EXTEND_VECTOR_INREG || hopc == ISD.ZERO_EXTEND_VECTOR_INREG || hopc == ISD.SIGN_EXTEND_VECTOR_INREG;
    if is_ext || is_ext_vec_in_reg || (hopc == ISD.SIGN_EXTEND_INREG && sd_op(dag, n0.node, 1) == sd_op(dag, n1.node, 1)) {
        // If both operands have other uses, this transform would create extra instructions without eliminating anything.
        if !sd_value_has_one_use(dag, n0) && !sd_value_has_one_use(dag, n1) return SD_NULL;
        // We need matching integer source types.
        if xvt != sd_vt(dag, y) return SD_NULL;
        // Don't create an illegal op during or after legalization. Don't ever create an unsupported vector op.
        if (mvt_is_vector(vt) || c.legal_operations) && !xl_is_operation_legal_or_custom(st, lopc, xvt) return SD_NULL;
        // Avoid infinite looping with PromoteIntBinOp.
        if (hopc == ISD.ANY_EXTEND || hopc == ISD.ANY_EXTEND_VECTOR_INREG) && c.legal_types && !xl_is_type_desirable_for_op(st, lopc, xvt)
            return SD_NULL;
        flags: u32 = 0;
        if (dag.n_flags[n] & SDF_DISJOINT) && is_ext flags |= SDF_DISJOINT;
        logic := sd_get_node_flags(dag, lopc, xvt, .[x, y], flags);
        if hopc == ISD.SIGN_EXTEND_INREG return sd_get_node(dag, hopc, vt, logic, sd_op(dag, n0.node, 1));
        return sd_get_node(dag, hopc, vt, logic);
    }
    // logic_op (truncate x), (truncate y) --> truncate (logic_op x, y)
    if hopc == ISD.TRUNCATE {
        if !sd_value_has_one_use(dag, n0) && !sd_value_has_one_use(dag, n1) return SD_NULL;
        if xvt != sd_vt(dag, y) return SD_NULL;
        if c.legal_operations && !xl_is_operation_legal(st, lopc, xvt) return SD_NULL;
        // Be extra careful sinking truncate. If it's free, there's no benefit in widening a binop. Also, don't create a
        // logic op on an illegal type.
        if xl_is_zext_free_vt(vt, xvt) && xl_is_truncate_free_vt(xvt, vt) return SD_NULL;
        if !xl_is_type_legal(st, xvt) return SD_NULL;
        logic := sd_get_node(dag, lopc, xvt, x, y);
        return sd_get_node(dag, hopc, vt, logic);
    }
    // For binops SHL/SRL/SRA/AND: logic_op (OP x, z), (OP y, z) --> OP (logic_op x, y), z
    if (hopc == ISD.SHL || hopc == ISD.SRL || hopc == ISD.SRA || hopc == ISD.AND) && sd_op(dag, n0.node, 1) == sd_op(dag, n1.node, 1) {
        // If either operand has other uses, this transform is not an improvement.
        if !sd_value_has_one_use(dag, n0) || !sd_value_has_one_use(dag, n1) return SD_NULL;
        logic := sd_get_node(dag, lopc, xvt, x, y);
        return sd_get_node(dag, hopc, vt, logic, sd_op(dag, n0.node, 1));
    }
    // Unary ops: logic_op (bswap x), (bswap y) --> bswap (logic_op x, y)
    if hopc == ISD.BSWAP {
        if !sd_value_has_one_use(dag, n0) || !sd_value_has_one_use(dag, n1) return SD_NULL;
        logic := sd_get_node(dag, lopc, xvt, x, y);
        return sd_get_node(dag, hopc, vt, logic);
    }
    // For funnel shifts FSHL/FSHR: logic_op (OP x, x1, s), (OP y, y1, s) --> OP (logic_op x, y), (logic_op, x1, y1), s
    if (hopc == ISD.FSHL || hopc == ISD.FSHR) && sd_op(dag, n0.node, 2) == sd_op(dag, n1.node, 2) {
        if !sd_value_has_one_use(dag, n0) || !sd_value_has_one_use(dag, n1) return SD_NULL;
        logic0 := sd_get_node(dag, lopc, vt, x, y);
        logic1 := sd_get_node(dag, lopc, vt, sd_op(dag, n0.node, 1), sd_op(dag, n1.node, 1));
        return sd_get_node(dag, hopc, vt, logic0, logic1, sd_op(dag, n0.node, 2));
    }
    // Simplify xor/and/or (bitcast(A), bitcast(B)) -> bitcast(op (A,B)), up until type legalization; also
    // SCALAR_TO_VECTOR because xor/or/and operations are cheaper on scalars.
    if (hopc == ISD.BITCAST || hopc == ISD.SCALAR_TO_VECTOR) && c.level <= .AfterLegalizeTypes {
        // Input types must be integer and the same.
        if mvt_is_integer(xvt) && xvt == sd_vt(dag, y) &&
           !(mvt_is_vector(vt) && xl_is_type_legal(st, vt) && !mvt_is_vector(xvt) && !xl_is_type_legal(st, xvt)) {
            logic := sd_get_node(dag, lopc, xvt, x, y);
            return sd_get_node(dag, hopc, vt, logic);
        }
    }
    // (the VECTOR_SHUFFLE hands: not ported)
    return SD_NULL;
}
