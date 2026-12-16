// SlotIndexes: port of llvm/include/llvm/CodeGen/SlotIndexes.h and llvm/lib/CodeGen/SlotIndexes.cpp.
//
// The IndexList is a table of entries (`sli.entries`, linked by prev/next like LLVM's simple_ilist); a Slot_Index is
// the packed pair (entry id << 2 | slot), so it survives renumbering exactly like LLVM's PointerIntPair<entry, slot>.
// Comparisons go through the entry's current index (si_raw). One function at a time: the global `sli`.

Slot_Index :: u32;
SI_INVALID :: cast(Slot_Index) 0xFFFF_FFFF;

SLOT_BLOCK         :: 0;
SLOT_EARLY_CLOBBER :: 1;
SLOT_REGISTER      :: 2;
SLOT_DEAD          :: 3;
SLOT_COUNT         :: 4;
SI_INSTR_DIST      :: 4 * SLOT_COUNT;

Index_List_Entry :: struct {
    mi:    Mi = MI_NONE;
    index: u32;
    prev:  u32 = MI_NONE;
    next:  u32 = MI_NONE;
}

Slot_Indexes :: struct {
    entries:   [..] Index_List_Entry;
    head:      u32 = MI_NONE;
    tail:      u32 = MI_NONE;
    mi2i:      [..] Slot_Index;                 // by Mi; SI_INVALID = not indexed
    mbb_ranges: [..] struct { start: Slot_Index; end: Slot_Index; };   // by block number
    idx2mbb:   [..] struct { idx: Slot_Index; mbb: Mbb; };            // sorted by idx
    valid:     bool;
}

sli: Slot_Indexes;

// ---------------------------------------------------------------- SlotIndex
si_make :: inline (entry: u32, slot: u32) -> Slot_Index { return (entry << 2) | slot; }
si_entry :: inline (s: Slot_Index) -> u32 { return s >> 2; }
si_slot :: inline (s: Slot_Index) -> u32 { return s & 3; }
si_is_valid :: inline (s: Slot_Index) -> bool { return s != SI_INVALID; }
// getIndex(): entry index | slot
si_raw :: inline (s: Slot_Index) -> u32 { return sli.entries[s >> 2].index | (s & 3); }
si_lt :: inline (a: Slot_Index, b: Slot_Index) -> bool { return si_raw(a) < si_raw(b); }
si_le :: inline (a: Slot_Index, b: Slot_Index) -> bool { return si_raw(a) <= si_raw(b); }
si_gt :: inline (a: Slot_Index, b: Slot_Index) -> bool { return si_raw(a) > si_raw(b); }
si_ge :: inline (a: Slot_Index, b: Slot_Index) -> bool { return si_raw(a) >= si_raw(b); }
si_cmp :: inline (a: Slot_Index, b: Slot_Index) -> s32 {
    x := si_raw(a); y := si_raw(b);
    if x < y return -1;
    if x > y return 1;
    return 0;
}
si_min :: inline (a: Slot_Index, b: Slot_Index) -> Slot_Index { return ifx si_lt(b, a) then b else a; }
si_max :: inline (a: Slot_Index, b: Slot_Index) -> Slot_Index { return ifx si_lt(a, b) then b else a; }
si_is_same_instr :: inline (a: Slot_Index, b: Slot_Index) -> bool { return (a >> 2) == (b >> 2); }
si_is_earlier_instr :: inline (a: Slot_Index, b: Slot_Index) -> bool {
    return sli.entries[a >> 2].index < sli.entries[b >> 2].index;
}
si_is_earlier_equal_instr :: inline (a: Slot_Index, b: Slot_Index) -> bool { return !si_is_earlier_instr(b, a); }
si_distance :: inline (a: Slot_Index, other: Slot_Index) -> s32 { return cast(s32) si_raw(other) - cast(s32) si_raw(a); }
si_get_approx_instr_distance :: inline (a: Slot_Index, other: Slot_Index) -> s32 {
    return (cast(s32) sli.entries[other >> 2].index - cast(s32) sli.entries[a >> 2].index) / SLOT_COUNT;
}
si_is_block :: inline (s: Slot_Index) -> bool { return (s & 3) == SLOT_BLOCK; }
si_is_early_clobber :: inline (s: Slot_Index) -> bool { return (s & 3) == SLOT_EARLY_CLOBBER; }
si_is_register :: inline (s: Slot_Index) -> bool { return (s & 3) == SLOT_REGISTER; }
si_is_dead :: inline (s: Slot_Index) -> bool { return (s & 3) == SLOT_DEAD; }
si_base_index :: inline (s: Slot_Index) -> Slot_Index { return s & ~cast(u32) 3; }
si_boundary_index :: inline (s: Slot_Index) -> Slot_Index { return s | 3; }
si_reg_slot :: inline (s: Slot_Index, ec := false) -> Slot_Index {
    return (s & ~cast(u32) 3) | cast(u32) (ifx ec then SLOT_EARLY_CLOBBER else SLOT_REGISTER);
}
si_dead_slot :: inline (s: Slot_Index) -> Slot_Index { return s | 3; }
si_next_slot :: inline (s: Slot_Index) -> Slot_Index {
    if (s & 3) == SLOT_DEAD return si_make(sli.entries[s >> 2].next, SLOT_BLOCK);
    return s + 1;
}
si_next_index :: inline (s: Slot_Index) -> Slot_Index { return si_make(sli.entries[s >> 2].next, s & 3); }
si_prev_slot :: inline (s: Slot_Index) -> Slot_Index {
    if (s & 3) == SLOT_BLOCK return si_make(sli.entries[s >> 2].prev, SLOT_DEAD);
    return s - 1;
}
si_prev_index :: inline (s: Slot_Index) -> Slot_Index { return si_make(sli.entries[s >> 2].prev, s & 3); }

// SlotIndex::print: "<index><B|e|r|d>"
si_print :: (s: Slot_Index) -> string {
    if !si_is_valid(s) return "invalid";
    return tprint("%1%2", sli.entries[s >> 2].index, slice("Berd", si_slot(s), 1));
}

// ---------------------------------------------------------------- SlotIndexes
sl_create_entry :: (m: Mi, index: u32) -> u32 {
    e: Index_List_Entry; e.mi = m; e.index = index;
    array_add(*sli.entries, e);
    return cast(u32) (sli.entries.count - 1);
}
sl_push_back :: (e: u32) {
    sli.entries[e].prev = sli.tail;
    sli.entries[e].next = MI_NONE;
    if sli.tail != MI_NONE sli.entries[sli.tail].next = e; else sli.head = e;
    sli.tail = e;
}
// indexList.insert(before, e)
sl_insert_entry_before :: (before: u32, e: u32) {
    if before == MI_NONE { sl_push_back(e); return; }
    p := sli.entries[before].prev;
    sli.entries[e].prev = p;
    sli.entries[e].next = before;
    sli.entries[before].prev = e;
    if p != MI_NONE sli.entries[p].next = e; else sli.head = e;
}

sl_set_mi_index :: (m: Mi, s: Slot_Index) {
    while sli.mi2i.count <= cast(s64) m array_add(*sli.mi2i, SI_INVALID);
    sli.mi2i[m] = s;
}

sl_clear :: () {
    sli.entries.count = 0;
    sli.mi2i.count = 0;
    sli.mbb_ranges.count = 0;
    sli.idx2mbb.count = 0;
    sli.head = MI_NONE; sli.tail = MI_NONE;
    sli.valid = false;
}

// isDebugOrPseudoInstr
sl_is_debug_or_pseudo :: (m: Mi) -> bool {
    opc := mi(m).opcode;
    return ra_mi_is_debug_instr(m) || opc == X86.PSEUDO_PROBE;
}

// SlotIndexes::analyze
sl_analyze :: () {
    sl_clear();
    index: u32 = 0;
    max_num: s64 = 0;
    for b: mf_blocks() if mbb(b).number + 1 > max_num max_num = mbb(b).number + 1;
    array_resize(*sli.mbb_ranges, max_num);
    sl_set_mi_index(cast(Mi) (mfn.instrs.count) , SI_INVALID);
    sl_push_back(sl_create_entry(MI_NONE, index));
    b := ra_mf_first_block();
    while b != MBB_NONE {
        block_start := si_make(sli.tail, SLOT_BLOCK);
        m := ra_mbb_first(b);
        while m != MI_NONE {
            if !sl_is_debug_or_pseudo(m) {
                index += SI_INSTR_DIST;
                e := sl_create_entry(m, index);
                sl_push_back(e);
                sl_set_mi_index(m, si_make(e, SLOT_BLOCK));
            }
            m = ra_mi_next(m);
        }
        index += SI_INSTR_DIST;
        e := sl_create_entry(MI_NONE, index);
        sl_push_back(e);
        n := mbb(b).number;
        sli.mbb_ranges[n].start = block_start;
        sli.mbb_ranges[n].end = si_make(e, SLOT_BLOCK);
        array_add(*sli.idx2mbb, .{block_start, b});
        b = ra_mbb_next(b);
    }
    // llvm::sort(idx2MBBMap, less_first()): already in layout order, which is index order
    sli.valid = true;
}

sl_get_zero_index :: () -> Slot_Index { return si_make(sli.head, 0); }
sl_get_last_index :: () -> Slot_Index { return si_make(sli.tail, 0); }

sl_has_index :: (m: Mi) -> bool { return cast(s64) m < sli.mi2i.count && sli.mi2i[m] != SI_INVALID; }

// getInstructionIndex (no bundles in this backend)
sl_get_instruction_index :: (m: Mi) -> Slot_Index {
    if cast(s64) m >= sli.mi2i.count || sli.mi2i[m] == SI_INVALID ra_fatal("SlotIndexes: instruction not found in maps");
    return sli.mi2i[m];
}
sl_get_instruction_from_index :: inline (s: Slot_Index) -> Mi { return sli.entries[s >> 2].mi; }

sl_get_next_non_null_index :: (s: Slot_Index) -> Slot_Index {
    e := sli.entries[s >> 2].next;
    while e != MI_NONE {
        if sli.entries[e].mi != MI_NONE return si_make(e, si_slot(s));
        e = sli.entries[e].next;
    }
    return sl_get_last_index();
}

sl_get_index_before :: (m: Mi) -> Slot_Index {
    b := ra_mi_parent(m);
    i := m;
    while true {
        if i == ra_mbb_first(b) return sl_get_mbb_start_idx(b);
        i = ra_mi_prev(i);
        if sl_has_index(i) return sli.mi2i[i];
    }
    return SI_INVALID;
}
sl_get_index_after :: (m: Mi) -> Slot_Index {
    b := ra_mi_parent(m);
    i := m;
    while true {
        i = ra_mi_next(i);
        if i == MI_NONE return sl_get_mbb_end_idx(b);
        if sl_has_index(i) return sli.mi2i[i];
    }
    return SI_INVALID;
}

sl_get_mbb_start_idx :: inline (b: Mbb) -> Slot_Index { return sli.mbb_ranges[mbb(b).number].start; }
sl_get_mbb_end_idx :: inline (b: Mbb) -> Slot_Index { return sli.mbb_ranges[mbb(b).number].end; }
sl_get_mbb_start_idx_num :: inline (n: s64) -> Slot_Index { return sli.mbb_ranges[n].start; }
sl_get_mbb_end_idx_num :: inline (n: s64) -> Slot_Index { return sli.mbb_ranges[n].end; }
sl_get_mbb_last_idx :: inline (b: Mbb) -> Slot_Index { return si_prev_slot(sl_get_mbb_end_idx(b)); }

// getMBBLowerBound(Start, Idx): first position >= start with idx2mbb[i].idx >= Idx
sl_get_mbb_lower_bound :: (start: s64, idx: Slot_Index) -> s64 {
    lo := start; hi := sli.idx2mbb.count;
    while lo < hi {
        mid := (lo + hi) / 2;
        if si_lt(sli.idx2mbb[mid].idx, idx) lo = mid + 1; else hi = mid;
    }
    return lo;
}
// getMBBUpperBound(Idx): first position with Idx < idx2mbb[i].idx
sl_get_mbb_upper_bound :: (idx: Slot_Index) -> s64 {
    lo: s64 = 0; hi := sli.idx2mbb.count;
    while lo < hi {
        mid := (lo + hi) / 2;
        if !si_lt(idx, sli.idx2mbb[mid].idx) lo = mid + 1; else hi = mid;
    }
    return lo;
}

sl_get_mbb_from_index :: (s: Slot_Index) -> Mbb {
    m := sl_get_instruction_from_index(s);
    if m != MI_NONE return ra_mi_parent(m);
    i := sl_get_mbb_upper_bound(s) - 1;
    return sli.idx2mbb[i].mbb;
}

// insertMachineInstrInMaps
sl_insert_machine_instr_in_maps :: (m: Mi, late := false) -> Slot_Index {
    prev_e, next_e: u32;
    if late {
        next_e = si_entry(sl_get_index_after(m));
        prev_e = sli.entries[next_e].prev;
    } else {
        prev_e = si_entry(sl_get_index_before(m));
        next_e = sli.entries[prev_e].next;
    }
    dist := ((sli.entries[next_e].index - sli.entries[prev_e].index) / 2) & ~cast(u32) 3;
    new_number := sli.entries[prev_e].index + dist;
    e := sl_create_entry(m, new_number);
    sl_insert_entry_before(next_e, e);
    if dist == 0 sl_renumber_indexes(e);
    s := si_make(e, SLOT_BLOCK);
    sl_set_mi_index(m, s);
    return s;
}

sl_remove_machine_instr_from_maps :: (m: Mi) {
    if !sl_has_index(m) return;
    s := sli.mi2i[m];
    sli.mi2i[m] = SI_INVALID;
    sli.entries[si_entry(s)].mi = MI_NONE;
}
sl_remove_single_machine_instr_from_maps :: (m: Mi) { sl_remove_machine_instr_from_maps(m); }

sl_replace_machine_instr_in_maps :: (m: Mi, new_mi: Mi) -> Slot_Index {
    if !sl_has_index(m) return SI_INVALID;
    s := sli.mi2i[m];
    sli.entries[si_entry(s)].mi = new_mi;
    sli.mi2i[m] = SI_INVALID;
    sl_set_mi_index(new_mi, s);
    return s;
}

// insertMBBInMaps: `b` was just inserted into the layout after its layout predecessor, numbered last
sl_insert_mbb_in_maps :: (b: Mbb) {
    prev_b := mbb(b).prev;
    start_e := sl_create_entry(MI_NONE, 0);
    end_e := si_entry(sl_get_mbb_end_idx(prev_b));
    ins_e := ifx ra_mbb_first(b) == MI_NONE then end_e else si_entry(sl_get_instruction_index(ra_mbb_first(b)));
    sl_insert_entry_before(ins_e, start_e);
    start_idx := si_make(start_e, SLOT_BLOCK);
    end_idx := si_make(end_e, SLOT_BLOCK);
    sli.mbb_ranges[mbb(prev_b).number].end = start_idx;
    n := mbb(b).number;
    if n != sli.mbb_ranges.count ra_fatal("SlotIndexes: blocks must be added in order");
    array_add(*sli.mbb_ranges, .{start_idx, end_idx});
    array_add(*sli.idx2mbb, .{start_idx, b});
    sl_renumber_indexes(start_e);
    // llvm::sort(idx2MBBMap, less_first()) (stable enough: keys are distinct)
    for i: 1..sli.idx2mbb.count-1 {
        j := i;
        while j > 0 && si_lt(sli.idx2mbb[j].idx, sli.idx2mbb[j-1].idx) {
            t := sli.idx2mbb[j]; sli.idx2mbb[j] = sli.idx2mbb[j-1]; sli.idx2mbb[j-1] = t;
            j -= 1;
        }
    }
}

// renumberIndexes(curItr)
sl_renumber_indexes :: (cur_in: u32) {
    SPACE :: SI_INSTR_DIST / 2;
    cur := cur_in;
    start := sli.entries[cur].prev;
    index := sli.entries[start].index;
    begin_index := index;
    while true {
        index += SPACE;
        sli.entries[cur].index = index;
        cur = sli.entries[cur].next;
        if cur == MI_NONE || sli.entries[cur].index > index break;
    }
    if index - begin_index > (si_raw(sl_get_last_index()) - si_raw(sl_get_zero_index())) / 5 sl_pack_indexes();
}

sl_pack_indexes :: () {
    e := sli.head;
    i: u32 = 0;
    while e != MI_NONE { sli.entries[e].index = i * SI_INSTR_DIST; i += 1; e = sli.entries[e].next; }
}

// repairIndexesInRange(MBB, Begin, End); begin/end are instructions (MI_NONE end = MBB->end())
sl_repair_indexes_in_range :: (b: Mbb, begin_in: Mi, end: Mi) {
    begin := begin_in;
    include_start := begin == ra_mbb_first(b);
    start_idx: Slot_Index;
    if include_start start_idx = sl_get_mbb_start_idx(b);
    else { begin = ra_mi_prev(begin); start_idx = sl_get_instruction_index(begin); }
    end_idx := ifx end == MI_NONE then sl_get_mbb_end_idx(b) else sl_get_instruction_index(end);
    list_b := si_entry(start_idx);
    list_i := si_entry(end_idx);
    mbbi := end;   // MI_NONE = MBB->end()
    past_start := false;
    old_removed := false;
    while list_i != list_b || mbbi != begin || (include_start && !past_start) {
        slot_mi := sli.entries[list_i].mi;
        m := ifx mbbi != MI_NONE && !past_start then mbbi else MI_NONE;
        at_begin := mbbi == begin && (!include_start || past_start);
        not_found := m != MI_NONE && !sl_has_index(m);
        slot_removed := false;
        dec_mbbi :: () #expand {
            if `mbbi != `begin { `mbbi = ifx `mbbi == MI_NONE then ra_mbb_last(`b) else ra_mi_prev(`mbbi); }
            else `past_start = true;
        }
        if slot_mi == m && !at_begin {
            list_i = sli.entries[list_i].prev;
            dec_mbbi();
        } else if not_found || old_removed {
            dec_mbbi();
        } else {
            if list_i == list_b old_removed = true;
            else list_i = sli.entries[list_i].prev;
            if slot_mi != MI_NONE { sl_remove_machine_instr_from_maps(slot_mi); slot_removed = true; }
        }
        ins := ifx slot_removed then slot_mi else m;
        if (not_found || slot_removed) && ra_mi_parent(ins) != MBB_NONE && !mi(ins).erased && !sl_is_debug_or_pseudo(ins)
            sl_insert_machine_instr_in_maps(ins);
    }
}

// SlotIndexes::print (debugging)
sl_print :: () -> string {
    sb: String_Builder; sb.allocator = temp;
    e := sli.head;
    while e != MI_NONE {
        print_to_builder(*sb, "% ", sli.entries[e].index);
        if sli.entries[e].mi != MI_NONE print_to_builder(*sb, "%\n", mi_target_opcode_name(mi(sli.entries[e].mi).opcode));
        else append(*sb, "\n");
        e = sli.entries[e].next;
    }
    for r, i: sli.mbb_ranges print_to_builder(*sb, "%%.%\t[%;%)\n", "%", "bb", i, si_print(r.start), si_print(r.end));
    return builder_to_string(*sb);
}
