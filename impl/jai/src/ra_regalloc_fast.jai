// RegAllocFast: port of llvm/lib/CodeGen/RegAllocFast.cpp (RegAllocFastImpl, InstrPosIndexes) and of the
// RegisterClassInfo allocation order it uses (llvm/lib/CodeGen/RegisterClassInfo.cpp: the raw order without reserved
// registers, registers aliasing a callee-saved register moved to the end).
// Works on the current machine function `mf` through the ra_mir.jai accessors. No ShouldAllocateRegister filter
// (llc's default "all"), ClearVirtRegs = true. Bundles and inline asm are not supported (fail loudly).

RA_REG_FREE :: 0;
RA_REG_PREASSIGNED :: 1;
RA_REG_LIVEIN :: 2;

RA_SPILL_CLEAN :: 50;
RA_SPILL_DIRTY :: 100;
RA_SPILL_PREF_BONUS :: 20;
RA_SPILL_IMPOSSIBLE :: 0xffff_ffff;

Ra_Live_Reg :: struct {
    last_use: Mi = MI_NONE;
    virt_reg: Mreg;
    phys_reg: u32;
    live_out: bool;
    reloaded: bool;
    error: bool;
}

// InstrPosIndexes
Ra_Pos_Indexes :: struct {
    initialized: bool;
    cur_mbb: Mbb;
    index: Table(Mi, u64);
}
RA_INSTR_DIST :: 1024;

Ra_Fast :: struct {
    mbb: Mbb;
    stack_slot_for_vreg: [..] s32;           // by vreg index, -1 = none
    live: [..] Ra_Live_Reg;                  // SparseSet<LiveReg> dense part (insertion order)
    live_sparse: [..] u32;                   // vreg index -> position in `live` (validated like SparseSet)
    may_live_across_blocks: [..] bool;
    reg_unit_states: [..] u32;               // regFree / regPreAssigned / regLiveIn / a virtual register
    coalesced: [..] Mi;
    instr_gen: u32;
    used_in_instr: [..] u32;
    def_operand_indexes: [..] u32;
    reg_masks: [..] Mo;                      // REGISTER_MASK operands of the current instruction
    pos: Ra_Pos_Indexes;
    alloc_order: [..] [] u16;                // RegisterClassInfo::getOrder by register class id
    reserved: [..] bool;                     // MRI->isReserved by physical register
    failed: bool;
}

// ---------------------------------------------------------------- RegisterClassInfo
// RegisterClassInfo::compute: raw allocation order minus reserved registers, registers aliasing a CSR last.
// Like RegisterClassInfo::runOnMachineFunction, the orders are only recomputed when the reserved registers changed
// since the last function (the CSR list is fixed here); the cached orders live on the heap (ra.alloc_order is a
// view of them, not freed per function).
ra_alloc_order_cache: struct { valid: bool; reserved: [..] bool; order: [..] [] u16; };
ra_compute_alloc_order :: (ra: *Ra_Fast) {
    c := *ra_alloc_order_cache;
    if c.valid && c.reserved.count == ra.reserved.count && memcmp(c.reserved.data, ra.reserved.data, ra.reserved.count) == 0 {
        ra.alloc_order = c.order;
        return;
    }
    for c.order array_free(it);
    array_reset(*c.order);
    array_reset(*c.reserved);
    ra_compute_alloc_order_uncached(ra);
    for * ra.alloc_order it.* = array_copy(it.*);   // temp -> heap
    c.order = ra.alloc_order;
    array_copy(*c.reserved, ra.reserved);
    c.valid = true;
}
ra_compute_alloc_order_uncached :: (ra: *Ra_Fast) {
    csr_alias: [..] bool; csr_alias.allocator = temp;
    array_resize(*csr_alias, X86.NUM_TARGET_REGS);
    for r: ra_callee_saved_regs() for a: x86_reg_aliases(r) csr_alias[a] = true;
    array_resize(*ra.alloc_order, X86.NUM_REG_CLASSES);
    for rc: 0..X86.NUM_REG_CLASSES-1 {
        raw := x86_rc_raw_allocation_order(xx rc, true);
        order: [..] u16; order.allocator = temp;
        tail: [..] u16; tail.allocator = temp;
        for raw {
            if ra.reserved[it] continue;
            if csr_alias[it] array_add(*tail, it); else array_add(*order, it);
        }
        for tail array_add(*order, it);
        ra.alloc_order[rc] = order;
    }
}

// ---------------------------------------------------------------- InstrPosIndexes
ra_pos_init :: (p: *Ra_Pos_Indexes, mbb: Mbb) {
    p.cur_mbb = mbb;
    table_reset(*p.index);
    last: u64 = 0;
    mi := ra_mbb_first(mbb);
    while mi != MI_NONE { last += RA_INSTR_DIST; table_set(*p.index, mi, last); mi = ra_mi_next(mi); }
}

// returns true if the indexes were recomputed
ra_pos_get_index :: (p: *Ra_Pos_Indexes, mi: Mi, out: *u64) -> bool {
    if !p.initialized {
        ra_pos_init(p, ra_mi_parent(mi));
        p.initialized = true;
        out.* = table_find_pointer(*p.index, mi).*;
        return true;
    }
    found := table_find_pointer(*p.index, mi);
    if found { out.* = found.*; return false; }
    distance: u64 = 1;
    start := mi;
    end := ra_mi_next(mi);
    while ra_mi_prev(start) != MI_NONE && !table_contains(*p.index, ra_mi_prev(start)) { start = ra_mi_prev(start); distance += 1; }
    while end != MI_NONE && !table_contains(*p.index, end) { end = ra_mi_next(end); distance += 1; }
    last: u64 = 0;
    if ra_mi_prev(start) != MI_NONE last = table_find_pointer(*p.index, ra_mi_prev(start)).*;
    step: u64;
    if end == MI_NONE step = RA_INSTR_DIST;
    else {
        end_index := table_find_pointer(*p.index, end).*;
        num_available := end_index - last - 1;
        step = (num_available + 1) / (distance + 1);
    }
    if step == 0 || (last == 0 && step == RA_INSTR_DIST) {
        ra_pos_init(p, p.cur_mbb);
        out.* = table_find_pointer(*p.index, mi).*;
        return true;
    }
    i := start;
    while i != end { last += step; table_set(*p.index, i, last); i = ra_mi_next(i); }
    out.* = table_find_pointer(*p.index, mi).*;
    return false;
}

ra_dominates :: (p: *Ra_Pos_Indexes, a: Mi, b: Mi) -> bool {
    ia, ib: u64;
    ra_pos_get_index(p, a, *ia);
    if ra_pos_get_index(p, b, *ib) ra_pos_get_index(p, a, *ia);
    return ia < ib;
}

// ---------------------------------------------------------------- register unit state
ra_set_phys_reg_state :: (ra: *Ra_Fast, reg: u32, state: u32) {
    for u: x86_reg_regunits(reg) ra.reg_unit_states[u] = state;
}
ra_is_phys_reg_free :: (ra: *Ra_Fast, reg: u32) -> bool {
    for u: x86_reg_regunits(reg) if ra.reg_unit_states[u] != RA_REG_FREE return false;
    return true;
}
ra_first_unit :: (reg: u32) -> u32 { return x86_reg_regunits(reg)[0]; }

ra_mark_reg_used_in_instr :: (ra: *Ra_Fast, reg: u32) {
    for u: x86_reg_regunits(reg) ra.used_in_instr[u] = ra.instr_gen | 1;
}
ra_is_clobbered_by_reg_masks :: (ra: *Ra_Fast, reg: u32) -> bool {
    for ra.reg_masks if ra_regmask_clobbers(it, reg) return true;
    return false;
}
ra_is_reg_used_in_instr :: (ra: *Ra_Fast, reg: u32, look_at_phys_reg_uses: bool) -> bool {
    if look_at_phys_reg_uses && ra_is_clobbered_by_reg_masks(ra, reg) return true;
    lim := ra.instr_gen | (cast(u32) ifx look_at_phys_reg_uses then 0 else 1);
    for u: x86_reg_regunits(reg) if ra.used_in_instr[u] >= lim return true;
    return false;
}
ra_mark_phys_reg_used_in_instr :: (ra: *Ra_Fast, reg: u32) {
    for u: x86_reg_regunits(reg) ra.used_in_instr[u] = ra.instr_gen;
}
ra_unmark_reg_used_in_instr :: (ra: *Ra_Fast, reg: u32) {
    for u: x86_reg_regunits(reg) ra.used_in_instr[u] = 0;
}

// ---------------------------------------------------------------- LiveVirtRegs (SparseSet)
ra_find_live :: (ra: *Ra_Fast, vreg: Mreg) -> s64 {
    idx := ra_vreg_index(vreg);
    p := ra.live_sparse[idx];
    if p < ra.live.count && ra.live[p].virt_reg == vreg return p;
    return -1;
}
ra_insert_live :: (ra: *Ra_Fast, vreg: Mreg) -> s64, bool {
    p := ra_find_live(ra, vreg);
    if p >= 0 return p, false;
    lr: Ra_Live_Reg; lr.virt_reg = vreg;
    ra.live_sparse[ra_vreg_index(vreg)] = xx ra.live.count;
    array_add(*ra.live, lr);
    return ra.live.count - 1, true;
}

// ---------------------------------------------------------------- spills and reloads
ra_get_stack_space_for :: (ra: *Ra_Fast, vreg: Mreg) -> s32 {
    ss := ra.stack_slot_for_vreg[ra_vreg_index(vreg)];
    if ss != -1 return ss;
    rc := ra_vreg_class(vreg);
    size := x86_rc_spill_size(rc);
    align := x86_rc_spill_align(rc);
    // getStackAlign() is 16 on x86-64; canRealignStack is true unless "no-realign-stack" or a fixed frame pointer
    // that cannot be used (not modelled: we always can realign)
    fi := ra_mfi_create_spill_stack_object(size, align);
    ra.stack_slot_for_vreg[ra_vreg_index(vreg)] = fi;
    return fi;
}

ra_may_live_out :: (ra: *Ra_Fast, vreg: Mreg) -> bool {
    vi := ra_vreg_index(vreg);
    if ra.may_live_across_blocks[vi] return ra_mbb_succ_count(ra.mbb) != 0;
    self_loop_def := MI_NONE;
    if ra_mbb_is_successor(ra.mbb, ra.mbb) {
        // def_instructions (walked in place: defs are at the front of the register's operand list)
        o := mri_reg_list_head(vreg);
        while o != MI_NONE {
            op := *mfn.operands[o];
            if !(op.flags & MO_DEF) break;
            o = op.reg_next;
            d := op.parent;
            if ra_mi_parent(d) != ra.mbb { ra.may_live_across_blocks[vi] = true; return true; }
            if self_loop_def == MI_NONE || ra_dominates(*ra.pos, d, self_loop_def) self_loop_def = d;
        }
        if self_loop_def == MI_NONE { ra.may_live_across_blocks[vi] = true; return true; }
    }
    LIMIT :: 8;
    c := 0;
    // use_nodbg_instructions, walked lazily like LLVM's iterator (consecutive operands of one instruction count once)
    o := mri_reg_list_head(vreg);
    prev := MI_NONE;
    while o != MI_NONE {
        op := *mfn.operands[o];
        o = op.reg_next;
        if (op.flags & MO_DEF) || (op.flags & MO_DEBUG) || op.parent == prev continue;
        u := op.parent;
        prev = u;
        c += 1;
        if ra_mi_parent(u) != ra.mbb || c >= LIMIT {
            ra.may_live_across_blocks[vi] = true;
            return ra_mbb_succ_count(ra.mbb) != 0;
        }
        if self_loop_def != MI_NONE {
            if self_loop_def == u || !ra_dominates(*ra.pos, self_loop_def, u) {
                ra.may_live_across_blocks[vi] = true;
                return true;
            }
        }
    }
    return false;
}

ra_may_live_in :: (ra: *Ra_Fast, vreg: Mreg) -> bool {
    vi := ra_vreg_index(vreg);
    if ra.may_live_across_blocks[vi] return ra_mbb_pred_count(ra.mbb) != 0;
    LIMIT :: 8;
    c := 0;
    // def_instructions, walked lazily like LLVM's iterator (a PHI-eliminated vreg can have thousands of defs)
    o := mri_reg_list_head(vreg);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) break;   // defs are at the front of the list
        c += 1;
        if ra_mi_parent(op.parent) != ra.mbb || c >= LIMIT {
            ra.may_live_across_blocks[vi] = true;
            return ra_mbb_pred_count(ra.mbb) != 0;
        }
        o = op.reg_next;
    }
    return false;
}

// `before` = MI_NONE means the end of the block
ra_spill :: (ra: *Ra_Fast, before: Mi, vreg: Mreg, assigned: u32, kill: bool, live_out: bool) {
    fi := ra_get_stack_space_for(ra, vreg);
    x86_store_reg_to_stack_slot(ra.mbb, before, assigned, kill, fi, ra_vreg_class(vreg));
    // debug values of spilled registers (LiveDbgValueMap) are not tracked: DBG_VALUEs are not supported yet
}

ra_reload :: (ra: *Ra_Fast, before: Mi, vreg: Mreg, phys: u32) {
    fi := ra_get_stack_space_for(ra, vreg);
    x86_load_reg_from_stack_slot(ra.mbb, before, phys, fi, ra_vreg_class(vreg));
}

// getMBBBeginInsertionPoint: X86 has no basic-block prologue instructions; labels are skipped
ra_reload_at_begin :: (ra: *Ra_Fast, mbb: Mbb) {
    if !ra.live.count return;
    for ra_mbb_live_ins(mbb) ra_set_phys_reg_state(ra, it, RA_REG_LIVEIN);
    insert_before := ra_mbb_first(mbb);
    while insert_before != MI_NONE && ra_mi_is_label(insert_before) insert_before = ra_mi_next(insert_before);
    for lr: ra.live {
        if lr.phys_reg == 0 || lr.error continue;
        if ra.reg_unit_states[ra_first_unit(lr.phys_reg)] == RA_REG_LIVEIN continue;
        ra_reload(ra, insert_before, lr.virt_reg, lr.phys_reg);
    }
    ra.live.count = 0;
}

ra_use_phys_reg :: (ra: *Ra_Fast, mi: Mi, reg: u32) -> bool {
    displaced := ra_displace_phys_reg(ra, mi, reg);
    ra_set_phys_reg_state(ra, reg, RA_REG_PREASSIGNED);
    ra_mark_reg_used_in_instr(ra, reg);
    return displaced;
}

ra_define_phys_reg :: (ra: *Ra_Fast, mi: Mi, reg: u32) -> bool {
    displaced := ra_displace_phys_reg(ra, mi, reg);
    ra_set_phys_reg_state(ra, reg, RA_REG_PREASSIGNED);
    return displaced;
}

ra_displace_phys_reg :: (ra: *Ra_Fast, mi: Mi, reg: u32) -> bool {
    displaced := false;
    for u: x86_reg_regunits(reg) {
        st := ra.reg_unit_states[u];
        if st == RA_REG_FREE continue;
        if st == RA_REG_PREASSIGNED {
            ra.reg_unit_states[u] = RA_REG_FREE;
            displaced = true;
            continue;
        }
        if st == RA_REG_LIVEIN continue;   // unreachable in LLVM (regLiveIn only set in reloadAtBegin)
        p := ra_find_live(ra, st);
        assert(p >= 0, "datastructures in sync");
        ra_reload(ra, ra_mi_next(mi), st, ra.live[p].phys_reg);
        ra_set_phys_reg_state(ra, ra.live[p].phys_reg, RA_REG_FREE);
        ra.live[p].phys_reg = 0;
        ra.live[p].reloaded = true;
        displaced = true;
    }
    return displaced;
}

ra_free_phys_reg :: (ra: *Ra_Fast, reg: u32) {
    st := ra.reg_unit_states[ra_first_unit(reg)];
    if st == RA_REG_FREE return;
    if st == RA_REG_PREASSIGNED { ra_set_phys_reg_state(ra, reg, RA_REG_FREE); return; }
    p := ra_find_live(ra, st);
    assert(p >= 0);
    ra_set_phys_reg_state(ra, ra.live[p].phys_reg, RA_REG_FREE);
    ra.live[p].phys_reg = 0;
}

ra_calc_spill_cost :: (ra: *Ra_Fast, reg: u32) -> u32 {
    for u: x86_reg_regunits(reg) {
        st := ra.reg_unit_states[u];
        if st == RA_REG_FREE continue;
        if st == RA_REG_PREASSIGNED return RA_SPILL_IMPOSSIBLE;
        if st == RA_REG_LIVEIN continue;
        sure := ra.stack_slot_for_vreg[ra_vreg_index(st)] != -1 || ra.live[ra_find_live(ra, st)].live_out;
        return ifx sure then cast(u32) RA_SPILL_CLEAN else RA_SPILL_DIRTY;
    }
    return 0;
}

ra_assign_virt_to_phys :: (ra: *Ra_Fast, p: s64, phys: u32) {
    ra.live[p].phys_reg = phys;
    ra_set_phys_reg_state(ra, phys, ra.live[p].virt_reg);
    // assignDanglingDebugValues: no DBG_VALUE support yet
}

ra_trace_copy_chain :: (reg_in: Mreg) -> Mreg {
    reg := reg_in;
    c := 0;
    while true {
        if !ra_is_virtual(reg) return reg;
        d := ra_vreg_unique_def(reg);
        if d == MI_NONE || !ra_mi_is_full_copy(d) return 0;
        reg = ra_mo_reg(ra_op(d, 1));
        c += 1;
        if c > 3 break;
    }
    return 0;
}

ra_trace_copies :: (vreg: Mreg) -> Mreg {
    c := 0;
    for d: ra_vreg_def_instrs(vreg, 3) {
        if ra_mi_is_full_copy(d) {
            r := ra_trace_copy_chain(ra_mo_reg(ra_op(d, 1)));
            if r != 0 return r;
        }
        c += 1;
        if c >= 3 break;
    }
    return 0;
}

ra_hint_ok :: (ra: *Ra_Fast, hint: Mreg, rc: u32, look: bool) -> bool {
    return hint != 0 && !ra_is_virtual(hint) && !ra.reserved[hint] && x86_rc_contains(rc, hint) &&
           !ra_is_reg_used_in_instr(ra, hint, look);
}

ra_alloc_virt_reg :: (ra: *Ra_Fast, mi: Mi, p: s64, hint0_in: Mreg, look: bool) {
    vreg := ra.live[p].virt_reg;
    rc := ra_vreg_class(vreg);
    hint0 := hint0_in;
    if ra_hint_ok(ra, hint0, rc, look) {
        if ra_is_phys_reg_free(ra, hint0) { ra_assign_virt_to_phys(ra, p, hint0); return; }
    } else hint0 = 0;
    hint1 := ra_trace_copies(vreg);
    if ra_hint_ok(ra, hint1, rc, look) {
        if ra_is_phys_reg_free(ra, hint1) { ra_assign_virt_to_phys(ra, p, hint1); return; }
    } else hint1 = 0;
    best: u32 = 0;
    best_cost: u32 = RA_SPILL_IMPOSSIBLE;
    for phys: ra.alloc_order[rc] {
        if ra_is_reg_used_in_instr(ra, phys, look) continue;
        cost := ra_calc_spill_cost(ra, phys);
        if cost == 0 { ra_assign_virt_to_phys(ra, p, phys); return; }
        if phys == hint0 || phys == hint1 cost -= RA_SPILL_PREF_BONUS;
        if cost < best_cost { best = phys; best_cost = cost; }
    }
    if !best {
        ra.live[p].phys_reg = ra_get_error_assignment(ra, p, mi, rc);
        ra.live[p].error = true;
        return;
    }
    ra_displace_phys_reg(ra, mi, best);
    ra_assign_virt_to_phys(ra, p, best);
}

ra_get_error_assignment :: (ra: *Ra_Fast, p: s64, mi: Mi, rc: u32) -> u32 {
    // LLVM reports "ran out of registers during register allocation" and continues; we fail loudly.
    ra_fatal("ran out of registers during register allocation");
    return 0;
}

ra_alloc_virt_reg_undef :: (ra: *Ra_Fast, mo: Mo) {
    vreg := ra_mo_reg(mo);
    p := ra_find_live(ra, vreg);
    phys: u32;
    if p >= 0 && ra.live[p].phys_reg phys = ra.live[p].phys_reg;
    else {
        order := ra.alloc_order[ra_vreg_class(vreg)];
        if !order.count ra_fatal("no registers from class available to allocate");
        phys = order[0];
    }
    sub := ra_mo_subreg(mo);
    if sub != 0 { phys = x86_get_sub_reg(phys, sub); ra_mo_set_subreg(mo, 0); }
    ra_mo_set_reg(mo, phys);
    ra_mo_set_renamable(mo, true);
}

ra_define_live_through_virt_reg :: (ra: *Ra_Fast, mi: Mi, op_num: u32, vreg: Mreg) -> bool {
    p := ra_find_live(ra, vreg);
    if p >= 0 {
        prev := ra.live[p].phys_reg;
        if prev != 0 && ra_is_reg_used_in_instr(ra, prev, true) {
            ra_free_phys_reg(ra, prev);
            ra.live[p].phys_reg = 0;
            ra_alloc_virt_reg(ra, mi, p, 0, true);
            c := ra_build_mi(ra.mbb, ra_mi_next(mi), X86.COPY);
            ra_add_reg(c, prev, RA_DEFINE);
            ra_add_reg(c, ra.live[p].phys_reg, RA_KILL);
        }
        mo := ra_op(mi, op_num);
        if ra_mo_subreg(mo) && !ra_mo_is_undef(mo) ra.live[p].last_use = mi;
    }
    return ra_define_virt_reg(ra, mi, op_num, vreg, true);
}

ra_define_virt_reg :: (ra: *Ra_Fast, mi: Mi, op_num: u32, vreg: Mreg, look := false) -> bool {
    mo := ra_op(mi, op_num);
    p, new := ra_insert_live(ra, vreg);
    if new {
        if !ra_mo_is_dead(mo) {
            if ra_may_live_out(ra, vreg) ra.live[p].live_out = true;
            else ra_mo_set_dead(mo, true);
        }
    }
    if ra.live[p].phys_reg == 0 ra_alloc_virt_reg(ra, mi, p, 0, look);
    phys := ra.live[p].phys_reg;
    if ra.live[p].reloaded || ra.live[p].live_out {
        if !ra_mi_is_implicit_def(mi) {
            kill := ra.live[p].last_use == MI_NONE;
            ra_spill(ra, ra_mi_next(mi), vreg, phys, kill, ra.live[p].live_out);
            ra.live[p].last_use = MI_NONE;
        }
        ra.live[p].live_out = false;
        ra.live[p].reloaded = false;
    }
    ra_mark_reg_used_in_instr(ra, phys);
    return ra_set_phys_reg(ra, mi, ra_op(mi, op_num), p);
}

ra_use_virt_reg :: (ra: *Ra_Fast, mi: Mi, op_num: u32, vreg: Mreg) -> bool {
    mo := ra_op(mi, op_num);
    p, new := ra_insert_live(ra, vreg);
    if new {
        if !ra_mo_is_kill(mo) {
            if ra_may_live_out(ra, vreg) ra.live[p].live_out = true;
            else ra_mo_set_kill(mo, true);
        }
    }
    if ra.live[p].phys_reg == 0 {
        hint: Mreg = 0;
        if ra_mi_opcode(mi) == X86.COPY && ra_mo_subreg(ra_op(mi, 1)) == 0 {
            hint = ra_mo_reg(ra_op(mi, 0));
            if ra_is_virtual(hint) hint = 0;
        }
        ra_alloc_virt_reg(ra, mi, p, hint, false);
    }
    ra.live[p].last_use = mi;
    ra_mark_reg_used_in_instr(ra, ra.live[p].phys_reg);
    return ra_set_phys_reg(ra, mi, ra_op(mi, op_num), p);
}

// returns true if operands were added/removed (the caller restarts its operand walk)
ra_set_phys_reg :: (ra: *Ra_Fast, mi: Mi, mo: Mo, p: s64) -> bool {
    phys := ra.live[p].phys_reg;
    err := ra.live[p].error;
    if err && !ra_mo_is_def(mo) ra_mo_set_undef(mo, true);
    sub := ra_mo_subreg(mo);
    if !sub {
        ra_mo_set_reg(mo, phys);
        ra_mo_set_renamable(mo, !err);
        return false;
    }
    ra_mo_set_reg(mo, x86_get_sub_reg(phys, sub));
    ra_mo_set_renamable(mo, !err);
    if !ra_mo_is_def(mo) ra_mo_set_subreg(mo, 0);
    if ra_mo_is_kill(mo) {
        ra_mi_add_register_killed(mi, phys, true);
        return true;
    }
    if ra_mo_is_def(mo) && ra_mo_is_undef(mo) {
        if ra_mo_is_dead(mo) ra_mi_add_register_dead(mi, phys, true);
        else ra_mi_add_register_defined(mi, phys);
        return true;
    }
    return false;
}

ra_add_reg_class_def_counts :: (ra: *Ra_Fast, counts: [] u32, reg: Mreg) {
    if ra_is_virtual(reg) {
        oprc := ra_vreg_class(reg);
        for rc: 0..counts.count-1 if x86_rc_has_sub_class_eq(oprc, xx rc) counts[rc] += 1;
        return;
    }
    for rc: 0..counts.count-1 {
        for a: x86_reg_aliases(reg) {
            if x86_rc_contains(xx rc, a) { counts[rc] += 1; break; }
        }
    }
}

ra_find_and_sort_def_operand_indexes :: (ra: *Ra_Fast, mi: Mi) {
    ra.def_operand_indexes.count = 0;
    n := ra_nops(mi);
    for i: 0..n-1 {
        mo := ra_op(mi, i);
        if !ra_mo_is_reg(mo) continue;
        reg := ra_mo_reg(mo);
        if ra_mo_reads_reg(mo) && ra_is_physical(reg) ra_mark_phys_reg_used_in_instr(ra, reg);
        if ra_mo_is_def(mo) && ra_is_virtual(reg) array_add(*ra.def_operand_indexes, xx i);
    }
    if ra.def_operand_indexes.count <= 1 return;
    counts := NewArray(X86.NUM_REG_CLASSES, u32,, allocator = temp);
    for i: 0..n-1 {
        mo := ra_op(mi, i);
        if ra_mo_is_reg(mo) && ra_mo_is_def(mo) ra_add_reg_class_def_counts(ra, counts, ra_mo_reg(mo));
    }
    less :: (ra: *Ra_Fast, mi: Mi, counts: [] u32, i0: u32, i1: u32) -> bool {
        mo0 := ra_op(mi, i0); mo1 := ra_op(mi, i1);
        rc0 := ra_vreg_class(ra_mo_reg(mo0)); rc1 := ra_vreg_class(ra_mo_reg(mo1));
        small0 := ra.alloc_order[rc0].count < counts[rc0];
        small1 := ra.alloc_order[rc1].count < counts[rc1];
        if small0 && !small1 return true;
        if !small0 && small1 return false;
        lt0 := ra_mo_is_early_clobber(mo0) || ra_mo_is_tied(mo0) || (ra_mo_subreg(mo0) == 0 && !ra_mo_is_undef(mo0));
        lt1 := ra_mo_is_early_clobber(mo1) || ra_mo_is_tied(mo1) || (ra_mo_subreg(mo1) == 0 && !ra_mo_is_undef(mo1));
        if lt0 && !lt1 return true;
        if !lt0 && lt1 return false;
        return i0 < i1;
    }
    // insertion sort: a strict weak order with a unique answer (ties broken by index), so any sort agrees
    a := ra.def_operand_indexes;
    for i: 1..a.count-1 {
        v := a[i];
        j := i - 1;
        while j >= 0 && less(ra, mi, counts, v, a[j]) { a[j + 1] = a[j]; j -= 1; }
        a[j + 1] = v;
    }
}

ra_is_tied_to_not_undef :: (mi: Mi, op_num: u32) -> bool {
    mo := ra_op(mi, op_num);
    if !ra_mo_is_tied(mo) return false;
    t := ra_mi_find_tied_operand_idx(mi, op_num);
    return !ra_mo_is_undef(ra_op(mi, t));
}

ra_allocate_instruction :: (ra: *Ra_Fast, mi: Mi) {
    ra.instr_gen += 2;
    if ra.instr_gen == 0 {
        for * ra.used_in_instr it.* = 0;
        ra.instr_gen = 2;
    }
    ra.reg_masks.count = 0;
    has_phys_reg_use, has_reg_mask, has_vreg_def, has_def, has_early_clobber, need_live_throughs: bool;
    if ra_nops(mi) for i: 0..ra_nops(mi)-1 {
        mo := ra_op(mi, i);
        if ra_mo_is_reg(mo) {
            reg := ra_mo_reg(mo);
            if ra_is_virtual(reg) {
                if ra_mo_is_def(mo) {
                    has_def = true;
                    has_vreg_def = true;
                    if ra_mo_is_early_clobber(mo) { has_early_clobber = true; need_live_throughs = true; }
                    if ra_is_tied_to_not_undef(mi, xx i) || (ra_mo_subreg(mo) != 0 && !ra_mo_is_undef(mo))
                        need_live_throughs = true;
                }
            } else if ra_is_physical(reg) {
                if !ra.reserved[reg] {
                    if ra_mo_is_def(mo) {
                        has_def = true;
                        displaced := ra_define_phys_reg(ra, mi, reg);
                        if ra_mo_is_early_clobber(mo) has_early_clobber = true;
                        if !displaced ra_mo_set_dead(mo, true);
                    }
                    if ra_mo_reads_reg(mo) has_phys_reg_use = true;
                }
            }
        } else if ra_mo_is_regmask(mo) {
            has_reg_mask = true;
            array_add(*ra.reg_masks, mo);
        }
    }

    if has_def {
        if has_vreg_def {
            rearranged := true;
            if need_live_throughs {
                while rearranged {
                    rearranged = false;
                    ra_find_and_sort_def_operand_indexes(ra, mi);
                    for idx: ra.def_operand_indexes {
                        mo := ra_op(mi, idx);
                        reg := ra_mo_reg(mo);
                        if ra_mo_is_early_clobber(mo) || ra_is_tied_to_not_undef(mi, idx) || (ra_mo_subreg(mo) && !ra_mo_is_undef(mo))
                            rearranged = ra_define_live_through_virt_reg(ra, mi, idx, reg);
                        else
                            rearranged = ra_define_virt_reg(ra, mi, idx, reg);
                        if rearranged break;
                    }
                }
            } else {
                while rearranged {
                    rearranged = false;
                    if ra_nops(mi) for i: 0..ra_nops(mi)-1 {
                        mo := ra_op(mi, i);
                        if !ra_mo_is_reg(mo) || !ra_mo_is_def(mo) continue;
                        reg := ra_mo_reg(mo);
                        if ra_is_virtual(reg) {
                            rearranged = ra_define_virt_reg(ra, mi, xx i, reg);
                            if rearranged break;
                        }
                    }
                }
            }
        }
        // free registers occupied by defs (reverse order over all defs)
        i := cast(s64) ra_nops(mi) - 1;
        while i >= 0 {
            defer i -= 1;
            mo := ra_op(mi, xx i);
            if !ra_mo_is_reg(mo) || !ra_mo_is_def(mo) continue;
            reg := ra_mo_reg(mo);
            if ra_is_physical(reg) && ra_mo_subreg(mo) != 0 { ra_mo_set_subreg(mo, 0); continue; }
            if ra_is_tied_to_not_undef(mi, xx i) || ra_mo_is_early_clobber(mo) continue;
            if !reg continue;
            if ra_is_virtual(reg) continue;
            if ra.reserved[reg] continue;
            ra_free_phys_reg(ra, reg);
            ra_unmark_reg_used_in_instr(ra, reg);
        }
    }

    if has_reg_mask {
        for ra.reg_masks ra_mri_add_phys_regs_used_from_regmask(it);
        // LiveVirtRegs is not modified by displacePhysReg (only PhysReg fields)
        for k: 0..ra.live.count-1 {
            phys := ra.live[k].phys_reg;
            if phys != 0 && ra_is_clobbered_by_reg_masks(ra, phys) ra_displace_phys_reg(ra, mi, phys);
        }
    }

    if has_phys_reg_use {
        if ra_nops(mi) for i: 0..ra_nops(mi)-1 {
            mo := ra_op(mi, i);
            if !ra_mo_is_reg(mo) || !ra_mo_reads_reg(mo) continue;
            reg := ra_mo_reg(mo);
            if !ra_is_physical(reg) continue;
            if ra.reserved[reg] continue;
            if !ra_use_phys_reg(ra, mi, reg) ra_mo_set_kill(mo, true);
        }
    }

    has_undef_use := false;
    rearranged := true;
    while rearranged {
        rearranged = false;
        if ra_nops(mi) for i: 0..ra_nops(mi)-1 {
            mo := ra_op(mi, i);
            if !ra_mo_is_reg(mo) || ra_mo_is_def(mo) continue;
            reg := ra_mo_reg(mo);
            if !ra_is_virtual(reg) continue;
            if ra_mo_is_undef(mo) { has_undef_use = true; continue; }
            ra_may_live_in(ra, reg);
            rearranged = ra_use_virt_reg(ra, mi, xx i, reg);
            if rearranged break;
        }
    }

    if has_undef_use {
        if ra_nops(mi) for i: 0..ra_nops(mi)-1 {
            mo := ra_op(mi, i);
            if !ra_mo_is_reg(mo) || ra_mo_is_def(mo) continue;
            if !ra_is_virtual(ra_mo_reg(mo)) continue;
            ra_alloc_virt_reg_undef(ra, mo);
        }
    }

    if has_early_clobber {
        i := cast(s64) ra_nops(mi) - 1;
        while i >= 0 {
            defer i -= 1;
            mo := ra_op(mi, xx i);
            if !ra_mo_is_reg(mo) || !ra_mo_is_def(mo) || !ra_mo_is_early_clobber(mo) continue;
            reg := ra_mo_reg(mo);
            if !reg || ra_is_virtual(reg) continue;
            if ra_mi_reads_register(mi, reg) continue;
            ra_free_phys_reg(ra, reg);
        }
    }

    if ra_mi_opcode(mi) == X86.COPY && ra_nops(mi) == 2 &&
       (ra_mo_reg(ra_op(mi, 0)) == ra_mo_reg(ra_op(mi, 1)) || ra_mo_is_dead(ra_op(mi, 0)))
        array_add(*ra.coalesced, mi);
}

ra_allocate_basic_block :: (ra: *Ra_Fast, mbb: Mbb) {
    ra.mbb = mbb;
    ra.pos.initialized = false;
    #assert RA_REG_FREE == 0;
    memset(ra.reg_unit_states.data, 0, ra.reg_unit_states.count * size_of(u32));   // RegUnitStates.assign(NumRegUnits, regFree)
    // MBB.liveouts(): the live-ins of the successors
    for s: ra_mbb_succs(mbb) for r: ra_mbb_live_ins(s) ra_set_phys_reg_state(ra, r, RA_REG_PREASSIGNED);
    ra.coalesced.count = 0;
    mi := ra_mbb_last(mbb);
    while mi != MI_NONE {
        prev := ra_mi_prev(mi);
        op := ra_mi_opcode(mi);
        if op == X86.DBG_VALUE || op == X86.DBG_VALUE_LIST ra_fatal("unsupported: DBG_VALUE in RegAllocFast");
        if op == X86.BUNDLE || op == X86.INLINEASM_BR ra_fatal("unsupported: bundles / asm goto in RegAllocFast");
        ra_allocate_instruction(ra, mi);
        mi = prev;
    }
    ra_reload_at_begin(ra, mbb);
    for ra.coalesced ra_mi_erase(it);
}

ra_fast_num_reg_units: u32;

// RegAllocFastImpl::runOnMachineFunction
ra_regalloc_fast_run :: () {
    ra: Ra_Fast;
    ra_init_reserved(*ra.reserved);
    ra_compute_alloc_order(*ra);
    // TRI->getNumRegUnits() (computed once)
    if !ra_fast_num_reg_units for r: 1..X86.NUM_TARGET_REGS-1 for u: x86_reg_regunits(xx r) if u + 1 > ra_fast_num_reg_units ra_fast_num_reg_units = u + 1;
    max_unit := ra_fast_num_reg_units;
    array_resize(*ra.used_in_instr, max_unit);
    array_resize(*ra.reg_unit_states, max_unit);
    ra.instr_gen = 0;
    nv := ra_num_vregs();
    array_resize(*ra.stack_slot_for_vreg, nv);
    for * ra.stack_slot_for_vreg it.* = -1;
    array_resize(*ra.live_sparse, nv);
    array_resize(*ra.may_live_across_blocks, nv);
    b := ra_mf_first_block();
    while b != MBB_NONE { ra_allocate_basic_block(*ra, b); b = ra_mbb_next(b); }
    ra_mri_clear_virt_regs();
    array_free(ra.stack_slot_for_vreg); array_free(ra.live); array_free(ra.live_sparse);
    array_free(ra.may_live_across_blocks); array_free(ra.reg_unit_states); array_free(ra.coalesced);
    array_free(ra.used_in_instr); array_free(ra.def_operand_indexes); array_free(ra.reg_masks);
    array_free(ra.reserved);   // (ra.alloc_order is ra_alloc_order_cache's)
    deinit(*ra.pos.index);
}
