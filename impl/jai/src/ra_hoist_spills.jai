// HoistSpillHelper: port of the HoistSpillHelper part of llvm/lib/CodeGen/InlineSpiller.cpp (spills of equal values
// are merged and hoisted to colder dominating blocks after all allocation is done).
// MergeableSpills is a MapVector (insertion-ordered keys); the per-key SmallPtrSets iterate in insertion order here.

Mergeable_Key :: struct { slot: s32; orig_vni: Vni; }
Mergeable_Set :: struct { key: Mergeable_Key; spills: [..] Mi; }

Hoist_Spill_Helper :: struct {
    sets: [..] Mergeable_Set;                 // MergeableSpills
    slot_orig_slots: [..] s32;                // StackSlotToOrigLI keys
    slot_orig_lis: [..] *Live_Interval;       //   and values (copies of the original intervals)
    pending: [..] Recolor_Entry;              // PendingReassignments (vreg -> phys)
    ipa: Insert_Point_Analysis;
}

hsp_init :: (h: *Hoist_Spill_Helper) {
    for h.sets array_free(it.spills);
    h.sets.count = 0;
    for h.slot_orig_lis { array_free(it.segments); array_free(it.valnos); free(it); }
    h.slot_orig_slots.count = 0;
    h.slot_orig_lis.count = 0;
    h.pending.count = 0;
    ipa_reset(*h.ipa);
}

hsp_orig_li :: (h: *Hoist_Spill_Helper, slot: s32) -> *Live_Interval {
    for h.slot_orig_slots if it == slot return h.slot_orig_lis[it_index];
    return null;
}

hsp_set_for :: (h: *Hoist_Spill_Helper, key: Mergeable_Key) -> *Mergeable_Set {
    for * h.sets if it.key.slot == key.slot && it.key.orig_vni == key.orig_vni return it;
    s: Mergeable_Set;
    s.key = key;
    array_add(*h.sets, s);
    return *h.sets[h.sets.count - 1];
}

hsp_add_to_mergeable_spills :: (h: *Hoist_Spill_Helper, spill: Mi, slot: s32, original: Mreg) {
    li := hsp_orig_li(h, slot);
    if !li {
        orig := lis_get_interval(original);
        li = New(Live_Interval);
        li.reg = orig.reg;
        li.weight = orig.weight;
        lr_assign(li, orig);
        array_add(*h.slot_orig_slots, slot);
        array_add(*h.slot_orig_lis, li);
    }
    idx := sl_get_instruction_index(spill);
    v := lr_get_vn_info_at(li, si_reg_slot(idx));
    set := hsp_set_for(h, .{slot, v});
    for set.spills if it == spill return;
    array_add(*set.spills, spill);
}

hsp_rm_from_mergeable_spills :: (h: *Hoist_Spill_Helper, spill: Mi, slot: s32) -> bool {
    li := hsp_orig_li(h, slot);
    if !li return false;
    idx := sl_get_instruction_index(spill);
    v := lr_get_vn_info_at(li, si_reg_slot(idx));
    set := hsp_set_for(h, .{slot, v});
    for set.spills if it == spill { array_ordered_remove_by_index(*set.spills, it_index); return true; }
    return false;
}

Sibling_List :: struct { orig: Mreg; regs: [..] Mreg; }

hsp_is_spill_cand_bb :: (h: *Hoist_Spill_Helper, orig_li: *Live_Interval, orig_vni: Vni, b: Mbb, siblings: [] Sibling_List, live_reg: *Mreg) -> bool {
    idx := ipa_get_last_insert_point(*h.ipa, orig_li, b);
    if si_lt(idx, vni(orig_vni).def) return false;
    for sl: siblings {
        if sl.orig != orig_li.reg continue;
        for sib: sl.regs {
            li := lis_get_interval(sib);
            if lr_get_vn_info_at(li, idx) == VNI_NONE continue;
            live_reg.* = sib;
            return true;
        }
    }
    return false;
}

Block_Spill :: struct { b: Mbb; m: Mi; }
Block_Reg :: struct { b: Mbb; r: Mreg; }

find_block_spill :: (list: [] Block_Spill, b: Mbb) -> Mi { for list if it.b == b return it.m; return MI_NONE; }
set_block_spill :: (list: *[..] Block_Spill, b: Mbb, m: Mi) {
    for * list.* if it.b == b { it.m = m; return; }
    array_add(list, .{b, m});
}

hsp_run_hoist_spills :: (h: *Hoist_Spill_Helper, orig_li: *Live_Interval, orig_vni: Vni, spills: *[..] Mi,
                         spills_to_rm: *[..] Mi, spills_to_ins: *[..] Block_Reg, siblings: [] Sibling_List) {
    spill_bb_to_spill: [..] Block_Spill; spill_bb_to_spill.allocator = temp;
    // rmRedundantSpills
    for cur: spills.* {
        b := mfn.instrs[cur].parent;
        prev := find_block_spill(spill_bb_to_spill, b);
        if prev != MI_NONE {
            pidx := sl_get_instruction_index(prev);
            cidx := sl_get_instruction_index(cur);
            to_rm := ifx si_gt(cidx, pidx) then cur else prev;
            to_keep := ifx si_gt(cidx, pidx) then prev else cur;
            array_add(spills_to_rm, to_rm);
            set_block_spill(*spill_bb_to_spill, b, to_keep);
        } else set_block_spill(*spill_bb_to_spill, b, cur);
    }
    for r: spills_to_rm.* for spills.* if it == r { array_ordered_remove_by_index(spills, it_index); break; }

    root := sl_get_mbb_from_index(vni(orig_vni).def);
    // getVisitOrders
    work_set: [..] Mbb; work_set.allocator = temp;
    nodes_on_path: [..] Mbb; nodes_on_path.allocator = temp;
    spills_to_keep: [..] Block_Reg; spills_to_keep.allocator = temp;   // r = 0: an original spill
    in_list :: (l: [] Mbb, b: Mbb) -> bool { for l if it == b return true; return false; }
    root_idom := mdt_idom_block(*mdt, root);
    for spill: spills.* {
        block := mfn.instrs[spill].parent;
        node := block;
        spill_to_rm: Mi = MI_NONE;
        while node != root_idom && node != MI_NONE {
            if node != block && find_block_spill(spill_bb_to_spill, node) != MI_NONE {
                spill_to_rm = find_block_spill(spill_bb_to_spill, block);
                break;
            } else if in_list(work_set, node) {
                break;
            } else {
                if !in_list(nodes_on_path, node) array_add(*nodes_on_path, node);
            }
            node = mdt_idom_block(*mdt, node);
        }
        if spill_to_rm != MI_NONE {
            array_add(spills_to_rm, spill_to_rm);
        } else {
            found := false;
            for * spills_to_keep if it.b == block { it.r = 0; found = true; }
            if !found array_add(*spills_to_keep, .{block, 0});
            for nodes_on_path if !in_list(work_set, it) array_add(*work_set, it);
        }
        nodes_on_path.count = 0;
    }
    orders: [..] Mbb; orders.allocator = temp;
    array_add(*orders, root);
    oi := 0;
    while oi != orders.count {
        node := orders[oi];
        oi += 1;
        for c: mdt_children(*mdt, node) if in_list(work_set, c) array_add(*orders, c);
    }

    // SpillsInSubTreeMap
    Subtree :: struct { b: Mbb; nodes: [..] Mbb; cost: u64; }
    subtrees: [..] Subtree; subtrees.allocator = temp;
    find_sub :: (l: *[..] Subtree, b: Mbb) -> s64 { for l.* if it.b == b return it_index; return -1; }
    get_sub :: (l: *[..] Subtree, b: Mbb) -> *Subtree {
        k := find_sub(l, b);
        if k >= 0 return *l.*[k];
        s: Subtree; s.b = b; s.nodes.allocator = temp;
        array_add(l, s);
        return *l.*[l.count - 1];
    }
    keep_index :: (l: [] Block_Reg, b: Mbb) -> s64 { for l if it.b == b return it_index; return -1; }
    ri := orders.count - 1;
    while ri >= 0 {
        defer ri -= 1;
        node := orders[ri];
        ki := keep_index(spills_to_keep, node);
        if ki >= 0 && spills_to_keep[ki].r == 0 {
            st := get_sub(*subtrees, node);
            if !in_list(st.nodes, node) array_add(*st.nodes, node);
            st.cost = mbfi_get_block_freq(node);
            continue;
        }
        for child: mdt_children(*mdt, node) {
            ck := find_sub(*subtrees, child);
            if ck < 0 continue;
            st := get_sub(*subtrees, node);
            ck = find_sub(*subtrees, child);
            st.cost = freq_add(st.cost, subtrees[ck].cost);
            for subtrees[ck].nodes if !in_list(st.nodes, it) array_add(*st.nodes, it);
            array_ordered_remove_by_index(*subtrees, ck);
        }
        st := get_sub(*subtrees, node);
        if !st.nodes.count continue;
        live_reg: Mreg;
        if !hsp_is_spill_cand_bb(h, orig_li, orig_vni, node, siblings, *live_reg) continue;
        margin := ifx st.nodes.count > 1 then bp_make(9, 10) else bp_make(1, 1);
        if st.cost > bp_scale(margin, mbfi_get_block_freq(node)) {
            for sb: st.nodes {
                k := keep_index(spills_to_keep, sb);
                if k >= 0 && spills_to_keep[k].r == 0 array_add(spills_to_rm, find_block_spill(spill_bb_to_spill, sb));
                if k >= 0 array_ordered_remove_by_index(*spills_to_keep, k);
            }
            k := keep_index(spills_to_keep, node);
            if k >= 0 spills_to_keep[k].r = live_reg; else array_add(*spills_to_keep, .{node, live_reg});
            st.nodes.count = 0;
            array_add(*st.nodes, node);
            st.cost = mbfi_get_block_freq(node);
        }
    }
    for spills_to_keep if it.r array_add(spills_to_ins, it);
}

hsp_hoist_all_spills :: (h: *Hoist_Spill_Helper) {
    new_vregs: [..] Mreg; new_vregs.allocator = temp;
    edit := lre_create(0, *new_vregs, .HOIST, use_dead_remats = false);
    siblings: [..] Sibling_List; siblings.allocator = temp;
    for i: 0..mri_num_vregs()-1 {
        reg := mreg_from_virt_index(cast(u32) i);
        original := vrm_pre_split_reg(reg);
        if !original || ra_vreg_def_instrs(reg).count == 0 continue;
        found := false;
        for * siblings if it.orig == original { if !contains_reg(it.regs, reg) array_add(*it.regs, reg); found = true; break; }
        if !found {
            s: Sibling_List; s.orig = original; s.regs.allocator = temp;
            array_add(*s.regs, reg);
            array_add(*siblings, s);
        }
    }
    for set_i: 0..h.sets.count-1 {
        set := *h.sets[set_i];
        slot := set.key.slot;
        orig_li := hsp_orig_li(h, slot);
        orig_vni := set.key.orig_vni;
        if !set.spills.count continue;
        spills_to_rm: [..] Mi; spills_to_rm.allocator = temp;
        spills_to_ins: [..] Block_Reg; spills_to_ins.allocator = temp;
        hsp_run_hoist_spills(h, orig_li, orig_vni, *set.spills, *spills_to_rm, *spills_to_ins, siblings);
        stack_intvl := lss_get_interval(slot);
        if spills_to_ins.count || spills_to_rm.count
            lr_merge_value_in_as_value(stack_intvl, orig_li, orig_vni, stack_intvl.valnos[0]);
        for ins: spills_to_ins {
            before := ipa_get_last_insert_point_iter(*h.ipa, orig_li, ins.b);
            st := x86_store_reg_to_stack_slot(ins.b, before, ins.r, false, slot, mri_reg_class(ins.r));
            sl_insert_machine_instr_in_maps(st);
        }
        for rm: spills_to_rm {
            mfn.instrs[rm].opcode = X86.KILL;
            i := mi_num_operands(rm);
            while i > 0 {
                op := mi_op(rm, i - 1);
                if op.kind == .REGISTER && (op.flags & MO_IMPLICIT) && (op.flags & MO_DEF) && !(op.flags & MO_DEAD)
                    mi_remove_operand(rm, i - 1);
                i -= 1;
            }
        }
        lre_eliminate_dead_defs(*edit, *spills_to_rm);
    }
    for h.pending lrm_assign(it.reg, it.phys);
    h.pending.count = 0;
}

hsp_lre_will_shrink_virt_reg :: (r: Mreg) {
    if !vrm_has_phys(r) || !lis_has_interval(r) return;
    phys := vrm_get_phys(r);
    lrm_unassign(r, true);
    array_add(*isp.hsp.pending, .{r, phys});
}

hsp_lre_can_erase_virt_reg :: (r: Mreg) -> bool {
    for isp.hsp.pending if it.reg == r { array_ordered_remove_by_index(*isp.hsp.pending, it_index); break; }
    if vrm_has_phys(r) lrm_unassign(r, true);
    return true;
}

hsp_lre_did_clone_virt_reg :: (new_reg: Mreg, old: Mreg) {
    for isp.hsp.pending if it.reg == old {
        phys := it.phys;
        array_ordered_remove_by_index(*isp.hsp.pending, it_index);
        lrm_assign(old, phys);
        lrm_assign(new_reg, phys);
        return;
    }
    if vrm_has_phys(old) {
        phys := vrm_get_phys(old);
        if lis_has_interval(old) { lrm_unassign(old, true); lrm_assign(old, phys); }
        lrm_assign(new_reg, phys);
    } else if vrm_get_stack_slot(old) != VRM_NO_STACK_SLOT {
        vrm_assign_virt2stack_slot_fi(new_reg, vrm_get_stack_slot(old));
    } else fatal("VReg should be assigned either physreg or stackslot");
}
