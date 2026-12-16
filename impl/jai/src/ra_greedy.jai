// RAGreedy: port of llvm/lib/CodeGen/RegAllocGreedy.cpp (+ RegAllocBase.cpp, the default eviction advisor of
// RegAllocEvictionAdvisor.cpp and DefaultPriorityAdvisor of RegAllocPriorityAdvisor.cpp).
// State is the global `ga` (one function at a time). Live intervals are named by vreg. Splitting is in
// ra_greedy_split.jai, the spiller in ra_inline_spiller.jai.
// Not ported (X86 without APX never uses them): register costs (all 0 => CSR first-time cost 0,
// tryAssignCSRFirstTime and the cost-limited tryEvict never run), RegClassPriorityTrumpsGlobalness,
// ReverseLocalAssignment, the ML advisors, LiveDebugVariables (no DBG_VALUEs at the machine level here),
// optimization remarks / stats.

Live_Range_Stage :: enum u8 { NEW; ASSIGN; SPLIT; SPLIT2; SPILL; DONE; }

Greedy_Extra_Info :: struct { stage: Live_Range_Stage; cascade: u32; }

RA_EVICT_INTERFERENCE_CUTOFF :: 10;
RA_LCR_MAX_DEPTH :: 5;
RA_LCR_MAX_INTERFERENCE :: 8;
RA_HYSTERESIS :: cast(float32) (2007.0 / 2048.0);

CO_NONE :: 0; CO_DEPTH :: 1; CO_INTERF :: 2;

Greedy_State :: struct {
    info: [..] Greedy_Extra_Info;      // ExtraRegInfo by vreg index
    next_cascade: u32 = 1;
    queue: [..] u64;                   // max-heap of (priority << 32) | ~vreg
    broken_hints: [..] Mreg;           // SetOfBrokenHints (SmallSetVector: insertion order)
    dead_remats: [..] Mi;              // DeadRemats (SmallPtrSet; erased in postOptimization)
    cutoff_info: u8;
    failed: bool;
}
ga: Greedy_State;

// ---------------------------------------------------------------- ExtraRegInfo

ga_grow :: () {
    n := mri_num_vregs();
    if ga.info.count < n {
        old := ga.info.count;
        array_resize(*ga.info, n);
        for i: old..n-1 ga.info[i] = .{};
    }
}
ga_info :: inline (r: Mreg) -> *Greedy_Extra_Info { ga_grow(); return *ga.info[mreg_virt_index(r)]; }
ga_get_stage :: (r: Mreg) -> Live_Range_Stage { return ga_info(r).stage; }
ga_set_stage :: (r: Mreg, s: Live_Range_Stage) { ga_info(r).stage = s; }
ga_get_or_init_stage :: (r: Mreg) -> Live_Range_Stage { return ga_get_stage(r); }
ga_get_cascade :: (r: Mreg) -> u32 { return ga_info(r).cascade; }
ga_set_cascade :: (r: Mreg, c: u32) { ga_info(r).cascade = c; }
ga_get_or_assign_new_cascade :: (r: Mreg) -> u32 {
    c := ga_get_cascade(r);
    if !c { c = ga.next_cascade; ga.next_cascade += 1; ga_set_cascade(r, c); }
    return c;
}
ga_get_cascade_or_current_next :: (r: Mreg) -> u32 {
    c := ga_get_cascade(r);
    if !c c = ga.next_cascade;
    return c;
}
// setStage(Begin, End, NewStage): only RS_New ranges change
ga_set_stage_range :: (regs: [] Mreg, s: Live_Range_Stage) {
    for regs { i := ga_info(it); if i.stage == .NEW i.stage = s; }
}
// ExtraRegInfo::LRE_DidCloneVirtReg
ga_extra_did_clone :: (new_reg: Mreg, old: Mreg) {
    if mreg_virt_index(old) >= cast(u32) ga.info.count return;
    ga.info[mreg_virt_index(old)].stage = .ASSIGN;
    ga_grow();
    ga.info[mreg_virt_index(new_reg)] = ga.info[mreg_virt_index(old)];
}

// ---------------------------------------------------------------- LiveRangeEdit delegate (RAGreedy's)

ga_lre_can_erase_virt_reg :: (r: Mreg) -> bool {
    if vrm_has_phys(r) {
        lrm_unassign(r);
        ga_about_to_remove_interval(r);
        return true;
    }
    lr_clear(lis_get_interval(r));
    return false;
}

ga_lre_will_shrink_virt_reg :: (r: Mreg) {
    if !vrm_has_phys(r) return;
    lrm_unassign(r);
    ga_enqueue_base(r);
}

ga_lre_did_clone_virt_reg :: (new_reg: Mreg, old: Mreg) { ga_extra_did_clone(new_reg, old); }

// ---------------------------------------------------------------- queue

heap_push :: (h: *[..] u64, v: u64) {
    array_add(h, v);
    i := h.count - 1;
    while i > 0 {
        p := (i - 1) / 2;
        if h.*[p] >= h.*[i] break;
        h.*[p], h.*[i] = h.*[i], h.*[p];
        i = p;
    }
}
heap_pop :: (h: *[..] u64) -> u64 {
    top := h.*[0];
    last := h.*[h.count - 1];
    h.count -= 1;
    if h.count {
        h.*[0] = last;
        i := 0;
        while true {
            l := 2 * i + 1; r := l + 1; m := i;
            if l < h.count && h.*[l] > h.*[m] m = l;
            if r < h.count && h.*[r] > h.*[m] m = r;
            if m == i break;
            h.*[m], h.*[i] = h.*[i], h.*[m];
            i = m;
        }
    }
    return top;
}

// RegAllocBase::enqueue -> enqueueImpl
ga_enqueue_base :: (r: Mreg) { ga_enqueue(*ga.queue, r); }

ga_enqueue :: (q: *[..] u64, r: Mreg) {
    stage := ga_get_or_init_stage(r);
    if stage == .NEW { stage = .ASSIGN; ga_set_stage(r, stage); }
    prio := ga_get_priority(r);
    if ga_debug print("enqueue %% prio=%\n", "%", mreg_virt_index(r), formatInt(prio, base=16));
    heap_push(q, ((cast(u64) prio) << 32) | cast(u64) (~r));
}

ga_dequeue :: (q: *[..] u64) -> Mreg {
    if !q.count return 0;
    v := heap_pop(q);
    return ~cast(u32) (v & 0xFFFF_FFFF);
}

// DefaultPriorityAdvisor::getPriority
ga_get_priority :: (r: Mreg) -> u32 {
    li := lis_get_interval(r);
    size := cast(u32) li_get_size(li);
    prio: u32;
    stage := ga_get_stage(r);
    if stage == .SPLIT {
        prio = size;
    } else {
        rc := mri_reg_class(r);
        force_global := (size / SI_INSTR_DIST) > 2 * rci_get_num_allocatable_regs(rc);
        global_bit: u32 = 0;
        if stage == .ASSIGN && !force_global && li.segments.count && lis_interval_is_in_one_mbb(li) != MI_NONE {
            prio = cast(u32) si_get_approx_instr_distance(li.segments[0].start, sl_get_last_index());
        } else {
            prio = size;
            global_bit = 1;
        }
        prio = min(prio, cast(u32) 0xFF_FFFF);
        alloc_priority: u32 = 0;   // X86 register classes have AllocationPriority 0
        prio |= (global_bit << 29) | (alloc_priority << 24);
        prio |= cast(u32) 1 << 31;
        if vrm_has_known_preference(r) prio |= cast(u32) 1 << 30;
    }
    return prio;
}

// ---------------------------------------------------------------- assignment

// tryAssign
ga_try_assign :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg, fixed: *[..] Mreg) -> Mreg {
    phys: Mreg = 0;
    for ao_items(order) {
        if lrm_check_interference(r, it.reg) == .FREE {
            if it.is_hint return it.reg;
            phys = it.reg;
            break;
        }
    }
    if !phys return 0;
    hint := mri_get_simple_hint(r);
    if hint && ao_is_hint(order, hint) {
        if ga_can_evict_hint_interference(r, hint, fixed) {
            ga_evict_interference(r, hint, new_vregs);
            return hint;
        }
        if ga_try_split_around_hint_reg(hint, r, new_vregs, order) return 0;
        ga_add_broken_hint(r);
    }
    // RegCosts[PhysReg] is 0 for every X86 register (no APX): no cheaper alternative to look for
    return phys;
}

ga_add_broken_hint :: (r: Mreg) {
    for ga.broken_hints if it == r return;
    array_add(*ga.broken_hints, r);
}
ga_about_to_remove_interval :: (r: Mreg) {
    for ga.broken_hints if it == r { array_ordered_remove_by_index(*ga.broken_hints, it_index); return; }
}

// ---------------------------------------------------------------- eviction (DefaultEvictionAdvisor)

Eviction_Cost :: struct { broken_hints: u32; max_weight: float32; }
ec_is_max :: (c: Eviction_Cost) -> bool { return c.broken_hints == 0xFFFF_FFFF; }
ec_lt :: (a: Eviction_Cost, b: Eviction_Cost) -> bool {
    if a.broken_hints != b.broken_hints return a.broken_hints < b.broken_hints;
    return a.max_weight < b.max_weight;
}

vreg_is_spillable :: (r: Mreg) -> bool { return lis_get_interval(r).weight != HUGE_VALF; }
vreg_weight :: (r: Mreg) -> float32 { return lis_get_interval(r).weight; }

ga_is_urgent_eviction :: (a: Mreg, intf: Mreg) -> bool {
    return !vreg_is_spillable(a) &&
        (vreg_is_spillable(intf) || rci_get_num_allocatable_regs(mri_reg_class(a)) < rci_get_num_allocatable_regs(mri_reg_class(intf)));
}

ga_should_evict :: (a: Mreg, is_hint: bool, b: Mreg, breaks_hint: bool) -> bool {
    can_split := ga_get_stage(b) < .SPILL;
    if can_split && is_hint && !breaks_hint return true;
    if vreg_weight(a) > vreg_weight(b) return true;
    return false;
}

ga_can_reassign :: (r: Mreg, from: Mreg) -> bool {
    order := allocation_order_create(r);
    li := lis_get_interval(r);
    for ao_items(*order) {
        if it.reg == from continue;
        any := false;
        for u: x86_reg_regunits(it.reg) {
            q: Liu_Query;
            liu_query_reset(*q, lrm.user_tag, li, u);
            hit := liu_query_check_interference(*q);
            array_free(q.interfering);
            if hit { any = true; break; }
        }
        if !any return true;
    }
    return false;
}

ga_can_evict_hint_interference :: (r: Mreg, phys: Mreg, fixed: *[..] Mreg) -> bool {
    max_cost: Eviction_Cost;
    max_cost.broken_hints = cast(u32) x86_rc_copy_cost(mri_reg_class(r));
    return ga_can_evict_interference_based_on_cost(r, phys, true, *max_cost, fixed);
}

contains_reg :: (list: [] Mreg, r: Mreg) -> bool { for list if it == r return true; return false; }

ga_can_evict_interference_based_on_cost :: (r: Mreg, phys: Mreg, is_hint: bool, max_cost: *Eviction_Cost, fixed: *[..] Mreg) -> bool {
    if lrm_check_interference(r, phys) > .VIRT_REG return false;
    li := lis_get_interval(r);
    is_local := !li.segments.count || lis_interval_is_in_one_mbb(li) != MI_NONE;
    cascade := ga_get_cascade_or_current_next(r);
    cost: Eviction_Cost;
    for u: x86_reg_regunits(phys) {
        q := lrm_query(li, u);
        intfs := liu_query_interfering_vregs(q, RA_EVICT_INTERFERENCE_CUTOFF);
        if intfs.count >= RA_EVICT_INTERFERENCE_CUTOFF return false;
        i := intfs.count - 1;
        while i >= 0 {
            intf := intfs[i];
            i -= 1;
            if contains_reg(fixed.*, intf) return false;
            if ga_get_stage(intf) == .DONE return false;
            urgent := ga_is_urgent_eviction(r, intf);
            intf_cascade := ga_get_cascade(intf);
            if cascade == intf_cascade return false;
            if cascade < intf_cascade {
                if !urgent return false;
                cost.broken_hints += 10 * cast(u32) x86_rc_copy_cost(mri_reg_class(intf));
            }
            breaks_hint := vrm_has_preferred_phys(intf);
            if breaks_hint cost.broken_hints += cast(u32) x86_rc_copy_cost(mri_reg_class(intf));
            cost.max_weight = max(cost.max_weight, vreg_weight(intf));
            if !ec_lt(cost, max_cost.*) return false;
            if urgent continue;
            if !ga_should_evict(r, is_hint, intf, breaks_hint) return false;
            if !ec_is_max(max_cost.*) && is_local && lis_interval_is_in_one_mbb(lis_get_interval(intf)) != MI_NONE &&
               !ga_can_reassign(intf, phys)
                return false;
        }
    }
    max_cost.* = cost;
    return true;
}

// tryFindEvictionCandidate (CostPerUseLimit = ~0: every limit check passes on X86)
ga_try_find_eviction_candidate :: (r: Mreg, order: *Allocation_Order, fixed: *[..] Mreg) -> Mreg {
    best_cost: Eviction_Cost;
    best_cost.broken_hints = 0xFFFF_FFFF;
    best: Mreg = 0;
    for ao_items(order) {
        if !ga_can_evict_interference_based_on_cost(r, it.reg, false, *best_cost, fixed) continue;
        best = it.reg;
        if it.is_hint break;
    }
    return best;
}

ga_evict_interference :: (r: Mreg, phys: Mreg, new_vregs: *[..] Mreg) {
    cascade := ga_get_or_assign_new_cascade(r);
    li := lis_get_interval(r);
    intfs: [..] Mreg; intfs.allocator = temp;
    for u: x86_reg_regunits(phys) {
        q := lrm_query(li, u);
        for liu_query_interfering_vregs(q) array_add(*intfs, it);
    }
    for intf: intfs {
        if !vrm_has_phys(intf) continue;
        lrm_unassign(intf);
        ga_set_cascade(intf, cascade);
        array_add(new_vregs, intf);
    }
}

ga_try_evict :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg, fixed: *[..] Mreg) -> Mreg {
    best := ga_try_find_eviction_candidate(r, order, fixed);
    if best ga_evict_interference(r, best, new_vregs);
    return best;
}

// ---------------------------------------------------------------- last chance recoloring

ga_has_tied_def :: (r: Mreg) -> bool {
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) break;
        if op.tied_to return true;
        o = op.reg_next;
    }
    return false;
}

ga_may_recolor_all_interferences :: (phys: Mreg, r: Mreg, cands: *[..] Mreg, fixed: *[..] Mreg) -> bool {
    cur_rc := mri_reg_class(r);
    li := lis_get_interval(r);
    for u: x86_reg_regunits(phys) {
        q := lrm_query(li, u);
        if liu_query_interfering_vregs(q, RA_LCR_MAX_INTERFERENCE).count >= RA_LCR_MAX_INTERFERENCE {
            ga.cutoff_info |= CO_INTERF;
            return false;
        }
        intfs := liu_query_interfering_vregs(q);
        i := intfs.count - 1;
        while i >= 0 {
            intf := intfs[i];
            i -= 1;
            assigned := vrm_get_phys(intf);
            partially := phys != assigned && x86_regs_overlap(phys, assigned);
            if ((ga_get_stage(intf) == .DONE && mri_reg_class(intf) == cur_rc && !partially) &&
                !(ga_has_tied_def(r) && !ga_has_tied_def(intf))) || contains_reg(fixed.*, intf)
                return false;
            if !contains_reg(cands.*, intf) array_add(cands, intf);
        }
    }
    return true;
}

Recolor_Entry :: struct { reg: Mreg; phys: Mreg; }

ga_try_last_chance_recoloring :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg, fixed: *[..] Mreg,
                                  stack: *[..] Recolor_Entry, depth: u32) -> Mreg {
    entry_size := stack.count;
    if depth >= RA_LCR_MAX_DEPTH { ga.cutoff_info |= CO_DEPTH; return 0xFFFF_FFFF; }
    cands: [..] Mreg; cands.allocator = temp;
    array_add(fixed, r);
    current_new: [..] Mreg; current_new.allocator = temp;
    for item: ao_items(order) {
        phys := item.reg;
        cands.count = 0;
        current_new.count = 0;
        if lrm_check_interference(r, phys) > .VIRT_REG continue;
        if !ga_may_recolor_all_interferences(phys, r, *cands, fixed) continue;
        rqueue: [..] u64; rqueue.allocator = temp;
        for c: cands {
            ga_enqueue(*rqueue, c);
            array_add(stack, .{c, vrm_get_phys(c)});
            lrm_unassign(c);
        }
        lrm_assign(r, phys);
        save_fixed: [..] Mreg; save_fixed.allocator = temp;
        array_copy(*save_fixed, fixed.*);
        if ga_try_recoloring_candidates(*rqueue, *current_new, fixed, stack, depth) {
            for current_new array_add(new_vregs, it);
            if vrm_has_phys(r) { lrm_unassign(r); return phys; }
            for fixed.* if it == r { array_unordered_remove_by_index(fixed, it_index); break; }
            return 0;
        }
        fixed.count = 0;
        for save_fixed array_add(fixed, it);
        lrm_unassign(r);
        for nr: current_new {
            if contains_reg(cands, nr) continue;
            array_add(new_vregs, nr);
        }
        i := stack.count - 1;
        while i >= entry_size {
            if vrm_has_phys(stack.*[i].reg) lrm_unassign(stack.*[i].reg);
            i -= 1;
        }
        for i: entry_size..stack.count-1 {
            e := stack.*[i];
            if lis_get_interval(e.reg).segments.count && ra_vreg_has_nodbg_refs(e.reg) lrm_assign(e.reg, e.phys);
        }
        stack.count = entry_size;
    }
    return 0xFFFF_FFFF;
}

ga_try_recoloring_candidates :: (rqueue: *[..] u64, new_vregs: *[..] Mreg, fixed: *[..] Mreg, stack: *[..] Recolor_Entry, depth: u32) -> bool {
    while rqueue.count {
        r := ga_dequeue(rqueue);
        phys := ga_select_or_split_impl(r, new_vregs, fixed, stack, depth + 1);
        empty := lis_get_interval(r).segments.count == 0;
        if phys == 0xFFFF_FFFF || (!phys && !empty) return false;
        if !phys continue;
        lrm_assign(r, phys);
        array_add(fixed, r);
    }
    return true;
}

// ---------------------------------------------------------------- selectOrSplit

ga_select_or_split :: (r: Mreg, new_vregs: *[..] Mreg) -> Mreg {
    ga.cutoff_info = CO_NONE;
    fixed: [..] Mreg; fixed.allocator = temp;
    stack: [..] Recolor_Entry; stack.allocator = temp;
    return ga_select_or_split_impl(r, new_vregs, *fixed, *stack, 0);
}

ga_select_or_split_impl :: (r: Mreg, new_vregs: *[..] Mreg, fixed: *[..] Mreg, stack: *[..] Recolor_Entry, depth: u32) -> Mreg {
    order := allocation_order_create(r);
    phys := ga_try_assign(r, *order, new_vregs, fixed);
    if phys return phys;   // CSRCost is 0 on X86
    if new_vregs.count return 0;

    stage := ga_get_stage(r);
    if stage != .SPLIT {
        p := ga_try_evict(r, *order, new_vregs, fixed);
        if p {
            hint := mri_get_simple_hint(r);
            if hint && hint != p ga_add_broken_hint(r);
            return p;
        }
    }

    if stage < .SPLIT {
        ga_set_stage(r, .SPLIT);
        array_add(new_vregs, r);
        return 0;
    }

    li := lis_get_interval(r);
    if stage < .SPILL && li.segments.count {
        before := new_vregs.count;
        p := ga_try_split(r, *order, new_vregs, fixed);
        if p || new_vregs.count - before return p;
    }

    if stage >= .DONE || !vreg_is_spillable(r)
        return ga_try_last_chance_recoloring(r, *order, new_vregs, fixed, stack, depth);

    // Finally spill VirtReg itself.
    lre := lre_create(r, new_vregs, .GREEDY);
    inline_spiller_spill(*lre, *order);
    ga_set_stage_range(array_view(new_vregs.*, lre.first_new, new_vregs.count - lre.first_new), .DONE);
    // LLVM passes the whole NewVRegs: same thing, only RS_New ranges change
    ga_set_stage_range(new_vregs.*, .DONE);
    return 0;
}

// ---------------------------------------------------------------- hint recoloring

Hint_Info :: struct { freq: u64; reg: Mreg; phys: Mreg; }

ga_collect_hint_info :: (reg: Mreg, out: *[..] Hint_Info) {
    rc := mri_reg_class(reg);
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        op := mfn.operands[o];
        nxt := op.reg_next;
        defer o = nxt;
        if op.flags & MO_DEBUG continue;
        instr := op.parent;
        if mfn.instrs[instr].opcode != X86.COPY || (op.flags & MO_IMPLICIT) continue;
        other_k := ifx op.flags & MO_DEF then 1 else 0;
        other := mfn.operands[mfn.instrs[instr].ops_start + cast(u32) other_k];
        other_reg := other.reg;
        if other_reg == reg continue;
        other_sub := cast(u32) other.sub_reg;
        sub := cast(u32) op.sub_reg;
        other_phys: Mreg;
        if mreg_is_physical(other_reg) {
            if other_sub other_phys = x86_get_matching_super_reg(other_reg, other_sub, rc);
            else if sub other_phys = x86_get_matching_super_reg(other_reg, sub, rc);
            else other_phys = other_reg;
        } else {
            other_phys = vrm_get_phys(other_reg);
            if sub && other_sub && sub != other_sub continue;
        }
        if other_phys array_add(out, .{mbfi_get_block_freq(mfn.instrs[instr].parent), other_reg, other_phys});
    }
}

ga_get_broken_hint_freq :: (list: [] Hint_Info, phys: Mreg) -> u64 {
    cost: u64 = 0;
    for list if it.phys != phys cost += it.freq;
    return cost;
}

ga_try_hint_recoloring :: (vreg: Mreg) {
    info: [..] Hint_Info; info.allocator = temp;
    phys := vrm_get_phys(vreg);
    visited: [..] Mreg; visited.allocator = temp;
    array_add(*visited, vreg);
    cands: [..] Mreg; cands.allocator = temp;
    array_add(*cands, vreg);
    while cands.count {
        reg := pop(*cands);
        curr := vrm_get_phys(reg);
        if !curr continue;
        if curr != phys && (!x86_rc_contains(mri_reg_class(reg), phys) || lrm_check_interference(reg, phys) != .FREE)
            continue;
        info.count = 0;
        ga_collect_hint_info(reg, *info);
        if curr != phys {
            old_cost := ga_get_broken_hint_freq(info, curr);
            new_cost := ga_get_broken_hint_freq(info, phys);
            if old_cost < new_cost continue;
            lrm_unassign(reg);
            lrm_assign(reg, phys);
        }
        for hi: info {
            if mreg_is_virtual(hi.reg) && !contains_reg(visited, hi.reg) {
                array_add(*visited, hi.reg);
                array_add(*cands, hi.reg);
            }
        }
    }
}

ga_try_hints_recoloring :: () {
    for r: ga.broken_hints {
        if !vrm_has_phys(r) continue;
        ga_try_hint_recoloring(r);
    }
}

// ---------------------------------------------------------------- driver (RegAllocBase)

ra_vreg_has_nodbg_refs :: (r: Mreg) -> bool {
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        if !(mfn.operands[o].flags & MO_DEBUG) return true;
        o = mfn.operands[o].reg_next;
    }
    return false;
}

ga_allocate_phys_regs :: () {
    // seedLiveRegs
    for i: 0..mri_num_vregs()-1 {
        r := mreg_from_virt_index(cast(u32) i);
        if !ra_vreg_has_nodbg_refs(r) continue;
        ga_enqueue_base(r);
    }
    while ga.queue.count {
        r := ga_dequeue(*ga.queue);
        if !ra_vreg_has_nodbg_refs(r) {
            ga_about_to_remove_interval(r);
            lis_remove_interval(r);
            continue;
        }
        lrm_invalidate_virt_regs();
        split: [..] Mreg; split.allocator = temp;
        if ga_debug print("selectOrSplit %%:% w=% stage=%\n", "%", mreg_virt_index(r), lr_print(lis_get_interval(r)), lis_get_interval(r).weight, ga_get_stage(r));
        avail := ga_select_or_split(r, *split);
        if ga_debug print("  -> % new=%\n", avail, split);
        if avail == 0xFFFF_FFFF {
            fatal("register allocation failed: ran out of registers during register allocation (vreg %)", mreg_virt_index(r));
        } else if avail {
            lrm_assign(r, avail);
        }
        for s: split {
            if !ra_vreg_has_nodbg_refs(s) {
                ga_about_to_remove_interval(s);
                lis_remove_interval(s);
                continue;
            }
            ga_enqueue_base(s);
        }
    }
}

ga_has_virt_reg_alloc :: () -> bool {
    for i: 0..mri_num_vregs()-1 if ra_vreg_has_nodbg_refs(mreg_from_virt_index(cast(u32) i)) return true;
    return false;
}

// RAGreedy::run (+ the analyses it creates: VirtRegMap, LiveRegMatrix, LiveStacks)
ra_greedy_run :: () {
    vrm_init();
    lrm_init();
    lss_init();
    rci_run_on_machine_function();
    mfn.reserved_regs_frozen = true;
    ga.info.count = 0;
    ga.next_cascade = 1;
    ga.queue.count = 0;
    ga.broken_hints.count = 0;
    ga.dead_remats.count = 0;
    if !ga_has_virt_reg_alloc() return;
    sl_pack_indexes();
    spill_weights_calculate_all();
    inline_spiller_init();
    split_init();
    ga_allocate_phys_regs();
    ga_try_hints_recoloring();
    // postOptimization
    inline_spiller_post_optimization();
    for ga.dead_remats {
        lis_remove_machine_instr_from_maps(it);
        mi_erase(it);
    }
    ga.dead_remats.count = 0;
}

// -jai-run-pass names of the greedy-side passes (ra_l5_driver.jai)
ra_greedy_driver_pass :: (p: string) -> bool {
    if p == {
        case "greedy";
            lis_analyze();
            mbfi_compute();   // + MachineDominatorTree, MachineLoopInfo
            ra_greedy_run();
            ra_greedy_did_run = true;
        case "greedy-debug"; ga_debug = true;
        case "virtregrewriter";
            ra_virt_reg_rewriter_run();
        case "stack-slot-coloring";
            ra_stack_slot_coloring_run();
        case; return false;
    }
    return true;
}
ra_greedy_did_run := false;
ga_debug := false;

