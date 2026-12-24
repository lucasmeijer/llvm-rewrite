// X86TargetLowering::EmitInstrWithCustomInserter (llvm/lib/Target/X86/X86ISelLowering.cpp), run by finalize-isel
// (ra_finalize_isel_run -> ra_emit_instr_with_custom_inserter). Ported so far: EmitLoweredSelect (the CMOV_*
// pseudos, case 1 "a run of CMOVs on the same or opposite condition"; the cascaded case 2 fails loudly) and
// createPHIsForCMOVsInSinkBB, isPhysRegUsedAfter / checkAndUpdateEFLAGSKill, TargetInstrInfo::getCallFrameSizeAt,
// MachineBasicBlock::transferSuccessorsAndUpdatePHIs.
// Other pseudos with usesCustomInserter fail loudly; add their cases to xl_emit_instr_with_custom_inserter.

xl_emit_instr_with_custom_inserter :: (i: Mi, b: Mbb) -> Mbb {
    opc := ra_mi_opcode(i);
    if xl_is_cmov_pseudo(opc) return xl_emit_lowered_select(i, b);
    if opc == X86.EH_SjLj_SetJmp64 return xl_emit_eh_sjlj_setjmp(i, b);   // xl_sjlj.jai
    if opc == X86.EH_SjLj_LongJmp64 return xl_emit_eh_sjlj_longjmp(i, b);
    ist := xl_fp_to_int_in_mem_opcode(opc);
    if ist != 0 return xl_emit_fp_to_int_in_mem(i, b, ist);
    ra_fatal(tprint("unsupported: custom inserter for % (X86TargetLowering::EmitInstrWithCustomInserter)", x86_opcode_name(opc)));
    return b;
}

// isCMOVPseudo
xl_is_cmov_pseudo :: (opc: u32) -> bool {
    if opc == {
        case X86.CMOV_FR16; #through; case X86.CMOV_FR16X; #through; case X86.CMOV_FR32; #through;
        case X86.CMOV_FR32X; #through; case X86.CMOV_FR64; #through; case X86.CMOV_FR64X; #through;
        case X86.CMOV_GR8; #through; case X86.CMOV_GR16; #through; case X86.CMOV_GR32; #through;
        case X86.CMOV_RFP32; #through; case X86.CMOV_RFP64; #through; case X86.CMOV_RFP80; #through;
        case X86.CMOV_VR64; #through; case X86.CMOV_VR128; #through; case X86.CMOV_VR128X; #through;
        case X86.CMOV_VR256; #through; case X86.CMOV_VR256X; #through; case X86.CMOV_VR512; #through;
        case X86.CMOV_VK1; #through; case X86.CMOV_VK2; #through; case X86.CMOV_VK4; #through;
        case X86.CMOV_VK8; #through; case X86.CMOV_VK16; #through; case X86.CMOV_VK32; #through;
        case X86.CMOV_VK64;
            return true;
    }
    return false;
}

// MachineInstr::definesRegister(Reg) for a physical register
xl_mi_defines_register :: (i: Mi, reg: u32) -> bool {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if ra_mo_is_regmask(o) { if ra_regmask_clobbers(o, reg) return true; continue; }
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        if r && ra_is_physical(r) && x86_regs_overlap(r, reg) return true;
    }
    return false;
}

// MachineInstr::killsRegister(Reg)
xl_mi_kills_register :: (i: Mi, reg: u32) -> bool {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if !ra_mo_is_reg(o) || ra_mo_is_def(o) || !ra_mo_is_kill(o) continue;
        r := ra_mo_reg(o);
        if r && ra_is_physical(r) && (r == reg || ra_is_super_register(reg, r)) return true;
    }
    return false;
}

// llvm::isPhysRegUsedAfter (LivePhysRegs.cpp)
xl_is_phys_reg_used_after :: (reg: u32, i: Mi) -> bool {
    b := ra_mi_parent(i);
    j := ra_mi_next(i);
    while j != MI_NONE {
        if ra_mi_reads_register(j, reg) return true;
        if xl_mi_defines_register(j, reg) return false;
        j = ra_mi_next(j);
    }
    for s: mfn.blocks[b].succs if mbb_is_live_in(s, reg) return true;
    return false;
}

// TargetInstrInfo::getCallFrameSizeAt
xl_call_frame_size_at :: (i: Mi) -> u32 {
    b := ra_mi_parent(i);
    j := ra_mi_prev(i);
    while j != MI_NONE {
        if ra_mi_opcode(j) == X86.ADJCALLSTACKDOWN64 return cast(u32) (ra_mo_imm(ra_op(j, 0)) + ra_mo_imm(ra_op(j, 1)));
        if ra_mi_opcode(j) == X86.ADJCALLSTACKUP64 return 0;
        j = ra_mi_prev(j);
    }
    return mfn.blocks[b].call_frame_size;
}

// MachineBasicBlock::transferSuccessorsAndUpdatePHIs(FromMBB) into `to`
xl_transfer_successors_and_update_phis :: (to: Mbb, from: Mbb) {
    while mfn.blocks[from].succs.count {
        s := mfn.blocks[from].succs[0];
        // Fix up any PHI nodes in the successor.
        p := ra_mbb_first(s);
        while p != MI_NONE && ra_mi_opcode(p) == X86.PHI {
            k: u32 = 2;
            while k < ra_nops(p) {
                o := ra_op(p, k);
                if mfn.operands[o].kind == .MBB && ra_mo_mbb(o) == from mfn.operands[o].index = cast(type_of(mfn.operands[o].index)) to;
                k += 2;
            }
            p = ra_mi_next(p);
        }
        mbb_add_successor_from(to, s, from);
        mbb_remove_successor(from, s);
    }
}

// X86TargetLowering::EmitLoweredSelect
xl_emit_lowered_select :: (first_cmov: Mi, this_mbb: Mbb) -> Mbb {
    cc := ra_mo_imm(ra_op(first_cmov, 3));
    opp_cc := xl_opposite_cc(cc);
    last_cmov := first_cmov;
    next_it := ra_mi_next(first_cmov);
    // Case 1: a string of CMOVs with the same (or the opposite) condition
    while next_it != MI_NONE && xl_is_cmov_pseudo(ra_mi_opcode(next_it)) &&
          (ra_mo_imm(ra_op(next_it, 3)) == cc || ra_mo_imm(ra_op(next_it, 3)) == opp_cc) {
        last_cmov = next_it;
        next_it = ra_mi_next(next_it);
        while next_it != MI_NONE && ra_mi_is_debug_instr(next_it) next_it = ra_mi_next(next_it);
    }
    // Case 2: CMOV ((CMOV F, T, cc1), T, cc2)
    if last_cmov == first_cmov && next_it != MI_NONE && ra_mi_opcode(next_it) == ra_mi_opcode(first_cmov) &&
       ra_mo_reg(ra_op(next_it, 2)) == ra_mo_reg(ra_op(first_cmov, 2)) &&
       ra_mo_reg(ra_op(next_it, 1)) == ra_mo_reg(ra_op(first_cmov, 0)) && ra_mo_is_kill(ra_op(next_it, 1))
        return xl_emit_lowered_cascaded_select(first_cmov, next_it, this_mbb);

    llvm_bb := mfn.blocks[this_mbb].ir_block;
    false_mbb := mbb_create(llvm_bb);
    sink_mbb := mbb_create(llvm_bb);
    it := ra_mbb_next(this_mbb);
    mf_insert_block(it, false_mbb);
    mf_insert_block(it, sink_mbb);

    call_frame_size := xl_call_frame_size_at(first_cmov);
    mfn.blocks[false_mbb].call_frame_size = call_frame_size;
    mfn.blocks[sink_mbb].call_frame_size = call_frame_size;

    // If the EFLAGS register isn't dead in the terminator, then claim that it's live into the sink and copy blocks.
    if !xl_mi_kills_register(last_cmov, X86.EFLAGS) {
        killed := false;
        if !xl_is_phys_reg_used_after(X86.EFLAGS, last_cmov) {
            ra_mi_add_register_killed(last_cmov, X86.EFLAGS, true);
            killed = true;
        }
        if !killed {
            mbb_add_live_in(false_mbb, X86.EFLAGS);
            mbb_add_live_in(sink_mbb, X86.EFLAGS);
        }
    }

    // Transfer any debug instructions inside the CMOV sequence to the sunk block.
    d := first_cmov;
    while d != last_cmov {
        nd := ra_mi_next(d);
        if ra_mi_is_debug_instr(d) mi_move_before(d, sink_mbb, MI_NONE);
        d = nd;
    }
    // Transfer the remainder of ThisMBB and its successor edges to SinkMBB.
    xl_splice_tail(sink_mbb, this_mbb, ra_mi_next(last_cmov));
    xl_transfer_successors_and_update_phis(sink_mbb, this_mbb);

    mbb_add_successor(this_mbb, false_mbb);
    mbb_add_successor(this_mbb, sink_mbb);
    mbb_add_successor(false_mbb, sink_mbb);

    j := ra_build_mi(this_mbb, MI_NONE, X86.JCC_1);
    mi_add_mbb(j, sink_mbb);
    ra_add_imm(j, cc);
    ra_add_implicit_defs_uses(j);

    // createPHIsForCMOVsInSinkBB
    rewrite: Table(Mreg, [2] Mreg);
    defer deinit(*rewrite);
    insert_pt := ra_mbb_first(sink_mbb);
    m := first_cmov;
    while true {
        nm := ra_mi_next(m);
        if !ra_mi_is_debug_instr(m) {
            dest := ra_mo_reg(ra_op(m, 0));
            op1 := ra_mo_reg(ra_op(m, 1));
            op2 := ra_mo_reg(ra_op(m, 2));
            if ra_mo_imm(ra_op(m, 3)) == opp_cc { t := op1; op1 = op2; op2 = t; }
            found1, p1 := table_find(*rewrite, op1); if found1 op1 = p1[0];
            found2, p2 := table_find(*rewrite, op2); if found2 op2 = p2[1];
            phi := ra_build_mi(sink_mbb, insert_pt, X86.PHI);
            ra_add_reg(phi, dest, MO_DEF);
            ra_add_reg(phi, op1, 0);
            mi_add_mbb(phi, false_mbb);
            ra_add_reg(phi, op2, 0);
            mi_add_mbb(phi, this_mbb);
            pair: [2] Mreg; pair[0] = op1; pair[1] = op2;
            table_set(*rewrite, dest, pair);
        }
        if m == last_cmov break;
        m = nm;
    }
    // Now remove the CMOV(s).
    m = first_cmov;
    while true { nm := ra_mi_next(m); last := m == last_cmov; ra_mi_erase(m); if last break; m = nm; }
    return sink_mbb;
}

// FP{32,64,80}_TO_INT{16,32,64}_IN_MEM -> the IST_Fp* instruction
xl_fp_to_int_in_mem_opcode :: (opc: u32) -> u32 {
    if opc == {
        case X86.FP32_TO_INT16_IN_MEM; return X86.IST_Fp16m32;
        case X86.FP32_TO_INT32_IN_MEM; return X86.IST_Fp32m32;
        case X86.FP32_TO_INT64_IN_MEM; return X86.IST_Fp64m32;
        case X86.FP64_TO_INT16_IN_MEM; return X86.IST_Fp16m64;
        case X86.FP64_TO_INT32_IN_MEM; return X86.IST_Fp32m64;
        case X86.FP64_TO_INT64_IN_MEM; return X86.IST_Fp64m64;
        case X86.FP80_TO_INT16_IN_MEM; return X86.IST_Fp16m80;
        case X86.FP80_TO_INT32_IN_MEM; return X86.IST_Fp32m80;
        case X86.FP80_TO_INT64_IN_MEM; return X86.IST_Fp64m80;
    }
    return 0;
}

// EmitInstrWithCustomInserter, case FP*_TO_INT*_IN_MEM: switch the x87 control word to round-toward-zero around
// the FIST
xl_emit_fp_to_int_in_mem :: (i: Mi, b: Mbb, ist_opc: u32) -> Mbb {
    orig_cw := mfi_create_stack_object(2, 1);
    m := ra_build_mi(b, i, X86.FNSTCW16m);
    ra_add_frame_reference(m, orig_cw);
    ra_add_implicit_defs_uses(m);

    old_cw := ra_mri_create_vreg(X86.GR32RegClassID);
    m = ra_build_mi(b, i, X86.MOVZX32rm16);
    ra_add_reg(m, old_cw, MO_DEF);
    ra_add_frame_reference(m, orig_cw);
    ra_add_implicit_defs_uses(m);

    new_cw := ra_mri_create_vreg(X86.GR32RegClassID);
    m = ra_build_mi(b, i, X86.OR32ri);
    ra_add_reg(m, new_cw, MO_DEF);
    ra_add_reg(m, old_cw, MO_KILL);
    ra_add_imm(m, 0xC00);
    ra_add_implicit_defs_uses(m);
    mi_tie_operands(m, 0, 1);

    new_cw16 := ra_mri_create_vreg(X86.GR16RegClassID);
    m = ra_build_mi(b, i, X86.COPY);
    ra_add_reg(m, new_cw16, MO_DEF);
    ra_add_reg(m, new_cw, MO_KILL, X86.sub_16bit);

    new_cw_fi := mfi_create_stack_object(2, 1);
    m = ra_build_mi(b, i, X86.MOV16mr);
    ra_add_frame_reference(m, new_cw_fi);
    ra_add_reg(m, new_cw16, MO_KILL);
    ra_add_implicit_defs_uses(m);

    m = ra_build_mi(b, i, X86.FLDCW16m);
    ra_add_frame_reference(m, new_cw_fi);
    ra_add_implicit_defs_uses(m);

    m = ra_build_mi(b, i, ist_opc);
    for k: 0..4 ra_add_copy_of_operand(m, ra_op(i, cast(u32) k));
    ra_add_reg(m, ra_mo_reg(ra_op(i, 5)), 0);
    ra_add_implicit_defs_uses(m);

    m = ra_build_mi(b, i, X86.FLDCW16m);
    ra_add_frame_reference(m, orig_cw);
    ra_add_implicit_defs_uses(m);

    ra_mi_erase(i);
    return b;
}

// X86TargetLowering::EmitLoweredCascadedSelect: CMOV ((CMOV F, T, cc1), T, cc2) as two jumps into one PHI
xl_emit_lowered_cascaded_select :: (first_cmov: Mi, second_cmov: Mi, this_mbb: Mbb) -> Mbb {
    llvm_bb := mfn.blocks[this_mbb].ir_block;
    first_ins := mbb_create(llvm_bb);
    second_ins := mbb_create(llvm_bb);
    sink_mbb := mbb_create(llvm_bb);
    it := ra_mbb_next(this_mbb);
    mf_insert_block(it, first_ins);
    mf_insert_block(it, second_ins);
    mf_insert_block(it, sink_mbb);
    mbb_add_live_in(first_ins, X86.EFLAGS);
    if !xl_mi_kills_register(second_cmov, X86.EFLAGS) {
        if xl_is_phys_reg_used_after(X86.EFLAGS, second_cmov) {
            mbb_add_live_in(second_ins, X86.EFLAGS);
            mbb_add_live_in(sink_mbb, X86.EFLAGS);
        } else {
            ra_mi_add_register_killed(second_cmov, X86.EFLAGS, true);
        }
    }
    xl_splice_tail(sink_mbb, this_mbb, ra_mi_next(first_cmov));
    xl_transfer_successors_and_update_phis(sink_mbb, this_mbb);
    mbb_add_successor(this_mbb, first_ins);
    mbb_add_successor(this_mbb, sink_mbb);
    mbb_add_successor(first_ins, second_ins);
    mbb_add_successor(first_ins, sink_mbb);
    mbb_add_successor(second_ins, sink_mbb);
    j := ra_build_mi(this_mbb, MI_NONE, X86.JCC_1);
    mi_add_mbb(j, sink_mbb); ra_add_imm(j, ra_mo_imm(ra_op(first_cmov, 3))); ra_add_implicit_defs_uses(j);
    j = ra_build_mi(first_ins, MI_NONE, X86.JCC_1);
    mi_add_mbb(j, sink_mbb); ra_add_imm(j, ra_mo_imm(ra_op(second_cmov, 3))); ra_add_implicit_defs_uses(j);
    phi := ra_build_mi(sink_mbb, ra_mbb_first(sink_mbb), X86.PHI);
    ra_add_reg(phi, ra_mo_reg(ra_op(second_cmov, 0)), MO_DEF);
    ra_add_reg(phi, ra_mo_reg(ra_op(first_cmov, 1)), 0); mi_add_mbb(phi, second_ins);
    ra_add_reg(phi, ra_mo_reg(ra_op(first_cmov, 2)), 0); mi_add_mbb(phi, this_mbb);
    ra_add_reg(phi, ra_mo_reg(ra_op(first_cmov, 2)), 0); mi_add_mbb(phi, first_ins);
    ra_mi_erase(first_cmov);
    ra_mi_erase(second_cmov);
    return sink_mbb;
}

// SinkMBB->splice(SinkMBB->end(), ThisMBB, First, ThisMBB->end()): the instructions from `first` to the end of `from`
// move to the end of `to`. Within one function a splice only relinks the list and updates the parents
// (ilist_traits<MachineInstr>::transferNodesFromList): use lists are not touched, so operand order in them is kept.
xl_splice_tail :: (to: Mbb, from: Mbb, first: Mi) {
    if first == MI_NONE return;
    assert(to != from);
    fb := mbb(from);
    last := fb.last;
    // unlink [first, last] from `from`
    p := mi(first).prev;
    if p != MI_NONE mi(p).next = MI_NONE; else fb.first = MI_NONE;
    fb.last = p;
    // link it at the end of `to`
    tb := mbb(to);
    if tb.last != MI_NONE mi(tb.last).next = first; else tb.first = first;
    mi(first).prev = tb.last;
    tb.last = last;
    i := first;
    while i != MI_NONE { mi(i).parent = to; i = mi(i).next; }
}
