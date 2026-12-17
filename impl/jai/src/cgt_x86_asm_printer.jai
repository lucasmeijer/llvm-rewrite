// The MCInst model the AsmPrinter hands to the instruction printer, and X86ATTInstPrinter (AT&T syntax):
// printInst and the operand printers that the generated printInstruction (cgt_x86_asm.jai) calls.
// Ported from lib/Target/X86/MCTargetDesc/X86ATTInstPrinter.cpp, X86InstPrinterCommon.cpp, X86ATTInstPrinter.h
// and include/llvm/MC/MCInst.h. Not ported (fatal when reached): printVecCompareInstr's vector compares with an
// immediate the mnemonic absorbs (CMPPS/VCMP*/VPCMP* families), verbose instruction comments (EmitAnyX86InstComments),
// address-size-override flags, markup.

Mc_Operand_Kind :: enum u8 { INVALID; REG; IMM; SFPIMM; DFPIMM; EXPR; INST; }
// One MCOperand. EXPR operands carry the MCExpr already printed by MCAsmInfo::printExpr (".LBB0_1", "foo@PLT",
// "x+8", ".LCPI0_0"); the producer (X86MCInstLower) renders them.
Mc_Operand :: struct {
    kind: Mc_Operand_Kind;
    reg: u32;
    imm: s64;
    fp: float64;
    expr: string;
}
// MCInst: opcode (X86.*), flags (X86::IP_* bits, see X86_IP), operands.
Mc_Inst :: struct {
    opcode: u32;
    flags: u32;
    ops: [..] Mc_Operand;
}

// X86::IP_* MCInst flags and X86::Addr* memory-operand offsets (X86BaseInfo.h; values printed from LLVM 23.1.5's
// headers with a C++ program, see gen/gen_x86_cg_asm.py).
X86_IP :: struct {
    HAS_OP_SIZE :: 1; HAS_AD_SIZE :: 2; HAS_REPEAT_NE :: 4; HAS_REPEAT :: 8; HAS_LOCK :: 16; HAS_NOTRACK :: 32;
    USE_VEX :: 256; USE_VEX2 :: 512; USE_VEX3 :: 1024; USE_EVEX :: 2048; USE_DISP8 :: 4096; USE_DISP32 :: 8192;
}
X86_ADDR :: struct { BaseReg :: 0; ScaleAmt :: 1; IndexReg :: 2; Disp :: 3; SegmentReg :: 4; NumOperands :: 5; }
// X86II TSFlags bits used by the printer.
X86II :: struct {
    LOCK :: 0x2000000; NOTRACK :: 0x2000000000000; EVEX_NF :: 0x10000000000000;
    ExplicitOpPrefixMask :: 0xc000000000000; ExplicitVEXPrefix :: 0x8000000000000; ExplicitEVEXPrefix :: 0xc000000000000;
    FormMask :: 0x7f; MRMSrcMem :: 0x19; OpPrefixMask :: 0x1800; PD :: 0x800; XS :: 0x1000; XD :: 0x1800;
    REX_W :: 0x20000; VEX_L :: 0x10000000000; EVEX_K :: 0x20000000000; EVEX_Z :: 0x40000000000;
    EVEX_L2 :: 0x80000000000; EVEX_B :: 0x100000000000;
}

X86_Att_Printer :: struct {
    sb: *String_Builder;
    mi: *Mc_Inst;
    address: u64;
    is_64bit: bool;              // STI.hasFeature(X86::Is64Bit)
    comments: *String_Builder;   // the CommentStream (verbose asm), or null
}

// X86ATTInstPrinter::printInst: writes what LLVM's printInst writes (it starts with "\t"; no newline, no comments).
// Comments (verbose asm) go to `comments` when given, one per line, without the "# " prefix.
x86_att_print_inst :: (sb: *String_Builder, mi: *Mc_Inst, is_64bit := true, address: u64 = 0, comments: *String_Builder = null) {
    p: X86_Att_Printer;
    p.sb = sb; p.mi = mi; p.is_64bit = is_64bit; p.address = address; p.comments = comments;
    x86att_print_inst_flags(*p);
    if mi.opcode == X86.CALLpcrel32 && is_64bit {
        append(sb, "\tcallq\t");
        x86att_printPCRelImm(*p, 0);
    } else if !x86att_print_alias_instr(*p) && !x86att_print_vec_compare_instr(*p) {
        x86att_print_instruction(*p);
    }
}

// X86InstPrinterCommon::printInstFlags (without the address-size override, which needs MC encoding analysis).
x86att_print_inst_flags :: (p: *X86_Att_Printer) {
    ts := mcid_ts_flags(p.mi.opcode);
    flags := p.mi.flags;
    if (ts & X86II.LOCK) || (flags & X86_IP.HAS_LOCK) append(p.sb, "\tlock\t");
    if (ts & X86II.NOTRACK) || (flags & X86_IP.HAS_NOTRACK) append(p.sb, "\tnotrack\t");
    if flags & X86_IP.HAS_REPEAT_NE append(p.sb, "\trepne\t");
    else if flags & X86_IP.HAS_REPEAT append(p.sb, "\trep\t");
    if (ts & X86II.EVEX_NF) && !begins_with(x86_opcode_name(p.mi.opcode), "CFCMOV") append(p.sb, "\t{nf}");
    if (flags & X86_IP.USE_VEX) || (ts & X86II.ExplicitOpPrefixMask) == X86II.ExplicitVEXPrefix append(p.sb, "\t{vex}");
    else if flags & X86_IP.USE_VEX2 append(p.sb, "\t{vex2}");
    else if flags & X86_IP.USE_VEX3 append(p.sb, "\t{vex3}");
    else if (flags & X86_IP.USE_EVEX) || (ts & X86II.ExplicitOpPrefixMask) == X86II.ExplicitEVEXPrefix append(p.sb, "\t{evex}");
    if flags & X86_IP.USE_DISP8 append(p.sb, "\t{disp8}");
    else if flags & X86_IP.USE_DISP32 append(p.sb, "\t{disp32}");
    if flags & X86_IP.HAS_AD_SIZE fatal("x86_att_print_inst: the address-size override flag is not supported");
}

// printAliasInstr (X86GenAsmWriter.inc): X86 has three alias patterns.
x86att_print_alias_instr :: (p: *X86_Att_Printer) -> bool {
    mi := p.mi;
    if mi.opcode == X86.AAD8i8 && mi.ops.count == 1 && mi.ops[0].kind == .IMM && mi.ops[0].imm == 10 { append(p.sb, "\taad"); return true; }
    if mi.opcode == X86.AAM8i8 && mi.ops.count == 1 && mi.ops[0].kind == .IMM && mi.ops[0].imm == 10 { append(p.sb, "\taam"); return true; }
    if mi.opcode == X86.XSTORE { append(p.sb, "\txstorerng"); return true; }
    return false;
}

// printVecCompareInstr: the SSE CMPPS/PD/SS/SD and VEX VCMP* forms whose immediate is folded into the mnemonic
// ("cmpeqss"). EVEX (AVX-512) compares and VPCMP / VPCOM are not ported yet: fatal.
x86att_print_vec_compare_instr :: (p: *X86_Att_Printer) -> bool {
    mi := p.mi;
    if mi.ops.count == 0 || mi.ops[mi.ops.count - 1].kind != .IMM return false;
    imm := mi.ops[mi.ops.count - 1].imm;
    n := x86_opcode_name(mi.opcode);
    if !n.count || (n[0] != #char "V" && n[0] != #char "C") return false;   // (every prefix below starts with V or C)
    is_vcmp := begins_with(n, "VCMP");
    is_cmp := begins_with(n, "CMPPD") || begins_with(n, "CMPPS") || begins_with(n, "CMPSD") || begins_with(n, "CMPSS");
    if !is_cmp && !is_vcmp {
        if begins_with(n, "VPCMP") || begins_with(n, "VPCOM") fatal("x86_att_print_inst: % is not supported yet (printVecCompareInstr)", n);
        return false;
    }
    sfx := slice(n, ifx is_vcmp then 4 else 3, 2);
    if sfx != "PD" && sfx != "PS" && sfx != "SD" && sfx != "SS" {
        if is_vcmp fatal("x86_att_print_inst: % is not supported yet (printVecCompareInstr)", n);
        return false;
    }
    if !(ends_with(n, "rri") || ends_with(n, "rmi") || ends_with(n, "rri_Int") || ends_with(n, "rmi_Int")) {
        if is_vcmp fatal("x86_att_print_inst: % is not supported yet (printVecCompareInstr)", n);
        return false;
    }
    ts := mcid_ts_flags(mi.opcode);
    if is_vcmp && (contains(n, "Z") || (ts & X86II.EVEX_K) || (ts & X86II.EVEX_B))
        fatal("x86_att_print_inst: AVX-512 compare % is not supported yet (printVecCompareInstr)", n);
    if is_vcmp { if imm < 0 || imm > 31 return false; }
    else { if imm < 0 || imm > 7 return false; }
    append(p.sb, "\t");
    append(p.sb, ifx is_vcmp then "vcmp" else "cmp");
    SSECC :: string.["eq", "lt", "le", "unord", "neq", "nlt", "nle", "ord", "eq_uq", "nge", "ngt", "false", "neq_oq", "ge",
                     "gt", "true", "eq_os", "lt_oq", "le_oq", "unord_s", "neq_us", "nlt_uq", "nle_uq", "ord_s", "eq_us",
                     "nge_uq", "ngt_uq", "false_os", "neq_os", "ge_oq", "gt_oq", "true_us"];
    append(p.sb, SSECC[imm]);
    append(p.sb, ifx sfx == "PD" then "pd\t" else ifx sfx == "PS" then "ps\t" else ifx sfx == "SD" then "sd\t" else "ss\t");
    mem := (ts & X86II.FormMask) == X86II.MRMSrcMem;
    if !is_vcmp {
        if mem x86att_printMemReference(p, 2);
        else x86att_printOperand(p, 2);
        append(p.sb, ", ");
        x86att_printOperand(p, 0);
        return true;
    }
    cur := 2;
    if mem { x86att_printMemReference(p, cur); cur -= 1; }
    else { x86att_printOperand(p, cur); cur -= 1; }
    append(p.sb, ", ");
    x86att_printOperand(p, cur);
    append(p.sb, ", ");
    x86att_printOperand(p, 0);
    return true;
}

x86att_op :: (p: *X86_Att_Printer, i: s64) -> *Mc_Operand {
    if i >= p.mi.ops.count fatal("x86_att_print_inst: % has no operand %", x86_opcode_name(p.mi.opcode), i);
    return *p.mi.ops[i];
}
// MCInstPrinter::formatImm (decimal; PrintImmHex is off by default).
x86att_format_imm :: (p: *X86_Att_Printer, v: s64) { sb_append_int(p.sb, v); }
x86att_print_reg_name :: (p: *X86_Att_Printer, reg: u32) {
    // "%" + the register's name, built once per register (x86att_register_name measures a C string per call)
    if reg < x86att_reg_text.count && x86att_reg_text[reg].count { append(p.sb, x86att_reg_text[reg]); return; }
    t := sprint("%%", "%", x86att_register_name(reg),, allocator = context.default_allocator);   // (lives for the process)
    if x86att_reg_text.count <= reg {
        x86att_reg_text.allocator = context.default_allocator;
        array_resize(*x86att_reg_text, X86.NUM_TARGET_REGS + 1);
    }
    x86att_reg_text[reg] = t;
    append(p.sb, t);
}
x86att_reg_text: [..] string;
// printExprOperand: an expression that starts with '$' is parenthesized.
x86att_print_expr_operand :: (p: *X86_Att_Printer, e: string) {
    if begins_with(e, "$") { append(p.sb, "("); append(p.sb, e); append(p.sb, ")"); }
    else append(p.sb, e);
}

x86att_printOperand :: (p: *X86_Att_Printer, op_no: s64) {
    op := x86att_op(p, op_no);
    if op.kind == {
      case .REG;
        x86att_print_reg_name(p, op.reg);
      case .IMM;
        imm := op.imm;
        append(p.sb, "$");
        x86att_format_imm(p, imm);
        if p.comments && (imm > 255 || imm < -256) {
            // format("imm = 0x%" PRIX16 / PRIX32 / PRIX64): upper-case hex without redundant sign bits
            h: string;
            if imm == cast(s64) cast,trunc(s16) imm h = tprint("%", formatInt(cast,trunc(u16) imm, base = 16));
            else if imm == cast(s64) cast,trunc(s32) imm h = tprint("%", formatInt(cast,trunc(u32) imm, base = 16));
            else h = tprint("%", formatInt(cast,no_check(u64) imm, base = 16));
            for 0..h.count - 1 if h[it] >= #char "a" && h[it] <= #char "f" h[it] -= 32;
            print_to_builder(p.comments, "imm = 0x%\n", h);
        }
      case .EXPR;
        append(p.sb, "$");
        append(p.sb, op.expr);
      case;
        fatal("x86_att_print_inst: unknown operand kind in printOperand (%)", op.kind);
    }
}

x86att_print_optional_seg_reg :: (p: *X86_Att_Printer, op_no: s64) {
    if x86att_op(p, op_no).reg != 0 {
        x86att_printOperand(p, op_no);
        append(p.sb, ":");
    }
}

x86att_printMemReference :: (p: *X86_Att_Printer, op: s64) {
    base := x86att_op(p, op + X86_ADDR.BaseReg);
    index := x86att_op(p, op + X86_ADDR.IndexReg);
    disp := x86att_op(p, op + X86_ADDR.Disp);
    x86att_print_optional_seg_reg(p, op + X86_ADDR.SegmentReg);
    if disp.kind == .IMM {
        if disp.imm != 0 || (index.reg == 0 && base.reg == 0) x86att_format_imm(p, disp.imm);
    } else {
        assert(disp.kind == .EXPR, "non-immediate displacement for LEA?");
        x86att_print_expr_operand(p, disp.expr);
    }
    if index.reg != 0 || base.reg != 0 {
        append(p.sb, "(");
        if base.reg != 0 x86att_printOperand(p, op + X86_ADDR.BaseReg);
        if index.reg != 0 {
            append(p.sb, ",");
            x86att_printOperand(p, op + X86_ADDR.IndexReg);
            scale := x86att_op(p, op + X86_ADDR.ScaleAmt).imm;
            if scale != 1 { append(p.sb, ","); sb_append_int(p.sb, scale); }
        }
        append(p.sb, ")");
    }
}
x86att_printbytemem :: x86att_printMemReference;
x86att_printwordmem :: x86att_printMemReference;
x86att_printdwordmem :: x86att_printMemReference;
x86att_printqwordmem :: x86att_printMemReference;
x86att_printxmmwordmem :: x86att_printMemReference;
x86att_printymmwordmem :: x86att_printMemReference;
x86att_printzmmwordmem :: x86att_printMemReference;
x86att_printtbytemem :: x86att_printMemReference;

x86att_printSrcIdx :: (p: *X86_Att_Printer, op: s64) {
    x86att_print_optional_seg_reg(p, op + 1);
    append(p.sb, "(");
    x86att_printOperand(p, op);
    append(p.sb, ")");
}
x86att_printDstIdx :: (p: *X86_Att_Printer, op: s64) {
    append(p.sb, "%es:(");
    x86att_printOperand(p, op);
    append(p.sb, ")");
}
x86att_printSrcIdx8 :: x86att_printSrcIdx;
x86att_printSrcIdx16 :: x86att_printSrcIdx;
x86att_printSrcIdx32 :: x86att_printSrcIdx;
x86att_printSrcIdx64 :: x86att_printSrcIdx;
x86att_printDstIdx8 :: x86att_printDstIdx;
x86att_printDstIdx16 :: x86att_printDstIdx;
x86att_printDstIdx32 :: x86att_printDstIdx;
x86att_printDstIdx64 :: x86att_printDstIdx;

x86att_printMemOffset :: (p: *X86_Att_Printer, op: s64) {
    disp := x86att_op(p, op);
    x86att_print_optional_seg_reg(p, op + 1);
    if disp.kind == .IMM x86att_format_imm(p, disp.imm);
    else x86att_print_expr_operand(p, disp.expr);
}
x86att_printMemOffs8 :: x86att_printMemOffset;
x86att_printMemOffs16 :: x86att_printMemOffset;
x86att_printMemOffs32 :: x86att_printMemOffset;
x86att_printMemOffs64 :: x86att_printMemOffset;

x86att_printU8Imm :: (p: *X86_Att_Printer, op: s64) {
    o := x86att_op(p, op);
    if o.kind == .EXPR { x86att_printOperand(p, op); return; }
    append(p.sb, "$");
    x86att_format_imm(p, o.imm & 0xff);
}

x86att_printSTiRegOperand :: (p: *X86_Att_Printer, op: s64) {
    reg := x86att_op(p, op).reg;
    if reg == X86.ST0 append(p.sb, "%st(0)");
    else x86att_print_reg_name(p, reg);
}

// X86InstPrinterCommon::printPCRelImm (PrintBranchImmAsAddress off, no symbolization).
x86att_printPCRelImm :: (p: *X86_Att_Printer, op: s64) {
    o := x86att_op(p, op);
    if o.kind == .IMM x86att_format_imm(p, o.imm);
    else x86att_print_expr_operand(p, o.expr);
}

// X86InstPrinterCommon::printCondCode. X86::isCCMPCC / isCTESTCC are approximated by the opcode name prefix.
x86att_printCondCode :: (p: *X86_Att_Printer, op: s64) {
    imm := x86att_op(p, op).imm;
    n := x86_opcode_name(p.mi.opcode);
    ccmp := begins_with(n, "CCMP") || begins_with(n, "CTEST");
    if imm == {
      case 0; append(p.sb, "o");
      case 1; append(p.sb, "no");
      case 2; append(p.sb, "b");
      case 3; append(p.sb, "ae");
      case 4; append(p.sb, "e");
      case 5; append(p.sb, "ne");
      case 6; append(p.sb, "be");
      case 7; append(p.sb, "a");
      case 8; append(p.sb, "s");
      case 9; append(p.sb, "ns");
      case 0xa; append(p.sb, ifx ccmp then "t" else "p");
      case 0xb; append(p.sb, ifx ccmp then "f" else "np");
      case 0xc; append(p.sb, "l");
      case 0xd; append(p.sb, "ge");
      case 0xe; append(p.sb, "le");
      case 0xf; append(p.sb, "g");
      case; fatal("x86_att_print_inst: invalid condcode argument %", imm);
    }
}

x86att_printCondFlags :: (p: *X86_Att_Printer, op: s64) {
    imm := x86att_op(p, op).imm;
    append(p.sb, "{dfv=");
    first := true;
    names :: string.["of", "sf", "zf", "cf"];
    bits :: s64.[8, 4, 2, 1];
    for names if imm & bits[it_index] {
        if !first append(p.sb, ",");
        append(p.sb, it);
        first = false;
    }
    append(p.sb, "}");
}

// X86::STATIC_ROUNDING: TO_NEAREST_INT = 0, TO_NEG_INF = 1, TO_POS_INF = 2, TO_ZERO = 3.
x86att_printRoundingControl :: (p: *X86_Att_Printer, op: s64) {
    imm := x86att_op(p, op).imm;
    if imm == {
      case 0; append(p.sb, "{rn-sae}");
      case 1; append(p.sb, "{rd-sae}");
      case 2; append(p.sb, "{ru-sae}");
      case 3; append(p.sb, "{rz-sae}");
      case; fatal("x86_att_print_inst: invalid rounding control %", imm);
    }
}

x86att_printVKPair :: (p: *X86_Att_Printer, op: s64) {
    reg := x86att_op(p, op).reg;
    if reg == {
      case X86.K0_K1; x86att_print_reg_name(p, X86.K0);
      case X86.K2_K3; x86att_print_reg_name(p, X86.K2);
      case X86.K4_K5; x86att_print_reg_name(p, X86.K4);
      case X86.K6_K7; x86att_print_reg_name(p, X86.K6);
      case; fatal("x86_att_print_inst: unknown mask pair register");
    }
}
