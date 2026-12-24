// DAGCombiner::visitBITCAST: constant folding, bitcast chains, logic ops of free bitcasts, bitcast loads,
// foldBitcastedFPLogic, fneg/fabs/fcopysign as integer logic, scalar_to_vector as any_extend and double bitcasts
// around shuffles. The X86 target combine (combineBitcast) runs after it from xl_combine_x86.jai.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitBITCAST, foldBitcastedFPLogic) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (FoldConstantBuildVector, the BITCAST constant folds of getNode).
//
// Not ported: the ppc_fp128 forms (no such type on x86) and bitconvert(build_pair(ld, ld)) ->
// CombineConsecutiveLoads.

// getNode's constant folding of (bitcast C): Constant <-> ConstantFP of the same width (f32 / f64 / i32 / i64 here)
xl_fold_bitcast_constant :: (dag: *Sel_Dag, vt: MVT, n0: SDValue) -> SDValue {
    o := sd_vopc(dag, n0);
    svt := sd_vt(dag, n0);
    if mvt_size_in_bits(svt) != mvt_size_in_bits(vt) || mvt_is_vector(vt) return SD_NULL;
    if o == ISD.Constant && (vt == .f32 || vt == .f64) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;
        return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(vt), .[dag.n_aux[n0.node] & xl_db_mask(cast(s64) mvt_size_in_bits(vt))]), vt);
    }
    if o == ISD.ConstantFP && mvt_is_integer(vt) && (svt == .f32 || svt == .f64) {
        return sd_get_constant(dag, xl_const_bits(dag, n0) & xl_db_mask(cast(s64) mvt_size_in_bits(vt)), vt);
    }
    return SD_NULL;
}

// SelectionDAG::FoldConstantBuildVector (the same-width element conversion and integer regrouping)
xl_fold_constant_build_vector :: (dag: *Sel_Dag, bv: SDValue, dst_elt: MVT) -> SDValue {
    src_elt := mvt_vector_element_type(sd_vt(dag, bv));
    if src_elt == dst_elt return bv;
    src_bits := mvt_size_in_bits(src_elt);
    dst_bits := mvt_size_in_bits(dst_elt);
    ne := cast(s64) mvt_vector_num_elements(sd_vt(dag, bv));
    if src_bits == dst_bits {
        ops := NewArray(ne, SDValue,, allocator = temp);
        for i: 0..ne - 1 {
            op := sd_op(dag, bv.node, cast(u32) i);
            // If the vector element type is not legal, the BUILD_VECTOR operands are promoted and implicitly
            // truncated. Make that explicit here.
            if sd_vt(dag, op) != src_elt op = sd_get_node(dag, ISD.TRUNCATE, src_elt, op);
            if sd_is_undef(dag, op) { ops[i] = sd_get_undef(dag, dst_elt); continue; }
            f := xl_fold_bitcast_constant(dag, dst_elt, op);
            if sd_is_null(f) return SD_NULL;   // (getBitcast of a constant folds in getNode; f16/f80/... do not here)
            ops[i] = f;
        }
        vt := mvt_get_vector_vt(dst_elt, cast(u32) ne);
        if vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
        return sd_get_build_vector(dag, vt, ops);
    }
    // Growing or shrinking the elements: go through integers of the same size first.
    if mvt_is_floating_point(src_elt) {
        tmp := xl_fold_constant_build_vector(dag, bv, mvt_get_integer_vt(src_bits));
        if sd_is_null(tmp) return SD_NULL;
        return xl_fold_constant_build_vector(dag, tmp, dst_elt);
    }
    if mvt_is_floating_point(dst_elt) {
        tmp := xl_fold_constant_build_vector(dag, bv, mvt_get_integer_vt(dst_bits));
        if sd_is_null(tmp) return SD_NULL;
        return xl_fold_constant_build_vector(dag, tmp, dst_elt);
    }
    // Both integers of differing widths: regroup the raw bits (BuildVectorSDNode::getConstantRawBits).
    if dst_bits > 64 return SD_NULL;
    ok, undefs, elts := xl_get_target_constant_bits(dag, bv, cast(s64) dst_bits, true, false);
    if !ok return SD_NULL;
    total := cast(s64) mvt_size_in_bits(sd_vt(dag, bv)) / cast(s64) dst_bits;
    vt := mvt_get_vector_vt(dst_elt, cast(u32) total);
    if vt == .INVALID_SIMPLE_VALUE_TYPE return SD_NULL;
    ops := NewArray(total, SDValue,, allocator = temp);
    for i: 0..total - 1 ops[i] = ifx undefs & xl_bit(i) then sd_get_undef(dag, dst_elt) else sd_get_constant(dag, elts[i], dst_elt);
    return sd_get_build_vector(dag, vt, ops);
}

// visitBITCAST
xl_visit_bitcast :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if sd_is_undef(dag, n0) return sd_get_undef(dag, vt);
    n0vt := sd_vt(dag, n0);
    o0 := sd_vopc(dag, n0);

    // If the input is a BUILD_VECTOR with all constant elements, fold this now: before legalize types, or before
    // legalize ops when both types are integer and the scalar type is legal.
    if mvt_is_vector(vt) && (!c.legal_types || (!c.legal_operations && mvt_is_integer(vt) && mvt_is_integer(n0vt) &&
                                                xl_is_type_legal(st, mvt_vector_element_type(vt)))) &&
       o0 == ISD.BUILD_VECTOR && sd_has_one_use(dag, n0.node) && xl_bv_is_constant(dag, n0) {
        r := xl_fold_constant_build_vector(dag, n0, mvt_vector_element_type(vt));
        if !sd_is_null(r) return r;
    }
    // If the input is a constant, let getNode fold it.
    if o0 == ISD.Constant || o0 == ISD.ConstantFP {
        if !c.legal_operations ||
           (o0 == ISD.Constant && mvt_is_floating_point(vt) && !mvt_is_vector(vt) && xl_is_operation_legal(st, ISD.ConstantFP, vt)) ||
           (o0 == ISD.ConstantFP && mvt_is_integer(vt) && !mvt_is_vector(vt) && xl_is_operation_legal(st, ISD.Constant, vt)) {
            r := xl_fold_bitcast_constant(dag, vt, n0);
            if !sd_is_null(r) && r.node != n return r;
        }
    }
    // (conv (conv x, t1), t2) -> (conv x, t2)
    if o0 == ISD.BITCAST return sd_get_bitcast(dag, vt, sd_op(dag, n0.node, 0));

    // fold (conv (logicop (conv x), (c))) -> (logicop x, (conv c)) iff the current bitwise logicop type isn't legal
    if (o0 == ISD.AND || o0 == ISD.OR || o0 == ISD.XOR) && mvt_is_integer(vt) && !xl_is_type_legal(st, sd_vt(dag, sd_op(dag, n0.node, 0))) {
        is_free :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> bool {
            return (sd_vopc(dag, v) == ISD.BITCAST && sd_vt(dag, sd_op(dag, v.node, 0)) == vt) ||
                   (xl_bv_is_constant_int(dag, v) && sd_has_one_use(dag, v.node));
        }
        a := sd_op(dag, n0.node, 0); b := sd_op(dag, n0.node, 1);
        if is_free(dag, a, vt) && is_free(dag, b, vt)
            return sd_get_node(dag, o0, vt, sd_get_bitcast(dag, vt, a), sd_get_bitcast(dag, vt, b));
    }

    // fold (conv (load x)) -> (load (conv*)x); fold (conv (freeze (load x))) -> (freeze (load (conv*)x)), if the
    // resultant load doesn't need a higher alignment than the original
    cast_load :: (c: *Xl_Combiner, n: u32, vt: MVT, n0_in: SDValue) -> SDValue {
        dag := c.dag; st := c.st;
        v := n0_in;
        // Peek through scalar_to_vector if the scalar is same size as VT - often a leftover from legalization.
        if sd_vopc(dag, v) == ISD.SCALAR_TO_VECTOR && sd_value_has_one_use(dag, v) &&
           mvt_size_in_bits(sd_vt(dag, sd_op(dag, v.node, 0))) == mvt_size_in_bits(vt) v = sd_op(dag, v.node, 0);
        if sd_vopc(dag, v) == ISD.AssertNoFPClass v = sd_op(dag, v.node, 0);
        if !(sd_vopc(dag, v) == ISD.LOAD && v.res == 0 && sd_load_ext_type(dag, v.node) == ISD.NON_EXTLOAD && sd_indexed_mode(dag, v.node) == ISD.UNINDEXED) ||
           !sd_value_has_one_use(dag, v) return SD_NULL;
        ln0 := v.node;
        // (hasBigEndianPartOrdering: never on x86.) If the load is volatile, only change the load type if the
        // resulting load is legal.
        if (c.legal_operations || !xl_mmo_is_simple(dag, ln0)) && !xl_is_operation_legal(st, ISD.LOAD, vt) return SD_NULL;
        if !xl_x86_is_load_bitcast_beneficial(st, sd_vt(dag, v), vt, sd_mmo(dag, ln0)) return SD_NULL;
        mmo := dag.n_mmo[ln0];
        // If the range metadata type does not match the new memory operation type, remove the range metadata.
        if sd_mmo(dag, ln0).ranges != NONE &&
           (mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, v))) != mvt_size_in_bits(mvt_scalar_type(vt)) || !mvt_is_integer(vt)) {
            m := sd_mmo(dag, ln0).*;
            m.ranges = NONE;
            mmo = sd_new_mmo(dag, m);
            dag.n_mmo[ln0] = mmo;   // (LN0->getMemOperand()->clearRanges(): the MMO is shared)
        }
        load := sd_get_load(dag, vt, sd_op(dag, ln0, 0), sd_op(dag, ln0, 1), mmo);
        mark := dag.deleted_log.count;
        sd_replace_all_uses_with(dag, .{ln0, 1}, .{load.node, 1});
        for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
        return load;
    }
    {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n];   // SDLoc(N)
        nl := cast_load(c, n, vt, n0);
        dag.cur_order = saved;
        if !sd_is_null(nl) return nl;
    }
    if o0 == ISD.FREEZE && sd_value_has_one_use(dag, n0) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n];
        nl := cast_load(c, n, vt, sd_op(dag, n0.node, 0));
        dag.cur_order = saved;
        if !sd_is_null(nl) return sd_get_node(dag, ISD.FREEZE, vt, nl);
    }

    r := xl_fold_bitcasted_fp_logic(c, n);
    if !sd_is_null(r) return r;

    // fold (bitconvert (fneg x)) -> (xor (bitconvert x), signbit)
    // fold (bitconvert (fabs x)) -> (and (bitconvert x), (not signbit))
    // (isFNegFree / isFAbsFree are false on x86.) This often reduces constant pool loads.
    if (o0 == ISD.FNEG || o0 == ISD.FABS) && sd_has_one_use(dag, n0.node) && mvt_is_integer(vt) && !mvt_is_vector(vt) && !mvt_is_vector(n0vt) &&
       mvt_size_in_bits(vt) <= 64 {
        new_conv := sd_get_bitcast(dag, vt, sd_op(dag, n0.node, 0));
        xl_cmb_add(c, new_conv.node);
        bits := mvt_size_in_bits(vt);
        sign := (cast(u64) 1) << (bits - 1);
        if o0 == ISD.FNEG return sd_get_node(dag, ISD.XOR, vt, new_conv, sd_get_constant(dag, sign, vt));
        return sd_get_node(dag, ISD.AND, vt, new_conv, sd_get_constant(dag, ~sign & xl_db_mask(cast(s64) bits), vt));
    }

    // fold (bitconvert (fcopysign cst, x)) -> (or (and (bitconvert x), sign), (and cst, (not sign)))
    if o0 == ISD.FCOPYSIGN && sd_has_one_use(dag, n0.node) && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.ConstantFP &&
       mvt_is_integer(vt) && !mvt_is_vector(vt) && mvt_size_in_bits(vt) <= 64 {
        orig_x_width := mvt_size_in_bits(sd_vt(dag, sd_op(dag, n0.node, 1)));
        int_x_vt := mvt_get_integer_vt(orig_x_width);
        if int_x_vt != .INVALID_SIMPLE_VALUE_TYPE && (!c.legal_types || xl_is_type_legal(st, int_x_vt)) {   // (DAGCombiner::isTypeLegal)
            x := sd_get_bitcast(dag, int_x_vt, sd_op(dag, n0.node, 1));
            xl_cmb_add(c, x.node);
            // If X has a different width than the result/lhs, sext it or truncate it.
            vt_width := mvt_size_in_bits(vt);
            if orig_x_width < vt_width {
                x = sd_get_node(dag, ISD.SIGN_EXTEND, vt, x);
                xl_cmb_add(c, x.node);
            } else if orig_x_width > vt_width {
                // To get the sign bit in the right place, we have to shift it right before truncating.
                x = sd_get_node(dag, ISD.SRL, sd_vt(dag, x), x, sd_get_constant(dag, cast(u64) (orig_x_width - vt_width), sd_vt(dag, x)));
                xl_cmb_add(c, x.node);
                x = sd_get_node(dag, ISD.TRUNCATE, vt, x);
                xl_cmb_add(c, x.node);
            }
            sign := (cast(u64) 1) << (vt_width - 1);
            x = sd_get_node(dag, ISD.AND, vt, x, sd_get_constant(dag, sign, vt));
            xl_cmb_add(c, x.node);
            cst := sd_get_bitcast(dag, vt, sd_op(dag, n0.node, 0));
            f := xl_fold_bitcast_constant(dag, vt, sd_op(dag, n0.node, 0));
            if !sd_is_null(f) cst = f;
            cst = sd_get_node(dag, ISD.AND, vt, cst, sd_get_constant(dag, ~sign & xl_db_mask(cast(s64) vt_width), vt));
            xl_cmb_add(c, cst.node);
            return sd_get_node(dag, ISD.OR, vt, x, cst);
        }
    }

    // (bitconvert(build_pair(ld, ld)) -> ld: CombineConsecutiveLoads, not ported)

    // int_vt (bitcast (vec_vt (scalar_to_vector elt_vt:x))) => int_vt (any_extend elt_vt:x)
    if o0 == ISD.SCALAR_TO_VECTOR && mvt_is_scalar_integer(vt) {
        src := sd_op(dag, n0.node, 0);
        if mvt_is_scalar_integer(sd_vt(dag, src)) return sd_get_node(dag, ISD.ANY_EXTEND, vt, src);
    }

    // Remove double bitcasts from shuffles: bitcast(shuffle(bitcast(s0),bitcast(s1))) -> shuffle(s0,s1)
    if c.level < .AfterLegalizeDAG && xl_is_type_legal(st, vt) && mvt_is_vector(vt) && o0 == ISD.VECTOR_SHUFFLE && sd_value_has_one_use(dag, n0) &&
       mvt_vector_num_elements(vt) >= mvt_vector_num_elements(n0vt) && mvt_vector_num_elements(vt) % mvt_vector_num_elements(n0vt) == 0 {
        peek :: (dag: *Sel_Dag, op: SDValue, vt: MVT) -> SDValue {
            if sd_vopc(dag, op) == ISD.BITCAST && sd_vt(dag, sd_op(dag, op.node, 0)) == vt return sd_op(dag, op.node, 0);
            if sd_is_undef(dag, op) || xl_is_any_constant_build_vector(dag, op) return sd_get_bitcast(dag, vt, op);
            return SD_NULL;
        }
        sv0 := peek(dag, sd_op(dag, n0.node, 0), vt);
        sv1 := peek(dag, sd_op(dag, n0.node, 1), vt);
        if sd_is_null(sv0) || sd_is_null(sv1) return SD_NULL;
        scale := cast(s64) (mvt_vector_num_elements(vt) / mvt_vector_num_elements(n0vt));
        new_mask: [..] s32; new_mask.allocator = temp;
        for sd_shuffle_mask(dag, n0.node) for i: 0..scale - 1 array_add(*new_mask, ifx it < 0 then -1 else cast(s32) (it * scale + i));
        ls := xl_build_legal_vector_shuffle(c, vt, sv0, sv1, new_mask);
        if !sd_is_null(ls) return ls;
    }
    return SD_NULL;
}

// BuildVectorSDNode::isConstant: every operand is a Constant, ConstantFP or undef
xl_bv_is_constant :: (dag: *Sel_Dag, v: SDValue) -> bool {
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        o := sd_vopc(dag, sd_op(dag, v.node, cast(u32) i));
        if o != ISD.Constant && o != ISD.ConstantFP && o != ISD.UNDEF && o != ISD.POISON return false;
    }
    return true;
}
// ISD::isBuildVectorOfConstantSDNodes
xl_bv_is_constant_int :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR return false;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        o := sd_vopc(dag, sd_op(dag, v.node, cast(u32) i));
        if o != ISD.Constant && o != ISD.UNDEF && o != ISD.POISON return false;
    }
    return true;
}

// foldBitcastedFPLogic: (bitcast int (and/xor/or (bitcast fp X to int), signmask) to fp) -> fabs / fneg / fneg(fabs)
xl_fold_bitcasted_fp_logic :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0);
    source_vt := sd_vt(dag, n0);
    if !mvt_is_floating_point(vt) return SD_NULL;
    if mvt_size_in_bits(mvt_scalar_type(vt)) != mvt_size_in_bits(mvt_scalar_type(source_vt)) return SD_NULL;
    bits := mvt_size_in_bits(mvt_scalar_type(source_vt));
    if bits > 64 return SD_NULL;
    sign := (cast(u64) 1) << (bits - 1);
    fp_opc: u32; sign_mask: u64;
    o0 := sd_vopc(dag, n0);
    if o0 == ISD.AND { fp_opc = ISD.FABS; sign_mask = ~sign & xl_db_mask(cast(s64) bits); }
    else if o0 == ISD.XOR { fp_opc = ISD.FNEG; sign_mask = sign; }
    else if o0 == ISD.OR { fp_opc = ISD.FABS; sign_mask = sign; }
    else return SD_NULL;
    if c.legal_operations && !xl_is_operation_legal(st, fp_opc, vt) return SD_NULL;
    // IsBitCastOrFree: a bitcast from VT (isFAbsFree / isFNegFree are false on x86)
    logic_op0 := sd_op(dag, n0.node, 0);
    l1 := sd_op(dag, n0.node, 1);
    // isConstOrConstSplat(.., AllowUndefs = true)
    cval: u64; have := false;
    if sd_vopc(dag, l1) == ISD.Constant { cval = dag.n_aux[l1.node]; have = true; }
    else if sd_vopc(dag, l1) == ISD.BUILD_VECTOR {
        s := sd_build_vector_splat_value(dag, l1.node, null);
        if !sd_is_null(s) && sd_vopc(dag, s) == ISD.Constant { cval = dag.n_aux[s.node]; have = true; }
    }
    if have && (cval & xl_db_mask(cast(s64) bits)) == sign_mask && sd_vopc(dag, logic_op0) == ISD.BITCAST && sd_vt(dag, sd_op(dag, logic_op0.node, 0)) == vt {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(N)
        cast_op0 := sd_get_node(dag, ISD.BITCAST, vt, logic_op0);
        fp_op := sd_get_node(dag, fp_opc, vt, cast_op0);
        if o0 == ISD.OR return sd_get_node(dag, ISD.FNEG, vt, fp_op);
        return fp_op;
    }
    return SD_NULL;
}
