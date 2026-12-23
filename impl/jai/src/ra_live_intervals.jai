// LiveIntervals analysis + LiveRangeCalc / LiveIntervalCalc: port of llvm/lib/CodeGen/LiveIntervals.cpp,
// llvm/lib/CodeGen/LiveRangeCalc.cpp, llvm/lib/CodeGen/LiveIntervalCalc.cpp (and the headers).
//
// One function at a time: the global `lis`. Virtual register intervals are allocated individually (`*Live_Interval`
// stays valid while the interval exists), indexed by vreg index; register unit ranges likewise, computed lazily like
// LiveIntervals::getRegUnit. X86 has no subregister liveness, so the LaneMask / subrange paths are omitted.
// The dominator tree LiveRangeCalc needs is computed here (lis_dom_*, Cooper-Harvey-Kennedy; the immediate
// dominators are unique, so the algorithm doesn't matter).

Live_Intervals :: struct {
    vreg_intervals: [..] *Live_Interval;    // by vreg index; null = no interval
    reg_unit_ranges: [..] *Live_Range;      // by register unit; null = not computed
    reg_mask_slots: [..] Slot_Index;
    reg_mask_bits:  [..] s64;               // index into mfn.reg_masks
    reg_mask_blocks: [..] struct { first: s32; count: s32; };   // by block number
    num_reg_units: s64;
    reserved: [..] bool;                    // MRI reserved registers
    // dominator tree by block number
    dom_idom: [..] s32;                     // -1 = root / unreachable
    dom_reachable: [..] bool;
    block_by_number: [..] Mbb;
    valid: bool;
    fn_serial: s64;     // mfn_serial() of the function analyzed
}

lis: Live_Intervals;

// ---------------------------------------------------------------- register units
x86_num_reg_units_cache: s64 = -1;
lis_num_reg_units :: () -> s64 {
    if x86_num_reg_units_cache < 0 {
        m: s64 = 0;
        for r: 1..X86.NUM_TARGET_REGS-1 for u: x86_reg_regunits(cast(u32) r) if cast(s64) u + 1 > m m = cast(s64) u + 1;
        x86_num_reg_units_cache = m;
    }
    return x86_num_reg_units_cache;
}
// MCRegUnitRootIterator: the registers owning the unit (no sub-register of theirs contains it); computed once
lis_unit_roots_table: [..] [..] u32;
lis_reg_unit_roots :: (unit: u32) -> [] u32 {
    if !lis_unit_roots_table.count {
        n := lis_num_reg_units();
        array_resize(*lis_unit_roots_table, n);
        for r: 1..X86.NUM_TARGET_REGS-1 {
            for u: x86_reg_regunits(cast(u32) r) {
                minimal := true;
                for sub: x86_reg_subregs(cast(u32) r) {
                    for u2: x86_reg_regunits(sub) if u2 == u { minimal = false; break; }
                    if !minimal break;
                }
                if minimal array_add(*lis_unit_roots_table[u], cast(u32) r);
            }
        }
    }
    return lis_unit_roots_table[unit];
}
// superregs_inclusive(r): r, then its super-registers
lis_superregs_inclusive :: (r: u32) -> [..] u32 {
    out: [..] u32; out.allocator = temp;
    array_add(*out, r);
    for x86_reg_superregs(r) array_add(*out, cast(u32) it);
    return out;
}
lis_is_reserved_reg_unit :: (unit: u32) -> bool {
    for root: lis_reg_unit_roots(unit) {
        all := true;
        for s: lis_superregs_inclusive(root) if !lis.reserved[s] { all = false; break; }
        if all return true;
    }
    return false;
}

// ---------------------------------------------------------------- operand iteration helpers
// reg_nodbg_operands(reg) in use-list order
lis_reg_nodbg_operands :: (reg: Mreg) -> [..] Mo {
    out: [..] Mo; out.allocator = temp;
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEBUG) && !mi_is_debug_instr(op.parent) array_add(*out, o);
        o = op.reg_next;
    }
    return out;
}
lis_reg_operands :: (reg: Mreg) -> [..] Mo {
    out: [..] Mo; out.allocator = temp;
    o := mri_reg_list_head(reg);
    while o != MI_NONE { array_add(*out, o); o = mfn.operands[o].reg_next; }
    return out;
}
lis_def_operands :: (reg: Mreg) -> [..] Mo {
    out: [..] Mo; out.allocator = temp;
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        if mfn.operands[o].flags & MO_DEF array_add(*out, o);
        o = mfn.operands[o].reg_next;
    }
    return out;
}
lis_reg_empty :: (reg: Mreg) -> bool { return mri_reg_list_head(reg) == MI_NONE; }
lis_reg_nodbg_empty :: (reg: Mreg) -> bool {
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEBUG) && !mi_is_debug_instr(op.parent) return false;
        o = op.reg_next;
    }
    return true;
}
// MRI.hasOneDef(Reg) without building the def list
lis_has_one_def :: (reg: Mreg) -> bool {
    n := 0;
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        if mfn.operands[o].flags & MO_DEF { n += 1; if n > 1 return false; }
        o = mfn.operands[o].reg_next;
    }
    return n == 1;
}
// reg_instructions(reg): one entry per operand (not unique), like MRI's reg_instr_iterator
lis_reg_instructions :: (reg: Mreg) -> [..] Mi {
    out: [..] Mi; out.allocator = temp;
    o := mri_reg_list_head(reg);
    while o != MI_NONE { array_add(*out, mfn.operands[o].parent); o = mfn.operands[o].reg_next; }
    return out;
}
// MachineInstr::readsWritesVirtualRegister
mi_reads_writes_vreg :: (m: Mi, reg: Mreg) -> reads: bool, writes: bool {
    part_def, full_def, use := false, false, false;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || ra_mo_reg(o) != reg continue;
        if !ra_mo_is_def(o) use |= !ra_mo_is_undef(o);
        else if ra_mo_subreg(o) && !ra_mo_is_undef(o) part_def = true;
        else full_def = true;
    }
    return use || (part_def && !full_def), part_def || full_def;
}
mi_reads_vreg :: (m: Mi, reg: Mreg) -> bool { r, w := mi_reads_writes_vreg(m, reg); return r; }
lis_all_defs_are_dead :: (m: Mi) -> bool {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        if !ra_mo_is_dead(o) return false;
    }
    return true;
}

// ---------------------------------------------------------------- dominator tree
lis_dom_compute :: () {
    n: s64 = 0;
    for b: mf_blocks() if mbb(b).number + 1 > n n = mbb(b).number + 1;
    array_resize(*lis.block_by_number, n);
    for *lis.block_by_number it.* = MBB_NONE;
    for b: mf_blocks() lis.block_by_number[mbb(b).number] = b;
    array_resize(*lis.dom_idom, n);
    array_resize(*lis.dom_reachable, n);
    for *lis.dom_idom it.* = -1;
    for *lis.dom_reachable it.* = false;
    entry := ra_mf_first_block();
    if entry == MBB_NONE return;
    // reverse post order
    po: [..] s32; po.allocator = temp;
    visited: [..] bool; visited.allocator = temp; array_resize(*visited, n);
    Frame :: struct { b: Mbb; i: s64; }
    stack: [..] Frame; stack.allocator = temp;
    array_add(*stack, .{entry, 0});
    visited[mbb(entry).number] = true;
    while stack.count {
        top := *stack[stack.count - 1];
        succs := ra_mbb_succs(top.b);
        if top.i < succs.count {
            s := succs[top.i];
            top.i += 1;
            if !visited[mbb(s).number] { visited[mbb(s).number] = true; array_add(*stack, .{s, 0}); }
        } else {
            array_add(*po, mbb(top.b).number);
            stack.count -= 1;
        }
    }
    po_num: [..] s32; po_num.allocator = temp; array_resize(*po_num, n);
    for po po_num[it] = cast(s32) it_index;
    for po lis.dom_reachable[it] = true;
    en := mbb(entry).number;
    lis.dom_idom[en] = en;
    changed := true;
    while changed {
        changed = false;
        i := po.count - 2;
        while i >= 0 {
            b := po[i];
            i -= 1;
            new_idom: s32 = -1;
            for p: ra_mbb_preds(lis.block_by_number[b]) {
                pn := mbb(p).number;
                if !lis.dom_reachable[pn] || lis.dom_idom[pn] < 0 continue;
                if new_idom < 0 { new_idom = pn; continue; }
                f1 := pn; f2 := new_idom;
                while f1 != f2 {
                    while po_num[f1] < po_num[f2] f1 = lis.dom_idom[f1];
                    while po_num[f2] < po_num[f1] f2 = lis.dom_idom[f2];
                }
                new_idom = f1;
            }
            if lis.dom_idom[b] != new_idom { lis.dom_idom[b] = new_idom; changed = true; }
        }
    }
    lis.dom_idom[en] = -1;
}
// DomTree->getNode(MBB) != null
lis_dom_has_node :: (num: s32) -> bool { return num >= 0 && lis.dom_reachable[num]; }
// dominates(A, B) on block numbers
lis_dom_dominates :: (a: s32, b_in: s32) -> bool {
    b := b_in;
    while b >= 0 {
        if b == a return true;
        b = lis.dom_idom[b];
    }
    return false;
}

// ---------------------------------------------------------------- LiveRangeCalc
VNI_UNDEF :: cast(Vni) 0xFFFF_FFFE;   // LiveRangeCalc's UndefVNI

Live_Out_Pair :: struct { value: Vni = VNI_NONE; dom_node: s32 = -1; }   // dom_node: block number, -1 = null
Live_In_Block :: struct { lr: *Live_Range; dom_node: s32 = -1; kill: Slot_Index = SI_INVALID; value: Vni = VNI_NONE; }

Live_Range_Calc :: struct {
    seen: [..] u64;                    // BitVector by block number
    map: [..] Live_Out_Pair;           // by block number
    live_in: [..] Live_In_Block;
    entry_infos: [..] struct { lr: *Live_Range; def_on_entry: [..] bool; undef_on_entry: [..] bool; };
}

lrc_num_blocks :: () -> s64 { return lis.block_by_number.count; }

lrc_reset_live_out_map :: (c: *Live_Range_Calc) {
    n := lrc_num_blocks();
    w := (n + 63) / 64;
    if c.seen.count != w { c.seen.count = 0; array_resize(*c.seen, w); }
    for *c.seen it.* = 0;
    for c.entry_infos { array_free(it.def_on_entry); array_free(it.undef_on_entry); }
    c.entry_infos.count = 0;
    array_resize(*c.map, n);
}
lrc_seen :: inline (c: *Live_Range_Calc, n: s64) -> bool { return (c.seen[n / 64] >> cast(u64) (n % 64)) & 1 != 0; }
lrc_reset :: (c: *Live_Range_Calc) {
    lrc_reset_live_out_map(c);
    c.live_in.count = 0;
}
lrc_set_live_out_value :: (c: *Live_Range_Calc, b: Mbb, v: Vni) {
    n := mbb(b).number;
    c.seen[n / 64] |= (cast(u64) 1) << cast(u64) (n % 64);
    c.map[n] = .{v, -1};
}
lrc_add_live_in_block :: (c: *Live_Range_Calc, lr: *Live_Range, dom_node: s32, kill := SI_INVALID) {
    array_add(*c.live_in, .{lr, dom_node, kill, VNI_NONE});
}

lrc_update_from_live_ins :: (c: *Live_Range_Calc) {
    u: Live_Range_Updater;
    for *i: c.live_in {
        if i.dom_node < 0 continue;
        b := lis.block_by_number[i.dom_node];
        start := sl_get_mbb_start_idx(b);
        end := sl_get_mbb_end_idx(b);
        if si_is_valid(i.kill) end = i.kill;
        else c.map[i.dom_node] = .{i.value, -1};
        lrup_set_dest(*u, i.lr);
        lrup_add(*u, .{start, end, i.value});
    }
    lrup_flush(*u);
    c.live_in.count = 0;
}

lrc_extend :: (c: *Live_Range_Calc, lr: *Live_Range, use: Slot_Index, phys_reg: Mreg, undefs: [] Slot_Index) {
    mark := ptemp_get_mark();   // the work lists below are O(#blocks): release them per use
    defer ptemp_set_mark(mark);
    use_mbb := sl_get_mbb_from_index(si_prev_slot(use));
    v, undef := lr_extend_in_block_undefs(lr, undefs, sl_get_mbb_start_idx(use_mbb), use);
    if v != VNI_NONE || undef return;
    if lrc_find_reaching_defs(c, lr, use_mbb, use, phys_reg, undefs) return;
    lrc_calculate_values(c);
}

lrc_calculate_values :: (c: *Live_Range_Calc) {
    lrc_update_ssa(c);
    lrc_update_from_live_ins(c);
}

lrc_is_def_on_entry :: (c: *Live_Range_Calc, lr: *Live_Range, undefs: [] Slot_Index, b: Mbb, def_on_entry: *[..] bool, undef_on_entry: *[..] bool) -> bool {
    bn := mbb(b).number;
    if def_on_entry.*[bn] return true;
    if undef_on_entry.*[bn] return false;
    mark_defined :: (blk: Mbb) -> bool #expand {
        for s: ra_mbb_succs(blk) `def_on_entry.*[mbb(s).number] = true;
        `def_on_entry.*[`bn] = true;
        return true;
    }
    work: [..] s32; work.allocator = temp;
    insert :: (work: *[..] s32, n: s32) { for work.* if it == n return; array_add(work, n); }
    for p: ra_mbb_preds(b) insert(*work, mbb(p).number);
    i := 0;
    while i < work.count {
        n := work[i]; i += 1;
        blk := lis.block_by_number[n];
        if lrc_seen(c, n) {
            lob := c.map[n];
            if lob.value != VNI_NONE && lob.value != VNI_UNDEF return mark_defined(blk);
        }
        begin := sl_get_mbb_start_idx(blk);
        end := sl_get_mbb_end_idx(blk);
        ub := lr_upper_bound(lr, si_prev_slot(end));
        if ub != 0 {
            seg := lr.segments[ub - 1];
            if si_gt(seg.end, begin) {
                if lr_is_undef_in(undefs, seg.end, end) continue;
                return mark_defined(blk);
            }
        }
        if undef_on_entry.*[n] || lr_is_undef_in(undefs, begin, end) { undef_on_entry.*[n] = true; continue; }
        if def_on_entry.*[n] return mark_defined(blk);
        for p: ra_mbb_preds(blk) insert(*work, mbb(p).number);
    }
    undef_on_entry.*[bn] = true;
    return false;
}

lrc_find_reaching_defs :: (c: *Live_Range_Calc, lr: *Live_Range, use_mbb: Mbb, use_in: Slot_Index, phys_reg: Mreg, undefs: [] Slot_Index) -> bool {
    use := use_in;
    use_num := mbb(use_mbb).number;
    work: [..] s32; work.allocator = temp;
    array_add(*work, use_num);
    unique := true;
    the_vni := VNI_NONE;
    found_undef := false;
    i := 0;
    while i < work.count {
        b := lis.block_by_number[work[i]];
        i += 1;
        if ra_mbb_pred_count(b) == 0 {
            if lis_is_entry_block(b) && phys_reg != 0 {
                // a use of a live-in physical register with the def missing: LLVM asserts (live-in lists)
            }
        }
        found_undef |= ra_mbb_pred_count(b) == 0;
        for p: ra_mbb_preds(b) {
            pn := mbb(p).number;
            if lrc_seen(c, pn) {
                v := c.map[pn].value;
                if v != VNI_NONE {
                    if the_vni != VNI_NONE && the_vni != v unique = false;
                    the_vni = v;
                }
                continue;
            }
            start := sl_get_mbb_start_idx(p);
            end := sl_get_mbb_end_idx(p);
            v, undef := lr_extend_in_block_undefs(lr, undefs, start, end);
            found_undef |= undef;
            lrc_set_live_out_value(c, p, ifx undef then VNI_UNDEF else v);
            if v != VNI_NONE {
                if the_vni != VNI_NONE && the_vni != v unique = false;
                the_vni = v;
            }
            if v != VNI_NONE || undef continue;
            if p != use_mbb array_add(*work, pn);
            else use = SI_INVALID;
        }
    }
    c.live_in.count = 0;
    found_undef |= (the_vni == VNI_NONE || the_vni == VNI_UNDEF);
    if undefs.count && found_undef unique = false;
    if work.count > 4 quick_sort(work, (a: s32, b: s32) -> s64 { return cast(s64) a - cast(s64) b; });
    if unique {
        u: Live_Range_Updater; u.lr = lr;
        for bn: work {
            start := sl_get_mbb_start_idx_num(bn);
            end := sl_get_mbb_end_idx_num(bn);
            if bn == use_num && si_is_valid(use) end = use;
            else c.map[bn] = .{the_vni, -1};
            lrup_add(*u, .{start, end, the_vni});
        }
        lrup_flush(*u);
        return true;
    }
    ei := -1;
    for c.entry_infos if it.lr == lr { ei = it_index; break; }
    if ei < 0 {
        e: type_of(c.entry_infos[0]);
        e.lr = lr;
        array_resize(*e.def_on_entry, lrc_num_blocks());
        array_resize(*e.undef_on_entry, lrc_num_blocks());
        array_add(*c.entry_infos, e);
        ei = c.entry_infos.count - 1;
    }
    for bn: work {
        b := lis.block_by_number[bn];
        if undefs.count && !lrc_is_def_on_entry(c, lr, undefs, b, *c.entry_infos[ei].def_on_entry, *c.entry_infos[ei].undef_on_entry) continue;
        lrc_add_live_in_block(c, lr, ifx lis_dom_has_node(bn) then bn else -1);
        if b == use_mbb c.live_in[c.live_in.count - 1].kill = use;
    }
    return false;
}

lis_is_entry_block :: (b: Mbb) -> bool { return b == ra_mf_first_block(); }

lrc_update_ssa :: (c: *Live_Range_Calc) {
    changed := true;
    while changed {
        changed = false;
        for *i: c.live_in {
            node := i.dom_node;
            if node < 0 continue;
            b := lis.block_by_number[node];
            idom := lis.dom_idom[node];
            idom_value: Live_Out_Pair;
            need_phi := idom < 0 || !lrc_seen(c, idom);
            if !need_phi {
                idom_value = c.map[idom];
                if idom_value.value != VNI_NONE && idom_value.value != VNI_UNDEF && idom_value.dom_node < 0 {
                    idom_value.dom_node = mbb(sl_get_mbb_from_index(vni_def(idom_value.value))).number;
                    c.map[idom].dom_node = idom_value.dom_node;
                }
                for p: ra_mbb_preds(b) {
                    value := *c.map[mbb(p).number];
                    if value.value == VNI_NONE || value.value == idom_value.value continue;
                    if value.value == VNI_UNDEF { need_phi = true; break; }
                    if value.dom_node < 0 value.dom_node = mbb(sl_get_mbb_from_index(vni_def(value.value))).number;
                    if lis_dom_dominates(idom, value.dom_node) { need_phi = true; break; }
                }
            }
            lop := *c.map[node];
            if need_phi {
                changed = true;
                start := sl_get_mbb_start_idx(b);
                end := sl_get_mbb_end_idx(b);
                lr := i.lr;
                v := lr_get_next_value(lr, start);
                i.value = v;
                i.dom_node = -1;
                if si_is_valid(i.kill) lr_add_segment(lr, .{start, i.kill, v});
                else {
                    lr_add_segment(lr, .{start, end, v});
                    lop.* = .{v, node};
                }
            } else if idom_value.value != VNI_NONE && idom_value.value != VNI_UNDEF {
                i.value = idom_value.value;
                if si_is_valid(i.kill) continue;
                if lop.value == idom_value.value continue;
                changed = true;
                lop.* = idom_value;
            }
        }
    }
}

// LiveIntervalCalc::createDeadDef helper
lic_create_dead_def :: (lr: *Live_Range, o: Mo) {
    m := mfn.operands[o].parent;
    def_idx := si_reg_slot(sl_get_instruction_index(m), ra_mo_is_early_clobber(o));
    lr_create_dead_def(lr, def_idx);
}

// LiveIntervalCalc::calculate (no subregister tracking)
lic_calculate :: (c: *Live_Range_Calc, li: *Live_Interval) {
    reg := li.reg;
    // reg_nodbg_operands walked in place (creating dead defs does not change the operand lists)
    next_o := mri_reg_list_head(reg);
    while next_o != MI_NONE {
        o := next_o;
        next_o = mfn.operands[o].reg_next;
        if (mfn.operands[o].flags & MO_DEBUG) || mi_is_debug_instr(mfn.operands[o].parent) continue;
        if ra_mo_is_def(o) lic_create_dead_def(li, o);
    }
    lrc_reset_live_out_map(c);
    lic_extend_to_uses(c, li, reg);
}

lic_create_dead_defs :: (c: *Live_Range_Calc, lr: *Live_Range, reg: Mreg) {
    for o: lis_def_operands(reg) lic_create_dead_def(lr, o);
}

lic_extend_to_uses :: (c: *Live_Range_Calc, lr: *Live_Range, reg: Mreg) {
    undefs: [] Slot_Index;
    // reg_nodbg_operands, walked in place (extending the range does not change the operand lists)
    next_o := mri_reg_list_head(reg);
    while next_o != MI_NONE {
        o := next_o;
        next_o = mfn.operands[o].reg_next;
        if (mfn.operands[o].flags & MO_DEBUG) || mi_is_debug_instr(mfn.operands[o].parent) continue;
        if !ra_mo_is_def(o) ra_mo_set_kill(o, false);
        if !ra_mo_reads_reg(o) continue;
        m := mfn.operands[o].parent;
        op_no := cast(u32) mo_index_in_parent(o);
        use_idx: Slot_Index;
        if mi(m).opcode == X86.PHI {
            use_idx = sl_get_mbb_end_idx(ra_mo_mbb(ra_op(m, op_no + 1)));
        } else {
            ec := false;
            def_idx: u32;
            if ra_mo_is_def(o) ec = ra_mo_is_early_clobber(o);
            else if ra_mi_is_reg_tied_to_def_operand(m, op_no, *def_idx) ec = ra_mo_is_early_clobber(ra_op(m, def_idx));
            use_idx = si_reg_slot(sl_get_instruction_index(m), ec);
        }
        lrc_extend(c, lr, use_idx, reg, undefs);
    }
}

// ---------------------------------------------------------------- LiveIntervals
lis_clear :: () {
    for lis.vreg_intervals if it lis_free_interval(it);
    lis.vreg_intervals.count = 0;
    for lis.reg_unit_ranges if it lis_free_unit_range(it);
    lis.reg_unit_ranges.count = 0;
    lis.reg_mask_slots.count = 0;
    lis.reg_mask_bits.count = 0;
    lis.reg_mask_blocks.count = 0;
    vn_table.count = 0;
    lis.valid = false;
}
// Freed intervals go to a free list with their segment / value arrays emptied (capacity kept): intervals are
// created and freed per vreg for every function, and reusing them avoids a malloc / free and the array regrowth.
lis_interval_pool: [..] *Live_Interval;
lis_free_interval :: (li: *Live_Interval) {
    li.segments.count = 0; li.valnos.count = 0;
    if !lis_interval_pool.allocator.proc lis_interval_pool.allocator = context.default_allocator;
    array_add(*lis_interval_pool, li);
}

lis_calc: Live_Range_Calc;

// LiveIntervals::analyze (with SlotIndexes::analyze first, as the pass manager runs it)
lis_analyze :: () {
    lis_clear();
    sl_analyze();
    lis_dom_compute();
    lis.reserved.count = 0;
    ra_init_reserved(*lis.reserved);
    rp_pset_cache_check();   // RegisterClassInfo: revalidate against the (re)computed reserved registers
    lis.num_reg_units = lis_num_reg_units();
    array_resize(*lis.vreg_intervals, ra_num_vregs());
    for *lis.vreg_intervals it.* = null;
    lis_compute_virt_regs();
    lis_compute_reg_masks();
    lis_compute_live_in_reg_units();
    lis.valid = true;
    lis.fn_serial = mfn_serial();
}

lis_create_interval :: (reg: Mreg) -> *Live_Interval {
    li: *Live_Interval;
    if lis_interval_pool.count {
        li = pop(*lis_interval_pool);
        segs := li.segments; vals := li.valnos;
        li.* = .{};
        li.segments = segs; li.valnos = vals;
    } else li = New(Live_Interval);
    li.reg = reg;
    li.weight = ifx ra_is_physical(reg) then HUGE_VALF else 0.0;
    return li;
}

lis_has_interval :: (reg: Mreg) -> bool {
    i := cast(s64) mreg_virt_index(reg);
    return i < lis.vreg_intervals.count && lis.vreg_intervals[i] != null;
}
// getInterval: computed on demand when missing
lis_get_interval :: (reg: Mreg) -> *Live_Interval {
    if !lis_has_interval(reg) return lis_create_and_compute_virt_reg_interval(reg);
    return lis.vreg_intervals[mreg_virt_index(reg)];
}

lis_create_empty_interval :: (reg: Mreg) -> *Live_Interval {
    i := cast(s64) mreg_virt_index(reg);
    while lis.vreg_intervals.count <= i array_add(*lis.vreg_intervals, null);
    li := lis_create_interval(reg);
    lis.vreg_intervals[i] = li;
    return li;
}
lis_get_or_create_empty_interval :: (reg: Mreg) -> *Live_Interval {
    if lis_has_interval(reg) return lis_get_interval(reg);
    return lis_create_empty_interval(reg);
}
lis_create_and_compute_virt_reg_interval :: (reg: Mreg) -> *Live_Interval {
    li := lis_create_empty_interval(reg);
    lis_compute_virt_reg_interval(li);
    return li;
}
lis_remove_interval :: (reg: Mreg) {
    i := mreg_virt_index(reg);
    if cast(s64) i < lis.vreg_intervals.count && lis.vreg_intervals[i] {
        lis_free_interval(lis.vreg_intervals[i]);
        lis.vreg_intervals[i] = null;
    }
}

lis_compute_virt_reg_interval :: (li: *Live_Interval) -> bool {
    lrc_reset(*lis_calc);
    lic_calculate(*lis_calc, li);
    return lis_compute_dead_values(li, null);
}

lis_compute_virt_regs :: () {
    for i: 0..ra_num_vregs()-1 {
        reg := mreg_from_virt_index(cast(u32) i);
        if lis_reg_nodbg_empty(reg) continue;
        li := lis_create_empty_interval(reg);
        mark := ptemp_get_mark();
        defer ptemp_set_mark(mark);
        need_split := lis_compute_virt_reg_interval(li);
        if need_split {
            split: [..] *Live_Interval; split.allocator = temp;
            lis_split_separate_components(li, *split);
        }
    }
}

lis_compute_reg_masks :: () {
    array_resize(*lis.reg_mask_blocks, lis.block_by_number.count);
    b := ra_mf_first_block();
    while b != MBB_NONE {
        rmb := *lis.reg_mask_blocks[mbb(b).number];
        rmb.first = cast(s32) lis.reg_mask_slots.count;
        // getBeginClobberMask / getCustomEHPadPreservedMask: funclets only (unsupported), X86 has no custom mask
        m := ra_mbb_first(b);
        while m != MI_NONE {
            if ra_nops(m) for k: 0..ra_nops(m)-1 {
                o := ra_op(m, k);
                if !ra_mo_is_regmask(o) continue;
                array_add(*lis.reg_mask_slots, si_reg_slot(sl_get_instruction_index(m)));
                array_add(*lis.reg_mask_bits, mfn.operands[o].index);
            }
            m = ra_mi_next(m);
        }
        // getEndClobberMask: return blocks with successors (funclet returns) only
        rmb.count = cast(s32) lis.reg_mask_slots.count - rmb.first;
        b = ra_mbb_next(b);
    }
}

lis_get_reg_mask_slots_in_block :: (num: s32) -> [] Slot_Index {
    r := lis.reg_mask_blocks[num];
    out: [] Slot_Index;
    out.data = lis.reg_mask_slots.data + r.first;
    out.count = r.count;
    return out;
}
lis_get_reg_mask_bits_in_block :: (num: s32) -> [] s64 {
    r := lis.reg_mask_blocks[num];
    out: [] s64;
    out.data = lis.reg_mask_bits.data + r.first;
    out.count = r.count;
    return out;
}
lis_reg_mask_bits :: inline (k: s64) -> [] u32 { return mfn.reg_masks[k]; }

lis_compute_reg_unit_range :: (lr: *Live_Range, unit: u32) {
    lrc_reset(*lis_calc);
    is_reserved := false;
    roots := lis_reg_unit_roots(unit);
    for root: roots {
        root_reserved := true;
        for r: lis_superregs_inclusive(root) {
            if !lis_reg_empty(r) lic_create_dead_defs(*lis_calc, lr, r);
            if !lis.reserved[r] root_reserved = false;
        }
        is_reserved |= root_reserved;
    }
    if !is_reserved {
        for root: roots for r: lis_superregs_inclusive(root) {
            if !lis_reg_empty(r) lic_extend_to_uses(*lis_calc, lr, r);
        }
    }
}

lis_compute_live_in_reg_units :: () {
    array_resize(*lis.reg_unit_ranges, lis.num_reg_units);
    for *lis.reg_unit_ranges it.* = null;
    new_ranges: [..] u32; new_ranges.allocator = temp;
    b := ra_mf_first_block();
    while b != MBB_NONE {
        defer b = ra_mbb_next(b);
        if (b != ra_mf_first_block() && !ra_mbb_is_eh_pad(b)) || mbb(b).live_ins.count == 0 continue;
        begin := sl_get_mbb_start_idx(b);
        for li: mbb(b).live_ins {
            for unit: x86_reg_regunits(li.reg) {
                lr := lis.reg_unit_ranges[unit];
                if !lr {
                    lr = lis_new_unit_range();
                    lis.reg_unit_ranges[unit] = lr;
                    array_add(*new_ranges, cast(u32) unit);
                }
                lr_create_dead_def(lr, begin);
            }
        }
    }
    for unit: new_ranges lis_compute_reg_unit_range(lis.reg_unit_ranges[unit], unit);
}

// getRegUnit: computed on demand
lis_get_reg_unit :: (unit: u32) -> *Live_Range {
    lr := lis.reg_unit_ranges[unit];
    if !lr {
        lr = lis_new_unit_range();
        lis.reg_unit_ranges[unit] = lr;
        lis_compute_reg_unit_range(lr, unit);
    }
    return lr;
}
// register unit ranges are recycled like intervals (lis_interval_pool): emptied, capacity kept
lis_unit_range_pool: [..] *Live_Range;
lis_new_unit_range :: () -> *Live_Range {
    if !lis_unit_range_pool.count return New(Live_Range);
    return pop(*lis_unit_range_pool);
}
lis_free_unit_range :: (lr: *Live_Range) {
    lr.segments.count = 0; lr.valnos.count = 0;
    if !lis_unit_range_pool.allocator.proc lis_unit_range_pool.allocator = context.default_allocator;
    array_add(*lis_unit_range_pool, lr);
}
lis_get_cached_reg_unit :: (unit: u32) -> *Live_Range { return lis.reg_unit_ranges[unit]; }
lis_remove_reg_unit :: (unit: u32) {
    lr := lis.reg_unit_ranges[unit];
    if lr lis_free_unit_range(lr);
    lis.reg_unit_ranges[unit] = null;
}
// removeAllRegUnitsForPhysReg
lis_remove_all_reg_units_for_phys_reg :: (reg: Mreg) { for u: x86_reg_regunits(reg) lis_remove_reg_unit(u); }

lis_get_instruction_index :: inline (m: Mi) -> Slot_Index { return sl_get_instruction_index(m); }
lis_get_instruction_from_index :: inline (s: Slot_Index) -> Mi { return sl_get_instruction_from_index(s); }
lis_get_mbb_start_idx :: inline (b: Mbb) -> Slot_Index { return sl_get_mbb_start_idx(b); }
lis_get_mbb_end_idx :: inline (b: Mbb) -> Slot_Index { return sl_get_mbb_end_idx(b); }
lis_get_mbb_from_index :: inline (s: Slot_Index) -> Mbb { return sl_get_mbb_from_index(s); }
lis_insert_machine_instr_in_maps :: (m: Mi) -> Slot_Index { return sl_insert_machine_instr_in_maps(m); }
lis_remove_machine_instr_from_maps :: (m: Mi) { sl_remove_machine_instr_from_maps(m); }
lis_replace_machine_instr_in_maps :: (m: Mi, n: Mi) -> Slot_Index { return sl_replace_machine_instr_in_maps(m, n); }
lis_is_not_in_mi_maps :: (m: Mi) -> bool { return !sl_has_index(m); }

// insertMachineInstrRangeInMaps(B, E)
lis_insert_machine_instr_range_in_maps :: (first: Mi, end: Mi) {
    m := first;
    while m != end && m != MI_NONE {
        if !sl_is_debug_or_pseudo(m) sl_insert_machine_instr_in_maps(m);
        m = ra_mi_next(m);
    }
}

lis_is_live_in_to_mbb :: (lr: *Live_Range, b: Mbb) -> bool { return lr_live_at(lr, sl_get_mbb_start_idx(b)); }
lis_is_live_out_of_mbb :: (lr: *Live_Range, b: Mbb) -> bool { return lr_live_at(lr, si_prev_slot(sl_get_mbb_end_idx(b))); }

// ---------------------------------------------------------------- shrinkToUses
Shrink_Work :: struct { idx: Slot_Index; v: Vni; }

lis_create_segments_for_values :: (lr: *Live_Range, vnis: [] Vni) {
    for v: vnis {
        if vni_is_unused(v) continue;
        def := vni_def(v);
        lr_add_segment(lr, .{def, si_dead_slot(def), v});
    }
}

lis_live_out_stamp: [..] u32;   // by block number
lis_live_out_gen: u32;
// LiveOut.insert(Pred).second
lis_live_out_insert :: inline (n: s32) -> bool {
    if n >= lis_live_out_stamp.count {
        if !lis_live_out_stamp.allocator.proc lis_live_out_stamp.allocator = context.default_allocator;
        array_resize(*lis_live_out_stamp, max(cast(s64) n + 1, cast(s64) mfn.numbering.count));
    }
    if lis_live_out_stamp[n] == lis_live_out_gen return false;
    lis_live_out_stamp[n] = lis_live_out_gen;
    return true;
}
lis_extend_segments_to_uses :: (segs: *Live_Range, work: *[..] Shrink_Work, reg: Mreg) {
    used_phis: [..] Vni; used_phis.allocator = temp;
    // LiveOut (SmallPtrSet of blocks): a stamp per block number, this call's = lis_live_out_gen
    lis_live_out_gen += 1;
    if lis_live_out_gen == 0 { for *lis_live_out_stamp it.* = 0; lis_live_out_gen = 1; }
    old_range := lis_get_interval(reg);
    while work.count {
        w := pop(work);
        idx := w.idx; v := w.v;
        b := sl_get_mbb_from_index(si_prev_slot(idx));
        block_start := sl_get_mbb_start_idx(b);
        ext := lr_extend_in_block(segs, block_start, idx);
        if ext != VNI_NONE {
            if !vni_is_phi_def(v) || vni_def(v) != block_start continue;
            dup := false;
            for used_phis if it == v { dup = true; break; }
            if dup continue;
            array_add(*used_phis, v);
            for p: ra_mbb_preds(b) {
                if !lis_live_out_insert(mbb(p).number) continue;
                stop := sl_get_mbb_end_idx(p);
                pv := lr_get_vn_info_before(old_range, stop);
                if pv != VNI_NONE array_add(work, .{stop, pv});
            }
            continue;
        }
        lr_add_segment(segs, .{block_start, idx, v});
        for p: ra_mbb_preds(b) {
            if !lis_live_out_insert(mbb(p).number) continue;
            stop := sl_get_mbb_end_idx(p);
            ov := lr_get_vn_info_before(old_range, stop);
            if ov != VNI_NONE array_add(work, .{stop, v});
        }
    }
}

lis_shrink_to_uses :: (li: *Live_Interval, dead: *[..] Mi = null) -> bool {
    work: [..] Shrink_Work; work.allocator = temp;
    reg := li.reg;
    for use_mi: lis_reg_instructions(reg) {
        if mi_is_debug_instr(use_mi) || !mi_reads_vreg(use_mi, reg) continue;
        idx := si_reg_slot(sl_get_instruction_index(use_mi));
        q := lr_query(li, idx);
        v := lq_value_in(q);
        if v == VNI_NONE continue;
        dv := lq_value_defined(q);
        if dv != VNI_NONE idx = vni_def(dv);
        array_add(*work, .{idx, v});
    }
    new_lr: Live_Range;
    lis_create_segments_for_values(*new_lr, li.valnos);
    lis_extend_segments_to_uses(*new_lr, *work, reg);
    t := li.segments; li.segments = new_lr.segments; new_lr.segments = t;
    array_free(new_lr.segments);
    return lis_compute_dead_values(li, dead);
}

lis_compute_dead_values :: (li: *Live_Interval, dead: *[..] Mi) -> bool {
    may_split := false;
    for v: li.valnos {
        if vni_is_unused(v) continue;
        def := vni_def(v);
        i := lr_find_segment_containing(li, def);
        if li.segments[i].end != si_dead_slot(def) continue;
        if vni_is_phi_def(v) {
            vni_mark_unused(v);
            lr_remove_segment_at(li, i);
        } else {
            m := sl_get_instruction_from_index(def);
            ra_mi_add_register_dead(m, li.reg, false);
            if dead && lis_all_defs_are_dead(m) array_add(dead, m);
        }
        may_split = true;
    }
    return may_split;
}

// extendToIndices
lis_extend_to_indices :: (lr: *Live_Range, indices: [] Slot_Index, undefs: [] Slot_Index = .[]) {
    lrc_reset(*lis_calc);
    for idx: indices lrc_extend(*lis_calc, lr, idx, 0, undefs);
}

// pruneValue
lis_prune_value :: (lr: *Live_Range, kill: Slot_Index, end_points: *[..] Slot_Index) {
    q := lr_query(lr, kill);
    v := ifx lq_value_out_or_dead(q) != VNI_NONE then lq_value_out_or_dead(q) else lq_value_in(q);
    if v == VNI_NONE return;
    kill_mbb := sl_get_mbb_from_index(kill);
    mbb_end := sl_get_mbb_end_idx(kill_mbb);
    if si_lt(lq_end_point(q), mbb_end) {
        lr_remove_segment(lr, kill, lq_end_point(q));
        if end_points array_add(end_points, lq_end_point(q));
        return;
    }
    lr_remove_segment(lr, kill, mbb_end);
    if end_points array_add(end_points, mbb_end);
    visited: Table(s32, bool); visited.allocator = temp;
    // df_ext_iterator from each successor, sharing the visited set; skipChildren prunes
    Frame :: struct { b: Mbb; i: s64; }
    for succ: ra_mbb_succs(kill_mbb) {
        if table_find_pointer(*visited, mbb(succ).number) continue;
        stack: [..] Frame; stack.allocator = temp;
        // visit node: returns true when its children are to be walked
        visit :: (b: Mbb) -> bool #expand {
            start := sl_get_mbb_start_idx(b);
            end := sl_get_mbb_end_idx(b);
            q2 := lr_query(`lr, start);
            if lq_value_in(q2) != `v return false;
            if si_lt(lq_end_point(q2), end) {
                lr_remove_segment(`lr, start, lq_end_point(q2));
                if `end_points array_add(`end_points, lq_end_point(q2));
                return false;
            }
            lr_remove_segment(`lr, start, end);
            if `end_points array_add(`end_points, end);
            return true;
        }
        table_set(*visited, mbb(succ).number, true);
        if visit(succ) array_add(*stack, .{succ, 0});
        while stack.count {
            top := *stack[stack.count - 1];
            succs := ra_mbb_succs(top.b);
            if top.i >= succs.count { stack.count -= 1; continue; }
            s := succs[top.i];
            top.i += 1;
            if table_find_pointer(*visited, mbb(s).number) continue;
            table_set(*visited, mbb(s).number, true);
            if visit(s) array_add(*stack, .{s, 0});
        }
    }
}

// addKillFlags(VRM): phys_of maps a virtual register to its assigned physical register (0 = none)
lis_add_kill_flags :: (phys_of: (Mreg) -> Mreg) {
    RU :: struct { lr: *Live_Range; i: s64; }
    ru: [..] RU; ru.allocator = temp;
    for vi: 0..ra_num_vregs()-1 {
        reg := mreg_from_virt_index(cast(u32) vi);
        if lis_reg_nodbg_empty(reg) continue;
        li := lis_get_interval(reg);
        if lr_empty(li) continue;
        phys := phys_of(reg);
        if !phys continue;
        ru.count = 0;
        for unit: x86_reg_regunits(phys) {
            rr := lis_get_reg_unit(unit);
            if lr_empty(rr) continue;
            array_add(*ru, .{rr, lr_find(rr, li.segments[0].end)});
        }
        for ri: 0..li.segments.count-1 {
            seg_end := li.segments[ri].end;
            if si_is_block(seg_end) continue;
            m := sl_get_instruction_from_index(seg_end);
            if m == MI_NONE continue;
            cancel := false;
            for *rup: ru {
                if rup.i == rup.lr.segments.count continue;
                rup.i = lr_advance_to(rup.lr, rup.i, seg_end);
                if rup.i == rup.lr.segments.count || si_ge(rup.lr.segments[rup.i].start, seg_end) continue;
                cancel = true;
                break;
            }
            if !cancel ra_mi_add_register_killed(m, reg, false);
            else mi_clear_register_kills(m, reg);
        }
    }
}
// MachineInstr::clearRegisterKills (virtual register)
mi_clear_register_kills :: (m: Mi, reg: Mreg) {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        if (ra_is_physical(r) && ra_is_physical(reg) && x86_is_sub_register_eq(reg, r)) || r == reg ra_mo_set_kill(o, false);
    }
}

lis_interval_is_in_one_mbb :: (li: *Live_Interval) -> Mbb {
    start := lr_begin_index(li);
    if si_is_block(start) return MBB_NONE;
    stop := lr_end_index(li);
    if si_is_block(stop) return MBB_NONE;
    b1 := sl_get_mbb_from_index(start);
    b2 := sl_get_mbb_from_index(stop);
    return ifx b1 == b2 then b1 else MBB_NONE;
}

lis_has_phi_kill :: (li: *Live_Interval, v: Vni) -> bool {
    for phi: li.valnos {
        if vni_is_unused(phi) || !vni_is_phi_def(phi) continue;
        phi_mbb := sl_get_mbb_from_index(vni_def(phi));
        if ra_mbb_pred_count(phi_mbb) > 100 return true;
        for p: ra_mbb_preds(phi_mbb) if v == lr_get_vn_info_before(li, sl_get_mbb_end_idx(p)) return true;
    }
    return false;
}

lis_add_segment_to_end_of_block :: (reg: Mreg, start_inst: Mi) -> Live_Segment {
    li := lis_get_or_create_empty_interval(reg);
    idx := si_reg_slot(sl_get_instruction_index(start_inst));
    v := lr_get_next_value(li, idx);
    s := Live_Segment.{idx, sl_get_mbb_end_idx(ra_mi_parent(start_inst)), v};
    lr_add_segment(li, s);
    return s;
}

// checkRegMaskInterference: usable[r] = false for registers clobbered by some regmask the interval crosses
// UsableRegs as a bit vector (32 registers per word, as BitVector): lis_usable_reg tests one register
lis_usable_reg :: inline (usable: [] u32, r: u32) -> bool { return (usable[r / 32] >> (r % 32)) & 1 != 0; }
lis_check_reg_mask_interference :: (li: *Live_Interval, usable: *[..] u32) -> bool {
    if lr_empty(li) return false;
    live_i: s64 = 0; live_e := li.segments.count;
    slots: [] Slot_Index; bits: [] s64;
    one := lis_interval_is_in_one_mbb(li);
    if one != MBB_NONE {
        slots = lis_get_reg_mask_slots_in_block(mbb(one).number);
        bits = lis_get_reg_mask_bits_in_block(mbb(one).number);
    } else {
        slots = lis.reg_mask_slots;
        bits = lis.reg_mask_bits;
    }
    slot_i: s64 = 0;
    while slot_i < slots.count && si_lt(slots[slot_i], li.segments[live_i].start) slot_i += 1;
    slot_e := slots.count;
    if slot_i == slot_e return false;
    found := false;
    words: [(X86.NUM_TARGET_REGS + 31) / 32] u32;
    union_bit_mask :: (k: s64) #expand {
        if !`found {
            for *`words it.* = 0xFFFF_FFFF;
            `found = true;
        }
        // BitVector::clearBitsNotInMask, word-wise
        mask := lis_reg_mask_bits(`bits[k]);
        for w: 0..`words.count-1 `words[w] &= ifx w < mask.count then mask[w] else 0;
    }
    expand :: () #expand {
        if `found {
            `usable.count = 0;
            for w: `words array_add(`usable, w);
        }
    }
    while true {
        while si_lt(slots[slot_i], li.segments[live_i].end) {
            union_bit_mask(slot_i);
            slot_i += 1;
            if slot_i == slot_e { expand(); return found; }
        }
        // hasLiveThroughUse: STATEPOINT only (unsupported)
        live_i += 1;
        if live_i == live_e || slot_i == slot_e || si_gt(slots[slot_i], lr_end_index(li)) { expand(); return found; }
        while si_lt(li.segments[live_i].end, slots[slot_i]) live_i += 1;
        while si_lt(slots[slot_i], li.segments[live_i].start) {
            slot_i += 1;
            if slot_i == slot_e { expand(); return found; }
        }
    }
    expand();
    return found;
}

lis_remove_phys_reg_def_at :: (reg: Mreg, pos: Slot_Index) {
    for unit: x86_reg_regunits(reg) {
        lr := lis_get_cached_reg_unit(unit);
        if lr {
            v := lr_get_vn_info_at(lr, pos);
            if v != VNI_NONE lr_remove_val_no(lr, v);
        }
    }
}

lis_remove_vreg_def_at :: (li: *Live_Interval, pos: Slot_Index) {
    v := lr_get_vn_info_at(li, pos);
    if v != VNI_NONE lr_remove_val_no(li, v);
}

// MRI->cloneVirtualRegister: mri_clone_virtual_register (ra_lre.jai: notifies the active LiveRangeEdits)

lis_split_separate_components :: (li: *Live_Interval, split: *[..] *Live_Interval) {
    eq: Connected_VN_Info_Eq_Classes;
    num := cveq_classify(*eq, li);
    if num <= 1 return;
    reg := li.reg;
    for i: 1..num-1 {
        nr := mri_clone_virtual_register(reg);
        nli := lis_create_empty_interval(nr);
        array_add(split, nli);
    }
    cveq_distribute(*eq, li, split.*);
}

// ---------------------------------------------------------------- ConnectedVNInfoEqClasses
Connected_VN_Info_Eq_Classes :: struct { ec: Int_Eq_Classes; }

cveq_classify :: (c: *Connected_VN_Info_Eq_Classes, lr: *Live_Range) -> u32 {
    iec_clear(*c.ec);
    iec_grow(*c.ec, lr_num_val_nums(lr));
    used := VNI_NONE; unused := VNI_NONE;
    for v: lr.valnos {
        if vni_is_unused(v) {
            if unused != VNI_NONE iec_join(*c.ec, vni(unused).id, vni(v).id);
            unused = v;
            continue;
        }
        used = v;
        if vni_is_phi_def(v) {
            b := sl_get_mbb_from_index(vni_def(v));
            for p: ra_mbb_preds(b) {
                pv := lr_get_vn_info_before(lr, sl_get_mbb_end_idx(p));
                if pv != VNI_NONE iec_join(*c.ec, vni(v).id, vni(pv).id);
            }
        } else {
            uv := lr_get_vn_info_before(lr, vni_def(v));
            if uv != VNI_NONE iec_join(*c.ec, vni(v).id, vni(uv).id);
        }
    }
    if used != VNI_NONE && unused != VNI_NONE iec_join(*c.ec, vni(used).id, vni(unused).id);
    iec_compress(*c.ec);
    return c.ec.num_classes;
}
cveq_get_eq_class :: (c: *Connected_VN_Info_Eq_Classes, v: Vni) -> u32 { return c.ec.ec[vni(v).id]; }

cveq_distribute :: (c: *Connected_VN_Info_Eq_Classes, li: *Live_Interval, liv: [] *Live_Interval) {
    for o: lis_reg_operands(li.reg) {
        m := mfn.operands[o].parent;
        v: Vni;
        if mi_is_debug_instr(m) {
            idx := sl_get_index_before(m);
            v = lq_value_out(lr_query(li, idx));
        } else {
            idx := sl_get_instruction_index(m);
            q := lr_query(li, idx);
            v = ifx ra_mo_reads_reg(o) then lq_value_in(q) else lq_value_defined(q);
        }
        if v == VNI_NONE continue;
        eq := cveq_get_eq_class(c, v);
        if eq ra_mo_set_reg(o, liv[eq - 1].reg);
    }
    lrs: [..] *Live_Range; lrs.allocator = temp;
    for liv array_add(*lrs, *it.range);
    lr_distribute_range(li, lrs, c.ec.ec);
}

// ---------------------------------------------------------------- printing (debug)
lis_print :: () -> string {
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "********** INTERVALS **********\n");
    for lr, u: lis.reg_unit_ranges if lr print_to_builder(*sb, "unit% %\n", u, lr_print(lr));
    for li: lis.vreg_intervals if li print_to_builder(*sb, "%%(%) % weight:%\n", "%", mreg_virt_index(li.reg), li.reg, lr_print(li), li.weight);
    append(*sb, "RegMasks:");
    for lis.reg_mask_slots print_to_builder(*sb, " %", si_print(it));
    append(*sb, "\n");
    return builder_to_string(*sb);
}

lis_get_reg_mask_slots :: () -> [] Slot_Index { return lis.reg_mask_slots; }
lis_get_reg_mask_bits :: () -> [] s64 { return lis.reg_mask_bits; }

// LiveIntervals computed for the current function
lis_is_current :: () -> bool { return lis.valid && lis.fn_serial == mfn_serial(); }

// a function identity for caches (the IR function and its number)
mfn_serial :: () -> s64 { return (cast(s64) mfn.ir_func << 20) ^ cast(s64) mfn.function_number; }
