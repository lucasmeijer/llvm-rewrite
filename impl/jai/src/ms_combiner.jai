// MachineCombiner ("machine-combiner") with the reassociation patterns of TargetInstrInfo (X86 overrides:
// isAssociativeAndCommutative, hasReassociableOperands, setSpecialOperandAttr), and MachineTraceMetrics with the
// MinInstrCount ensemble. Ported from llvm/lib/CodeGen/MachineCombiner.cpp, MachineTraceMetrics.cpp,
// TargetInstrInfo.cpp (getMachineCombinerPatterns .. reassociateOps) and llvm/lib/Target/X86/X86InstrInfo.cpp.
// Latencies and resources come from the TargetSchedModel of ra_sched_dag.jai (tsm_*). Blocks are indexed by Mbb
// id (the CFG does not change in this pass, so this is LLVM's block-number indexing).

MC_INC_THRESHOLD :: 500;   // -machine-combiner-inc-threshold

// MachineCombinerPattern
MCP_REASSOC_AX_BY :: 0; MCP_REASSOC_AX_YB :: 1; MCP_REASSOC_XA_BY :: 2; MCP_REASSOC_XA_YB :: 3;

MTM_INVALID :: cast(u32) 0xFFFF_FFFF;

Mtm_Live_In :: struct { vreg: Mreg; unit: u32; height: u32; }   // VirtRegOrUnit: vreg != 0 or a register unit

Mtm_Block :: struct {
    // FixedBlockInfo
    has_resources: bool;
    instr_count: u32;
    has_calls: bool;
    // TraceBlockInfo (MinInstr ensemble)
    pred: Mbb = MI_NONE;
    succ: Mbb = MI_NONE;
    instr_depth: u32 = MTM_INVALID;
    instr_height: u32 = MTM_INVALID;
    head: Mbb;
    tail: Mbb;
    has_valid_instr_depths: bool;
    has_valid_instr_heights: bool;
    critical_path: u32;
    live_ins: [..] Mtm_Live_In;
}

Mtm_Cycles :: struct { depth: u32; height: u32; }

Mtm_Unit :: struct { present: bool; mi: Mi; op: s64; cycle: u32; }   // LiveRegUnit in a LiveRegUnitSet

Mtm :: struct {
    blocks: [..] Mtm_Block;
    proc_release: [..] u32;      // ProcReleaseAtCycles, blocks x kinds
    pr_depths: [..] u32;         // Ensemble::ProcResourceDepths
    pr_heights: [..] u32;
    cycles: Table(Mi, Mtm_Cycles);
}

mtm: Mtm;

MTM_PR_KINDS :: X86_SCHED_NUM_PROC_RESOURCES;

mtm_init :: () {
    mtm = .{};   // the previous function's arrays lived in temp, which has been reset since
    mtm.blocks.allocator = temp; mtm.proc_release.allocator = temp; mtm.pr_depths.allocator = temp;
    mtm.pr_heights.allocator = temp; mtm.cycles.allocator = temp;
    array_resize(*mtm.blocks, mfn.blocks.count);
    for * mtm.blocks { it.live_ins.allocator = temp; }
    array_resize(*mtm.proc_release, mfn.blocks.count * MTM_PR_KINDS);
    array_resize(*mtm.pr_depths, mfn.blocks.count * MTM_PR_KINDS);
    array_resize(*mtm.pr_heights, mfn.blocks.count * MTM_PR_KINDS);
}

mtm_has_valid_depth :: inline (t: *Mtm_Block) -> bool { return t.instr_depth != MTM_INVALID; }
mtm_has_valid_height :: inline (t: *Mtm_Block) -> bool { return t.instr_height != MTM_INVALID; }
mtm_invalidate_depth :: (t: *Mtm_Block) { t.instr_depth = MTM_INVALID; t.has_valid_instr_depths = false; }
mtm_invalidate_height :: (t: *Mtm_Block) { t.instr_height = MTM_INVALID; t.has_valid_instr_heights = false; }
mtm_is_useful_dominator :: (a: *Mtm_Block, t: *Mtm_Block) -> bool {
    if !mtm_has_valid_depth(a) || !mtm_has_valid_depth(t) return false;
    if a.head != t.head return false;
    return a.has_valid_instr_depths && a.instr_depth <= t.instr_depth;
}

// MachineTraceMetrics::getResources
mtm_get_resources :: (b: Mbb) -> *Mtm_Block {
    f := *mtm.blocks[b];
    if f.has_resources return f;
    f.has_calls = false;
    count: u32 = 0;
    pr: [MTM_PR_KINDS] u32;
    i := mfn.blocks[b].first;
    while i != MI_NONE {
        defer i = mfn.instrs[i].next;
        if mi_is_transient(i) continue;
        count += 1;
        if mi_is_call(i) f.has_calls = true;
        sc := tsm_sc(tsm_resolve_sched_class(i));
        if !sc_is_valid(sc) continue;
        for k: 0..cast(s64) sc.num_write_proc_res_entries-1 {
            pidx, release := tsm_wpr(sc, k);
            pr[pidx] += release;
        }
    }
    f.instr_count = count;
    f.has_resources = true;
    for k: 0..MTM_PR_KINDS-1 mtm.proc_release[cast(s64) b * MTM_PR_KINDS + k] = pr[k] * tsm_resource_factor(cast(u32) k);
    return f;
}
mtm_proc_release :: (b: Mbb) -> [] u32 { r: [] u32; r.data = mtm.proc_release.data + cast(s64) b * MTM_PR_KINDS; r.count = MTM_PR_KINDS; return r; }
mtm_pr_depths :: (b: Mbb) -> [] u32 { r: [] u32; r.data = mtm.pr_depths.data + cast(s64) b * MTM_PR_KINDS; r.count = MTM_PR_KINDS; return r; }
mtm_pr_heights :: (b: Mbb) -> [] u32 { r: [] u32; r.data = mtm.pr_heights.data + cast(s64) b * MTM_PR_KINDS; r.count = MTM_PR_KINDS; return r; }

mtm_compute_depth_resources :: (b: Mbb) {
    t := *mtm.blocks[b];
    if t.pred == MI_NONE {
        t.instr_depth = 0;
        t.head = b;
        for * mtm_pr_depths(b) it.* = 0;
        return;
    }
    p := *mtm.blocks[t.pred];
    pf := mtm_get_resources(t.pred);
    t.instr_depth = p.instr_depth + pf.instr_count;
    t.head = p.head;
    pd := mtm_pr_depths(t.pred); pc := mtm_proc_release(t.pred); d := mtm_pr_depths(b);
    for k: 0..MTM_PR_KINDS-1 d[k] = pd[k] + pc[k];
}

mtm_compute_height_resources :: (b: Mbb) {
    t := *mtm.blocks[b];
    t.instr_height = mtm_get_resources(b).instr_count;
    pc := mtm_proc_release(b); h := mtm_pr_heights(b);
    if t.succ == MI_NONE {
        t.tail = b;
        for k: 0..MTM_PR_KINDS-1 h[k] = pc[k];
        return;
    }
    s := *mtm.blocks[t.succ];
    t.instr_height += s.instr_height;
    t.tail = s.tail;
    sh := mtm_pr_heights(t.succ);
    for k: 0..MTM_PR_KINDS-1 h[k] = sh[k] + pc[k];
}

mtm_is_exiting_loop :: (from: Loop_Id, to: Loop_Id) -> bool {
    if from == NONE return false;
    if to == NONE return true;
    // !From->contains(To)
    l := to;
    while l != NONE { if l == from return false; l = mloop_parent(l); }
    return true;
}

// MinInstrCountEnsemble::pickTracePred / pickTraceSucc
mtm_pick_trace_pred :: (b: Mbb) -> Mbb {
    if !mfn.blocks[b].preds.count return MI_NONE;
    cur := mloop_for(b);
    if cur != NONE && b == mloop_header(cur) return MI_NONE;
    cur_count := mtm_get_resources(b).instr_count;
    best := MI_NONE; best_depth: u32 = 0;
    for p: mfn.blocks[b].preds {
        pt := *mtm.blocks[p];
        if !mtm_has_valid_depth(pt) continue;
        d := pt.instr_depth + cur_count;
        if best == MI_NONE || d < best_depth { best = p; best_depth = d; }
    }
    return best;
}
mtm_pick_trace_succ :: (b: Mbb) -> Mbb {
    if !mfn.blocks[b].succs.count return MI_NONE;
    cur := mloop_for(b);
    best := MI_NONE; best_height: u32 = 0;
    for s: mfn.blocks[b].succs {
        if cur != NONE && s == mloop_header(cur) continue;
        if mtm_is_exiting_loop(cur, mloop_for(s)) continue;
        st := *mtm.blocks[s];
        if !mtm_has_valid_height(st) continue;
        h := st.instr_height;
        if best == MI_NONE || h < best_height { best = s; best_height = h; }
    }
    return best;
}

// LoopBoundsPostOrderTraversal from `start` (downward = over successors)
mtm_loop_bounds_post_order :: (start: Mbb, downward: bool) -> [..] Mbb {
    out: [..] Mbb; out.allocator = temp;
    visited: [..] bool; visited.allocator = temp;
    array_resize(*visited, mfn.blocks.count);
    insert_edge :: (from: Mbb, to: Mbb, downward: bool, visited: *[..] bool) -> bool {
        t := *mtm.blocks[to];
        if ifx downward then mtm_has_valid_height(t) else mtm_has_valid_depth(t) return false;
        if from != MI_NONE {
            fl := mloop_for(from);
            if fl != NONE {
                if (ifx downward then to else from) == mloop_header(fl) return false;
                if mtm_is_exiting_loop(fl, mloop_for(to)) return false;
            }
        }
        if visited.*[to] return false;
        visited.*[to] = true;
        return true;
    }
    if !insert_edge(MI_NONE, start, downward, *visited) return out;
    Frame :: struct { b: Mbb; next: s64; }
    stack: [..] Frame; stack.allocator = temp;
    array_add(*stack, .{start, 0});
    while stack.count {
        top := *stack[stack.count - 1];
        list := ifx downward then mfn.blocks[top.b].succs else mfn.blocks[top.b].preds;
        if top.next < list.count {
            n := list[top.next];
            top.next += 1;
            if insert_edge(top.b, n, downward, *visited) array_add(*stack, .{n, 0});
            continue;
        }
        array_add(*out, top.b);
        stack.count -= 1;
    }
    return out;
}

mtm_compute_trace :: (b: Mbb) {
    for x: mtm_loop_bounds_post_order(b, false) { mtm.blocks[x].pred = mtm_pick_trace_pred(x); mtm_compute_depth_resources(x); }
    for x: mtm_loop_bounds_post_order(b, true) { mtm.blocks[x].succ = mtm_pick_trace_succ(x); mtm_compute_height_resources(x); }
}

// Ensemble::invalidate
mtm_invalidate :: (bad: Mbb) {
    bt := *mtm.blocks[bad];
    work: [..] Mbb; work.allocator = temp;
    if mtm_has_valid_height(bt) {
        mtm_invalidate_height(bt);
        array_add(*work, bad);
        while work.count {
            m := pop(*work);
            for p: mfn.blocks[m].preds {
                t := *mtm.blocks[p];
                if !mtm_has_valid_height(t) continue;
                if t.succ == m { mtm_invalidate_height(t); array_add(*work, p); }
            }
        }
    }
    if mtm_has_valid_depth(bt) {
        mtm_invalidate_depth(bt);
        array_add(*work, bad);
        while work.count {
            m := pop(*work);
            for s: mfn.blocks[m].succs {
                t := *mtm.blocks[s];
                if !mtm_has_valid_depth(t) continue;
                if t.pred == m { mtm_invalidate_depth(t); array_add(*work, s); }
            }
        }
    }
    i := mfn.blocks[bad].first;
    while i != MI_NONE { table_remove(*mtm.cycles, i); i = mfn.instrs[i].next; }
    // MachineTraceMetrics::invalidate also drops the block's FixedBlockInfo
    mtm.blocks[bad].has_resources = false;
}

Mtm_Dep :: struct { def_mi: Mi; def_op: s64; use_op: s64; }

// DataDep(MRI, VirtReg, UseOp): the unique def of the vreg
mtm_vreg_dep :: (r: Mreg, use_op: s64) -> Mtm_Dep {
    h := mri_reg_list_head(r);
    if h == MI_NONE || !(mfn.operands[h].flags & MO_DEF) ra_fatal("MachineTraceMetrics: register does not have unique def");
    return .{mfn.operands[h].parent, mo_index_in_parent(h), use_op};
}

mtm_get_data_deps :: (use_mi: Mi, deps: *[..] Mtm_Dep) -> bool {
    if mi_is_debug_instr(use_mi) return false;
    has_phys := false;
    for k: 0..mi_num_operands(use_mi)-1 {
        op := mi_op(use_mi, k);
        if op.kind != .REGISTER || !op.reg continue;
        if mreg_is_physical(op.reg) { has_phys = true; continue; }
        if mo_reads_reg(op) array_add(deps, mtm_vreg_dep(op.reg, k));
    }
    return has_phys;
}

mtm_get_phi_deps :: (use_mi: Mi, deps: *[..] Mtm_Dep, pred: Mbb) {
    if pred == MI_NONE return;
    k := 1;
    while k < mi_num_operands(use_mi) {
        if cast(Mbb) mi_op(use_mi, k + 1).index == pred { array_add(deps, mtm_vreg_dep(mi_op(use_mi, k).reg, k)); return; }
        k += 2;
    }
}

mtm_update_phys_deps_downwards :: (use_mi: Mi, deps: *[..] Mtm_Dep, units: *[..] Mtm_Unit) {
    kills: [..] Mreg; kills.allocator = temp;
    live_def_ops: [..] s64; live_def_ops.allocator = temp;
    for k: 0..mi_num_operands(use_mi)-1 {
        op := mi_op(use_mi, k);
        if op.kind != .REGISTER || !mreg_is_physical(op.reg) continue;
        if op.flags & MO_DEF {
            if op.flags & MO_DEAD array_add(*kills, op.reg); else array_add(*live_def_ops, k);
        } else if op.flags & MO_KILL array_add(*kills, op.reg);
        if !mo_reads_reg(op) continue;
        for u: x86_reg_regunits(op.reg) {
            if !units.*[u].present continue;
            array_add(deps, .{units.*[u].mi, units.*[u].op, k});
            break;
        }
    }
    for r: kills for u: x86_reg_regunits(r) units.*[u].present = false;
    for k: live_def_ops for u: x86_reg_regunits(mi_op(use_mi, k).reg) {
        units.*[u].present = true; units.*[u].mi = use_mi; units.*[u].op = k;
    }
}

mtm_cycles_of :: (i: Mi) -> Mtm_Cycles { found, c := table_find(*mtm.cycles, i); return ifx found then c else .{}; }

mtm_cross_block_critical_path :: (t: *Mtm_Block) -> u32 {
    mx: u32 = 0;
    for lir: t.live_ins {
        if !lir.vreg continue;
        d := mri_vreg_def(lir.vreg);
        dt := *mtm.blocks[mfn.instrs[d].parent];
        if !mtm_is_useful_dominator(dt, t) continue;
        mx = max(mx, lir.height + mtm_cycles_of(d).depth);
    }
    return mx;
}

mtm_update_depth :: (b: Mbb, use_mi: Mi, units: *[..] Mtm_Unit) {
    t := *mtm.blocks[b];
    deps: [..] Mtm_Dep; deps.allocator = temp;
    if mi_is_phi(use_mi) mtm_get_phi_deps(use_mi, *deps, t.pred);
    else if mtm_get_data_deps(use_mi, *deps) mtm_update_phys_deps_downwards(use_mi, *deps, units);
    cycle: u32 = 0;
    for d: deps {
        dt := *mtm.blocks[mfn.instrs[d.def_mi].parent];
        if !mtm_is_useful_dominator(dt, t) continue;
        dc := mtm_cycles_of(d.def_mi).depth;
        if !mi_is_transient(d.def_mi) dc += tsm_compute_operand_latency(d.def_mi, cast(u32) d.def_op, use_mi, d.use_op);
        cycle = max(cycle, dc);
    }
    c := table_find_pointer(*mtm.cycles, use_mi);
    if !c { table_add(*mtm.cycles, use_mi, .{}); c = table_find_pointer(*mtm.cycles, use_mi); }
    c.depth = cycle;
    if t.has_valid_instr_heights t.critical_path = max(t.critical_path, cycle + c.height);
}

mtm_compute_instr_depths :: (b_in: Mbb) {
    stack: [..] Mbb; stack.allocator = temp;
    b := b_in;
    while b != MI_NONE {
        t := *mtm.blocks[b];
        if t.has_valid_instr_depths break;
        array_add(*stack, b);
        b = t.pred;
    }
    units: [..] Mtm_Unit; units.allocator = temp;
    array_resize(*units, X86_NUM_REG_UNITS);
    while stack.count {
        b = pop(*stack);
        t := *mtm.blocks[b];
        t.has_valid_instr_depths = true;
        t.critical_path = 0;
        if t.has_valid_instr_heights t.critical_path = mtm_cross_block_critical_path(t);
        i := mfn.blocks[b].first;
        while i != MI_NONE { mtm_update_depth(b, i, *units); i = mfn.instrs[i].next; }
    }
}

mtm_update_phys_deps_upwards :: (i: Mi, height_in: u32, units: *[..] Mtm_Unit) -> u32 {
    height := height_in;
    read_ops: [..] s64; read_ops.allocator = temp;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !mreg_is_physical(op.reg) continue;
        if mo_reads_reg(op) array_add(*read_ops, k);
        if !(op.flags & MO_DEF) continue;
        for u: x86_reg_regunits(op.reg) {
            if !units.*[u].present continue;
            dh := units.*[u].cycle;
            if !mi_is_transient(i) dh += tsm_compute_operand_latency(i, cast(u32) k, units.*[u].mi, units.*[u].op);
            height = max(height, dh);
            units.*[u].present = false;
        }
    }
    for k: read_ops for u: x86_reg_regunits(mi_op(i, k).reg) {
        lru := *units.*[u];
        if !lru.present { lru.present = true; lru.cycle = 0; lru.mi = MI_NONE; lru.op = 0; }
        if lru.cycle <= height && lru.mi != i { lru.cycle = height; lru.mi = i; lru.op = k; }
    }
    return height;
}

// pushDepHeight: true when the def was not in the map yet
mtm_push_dep_height :: (d: Mtm_Dep, use_mi: Mi, use_height_in: u32, heights: *Table(Mi, u32)) -> bool {
    use_height := use_height_in;
    if !mi_is_transient(d.def_mi) use_height += tsm_compute_operand_latency(d.def_mi, cast(u32) d.def_op, use_mi, d.use_op);
    p := table_find_pointer(heights, d.def_mi);
    if !p { table_add(heights, d.def_mi, use_height); return true; }
    if p.* < use_height p.* = use_height;
    return false;
}

mtm_add_live_ins :: (def_mi: Mi, def_op: s64, trace: [] Mbb) {
    r := mi_op(def_mi, def_op).reg;
    def_b := mfn.instrs[def_mi].parent;
    for < b: trace {
        if b == def_b return;
        array_add(*mtm.blocks[b].live_ins, .{r, 0, 0});
    }
}

mtm_compute_instr_heights :: (b_in: Mbb) {
    stack: [..] Mbb; stack.allocator = temp;
    b := b_in;
    while b != MI_NONE {
        t := *mtm.blocks[b];
        if t.has_valid_instr_heights break;
        array_add(*stack, b);
        t.live_ins.count = 0;
        b = t.succ;
    }
    heights: Table(Mi, u32); heights.allocator = temp;
    units: [..] Mtm_Unit; units.allocator = temp;
    array_resize(*units, X86_NUM_REG_UNITS);
    if b != MI_NONE {
        for li: mtm.blocks[b].live_ins {
            if li.vreg {
                d := mri_vreg_def(li.vreg);
                p := table_find_pointer(*heights, d);
                if !p { table_add(*heights, d, 0); p = table_find_pointer(*heights, d); }
                if p.* < li.height p.* = li.height;
            } else {
                units[li.unit].present = true; units[li.unit].cycle = li.height; units[li.unit].mi = MI_NONE;
            }
        }
    }
    deps: [..] Mtm_Dep; deps.allocator = temp;
    while stack.count {
        b = stack[stack.count - 1];
        t := *mtm.blocks[b];
        t.has_valid_instr_heights = true;
        t.critical_path = 0;
        succ := t.succ;
        if succ == MI_NONE {
            l := mloop_for(b);
            if l != NONE && mbb_is_successor(b, mloop_header(l)) succ = mloop_header(l);
        }
        if succ != MI_NONE {
            phi := mfn.blocks[succ].first;
            while phi != MI_NONE && mi_is_phi(phi) {
                deps.count = 0;
                mtm_get_phi_deps(phi, *deps, b);
                if deps.count {
                    h: u32 = ifx t.succ != MI_NONE then mtm_cycles_of(phi).height else 0;
                    if mtm_push_dep_height(deps[0], phi, h, *heights) mtm_add_live_ins(deps[0].def_mi, deps[0].def_op, stack);
                }
                phi = mfn.instrs[phi].next;
            }
        }
        i := mfn.blocks[b].last;
        while i != MI_NONE {
            defer i = mfn.instrs[i].prev;
            cycle: u32 = 0;
            hp := table_find_pointer(*heights, i);
            if hp { cycle = hp.*; table_remove(*heights, i); }
            deps.count = 0;
            has_phys := !mi_is_phi(i) && mtm_get_data_deps(i, *deps);
            if has_phys cycle = mtm_update_phys_deps_upwards(i, cycle, *units);
            for d: deps if mtm_push_dep_height(d, i, cycle, *heights) mtm_add_live_ins(d.def_mi, d.def_op, stack);
            c := table_find_pointer(*mtm.cycles, i);
            if !c { table_add(*mtm.cycles, i, .{}); c = table_find_pointer(*mtm.cycles, i); }
            c.height = cycle;
            if !t.has_valid_instr_depths continue;
            t.critical_path = max(t.critical_path, cycle + c.depth);
        }
        for * lir: t.live_ins {
            d := mri_vreg_def(lir.vreg);
            found, h := table_find(*heights, d);
            lir.height = ifx found then h else 0;
        }
        for u, ui: units if u.present array_add(*t.live_ins, .{0, cast(u32) ui, u.cycle});
        stack.count -= 1;
        if !t.has_valid_instr_depths continue;
        t.critical_path = max(t.critical_path, mtm_cross_block_critical_path(t));
    }
}

// Ensemble::getTrace
mtm_get_trace :: (b: Mbb) {
    t := *mtm.blocks[b];
    if !mtm_has_valid_depth(t) || !mtm_has_valid_height(t) mtm_compute_trace(b);
    if !mtm.blocks[b].has_valid_instr_depths mtm_compute_instr_depths(b);
    if !mtm.blocks[b].has_valid_instr_heights mtm_compute_instr_heights(b);
}

mtm_get_cycles :: (scaled: u32) -> u32 { f := tsm_latency_factor(); return (scaled + f - 1) / f; }

mtm_instr_slack :: (b: Mbb, i: Mi) -> u32 {
    c := mtm_cycles_of(i);
    return mtm.blocks[b].critical_path - (c.depth + c.height);
}

// Trace::getResourceLength(Extrablocks = {b}, ExtraInstrs, RemoveInstrs) for the trace through b
mtm_resource_length :: (b: Mbb, extra: [] u32, removed: [] u32) -> u32 {
    t := *mtm.blocks[b];
    pd := mtm_pr_depths(b); ph := mtm_pr_heights(b);
    extra_cycles :: (classes: [] u32, k: s64) -> u32 {
        cyc: u32 = 0;
        for c: classes {
            sc := tsm_sc(c);
            if !sc_is_valid(sc) continue;
            for e: 0..cast(s64) sc.num_write_proc_res_entries-1 {
                pidx, release := tsm_wpr(sc, e);
                if pidx != cast(u32) k continue;
                cyc += release * tsm_resource_factor(cast(u32) k);
            }
        }
        return cyc;
    }
    pr_max: u32 = 0;
    for k: 0..MTM_PR_KINDS-1 {
        c := pd[k] + ph[k];
        c += mtm_proc_release(b)[k];
        c += extra_cycles(extra, k);
        c -= extra_cycles(removed, k);
        pr_max = max(pr_max, c);
    }
    pr_max = mtm_get_cycles(pr_max);
    instrs := t.instr_depth + t.instr_height;
    instrs += mtm_get_resources(b).instr_count;
    instrs += cast(u32) extra.count;
    instrs -= cast(u32) removed.count;
    instrs /= X86_SCHED_MODEL.ISSUE_WIDTH;
    return max(instrs, pr_max);
}

// Trace::isDepInTrace
mtm_is_dep_in_trace :: (def_mi: Mi, use_mi: Mi) -> bool {
    if mfn.instrs[def_mi].parent == mfn.instrs[use_mi].parent return true;
    return mtm_is_useful_dominator(*mtm.blocks[mfn.instrs[def_mi].parent], *mtm.blocks[mfn.instrs[use_mi].parent]);
}

// ---------------------------------------------------------------- TargetInstrInfo reassociation (X86)

// X86InstrInfo::isAssociativeAndCommutative (SSE2 subset; Invert is never supported on X86)
x86_is_associative_and_commutative :: (i: Mi) -> bool {
    o := mi_opc(i);
    if o == {
        case X86.ADD8rr; #through; case X86.ADD16rr; #through; case X86.ADD32rr; #through; case X86.ADD64rr; #through;
        case X86.AND8rr; #through; case X86.AND16rr; #through; case X86.AND32rr; #through; case X86.AND64rr; #through;
        case X86.OR8rr; #through; case X86.OR16rr; #through; case X86.OR32rr; #through; case X86.OR64rr; #through;
        case X86.XOR8rr; #through; case X86.XOR16rr; #through; case X86.XOR32rr; #through; case X86.XOR64rr; #through;
        case X86.IMUL16rr; #through; case X86.IMUL32rr; #through; case X86.IMUL64rr; #through;
        case X86.PANDrr; #through; case X86.PORrr; #through; case X86.PXORrr; #through; case X86.ANDPDrr; #through;
        case X86.ANDPSrr; #through; case X86.ORPDrr; #through; case X86.ORPSrr; #through; case X86.XORPDrr; #through;
        case X86.XORPSrr; #through; case X86.PADDBrr; #through; case X86.PADDWrr; #through; case X86.PADDDrr; #through;
        case X86.PADDQrr; #through; case X86.PMULLWrr; #through; case X86.PMULLDrr; #through; case X86.PMAXSBrr; #through;
        case X86.PMAXSDrr; #through; case X86.PMAXSWrr; #through; case X86.PMAXUBrr; #through; case X86.PMAXUDrr; #through;
        case X86.PMAXUWrr; #through; case X86.PMINSBrr; #through; case X86.PMINSDrr; #through; case X86.PMINSWrr; #through;
        case X86.PMINUBrr; #through; case X86.PMINUDrr; #through; case X86.PMINUWrr; #through;
        case X86.MAXCPDrr; #through; case X86.MAXCPSrr; #through; case X86.MAXCSDrr; #through; case X86.MAXCSSrr; #through;
        case X86.MINCPDrr; #through; case X86.MINCPSrr; #through; case X86.MINCSDrr; #through; case X86.MINCSSrr;
            return true;
        case X86.ADDPDrr; #through; case X86.ADDPSrr; #through; case X86.ADDSDrr; #through; case X86.ADDSSrr; #through;
        case X86.MULPDrr; #through; case X86.MULPSrr; #through; case X86.MULSDrr; #through; case X86.MULSSrr;
            f := mfn.instrs[i].flags;
            return (f & MIF_FM_REASSOC) != 0 && (f & MIF_FM_NSZ) != 0;
    }
    return false;
}

mri_get_unique_vreg_def :: (r: Mreg) -> Mi {
    if !mreg_is_virtual(r) return MI_NONE;
    h := mri_reg_list_head(r);
    if h == MI_NONE || !(mfn.operands[h].flags & MO_DEF) return MI_NONE;
    n := mfn.operands[h].reg_next;
    if n != MI_NONE && (mfn.operands[n].flags & MO_DEF) return MI_NONE;
    return mfn.operands[h].parent;
}

// X86InstrInfo::hasReassociableOperands
x86_has_reassociable_operands :: (i: Mi, b: Mbb) -> bool {
    fk := mi_find_register_def_operand_idx(i, X86.EFLAGS);
    if fk >= 0 && !(mi_op(i, fk).flags & MO_DEAD) return false;
    op1 := mi_op(i, 1); op2 := mi_op(i, 2);
    m1 := ifx op1.kind == .REGISTER then mri_get_unique_vreg_def(op1.reg) else MI_NONE;
    m2 := ifx op2.kind == .REGISTER then mri_get_unique_vreg_def(op2.reg) else MI_NONE;
    return m1 != MI_NONE && m2 != MI_NONE && (mfn.instrs[m1].parent == b || mfn.instrs[m2].parent == b);
}

tii_has_reassociable_sibling :: (i: Mi, commuted: *bool) -> bool {
    b := mfn.instrs[i].parent;
    m1 := mri_get_unique_vreg_def(mi_op(i, 1).reg);
    m2 := mri_get_unique_vreg_def(mi_op(i, 2).reg);
    o := mi_opc(i);
    commuted.* = o != mi_opc(m1) && o == mi_opc(m2);
    if commuted.* { t := m1; m1 = m2; m2 = t; }
    return o == mi_opc(m1) && x86_is_associative_and_commutative(m1) && x86_has_reassociable_operands(m1, b) &&
           mri_has_one_non_dbg_use(mi_op(m1, 0).reg);
}

tii_get_machine_combiner_patterns :: (root: Mi, patterns: *[..] s64) -> bool {
    commute: bool;
    if x86_is_associative_and_commutative(root) && x86_has_reassociable_operands(root, mfn.instrs[root].parent) &&
       tii_has_reassociable_sibling(root, *commute) {
        if commute { array_add(patterns, MCP_REASSOC_AX_YB); array_add(patterns, MCP_REASSOC_XA_YB); }
        else { array_add(patterns, MCP_REASSOC_AX_BY); array_add(patterns, MCP_REASSOC_XA_BY); }
        return true;
    }
    return false;
}

Mc_Vreg_Idx :: struct { reg: Mreg; idx: s64; }

// genAlternativeCodeSequence for the REASSOC patterns (reassociateOps); the new instructions are not inserted
tii_gen_alternative_code_sequence :: (root: Mi, pattern: s64, ins: *[..] Mi, del: *[..] Mi, idx_for_vreg: *[..] Mc_Vreg_Idx) {
    oi: [5] s64;
    if pattern == {
        case MCP_REASSOC_AX_BY; oi = .[1, 1, 1, 2, 2];
        case MCP_REASSOC_AX_YB; oi = .[2, 1, 2, 2, 1];
        case MCP_REASSOC_XA_BY; oi = .[1, 2, 1, 1, 2];
        case MCP_REASSOC_XA_YB; oi = .[2, 2, 2, 1, 1];
    }
    prev := mri_get_unique_vreg_def(mi_op(root, oi[0]).reg);
    if mfn.instrs[prev].parent != mfn.instrs[root].parent return;
    rc := cast(u32) mcid_op_reg_class(mi_opc(root), 0, 1);
    op_a := mfn.operands[mi_op_id(prev, oi[1])];
    op_b := mfn.operands[mi_op_id(root, oi[2])];
    op_x := mfn.operands[mi_op_id(prev, oi[3])];
    op_y := mfn.operands[mi_op_id(root, oi[4])];
    reg_a := op_a.reg; sub_a := op_a.sub_reg;
    reg_b := op_b.reg;
    reg_x := op_x.reg; sub_x := op_x.sub_reg;
    reg_y := op_y.reg; sub_y := op_y.sub_reg;
    reg_c := mi_op(root, 0).reg;
    for r: Mreg.[reg_a, reg_b, reg_x, reg_y, reg_c] if mreg_is_virtual(r) mri_constrain_reg_class(r, rc);
    new_vr := mri_create_vreg(rc);
    sub_new: u16 = 0;
    array_add(idx_for_vreg, .{new_vr, 0});
    // getReassociationOpcodes: both instructions are associative and commutative on X86
    new_root_opc := mi_opc(root); new_prev_opc := mi_opc(root);
    kill_a := (op_a.flags & MO_KILL) != 0; kill_x := (op_x.flags & MO_KILL) != 0; kill_y := (op_y.flags & MO_KILL) != 0;
    kill_new := true;
    swap_root := pattern != MCP_REASSOC_AX_BY;
    swap_prev := pattern == MCP_REASSOC_AX_YB || pattern == MCP_REASSOC_XA_YB;
    if swap_prev { t := reg_x; reg_x = reg_y; reg_y = t; t2 := sub_x; sub_x = sub_y; sub_y = t2; t3 := kill_x; kill_x = kill_y; kill_y = t3; }
    pf, ps, rf, rs: s64;
    if pattern == {
        case MCP_REASSOC_AX_BY; pf = oi[1]; ps = oi[3]; rf = oi[2]; rs = oi[4];
        case MCP_REASSOC_AX_YB; pf = oi[1]; ps = oi[3]; rf = oi[4]; rs = oi[2];
        case MCP_REASSOC_XA_BY; pf = oi[3]; ps = oi[1]; rf = oi[2]; rs = oi[4];
        case MCP_REASSOC_XA_YB; pf = oi[3]; ps = oi[1]; rf = oi[4]; rs = oi[2];
    }
    kflag :: (k: bool) -> u16 { return ifx k then MO_KILL else 0; }
    explicit_count :: (i: Mi) -> s64 {
        n := 0;
        while n < mi_num_operands(i) { op := mi_op(i, n); if op.kind == .REGISTER && (op.flags & MO_IMPLICIT) break; n += 1; }
        return n;
    }
    copy_implicit :: (to: Mi, from: Mi) {
        for k: explicit_count(from)..mi_num_operands(from)-1 { o := mfn.operands[mi_op_id(from, k)]; o.tied_to = 0; mi_add_operand(to, o); }
    }
    m1 := mi_create(new_prev_opc, mfn.instrs[prev].debug_loc);
    mi_add_reg(m1, new_vr, MO_DEF);
    for k: 1..explicit_count(prev)-1 {
        if k == pf mi_add_reg(m1, reg_x, kflag(kill_x), sub_x);
        else if k == ps mi_add_reg(m1, reg_y, kflag(kill_y), sub_y);
        else { o := mfn.operands[mi_op_id(prev, k)]; o.tied_to = 0; mi_add_operand(m1, o); }
    }
    copy_implicit(m1, prev);
    if swap_root { t := reg_a; reg_a = new_vr; new_vr = t; t2 := sub_a; sub_a = sub_new; sub_new = t2; t3 := kill_a; kill_a = kill_new; kill_new = t3; }
    m2 := mi_create(new_root_opc, mfn.instrs[root].debug_loc);
    mi_add_reg(m2, reg_c, MO_DEF);
    for k: 1..explicit_count(root)-1 {
        if k == rf mi_add_reg(m2, reg_a, kflag(kill_a), sub_a);
        else if k == rs mi_add_reg(m2, new_vr, kflag(kill_new), sub_new);
        else { o := mfn.operands[mi_op_id(root, k)]; o.tied_to = 0; mi_add_operand(m2, o); }
    }
    copy_implicit(m2, root);
    flags := mfn.instrs[root].flags & mfn.instrs[prev].flags;
    flags &= ~(MIF_NO_SWRAP | MIF_NO_UWRAP | MIF_IS_EXACT | MIF_DISJOINT);
    mfn.instrs[m1].flags = flags;
    mfn.instrs[m2].flags = flags;
    // X86InstrInfo::setSpecialOperandAttr: the EFLAGS defs of the new instructions are dead
    if mi_find_register_def_operand_idx(root, X86.EFLAGS) >= 0 && mi_find_register_def_operand_idx(prev, X86.EFLAGS) >= 0 {
        mi_op(m1, mi_find_register_def_operand_idx(m1, X86.EFLAGS)).flags |= MO_DEAD;
        mi_op(m2, mi_find_register_def_operand_idx(m2, X86.EFLAGS)).flags |= MO_DEAD;
    }
    array_add(ins, m1); array_add(ins, m2);
    array_add(del, prev); array_add(del, root);
}

// ---------------------------------------------------------------- MachineCombiner

mc_is_transient_mi :: (i: Mi) -> bool {
    if !mi_is_copy(i) return mi_is_transient(i);
    dst := mi_op(i, 0).reg; src := mi_op(i, 1).reg;
    if !mi_is_full_copy(i) {
        if mi_op(i, 0).sub_reg || mreg_is_physical(src) || mreg_is_physical(dst) return false;
        return trc_get_matching_super_reg_class(mri_reg_class(src), mri_reg_class(dst), mi_op(i, 1).sub_reg) >= 0;
    }
    if mreg_is_physical(src) && mreg_is_physical(dst) return src == dst;
    if mreg_is_virtual(src) && mreg_is_virtual(dst) {
        s := mri_reg_class(src); d := mri_reg_class(dst);
        return x86_rc_has_sub_class_eq(d, s) || x86_rc_has_sub_class_eq(s, d);
    }
    if mreg_is_virtual(src) { t := src; src = dst; dst = t; }
    return x86_rc_contains(mri_reg_class(dst), src);
}

mc_get_depth :: (ins: [] Mi, idx_for_vreg: [] Mc_Vreg_Idx, b: Mbb) -> u32 {
    depths: [..] u32; depths.allocator = temp;
    for ip: ins {
        d: u32 = 0;
        for k: 0..mi_num_operands(ip)-1 {
            op := mi_op(ip, k);
            if op.kind != .REGISTER || (op.flags & MO_DEF) || !mreg_is_virtual(op.reg) continue;
            dop: u32 = 0; lat: u32 = 0;
            ii := -1;
            for idx_for_vreg if it.reg == op.reg { ii = it.idx; break; }
            if ii >= 0 {
                def := ins[ii];
                dop = depths[ii];
                lat = tsm_compute_operand_latency(def, cast(u32) mi_find_register_def_operand_idx(def, op.reg), ip, mi_find_register_use_operand_idx(ip, op.reg));
            } else {
                def := mri_get_unique_vreg_def(op.reg);
                if def != MI_NONE {
                    dop = mtm_cycles_of(def).depth;
                    if !mc_is_transient_mi(def)
                        lat = tsm_compute_operand_latency(def, cast(u32) mi_find_register_def_operand_idx(def, op.reg), ip, mi_find_register_use_operand_idx(ip, op.reg));
                }
            }
            d = max(d, dop + lat);
        }
        array_add(*depths, d);
    }
    return depths[ins.count - 1];
}

mc_improves_critical_path_len :: (b: Mbb, root: Mi, ins: [] Mi, del: [] Mi, idx_for_vreg: [] Mc_Vreg_Idx, slack_accurate: bool) -> bool {
    new_root_depth := mc_get_depth(ins, idx_for_vreg, b);
    root_depth := mtm_cycles_of(root).depth;
    // the REASSOC patterns' objective is MustReduceDepth
    return new_root_depth < root_depth;
}

mc_preserves_resource_len :: (b: Mbb, ins: [] Mi, del: [] Mi) -> bool {
    before := mtm_resource_length(b, .[], .[]);
    ins_sc: [..] u32; ins_sc.allocator = temp;
    del_sc: [..] u32; del_sc.allocator = temp;
    for ins array_add(*ins_sc, mcid_sched_class(mi_opc(it)));
    for del array_add(*del_sc, mcid_sched_class(mi_opc(it)));
    after := mtm_resource_length(b, ins_sc, del_sc);
    return after <= before;   // getExtendResourceLenLimit = 0
}

mc_insert_delete :: (b: Mbb, root: Mi, ins: [] Mi, del: [] Mi, units: *[..] Mtm_Unit, incremental: bool) {
    for ins mbb_insert(b, root, it);
    for d: del {
        mi_erase(d);
        for * u: units.* if u.present && u.mi == d u.present = false;
    }
    if incremental for ins mtm_update_depth(b, it, units);
    else mtm_invalidate(b);
}

mc_block_size :: (b: Mbb) -> s64 { n := 0; i := mfn.blocks[b].first; while i != MI_NONE { n += 1; i = mfn.instrs[i].next; } return n; }

mc_combine_instructions :: (b: Mbb) -> bool {
    changed := false;
    incremental := false;
    nx := mfn.blocks[b].first;
    last_update := MI_NONE;
    // RegUnits (a SparseSet over all register units): allocated on the first candidate sequence only, so blocks
    // without combiner patterns don't clear a 221-entry table
    units: [..] Mtm_Unit; units.allocator = temp;
    while nx != MI_NONE {
        i := nx;
        nx = mfn.instrs[nx].next;
        patterns: [..] s64; patterns.allocator = temp;
        if !tii_get_machine_combiner_patterns(i, *patterns) continue;
        for p: patterns {
            ins: [..] Mi; ins.allocator = temp;
            del: [..] Mi; del.allocator = temp;
            idx_for_vreg: [..] Mc_Vreg_Idx; idx_for_vreg.allocator = temp;
            tii_gen_alternative_code_sequence(i, p, *ins, *del, *idx_for_vreg);
            if !ins.count continue;
            if !units.count array_resize(*units, X86_NUM_REG_UNITS);
            if incremental && last_update != nx {
                x := last_update;
                while x != nx { mtm_update_depth(mfn.instrs[x].parent, x, *units); x = mfn.instrs[x].next; }
                last_update = nx;
            }
            // not a throughput pattern, not optimizing for size with fewer instructions (2 for 2)
            mtm_get_trace(b);
            if mc_improves_critical_path_len(b, i, ins, del, idx_for_vreg, !incremental) && mc_preserves_resource_len(b, ins, del) {
                if mc_block_size(b) > MC_INC_THRESHOLD { incremental = true; last_update = nx; }
                mc_insert_delete(b, i, ins, del, *units, incremental);
                changed = true;
                break;
            }
            for ins mfn.instrs[it].erased = true;   // MF->deleteMachineInstr
        }
    }
    if changed && incremental mtm_invalidate(b);
    return changed;
}

ms_machine_combiner_run :: () -> bool {
    tsm_init();
    mca_scope_begin(); mdt_compute(); mloop_compute(); mca_scope_end();
    mtm_init();
    changed := false;
    b := mfn.first_block;
    while b != MI_NONE { changed |= mc_combine_instructions(b); b = mfn.blocks[b].next; }
    return changed;
}
