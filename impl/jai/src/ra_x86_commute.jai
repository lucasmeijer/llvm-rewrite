// X86InstrInfo commuting and three-address conversion, as the two-address pass uses them: port of
// TargetInstrInfo::{commuteInstruction, commuteInstructionImpl, findCommutedOpIndices, fixCommutedOpIndices}
// (llvm/lib/CodeGen/TargetInstrInfo.cpp) and X86InstrInfo::{findCommutedOpIndices, commuteInstructionImpl,
// hasCommutePreference, convertToThreeAddress, classifyLEAReg, convertToThreeAddressWithLEA}
// (llvm/lib/Target/X86/X86InstrInfo.cpp). Subtarget: x86-64, SSE2 (no SSE4.1 / AVX / AVX-512 / APX): the VEX/EVEX,
// FMA3, VPTERNLOG, masked and _ND/_NF cases are absent; 3DNow! PFSUB is not ported (never selected).

TII_COMMUTE_ANY_OPERAND_INDEX :: -1;

tii_fix_commuted_op_indices :: (r1: *s64, r2: *s64, c1: s64, c2: s64) -> bool {
    ANY :: TII_COMMUTE_ANY_OPERAND_INDEX;
    if r1.* == ANY && r2.* == ANY { r1.* = c1; r2.* = c2; }
    else if r1.* == ANY {
        if r2.* == c1 r1.* = c2;
        else if r2.* == c2 r1.* = c1;
        else return false;
    } else if r2.* == ANY {
        if r1.* == c1 r2.* = c2;
        else if r1.* == c2 r2.* = c1;
        else return false;
    } else return (r1.* == c1 && r2.* == c2) || (r1.* == c2 && r2.* == c1);
    return true;
}

// TargetInstrInfo::findCommutedOpIndices
tii_generic_find_commuted_op_indices :: (m: Mi, r1: *s64, r2: *s64) -> bool {
    opc := mi(m).opcode;
    if !mcid_is_commutable(opc) return false;
    c1 := cast(s64) mcid_num_defs(opc);
    if !tii_fix_commuted_op_indices(r1, r2, c1, c1 + 1) return false;
    if !ra_mo_is_reg(ra_op(m, cast(u32) r1.*)) || !ra_mo_is_reg(ra_op(m, cast(u32) r2.*)) return false;
    return true;
}

// X86InstrInfo::findCommutedOpIndices
tii_find_commuted_op_indices :: (m: Mi, r1: *s64, r2: *s64) -> bool {
    opc := mi(m).opcode;
    if !mcid_is_commutable(opc) return false;
    if opc == {
        case X86.CMPSDrri; #through;
        case X86.CMPSSrri; #through;
        case X86.CMPPDrri; #through;
        case X86.CMPPSrri;
            imm := ra_mo_imm(ra_op(m, 3)) & 7;
            if !(imm == 0 || imm == 3 || imm == 4 || imm == 7) return false;
            return tii_fix_commuted_op_indices(r1, r2, 1, 2);
        case X86.MOVSSrr;
            return false;   // needs SSE4.1 (BLENDPS)
        case X86.SHUFPDrri;
            if ra_mo_imm(ra_op(m, 3)) == 0x02 return tii_generic_find_commuted_op_indices(m, r1, r2);
            return false;
        case X86.MOVHLPSrr; #through;
        case X86.UNPCKHPDrr;
            return tii_generic_find_commuted_op_indices(m, r1, r2);   // hasSSE2
    }
    return tii_generic_find_commuted_op_indices(m, r1, r2);
}

mi_is_commutable :: inline (m: Mi) -> bool { return mcid_is_commutable(mi(m).opcode); }

// TargetInstrInfo::commuteInstructionImpl (NewMI = false)
tii_generic_commute_instruction_impl :: (m: Mi, idx1: u32, idx2: u32) -> bool {
    opc := mi(m).opcode;
    has_def := mcid_num_defs(opc) != 0;
    if has_def && !ra_mo_is_reg(ra_op(m, 0)) return false;
    o1 := ra_op(m, idx1); o2 := ra_op(m, idx2);
    reg0: Mreg = ifx has_def then ra_mo_reg(ra_op(m, 0)) else 0;
    reg1 := ra_mo_reg(o1); reg2 := ra_mo_reg(o2);
    sub0: u32 = ifx has_def then ra_mo_subreg(ra_op(m, 0)) else 0;
    sub1 := ra_mo_subreg(o1); sub2 := ra_mo_subreg(o2);
    k1 := ra_mo_is_kill(o1); k2 := ra_mo_is_kill(o2);
    u1 := ra_mo_is_undef(o1); u2 := ra_mo_is_undef(o2);
    i1 := ra_mo_flag(o1, MO_INTERNAL_READ); i2 := ra_mo_flag(o2, MO_INTERNAL_READ);
    rn1 := ifx ra_is_physical(reg1) then ra_mo_flag(o1, MO_RENAMABLE) else false;
    rn2 := ifx ra_is_physical(reg2) then ra_mo_flag(o2, MO_RENAMABLE) else false;
    update_imp: [..] u32; update_imp.allocator = temp;
    if has_def {
        nexp := mcid_num_operands(opc);
        if mcid_is_variadic(opc) nexp = ra_nops(m);   // getNumExplicitOperands
        k := nexp;
        while k < ra_nops(m) {
            o := ra_op(m, k);
            if ra_mo_is_reg(o) && ra_mo_is_def(o) {
                r := ra_mo_reg(o);
                if (ra_is_virtual(r) && r == reg0) || (ra_is_physical(r) && ra_is_physical(reg0) && x86_is_sub_register_eq(r, reg0))
                    array_add(*update_imp, k);
            }
            k += 1;
        }
    }
    if has_def && reg0 == reg1 && mcid_tied_to(opc, idx1) == 0 {
        k2 = false; reg0 = reg2; sub0 = sub2;
    } else if has_def && reg0 == reg2 && mcid_tied_to(opc, idx2) == 0 {
        k1 = false; reg0 = reg1; sub0 = sub1;
    }
    if has_def {
        ra_mo_set_reg(ra_op(m, 0), reg0);
        ra_mo_set_subreg(ra_op(m, 0), sub0);
        for k: update_imp ra_mo_set_reg(ra_op(m, k), reg0);
    }
    o1 = ra_op(m, idx1); o2 = ra_op(m, idx2);
    ra_mo_set_reg(o2, reg1);
    ra_mo_set_reg(o1, reg2);
    ra_mo_set_subreg(o2, sub1);
    ra_mo_set_subreg(o1, sub2);
    ra_mo_set_kill(o2, k1);
    ra_mo_set_kill(o1, k2);
    ra_mo_set_undef(o2, u1);
    ra_mo_set_undef(o1, u2);
    ra_mo_set_flag(o2, MO_INTERNAL_READ, i1);
    ra_mo_set_flag(o1, MO_INTERNAL_READ, i2);
    if ra_is_physical(reg1) ra_mo_set_flag(o2, MO_RENAMABLE, rn1);
    if ra_is_physical(reg2) ra_mo_set_flag(o1, MO_RENAMABLE, rn2);
    return true;
}

// X86InstrInfo::commuteInstructionImpl (NewMI = false)
tii_commute_instruction_impl :: (m: Mi, idx1: u32, idx2: u32) -> bool {
    opc := mi(m).opcode;
    if opc == {
        case X86.SHRD16rri8; #through; case X86.SHLD16rri8; #through;
        case X86.SHRD32rri8; #through; case X86.SHLD32rri8; #through;
        case X86.SHRD64rri8; #through; case X86.SHLD64rri8;
            nopc: u32; size: s64;
            if opc == {
                case X86.SHRD16rri8; nopc = X86.SHLD16rri8; size = 16;
                case X86.SHLD16rri8; nopc = X86.SHRD16rri8; size = 16;
                case X86.SHRD32rri8; nopc = X86.SHLD32rri8; size = 32;
                case X86.SHLD32rri8; nopc = X86.SHRD32rri8; size = 32;
                case X86.SHRD64rri8; nopc = X86.SHLD64rri8; size = 64;
                case X86.SHLD64rri8; nopc = X86.SHRD64rri8; size = 64;
            }
            imm := ra_mo_imm(ra_op(m, 3));
            ra_mi_set_opcode(m, nopc);
            mfn.operands[ra_op(m, 3)].imm = size - imm;
        case X86.MOVSDrr;
            // without SSE4.1: MOVSD -> SHUFPD $2
            ra_mi_set_opcode(m, X86.SHUFPDrri);
            ra_add_imm(m, 0x02);
        case X86.SHUFPDrri;
            ra_mi_set_opcode(m, X86.MOVSDrr);
            ra_mi_remove_operand(m, 3);
        case X86.PCLMULQDQrri;
            imm := ra_mo_imm(ra_op(m, 3));
            src1_hi := imm & 0x01; src2_hi := imm & 0x10;
            mfn.operands[ra_op(m, 3)].imm = (src1_hi << 4) | (src2_hi >> 4);
        case X86.MOVHLPSrr; ra_mi_set_opcode(m, X86.UNPCKHPDrr);
        case X86.UNPCKHPDrr; ra_mi_set_opcode(m, X86.MOVHLPSrr);
        case X86.CMOV16rr; #through; case X86.CMOV32rr; #through; case X86.CMOV64rr;
            op_no := mcid_num_operands(opc) - 1;
            cc := ra_mo_imm(ra_op(m, op_no));
            mfn.operands[ra_op(m, op_no)].imm = cc ^ 1;   // X86::GetOppositeBranchCondition (pairs differ in bit 0)
    }
    return tii_generic_commute_instruction_impl(m, idx1, idx2);
}

// TargetInstrInfo::commuteInstruction(MI, NewMI=false, OpIdx1, OpIdx2)
tii_commute_instruction :: (m: Mi, idx1_in: s64 = TII_COMMUTE_ANY_OPERAND_INDEX, idx2_in: s64 = TII_COMMUTE_ANY_OPERAND_INDEX) -> bool {
    idx1 := idx1_in; idx2 := idx2_in;
    if (idx1 == TII_COMMUTE_ANY_OPERAND_INDEX || idx2 == TII_COMMUTE_ANY_OPERAND_INDEX) && !tii_find_commuted_op_indices(m, *idx1, *idx2)
        return false;
    return tii_commute_instruction_impl(m, cast(u32) idx1, cast(u32) idx2);
}

tii_is_convertible_lea :: (m: Mi) -> bool {
    opc := mi(m).opcode;
    if opc != X86.LEA32r && opc != X86.LEA64r && opc != X86.LEA64_32r return false;
    scale := ra_op(m, 1 + X86_ADDR.ScaleAmt);
    disp := ra_op(m, 1 + X86_ADDR.Disp);
    seg := ra_op(m, 1 + X86_ADDR.SegmentReg);
    if ra_mo_reg(seg) != 0 || mfn.operands[disp].kind != .IMMEDIATE || ra_mo_imm(disp) != 0 || ra_mo_imm(scale) > 1 return false;
    return true;
}

// X86InstrInfo::hasCommutePreference
tii_has_commute_preference :: (m: Mi) -> bool, commute: bool {
    opc := mi(m).opcode;
    if opc != X86.ADD32rr && opc != X86.ADD64rr return false, false;
    r1 := ra_mo_reg(ra_op(m, 1)); r2 := ra_mo_reg(ra_op(m, 2));
    d := ra_vreg_unique_def(r1);
    if d != MI_NONE && tii_is_convertible_lea(d) && ra_mi_parent(d) == ra_mi_parent(m) return true, true;
    d = ra_vreg_unique_def(r2);
    if d != MI_NONE && tii_is_convertible_lea(d) && ra_mi_parent(d) == ra_mi_parent(m) return true, false;
    return false, false;
}

// ---------------------------------------------------------------- convertToThreeAddress (LiveVariables mode)
tii_has_live_cond_code_def :: (m: Mi) -> bool {
    for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == X86.EFLAGS && !ra_mo_is_dead(o) return true;
    }
    return false;
}

tii_truncated_shift_count :: (m: Mi, idx: u32) -> s64 {
    mask: s64 = ifx (mcid_ts_flags(mi(m).opcode) & X86II.REX_W) != 0 then 63 else 31;
    return ra_mo_imm(ra_op(m, idx)) & mask;
}

// MachineInstr::killsRegister(Reg, TRI=nullptr)
mi_kills_reg_exact :: (m: Mi, reg: Mreg) -> bool {
    for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_is_kill(o) && ra_mo_reg(o) == reg return true;
    }
    return false;
}

// classifyLEAReg; returns ok, new_src, new_sub, is_kill, implicit_op (MI_NONE = none; an operand to copy)
tii_classify_lea_reg :: (m: Mi, src: Mo, opc: u32, allow_sp: bool) -> ok: bool, new_src: Mreg, new_sub: u32, is_kill: bool, implicit_reg: Mreg {
    rc: u32;
    if allow_sp rc = cast(u32) ifx opc != X86.LEA32r then X86.GR64RegClassID else X86.GR32RegClassID;
    else rc = cast(u32) ifx opc != X86.LEA32r then X86.GR64_NOSPRegClassID else X86.GR32_NOSPRegClassID;
    src_reg := ra_mo_reg(src);
    sub := ra_mo_subreg(src);
    is_kill := mi_kills_reg_exact(m, src_reg);
    if opc != X86.LEA64_32r {
        if ra_is_virtual(src_reg) && !tii_constrain_reg_class(src_reg, rc) return false, 0, 0, false, 0;
        return true, src_reg, sub, is_kill, 0;
    }
    if ra_is_physical(src_reg) {
        return true, x86_get_matching_super_reg_64(src_reg), 0, is_kill, src_reg;
    }
    new_src := mri_create_vreg(rc);
    c := ra_build_mi(ra_mi_parent(m), m, X86.COPY);
    ra_add_reg(c, new_src, MO_DEF | MO_UNDEF, X86.sub_32bit);
    ra_add_reg(c, src_reg, ifx is_kill then MO_KILL else 0, sub);
    if lv.valid lv_replace_kill_instruction(src_reg, m, c);
    return true, new_src, 0, true, 0;
}

// getX86SubSuperRegister(Reg, 64)
x86_get_matching_super_reg_64 :: (r: Mreg) -> Mreg {
    if x86_rc_contains(X86.GR64RegClassID, r) return r;
    for s: x86_reg_superregs(r) if x86_rc_contains(X86.GR64RegClassID, s) return s;
    return 0;
}

// MRI::constrainRegClass returning false when there is no common subclass
tii_constrain_reg_class :: (r: Mreg, rc: u32) -> bool {
    cur := mri_reg_class(r);
    if cur == rc return true;
    common := x86_rc_common_sub_class(cur, rc);
    if common < 0 return false;
    if cast(u32) common != cur mri_set_reg_class(r, cast(u32) common);
    return true;
}

// convertToThreeAddressWithLEA (8/16-bit operations through a 64-bit LEA); returns the new last instruction
tii_convert_to_three_address_with_lea :: (mi_opc: u32, m: Mi, is_8bit: bool) -> Mi {
    b := ra_mi_parent(m);
    opcode := cast(u32) X86.LEA64_32r;
    in_reg := mri_create_vreg(X86.GR64_NOSPRegClassID);
    out_reg := mri_create_vreg(X86.GR32RegClassID);
    in_reg2: Mreg = 0;
    dest := ra_mo_reg(ra_op(m, 0));
    src := ra_mo_reg(ra_op(m, 1));
    src_sub := ra_mo_subreg(ra_op(m, 1));
    is_dead := ra_mo_is_dead(ra_op(m, 0));
    is_kill := ra_mo_is_kill(ra_op(m, 1));
    sub := cast(u32) ifx is_8bit then X86.sub_8bit else X86.sub_16bit;
    imp_def := ra_build_mi(b, m, X86.IMPLICIT_DEF);
    ra_add_reg(imp_def, in_reg, MO_DEF);
    ins := ra_build_mi(b, m, X86.COPY);
    ra_add_reg(ins, in_reg, MO_DEF, sub);
    ra_add_reg(ins, src, ifx is_kill then MO_KILL else 0, src_sub);
    ins2 := MI_NONE;
    lea := ra_build_mi(b, m, opcode);
    ra_add_reg(lea, out_reg, MO_DEF);
    src2: Mreg = 0;
    if mi_opc == {
        case X86.SHL8ri; #through; case X86.SHL16ri;
            sh := ra_mo_imm(ra_op(m, 2));
            ra_add_reg(lea, 0, 0); ra_add_imm(lea, 1 << sh); ra_add_reg(lea, in_reg, MO_KILL); ra_add_imm(lea, 0); ra_add_reg(lea, 0, 0);
        case X86.INC8r; #through; case X86.INC16r;
            ra_add_reg(lea, in_reg, MO_KILL); ra_add_imm(lea, 1); ra_add_reg(lea, 0, 0); ra_add_imm(lea, 1); ra_add_reg(lea, 0, 0);
        case X86.DEC8r; #through; case X86.DEC16r;
            ra_add_reg(lea, in_reg, MO_KILL); ra_add_imm(lea, 1); ra_add_reg(lea, 0, 0); ra_add_imm(lea, -1); ra_add_reg(lea, 0, 0);
        case X86.ADD8ri; #through; case X86.ADD16ri; #through; case X86.ADD8ri_DB; #through; case X86.ADD16ri_DB;
            ra_add_reg(lea, in_reg, MO_KILL); ra_add_imm(lea, 1); ra_add_reg(lea, 0, 0); ra_add_imm(lea, ra_mo_imm(ra_op(m, 2))); ra_add_reg(lea, 0, 0);
        case X86.ADD8rr; #through; case X86.ADD16rr; #through; case X86.ADD8rr_DB; #through; case X86.ADD16rr_DB;
            src2 = ra_mo_reg(ra_op(m, 2));
            src2_sub := ra_mo_subreg(ra_op(m, 2));
            is_kill2 := ra_mo_is_kill(ra_op(m, 2));
            if src == src2 {
                ra_add_reg(lea, in_reg, MO_KILL); ra_add_imm(lea, 1); ra_add_reg(lea, in_reg, 0); ra_add_imm(lea, 0); ra_add_reg(lea, 0, 0);
            } else {
                in_reg2 = mri_create_vreg(X86.GR64_NOSPRegClassID);
                d2 := ra_build_mi(b, lea, X86.IMPLICIT_DEF);
                ra_add_reg(d2, in_reg2, MO_DEF);
                ins2 = ra_build_mi(b, lea, X86.COPY);
                ra_add_reg(ins2, in_reg2, MO_DEF, sub);
                ra_add_reg(ins2, src2, ifx is_kill2 then MO_KILL else 0, src2_sub);
                ra_add_reg(lea, in_reg, MO_KILL); ra_add_imm(lea, 1); ra_add_reg(lea, in_reg2, MO_KILL); ra_add_imm(lea, 0); ra_add_reg(lea, 0, 0);
            }
            if lv.valid && is_kill2 && ins2 != MI_NONE lv_replace_kill_instruction(src2, m, ins2);
        case; ra_fatal("convertToThreeAddressWithLEA: unexpected opcode");
    }
    ext := ra_build_mi(b, m, X86.COPY);
    ra_add_reg(ext, dest, MO_DEF | (ifx is_dead then MO_DEAD else 0));
    ra_add_reg(ext, out_reg, MO_KILL, sub);
    if lv.valid {
        array_add(*lv_get_var_info(in_reg).kills, lea);
        if in_reg2 array_add(*lv_get_var_info(in_reg2).kills, lea);
        array_add(*lv_get_var_info(out_reg).kills, ext);
        if is_kill lv_replace_kill_instruction(src, m, ins);
        if is_dead lv_replace_kill_instruction(dest, m, ext);
    }
    return ext;
}

// X86InstrInfo::convertToThreeAddress (LV mode, no LIS); returns the new instruction inserted before `m` (the caller
// erases `m`), MI_NONE when not converted
tii_convert_to_three_address :: (m: Mi) -> Mi {
    if tii_has_live_cond_code_def(m) return MI_NONE;
    dest := ra_op(m, 0);
    src := ra_op(m, 1);
    if ra_mo_is_undef(src) return MI_NONE;
    if ra_nops(m) > 2 && ra_mo_is_reg(ra_op(m, 2)) && ra_mo_is_undef(ra_op(m, 2)) return MI_NONE;
    b := ra_mi_parent(m);
    opc := mi(m).opcode;
    new_mi := MI_NONE;
    src_reg, src_reg2: Mreg;
    num_reg_operands: u32 = 2;
    // builds `opc dest, <operands...>` before m
    start :: (o: u32) -> Mi #expand {
        n := ra_build_mi(`b, `m, o);
        ra_add_copy_of_operand(n, ra_op(`m, 0));
        return n;
    }
    add_offset :: (n: Mi, off: s64) { ra_add_imm(n, 1); ra_add_reg(n, 0, 0); ra_add_imm(n, off); ra_add_reg(n, 0, 0); }
    if opc == {
        case X86.SHL64ri;
            sh := tii_truncated_shift_count(m, 2);
            if !(sh < 4 && sh > 0) return MI_NONE;
            if ra_is_virtual(ra_mo_reg(src)) && !tii_constrain_reg_class(ra_mo_reg(src), X86.GR64_NOSPRegClassID) return MI_NONE;
            new_mi = start(X86.LEA64r);
            ra_add_reg(new_mi, 0, 0); ra_add_imm(new_mi, 1 << sh); ra_add_copy_of_operand(new_mi, ra_op(m, 1)); ra_add_imm(new_mi, 0); ra_add_reg(new_mi, 0, 0);
        case X86.SHL32ri;
            sh := tii_truncated_shift_count(m, 2);
            if !(sh < 4 && sh > 0) return MI_NONE;
            lopc := cast(u32) X86.LEA64_32r;
            ok, nsrc, nsub, kill, imp := tii_classify_lea_reg(m, src, lopc, false);
            if !ok return MI_NONE;
            src_reg = nsrc;
            new_mi = start(lopc);
            ra_add_reg(new_mi, 0, 0); ra_add_imm(new_mi, 1 << sh); ra_add_reg(new_mi, nsrc, ifx kill then MO_KILL else 0, nsub); ra_add_imm(new_mi, 0); ra_add_reg(new_mi, 0, 0);
            if imp tii_add_implicit_copy(new_mi, m, imp);
            if lv.valid && nsrc != ra_mo_reg(ra_op(m, 1)) array_add(*lv_get_var_info(nsrc).kills, new_mi);
        case X86.SHL8ri; #through; case X86.SHL16ri;
            sh := tii_truncated_shift_count(m, 2);
            if !(sh < 4 && sh > 0) return MI_NONE;
            return tii_convert_to_three_address_with_lea(opc, m, opc == X86.SHL8ri);
        case X86.INC64r; #through; case X86.INC32r; #through; case X86.DEC64r; #through; case X86.DEC32r;
            lopc := cast(u32) ifx opc == X86.INC64r || opc == X86.DEC64r then X86.LEA64r else X86.LEA64_32r;
            ok, nsrc, nsub, kill, imp := tii_classify_lea_reg(m, src, lopc, false);
            if !ok return MI_NONE;
            src_reg = nsrc;
            new_mi = start(lopc);
            ra_add_reg(new_mi, nsrc, ifx kill then MO_KILL else 0);
            if imp tii_add_implicit_copy(new_mi, m, imp);
            add_offset(new_mi, ifx opc == X86.INC64r || opc == X86.INC32r then 1 else -1);
            if lv.valid && nsrc != ra_mo_reg(ra_op(m, 1)) array_add(*lv_get_var_info(nsrc).kills, new_mi);
        case X86.DEC8r; #through; case X86.INC8r;
            return tii_convert_to_three_address_with_lea(opc, m, true);
        case X86.DEC16r; #through; case X86.INC16r;
            return tii_convert_to_three_address_with_lea(opc, m, false);
        case X86.ADD64rr; #through; case X86.ADD32rr; #through; case X86.ADD64rr_DB; #through; case X86.ADD32rr_DB;
            lopc := cast(u32) ifx opc == X86.ADD64rr || opc == X86.ADD64rr_DB then X86.LEA64r else X86.LEA64_32r;
            src2 := ra_op(m, 2);
            ok2, nsrc2, nsub2, kill2, imp2 := tii_classify_lea_reg(m, src2, lopc, false);
            if !ok2 return MI_NONE;
            src2 = ra_op(m, 2); src = ra_op(m, 1);   // operand rows may have moved
            nsrc, nsub: u32; kill: bool; imp: Mreg;
            if ra_mo_reg(src) == ra_mo_reg(src2) {
                kill = kill2; nsrc = nsrc2; nsub = nsub2;
            } else {
                ok: bool;
                ok, nsrc, nsub, kill, imp = tii_classify_lea_reg(m, src, lopc, true);
                if !ok return MI_NONE;
            }
            src_reg = nsrc; src_reg2 = nsrc2;
            new_mi = start(lopc);
            if imp tii_add_implicit_copy(new_mi, m, imp);
            if imp2 tii_add_implicit_copy(new_mi, m, imp2);
            ra_add_reg(new_mi, nsrc, ifx kill then MO_KILL else 0, nsub); ra_add_imm(new_mi, 1);
            ra_add_reg(new_mi, nsrc2, ifx kill2 then MO_KILL else 0, nsub2); ra_add_imm(new_mi, 0); ra_add_reg(new_mi, 0, 0);
            if lv.valid {
                if nsrc2 != ra_mo_reg(ra_op(m, 2)) array_add(*lv_get_var_info(nsrc2).kills, new_mi);
                if nsrc != nsrc2 && nsrc != ra_mo_reg(ra_op(m, 1)) array_add(*lv_get_var_info(nsrc).kills, new_mi);
            }
            num_reg_operands = 3;
        case X86.ADD8rr; #through; case X86.ADD8rr_DB;
            return tii_convert_to_three_address_with_lea(opc, m, true);
        case X86.ADD16rr; #through; case X86.ADD16rr_DB;
            return tii_convert_to_three_address_with_lea(opc, m, false);
        case X86.ADD64ri32; #through; case X86.ADD64ri32_DB;
            new_mi = start(X86.LEA64r);
            ra_add_copy_of_operand(new_mi, ra_op(m, 1));
            ra_add_imm(new_mi, 1); ra_add_reg(new_mi, 0, 0); ra_add_copy_of_operand(new_mi, ra_op(m, 2)); ra_add_reg(new_mi, 0, 0);
        case X86.ADD32ri; #through; case X86.ADD32ri_DB;
            lopc := cast(u32) X86.LEA64_32r;
            ok, nsrc, nsub, kill, imp := tii_classify_lea_reg(m, src, lopc, true);
            if !ok return MI_NONE;
            src_reg = nsrc;
            new_mi = start(lopc);
            ra_add_reg(new_mi, nsrc, ifx kill then MO_KILL else 0, nsub);
            if imp tii_add_implicit_copy(new_mi, m, imp);
            ra_add_imm(new_mi, 1); ra_add_reg(new_mi, 0, 0); ra_add_copy_of_operand(new_mi, ra_op(m, 2)); ra_add_reg(new_mi, 0, 0);
            if lv.valid && nsrc != ra_mo_reg(ra_op(m, 1)) array_add(*lv_get_var_info(nsrc).kills, new_mi);
        case X86.ADD8ri; #through; case X86.ADD8ri_DB;
            return tii_convert_to_three_address_with_lea(opc, m, true);
        case X86.ADD16ri; #through; case X86.ADD16ri_DB;
            return tii_convert_to_three_address_with_lea(opc, m, false);
        case X86.SUB8ri; #through; case X86.SUB16ri;
            return MI_NONE;
        case X86.SUB32ri;
            if mfn.operands[ra_op(m, 2)].kind != .IMMEDIATE return MI_NONE;
            imm := ra_mo_imm(ra_op(m, 2));
            if -imm < -0x8000_0000 || -imm > 0x7FFF_FFFF return MI_NONE;
            lopc := cast(u32) X86.LEA64_32r;
            ok, nsrc, nsub, kill, imp := tii_classify_lea_reg(m, src, lopc, true);
            if !ok return MI_NONE;
            src_reg = nsrc;
            new_mi = start(lopc);
            ra_add_reg(new_mi, nsrc, ifx kill then MO_KILL else 0, nsub);
            if imp tii_add_implicit_copy(new_mi, m, imp);
            add_offset(new_mi, -imm);
            if lv.valid && nsrc != ra_mo_reg(ra_op(m, 1)) array_add(*lv_get_var_info(nsrc).kills, new_mi);
        case X86.SUB64ri32;
            if mfn.operands[ra_op(m, 2)].kind != .IMMEDIATE return MI_NONE;
            imm := ra_mo_imm(ra_op(m, 2));
            if -imm < -0x8000_0000 || -imm > 0x7FFF_FFFF return MI_NONE;
            new_mi = start(X86.LEA64r);
            ra_add_copy_of_operand(new_mi, ra_op(m, 1));
            add_offset(new_mi, -imm);
        case;
            return MI_NONE;   // the vector (AVX-512 masked) conversions: not ported
    }
    if new_mi == MI_NONE return MI_NONE;
    if lv.valid {
        for k: 0..num_reg_operands-1 {
            o := ra_op(m, k);
            if ra_mo_is_reg(o) && (ra_mo_is_dead(o) || ra_mo_is_kill(o)) && ra_is_virtual(ra_mo_reg(o))
                lv_replace_kill_instruction(ra_mo_reg(o), m, new_mi);
        }
    }
    return new_mi;
}

// ImplicitOp = Src with setImplicit(): an implicit use of the original physical register
tii_add_implicit_copy :: (n: Mi, m: Mi, reg: Mreg) {
    for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_reg(o) == reg {
            op := mfn.operands[o];
            op.flags |= MO_IMPLICIT;
            op.tied_to = 0;
            mi_add_operand(n, op);
            return;
        }
    }
}
