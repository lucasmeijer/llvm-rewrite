// PeepholeOptimizer (llc -O1+ "peephole-opt").
// Ported from llvm/lib/CodeGen/PeepholeOptimizer.cpp (PeepholeOptimizer::run and the per-instruction
// optimizations), with the X86InstrInfo hooks in ms_tii.jai.
// Copy rewriting (ValueTracker): ms_copy_rewrite.jai. Load folding: ms_fold.jai. optimizeSelect / optimizeCondBranch are no-ops on X86.

Ms_Peephole :: struct {
    local_mis: [..] u32;                  // LocalMIs: instructions already seen in this block (by Mi; == local_gen)
    local_gen: u32;                       // bumped per block (clearing the set is O(1))
    imm_def_regs: [..] Mreg;              // ImmDefRegs
    imm_def_mis: Table(Mreg, Mi);         // ImmDefMIs
    fold_as_load_def_candidates: [..] Mreg;
    na_phys_to_virt: Table(Mreg, Mi);     // NAPhysToVirtMIs
    copy_src_mis: Table(u64, Mi);         // CopySrcMIs keyed by (reg << 16 | subreg)
}

ms_peephole_run :: () -> bool {
    st: Ms_Peephole;
    st.local_mis.allocator = temp; st.imm_def_regs.allocator = temp; st.fold_as_load_def_candidates.allocator = temp;
    st.imm_def_mis.allocator = temp; st.na_phys_to_virt.allocator = temp; st.copy_src_mis.allocator = temp;
    changed := false;
    mca_scope_begin(); mdt_compute(); mloop_compute(); mca_scope_end();
    b := mfn.first_block;
    while b != MI_NONE {
        changed |= ms_peephole_block(*st, b);
        b = mfn.blocks[b].next;
    }
    return changed;
}

ms_pp_local :: (st: *Ms_Peephole, i: Mi) -> bool { return i < cast(u32) st.local_mis.count && st.local_mis[i] == st.local_gen; }
ms_pp_set_local :: (st: *Ms_Peephole, i: Mi, v: bool) {
    if i >= cast(u32) st.local_mis.count {
        if !v return;
        old := st.local_mis.count;
        array_resize(*st.local_mis, mfn.instrs.count + 64);
        for k: old..st.local_mis.count-1 st.local_mis[k] = 0;
    }
    st.local_mis[i] = ifx v then st.local_gen else 0;
}

// MachineRegisterInfo::isConstantPhysReg
mri_is_constant_phys_reg :: (r: Mreg) -> bool {
    if !mreg_is_physical(r) return false;
    if x86_reg_is_constant(r) return true;
    for a: x86_reg_aliases(r) {
        h := mri_reg_list_head(a);
        if h != MI_NONE && (mfn.operands[h].flags & MO_DEF) return false;   // defs are at the front
        if ms_is_allocatable_phys(a) return false;
    }
    return true;
}

// isNAPhysCopy: a physical register that is not allocatable (MRI::isAllocatable: in an allocatable class and not
// reserved)
ms_pp_is_na_phys :: (r: Mreg) -> bool {
    if !mreg_is_physical(r) return false;
    return !ms_is_allocatable_phys(r);
}
ms_allocatable_cache: [..] u8;   // 0 = unknown, 1 = no, 2 = yes
ms_is_allocatable_phys :: (r: Mreg) -> bool {
    if !ms_allocatable_cache.count array_resize(*ms_allocatable_cache, X86.NUM_TARGET_REGS);
    c := ms_allocatable_cache[r];
    if c return c == 2;
    // MachineRegisterInfo::isAllocatable: TRI->isInAllocatableClass(Reg) && !isReserved(Reg)
    ok := false;
    for rc: 0..X86.NUM_REG_CLASSES-1 if x86_rc_is_allocatable(cast(u32) rc) && x86_rc_contains(cast(u32) rc, r) { ok = true; break; }
    ok = ok && !mri_is_reserved(r);
    ms_allocatable_cache[r] = ifx ok then cast(u8) 2 else 1;
    return ok;
}

ms_peephole_block :: (st: *Ms_Peephole, b: Mbb) -> bool {
    changed := false;
    seen_move_imm := false;
    st.local_gen += 1;
    st.imm_def_regs.count = 0;
    if st.imm_def_mis.count table_reset(*st.imm_def_mis);
    st.fold_as_load_def_candidates.count = 0;
    if st.na_phys_to_virt.count table_reset(*st.na_phys_to_virt);
    if st.copy_src_mis.count table_reset(*st.copy_src_mis);

    is_loop_header := mloop_is_header(b);
    ii := mfn.blocks[b].first;
    while ii != MI_NONE {
        i := ii;
        ii = mfn.instrs[ii].next;
        ms_pp_set_local(st, i, true);
        if mi_is_debug_instr(i) continue;
        if mi_is_position(i) continue;
        if is_loop_header && mi_is_phi(i) {
            if ms_pp_optimize_recurrence(i) { changed = true; continue; }
        }

        if !mi_is_copy(i) {
            for k: 0..mi_num_operands(i)-1 {
                op := mi_op(i, k);
                if op.kind == .REGISTER {
                    if (op.flags & MO_DEF) && ms_pp_is_na_phys(op.reg) table_remove(*st.na_phys_to_virt, op.reg);
                } else if op.kind == .REGISTER_MASK {
                    mask := mfn.reg_masks[op.index];
                    to_remove: [..] Mreg; to_remove.allocator = temp;
                    for v, r: st.na_phys_to_virt if !((mask[r / 32] >> (r % 32)) & 1) array_add(*to_remove, r);
                    for to_remove table_remove(*st.na_phys_to_virt, it);
                }
            }
        }
        if mi_is_implicit_def(i) || mi_opc(i) == X86.KILL continue;
        if mi_is_inline_asm(i) || mi_has_unmodeled_side_effects(i) table_reset(*st.na_phys_to_virt);

        if mcid_has(mi_opc(i), MCID.Compare) && ms_pp_optimize_cmp_instr(st, i) { changed = true; continue; }

        if ms_is_uncoalescable_copy(i) {
            new_copies: [..] Mi; new_copies.allocator = temp;
            if ms_optimize_uncoalescable_copy(i, *new_copies) {
                for new_copies ms_pp_set_local(st, it, true);
                ms_pp_set_local(st, i, false);
                changed = true;
                continue;
            }
        }
        // optimizeSelect / optimizeCondBranch: no-ops on X86
        if ms_is_coalescable_copy(i) && ms_optimize_coalescable_copy(i) { changed = true; continue; }

        if mi_is_copy(i) && (ms_pp_fold_redundant_copy(st, i) || ms_pp_fold_redundant_na_phys_copy(st, i)) {
            ms_pp_set_local(st, i, false);
            mi_erase(i);
            changed = true;
            continue;
        }

        if ms_pp_is_move_immediate(st, i) {
            seen_move_imm = true;
        } else {
            changed |= ms_pp_optimize_ext_instr(st, i, b);
            ii = mfn.instrs[i].next;
            if seen_move_imm {
                deleted := false;
                changed |= ms_pp_fold_immediate(st, i, *deleted);
                if deleted { ms_pp_set_local(st, i, false); continue; }
            }
        }

        cur := i;
        if !ms_pp_is_load_foldable(st, cur) && st.fold_as_load_def_candidates.count {
            num_defs := cast(s64) mcid_num_defs(mi_opc(cur));
            k := num_defs;
            while k < mi_num_operands(cur) {
                defer k += 1;
                op := mi_op(cur, k);
                if op.kind != .REGISTER continue;
                r := op.reg;
                if array_find(st.fold_as_load_def_candidates, r) {
                    fold_mi := ms_pp_fold_load_into(st, cur, r);
                    if fold_mi != MI_NONE {
                        array_unordered_remove_by_value(*st.fold_as_load_def_candidates, r);
                        changed = true;
                        cur = fold_mi;
                    }
                }
            }
        }
        if mi_is_load_fold_barrier(cur) st.fold_as_load_def_candidates.count = 0;
    }
    return changed;
}

ms_pp_optimize_cmp_instr :: (st: *Ms_Peephole, i: Mi) -> bool {
    ci: Cmp_Info;
    if !tii_analyze_compare(i, *ci) || mreg_is_physical(ci.src) || mreg_is_physical(ci.src2) return false;
    if !tii_optimize_compare_instr(i, ci) return false;
    ms_pp_set_local(st, i, false);
    // the eliminated compare may have been the extra use preventing a load from being folded
    if mreg_is_virtual(ci.src) && ra_vreg_use_nodbg_instrs(ci.src).count == 1 {
        flag_producer := ra_vreg_use_nodbg_instrs(ci.src)[0];
        load_mi := mri_get_vreg_def(ci.src);
        if ms_pp_local(st, flag_producer) && load_mi != MI_NONE && mcid_has(mi_opc(load_mi), MCID.FoldableAsLoad) &&
           mi_may_load(load_mi) && ms_pp_local(st, load_mi) {
            ok := true;
            x := mfn.instrs[load_mi].next;
            while x != flag_producer && x != MI_NONE { if mi_is_load_fold_barrier(x) { ok = false; break; } x = mfn.instrs[x].next; }
            if ok ms_pp_fold_load_into(st, flag_producer, ci.src);
        }
    }
    return true;
}

// getCopySrc + foldRedundantCopy
ms_pp_fold_redundant_copy :: (st: *Ms_Peephole, i: Mi) -> bool {
    src := mi_op(i, 1);
    if !mreg_is_virtual(src.reg) && !mri_is_constant_phys_reg(src.reg) return false;   // getCopySrc
    dst := mi_op(i, 0).reg;
    if !mreg_is_virtual(dst) return false;
    key := (cast(u64) src.reg << 16) | src.sub_reg;
    found, prev := table_find(*st.copy_src_mis, key);
    // the MachineFunction::Delegate drops entries whose COPY was erased or changed (deleteChangedCopy)
    if found && (mfn.instrs[prev].erased || !mi_is_copy(prev) || mi_op(prev, 1).reg != src.reg) found = false;
    if !found { table_set(*st.copy_src_mis, key, i); return false; }
    prev_dst := mi_op(prev, 0).reg;
    if mri_reg_class(dst) != mri_reg_class(prev_dst) return false;
    mri_replace_reg_with(dst, prev_dst);
    mri_clear_kill_flags(prev_dst);
    return true;
}

ms_pp_fold_redundant_na_phys_copy :: (st: *Ms_Peephole, i: Mi) -> bool {
    dst := mi_op(i, 0).reg;
    src := mi_op(i, 1).reg;
    if ms_pp_is_na_phys(src) && mreg_is_virtual(dst) {
        if !table_find_pointer(*st.na_phys_to_virt, src) table_add(*st.na_phys_to_virt, src, i);
        return false;
    }
    if !(mreg_is_virtual(src) && ms_pp_is_na_phys(dst)) return false;
    found, prev := table_find(*st.na_phys_to_virt, dst);
    if !found return false;
    if mi_op(prev, 0).reg == src return true;
    table_remove(*st.na_phys_to_virt, dst);
    return false;
}

ms_pp_is_move_immediate :: (st: *Ms_Peephole, i: Mi) -> bool {
    o := mi_opc(i);
    if mcid_num_defs(o) != 1 || mi_op(i, 0).kind != .REGISTER return false;
    r := mi_op(i, 0).reg;
    if !mreg_is_virtual(r) return false;
    imm: s64;
    if !mi_is_move_imm(i) && !tii_get_const_val_defined_in_reg(i, r, *imm) return false;
    found := table_find_pointer(*st.imm_def_mis, r);
    if !found table_add(*st.imm_def_mis, r, i);
    array_add_if_unique(*st.imm_def_regs, r);
    return true;
}

ms_pp_fold_immediate :: (st: *Ms_Peephole, i: Mi, deleted: *bool) -> bool {
    deleted.* = false;
    n := cast(s64) mcid_num_operands(mi_opc(i));
    for k: 0..n-1 {
        if k >= mi_num_operands(i) break;
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_DEF) continue;
        r := op.reg;
        if !mreg_is_virtual(r) continue;
        if !array_find(st.imm_def_regs, r) continue;
        found, def := table_find(*st.imm_def_mis, r);
        if !found ra_fatal("peephole: couldn't find immediate definition");
        if tii_fold_immediate(i, def, r) {
            if mri_get_vreg_def(r) != MI_NONE && mi_is_identical_to(i, def, .IGNORE_VREG_DEFS) {
                dst := mi_op(i, 0).reg;
                if mreg_is_virtual(dst) && mri_reg_class(dst) == mri_reg_class(r) {
                    mri_replace_reg_with(dst, r);
                    mri_clear_kill_flags(r);
                    mi_erase(i);
                    deleted.* = true;
                }
            }
            return true;
        }
    }
    return false;
}

// PeepholeOptimizer::optimizeExtInstr (Aggressive = false: no DominatorTree)
ms_pp_optimize_ext_instr :: (st: *Ms_Peephole, i: Mi, b: Mbb) -> bool {
    src, dst: Mreg; sub_idx: u32;
    if !tii_is_coalescable_ext_instr(i, *src, *dst, *sub_idx) return false;
    if mreg_is_physical(dst) || mreg_is_physical(src) return false;
    if mri_has_one_non_dbg_use(src) return false;
    dst_rc := x86_rc_sub_class_with_sub_reg(mri_reg_class(dst), sub_idx);
    if dst_rc < 0 return false;
    use_src_sub_idx := x86_rc_sub_class_with_sub_reg(mri_reg_class(src), sub_idx) >= 0;

    reached: [..] Mbb; reached.allocator = temp;
    for u: ra_vreg_use_nodbg_instrs(dst) array_add_if_unique(*reached, mfn.instrs[u].parent);

    uses: [..] Mo; uses.allocator = temp;
    for o: ra_vreg_use_nodbg_operands(src) {
        use_mi := mfn.operands[o].parent;
        if use_mi == i continue;
        if mi_is_phi(use_mi) continue;   // ExtendLife = false (only matters with Aggressive)
        if use_src_sub_idx && mfn.operands[o].sub_reg != sub_idx continue;
        if mi_opc(use_mi) == X86.SUBREG_TO_REG continue;
        use_mbb := mfn.instrs[use_mi].parent;
        if use_mbb == b {
            if !ms_pp_local(st, use_mi) array_add(*uses, o);
        } else if array_find(reached, use_mbb) {
            array_add(*uses, o);
        } else {
            break;   // ExtendLife = false; not Aggressive, so no extended uses
        }
    }

    changed := false;
    if uses.count {
        phi_bbs: [..] Mbb; phi_bbs.allocator = temp;
        for u: ra_vreg_use_nodbg_instrs(dst) if mi_is_phi(u) array_add_if_unique(*phi_bbs, mfn.instrs[u].parent);
        rc := mri_reg_class(src);
        for o: uses {
            use_mi := mfn.operands[o].parent;
            use_mbb := mfn.instrs[use_mi].parent;
            if array_find(phi_bbs, use_mbb) continue;
            if !changed {
                mri_clear_kill_flags(dst);
                mri_constrain_reg_class(dst, cast(u32) dst_rc);
            }
            if use_src_sub_idx rc = mri_reg_class(mi_op(use_mi, 0).reg);
            new_vr := mri_create_vreg(rc);
            c := mi_build(use_mbb, use_mi, X86.COPY, mfn.instrs[use_mi].debug_loc);
            mi_add_reg(c, new_vr, MO_DEF);
            mi_add_reg(c, dst, 0, cast(u16) sub_idx);
            if use_src_sub_idx mfn.operands[o].sub_reg = 0;
            mo_set_reg(o, new_vr);
            changed = true;
        }
    }
    return changed;
}

// ---------------------------------------------------------------- optimizeRecurrence
MS_MAX_RECURRENCE_CHAIN :: 3;   // -recurrence-chain-limit
Ms_Recurrence_Instr :: struct { i: Mi; idx1: s64 = -1; idx2: s64 = -1; }

// MachineInstr::isRegTiedToUseOperand(DefOpIdx, &UseOpIdx)
mi_is_reg_tied_to_use_operand :: (i: Mi, def_idx: s64, use_idx: *s64) -> bool {
    op := mi_op(i, def_idx);
    if op.kind != .REGISTER || !(op.flags & MO_DEF) || !op.tied_to return false;
    use_idx.* = cast(s64) op.tied_to - 1;
    return true;
}

ms_pp_find_target_recurrence :: (reg: Mreg, targets: [] Mreg, rc: *[..] Ms_Recurrence_Instr) -> bool {
    if array_find(targets, reg) return true;
    if !mri_has_one_non_dbg_use(reg) return false;
    if rc.count >= MS_MAX_RECURRENCE_CHAIN return false;
    i := ra_vreg_use_nodbg_instrs(reg)[0];
    idx := mi_find_register_use_operand_idx(i, reg);
    if mcid_num_defs(mi_opc(i)) != 1 return false;
    def_op := mi_op(i, 0);
    if def_op.kind != .REGISTER || !mreg_is_virtual(def_op.reg) return false;
    tied_use: s64;
    if !mi_is_reg_tied_to_use_operand(i, 0, *tied_use) return false;
    if idx == tied_use {
        array_add(rc, .{i = i});
        return ms_pp_find_target_recurrence(def_op.reg, targets, rc);
    }
    comm_idx := TII_COMMUTE_ANY_OPERAND_INDEX;
    i1 := idx;
    if tii_find_commuted_op_indices(i, *i1, *comm_idx) && comm_idx == tied_use {
        array_add(rc, .{i, idx, comm_idx});
        return ms_pp_find_target_recurrence(mi_op(i, 0).reg, targets, rc);
    }
    return false;
}

ms_pp_optimize_recurrence :: (phi: Mi) -> bool {
    targets: [..] Mreg; targets.allocator = temp;
    k := 1;
    while k < mi_num_operands(phi) { array_add_if_unique(*targets, mi_op(phi, k).reg); k += 2; }
    changed := false;
    rc: [..] Ms_Recurrence_Instr; rc.allocator = temp;
    if ms_pp_find_target_recurrence(mi_op(phi, 0).reg, targets, *rc) {
        for rc if it.idx1 >= 0 {
            changed = true;
            tii_commute_instruction(it.i, it.idx1, it.idx2);
        }
    }
    return changed;
}

// isLoadFoldable
ms_pp_is_load_foldable :: (st: *Ms_Peephole, i: Mi) -> bool {
    if !mcid_has(mi_opc(i), MCID.FoldableAsLoad) || !mi_may_load(i) return false;
    if mcid_num_defs(mi_opc(i)) != 1 return false;
    r := mi_op(i, 0).reg;
    if mreg_is_virtual(r) && !mi_op(i, 0).sub_reg && ra_vreg_use_nodbg_instrs(r).count == 1 {
        array_add_if_unique(*st.fold_as_load_def_candidates, r);
        return true;
    }
    return false;
}

// foldLoadInto
ms_pp_fold_load_into :: (st: *Ms_Peephole, i: Mi, fold_reg: Mreg) -> Mi {
    def_mi: Mi;
    fold_mi := ms_optimize_load_instr(i, fold_reg, *def_mi);
    if fold_mi == MI_NONE return MI_NONE;
    ms_pp_set_local(st, i, false);
    ms_pp_set_local(st, def_mi, false);
    ms_pp_set_local(st, fold_mi, true);
    mi_erase(i);
    mi_erase(def_mi);
    return fold_mi;
}
