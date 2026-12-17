// MachineSinking (llc -O1+ "machine-sink"): sinks instructions into the successor that uses their results.
// Ported from llvm/lib/CodeGen/MachineSink.cpp (MachineSinking::run / ProcessBlock / SinkInstruction /
// FindSuccToSinkTo / isProfitableToSinkTo / AllUsesDominatedByBlock / PostponeSplitCriticalEdge /
// hasStoreBetween / PerformTrivialForwardCoalescing) and MachineInstr::mayAlias (MachineInstr.cpp).
// MachineCycleInfo is ms_cycles.jai; MachineInstr::mayAlias asks the codegen AA (BasicAA on the IR);
// getBBRegisterPressure is a RegPressureTracker without LiveIntervals (ra_sched_pressure.jai's RegisterOperands).
// Deviations (never wrong code): MBFI is recomputed after edge splits instead of MBFI->onEdgeSplit; X86 sets no
// EnableSinkAndFold and no sink-insts-to-avoid-spills; SinkingPreventsImplicitNullCheck is false (no
// make.implicit metadata from clang).

MS_SPLIT_EDGE_PROBABILITY_THRESHOLD :: 40;
MS_SINK_LOAD_INSTS_PER_BLOCK_THRESHOLD :: 2000;
MS_SINK_LOAD_BLOCKS_THRESHOLD :: 20;

Ms_Sink :: struct {
    ceb_candidates: [..] [2] Mbb;              // CEBCandidates (From, To)
    ce_merge: [..] Ms_Ce_Merge;                // CEMergeCandidates (SrcReg, To) -> From
    to_split: [..] [2] Mbb;                    // ToSplit (SetVector: insertion order)
    bb_pressure: Table(Mbb, [..] u32);         // CachedRegisterPressure (MaxSetPressure)
    regs_to_clear_kill_flags: [..] Mreg;
    has_store_cache: Table(u64, bool);
    store_instr_cache: Table(u64, [..] Mi);
    all_succs: Table(Mbb, [..] Mbb);           // AllSuccsCache of the current ProcessBlock
}
Ms_Ce_Merge :: struct { reg: Mreg; to: Mbb; from: Mbb; }

ms_sink_run :: () -> bool {
    st: Ms_Sink;
    st.ceb_candidates.allocator = temp; st.ce_merge.allocator = temp; st.to_split.allocator = temp;
    st.regs_to_clear_kill_flags.allocator = temp; st.has_store_cache.allocator = temp;
    st.store_instr_cache.allocator = temp; st.all_succs.allocator = temp; st.bb_pressure.allocator = temp;
    // RegisterOperands::collect / RegisterClassInfo need the reserved registers (LiveIntervals computes them again)
    lis.reserved.count = 0;
    ra_init_reserved(*lis.reserved);
    ms_sink_compute_analyses();
    ever := false;
    while true {
        made := false;
        st.ceb_candidates.count = 0;
        st.ce_merge.count = 0;
        st.to_split.count = 0;
        b := mfn.first_block;
        while b != MI_NONE { made |= ms_sink_process_block(*st, b); b = mfn.blocks[b].next; }
        split_any := false;
        for p: st.to_split {
            ns := ms_sink_split_edge(p[0], p[1]);
            if ns != MI_NONE { made = true; split_any = true; }
        }
        if split_any ms_sink_compute_analyses();
        if !made break;
        ever = true;
    }
    for r: st.regs_to_clear_kill_flags {
        if mreg_is_virtual(r) mri_clear_kill_flags(r); else if mreg_is_physical(r) ms_clear_phys_kill_flags(r);
    }
    return ever;
}

ms_sink_compute_analyses :: () {
    mca_scope_begin();
    defer mca_scope_end();
    mdt_compute();
    mpdt_compute();
    mloop_compute();   // MBFI's loops
    mbfi_compute();
    mcyc_compute();
}

// MachineBasicBlock::SplitCriticalEdge (+ MBFI->onEdgeSplit: the analyses are recomputed after the splits)
ms_sink_split_edge :: (from: Mbb, to: Mbb) -> Mbb { return mbb_split_critical_edge(from, to); }

// MachineCycleInfo::getCycleDepth (ms_cycles.jai)
ms_cycle_depth :: (b: Mbb) -> u32 { return mcyc_depth(b); }

ms_sink_process_block :: (st: *Ms_Sink, b: Mbb) -> bool {
    if mfn.blocks[b].succs.count <= 1 || mfn.blocks[b].first == MI_NONE return false;
    if !mdt_is_reachable(*mdt, b) return false;
    made := false;
    table_reset(*st.all_succs);
    saw_store := false;
    i := mfn.blocks[b].last;
    while i != MI_NONE {
        mi_ := i;
        i = mfn.instrs[i].prev;
        if mi_is_debug_or_pseudo_instr(mi_) || mi_opc(mi_) == X86.FAKE_USE continue;
        if mfn.blocks[b].succs.count <= 1 continue;
        if ms_sink_trivial_forward_coalescing(mi_) { made = true; continue; }
        if ms_sink_instruction(st, mi_, *saw_store) made = true;
    }
    table_reset(*st.bb_pressure);   // CachedRegisterPressure.clear()
    return made;
}

// MachineSinking::getBBRegisterPressure: RegPressureTracker without LiveIntervals receding over the block from its
// end (nothing live out), MaxSetPressure (cached until the end of the current ProcessBlock)
ms_sink_bb_pressure :: (st: *Ms_Sink, b: Mbb) -> [] u32 {
    found, cached := table_find(*st.bb_pressure, b);
    if found return cached;
    curr: [..] u32; curr.allocator = temp; array_resize(*curr, X86_NUM_PRESSURE_SETS);
    mx: [..] u32; mx.allocator = temp; array_resize(*mx, X86_NUM_PRESSURE_SETS);
    live: Table(Vreg_Or_Unit, bool); live.allocator = temp;
    inc :: (curr: [] u32, mx: [] u32, vu: Vreg_Or_Unit) {   // increaseRegPressure
        sets, w := rp_pressure_sets(vu);
        for ps: sets { curr[ps] += w; mx[ps] = max(mx[ps], curr[ps]); }
    }
    dec :: (curr: [] u32, vu: Vreg_Or_Unit) {   // decreaseSetPressure
        sets, w := rp_pressure_sets(vu);
        for ps: sets curr[ps] -= w;
    }
    ro: Register_Operands;
    ro.uses.allocator = temp; ro.defs.allocator = temp; ro.dead_defs.allocator = temp;
    i := mfn.blocks[b].last;
    while i != MI_NONE {
        defer i = mfn.instrs[i].prev;
        if mi_is_debug_or_pseudo_instr(i) continue;
        ro_collect(*ro, i, false);
        // bumpDeadDefs
        for ro.dead_defs if !table_contains(*live, it) inc(curr, mx, it);
        for ro.dead_defs if !table_contains(*live, it) dec(curr, it);
        // defs end liveness (a def that is not live is live-out: +w then -w on the current pressure)
        for ro.defs if table_contains(*live, it) { table_remove(*live, it); dec(curr, it); }
        // uses start liveness
        for ro.uses if !table_contains(*live, it) { table_add(*live, it, true); inc(curr, mx, it); }
    }
    table_add(*st.bb_pressure, b, mx);
    return mx;
}

// MachineSinking::registerPressureSetExceedsLimit
ms_sink_pressure_set_exceeds_limit :: (st: *Ms_Sink, nregs: u32, rc: u32, b: Mbb) -> bool {
    w := nregs * cast(u32) x86_rc_reg_weight(rc);
    p := ms_sink_bb_pressure(st, b);
    for ps: x86_rc_pressure_sets(rc) if w + p[ps] >= rp_get_pset_limit(ps) return true;
    return false;
}

ms_sink_trivial_forward_coalescing :: (i: Mi) -> bool {
    if !mi_is_copy(i) return false;
    src := mi_op(i, 1).reg; dst := mi_op(i, 0).reg;
    if !mreg_is_virtual(src) || !mreg_is_virtual(dst) || !mri_has_one_non_dbg_use(src) return false;
    if mri_reg_class(src) != mri_reg_class(dst) return false;
    d := mri_get_vreg_def(src);
    if mi_is_copy_like(d) return false;
    mri_replace_reg_with(dst, src);
    mi_erase(i);
    mri_clear_kill_flags(src);
    return true;
}

ms_sink_all_uses_dominated_by_block :: (reg: Mreg, b: Mbb, def_mbb: Mbb, break_phi_edge: *bool, local_use: *bool) -> bool {
    // walks the register's operand list directly (no temporary use array: this runs once per instruction and
    // candidate successor)
    is_use :: inline (o: Mo) -> bool { f := mfn.operands[o].flags; return !(f & MO_DEF) && !(f & MO_DEBUG); }
    head := mri_reg_list_head(reg);
    any_use := false;
    all_phi := true;
    o := head;
    while o != MI_NONE {
        if is_use(o) {
            any_use = true;
            u := mfn.operands[o].parent;
            if !(mfn.instrs[u].parent == b && mi_is_phi(u) && cast(Mbb) mi_op(u, mo_index_in_parent(o) + 1).index == def_mbb) { all_phi = false; break; }
        }
        o = mfn.operands[o].reg_next;
    }
    if !any_use return true;
    if all_phi { break_phi_edge.* = true; return true; }
    o = head;
    while o != MI_NONE {
        if is_use(o) {
            u := mfn.operands[o].parent;
            use_block := mfn.instrs[u].parent;
            if mi_is_phi(u) use_block = cast(Mbb) mi_op(u, mo_index_in_parent(o) + 1).index;
            else if use_block == def_mbb { local_use.* = true; return false; }
            if !mdt_dominates(b, use_block) return false;
        }
        o = mfn.operands[o].reg_next;
    }
    return true;
}

ms_sink_sorted_successors :: (st: *Ms_Sink, i: Mi, b: Mbb) -> [..] Mbb {
    found, s := table_find(*st.all_succs, b);
    if found return s;
    all: [..] Mbb; all.allocator = temp;
    for mfn.blocks[b].succs array_add(*all, it);
    is_succ: [..] bool; is_succ.allocator = temp;   // MBB->isSuccessor, as a set (switch blocks)
    array_resize(*is_succ, mfn.blocks.count);
    for mfn.blocks[b].succs is_succ[it] = true;
    for c: mdt_children(*mdt, b) {
        if mdt_idom_block(*mdt, c) == mfn.instrs[i].parent && !is_succ[c] array_add(*all, c);
    }
    opt_size := fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize);
    // llvm::stable_sort (a merge sort: switch blocks have thousands of successors)
    less :: (l: Mbb, r: Mbb, opt_size: bool) -> bool {
        lf := mbfi_get_block_freq(l); rf := mbfi_get_block_freq(r);
        if opt_size || (!lf && !rf) return ms_cycle_depth(l) < ms_cycle_depth(r);
        return lf < rf;
    }
    tmp: [..] Mbb; tmp.allocator = temp; array_resize(*tmp, all.count, initialize = false);
    width := 1;
    while width < all.count {
        lo := 0;
        while lo < all.count {
            mid := min(lo + width, all.count); hi := min(lo + 2 * width, all.count);
            a := lo; c := mid; k := lo;
            while a < mid && c < hi {
                // take from the right run only when strictly less (stability)
                if less(all[c], all[a], opt_size) { tmp[k] = all[c]; c += 1; } else { tmp[k] = all[a]; a += 1; }
                k += 1;
            }
            while a < mid { tmp[k] = all[a]; a += 1; k += 1; }
            while c < hi { tmp[k] = all[c]; c += 1; k += 1; }
            lo = hi;
        }
        for x: 0..all.count-1 all[x] = tmp[x];
        width *= 2;
    }
    table_add(*st.all_succs, b, all);
    return all;
}

ms_is_safe_to_move_reg_class_defs :: (rc: u32) -> bool {
    return !(rc == X86.CCRRegClassID || rc == X86.DFCCRRegClassID || rc == X86.RFP32RegClassID ||
             rc == X86.RFP64RegClassID || rc == X86.RFP80RegClassID);
}

ms_sink_find_succ_to_sink_to :: (st: *Ms_Sink, i: Mi, b: Mbb, break_phi_edge: *bool) -> Mbb {
    succ := MI_NONE;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER continue;
        r := op.reg;
        if r == 0 continue;
        if mreg_is_physical(r) {
            if !(op.flags & MO_DEF) { if !mri_is_constant_phys_reg(r) return MI_NONE; }
            else if !(op.flags & MO_DEAD) return MI_NONE;
        } else {
            if !(op.flags & MO_DEF) continue;
            if !ms_is_safe_to_move_reg_class_defs(mri_reg_class(r)) return MI_NONE;
            if succ != MI_NONE {
                local_use := false;
                if !ms_sink_all_uses_dominated_by_block(r, succ, b, break_phi_edge, *local_use) return MI_NONE;
                continue;
            }
            for s: ms_sink_sorted_successors(st, i, b) {
                local_use := false;
                if ms_sink_all_uses_dominated_by_block(r, s, b, break_phi_edge, *local_use) { succ = s; break; }
                if local_use return MI_NONE;
            }
            if succ == MI_NONE return MI_NONE;
            if !ms_sink_is_profitable_to_sink_to(st, r, i, b, succ) return MI_NONE;
        }
    }
    if b == succ return MI_NONE;
    if succ != MI_NONE && mfn.blocks[succ].is_eh_pad return MI_NONE;
    if succ != MI_NONE && mfn.blocks[succ].is_inline_asm_br_indirect_target return MI_NONE;
    return succ;
}

ms_sink_is_profitable_to_sink_to :: (st: *Ms_Sink, reg: Mreg, i: Mi, b: Mbb, succ: Mbb) -> bool {
    if b == succ return false;
    if !mdt_dominates_nodes(*mpdt, mdt_node(*mpdt, succ), mdt_node(*mpdt, b)) && succ != b return true;
    if ms_cycle_depth(b) > ms_cycle_depth(succ) return true;
    non_phi_use := false;
    for u: ra_vreg_use_nodbg_instrs(reg) if mfn.instrs[u].parent == succ && !mi_is_phi(u) non_phi_use = true;
    if !non_phi_use return true;
    break_phi_edge := false;
    b2 := ms_sink_find_succ_to_sink_to(st, i, succ, *break_phi_edge);
    if b2 != MI_NONE return ms_sink_is_profitable_to_sink_to(st, reg, i, succ, b2);
    mcycle := mcyc_for(b);
    if mcycle == NONE return false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || op.reg == 0 continue;
        r := op.reg;
        if mreg_is_physical(r) {
            if !(op.flags & MO_DEF) && !mri_is_constant_phys_reg(r) return false;
            continue;
        }
        if op.flags & MO_DEF {
            local_use := false;
            bpe := false;
            if !ms_sink_all_uses_dominated_by_block(r, succ, b, *bpe, *local_use) return false;
        } else {
            d := mri_get_vreg_def(r);
            if d == MI_NONE continue;
            cyc := mcyc_for(mfn.instrs[d].parent);
            if cyc != mcycle || (mi_is_phi(d) && cyc != NONE && mcyc_is_reducible(cyc) && mcyc_header(cyc) == mfn.instrs[d].parent) continue;
            if ms_sink_pressure_set_exceeds_limit(st, 1, mri_reg_class(r), succ) return false;
        }
    }
    return true;
}

// PseudoSourceValue::mayAlias
ms_mmo_psv_may_alias :: (m: *Mach_Mem_Operand) -> bool {
    if m.ptr_kind == {
        case .GOT; #through; case .CONSTANT_POOL; #through; case .JUMP_TABLE; return false;
        case .FIXED_STACK; return !mfi_object(m.ptr_fi).is_spill_slot;
    }
    return true;
}
ms_mmo_is_psv :: (m: *Mach_Mem_Operand) -> bool { return m.ptr_kind != .NONE && m.ptr_kind != .IR_VALUE; }
ms_mmo_size :: (m: *Mach_Mem_Operand) -> s64 {
    if m.size_unknown || m.mem_ty.kind == .INVALID return -1;
    bits := cast(s64) m.mem_ty.bits;
    if m.mem_ty.kind == .VECTOR_SCALAR || m.mem_ty.kind == .VECTOR_POINTER bits *= m.mem_ty.elems;
    return (bits + 7) / 8;
}

// MemOperandsHaveAlias (MachineInstr.cpp) with UseTBAA = false. !use_aa: no AA ("may alias" when the IR
// values differ); otherwise the codegen AAResults (BasicAA; the scoped-noalias / TBAA results see no tags).
ms_mem_operands_have_alias :: (a: *Mach_Mem_Operand, b: *Mach_Mem_Operand, use_aa := false) -> bool {
    same := a.ptr_kind == .IR_VALUE && b.ptr_kind == .IR_VALUE && a.ptr_value == b.ptr_value;
    if !same {
        if ms_mmo_is_psv(a) && b.ptr_kind == .IR_VALUE && !ms_mmo_psv_may_alias(a) return false;
        if ms_mmo_is_psv(b) && a.ptr_kind == .IR_VALUE && !ms_mmo_psv_may_alias(b) return false;
        if ms_mmo_is_psv(a) && ms_mmo_is_psv(b) && a.ptr_kind == b.ptr_kind &&
           (a.ptr_kind != .FIXED_STACK || a.ptr_fi == b.ptr_fi) &&
           a.ptr_kind != .GLOBAL_VALUE_CALL_ENTRY && a.ptr_kind != .EXTERNAL_SYMBOL_CALL_ENTRY same = true;
    }
    wa := ms_mmo_size(a); wb := ms_mmo_size(b);
    mn := min(a.offset, b.offset);
    if same {
        if wa < 0 || wb < 0 return true;
        mx := max(a.offset, b.offset);
        low := ifx mn == a.offset then wa else wb;
        return mn + low > mx;
    }
    if !use_aa return true;
    if a.ptr_kind != .IR_VALUE || b.ptr_kind != .IR_VALUE || a.ptr_value == NONE || b.ptr_value == NONE return true;
    la := ifx wa < 0 then LS_BEFORE_OR_AFTER else ls_precise(cast(u64) (wa + a.offset - mn));
    lb := ifx wb < 0 then LS_BEFORE_OR_AFTER else ls_precise(cast(u64) (wb + b.offset - mn));
    r := aa_alias(aa_query_new(ms_codegen_aa()), mloc(a.ptr_value, la), mloc(b.ptr_value, lb));
    return r.kind != AR_NO;
}

// MachineInstr::mayAlias(AA, Other, UseTBAA = false); use_aa = false for AA = nullptr
mi_may_alias :: (a: Mi, b: Mi, use_aa := false) -> bool {
    if mi_is_call(a) || mi_is_call(b) return true;
    if !mi_may_store(a) && !mi_may_store(b) return false;
    if !mi_may_load_or_store(a) || !mi_may_load_or_store(b) return false;
    ma := mfn.instrs[a].mem_ops; mb := mfn.instrs[b].mem_ops;
    if !ma.count || !mb.count return true;
    if ma.count * mb.count > 16 return true;   // getMemOperandAACheckLimit
    for x: ma for y: mb {
        px := *mfn.mem_operands[x]; py := *mfn.mem_operands[y];
        if !(px.flags & MMO_STORE) && !(py.flags & MMO_STORE) continue;
        if ms_mem_operands_have_alias(px, py, use_aa) return true;
    }
    return false;
}

// The codegen AAResults of llc (AAResultsWrapperPass over the IR function, after the IR passes of codegen); built
// on the first query of the function (the IR dominator tree is not free)
ms_cg_aa: Aa_Results;
ms_cg_aa_serial: s64 = -1;
ms_codegen_aa :: () -> *Aa_Results {
    if ms_cg_aa_serial != mfn_serial() {
        f := mfn.ir_func;
        fam_invalidate(f, PRESERVE_NONE);   // the IR passes of codegen (and stack coloring) may have changed it
        ms_cg_aa = aa_results_for(f);
        ms_cg_aa_serial = mfn_serial();
    }
    return *ms_cg_aa;
}

ms_pair_key :: (a: Mbb, b: Mbb) -> u64 { return (cast(u64) a << 32) | b; }

ms_sink_has_store_between :: (st: *Ms_Sink, from: Mbb, to: Mbb, i: Mi) -> bool {
    if !mdt_dominates(from, to) || !(to == from || mdt_dominates_nodes(*mpdt, mdt_node(*mpdt, to), mdt_node(*mpdt, from))) return true;
    key := ms_pair_key(from, to);
    found, v := table_find(*st.has_store_cache, key);
    if found return v;
    sfound, list := table_find(*st.store_instr_cache, key);
    if sfound { for s: list if mi_may_alias(s, i, use_aa = true) return true; return false; }
    saw_store := false; aliased := false;
    handled: [..] Mbb; handled.allocator = temp;
    handled_dom: [..] Mbb; handled_dom.allocator = temp;
    // depth_first(From): preorder DFS, successors in order
    visited: [..] bool; visited.allocator = temp;
    array_resize(*visited, mfn.blocks.count);
    stack: [..] [2] s64; stack.allocator = temp;
    order: [..] Mbb; order.allocator = temp;
    visited[from] = true; array_add(*order, from); array_add(*stack, .[cast(s64) from, 0]);
    while stack.count {
        top := *stack[stack.count - 1];
        succs := mfn.blocks[top.*[0]].succs;
        if top.*[1] < succs.count {
            s := succs[top.*[1]];
            top.*[1] += 1;
            if !visited[s] { visited[s] = true; array_add(*order, s); array_add(*stack, .[cast(s64) s, 0]); }
            continue;
        }
        stack.count -= 1;
    }
    mark :: (st: *Ms_Sink, handled_dom: [] Mbb, bb: Mbb, from: Mbb, to: Mbb, key: u64) {
        for d: handled_dom {
            if d != bb && mdt_dominates(d, bb) table_set(*st.has_store_cache, ms_pair_key(d, to), true);
            else if d != bb && mdt_dominates(bb, d) table_set(*st.has_store_cache, ms_pair_key(from, d), true);
        }
        table_set(*st.has_store_cache, key, true);
    }
    stores: [..] Mi;
    for bb: order {
        if bb == to || bb == from continue;
        if array_find(handled, bb) continue;
        array_add(*handled, bb);
        if mdt_dominates_nodes(*mpdt, mdt_node(*mpdt, to), mdt_node(*mpdt, bb)) {
            array_add_if_unique(*handled_dom, bb);
            n := 0;
            x := mfn.blocks[bb].first;
            while x != MI_NONE { if !mi_is_debug_instr(x) n += 1; x = mfn.instrs[x].next; }
            if n > MS_SINK_LOAD_INSTS_PER_BLOCK_THRESHOLD || handled_dom.count > MS_SINK_LOAD_BLOCKS_THRESHOLD {
                mark(st, handled_dom, bb, from, to, key);
                return true;
            }
            x = mfn.blocks[bb].first;
            while x != MI_NONE {
                if mi_is_call(x) || mi_has_ordered_memory_ref(x) { mark(st, handled_dom, bb, from, to, key); return true; }
                if mi_may_store(x) {
                    saw_store = true;
                    if mi_may_alias(x, i, use_aa = true) aliased = true;
                    array_add(*stores, x);
                }
                x = mfn.instrs[x].next;
            }
        }
    }
    if stores.count table_set(*st.store_instr_cache, key, stores);
    if !saw_store table_set(*st.has_store_cache, key, false);
    return aliased;
}

ms_sink_is_worth_breaking_critical_edge :: (st: *Ms_Sink, i: Mi, from: Mbb, to: Mbb, deferred: *Mbb) -> bool {
    for st.ceb_candidates if it[0] == from && it[1] == to return true;
    array_add(*st.ceb_candidates, .[from, to]);
    if !mi_is_copy(i) && !mi_is_as_cheap_as_a_move_desc(i) return true;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) || !op.reg continue;
        src := ifx mreg_is_virtual(op.reg) then ms_look_thru_copy_like(op.reg) else op.reg;
        hit := -1;
        for st.ce_merge if it.reg == src && it.to == to { hit = it_index; break; }
        if hit >= 0 { deferred.* = st.ce_merge[hit].from; return true; }
        array_add(*st.ce_merge, .{src, to, from});
    }
    if mbb_is_successor(from, to) && mbpi_get_edge_prob(from, to) <= bp_make(MS_SPLIT_EDGE_PROBABILITY_THRESHOLD, 100) return true;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_DEF) || op.reg == 0 || mreg_is_physical(op.reg) continue;
        if mri_has_one_non_dbg_use(op.reg) {
            d := mri_get_vreg_def(op.reg);
            if d != MI_NONE && mfn.instrs[d].parent == mfn.instrs[i].parent return true;
        }
    }
    return false;   // X86: shouldBreakCriticalEdgeToSink = false
}

// TargetRegisterInfo::lookThruCopyLike
ms_look_thru_copy_like :: (r: Mreg) -> Mreg {
    src := r;
    while true {
        d := mri_get_vreg_def(src);
        if d == MI_NONE || !mi_is_copy_like(d) return src;
        copy_src: Mreg;
        if mi_is_copy(d) copy_src = mi_op(d, 1).reg;
        else copy_src = mi_op(d, 1).reg;   // SUBREG_TO_REG (dst, src, subidx)
        if !mreg_is_virtual(copy_src) return copy_src;
        src = copy_src;
    }
    return src;
}

ms_sink_is_legal_to_break_critical_edge :: (i: Mi, from: Mbb, to: Mbb, break_phi_edge: bool) -> bool {
    if from == to || !mbb_is_successor(from, to) return false;
    fc := mcyc_for(from); tc := mcyc_for(to);
    if fc == tc && fc != NONE && (!mcyc_is_reducible(fc) || mcyc_header(fc) == to) return false;
    if !break_phi_edge {
        for p: mfn.blocks[to].preds if p != from && !mdt_dominates(to, p) return false;
    }
    return true;
}

ms_sink_postpone_split_critical_edge :: (st: *Ms_Sink, i: Mi, from: Mbb, to: Mbb, break_phi_edge: bool) -> bool {
    deferred := MI_NONE;
    if !ms_sink_is_worth_breaking_critical_edge(st, i, from, to, *deferred) return false;
    in_split :: (st: *Ms_Sink, a: Mbb, b: Mbb) -> bool { for st.to_split if it[0] == a && it[1] == b return true; return false; }
    if (deferred == MI_NONE || in_split(st, deferred, to) || ms_sink_is_legal_to_break_critical_edge(i, deferred, to, break_phi_edge)) &&
       ms_sink_is_legal_to_break_critical_edge(i, from, to, break_phi_edge) {
        if !in_split(st, from, to) array_add(*st.to_split, .[from, to]);
        if deferred != MI_NONE && !in_split(st, deferred, to) array_add(*st.to_split, .[deferred, to]);
        return true;
    }
    return false;
}

ms_sink_instruction :: (st: *Ms_Sink, i: Mi, saw_store: *bool) -> bool {
    if !mi_is_safe_to_move(i, saw_store) return false;
    if mi_is_convergent(i) return false;
    break_phi_edge := false;
    parent := mfn.instrs[i].parent;
    succ := ms_sink_find_succ_to_sink_to(st, i, parent, *break_phi_edge);
    if succ == MI_NONE return false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) || !mreg_is_physical(op.reg) continue;
        if mbb_is_live_in(succ, op.reg) return false;
    }
    if mfn.blocks[succ].preds.count > 1 {
        try_break := false;
        store := ifx mi_may_load(i) then ms_sink_has_store_between(st, parent, succ, i) else true;
        if !mi_is_safe_to_move(i, *store) try_break = true;
        if !try_break && !mdt_dominates(parent, succ) try_break = true;
        if !try_break {
            c := mcyc_for(succ);
            if c != NONE && (!mcyc_is_reducible(c) || mcyc_header(c) == succ) try_break = true;
        }
        if try_break {
            ms_sink_postpone_split_critical_edge(st, i, parent, succ, break_phi_edge);
            return false;
        }
    }
    if break_phi_edge {
        ms_sink_postpone_split_critical_edge(st, i, parent, succ, break_phi_edge);
        return false;
    }
    // SkipPHIsAndLabels(begin)
    pos := mfn.blocks[succ].first;
    while pos != MI_NONE && (mi_is_phi(pos) || mi_is_position(pos)) pos = mfn.instrs[pos].next;
    // performSink: DebugLoc::getMergedLocation / getDropped (locations are not used by codegen)
    mi_move_before(i, succ, pos);
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && !(op.flags & MO_DEF) array_add_if_unique(*st.regs_to_clear_kill_flags, op.reg);
    }
    return true;
}
