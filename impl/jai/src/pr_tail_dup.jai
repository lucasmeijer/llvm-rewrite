// TailDuplicator and the post-RA "tailduplication" pass.
// Ported from llvm/lib/CodeGen/TailDuplicator.cpp (shouldTailDuplicate, isSimpleBB, canCompletelyDuplicateBB,
// duplicateSimpleBB, canTailDuplicate, tailDuplicate, tailDuplicateAndUpdate, tailDuplicateBlocks,
// duplicateInstruction, removeDeadBlock) and llvm/lib/CodeGen/TailDuplication.cpp (TailDuplicateLegacy).
// Both modes: after register allocation (tailduplication, MachineBlockPlacement) and before it
// (early-tailduplication, PreRegAlloc = true: PHI updating, vreg renaming, MachineSSAUpdater of ms_ssa_updater.jai;
// the pre-RA paths were added by jai_l5_ssa).
// Also used by MachineBlockPlacement in layout mode (TailDupPlacement).

TD_TAIL_DUPLICATE_SIZE :: 2;    // -tail-dup-size
TD_INDIRECT_BRANCH_SIZE :: 20;  // -tail-dup-indirect-size
TD_PRED_SIZE :: 16;             // -tail-dup-pred-size
TD_SUCC_SIZE :: 16;             // -tail-dup-succ-size

Td :: struct {
    pre_reg_alloc: bool;
    layout_mode: bool;
    tail_dup_size: u32;          // 0 = -tail-dup-size
    // pre-RA: SSAUpdateVRs (in insertion order) and SSAUpdateVals
    ssa_update_vrs: [..] Mreg;
    ssa_update_vals: [..] Td_Ssa_Val;
}
Td_Ssa_Val :: struct { orig: Mreg; b: Mbb; new: Mreg; }
Td_Rsp :: struct { reg: Mreg; sub: u32; }
Td_Copy_Info :: struct { dst: Mreg; src: Td_Rsp; }

td_init :: (td: *Td, pre_reg_alloc: bool, layout_mode: bool, tail_dup_size: u32 = 0) {
    td.pre_reg_alloc = pre_reg_alloc;
    td.layout_mode = layout_mode;
    td.tail_dup_size = tail_dup_size;
}

mbb_has_eh_pad_successor :: (b: Mbb) -> bool { for mbb(b).succs if mbb(it).is_eh_pad return true; return false; }

// MachineBasicBlock::terminatorIsComputedGotoWithSuccessors
mbb_terminator_is_computed_goto_with_successors :: (b: Mbb) -> bool {
    l := mbb(b).last;
    if l == MI_NONE || !mcid_has(mfn.instrs[l].opcode, MCID.IndirectBranch) || mbb(b).succs.count == 0 return false;
    for mbb(b).succs if mbb(it).address_taken_ir_block == NONE return false;
    return true;
}

// TII->duplicate / MachineFunction::cloneMachineInstr: a copy of `src` inserted before `before` in `b`
mc_clone_instr :: (b: Mbb, before: Mi, src: Mi) -> Mi {
    s := mfn.instrs[src];
    i := mi_build(b, before, s.opcode, s.debug_loc);
    for k: 0..cast(s64) s.num_ops-1 {
        op := mfn.operands[s.ops_start + cast(u32) k];
        op.parent = MI_NONE; op.reg_prev = MI_NONE; op.reg_next = MI_NONE; op.tied_to = 0;
        mi_add_operand(i, op);
    }
    // replicate the ties (addOperand was not able to do it reliably)
    for k: 0..cast(s64) s.num_ops-1 mi_op(i, k).tied_to = mfn.operands[s.ops_start + cast(u32) k].tied_to;
    d := mi(i);
    d.flags = s.flags;
    for s.mem_ops array_add(*d.mem_ops, it);
    d.pre_sym = s.pre_sym; d.post_sym = s.post_sym;
    return i;
}

// shouldTailDuplicate
td_should_tail_duplicate :: (td: *Td, is_simple: bool, tail: Mbb) -> bool {
    if !td.layout_mode && mbb_can_fall_through(tail) return false;
    if mbb_is_successor(tail, tail) return false;
    max_dup: u32 = ifx td.tail_dup_size == 0 then TD_TAIL_DUPLICATE_SIZE else td.tail_dup_size;
    if fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize) max_dup = 1;
    r: Mc_Branch;
    if mc_analyze_branch(tail, *r) && mbb_can_fall_through(tail) return false;
    has_indirect_br := false;
    has_computed_goto := false;
    if mbb(tail).last != MI_NONE {
        has_indirect_br = mcid_has(mfn.instrs[mbb(tail).last].opcode, MCID.IndirectBranch);
        has_computed_goto = mbb_terminator_is_computed_goto_with_successors(tail);
    }
    if has_indirect_br && td.pre_reg_alloc max_dup = TD_INDIRECT_BRANCH_SIZE;
    if has_computed_goto && !td.pre_reg_alloc max_dup = max(max_dup, 10);
    num_phis := 0;
    instr_count: u32 = 0;
    i := mbb(tail).first;
    while i != MI_NONE {
        opc := mfn.instrs[i].opcode;
        // CFI instructions are NotDuplicable but may be duplicated for DWARF (not Darwin)
        if mcid_has(opc, MCID.NotDuplicable) && opc != X86.CFI_INSTRUCTION return false;
        if mi_is_convergent(i) return false;
        if td.pre_reg_alloc && mcid_is_return(opc) return false;
        if td.pre_reg_alloc && mcid_is_call(opc) return false;
        if opc == X86.INLINEASM_BR return false;
        if opc != X86.PHI && !mcid_is_meta(opc) instr_count += 1;
        if instr_count > max_dup return false;
        if opc == X86.PHI num_phis += 1;
        i = mfn.instrs[i].next;
    }
    if td.pre_reg_alloc && mbb(tail).preds.count > TD_PRED_SIZE && mbb(tail).succs.count > TD_SUCC_SIZE {
        if num_phis != 0 return false;
        for sb: mbb(tail).succs { f := mbb(sb).first; if f != MI_NONE && mi_is_phi(f) return false; }
    }
    for sb: mbb(tail).succs {
        x := mbb(sb).first;
        while x != MI_NONE && mi_is_phi(x) {
            idx := td_phi_src_op_idx(x, tail);
            if mi_op(x, idx).sub_reg return false;
            x = mfn.instrs[x].next;
        }
    }
    if has_indirect_br && td.pre_reg_alloc return true;
    if is_simple return true;
    if !td.pre_reg_alloc return true;
    return td_can_completely_duplicate_bb(tail);
}

// isSimpleBB
td_is_simple_bb :: (tail: Mbb) -> bool {
    if mbb(tail).succs.count != 1 return false;
    if mbb(tail).preds.count == 0 return false;
    i := mbb_first_non_debug(tail);
    if i == MI_NONE return true;
    opc := mfn.instrs[i].opcode;
    // isUnconditionalBranch: isBranch && isBarrier && !isIndirectBranch
    return mcid_is_branch(opc) && mcid_is_barrier(opc) && !mcid_has(opc, MCID.IndirectBranch);
}

// duplicateSimpleBB
td_duplicate_simple_bb :: (td: *Td, tail: Mbb, tdbbs: *[..] Mbb) -> bool {
    preds: [..] Mbb; preds.allocator = temp;
    for mbb(tail).preds array_add(*preds, it);
    changed := false;
    succs_of_tail := mbb(tail).succs;
    for pred: preds {
        if mbb_has_eh_pad_successor(pred) || td_may_have_inline_asm_br(pred) continue;
        if td_both_used_in_phi(pred, succs_of_tail) continue;
        r: Mc_Branch;
        if mc_analyze_branch(pred, *r) continue;
        changed = true;
        new_target := mbb(tail).succs[0];
        next_bb := mbb(pred).next;
        tbb := r.tbb; fbb := r.fbb; cond := r.cond;
        if cond == MC_COND_NONE fbb = tbb;
        if tbb == MI_NONE tbb = next_bb;
        if fbb == MI_NONE fbb = next_bb;
        if fbb == tail fbb = new_target;
        if tbb == tail tbb = new_target;
        if tbb == fbb { cond = MC_COND_NONE; fbb = MI_NONE; }
        if fbb == next_bb fbb = MI_NONE;
        if tbb == next_bb && fbb == MI_NONE tbb = MI_NONE;
        dl := mbb_find_branch_debug_loc(pred);
        mc_remove_branch(pred);
        if !mbb_is_successor(pred, new_target) mbb_replace_successor(pred, tail, new_target);
        else {
            mbb_remove_successor_norm(pred, tail, normalize = true);
            assert(mbb(pred).succs.count <= 1);
        }
        if tbb != MI_NONE mc_insert_branch(pred, tbb, fbb, cond, dl);
        array_add(tdbbs, pred);
    }
    return changed;
}

// canTailDuplicate
td_can_tail_duplicate :: (tail: Mbb, pred: Mbb) -> bool {
    if mbb(pred).succs.count > 1 return false;
    r: Mc_Branch;
    if mc_analyze_branch(pred, *r) return false;
    if r.cond != MC_COND_NONE return false;
    if mbb(tail).is_inline_asm_br_indirect_target return false;
    return true;
}

// duplicateInstruction (CFI_INSTRUCTION is rebuilt with the same index; before register allocation the clone's
// vreg defs are renamed and its uses mapped through LocalVRMap)
td_duplicate_instruction :: (td: *Td, i: Mi, tail: Mbb, pred: Mbb, local: *[..] Td_Vr_Map, used_by_phi: [] Mreg) {
    opc := mfn.instrs[i].opcode;
    if opc == X86.CFI_INSTRUCTION {
        first := mbb(pred).first;
        dl := ifx first != MI_NONE then mfn.instrs[first].debug_loc else NONE;   // findDebugLoc(begin())
        n := mi_build(pred, MI_NONE, X86.CFI_INSTRUCTION, dl);
        mi_add_cfi_index(n, cast(s32) mi_op(i, 0).index);
        mi(n).flags = mfn.instrs[i].flags;
        return;
    }
    n := mc_clone_instr(pred, MI_NONE, i);
    if !td.pre_reg_alloc return;
    for k: 0..mi_num_operands(n)-1 {
        mo := mi_op(n, k);
        if mo.kind != .REGISTER || !mreg_is_virtual(mo.reg) continue;
        r := mo.reg;
        if mo.flags & MO_DEF {
            nr := mri_create_vreg(mri_reg_class(r));
            mo_set_reg(mi_op_id(n, k), nr);
            td_vr_map_try_emplace(local, r, .{nr, 0});
            if td_is_def_live_out(r, tail) || array_find(used_by_phi, r) td_add_ssa_update_entry(td, r, nr, pred);
            continue;
        }
        vi := td_vr_map_find(local, r);
        if vi < 0 continue;
        mapped := local.*[vi].to;
        orig_rc := mri_reg_class(r);
        ok := false;
        if mapped.sub != 0 {
            crc := trc_get_matching_super_reg_class(mri_reg_class(mapped.reg), orig_rc, mapped.sub);
            if crc >= 0 { mri_set_reg_class(mapped.reg, cast(u32) crc); ok = true; }
        } else {
            ok = mi_is_debug_instr(n) || mri_constrain_reg_class(mapped.reg, orig_rc);
        }
        if ok {
            mo_set_reg(mi_op_id(n, k), mapped.reg);
            mi_op(n, k).sub_reg = cast(u16) x86_compose_sub_reg_indices(mapped.sub, mi_op(n, k).sub_reg);
        } else {
            nr := mri_create_vreg(orig_rc);
            c := ms_build(pred, n, X86.COPY, mfn.instrs[n].debug_loc);
            mi_add_reg(c, nr, MO_DEF);
            mi_add_reg(c, mapped.reg, 0, cast(u16) mapped.sub);
            array_ordered_remove_by_index(local, vi);
            td_vr_map_try_emplace(local, r, .{nr, 0});
            mo_set_reg(mi_op_id(n, k), nr);
        }
        mi_op(n, k).flags &= ~MO_KILL;
    }
}

// LocalVRMap (DenseMap<Register, RegSubRegPair>; try_emplace keeps an existing entry)
Td_Vr_Map :: struct { from: Mreg; to: Td_Rsp; }
td_vr_map_find :: (m: *[..] Td_Vr_Map, r: Mreg) -> s64 { for m.* if it.from == r return it_index; return -1; }
td_vr_map_try_emplace :: (m: *[..] Td_Vr_Map, r: Mreg, to: Td_Rsp) { if td_vr_map_find(m, r) < 0 array_add(m, .{r, to}); }

td_is_def_live_out :: (r: Mreg, b: Mbb) -> bool {
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := *mfn.operands[o];
        o = op.reg_next;
        if op.flags & MO_DEF continue;
        u := op.parent;
        if mi_opc(u) == X86.DBG_VALUE || mi_opc(u) == X86.DBG_VALUE_LIST continue;
        if mfn.instrs[u].parent != b return true;
    }
    return false;
}

td_phi_src_op_idx :: (phi: Mi, src: Mbb) -> s64 {
    k := 1;
    while k < mi_num_operands(phi) { if cast(Mbb) mi_op(phi, k + 1).index == src return k; k += 2; }
    return 0;
}

td_regs_used_by_phis :: (b: Mbb, out: *[..] Mreg) {
    x := mbb(b).first;
    while x != MI_NONE && mi_is_phi(x) {
        k := 1;
        while k < mi_num_operands(x) { array_add_if_unique(out, mi_op(x, k).reg); k += 2; }
        x = mfn.instrs[x].next;
    }
}

td_add_ssa_update_entry :: (td: *Td, orig: Mreg, new: Mreg, b: Mbb) {
    if !array_find(td.ssa_update_vrs, orig) array_add(*td.ssa_update_vrs, orig);
    array_add(*td.ssa_update_vals, .{orig, b, new});
}

// processPHI
td_process_phi :: (td: *Td, i: Mi, tail: Mbb, pred: Mbb, local: *[..] Td_Vr_Map, copies: *[..] Td_Copy_Info, used_by_phi: [] Mreg, do_remove: bool) {
    def := mi_op(i, 0).reg;
    idx := td_phi_src_op_idx(i, pred);
    if !idx ra_fatal("TailDuplicator: unable to find matching PHI source");
    src := mi_op(i, idx).reg;
    src_sub := cast(u32) mi_op(i, idx).sub_reg;
    td_vr_map_try_emplace(local, def, .{src, src_sub});
    nd := mri_create_vreg(mri_reg_class(def));
    array_add(copies, .{nd, .{src, src_sub}});
    if !do_remove {
        mo_set_reg(mi_op_id(i, idx), nd);
        mi_op(i, idx).sub_reg = 0;
        return;
    }
    if td_is_def_live_out(def, tail) || array_find(used_by_phi, def) td_add_ssa_update_entry(td, def, nd, pred);
    // removePHIIncomingValueFor(Pred)
    k := mi_num_operands(i) - 2;
    while k >= 1 {
        if cast(Mbb) mi_op(i, k + 1).index == pred { mi_remove_operand(i, k + 1); mi_remove_operand(i, k); }
        k -= 2;
    }
    if mi_num_operands(i) == 1 && !mbb_has_address_taken(tail) mi_erase(i);
    else if mi_num_operands(i) == 1 mfn.instrs[i].opcode = X86.IMPLICIT_DEF;
}

// appendCopies
td_append_copies :: (b: Mbb, infos: [] Td_Copy_Info, copies: *[..] Mi) {
    loc := mbb_first_terminator(b);
    for infos {
        c := ms_build(b, loc, X86.COPY);
        mi_add_reg(c, it.dst, MO_DEF);
        mi_add_reg(c, it.src.reg, 0, cast(u16) it.src.sub);
        array_add(copies, c);
    }
}

td_both_used_in_phi :: (a: Mbb, succs_b: [] Mbb) -> bool {
    for bb: mbb(a).succs {
        if !array_find(succs_b, bb) continue;
        f := mbb(bb).first;
        if f != MI_NONE && mi_is_phi(f) return true;
    }
    return false;
}

// MachineBasicBlock::mayHaveInlineAsmBr
td_may_have_inline_asm_br :: (b: Mbb) -> bool {
    for mbb(b).succs if mbb(it).is_inline_asm_br_indirect_target return true;
    return false;
}

// canCompletelyDuplicateBB
td_can_completely_duplicate_bb :: (b: Mbb) -> bool {
    for p: mbb(b).preds {
        if mbb(p).succs.count > 1 return false;
        r: Mc_Branch;
        if mc_analyze_branch(p, *r) return false;
        if r.cond != MC_COND_NONE return false;
    }
    return true;
}

// updateSuccessorsPHIs
td_update_successors_phis :: (td: *Td, from: Mbb, is_dead: bool, tdbbs: [] Mbb, succs: [] Mbb) {
    for sb: succs {
        x := mbb(sb).first;
        while x != MI_NONE && mi_is_phi(x) {
            defer x = mfn.instrs[x].next;
            idx: s64 = 0;
            k := 1;
            while k < mi_num_operands(x) { if cast(Mbb) mi_op(x, k + 1).index == from { idx = k; break; } k += 2; }
            if !idx ra_fatal("TailDuplicator: PHI without an entry for the tail block");
            r := mi_op(x, idx).reg;
            if is_dead {
                k = mi_num_operands(x) - 2;
                while k != idx {
                    if cast(Mbb) mi_op(x, k + 1).index == from { mi_remove_operand(x, k + 1); mi_remove_operand(x, k); }
                    k -= 2;
                }
            } else idx = 0;
            if array_find(td.ssa_update_vrs, r) {
                for v: td.ssa_update_vals {
                    if v.orig != r continue;
                    if !mbb_is_successor(v.b, sb) continue;
                    if idx != 0 {
                        mo_set_reg(mi_op_id(x, idx), v.new);
                        mi_op(x, idx + 1).index = v.b;
                        idx = 0;
                    } else { mi_add_reg(x, v.new); mi_add_mbb(x, v.b); }
                }
            } else {
                for src_bb: tdbbs {
                    if idx != 0 {
                        mo_set_reg(mi_op_id(x, idx), r);
                        mi_op(x, idx + 1).index = src_bb;
                        idx = 0;
                    } else { mi_add_reg(x, r); mi_add_mbb(x, src_bb); }
                }
            }
            if idx != 0 { mi_remove_operand(x, idx + 1); mi_remove_operand(x, idx); }
        }
    }
}

// tailDuplicate
td_tail_duplicate :: (td: *Td, is_simple: bool, tail: Mbb, forced_layout_pred: Mbb, tdbbs: *[..] Mbb, copies: *[..] Mi, candidates: [] Mbb = .[]) -> bool {
    should_update_terminators := mbb_can_fall_through(tail);
    used_by_phi: [..] Mreg; used_by_phi.allocator = temp;
    td_regs_used_by_phis(tail, *used_by_phi);
    if is_simple return td_duplicate_simple_bb(td, tail, tdbbs);
    changed := false;
    preds: [..] Mbb; preds.allocator = temp;
    // SmallSetVector: insertion order, unique (a seen-array, not a linear search: blocks can have thousands of preds)
    seen := NewArray(mfn.blocks.count, bool,, allocator = temp);
    src := ifx candidates.count then candidates else mbb(tail).preds;
    for src if !seen[it] { seen[it] = true; array_add(*preds, it); }
    has_profile, _ := fn_entry_count(mfn.ir_func);
    for pred: preds {
        assert(tail != pred, "Single-block loop should have been rejected earlier!");
        if !td_can_tail_duplicate(tail, pred) continue;
        if !(has_profile && td.layout_mode) {
            is_layout_successor := false;
            if forced_layout_pred != MI_NONE is_layout_successor = forced_layout_pred == pred;
            else if mbb_is_layout_successor(pred, tail) && mbb_can_fall_through(pred) is_layout_successor = true;
            if is_layout_successor continue;
        }
        array_add(tdbbs, pred);
        mc_remove_branch(pred);
        local: [..] Td_Vr_Map; local.allocator = temp;
        copy_infos: [..] Td_Copy_Info; copy_infos.allocator = temp;
        i := mbb(tail).first;
        while i != MI_NONE {
            n := mfn.instrs[i].next;
            if mi_is_phi(i) td_process_phi(td, i, tail, pred, *local, *copy_infos, used_by_phi, true);
            else td_duplicate_instruction(td, i, tail, pred, *local, used_by_phi);
            i = n;
        }
        td_append_copies(pred, copy_infos, copies);
        mbb_remove_successor_at(pred, 0);
        assert(mbb(pred).succs.count == 0, "TailDuplicate called on block with multiple successors!");
        for s: mbb(tail).succs mc_add_successor(pred, s, mbpi_get_edge_prob(tail, s));
        if should_update_terminators mbb_update_terminator(pred, mbb(tail).next);
        changed = true;
    }
    prev := forced_layout_pred;
    if prev == MI_NONE prev = mbb(tail).prev;
    pr: Mc_Branch;
    if mbb(prev).succs.count == 1 && mbb(prev).succs[0] == tail && !mc_analyze_branch(prev, *pr) &&
       pr.cond == MC_COND_NONE && (pr.tbb == MI_NONE || pr.tbb == tail) && mbb(tail).preds.count == 1 && !mbb_has_address_taken(tail) {
        removed_branches := mc_remove_branch(prev) != 0;
        if mbb_first_terminator(prev) == MI_NONE {
            if td.pre_reg_alloc {
                local: [..] Td_Vr_Map; local.allocator = temp;
                copy_infos: [..] Td_Copy_Info; copy_infos.allocator = temp;
                i := mbb(tail).first;
                while i != MI_NONE && mi_is_phi(i) {
                    n := mfn.instrs[i].next;
                    td_process_phi(td, i, tail, prev, *local, *copy_infos, used_by_phi, true);
                    i = n;
                }
                while i != MI_NONE {
                    n := mfn.instrs[i].next;
                    td_duplicate_instruction(td, i, tail, prev, *local, used_by_phi);
                    mi_erase(i);
                    i = n;
                }
                td_append_copies(prev, copy_infos, copies);
            } else {
                mc_remove_branch(prev);
                i := mbb(tail).first;
                while i != MI_NONE { n := mfn.instrs[i].next; mi_move_before(i, prev, MI_NONE); i = n; }
            }
            mbb_remove_successor_at(prev, 0);
            assert(mbb(prev).succs.count == 0);
            mbb_transfer_successors(prev, tail);
            if should_update_terminators mbb_update_terminator(prev, mbb(tail).next);
            array_add(tdbbs, prev);
            changed = true;
        } else {
            if !changed return removed_branches;
        }
        changed |= removed_branches;
    }
    if !td.pre_reg_alloc return changed;
    if !changed return changed;
    // the remaining predecessors that fall through or branch to the tail get copies for its PHI sources
    for pred: preds {
        if array_find(tdbbs.*, pred) continue;
        if mbb(pred).succs.count != 1 continue;
        local: [..] Td_Vr_Map; local.allocator = temp;
        copy_infos: [..] Td_Copy_Info; copy_infos.allocator = temp;
        i := mbb(tail).first;
        while i != MI_NONE && mi_is_phi(i) {
            n := mfn.instrs[i].next;
            td_process_phi(td, i, tail, pred, *local, *copy_infos, used_by_phi, false);
            i = n;
        }
        td_append_copies(pred, copy_infos, copies);
    }
    return changed;
}

// removeDeadBlock (RemovalCallback: MachineBlockPlacement's bookkeeping, passed in by the caller)
td_remove_dead_block :: (b: Mbb) {
    assert(mbb(b).preds.count == 0, "MBB must be dead!");
    while mbb(b).succs.count mbb_remove_successor_at(b, mbb(b).succs.count - 1);
    mf_erase_block(b);
}

// tailDuplicateAndUpdate: returns whether it changed anything; *removed is set when `b` was deleted (the caller's
// RemovalCallback runs before the block goes away: `on_remove`)
td_tail_duplicate_and_update :: (td: *Td, is_simple: bool, b: Mbb, forced_layout_pred: Mbb, dup_preds: *[..] Mbb = null,
                                 on_remove: (rem: Mbb, data: *void) -> () = null, cb_data: *void = null, candidates: [] Mbb = .[]) -> bool {
    succs: [..] Mbb; succs.allocator = temp;
    for mbb(b).succs array_add_if_unique(*succs, it);
    tdbbs: [..] Mbb; tdbbs.allocator = temp;
    copies: [..] Mi; copies.allocator = temp;
    if !td_tail_duplicate(td, is_simple, b, forced_layout_pred, *tdbbs, *copies, candidates) return false;
    is_dead := mbb(b).preds.count == 0 && !mbb_has_address_taken(b);
    if td.pre_reg_alloc td_update_successors_phis(td, b, is_dead, tdbbs, succs);
    if is_dead {
        if on_remove on_remove(b, cb_data);
        td_remove_dead_block(b);
    }
    if td.ssa_update_vrs.count {
        ssa: Mc_Ssa_Updater;
        for vreg: td.ssa_update_vrs {
            mcssa_init(*ssa, vreg);
            def := mri_get_vreg_def(vreg);
            def_bb := MI_NONE;
            if def != MI_NONE { def_bb = mfn.instrs[def].parent; mcssa_add_available(*ssa, def_bb, vreg); }
            for v: td.ssa_update_vals if v.orig == vreg mcssa_add_available(*ssa, v.b, v.new);
            debug_uses: [..] Mo; debug_uses.allocator = temp;
            uses: [..] Mo; uses.allocator = temp;
            o := mri_reg_list_head(vreg);
            while o != MI_NONE { if !(mfn.operands[o].flags & MO_DEF) array_add(*uses, o); o = mfn.operands[o].reg_next; }
            for u: uses {
                use_mi := mfn.operands[u].parent;
                if mi_opc(use_mi) == X86.DBG_VALUE || mi_opc(use_mi) == X86.DBG_VALUE_LIST { array_add(*debug_uses, u); continue; }
                if mfn.instrs[use_mi].parent == def_bb && !mi_is_phi(use_mi) continue;
                mcssa_rewrite_use(*ssa, u);
            }
            for u: debug_uses mo_set_reg(u, mcssa_value_in_middle(*ssa, mfn.instrs[mfn.operands[u].parent].parent, true));
        }
        td.ssa_update_vrs.count = 0;
        td.ssa_update_vals.count = 0;
    }
    for c: copies {
        if mfn.instrs[c].erased || !mi_is_copy(c) continue;
        dst := mi_op(c, 0).reg; src := mi_op(c, 1).reg;
        if mri_has_one_non_dbg_use(src) && mri_constrain_reg_class(src, mri_reg_class(dst)) {
            mri_replace_reg_with(dst, src);
            mi_erase(c);
        }
    }
    if dup_preds { dup_preds.count = 0; for tdbbs array_add(dup_preds, it); }
    return true;
}

// tailDuplicateBlocks
td_tail_duplicate_blocks :: (td: *Td) -> bool {
    made_change := false;
    b := mbb(mfn.first_block).next;
    while b != MI_NONE {
        next := mbb(b).next;
        // post-RA nothing of one block's attempt lives on in temp (the pre-RA SSA-update lists do): release the
        // scratch per block (a switch merge block with 8000 predecessors made 8000 attempts' scratch pile up)
        mark := ptemp_get_mark();
        is_simple := td_is_simple_bb(b);
        if td_should_tail_duplicate(td, is_simple, b) made_change |= td_tail_duplicate_and_update(td, is_simple, b, MI_NONE);
        if !td.pre_reg_alloc ptemp_set_mark(mark);
        b = next;
    }
    return made_change;
}

// TailDuplicateLegacy::runOnMachineFunction (PreRegAlloc = false)
pr_tail_duplication_run :: () {
    if mfn.first_block == MI_NONE return;
    td: Td;
    td_init(*td, pre_reg_alloc = false, layout_mode = false);
    while td_tail_duplicate_blocks(*td) {}
}

// EarlyTailDuplicateLegacy::runOnMachineFunction (PreRegAlloc = true; llc -O1+ "early-tailduplication")
ms_early_tail_dup_run :: () {
    if mfn.first_block == MI_NONE return;
    td: Td;
    td.ssa_update_vrs.allocator = temp; td.ssa_update_vals.allocator = temp;
    td_init(*td, pre_reg_alloc = true, layout_mode = false);
    while td_tail_duplicate_blocks(*td) {}
}
