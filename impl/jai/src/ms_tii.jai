// X86InstrInfo hooks the SSA machine passes use: condition codes (X86::getCondFromMI & co.), commuting
// (findCommutedOpIndices / commuteInstruction, generic path only), analyzeCompare / optimizeCompareInstr,
// getConstValDefinedInReg / foldImmediate, isCoalescableExtInstr.
// Ported from llvm/lib/Target/X86/X86InstrInfo.cpp and llvm/lib/CodeGen/TargetInstrInfo.cpp.
// No APX (the _ND / NF variants never occur: no target feature enables them).

X86II_REX_W :: cast,no_check(u64) 1 << 17;   // X86II::REX_W (REXShift = 17)

// ---------------------------------------------------------------- condition codes
x86_is_jcc :: (o: u32) -> bool { return o == X86.JCC_1 || o == X86.JCC_2 || o == X86.JCC_4; }
x86_is_setcc :: (o: u32) -> bool { return o == X86.SETCCr || o == X86.SETCCm; }
x86_is_setzucc :: (o: u32) -> bool { return o == X86.SETZUCCr || o == X86.SETZUCCm; }
x86_is_cmovcc :: (o: u32) -> bool {
    return o == X86.CMOV16rr || o == X86.CMOV32rr || o == X86.CMOV64rr || o == X86.CMOV16rm || o == X86.CMOV32rm ||
           o == X86.CMOV64rm || o == X86.CMOV16rr_ND || o == X86.CMOV32rr_ND || o == X86.CMOV64rr_ND ||
           o == X86.CMOV16rm_ND || o == X86.CMOV32rm_ND || o == X86.CMOV64rm_ND;
}
x86_is_cfcmovcc :: (o: u32) -> bool { n := x86_opcode_name(o); return begins_with(n, "CFCMOV"); }
x86_is_ccmpcc :: (o: u32) -> bool { n := x86_opcode_name(o); return begins_with(n, "CCMP") || begins_with(n, "CTEST"); }

// X86::getCondSrcNoFromDesc
x86_get_cond_src_no_from_desc :: (o: u32) -> s64 {
    if !(x86_is_jcc(o) || x86_is_setcc(o) || x86_is_setzucc(o) || x86_is_cmovcc(o) || x86_is_cfcmovcc(o) || x86_is_ccmpcc(o))
        return -1;
    num_uses := cast(s64) mcid_num_operands(o) - cast(s64) mcid_num_defs(o);
    return num_uses - 1;
}
// X86::getCondFromMI
x86_get_cond_from_mi :: (i: Mi) -> u32 {
    o := mi_opc(i);
    n := x86_get_cond_src_no_from_desc(o);
    if n < 0 return X86.COND_INVALID;
    n += mcid_num_defs(o);
    return cast(u32) mi_op(i, n).imm;
}
x86_get_cond_from_branch :: (i: Mi) -> u32 { return ifx x86_is_jcc(mi_opc(i)) then x86_get_cond_from_mi(i) else X86.COND_INVALID; }
x86_get_cond_from_setcc :: (i: Mi) -> u32 {
    o := mi_opc(i);
    return ifx x86_is_setcc(o) || x86_is_setzucc(o) then x86_get_cond_from_mi(i) else X86.COND_INVALID;
}
x86_get_cond_from_cmov :: (i: Mi) -> u32 { return ifx x86_is_cmovcc(mi_opc(i)) then x86_get_cond_from_mi(i) else X86.COND_INVALID; }

// X86::GetOppositeBranchCondition
x86_get_opposite_branch_condition :: (cc: u32) -> u32 {
    if cc == {
        case X86.COND_E; return X86.COND_NE;   case X86.COND_NE; return X86.COND_E;
        case X86.COND_L; return X86.COND_GE;   case X86.COND_LE; return X86.COND_G;
        case X86.COND_G; return X86.COND_LE;   case X86.COND_GE; return X86.COND_L;
        case X86.COND_B; return X86.COND_AE;   case X86.COND_BE; return X86.COND_A;
        case X86.COND_A; return X86.COND_BE;   case X86.COND_AE; return X86.COND_B;
        case X86.COND_S; return X86.COND_NS;   case X86.COND_NS; return X86.COND_S;
        case X86.COND_P; return X86.COND_NP;   case X86.COND_NP; return X86.COND_P;
        case X86.COND_O; return X86.COND_NO;   case X86.COND_NO; return X86.COND_O;
        case X86.COND_NE_OR_P; return X86.COND_E_AND_NP;
        case X86.COND_E_AND_NP; return X86.COND_NE_OR_P;
    }
    ra_fatal("illegal condition code");
    return X86.COND_INVALID;
}
// getSwappedCondition (X86InstrInfo.cpp)
x86_get_swapped_condition :: (cc: u32) -> u32 {
    if cc == {
        case X86.COND_E; return X86.COND_E;    case X86.COND_NE; return X86.COND_NE;
        case X86.COND_L; return X86.COND_G;    case X86.COND_LE; return X86.COND_GE;
        case X86.COND_G; return X86.COND_L;    case X86.COND_GE; return X86.COND_LE;
        case X86.COND_B; return X86.COND_A;    case X86.COND_BE; return X86.COND_AE;
        case X86.COND_A; return X86.COND_B;    case X86.COND_AE; return X86.COND_BE;
    }
    return X86.COND_INVALID;
}

// ---------------------------------------------------------------- commuting
MS_COMMUTE_ANY_OPERAND_INDEX :: cast(s64) -1;

// TargetInstrInfo::fixCommutedOpIndices
ms_fix_commuted_op_indices :: (r1: *s64, r2: *s64, c1: s64, c2: s64) -> bool {
    if r1.* == MS_COMMUTE_ANY_OPERAND_INDEX && r2.* == MS_COMMUTE_ANY_OPERAND_INDEX { r1.* = c1; r2.* = c2; return true; }
    if r1.* == MS_COMMUTE_ANY_OPERAND_INDEX {
        if r2.* == c1 r1.* = c2; else if r2.* == c2 r1.* = c1; else return false;
        return true;
    }
    if r2.* == MS_COMMUTE_ANY_OPERAND_INDEX {
        if r1.* == c1 r2.* = c2; else if r1.* == c2 r2.* = c1; else return false;
        return true;
    }
    return (r1.* == c1 && r2.* == c2) || (r1.* == c2 && r2.* == c1);
}

// Opcodes X86InstrInfo::findCommutedOpIndices / commuteInstructionImpl treat specially (immediate rewrites, opcode
// changes, FMA groups, ...). Not ported: such instructions are reported as not commutable (fewer folds, never
// wrong code).
tii_x86_special_commute :: (o: u32) -> bool {
    if x86_is_cmovcc(o) return true;
    n := x86_opcode_name(o);
    for p: string.["SHRD", "SHLD", "PFSUB", "BLEND", "PBLEND", "VPBLEND", "INSERTPS", "VINSERTPS", "MOVSD", "MOVSS", "VMOVS",
                   "SHUFPD", "VPCOM", "VPERM", "MOVHLPS", "VMOVHLPS", "UNPCKHPD", "VUNPCKHPD", "CMPS", "CMPP", "VCMP",
                   "VPCMP", "PCLMUL", "VPCLMUL", "VPTERNLOG", "VFM", "VFNM", "VPMADD52", "VPDP"]
        if begins_with(n, p) return true;
    return false;
}

// X86InstrInfo::findCommutedOpIndices (generic TargetInstrInfo path)
ms_find_commuted_op_indices :: (i: Mi, r1: *s64, r2: *s64) -> bool {
    o := mi_opc(i);
    if !mcid_is_commutable(o) return false;
    if tii_x86_special_commute(o) return false;
    c1 := cast(s64) mcid_num_defs(o);
    c2 := c1 + 1;
    if !ms_fix_commuted_op_indices(r1, r2, c1, c2) return false;
    if mi_op(i, r1.*).kind != .REGISTER || mi_op(i, r2.*).kind != .REGISTER return false;
    return true;
}

// TargetInstrInfo::commuteInstructionImpl(MI, NewMI = false, Idx1, Idx2) in place
ms_commute_instruction_impl :: (i: Mi, idx1: s64, idx2: s64) {
    has_def := mcid_num_defs(mi_opc(i)) != 0;
    reg0: Mreg = 0; sub0: u16 = 0;
    if has_def { reg0 = mi_op(i, 0).reg; sub0 = mi_op(i, 0).sub_reg; }
    a := mi_op(i, idx1); b := mi_op(i, idx2);
    reg1 := a.reg; sub1 := a.sub_reg; reg2 := b.reg; sub2 := b.sub_reg;
    kill1 := (a.flags & MO_KILL) != 0; kill2 := (b.flags & MO_KILL) != 0;
    undef1 := (a.flags & MO_UNDEF) != 0; undef2 := (b.flags & MO_UNDEF) != 0;
    int1 := (a.flags & MO_INTERNAL_READ) != 0; int2 := (b.flags & MO_INTERNAL_READ) != 0;
    ren1 := (a.flags & MO_RENAMABLE) != 0; ren2 := (b.flags & MO_RENAMABLE) != 0;
    // If destination is tied to either of the commuted source registers, then it must be updated.
    if has_def && reg0 == reg1 && mcid_tied_to(mi_opc(i), cast(u32) idx1) == 0 { kill2 = false; reg0 = reg2; sub0 = sub2; }
    else if has_def && reg0 == reg2 && mcid_tied_to(mi_opc(i), cast(u32) idx2) == 0 { kill1 = false; reg0 = reg1; sub0 = sub1; }
    if has_def { mo_set_reg(mi_op_id(i, 0), reg0); mi_op(i, 0).sub_reg = sub0; }
    mo_set_reg(mi_op_id(i, idx2), reg1); mo_set_reg(mi_op_id(i, idx1), reg2);
    a = mi_op(i, idx1); b = mi_op(i, idx2);
    b.sub_reg = sub1; a.sub_reg = sub2;
    set :: (o: *Mach_Operand, f: u16, v: bool) { if v o.flags |= f; else o.flags &= ~f; }
    set(b, MO_KILL, kill1); set(a, MO_KILL, kill2);
    set(b, MO_UNDEF, undef1); set(a, MO_UNDEF, undef2);
    set(b, MO_INTERNAL_READ, int1); set(a, MO_INTERNAL_READ, int2);
    // Avoid calling isRenamable for virtual registers since we assert that renamable property is only queried/set
    // for physical registers.
    if mreg_is_physical(reg1) set(b, MO_RENAMABLE, ren1);
    if mreg_is_physical(reg2) set(a, MO_RENAMABLE, ren2);
}

// TargetInstrInfo::commuteInstruction(MI, NewMI = false, Idx1 = Any, Idx2 = Any); false when not commutable
ms_commute_instruction :: (i: Mi, idx1: s64 = MS_COMMUTE_ANY_OPERAND_INDEX, idx2: s64 = MS_COMMUTE_ANY_OPERAND_INDEX) -> bool {
    a := idx1; b := idx2;
    if (a == MS_COMMUTE_ANY_OPERAND_INDEX || b == MS_COMMUTE_ANY_OPERAND_INDEX) && !ms_find_commuted_op_indices(i, *a, *b)
        return false;
    if tii_x86_special_commute(mi_opc(i)) return false;
    ms_commute_instruction_impl(i, a, b);
    return true;
}

// ---------------------------------------------------------------- analyzeCompare / optimizeCompareInstr
Cmp_Info :: struct { src: Mreg; src2: Mreg; mask: s64; value: s64; }

// X86InstrInfo::analyzeCompare
tii_analyze_compare :: (i: Mi, ci: *Cmp_Info) -> bool {
    o := mi_opc(i);
    ci.* = .{};
    if o == {
        case X86.CMP64ri32; #through; case X86.CMP32ri; #through; case X86.CMP16ri; #through; case X86.CMP8ri;
            ci.src = mi_op(i, 0).reg;
            if mi_op(i, 1).kind == .IMMEDIATE { ci.mask = -1; ci.value = mi_op(i, 1).imm; }
            return true;
        case X86.SUB64rm; #through; case X86.SUB32rm; #through; case X86.SUB16rm; #through; case X86.SUB8rm;
            ci.src = mi_op(i, 1).reg;
            return true;
        case X86.SUB64rr; #through; case X86.SUB32rr; #through; case X86.SUB16rr; #through; case X86.SUB8rr;
            ci.src = mi_op(i, 1).reg; ci.src2 = mi_op(i, 2).reg;
            return true;
        case X86.SUB64ri32; #through; case X86.SUB32ri; #through; case X86.SUB16ri; #through; case X86.SUB8ri;
            ci.src = mi_op(i, 1).reg;
            if mi_op(i, 2).kind == .IMMEDIATE { ci.mask = -1; ci.value = mi_op(i, 2).imm; }
            return true;
        case X86.CMP64rr; #through; case X86.CMP32rr; #through; case X86.CMP16rr; #through; case X86.CMP8rr;
            ci.src = mi_op(i, 0).reg; ci.src2 = mi_op(i, 1).reg;
            return true;
        case X86.TEST8rr; #through; case X86.TEST16rr; #through; case X86.TEST32rr; #through; case X86.TEST64rr;
            ci.src = mi_op(i, 0).reg;
            if mi_op(i, 1).reg != ci.src return false;
            ci.mask = -1; ci.value = 0;
            return true;
        case X86.TEST64ri32; #through; case X86.TEST32ri; #through; case X86.TEST16ri; #through; case X86.TEST8ri;
            ci.src = mi_op(i, 0).reg;
            return true;
    }
    return false;
}

// X86InstrInfo::isRedundantFlagInstr
tii_is_redundant_flag_instr :: (flag_i: Mi, ci: Cmp_Info, oi: Mi, is_swapped: *bool, imm_delta: *s64) -> bool {
    o := mi_opc(oi);
    if o == X86.CMP64rr || o == X86.CMP32rr || o == X86.CMP16rr || o == X86.CMP8rr ||
       o == X86.SUB64rr || o == X86.SUB32rr || o == X86.SUB16rr || o == X86.SUB8rr {
        oc: Cmp_Info;
        if !tii_analyze_compare(oi, *oc) || oc.mask != ci.mask || oc.value != ci.value return false;
        if ci.src == oc.src && ci.src2 == oc.src2 { is_swapped.* = false; return true; }
        if ci.src == oc.src2 && ci.src2 == oc.src { is_swapped.* = true; return true; }
        return false;
    }
    if o == X86.CMP64ri32 || o == X86.CMP32ri || o == X86.CMP16ri || o == X86.CMP8ri ||
       o == X86.TEST64ri32 || o == X86.TEST32ri || o == X86.TEST16ri || o == X86.TEST8ri ||
       o == X86.SUB64ri32 || o == X86.SUB32ri || o == X86.SUB16ri || o == X86.SUB8ri ||
       o == X86.TEST64rr || o == X86.TEST32rr || o == X86.TEST16rr || o == X86.TEST8rr {
        if ci.mask != 0 {
            oc: Cmp_Info;
            if tii_analyze_compare(oi, *oc) && ci.src == oc.src && ci.mask == oc.mask {
                if oc.value == ci.value { imm_delta.* = 0; return true; }
                else if cast,no_check(u64) ci.value == cast,no_check(u64) oc.value - 1 { imm_delta.* = -1; return true; }
                else if cast,no_check(u64) ci.value == cast,no_check(u64) oc.value + 1 { imm_delta.* = 1; return true; }
                else return false;
            }
        }
        return mi_is_identical_to(flag_i, oi);
    }
    return false;
}

tii_truncated_shift_count :: (i: Mi, k: s64) -> u64 {
    mask: u64 = ifx (mcid_ts_flags(mi_opc(i)) & X86II_REX_W) then cast,no_check(u64) 63 else 31;
    return (cast,no_check(u64) mi_op(i, k).imm) & mask;
}

x86_is_and_opcode :: (o: u32) -> bool {
    n := x86_opcode_name(o);
    return n.count > 3 && begins_with(n, "AND") && n[3] >= #char "0" && n[3] <= #char "9";
}

// isDefConvertible (X86InstrInfo.cpp)
tii_is_def_convertible :: (i: Mi, no_sign_flag: *bool, clears_overflow_flag: *bool) -> bool {
    no_sign_flag.* = false; clears_overflow_flag.* = false;
    o := mi_opc(i);
    if o == X86.ADD64rm || o == X86.ADD32rm {
        f := mi_op(i, 5).target_flags;
        if f == X86II_MO_GOTTPOFF || f == X86II_MO_INDNTPOFF || f == X86II_MO_GOTNTPOFF return false;
    }
    if o == X86.SAR8ri || o == X86.SAR16ri || o == X86.SAR32ri || o == X86.SAR64ri ||
       o == X86.SHR8ri || o == X86.SHR16ri || o == X86.SHR32ri || o == X86.SHR64ri
        return tii_truncated_shift_count(i, 2) != 0;
    if o == X86.SHL8ri || o == X86.SHL16ri || o == X86.SHL32ri || o == X86.SHL64ri {
        sh := tii_truncated_shift_count(i, 2);
        if sh < 4 && sh > 0 return false;   // isTruncatedShiftCountForLEA
        return sh != 0;
    }
    if o == X86.SHRD16rri8 || o == X86.SHRD32rri8 || o == X86.SHRD64rri8 ||
       o == X86.SHLD16rri8 || o == X86.SHLD32rri8 || o == X86.SHLD64rri8
        return tii_truncated_shift_count(i, 3) != 0;
    n := x86_opcode_name(o);
    // SUB/ADD/ADC/SBB {64ri32,32ri,16ri,8ri,rr,rm}, DEC/INC/NEG r, LZCNT/POPCNT/TZCNT rr/rm
    for p: string.["SUB", "ADD", "ADC", "SBB"] {
        if !begins_with(n, p) continue;
        rest := slice(n, p.count, n.count - p.count);
        for s: string.["64ri32", "32ri", "16ri", "8ri", "64rr", "32rr", "16rr", "8rr", "64rm", "32rm", "16rm", "8rm"]
            if rest == s return true;
    }
    for p: string.["DEC", "INC", "NEG"] {
        if !begins_with(n, p) continue;
        rest := slice(n, p.count, n.count - p.count);
        if rest == "64r" || rest == "32r" || rest == "16r" || rest == "8r" return true;
    }
    for p: string.["LZCNT", "POPCNT", "TZCNT"] {
        if !begins_with(n, p) continue;
        rest := slice(n, p.count, n.count - p.count);
        if rest == "16rr" || rest == "16rm" || rest == "32rr" || rest == "32rm" || rest == "64rr" || rest == "64rm" return true;
    }
    for p: string.["AND", "XOR", "OR"] {
        if !begins_with(n, p) continue;
        rest := slice(n, p.count, n.count - p.count);
        for s: string.["64ri32", "32ri", "16ri", "8ri", "64rr", "32rr", "16rr", "8rr", "64rm", "32rm", "16rm", "8rm"]
            if rest == s { clears_overflow_flag.* = true; return true; }
    }
    for p: string.["ANDN", "BLSI", "BLSMSK", "BLSR", "BLCFILL", "BLCI", "BLCIC", "BLCMSK", "BLCS", "BLSFILL", "BLSIC",
                   "BZHI", "T1MSKC", "TZMSK"] {
        if !begins_with(n, p) continue;
        rest := slice(n, p.count, n.count - p.count);
        if rest == "32rr" || rest == "32rm" || rest == "64rr" || rest == "64rm" { clears_overflow_flag.* = true; return true; }
    }
    if n == "BEXTR32rr" || n == "BEXTR64rr" || n == "BEXTR32rm" || n == "BEXTR64rm" || n == "BEXTRI32ri" ||
       n == "BEXTRI32mi" || n == "BEXTRI64ri" || n == "BEXTRI64mi" {
        no_sign_flag.* = true;
        return true;
    }
    return false;
}

// isUseDefConvertible: (condition, operand index) or (COND_INVALID, _)
tii_is_use_def_convertible :: (i: Mi) -> u32, s64 {
    o := mi_opc(i);
    if o == X86.NEG8r || o == X86.NEG16r || o == X86.NEG32r || o == X86.NEG64r return X86.COND_AE, 1;
    if o == X86.LZCNT16rr || o == X86.LZCNT32rr || o == X86.LZCNT64rr return X86.COND_B, 1;
    if o == X86.POPCNT16rr || o == X86.POPCNT32rr || o == X86.POPCNT64rr return X86.COND_E, 1;
    if o == X86.TZCNT16rr || o == X86.TZCNT32rr || o == X86.TZCNT64rr return X86.COND_B, 1;
    if o == X86.BSF16rr || o == X86.BSF32rr || o == X86.BSF64rr || o == X86.BSR16rr || o == X86.BSR32rr || o == X86.BSR64rr
        return X86.COND_E, 2;
    if o == X86.BLSI32rr || o == X86.BLSI64rr return X86.COND_AE, 1;
    if o == X86.BLSR32rr || o == X86.BLSR64rr || o == X86.BLSMSK32rr || o == X86.BLSMSK64rr return X86.COND_B, 1;
    return X86.COND_INVALID, -1;
}

// MachineInstr::modifiesRegister(Reg, TRI) / readsRegister(Reg, TRI) / killsRegister(Reg, TRI)
mi_modifies_register :: (i: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER_MASK {
            mask := mfn.reg_masks[op.index];
            if !((mask[reg / 32] >> (reg % 32)) & 1) return true;
            continue;
        }
        if op.kind != .REGISTER || !(op.flags & MO_DEF) || !mreg_is_physical(op.reg) continue;
        if x86_regs_overlap(op.reg, reg) return true;
    }
    return false;
}
mi_reads_register :: (i: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_DEF) || !mreg_is_physical(op.reg) continue;
        if x86_regs_overlap(op.reg, reg) return true;
    }
    return false;
}
mi_kills_register :: (i: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || (op.flags & MO_DEF) || !(op.flags & MO_KILL) || !mreg_is_physical(op.reg) continue;
        if x86_is_sub_register_eq(op.reg, reg) return true;
    }
    return false;
}

// findRedundantFlagInstr (X86InstrInfo.cpp)
tii_find_redundant_flag_instr :: (cmp_i: Mi, cmp_val_def: Mi, and_instr: *Mi, no_sign_flag: *bool, clears_overflow: *bool) -> bool {
    co := mi_opc(cmp_i); vo := mi_opc(cmp_val_def);
    if !(vo == X86.SUBREG_TO_REG && co == X86.TEST64rr) && !(vo == X86.COPY && co == X86.TEST16rr) return false;
    vreg_def := MI_NONE;
    if co == X86.TEST16rr {
        if !mreg_is_virtual(mi_op(cmp_val_def, 1).reg) return false;
        vreg_def = mri_get_vreg_def(mi_op(cmp_val_def, 1).reg);
        if vreg_def == MI_NONE return false;
        d := mi_opc(vreg_def);
        if !((d == X86.AND32ri || d == X86.AND64ri32) && mi_op(vreg_def, 2).kind == .IMMEDIATE &&
             cast,no_check(u64) mi_op(vreg_def, 2).imm < 65536) return false;
    }
    if co == X86.TEST64rr {
        // SUBREG_TO_REG's sub-register index operand (the last explicit operand)
        idx_op := ifx mi_num_operands(cmp_val_def) > 3 && mi_op(cmp_val_def, 3).kind == .IMMEDIATE then 3 else 2;
        if mi_op(cmp_val_def, idx_op).imm != X86.sub_32bit return false;
        vreg_def = mri_get_vreg_def(mi_op(cmp_val_def, idx_op - 1).reg);
    }
    if vreg_def == MI_NONE return false;
    if mfn.instrs[vreg_def].parent != mfn.instrs[cmp_val_def].parent return false;
    if x86_is_and_opcode(mi_opc(vreg_def)) && mi_modifies_register(vreg_def, X86.EFLAGS) {
        it := mfn.instrs[vreg_def].next;
        while it != cmp_val_def {
            if mi_modifies_register(it, X86.EFLAGS) return false;
            it = mfn.instrs[it].next;
        }
        and_instr.* = vreg_def;
        no_sign_flag.* = true;
        clears_overflow.* = true;
        return true;
    }
    return false;
}

// APInt helpers for the ImmDelta checks (BitWidth = register size of SrcReg's class)
tii_signed_min :: (bits: u32) -> s64 { return -(cast(s64) 1 << (bits - 1)); }
tii_signed_max :: (bits: u32) -> s64 { if bits >= 64 return 0x7FFF_FFFF_FFFF_FFFF; return (cast(s64) 1 << (bits - 1)) - 1; }
tii_umax_eq :: (bits: u32, v: s64) -> bool { if bits >= 64 return v == -1; return cast,no_check(u64) v == ((cast,no_check(u64) 1 << bits) - 1); }
tii_signed_min_eq :: (bits: u32, v: s64) -> bool {
    // APInt == int64_t compares the APInt (sign-extended to 64 bits? no: zero-extended value) with uint64_t(v)
    m := (cast,no_check(u64) 1) << (bits - 1);
    return cast,no_check(u64) v == m;
}
tii_signed_max_eq :: (bits: u32, v: s64) -> bool { return cast,no_check(u64) v == cast,no_check(u64) tii_signed_max(bits); }

// X86InstrInfo::optimizeCompareInstr
tii_optimize_compare_instr :: (cmp_i: Mi, ci_in: Cmp_Info) -> bool {
    ci := ci_in;
    co := mi_opc(cmp_i);
    new_opc: u32 = 0;
    if co == {
        case X86.SUB64rm; new_opc = X86.CMP64rm;  case X86.SUB32rm; new_opc = X86.CMP32rm;
        case X86.SUB16rm; new_opc = X86.CMP16rm;  case X86.SUB8rm; new_opc = X86.CMP8rm;
        case X86.SUB64rr; new_opc = X86.CMP64rr;  case X86.SUB32rr; new_opc = X86.CMP32rr;
        case X86.SUB16rr; new_opc = X86.CMP16rr;  case X86.SUB8rr; new_opc = X86.CMP8rr;
        case X86.SUB64ri32; new_opc = X86.CMP64ri32;  case X86.SUB32ri; new_opc = X86.CMP32ri;
        case X86.SUB16ri; new_opc = X86.CMP16ri;  case X86.SUB8ri; new_opc = X86.CMP8ri;
    }
    if new_opc {
        if !mri_use_nodbg_empty(mi_op(cmp_i, 0).reg) return false;
        mfn.instrs[cmp_i].opcode = new_opc;
        mi_remove_operand(cmp_i, 0);
        mfn.instrs[cmp_i].instr_num = 0;
        if new_opc == X86.CMP64rm || new_opc == X86.CMP32rm || new_opc == X86.CMP16rm || new_opc == X86.CMP8rm return false;
    }

    is_cmp_zero := ci.mask != 0 && ci.value == 0;
    if mreg_is_physical(ci.src2) return false;
    src_reg_def := mri_get_vreg_def(ci.src);

    mi_ := MI_NONE; sub := MI_NONE; movr0 := MI_NONE;
    no_sign_flag := false; clears_overflow := false; should_update_cc := false; is_swapped := false;
    op_no: s64 = 0;
    new_cc: u32 = X86.COND_INVALID;
    imm_delta: s64 = 0;

    cmp_mbb := mfn.instrs[cmp_i].parent;
    b := cmp_mbb;
    from := mfn.instrs[cmp_i].prev;
    while true {
        inst := from;
        while inst != MI_NONE {
            if inst == src_reg_def {
                if is_cmp_zero && tii_is_def_convertible(inst, *no_sign_flag, *clears_overflow) { mi_ = inst; break; }
                and_i := MI_NONE;
                if is_cmp_zero && tii_find_redundant_flag_instr(cmp_i, inst, *and_i, *no_sign_flag, *clears_overflow) {
                    mi_ = and_i; break;
                }
                return false;
            }
            if mi_modifies_register(inst, X86.EFLAGS) {
                if is_cmp_zero {
                    new_cc, op_no = tii_is_use_def_convertible(inst);
                    if new_cc != X86.COND_INVALID && mi_op(inst, op_no).kind == .REGISTER && mi_op(inst, op_no).reg == ci.src {
                        should_update_cc = true; mi_ = inst; break;
                    }
                }
                if tii_is_redundant_flag_instr(cmp_i, ci, inst, *is_swapped, *imm_delta) { sub = inst; break; }
                if movr0 == MI_NONE && mi_opc(inst) == X86.MOV32r0 && mi_register_def_is_dead(inst, X86.EFLAGS) {
                    movr0 = inst;
                    inst = mfn.instrs[inst].prev;
                    continue;
                }
                // no NF variants (no APX)
                return false;
            }
            inst = mfn.instrs[inst].prev;
        }
        if mi_ != MI_NONE || sub != MI_NONE break;
        if mfn.blocks[b].preds.count != 1 return false;
        b = mfn.blocks[b].preds[0];
        from = mfn.blocks[b].last;
    }

    flags_may_live_out := true;
    Op_Update :: struct { i: Mi; cc: u32; }
    ops_to_update: [..] Op_Update; ops_to_update.allocator = temp;
    instr := mfn.instrs[cmp_i].next;
    while instr != MI_NONE {
        defer instr = mfn.instrs[instr].next;
        modify := mi_modifies_register(instr, X86.EFLAGS);
        use := mi_reads_register(instr, X86.EFLAGS);
        if !use && modify { flags_may_live_out = false; break; }
        if !use && !modify continue;
        old_cc := x86_get_cond_from_mi(instr);
        if (mi_ != MI_NONE || is_swapped || imm_delta != 0) && old_cc == X86.COND_INVALID return false;
        replacement: u32 = X86.COND_INVALID;
        if mi_ != MI_NONE {
            if old_cc == {
                case X86.COND_A; #through; case X86.COND_AE; #through; case X86.COND_B; #through; case X86.COND_BE;
                    return false;
                case X86.COND_G; #through; case X86.COND_GE; #through; case X86.COND_L; #through; case X86.COND_LE;
                    if no_sign_flag return false;
                    if !clears_overflow return false;
                case X86.COND_O; #through; case X86.COND_NO;
                    if !clears_overflow return false;
                case X86.COND_S; #through; case X86.COND_NS;
                    if no_sign_flag return false;
            }
            if should_update_cc {
                if old_cc == X86.COND_E replacement = new_cc;
                else if old_cc == X86.COND_NE replacement = x86_get_opposite_branch_condition(new_cc);
                else return false;
            }
        } else if is_swapped {
            replacement = x86_get_swapped_condition(old_cc);
            if replacement == X86.COND_INVALID return false;
            should_update_cc = true;
        } else if imm_delta != 0 {
            bits := x86_rc_reg_size_bits(mri_reg_class(ci.src));
            v := ci.value;
            if old_cc == {
                case X86.COND_L;  if imm_delta != 1 || tii_signed_min_eq(bits, v) return false; replacement = X86.COND_LE;
                case X86.COND_B;  if imm_delta != 1 || v == 0 return false; replacement = X86.COND_BE;
                case X86.COND_GE; if imm_delta != 1 || tii_signed_min_eq(bits, v) return false; replacement = X86.COND_G;
                case X86.COND_AE; if imm_delta != 1 || v == 0 return false; replacement = X86.COND_A;
                case X86.COND_G;  if imm_delta != -1 || tii_signed_max_eq(bits, v) return false; replacement = X86.COND_GE;
                case X86.COND_A;  if imm_delta != -1 || tii_umax_eq(bits, v) return false; replacement = X86.COND_AE;
                case X86.COND_LE; if imm_delta != -1 || tii_signed_max_eq(bits, v) return false; replacement = X86.COND_L;
                case X86.COND_BE; if imm_delta != -1 || tii_umax_eq(bits, v) return false; replacement = X86.COND_B;
                case; return false;
            }
            should_update_cc = true;
        }
        if should_update_cc && replacement != old_cc array_add(*ops_to_update, .{instr, replacement});
        if modify || mi_kills_register(instr, X86.EFLAGS) { flags_may_live_out = false; break; }
    }

    if (mi_ != MI_NONE || should_update_cc) && flags_may_live_out {
        for s: mfn.blocks[cmp_mbb].succs if mbb_is_live_in(s, X86.EFLAGS) return false;
    }

    if mi_ != MI_NONE sub = mi_;
    sub_bb := mfn.instrs[sub].parent;
    if movr0 != MI_NONE {
        if cmp_mbb != sub_bb return false;
        ins := sub;
        while ins != MI_NONE {
            if !mi_reads_register(ins, X86.EFLAGS) && mi_modifies_register(ins, X86.EFLAGS) {
                mi_remove_from_parent(movr0);
                mbb_insert(mfn.instrs[ins].parent, ins, movr0);
                break;
            }
            ins = mfn.instrs[ins].prev;
        }
        if ins == MI_NONE return false;
    }

    k := mi_find_register_def_operand_idx(sub, X86.EFLAGS);
    if k < 0 ra_fatal("optimizeCompareInstr: unable to locate a def EFLAGS operand");
    mi_op(sub, k).flags &= ~MO_DEAD;

    mi_erase(cmp_i);

    for ops_to_update {
        n := cast(s64) mcid_num_operands(mi_opc(it.i)) - 1;
        mi_op(it.i, n).imm = it.cc;
    }
    bb := cmp_mbb;
    while bb != sub_bb {
        if mfn.blocks[bb].preds.count != 1 ra_fatal("optimizeCompareInstr: expected exactly one predecessor");
        if !mbb_is_live_in(bb, X86.EFLAGS) mbb_add_live_in(bb, X86.EFLAGS);
        bb = mfn.blocks[bb].preds[0];
    }
    return true;
}

mri_use_nodbg_empty :: (r: Mreg) -> bool {
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) && !(op.flags & MO_DEBUG) return false;
        o = op.reg_next;
    }
    return true;
}

// ---------------------------------------------------------------- immediates

// X86InstrInfo::getConstValDefinedInReg
tii_get_const_val_defined_in_reg :: (i: Mi, reg: Mreg, imm: *s64) -> bool {
    mov_reg := reg;
    mov_mi := i;
    if mi_opc(i) == X86.SUBREG_TO_REG {
        // %6:gr64 = SUBREG_TO_REG [0,] killed %8:gr32, %subreg.sub_32bit
        n := mi_num_operands(i);
        sub_idx := mi_op(i, n - 1).imm;
        mov_reg = mi_op(i, n - 2).reg;
        if sub_idx != X86.sub_32bit return false;
        mov_mi = mri_get_vreg_def(mov_reg);
        if mov_mi == MI_NONE return false;
    }
    o := mi_opc(mov_mi);
    if o == X86.MOV32r0 && mi_op(mov_mi, 0).reg == mov_reg { imm.* = 0; return true; }
    if o != X86.MOV32ri && o != X86.MOV64ri && o != X86.MOV32ri64 && o != X86.MOV8ri return false;
    if mi_op(mov_mi, 1).kind != .IMMEDIATE || mi_op(mov_mi, 0).reg != mov_reg return false;
    imm.* = mi_op(mov_mi, 1).imm;
    return true;
}

tii_can_convert_2_copy :: (o: u32) -> bool {
    return o == X86.ADD64ri32 || o == X86.SUB64ri32 || o == X86.OR64ri32 || o == X86.XOR64ri32 ||
           o == X86.ADD32ri || o == X86.SUB32ri || o == X86.OR32ri || o == X86.XOR32ri;
}

// convertALUrr2ALUri
tii_convert_alu_rr_2_ri :: (o: u32) -> u32 {
    if o == {
        case X86.ADC64rr; return X86.ADC64ri32;  case X86.SBB64rr; return X86.SBB64ri32;
        case X86.AND64rr; return X86.AND64ri32;  case X86.OR64rr; return X86.OR64ri32;
        case X86.XOR64rr; return X86.XOR64ri32;
        case X86.SHR64rCL; return X86.SHR64ri;   case X86.SHL64rCL; return X86.SHL64ri;
        case X86.SAR64rCL; return X86.SAR64ri;   case X86.ROL64rCL; return X86.ROL64ri;
        case X86.ROR64rCL; return X86.ROR64ri;   case X86.RCL64rCL; return X86.RCL64ri;
        case X86.RCR64rCL; return X86.RCR64ri;
        case X86.ADD32rr; return X86.ADD32ri;    case X86.ADC32rr; return X86.ADC32ri;
        case X86.SUB32rr; return X86.SUB32ri;    case X86.SBB32rr; return X86.SBB32ri;
        case X86.AND32rr; return X86.AND32ri;    case X86.OR32rr; return X86.OR32ri;
        case X86.XOR32rr; return X86.XOR32ri;
        case X86.SHR32rCL; return X86.SHR32ri;   case X86.SHL32rCL; return X86.SHL32ri;
        case X86.SAR32rCL; return X86.SAR32ri;   case X86.ROL32rCL; return X86.ROL32ri;
        case X86.ROR32rCL; return X86.ROR32ri;   case X86.RCL32rCL; return X86.RCL32ri;
        case X86.RCR32rCL; return X86.RCR32ri;
        case X86.ADD64rr; return X86.ADD64ri32;  case X86.SUB64rr; return X86.SUB64ri32;
        case X86.TEST64rr; return X86.TEST64ri32; case X86.CMP64rr; return X86.CMP64ri32;
        case X86.TEST32rr; return X86.TEST32ri;  case X86.CMP32rr; return X86.CMP32ri;
    }
    return 0;
}

tii_is_shift_rotate_cl :: (o: u32) -> bool {
    n := x86_opcode_name(o);
    for p: string.["SHL", "SHR", "SAR", "ROL", "ROR", "RCL", "RCR"] if begins_with(n, p) return true;
    return false;
}

mri_has_one_non_dbg_use_ :: (r: Mreg) -> bool { return mri_has_one_non_dbg_use(r); }

// X86InstrInfo::foldImmediateImpl(UseMI, DefMI, Reg, ImmVal, MRI, MakeChange = true)
tii_fold_immediate_impl :: (use_mi: Mi, def_mi: Mi, reg: Mreg, imm: s64) -> bool {
    modified := false;
    if (mreg_is_physical(reg) && x86_rc_contains(X86.GR64RegClassID, reg)) ||
       (mreg_is_virtual(reg) && x86_rc_has_sub_class_eq(X86.GR64RegClassID, mri_reg_class(reg))) {
        if imm < -2147483648 || imm > 2147483647 return false;
    }
    uk := mi_find_register_use_operand_idx(use_mi, reg);
    if mi_op(use_mi, uk).sub_reg return false;
    if fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize) {
        if mreg_is_virtual(reg) && !mri_has_one_non_dbg_use(reg) return false;
    }
    opc := mi_opc(use_mi);
    new_opc: u32 = 0;
    if opc == X86.COPY {
        to := mi_op(use_mi, 0).reg;
        in_class :: (to: Mreg, rc: u32) -> bool {
            if mreg_is_virtual(to) return x86_rc_has_sub_class_eq(rc, mri_reg_class(to));
            return mreg_is_physical(to) && x86_rc_contains(rc, to);
        }
        gr32 := in_class(to, X86.GR32RegClassID);
        gr64 := in_class(to, X86.GR64RegClassID);
        gr8 := in_class(to, X86.GR8RegClassID);
        if imm == 0 && !gr32 return false;
        if gr64 {
            new_opc = cast(u32) (ifx imm >= 0 && imm <= 0xFFFF_FFFF then X86.MOV32ri64 else X86.MOV64ri);
        } else if gr32 {
            new_opc = X86.MOV32ri;
            if imm == 0 {
                if mbb_compute_register_liveness(mfn.instrs[use_mi].parent, X86.EFLAGS, use_mi) != .DEAD return false;
                mfn.instrs[use_mi].opcode = X86.MOV32r0;
                mi_remove_operand(use_mi, mi_find_register_use_operand_idx(use_mi, reg));
                mi_add_reg(use_mi, X86.EFLAGS, MO_DEF | MO_IMPLICIT | MO_DEAD);
                modified = true;
            }
        } else if gr8 new_opc = X86.MOV8ri;
        else return false;
    } else new_opc = tii_convert_alu_rr_2_ri(opc);
    if !new_opc return false;
    if (new_opc == X86.SUB64ri32 || new_opc == X86.SUB32ri || new_opc == X86.SBB64ri32 || new_opc == X86.SBB32ri) &&
       mi_find_register_use_operand_idx(use_mi, reg) != 2 return false;
    if (new_opc == X86.CMP64ri32 || new_opc == X86.CMP32ri) && mi_find_register_use_operand_idx(use_mi, reg) != 1 return false;
    if opc != X86.COPY && tii_is_shift_rotate_cl(opc) {
        reg_idx := mi_find_register_use_operand_idx(use_mi, reg);
        if reg_idx < 2 return false;
        if imm < -128 || imm > 127 return false;
        mfn.instrs[use_mi].opcode = new_opc;
        mi_remove_operand(use_mi, reg_idx);
        mi_add_imm(use_mi, imm);
        return true;
    }
    if !modified {
        if imm == 0 && tii_can_convert_2_copy(new_opc) && mi_register_def_is_dead(use_mi, X86.EFLAGS) {
            mfn.instrs[use_mi].opcode = X86.COPY;
            mi_remove_operand(use_mi, mi_find_register_use_operand_idx(use_mi, reg));
            mi_remove_operand(use_mi, mi_find_register_def_operand_idx(use_mi, X86.EFLAGS));
            mi_untie_reg_operand(use_mi, 0);
            mfn.instrs[use_mi].flags &= ~(MIF_NO_SWRAP | MIF_NO_UWRAP);
        } else {
            op1: s64 = 1; op2 := MS_COMMUTE_ANY_OPERAND_INDEX;
            imm_op: s64 = 2;
            if !(mi_op(use_mi, 0).flags & MO_DEF) { op1 = 0; imm_op = 1; }
            if opc == X86.COPY imm_op = 1;
            if ms_find_commuted_op_indices(use_mi, *op1, *op2) && mi_op(use_mi, op1).reg == reg
                ms_commute_instruction(use_mi);
            if mi_op(use_mi, imm_op).reg != reg ra_fatal("foldImmediate: register operand not where expected");
            mfn.instrs[use_mi].opcode = new_opc;
            mo_change_to_immediate(mi_op_id(use_mi, imm_op), imm);
        }
    }
    if mreg_is_virtual(reg) && mri_use_nodbg_empty(reg) mi_erase(def_mi);
    return true;
}

tii_fold_immediate :: (use_mi: Mi, def_mi: Mi, reg: Mreg) -> bool {
    imm: s64;
    if !tii_get_const_val_defined_in_reg(def_mi, reg, *imm) return false;
    return tii_fold_immediate_impl(use_mi, def_mi, reg, imm);
}

// MachineOperand::ChangeToImmediate (leaves the use list, drops register flags and the tie)
mo_change_to_immediate :: (o: Mo, imm: s64) {
    op := *mfn.operands[o];
    if op.kind == .REGISTER {
        if op.tied_to {
            // untie both ends
            par := op.parent;
            other := cast(s64) op.tied_to - 1;
            mi_op(par, other).tied_to = 0;
            op = *mfn.operands[o];
            op.tied_to = 0;
        }
        if op.parent != MI_NONE && mfn.instrs[op.parent].parent != MI_NONE mri_remove_from_use_list(o);
    }
    op = *mfn.operands[o];
    op.kind = .IMMEDIATE;
    op.imm = imm;
    op.reg = 0; op.sub_reg = 0; op.flags = 0;
    op.reg_prev = MI_NONE; op.reg_next = MI_NONE;
}

// MachineInstr::untieRegOperand
mi_untie_reg_operand :: (i: Mi, k: s64) {
    op := mi_op(i, k);
    if op.kind != .REGISTER || !op.tied_to return;
    other := cast(s64) op.tied_to - 1;
    mi_op(i, other).tied_to = 0;
    mi_op(i, k).tied_to = 0;
}

// X86InstrInfo::isCoalescableExtInstr
tii_is_coalescable_ext_instr :: (i: Mi, src: *Mreg, dst: *Mreg, sub_idx: *u32) -> bool {
    o := mi_opc(i);
    idx: u32 = 0;
    if o == {
        case X86.MOVSX16rr8; #through; case X86.MOVZX16rr8; #through; case X86.MOVSX32rr8; #through;
        case X86.MOVZX32rr8; #through; case X86.MOVSX64rr8; idx = X86.sub_8bit;
        case X86.MOVSX32rr16; #through; case X86.MOVZX32rr16; #through; case X86.MOVSX64rr16; idx = X86.sub_16bit;
        case X86.MOVSX64rr32; idx = X86.sub_32bit;
        case; return false;
    }
    if mi_op(i, 0).sub_reg || mi_op(i, 1).sub_reg return false;
    src.* = mi_op(i, 1).reg;
    dst.* = mi_op(i, 0).reg;
    sub_idx.* = idx;
    return true;
}
