// The machine scheduler's DAG: TargetSchedModel (llvm/lib/CodeGen/TargetSchedule.cpp + MCSchedule.cpp over the
// generated SandyBridgeModel tables of cgt_x86_sched_model.jai), SUnit/SDep (llvm/lib/CodeGen/ScheduleDAG.cpp,
// include/llvm/CodeGen/ScheduleDAG.h) and ScheduleDAGInstrs::buildSchedGraph (llvm/lib/CodeGen/ScheduleDAGInstrs.cpp).
// Lane masks are not tracked (X86 has no subregister liveness: TrackLaneMasks = false). No alias analysis
// (X86Subtarget::useAA is false); memory dependencies are built like LLVM's without AA, with
// getUnderlyingObjectsForInstr reduced to "unknown" (every memory op chains through the may-alias lists; a
// conservative superset of LLVM's edges).

// ---------------------------------------------------------------- TargetSchedModel
TSM_RESOURCE_FACTORS: [X86_SCHED_NUM_PROC_RESOURCES] u32;
tsm_resource_lcm: u32;
tsm_micro_op_factor: u32;
tsm_initialized := false;

tsm_gcd :: (a_in: u32, b_in: u32) -> u32 { a := a_in; b := b_in; while b { t := a % b; a = b; b = t; } return a; }

tsm_init :: () {
    if tsm_initialized return;
    lcm: u32 = X86_SCHED_MODEL.ISSUE_WIDTH;
    for i: 0..X86_SCHED_MODEL.NUM_PROC_RESOURCES-1 {
        n := X86_SCHED_PROC_RESOURCES[i].num_units;
        if n > 0 lcm = lcm / tsm_gcd(lcm, n) * n;
    }
    tsm_resource_lcm = lcm;
    tsm_micro_op_factor = lcm / X86_SCHED_MODEL.ISSUE_WIDTH;
    for i: 0..X86_SCHED_MODEL.NUM_PROC_RESOURCES-1 {
        n := X86_SCHED_PROC_RESOURCES[i].num_units;
        TSM_RESOURCE_FACTORS[i] = ifx n then lcm / n else 0;
    }
    tsm_initialized = true;
}
tsm_latency_factor :: inline () -> u32 { return tsm_resource_lcm; }
tsm_resource_factor :: inline (pidx: u32) -> u32 { return TSM_RESOURCE_FACTORS[pidx]; }

sc_is_valid :: inline (sc: *Mc_Sched_Class_Desc) -> bool { return sc.num_micro_ops != X86_SCHED_MODEL.INVALID_NUM_MICRO_OPS; }
sc_is_variant :: inline (sc: *Mc_Sched_Class_Desc) -> bool { return sc.num_micro_ops == X86_SCHED_MODEL.VARIANT_NUM_MICRO_OPS; }

// resolveSchedClass(MI): the class id
tsm_resolve_sched_class :: (m: Mi) -> u32 {
    c := mcid_sched_class(mi(m).opcode);
    if !sc_is_valid(*X86_SCHED_CLASSES[c]) return c;
    n := 0;
    while sc_is_variant(*X86_SCHED_CLASSES[c]) {
        c = x86_resolve_sched_class(c, m);
        n += 1;
        if n > 6 ra_fatal("sched model: variant classes nested too deep");
    }
    return c;
}
tsm_sc :: inline (c: u32) -> *Mc_Sched_Class_Desc { return *X86_SCHED_CLASSES[c]; }

mi_is_transient :: (m: Mi) -> bool {
    opc := mi(m).opcode;
    if opc == X86.PHI || opc == X86.COPY || opc == X86.INSERT_SUBREG || opc == X86.SUBREG_TO_REG || opc == X86.REG_SEQUENCE return true;
    return mcid_is_meta(opc);
}

tsm_get_num_micro_ops :: (m: Mi, sc_id: u32 = 0xFFFF_FFFF) -> u32 {
    c := ifx sc_id == 0xFFFF_FFFF then tsm_resolve_sched_class(m) else sc_id;
    sc := tsm_sc(c);
    if sc_is_valid(sc) return sc.num_micro_ops;
    return ifx mi_is_transient(m) then cast(u32) 0 else 1;
}
tsm_must_begin_group :: (m: Mi) -> bool { sc := tsm_sc(tsm_resolve_sched_class(m)); return sc_is_valid(sc) && sc.begin_group; }
tsm_must_end_group :: (m: Mi) -> bool { sc := tsm_sc(tsm_resolve_sched_class(m)); return sc_is_valid(sc) && sc.end_group; }

cap_latency :: inline (c: s32) -> u32 { return ifx c >= 0 then cast(u32) c else 1000; }

// MCSchedModel::computeInstrLatency(STI, SCDesc)
tsm_sc_instr_latency :: (sc: *Mc_Sched_Class_Desc) -> s32 {
    lat: s32 = 0;
    for d: 0..cast(s64) sc.num_write_latency_entries-1 {
        cyc := X86_WRITE_LATENCY[(cast(s64) sc.write_latency_idx + d) * 2];
        if cyc < 0 return cyc;
        lat = max(lat, cyc);
    }
    return lat;
}

// x86_is_high_latency_def: ms_licm.jai
// TargetInstrInfo::defaultDefLatency
tii_default_def_latency :: (m: Mi) -> u32 {
    if mi_is_transient(m) return 0;
    if mi_may_load(m) return X86_SCHED_MODEL.LOAD_LATENCY;
    if tii_is_high_latency_def(mi(m).opcode) return X86_SCHED_MODEL.HIGH_LATENCY;
    return 1;
}
// X86InstrInfo::isHighLatencyDef is a switch on the opcode: x86_is_high_latency_def's answer (prefix matches on the
// opcode name) memoized per opcode (0 = not yet computed, 1 = no, 2 = yes).
tii_high_latency_memo: [X86.INSTRUCTION_LIST_END] u8;
tii_is_high_latency_def :: (opc: u32) -> bool {
    v := tii_high_latency_memo[opc];
    if !v { v = ifx x86_is_high_latency_def(opc) then cast(u8) 2 else 1; tii_high_latency_memo[opc] = v; }
    return v == 2;
}

tsm_compute_instr_latency :: (m: Mi) -> u32 {
    sc := tsm_sc(tsm_resolve_sched_class(m));
    if sc_is_valid(sc) return cap_latency(tsm_sc_instr_latency(sc));
    return tii_default_def_latency(m);
}

tsm_find_def_idx :: (m: Mi, def_oper: u32) -> u32 {
    n: u32 = 0;
    for k: 0..cast(s64) def_oper-1 { o := ra_op(m, cast(u32) k); if ra_mo_is_reg(o) && ra_mo_is_def(o) n += 1; }
    return n;
}
tsm_find_use_idx :: (m: Mi, use_oper: u32) -> u32 {
    n: u32 = 0;
    for k: 0..cast(s64) use_oper-1 { o := ra_op(m, cast(u32) k); if ra_mo_is_reg(o) && ra_mo_reads_reg(o) && !ra_mo_is_def(o) n += 1; }
    return n;
}
tsm_read_advance_cycles :: (sc: *Mc_Sched_Class_Desc, use_idx: u32, write_res_id: s32) -> s32 {
    for k: 0..cast(s64) sc.num_read_advance_entries-1 {
        base := (cast(s64) sc.read_advance_idx + k) * 3;
        ui := cast(u32) X86_READ_ADVANCE[base];
        wid := X86_READ_ADVANCE[base + 1];
        cyc := X86_READ_ADVANCE[base + 2];
        if ui < use_idx continue;
        if ui > use_idx break;
        if !wid || wid == write_res_id return cyc;
    }
    return 0;
}

// computeOperandLatency(DefMI, DefOperIdx, UseMI, UseOperIdx); use_mi = MI_NONE for none
tsm_compute_operand_latency :: (def_mi: Mi, def_oper: u32, use_mi: Mi, use_oper: s64) -> u32 {
    default_def_latency := tii_default_def_latency(def_mi);
    sc := tsm_sc(tsm_resolve_sched_class(def_mi));
    def_idx := tsm_find_def_idx(def_mi, def_oper);
    if def_idx < sc.num_write_latency_entries {
        base := (cast(s64) sc.write_latency_idx + def_idx) * 2;
        write_id := X86_WRITE_LATENCY[base + 1];
        latency := cap_latency(X86_WRITE_LATENCY[base]);
        if use_mi == MI_NONE return latency;
        use_sc := tsm_sc(tsm_resolve_sched_class(use_mi));
        if use_sc.num_read_advance_entries == 0 return latency;
        use_idx := tsm_find_use_idx(use_mi, cast(u32) use_oper);
        adv := tsm_read_advance_cycles(use_sc, use_idx, write_id);
        if adv > 0 && cast(u32) adv > latency return 0;
        return cast(u32) (cast(s64) latency - adv);
    }
    return ifx mi_is_transient(def_mi) then cast(u32) 0 else default_def_latency;
}

// computeOutputLatency(DefMI, DefOperIdx, DepMI): out of order model -> 0 unless an unbuffered resource is used
tsm_compute_output_latency :: (def_mi: Mi, def_oper: u32, dep_mi: Mi) -> u32 {
    sc := tsm_sc(tsm_resolve_sched_class(def_mi));
    if sc_is_valid(sc) {
        for k: 0..cast(s64) sc.num_write_proc_res_entries-1 {
            pidx := X86_WRITE_PROC_RES[(cast(s64) sc.write_proc_res_idx + k) * 3];
            if X86_SCHED_PROC_RESOURCES[pidx].buffer_size == 0 return 1;
        }
    }
    return 0;
}

// write-proc-res entries of a class: (proc resource idx, release at cycle, acquire at cycle)
tsm_wpr :: inline (sc: *Mc_Sched_Class_Desc, k: s64) -> pidx: u32, release: u32, acquire: u32 {
    base := (cast(s64) sc.write_proc_res_idx + k) * 3;
    return cast(u32) X86_WRITE_PROC_RES[base], cast(u32) X86_WRITE_PROC_RES[base + 1], cast(u32) X86_WRITE_PROC_RES[base + 2];
}

// ---------------------------------------------------------------- SUnit / SDep
SD_DATA :: 0; SD_ANTI :: 1; SD_OUTPUT :: 2; SD_ORDER :: 3;
// SDep::OrderKind
ORD_BARRIER :: 0; ORD_MAY_ALIAS_MEM :: 1; ORD_MUST_ALIAS_MEM :: 2; ORD_ARTIFICIAL :: 3; ORD_WEAK :: 4; ORD_CLUSTER :: 5;

SU_ENTRY :: cast(u32) 0xFFFF_FFF0;
SU_EXIT  :: cast(u32) 0xFFFF_FFF1;
SU_NONE  :: cast(u32) 0xFFFF_FFFF;

S_Dep :: struct {
    su: u32;            // the other end
    kind: u8;
    reg_or_ord: u32;    // Data/Anti/Output: register; Order: ORD_*
    latency: u32;
}
sdep_make :: (su: u32, kind: u8, reg: u32 = 0) -> S_Dep {
    d: S_Dep; d.su = su; d.kind = kind; d.reg_or_ord = reg;
    d.latency = ifx kind == SD_DATA then cast(u32) 1 else 0;   // SDep(SU, Kind, Reg): data edges default to latency 1
    return d;
}
sdep_order :: (su: u32, ord: u32) -> S_Dep {
    d: S_Dep; d.su = su; d.kind = SD_ORDER; d.reg_or_ord = ord;
    d.latency = 0;
    return d;
}
sdep_is_weak :: inline (d: S_Dep) -> bool { return d.kind == SD_ORDER && d.reg_or_ord >= ORD_WEAK; }
sdep_is_artificial :: inline (d: S_Dep) -> bool { return d.kind == SD_ORDER && d.reg_or_ord == ORD_ARTIFICIAL; }
sdep_is_cluster :: inline (d: S_Dep) -> bool { return d.kind == SD_ORDER && d.reg_or_ord == ORD_CLUSTER; }
sdep_overlaps :: (a: S_Dep, b: S_Dep) -> bool {
    if a.su != b.su || a.kind != b.kind return false;
    return a.reg_or_ord == b.reg_or_ord;
}
sdep_eq :: (a: S_Dep, b: S_Dep) -> bool { return sdep_overlaps(a, b) && a.latency == b.latency; }

S_Unit :: struct {
    instr: Mi = MI_NONE;
    node_num: u32;
    preds: [..] S_Dep;
    succs: [..] S_Dep;
    num_preds, num_succs, num_preds_left, num_succs_left, weak_preds_left, weak_succs_left: u32;
    latency: u32;
    depth, height: u32;
    top_ready_cycle, bot_ready_cycle: u32;
    parent_cluster_idx: u32 = 0xFFFF_FFFF;
    sched_class: u32;
    is_call, is_commutable, has_phys_reg_uses, has_phys_reg_defs: bool;
    is_scheduled, is_depth_current, is_height_current: bool;
    is_unbuffered, has_reserved_resource: bool;
}

Sched_Dag :: struct {
    sus: [..] S_Unit;
    entry: S_Unit;
    exit: S_Unit;
    mi_su: [..] u32;    // MISUnitMap, dense by Mi (SU_NONE = none); entries reset through `sus` in sd_reset
    bb: Mbb;
    region_begin: Mi;   // first instruction
    region_end: Mi;     // MI_NONE = BB->end()
    num_region_instrs: u32;
    first_dbg_value: Mi = MI_NONE;
    clusters: s64;      // number of clusters created (ParentClusterIdx ids)
}

sd: Sched_Dag;

su :: inline (id: u32) -> *S_Unit {
    if id == SU_ENTRY return *sd.entry;
    if id == SU_EXIT return *sd.exit;
    return *sd.sus[id];
}

su_get_depth :: (id: u32) -> u32 { s := su(id); if !s.is_depth_current su_compute_depth(id); return s.depth; }
su_get_height :: (id: u32) -> u32 { s := su(id); if !s.is_height_current su_compute_height(id); return s.height; }

su_set_depth_dirty :: (id: u32) {
    if !su(id).is_depth_current return;
    work: [..] u32; work.allocator = temp;
    array_add(*work, id);
    while work.count {
        s := su(pop(*work));
        s.is_depth_current = false;
        for d: s.succs if su(d.su).is_depth_current array_add(*work, d.su);
    }
}
su_set_height_dirty :: (id: u32) {
    if !su(id).is_height_current return;
    work: [..] u32; work.allocator = temp;
    array_add(*work, id);
    while work.count {
        s := su(pop(*work));
        s.is_height_current = false;
        for d: s.preds if su(d.su).is_height_current array_add(*work, d.su);
    }
}
su_compute_depth :: (id: u32) {
    work: [..] u32; work.allocator = temp;
    array_add(*work, id);
    while work.count {
        cur := work[work.count - 1];
        c := su(cur);
        descended := false;
        for d: c.preds if !su(d.su).is_depth_current { array_add(*work, d.su); descended = true; break; }
        if descended continue;
        work.count -= 1;
        m: u32 = 0;
        for d: c.preds m = max(m, su(d.su).depth + d.latency);
        c.depth = m;
        c.is_depth_current = true;
    }
}
su_compute_height :: (id: u32) {
    work: [..] u32; work.allocator = temp;
    array_add(*work, id);
    while work.count {
        cur := work[work.count - 1];
        c := su(cur);
        descended := false;
        for d: c.succs if !su(d.su).is_height_current { array_add(*work, d.su); descended = true; break; }
        if descended continue;
        work.count -= 1;
        m: u32 = 0;
        for d: c.succs m = max(m, su(d.su).height + d.latency);
        c.height = m;
        c.is_height_current = true;
    }
}

// SUnit::addPred(D, Required)
su_add_pred :: (id: u32, dep: S_Dep, required := true) -> bool {
    this := su(id);
    for *pd: this.preds {
        if !required && pd.su == dep.su return false;
        if sdep_overlaps(pd.*, dep) {
            if pd.latency < dep.latency {
                fwd := pd.*; fwd.su = id;
                for *sd2: su(pd.su).succs if sdep_eq(sd2.*, fwd) { sd2.latency = dep.latency; break; }
                pd.latency = dep.latency;
                su_set_depth_dirty(id);
                su_set_height_dirty(dep.su);
            }
            return false;
        }
    }
    p := dep; p.su = id;
    n := su(dep.su);
    if dep.kind == SD_DATA { this.num_preds += 1; n.num_succs += 1; }
    if !n.is_scheduled { if sdep_is_weak(dep) this.weak_preds_left += 1; else this.num_preds_left += 1; }
    if !this.is_scheduled { if sdep_is_weak(dep) n.weak_succs_left += 1; else n.num_succs_left += 1; }
    array_add(*this.preds, dep);
    array_add(*n.succs, p);
    su_set_depth_dirty(id);
    su_set_height_dirty(dep.su);
    return true;
}
// SUnit::addPredBarrier
su_add_pred_barrier :: (id: u32, other: u32) -> bool {
    d := sdep_order(other, ORD_BARRIER);
    d.latency = ifx mi_may_store(su(other).instr) && mi_may_load(su(id).instr) then cast(u32) 1 else 0;
    return su_add_pred(id, d);
}

su_is_pred :: (id: u32, n: u32) -> bool { for su(id).preds if it.su == n return true; return false; }
su_is_succ :: (id: u32, n: u32) -> bool { for su(id).succs if it.su == n return true; return false; }
su_is_top_ready :: inline (id: u32) -> bool { s := su(id); return s.num_preds_left == 0; }
su_is_bottom_ready :: inline (id: u32) -> bool { s := su(id); return s.num_succs_left == 0; }

// SUnit::biasCriticalPath
su_bias_critical_path :: (id: u32) {
    s := su(id);
    if s.num_preds < 2 return;
    best := 0;
    max_depth := su_get_depth(s.preds[0].su);
    for i: 1..s.preds.count-1 {
        if s.preds[i].kind == SD_DATA && su_get_depth(s.preds[i].su) > max_depth {
            max_depth = su_get_depth(s.preds[i].su);
            best = i;
        }
    }
    if best != 0 { t := s.preds[0]; s.preds[0] = s.preds[best]; s.preds[best] = t; }
}

// ScheduleDAGTopologicalSort::IsReachable(SU, TargetSU): SU reachable from TargetSU through successor edges
sd_is_reachable :: (target_su: u32, from: u32) -> bool {
    if target_su == from return true;
    visited: [..] bool; visited.allocator = temp; array_resize(*visited, sd.sus.count + 2);
    vidx :: (id: u32) -> s64 { if id == SU_ENTRY return sd.sus.count; if id == SU_EXIT return sd.sus.count + 1; return id; }
    work: [..] u32; work.allocator = temp;
    array_add(*work, from);
    visited[vidx(from)] = true;
    while work.count {
        x := pop(*work);
        for d: su(x).succs {
            if d.su == target_su return true;
            if !visited[vidx(d.su)] { visited[vidx(d.su)] = true; array_add(*work, d.su); }
        }
    }
    return false;
}
// ScheduleDAGInstrs::canAddEdge / addEdge
sd_can_add_edge :: (succ: u32, pred: u32) -> bool { return succ == SU_EXIT || !sd_is_reachable(pred, succ); }
sd_add_edge :: (succ: u32, pred_dep: S_Dep) -> bool {
    if succ != SU_EXIT {
        if sd_is_reachable(pred_dep.su, succ) return false;
    }
    su_add_pred(succ, pred_dep, !sdep_is_artificial(pred_dep));
    return true;
}

// ---------------------------------------------------------------- buildSchedGraph
Phys_Reg_SU_Oper :: struct { su: u32; op_idx: s32; }
V_Reg_SU :: struct { su: u32; op_idx: u32; }

Build_State :: struct {
    barrier_chain: u32 = SU_NONE;
    stores, loads, non_alias_stores, non_alias_loads: Value_2_SUs_Map;
    fp_exceptions: [..] u32;
    mem_ops_processed: u32;
}

// Value2SUsMap: a MapVector from underlying object to SU list (keys in insertion order)
SCHED_UNKNOWN_VALUE :: cast(u64) 0xFFFF_FFFF_FFFF_FFFF;
Value_2_SUs_Map :: struct {
    keys: [..] u64;
    lists: [..] [..] u32;
    true_mem_order_latency: u32;
    num_nodes: s64;
}
v2s_find :: (m: *Value_2_SUs_Map, v: u64) -> s64 { for m.keys if it == v return it_index; return -1; }
v2s_insert :: (m: *Value_2_SUs_Map, id: u32, v: u64) {
    i := v2s_find(m, v);
    if i < 0 { array_add(*m.keys, v); l: [..] u32; l.allocator = temp; array_add(*m.lists, l); i = m.keys.count - 1; }
    array_add(*m.lists[i], id);
    m.num_nodes += 1;
}
v2s_clear :: (m: *Value_2_SUs_Map) { m.keys.count = 0; m.lists.count = 0; m.num_nodes = 0; }

// an underlying object: (key, may_alias); keys: IR value id, or PSV kind << 40 | frame index
Underlying_Object :: struct { key: u64; may_alias: bool; }
PSV_KEY_FIXED_STACK :: cast(u64) 1 << 40;
PSV_KEY_OTHER :: cast(u64) 2 << 40;

// getUnderlyingObjectsForCodeGen
sd_underlying_objects_for_codegen :: (v: Value_Id, out: *[..] Underlying_Object) -> bool {
    visited: [..] Value_Id; visited.allocator = temp;
    work: [..] Value_Id; work.allocator = temp;
    array_add(*work, v);
    while work.count {
        x := pop(*work);
        objs: [..] Value_Id; objs.allocator = temp;
        get_underlying_objects(x, *objs);
        for o: objs {
            seen := false;
            for visited if it == o { seen = true; break; }
            if seen continue;
            array_add(*visited, o);
            // IntToPtr: getUnderlyingObjectFromInt is not ported (treated as unidentified)
            if !is_identified_object(o) { out.count = 0; return false; }
            array_add(out, .{cast(u64) o, true});
        }
    }
    return true;
}

// getUnderlyingObjectsForInstr
sd_underlying_objects_for_instr :: (m: Mi, out: *[..] Underlying_Object) -> bool {
    for id: mi(m).mem_ops {
        mmo := *mfn.mem_operands[id];
        if mmo.flags & MMO_VOLATILE || mmo.ordering != 0 { out.count = 0; return false; }
        if mmo.ptr_kind == .IR_VALUE {
            if mmo.ptr_value == NONE { out.count = 0; return false; }
            if !sd_underlying_objects_for_codegen(mmo.ptr_value, out) { out.count = 0; return false; }
        } else if mmo.ptr_kind == .NONE {
            out.count = 0; return false;
        } else {
            if mfn.frame.has_tail_call { out.count = 0; return false; }
            k := mmo.ptr_kind;
            if k == .FIXED_STACK {
                fo := mfi_object(mmo.ptr_fi);
                if fo.is_aliased { out.count = 0; return false; }
                array_add(out, .{PSV_KEY_FIXED_STACK | cast(u64) cast,trunc(u32) mmo.ptr_fi, !fo.is_immutable});
            } else if k == .GOT || k == .CONSTANT_POOL || k == .JUMP_TABLE {
                array_add(out, .{PSV_KEY_OTHER | cast(u64) k, false});
            } else {
                out.count = 0; return false;   // Stack, GlobalValueCallEntry, ExternalSymbolCallEntry: aliased
            }
        }
    }
    return true;
}

// MemOperandsHaveAlias (no AA)
sd_mem_operands_have_alias :: (a: *Mach_Mem_Operand, b: *Mach_Mem_Operand) -> bool {
    same := a.ptr_kind == .IR_VALUE && b.ptr_kind == .IR_VALUE && a.ptr_value != NONE && a.ptr_value == b.ptr_value;
    if !same {
        psv_a := a.ptr_kind != .IR_VALUE && a.ptr_kind != .NONE;
        psv_b := b.ptr_kind != .IR_VALUE && b.ptr_kind != .NONE;
        if psv_a && b.ptr_kind == .IR_VALUE && !sd_psv_may_alias(a) return false;
        if psv_b && a.ptr_kind == .IR_VALUE && !sd_psv_may_alias(b) return false;
        if psv_a && psv_b && sd_psv_same(a, b) same = true;
    }
    if same {
        if a.size_unknown || b.size_unknown || a.mem_ty.kind == .INVALID || b.mem_ty.kind == .INVALID return true;
        wa := llt_size_in_bytes(a.mem_ty); wb := llt_size_in_bytes(b.mem_ty);
        min_off := min(a.offset, b.offset);
        max_off := max(a.offset, b.offset);
        low := ifx min_off == a.offset then wa else wb;
        return min_off + low > max_off;
    }
    return true;
}
sd_psv_may_alias :: (m: *Mach_Mem_Operand) -> bool {
    if m.ptr_kind == .GOT || m.ptr_kind == .CONSTANT_POOL || m.ptr_kind == .JUMP_TABLE return false;
    if m.ptr_kind == .FIXED_STACK return !mfi_object(m.ptr_fi).is_immutable;
    return true;
}
sd_psv_same :: (a: *Mach_Mem_Operand, b: *Mach_Mem_Operand) -> bool {
    if a.ptr_kind != b.ptr_kind return false;
    if a.ptr_kind == .FIXED_STACK return a.ptr_fi == b.ptr_fi;
    if a.ptr_kind == .EXTERNAL_SYMBOL_CALL_ENTRY return a.ptr_sym == b.ptr_sym;
    if a.ptr_kind == .GLOBAL_VALUE_CALL_ENTRY return a.ptr_value == b.ptr_value;
    return true;
}
llt_size_in_bytes :: (t: Llt) -> s64 {
    bits: s64 = t.bits;
    if t.kind == .VECTOR_SCALAR || t.kind == .VECTOR_POINTER bits *= t.elems;
    return (bits + 7) / 8;
}

// the pred / succ arrays of the SUnits, kept (emptied) for the next region's SUnit with the same NodeNum
sd_su_edge_pool: [..] struct { preds: [..] S_Dep; succs: [..] S_Dep; };
sd_reset :: () {
    if sd_su_edge_pool.count < sd.sus.count {
        if !sd_su_edge_pool.allocator.proc sd_su_edge_pool.allocator = context.default_allocator;
        array_resize(*sd_su_edge_pool, sd.sus.count);
    }
    for *sd.sus {
        it.preds.count = 0; it.succs.count = 0;
        sd_su_edge_pool[it_index].preds = it.preds;
        sd_su_edge_pool[it_index].succs = it.succs;
        if it.instr < sd.mi_su.count sd.mi_su[it.instr] = SU_NONE;
    }
    sd.sus.count = 0;
    if sd.mi_su.count < mfn.instrs.count {
        if !sd.mi_su.allocator.proc sd.mi_su.allocator = context.default_allocator;
        old := sd.mi_su.count;
        array_resize(*sd.mi_su, mfn.instrs.count, initialize = false);
        for i: old..sd.mi_su.count-1 sd.mi_su[i] = SU_NONE;
    }
    array_free(sd.entry.preds); array_free(sd.entry.succs);
    array_free(sd.exit.preds); array_free(sd.exit.succs);
    sd.entry = .{}; sd.exit = .{};
    sd.first_dbg_value = MI_NONE;
    sd.clusters = 0;
}

sd_get_su :: (m: Mi) -> u32 {
    if m >= sd.mi_su.count return SU_NONE;
    return sd.mi_su[m];
}

sd_init_sunits :: () {
    m := sd.region_begin;
    while m != sd.region_end {
        defer m = ra_mi_next(m);
        if sl_is_debug_or_pseudo(m) continue;
        s: S_Unit;
        s.instr = m;
        s.node_num = cast(u32) sd.sus.count;
        if s.node_num < sd_su_edge_pool.count {
            e := *sd_su_edge_pool[s.node_num];
            s.preds = e.preds; s.succs = e.succs;
            e.* = .{};
        }
        s.is_call = mi_is_call(m);
        s.is_commutable = mi_is_commutable(m);
        s.latency = tsm_compute_instr_latency(m);
        s.sched_class = tsm_resolve_sched_class(m);
        sc := tsm_sc(s.sched_class);
        for k: 0..cast(s64) sc.num_write_proc_res_entries-1 {
            pidx := tsm_wpr(sc, k);
            b := X86_SCHED_PROC_RESOURCES[pidx].buffer_size;
            if b == 0 s.has_reserved_resource = true;
            else if b == 1 s.is_unbuffered = true;
        }
        sd.mi_su[m] = cast(u32) sd.sus.count;
        array_add(*sd.sus, s);
    }
}

// Defs / Uses by register unit (SparseMultiSet with a universe of NumRegUnits: insertion order). The per-unit lists
// live on the heap across regions and functions; only the units touched by the previous region are cleared.
bs_units: struct {
    defs: [X86_NUM_REG_UNITS] [..] Phys_Reg_SU_Oper;
    uses: [X86_NUM_REG_UNITS] [..] Phys_Reg_SU_Oper;
    touched: [..] u16;
    is_touched: [X86_NUM_REG_UNITS] bool;
};
bs_units_list :: inline (lists: *[X86_NUM_REG_UNITS] [..] Phys_Reg_SU_Oper, unit: u32) -> *[..] Phys_Reg_SU_Oper {
    if !bs_units.is_touched[unit] bs_units_touch(unit);
    return *lists.*[unit];
}
bs_units_touch :: (unit: u32) {
    bs_units.is_touched[unit] = true;
    if !bs_units.touched.allocator.proc bs_units.touched.allocator = context.default_allocator;
    array_add(*bs_units.touched, cast(u16) unit);
    if !bs_units.defs[unit].allocator.proc {
        bs_units.defs[unit].allocator = context.default_allocator;
        bs_units.uses[unit].allocator = context.default_allocator;
    }
}
bs_units_clear :: () {
    for t: bs_units.touched { bs_units.defs[t].count = 0; bs_units.uses[t].count = 0; bs_units.is_touched[t] = false; }
    bs_units.touched.count = 0;
}

sd_add_sched_barrier_deps :: (bs: *Build_State) {
    exit_mi := MI_NONE;
    if sd.region_end != MI_NONE {
        e := sd.region_end;
        while e != sd.region_begin && mi_is_debug_instr(e) e = ra_mi_prev(e);   // skipDebugInstructionsBackward
        exit_mi = e;
    }
    sd.exit.instr = exit_mi;
    if exit_mi != MI_NONE {
        opc := mi(exit_mi).opcode;
        if ra_nops(exit_mi) for k: 0..ra_nops(exit_mi)-1 {
            o := ra_op(exit_mi, k);
            if !ra_mo_is_reg(o) || ra_mo_is_def(o) continue;
            r := ra_mo_reg(o);
            if ra_is_physical(r) {
                real_use := k < mcid_num_operands(opc) || mcid_has_implicit_use(opc, r);
                for u: x86_reg_regunits(r) array_add(bs_units_list(*bs_units.uses, u), .{SU_EXIT, ifx real_use then cast(s32) k else -1});
            } else if ra_is_virtual(r) && ra_mo_reads_reg(o) {
                sd_add_vreg_use_deps(bs, SU_EXIT, k);
            }
        }
    }
    if exit_mi == MI_NONE || (!mi_is_call(exit_mi) && !mi_is_barrier(exit_mi)) {
        for s: ra_mbb_succs(sd.bb) for li: mbb(s).live_ins {
            for u: x86_reg_regunits(li.reg) {
                l := bs_units_list(*bs_units.uses, u);
                if l.count == 0 array_add(l, .{SU_EXIT, -1});
            }
        }
    }
}

sd_add_phys_reg_data_deps :: (bs: *Build_State, su_id: u32, oper: u32) {
    m := su(su_id).instr;
    reg := ra_mo_reg(ra_op(m, oper));
    opc := mi(m).opcode;
    implicit_pseudo_def := oper >= mcid_num_operands(opc) && !mcid_has_implicit_def(opc, reg);
    for unit: x86_reg_regunits(reg) {
        l := bs_units_list(*bs_units.uses, unit);
        for e: l.* {
            use_su := e.su;
            if use_su == su_id continue;
            use_instr := MI_NONE;
            implicit_pseudo_use := false;
            dep: S_Dep;
            if e.op_idx < 0 {
                dep = sdep_order(su_id, ORD_ARTIFICIAL);
            } else {
                su(su_id).has_phys_reg_defs = true;
                use_instr = su(use_su).instr;
                use_reg := ra_mo_reg(ra_op(use_instr, cast(u32) e.op_idx));
                uopc := mi(use_instr).opcode;
                implicit_pseudo_use = cast(u32) e.op_idx >= mcid_num_operands(uopc) && !mcid_has_implicit_use(uopc, use_reg);
                dep = sdep_make(su_id, SD_DATA, use_reg);
            }
            if !implicit_pseudo_def && !implicit_pseudo_use dep.latency = tsm_compute_operand_latency(m, oper, use_instr, e.op_idx);
            else dep.latency = 0;
            su_add_pred(use_su, dep);
        }
    }
}

sd_add_phys_reg_deps :: (bs: *Build_State, su_id: u32, oper: u32) {
    m := su(su_id).instr;
    o := ra_op(m, oper);
    reg := ra_mo_reg(o);
    if mri_is_constant_phys_reg(reg) return;
    is_use := !ra_mo_is_def(o);
    kind := ifx is_use then cast(u8) SD_ANTI else SD_OUTPUT;
    for unit: x86_reg_regunits(reg) {
        l := bs_units_list(*bs_units.defs, unit);
        for e: l.* {
            def_su := e.su;
            if def_su == SU_EXIT continue;
            def_instr := su(def_su).instr;
            def_mo := ra_op(def_instr, cast(u32) e.op_idx);
            if def_su != su_id && (kind != SD_OUTPUT || !ra_mo_is_dead(o) || !ra_mo_is_dead(def_mo)) {
                dep := sdep_make(su_id, kind, ra_mo_reg(def_mo));
                if kind != SD_ANTI dep.latency = tsm_compute_output_latency(m, oper, def_instr);
                su_add_pred(def_su, dep);
            }
        }
    }
    if is_use {
        su(su_id).has_phys_reg_uses = true;
        for unit: x86_reg_regunits(reg) array_add(bs_units_list(*bs_units.uses, unit), .{su_id, cast(s32) oper});
    } else {
        sd_add_phys_reg_data_deps(bs, su_id, oper);
        for unit: x86_reg_regunits(reg) {
            bs_units_list(*bs_units.uses, unit).count = 0;
            if !ra_mo_is_dead(o) bs_units_list(*bs_units.defs, unit).count = 0;
        }
        if ra_mo_is_dead(o) && su(su_id).is_call {
            // drop the trailing call defs of these units
            for unit: x86_reg_regunits(reg) {
                l := bs_units_list(*bs_units.defs, unit);
                while l.count && su(l.*[l.count - 1].su).is_call l.count -= 1;
            }
        }
        for unit: x86_reg_regunits(reg) array_add(bs_units_list(*bs_units.defs, unit), .{su_id, cast(s32) oper});
    }
}

// CurrentVRegDefs / CurrentVRegUses (SparseSet / SparseMultiSet over the virtual registers; no lane masks: one def
// per vreg), dense by virtual register index. Kept on the heap across regions; only the vregs the previous region
// touched are cleared.
bs_vregs: struct {
    defs: [..] u32;                // SU_NONE = no current def
    uses: [..] [..] V_Reg_SU;
    touched: [..] u32;
    is_touched: [..] bool;
};
bs_vregs_clear :: () {
    v := *bs_vregs;
    for t: v.touched { v.defs[t] = SU_NONE; v.uses[t].count = 0; v.is_touched[t] = false; }
    v.touched.count = 0;
    n := ra_num_vregs();
    if v.defs.count < n {
        if !v.defs.allocator.proc {
            v.defs.allocator = context.default_allocator; v.uses.allocator = context.default_allocator;
            v.touched.allocator = context.default_allocator; v.is_touched.allocator = context.default_allocator;
        }
        old := v.defs.count;
        array_resize(*v.defs, n, initialize = false);
        array_resize(*v.uses, n);
        array_resize(*v.is_touched, n);
        for i: old..n-1 { v.defs[i] = SU_NONE; v.uses[i].allocator = context.default_allocator; }
    }
}
bs_vreg_idx :: inline (reg: Mreg) -> u32 {
    i := mreg_virt_index(reg);
    if !bs_vregs.is_touched[i] { bs_vregs.is_touched[i] = true; array_add(*bs_vregs.touched, i); }
    return i;
}

sd_add_vreg_def_deps :: (bs: *Build_State, su_id: u32, oper: u32) {
    m := su(su_id).instr;
    o := ra_op(m, oper);
    reg := ra_mo_reg(o);
    vi := bs_vreg_idx(reg);
    if !ra_mo_is_dead(o) {
        uses := *bs_vregs.uses[vi];
        for u: uses.* {
            dep := sdep_make(su_id, SD_DATA, reg);
            dep.latency = tsm_compute_operand_latency(m, oper, su(u.su).instr, u.op_idx);
            su_add_pred(u.su, dep);
        }
        uses.count = 0;   // KillLaneMask = all: every use is killed
    }
    // MRI.hasOneDef(Reg)
    if lis_has_one_def(reg) return;
    p := *bs_vregs.defs[vi];
    if p.* != SU_NONE {
        def_su := p.*;
        if def_su != su_id {
            dep := sdep_make(su_id, SD_OUTPUT, reg);
            dep.latency = tsm_compute_output_latency(m, oper, su(def_su).instr);
            su_add_pred(def_su, dep);
        }
    }
    p.* = su_id;
}

sd_add_vreg_use_deps :: (bs: *Build_State, su_id: u32, oper: u32) {
    m := su(su_id).instr;
    reg := ra_mo_reg(ra_op(m, oper));
    vi := bs_vreg_idx(reg);
    array_add(*bs_vregs.uses[vi], .{su_id, oper});
    d := bs_vregs.defs[vi];
    if d != SU_NONE && d != su_id su_add_pred(d, sdep_make(su_id, SD_ANTI, reg));
}

// MachineInstr::mayAlias(AA = null, Other, UseTBAA); X86's areMemAccessesTriviallyDisjoint is not ported
sd_may_alias :: (a: Mi, b: Mi) -> bool {
    if mi_is_call(a) || mi_is_call(b) return true;
    if !mi_may_store(a) && !mi_may_store(b) return false;
    if !mi_may_load_or_store(a) || !mi_may_load_or_store(b) return false;
    if !mi(a).mem_ops.count || !mi(b).mem_ops.count return true;
    if mi(a).mem_ops.count * mi(b).mem_ops.count > 16 return true;   // getMemOperandAACheckLimit
    for x: mi(a).mem_ops for y: mi(b).mem_ops
        if sd_mem_operands_have_alias(*mfn.mem_operands[x], *mfn.mem_operands[y]) return true;
    return false;
}
sd_add_chain_dependency :: (sua: u32, sub: u32, latency: u32) {
    if sd_may_alias(su(sua).instr, su(sub).instr) {
        d := sdep_order(sua, ORD_MAY_ALIAS_MEM);
        d.latency = latency;
        su_add_pred(sub, d);
    }
}
sd_add_chain_dependencies :: (su_id: u32, list: [] u32, latency: u32) {
    for list if it != su_id sd_add_chain_dependency(su_id, it, latency);
}
sd_add_barrier_chain_list :: (bs: *Build_State, list: *[..] u32) {
    for list.* su_add_pred_barrier(it, bs.barrier_chain);
    list.count = 0;
}
sd_add_barrier_chain :: (bs: *Build_State, m: *Value_2_SUs_Map) {
    for l: m.lists for l su_add_pred_barrier(it, bs.barrier_chain);
    v2s_clear(m);
}
sd_add_chain_deps_all :: (su_id: u32, m: *Value_2_SUs_Map) {
    for l: m.lists sd_add_chain_dependencies(su_id, l, m.true_mem_order_latency);
}
sd_add_chain_deps_v :: (su_id: u32, m: *Value_2_SUs_Map, v: u64) {
    i := v2s_find(m, v);
    if i >= 0 sd_add_chain_dependencies(su_id, m.lists[i], m.true_mem_order_latency);
}

// TII->isGlobalMemoryObject: MI.isCall() || MI.hasUnmodeledSideEffects() || (MI.hasOrderedMemoryRef() && !MI.isDereferenceableInvariantLoad())
sd_is_global_memory_object :: (m: Mi) -> bool {
    return mi_is_call(m) || mi_has_unmodeled_side_effects(m) || (mi_has_ordered_memory_ref(m) && !mi_is_dereferenceable_invariant_load(m));
}

HUGE_REGION :: 500;

// buildSchedGraph(AA, RPTracker, PDiffs, LIS, TrackLaneMasks=false); the pressure hooks are the callbacks below
sd_build_sched_graph :: (track_pressure: bool) {
    bs: Build_State;
    bs_units_clear();
    bs_vregs_clear();
    bs.fp_exceptions.allocator = temp;
    bs.loads.true_mem_order_latency = 1; bs.non_alias_loads.true_mem_order_latency = 1;
    sd_reset();
    sd_init_sunits();
    if track_pressure pd_init(sd.sus.count);
    sd_add_sched_barrier_deps(*bs);
    dbg_mi := MI_NONE;
    mii := sd.region_end;
    while mii != sd.region_begin {
        m := ifx mii == MI_NONE then ra_mbb_last(sd.bb) else ra_mi_prev(mii);
        mii = m;
        if dbg_mi != MI_NONE dbg_mi = MI_NONE;   // DbgValues pairing: debug values are not moved here
        opc := mi(m).opcode;
        if opc == X86.DBG_VALUE || opc == X86.DBG_VALUE_LIST || opc == X86.DBG_PHI { dbg_mi = m; continue; }
        if mi_is_debug_instr(m) || opc == X86.PSEUDO_PROBE continue;
        su_id := sd_get_su(m);
        if track_pressure rp_build_hook(su_id, m);
        has_vreg_def := false;
        if ra_nops(m) for j: 0..ra_nops(m)-1 {
            o := ra_op(m, j);
            if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
            r := ra_mo_reg(o);
            if ra_is_physical(r) sd_add_phys_reg_deps(*bs, su_id, j);
            else if ra_is_virtual(r) { has_vreg_def = true; sd_add_vreg_def_deps(*bs, su_id, j); }
        }
        if ra_nops(m) for j: 0..ra_nops(m)-1 {
            o := ra_op(m, j);
            if !ra_mo_is_reg(o) || ra_mo_is_def(o) continue;
            r := ra_mo_reg(o);
            if ra_is_physical(r) sd_add_phys_reg_deps(*bs, su_id, j);
            else if ra_is_virtual(r) && ra_mo_reads_reg(o) sd_add_vreg_use_deps(*bs, su_id, j);
        }
        s := su(su_id);
        if s.num_succs == 0 && s.latency > 1 && (has_vreg_def || mi_may_load(m)) {
            d := sdep_order(su_id, ORD_ARTIFICIAL);
            d.latency = s.latency - 1;
            su_add_pred(SU_EXIT, d);
        }
        if sd_is_global_memory_object(m) {
            if bs.barrier_chain != SU_NONE su_add_pred_barrier(bs.barrier_chain, su_id);
            bs.barrier_chain = su_id;
            sd_add_barrier_chain(*bs, *bs.stores);
            sd_add_barrier_chain(*bs, *bs.loads);
            sd_add_barrier_chain(*bs, *bs.non_alias_stores);
            sd_add_barrier_chain(*bs, *bs.non_alias_loads);
            sd_add_barrier_chain_list(*bs, *bs.fp_exceptions);
            continue;
        }
        if mi_may_raise_fp_exception(m) {
            if bs.barrier_chain != SU_NONE su_add_pred_barrier(bs.barrier_chain, su_id);
            if bs.fp_exceptions.count + 1 >= HUGE_REGION {
                bs.barrier_chain = su_id;
                sd_add_barrier_chain_list(*bs, *bs.fp_exceptions);
            } else array_add(*bs.fp_exceptions, su_id);
        }
        if !mi_may_store(m) && !(mi_may_load(m) && !mi_is_dereferenceable_invariant_load(m)) continue;
        bs.mem_ops_processed += 1;
        if bs.barrier_chain != SU_NONE && bs.barrier_chain != su_id su_add_pred_barrier(bs.barrier_chain, su_id);
        if bs.mem_ops_processed >= HUGE_REGION {
            bs.barrier_chain = su_id;
            sd_add_barrier_chain(*bs, *bs.stores);
            sd_add_barrier_chain(*bs, *bs.loads);
            sd_add_barrier_chain(*bs, *bs.non_alias_stores);
            sd_add_barrier_chain(*bs, *bs.non_alias_loads);
            bs.mem_ops_processed = 0;
            continue;
        }
        objs: [..] Underlying_Object; objs.allocator = temp;
        found := sd_underlying_objects_for_instr(m, *objs);
        if mi_may_store(m) {
            if !found {
                sd_add_chain_deps_all(su_id, *bs.stores);
                sd_add_chain_deps_all(su_id, *bs.non_alias_stores);
                sd_add_chain_deps_all(su_id, *bs.loads);
                sd_add_chain_deps_all(su_id, *bs.non_alias_loads);
                v2s_insert(*bs.stores, su_id, SCHED_UNKNOWN_VALUE);
            } else {
                for o: objs {
                    sd_add_chain_deps_v(su_id, ifx o.may_alias then *bs.stores else *bs.non_alias_stores, o.key);
                    sd_add_chain_deps_v(su_id, ifx o.may_alias then *bs.loads else *bs.non_alias_loads, o.key);
                }
                for o: objs v2s_insert(ifx o.may_alias then *bs.stores else *bs.non_alias_stores, su_id, o.key);
                sd_add_chain_deps_v(su_id, *bs.loads, SCHED_UNKNOWN_VALUE);
                sd_add_chain_deps_v(su_id, *bs.stores, SCHED_UNKNOWN_VALUE);
            }
        } else {
            if !found {
                sd_add_chain_deps_all(su_id, *bs.stores);
                sd_add_chain_deps_all(su_id, *bs.non_alias_stores);
                v2s_insert(*bs.loads, su_id, SCHED_UNKNOWN_VALUE);
            } else {
                for o: objs {
                    sd_add_chain_deps_v(su_id, ifx o.may_alias then *bs.stores else *bs.non_alias_stores, o.key);
                    v2s_insert(ifx o.may_alias then *bs.loads else *bs.non_alias_loads, su_id, o.key);
                }
                sd_add_chain_deps_v(su_id, *bs.stores, SCHED_UNKNOWN_VALUE);
            }
        }
    }
}
