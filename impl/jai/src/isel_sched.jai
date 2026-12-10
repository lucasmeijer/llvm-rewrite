// Pre-RA SelectionDAG scheduling for -O0: the "source" list scheduler (createSourceListDAGScheduler, used when
// OptLevel == None): ScheduleDAGRRList bottom-up list scheduling with the src_ls_rr_sort priority, over the
// SUnit graph built by ScheduleDAGSDNodes::BuildSchedGraph.
// Ported from llvm/lib/CodeGen/SelectionDAG/ScheduleDAGSDNodes.cpp (BuildSchedUnits, AddSchedEdges,
// isPassiveNode, CheckForPhysRegDependency) and ScheduleDAGRRList.cpp (ListScheduleBottomUp,
// ReleasePredecessors, ScheduleNodeBottomUp, DelayForLiveRegsBottomUp, FindCallSeqStart, IsChainDependent).
//
// Simplifications (all affect only instruction order, never correctness; see NOTES.md "Backend: scheduler"):
// - Latencies are unit (forceUnitLatencies() is true for the source scheduler) and cycles/hazards are not
//   modelled (the X86 source scheduler has no hazard recognizer and its isReady() is always true).
// - The src_ls_rr_sort tie-break after IR order uses only the queue id (LLVM's BURRSort also compares
//   Sethi-Ullman numbers and heights).
// - ClusterNeighboringLoads is not done.
// - When every available node interferes with a live physical register LLVM backtracks or inserts copies; we
//   stop with an error (fail loudly).

Isel_Dep :: struct {
    su: u32;          // the other SUnit
    is_chain: bool;   // SDep::Barrier (chain) vs SDep::Data
    reg: u32;         // assigned physical register (0 = none)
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
}

ISEL_NO_SU : u32 : 0xFFFF_FFFF;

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
    su.preds.allocator = temp;
    su.succs.allocator = temp;
    return cast(u32) (s.sunits.count - 1);
}

// BuildSchedUnits: one SUnit per glued group of non-passive nodes reachable from the root.
isel_build_sched_units :: (s: *Isel_Sched) {
    dag := s.st.dag;
    // Reset the node ids (used as SUnit numbers) and the worklist marks.
    visited: Table(u32, bool);
    visited.allocator = temp;
    n := isel_all_nodes_first(dag);
    while n != ISEL_NO_NODE { isel_set_node_id(dag, n, -1); n = isel_all_nodes_next(dag, n); }

    worklist: [..] u32;
    worklist.allocator = temp;
    call_sunits: [..] u32;
    call_sunits.allocator = temp;
    root := isel_root(dag).node;
    array_add(*worklist, root);
    table_set(*visited, root, true);
    while worklist.count {
        ni := pop(*worklist);
        // Add all operands to the worklist unless they've already been added.
        for i: 0..(cast(s64) isel_num_operands(dag, ni)) - 1 {
            op := isel_operand(dag, ni, cast(u32) i).node;
            if table_find_pointer(*visited, op) continue;
            table_set(*visited, op, true);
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
    for * su, su_idx: s.sunits {
        n := su.node;
        while n != ISEL_NO_NODE {
            defer n = isel_glued_node(dag, n);
            for i: 0..(cast(s64) isel_num_operands(dag, n)) - 1 {
                opv := isel_operand(dag, n, cast(u32) i);
                op_n := opv.node;
                if isel_is_passive_node(dag, op_n) continue;   // Not scheduled.
                op_su := cast(u32) isel_node_id(dag, op_n);
                if op_su == cast(u32) su_idx continue;   // In the same group.
                is_chain := isel_value_type(dag, opv) == .Other;
                reg := ifx is_chain then cast(u32) 0 else isel_phys_reg_dependency(dag, op_n, n, cast(u32) i);
                isel_add_pred(s, cast(u32) su_idx, .{su = op_su, is_chain = is_chain, reg = reg});
            }
        }
    }
}

// SUnit::addPred (duplicate edges of the same kind are merged)
isel_add_pred :: (s: *Isel_Sched, su: u32, d: Isel_Dep) {
    for s.sunits[su].preds if it.su == d.su && it.is_chain == d.is_chain && it.reg == d.reg return;
    array_add(*s.sunits[su].preds, d);
    s.sunits[su].num_preds_left += 1;
    array_add(*s.sunits[d.su].succs, .{su = su, is_chain = d.is_chain, reg = d.reg});
    s.sunits[d.su].num_succs_left += 1;
}

// src_ls_rr_sort: true if `right` should be scheduled (bottom-up) before `left`
isel_src_ls_rr_sort :: (s: *Isel_Sched, left: u32, right: u32) -> bool {
    lo := isel_node_ordering(s, left);
    ro := isel_node_ordering(s, right);
    // Prefer an ordering where the lower the non-zero order number, the higher the preference.
    if (lo || ro) && lo != ro return lo != 0 && (lo < ro || ro == 0);
    // BURRSort (simplified): TokenFactors and other schedule-low nodes go below, then queue order.
    if s.sunits[left].is_schedule_low != s.sunits[right].is_schedule_low return s.sunits[right].is_schedule_low;
    return s.sunits[left].node_queue_id > s.sunits[right].node_queue_id;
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
    for i: 1..s.queue.count - 1 if isel_src_ls_rr_sort(s, s.queue[best], s.queue[i]) best = i;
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
            p.is_available = true;
            isel_queue_push(s, pred.su);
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
        if o == ISD.INLINEASM || o == ISD.INLINEASM_BR isel_fatal("unsupported: inline asm in scheduling");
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
    isel_fatal("unsupported: the scheduler would need to backtrack or copy a live physical register");
    return ISEL_NO_SU;
}

// ScheduleNodeBottomUp
isel_schedule_node_bottom_up :: (s: *Isel_Sched, su: u32) {
    dag := s.st.dag;
    array_add(*s.sequence, su);
    s.sunits[su].is_scheduled = true;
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
    s.sunits[su].is_available = false;
}

// ScheduleDAGRRList::Schedule with the source-order priority: returns the SUnit sequence (top-down).
isel_schedule :: (st: *Isel_State) -> *Isel_Sched {
    s := New(Isel_Sched,, temp);
    s.st = st;
    s.sunits.allocator = temp;
    s.sequence.allocator = temp;
    s.queue.allocator = temp;
    s.interferences.allocator = temp;
    s.interference_regs.allocator = temp;
    s.live_reg_defs.allocator = temp;
    s.live_reg_gens.allocator = temp;
    array_resize(*s.live_reg_defs, (cast(s64) X86.NUM_TARGET_REGS) + 1);
    array_resize(*s.live_reg_gens, (cast(s64) X86.NUM_TARGET_REGS) + 1);

    isel_build_sched_units(s);
    isel_add_sched_edges(s);

    // ListScheduleBottomUp: release any predecessors of the (empty) exit node, then start from the root.
    if s.sunits.count {
        root_su := cast(u32) isel_node_id(st.dag, isel_root(st.dag).node);
        assert(s.sunits[root_su].succs.count == 0, "Graph root shouldn't have successors!");
        s.sunits[root_su].is_available = true;
        isel_queue_push(s, root_su);
    }
    while s.queue.count || s.interferences.count {
        su := isel_pick_node_bottom_up(s);
        isel_schedule_node_bottom_up(s, su);
    }
    // Reverse the order since it is bottom up.
    n := s.sequence.count;
    for i: 0..n / 2 - 1 { t := s.sequence[i]; s.sequence[i] = s.sequence[n - 1 - i]; s.sequence[n - 1 - i] = t; }
    return s;
}
