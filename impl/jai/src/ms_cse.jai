// MachineCSE (llc -O1+ "machine-cse"): dominator-tree scoped value numbering of MachineInstrs plus the simple PRE
// that hoists partially redundant computations into the nearest common dominator.
// Ported from llvm/lib/CodeGen/MachineCSE.cpp; MachineInstrExpressionTrait (MachineInstr.cpp) is the hash of
// ms_mi_expr_hash + mi_is_identical_to(.IGNORE_VREG_DEFS); TargetInstrInfo::duplicate is ms_duplicate_instr.

MS_CSE_LOOK_AHEAD_LIMIT :: 5;     // TargetInstrInfo::getMachineCSELookAheadLimit
MS_CSE_USES_THRESHOLD :: 1024;    // -csuses-threshold

Ms_Vnt_Entry :: struct { i: Mi; vn: u32; hash: u64; shadowed: s32; }   // shadowed: previous entry for the hash

Ms_Cse :: struct {
    // ScopedHashTable<MachineInstr*, unsigned>: entries in insertion order; the table maps a hash to its newest
    // entry, each entry links to the one it shadows; a scope remembers where its entries start
    entries: [..] Ms_Vnt_Entry;
    heads: Table(u64, s32);
    scope_starts: [..] s64;
    exps: [..] Mi;          // Exps
    curr_vn: u32;
    pre_map: [..] Ms_Pre_Entry;
    pre_ends: Table(u64, [2] s32);   // hash -> first and last pre_map entry with it (a linear scan was quadratic)
}
Ms_Pre_Entry :: struct { i: Mi; hash: u64; b: Mbb; next: s32 = -1; }   // next: the next entry with the same hash

// MachineInstrExpressionTrait::getHashValue (any hash consistent with isIdenticalTo(IgnoreVRegDefs) works: the
// order of equal-hash entries is what matters, not the value)
ms_mi_expr_hash :: (i: Mi) -> u64 {
    h: u64 = 0xcbf2_9ce4_8422_2325;
    mix :: (h: *u64, v: u64) { h.* = (h.* ^ v) * 0x100_0000_01b3; h.* ^= h.* >> 29; }
    mix(*h, mi_opc(i));
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && (op.flags & MO_DEF) && mreg_is_virtual(op.reg) continue;
        mix(*h, cast(u64) op.kind);
        mix(*h, op.target_flags);
        if op.kind == {
            case .REGISTER; mix(*h, op.reg); mix(*h, op.sub_reg); mix(*h, cast(u64) (op.flags & MO_DEF));
            case .IMMEDIATE; mix(*h, cast,no_check(u64) op.imm);
            case .EXTERNAL_SYMBOL; #through;
            case .MC_SYMBOL; for c: cast([] u8) op.sym mix(*h, c); mix(*h, cast,no_check(u64) op.imm);
            case .REGISTER_MASK; mix(*h, 7);
            case; mix(*h, cast,no_check(u64) op.index); mix(*h, cast,no_check(u64) op.imm); mix(*h, op.value);
        }
    }
    return h;
}

ms_vnt_lookup :: (st: *Ms_Cse, i: Mi) -> s32 {
    h := ms_mi_expr_hash(i);
    found, e := table_find(*st.heads, h);
    if !found return -1;
    while e >= 0 {
        ent := *st.entries[e];
        if ent.i != i && !mfn.instrs[ent.i].erased && mi_is_identical_to(ent.i, i, .IGNORE_VREG_DEFS) return e;
        e = ent.shadowed;
    }
    return -1;
}
ms_vnt_insert :: (st: *Ms_Cse, i: Mi, vn: u32) {
    h := ms_mi_expr_hash(i);
    found, prev := table_find(*st.heads, h);
    if !found prev = -1;
    array_add(*st.entries, .{i, vn, h, prev});
    table_set(*st.heads, h, cast(s32) (st.entries.count - 1));
}
ms_vnt_enter_scope :: (st: *Ms_Cse) { array_add(*st.scope_starts, st.entries.count); }
ms_vnt_exit_scope :: (st: *Ms_Cse) {
    start := st.scope_starts[st.scope_starts.count - 1];
    st.scope_starts.count -= 1;
    while st.entries.count > start {
        e := st.entries[st.entries.count - 1];
        if e.shadowed >= 0 table_set(*st.heads, e.hash, e.shadowed);
        else table_remove(*st.heads, e.hash);
        st.entries.count -= 1;
    }
}

ms_machine_cse_run :: () -> bool {
    st: Ms_Cse;
    st.entries.allocator = temp; st.scope_starts.allocator = temp; st.exps.allocator = temp; st.pre_map.allocator = temp; st.pre_ends.allocator = temp;
    st.heads.allocator = temp;
    mdt_compute();
    mbfi_compute();
    if mdt.root_node < 0 return false;
    changed_pre := ms_cse_perform_simple_pre(*st);
    changed_cse := ms_cse_perform_cse(*st);
    return changed_pre || changed_cse;
}

// PerformTrivialCopyPropagation
ms_cse_trivial_copy_propagation :: (i: Mi) -> bool {
    changed := false;
    k := 0;
    while k < mi_num_operands(i) {
        defer k += 1;
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_DEF) continue;
        r := op.reg;
        if !mreg_is_virtual(r) continue;
        only_one_use := mri_has_one_non_dbg_use(r);
        def := mri_get_vreg_def(r);
        if def == MI_NONE || !mi_is_copy(def) continue;
        src := mi_op(def, 1).reg;
        if !mreg_is_virtual(src) continue;
        if mi_op(def, 1).sub_reg continue;
        if !mri_constrain_reg_class(src, mri_reg_class(r)) continue;   // constrainRegAttrs
        mo_set_reg(mi_op_id(i, k), src);
        mri_clear_kill_flags(src);
        if only_one_use mi_erase(def);
        changed = true;
    }
    return changed;
}

ms_cse_is_phys_def_trivially_dead :: (reg: Mreg, from: Mi) -> bool {
    left := MS_CSE_LOOK_AHEAD_LIMIT;
    i := from;
    while left {
        while i != MI_NONE && mi_is_debug_instr(i) i = mfn.instrs[i].next;
        if i == MI_NONE return false;
        seen_def := false;
        for k: 0..mi_num_operands(i)-1 {
            op := mi_op(i, k);
            if op.kind == .REGISTER_MASK {
                mask := mfn.reg_masks[op.index];
                if !((mask[reg / 32] >> (reg % 32)) & 1) seen_def = true;
            }
            if op.kind != .REGISTER || !op.reg continue;
            if !mreg_is_physical(op.reg) || !x86_regs_overlap(op.reg, reg) continue;
            if !(op.flags & MO_DEF) return false;
            seen_def = true;
        }
        if seen_def return true;
        left -= 1;
        i = mfn.instrs[i].next;
    }
    return false;
}

Ms_Phys_Def :: struct { idx: s64; reg: Mreg; }

// hasLivePhysRegDefUses
ms_cse_has_live_phys_reg_def_uses :: (i: Mi, phys_refs: *[..] Mreg, phys_defs: *[..] Ms_Phys_Def, phys_use_def: *bool) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_DEF) || !op.reg || mreg_is_virtual(op.reg) continue;
        // isCallerPreservedOrConstPhysReg: X86 has no caller-preserved registers / ignorable uses
        if mri_is_constant_phys_reg(op.reg) continue;
        for a: x86_reg_aliases(op.reg) array_add_if_unique(phys_refs, cast(Mreg) a);
    }
    phys_use_def.* = false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) || !op.reg || mreg_is_virtual(op.reg) continue;
        if array_find(phys_refs.*, op.reg) phys_use_def.* = true;
        if !(op.flags & MO_DEAD) && !ms_cse_is_phys_def_trivially_dead(op.reg, mfn.instrs[i].next)
            array_add(phys_defs, .{k, op.reg});
    }
    for d: phys_defs.* for a: x86_reg_aliases(d.reg) array_add_if_unique(phys_refs, cast(Mreg) a);
    return phys_refs.count != 0;
}

// PhysRegDefsReach; cs_mi may be MI_NONE-terminated position: `cs_pos` is the instruction after which to start
ms_cse_phys_reg_defs_reach :: (cs_mi: Mi, cs_mbb: Mbb, i: Mi, phys_refs: [] Mreg, phys_defs: [] Ms_Phys_Def, non_local: *bool) -> bool {
    mbb_ := mfn.instrs[i].parent;
    cross := false;
    if cs_mbb != mbb_ {
        if mfn.blocks[mbb_].preds.count != 1 || mfn.blocks[mbb_].preds[0] != cs_mbb return false;
        for d: phys_defs if ms_is_allocatable_phys(d.reg) || mri_is_reserved(d.reg) return false;
        cross = true;
    }
    it := ifx cs_mi == MI_NONE then MI_NONE else mfn.instrs[cs_mi].next;
    cur_block := cs_mbb;
    left := MS_CSE_LOOK_AHEAD_LIMIT;
    while left {
        while it != i && it != MI_NONE && mi_is_debug_instr(it) it = mfn.instrs[it].next;
        if it == MI_NONE {
            if !cross ra_fatal("MachineCSE: reaching end-of-MBB without finding MI");
            cross = false;
            non_local.* = true;
            it = mfn.blocks[mbb_].first;
            cur_block = mbb_;
            continue;
        }
        if it == i return true;
        for k: 0..mi_num_operands(it)-1 {
            op := mi_op(it, k);
            if op.kind == .REGISTER_MASK return false;
            if op.kind != .REGISTER || !(op.flags & MO_DEF) || mreg_is_virtual(op.reg) continue;
            if array_find(phys_refs, op.reg) return false;
        }
        left -= 1;
        it = mfn.instrs[it].next;
    }
    return false;
}

ms_cse_is_candidate :: (i: Mi) -> bool {
    o := mi_opc(i);
    if mi_is_position(i) || mi_is_phi(i) || mi_is_implicit_def(i) || o == X86.KILL || mi_is_inline_asm(i) ||
       mi_is_debug_instr(i) || o == X86.JUMP_TABLE_DEBUG_INFO || o == X86.FAKE_USE return false;
    if mi_is_copy_like(i) return false;
    if mi_may_store(i) || mi_is_call(i) || mi_is_terminator(i) || mi_may_raise_fp_exception(i) ||
       mi_has_unmodeled_side_effects(i) return false;
    if mi_may_load(i) && !mi_is_dereferenceable_invariant_load(i) return false;
    if o == X86.LOAD_STACK_GUARD return false;
    return true;
}

ms_cse_is_profitable :: (cs_reg: Mreg, reg: Mreg, cs_bb: Mbb, i: Mi) -> bool {
    may_increase := true;
    if mreg_is_virtual(cs_reg) && mreg_is_virtual(reg) {
        may_increase = false;
        cs_uses := ra_vreg_use_nodbg_instrs(cs_reg);
        if cs_uses.count > MS_CSE_USES_THRESHOLD may_increase = true;
        if !may_increase for u: ra_vreg_use_nodbg_instrs(reg) if !array_find(cs_uses, u) { may_increase = true; break; }
    }
    if !may_increase return true;
    if mi_is_as_cheap_as_a_move_desc(i) {
        bb := mfn.instrs[i].parent;
        if cs_bb != bb && !mbb_is_successor(cs_bb, bb) return false;
    }
    has_vreg_use := false;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && !(op.flags & MO_DEF) && mreg_is_virtual(op.reg) { has_vreg_use = true; break; }
    }
    if !has_vreg_use {
        has_non_copy_use := false;
        for u: ra_vreg_use_nodbg_instrs(reg) if !mi_is_copy_like(u) { has_non_copy_use = true; break; }
        if !has_non_copy_use return false;
    }
    has_phi := false;
    for u: ra_vreg_use_nodbg_instrs(cs_reg) {
        has_phi |= mi_is_phi(u);
        if mfn.instrs[u].parent == mfn.instrs[i].parent return true;
    }
    return !has_phi;
}

// MachineInstr::getNumDefs: explicit defs + the description's implicit defs
mi_num_defs :: (i: Mi) -> s64 {
    n := 0;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) || (op.flags & MO_IMPLICIT) break;
        n += 1;
    }
    return n + mcid_implicit_defs(mi_opc(i)).count;
}

ms_cse_process_block :: (st: *Ms_Cse, b: Mbb) -> bool {
    changed := false;
    Pair :: struct { old: Mreg; new: Mreg; }
    pairs: [..] Pair; pairs.allocator = temp;
    implicit_defs_to_update: [..] s64; implicit_defs_to_update.allocator = temp;
    implicit_defs: [..] Mreg; implicit_defs.allocator = temp;
    ii := mfn.blocks[b].first;
    while ii != MI_NONE {
        i := ii;
        ii = mfn.instrs[i].next;
        if !ms_cse_is_candidate(i) continue;
        found_e := ms_vnt_lookup(st, i);
        if found_e < 0 {
            if ms_cse_trivial_copy_propagation(i) {
                changed = true;
                if mi_is_copy_like(i) continue;
                found_e = ms_vnt_lookup(st, i);
            }
        }
        commuted := false;
        if found_e < 0 && mcid_is_commutable(mi_opc(i)) {
            if tii_commute_instruction(i) {
                commuted = true;
                found_e = ms_vnt_lookup(st, i);
                if found_e < 0 tii_commute_instruction(i);
            }
        }
        cross_mbb_phys_def := false;
        phys_refs: [..] Mreg; phys_refs.allocator = temp;
        phys_defs: [..] Ms_Phys_Def; phys_defs.allocator = temp;
        phys_use_def := false;
        if found_e >= 0 && ms_cse_has_live_phys_reg_def_uses(i, *phys_refs, *phys_defs, *phys_use_def) {
            fe := found_e;
            found_e = -1;
            if !phys_use_def {
                cs_mi := st.exps[st.entries[fe].vn];
                if ms_cse_phys_reg_defs_reach(cs_mi, mfn.instrs[cs_mi].parent, i, phys_refs, phys_defs, *cross_mbb_phys_def)
                    found_e = fe;
            }
        }
        if found_e < 0 {
            ms_vnt_insert(st, i, st.curr_vn); st.curr_vn += 1;
            array_add(*st.exps, i);
            continue;
        }
        cs_mi := st.exps[st.entries[found_e].vn];
        if mi_is_convergent(i) && mfn.instrs[i].parent != mfn.instrs[cs_mi].parent {
            ms_vnt_insert(st, i, st.curr_vn); st.curr_vn += 1;
            array_add(*st.exps, i);
            continue;
        }
        do_cse := true;
        num_defs := mi_num_defs(i);
        k := 0;
        while num_defs && k < mi_num_operands(i) {
            defer k += 1;
            op := mi_op(i, k);
            if op.kind != .REGISTER || !(op.flags & MO_DEF) continue;
            old := op.reg;
            new := mi_op(cs_mi, k).reg;
            if (op.flags & MO_IMPLICIT) && !(op.flags & MO_DEAD) && (mi_op(cs_mi, k).flags & MO_DEAD)
                array_add(*implicit_defs_to_update, k);
            if (op.flags & MO_IMPLICIT) && !(op.flags & MO_DEAD) && old == new array_add(*implicit_defs, old);
            if old == new { num_defs -= 1; continue; }
            if !mreg_is_virtual(old) || !mreg_is_virtual(new) ra_fatal("MachineCSE: do not CSE physical register defs");
            if !ms_cse_is_profitable(new, old, mfn.instrs[cs_mi].parent, i) { do_cse = false; break; }
            if !mri_constrain_reg_class(new, mri_reg_class(old)) { do_cse = false; break; }
            array_add(*pairs, .{old, new});
            num_defs -= 1;
        }
        if do_cse {
            for p: pairs {
                def := mri_vreg_def(p.new);
                for kk: 0..mi_num_operands(def)-1 {
                    o := mi_op(def, kk);
                    if o.kind == .REGISTER && (o.flags & MO_DEF) && o.reg == p.new o.flags &= ~MO_DEAD;
                }
                mri_replace_reg_with(p.old, p.new);
                mri_clear_kill_flags(p.new);
            }
            for implicit_defs_to_update mi_op(cs_mi, it).flags &= ~MO_DEAD;
            for d: phys_defs if !(mi_op(i, d.idx).flags & MO_DEAD) mi_op(cs_mi, d.idx).flags &= ~MO_DEAD;
            if mfn.instrs[cs_mi].parent == mfn.instrs[i].parent {
                x := cs_mi;
                while x != i {
                    for r: implicit_defs {
                        for kk: 0..mi_num_operands(x)-1 {
                            o := mi_op(x, kk);
                            if o.kind == .REGISTER && !(o.flags & MO_DEF) && (o.flags & MO_KILL) && mreg_is_physical(o.reg) &&
                               x86_is_sub_register_eq(o.reg, r) { o.flags &= ~MO_KILL; break; }
                        }
                    }
                    x = mfn.instrs[x].next;
                }
            } else {
                for r: implicit_defs ms_clear_phys_kill_flags(r);
            }
            if cross_mbb_phys_def {
                while phys_defs.count {
                    d := phys_defs[phys_defs.count - 1];
                    phys_defs.count -= 1;
                    if !mbb_is_live_in(b, d.reg) mbb_add_live_in(b, d.reg);
                }
            }
            mi_erase(i);
            changed = true;
        } else {
            ms_vnt_insert(st, i, st.curr_vn); st.curr_vn += 1;
            array_add(*st.exps, i);
        }
        pairs.count = 0;
        implicit_defs_to_update.count = 0;
        implicit_defs.count = 0;
    }
    return changed;
}

// MachineRegisterInfo::clearKillFlags for a physical register
ms_clear_phys_kill_flags :: (r: Mreg) {
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) op.flags &= ~MO_KILL;
        o = op.reg_next;
    }
}

ms_cse_perform_cse :: (st: *Ms_Cse) -> bool {
    st.curr_vn = 0;
    // DFS over the dominator tree: the visit order and the number of open children per node
    scopes: [..] Mbb; scopes.allocator = temp;
    open_children: [..] s32; open_children.allocator = temp;
    array_resize(*open_children, mfn.blocks.count);
    work: [..] Mbb; work.allocator = temp;
    array_add(*work, mdt.nodes[mdt.root_node].block);
    while work.count {
        n := work[work.count - 1];
        work.count -= 1;
        array_add(*scopes, n);
        before := work.count;
        for c: mdt_children(*mdt, n) array_add(*work, c);
        open_children[n] = cast(s32) (work.count - before);
    }
    changed := false;
    for b: scopes {
        ms_vnt_enter_scope(st);
        changed |= ms_cse_process_block(st, b);
        // ExitScopeIfDone
        if open_children[b] continue;
        ms_vnt_exit_scope(st);
        node := b;
        while true {
            parent := mdt_idom_block(*mdt, node);
            if parent == MI_NONE break;
            open_children[parent] -= 1;
            if open_children[parent] != 0 break;
            ms_vnt_exit_scope(st);
            node = parent;
        }
    }
    return changed;
}

// ---------------------------------------------------------------- simple PRE

ms_cse_is_pre_candidate :: (i: Mi, phys_refs: *[..] Mreg) -> bool {
    if !ms_cse_is_candidate(i) || mi_is_not_duplicable(i) || mi_may_load(i) || mi_is_as_cheap_as_a_move_desc(i) ||
       mi_num_defs(i) != 1 || mcid_num_defs(mi_opc(i)) != 1 return false;
    // getNumExplicitDefs == 1 (checked through the description; variadic defs do not occur here)
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && !mreg_is_virtual(op.reg) {
            if op.flags & MO_DEF return false;
            array_add_if_unique(phys_refs, op.reg);
        }
    }
    return true;
}

ms_cse_is_profitable_to_hoist_into :: (cand: Mbb, b: Mbb, b1: Mbb) -> bool {
    if fn_has_fn_attr(mfn.ir_func, .MinSize) return true;
    return mbfi_get_block_freq(cand) <= mbfi_get_block_freq(b) + mbfi_get_block_freq(b1);
}

// TargetInstrInfo::duplicate (CloneMachineInstrBundle for an unbundled instruction) inserted before `before`
ms_duplicate_instr :: (b: Mbb, before: Mi, orig: Mi) -> Mi {
    n := mi_create(mi_opc(orig), mfn.instrs[orig].debug_loc);
    mfn.instrs[n].flags = mfn.instrs[orig].flags;
    for k: 0..mi_num_operands(orig)-1 {
        op := mfn.operands[mi_op_id(orig, k)];
        // keep the operand order exactly: mi_add_operand moves explicit operands before implicit ones, which the
        // original already respects
        mi_add_operand(n, op);
    }
    for k: 0..mi_num_operands(orig)-1 mi_op(n, k).tied_to = mi_op(orig, k).tied_to;
    for k: 0..mi_num_operands(orig)-1 {
        // mi_add_operand set flags from the description (early clobber): take the original's exactly
        mi_op(n, k).flags = mi_op(orig, k).flags;
    }
    for mfn.instrs[orig].mem_ops array_add(*mfn.instrs[n].mem_ops, it);
    mbb_insert(b, before, n);
    return n;
}

ms_cse_process_block_pre :: (st: *Ms_Cse, b: Mbb) -> bool {
    changed := false;
    ii := mfn.blocks[b].first;
    while ii != MI_NONE {
        i := ii;
        ii = mfn.instrs[i].next;
        phys_refs: [..] Mreg; phys_refs.allocator = temp;
        if !ms_cse_is_pre_candidate(i, *phys_refs) continue;
        // PREMap.try_emplace(&MI, MBB): keyed by expression (MachineInstrExpressionTrait)
        h := ms_mi_expr_hash(i);
        pe := -1;
        ends, new_hash := find_or_add(*st.pre_ends, h);
        if !new_hash {
            e := ends.*[0];   // the entries with this hash, in insertion order
            while e >= 0 {
                it := *st.pre_map[e];
                if it.i != i && !mfn.instrs[it.i].erased && mi_is_identical_to(it.i, i, .IGNORE_VREG_DEFS) { pe = e; break; }
                e = it.next;
            }
        }
        if pe < 0 {
            k := cast(s32) st.pre_map.count;
            array_add(*st.pre_map, .{i, h, b, -1});
            if new_hash ends.*[0] = k; else st.pre_map[ends.*[1]].next = k;
            ends.*[1] = k;
            continue;
        }
        b1 := st.pre_map[pe].b;
        cmbb := mdt_find_nca(b, b1);
        if !mbb_is_legal_to_hoist_into(cmbb) continue;
        if !ms_cse_is_profitable_to_hoist_into(cmbb, b, b1) continue;
        if cmbb != b1 {
            bb := mfn.blocks[b].ir_block; bb1 := mfn.blocks[b1].ir_block;
            if bb != NONE && bb1 != NONE && (is_potentially_reachable_block(bb1, bb, null) || is_potentially_reachable_block(bb, bb1, null)) {
                if mi_is_convergent(i) && cmbb != b continue;
                if phys_refs.count {
                    non_local := false;
                    term := mbb_first_terminator(cmbb);
                    // PhysRegDefsReach(&*CMBB->getFirstTerminator(), &MI, ...): the scan starts after the terminator
                    if term == MI_NONE continue;   // (LLVM would dereference end(): never happens for a dominator with successors)
                    if !ms_cse_phys_reg_defs_reach(term, cmbb, i, phys_refs, .[], *non_local) continue;
                }
                vreg := mi_op(i, 0).reg;
                new_reg := mri_create_vreg(mri_reg_class(vreg));
                if !ms_cse_is_profitable(new_reg, vreg, cmbb, i) continue;
                n := ms_duplicate_instr(cmbb, mbb_first_terminator(cmbb), i);
                mfn.instrs[n].debug_loc = NONE;
                mo_set_reg(mi_op_id(n, 0), new_reg);
                st.pre_map[pe].b = cmbb;   // PREMap[&MI] = CMBB updates the existing (equal) key's value
                changed = true;
            }
        }
    }
    return changed;
}

ms_cse_perform_simple_pre :: (st: *Ms_Cse) -> bool {
    st.pre_map.count = 0;
    table_reset(*st.pre_ends);
    changed := false;
    work: [..] Mbb; work.allocator = temp;
    array_add(*work, mdt.nodes[mdt.root_node].block);
    while work.count {
        n := work[work.count - 1];
        work.count -= 1;
        for c: mdt_children(*mdt, n) array_add(*work, c);
        changed |= ms_cse_process_block_pre(st, n);
    }
    return changed;
}
