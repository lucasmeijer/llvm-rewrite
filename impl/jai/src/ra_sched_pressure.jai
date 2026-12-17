// Register pressure tracking for the machine scheduler: port of llvm/lib/CodeGen/RegisterPressure.cpp
// (RegisterOperands, PressureDiff(s), RegPressureTracker with LiveIntervals: RequireIntervals = true) and
// RegisterClassInfo::getRegPressureSetLimit / computePSetLimit (RegisterClassInfo.cpp). Lane masks are not tracked
// (TrackLaneMasks = false), so a register is either live (all lanes) or not.
// The generated pressure-set tables are cgt_x86_pressure.jai (jai_l5_ssa).


// MRI.getPressureSets(VRegOrUnit): (sets, weight)
rp_pressure_sets :: (vu: Vreg_Or_Unit) -> [] s16, u32 {
    if mreg_is_virtual(vu) {
        rc := mri_reg_class(vu);
        return x86_rc_pressure_sets(rc), cast(u32) x86_rc_reg_weight(rc);
    }
    return x86_unit_pressure_sets(vu), 1;   // getRegUnitWeight: 1 for every X86 unit
}

// RegisterClassInfo::getRegPressureSetLimit / getNumAllocatableRegs on lis.reserved. As in
// RegisterClassInfo::runOnMachineFunction, the cached values are only invalidated when the reserved registers differ
// from the ones they were computed for (checked at the first query of every function and whenever lis_analyze
// recomputes the reserved set; they depend on nothing else). `computed` / -1 replace LLVM's "0 = not computed".
rp_pset_cache: struct {
    fn: s64 = -1;
    reserved: [..] bool;
    limits: [X86_NUM_PRESSURE_SETS] u32;
    computed: [X86_NUM_PRESSURE_SETS] bool;
    n_alloc: [X86.NUM_REG_CLASSES] s32;
};
rp_pset_cache_check :: () {
    c := *rp_pset_cache;
    c.fn = mfn_serial();
    if c.reserved.count && c.reserved.count == lis.reserved.count && memcmp(c.reserved.data, lis.reserved.data, lis.reserved.count) == 0 return;
    if !c.reserved.allocator.proc c.reserved.allocator = context.default_allocator;
    c.reserved.count = 0;
    array_add(*c.reserved, ..lis.reserved);
    for *c.computed it.* = false;
    for *c.n_alloc it.* = -1;
}
rp_get_pset_limit :: (idx: s64) -> u32 {
    c := *rp_pset_cache;
    if c.fn != mfn_serial() rp_pset_cache_check();
    if !c.computed[idx] { c.limits[idx] = rp_compute_pset_limit(idx); c.computed[idx] = true; }
    return c.limits[idx];
}
rp_compute_pset_limit :: (idx: s64) -> u32 {
    best: s32 = -1;
    best_units: u32 = 0;
    for c: 0..X86.NUM_REG_CLASSES-1 {
        found := false;
        for x86_rc_pressure_sets(cast(u32) c) if it == idx { found = true; break; }
        if !found continue;
        n := cast(u32) x86_rc_weight_limit(cast(u32) c);
        if best < 0 || n > best_units { best = cast(s32) c; best_units = n; }
    }
    n_alloc := rc_num_allocatable_regs_order(cast(u32) best);
    limit := x86_pressure_set_limit(idx);
    if n_alloc == 0 return limit;
    n_reserved := x86_rc_num_regs(cast(u32) best) - n_alloc;
    return limit - cast(u32) x86_rc_reg_weight(cast(u32) best) * n_reserved;
}
// RegisterClassInfo::getNumAllocatableRegs: the allocation order (raw order without reserved registers)
rc_num_allocatable_regs_order :: (rc: u32) -> u32 {
    c := *rp_pset_cache;
    if c.fn != mfn_serial() rp_pset_cache_check();
    if c.n_alloc[rc] < 0 {
        n: s32 = 0;
        for r: x86_rc_raw_allocation_order(rc, true) if !lis.reserved[r] n += 1;
        c.n_alloc[rc] = n;
    }
    return cast(u32) c.n_alloc[rc];
}


// ---------------------------------------------------------------- RegisterOperands
Register_Operands :: struct {
    uses: [..] Vreg_Or_Unit;
    defs: [..] Vreg_Or_Unit;
    dead_defs: [..] Vreg_Or_Unit;
}
ro_add :: (l: *[..] Vreg_Or_Unit, vu: Vreg_Or_Unit) { for l.* if it == vu return; array_add(l, vu); }
ro_remove :: (l: *[..] Vreg_Or_Unit, vu: Vreg_Or_Unit) { for l.* if it == vu { array_ordered_remove_by_index(l, it_index); return; } }

ro_push_reg :: (l: *[..] Vreg_Or_Unit, reg: Mreg) {
    if mreg_is_virtual(reg) ro_add(l, reg);
    else if lv_is_allocatable_reg(reg) && !lis.reserved[reg] {   // MRI.isAllocatable
        for u: x86_reg_regunits(reg) ro_add(l, cast(u32) u);
    }
}

// RegisterOperands::collect(MI, TRI, MRI, TrackLaneMasks=false, IgnoreDead)
ro_collect :: (ro: *Register_Operands, m: Mi, ignore_dead: bool) {
    ro.uses.count = 0; ro.defs.count = 0; ro.dead_defs.count = 0;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || !ra_mo_reg(o) continue;
        reg := ra_mo_reg(o);
        if !ra_mo_is_def(o) {
            if !ra_mo_is_undef(o) && !ra_mo_flag(o, MO_INTERNAL_READ) ro_push_reg(*ro.uses, reg);
        } else {
            if ra_mo_reads_reg(o) ro_push_reg(*ro.uses, reg);
            if ra_mo_is_dead(o) { if !ignore_dead ro_push_reg(*ro.dead_defs, reg); }
            else ro_push_reg(*ro.defs, reg);
        }
    }
    for d: ro.defs ro_remove(*ro.dead_defs, d);
}

rp_get_live_range :: (vu: Vreg_Or_Unit) -> *Live_Range {
    if mreg_is_virtual(vu) return lis_get_interval(vu);
    return lis_get_cached_reg_unit(vu);
}

// detectDeadDefs
ro_detect_dead_defs :: (ro: *Register_Operands, m: Mi) {
    idx := sl_get_instruction_index(m);
    i := 0;
    while i < ro.defs.count {
        lr := rp_get_live_range(ro.defs[i]);
        if lr && lq_is_dead_def(lr_query(lr, idx)) {
            array_add(*ro.dead_defs, ro.defs[i]);
            array_ordered_remove_by_index(*ro.defs, i);
            continue;
        }
        i += 1;
    }
}

// ---------------------------------------------------------------- PressureDiff(s)
PDIFF_MAX :: 16;   // PressureDiff::MaxPSets
Pressure_Change :: struct { pset_id: u16; unit_inc: s16; }   // pset_id = set + 1, 0 = invalid
pc_is_valid :: inline (p: Pressure_Change) -> bool { return p.pset_id != 0; }
pc_pset :: inline (p: Pressure_Change) -> u32 { return cast(u32) p.pset_id - 1; }
pc_pset_or_max :: inline (p: Pressure_Change) -> u32 { return cast(u32) (cast(u16) (p.pset_id - 1)); }
pc_make :: (pset: u32) -> Pressure_Change { r: Pressure_Change; r.pset_id = cast(u16) (pset + 1); return r; }

Pressure_Diff :: struct { c: [PDIFF_MAX] Pressure_Change; }
su_pressure_diffs: [..] Pressure_Diff;
pd_init :: (n: s64) { su_pressure_diffs.count = 0; array_resize(*su_pressure_diffs, n); for *su_pressure_diffs it.* = .{}; }

// PressureDiff::addPressureChange
pd_add_pressure_change :: (pd: *Pressure_Diff, vu: Vreg_Or_Unit, is_dec: bool) {
    sets, w := rp_pressure_sets(vu);
    weight := ifx is_dec then -cast(s32) w else cast(s32) w;
    for ps: sets {
        i := 0;
        while i < PDIFF_MAX && pc_is_valid(pd.c[i]) {
            if cast(s32) pc_pset(pd.c[i]) >= ps break;
            i += 1;
        }
        if i == PDIFF_MAX break;
        if !pc_is_valid(pd.c[i]) || cast(s32) pc_pset(pd.c[i]) != ps {
            tmp := pc_make(cast(u32) ps);
            j := i;
            while j < PDIFF_MAX && pc_is_valid(tmp) { t := pd.c[j]; pd.c[j] = tmp; tmp = t; j += 1; }
        }
        new_inc := cast(s32) pd.c[i].unit_inc + weight;
        if new_inc != 0 pd.c[i].unit_inc = cast(s16) new_inc;
        else {
            j := i + 1;
            while j < PDIFF_MAX && pc_is_valid(pd.c[j]) { pd.c[j - 1] = pd.c[j]; j += 1; }
            pd.c[j - 1] = .{};
        }
    }
}
pd_add_instruction :: (idx: u32, ro: *Register_Operands) {
    pd := *su_pressure_diffs[idx];
    for ro.defs pd_add_pressure_change(pd, it, true);
    for ro.uses pd_add_pressure_change(pd, it, false);
}

// ---------------------------------------------------------------- RegPressureTracker (intervals)
// LiveRegSet: a SparseSet over register units and virtual registers (universe NumRegUnits + NumVirtRegs, as
// LiveRegSet::init). `sparse` lives on the heap and is kept across rpt_init (a SparseSet never clears it: an entry
// is valid only if dense[sparse[i]] points back at it).
Live_Reg_Set :: struct {
    dense: [..] Vreg_Or_Unit;
    sparse: [..] u32;
}
lrs_sparse_index :: inline (vu: Vreg_Or_Unit) -> u32 {
    if mreg_is_virtual(vu) return X86_NUM_REG_UNITS + mreg_virt_index(vu);
    return vu;
}
lrs_contains :: (s: *Live_Reg_Set, vu: Vreg_Or_Unit) -> bool {
    i := lrs_sparse_index(vu);
    if i >= s.sparse.count return false;
    d := s.sparse[i];
    return d < s.dense.count && s.dense[d] == vu;
}
// insert: returns the previous "mask" (true = was live)
lrs_insert :: (s: *Live_Reg_Set, vu: Vreg_Or_Unit) -> bool {
    if lrs_contains(s, vu) return true;
    i := lrs_sparse_index(vu);
    if i >= s.sparse.count {
        if !s.sparse.allocator.proc s.sparse.allocator = context.default_allocator;
        array_resize(*s.sparse, max(cast(s64) i + 1, cast(s64) X86_NUM_REG_UNITS + ra_num_vregs()));
    }
    s.sparse[i] = cast(u32) s.dense.count;
    array_add(*s.dense, vu);
    return false;
}
// erase (SparseSet: swap with the last)
lrs_erase :: (s: *Live_Reg_Set, vu: Vreg_Or_Unit) -> bool {
    if !lrs_contains(s, vu) return false;
    d := s.sparse[lrs_sparse_index(vu)];
    last := s.dense[s.dense.count - 1];
    s.dense[d] = last;
    s.sparse[lrs_sparse_index(last)] = d;
    s.dense.count -= 1;
    return true;
}

Reg_Pressure_Tracker :: struct {
    curr_set_pressure: [..] u32;
    max_set_pressure: [..] u32;     // P.MaxSetPressure
    live_thru_pressure: [..] u32;
    live_in_regs: [..] Vreg_Or_Unit;
    live_out_regs: [..] Vreg_Or_Unit;
    live_regs: Live_Reg_Set;
    untied_defs: [..] Mreg;
    track_untied_defs: bool;
    mbb: Mbb;
    curr_pos: Mi;                   // MI_NONE = MBB->end()
    top_idx: Slot_Index = SI_INVALID;
    bottom_idx: Slot_Index = SI_INVALID;
}

rpt_init :: (t: *Reg_Pressure_Tracker, b: Mbb, pos: Mi, track_untied: bool) {
    sparse := t.live_regs.sparse;
    t.* = .{};
    t.live_regs.sparse = sparse;
    t.curr_set_pressure.allocator = temp; t.max_set_pressure.allocator = temp; t.live_thru_pressure.allocator = temp;
    t.live_in_regs.allocator = temp; t.live_out_regs.allocator = temp; t.live_regs.dense.allocator = temp;
    t.untied_defs.allocator = temp;
    t.mbb = b;
    t.curr_pos = pos;
    t.track_untied_defs = track_untied;
    array_resize(*t.curr_set_pressure, X86_NUM_PRESSURE_SETS);
    array_resize(*t.max_set_pressure, X86_NUM_PRESSURE_SETS);
}

rp_increase_set_pressure :: (p: *[..] u32, vu: Vreg_Or_Unit, prev: bool, new: bool) {
    if prev || !new return;
    sets, w := rp_pressure_sets(vu);
    for sets p.*[it] += w;
}
rp_decrease_set_pressure :: (p: *[..] u32, vu: Vreg_Or_Unit, prev: bool, new: bool) {
    if new || !prev return;
    sets, w := rp_pressure_sets(vu);
    for sets p.*[it] -= w;
}
rpt_increase_reg_pressure :: (t: *Reg_Pressure_Tracker, vu: Vreg_Or_Unit, prev: bool, new: bool) {
    if prev || !new return;
    sets, w := rp_pressure_sets(vu);
    for sets {
        t.curr_set_pressure[it] += w;
        t.max_set_pressure[it] = max(t.max_set_pressure[it], t.curr_set_pressure[it]);
    }
}
rpt_decrease_reg_pressure :: (t: *Reg_Pressure_Tracker, vu: Vreg_Or_Unit, prev: bool, new: bool) {
    rp_decrease_set_pressure(*t.curr_set_pressure, vu, prev, new);
}

rpt_is_top_closed :: (t: *Reg_Pressure_Tracker) -> bool { return si_is_valid(t.top_idx); }
rpt_is_bottom_closed :: (t: *Reg_Pressure_Tracker) -> bool { return si_is_valid(t.bottom_idx); }

rpt_get_curr_slot :: (t: *Reg_Pressure_Tracker) -> Slot_Index {
    p := t.curr_pos;
    while p != MI_NONE && mi_is_debug_instr(p) p = ra_mi_next(p);
    if p == MI_NONE return sl_get_mbb_end_idx(t.mbb);
    return si_reg_slot(sl_get_instruction_index(p));
}
rpt_close_top :: (t: *Reg_Pressure_Tracker) {
    t.top_idx = rpt_get_curr_slot(t);
    for t.live_regs.dense array_add(*t.live_in_regs, it);
}
rpt_close_bottom :: (t: *Reg_Pressure_Tracker) {
    t.bottom_idx = rpt_get_curr_slot(t);
    for t.live_regs.dense array_add(*t.live_out_regs, it);
}
rpt_close_region :: (t: *Reg_Pressure_Tracker) {
    if !rpt_is_top_closed(t) && !rpt_is_bottom_closed(t) return;
    if !rpt_is_bottom_closed(t) rpt_close_bottom(t);
    else if !rpt_is_top_closed(t) rpt_close_top(t);
}
rpt_has_untied_def :: (t: *Reg_Pressure_Tracker, r: Mreg) -> bool { for t.untied_defs if it == r return true; return false; }

// initLiveThru(RPTracker)
rpt_init_live_thru :: (t: *Reg_Pressure_Tracker, from: *Reg_Pressure_Tracker) {
    t.live_thru_pressure.count = 0;
    array_resize(*t.live_thru_pressure, X86_NUM_PRESSURE_SETS);
    for vu: t.live_out_regs {
        if mreg_is_virtual(vu) && !rpt_has_untied_def(from, vu) rp_increase_set_pressure(*t.live_thru_pressure, vu, false, true);
    }
}
rpt_add_live_regs :: (t: *Reg_Pressure_Tracker, regs: [] Vreg_Or_Unit) {
    for vu: regs {
        prev := lrs_insert(*t.live_regs, vu);
        rpt_increase_reg_pressure(t, vu, prev, true);
    }
}
rpt_discover_live_in_or_out :: (t: *Reg_Pressure_Tracker, vu: Vreg_Or_Unit, list: *[..] Vreg_Or_Unit) {
    for list.* if it == vu return;   // PrevMask == NewMask: no change
    array_add(list, vu);
    rp_increase_set_pressure(*t.max_set_pressure, vu, false, true);
}
rpt_bump_dead_defs :: (t: *Reg_Pressure_Tracker, dead_defs: [] Vreg_Or_Unit) {
    for vu: dead_defs {
        live := lrs_contains(*t.live_regs, vu);
        rpt_increase_reg_pressure(t, vu, live, true);
    }
    for vu: dead_defs {
        live := lrs_contains(*t.live_regs, vu);
        rpt_decrease_reg_pressure(t, vu, true, live);
    }
}

// getLiveThroughAt / getLastUsedLanes on the main range (no lanes)
rp_live_through_at :: (vu: Vreg_Or_Unit, pos: Slot_Index) -> bool {
    lr := rp_get_live_range(vu);
    if !lr return false;
    s := lr_get_segment_containing(lr, pos);
    return s != null && si_lt(s.start, si_reg_slot(pos, true)) && s.end != si_dead_slot(pos);
}

// recede(RegOpers, LiveUses)
rpt_recede_opers :: (t: *Reg_Pressure_Tracker, ro: *Register_Operands, live_uses: *[..] Vreg_Or_Unit) {
    rpt_bump_dead_defs(t, ro.dead_defs);
    for vu: ro.defs {
        prev := lrs_erase(*t.live_regs, vu);
        live_out := !prev;
        if live_out {
            rpt_discover_live_in_or_out(t, vu, *t.live_out_regs);
            rp_increase_set_pressure(*t.curr_set_pressure, vu, false, true);
            prev = true;
        }
        rpt_decrease_reg_pressure(t, vu, prev, false);
    }
    slot := si_reg_slot(sl_get_instruction_index(t.curr_pos));
    for vu: ro.uses {
        prev := lrs_insert(*t.live_regs, vu);
        if prev continue;
        if live_uses ro_add(live_uses, vu);
        if rp_live_through_at(vu, slot) rpt_discover_live_in_or_out(t, vu, *t.live_out_regs);
        rpt_increase_reg_pressure(t, vu, false, true);
    }
    if t.track_untied_defs {
        for vu: ro.defs {
            if mreg_is_virtual(vu) && !lrs_contains(*t.live_regs, vu) {
                if !rpt_has_untied_def(t, vu) array_add(*t.untied_defs, vu);
            }
        }
    }
}

rpt_recede_skip_debug_values :: (t: *Reg_Pressure_Tracker) {
    if !rpt_is_bottom_closed(t) rpt_close_bottom(t);
    // prev_nodbg(CurrPos, MBB->begin())
    p := ifx t.curr_pos == MI_NONE then ra_mbb_last(t.mbb) else ra_mi_prev(t.curr_pos);
    while p != ra_mbb_first(t.mbb) && mi_is_debug_instr(p) p = ra_mi_prev(p);
    t.curr_pos = p;
    slot := SI_INVALID;
    if !sl_is_debug_or_pseudo(p) slot = si_reg_slot(sl_get_instruction_index(p));
    // IntervalPressure::openTop(SlotIdx)
    if rpt_is_top_closed(t) && !si_le(t.top_idx, slot) { t.top_idx = SI_INVALID; t.live_in_regs.count = 0; }
}

// recede(LiveUses)
rpt_recede :: (t: *Reg_Pressure_Tracker, live_uses: *[..] Vreg_Or_Unit = null) {
    rpt_recede_skip_debug_values(t);
    if sl_is_debug_or_pseudo(t.curr_pos) return;
    ro: Register_Operands;
    ro.uses.allocator = temp; ro.defs.allocator = temp; ro.dead_defs.allocator = temp;
    ro_collect(*ro, t.curr_pos, false);
    ro_detect_dead_defs(*ro, t.curr_pos);
    rpt_recede_opers(t, *ro, live_uses);
}

Reg_Pressure_Delta :: struct { excess: Pressure_Change; critical_max: Pressure_Change; current_max: Pressure_Change; }
rpd_eq :: (a: Reg_Pressure_Delta, b: Reg_Pressure_Delta) -> bool {
    return a.excess.pset_id == b.excess.pset_id && a.excess.unit_inc == b.excess.unit_inc &&
           a.critical_max.pset_id == b.critical_max.pset_id && a.critical_max.unit_inc == b.critical_max.unit_inc &&
           a.current_max.pset_id == b.current_max.pset_id && a.current_max.unit_inc == b.current_max.unit_inc;
}

// getUpwardPressureDelta(MI, PDiff, Delta, CriticalPSets, MaxPressureLimit)
rpt_get_upward_pressure_delta :: (t: *Reg_Pressure_Tracker, pd: *Pressure_Diff, critical: [] Pressure_Change, max_limit: [] u32) -> Reg_Pressure_Delta {
    delta: Reg_Pressure_Delta;
    crit_idx := 0;
    for i: 0..PDIFF_MAX-1 {
        if !pc_is_valid(pd.c[i]) break;
        ps := pc_pset(pd.c[i]);
        limit := rp_get_pset_limit(ps);
        if t.live_thru_pressure.count limit += t.live_thru_pressure[ps];
        p_old := t.curr_set_pressure[ps];
        m_old := t.max_set_pressure[ps];
        m_new := m_old;
        p_new := cast(u32) (cast(s32) p_old + pd.c[i].unit_inc);
        if p_new > m_old m_new = p_new;
        if !pc_is_valid(delta.excess) {
            excess_inc: s32 = 0;
            if p_new > limit excess_inc = ifx p_old > limit then cast(s32) p_new - cast(s32) p_old else cast(s32) p_new - cast(s32) limit;
            else if p_old > limit excess_inc = cast(s32) limit - cast(s32) p_old;
            if excess_inc { delta.excess = pc_make(ps); delta.excess.unit_inc = cast(s16) excess_inc; }
        }
        if m_new == m_old continue;
        if !pc_is_valid(delta.critical_max) {
            while crit_idx != critical.count && pc_pset(critical[crit_idx]) < ps crit_idx += 1;
            if crit_idx != critical.count && pc_pset(critical[crit_idx]) == ps {
                crit_inc := cast(s32) m_new - critical[crit_idx].unit_inc;
                if crit_inc > 0 && crit_inc <= 32767 { delta.critical_max = pc_make(ps); delta.critical_max.unit_inc = cast(s16) crit_inc; }
            }
        }
        if !pc_is_valid(delta.current_max) && m_new > max_limit[ps] {
            delta.current_max = pc_make(ps);
            delta.current_max.unit_inc = cast(s16) (m_new - m_old);
        }
    }
    return delta;
}
