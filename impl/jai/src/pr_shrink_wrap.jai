// ShrinkWrap ("shrink-wrap"): find the save / restore points for the prologue / epilogue closest to the code that
// needs them. Ported from llvm/lib/CodeGen/ShrinkWrap.cpp (useOrDefCSROrFI, FindIDom, updateSaveRestorePoints,
// performShrinkWrapping, postShrinkWrapping with tryToSplitRestore / rollbackRestoreSplit /
// checkIfRestoreSplittable, isShrinkWrapEnabled) with X86FrameLowering::enableShrinkWrapping / canUseAsPrologue /
// canUseAsEpilogue and llvm/include/llvm/Analysis/CFG.h containsIrreducibleCFG.
// The result is mfn.frame.save_point / restore_point (MachineFrameInfo save/restore points), read by ra_pei.jai's
// calculateSaveRestoreBlocks and updateLiveness.

Sw :: struct {
    save: Mbb = MI_NONE;
    restore: Mbb = MI_NONE;
    entry_freq: u64;
    cur_csrs: [..] Mreg;
    have_csrs: bool;
    csr_alias: [] bool;               // RegisterClassInfo::getLastCalleeSavedAlias(Reg) != 0
    stack_address_used: [] bool;      // StackAddressUsedBlockInfo, by block number
}

// getCurrentCSRs: TFI->determineCalleeSaves
sw_current_csrs :: (sw: *Sw) -> [] Mreg {
    if !sw.have_csrs {
        sw.have_csrs = true;
        sw.cur_csrs.allocator = temp;
        if !fn_has_fn_attr(mfn.ir_func, .Naked) {
            for r: ra_callee_saved_regs() if mfn.calls_unwind_init || ra_reg_is_modified(r) array_add(*sw.cur_csrs, r);
            if ra_tfl_has_base_pointer() array_add_if_unique(*sw.cur_csrs, RA_BASE_PTR);
        }
    }
    return sw.cur_csrs;
}

// useOrDefCSROrFI
sw_use_or_def_csr_or_fi :: (sw: *Sw, i: Mi, stack_address_used: bool) -> bool {
    opc := mfn.instrs[i].opcode;
    if stack_address_used && (mi_may_load(i) || mi_may_store(i)) {
        if mcid_is_call(opc) || mi_has_unmodeled_side_effects(i) || mfn.instrs[i].mem_ops.count == 0 return true;
        for mmo_id: mfn.instrs[i].mem_ops if !sw_is_known_non_stack_ptr(mfn.mem_operands[mmo_id]) return true;
    }
    if opc == X86.ADJCALLSTACKDOWN64 || opc == X86.ADJCALLSTACKUP64 return true;
    is_call := mcid_is_call(opc);
    is_ret := mcid_is_return(opc);
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        use_or_def := false;
        if o.kind == .REGISTER {
            if !(o.flags & MO_DEF) && !ra_mo_reads_reg(mi_op_id(i, k)) continue;
            r := o.reg;
            if r == 0 continue;
            // isNonallocatableRegisterCalleeSave / isVirtualFrameRegister: false on X86
            use_or_def = (!is_call && r == X86.RSP) || sw.csr_alias[r];
        } else if o.kind == .REGISTER_MASK {
            mo := mi_op_id(i, k);
            for r: sw_current_csrs(sw) if ra_regmask_clobbers(mo, r) { use_or_def = true; break; }
        }
        if use_or_def || (o.kind == .FRAME_INDEX && opc != X86.DBG_VALUE) return true;
    }
    return false;
}

// the IsKnownNonStackPtr lambda
sw_is_known_non_stack_ptr :: (m: Mach_Mem_Operand) -> bool {
    if m.ptr_kind == .IR_VALUE && m.ptr_value != NONE {
        uo := get_underlying_object(m.ptr_value);
        if uo == NONE return false;
        if is_argument(uo) return !arg_has_pass_pointee_by_value_copy(uo);
        return is_global(uo);
    }
    return m.ptr_kind == .JUMP_TABLE || m.ptr_kind == .CONSTANT_POOL;
}

// FindIDom(Block, BBs, Dom, Strict)
sw_find_idom :: (block: Mbb, bbs: [] Mbb, post: bool, strict := true) -> Mbb {
    if bbs.count == 0 return ifx strict then MI_NONE else block;
    ncd := bbs[0];
    for k: 1..bbs.count-1 {
        ncd = ifx post then mpdt_find_nca(ncd, bbs[k]) else mdt_find_nca(ncd, bbs[k]);
        if ncd == MI_NONE break;
    }
    if strict && ncd == block return MI_NONE;
    return ncd;
}

sw_points_interesting :: (sw: *Sw) -> bool { return sw.save != mfn.first_block && sw.save != MI_NONE && sw.restore != MI_NONE; }

// updateSaveRestorePoints
sw_update_save_restore_points :: (sw: *Sw, b: Mbb) {
    if sw.save == MI_NONE sw.save = b;
    else sw.save = mdt_find_nca(sw.save, b);
    if sw.restore == MI_NONE sw.restore = b;
    else if mdt_node(*mpdt, b) >= 0 sw.restore = mpdt_find_nca(sw.restore, b);
    else sw.restore = MI_NONE;
    if sw.restore == b {
        t := mbb_first_terminator(b);
        while t != MI_NONE {
            if sw_use_or_def_csr_or_fi(sw, t, true) {
                if mbb(b).succs.count == 0 { sw.restore = MI_NONE; break; }
                sw.restore = sw_find_idom(sw.restore, mbb(sw.restore).succs, post = true);
                break;
            }
            t = mfn.instrs[t].next;
        }
    }
    if sw.restore == MI_NONE return;
    save_dom_restore := false;
    restore_pdom_save := false;
    while sw.restore != MI_NONE {
        save_dom_restore = mdt_dominates(sw.save, sw.restore);
        if save_dom_restore restore_pdom_save = mpdt_dominates(sw.restore, sw.save);
        if save_dom_restore && restore_pdom_save && mloop_for(sw.save) == NONE && mloop_for(sw.restore) == NONE break;
        if !save_dom_restore {
            sw.save = mdt_find_nca(sw.save, sw.restore);
            continue;
        }
        if !restore_pdom_save sw.restore = mpdt_find_nca(sw.restore, sw.save);
        if sw.restore != MI_NONE && (mloop_for(sw.save) != NONE || mloop_for(sw.restore) != NONE) {
            if mloop_depth(sw.save) > mloop_depth(sw.restore) {
                preds: [..] Mbb; preds.allocator = temp;
                for p: mbb(sw.save).preds if mdt_is_reachable(*mdt, p) array_add(*preds, p);
                sw.save = sw_find_idom(sw.save, preds, post = false);
                if sw.save == MI_NONE break;
            } else {
                exits: [..] Mbb; exits.allocator = temp;
                mloop_exiting_blocks(mloop_for(sw.restore), *exits);
                ipdom := sw.restore;
                for e: exits {
                    ipdom = sw_find_idom(ipdom, mbb(e).succs, post = true);
                    if ipdom == MI_NONE break;
                }
                if ipdom != MI_NONE && mloop_depth(ipdom) < mloop_depth(sw.restore) sw.restore = ipdom;
                else { sw.restore = MI_NONE; break; }
            }
        }
    }
}

// X86FrameLowering::canUseAsPrologue / canUseAsEpilogue (ELF: LEA can adjust SP in epilogues)
sw_can_use_as_prologue :: (b: Mbb) -> bool {
    if !mbb_is_live_in(b, X86.EFLAGS) return true;
    if ra_fn_str_attr("probe-stack") != "" return false;   // hasInlineStackProbe / hasStackProbeSymbol
    return !ra_has_stack_realignment();
}
sw_can_use_as_epilogue :: (b: Mbb) -> bool { return true; }

// performShrinkWrapping
sw_perform :: (sw: *Sw, rpot: [] Mbb) -> bool {
    for b: rpot {
        bb := mbb(b);
        if bb.is_eh_funclet_entry return false;
        if bb.is_eh_pad || bb.is_inline_asm_br_indirect_target {
            sw_update_save_restore_points(sw, b);
            if !sw_points_interesting(sw) return false;
            continue;
        }
        used := false;
        for p: bb.preds if sw.stack_address_used[mbb(p).number] { used = true; break; }
        i := bb.first;
        while i != MI_NONE {
            if sw_use_or_def_csr_or_fi(sw, i, used) {
                sw_update_save_restore_points(sw, b);
                if !sw_points_interesting(sw) return false;
                used = true;
                break;
            }
            i = mfn.instrs[i].next;
        }
        sw.stack_address_used[bb.number] = used;
    }
    if !sw_points_interesting(sw) return false;
    while true {
        is_save_cheap := sw.entry_freq >= mbfi_get_block_freq(sw.save);
        can_prologue := false;
        if is_save_cheap && sw.entry_freq >= mbfi_get_block_freq(sw.restore) {
            can_prologue = sw_can_use_as_prologue(sw.save);
            if can_prologue && sw_can_use_as_epilogue(sw.restore) break;
        }
        nb: Mbb;
        if !is_save_cheap || !can_prologue {
            sw.save = sw_find_idom(sw.save, mbb(sw.save).preds, post = false);
            if sw.save == MI_NONE break;
            nb = sw.save;
        } else {
            sw.restore = sw_find_idom(sw.restore, mbb(sw.restore).succs, post = true);
            if sw.restore == MI_NONE break;
            nb = sw.restore;
        }
        sw_update_save_restore_points(sw, nb);
        if sw.save == MI_NONE || sw.restore == MI_NONE break;
    }
    return sw_points_interesting(sw);
}

// postShrinkWrapping
sw_post :: (sw: *Sw, has_candidate: bool) -> bool {
    init_save: Mbb = MI_NONE;
    init_restore: Mbb = MI_NONE;
    if has_candidate {
        init_save = sw.save; init_restore = sw.restore;
    } else {
        init_save = mfn.first_block;
        b := mfn.first_block;
        while b != MI_NONE {
            if mbb(b).is_eh_funclet_entry return false;
            if mbb_is_return_block(b) {
                if init_restore != MI_NONE return false;
                init_restore = b;
            }
            b = mbb(b).next;
        }
    }
    if init_save == MI_NONE || init_restore == MI_NONE || init_restore == init_save ||
       !mdt_dominates(init_save, init_restore) || !mpdt_dominates(init_restore, init_save) return false;
    b := mfn.first_block;
    while b != MI_NONE { if mbb(b).is_inline_asm_br_indirect_target return false; b = mbb(b).next; }
    // dirty blocks and everything reachable from them
    dirty := NewArray(mfn.blocks.count, bool,, allocator = temp);
    dirty_list: [..] Mbb; dirty_list.allocator = temp;
    b = mfn.first_block;
    while b != MI_NONE {
        defer b = mbb(b).next;
        if !mdt_is_reachable(*mdt, b) continue;
        if mbb(b).is_eh_pad { dirty[b] = true; array_add(*dirty_list, b); continue; }
        i := mbb(b).first;
        while i != MI_NONE {
            if sw_use_or_def_csr_or_fi(sw, i, true) { dirty[b] = true; array_add(*dirty_list, b); break; }
            i = mfn.instrs[i].next;
        }
    }
    reach := NewArray(mfn.blocks.count, bool,, allocator = temp);   // ReachableByDirty
    for d: dirty_list {
        if reach[d] continue;
        // markAllReachable
        reach[d] = true;
        wl: [..] Mbb; wl.allocator = temp;
        for mbb(d).succs array_add(*wl, it);
        while wl.count {
            s := pop(*wl);
            if reach[s] continue;
            reach[s] = true;
            for mbb(s).succs array_add(*wl, it);
        }
    }
    // checkIfRestoreSplittable
    dirty_preds: [..] Mbb; dirty_preds.allocator = temp;
    clean_preds: [..] Mbb; clean_preds.allocator = temp;
    i := mbb(init_restore).first;
    while i != MI_NONE { if sw_use_or_def_csr_or_fi(sw, i, true) return false; i = mfn.instrs[i].next; }
    for p: mbb(init_restore).preds {
        r: Mc_Branch;
        if mc_analyze_branch(p, *r) return false;
        if reach[p] array_add(*dirty_preds, p); else array_add(*clean_preds, p);
    }
    if clean_preds.count == 0 || dirty_preds.count == 0 return false;
    has_dirty_pred :: (reach: [] bool, b: Mbb) -> bool { for mbb(b).preds if reach[it] return true; return false; }
    new_save := sw_find_idom(dirty_preds[0], dirty_preds, post = false, strict = false);
    while new_save != MI_NONE && (has_dirty_pred(reach, new_save) || sw.entry_freq < mbfi_get_block_freq(new_save) || mloop_for(new_save) != NONE) {
        rp: [..] Mbb; rp.allocator = temp;
        for p: mbb(new_save).preds if mdt_is_reachable(*mdt, p) array_add(*rp, p);
        if rp.count == 0 break;
        new_save = sw_find_idom(rp[0], rp, post = false, strict = false);
    }
    // isSaveReachableThroughClean
    reachable_through_clean :: (save: Mbb, clean: [] Mbb) -> bool {
        visited := NewArray(mfn.blocks.count, bool,, allocator = temp);
        wl: [..] Mbb; wl.allocator = temp;
        for clean array_add(*wl, it);
        while wl.count {
            c := pop(*wl);
            if c == save return true;
            if visited[c] || mbb(c).preds.count == 0 continue;
            visited[c] = true;
            for mbb(c).preds array_add(*wl, it);
        }
        return false;
    }
    if new_save == MI_NONE || new_save == init_save || reachable_through_clean(new_save, clean_preds) || !sw_can_use_as_prologue(new_save) return false;
    // tryToSplitRestore
    fallthrough: [..] Mbb; fallthrough.allocator = temp;
    for d: dirty_preds if mbb_get_fall_through(d, false) == init_restore array_add_if_unique(*fallthrough, d);
    nmbb := mbb_create();
    mf_push_block(nmbb);
    for li: mbb(init_restore).live_ins mbb_add_live_in(nmbb, li.reg);
    mc_insert_branch(nmbb, init_restore, MI_NONE, MC_COND_NONE, NONE);   // insertUnconditionalBranch
    for d: dirty_preds mbb_replace_uses_of_block_with(d, init_restore, nmbb);
    mc_add_successor_without_prob_if_none(nmbb, init_restore);
    for f: fallthrough {
        dl := mbb_find_branch_debug_loc(f);
        if !mbb_is_layout_successor(f, nmbb) mc_insert_branch(f, nmbb, MI_NONE, MC_COND_NONE, dl);
    }
    // canUseAsEpilogue(NewRestore) is always true on x86-64 ELF: no rollback
    sw.save = new_save;
    sw.restore = nmbb;
    mdt_compute();
    mpdt_compute();
    return true;
}

// MachineBasicBlock::addSuccessor(Succ) with the default (unknown) probability
mc_add_successor_without_prob_if_none :: (b: Mbb, s: Mbb) {
    bb := mbb(b);
    if !(bb.succ_probs.count == 0 && bb.succs.count != 0) array_add(*bb.succ_probs, MBB_PROB_UNKNOWN);
    array_add(*bb.succs, s);
    array_add(*mbb(s).preds, b);
}

// containsIrreducibleCFG(RPOT, MLI)
sw_contains_irreducible_cfg :: (rpot: [] Mbb) -> bool {
    visited := NewArray(mfn.blocks.count, bool,, allocator = temp);
    for n: rpot {
        visited[n] = true;
        for s: mbb(n).succs {
            if !visited[s] continue;
            proper := false;
            l := mloop_for(n);
            while l != NONE { if mloop_header(l) == s { proper = true; break; } l = mloop_parent(l); }
            if !proper return true;
        }
    }
    return false;
}

pr_shrink_wrap_run :: () {
    if mfn.first_block == MI_NONE return;
    // isShrinkWrapEnabled: X86 enableShrinkWrapping (no compact unwind on ELF, not HiPE, no split stack) and no
    // sanitizer attributes
    f := mfn.ir_func;
    if glob(f).cc == 31 /* CallingConv::HiPE */ return;
    if fn_has_fn_attr(f, .SanitizeAddress) || fn_has_fn_attr(f, .SanitizeThread) || fn_has_fn_attr(f, .SanitizeMemory) ||
       fn_has_fn_attr(f, .SanitizeType) || fn_has_fn_attr(f, .SanitizeHWAddress) return;
    if fn_has_str_attr(f, "split-stack") return;   // MF.shouldSplitStack
    mbfi_compute();   // dominator tree, loops, MBFI
    mpdt_compute();
    sw := New(Sw,, temp);
    sw.entry_freq = mbfi_entry_freq();
    sw.csr_alias = NewArray(X86.NUM_TARGET_REGS, bool,, allocator = temp);
    for r: ra_callee_saved_regs() for a: x86_reg_aliases(r) sw.csr_alias[a] = true;
    po: [..] Mbb; po.allocator = temp;
    mcfg_post_order(mfn.first_block, *po);
    rpot: [..] Mbb; rpot.allocator = temp;
    for < po array_add(*rpot, it);
    if sw_contains_irreducible_cfg(rpot) return;
    sw.stack_address_used = NewArray(mfn.numbering.count, bool,, allocator = temp);
    for * sw.stack_address_used it.* = true;
    has_candidate := sw_perform(sw, rpot);
    changed := sw_post(sw, has_candidate);
    if !has_candidate && !changed return;
    if !sw_points_interesting(sw) return;
    mfn.frame.save_point = sw.save;
    mfn.frame.restore_point = sw.restore;
}
