// DAGCombiner's operation promotion, tried by combine() when neither the generic visit nor the target combine
// changed a node: on x86, i16 add/sub/mul/and/or/xor/shifts/extends (and i8 multiplies by a constant) are done
// in i32 and truncated back (shorter encodings, no partial-register writes).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (PromoteOperand, SExtPromoteOperand,
// ZExtPromoteOperand, ReplaceLoadWithPromotedLoad, PromoteIntBinOp, PromoteIntShiftOp, PromoteExtend, PromoteLoad)
// and llvm/lib/Target/X86/X86ISelLowering.cpp (isTypeDesirableForOp, IsDesirableToPromoteOp).

// X86TargetLowering::isTypeDesirableForOp (scalar part; promotion only looks at scalar integers)
xl_x86_is_type_desirable_for_op :: (st: *X86_Lowering, opc: u32, vt: MVT) -> bool {
    if !xl_is_type_legal(st, vt) return false;
    // (There are no vXi8 shifts: vectors never reach here.)
    // 8-bit multiply/shl is probably not cheaper than 32-bit multiply/shl.
    if (opc == ISD.MUL || opc == ISD.SHL) && vt == .i8 return false;
    // i16 instruction encodings are longer and some i16 instructions are slow, so those are not desirable.
    if vt == .i16 {
        if opc == {
            case ISD.LOAD; #through;
            case ISD.SIGN_EXTEND; #through;
            case ISD.ZERO_EXTEND; #through;
            case ISD.ANY_EXTEND; #through;
            case ISD.MUL;
                return false;
            case ISD.SHL; #through;
            case ISD.SRA; #through;
            case ISD.SRL; #through;
            case ISD.SUB; #through;
            case ISD.ADD; #through;
            case ISD.AND; #through;
            case ISD.OR; #through;
            case ISD.XOR;
                // NDD instructions never have the partial register write issue.
                return xs_has(st, X86FLD_HasNDD);
        }
    }
    // Any legal type not explicitly accounted for above here is desirable.
    return true;
}

// ISD::isNormalStore
xl_is_normal_store :: (dag: *Sel_Dag, n: u32) -> bool {
    return dag.n_opc[n] == ISD.STORE && !sd_is_trunc_store(dag, n) && sd_indexed_mode(dag, n) == ISD.UNINDEXED;
}

// X86TargetLowering::IsDesirableToPromoteOp: true (PVT = i32) if `op` should be promoted
xl_x86_is_desirable_to_promote_op :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> bool {
    vt := sd_vt(dag, op);
    opc := sd_vopc(dag, op);
    is_8bit_mul_by_constant := vt == .i8 && opc == ISD.MUL && xl_is_constant_node(dag, sd_op(dag, op.node, 1));
    // i16 is legal, but undesirable since i16 instruction encodings are longer and some i16 instructions are slow.
    // 8-bit multiply-by-constant can usually be expanded to something cheaper using LEA and/or other ALU ops.
    if vt != .i16 && !is_8bit_mul_by_constant return false;

    sole_user :: (dag: *Sel_Dag, v: SDValue) -> u32 {
        for sd_users(dag, v.node) return it;
        return SD_NULL_NODE;
    }
    is_foldable_rmw :: (dag: *Sel_Dag, load: SDValue, op: SDValue) -> bool {
        if !sd_value_has_one_use(dag, op) return false;
        user := sole_user(dag, op);
        if user == SD_NULL_NODE || !xl_is_normal_store(dag, user) return false;
        return sd_op(dag, load.node, 1) == sd_op(dag, user, 2);   // Ld->getBasePtr() == St->getBasePtr()
    }
    is_foldable_atomic_rmw :: (dag: *Sel_Dag, load: SDValue, op: SDValue) -> bool {
        if !sd_value_has_one_use(dag, load) || sd_vopc(dag, load) != ISD.ATOMIC_LOAD return false;
        if !sd_value_has_one_use(dag, op) return false;
        user := sole_user(dag, op);
        if user == SD_NULL_NODE || dag.n_opc[user] != ISD.ATOMIC_STORE return false;
        // AtomicSDNode::getBasePtr: operand 2 of ATOMIC_STORE, operand 1 otherwise
        return sd_op(dag, load.node, 1) == sd_op(dag, user, 2);
    }

    commute := false;
    if opc == {
        case ISD.SIGN_EXTEND; #through;
        case ISD.ZERO_EXTEND; #through;
        case ISD.ANY_EXTEND;
        case ISD.SHL; #through;
        case ISD.SRA; #through;
        case ISD.SRL;
            n0 := sd_op(dag, op.node, 0);
            // Look out for (store (shl (load), x)).
            if xl_may_fold_load(dag, n0) && is_foldable_rmw(dag, n0, op) return false;
        case ISD.MUL; #through;   // (no ZU: the imulzu exception never applies)
        case ISD.ADD; #through;
        case ISD.AND; #through;
        case ISD.OR; #through;
        case ISD.XOR; #through;
        case ISD.SUB;
            commute = opc != ISD.SUB;
            n0 := sd_op(dag, op.node, 0);
            n1 := sd_op(dag, op.node, 1);
            // Avoid disabling potential load folding opportunities.
            if xl_may_fold_load(dag, n1) && (!commute || !xl_is_constant_node(dag, n0) || (opc != ISD.MUL && is_foldable_rmw(dag, n1, op)))
                return false;
            if xl_may_fold_load(dag, n0) && ((commute && !xl_is_constant_node(dag, n1)) || (opc != ISD.MUL && is_foldable_rmw(dag, n0, op)))
                return false;
            if is_foldable_atomic_rmw(dag, n0, op) || (commute && is_foldable_atomic_rmw(dag, n1, op)) return false;
        case;
            return false;
    }
    return true;
}

// ISD::isUNINDEXEDLoad
xl_is_unindexed_load :: (dag: *Sel_Dag, n: u32) -> bool {
    return dag.n_opc[n] == ISD.LOAD && sd_indexed_mode(dag, n) == ISD.UNINDEXED;
}

// SDNode::isPredecessorOf: `a` is a (transitive) operand of `b`
xl_is_predecessor_of :: (dag: *Sel_Dag, a: u32, b: u32) -> bool {
    visited: Table(u32, bool); visited.allocator = temp;
    stack: [..] u32; stack.allocator = temp;
    array_add(*stack, b);
    while stack.count {
        n := pop(*stack);
        for i: 0..cast(s64) sd_nops(dag, n) - 1 {
            o := sd_op(dag, n, cast(u32) i).node;
            if o == a return true;
            if table_find_pointer(*visited, o) continue;
            table_set(*visited, o, true);
            array_add(*stack, o);
        }
    }
    return false;
}

// ReplaceLoadWithPromotedLoad
xl_replace_load_with_promoted_load :: (c: *Xl_Combiner, load: u32, ext_load: u32) {
    dag := c.dag;
    saved := dag.cur_order; dag.cur_order = dag.n_order[load]; defer dag.cur_order = saved;   // SDLoc(Load)
    vt := sd_node_vt(dag, load, 0);
    trunc := sd_get_node(dag, ISD.TRUNCATE, vt, .{ext_load, 0});
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, .{load, 0}, trunc);
    sd_replace_all_uses_with(dag, .{load, 1}, .{ext_load, 1});
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    xl_cmb_add(c, trunc.node);
    if dag.n_opc[load] != ISD.DELETED_NODE xl_cmb_delete_unused(c, load);
}

// PromoteOperand: (the promoted operand, Replace)
xl_promote_operand :: (c: *Xl_Combiner, op: SDValue, pvt: MVT) -> SDValue, bool {
    dag := c.dag;
    saved := dag.cur_order; dag.cur_order = dag.n_order[op.node]; defer dag.cur_order = saved;   // SDLoc(Op)
    if xl_is_unindexed_load(dag, op.node) {
        ld := op.node;
        mem_vt := dag.n_mem_vt[ld];
        ext := sd_load_ext_type(dag, ld);
        if ext == ISD.NON_EXTLOAD ext = ISD.EXTLOAD;
        return sd_get_ext_load(dag, ext, pvt, sd_op(dag, ld, 0), sd_op(dag, ld, 1), mem_vt, dag.n_mmo[ld]), true;
    }
    opc := sd_vopc(dag, op);
    if opc == {
        case ISD.AssertSext;
            op0 := xl_sext_promote_operand(c, sd_op(dag, op.node, 0), pvt);
            if !sd_is_null(op0) return sd_get_node(dag, ISD.AssertSext, pvt, op0, sd_op(dag, op.node, 1)), false;
        case ISD.AssertZext;
            op0 := xl_zext_promote_operand(c, sd_op(dag, op.node, 0), pvt);
            if !sd_is_null(op0) return sd_get_node(dag, ISD.AssertZext, pvt, op0, sd_op(dag, op.node, 1)), false;
        case ISD.Constant;
            ext_opc: u32 = ISD.ZERO_EXTEND; if mvt_size_in_bits(sd_vt(dag, op)) % 8 == 0 ext_opc = ISD.SIGN_EXTEND;   // isByteSized
            return sd_get_node(dag, ext_opc, pvt, op), false;
    }
    if !xl_is_operation_legal(c.st, ISD.ANY_EXTEND, pvt) return SD_NULL, false;
    return sd_get_node(dag, ISD.ANY_EXTEND, pvt, op), false;
}

// SExtPromoteOperand
xl_sext_promote_operand :: (c: *Xl_Combiner, op: SDValue, pvt: MVT) -> SDValue {
    dag := c.dag;
    if !xl_is_operation_legal(c.st, ISD.SIGN_EXTEND_INREG, pvt) return SD_NULL;
    old_vt := sd_vt(dag, op);
    order := dag.n_order[op.node];   // SDLoc(Op)
    new_op, replace := xl_promote_operand(c, op, pvt);
    if sd_is_null(new_op) return SD_NULL;
    xl_cmb_add(c, new_op.node);
    if replace xl_replace_load_with_promoted_load(c, op.node, new_op.node);
    saved := dag.cur_order; dag.cur_order = order; defer dag.cur_order = saved;
    return sd_get_node(dag, ISD.SIGN_EXTEND_INREG, sd_vt(dag, new_op), new_op, sd_get_value_type(dag, old_vt));
}

// ZExtPromoteOperand
xl_zext_promote_operand :: (c: *Xl_Combiner, op: SDValue, pvt: MVT) -> SDValue {
    dag := c.dag;
    old_vt := sd_vt(dag, op);
    order := dag.n_order[op.node];   // SDLoc(Op)
    new_op, replace := xl_promote_operand(c, op, pvt);
    if sd_is_null(new_op) return SD_NULL;
    xl_cmb_add(c, new_op.node);
    if replace xl_replace_load_with_promoted_load(c, op.node, new_op.node);
    saved := dag.cur_order; dag.cur_order = order; defer dag.cur_order = saved;
    return xl_get_zero_extend_in_reg(dag, new_op, old_vt);
}

// PromoteIntBinOp
xl_promote_int_bin_op :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if !c.legal_operations return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return SD_NULL;
    // If operation type is 'undesirable', e.g. i16 on x86, consider promoting it.
    opc := dag.n_opc[n];
    if xl_x86_is_type_desirable_for_op(c.st, opc, vt) return SD_NULL;
    // Consult target whether it is a good idea to promote this operation and what's the right type to promote it to.
    if !xl_x86_is_desirable_to_promote_op(dag, c.st, .{n, 0}) return SD_NULL;
    pvt := MVT.i32;
    n0 := sd_op(dag, n, 0);
    nn0, replace0 := xl_promote_operand(c, n0, pvt);
    n1 := sd_op(dag, n, 1);
    nn1, replace1 := xl_promote_operand(c, n1, pvt);
    // (the operands of an i16 binop are always promotable on x86: ANY_EXTEND to i32 is legal)
    if sd_is_null(nn0) || sd_is_null(nn1) xl_fatal("unsupported: PromoteIntBinOp operand that cannot be promoted");
    rv := sd_get_node(dag, ISD.TRUNCATE, vt, sd_get_node(dag, opc, pvt, nn0, nn1));
    // We are always replacing N0/N1's use in N and only need additional replacements if there are additional uses.
    // (Uses of the *nodes*, not values: a load's chain counts.)
    replace0 = replace0 && !sd_has_one_use(dag, n0.node);
    replace1 = replace1 && n0 != n1 && !sd_has_one_use(dag, n1.node);
    // Combine Op here so it is preserved past replacements.
    xl_cmb_combine_to1(c, n, rv);
    // If operands have a use ordering, make sure we deal with predecessor first.
    if replace0 && replace1 && xl_is_predecessor_of(dag, n0.node, n1.node) {
        n0, n1 = n1, n0;
        nn0, nn1 = nn1, nn0;
    }
    if replace0 {
        xl_cmb_add(c, nn0.node);
        xl_replace_load_with_promoted_load(c, n0.node, nn0.node);
    }
    if replace1 {
        xl_cmb_add(c, nn1.node);
        xl_replace_load_with_promoted_load(c, n1.node, nn1.node);
    }
    return .{n, 0};
}

// PromoteIntShiftOp
xl_promote_int_shift_op :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if !c.legal_operations return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return SD_NULL;
    opc := dag.n_opc[n];
    if xl_x86_is_type_desirable_for_op(c.st, opc, vt) return SD_NULL;
    if !xl_x86_is_desirable_to_promote_op(dag, c.st, .{n, 0}) return SD_NULL;
    pvt := MVT.i32;
    trunc_flags: u32 = 0;
    replace := false;
    op0 := sd_op(dag, n, 0);
    n0: SDValue;
    if opc == ISD.SRA {
        n0 = xl_sext_promote_operand(c, op0, pvt);
    } else if opc == ISD.SRL {
        n0 = xl_zext_promote_operand(c, op0, pvt);
    } else {
        if dag.n_flags[n] & SDF_NUW {
            n0 = xl_zext_promote_operand(c, op0, pvt);
            trunc_flags = SDF_NUW;
        } else if dag.n_flags[n] & SDF_NSW {
            n0 = xl_sext_promote_operand(c, op0, pvt);
            trunc_flags = SDF_NSW;
        } else {
            n0, replace = xl_promote_operand(c, op0, pvt);
        }
    }
    if sd_is_null(n0) return SD_NULL;
    n1 := sd_op(dag, n, 1);
    rv := sd_get_node_flags(dag, ISD.TRUNCATE, vt, .[sd_get_node(dag, opc, pvt, n0, n1)], trunc_flags);
    if replace xl_replace_load_with_promoted_load(c, op0.node, n0.node);
    // Deal with Op being deleted.
    if dag.n_opc[n] != ISD.DELETED_NODE return rv;
    return SD_NULL;
}

// PromoteExtend
xl_promote_extend :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if !c.legal_operations return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return SD_NULL;
    opc := dag.n_opc[n];
    if xl_x86_is_type_desirable_for_op(c.st, opc, vt) return SD_NULL;
    if !xl_x86_is_desirable_to_promote_op(dag, c.st, .{n, 0}) return SD_NULL;
    // fold (aext (aext x)) -> (aext x), (aext (zext x)) -> (zext x), (aext (sext x)) -> (sext x)
    return sd_get_node(dag, opc, vt, sd_op(dag, n, 0));
}

// PromoteLoad (IsDesirableToPromoteOp never accepts a LOAD on x86, so this only ever returns false there; kept so
// the combine() sequence reads like LLVM's)
xl_promote_load :: (c: *Xl_Combiner, n: u32) -> bool {
    dag := c.dag;
    if !c.legal_operations return false;
    if !xl_is_unindexed_load(dag, n) return false;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) return false;
    if xl_x86_is_type_desirable_for_op(c.st, ISD.LOAD, vt) return false;
    if !xl_x86_is_desirable_to_promote_op(dag, c.st, .{n, 0}) return false;
    xl_fatal("unsupported: PromoteLoad (X86 never promotes a LOAD)");
    return false;
}

// combine(): "If nothing happened still, try promoting the operation."
xl_promote_op :: (c: *Xl_Combiner, n: u32) -> SDValue {
    if c.dag.n_opc[n] == {
        case ISD.ADD; #through;
        case ISD.SUB; #through;
        case ISD.MUL; #through;
        case ISD.AND; #through;
        case ISD.OR; #through;
        case ISD.XOR;
            return xl_promote_int_bin_op(c, n);
        case ISD.SHL; #through;
        case ISD.SRA; #through;
        case ISD.SRL;
            return xl_promote_int_shift_op(c, n);
        case ISD.SIGN_EXTEND; #through;
        case ISD.ZERO_EXTEND; #through;
        case ISD.ANY_EXTEND;
            return xl_promote_extend(c, n);
        case ISD.LOAD;
            if xl_promote_load(c, n) return .{n, 0};
    }
    return SD_NULL;
}
