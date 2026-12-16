// Unfolding a folded load out of a selected node while scheduling (the scheduler has to duplicate a flags producer
// that has a memory operand). Ported from llvm/lib/Target/X86/X86InstrInfo.cpp (unfoldMemoryOperand, the
// SelectionDAG version; getLoadRegOpcode / getStoreRegOpcode via ra_load_store_reg_opcode) and
// llvm/lib/CodeGen/SelectionDAG/ScheduleDAGRRList.cpp (TryUnfoldSU).

X86_ADDR_NUM_OPERANDS :: 5;   // X86::AddrNumOperands

// MachineMemOperand::getAlign: the base alignment reduced by the offset
isel_mmo_align :: (dag: *Sel_Dag, mmo: u32) -> u64 {
    m := *dag.mmos[mmo];
    a := m.align;
    if m.offset != 0 {
        low := (cast,no_check(u64) m.offset) & (0 - cast,no_check(u64) m.offset);
        if low < a a = low;
    }
    return a;
}

// X86InstrInfo::unfoldMemoryOperand(DAG, N, NewNodes): (load node or SD_NULL_NODE, data node, store node or
// SD_NULL_NODE); false when N has no unfolded form.
isel_x86_unfold_memory_operand :: (st: *Isel_State, n: u32, new_nodes: *[..] u32) -> bool {
    dag := st.dag;
    if !isel_is_machine_node(dag, n) return false;
    e := x86_lookup_unfold_table(isel_machine_opc(dag, n));
    if !e return false;
    opc := e.dst_op;
    index := cast(u32) (e.flags & TB_INDEX_MASK);
    folded_load := (e.flags & TB_FOLDED_LOAD) != 0;
    folded_store := (e.flags & TB_FOLDED_STORE) != 0;
    if e.flags & TB_BCAST_MASK return false;   // (broadcast loads: AVX-512 only, not ported)
    rc_id := mcid_op_reg_class(opc, index, 1);
    if rc_id < 0 return false;
    rc := cast(u32) rc_id;
    num_defs := mcid_num_defs(opc);
    xl := st.sub.st;
    addr_ops: [..] SDValue; addr_ops.allocator = temp;
    before_ops: [..] SDValue; before_ops.allocator = temp;
    after_ops: [..] SDValue; after_ops.allocator = temp;
    nops := isel_num_operands(dag, n);
    first := cast(s64) index - cast(s64) num_defs;
    for i: 0..cast(s64) nops - 2 {
        op := isel_operand(dag, n, cast(u32) i);
        if i >= first && i < first + X86_ADDR_NUM_OPERANDS array_add(*addr_ops, op);
        else if i < first array_add(*before_ops, op);
        else if i > first array_add(*after_ops, op);
    }
    chain := isel_operand(dag, n, nops - 1);
    array_add(*addr_ops, chain);
    // the node's memory operands, split into loads and stores (extractLoadMMOs / extractStoreMMOs)
    load_mmos: [..] u32; load_mmos.allocator = temp;
    store_mmos: [..] u32; store_mmos.allocator = temp;
    for k: 0..cast(s64) dag.n_nmmo[n] - 1 {
        mmo := dag.memref_pool[dag.n_mmo[n] + cast(u32) k];
        if isel_mmo_is_load(dag, mmo) array_add(*load_mmos, mmo);   // (a load+store MMO would be split in two)
        if isel_mmo_is_store(dag, mmo) array_add(*store_mmos, mmo);
    }
    slow_ua16 := xs_has(xl, X86F_TuningSlowUAMem16);
    vr128 := rc == X86.VR128RegClassID;
    at := n;
    // Emit the load instruction.
    load: u32 = SD_NULL_NODE;
    if folded_load {
        vt := x86_rc_first_vt(rc);
        // Do not introduce a slow unaligned load.
        if load_mmos.count == 0 && vr128 && slow_ua16 return false;
        alignment := max(cast(u64) x86_rc_spill_size(rc), 16);
        is_aligned := load_mmos.count > 0 && isel_mmo_align(dag, load_mmos[0]) >= alignment;
        lopc := ra_load_store_reg_opcode(0, rc, is_aligned, true);
        dag.cur_order = dag.n_order[at];
        load = sd_get_machine_node(dag, lopc, sd_get_vt_list(dag, vt, .Other), addr_ops);
        array_add(new_nodes, load);
        sd_set_node_mem_refs(dag, load, load_mmos);
    }
    // Emit the data processing instruction.
    vts: [..] MVT; vts.allocator = temp;
    dst_rc: s32 = -1;
    if mcid_num_defs(opc) > 0 {
        dst_rc = mcid_op_reg_class(opc, 0, 1);
        array_add(*vts, x86_rc_first_vt(cast(u32) dst_rc));
    }
    for i: 0..cast(s64) isel_num_values(dag, n) - 1 {
        vt := isel_node_vt(dag, n, cast(u32) i);
        if vt != .Other && i >= cast(s64) mcid_num_defs(opc) array_add(*vts, vt);
    }
    if load != SD_NULL_NODE array_add(*before_ops, SDValue.{load, 0});
    for after_ops array_add(*before_ops, it);
    // Change CMP32ri r, 0 back to TEST32rr r, r, etc.
    if opc == X86.CMP64ri32 || opc == X86.CMP32ri || opc == X86.CMP16ri || opc == X86.CMP8ri {
        if before_ops.count > 1 && xl_is_null_constant(dag, before_ops[1]) {
            if opc == {
                case X86.CMP64ri32; opc = X86.TEST64rr;
                case X86.CMP32ri; opc = X86.TEST32rr;
                case X86.CMP16ri; opc = X86.TEST16rr;
                case X86.CMP8ri; opc = X86.TEST8rr;
            }
            before_ops[1] = before_ops[0];
        }
    }
    dag.cur_order = dag.n_order[at];
    new_node := sd_get_machine_node(dag, opc, sd_get_vt_list_arr(dag, vts), before_ops);
    array_add(new_nodes, new_node);
    // Emit the store instruction.
    if folded_store {
        addr_ops.count -= 1;
        array_add(*addr_ops, SDValue.{new_node, 0});
        array_add(*addr_ops, chain);
        // Do not introduce a slow unaligned store.
        if store_mmos.count == 0 && vr128 && slow_ua16 return false;
        alignment := max(cast(u64) x86_rc_spill_size(rc), 16);
        is_aligned := store_mmos.count > 0 && isel_mmo_align(dag, store_mmos[0]) >= alignment;
        sopc := ra_load_store_reg_opcode(0, cast(u32) dst_rc, is_aligned, false);
        dag.cur_order = dag.n_order[at];
        store := sd_get_machine_node(dag, sopc, sd_get_vt_list(dag, .Other), addr_ops);
        array_add(new_nodes, store);
        sd_set_node_mem_refs(dag, store, store_mmos);
    }
    return true;
}

// ScheduleDAGRRList::TryUnfoldSU: split SU's folded load into its own SUnit. Returns the new data SUnit, SU itself
// when the unfolded nodes were already scheduled, or ISEL_NO_SU when SU can't be unfolded.
isel_try_unfold_su :: (s: *Isel_Sched, su: u32) -> u32 {
    dag := s.st.dag;
    old_node := s.sunits[su].node;
    new_nodes: [..] u32; new_nodes.allocator = temp;
    if !isel_x86_unfold_memory_operand(s.st, old_node, *new_nodes) return ISEL_NO_SU;
    assert(new_nodes.count == 2, "Expected a load folding node!");
    n := new_nodes[1];
    load_node := new_nodes[0];
    num_vals := isel_num_values(dag, n);
    old_num_vals := isel_num_values(dag, old_node);
    // LoadNode may already exist (another load from the same location with a different alignment/volatility).
    is_new_load := true;
    load_su: u32;
    if isel_node_id(dag, load_node) != -1 {
        load_su = cast(u32) isel_node_id(dag, load_node);
        // If LoadSU has already been scheduled, we should clone it but this would negate the benefit to unfolding
        // so just return SU.
        if s.sunits[load_su].is_scheduled return su;
        is_new_load = false;
    } else {
        load_su = isel_new_sunit(s, load_node);
        isel_set_node_id(dag, load_node, cast(s32) load_su);
        s.sunits[load_su].latency = 1;   // computeLatency (unit latencies)
    }
    is_new_n := true;
    new_su: u32;
    if isel_node_id(dag, n) != -1 {
        new_su = cast(u32) isel_node_id(dag, n);
        if s.sunits[new_su].is_scheduled return su;
        is_new_n = false;
    } else {
        new_su = isel_new_sunit(s, n);
        isel_set_node_id(dag, n, cast(s32) new_su);
        s.sunits[new_su].latency = 1;
        // (isTwoAddress / isCommutable: not used by this scheduler's priority)
        nm := isel_machine_opc(dag, n);
        _ = nm;
    }
    // Now that we are committed to unfolding replace DAG Uses.
    for i: 0..cast(s64) num_vals - 1 isel_rauw_value(dag, .{old_node, cast(u32) i}, .{n, cast(u32) i});
    isel_rauw_value(dag, .{old_node, old_num_vals - 1}, .{load_node, 1});
    // Record all the edges to and from the old SU, by category.
    chain_preds: [..] Isel_Dep; chain_preds.allocator = temp;
    chain_succs: [..] Isel_Dep; chain_succs.allocator = temp;
    load_preds: [..] Isel_Dep; load_preds.allocator = temp;
    node_preds: [..] Isel_Dep; node_preds.allocator = temp;
    node_succs: [..] Isel_Dep; node_succs.allocator = temp;
    for s.sunits[su].preds {
        if it.is_chain || it.is_artificial array_add(*chain_preds, it);
        else if isel_su_is_operand_of(s, it.su, load_node) array_add(*load_preds, it);
        else array_add(*node_preds, it);
    }
    for s.sunits[su].succs {
        if it.is_chain || it.is_artificial array_add(*chain_succs, it);
        else array_add(*node_succs, it);
    }
    // Now assign edges to the newly-created nodes.
    for chain_preds { isel_remove_pred(s, su, it); if is_new_load isel_add_pred(s, load_su, it); }
    for load_preds { isel_remove_pred(s, su, it); if is_new_load isel_add_pred(s, load_su, it); }
    for node_preds { isel_remove_pred(s, su, it); isel_add_pred(s, new_su, it); }
    for node_succs {
        succ := it.su;
        d := it; d.su = su;
        isel_remove_pred(s, succ, d);
        d.su = new_su;
        isel_add_pred(s, succ, d);
    }
    for chain_succs {
        succ := it.su;
        d := it; d.su = su;
        isel_remove_pred(s, succ, d);
        if is_new_load { d.su = load_su; isel_add_pred(s, succ, d); }
    }
    // Add a data dependency to reflect that NewSU reads the value defined by LoadSU.
    isel_add_pred(s, new_su, .{su = load_su, latency = s.sunits[load_su].latency});
    // AvailableQueue->addNode: the Sethi-Ullman numbers of the new units
    if is_new_load isel_calc_sethi_ullman(s, load_su);
    if is_new_n isel_calc_sethi_ullman(s, new_su);
    if s.sunits[new_su].num_succs_left == 0 s.sunits[new_su].is_available = true;
    return new_su;
}

// isOperandOf(SU, N): one of SU's glued nodes is an operand of N
isel_su_is_operand_of :: (s: *Isel_Sched, su: u32, n: u32) -> bool {
    dag := s.st.dag;
    g := s.sunits[su].node;
    while g != ISEL_NO_NODE {
        for i: 0..cast(s64) isel_num_operands(dag, n) - 1 if isel_operand(dag, n, cast(u32) i).node == g return true;
        g = isel_glued_node(dag, g);
    }
    return false;
}
