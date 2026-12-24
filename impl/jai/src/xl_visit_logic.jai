// DAGCombiner::visitOR for scalars (with visitORLike and visitORCommutative), hoistLogicOpWithSameOpcodeHands and
// MatchRotate (with matchRotateHalf, stripConstantMask, extractShiftForRotate, matchRotateSub, MatchRotatePosNeg and
// MatchFunnelPosNeg).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitOR, visitORLike, visitORCommutative,
// hoistLogicOpWithSameOpcodeHands, getBitwiseNotOperand, MatchRotate and its helpers). Not ported (marked in place): the vector folds,
// foldBinOpIntoSelect, MatchBSwapHWord(Low), the FSHL/FSHR folds, MatchLoadCombine, visitADDLike for add-like ORs and the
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
    r = xl_combine_carry_diamond(c, n0, n1, n);   // (xl_visit_carry.jai)
    if !sd_is_null(r) return r;
    r = xl_combine_or_of_setcc_to_usubo_carry(c, n);
    if !sd_is_null(r) return r;
    // (MatchBSwapHWord(Low): not ported)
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
    // See if this is some rotate idiom.
    r = xl_match_rotate(c, n0, n1, false);
    if !sd_is_null(r) return r;
    // (MatchLoadCombine: not ported)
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

// ---------------------------------------------------------------- MatchRotate

// stripConstantMask: (and X, C) -> X, Mask = C (isConstantIntBuildVectorOrConstantInt, scalars)
xl_strip_constant_mask :: (dag: *Sel_Dag, op: SDValue) -> SDValue, SDValue {
    if sd_vopc(dag, op) == ISD.AND {
        m := sd_op(dag, op.node, 1);
        if (sd_vopc(dag, m) == ISD.Constant && !sd_is_opaque(dag, m.node)) || sd_is_foldable_global_address(dag, m) return sd_op(dag, op.node, 0), m;
    }
    return op, SD_NULL;
}

// matchRotateHalf: "(X shl/srl V1) & V2" where V2 may not be present; returns (Shift, Mask)
xl_match_rotate_half :: (dag: *Sel_Dag, op_in: SDValue) -> SDValue, SDValue {
    op, mask := xl_strip_constant_mask(dag, op_in);
    if sd_vopc(dag, op) == ISD.SRL || sd_vopc(dag, op) == ISD.SHL return op, mask;
    return SD_NULL, mask;
}

// extractShiftForRotate: extract the needed side of a rotate idiom from a shl/srl/mul/udiv; returns (shift, Mask)
xl_extract_shift_for_rotate :: (c: *Xl_Combiner, opp_shift: SDValue, extract_from_in: SDValue, mask_in: SDValue) -> SDValue, SDValue {
    dag := c.dag;
    mask := mask_in;
    oso := sd_vopc(dag, opp_shift);
    if oso != ISD.SHL && oso != ISD.SRL return SD_NULL, mask;
    extract_from, m2 := xl_strip_constant_mask(dag, extract_from_in);
    if !sd_is_null(m2) mask = m2;
    // Value and Type of the shift.
    opp_lhs := sd_op(dag, opp_shift.node, 0);
    shifted_vt := sd_vt(dag, opp_lhs);
    width := cast(u64) mvt_size_in_bits(shifted_vt);
    // Amount of the existing shift.
    ok_os, os_c := xl_sh_const(dag, sd_op(dag, opp_shift.node, 1));
    efo := sd_vopc(dag, extract_from);
    // (add v v) -> (shl v 1)
    if oso == ISD.SRL && ok_os && efo == ISD.ADD && sd_op(dag, extract_from.node, 0) == sd_op(dag, extract_from.node, 1) &&
       sd_op(dag, extract_from.node, 0) == opp_lhs && os_c == width - 1
        return sd_get_node(dag, ISD.SHL, shifted_vt, opp_lhs, sd_get_constant(dag, 1, xl_shift_amount_ty(shifted_vt))), mask;
    // Preconditions: (or (op0 v c0) (shiftl/r (op0 v c1) c2)). Find opcode of the needed shift to be extracted from
    // (op0 v c0): op0 must be either the needed shift opcode or the mul/udiv equivalent.
    opcode: u32;
    is_mul_or_div := false;
    if oso == ISD.SRL && (efo == ISD.SHL || efo == ISD.MUL) { opcode = ISD.SHL; is_mul_or_div = efo == ISD.MUL; }
    else if oso == ISD.SHL && (efo == ISD.SRL || efo == ISD.UDIV) { opcode = ISD.SRL; is_mul_or_div = efo == ISD.UDIV; }
    else return SD_NULL, mask;
    // op0 must be the same opcode on both sides, have the same LHS argument, and produce the same value type.
    if sd_vopc(dag, opp_lhs) != efo || sd_op(dag, opp_lhs.node, 0) != sd_op(dag, extract_from.node, 0) || shifted_vt != sd_vt(dag, extract_from)
        return SD_NULL, mask;
    ok_ol, ol_c := xl_sh_const(dag, sd_op(dag, opp_lhs.node, 1));
    ok_ef, ef_c := xl_sh_const(dag, sd_op(dag, extract_from.node, 1));
    if !ok_os || os_c == 0 || !ok_ol || ol_c == 0 || !ok_ef || ef_c == 0 return SD_NULL, mask;
    // Compute the shift amount we need to extract to complete the rotate.
    if os_c > width return SD_NULL, mask;
    needed := width - os_c;
    if is_mul_or_div {
        // c2 / (1 << (bitwidth(op0 v c0) - c1)) == c0 and c2 % (1 << (bitwidth(op0 v c0) - c1)) == 0
        if needed >= 64 return SD_NULL, mask;
        div := (cast(u64) 1) << needed;
        if ef_c % div != 0 || ef_c / div != ol_c return SD_NULL, mask;
    } else {
        // c2 - (bitwidth(op0 v c0) - c1) == c0
        if ol_c != ef_c - needed return SD_NULL, mask;
    }
    // Return the expanded shift op that should allow a rotate to be formed.
    shift_vt := sd_vt(dag, sd_op(dag, opp_shift.node, 1));
    return sd_get_node(dag, opcode, sd_vt(dag, extract_from), opp_lhs, sd_get_constant(dag, needed, shift_vt)), mask;
}

// matchRotateSub: can we prove Neg == (Pos == 0 ? 0 : EltSize - Pos) for Pos, Neg in [0, EltSize)?
xl_match_rotate_sub :: (c: *Xl_Combiner, pos_in: SDValue, neg_in: SDValue, elt_size: u64, is_rotate: bool, from_add: bool) -> bool {
    dag := c.dag;
    pos := pos_in; neg := neg_in;
    mask_lo_bits: u64 = 0;
    if is_rotate && !from_add && elt_size != 0 && (elt_size & (elt_size - 1)) == 0 {
        b := cast(u64) xl_db_ctz(elt_size, 64);
        neg_bits := cast(u64) xl_scalar_value_bits(dag, neg);
        if neg_bits >= b && neg_bits <= 64 {
            inner := xl_smudb(c, neg, kb_mask(cast(u32) b), 1, 0);
            if !sd_is_null(inner) { neg = inner; mask_lo_bits = b; }
        }
    }
    // Check whether Neg has the form (sub NegC, NegOp1) for some NegC and NegOp1.
    if sd_vopc(dag, neg) != ISD.SUB return false;
    okn, neg_c := xl_sh_const(dag, sd_op(dag, neg.node, 0));
    if !okn return false;
    neg_op1 := sd_op(dag, neg.node, 1);
    // On the RHS of [A], if Pos is the result of operation on Pos' that won't affect Mask's demanded bits, just replace
    // Pos with Pos'.
    if mask_lo_bits != 0 {
        pos_bits := cast(u64) xl_scalar_value_bits(dag, pos);
        if pos_bits >= mask_lo_bits && pos_bits <= 64 {
            inner := xl_smudb(c, pos, kb_mask(cast(u32) mask_lo_bits), 1, 0);
            if !sd_is_null(inner) pos = inner;
        }
    }
    width: u64;
    nb := cast(u32) xl_scalar_value_bits(dag, sd_op(dag, neg.node, 0));
    if pos == neg_op1 || (sd_vopc(dag, neg_op1) == ISD.TRUNCATE && pos == sd_op(dag, neg_op1.node, 0)) width = neg_c;
    else if sd_vopc(dag, pos) == ISD.ADD && sd_op(dag, pos.node, 0) == neg_op1 {
        okp, pos_c := xl_sh_const(dag, sd_op(dag, pos.node, 1));
        if !okp return false;
        // (APInt addition of the two constants, in NegC's width)
        width = (pos_c + neg_c) & kb_mask(nb);
    } else return false;
    // Now we just need to check that EltSize & Mask == Width & Mask.
    if mask_lo_bits != 0 return (width & kb_mask(cast(u32) mask_lo_bits)) == 0;
    return width == elt_size;
}

// MatchRotatePosNeg
xl_match_rotate_pos_neg :: (c: *Xl_Combiner, shifted: SDValue, pos: SDValue, neg: SDValue, inner_pos: SDValue, inner_neg: SDValue, from_add: bool,
                            has_pos: bool, pos_opc: u32, neg_opc: u32) -> SDValue {
    dag := c.dag;
    vt := sd_vt(dag, shifted);
    if xl_match_rotate_sub(c, inner_pos, inner_neg, cast(u64) mvt_size_in_bits(vt), true, from_add)
        return sd_get_node(dag, ifx has_pos then pos_opc else neg_opc, vt, shifted, ifx has_pos then pos else neg);
    return SD_NULL;
}

// MatchFunnelPosNeg
xl_match_funnel_pos_neg :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, pos: SDValue, neg: SDValue, inner_pos: SDValue, inner_neg: SDValue,
                            from_add: bool, has_pos: bool, pos_opc: u32, neg_opc: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_vt(dag, n0);
    elt_bits := cast(u64) mvt_size_in_bits(vt);
    if xl_match_rotate_sub(c, inner_pos, inner_neg, elt_bits, n0 == n1, from_add)
        return sd_get_node(dag, ifx has_pos then pos_opc else neg_opc, vt, n0, n1, ifx has_pos then pos else neg);
    // Matching the shift+xor cases, we can't easily use the xor'd shift amount so for now just use the PosOpcode case if
    // its legal.
    if pos_opc == ISD.FSHL && (elt_bits & (elt_bits - 1)) == 0 {
        is_xor_of :: (dag: *Sel_Dag, v: SDValue, specific: SDValue, k: u64) -> bool {
            if sd_vopc(dag, v) != ISD.XOR return false;
            for i: 0..1 {
                ok, cv := xl_sh_const(dag, sd_op(dag, v.node, cast(u32) (1 - i)));
                if sd_op(dag, v.node, cast(u32) i) == specific && ok && cv == k return true;
            }
            return false;
        }
        // fold (or/add (shl x0, y), (srl (srl x1, 1), (xor y, 31))) -> (fshl x0, x1, y)
        if sd_vopc(dag, n1) == ISD.SRL && xl_is_one_constant(dag, sd_op(dag, n1.node, 1)) && is_xor_of(dag, inner_neg, inner_pos, elt_bits - 1) &&
           xl_is_operation_legal_or_custom(st, ISD.FSHL, vt)
            return sd_get_node(dag, ISD.FSHL, vt, n0, sd_op(dag, n1.node, 0), pos);
        // fold (or/add (shl (shl x0, 1), (xor y, 31)), (srl x1, y)) -> (fshr x0, x1, y)
        if sd_vopc(dag, n0) == ISD.SHL && xl_is_one_constant(dag, sd_op(dag, n0.node, 1)) && is_xor_of(dag, inner_pos, inner_neg, elt_bits - 1) &&
           xl_is_operation_legal_or_custom(st, ISD.FSHR, vt)
            return sd_get_node(dag, ISD.FSHR, vt, sd_op(dag, n0.node, 0), n1, neg);
        // fold (or/add (shl (add x0, x0), (xor y, 31)), (srl x1, y)) -> (fshr x0, x1, y)
        if sd_vopc(dag, n0) == ISD.ADD && sd_op(dag, n0.node, 0) == sd_op(dag, n0.node, 1) && is_xor_of(dag, inner_pos, inner_neg, elt_bits - 1) &&
           xl_is_operation_legal_or_custom(st, ISD.FSHR, vt)
            return sd_get_node(dag, ISD.FSHR, vt, sd_op(dag, n0.node, 0), n1, neg);
    }
    return SD_NULL;
}

// DAGCombiner::MatchRotate: an 'or' (or 'add') of two operands that is one of the rotate / funnel shift idioms
xl_match_rotate :: (c: *Xl_Combiner, lhs_in: SDValue, rhs_in: SDValue, from_add: bool) -> SDValue {
    dag := c.dag; st := c.st;
    lhs := lhs_in; rhs := rhs_in;
    vt := sd_vt(dag, lhs);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;   // (vectors: not ported)
    // The target must have at least one rotate/funnel flavor. We still try to match rotate by constant pre-legalization.
    has_rotl := xl_cmb_legal_or_custom(c, ISD.ROTL, vt);
    has_rotr := xl_cmb_legal_or_custom(c, ISD.ROTR, vt);
    has_fshl := xl_cmb_legal_or_custom(c, ISD.FSHL, vt);
    has_fshr := xl_cmb_legal_or_custom(c, ISD.FSHR, vt);
    // If the type is going to be promoted and the target has enabled custom lowering for rotate, allow matching rotate
    // by non-constants. (TypePromoteInteger: the scalar integer types narrower than i64 that aren't legal)
    if mvt_is_scalar_integer(vt) && mvt_size_in_bits(vt) < 64 && !xl_is_type_legal(st, vt) {
        has_rotl |= xl_operation_action(st, ISD.ROTL, vt) == LA_CUSTOM;
        has_rotr |= xl_operation_action(st, ISD.ROTR, vt) == LA_CUSTOM;
    }
    if c.legal_operations && !has_rotl && !has_rotr && !has_fshl && !has_fshr return SD_NULL;
    // Check for truncated rotate.
    if sd_vopc(dag, lhs) == ISD.TRUNCATE && sd_vopc(dag, rhs) == ISD.TRUNCATE &&
       sd_vt(dag, sd_op(dag, lhs.node, 0)) == sd_vt(dag, sd_op(dag, rhs.node, 0)) {
        rot := xl_match_rotate(c, sd_op(dag, lhs.node, 0), sd_op(dag, rhs.node, 0), from_add);
        if !sd_is_null(rot) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[lhs.node]; defer dag.cur_order = saved;
            return sd_get_node(dag, ISD.TRUNCATE, vt, rot);
        }
    }
    // Match "(X shl/srl V1) & V2" where V2 may not be present.
    lhs_shift, lhs_mask := xl_match_rotate_half(dag, lhs);
    rhs_shift, rhs_mask := xl_match_rotate_half(dag, rhs);
    // If neither side matched a rotate half, bail
    if sd_is_null(lhs_shift) && sd_is_null(rhs_shift) return SD_NULL;
    // InstCombine may have combined a constant shl, srl, mul, or udiv with one side of the rotate, so try to handle that.
    if !sd_is_null(lhs_shift) {
        nr, m := xl_extract_shift_for_rotate(c, lhs_shift, rhs, rhs_mask);
        rhs_mask = m;
        if !sd_is_null(nr) rhs_shift = nr;
    }
    if !sd_is_null(rhs_shift) {
        nl, m := xl_extract_shift_for_rotate(c, rhs_shift, lhs, lhs_mask);
        lhs_mask = m;
        if !sd_is_null(nl) lhs_shift = nl;
    }
    // If a side is still missing, nothing else we can do.
    if sd_is_null(rhs_shift) || sd_is_null(lhs_shift) return SD_NULL;
    if sd_vopc(dag, lhs_shift) == sd_vopc(dag, rhs_shift) return SD_NULL;   // Shifts must disagree.
    // Canonicalize shl to left side in a shl/srl pair.
    if sd_vopc(dag, rhs_shift) == ISD.SHL {
        t := lhs; lhs = rhs; rhs = t;
        t = lhs_shift; lhs_shift = rhs_shift; rhs_shift = t;
        t = lhs_mask; lhs_mask = rhs_mask; rhs_mask = t;
    }
    // Something has gone wrong - we've lost the shl/srl pair - bail.
    if sd_vopc(dag, lhs_shift) != ISD.SHL || sd_vopc(dag, rhs_shift) != ISD.SRL return SD_NULL;
    elt_size := cast(u64) mvt_size_in_bits(vt);
    lhs_arg := sd_op(dag, lhs_shift.node, 0); lhs_amt := sd_op(dag, lhs_shift.node, 1);
    rhs_arg := sd_op(dag, rhs_shift.node, 0); rhs_amt := sd_op(dag, rhs_shift.node, 1);
    match_rotate_sum :: (dag: *Sel_Dag, l: SDValue, r: SDValue, elt_size: u64) -> bool {
        // (matchBinaryPredicate: both constants of the same type)
        if sd_vt(dag, l) != sd_vt(dag, r) return false;
        okl, lv := xl_sh_const(dag, l);
        okr, rv := xl_sh_const(dag, r);
        if !okl || !okr return false;
        bits := cast(u32) mvt_size_in_bits(sd_vt(dag, l));
        // (LHS + RHS) == EltSizeInBits in the constants' width
        return ((lv + rv) & kb_mask(bits)) == elt_size && elt_size <= kb_mask(bits);
    }
    apply_masks :: (dag: *Sel_Dag, res: SDValue, vt: MVT, lhs_mask: SDValue, rhs_mask: SDValue, lhs_amt: SDValue, rhs_amt: SDValue) -> SDValue {
        // If there is an AND of either shifted operand, apply it to the result.
        if sd_is_null(lhs_mask) && sd_is_null(rhs_mask) return res;
        all_ones := sd_get_all_ones_constant(dag, vt);
        mask := all_ones;
        if !sd_is_null(lhs_mask) {
            rhs_bits := sd_get_node(dag, ISD.SRL, vt, all_ones, rhs_amt);
            mask = sd_get_node(dag, ISD.AND, vt, mask, sd_get_node(dag, ISD.OR, vt, lhs_mask, rhs_bits));
        }
        if !sd_is_null(rhs_mask) {
            lhs_bits := sd_get_node(dag, ISD.SHL, vt, all_ones, lhs_amt);
            mask = sd_get_node(dag, ISD.AND, vt, mask, sd_get_node(dag, ISD.OR, vt, rhs_mask, lhs_bits));
        }
        return sd_get_node(dag, ISD.AND, vt, res, mask);
    }
    is_rotate := lhs_arg == rhs_arg;
    if !is_rotate && !(has_fshl || has_fshr) {
        if xl_is_type_legal(st, vt) && sd_value_has_one_use(dag, lhs) && sd_value_has_one_use(dag, rhs) && match_rotate_sum(dag, lhs_amt, rhs_amt, elt_size) {
            // Look for a disguised rotate by constant. The common shifted operand X may be hidden inside another 'or'.
            match_or :: (dag: *Sel_Dag, or: SDValue, common: SDValue) -> bool, SDValue, SDValue {
                if !sd_value_has_one_use(dag, or) || sd_vopc(dag, or) != ISD.OR return false, SD_NULL, SD_NULL;
                if common == sd_op(dag, or.node, 0) return true, common, sd_op(dag, or.node, 1);
                if common == sd_op(dag, or.node, 1) return true, common, sd_op(dag, or.node, 0);
                return false, SD_NULL, SD_NULL;
            }
            res: SDValue;
            ok1, x1, y1 := match_or(dag, lhs_arg, rhs_arg);
            if ok1 {
                // (shl (X | Y), C1) | (srl X, C2) --> (rotl X, C1) | (shl Y, C1)
                rot_x := sd_get_node(dag, ISD.ROTL, vt, x1, lhs_amt);
                shl_y := sd_get_node(dag, ISD.SHL, vt, y1, lhs_amt);
                res = sd_get_node(dag, ISD.OR, vt, rot_x, shl_y);
            } else {
                ok2, x2, y2 := match_or(dag, rhs_arg, lhs_arg);
                if !ok2 return SD_NULL;
                // (shl X, C1) | (srl (X | Y), C2) --> (rotl X, C1) | (srl Y, C2)
                rot_x := sd_get_node(dag, ISD.ROTL, vt, x2, lhs_amt);
                srl_y := sd_get_node(dag, ISD.SRL, vt, y2, rhs_amt);
                res = sd_get_node(dag, ISD.OR, vt, rot_x, srl_y);
            }
            return apply_masks(dag, res, vt, lhs_mask, rhs_mask, lhs_amt, rhs_amt);
        }
        return SD_NULL;   // Requires funnel shift support.
    }
    // fold (or/add (shl x, C1), (srl x, C2)) -> (rotl x, C1) / (rotr x, C2)
    // fold (or/add (shl x, C1), (srl y, C2)) -> (fshl x, y, C1) / (fshr x, y, C2), iff C1+C2 == EltSizeInBits
    if match_rotate_sum(dag, lhs_amt, rhs_amt, elt_size) {
        res: SDValue;
        if is_rotate && (has_rotl || has_rotr || !(has_fshl || has_fshr)) {
            use_rotl := !c.legal_operations || has_rotl;
            res = sd_get_node(dag, ifx use_rotl then cast(u32) ISD.ROTL else ISD.ROTR, vt, lhs_arg, ifx use_rotl then lhs_amt else rhs_amt);
        } else {
            use_fshl := !c.legal_operations || has_fshl;
            res = sd_get_node(dag, ifx use_fshl then cast(u32) ISD.FSHL else ISD.FSHR, vt, lhs_arg, rhs_arg, ifx use_fshl then lhs_amt else rhs_amt);
        }
        return apply_masks(dag, res, vt, lhs_mask, rhs_mask, lhs_amt, rhs_amt);
    }
    // Even pre-legalization, we can't easily rotate/funnel-shift by a variable shift.
    if !has_rotl && !has_rotr && !has_fshl && !has_fshr return SD_NULL;
    // If there is a mask here, and we have a variable shift, we can't be sure that we're masking out the right stuff.
    if !sd_is_null(lhs_mask) || !sd_is_null(rhs_mask) return SD_NULL;
    // If the shift amount is sign/zext/any-extended just peel it off.
    is_ext_or_trunc :: (o: u32) -> bool { return o == ISD.SIGN_EXTEND || o == ISD.ZERO_EXTEND || o == ISD.ANY_EXTEND || o == ISD.TRUNCATE; }
    lext := lhs_amt; rext := rhs_amt;
    if is_ext_or_trunc(sd_vopc(dag, lhs_amt)) && is_ext_or_trunc(sd_vopc(dag, rhs_amt)) {
        lext = sd_op(dag, lhs_amt.node, 0);
        rext = sd_op(dag, rhs_amt.node, 0);
    }
    if is_rotate && (has_rotl || has_rotr) {
        try_l := xl_match_rotate_pos_neg(c, lhs_arg, lhs_amt, rhs_amt, lext, rext, from_add, has_rotl, ISD.ROTL, ISD.ROTR);
        if !sd_is_null(try_l) return try_l;
        try_r := xl_match_rotate_pos_neg(c, rhs_arg, rhs_amt, lhs_amt, rext, lext, from_add, has_rotr, ISD.ROTR, ISD.ROTL);
        if !sd_is_null(try_r) return try_r;
    }
    try_l := xl_match_funnel_pos_neg(c, lhs_arg, rhs_arg, lhs_amt, rhs_amt, lext, rext, from_add, has_fshl, ISD.FSHL, ISD.FSHR);
    if !sd_is_null(try_l) return try_l;
    try_r := xl_match_funnel_pos_neg(c, lhs_arg, rhs_arg, rhs_amt, lhs_amt, rext, lext, from_add, has_fshr, ISD.FSHR, ISD.FSHL);
    if !sd_is_null(try_r) return try_r;
    return SD_NULL;
}
