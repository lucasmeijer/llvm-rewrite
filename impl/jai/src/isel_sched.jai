// Pre-RA SelectionDAG scheduling for -O0: the "source" list scheduler (createSourceListDAGScheduler, used when
// OptLevel == None): ScheduleDAGRRList bottom-up list scheduling with the src_ls_rr_sort priority, over the
// SUnit graph built by ScheduleDAGSDNodes::BuildSchedGraph.
// Ported from llvm/lib/CodeGen/SelectionDAG/ScheduleDAGSDNodes.cpp (BuildSchedUnits, AddSchedEdges,
// isPassiveNode, CheckForPhysRegDependency) and ScheduleDAGRRList.cpp (ListScheduleBottomUp,
// ReleasePredecessors, ScheduleNodeBottomUp, DelayForLiveRegsBottomUp, FindCallSeqStart, IsChainDependent).
//
// Latencies are unit (forceUnitLatencies() is true for the source scheduler; TokenFactors are 0), there is no
// hazard recognizer (X86's default one is disabled) and the queue has no ready filter, as in LLVM. Heights and
// depths are SUnit's lazily recomputed values (setHeightDirty/setHeightToAtLeast); src_ls_rr_sort falls back to
// BURRSort (physreg defs, Sethi-Ullman numbers, call operands, closestSucc, calcMaxScratches, BUCompareLatency,
// queue id). Not done: ClusterNeighboringLoads.
// - When every available node interferes with a live physical register we backtrack or clone the defining node
//   like LLVM (BacktrackBottomUp, CopyAndMoveSuccessors); cross-class copies (InsertCopiesAndMoveSuccs) and
//   unfolding of memory operands fail loudly.

Isel_Dep :: struct {
    su: u32;          // the other SUnit
    is_chain: bool;   // SDep::Barrier (chain) vs SDep::Data
    reg: u32;         // assigned physical register (0 = none)
    is_artificial: bool;   // SDep::Order/Artificial (added by the scheduler; is_chain false, reg 0)
    latency: u32;
}

Isel_SUnit :: struct {
    node: u32;                 // the bottom node of the glued group (SUnit::getNode())
    preds: [..] Isel_Dep;
    succs: [..] Isel_Dep;
    num_preds_left: s32;
    num_succs_left: s32;
    is_call: bool;
    is_call_op: bool;
    is_available: bool;
    is_scheduled: bool;
    is_pending: bool;
    is_schedule_low: bool;
    node_queue_id: u32;        // 0 = not in the queue
    orig: u32;                 // OrigNode: itself, or the SUnit this one was cloned from
    is_cloned: bool;
    latency: u32;
    height: u32;
    depth: u32;
    height_current: bool;
    depth_current: bool;
    num_preds: u32;            // data predecessors / successors (NumPreds / NumSuccs)
    num_succs: u32;
    has_phys_reg_defs: bool;
    has_phys_reg_clobbers: bool;
    is_vreg_cycle: bool;
    sethi_ullman: u32;
    copy_src_rc: s32 = -1;     // CopySrcRC / CopyDstRC: a physical register copy SUnit (node = ISEL_NO_NODE)
    copy_dst_rc: s32 = -1;
}

Isel_Sched :: struct {
    st: *Isel_State;
    sunits: [..] Isel_SUnit;
    sequence: [..] u32;        // SUnit indices, top-down after scheduling
    queue: [..] u32;           // AvailableQueue (RegReductionPriorityQueue<src_ls_rr_sort>)
    queue_id_counter: u32;
    live_reg_defs: [..] u32;   // by reg (index NUM_TARGET_REGS = CallResource); SUnit + 1, 0 = none
    live_reg_gens: [..] u32;
    num_live_regs: s32;
    interferences: [..] u32;
    interference_regs: [..] [..] u32;   // parallel to interferences (LRegsMap)
    pending: [..] u32;         // PendingQueue (only used while backtracking)
    cur_cycle: u32;
    min_available_cycle: u32;
    call_seq_end_for_start: Table(u32, u32);
}

ISEL_NO_SU : u32 : 0xFFFF_FFFF;
ISEL_SCHED_DEBUG :: false;

// ScheduleDAGSDNodes::isPassiveNode: a non-scheduled leaf
isel_is_passive_node :: (dag: *Sel_Dag, n: u32) -> bool {
    o := isel_opcode(dag, n);
    if o == {
      case ISD.Constant; #through; case ISD.TargetConstant; #through; case ISD.ConstantFP; #through;
      case ISD.TargetConstantFP; #through; case ISD.Register; #through; case ISD.RegisterMask; #through;
      case ISD.GlobalAddress; #through; case ISD.TargetGlobalAddress; #through; case ISD.GlobalTLSAddress; #through;
      case ISD.TargetGlobalTLSAddress; #through; case ISD.BasicBlock; #through; case ISD.FrameIndex; #through;
      case ISD.TargetFrameIndex; #through; case ISD.ConstantPool; #through; case ISD.TargetConstantPool; #through;
      case ISD.TargetIndex; #through; case ISD.JumpTable; #through; case ISD.TargetJumpTable; #through;
      case ISD.ExternalSymbol; #through; case ISD.TargetExternalSymbol; #through; case ISD.MCSymbol; #through;
      case ISD.BlockAddress; #through; case ISD.TargetBlockAddress; #through; case ISD.EntryToken; #through;
      case ISD.MDNODE_SDNODE;
        return true;
    }
    return false;
}

// SDNode::getGluedNode: the node whose glue result is this node's last operand
isel_glued_node :: (dag: *Sel_Dag, n: u32) -> u32 {
    nops := isel_num_operands(dag, n);
    if nops == 0 return ISEL_NO_NODE;
    last := isel_operand(dag, n, nops - 1);
    if isel_value_type(dag, last) != .Glue return ISEL_NO_NODE;
    return last.node;
}

isel_machine_opc :: inline (dag: *Sel_Dag, n: u32) -> u32 { return ~isel_opcode(dag, n); }
isel_is_machine_node :: inline (dag: *Sel_Dag, n: u32) -> bool { return isel_is_machine_opcode(isel_opcode(dag, n)); }

isel_new_sunit :: (s: *Isel_Sched, n: u32) -> u32 {
    su := array_add(*s.sunits);
    su.node = n;
    su.orig = cast(u32) (s.sunits.count - 1);
    su.preds.allocator = temp;
    su.succs.allocator = temp;
    return cast(u32) (s.sunits.count - 1);
}

// BuildSchedUnits: one SUnit per glued group of non-passive nodes reachable from the root.
isel_build_sched_units :: (s: *Isel_Sched) {
    dag := s.st.dag;
    // Reset the node ids (used as SUnit numbers) and the worklist marks.
    // visited set: dense by node row (rows are < n_opc.count)
    visited: [..] bool;
    visited.allocator = temp;
    array_resize(*visited, dag.n_opc.count, initialize = false);
    memset(visited.data, 0, visited.count);
    n := isel_all_nodes_first(dag);
    while n != ISEL_NO_NODE { isel_set_node_id(dag, n, -1); n = isel_all_nodes_next(dag, n); }

    worklist: [..] u32;
    worklist.allocator = temp;
    call_sunits: [..] u32;
    call_sunits.allocator = temp;
    root := isel_root(dag).node;
    array_add(*worklist, root);
    visited[root] = true;
    while worklist.count {
        ni := pop(*worklist);
        // Add all operands to the worklist unless they've already been added.
        for i: 0..(cast(s64) isel_num_operands(dag, ni)) - 1 {
            op := isel_operand(dag, ni, cast(u32) i).node;
            if visited[op] continue;
            visited[op] = true;
            array_add(*worklist, op);
        }
        if isel_is_passive_node(dag, ni) continue;   // Leaf node, e.g. a TargetImmediate.
        // If this node has already been processed, stop now.
        if isel_node_id(dag, ni) != -1 continue;

        su := isel_new_sunit(s, ni);
        // See if anything is glued to this node, if so, add them to glued nodes. Nodes can have at most one glue
        // input and one glue output. Glue is required to be the last operand and result of a node.
        // Scan up to find glued preds.
        g := ni;
        while true {
            gn := isel_glued_node(dag, g);
            if gn == ISEL_NO_NODE break;
            g = gn;
            assert(isel_node_id(dag, g) == -1, "Node already inserted!");
            isel_set_node_id(dag, g, cast(s32) su);
            if isel_is_machine_node(dag, g) && mcid_has(isel_machine_opc(dag, g), MCID.Call) s.sunits[su].is_call = true;
        }
        // Scan down to find any glued succs.
        g = ni;
        while isel_node_vt(dag, g, isel_num_values(dag, g) - 1) == .Glue {
            glue_res := isel_num_values(dag, g) - 1;
            has_glue_use := false;
            for u: isel_users(dag, g) {
                if isel_is_operand_of(dag, SDValue.{g, glue_res}, u) {
                    has_glue_use = true;
                    assert(isel_node_id(dag, g) == -1, "Node already inserted!");
                    isel_set_node_id(dag, g, cast(s32) su);
                    g = u;
                    if isel_is_machine_node(dag, g) && mcid_has(isel_machine_opc(dag, g), MCID.Call) s.sunits[su].is_call = true;
                    break;
                }
            }
            if !has_glue_use break;
        }
        if s.sunits[su].is_call array_add(*call_sunits, su);
        // Schedule zero-latency TokenFactor below any nodes that may increase the schedule length.
        if isel_opcode(dag, ni) == ISD.TokenFactor s.sunits[su].is_schedule_low = true;
        // Now all glued nodes are in this SUnit: N is the last (bottom) node.
        s.sunits[su].node = g;
        assert(isel_node_id(dag, g) == -1, "Node already inserted!");
        isel_set_node_id(dag, g, cast(s32) su);
    }

    // Find all call operands.
    while call_sunits.count {
        su := pop(*call_sunits);
        g := s.sunits[su].node;
        while g != ISEL_NO_NODE {
            defer g = isel_glued_node(dag, g);
            if isel_opcode(dag, g) != ISD.CopyToReg continue;
            src := isel_operand(dag, g, 2).node;
            if isel_is_passive_node(dag, src) continue;   // Not scheduled.
            s.sunits[isel_node_id(dag, src)].is_call_op = true;
        }
    }
}

// CheckForPhysRegDependency: a data edge through a CopyToReg of a physical register whose class is
// "expensive or impossible to copy" (EFLAGS) carries the register; cheap ones are dropped (Cost >= 0).
isel_phys_reg_dependency :: (dag: *Sel_Dag, def: u32, user: u32, op: u32) -> u32 {
    if op != 2 || isel_opcode(dag, user) != ISD.CopyToReg return 0;
    reg := isel_register_of(dag, isel_operand(dag, user, 1).node);
    if isel_is_virtual_reg(reg) return 0;
    res_no := isel_operand(dag, user, 2).res;
    phys: u32 = 0;
    if isel_opcode(dag, def) == ISD.CopyFromReg && isel_register_of(dag, isel_operand(dag, def, 1).node) == reg {
        phys = reg;
    } else if isel_is_machine_node(dag, def) {
        opc := isel_machine_opc(dag, def);
        if res_no >= x86_desc(opc).num_defs && array_find(mcid_implicit_defs(opc), cast(u16) reg) phys = reg;
    }
    if phys == 0 return 0;
    rc := x86_min_phys_reg_class(phys);
    if rc >= 0 && x86_rc_copy_cost(cast(u32) rc) < 0 return phys;   // expensiveOrImpossibleToCopy: keep the physreg dep
    return 0;
}

// AddSchedEdges
isel_add_sched_edges :: (s: *Isel_Sched) {
    dag := s.st.dag;
    // computeLatency (unit latencies; TokenFactor 0)
    for * s.sunits it.latency = ifx isel_opcode(dag, it.node) == ISD.TokenFactor then cast(u32) 0 else 1;
    for * su, su_idx: s.sunits {
        n := su.node;
        while n != ISEL_NO_NODE {
            defer n = isel_glued_node(dag, n);
            if isel_is_machine_node(dag, n) && mcid_implicit_defs(isel_machine_opc(dag, n)).count {
                su.has_phys_reg_clobbers = true;
                num_used := isel_count_results(dag, n);
                while num_used != 0 && !isel_has_any_use_of_value(dag, n, num_used - 1) num_used -= 1;
                if num_used > x86_desc(isel_machine_opc(dag, n)).num_defs su.has_phys_reg_defs = true;
            }
            for i: 0..(cast(s64) isel_num_operands(dag, n)) - 1 {
                opv := isel_operand(dag, n, cast(u32) i);
                op_n := opv.node;
                if isel_is_passive_node(dag, op_n) continue;   // Not scheduled.
                op_su := cast(u32) isel_node_id(dag, op_n);
                if op_su == cast(u32) su_idx continue;   // In the same group.
                is_chain := isel_value_type(dag, opv) == .Other;
                reg := ifx is_chain then cast(u32) 0 else isel_phys_reg_dependency(dag, op_n, n, cast(u32) i);
                // If this is a ctrl dep, latency is 1 (0 from a TokenFactor); data edges take the def's latency.
                lat := ifx is_chain then cast(u32) 1 else s.sunits[op_su].latency;
                if is_chain && isel_opcode(dag, op_n) == ISD.TokenFactor lat = 0;
                isel_add_pred(s, cast(u32) su_idx, .{su = op_su, is_chain = is_chain, reg = reg, latency = lat});
            }
        }
    }
}

// SUnit::addPred (an overlapping edge, same SUnit/kind/register, is not added twice)
isel_add_pred :: (s: *Isel_Sched, su: u32, d: Isel_Dep) {
    for * pd: s.sunits[su].preds if pd.su == d.su && pd.is_chain == d.is_chain && pd.reg == d.reg && pd.is_artificial == d.is_artificial {
        // Extend the latency if needed.
        if pd.latency < d.latency {
            for * sd: s.sunits[d.su].succs if sd.su == su && sd.is_chain == d.is_chain && sd.reg == d.reg && sd.is_artificial == d.is_artificial { sd.latency = d.latency; break; }
            pd.latency = d.latency;
            isel_set_depth_dirty(s, su);
            isel_set_height_dirty(s, d.su);
        }
        return;
    }
    if !d.is_chain && !d.is_artificial { s.sunits[su].num_preds += 1; s.sunits[d.su].num_succs += 1; }
    array_add(*s.sunits[su].preds, d);
    if !s.sunits[d.su].is_scheduled s.sunits[su].num_preds_left += 1;
    array_add(*s.sunits[d.su].succs, .{su = su, is_chain = d.is_chain, reg = d.reg, is_artificial = d.is_artificial, latency = d.latency});
    if !s.sunits[su].is_scheduled s.sunits[d.su].num_succs_left += 1;
    isel_set_depth_dirty(s, su);
    isel_set_height_dirty(s, d.su);
}

// SUnit::setDepthDirty / setHeightDirty / setHeightToAtLeast / getHeight / getDepth (ComputeHeight/ComputeDepth)
isel_set_depth_dirty :: (s: *Isel_Sched, su: u32) {
    if !s.sunits[su].depth_current return;
    work: [..] u32; work.allocator = temp;
    array_add(*work, su);
    while work.count {
        x := pop(*work);
        s.sunits[x].depth_current = false;
        for s.sunits[x].succs if s.sunits[it.su].depth_current array_add(*work, it.su);
    }
}
isel_set_height_dirty :: (s: *Isel_Sched, su: u32) {
    if !s.sunits[su].height_current return;
    work: [..] u32; work.allocator = temp;
    array_add(*work, su);
    while work.count {
        x := pop(*work);
        s.sunits[x].height_current = false;
        for s.sunits[x].preds if s.sunits[it.su].height_current array_add(*work, it.su);
    }
}
isel_height :: (s: *Isel_Sched, su: u32) -> u32 {
    if !s.sunits[su].height_current {
        work: [..] u32; work.allocator = temp;
        array_add(*work, su);
        while work.count {
            cur := work[work.count - 1];
            descended := false;
            for s.sunits[cur].succs if !s.sunits[it.su].height_current { array_add(*work, it.su); descended = true; break; }
            if descended continue;
            work.count -= 1;
            mx: u32 = 0;
            for s.sunits[cur].succs mx = max(mx, s.sunits[it.su].height + it.latency);
            s.sunits[cur].height = mx;
            s.sunits[cur].height_current = true;
        }
    }
    return s.sunits[su].height;
}
isel_depth :: (s: *Isel_Sched, su: u32) -> u32 {
    if !s.sunits[su].depth_current {
        work: [..] u32; work.allocator = temp;
        array_add(*work, su);
        while work.count {
            cur := work[work.count - 1];
            descended := false;
            for s.sunits[cur].preds if !s.sunits[it.su].depth_current { array_add(*work, it.su); descended = true; break; }
            if descended continue;
            work.count -= 1;
            mx: u32 = 0;
            for s.sunits[cur].preds mx = max(mx, s.sunits[it.su].depth + it.latency);
            s.sunits[cur].depth = mx;
            s.sunits[cur].depth_current = true;
        }
    }
    return s.sunits[su].depth;
}
isel_set_height_to_at_least :: (s: *Isel_Sched, su: u32, h: u32) {
    if h <= isel_height(s, su) return;
    isel_set_height_dirty(s, su);
    s.sunits[su].height = h;
    s.sunits[su].height_current = true;
}

// CalcNodeSethiUllmanNumber (chain preds ignored)
isel_calc_sethi_ullman :: (s: *Isel_Sched, su: u32) -> u32 {
    if s.sunits[su].sethi_ullman != 0 return s.sunits[su].sethi_ullman;
    Work :: struct { su: u32; processed: s64; }
    work: [..] Work; work.allocator = temp;
    array_add(*work, .{su, 0});
    while work.count {
        t := *work[work.count - 1];
        all_known := true;
        p := t.processed;
        while p < s.sunits[t.su].preds.count {
            pd := s.sunits[t.su].preds[p];
            if !pd.is_chain && !pd.is_artificial && s.sunits[pd.su].sethi_ullman == 0 {
                t.processed = p + 1;
                array_add(*work, .{pd.su, 0});
                all_known = false;
                break;
            }
            p += 1;
        }
        if !all_known continue;
        cur := work[work.count - 1].su;
        num: u32 = 0; extra: u32 = 0;
        for s.sunits[cur].preds {
            if it.is_chain || it.is_artificial continue;
            ps := s.sunits[it.su].sethi_ullman;
            if ps > num { num = ps; extra = 0; }
            else if ps == num extra += 1;
        }
        num += extra;
        if num == 0 num = 1;
        s.sunits[cur].sethi_ullman = num;
        work.count -= 1;
    }
    return s.sunits[su].sethi_ullman;
}

// RegReductionPQBase::getNodePriority
isel_node_priority :: (s: *Isel_Sched, su: u32) -> u32 {
    dag := s.st.dag;
    n := s.sunits[su].node;
    opc: u32 = ifx n == ISEL_NO_NODE then cast(u32) 0 else isel_opcode(dag, n);
    if opc == ISD.TokenFactor || opc == ISD.CopyToReg return 0;
    // (LLVM also compares getOpcode() with TargetOpcode::EXTRACT_SUBREG / SUBREG_TO_REG / INSERT_SUBREG, but a
    //  machine node's getOpcode() is ~MachineOpcode, so that test never fires: not ported)
    u := *s.sunits[su];
    if u.num_succs == 0 && u.num_preds != 0 return 0xffff;
    if u.num_preds == 0 && u.num_succs != 0 return 0;
    return u.sethi_ullman;
}

// SUnit::removePred (order-preserving erase, like SmallVector::erase)
isel_remove_pred :: (s: *Isel_Sched, su: u32, d: Isel_Dep) {
    same :: (a: Isel_Dep, b: Isel_Dep) -> bool { return a.su == b.su && a.is_chain == b.is_chain && a.reg == b.reg && a.is_artificial == b.is_artificial; }
    preds := *s.sunits[su].preds;
    k := -1;
    for preds.* if same(it, d) { k = it_index; break; }
    if k < 0 return;
    array_ordered_remove_by_index(preds, k);
    succs := *s.sunits[d.su].succs;
    p := d; p.su = su;
    for succs.* if same(it, p) { array_ordered_remove_by_index(succs, it_index); break; }
    if !d.is_chain && !d.is_artificial { s.sunits[su].num_preds -= 1; s.sunits[d.su].num_succs -= 1; }
    if !s.sunits[d.su].is_scheduled s.sunits[su].num_preds_left -= 1;
    if !s.sunits[su].is_scheduled s.sunits[d.su].num_succs_left -= 1;
    isel_set_depth_dirty(s, su);
    isel_set_height_dirty(s, d.su);
}

isel_dep_latency :: (s: *Isel_Sched, d: Isel_Dep, def_su: u32) -> u32 {
    if d.is_artificial return 0;
    n := s.sunits[def_su].node;
    is_tf := n != ISEL_NO_NODE && isel_opcode(s.st.dag, n) == ISD.TokenFactor;
    if is_tf return 0;
    return 1;
}

// The queue's Picker: src_ls_rr_sort at every level. createDefaultScheduler (SelectionDAGISel.cpp) picks
// createSourceListDAGScheduler at -O0 and whenever ST.enableMachineScheduler() && enableMachineSchedDefaultSched(),
// which X86Subtarget always returns (X86Subtarget.h), so X86's ILP/RegPressure preference is never consulted.
// (llc -O2 output equals llc -O2 -pre-RA-sched=source.) The BURR picker (bu_ls_rr_sort) is kept for
// -jai-sched-burr.
isel_queue_less :: (s: *Isel_Sched, left: u32, right: u32) -> bool {
    if !isel_sched_burr return isel_src_ls_rr_sort(s, left, right);
    if s.sunits[left].is_schedule_low != s.sunits[right].is_schedule_low return !s.sunits[left].is_schedule_low;
    return isel_burr_sort(s, left, right);
}

// src_ls_rr_sort: true if `right` should be scheduled (bottom-up) before `left`
isel_src_ls_rr_sort :: (s: *Isel_Sched, left: u32, right: u32) -> bool {
    lo := isel_node_ordering(s, left);
    ro := isel_node_ordering(s, right);
    // checkSpecialNodes: schedule-low nodes (TokenFactors) go below
    if s.sunits[left].is_schedule_low != s.sunits[right].is_schedule_low return !s.sunits[left].is_schedule_low;
    // Prefer an ordering where the lower the non-zero order number, the higher the preference.
    if (lo || ro) && lo != ro return lo != 0 && (lo < ro || ro == 0);
    return isel_burr_sort(s, left, right);
}

// BURRSort
isel_burr_sort :: (s: *Isel_Sched, left: u32, right: u32) -> bool {
    l := *s.sunits[left]; r := *s.sunits[right];
    dag := s.st.dag;
    // Schedule physical register definitions close to their use.
    if l.has_phys_reg_defs != r.has_phys_reg_defs return !l.has_phys_reg_defs && r.has_phys_reg_defs;
    // Prioritize by Sethi-Ulmann number and push CopyToReg nodes down.
    lp := isel_node_priority(s, left);
    rp := isel_node_priority(s, right);
    // Be really careful about hoisting call operands above previous calls.
    if l.is_call && r.is_call_op {
        nv := isel_num_values(dag, r.node);
        rp = ifx rp > nv then rp - nv else 0;
    }
    if r.is_call && l.is_call_op {
        nv := isel_num_values(dag, l.node);
        lp = ifx lp > nv then lp - nv else 0;
    }
    if lp != rp return lp > rp;
    // One or both of the nodes are calls and their sethi-ullman numbers are the same, then keep source order.
    if l.is_call || r.is_call {
        lo := isel_node_ordering(s, left); ro := isel_node_ordering(s, right);
        if (lo || ro) && lo != ro return lo != 0 && (lo < ro || ro == 0);
    }
    // Try schedule def + use closer when Sethi-Ullman numbers are the same.
    ld := isel_closest_succ(s, left); rd := isel_closest_succ(s, right);
    if ld != rd return ld < rd;
    // How many registers becomes live when the node is scheduled.
    ls := isel_calc_max_scratches(s, left); rs := isel_calc_max_scratches(s, right);
    if ls != rs return ls > rs;
    // Comparing latency against a call makes little sense unless the node is register pressure-neutral.
    if (l.is_call && rp > 0) || (r.is_call && lp > 0) return l.node_queue_id > r.node_queue_id;
    // Do not compare latencies when one or both of the nodes are calls.
    if !(l.is_call || r.is_call) {
        res := isel_bu_compare_latency(s, left, right);
        if res != 0 return res > 0;
    } else {
        lh := isel_height(s, left); rh := isel_height(s, right);
        if lh != rh return lh > rh;
        ldp := isel_depth(s, left); rdp := isel_depth(s, right);
        if ldp != rdp return ldp < rdp;
    }
    return l.node_queue_id > r.node_queue_id;
}

// closestSucc
isel_closest_succ :: (s: *Isel_Sched, su: u32) -> u32 {
    mx: u32 = 0;
    for s.sunits[su].succs {
        if it.is_chain || it.is_artificial continue;   // ignore chain succs
        h := isel_height(s, it.su);
        n := s.sunits[it.su].node;
        if n != ISEL_NO_NODE && isel_opcode(s.st.dag, n) == ISD.CopyToReg h = isel_closest_succ(s, it.su) + 1;
        if h > mx mx = h;
    }
    return mx;
}
// calcMaxScratches
isel_calc_max_scratches :: (s: *Isel_Sched, su: u32) -> u32 {
    n: u32 = 0;
    for s.sunits[su].preds if !it.is_chain && !it.is_artificial n += 1;
    return n;
}
// hasVRegCycleUse
isel_has_vreg_cycle_use :: (s: *Isel_Sched, su: u32) -> bool {
    if s.sunits[su].is_vreg_cycle return false;
    for s.sunits[su].preds {
        if it.is_chain || it.is_artificial continue;
        p := s.sunits[it.su];
        if p.is_vreg_cycle && p.node != ISEL_NO_NODE && isel_opcode(s.st.dag, p.node) == ISD.CopyFromReg return true;
    }
    return false;
}
// BUCompareLatency (checkPref false; no hazard recognizer)
isel_bu_compare_latency :: (s: *Isel_Sched, left: u32, right: u32) -> s64 {
    lpen: s64 = ifx isel_has_vreg_cycle_use(s, left) then 1 else 0;
    rpen: s64 = ifx isel_has_vreg_cycle_use(s, right) then 1 else 0;
    lh := cast(s64) isel_height(s, left) + lpen;
    rh := cast(s64) isel_height(s, right) + rpen;
    lstall := cast(s64) s.cur_cycle < lh;
    rstall := cast(s64) s.cur_cycle < rh;
    if lstall {
        if !rstall return 1;
        if lh != rh { if lh > rh return 1; return -1; }
    } else if rstall return -1;
    if lh != rh { if lh > rh return 1; return -1; }
    ld := cast(s64) isel_depth(s, left) - lpen;
    rd := cast(s64) isel_depth(s, right) - rpen;
    if ld != rd { if ld < rd return 1; return -1; }
    if s.sunits[left].latency != s.sunits[right].latency { if s.sunits[left].latency > s.sunits[right].latency return 1; return -1; }
    return 0;
}

isel_node_ordering :: (s: *Isel_Sched, su: u32) -> u32 {
    n := s.sunits[su].node;
    if n == ISEL_NO_NODE return 0;
    return s.st.dag.n_order[n];
}

isel_queue_push :: (s: *Isel_Sched, su: u32) {
    s.queue_id_counter += 1;
    s.sunits[su].node_queue_id = s.queue_id_counter;
    array_add(*s.queue, su);
}

isel_queue_pop :: (s: *Isel_Sched) -> u32 {
    if s.queue.count == 0 return ISEL_NO_SU;
    best := 0;
    for i: 1..min(s.queue.count, 1000) - 1 if isel_queue_less(s, s.queue[best], s.queue[i]) best = i;   // (only the first 1000)
    v := s.queue[best];
    // popFromQueue: swap with the back, then pop
    if best != s.queue.count - 1 s.queue[best] = s.queue[s.queue.count - 1];
    s.queue.count -= 1;
    s.sunits[v].node_queue_id = 0;
    return v;
}

isel_call_resource :: inline () -> u32 { return cast(u32) X86.NUM_TARGET_REGS; }

// ReleasePred / ReleasePredecessors
isel_release_predecessors :: (s: *Isel_Sched, su: u32) {
    dag := s.st.dag;
    for pred: s.sunits[su].preds {
        p := *s.sunits[pred.su];
        p.num_succs_left -= 1;
        if p.num_succs_left == 0 {
            isel_set_height_to_at_least(s, pred.su, isel_height(s, su) + pred.latency);
            if isel_height(s, pred.su) < s.min_available_cycle s.min_available_cycle = isel_height(s, pred.su);
            p = *s.sunits[pred.su];
            p.is_available = true;
            if p.node_queue_id == 0 isel_queue_push(s, pred.su);
        }
        if pred.reg != 0 {
            // This is a physical register dependency and it's impossible or expensive to copy the register. Make
            // sure nothing that can clobber the register is scheduled between the predecessor and this node.
            s.live_reg_defs[pred.reg] = pred.su + 1;
            if s.live_reg_gens[pred.reg] == 0 {
                s.num_live_regs += 1;
                s.live_reg_gens[pred.reg] = su + 1;
            }
        }
    }
    // If we're scheduling a lowered CALLSEQ_END, find the corresponding CALLSEQ_BEGIN. Inject an artificial
    // physical register dependence between these nodes, to prevent other calls from being interscheduled with
    // them.
    cr := isel_call_resource();
    if s.live_reg_defs[cr] == 0 {
        n := s.sunits[su].node;
        while n != ISEL_NO_NODE {
            if isel_is_machine_node(dag, n) && isel_machine_opc(dag, n) == X86.ADJCALLSTACKUP64 {
                nest: u32 = 0; max_nest: u32 = 0;
                start := isel_find_call_seq_start(dag, n, *nest, *max_nest);
                assert(start != ISEL_NO_NODE, "Must find call sequence start");
                def := cast(u32) isel_node_id(dag, start);
                table_set(*s.call_seq_end_for_start, def, su);
                s.num_live_regs += 1;
                s.live_reg_defs[cr] = def + 1;
                s.live_reg_gens[cr] = su + 1;
                break;
            }
            n = isel_glued_node(dag, n);
        }
    }
}

// The chain operand of a node (first operand of type Other), or NONE
isel_chain_operand :: (dag: *Sel_Dag, n: u32) -> u32 {
    for i: 0..(cast(s64) isel_num_operands(dag, n)) - 1 {
        op := isel_operand(dag, n, cast(u32) i);
        if isel_value_type(dag, op) == .Other return op.node;
    }
    return ISEL_NO_NODE;
}

// FindCallSeqStart: the CALLSEQ_START (ADJCALLSTACKDOWN64) matching a CALLSEQ_END
isel_find_call_seq_start :: (dag: *Sel_Dag, n_in: u32, nest: *u32, max_nest: *u32) -> u32 {
    n := n_in;
    while true {
        // For a TokenFactor, examine each operand. There may be multiple ways to get to the CALLSEQ_BEGIN, but
        // we need to find the path with the most nested CALLSEQ_BEGIN and CALLSEQ_END pairs.
        if isel_opcode(dag, n) == ISD.TokenFactor {
            best := ISEL_NO_NODE;
            best_max_nest := max_nest.*;
            for i: 0..(cast(s64) isel_num_operands(dag, n)) - 1 {
                my_nest := nest.*;
                my_max := max_nest.*;
                nw := isel_find_call_seq_start(dag, isel_operand(dag, n, cast(u32) i).node, *my_nest, *my_max);
                if nw != ISEL_NO_NODE && (best == ISEL_NO_NODE || my_max > best_max_nest) {
                    best = nw;
                    best_max_nest = my_max;
                }
            }
            max_nest.* = best_max_nest;
            return best;
        }
        if isel_is_machine_node(dag, n) {
            mo := isel_machine_opc(dag, n);
            if mo == X86.ADJCALLSTACKUP64 {
                nest.* += 1;
                if nest.* > max_nest.* max_nest.* = nest.*;
            } else if mo == X86.ADJCALLSTACKDOWN64 {
                assert(nest.* != 0);
                nest.* -= 1;
                if nest.* == 0 return n;
            }
        }
        // Otherwise, find the chain and continue climbing.
        c := isel_chain_operand(dag, n);
        if c == ISEL_NO_NODE return ISEL_NO_NODE;
        n = c;
        if isel_opcode(dag, n) == ISD.EntryToken return ISEL_NO_NODE;
    }
    return ISEL_NO_NODE;
}

// IsChainDependent: does Outer depend on Inner through chains, without crossing a call sequence boundary?
isel_is_chain_dependent :: (dag: *Sel_Dag, outer: u32, inner: u32, nest_in: u32) -> bool {
    n := outer;
    nest := nest_in;
    while true {
        if n == inner return true;
        if isel_opcode(dag, n) == ISD.TokenFactor {
            for i: 0..(cast(s64) isel_num_operands(dag, n)) - 1
                if isel_is_chain_dependent(dag, isel_operand(dag, n, cast(u32) i).node, inner, nest) return true;
            return false;
        }
        if isel_is_machine_node(dag, n) {
            mo := isel_machine_opc(dag, n);
            if mo == X86.ADJCALLSTACKUP64 nest += 1;
            else if mo == X86.ADJCALLSTACKDOWN64 {
                if nest == 0 return false;
                nest -= 1;
            }
        }
        c := isel_chain_operand(dag, n);
        if c == ISEL_NO_NODE return false;
        n = c;
        if isel_opcode(dag, n) == ISD.EntryToken return false;
    }
    return false;
}

isel_check_for_live_reg_def :: (s: *Isel_Sched, su: u32, reg: u32, lregs: *[..] u32, node: u32 = ISEL_NO_NODE) {
    for a: x86_reg_aliases(reg) {
        d := s.live_reg_defs[a];
        if d == 0 continue;              // not live
        if d - 1 == su continue;         // Allow multiple uses of the same def.
        if node != ISEL_NO_NODE && s.sunits[d - 1].node == node continue;
        if !array_find(lregs.*, cast(u32) a) array_add(lregs, cast(u32) a);
    }
}

// DelayForLiveRegsBottomUp: would scheduling SU now clobber a live physical register (or the call resource)?
isel_delay_for_live_regs :: (s: *Isel_Sched, su: u32, lregs: *[..] u32) -> bool {
    if s.num_live_regs == 0 return false;
    dag := s.st.dag;
    // If this node would clobber any "live" register, then it's not ready.
    for pred: s.sunits[su].preds
        if pred.reg != 0 && s.live_reg_defs[pred.reg] != su + 1 isel_check_for_live_reg_def(s, pred.su, pred.reg, lregs);
    n := s.sunits[su].node;
    while n != ISEL_NO_NODE {
        defer n = isel_glued_node(dag, n);
        o := isel_opcode(dag, n);
        if o == ISD.INLINEASM || o == ISD.INLINEASM_BR {
            // Inline asm can clobber physical defs.
            num_ops := cast(s64) isel_num_operands(dag, n);
            if isel_value_type(dag, isel_operand(dag, n, cast(u32) num_ops - 1)) == .Glue num_ops -= 1;   // Ignore the glue operand.
            k := IA_OP_FIRST_OPERAND;
            while k != num_ops {
                flags := cast(u32) sd_const_zext(dag, isel_operand(dag, n, cast(u32) k).node);
                nv := cast(s64) ia_flag_num_operands(flags);
                k += 1;   // Skip the ID value.
                kind := ia_flag_kind(flags);
                if kind == IA_KIND_REG_DEF || kind == IA_KIND_REG_DEF_EARLY_CLOBBER || kind == IA_KIND_CLOBBER {
                    // Check for def of register or earlyclobber register.
                    for 1..nv {
                        reg := isel_register_of(dag, isel_operand(dag, n, cast(u32) k).node);
                        if !isel_is_virtual_reg(reg) && reg != 0 isel_check_for_live_reg_def(s, su, reg, lregs);
                        k += 1;
                    }
                } else k += nv;
            }
            continue;
        }
        // Check the CopyToReg of a physical register: the source value may be live in it already.
        if o == ISD.CopyToReg {
            reg := isel_register_of(dag, isel_operand(dag, n, 1).node);
            if !isel_is_virtual_reg(reg) && reg != 0 isel_check_for_live_reg_def(s, su, reg, lregs, isel_operand(dag, n, 2).node);
        }
        if !isel_is_machine_node(dag, n) continue;
        mo := isel_machine_opc(dag, n);
        // If we're in the middle of scheduling a call, don't begin scheduling another call. Also, don't allow
        // any physical registers to be live across the call.
        if mo == X86.ADJCALLSTACKUP64 {
            cr := isel_call_resource();
            if s.live_reg_defs[cr] {
                gen := s.sunits[s.live_reg_gens[cr] - 1].node;
                while true { g2 := isel_glued_node(dag, gen); if g2 == ISEL_NO_NODE break; gen = g2; }
                if !isel_is_chain_dependent(dag, gen, n, 0) && !array_find(lregs.*, cr) array_add(lregs, cr);
            }
        }
        // Register masks (calls) clobber every register not preserved.
        mask := isel_node_reg_mask(dag, n);
        if mask.count {
            for r: 1..(cast(u32) X86.NUM_TARGET_REGS) - 1 {
                if s.live_reg_defs[r] == 0 continue;
                if (mask[r / 32] >> (r % 32)) & 1 continue;   // preserved
                if !array_find(lregs.*, r) array_add(lregs, r);
            }
        }
        for r: mcid_implicit_defs(mo) isel_check_for_live_reg_def(s, su, r, lregs);
    }
    return lregs.count != 0;
}

isel_release_interferences :: (s: *Isel_Sched, reg: u32) {
    i := s.interferences.count;
    while i > 0 {
        i -= 1;
        su := s.interferences[i];
        if reg != 0 && !array_find(s.interference_regs[i], reg) continue;
        s.sunits[su].is_pending = false;
        // The interfering node may no longer be available due to backtracking. Furthermore, it may have been
        // made available again, in which case it is now already in the AvailableQueue.
        if s.sunits[su].is_available && s.sunits[su].node_queue_id == 0 isel_queue_push(s, su);
        last := s.interferences.count - 1;
        if i < last {
            s.interferences[i] = s.interferences[last];
            s.interference_regs[i] = s.interference_regs[last];
        }
        s.interferences.count -= 1;
        s.interference_regs.count -= 1;
    }
}

// PickNodeToScheduleBottomUp (without backtracking)
isel_pick_node_bottom_up :: (s: *Isel_Sched) -> u32 {
    cur := isel_queue_pop(s);
    while cur != ISEL_NO_SU {
        lregs: [..] u32;
        lregs.allocator = temp;
        if !isel_delay_for_live_regs(s, cur, *lregs) break;
        found := -1;
        for s.interferences if it == cur { found = it_index; break; }
        if found < 0 {
            s.sunits[cur].is_pending = true;   // This SU is not in AvailableQueue right now.
            array_add(*s.interferences, cur);
            array_add(*s.interference_regs, lregs);
        } else s.interference_regs[found] = lregs;
        cur = isel_queue_pop(s);
    }
    if cur != ISEL_NO_SU return cur;

    // All candidates are delayed due to live physical reg dependencies. Try backtracking, code duplication, or
    // inserting cross class copies to resolve it.
    for try_su, ti: s.interferences {
        lregs := s.interference_regs[ti];
        // Try unscheduling up to the point where it's safe to schedule this node.
        bt_su := ISEL_NO_SU;
        live_cycle: u32 = 0xFFFF_FFFF;
        for reg: lregs {
            g := s.live_reg_gens[reg] - 1;
            if isel_height(s, g) < live_cycle { bt_su = g; live_cycle = isel_height(s, g); }
        }
        if !isel_will_create_cycle(s, try_su, bt_su) {
            isel_backtrack_bottom_up(s, try_su, bt_su);
            // Force the current node to be scheduled before the node that requires the physical reg dep.
            if s.sunits[bt_su].is_available {
                s.sunits[bt_su].is_available = false;
                if !s.sunits[bt_su].is_pending isel_queue_remove(s, bt_su);
            }
            isel_add_pred(s, try_su, .{su = bt_su, is_artificial = true});
            // If one or more successors has been unscheduled, then the current node is no longer available.
            if !s.sunits[try_su].is_available || s.sunits[try_su].node_queue_id == 0 {
                cur = isel_queue_pop(s);
            } else {
                isel_queue_remove(s, try_su);
                cur = try_su;
            }
            // FindAvailableNode
            while cur != ISEL_NO_SU {
                lr: [..] u32;
                lr.allocator = temp;
                if !isel_delay_for_live_regs(s, cur, *lr) break;
                found := -1;
                for s.interferences if it == cur { found = it_index; break; }
                if found < 0 {
                    s.sunits[cur].is_pending = true;
                    array_add(*s.interferences, cur);
                    array_add(*s.interference_regs, lr);
                } else s.interference_regs[found] = lr;
                cur = isel_queue_pop(s);
            }
            break;   // Interferences has been mutated.
        }
    }
    if cur == ISEL_NO_SU {
        // Can't backtrack. EFLAGS' cross-copy class (GR64) differs from its own class, so duplicate the node that
        // produces it (CopyAndMoveSuccessors); cross-class copies are not ported.
        try_su := s.interferences[0];
        lregs := s.interference_regs[0];
        assert(lregs.count == 1, "Can't handle this yet!");
        reg := lregs[0];
        lr_def := s.live_reg_defs[reg] - 1;
        if reg == isel_call_resource() isel_fatal("unsupported: scheduling would need to copy the call resource");
        rc := x86_min_phys_reg_class(reg);
        if rc < 0 isel_fatal("unsupported: scheduler copy of a register without a class");
        // getCrossCopyRegClass: EFLAGS (CCR) is copied through GR64 on x86-64; everything else within its class.
        dest_rc: s32 = ifx rc == X86.CCRRegClassID then cast(s32) X86.GR64RegClassID else rc;
        // If cross copy register class is the same as RC, then it must be possible copy the value directly. Do not
        // try duplicate the def. Otherwise it's possible to copy the value but it requires expensive cross register
        // class copies: try duplicating the def first.
        new_def := ISEL_NO_SU;
        if dest_rc != rc new_def = isel_copy_and_move_successors(s, lr_def);
        if new_def == ISEL_NO_SU {
            // Issue copies, these can be expensive cross register class copies.
            copy_from, copy_to := isel_insert_copies_and_move_succs(s, lr_def, reg, dest_rc, rc);
            isel_add_pred(s, try_su, .{su = copy_from, is_artificial = true});
            new_def = copy_to;
        }
        s.live_reg_defs[reg] = new_def + 1;
        isel_add_pred(s, new_def, .{su = try_su, is_artificial = true});
        s.sunits[try_su].is_available = false;
        cur = new_def;
    }
    assert(cur != ISEL_NO_SU, "Unable to resolve live physical register dependencies!");
    return cur;
}

// InsertCopiesAndMoveSuccs: copy the physical register `reg` defined by `su` out (CopyFromSU, into DestRC) and back
// (CopyToSU), moving su's scheduled successors over to the copy back. Returns (CopyFromSU, CopyToSU).
isel_insert_copies_and_move_succs :: (s: *Isel_Sched, su: u32, reg: u32, dest_rc: s32, src_rc: s32) -> (u32, u32) {
    copy_from := isel_new_sunit(s, ISEL_NO_NODE);
    s.sunits[copy_from].copy_src_rc = src_rc;
    s.sunits[copy_from].copy_dst_rc = dest_rc;
    copy_to := isel_new_sunit(s, ISEL_NO_NODE);
    s.sunits[copy_to].copy_src_rc = dest_rc;
    s.sunits[copy_to].copy_dst_rc = src_rc;
    // (computeLatency: unit latencies)
    s.sunits[copy_from].latency = 1;
    s.sunits[copy_to].latency = 1;
    // Only copy scheduled successors. Cut them from old node's successor list and move them over.
    Del :: struct { su: u32; d: Isel_Dep; }
    dels: [..] Del; dels.allocator = temp;
    succs := array_copy(s.sunits[su].succs,, temp);
    for succ: succs {
        if succ.is_artificial continue;
        if s.sunits[succ.su].is_scheduled {
            d := Isel_Dep.{su = copy_to, is_chain = succ.is_chain, reg = succ.reg, latency = succ.latency};
            isel_add_pred(s, succ.su, d);
            d.su = su;
            array_add(*dels, .{succ.su, d});
        } else {
            // Avoid scheduling the def-side copy before other successors. Otherwise, we could introduce another
            // physreg interference on the copy and continue inserting copies indefinitely.
            isel_add_pred(s, succ.su, .{su = copy_from, is_artificial = true});
        }
    }
    for dels isel_remove_pred(s, it.su, it.d);
    isel_add_pred(s, copy_from, .{su = su, reg = reg, latency = s.sunits[su].latency});
    isel_add_pred(s, copy_to, .{su = copy_from, latency = s.sunits[copy_from].latency});
    // AvailableQueue->updateNode(SU) / addNode(CopyFromSU, CopyToSU)
    s.sunits[su].sethi_ullman = 0;
    isel_calc_sethi_ullman(s, su);
    isel_calc_sethi_ullman(s, copy_from);
    isel_calc_sethi_ullman(s, copy_to);
    return copy_from, copy_to;
}

// AvailableQueue->remove
isel_queue_remove :: (s: *Isel_Sched, su: u32) {
    for s.queue if it == su {
        // RegReductionPQBase::remove: swap with the back, then pop
        last := s.queue.count - 1;
        if it_index != last s.queue[it_index] = s.queue[last];
        s.queue.count -= 1;
        s.sunits[su].node_queue_id = 0;
        return;
    }
}

// IsReachable(SU, TargetSU): is `su` reachable from `target` through successor edges?
isel_is_reachable :: (s: *Isel_Sched, su: u32, target: u32) -> bool {
    if su == target return true;
    // the visited marks are generation stamps in a reused array (an N-sized array per query was quadratic in
    // memory on big blocks)
    if isel_reach.stamp.count < s.sunits.count {
        old := isel_reach.stamp.count;
        array_resize(*isel_reach.stamp, s.sunits.count, initialize = false);
        for old..isel_reach.stamp.count - 1 isel_reach.stamp[it] = 0;
    }
    isel_reach.gen += 1;
    if isel_reach.gen == 0 { for * isel_reach.stamp it.* = 0; isel_reach.gen = 1; }
    g := isel_reach.gen;
    stack := *isel_reach.stack;
    stack.count = 0;
    array_add(stack, target);
    isel_reach.stamp[target] = g;
    while stack.count {
        stack.count -= 1;
        x := stack.data[stack.count];
        for d: s.sunits[x].succs {
            if d.su == su return true;
            if isel_reach.stamp[d.su] != g { isel_reach.stamp[d.su] = g; array_add(stack, d.su); }
        }
    }
    return false;
}
isel_reach: struct { stamp: [..] u32; gen: u32; stack: [..] u32; };

// ScheduleDAGTopologicalSort::WillCreateCycle(TargetSU, SU): would adding SU as a predecessor of TargetSU create a
// cycle?
isel_will_create_cycle :: (s: *Isel_Sched, target: u32, su: u32) -> bool {
    if isel_is_reachable(s, su, target) return true;
    for d: s.sunits[target].preds if d.reg != 0 && isel_is_reachable(s, su, d.su) return true;
    return false;
}

// CapturePred
isel_capture_pred :: (s: *Isel_Sched, pred: u32) {
    p := *s.sunits[pred];
    if p.is_available {
        p.is_available = false;
        if !p.is_pending isel_queue_remove(s, pred);
    }
    p.num_succs_left += 1;
}

// UnscheduleNodeBottomUp
isel_unschedule_node_bottom_up :: (s: *Isel_Sched, su: u32) {
    dag := s.st.dag;
    for pred: s.sunits[su].preds {
        isel_capture_pred(s, pred.su);
        if pred.reg != 0 && s.live_reg_gens[pred.reg] == su + 1 {
            assert(s.num_live_regs > 0, "NumLiveRegs is already zero!");
            s.num_live_regs -= 1;
            s.live_reg_defs[pred.reg] = 0;
            s.live_reg_gens[pred.reg] = 0;
            isel_release_interferences(s, pred.reg);
        }
    }
    // Reclaim the special call resource dependence, if this is the beginning of a call.
    cr := isel_call_resource();
    n := s.sunits[su].node;
    while n != ISEL_NO_NODE {
        if isel_is_machine_node(dag, n) && isel_machine_opc(dag, n) == X86.ADJCALLSTACKDOWN64 {
            found, seq_end := table_find(*s.call_seq_end_for_start, su);
            assert(found, "Call sequence start/end must be known");
            s.num_live_regs += 1;
            s.live_reg_defs[cr] = su + 1;
            s.live_reg_gens[cr] = seq_end + 1;
        }
        n = isel_glued_node(dag, n);
    }
    // Release the special call resource dependence, if this is the end of a call.
    if s.live_reg_gens[cr] == su + 1 {
        n = s.sunits[su].node;
        while n != ISEL_NO_NODE {
            if isel_is_machine_node(dag, n) && isel_machine_opc(dag, n) == X86.ADJCALLSTACKUP64 {
                assert(s.num_live_regs > 0, "NumLiveRegs is already zero!");
                s.num_live_regs -= 1;
                s.live_reg_defs[cr] = 0;
                s.live_reg_gens[cr] = 0;
                isel_release_interferences(s, cr);
            }
            n = isel_glued_node(dag, n);
        }
    }
    for succ: s.sunits[su].succs {
        if succ.reg == 0 continue;
        reg := succ.reg;
        if s.live_reg_defs[reg] == 0 s.num_live_regs += 1;
        // This becomes the nearest def. Note that an earlier def may still be pending if this is a two-address node.
        s.live_reg_defs[reg] = su + 1;
        // Update LiveRegGen only if was empty before this unscheduling.
        if s.live_reg_gens[reg] == 0 {
            // Find the successor with the lowest height.
            g := succ.su;
            for succ2: s.sunits[su].succs
                if succ2.reg == reg && isel_height(s, succ2.su) < isel_height(s, g) g = succ2.su;
            s.live_reg_gens[reg] = g + 1;
        }
    }
    if isel_height(s, su) < s.min_available_cycle s.min_available_cycle = isel_height(s, su);
    isel_set_height_dirty(s, su);
    s.sunits[su].is_scheduled = false;
    s.sunits[su].is_available = true;
    // Don't make available until backtracking is complete.
    s.sunits[su].is_pending = true;
    array_add(*s.pending, su);
}

// BacktrackBottomUp
isel_backtrack_bottom_up :: (s: *Isel_Sched, su: u32, bt_su: u32) {
    old := s.sequence[s.sequence.count - 1];
    while true {
        s.sequence.count -= 1;
        s.cur_cycle = isel_height(s, old);   // FIXME (LLVM): use ready cycle instead of height
        isel_unschedule_node_bottom_up(s, old);
        if old == bt_su break;
        old = s.sequence[s.sequence.count - 1];
    }
    isel_release_pending(s);
}

// CopyAndMoveSuccessors (no unfolding of folded loads: a node with a chain result is not duplicated)
isel_copy_and_move_successors :: (s: *Isel_Sched, su_in: u32) -> u32 {
    dag := s.st.dag;
    su := su_in;
    n := s.sunits[su].node;
    if n == ISEL_NO_NODE return ISEL_NO_SU;
    if isel_glued_node(dag, n) != ISEL_NO_NODE return ISEL_NO_SU;   // X86 canCopyGluedNodeDuringSchedule: false
    try_unfold := false;
    for r: 0..(cast(s64) isel_num_values(dag, n)) - 1 {
        vt := isel_node_vt(dag, n, cast(u32) r);
        if vt == .Glue return ISEL_NO_SU;
        if vt == .Other try_unfold = true;
    }
    for i: 0..(cast(s64) isel_num_operands(dag, n)) - 1
        if isel_value_type(dag, isel_operand(dag, n, cast(u32) i)) == .Glue return ISEL_NO_SU;
    // If possible unfold instruction.
    if try_unfold {
        unfold_su := isel_try_unfold_su(s, su);
        if unfold_su == ISEL_NO_SU return ISEL_NO_SU;
        su = unfold_su;
        n = s.sunits[su].node;
        // If this can be scheduled don't bother duplicating and just return
        if s.sunits[su].num_succs_left == 0 return su;
    }
    // CreateClone
    new_su := isel_new_sunit(s, n);
    old := s.sunits[su];
    ns := *s.sunits[new_su];
    ns.orig = old.orig;
    ns.is_call = old.is_call;
    ns.is_call_op = old.is_call_op;
    ns.is_schedule_low = old.is_schedule_low;
    ns.latency = old.latency;
    ns.has_phys_reg_defs = old.has_phys_reg_defs;
    ns.has_phys_reg_clobbers = old.has_phys_reg_clobbers;
    ns.is_vreg_cycle = old.is_vreg_cycle;
    s.sunits[su].is_cloned = true;
    // New SUnit has the exact same predecessors.
    preds := array_copy(s.sunits[su].preds,, temp);
    for preds if !it.is_artificial isel_add_pred(s, new_su, it);
    // Make sure the clone comes after the original. (InstrEmitter assumes this ordering.)
    isel_add_pred(s, new_su, .{su = su, is_artificial = true});
    // Only copy scheduled successors. Cut them from old node's successor list and move them over.
    Del :: struct { su: u32; d: Isel_Dep; }
    dels: [..] Del; dels.allocator = temp;
    succs := array_copy(s.sunits[su].succs,, temp);
    for succ: succs {
        if succ.is_artificial continue;
        if s.sunits[succ.su].is_scheduled {
            d := Isel_Dep.{su = new_su, is_chain = succ.is_chain, reg = succ.reg, latency = succ.latency};
            isel_add_pred(s, succ.su, d);
            d.su = su;
            array_add(*dels, .{succ.su, d});
        }
    }
    for dels isel_remove_pred(s, it.su, it.d);
    // AvailableQueue->updateNode(SU); AvailableQueue->addNode(NewSU)
    s.sunits[su].sethi_ullman = 0;
    isel_calc_sethi_ullman(s, su);
    isel_calc_sethi_ullman(s, new_su);
    return new_su;
}

// ScheduleNodeBottomUp
isel_schedule_node_bottom_up :: (s: *Isel_Sched, su: u32) {
    dag := s.st.dag;
    isel_set_height_to_at_least(s, su, s.cur_cycle);
    array_add(*s.sequence, su);
    // the hazard recognizer is disabled and AvgIPC is 1: advance before ReleasePredecessors
    isel_advance_to_cycle(s, s.cur_cycle + 1);
    isel_release_predecessors(s, su);
    // Release all the implicit physical register defs that are live.
    for succ: s.sunits[su].succs {
        // LiveRegDefs[Succ.getReg()] != SU when SU is a two-address node.
        if succ.reg != 0 && s.live_reg_defs[succ.reg] == su + 1 {
            assert(s.num_live_regs > 0, "NumLiveRegs is already zero!");
            s.num_live_regs -= 1;
            s.live_reg_defs[succ.reg] = 0;
            s.live_reg_gens[succ.reg] = 0;
            isel_release_interferences(s, succ.reg);
        }
    }
    // Release the special call resource dependence, if this is the beginning of a call.
    cr := isel_call_resource();
    if s.live_reg_defs[cr] == su + 1 {
        n := s.sunits[su].node;
        while n != ISEL_NO_NODE {
            if isel_is_machine_node(dag, n) && isel_machine_opc(dag, n) == X86.ADJCALLSTACKDOWN64 {
                assert(s.num_live_regs > 0, "NumLiveRegs is already zero!");
                s.num_live_regs -= 1;
                s.live_reg_defs[cr] = 0;
                s.live_reg_gens[cr] = 0;
                isel_release_interferences(s, cr);
            }
            n = isel_glued_node(dag, n);
        }
    }
    // resetVRegCycle
    if s.sunits[su].is_vreg_cycle {
        for s.sunits[su].preds {
            if it.is_chain || it.is_artificial continue;
            if s.sunits[it.su].is_vreg_cycle s.sunits[it.su].is_vreg_cycle = false;
        }
    }
    s.sunits[su].is_scheduled = true;
    s.sunits[su].is_available = false;
}

// AdvanceToCycle (no hazard recognizer)
isel_advance_to_cycle :: (s: *Isel_Sched, next: u32) {
    if next <= s.cur_cycle return;
    s.cur_cycle = next;
    isel_release_pending(s);
}

// ReleasePending
isel_release_pending :: (s: *Isel_Sched) {
    if s.queue.count == 0 s.min_available_cycle = 0xFFFF_FFFF;
    i := 0;
    while i < s.pending.count {
        p := s.pending[i];
        h := isel_height(s, p);
        if h < s.min_available_cycle s.min_available_cycle = h;
        if s.sunits[p].is_available && s.sunits[p].node_queue_id == 0 isel_queue_push(s, p);
        s.sunits[p].is_pending = false;
        s.pending[i] = s.pending[s.pending.count - 1];
        s.pending.count -= 1;
    }
}

// ScheduleDAGRRList::Schedule with the source-order priority: returns the SUnit sequence (top-down).
isel_schedule :: (st: *Isel_State, self_loop_block := false) -> *Isel_Sched {
    s := New(Isel_Sched,, temp);
    s.st = st;
    s.sunits.allocator = temp;
    s.sequence.allocator = temp;
    s.queue.allocator = temp;
    s.interferences.allocator = temp;
    s.interference_regs.allocator = temp;
    s.pending.allocator = temp;
    s.call_seq_end_for_start.allocator = temp;
    s.live_reg_defs.allocator = temp;
    s.live_reg_gens.allocator = temp;
    array_resize(*s.live_reg_defs, (cast(s64) X86.NUM_TARGET_REGS) + 1);
    array_resize(*s.live_reg_gens, (cast(s64) X86.NUM_TARGET_REGS) + 1);

    // BuildSchedGraph: cluster certain nodes which should be scheduled together, then the SUnits.
    isel_cluster_nodes(st.dag);
    isel_build_sched_units(s);
    isel_add_sched_edges(s);
    s.min_available_cycle = 0xFFFF_FFFF;
    // initNodes: Sethi-Ullman numbers; VRegCycle marks in single-block loops
    // Reroute edges to nodes with multiple uses (only when !TracksRegPressure && !SrcOrder: the BURR queue).
    if isel_sched_burr && st.opt_level != 0 && !isel_no_preschedule isel_preschedule_nodes_with_multiple_uses(s);
    for 0..s.sunits.count - 1 isel_calc_sethi_ullman(s, cast(u32) it);
    if self_loop_block for 0..s.sunits.count - 1 isel_init_vreg_cycle(s, cast(u32) it);

    // ListScheduleBottomUp: release any predecessors of the (empty) exit node, then start from the root.
    if s.sunits.count {
        root_su := cast(u32) isel_node_id(st.dag, isel_root(st.dag).node);
        assert(s.sunits[root_su].succs.count == 0, "Graph root shouldn't have successors!");
        s.sunits[root_su].is_available = true;
        isel_queue_push(s, root_su);
    }
    while s.queue.count || s.interferences.count {
        #if ISEL_SCHED_DEBUG {
            for q: s.queue {
                n := s.sunits[q].node;
                print("  avail SU% opc % ord % prio % h % d % cs % scr % qid %\n", q, isel_opcode(st.dag, n), st.dag.n_order[n], isel_node_priority(s, q), isel_height(s, q), isel_depth(s, q), isel_closest_succ(s, q), isel_calc_max_scratches(s, q), s.sunits[q].node_queue_id);
            }
        }
        su := isel_pick_node_bottom_up(s);
        #if ISEL_SCHED_DEBUG print("pick SU% cycle %\n", su, s.cur_cycle);
        isel_advance_to_cycle(s, isel_height(s, su));   // AdvancePastStalls
        isel_schedule_node_bottom_up(s, su);
        while s.queue.count == 0 && s.pending.count isel_advance_to_cycle(s, max(s.cur_cycle + 1, s.min_available_cycle));
    }
    // Reverse the order since it is bottom up.
    n := s.sequence.count;
    for i: 0..n / 2 - 1 { t := s.sequence[i]; s.sequence[i] = s.sequence[n - 1 - i]; s.sequence[n - 1 - i] = t; }
    return s;
}

// initVRegCycle: a node with only live-in (vreg CopyFromReg) operands and only live-out (vreg CopyToReg) uses
isel_init_vreg_cycle :: (s: *Isel_Sched, su: u32) {
    dag := s.st.dag;
    live_in := false;
    for s.sunits[su].preds {
        if it.is_chain || it.is_artificial continue;
        n := s.sunits[it.su].node;
        if n != ISEL_NO_NODE && isel_opcode(dag, n) == ISD.CopyFromReg && isel_is_virtual_reg(isel_register_of(dag, isel_operand(dag, n, 1).node)) { live_in = true; continue; }
        return;
    }
    if !live_in return;
    live_out := false;
    for s.sunits[su].succs {
        if it.is_chain || it.is_artificial continue;
        n := s.sunits[it.su].node;
        if n != ISEL_NO_NODE && isel_opcode(dag, n) == ISD.CopyToReg && isel_is_virtual_reg(isel_register_of(dag, isel_operand(dag, n, 1).node)) { live_out = true; continue; }
        return;
    }
    if !live_out return;
    s.sunits[su].is_vreg_cycle = true;
    for s.sunits[su].preds if !it.is_chain && !it.is_artificial s.sunits[it.su].is_vreg_cycle = true;
}
