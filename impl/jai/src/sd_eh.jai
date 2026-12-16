// DWARF EH in the SelectionDAG builder: SelectionDAGBuilder::visitInvoke / lowerStartEH / lowerEndEH /
// visitLandingPad and SelectionDAGISel::PrepareEHLandingPad (llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp,
// SelectionDAGISel.cpp), FunctionLoweringInfo::set's EH-pad marking. The tables live in mi_eh.jai (mf_eh).
// Itanium landingpads only: catchswitch / catchpad / cleanuppad (funclet EH) fail loudly; `resume` never reaches the
// builder (DwarfEHPrepare turns it into a call of _Unwind_Resume).

SDB_IID_EH_TYPEID_FOR :: #run iid_by_name("llvm.eh.typeid.for");

// FuncInfo.ExceptionPointerVirtReg / ExceptionSelectorVirtReg of the landing pad being selected
sd_eh_exception_pointer_vreg: u32;
sd_eh_exception_selector_vreg: u32;

// FunctionLoweringInfo::set: mark the landing-pad blocks; reset the function's EH tables
sd_eh_function_begin :: (fli: *Sd_Fli) {
    mf_eh_reset();
    for bb: fn_blocks(fli.fn) {
        first := block_first_non_phi(bb);
        if first == NONE continue;
        o := inst_op(first);
        if o == .LANDINGPAD { mbb(cast(Mbb) fli_get_mbb(fli, bb)).is_eh_pad = true; continue; }
        if o == .CATCHSWITCH || o == .CATCHPAD || o == .CLEANUPPAD fatal("unsupported: funclet EH (%) in the SelectionDAG builder", o);
    }
}

// SelectionDAGISel::PrepareEHLandingPad: the landing pad's EH_LABEL, then the exception pointer (RAX) and selector
// (RDX) registers live in, copied into vregs (MachineBasicBlock::addLiveIn inserts each copy right after the label,
// so the RDX copy comes first)
sd_eh_prepare_landing_pad :: (fli: *Sd_Fli, bb: Value_Id) {
    sd_eh_exception_pointer_vreg = 0;
    sd_eh_exception_selector_vreg = 0;
    first := block_first_non_phi(bb);
    if first == NONE || inst_op(first) != .LANDINGPAD return;
    m := cast(Mbb) fli_get_mbb(fli, bb);
    label := mf_eh_add_landing_pad(m, first);
    l := mi_build(m, MI_NONE, MI_TARGET_EH_LABEL);
    mi_add_mcsym(l, label);
    after_label := mi(l).next;   // MI_NONE: append
    add_live_in :: (m: Mbb, before: Mi, phys: u32) -> u32 {
        mbb_add_live_in(m, phys);
        v := mri_create_vreg(X86.GR64RegClassID);
        c := mi_build(m, before, MI_TARGET_COPY);
        mi_add_reg(c, v, MO_DEF);
        mi_add_reg(c, phys, MO_KILL);
        return v;
    }
    sd_eh_exception_pointer_vreg = add_live_in(m, after_label, X86.RAX);
    first_copy := mi(l).next;
    sd_eh_exception_selector_vreg = add_live_in(m, first_copy, X86.RDX);
}

// SelectionDAGBuilder::visitLandingPad: the two values from the live-in vregs
sdb_visit_landing_pad :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    if type_kind(vtype(i)) == .TOKEN return;
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(vtype(i), *vts);
    if vts.count != 2 fatal("unsupported: landingpad with % values", vts.count);
    if sd_eh_exception_selector_vreg == 0 fatal("landingpad outside a prepared landing pad");
    sdb_cur_loc(b);
    ops: [2] SDValue;
    ops[0] = sd_get_zext_or_trunc(dag, sd_get_copy_from_reg(dag, dag.entry, sd_eh_exception_pointer_vreg, .i64), vts[0]);
    ops[1] = sd_get_zext_or_trunc(dag, sd_get_copy_from_reg(dag, dag.entry, sd_eh_exception_selector_vreg, .i64), vts[1]);
    sdb_set_value(b, i, sd_get_node_vts(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, vts), ops));
}

// SelectionDAG::getEHLabel: a LabelSDNode (never CSE'd) carrying the temp symbol
sd_get_eh_label :: (dag: *Sel_Dag, chain: SDValue, sym: string) -> SDValue {
    n := sd_new_node(dag, ISD.EH_LABEL, sd_get_vt_list(dag, .Other), .[chain]);
    dag.n_aux[n] = cast(u64) dag.symbols.count;
    array_add(*dag.symbols, copy_string(sym));   // the MachineInstr refers to it (outlives the DAG)
    return .{n, 0};
}
sd_eh_label_symbol :: (dag: *Sel_Dag, n: u32) -> string { return dag.symbols[dag.n_aux[n]]; }

// SelectionDAGBuilder::visitInvoke (Itanium: the unwind destination is the landingpad block)
sdb_visit_invoke :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    invoke_mbb := b.fli.mbb;
    normal := invoke_normal_dest(i);
    eh_pad := invoke_unwind_dest(i);
    f := called_function(i);
    if call_iid(i) != NOT_INTRINSIC && f != NONE && is_declaration(f) {
        if vname(f) != "llvm.donothing" fatal("unsupported: invoke of intrinsic %", vname(f));
    } else {
        b.cur_eh_pad = eh_pad;
        sdb_visit_call(b, i);   // lowerInvokable around LowerCallTo (sdb_lower_start_eh / sdb_lower_end_eh)
        b.cur_eh_pad = NONE;
    }
    // the invoke's value is used outside its block: make it available in a vreg
    sdb_copy_to_export_regs_if_needed(b, i);
    first := block_first_non_phi(eh_pad);
    if first == NONE || inst_op(first) != .LANDINGPAD fatal("unsupported: invoke unwinding to a funclet pad");
    ret_mbb := fli_get_mbb(b.fli, normal);
    lp_mbb := fli_get_mbb(b.fli, eh_pad);
    // EHPadBBProb = BPI ? BPI->getEdgeProbability(InvokeBB, EHPadBB) : 0 (findUnwindDestinations: a landing pad
    // is the only destination)
    lp_prob: u32 = 0;
    if b.fli.bpi lp_prob = bpi_edge_probability(b.fli.bpi, inst_block(i), eh_pad);
    fli_add_successor(b.fli, invoke_mbb, ret_mbb);
    mbb(cast(Mbb) lp_mbb).is_eh_pad = true;
    fli_add_successor(b.fli, invoke_mbb, lp_mbb, lp_prob);
    fli_normalize_succ_probs(b.fli, invoke_mbb);
    sdb_cur_loc(b);
    dag.root = sd_get_node(dag, ISD.BR, .Other, sdb_get_control_root(b), sd_get_basic_block(dag, ret_mbb));
}

// lowerStartEH: flush pending loads/exports (the call might not return), then the begin label
sdb_lower_start_eh :: (b: *Sd_Builder) -> string {
    dag := *b.dag;
    sdb_get_root(b);
    label := mi_create_temp_symbol();
    dag.root = sd_get_eh_label(dag, sdb_get_control_root(b), label);
    return label;
}
// lowerEndEH: the end label after the call's results; MachineFunction::addInvoke for the landing pad
sdb_lower_end_eh :: (b: *Sd_Builder, begin_label: string) {
    dag := *b.dag;
    end_label := mi_create_temp_symbol();
    dag.root = sd_get_eh_label(dag, sdb_get_root(b), end_label);
    mf_eh_add_invoke(cast(Mbb) fli_get_mbb(b.fli, b.cur_eh_pad), begin_label, end_label);
}
