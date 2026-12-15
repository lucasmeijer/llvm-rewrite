// Memory-related lowering of the X86 backend: X86TargetLowering::LowerDYNAMIC_STACKALLOC (X86ISelLowering.cpp, the
// non-Windows, no-split-stack, no-probe path) and the SelectionDAGLegalize::ExpandNode cases for STACKSAVE /
// STACKRESTORE (LegalizeDAG.cpp: CopyFromReg / CopyToReg of getStackPointerRegisterToSaveRestore() = RSP).

// X86TargetLowering::LowerDYNAMIC_STACKALLOC
xl_lower_dynamic_stackalloc :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    f := mfn.ir_func;
    if fn_has_str_attr(f, "probe-stack") || fn_has_str_attr(f, "split-stack")
        xl_fatal("unsupported: dynamic alloca with stack probes / split stacks");
    chain := sd_op(dag, n, 0);
    size := sd_op(dag, n, 1);
    align := sd_const_zext(dag, sd_op(dag, n, 2).node);
    vt := sd_node_vt(dag, n, 0);
    // Chain the dynamic stack allocation so that it doesn't modify the stack pointer when other instructions are
    // using the stack.
    chain = sd_get_callseq_start(dag, chain, 0, 0);
    sp := sd_get_copy_from_reg(dag, chain, X86.RSP, vt);
    chain = .{ sp.node, 1 };
    result := sd_get_node(dag, ISD.SUB, vt, sp, size);
    if align && align > 16 result = sd_get_node(dag, ISD.AND, vt, result, sd_get_signed_constant(dag, -cast(s64) align, vt));
    chain = sd_get_copy_to_reg(dag, chain, X86.RSP, result);
    chain = sd_get_callseq_end(dag, chain, 0, 0, SD_NULL);
    return sd_get_merge_values(dag, .[result, chain]);
}

// ExpandNode cases owned by this file; false = no expansion here
xl_expand_node_mem :: (lz: *Xl_Dag_Legalizer, n: u32) -> bool {
    dag := lz.dag;
    opc := sd_opc(dag, n);
    if opc == {
      case ISD.STACKSAVE;
        r := sd_get_copy_from_reg(dag, sd_op(dag, n, 0), X86.RSP, sd_node_vt(dag, n, 0));
        xl_ld_replace(lz, .{ n, 0 }, r);
        xl_ld_replace(lz, .{ n, 1 }, .{ r.node, 1 });
        return true;
      case ISD.STACKRESTORE;
        xl_ld_replace(lz, .{ n, 0 }, sd_get_copy_to_reg(dag, sd_op(dag, n, 0), X86.RSP, sd_op(dag, n, 1)));
        return true;
    }
    r := xl_expand_node_bits(dag, lz.st, n);   // xl_lower_bits.jai
    if !sd_is_null(r) { xl_ld_replace(lz, .{ n, 0 }, r); return true; }
    return false;
}

// X86TargetLowering::LowerFRAMEADDR (ELF: the frame register is RBP)
xl_lower_frameaddr :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    mfn.frame.frame_address_taken = true;
    vt := sd_node_vt(dag, op.node, 0);
    depth := sd_const_zext(dag, sd_op(dag, op.node, 0).node);
    fa := sd_get_copy_from_reg(dag, dag.entry, X86.RBP, vt);
    while depth > 0 {
        fa = sd_get_load(dag, vt, dag.entry, fa, sd_mmo_unknown(dag, vt));
        depth -= 1;
    }
    return fa;
}

// X86TargetLowering::LowerRETURNADDR / getReturnAddressFrameIndex
xl_lower_returnaddr :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    mfn.frame.return_address_taken = true;
    vt := SD_PTR_VT;
    depth := sd_const_zext(dag, sd_op(dag, op.node, 0).node);
    if depth > 0 {
        fa := xl_lower_frameaddr(dag, st, op);
        a := sd_get_node(dag, ISD.ADD, vt, fa, sd_get_constant(dag, 8, vt));
        return sd_get_load(dag, vt, dag.entry, a, sd_mmo_unknown(dag, vt));
    }
    if mfn.x86.return_addr_index == 0 mfn.x86.return_addr_index = mfi_create_fixed_object(8, -8, false);
    fi := sd_get_frame_index(dag, mfn.x86.return_addr_index, vt);
    return sd_get_load(dag, vt, dag.entry, fi, sd_mmo_unknown(dag, vt));
}

// LowerPREFETCH: an instruction prefetch without PREFETCHI only keeps the chain
xl_lower_prefetch :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    is_data := sd_const_zext(dag, sd_op(dag, op.node, 4).node);
    if !is_data && !xs_has(st, X86FLD_HasPREFETCHI) return sd_op(dag, op.node, 0);
    return op;
}
