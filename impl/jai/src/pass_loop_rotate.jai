// LoopRotate: turn a loop with a top test into one with a bottom test.
// Port of llvm/lib/Transforms/Scalar/LoopRotation.cpp (LoopRotatePass::run) and
// llvm/lib/Transforms/Utils/LoopRotationUtils.cpp (LoopRotate::processLoop/rotateLoop/simplifyLoopLatch,
// RewriteUsesOfClonedInstructions, profitableToRotateLoopExitingLatch, updateBranchWeights, shouldSpeculateInstrs),
// with CodeMetrics (collectEphemeralValues, analyzeBasicBlock; llvm/lib/Analysis/CodeMetrics.cpp),
// insertDebugValuesForPHIs (Local.cpp), MergeBlockIntoPredecessor / FoldSingleEntryPHINodes /
// RemoveRedundantDbgInstrs (BasicBlockUtils.cpp), Loop::setLoopID (LoopInfo.cpp).
//
// The header cost is TTI::getInstructionCost(TCK_CodeSize) (tti.jai), summed by CodeMetrics::analyzeBasicBlock.

lr_opts: struct {
    rotation_max_header_size: s64 = 16;            // -rotation-max-header-size
    rotation_prepare_for_lto := false;             // -rotation-prepare-for-lto
    enable_header_dup_at_minsize := false;         // -enable-loop-header-duplication-at-minsize
};

Loop_Rotate :: struct {
    max_header_size: s64;
    li: *Loop_Info;
    ac: *Assumption_Cache;
    dt: *Dom_Tree;
    mssau: *Mssa_Updater;
    rotation_only: bool;
    is_util_mode: bool;
    prepare_for_lto: bool;
    check_exit_count: bool;
}

// ---------------------------------------------------------------- small IR utilities

// BasicBlock::hasAddressTaken: a blockaddress constant refers to the block
block_has_address_taken :: (b: Value_Id) -> bool {
    u := ir.v_first_use[b];
    while u != NONE {
        if vkind(ir.u_user[u]) == .C_BLOCKADDR return true;
        u = ir.u_next[u];
    }
    return false;
}

// getUniquePredecessor: block_unique_predecessor (ic_core.jai)
// getUniqueSuccessor
block_unique_successor :: (b: Value_Id) -> Value_Id {
    t := block_terminator(b);
    if t == NONE return NONE;
    n := num_successors(t);
    if n == 0 return NONE;
    s := get_successor(t, 0);
    for k: 1..n-1 if get_successor(t, k) != s return NONE;
    return s;
}

// Debug-record lists: `inst(i).records` are the records before i.
records_take :: (i: Value_Id) -> u32 { r := inst(i).records; inst(i).records = 0; return r; }
records_prepend :: (i: Value_Id, first: u32) {
    if first == 0 return;
    x := first;
    while true {
        dbgr(x).owner = i;
        if dbgr(x).next == 0 break;
        x = dbgr(x).next;
    }
    dbgr(x).next = inst(i).records;
    inst(i).records = first;
}
records_append :: (i: Value_Id, first: u32) { attach_records_before(i, first); }

// Instruction::moveBefore(I) (not moveBeforePreserving): the records of i stay where they were (they fall onto the
// next instruction), and i absorbs the records attached to the position it is inserted at.
inst_move_before_dbg :: (i: Value_Id, pos: Value_Id) {
    if inst(i).records && inst_next(i) != pos {
        nx := inst_next(i);
        assert(nx != NONE, "moving a terminator with debug records");
        records_prepend(nx, records_take(i));
    }
    inst_unlink(i);
    inst_insert_before(i, pos);
    if inst(pos).records records_append(i, records_take(pos));
}

// Instruction::clone: operands (with phi blocks / case values), flags, payload, attributes and all metadata; no
// name, no parent, no debug records
inst_clone :: (i: Value_Id) -> Value_Id { return ic_clone_inst(i); }   // ic_core.jai

// AssumptionCache::registerAssumption
ac_register_assumption :: (ac: *Assumption_Cache, ci: Value_Id) {
    if !ac.scanned return;   // found when the function is scanned later
    array_add(*ac.assumes, ci);
    ac_update_affected_values(ac, ci);
}

// DbgRecord::clone, attached at the end of `to`'s records
dbgr_clone_onto :: (r: u32, to: Value_Id) -> u32 {
    nr := dbgr(r).*;
    nr.next = 0;
    nr.owner = NONE;
    array_add(*ir.dbg_records, nr);
    id := cast(u32) ir.dbg_records.count;
    dbgr_restamp(id);
    attach_records_before(to, id);
    if dbg_index.fn != NONE dbgr_index_record(id);
    return id;
}

// Instruction::cloneDebugInfoFrom(From, FromHere): clones From's records starting at `from_here` onto the end of
// `to`'s records; returns the new records
clone_debug_info_from :: (to: Value_Id, from: Value_Id, from_here: u32, out: *[..] u32) {
    out.count = 0;
    // from_here must be one of from's records
    x := inst(from).records;
    while x != 0 && x != from_here x = dbgr(x).next;
    while x != 0 {
        nx := dbgr(x).next;
        array_add(out, dbgr_clone_onto(x, to));
        x = nx;
    }
}

// The location operands of a record (location_ops())
dbgr_location_ops :: (r: u32, out: *[..] Value_Id) {
    out.count = 0;
    dbgr_values_of_loc(dbgr(r).loc, out);
}

// RemapDbgRecordRange(M, Range, VM, RF_NoModuleLevelChanges | RF_IgnoreMissingLocals)
remap_dbg_records :: (recs: [] u32, vm: *Table(Value_Id, Value_Id)) {
    for r: recs {
        rec := dbgr(r);
        if rec.kind == .LABEL continue;
        if rec.kind == .ASSIGN {
            // the address (unmapped: unchanged); the DIAssignID maps to itself (RF_NoModuleLevelChanges)
            a := rec.addr;
            if a != NONE && ir.mds[a].kind == .VALUE {
                found, nv := table_find(vm, ir.mds[a].value);
                if found && nv != ir.mds[a].value { rec.addr = md_value(nv); if dbg_index.fn != NONE dbgr_index_add(nv, r); }
            }
            at_assign_restamp(r);
        }
        loc := rec.loc;
        if loc == NONE continue;
        if ir.mds[loc].kind == .VALUE {
            found, nv := table_find(vm, ir.mds[loc].value);
            if found && nv != ir.mds[loc].value {
                rec.loc = md_value(nv);
                if dbg_index.fn != NONE dbgr_index_add(nv, r);
            }
            continue;
        }
        // a DIArgList (Mapper::remapDbgRecord): map every operand (a local missing from the map is ignored,
        // anything else maps to itself); when something changed, replaceVariableLocationOp for each mapped operand
        vals: [..] Value_Id; vals.allocator = temp;
        dbgr_values_of_loc(loc, *vals);
        new_vals: [..] Value_Id; new_vals.allocator = temp;
        same := true;
        for v: vals {
            found, nv := table_find(vm, v);
            if !found nv = ifx vkind(v) == .INST || vkind(v) == .ARGUMENT then NONE else v;
            array_add(*new_vals, nv);
            if nv != v same = false;
        }
        if same continue;
        for k: 0..vals.count - 1 if new_vals[k] != NONE dbgr_replace_variable_location_op_idx(r, cast(u32) k, new_vals[k]);
    }
}

// ---------------------------------------------------------------- CodeMetrics

// CodeMetrics::collectEphemeralValues(L, AC, EphValues)
collect_ephemeral_values :: (li: *Loop_Info, l: Loop_Id, ac: *Assumption_Cache, eph: *Table(Value_Id, bool)) {
    visited: Table(Value_Id, bool); visited.allocator = temp;
    work: [..] Value_Id; work.allocator = temp;
    append_spec_ops :: (v: Value_Id, visited: *Table(Value_Id, bool), work: *[..] Value_Id) {
        if !is_inst(v) return;
        n := nops(v);
        if n > 0 for k: 0..n-1 {
            o := op(v, k);
            if o == NONE || table_contains(visited, o) continue;
            table_set(visited, o, true);
            if is_inst(o) && !may_have_side_effects(o) && !is_terminator(inst_op(o)) array_add(work, o);
        }
    }
    for a: ac_assumptions(ac).* {
        if vkind(a) != .INST continue;   // a null handle (erased)
        if !li_contains(li, l, inst_block(a)) continue;
        if table_contains(eph, a) continue;
        table_set(eph, a, true);
        append_spec_ops(a, *visited, *work);
    }
    i := 0;
    while i < work.count {
        v := work[i];
        i += 1;
        all := true;
        u := ir.v_first_use[v];
        while u != NONE { if !table_contains(eph, ir.u_user[u]) { all = false; break; } u = ir.u_next[u]; }
        if !all continue;
        table_set(eph, v, true);
        append_spec_ops(v, *visited, *work);
    }
}

Code_Metrics :: struct {
    not_duplicatable: bool;
    convergent: bool;
    num_insts: Cost;
    num_inline_candidates: s64;
}

// CodeMetrics::analyzeBasicBlock(BB, TTI, EphValues, PrepareForLTO)
analyze_basic_block :: (m: *Code_Metrics, t: *Tti, b: Value_Id, eph: *Table(Value_Id, bool), prepare_for_lto: bool) {
    for i: block_insts(b) {
        if table_contains(eph, i) continue;
        if is_call_base(i) {
            callee := call_called_function(i);
            if callee != NONE {
                lowered := tti_is_lowered_to_call(callee);
                if !call_has_fn_attr(i, .NoInline) && lowered &&
                   ((glob(callee).linkage == .INTERNAL && fn_has_one_live_use(callee)) || prepare_for_lto)
                    m.num_inline_candidates += 1;
            }
        }
        is_cci := is_call_base(i) && begins_with(call_intrinsic(i), "llvm.experimental.convergence.");   // ConvergenceControlInst
        if type_kind(vtype(i)) == .TOKEN && !is_cci {
            // isUsedOutsideOfBlock
            u := ir.v_first_use[i];
            while u != NONE {
                user := ir.u_user[u];
                ub := inst_block(user);
                if inst_op(user) == .PHI ub = ir.u_aux[u];
                if ub != b { m.not_duplicatable = true; break; }
                u = ir.u_next[u];
            }
        }
        if is_call_base(i) {
            if call_has_fn_attr(i, .NoDuplicate) m.not_duplicatable = true;
            // any convergence kind (controlled, extended-loop or uncontrolled) stops the rotation
            if call_has_fn_attr(i, .Convergent) m.convergent = true;
        }
        m.num_insts = cost_add(m.num_insts, tti_instruction_cost(t, i, TCK_CODE_SIZE));
    }
    term := block_terminator(b);
    if term != NONE && inst_op(term) == .INDIRECTBR m.not_duplicatable = true;
}

// Function::hasOneLiveUse: one use that is not a dead constant user
fn_has_one_live_use :: (f: Value_Id) -> bool {
    n := 0;
    u := ir.v_first_use[f];
    while u != NONE {
        user := ir.u_user[u];
        dead_const := is_constant_kind(vkind(user)) && !is_global_value(vkind(user)) && !has_uses(user);
        if !dead_const n += 1;
        u = ir.u_next[u];
    }
    return n == 1;
}

// ---------------------------------------------------------------- block merging (BasicBlockUtils.cpp)

// FoldSingleEntryPHINodes
fold_single_entry_phi_nodes :: (b: Value_Id) -> bool {
    first := block_first(b);
    if first == NONE || inst_op(first) != .PHI return false;
    while true {
        pn := block_first(b);
        if pn == NONE || inst_op(pn) != .PHI break;
        if phi_value(pn, 0) != pn rauw_with_metadata(pn, phi_value(pn, 0));
        else rauw_with_metadata(pn, const_poison(vtype(pn)));
        erase_inst_with_metadata(pn);
    }
    return true;
}

// BasicBlock::eraseFromParent for an emptied block (validateDeleteBB already left only `unreachable`)
erase_block :: (b: Value_Id) {
    while block_last(b) != NONE {
        i := block_last(b);
        if has_uses(i) rauw_with_metadata(i, const_poison(vtype(i)));
        if inst(i).records { while inst(i).records dbgr_erase(inst(i).records); }
        erase_inst_with_metadata(i);
    }
    f := block_fn(b);
    fn_unlink_block(f, b);
    if vname(b).count set_name(b, "");
    ir.v_kind[b] = .DEAD;
}

// HasLoopOrEntryConvergenceToken (BasicBlockUtils.cpp)
has_loop_or_entry_convergence_token :: (bb: Value_Id) -> bool {
    for i: block_insts(bb) if call_iid(i) == IID_EXPERIMENTAL_CONVERGENCE_LOOP || call_iid(i) == IID_EXPERIMENTAL_CONVERGENCE_ENTRY return true;
    return false;
}
// MergeBlockIntoPredecessor(BB, DTU (eager, or lazy when `lazy` is given), LI, MSSAU, MemDep = null,
// PredecessorWithTwoSuccessors). A lazy DomTreeUpdater queues the updates and the deleted block in `lazy`
// (lazy_dtu_flush applies them). MemDep is not a parameter: its only caller (GVN) passes a MemDep with empty caches,
// for which removeInstruction / invalidateCachedPredecessors do nothing.
Lazy_Dtu :: struct { dt: *Dom_Tree; pending: [..] Dom_Update; deleted: [..] Value_Id; }
lazy_dtu_flush :: (l: *Lazy_Dtu) {
    if l.dt && l.pending.count dt_apply_updates(l.dt, l.pending);
    l.pending.count = 0;
    for l.deleted {
        if l.dt && dt_node(l.dt, it) >= 0 dt_erase_node(l.dt, it);
        erase_block(it);
    }
    l.deleted.count = 0;
}
// `direct_dt` is the DominatorTree parameter (DTU = null): BB's children are moved to PredBB and BB's node erased.
merge_block_into_predecessor :: (bb: Value_Id, dt: *Dom_Tree, li: *Loop_Info, mssau: *Mssa_Updater, pred_with_two_succs := false, lazy: *Lazy_Dtu = null, direct_dt: *Dom_Tree = null) -> bool {
    if block_has_address_taken(bb) return false;
    pred := block_unique_predecessor(bb);
    if pred == NONE return false;
    if pred == bb return false;
    pti := block_terminator(pred);
    po := inst_op(pti);
    if po == .CATCHSWITCH || po == .CATCHRET || po == .CLEANUPRET || po == .INVOKE || po == .RESUME || po == .CALLBR return false;
    if may_have_side_effects(pti) return false;
    if !pred_with_two_succs && block_unique_successor(pred) != bb return false;
    new_succ: Value_Id = NONE;
    fall_thru: u32 = 0;
    if pred_with_two_succs {
        if po != .CONDBR return false;
        jmp := block_terminator(bb);
        if inst_op(jmp) != .BR return false;
        new_succ = get_successor(jmp, 0);
        fall_thru = ifx get_successor(pti, 0) == bb then cast(u32) 0 else 1;
    }
    for pn: block_insts(bb) {
        if inst_op(pn) != .PHI break;
        n := nops(pn);
        for k: 0..n-1 if phi_value(pn, k) == pn return false;
    }
    if has_loop_or_entry_convergence_token(bb) && has_loop_or_entry_convergence_token(pred) return false;

    first := block_first(bb);
    if first != NONE && inst_op(first) == .PHI fold_single_entry_phi_nodes(bb);

    if direct_dt {
        pn := dt_node(direct_dt, pred);
        if pn >= 0 {
            bn := dt_node(direct_dt, bb);
            kids: [..] s32; kids.allocator = temp;
            c := direct_dt.nodes[bn].first_child;
            while c >= 0 { array_add(*kids, c); c = direct_dt.nodes[c].sibling; }
            for kids dt_set_idom(direct_dt, it, pn);
        }
    }
    // DTU updates: inserts first, then deletes
    updates: [..] Dom_Update; updates.allocator = temp;
    if dt {
        succ_pred: [..] Value_Id; succ_pred.allocator = temp;
        block_successors(pred, *succ_pred);
        succs: [..] Value_Id; succs.allocator = temp;
        block_successors(bb, *succs);
        seen: [..] Value_Id; seen.allocator = temp;
        for s: succs {
            in_pred := false;
            for succ_pred if it == s in_pred = true;
            if in_pred continue;
            dup := false;
            for seen if it == s dup = true;
            if dup continue;
            array_add(*seen, s);
            array_add(*updates, .{true, pred, s});
        }
        seen.count = 0;
        for s: succs {
            dup := false;
            for seen if it == s dup = true;
            if dup continue;
            array_add(*seen, s);
            array_add(*updates, .{false, bb, s});
        }
        array_add(*updates, .{false, pred, bb});
    }

    sti := block_terminator(bb);
    start := block_first(bb);
    if start == sti start = pti;

    // PredBB->splice(PTI, BB, BB->begin(), STI) with its debug-record rules (Dest = PTI without head bit,
    // First = begin() with head bit, Last = STI reading its records)
    if block_first(bb) == sti {
        // spliceDebugInfoEmptyBlock: STI's records go to the end of PTI's
        if inst(sti).records records_append(pti, records_take(sti));
    } else {
        dest_recs := records_take(pti);
        if inst(sti).records records_prepend(pti, records_take(sti));
        move_first := block_first(bb);
        x := move_first;
        while x != sti {
            nx := inst_next(x);
            inst_unlink(x);
            inst_insert_before(x, pti);
            x = nx;
        }
        if dest_recs records_prepend(move_first, dest_recs);
    }
    if mssau mssau_move_all_after_merge_blocks(mssau, bb, pred, start);

    // BB->replaceAllUsesWith(PredBB): uses, then replaceSuccessorsPhiUsesWith
    replace_all_uses_with(bb, pred);
    block_replace_successors_phi_uses_with(bb, bb, pred);

    if pred_with_two_succs {
        erase_inst_with_metadata(block_last(bb));
        block_append_inst(bb, new_inst(.UNREACHABLE, ir.t_void, 0));
        set_successor(pti, fall_thru, new_succ);
    } else {
        // PredBB->back().eraseFromParent(): its records fall off the end and are flushed onto the moved terminator
        pend := records_take(pti);
        erase_inst_with_metadata(pti);
        t := block_last(bb);
        inst_unlink(t);
        block_append_inst(pred, t);
        if pend records_append(t, pend);
        block_append_inst(bb, new_inst(.UNREACHABLE, ir.t_void, 0));
        if mssau mssau_move_terminator_to_end(mssau, pred);
    }
    if vname(pred).count == 0 && vname(bb).count take_name(pred, bb);
    if li li_remove_block(li, bb);
    if lazy {
        for updates if it.from != it.to array_add(*lazy.pending, it);
        array_add(*lazy.deleted, bb);   // DTU->deleteBB (lazy): the block keeps only its `unreachable` until flushed
        return true;
    }
    if dt && updates.count dt_apply_updates(dt, updates);
    if direct_dt direct_dt.dfs_valid = false;
    if direct_dt && dt_node(direct_dt, bb) >= 0 dt_erase_node(direct_dt, bb);
    // DeleteDeadBlock(BB, DTU): detachDeadBlocks (no successors left), DTU->deleteBB
    if dt && dt_node(dt, bb) >= 0 dt_erase_node(dt, bb);
    erase_block(bb);
    return true;
}

// DebugVariable key (variable, fragment, inlinedAt) as a string
dbg_variable_key :: (r: u32, with_fragment: bool) -> string {
    rec := dbgr(r);
    has, off, size := false, cast(u64) 0, cast(u64) 0;
    if with_fragment has, off, size = diexpr_fragment(rec.expr);
    ia := ifx rec.dbg != NONE then diloc_inlined_at(rec.dbg) else NONE;
    return tprint("%:%:%:%:%", rec.var, has, off, size, ia);
}

// remove_redundant_dbg_instrs (RemoveRedundantDbgInstrs) is in salvage_debug.jai

// Loop::setLoopID
li_set_loop_id :: (li: *Loop_Info, l: Loop_Id, id: Md_Id) {
    latches: [..] Value_Id; latches.allocator = temp;
    li_loop_latches(li, l, *latches);
    for latches set_metadata(block_terminator(it), MD_LOOP_KIND, id);
}

// insertDebugValuesForPHIs (Local.cpp)
insert_debug_values_for_phis :: (bb: Value_Id, inserted: [] Value_Id) {
    if inserted.count == 0 return;
    phi_rec: Table(Value_Id, u32); phi_rec.allocator = temp;
    vals: [..] Value_Id; vals.allocator = temp;
    for i: block_insts(bb) {
        x := inst(i).records;
        while x != 0 {
            if dbgr(x).kind != .LABEL {
                dbgr_location_ops(x, *vals);
                for v: vals if is_phi(v) && !table_contains(*phi_rec, v) table_set(*phi_rec, v, x);
            }
            x = dbgr(x).next;
        }
    }
    if phi_rec.count == 0 return;
    New :: struct { parent: Value_Id; old: u32; rec: Dbg_Record; }
    news: [..] New; news.allocator = temp;
    for phi: inserted {
        parent := inst_block(phi);
        fnp := block_first_non_phi(parent);
        if fnp != NONE && is_eh_pad(fnp) continue;
        n := nops(phi);
        for k: 0..n-1 {
            vi := phi_value(phi, k);
            found, old := table_find(*phi_rec, vi);
            if !found continue;
            idx := -1;
            for news if it.parent == parent && it.old == old { idx = it_index; break; }
            if idx < 0 {
                nr: New; nr.parent = parent; nr.old = old; nr.rec = dbgr(old).*;
                nr.rec.next = 0; nr.rec.owner = NONE;
                array_add(*news, nr);
                idx = news.count - 1;
            }
            rec := *news[idx].rec;
            if rec.loc != NONE && ir.mds[rec.loc].kind == .VALUE {
                if ir.mds[rec.loc].value == vi rec.loc = md_value(phi);
            } else if rec.loc != NONE && is_di(rec.loc, .ARG_LIST) {
                // replaceVariableLocationOp(VI, PHI) on a DIArgList: every operand that is VI becomes PHI
                mds: [..] Md_Id; mds.allocator = temp;
                changed := false;
                n := ir.mds[rec.loc].nops;
                for k: 0..cast(s64) n - 1 {
                    o := md_op(rec.loc, cast(u32) k);
                    if o != NONE && ir.mds[o].kind == .VALUE && ir.mds[o].value == vi { array_add(*mds, md_value(phi)); changed = true; }
                    else array_add(*mds, o);
                }
                if changed rec.loc = di_arg_list_get(mds);
            } else fatal("insertDebugValuesForPHIs: unexpected record location");
        }
    }
    for news {
        array_add(*ir.dbg_records, it.rec);
        id := cast(u32) ir.dbg_records.count;
        dbgr_restamp(id);
        // insertDbgRecordBefore(DR, getFirstInsertionPt()) with the head bit: at the front
        pt := block_first_insertion_pt(it.parent);
        records_prepend(pt, id);
        if dbg_index.fn != NONE dbgr_index_record(id);
    }
}

// ---------------------------------------------------------------- LoopRotationUtils.cpp

// RewriteUsesOfClonedInstructions
rewrite_uses_of_cloned_instructions :: (orig_header: Value_Id, orig_ph: Value_Id, vm: *Table(Value_Id, Value_Id), inserted: *[..] Value_Id) {
    for :early_inc block_insts(orig_header) {
        if inst_op(it) != .PHI break;
        phi_remove_incoming_block(it, orig_ph);
    }
    ssa: Ssa_Updater;
    ssa.inserted_phis = inserted;
    f := block_fn(orig_header);
    i := block_first(orig_header);
    while i != NONE {
        v := i;
        i = inst_next(i);
        if !has_uses(v) continue;
        found, pre := table_find(vm, v);
        if !found pre = NONE;
        ssa_init(*ssa, vtype(v), vname(v));
        pse_forget_value(v);   // if (SE) SE->forgetValue(OrigHeaderVal)
        ssa_add_available(*ssa, orig_header, v);
        ssa_add_available(*ssa, orig_ph, pre);
        u := ir.v_first_use[v];
        while u != NONE {
            nx := ir.u_next[u];
            user := ir.u_user[u];
            if inst_op(user) != .PHI {
                ub := inst_block(user);
                if ub == orig_header { u = nx; continue; }
                if ub == orig_ph { use_set(u, pre); u = nx; continue; }
            }
            ssa_rewrite_use(*ssa, u);
            u = nx;
        }
        dvrs: [..] u32; dvrs.allocator = temp;
        find_dbg_users(f, v, *dvrs, true);
        for r: dvrs {
            ub := inst_block(dbgr(r).owner);
            if ub == orig_header continue;
            nv: Value_Id;
            if ub == orig_ph nv = pre;
            else if ssa_has_value(*ssa, ub) nv = ssa_value_in_middle(*ssa, ub);
            else nv = const_poison(vtype(v));
            dbgr_replace_variable_location_op(r, v, nv);
        }
        // the SSAUpdater may have inserted phis at the front of orig_header: they precede `i`, as in LLVM
    }
}

// profitableToRotateLoopExitingLatch(L, SE)
profitable_to_rotate_loop_exiting_latch :: (li: *Loop_Info, l: Loop_Id, check_exit_count: bool) -> bool {
    header := li_header(li, l);
    bi := block_terminator(header);
    header_exit := get_successor(bi, 0);
    if li_contains(li, l, header_exit) header_exit = get_successor(bi, 1);
    for pn: block_insts(header) {
        if inst_op(pn) != .PHI break;
        other := false;
        u := ir.v_first_use[pn];
        while u != NONE { if inst_block(ir.u_user[u]) != header_exit { other = true; break; } u = ir.u_next[u]; }
        if other continue;
        return true;
    }
    // if (SE && isa<SCEVCouldNotCompute>(SE->getExitCount(L, Latch)) && !isa<...>(SE->getExitCount(L, Header)))
    if check_exit_count && scev_pass_se {
        se = scev_pass_se;
        if sc_get_exit_count(l, li_loop_latch(li, l)) == SCEV_CNC && sc_get_exit_count(l, header) != SCEV_CNC return true;
    }
    return false;
}

// getBranchWeightMDNode + extractFromBranchWeightMD32 (isBranchWeightMD: >= 3 operands, "branch_weights" first,
// an optional "expected" origin)
branch_weights_of :: (t: Value_Id) -> (md: Md_Id, w: [] u32) {
    m := get_metadata(t, md_fixed("prof"));
    if m == NONE || !md_is_node(m) || md_nops(m) < 3 return NONE, .[];
    s := md_op(m, 0);
    if s == NONE || ir.mds[s].kind != .STRING || ir.mds[s].str != "branch_weights" return NONE, .[];
    first: u32 = 1;
    o1 := md_op(m, 1);
    if o1 != NONE && ir.mds[o1].kind == .STRING && ir.mds[o1].str == "expected" first = 2;
    w := NewArray(md_nops(m) - first, u32,, allocator = temp);
    for k: first..md_nops(m)-1 {
        c := md_const_int_op(m, k);
        assert(c != NONE, "Malformed branch_weight in MD_prof node");
        w[k - first] = cast(u32) const_int_zext(c);
    }
    return m, w;
}

// setBranchWeights(I, Weights, IsExpected = false)
set_branch_weights :: (t: Value_Id, w: [] u32) {
    ops: [..] Md_Id; ops.allocator = temp;
    array_add(*ops, md_string("branch_weights"));
    i32 := type_int(32);
    for w array_add(*ops, md_value(const_int(i32, it)));
    set_metadata(t, md_fixed("prof"), md_tuple(ops, false));
}

// updateBranchWeights
update_branch_weights :: (phbi: Value_Id, loop_bi: Value_Id, has_cond_ph: bool, swapped: bool) {
    wmd, w := branch_weights_of(phbi);
    if wmd == NONE return;
    lmd := branch_weights_of(loop_bi);
    if wmd != lmd return;
    if w.count != 2 return;
    exit_w := w[0]; back_w := w[1];
    if swapped { t := exit_w; exit_w = back_w; back_w = t; }
    ew0, ew1, enter_w, loopback_w: u32;
    if exit_w > 0 && back_w > 0 {
        ew0 = 0;
        if has_cond_ph {
            if back_w >= exit_w {
                ew0 = 1;
                while exit_w < 127 + ew0 {
                    hb: u32 = 0x8000_0000;
                    if (back_w & hb) != 0 || (exit_w & hb) != 0 break;
                    back_w <<= 1;
                    exit_w <<= 1;
                }
            } else ew0 = exit_w - back_w;
        } else {
            if exit_w > back_w back_w = exit_w;
        }
        ew1 = exit_w - ew0;
        enter_w = ew1;
        loopback_w = back_w - enter_w;
    } else if exit_w == 0 {
        if back_w == 0 { ew0 = 0; ew1 = 0; enter_w = 0; loopback_w = 0; }
        else { ew0 = 0; ew1 = 0; enter_w = 1; loopback_w = back_w; }
    } else {
        ew0 = 1; ew1 = 1; enter_w = 0; loopback_w = 0;
    }
    lw: [2] u32;
    lw[0] = ifx swapped then loopback_w else ew1;
    lw[1] = ifx swapped then ew1 else loopback_w;
    set_branch_weights(loop_bi, lw);
    if has_cond_ph {
        pw: [2] u32;
        pw[0] = ifx swapped then enter_w else ew0;
        pw[1] = ifx swapped then ew0 else enter_w;
        set_branch_weights(phbi, pw);
    }
}

// Loop::hasLoopInvariantOperands
li_has_loop_invariant_operands :: (li: *Loop_Info, l: Loop_Id, i: Value_Id) -> bool {
    n := nops(i);
    if n > 0 for k: 0..n-1 if !li_is_loop_invariant(li, l, op(i, k)) return false;
    return true;
}

// Hash key of a debug record for duplicate detection: (location ops, variable, expression)
dbg_record_hash :: (r: u32) -> string {
    vals: [..] Value_Id; vals.allocator = temp;
    dbgr_location_ops(r, *vals);
    sb: String_Builder; sb.allocator = temp;
    for vals print_to_builder(*sb, "%,", it);
    print_to_builder(*sb, "|%|%", dbgr(r).var, dbgr(r).expr);
    return builder_to_string(*sb,, allocator = temp);
}

// LoopRotate::rotateLoop
lr_rotate_loop :: (lr: *Loop_Rotate, l: Loop_Id, simplified_latch: bool) -> bool {
    li := lr.li;
    if li_num_blocks(li, l) == 1 return false;
    orig_header := li_header(li, l);
    orig_latch := li_loop_latch(li, l);
    bi := block_terminator(orig_header);
    if inst_op(bi) != .CONDBR return false;
    if !li_is_loop_exiting(li, l, orig_header) return false;
    if orig_latch == NONE return false;
    if li_is_loop_exiting(li, l, orig_latch) && !simplified_latch && !lr.is_util_mode &&
       !profitable_to_rotate_loop_exiting_latch(li, l, lr.check_exit_count) return false;
    {
        eph: Table(Value_Id, bool); eph.allocator = temp;
        collect_ephemeral_values(li, l, lr.ac, *eph);
        m: Code_Metrics;
        analyze_basic_block(*m, tti_get(block_fn(orig_header)), orig_header, *eph, lr.prepare_for_lto);
        if m.not_duplicatable return false;
        if m.convergent return false;
        if !cost_valid(m.num_insts) return false;
        if m.num_insts > lr.max_header_size return false;
        if lr.prepare_for_lto && m.num_inline_candidates > 0 return false;
    }
    orig_ph := li_loop_preheader(li, l);
    if orig_ph == NONE || !li_has_dedicated_exits(li, l) return false;
    pse_forget_topmost_loop(l);                  // if (SE) { SE->forgetTopmostLoop(L);
    pse_forget_block_and_loop_dispositions();    //           SE->forgetBlockAndLoopDispositions(); }

    exit := get_successor(bi, 0);
    new_header := get_successor(bi, 1);
    swapped := li_contains(li, l, exit);
    if swapped { t := exit; exit = new_header; new_header = t; }
    assert(block_single_predecessor(new_header) != NONE, "New header doesn't have one pred!");
    fold_single_entry_phi_nodes(new_header);

    vm: Table(Value_Id, Value_Id); vm.allocator = temp;
    vm_mssa: Table(Value_Id, Value_Id); vm_mssa.allocator = temp;
    i := block_first(orig_header);
    while i != NONE && inst_op(i) == .PHI {
        table_set(*vm, i, phi_value(i, cast(u32) phi_block_index(i, orig_ph)));
        i = inst_next(i);
    }
    leb := block_terminator(orig_ph);
    seen_hashes: Table(string, bool); seen_hashes.allocator = temp;
    {
        x := inst(leb).records;
        while x != 0 { if dbgr(x).kind != .LABEL table_set(*seen_hashes, dbg_record_hash(x), true); x = dbgr(x).next; }
    }
    // the local noalias scope declarations in the header: after the rotation they are duplicated and their scopes
    // cloned
    nads: [..] Value_Id; nads.allocator = temp;
    for x: block_insts(orig_header) if call_iid(x) == IID_EXPERIMENTAL_NOALIAS_SCOPE_DECL array_add(*nads, x);
    f := block_fn(orig_header);
    presplit := fn_has_fn_attr(f, .PresplitCoroutine);
    q: Simplify_Query;
    q.dt = lr.dt; q.ac = lr.ac;
    next_dbg: u32 = ifx i != NONE then inst(i).records else 0;
    cloned: [..] u32; cloned.allocator = temp;
    atoms: [..] Atom_Entry; atoms.allocator = temp;   // ValueMap.AtomMap
    erase_seen :: (cloned: [] u32, seen: *Table(string, bool)) {
        for cloned if dbgr(it).kind != .LABEL && table_contains(seen, dbg_record_hash(it)) dbgr_erase(it);
    }
    while i != NONE {
        cur := i;
        i = inst_next(i);
        if li_has_loop_invariant_operands(li, l, cur) && !may_read_from_memory(cur) && !may_write_to_memory(cur) &&
           !is_terminator(inst_op(cur)) && inst_op(cur) != .ALLOCA && !presplit {
            if next_dbg != 0 {
                clone_debug_info_from(leb, cur, next_dbg, *cloned);
                remap_dbg_records(cloned, *vm);
                erase_seen(cloned, *seen_hashes);
            }
            next_dbg = inst(i).records;
            inst_move_before_dbg(cur, leb);
            continue;
        }
        c := inst_clone(cur);
        atom_map_instance(*atoms, get_metadata(c, 0));   // mapAtomInstance(C->getDebugLoc(), ValueMap)
        insert_at_position(c, orig_ph, leb, false);
        if next_dbg != 0 {
            clone_debug_info_from(c, cur, next_dbg, *cloned);
            remap_dbg_records(cloned, *vm);
            next_dbg = 0;
            erase_seen(cloned, *seen_hashes);
        }
        // RemapInstruction(C, ValueMap, RF_NoModuleLevelChanges | RF_IgnoreMissingLocals)
        n := nops(c);
        if n > 0 for k: 0..n-1 {
            o := op(c, k);
            if o == NONE continue;
            if vkind(o) == .MD_VALUE {
                m := ir.v_aux[o];
                // Mapper::mapValue of a LocalAsMetadata: MetadataAsValue(ValueAsMetadata(mapped value)); unmapped locals
                // stay (RF_IgnoreMissingLocals), constants and other metadata too (RF_NoModuleLevelChanges)
                if m != NONE && ir.mds[m].kind == .VALUE && !is_constant_kind(vkind(ir.mds[m].value)) {
                    found, nv := table_find(*vm, ir.mds[m].value);
                    if found && nv != NONE && nv != ir.mds[m].value set_op(c, k, md_as_value(md_value(nv)));
                }
                continue;
            }
            found, nv := table_find(*vm, o);
            if found set_op(c, k, nv);
        }
        atom_remap_source(atoms, c);   // RemapInstruction's RemapSourceAtom
        v := simplify_instruction(c, q);
        if v != NONE && li_replacement_preserves_lcssa_form(li, c, v) {
            table_set(*vm, cur, v);
            if !may_have_side_effects(c) {
                erase_inst_with_metadata(c);
                c = NONE;
            }
        } else table_set(*vm, cur, c);
        if c != NONE {
            if vname(cur).count set_name(c, vname(cur));
            if is_intrinsic_call(c, IID_ASSUME) ac_register_assumption(lr.ac, c);
            if lr.mssau table_set(*vm_mssa, cur, c);
        }
    }

    if nads.count {
        // clone the llvm.experimental.noalias.scope.decl again for the new header
        ip := block_first_non_phi(new_header);   // getFirstNonPHIIt (head bit set)
        for nad: nads {
            nn := inst_clone(nad);
            insert_at_position(nn, new_header, ip, true);
        }
        // scopes are duplicated once for OrigHeader and once for (the inserted part of) OrigPreheader
        scopes: [..] Md_Id; scopes.allocator = temp;
        for nad: nads array_add(*scopes, cast(Md_Id) ir.v_aux[call_arg(nad, 0)]);
        clone_and_adapt_no_alias_scopes(scopes, .[orig_header], "h.rot");
        _, first_decl := table_find(*vm, nads[0]);
        last := block_last(orig_ph);
        m := clone_no_alias_scopes(scopes, "pre.rot");
        x := first_decl;
        while true {
            adapt_no_alias_scopes(x, *m);
            if x == last break;
            x = inst_next(x);
        }
    }

    // fix up the phis of orig_header's successors
    succs: [..] Value_Id; succs.allocator = temp;
    block_successors(orig_header, *succs);
    for s: succs for pn: block_insts(s) {
        if inst_op(pn) != .PHI break;
        phi_add_incoming(pn, phi_value(pn, cast(u32) phi_block_index(pn, orig_header)), orig_ph);
    }
    // LoopEntryBranch->eraseFromParent(); OrigPreheader->flushTerminatorDbgRecords()
    {
        pend := records_take(leb);
        erase_inst_with_metadata(leb);
        if pend records_append(block_last(orig_ph), pend);
    }
    if lr.mssau {
        table_set(*vm_mssa, orig_header, orig_ph);
        mssau_update_for_cloned_block_into_pred(lr.mssau, orig_header, orig_ph, *vm_mssa);
    }
    inserted: [..] Value_Id; inserted.allocator = temp;
    rewrite_uses_of_cloned_instructions(orig_header, orig_ph, *vm, *inserted);
    if inserted.count insert_debug_values_for_phis(orig_header, inserted);

    li_move_to_header(li, l, new_header);
    dt := lr.dt;
    if dt {
        updates: [..] Dom_Update; updates.allocator = temp;
        array_add(*updates, .{true, orig_ph, exit});
        array_add(*updates, .{true, orig_ph, new_header});
        array_add(*updates, .{false, orig_ph, orig_header});
        if lr.mssau mssau_apply_updates(lr.mssau, updates, dt, true);
        else dt_apply_updates(dt, updates);
    }
    phbi := block_terminator(orig_ph);
    cond := op(phbi, 0);
    has_cond_ph := vkind(cond) != .C_INT || get_successor(phbi, ifx const_int_zext(cond) == 0 then cast(u32) 1 else 0) != new_header;
    update_branch_weights(phbi, bi, has_cond_ph, swapped);
    if has_cond_ph {
        o: Crit_Edge_Options;
        o.dt = dt; o.li = li; o.mssau = lr.mssau; o.preserve_lcssa = true;
        k: u32 = 0;
        while get_successor(phbi, k) != new_header k += 1;
        new_ph := split_critical_edge(phbi, k, *o);
        set_name(new_ph, tprint("%.lr.ph", vname(new_header)));
        exit_preds: [..] Value_Id; exit_preds.allocator = temp;
        block_predecessors(exit, *exit_preds);
        for ep: exit_preds {
            pl := li_loop_for(li, ep);
            if pl == NONE || li_contains(li, pl, exit) || inst_op(block_terminator(ep)) == .INDIRECTBR continue;
            et := block_terminator(ep);
            j: u32 = 0;
            while get_successor(et, j) != exit j += 1;
            split := split_critical_edge(et, j, *o);
            // ExitSplit->moveBefore(Exit)
            fn_unlink_block(f, split);
            fn_insert_block_before(f, exit, split);
        }
    } else {
        block_remove_predecessor(exit, orig_ph, true);
        nbi := create_br(new_header);
        insert_at_position(nbi, orig_ph, phbi, false);
        copy_debug_loc(nbi, phbi);
        erase_inst_with_metadata(phbi);
        if dt dt_delete_edge(dt, orig_ph, exit);
        if lr.mssau mssau_remove_edge(lr.mssau, orig_ph, exit);
    }
    pred_bb := block_unique_predecessor(orig_header);
    if merge_block_into_predecessor(orig_header, dt, li, lr.mssau) remove_redundant_dbg_instrs(pred_bb);
    return true;
}

// shouldSpeculateInstrs(Begin, End, L)
should_speculate_instrs :: (li: *Loop_Info, l: Loop_Id, begin: Value_Id, end: Value_Id) -> bool {
    seen_increment := false;
    multi_exit := li_exiting_block(li, l) == NONE;
    i := begin;
    while i != end {
        opc := inst_op(i);
        // isSafeToSpeculativelyExecute is true for every opcode the switch below accepts; the rest return false
        // either way
        if !(opc == .GEP || opc == .ADD || opc == .SUB || opc == .AND || opc == .OR || opc == .XOR || opc == .SHL ||
             opc == .LSHR || opc == .ASHR || opc == .TRUNC || opc == .ZEXT || opc == .SEXT) return false;
        if opc == {
            case .GEP; #through;
            case .ADD; #through; case .SUB; #through; case .AND; #through; case .OR; #through; case .XOR; #through;
            case .SHL; #through; case .LSHR; #through; case .ASHR;
                if opc == .GEP && !gep_has_all_constant_indices(i) return false;
                iv: Value_Id = NONE;
                if !is_constant_kind(vkind(op(i, 0))) iv = op(i, 0);
                else if !is_constant_kind(vkind(op(i, 1))) iv = op(i, 1);
                if iv == NONE return false;
                if multi_exit {
                    u := ir.v_first_use[iv];
                    while u != NONE {
                        if !li_contains_inst(li, l, ir.u_user[u]) return false;
                        u = ir.u_next[u];
                    }
                }
                if seen_increment return false;
                seen_increment = true;
            case .TRUNC; #through; case .ZEXT; #through; case .SEXT;
            case; return false;
        }
        i = inst_next(i);
    }
    return true;
}


// LoopRotate::simplifyLoopLatch
lr_simplify_loop_latch :: (lr: *Loop_Rotate, l: Loop_Id) -> bool {
    li := lr.li;
    latch := li_loop_latch(li, l);
    if latch == NONE || block_has_address_taken(latch) return false;
    jmp := block_terminator(latch);
    if inst_op(jmp) != .BR return false;
    last_exit := block_single_predecessor(latch);
    if last_exit == NONE || !li_is_loop_exiting(li, l, last_exit) return false;
    lo := inst_op(block_terminator(last_exit));
    if lo != .BR && lo != .CONDBR return false;
    if !should_speculate_instrs(li, l, block_first(latch), jmp) return false;
    merge_block_into_predecessor(latch, lr.dt, li, lr.mssau, true);
    pse_forget_block_and_loop_dispositions();   // if (SE) SE->forgetBlockAndLoopDispositions()
    return true;
}

// LoopRotate::processLoop
lr_process_loop :: (lr: *Loop_Rotate, l: Loop_Id) -> bool {
    loop_md := li_loop_id(lr.li, l);
    simplified := false;
    if !lr.rotation_only simplified = lr_simplify_loop_latch(lr, l);
    made := lr_rotate_loop(lr, l, simplified);
    if (made || simplified) && loop_md != NONE li_set_loop_id(lr.li, l, loop_md);
    return made || simplified;
}

// LoopRotatePass::run
loop_rotate_run :: (node: *Pass_Node, l: Loop_Id, lar: *Loop_Std_Results, u: *Lpm_Updater) -> Preserved {
    header_dup := true; prepare_for_lto := false; check_exit_count := false;
    name := node.name;
    if name.count > "loop-rotate".count {
        params := slice(name, "loop-rotate<".count, name.count - "loop-rotate<".count - 1);
        for p: split(params, ";") {
            enable := !begins_with(p, "no-");
            pn := ifx enable then p else slice(p, 3, p.count - 3);
            if pn == "header-duplication" header_dup = enable;
            else if pn == "prepare-for-lto" prepare_for_lto = enable;
            else if pn == "check-exit-count" check_exit_count = enable;
            else fatal("invalid LoopRotate pass parameter '%'", pn);
        }
    }
    f := lar.fn;
    minsize := fn_has_fn_attr(f, .MinSize);
    threshold: s64 = 0;
    if header_dup && (!minsize || lr_opts.enable_header_dup_at_minsize || li_has_vectorize_transformation(lar.li, l) == TM_FORCED_BY_USER)
        threshold = lr_opts.rotation_max_header_size;
    mssau_storage: Mssa_Updater;
    lr: Loop_Rotate;
    lr.max_header_size = threshold;
    lr.li = lar.li; lr.ac = lar.ac; lr.dt = lar.dt;
    if lar.mssa { mssau_storage.mssa = lar.mssa; lr.mssau = *mssau_storage; }
    lr.rotation_only = false;
    lr.is_util_mode = false;
    lr.prepare_for_lto = prepare_for_lto || lr_opts.rotation_prepare_for_lto;
    lr.check_exit_count = check_exit_count;
    if !lr_process_loop(*lr, l) return PRESERVE_ALL;
    pa := loop_pass_preserved();
    if lar.mssa preserve(*pa, .MEMORYSSA);
    return pa;
}
