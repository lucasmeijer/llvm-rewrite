// DAGCombiner::visitSHL, visitSRA and visitSRL for scalars, with SelectionDAG::simplifyShift and
// DAGCombiner::distributeTruncateThroughAnd.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitSHL, distributeTruncateThroughAnd) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (simplifyShift); X86 hooks from llvm/lib/Target/X86/X86ISelLowering.cpp
// (shouldFoldConstantShiftPairToMask; isDesirableToCommuteWithShift is TargetLowering's default).
// Also visitSRA, visitShiftByConstant, combineShiftOfShiftedLogic and X86's combineShiftRightArithmetic.
// Scalars of at most 64 bits; constants are ConstantSDNodes (matchBinaryPredicate of two scalars). Not ported:
// foldBinOpIntoSelect, combineShiftToMULH, foldShiftToAvg, the vector and vscale/step_vector folds
// (marked in place).

xl_sh_const :: (dag: *Sel_Dag, v: SDValue) -> bool, u64 {
    if sd_vopc(dag, v) != ISD.Constant || dag.n_aux2[v.node] != 0 return false, 0;
    return true, dag.n_aux[v.node];
}

// SelectionDAG::simplifyShift
xl_simplify_shift :: (dag: *Sel_Dag, x: SDValue, y: SDValue) -> SDValue {
    vt := sd_vt(dag, x);
    // shift undef, Y --> 0 (can always assume that the undef value is 0)
    if sd_is_undef(dag, x) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[x.node]; defer dag.cur_order = saved;
        return sd_get_constant(dag, 0, vt);
    }
    // shift X, undef --> undef (because it may shift by the bitwidth)
    if sd_is_undef(dag, y) return sd_get_undef(dag, vt);
    // shift 0, Y --> 0; shift X, 0 --> X
    if xl_is_null_constant(dag, x) || xl_is_null_constant(dag, y) return x;
    // shift X, C >= bitwidth(X) --> undef
    ok, c := xl_sh_const(dag, y);
    if (ok && c >= cast(u64) mvt_size_in_bits(mvt_scalar_type(vt))) || (sd_vopc(dag, y) == ISD.Constant && dag.n_aux2[y.node] != 0)
        return sd_get_undef(dag, vt);
    // shift i1 X, Y --> X (any non-zero shift amount is undefined).
    if mvt_scalar_type(vt) == .i1 return x;
    return SD_NULL;
}

// DAGCombiner::distributeTruncateThroughAnd: (truncate:TruncVT (and N00, N01C)) -> (and (truncate N00), TruncC)
xl_distribute_truncate_through_and :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    tvt := sd_node_vt(dag, n, 0);
    a := sd_op(dag, n, 0);
    if sd_has_one_use(dag, n) && sd_value_has_one_use(dag, a) && xl_is_type_desirable_for_op(c.st, ISD.AND, tvt) {
        n01 := sd_op(dag, a.node, 1);
        if sd_vopc(dag, n01) == ISD.Constant && !sd_is_opaque(dag, n01.node) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
            t00 := sd_get_node(dag, ISD.TRUNCATE, tvt, sd_op(dag, a.node, 0));
            t01 := sd_get_node(dag, ISD.TRUNCATE, tvt, n01);
            xl_cmb_add(c, t00.node); xl_cmb_add(c, t01.node);
            return sd_get_node(dag, ISD.AND, tvt, t00, t01);
        }
    }
    return SD_NULL;
}

// visitSHL (scalars)
xl_visit_shl :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) return SD_NULL;   // (the vector folds and SimplifyVBinOp: not ported)
    v := xl_simplify_shift(dag, n0, n1);
    if !sd_is_null(v) return v;
    shift_vt := sd_vt(dag, n1);
    bits := cast(s64) mvt_size_in_bits(vt);
    if bits > 64 return SD_NULL;
    // (fold (shl c1, c2) -> c1<<c2 happens in getNode; foldBinOpIntoSelect: not ported)
    // if (shl x, c) is known to be zero, return 0
    if sd_masked_value_is_zero(dag, .{n, 0}, kb_mask(cast(u32) bits)) return sd_get_constant(dag, 0, vt);
    // fold (shl x, (trunc (and y, c))) -> (shl x, (and (trunc y), (trunc c))).
    if sd_vopc(dag, n1) == ISD.TRUNCATE && sd_vopc(dag, sd_op(dag, n1.node, 0)) == ISD.AND {
        nop1 := xl_distribute_truncate_through_and(c, n1.node);
        if !sd_is_null(nop1) return sd_get_node(dag, ISD.SHL, vt, n0, nop1);
    }
    n0o := sd_vopc(dag, n0);
    ok1, c2 := xl_sh_const(dag, n1);
    // fold (shl (shl x, c1), c2) -> 0 or (shl x, (add c1, c2))
    if n0o == ISD.SHL && ok1 {
        ok0, c1 := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        if ok0 {
            // (c1 + c2 with an overflow bit)
            if c1 >= cast(u64) bits || c2 >= cast(u64) bits || c1 + c2 >= cast(u64) bits return sd_get_constant(dag, 0, vt);
            sum := sd_get_node(dag, ISD.ADD, shift_vt, n1, sd_op(dag, n0.node, 1));
            return sd_get_node(dag, ISD.SHL, vt, sd_op(dag, n0.node, 0), sum);
        }
    }
    // fold (shl (ext (shl x, c1)), c2) -> (shl (ext x), (add c1, c2))
    if (n0o == ISD.ZERO_EXTEND || n0o == ISD.ANY_EXTEND || n0o == ISD.SIGN_EXTEND) && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.SHL && ok1 {
        n0op0 := sd_op(dag, n0.node, 0);
        inner_amt := sd_op(dag, n0op0.node, 1);
        inner_bits := cast(u64) mvt_size_in_bits(sd_vt(dag, n0op0));
        okc, c1 := xl_sh_const(dag, inner_amt);
        if okc {
            if c2 >= cast(u64) bits - inner_bits && (c1 + c2 >= cast(u64) bits) return sd_get_constant(dag, 0, vt);
            if c2 >= cast(u64) bits - inner_bits && c1 + c2 < cast(u64) bits {
                ext := sd_get_node(dag, n0o, vt, sd_op(dag, n0op0.node, 0));
                sum := sd_get_zext_or_trunc(dag, inner_amt, shift_vt);
                sum = sd_get_node(dag, ISD.ADD, shift_vt, sum, n1);
                return sd_get_node(dag, ISD.SHL, vt, ext, sum);
            }
        }
    }
    // fold (shl (zext (srl x, C)), C) -> (zext (shl (srl x, C), C))
    if n0o == ISD.ZERO_EXTEND && sd_value_has_one_use(dag, n0) && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.SRL && ok1 {
        n0op0 := sd_op(dag, n0.node, 0);
        okc, c1 := xl_sh_const(dag, sd_op(dag, n0op0.node, 1));
        if okc && c1 < cast(u64) bits && c1 == c2 {
            iavt := sd_vt(dag, sd_op(dag, n0op0.node, 1));
            nshl := sd_get_zext_or_trunc(dag, n1, iavt);
            nshl = sd_get_node(dag, ISD.SHL, sd_vt(dag, n0op0), n0op0, nshl);
            xl_cmb_add(c, nshl.node);
            saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;
            return sd_get_node(dag, ISD.ZERO_EXTEND, vt, nshl);
        }
    }
    if (n0o == ISD.SRL || n0o == ISD.SRA) && ok1 {
        okc, c1 := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        match :: (l: u64, r: u64, bits: s64) -> bool { return l < cast(u64) bits && r < cast(u64) bits && l <= r; }
        if okc {
            // fold (shl (sr[la] exact X,  C1), C2) -> (shl X, (C2-C1)) if C1 <= C2
            // fold (shl (sr[la] exact X,  C1), C2) -> (sr[la] X, (C2-C1)) if C1 >= C2
            if dag.n_flags[n0.node] & SDF_EXACT {
                if match(c1, c2, bits) {
                    n01 := sd_get_zext_or_trunc(dag, sd_op(dag, n0.node, 1), shift_vt);
                    diff := sd_get_node(dag, ISD.SUB, shift_vt, n1, n01);
                    return sd_get_node(dag, ISD.SHL, vt, sd_op(dag, n0.node, 0), diff);
                }
                if match(c2, c1, bits) {
                    n01 := sd_get_zext_or_trunc(dag, sd_op(dag, n0.node, 1), shift_vt);
                    diff := sd_get_node(dag, ISD.SUB, shift_vt, n01, n1);
                    return sd_get_node(dag, n0o, vt, sd_op(dag, n0.node, 0), diff);
                }
            }
            // fold (shl (srl x, c1), c2) -> (and (shl x, (sub c2, c1), MASK) or (and (srl x, (sub c1, c2), MASK)
            // X86 shouldFoldConstantShiftPairToMask: with FastScalarShiftMasks only equal amounts, else always.
            fold_mask := true;
            if xs_has(st, X86FLD_HasFastScalarShiftMasks) fold_mask = sd_op(dag, n0.node, 1) == n1;
            if n0o == ISD.SRL && (sd_op(dag, n0.node, 1) == n1 || sd_value_has_one_use(dag, n0)) && fold_mask {
                if match(c2, c1, bits) {
                    n01 := sd_get_zext_or_trunc(dag, sd_op(dag, n0.node, 1), shift_vt);
                    diff := sd_get_node(dag, ISD.SUB, shift_vt, n01, n1);
                    mask := sd_get_all_ones_constant(dag, vt);
                    mask = sd_get_node(dag, ISD.SHL, vt, mask, n01);
                    mask = sd_get_node(dag, ISD.SRL, vt, mask, diff);
                    sh := sd_get_node(dag, ISD.SRL, vt, sd_op(dag, n0.node, 0), diff);
                    return sd_get_node(dag, ISD.AND, vt, sh, mask);
                }
                if match(c1, c2, bits) {
                    n01 := sd_get_zext_or_trunc(dag, sd_op(dag, n0.node, 1), shift_vt);
                    diff := sd_get_node(dag, ISD.SUB, shift_vt, n1, n01);
                    mask := sd_get_all_ones_constant(dag, vt);
                    mask = sd_get_node(dag, ISD.SHL, vt, mask, n1);
                    sh := sd_get_node(dag, ISD.SHL, vt, sd_op(dag, n0.node, 0), diff);
                    return sd_get_node(dag, ISD.AND, vt, sh, mask);
                }
            }
        }
    }
    // fold (shl (sra x, c1), c1) -> (and x, (shl -1, c1))
    if n0o == ISD.SRA && n1 == sd_op(dag, n0.node, 1) && sd_vopc(dag, n1) == ISD.Constant && !sd_is_opaque(dag, n1.node) {
        all_bits := sd_get_all_ones_constant(dag, vt);
        hi := sd_get_node(dag, ISD.SHL, vt, all_bits, n1);
        return sd_get_node(dag, ISD.AND, vt, sd_op(dag, n0.node, 0), hi);
    }
    // isDesirableToCommuteWithShift (TargetLowering default)
    desirable_commute :: (dag: *Sel_Dag, n0: SDValue) -> bool {
        if !sd_has_one_use(dag, n0.node) return false;
        if sd_vopc(dag, n0) == ISD.SIGN_EXTEND && !sd_has_one_use(dag, sd_op(dag, n0.node, 0).node) return false;
        return true;
    }
    shl_const :: (dag: *Sel_Dag, a: SDValue, sh: SDValue, vt: MVT, bits: s64) -> SDValue {
        // FoldConstantArithmetic(SHL, {a, sh}) for two plain constants
        oka, va := xl_sh_const(dag, a);
        oks, vs := xl_sh_const(dag, sh);
        if !oka || !oks || sd_is_opaque(dag, a.node) || sd_is_opaque(dag, sh.node) || vs >= cast(u64) bits return SD_NULL;
        return sd_get_constant(dag, (va << vs) & kb_mask(cast(u32) bits), vt);
    }
    // fold (shl (add x, c1), c2) -> (add (shl x, c2), c1 << c2)
    // fold (shl (or x, c1), c2) -> (or (shl x, c2), c1 << c2)
    if (n0o == ISD.ADD || n0o == ISD.OR) && desirable_commute(dag, n0) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n1.node];
        shl1 := shl_const(dag, sd_op(dag, n0.node, 1), n1, vt, bits);
        dag.cur_order = saved;
        if !sd_is_null(shl1) {
            dag.cur_order = dag.n_order[n0.node];
            shl0 := sd_get_node(dag, ISD.SHL, vt, sd_op(dag, n0.node, 0), n1);
            dag.cur_order = saved;
            xl_cmb_add(c, shl0.node);
            flags: u32 = 0;
            if n0o == ISD.OR && (dag.n_flags[n0.node] & SDF_DISJOINT) flags |= SDF_DISJOINT;
            return sd_get_node_flags(dag, n0o, vt, .[shl0, shl1], flags);
        }
    }
    // fold (shl (sext (add_nsw x, c1)), c2) -> (add (shl (sext x), c2), c1 << c2)
    if n0o == ISD.SIGN_EXTEND && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.ADD && (dag.n_flags[sd_op(dag, n0.node, 0).node] & SDF_NSW) && desirable_commute(dag, n0) {
        add := sd_op(dag, n0.node, 0);
        okc, cv := xl_sh_const(dag, sd_op(dag, add.node, 1));
        if okc && !sd_is_opaque(dag, sd_op(dag, add.node, 1).node) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;
            ab := cast(u32) mvt_size_in_bits(sd_vt(dag, add));
            ext_c := sd_get_constant(dag, cast,no_check(u64) kb_sext_val(cv, ab), vt);
            shl_c := shl_const(dag, ext_c, n1, vt, bits);
            if !sd_is_null(shl_c) {
                ext_x := sd_get_node(dag, n0o, vt, sd_op(dag, add.node, 0));
                shl_x := sd_get_node(dag, ISD.SHL, vt, ext_x, n1);
                return sd_get_node(dag, ISD.ADD, vt, shl_x, shl_c);
            }
        }
    }
    // fold (shl (mul x, c1), c2) -> (mul x, c1 << c2)
    if n0o == ISD.MUL && sd_has_one_use(dag, n0.node) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n1.node];
        shl := shl_const(dag, sd_op(dag, n0.node, 1), n1, vt, bits);
        dag.cur_order = saved;
        if !sd_is_null(shl) return sd_get_node(dag, ISD.MUL, vt, sd_op(dag, n0.node, 0), shl);
    }
    if ok1 && !sd_is_opaque(dag, n1.node) {
        r := xl_visit_shift_by_constant(c, n);
        if !sd_is_null(r) return r;
    }
    // (fold (shl X, cttz(Y)) -> (mul (Y & -Y), X): CTTZ is legal or custom on X86, so it never applies)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // (the vscale / step_vector folds: not applicable)
    return SD_NULL;
}

// TargetLowering::isDesirableToCommuteWithShift (the default; X86 doesn't override it)
xl_desirable_commute_with_shift :: (dag: *Sel_Dag, n: u32) -> bool {
    lhs := sd_op(dag, n, 0);
    if !sd_has_one_use(dag, lhs.node) return false;
    if sd_vopc(dag, lhs) == ISD.SIGN_EXTEND && !sd_has_one_use(dag, sd_op(dag, lhs.node, 0).node) return false;
    return true;
}

// FoldConstantArithmetic(SHL/SRA/SRL, {a, sh}) for two plain (non-opaque) scalar constants
xl_fold_shift_consts :: (dag: *Sel_Dag, opc: u32, a: SDValue, sh: SDValue, vt: MVT) -> SDValue {
    oka, va := xl_sh_const(dag, a);
    oks, vs := xl_sh_const(dag, sh);
    bits := cast(u32) mvt_size_in_bits(vt);
    if !oka || !oks || sd_is_opaque(dag, a.node) || sd_is_opaque(dag, sh.node) || vs >= cast(u64) bits return SD_NULL;
    r: u64;
    if opc == {
      case ISD.SHL; r = va << vs;
      case ISD.SRL; r = (va & kb_mask(bits)) >> vs;
      case ISD.SRA; r = cast,no_check(u64) (kb_sext_val(va, bits) >> cast(s64) vs);
      case; return SD_NULL;
    }
    return sd_get_constant(dag, r & kb_mask(bits), vt);
}

// combineShiftOfShiftedLogic: shift (logic (shift X, C0), Y), C1 -> logic (shift X, C0+C1), (shift Y, C1)
xl_combine_shift_of_shifted_logic :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    // Match a one-use bitwise logic op.
    logic := sd_op(dag, n, 0);
    if !sd_value_has_one_use(dag, logic) return SD_NULL;
    lopc := sd_vopc(dag, logic);
    if lopc != ISD.AND && lopc != ISD.OR && lopc != ISD.XOR return SD_NULL;
    // Find a matching one-use shift by constant.
    sopc := sd_opc(dag, n);
    c1 := sd_op(dag, n, 1);
    ok1, c1v := xl_sh_const(dag, c1);
    if !ok1 return SD_NULL;
    match_first_shift :: (dag: *Sel_Dag, v: SDValue, sopc: u32, c1: SDValue, c1v: u64) -> bool, SDValue, u64 {
        if sd_vopc(dag, v) != sopc || !sd_value_has_one_use(dag, v) return false, SD_NULL, 0;
        amt := sd_op(dag, v.node, 1);
        ok, c0v := xl_sh_const(dag, amt);
        if !ok return false, SD_NULL, 0;
        // Shift amount types do not have to match their operand type, so check that the constants are the same width.
        aw := cast(s64) mvt_size_in_bits(sd_vt(dag, amt));
        if aw != cast(s64) mvt_size_in_bits(sd_vt(dag, c1)) || aw > 64 return false, SD_NULL, 0;
        // The fold is not valid if the sum of the shift values doesn't fit in the given shift amount type.
        sum := c0v + c1v;
        if sum > kb_mask(cast(u32) aw) || sum < c0v return false, SD_NULL, 0;
        // The fold is not valid if the sum of the shift values exceeds bitwidth.
        if sum >= cast(u64) xl_scalar_value_bits(dag, v) return false, SD_NULL, 0;
        return true, sd_op(dag, v.node, 0), c0v;
    }
    // Logic ops are commutative, so check each operand for a match.
    x, y: SDValue; c0v: u64;
    ok, sx, sc := match_first_shift(dag, sd_op(dag, logic.node, 0), sopc, c1, c1v);
    if ok { x = sx; c0v = sc; y = sd_op(dag, logic.node, 1); }
    else {
        ok, sx, sc = match_first_shift(dag, sd_op(dag, logic.node, 1), sopc, c1, c1v);
        if !ok return SD_NULL;
        x = sx; c0v = sc; y = sd_op(dag, logic.node, 0);
    }
    vt := sd_node_vt(dag, n, 0);
    sum_c := sd_get_constant(dag, c0v + c1v, sd_vt(dag, c1));
    s1 := sd_get_node(dag, sopc, vt, x, sum_c);
    s2 := sd_get_node(dag, sopc, vt, y, c1);
    return sd_get_node_flags(dag, lopc, vt, .[s1, s2], dag.n_flags[logic.node]);
}

// visitShiftByConstant: shift (binop X, C0), C1 -> binop (shift X, C1), (shift C0, C1)
xl_visit_shift_by_constant :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    // Do not turn a 'not' into a regular xor.
    if xl_db_is_bitwise_not(dag, sd_op(dag, n, 0)) return SD_NULL;
    // The inner binop must be one-use, since we want to replace it.
    lhs := sd_op(dag, n, 0);
    if !sd_value_has_one_use(dag, lhs) || !xl_desirable_commute_with_shift(dag, n) return SD_NULL;
    // Fold shift(bitop(shift(x,c1),y), c2) -> bitop(shift(x,c1+c2),shift(y,c2)).
    r := xl_combine_shift_of_shifted_logic(c, n);
    if !sd_is_null(r) return r;
    opc := sd_opc(dag, n);
    lopc := sd_vopc(dag, lhs);
    if lopc == {
      case ISD.OR; #through; case ISD.XOR; #through; case ISD.AND;
      case ISD.ADD; if opc != ISD.SHL return SD_NULL;   // only shl(add) not sr[al](add).
      case; return SD_NULL;
    }
    // FIXME (LLVM): only when the input to the binop is a shift by a constant or is copy/select.
    b := sd_op(dag, lhs.node, 0);
    bo := sd_vopc(dag, b);
    is_shift_by_constant := (bo == ISD.SHL || bo == ISD.SRA || bo == ISD.SRL) && sd_vopc(dag, sd_op(dag, b.node, 1)) == ISD.Constant;
    is_copy_or_select := bo == ISD.CopyFromReg || bo == ISD.SELECT;
    if !is_shift_by_constant && !is_copy_or_select return SD_NULL;
    if is_copy_or_select && sd_has_one_use(dag, n) return SD_NULL;
    // Attempt to fold the constants, shifting the binop RHS by the shift amount.
    vt := sd_node_vt(dag, n, 0);
    new_rhs := xl_fold_shift_consts(dag, opc, sd_op(dag, lhs.node, 1), sd_op(dag, n, 1), vt);
    if sd_is_null(new_rhs) return SD_NULL;
    new_shift := sd_get_node(dag, opc, vt, b, sd_op(dag, n, 1));
    return sd_get_node(dag, lopc, vt, new_shift, new_rhs);
}

// visitSRA (scalars)
xl_visit_sra :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) return SD_NULL;   // (the vector folds and SimplifyVBinOp: not ported)
    v := xl_simplify_shift(dag, n0, n1);
    if !sd_is_null(v) return v;
    bits := cast(s64) mvt_size_in_bits(vt);
    if bits > 64 return SD_NULL;
    // (fold (sra c1, c2) happens in getNode)
    // Arithmetic shifting an all-sign-bit value is a no-op: fold (sra 0, x) -> 0, (sra -1, x) -> -1
    if cast(s64) sd_compute_num_sign_bits(dag, n0) == bits return n0;
    // (foldBinOpIntoSelect: not ported)
    shift_vt := sd_vt(dag, n1);
    n1c, c2 := xl_sh_const(dag, n1);
    n0o := sd_vopc(dag, n0);
    // fold (sra (sra x, c1), c2) -> (sra x, (add c1, c2)), clamping (add c1, c2) to max shift.
    if n0o == ISD.SRA && n1c && sd_vt(dag, sd_op(dag, n0.node, 1)) == shift_vt {   // (matchBinaryPredicate: same types)
        ok, c1 := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        if ok {
            sum := c1 + c2;
            shift_sum := ifx c1 >= cast(u64) bits || c2 >= cast(u64) bits || sum >= cast(u64) bits then cast(u64) (bits - 1) else sum;
            return sd_get_node(dag, ISD.SRA, vt, sd_op(dag, n0.node, 0), sd_get_constant(dag, shift_sum, shift_vt));
        }
    }
    // fold (sra (xor (sra x, c1), -1), c2) -> (xor (sra x, c3), -1)
    if n1c && sd_value_has_one_use(dag, n0) && xl_db_is_bitwise_not(dag, n0) {
        inner := sd_op(dag, n0.node, 0);
        if sd_vopc(dag, inner) == ISD.SRA && sd_value_has_one_use(dag, inner) {
            ok, c1 := xl_sh_const(dag, sd_op(dag, inner.node, 1));
            if ok {
                sum := c1 + c2;
                shift_sum := ifx c1 >= cast(u64) bits || c2 >= cast(u64) bits || sum >= cast(u64) bits then cast(u64) (bits - 1) else sum;
                new_shift := sd_get_node(dag, ISD.SRA, vt, sd_op(dag, inner.node, 0), sd_get_constant(dag, shift_sum, xl_shift_amount_ty(vt)));
                return sd_get_not(dag, new_shift, vt);
            }
        }
    }
    // fold (sra (shl X, m), (sub result_size, n)) -> (sign_extend (trunc (shl X, (sub (sub result_size, n), m))))
    // for result_size - n != m.
    if n0o == ISD.SHL && n1c && c2 < cast(u64) bits {
        ok, m := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        if ok {
            trunc_vt := mvt_get_integer_vt(cast(u32) (cast(u64) bits - c2));
            // Determine the residual right-shift amount.
            shift_amt := cast(s64) c2 - cast(s64) m;
            if shift_amt > 0 && trunc_vt != .INVALID_SIMPLE_VALUE_TYPE &&
               xl_is_operation_legal_or_custom(st, ISD.SIGN_EXTEND, trunc_vt) &&
               xl_is_operation_legal_or_custom(st, ISD.TRUNCATE, vt) && xl_is_truncate_free_vt(vt, trunc_vt) {
                amt := sd_get_constant(dag, cast(u64) shift_amt, xl_shift_amount_ty(vt));
                shift := sd_get_node(dag, ISD.SRL, vt, sd_op(dag, n0.node, 0), amt);
                trunc := sd_get_node(dag, ISD.TRUNCATE, trunc_vt, shift);
                return sd_get_node(dag, ISD.SIGN_EXTEND, sd_node_vt(dag, n, 0), trunc);
            }
        }
    }
    // sra (add (shl X, N1C), AddC), N1C --> sext (add (trunc X to (width - N1C)), AddC')
    // sra (sub AddC, (shl X, N1C)), N1C --> sext (sub AddC1',(trunc X to (width - N1C)))
    if (n0o == ISD.ADD || n0o == ISD.SUB) && n1c && sd_value_has_one_use(dag, n0) && c2 < cast(u64) bits {
        is_add := n0o == ISD.ADD;
        shl := sd_op(dag, n0.node, cast(u32) ifx is_add then 0 else 1);
        if sd_vopc(dag, shl) == ISD.SHL && sd_op(dag, shl.node, 1) == n1 && sd_value_has_one_use(dag, shl) {
            add_c := sd_op(dag, n0.node, cast(u32) ifx is_add then 1 else 0);
            okc, av := xl_sh_const(dag, add_c);
            if okc {
                trunc_vt := mvt_get_integer_vt(cast(u32) (cast(u64) bits - c2));
                if trunc_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_type_legal(st, trunc_vt) && xl_is_truncate_free_vt(vt, trunc_vt) {
                    tb := cast(u32) mvt_size_in_bits(trunc_vt);
                    trunc := sd_get_zext_or_trunc(dag, sd_op(dag, shl.node, 0), trunc_vt);
                    shift_c := sd_get_constant(dag, ((av & kb_mask(cast(u32) bits)) >> c2) & kb_mask(tb), trunc_vt);
                    add: SDValue;
                    if is_add add = sd_get_node(dag, ISD.ADD, trunc_vt, trunc, shift_c);
                    else      add = sd_get_node(dag, ISD.SUB, trunc_vt, shift_c, trunc);
                    return sd_get_sext_or_trunc(dag, add, vt);
                }
            }
        }
    }
    // fold (sra x, (trunc (and y, c))) -> (sra x, (and (trunc y), (trunc c))).
    if sd_vopc(dag, n1) == ISD.TRUNCATE && sd_vopc(dag, sd_op(dag, n1.node, 0)) == ISD.AND {
        nop1 := xl_distribute_truncate_through_and(c, n1.node);
        if !sd_is_null(nop1) return sd_get_node(dag, ISD.SRA, vt, n0, nop1);
    }
    // fold (sra (trunc (sra x, c1)), c2) -> (trunc (sra x, c1 + c2))
    // fold (sra (trunc (srl x, c1)), c2) -> (trunc (sra x, c1 + c2))
    //      if c1 is equal to the number of bits the trunc removes
    if n0o == ISD.TRUNCATE && n1c {
        n0op0 := sd_op(dag, n0.node, 0);
        o := sd_vopc(dag, n0op0);
        if (o == ISD.SRL || o == ISD.SRA) && sd_value_has_one_use(dag, n0op0) && sd_value_has_one_use(dag, sd_op(dag, n0op0.node, 1)) {
            ok, large_shift := xl_sh_const(dag, sd_op(dag, n0op0.node, 1));
            large_vt := sd_vt(dag, n0op0);
            trunc_bits := cast(s64) mvt_size_in_bits(large_vt) - bits;
            if ok && mvt_size_in_bits(large_vt) <= 64 && large_shift == cast(u64) trunc_bits {
                large_shift_vt := xl_shift_amount_ty(large_vt);
                amt := sd_get_zext_or_trunc(dag, n1, large_shift_vt);
                amt = sd_get_node(dag, ISD.ADD, large_shift_vt, amt, sd_get_constant(dag, cast(u64) trunc_bits, large_shift_vt));
                sra := sd_get_node(dag, ISD.SRA, large_vt, sd_op(dag, n0op0.node, 0), amt);
                return sd_get_node(dag, ISD.TRUNCATE, vt, sra);
            }
        }
    }
    // fold (sra (add nsw X, C), D) -> (add nsw (sra X, D), C s>> D) when C has D trailing zeros (so C s>> D is exact).
    if n1c && sd_value_has_one_use(dag, n0) && n0o == ISD.ADD && (dag.n_flags[n0.node] & SDF_NSW) {
        ok, add_val := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        if ok && cast(s64) c2 < xl_db_ctz(add_val & kb_mask(cast(u32) bits), bits) {
            new_sra := sd_get_node_flags(dag, ISD.SRA, vt, .[sd_op(dag, n0.node, 0), n1], dag.n_flags[n]);
            new_c := sd_get_constant(dag, (cast,no_check(u64) (kb_sext_val(add_val, cast(u32) bits) >> cast(s64) c2)) & kb_mask(cast(u32) bits), vt);
            return sd_get_node_flags(dag, ISD.ADD, vt, .[new_sra, new_c], dag.n_flags[n0.node]);
        }
    }
    // Simplify, based on bits shifted out of the LHS.
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // If the sign bit is known to be zero, switch this to a SRL.
    if sd_sign_bit_is_zero(dag, n0) return sd_get_node(dag, ISD.SRL, vt, n0, n1);
    if n1c && !sd_is_opaque(dag, n1.node) {
        r := xl_visit_shift_by_constant(c, n);
        if !sd_is_null(r) return r;
    }
    // (combineShiftToMULH: not ported)
    // Attempt to convert a sra of a load into a narrower sign-extending load. (xl_visit_and.jai)
    r := xl_reduce_load_width(c, n);
    if !sd_is_null(r) return r;
    // (foldShiftToAvg: not ported)
    return SD_NULL;
}

// X86 combineShiftRightArithmetic (scalars; combineShiftToPMULH and the AVX2 VSRAV fold are vector-only)
// fold (SRA (SHL X, ShlConst), SraConst) into (SHL (sext_in_reg X), ShlConst - SraConst), (sext_in_reg X) or
// (SRA (sext_in_reg X), SraConst - ShlConst) when (Size - ShlConst) is 8, 16 or 32.
xl_x86_combine_sra :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) || sd_vopc(dag, n1) != ISD.Constant || sd_vopc(dag, n0) != ISD.SHL || !sd_value_has_one_use(dag, n0) ||
       sd_vopc(dag, sd_op(dag, n0.node, 1)) != ISD.Constant return SD_NULL;
    size := cast(u64) mvt_size_in_bits(vt);
    n00 := sd_op(dag, n0.node, 0); n01 := sd_op(dag, n0.node, 1);
    cvt := sd_vt(dag, n1);
    if cvt != sd_vt(dag, n01) || mvt_size_in_bits(cvt) > 64 || dag.n_aux2[n1.node] != 0 || dag.n_aux2[n01.node] != 0 return SD_NULL;
    shl_c := dag.n_aux[n01.node]; sra_c := dag.n_aux[n1.node];
    if kb_sext_val(sra_c, cast(u32) mvt_size_in_bits(cvt)) < 0 return SD_NULL;
    for svt: MVT.[.i8, .i16, .i32] {
        shift_size := cast(u64) mvt_size_in_bits(svt);
        // Only deal with (Size - ShlConst) being equal to 8, 16 or 32.
        if shift_size >= size || shl_c != size - shift_size continue;
        nn := sd_get_node(dag, ISD.SIGN_EXTEND_INREG, vt, n00, sd_get_value_type(dag, svt));
        if sra_c == shl_c return nn;
        if sra_c < shl_c return sd_get_node(dag, ISD.SHL, vt, nn, sd_get_constant(dag, shl_c - sra_c, cvt));
        return sd_get_node(dag, ISD.SRA, vt, nn, sd_get_constant(dag, sra_c - shl_c, cvt));
    }
    return SD_NULL;
}

// visitSRL (scalars)
xl_visit_srl :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return SD_NULL;   // (the vector folds and SimplifyVBinOp: not ported)
    v := xl_simplify_shift(dag, n0, n1);
    if !sd_is_null(v) return v;
    if mvt_size_in_bits(vt) > 64 return SD_NULL;
    bits := cast(u64) mvt_size_in_bits(vt);
    all := kb_mask(cast(u32) bits);
    shift_vt := sd_vt(dag, n1);
    // (fold (srl c1, c2) happens in getNode; foldBinOpIntoSelect: not ported)
    n1c, c2 := xl_sh_const(dag, n1);
    n0o := sd_vopc(dag, n0);
    // if (srl x, c) is known to be zero, return 0
    if n1c && sd_masked_value_is_zero(dag, .{n, 0}, all) return sd_get_constant(dag, 0, vt);
    // fold (srl (srl x, c1), c2) -> 0 or (srl x, (add c1, c2))
    if n0o == ISD.SRL && n1c && sd_vt(dag, sd_op(dag, n0.node, 1)) == shift_vt {   // (matchBinaryPredicate: same types)
        ok, c1 := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        if ok {
            // (c1 + c2 with an overflow bit)
            if c1 >= bits || c2 >= bits || c1 + c2 >= bits return sd_get_constant(dag, 0, vt);
            sum := sd_get_node(dag, ISD.ADD, shift_vt, n1, sd_op(dag, n0.node, 1));
            return sd_get_node(dag, ISD.SRL, vt, sd_op(dag, n0.node, 0), sum);
        }
    }
    if n1c && n0o == ISD.TRUNCATE && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.SRL {
        inner := sd_op(dag, n0.node, 0);
        amt := sd_op(dag, inner.node, 1);
        ok, c1 := xl_sh_const(dag, amt);
        inner_vt := sd_vt(dag, inner);
        amt_vt := sd_vt(dag, amt);
        inner_size := cast(u64) mvt_size_in_bits(inner_vt);
        if ok && inner_size <= 64 {
            // srl (trunc (srl x, c1)), c2 --> 0 or (trunc (srl x, (add c1, c2)))
            // This is only valid if the OpSizeInBits + c1 = size of inner shift.
            if c1 + bits == inner_size {
                if c1 + c2 >= inner_size return sd_get_constant(dag, 0, vt);
                ns := sd_get_node(dag, ISD.SRL, inner_vt, sd_op(dag, inner.node, 0), sd_get_constant(dag, c1 + c2, amt_vt));
                return sd_get_node(dag, ISD.TRUNCATE, vt, ns);
            }
            // In the more general case, we can clear the high bits after the shift:
            // srl (trunc (srl x, c1)), c2 --> trunc (and (srl x, (c1+c2)), Mask)
            if sd_value_has_one_use(dag, n0) && sd_value_has_one_use(dag, inner) && c1 + c2 < inner_size {
                ns := sd_get_node(dag, ISD.SRL, inner_vt, sd_op(dag, inner.node, 0), sd_get_constant(dag, c1 + c2, amt_vt));
                mask := sd_get_constant(dag, kb_mask(cast(u32) (bits - c2)), inner_vt);
                a := sd_get_node(dag, ISD.AND, inner_vt, ns, mask);
                return sd_get_node(dag, ISD.TRUNCATE, vt, a);
            }
        }
    }
    if n0o == ISD.SHL {
        // fold (srl (shl nuw x, c), c) -> x
        if sd_op(dag, n0.node, 1) == n1 && (dag.n_flags[n0.node] & SDF_NUW) return sd_op(dag, n0.node, 0);
        // fold (srl (shl x, c1), c2) -> (and (shl x, (sub c1, c2), MASK) or (and (srl x, (sub c2, c1), MASK)
        // X86 shouldFoldConstantShiftPairToMask: with FastScalarShiftMasks only equal amounts, else always.
        fold_mask := true;
        if xs_has(st, X86FLD_HasFastScalarShiftMasks) fold_mask = sd_op(dag, n0.node, 1) == n1;
        if (sd_op(dag, n0.node, 1) == n1 || sd_has_one_use(dag, n0.node)) && fold_mask {
            okc, c1 := xl_sh_const(dag, sd_op(dag, n0.node, 1));
            match :: (l: u64, r: u64, bits: u64) -> bool { return l < bits && r < bits && l <= r; }
            if okc && n1c && match(c2, c1, bits) {
                n01 := sd_get_zext_or_trunc(dag, sd_op(dag, n0.node, 1), shift_vt);
                diff := sd_get_node(dag, ISD.SUB, shift_vt, n01, n1);
                mask := sd_get_all_ones_constant(dag, vt);
                mask = sd_get_node(dag, ISD.SRL, vt, mask, n01);
                mask = sd_get_node(dag, ISD.SHL, vt, mask, diff);
                shift := sd_get_node(dag, ISD.SHL, vt, sd_op(dag, n0.node, 0), diff);
                return sd_get_node(dag, ISD.AND, vt, shift, mask);
            }
            if okc && n1c && match(c1, c2, bits) {
                n01 := sd_get_zext_or_trunc(dag, sd_op(dag, n0.node, 1), shift_vt);
                diff := sd_get_node(dag, ISD.SUB, shift_vt, n1, n01);
                mask := sd_get_all_ones_constant(dag, vt);
                mask = sd_get_node(dag, ISD.SRL, vt, mask, n1);
                shift := sd_get_node(dag, ISD.SRL, vt, sd_op(dag, n0.node, 0), diff);
                return sd_get_node(dag, ISD.AND, vt, shift, mask);
            }
        }
    }
    // fold (srl (anyextend x), c) -> (and (anyextend (srl x, c)), mask)
    if n1c && n0o == ISD.ANY_EXTEND {
        small := sd_op(dag, n0.node, 0);
        small_vt := sd_vt(dag, small);
        bit_size := cast(u64) mvt_size_in_bits(small_vt);
        // Shifting in all undef bits?
        if c2 >= bit_size return sd_get_undef(dag, vt);
        if !c.legal_types || xl_is_type_desirable_for_op(st, ISD.SRL, small_vt) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
            small_shift := sd_get_node(dag, ISD.SRL, small_vt, small, sd_get_constant(dag, c2, xl_shift_amount_ty(small_vt)));
            dag.cur_order = saved;
            xl_cmb_add(c, small_shift.node);
            mask := kb_mask(cast(u32) (bits - c2));
            return sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.ANY_EXTEND, vt, small_shift), sd_get_constant(dag, mask, vt));
        }
    }
    // fold (srl (sra X, Y), 31) -> (srl X, 31).  This srl only looks at the sign bit, which is unmodified by sra.
    if n1c && c2 == bits - 1 && n0o == ISD.SRA return sd_get_node(dag, ISD.SRL, vt, sd_op(dag, n0.node, 0), n1);
    // fold (srl (ctlz x), "5") -> x  iff x has one bit set (the low bit), and x has a power of two bitwidth.
    if n1c && n0o == ISD.CTLZ && (bits & (bits - 1)) == 0 && c2 == cast(u64) xl_db_ctz(bits, 64) {
        known := sd_compute_known_bits(dag, sd_op(dag, n0.node, 0));
        // If any of the input bits are KnownOne, then the input couldn't be all zeros, thus the result of the srl will
        // always be zero.
        saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;
        if known.one != 0 return sd_get_constant(dag, 0, vt);
        // If all of the bits input the to ctlz node are known to be zero, then the result of the ctlz is "32" and the
        // result of the shift is one.
        unknown := ~known.zero & all;
        if unknown == 0 return sd_get_constant(dag, 1, vt);
        // Otherwise, check to see if there is exactly one bit input to the ctlz: change the CTLZ/SRL pair to an
        // SRL/XOR pair, which is likely to simplify more.
        if (unknown & (unknown - 1)) == 0 {
            sh := cast(u64) xl_db_ctz(unknown, 64);
            op := sd_op(dag, n0.node, 0);
            if sh != 0 {
                op = sd_get_node(dag, ISD.SRL, vt, op, sd_get_constant(dag, sh, xl_shift_amount_ty(vt)));
                xl_cmb_add(c, op.node);
            }
            dag.cur_order = saved;
            return sd_get_node(dag, ISD.XOR, vt, op, sd_get_constant(dag, 1, vt));
        }
    }
    // fold (srl x, (trunc (and y, c))) -> (srl x, (and (trunc y), (trunc c))).
    if sd_vopc(dag, n1) == ISD.TRUNCATE && sd_vopc(dag, sd_op(dag, n1.node, 0)) == ISD.AND {
        nop1 := xl_distribute_truncate_through_and(c, n1.node);
        if !sd_is_null(nop1) return sd_get_node(dag, ISD.SRL, vt, n0, nop1);
    }
    // fold (srl (logic_op x, (shl (zext y), c1)), c1) -> (logic_op (srl x, c1), (zext y)), c1 <= leadingzeros(zext(y))
    if sd_value_has_one_use(dag, n0) && (n0o == ISD.AND || n0o == ISD.OR || n0o == ISD.XOR) {
        for k: 0..1 {
            x := sd_op(dag, n0.node, cast(u32) k); sh := sd_op(dag, n0.node, cast(u32) (1 - k));
            if sd_vopc(dag, sh) != ISD.SHL || !sd_value_has_one_use(dag, sh) || sd_op(dag, sh.node, 1) != n1 continue;
            zext_y := sd_op(dag, sh.node, 0);
            if sd_vopc(dag, zext_y) != ISD.ZERO_EXTEND continue;
            nlz := xl_scalar_value_bits(dag, zext_y) - xl_scalar_value_bits(dag, sd_op(dag, zext_y.node, 0));
            if n1c && c2 <= cast(u64) nlz {
                saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;
                return sd_get_node(dag, n0o, vt, sd_get_node(dag, ISD.SRL, vt, x, n1), zext_y);
            }
            break;   // (sd_match binds the first commuted form whose structure matches)
        }
    }
    // fold (srl (bitcast (build_vector e1, ..., eN)), (N-1) * eltsize) -> (zext eN)
    if n1c && mvt_is_scalar_integer(vt) {
        bv := xl_peek_through_bitcasts(dag, n0);
        if sd_vopc(dag, bv) == ISD.BUILD_VECTOR {
            bvvt := sd_vt(dag, bv);
            elt_bits := cast(u64) mvt_size_in_bits(mvt_scalar_type(bvvt));
            ne := cast(u64) mvt_vector_num_elements(bvvt);
            if c2 == (ne - 1) * elt_bits {
                last := sd_op(dag, bv.node, cast(u32) (ne - 1));
                lvt := sd_vt(dag, last);
                if mvt_is_floating_point(lvt) last = sd_get_bitcast(dag, mvt_get_integer_vt(cast(u32) mvt_size_in_bits(lvt)), last);
                ext := sd_get_zext_or_trunc(dag, last, vt);
                return sd_get_node(dag, ISD.AND, vt, ext, sd_get_constant(dag, kb_mask(cast(u32) elt_bits), vt));
            }
        }
    }
    // fold (srl (add nuw X, C), D) -> (add nuw (srl X, D), C u>> D) when C has D trailing zeros (so C >> D is exact).
    if n1c && sd_value_has_one_use(dag, n0) && n0o == ISD.ADD && (dag.n_flags[n0.node] & SDF_NUW) {
        ok, add_val := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        if ok && cast(s64) c2 < xl_db_ctz(add_val & all, cast(s64) bits) {
            new_srl := sd_get_node_flags(dag, ISD.SRL, vt, .[sd_op(dag, n0.node, 0), n1], dag.n_flags[n]);
            new_c := sd_get_constant(dag, (add_val & all) >> c2, vt);
            return sd_get_node_flags(dag, ISD.ADD, vt, .[new_srl, new_c], dag.n_flags[n0.node]);
        }
    }
    // fold operands of srl based on knowledge that the low bits are not demanded.
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    if n1c && !sd_is_opaque(dag, n1.node) {
        r := xl_visit_shift_by_constant(c, n);
        if !sd_is_null(r) return r;
    }
    // Attempt to convert a srl of a load into a narrower zero-extending load. (xl_visit_and.jai)
    rl := xl_reduce_load_width(c, n);
    if !sd_is_null(rl) return rl;
    // When the SRL's source was simplified into an AND, revisit a BRCOND / logic user (LLVM's workaround for not
    // processing the DAG in topological order).
    if sd_has_one_use(dag, n) {
        users := sd_users(dag, n);
        user := users[0];
        // Look pass the truncate.
        if user != SD_NULL_NODE && sd_opc(dag, user) == ISD.TRUNCATE && sd_has_one_use(dag, user) user = sd_users(dag, user)[0];
        if user != SD_NULL_NODE {
            uo := sd_opc(dag, user);
            if uo == ISD.BRCOND || uo == ISD.AND || uo == ISD.OR || uo == ISD.XOR xl_cmb_add(c, user);
        }
    }
    // (combineShiftToMULH, foldShiftToAvg and the CLMUL folds: not ported)
    return SD_NULL;
}
