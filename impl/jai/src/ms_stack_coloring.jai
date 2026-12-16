// StackColoring ("stack-coloring"): merges stack slots of allocas whose LIFETIME_START/END regions do not
// overlap. Ported from llvm/lib/CodeGen/StackColoring.cpp (LifetimeStartOnFirstUse = true,
// ProtectFromEscapedAllocas = false).
// SlotIndexes are a plain numbering here (block start, instructions in layout order, block end = next start); live
// intervals are sorted segment lists. remapInstructions rewrites frame indices and memory operands and, like LLVM,
// moves / RAUWs the IR allocas (alias analysis of later passes sees the merge).

Ms_Seg :: struct { s: s64; e: s64; }

Ms_Sc :: struct {
    num_slots: s64;
    interesting: [..] bool;
    conservative: [..] bool;
    order: [..] Mbb;                       // BasicBlockOrdering (depth_first)
    begin, end_, live_in, live_out: [..] [..] bool;   // per block (indexed by Mbb), per slot
    markers: [..] Mi;
    intervals: [..] [..] Ms_Seg;
    live_starts: [..] [..] s64;
    idx: [..] s64;                         // SlotIndexes: by Mi
    mbb_start: [..] s64;
    mbb_end: [..] s64;
}

ms_sc_apply_first_use :: (st: *Ms_Sc, slot: s64) -> bool { return !st.conservative[slot]; }

ms_sc_is_lifetime_start_or_end :: (st: *Ms_Sc, i: Mi, slots: *[..] s64, is_start: *bool) -> bool {
    o := mi_opc(i);
    if o == X86.LIFETIME_START || o == X86.LIFETIME_END {
        slot := mi_op(i, 0).index;
        if slot < 0 return false;
        if !st.interesting[slot] return false;
        array_add(slots, slot);
        if o == X86.LIFETIME_END { is_start.* = false; return true; }
        if !ms_sc_apply_first_use(st, slot) { is_start.* = true; return true; }
    } else if !mi_is_debug_instr(i) {
        found := false;
        for k: 0..mi_num_operands(i)-1 {
            op := mi_op(i, k);
            if op.kind != .FRAME_INDEX continue;
            slot := op.index;
            if slot < 0 continue;
            if st.interesting[slot] && ms_sc_apply_first_use(st, slot) { array_add(slots, slot); found = true; }
        }
        if found { is_start.* = true; return true; }
    }
    return false;
}

// depth_first(MF): preorder DFS from the entry block
ms_depth_first :: () -> [..] Mbb {
    out: [..] Mbb; out.allocator = temp;
    if mfn.first_block == MI_NONE return out;
    visited: [..] bool; visited.allocator = temp;
    array_resize(*visited, mfn.blocks.count);
    stack: [..] [2] s64; stack.allocator = temp;
    visited[mfn.first_block] = true;
    array_add(*out, mfn.first_block);
    array_add(*stack, .[cast(s64) mfn.first_block, 0]);
    while stack.count {
        top := *stack[stack.count - 1];
        succs := mfn.blocks[top.*[0]].succs;
        if top.*[1] < succs.count {
            s := succs[top.*[1]];
            top.*[1] += 1;
            if !visited[s] { visited[s] = true; array_add(*out, s); array_add(*stack, .[cast(s64) s, 0]); }
            continue;
        }
        stack.count -= 1;
    }
    return out;
}

ms_sc_bits :: (n: s64) -> [..] bool { b: [..] bool; b.allocator = temp; array_resize(*b, n); return b; }

ms_sc_collect_markers :: (st: *Ms_Sc) -> s64 {
    n := st.num_slots;
    found := 0;
    st.interesting = ms_sc_bits(n);
    st.conservative = ms_sc_bits(n);
    starts: [..] s32; starts.allocator = temp; array_resize(*starts, n);
    ends: [..] s32; ends.allocator = temp; array_resize(*ends, n);
    seen_start: [..] [..] bool; seen_start.allocator = temp;
    array_resize(*seen_start, mfn.blocks.count);
    has_seen: [..] bool; has_seen.allocator = temp; array_resize(*has_seen, mfn.blocks.count);
    st.order = ms_depth_first();
    for b: st.order {
        between := ms_sc_bits(n);
        for p: mfn.blocks[b].preds if has_seen[p] for seen_start[p] if it between[it_index] = true;
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            if mi_is_debug_instr(i) continue;
            o := mi_opc(i);
            if o == X86.LIFETIME_START || o == X86.LIFETIME_END {
                slot := mi_op(i, 0).index;
                if slot < 0 continue;
                st.interesting[slot] = true;
                if o == X86.LIFETIME_START { between[slot] = true; starts[slot] += 1; }
                else { between[slot] = false; ends[slot] += 1; }
                array_add(*st.markers, i);
                found += 1;
            } else {
                for k: 0..mi_num_operands(i)-1 {
                    op := mi_op(i, k);
                    if op.kind != .FRAME_INDEX || op.index < 0 continue;
                    if !between[op.index] st.conservative[op.index] = true;
                }
            }
        }
        if !has_seen[b] { seen_start[b] = ms_sc_bits(n); has_seen[b] = true; }
        for between if it seen_start[b][it_index] = true;
    }
    if !found return 0;
    for s: 0..n-1 if starts[s] > 1 || ends[s] > 1 st.conservative[s] = true;
    if mfn.exposes_returns_twice for * st.conservative it.* = true;
    for b: st.order {
        st.begin[b] = ms_sc_bits(n);
        st.end_[b] = ms_sc_bits(n);
        slots: [..] s64; slots.allocator = temp;
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            is_start := false;
            slots.count = 0;
            if !ms_sc_is_lifetime_start_or_end(st, i, *slots, *is_start) continue;
            if !is_start {
                slot := slots[0];
                st.begin[b][slot] = false;
                st.end_[b][slot] = true;
            } else {
                for slot: slots { st.end_[b][slot] = false; st.begin[b][slot] = true; }
            }
        }
    }
    return found;
}

ms_sc_calculate_local_liveness :: (st: *Ms_Sc) {
    n := st.num_slots;
    for b: st.order { st.live_in[b] = ms_sc_bits(n); st.live_out[b] = ms_sc_bits(n); }
    changed := true;
    lin := ms_sc_bits(n); lout := ms_sc_bits(n);
    while changed {
        changed = false;
        for b: st.order {
            for * lin it.* = false;
            for p: mfn.blocks[b].preds if st.live_out[p].count for st.live_out[p] if it lin[it_index] = true;
            for k: 0..n-1 lout[k] = (lin[k] && !st.end_[b][k]) || st.begin[b][k];
            for k: 0..n-1 if lin[k] && !st.live_in[b][k] { changed = true; st.live_in[b][k] = true; }
            for k: 0..n-1 if lout[k] && !st.live_out[b][k] { changed = true; st.live_out[b][k] = true; }
        }
    }
}

ms_seg_add :: (segs: *[..] Ms_Seg, s: s64, e: s64) {
    // LiveRange::addSegment for a single value: union, merging overlapping or adjacent segments
    ns := s; ne := e;
    out: [..] Ms_Seg; out.allocator = temp;
    inserted := false;
    for g: segs.* {
        if g.e < ns { array_add(*out, g); continue; }
        if g.s > ne {
            if !inserted { array_add(*out, .{ns, ne}); inserted = true; }
            array_add(*out, g);
            continue;
        }
        ns = min(ns, g.s); ne = max(ne, g.e);
    }
    if !inserted array_add(*out, .{ns, ne});
    segs.count = 0;
    for out array_add(segs, it);
}

ms_seg_live_at_any :: (segs: [] Ms_Seg, idxs: [] s64) -> bool {
    for x: idxs for g: segs if g.s <= x && x < g.e return true;
    return false;
}

ms_sc_calculate_live_intervals :: (st: *Ms_Sc) {
    n := st.num_slots;
    b := mfn.first_block;
    while b != MI_NONE {
        defer b = mfn.blocks[b].next;
        starts: [..] s64; starts.allocator = temp; array_resize(*starts, n);
        for * starts it.* = -1;
        in_use := ms_sc_bits(n);
        if st.live_in[b].count for st.live_in[b] if it starts[it_index] = st.mbb_start[b];
        slots: [..] s64; slots.allocator = temp;
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            is_start := false;
            slots.count = 0;
            if !ms_sc_is_lifetime_start_or_end(st, i, *slots, *is_start) continue;
            ix := st.idx[i];
            for slot: slots {
                if is_start {
                    if !in_use[slot] { array_add(*st.live_starts[slot], ix); in_use[slot] = true; }
                    if starts[slot] < 0 starts[slot] = ix;
                } else if starts[slot] >= 0 {
                    ms_seg_add(*st.intervals[slot], starts[slot], ix);
                    starts[slot] = -1;
                    in_use[slot] = false;
                }
            }
        }
        for k: 0..n-1 if starts[k] >= 0 ms_seg_add(*st.intervals[k], starts[k], st.mbb_end[b]);
    }
}

ms_stack_coloring_run :: (only_remove_markers := false) -> bool {
    st: Ms_Sc;
    st.markers.allocator = temp; st.intervals.allocator = temp; st.live_starts.allocator = temp;
    st.begin.allocator = temp; st.end_.allocator = temp; st.live_in.allocator = temp; st.live_out.allocator = temp;
    st.idx.allocator = temp; st.mbb_start.allocator = temp; st.mbb_end.allocator = temp;
    st.num_slots = mfi_num_objects();
    if !st.num_slots return false;
    array_resize(*st.begin, mfn.blocks.count); array_resize(*st.end_, mfn.blocks.count);
    array_resize(*st.live_in, mfn.blocks.count); array_resize(*st.live_out, mfn.blocks.count);
    array_resize(*st.intervals, st.num_slots); array_resize(*st.live_starts, st.num_slots);
    for * st.intervals it.allocator = temp;
    for * st.live_starts it.allocator = temp;
    num_markers := ms_sc_collect_markers(*st);
    total: s64 = 0;
    for k: 0..st.num_slots-1 total += mfi_object(k).size;
    if num_markers < 2 || total < 16 || only_remove_markers return ms_sc_remove_all_markers(*st);

    // SlotIndexes
    array_resize(*st.idx, mfn.instrs.count); array_resize(*st.mbb_start, mfn.blocks.count); array_resize(*st.mbb_end, mfn.blocks.count);
    c: s64 = 0;
    b := mfn.first_block;
    while b != MI_NONE {
        st.mbb_start[b] = c; c += 1;
        i := mfn.blocks[b].first;
        while i != MI_NONE { if !mi_is_debug_instr(i) { st.idx[i] = c; c += 1; } i = mfn.instrs[i].next; }
        st.mbb_end[b] = c;
        b = mfn.blocks[b].next;
    }

    sorted: [..] s64; sorted.allocator = temp;
    for k: 0..st.num_slots-1 array_add(*sorted, k);
    ms_sc_calculate_local_liveness(*st);
    ms_sc_calculate_live_intervals(*st);
    for k: 0..st.num_slots-1 if !st.intervals[sorted[k]].count sorted[k] = -1;
    // stable_sort: -1 last, larger objects first
    for k: 1..sorted.count-1 {
        x := sorted[k];
        j := k - 1;
        less :: (l: s64, r: s64) -> bool {
            if l == -1 return false;
            if r == -1 return true;
            return mfi_object(l).size > mfi_object(r).size;
        }
        while j >= 0 && less(x, sorted[j]) { sorted[j + 1] = sorted[j]; j -= 1; }
        sorted[j + 1] = x;
    }
    for * st.live_starts quick_sort(it.*, (a: s64, b: s64) -> s64 { return a - b; });

    remap: [..] s64; remap.allocator = temp;
    array_resize(*remap, st.num_slots);
    for * remap it.* = -1;
    changed := true;
    while changed {
        changed = false;
        for i: 0..st.num_slots-1 {
            if sorted[i] == -1 continue;
            for j: i+1..st.num_slots-1 {
                if sorted[j] == -1 continue;
                first := sorted[i]; second := sorted[j];
                if mfi_object(first).stack_id != mfi_object(second).stack_id continue;
                if !ms_seg_live_at_any(st.intervals[first], st.live_starts[second]) &&
                   !ms_seg_live_at_any(st.intervals[second], st.live_starts[first]) {
                    changed = true;
                    for g: st.intervals[second] ms_seg_add(*st.intervals[first], g.s, g.e);
                    for st.live_starts[second] array_add(*st.live_starts[first], it);
                    quick_sort(st.live_starts[first], (a: s64, b: s64) -> s64 { return a - b; });
                    remap[second] = first;
                    sorted[j] = -1;
                    al := max(mfi_object(first).align_log2, mfi_object(second).align_log2);
                    mfi_object(first).align_log2 = al;
                    mfi_ensure_max_alignment(al);
                    mfi_remove_stack_object(second);
                }
            }
        }
    }
    any_remap := false;
    for remap if it >= 0 { any_remap = true; break; }
    if any_remap {
        // expungeSlotMap
        for k: 0..st.num_slots-1 {
            if remap[k] < 0 continue;
            t := remap[k];
            while remap[t] >= 0 { t = remap[t]; remap[k] = t; }
        }
        ms_sc_remap_instructions(*st, remap);
    }
    return ms_sc_remove_all_markers(*st);
}

ms_sc_remove_all_markers :: (st: *Ms_Sc) -> bool {
    n := st.markers.count;
    for st.markers mi_erase(it);
    st.markers.count = 0;
    return n != 0;
}

ms_sc_remap_instructions :: (st: *Ms_Sc, remap: [] s64) {
    // the alloca of each merged slot -> the alloca of the slot it now lives in (MMO values), SSP layout
    merged: [..] Value_Id; merged.allocator = temp;
    alloca_to: Table(Value_Id, Value_Id); alloca_to.allocator = temp;
    for to, from: remap {
        if to < 0 continue;
        fa := mfi_object(from).alloca; ta := mfi_object(to).alloca;
        if fa != NONE && ta != NONE {
            table_set(*alloca_to, fa, ta);
            // the IR follows (AA of later passes): To moves before From, From's uses go to To (metadata uses
            // become poison first); the From alloca itself stays. Opaque pointers: no bitcast.
            if inst(fa).parent == inst(ta).parent && comes_before(fa, ta) inst_move_before(ta, fa);
            md_value_replace(fa, const_poison(vtype(fa)));
            replace_all_uses_with(fa, ta);
            print_state.dirty = true;   // the printer's cached slot numbers
            array_add_if_unique(*merged, fa); array_add_if_unique(*merged, ta);
        }
        fk := mfi_object(from).ssp_layout; tk := mfi_object(to).ssp_layout;
        // SSPLK_None = 0, LargeArray = 1, SmallArray = 2, AddrOf = 3
        if fk != 0 && (tk == 0 || (tk != 1 && fk != 3)) mfi_object(to).ssp_layout = fk;
    }
    b := mfn.first_block;
    while b != MI_NONE {
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            o := mi_opc(i);
            if o == X86.LIFETIME_START || o == X86.LIFETIME_END continue;
            for m: mfn.instrs[i].mem_ops {
                mm := *mfn.mem_operands[m];
                if mm.ptr_kind == .IR_VALUE {
                    found, to := table_find(*alloca_to, mm.ptr_value);
                    if found mm.ptr_value = to;
                }
            }
            for k: 0..mi_num_operands(i)-1 {
                op := mi_op(i, k);
                if op.kind != .FRAME_INDEX || op.index < 0 continue;
                if remap[op.index] < 0 continue;
                op.index = remap[op.index];
            }
            for m: mfn.instrs[i].mem_ops {
                mm := *mfn.mem_operands[m];
                if mm.ptr_kind == .FIXED_STACK && mm.ptr_fi >= 0 && remap[mm.ptr_fi] >= 0 mm.ptr_fi = cast(s32) remap[mm.ptr_fi];
                // AA metadata that may describe a merged alloca is dropped
                if mm.ptr_kind == .IR_VALUE && (mm.tbaa != NONE || mm.scope != NONE || mm.noalias != NONE || mm.tbaa_struct != NONE) {
                    objs: [..] Value_Id; objs.allocator = temp;
                    get_underlying_objects(mm.ptr_value, *objs);
                    conflict := objs.count == 0;
                    for v: objs if array_find(merged, v) { conflict = true; break; }
                    if conflict { mm.tbaa = NONE; mm.tbaa_struct = NONE; mm.scope = NONE; mm.noalias = NONE; }
                }
            }
        }
        b = mfn.blocks[b].next;
    }
}
