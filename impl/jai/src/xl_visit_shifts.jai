// DAGCombiner::visitSHL for scalars, with SelectionDAG::simplifyShift and DAGCombiner::distributeTruncateThroughAnd.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitSHL, distributeTruncateThroughAnd) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (simplifyShift); X86 hooks from llvm/lib/Target/X86/X86ISelLowering.cpp
// (shouldFoldConstantShiftPairToMask; isDesirableToCommuteWithShift is TargetLowering's default).
// Scalars of at most 64 bits; constants are ConstantSDNodes (matchBinaryPredicate of two scalars). Not ported:
// foldBinOpIntoSelect, visitShiftByConstant, the vector and vscale/step_vector folds (marked in place).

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
            ext_c := sd_get_constant(dag, cast(u64) kb_sext_val(cv, ab), vt);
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
    // (visitShiftByConstant: not ported)
    // (fold (shl X, cttz(Y)) -> (mul (Y & -Y), X): CTTZ is legal or custom on X86, so it never applies)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // (the vscale / step_vector folds: not applicable)
    return SD_NULL;
}
