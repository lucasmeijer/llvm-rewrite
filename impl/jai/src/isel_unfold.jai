// Unfolding a folded load out of a selected node while scheduling (the scheduler has to duplicate a flags producer
// that has a memory operand). Ported from llvm/lib/Target/X86/X86InstrInfo.cpp (unfoldMemoryOperand, the
// SelectionDAG version; getLoadRegOpcode / getStoreRegOpcode via ra_load_store_reg_opcode) and
// llvm/lib/CodeGen/SelectionDAG/ScheduleDAGRRList.cpp (TryUnfoldSU).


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

// ---------------------------------------------------------------- ClusterNeighboringLoads

// X86InstrInfo::areLoadsFromSameBasePtr: plain loads with the same base / scale / index / segment / chain and constant
// displacements. Returns (ok, offset1, offset2).
x86_are_loads_from_same_base_ptr :: (dag: *Sel_Dag, l1: u32, l2: u32) -> (bool, s64, s64) {
    if !isel_is_machine_node(dag, l1) || !isel_is_machine_node(dag, l2) return false, 0, 0;
    is_load_opcode :: (o: u32) -> bool {
        return o == X86.MOV8rm || o == X86.MOV16rm || o == X86.MOV32rm || o == X86.MOV64rm || o == X86.LD_Fp32m ||
               o == X86.LD_Fp64m || o == X86.LD_Fp80m || o == X86.MOVSSrm || o == X86.MOVSSrm_alt || o == X86.MOVSDrm ||
               o == X86.MOVSDrm_alt || o == X86.MMX_MOVD64rm || o == X86.MMX_MOVQ64rm || o == X86.MOVAPSrm ||
               o == X86.MOVUPSrm || o == X86.MOVAPDrm || o == X86.MOVUPDrm || o == X86.MOVDQArm || o == X86.MOVDQUrm;
        // (the AVX / AVX-512 / mask loads: not selected here)
    }
    if !is_load_opcode(isel_machine_opc(dag, l1)) || !is_load_opcode(isel_machine_opc(dag, l2)) return false, 0, 0;
    same :: (dag: *Sel_Dag, a: u32, b: u32, i: u32) -> bool { return isel_operand(dag, a, i) == isel_operand(dag, b, i); }
    // All operands except the displacement should match (AddrBaseReg 0, AddrScaleAmt 1, AddrIndexReg 2,
    // AddrSegmentReg 4), and the chain operand (5).
    if !same(dag, l1, l2, 0) || !same(dag, l1, l2, 1) || !same(dag, l1, l2, 2) || !same(dag, l1, l2, 4) return false, 0, 0;
    if !same(dag, l1, l2, 5) return false, 0, 0;
    d1 := isel_operand(dag, l1, 3); d2 := isel_operand(dag, l2, 3);
    if !isel_is_constant(dag, d1.node) || !isel_is_constant(dag, d2.node) return false, 0, 0;
    return true, sd_const_sext(dag, d1.node), sd_const_sext(dag, d2.node);
}

// X86InstrInfo::shouldScheduleLoadsNear (64-bit)
x86_should_schedule_loads_near :: (dag: *Sel_Dag, l1: u32, l2: u32, off1: s64, off2: s64, num_loads: u32) -> bool {
    if (off2 - off1) / 8 > 64 return false;
    o1 := isel_machine_opc(dag, l1); o2 := isel_machine_opc(dag, l2);
    if o1 != o2 return false;   // FIXME: overly conservative?
    if o1 == X86.LD_Fp32m || o1 == X86.LD_Fp64m || o1 == X86.LD_Fp80m || o1 == X86.MMX_MOVD64rm || o1 == X86.MMX_MOVQ64rm return false;
    vt := isel_node_vt(dag, l1, 0);
    if vt == .i8 || vt == .i16 || vt == .i32 || vt == .i64 || vt == .f32 || vt == .f64 {
        if num_loads return false;
    } else {
        // XMM registers. In 64-bit mode we can be a bit more aggressive since we have 16 of them to play with.
        if num_loads >= 3 return false;
    }
    return true;
}

// CloneNodeWithValues: MorphNodeTo with new result types (and an extra operand), keeping the memory references
isel_clone_node_with_values :: (dag: *Sel_Dag, n: u32, vts: [] MVT, extra: SDValue) {
    ops: [..] SDValue; ops.allocator = temp;
    for i: 0..cast(s64) isel_num_operands(dag, n) - 1 array_add(*ops, isel_operand(dag, n, cast(u32) i));
    if !sd_is_null(extra) array_add(*ops, extra);
    mmo := dag.n_mmo[n]; nmmo := dag.n_nmmo[n];
    aux := dag.n_aux[n]; aux2 := dag.n_aux2[n]; sub := dag.n_sub[n]; mvt := dag.n_mem_vt[n];
    r := sd_morph_node_to(dag, n, dag.n_opc[n], sd_get_vt_list_arr(dag, vts), ops);
    assert(r == n, "glue results are never CSE'd");
    dag.n_mmo[n] = mmo; dag.n_nmmo[n] = nmmo; dag.n_aux[n] = aux; dag.n_aux2[n] = aux2; dag.n_sub[n] = sub; dag.n_mem_vt[n] = mvt;
}

// AddGlue
isel_add_glue :: (dag: *Sel_Dag, n: u32, glue: SDValue, add_glue: bool) -> bool {
    // Don't add glue from a node to itself.
    if !sd_is_null(glue) && glue.node == n return false;
    nops := isel_num_operands(dag, n);
    // Don't add a glue operand to something that already uses glue.
    if !sd_is_null(glue) && isel_value_type(dag, isel_operand(dag, n, nops - 1)) == .Glue return false;
    // Don't add glue to something that already has a glue value.
    nv := isel_num_values(dag, n);
    if isel_node_vt(dag, n, nv - 1) == .Glue return false;
    vts: [..] MVT; vts.allocator = temp;
    for i: 0..cast(s64) nv - 1 array_add(*vts, isel_node_vt(dag, n, cast(u32) i));
    if add_glue array_add(*vts, .Glue);
    isel_clone_node_with_values(dag, n, vts, glue);
    return true;
}

// RemoveUnusedGlue
isel_remove_unused_glue :: (dag: *Sel_Dag, n: u32) {
    nv := isel_num_values(dag, n);
    vts: [..] MVT; vts.allocator = temp;
    for i: 0..cast(s64) nv - 2 array_add(*vts, isel_node_vt(dag, n, cast(u32) i));
    isel_clone_node_with_values(dag, n, vts, SD_NULL);
}

// ScheduleDAGSDNodes::ClusterNeighboringLoads
isel_cluster_neighboring_loads :: (dag: *Sel_Dag, node: u32) {
    nops := isel_num_operands(dag, node);
    if nops == 0 return;
    chain := isel_operand(dag, node, nops - 1);
    if isel_value_type(dag, chain) != .Other return;
    has_tied_input :: (dag: *Sel_Dag, n: u32) -> bool {
        opc := isel_machine_opc(dag, n);
        for i: 0..cast(s64) mcid_num_operands(opc) - 1 if mcid_tied_to(opc, cast(u32) i) != -1 return true;
        return false;
    }
    base := node;
    if has_tied_input(dag, base) return;
    Off :: struct { off: s64; n: u32; }
    o2s: [..] Off; o2s.allocator = temp;   // O2SMap (first insertion wins)
    offsets: [..] s64; offsets.allocator = temp;
    visited: [..] u32; visited.allocator = temp;
    insert :: (o2s: *[..] Off, off: s64, n: u32) -> bool {
        for o2s.* if it.off == off return false;
        array_add(o2s, .{off, n});
        return true;
    }
    cluster := false;
    use_count := 0;
    u := dag.n_first_use[chain.node];
    while u != SD_NULL_NODE && use_count < 100 {
        defer { u = dag.uses[u].next; use_count += 1; }
        if dag.uses[u].res != chain.res continue;
        user := dag.uses[u].user;
        if user == node || array_find(visited, user) continue;
        array_add(*visited, user);
        ok, off1, off2 := x86_are_loads_from_same_base_ptr(dag, base, user);
        if !ok || off1 == off2 || has_tied_input(dag, user) continue;
        if insert(*o2s, off1, base) array_add(*offsets, off1);
        insert(*o2s, off2, user);
        array_add(*offsets, off2);
        if off2 < off1 base = user;
        cluster = true;
        use_count = -1;   // Reset UseCount to allow more matches (the defer adds one).
    }
    if !cluster return;
    // Sort them in increasing order.
    quick_sort(offsets, (a: s64, b: s64) -> s64 { return ifx a < b then -1 else ifx a > b then 1 else 0; });
    lookup :: (o2s: [] Off, off: s64) -> u32 { for o2s if it.off == off return it.n; return SD_NULL_NODE; }
    // Check if the loads are close enough.
    loads: [..] u32; loads.allocator = temp;
    num_loads: u32 = 0;
    base_off := offsets[0];
    base_load := lookup(o2s, base_off);
    array_add(*loads, base_load);
    for i: 1..offsets.count - 1 {
        off := offsets[i];
        ld := lookup(o2s, off);
        if !x86_should_schedule_loads_near(dag, base_load, ld, base_off, off, num_loads) break;
        array_add(*loads, ld);
        num_loads += 1;
    }
    if num_loads == 0 return;
    // Cluster loads by adding MVT::Glue outputs and inputs. This also ensure they are scheduled in order of
    // increasing addresses.
    lead := loads[0];
    in_glue := SD_NULL;
    if isel_add_glue(dag, lead, in_glue, true) in_glue = .{lead, isel_num_values(dag, lead) - 1};
    for i: 1..loads.count - 1 {
        out_glue := i < loads.count - 1;
        ld := loads[i];
        // If AddGlue fails, we could leave an unsused glue value. This should not cause any
        if isel_add_glue(dag, ld, in_glue, out_glue) {
            if out_glue in_glue = .{ld, isel_num_values(dag, ld) - 1};
        } else if !out_glue && !sd_is_null(in_glue) {
            isel_remove_unused_glue(dag, in_glue.node);
        }
    }
}

// ScheduleDAGSDNodes::ClusterNodes
isel_cluster_nodes :: (dag: *Sel_Dag) {
    n := isel_all_nodes_first(dag);
    while n != ISEL_NO_NODE {
        nx := isel_all_nodes_next(dag, n);
        if isel_is_machine_node(dag, n) && mcid_may_load(isel_machine_opc(dag, n)) isel_cluster_neighboring_loads(dag, n);
        n = nx;
    }
}

// ---------------------------------------------------------------- PrescheduleNodesWithMultipleUses

// canClobberPhysRegDefs(SuccSU, SU)
isel_can_clobber_phys_reg_defs :: (s: *Isel_Sched, succ_su: u32, su: u32) -> bool {
    dag := s.st.dag;
    n := s.sunits[succ_su].node;
    if n == ISEL_NO_NODE || !isel_is_machine_node(dag, n) return false;
    num_defs := mcid_num_defs(isel_machine_opc(dag, n));
    imp_defs := mcid_implicit_defs(isel_machine_opc(dag, n));
    sun := s.sunits[su].node;
    while sun != ISEL_NO_NODE {
        defer sun = isel_glued_node(dag, sun);
        if !isel_is_machine_node(dag, sun) continue;
        su_imp_defs := mcid_implicit_defs(isel_machine_opc(dag, sun));
        su_mask := isel_node_reg_mask(dag, sun);
        if su_imp_defs.count == 0 && su_mask.count == 0 continue;
        for i: num_defs..isel_num_values(dag, n) - 1 {
            vt := isel_node_vt(dag, n, i);
            if vt == .Glue || vt == .Other continue;
            if !isel_has_any_use_of_value(dag, n, i) continue;
            if i - num_defs >= cast(u32) imp_defs.count continue;
            reg := cast(u32) imp_defs[i - num_defs];
            if su_mask.count && !reg_mask_preserves(su_mask, reg) return true;
            for su_imp_defs if x86_regs_overlap(reg, it) return true;
        }
    }
    return false;
}

// RegReductionPQBase::PrescheduleNodesWithMultipleUses (bu_ls_rr_sort only: not the source order at -O0)
isel_preschedule_nodes_with_multiple_uses :: (s: *Isel_Sched) {
    dag := s.st.dag;
    for su_idx: 0..s.sunits.count - 1 {
        su := cast(u32) su_idx;
        u := *s.sunits[su];
        // For now, only look at nodes with no data successors, such as stores, and exactly one data predecessor.
        if u.num_succs != 0 || u.num_preds != 1 continue;
        // Avoid prescheduling copies to virtual registers.
        n := u.node;
        if n != ISEL_NO_NODE && isel_opcode(dag, n) == ISD.CopyToReg && isel_is_virtual_reg(isel_register_of(dag, isel_operand(dag, n, 1).node)) continue;
        // Skip the node with a FrameSetup (ADJCALLSTACKDOWN) control predecessor.
        frame_setup := false;
        for u.preds {
            if !(it.is_chain || it.is_artificial) continue;
            pn := s.sunits[it.su].node;
            if pn != ISEL_NO_NODE && isel_is_machine_node(dag, pn) && isel_machine_opc(dag, pn) == X86.ADJCALLSTACKDOWN64 { frame_setup = true; break; }
        }
        if frame_setup continue;
        // Locate the single data predecessor.
        pred_su := ISEL_NO_SU;
        for u.preds if !(it.is_chain || it.is_artificial) { pred_su = it.su; break; }
        assert(pred_su != ISEL_NO_SU);
        // Don't rewrite edges that carry physregs.
        if s.sunits[pred_su].has_phys_reg_defs continue;
        // Short-circuit the case where SU is PredSU's only data successor.
        if s.sunits[pred_su].num_succs == 1 continue;
        // Avoid prescheduling to copies from virtual registers.
        if n != ISEL_NO_NODE && isel_opcode(dag, n) == ISD.CopyFromReg && isel_is_virtual_reg(isel_register_of(dag, isel_operand(dag, n, 1).node)) continue;
        // Perform checks on the successors of PredSU.
        ok := true;
        for ps: s.sunits[pred_su].succs {
            if ps.su == su continue;
            // If PredSU has another successor with no data successors, for now don't attempt to choose either.
            if s.sunits[ps.su].num_succs == 0 { ok = false; break; }
            // Don't break physical register dependencies.
            if s.sunits[su].has_phys_reg_clobbers && s.sunits[ps.su].has_phys_reg_defs && isel_can_clobber_phys_reg_defs(s, ps.su, su) { ok = false; break; }
            // Don't introduce graph cycles.
            if isel_is_reachable(s, su, ps.su) { ok = false; break; }
        }
        if !ok continue;
        // Ok, the transformation is safe and the heuristics suggest it is profitable. Update the graph.
        i := 0;
        while i < s.sunits[pred_su].succs.count {
            edge := s.sunits[pred_su].succs[i];
            succ_su := edge.su;
            if succ_su != su {
                // (the edge as seen from SuccSU: its predecessor is PredSU)
                d := edge; d.su = pred_su;
                isel_remove_pred(s, succ_su, d);
                isel_add_pred(s, su, d);
                d.su = su;
                isel_add_pred(s, succ_su, d);
                i -= 1;
            }
            i += 1;
        }
    }
}
isel_no_preschedule := false;   // llc -jai-no-preschedule
isel_sched_burr := false;      // llc -jai-sched-burr (the list-burr picker; LLVM x86 never uses it by default)
