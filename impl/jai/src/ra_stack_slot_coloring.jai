// StackSlotColoring: port of llvm/lib/CodeGen/StackSlotColoring.cpp (spill slots whose LiveStacks intervals don't
// overlap share one slot; then dead load/store pairs to the same slot are removed). X86 has no isStackSlotCopy.
// Uses the LiveStacks intervals the InlineSpiller built (lss, ra_inline_spiller.jai).

Ssc_Assignment :: struct {
    single: *Live_Interval;
    segs: [..] Liu_Segment;     // a LiveIntervalUnion once two intervals share the color
    has_union: bool;
}

// LiveIntervalUnion::Query(LI, LIU).checkInterference on a standalone union
ssc_union_overlaps :: (segs: [] Liu_Segment, li: *Live_Interval) -> bool {
    for s: li.segments {
        // first union segment with stop > s.start
        lo := 0; hi := segs.count;
        while lo < hi { mid := (lo + hi) / 2; if si_le(segs[mid].stop, s.start) lo = mid + 1; else hi = mid; }
        if lo < segs.count && si_lt(segs[lo].start, s.end) return true;
    }
    return false;
}

ssc_overlaps :: (a: *Ssc_Assignment, li: *Live_Interval) -> bool {
    if a.has_union return ssc_union_overlaps(a.segs, li);
    if a.single return lr_overlaps(a.single, li);
    return false;
}

ssc_union_add :: (a: *Ssc_Assignment, li: *Live_Interval) {
    u: Live_Interval_Union;
    u.segs = a.segs;
    for s: li.segments liu_insert(*u, s.start, s.end, li.reg);
    a.segs = u.segs;
}

ssc_add :: (a: *Ssc_Assignment, li: *Live_Interval) {
    if a.has_union ssc_union_add(a, li);
    else if a.single {
        a.has_union = true;
        a.segs.allocator = temp;
        ssc_union_add(a, a.single);
        ssc_union_add(a, li);
        a.single = null;
    } else a.single = li;
}

ra_stack_slot_coloring_run :: () {
    if !lss.slots.count return;
    if mfn.exposes_returns_twice return;
    num_objs := mfi_object_index_end();
    if num_objs <= 0 return;
    // ScanForSpillSlotRefs: weights from the uses (SSRefs: memory operands are rewritten below)
    b := mfn.first_block;
    while b != MI_NONE {
        m := mfn.blocks[b].first;
        while m != MI_NONE {
            for k: 0..mi_num_operands(m)-1 {
                op := mi_op(m, k);
                if op.kind != .FRAME_INDEX || op.index < 0 continue;
                ki := lss_find(cast(s32) op.index);
                if ki < 0 continue;
                if !mi_is_debug_instr(m) lss.intervals[ki].weight += lis_get_spill_weight(false, true, b);
            }
            m = mfn.instrs[m].next;
        }
        b = mfn.blocks[b].next;
    }
    // InitializeSlots (stack id 0 only: X86 spill slots are default stack)
    all_colors: [..] bool; all_colors.allocator = temp;
    array_resize(*all_colors, num_objs);
    used_colors: [..] bool; used_colors.allocator = temp;
    array_resize(*used_colors, num_objs);
    orig_align: [..] u8; orig_align.allocator = temp;
    array_resize(*orig_align, num_objs);
    orig_size: [..] s64; orig_size.allocator = temp;
    array_resize(*orig_size, num_objs);
    assignments: [..] Ssc_Assignment; assignments.allocator = temp;
    array_resize(*assignments, num_objs);
    order: [..] s64; order.allocator = temp;      // LiveStacks entries sorted by slot
    for lss.slots array_add(*order, it_index);
    for i: 1..order.count-1 { j := i; while j > 0 && lss.slots[order[j]] < lss.slots[order[j-1]] { order[j], order[j-1] = order[j-1], order[j]; j -= 1; } }
    ss_intervals: [..] *Live_Interval; ss_intervals.allocator = temp;
    for k: order {
        fi := lss.slots[k];
        if mfi_is_dead_object(fi) continue;
        array_add(*ss_intervals, lss.intervals[k]);
        orig_align[fi] = mfi_object(fi).align_log2;
        orig_size[fi] = mfi_object(fi).size;
        if mfi_object(fi).stack_id != 0 fatal("unsupported: stack slot coloring of a non-default stack id");
        all_colors[fi] = true;
    }
    stable_sort_by_weight :: (list: *[..] *Live_Interval) {
        for i: 1..list.count-1 {
            j := i;
            while j > 0 && list.*[j].weight > list.*[j-1].weight { list.*[j], list.*[j-1] = list.*[j-1], list.*[j]; j -= 1; }
        }
    }
    stable_sort_by_weight(*ss_intervals);
    find_next :: (bits: [] bool, from: s64) -> s64 { for i: from..bits.count-1 if bits[i] return i; return -1; }
    next_color := find_next(all_colors, 0);
    // ColorSlots
    slot_mapping: [..] s64; slot_mapping.allocator = temp;
    array_resize(*slot_mapping, num_objs);
    for * slot_mapping it.* = -1;
    slot_weights: [..] float32; slot_weights.allocator = temp;
    array_resize(*slot_weights, num_objs);
    changed := false;
    for li: ss_intervals {
        fi := cast(s64) li.reg - 0x4000_0000;
        // ColorSlot
        color: s64 = -1;
        share := false;
        color = find_next(used_colors, 0);
        while color != -1 {
            if !ssc_overlaps(*assignments[color], li) { share = true; break; }
            color = find_next(used_colors, color + 1);
        }
        if !share {
            color = next_color;
            used_colors[color] = true;
            next_color = find_next(all_colors, next_color + 1);
        }
        ssc_add(*assignments[color], li);
        if !share || orig_align[fi] > mfi_object(color).align_log2 mfi_object(color).align_log2 = orig_align[fi];
        if !share || orig_size[fi] > mfi_object(color).size mfi_object(color).size = orig_size[fi];
        slot_mapping[fi] = color;
        slot_weights[color] += li.weight;
        changed |= fi != color;
    }
    for li: ss_intervals li.weight = slot_weights[cast(s64) li.reg - 0x4000_0000];
    if !changed return;
    // rewrite the fixed-stack memory operands of the remapped slots, then the frame index operands
    for * mmo: mfn.mem_operands {
        if mmo.ptr_kind != .FIXED_STACK || mmo.ptr_fi < 0 || mmo.ptr_fi >= num_objs continue;
        nfi := slot_mapping[mmo.ptr_fi];
        if nfi == -1 || nfi == mmo.ptr_fi continue;
        mmo.ptr_fi = cast(s32) nfi;
    }
    b = mfn.first_block;
    while b != MI_NONE {
        m := mfn.blocks[b].first;
        while m != MI_NONE {
            for k: 0..mi_num_operands(m)-1 {
                op := mi_op(m, k);
                if op.kind != .FRAME_INDEX || op.index < 0 continue;
                nfi := slot_mapping[op.index];
                if nfi == -1 || nfi == op.index continue;
                op.index = nfi;
            }
            m = mfn.instrs[m].next;
        }
        ssc_remove_dead_stores(b);
        b = mfn.blocks[b].next;
    }
    while next_color != -1 {
        mfi_remove_stack_object(next_color);
        next_color = find_next(all_colors, next_color + 1);
    }
}

ssc_mem_bytes :: (opc: u32, load: bool) -> s64 {
    if opc == {
        case X86.MOV8rm; #through; case X86.MOV8mr; return 1;
        case X86.MOV16rm; #through; case X86.MOV16mr; return 2;
        case X86.MOV32rm; #through; case X86.MOVSSrm; #through; case X86.MOVSSrm_alt; #through; case X86.MOV32mr; #through; case X86.MOVSSmr; return 4;
        case X86.MOV64rm; #through; case X86.LD_Fp64m; #through; case X86.MOVSDrm; #through; case X86.MOVSDrm_alt; #through;
        case X86.MMX_MOVD64rm; #through; case X86.MMX_MOVQ64rm; #through;
        case X86.MOV64mr; #through; case X86.ST_FpP64m; #through; case X86.MOVSDmr; #through; case X86.MMX_MOVD64mr; #through;
        case X86.MMX_MOVQ64mr; #through; case X86.MMX_MOVNTQmr; return 8;
    }
    return 16;
}

ssc_remove_dead_stores :: (b: Mbb) {
    to_erase: [..] Mi; to_erase.allocator = temp;
    i := mfn.blocks[b].first;
    while i != MI_NONE {
        defer if i != MI_NONE i = mfn.instrs[i].next;
        first_ss, second_ss: s32;
        probable_load := i;
        load_reg := tii_is_load_from_stack_slot(i, *first_ss);
        if !load_reg continue;
        next := mfn.instrs[i].next;
        while next != MI_NONE && mi_is_debug_instr(next) { next = mfn.instrs[next].next; i = mfn.instrs[i].next; }
        if next == MI_NONE continue;
        store_reg := tii_is_store_to_stack_slot(next, *second_ss);
        if !store_reg continue;
        if first_ss != second_ss || load_reg != store_reg || first_ss == -1 ||
           ssc_mem_bytes(mfn.instrs[probable_load].opcode, true) != ssc_mem_bytes(mfn.instrs[next].opcode, false) ||
           !mfi_object(first_ss).is_spill_slot
            continue;
        // findRegisterUseOperandIdx(LoadReg, isKill = true)
        kills := false;
        for k: 0..mi_num_operands(next)-1 {
            op := mi_op(next, k);
            if op.kind == .REGISTER && !(op.flags & MO_DEF) && op.reg == load_reg && (op.flags & MO_KILL) { kills = true; break; }
        }
        if kills array_add(*to_erase, probable_load);
        array_add(*to_erase, next);
        i = mfn.instrs[i].next;
    }
    for to_erase {
        sl_remove_machine_instr_from_maps(it);
        mi_erase(it);
    }
}
