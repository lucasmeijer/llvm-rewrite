// VirtRegAuxInfo: port of llvm/lib/CodeGen/CalcSpillWeights.cpp (spill weights and copy hints).
// LiveIntervals::getSpillWeight (LiveIntervals.cpp) is here too. No profile summary: a function with optsize uses
// unscaled weights (shouldOptimizeForSize), every other weight is scaled by the block frequency.

SI_INSTR_DIST_F :: 16.0;   // SlotIndex::InstrDist

lis_get_spill_weight :: (is_def: bool, is_use: bool, b: Mbb) -> float32 {
    weight := cast(float32) ((cast(s32) is_def) + (cast(s32) is_use));
    if fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize) return weight;
    return cast(float32) (weight * mbfi_relative_to_entry(b));
}

spill_weights_calculate_all :: () {
    for i: 0..mri_num_vregs()-1 {
        r := mreg_from_virt_index(cast(u32) i);
        if !ra_vreg_has_nodbg_refs(r) continue;
        calculate_spill_weight_and_hint(r);
    }
}

// VirtRegAuxInfo::copyHint
copy_hint :: (i: Mi, reg: Mreg) -> Mreg {
    sub, hsub: u32;
    hreg: Mreg;
    op0 := mi_op(i, 0); op1 := mi_op(i, 1);
    if op0.reg == reg { sub = op0.sub_reg; hreg = op1.reg; hsub = op1.sub_reg; }
    else { sub = op1.sub_reg; hreg = op0.reg; hsub = op0.sub_reg; }
    if !hreg return 0;
    if mreg_is_virtual(hreg) return ifx sub == hsub then hreg else 0;
    rc := mri_reg_class(reg);
    copied := ifx hsub then x86_get_sub_reg(hreg, hsub) else hreg;
    if x86_rc_contains(rc, copied) return copied;
    if sub return x86_get_matching_super_reg(copied, sub, rc);
    return 0;
}

// VirtRegAuxInfo::allUsesAvailableAt
all_uses_available_at :: (orig_mi: Mi, use_idx_in: Slot_Index) -> bool {
    orig_idx := si_reg_slot(sl_get_instruction_index(orig_mi), true);
    use_idx := use_idx_in;
    ec := si_reg_slot(use_idx, true);
    if si_lt(use_idx, ec) use_idx = ec;
    for k: 0..mi_num_operands(orig_mi)-1 {
        o := mi_op_id(orig_mi, k);
        op := mfn.operands[o];
        if op.kind != .REGISTER || !op.reg || !ra_mo_reads_reg(o) continue;
        if mreg_is_physical(op.reg) {
            if mri_is_constant_phys_reg(op.reg) continue;   // TII.isIgnorableUse: false on X86
            return false;
        }
        li := lis_get_interval(op.reg);
        ovni := lr_get_vn_info_at(li, orig_idx);
        if ovni == VNI_NONE continue;
        if si_is_same_instr(orig_idx, use_idx) return false;
        if ovni != lr_get_vn_info_at(li, use_idx) return false;
    }
    return true;
}

// VirtRegAuxInfo::isRematerializable
spill_is_rematerializable :: (li: *Live_Interval) -> bool {
    reg := li.reg;
    original := vrm_get_original(reg);
    vni_defs: Table(Vni, Mi); vni_defs.allocator = temp;
    for v: li.valnos {
        orig_v := v;
        cur := v;
        if vni_is_unused(cur) continue;
        if vni_is_phi_def(cur) return false;
        m := sl_get_instruction_from_index(vni(cur).def);
        r := reg;
        while mfn.instrs[m].opcode == X86.COPY && mi_op(m, 0).sub_reg == 0 && mi_op(m, 1).sub_reg == 0 {
            if mi_op(m, 0).reg != r return false;
            r = mi_op(m, 1).reg;
            if !mreg_is_virtual(r) || vrm_get_original(r) != original return false;
            src := lis_get_interval(r);
            q := lr_query(src, vni(cur).def);
            cur = lq_value_in(q);
            assert(cur != VNI_NONE, "Copy from non-existing value");
            if vni_is_phi_def(cur) return false;
            m = sl_get_instruction_from_index(vni(cur).def);
        }
        if !tii_is_rematerializable(m) return false;
        table_set(*vni_defs, orig_v, m);
    }
    o := mri_reg_list_head(li.reg);
    while o != MI_NONE {
        nxt := mfn.operands[o].reg_next;
        defer o = nxt;
        if mfn.operands[o].flags & MO_DEBUG continue;
        if !ra_mo_reads_reg(o) continue;
        use_idx := sl_get_instruction_index(mfn.operands[o].parent);
        found, def := table_find(*vni_defs, lr_get_vn_info_at(li, use_idx));
        if !found return false;
        if !all_uses_available_at(def, use_idx) return false;
    }
    return true;
}

calculate_spill_weight_and_hint :: (r: Mreg) {
    li := lis_get_interval(r);
    weight := spill_weight_calc_helper(li);
    if weight < 0 return;
    li.weight = weight;
}

Copy_Hint :: struct { reg: Mreg; weight: float32; is_csr: bool; }

copy_hint_less :: (a: Copy_Hint, b: Copy_Hint) -> bool {
    ap := mreg_is_physical(a.reg); bp := mreg_is_physical(b.reg);
    if ap != bp return ap;
    if a.weight != b.weight return a.weight > b.weight;
    if ap && a.is_csr != b.is_csr return !a.is_csr;
    return a.reg < b.reg;
}

is_callee_saved_phys_reg :: (r: Mreg) -> bool {
    for ra_callee_saved_regs() if x86_regs_overlap(it, r) && x86_is_sub_register_eq(it, r) return true;
    return false;
}

sw_visit_stamp: [..] u32;   // by Mi
sw_visit_gen: u32;
// VirtRegAuxInfo::weightCalcHelper (start/end = none: the whole interval)
spill_weight_calc_helper :: (li: *Live_Interval) -> float32 {
    mbb: Mbb = MI_NONE;
    total: float32 = 0;
    num_instr: u32 = 0;
    // Visited (SmallPtrSet of instructions): a stamp per Mi, this call's stamp = sw_visit_gen
    sw_visit_gen += 1;
    if sw_visit_gen == 0 { for *sw_visit_stamp it.* = 0; sw_visit_gen = 1; }
    if sw_visit_stamp.count < mfn.instrs.count {
        if !sw_visit_stamp.allocator.proc sw_visit_stamp.allocator = context.default_allocator;
        array_resize(*sw_visit_stamp, mfn.instrs.count);
    }
    target_hint_type, target_hint := mri_get_reg_allocation_hint(li.reg);

    if vreg_is_spillable(li.reg) {
        original := vrm_get_original(li.reg);
        if original != li.reg && !vreg_is_spillable(original) li_mark_not_spillable(li);
    }
    is_spillable := vreg_is_spillable(li.reg);
    is_exiting := false;
    hint_regs: [..] Mreg; hint_regs.allocator = temp;
    hint_weights: [..] float32; hint_weights.allocator = temp;

    // reg_instr_nodbg iteration: one step per operand (an instruction appears once per operand, Visited dedups)
    o := mri_reg_list_head(li.reg);
    while o != MI_NONE {
        nxt := mfn.operands[o].reg_next;
        defer o = nxt;
        if mfn.operands[o].flags & MO_DEBUG continue;
        m := mfn.operands[o].parent;
        num_instr += 1;
        opc := mfn.instrs[m].opcode;
        is_copy := tii_is_copy_instr(m);
        identity := is_copy && mi_op(m, 0).reg == mi_op(m, 1).reg && mi_op(m, 0).sub_reg == mi_op(m, 1).sub_reg;
        if identity || opc == X86.IMPLICIT_DEF continue;
        seen := false;
        if m < sw_visit_stamp.count seen = sw_visit_stamp[m] == sw_visit_gen;
        if seen continue;
        if m < sw_visit_stamp.count sw_visit_stamp[m] = sw_visit_gen;
        // TII.isUnspillableTerminator: false on X86
        weight: float32 = 1.0;
        if is_spillable {
            b := mfn.instrs[m].parent;
            if b != mbb {
                mbb = b;
                l := mloop_for(b);
                is_exiting = l != NONE && mloop_is_exiting(l, b);
            }
            reads, writes := mi_reads_writes_virtual_register(m, li.reg);
            weight = lis_get_spill_weight(writes, reads, mbb);
            if writes && is_exiting && lis_is_live_out_of_mbb(li, mbb) weight *= 3;
            total += weight;
        }
        if !is_copy continue;
        hint := copy_hint(m, li.reg);
        if hint && (mreg_is_virtual(hint) || mri_is_allocatable(hint)) {
            found := false;
            for hint_regs if it == hint { hint_weights[it_index] += weight; found = true; break; }
            if !found { array_add(*hint_regs, hint); array_add(*hint_weights, weight); }
        }
    }

    if hint_regs.count {
        if target_hint_type == 0 && target_hint mri_clear_simple_hint(li.reg);
        skip: Mreg = ifx target_hint_type != 0 then target_hint else 0;
        hints: [..] Copy_Hint; hints.allocator = temp;
        for hint_regs if it != skip array_add(*hints, .{it, hint_weights[it_index], ifx mreg_is_physical(it) then is_callee_saved_phys_reg(it) else false});
        // insertion sort (total order)
        for i: 1..hints.count-1 {
            j := i;
            while j > 0 && copy_hint_less(hints[j], hints[j-1]) { hints[j], hints[j-1] = hints[j-1], hints[j]; j -= 1; }
        }
        for hints mri_add_reg_allocation_hint(li.reg, it.reg);
        total *= 1.01;
    }

    if !is_spillable return -1.0;

    if lr_is_zero_length(li) && !lr_is_live_at_indexes(li, lis_get_reg_mask_slots()) {
        li_mark_not_spillable(li);
        return -1.0;
    }

    if spill_is_rematerializable(li) total *= 0.5;
    // TRI.getSpillWeightScaleFactor(RC) = 1.0 on X86
    return total / cast(float32) (li_get_size(li) + 25 * SI_INSTR_DIST);
}
