// X86FixupLEAs ("x86-fixup-leas"): turn two-address-shaped LEAs into ADD/INC/DEC and split slow 3-operand LEAs.
// Ported from llvm/lib/Target/X86/X86FixupLEAs.cpp (runOnMachineFunction, optTwoAddrLEA, optLEAALU, searchALUInst,
// checkRegUsage, processInstrForSlow3OpLEA) for the tunings that reach it here: Slow3OpsLEA (generic, x86-64,
// x86-64-v2..v4), SlowIncDec only for x86-64 / x86-64-v1; no SlowLEA / LEAUsesAG (Atom, Silvermont) and no
// useLeaForSP. The tuning comes from "tune-cpu", else "target-cpu", else llc's default CPU "generic".

X86_ADDR_BASE_REG :: 0; X86_ADDR_SCALE_AMT :: 1; X86_ADDR_INDEX_REG :: 2; X86_ADDR_DISP :: 3; X86_ADDR_SEGMENT_REG :: 4;

fl_tune_cpu :: () -> string {
    t := ra_fn_str_attr("tune-cpu");
    if t.count return t;
    t = ra_fn_str_attr("target-cpu");
    if t.count return t;
    return "generic";
}

fl_is_lea :: (opc: u32) -> bool { return opc == X86.LEA32r || opc == X86.LEA64r || opc == X86.LEA64_32r; }
fl_is_inefficient_lea_reg :: (r: Mreg) -> bool { return r == X86.EBP || r == X86.RBP || r == X86.R13D || r == X86.R13; }
fl_add_rr :: (lea: u32) -> u32 { return ifx lea == X86.LEA64r then cast(u32) X86.ADD64rr else X86.ADD32rr; }
fl_sub_rr :: (lea: u32) -> u32 { return ifx lea == X86.LEA64r then cast(u32) X86.SUB64rr else X86.SUB32rr; }
fl_add_ri :: (lea: u32) -> u32 { return ifx lea == X86.LEA64r then cast(u32) X86.ADD64ri32 else X86.ADD32ri; }
fl_incdec :: (lea: u32, inc: bool) -> u32 {
    if lea == X86.LEA64r return ifx inc then cast(u32) X86.INC64r else X86.DEC64r;
    return ifx inc then cast(u32) X86.INC32r else X86.DEC32r;
}
fl_may_have_offset :: (o: *Mach_Operand) -> bool { return !(o.kind == .IMMEDIATE && o.imm == 0); }

// isThreeOperandsLEA (X86SchedPredicates.td)
fl_is_three_operands_lea :: (i: Mi) -> bool {
    if !fl_is_lea(mfn.instrs[i].opcode) && mfn.instrs[i].opcode != X86.LEA16r return false;
    b := mi_op(i, 1); x := mi_op(i, 3); d := mi_op(i, 4);
    if b.kind != .REGISTER || b.reg == 0 || x.kind != .REGISTER || x.reg == 0 return false;
    return (d.kind == .IMMEDIATE && d.imm != 0) || d.kind == .GLOBAL_ADDRESS;
}

// BuildMI(MBB, I, DL, get(Opc), DestReg): a def operand (+ the MCID implicit operands)
fl_build :: (b: Mbb, before: Mi, opc: u32, dl: Md_Id, dest: Mreg) -> Mi {
    n := mc_build_before(b, before, opc, dl);
    mi_add_reg(n, dest, MO_DEF);
    return n;
}
// MachineInstrBuilder::add(MO): a copy of an operand
fl_add_copy :: (n: Mi, src: Mach_Operand) {
    op := src; op.parent = MI_NONE; op.reg_prev = MI_NONE; op.reg_next = MI_NONE; op.tied_to = 0;
    mi_add_operand(n, op);
}

// searchALUInst
fl_search_alu_inst :: (lea: Mi) -> Mi {
    dist := 1;
    cur := mfn.instrs[lea].next;
    lea_opc := mfn.instrs[lea].opcode;
    add_opc := fl_add_rr(lea_opc); sub_opc := fl_sub_rr(lea_opc);
    dest := mi_op(lea, 0).reg;
    while cur != MI_NONE {
        if mi_is_call(cur) || mi_is_inline_asm(cur) break;
        if dist > 5 break;
        for k: 0..mi_num_operands(cur)-1 {
            o := mi_op(cur, k);
            if o.kind != .REGISTER continue;
            if o.reg == dest {
                if (o.flags & MO_DEF) || !(o.flags & MO_KILL) return MI_NONE;
                alu := mfn.instrs[cur].opcode;
                if alu != add_opc && alu != sub_opc return MI_NONE;
                o2 := mi_op(cur, 3 - k);
                if o2.reg != mi_op(cur, 0).reg return MI_NONE;
                // registerDefIsDead(EFLAGS)
                dead := false;
                for j: 0..mi_num_operands(cur)-1 { e := mi_op(cur, j); if e.kind == .REGISTER && (e.flags & MO_DEF) && e.reg == X86.EFLAGS { dead = (e.flags & MO_DEAD) != 0; break; } }
                if !dead return MI_NONE;
                return cur;
            }
            if x86_regs_overlap(dest, o.reg) return MI_NONE;
        }
        dist += 1;
        cur = mfn.instrs[cur].next;
    }
    return MI_NONE;
}

// optLEAALU
fl_opt_lea_alu :: (lea: *Mi, b: Mbb) -> bool {
    i := lea.*;
    alu := fl_search_alu_inst(i);
    if alu == MI_NONE return false;
    base_reg := mi_op(i, 1 + X86_ADDR_BASE_REG).reg;
    index_reg := mi_op(i, 1 + X86_ADDR_INDEX_REG).reg;
    alu_dest := mi_op(alu, 0).reg;
    // checkRegUsage
    base_index_def := false; alu_dest_ref := false;
    killed_base: Mo = MI_NONE; killed_index: Mo = MI_NONE;
    c := mfn.instrs[i].next;
    while c != alu {
        for k: 0..mi_num_operands(c)-1 {
            o := mi_op(c, k);
            if o.kind != .REGISTER continue;
            if x86_regs_overlap(o.reg, alu_dest) alu_dest_ref = true;
            if x86_regs_overlap(o.reg, base_reg) { if o.flags & MO_DEF base_index_def = true; else if o.flags & MO_KILL killed_base = mi_op_id(c, k); }
            if x86_regs_overlap(o.reg, index_reg) { if o.flags & MO_DEF base_index_def = true; else if o.flags & MO_KILL killed_index = mi_op_id(c, k); }
        }
        c = mfn.instrs[c].next;
    }
    insert_pos := alu;
    if base_index_def {
        if alu_dest_ref return false;
        insert_pos = i;
        killed_base = MI_NONE; killed_index = MI_NONE;
    }
    if mfn.instrs[i].opcode == X86.LEA64_32r {
        base_reg = x86_get_sub_reg(base_reg, X86.sub_32bit);
        index_reg = x86_get_sub_reg(index_reg, X86.sub_32bit);
    }
    if alu_dest == index_reg {
        if base_reg == index_reg return false;
        t := base_reg; base_reg = index_reg; index_reg = t;
        tk := killed_base; killed_base = killed_index; killed_index = tk;
    }
    if base_reg == index_reg killed_base = MI_NONE;
    new_opc := mfn.instrs[alu].opcode;
    dl := mfn.instrs[alu].debug_loc;
    n1 := fl_build(b, insert_pos, new_opc, dl, alu_dest);
    mi_add_reg(n1, alu_dest, MO_KILL);
    mi_add_reg(n1, base_reg, ifx killed_base != MI_NONE then MO_KILL else cast(u16) 0);
    ra_mi_add_register_dead(n1, X86.EFLAGS, false);
    n2 := fl_build(b, insert_pos, new_opc, dl, alu_dest);
    mi_add_reg(n2, alu_dest, MO_KILL);
    mi_add_reg(n2, index_reg, ifx killed_index != MI_NONE then MO_KILL else cast(u16) 0);
    ra_mi_add_register_dead(n2, X86.EFLAGS, false);
    if killed_base != MI_NONE mfn.operands[killed_base].flags &= ~MO_KILL;
    if killed_index != MI_NONE mfn.operands[killed_index].flags &= ~MO_KILL;
    mi_erase(i);
    mi_erase(alu);
    lea.* = n1;
    return true;
}

// optTwoAddrLEA
fl_opt_two_addr_lea :: (lea: *Mi, b: Mbb, opt_inc_dec: bool) -> bool {
    i := lea.*;
    base := mi_op(i, 1 + X86_ADDR_BASE_REG).*; scale := mi_op(i, 1 + X86_ADDR_SCALE_AMT).*;
    index := mi_op(i, 1 + X86_ADDR_INDEX_REG).*; disp := mi_op(i, 1 + X86_ADDR_DISP).*;
    segment := mi_op(i, 1 + X86_ADDR_SEGMENT_REG).*;
    if segment.reg != 0 || disp.kind != .IMMEDIATE || scale.imm > 1 || mbb_compute_register_liveness(b, X86.EFLAGS, i) != .DEAD return false;
    dest := mi_op(i, 0).reg;
    base_reg := base.reg; index_reg := index.reg;
    opc := mfn.instrs[i].opcode;
    if opc == X86.LEA64_32r {
        if base_reg base_reg = x86_get_sub_reg(base_reg, X86.sub_32bit);
        if index_reg index_reg = x86_get_sub_reg(index_reg, X86.sub_32bit);
    }
    dl := mfn.instrs[i].debug_loc;
    n: Mi = MI_NONE;
    if base_reg && index_reg && disp.imm == 0 && (dest == base_reg || dest == index_reg) {
        new_opc := fl_add_rr(opc);
        if dest != base_reg { t := base_reg; base_reg = index_reg; index_reg = t; }
        n = fl_build(b, i, new_opc, dl, dest);
        mi_add_reg(n, base_reg); mi_add_reg(n, index_reg);
        if opc == X86.LEA64_32r { mi_add_reg(n, base.reg, MO_IMPLICIT); mi_add_reg(n, index.reg, MO_IMPLICIT); }
    } else if dest == base_reg && !index_reg {
        if opt_inc_dec && (disp.imm == 1 || disp.imm == -1) {
            n = fl_build(b, i, fl_incdec(opc, disp.imm == 1), dl, dest);
            mi_add_reg(n, base_reg);
            if opc == X86.LEA64_32r mi_add_reg(n, base.reg, MO_IMPLICIT);
        } else {
            n = fl_build(b, i, fl_add_ri(opc), dl, dest);
            mi_add_reg(n, base_reg);
            mi_add_imm(n, disp.imm);
            if opc == X86.LEA64_32r mi_add_reg(n, base.reg, MO_IMPLICIT);
        }
    } else if base_reg && index_reg && disp.imm == 0 {
        return fl_opt_lea_alu(lea, b);
    } else return false;
    mi_erase(i);
    lea.* = n;
    return true;
}

// processInstrForSlow3OpLEA
fl_process_slow_3op_lea :: (lea: *Mi, b: Mbb, opt_inc_dec: bool) {
    i := lea.*;
    opc := mfn.instrs[i].opcode;
    dest := mi_op(i, 0).*;
    base := mi_op(i, 1 + X86_ADDR_BASE_REG).*; scale := mi_op(i, 1 + X86_ADDR_SCALE_AMT).*;
    index := mi_op(i, 1 + X86_ADDR_INDEX_REG).*; offset := mi_op(i, 1 + X86_ADDR_DISP).*;
    segment := mi_op(i, 1 + X86_ADDR_SEGMENT_REG).*;
    inefficient_base_idx := base.kind == .REGISTER && fl_is_inefficient_lea_reg(base.reg) && index.kind == .REGISTER && index.reg != 0;
    if !(fl_is_three_operands_lea(i) || inefficient_base_idx) || mbb_compute_register_liveness(b, X86.EFLAGS, i, 4) != .DEAD || segment.reg != 0 return;
    dest_reg := dest.reg; base_reg := base.reg; index_reg := index.reg;
    if opc == X86.LEA64_32r {
        if base_reg base_reg = x86_get_sub_reg(base_reg, X86.sub_32bit);
        if index_reg index_reg = x86_get_sub_reg(index_reg, X86.sub_32bit);
    }
    is_scale1 := scale.imm == 1;
    ineff_base := fl_is_inefficient_lea_reg(base_reg);
    ineff_index := fl_is_inefficient_lea_reg(index_reg);
    if ineff_base && dest_reg == base_reg && !is_scale1 return;
    dl := mfn.instrs[i].debug_loc;
    n: Mi = MI_NONE;
    base_or_index_is_dst := dest_reg == base_reg || dest_reg == index_reg;
    if is_scale1 && base_reg == index_reg && (fl_may_have_offset(*offset) || (ineff_base && !base_or_index_is_dst)) {
        n = mc_build_before(b, i, opc, dl);
        fl_add_copy(n, dest); mi_add_reg(n, 0); mi_add_imm(n, 2); fl_add_copy(n, index); fl_add_copy(n, offset); fl_add_copy(n, segment);
        mi_erase(i); lea.* = n;
        return;
    } else if is_scale1 && base_or_index_is_dst {
        new_opc := fl_add_rr(opc);
        if dest_reg != base_reg { t := base_reg; base_reg = index_reg; index_reg = t; }
        n = fl_build(b, i, new_opc, dl, dest_reg);
        mi_add_reg(n, base_reg); mi_add_reg(n, index_reg);
        if opc == X86.LEA64_32r { mi_add_reg(n, base.reg, MO_IMPLICIT); mi_add_reg(n, index.reg, MO_IMPLICIT); }
    } else if !ineff_base || (!ineff_index && is_scale1) {
        n = mc_build_before(b, i, opc, dl);
        fl_add_copy(n, dest);
        fl_add_copy(n, ifx ineff_base then index else base);
        fl_add_copy(n, scale);
        fl_add_copy(n, ifx ineff_base then base else index);
        mi_add_imm(n, 0);
        fl_add_copy(n, segment);
    }
    if n != MI_NONE {
        if fl_may_have_offset(*offset) {
            if opt_inc_dec && offset.kind == .IMMEDIATE && (offset.imm == 1 || offset.imm == -1) {
                n = fl_build(b, i, fl_incdec(opc, offset.imm == 1), dl, dest_reg);
                mi_add_reg(n, dest_reg);
            } else {
                n = fl_build(b, i, fl_add_ri(opc), dl, dest_reg);
                mi_add_reg(n, dest_reg);
                fl_add_copy(n, offset);
            }
        }
        mi_erase(i); lea.* = n;
        return;
    }
    assert(dest_reg != base_reg && ineff_base);
    if opc == X86.LEA64_32r return;
    if is_scale1 && !fl_may_have_offset(*offset) {
        bik := (base.flags & MO_KILL) != 0 && base_reg != index_reg;
        x86_copy_phys_reg(b, i, dest_reg, base_reg, bik);
        n = fl_build(b, i, fl_add_rr(opc), dl, dest_reg);
        mi_add_reg(n, dest_reg);
        fl_add_copy(n, index);
        mi_erase(i); lea.* = n;
        return;
    }
    n = mc_build_before(b, i, opc, dl);
    fl_add_copy(n, dest); mi_add_reg(n, 0); fl_add_copy(n, scale); fl_add_copy(n, index); fl_add_copy(n, offset); fl_add_copy(n, segment);
    n = fl_build(b, i, fl_add_rr(opc), dl, dest_reg);
    mi_add_reg(n, dest_reg);
    fl_add_copy(n, base);
    mi_erase(i); lea.* = n;
}

pr_fixup_leas_run :: () {
    tune := fl_tune_cpu();
    slow_inc_dec := tune == "x86-64" || tune == "x86-64-v1";
    slow_3ops_lea := tune == "generic" || tune == "x86-64" || tune == "x86-64-v1" || tune == "x86-64-v2" || tune == "x86-64-v3" || tune == "x86-64-v4";
    if !(tune == "generic" || begins_with(tune, "x86-64")) fatal("unsupported: x86-fixup-leas for tune CPU '%'", tune);
    opt_inc_dec := !slow_inc_dec || fn_has_fn_attr(mfn.ir_func, .OptimizeForSize);
    b := mfn.first_block;
    while b != MI_NONE {
        i := mbb(b).first;
        while i != MI_NONE {
            if fl_is_lea(mfn.instrs[i].opcode) {
                cur := i;
                if !fl_opt_two_addr_lea(*cur, b, opt_inc_dec) {
                    if slow_3ops_lea fl_process_slow_3op_lea(*cur, b, opt_inc_dec);
                }
                i = cur;
            }
            i = mfn.instrs[i].next;
        }
        b = mbb(b).next;
    }
}
