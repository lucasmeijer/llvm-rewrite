// SplitKit: port of llvm/lib/CodeGen/SplitKit.{h,cpp} (InsertPointAnalysis, SplitAnalysis, SplitEditor).
// No sub-register liveness on X86: no subranges, every copy is a full COPY (getLiveRangeSplitOpcode = COPY,
// no copy bundles). One SplitAnalysis (`sa`) and one SplitEditor (`se`) per function, like RAGreedy's SA/SE.

// ---------------------------------------------------------------- IntervalMap<SlotIndex, unsigned> (half open)

Ival_Seg :: struct { start, stop: Slot_Index; value: u32; }
Ival_Map :: [..] Ival_Seg;

ival_find :: (m: *Ival_Map, x: Slot_Index, from: s64 = 0) -> s64 {
    lo := from; hi := m.count;
    while lo < hi {
        mid := (lo + hi) / 2;
        if si_le(m.*[mid].stop, x) lo = mid + 1; else hi = mid;
    }
    return lo;
}

ival_insert :: (m: *Ival_Map, start: Slot_Index, stop: Slot_Index, value: u32) {
    if start == stop return;
    p := ival_find(m, start);
    if p > 0 && m.*[p-1].value == value && m.*[p-1].stop == start {
        m.*[p-1].stop = stop;
        if p < m.count && m.*[p].value == value && m.*[p].start == stop {
            m.*[p-1].stop = m.*[p].stop;
            array_ordered_remove_by_index(m, p);
        }
        return;
    }
    if p < m.count && m.*[p].value == value && m.*[p].start == stop {
        m.*[p].start = start;
        return;
    }
    array_insert_at(m, .{start, stop, value}, p);
}

// lookup(x): the value of the segment containing x, 0 when none
ival_lookup :: (m: *Ival_Map, x: Slot_Index) -> u32 {
    p := ival_find(m, x);
    if p < m.count && si_le(m.*[p].start, x) return m.*[p].value;
    return 0;
}

// ---------------------------------------------------------------- InsertPointAnalysis

Insert_Point_Analysis :: struct {
    last_insert_point: [..] [2] Slot_Index;   // by block number: (first, second)
}

ipa_reset :: (ipa: *Insert_Point_Analysis) {
    n := mfn.numbering.count;
    array_resize(*ipa.last_insert_point, n);
    for * ipa.last_insert_point { it.*[0] = SI_INVALID; it.*[1] = SI_INVALID; }
}

ipa_compute_last_insert_point :: (ipa: *Insert_Point_Analysis, cur_li: *Live_Interval, b: Mbb) -> Slot_Index {
    num := mfn.blocks[b].number;
    if num >= ipa.last_insert_point.count array_resize(*ipa.last_insert_point, num + 1);
    lip := *ipa.last_insert_point[num];
    mbb_end := sl_get_mbb_end_idx(b);
    exceptional: [..] Mbb; exceptional.allocator = temp;
    eh_pad_successor := false;
    for s: mfn.blocks[b].succs {
        if mfn.blocks[s].is_eh_pad { array_add(*exceptional, s); eh_pad_successor = true; }
        else if mfn.blocks[s].is_inline_asm_br_indirect_target array_add(*exceptional, s);
    }
    if !si_is_valid(lip.*[0]) {
        ft := mbb_first_terminator(b);
        if ft == MI_NONE lip.*[0] = mbb_end;
        else lip.*[0] = sl_get_instruction_index(ft);
        if !exceptional.count return lip.*[0];
        m := mfn.blocks[b].last;
        while m != MI_NONE {
            if (eh_pad_successor && mcid_is_call(mfn.instrs[m].opcode)) || mfn.instrs[m].opcode == X86.INLINEASM_BR {
                lip.*[1] = sl_get_instruction_index(m);
                break;
            }
            m = mfn.instrs[m].prev;
        }
    }
    if !si_is_valid(lip.*[1]) return lip.*[0];
    any_live := false;
    for e: exceptional if lis_is_live_in_to_mbb(cur_li, e) { any_live = true; break; }
    if !any_live return lip.*[0];
    v := lr_get_vn_info_before(cur_li, mbb_end);
    if v == VNI_NONE return lip.*[0];
    if !si_is_earlier_instr(vni(v).def, lip.*[1]) && si_lt(vni(v).def, mbb_end) return lip.*[0];
    return lip.*[1];
}

ipa_get_last_insert_point :: (ipa: *Insert_Point_Analysis, cur_li: *Live_Interval, b: Mbb) -> Slot_Index {
    num := mfn.blocks[b].number;
    if num < ipa.last_insert_point.count {
        p := ipa.last_insert_point[num];
        if si_is_valid(p[0]) && !si_is_valid(p[1]) return p[0];
    }
    return ipa_compute_last_insert_point(ipa, cur_li, b);
}

// getLastInsertPointIter: MI_NONE = end()
ipa_get_last_insert_point_iter :: (ipa: *Insert_Point_Analysis, cur_li: *Live_Interval, b: Mbb) -> Mi {
    lip := ipa_get_last_insert_point(ipa, cur_li, b);
    if lip == sl_get_mbb_end_idx(b) return MI_NONE;
    return sl_get_instruction_from_index(lip);
}

ipa_get_first_insert_point :: (b: Mbb) -> Slot_Index {
    res := sl_get_mbb_start_idx(b);
    if mfn.blocks[b].first != MI_NONE {
        m := mbb_skip_phis_labels_and_debug(b, mfn.blocks[b].first);
        if m != MI_NONE res = sl_get_instruction_index(m);
    }
    return res;
}

// ---------------------------------------------------------------- SplitAnalysis

Split_Block_Info :: struct {
    mbb: Mbb;
    first_instr: Slot_Index = SI_INVALID;
    last_instr: Slot_Index = SI_INVALID;
    first_def: Slot_Index = SI_INVALID;
    live_in: bool;
    live_out: bool;
}
sbi_is_one_instr :: (bi: *Split_Block_Info) -> bool { return si_is_same_instr(bi.first_instr, bi.last_instr); }

Split_Analysis :: struct {
    cur_li: *Live_Interval;
    ipa: Insert_Point_Analysis;
    use_slots: [..] Slot_Index;
    use_blocks: [..] Split_Block_Info;
    num_gap_blocks: u32;
    through_blocks: [..] bool;      // by block number
    num_through_blocks: u32;
    looks_like_loop_iv: bool;
}
gsa: Split_Analysis;

sa_clear :: () {
    gsa.use_slots.count = 0;
    gsa.use_blocks.count = 0;
    gsa.through_blocks.count = 0;
    gsa.cur_li = null;
}

sa_analyze :: (li: *Live_Interval) {
    sa_clear();
    gsa.cur_li = li;
    sa_analyze_uses();
}

sa_analyze_uses :: () {
    for v: gsa.cur_li.valnos if !vni_is_phi_def(v) && !vni_is_unused(v) array_add(*gsa.use_slots, vni(v).def);
    o := mri_reg_list_head(gsa.cur_li.reg);
    while o != MI_NONE {
        op := mfn.operands[o];
        if !(op.flags & MO_DEF) && !(op.flags & MO_DEBUG) && !(op.flags & MO_UNDEF)
            array_add(*gsa.use_slots, si_reg_slot(sl_get_instruction_index(op.parent)));
        o = op.reg_next;
    }
    // array_pod_sort + unique(isSameInstr)
    slots := gsa.use_slots;
    quick_sort(slots, (a: Slot_Index, b: Slot_Index) -> s64 { return ifx si_lt(a, b) then -1 else ifx si_lt(b, a) then 1 else 0; });
    w := 0;
    for i: 0..slots.count-1 {
        if w > 0 && si_is_same_instr(slots[w-1], slots[i]) continue;
        slots[w] = slots[i]; w += 1;
    }
    gsa.use_slots.count = w;
    sa_calc_live_block_info();
}

sa_calc_live_block_info :: () {
    array_resize(*gsa.through_blocks, mfn.numbering.count);
    for * gsa.through_blocks it.* = false;
    gsa.num_through_blocks = 0;
    gsa.num_gap_blocks = 0;
    li := gsa.cur_li;
    if !li.segments.count return;
    lvi := 0;
    lve := li.segments.count;
    usei := 0;
    usee := gsa.use_slots.count;
    mfi := sl_get_mbb_from_index(li.segments[0].start);
    while true {
        bi: Split_Block_Info;
        bi.mbb = mfi;
        start := sl_get_mbb_start_idx(mfi);
        stop := sl_get_mbb_end_idx(mfi);
        if usei == usee || si_le(stop, gsa.use_slots[usei]) {
            gsa.num_through_blocks += 1;
            gsa.through_blocks[mfn.blocks[mfi].number] = true;
        } else {
            bi.first_instr = gsa.use_slots[usei];
            usei += 1;
            while usei != usee && si_lt(gsa.use_slots[usei], stop) usei += 1;
            bi.last_instr = gsa.use_slots[usei - 1];
            bi.live_in = si_le(li.segments[lvi].start, start);
            if !bi.live_in bi.first_def = bi.first_instr;
            bi.live_out = true;
            while si_lt(li.segments[lvi].end, stop) {
                last_stop := li.segments[lvi].end;
                lvi += 1;
                if lvi == lve || si_le(stop, li.segments[lvi].start) {
                    bi.live_out = false;
                    bi.last_instr = last_stop;
                    break;
                }
                if si_lt(last_stop, li.segments[lvi].start) {
                    gsa.num_gap_blocks += 1;
                    bi.live_out = false;
                    b2 := bi;
                    b2.last_instr = last_stop;
                    array_add(*gsa.use_blocks, b2);
                    bi.live_in = false;
                    bi.live_out = true;
                    bi.first_instr = li.segments[lvi].start;
                    bi.first_def = li.segments[lvi].start;
                }
                if !si_is_valid(bi.first_def) bi.first_def = li.segments[lvi].start;
            }
            array_add(*gsa.use_blocks, bi);
            if lvi == lve break;
        }
        if li.segments[lvi].end == stop {
            lvi += 1;
            if lvi == lve break;
        }
        if si_lt(li.segments[lvi].start, stop) mfi = mfn.blocks[mfi].next;
        else mfi = sl_get_mbb_from_index(li.segments[lvi].start);
    }
    gsa.looks_like_loop_iv = false;
    if gsa.use_blocks.count == 2 {
        for * bi: gsa.use_blocks {
            l := mloop_for(bi.mbb);
            if bi.live_in && bi.live_out && si_is_valid(bi.first_def) && l != NONE && ga_loop_is_latch(l, bi.mbb) {
                gsa.looks_like_loop_iv = true;
                break;
            }
        }
    }
}

sa_get_num_live_blocks :: () -> u32 { return cast(u32) gsa.use_blocks.count - gsa.num_gap_blocks + gsa.num_through_blocks; }

sa_count_live_blocks :: (li: *Live_Interval) -> u32 {
    if !li.segments.count return 0;
    lvi := 0;
    lve := li.segments.count;
    count: u32 = 0;
    mfi := sl_get_mbb_from_index(li.segments[0].start);
    stop := sl_get_mbb_end_idx(mfi);
    while true {
        count += 1;
        lvi = lr_advance_to(li, lvi, stop);
        if lvi == lve return count;
        while true {
            mfi = mfn.blocks[mfi].next;
            stop = sl_get_mbb_end_idx(mfi);
            if si_lt(li.segments[lvi].start, stop) break;
        }
    }
    return count;
}

sa_is_original_endpoint :: (idx: Slot_Index) -> bool {
    orig := lis_get_interval(vrm_get_original(gsa.cur_li.reg));
    i := lr_find(orig, idx);
    if i != orig.segments.count && si_le(orig.segments[i].start, idx) return orig.segments[i].start == idx;
    return i != 0 && orig.segments[i - 1].end == idx;
}

sa_should_split_single_block :: (bi: *Split_Block_Info, single_instrs: bool) -> bool {
    if !sbi_is_one_instr(bi) return true;
    if !single_instrs return false;
    if bi.live_in && bi.live_out return true;
    m := sl_get_instruction_from_index(bi.first_instr);
    if tii_is_copy_instr(m) || mfn.instrs[m].opcode == X86.SUBREG_TO_REG return false;
    return sa_is_original_endpoint(bi.first_instr);
}

sa_get_last_split_point_num :: (num: s32) -> Slot_Index { return ipa_get_last_insert_point(*gsa.ipa, gsa.cur_li, mfn.numbering[num]); }
sa_get_last_split_point :: (b: Mbb) -> Slot_Index { return ipa_get_last_insert_point(*gsa.ipa, gsa.cur_li, b); }
sa_get_last_split_point_iter :: (b: Mbb) -> Mi { return ipa_get_last_insert_point_iter(*gsa.ipa, gsa.cur_li, b); }
sa_get_first_split_point :: (num: s32) -> Slot_Index { return ipa_get_first_insert_point(mfn.numbering[num]); }

// ---------------------------------------------------------------- SplitEditor

SM_PARTITION :: 0; SM_SIZE :: 1; SM_SPEED :: 2;

Value_Force :: struct { vni: Vni = VNI_NONE; force: bool; }

Split_Editor :: struct {
    edit: *Live_Range_Edit;
    open_idx: u32;
    spill_mode: s32;
    reg_assign: Ival_Map;
    values: Table(u64, Value_Force);     // (RegIdx << 32 | ParentVNI->id)
    lic: [2] Live_Range_Calc;
}
gse: Split_Editor;

se_parent :: () -> *Live_Interval { return lis_get_interval(gse.edit.parent); }
se_get_lic :: (reg_idx: u32) -> *Live_Range_Calc {
    return *gse.lic[ifx gse.spill_mode != SM_PARTITION && reg_idx != 0 then 1 else 0];
}
se_key :: (reg_idx: u32, parent_vni: Vni) -> u64 { return ((cast(u64) reg_idx) << 32) | cast(u64) vni(parent_vni).id; }
se_values_lookup :: (reg_idx: u32, parent_vni: Vni) -> Value_Force {
    found, v := table_find(*gse.values, se_key(reg_idx, parent_vni));
    if found return v;
    return .{};
}

se_reset :: (lre: *Live_Range_Edit, sm := SM_PARTITION) {
    gse.edit = lre;
    gse.spill_mode = cast(s32) sm;
    gse.open_idx = 0;
    gse.reg_assign.count = 0;
    table_reset(*gse.values);
    lrc_reset(*gse.lic[0]);
    if sm lrc_reset(*gse.lic[1]);
}

se_add_dead_def :: (li: *Live_Interval, v: Vni, original: bool) { lr_create_dead_def_vni(li, v); }

se_def_value :: (reg_idx: u32, parent_vni: Vni, idx: Slot_Index, original: bool) -> Vni {
    li := lis_get_interval(lre_get(gse.edit, reg_idx));
    v := lr_get_next_value(li, idx);
    key := se_key(reg_idx, parent_vni);
    found, fp := table_find(*gse.values, key);
    if !found {
        table_add(*gse.values, key, .{v, false});
        return v;
    }
    if fp.vni != VNI_NONE {
        se_add_dead_def(li, fp.vni, original);
        table_set(*gse.values, key, .{VNI_NONE, false});
    }
    se_add_dead_def(li, v, original);
    return v;
}

se_force_recompute :: (reg_idx: u32, parent_vni: Vni) {
    key := se_key(reg_idx, parent_vni);
    found, vfp := table_find(*gse.values, key);
    if !found || vfp.vni == VNI_NONE {
        table_set(*gse.values, key, .{VNI_NONE, true});
        return;
    }
    se_add_dead_def(lis_get_interval(lre_get(gse.edit, reg_idx)), vfp.vni, false);
    table_set(*gse.values, key, .{VNI_NONE, true});
}

se_build_copy :: (from: Mreg, to: Mreg, b: Mbb, before: Mi, late: bool) -> Slot_Index {
    c := mi_build(b, before, X86.COPY);
    mi_add_reg(c, to, MO_DEF);
    mi_add_reg(c, from, 0);
    mfn.instrs[c].flags |= MIF_LRSPLIT;
    return si_reg_slot(sl_insert_machine_instr_in_maps(c, late));
}

se_remat_will_increase_restriction :: (def_mi: Mi, b: Mbb, use_idx: Slot_Index) -> bool {
    use_mi := sl_get_instruction_from_index(use_idx);
    if use_mi == MI_NONE return false;
    opc := mfn.instrs[def_mi].opcode;
    def_rc: s32 = -1;
    if mcid_num_operands(opc) > 0 def_rc = mcid_op_reg_class(opc, 0, 0);
    if def_rc < 0 return false;
    rc := mri_reg_class(gse.edit.parent);
    super_rc := x86_largest_legal_super_class(rc);
    def_reg := mi_op(def_mi, 0).reg;
    cur: s32 = cast(s32) super_rc;
    for k: 0..mi_num_operands(use_mi)-1 {
        if cur < 0 break;
        op := mi_op(use_mi, k);
        if op.kind != .REGISTER || op.reg != def_reg continue;
        cur = mi_reg_class_constraint_effect(use_mi, cast(u32) k, cast(u32) cur, op.sub_reg);
    }
    if cur < 0 return false;
    return x86_rc_has_sub_class(cast(u32) cur, cast(u32) def_rc);
}

se_def_from_parent :: (reg_idx: u32, parent_vni: Vni, use_idx: Slot_Index, b: Mbb, before: Mi) -> Vni {
    li := lis_get_interval(lre_get(gse.edit, reg_idx));
    late := reg_idx != 0;
    original := vrm_get_original(lre_get(gse.edit, reg_idx));
    orig_li := lis_get_interval(original);
    orig_vni := lr_get_vn_info_at(orig_li, use_idx);
    reg := li.reg;
    if orig_vni != VNI_NONE {
        rm: Lre_Remat;
        rm.parent_vni = parent_vni;
        rm.orig_mi = sl_get_instruction_from_index(vni(orig_vni).def);
        if rm.orig_mi != MI_NONE && mcid_has(mfn.instrs[rm.orig_mi].opcode, MCID.CheapAsAMove) &&
           lre_can_rematerialize_at(gse.edit, *rm, use_idx) {
            if !se_remat_will_increase_restriction(rm.orig_mi, b, use_idx) {
                def := lre_rematerialize_at(gse.edit, b, before, reg, *rm, late);
                return se_def_value(reg_idx, parent_vni, def, false);
            }
        }
    }
    def := se_build_copy(gse.edit.parent, reg, b, before, late);
    return se_def_value(reg_idx, parent_vni, def, false);
}

se_open_intv :: () -> u32 {
    if lre_size(gse.edit) == 0 lre_create_empty_interval(gse.edit);
    gse.open_idx = cast(u32) lre_size(gse.edit);
    lre_create_empty_interval(gse.edit);
    return gse.open_idx;
}

se_select_intv :: (idx: u32) { gse.open_idx = idx; }

se_enter_intv_before :: (idx_in: Slot_Index) -> Slot_Index {
    idx := si_base_index(idx_in);
    pv := lr_get_vn_info_at(se_parent(), idx);
    if pv == VNI_NONE return idx;
    m := sl_get_instruction_from_index(idx);
    v := se_def_from_parent(gse.open_idx, pv, idx, mfn.instrs[m].parent, m);
    return vni(v).def;
}

se_enter_intv_after :: (idx_in: Slot_Index) -> Slot_Index {
    idx := si_boundary_index(idx_in);
    pv := lr_get_vn_info_at(se_parent(), idx);
    if pv == VNI_NONE return idx;
    m := sl_get_instruction_from_index(idx);
    v := se_def_from_parent(gse.open_idx, pv, idx, mfn.instrs[m].parent, mfn.instrs[m].next);
    return vni(v).def;
}

se_enter_intv_at_end :: (b: Mbb) -> Slot_Index {
    end := sl_get_mbb_end_idx(b);
    last := si_prev_slot(end);
    pv := lr_get_vn_info_at(se_parent(), last);
    if pv == VNI_NONE return end;
    lsp := sa_get_last_split_point(b);
    if si_lt(lsp, last) {
        last = lsp;
        pv = lr_get_vn_info_at(se_parent(), last);
        if pv == VNI_NONE return end;
    }
    v := se_def_from_parent(gse.open_idx, pv, last, b, sa_get_last_split_point_iter(b));
    ival_insert(*gse.reg_assign, vni(v).def, end, gse.open_idx);
    return vni(v).def;
}

se_use_intv_block :: (b: Mbb) { se_use_intv(sl_get_mbb_start_idx(b), sl_get_mbb_end_idx(b)); }
se_use_intv :: (start: Slot_Index, end: Slot_Index) { ival_insert(*gse.reg_assign, start, end, gse.open_idx); }

se_leave_intv_after :: (idx: Slot_Index) -> Slot_Index {
    boundary := si_boundary_index(idx);
    pv := lr_get_vn_info_at(se_parent(), boundary);
    if pv == VNI_NONE return si_next_slot(boundary);
    m := sl_get_instruction_from_index(boundary);
    if gse.spill_mode && !si_is_same_instr(vni(pv).def, idx) && mi_reads_vreg(m, gse.edit.parent) {
        se_force_recompute(0, pv);
        se_def_from_parent(0, pv, idx, mfn.instrs[m].parent, m);
        return idx;
    }
    v := se_def_from_parent(0, pv, boundary, mfn.instrs[m].parent, mfn.instrs[m].next);
    return vni(v).def;
}

se_leave_intv_before :: (idx_in: Slot_Index) -> Slot_Index {
    idx := si_base_index(idx_in);
    pv := lr_get_vn_info_at(se_parent(), idx);
    if pv == VNI_NONE return si_next_slot(idx);
    m := sl_get_instruction_from_index(idx);
    v := se_def_from_parent(0, pv, idx, mfn.instrs[m].parent, m);
    return vni(v).def;
}

se_leave_intv_at_top :: (b: Mbb) -> Slot_Index {
    start := sl_get_mbb_start_idx(b);
    pv := lr_get_vn_info_at(se_parent(), start);
    if pv == VNI_NONE return start;
    v := se_def_from_parent(0, pv, start, b, mbb_skip_phis_labels_and_debug(b, mfn.blocks[b].first));
    ival_insert(*gse.reg_assign, start, vni(v).def, gse.open_idx);
    return vni(v).def;
}

se_has_tied_use_of :: (m: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(m)-1 {
        op := mi_op(m, k);
        if op.kind == .REGISTER && (op.flags & MO_DEF) && op.tied_to && op.reg == reg return true;
    }
    return false;
}

se_overlap_intv :: (start: Slot_Index, end: Slot_Index) {
    pv := lr_get_vn_info_at(se_parent(), start);
    if pv != VNI_NONE se_force_recompute(0, pv);
    m := sl_get_instruction_from_index(end);
    if m != MI_NONE && se_has_tied_use_of(m, gse.edit.parent) return;
    ival_insert(*gse.reg_assign, start, end, gse.open_idx);
}

// ---------------------------------------------------------------- spill modes

se_remove_back_copies :: (copies: [] Vni) {
    li := lis_get_interval(lre_get(gse.edit, 0));
    for c: copies {
        def := vni(c).def;
        m := sl_get_instruction_from_index(def);
        b := mfn.instrs[m].parent;
        mbbi := m;
        at_begin: bool;
        while true {
            at_begin = mbbi == mfn.blocks[b].first;
            if at_begin break;
            mbbi = mfn.instrs[mbbi].prev;
            if !mi_is_debug_or_pseudo_instr(mbbi) break;
        }
        lis_remove_vreg_def_at(li, def);
        lis_remove_machine_instr_from_maps(m);
        mi_erase(m);
        p := ival_find(*gse.reg_assign, si_prev_slot(def));
        if p >= gse.reg_assign.count || si_le(def, gse.reg_assign[p].start) continue;
        if gse.reg_assign[p].stop != def continue;
        reg_idx := gse.reg_assign[p].value;
        kill := ifx at_begin then SI_INVALID else si_reg_slot(sl_get_instruction_index(mbbi));
        if at_begin || !mi_reads_vreg(mbbi, gse.edit.parent) || si_le(kill, gse.reg_assign[p].start) {
            se_force_recompute(reg_idx, lr_get_vn_info_at(se_parent(), def));
        } else {
            gse.reg_assign[p].stop = kill;
        }
    }
}

se_find_shallow_dominator :: (mbb_in: Mbb, def_mbb: Mbb) -> Mbb {
    mbb := mbb_in;
    if mbb == def_mbb return mbb;
    def_loop := mloop_for(def_mbb);
    best := mbb;
    best_depth: u32 = 0xFFFF_FFFF;
    while true {
        l := mloop_for(mbb);
        if l == NONE return mbb;
        if l == def_loop return mbb;
        depth := cast(u32) li_depth(mloops, l);
        if depth < best_depth { best = mbb; best_depth = depth; }
        idom := mdt_idom_block(*mdt, mloop_header(l));
        if idom == MI_NONE || !mdt_dominates(def_mbb, idom) return best;
        mbb = idom;
    }
    return best;
}

se_compute_redundant_back_copies :: (not_to_hoist: [] u32, back_copies: *[..] Vni) {
    li := lis_get_interval(lre_get(gse.edit, 0));
    parent := se_parent();
    n := parent.valnos.count;
    equal_vns: [..] [..] Vni; equal_vns.allocator = temp;
    array_resize(*equal_vns, n);
    for * equal_vns it.allocator = temp;
    for v: li.valnos {
        if vni_is_unused(v) continue;
        pv := lr_get_vn_info_at(parent, vni(v).def);
        array_add(*equal_vns[vni(pv).id], v);
    }
    dominated: [..] Vni; dominated.allocator = temp;
    is_dom :: (d: [] Vni, v: Vni) -> bool { for d if it == v return true; return false; }
    for i: 0..n-1 {
        pv := parent.valnos[i];
        in_set := false; for not_to_hoist if it == vni(pv).id { in_set = true; break; }
        if !in_set continue;
        set := equal_vns[vni(pv).id];
        for a: 0..set.count-1 for c: a+1..set.count-1 {
            v1 := set[a]; v2 := set[c];
            if is_dom(dominated, v1) || is_dom(dominated, v2) continue;
            mbb1 := sl_get_mbb_from_index(vni(v1).def);
            mbb2 := sl_get_mbb_from_index(vni(v2).def);
            if mbb1 == mbb2 array_add(*dominated, ifx si_lt(vni(v1).def, vni(v2).def) then v2 else v1);
            else if mdt_dominates(mbb1, mbb2) array_add(*dominated, v2);
            else if mdt_dominates(mbb2, mbb1) array_add(*dominated, v1);
        }
        if dominated.count {
            se_force_recompute(0, pv);
            for dominated array_add(back_copies, it);
            dominated.count = 0;
        }
    }
}

se_hoist_copies :: () {
    li := lis_get_interval(lre_get(gse.edit, 0));
    parent := se_parent();
    n := parent.valnos.count;
    Dom_Pair :: struct { mbb: Mbb = MI_NONE; idx: Slot_Index = SI_INVALID; }
    nearest: [..] Dom_Pair; nearest.allocator = temp;
    array_resize(*nearest, n);
    for * nearest it.* = .{};
    costs: [..] u64; costs.allocator = temp;
    array_resize(*costs, n);
    not_to_hoist: [..] u32; not_to_hoist.allocator = temp;
    for v: li.valnos {
        if vni_is_unused(v) continue;
        pv := lr_get_vn_info_at(parent, vni(v).def);
        if lre_did_rematerialize(gse.edit, pv) continue;
        val_mbb := sl_get_mbb_from_index(vni(v).def);
        dom := *nearest[vni(pv).id];
        if vni(v).def == vni(pv).def { dom.* = .{val_mbb, vni(v).def}; continue; }
        if se_values_lookup(0, pv).vni != VNI_NONE continue;
        if dom.mbb == MI_NONE dom.* = .{val_mbb, vni(v).def};
        else if dom.mbb == val_mbb {
            if !si_is_valid(dom.idx) || si_lt(vni(v).def, dom.idx) dom.idx = vni(v).def;
        } else {
            near := mdt_find_nca(dom.mbb, val_mbb);
            if near == val_mbb dom.* = .{val_mbb, vni(v).def};
            else if near != dom.mbb dom.* = .{near, SI_INVALID};
            costs[vni(pv).id] += mbfi_get_block_freq(val_mbb);
        }
    }
    for i: 0..n-1 {
        dom := *nearest[i];
        if dom.mbb == MI_NONE || si_is_valid(dom.idx) continue;
        pv := parent.valnos[i];
        def_mbb := sl_get_mbb_from_index(vni(pv).def);
        dom.mbb = se_find_shallow_dominator(dom.mbb, def_mbb);
        if gse.spill_mode == SM_SPEED && mbfi_get_block_freq(dom.mbb) > costs[vni(pv).id] {
            array_add(*not_to_hoist, vni(pv).id);
            continue;
        }
        lsp := sa_get_last_split_point(dom.mbb);
        if si_le(lsp, vni(pv).def) {
            array_add(*not_to_hoist, vni(pv).id);
            continue;
        }
        dom.idx = vni(se_def_from_parent(0, pv, lsp, dom.mbb, sa_get_last_split_point_iter(dom.mbb))).def;
    }
    back_copies: [..] Vni; back_copies.allocator = temp;
    for v: li.valnos {
        if vni_is_unused(v) continue;
        pv := lr_get_vn_info_at(parent, vni(v).def);
        dom := nearest[vni(pv).id];
        nth := false; for not_to_hoist if it == vni(pv).id { nth = true; break; }
        if dom.mbb == MI_NONE || dom.idx == vni(v).def || nth continue;
        array_add(*back_copies, v);
        se_force_recompute(0, pv);
    }
    if gse.spill_mode == SM_SPEED && not_to_hoist.count se_compute_redundant_back_copies(not_to_hoist, *back_copies);
    se_remove_back_copies(back_copies);
}

// transferValues
se_transfer_values :: () -> bool {
    skipped := false;
    parent := se_parent();
    ai := 0;
    for s: parent.segments {
        pv := s.valno;
        start := s.start;
        ai = ival_find(*gse.reg_assign, start, ai);   // advanceTo
        while true {
            reg_idx: u32;
            end := s.end;
            if ai >= gse.reg_assign.count {
                reg_idx = 0;
            } else if si_le(gse.reg_assign[ai].start, start) {
                reg_idx = gse.reg_assign[ai].value;
                if si_lt(gse.reg_assign[ai].stop, end) {
                    end = gse.reg_assign[ai].stop;
                    ai += 1;
                }
            } else {
                reg_idx = 0;
                if si_lt(gse.reg_assign[ai].start, end) end = gse.reg_assign[ai].start;
            }
            li := lis_get_interval(lre_get(gse.edit, reg_idx));
            vfp := se_values_lookup(reg_idx, pv);
            if vfp.vni != VNI_NONE {
                lr_add_segment(li, .{start, end, vfp.vni});
                start = end;
                if start == s.end break;
                continue;
            }
            if vfp.force {
                skipped = true;
                start = end;
                if start == s.end break;
                continue;
            }
            lic := se_get_lic(reg_idx);
            mbb := sl_get_mbb_from_index(start);
            block_start := sl_get_mbb_start_idx(mbb);
            block_end := sl_get_mbb_end_idx(mbb);
            if start != block_start {
                e := ifx si_lt(block_end, end) then block_end else end;
                v := lr_extend_in_block(li, block_start, e);
                if si_le(block_end, end) lrc_set_live_out_value(lic, mbb, v);
                mbb = mfn.blocks[mbb].next;
                block_start = block_end;
            }
            while si_lt(block_start, end) {
                block_end = sl_get_mbb_end_idx(mbb);
                if block_start == vni(pv).def {
                    e := ifx si_lt(block_end, end) then block_end else end;
                    v := lr_extend_in_block(li, block_start, e);
                    if si_le(block_end, end) lrc_set_live_out_value(lic, mbb, v);
                } else {
                    if si_lt(end, block_end) lrc_add_live_in_block(lic, li, mfn.blocks[mbb].number, end);
                    else {
                        lrc_add_live_in_block(lic, li, mfn.blocks[mbb].number);
                        lrc_set_live_out_value(lic, mbb, VNI_NONE);
                    }
                }
                block_start = block_end;
                mbb = mfn.blocks[mbb].next;
            }
            start = end;
            if start == s.end break;
        }
    }
    lrc_calculate_values(*gse.lic[0]);
    if gse.spill_mode lrc_calculate_values(*gse.lic[1]);
    return skipped;
}

se_remove_dead_segment :: (def: Slot_Index, lr: *Live_Range) -> bool {
    k := lr_find_segment_containing(lr, def);
    if k < 0 return true;
    if lr.segments[k].end != si_dead_slot(def) return false;
    lr_remove_segment(lr, lr.segments[k].start, lr.segments[k].end, true);
    return true;
}

se_extend_phi_kill_ranges :: () {
    parent := se_parent();
    for v: parent.valnos {
        if vni_is_unused(v) || !vni_is_phi_def(v) continue;
        reg_idx := ival_lookup(*gse.reg_assign, vni(v).def);
        li := lis_get_interval(lre_get(gse.edit, reg_idx));
        lic := se_get_lic(reg_idx);
        b := sl_get_mbb_from_index(vni(v).def);
        if !se_remove_dead_segment(vni(v).def, li) {
            for p: mfn.blocks[b].preds {
                end := sl_get_mbb_end_idx(p);
                last_use := si_prev_slot(end);
                if lr_live_at(parent, last_use) lrc_extend(lic, li, end, 0, .[]);
            }
        }
    }
}

se_rewrite_assigned :: (extend_ranges: bool) {
    // early-inc over reg_operands(Edit->getReg())
    ops: [..] Mo; ops.allocator = temp;
    o := mri_reg_list_head(gse.edit.parent);
    while o != MI_NONE { array_add(*ops, o); o = mfn.operands[o].reg_next; }
    for o: ops {
        op := mfn.operands[o];
        m := op.parent;
        if mi_is_debug_instr(m) { mo_set_reg(o, 0); continue; }
        idx := sl_get_instruction_index(m);
        is_def := (op.flags & MO_DEF) != 0;
        if is_def || (op.flags & MO_UNDEF) idx = si_reg_slot(idx, (op.flags & MO_EARLY_CLOBBER) != 0);
        reg_idx := ival_lookup(*gse.reg_assign, idx);
        li := lis_get_interval(lre_get(gse.edit, reg_idx));
        mo_set_reg(o, li.reg);
        if !extend_ranges || (op.flags & MO_UNDEF) continue;
        if is_def {
            if !op.sub_reg && !(op.flags & MO_EARLY_CLOBBER) continue;
            if !lr_live_at(se_parent(), si_prev_slot(idx)) continue;
        } else {
            is_ec := false;
            if op.tied_to {
                k := mo_index_in_parent(o);
                d := mi_find_tied_operand_idx(m, k);
                is_ec = (mi_op(m, d).flags & MO_EARLY_CLOBBER) != 0;
            }
            idx = si_reg_slot(idx, is_ec);
        }
        lrc_extend(se_get_lic(reg_idx), li, idx, 0, .[]);
    }
}

se_delete_remat_victims :: () {
    dead: [..] Mi; dead.allocator = temp;
    for r: lre_regs(gse.edit) {
        li := lis_get_interval(r);
        for s: li.segments {
            if s.end != si_dead_slot(vni(s.valno).def) continue;
            if vni_is_phi_def(s.valno) continue;
            m := sl_get_instruction_from_index(vni(s.valno).def);
            ra_mi_add_register_dead(m, li.reg, false);
            if !ra_all_defs_are_dead(m) continue;
            array_add(*dead, m);
        }
    }
    if !dead.count return;
    lre_eliminate_dead_defs(gse.edit, *dead);
}

se_force_recompute_vni :: (pv: Vni) {
    if !vni_is_phi_def(pv) {
        for i: 0..lre_size(gse.edit)-1 se_force_recompute(cast(u32) i, pv);
        return;
    }
    visited: [..] Vni; visited.allocator = temp;
    work: [..] Vni; work.allocator = temp;
    array_add(*visited, pv); array_add(*work, pv);
    parent := se_parent();
    while work.count {
        v := pop(*work);
        for i: 0..lre_size(gse.edit)-1 se_force_recompute(cast(u32) i, v);
        if !vni_is_phi_def(v) continue;
        b := sl_get_mbb_from_index(vni(v).def);
        for p: mfn.blocks[b].preds {
            pred_v := lr_get_vn_info_before(parent, sl_get_mbb_end_idx(p));
            seen := false; for visited if it == pred_v { seen = true; break; }
            if !seen { array_add(*visited, pred_v); array_add(*work, pred_v); }
        }
    }
}

// finish(LRMap)
se_finish :: (lr_map: *[..] u32 = null) {
    parent := se_parent();
    for pv: parent.valnos {
        if vni_is_unused(pv) continue;
        reg_idx := ival_lookup(*gse.reg_assign, vni(pv).def);
        se_def_value(reg_idx, pv, vni(pv).def, true);
        if lre_did_rematerialize(gse.edit, pv) se_force_recompute_vni(pv);
    }
    if gse.spill_mode == SM_SIZE || gse.spill_mode == SM_SPEED se_hoist_copies();
    skipped := se_transfer_values();
    se_rewrite_assigned(skipped);
    if skipped se_extend_phi_kill_ranges();
    if skipped se_delete_remat_victims();
    for r: lre_regs(gse.edit) lr_renumber_values(lis_get_interval(r));
    if lr_map {
        lr_map.count = 0;
        for i: 0..lre_size(gse.edit)-1 array_add(lr_map, cast(u32) i);
    }
    i := 0;
    while i < lre_size(gse.edit) {
        vreg := lre_get(gse.edit, i);
        li := lis_get_interval(vreg);
        split_lis: [..] *Live_Interval; split_lis.allocator = temp;
        lre_begin(gse.edit);
        lis_split_separate_components(li, *split_lis);
        lre_end(gse.edit);
        original := vrm_get_original(vreg);
        for split_lis vrm_set_is_split_from_reg(it.reg, original);
        if lr_map while lr_map.count < lre_size(gse.edit) array_add(lr_map, cast(u32) i);
        i += 1;
    }
    lre_calculate_reg_class_and_hint(gse.edit);
}

// ---------------------------------------------------------------- single block / global splitting support

se_split_single_block :: (bi: *Split_Block_Info) {
    se_open_intv();
    lsp := sa_get_last_split_point(bi.mbb);
    seg_start := se_enter_intv_before(ifx si_lt(bi.first_instr, lsp) then bi.first_instr else lsp);
    if !bi.live_out || si_lt(bi.last_instr, lsp) {
        se_use_intv(seg_start, se_leave_intv_after(bi.last_instr));
    } else {
        seg_stop := se_leave_intv_before(lsp);
        se_use_intv(seg_start, seg_stop);
        se_overlap_intv(seg_stop, bi.last_instr);
    }
}

se_split_live_through_block :: (mbb_num: s32, intv_in: u32, leave_before: Slot_Index, intv_out: u32, enter_after: Slot_Index) {
    b := mfn.numbering[mbb_num];
    start := sl_get_mbb_start_idx(b);
    stop := sl_get_mbb_end_idx(b);
    if !intv_out {
        se_select_intv(intv_in);
        se_leave_intv_at_top(b);
        return;
    }
    if !intv_in {
        se_select_intv(intv_out);
        se_enter_intv_at_end(b);
        return;
    }
    if intv_in == intv_out && !si_is_valid(leave_before) && !si_is_valid(enter_after) {
        se_select_intv(intv_out);
        se_use_intv(start, stop);
        return;
    }
    lsp := sa_get_last_split_point_num(mbb_num);
    if intv_in != intv_out && (!si_is_valid(leave_before) || !si_is_valid(enter_after) ||
                               si_lt(si_boundary_index(enter_after), si_base_index(leave_before))) {
        se_select_intv(intv_out);
        idx: Slot_Index;
        if si_is_valid(leave_before) && si_lt(leave_before, lsp) {
            idx = se_enter_intv_before(leave_before);
            se_use_intv(idx, stop);
        } else {
            idx = se_enter_intv_at_end(b);
        }
        se_select_intv(intv_in);
        se_use_intv(start, idx);
        return;
    }
    se_select_intv(intv_out);
    idx := se_enter_intv_after(enter_after);
    se_use_intv(idx, stop);
    se_select_intv(intv_in);
    idx = se_leave_intv_before(leave_before);
    se_use_intv(start, idx);
}

se_split_reg_in_block :: (bi: *Split_Block_Info, intv_in: u32, leave_before: Slot_Index) {
    start := sl_get_mbb_start_idx(bi.mbb);
    if !bi.live_out && (!si_is_valid(leave_before) || si_le(bi.last_instr, leave_before)) {
        se_select_intv(intv_in);
        se_use_intv(start, bi.last_instr);
        return;
    }
    lsp := sa_get_last_split_point(bi.mbb);
    if !si_is_valid(leave_before) || si_lt(si_boundary_index(bi.last_instr), leave_before) {
        if si_lt(bi.last_instr, lsp) {
            se_select_intv(intv_in);
            idx := se_leave_intv_after(bi.last_instr);
            se_use_intv(start, idx);
        } else {
            se_select_intv(intv_in);
            idx := se_leave_intv_before(lsp);
            se_overlap_intv(idx, bi.last_instr);
            se_use_intv(start, idx);
        }
        return;
    }
    se_open_intv();
    if !bi.live_out || si_lt(bi.last_instr, lsp) {
        to := se_leave_intv_after(bi.last_instr);
        from := se_enter_intv_before(leave_before);
        se_use_intv(from, to);
        se_select_intv(intv_in);
        se_use_intv(start, from);
        return;
    }
    to := se_leave_intv_before(lsp);
    se_overlap_intv(to, bi.last_instr);
    from := se_enter_intv_before(ifx si_lt(to, leave_before) then to else leave_before);
    se_use_intv(from, to);
    se_select_intv(intv_in);
    se_use_intv(start, from);
}

se_split_reg_out_block :: (bi: *Split_Block_Info, intv_out: u32, enter_after: Slot_Index) {
    stop := sl_get_mbb_end_idx(bi.mbb);
    lsp := sa_get_last_split_point(bi.mbb);
    if !bi.live_in && (!si_is_valid(enter_after) || si_le(enter_after, bi.first_instr)) {
        se_select_intv(intv_out);
        se_use_intv(bi.first_instr, stop);
        return;
    }
    if !si_is_valid(enter_after) || si_lt(enter_after, si_base_index(bi.first_instr)) {
        se_select_intv(intv_out);
        idx := se_enter_intv_before(ifx si_lt(lsp, bi.first_instr) then lsp else bi.first_instr);
        se_use_intv(idx, stop);
        return;
    }
    se_select_intv(intv_out);
    idx := se_enter_intv_after(enter_after);
    se_use_intv(idx, stop);
    se_open_intv();
    from := se_enter_intv_before(ifx si_lt(idx, bi.first_instr) then idx else bi.first_instr);
    se_use_intv(from, idx);
}

// MachineLoop::isLoopLatch
ga_loop_is_latch :: (l: Loop_Id, b: Mbb) -> bool {
    if !mloop_contains(l, b) return false;
    h := mloop_header(l);
    for mfn.blocks[b].succs if it == h return true;
    return false;
}
