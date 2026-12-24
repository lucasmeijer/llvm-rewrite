// InlineSpiller: port of llvm/lib/CodeGen/InlineSpiller.cpp (spill(), snippets, rematerialization, sibling-copy
// spill hoisting inside a block, redundant spill elimination, stack access coalescing) and of LiveStacks
// (llvm/lib/CodeGen/LiveStacks.cpp).
// Memory operand folding: ra_fold_memory.jai (TargetInstrInfo::foldMemoryOperand + X86 foldMemoryOperandImpl);
// folding a rematerialized load (LoadMI form) is not ported. HoistSpillHelper::hoistAllSpills (cross-block spill hoisting) is in hoist_all_spills below.

// ---------------------------------------------------------------- LiveStacks

Live_Stacks :: struct {
    slots: [..] s32;                 // stack slots with an interval, in creation order
    intervals: [..] *Live_Interval;  // parallel to slots
    classes: [..] u32;               // S2RCMap
}
lss: Live_Stacks;

lss_init :: () {
    for lss.intervals { array_free(it.segments); array_free(it.valnos); free(it); }
    lss.slots.count = 0; lss.intervals.count = 0; lss.classes.count = 0;
}

lss_find :: (slot: s32) -> s64 { for lss.slots if it == slot return it_index; return -1; }

// getOrCreateInterval: a new interval's register is the stack-slot register (2^30 + slot); classes of a shared
// slot are joined with getCommonSubClass
lss_get_or_create_interval :: (slot: s32, rc: u32) -> *Live_Interval {
    k := lss_find(slot);
    if k >= 0 {
        c := x86_rc_common_sub_class(lss.classes[k], rc);
        if c >= 0 lss.classes[k] = cast(u32) c;
        return lss.intervals[k];
    }
    li := New(Live_Interval);
    li.reg = cast(Mreg) (0x4000_0000 + slot);
    li.weight = 0;
    array_add(*lss.slots, slot);
    array_add(*lss.intervals, li);
    array_add(*lss.classes, rc);
    return li;
}
lss_get_interval :: (slot: s32) -> *Live_Interval { return lss.intervals[lss_find(slot)]; }

// ---------------------------------------------------------------- the spiller

Inline_Spiller :: struct {
    edit: *Live_Range_Edit;
    order: *Allocation_Order;
    stack_slot: s32;
    original: Mreg;
    stack_int: *Live_Interval;
    regs_to_spill: [..] Mreg;
    regs_replaced: [..] Mreg;
    snippet_copies: [..] Mi;          // SmallPtrSet
    used_values: [..] Vni;            // SmallPtrSet
    dead_defs: [..] Mi;
    // HoistSpillHelper
    hsp: Hoist_Spill_Helper;
}
isp: Inline_Spiller;

inline_spiller_init :: () {
    isp.regs_to_spill.count = 0;
    isp.regs_replaced.count = 0;
    isp.snippet_copies.count = 0;
    isp.used_values.count = 0;
    isp.dead_defs.count = 0;
    hsp_init(*isp.hsp);
}

isp_is_reg_to_spill :: (r: Mreg) -> bool { return contains_reg(isp.regs_to_spill, r); }
isp_is_snippet_copy :: (m: Mi) -> bool { for isp.snippet_copies if it == m return true; return false; }
isp_add_snippet_copy :: (m: Mi) { if !isp_is_snippet_copy(m) array_add(*isp.snippet_copies, m); }

// isCopyOf (TII.isCopyInstr: COPY, and X86's register MOVs are not reported before RA... LLVM's
// X86InstrInfo::isCopyInstrImpl reports MOV32rr & co. as copies too)
isp_is_copy_instr :: (m: Mi) -> bool { return tii_is_copy_instr(m); }

isp_is_copy_of :: (m: Mi, reg: Mreg) -> Mreg {
    if !isp_is_copy_instr(m) return 0;
    dst := mi_op(m, 0); src := mi_op(m, 1);
    if dst.sub_reg != src.sub_reg return 0;
    if dst.reg == reg return src.reg;
    if src.reg == reg return dst.reg;
    return 0;
}

isp_is_sibling :: (r: Mreg) -> bool { return mreg_is_virtual(r) && vrm_get_original(r) == isp.original; }

// reg_bundles(Reg): the instructions using/defining Reg, each once, in use-list order
reg_instrs_stamp: [..] u32;
reg_instrs_gen: u32;
reg_instrs :: (r: Mreg, include_debug := true) -> [..] Mi {
    out: [..] Mi; out.allocator = temp;
    if reg_instrs_stamp.count < mfn.instrs.count {
        old := reg_instrs_stamp.count;
        array_resize(*reg_instrs_stamp, mfn.instrs.count + 64);
        for i: old..reg_instrs_stamp.count-1 reg_instrs_stamp[i] = 0;
    }
    reg_instrs_gen += 1;
    if reg_instrs_gen == 0 { for * reg_instrs_stamp it.* = 0; reg_instrs_gen = 1; }
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := mfn.operands[o];
        if include_debug || !(op.flags & MO_DEBUG) {
            p := op.parent;
            if p >= cast(Mi) reg_instrs_stamp.count {
                old := reg_instrs_stamp.count;
                array_resize(*reg_instrs_stamp, mfn.instrs.count + 64);
                for i: old..reg_instrs_stamp.count-1 reg_instrs_stamp[i] = 0;
            }
            if reg_instrs_stamp[p] != reg_instrs_gen { reg_instrs_stamp[p] = reg_instrs_gen; array_add(*out, p); }
        }
        o = op.reg_next;
    }
    return out;
}

isp_is_snippet :: (snip: *Live_Interval) -> bool {
    reg := isp.edit.parent;
    if lis_interval_is_in_one_mbb(snip) == MI_NONE return false;
    if snip.valnos.count > 2 return false;
    use_mi: Mi = MI_NONE;
    for m: reg_instrs(snip.reg, false) {
        if isp_is_copy_of(m, reg) continue;
        fi: s32;
        if snip.reg == tii_is_load_from_stack_slot(m, *fi) && fi == isp.stack_slot continue;
        if snip.reg == tii_is_store_to_stack_slot(m, *fi) && fi == isp.stack_slot continue;
        if use_mi != MI_NONE && m != use_mi return false;
        use_mi = m;
    }
    return true;
}

isp_collect_regs_to_spill :: () {
    reg := isp.edit.parent;
    isp.regs_to_spill.count = 0;
    array_add(*isp.regs_to_spill, reg);
    isp.snippet_copies.count = 0;
    isp.regs_replaced.count = 0;
    if isp.original == reg return;
    for m: reg_instrs(reg) {
        snip_reg := isp_is_copy_of(m, reg);
        if !isp_is_sibling(snip_reg) continue;
        snip := lis_get_interval(snip_reg);
        if !isp_is_snippet(snip) continue;
        isp_add_snippet_copy(m);
        if isp_is_reg_to_spill(snip_reg) continue;
        array_add(*isp.regs_to_spill, snip_reg);
    }
}

// hoistSpillInsideBB
isp_hoist_spill_inside_bb :: (spill_li: *Live_Interval, copy_mi: Mi) -> bool {
    idx := sl_get_instruction_index(copy_mi);
    src_reg := mi_op(copy_mi, 1).reg;
    src_li := lis_get_interval(src_reg);
    src_vni := lr_get_vn_info_at(src_li, idx);
    src_q := lr_query(src_li, idx);
    def_mbb := sl_get_mbb_from_index(vni(src_vni).def);
    if def_mbb != mfn.instrs[copy_mi].parent || !lq_is_kill(src_q) return false;

    orig_li := lis_get_interval(isp.original);
    orig_vni := lr_get_vn_info_at(orig_li, idx);
    lr_merge_value_in_as_value(isp.stack_int, orig_li, orig_vni, isp.stack_int.valnos[0]);

    isp_eliminate_redundant_spills(src_li, src_vni);

    mbb := sl_get_mbb_from_index(vni(src_vni).def);
    before: Mi;
    if vni_is_phi_def(src_vni) before = mbb_skip_phis_labels_and_debug(mbb, mfn.blocks[mbb].first);
    else before = mfn.instrs[sl_get_instruction_from_index(vni(src_vni).def)].next;
    st := x86_store_reg_to_stack_slot(mbb, before, src_reg, false, isp.stack_slot, mri_reg_class(src_reg));
    sl_insert_machine_instr_in_maps(st);
    if vni_is_phi_def(src_vni) {
        store_use_idx := si_reg_slot(sl_get_instruction_index(st), true);
        lr_extend_in_block(src_li, sl_get_mbb_start_idx(mbb), store_use_idx);
    }
    hsp_add_to_mergeable_spills(*isp.hsp, st, isp.stack_slot, isp.original);
    return true;
}

mbb_skip_phis_labels_and_debug :: (b: Mbb, from: Mi) -> Mi {
    i := from;
    while i != MI_NONE {
        opc := mfn.instrs[i].opcode;
        if !(opc == X86.PHI || ra_mi_is_label(i) || mi_is_debug_instr(i)) break;
        i = mfn.instrs[i].next;
    }
    return i;
}

Li_Vni :: struct { li: *Live_Interval; v: Vni; }

isp_eliminate_redundant_spills :: (sli_: *Live_Interval, v: Vni) {
    work: [..] Li_Vni; work.allocator = temp;
    array_add(*work, .{sli_, v});
    while work.count {
        w := pop(*work);
        li := w.li;
        reg := li.reg;
        if isp_is_reg_to_spill(reg) continue;
        lr_merge_value_in_as_value(isp.stack_int, li, w.v, isp.stack_int.valnos[0]);
        // use_nodbg_bundles(Reg): the iterator skips the following operands of the same instruction (bundle), as
        // LLVM's defusechain_instr_iterator does; an instruction whose uses are not adjacent in the list comes again
        // (then it is a KILL already, or a copy whose sibling value is merged again: no change)
        users: [..] Mi; users.allocator = temp;
        o := mri_reg_list_head(reg);
        last := MI_NONE;
        while o != MI_NONE {
            op := *mfn.operands[o];
            if !(op.flags & MO_DEF) && !(op.flags & MO_DEBUG) && op.parent != last {
                array_add(*users, op.parent);
                last = op.parent;
            }
            o = op.reg_next;
        }
        for m: users {
            if !mi_may_store(m) && !isp_is_copy_instr(m) continue;
            idx := sl_get_instruction_index(m);
            if lr_get_vn_info_at(li, idx) != w.v continue;
            dst := isp_is_copy_of(m, reg);
            if dst {
                if isp_is_sibling(dst) {
                    dst_li := lis_get_interval(dst);
                    dst_vni := lr_get_vn_info_at(dst_li, si_reg_slot(idx));
                    array_add(*work, .{dst_li, dst_vni});
                }
                continue;
            }
            fi: s32;
            if reg == tii_is_store_to_stack_slot(m, *fi) && fi == isp.stack_slot {
                mfn.instrs[m].opcode = X86.KILL;
                array_add(*isp.dead_defs, m);
                hsp_rm_from_mergeable_spills(*isp.hsp, m, isp.stack_slot);
            }
        }
    }
}

isp_mark_value_used :: (li_in: *Live_Interval, v_in: Vni) {
    work: [..] Li_Vni; work.allocator = temp;
    array_add(*work, .{li_in, v_in});
    while work.count {
        w := pop(*work);
        seen := false;
        for isp.used_values if it == w.v { seen = true; break; }
        if seen continue;
        array_add(*isp.used_values, w.v);
        if vni_is_phi_def(w.v) {
            mbb := sl_get_mbb_from_index(vni(w.v).def);
            for p: mfn.blocks[mbb].preds {
                pv := lr_get_vn_info_before(w.li, sl_get_mbb_end_idx(p));
                if pv != VNI_NONE array_add(*work, .{w.li, pv});
            }
            continue;
        }
        m := sl_get_instruction_from_index(vni(w.v).def);
        if m == MI_NONE || !isp_is_snippet_copy(m) continue;
        snip := lis_get_interval(mi_op(m, 1).reg);
        sv := lr_get_vn_info_at(snip, si_reg_slot(vni(w.v).def, true));
        array_add(*work, .{snip, sv});
    }
}

// hasPhysRegAvailable
isp_has_phys_reg_available :: (m: Mi) -> bool {
    if !isp.order return false;
    use_idx := si_reg_slot(sl_get_instruction_index(m), true);
    prev_idx := si_prev_slot(use_idx);
    for ao_items(isp.order) if !lrm_check_interference_range(prev_idx, use_idx, it.reg) return true;
    return false;
}

isp_remat_for :: (li: *Live_Interval, m: Mi) -> bool {
    ops: [..] u32; ops.allocator = temp;
    ri := analyze_virt_reg(m, li.reg, *ops);
    if !ri.reads return false;
    use_idx := si_reg_slot(sl_get_instruction_index(m), true);
    parent_vni := lr_get_vn_info_at(li, si_base_index(use_idx));
    if parent_vni == VNI_NONE {
        for k: 0..mi_num_operands(m)-1 {
            op := mi_op(m, k);
            if op.kind == .REGISTER && !(op.flags & MO_DEF) && op.reg == li.reg op.flags |= MO_UNDEF;
        }
        return true;
    }
    if isp_is_snippet_copy(m) return false;

    orig_li := lis_get_interval(isp.original);
    orig_vni := lr_get_vn_info_at(orig_li, use_idx);
    def_mi := sl_get_instruction_from_index(vni(orig_vni).def);
    if def_mi == MI_NONE {
        cur := lr_get_vn_info_at(li, use_idx);
        cur_def: Mi = MI_NONE;
        while cur != VNI_NONE {
            cur_def = sl_get_instruction_from_index(vni(cur).def);
            if cur_def == MI_NONE || !(mfn.instrs[cur_def].opcode == X86.COPY && mi_op(cur_def, 0).sub_reg == 0 && mi_op(cur_def, 1).sub_reg == 0) break;
            src := mi_op(cur_def, 1).reg;
            if !mreg_is_virtual(src) break;
            cur = lr_get_vn_info_before(lis_get_interval(src), vni(cur).def);
        }
        if cur_def != MI_NONE && tii_is_rematerializable(cur_def) def_mi = cur_def;
        if def_mi == MI_NONE {
            isp_mark_value_used(li, parent_vni);
            return false;
        }
    }
    rm: Lre_Remat;
    rm.parent_vni = parent_vni;
    rm.orig_mi = def_mi;
    if !lre_can_rematerialize_at(isp.edit, *rm, use_idx) {
        isp_mark_value_used(li, parent_vni);
        return false;
    }
    if ri.tied {
        isp_mark_value_used(li, parent_vni);
        return false;
    }
    // Before rematerializing into a register for a single instruction, try to fold a load into the instruction.
    if mcid_has(mfn.instrs[def_mi].opcode, MCID.FoldableAsLoad) && (mi_may_load(def_mi) || !isp_has_phys_reg_available(m)) &&
       isp_fold_memory_operand(m, ops, def_mi) {
        lre_mark_rematerialized(isp.edit, parent_vni);
        return true;
    }

    new_vreg := lre_create_from(isp.edit, isp.original);
    ra_mri_constrain_reg_class(new_vreg, mri_reg_class(li.reg));
    def_idx := lre_rematerialize_at(isp.edit, mfn.instrs[m].parent, m, new_vreg, *rm, false);
    new_mi := sl_get_instruction_from_index(def_idx);
    mfn.instrs[new_mi].debug_loc = mfn.instrs[m].debug_loc;
    for k: ops {
        o := mi_op_id(m, k);
        op := *mfn.operands[o];
        if op.kind == .REGISTER && !(op.flags & MO_DEF) && op.reg == li.reg {
            mo_set_reg(o, new_vreg);
            mfn.operands[o].flags |= MO_KILL;
        }
    }
    return true;
}

isp_remat_all :: () {
    isp.used_values.count = 0;
    any_remat := false;
    for reg: isp.regs_to_spill {
        li := lis_get_interval(reg);
        for m: reg_instrs(reg) {
            if mi_is_debug_instr(m) continue;
            any_remat |= isp_remat_for(li, m);
        }
    }
    if !any_remat return;
    for reg: isp.regs_to_spill {
        li := lis_get_interval(reg);
        for v: li.valnos {
            if vni_is_unused(v) || vni_is_phi_def(v) continue;
            used := false; for isp.used_values if it == v { used = true; break; }
            if used continue;
            m := sl_get_instruction_from_index(vni(v).def);
            ra_mi_add_register_dead(m, reg, false);
            if !ra_all_defs_are_dead(m) continue;
            array_add(*isp.dead_defs, m);
        }
    }
    if !isp.dead_defs.count return;
    lre_eliminate_dead_defs(isp.edit, *isp.dead_defs, isp.regs_to_spill);
    w := 0;
    for reg: isp.regs_to_spill {
        if !ra_vreg_has_nodbg_refs(reg) {
            lre_erase_virt_reg(isp.edit, reg);
            array_add(*isp.regs_replaced, reg);
            continue;
        }
        isp.regs_to_spill[w] = reg; w += 1;
    }
    isp.regs_to_spill.count = w;
}

isp_coalesce_stack_access :: (m: Mi, reg: Mreg) -> bool {
    fi: s32 = 0;
    instr_reg := tii_is_load_from_stack_slot(m, *fi);
    is_load := instr_reg != 0;
    if !is_load instr_reg = tii_is_store_to_stack_slot(m, *fi);
    if instr_reg != reg || fi != isp.stack_slot return false;
    if !is_load hsp_rm_from_mergeable_spills(*isp.hsp, m, isp.stack_slot);
    lis_remove_machine_instr_from_maps(m);
    mi_erase(m);
    return true;
}

// TargetInstrInfo::foldMemoryOperand(MI, Ops, FI) for a straight COPY (canFoldCopy); MI_NONE = no fold
tii_fold_copy_to_stack :: (m: Mi, fold_ops: [] u32, fi: s32) -> Mi {
    if !isp_is_copy_instr(m) || fold_ops.count != 1 || mfn.instrs[m].opcode != X86.COPY return MI_NONE;
    if mi_num_operands(m) != 2 return MI_NONE;
    fold_idx := fold_ops[0];
    fold_op := mi_op(m, fold_idx);
    live_op := mi_op(m, 1 - fold_idx);
    if fold_op.sub_reg || live_op.sub_reg return MI_NONE;
    rc := mri_reg_class(fold_op.reg);
    if mreg_is_physical(live_op.reg) {
        if !x86_rc_contains(rc, live_op.reg) return MI_NONE;
    } else if !x86_rc_has_sub_class_eq(rc, mri_reg_class(live_op.reg)) return MI_NONE;
    b := mfn.instrs[m].parent;
    is_store := (fold_op.flags & MO_DEF) != 0;
    if is_store {
        if live_op.flags & MO_UNDEF {
            k := mi_build(b, m, X86.KILL, mfn.instrs[m].debug_loc);
            lo := mfn.operands[mi_op_id(m, 1 - fold_idx)];
            mi_add_reg(k, lo.reg, lo.flags & (MO_KILL | MO_UNDEF), lo.sub_reg);
            return k;
        }
        return x86_store_reg_to_stack_slot(b, m, live_op.reg, (live_op.flags & MO_KILL) != 0, fi, rc);
    }
    return x86_load_reg_from_stack_slot(b, m, live_op.reg, fi, rc);
}

// foldMemoryOperand(Ops) with the stack slot
isp_fold_memory_operand :: (m: Mi, ops: [] u32, load_mi: Mi = MI_NONE) -> bool {
    if !ops.count return false;
    was_copy := isp_is_copy_instr(m);
    imp_reg: Mreg = 0;
    fold_ops: [..] u32; fold_ops.allocator = temp;
    for idx: ops {
        o := mi_op_id(m, idx);
        op := mfn.operands[o];
        if !(op.flags & MO_DEF) && !ra_mo_reads_reg(o) && !op.tied_to continue;
        if op.flags & MO_IMPLICIT { imp_reg = op.reg; continue; }
        // !SpillSubRegs && subreg: X86 isSubregFoldable() is true, so sub-register operands may fold
        if load_mi != MI_NONE && (op.flags & MO_DEF) return false;
        d: u32;
        if !ra_mi_is_reg_tied_to_def_operand(m, idx, *d) array_add(*fold_ops, idx);
    }
    if !fold_ops.count return false;
    fold_mi := ifx load_mi != MI_NONE then tii_fold_memory_operand_load(m, fold_ops, load_mi)
               else tii_fold_memory_operand(m, fold_ops, isp.stack_slot);
    if fold_mi == MI_NONE return false;
    // physreg defs of MI that FoldMI does not define
    for k: 0..mi_num_operands(m)-1 {
        op := mi_op(m, k);
        if op.kind != .REGISTER continue;
        r := op.reg;
        if !r || mreg_is_virtual(r) || rci_is_reserved(r) continue;
        if !(op.flags & MO_DEF) continue;
        pri := mi_analyze_phys_reg(fold_mi, r);
        if pri.fully_defined continue;
        lis_remove_phys_reg_def_at(r, si_reg_slot(sl_get_instruction_index(m)));
    }
    fi: s32;
    if tii_is_store_to_stack_slot(m, *fi) hsp_rm_from_mergeable_spills(*isp.hsp, m, fi);
    lis_replace_machine_instr_in_maps(m, fold_mi);
    mi_erase(m);
    if imp_reg {
        i := mi_num_operands(fold_mi);
        while i > 0 {
            op := mi_op(fold_mi, i - 1);
            if op.kind != .REGISTER || !(op.flags & MO_IMPLICIT) break;
            if op.reg == imp_reg mi_remove_operand(fold_mi, i - 1);
            i -= 1;
        }
    }
    if was_copy && ops[0] == 0 hsp_add_to_mergeable_spills(*isp.hsp, fold_mi, isp.stack_slot, isp.original);
    return true;
}

isp_insert_reload :: (new_vreg: Mreg, before: Mi) {
    b := mfn.instrs[before].parent;
    ld := x86_load_reg_from_stack_slot(b, before, new_vreg, isp.stack_slot, mri_reg_class(new_vreg));
    sl_insert_machine_instr_in_maps(ld);
}

isp_insert_spill :: (new_vreg: Mreg, is_kill: bool, after: Mi) {
    b := mfn.instrs[after].parent;
    before := mfn.instrs[after].next;
    is_real := !(mfn.instrs[after].opcode == X86.IMPLICIT_DEF) || mi_op(after, 0).sub_reg != 0;
    st: Mi;
    if is_real st = x86_store_reg_to_stack_slot(b, before, new_vreg, is_kill, isp.stack_slot, mri_reg_class(new_vreg));
    else {
        st = mi_build(b, before, X86.KILL, mfn.instrs[after].debug_loc);
        mi_add_reg(st, new_vreg, ifx is_kill then MO_KILL else 0);
    }
    sl_insert_machine_instr_in_maps(st);
    if is_real hsp_add_to_mergeable_spills(*isp.hsp, st, isp.stack_slot, isp.original);
}

isp_spill_around_uses :: (reg: Mreg) {
    old_li := lis_get_interval(reg);
    for m: reg_instrs(reg) {
        if mi_is_debug_instr(m) fatal("unsupported: DBG_VALUE of a spilled register");
        if isp_is_snippet_copy(m) continue;
        if isp_coalesce_stack_access(m, reg) continue;
        ops: [..] u32; ops.allocator = temp;
        ri := analyze_virt_reg(m, reg, *ops);
        idx := si_reg_slot(sl_get_instruction_index(m));
        v := lr_get_vn_info_at(old_li, si_reg_slot(idx, true));
        if v != VNI_NONE && si_is_same_instr(idx, vni(v).def) idx = vni(v).def;

        sib_reg := isp_is_copy_of(m, reg);
        if sib_reg && isp_is_sibling(sib_reg) {
            if isp_is_reg_to_spill(sib_reg) {
                isp_add_snippet_copy(m);
                continue;
            }
            if ri.writes {
                if isp_hoist_spill_inside_bb(old_li, m) {
                    mi_op(m, 0).flags |= MO_DEAD;
                    array_add(*isp.dead_defs, m);
                    continue;
                }
            } else {
                sib_li := lis_get_interval(sib_reg);
                isp_eliminate_redundant_spills(sib_li, lr_get_vn_info_at(sib_li, idx));
            }
        }
        if isp_fold_memory_operand(m, ops) continue;

        new_vreg := lre_create_from(isp.edit, reg);
        if ri.reads isp_insert_reload(new_vreg, m);
        has_live_def := false;
        for k: ops {
            o := mi_op_id(m, k);
            mo_set_reg(o, new_vreg);
            if !(mfn.operands[o].flags & MO_DEF) {
                d: u32;
                if !ra_mi_is_reg_tied_to_def_operand(m, k, *d) mfn.operands[o].flags |= MO_KILL;
            } else if !(mfn.operands[o].flags & MO_DEAD) has_live_def = true;
        }
        if ri.writes && has_live_def isp_insert_spill(new_vreg, true, m);
    }
}

isp_spill_all :: () {
    if isp.stack_slot == VRM_NO_STACK_SLOT {
        isp.stack_slot = vrm_assign_virt2stack_slot(isp.original);
        isp.stack_int = lss_get_or_create_interval(isp.stack_slot, mri_reg_class(isp.original));
        lr_get_next_value(isp.stack_int, SI_INVALID);
    } else {
        isp.stack_int = lss_get_interval(isp.stack_slot);
    }
    if isp.original != isp.edit.parent vrm_assign_virt2stack_slot_fi(isp.edit.parent, isp.stack_slot);
    for reg: isp.regs_to_spill lr_merge_segments_in_as_value(isp.stack_int, lis_get_interval(reg), isp.stack_int.valnos[0]);
    for reg: isp.regs_to_spill {
        isp_spill_around_uses(reg);
        if vrm_get_stack_slot(reg) == VRM_NO_STACK_SLOT vrm_assign_virt2stack_slot_fi(reg, isp.stack_slot);
    }
    if isp.dead_defs.count lre_eliminate_dead_defs(isp.edit, *isp.dead_defs, isp.regs_to_spill);
    for reg: isp.regs_to_spill {
        for m: reg_instrs(reg) {
            assert(isp_is_snippet_copy(m), "Remaining use wasn't a snippet copy");
            sl_remove_single_machine_instr_from_maps(m);
            mi_erase(m);
        }
    }
    for reg: isp.regs_to_spill lre_erase_virt_reg(isp.edit, reg);
}

inline_spiller_spill :: (edit: *Live_Range_Edit, order: *Allocation_Order) {
    isp.edit = edit;
    isp.order = order;
    isp.original = vrm_get_original(edit.parent);
    isp.stack_slot = vrm_get_stack_slot(isp.original);
    isp.stack_int = null;
    isp.dead_defs.count = 0;
    lre_begin(edit);
    isp_collect_regs_to_spill();
    isp_remat_all();
    if isp.regs_to_spill.count isp_spill_all();
    lre_calculate_reg_class_and_hint(edit);
    lre_end(edit);
}

inline_spiller_post_optimization :: () { hsp_hoist_all_spills(*isp.hsp); }

// TargetInstrInfo::isCopyInstr: COPY, plus X86InstrInfo::isCopyInstrImpl (MOV32rr/MOV64rr/... reg-to-reg moves)
tii_is_copy_instr :: (m: Mi) -> bool {
    opc := mfn.instrs[m].opcode;
    if opc == X86.COPY return true;
    // X86InstrInfo::isCopyInstrImpl: isMoveReg() (MOV8rr ... MOVAPSrr ...) with two register operands
    if mcid_has(opc, MCID.MoveReg) {
        if (mi_op(m, 0).flags & MO_UNDEF) && mi_op(m, 0).sub_reg return false;
        return true;
    }
    return false;
}
