// PostRAMachineSinking ("postra-machine-sink"): sinks COPYs whose result is only live into one successor.
// Ported from llvm/lib/CodeGen/MachineSink.cpp (PostRAMachineSinkingImpl::tryToSinkCopy, aliasWithRegsInLiveIn,
// getSingleLiveInSuccBB, clearKillFlags, updateLiveIn, hasRegisterDependency, performSink, blockPrologueInterferes —
// X86 has no basic-block prologue instructions, so it never interferes) with LiveRegUnits from ra_mi_queries.jai.
// DBG_VALUE bookkeeping (SeenDbgInstrs) is not ported: debug instructions don't reach the post-RA passes.

// aliasWithRegsInLiveIn
psk_alias_with_regs_in_live_in :: (b: Mbb, r: Mreg) -> bool {
    l: Live_Reg_Units;
    lru_add_live_ins(*l, b);
    return !lru_available(*l, r);
}

// getSingleLiveInSuccBB(CurBB, SinkableBBs, Reg)
psk_single_live_in_succ :: (cur: Mbb, sinkable: [] Mbb, r: Mreg) -> Mbb {
    bb: Mbb = MI_NONE;
    for s: sinkable if psk_alias_with_regs_in_live_in(s, r) {
        if bb != MI_NONE return MI_NONE;
        bb = s;
    }
    if bb == MI_NONE return MI_NONE;
    for s: mbb(cur).succs {
        in_sinkable := false;
        for sinkable if it == s { in_sinkable = true; break; }
        if !in_sinkable && psk_alias_with_regs_in_live_in(s, r) return MI_NONE;
    }
    return bb;
}

// accumulateUsedDefed
psk_accumulate_used_defed :: (i: Mi, modified: *Live_Reg_Units, used: *Live_Reg_Units) {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER_MASK lru_add_regs_in_mask(modified, o.index);
        if o.kind != .REGISTER || !mreg_is_physical(o.reg) continue;
        if o.flags & MO_DEF { if !x86_reg_is_constant(o.reg) lru_add_reg(modified, o.reg); }
        else lru_add_reg(used, o.reg);
    }
}

// MachineBasicBlock::removeLiveInOverlappedWith (sub-registers inclusive; lane masks of super-register live-ins are
// not narrowed: live-ins here are full registers, keeping the super-register is conservative)
psk_remove_live_in_overlapped_with :: (b: Mbb, r: Mreg) {
    li := *mbb(b).live_ins;
    k := 0;
    for li.* {
        if it.reg == r || x86_is_sub_register(r, it.reg) continue;
        li.*[k] = it; k += 1;
    }
    li.count = k;
}

psk_try_to_sink_copy :: (cur: Mbb) -> bool {
    sinkable: [..] Mbb; sinkable.allocator = temp;
    for s: mbb(cur).succs if mbb(s).live_ins.count != 0 && mbb(s).preds.count == 1 array_add_if_unique(*sinkable, s);
    if sinkable.count == 0 return false;
    changed := false;
    modified: Live_Reg_Units;
    used: Live_Reg_Units;
    i := mbb(cur).last;
    while i != MI_NONE {
        m := i;
        i = mfn.instrs[m].prev;
        if mi_is_debug_instr(m) continue;   // isDebugOrPseudoInstr (DBG_VALUE bookkeeping not ported)
        opc := mfn.instrs[m].opcode;
        if opc == X86.PSEUDO_PROBE continue;
        if mcid_is_call(opc) return changed;
        if !mi_is_copy(m) || !(mi_op(m, 0).flags & MO_RENAMABLE) { psk_accumulate_used_defed(m, *modified, *used); continue; }
        // hasRegisterDependency
        used_ops: [..] s64; used_ops.allocator = temp;
        defed: [..] Mreg; defed.allocator = temp;
        dep := false;
        for k: 0..mi_num_operands(m)-1 {
            o := mi_op(m, k);
            if o.kind != .REGISTER || o.reg == 0 continue;
            if o.flags & MO_DEF {
                if !lru_available(*modified, o.reg) || !lru_available(*used, o.reg) { dep = true; break; }
                array_add(*defed, o.reg);
            } else {
                if !lru_available(*modified, o.reg) { dep = true; break; }
                array_add(*used_ops, k);
            }
        }
        if dep { psk_accumulate_used_defed(m, *modified, *used); continue; }
        // getSingleLiveInSuccBB(CurBB, SinkableBBs, DefedRegsInCopy)
        succ: Mbb = MI_NONE;
        for d: defed {
            bb := psk_single_live_in_succ(cur, sinkable, d);
            if bb == MI_NONE || (succ != MI_NONE && succ != bb) { succ = MI_NONE; break; }
            succ = bb;
        }
        if succ == MI_NONE { psk_accumulate_used_defed(m, *modified, *used); continue; }
        // clearKillFlags
        for u: used_ops {
            src := mi_op(m, u).reg;
            if !lru_available(*used, src) {
                ni := mfn.instrs[m].next;
                while ni != MI_NONE {
                    if bfd_kills_register(ni, src) {
                        mcp_clear_register_kills(ni, src);
                        mi_op(m, u).flags |= MO_KILL;
                        break;
                    }
                    ni = mfn.instrs[ni].next;
                }
            }
        }
        // performSink: before SkipPHIsAndLabels(begin())
        pos := mbb(succ).first;
        while pos != MI_NONE && (mi_is_phi(pos) || mi_is_position(pos)) pos = mfn.instrs[pos].next;
        mi_move_before(m, succ, pos);
        // updateLiveIn
        for d: defed psk_remove_live_in_overlapped_with(succ, d);
        for u: used_ops mbb_add_live_in(succ, mi_op(m, u).reg);
        mbb_sort_unique_live_ins(succ);
        changed = true;
    }
    return changed;
}

pr_postra_machine_sink_run :: () {
    b := mfn.first_block;
    while b != MI_NONE { psk_try_to_sink_copy(b); b = mbb(b).next; }
}
