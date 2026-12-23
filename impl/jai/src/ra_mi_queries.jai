// MachineInstr / MachineOperand queries the machine passes share (MachineInstr.h/.cpp, MachineOperand.cpp,
// MachineMemOperand, PseudoSourceValue::isConstant) and LiveRegUnits (LiveRegUnits.h/.cpp).
// Ported from llvm/lib/CodeGen/MachineInstr.cpp, llvm/include/llvm/CodeGen/MachineInstr.h,
// llvm/lib/CodeGen/LiveRegUnits.cpp.

// InlineAsm::MIOp_ExtraInfo and the Extra_* bits (InlineAsm.h)
IA_MIOP_EXTRA_INFO     :: 1;
// (the IA_EXTRA_* bits are in sd_inline_asm.jai)

mi_opc :: inline (i: Mi) -> u32 { return mfn.instrs[i].opcode; }
mi_is_phi :: inline (i: Mi) -> bool { return mfn.instrs[i].opcode == X86.PHI; }
mi_is_copy :: inline (i: Mi) -> bool { return mfn.instrs[i].opcode == X86.COPY; }
mi_is_inline_asm :: inline (i: Mi) -> bool { o := mfn.instrs[i].opcode; return o == X86.INLINEASM || o == X86.INLINEASM_BR; }
mi_is_implicit_def :: inline (i: Mi) -> bool { return mfn.instrs[i].opcode == X86.IMPLICIT_DEF; }
mi_is_label :: (i: Mi) -> bool { o := mi_opc(i); return o == X86.EH_LABEL || o == X86.GC_LABEL || o == X86.ANNOTATION_LABEL; }
mi_is_cfi :: inline (i: Mi) -> bool { return mi_opc(i) == X86.CFI_INSTRUCTION; }
mi_is_position :: (i: Mi) -> bool { return mi_is_label(i) || mi_is_cfi(i); }
mi_is_lifetime_marker :: (i: Mi) -> bool { o := mi_opc(i); return o == X86.LIFETIME_START || o == X86.LIFETIME_END; }
mi_is_terminator :: inline (i: Mi) -> bool { return mcid_is_terminator(mi_opc(i)); }
mi_is_call :: inline (i: Mi) -> bool { return mcid_is_call(mi_opc(i)); }
mi_is_branch :: inline (i: Mi) -> bool { return mcid_is_branch(mi_opc(i)); }
mi_is_return :: inline (i: Mi) -> bool { return mcid_is_return(mi_opc(i)); }
mi_is_barrier :: inline (i: Mi) -> bool { return mcid_is_barrier(mi_opc(i)); }
mi_is_convergent :: (i: Mi) -> bool {
    if mi_is_inline_asm(i) && (mi_op(i, IA_MIOP_EXTRA_INFO).imm & IA_EXTRA_IS_CONVERGENT) return true;
    return mcid_has(mi_opc(i), MCID.Convergent);
}
mi_is_not_duplicable :: inline (i: Mi) -> bool { return mcid_has(mi_opc(i), MCID.NotDuplicable); }
mi_is_move_imm :: inline (i: Mi) -> bool { return mcid_has(mi_opc(i), MCID.MoveImm); }
mi_is_as_cheap_as_a_move_desc :: inline (i: Mi) -> bool { return mcid_has(mi_opc(i), MCID.CheapAsAMove); }
// MachineInstr::isCopyLike: COPY or SUBREG_TO_REG
mi_is_copy_like :: (i: Mi) -> bool { o := mi_opc(i); return o == X86.COPY || o == X86.SUBREG_TO_REG; }
mi_is_full_copy :: (i: Mi) -> bool { return mi_is_copy(i) && mi_op(i, 0).sub_reg == 0 && mi_op(i, 1).sub_reg == 0; }

mi_may_load :: (i: Mi) -> bool {
    if mi_is_inline_asm(i) && (mi_op(i, IA_MIOP_EXTRA_INFO).imm & IA_EXTRA_MAY_LOAD) return true;
    return mcid_may_load(mi_opc(i));
}
mi_may_store :: (i: Mi) -> bool {
    if mi_is_inline_asm(i) && (mi_op(i, IA_MIOP_EXTRA_INFO).imm & IA_EXTRA_MAY_STORE) return true;
    return mcid_may_store(mi_opc(i));
}
mi_may_load_or_store :: (i: Mi) -> bool { return mi_may_load(i) || mi_may_store(i); }

mi_has_unmodeled_side_effects :: (i: Mi) -> bool {
    if mcid_has_unmodeled_side_effects(mi_opc(i)) return true;
    if mi_is_inline_asm(i) && (mi_op(i, IA_MIOP_EXTRA_INFO).imm & IA_EXTRA_HAS_SIDE_EFFECTS) return true;
    return false;
}

mi_may_raise_fp_exception :: (i: Mi) -> bool {
    return mcid_has(mi_opc(i), MCID.MayRaiseFPException) && !(mfn.instrs[i].flags & MIF_NO_FP_EXCEPT);
}

// MachineMemOperand::isUnordered: not volatile, NotAtomic or Unordered
mmo_is_unordered :: (m: *Mach_Mem_Operand) -> bool {
    return !(m.flags & MMO_VOLATILE) && m.ordering <= 1 && m.failure_ordering <= 1;
}

mi_has_ordered_memory_ref :: (i: Mi) -> bool {
    if !mi_may_store(i) && !mi_may_load(i) && !mi_is_call(i) && !mi_has_unmodeled_side_effects(i) return false;
    if !mfn.instrs[i].mem_ops.count return true;
    for mfn.instrs[i].mem_ops if !mmo_is_unordered(*mfn.mem_operands[it]) return true;
    return false;
}

// MachineFrameInfo::isImmutableObjectIndex
mfi_is_immutable_object_index :: (fi: s64) -> bool {
    if mfn.frame.has_tail_call return false;
    return mfi_object(fi).is_immutable;
}

// PseudoSourceValue::isConstant
mmo_psv_is_constant :: (m: *Mach_Mem_Operand) -> bool {
    if m.ptr_kind == {
        case .CONSTANT_POOL; #through;
        case .GOT; #through;
        case .JUMP_TABLE; return true;
        case .FIXED_STACK; return mfi_is_immutable_object_index(m.ptr_fi);
    }
    return false;
}

mi_is_dereferenceable_invariant_load :: (i: Mi) -> bool {
    if !mi_may_load(i) return false;
    if !mfn.instrs[i].mem_ops.count return false;
    for mfn.instrs[i].mem_ops {
        m := *mfn.mem_operands[it];
        if !mmo_is_unordered(m) return false;
        if m.flags & MMO_STORE return false;
        if (m.flags & MMO_INVARIANT) && (m.flags & MMO_DEREFERENCEABLE) continue;
        if m.ptr_kind != .NONE && m.ptr_kind != .IR_VALUE && mmo_psv_is_constant(m) continue;
        return false;
    }
    return true;
}

mi_is_load_fold_barrier :: (i: Mi) -> bool {
    return mi_may_store(i) || mi_is_call(i) || (mi_has_unmodeled_side_effects(i) && mi_opc(i) != X86.PSEUDO_PROBE);
}

// MachineInstr::isSafeToMove
mi_is_safe_to_move :: (i: Mi, saw_store: *bool) -> bool {
    if mi_may_store(i) || mi_is_call(i) || mi_is_phi(i) || mi_has_ordered_memory_ref(i) {
        saw_store.* = true;
        return false;
    }
    if mi_is_position(i) || mi_is_debug_instr(i) || mi_is_terminator(i) || mi_opc(i) == X86.JUMP_TABLE_DEBUG_INFO
        return false;
    if mi_may_raise_fp_exception(i) || mcid_has_unmodeled_side_effects(mi_opc(i)) || mi_is_inline_asm(i) return false;
    if mi_may_load(i) && !mi_is_dereferenceable_invariant_load(i) return !saw_store.*;
    return true;
}

mi_would_be_trivially_dead :: (i: Mi) -> bool {
    o := mi_opc(i);
    if o == X86.LOCAL_ESCAPE || o == X86.FAKE_USE return false;
    if mi_is_lifetime_marker(i) return false;
    saw_store := false;
    return mi_is_phi(i) || mi_is_safe_to_move(i, *saw_store);
}

// MachineInstr::isDead(MRI, LivePhysRegs); live = null: every physreg def counts as live
mi_is_dead :: (i: Mi, live: *Live_Reg_Units = null) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) continue;
        r := op.reg;
        if mreg_is_physical(r) {
            if !live || !lru_available(live, r) || mri_is_reserved(r) return false;
        } else if mreg_is_virtual(r) {
            if op.flags & MO_DEAD continue;
            o := mri_reg_list_head(r);
            while o != MI_NONE {
                u := *mfn.operands[o];
                if !(u.flags & MO_DEF) && !(u.flags & MO_DEBUG) && u.parent != i return false;
                o = u.reg_next;
            }
        }
    }
    if mi_is_inline_asm(i) return false;
    if mi_is_lifetime_marker(i) return true;
    return mi_would_be_trivially_dead(i);
}

mi_all_defs_are_dead :: (i: Mi) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) continue;
        if !(op.flags & MO_DEAD) return false;
    }
    return true;
}

// MachineOperand::isIdenticalTo (register masks compared by contents)
mo_is_identical_to :: (a: *Mach_Operand, b: *Mach_Operand) -> bool {
    if a.kind != b.kind || a.target_flags != b.target_flags return false;
    if a.kind == {
        case .REGISTER;
            return a.reg == b.reg && ((a.flags & MO_DEF) == (b.flags & MO_DEF)) && a.sub_reg == b.sub_reg;
        case .IMMEDIATE; return a.imm == b.imm;
        case .CIMMEDIATE; #through;
        case .FP_IMMEDIATE; return a.value == b.value;
        case .MBB; return a.index == b.index;
        case .FRAME_INDEX; return a.index == b.index;
        case .CONSTANT_POOL_INDEX; #through;
        case .TARGET_INDEX; return a.index == b.index && a.imm == b.imm;
        case .JUMP_TABLE_INDEX; return a.index == b.index;
        case .GLOBAL_ADDRESS; #through;
        case .BLOCK_ADDRESS; return a.value == b.value && a.imm == b.imm;
        case .EXTERNAL_SYMBOL; return a.sym == b.sym && a.imm == b.imm;
        case .REGISTER_MASK; #through;
        case .REGISTER_LIVE_OUT;
            if a.index == b.index return true;
            ma := mfn.reg_masks[a.index]; mb := mfn.reg_masks[b.index];
            if ma.count != mb.count return false;
            for ma if it != mb[it_index] return false;
            return true;
        case .MC_SYMBOL; return a.sym == b.sym;
        case .METADATA; return a.value == b.value;
        case .CFI_INDEX; #through;
        case .INTRINSIC_ID; #through;
        case .PREDICATE; return a.index == b.index;
        case .DBG_INSTR_REF; return a.index == b.index && a.index2 == b.index2;
    }
    return false;
}

// MachineInstr::MICheckType
Mi_Check_Type :: enum u8 { CHECK_DEFS; CHECK_KILL_DEAD; IGNORE_DEFS; IGNORE_VREG_DEFS; }

// MachineInstr::isIdenticalTo (no bundles, no call-site info / CFI types / deactivation symbols)
mi_is_identical_to :: (a: Mi, b: Mi, check: Mi_Check_Type = .CHECK_DEFS) -> bool {
    if mi_opc(a) != mi_opc(b) || mi_num_operands(a) != mi_num_operands(b) return false;
    for k: 0..mi_num_operands(a)-1 {
        x := mi_op(a, k); y := mi_op(b, k);
        if x.kind != .REGISTER { if !mo_is_identical_to(x, y) return false; continue; }
        if x.flags & MO_DEF {
            if check == .IGNORE_DEFS continue;
            if check == .IGNORE_VREG_DEFS {
                if !mreg_is_virtual(x.reg) || !mreg_is_virtual(y.reg)
                    if !mo_is_identical_to(x, y) return false;
            } else {
                if !mo_is_identical_to(x, y) return false;
                if check == .CHECK_KILL_DEAD && ((x.flags & MO_DEAD) != (y.flags & MO_DEAD)) return false;
            }
        } else {
            if !mo_is_identical_to(x, y) return false;
            if check == .CHECK_KILL_DEAD && ((x.flags & MO_KILL) != (y.flags & MO_KILL)) return false;
        }
    }
    if mi_is_debug_instr(a) && mfn.instrs[a].debug_loc != NONE && mfn.instrs[b].debug_loc != NONE &&
       mfn.instrs[a].debug_loc != mfn.instrs[b].debug_loc return false;
    if mfn.instrs[a].pre_sym != mfn.instrs[b].pre_sym || mfn.instrs[a].post_sym != mfn.instrs[b].post_sym return false;
    return true;
}

// MachineOperand::readsReg: a use that is not undef and not an internal read
mo_reads_reg :: inline (o: *Mach_Operand) -> bool {
    return o.kind == .REGISTER && !(o.flags & MO_DEF) && !(o.flags & MO_UNDEF) && !(o.flags & MO_INTERNAL_READ);
}

// MachineRegisterInfo::isReserved (X86RegisterInfo::getReservedRegs, computed once)
mri_reserved_cache: [..] bool;
mri_is_reserved :: (r: Mreg) -> bool {
    if !mri_reserved_cache.count ra_init_reserved(*mri_reserved_cache);
    return r < cast(u32) mri_reserved_cache.count && mri_reserved_cache[r];
}

// MachineBasicBlock::isReturnBlock: ends in a return
mbb_is_return_block :: (b: Mbb) -> bool {
    l := mfn.blocks[b].last;
    return l != MI_NONE && mi_is_return(l);
}

// ---------------------------------------------------------------- LiveRegUnits
Live_Reg_Units :: struct {
    units: [X86_NUM_REG_UNITS] bool;
}
lru_clear :: (l: *Live_Reg_Units) { for * l.units it.* = false; }
lru_add_reg :: (l: *Live_Reg_Units, r: Mreg) { for x86_reg_regunits(r) l.units[it] = true; }
lru_remove_reg :: (l: *Live_Reg_Units, r: Mreg) { for x86_reg_regunits(r) l.units[it] = false; }
lru_available :: (l: *Live_Reg_Units, r: Mreg) -> bool { for x86_reg_regunits(r) if l.units[it] return false; return true; }
// removeRegsNotPreserved: units of every clobbered register (LLVM iterates unit roots; masks are closed under
// sub-registers, so the result is the same)
lru_remove_regs_not_preserved :: (l: *Live_Reg_Units, mask_index: s64) {
    for lru_clobbered_units(mask_index) l.units[it] = false;
}
lru_add_regs_in_mask :: (l: *Live_Reg_Units, mask_index: s64) {
    for lru_clobbered_units(mask_index) l.units[it] = true;
}
// The units of the registers a regmask clobbers, in ascending order. Every call gets its own copy of the mask in
// mfn.reg_masks, but there are only a few distinct masks: their unit lists are kept (by content) for the whole run.
Lru_Mask_Units :: struct { mask: [] u32; units: [] u8; }
lru_mask_units_cache: [..] Lru_Mask_Units;
lru_clobbered_units :: (mask_index: s64) -> [] u8 {
    mask := mfn.reg_masks[mask_index];
    for lru_mask_units_cache {
        if it.mask.count != mask.count continue;
        same := true;
        for w: mask if it.mask[it_index] != w { same = false; break; }
        if same return it.units;
    }
    clobbered: [X86_NUM_REG_UNITS] bool;
    for r: 1..X86.NUM_TARGET_REGS-1 if !((mask[r / 32] >> (r % 32)) & 1) for x86_reg_regunits(cast(u32) r) clobbered[it] = true;
    #assert X86_NUM_REG_UNITS <= 256;
    n := 0;
    for clobbered if it n += 1;
    e: Lru_Mask_Units;
    e.mask = NewArray(mask.count, u32, initialized = false,, allocator = context.default_allocator);
    for mask e.mask[it_index] = it;
    e.units = NewArray(n, u8, initialized = false,, allocator = context.default_allocator);
    n = 0;
    for clobbered if it { e.units[n] = cast(u8) it_index; n += 1; }
    if !lru_mask_units_cache.allocator.proc lru_mask_units_cache.allocator = context.default_allocator;
    array_add(*lru_mask_units_cache, e);
    return e.units;
}
lru_step_backward :: (l: *Live_Reg_Units, i: Mi) {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER { if (op.flags & MO_DEF) && mreg_is_physical(op.reg) lru_remove_reg(l, op.reg); }
        else if op.kind == .REGISTER_MASK lru_remove_regs_not_preserved(l, op.index);
    }
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if mo_reads_reg(op) && mreg_is_physical(op.reg) lru_add_reg(l, op.reg);
    }
}
lru_accumulate :: (l: *Live_Reg_Units, i: Mi) {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER {
            if !mreg_is_physical(op.reg) continue;
            if (op.flags & MO_DEF) || mo_reads_reg(op) lru_add_reg(l, op.reg);
        } else if op.kind == .REGISTER_MASK lru_add_regs_in_mask(l, op.index);
    }
}
// addPristines: nothing while the callee-saved info is not computed (before PEI)
lru_add_pristines :: (l: *Live_Reg_Units) {
    if !mfn.frame.csi_valid return;
    pristine: Live_Reg_Units;
    lru_add_callee_saved_regs(*pristine);
    for mfn.frame.csi lru_remove_reg(*pristine, it.reg);
    lru_add_units(l, *pristine);
}
// addUnits(BitVector): the bool rows are ORed eight units at a time (LLVM's BitVector |=)
lru_add_units :: (l: *Live_Reg_Units, o: *Live_Reg_Units) {
    W :: X86_NUM_REG_UNITS / 8;
    dst := cast(*u64) l.units.data; src := cast(*u64) o.units.data;
    for w: 0..W-1 dst[w] |= src[w];
    for u: W*8..X86_NUM_REG_UNITS-1 if o.units[u] l.units[u] = true;
}
lru_add_callee_saved_regs :: (l: *Live_Reg_Units) {
    for csr: ra_callee_saved_regs() {
        if csr == 0 break;
        found := false; restored := true;
        for mfn.frame.csi if it.reg == csr { found = true; restored = it.restored; break; }
        if !found || restored lru_add_reg(l, csr);
    }
}
// addLiveOuts: pristines + the successors' live-ins (+ callee-saved regs of a return block when CSI is valid)
lru_add_live_outs :: (l: *Live_Reg_Units, b: Mbb) {
    lru_add_pristines(l);
    for s: mfn.blocks[b].succs for mfn.blocks[s].live_ins lru_add_reg(l, it.reg);
    if mbb_is_return_block(b) && mfn.frame.csi_valid lru_add_callee_saved_regs(l);
}
lru_add_live_ins :: (l: *Live_Reg_Units, b: Mbb) {
    lru_add_pristines(l);
    for mfn.blocks[b].live_ins lru_add_reg(l, it.reg);
}

// ---------------------------------------------------------------- AnalyzePhysRegInBundle, computeRegisterLiveness
Phys_Reg_Info :: struct {
    clobbered, defined, fully_defined, read, fully_read, dead_def, partial_dead_def, killed: bool;
}

// llvm::AnalyzePhysRegInBundle (MachineInstrBundle.cpp) for an unbundled instruction
mi_analyze_phys_reg :: (i: Mi, reg: Mreg) -> Phys_Reg_Info {
    all_defs_dead := true;
    pri: Phys_Reg_Info;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER_MASK {
            mask := mfn.reg_masks[op.index];
            if !((mask[reg / 32] >> (reg % 32)) & 1) pri.clobbered = true;
            continue;
        }
        if op.kind != .REGISTER continue;
        r := op.reg;
        if !mreg_is_physical(r) continue;
        if !x86_regs_overlap(r, reg) continue;
        covered := x86_is_super_register_eq(reg, r);
        if mo_reads_reg(op) {
            pri.read = true;
            if covered { pri.fully_read = true; if op.flags & MO_KILL pri.killed = true; }
        } else if op.flags & MO_DEF {
            pri.defined = true;
            if covered pri.fully_defined = true;
            if !(op.flags & MO_DEAD) all_defs_dead = false;
        }
    }
    if all_defs_dead {
        if pri.fully_defined || pri.clobbered pri.dead_def = true;
        else if pri.defined pri.partial_dead_def = true;
    }
    return pri;
}

// MachineBasicBlock::LivenessQueryResult
Lqr :: enum u8 { LIVE; DEAD; UNKNOWN; }

mi_is_debug_or_pseudo_instr :: (i: Mi) -> bool { return mi_is_debug_instr(i) || mi_opc(i) == X86.PSEUDO_PROBE; }

// MachineBasicBlock::computeRegisterLiveness(TRI, Reg, Before, Neighborhood = 10); before = MI_NONE: block end
mbb_compute_register_liveness :: (b: Mbb, reg: Mreg, before: Mi, neighborhood: s64 = 10) -> Lqr {
    n := neighborhood;
    i := before;
    while i != MI_NONE && n > 0 {
        if mi_is_debug_or_pseudo_instr(i) { i = mfn.instrs[i].next; continue; }
        n -= 1;
        info := mi_analyze_phys_reg(i, reg);
        if info.read return .LIVE;
        if info.fully_defined || info.clobbered return .DEAD;
        i = mfn.instrs[i].next;
    }
    if i == MI_NONE {
        for s: mfn.blocks[b].succs for mfn.blocks[s].live_ins if x86_regs_overlap(it.reg, reg) return .LIVE;
        return .DEAD;
    }
    n = neighborhood;
    i = before;
    // i == MI_NONE here means "end": not reachable (handled above)
    if i != mfn.blocks[b].first {
        while true {
            i = mfn.instrs[i].prev;
            if !mi_is_debug_or_pseudo_instr(i) {
                n -= 1;
                info := mi_analyze_phys_reg(i, reg);
                if info.dead_def return .DEAD;
                if info.defined {
                    if !info.partial_dead_def return .LIVE;
                    break;
                }
                if info.killed || info.clobbered return .DEAD;
                if info.read return .LIVE;
            }
            if !(i != mfn.blocks[b].first && n > 0) break;
        }
    }
    while i != mfn.blocks[b].first && mi_is_debug_or_pseudo_instr(mfn.instrs[i].prev) i = mfn.instrs[i].prev;
    if i == mfn.blocks[b].first {
        for mfn.blocks[b].live_ins if x86_regs_overlap(it.reg, reg) return .LIVE;
        return .DEAD;
    }
    return .UNKNOWN;
}

// MachineInstr::findRegisterUseOperandIdx(Reg, TRI = nullptr, isKill = false): -1 when absent
mi_find_register_use_operand_idx :: (i: Mi, reg: Mreg) -> s64 {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_DEF) continue;
        if op.reg == reg return k;
    }
    return -1;
}
// MachineInstr::findRegisterDefOperandIdx(Reg, TRI = nullptr, isDead = false, Overlap = false)
mi_find_register_def_operand_idx :: (i: Mi, reg: Mreg) -> s64 {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) continue;
        if op.reg == reg return k;
    }
    return -1;
}
// MachineInstr::registerDefIsDead(Reg, TRI = nullptr)
mi_register_def_is_dead :: (i: Mi, reg: Mreg) -> bool {
    k := mi_find_register_def_operand_idx(i, reg);
    return k >= 0 && (mi_op(i, k).flags & MO_DEAD) != 0;
}
