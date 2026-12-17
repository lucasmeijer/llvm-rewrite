// The register allocator's shared state for the greedy allocator (llc -O1+):
//   VirtRegMap          llvm/lib/CodeGen/VirtRegMap.cpp (the map part; the rewriter is ra_vrm_rewriter.jai)
//   LiveIntervalUnion   llvm/lib/CodeGen/LiveIntervalUnion.cpp (IntervalMap -> a sorted array of segments)
//   LiveRegMatrix       llvm/lib/CodeGen/LiveRegMatrix.cpp
//   RegisterClassInfo   llvm/lib/CodeGen/RegisterClassInfo.cpp (allocation orders, getNumAllocatableRegs)
//   AllocationOrder     llvm/lib/CodeGen/AllocationOrder.cpp + TargetRegisterInfo::getRegAllocationHints
//                       (X86RegisterInfo adds only NDD / AMX tile hints: APX/AMX are not supported)
// One function at a time: the globals `vrm`, `lrm`, `rci` (like `mfn`, `lis`, `sli`).
// Live intervals are named by their virtual register (LLVM compares `const LiveInterval *`; one interval per vreg).

// ---------------------------------------------------------------- VirtRegMap

VRM_NO_PHYS_REG :: cast(Mreg) 0;
VRM_NO_STACK_SLOT :: cast(s32) ((1 << 30) - 1);

Virt_Reg_Map :: struct {
    virt2phys:  [..] Mreg;    // by vreg index
    virt2stack: [..] s32;
    virt2split: [..] Mreg;    // original register a vreg was split from (0 = none)
}
vrm: Virt_Reg_Map;

vrm_init :: () {
    vrm.virt2phys.count = 0; vrm.virt2stack.count = 0; vrm.virt2split.count = 0;
    vrm_grow();
}

vrm_grow :: () {
    n := mri_num_vregs();
    old := vrm.virt2phys.count;
    if n <= old return;
    array_resize(*vrm.virt2phys, n);
    array_resize(*vrm.virt2stack, n);
    array_resize(*vrm.virt2split, n);
    for i: old..n-1 { vrm.virt2phys[i] = 0; vrm.virt2stack[i] = VRM_NO_STACK_SLOT; vrm.virt2split[i] = 0; }
}

vrm_get_phys :: inline (r: Mreg) -> Mreg {
    i := mreg_virt_index(r);
    if i >= vrm.virt2phys.count return 0;
    return vrm.virt2phys[i];
}
vrm_has_phys :: inline (r: Mreg) -> bool { return vrm_get_phys(r) != 0; }

vrm_assign_virt2phys :: (r: Mreg, phys: Mreg) {
    vrm_grow();
    i := mreg_virt_index(r);
    assert(vrm.virt2phys[i] == 0, "attempt to assign physical register to already mapped virtual register");
    vrm.virt2phys[i] = phys;
}
vrm_clear_virt :: (r: Mreg) { vrm_grow(); vrm.virt2phys[mreg_virt_index(r)] = 0; }

vrm_set_is_split_from_reg :: (r: Mreg, orig: Mreg) { vrm_grow(); vrm.virt2split[mreg_virt_index(r)] = orig; }
vrm_pre_split_reg :: (r: Mreg) -> Mreg {
    i := mreg_virt_index(r);
    if i >= vrm.virt2split.count return 0;
    return vrm.virt2split[i];
}
// getOriginal: the register this one was split from, or itself
vrm_get_original :: (r: Mreg) -> Mreg { o := vrm_pre_split_reg(r); return ifx o then o else r; }

vrm_get_stack_slot :: (r: Mreg) -> s32 {
    i := mreg_virt_index(r);
    if i >= vrm.virt2stack.count return VRM_NO_STACK_SLOT;
    return vrm.virt2stack[i];
}

// createSpillSlot (stack realignment is supported by X86, so the class's spill alignment is kept)
vrm_create_spill_slot :: (rc: u32) -> s32 {
    size := x86_rc_spill_size(rc);
    align := x86_rc_spill_align(rc);
    return ra_mfi_create_spill_stack_object(size, align);
}

vrm_assign_virt2stack_slot :: (r: Mreg) -> s32 {
    vrm_grow();
    i := mreg_virt_index(r);
    assert(vrm.virt2stack[i] == VRM_NO_STACK_SLOT, "attempt to assign stack slot to already spilled register");
    vrm.virt2stack[i] = vrm_create_spill_slot(mri_reg_class(r));
    return vrm.virt2stack[i];
}
vrm_assign_virt2stack_slot_fi :: (r: Mreg, ss: s32) {
    vrm_grow();
    i := mreg_virt_index(r);
    assert(vrm.virt2stack[i] == VRM_NO_STACK_SLOT, "attempt to assign stack slot to already spilled register");
    vrm.virt2stack[i] = ss;
}

// hasPreferredPhys: the simple hint (resolved through the map) is the assigned register
vrm_has_preferred_phys :: (r: Mreg) -> bool {
    hint := mri_get_simple_hint(r);
    if !hint return false;
    if mreg_is_virtual(hint) hint = vrm_get_phys(hint);
    return vrm_get_phys(r) == hint;
}

// hasKnownPreference
vrm_has_known_preference :: (r: Mreg) -> bool {
    hint_type, hint := mri_get_reg_allocation_hint(r);
    if mreg_is_physical(hint) return true;
    if mreg_is_virtual(hint) return vrm_has_phys(hint);
    return false;
}

// ---------------------------------------------------------------- MRI allocation hints
// MachineRegisterInfo::RegAllocHints: (type, vector of registers). Vreg_Info keeps the first one in hint_reg (the
// MIR printer's preferred-register) and the whole vector in `hints`.

// getRegAllocationHint: (type, first hint or 0)
mri_get_reg_allocation_hint :: (r: Mreg) -> u32, Mreg {
    v := mri_vreg(r);
    if v.hints.count return v.hint_type, v.hints[0];
    return v.hint_type, v.hint_reg;
}
// getSimpleHint: the first hint when the type is 0
mri_get_simple_hint :: (r: Mreg) -> Mreg {
    t, h := mri_get_reg_allocation_hint(r);
    if t != 0 return 0;
    return h;
}
mri_hint_list :: (r: Mreg) -> [] Mreg {
    v := mri_vreg(r);
    if !v.hints.count && v.hint_reg { array_add(*v.hints, v.hint_reg); }
    return v.hints;
}
mri_add_reg_allocation_hint :: (r: Mreg, hint: Mreg) {
    v := mri_vreg(r);
    if !v.hints.count && v.hint_reg array_add(*v.hints, v.hint_reg);
    array_add(*v.hints, hint);
    v.hint_reg = v.hints[0];
}
mri_clear_simple_hint :: (r: Mreg) {
    v := mri_vreg(r);
    v.hints.count = 0;
    v.hint_reg = 0;
}

// ---------------------------------------------------------------- RegisterClassInfo

Rc_Info :: struct {
    computed: bool;
    order: [..] u16;           // allocation order without reserved registers, CSR aliases last
    min_cost: u8;
    last_cost_change: u32;
}

Register_Class_Info :: struct {
    reserved: [..] bool;                // MRI reserved registers (frozen)
    csr_alias: [..] Mreg;               // CalleeSavedAliases by register unit (last CSR covering it)
    rc: [..] Rc_Info;
}
rci: Register_Class_Info;

rci_run_on_machine_function :: () {
    rci.reserved.count = 0;
    ra_init_reserved(*rci.reserved);
    array_resize(*rci.csr_alias, X86_NUM_REG_UNITS);
    for * rci.csr_alias it.* = 0;
    for r: ra_callee_saved_regs() for u: x86_reg_regunits(r) rci.csr_alias[u] = r;
    if rci.rc.count != X86.NUM_REG_CLASSES array_resize(*rci.rc, X86.NUM_REG_CLASSES);
    for * rci.rc { it.computed = false; it.order.count = 0; }
}

rci_is_reserved :: inline (r: Mreg) -> bool { return r < cast(Mreg) rci.reserved.count && rci.reserved[r]; }

// getLastCalleeSavedAlias
rci_get_last_callee_saved_alias :: (r: Mreg) -> Mreg {
    for u: x86_reg_regunits(r) if rci.csr_alias[u] return rci.csr_alias[u];
    return 0;
}

rci_compute :: (rc: u32) {
    info := *rci.rc[rc];
    info.order.count = 0;
    csr: [..] u16; csr.allocator = temp;
    min_cost: u8 = 255;
    last_cost: u8 = 255;
    last_change: u32 = 0;
    for r: x86_rc_raw_allocation_order(rc, true) {
        if rci.reserved[r] continue;
        cost: u8 = 0;   // TRI->getRegisterCosts: X86 gives every register cost 0 without APX
        min_cost = min(min_cost, cost);
        if rci_get_last_callee_saved_alias(r) array_add(*csr, r);
        else {
            if cost != last_cost last_change = cast(u32) info.order.count;
            array_add(*info.order, r);
            last_cost = cost;
        }
    }
    for r: csr {
        cost: u8 = 0;
        if cost != last_cost last_change = cast(u32) info.order.count;
        array_add(*info.order, r);
        last_cost = cost;
    }
    info.min_cost = min_cost;
    info.last_cost_change = last_change;
    info.computed = true;
}

rci_get_order :: (rc: u32) -> [] u16 {
    if !rci.rc[rc].computed rci_compute(rc);
    return rci.rc[rc].order;
}
rci_get_num_allocatable_regs :: (rc: u32) -> u32 { return cast(u32) rci_get_order(rc).count; }

// MachineRegisterInfo::isAllocatable: in an allocatable class and not reserved
mri_is_allocatable :: (r: Mreg) -> bool {
    if !mreg_is_physical(r) return false;
    if rci_is_reserved(r) return false;
    return x86_min_phys_reg_class(r) >= 0 && x86_reg_in_allocatable_class(r);
}

x86_reg_in_allocatable_class :: (r: Mreg) -> bool { return lv_is_allocatable_reg(r); }

// ---------------------------------------------------------------- AllocationOrder

Allocation_Order :: struct {
    hints: [..] Mreg;
    order: [] u16;
    hard_hints: bool;
}

// AllocationOrder::create: TargetRegisterInfo::getRegAllocationHints (X86's override adds nothing without NDD/AMX)
allocation_order_create :: (vreg: Mreg) -> Allocation_Order {
    ao: Allocation_Order;
    ao.hints.allocator = temp;
    ao.order = rci_get_order(mri_reg_class(vreg));
    v := mri_vreg(vreg);
    list := mri_hint_list(vreg);
    skip := v.hint_type != 0;
    seen: [..] Mreg; seen.allocator = temp;
    for reg: list {
        if skip { skip = false; continue; }
        phys := reg;
        if mreg_is_virtual(phys) phys = vrm_get_phys(phys);
        already := false;
        for seen if it == phys { already = true; break; }
        if already continue;
        array_add(*seen, phys);
        if !mreg_is_physical(phys) continue;
        if rci_is_reserved(phys) continue;
        in_order := false;
        for ao.order if it == phys { in_order = true; break; }
        if !in_order continue;
        array_add(*ao.hints, phys);
    }
    return ao;
}

ao_is_hint :: (ao: *Allocation_Order, r: Mreg) -> bool { for ao.hints if it == r return true; return false; }

// The iteration order: hints first, then the order without the hints (up to `limit` order entries).
// Returns (reg, is_hint) pairs.
Ao_Item :: struct { reg: Mreg; is_hint: bool; }
ao_items :: (ao: *Allocation_Order, limit: s64 = -1) -> [..] Ao_Item {
    out: [..] Ao_Item; out.allocator = temp;
    for ao.hints array_add(*out, .{it, true});
    n := ifx limit < 0 then ao.order.count else limit;
    for i: 0..n-1 {
        r := cast(Mreg) ao.order[i];
        if ao.hard_hints continue;
        if ao_is_hint(ao, r) continue;
        array_add(*out, .{r, false});
    }
    return out;
}

// ---------------------------------------------------------------- LiveIntervalUnion

Liu_Segment :: struct { start, stop: Slot_Index; vreg: Mreg; }

// bumped whenever any union's tag changes: an InterferenceCache entry validated at the current value is still valid
lrm_tag_gen: u64 = 1;

Live_Interval_Union :: struct {
    segs: [..] Liu_Segment;   // sorted, disjoint, adjacent segments of one vreg coalesced (IntervalMap)
    tag: u32;
}

// IntervalMap::find: first segment with x < stop
liu_find :: (u: *Live_Interval_Union, x: Slot_Index, from: s64 = 0) -> s64 {
    lo := from; hi := u.segs.count;
    while lo < hi {
        mid := (lo + hi) / 2;
        if si_le(u.segs[mid].stop, x) lo = mid + 1; else hi = mid;
    }
    return lo;
}

// IntervalMap::insert with coalescing of adjacent equal values
liu_insert :: (u: *Live_Interval_Union, start: Slot_Index, stop: Slot_Index, vreg: Mreg) {
    p := liu_find(u, start);
    // merge with the left neighbour
    if p > 0 && u.segs[p-1].vreg == vreg && u.segs[p-1].stop == start {
        u.segs[p-1].stop = stop;
        if p < u.segs.count && u.segs[p].vreg == vreg && u.segs[p].start == stop {
            u.segs[p-1].stop = u.segs[p].stop;
            array_ordered_remove_by_index(*u.segs, p);
        }
        return;
    }
    if p < u.segs.count && u.segs[p].vreg == vreg && u.segs[p].start == stop {
        u.segs[p].start = start;
        return;
    }
    array_insert_at(*u.segs, .{start, stop, vreg}, p);
}

liu_unify :: (u: *Live_Interval_Union, vreg: Mreg, lr: *Live_Range) {
    if !lr.segments.count return;
    u.tag += 1; lrm_tag_gen += 1;
    for lr.segments liu_insert(u, it.start, it.end, vreg);
}

liu_extract :: (u: *Live_Interval_Union, vreg: Mreg, lr: *Live_Range) {
    if !lr.segments.count return;
    u.tag += 1; lrm_tag_gen += 1;
    for lr.segments {
        p := liu_find(u, it.start);
        if p < u.segs.count && u.segs[p].vreg == vreg && si_le(u.segs[p].start, it.start)
            array_ordered_remove_by_index(*u.segs, p);
    }
}

liu_clear_all_segments_referencing :: (u: *Live_Interval_Union, vreg: Mreg) {
    u.tag += 1; lrm_tag_gen += 1;
    w := 0;
    for u.segs if it.vreg != vreg { u.segs[w] = it; w += 1; }
    u.segs.count = w;
}

liu_get_one_vreg :: (u: *Live_Interval_Union) -> Mreg {
    if !u.segs.count return 0;
    return u.segs[0].vreg;
}

// LiveIntervalUnion::Query
Liu_Query :: struct {
    lr: *Live_Range;
    unit: s64 = -1;             // which union (index into lrm.matrix), -1 = detached
    user_tag: u32;
    union_tag: u32;
    interfering: [..] Mreg;
    checked_first: bool;
    seen_all: bool;
    lri: s64;                   // index into lr.segments
    ui: s64;                    // index into the union's segments
}

liu_query_reset :: (q: *Liu_Query, user_tag: u32, lr: *Live_Range, unit: s64) {
    q.user_tag = user_tag;
    q.lr = lr;
    q.unit = unit;
    q.union_tag = lrm.matrix[unit].tag;
    q.interfering.count = 0;
    q.checked_first = false;
    q.seen_all = false;
    q.lri = 0;
    q.ui = 0;
}

liu_query_init :: (q: *Liu_Query, user_tag: u32, lr: *Live_Range, unit: s64) {
    // Reuse the cached state when nothing changed.
    if q.user_tag == user_tag && q.lr == lr && q.unit == unit && q.union_tag == lrm.matrix[unit].tag && !lrm_query_cache_disabled
        return;
    liu_query_reset(q, user_tag, lr, unit);
}
lrm_query_cache_disabled := false;

liu_query_is_seen :: (q: *Liu_Query, r: Mreg) -> bool { for q.interfering if it == r return true; return false; }

// LiveRange::advanceTo(I, Pos)
lr_advance_index :: (lr: *Live_Range, i: s64, pos: Slot_Index) -> s64 {
    n := lr.segments.count;
    if i >= n return n;
    if si_le(lr.segments[n-1].end, pos) return n;
    j := i;
    while si_le(lr.segments[j].end, pos) j += 1;
    return j;
}

liu_collect_interfering_vregs :: (q: *Liu_Query, max_regs: s64 = 0x7fff_ffff) -> s64 {
    if q.seen_all || q.interfering.count >= max_regs return q.interfering.count;
    u := *lrm.matrix[q.unit];
    lr := q.lr;
    if !q.checked_first {
        q.checked_first = true;
        if !lr.segments.count || !u.segs.count { q.seen_all = true; return 0; }
        q.lri = 0;
        q.ui = liu_find(u, lr.segments[0].start);
    }
    lr_end := lr.segments.count;
    recent: Mreg = 0;
    while q.ui < u.segs.count {
        // overlapping interference
        while si_lt(lr.segments[q.lri].start, u.segs[q.ui].stop) && si_lt(u.segs[q.ui].start, lr.segments[q.lri].end) {
            vr := u.segs[q.ui].vreg;
            if vr != recent && !liu_query_is_seen(q, vr) {
                recent = vr;
                array_add(*q.interfering, vr);
                if q.interfering.count >= max_regs return q.interfering.count;
            }
            q.ui += 1;
            if q.ui >= u.segs.count { q.seen_all = true; return q.interfering.count; }
        }
        q.lri = lr_advance_index(lr, q.lri, u.segs[q.ui].start);
        if q.lri == lr_end break;
        if si_lt(lr.segments[q.lri].start, u.segs[q.ui].stop) continue;
        q.ui = liu_find(u, lr.segments[q.lri].start, q.ui);   // advanceTo
    }
    q.seen_all = true;
    return q.interfering.count;
}

liu_query_check_interference :: (q: *Liu_Query) -> bool { return liu_collect_interfering_vregs(q, 1) > 0; }
liu_query_interfering_vregs :: (q: *Liu_Query, max_regs: s64 = 0x7fff_ffff) -> [] Mreg {
    liu_collect_interfering_vregs(q, max_regs);
    return q.interfering;
}

// ---------------------------------------------------------------- LiveRegMatrix

Lrm_Interference_Kind :: enum u8 { FREE :: 0; VIRT_REG; REG_UNIT; REG_MASK; }

Live_Reg_Matrix :: struct {
    matrix: [..] Live_Interval_Union;    // by register unit
    queries: [..] Liu_Query;
    user_tag: u32;
    reg_mask_tag: u32;
    reg_mask_virt_reg: Mreg;
    reg_mask_usable: [..] u32;           // bit vector by register; empty = no reg mask interference at all
}
lrm: Live_Reg_Matrix;

lrm_init :: () {
    if lrm.matrix.count != X86_NUM_REG_UNITS {
        array_resize(*lrm.matrix, X86_NUM_REG_UNITS);
        array_resize(*lrm.queries, X86_NUM_REG_UNITS);
    }
    for * lrm.matrix { it.segs.count = 0; it.tag += 1; }
    lrm_tag_gen += 1;
    for * lrm.queries { it.unit = -1; it.lr = null; }
    lrm.reg_mask_virt_reg = 0;
    lrm_invalidate_virt_regs();
}

lrm_invalidate_virt_regs :: () { lrm.user_tag += 1; }

lrm_assign :: (vreg: Mreg, phys: Mreg) {
    vrm_assign_virt2phys(vreg, phys);
    li := lis_get_interval(vreg);
    for u: x86_reg_regunits(phys) liu_unify(*lrm.matrix[u], vreg, li);
}

lrm_unassign :: (vreg: Mreg, clear_all_referencing := false) {
    phys := vrm_get_phys(vreg);
    vrm_clear_virt(vreg);
    li := lis_get_interval(vreg);
    if !clear_all_referencing {
        for u: x86_reg_regunits(phys) liu_extract(*lrm.matrix[u], vreg, li);
    } else {
        for u: x86_reg_regunits(phys) liu_clear_all_segments_referencing(*lrm.matrix[u], vreg);
    }
}

lrm_is_phys_reg_used :: (phys: Mreg) -> bool {
    for u: x86_reg_regunits(phys) if lrm.matrix[u].segs.count return true;
    return false;
}

lrm_check_reg_mask_interference :: (vreg: Mreg, phys: Mreg) -> bool {
    if lrm.reg_mask_virt_reg != vreg || lrm.reg_mask_tag != lrm.user_tag {
        lrm.reg_mask_virt_reg = vreg;
        lrm.reg_mask_tag = lrm.user_tag;
        lrm.reg_mask_usable.count = 0;
        lis_check_reg_mask_interference(lis_get_interval(vreg), *lrm.reg_mask_usable);
    }
    return lrm.reg_mask_usable.count != 0 && (!phys || !lis_usable_reg(lrm.reg_mask_usable, phys));
}

lrm_check_reg_unit_interference :: (vreg: Mreg, phys: Mreg) -> bool {
    li := lis_get_interval(vreg);
    if !li.segments.count return false;
    cp: Coalescer_Pair;
    cp_set_regs(*cp, vreg, phys);
    for u: x86_reg_regunits(phys) {
        ur := lis_get_reg_unit(u);
        if lr_overlaps_cp(li, ur, *cp) return true;
    }
    return false;
}

lrm_query :: (lr: *Live_Range, unit: s64) -> *Liu_Query {
    q := *lrm.queries[unit];
    liu_query_init(q, lrm.user_tag, lr, unit);
    return q;
}

lrm_check_interference :: (vreg: Mreg, phys: Mreg) -> Lrm_Interference_Kind {
    li := lis_get_interval(vreg);
    if !li.segments.count return .FREE;
    if lrm_check_reg_mask_interference(vreg, phys) return .REG_MASK;
    if lrm_check_reg_unit_interference(vreg, phys) return .REG_UNIT;
    for u: x86_reg_regunits(phys) if liu_query_check_interference(lrm_query(li, u)) return .VIRT_REG;
    return .FREE;
}

// checkInterference(Start, End, PhysReg): an artificial one-segment range, never cached
lrm_check_interference_range :: (start: Slot_Index, end: Slot_Index, phys: Mreg) -> bool {
    lr: Live_Range;
    seg: Live_Segment; seg.start = start; seg.end = end; seg.valno = 0;
    array_add(*lr.segments, seg);
    defer array_free(lr.segments);
    for u: x86_reg_regunits(phys) {
        q: Liu_Query;
        liu_query_reset(*q, lrm.user_tag, *lr, u);
        hit := liu_query_check_interference(*q);
        array_free(q.interfering);
        if hit return true;
    }
    return false;
}

lrm_get_one_vreg :: (phys: Mreg) -> Mreg {
    for u: x86_reg_regunits(phys) { r := liu_get_one_vreg(*lrm.matrix[u]); if r return r; }
    return 0;
}
