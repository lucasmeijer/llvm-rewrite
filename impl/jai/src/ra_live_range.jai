// LiveRange / LiveInterval / VNInfo / LiveQueryResult / LiveRangeUpdater / ConnectedVNInfoEqClasses, IntEqClasses
// and DistributeRange: port of llvm/include/llvm/CodeGen/LiveInterval.h, llvm/lib/CodeGen/LiveInterval.cpp,
// llvm/lib/CodeGen/LiveRangeUtils.h, llvm/lib/Support/IntEqClasses.cpp.
//
// VNInfos live in one per-function table `vn_table` (a Vni is the VNInfo*: identity survives moves between ranges,
// as join()/MergeValueNumberInto/DistributeRange need). Segment iterators are indices into `segments`.
// X86 has subregister liveness off, so LiveInterval has no subranges. The SegmentSet mode (UseSegmentSet) is not
// ported: it only changes speed, not the result.

HUGE_VALF : float32 : 0h7F800000;   // huge_valf (an unspillable interval's weight)

Vni :: u32;
VNI_NONE :: cast(Vni) 0xFFFF_FFFF;

VN_Info :: struct {
    id:  u32;
    def: Slot_Index = SI_INVALID;   // invalid = unused; block slot = PHI def
}

vn_table: [..] VN_Info;

vni :: inline (v: Vni) -> *VN_Info { return *vn_table[v]; }
vni_is_phi_def :: inline (v: Vni) -> bool { return si_is_block(vn_table[v].def); }
vni_is_unused :: inline (v: Vni) -> bool { return !si_is_valid(vn_table[v].def); }
vni_mark_unused :: inline (v: Vni) { vn_table[v].def = SI_INVALID; }
vni_def :: inline (v: Vni) -> Slot_Index { return vn_table[v].def; }
vni_new :: (id: u32, def: Slot_Index) -> Vni {
    array_add(*vn_table, .{id, def});
    return cast(Vni) (vn_table.count - 1);
}

Live_Segment :: struct {
    start: Slot_Index;
    end:   Slot_Index;
    valno: Vni = VNI_NONE;
}
seg_contains :: inline (s: Live_Segment, i: Slot_Index) -> bool { return si_le(s.start, i) && si_lt(i, s.end); }
seg_contains_interval :: inline (s: Live_Segment, a: Slot_Index, b: Slot_Index) -> bool {
    return si_le(s.start, a) && si_lt(a, s.end) && si_lt(s.start, b) && si_le(b, s.end);
}

Live_Range :: struct {
    segments: [..] Live_Segment;
    valnos:   [..] Vni;
}

Live_Interval :: struct {
    #as using range: Live_Range;
    reg:    Mreg;
    weight: float32;
}

Live_Query_Result :: struct {
    early_val: Vni = VNI_NONE;
    late_val:  Vni = VNI_NONE;
    end_point: Slot_Index = SI_INVALID;
    kill:      bool;
}
lq_value_in :: inline (q: Live_Query_Result) -> Vni { return q.early_val; }
lq_is_kill :: inline (q: Live_Query_Result) -> bool { return q.kill; }
lq_is_dead_def :: inline (q: Live_Query_Result) -> bool { return si_is_valid(q.end_point) && si_is_dead(q.end_point); }
lq_value_out :: inline (q: Live_Query_Result) -> Vni { return ifx lq_is_dead_def(q) then VNI_NONE else q.late_val; }
lq_value_out_or_dead :: inline (q: Live_Query_Result) -> Vni { return q.late_val; }
lq_value_defined :: inline (q: Live_Query_Result) -> Vni { return ifx q.early_val == q.late_val then VNI_NONE else q.late_val; }
lq_end_point :: inline (q: Live_Query_Result) -> Slot_Index { return q.end_point; }

// ---------------------------------------------------------------- small vector helpers
seg_insert :: (lr: *Live_Range, at: s64, s: Live_Segment) {
    array_add(*lr.segments, s);
    n := lr.segments.count - 1 - at;
    if n > 4 c_memmove(lr.segments.data + at + 1, lr.segments.data + at, cast(u64) (n * size_of(Live_Segment)));
    else { i := lr.segments.count - 1; while i > at { lr.segments[i] = lr.segments[i - 1]; i -= 1; } }
    lr.segments[at] = s;
}
// erase [a, b)
seg_erase :: (lr: *Live_Range, a: s64, b: s64) {
    if a >= b return;
    n := b - a;
    tail := lr.segments.count - b;
    if tail > 4 c_memmove(lr.segments.data + a, lr.segments.data + b, cast(u64) (tail * size_of(Live_Segment)));
    else for i: a..lr.segments.count-1-n lr.segments[i] = lr.segments[i + n];
    lr.segments.count -= n;
}

// ---------------------------------------------------------------- LiveRange queries
lr_empty :: inline (lr: *Live_Range) -> bool { return lr.segments.count == 0; }
lr_size :: inline (lr: *Live_Range) -> s64 { return lr.segments.count; }
lr_begin_index :: inline (lr: *Live_Range) -> Slot_Index { return lr.segments[0].start; }
lr_end_index :: inline (lr: *Live_Range) -> Slot_Index { return lr.segments[lr.segments.count - 1].end; }
lr_expired_at :: inline (lr: *Live_Range, i: Slot_Index) -> bool { return si_ge(i, lr_end_index(lr)); }
lr_num_val_nums :: inline (lr: *Live_Range) -> u32 { return cast(u32) lr.valnos.count; }
lr_get_val_num_info :: inline (lr: *Live_Range, n: u32) -> Vni { return lr.valnos[n]; }
lr_has_at_least_one_value :: inline (lr: *Live_Range) -> bool { return lr.valnos.count != 0; }
lr_contains_one_value :: inline (lr: *Live_Range) -> bool { return lr.valnos.count == 1; }
lr_contains_value :: (lr: *Live_Range, v: Vni) -> bool {
    return v != VNI_NONE && vni(v).id < lr_num_val_nums(lr) && lr.valnos[vni(v).id] == v;
}
lr_clear :: (lr: *Live_Range) { lr.valnos.count = 0; lr.segments.count = 0; }

// find(Pos): first segment with end > Pos
lr_find :: (lr: *Live_Range, pos: Slot_Index) -> s64 {
    lo: s64 = 0; hi := lr.segments.count;
    p := si_raw(pos);
    while lo < hi {
        mid := (lo + hi) / 2;
        if si_raw(lr.segments[mid].end) <= p lo = mid + 1; else hi = mid;
    }
    return lo;
}
// upper_bound(*LR, start): first segment with start > idx
lr_upper_bound :: (lr: *Live_Range, idx: Slot_Index, from: s64 = 0) -> s64 {
    lo := from; hi := lr.segments.count;
    p := si_raw(idx);
    while lo < hi {
        mid := (lo + hi) / 2;
        if !(p < si_raw(lr.segments[mid].start)) lo = mid + 1; else hi = mid;
    }
    return lo;
}
// lower_bound(*LR, idx): first segment with start >= idx
lr_lower_bound :: (lr: *Live_Range, idx: Slot_Index) -> s64 {
    lo: s64 = 0; hi := lr.segments.count;
    p := si_raw(idx);
    while lo < hi {
        mid := (lo + hi) / 2;
        if si_raw(lr.segments[mid].start) < p lo = mid + 1; else hi = mid;
    }
    return lo;
}

lr_advance_to :: (lr: *Live_Range, i_in: s64, pos: Slot_Index) -> s64 {
    i := i_in;
    if si_ge(pos, lr_end_index(lr)) return lr.segments.count;
    while si_le(lr.segments[i].end, pos) i += 1;
    return i;
}

lr_live_at :: (lr: *Live_Range, idx: Slot_Index) -> bool {
    r := lr_find(lr, idx);
    return r != lr.segments.count && si_le(lr.segments[r].start, idx);
}
lr_find_segment_containing :: (lr: *Live_Range, idx: Slot_Index) -> s64 {
    i := lr_find(lr, idx);
    if i != lr.segments.count && si_le(lr.segments[i].start, idx) return i;
    return lr.segments.count;
}
// getSegmentContaining: null when not found
lr_get_segment_containing :: (lr: *Live_Range, idx: Slot_Index) -> *Live_Segment {
    i := lr_find_segment_containing(lr, idx);
    if i == lr.segments.count return null;
    return *lr.segments[i];
}
lr_get_vn_info_at :: (lr: *Live_Range, idx: Slot_Index) -> Vni {
    i := lr_find_segment_containing(lr, idx);
    return ifx i == lr.segments.count then VNI_NONE else lr.segments[i].valno;
}
lr_get_vn_info_before :: (lr: *Live_Range, idx: Slot_Index) -> Vni {
    i := lr_find_segment_containing(lr, si_prev_slot(idx));
    return ifx i == lr.segments.count then VNI_NONE else lr.segments[i].valno;
}

lr_query :: (lr: *Live_Range, idx: Slot_Index) -> Live_Query_Result {
    res: Live_Query_Result;
    base := si_base_index(idx);
    i := lr_find(lr, base);
    e := lr.segments.count;
    if i == e return res;
    if si_le(lr.segments[i].start, base) {
        res.early_val = lr.segments[i].valno;
        res.end_point = lr.segments[i].end;
        if si_is_same_instr(idx, lr.segments[i].end) {
            res.kill = true;
            i += 1;
            if i == e return res;
        }
        if vni_def(res.early_val) == base res.early_val = VNI_NONE;
    }
    if !si_is_earlier_instr(idx, lr.segments[i].start) {
        res.late_val = lr.segments[i].valno;
        res.end_point = lr.segments[i].end;
    }
    return res;
}

lr_get_next_value :: (lr: *Live_Range, def: Slot_Index) -> Vni {
    v := vni_new(cast(u32) lr.valnos.count, def);
    array_add(*lr.valnos, v);
    return v;
}
lr_create_value_copy :: (lr: *Live_Range, orig: Vni) -> Vni { return lr_get_next_value(lr, vni_def(orig)); }

// LiveRange(const LiveRange &Other, Allocator) / assign
lr_assign :: (lr: *Live_Range, other: *Live_Range) {
    if lr == other return;
    base := lr.valnos.count;
    for other.valnos lr_create_value_copy(lr, it);
    for other.segments array_add(*lr.segments, .{it.start, it.end, lr.valnos[base + vni(it.valno).id]});
}

// ---------------------------------------------------------------- CalcLiveRangeUtilVector
lr_create_dead_def_impl :: (lr: *Live_Range, def_in: Slot_Index, for_vni: Vni) -> Vni {
    def := def_in;
    i := lr_find(lr, def);
    if i == lr.segments.count {
        v := ifx for_vni != VNI_NONE then for_vni else lr_get_next_value(lr, def);
        array_add(*lr.segments, .{def, si_dead_slot(def), v});
        return v;
    }
    s := *lr.segments[i];
    if si_is_same_instr(def, s.start) {
        def = si_min(def, s.start);
        if def != s.start { s.start = def; vni(s.valno).def = def; }
        return s.valno;
    }
    v := ifx for_vni != VNI_NONE then for_vni else lr_get_next_value(lr, def);
    seg_insert(lr, i, .{def, si_dead_slot(def), v});
    return v;
}
lr_create_dead_def :: (lr: *Live_Range, def: Slot_Index) -> Vni { return lr_create_dead_def_impl(lr, def, VNI_NONE); }
lr_create_dead_def_vni :: (lr: *Live_Range, v: Vni) -> Vni { return lr_create_dead_def_impl(lr, vni_def(v), v); }

lr_extend_segment_end_to :: (lr: *Live_Range, i: s64, new_end: Slot_Index) {
    valno := lr.segments[i].valno;
    merge_to := i + 1;
    while merge_to != lr.segments.count && si_ge(new_end, lr.segments[merge_to].end) merge_to += 1;
    lr.segments[i].end = si_max(new_end, lr.segments[merge_to - 1].end);
    if merge_to != lr.segments.count && si_le(lr.segments[merge_to].start, lr.segments[i].end) && lr.segments[merge_to].valno == valno {
        lr.segments[i].end = lr.segments[merge_to].end;
        merge_to += 1;
    }
    seg_erase(lr, i + 1, merge_to);
}

lr_extend_segment_start_to :: (lr: *Live_Range, i: s64, new_start: Slot_Index) -> s64 {
    valno := lr.segments[i].valno;
    merge_to := i;
    while true {
        if merge_to == 0 {
            lr.segments[i].start = new_start;
            seg_erase(lr, merge_to, i);
            return 0;
        }
        merge_to -= 1;
        if !si_le(new_start, lr.segments[merge_to].start) break;
    }
    if si_ge(lr.segments[merge_to].end, new_start) && lr.segments[merge_to].valno == valno {
        lr.segments[merge_to].end = lr.segments[i].end;
    } else {
        merge_to += 1;
        lr.segments[merge_to].start = new_start;
        lr.segments[merge_to].end = lr.segments[i].end;
    }
    seg_erase(lr, merge_to + 1, i + 1);
    return merge_to;
}

lr_add_segment :: (lr: *Live_Range, s: Live_Segment) -> s64 {
    start := s.start; end := s.end;
    i := lr_upper_bound(lr, s.start);
    if i != 0 {
        b := i - 1;
        if s.valno == lr.segments[b].valno {
            if si_le(lr.segments[b].start, start) && si_ge(lr.segments[b].end, start) {
                lr_extend_segment_end_to(lr, b, end);
                return b;
            }
        }
    }
    if i != lr.segments.count {
        if s.valno == lr.segments[i].valno {
            if si_le(lr.segments[i].start, end) {
                i = lr_extend_segment_start_to(lr, i, start);
                if si_gt(end, lr.segments[i].end) lr_extend_segment_end_to(lr, i, end);
                return i;
            }
        }
    }
    seg_insert(lr, i, s);
    return i;
}

// extendInBlock(StartIdx, Kill)
lr_extend_in_block :: (lr: *Live_Range, start_idx: Slot_Index, use: Slot_Index) -> Vni {
    if lr.segments.count == 0 return VNI_NONE;
    i := lr_upper_bound(lr, si_prev_slot(use));
    if i == 0 return VNI_NONE;
    i -= 1;
    if si_le(lr.segments[i].end, start_idx) return VNI_NONE;
    if si_lt(lr.segments[i].end, use) lr_extend_segment_end_to(lr, i, use);
    return lr.segments[i].valno;
}

lr_is_undef_in :: (undefs: [] Slot_Index, begin: Slot_Index, end: Slot_Index) -> bool {
    for undefs if si_le(begin, it) && si_lt(it, end) return true;
    return false;
}

// extendInBlock(Undefs, StartIdx, Kill) -> (value, undef)
lr_extend_in_block_undefs :: (lr: *Live_Range, undefs: [] Slot_Index, start_idx: Slot_Index, use: Slot_Index) -> Vni, bool {
    if lr.segments.count == 0 return VNI_NONE, false;
    before_use := si_prev_slot(use);
    i := lr_upper_bound(lr, before_use);
    if i == 0 return VNI_NONE, lr_is_undef_in(undefs, start_idx, before_use);
    i -= 1;
    if si_le(lr.segments[i].end, start_idx) return VNI_NONE, lr_is_undef_in(undefs, start_idx, before_use);
    if si_lt(lr.segments[i].end, use) {
        if lr_is_undef_in(undefs, lr.segments[i].end, before_use) return VNI_NONE, true;
        lr_extend_segment_end_to(lr, i, use);
    }
    return lr.segments[i].valno, false;
}

// ---------------------------------------------------------------- overlaps / covers
lr_overlaps_from :: (lr: *Live_Range, other: *Live_Range, start_pos_in: s64) -> bool {
    a := lr; b := other;
    i: s64 = 0; ie := a.segments.count;
    start_pos := start_pos_in;
    j := start_pos; je := b.segments.count;
    if si_lt(a.segments[i].start, b.segments[j].start) {
        i = lr_upper_bound(a, b.segments[j].start, i);
        if i != 0 i -= 1;
    } else if si_lt(b.segments[j].start, a.segments[i].start) {
        start_pos += 1;
        if start_pos != b.segments.count && si_le(b.segments[start_pos].start, a.segments[i].start) {
            j = lr_upper_bound(b, a.segments[i].start, j);
            if j != 0 j -= 1;
        }
    } else {
        return true;
    }
    if j == je return false;
    while i != ie {
        if si_gt(a.segments[i].start, b.segments[j].start) {
            t := i; i = j; j = t;
            t = ie; ie = je; je = t;
            tr := a; a = b; b = tr;
        }
        if si_gt(a.segments[i].end, b.segments[j].start) return true;
        i += 1;
    }
    return false;
}

lr_overlaps :: (lr: *Live_Range, other: *Live_Range) -> bool {
    if lr_empty(lr) || lr_empty(other) return false;
    return lr_overlaps_from(lr, other, 0);
}

lr_overlaps_range :: (lr: *Live_Range, start: Slot_Index, end: Slot_Index) -> bool {
    i := lr_lower_bound(lr, end);
    return i != 0 && si_gt(lr.segments[i - 1].end, start);
}

lr_covers :: (lr: *Live_Range, other: *Live_Range) -> bool {
    if lr_empty(lr) return lr_empty(other);
    i: s64 = 0;
    for o: other.segments {
        i = lr_advance_to(lr, i, o.start);
        if i == lr.segments.count || si_gt(lr.segments[i].start, o.start) return false;
        while si_lt(lr.segments[i].end, o.end) {
            last := i;
            i += 1;
            if i == lr.segments.count || lr.segments[last].end != lr.segments[i].start return false;
        }
    }
    return true;
}

// ---------------------------------------------------------------- value numbers
lr_mark_val_no_for_deletion :: (lr: *Live_Range, v: Vni) {
    if vni(v).id == lr_num_val_nums(lr) - 1 {
        while true {
            lr.valnos.count -= 1;
            if !(lr.valnos.count != 0 && vni_is_unused(lr.valnos[lr.valnos.count - 1])) break;
        }
    } else {
        vni_mark_unused(v);
    }
}

lr_renumber_values :: (lr: *Live_Range) {
    lr.valnos.count = 0;
    for s: lr.segments {
        v := s.valno;
        seen := false;
        for lr.valnos if it == v { seen = true; break; }
        if seen continue;
        vni(v).id = cast(u32) lr.valnos.count;
        array_add(*lr.valnos, v);
    }
}

lr_merge_adjacent_segments :: (lr: *Live_Range, i_in: s64) -> s64 {
    i := i_in;
    if i != 0 {
        p := i - 1;
        if lr.segments[p].valno == lr.segments[i].valno && lr.segments[p].end == lr.segments[i].start {
            lr.segments[p].end = lr.segments[i].end;
            seg_erase(lr, i, i + 1);
            i = p;
        }
    }
    n := i + 1;
    if n != lr.segments.count && lr.segments[i].valno == lr.segments[n].valno && lr.segments[i].end == lr.segments[n].start {
        lr.segments[i].end = lr.segments[n].end;
        seg_erase(lr, n, n + 1);
    }
    return i;
}

lr_append :: (lr: *Live_Range, s: Live_Segment) { array_add(*lr.segments, s); }

lr_remove_segment :: (lr: *Live_Range, start: Slot_Index, end: Slot_Index, remove_dead_val_no := false) {
    i := lr_find(lr, start);
    if i == lr.segments.count return;
    valno := lr.segments[i].valno;
    if lr.segments[i].start == start {
        if lr.segments[i].end == end {
            seg_erase(lr, i, i + 1);
            if remove_dead_val_no lr_remove_val_no_if_dead(lr, valno);
        } else lr.segments[i].start = end;
        return;
    }
    if lr.segments[i].end == end { lr.segments[i].end = start; return; }
    old_end := lr.segments[i].end;
    lr.segments[i].end = start;
    seg_insert(lr, i + 1, .{end, old_end, valno});
}
lr_remove_segment_at :: (lr: *Live_Range, i: s64, remove_dead_val_no := false) -> s64 {
    valno := lr.segments[i].valno;
    seg_erase(lr, i, i + 1);
    if remove_dead_val_no lr_remove_val_no_if_dead(lr, valno);
    return i;
}

lr_remove_val_no_if_dead :: (lr: *Live_Range, v: Vni) {
    for lr.segments if it.valno == v return;
    lr_mark_val_no_for_deletion(lr, v);
}

lr_remove_val_no :: (lr: *Live_Range, v: Vni) {
    if lr_empty(lr) return;
    j: s64 = 0;
    for lr.segments if it.valno != v { lr.segments[j] = it; j += 1; }
    lr.segments.count = j;
    lr_mark_val_no_for_deletion(lr, v);
}

// join(Other, LHSValNoAssignments, RHSValNoAssignments, NewVNInfo)
lr_join :: (lr: *Live_Range, other: *Live_Range, lhs_assign: [] s32, rhs_assign: [] s32, new_vn_info: *[..] Vni) {
    must_map := false;
    num_vals := lr_num_val_nums(lr);
    num_new := cast(u32) new_vn_info.count;
    for i: 0..cast(s64) num_vals - 1 {
        lid := lhs_assign[i];
        if i != lid || (new_vn_info.*[lid] != VNI_NONE && new_vn_info.*[lid] != lr.valnos[i]) { must_map = true; break; }
    }
    if must_map && !lr_empty(lr) {
        out: s64 = 0;
        lr.segments[0].valno = new_vn_info.*[lhs_assign[vni(lr.segments[0].valno).id]];
        for i: 1..lr.segments.count-1 {
            next_val := new_vn_info.*[lhs_assign[vni(lr.segments[i].valno).id]];
            if lr.segments[out].valno == next_val && lr.segments[out].end == lr.segments[i].start {
                lr.segments[out].end = lr.segments[i].end;
            } else {
                out += 1;
                lr.segments[out].valno = next_val;
                if out != i { lr.segments[out].start = lr.segments[i].start; lr.segments[out].end = lr.segments[i].end; }
            }
        }
        out += 1;
        lr.segments.count = out;
    }
    for *s: other.segments s.valno = new_vn_info.*[rhs_assign[vni(s.valno).id]];
    num_val_nos: u32 = 0;
    for i: 0..cast(s64) num_new - 1 {
        v := new_vn_info.*[i];
        if v != VNI_NONE {
            if num_val_nos >= num_vals array_add(*lr.valnos, v);
            else lr.valnos[num_val_nos] = v;
            vni(v).id = num_val_nos;
            num_val_nos += 1;
        }
    }
    if num_new < num_vals lr.valnos.count = num_new;
    u: Live_Range_Updater; u.lr = lr;
    for s: other.segments lrup_add(*u, s);
    lrup_flush(*u);
}

lr_merge_segments_in_as_value :: (lr: *Live_Range, rhs: *Live_Range, lhs_val_no: Vni) {
    u: Live_Range_Updater; u.lr = lr;
    for s: rhs.segments lrup_add(*u, .{s.start, s.end, lhs_val_no});
    lrup_flush(*u);
}
lr_merge_value_in_as_value :: (lr: *Live_Range, rhs: *Live_Range, rhs_val_no: Vni, lhs_val_no: Vni) {
    u: Live_Range_Updater; u.lr = lr;
    for s: rhs.segments if s.valno == rhs_val_no lrup_add(*u, .{s.start, s.end, lhs_val_no});
    lrup_flush(*u);
}

lr_merge_value_number_into :: (lr: *Live_Range, v1_in: Vni, v2_in: Vni) -> Vni {
    v1 := v1_in; v2 := v2_in;
    if vni(v1).id < vni(v2).id {
        vni(v1).def = vni(v2).def;   // copyFrom
        t := v1; v1 = v2; v2 = t;
    }
    i: s64 = 0;
    while i < lr.segments.count {
        s := i;
        i += 1;
        if lr.segments[s].valno != v1 continue;
        lr.segments[s].valno = v2;
        i = lr_merge_adjacent_segments(lr, s) + 1;
    }
    lr_mark_val_no_for_deletion(lr, v1);
    return v2;
}

lr_is_live_at_indexes :: (lr: *Live_Range, slots: [] Slot_Index) -> bool {
    if !slots.count return false;
    si := lr_find(lr, slots[0]);
    if si == lr.segments.count return false;
    for slot: slots {
        si = lr_advance_to(lr, si, slot);
        if si == lr.segments.count return false;
        if seg_contains(lr.segments[si], slot) return true;
    }
    return false;
}

lr_is_zero_length :: (lr: *Live_Range) -> bool {
    for s: lr.segments
        if si_lt(si_base_index(sl_get_next_non_null_index(s.start)), si_base_index(s.end)) return false;
    return true;
}

lr_is_local :: (lr: *Live_Range, start: Slot_Index, end: Slot_Index) -> bool {
    return si_gt(lr_begin_index(lr), si_base_index(start)) && si_lt(lr_end_index(lr), si_boundary_index(end));
}

// findIndexesLiveAt(R, O): appends the indexes of sorted `r` that are live
lr_find_indexes_live_at :: (lr: *Live_Range, r: [] Slot_Index, out: *[..] Slot_Index) -> bool {
    idx: s64 = 0; end_idx := r.count;
    seg: s64 = 0; end_seg := lr.segments.count;
    found := false;
    while idx != end_idx && seg != end_seg {
        if si_le(lr.segments[seg].end, r[idx]) {
            seg += 1;
            while seg != end_seg && !si_lt(r[idx], lr.segments[seg].end) seg += 1;
            if seg == end_seg break;
        }
        not_less_start := idx;
        while not_less_start != end_idx && si_lt(r[not_less_start], lr.segments[seg].start) not_less_start += 1;
        if not_less_start == end_idx break;
        not_less_end := not_less_start;
        while not_less_end != end_idx && si_lt(r[not_less_end], lr.segments[seg].end) not_less_end += 1;
        if not_less_end != not_less_start {
            found = true;
            for k: not_less_start..not_less_end-1 array_add(out, r[k]);
        }
        idx = not_less_end;
        seg += 1;
    }
    return found;
}

// LiveInterval::getSize
li_get_size :: (li: *Live_Interval) -> u32 {
    sum: u32 = 0;
    for s: li.segments sum += cast(u32) si_distance(s.start, s.end);
    return sum;
}
li_is_spillable :: inline (li: *Live_Interval) -> bool { return li.weight != HUGE_VALF; }
li_mark_not_spillable :: inline (li: *Live_Interval) { li.weight = HUGE_VALF; }

lr_print :: (lr: *Live_Range) -> string {
    sb: String_Builder; sb.allocator = temp;
    if lr_empty(lr) append(*sb, "EMPTY");
    else for s: lr.segments print_to_builder(*sb, "[%,%:%)", si_print(s.start), si_print(s.end), vni(s.valno).id);
    if lr.valnos.count {
        append(*sb, " ");
        for v, k: lr.valnos {
            if k append(*sb, " ");
            print_to_builder(*sb, "%@", vni(v).id);
            if vni_is_unused(v) append(*sb, "x");
            else { append(*sb, si_print(vni_def(v))); if vni_is_phi_def(v) append(*sb, "-phi"); }
        }
    }
    return builder_to_string(*sb);
}

// ---------------------------------------------------------------- LiveRangeUpdater
Live_Range_Updater :: struct {
    lr: *Live_Range;
    last_start: Slot_Index = SI_INVALID;
    write_i: s64;
    read_i: s64;
    spills: [..] Live_Segment;
}

lrup_coalescable :: (a: Live_Segment, b: Live_Segment) -> bool {
    if a.end == b.start return a.valno == b.valno;
    if si_lt(a.end, b.start) return false;
    return true;
}
lrup_is_dirty :: inline (u: *Live_Range_Updater) -> bool { return si_is_valid(u.last_start); }
lrup_set_dest :: (u: *Live_Range_Updater, lr: *Live_Range) {
    if u.lr != lr && lrup_is_dirty(u) lrup_flush(u);
    u.lr = lr;
}

lrup_add :: (u: *Live_Range_Updater, seg_in: Live_Segment) {
    seg := seg_in;
    lr := u.lr;
    if !si_is_valid(u.last_start) || si_gt(u.last_start, seg.start) {
        if lrup_is_dirty(u) lrup_flush(u);
        u.write_i = 0; u.read_i = 0;
    }
    u.last_start = seg.start;
    e := lr.segments.count;
    if u.read_i != e && si_le(lr.segments[u.read_i].end, seg.start) {
        if u.read_i != u.write_i lrup_merge_spills(u);
        if u.read_i == u.write_i { u.read_i = lr_find(lr, seg.start); u.write_i = u.read_i; }
        else while u.read_i != e && si_le(lr.segments[u.read_i].end, seg.start) {
            lr.segments[u.write_i] = lr.segments[u.read_i];
            u.write_i += 1; u.read_i += 1;
        }
    }
    if u.read_i != e && si_le(lr.segments[u.read_i].start, seg.start) {
        if si_ge(lr.segments[u.read_i].end, seg.end) return;
        seg.start = lr.segments[u.read_i].start;
        u.read_i += 1;
    }
    while u.read_i != e && lrup_coalescable(seg, lr.segments[u.read_i]) {
        seg.end = si_max(seg.end, lr.segments[u.read_i].end);
        u.read_i += 1;
    }
    if u.spills.count && lrup_coalescable(u.spills[u.spills.count - 1], seg) {
        seg.start = u.spills[u.spills.count - 1].start;
        seg.end = si_max(u.spills[u.spills.count - 1].end, seg.end);
        u.spills.count -= 1;
    }
    if u.write_i != 0 && lrup_coalescable(lr.segments[u.write_i - 1], seg) {
        lr.segments[u.write_i - 1].end = si_max(lr.segments[u.write_i - 1].end, seg.end);
        return;
    }
    if u.write_i != u.read_i {
        lr.segments[u.write_i] = seg;
        u.write_i += 1;
        return;
    }
    if u.write_i == e {
        array_add(*lr.segments, seg);
        u.write_i = lr.segments.count; u.read_i = u.write_i;
    } else array_add(*u.spills, seg);
}

lrup_merge_spills :: (u: *Live_Range_Updater) {
    lr := u.lr;
    gap := u.read_i - u.write_i;
    num_moved := min(u.spills.count, gap);
    src := u.write_i;
    dst := src + num_moved;
    spill_src := u.spills.count;
    u.write_i = dst;
    while src != dst {
        if src != 0 && si_gt(lr.segments[src - 1].start, u.spills[spill_src - 1].start) {
            dst -= 1; src -= 1;
            lr.segments[dst] = lr.segments[src];
        } else {
            dst -= 1; spill_src -= 1;
            lr.segments[dst] = u.spills[spill_src];
        }
    }
    u.spills.count = spill_src;
}

lrup_flush :: (u: *Live_Range_Updater) {
    if !lrup_is_dirty(u) return;
    u.last_start = SI_INVALID;
    lr := u.lr;
    if !u.spills.count {
        seg_erase(lr, u.write_i, u.read_i);
        return;
    }
    gap := u.read_i - u.write_i;
    if gap < u.spills.count {
        // segments.insert(ReadI, n, Segment()): one shift of the tail
        n := u.spills.count - gap;
        old_count := lr.segments.count;
        array_resize(*lr.segments, old_count + n, initialize = false);
        i := old_count - 1;
        while i >= u.read_i { lr.segments[i + n] = lr.segments[i]; i -= 1; }
    } else {
        seg_erase(lr, u.write_i + u.spills.count, u.read_i);
    }
    u.read_i = u.write_i + u.spills.count;
    lrup_merge_spills(u);
}

// ---------------------------------------------------------------- IntEqClasses
Int_Eq_Classes :: struct {
    ec: [..] u32;
    num_classes: u32;
}
iec_clear :: (c: *Int_Eq_Classes) { c.ec.count = 0; c.num_classes = 0; }
iec_grow :: (c: *Int_Eq_Classes, n: u32) { while c.ec.count < n array_add(*c.ec, cast(u32) c.ec.count); }
iec_join :: (c: *Int_Eq_Classes, a_in: u32, b_in: u32) -> u32 {
    a := a_in; b := b_in;
    eca := c.ec[a]; ecb := c.ec[b];
    while eca != ecb {
        if eca < ecb { c.ec[b] = eca; b = ecb; ecb = c.ec[b]; }
        else { c.ec[a] = ecb; a = eca; eca = c.ec[a]; }
    }
    return eca;
}
iec_find_leader :: (c: *Int_Eq_Classes, a_in: u32) -> u32 { a := a_in; while a != c.ec[a] a = c.ec[a]; return a; }
iec_compress :: (c: *Int_Eq_Classes) {
    if c.num_classes return;
    for i: 0..c.ec.count-1 {
        if c.ec[i] == i { c.ec[i] = c.num_classes; c.num_classes += 1; }
        else c.ec[i] = c.ec[c.ec[i]];
    }
}

// ---------------------------------------------------------------- DistributeRange (LiveRangeUtils.h)
lr_distribute_range :: (lr: *Live_Range, split_lrs: [] *Live_Range, classes: [] u32) {
    j: s64 = 0; e := lr.segments.count;
    while j != e && classes[vni(lr.segments[j].valno).id] == 0 j += 1;
    for i: j..e-1 {
        s := lr.segments[i];
        eq := classes[vni(s.valno).id];
        if eq array_add(*split_lrs[eq - 1].segments, s);
        else { lr.segments[j] = s; j += 1; }
    }
    lr.segments.count = j;
    jv: u32 = 0; ev := lr_num_val_nums(lr);
    while jv != ev && classes[jv] == 0 jv += 1;
    for i: jv..ev-1 {
        v := lr.valnos[i];
        eq := classes[i];
        if eq {
            vni(v).id = lr_num_val_nums(split_lrs[eq - 1]);
            array_add(*split_lrs[eq - 1].valnos, v);
        } else {
            vni(v).id = jv;
            lr.valnos[jv] = v;
            jv += 1;
        }
    }
    lr.valnos.count = jv;
}
