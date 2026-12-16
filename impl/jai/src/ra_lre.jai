// LiveRangeEdit: port of llvm/lib/CodeGen/LiveRangeEdit.cpp (+ the MachineRegisterInfo::Delegate hook it installs:
// new virtual registers created while an edit is active are appended to its NewRegs, see
// mri_clone_virtual_register). The Delegate interface becomes an enum dispatched by a switch (no vtables).

Lre_Delegate :: enum u8 { NONE; GREEDY; HOIST; COALESCER; }

Live_Range_Edit :: struct {
    parent: Mreg;               // the interval being edited (0 = none)
    new_regs: *[..] Mreg;
    first_new: s64;
    delegate: Lre_Delegate;
    use_dead_remats: bool;      // DeadRemats != nullptr (greedy's ga.dead_remats)
    use_vrm: bool = true;       // VRM != nullptr (false for the register coalescer)
    rematted: [..] Vni;
}

// RegisterCoalescer's LRE_WillEraseInstruction (set by ra_coalescer.jai; the other delegates are switch cases below)
lre_coalescer_will_erase_instruction: (m: Mi) = null;

// The edits whose MRI delegate is installed (LLVM keeps a list of delegates; nested edits all see new vregs).
lre_stack: [..] *Live_Range_Edit;

lre_create :: (parent: Mreg, new_regs: *[..] Mreg, delegate: Lre_Delegate, use_dead_remats := true, use_vrm := true) -> Live_Range_Edit {
    e: Live_Range_Edit;
    e.use_vrm = use_vrm;
    e.parent = parent;
    e.new_regs = new_regs;
    e.first_new = new_regs.count;
    e.delegate = delegate;
    e.use_dead_remats = use_dead_remats && delegate == .GREEDY;
    e.rematted.allocator = temp;
    return e;
}

// MRI delegate scope: call lre_begin before using an edit, lre_end when it goes out of scope (LLVM's ctor/dtor).
// (nesting depth counted per edit: begin/end pairs may nest for the same edit)
lre_begin :: (e: *Live_Range_Edit) { array_add(*lre_stack, e); }
lre_end :: (e: *Live_Range_Edit) {
    i := lre_stack.count - 1;
    while i >= 0 { if lre_stack[i] == e { array_ordered_remove_by_index(*lre_stack, i); break; } i -= 1; }
}

lre_size :: (e: *Live_Range_Edit) -> s64 { return e.new_regs.count - e.first_new; }
lre_get :: (e: *Live_Range_Edit, i: s64) -> Mreg { return e.new_regs.*[e.first_new + i]; }
lre_regs :: (e: *Live_Range_Edit) -> [] Mreg { return array_view(e.new_regs.*, e.first_new, e.new_regs.count - e.first_new); }
lre_get_reg :: (e: *Live_Range_Edit) -> Mreg { return e.parent; }
lre_pop_back :: (e: *Live_Range_Edit) { e.new_regs.count -= 1; }

// MachineRegisterInfo::cloneVirtualRegister: same class, no hints; notifies the active edits
mri_clone_virtual_register :: (r: Mreg) -> Mreg {
    nr := mri_create_vreg(mri_reg_class(r));
    vrm_grow();
    // LiveRangeEdit::MRI_NoteNewVirtualRegister, once per installed edit
    for e, i: lre_stack {
        dup := false;
        for j: 0..i-1 if lre_stack[j] == e { dup = true; break; }
        if !dup array_add(e.new_regs, nr);
    }
    return nr;
}

// ---------------------------------------------------------------- delegate dispatch

lre_delegate_can_erase_virt_reg :: (e: *Live_Range_Edit, r: Mreg) -> bool {
    if e.delegate == {
        case .GREEDY; return ga_lre_can_erase_virt_reg(r);
        case .HOIST; return hsp_lre_can_erase_virt_reg(r);
    }
    return false;
}
lre_delegate_will_shrink_virt_reg :: (e: *Live_Range_Edit, r: Mreg) {
    if e.delegate == {
        case .GREEDY; ga_lre_will_shrink_virt_reg(r);
        case .HOIST; hsp_lre_will_shrink_virt_reg(r);
    }
}
lre_delegate_did_clone_virt_reg :: (e: *Live_Range_Edit, new_reg: Mreg, old: Mreg) {
    if e.delegate == {
        case .GREEDY; ga_lre_did_clone_virt_reg(new_reg, old);
        case .HOIST; hsp_lre_did_clone_virt_reg(new_reg, old);
    }
}

// ---------------------------------------------------------------- creating registers

lre_create_empty_interval_from :: (e: *Live_Range_Edit, old: Mreg) -> *Live_Interval {
    lre_begin(e);
    vreg := mri_clone_virtual_register(old);
    lre_end(e);
    vrm_set_is_split_from_reg(vreg, vrm_get_original(old));
    li := lis_create_empty_interval(vreg);
    if e.parent && !vreg_is_spillable(e.parent) li_mark_not_spillable(li);
    return li;
}
lre_create_empty_interval :: (e: *Live_Range_Edit) -> *Live_Interval { return lre_create_empty_interval_from(e, e.parent); }

lre_create_from :: (e: *Live_Range_Edit, old: Mreg) -> Mreg {
    lre_begin(e);
    vreg := mri_clone_virtual_register(old);
    lre_end(e);
    vrm_set_is_split_from_reg(vreg, vrm_get_original(old));
    if e.parent && !vreg_is_spillable(e.parent) li_mark_not_spillable(lis_get_interval(vreg));
    return vreg;
}

// ---------------------------------------------------------------- rematerialization

Lre_Remat :: struct { parent_vni: Vni; orig_mi: Mi = MI_NONE; }

lre_can_rematerialize_at :: (e: *Live_Range_Edit, rm: *Lre_Remat, use_idx: Slot_Index) -> bool {
    if !tii_is_rematerializable(rm.orig_mi) return false;
    if !all_uses_available_at(rm.orig_mi, use_idx) return false;
    return true;
}

lre_rematerialize_at :: (e: *Live_Range_Edit, b: Mbb, before: Mi, dest_reg: Mreg, rm: *Lre_Remat, late: bool,
                         sub_idx: u32 = 0, replace_index_mi: Mi = MI_NONE) -> Slot_Index {
    n := tii_remat(b, before, dest_reg, sub_idx, rm.orig_mi);
    mi_clear_register_deads(n, dest_reg);
    array_add(*e.rematted, rm.parent_vni);
    early_clobber := (mi_op(n, 0).flags & MO_EARLY_CLOBBER) != 0;
    if replace_index_mi != MI_NONE
        return si_reg_slot(lis_replace_machine_instr_in_maps(replace_index_mi, n), early_clobber);
    return si_reg_slot(sl_insert_machine_instr_in_maps(n, late), early_clobber);
}

lre_did_rematerialize :: (e: *Live_Range_Edit, v: Vni) -> bool { for e.rematted if it == v return true; return false; }
lre_mark_rematerialized :: (e: *Live_Range_Edit, v: Vni) { array_add(*e.rematted, v); }

lre_erase_virt_reg :: (e: *Live_Range_Edit, r: Mreg) {
    if e.delegate != .NONE && lre_delegate_can_erase_virt_reg(e, r) lis_remove_interval(r);
}

// foldAsLoad: a single-def single-use interval whose def is a foldable load is folded into the use
lre_fold_as_load :: (e: *Live_Range_Edit, li: *Live_Interval, dead: *[..] Mi) -> bool {
    def_mi: Mi = MI_NONE;
    use_mi: Mi = MI_NONE;
    o := mri_reg_list_head(li.reg);
    while o != MI_NONE {
        op := mfn.operands[o];
        o = op.reg_next;
        if op.flags & MO_DEBUG continue;
        m := op.parent;
        if op.flags & MO_DEF {
            if def_mi != MI_NONE && def_mi != m return false;
            if !mcid_has(mfn.instrs[m].opcode, MCID.FoldableAsLoad) return false;
            def_mi = m;
        } else if !(op.flags & MO_UNDEF) {
            if use_mi != MI_NONE && use_mi != m return false;
            if op.sub_reg return false;
            use_mi = m;
        }
    }
    if def_mi == MI_NONE || use_mi == MI_NONE return false;
    if !all_uses_available_at(def_mi, sl_get_instruction_index(use_mi)) return false;
    saw_store := true;
    if !mi_is_safe_to_move(def_mi, *saw_store) return false;
    ops: [..] u32; ops.allocator = temp;
    reads, writes := mi_reads_writes_virtual_register(use_mi, li.reg, *ops);
    if writes return false;
    fold_mi := tii_fold_memory_operand_load(use_mi, ops, def_mi);
    if fold_mi == MI_NONE return false;
    lis_replace_machine_instr_in_maps(use_mi, fold_mi);
    mi_erase(use_mi);
    ra_mi_add_register_dead(def_mi, li.reg, false);
    array_add(dead, def_mi);
    return true;
}

lre_use_is_kill :: (li: *Live_Interval, o: Mo) -> bool {
    idx := si_reg_slot(sl_get_instruction_index(mfn.operands[o].parent));
    return lq_is_kill(lr_query(li, idx));
}

ToShrink :: [..] Mreg;   // SetVector of intervals (by vreg), insertion ordered
to_shrink_insert :: (s: *ToShrink, r: Mreg) { for s.* if it == r return; array_add(s, r); }
to_shrink_remove :: (s: *ToShrink, r: Mreg) { for s.* if it == r { array_ordered_remove_by_index(s, it_index); return; } }

// eliminateDeadDef
lre_eliminate_dead_def :: (e: *Live_Range_Edit, m: Mi, to_shrink: *ToShrink) {
    idx := si_reg_slot(sl_get_instruction_index(m));
    opc := mfn.instrs[m].opcode;
    if opc == X86.INLINEASM || opc == X86.INLINEASM_BR return;
    saw_store := false;
    if !mi_is_safe_to_move(m, *saw_store) return;

    regs_to_erase: [..] Mreg; regs_to_erase.allocator = temp;
    reads_phys_regs := false;
    is_orig_def := false;
    dest: Mreg = 0;
    dest_sub: u32 = 0;
    if e.use_vrm && mi_num_operands(m) && mi_op(m, 0).kind == .REGISTER && (mi_op(m, 0).flags & MO_DEF) && mcid_num_defs(opc) == 1 {
        dest = mi_op(m, 0).reg;
        dest_sub = mi_op(m, 0).sub_reg;
        original := vrm_get_original(dest);
        orig_li := lis_get_interval(original);
        orig_vni := lr_get_vn_info_at(orig_li, idx);
        if orig_vni != VNI_NONE is_orig_def = si_is_same_instr(vni(orig_vni).def, idx);
    }
    has_live_vreg_uses := false;
    for k: 0..mi_num_operands(m)-1 {
        o := mi_op_id(m, k);
        op := mfn.operands[o];
        if op.kind != .REGISTER continue;
        r := op.reg;
        if !mreg_is_virtual(r) {
            if r && ra_mo_reads_reg(o) && !rci_is_reserved(r) reads_phys_regs = true;
            else if op.flags & MO_DEF lis_remove_phys_reg_def_at(r, idx);
            continue;
        }
        li := lis_get_interval(r);
        reads_v, _ := mi_reads_writes_virtual_register(m, r);
        if (reads_v && ((op.flags & MO_DEF) || opc == X86.COPY)) ||
           (ra_mo_reads_reg(o) && (mri_has_one_non_dbg_use(r) || lre_use_is_kill(li, o)))
            to_shrink_insert(to_shrink, r);
        else if ra_mo_reads_reg(o) has_live_vreg_uses = true;
        if op.flags & MO_DEF {
            if e.delegate != .NONE && lr_get_vn_info_at(li, idx) != VNI_NONE lre_delegate_will_shrink_virt_reg(e, r);
            lis_remove_vreg_def_at(li, idx);
            if !li.segments.count array_add(*regs_to_erase, r);
        }
    }

    if is_orig_def && e.use_dead_remats && !has_live_vreg_uses && tii_is_rematerializable(m) {
        new_li := lre_create_empty_interval_from(e, dest);
        v := lr_get_next_value(new_li, idx);
        lr_add_segment(new_li, .{idx, si_dead_slot(idx), v});
        lre_pop_back(e);
        array_add(*ga.dead_remats, m);
        mi_substitute_register(m, dest, new_li.reg, 0);
    } else if reads_phys_regs {
        mfn.instrs[m].opcode = X86.KILL;
        k := mi_num_operands(m);
        while k > 0 {
            op := mi_op(m, k - 1);
            if !(op.kind == .REGISTER && mreg_is_physical(op.reg)) mi_remove_operand(m, k - 1);
            k -= 1;
        }
        mfn.instrs[m].mem_ops.count = 0;
    } else {
        if e.delegate == .COALESCER && lre_coalescer_will_erase_instruction lre_coalescer_will_erase_instruction(m);
        lis_remove_machine_instr_from_maps(m);
        mi_erase(m);
    }

    for r: regs_to_erase {
        if lis_has_interval(r) && !ra_vreg_has_nodbg_refs(r) {
            to_shrink_remove(to_shrink, r);
            lre_erase_virt_reg(e, r);
        }
    }
}

lre_eliminate_dead_defs :: (e: *Live_Range_Edit, dead: *[..] Mi, regs_being_spilled: [] Mreg = .[]) {
    to_shrink: ToShrink; to_shrink.allocator = temp;
    while true {
        while dead.count lre_eliminate_dead_def(e, pop(dead), *to_shrink);
        if !to_shrink.count break;
        vreg := pop(*to_shrink);
        li := lis_get_interval(vreg);
        if lre_fold_as_load(e, li, dead) continue;
        if e.delegate != .NONE lre_delegate_will_shrink_virt_reg(e, vreg);
        if !lis_shrink_to_uses(li, dead) continue;
        if contains_reg(regs_being_spilled, vreg) continue;
        lr_renumber_values(li);
        split_lis: [..] *Live_Interval; split_lis.allocator = temp;
        lre_begin(e);
        lis_split_separate_components(li, *split_lis);
        lre_end(e);
        original := ifx e.use_vrm then vrm_get_original(vreg) else 0;
        for s: split_lis {
            if original != vreg && original != 0 vrm_set_is_split_from_reg(s.reg, original);
            if e.delegate != .NONE lre_delegate_did_clone_virt_reg(e, s.reg, vreg);
        }
    }
}

// calculateRegClassAndHint
lre_calculate_reg_class_and_hint :: (e: *Live_Range_Edit) {
    for i: 0..lre_size(e)-1 {
        r := lre_get(e, i);
        mri_recompute_reg_class(r);
        calculate_spill_weight_and_hint(r);
    }
}

// MachineRegisterInfo::recomputeRegClass: mri_recompute_reg_class (ra_coalescer.jai)

// MachineInstr::getRegClassConstraintEffect for one operand: `rc` narrowed by the operand's constraint
// (getRegClassConstraint = the MCInstrDesc operand class for explicit operands); -1 = nullptr
mi_reg_class_constraint_effect :: (m: Mi, k: u32, rc: u32, sub: u16) -> s32 {
    opc := mfn.instrs[m].opcode;
    if opc == X86.INLINEASM || opc == X86.INLINEASM_BR return -1;   // InlineAsm constraints: not handled -> no inflation
    op_rc: s32 = -1;
    if k < mcid_num_operands(opc) op_rc = mcid_op_reg_class(opc, k, 0);
    if sub {
        if op_rc >= 0 return x86_rc_matching_super_reg_class(rc, cast(u32) op_rc, sub);
        return x86_rc_sub_class_with_sub_reg(rc, sub);
    }
    if op_rc >= 0 return x86_rc_common_sub_class(rc, cast(u32) op_rc);
    return cast(s32) rc;
}

// TargetRegisterInfo::getMatchingSuperRegClass(A, B, Idx): a sub-class of A whose Idx sub-registers are in B
x86_rc_matching_super_reg_class :: (a: u32, b: u32, idx: u32) -> s32 {
    off := X86_REG_CLASSES[b].super_reg_idx_off;
    k := 0;
    while X86_RC_SUPER_REG_IDX_SEQS[off + k] != 0 {
        if X86_RC_SUPER_REG_IDX_SEQS[off + k] == idx {
            mb := X86_REG_CLASSES[b].sub_class_mask_off + cast(u32) ((k + 1) * X86_RC_WORDS);
            ma := X86_REG_CLASSES[a].sub_class_mask_off;
            for w: 0..X86_RC_WORDS - 1 {
                common := X86_RC_SUB_CLASS_MASKS[mb + w] & X86_RC_SUB_CLASS_MASKS[ma + w];
                if common {
                    j: u32 = 0;
                    while !((common >> j) & 1) j += 1;
                    return cast(s32) (w * 32 + j);
                }
            }
            return -1;
        }
        k += 1;
    }
    return -1;
}

// X86RegisterInfo::getLargestLegalSuperClass: x86_largest_legal_super_class (ra_coalescer.jai)
