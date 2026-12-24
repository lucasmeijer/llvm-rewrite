// DAGCombiner::visitSIGN_EXTEND, visitZERO_EXTEND and visitANY_EXTEND for scalars, visitEXTEND_VECTOR_INREG (with
// foldExtendVectorInregToExtendOfSubvector), with tryToFoldExtendOfConstant,
// tryToFoldExtOfLoad, tryToFoldExtOfExtload, ExtendUsesToFormExtLoad, ExtendSetCCUses, CombineZExtLogicopShiftLoad,
// tryToFoldExtendSelectLoad, isTruncateOf, foldExtendedSignBitTest, foldSextSetcc, widenCtPop, SimplifySelectCC and
// foldSelectCCToShiftAnd.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp; X86 hooks from llvm/lib/Target/X86/X86ISelLowering.cpp
// (convertSelectOfConstantsToMath, isZExtFree / isTruncateFree; shouldAvoidTransformToShift, isSExtCheaperThanZExt and
// shouldFoldSelectWithSingleBitTest are TargetLowering's defaults). Not ported (marked in place): the vector folds
// (SimplifyVCastOp, the *_EXTEND_VECTOR_INREG (and x, c) / vector setcc forms, CombineExtLoad, matchVSelectOpSizesWithSetCC),
// masked and atomic loads, widenAbs, and in SimplifySelectCC the FP-to-sat
// combines and foldSelectToABD. No debug values exist in our DAG, so the dbg_value salvaging has no counterpart.

// DAG.ReplaceAllUsesOfValueWith with the combiner's WorklistRemover
xl_ext_rauw :: (c: *Xl_Combiner, from: SDValue, to: SDValue) {
    dag := c.dag;
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, from, to);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
}

xl_ext_is_normal_unindexed_load :: (dag: *Sel_Dag, v: SDValue) -> bool {
    return sd_vopc(dag, v) == ISD.LOAD && v.res == 0 && sd_load_ext_type(dag, v.node) == ISD.NON_EXTLOAD &&
           sd_indexed_mode(dag, v.node) == ISD.UNINDEXED;
}

// tryToFoldExtendOfConstant (scalars: constants and selects of constants)
xl_try_to_fold_extend_of_constant :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    // fold (sext c1) -> c1, (zext c1) -> c1, (aext c1) -> c1
    if sd_vopc(dag, n0) == ISD.Constant return sd_get_node(dag, opc, vt, n0);
    // fold ([sza]ext (select cond, c1, c2)) -> (select cond, [sz]ext c1, [sz]ext c2)
    if sd_vopc(dag, n0) == ISD.SELECT {
        op1 := sd_op(dag, n0.node, 1); op2 := sd_op(dag, n0.node, 2);
        if sd_vopc(dag, op1) == ISD.Constant && sd_vopc(dag, op2) == ISD.Constant &&
           (opc != ISD.ZERO_EXTEND || !xl_is_zext_free_vt(sd_vt(dag, n0), vt)) {
            // For any_extend, choose sign extension of the constants to allow a possible further transform to
            // sign_extend_inreg.
            fold_opc := ifx opc == ISD.ANY_EXTEND then cast(u32) ISD.SIGN_EXTEND else opc;
            return xl_get_select(dag, vt, sd_op(dag, n0.node, 0), sd_get_node(dag, fold_opc, vt, op1), sd_get_node(dag, fold_opc, vt, op2));
        }
    }
    // fold ([sza]ext (build_vector AllConstants)) -> (build_vector AllConstants) (also the *_EXTEND_VECTOR_INREG forms)
    svt := mvt_scalar_type(vt);
    if !mvt_is_vector(vt) || (c.legal_types && !xl_is_type_legal(c.st, svt)) || sd_vopc(dag, n0) != ISD.BUILD_VECTOR return SD_NULL;
    for i: 0..cast(s64) sd_nops(dag, n0.node) - 1 {   // isBuildVectorOfConstantSDNodes
        e := sd_op(dag, n0.node, cast(u32) i);
        if !sd_is_undef(dag, e) && sd_vopc(dag, e) != ISD.Constant return SD_NULL;
    }
    vt_bits := cast(s64) mvt_size_in_bits(svt);
    evt_bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, n0)));
    if vt_bits > 64 return SD_NULL;
    is_any := opc == ISD.ANY_EXTEND || opc == ISD.ANY_EXTEND_VECTOR_INREG;
    is_sext := opc == ISD.SIGN_EXTEND || opc == ISD.SIGN_EXTEND_VECTOR_INREG;
    num_elts := mvt_vector_num_elements(vt);
    elts := NewArray(num_elts, SDValue,, allocator = temp);
    for i: 0..num_elts - 1 {
        e := sd_op(dag, n0.node, cast(u32) i);
        if sd_is_undef(dag, e) { elts[i] = ifx is_any then sd_get_undef(dag, svt) else sd_get_constant(dag, 0, svt); continue; }
        saved := dag.cur_order; dag.cur_order = dag.n_order[e.node];   // SDLoc(Op)
        v := dag.n_aux[e.node] & xl_db_mask(evt_bits);   // (zextOrTrunc to the element width)
        if is_sext && evt_bits < 64 && (v >> cast(u64) (evt_bits - 1)) & 1 v |= ~xl_db_mask(evt_bits);
        elts[i] = sd_get_constant(dag, v & xl_db_mask(vt_bits), svt);
        dag.cur_order = saved;
    }
    return sd_get_build_vector(dag, vt, elts);
}

// DAGCombiner::visitEXTEND_VECTOR_INREG (with foldExtendVectorInregToExtendOfSubvector)
xl_visit_extend_vector_inreg :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    opc := dag.n_opc[n];
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    // aext_vector_inreg(undef) = undef because the top bits are undefined; {s/z}ext_vector_inreg(undef) = 0.
    if sd_is_undef(dag, n0) return ifx opc == ISD.ANY_EXTEND_VECTOR_INREG then sd_get_undef(dag, vt) else sd_get_constant(dag, 0, vt);
    r := xl_try_to_fold_extend_of_constant(c, n);
    if !sd_is_null(r) return r;
    ne := mvt_vector_num_elements(vt);
    if ne <= 64 && xl_cmb_simplify_demanded_vector_elts(c, .{n, 0}, xl_db_mask(ne), false) return .{n, 0};
    // foldExtendVectorInregToExtendOfSubvector: an extend of operand 0 of a one-use CONCAT_VECTORS that is exactly
    // the extended elements
    ext_opc: u32 = ifx opc == ISD.ANY_EXTEND_VECTOR_INREG then cast(u32) ISD.ANY_EXTEND
                   else ifx opc == ISD.SIGN_EXTEND_VECTOR_INREG then cast(u32) ISD.SIGN_EXTEND else ISD.ZERO_EXTEND;
    if !sd_value_has_one_use(dag, n0) || sd_vopc(dag, n0) != ISD.CONCAT_VECTORS return SD_NULL;
    src := sd_op(dag, n0.node, 0);
    src_vt := mvt_get_vector_vt(mvt_vector_element_type(sd_vt(dag, n0)), ne);
    if sd_vt(dag, src) != src_vt return SD_NULL;
    if c.legal_operations && !xl_is_operation_legal(st, ext_opc, vt) return SD_NULL;
    return sd_get_node(dag, ext_opc, vt, src);
}

// ExtendUsesToFormExtLoad: can the other users of N0 take the extended load? Collects the SETCCs to extend.
xl_extend_uses_to_form_ext_load :: (c: *Xl_Combiner, vt: MVT, n: u32, n0: SDValue, ext_opc: u32, ext_nodes: *[..] u32) -> bool {
    dag := c.dag;
    has_copy_to_reg_uses := false;
    is_trunc_free := xl_is_truncate_free_vt(vt, sd_vt(dag, n0));
    u := dag.n_first_use[n0.node];
    while u != SD_NULL_NODE {
        use := dag.uses[u];
        u = use.next;
        user := use.user;
        if user == n || user == SD_NULL_NODE continue;
        if use.res != n0.res continue;
        // FIXME (LLVM): Only extend SETCC N, N and SETCC N, c for now.
        if ext_opc != ISD.ANY_EXTEND && sd_opc(dag, user) == ISD.SETCC {
            cc := sd_cond_code(dag, sd_op(dag, user, 2));
            // Sign bits will be lost after a zext.
            if ext_opc == ISD.ZERO_EXTEND && sd_cc_is_signed(cc) return false;
            add := false;
            for i: 0..1 {
                use_op := sd_op(dag, user, cast(u32) i);
                if use_op == n0 continue;
                if sd_vopc(dag, use_op) != ISD.Constant return false;
                add = true;
            }
            if add && !array_find(ext_nodes.*, user) array_add(ext_nodes, user);
            continue;
        }
        // If truncates aren't free and there are users we can't extend, it isn't worthwhile.
        if !is_trunc_free return false;
        // Remember if this value is live-out.
        if sd_opc(dag, user) == ISD.CopyToReg has_copy_to_reg_uses = true;
    }
    if has_copy_to_reg_uses {
        both_live_out := false;
        un := dag.n_first_use[n];
        while un != SD_NULL_NODE {
            if dag.uses[un].res == 0 && dag.uses[un].user != SD_NULL_NODE && sd_opc(dag, dag.uses[un].user) == ISD.CopyToReg { both_live_out = true; break; }
            un = dag.uses[un].next;
        }
        // Both unextended and extended values are live out. There had better be a good reason for the transformation.
        if both_live_out return ext_nodes.count > 0;
    }
    return true;
}

// DAGCombiner::ExtendSetCCUses
xl_extend_setcc_uses :: (c: *Xl_Combiner, setccs: [] u32, orig_load: SDValue, ext_load: SDValue, ext_type: u32) {
    dag := c.dag;
    saved := dag.cur_order; dag.cur_order = dag.n_order[ext_load.node]; defer dag.cur_order = saved;   // SDLoc(ExtLoad)
    evt := sd_vt(dag, ext_load);
    for setcc: setccs {
        if dag.n_opc[setcc] != ISD.SETCC continue;
        ops: [3] SDValue;
        for j: 0..1 {
            sop := sd_op(dag, setcc, cast(u32) j);
            if sop == orig_load ops[j] = ext_load;
            else ops[j] = sd_get_node(dag, ext_type, evt, sop);
        }
        ops[2] = sd_op(dag, setcc, 2);
        xl_cmb_combine_to1(c, setcc, sd_get_node(dag, ISD.SETCC, sd_node_vt(dag, setcc, 0), ops[0], ops[1], ops[2]));
    }
}

// tryToFoldExtOfLoad: fold ([s|z]ext (load x)) -> ([s|z]ext (truncate ([s|z]extload x)))
xl_try_to_fold_ext_of_load :: (c: *Xl_Combiner, vt: MVT, n: u32, n0: SDValue, ext_load_type_in: u32, ext_opc_in: u32, non_neg_zext := false) -> SDValue {
    dag := c.dag; st := c.st;
    ext_load_type := ext_load_type_in; ext_opc := ext_opc_in;
    frozen := sd_vopc(dag, n0) == ISD.FREEZE;
    freeze := ifx frozen then n0 else SD_NULL;
    ldv := ifx frozen then sd_op(dag, n0.node, 0) else n0;
    if !xl_ext_is_normal_unindexed_load(dag, ldv) || (frozen && !sd_value_has_one_use(dag, ldv)) return SD_NULL;
    ld := ldv.node;
    // If this is zext nneg, see if it would make sense to treat it as a sext.
    if non_neg_zext {
        for u: sd_users(dag, ld) if u != SD_NULL_NODE && sd_opc(dag, u) == ISD.SETCC && sd_cc_is_signed(sd_cond_code(dag, sd_op(dag, u, 2))) {
            ext_load_type = ISD.SEXTLOAD; ext_opc = ISD.SIGN_EXTEND; break;
        }
    }
    if (c.legal_operations || mvt_is_vector(vt) || !xl_mmo_is_simple(dag, ld)) && !xl_is_load_legal(st, ext_load_type, vt, sd_node_vt(dag, ld, 0))
        return SD_NULL;
    do_xform := true;
    setccs: [..] u32; setccs.allocator = temp;
    if !sd_value_has_one_use(dag, n0) do_xform = xl_extend_uses_to_form_ext_load(c, vt, n, ifx frozen then freeze else SDValue.{ld, 0}, ext_opc, *setccs);
    if mvt_is_vector(vt) do_xform = false;   // (isVectorLoadExtDesirable: vector extloads not ported)
    if !do_xform return SD_NULL;
    saved := dag.cur_order; dag.cur_order = dag.n_order[ld];   // SDLoc(Load)
    ext_load := sd_get_ext_load(dag, ext_load_type, vt, sd_op(dag, ld, 0), sd_op(dag, ld, 1), sd_node_vt(dag, ld, 0), dag.n_mmo[ld]);
    res := ext_load;
    if frozen {
        res = sd_get_node(dag, ISD.FREEZE, vt, ext_load);
        res = sd_get_node(dag, ifx ext_load_type == ISD.SEXTLOAD then cast(u32) ISD.AssertSext else ISD.AssertZext, vt, res,
                          sd_get_value_type(dag, mvt_scalar_type(sd_node_vt(dag, ld, 0))));
    }
    dag.cur_order = saved;
    xl_extend_setcc_uses(c, setccs, n0, res, ext_opc);
    // If the load value is used only by N, replace it via CombineTo N.
    no_replace_trunc := sd_value_has_one_use(dag, n0);
    if no_replace_trunc {
        xl_ext_rauw(c, .{ld, 1}, .{ext_load.node, 1});
        xl_cmb_combine_to1(c, n, res);
        if dag.n_opc[n0.node] != ISD.DELETED_NODE xl_cmb_delete_unused(c, n0.node);
    } else {
        xl_cmb_combine_to1(c, n, res);
        dag.cur_order = dag.n_order[ld];
        trunc := sd_get_node(dag, ISD.TRUNCATE, sd_node_vt(dag, ld, 0), res);
        dag.cur_order = saved;
        if frozen {
            if dag.n_opc[freeze.node] != ISD.DELETED_NODE xl_cmb_combine_to1(c, freeze.node, trunc);
            xl_ext_rauw(c, .{ld, 1}, .{ext_load.node, 1});
        } else if dag.n_opc[ld] != ISD.DELETED_NODE xl_cmb_combine_to2(c, ld, trunc, .{ext_load.node, 1});
    }
    return .{n, 0};   // Return N so it doesn't get rechecked!
}

// tryToFoldExtOfExtload: ([s|z]ext ([s|z]extload x)) -> ([s|z]extload x) of the wider type
xl_try_to_fold_ext_of_extload :: (c: *Xl_Combiner, vt: MVT, n: u32, n0: SDValue, ext_load_type: u32) -> SDValue {
    dag := c.dag; st := c.st;
    frozen := sd_vopc(dag, n0) == ISD.FREEZE;
    ldv := ifx frozen then sd_op(dag, n0.node, 0) else n0;
    if sd_vopc(dag, ldv) != ISD.LOAD || ldv.res != 0 return SD_NULL;
    ld := ldv.node;
    et := sd_load_ext_type(dag, ld);
    is_a_ext_load := et == ext_load_type;
    if (!is_a_ext_load && et != ISD.EXTLOAD) || sd_indexed_mode(dag, ld) != ISD.UNINDEXED || !sd_value_has_one_use(dag, .{ld, 0}) return SD_NULL;
    mem_vt := dag.n_mem_vt[ld];
    if (c.legal_operations || !xl_mmo_is_simple(dag, ld) || mvt_is_vector(vt)) && !xl_is_load_legal(st, ext_load_type, vt, mem_vt) return SD_NULL;
    saved := dag.cur_order; dag.cur_order = dag.n_order[ld];
    ext_load := sd_get_ext_load(dag, ext_load_type, vt, sd_op(dag, ld, 0), sd_op(dag, ld, 1), mem_vt, dag.n_mmo[ld]);
    res := ext_load;
    if frozen {
        res = sd_get_node(dag, ISD.FREEZE, vt, ext_load);
        res = sd_get_node(dag, ifx ext_load_type == ISD.SEXTLOAD then cast(u32) ISD.AssertSext else ISD.AssertZext, vt, res,
                          sd_get_value_type(dag, mvt_scalar_type(sd_node_vt(dag, ld, 0))));
    }
    dag.cur_order = saved;
    xl_cmb_combine_to1(c, n, res);
    xl_ext_rauw(c, .{ld, 1}, .{ext_load.node, 1});
    if dag.n_opc[n0.node] != ISD.DELETED_NODE && sd_use_empty(dag, n0.node) xl_cmb_delete_unused(c, n0.node);
    return .{n, 0};   // Return N so it doesn't get rechecked!
}

// isCompatibleLoad (tryToFoldExtendSelectLoad): a one-use load that isn't an extload of the other kind
xl_ext_is_compatible_load :: (dag: *Sel_Dag, v: SDValue, ext_opc: u32) -> bool {
    if !sd_value_has_one_use(dag, v) || sd_vopc(dag, v) != ISD.LOAD return false;
    et := sd_load_ext_type(dag, v.node);
    if et == ISD.NON_EXTLOAD || et == ISD.EXTLOAD return true;
    // Now LoadExt is either SEXTLOAD or ZEXTLOAD, ExtOpcode must have the same extension.
    if (et == ISD.SEXTLOAD && ext_opc != ISD.SIGN_EXTEND) || (et == ISD.ZEXTLOAD && ext_opc != ISD.ZERO_EXTEND) return false;
    return true;
}

// tryToFoldExtendSelectLoad: ext (select c, (load x), (load y)) -> select c, (extload x), (extload y)
xl_try_to_fold_extend_select_load :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    opc := sd_opc(dag, n);
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if (sd_vopc(dag, n0) != ISD.SELECT && sd_vopc(dag, n0) != ISD.VSELECT) || !sd_value_has_one_use(dag, n0) return SD_NULL;
    cond := sd_op(dag, n0.node, 0); op1 := sd_op(dag, n0.node, 1); op2 := sd_op(dag, n0.node, 2);
    if !xl_ext_is_compatible_load(dag, op1, opc) || !xl_ext_is_compatible_load(dag, op2, opc) return SD_NULL;
    ext_load_opc: u32 = ISD.EXTLOAD;
    if opc == ISD.SIGN_EXTEND ext_load_opc = ISD.SEXTLOAD;
    else if opc == ISD.ZERO_EXTEND ext_load_opc = ISD.ZEXTLOAD;
    if !xl_is_load_legal(st, ext_load_opc, vt, dag.n_mem_vt[op1.node]) || !xl_is_load_legal(st, ext_load_opc, vt, dag.n_mem_vt[op2.node]) ||
       (sd_vopc(dag, n0) == ISD.VSELECT && c.level >= .AfterLegalizeTypes && xl_operation_action(st, ISD.VSELECT, vt) != LA_LEGAL)
        return SD_NULL;
    ext1 := sd_get_node(dag, opc, vt, op1);
    ext2 := sd_get_node(dag, opc, vt, op2);
    return sd_get_node(dag, ifx mvt_is_vector(sd_vt(dag, cond)) then cast(u32) ISD.VSELECT else ISD.SELECT, vt, cond, ext1, ext2);
}

// isTruncateOf: (truncate Op), or an i1 (setne Op, 0) whose Op is known to be 0 or 1; returns Op and its known bits
xl_is_truncate_of :: (dag: *Sel_Dag, v: SDValue) -> bool, SDValue, Sd_Known {
    if sd_vopc(dag, v) == ISD.TRUNCATE {
        op := sd_op(dag, v.node, 0);
        k := sd_compute_known_bits(dag, op);
        if dag.n_flags[v.node] & SDF_NUW {
            tb := cast(u32) xl_scalar_value_bits(dag, v);
            if tb < 64 k.zero |= kb_mask(k.bits) & ~kb_mask(tb);
        }
        return true, op, k;
    }
    if mvt_scalar_type(sd_vt(dag, v)) != .i1 || sd_vopc(dag, v) != ISD.SETCC || sd_cond_code(dag, sd_op(dag, v.node, 2)) != ISD.SETNE
        return false, SD_NULL, .{};
    // (m_c_SetCC: the zero may be either operand)
    op: SDValue;
    if xl_is_null_constant(dag, sd_op(dag, v.node, 1)) op = sd_op(dag, v.node, 0);
    else if xl_is_null_constant(dag, sd_op(dag, v.node, 0)) op = sd_op(dag, v.node, 1);
    else return false, SD_NULL, .{};
    k := sd_compute_known_bits(dag, op);
    return (k.zero | 1) == kb_mask(k.bits), op, k;
}

// foldExtendedSignBitTest: sext i1 (setgt iN X, -1) --> sra (not X), (N - 1); zext --> srl (not X), (N - 1)
xl_fold_extended_sign_bit_test :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    setcc := sd_op(dag, n, 0);
    if c.legal_operations || sd_vopc(dag, setcc) != ISD.SETCC || !sd_value_has_one_use(dag, setcc) || sd_vt(dag, setcc) != .i1 return SD_NULL;
    x := sd_op(dag, setcc.node, 0);
    ones := sd_op(dag, setcc.node, 1);
    cc := sd_cond_code(dag, sd_op(dag, setcc.node, 2));
    vt := sd_node_vt(dag, n, 0);
    // setge X, C is canonicalized to setgt; the setlt sibling is folded in SimplifySelectCC.
    if cc == ISD.SETGT && xl_is_all_ones_constant(dag, ones) && vt == sd_vt(dag, x) {
        sh_ct := cast(u64) mvt_size_in_bits(vt) - 1;
        not_x := sd_get_not(dag, x, vt);
        shift_amount := sd_get_constant(dag, sh_ct, vt);
        return sd_get_node(dag, ifx sd_opc(dag, n) == ISD.SIGN_EXTEND then cast(u32) ISD.SRA else ISD.SRL, vt, not_x, shift_amount);
    }
    return SD_NULL;
}

// DAGCombiner::foldSelectCCToShiftAnd ("gzip trick"): select_cc setlt X, 0, A, 0 -> and (sra X, size(X)-1), A and
// select_cc setgt X, 0, A, 0 -> and (not (sra X, size(X)-1)), A
xl_fold_select_cc_to_shift_and :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n2: SDValue, n3: SDValue, cc: u32) -> SDValue {
    dag := c.dag; st := c.st;
    xtype := sd_vt(dag, n0);
    atype := sd_vt(dag, n2);
    if !xl_is_null_constant(dag, n3) || mvt_size_in_bits(xtype) < mvt_size_in_bits(atype) || mvt_is_vector(xtype) return SD_NULL;
    // If the comparison is testing for a positive value, we have to invert the sign bit mask, so only do that transform
    // if the target has a bitwise 'and not' instruction (the invert is free).
    if cc == ISD.SETGT && xl_x86_has_and_not(dag, st, n2) {
        // (X > -1) ? A : 0;  (X >  0) ? X : 0 <-- This is canonical signed max.
        if !(xl_is_all_ones_constant(dag, n1) || (xl_is_null_constant(dag, n1) && n0 == n2)) return SD_NULL;
    } else if cc == ISD.SETLT {
        // (X <  0) ? A : 0;  (X <  1) ? X : 0 <-- This is un-canonicalized signed min.
        if !(xl_is_null_constant(dag, n1) || (xl_is_one_constant(dag, n1) && n0 == n2)) return SD_NULL;
    } else return SD_NULL;
    xbits := cast(u64) mvt_size_in_bits(xtype);
    // and (sra X, size(X)-1), A -> "and (srl X, C2), A" iff A is a single-bit constant.
    ok2, n2v := xl_sh_const(dag, n2);
    if ok2 {
        av := n2v & kb_mask(cast(u32) mvt_size_in_bits(atype));
        if (av & (av - 1)) == 0 {
            log2 := ifx av == 0 then cast(u64) 0xFFFF_FFFF_FFFF_FFFF else cast(u64) (63 - xl_db_clz(av, 64));
            sh_ct := xbits - log2 - 1;   // (APInt::logBase2 of 0 is -1: ShCt = size)
            shift := sd_get_node(dag, ISD.SRL, xtype, n0, sd_get_constant(dag, sh_ct, xl_shift_amount_ty(xtype)));
            xl_cmb_add(c, shift.node);
            if mvt_size_in_bits(xtype) > mvt_size_in_bits(atype) {
                shift = sd_get_node(dag, ISD.TRUNCATE, atype, shift);
                xl_cmb_add(c, shift.node);
            }
            if cc == ISD.SETGT shift = sd_get_not(dag, shift, atype);
            return sd_get_node(dag, ISD.AND, atype, shift, n2);
        }
    }
    shift := sd_get_node(dag, ISD.SRA, xtype, n0, sd_get_constant(dag, xbits - 1, xl_shift_amount_ty(xtype)));
    xl_cmb_add(c, shift.node);
    if mvt_size_in_bits(xtype) > mvt_size_in_bits(atype) {
        shift = sd_get_node(dag, ISD.TRUNCATE, atype, shift);
        xl_cmb_add(c, shift.node);
    }
    if cc == ISD.SETGT shift = sd_get_not(dag, shift, atype);
    return sd_get_node(dag, ISD.AND, atype, shift, n2);
}

// convertSelectOfFPConstantsToLoadOffset: (a cond b) ? C1 : C2 with two FP constants that need loads -> a load
// from a two-element constant-pool array {C2, C1} at offset (cond ? EltSize : 0)
xl_convert_select_of_fp_constants_to_load_offset :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n2: SDValue, n3: SDValue, cc: u32) -> SDValue {
    dag := c.dag; st := c.st;
    // X86 reduceSelectOfFPConstantLoads: not for an FP compare on x86-64 with AVX (blendv / select is cheaper)
    cmp_vt := sd_vt(dag, n0);
    is_fp_setcc := mvt_is_floating_point(cmp_vt) && cmp_vt != .f128;
    if is_fp_setcc && st_hasAVX(st) return SD_NULL;
    if sd_vopc(dag, n2) != ISD.ConstantFP || sd_vopc(dag, n3) != ISD.ConstantFP return SD_NULL;
    vt := sd_vt(dag, n2);
    if !xl_is_type_legal(st, vt) return SD_NULL;
    // If a constant can be materialized without loads, this does not make sense (isFPImmLegal: +0.0 for SSE
    // f32 / f64).
    if xl_operation_action(st, ISD.ConstantFP, vt) == LA_LEGAL return SD_NULL;
    if vt != .f32 && vt != .f64 return SD_NULL;
    ok2, b2 := xl_fp_constant_bits(dag, n2); ok3, b3 := xl_fp_constant_bits(dag, n3);
    if !ok2 || !ok3 || b2 == 0 || b3 == 0 return SD_NULL;
    // If both constants have multiple uses, then we won't need to do an extra load.
    if !sd_value_has_one_use(dag, n2) && !sd_value_has_one_use(dag, n3) return SD_NULL;
    // Create a ConstantArray of the two constants {FV, TV}.
    fp_ty := xl_type_for_mvt(vt);
    elts: [2] Value_Id;
    elts[0] = sd_const_fp_value(dag, n3.node); elts[1] = sd_const_fp_value(dag, n2.node);
    ca := const_array_of(type_array(2, fp_ty), elts);
    pvt := xl_ptr_vt(dag);
    elt_size := cast(u64) mvt_store_size(vt);
    align_log2 := cast(u8) xl_log2(cast(s64) elt_size);   // DataLayout::getPrefTypeAlign(double / float)
    cp_idx := sd_get_constant_pool(dag, ca, pvt, align_log2);
    // Get offsets to the 0 and 1 elements of the array, so we can select between them.
    zero := sd_get_constant(dag, 0, pvt);
    one := sd_get_constant(dag, elt_size, pvt);
    cond := sd_get_setcc(dag, xl_setcc_result_type(st, cmp_vt), n0, n1, cc);
    xl_cmb_add(c, cond.node);
    cst_offset := xl_get_select(dag, pvt, cond, one, zero);
    xl_cmb_add(c, cst_offset.node);
    cp_idx = sd_get_node(dag, ISD.ADD, pvt, cp_idx, cst_offset);
    xl_cmb_add(c, cp_idx.node);
    // getLoad(VT, DL, EntryNode, CPIdx, MachinePointerInfo::getConstantPool(MF), Alignment): no MMO flags
    m: Sd_Mem_Operand;
    m.flags = SD_MMO_LOAD;
    m.size = elt_size; m.align = elt_size;
    m.psv = .CONSTANT_POOL;
    return sd_get_load(dag, vt, dag.entry, cp_idx, sd_new_mmo(dag, m));
}

// DAGCombiner::SimplifySelectCC: simplify (N0 cond N1) ? N2 : N3 (scalars)
xl_simplify_select_cc :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n2_in: SDValue, n3_in: SDValue, cc_in: u32, not_ext_compare: bool) -> SDValue {
    dag := c.dag; st := c.st;
    n2 := n2_in; n3 := n3_in; cc := cc_in;
    // (x ? y : y) -> y.
    if n2 == n3 return n2;
    cmp_op_vt := sd_vt(dag, n0);
    cmp_res_vt := xl_setcc_result_type(st, cmp_op_vt);
    vt := sd_vt(dag, n2);
    if mvt_is_vector(vt) || mvt_is_vector(cmp_op_vt) return SD_NULL;   // (vectors: not ported)
    n1c := sd_vopc(dag, n1) == ISD.Constant;
    // Determine if the condition we're dealing with is constant.
    scc := sd_fold_setcc(dag, cmp_res_vt, n0, n1, cc);
    if !sd_is_null(scc) {
        xl_cmb_add(c, scc.node);
        // fold select_cc true, x, y -> x; fold select_cc false, x, y -> y
        if sd_vopc(dag, scc) == ISD.Constant return ifx dag.n_aux[scc.node] != 0 then n2 else n3;
    }
    v0 := xl_convert_select_of_fp_constants_to_load_offset(c, n0, n1, n2, n3, cc);
    if !sd_is_null(v0) return v0;
    v := xl_fold_select_cc_to_shift_and(c, n0, n1, n2, n3, cc);
    if !sd_is_null(v) return v;
    // fold (select_cc seteq (and x, y), 0, 0, A) -> (and (sra (shl x)) A) where y is has a single bit set.
    if cc == ISD.SETEQ && sd_vopc(dag, n0) == ISD.AND && sd_vt(dag, n0) == vt && xl_is_null_constant(dag, n1) && xl_is_null_constant(dag, n2) {
        and_lhs := sd_op(dag, n0.node, 0);
        okc, mask := xl_sh_const(dag, sd_op(dag, n0.node, 1));
        bits := cast(u64) mvt_size_in_bits(vt);
        mask &= kb_mask(cast(u32) bits);
        if okc && mask != 0 && (mask & (mask - 1)) == 0 {
            // (shouldFoldSelectWithSingleBitTest: TargetLowering's default)
            sh_ct := bits - 1;
            saved := dag.cur_order;
            dag.cur_order = dag.n_order[and_lhs.node];
            shl_amt := sd_get_constant(dag, cast(u64) xl_db_clz(mask, cast(s64) bits), xl_shift_amount_ty(vt));
            dag.cur_order = dag.n_order[n0.node];
            shl := sd_get_node(dag, ISD.SHL, vt, and_lhs, shl_amt);
            // Now arithmetic right shift it all the way over, so the result is either all-ones, or zero.
            dag.cur_order = dag.n_order[shl.node];
            shr_amt := sd_get_constant(dag, sh_ct, xl_shift_amount_ty(vt));
            dag.cur_order = dag.n_order[n0.node];
            shr := sd_get_node(dag, ISD.SRA, vt, shl, shr_amt);
            dag.cur_order = saved;
            return sd_get_node(dag, ISD.AND, vt, shr, n3);
        }
    }
    // fold select C, 16, 0 -> shl C, 4
    ok2, c2 := xl_sh_const(dag, n2);
    ok3, c3 := xl_sh_const(dag, n3);
    vbits := cast(u32) mvt_size_in_bits(vt);
    if ok2 c2 &= kb_mask(vbits);
    if ok3 c3 &= kb_mask(vbits);
    is_pow2 :: (x: u64) -> bool { return x != 0 && (x & (x - 1)) == 0; }
    fold := ok2 && xl_is_null_constant(dag, n3) && is_pow2(c2);
    swap := ok3 && xl_is_null_constant(dag, n2) && is_pow2(c3);
    // (getBooleanContents(scalar) is ZeroOrOne; X86 convertSelectOfConstantsToMath is true for scalars)
    if (fold || swap) && mvt_is_integer(cmp_op_vt) && (!c.legal_operations || xl_is_operation_legal(st, ISD.SETCC, cmp_op_vt)) {
        if swap {
            cc = xl_cc_inverse(cc, cmp_op_vt);
            t := c2; c2 = c3; c3 = t;
            tn := n2; n2 = n3; n3 = tn;
        }
        // If the caller doesn't want us to simplify this into a zext of a compare, don't do it.
        if not_ext_compare && c2 == 1 return SD_NULL;
        temp, scc2: SDValue;
        saved := dag.cur_order;
        if c.legal_types {
            scc2 = sd_get_setcc(dag, cmp_res_vt, n0, n1, cc);
            dag.cur_order = dag.n_order[n2.node];
            temp = sd_get_zext_or_trunc(dag, scc2, vt);
        } else {
            dag.cur_order = dag.n_order[n0.node];
            scc2 = sd_get_setcc(dag, .i1, n0, n1, cc);
            dag.cur_order = dag.n_order[n2.node];
            temp = sd_get_node(dag, ISD.ZERO_EXTEND, vt, scc2);
        }
        dag.cur_order = saved;
        xl_cmb_add(c, scc2.node);
        xl_cmb_add(c, temp.node);
        if c2 == 1 return temp;
        sh_ct := cast(u64) xl_db_ctz(c2, 64);
        // shl setcc result by log2 n2c
        dag.cur_order = dag.n_order[temp.node];
        amt := sd_get_constant(dag, sh_ct, xl_shift_amount_ty(vt));
        dag.cur_order = saved;
        return sd_get_node(dag, ISD.SHL, vt, temp, amt);
    }
    // select_cc seteq X, 0, sizeof(X), ctlz/cttz(X) -> ctlz/cttz(X) (and the setne form with the operands swapped)
    if n1c && xl_is_null_constant(dag, n1) && (cc == ISD.SETEQ || cc == ISD.SETNE) {
        value_on_zero := n2; count := n3;
        if cc == ISD.SETNE { t := value_on_zero; value_on_zero = count; count = t; }
        okz, vz := xl_sh_const(dag, value_on_zero);
        if okz && vz == cast(u64) vbits {
            co := sd_vopc(dag, count);
            if (co == ISD.CTTZ || co == ISD.CTTZ_ZERO_POISON) && n0 == sd_op(dag, count.node, 0) && (!c.legal_operations || xl_is_operation_legal(st, ISD.CTTZ, vt))
                return sd_get_node(dag, ISD.CTTZ, vt, n0);
            if (co == ISD.CTLZ || co == ISD.CTLZ_ZERO_POISON) && n0 == sd_op(dag, count.node, 0) && (!c.legal_operations || xl_is_operation_legal(st, ISD.CTLZ, vt))
                return sd_get_node(dag, ISD.CTLZ, vt, n0);
        }
    }
    ok1, c1 := xl_sh_const(dag, n1);
    cbits := cast(u32) mvt_size_in_bits(cmp_op_vt);
    if ok1 c1 &= kb_mask(cbits);
    // Fold select_cc setgt X, -1, C, ~C -> xor (ashr X, BW-1), C; select_cc setlt X, 0, C, ~C -> xor (ashr X, BW-1), ~C
    if !not_ext_compare && ok1 && ok2 && ok3 && c2 == (~c3 & kb_mask(vbits)) && mvt_is_integer(cmp_op_vt) &&
       ((c1 == kb_mask(cbits) && cc == ISD.SETGT) || (c1 == 0 && cc == ISD.SETLT)) {
        ashr := sd_get_node(dag, ISD.SRA, cmp_op_vt, n0, sd_get_constant(dag, cast(u64) cbits - 1, xl_shift_amount_ty(cmp_op_vt)));
        return sd_get_node(dag, ISD.XOR, vt, sd_get_sext_or_trunc(dag, ashr, vt), sd_get_sext_or_trunc(dag, ifx cc == ISD.SETLT then n3 else n2, vt));
    }
    // Fold sign pattern select_cc setgt X, -1, 1, -1 -> or (ashr X, BW-1), 1
    if cc == ISD.SETGT && ok1 && ok2 && ok3 && mvt_is_integer(cmp_op_vt) && c1 == kb_mask(cbits) && c2 == 1 && c3 == kb_mask(vbits) {
        ashr := sd_get_node(dag, ISD.SRA, cmp_op_vt, n0, sd_get_constant(dag, cast(u64) cbits - 1, xl_shift_amount_ty(cmp_op_vt)));
        return sd_get_node(dag, ISD.OR, vt, sd_get_sext_or_trunc(dag, ashr, vt), sd_get_constant(dag, 1, vt));
    }
    // (PerformMinMaxFpToSatCombine, PerformUMinFpToSatCombine, foldSelectToABD: not ported)
    return SD_NULL;
}

// foldSextSetcc (scalars)
xl_fold_sext_setcc :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    if sd_vopc(dag, n0) != ISD.SETCC return SD_NULL;
    n00 := sd_op(dag, n0.node, 0); n01 := sd_op(dag, n0.node, 1);
    cc := sd_cond_code(dag, sd_op(dag, n0.node, 2));
    vt := sd_node_vt(dag, n, 0);
    n00vt := sd_vt(dag, n00);
    if mvt_is_vector(vt) return SD_NULL;   // (the vector forms: not ported)
    flags := dag.n_flags[n0.node];
    // sext(setcc x, y, cc) -> (select (setcc x, y, cc), T, 0)
    setcc_width := xl_scalar_value_bits(dag, n0);
    ext_true_val := ifx setcc_width == 1 then sd_get_all_ones_constant(dag, vt) else sd_get_bool_constant(dag, true, vt, n00vt);
    zero := sd_get_constant(dag, 0, vt);
    scc := xl_simplify_select_cc(c, n00, n01, ext_true_val, zero, cc, true);
    if !sd_is_null(scc) return scc;
    // shouldConvertSelectOfConstantsToMath: X86 converts scalar selects of constants to math, so the select form below
    // is only built when the setcc has other users or SELECT_CC is legal or custom (it is Expand for scalars)
    should_convert := true;
    if sd_vopc(dag, n0) == ISD.SETCC && sd_value_has_one_use(dag, n0) && xl_is_operation_legal_or_custom(st, ISD.SELECT_CC, vt) {
        should_convert = (cc == ISD.SETLT && xl_is_null_constant(dag, n01)) || (cc == ISD.SETGT && xl_is_all_ones_constant(dag, n01));
    }
    if !should_convert {
        setcc_vt := xl_setcc_result_type(st, n00vt);
        // Don't do this transform for i1 because there's a select transform that would reverse it.
        if mvt_size_in_bits(mvt_scalar_type(setcc_vt)) != 1 && (!c.legal_operations || xl_is_operation_legal(st, ISD.SETCC, n00vt)) {
            setcc := sd_get_setcc(dag, setcc_vt, n00, n01, cc, flags);
            return sd_get_node_flags(dag, ISD.SELECT, vt, .[setcc, ext_true_val, zero], flags);
        }
    }
    return SD_NULL;
}

// widenCtPop: zext/aext (ctpop X) --> ctpop (zext X) when ctpop is supported only in the wider type
xl_widen_ctpop :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    ctpop := sd_op(dag, n, 0);
    if sd_vopc(dag, ctpop) != ISD.CTPOP || !sd_value_has_one_use(dag, ctpop) return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    if xl_is_operation_legal_or_custom(st, ISD.CTPOP, sd_vt(dag, ctpop)) || !xl_is_operation_legal_or_custom(st, ISD.CTPOP, vt) return SD_NULL;
    new_zext := sd_get_zext_or_trunc(dag, sd_op(dag, ctpop.node, 0), vt);
    return sd_get_node(dag, ISD.CTPOP, vt, new_zext);
}

// fold ([sz]ext (and/or/xor (load x), cst)) -> (and/or/xor ([sz]extload x), ([sz]ext cst)) (visitSIGN_EXTEND /
// visitZERO_EXTEND share this body)
xl_ext_fold_logic_of_load :: (c: *Xl_Combiner, n: u32, ext_load_type: u32, ext_opc: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    o := sd_vopc(dag, n0);
    if !(o == ISD.AND || o == ISD.OR || o == ISD.XOR) || sd_vopc(dag, sd_op(dag, n0.node, 0)) != ISD.LOAD || sd_op(dag, n0.node, 0).res != 0 ||
       sd_vopc(dag, sd_op(dag, n0.node, 1)) != ISD.Constant || c.legal_operations || !xl_is_operation_legal(st, o, vt) return SD_NULL;
    if ext_opc == ISD.ZERO_EXTEND && xl_is_zext_free_val(dag, n0, vt) return SD_NULL;
    ln00 := sd_op(dag, n0.node, 0).node;
    mem_vt := dag.n_mem_vt[ln00];
    other_ext: u32 = ifx ext_load_type == ISD.SEXTLOAD then cast(u32) ISD.ZEXTLOAD else ISD.SEXTLOAD;
    if !xl_is_load_legal(st, ext_load_type, vt, mem_vt) || sd_load_ext_type(dag, ln00) == other_ext || sd_indexed_mode(dag, ln00) != ISD.UNINDEXED
        return SD_NULL;
    do_xform := true;
    setccs: [..] u32; setccs.allocator = temp;
    if ext_opc == ISD.ZERO_EXTEND && !sd_value_has_one_use(dag, n0) && o == ISD.AND {
        and_c := sd_op(dag, n0.node, 1);
        ok, _ := xl_is_and_load_ext_load(c, dag.n_aux[and_c.node] & kb_mask(cast(u32) mvt_size_in_bits(sd_vt(dag, and_c))), ln00, sd_vt(dag, and_c));
        if ok do_xform = false;
    }
    if do_xform do_xform = xl_extend_uses_to_form_ext_load(c, vt, n0.node, sd_op(dag, n0.node, 0), ext_opc, *setccs);
    if !do_xform return SD_NULL;
    saved := dag.cur_order; dag.cur_order = dag.n_order[ln00];
    ext_load := sd_get_ext_load(dag, ext_load_type, vt, sd_op(dag, ln00, 0), sd_op(dag, ln00, 1), mem_vt, dag.n_mmo[ln00]);
    dag.cur_order = saved;
    cbits := cast(u32) mvt_size_in_bits(sd_vt(dag, n0));
    cv := dag.n_aux[sd_op(dag, n0.node, 1).node] & kb_mask(cbits);
    mask := ifx ext_opc == ISD.SIGN_EXTEND then (cast,no_check(u64) kb_sext_val(cv, cbits)) & kb_mask(cast(u32) mvt_size_in_bits(vt)) else cv;
    and := sd_get_node(dag, o, vt, ext_load, sd_get_constant(dag, mask, vt));
    xl_extend_setcc_uses(c, setccs, sd_op(dag, n0.node, 0), ext_load, ext_opc);
    no_replace_trunc_and := !sd_value_has_one_use(dag, n0);
    no_replace_trunc := sd_value_has_one_use(dag, .{ln00, 0});
    xl_cmb_combine_to1(c, n, and);
    // If N0 has multiple uses, change other uses as well.
    if no_replace_trunc_and && dag.n_opc[n0.node] != ISD.DELETED_NODE {
        trunc_and := sd_get_node(dag, ISD.TRUNCATE, sd_vt(dag, n0), and);
        xl_cmb_combine_to1(c, n0.node, trunc_and);
    }
    if no_replace_trunc xl_ext_rauw(c, .{ln00, 1}, .{ext_load.node, 1});
    else if dag.n_opc[ln00] != ISD.DELETED_NODE {
        dag.cur_order = dag.n_order[ln00];
        trunc := sd_get_node(dag, ISD.TRUNCATE, sd_node_vt(dag, ln00, 0), ext_load);
        dag.cur_order = saved;
        xl_cmb_combine_to2(c, ln00, trunc, .{ext_load.node, 1});
    }
    return .{n, 0};   // Return N so it doesn't get rechecked!
}

// the reduceLoadWidth step shared by the three visitors: fold ([sza]ext (truncate (load x))) -> ([sza]ext (smaller load x))
xl_ext_reduce_truncated_load :: (c: *Xl_Combiner, n: u32) -> bool {
    dag := c.dag;
    n0 := sd_op(dag, n, 0);
    narrow := xl_reduce_load_width(c, n0.node);
    if sd_is_null(narrow) return false;
    oye := sd_op(dag, n0.node, 0).node;
    if narrow.node != n0.node {
        xl_cmb_combine_to1(c, n0.node, narrow);
        // CombineTo deleted the truncate, if needed, but not what's under it.
        if dag.n_opc[oye] != ISD.DELETED_NODE xl_cmb_add(c, oye);
    }
    return true;
}

// visitSIGN_EXTEND (scalars)
xl_visit_sign_extend :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;   // (SimplifyVCastOp and the vector folds: not ported)
    // sext(undef) = 0 because the top bit will all be the same.
    if sd_is_undef(dag, n0) return sd_get_constant(dag, 0, vt);
    r := xl_try_to_fold_extend_of_constant(c, n);
    if !sd_is_null(r) return r;
    o0 := sd_vopc(dag, n0);
    // fold (sext (sext x)) -> (sext x); fold (sext (aext x)) -> (sext x)
    if o0 == ISD.SIGN_EXTEND || o0 == ISD.ANY_EXTEND return sd_get_node(dag, ISD.SIGN_EXTEND, vt, sd_op(dag, n0.node, 0));
    if o0 == ISD.SIGN_EXTEND_INREG {
        n00 := sd_op(dag, n0.node, 0);
        ext_vt := xl_db_vt_operand(dag, sd_op(dag, n0.node, 1));
        if sd_vopc(dag, n00) == ISD.TRUNCATE || xl_is_truncate_free_vt(sd_vt(dag, n00), ext_vt) {
            // fold (sext (sext_inreg x)) -> (sext (trunc x))
            if !c.legal_types || xl_is_type_legal(st, ext_vt) {
                t := sd_get_node(dag, ISD.TRUNCATE, ext_vt, n00);
                return sd_get_node(dag, ISD.SIGN_EXTEND, vt, t);
            }
            // If the trunc wasn't legal, try to fold to (sext_inreg (anyext x))
            if !c.legal_types || xl_is_type_legal(st, vt) {
                ext_src := sd_get_any_ext_or_trunc(dag, n00, vt);
                return sd_get_node(dag, ISD.SIGN_EXTEND_INREG, vt, ext_src, sd_op(dag, n0.node, 1));
            }
        }
    }
    if o0 == ISD.TRUNCATE {
        // fold (sext (truncate (load x))) -> (sext (smaller load x))
        // fold (sext (truncate (srl (load x), c))) -> (sext (smaller load (x+c/n)))
        if xl_ext_reduce_truncated_load(c, n) return .{n, 0};
        // See if the value being truncated is already sign extended.  If so, just eliminate the trunc/sext pair.
        op := sd_op(dag, n0.node, 0);
        op_bits := xl_scalar_value_bits(dag, op);
        mid_bits := xl_scalar_value_bits(dag, n0);
        dest_bits := cast(s64) mvt_size_in_bits(vt);
        if (dag.n_flags[n0.node] & SDF_NSW) || cast(s64) sd_compute_num_sign_bits(dag, op) > op_bits - mid_bits {
            // Op is i32, Mid is i8, and Dest is i32.  If Op has more than 24 sign bits, it is already ready.
            if op_bits == dest_bits return op;
            // Op is i32, Mid is i8, and Dest is i64.  If Op has more than 24 sign bits, just sext from i32.
            if op_bits < dest_bits return sd_get_node(dag, ISD.SIGN_EXTEND, vt, op);
            // Op is i64, Mid is i8, and Dest is i32.  If Op has more than 56 sign bits, just truncate to i32.
            flags: u32 = SDF_NSW;
            if dag.n_flags[n0.node] & SDF_NUW flags |= SDF_NUW;
            return sd_get_node_flags(dag, ISD.TRUNCATE, vt, .[op], flags);
        }
        // fold (sext (truncate x)) -> (sextinreg x).
        if !c.legal_operations || xl_is_operation_legal(st, ISD.SIGN_EXTEND_INREG, sd_vt(dag, n0)) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
            if op_bits < dest_bits op = sd_get_node(dag, ISD.ANY_EXTEND, vt, op);
            else if op_bits > dest_bits op = sd_get_node(dag, ISD.TRUNCATE, vt, op);
            dag.cur_order = saved;
            return sd_get_node(dag, ISD.SIGN_EXTEND_INREG, vt, op, sd_get_value_type(dag, sd_vt(dag, n0)));
        }
    }
    // Try to simplify (sext (load x)).
    r = xl_try_to_fold_ext_of_load(c, vt, n, n0, ISD.SEXTLOAD, ISD.SIGN_EXTEND);
    if !sd_is_null(r) return r;
    // (tryToFoldExtOfMaskedLoad, CombineExtLoad: not ported)
    // Try to simplify (sext (sextload x)).
    r = xl_try_to_fold_ext_of_extload(c, vt, n, n0, ISD.SEXTLOAD);
    if !sd_is_null(r) return r;
    // (tryToFoldExtOfAtomicLoad: not ported)
    // fold (sext (and/or/xor (load x), cst)) -> (and/or/xor (sextload x), (sext cst))
    r = xl_ext_fold_logic_of_load(c, n, ISD.SEXTLOAD, ISD.SIGN_EXTEND);
    if !sd_is_null(r) return r;
    r = xl_fold_extended_sign_bit_test(c, n);
    if !sd_is_null(r) return r;
    r = xl_fold_sext_setcc(c, n);
    if !sd_is_null(r) return r;
    // fold (sext x) -> (zext x) if the sign bit is known zero. (isSExtCheaperThanZExt: false)
    if (!c.legal_operations || xl_is_operation_legal(st, ISD.ZERO_EXTEND, vt)) && sd_sign_bit_is_zero(dag, n0)
        return sd_get_node_flags(dag, ISD.ZERO_EXTEND, vt, .[n0], SDF_NONNEG);
    // Eliminate this sign extend by doing a negation in the destination type:
    // sext i32 (0 - (zext i8 X to i32)) to i64 --> 0 - (zext i8 X to i64)
    if o0 == ISD.SUB && sd_value_has_one_use(dag, n0) && xl_is_null_constant(dag, sd_op(dag, n0.node, 0)) &&
       sd_vopc(dag, sd_op(dag, n0.node, 1)) == ISD.ZERO_EXTEND && xl_is_operation_legal_or_custom(st, ISD.SUB, vt) {
        zext := sd_get_zext_or_trunc(dag, sd_op(dag, sd_op(dag, n0.node, 1).node, 0), vt);
        return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), zext);
    }
    // Eliminate this sign extend by doing a decrement in the destination type:
    // sext i32 ((zext i8 X to i32) + (-1)) to i64 --> (zext i8 X to i64) + (-1)
    if o0 == ISD.ADD && sd_value_has_one_use(dag, n0) && xl_is_all_ones_constant(dag, sd_op(dag, n0.node, 1)) &&
       sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.ZERO_EXTEND && xl_is_operation_legal_or_custom(st, ISD.ADD, vt) {
        zext := sd_get_zext_or_trunc(dag, sd_op(dag, sd_op(dag, n0.node, 0).node, 0), vt);
        return sd_get_node(dag, ISD.ADD, vt, zext, sd_get_all_ones_constant(dag, vt));
    }
    // fold sext (not i1 X) -> add (zext i1 X), -1
    if sd_vt(dag, n0) == .i1 && xl_db_is_bitwise_not(dag, n0) && sd_value_has_one_use(dag, n0) &&
       (!c.legal_operations || (xl_is_operation_legal(st, ISD.ZERO_EXTEND, vt) && xl_is_operation_legal(st, ISD.ADD, vt))) {
        // If we can eliminate the 'not', the sext form should be better
        new_xor := xl_visit_xor(c, n0.node);
        if !sd_is_null(new_xor) {
            // Returning N0 is a form of in-visit replacement that may have invalidated N0.
            if new_xor.node == n0.node return SD_NULL;
            // Return a new sext with the new xor.
            return sd_get_node(dag, ISD.SIGN_EXTEND, vt, new_xor);
        }
        zext := sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_op(dag, n0.node, 0));
        return sd_get_node(dag, ISD.ADD, vt, zext, sd_get_all_ones_constant(dag, vt));
    }
    r = xl_try_to_fold_extend_select_load(c, n);
    if !sd_is_null(r) return r;
    return SD_NULL;
}

// visitZERO_EXTEND (scalars)
xl_visit_zero_extend :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;   // (SimplifyVCastOp and the vector folds: not ported)
    // zext(undef) = 0
    if sd_is_undef(dag, n0) return sd_get_constant(dag, 0, vt);
    r := xl_try_to_fold_extend_of_constant(c, n);
    if !sd_is_null(r) return r;
    o0 := sd_vopc(dag, n0);
    // fold (zext (zext x)) -> (zext x); fold (zext (aext x)) -> (zext x)
    if o0 == ISD.ZERO_EXTEND || o0 == ISD.ANY_EXTEND {
        flags: u32 = 0;
        if o0 == ISD.ZERO_EXTEND flags = dag.n_flags[n0.node] & SDF_NONNEG;
        return sd_get_node_flags(dag, ISD.ZERO_EXTEND, vt, .[sd_op(dag, n0.node, 0)], flags);
    }
    // fold (zext (truncate x)) -> (zext x) or (truncate x), when the truncated bits of x are already zero.
    ok, op, known := xl_is_truncate_of(dag, n0);
    if ok {
        ob := cast(u32) xl_scalar_value_bits(dag, op);
        nb := cast(u32) xl_scalar_value_bits(dag, n0);
        truncated: u64 = 0;
        if ob != nb {
            hi := min(ob, cast(u32) mvt_size_in_bits(vt));
            truncated = kb_mask(hi) & ~kb_mask(nb);
        }
        if ob <= 64 && (truncated & ~known.zero) == 0 return sd_get_zext_or_trunc(dag, op, vt);
    }
    // fold (zext (truncate x)) -> (and x, mask)
    if o0 == ISD.TRUNCATE {
        // fold (zext (truncate (load x))) -> (zext (smaller load x))
        // fold (zext (truncate (srl (load x), c))) -> (zext (smaller load (x+c/n)))
        if xl_ext_reduce_truncated_load(c, n) return .{n, 0};
        src_vt := sd_vt(dag, sd_op(dag, n0.node, 0));
        min_vt := sd_vt(dag, n0);
        if dag.n_flags[n] & SDF_NONNEG {
            op2 := sd_op(dag, n0.node, 0);
            op_bits := cast(s64) mvt_size_in_bits(src_vt);
            mid_bits := cast(s64) mvt_size_in_bits(min_vt);
            dest_bits := cast(s64) mvt_size_in_bits(vt);
            if (dag.n_flags[n0.node] & SDF_NSW) || cast(s64) sd_compute_num_sign_bits(dag, op2) > op_bits - mid_bits {
                if op_bits == dest_bits return op2;
                if op_bits < dest_bits return sd_get_node(dag, ISD.SIGN_EXTEND, vt, op2);
                return sd_get_node_flags(dag, ISD.TRUNCATE, vt, .[op2], SDF_NSW | SDF_NUW);
            }
        }
        if !c.legal_operations || xl_is_operation_legal(st, ISD.AND, vt) {
            op2 := sd_get_any_ext_or_trunc(dag, sd_op(dag, n0.node, 0), vt);
            xl_cmb_add(c, op2.node);
            return xl_get_zero_extend_in_reg(dag, op2, min_vt);
        }
    }
    // Fold (zext (and (trunc x), cst)) -> (and x, cst), if either of the casts is not free.
    // (the bitcast-of-extract_subvector vNi1 form is AVX512-only)
    if o0 == ISD.AND && sd_vopc(dag, sd_op(dag, n0.node, 1)) == ISD.Constant {
        and_src := sd_op(dag, n0.node, 0);
        if sd_vopc(dag, and_src) == ISD.TRUNCATE {
            x := sd_op(dag, and_src.node, 0);
            if !xl_is_truncate_free_vt(sd_vt(dag, x), sd_vt(dag, n0)) || !xl_is_zext_free_vt(sd_vt(dag, n0), vt) {
                saved := dag.cur_order; dag.cur_order = dag.n_order[x.node];
                x = sd_get_any_ext_or_trunc(dag, x, vt);
                dag.cur_order = saved;
                cb := cast(u32) xl_scalar_value_bits(dag, n0);
                mask := dag.n_aux[sd_op(dag, n0.node, 1).node] & kb_mask(cb);
                return sd_get_node(dag, ISD.AND, vt, x, sd_get_constant(dag, mask, vt));
            }
        }
    }
    // Try to simplify (zext (load x)).
    r = xl_try_to_fold_ext_of_load(c, vt, n, n0, ISD.ZEXTLOAD, ISD.ZERO_EXTEND, (dag.n_flags[n] & SDF_NONNEG) != 0);
    if !sd_is_null(r) return r;
    // (tryToFoldExtOfMaskedLoad, CombineExtLoad, tryToFoldExtOfAtomicLoad: not ported)
    // fold (zext (and/or/xor (load x), cst)) -> (and/or/xor (zextload x), (zext cst))
    r = xl_ext_fold_logic_of_load(c, n, ISD.ZEXTLOAD, ISD.ZERO_EXTEND);
    if !sd_is_null(r) return r;
    // fold (zext (and/or/xor (shl/shr (load x), cst), cst)) -> (and/or/xor (shl/shr (zextload x), (zext cst)), (zext cst))
    r = xl_combine_zext_logicop_shift_load(c, n);
    if !sd_is_null(r) return r;
    // Try to simplify (zext (zextload x)).
    r = xl_try_to_fold_ext_of_extload(c, vt, n, n0, ISD.ZEXTLOAD);
    if !sd_is_null(r) return r;
    r = xl_fold_extended_sign_bit_test(c, n);
    if !sd_is_null(r) return r;
    if o0 == ISD.SETCC {
        // zext(setcc x,y,cc) -> zext(select x, y, true, false, cc)
        n0vt := sd_vt(dag, n0);
        n00vt := sd_vt(dag, sd_op(dag, n0.node, 0));
        if !mvt_is_vector(n0vt) {
            scc := xl_simplify_select_cc(c, sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1), sd_get_bool_constant(dag, true, n0vt, n00vt),
                                         sd_get_bool_constant(dag, false, n0vt, n00vt), sd_cond_code(dag, sd_op(dag, n0.node, 2)), true);
            if !sd_is_null(scc) return sd_get_node(dag, ISD.ZERO_EXTEND, vt, scc);
        }
    }
    // (zext (shl (zext x), cst)) -> (shl (zext x), cst)
    if (o0 == ISD.SHL || o0 == ISD.SRL) && !xl_is_zext_free_val(dag, n0, vt) {
        sh_val := sd_op(dag, n0.node, 0);
        sh_amt := sd_op(dag, n0.node, 1);
        okc, amt := xl_sh_const(dag, sh_amt);
        if okc && sd_vopc(dag, sh_val) == ISD.ZERO_EXTEND && sd_value_has_one_use(dag, n0) {
            if o0 == ISD.SHL {
                // If the original shl may be shifting out bits, do not perform this transformation.
                known_zero_bits := cast(u64) (xl_value_bits(dag, sh_val) - xl_value_bits(dag, sd_op(dag, sh_val.node, 0)));
                if amt > known_zero_bits {
                    // If the shift is too large, then see if we can deduce that the shift is safe anyway.
                    k := sd_compute_known_bits(dag, sh_val);
                    if amt > cast(u64) xl_db_clz(~k.zero & kb_mask(k.bits), cast(s64) k.bits) return SD_NULL;
                }
            }
            // (Ensure that the shift amount is wide enough for the shifted value: an i8 amount covers i64)
            return sd_get_node(dag, o0, vt, sd_get_node(dag, ISD.ZERO_EXTEND, vt, sh_val), sh_amt);
        }
    }
    // (matchVSelectOpSizesWithSetCC: vectors)
    r = xl_widen_ctpop(c, n);
    if !sd_is_null(r) return r;
    // (widenAbs: not ported; only illegal integer types are promoted)
    r = xl_try_to_fold_extend_select_load(c, n);
    if !sd_is_null(r) return r;
    // CSE zext nneg with sext if the zext is not free.
    if (dag.n_flags[n] & SDF_NONNEG) && !xl_is_zext_free_vt(sd_vt(dag, n0), vt) {
        cse := sd_get_node_if_exists(dag, ISD.SIGN_EXTEND, dag.n_vts[n], .[n0]);
        if cse != SD_NULL_NODE return .{cse, 0};
    }
    return SD_NULL;
}

// CombineZExtLogicopShiftLoad
xl_combine_zext_logicop_shift_load :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0);
    orig_vt := sd_vt(dag, n0);
    if xl_is_zext_free_vt(orig_vt, vt) return SD_NULL;
    // and/or/xor
    o := sd_vopc(dag, n0);
    if !(o == ISD.AND || o == ISD.OR || o == ISD.XOR) || sd_vopc(dag, sd_op(dag, n0.node, 1)) != ISD.Constant ||
       (c.legal_operations && !xl_is_operation_legal(st, o, vt)) return SD_NULL;
    // shl/shr
    n1 := sd_op(dag, n0.node, 0);
    o1 := sd_vopc(dag, n1);
    if !(o1 == ISD.SHL || o1 == ISD.SRL) || sd_vopc(dag, sd_op(dag, n1.node, 1)) != ISD.Constant ||
       (c.legal_operations && !xl_is_operation_legal(st, o1, vt)) return SD_NULL;
    // load
    ldv := sd_op(dag, n1.node, 0);
    if sd_vopc(dag, ldv) != ISD.LOAD || ldv.res != 0 return SD_NULL;
    ld := ldv.node;
    mem_vt := dag.n_mem_vt[ld];
    if !xl_is_load_legal(st, ISD.ZEXTLOAD, vt, mem_vt) || sd_load_ext_type(dag, ld) == ISD.SEXTLOAD || sd_indexed_mode(dag, ld) != ISD.UNINDEXED
        return SD_NULL;
    // If the shift op is SHL, the logic op must be AND, otherwise the result will be wrong.
    if o1 == ISD.SHL && o != ISD.AND return SD_NULL;
    if !sd_value_has_one_use(dag, n0) || !sd_value_has_one_use(dag, n1) return SD_NULL;
    setccs: [..] u32; setccs.allocator = temp;
    if !xl_extend_uses_to_form_ext_load(c, vt, n1.node, ldv, ISD.ZERO_EXTEND, *setccs) return SD_NULL;
    // Actually do the transformation.
    saved := dag.cur_order;
    dag.cur_order = dag.n_order[ld];
    ext_load := sd_get_ext_load(dag, ISD.ZEXTLOAD, vt, sd_op(dag, ld, 0), sd_op(dag, ld, 1), mem_vt, dag.n_mmo[ld]);
    dag.cur_order = dag.n_order[n1.node];
    shift := sd_get_node(dag, o1, vt, ext_load, sd_op(dag, n1.node, 1));
    dag.cur_order = dag.n_order[n0.node];
    cb := cast(u32) mvt_size_in_bits(orig_vt);
    mask := dag.n_aux[sd_op(dag, n0.node, 1).node] & kb_mask(cb);
    and := sd_get_node(dag, o, vt, shift, sd_get_constant(dag, mask, vt));
    dag.cur_order = saved;
    xl_extend_setcc_uses(c, setccs, ldv, ext_load, ISD.ZERO_EXTEND);
    xl_cmb_combine_to1(c, n, and);
    if dag.n_opc[ld] != ISD.DELETED_NODE {
        if sd_value_has_one_use(dag, .{ld, 0}) xl_ext_rauw(c, .{ld, 1}, .{ext_load.node, 1});
        else {
            dag.cur_order = dag.n_order[ld];
            trunc := sd_get_node(dag, ISD.TRUNCATE, sd_node_vt(dag, ld, 0), ext_load);
            dag.cur_order = saved;
            xl_cmb_combine_to2(c, ld, trunc, .{ext_load.node, 1});
        }
    }
    // N0 is dead at this point.
    if dag.n_opc[n0.node] != ISD.DELETED_NODE xl_cmb_delete_unused(c, n0.node);
    return .{n, 0};   // Return N so it doesn't get rechecked!
}

// visitANY_EXTEND (scalars)
xl_visit_any_extend :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;   // (the vector folds: not ported)
    // aext(undef) = undef
    if sd_is_undef(dag, n0) return sd_get_undef(dag, vt);
    r := xl_try_to_fold_extend_of_constant(c, n);
    if !sd_is_null(r) return r;
    o0 := sd_vopc(dag, n0);
    // fold (aext (aext x)) -> (aext x); fold (aext (zext x)) -> (zext x); fold (aext (sext x)) -> (sext x)
    if o0 == ISD.ANY_EXTEND || o0 == ISD.ZERO_EXTEND || o0 == ISD.SIGN_EXTEND {
        flags: u32 = 0;
        if o0 == ISD.ZERO_EXTEND flags = dag.n_flags[n0.node] & SDF_NONNEG;
        return sd_get_node_flags(dag, o0, vt, .[sd_op(dag, n0.node, 0)], flags);
    }
    // fold (aext (truncate (load x))) -> (aext (smaller load x))
    // fold (aext (truncate (srl (load x), c))) -> (aext (small load (x+c/n)))
    if o0 == ISD.TRUNCATE && xl_ext_reduce_truncated_load(c, n) return .{n, 0};
    // fold (aext (truncate x))
    if o0 == ISD.TRUNCATE return sd_get_any_ext_or_trunc(dag, sd_op(dag, n0.node, 0), vt);
    // Fold (aext (and (trunc x), cst)) -> (and x, cst) if either of the casts is not free, and sign-extending the narrow
    // type is not cheaper than zero-extending it.
    if o0 == ISD.AND && sd_vopc(dag, sd_op(dag, n0.node, 1)) == ISD.Constant {
        and_src := sd_op(dag, n0.node, 0);
        if sd_vopc(dag, and_src) == ISD.TRUNCATE {
            x := sd_op(dag, and_src.node, 0);
            if !xl_is_truncate_free_vt(sd_vt(dag, x), sd_vt(dag, n0)) || !xl_is_zext_free_vt(sd_vt(dag, n0), vt) {
                x = sd_get_any_ext_or_trunc(dag, x, vt);
                cb := cast(u32) xl_scalar_value_bits(dag, n0);
                mask := dag.n_aux[sd_op(dag, n0.node, 1).node] & kb_mask(cb);
                return sd_get_node(dag, ISD.AND, vt, x, sd_get_constant(dag, mask, vt));
            }
        }
    }
    // fold (aext (load x)) -> (aext (truncate (extload x)))
    if xl_ext_is_normal_unindexed_load(dag, n0) {
        ln0 := n0.node;
        a := xl_load_ext_action_mvt(st, ISD.EXTLOAD, vt, sd_vt(dag, n0));
        if a == LA_LEGAL || a == LA_CUSTOM {
            do_xform := true;
            setccs: [..] u32; setccs.allocator = temp;
            if !sd_value_has_one_use(dag, n0) do_xform = xl_extend_uses_to_form_ext_load(c, vt, n, n0, ISD.ANY_EXTEND, *setccs);
            if do_xform {
                ext_load := sd_get_ext_load(dag, ISD.EXTLOAD, vt, sd_op(dag, ln0, 0), sd_op(dag, ln0, 1), sd_vt(dag, n0), dag.n_mmo[ln0]);
                xl_extend_setcc_uses(c, setccs, n0, ext_load, ISD.ANY_EXTEND);
                // If the load value is used only by N, replace it via CombineTo N.
                no_replace_trunc := sd_value_has_one_use(dag, n0);
                xl_cmb_combine_to1(c, n, ext_load);
                if no_replace_trunc {
                    if dag.n_opc[ln0] != ISD.DELETED_NODE {
                        xl_ext_rauw(c, .{ln0, 1}, .{ext_load.node, 1});
                        if dag.n_opc[ln0] != ISD.DELETED_NODE xl_cmb_delete_unused(c, ln0);
                    }
                } else if dag.n_opc[ln0] != ISD.DELETED_NODE {
                    saved := dag.cur_order; dag.cur_order = dag.n_order[ln0];
                    trunc := sd_get_node(dag, ISD.TRUNCATE, sd_vt(dag, n0), ext_load);
                    dag.cur_order = saved;
                    xl_cmb_combine_to2(c, ln0, trunc, .{ext_load.node, 1});
                }
                return .{n, 0};   // Return N so it doesn't get rechecked!
            }
        }
    }
    // fold (aext (zextload x)) -> (aext (truncate (zextload x))) and the sextload / extload forms
    if sd_vopc(dag, n0) == ISD.LOAD && n0.res == 0 && sd_load_ext_type(dag, n0.node) != ISD.NON_EXTLOAD &&
       sd_indexed_mode(dag, n0.node) == ISD.UNINDEXED && sd_value_has_one_use(dag, n0) {
        ln0 := n0.node;
        ext_type := sd_load_ext_type(dag, ln0);
        mem_vt := dag.n_mem_vt[ln0];
        if !c.legal_operations || xl_is_load_legal(st, ext_type, vt, mem_vt) {
            ext_load := sd_get_ext_load(dag, ext_type, vt, sd_op(dag, ln0, 0), sd_op(dag, ln0, 1), mem_vt, dag.n_mmo[ln0]);
            xl_cmb_combine_to1(c, n, ext_load);
            if dag.n_opc[ln0] != ISD.DELETED_NODE {
                xl_ext_rauw(c, .{ln0, 1}, .{ext_load.node, 1});
                if dag.n_opc[ln0] != ISD.DELETED_NODE xl_cmb_delete_unused(c, ln0);
            }
            return .{n, 0};   // Return N so it doesn't get rechecked!
        }
    }
    if o0 == ISD.SETCC {
        // (the vector forms: not ported)
        // aext(setcc x,y,cc) -> select_cc x, y, 1, 0, cc
        scc := xl_simplify_select_cc(c, sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1), sd_get_constant(dag, 1, vt), sd_get_constant(dag, 0, vt),
                                     sd_cond_code(dag, sd_op(dag, n0.node, 2)), true);
        if !sd_is_null(scc) return scc;
    }
    r = xl_widen_ctpop(c, n);
    if !sd_is_null(r) return r;
    r = xl_try_to_fold_extend_select_load(c, n);
    if !sd_is_null(r) return r;
    return SD_NULL;
}
