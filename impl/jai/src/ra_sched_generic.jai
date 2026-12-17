// The pre-RA machine scheduler: port of llvm/lib/CodeGen/MachineScheduler.cpp (MachineSchedulerBase::scheduleRegions,
// ScheduleDAGMI / ScheduleDAGMILive, SchedRemainder, SchedBoundary, GenericScheduler, CopyConstrain) with the X86
// macro-fusion mutation (lib/CodeGen/MacroFusion.cpp, lib/Target/X86/X86MacroFusion.cpp).
// X86 uses GenericScheduler's default policy: OnlyBottomUp (no overrideSchedPolicy), pressure tracking when a region
// has more than half the allocatable GR64 registers' worth of instructions, no hazard recognizer (no itineraries),
// no resource intervals, no DFS result, no memory clustering (X86 has no shouldClusterMemOps). So only the bottom
// zone picks; the top zone's ready queues have no effect on the order and are not modelled.

INVALID_CYCLE :: cast(u32) 0xFFFF_FFFF;

// ---------------------------------------------------------------- SchedRemainder / SchedBoundary (bottom zone)
Sched_Remainder :: struct {
    critical_path: u32;
    cyclic_crit_path: u32;
    rem_issue_count: u32;
    is_acyclic_latency_limited: bool;
    remaining_counts: [X86_SCHED_NUM_PROC_RESOURCES] u32;
}

Sched_Boundary :: struct {
    available: [..] u32;
    pending: [..] u32;
    check_pending: bool;
    curr_cycle: u32;
    curr_mops: u32;
    min_ready_cycle: u32;
    expected_latency: u32;
    dependent_latency: u32;
    retired_mops: u32;
    executed_res_counts: [X86_SCHED_NUM_PROC_RESOURCES] u32;
    max_executed_res_count: u32;
    zone_crit_res_idx: u32;
    is_resource_limited: bool;
    reserved_cycles: [..] u32;
    reserved_cycles_index: [X86_SCHED_NUM_PROC_RESOURCES] u32;
}

ms: struct {
    rem: Sched_Remainder;
    bot: Sched_Boundary;
    // ScheduleDAGMILive state
    current_top: Mi;
    current_bottom: Mi;        // MI_NONE = region end at BB end
    live_region_end: Mi;
    track_pressure: bool;
    rp_tracker: Reg_Pressure_Tracker;      // the region tracker used while building the DAG
    bot_rp_tracker: Reg_Pressure_Tracker;
    region_critical_psets: [..] Pressure_Change;
    // VRegUses (SparseMultiSet over the vregs): SUs reading each vreg, dense by vreg index; only the vregs touched
    // since the last msched_init_reg_pressure are cleared (vreg_uses_touched)
    vreg_uses: [..] [..] u32;
    vreg_uses_touched: [..] u32;
    bot_cluster_id: u32;
    bot_idx: s64;
};

sb_init :: (b: *Sched_Boundary) {
    b.available.count = 0; b.pending.count = 0;
    b.check_pending = false;
    b.curr_cycle = 0; b.curr_mops = 0;
    b.min_ready_cycle = 0xFFFF_FFFF;
    b.expected_latency = 0; b.dependent_latency = 0; b.retired_mops = 0;
    b.max_executed_res_count = 0; b.zone_crit_res_idx = 0; b.is_resource_limited = false;
    for *b.executed_res_counts it.* = 0;
    n: u32 = 0;
    for i: 0..X86_SCHED_MODEL.NUM_PROC_RESOURCES-1 { b.reserved_cycles_index[i] = n; n += X86_SCHED_PROC_RESOURCES[i].num_units; }
    b.reserved_cycles.count = 0;
    array_resize(*b.reserved_cycles, n);
    for *b.reserved_cycles it.* = INVALID_CYCLE;
}

sr_init :: (r: *Sched_Remainder) {
    r.critical_path = 0; r.cyclic_crit_path = 0; r.rem_issue_count = 0; r.is_acyclic_latency_limited = false;
    for *r.remaining_counts it.* = 0;
    for *s: sd.sus {
        sc := tsm_sc(s.sched_class);
        r.rem_issue_count += tsm_get_num_micro_ops(s.instr, s.sched_class) * tsm_micro_op_factor;
        for k: 0..cast(s64) sc.num_write_proc_res_entries-1 {
            pidx, rel, acq := tsm_wpr(sc, k);
            r.remaining_counts[pidx] += tsm_resource_factor(pidx) * (rel - acq);
        }
    }
}

check_resource_limit :: (lfactor: u32, count: u32, latency: u32, after_sched_node: bool) -> bool {
    res_cnt_factor := cast(s64) count - cast(s64) latency * cast(s64) lfactor;
    if after_sched_node return res_cnt_factor >= cast(s64) lfactor;
    return res_cnt_factor > cast(s64) lfactor;
}

sb_get_critical_count :: (b: *Sched_Boundary) -> u32 {
    if !b.zone_crit_res_idx return b.retired_mops * tsm_micro_op_factor;
    return b.executed_res_counts[b.zone_crit_res_idx];
}
// getScheduledLatency: max(ExpectedLatency, CurrCycle)
sb_get_scheduled_latency :: (b: *Sched_Boundary) -> u32 { return max(b.expected_latency, b.curr_cycle); }

sb_get_latency_stall_cycles :: (b: *Sched_Boundary, id: u32) -> u32 {
    s := su(id);
    if !s.is_unbuffered return 0;
    if s.bot_ready_cycle > b.curr_cycle return s.bot_ready_cycle - b.curr_cycle;
    return 0;
}

sb_next_resource_cycle_by_instance :: (b: *Sched_Boundary, inst: u32, release: u32) -> u32 {
    next := b.reserved_cycles[inst];
    if next == INVALID_CYCLE return b.curr_cycle;
    return max(b.curr_cycle, next + release);   // bottom zone
}
// getNextResourceCycle (no reserved groups in this model: only buffer-0 resources reserve)
sb_next_resource_cycle :: (b: *Sched_Boundary, pidx: u32, release: u32) -> u32, u32 {
    min_next := INVALID_CYCLE;
    inst: u32 = 0;
    start := b.reserved_cycles_index[pidx];
    for i: start..start + X86_SCHED_PROC_RESOURCES[pidx].num_units - 1 {
        n := sb_next_resource_cycle_by_instance(b, i, release);
        if min_next > n { inst = i; min_next = n; }
    }
    return min_next, inst;
}

sb_check_hazard :: (b: *Sched_Boundary, id: u32) -> bool {
    s := su(id);
    uops := tsm_get_num_micro_ops(s.instr, s.sched_class);
    if b.curr_mops > 0 && b.curr_mops + uops > X86_SCHED_MODEL.ISSUE_WIDTH return true;
    if b.curr_mops > 0 && tsm_must_end_group(s.instr) return true;
    if s.has_reserved_resource {
        sc := tsm_sc(s.sched_class);
        for k: 0..cast(s64) sc.num_write_proc_res_entries-1 {
            pidx, rel, acq := tsm_wpr(sc, k);
            nr, inst := sb_next_resource_cycle(b, pidx, rel);
            if nr > b.curr_cycle return true;
        }
    }
    return false;
}

READY_LIST_LIMIT :: 256;

sb_release_node :: (b: *Sched_Boundary, id: u32, ready_cycle: u32, in_pqueue: bool, idx: s64) {
    if ready_cycle < b.min_ready_cycle b.min_ready_cycle = ready_cycle;
    hazard := sb_check_hazard(b, id);   // buffered model: no unbuffered-ready hazard
    if !hazard && b.available.count >= READY_LIST_LIMIT hazard = true;
    if !hazard {
        array_add(*b.available, id);
        if in_pqueue rq_remove_at(*b.pending, idx);
        return;
    }
    if !in_pqueue array_add(*b.pending, id);
}

// ReadyQueue::remove: swap with the last element
rq_remove_at :: (q: *[..] u32, i: s64) { q.*[i] = q.*[q.count - 1]; q.count -= 1; }
rq_find :: (q: *[..] u32, id: u32) -> s64 { for q.* if it == id return it_index; return -1; }

sb_bump_cycle :: (b: *Sched_Boundary, next_cycle: u32) {
    dec_mops := X86_SCHED_MODEL.ISSUE_WIDTH * (next_cycle - b.curr_cycle);
    b.curr_mops = ifx b.curr_mops <= dec_mops then cast(u32) 0 else b.curr_mops - dec_mops;
    if next_cycle - b.curr_cycle > b.dependent_latency b.dependent_latency = 0;
    else b.dependent_latency -= next_cycle - b.curr_cycle;
    b.curr_cycle = next_cycle;
    b.check_pending = true;
    b.is_resource_limited = check_resource_limit(tsm_latency_factor(), sb_get_critical_count(b), sb_get_scheduled_latency(b), true);
}

sb_inc_executed_resources :: (b: *Sched_Boundary, pidx: u32, count: u32) {
    b.executed_res_counts[pidx] += count;
    if b.executed_res_counts[pidx] > b.max_executed_res_count b.max_executed_res_count = b.executed_res_counts[pidx];
}

sb_count_resource :: (b: *Sched_Boundary, pidx: u32, release: u32, next_cycle: u32, acquire: u32) -> u32 {
    factor := tsm_resource_factor(pidx);
    count := factor * (release - acquire);
    sb_inc_executed_resources(b, pidx, count);
    ms.rem.remaining_counts[pidx] -= count;
    if b.zone_crit_res_idx != pidx && b.executed_res_counts[pidx] > sb_get_critical_count(b) b.zone_crit_res_idx = pidx;
    next_avail, inst := sb_next_resource_cycle(b, pidx, release);
    return next_avail;
}

sb_bump_node :: (b: *Sched_Boundary, id: u32) {
    s := su(id);
    sc := tsm_sc(s.sched_class);
    inc_mops := tsm_get_num_micro_ops(s.instr, s.sched_class);
    ready_cycle := s.bot_ready_cycle;
    next_cycle := b.curr_cycle;
    if s.is_unbuffered && ready_cycle > next_cycle next_cycle = ready_cycle;   // MicroOpBufferSize > 1
    b.retired_mops += inc_mops;
    dec_rem_issue := inc_mops * tsm_micro_op_factor;
    ms.rem.rem_issue_count -= dec_rem_issue;
    if b.zone_crit_res_idx {
        scaled := b.retired_mops * tsm_micro_op_factor;
        if cast(s64) scaled - cast(s64) b.executed_res_counts[b.zone_crit_res_idx] >= cast(s64) tsm_latency_factor() b.zone_crit_res_idx = 0;
    }
    for k: 0..cast(s64) sc.num_write_proc_res_entries-1 {
        pidx, rel, acq := tsm_wpr(sc, k);
        rc := sb_count_resource(b, pidx, rel, next_cycle, acq);
        if rc > next_cycle next_cycle = rc;
    }
    if s.has_reserved_resource {
        for k: 0..cast(s64) sc.num_write_proc_res_entries-1 {
            pidx, rel, acq := tsm_wpr(sc, k);
            if X86_SCHED_PROC_RESOURCES[pidx].buffer_size == 0 {
                until, inst := sb_next_resource_cycle(b, pidx, rel);
                b.reserved_cycles[inst] = next_cycle;
            }
        }
    }
    // bottom zone: TopLatency = DependentLatency, BotLatency = ExpectedLatency
    if su_get_depth(id) > b.dependent_latency b.dependent_latency = su_get_depth(id);
    if su_get_height(id) > b.expected_latency b.expected_latency = su_get_height(id);
    if next_cycle > b.curr_cycle sb_bump_cycle(b, next_cycle);
    else b.is_resource_limited = check_resource_limit(tsm_latency_factor(), sb_get_critical_count(b), sb_get_scheduled_latency(b), true);
    b.curr_mops += inc_mops;
    if tsm_must_begin_group(s.instr) { next_cycle += 1; sb_bump_cycle(b, next_cycle); }
    while b.curr_mops >= X86_SCHED_MODEL.ISSUE_WIDTH { next_cycle += 1; sb_bump_cycle(b, next_cycle); }
}

sb_release_pending :: (b: *Sched_Boundary) {
    if !b.available.count b.min_ready_cycle = 0xFFFF_FFFF;
    i: s64 = 0;
    e := b.pending.count;
    while i < e {
        id := b.pending[i];
        rc := su(id).bot_ready_cycle;
        if rc < b.min_ready_cycle b.min_ready_cycle = rc;
        if b.available.count >= READY_LIST_LIMIT break;
        sb_release_node(b, id, rc, true, i);
        if e != b.pending.count { i -= 1; e -= 1; }
        i += 1;
    }
    b.check_pending = false;
}

sb_remove_ready :: (b: *Sched_Boundary, id: u32) {
    i := rq_find(*b.available, id);
    if i >= 0 { rq_remove_at(*b.available, i); return; }
    i = rq_find(*b.pending, id);
    if i >= 0 rq_remove_at(*b.pending, i);
}

sb_pick_only_choice :: (b: *Sched_Boundary) -> u32 {
    if b.check_pending sb_release_pending(b);
    i: s64 = 0;
    while i < b.available.count {
        if sb_check_hazard(b, b.available[i]) {
            array_add(*b.pending, b.available[i]);
            rq_remove_at(*b.available, i);
            continue;
        }
        i += 1;
    }
    while !b.available.count {
        sb_bump_cycle(b, b.curr_cycle + 1);
        sb_release_pending(b);
    }
    if b.available.count == 1 return b.available[0];
    return SU_NONE;
}

// ---------------------------------------------------------------- GenericScheduler (bottom-up)
// CandReason, in LLVM's order
CR_NO_CAND :: 0; CR_ONLY1 :: 1; CR_PHYS_REG :: 2; CR_REG_EXCESS :: 3; CR_REG_CRITICAL :: 4; CR_STALL :: 5;
CR_CLUSTER :: 6; CR_WEAK :: 7; CR_REG_MAX :: 8; CR_RESOURCE_REDUCE :: 9; CR_RESOURCE_DEMAND :: 10;
CR_BOT_HEIGHT_REDUCE :: 11; CR_BOT_PATH_REDUCE :: 12; CR_TOP_DEPTH_REDUCE :: 13; CR_TOP_PATH_REDUCE :: 14;
CR_NEXT_DEF_USE :: 15; CR_NODE_ORDER :: 16; CR_FIRST_VALID :: 17;

Sched_Candidate :: struct {
    su: u32 = SU_NONE;
    reason: u8;
    rp_delta: Reg_Pressure_Delta;
    crit_resources: u32;
    demanded_resources: u32;
}

try_less :: (try_val: s64, cand_val: s64, tc: *Sched_Candidate, c: *Sched_Candidate, reason: u8) -> bool {
    if try_val < cand_val { tc.reason = reason; return true; }
    if try_val > cand_val { if c.reason > reason c.reason = reason; return true; }
    return false;
}
try_greater :: (try_val: s64, cand_val: s64, tc: *Sched_Candidate, c: *Sched_Candidate, reason: u8) -> bool {
    if try_val > cand_val { tc.reason = reason; return true; }
    if try_val < cand_val { if c.reason > reason c.reason = reason; return true; }
    return false;
}

try_latency_bot :: (tc: *Sched_Candidate, c: *Sched_Candidate) -> bool {
    if max(su_get_height(tc.su), su_get_height(c.su)) > sb_get_scheduled_latency(*ms.bot) {
        if try_less(su_get_height(tc.su), su_get_height(c.su), tc, c, CR_BOT_HEIGHT_REDUCE) return true;
    }
    if try_greater(su_get_depth(tc.su), su_get_depth(c.su), tc, c, CR_BOT_PATH_REDUCE) return true;
    return false;
}

try_pressure :: (tp: Pressure_Change, cp: Pressure_Change, tc: *Sched_Candidate, c: *Sched_Candidate, reason: u8) -> bool {
    if try_greater(cast(s64) (tp.unit_inc < 0), cast(s64) (cp.unit_inc < 0), tc, c, reason) return true;
    try_pset := pc_pset_or_max(tp);
    cand_pset := pc_pset_or_max(cp);
    if try_pset == cand_pset return try_less(tp.unit_inc, cp.unit_inc, tc, c, reason);
    // getRegPressureSetScore = the set id
    try_rank: s64 = ifx pc_is_valid(tp) then cast(s64) try_pset else 0x7FFF_FFFF;
    cand_rank: s64 = ifx pc_is_valid(cp) then cast(s64) cand_pset else 0x7FFF_FFFF;
    if tp.unit_inc < 0 { t := try_rank; try_rank = cand_rank; cand_rank = t; }
    return try_greater(try_rank, cand_rank, tc, c, reason);
}

// biasPhysReg(SU, isTop = false, BiasPRegsExtra = false)
bias_phys_reg_bot :: (id: u32) -> s64 {
    m := su(id).instr;
    if mi(m).opcode == X86.COPY {
        if ra_is_physical(ra_mo_reg(ra_op(m, 0))) return 1;
        at_boundary := su(id).num_preds_left == 0;
        if ra_is_physical(ra_mo_reg(ra_op(m, 1))) return ifx at_boundary then -1 else 1;
    }
    if mcid_has(mi(m).opcode, MCID.MoveImm) {
        do_bias := true;
        if ra_nops(m) for k: 0..ra_nops(m)-1 {
            o := ra_op(m, k);
            if ra_mo_is_reg(o) && ra_mo_is_def(o) && !ra_is_physical(ra_mo_reg(o)) { do_bias = false; break; }
        }
        if do_bias return 1;
    }
    return 0;
}

gs_init_candidate :: (c: *Sched_Candidate, id: u32) {
    c.su = id;
    if ms.track_pressure {
        c.rp_delta = rpt_get_upward_pressure_delta(*ms.bot_rp_tracker, *su_pressure_diffs[id], ms.region_critical_psets, ms.rp_tracker.max_set_pressure);
    }
}

gs_try_candidate :: (c: *Sched_Candidate, tc: *Sched_Candidate) -> bool {
    if c.su == SU_NONE { tc.reason = CR_FIRST_VALID; return true; }
    if try_greater(bias_phys_reg_bot(tc.su), bias_phys_reg_bot(c.su), tc, c, CR_PHYS_REG) return tc.reason != CR_NO_CAND;
    if ms.track_pressure && try_pressure(tc.rp_delta.excess, c.rp_delta.excess, tc, c, CR_REG_EXCESS) return tc.reason != CR_NO_CAND;
    if ms.track_pressure && try_pressure(tc.rp_delta.critical_max, c.rp_delta.critical_max, tc, c, CR_REG_CRITICAL) return tc.reason != CR_NO_CAND;
    // SameBoundary
    if ms.rem.is_acyclic_latency_limited && !ms.bot.curr_mops && try_latency_bot(tc, c) return tc.reason != CR_NO_CAND;
    if try_less(sb_get_latency_stall_cycles(*ms.bot, tc.su), sb_get_latency_stall_cycles(*ms.bot, c.su), tc, c, CR_STALL) return tc.reason != CR_NO_CAND;
    c_cluster := ms.bot_cluster_id != 0xFFFF_FFFF && ms.bot_cluster_id == su(c.su).parent_cluster_idx;
    t_cluster := ms.bot_cluster_id != 0xFFFF_FFFF && ms.bot_cluster_id == su(tc.su).parent_cluster_idx;
    if try_greater(cast(s64) t_cluster, cast(s64) c_cluster, tc, c, CR_CLUSTER) return tc.reason != CR_NO_CAND;
    if try_less(su(tc.su).weak_succs_left, su(c.su).weak_succs_left, tc, c, CR_WEAK) return tc.reason != CR_NO_CAND;
    if ms.track_pressure && try_pressure(tc.rp_delta.current_max, c.rp_delta.current_max, tc, c, CR_REG_MAX) return tc.reason != CR_NO_CAND;
    // initResourceDelta: the policy has no ReduceResIdx/DemandResIdx bottom-up (pickNode passes NoPolicy)
    if try_less(tc.crit_resources, c.crit_resources, tc, c, CR_RESOURCE_REDUCE) return tc.reason != CR_NO_CAND;
    if try_greater(tc.demanded_resources, c.demanded_resources, tc, c, CR_RESOURCE_DEMAND) return tc.reason != CR_NO_CAND;
    // Policy.ReduceLatency is false with NoPolicy
    if su(tc.su).node_num > su(c.su).node_num { tc.reason = CR_NODE_ORDER; return true; }
    return false;
}

gs_pick_node_from_queue :: (cand: *Sched_Candidate) {
    for id: ms.bot.available {
        tc: Sched_Candidate;
        gs_init_candidate(*tc, id);
        if gs_try_candidate(cand, *tc) cand.* = tc;
    }
}

gs_pick_node :: () -> u32 {
    if ms.current_top == ms.current_bottom return SU_NONE;
    id := sb_pick_only_choice(*ms.bot);
    if id == SU_NONE {
        cand: Sched_Candidate;
        gs_pick_node_from_queue(*cand);
        id = cand.su;
    }
    sb_remove_ready(*ms.bot, id);
    return id;
}

gs_release_bottom_node :: (id: u32) {
    if su(id).is_scheduled return;
    sb_release_node(*ms.bot, id, su(id).bot_ready_cycle, false, 0);
}

// reschedulePhysReg(SU, isTop = false)
gs_reschedule_phys_reg :: (id: u32) {
    insert_pos := ra_mi_next(su(id).instr);
    for d: su(id).succs {
        if d.kind != SD_DATA || !ra_is_physical(d.reg_or_ord) continue;
        if d.su == SU_EXIT || d.su == SU_ENTRY continue;
        dep := su(d.su);
        if dep.preds.count > 1 continue;
        copy := dep.instr;
        if mi(copy).opcode != X86.COPY && !mcid_has(mi(copy).opcode, MCID.MoveImm) continue;
        msched_move_instruction(copy, insert_pos);
    }
}

gs_sched_node :: (id: u32) {
    s := su(id);
    s.bot_ready_cycle = max(s.bot_ready_cycle, ms.bot.curr_cycle);
    ms.bot_cluster_id = s.parent_cluster_idx;
    sb_bump_node(*ms.bot, id);
    if s.has_phys_reg_defs gs_reschedule_phys_reg(id);
}

// ---------------------------------------------------------------- ScheduleDAGMI(Live)
// moveInstruction(MI, InsertPos); insert_pos MI_NONE = BB end
msched_move_instruction :: (m: Mi, insert_pos: Mi) {
    if sd.region_begin == m sd.region_begin = ra_mi_next(m);
    mi_splice_before(m, insert_pos);
    lis_handle_move(m, true);
    if sd.region_begin == insert_pos sd.region_begin = m;
}

msched_release_pred :: (id: u32, pred: S_Dep) {
    p := su(pred.su);
    if sdep_is_weak(pred) { p.weak_succs_left -= 1; return; }
    if p.bot_ready_cycle < su(id).bot_ready_cycle + pred.latency p.bot_ready_cycle = su(id).bot_ready_cycle + pred.latency;
    p.num_succs_left -= 1;
    if p.num_succs_left == 0 && pred.su != SU_ENTRY gs_release_bottom_node(pred.su);
}
msched_release_predecessors :: (id: u32) {
    for d: su(id).preds msched_release_pred(id, d);
}

// priorNonDebug(I, Beg)
prior_non_debug :: (i_in: Mi, beg: Mi) -> Mi {
    i := ifx i_in == MI_NONE then ra_mbb_last(sd.bb) else ra_mi_prev(i_in);
    while i != beg && mi_is_debug_instr(i) i = ra_mi_prev(i);
    return i;
}
next_if_debug :: (i_in: Mi, end: Mi) -> Mi {
    i := i_in;
    while i != end && i != MI_NONE && mi_is_debug_instr(i) i = ra_mi_next(i);
    return i;
}

msched_vreg_uses_of :: (vu: Vreg_Or_Unit) -> *[..] u32 {
    vi := mreg_virt_index(vu);
    if vi >= ms.vreg_uses.count || !ms.vreg_uses[vi].count return null;
    return *ms.vreg_uses[vi];
}
// collectVRegUses
msched_collect_vreg_uses :: (id: u32) {
    m := su(id).instr;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || !ra_mo_reads_reg(o) continue;
        r := ra_mo_reg(o);
        if !ra_is_virtual(r) continue;
        vi := mreg_virt_index(r);
        if vi >= ms.vreg_uses.count {
            if !ms.vreg_uses.allocator.proc { ms.vreg_uses.allocator = context.default_allocator; ms.vreg_uses_touched.allocator = context.default_allocator; }
            old := ms.vreg_uses.count;
            array_resize(*ms.vreg_uses, vi + 1);
            for i: old..ms.vreg_uses.count-1 ms.vreg_uses[i].allocator = context.default_allocator;
        }
        l := *ms.vreg_uses[vi];
        if !l.count array_add(*ms.vreg_uses_touched, vi);
        found := false;
        for l.* if it == id { found = true; break; }
        if !found array_add(l, id);
    }
}

// the RPTracker/PDiffs hook of buildSchedGraph (bottom-up over the region)
rp_build_hook :: (id: u32, m: Mi) {
    ro: Register_Operands;
    ro.uses.allocator = temp; ro.defs.allocator = temp; ro.dead_defs.allocator = temp;
    ro_collect(*ro, m, false);
    pd_add_instruction(id, *ro);
    t := *ms.rp_tracker;
    if t.curr_pos == sd.region_end || t.curr_pos != m rpt_recede_skip_debug_values(t);
    rpt_recede_opers(t, *ro, null);
}

msched_update_pressure_diffs :: (live_uses: [] Vreg_Or_Unit) {
    for vu: live_uses {
        if !mreg_is_virtual(vu) continue;
        li := lis_get_interval(vu);
        v: Vni;
        i := next_if_debug(ms.bot_rp_tracker.curr_pos, MI_NONE);
        if i == MI_NONE v = lr_get_vn_info_before(li, sl_get_mbb_end_idx(sd.bb));
        else v = lq_value_in(lr_query(li, sl_get_instruction_index(i)));
        l := msched_vreg_uses_of(vu);
        if !l continue;
        for id: l.* {
            s := su(id);
            if s.is_scheduled || id == SU_EXIT continue;
            if lq_value_in(lr_query(li, sl_get_instruction_index(s.instr))) == v
                pd_add_pressure_change(*su_pressure_diffs[id], vu, true);
        }
    }
}

msched_update_scheduled_pressure :: (id: u32, new_max: [] u32) {
    pd := *su_pressure_diffs[id];
    crit_idx := 0;
    for i: 0..PDIFF_MAX-1 {
        if !pc_is_valid(pd.c[i]) break;
        ps := pc_pset(pd.c[i]);
        while crit_idx != ms.region_critical_psets.count && pc_pset(ms.region_critical_psets[crit_idx]) < ps crit_idx += 1;
        if crit_idx != ms.region_critical_psets.count && pc_pset(ms.region_critical_psets[crit_idx]) == ps {
            if cast(s32) new_max[ps] > ms.region_critical_psets[crit_idx].unit_inc && new_max[ps] <= 32767
                ms.region_critical_psets[crit_idx].unit_inc = cast(s16) new_max[ps];
        }
    }
}

msched_init_reg_pressure :: () {
    for ms.vreg_uses_touched ms.vreg_uses[it].count = 0;
    ms.vreg_uses_touched.count = 0;
    for i: 0..sd.sus.count-1 msched_collect_vreg_uses(cast(u32) i);
    rpt_init(*ms.bot_rp_tracker, sd.bb, ms.live_region_end, false);
    rpt_close_region(*ms.rp_tracker);
    rpt_add_live_regs(*ms.bot_rp_tracker, ms.rp_tracker.live_out_regs);
    rpt_close_bottom(*ms.bot_rp_tracker);
    rpt_init_live_thru(*ms.bot_rp_tracker, *ms.rp_tracker);
    msched_update_pressure_diffs(ms.rp_tracker.live_out_regs);
    if ms.live_region_end != sd.region_end {
        live_uses: [..] Vreg_Or_Unit; live_uses.allocator = temp;
        rpt_recede(*ms.bot_rp_tracker, *live_uses);
        msched_update_pressure_diffs(live_uses);
    }
    ms.region_critical_psets.count = 0;
    for p, i: ms.rp_tracker.max_set_pressure {
        if p > rp_get_pset_limit(i) array_add(*ms.region_critical_psets, pc_make(cast(u32) i));
    }
}

// ScheduleDAGMILive::computeCyclicCriticalPath
msched_compute_cyclic_critical_path :: () -> u32 {
    if !ra_mbb_is_successor(sd.bb, sd.bb) return 0;
    max_cyc: u32 = 0;
    for vu: ms.rp_tracker.live_out_regs {
        if !mreg_is_virtual(vu) continue;
        li := lis_get_interval(vu);
        def_vni := lr_get_vn_info_before(li, sl_get_mbb_end_idx(sd.bb));
        if def_vni == VNI_NONE continue;
        def_mi := sl_get_instruction_from_index(vni_def(def_vni));
        if def_mi == MI_NONE continue;
        def_su := sd_get_su(def_mi);
        if def_su == SU_NONE continue;
        live_out_height := su_get_height(def_su);
        live_out_depth := su_get_depth(def_su) + su(def_su).latency;
        l := msched_vreg_uses_of(vu);
        if !l continue;
        for id: l.* {
            if id == SU_EXIT continue;
            vin := lq_value_in(lr_query(li, sl_get_instruction_index(su(id).instr)));
            if !vni_is_phi_def(vin) continue;
            cyc: u32 = 0;
            if live_out_depth > su_get_depth(id) cyc = live_out_depth - su_get_depth(id);
            live_in_height := su_get_height(id) + su(def_su).latency;
            if live_in_height > live_out_height { if live_in_height - live_out_height < cyc cyc = live_in_height - live_out_height; }
            else cyc = 0;
            if cyc > max_cyc max_cyc = cyc;
        }
    }
    return max_cyc;
}

gs_check_acyclic_latency :: () {
    r := *ms.rem;
    if r.cyclic_crit_path == 0 || r.cyclic_crit_path >= r.critical_path return;
    iter_count := max(r.cyclic_crit_path * tsm_latency_factor(), r.rem_issue_count);
    acyclic_count := r.critical_path * tsm_latency_factor();
    in_flight := (acyclic_count * r.rem_issue_count + iter_count - 1) / iter_count;
    buffer_limit := cast(u32) X86_SCHED_MODEL.MICRO_OP_BUFFER_SIZE * tsm_micro_op_factor;
    r.is_acyclic_latency_limited = in_flight > buffer_limit;
}

// ScheduleDAGMILive::schedule for the current region
msched_schedule_region :: () {
    // buildDAGWithRegPressure
    if ms.track_pressure {
        rpt_init(*ms.rp_tracker, sd.bb, ms.live_region_end, true);
        if ms.live_region_end != sd.region_end rpt_recede(*ms.rp_tracker);
        sd_build_sched_graph(true);
        msched_init_reg_pressure();
    } else {
        ms.region_critical_psets.count = 0;
        rpt_init(*ms.rp_tracker, sd.bb, ms.live_region_end, true);
        sd_build_sched_graph(false);
    }
    // postProcessDAG: CopyConstrain, then X86 macro fusion
    msched_copy_constrain();
    msched_x86_macro_fusion();
    // findRootsAndBiasEdges
    bot_roots: [..] u32; bot_roots.allocator = temp;
    for i: 0..sd.sus.count-1 {
        su_bias_critical_path(cast(u32) i);
        if !sd.sus[i].num_succs_left array_add(*bot_roots, cast(u32) i);
    }
    su_bias_critical_path(SU_EXIT);
    // SchedImpl->initialize
    sr_init(*ms.rem);
    sb_init(*ms.bot);
    ms.bot_cluster_id = 0xFFFF_FFFF;
    // initQueues
    i := bot_roots.count - 1;
    while i >= 0 { gs_release_bottom_node(bot_roots[i]); i -= 1; }
    msched_release_predecessors(SU_EXIT);
    // registerRoots
    ms.rem.critical_path = su_get_depth(SU_EXIT);
    for id: ms.bot.available if su_get_depth(id) > ms.rem.critical_path ms.rem.critical_path = su_get_depth(id);
    ms.rem.cyclic_crit_path = msched_compute_cyclic_critical_path();
    gs_check_acyclic_latency();
    ms.current_top = next_if_debug(sd.region_begin, sd.region_end);
    ms.current_bottom = sd.region_end;
    while true {
        id := gs_pick_node();
        if id == SU_NONE break;
        msched_schedule_mi(id);
        gs_sched_node(id);
        msched_release_predecessors(id);
        su(id).is_scheduled = true;
    }
}

msched_schedule_mi :: (id: u32) {
    m := su(id).instr;
    prior := prior_non_debug(ms.current_bottom, ms.current_top);
    if prior == m ms.current_bottom = prior;
    else {
        if ms.current_top == m ms.current_top = next_if_debug(ra_mi_next(ms.current_top), prior);
        msched_move_instruction(m, ms.current_bottom);
        ms.current_bottom = m;
        ms.bot_rp_tracker.curr_pos = ms.current_bottom;
    }
    if ms.track_pressure {
        ro: Register_Operands;
        ro.uses.allocator = temp; ro.defs.allocator = temp; ro.dead_defs.allocator = temp;
        ro_collect(*ro, m, false);
        ro_detect_dead_defs(*ro, m);
        if ms.bot_rp_tracker.curr_pos != ms.current_bottom rpt_recede_skip_debug_values(*ms.bot_rp_tracker);
        live_uses: [..] Vreg_Or_Unit; live_uses.allocator = temp;
        rpt_recede_opers(*ms.bot_rp_tracker, *ro, *live_uses);
        msched_update_scheduled_pressure(id, ms.bot_rp_tracker.max_set_pressure);
        msched_update_pressure_diffs(live_uses);
    }
}

// ---------------------------------------------------------------- DAG mutations
// CopyConstrain::apply
msched_copy_constrain :: () {
    first := next_if_debug(sd.region_begin, sd.region_end);
    if first == sd.region_end return;
    begin_idx := sl_get_instruction_index(first);
    end_idx := sl_get_instruction_index(prior_non_debug(sd.region_end, sd.region_begin));
    for i: 0..sd.sus.count-1 {
        if mi(sd.sus[i].instr).opcode != X86.COPY continue;
        cc_constrain_local_copy(cast(u32) i, begin_idx, end_idx);
    }
}

cc_constrain_local_copy :: (copy_su: u32, region_begin_idx: Slot_Index, region_end_idx: Slot_Index) {
    copy := su(copy_su).instr;
    src_op := ra_op(copy, 1);
    src := ra_mo_reg(src_op);
    if !ra_is_virtual(src) || !ra_mo_reads_reg(src_op) return;
    dst_op := ra_op(copy, 0);
    dst := ra_mo_reg(dst_op);
    if !ra_is_virtual(dst) || ra_mo_is_dead(dst_op) return;
    local_reg := src; global_reg := dst;
    local_li := lis_get_interval(local_reg);
    if !lr_is_local(local_li, region_begin_idx, region_end_idx) {
        local_reg = dst; global_reg = src;
        local_li = lis_get_interval(local_reg);
        if !lr_is_local(local_li, region_begin_idx, region_end_idx) return;
    }
    global_li := lis_get_interval(global_reg);
    gs := lr_find(global_li, lr_begin_index(local_li));
    if gs == global_li.segments.count return;
    if seg_contains(global_li.segments[gs], lr_begin_index(local_li)) gs += 1;
    if gs == global_li.segments.count return;
    if gs != 0 {
        if si_is_same_instr(global_li.segments[gs - 1].end, global_li.segments[gs].start) return;
        if si_is_same_instr(global_li.segments[gs - 1].start, lr_begin_index(local_li)) return;
    }
    global_def := sl_get_instruction_from_index(global_li.segments[gs].start);
    if global_def == MI_NONE return;
    global_su := sd_get_su(global_def);
    if global_su == SU_NONE return;
    local_uses: [..] u32; local_uses.allocator = temp;
    last_local_vn := lr_get_vn_info_before(local_li, lr_end_index(local_li));
    last_local_def := sl_get_instruction_from_index(vni_def(last_local_vn));
    last_local_su := sd_get_su(last_local_def);
    for d: su(last_local_su).succs {
        if d.kind != SD_DATA || d.reg_or_ord != local_reg continue;
        if d.su == global_su continue;
        if !sd_can_add_edge(global_su, d.su) return;
        array_add(*local_uses, d.su);
    }
    global_uses: [..] u32; global_uses.allocator = temp;
    first_local_def := sl_get_instruction_from_index(lr_begin_index(local_li));
    first_local_su := sd_get_su(first_local_def);
    for d: su(global_su).preds {
        if d.kind != SD_ANTI || d.reg_or_ord != global_reg continue;
        if d.su == first_local_su continue;
        if !sd_can_add_edge(first_local_su, d.su) return;
        array_add(*global_uses, d.su);
    }
    for lu: local_uses sd_add_edge(global_su, sdep_order(lu, ORD_WEAK));
    for gu: global_uses sd_add_edge(first_local_su, sdep_order(gu, ORD_WEAK));
}

x86_classify_first_macro_fusion :: (opc: u32) -> s32 {   // 0 Test, 1 Cmp, 2 And, 3 AddSub, 4 IncDec, 5 Invalid
    if opc == {
        case X86.TEST16i16; #through; case X86.TEST16mr; #through; case X86.TEST16ri; #through; case X86.TEST16rr; #through;
        case X86.TEST32i32; #through; case X86.TEST32mr; #through; case X86.TEST32ri; #through; case X86.TEST32rr; #through;
        case X86.TEST64i32; #through; case X86.TEST64mr; #through; case X86.TEST64ri32; #through; case X86.TEST64rr; #through;
        case X86.TEST8i8; #through; case X86.TEST8mr; #through; case X86.TEST8ri; #through; case X86.TEST8rr;
            return 0;
        case X86.AND16i16; #through; case X86.AND16ri; #through; case X86.AND16ri8; #through; case X86.AND16rm; #through; case X86.AND16rr; #through;
        case X86.AND32i32; #through; case X86.AND32ri; #through; case X86.AND32ri8; #through; case X86.AND32rm; #through; case X86.AND32rr; #through;
        case X86.AND64i32; #through; case X86.AND64ri32; #through; case X86.AND64ri8; #through; case X86.AND64rm; #through; case X86.AND64rr; #through;
        case X86.AND8i8; #through; case X86.AND8ri; #through; case X86.AND8ri8; #through; case X86.AND8rm; #through; case X86.AND8rr;
            return 2;
        case X86.CMP16i16; #through; case X86.CMP16mr; #through; case X86.CMP16ri; #through; case X86.CMP16ri8; #through; case X86.CMP16rm; #through; case X86.CMP16rr; #through;
        case X86.CMP32i32; #through; case X86.CMP32mr; #through; case X86.CMP32ri; #through; case X86.CMP32ri8; #through; case X86.CMP32rm; #through; case X86.CMP32rr; #through;
        case X86.CMP64i32; #through; case X86.CMP64mr; #through; case X86.CMP64ri32; #through; case X86.CMP64ri8; #through; case X86.CMP64rm; #through; case X86.CMP64rr; #through;
        case X86.CMP8i8; #through; case X86.CMP8mr; #through; case X86.CMP8ri; #through; case X86.CMP8ri8; #through; case X86.CMP8rm; #through; case X86.CMP8rr;
            return 1;
        case X86.ADD16i16; #through; case X86.ADD16ri; #through; case X86.ADD16ri8; #through; case X86.ADD16rm; #through; case X86.ADD16rr; #through;
        case X86.ADD32i32; #through; case X86.ADD32ri; #through; case X86.ADD32ri8; #through; case X86.ADD32rm; #through; case X86.ADD32rr; #through;
        case X86.ADD64i32; #through; case X86.ADD64ri32; #through; case X86.ADD64ri8; #through; case X86.ADD64rm; #through; case X86.ADD64rr; #through;
        case X86.ADD8i8; #through; case X86.ADD8ri; #through; case X86.ADD8ri8; #through; case X86.ADD8rm; #through; case X86.ADD8rr; #through;
        case X86.SUB16i16; #through; case X86.SUB16ri; #through; case X86.SUB16ri8; #through; case X86.SUB16rm; #through; case X86.SUB16rr; #through;
        case X86.SUB32i32; #through; case X86.SUB32ri; #through; case X86.SUB32ri8; #through; case X86.SUB32rm; #through; case X86.SUB32rr; #through;
        case X86.SUB64i32; #through; case X86.SUB64ri32; #through; case X86.SUB64ri8; #through; case X86.SUB64rm; #through; case X86.SUB64rr; #through;
        case X86.SUB8i8; #through; case X86.SUB8ri; #through; case X86.SUB8ri8; #through; case X86.SUB8rm; #through; case X86.SUB8rr;
            return 3;
        case X86.INC16r; #through; case X86.INC16r_alt; #through; case X86.INC32r; #through; case X86.INC32r_alt; #through; case X86.INC64r; #through; case X86.INC8r; #through;
        case X86.DEC16r; #through; case X86.DEC16r_alt; #through; case X86.DEC32r; #through; case X86.DEC32r_alt; #through; case X86.DEC64r; #through; case X86.DEC8r;
            return 4;
    }
    return 5;
}
// classifySecond: 0 AB, 1 ELG, 2 SPO, 3 Invalid
x86_classify_second_macro_fusion :: (m: Mi) -> s32 {
    if mi(m).opcode != X86.JCC_1 return 3;
    cc := ra_mo_imm(ra_op(m, ra_nops(m) - 2));
    if ra_nops(m) for k: 0..ra_nops(m)-1 { o := ra_op(m, k); if mfn.operands[o].kind == .IMMEDIATE { cc = ra_mo_imm(o); break; } }
    if cc == X86.COND_E || cc == X86.COND_NE || cc == X86.COND_L || cc == X86.COND_LE || cc == X86.COND_G || cc == X86.COND_GE return 1;
    if cc == X86.COND_B || cc == X86.COND_BE || cc == X86.COND_A || cc == X86.COND_AE return 0;
    if cc == X86.COND_S || cc == X86.COND_NS || cc == X86.COND_P || cc == X86.COND_NP || cc == X86.COND_O || cc == X86.COND_NO return 2;
    return 3;
}
x86_should_schedule_adjacent :: (first: Mi, second: Mi) -> bool {
    kind2 := x86_classify_second_macro_fusion(second);
    if kind2 == 3 return false;
    if first == MI_NONE return true;
    k1 := x86_classify_first_macro_fusion(mi(first).opcode);
    if k1 == 0 || k1 == 2 return true;
    if k1 == 1 || k1 == 3 return kind2 == 0 || kind2 == 1;
    if k1 == 4 return kind2 == 1;
    return false;
}

su_is_clustered :: (id: u32) -> bool {
    for su(id).preds if sdep_is_cluster(it) return true;
    for su(id).succs if sdep_is_cluster(it) return true;
    return false;
}

// fuseInstructionPair(DAG, FirstSU, SecondSU)
msched_fuse_instruction_pair :: (first: u32, second: u32) -> bool {
    if su_is_clustered(first) || su_is_clustered(second) return false;
    if !sd_add_edge(second, sdep_order(first, ORD_CLUSTER)) return false;
    idx := cast(u32) sd.clusters;
    sd.clusters += 1;
    su(first).parent_cluster_idx = idx;
    su(second).parent_cluster_idx = idx;
    for *d: su(first).succs if d.su == second d.latency = 0;
    for *d: su(second).preds if d.su == first d.latency = 0;
    is_hazard :: (d: S_Dep) -> bool { return d.kind == SD_ANTI || d.kind == SD_OUTPUT; }
    if second != SU_EXIT {
        succs: [..] S_Dep; succs.allocator = temp;
        for su(first).succs array_add(*succs, it);
        for d: succs {
            if sdep_is_weak(d) || is_hazard(d) || d.su == SU_EXIT || d.su == second || su_is_pred(d.su, second) continue;
            sd_add_edge(d.su, sdep_order(second, ORD_ARTIFICIAL));
        }
    }
    if first != SU_ENTRY {
        preds: [..] S_Dep; preds.allocator = temp;
        for su(second).preds array_add(*preds, it);
        for d: preds {
            if sdep_is_weak(d) || is_hazard(d) || first == d.su || su_is_succ(first, d.su) continue;
            sd_add_edge(first, sdep_order(d.su, ORD_ARTIFICIAL));
        }
        if second == SU_EXIT {
            for i: 0..sd.sus.count-1 if sd.sus[i].succs.count == 0 sd_add_edge(first, sdep_order(cast(u32) i, ORD_ARTIFICIAL));
        }
    }
    return true;
}

// MacroFusion::apply with BranchOnly: only the region's exit instruction is an anchor
msched_x86_macro_fusion :: () {
    if sd.exit.instr == MI_NONE return;
    anchor := sd.exit.instr;
    if !x86_should_schedule_adjacent(MI_NONE, anchor) return;
    preds: [..] S_Dep; preds.allocator = temp;
    for sd.exit.preds array_add(*preds, it);
    for d: preds {
        if d.kind != SD_DATA continue;
        if d.su == SU_ENTRY || d.su == SU_EXIT continue;
        dep_mi := su(d.su).instr;
        // hasLessThanNumFused(DepSU, 2): no cluster predecessor
        has_cluster_pred := false;
        for su(d.su).preds if sdep_is_cluster(it) has_cluster_pred = true;
        if has_cluster_pred || !x86_should_schedule_adjacent(dep_mi, anchor) continue;
        if msched_fuse_instruction_pair(d.su, SU_EXIT) return;
    }
}

// ---------------------------------------------------------------- the driver (MachineSchedulerBase::scheduleRegions)
x86_is_scheduling_boundary :: (m: Mi) -> bool {
    opc := mi(m).opcode;
    if opc == X86.ENDBR64 || opc == X86.ENDBR32 return true;
    if mi(m).flags & (MIF_FRAME_SETUP | MIF_FRAME_DESTROY) return true;
    if mi_is_terminator(m) || mi_is_position(m) return true;
    if opc == X86.INLINEASM_BR return true;
    // MI.modifiesRegister(RSP, TRI)
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_regmask(o) && ra_regmask_clobbers(o, X86.RSP) return true;
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_is_physical(ra_mo_reg(o)) && x86_regs_overlap(ra_mo_reg(o), X86.RSP) return true;
    }
    return false;
}
sched_is_boundary :: (m: Mi) -> bool {
    return mi_is_call(m) || x86_is_scheduling_boundary(m) || mi(m).opcode == X86.FAKE_USE;
}

Sched_Region :: struct { begin: Mi; end: Mi; num: u32; }

msched_get_regions :: (b: Mbb, out: *[..] Sched_Region) {
    region_end := MI_NONE;   // MBB->end()
    first := ra_mbb_first(b);
    i: Mi;
    while region_end != first {
        prev_of_end := ifx region_end == MI_NONE then ra_mbb_last(b) else ra_mi_prev(region_end);
        if region_end != MI_NONE || sched_is_boundary(prev_of_end) region_end = prev_of_end;
        n: u32 = 0;
        i = region_end;
        while i != first {
            p := ifx i == MI_NONE then ra_mbb_last(b) else ra_mi_prev(i);
            if sched_is_boundary(p) break;
            if !sl_is_debug_or_pseudo(p) n += 1;
            i = p;
        }
        if n != 0 array_add(out, .{i, region_end, n});
        region_end = i;
    }
}

// MachineScheduler::run (the pre-RA machine scheduler over every block); LiveIntervals must be current
ra_machine_scheduler_run :: () {
    if ra_mf_first_block() == MBB_NONE return;
    tsm_init();
    n_int_regs := rc_num_allocatable_regs_order(X86.GR64RegClassID);
    b := ra_mf_first_block();
    while b != MBB_NONE {
        defer b = ra_mbb_next(b);
        if ra_mbb_first(b) == MI_NONE continue;
        sd.bb = b;
        regions: [..] Sched_Region; regions.allocator = temp;
        msched_get_regions(b, *regions);
        for r: regions {
            sd.region_begin = r.begin;
            sd.region_end = r.end;
            sd.num_region_instrs = r.num;
            // shouldScheduleSingleMIRegions: false
            if r.begin == r.end || ra_mi_next(r.begin) == r.end continue;
            // initPolicy
            ms.track_pressure = r.num > n_int_regs / 2;
            ms.live_region_end = ifx r.end == MI_NONE then MI_NONE else ra_mi_next(r.end);
            mark := ptemp_get_mark();
            msched_schedule_region();
            ptemp_set_mark(mark);
        }
    }
    sd_reset();
}
