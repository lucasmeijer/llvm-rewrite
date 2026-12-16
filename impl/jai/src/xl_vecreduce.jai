// llvm.experimental.cttz.elts and integer min/max reductions for SSE2.
// Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp (visitIntrinsicCall experimental_cttz_elts),
// TargetLowering.cpp (expandCttzElts, getLegalMaskAndStepVector, expandIntMINMAX's vector fallback),
// TargetLoweringBase.cpp (getBitWidthForCttzElements) and X86ISelLowering.cpp (LowerMINMAX_REDUCE ->
// LowerVECREDUCE with scalarization of the last pair; LowerMINMAX's narrowing needs known bits and is skipped:
// it only picks a cheaper instruction).

sdb_visit_cttz_elts :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    o := sdb_get_value(b, call_arg(i, 0));
    sdb_cur_loc(b);
    op_vt := sd_vt(dag, o);
    ret_vt := sd_value_type(vtype(i));
    zero_is_poison := !is_null_value(call_arg(i, 1));
    if mvt_vector_element_type(op_vt) != .i1 {
        i1vt := mvt_get_vector_vt(.i1, mvt_vector_num_elements(op_vt));
        o = sd_get_setcc(dag, i1vt, o, sd_get_constant(dag, 0, op_vt), ISD.SETNE);
    }
    sdb_set_value(b, i, sd_get_node(dag, ifx zero_is_poison then cast(u32) ISD.CTTZ_ELTS_ZERO_POISON else ISD.CTTZ_ELTS, ret_vt, o));
}

// TargetLoweringBase::getBitWidthForCttzElements (fixed-length vectors)
xl_bit_width_for_cttz_elements :: (ret_bits: u32, ne: u64, zero_is_poison: bool) -> u32 {
    v := ne;
    if zero_is_poison v -= 1;
    active: u32 = 0; while active < 64 && (v >> active) != 0 active += 1;
    w := min(ret_bits, active);
    c: u32 = 1; while c < w c <<= 1;   // bit_ceil
    return max(c, 8);
}

// TargetLowering::expandCttzElts (with getLegalMaskAndStepVector for legal or promoted step vectors)
xl_expand_cttz_elts :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    mask := sd_op(dag, n, 0);
    mask_vt := sd_vt(dag, mask);
    ne := mvt_vector_num_elements(mask_vt);
    zero_is_poison := sd_opc(dag, n) == ISD.CTTZ_ELTS_ZERO_POISON;
    ew := xl_bit_width_for_cttz_elements(64, ne, zero_is_poison);   // getVectorIdxTy = i64
    ew = max(ew, mvt_size_in_bits(mvt_vector_element_type(mask_vt)));
    step_vec_vt := mvt_get_vector_vt(mvt_get_integer_vt(ew), ne);
    a := xl_type_action_mvt(st, step_vec_vt);
    if a == TA_PROMOTE_INTEGER step_vec_vt = xl_type_to_transform_to_mvt(st, step_vec_vt);
    else if a != TA_LEGAL xl_fatal(tprint("unsupported: cttz.elts with a % step vector that needs widening/splitting", mvt_name(step_vec_vt)));
    step_ne := mvt_vector_num_elements(step_vec_vt);
    step_vt := mvt_vector_element_type(step_vec_vt);
    ops := NewArray(step_ne, SDValue,, allocator = temp);
    for k: 0..step_ne - 1 ops[k] = sd_get_constant(dag, cast(u64) k, step_vt);
    step_vec := sd_get_build_vector(dag, step_vec_vt, ops);   // getStepVector
    if xl_type_action_mvt(st, step_vt) == TA_PROMOTE_INTEGER step_vt = xl_type_to_transform_to_mvt(st, step_vt);
    vl := sd_get_constant(dag, cast(u64) ne, step_vt);
    splat_vl := sd_get_splat_build_vector(dag, step_vec_vt, sd_get_constant(dag, cast(u64) ne, mvt_vector_element_type(step_vec_vt)));
    step_vec = sd_get_node(dag, ISD.SUB, step_vec_vt, splat_vl, step_vec);
    zeroes := sd_get_constant(dag, 0, step_vec_vt);
    sel := sd_get_node(dag, ISD.VSELECT, step_vec_vt, mask, step_vec, zeroes);
    mx := sd_get_node(dag, ISD.VECREDUCE_UMAX, mvt_vector_element_type(step_vec_vt), sel);
    sub := sd_get_node(dag, ISD.SUB, step_vt, vl, sd_get_zext_or_trunc(dag, mx, step_vt));
    return sd_get_zext_or_trunc(dag, sub, vt);
}

xl_vecreduce_base_opcode :: (opc: u32) -> u32 {
    if opc == {
        case ISD.VECREDUCE_UMAX; return ISD.UMAX;
        case ISD.VECREDUCE_UMIN; return ISD.UMIN;
        case ISD.VECREDUCE_SMAX; return ISD.SMAX;
        case ISD.VECREDUCE_SMIN; return ISD.SMIN;
        case ISD.VECREDUCE_ADD; return ISD.ADD;
        case ISD.VECREDUCE_MUL; return ISD.MUL;
        case ISD.VECREDUCE_AND; return ISD.AND;
        case ISD.VECREDUCE_OR; return ISD.OR;
        case ISD.VECREDUCE_XOR; return ISD.XOR;
    }
    xl_fatal(tprint("unsupported: % reduction", isd_node_name(opc)));
    return 0;
}

// LowerMINMAX_REDUCE (no SSE4.1 PHMINPOS) -> LowerVECREDUCE(AllowScalarization = !AVX512)
xl_lower_vecreduce_minmax :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    if st_hasSSE41(st) xl_fatal("unsupported: SSE4.1 min/max reductions (PHMINPOS)");
    return xl_lower_vecreduce(dag, st, op, !st_hasAVX512(st));
}

// LowerVECREDUCE (VECREDUCE_AND/OR/XOR/MUL with AllowScalarization = true)
xl_lower_vecreduce :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue, allow_scalarization: bool) -> SDValue {
    n := op.node;
    bin := xl_vecreduce_base_opcode(sd_opc(dag, n));
    ext_vt := sd_node_vt(dag, n, 0);
    src := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, src);
    sne := mvt_vector_num_elements(src_vt);
    if mvt_vector_element_type(src_vt) != ext_vt || mvt_size_in_bits(src_vt) < 128 || (sne & (sne - 1)) != 0 return SD_NULL;
    if mvt_size_in_bits(src_vt) > 128 xl_fatal("unsupported: reductions of vectors wider than 128 bits");
    ne := sne;
    while ne != 1 {
        if ne == 2 && allow_scalarization && !xl_is_operation_legal(st, bin, src_vt) && xl_is_type_legal(st, ext_vt)
            return sd_get_node(dag, bin, ext_vt, sd_get_extract_vector_elt(dag, ext_vt, src, 0), sd_get_extract_vector_elt(dag, ext_vt, src, 1));
        // (isIdentityElement / peekThroughDemandedElts: not ported; the shuffle + binop is always correct)
        m := NewArray(sne, s32,, allocator = temp);
        for k: 0..sne - 1 m[k] = -1;
        for k: 0..ne / 2 - 1 m[k] = cast(s32) (ne / 2 + k);
        hi := sd_get_vector_shuffle(dag, src_vt, src, sd_get_undef(dag, src_vt), m);
        src = sd_get_node(dag, bin, src_vt, src, hi);
        ne /= 2;
    }
    return sd_get_extract_vector_elt(dag, ext_vt, src, 0);
}

// expandIntMINMAX for vectors: select(setcc(a, b, cc), a, b) as a VSELECT (VSELECT is Custom for SSE2 types)
xl_expand_vector_int_minmax :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if !xl_is_operation_legal_or_custom(st, ISD.VSELECT, vt) xl_fatal(tprint("unsupported: unrolling vector % of %", isd_node_name(opc), mvt_name(vt)));
    a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
    cc: u32;
    if opc == {
        case ISD.SMAX; cc = ISD.SETGT; case ISD.SMIN; cc = ISD.SETLT;
        case ISD.UMAX; cc = ISD.SETUGT; case ISD.UMIN; cc = ISD.SETULT;
    }
    c := sd_get_setcc(dag, xl_vector_setcc_result_type(vt), a, b, cc);
    return sd_get_node(dag, ISD.VSELECT, vt, c, a, b);
}

// visitVectorReduce, the integer reductions (the FP ones fail loudly)
sdb_visit_vector_reduce :: (b: *Sd_Builder, i: Value_Id, opc: u32) {
    dag := *b.dag;
    o := sdb_get_value(b, call_arg(i, 0));
    sdb_cur_loc(b);
    sdb_set_value(b, i, sd_get_node(dag, opc, sd_value_type(vtype(i)), o));
}

// TargetLowering::expandVecReduce, the final fallback only (no halving or widening shuffle tree first): extract the
// elements and combine them in order with the scalar operation
xl_expand_vecreduce :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    bin := xl_vecreduce_base_opcode(sd_opc(dag, n));
    src := sd_op(dag, n, 0);
    vt := sd_vt(dag, src);
    evt := mvt_vector_element_type(vt);
    ne := mvt_vector_num_elements(vt);
    res := sd_get_extract_vector_elt(dag, evt, src, 0);
    for k: 1..ne - 1 res = sd_get_node(dag, bin, evt, res, sd_get_extract_vector_elt(dag, evt, src, cast(u64) k));
    rvt := sd_node_vt(dag, n, 0);
    if rvt != evt res = sd_get_node(dag, ISD.ANY_EXTEND, rvt, res);
    return res;
}

// SelectionDAG::getIdentityElement for the integer reduction base opcodes
xl_vecreduce_identity :: (dag: *Sel_Dag, bin: u32, evt: MVT) -> SDValue {
    bits := mvt_size_in_bits(evt);
    all: u64 = ifx bits >= 64 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << bits) - 1;
    sign: u64 = (cast(u64) 1) << (bits - 1);
    v: u64;
    if bin == {
        case ISD.ADD; #through; case ISD.OR; #through; case ISD.XOR; #through; case ISD.UMAX; v = 0;
        case ISD.MUL; v = 1;
        case ISD.AND; #through; case ISD.UMIN; v = all;
        case ISD.SMAX; v = sign;
        case ISD.SMIN; v = all >> 1;
        case; xl_fatal("no identity element");
    }
    return sd_get_constant(dag, v, evt);
}

// WidenVecOp_VECREDUCE (fixed-length, no VP reductions on x86): pad the widened lanes with the identity element
xl_widen_vecop_vecreduce :: (dag: *Sel_Dag, n: u32, wide: SDValue, orig_ne: u32) -> SDValue {
    opc := sd_opc(dag, n);
    wvt := sd_vt(dag, wide);
    evt := mvt_vector_element_type(wvt);
    neutral := xl_vecreduce_identity(dag, xl_vecreduce_base_opcode(opc), evt);
    op := wide;
    for k: orig_ne..mvt_vector_num_elements(wvt) - 1
        op = sd_get_node(dag, ISD.INSERT_VECTOR_ELT, wvt, op, neutral, sd_get_vector_idx_constant(dag, cast(u64) k));
    return sd_get_node_flags(dag, opc, sd_node_vt(dag, n, 0), .[op], dag.n_flags[n]);
}
