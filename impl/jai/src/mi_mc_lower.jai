// X86MCInstLower + X86AsmPrinter::emitInstruction: MachineInstr -> Mc_Inst (jai_cg_tables' cgt_x86_asm_printer.jai)
// -> AT&T text. Ported from llvm/lib/Target/X86/X86MCInstLower.cpp (LowerSymbolOperand, LowerMachineOperand,
// Lower, the emitInstruction switch) and AsmPrinter::emitComments (spill/reload comments).
//
// Not ported (encoding-only choices whose text differs but behaviour doesn't): the X86::optimize* rewrites
// (VEX3->VEX2, shift-by-one forms, MOVSX/INC/DEC/MOV short forms, fixed-register short immediates).

// the symbol text of a symbol operand with its target-flag specifier and offset (MCSymbolRefExpr + offset)
mc_symbol_expr :: (o: *Mach_Operand, sym: string) -> string {
    spec := "";
    if o.target_flags == {
        case X86II_MO_NO_FLAG; #through; case X86II_MO_DARWIN_NONLAZY; #through; case X86II_MO_DLLIMPORT; #through;
        case X86II_MO_COFFSTUB;
        case X86II_MO_TLSGD; spec = "@TLSGD";
        case X86II_MO_TLSLD; spec = "@TLSLD";
        case X86II_MO_TLSLDM; spec = "@TLSLDM";
        case X86II_MO_GOTTPOFF; spec = "@GOTTPOFF";
        case X86II_MO_INDNTPOFF; spec = "@INDNTPOFF";
        case X86II_MO_TPOFF; spec = "@TPOFF";
        case X86II_MO_DTPOFF; spec = "@DTPOFF";
        case X86II_MO_NTPOFF; spec = "@NTPOFF";
        case X86II_MO_GOTNTPOFF; spec = "@GOTNTPOFF";
        case X86II_MO_GOTPCREL; spec = "@GOTPCREL";
        case X86II_MO_GOTPCREL_NORELAX; spec = "@GOTPCREL_NORELAX";
        case X86II_MO_GOT; spec = "@GOT";
        case X86II_MO_GOTOFF; spec = "@GOTOFF";
        case X86II_MO_PLT; spec = "@PLT";
        case X86II_MO_ABS8; spec = "@ABS8";
        case; fatal("unsupported: operand target flag % in the asm printer", o.target_flags);
    }
    s := ifx spec.count then str_join(sym, spec) else sym;
    if o.kind != .JUMP_TABLE_INDEX && o.kind != .MBB && o.imm != 0 {
        s = ifx o.imm > 0 then str_join(s, "+", int_to_tstr(o.imm)) else str_join(s, "-", int_to_tstr(-o.imm));
    }
    return s;
}

// LowerMachineOperand; returns false for operands that are dropped (implicit registers, register masks)
mc_lower_operand :: (i: Mi, k: s64) -> bool, Mc_Operand {
    o := mi_op(i, k);
    r: Mc_Operand;
    if o.kind == {
        case .REGISTER;
            if o.flags & MO_IMPLICIT return false, r;
            r.kind = .REG; r.reg = o.reg;
        case .IMMEDIATE; r.kind = .IMM; r.imm = o.imm;
        case .MBB; r.kind = .EXPR; r.expr = mc_symbol_expr(o, asm_block_label(cast(Mbb) o.index));
        case .GLOBAL_ADDRESS; r.kind = .EXPR; r.expr = mc_symbol_expr(o, asm_symbol_name(o.value));
        case .EXTERNAL_SYMBOL; r.kind = .EXPR; r.expr = mc_symbol_expr(o, asm_quote_symbol(o.sym));
        case .MC_SYMBOL; r.kind = .EXPR; r.expr = mc_symbol_expr(o, o.sym);
        case .JUMP_TABLE_INDEX; r.kind = .EXPR; r.expr = mc_symbol_expr(o, tprint(".LJTI%_%", mfn.function_number, o.index));
        case .CONSTANT_POOL_INDEX; r.kind = .EXPR; r.expr = mc_symbol_expr(o, tprint(".LCPI%_%", mfn.function_number, o.index));
        case .BLOCK_ADDRESS; r.kind = .EXPR; r.expr = mc_symbol_expr(o, asm_block_address_symbol(ir.u_val[ir.v_ops[o.value] + 1]));
        case .REGISTER_MASK; return false, r;
        case; fatal("unsupported: % operand in the asm printer (%)", o.kind, mi_target_opcode_name(mi(i).opcode));
    }
    return true, r;
}

// X86MCInstLower::Lower
mc_lower :: (i: Mi) -> Mc_Inst {
    out: Mc_Inst;
    out.ops.allocator = temp;
    out.opcode = mi(i).opcode;
    for k: 0..mi_num_operands(i)-1 {
        ok, op := mc_lower_operand(i, k);
        if ok array_add(*out.ops, op);
    }
    opc := out.opcode;
    if opc == {
        case X86.EH_RETURN; #through; case X86.EH_RETURN64; #through; case X86.CLEANUPRET;
            out.opcode = X86.RET64; out.ops.count = 0;
        case X86.CATCHRET;
            out.opcode = X86.RET64; out.ops.count = 0;
            r: Mc_Operand; r.kind = .REG; r.reg = X86.RAX; array_add(*out.ops, r);
        case X86.TAILJMPr; out.opcode = X86.JMP32r;
        case X86.TAILJMPm; out.opcode = X86.JMP32m;
        case X86.TAILJMPr64; out.opcode = X86.JMP64r;
        case X86.TAILJMPm64; out.opcode = X86.JMP64m;
        case X86.TAILJMPr64_REX; out.opcode = X86.JMP64r_REX;
        case X86.TAILJMPm64_REX; out.opcode = X86.JMP64m_REX;
        case X86.TAILJMPd; #through; case X86.TAILJMPd64; out.opcode = X86.JMP_1;
        case X86.TAILJMPd_CC; #through; case X86.TAILJMPd64_CC; out.opcode = X86.JCC_1;
        case X86.MASKMOVDQU; #through; case X86.VMASKMOVDQU; out.flags |= X86_IP.HAS_AD_SIZE;
        case X86.BSF16rm; #through; case X86.BSF16rr; #through; case X86.BSF32rm; #through; case X86.BSF32rr; #through;
        case X86.BSF64rm; #through; case X86.BSF64rr;
            // rep bsf (tzcnt encoding) when EFLAGS is dead and the function isn't optsize
            for k: 0..mi_num_operands(i)-1 {
                o := mi_op(i, k);
                if o.kind == .REGISTER && o.reg == X86.EFLAGS && (o.flags & MO_DEF) && (o.flags & MO_DEAD) && !fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) out.flags |= X86_IP.HAS_REPEAT;
            }
    }
    return out;
}

// X86AsmPrinter::emitInstruction (the cases reachable from SelectionDAG output on x86-64 Linux)
asm_emit_target_instruction :: (i: Mi) {
    opc := mi(i).opcode;
    if opc == {
        case X86.TAILJMPd64; #through; case X86.TAILJMPr; #through; case X86.TAILJMPm; #through;
        case X86.TAILJMPd; #through; case X86.TAILJMPd_CC; #through; case X86.TAILJMPr64; #through;
        case X86.TAILJMPm64; #through; case X86.TAILJMPd64_CC; #through; case X86.TAILJMPm64_REX; #through;
        case X86.TAILJMPr64_REX;
            asm_comment("TAILCALL");
        case X86.TLS_addr64; #through; case X86.TLS_base_addr64; #through; case X86.TLS_desc64; #through;
        case X86.MOVPC32r; #through; case X86.TLS_addr32; #through; case X86.TLS_base_addr32;
            fatal("unsupported: % in the asm printer (PIC TLS / 32-bit)", mi_target_opcode_name(opc));
        case X86.SEH_PushReg; #through; case X86.SEH_SaveReg; #through; case X86.SEH_SaveXMM; #through;
        case X86.SEH_StackAlloc; #through; case X86.SEH_StackAlign; #through; case X86.SEH_SetFrame; #through;
        case X86.SEH_PushFrame; #through; case X86.SEH_EndPrologue; #through; case X86.SEH_EndEpilogue;
            return;
        case X86.MORESTACK_RET;
            m: Mc_Inst; m.opcode = X86.RET64;
            asm_emit_mc_inst(*m);
            return;
        case X86.EH_SjLj_Setup;
            // printed from its asm string "#EH_SjLj_Setup\t$dst" (a comment)
            asm_line(tprint("#EH_SjLj_Setup\t%", asm_block_label(cast(Mbb) mi_op(i, 0).index)));
            return;
        case X86.JCC_SELF;
            fatal("unsupported: JCC_SELF");
    }
    if opc >= X86.INSTRUCTION_LIST_END fatal("internal: bad opcode %", opc);
    if mcid_has(opc, MCID.Pseudo) && opc != X86.TAILJMPd64 && opc != X86.TAILJMPr64 && opc != X86.TAILJMPm64 && opc != X86.TAILJMPd64_CC && opc != X86.TAILJMPr64_REX && opc != X86.TAILJMPm64_REX && opc != X86.EH_RETURN64 && opc != X86.CATCHRET && opc != X86.CLEANUPRET
        fatal("unsupported: pseudo instruction % reached the asm printer", mi_target_opcode_name(opc));
    asm_emit_spill_comments(i);
    m := mc_lower(i);
    asm_emit_mc_inst(*m);
}

asm_emit_mc_inst :: (m: *Mc_Inst) {
    sb: String_Builder = ---;
    sb_init_fast(*sb, temp);
    comments: String_Builder = ---;
    sb_init_fast(*comments, temp);
    x86_att_print_inst(*sb, m, true, 0, *comments);
    c := builder_to_string(*comments,, allocator = temp);
    while c.count {
        nl := find_index_from_left(c, #char "\n");
        line := ifx nl < 0 then c else slice(c, 0, nl);
        c = ifx nl < 0 then "" else slice(c, nl + 1, c.count - nl - 1);
        if line.count asm_comment(line);
    }
    asm_line(builder_to_string(*sb,, allocator = temp));
}

// AsmPrinter::emitComments: "N-byte Spill" / "N-byte Reload" for stores/loads of spill slots
asm_emit_spill_comments :: (i: Mi) {
    for mo: mi(i).mem_ops {
        m := *mfn.mem_operands[mo];
        if m.ptr_kind != .FIXED_STACK continue;
        fi := m.ptr_fi;
        if !mfi_object(fi).is_spill_slot continue;
        size := mfi_object(fi).size;
        if m.flags & MMO_LOAD asm_comment(str_join(int_to_tstr(size), "-byte Reload"));
        else if m.flags & MMO_STORE asm_comment(str_join(int_to_tstr(size), "-byte Spill"));
        break;
    }
}
