// Early MachineLICM (llc -O1+ "early-machinelicm", MachineLICMImpl with PreRegAlloc = true).
// Ported from llvm/lib/CodeGen/MachineLICM.cpp and MachineLoop::isLoopInvariant (MachineLoopInfo.cpp).
// Not ported: the block-hotness check (only active with profile data).

MS_LICM_LARGE_SWITCH :: 25;

Ms_Licm :: struct {
    changed: bool;
    first_in_loop: bool;
    reg_seen: [..] bool;                      // RegSeen, by vreg index
    reg_pressure: [X86_NUM_PRESSURE_SETS] s32;
    reg_limit: [X86_NUM_PRESSURE_SETS] s32;
    back_trace: [..] [X86_NUM_PRESSURE_SETS] s32;
    // CSEMap: preheader -> opcode -> instructions, flattened (insertion order kept)
    cse_map: [..] Ms_Licm_Cse;
    cse_map_blocks: [..] Mbb;                 // DenseMap iteration order: the blocks in insertion order
    allowed_to_hoist_loads: [..] bool;        // by Loop_Id
    speculation_state: u8;                    // 0 false, 1 true, 2 unknown
    exit_blocks_loop: Loop_Id = 0xFFFF_FFFF;
    exit_blocks: [..] Mbb;
}
Ms_Licm_Cse :: struct { b: Mbb; opc: u32; i: Mi; }

Ms_Cost :: struct { w: [X86_NUM_PRESSURE_SETS] s32; present: [X86_NUM_PRESSURE_SETS] bool; }

ms_licm_run :: () -> bool {
    st: Ms_Licm;
    st.reg_seen.allocator = temp; st.back_trace.allocator = temp; st.cse_map.allocator = temp;
    st.cse_map_blocks.allocator = temp; st.allowed_to_hoist_loads.allocator = temp; st.exit_blocks.allocator = temp;
    mca_scope_begin(); mdt_compute(); mloop_compute(); mca_scope_end();
    for k: 0..X86_NUM_PRESSURE_SETS-1 st.reg_limit[k] = cast(s32) x86_pressure_set_limit(k);
    ms_licm_init_loads_hoistable_loops(*st);
    // the worklist holds loop headers: a preheader split recomputes MachineLoopInfo (new Loop_Ids)
    work: [..] Mbb; work.allocator = temp;
    for mloops.top_level array_add(*work, mloop_header(it));
    while work.count {
        h := work[work.count - 1];
        work.count -= 1;
        l := ms_loop_of_header(h);
        if l == NONE continue;
        st.first_in_loop = true;
        ms_licm_hoist_out_of_loop(*st, h, l);
        st.cse_map.count = 0;
        st.cse_map_blocks.count = 0;
    }
    return st.changed;
}

ms_loop_of_header :: (h: Mbb) -> Loop_Id {
    l := mloop_for(h);
    while l != NONE && mloop_header(l) != h l = mloop_parent(l);
    return l;
}

ms_licm_allowed_to_hoist_loads :: (st: *Ms_Licm, l: Loop_Id) -> bool {
    h := mloop_header(l);
    return h < cast(u32) st.allowed_to_hoist_loads.count && st.allowed_to_hoist_loads[h];
}

ms_licm_init_loads_hoistable_loops :: (st: *Ms_Licm) {
    array_resize(*st.allowed_to_hoist_loads, mfn.blocks.count);
    allowed: [..] bool; allowed.allocator = temp;
    array_resize(*allowed, mloops.loops.count);
    work: [..] Loop_Id; work.allocator = temp;
    pre: [..] Loop_Id; pre.allocator = temp;
    for mloops.top_level array_add(*work, it);
    while work.count {
        l := work[work.count - 1];
        work.count -= 1;
        allowed[l] = true;
        array_add(*pre, l);
        for li_subloops(mloops, l) array_add(*work, it);
    }
    for < l: pre {
        for b: mloop_blocks(l) {
            if !allowed[l] continue;
            i := mfn.blocks[b].first;
            while i != MI_NONE {
                if !mi_is_load_fold_barrier(i) && !mi_may_store(i) && !mi_is_call(i) && !(mi_may_load(i) && mi_has_ordered_memory_ref(i)) {
                    i = mfn.instrs[i].next;
                    continue;
                }
                p := l;
                while p != NONE { allowed[p] = false; p = mloop_parent(p); }
                break;
            }
        }
    }
    for allowed st.allowed_to_hoist_loads[mloop_header(cast(Loop_Id) it_index)] = it;
}

ms_licm_is_exit_block :: (st: *Ms_Licm, l: Loop_Id, b: Mbb) -> bool {
    if st.exit_blocks_loop != l {
        st.exit_blocks.count = 0;
        mloop_exit_blocks(l, *st.exit_blocks);
        st.exit_blocks_loop = l;
    }
    return array_find(st.exit_blocks, b);
}

mloop_contains_instr :: (l: Loop_Id, i: Mi) -> bool { return mloop_contains(l, mfn.instrs[i].parent); }

// MachineLoop::isLoopInvariant(I, ExcludeReg)
ms_loop_is_invariant :: (l: Loop_Id, i: Mi, exclude: Mreg = 0) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER continue;
        r := op.reg;
        if r == 0 || r == exclude continue;
        if mreg_is_physical(r) {
            if !(op.flags & MO_DEF) {
                // isLoopInvariantImplicitPhysReg: constant physregs only (X86 does not analyze physregs in loops)
                if !mri_is_constant_phys_reg(r) return false;
                continue;
            } else if !(op.flags & MO_DEAD) {
                return false;
            } else if mbb_is_live_in(mloop_header(l), r) {
                return false;
            }
        }
        if !mo_reads_reg(op) continue;
        d := mri_get_vreg_def(r);
        if d == MI_NONE ra_fatal("MachineLICM: machine instr not mapped for this vreg");
        if mloop_contains_instr(l, d) return false;
    }
    return true;
}

ms_licm_is_guaranteed_to_execute :: (st: *Ms_Licm, b: Mbb, l: Loop_Id) -> bool {
    if st.speculation_state != 2 return st.speculation_state == 0;
    if b != mloop_header(l) {
        exiting: [..] Mbb; exiting.allocator = temp;
        mloop_exiting_blocks(l, *exiting);
        for e: exiting if !mdt_dominates(b, e) { st.speculation_state = 1; return false; }
    }
    st.speculation_state = 0;
    return true;
}

ms_may_load_from_got_or_constant_pool :: (i: Mi) -> bool {
    if !mfn.instrs[i].mem_ops.count return true;
    for mfn.instrs[i].mem_ops {
        k := mfn.mem_operands[it].ptr_kind;
        if k == .GOT || k == .CONSTANT_POOL return true;
    }
    return false;
}

ms_licm_is_candidate :: (st: *Ms_Licm, i: Mi, l: Loop_Id) -> bool {
    dont_move_across_store := !ms_licm_allowed_to_hoist_loads(st, l);
    // isInvariantStore is always false on X86 (no caller-preserved physical registers)
    if !mi_is_safe_to_move(i, *dont_move_across_store) return false;
    if mi_may_load(i) && !ms_may_load_from_got_or_constant_pool(i) && !ms_licm_is_guaranteed_to_execute(st, mfn.instrs[i].parent, l)
        return false;
    if mi_is_convergent(i) return false;
    return true;
}

ms_licm_is_loop_invariant_inst :: (st: *Ms_Licm, i: Mi, l: Loop_Id) -> bool {
    if !ms_licm_is_candidate(st, i, l) return false;
    return ms_loop_is_invariant(l, i);
}

ms_licm_has_loop_phi_use :: (st: *Ms_Licm, mi_: Mi, l: Loop_Id) -> bool {
    work: [..] Mi; work.allocator = temp;
    array_add(*work, mi_);
    while work.count {
        i := work[work.count - 1];
        work.count -= 1;
        for k: 0..mi_num_operands(i)-1 {
            op := mi_op(i, k);
            if op.kind != .REGISTER || !(op.flags & MO_DEF) || !mreg_is_virtual(op.reg) continue;
            // use_instructions (debug uses included)
            o := mri_reg_list_head(op.reg);
            last := MI_NONE;
            while o != MI_NONE {
                u := *mfn.operands[o];
                o = u.reg_next;
                if u.flags & MO_DEF continue;
                use_mi := u.parent;
                if use_mi == last continue;
                last = use_mi;
                if mi_is_phi(use_mi) {
                    if mloop_contains_instr(l, use_mi) return true;
                    if ms_licm_is_exit_block(st, l, mfn.instrs[use_mi].parent) return true;
                    continue;
                }
                if mi_is_copy(use_mi) && mloop_contains_instr(l, use_mi) array_add(*work, use_mi);
            }
        }
    }
    return false;
}

// X86InstrInfo::isHighLatencyDef
// (memoized per opcode: the answer is a property of the opcode's name)
x86_high_latency_memo: [..] u8;   // 0 = unknown, 1 = no, 2 = yes
x86_is_high_latency_def :: (o: u32) -> bool {
    if o < x86_high_latency_memo.count { m := x86_high_latency_memo[o]; if m return m == 2; }
    r := x86_is_high_latency_def_uncached(o);
    if o >= x86_high_latency_memo.count {
        if !x86_high_latency_memo.allocator.proc x86_high_latency_memo.allocator = context.default_allocator;
        old := x86_high_latency_memo.count;
        array_resize(*x86_high_latency_memo, max(cast(s64) o + 1, cast(s64) X86.INSTRUCTION_LIST_END));
        for old..x86_high_latency_memo.count-1 x86_high_latency_memo[it] = 0;
    }
    x86_high_latency_memo[o] = ifx r then cast(u8) 2 else 1;
    return r;
}
x86_is_high_latency_def_uncached :: (o: u32) -> bool {
    n := x86_opcode_name(o);
    for p: string.["DIVPD", "DIVPS", "DIVSD", "DIVSS", "SQRTPD", "SQRTPS", "SQRTSD", "SQRTSS", "VDIVPD", "VDIVPS",
                   "VDIVSD", "VDIVSS", "VSQRTPD", "VSQRTPS", "VSQRTSD", "VSQRTSS", "VRCP14", "VRCP28", "VRSQRT14",
                   "VRSQRT28", "VGATHER", "VPGATHER", "VSCATTER", "VPSCATTER", "VEXP2", "VRCPPH", "VRCPSH",
                   "VRSQRTPH", "VRSQRTSH", "VDIVPH", "VDIVSH", "VSQRTPH", "VSQRTSH", "VGETEXP", "VREDUCE"]
        if begins_with(n, p) return true;
    return false;
}

ms_licm_has_high_operand_latency :: (i: Mi, reg: Mreg, l: Loop_Id) -> bool {
    uses := ra_vreg_use_nodbg_instrs(reg);
    if !uses.count return false;
    for u: uses {
        if mi_is_copy_like(u) continue;
        if !mloop_contains_instr(l, u) continue;
        for k: 0..mi_num_operands(u)-1 {
            op := mi_op(u, k);
            if op.kind != .REGISTER || (op.flags & MO_DEF) || op.reg != reg continue;
            // X86InstrInfo::hasHighOperandLatency = isHighLatencyDef(DefMI opcode)
            if x86_is_high_latency_def(mi_opc(i)) return true;
        }
        break;
    }
    return false;
}

// IsCheapInstruction: hasLowDefLatency is false without itineraries (X86 uses a machine model)
ms_licm_is_cheap :: (i: Mi) -> bool {
    return mi_is_as_cheap_as_a_move_desc(i) || mi_opc(i) == X86.SUBREG_TO_REG;
}

ms_licm_calc_register_cost :: (st: *Ms_Licm, i: Mi, consider_seen: bool, consider_unseen_as_def: bool) -> Ms_Cost {
    cost: Ms_Cost;
    if mi_is_implicit_def(i) return cost;
    n := min(cast(s64) mcid_num_operands(mi_opc(i)), mi_num_operands(i));
    for k: 0..n-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_IMPLICIT) continue;
        r := op.reg;
        if !mreg_is_virtual(r) continue;
        is_new := false;
        if consider_seen {
            idx := mreg_virt_index(r);
            if idx >= cast(u32) st.reg_seen.count {
                old := st.reg_seen.count;
                array_resize(*st.reg_seen, mfn.vregs.count + 16);
                for j: old..st.reg_seen.count-1 st.reg_seen[j] = false;
            }
            is_new = !st.reg_seen[idx];
            st.reg_seen[idx] = true;
        }
        rc := mri_reg_class(r);
        w := x86_rc_reg_weight(rc);
        rc_cost: s32 = 0;
        if op.flags & MO_DEF rc_cost = w;
        else {
            is_kill := (op.flags & MO_KILL) != 0 || mri_has_one_non_dbg_use(r);
            if is_new && !is_kill && consider_unseen_as_def rc_cost = w;
            else if !is_new && is_kill rc_cost = -w;
        }
        if rc_cost == 0 continue;
        for ps: x86_rc_pressure_sets(rc) { cost.w[ps] += rc_cost; cost.present[ps] = true; }
    }
    return cost;
}

ms_licm_update_reg_pressure :: (st: *Ms_Licm, i: Mi, consider_unseen_as_def := false) {
    cost := ms_licm_calc_register_cost(st, i, true, consider_unseen_as_def);
    for k: 0..X86_NUM_PRESSURE_SETS-1 {
        if !cost.present[k] continue;
        if st.reg_pressure[k] < -cost.w[k] st.reg_pressure[k] = 0;
        else st.reg_pressure[k] += cost.w[k];
    }
}

// TII->analyzeBranch(MBB, TBB, FBB, Cond, false) succeeds with an empty condition: the block falls through or
// ends in one unconditional JMP_1
ms_block_ends_unconditionally :: (b: Mbb) -> bool {
    t := mbb_first_terminator(b);
    if t == MI_NONE return true;
    return mi_opc(t) == X86.JMP_1 && mfn.instrs[t].next == MI_NONE;
}

ms_licm_init_reg_pressure :: (st: *Ms_Licm, b: Mbb) {
    for * st.reg_pressure it.* = 0;
    if mfn.blocks[b].preds.count == 1 && ms_block_ends_unconditionally(b)
        ms_licm_init_reg_pressure(st, mfn.blocks[b].preds[0]);
    i := mfn.blocks[b].first;
    while i != MI_NONE { ms_licm_update_reg_pressure(st, i, true); i = mfn.instrs[i].next; }
}

ms_licm_can_cause_high_reg_pressure :: (st: *Ms_Licm, cost: *Ms_Cost, cheap: bool) -> bool {
    for k: 0..X86_NUM_PRESSURE_SETS-1 {
        if !cost.present[k] continue;
        w := cost.w[k];
        if w <= 0 continue;
        limit := st.reg_limit[k];
        if cheap return true;   // !HoistCheapInsts
        for rp: st.back_trace if rp[k] + w >= limit return true;
    }
    return false;
}

ms_licm_update_back_trace_reg_pressure :: (st: *Ms_Licm, i: Mi) {
    cost := ms_licm_calc_register_cost(st, i, false, false);
    for * rp: st.back_trace for k: 0..X86_NUM_PRESSURE_SETS-1 if cost.present[k] rp.*[k] += cost.w[k];
}

ms_is_triv_remat :: (i: Mi) -> bool {
    if !ms_is_rematerializable(i) return false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && !(op.flags & MO_DEF) && mreg_is_virtual(op.reg) return false;
    }
    return true;
}

ms_licm_is_profitable_to_hoist :: (st: *Ms_Licm, i: Mi, l: Loop_Id) -> bool {
    if mi_is_implicit_def(i) return true;
    // isCopyFeedingInvariantStore: never on X86 (no caller-preserved physical registers)
    cheap := ms_licm_is_cheap(i);
    creates_copy := ms_licm_has_loop_phi_use(st, i, l);
    if cheap && creates_copy return false;
    if ms_is_triv_remat(i) return true;
    n := min(cast(s64) mcid_num_operands(mi_opc(i)), mi_num_operands(i));
    for k: 0..n-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_IMPLICIT) || !mreg_is_virtual(op.reg) continue;
        if (op.flags & MO_DEF) && ms_licm_has_high_operand_latency(i, op.reg, l) return true;
    }
    cost := ms_licm_calc_register_cost(st, i, false, false);
    if !ms_licm_can_cause_high_reg_pressure(st, *cost, cheap) return true;
    if creates_copy return false;
    if !ms_licm_is_guaranteed_to_execute(st, mfn.instrs[i].parent, l) && !ms_licm_may_cse(st, i) return false;
    if mi_is_copy(i) || mi_opc(i) == X86.REG_SEQUENCE {
        def := mi_op(i, 0).reg;
        ok := mreg_is_virtual(def);
        if ok for k: 1..mi_num_operands(i)-1 {
            op := mi_op(i, k);
            if op.kind == .REGISTER && !(op.flags & MO_DEF) && !mreg_is_virtual(op.reg) && !mri_is_constant_phys_reg(op.reg) { ok = false; break; }
        }
        if ok && ms_licm_is_loop_invariant_inst(st, i, l) {
            for u: ra_vreg_use_nodbg_instrs(def) {
                if !mloop_contains_instr(l, u) continue;
                if ms_licm_can_cause_high_reg_pressure(st, *cost, false) && !ms_loop_is_invariant(l, u, def) continue;
                return true;
            }
        }
    }
    if !ms_is_triv_remat(i) && !mi_is_dereferenceable_invariant_load(i) return false;
    return true;
}

ms_licm_init_cse_map :: (st: *Ms_Licm, b: Mbb) {
    if !array_find(st.cse_map_blocks, b) array_add(*st.cse_map_blocks, b);
    i := mfn.blocks[b].first;
    while i != MI_NONE { array_add(*st.cse_map, .{b, mi_opc(i), i}); i = mfn.instrs[i].next; }
}

// LookForDuplicate: TargetInstrInfo::produceSameValue = isIdenticalTo(IgnoreVRegDefs)
ms_licm_look_for_duplicate :: (st: *Ms_Licm, i: Mi, b: Mbb) -> Mi {
    o := mi_opc(i);
    for st.cse_map if it.b == b && it.opc == o && !mfn.instrs[it.i].erased && mi_is_identical_to(i, it.i, .IGNORE_VREG_DEFS) return it.i;
    return MI_NONE;
}
ms_licm_has_cse_entries :: (st: *Ms_Licm, b: Mbb, o: u32) -> bool {
    for st.cse_map if it.b == b && it.opc == o return true;
    return false;
}

ms_licm_eliminate_cse :: (st: *Ms_Licm, i: Mi, b: Mbb) -> bool {
    if mi_is_implicit_def(i) return false;
    if mi_may_load(i) && !mi_is_dereferenceable_invariant_load(i) return false;
    dup := ms_licm_look_for_duplicate(st, i, b);
    if dup == MI_NONE return false;
    defs: [..] s64; defs.allocator = temp;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && (op.flags & MO_DEF) && !mreg_is_physical(op.reg) array_add(*defs, k);
    }
    orig_rcs: [..] u32; orig_rcs.allocator = temp;
    for idx, n: defs {
        r := mi_op(i, idx).reg;
        dr := mi_op(dup, idx).reg;
        array_add(*orig_rcs, mri_reg_class(dr));
        if !mri_constrain_reg_class(dr, mri_reg_class(r)) {
            for j: 0..n-1 mri_set_reg_class(mi_op(dup, defs[j]).reg, orig_rcs[j]);
            return false;
        }
    }
    for idx: defs {
        r := mi_op(i, idx).reg;
        dr := mi_op(dup, idx).reg;
        mri_replace_reg_with(r, dr);
        mri_clear_kill_flags(dr);
        if !mri_use_nodbg_empty(dr) mi_op(dup, idx).flags &= ~MO_DEAD;
    }
    mi_erase(i);
    return true;
}

ms_licm_may_cse :: (st: *Ms_Licm, i: Mi) -> bool {
    if mi_may_load(i) && !mi_is_dereferenceable_invariant_load(i) return false;
    for b: st.cse_map_blocks {
        if !mdt_dominates(b, mfn.instrs[i].parent) continue;
        if !ms_licm_has_cse_entries(st, b, mi_opc(i)) || mi_is_implicit_def(i) continue;
        if ms_licm_look_for_duplicate(st, i, b) != MI_NONE return true;
    }
    return false;
}

MS_HOIST_NOT :: 1; MS_HOIST_DONE :: 2; MS_HOIST_ERASED :: 4;

ms_licm_hoist :: (st: *Ms_Licm, i_in: Mi, preheader: Mbb, l: Loop_Id) -> u32 {
    i := i_in;
    extracted := false;
    if !ms_licm_is_loop_invariant_inst(st, i, l) || !ms_licm_is_profitable_to_hoist(st, i, l) {
        i = ms_licm_extract_hoistable_load(st, i, l);
        if i == MI_NONE return MS_HOIST_NOT;
        extracted = true;
    }
    if st.first_in_loop { ms_licm_init_cse_map(st, preheader); st.first_in_loop = false; }
    o := mi_opc(i);
    cse_done := false;
    for b: st.cse_map_blocks {
        if !mdt_dominates(b, mfn.instrs[i].parent) continue;
        if ms_licm_has_cse_entries(st, b, o) && ms_licm_eliminate_cse(st, i, b) { cse_done = true; break; }
    }
    if !cse_done {
        mi_move_before(i, preheader, mbb_first_terminator(preheader));
        mfn.instrs[i].debug_loc = NONE;
        ms_licm_update_back_trace_reg_pressure(st, i);
        for k: 0..mi_num_operands(i)-1 {
            op := mi_op(i, k);
            if op.kind == .REGISTER && (op.flags & MO_DEF) && !(op.flags & MO_DEAD) {
                if mreg_is_virtual(op.reg) mri_clear_kill_flags(op.reg); else ms_clear_phys_kill_flags(op.reg);
            }
        }
        if !array_find(st.cse_map_blocks, preheader) array_add(*st.cse_map_blocks, preheader);
        array_add(*st.cse_map, .{preheader, o, i});
    }
    st.changed = true;
    if cse_done || extracted return MS_HOIST_DONE | MS_HOIST_ERASED;
    return MS_HOIST_DONE;
}

ms_licm_hoist_out_of_loop :: (st: *Ms_Licm, header: Mbb, cur_in: Loop_Id) {
    cur := cur_in;
    preheader := mloop_preheader(cur);
    if preheader == MI_NONE {
        // getOrCreatePreheader: split the edge from the single loop predecessor
        pred := mloop_predecessor(cur);
        if pred == MI_NONE return;
        preheader = mbb_split_critical_edge(pred, header);
        if preheader == MI_NONE return;
        st.changed = true;
        ms_licm_after_split();
        st.exit_blocks_loop = 0xFFFF_FFFF;
        cur = ms_loop_of_header(header);
        if cur == NONE return;
    }
    scopes: [..] Mbb; scopes.allocator = temp;
    work: [..] Mbb; work.allocator = temp;
    parent_of: Table(Mbb, Mbb); parent_of.allocator = temp;
    open_children: Table(Mbb, s32); open_children.allocator = temp;
    array_add(*work, header);
    while work.count {
        b := work[work.count - 1];
        work.count -= 1;
        ml := mloop_for(b);
        if ml != NONE && mfn.blocks[mloop_header(ml)].is_eh_pad continue;
        if !mloop_contains(cur, b) continue;
        array_add(*scopes, b);
        if mfn.blocks[b].succs.count >= MS_LICM_LARGE_SWITCH { table_set(*open_children, b, 0); continue; }
        start := work.count;
        for c: mdt_children(*mdt, b) { table_set(*parent_of, c, b); array_add(*work, c); }
        // reverse the added children
        lo := start; hi := work.count - 1;
        while lo < hi { t := work[lo]; work[lo] = work[hi]; work[hi] = t; lo += 1; hi -= 1; }
        table_set(*open_children, b, cast(s32) (work.count - start));
    }
    if !scopes.count return;
    for * st.reg_seen it.* = false;
    st.back_trace.count = 0;
    ms_licm_init_reg_pressure(st, preheader);
    for b: scopes {
        array_add(*st.back_trace, st.reg_pressure);   // EnterScope
        st.speculation_state = 2;
        ii := mfn.blocks[b].first;
        while ii != MI_NONE {
            i := ii;
            ii = mfn.instrs[i].next;
            res := ms_licm_hoist(st, i, preheader, cur);
            if res & MS_HOIST_NOT {
                inner: [..] Loop_Id; inner.allocator = temp;
                ll := mloop_for(mfn.instrs[i].parent);
                while ll != cur && ll != NONE { array_add(*inner, ll); ll = mloop_parent(ll); }
                while inner.count {
                    il := inner[inner.count - 1];
                    inner.count -= 1;
                    ip := mloop_preheader(il);
                    if ip != MI_NONE {
                        res = ms_licm_hoist(st, i, ip, il);
                        if res & MS_HOIST_DONE break;
                    }
                }
            }
            if res & MS_HOIST_ERASED continue;
            ms_licm_update_reg_pressure(st, i);
        }
        // ExitScopeIfDone
        found, oc := table_find(*open_children, b);
        if oc continue;
        node := b;
        while true {
            st.back_trace.count -= 1;   // ExitScope
            fp, parent := table_find(*parent_of, node);
            if !fp break;
            pc := table_find_pointer(*open_children, parent);
            pc.* -= 1;
            if pc.* != 0 break;
            node = parent;
        }
    }
}

// TargetInstrInfo::isReMaterializable + X86InstrInfo::isReMaterializableImpl (SSE2 subset; replace by the shared
// tii_is_rematerializable once ra_tii_queries.jai is on main)
ms_is_rematerializable :: (i: Mi) -> bool {
    o := mi_opc(i);
    if o == X86.IMPLICIT_DEF && mi_num_operands(i) == 1 return true;
    if !mcid_has(o, MCID.Rematerializable) return false;
    if o == {
        case X86.IMPLICIT_DEF; // generic
        case X86.LOAD_STACK_GUARD; #through; case X86.LD_Fp032; #through; case X86.LD_Fp064; #through;
        case X86.LD_Fp080; #through; case X86.LD_Fp132; #through; case X86.LD_Fp164; #through; case X86.LD_Fp180; #through;
        case X86.FsFLD0SD; #through; case X86.FsFLD0SS; #through; case X86.FsFLD0SH; #through; case X86.FsFLD0F128; #through;
        case X86.MMX_SET0; #through; case X86.MOV32ImmSExti8; #through; case X86.MOV32r0; #through; case X86.MOV32r1; #through;
        case X86.MOV32r_1; #through; case X86.MOV32ri64; #through; case X86.MOV64ImmSExti8; #through; case X86.V_SET0; #through;
        case X86.V_SETALLONES; #through; case X86.MOV16ri; #through; case X86.MOV32ri; #through; case X86.MOV64ri; #through;
        case X86.MOV64ri32; #through; case X86.MOV8ri;
            return true;
        case X86.MOV8rm; #through; case X86.MOV8rm_NOREX; #through; case X86.MOV16rm; #through; case X86.MOV32rm; #through;
        case X86.MOV64rm; #through; case X86.MOVSSrm; #through; case X86.MOVSSrm_alt; #through; case X86.MOVSDrm; #through;
        case X86.MOVSDrm_alt; #through; case X86.MOVAPSrm; #through; case X86.MOVUPSrm; #through; case X86.MOVAPDrm; #through;
        case X86.MOVUPDrm; #through; case X86.MOVDQArm; #through; case X86.MOVDQUrm; #through; case X86.MMX_MOVD64rm; #through;
        case X86.MMX_MOVQ64rm;
            base := mi_op(i, 1); scale := mi_op(i, 2); index := mi_op(i, 3);
            if base.kind == .REGISTER && scale.kind == .IMMEDIATE && index.kind == .REGISTER && index.reg == 0 &&
               mi_is_dereferenceable_invariant_load(i) {
                if base.reg == 0 || base.reg == X86.RIP return true;
            }
        case X86.LEA32r; #through; case X86.LEA64r;
            base := mi_op(i, 1); scale := mi_op(i, 2); index := mi_op(i, 3); disp := mi_op(i, 4);
            if scale.kind == .IMMEDIATE && index.kind == .REGISTER && index.reg == 0 && disp.kind != .REGISTER {
                if base.kind != .REGISTER return true;
                if base.reg == 0 return true;
            }
    }
    return ms_generic_is_rematerializable_impl(i);
}

// TargetInstrInfo::isReMaterializableImpl
ms_generic_is_rematerializable_impl :: (i: Mi) -> bool {
    if !mi_num_operands(i) || mi_op(i, 0).kind != .REGISTER return false;
    def := mi_op(i, 0).reg;
    if mreg_is_virtual(def) && mi_op(i, 0).sub_reg {
        for k: 0..mi_num_operands(i)-1 { op := mi_op(i, k); if op.kind == .REGISTER && op.reg == def && mo_reads_reg(op) return false; }
    }
    // isLoadFromStackSlot of an immutable fixed object
    o := mi_opc(i);
    if mi_may_load(i) && mcid_num_defs(o) == 1 && mi_num_operands(i) >= 6 && mi_op(i, 1).kind == .FRAME_INDEX &&
       mi_op(i, 2).kind == .IMMEDIATE && mi_op(i, 2).imm == 1 && mi_op(i, 3).kind == .REGISTER && mi_op(i, 3).reg == 0 &&
       mi_op(i, 4).kind == .IMMEDIATE && mi_op(i, 4).imm == 0 && ms_is_frame_load_opcode(o) &&
       mfi_is_immutable_object_index(mi_op(i, 1).index) return true;
    if mi_is_not_duplicable(i) || mi_may_store(i) || mi_may_raise_fp_exception(i) || mi_has_unmodeled_side_effects(i) return false;
    if mi_is_inline_asm(i) return false;
    if mi_may_load(i) && !mi_is_dereferenceable_invariant_load(i) return false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || op.reg == 0 continue;
        if mreg_is_physical(op.reg) {
            if !(op.flags & MO_DEF) { if !mri_is_constant_phys_reg(op.reg) return false; }
            else return false;
            continue;
        }
        if (op.flags & MO_DEF) && op.reg != def return false;
    }
    return true;
}

// X86 isFrameLoadOpcode (the opcodes isLoadFromStackSlot accepts)
ms_is_frame_load_opcode :: (o: u32) -> bool {
    return o == X86.MOV8rm || o == X86.MOV16rm || o == X86.MOV32rm || o == X86.MOV64rm || o == X86.LD_Fp32m ||
           o == X86.MOVSSrm || o == X86.MOVSSrm_alt || o == X86.MOVSDrm || o == X86.MOVSDrm_alt || o == X86.LD_Fp64m ||
           o == X86.MOVAPSrm || o == X86.MOVUPSrm || o == X86.MOVAPDrm || o == X86.MOVUPDrm || o == X86.MOVDQArm ||
           o == X86.MOVDQUrm || o == X86.LD_Fp80m || o == X86.MMX_MOVD64rm || o == X86.MMX_MOVQ64rm;
}

// MachineDomTreeUpdater::splitCriticalEdge + the MachineLoopInfo update of SplitCriticalEdge: recompute both
// (Loop_Ids change: callers look loops up again by header)
ms_licm_after_split :: () {
    mca_scope_begin(); mdt_compute(); mloop_compute(); mca_scope_end();
}

// ExtractHoistableLoad: unfold a loop-invariant load out of MI and hoist the load
ms_licm_extract_hoistable_load :: (st: *Ms_Licm, i: Mi, l: Loop_Id) -> Mi {
    if mcid_has(mi_opc(i), MCID.FoldableAsLoad) return MI_NONE;
    if !mi_is_dereferenceable_invariant_load(i) return MI_NONE;
    new_opc, load_idx := ms_get_opcode_after_memory_unfold_load(mi_opc(i));
    if new_opc == 0 return MI_NONE;
    rc := mcid_op_reg_class(new_opc, cast(u32) load_idx, 1);
    r := mri_create_vreg(cast(u32) rc);
    ok, load, data := ms_unfold_memory_operand_load(i, r);
    if !ok ra_fatal("unfoldMemoryOperand failed when getOpcodeAfterMemoryUnfold succeeded");
    b := mfn.instrs[i].parent;
    mbb_insert(b, i, load);
    mbb_insert(b, i, data);
    if !ms_licm_is_loop_invariant_inst(st, load, l) || !ms_licm_is_profitable_to_hoist(st, load, l) {
        mi_erase(load);
        mi_erase(data);
        return MI_NONE;
    }
    ms_licm_update_reg_pressure(st, data);
    mi_erase(i);
    return load;
}
