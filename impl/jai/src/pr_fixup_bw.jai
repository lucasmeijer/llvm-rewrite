// X86FixupBWInsts ("x86-fixup-bw-insts"): replace byte/word loads, copies and extensions with 32-bit forms when the
// upper part of the 32-bit register is dead (avoids partial-register dependencies).
// Ported from llvm/lib/Target/X86/X86FixupBWInsts.cpp (getSuperRegDestIfDead, tryReplaceLoad, tryReplaceCopy,
// tryReplaceExtend, tryReplaceInstr, processBasicBlock) with LiveRegUnits from ra_mi_queries.jai.

// getX86SubSuperRegister(Reg, 32) for general-purpose registers
x86_sub_super_register_32 :: (r: Mreg) -> Mreg {
    if x86_rc_contains(X86.GR32RegClassID, r) return r;
    for s: x86_reg_superregs(r) if x86_rc_contains(X86.GR32RegClassID, s) return s;
    for s: x86_reg_subregs(r) if x86_rc_contains(X86.GR32RegClassID, s) return s;
    return 0;
}

// getSuperRegDestIfDead
fbw_super_reg_dest_if_dead :: (live: *Live_Reg_Units, i: Mi) -> Mreg {
    orig := mi_op(i, 0).reg;
    sup := x86_sub_super_register_32(orig);
    assert(sup != 0, "Invalid Operand");
    if x86_get_sub_reg_index(sup, orig) == X86.sub_8bit_hi return 0;
    orig_units := x86_reg_regunits(orig);
    super_is_live := false;
    for s: x86_reg_regunits(sup) {
        in_orig := false;
        for orig_units if it == s { in_orig = true; break; }
        if !in_orig && live.units[s] { super_is_live = true; break; }
    }
    if !super_is_live return sup;
    opc := mfn.instrs[i].opcode;
    if opc != X86.MOV8rm && opc != X86.MOV16rm && opc != X86.MOV8rr && opc != X86.MOV16rr return 0;
    is_defined := false;
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || !(o.flags & MO_IMPLICIT) continue;
        if (o.flags & MO_DEF) && x86_is_super_register_eq(orig, o.reg) is_defined = true;
        if !(o.flags & MO_DEF) && !x86_is_sub_register_eq(orig, o.reg) && x86_regs_overlap(sup, o.reg) return 0;
    }
    if !is_defined return 0;
    return sup;
}

// BuildMI(MF, MI, NewOpcode, NewDestReg) + operands 1.. of MI + memrefs: a new, unlinked instruction
fbw_build_like :: (i: Mi, opc: u32, dest: Mreg) -> Mi {
    n := mi_create(opc, mfn.instrs[i].debug_loc);
    mi_add_reg(n, dest, MO_DEF);
    for k: 1..mi_num_operands(i)-1 {
        op := mfn.operands[mfn.instrs[i].ops_start + cast(u32) k];
        op.parent = MI_NONE; op.reg_prev = MI_NONE; op.reg_next = MI_NONE; op.tied_to = 0;
        mi_add_operand(n, op);
    }
    for mfn.instrs[i].mem_ops array_add(*mi(n).mem_ops, it);
    return n;
}

fbw_try_replace_instr :: (live: *Live_Reg_Units, i: Mi, opt_for_size: bool) -> Mi {
    opc := mfn.instrs[i].opcode;
    if opc == {
        case X86.MOV8rm;
            if opt_for_size return MI_NONE;
            #through;
        case X86.MOV16rm;
            nd := fbw_super_reg_dest_if_dead(live, i);
            if nd == 0 return MI_NONE;
            return fbw_build_like(i, ifx opc == X86.MOV8rm then cast(u32) X86.MOVZX32rm8 else X86.MOVZX32rm16, nd);
        case X86.MOV8rr; #through;
        case X86.MOV16rr;
            // tryReplaceCopy
            old_src := mi_op(i, 1).reg;
            nd := fbw_super_reg_dest_if_dead(live, i);
            if nd == 0 return MI_NONE;
            ns := x86_sub_super_register_32(old_src);
            assert(ns != 0, "Invalid Operand");
            if x86_get_sub_reg_index(ns, old_src) != x86_get_sub_reg_index(nd, mi_op(i, 0).reg) return MI_NONE;
            n := mi_create(X86.MOV32rr, mfn.instrs[i].debug_loc);
            mi_add_reg(n, nd, MO_DEF);
            mi_add_reg(n, ns, MO_UNDEF);
            mi_add_reg(n, old_src, MO_IMPLICIT);
            for k: 0..mi_num_operands(i)-1 {
                o := mfn.operands[mfn.instrs[i].ops_start + cast(u32) k];
                if o.kind != .REGISTER || !(o.flags & MO_IMPLICIT) continue;   // implicit_operands
                if o.reg != (ifx o.flags & MO_DEF then nd else ns) {
                    o.parent = MI_NONE; o.reg_prev = MI_NONE; o.reg_next = MI_NONE; o.tied_to = 0;
                    mi_add_operand(n, o);
                }
            }
            return n;
        case X86.MOVSX16rr8; #through;
        case X86.MOVSX16rm8; #through;
        case X86.MOVZX16rr8; #through;
        case X86.MOVZX16rm8;
            nd := fbw_super_reg_dest_if_dead(live, i);
            if nd == 0 return MI_NONE;
            if opc == X86.MOVSX16rr8 && mi_op(i, 0).reg == X86.AX && mi_op(i, 1).reg == X86.AL return MI_NONE;
            new_opc: u32;
            if opc == {
                case X86.MOVSX16rr8; new_opc = X86.MOVSX32rr8;
                case X86.MOVSX16rm8; new_opc = X86.MOVSX32rm8;
                case X86.MOVZX16rr8; new_opc = X86.MOVZX32rr8;
                case; new_opc = X86.MOVZX32rm8;
            }
            return fbw_build_like(i, new_opc, nd);
    }
    return MI_NONE;
}

pr_fixup_bw_insts_run :: () {
    opt_for_size := fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize);
    b := mfn.first_block;
    while b != MI_NONE {
        repl: [..] [2] Mi; repl.allocator = temp;
        live: Live_Reg_Units;
        lru_add_live_outs(*live, b);
        i := mbb(b).last;
        while i != MI_NONE {
            n := fbw_try_replace_instr(*live, i, opt_for_size);
            if n != MI_NONE array_add(*repl, .[i, n]);
            if !mi_is_debug_instr(i) lru_step_backward(*live, i);
            i = mfn.instrs[i].prev;
        }
        while repl.count {
            r := pop(*repl);
            mbb_insert(b, r[0], r[1]);
            mi_erase(r[0]);
        }
        b = mbb(b).next;
    }
}
