// LiveIntervals::handleMove and its HMEditor: port of llvm/lib/CodeGen/LiveIntervals.cpp (no subranges, no bundles).
// Segment iterators are indices into lr.segments.

// VirtRegOrUnit: a virtual register (MREG_VIRTUAL_FLAG set) or a register unit
Vreg_Or_Unit :: u32;

Hm_Editor :: struct {
    old_idx: Slot_Index;
    new_idx: Slot_Index;
    updated: [..] *Live_Range;
    update_flags: bool;
}

// getRegUnitLI
hme_reg_unit_li :: (h: *Hm_Editor, unit: u32) -> *Live_Range {
    if h.update_flags && !lis_is_reserved_reg_unit(unit) return lis_get_reg_unit(unit);
    return lis_get_cached_reg_unit(unit);
}

hme_update_all_ranges :: (h: *Hm_Editor, m: Mi) {
    has_reg_mask := false;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_regmask(o) has_reg_mask = true;
        if !ra_mo_is_reg(o) continue;
        if !ra_mo_is_def(o) {
            if !ra_mo_reads_reg(o) continue;
            ra_mo_set_kill(o, false);
        }
        reg := ra_mo_reg(o);
        if !reg continue;
        if ra_is_virtual(reg) {
            li := lis_get_interval(reg);
            hme_update_range(h, li, reg);
            continue;
        }
        for unit: x86_reg_regunits(reg) {
            lr := hme_reg_unit_li(h, unit);
            if lr hme_update_range(h, lr, cast(u32) unit);
        }
    }
    if has_reg_mask hme_update_reg_mask_slots(h);
}

hme_update_range :: (h: *Hm_Editor, lr: *Live_Range, vu: Vreg_Or_Unit) {
    for h.updated if it == lr return;
    array_add(*h.updated, lr);
    if si_is_earlier_instr(h.old_idx, h.new_idx) hme_handle_move_down(h, lr);
    else hme_handle_move_up(h, lr, vu);
}

// std::copy(first, last, dest) within segments (dest <= first)
seg_copy :: (lr: *Live_Range, first: s64, last: s64, dest: s64) {
    i := first; d := dest;
    while i < last { lr.segments[d] = lr.segments[i]; i += 1; d += 1; }
}
// std::copy_backward(first, last, d_last)
seg_copy_backward :: (lr: *Live_Range, first: s64, last: s64, d_last: s64) {
    i := last; d := d_last;
    while i > first { i -= 1; d -= 1; lr.segments[d] = lr.segments[i]; }
}

hme_handle_move_down :: (h: *Hm_Editor, lr: *Live_Range) {
    old_idx := h.old_idx; new_idx := h.new_idx;
    e := lr.segments.count;
    old_in := lr_find(lr, si_base_index(old_idx));
    if old_in == e || si_is_earlier_instr(old_idx, lr.segments[old_in].start) return;
    old_out: s64;
    if si_is_earlier_instr(lr.segments[old_in].start, old_idx) {
        if si_is_earlier_equal_instr(new_idx, lr.segments[old_in].end) return;
        kill_mi := sl_get_instruction_from_index(lr.segments[old_in].end);
        if kill_mi != MI_NONE {
            if ra_nops(kill_mi) for k: 0..ra_nops(kill_mi)-1 { o := ra_op(kill_mi, k); if ra_mo_is_reg(o) && !ra_mo_is_def(o) ra_mo_set_kill(o, false); }
        }
        next := old_in + 1;
        if next != e && !si_is_same_instr(old_idx, lr.segments[next].start) && si_is_earlier_instr(lr.segments[next].start, new_idx) {
            new_in := lr_advance_to(lr, next, si_base_index(new_idx));
            if new_in == e || !si_is_earlier_instr(lr.segments[new_in].start, new_idx) {
                lr.segments[new_in - 1].end = si_reg_slot(new_idx);
            }
            lr.segments[old_in].end = lr.segments[next].start;
            return;
        }
        is_kill := si_is_same_instr(old_idx, lr.segments[old_in].end);
        lr.segments[old_in].end = si_reg_slot(new_idx, si_is_early_clobber(lr.segments[old_in].end));
        if !is_kill return;
        old_out = next;
        if old_out == e || !si_is_same_instr(old_idx, lr.segments[old_out].start) return;
    } else {
        old_out = old_in;
    }
    old_vni := lr.segments[old_out].valno;
    new_def := si_reg_slot(new_idx, si_is_early_clobber(lr.segments[old_out].start));
    if si_is_earlier_instr(new_def, lr.segments[old_out].end) {
        vni(old_vni).def = new_def;
        lr.segments[old_out].start = new_def;
        return;
    }
    after_new := lr_advance_to(lr, old_out, si_reg_slot(new_idx));
    old_def_dead := si_is_dead(lr.segments[old_out].end);
    if !old_def_dead && si_is_earlier_instr(lr.segments[old_out].end, new_def) {
        def_vni: Vni;
        if old_out != 0 && !si_is_earlier_instr(lr.segments[old_out - 1].end, lr.segments[old_out].start) {
            def_vni = old_vni;
            lr.segments[old_out - 1].end = lr.segments[old_out].end;
        } else {
            nx := old_out + 1;
            def_vni = old_vni;
            lr.segments[nx].start = lr.segments[old_out].end;
            vni(lr.segments[nx].valno).def = lr.segments[nx].start;
        }
        if after_new == e {
            seg_copy(lr, old_out + 1, e, old_out);
            ns := e - 1;
            lr.segments[ns] = .{new_def, si_dead_slot(new_def), def_vni};
            vni(def_vni).def = new_def;
            lr.segments[ns - 1].end = new_def;
        } else {
            seg_copy(lr, old_out + 1, after_new + 1, old_out);
            prev := after_new - 1;
            if si_is_earlier_instr(lr.segments[prev].start, new_def) {
                ps := lr.segments[prev];
                lr.segments[after_new] = .{new_def, ps.end, ps.valno};
                vni(ps.valno).def = new_def;
                lr.segments[prev] = .{ps.start, new_def, def_vni};
                vni(def_vni).def = ps.start;
            } else {
                lr.segments[prev] = .{new_def, lr.segments[after_new].start, def_vni};
                vni(def_vni).def = new_def;
            }
        }
        return;
    }
    if after_new != e && si_is_same_instr(lr.segments[after_new].start, new_def) {
        lr_remove_val_no(lr, old_vni);
    } else {
        seg_copy(lr, old_out + 1, after_new, old_out);
        ns := after_new - 1;
        vni(old_vni).def = new_def;
        lr.segments[ns] = .{new_def, si_dead_slot(new_def), old_vni};
    }
}

hme_handle_move_up :: (h: *Hm_Editor, lr: *Live_Range, vu: Vreg_Or_Unit) {
    old_idx := h.old_idx; new_idx := h.new_idx;
    e := lr.segments.count;
    old_in := lr_find(lr, si_base_index(old_idx));
    if old_in == e || si_is_earlier_instr(old_idx, lr.segments[old_in].start) return;
    old_out: s64;
    if si_is_earlier_instr(lr.segments[old_in].start, old_idx) {
        is_kill := si_is_same_instr(old_idx, lr.segments[old_in].end);
        if !is_kill return;
        def_before := si_max(si_dead_slot(lr.segments[old_in].start), si_reg_slot(new_idx, si_is_early_clobber(lr.segments[old_in].end)));
        lr.segments[old_in].end = hme_find_last_use_before(h, def_before, vu);
        old_out = old_in + 1;
        if old_out == e || !si_is_same_instr(old_idx, lr.segments[old_out].start) return;
    } else {
        old_out = old_in;
        old_in = ifx old_out != 0 then old_out - 1 else e;
    }
    old_vni := lr.segments[old_out].valno;
    old_def_dead := si_is_dead(lr.segments[old_out].end);
    new_def := si_reg_slot(new_idx, si_is_early_clobber(lr.segments[old_out].start));
    new_out := lr_find(lr, si_reg_slot(new_idx));
    if si_is_same_instr(lr.segments[new_out].start, new_idx) {
        if !old_def_dead {
            vni(old_vni).def = new_def;
            lr.segments[old_out].start = new_def;
            lr_remove_val_no(lr, lr.segments[new_out].valno);
        } else {
            lr_remove_val_no(lr, old_vni);
        }
        return;
    }
    if !old_def_dead {
        if old_in != e && si_is_earlier_instr(new_def, lr.segments[old_in].start) {
            new_in := new_out;
            split_pos := new_def;
            old_vni = lr.segments[old_in].valno;
            new_def_end := lr.segments[new_in + 1].end;
            if old_in != 0 && si_is_earlier_instr(new_idx, lr.segments[old_in - 1].end) {
                new_def_end = si_min(lr.segments[old_in].start, lr.segments[new_out + 1].start);
            }
            vni(lr.segments[old_out].valno).def = lr.segments[old_in].start;
            lr.segments[old_out] = .{lr.segments[old_in].start, lr.segments[old_out].end, lr.segments[old_out].valno};
            seg_copy_backward(lr, new_in, old_in, old_out);
            ns := new_in;
            nx := ns + 1;
            if si_is_earlier_instr(lr.segments[nx].start, new_idx) {
                lr.segments[ns] = .{lr.segments[nx].start, split_pos, lr.segments[nx].valno};
                lr.segments[nx] = .{split_pos, new_def_end, old_vni};
                vni(old_vni).def = split_pos;
            } else {
                lr.segments[ns] = .{split_pos, lr.segments[nx].start, old_vni};
                vni(old_vni).def = split_pos;
            }
        } else {
            lr.segments[old_out].start = new_def;
            vni(old_vni).def = new_def;
            if old_in != e && si_is_earlier_instr(new_idx, lr.segments[old_in].end) lr.segments[old_in].end = new_def;
        }
    } else if old_in != e && si_is_earlier_instr(lr.segments[new_out].start, new_idx) && si_is_earlier_instr(new_idx, lr.segments[new_out].end) {
        seg_copy_backward(lr, new_out, old_out, old_out + 1);
        no := lr.segments[new_out];
        lr.segments[new_out] = .{no.start, si_reg_slot(new_def), no.valno};
        lr.segments[new_out + 1] = .{si_reg_slot(new_def), lr.segments[new_out + 1].end, old_vni};
        vni(old_vni).def = new_def;
        retag_end := lr.segments[old_out].end;
        idx := new_out + 2;
        while idx != lr.segments.count && si_lt(lr.segments[idx].start, retag_end) {
            lr.segments[idx].valno = old_vni;
            idx = lr_merge_adjacent_segments(lr, idx) + 1;
        }
        kill_mi := sl_get_instruction_from_index(new_idx);
        if kill_mi != MI_NONE {
            if ra_nops(kill_mi) for k: 0..ra_nops(kill_mi)-1 { o := ra_op(kill_mi, k); if ra_mo_is_reg(o) && ra_mo_is_def(o) ra_mo_set_dead(o, false); }
        }
    } else {
        seg_copy_backward(lr, new_out, old_out, old_out + 1);
        vni(old_vni).def = new_def;
        lr.segments[new_out] = .{new_def, si_dead_slot(new_def), old_vni};
    }
}

hme_update_reg_mask_slots :: (h: *Hm_Editor) {
    lo: s64 = 0; hi := lis.reg_mask_slots.count;
    while lo < hi { mid := (lo + hi) / 2; if si_lt(lis.reg_mask_slots[mid], h.old_idx) lo = mid + 1; else hi = mid; }
    lis.reg_mask_slots[lo] = si_reg_slot(h.new_idx);
}

hme_find_last_use_before :: (h: *Hm_Editor, before: Slot_Index, vu: Vreg_Or_Unit) -> Slot_Index {
    if mreg_is_virtual(vu) {
        last_use := before;
        for o: ra_vreg_use_nodbg_operands(vu) {
            if ra_mo_is_undef(o) continue;
            inst_slot := sl_get_instruction_index(mfn.operands[o].parent);
            if si_gt(inst_slot, last_use) && si_lt(inst_slot, h.old_idx) last_use = si_reg_slot(inst_slot);
        }
        return last_use;
    }
    b := sl_get_mbb_from_index(before);
    mii := MI_NONE;   // MBB->end()
    nm := sl_get_instruction_from_index(sl_get_next_non_null_index(h.old_idx));
    if nm != MI_NONE && ra_mi_parent(nm) == b mii = nm;
    while mii != ra_mbb_first(b) {
        mii = ifx mii == MI_NONE then ra_mbb_last(b) else ra_mi_prev(mii);
        if sl_is_debug_or_pseudo(mii) continue;
        idx := sl_get_instruction_index(mii);
        if !si_is_earlier_instr(before, idx) return before;
        if ra_nops(mii) for k: 0..ra_nops(mii)-1 {
            o := ra_op(mii, k);
            if !ra_mo_is_reg(o) || ra_mo_is_undef(o) || !ra_is_physical(ra_mo_reg(o)) continue;
            for u: x86_reg_regunits(ra_mo_reg(o)) if u == vu return si_reg_slot(idx);
        }
    }
    return before;
}

// LiveIntervals::handleMove(MI, UpdateFlags)
lis_handle_move :: (m: Mi, update_flags := false) {
    old_index := sl_get_instruction_index(m);
    sl_remove_machine_instr_from_maps(m);
    new_index := sl_insert_machine_instr_in_maps(m);
    h: Hm_Editor;
    h.updated.allocator = temp;
    h.old_idx = old_index; h.new_idx = new_index; h.update_flags = update_flags;
    hme_update_all_ranges(*h, m);
}

// MachineBasicBlock::splice(InsertPos, MBB, MI) within one block: relinks the instruction list only (operands stay
// in their use lists, in place, as in LLVM); before = MI_NONE appends. A no-op when before == m.
mi_splice_before :: (m: Mi, before: Mi) {
    if m == before return;
    x := mi(m);
    b := x.parent;
    bb := mbb(b);
    if x.prev != MI_NONE mi(x.prev).next = x.next; else bb.first = x.next;
    if x.next != MI_NONE mi(x.next).prev = x.prev; else bb.last = x.prev;
    if before == MI_NONE {
        x.prev = bb.last; x.next = MI_NONE;
        if bb.last != MI_NONE mi(bb.last).next = m; else bb.first = m;
        bb.last = m;
    } else {
        p := mi(before).prev;
        x.prev = p; x.next = before;
        mi(before).prev = m;
        if p != MI_NONE mi(p).next = m; else bb.first = m;
    }
}
