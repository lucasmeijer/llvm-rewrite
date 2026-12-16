// Prologue/Epilogue Insertion & Frame Finalization: port of llvm/lib/CodeGen/PrologEpilogInserter.cpp (PEIImpl::run,
// calculateCallFrameInfo, calculateSaveRestoreBlocks, spillCalleeSavedRegs, assignCalleeSavedSpillSlots,
// calculateFrameObjectOffsets, insertPrologEpilogCode, replaceFrameIndices) with the X86 hooks from
// llvm/lib/Target/X86/X86FrameLowering.cpp (hasFP, emitPrologue, emitEpilogue, emitSPUpdate, BuildStackAdjustment,
// mergeSPUpdates, getFrameIndexReference, assignCalleeSavedSpillSlots, spill/restoreCalleeSavedRegisters,
// eliminateCallFramePseudoInstr, emitCalleeSavedFrameMoves), llvm/lib/Target/X86/X86RegisterInfo.cpp
// (eliminateFrameIndex, findDeadCallerSavedReg) and X86InstrInfo::getSPAdjust.
//
// Subtarget: x86-64 SysV LP64 (SlotSize 8, stack alignment 16, DWARF CFI). Stack realignment (objects aligned above
// 16: AND of RSP after the callee-saved pushes, locals addressed from RSP) and the base pointer (RBX, realignment plus
// variable-sized objects) are ported. Win64 prologues, funclets, swift async contexts, the "stackrealign" attribute,
// stack probes, segmented stacks and guaranteed tail calls with a return address delta fail loudly.

RA_SLOT_SIZE :: 8;
RA_STACK_ALIGN :: 16;
RA_LOCAL_AREA_OFFSET :: -8;           // X86FrameLowering: TargetFrameLowering(StackGrowsDown, 16, -SlotSize)
RA_MAX_SP_CHUNK :: (1 << 31) - 1;

// DWARF register numbers of x86-64 (X86RegisterInfo.td DwarfRegNum, flavour 0)
ra_dwarf_reg :: (r: u32) -> u32 {
    if r == {
        case X86.RAX; return 0;  case X86.RDX; return 1;  case X86.RCX; return 2;  case X86.RBX; return 3;
        case X86.RSI; return 4;  case X86.RDI; return 5;  case X86.RBP; return 6;  case X86.RSP; return 7;
        case X86.R8;  return 8;  case X86.R9;  return 9;  case X86.R10; return 10; case X86.R11; return 11;
        case X86.R12; return 12; case X86.R13; return 13; case X86.R14; return 14; case X86.R15; return 15;
        case X86.RIP; return 16;
    }
    if r >= X86.XMM0 && r <= X86.XMM15 return 17 + (r - X86.XMM0);
    ra_fatal(tprint("unsupported: DWARF number of register %", x86_reg_name(r)));
    return 0;
}

// ---------------------------------------------------------------- function properties
ra_fn_str_attr :: (key: string) -> string {
    a := vf_fn_str_attr(attr_list_fn(glob(mfn.ir_func).attrs), key);
    if a return a.val;
    return "";
}

// TargetOptions::DisableFramePointerElim
ra_disable_fp_elim :: () -> bool {
    fp := ra_fn_str_attr("frame-pointer");
    if fp == "all" return true;
    if fp == "non-leaf" || fp == "non-leaf-no-reserve" return mfn.frame.has_calls;
    if fp == "" || fp == "none" || fp == "reserved" return false;
    ra_fatal(tprint("unsupported: frame-pointer=%", fp));
    return false;
}

// X86FrameLowering::hasFPImpl (Win64 and funclet terms are false for us)
ra_tfl_has_fp :: () -> bool {
    f := *mfn.frame;
    return ra_disable_fp_elim() || ra_has_stack_realignment() || ra_mfi_has_var_sized_objects() ||
           f.frame_address_taken || f.has_opaque_sp_adjustment || mfn.x86.force_frame_pointer ||
           mfn.x86.has_preallocated_call || mfn.calls_unwind_init || mfn.has_eh_funclets || mfn.calls_eh_return ||
           f.has_stack_map || f.has_patch_point;
}

// X86RegisterInfo::hasBasePointer: a preallocated call, or stack realignment (can't use FP) plus var-sized objects /
// opaque SP adjustments (can't use SP). The base register is RBX (LP64).
ra_tfl_has_base_pointer :: () -> bool {
    if mfn.x86.has_preallocated_call return true;
    return ra_has_stack_realignment() && (ra_mfi_has_var_sized_objects() || mfn.frame.has_opaque_sp_adjustment);
}
RA_BASE_PTR :: X86.RBX;

// TargetRegisterInfo::hasStackRealignment = shouldRealignStack && canRealignStack. shouldRealignStack: the
// "stackrealign" attribute (unsupported) or MaxAlign above the 16-byte stack alignment; canRealignStack: no
// "no-realign-stack" attribute (X86: the frame pointer and, when needed, the base pointer can still be reserved: at
// -O0 the reserved set is computed after isel, so they always can).
ra_has_stack_realignment :: () -> bool {
    if ra_fn_str_attr("stackrealign") != "" ra_fatal("unsupported: stackrealign");
    if mfn.frame.max_align_log2 <= 4 return false;
    return !fn_has_str_attr(mfn.ir_func, "no-realign-stack");
}
// MFI.getMaxAlign() in bytes
ra_max_align :: () -> s64 { return cast(s64) 1 << mfn.frame.max_align_log2; }

ra_mfi_has_var_sized_objects :: () -> bool {
    for mfn.frame.objects if it.is_variable_sized return true;
    return false;
}

// MachineFunction::needsFrameMoves
ra_needs_frame_moves :: () -> bool {
    f := mfn.ir_func;
    has_debug := false;
    idx := named_md_find("llvm.dbg.cu");
    if idx >= 0 && ir.named_md[idx].ops.count > 0 has_debug = true;
    needs_unwind := fn_has_fn_attr(f, .UWTable) || !fn_has_fn_attr(f, .NoUnwind) || glob(f).has_personality;
    return has_debug || needs_unwind;
}

ra_has_red_zone :: () -> bool { return !fn_has_fn_attr(mfn.ir_func, .NoRedZone); }

// X86FrameLowering::hasReservedCallFrame
ra_has_reserved_call_frame :: () -> bool {
    return !ra_mfi_has_var_sized_objects() && !mfn.x86.has_push_sequences && !mfn.x86.has_preallocated_call;
}

ra_is_frame_instr :: (i: Mi) -> bool {
    op := ra_mi_opcode(i);
    return op == X86.ADJCALLSTACKDOWN64 || op == X86.ADJCALLSTACKUP64;
}
ra_frame_size :: (i: Mi) -> s64 { return ra_mo_imm(ra_op(i, 0)); }
ra_frame_adjustment :: (i: Mi) -> s64 {
    if ra_mi_opcode(i) == X86.ADJCALLSTACKDOWN64 return ra_mo_imm(ra_op(i, 2));
    return ra_mo_imm(ra_op(i, 1));
}
ra_align_to :: (v: s64, a: s64) -> s64 { return (v + a - 1) / a * a; }

// X86InstrInfo::getSPAdjust
ra_get_sp_adjust :: (i: Mi) -> s64 {
    op := ra_mi_opcode(i);
    if ra_is_frame_instr(i) {
        adj := ra_align_to(ra_frame_size(i), RA_STACK_ALIGN) - ra_frame_adjustment(i);
        if op != X86.ADJCALLSTACKDOWN64 adj = -adj;
        return adj;
    }
    if mcid_has(op, MCID.Call) {
        j := ra_mi_next(i);
        while j != MI_NONE {
            if ra_mi_opcode(j) == X86.ADJCALLSTACKUP64 || mcid_has(ra_mi_opcode(j), MCID.Call) break;
            j = ra_mi_next(j);
        }
        if j == MI_NONE || ra_mi_opcode(j) != X86.ADJCALLSTACKUP64 return 0;
        return -ra_mo_imm(ra_op(j, 1));
    }
    if op == X86.PUSH64r || op == X86.PUSH64rmm || op == X86.PUSH64rmr || op == X86.PUSH64i32 return 8;
    return 0;
}

ra_mi_is_return :: (i: Mi) -> bool { return mcid_has(ra_mi_opcode(i), MCID.Return); }
ra_mbb_is_return_block :: (b: Mbb) -> bool {
    l := ra_mbb_last(b);
    return l != MI_NONE && ra_mi_is_return(l);
}

// ---------------------------------------------------------------- CFI
ra_build_cfi :: (b: Mbb, before: Mi, c: Mc_Cfi, flag: u32 = 0) {
    idx := mf_add_frame_inst(c);
    i := ra_build_mi(b, before, X86.CFI_INSTRUCTION);
    mi_add_cfi_index(i, idx);
    if flag ra_mi_set_flag(i, flag);
}
ra_cfi_def_cfa_offset :: (off: s64) -> Mc_Cfi { c: Mc_Cfi; c.op = .DEF_CFA_OFFSET; c.offset = off; return c; }
ra_cfi_offset :: (reg: u32, off: s64) -> Mc_Cfi { c: Mc_Cfi; c.op = .OFFSET; c.reg = reg; c.offset = off; return c; }
ra_cfi_def_cfa_register :: (reg: u32) -> Mc_Cfi { c: Mc_Cfi; c.op = .DEF_CFA_REGISTER; c.reg = reg; return c; }
ra_cfi_def_cfa :: (reg: u32, off: s64) -> Mc_Cfi { c: Mc_Cfi; c.op = .DEF_CFA; c.reg = reg; c.offset = off; return c; }
ra_cfi_restore :: (reg: u32) -> Mc_Cfi { c: Mc_Cfi; c.op = .RESTORE; c.reg = reg; return c; }
ra_cfi_adjust_cfa_offset :: (off: s64) -> Mc_Cfi { c: Mc_Cfi; c.op = .ADJUST_CFA_OFFSET; c.offset = off; return c; }

// ---------------------------------------------------------------- PEI state
Ra_Pei :: struct {
    save_blocks: [..] Mbb;
    restore_blocks: [..] Mbb;
    has_fp: bool;
    needs_dwarf_cfi: bool;
    reserved: [..] bool;
}

// ---------------------------------------------------------------- stack adjustments
// addRegOffset(MIB, Reg, isKill, Offset): base, scale 1, no index, displacement, no segment
ra_add_reg_offset :: (i: Mi, reg: u32, kill: bool, off: s64) {
    ra_add_reg(i, reg, ifx kill then RA_KILL else 0);
    ra_add_imm(i, 1);
    ra_add_reg(i, 0, 0);
    ra_add_imm(i, off);
    ra_add_reg(i, 0, 0);
}

// add the implicit operands of the instruction description (BuildMI does this through MachineInstr's constructor)
ra_add_implicit_defs_uses :: (i: Mi) {
    op := ra_mi_opcode(i);
    for mcid_implicit_defs(op) ra_add_reg(i, it, MO_DEF | MO_IMPLICIT);
    for mcid_implicit_uses(op) ra_add_reg(i, it, MO_IMPLICIT);
}

// BuildMI with the descriptor's implicit operands appended after the explicit ones added by `add_explicit`
ra_build_full :: (b: Mbb, before: Mi, opcode: u32) -> Mi {
    i := ra_build_mi(b, before, opcode);
    ra_add_implicit_defs_uses(i);   // mi_add_operand keeps explicit operands in front of implicit ones
    return i;
}

// eflags def of SUB64ri32/ADD64ri32 (operand 3) is dead
ra_build_stack_adjustment :: (b: Mbb, before: Mi, offset: s64, in_epilogue: bool) -> Mi {
    assert(offset != 0);
    use_lea := false;
    if !in_epilogue use_lea = mbb_is_live_in(b, X86.EFLAGS);   // STI.useLeaForSP() is false for x86-64 generic
    else {
        use_lea = true;   // canUseLEAForSPInEpilogue: not Win64
        use_lea = ra_flags_need_to_be_preserved_before_terminators(b);
    }
    is_sub := offset < 0;
    abs := ifx is_sub then -offset else offset;
    if use_lea {
        i := ra_build_full(b, before, X86.LEA64r);
        ra_add_reg(i, X86.RSP, RA_DEFINE);
        ra_add_reg_offset(i, X86.RSP, false, offset);
        return i;
    }
    i := ra_build_full(b, before, ra_sel(is_sub, X86.SUB64ri32, X86.ADD64ri32));
    ra_add_reg(i, X86.RSP, RA_DEFINE);
    ra_add_reg(i, X86.RSP, 0);
    ra_add_imm(i, abs);
    mi_tie_operands(i, 0, 1);
    ra_mo_set_dead(ra_op(i, 3), true);
    return i;
}

ra_flags_need_to_be_preserved_before_terminators :: (b: Mbb) -> bool {
    t := ra_mbb_first_terminator(b);
    while t != MI_NONE {
        break_next := false;
        if ra_nops(t) for k: 0..ra_nops(t)-1 {
            o := ra_op(t, k);
            if !ra_mo_is_reg(o) || ra_mo_reg(o) != X86.EFLAGS continue;
            if !ra_mo_is_def(o) return true;
            break_next = true;
        }
        if break_next return false;
        t = ra_mi_next(t);
    }
    for s: ra_mbb_succs(b) if mbb_is_live_in(s, X86.EFLAGS) return true;
    return false;
}

// X86RegisterInfo::findDeadCallerSavedReg
ra_find_dead_caller_saved_reg :: (pei: *Ra_Pei, b: Mbb, pos: Mi) -> u32 {
    if mfn.calls_eh_return return 0;
    if pos == MI_NONE return 0;
    op := ra_mi_opcode(pos);
    if !(op == X86.RET || op == X86.RET64 || op == X86.RETI64 || op == X86.TCRETURNdi64 || op == X86.TCRETURNri64 ||
         op == X86.TCRETURNmi64 || op == X86.EH_RETURN64 || op == X86.PATCHABLE_RET) return 0;
    // LiveRegUnits: live-outs (successor live-ins, all CSRs of a return block, pristine CSRs), then step back over pos
    live: [..] bool; live.allocator = temp;
    array_resize(*live, X86.NUM_TARGET_REGS);
    mark :: (live: *[..] bool, r: u32) { for x86_reg_aliases(r) live.*[it] = true; }
    for ra_callee_saved_regs() mark(*live, it);   // pristines + addCalleeSavedRegs cover every CSR
    for s: ra_mbb_succs(b) for ra_mbb_live_ins(s) mark(*live, it);
    // stepBackward: remove defs (and regmask clobbers), then add uses
    if ra_nops(pos) for k: 0..ra_nops(pos)-1 {
        o := ra_op(pos, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) for x86_reg_aliases(ra_mo_reg(o)) live[it] = false;
    }
    if ra_nops(pos) for k: 0..ra_nops(pos)-1 {
        o := ra_op(pos, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_reg(o) && !ra_mo_is_undef(o) mark(*live, ra_mo_reg(o));
    }
    for r: x86_rc_regs(X86.GR64_NOSPRegClassID) {
        if !live[r] && !pei.reserved[r] return r;
    }
    return 0;
}

// X86FrameLowering::emitSPUpdate (no inline stack probes)
ra_emit_sp_update :: (pei: *Ra_Pei, b: Mbb, before: Mi, num_bytes: s64, in_epilogue: bool) {
    is_sub := num_bytes < 0;
    offset := ifx is_sub then -num_bytes else num_bytes;
    flag := ifx is_sub then MIF_FRAME_SETUP else MIF_FRAME_DESTROY;
    if offset > RA_MAX_SP_CHUNK ra_fatal("unsupported: stack frame larger than 2 GiB");
    while offset {
        if offset == RA_SLOT_SIZE {
            reg := ifx is_sub then cast(u32) X86.RAX else ra_find_dead_caller_saved_reg(pei, b, before);
            if reg {
                i := ra_build_full(b, before, ra_sel(is_sub, X86.PUSH64r, X86.POP64r));
                ra_add_reg(i, reg, ifx is_sub then RA_UNDEF else RA_DEFINE);
                ra_mi_set_flag(i, flag);
                return;
            }
        }
        this_val := min(offset, RA_MAX_SP_CHUNK);
        i := ra_build_stack_adjustment(b, before, ifx is_sub then -this_val else this_val, in_epilogue);
        ra_mi_set_flag(i, flag);
        offset -= this_val;
    }
}

// X86FrameLowering::mergeSPUpdates. `pos` is MBBI (MI_NONE = end); returns the new offset and the updated MBBI.
// found_cfa_adjust accumulates the merged offsets (FoundStackAdjust of eliminateCallFramePseudoInstr).
ra_merge_sp_updates :: (b: Mbb, pos: Mi, add: s64, merge_with_previous: bool, cfa_adjust: *s64 = null) -> s64, Mi {
    if merge_with_previous && pos == ra_mbb_first(b) return add, pos;
    if !merge_with_previous && pos == MI_NONE return add, pos;
    pi := ifx merge_with_previous then (ifx pos == MI_NONE then ra_mbb_last(b) else ra_mi_prev(pos)) else pos;
    // skipDebugInstructionsBackward
    while pi != MI_NONE && ra_mi_is_debug_instr(pi) && pi != ra_mbb_first(b) pi = ra_mi_prev(pi);
    if merge_with_previous && pi != ra_mbb_first(b) && ra_mi_opcode(pi) == X86.CFI_INSTRUCTION pi = ra_mi_prev(pi);
    offset: s64 = 0;
    while true {
        opc := ra_mi_opcode(pi);
        rsp := cast(Mreg) X86.RSP;
        if (opc == X86.ADD64ri32 || opc == X86.ADD32ri) && ra_mo_reg(ra_op(pi, 0)) == rsp {
            offset = ra_mo_imm(ra_op(pi, 2));
        } else if (opc == X86.LEA32r || opc == X86.LEA64_32r) && ra_mo_reg(ra_op(pi, 0)) == rsp &&
                  ra_mo_reg(ra_op(pi, 1)) == rsp && ra_mo_imm(ra_op(pi, 2)) == 1 && ra_mo_reg(ra_op(pi, 3)) == 0 &&
                  ra_mo_reg(ra_op(pi, 5)) == 0 {
            offset = ra_mo_imm(ra_op(pi, 4));
        } else if (opc == X86.SUB64ri32 || opc == X86.SUB32ri) && ra_mo_reg(ra_op(pi, 0)) == rsp {
            offset = -ra_mo_imm(ra_op(pi, 2));
        } else return add, pos;
        if cfa_adjust cfa_adjust.* += offset;
        v := add + offset;
        if v < 0 v = -v;
        if v < RA_MAX_SP_CHUNK break;
        if merge_with_previous {
            if pi == ra_mbb_first(b) return add, pos;
            pi = ra_mi_prev(pi);
        } else {
            pi = ra_mi_next(pi);
            if pi == MI_NONE return add, pos;
        }
    }
    nxt := ra_mi_next(pi);
    ra_mi_erase(pi);
    pi = nxt;
    if pi != MI_NONE && ra_mi_opcode(pi) == X86.CFI_INSTRUCTION {
        c := mfn.frame_insts[mfn.operands[ra_op(pi, 0)].index];
        if c.op == .DEF_CFA_OFFSET || c.op == .ADJUST_CFA_OFFSET {
            nxt2 := ra_mi_next(pi);
            ra_mi_erase(pi);
            pi = nxt2;
        }
    }
    if !merge_with_previous {
        while pi != MI_NONE && ra_mi_is_debug_instr(pi) pi = ra_mi_next(pi);
        pos = pi;
    }
    return add + offset, pos;
}

// ---------------------------------------------------------------- calculateCallFrameInfo
ra_calculate_call_frame_info :: (pei: *Ra_Pei) {
    ops: [..] Mi; ops.allocator = temp;
    max_size: s64 = 0;
    b := ra_mf_first_block();
    while b != MBB_NONE {
        i := ra_mbb_first(b);
        while i != MI_NONE {
            if ra_is_frame_instr(i) {
                max_size = max(max_size, ra_frame_size(i));
                array_add(*ops, i);
            }
            i = ra_mi_next(i);
        }
        b = ra_mbb_next(b);
    }
    mfn.frame.max_call_frame_size = cast(u32) max_size;
    // canSimplifyCallFramePseudos
    if ra_has_reserved_call_frame() || mfn.x86.has_preallocated_call || (pei.has_fp && !ra_has_stack_realignment()) {
        for ops ra_eliminate_call_frame_pseudo(pei, it);
        b = ra_mf_first_block();
        while b != MBB_NONE { mfn.blocks[b].call_frame_size = 0; b = ra_mbb_next(b); }
    }
}

// X86FrameLowering::eliminateCallFramePseudoInstr; returns the instruction after the erased pseudo
ra_eliminate_call_frame_pseudo :: (pei: *Ra_Pei, i: Mi) -> Mi {
    b := ra_mi_parent(i);
    reserve := ra_has_reserved_call_frame();
    is_destroy := ra_mi_opcode(i) == X86.ADJCALLSTACKUP64;
    amount := ra_frame_size(i);
    internal: s64 = ifx is_destroy || amount then ra_frame_adjustment(i) else 0;
    nxt := ra_mi_next(i);
    ra_mi_erase(i);
    insert_pos := nxt;
    while insert_pos != MI_NONE && ra_mi_is_debug_instr(insert_pos) insert_pos = ra_mi_next(insert_pos);
    if is_destroy && ra_block_end_is_unreachable(b, nxt) return nxt;
    if !reserve {
        amount = ra_align_to(amount, RA_STACK_ALIGN);
        dwarf_cfi := ra_needs_frame_moves();
        if amount == 0 return nxt;
        amount -= internal;
        if is_destroy && internal && dwarf_cfi && !pei.has_fp
            ra_build_cfi(b, insert_pos, ra_cfi_adjust_cfa_offset(-internal));
        adj := ifx is_destroy then amount else -amount;
        cfa := adj;
        if adj {
            adj, insert_pos = ra_merge_sp_updates(b, insert_pos, adj, true, *cfa);
            adj, insert_pos = ra_merge_sp_updates(b, insert_pos, adj, false, *cfa);
            if adj ra_build_stack_adjustment(b, insert_pos, adj, false);
        }
        if dwarf_cfi && !pei.has_fp && cfa ra_build_cfi(b, insert_pos, ra_cfi_adjust_cfa_offset(-cfa));
        return nxt;
    }
    if internal {
        ci := nxt;
        while true {
            p := ifx ci == MI_NONE then ra_mbb_last(b) else ra_mi_prev(ci);
            if p == MI_NONE || mcid_has(ra_mi_opcode(p), MCID.Call) break;
            ci = p;
        }
        ra_build_stack_adjustment(b, ci, -internal, false);
    }
    return nxt;
}

// blockEndIsUnreachable (X86FrameLowering.cpp): every successor is an EH pad and only meta instructions follow I
ra_block_end_is_unreachable :: (b: Mbb, from: Mi) -> bool {
    for mfn.blocks[b].succs if !mfn.blocks[it].is_eh_pad return false;
    i := from;
    while i != MI_NONE {
        if !mcid_is_meta(ra_mi_opcode(i)) return false;
        i = ra_mi_next(i);
    }
    return true;
}

// ---------------------------------------------------------------- callee-saved registers
ra_reg_is_modified :: (r: u32) -> bool {
    if r < ra_used_phys_reg_mask.count && ra_used_phys_reg_mask[r] return true;
    for a: x86_reg_aliases(r) {
        if mri_reg_list_head(a) == MI_NONE continue;
        o := mri_reg_list_head(a);
        while o != MI_NONE {
            if mfn.operands[o].flags & MO_DEF return true;
            o = mfn.operands[o].reg_next;
        }
    }
    return false;
}

ra_spill_callee_saved_regs :: (pei: *Ra_Pei) {
    // TargetFrameLowering::determineCalleeSaves (no IPRA, not naked, noreturn+nounwind skip disabled on X86)
    csregs := ra_callee_saved_regs();
    saved: [..] bool; saved.allocator = temp;
    array_resize(*saved, X86.NUM_TARGET_REGS);
    if !fn_has_fn_attr(mfn.ir_func, .Naked) {
        for csregs if mfn.calls_unwind_init || ra_reg_is_modified(it) saved[it] = true;
        // X86FrameLowering::determineCalleeSaves: spill the BasePtr if it's used.
        if ra_tfl_has_base_pointer() saved[RA_BASE_PTR] = true;
    }
    // assignCalleeSavedSpillSlots (generic part)
    csi: [..] Callee_Saved_Info;
    is_cs: [..] bool; is_cs.allocator = temp;
    array_resize(*is_cs, X86.NUM_TARGET_REGS);
    for csregs is_cs[it] = true;
    for r: csregs {
        if !saved[r] continue;
        saved_super := false;
        for s: x86_reg_superregs(r) if saved[s] && is_cs[s] { saved_super = true; break; }
        if !saved_super { c: Callee_Saved_Info; c.reg = r; array_add(*csi, c); }
    }
    ra_x86_assign_callee_saved_spill_slots(pei, *csi);
    mfn.frame.csi = csi;
    if fn_has_fn_attr(mfn.ir_func, .Naked) return;
    mfn.frame.csi_valid = true;
    if !csi.count return;
    for sb: pei.save_blocks ra_x86_spill_callee_saved_registers(sb, ra_mbb_first(sb), csi);
    ra_update_liveness(pei, csi);
    for rb: pei.restore_blocks ra_x86_restore_callee_saved_registers(rb, ra_mbb_first_terminator(rb), csi);
}

// updateLiveness (PrologEpilogInserter.cpp): the CSRs are live-in to every block before the save point and after the
// restore point (Visited, in LLVM's SmallPtrSet: only membership matters, live-ins are added per block)
ra_update_liveness :: (pei: *Ra_Pei, csi: [] Callee_Saved_Info) {
    entry := ra_mf_first_block();
    save := mfn.frame.save_point;
    if save == MI_NONE save = entry;
    visited := NewArray(mfn.blocks.count, bool,, allocator = temp);
    order: [..] Mbb; order.allocator = temp;   // the visited blocks
    wl: [..] Mbb; wl.allocator = temp;
    if entry != save { array_add(*wl, entry); visited[entry] = true; array_add(*order, entry); }
    if !visited[save] { visited[save] = true; array_add(*order, save); }
    restore := mfn.frame.restore_point;
    if restore != MI_NONE array_add(*wl, restore);
    while wl.count {
        cur := pop(*wl);
        if cur == save && save != restore continue;
        for s: mfn.blocks[cur].succs if !visited[s] { visited[s] = true; array_add(*order, s); array_add(*wl, s); }
    }
    for c: csi for b: order if !pei.reserved[c.reg] && !mbb_is_live_in(b, c.reg) mbb_add_live_in(b, c.reg);
}

ra_is_gr64_or_gr32 :: (r: u32) -> bool {
    return x86_rc_contains(X86.GR64RegClassID, r) || x86_rc_contains(X86.GR32RegClassID, r);
}

// X86FrameLowering::assignCalleeSavedSpillSlots
ra_x86_assign_callee_saved_spill_slots :: (pei: *Ra_Pei, csi: *[..] Callee_Saved_Info) {
    cs_frame_size: u32 = 0;
    spill_slot_offset: s64 = RA_LOCAL_AREA_OFFSET + mfn.x86.tc_return_addr_delta;
    if mfn.x86.tc_return_addr_delta < 0 ra_fatal("unsupported: tail call return address delta");
    if pei.has_fp {
        spill_slot_offset -= RA_SLOT_SIZE;
        mfi_create_fixed_spill_stack_object(RA_SLOT_SIZE, spill_slot_offset);
        for csi.* {
            if x86_regs_overlap(it.reg, X86.RBP) { array_ordered_remove_by_index(csi, it_index); break; }
        }
    }
    i := csi.count - 1;
    while i >= 0 {
        defer i -= 1;
        r := csi.*[i].reg;
        if !ra_is_gr64_or_gr32(r) continue;
        spill_slot_offset -= RA_SLOT_SIZE;
        cs_frame_size += RA_SLOT_SIZE;
        csi.*[i].frame_idx = mfi_create_fixed_spill_stack_object(RA_SLOT_SIZE, spill_slot_offset);
    }
    mfn.x86.callee_saved_frame_size = cs_frame_size;
    mfn.frame.cv_bytes_of_callee_saved_registers = cs_frame_size;
    i = csi.count - 1;
    while i >= 0 {
        defer i -= 1;
        if !ra_is_gr64_or_gr32(csi.*[i].reg) ra_fatal("unsupported: non-GPR callee-saved register");
    }
}

// X86FrameLowering::spillCalleeSavedRegisters (GPRs only: pushes in reverse CSI order)
ra_x86_spill_callee_saved_registers :: (b: Mbb, before: Mi, csi: [] Callee_Saved_Info) {
    i := csi.count - 1;
    while i >= 0 {
        defer i -= 1;
        r := csi[i].reg;
        if !ra_is_gr64_or_gr32(r) continue;
        // UpdateLiveInCheckCanKill
        can_kill := true;
        for mfn.live_ins if it.phys == r can_kill = false;
        mbb_add_live_in(b, r);
        if can_kill for a: x86_reg_aliases(r) if a != r for mfn.live_ins if it.phys == a can_kill = false;
        p := ra_build_full(b, before, X86.PUSH64r);
        ra_add_reg(p, r, ifx can_kill then RA_KILL else 0);
        ra_mi_set_flag(p, MIF_FRAME_SETUP);
    }
}

ra_x86_restore_callee_saved_registers :: (b: Mbb, before: Mi, csi: [] Callee_Saved_Info) {
    for c: csi {
        if !ra_is_gr64_or_gr32(c.reg) continue;
        p := ra_build_full(b, before, X86.POP64r);
        ra_add_reg(p, c.reg, RA_DEFINE);
        ra_mi_set_flag(p, MIF_FRAME_DESTROY);
    }
}

// ---------------------------------------------------------------- frame object offsets
// AdjustStackOffset (stack grows down)
ra_adjust_stack_offset :: (fi: s64, offset: *s64, max_align: *u8) {
    o := mfi_object(fi);
    offset.* += o.size;
    if o.align_log2 > max_align.* max_align.* = o.align_log2;
    a := cast(s64) 1 << o.align_log2;
    offset.* = ra_align_to(offset.*, a);
    o.sp_offset = -offset.*;
}

ra_calculate_frame_object_offsets :: () {
    local_area := -RA_LOCAL_AREA_OFFSET;
    offset: s64 = local_area;
    for fi: mfi_object_index_begin()..-1 {
        if mfi_object(fi).stack_id != 0 continue;
        fixed_off := -mfi_object(fi).sp_offset;
        if fixed_off > offset offset = fixed_off;
    }
    max_align := mfn.frame.max_align_log2;
    for fi: mfi_object_index_begin()..mfi_object_index_end()-1 {
        o := mfi_object(fi);
        if !o.callee_saved_frame || o.stack_id != 0 continue;
        ra_adjust_stack_offset(fi, *offset, *max_align);
    }
    if mfn.frame.use_local_stack_allocation_block ra_fatal("unsupported: local stack allocation block");
    protected: [..] bool; protected.allocator = temp;
    array_resize(*protected, mfi_object_index_end());
    if mfn.frame.stack_protector_idx >= 0 {
        spi := mfn.frame.stack_protector_idx;
        if mfi_object(spi).stack_id != 0 ra_fatal("unsupported: stack protector on a non-default stack");
        ra_adjust_stack_offset(spi, *offset, *max_align);
        // SSPLayoutKind: 0 None, 1 LargeArray, 2 SmallArray, 3 AddrOf (MachineFrameInfo::SSPLayoutKind)
        for kind: u8.[1, 2, 3] {
            for i: 0..mfi_object_index_end()-1 {
                o := mfi_object(i);
                if o.callee_saved_frame || o.is_dead || i == spi || o.stack_id != 0 continue;
                if o.ssp_layout != kind continue;
                ra_adjust_stack_offset(i, *offset, *max_align);
                protected[i] = true;
            }
        }
    }
    objects: [..] s64; objects.allocator = temp;
    for i: 0..mfi_object_index_end()-1 {
        o := mfi_object(i);
        if o.callee_saved_frame || o.is_dead || i == mfn.frame.stack_protector_idx || protected[i] || o.stack_id != 0 continue;
        array_add(*objects, i);
    }
    // TFI.orderFrameObjects above -O0 (StackSymbolOrdering); no stack slot scavenging on X86
    if llc_opts.opt_level != 0 ra_x86_order_frame_objects(*objects);
    for i: objects ra_adjust_stack_offset(i, *offset, *max_align);
    // targetHandlesStackFrameRounding is false for X86
    if mfn.frame.adjusts_stack && ra_has_reserved_call_frame() offset += mfn.frame.max_call_frame_size;
    stack_align: s64;
    if mfn.frame.adjusts_stack || ra_mfi_has_var_sized_objects() stack_align = RA_STACK_ALIGN;
    else stack_align = RA_STACK_ALIGN;   // getTransientStackAlign == getStackAlign on X86
    if (cast(s64) 1 << max_align) > stack_align stack_align = cast(s64) 1 << max_align;
    offset = ra_align_to(offset, stack_align);
    mfn.frame.stack_size = cast(u64) (offset - local_area);
}

// X86FrameLowering::orderFrameObjects: by density (uses / size), ties by alignment, stable; reversed with a frame
// pointer and no realignment (the dense objects end up near the frame pointer)
ra_x86_order_frame_objects :: (objects: *[..] s64) {
    if objects.count == 0 return;
    Sort_Obj :: struct { valid: bool; index: s64; size: u64; align_log2: u8; uses: u64; }
    n := mfi_object_index_end();
    so := NewArray(n, Sort_Obj,, allocator = temp);
    for o: objects.* {
        so[o].valid = true;
        so[o].index = o;
        so[o].align_log2 = mfi_object(o).align_log2;
        sz := mfi_object(o).size;
        so[o].size = ifx sz <= 0 then cast(u64) 4 else cast(u64) sz;   // size 0 (variable-sized: ours -1) counts as 4
    }
    b := mfn.first_block;
    while b != MI_NONE {
        i := mbb(b).first;
        while i != MI_NONE {
            if !mi_is_debug_instr(i) for k: 0..mi_num_operands(i)-1 {
                op := mi_op(i, k);
                if op.kind != .FRAME_INDEX continue;
                idx := op.index;
                if idx >= 0 && idx < n && so[idx].valid so[idx].uses += 1;
            }
            i = mfn.instrs[i].next;
        }
        b = mbb(b).next;
    }
    less :: (a: Sort_Obj, b: Sort_Obj) -> bool {
        if !a.valid return false;
        if !b.valid return true;
        da := a.uses * b.size; db := b.uses * a.size;
        if da == db return a.align_log2 < b.align_log2;
        return da < db;
    }
    // stable_sort (insertion sort keeps equal elements in order)
    for i: 1..n-1 {
        x := so[i]; j := i - 1;
        while j >= 0 && less(x, so[j]) { so[j + 1] = so[j]; j -= 1; }
        so[j + 1] = x;
    }
    k := 0;
    for so { if !it.valid break; objects.*[k] = it.index; k += 1; }
    if !ra_has_stack_realignment() && ra_tfl_has_fp() {
        i := 0; j := objects.count - 1;
        while i < j { t := objects.*[i]; objects.*[i] = objects.*[j]; objects.*[j] = t; i += 1; j -= 1; }
    }
}

// ---------------------------------------------------------------- prologue / epilogue
ra_emit_prologue :: (pei: *Ra_Pei, b: Mbb) {
    pos := ra_mbb_first(b);
    stack_size := cast(s64) mfn.frame.stack_size;
    has_fp := pei.has_fp;
    needs_cfi := pei.needs_dwarf_cfi;
    if mfn.x86.tc_return_addr_delta != 0 ra_fatal("unsupported: tail call return address delta");
    if ra_fn_str_attr("probe-stack") != "" ra_fatal("unsupported: probe-stack");
    if mfn.ir_func != NONE && glob(mfn.ir_func).cc == 83 /* CallingConv::X86_INTR */ ra_fatal("unsupported: x86_intrcc");
    // red zone
    realign := ra_has_stack_realignment();
    max_align := ra_max_align();
    if ra_has_red_zone() && !realign && !ra_mfi_has_var_sized_objects() && !mfn.frame.adjusts_stack && !mfn.frame.has_copy_implicit_def {
        min_size := cast(s64) mfn.x86.callee_saved_frame_size - mfn.x86.tc_return_addr_delta;
        if has_fp min_size += RA_SLOT_SIZE;
        mfn.x86.uses_red_zone = min_size > 0 || stack_size > 0;
        stack_size = max(min_size, ifx stack_size > 128 then stack_size - 128 else 0);
        mfn.frame.stack_size = cast(u64) stack_size;
    }
    num_bytes: s64 = 0;
    stack_growth: s64 = -RA_SLOT_SIZE;
    if has_fp {
        frame_size := stack_size - RA_SLOT_SIZE;
        num_bytes = frame_size - mfn.x86.callee_saved_frame_size;
        // Callee-saved registers are pushed on stack before the stack is realigned.
        if realign num_bytes = ra_align_to(num_bytes, max_align);
        p := ra_build_full(b, pos, X86.PUSH64r);
        ra_add_reg(p, X86.RBP, RA_KILL);
        ra_mi_set_flag(p, MIF_FRAME_SETUP);
        if needs_cfi {
            ra_build_cfi(b, pos, ra_cfi_def_cfa_offset(-2 * stack_growth), MIF_FRAME_SETUP);
            ra_build_cfi(b, pos, ra_cfi_offset(ra_dwarf_reg(X86.RBP), 2 * stack_growth), MIF_FRAME_SETUP);
        }
        m := ra_build_full(b, pos, X86.MOV64rr);
        ra_add_reg(m, X86.RBP, RA_DEFINE);
        ra_add_reg(m, X86.RSP, 0);
        ra_mi_set_flag(m, MIF_FRAME_SETUP);
        if needs_cfi ra_build_cfi(b, pos, ra_cfi_def_cfa_register(ra_dwarf_reg(X86.RBP)), MIF_FRAME_SETUP);
    } else {
        num_bytes = stack_size - mfn.x86.callee_saved_frame_size;
    }
    mfn.frame.offset_adjustment = ifx has_fp && realign then -num_bytes else -stack_size;
    pushed_regs := false;
    stack_offset := 2 * stack_growth;
    while pos != MI_NONE && ra_mi_has_flag(pos, MIF_FRAME_SETUP) && ra_mi_opcode(pos) == X86.PUSH64r {
        pushed_regs = true;
        pos = ra_mi_next(pos);
        if !has_fp && needs_cfi {
            ra_build_cfi(b, pos, ra_cfi_def_cfa_offset(-stack_offset), MIF_FRAME_SETUP);
            stack_offset += stack_growth;
        }
    }
    // Realign stack after we pushed callee-saved registers (so that we'll be able to calculate their offsets from
    // the frame pointer): BuildStackAlignAND
    if realign {
        assert(has_fp, "There should be a frame pointer if stack is realigned.");
        a := ra_build_full(b, pos, X86.AND64ri32);
        ra_add_reg(a, X86.RSP, RA_DEFINE);
        ra_add_reg(a, X86.RSP, 0);
        ra_add_imm(a, -max_align);
        ra_mi_set_flag(a, MIF_FRAME_SETUP);
        ra_mo_set_dead(ra_op(a, 3), true);   // The EFLAGS implicit def is dead.
    }
    // mergeSPUpdates with the previous instruction (doMergeWithPrevious = true): NumBytes - Offset
    merged, new_pos := ra_merge_sp_updates_sub(b, pos, num_bytes);
    num_bytes = merged; pos = new_pos;
    if num_bytes ra_emit_sp_update(pei, b, pos, -num_bytes, false);
    // skip the remaining frame-setup instructions
    while pos != MI_NONE && ra_mi_has_flag(pos, MIF_FRAME_SETUP) pos = ra_mi_next(pos);
    // If we need a base pointer, set it up here: whatever the value of the stack pointer is at this point. Any
    // variable size objects will be allocated after this, so we can still use the base pointer to reference locals.
    if ra_tfl_has_base_pointer() {
        m := ra_build_full(b, pos, X86.MOV64rr);
        ra_add_reg(m, RA_BASE_PTR, RA_DEFINE);
        ra_add_reg(m, X86.RSP, 0);
        ra_mi_set_flag(m, MIF_FRAME_SETUP);
    }
    if ((!has_fp && num_bytes) || pushed_regs) && needs_cfi {
        if !has_fp && num_bytes ra_build_cfi(b, pos, ra_cfi_def_cfa_offset(stack_size - stack_growth), MIF_FRAME_SETUP);
        // emitCalleeSavedFrameMoves(IsPrologue = true)
        for c: mfn.frame.csi ra_build_cfi(b, pos, ra_cfi_offset(ra_dwarf_reg(c.reg), mfi_object(c.frame_idx).sp_offset));
    }
}

// mergeSPUpdates(MBB, MBBI, [NumBytes](Offset) { return NumBytes - Offset; }, true)
ra_merge_sp_updates_sub :: (b: Mbb, pos: Mi, num_bytes: s64) -> s64, Mi {
    // CalcNewOffset(Offset) = NumBytes - Offset; ra_merge_sp_updates computes add + Offset, so negate around it
    v, p := ra_merge_sp_updates(b, pos, -num_bytes, true);
    return -v, p;
}

ra_emit_epilogue :: (pei: *Ra_Pei, b: Mbb) {
    terminator := ra_mbb_first_terminator(b);
    pos := terminator;
    stack_size := cast(s64) mfn.frame.stack_size;
    cs_size := cast(s64) mfn.x86.callee_saved_frame_size;
    has_fp := pei.has_fp;
    needs_cfi := pei.needs_dwarf_cfi;
    num_bytes: s64;
    realign := ra_has_stack_realignment();
    if has_fp {
        num_bytes = stack_size - RA_SLOT_SIZE - cs_size;
        // Callee-saved registers were pushed on stack before the stack was realigned.
        if realign num_bytes = ra_align_to(stack_size - RA_SLOT_SIZE, ra_max_align());
    } else num_bytes = stack_size - cs_size;
    after_pop := pos;
    if has_fp {
        p := ra_build_full(b, pos, X86.POP64r);
        ra_add_reg(p, X86.RBP, RA_DEFINE);
        ra_mi_set_flag(p, MIF_FRAME_DESTROY);
        if needs_cfi {
            ra_build_cfi(b, pos, ra_cfi_def_cfa(ra_dwarf_reg(X86.RSP), RA_SLOT_SIZE), MIF_FRAME_DESTROY);
            if ra_mbb_succ_count(b) != 0 && !ra_mbb_is_return_block(b) {
                ra_build_cfi(b, after_pop, ra_cfi_restore(ra_dwarf_reg(X86.RBP)), MIF_FRAME_DESTROY);
                // --MBBI; --AfterPop: the restore CFI went before AfterPop, so both now point at it
                after_pop = ifx after_pop == MI_NONE then ra_mbb_last(b) else ra_mi_prev(after_pop);
                pos = ifx pos == MI_NONE then ra_mbb_last(b) else ra_mi_prev(pos);   // see below: MBBI is re-derived from the POP
            }
        }
        // MBBI ends up at the POP (each BuildMI before MBBI followed by --MBBI)
        pos = p;
    }
    // scan back over the CSR pops
    first_cs_pop := pos;
    m := pos;
    while m != ra_mbb_first(b) {
        pi := ifx m == MI_NONE then ra_mbb_last(b) else ra_mi_prev(m);
        opc := ra_mi_opcode(pi);
        if opc != X86.DBG_VALUE && !mcid_has(opc, MCID.Terminator) {
            if !ra_mi_has_flag(pi, MIF_FRAME_DESTROY) || (opc != X86.POP64r && opc != X86.ADD64ri32 && opc != X86.LEA64r && opc != X86.BTR64ri8)
                break;
            first_cs_pop = pi;
        }
        m = pi;
    }
    pos = first_cs_pop;
    if num_bytes || ra_mfi_has_var_sized_objects() {
        num_bytes, pos = ra_merge_sp_updates(b, pos, num_bytes, true);
    }
    if realign || ra_mfi_has_var_sized_objects() {
        if realign pos = first_cs_pop;
        lea_amount := -cs_size;
        if lea_amount != 0 {
            i := ra_build_full(b, pos, X86.LEA64r);
            ra_add_reg(i, X86.RSP, RA_DEFINE);
            ra_add_reg_offset(i, X86.RBP, false, lea_amount);
        } else {
            i := ra_build_full(b, pos, X86.MOV64rr);
            ra_add_reg(i, X86.RSP, RA_DEFINE);
            ra_add_reg(i, X86.RBP, 0);
        }
    } else if num_bytes {
        ra_emit_sp_update(pei, b, pos, num_bytes, true);
        if !has_fp && needs_cfi
            ra_build_cfi(b, pos, ra_cfi_def_cfa_offset(cs_size + RA_SLOT_SIZE), MIF_FRAME_DESTROY);
    }
    if !has_fp && needs_cfi {
        m = first_cs_pop;
        offset := -cs_size - RA_SLOT_SIZE;
        while m != MI_NONE {
            opc := ra_mi_opcode(m);
            m = ra_mi_next(m);
            if opc == X86.POP64r {
                offset += RA_SLOT_SIZE;
                ra_build_cfi(b, m, ra_cfi_def_cfa_offset(-offset), MIF_FRAME_DESTROY);
            }
        }
    }
    if needs_cfi && ra_mbb_succ_count(b) != 0 {
        for c: mfn.frame.csi ra_build_cfi(b, after_pop, ra_cfi_restore(ra_dwarf_reg(c.reg)));
    }
}

// ---------------------------------------------------------------- frame index elimination
// X86FrameLowering::getFrameIndexReference (not Win64). We can't calculate offsets from the frame pointer if the
// stack is realigned: locals then go through the stack or base pointer (fixed objects still through RBP).
ra_get_frame_index_reference :: (pei: *Ra_Pei, fi: s64) -> s64, u32 {
    is_fixed := mfi_is_fixed(fi);
    frame_reg: u32;
    if ra_tfl_has_base_pointer() frame_reg = ifx is_fixed then cast(u32) X86.RBP else RA_BASE_PTR;
    else if ra_has_stack_realignment() frame_reg = ifx is_fixed then cast(u32) X86.RBP else X86.RSP;
    else frame_reg = ifx pei.has_fp then cast(u32) X86.RBP else X86.RSP;
    offset := mfi_object(fi).sp_offset - RA_LOCAL_AREA_OFFSET;
    if frame_reg == X86.RBP {
        offset += RA_SLOT_SIZE;
        if mfn.x86.tc_return_addr_delta < 0 offset -= mfn.x86.tc_return_addr_delta;
        return offset, frame_reg;
    }
    return offset + cast(s64) mfn.frame.stack_size, frame_reg;
}

// X86RegisterInfo::eliminateFrameIndex
ra_eliminate_frame_index :: (pei: *Ra_Pei, i: Mi, sp_adj: s64, fi_op: u32) {
    fi := mfn.operands[ra_op(i, fi_op)].index;
    fi_offset: s64;
    base: u32;
    if ra_mi_is_return(i) {
        base = X86.RSP;
        fi_offset = mfi_object(fi).sp_offset - RA_LOCAL_AREA_OFFSET;
    } else {
        fi_offset, base = ra_get_frame_index_reference(pei, fi);
    }
    opc := ra_mi_opcode(i);
    if opc == X86.LOCAL_ESCAPE || opc == X86.STACKMAP || opc == X86.PATCHPOINT ra_fatal("unsupported: frame index in LOCAL_ESCAPE/STACKMAP/PATCHPOINT");
    // ChangeToRegister(BasePtr, isDef = false)
    o := ra_op(i, fi_op);
    op := *mfn.operands[o];
    op.kind = .REGISTER; op.flags = 0; op.sub_reg = 0; op.target_flags = 0; op.reg = 0; op.index = 0;
    mo_set_reg(o, base);
    if base == X86.RSP fi_offset += sp_adj;
    disp := ra_op(i, fi_op + 3);
    if mfn.operands[disp].kind == .IMMEDIATE {
        off := mfn.operands[disp].imm + fi_offset;
        if off < -0x8000_0000 || off > 0x7fff_ffff ra_fatal("unsupported: frame offset does not fit in 32 bits");
        if off != 0 || !ra_try_optimize_lea_to_mov(i) mfn.operands[disp].imm = off;
    } else {
        mfn.operands[disp].imm += fi_offset;   // setOffset on a global / constant-pool displacement
    }
}

// tryOptimizeLEAtoMOV: 'lea (%rsp), %reg' -> 'mov %rsp, %reg'
ra_try_optimize_lea_to_mov :: (i: Mi) -> bool {
    opc := ra_mi_opcode(i);
    if (opc != X86.LEA32r && opc != X86.LEA64r && opc != X86.LEA64_32r) || ra_mo_imm(ra_op(i, 2)) != 1 ||
       ra_mo_reg(ra_op(i, 3)) != 0 || ra_mo_imm(ra_op(i, 4)) != 0 || ra_mo_reg(ra_op(i, 5)) != 0 return false;
    base := ra_mo_reg(ra_op(i, 1));
    if opc == X86.LEA64_32r base = x86_get_sub_reg(base, X86.sub_32bit);
    x86_copy_phys_reg(ra_mi_parent(i), i, ra_mo_reg(ra_op(i, 0)), base, ra_mo_is_kill(ra_op(i, 1)));
    ra_mi_erase(i);
    return true;
}

ra_replace_frame_indices :: (pei: *Ra_Pei) {
    b := ra_mf_first_block();
    while b != MBB_NONE {
        sp_adj := ra_align_to(mfn.blocks[b].call_frame_size, RA_STACK_ALIGN);
        inside_call_sequence := false;
        i := ra_mbb_first(b);
        while i != MI_NONE {
            if ra_is_frame_instr(i) {
                inside_call_sequence = ra_mi_opcode(i) == X86.ADJCALLSTACKDOWN64;
                sp_adj += ra_get_sp_adjust(i);
                i = ra_eliminate_call_frame_pseudo(pei, i);
                continue;
            }
            // eliminateFrameIndex may erase `i` (LEA -> MOV): remember the neighbourhood like LLVM's --I
            prev := ra_mi_prev(i);
            did_finish := true;
            if ra_nops(i) for k: 0..ra_nops(i)-1 {
                if mfn.operands[ra_op(i, k)].kind != .FRAME_INDEX continue;
                if ra_mi_is_debug_instr(i) ra_fatal("unsupported: frame index in a debug instruction");
                ra_eliminate_frame_index(pei, i, sp_adj, k);
                did_finish = false;
                break;
            }
            if !did_finish {
                // the instruction may have been replaced; resume after the previous position (re-scanning it)
                i = ifx prev == MI_NONE then ra_mbb_first(b) else ra_mi_next(prev);
                // a rewritten instruction has no frame index left in its first FI operand; loop re-scans it
                continue;
            }
            if inside_call_sequence sp_adj += ra_get_sp_adjust(i);
            i = ra_mi_next(i);
        }
        mfn.blocks[b].call_frame_size = 0;
        b = ra_mbb_next(b);
    }
}

// ---------------------------------------------------------------- PEIImpl::run
ra_pei_run :: () {
    pei: Ra_Pei;
    pei.save_blocks.allocator = temp;
    pei.restore_blocks.allocator = temp;
    pei.has_fp = ra_tfl_has_fp();
    pei.needs_dwarf_cfi = ra_needs_frame_moves();
    ra_init_reserved(*pei.reserved);
    // spillFPBP: only acts on calls clobbering FP/BP (no such calling conventions for us). An inline asm that uses or
    // clobbers the base pointer would need X86ArgumentStackSlotRebase / spillFPBP's inline-asm handling.
    if ra_tfl_has_base_pointer() {
        b := ra_mf_first_block();
        while b != MBB_NONE {
            i := ra_mbb_first(b);
            while i != MI_NONE {
                if ra_mi_opcode(i) == X86.INLINEASM for k: 0..ra_nops(i)-1 {
                    o := ra_op(i, k);
                    if ra_mo_is_reg(o) && ra_mo_reg(o) != 0 && !mreg_is_virtual(ra_mo_reg(o)) && x86_regs_overlap(ra_mo_reg(o), RA_BASE_PTR)
                        ra_fatal("unsupported: inline asm using the base pointer register (RBX) in a function with a base pointer");
                }
                i = ra_mi_next(i);
            }
            b = ra_mbb_next(b);
        }
    }
    ra_calculate_call_frame_info(*pei);
    // calculateSaveRestoreBlocks: the shrink-wrapping points (pr_shrink_wrap.jai) if any, else entry + returns
    if mfn.frame.save_point != MI_NONE {
        array_add(*pei.save_blocks, mfn.frame.save_point);
        rb := mfn.frame.restore_point;
        if ra_mbb_succ_count(rb) != 0 || ra_mbb_is_return_block(rb) array_add(*pei.restore_blocks, rb);
    } else {
        array_add(*pei.save_blocks, ra_mf_first_block());
        b := ra_mf_first_block();
        while b != MBB_NONE {
            if mfn.blocks[b].is_eh_funclet_entry ra_fatal("unsupported: EH funclets");
            if ra_mbb_is_return_block(b) array_add(*pei.restore_blocks, b);
            b = ra_mbb_next(b);
        }
    }
    ra_spill_callee_saved_regs(*pei);
    // processFunctionBeforeFrameFinalized: nothing for x86-64 SysV without funclets (the 32-bit estimate check
    // needs a scavenging slot; we fail loudly on huge frames instead)
    ra_calculate_frame_object_offsets();
    if !fn_has_fn_attr(mfn.ir_func, .Naked) {
        for pei.save_blocks ra_emit_prologue(*pei, it);
        for pei.restore_blocks ra_emit_epilogue(*pei, it);
    }
    // needsFrameIndexResolution: hasStackObjects() || HasPushSequences
    if mfn.frame.objects.count || mfn.x86.has_push_sequences ra_replace_frame_indices(*pei);
    array_free(pei.reserved);
}
