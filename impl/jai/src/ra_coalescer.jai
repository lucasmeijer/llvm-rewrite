// RegisterCoalescer: port of llvm/lib/CodeGen/RegisterCoalescer.cpp (+ RegisterCoalescer.h), and the
// TargetRegisterInfo class queries it needs (getMatchingSuperRegClass, getCommonSuperRegClass from
// TargetRegisterInfo.cpp, SuperRegClassIterator).

// ---------------------------------------------------------------- TargetRegisterInfo helpers
// SuperRegClassIterator(RC, TRI, IncludeSelf): (sub-register index, offset of its class mask in X86_RC_SUB_CLASS_MASKS)
Rc_Super_Entry :: struct { sub_reg: u32; mask_off: u32; }
trc_super_reg_classes :: (rc: u32, include_self: bool) -> [..] Rc_Super_Entry {
    out: [..] Rc_Super_Entry; out.allocator = temp;
    mask_off := cast(u32) X86_REG_CLASSES[rc].sub_class_mask_off;
    idx := cast(u32) X86_REG_CLASSES[rc].super_reg_idx_off;
    if include_self array_add(*out, .{0, mask_off});
    while true {
        mask_off += X86_RC_WORDS;
        s := cast(u32) X86_RC_SUPER_REG_IDX_SEQS[idx];
        idx += 1;
        if !s break;
        array_add(*out, .{s, mask_off});
    }
    return out;
}
// firstCommonClass(A, B): -1 = nullptr
trc_first_common_class :: (a_off: u32, b_off: u32) -> s32 {
    for w: 0..X86_RC_WORDS-1 {
        common := X86_RC_SUB_CLASS_MASKS[a_off + cast(u32) w] & X86_RC_SUB_CLASS_MASKS[b_off + cast(u32) w];
        if common {
            k: u32 = 0;
            while !((common >> k) & 1) k += 1;
            return cast(s32) (w * 32 + k);
        }
    }
    return -1;
}
// getMatchingSuperRegClass(A, B, Idx): -1 = nullptr
trc_get_matching_super_reg_class :: (a: u32, b: u32, idx: u32) -> s32 {
    for e: trc_super_reg_classes(b, false)
        if e.sub_reg == idx return trc_first_common_class(e.mask_off, X86_REG_CLASSES[a].sub_class_mask_off);
    return -1;
}
// getCommonSuperRegClass(RCA, SubA, RCB, SubB, PreA, PreB): -1 = nullptr
trc_get_common_super_reg_class :: (rca_in: u32, suba_in: u32, rcb_in: u32, subb_in: u32) -> s32, pre_a: u32, pre_b: u32 {
    rca := rca_in; suba := suba_in; rcb := rcb_in; subb := subb_in;
    best: s32 = -1;
    pre_a, pre_b: u32;
    swapped := false;
    if x86_rc_reg_size_bits(rca) < x86_rc_reg_size_bits(rcb) {
        t := rca; rca = rcb; rcb = t;
        t = suba; suba = subb; subb = t;
        swapped = true;
    }
    min_size := x86_rc_reg_size_bits(rca);
    best_pa, best_pb: u32;
    for ia: trc_super_reg_classes(rca, true) {
        final_a := x86_compose_sub_reg_indices(ia.sub_reg, suba);
        for ib: trc_super_reg_classes(rcb, true) {
            rc := trc_first_common_class(ia.mask_off, ib.mask_off);
            if rc < 0 || x86_rc_reg_size_bits(cast(u32) rc) < min_size continue;
            final_b := x86_compose_sub_reg_indices(ib.sub_reg, subb);
            if final_a != final_b continue;
            if best >= 0 && x86_rc_reg_size_bits(cast(u32) rc) >= x86_rc_reg_size_bits(cast(u32) best) continue;
            best = rc;
            best_pa = ia.sub_reg; best_pb = ib.sub_reg;
            if x86_rc_reg_size_bits(cast(u32) best) == min_size break ia;
        }
    }
    if swapped return best, best_pb, best_pa;
    return best, best_pa, best_pb;
}

// ---------------------------------------------------------------- CoalescerPair
Coalescer_Pair :: struct {
    dst_reg: Mreg;
    src_reg: Mreg;
    dst_idx: u32;
    src_idx: u32;
    partial: bool;
    cross_class: bool;
    flipped: bool;
    new_rc: s32 = -1;    // -1 = nullptr (isPhys)
}

// CoalescerPair(VirtReg, PhysReg, TRI)
cp_set_regs :: (cp: *Coalescer_Pair, vreg: Mreg, phys: Mreg) {
    cp.* = .{};
    cp.dst_reg = phys;
    cp.src_reg = vreg;
}
cp_is_phys :: inline (cp: *Coalescer_Pair) -> bool { return cp.new_rc < 0; }

// isMoveInstr
rc_is_move_instr :: (m: Mi) -> bool, src: Mreg, dst: Mreg, src_sub: u32, dst_sub: u32 {
    opc := mi(m).opcode;
    if opc == X86.COPY {
        return true, ra_mo_reg(ra_op(m, 1)), ra_mo_reg(ra_op(m, 0)), ra_mo_subreg(ra_op(m, 1)), ra_mo_subreg(ra_op(m, 0));
    }
    if opc == X86.SUBREG_TO_REG {
        dsub := x86_compose_sub_reg_indices(ra_mo_subreg(ra_op(m, 0)), cast(u32) ra_mo_imm(ra_op(m, 2)));
        return true, ra_mo_reg(ra_op(m, 1)), ra_mo_reg(ra_op(m, 0)), ra_mo_subreg(ra_op(m, 1)), dsub;
    }
    return false, 0, 0, 0, 0;
}

cp_set_registers :: (cp: *Coalescer_Pair, m: Mi) -> bool {
    cp.src_reg = 0; cp.dst_reg = 0;
    cp.src_idx = 0; cp.dst_idx = 0;
    cp.new_rc = -1;
    cp.flipped = false; cp.cross_class = false;
    ok, src, dst, src_sub, dst_sub := rc_is_move_instr(m);
    if !ok return false;
    cp.partial = src_sub != 0 || dst_sub != 0;
    if ra_is_physical(src) {
        if ra_is_physical(dst) return false;
        t := src; src = dst; dst = t;
        u := src_sub; src_sub = dst_sub; dst_sub = u;
        cp.flipped = true;
    }
    src_rc := mri_reg_class(src);
    if ra_is_physical(dst) {
        if dst_sub {
            dst = x86_get_sub_reg(dst, dst_sub);
            if !dst return false;
            dst_sub = 0;
        }
        if src_sub {
            dst = x86_get_matching_super_reg(dst, src_sub, src_rc);
            if !dst return false;
        } else if !x86_rc_contains(src_rc, dst) {
            return false;
        }
    } else {
        dst_rc := mri_reg_class(dst);
        if src_sub && dst_sub {
            if src == dst && src_sub != dst_sub return false;
            rc, pa, pb := trc_get_common_super_reg_class(src_rc, src_sub, dst_rc, dst_sub);
            cp.new_rc = rc; cp.src_idx = pa; cp.dst_idx = pb;
            if rc < 0 return false;
        } else if dst_sub {
            cp.src_idx = dst_sub;
            cp.new_rc = trc_get_matching_super_reg_class(dst_rc, src_rc, dst_sub);
        } else if src_sub {
            cp.dst_idx = src_sub;
            cp.new_rc = trc_get_matching_super_reg_class(src_rc, dst_rc, src_sub);
        } else {
            cp.new_rc = x86_rc_common_sub_class(dst_rc, src_rc);
        }
        if cp.new_rc < 0 return false;
        if cp.dst_idx && !cp.src_idx {
            t := src; src = dst; dst = t;
            u := cp.src_idx; cp.src_idx = cp.dst_idx; cp.dst_idx = u;
            cp.flipped = !cp.flipped;
        }
        cp.cross_class = cast(u32) cp.new_rc != dst_rc || cast(u32) cp.new_rc != src_rc;
    }
    cp.src_reg = src;
    cp.dst_reg = dst;
    return true;
}

cp_flip :: (cp: *Coalescer_Pair) -> bool {
    if ra_is_physical(cp.dst_reg) return false;
    t := cp.src_reg; cp.src_reg = cp.dst_reg; cp.dst_reg = t;
    u := cp.src_idx; cp.src_idx = cp.dst_idx; cp.dst_idx = u;
    cp.flipped = !cp.flipped;
    return true;
}

cp_is_coalescable :: (cp: *Coalescer_Pair, m: Mi) -> bool {
    if m == MI_NONE return false;
    ok, src, dst, src_sub, dst_sub := rc_is_move_instr(m);
    if !ok return false;
    if dst == cp.src_reg {
        t := src; src = dst; dst = t;
        u := src_sub; src_sub = dst_sub; dst_sub = u;
    } else if src != cp.src_reg {
        return false;
    }
    if ra_is_physical(cp.dst_reg) {
        if !ra_is_physical(dst) return false;
        if dst_sub dst = x86_get_sub_reg(dst, dst_sub);
        if !src_sub return cp.dst_reg == dst;
        return x86_get_sub_reg(cp.dst_reg, src_sub) == dst;
    }
    if cp.dst_reg != dst return false;
    return x86_compose_sub_reg_indices(cp.src_idx, src_sub) == x86_compose_sub_reg_indices(cp.dst_idx, dst_sub);
}

// LiveRange::overlaps(Other, CoalescerPair, SlotIndexes)
lr_overlaps_cp :: (lr: *Live_Range, other: *Live_Range, cp: *Coalescer_Pair) -> bool {
    if lr_empty(other) return false;
    a := lr; b := other;
    i := lr_find(a, lr_begin_index(other));
    ie := a.segments.count;
    if i == ie return false;
    j := lr_find(b, a.segments[i].start);
    je := b.segments.count;
    if j == je return false;
    while true {
        if si_lt(b.segments[j].start, a.segments[i].end) {
            def := si_max(a.segments[i].start, b.segments[j].start);
            if si_is_block(def) || !cp_is_coalescable(cp, sl_get_instruction_from_index(def)) return true;
        }
        if si_gt(b.segments[j].end, a.segments[i].end) {
            t := i; i = j; j = t;
            t = ie; ie = je; je = t;
            tr := a; a = b; b = tr;
        }
        while true {
            j += 1;
            if j == je return false;
            if !si_le(b.segments[j].end, a.segments[i].start) break;
        }
    }
    return false;
}

// ---------------------------------------------------------------- helpers (MRI / MachineInstr / MachineOperand)
// TRI->getSubRegIndexLaneMask with index 0 = all lanes
rc_lane_mask :: (idx: u32) -> u64 { if idx == 0 return 0xFFFF_FFFF_FFFF_FFFF; return ra_sub_reg_lane_mask(idx); }

// MachineOperand::substVirtReg
mo_subst_virt_reg :: (o: Mo, reg: Mreg, sub_idx_in: u32) {
    sub_idx := sub_idx_in;
    if sub_idx && ra_mo_subreg(o) sub_idx = x86_compose_sub_reg_indices(sub_idx, ra_mo_subreg(o));
    ra_mo_set_reg(o, reg);
    if sub_idx ra_mo_set_subreg(o, sub_idx);
}
// MachineOperand::substPhysReg
mo_subst_phys_reg :: (o: Mo, reg_in: Mreg) {
    reg := reg_in;
    if ra_mo_subreg(o) {
        reg = x86_get_sub_reg(reg, ra_mo_subreg(o));
        ra_mo_set_subreg(o, 0);
        if ra_mo_is_def(o) ra_mo_set_undef(o, false);
    }
    ra_mo_set_reg(o, reg);
}
// MachineInstr::substituteRegister (virtual FromReg)
mi_substitute_register :: (m: Mi, from: Mreg, to_in: Mreg, sub_idx: u32) {
    to := to_in;
    if ra_is_physical(to) && sub_idx to = x86_get_sub_reg(to, sub_idx);
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || ra_mo_reg(o) != from continue;
        if ra_is_physical(to) mo_subst_phys_reg(o, to); else mo_subst_virt_reg(o, to, sub_idx);
    }
}
// MRI->clearKillFlags: mri_clear_kill_flags (ms_core.jai)
mri_has_one_non_dbg_use_rc :: (reg: Mreg) -> bool {
    n := 0;
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & (MO_DEF | MO_DEBUG)) { n += 1; if n > 1 return false; }
        o = op.reg_next;
    }
    return n == 1;
}
// MRI->isConstantPhysReg: mri_is_constant_phys_reg (ms_peephole.jai; reserved registers via mri_is_reserved)
// TargetRegisterInfo::isInAllocatableClass: a per-register table (LLVM's is generated; here built on first use)
lv_is_allocatable_reg :: (r: u32) -> bool {
    if !lv_allocatable_table_built {
        for reg: 0..X86.NUM_TARGET_REGS-1 {
            a := false;
            for rc: 0..X86.NUM_REG_CLASSES-1 if x86_rc_is_allocatable(cast(u32) rc) && x86_rc_contains(cast(u32) rc, cast(u32) reg) { a = true; break; }
            lv_allocatable_table[reg] = a;
        }
        lv_allocatable_table_built = true;
    }
    if r >= X86.NUM_TARGET_REGS return false;
    return lv_allocatable_table[r];
}
lv_allocatable_table: [X86.NUM_TARGET_REGS] bool;
lv_allocatable_table_built := false;
// MachineInstr::isMoveReg / TII->isCopyInstr (X86: MoveReg instructions, not an undef subreg def)
rc_is_copy_instr :: (m: Mi) -> bool {
    opc := mi(m).opcode;
    if opc == X86.COPY return true;
    if mcid_has(opc, MCID.MoveReg) {
        if ra_mo_is_undef(ra_op(m, 0)) && ra_mo_subreg(ra_op(m, 0)) return false;
        return true;
    }
    return false;
}
// MachineInstr::readsRegister(Reg, TRI) for a physical register (overlap)
mi_reads_phys_register :: (m: Mi, reg: Mreg) -> bool {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        if r && ra_is_physical(r) && x86_regs_overlap(r, reg) return true;
    }
    return false;
}
// RegisterClassInfo::getNumAllocatableRegs (only compared with 0 here)
rc_num_allocatable_regs :: (rc: u32) -> s64 { return rc_num_allocatable_regs_order(rc); }

// MachineLoopInfo::getLoopDepth by block number (natural loops from back edges to dominating headers)
rc_compute_loop_depths :: (depth: *[..] u32) {
    nb := lis.block_by_number.count;
    array_resize(depth, nb);
    for *depth.* it.* = 0;
    in_loop: [..] bool; in_loop.allocator = temp; array_resize(*in_loop, nb);
    work: [..] s32; work.allocator = temp;
    for hn: 0..nb-1 {
        h := lis.block_by_number[hn];
        if h == MBB_NONE || !lis_dom_has_node(cast(s32) hn) continue;
        for *in_loop it.* = false;
        any := false;
        work.count = 0;
        for p: ra_mbb_preds(h) {
            pn := mbb(p).number;
            if lis_dom_has_node(pn) && lis_dom_dominates(cast(s32) hn, pn) { array_add(*work, pn); any = true; }
        }
        if !any continue;
        in_loop[hn] = true;
        while work.count {
            b := pop(*work);
            if in_loop[b] continue;
            in_loop[b] = true;
            for p: ra_mbb_preds(lis.block_by_number[b]) {
                pn := mbb(p).number;
                if lis_dom_has_node(pn) && !in_loop[pn] array_add(*work, pn);
            }
        }
        for i: 0..nb-1 if in_loop[i] depth.*[i] += 1;
    }
}

// ---------------------------------------------------------------- RegisterCoalescer state
Reg_Coalescer :: struct {
    work_list: [..] Mi;          // MI_NONE = null entry
    local_work_list: [..] Mi;
    erased: Table(Mi, bool);     // ErasedInstrs
    dead_defs: [..] Mi;
    inflate_regs: [..] Mreg;
    to_be_updated: [..] Mreg;    // DenseSet (order irrelevant: lateLiveIntervalUpdate shrinks each)
    large_li_visits: Table(Mreg, u64);
    loop_depth: [..] u32;
    shrink_main_range: bool;
    join_global_copies: bool;
    join_split_edges: bool;
}

rc_erased :: (c: *Reg_Coalescer, m: Mi) -> bool { found, v := table_find(*c.erased, m); return found; }

rc_delete_instr :: (c: *Reg_Coalescer, m: Mi) {
    table_set(*c.erased, m, true);
    sl_remove_machine_instr_from_maps(m);
    ra_mi_erase(m);
}

rc_shrink_to_uses :: (c: *Reg_Coalescer, li: *Live_Interval, dead: *[..] Mi = null) {
    if lis_shrink_to_uses(li, dead) {
        split: [..] *Live_Interval; split.allocator = temp;
        lis_split_separate_components(li, *split);
    }
}

// LiveRangeEdit(nullptr, NewRegs, MF, LIS, nullptr, this).eliminateDeadDefs(DeadDefs) (no VRM; foldAsLoad and the
// dead-remat paths need a VirtRegMap and are inactive here)
rc_use_is_kill :: (li: *Live_Interval, o: Mo) -> bool {
    idx := si_reg_slot(sl_get_instruction_index(mfn.operands[o].parent));
    return lq_is_kill(lr_query(li, idx));
}
rc_eliminate_dead_def :: (c: *Reg_Coalescer, m: Mi, to_shrink: *[..] *Live_Interval) {
    idx := si_reg_slot(sl_get_instruction_index(m));
    opc := mi(m).opcode;
    if opc == X86.INLINEASM || opc == X86.INLINEASM_BR return;
    saw_store := false;
    if !mi_is_safe_to_move(m, *saw_store) return;
    regs_to_erase: [..] Mreg; regs_to_erase.allocator = temp;
    reads_phys := false;
    add_shrink :: (s: *[..] *Live_Interval, li: *Live_Interval) { for s.* if it == li return; array_add(s, li); }
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) continue;
        reg := ra_mo_reg(o);
        if !ra_is_virtual(reg) {
            if reg && ra_mo_reads_reg(o) && !lis.reserved[reg] reads_phys = true;
            else if ra_mo_is_def(o) lis_remove_phys_reg_def_at(reg, idx);
            continue;
        }
        li := lis_get_interval(reg);
        if (mi_reads_vreg(m, reg) && (ra_mo_is_def(o) || rc_is_copy_instr(m))) ||
           (ra_mo_reads_reg(o) && (mri_has_one_non_dbg_use_rc(reg) || rc_use_is_kill(li, o)))
            add_shrink(to_shrink, li);
        if ra_mo_is_def(o) {
            lis_remove_vreg_def_at(li, idx);
            if lr_empty(li) array_add(*regs_to_erase, reg);
        }
    }
    if reads_phys {
        ra_mi_set_opcode(m, X86.KILL);
        i := cast(s64) ra_nops(m);
        while i > 0 {
            o := ra_op(m, cast(u32) i - 1);
            if !(ra_mo_is_reg(o) && ra_is_physical(ra_mo_reg(o))) ra_mi_remove_operand(m, cast(u32) i - 1);
            i -= 1;
        }
        mi(m).mem_ops.count = 0;
    } else {
        table_set(*c.erased, m, true);   // LRE_WillEraseInstruction
        sl_remove_machine_instr_from_maps(m);
        ra_mi_erase(m);
    }
    for reg: regs_to_erase {
        if lis_has_interval(reg) && lis_reg_nodbg_empty(reg) {
            li := lis_get_interval(reg);
            for to_shrink.* if it == li { array_ordered_remove_by_index(to_shrink, it_index); break; }
            lis_remove_interval(reg);
        }
    }
}

rc_eliminate_dead_defs :: (c: *Reg_Coalescer) {
    to_shrink: [..] *Live_Interval; to_shrink.allocator = temp;
    while true {
        while c.dead_defs.count rc_eliminate_dead_def(c, pop(*c.dead_defs), *to_shrink);
        if !to_shrink.count break;
        li := pop(*to_shrink);
        if !lis_shrink_to_uses(li, *c.dead_defs) continue;
        lr_renumber_values(li);
        split: [..] *Live_Interval; split.allocator = temp;
        lis_split_separate_components(li, *split);
    }
}

// ---------------------------------------------------------------- adjustCopiesBackFrom & co.
rc_find_use_kill_operand_idx :: (m: Mi, reg: Mreg) -> s64 {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_reg(o) == reg && ra_mo_is_kill(o) return k;
    }
    return -1;
}

rc_adjust_copies_back_from :: (c: *Reg_Coalescer, cp: *Coalescer_Pair, copy_mi: Mi) -> bool {
    int_a := lis_get_interval(ifx cp.flipped then cp.dst_reg else cp.src_reg);
    int_b := lis_get_interval(ifx cp.flipped then cp.src_reg else cp.dst_reg);
    copy_idx := si_reg_slot(sl_get_instruction_index(copy_mi));
    bs := lr_find_segment_containing(int_b, copy_idx);
    if bs == int_b.segments.count return false;
    b_val_no := int_b.segments[bs].valno;
    if vni_def(b_val_no) != copy_idx return false;
    copy_use_idx := si_reg_slot(copy_idx, true);
    as := lr_find_segment_containing(int_a, copy_use_idx);
    if as == int_a.segments.count return false;
    a_val_no := int_a.segments[as].valno;
    a_copy_mi := sl_get_instruction_from_index(vni_def(a_val_no));
    if !cp_is_coalescable(cp, a_copy_mi) || !ra_mi_is_full_copy(a_copy_mi) return false;
    val_s := lr_find_segment_containing(int_b, si_prev_slot(vni_def(a_val_no)));
    if val_s == int_b.segments.count return false;
    val_s_end_inst := sl_get_instruction_from_index(si_prev_slot(int_b.segments[val_s].end));
    if val_s_end_inst == MI_NONE || ra_mi_parent(val_s_end_inst) != ra_mi_parent(copy_mi) return false;
    if val_s + 1 != bs return false;
    filler_start := int_b.segments[val_s].end;
    filler_end := int_b.segments[bs].start;
    vni(b_val_no).def = filler_start;
    lr_add_segment(int_b, .{filler_start, filler_end, b_val_no});
    val_s_valno := lr_get_vn_info_at(int_b, si_prev_slot(vni_def(a_val_no)));
    if b_val_no != val_s_valno lr_merge_value_number_into(int_b, b_val_no, val_s_valno);
    u := rc_find_use_kill_operand_idx(val_s_end_inst, int_b.reg);
    if u != -1 ra_mo_set_kill(ra_op(val_s_end_inst, cast(u32) u), false);
    mi_substitute_register(copy_mi, int_a.reg, int_b.reg, 0);
    // AS->end == CopyIdx (re-find: the segments of IntA are unchanged)
    as = lr_find_segment_containing(int_a, copy_use_idx);
    recompute := as != int_a.segments.count && int_a.segments[as].end == copy_idx;
    if recompute rc_shrink_to_uses(c, int_a);
    return true;
}

rc_has_other_reaching_defs :: (int_a: *Live_Interval, int_b: *Live_Interval, a_val_no: Vni, b_val_no: Vni) -> bool {
    if lis_has_phi_kill(int_a, a_val_no) return true;
    for aseg: int_a.segments {
        if aseg.valno != a_val_no continue;
        bi := lr_upper_bound(int_b, aseg.start);
        if bi != 0 bi -= 1;
        while bi != int_b.segments.count && si_ge(aseg.end, int_b.segments[bi].start) {
            defer bi += 1;
            s := int_b.segments[bi];
            if s.valno == b_val_no continue;
            if si_le(s.start, aseg.start) && si_gt(s.end, aseg.start) return true;
            if si_gt(s.start, aseg.start) && si_lt(s.start, aseg.end) return true;
        }
    }
    return false;
}

rc_add_segments_with_val_no :: (dst: *Live_Range, dst_val_no: Vni, src: *Live_Range, src_val_no: Vni) -> changed: bool, merged_with_dead: bool {
    changed, merged_dead := false, false;
    for s: src.segments {
        if s.valno != src_val_no continue;
        k := lr_add_segment(dst, .{s.start, s.end, dst_val_no});
        if si_is_dead(dst.segments[k].end) merged_dead = true;
        changed = true;
    }
    return changed, merged_dead;
}

rc_remove_copy_by_commuting_def :: (c: *Reg_Coalescer, cp: *Coalescer_Pair, copy_mi: Mi) -> bool, bool {
    int_a := lis_get_interval(ifx cp.flipped then cp.dst_reg else cp.src_reg);
    int_b := lis_get_interval(ifx cp.flipped then cp.src_reg else cp.dst_reg);
    copy_idx := si_reg_slot(sl_get_instruction_index(copy_mi));
    b_val_no := lr_get_vn_info_at(int_b, copy_idx);
    a_val_no := lr_get_vn_info_at(int_a, si_reg_slot(copy_idx, true));
    if vni_is_phi_def(a_val_no) return false, false;
    def_mi := sl_get_instruction_from_index(vni_def(a_val_no));
    if def_mi == MI_NONE return false, false;
    if !mi_is_commutable(def_mi) return false, false;
    def_idx := -1;
    if ra_nops(def_mi) for k: 0..ra_nops(def_mi)-1 {
        o := ra_op(def_mi, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == int_a.reg { def_idx = k; break; }
    }
    d := ra_op(def_mi, cast(u32) def_idx);
    if !ra_mo_is_tied(d) return false, false;
    use_op_idx := ra_mi_find_tied_operand_idx(def_mi, cast(u32) def_idx);
    if ra_is_virtual(int_a.reg) {
        found := false;
        if ra_nops(def_mi) for k: 0..ra_nops(def_mi)-1 {
            o := ra_op(def_mi, k);
            if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == int_a.reg && !ra_mo_subreg(o) found = true;
        }
        if !found return false, false;
    }
    s1: s64 = use_op_idx; s2: s64 = TII_COMMUTE_ANY_OPERAND_INDEX;
    if !tii_find_commuted_op_indices(def_mi, *s1, *s2) return false, false;
    new_dst_idx := cast(u32) s2;
    new_reg := ra_mo_reg(ra_op(def_mi, new_dst_idx));
    if new_reg != int_b.reg || !lq_is_kill(lr_query(int_b, vni_def(a_val_no))) return false, false;
    if rc_has_other_reaching_defs(int_a, int_b, a_val_no, b_val_no) return false, false;
    for o: ra_vreg_use_nodbg_operands(int_a.reg) {
        use_mi := mfn.operands[o].parent;
        op_no := cast(u32) mo_index_in_parent(o);
        use_idx := sl_get_instruction_index(use_mi);
        us := lr_find_segment_containing(int_a, use_idx);
        if us == int_a.segments.count || int_a.segments[us].valno != a_val_no continue;
        dd: u32;
        if ra_mi_is_reg_tied_to_def_operand(use_mi, op_no, *dd) return false, false;
    }
    if !tii_commute_instruction(def_mi, use_op_idx, new_dst_idx) return false, false;
    if ra_is_virtual(int_a.reg) && ra_is_virtual(int_b.reg) && !tii_constrain_reg_class(int_b.reg, mri_reg_class(int_a.reg))
        return false, false;
    for o: lis_reg_operands(int_a.reg) {
        if ra_mo_is_def(o) continue;   // use_operands
        if ra_mo_is_undef(o) continue;
        use_mi := mfn.operands[o].parent;
        if mi_is_debug_instr(use_mi) { ra_mo_set_reg(o, new_reg); continue; }
        use_idx := si_reg_slot(sl_get_instruction_index(use_mi), true);
        us := lr_find_segment_containing(int_a, use_idx);
        if int_a.segments[us].valno != a_val_no continue;
        ra_mo_set_kill(o, false);
        if ra_is_physical(new_reg) mo_subst_phys_reg(o, new_reg); else ra_mo_set_reg(o, new_reg);
        if use_mi == copy_mi continue;
        if mi(use_mi).opcode != X86.COPY continue;
        if ra_mo_reg(ra_op(use_mi, 0)) != int_b.reg || ra_mo_subreg(ra_op(use_mi, 0)) continue;
        def_idx2 := si_reg_slot(use_idx);
        dvni := lr_get_vn_info_at(int_b, def_idx2);
        if dvni == VNI_NONE continue;
        b_val_no = lr_merge_value_number_into(int_b, dvni, b_val_no);
        rc_delete_instr(c, use_mi);
    }
    shrink_b := false;
    vni(b_val_no).def = vni_def(a_val_no);
    ch, md := rc_add_segments_with_val_no(int_b, b_val_no, int_a, a_val_no);
    shrink_b |= md;
    lis_remove_vreg_def_at(int_a, vni_def(a_val_no));
    return true, shrink_b;
}

rc_remove_partial_redundancy :: (c: *Reg_Coalescer, cp: *Coalescer_Pair, copy_mi: Mi) -> bool {
    if !ra_mi_is_full_copy(copy_mi) return false;
    b := ra_mi_parent(copy_mi);
    if ra_mbb_is_eh_pad(b) || mbb(b).is_inline_asm_br_indirect_target return false;
    if ra_mbb_pred_count(b) != 2 return false;
    int_a := lis_get_interval(ifx cp.flipped then cp.dst_reg else cp.src_reg);
    int_b := lis_get_interval(ifx cp.flipped then cp.src_reg else cp.dst_reg);
    copy_idx := si_reg_slot(sl_get_instruction_index(copy_mi), true);
    a_val_no := lr_get_vn_info_at(int_a, copy_idx);
    if !vni_is_phi_def(a_val_no) return false;
    if lr_overlaps_range(int_b, sl_get_mbb_start_idx(b), copy_idx) return false;
    found_reverse := false;
    copy_left_bb := MBB_NONE;
    for pred: ra_mbb_preds(b) {
        pval := lr_get_vn_info_before(int_a, sl_get_mbb_end_idx(pred));
        def_mi := sl_get_instruction_from_index(vni_def(pval));
        if def_mi == MI_NONE || !ra_mi_is_full_copy(def_mi) { copy_left_bb = pred; continue; }
        if ra_mo_reg(ra_op(def_mi, 0)) != int_a.reg || ra_mo_reg(ra_op(def_mi, 1)) != int_b.reg || ra_mi_parent(def_mi) != pred {
            copy_left_bb = pred; continue;
        }
        changed := false;
        for v: int_b.valnos {
            if vni_is_unused(v) continue;
            if si_lt(vni_def(pval), vni_def(v)) && si_lt(vni_def(v), sl_get_mbb_end_idx(pred)) { changed = true; break; }
        }
        if changed { copy_left_bb = pred; continue; }
        found_reverse = true;
    }
    if !found_reverse return false;
    if copy_left_bb != MBB_NONE && ra_mbb_succ_count(copy_left_bb) > 1 return false;
    if copy_left_bb != MBB_NONE {
        ins_pos := ra_mbb_first_terminator(copy_left_bb);
        if ins_pos != MI_NONE {
            ins_idx := si_reg_slot(sl_get_instruction_index(ins_pos), true);
            if lr_overlaps_range(int_b, ins_idx, sl_get_mbb_end_idx(copy_left_bb)) return false;
        }
        n := ra_build_mi(copy_left_bb, ins_pos, X86.COPY);
        ra_add_reg(n, int_b.reg, RA_DEFINE);
        ra_add_reg(n, int_a.reg, 0);
        nidx := si_reg_slot(sl_insert_machine_instr_in_maps(n));
        lr_create_dead_def(int_b, nidx);
        table_remove(*c.erased, n);
    }
    is_undef_copy := ra_mo_is_undef(ra_op(copy_mi, 1));
    rc_delete_instr(c, copy_mi);
    end_points: [..] Slot_Index; end_points.allocator = temp;
    b_val_no := lq_value_out_or_dead(lr_query(int_b, copy_idx));
    lis_prune_value(int_b, si_reg_slot(copy_idx), *end_points);
    vni_mark_unused(b_val_no);
    if is_undef_copy {
        for o: ra_vreg_use_nodbg_operands(int_b.reg) {
            use_idx := sl_get_instruction_index(mfn.operands[o].parent);
            if !lr_live_at(int_b, use_idx) ra_mo_set_undef(o, true);
        }
    }
    lis_extend_to_indices(int_b, end_points);
    rc_shrink_to_uses(c, int_b);
    rc_shrink_to_uses(c, int_a);
    return true;
}

// reMaterializeDef (RegisterCoalescer.cpp) over LiveRangeEdit (ra_lre.jai, jai_l5_greedy). No subranges.
rc_rematerialize_def :: (c: *Reg_Coalescer, cp: *Coalescer_Pair, copy_mi: Mi) -> bool, is_def_copy: bool {
    src_reg := ifx cp.flipped then cp.dst_reg else cp.src_reg;
    src_idx := ifx cp.flipped then cp.dst_idx else cp.src_idx;
    dst_reg := ifx cp.flipped then cp.src_reg else cp.dst_reg;
    dst_idx := ifx cp.flipped then cp.src_idx else cp.dst_idx;
    if ra_is_physical(src_reg) return false, false;
    src_int := lis_get_interval(src_reg);
    copy_idx := sl_get_instruction_index(copy_mi);
    val_no := lq_value_in(lr_query(src_int, copy_idx));
    if val_no == VNI_NONE return false, false;
    if vni_is_phi_def(val_no) || vni_is_unused(val_no) return false, false;
    def_mi := sl_get_instruction_from_index(vni_def(val_no));
    if def_mi == MI_NONE return false, false;
    dopc := mi(def_mi).opcode;
    if dopc == X86.COPY || dopc == X86.SUBREG_TO_REG return false, true;
    if !mcid_has(dopc, MCID.CheapAsAMove) return false, false;   // TII->isAsCheapAsAMove
    if !tii_is_rematerializable(def_mi) return false, false;
    saw_store := false;
    if !mi_is_safe_to_move(def_mi, *saw_store) return false, false;
    if mcid_num_defs(dopc) != 1 return false, false;
    if src_idx && dst_idx return false, false;
    dst_operand := ra_op(copy_mi, 0);
    copy_dst_reg := ra_mo_reg(dst_operand);
    if ra_mo_subreg(dst_operand) && !ra_mo_is_undef(dst_operand) return false, false;
    if ra_is_physical(copy_dst_reg) && cp.partial {
        for unit: x86_reg_regunits(dst_reg) {
            in_copy := false;
            for u2: x86_reg_regunits(copy_dst_reg) if u2 == unit { in_copy = true; break; }
            if in_copy continue;
            if lr_live_at(lis_get_reg_unit(unit), copy_idx) return false, false;
        }
    }
    def_sub_idx := ra_mo_subreg(ra_op(def_mi, 0));
    def_rc := mcid_op_reg_class(dopc, 0, 0);   // TII->getRegClass(MCID, 0): -1 = none
    if dopc != X86.IMPLICIT_DEF {
        if ra_is_physical(dst_reg) {
            new_dst_reg := dst_reg;
            new_dst_idx := x86_compose_sub_reg_indices(cp.src_idx, def_sub_idx);
            if new_dst_idx new_dst_reg = x86_get_sub_reg(dst_reg, new_dst_idx);
            if def_rc < 0 || !x86_rc_contains(cast(u32) def_rc, new_dst_reg) return false, false;
        }
    }
    if !all_uses_available_at(def_mi, copy_idx) return false, false;
    b := ra_mi_parent(copy_mi);
    mii := ra_mi_next(copy_mi);
    rm: Lre_Remat; rm.parent_vni = val_no; rm.orig_mi = def_mi;
    new_regs: [..] Mreg; new_regs.allocator = temp;
    edit := lre_create(src_reg, *new_regs, .COALESCER, false, false);
    lre_begin(*edit);
    lre_rematerialize_at(*edit, b, mii, dst_reg, *rm, false, src_idx, copy_mi);
    new_mi := ifx mii == MI_NONE then ra_mbb_last(b) else ra_mi_prev(mii);
    mi(new_mi).debug_loc = mi(copy_mi).debug_loc;
    new_rc := cp.new_rc;
    if dst_idx != 0 {
        def_mo := ra_op(new_mi, 0);
        if ra_mo_subreg(def_mo) == dst_idx {
            dst_rc := mri_reg_class(dst_reg);
            common := ifx def_rc >= 0 then x86_rc_common_sub_class(cast(u32) def_rc, dst_rc) else -1;
            if common >= 0 {
                new_rc = common;
                if ra_nops(new_mi) for k: 0..ra_nops(new_mi)-1 {
                    o := ra_op(new_mi, k);
                    if ra_mo_is_reg(o) && ra_mo_reg(o) == dst_reg && ra_mo_subreg(o) == dst_idx ra_mo_set_subreg(o, 0);
                }
                dst_idx = 0;
                ra_mo_set_undef(def_mo, false);
            }
        }
    }
    // implicit operands of the copy (beyond its descriptor) move to the new instruction
    implicit_ops: [..] Mach_Operand; implicit_ops.allocator = temp;
    copy_desc_ops := mcid_num_operands(mi(copy_mi).opcode);
    k := copy_desc_ops;
    while k < ra_nops(copy_mi) {
        o := ra_op(copy_mi, k);
        if ra_mo_is_reg(o) { op := mfn.operands[o]; op.tied_to = 0; array_add(*implicit_ops, op); }
        k += 1;
    }
    ra_mi_erase(copy_mi);
    table_set(*c.erased, copy_mi, true);
    new_impl_defs: [..] struct { idx: u32; reg: Mreg; }; new_impl_defs.allocator = temp;
    k = mcid_num_operands(mi(new_mi).opcode);
    while k < ra_nops(new_mi) {
        o := ra_op(new_mi, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_is_physical(ra_mo_reg(o)) array_add(*new_impl_defs, .{k, ra_mo_reg(o)});
        k += 1;
    }
    if ra_is_virtual(dst_reg) {
        new_idx := ra_mo_subreg(ra_op(new_mi, 0));
        if def_rc >= 0 {
            if new_idx new_rc = trc_get_matching_super_reg_class(cast(u32) new_rc, cast(u32) def_rc, new_idx);
            else new_rc = x86_rc_common_sub_class(cast(u32) new_rc, cast(u32) def_rc);
        }
        mri_set_reg_class(dst_reg, cast(u32) new_rc);
        rc_update_reg_defs_uses(c, dst_reg, dst_reg, dst_idx);
        ra_mo_set_subreg(ra_op(new_mi, 0), new_idx);
        if new_idx == 0 ra_mo_set_undef(ra_op(new_mi, 0), false);
    } else if ra_mo_reg(ra_op(new_mi, 0)) != copy_dst_reg {
        ra_mo_set_dead(ra_op(new_mi, 0), true);
        has_def_matching_copy := false;
        for d: new_impl_defs {
            if d.reg != dst_reg continue;
            if dst_reg != copy_dst_reg ra_mo_set_dead(ra_op(new_mi, d.idx), true);
            else has_def_matching_copy = true;
        }
        if !has_def_matching_copy ra_add_reg(new_mi, copy_dst_reg, MO_DEF | MO_IMPLICIT);
        new_mi_idx := sl_get_instruction_index(new_mi);
        for unit: x86_reg_regunits(ra_mo_reg(ra_op(new_mi, 0))) {
            lr := lis_get_cached_reg_unit(unit);
            if lr lr_create_dead_def(lr, si_reg_slot(new_mi_idx));
        }
    }
    // setRegisterDefReadUndef(NewMI.getOperand(0).getReg())
    r0 := ra_mo_reg(ra_op(new_mi, 0));
    if ra_nops(new_mi) for k2: 0..ra_nops(new_mi)-1 {
        o := ra_op(new_mi, k2);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == r0 && ra_mo_subreg(o) ra_mo_set_undef(o, true);
    }
    for op: implicit_ops mi_add_operand(new_mi, op);
    new_mi_idx := sl_get_instruction_index(new_mi);
    for d: new_impl_defs {
        for unit: x86_reg_regunits(d.reg) {
            lr := lis_get_cached_reg_unit(unit);
            if lr lr_create_dead_def(lr, si_reg_slot(new_mi_idx));
        }
    }
    // debug uses of SrcReg are not moved (no DBG_VALUEs here)
    in_tbu := false;
    for c.to_be_updated if it == src_reg { in_tbu = true; break; }
    if in_tbu { lre_end(*edit); return true, false; }
    num_copy_uses := 0;
    for o: ra_vreg_use_nodbg_operands(src_reg) if ta_mi_is_copy_like(mfn.operands[o].parent) num_copy_uses += 1;
    if num_copy_uses < 100 {
        rc_shrink_to_uses(c, src_int, *c.dead_defs);
        if c.dead_defs.count rc_eliminate_dead_defs(c);
    } else {
        array_add(*c.to_be_updated, src_reg);
    }
    lre_end(*edit);
    return true, false;
}

rc_eliminate_undef_copy :: (c: *Reg_Coalescer, copy_mi: Mi) -> Mi {
    ok, src_reg, dst_reg, src_sub, dst_sub := rc_is_move_instr(copy_mi);
    if !ok return MI_NONE;
    idx := sl_get_instruction_index(copy_mi);
    src_li := lis_get_interval(src_reg);
    if lr_live_at(src_li, idx) return MI_NONE;
    dst_li := lis_get_interval(dst_reg);
    reg_index := si_reg_slot(idx);
    seg := lr_get_segment_containing(dst_li, reg_index);
    v := lr_get_vn_info_at(dst_li, seg.end);
    if (v != VNI_NONE && vni_is_phi_def(v)) || (v == VNI_NONE && !lr_live_at(dst_li, idx)) {
        i := cast(s64) ra_nops(copy_mi);
        while i != 0 {
            o := ra_op(copy_mi, cast(u32) i - 1);
            if ra_mo_is_reg(o) { if !ra_mo_is_def(o) ra_mi_remove_operand(copy_mi, cast(u32) i - 1); }
            else ra_mi_remove_operand(copy_mi, cast(u32) i - 1);
            i -= 1;
        }
        ra_mi_set_opcode(copy_mi, X86.IMPLICIT_DEF);
        return copy_mi;
    }
    prev_vni := lr_get_vn_info_at(dst_li, idx);
    if prev_vni != VNI_NONE {
        vn := lr_get_vn_info_at(dst_li, reg_index);
        lr_merge_value_number_into(dst_li, vn, prev_vni);
    } else lis_remove_vreg_def_at(dst_li, reg_index);
    for o: lis_reg_nodbg_operands(dst_reg) {
        if ra_mo_is_def(o) && !ra_mo_subreg(o) continue;
        use_idx := sl_get_instruction_index(mfn.operands[o].parent);
        if lr_live_at(dst_li, use_idx) continue;
        ra_mo_set_undef(o, true);
    }
    if ra_nops(copy_mi) for k: 0..ra_nops(copy_mi)-1 {
        o := ra_op(copy_mi, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == dst_reg ra_mo_set_undef(o, true);
    }
    lis_shrink_to_uses(dst_li);
    return copy_mi;
}

// updateRegDefsUses (no subranges)
rc_visit_stamp: [..] u32;   // by Mi
rc_visit_gen: u32;
rc_update_reg_defs_uses :: (c: *Reg_Coalescer, src_reg: Mreg, dst_reg: Mreg, sub_idx: u32) {
    dst_is_phys := ra_is_physical(dst_reg);
    dst_int: *Live_Interval = ifx dst_is_phys then null else lis_get_interval(dst_reg);
    if dst_int && dst_reg != src_reg {
        o := mri_reg_list_head(dst_reg);
        while o != MI_NONE {
            defer o = mfn.operands[o].reg_next;
            if (mfn.operands[o].flags & MO_DEBUG) || mi_is_debug_instr(mfn.operands[o].parent) continue;
            if ra_mo_is_undef(o) continue;
            sub := ra_mo_subreg(o);
            if sub == 0 && ra_mo_is_def(o) continue;
            use_idx := si_reg_slot(sl_get_instruction_index(mfn.operands[o].parent), true);
            if !ra_mo_is_def(o) && sub == 0 && !lr_live_at(dst_int, use_idx) ra_mo_set_undef(o, true);
        }
    }
    // Visited (SmallPtrSet of instructions, used when SrcReg == DstReg): a stamp per Mi, this call's = rc_visit_gen
    if src_reg == dst_reg {
        rc_visit_gen += 1;
        if rc_visit_gen == 0 { for *rc_visit_stamp it.* = 0; rc_visit_gen = 1; }
        if rc_visit_stamp.count < mfn.instrs.count {
            if !rc_visit_stamp.allocator.proc rc_visit_stamp.allocator = context.default_allocator;
            array_resize(*rc_visit_stamp, mfn.instrs.count);
        }
    }
    // reg_instr_iterator over SrcReg; operands are rewritten as we go, so take the instruction list first
    instrs := lis_reg_instructions(src_reg);
    for use_mi: instrs {
        if src_reg == dst_reg {
            if rc_visit_stamp[use_mi] == rc_visit_gen continue;
            rc_visit_stamp[use_mi] = rc_visit_gen;
        }
        // readsWritesVirtualRegister(SrcReg, &Ops): one scan collects the operands and the read / write flags
        ops: [..] u32; ops.allocator = temp;
        part_def, full_def, use := false, false, false;
        if ra_nops(use_mi) for k: 0..ra_nops(use_mi)-1 {
            o := ra_op(use_mi, k);
            if !ra_mo_is_reg(o) || ra_mo_reg(o) != src_reg continue;
            array_add(*ops, k);
            if !ra_mo_is_def(o) use |= !ra_mo_is_undef(o);
            else if ra_mo_subreg(o) && !ra_mo_is_undef(o) part_def = true;
            else full_def = true;
        }
        if !ops.count continue;   // already rewritten (several operands of one instruction)
        reads := use || (part_def && !full_def);
        if dst_int && !reads && sub_idx && !mi_is_debug_instr(use_mi) reads = lr_live_at(dst_int, sl_get_instruction_index(use_mi));
        for k: ops {
            o := ra_op(use_mi, k);
            if sub_idx && ra_mo_is_def(o) ra_mo_set_undef(o, !reads);
            if dst_is_phys mo_subst_phys_reg(o, dst_reg);
            else mo_subst_virt_reg(o, dst_reg, sub_idx);
        }
    }
}

rc_can_join_phys :: (cp: *Coalescer_Pair) -> bool {
    if !lis.reserved[cp.dst_reg] return false;
    return lr_contains_one_value(lis_get_interval(cp.src_reg));
}

// ---------------------------------------------------------------- JoinVals (main ranges only: SubRangeJoin = false,
// TrackSubRegLiveness = false on X86)
CR_KEEP :: 0; CR_ERASE :: 1; CR_MERGE :: 2; CR_REPLACE :: 3; CR_UNRESOLVED :: 4; CR_IMPOSSIBLE :: 5;

Jv_Val :: struct {
    resolution: u8 = CR_KEEP;
    write_lanes: u64;
    valid_lanes: u64;
    redef_vni: Vni = VNI_NONE;
    other_vni: Vni = VNI_NONE;
    erasable_implicit_def: bool;
    pruned: bool;
    pruned_computed: bool;
    identical: bool;
}

Join_Vals :: struct {
    lr: *Live_Range;
    reg: Mreg;
    sub_idx: u32;
    new_vn_info: *[..] Vni;
    cp: *Coalescer_Pair;
    assignments: [..] s32;
    vals: [..] Jv_Val;
}

jv_init :: (jv: *Join_Vals, lr: *Live_Range, reg: Mreg, sub_idx: u32, new_vn_info: *[..] Vni, cp: *Coalescer_Pair) {
    jv.lr = lr; jv.reg = reg; jv.sub_idx = sub_idx; jv.new_vn_info = new_vn_info; jv.cp = cp;
    jv.assignments.allocator = temp; jv.vals.allocator = temp;
    array_resize(*jv.assignments, lr_num_val_nums(lr));
    for *jv.assignments it.* = -1;
    array_resize(*jv.vals, lr_num_val_nums(lr));
}
jv_is_analyzed :: inline (v: *Jv_Val) -> bool { return v.write_lanes != 0; }

jv_compute_write_lanes :: (jv: *Join_Vals, def_mi: Mi) -> u64, bool {
    l: u64 = 0;
    redef := false;
    if ra_nops(def_mi) for k: 0..ra_nops(def_mi)-1 {
        o := ra_op(def_mi, k);
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) || ra_mo_reg(o) != jv.reg continue;
        l |= rc_lane_mask(x86_compose_sub_reg_indices(jv.sub_idx, ra_mo_subreg(o)));
        if ra_mo_reads_reg(o) redef = true;
    }
    return l, redef;
}

jv_follow_copy_chain :: (jv: *Join_Vals, vni_in: Vni) -> Vni, Mreg {
    v := vni_in;
    track := jv.reg;
    while !vni_is_phi_def(v) {
        def := vni_def(v);
        m := sl_get_instruction_from_index(def);
        if !ra_mi_is_full_copy(m) return v, track;
        src := ra_mo_reg(ra_op(m, 1));
        if !ra_is_virtual(src) return v, track;
        li := lis_get_interval(src);
        value_in := lq_value_in(lr_query(li, def));
        if value_in == VNI_NONE return VNI_NONE, src;
        v = value_in;
        track = src;
    }
    return v, track;
}

jv_values_identical :: (jv: *Join_Vals, v0: Vni, v1: Vni, other: *Join_Vals) -> bool {
    orig0, reg0 := jv_follow_copy_chain(jv, v0);
    if orig0 == v1 && reg0 == other.reg return true;
    orig1, reg1 := jv_follow_copy_chain(other, v1);
    if orig0 == VNI_NONE || orig1 == VNI_NONE return orig0 == orig1 && reg0 == reg1;
    return vni_def(orig0) == vni_def(orig1) && reg0 == reg1;
}

jv_analyze_value :: (jv: *Join_Vals, val_no: u32, other: *Join_Vals) -> u8 {
    v := *jv.vals[val_no];
    vn := jv.lr.valnos[val_no];
    if vni_is_unused(vn) { v.write_lanes = 0xFFFF_FFFF_FFFF_FFFF; return CR_KEEP; }
    def_mi := MI_NONE;
    if vni_is_phi_def(vn) {
        lanes := rc_lane_mask(jv.sub_idx);
        v.valid_lanes = lanes; v.write_lanes = lanes;
    } else {
        def_mi = sl_get_instruction_from_index(vni_def(vn));
        wl, redef := jv_compute_write_lanes(jv, def_mi);
        v.valid_lanes = wl; v.write_lanes = wl;
        if redef {
            v.redef_vni = lq_value_in(lr_query(jv.lr, vni_def(vn)));
            if v.redef_vni != VNI_NONE {
                jv_compute_assignment(jv, vni(v.redef_vni).id, other);
                v = *jv.vals[val_no];
                v.valid_lanes |= jv.vals[vni(v.redef_vni).id].valid_lanes;
            }
        }
        if mi(def_mi).opcode == X86.IMPLICIT_DEF v.erasable_implicit_def = true;
    }
    other_lrq := lr_query(other.lr, vni_def(vn));
    other_vni := lq_value_defined(other_lrq);
    if other_vni != VNI_NONE {
        if si_lt(vni_def(other_vni), vni_def(vn)) jv_compute_assignment(other, vni(other_vni).id, jv);
        else if si_lt(vni_def(vn), vni_def(other_vni)) && lq_value_in(other_lrq) != VNI_NONE {
            v = *jv.vals[val_no];
            v.other_vni = lq_value_in(other_lrq);
            return CR_IMPOSSIBLE;
        }
        v = *jv.vals[val_no];
        v.other_vni = other_vni;
        other_v := *other.vals[vni(other_vni).id];
        if !jv_is_analyzed(other_v) || other.assignments[vni(other_vni).id] == -1 return CR_KEEP;
        if vni_is_phi_def(vn) return CR_MERGE;
        if (v.valid_lanes & other_v.valid_lanes) != 0 return CR_IMPOSSIBLE;
        return CR_MERGE;
    }
    v.other_vni = lq_value_in(other_lrq);
    if v.other_vni == VNI_NONE return CR_KEEP;
    jv_compute_assignment(other, vni(v.other_vni).id, jv);
    v = *jv.vals[val_no];
    other_v := *other.vals[vni(v.other_vni).id];
    if other_v.erasable_implicit_def {
        other_imp_def := sl_get_instruction_from_index(vni_def(v.other_vni));
        other_mbb := ra_mi_parent(other_imp_def);
        if def_mi != MI_NONE && (ra_mi_parent(def_mi) != other_mbb || lis_is_live_in_to_mbb(jv.lr, other_mbb)) {
            other_v.erasable_implicit_def = false;
            other_v.valid_lanes = rc_lane_mask(ra_mo_subreg(ra_op(other_imp_def, 0)));
        } else if rc_mbb_has_eh_pad_successor(other_mbb) {
            other_v.erasable_implicit_def = false;
            other_v.valid_lanes = rc_lane_mask(ra_mo_subreg(ra_op(other_imp_def, 0)));
        } else {
            other_v.valid_lanes &= ~other_v.write_lanes;
        }
    }
    if vni_is_phi_def(vn) return CR_REPLACE;
    if mi(def_mi).opcode == X86.IMPLICIT_DEF return CR_ERASE;
    if cp_is_coalescable(jv.cp, def_mi) {
        v.valid_lanes &= ~v.write_lanes | other_v.valid_lanes;
        return CR_ERASE;
    }
    if lq_is_kill(other_lrq) && si_le(lq_end_point(other_lrq), vni_def(vn)) return CR_KEEP;
    if ra_mi_is_full_copy(def_mi) && !jv.cp.partial && jv_values_identical(jv, vn, v.other_vni, other) {
        v.identical = true;
        return CR_ERASE;
    }
    if (v.write_lanes & other_v.valid_lanes) == 0 return CR_REPLACE;
    if lq_is_kill(other_lrq) return CR_IMPOSSIBLE;
    if (rc_lane_mask(other.sub_idx) & ~v.write_lanes) == 0 return CR_IMPOSSIBLE;
    b := sl_get_mbb_from_index(vni_def(vn));
    if si_ge(lq_end_point(other_lrq), sl_get_mbb_end_idx(b)) return CR_IMPOSSIBLE;
    return CR_UNRESOLVED;
}

rc_mbb_has_eh_pad_successor :: (b: Mbb) -> bool {
    for s: ra_mbb_succs(b) if ra_mbb_is_eh_pad(s) return true;
    return false;
}

jv_compute_assignment :: (jv: *Join_Vals, val_no: u32, other: *Join_Vals) {
    if jv_is_analyzed(*jv.vals[val_no]) return;
    r := jv_analyze_value(jv, val_no, other);
    v := *jv.vals[val_no];
    v.resolution = r;
    if r == {
        case CR_ERASE; #through;
        case CR_MERGE;
            jv.assignments[val_no] = other.assignments[vni(v.other_vni).id];
        case CR_REPLACE; #through;
        case CR_UNRESOLVED;
            other.vals[vni(v.other_vni).id].pruned = true;
            jv.assignments[val_no] = cast(s32) jv.new_vn_info.count;
            array_add(jv.new_vn_info, jv.lr.valnos[val_no]);
        case;
            jv.assignments[val_no] = cast(s32) jv.new_vn_info.count;
            array_add(jv.new_vn_info, jv.lr.valnos[val_no]);
    }
}

jv_map_values :: (jv: *Join_Vals, other: *Join_Vals) -> bool {
    for i: 0..cast(s64) lr_num_val_nums(jv.lr)-1 {
        jv_compute_assignment(jv, cast(u32) i, other);
        if jv.vals[i].resolution == CR_IMPOSSIBLE return false;
    }
    return true;
}

Taint_Entry :: struct { idx: Slot_Index; lanes: u64; }

jv_taint_extent :: (jv: *Join_Vals, val_no: u32, tainted_in: u64, other: *Join_Vals, extent: *[..] Taint_Entry) -> bool {
    tainted := tainted_in;
    vn := jv.lr.valnos[val_no];
    b := sl_get_mbb_from_index(vni_def(vn));
    mbb_end := sl_get_mbb_end_idx(b);
    oi := lr_find(other.lr, vni_def(vn));
    while true {
        end := other.lr.segments[oi].end;
        if si_ge(end, mbb_end) return false;
        if si_is_dead(end) break;
        array_add(extent, .{end, tainted});
        oi += 1;
        if oi == other.lr.segments.count || si_ge(other.lr.segments[oi].start, mbb_end) break;
        ov := *other.vals[vni(other.lr.segments[oi].valno).id];
        tainted &= ~ov.write_lanes;
        if ov.redef_vni == VNI_NONE break;
        if tainted == 0 break;
    }
    return true;
}

jv_uses_lanes :: (jv: *Join_Vals, m: Mi, reg: Mreg, sub_idx: u32, lanes: u64) -> bool {
    if sl_is_debug_or_pseudo(m) return false;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || ra_mo_is_def(o) || ra_mo_reg(o) != reg continue;
        if !ra_mo_reads_reg(o) continue;
        s := x86_compose_sub_reg_indices(sub_idx, ra_mo_subreg(o));
        if (lanes & rc_lane_mask(s)) != 0 return true;
    }
    return false;
}

jv_resolve_conflicts :: (jv: *Join_Vals, other: *Join_Vals) -> bool {
    for i: 0..cast(s64) lr_num_val_nums(jv.lr)-1 {
        v := *jv.vals[i];
        if v.resolution != CR_UNRESOLVED continue;
        vn := jv.lr.valnos[i];
        other_v := *other.vals[vni(v.other_vni).id];
        tainted := v.write_lanes & other_v.valid_lanes;
        extent: [..] Taint_Entry; extent.allocator = temp;
        if !jv_taint_extent(jv, cast(u32) i, tainted, other, *extent) return false;
        b := sl_get_mbb_from_index(vni_def(vn));
        m := ra_mbb_first(b);
        if !vni_is_phi_def(vn) {
            m = sl_get_instruction_from_index(vni_def(vn));
            if !si_is_early_clobber(vni_def(vn)) m = ra_mi_next(m);
        }
        last_mi := sl_get_instruction_from_index(extent[0].idx);
        taint_num := 0;
        while true {
            if jv_uses_lanes(jv, m, other.reg, other.sub_idx, tainted) return false;
            if m == last_mi {
                taint_num += 1;
                if taint_num == extent.count break;
                last_mi = sl_get_instruction_from_index(extent[taint_num].idx);
                tainted = extent[taint_num].lanes;
            }
            m = ra_mi_next(m);
        }
        v.resolution = CR_REPLACE;
    }
    return true;
}

jv_is_pruned_value :: (jv: *Join_Vals, val_no: u32, other: *Join_Vals) -> bool {
    v := *jv.vals[val_no];
    if v.pruned || v.pruned_computed return v.pruned;
    if v.resolution != CR_ERASE && v.resolution != CR_MERGE return v.pruned;
    v.pruned_computed = true;
    p := jv_is_pruned_value(other, vni(v.other_vni).id, jv);
    jv.vals[val_no].pruned = p;
    return p;
}

jv_prune_values :: (jv: *Join_Vals, other: *Join_Vals, end_points: *[..] Slot_Index, change_instrs: bool) {
    for i: 0..cast(s64) lr_num_val_nums(jv.lr)-1 {
        def := vni_def(jv.lr.valnos[i]);
        r := jv.vals[i].resolution;
        if r == CR_REPLACE {
            lis_prune_value(other.lr, def, end_points);
            other_v := *other.vals[vni(jv.vals[i].other_vni).id];
            erase_imp_def := other_v.erasable_implicit_def && other_v.resolution == CR_KEEP;
            if !si_is_block(def) {
                if change_instrs {
                    dm := sl_get_instruction_from_index(def);
                    if ra_nops(dm) for k: 0..ra_nops(dm)-1 {
                        o := ra_op(dm, k);
                        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == jv.reg {
                            if ra_mo_subreg(o) != 0 && ra_mo_is_undef(o) && !erase_imp_def ra_mo_set_undef(o, false);
                            ra_mo_set_dead(o, false);
                        }
                    }
                }
                if !erase_imp_def array_add(end_points, def);
            }
        } else if r == CR_ERASE || r == CR_MERGE {
            if jv_is_pruned_value(jv, cast(u32) i, other) {
                other_v := *other.vals[vni(jv.vals[i].other_vni).id];
                erase_imp_def := other_v.erasable_implicit_def && other_v.resolution == CR_KEEP;
                lis_prune_value(jv.lr, def, ifx erase_imp_def then null else end_points);
            }
        }
    }
}

jv_erase_instrs :: (jv: *Join_Vals, c: *Reg_Coalescer, shrink_regs: *[..] Mreg) {
    // LR.getValNumInfo(i) for i below the count taken at the start: removeValNo may pop trailing values, LLVM still
    // reads the (stale) pointers, so iterate over a snapshot
    vns: [..] Vni; vns.allocator = temp;
    for jv.lr.valnos array_add(*vns, it);
    for i: 0..vns.count-1 {
        vn := vns[i];
        def := vni_def(vn);
        r := jv.vals[i].resolution;
        if r == CR_KEEP {
            if !jv.vals[i].erasable_implicit_def || !jv.vals[i].pruned continue;
            lr_remove_val_no(jv.lr, vn);
            vni_mark_unused(vn);
        } else if r != CR_ERASE continue;
        m := sl_get_instruction_from_index(def);
        if mi(m).opcode == X86.COPY {
            reg := ra_mo_reg(ra_op(m, 1));
            if ra_is_virtual(reg) && reg != jv.cp.src_reg && reg != jv.cp.dst_reg array_add(shrink_regs, reg);
        }
        table_set(*c.erased, m, true);
        sl_remove_machine_instr_from_maps(m);
        ra_mi_erase(m);
    }
}

// ---------------------------------------------------------------- joinVirtRegs / joinReservedPhysReg / joinCopy
rc_is_high_cost_live_interval :: (c: *Reg_Coalescer, li: *Live_Interval) -> bool {
    if li.valnos.count < 100 return false;
    p := table_find_pointer(*c.large_li_visits, li.reg);
    if !p { table_add(*c.large_li_visits, li.reg, 0); p = table_find_pointer(*c.large_li_visits, li.reg); }
    if p.* < 256 { p.* += 1; return false; }
    return true;
}

rc_join_virt_regs :: (c: *Reg_Coalescer, cp: *Coalescer_Pair) -> bool {
    new_vn_info: [..] Vni; new_vn_info.allocator = temp;
    rhs := lis_get_interval(cp.src_reg);
    lhs := lis_get_interval(cp.dst_reg);
    rhs_vals, lhs_vals: Join_Vals;
    jv_init(*rhs_vals, rhs, cp.src_reg, cp.src_idx, *new_vn_info, cp);
    jv_init(*lhs_vals, lhs, cp.dst_reg, cp.dst_idx, *new_vn_info, cp);
    if rc_is_high_cost_live_interval(c, lhs) || rc_is_high_cost_live_interval(c, rhs) return false;
    if !jv_map_values(*lhs_vals, *rhs_vals) || !jv_map_values(*rhs_vals, *lhs_vals) return false;
    if !jv_resolve_conflicts(*lhs_vals, *rhs_vals) || !jv_resolve_conflicts(*rhs_vals, *lhs_vals) return false;
    end_points: [..] Slot_Index; end_points.allocator = temp;
    jv_prune_values(*lhs_vals, *rhs_vals, *end_points, true);
    jv_prune_values(*rhs_vals, *lhs_vals, *end_points, true);
    shrink_regs: [..] Mreg; shrink_regs.allocator = temp;
    jv_erase_instrs(*lhs_vals, c, *shrink_regs);
    jv_erase_instrs(*rhs_vals, c, *shrink_regs);
    while shrink_regs.count rc_shrink_to_uses(c, lis_get_interval(pop(*shrink_regs)));
    lr_join(lhs, rhs, lhs_vals.assignments, rhs_vals.assignments, *new_vn_info);
    mri_clear_kill_flags(lhs.reg);
    mri_clear_kill_flags(rhs.reg);
    if end_points.count lis_extend_to_indices(lhs, end_points);
    return true;
}

rc_join_reserved_phys_reg :: (c: *Reg_Coalescer, cp: *Coalescer_Pair) -> bool {
    dst_reg := cp.dst_reg;
    src_reg := cp.src_reg;
    rhs := lis_get_interval(src_reg);
    if !mri_is_constant_phys_reg(dst_reg) {
        for unit: x86_reg_regunits(dst_reg) {
            for root: lis_reg_unit_roots(unit) if !lis.reserved[root] return false;
            if lr_overlaps(rhs, lis_get_reg_unit(unit)) return false;
        }
        usable: [..] u32; usable.allocator = temp;
        if lis_check_reg_mask_interference(rhs, *usable) && !lis_usable_reg(usable, dst_reg) return false;
    }
    copy_mi: Mi;
    if cp.flipped {
        copy_mi = mri_vreg_def(src_reg);
        rc_delete_instr(c, copy_mi);
    } else {
        if !mri_has_one_non_dbg_use_rc(src_reg) return false;
        if lis_interval_is_in_one_mbb(rhs) == MBB_NONE return false;
        dest_mi := mri_vreg_def(src_reg);
        copy_mi = ra_vreg_use_nodbg_instrs(src_reg)[0];
        copy_reg_idx := si_reg_slot(sl_get_instruction_index(copy_mi));
        dest_reg_idx := si_reg_slot(sl_get_instruction_index(dest_mi));
        if !mri_is_constant_phys_reg(dst_reg) {
            si := sl_get_next_non_null_index(dest_reg_idx);
            while si != copy_reg_idx {
                m := sl_get_instruction_from_index(si);
                if mi_reads_phys_register(m, dst_reg) return false;
                si = sl_get_next_non_null_index(si);
            }
        }
        lis_remove_phys_reg_def_at(dst_reg, copy_reg_idx);
        rc_delete_instr(c, copy_mi);
        for unit: x86_reg_regunits(dst_reg) lr_create_dead_def(lis_get_reg_unit(unit), dest_reg_idx);
    }
    mri_clear_kill_flags(cp.src_reg);
    return true;
}

rc_join_intervals :: (c: *Reg_Coalescer, cp: *Coalescer_Pair) -> bool {
    if cp_is_phys(cp) return rc_join_reserved_phys_reg(c, cp);
    return rc_join_virt_regs(c, cp);
}

// joinCopy; returns success, again
rc_join_copy :: (c: *Reg_Coalescer, copy_mi: Mi, current_erased: *[..] Mi) -> bool, bool {
    cp: Coalescer_Pair;
    if !cp_set_registers(*cp, copy_mi) return false, false;
    if cp.new_rc >= 0 {
        if rc_num_allocatable_regs(cast(u32) cp.new_rc) == 0 return false, false;
        // TRI->shouldCoalesce: true on X86
    }
    if !cp_is_phys(*cp) && lis_all_defs_are_dead(copy_mi) {
        array_add(*c.dead_defs, copy_mi);
        rc_eliminate_dead_defs(c);
        return true, false;
    }
    if !cp_is_phys(*cp) {
        undef_mi := rc_eliminate_undef_copy(c, copy_mi);
        if undef_mi != MI_NONE {
            if mi(undef_mi).opcode == X86.IMPLICIT_DEF return false, false;
            rc_delete_instr(c, copy_mi);
            return false, false;
        }
    }
    if cp.src_reg == cp.dst_reg {
        li := lis_get_interval(cp.src_reg);
        copy_idx := sl_get_instruction_index(copy_mi);
        q := lr_query(li, copy_idx);
        def_vni := lq_value_defined(q);
        if def_vni != VNI_NONE {
            read_vni := lq_value_in(q);
            lr_merge_value_number_into(li, def_vni, read_vni);
        }
        rc_delete_instr(c, copy_mi);
        return true, false;
    }
    if cp_is_phys(*cp) {
        if !rc_can_join_phys(*cp) {
            ok, is_def_copy := rc_rematerialize_def(c, *cp, copy_mi);
            if ok return true, false;
            return false, is_def_copy;
        }
    } else {
        if !cp.partial && lr_size(lis_get_interval(cp.src_reg)) > lr_size(lis_get_interval(cp.dst_reg)) cp_flip(*cp);
    }
    c.shrink_main_range = false;
    if !rc_join_intervals(c, *cp) {
        ok, is_def_copy := rc_rematerialize_def(c, *cp, copy_mi);
        if ok return true, false;
        if !cp.partial && !cp_is_phys(*cp) {
            changed := rc_adjust_copies_back_from(c, *cp, copy_mi);
            shrink := false;
            if !changed changed, shrink = rc_remove_copy_by_commuting_def(c, *cp, copy_mi);
            if changed {
                rc_delete_instr(c, copy_mi);
                if shrink {
                    dst := ifx cp.flipped then cp.src_reg else cp.dst_reg;
                    rc_shrink_to_uses(c, lis_get_interval(dst));
                }
                return true, false;
            }
        }
        if !cp.partial && !cp_is_phys(*cp) {
            if rc_remove_partial_redundancy(c, *cp, copy_mi) return true, false;
        }
        return false, true;
    }
    if cp.cross_class mri_set_reg_class(cp.dst_reg, cast(u32) cp.new_rc);
    if !cp_is_phys(*cp) && rc_is_proper_sub_class(cast(u32) cp.new_rc) array_add(*c.inflate_regs, cp.dst_reg);
    if table_remove(*c.erased, copy_mi) array_add(current_erased, copy_mi);
    if cp.dst_idx rc_update_reg_defs_uses(c, cp.dst_reg, cp.dst_reg, cp.dst_idx);
    rc_update_reg_defs_uses(c, cp.src_reg, cp.dst_reg, cp.src_idx);
    for c.to_be_updated if it == cp.src_reg { c.shrink_main_range = true; break; }
    if c.shrink_main_range rc_shrink_to_uses(c, lis_get_interval(cp.dst_reg));
    lis_remove_interval(cp.src_reg);
    return true, false;
}

// X86RegisterInfo::getLargestLegalSuperClass (no AVX-512 / VLX / APX)
x86_largest_legal_super_class :: (rc: u32) -> u32 {
    if rc == X86.GR8_NOREXRegClassID return rc;
    if rc == X86.GR8_NOREX2RegClassID || rc == X86.GR16_NOREX2RegClassID || rc == X86.GR32_NOREX2RegClassID ||
       rc == X86.GR64_NOREX2RegClassID || rc == X86.GR32_NOREX2_NOSPRegClassID || rc == X86.GR64_NOREX2_NOSPRegClassID ||
       rc == X86.GR64_with_sub_16bit_in_GR16_NOREX2RegClassID return rc;
    size := x86_rc_reg_size_bits(rc);
    supers := x86_rc_super_classes(rc);
    i := 0;
    sup := rc;
    while true {
        if sup == {
            case X86.FR32RegClassID; #through; case X86.FR64RegClassID; #through;
            case X86.VR128RegClassID; #through; case X86.VR256RegClassID; #through;
            case X86.GR8RegClassID; #through; case X86.GR16RegClassID; #through; case X86.GR32RegClassID; #through;
            case X86.GR64RegClassID; #through; case X86.GR8_NOREX2RegClassID; #through; case X86.GR16_NOREX2RegClassID; #through;
            case X86.GR32_NOREX2RegClassID; #through; case X86.GR64_NOREX2RegClassID; #through; case X86.RFP32RegClassID; #through;
            case X86.RFP64RegClassID; #through; case X86.RFP80RegClassID; #through; case X86.VR512_0_15RegClassID; #through;
            case X86.VR512RegClassID;
                if x86_rc_reg_size_bits(sup) == size return sup;
        }
        if i < supers.count { sup = supers[i]; i += 1; }
        else break;
    }
    return rc;
}

// RegisterClassInfo::isProperSubClass
rc_is_proper_sub_class :: (rc: u32) -> bool {
    sup := x86_largest_legal_super_class(rc);
    return sup != rc && rc_num_allocatable_regs(sup) > rc_num_allocatable_regs(rc);
}

// MachineInstr::getRegClassConstraint (explicit operands only; inline asm constraints are not modelled: none)
mi_reg_class_constraint :: (m: Mi, op_idx: u32) -> s32 {
    opc := mi(m).opcode;
    if opc == X86.INLINEASM || opc == X86.INLINEASM_BR return -2;   // unknown: do not inflate
    if op_idx >= mcid_num_operands(opc) return -1;
    return mcid_op_reg_class(opc, op_idx, 0);
}

// MachineRegisterInfo::recomputeRegClass
mri_recompute_reg_class :: (reg: Mreg) -> bool {
    old_rc := mri_reg_class(reg);
    new_rc := cast(s32) x86_largest_legal_super_class(old_rc);
    if new_rc == cast(s32) old_rc return false;
    for o: lis_reg_nodbg_operands(reg) {
        m := mfn.operands[o].parent;
        op_idx := cast(u32) mo_index_in_parent(o);
        op_rc := mi_reg_class_constraint(m, op_idx);
        if op_rc == -2 return false;
        sub := ra_mo_subreg(o);
        if sub {
            if op_rc >= 0 new_rc = trc_get_matching_super_reg_class(cast(u32) new_rc, cast(u32) op_rc, sub);
            else new_rc = x86_rc_sub_class_with_sub_reg(cast(u32) new_rc, sub);
        } else if op_rc >= 0 new_rc = x86_rc_common_sub_class(cast(u32) new_rc, cast(u32) op_rc);
        if new_rc < 0 || new_rc == cast(s32) old_rc return false;
    }
    mri_set_reg_class(reg, cast(u32) new_rc);
    return true;
}

// ---------------------------------------------------------------- the driver
rc_is_local_copy :: (m: Mi) -> bool {
    if mi(m).opcode != X86.COPY return false;
    if ra_mo_is_undef(ra_op(m, 1)) return false;
    src := ra_mo_reg(ra_op(m, 1));
    dst := ra_mo_reg(ra_op(m, 0));
    if ra_is_physical(src) || ra_is_physical(dst) return false;
    return lis_interval_is_in_one_mbb(lis_get_interval(src)) != MBB_NONE || lis_interval_is_in_one_mbb(lis_get_interval(dst)) != MBB_NONE;
}

rc_late_live_interval_update :: (c: *Reg_Coalescer) {
    for reg: c.to_be_updated {
        if !lis_has_interval(reg) continue;
        rc_shrink_to_uses(c, lis_get_interval(reg), *c.dead_defs);
        if c.dead_defs.count rc_eliminate_dead_defs(c);
    }
    c.to_be_updated.count = 0;
}

rc_copy_coalesce_work_list :: (c: *Reg_Coalescer, list: [] Mi) -> bool {
    progress := false;
    current_erased: [..] Mi;
    defer array_free(current_erased);
    cur_set: Table(Mi, bool);   // SmallPtrSet view of current_erased
    defer deinit(*cur_set);
    in_current :: (s: *[..] Mi, m: Mi) -> bool #expand {
        while `synced < s.count { table_set(*`cur_set, s.*[`synced], true); `synced += 1; }
        return table_find_pointer(*`cur_set, m) != null;
    }
    synced := 0;
    for *mp: list {
        m := mp.*;
        if m == MI_NONE continue;
        if rc_erased(c, m) || in_current(*current_erased, m) { mp.* = MI_NONE; continue; }
        mark := ptemp_get_mark();
        hw0 := ptemp_state.bytes;
        success, again := rc_join_copy(c, m, *current_erased);
        if ra_l5_debug && ptemp_state.bytes > hw0 + 50_000_000 print("JOIN % used % MB\n", m, (ptemp_state.bytes - hw0) / 1000000);
        ptemp_set_mark(mark);
        progress |= success;
        if success || !again mp.* = MI_NONE;
    }
    if current_erased.count {
        for *mp: list if mp.* != MI_NONE && in_current(*current_erased, mp.*) mp.* = MI_NONE;
        for *mp: c.work_list if mp.* != MI_NONE && in_current(*current_erased, mp.*) mp.* = MI_NONE;
    }
    return progress;
}

rc_is_terminal_reg :: (dst: Mreg, copy: Mi) -> bool {
    o := mri_reg_list_head(dst);
    while o != MI_NONE {
        op := *mfn.operands[o];
        o = op.reg_next;
        if op.flags & MO_DEBUG continue;
        m := op.parent;
        if m != copy && ta_mi_is_copy_like(m) return false;
    }
    return true;
}

rc_apply_terminal_rule :: (c: *Reg_Coalescer, copy: Mi) -> bool {
    ok, src, dst, ss, ds := rc_is_move_instr(copy);
    if !ok return false;
    if ra_is_physical(dst) || ra_is_physical(src) || !rc_is_terminal_reg(dst, copy) return false;
    orig_bb := ra_mi_parent(copy);
    dst_li := lis_get_interval(dst);
    seen: [..] Mi; seen.allocator = temp;
    for o: lis_reg_nodbg_operands(src) {
        m := mfn.operands[o].parent;
        // reg_nodbg_instructions visits an instruction once per operand
        if m == copy || !ta_mi_is_copy_like(m) || ra_mi_parent(m) != orig_bb continue;
        ok2, other_src, other_reg, oss, ods := rc_is_move_instr(m);
        if !ok2 return false;
        if other_reg == src other_reg = other_src;
        if ra_is_physical(other_reg) || rc_is_terminal_reg(other_reg, m) continue;
        if lr_overlaps(lis_get_interval(other_reg), dst_li) return true;
    }
    return false;
}

rc_copy_coalesce_in_mbb :: (c: *Reg_Coalescer, b: Mbb) {
    prev_size := c.work_list.count;
    if c.join_global_copies {
        local_terms: [..] Mi; local_terms.allocator = temp;
        global_terms: [..] Mi; global_terms.allocator = temp;
        m := ra_mbb_first(b);
        while m != MI_NONE {
            defer m = ra_mi_next(m);
            if !ta_mi_is_copy_like(m) continue;
            mark := ptemp_get_mark();
            apply := rc_apply_terminal_rule(c, m);
            ptemp_set_mark(mark);
            if rc_is_local_copy(m) {
                if apply array_add(*local_terms, m); else array_add(*c.local_work_list, m);
            } else {
                if apply array_add(*global_terms, m); else array_add(*c.work_list, m);
            }
        }
        for local_terms array_add(*c.local_work_list, it);
        for global_terms array_add(*c.work_list, it);
    } else {
        terms: [..] Mi; terms.allocator = temp;
        m := ra_mbb_first(b);
        while m != MI_NONE {
            if ta_mi_is_copy_like(m) { if rc_apply_terminal_rule(c, m) array_add(*terms, m); else array_add(*c.work_list, m); }
            m = ra_mi_next(m);
        }
        for terms array_add(*c.work_list, it);
    }
    cur: [] Mi;
    cur.data = c.work_list.data + prev_size;
    cur.count = c.work_list.count - prev_size;
    if rc_copy_coalesce_work_list(c, cur) {
        j := prev_size;
        for i: prev_size..c.work_list.count-1 if c.work_list[i] != MI_NONE { c.work_list[j] = c.work_list[i]; j += 1; }
        c.work_list.count = j;
    }
}

rc_coalesce_locals :: (c: *Reg_Coalescer) {
    rc_copy_coalesce_work_list(c, c.local_work_list);
    for c.local_work_list if it != MI_NONE array_add(*c.work_list, it);
    c.local_work_list.count = 0;
}

Rc_Mbb_Priority :: struct { b: Mbb; depth: u32; is_split: bool; }

rc_join_all_intervals :: (c: *Reg_Coalescer) {
    mbbs: [..] Rc_Mbb_Priority; mbbs.allocator = temp;
    for b: mf_blocks() array_add(*mbbs, .{b, c.loop_depth[mbb(b).number], c.join_split_edges && rc_is_split_edge(b)});
    // array_pod_sort with compareMBBPriority (a total order: ties broken by block number)
    quick_sort(mbbs, (l: Rc_Mbb_Priority, r: Rc_Mbb_Priority) -> s64 {
        if l.depth != r.depth return ifx l.depth > r.depth then -1 else 1;
        if l.is_split != r.is_split return ifx l.is_split then -1 else 1;
        cl := ra_mbb_pred_count(l.b) + ra_mbb_succ_count(l.b);
        cr := ra_mbb_pred_count(r.b) + ra_mbb_succ_count(r.b);
        if cl != cr return ifx cl > cr then -1 else 1;
        if mbb(l.b).number == mbb(r.b).number return 0;
        return ifx mbb(l.b).number < mbb(r.b).number then -1 else 1;
    });
    curr_depth: u32 = 0xFFFF_FFFF;
    for p: mbbs {
        if c.join_global_copies && p.depth < curr_depth {
            rc_coalesce_locals(c);
            curr_depth = p.depth;
        }
        rc_copy_coalesce_in_mbb(c, p.b);
    }
    rc_late_live_interval_update(c);
    rc_coalesce_locals(c);
    while rc_copy_coalesce_work_list(c, c.work_list) {}
    rc_late_live_interval_update(c);
}

rc_is_split_edge :: (b: Mbb) -> bool {
    if ra_mbb_pred_count(b) != 1 || ra_mbb_succ_count(b) != 1 return false;
    m := ra_mbb_first(b);
    while m != MI_NONE {
        opc := mi(m).opcode;
        if !ta_mi_is_copy_like(m) && opc != X86.JMP_1 return false;
        m = ra_mi_next(m);
    }
    return true;
}

// RegisterCoalescer::run; LiveIntervals must be computed (lis_analyze)
ra_register_coalescer_run :: () {
    if mfn_exposes_returns_twice() return;
    c: Reg_Coalescer;
    // heap-allocated: every joinCopy releases the temporary storage it used (see rc_copy_coalesce_work_list)
    defer { array_free(c.work_list); array_free(c.local_work_list); array_free(c.dead_defs); array_free(c.inflate_regs);
            array_free(c.to_be_updated); array_free(c.loop_depth); }
    c.join_global_copies = true;    // X86Subtarget::enableMachineScheduler
    c.join_split_edges = false;     // -join-splitedges default
    // MachineLoopInfo (mc_loops.jai)
    mdt_compute();
    mloop_compute();
    array_resize(*c.loop_depth, lis.block_by_number.count);
    for b: mf_blocks() c.loop_depth[mbb(b).number] = mloop_depth(b);
    rc_join_all_intervals(*c);
    // InflateRegs: sorted and unique, then recomputeRegClass
    quick_sort(c.inflate_regs, (a: Mreg, b: Mreg) -> s64 { return cast(s64) a - cast(s64) b; });
    prev: Mreg = 0;
    for reg: c.inflate_regs {
        if reg == prev continue;
        prev = reg;
        if lis_reg_nodbg_empty(reg) continue;
        mri_recompute_reg_class(reg);
    }
    deinit(*c.erased);
    deinit(*c.large_li_visits);
}

// MachineFunction::exposesReturnsTwice: a call to a returns_twice function (setjmp)
mfn_exposes_returns_twice :: () -> bool {
    if mfn.exposes_returns_twice return true;
    if mfn.ir_func == NONE return false;
    return tre_calls_function_that_returns_twice(mfn.ir_func);
}
