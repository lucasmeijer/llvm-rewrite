// SelectionDAGBuilder::visitIntrinsicCall (llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp) and the memory
// intrinsic lowering of SelectionDAG.cpp: getMemcpy / getMemmove / getMemset with getMemcpyLoadsAndStores,
// getMemmoveLoadsAndStores, getMemsetStores, getMemsetValue, getMemsetStringVal, isMemSrcFromConstant,
// InferPtrAlign; TargetLowering::findOptimalMemOpLowering (TargetLowering.cpp); X86TargetLowering::
// getOptimalMemOpType / isMemoryAccessFast / allowsMisalignedMemoryAccesses (X86ISelLoweringCall.cpp);
// X86SelectionDAGInfo::EmitTargetCodeForMemcpy / EmitTargetCodeForMemset (X86SelectionDAGInfo.cpp: REP MOVS /
// REP STOS for constant sizes up to the inline threshold).
//
// Intrinsics not listed in sdb_visit_intrinsic_call fail loudly.

// ---------------------------------------------------------------- dispatch

SDM_IID_RETURNADDRESS :: #run iid_by_name("llvm.returnaddress");
SDM_IID_FRAMEADDRESS :: #run iid_by_name("llvm.frameaddress");
SDM_IID_PREFETCH :: #run iid_by_name("llvm.prefetch");

sdb_visit_intrinsic_call :: (b: *Sd_Builder, i: Value_Id, iid: Intrinsic_Id) {
    dag := *b.dag;
    if iid == {
      case IID_MEMCPY; #through;
      case IID_MEMCPY_INLINE;
        dst := sdb_get_value(b, call_arg(i, 0));
        src := sdb_get_value(b, call_arg(i, 1));
        size := sdb_get_value(b, call_arg(i, 2));
        sdb_cur_loc(b);
        dst_align := max(lmi_dest_align(i), 1);
        src_align := max(lmi_src_align(i), 1);
        is_vol := lmi_is_volatile(i);
        root := ifx is_vol then sdb_get_root(b) else sdb_get_memory_root(b);
        sdb_cur_loc(b);
        mc := sdb_get_memcpy(b, root, dst, src, size, dst_align, src_align, is_vol, iid == IID_MEMCPY_INLINE,
                            call_arg(i, 0), call_arg(i, 1));
        dag.root = mc;   // updateDAGForMaybeTailCall (no tail calls at -O0)
      case IID_MEMMOVE;
        dst := sdb_get_value(b, call_arg(i, 0));
        src := sdb_get_value(b, call_arg(i, 1));
        size := sdb_get_value(b, call_arg(i, 2));
        sdb_cur_loc(b);
        is_vol := lmi_is_volatile(i);
        root := ifx is_vol then sdb_get_root(b) else sdb_get_memory_root(b);
        sdb_cur_loc(b);
        dag.root = sdb_get_memmove(b, root, dst, src, size, max(lmi_dest_align(i), 1), max(lmi_src_align(i), 1), is_vol,
                                  call_arg(i, 0), call_arg(i, 1));
      case IID_MEMSET; #through;
      case IID_MEMSET_INLINE;
        dst := sdb_get_value(b, call_arg(i, 0));
        val := sdb_get_value(b, call_arg(i, 1));
        size := sdb_get_value(b, call_arg(i, 2));
        sdb_cur_loc(b);
        is_vol := lmi_is_volatile(i);
        root := ifx is_vol then sdb_get_root(b) else sdb_get_memory_root(b);
        sdb_cur_loc(b);
        dag.root = sdb_get_memset(b, root, dst, val, size, max(lmi_dest_align(i), 1), is_vol, iid == IID_MEMSET_INLINE,
                                 call_arg(i, 0));

      case SDB_IID_EH_TYPEID_FOR;
        // the type id of the typeinfo in this function's EH tables (sd_eh.jai / mi_eh.jai)
        tid := mf_eh_type_id_for(mf_eh_clause_global(call_arg(i, 0)));
        sdb_set_value(b, i, sd_get_constant(dag, tid, .i32));
        return;
      case SDB_IID_VASTART; sdb_visit_va_start(b, i); return;
      case SDB_IID_VAEND;   sdb_visit_va_end(b, i); return;
      case SDB_IID_VACOPY;  sdb_visit_va_copy(b, i); return;

      case IID_LIFETIME_START; #through;
      case IID_LIFETIME_END;
        // Stack coloring is not enabled at -O0: discard the region information. At -O1+ LIFETIME_START/END nodes of
        // static allocas feed StackColoring (ms_stack_coloring.jai). -jai-isel-o0 keeps the old behaviour.
        if llc_opts.opt_level == 0 || mi_llc.isel_o0 return;
        obj := call_arg(i, 0);
        fi_found, fi := table_find(*b.fli.static_alloca_map, obj);
        if !fi_found return;
        root := sdb_get_root(b);
        sdb_cur_loc(b);
        opc := cast(u32) (ifx iid == IID_LIFETIME_START then ISD.LIFETIME_START else ISD.LIFETIME_END);
        dag.root = sd_get_node(dag, opc, .Other, root, sd_get_frame_index(dag, fi, .i64, true));
        return;
      case IID_ASSUME; #through;
      case IID_EXPERIMENTAL_NOALIAS_SCOPE_DECL; #through;
      case IID_VAR_ANNOTATION; #through;
      case IID_SIDEEFFECT; #through;
      case IID_DONOTHING; #through;
      case IID_INVARIANT_END;
        return;
      case IID_DBG_DECLARE; #through;
      case IID_DBG_VALUE; #through;
      case IID_DBG_ASSIGN; #through;
      case IID_DBG_LABEL;
        return;   // debug info is not emitted by this backend yet (SelectionDAG dbg values are not ported)
      case IID_INVARIANT_START;
        sdb_set_value(b, i, sd_get_undef(dag, sd_value_type(vtype(i))));
      case IID_EXPECT; #through;
      case IID_EXPECT_WITH_PROBABILITY; #through;
      case IID_PTR_ANNOTATION; #through;
      case IID_LAUNDER_INVARIANT_GROUP; #through;
      case IID_STRIP_INVARIANT_GROUP; #through;
      case IID_THREADLOCAL_ADDRESS;
        sdb_set_value(b, i, sdb_get_value(b, call_arg(i, 0)));

      case IID_EXPERIMENTAL_CTTZ_ELTS; sdb_visit_cttz_elts(b, i);   // xl_vecreduce.jai
      case IID_EH_SJLJ_SETJMP; sdb_visit_eh_sjlj_setjmp(b, i);   // xl_sjlj.jai
      case IID_EH_SJLJ_LONGJMP; sdb_visit_eh_sjlj_longjmp(b, i);
      case IID_VECTOR_REDUCE_ADD; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_ADD);
      case IID_VECTOR_REDUCE_MUL; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_MUL);
      case IID_VECTOR_REDUCE_AND; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_AND);
      case IID_VECTOR_REDUCE_OR; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_OR);
      case IID_VECTOR_REDUCE_XOR; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_XOR);
      case IID_VECTOR_REDUCE_SMAX; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_SMAX);
      case IID_VECTOR_REDUCE_SMIN; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_SMIN);
      case IID_VECTOR_REDUCE_UMAX; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_UMAX);
      case IID_VECTOR_REDUCE_UMIN; sdb_visit_vector_reduce(b, i, ISD.VECREDUCE_UMIN);
      case IID_BITREVERSE; sdb_intrinsic_unary(b, i, ISD.BITREVERSE);
      case IID_BSWAP; sdb_intrinsic_unary(b, i, ISD.BSWAP);
      case IID_CTPOP; sdb_intrinsic_unary(b, i, ISD.CTPOP);
      case IID_CTTZ;
        sdb_intrinsic_unary(b, i, ifx is_null_value(call_arg(i, 1)) then cast(u32) ISD.CTTZ else ISD.CTTZ_ZERO_POISON);
      case IID_CTLZ;
        sdb_intrinsic_unary(b, i, ifx is_null_value(call_arg(i, 1)) then cast(u32) ISD.CTLZ else ISD.CTLZ_ZERO_POISON);
      case IID_ABS;
        sdb_intrinsic_unary(b, i, ifx is_null_value(call_arg(i, 1)) then cast(u32) ISD.ABS else ISD.ABS_MIN_POISON);
      case IID_FSHL; #through;
      case IID_FSHR;
        x := sdb_get_value(b, call_arg(i, 0));
        y := sdb_get_value(b, call_arg(i, 1));
        z := sdb_get_value(b, call_arg(i, 2));
        sdb_cur_loc(b);
        vt := sd_vt(dag, x);
        if x == y sdb_set_value(b, i, sd_get_node(dag, ifx iid == IID_FSHL then cast(u32) ISD.ROTL else ISD.ROTR, vt, x, z));
        else sdb_set_value(b, i, sd_get_node(dag, ifx iid == IID_FSHL then cast(u32) ISD.FSHL else ISD.FSHR, vt, x, y, z));
      case IID_FPTOSI_SAT; #through;
      case IID_FPTOUI_SAT;
        // fptosi_sat / fptoui_sat: FP_TO_[SU]INT_SAT with the saturation type = the result's scalar type
        x := sdb_get_value(b, call_arg(i, 0));
        sdb_cur_loc(b);
        rvt := sd_value_type(vtype(i));
        opc: u32 = ifx iid == IID_FPTOSI_SAT then cast(u32) ISD.FP_TO_SINT_SAT else ISD.FP_TO_UINT_SAT;
        sdb_set_value(b, i, sd_get_node(dag, opc, rvt, x, sd_get_value_type(dag, mvt_scalar_type(rvt))));
      case IID_SADD_SAT; sdb_intrinsic_binary(b, i, ISD.SADDSAT);
      case IID_UADD_SAT; sdb_intrinsic_binary(b, i, ISD.UADDSAT);
      case IID_SSUB_SAT; sdb_intrinsic_binary(b, i, ISD.SSUBSAT);
      case IID_USUB_SAT; sdb_intrinsic_binary(b, i, ISD.USUBSAT);
      case IID_SMAX; sdb_intrinsic_binary(b, i, ISD.SMAX);
      case IID_SMIN; sdb_intrinsic_binary(b, i, ISD.SMIN);
      case IID_UMAX; sdb_intrinsic_binary(b, i, ISD.UMAX);
      case IID_UMIN; sdb_intrinsic_binary(b, i, ISD.UMIN);
      case IID_SCMP; #through;
      case IID_UCMP;
        o1 := sdb_get_value(b, call_arg(i, 0));
        o2 := sdb_get_value(b, call_arg(i, 1));
        sdb_cur_loc(b);
        sdb_set_value(b, i, sd_get_node(dag, ifx iid == IID_SCMP then cast(u32) ISD.SCMP else ISD.UCMP, sd_value_type(vtype(i)), o1, o2));
      case IID_UADD_WITH_OVERFLOW; sdb_intrinsic_overflow(b, i, ISD.UADDO);
      case IID_SADD_WITH_OVERFLOW; sdb_intrinsic_overflow(b, i, ISD.SADDO);
      case IID_USUB_WITH_OVERFLOW; sdb_intrinsic_overflow(b, i, ISD.USUBO);
      case IID_SSUB_WITH_OVERFLOW; sdb_intrinsic_overflow(b, i, ISD.SSUBO);
      case IID_UMUL_WITH_OVERFLOW; sdb_intrinsic_overflow(b, i, ISD.UMULO);
      case IID_SMUL_WITH_OVERFLOW; sdb_intrinsic_overflow(b, i, ISD.SMULO);

      case IID_STACKSAVE;
        op := sdb_get_root(b);
        sdb_cur_loc(b);
        vt := sd_value_type(vtype(i));
        res := sd_get_node_vts(dag, ISD.STACKSAVE, sd_get_vt_list(dag, vt, .Other), .[op]);
        sdb_set_value(b, i, res);
        dag.root = .{ res.node, 1 };
      case IID_STACKRESTORE;
        res := sdb_get_value(b, call_arg(i, 0));
        root := sdb_get_root(b);
        sdb_cur_loc(b);
        dag.root = sd_get_node(dag, ISD.STACKRESTORE, .Other, root, res);

      case SDM_IID_RETURNADDRESS; #through;
      case SDM_IID_FRAMEADDRESS;
        sdb_cur_loc(b);
        vt := sd_value_type(vtype(i));
        depth := sd_get_target_constant(dag, cast(s64) const_int_zext(call_arg(i, 0)), .i32);
        sdb_set_value(b, i, sd_get_node(dag, ifx iid == SDM_IID_RETURNADDRESS then cast(u32) ISD.RETURNADDR else ISD.FRAMEADDR, vt, depth));
      case SDM_IID_PREFETCH;
        addr := sdb_get_value(b, call_arg(i, 0));
        sdb_cur_loc(b);
        rw := const_int_zext(call_arg(i, 1));
        m: Sd_Mem_Operand;
        m.ptr = call_arg(i, 0); m.flags = ifx rw == 0 then cast(u32) SD_MMO_LOAD else SD_MMO_STORE; m.size = 1; m.align = 1;
        ops: [5] SDValue;
        ops[0] = dag.root; ops[1] = addr;
        for k: 1..3 ops[k + 1] = sd_get_target_constant(dag, cast(s64) const_int_zext(call_arg(i, cast(u32) k)), .i32);
        // getMemIntrinsicNode(ISD::PREFETCH, {Other}, Ops, i8, PtrInfo(addr), align 1 (default), Flags)
        res := SDValue.{ sd_get_mem_node(dag, ISD.PREFETCH, sd_get_vt_list(dag, .Other), ops, .i8, sd_new_mmo(dag, m), 0), 0 };
        // Chain the prefetch in parallel with any pending loads, to stay out of the way of later optimizations.
        array_add(*b.pending_loads, res);
        dag.root = sdb_get_root(b);
      case IID_PTRMASK;
        // and(ptr, mask): the mask has the pointer's width on x86-64 (no high-ones padding)
        ptr := sdb_get_value(b, call_arg(i, 0));
        mask := sdb_get_value(b, call_arg(i, 1));
        sdb_cur_loc(b);
        vt := sd_vt(dag, ptr);
        if mvt_is_vector(vt) || sd_vt(dag, mask) != vt fatal("unsupported: llvm.ptrmask with a vector or narrower mask");
        sdb_set_value(b, i, sd_get_node(dag, ISD.AND, vt, ptr, mask));
      case IID_TRAP; #through;
      case IID_DEBUGTRAP;
        if call_has_fn_str_attr(i, "trap-func-name") fatal("unsupported: trap-func-name on llvm.trap");
        root := sdb_get_root(b);
        sdb_cur_loc(b);
        dag.root = sd_get_node(dag, ifx iid == IID_TRAP then cast(u32) ISD.TRAP else ISD.DEBUGTRAP, .Other, root);

      // FP intrinsics (visitIntrinsicCall: one node, the call's fast-math flags)
      case IID_SQRT;  sdb_intrinsic_fp(b, i, ISD.FSQRT, 1);
      case IID_FABS;  sdb_intrinsic_fp(b, i, ISD.FABS, 1);
      case IID_SIN;   sdb_intrinsic_fp(b, i, ISD.FSIN, 1);
      case IID_COS;   sdb_intrinsic_fp(b, i, ISD.FCOS, 1);
      case IID_TAN;   sdb_intrinsic_fp(b, i, ISD.FTAN, 1);
      case IID_EXP;   sdb_intrinsic_fp(b, i, ISD.FEXP, 1);
      case IID_EXP2;  sdb_intrinsic_fp(b, i, ISD.FEXP2, 1);
      case IID_EXP10; sdb_intrinsic_fp(b, i, ISD.FEXP10, 1);
      case IID_LOG;   sdb_intrinsic_fp(b, i, ISD.FLOG, 1);
      case IID_LOG2;  sdb_intrinsic_fp(b, i, ISD.FLOG2, 1);
      case IID_LOG10; sdb_intrinsic_fp(b, i, ISD.FLOG10, 1);
      case IID_FLOOR; sdb_intrinsic_fp(b, i, ISD.FFLOOR, 1);
      case IID_CEIL;  sdb_intrinsic_fp(b, i, ISD.FCEIL, 1);
      case IID_TRUNC; sdb_intrinsic_fp(b, i, ISD.FTRUNC, 1);
      case IID_RINT;  sdb_intrinsic_fp(b, i, ISD.FRINT, 1);
      case IID_NEARBYINT; sdb_intrinsic_fp(b, i, ISD.FNEARBYINT, 1);
      case IID_ROUND; sdb_intrinsic_fp(b, i, ISD.FROUND, 1);
      case IID_ROUNDEVEN; sdb_intrinsic_fp(b, i, ISD.FROUNDEVEN, 1);
      case IID_POW;   sdb_intrinsic_fp(b, i, ISD.FPOW, 2);
      case IID_MINNUM; sdb_intrinsic_fp(b, i, ISD.FMINNUM, 2);
      case IID_MAXNUM; sdb_intrinsic_fp(b, i, ISD.FMAXNUM, 2);
      case IID_MINIMUM; sdb_intrinsic_fp(b, i, ISD.FMINIMUM, 2);
      case IID_MAXIMUM; sdb_intrinsic_fp(b, i, ISD.FMAXIMUM, 2);
      case IID_COPYSIGN; sdb_intrinsic_fp(b, i, ISD.FCOPYSIGN, 2);
      case IID_FMA;   sdb_intrinsic_fp(b, i, ISD.FMA, 3);
      case IID_FMULADD;
        // isFMAFasterThanFMulAndFAdd is false without the FMA feature: fmul + fadd
        if xs_has(dag.xl, X86F_FeatureFMA) || xs_has(dag.xl, X86F_FeatureFMA4) fatal("unsupported: llvm.fmuladd with FMA");
        a := sdb_get_value(b, call_arg(i, 0));
        m := sdb_get_value(b, call_arg(i, 1));
        c := sdb_get_value(b, call_arg(i, 2));
        sdb_cur_loc(b);
        vt := sd_vt(dag, a);
        fl := sdb_ir_flags(i);
        t2: [2] SDValue; t2[0] = a; t2[1] = m;
        mul := sd_get_node_flags(dag, ISD.FMUL, vt, t2, fl);
        t2[0] = mul; t2[1] = c;
        sdb_set_value(b, i, sd_get_node_flags(dag, ISD.FADD, vt, t2, fl));
      case IID_LRINT; #through; case IID_LLRINT; #through; case IID_LROUND; #through; case IID_LLROUND;
        // getNode(Opcode, RetVT, Arg0)
        opc: u32;
        if iid == IID_LRINT opc = ISD.LRINT; else if iid == IID_LLRINT opc = ISD.LLRINT;
        else if iid == IID_LROUND opc = ISD.LROUND; else opc = ISD.LLROUND;
        a := sdb_get_value(b, call_arg(i, 0));
        sdb_cur_loc(b);
        if mvt_is_vector(sd_vt(dag, a)) fatal("unsupported: vector lrint/lround");
        sdb_set_value(b, i, sd_get_node(dag, opc, sd_value_type(vtype(i)), a));
      case IID_MODF;
        // FMODF: (fractional part, integral part)
        a := sdb_get_value(b, call_arg(i, 0));
        sdb_cur_loc(b);
        vt := sd_vt(dag, a);
        if mvt_is_vector(vt) fatal("unsupported: vector llvm.modf");
        ops: [1] SDValue; ops[0] = a;
        sdb_set_value(b, i, sd_get_node_vts(dag, ISD.FMODF, sd_get_vt_list(dag, vt, vt), ops, sdb_ir_flags(i)));
      case IID_GET_ROUNDING;
        root := sdb_get_root(b);
        sdb_cur_loc(b);
        ops: [1] SDValue; ops[0] = root;
        res := sd_get_node_vts(dag, ISD.GET_ROUNDING, sd_get_vt_list(dag, .i32, .Other), ops);
        sdb_set_value(b, i, res);
        dag.root = .{res.node, 1};
      case IID_SET_ROUNDING;
        v := sdb_get_value(b, call_arg(i, 0));
        root := sdb_get_root(b);
        sdb_cur_loc(b);
        dag.root = sd_get_node(dag, ISD.SET_ROUNDING, .Other, root, v);
      case IID_IS_FPCLASS;
        sdb_visit_is_fpclass(b, i);

      case;
        if sdb_visit_x86_intrinsic(b, i) return;   // SSE target intrinsics (sd_x86_intrinsics.jai)
        fatal("unsupported: intrinsic call % in the SelectionDAG builder", vname(called_function(i)));
    }
}

// a unary/binary/ternary FP intrinsic: getNode(Opcode, VT of operand 0, operands, Flags)
sdb_intrinsic_fp :: (b: *Sd_Builder, i: Value_Id, opc: u32, nargs: s64) {
    ops: [3] SDValue;
    for k: 0..nargs - 1 ops[k] = sdb_get_value(b, call_arg(i, cast(u32) k));
    sdb_cur_loc(b);
    v: [] SDValue; v.data = ops.data; v.count = nargs;
    sdb_set_value(b, i, sd_get_node_flags(*b.dag, opc, sd_vt(*b.dag, ops[0]), v, sdb_ir_flags(i)));
}

sdb_intrinsic_unary :: (b: *Sd_Builder, i: Value_Id, opc: u32) {
    a := sdb_get_value(b, call_arg(i, 0));
    sdb_cur_loc(b);
    sdb_set_value(b, i, sd_get_node(*b.dag, opc, sd_vt(*b.dag, a), a));
}
sdb_intrinsic_binary :: (b: *Sd_Builder, i: Value_Id, opc: u32) {
    o1 := sdb_get_value(b, call_arg(i, 0));
    o2 := sdb_get_value(b, call_arg(i, 1));
    sdb_cur_loc(b);
    sdb_set_value(b, i, sd_get_node(*b.dag, opc, sd_vt(*b.dag, o1), o1, o2));
}
// [us](add|sub|mul).with.overflow: one node with (result, i1 overflow) values
sdb_intrinsic_overflow :: (b: *Sd_Builder, i: Value_Id, opc: u32) {
    dag := *b.dag;
    o1 := sdb_get_value(b, call_arg(i, 0));
    o2 := sdb_get_value(b, call_arg(i, 1));
    sdb_cur_loc(b);
    vt := sd_vt(dag, o1);
    if mvt_is_vector(vt) fatal("unsupported: vector overflow intrinsics");
    sdb_set_value(b, i, sd_get_node_vts(dag, opc, sd_get_vt_list(dag, vt, .i1), .[o1, o2]));
}


// ---------------------------------------------------------------- memory intrinsics

Sd_Mem_Op :: struct {
    size: u64;
    dst_align_can_change: bool;
    dst_align: u64;
    src_align: u64;
    is_volatile: bool;
    kind: enum u8 { MEMSET; MEMSET_ZERO; MEMCPY; MEMCPY_STR_SRC; MEMMOVE; };
}
sd_memop_is_memset :: (o: Sd_Mem_Op) -> bool { return o.kind == .MEMSET || o.kind == .MEMSET_ZERO; }
sd_memop_is_aligned :: (o: Sd_Mem_Op, a: u64) -> bool {
    src_ok := sd_memop_is_memset(o) || (o.src_align % a) == 0 || o.src_align >= a;
    dst_ok := o.dst_align_can_change || o.dst_align >= a;
    return src_ok && dst_ok;
}

// X86TargetLowering::isMemoryAccessFast
sd_x86_is_memory_access_fast :: (st: *X86_Lowering, vt: MVT, align: u64) -> bool {
    bits := mvt_size_in_bits(vt);
    if (8 * align) % bits == 0 return true;
    if bits == 128 return !st_isUnalignedMem16Slow(st);
    if bits == 256 fatal("unsupported: 256-bit memory operations (isUnalignedMem32Slow)");
    return true;
}

// X86TargetLowering::getOptimalMemOpType (SSE2, no AVX: the subtarget must not have AVX)
sd_x86_optimal_mem_op_type :: (dag: *Sel_Dag, o: Sd_Mem_Op) -> MVT {
    st := dag.xl;
    if !fn_has_fn_attr(mfn.ir_func, .NoImplicitFloat) {
        if o.size >= 16 && (!st_isUnalignedMem16Slow(st) || sd_memop_is_aligned(o, 16)) {
            if st_hasAVX(st) fatal("unsupported: memory intrinsics with AVX (getOptimalMemOpType v32i8)");
            if st_hasSSE2(st) return .v16i8;
            fatal("unsupported: memory intrinsics without SSE2");
        }
        // (the f64 case is for 32-bit targets only)
    }
    if o.size >= 8 return .i64;
    return .i32;
}

sd_is_safe_mem_op_type :: (st: *X86_Lowering, vt: MVT) -> bool {
    if vt == .f32 return st_hasSSE1(st);
    if vt == .f64 return st_hasSSE2(st);
    return true;
}

// TargetLowering::findOptimalMemOpLowering (getOptimalMemOpType never returns MVT::Other on X86)
sd_find_optimal_mem_op_lowering :: (dag: *Sel_Dag, mem_ops: *[..] MVT, limit: u32, o: Sd_Mem_Op) -> bool {
    st := dag.xl;
    vt := sd_x86_optimal_mem_op_type(dag, o);
    num: u32 = 0;
    size := o.size;
    while size {
        vt_size := cast(u64) mvt_size_in_bits(vt) / 8;
        while vt_size > size {
            // For now, only use non-vector load / store's for the left-over pieces.
            new_vt := vt;
            found := false;
            if mvt_is_vector(vt) || mvt_is_floating_point(vt) {
                new_vt = ifx mvt_size_in_bits(vt) > 64 then MVT.i64 else MVT.i32;
                found = true;   // STORE i64/i32 is legal on x86-64 and isSafeMemOpType(int) holds
            }
            if !found {
                while true {
                    new_vt = mvt_get_integer_vt(mvt_size_in_bits(new_vt) / 2);
                    if new_vt == .i8 break;
                    if sd_is_safe_mem_op_type(st, new_vt) break;
                }
            }
            new_size := cast(u64) mvt_size_in_bits(new_vt) / 8;
            // If the new VT cannot cover all of the remaining bits, then consider issuing a (or a pair of)
            // unaligned and overlapping load / store.
            align := ifx !o.dst_align_can_change then o.dst_align else 1;
            if num && !o.is_volatile && new_size < size && sd_x86_is_memory_access_fast(st, vt, align) {
                vt_size = size;
            } else {
                vt = new_vt;
                vt_size = new_size;
            }
        }
        num += 1;
        if num > limit return false;
        array_add(mem_ops, vt);
        size -= vt_size;
    }
    return true;
}

// shouldLowerMemFuncForSize (not Darwin): DAG.shouldOptForSize()
sd_should_lower_mem_func_for_size :: () -> bool {
    f := mfn.ir_func;
    return fn_has_fn_attr(f, .OptimizeForSize) || fn_has_fn_attr(f, .MinSize);
}

// isGAPlusOffset (TargetLowering): GlobalAddress, or ADD of one with a constant
sd_is_ga_plus_offset :: (dag: *Sel_Dag, v: SDValue) -> (bool, Value_Id, s64) {
    opc := sd_vopc(dag, v);
    if opc == ISD.GlobalAddress return true, sd_global(dag, v.node), sd_global_offset(dag, v.node);
    if opc == ISD.ADD {
        a := sd_op(dag, v.node, 0); c := sd_op(dag, v.node, 1);
        if sd_vopc(dag, c) == ISD.Constant {
            ok, gv, off := sd_is_ga_plus_offset(dag, a);
            if ok return true, gv, off + sd_const_sext(dag, c.node);
        }
        if sd_vopc(dag, a) == ISD.Constant {
            ok, gv, off := sd_is_ga_plus_offset(dag, c);
            if ok return true, gv, off + sd_const_sext(dag, a.node);
        }
    }
    return false, NONE, 0;
}

sd_common_alignment :: (a: u64, offset: s64) -> u64 {
    if offset == 0 return a;
    o := cast,no_check(u64) offset;
    low := o & (~o + 1);   // largest power of two dividing offset
    return min(a, low);
}

// SelectionDAG::InferPtrAlign; 0 = unknown
sd_infer_ptr_align :: (dag: *Sel_Dag, ptr: SDValue) -> u64 {
    ok, gv, off := sd_is_ga_plus_offset(dag, ptr);
    if ok {
        a := pointer_alignment(gv);   // computeKnownBits(GV): the pointer alignment's trailing zeros
        if a > 1 return sd_common_alignment(min(a, cast(u64) 1 << 31), off);
    }
    fi: s64 = -0x8000_0000; foff: s64 = 0;
    if sd_vopc(dag, ptr) == ISD.FrameIndex fi = sd_frame_index(dag, ptr.node);
    else if sd_vopc(dag, ptr) == ISD.ADD && sd_vopc(dag, sd_op(dag, ptr.node, 0)) == ISD.FrameIndex && sd_vopc(dag, sd_op(dag, ptr.node, 1)) == ISD.Constant {
        fi = sd_frame_index(dag, sd_op(dag, ptr.node, 0).node);
        foff = sd_const_sext(dag, sd_op(dag, ptr.node, 1).node);
    }
    if fi != -0x8000_0000 return sd_common_alignment(cast(u64) 1 << mfi_object(fi).align_log2, foff);
    return 0;
}

// getObjectPtrOffset(Ptr, Offset): ADD with nuw (InBounds only applies to PTRADD)
sd_object_ptr_offset :: (dag: *Sel_Dag, ptr: SDValue, offset: u64) -> SDValue {
    vt := sd_vt(dag, ptr);
    tmp: [2] SDValue; tmp[0] = ptr; tmp[1] = sd_get_constant(dag, offset, vt);
    return sd_get_node_flags(dag, ISD.ADD, vt, tmp, SDF_NUW);
}

// MachinePointerInfo(V).getWithOffset(Off).isDereferenceable(Size)
sd_ptr_info_is_dereferenceable :: (v: Value_Id, offset: u64, size: u64) -> bool {
    if v == NONE return false;
    q: Simplify_Query; q.dt = null;
    if vkind(v) == .INST q.cxt = v;
    return is_dereferenceable_and_aligned_pointer(v, 1, ap_from_u64(64, offset + size), q);
}

sd_mem_mmo :: (dag: *Sel_Dag, ptr_v: Value_Id, offset: u64, flags: u32, size: u64, align: u64) -> u32 {
    m: Sd_Mem_Operand;
    m.ptr = ptr_v; m.offset = cast(s64) offset; m.flags = flags; m.size = size; m.align = align;
    return sd_new_mmo(dag, m);
}

// The stack-object alignment raise shared by the three expansions
sd_mem_raise_dst_align :: (dag: *Sel_Dag, dst: SDValue, first_vt: MVT, dst_align: u64) -> u64 {
    // DL.getABITypeAlign(Ty), clamped to the stack alignment (no stack realignment at isel time)
    new_align := cast(u64) mvt_store_size(first_vt);
    if new_align > 16 new_align = 16;
    if new_align > dst_align {
        fi := sd_frame_index(dag, dst.node);
        if (cast(u64) 1 << mfi_object(fi).align_log2) < new_align {
            mfi_object(fi).align_log2 = log2_of_align(new_align);
            mfi_ensure_max_alignment(log2_of_align(new_align));
        }
        return new_align;
    }
    return dst_align;
}

// getMemsetStringVal (integer VTs; vectors only for the all-zero slice)
sd_memset_string_val :: (dag: *Sel_Dag, vt: MVT, slice: Const_Data_Slice) -> SDValue {
    if !slice.has_array {
        if mvt_is_vector(vt) return sd_zero_vector_constant(dag, vt);
        if mvt_is_integer(vt) return sd_get_constant(dag, 0, vt);
        fatal("unsupported: getMemsetStringVal for %", mvt_name(vt));
    }
    assert(!mvt_is_vector(vt), "Can't handle vector type here!");
    nbytes := mvt_size_in_bits(vt) / 8;
    n := min(cast(u64) nbytes, slice.length);
    val: u64 = 0;
    for k: 0..cast(s64) n - 1 val |= (slice.elts[cast(s64) slice.offset + k] & 0xFF) << (cast(u64) k * 8);
    // X86TargetLowering::shouldConvertConstantLoadToIntImm: any integer of at most 64 bits
    return sd_get_constant(dag, val, vt);
}

// getConstant(Val, VT, isTarget, isOpaque) for a vector VT: the splat BUILD_VECTOR of the element constant
sd_splat_vector_constant :: (dag: *Sel_Dag, vt: MVT, val: u64, is_opaque: bool) -> SDValue {
    return sd_get_constant(dag, val, vt, false, is_opaque);
}
sd_zero_vector_constant :: (dag: *Sel_Dag, vt: MVT) -> SDValue { return sd_get_constant(dag, 0, vt); }

// getMemcpyLoadsAndStores
sd_get_memcpy_loads_and_stores :: (dag: *Sel_Dag, chain: SDValue, dst: SDValue, src: SDValue, size_in: u64, dst_align_in: u64, src_align_in: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id, src_v: Value_Id) -> SDValue {
    if sd_vopc(dag, src) == ISD.UNDEF return chain;
    size := size_in;
    dst_align := dst_align_in;
    opt_size := sd_should_lower_mem_func_for_size();
    dst_align_can_change := sd_vopc(dag, dst) == ISD.FrameIndex && !mfi_is_fixed(sd_frame_index(dag, dst.node));
    src_align := max(src_align_in, max(sd_infer_ptr_align(dag, src), 1));
    // isMemSrcFromConstant
    slice: Const_Data_Slice;
    copy_from_constant := false;
    if !is_vol {
        ok, gv, off := sd_is_ga_plus_offset(dag, src);
        if ok && (sd_vopc(dag, src) == ISD.GlobalAddress || sd_vopc(dag, sd_op(dag, src.node, 0)) == ISD.GlobalAddress) {
            okc, s := get_constant_data_array_info(gv, 8, cast,no_check(u64) off);
            if okc { copy_from_constant = true; slice = s; }
        }
    }
    is_zero_constant := copy_from_constant && !slice.has_array;
    limit: u32 = ifx always_inline then 0xFFFF_FFFF else (ifx opt_size then cast(u32) 4 else 8);   // MaxStoresPerMemcpy
    o: Sd_Mem_Op;
    o.size = size; o.dst_align_can_change = dst_align_can_change; o.dst_align = dst_align; o.is_volatile = is_vol;
    if is_zero_constant o.kind = .MEMSET_ZERO;
    else { o.kind = ifx copy_from_constant then .MEMCPY_STR_SRC else .MEMCPY; o.src_align = src_align; }
    mem_ops: [..] MVT; mem_ops.allocator = temp;
    if !sd_find_optimal_mem_op_lowering(dag, *mem_ops, limit, o) return SD_NULL;
    if dst_align_can_change dst_align = sd_mem_raise_dst_align(dag, dst, mem_ops[0], dst_align);

    mmo_flags: u32 = ifx is_vol then cast(u32) SD_MMO_VOLATILE else 0;
    out_load_chains: [..] SDValue; out_load_chains.allocator = temp;
    out_store_chains: [..] SDValue; out_store_chains.allocator = temp;
    out_chains: [..] SDValue; out_chains.allocator = temp;
    src_off: u64 = 0; dst_off: u64 = 0;
    for vt, i: mem_ops {
        vt_size := cast(u64) mvt_size_in_bits(vt) / 8;
        store := SD_NULL;
        if vt_size > size {
            // Issuing an unaligned load / store pair that overlaps with the previous pair.
            assert(i == mem_ops.count - 1 && i != 0);
            src_off -= vt_size - size;
            dst_off -= vt_size - size;
        }
        if copy_from_constant && (is_zero_constant || (mvt_is_integer(vt) && !mvt_is_vector(vt))) {
            sub: Const_Data_Slice;
            if src_off < slice.length {
                sub = slice;
                sub.offset += src_off; sub.length -= src_off;   // ConstantDataArraySlice::move
            } else {
                sub.has_array = false; sub.offset = 0; sub.length = vt_size;
            }
            value := sd_memset_string_val(dag, vt, sub);
            if !sd_is_null(value) {
                mmo := sd_mem_mmo(dag, dst_v, dst_off, SD_MMO_STORE | mmo_flags, vt_size, dst_align);
                store = sd_get_store(dag, chain, value, sd_object_ptr_offset(dag, dst, dst_off), mmo);
                array_add(*out_chains, store);
            }
        }
        if sd_is_null(store) {
            // (getTypeToTransformTo(VT) == VT: every memop type is legal on x86-64)
            sflags := mmo_flags | SD_MMO_LOAD;
            if sd_ptr_info_is_dereferenceable(src_v, src_off, vt_size) sflags |= SD_MMO_DEREFERENCEABLE;
            lmmo := sd_mem_mmo(dag, src_v, src_off, sflags, vt_size, sd_common_alignment(src_align, cast(s64) src_off));
            value := sd_get_load(dag, vt, chain, sd_object_ptr_offset(dag, src, src_off), lmmo);
            array_add(*out_load_chains, SDValue.{ value.node, 1 });
            smmo := sd_mem_mmo(dag, dst_v, dst_off, SD_MMO_STORE | mmo_flags, vt_size, dst_align);
            store = sd_get_store(dag, chain, value, sd_object_ptr_offset(dag, dst, dst_off), smmo);
            array_add(*out_store_chains, store);
        }
        src_off += vt_size;
        dst_off += vt_size;
        size -= vt_size;
    }
    // MaxLdStGlue == 0 and X86's getMaxGluedStoresPerMemcpy() == 0: no ganging of loads
    for k: 0..out_store_chains.count - 1 {
        array_add(*out_chains, out_load_chains[k]);
        array_add(*out_chains, out_store_chains[k]);
    }
    return sd_get_token_factor(dag, out_chains);
}

// getMemmoveLoadsAndStores
sd_get_memmove_loads_and_stores :: (dag: *Sel_Dag, chain_in: SDValue, dst: SDValue, src: SDValue, size: u64, dst_align_in: u64, src_align_in: u64, is_vol: bool, dst_v: Value_Id, src_v: Value_Id) -> SDValue {
    if sd_vopc(dag, src) == ISD.UNDEF return chain_in;
    st := dag.xl;
    dst_align := dst_align_in;
    opt_size := sd_should_lower_mem_func_for_size();
    dst_align_can_change := sd_vopc(dag, dst) == ISD.FrameIndex && !mfi_is_fixed(sd_frame_index(dag, dst.node));
    src_align := max(src_align_in, max(sd_infer_ptr_align(dag, src), 1));
    limit: u32 = ifx opt_size then cast(u32) 4 else 8;   // MaxStoresPerMemmove
    o: Sd_Mem_Op;
    o.size = size; o.dst_align_can_change = dst_align_can_change; o.dst_align = dst_align; o.src_align = src_align;
    o.is_volatile = is_vol; o.kind = .MEMMOVE;
    mem_ops: [..] MVT; mem_ops.allocator = temp;
    if !sd_find_optimal_mem_op_lowering(dag, *mem_ops, limit, o) return SD_NULL;
    if dst_align_can_change dst_align = sd_mem_raise_dst_align(dag, dst, mem_ops[0], dst_align);
    mmo_flags: u32 = ifx is_vol then cast(u32) SD_MMO_VOLATILE else 0;
    src_off: u64 = 0;
    load_values: [..] SDValue; load_values.allocator = temp;
    load_chains: [..] SDValue; load_chains.allocator = temp;
    n := mem_ops.count;
    for vt, i: mem_ops {
        vt_size := cast(u64) mvt_size_in_bits(vt) / 8;
        overlapping := false;
        if i == n - 1 && i != 0 && vt_size > size - src_off { src_off = size - vt_size; overlapping = true; }
        a := sd_common_alignment(src_align, cast(s64) src_off);
        if overlapping && !sd_x86_is_memory_access_fast(st, vt, a) return SD_NULL;
        sflags := mmo_flags | SD_MMO_LOAD;
        if sd_ptr_info_is_dereferenceable(src_v, src_off, vt_size) sflags |= SD_MMO_DEREFERENCEABLE;
        lmmo := sd_mem_mmo(dag, src_v, src_off, sflags, vt_size, a);
        value := sd_get_load(dag, vt, chain_in, sd_object_ptr_offset(dag, src, src_off), lmmo);
        array_add(*load_values, value);
        array_add(*load_chains, SDValue.{ value.node, 1 });
        src_off += vt_size;
    }
    chain := sd_get_token_factor(dag, load_chains);
    out_chains: [..] SDValue; out_chains.allocator = temp;
    dst_off: u64 = 0;
    for vt, i: mem_ops {
        vt_size := cast(u64) mvt_size_in_bits(vt) / 8;
        overlapping := false;
        if i == n - 1 && i != 0 && vt_size > size - dst_off { dst_off = size - vt_size; overlapping = true; }
        a := sd_common_alignment(dst_align, cast(s64) dst_off);
        if overlapping && !sd_x86_is_memory_access_fast(st, vt, a) return SD_NULL;
        smmo := sd_mem_mmo(dag, dst_v, dst_off, SD_MMO_STORE | mmo_flags, vt_size, a);
        array_add(*out_chains, sd_get_store(dag, chain, load_values[i], sd_object_ptr_offset(dag, dst, dst_off), smmo));
        dst_off += vt_size;
    }
    return sd_get_token_factor(dag, out_chains);
}

// getMemsetValue
sd_get_memset_value :: (dag: *Sel_Dag, value: SDValue, vt: MVT) -> SDValue {
    nbits := sd_scalar_bits(vt);
    if sd_vopc(dag, value) == ISD.Constant {
        c := sd_const_zext(dag, value.node) & 0xFF;
        val: u64 = 0;
        k: u32 = 0;
        while k < nbits && k < 64 { val |= c << k; k += 8; }
        if mvt_is_integer(vt) {
            // (a vector VT is wider than 64 bits: opaque)
            if mvt_is_vector(vt) return sd_splat_vector_constant(dag, vt, val, true);
            // IsOpaque = wider than 64 bits || !isLegalStoreImmediate (X86: any 32-bit signed immediate; the
            // sign-extended i8 always is)
            return sd_get_constant(dag, val, vt, false, mvt_size_in_bits(vt) > 64);
        }
        fatal("unsupported: getMemsetValue for %", mvt_name(vt));
    }
    int_vt := sd_scalar_vt(vt);
    if !mvt_is_integer(int_vt) fatal("unsupported: memset value of type %", mvt_name(vt));
    v := sd_get_node(dag, ISD.ZERO_EXTEND, int_vt, value);
    if nbits > 8 {
        magic: u64 = 0;
        k: u32 = 0;
        while k < nbits && k < 64 { magic |= (cast(u64) 1) << k; k += 8; }
        v = sd_get_node(dag, ISD.MUL, int_vt, v, sd_get_constant(dag, magic, int_vt));
    }
    if vt != int_vt v = sd_get_splat_build_vector(dag, vt, v);
    return v;
}

// getMemsetStores
sd_get_memset_stores :: (dag: *Sel_Dag, chain: SDValue, dst: SDValue, src: SDValue, size_in: u64, align_in: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id) -> SDValue {
    if sd_vopc(dag, src) == ISD.UNDEF return chain;
    size := size_in;
    align := align_in;
    opt_size := sd_should_lower_mem_func_for_size();
    dst_align_can_change := sd_vopc(dag, dst) == ISD.FrameIndex && !mfi_is_fixed(sd_frame_index(dag, dst.node));
    is_zero_val := sd_vopc(dag, src) == ISD.Constant && sd_const_is_zero(dag, src.node);
    limit: u32 = ifx always_inline then 0xFFFF_FFFF else (ifx opt_size then cast(u32) 8 else 16);   // MaxStoresPerMemset
    o: Sd_Mem_Op;
    o.size = size; o.dst_align_can_change = dst_align_can_change; o.dst_align = align; o.is_volatile = is_vol;
    o.kind = ifx is_zero_val then .MEMSET_ZERO else .MEMSET;
    mem_ops: [..] MVT; mem_ops.allocator = temp;
    if !sd_find_optimal_mem_op_lowering(dag, *mem_ops, limit, o) return SD_NULL;
    if dst_align_can_change align = sd_mem_raise_dst_align(dag, dst, mem_ops[0], align);
    largest := mem_ops[0];
    for mem_ops if mvt_size_in_bits(it) > mvt_size_in_bits(largest) largest = it;
    memset_value := sd_get_memset_value(dag, src, largest);
    out_chains: [..] SDValue; out_chains.allocator = temp;
    dst_off: u64 = 0;
    for vt, i: mem_ops {
        vt_size := cast(u64) mvt_size_in_bits(vt) / 8;
        assert(size > 0, "Target specified more stores than needed in findOptimalMemOpLowering");
        if vt_size > size {
            assert(i == mem_ops.count - 1 && i != 0);
            dst_off -= vt_size - size;
        }
        value := memset_value;
        if mvt_size_in_bits(vt) < mvt_size_in_bits(largest) {
            if !mvt_is_vector(largest) && !mvt_is_vector(vt) value = sd_get_node(dag, ISD.TRUNCATE, vt, memset_value);   // isTruncateFree
            else value = sd_get_memset_value(dag, src, vt);
        }
        mmo := sd_mem_mmo(dag, dst_v, dst_off, SD_MMO_STORE | (ifx is_vol then cast(u32) SD_MMO_VOLATILE else 0), vt_size, align);
        array_add(*out_chains, sd_get_store(dag, chain, value, sd_object_ptr_offset(dag, dst, dst_off), mmo));
        dst_off += vt_size;
        if vt_size > size size = 0; else size -= vt_size;
    }
    assert(size == 0, "findOptimalMemOpLowering did not cover the memset size");
    return sd_get_token_factor(dag, out_chains);
}

// X86's getOptimalRepType
sd_x86_optimal_rep_type :: (align: u64) -> MVT {
    if align == 1 return .i8;
    if align == 2 return .i16;
    if align == 4 return .i32;
    return .i64;
}
SD_X86_MAX_INLINE_SIZE_THRESHOLD :: 128;

// emitRepmovs / emitRepstos: glued CopyToRegs into RCX/RDI/RSI (RAX) and X86ISD::REP_MOVS / REP_STOS
sd_x86_emit_rep :: (dag: *Sel_Dag, chain_in: SDValue, opc: u32, regs: [] u32, vals: [] SDValue, avt: MVT) -> SDValue {
    chain := chain_in;
    glue := SD_NULL;
    for regs {
        c := sd_get_copy_to_reg_glued(dag, chain, it, vals[it_index], glue);
        chain = c; glue = .{ c.node, 1 };
    }
    return sd_get_node_vts(dag, opc, sd_get_vt_list(dag, .Other, .Glue), .[chain, sd_get_value_type(dag, avt), glue]);
}

// X86SelectionDAGInfo::isBaseRegConflictPossible: only with variable-sized objects / opaque SP adjustments, and
// only if the base register (RBX on x86-64) is in the clobber set {RCX, RAX, RDI, ECX, EAX, EDI}: never here.
sd_x86_base_reg_conflict_possible :: () -> bool {
    if !ra_mfi_has_var_sized_objects() && !mfn.frame.has_opaque_sp_adjustment return false;
    return false;
}

// X86SelectionDAGInfo::EmitTargetCodeForMemcpy (emitConstantSizeRepmov; no ERMSB, not minsize)
sd_x86_emit_target_code_for_memcpy :: (dag: *Sel_Dag, chain: SDValue, dst: SDValue, src: SDValue, size: SDValue, dst_align: u64, src_align: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id, src_v: Value_Id) -> SDValue {
    if dst_v != NONE && cast(u32) ir.types[vtype(dst_v)].a >= 256 return SD_NULL;
    if src_v != NONE && cast(u32) ir.types[vtype(src_v)].a >= 256 return SD_NULL;
    if sd_x86_base_reg_conflict_possible() return SD_NULL;
    if sd_vopc(dag, size) != ISD.Constant return SD_NULL;
    if fn_has_fn_attr(mfn.ir_func, .MinSize) fatal("unsupported: memcpy in minsize functions (rep movsb)");
    sz := sd_const_zext(dag, size.node);
    if !always_inline && sz > SD_X86_MAX_INLINE_SIZE_THRESHOLD return SD_NULL;
    if xs_has(dag.xl, X86FLD_HasERMSB) fatal("unsupported: memcpy with ERMSB (rep movsb)");
    align := min(dst_align, src_align);
    if !always_inline && align < 4 return SD_NULL;
    block := sd_x86_optimal_rep_type(align);
    block_bytes := cast(u64) mvt_size_in_bits(block) / 8;
    count := sz / block_bytes;
    left := sz - count * block_bytes;
    rep := sd_x86_emit_rep(dag, chain, X86ISD.REP_MOVS, .[X86.RCX, X86.RDI, X86.RSI],
                           .[sd_get_int_ptr_constant(dag, count), dst, src], block);
    if left == 0 return rep;
    // Handle the last 1 - 7 bytes.
    off := sz - left;
    results: [..] SDValue; results.allocator = temp;
    array_add(*results, rep);
    dvt := sd_vt(dag, dst); svt := sd_vt(dag, src);
    d2 := sd_get_node(dag, ISD.ADD, dvt, dst, sd_get_constant(dag, off, dvt));
    s2 := sd_get_node(dag, ISD.ADD, svt, src, sd_get_constant(dag, off, svt));
    // getMemcpy(Chain, ..., AlwaysInline, isVol, DstPtrInfo.getWithOffset(Offset), ...): a constant size below the
    // store limit always becomes loads and stores
    tail := sd_get_memcpy_loads_and_stores(dag, chain, d2, s2, left, dst_align, src_align, is_vol, always_inline, NONE, NONE);
    if sd_is_null(tail) fatal("unsupported: REP MOVS tail");
    array_add(*results, tail);
    return sd_get_token_factor(dag, results);
}

// X86SelectionDAGInfo::EmitTargetCodeForMemset (emitConstantSizeRepstos; not minsize)
sd_x86_emit_target_code_for_memset :: (dag: *Sel_Dag, chain: SDValue, dst: SDValue, val: SDValue, size: SDValue, align: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id) -> SDValue {
    if dst_v != NONE && cast(u32) ir.types[vtype(dst_v)].a >= 256 return SD_NULL;
    if sd_x86_base_reg_conflict_possible() return SD_NULL;
    if sd_vopc(dag, size) != ISD.Constant return SD_NULL;
    if fn_has_fn_attr(mfn.ir_func, .MinSize) fatal("unsupported: memset in minsize functions (rep stosb)");
    sz := sd_const_zext(dag, size.node);
    if sz > SD_X86_MAX_INLINE_SIZE_THRESHOLD return SD_NULL;
    if align < 4 return SD_NULL;
    block := MVT.i8;
    count := sz;
    left: u64 = 0;
    v := val;
    if sd_vopc(dag, val) == ISD.Constant {
        block = sd_x86_optimal_rep_type(align);
        value := sd_const_zext(dag, val.node) & 255;
        bits := mvt_size_in_bits(block);
        if bits >= 16 value = (value << 8) | value;
        if bits >= 32 value = (value << 16) | value;
        if bits >= 64 value = (value << 32) | value;
        bb := cast(u64) bits / 8;
        count = sz / bb;
        left = sz % bb;
        v = sd_get_constant(dag, value, block);
    }
    ax: u32;
    if mvt_size_in_bits(block) == {
        case 8; ax = X86.AL; case 16; ax = X86.AX; case 32; ax = X86.EAX; case; ax = X86.RAX;
    }
    rep := sd_x86_emit_rep(dag, chain, X86ISD.REP_STOS, .[ax, X86.RCX, X86.RDI],
                           .[v, sd_get_int_ptr_constant(dag, count), dst], block);
    if left == 0 return rep;
    off := sz - left;
    results: [..] SDValue; results.allocator = temp;
    array_add(*results, rep);
    dvt := sd_vt(dag, dst);
    d2 := sd_get_node(dag, ISD.ADD, dvt, dst, sd_get_constant(dag, off, dvt));
    tail := sd_get_memset(dag, chain, d2, val, sd_get_constant(dag, left, sd_vt(dag, size)), align, is_vol, always_inline, NONE);
    assert(!sd_is_null(tail), "memset tail needs a libcall");
    array_add(*results, tail);
    return sd_get_token_factor(dag, results);
}

// SelectionDAG::getMemcpy
sd_get_memcpy :: (dag: *Sel_Dag, chain: SDValue, dst: SDValue, src: SDValue, size: SDValue, dst_align: u64, src_align: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id, src_v: Value_Id) -> SDValue {
    if sd_vopc(dag, size) == ISD.Constant {
        if sd_const_is_zero(dag, size.node) return chain;
        r := sd_get_memcpy_loads_and_stores(dag, chain, dst, src, sd_const_zext(dag, size.node), dst_align, src_align, is_vol, false, dst_v, src_v);
        if !sd_is_null(r) return r;
    }
    r := sd_x86_emit_target_code_for_memcpy(dag, chain, dst, src, size, dst_align, src_align, is_vol, always_inline, dst_v, src_v);
    if !sd_is_null(r) return r;
    if always_inline {
        assert(sd_vopc(dag, size) == ISD.Constant, "AlwaysInline requires a constant size!");
        return sd_get_memcpy_loads_and_stores(dag, chain, dst, src, sd_const_zext(dag, size.node), dst_align, src_align, is_vol, true, dst_v, src_v);
    }
    sd_check_libcall_addr_space(dst_v); sd_check_libcall_addr_space(src_v);
    return SD_NULL;   // the caller emits the memcpy libcall (sdb_get_memcpy)
}

// SelectionDAG::getMemmove
sd_get_memmove :: (dag: *Sel_Dag, chain: SDValue, dst: SDValue, src: SDValue, size: SDValue, dst_align: u64, src_align: u64, is_vol: bool, dst_v: Value_Id, src_v: Value_Id) -> SDValue {
    if sd_vopc(dag, size) == ISD.Constant {
        if sd_const_is_zero(dag, size.node) return chain;
        r := sd_get_memmove_loads_and_stores(dag, chain, dst, src, sd_const_zext(dag, size.node), dst_align, src_align, is_vol, dst_v, src_v);
        if !sd_is_null(r) return r;
    }
    // X86 has no EmitTargetCodeForMemmove
    sd_check_libcall_addr_space(dst_v); sd_check_libcall_addr_space(src_v);
    return SD_NULL;   // the caller emits the memmove libcall
}

// SelectionDAG::getMemset (no bzero on Linux)
sd_get_memset :: (dag: *Sel_Dag, chain: SDValue, dst: SDValue, src: SDValue, size: SDValue, align: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id) -> SDValue {
    if sd_vopc(dag, size) == ISD.Constant {
        if sd_const_is_zero(dag, size.node) return chain;
        r := sd_get_memset_stores(dag, chain, dst, src, sd_const_zext(dag, size.node), align, is_vol, false, dst_v);
        if !sd_is_null(r) return r;
    }
    r := sd_x86_emit_target_code_for_memset(dag, chain, dst, src, size, align, is_vol, always_inline, dst_v);
    if !sd_is_null(r) return r;
    if always_inline {
        r = sd_get_memset_stores(dag, chain, dst, src, sd_const_zext(dag, size.node), align, is_vol, true, dst_v);
        assert(!sd_is_null(r), "getMemsetStores must return a valid sequence when AlwaysInline");
        return r;
    }
    sd_check_libcall_addr_space(dst_v);
    return SD_NULL;   // the caller emits the memset libcall
}

sd_check_libcall_addr_space :: (v: Value_Id) {
    if v != NONE && cast(u32) ir.types[vtype(v)].a != 0 fatal("cannot lower memory intrinsic in address space %", cast(u32) ir.types[vtype(v)].a);
}

// The libcall: CLI.setLibCallee(C, RetTy, getExternalSymbol(Name), Args).setDiscardResult(); LowerCallTo
sd_mem_libcall :: (b: *Sd_Builder, chain: SDValue, name: string, vals: [] SDValue, tys: [] Type_Id, ret_ty: Type_Id) -> SDValue {
    args: [..] Sd_Arg_List_Entry; args.allocator = temp;
    for vals {
        e: Sd_Arg_List_Entry;
        e.node = it; e.ty = tys[it_index];
        array_add(*args, e);
    }
    dag := *b.dag;
    cli: Call_Lowering_Info;
    cli.chain = chain;
    cli.ret_ty = ret_ty;
    cli.callee = sd_get_external_symbol(dag, name, SD_PTR_VT);
    cli.cc = 0;   // CallingConv::C
    cli.is_var_arg = false;
    cli.cb = NONE;
    _, out_chain := sd_target_lower_call_to(b, *cli, args, args.count, false, false, false, false);
    return out_chain;
}

// The builder-side entry points: SelectionDAG::getMemcpy / getMemmove / getMemset including the libcall
// (TargetLowering::LowerCallTo needs the SelectionDAGBuilder here). The sd_get_mem* functions above take only the
// DAG and return SD_NULL where LLVM would emit the libcall.
sdb_get_memcpy :: (b: *Sd_Builder, chain: SDValue, dst: SDValue, src: SDValue, size: SDValue, dst_align: u64, src_align: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id, src_v: Value_Id) -> SDValue {
    r := sd_get_memcpy(*b.dag, chain, dst, src, size, dst_align, src_align, is_vol, always_inline, dst_v, src_v);
    if !sd_is_null(r) return r;
    return sd_mem_libcall(b, chain, "memcpy", .[dst, src, size], .[ir.t_ptr, ir.t_ptr, ir.t_i64], ir.t_ptr);
}
sdb_get_memmove :: (b: *Sd_Builder, chain: SDValue, dst: SDValue, src: SDValue, size: SDValue, dst_align: u64, src_align: u64, is_vol: bool, dst_v: Value_Id, src_v: Value_Id) -> SDValue {
    r := sd_get_memmove(*b.dag, chain, dst, src, size, dst_align, src_align, is_vol, dst_v, src_v);
    if !sd_is_null(r) return r;
    return sd_mem_libcall(b, chain, "memmove", .[dst, src, size], .[ir.t_ptr, ir.t_ptr, ir.t_i64], ir.t_ptr);
}
sdb_get_memset :: (b: *Sd_Builder, chain: SDValue, dst: SDValue, src: SDValue, size: SDValue, align: u64, is_vol: bool, always_inline: bool, dst_v: Value_Id) -> SDValue {
    r := sd_get_memset(*b.dag, chain, dst, src, size, align, is_vol, always_inline, dst_v);
    if !sd_is_null(r) return r;
    return sd_mem_libcall(b, chain, "memset", .[dst, src, size], .[ir.t_ptr, type_int(sd_scalar_bits(sd_vt(*b.dag, src))), ir.t_i64], ir.t_ptr);
}

// ---------------------------------------------------------------- dynamic allocas

// visitAlloca for an alloca that is not in StaticAllocaMap: DYNAMIC_STACKALLOC of the size rounded up to the stack
// alignment (16); an alignment above the stack alignment goes into the node
sdb_visit_dynamic_alloca :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    ty := inst(i).ty2;
    ty_size := dl_type_alloc_size(ty);
    align := inst(i).align;
    alloc_size := sdb_get_value(b, op(i, 0));
    sdb_cur_loc(b);
    int_ptr := SD_PTR_VT;
    if sd_vt(dag, alloc_size) != int_ptr alloc_size = sd_get_zext_or_trunc(dag, alloc_size, int_ptr);
    alloc_size = sd_get_node(dag, ISD.MUL, int_ptr, alloc_size, sd_get_constant(dag, ty_size, int_ptr));
    stack_align: u64 = 16;
    if align <= stack_align align = 0;
    tmp: [2] SDValue; tmp[0] = alloc_size; tmp[1] = sd_get_constant(dag, stack_align - 1, int_ptr);
    alloc_size = sd_get_node_flags(dag, ISD.ADD, int_ptr, tmp, SDF_NUW);
    alloc_size = sd_get_node(dag, ISD.AND, int_ptr, alloc_size, sd_get_signed_constant(dag, -cast(s64) stack_align, int_ptr));
    root := sdb_get_root(b);
    sdb_cur_loc(b);
    dsa := sd_get_node_vts(dag, ISD.DYNAMIC_STACKALLOC, sd_get_vt_list(dag, int_ptr, .Other), .[root, alloc_size, sd_get_constant(dag, align, int_ptr)]);
    sdb_set_value(b, i, dsa);
    dag.root = .{ dsa.node, 1 };
}

// visitIntrinsicCall, case is_fpclass: IS_FPCLASS is not legal/custom on X86 (without AVX-512 FP16), so it is
// expanded right away with TargetLowering::expandIS_FPCLASS (xl_expand_is_fpclass in xl_lower_fp.jai).
sdb_visit_is_fpclass :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    dest_vt := sd_value_type(vtype(i));
    test := cast(u32) const_int_zext(call_arg(i, 1));
    o := sdb_get_value(b, call_arg(i, 0));
    sdb_cur_loc(b);
    arg_vt := sd_vt(dag, o);
    a := xl_operation_action(dag.xl, ISD.IS_FPCLASS, arg_vt);
    if a == LA_LEGAL || a == LA_CUSTOM fatal("unsupported: legal/custom IS_FPCLASS");
    no_fp_except := !fn_has_fn_attr(b.fli.fn, .StrictFP);
    sdb_set_value(b, i, xl_expand_is_fpclass(dag, dest_vt, o, test, no_fp_except));
}
