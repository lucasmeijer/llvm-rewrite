// SSA machine passes of llc -O1+ (DESIGN.md "Backend / SSA machine passes"): shared helpers, then
// DeadMachineInstructionElim and OptimizePHIs.
// Ported from llvm/lib/CodeGen/DeadMachineInstructionElim.cpp, llvm/lib/CodeGen/OptimizePHIs.cpp,
// MachineRegisterInfo.cpp (constrainRegClass, clearKillFlags), llvm/ADT/PostOrderIterator.h.

// ---------------------------------------------------------------- helpers

// post_order(&MF): iterative DFS from the entry block, successors in order, a block is emitted when all its
// successors are done (po_iterator)
ms_post_order :: () -> [..] Mbb {
    out: [..] Mbb; out.allocator = temp;
    if mfn.first_block == MI_NONE return out;
    visited: [..] bool; visited.allocator = temp;
    array_resize(*visited, mfn.blocks.count);
    Frame :: struct { b: Mbb; next: s64; }
    stack: [..] Frame; stack.allocator = temp;
    visited[mfn.first_block] = true;
    array_add(*stack, .{mfn.first_block, 0});
    while stack.count {
        top := *stack[stack.count - 1];
        succs := mfn.blocks[top.b].succs;
        if top.next < succs.count {
            s := succs[top.next];
            top.next += 1;
            if !visited[s] { visited[s] = true; array_add(*stack, .{s, 0}); }
            continue;
        }
        array_add(*out, top.b);
        stack.count -= 1;
    }
    return out;
}

ms_rpo :: () -> [..] Mbb {
    po := ms_post_order();
    out: [..] Mbb; out.allocator = temp;
    array_reserve(*out, po.count);
    for < po array_add(*out, it);
    return out;
}

// MachineRegisterInfo::constrainRegClass(Reg, RC, MinNumRegs); false where LLVM returns nullptr
mri_constrain_reg_class :: (r: Mreg, rc: u32, min_num_regs: u32 = 0) -> bool {
    old := mri_reg_class(r);
    if old == rc return true;
    common := x86_rc_common_sub_class(old, rc);
    if common < 0 return false;
    if cast(u32) common == old return true;
    if x86_rc_num_regs(cast(u32) common) < min_num_regs return false;
    mri_set_reg_class(r, cast(u32) common);
    return true;
}

// MachineRegisterInfo::clearKillFlags
mri_clear_kill_flags :: (r: Mreg) {
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) op.flags &= ~MO_KILL;
        o = op.reg_next;
    }
}

// MachineRegisterInfo::getVRegDef (null when the register has no def or several)
mri_get_vreg_def :: (r: Mreg) -> Mi {
    if !mreg_is_virtual(r) return MI_NONE;
    return mri_vreg_def(r);
}

// ---------------------------------------------------------------- DeadMachineInstructionElim

ms_dead_mi_elim_run :: () -> bool {
    need_another := false;
    any := ms_dead_mi_eliminate(*need_another);
    while need_another ms_dead_mi_eliminate(*need_another);
    return any;
}

ms_dead_mi_eliminate :: (need_another: *bool) -> bool {
    any := false;
    needs_processing: [..] Mbb; needs_processing.allocator = temp;
    live: Live_Reg_Units;
    for b: ms_post_order() {
        // LivePhysRegs is never cleared between blocks in LLVM (addLiveOuts adds to what is there): same here
        lru_add_live_outs(*live, b);
        array_unordered_remove_by_value(*needs_processing, b);
        i := mfn.blocks[b].last;
        while i != MI_NONE {
            prev := mfn.instrs[i].prev;
            if mi_is_debug_instr(i) { i = prev; continue; }
            if mi_is_dead(i, *live) {
                if mi_is_phi(i) for p: mfn.blocks[b].preds array_add_if_unique(*needs_processing, p);
                mi_erase(i);
                any = true;
                i = prev;
                continue;
            }
            lru_step_backward(*live, i);
            i = prev;
        }
    }
    need_another.* = needs_processing.count != 0;
    return any;
}

// ---------------------------------------------------------------- OptimizePHIs

ms_opt_phis_run :: () -> bool {
    changed := false;
    b := mfn.first_block;
    while b != MI_NONE { changed |= ms_opt_phis_bb(b); b = mfn.blocks[b].next; }
    return changed;
}

ms_is_single_value_phi_cycle :: (i: Mi, single: *Mreg, in_cycle: *[..] Mi) -> bool {
    dst := mi_op(i, 0).reg;
    for in_cycle.* if it == i return true;
    array_add(in_cycle, i);
    if in_cycle.count == 16 return false;
    k := 1;
    while k < mi_num_operands(i) {
        src := mi_op(i, k).reg;
        k += 2;
        if src == dst continue;
        src_mi := mri_get_vreg_def(src);
        if src_mi != MI_NONE && mi_is_copy(src_mi) && !mi_op(src_mi, 0).sub_reg && !mi_op(src_mi, 1).sub_reg &&
           mreg_is_virtual(mi_op(src_mi, 1).reg) {
            src = mi_op(src_mi, 1).reg;
            src_mi = mri_get_vreg_def(src);
        }
        if src_mi == MI_NONE return false;
        if mi_is_phi(src_mi) {
            if !ms_is_single_value_phi_cycle(src_mi, single, in_cycle) return false;
        } else {
            if single.* && single.* != src return false;
            single.* = src;
        }
    }
    return true;
}

ms_is_dead_phi_cycle :: (i: Mi, in_cycle: *[..] Mi) -> bool {
    dst := mi_op(i, 0).reg;
    for in_cycle.* if it == i return true;
    array_add(in_cycle, i);
    if in_cycle.count == 16 return false;
    for u: ra_vreg_use_nodbg_instrs(dst) {
        if !mi_is_phi(u) || !ms_is_dead_phi_cycle(u, in_cycle) return false;
    }
    return true;
}

ms_opt_phis_bb :: (b: Mbb) -> bool {
    changed := false;
    in_cycle: [..] Mi; in_cycle.allocator = temp;
    ii := mfn.blocks[b].first;
    while ii != MI_NONE {
        i := ii;
        ii = mfn.instrs[i].next;
        if !mi_is_phi(i) break;
        single: Mreg = 0;
        in_cycle.count = 0;
        if ms_is_single_value_phi_cycle(i, *single, *in_cycle) && single {
            old := mi_op(i, 0).reg;
            if !mri_constrain_reg_class(single, mri_reg_class(old)) continue;
            mri_replace_reg_with(old, single);
            mi_erase(i);
            mri_clear_kill_flags(single);
            changed = true;
            continue;
        }
        in_cycle.count = 0;
        if ms_is_dead_phi_cycle(i, *in_cycle) {
            for p: in_cycle {
                if ii == p ii = mfn.instrs[ii].next;
                mi_erase(p);
            }
            changed = true;
        }
    }
    return changed;
}
