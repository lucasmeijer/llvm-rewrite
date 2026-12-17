// X86CmovConversion ("x86-cmov-conversion"): turns CMOV groups into branches when that shortens the critical path
// of an innermost loop (and always for CMOVs with a memory operand, -x86-cmov-converter-force-mem-operand).
// Ported from llvm/lib/Target/X86/X86CmovConversion.cpp; latencies from the TargetSchedModel of ra_sched_dag.jai.

MS_CMOV_GAIN_CYCLE_THRESHOLD :: 4;

Ms_Cmov_Group :: [..] Mi;

ms_cmov_collect_candidates :: (blocks: [] Mbb, groups: *[..] Ms_Cmov_Group, include_loads: bool) -> bool {
    for b: blocks {
        group: Ms_Cmov_Group; group.allocator = temp;
        first_cc: u32 = X86.COND_INVALID; first_opp: u32 = X86.COND_INVALID; mem_cc: u32 = X86.COND_INVALID;
        found_non_cmov := false; skip := false;
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            if mi_is_debug_instr(i) continue;
            cc := x86_get_cond_from_cmov(i);
            if cc != X86.COND_INVALID && !(mfn.instrs[i].flags & MIF_UNPREDICTABLE) && (include_loads || !mi_may_load(i)) {
                if !group.count {
                    first_cc = cc; first_opp = x86_get_opposite_branch_condition(cc); mem_cc = X86.COND_INVALID;
                    found_non_cmov = false; skip = false;
                }
                array_add(*group, i);
                if found_non_cmov || (cc != first_cc && cc != first_opp) skip = true;
                if mi_may_load(i) {
                    if mem_cc == X86.COND_INVALID mem_cc = cc;
                    else if cc != mem_cc skip = true;
                }
                if !skip {
                    for u: ra_vreg_use_nodbg_instrs(mi_op(i, 0).reg) if mi_opc(u) == X86.SUBREG_TO_REG { skip = true; break; }
                }
                continue;
            }
            if !group.count continue;
            found_non_cmov = true;
            if mi_defines_register(i, X86.EFLAGS) {
                if !skip array_add(groups, group);
                fresh: Ms_Cmov_Group; fresh.allocator = temp; group = fresh;
            }
        }
        if !group.count continue;
        if !skip array_add(groups, group);
    }
    return groups.count != 0;
}

ms_depth_of_opt_cmov :: (t: u32, f: u32) -> u32 {
    return max((t * 3 + f + 3) / 4, (f * 3 + t + 3) / 4);
}

ms_cmov_check_profitable :: (blocks: [] Mbb, groups: *[..] Ms_Cmov_Group) -> bool {
    Depth_Info :: struct { depth: u32; opt: u32; }
    depth_map: Table(Mi, Depth_Info); depth_map.allocator = temp;
    loop_depth: [2] Depth_Info;
    reg_def_virt: Table(Mreg, Mi); reg_def_virt.allocator = temp;
    reg_def_phys: Table(Mreg, Mi); reg_def_phys.allocator = temp;
    op_to_def: Table(Mo, Mi); op_to_def.allocator = temp;   // by operand row id (stable while nothing changes)
    cmovs: [..] Mi; cmovs.allocator = temp;
    for g: groups.* for g array_add(*cmovs, it);
    lookup_depth :: (m: *Table(Mi, Depth_Info), i: Mi) -> Depth_Info { found, d := table_find(m, i); return ifx found then d else .{}; }
    def_of :: (t: *Table(Mo, Mi), o: Mo) -> Mi { found, d := table_find(t, o); return ifx found then d else MI_NONE; }
    for it_iter: 0..1 {
        max_depth := *loop_depth[it_iter];
        for b: blocks {
            table_reset(*reg_def_phys);
            i := mfn.blocks[b].first;
            while i != MI_NONE {
                defer i = mfn.instrs[i].next;
                if mi_is_debug_instr(i) continue;
                mi_depth: u32 = 0; mi_opt: u32 = 0;
                is_cmov := array_find(cmovs, i);
                // MI.uses(): the operands after the explicit defs
                first_use := cast(s64) mcid_num_defs(mi_opc(i));
                for k: first_use..mi_num_operands(i)-1 {
                    op := mi_op(i, k);
                    if op.kind != .REGISTER || (op.flags & MO_DEF) continue;
                    r := op.reg;
                    found, d := table_find(ifx mreg_is_virtual(r) then *reg_def_virt else *reg_def_phys, r);
                    if found && d != MI_NONE {
                        table_set(*op_to_def, mi_op_id(i, k), d);
                        info := lookup_depth(*depth_map, d);
                        mi_depth = max(mi_depth, info.depth);
                        if !is_cmov mi_opt = max(mi_opt, info.opt);
                    }
                }
                if is_cmov {
                    mi_opt = ms_depth_of_opt_cmov(lookup_depth(*depth_map, def_of(*op_to_def, mi_op_id(i, 1))).opt,
                                                  lookup_depth(*depth_map, def_of(*op_to_def, mi_op_id(i, 2))).opt);
                }
                for k: 0..mi_num_operands(i)-1 {
                    op := mi_op(i, k);
                    if op.kind != .REGISTER || !(op.flags & MO_DEF) continue;
                    table_set(ifx mreg_is_virtual(op.reg) then *reg_def_virt else *reg_def_phys, op.reg, i);
                }
                lat := cast(u32) tsm_compute_instr_latency(i);
                mi_depth += lat; mi_opt += lat;
                table_set(*depth_map, i, .{mi_depth, mi_opt});
                max_depth.depth = max(max_depth.depth, mi_depth);
                max_depth.opt = max(max_depth.opt, mi_opt);
            }
        }
    }
    diff0 := loop_depth[0].depth - loop_depth[0].opt;
    diff1 := loop_depth[1].depth - loop_depth[1].opt;
    if diff1 < MS_CMOV_GAIN_CYCLE_THRESHOLD return false;
    worth := false;
    if diff1 == diff0 worth = diff0 * 8 >= loop_depth[0].depth;
    else if diff1 > diff0 worth = (diff1 - diff0) * 2 >= (loop_depth[1].depth - loop_depth[0].depth) && diff1 * 8 >= loop_depth[1].depth;
    if !worth return false;
    penalty := cast(u32) X86_SCHED_MODEL.MISPREDICT_PENALTY;
    kept: [..] Ms_Cmov_Group; kept.allocator = temp;
    for g: groups.* {
        ok := true;
        for i: g {
            // use_instructions of the def (debug uses included)
            n := 0; only := MI_NONE;
            o := mri_reg_list_head(mi_op(i, 0).reg);
            last := MI_NONE;
            while o != MI_NONE {
                u := *mfn.operands[o];
                o = u.reg_next;
                if u.flags & MO_DEF continue;
                if u.parent != last { n += 1; only = u.parent; last = u.parent; }
            }
            if n == 1 && (mi_opc(only) == X86.MOV64rm || mi_opc(only) == X86.MOV32rm) { ok = false; break; }
            cond_cost := lookup_depth(*depth_map, def_of(*op_to_def, mi_op_id(i, 4))).depth;
            val_cost := ms_depth_of_opt_cmov(lookup_depth(*depth_map, def_of(*op_to_def, mi_op_id(i, 1))).depth,
                                             lookup_depth(*depth_map, def_of(*op_to_def, mi_op_id(i, 2))).depth);
            if val_cost > cond_cost || (cond_cost - val_cost) * 4 < penalty { ok = false; break; }
        }
        if ok array_add(*kept, g);
    }
    groups.count = 0;
    for kept array_add(groups, it);
    return groups.count != 0;
}

ms_cmov_check_eflags_live :: (i: Mi) -> bool {
    if mi_kills_register(i, X86.EFLAGS) return false;
    x := mfn.instrs[i].next;
    while x != MI_NONE {
        if mi_reads_register(x, X86.EFLAGS) return true;
        if mi_defines_register(x, X86.EFLAGS) return false;
        x = mfn.instrs[x].next;
    }
    for s: mfn.blocks[mfn.instrs[i].parent].succs if mbb_is_live_in(s, X86.EFLAGS) return true;
    return false;
}

// MachineBasicBlock::transferSuccessorsAndUpdatePHIs(FromMBB)
mbb_transfer_successors_and_update_phis :: (b: Mbb, from: Mbb) {
    if b == from return;
    while mfn.blocks[from].succs.count {
        s := mfn.blocks[from].succs[0];
        if mfn.blocks[from].succ_probs.count mc_add_successor(b, s, mfn.blocks[from].succ_probs[0]);
        else mc_add_successor_without_prob(b, s);
        mbb_remove_successor_at(from, 0);
        p := mfn.blocks[s].first;
        while p != MI_NONE && mi_is_phi(p) {
            k := 2;
            while k < mi_num_operands(p) { if cast(Mbb) mi_op(p, k).index == from mi_op(p, k).index = b; k += 2; }
            p = mfn.instrs[p].next;
        }
    }
}

ms_cmov_convert_group :: (group: [] Mi) {
    first := group[0]; last_cmov := group[group.count - 1];
    // packCmovGroup: debug instructions inside the group move after it
    dbg: [..] Mi; dbg.allocator = temp;
    x := first;
    while x != last_cmov { if mi_is_debug_instr(x) array_add(*dbg, x); x = mfn.instrs[x].next; }
    for < dbg mi_move_before(it, mfn.instrs[last_cmov].parent, mfn.instrs[last_cmov].next);
    dl := mfn.instrs[first].debug_loc;
    cc := x86_get_cond_from_cmov(first);
    opp := x86_get_opposite_branch_condition(cc);
    for g: group if mi_may_load(g) && x86_get_cond_from_cmov(g) == cc { t := cc; cc = opp; opp = t; break; }
    b := mfn.instrs[first].parent;
    ir_b := mfn.blocks[b].ir_block;
    false_mbb := mbb_create(ir_b);
    sink_mbb := mbb_create(ir_b);
    after := mfn.blocks[b].next;
    mf_insert_block(after, false_mbb);
    mf_insert_block(after, sink_mbb);
    if ms_cmov_check_eflags_live(last_cmov) { mbb_add_live_in(false_mbb, X86.EFLAGS); mbb_add_live_in(sink_mbb, X86.EFLAGS); }
    // splice everything after the last CMOV into the sink block
    x = mfn.instrs[last_cmov].next;
    while x != MI_NONE { n := mfn.instrs[x].next; mi_move_before(x, sink_mbb, MI_NONE); x = n; }
    mbb_transfer_successors_and_update_phis(sink_mbb, b);
    mc_add_successor_without_prob(b, false_mbb);
    mc_add_successor_without_prob(b, sink_mbb);
    j := ms_build(b, MI_NONE, X86.JCC_1, dl);
    mi_add_mbb(j, sink_mbb);
    mi_add_imm(j, cc);
    mc_add_successor_without_prob(false_mbb, sink_mbb);

    begin := first;
    end_ := mfn.instrs[last_cmov].next;   // MI_NONE now (the tail moved)
    false_rewrite: Table(Mreg, Mreg); false_rewrite.allocator = temp;
    x = begin;
    while x != end_ {
        i := x;
        x = mfn.instrs[x].next;
        if !mi_may_load(i) {
            fr := mi_op(i, ifx x86_get_cond_from_cmov(i) == cc then 1 else 2).reg;
            while true { found, t := table_find(*false_rewrite, fr); if !found break; fr = t; }
            table_set(*false_rewrite, mi_op(i, 0).reg, fr);
            continue;
        }
        tmp := mri_create_vreg(mri_reg_class(mi_op(i, 0).reg));
        ok, load, data := ms_unfold_memory_operand_load(i, tmp);
        if !ok ra_fatal("X86CmovConversion: should never fail to unfold a loading cmov");
        mbb_insert(b, i, data);
        if begin == i begin = data;
        mbb_insert(false_mbb, MI_NONE, load);
        for k: 0..mi_num_operands(load)-1 {
            op := mi_op(load, k);
            if op.kind != .REGISTER || (op.flags & MO_DEF) continue;
            found, t := table_find(*false_rewrite, op.reg);
            if !found continue;
            mo_set_reg(mi_op_id(load, k), t);
            mi_op(load, k).flags &= ~MO_KILL;
        }
        mi_erase(i);
        table_set(*false_rewrite, mi_op(data, 0).reg, tmp);
    }
    Pair :: struct { a: Mreg; b: Mreg; }
    rewrite: Table(Mreg, Pair); rewrite.allocator = temp;
    sink_pos := mfn.blocks[sink_mbb].first;   // SinkInsertionPoint = SinkMBB->begin() (before the PHIs exist)
    x = begin;
    while x != end_ {
        i := x;
        x = mfn.instrs[x].next;
        dst := mi_op(i, 0).reg; op1 := mi_op(i, 1).reg; op2 := mi_op(i, 2).reg;
        if x86_get_cond_from_cmov(i) == opp { t := op1; op1 = op2; op2 = t; }
        f1, p1 := table_find(*rewrite, op1); if f1 op1 = p1.a;
        f2, p2 := table_find(*rewrite, op2); if f2 op2 = p2.b;
        phi := ms_build(sink_mbb, sink_pos, X86.PHI, dl);
        mi_add_reg(phi, dst, MO_DEF);
        mi_add_reg(phi, op1); mi_add_mbb(phi, false_mbb);
        mi_add_reg(phi, op2); mi_add_mbb(phi, b);
        table_set(*rewrite, dst, .{op1, op2});
    }
    x = begin;
    while x != end_ { n := mfn.instrs[x].next; mi_erase(x); x = n; }
}

ms_cmov_conversion_run :: () -> bool {
    changed := false;
    // ForceMemOperand: groups with a memory operand, in every block
    all: [..] Ms_Cmov_Group; all.allocator = temp;
    blocks: [..] Mbb; blocks.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE { array_add(*blocks, b); b = mfn.blocks[b].next; }
    if ms_cmov_collect_candidates(blocks, *all, true) {
        for g: all {
            any_load := false;
            for g if mi_may_load(it) any_load = true;
            if !any_load continue;
            changed = true;
            ms_cmov_convert_group(g);
        }
    }
    mca_scope_begin(); mdt_compute(); mloop_compute(); mca_scope_end();
    loops: [..] Loop_Id; loops.allocator = temp;
    for mloops.top_level array_add(*loops, it);
    k := 0;
    while k < loops.count { for li_subloops(mloops, loops[k]) array_add(*loops, it); k += 1; }
    // the blocks of every innermost loop, taken before any conversion (new blocks join their loop at the end)
    loop_blocks: [..] [..] Mbb; loop_blocks.allocator = temp;
    for l: loops {
        lb: [..] Mbb; lb.allocator = temp;
        if !li_subloops(mloops, l).count for mloop_blocks(l) array_add(*lb, it);
        array_add(*loop_blocks, lb);
    }
    for l, li: loops {
        if li_subloops(mloops, l).count continue;
        groups: [..] Ms_Cmov_Group; groups.allocator = temp;
        if !ms_cmov_collect_candidates(loop_blocks[li], *groups, false) continue;
        if !ms_cmov_check_profitable(loop_blocks[li], *groups) continue;
        changed = true;
        for g: groups ms_cmov_convert_group(g);
    }
    return changed;
}
