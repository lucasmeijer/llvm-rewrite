// LoopDataPrefetch (`loop-data-prefetch`): inserts llvm.prefetch calls ItersAhead iterations ahead of strided
// loads (and stores with -loop-prefetch-writes) in innermost loops.
// Ported from llvm/lib/Transforms/Scalar/LoopDataPrefetch.cpp (LoopDataPrefetch::run, runOnLoop,
// isStrideLargeEnough, the Prefetch record) with the TTI answers of x86 subtargets and NoTTI, which are the
// MCSubtargetInfo / TargetTransformInfoImplBase defaults: getPrefetchDistance 0, getCacheLineSize 0 (both only set
// by -prefetch-distance / -cache-line-size, so the pass does nothing without both), getMinPrefetchStride 1,
// getMaxPrefetchIterationsAhead UINT_MAX, enableWritePrefetching false, shouldPrefetchAddressSpace(AS) = AS == 0.

// The cl::opts of LoopDataPrefetch.cpp (getNumOccurrences() > 0 overrides the TTI answer)
ldp_cl: struct {
    prefetch_distance: u64;        // -prefetch-distance (unset: TTI::getPrefetchDistance(), 0)
    min_prefetch_stride: u64;      // -min-prefetch-stride
    min_prefetch_stride_given: bool;
    max_prefetch_iters_ahead: u64; // -max-prefetch-iters-ahead
    max_prefetch_iters_ahead_given: bool;
    prefetch_writes: bool;         // -loop-prefetch-writes
    prefetch_writes_given: bool;
}
ldp_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    uint_opt :: (name: string, value: string, has_value: bool) -> u64 {
        if !has_value fatal("option -% needs a value", name);
        v, ok := parse_c_uint(value);
        if !ok || v > 0xFFFF_FFFF fatal("for the --% option: '%' value invalid for uint argument!", name, value);
        return cast(u64) v;
    }
    if name == {
        case "prefetch-distance"; ldp_cl.prefetch_distance = uint_opt(name, value, has_value);
        case "min-prefetch-stride"; ldp_cl.min_prefetch_stride = uint_opt(name, value, has_value); ldp_cl.min_prefetch_stride_given = true;
        case "max-prefetch-iters-ahead"; ldp_cl.max_prefetch_iters_ahead = uint_opt(name, value, has_value); ldp_cl.max_prefetch_iters_ahead_given = true;
        case "loop-prefetch-writes"; ldp_cl.prefetch_writes = smisc_bool(name, value, has_value); ldp_cl.prefetch_writes_given = true;
        case; return false;
    }
    return true;
}

LDP_IID_PREFETCH :: #run iid_by_name("llvm.prefetch");

// TTI::getCacheLineSize(): -cache-line-size, else 0 (x86 subtargets and NoTTI)
ldp_cache_line_size :: () -> u64 { return cast,no_check(u64) cast,no_check(u32) li_cl.cache_line_size; }
ldp_max_iters_ahead :: () -> u64 { return ifx ldp_cl.max_prefetch_iters_ahead_given then ldp_cl.max_prefetch_iters_ahead else 0xFFFF_FFFF; }
ldp_min_prefetch_stride :: () -> u64 { return ifx ldp_cl.min_prefetch_stride_given then ldp_cl.min_prefetch_stride else 1; }
ldp_do_prefetch_writes :: () -> bool { return ldp_cl.prefetch_writes_given && ldp_cl.prefetch_writes; }

// struct Prefetch
Ldp_Prefetch :: struct {
    addrec: Scev_Id;      // LSCEVAddRec
    insert_pt: Value_Id;  // InsertPt
    writes: bool;
    mem_i: Value_Id;      // the first prefetched instruction
}
// Prefetch::addInstruction
ldp_add_instruction :: (p: *Ldp_Prefetch, i: Value_Id, dt: *Dom_Tree, ptr_diff: s64) {
    if p.insert_pt == NONE {
        p.mem_i = i;
        p.insert_pt = i;
        p.writes = inst_op(i) == .STORE;
        return;
    }
    pref_bb := inst_block(p.insert_pt);
    ins_bb := inst_block(i);
    if pref_bb != ins_bb {
        dom_bb := dt_find_nca(dt, pref_bb, ins_bb);
        if dom_bb != pref_bb p.insert_pt = block_terminator(dom_bb);
    }
    if inst_op(i) == .STORE && ptr_diff == 0 p.writes = true;
}

// isStrideLargeEnough
ldp_is_stride_large_enough :: (ar: Scev_Id, target_min_stride: u64) -> bool {
    if target_min_stride <= 1 return true;
    step := sc_step_recurrence(ar);
    if !sc_is_const(step) return false;
    v := ap_sext_value(sc_ap(step));
    abs_stride := cast,no_check(u32) (ifx v < 0 then -v else v);   // unsigned AbsStride = std::abs(...)
    return target_min_stride <= abs_stride;
}

Ldp :: struct {
    f: Value_Id;
    li: *Loop_Info;
    dt: *Dom_Tree;
    ac: *Assumption_Cache;
    tti: *Tti;
}

// runOnLoop
ldp_run_on_loop :: (d: *Ldp, l: Loop_Id) -> bool {
    made_change := false;
    if !li_is_innermost(d.li, l) return made_change;

    eph: Table(Value_Id, bool); eph.allocator = temp;
    collect_ephemeral_values(d.li, l, d.ac, *eph);

    metrics: Code_Metrics;
    has_call := false;
    for bb: li_blocks(d.li, l) {
        for i: block_insts(bb) {
            if inst_op(i) == .CALL || inst_op(i) == .INVOKE {
                callee := call_called_function(i);
                if callee != NONE {
                    if glob(callee).intrinsic && call_iid(i) == LDP_IID_PREFETCH return made_change;
                    if tti_is_lowered_to_call(callee) has_call = true;
                } else {
                    has_call = true;
                }
            }
        }
        analyze_basic_block(*metrics, d.tti, bb, *eph, false);
    }
    if !cost_valid(metrics.num_insts) return made_change;
    loop_size := cast,no_check(u32) cost_value(metrics.num_insts);
    if !loop_size loop_size = 1;
    iters_ahead := cast,no_check(u32) ldp_cl.prefetch_distance / loop_size;
    if !iters_ahead iters_ahead = 1;
    if cast(u64) iters_ahead > ldp_max_iters_ahead() return made_change;
    constant_max_trip_count := sc_get_small_constant_max_trip_count(l);
    if constant_max_trip_count && cast(u64) constant_max_trip_count < cast(u64) iters_ahead + 1 return made_change;

    num_mem_accesses: u32 = 0;
    num_strided_mem_accesses: u32 = 0;
    prefetches: [..] Ldp_Prefetch; prefetches.allocator = temp;
    for bb: li_blocks(d.li, l) for i: block_insts(bb) {
        ptr: Value_Id;
        if inst_op(i) == .LOAD ptr = op(i, 0);
        else if inst_op(i) == .STORE {
            if !ldp_do_prefetch_writes() continue;
            ptr = op(i, 1);
        } else continue;
        if ptr_addrspace(vtype(ptr)) != 0 continue;   // shouldPrefetchAddressSpace
        num_mem_accesses += 1;
        if li_is_loop_invariant(d.li, l, ptr) continue;
        lscev := sc_get_scev(ptr);
        if !sc_is_addrec(lscev) continue;
        num_strided_mem_accesses += 1;
        dup := false;
        for * pref: prefetches {
            diff := sc_get_minus(lscev, pref.addrec);
            if sc_is_const(diff) {
                v := ap_sext_value(sc_ap(diff));
                pd := ifx v < 0 then -v else v;
                if pd < cast(s64) ldp_cache_line_size() {
                    ldp_add_instruction(pref, i, d.dt, pd);
                    dup = true;
                    break;
                }
            }
        }
        if !dup {
            p: Ldp_Prefetch;
            p.addrec = lscev;
            p.insert_pt = NONE;
            ldp_add_instruction(*p, i, d.dt, 0);
            array_add(*prefetches, p);
        }
    }

    target_min_stride := ldp_min_prefetch_stride();   // getMinPrefetchStride(NumMemAccesses, ..., HasCall): 1
    for * p: prefetches {
        if !ldp_is_stride_large_enough(p.addrec, target_min_stride) continue;
        x: Scev_Expander;
        sx_init(*x, "prefaddr");
        step := sc_step_recurrence(p.addrec);
        next := sc_get_add2(p.addrec, sc_get_mul2(sc_get_constant_t(sc_type(p.addrec), cast(u64) iters_ahead), step));
        if !sx_is_safe_to_expand(*x, next) continue;
        as := ptr_addrspace(sc_type(next));
        i8ptr := type_ptr(cast(u64) as);
        pref_ptr := sx_expand_code_for_at(*x, next, i8ptr, p.insert_pt);
        b: Irb;
        irb_set_before(*b, p.insert_pt);
        i32 := ir.t_i32;
        decl := get_or_insert_intrinsic_declaration(LDP_IID_PREFETCH, .[vtype(pref_ptr)]);
        irb_call(*b, decl, .[pref_ptr, const_int(i32, cast(u64) ifx p.writes then 1 else 0), const_int(i32, 3), const_int(i32, 1)]);
        if remarks_passed_enabled("loop-data-prefetch") {
            r := rem_at_inst(.PASSED, "loop-data-prefetch", "Prefetched", p.mem_i);
            rem_add_parts(*r, .[S("prefetched memory access")]);
            rem_emit(*r);
        }
        made_change = true;
    }
    return made_change;
}

// LoopDataPrefetchPass::run / LoopDataPrefetch::run
loop_data_prefetch_run :: (f: Value_Id) -> Preserved {
    // (LLVM gets DT, LI, SE, AC, ORE and TTI first; nothing observable depends on that)
    if ldp_cl.prefetch_distance == 0 || ldp_cache_line_size() == 0 return PRESERVE_ALL;
    d: Ldp;
    d.f = f;
    d.dt = get_domtree(f);
    d.li = get_loop_info(f);
    s := get_scev(f);
    d.ac = get_assumption_cache(f);
    remark_pin_ore_bfi(f);   // AM.getResult<OptimizationRemarkEmitterAnalysis>(F)
    defer remark_unpin(f);
    d.tti = tti_get(f);
    se = s;
    saved := scev_pass_se;
    scev_pass_se = s;
    defer scev_pass_se = saved;
    made_change := false;
    // for (Loop *I : *LI) for (Loop *L : depth_first(I))
    order: [..] Loop_Id; order.allocator = temp;
    rec :: (li: *Loop_Info, l: Loop_Id, out: *[..] Loop_Id) {
        array_add(out, l);
        for li.loops[l].subloops rec(li, it, out);
    }
    for d.li.top_level rec(d.li, it, *order);
    for order if ldp_run_on_loop(*d, it) made_change = true;
    if !made_change return PRESERVE_ALL;
    pa: Preserved;
    preserve(*pa, .DOMTREE);
    preserve(*pa, .LOOPS);
    return pa;
}
