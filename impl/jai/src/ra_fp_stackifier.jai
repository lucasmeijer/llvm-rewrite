// X86 FP Stackifier: port of llvm/lib/Target/X86/X86FloatingPoint.cpp (FPS). Rewrites the FP0-FP6 pseudo registers
// of x87 instructions (LD_Fp80m, ADD_Fp80, ...) into stack operations on ST(i) (LD_F80m, ADD_FrST0, FXCH, ...).
// Runs after register allocation, before PEI.
// Cross-block liveness (after greedy at -O2) uses EdgeBundles (ra_greedy_split.jai) and LiveBundles
// (bundleCFGRecomputeKillFlags, setupBlockStack, finishBlockStack, shuffleStackTop).
// Inline asm with x87 operands is not supported.

RA_FP_TYPE_SHIFT :: 22;   // X86II::FPTypeShift = ImmShift (18) + 4
RA_FP_TYPE_MASK :: cast(u64) 7 << RA_FP_TYPE_SHIFT;
RA_NOT_FP :: 0; RA_ZERO_ARG_FP :: 1; RA_ONE_ARG_FP :: 2; RA_ONE_ARG_FP_RW :: 3; RA_TWO_ARG_FP :: 4;
RA_COMPARE_FP :: 5; RA_COND_MOV_FP :: 6; RA_SPECIAL_FP :: 7;
RA_SCRATCH_FP_REG :: 7;
RA_NUM_FP_REGS :: 8;

Ra_Fps :: struct {
    mbb: Mbb;
    stack: [8] u32;
    stack_top: u32;
    reg_map: [8] u32;
}

ra_fps_get_fp_reg :: (mo: Mo) -> u32 {
    r := ra_mo_reg(mo);
    assert(r >= X86.FP0 && r <= X86.FP6, "Expected FP register!");
    return r - X86.FP0;
}
ra_fps_get_slot :: (s: *Ra_Fps, r: u32) -> u32 { return s.reg_map[r]; }
ra_fps_is_live :: (s: *Ra_Fps, r: u32) -> bool {
    slot := s.reg_map[r];
    return slot < s.stack_top && s.stack[slot] == r;
}
ra_fps_get_stack_entry :: (s: *Ra_Fps, sti: u32) -> u32 {
    if sti >= s.stack_top ra_fatal("Access past stack top!");
    return s.stack[s.stack_top - 1 - sti];
}
ra_fps_get_st_reg :: (s: *Ra_Fps, r: u32) -> u32 { return s.stack_top - 1 - s.reg_map[r] + X86.ST0; }
ra_fps_push_reg :: (s: *Ra_Fps, r: u32) {
    if s.stack_top >= 8 ra_fatal("Stack overflow!");
    s.stack[s.stack_top] = r;
    s.reg_map[r] = s.stack_top;
    s.stack_top += 1;
}
ra_fps_pop_reg :: (s: *Ra_Fps) {
    if s.stack_top == 0 ra_fatal("Cannot pop empty stack!");
    s.stack_top -= 1;
    s.reg_map[s.stack[s.stack_top]] = 0xFFFF_FFFF;
}
ra_fps_is_at_top :: (s: *Ra_Fps, r: u32) -> bool { return s.reg_map[r] == s.stack_top - 1; }

ra_fps_build :: (s: *Ra_Fps, before: Mi, opc: u32) -> Mi {
    i := ra_build_mi(s.mbb, before, opc);
    return i;
}

ra_fps_move_to_top :: (s: *Ra_Fps, r: u32, before: Mi) {
    if ra_fps_is_at_top(s, r) return;
    st := ra_fps_get_st_reg(s, r);
    on_top := ra_fps_get_stack_entry(s, 0);
    s.reg_map[r], s.reg_map[on_top] = s.reg_map[on_top], s.reg_map[r];
    if s.reg_map[on_top] >= s.stack_top ra_fatal("Access past stack top!");
    a := s.reg_map[on_top];
    s.stack[a], s.stack[s.stack_top - 1] = s.stack[s.stack_top - 1], s.stack[a];
    x := ra_fps_build(s, before, X86.XCH_F);
    ra_add_reg(x, st, 0);
    ra_add_implicit_defs_uses(x);
}

ra_fps_duplicate_to_top :: (s: *Ra_Fps, r: u32, as_reg: u32, before: Mi) {
    st := ra_fps_get_st_reg(s, r);
    ra_fps_push_reg(s, as_reg);
    x := ra_fps_build(s, before, X86.LD_Frr);
    ra_add_reg(x, st, 0);
    ra_add_implicit_defs_uses(x);
}

RA_FP_OPCODE_TABLE :: #run ra_fp_pairs(.[
    "ABS_Fp32","ABS_F", "ABS_Fp64","ABS_F", "ABS_Fp80","ABS_F",
    "ADD_Fp32m","ADD_F32m", "ADD_Fp64m","ADD_F64m", "ADD_Fp64m32","ADD_F32m", "ADD_Fp80m32","ADD_F32m",
    "ADD_Fp80m64","ADD_F64m", "ADD_FpI16m32","ADD_FI16m", "ADD_FpI16m64","ADD_FI16m", "ADD_FpI16m80","ADD_FI16m",
    "ADD_FpI32m32","ADD_FI32m", "ADD_FpI32m64","ADD_FI32m", "ADD_FpI32m80","ADD_FI32m",
    "CHS_Fp32","CHS_F", "CHS_Fp64","CHS_F", "CHS_Fp80","CHS_F",
    "CMOVBE_Fp32","CMOVBE_F", "CMOVBE_Fp64","CMOVBE_F", "CMOVBE_Fp80","CMOVBE_F",
    "CMOVB_Fp32","CMOVB_F", "CMOVB_Fp64","CMOVB_F", "CMOVB_Fp80","CMOVB_F",
    "CMOVE_Fp32","CMOVE_F", "CMOVE_Fp64","CMOVE_F", "CMOVE_Fp80","CMOVE_F",
    "CMOVNBE_Fp32","CMOVNBE_F", "CMOVNBE_Fp64","CMOVNBE_F", "CMOVNBE_Fp80","CMOVNBE_F",
    "CMOVNB_Fp32","CMOVNB_F", "CMOVNB_Fp64","CMOVNB_F", "CMOVNB_Fp80","CMOVNB_F",
    "CMOVNE_Fp32","CMOVNE_F", "CMOVNE_Fp64","CMOVNE_F", "CMOVNE_Fp80","CMOVNE_F",
    "CMOVNP_Fp32","CMOVNP_F", "CMOVNP_Fp64","CMOVNP_F", "CMOVNP_Fp80","CMOVNP_F",
    "CMOVP_Fp32","CMOVP_F", "CMOVP_Fp64","CMOVP_F", "CMOVP_Fp80","CMOVP_F",
    "COM_FpIr32","COM_FIr", "COM_FpIr64","COM_FIr", "COM_FpIr80","COM_FIr",
    "COM_Fpr32","COM_FST0r", "COM_Fpr64","COM_FST0r", "COM_Fpr80","COM_FST0r",
    "DIVR_Fp32m","DIVR_F32m", "DIVR_Fp64m","DIVR_F64m", "DIVR_Fp64m32","DIVR_F32m", "DIVR_Fp80m32","DIVR_F32m",
    "DIVR_Fp80m64","DIVR_F64m", "DIVR_FpI16m32","DIVR_FI16m", "DIVR_FpI16m64","DIVR_FI16m", "DIVR_FpI16m80","DIVR_FI16m",
    "DIVR_FpI32m32","DIVR_FI32m", "DIVR_FpI32m64","DIVR_FI32m", "DIVR_FpI32m80","DIVR_FI32m",
    "DIV_Fp32m","DIV_F32m", "DIV_Fp64m","DIV_F64m", "DIV_Fp64m32","DIV_F32m", "DIV_Fp80m32","DIV_F32m",
    "DIV_Fp80m64","DIV_F64m", "DIV_FpI16m32","DIV_FI16m", "DIV_FpI16m64","DIV_FI16m", "DIV_FpI16m80","DIV_FI16m",
    "DIV_FpI32m32","DIV_FI32m", "DIV_FpI32m64","DIV_FI32m", "DIV_FpI32m80","DIV_FI32m",
    "ILD_Fp16m32","ILD_F16m", "ILD_Fp16m64","ILD_F16m", "ILD_Fp16m80","ILD_F16m",
    "ILD_Fp32m32","ILD_F32m", "ILD_Fp32m64","ILD_F32m", "ILD_Fp32m80","ILD_F32m",
    "ILD_Fp64m32","ILD_F64m", "ILD_Fp64m64","ILD_F64m", "ILD_Fp64m80","ILD_F64m",
    "ISTT_Fp16m32","ISTT_FP16m", "ISTT_Fp16m64","ISTT_FP16m", "ISTT_Fp16m80","ISTT_FP16m",
    "ISTT_Fp32m32","ISTT_FP32m", "ISTT_Fp32m64","ISTT_FP32m", "ISTT_Fp32m80","ISTT_FP32m",
    "ISTT_Fp64m32","ISTT_FP64m", "ISTT_Fp64m64","ISTT_FP64m", "ISTT_Fp64m80","ISTT_FP64m",
    "IST_Fp16m32","IST_F16m", "IST_Fp16m64","IST_F16m", "IST_Fp16m80","IST_F16m",
    "IST_Fp32m32","IST_F32m", "IST_Fp32m64","IST_F32m", "IST_Fp32m80","IST_F32m",
    "IST_Fp64m32","IST_FP64m", "IST_Fp64m64","IST_FP64m", "IST_Fp64m80","IST_FP64m",
    "LD_Fp032","LD_F0", "LD_Fp064","LD_F0", "LD_Fp080","LD_F0",
    "LD_Fp132","LD_F1", "LD_Fp164","LD_F1", "LD_Fp180","LD_F1",
    "LD_Fp32m","LD_F32m", "LD_Fp32m64","LD_F32m", "LD_Fp32m80","LD_F32m",
    "LD_Fp64m","LD_F64m", "LD_Fp64m80","LD_F64m", "LD_Fp80m","LD_F80m",
    "MUL_Fp32m","MUL_F32m", "MUL_Fp64m","MUL_F64m", "MUL_Fp64m32","MUL_F32m", "MUL_Fp80m32","MUL_F32m",
    "MUL_Fp80m64","MUL_F64m", "MUL_FpI16m32","MUL_FI16m", "MUL_FpI16m64","MUL_FI16m", "MUL_FpI16m80","MUL_FI16m",
    "MUL_FpI32m32","MUL_FI32m", "MUL_FpI32m64","MUL_FI32m", "MUL_FpI32m80","MUL_FI32m",
    "SQRT_Fp32","SQRT_F", "SQRT_Fp64","SQRT_F", "SQRT_Fp80","SQRT_F",
    "ST_Fp32m","ST_F32m", "ST_Fp64m","ST_F64m", "ST_Fp64m32","ST_F32m", "ST_Fp80m32","ST_F32m",
    "ST_Fp80m64","ST_F64m", "ST_FpP80m","ST_FP80m",
    "SUBR_Fp32m","SUBR_F32m", "SUBR_Fp64m","SUBR_F64m", "SUBR_Fp64m32","SUBR_F32m", "SUBR_Fp80m32","SUBR_F32m",
    "SUBR_Fp80m64","SUBR_F64m", "SUBR_FpI16m32","SUBR_FI16m", "SUBR_FpI16m64","SUBR_FI16m", "SUBR_FpI16m80","SUBR_FI16m",
    "SUBR_FpI32m32","SUBR_FI32m", "SUBR_FpI32m64","SUBR_FI32m", "SUBR_FpI32m80","SUBR_FI32m",
    "SUB_Fp32m","SUB_F32m", "SUB_Fp64m","SUB_F64m", "SUB_Fp64m32","SUB_F32m", "SUB_Fp80m32","SUB_F32m",
    "SUB_Fp80m64","SUB_F64m", "SUB_FpI16m32","SUB_FI16m", "SUB_FpI16m64","SUB_FI16m", "SUB_FpI16m80","SUB_FI16m",
    "SUB_FpI32m32","SUB_FI32m", "SUB_FpI32m64","SUB_FI32m", "SUB_FpI32m80","SUB_FI32m",
    "TST_Fp32","TST_F", "TST_Fp64","TST_F", "TST_Fp80","TST_F",
    "UCOM_FpIr32","UCOM_FIr", "UCOM_FpIr64","UCOM_FIr", "UCOM_FpIr80","UCOM_FIr",
    "UCOM_Fpr32","UCOM_Fr", "UCOM_Fpr64","UCOM_Fr", "UCOM_Fpr80","UCOM_Fr",
    "XAM_Fp32","XAM_F", "XAM_Fp64","XAM_F", "XAM_Fp80","XAM_F",
]);

RA_FP_POP_TABLE :: #run ra_fp_pairs(.[
    "ADD_FrST0","ADD_FPrST0", "COMP_FST0r","FCOMPP", "COM_FIr","COM_FIPr", "COM_FST0r","COMP_FST0r",
    "DIVR_FrST0","DIVR_FPrST0", "DIV_FrST0","DIV_FPrST0", "IST_F16m","IST_FP16m", "IST_F32m","IST_FP32m",
    "MUL_FrST0","MUL_FPrST0", "ST_F32m","ST_FP32m", "ST_F64m","ST_FP64m", "ST_Frr","ST_FPrr",
    "SUBR_FrST0","SUBR_FPrST0", "SUB_FrST0","SUB_FPrST0", "UCOM_FIr","UCOM_FIPr", "UCOM_FPr","UCOM_FPPr",
    "UCOM_Fr","UCOM_FPr",
]);

RA_FP_FORWARD_ST0 :: #run ra_fp_pairs(.[
    "ADD_Fp32","ADD_FST0r", "ADD_Fp64","ADD_FST0r", "ADD_Fp80","ADD_FST0r", "DIV_Fp32","DIV_FST0r",
    "DIV_Fp64","DIV_FST0r", "DIV_Fp80","DIV_FST0r", "MUL_Fp32","MUL_FST0r", "MUL_Fp64","MUL_FST0r",
    "MUL_Fp80","MUL_FST0r", "SUB_Fp32","SUB_FST0r", "SUB_Fp64","SUB_FST0r", "SUB_Fp80","SUB_FST0r",
]);
RA_FP_REVERSE_ST0 :: #run ra_fp_pairs(.[
    "ADD_Fp32","ADD_FST0r", "ADD_Fp64","ADD_FST0r", "ADD_Fp80","ADD_FST0r", "DIV_Fp32","DIVR_FST0r",
    "DIV_Fp64","DIVR_FST0r", "DIV_Fp80","DIVR_FST0r", "MUL_Fp32","MUL_FST0r", "MUL_Fp64","MUL_FST0r",
    "MUL_Fp80","MUL_FST0r", "SUB_Fp32","SUBR_FST0r", "SUB_Fp64","SUBR_FST0r", "SUB_Fp80","SUBR_FST0r",
]);
RA_FP_FORWARD_STI :: #run ra_fp_pairs(.[
    "ADD_Fp32","ADD_FrST0", "ADD_Fp64","ADD_FrST0", "ADD_Fp80","ADD_FrST0", "DIV_Fp32","DIVR_FrST0",
    "DIV_Fp64","DIVR_FrST0", "DIV_Fp80","DIVR_FrST0", "MUL_Fp32","MUL_FrST0", "MUL_Fp64","MUL_FrST0",
    "MUL_Fp80","MUL_FrST0", "SUB_Fp32","SUBR_FrST0", "SUB_Fp64","SUBR_FrST0", "SUB_Fp80","SUBR_FrST0",
]);
RA_FP_REVERSE_STI :: #run ra_fp_pairs(.[
    "ADD_Fp32","ADD_FrST0", "ADD_Fp64","ADD_FrST0", "ADD_Fp80","ADD_FrST0", "DIV_Fp32","DIV_FrST0",
    "DIV_Fp64","DIV_FrST0", "DIV_Fp80","DIV_FrST0", "MUL_Fp32","MUL_FrST0", "MUL_Fp64","MUL_FrST0",
    "MUL_Fp80","MUL_FrST0", "SUB_Fp32","SUB_FrST0", "SUB_Fp64","SUB_FrST0", "SUB_Fp80","SUB_FrST0",
]);

// opcode-name pairs -> [from0, to0, from1, to1, ...] (resolved at compile time)
ra_fp_pairs :: (names: [] string) -> [] u32 {
    out: [..] u32;
    for names {
        found := false;
        for n, idx: X86_INSTR_NAMES if n == it { array_add(*out, cast(u32) idx); found = true; break; }
        assert(found, "unknown opcode %", it);
    }
    return out;
}
ra_fp_lookup :: (table: [] u32, opc: u32) -> s64 {
    i := 0;
    while i < table.count { if table[i] == opc return table[i + 1]; i += 2; }
    return -1;
}
ra_fp_concrete_opcode :: (opc: u32) -> u32 {
    r := ra_fp_lookup(RA_FP_OPCODE_TABLE, opc);
    if r < 0 ra_fatal(tprint("FP Stack instruction not in OpcodeTable! (%)", x86_opcode_name(opc)));
    return cast(u32) r;
}

ra_mi_kills_register :: (i: Mi, reg: u32) -> bool {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_is_kill(o) && ra_mo_reg(o) == reg return true;
    }
    return false;
}

ra_fps_does_instruction_set_fpsw :: (i: Mi) -> bool {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == X86.FPSW return !ra_mo_is_dead(o);
    }
    return false;
}

ra_is_x87_instruction :: (i: Mi) -> bool {
    opc := ra_mi_opcode(i);
    if mcid_has(opc, MCID.Call) || opc == X86.INLINEASM || opc == X86.INLINEASM_BR return false;
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if !ra_mo_is_reg(o) continue;
        r := ra_mo_reg(o);
        if r == X86.FPCW || r == X86.FPSW || (r >= X86.ST0 && r <= X86.ST7) return true;
    }
    return false;
}

// popStackAfter; returns the instruction the caller's iterator now points at
ra_fps_pop_stack_after :: (s: *Ra_Fps, i_in: Mi) -> Mi {
    i := i_in;
    ra_fps_pop_reg(s);
    opc := ra_fp_lookup(RA_FP_POP_TABLE, ra_mi_opcode(i));
    if opc != -1 {
        ra_mi_set_opcode(i, cast(u32) opc);
        if opc == X86.FCOMPP || opc == X86.UCOM_FPPr ra_mi_remove_operand(i, 0);
        return i;
    }
    if ra_fps_does_instruction_set_fpsw(i) {
        n := ra_mi_next(i);
        while n != MI_NONE && !ra_is_x87_instruction(n) n = ra_mi_next(n);
        if n != MI_NONE && ra_mi_reads_register(n, X86.FPSW) i = n;
    }
    p := ra_fps_build(s, ra_mi_next(i), X86.ST_FPrr);
    ra_add_reg(p, X86.ST0, 0);
    ra_add_implicit_defs_uses(p);
    return p;
}

ra_fps_free_stack_slot_after :: (s: *Ra_Fps, i: Mi, fp: u32) -> Mi {
    if ra_fps_get_stack_entry(s, 0) == fp return ra_fps_pop_stack_after(s, i);
    return ra_fps_free_stack_slot_before(s, ra_mi_next(i), fp);
}

ra_fps_free_stack_slot_before :: (s: *Ra_Fps, before: Mi, fp: u32) -> Mi {
    st := ra_fps_get_st_reg(s, fp);
    old_slot := s.reg_map[fp];
    top_reg := s.stack[s.stack_top - 1];
    s.stack[old_slot] = top_reg;
    s.reg_map[top_reg] = old_slot;
    s.reg_map[fp] = 0xFFFF_FFFF;
    s.stack_top -= 1;
    s.stack[s.stack_top] = 0xFFFF_FFFF;
    p := ra_fps_build(s, before, X86.ST_FPrr);
    ra_add_reg(p, st, 0);
    ra_add_implicit_defs_uses(p);
    return p;
}

ra_ctz :: (x: u32) -> u32 { n: u32 = 0; while !((x >> n) & 1) n += 1; return n; }

// adjustLiveRegs; `before` = MI_NONE is the end of the block
ra_fps_adjust_live_regs :: (s: *Ra_Fps, mask: u32, before: Mi) {
    defs := mask;
    kills: u32 = 0;
    for k: 0..cast(s64) s.stack_top - 1 {
        r := s.stack[k];
        if !(defs & (cast(u32) 1 << r)) kills |= cast(u32) 1 << r;
        else defs &= ~(cast(u32) 1 << r);
    }
    while kills && defs {
        kr := ra_ctz(kills); dr := ra_ctz(defs);
        a := s.reg_map[kr]; b := s.reg_map[dr];
        s.stack[a], s.stack[b] = s.stack[b], s.stack[a];
        s.reg_map[kr], s.reg_map[dr] = s.reg_map[dr], s.reg_map[kr];
        kills &= ~(cast(u32) 1 << kr); defs &= ~(cast(u32) 1 << dr);
    }
    first := ra_mbb_first(s.mbb);
    if kills && before != first {
        i2 := ifx before == MI_NONE then ra_mbb_last(s.mbb) else ra_mi_prev(before);
        while s.stack_top {
            kr := ra_fps_get_stack_entry(s, 0);
            if !(kills & (cast(u32) 1 << kr)) break;
            i2 = ra_fps_pop_stack_after(s, i2);
            kills &= ~(cast(u32) 1 << kr);
        }
    }
    while kills {
        kr := ra_ctz(kills);
        ra_fps_free_stack_slot_before(s, before, kr);
        kills &= ~(cast(u32) 1 << kr);
    }
    while defs {
        dr := ra_ctz(defs);
        l := ra_fps_build(s, before, X86.LD_F0);
        ra_add_implicit_defs_uses(l);
        ra_fps_push_reg(s, dr);
        defs &= ~(cast(u32) 1 << dr);
    }
}

ra_fps_handle_call :: (s: *Ra_Fps, i: Mi) {
    st_returns: u32 = 0;
    clobbers_fp_stack := false;
    k: u32 = 0;
    while k < ra_nops(i) {
        o := ra_op(i, k);
        if ra_mo_is_regmask(o) && ra_regmask_clobbers(o, X86.FP0) clobbers_fp_stack = true;
        if !ra_mo_is_reg(o) || ra_mo_reg(o) < X86.FP0 || ra_mo_reg(o) > X86.FP6 { k += 1; continue; }
        if ra_mo_is_def(o) st_returns |= cast(u32) 1 << ra_fps_get_fp_reg(o);
        ra_mi_remove_operand(i, k);
    }
    if !clobbers_fp_stack return;
    n: u32 = 0;
    while (st_returns >> n) & 1 n += 1;
    while s.stack_top > 0 ra_fps_pop_reg(s);
    for j: 0..cast(s64) n - 1 ra_fps_push_reg(s, n - cast(u32) j - 1);
}

ra_fps_handle_return :: (s: *Ra_Fps, i: Mi) {
    first: u32 = 0xFFFF_FFFF; second: u32 = 0xFFFF_FFFF;
    live_mask: u32 = 0;
    k: u32 = 0;
    while k < ra_nops(i) {
        o := ra_op(i, k);
        if !ra_mo_is_reg(o) || ra_mo_reg(o) < X86.FP0 || ra_mo_reg(o) > X86.FP6 { k += 1; continue; }
        r := ra_fps_get_fp_reg(o);
        if first == 0xFFFF_FFFF first = r; else second = r;
        live_mask |= cast(u32) 1 << r;
        ra_mi_remove_operand(i, k);
    }
    ra_fps_adjust_live_regs(s, live_mask, i);
    if !live_mask return;
    if second == 0xFFFF_FFFF { s.stack_top = 0; return; }
    if s.stack_top == 1 {
        ra_fps_duplicate_to_top(s, first, RA_SCRATCH_FP_REG, i);
        first = RA_SCRATCH_FP_REG;
    }
    if ra_fps_get_stack_entry(s, 0) == second ra_fps_move_to_top(s, first, i);
    s.stack_top = 0;
}

ra_fps_handle_zero_arg :: (s: *Ra_Fps, i: Mi) {
    dest := ra_fps_get_fp_reg(ra_op(i, 0));
    ra_mi_remove_operand(i, 0);
    ra_mi_set_opcode(i, ra_fp_concrete_opcode(ra_mi_opcode(i)));
    ra_add_reg(i, X86.ST0, MO_DEF | MO_IMPLICIT);
    ra_fps_push_reg(s, dest);
}

ra_fps_handle_one_arg :: (s: *Ra_Fps, i_in: Mi) -> Mi {
    i := i_in;
    opc := ra_mi_opcode(i);
    num_ops := cast(u32) mcid_operands(opc).count;
    r := ra_fps_get_fp_reg(ra_op(i, num_ops - 1));
    kills := ra_mi_kills_register(i, X86.FP0 + r);
    if !kills && (opc == X86.IST_Fp64m32 || opc == X86.ISTT_Fp16m32 || opc == X86.ISTT_Fp32m32 ||
                  opc == X86.ISTT_Fp64m32 || opc == X86.IST_Fp64m64 || opc == X86.ISTT_Fp16m64 ||
                  opc == X86.ISTT_Fp32m64 || opc == X86.ISTT_Fp64m64 || opc == X86.IST_Fp64m80 ||
                  opc == X86.ISTT_Fp16m80 || opc == X86.ISTT_Fp32m80 || opc == X86.ISTT_Fp64m80 ||
                  opc == X86.ST_FpP80m)
        ra_fps_duplicate_to_top(s, r, RA_SCRATCH_FP_REG, i);
    else
        ra_fps_move_to_top(s, r, i);
    ra_mi_remove_operand(i, num_ops - 1);
    ra_mi_set_opcode(i, ra_fp_concrete_opcode(opc));
    ra_add_reg(i, X86.ST0, MO_IMPLICIT);
    nopc := ra_mi_opcode(i);
    if nopc == X86.IST_FP64m || nopc == X86.ISTT_FP16m || nopc == X86.ISTT_FP32m || nopc == X86.ISTT_FP64m || nopc == X86.ST_FP80m {
        if s.stack_top == 0 ra_fatal("Stack empty??");
        s.stack_top -= 1;
    } else if kills {
        i = ra_fps_pop_stack_after(s, i);
    }
    return i;
}

ra_fps_handle_one_arg_rw :: (s: *Ra_Fps, i: Mi) {
    r := ra_fps_get_fp_reg(ra_op(i, 1));
    kills := ra_mi_kills_register(i, X86.FP0 + r);
    if kills {
        ra_fps_move_to_top(s, r, i);
        if s.stack_top == 0 ra_fatal("Stack cannot be empty!");
        s.stack_top -= 1;
        ra_fps_push_reg(s, ra_fps_get_fp_reg(ra_op(i, 0)));
    } else {
        ra_fps_duplicate_to_top(s, r, ra_fps_get_fp_reg(ra_op(i, 0)), i);
    }
    ra_mi_remove_operand(i, 1);
    ra_mi_remove_operand(i, 0);
    ra_mi_set_opcode(i, ra_fp_concrete_opcode(ra_mi_opcode(i)));
}

ra_fps_handle_two_arg :: (s: *Ra_Fps, i: Mi) -> Mi {
    opc := ra_mi_opcode(i);
    dest := ra_fps_get_fp_reg(ra_op(i, 0));
    op0 := ra_fps_get_fp_reg(ra_op(i, 1));
    op1 := ra_fps_get_fp_reg(ra_op(i, 2));
    kills0 := ra_mi_kills_register(i, X86.FP0 + op0);
    kills1 := ra_mi_kills_register(i, X86.FP0 + op1);
    tos := ra_fps_get_stack_entry(s, 0);
    if op0 != tos && op1 != tos {
        if kills0 { ra_fps_move_to_top(s, op0, i); tos = op0; }
        else if kills1 { ra_fps_move_to_top(s, op1, i); tos = op1; }
        else { ra_fps_duplicate_to_top(s, op0, dest, i); op0 = dest; tos = dest; kills0 = true; }
    } else if !kills0 && !kills1 {
        ra_fps_duplicate_to_top(s, op0, dest, i); op0 = dest; tos = dest; kills0 = true;
    }
    is_forward := tos == op0;
    update_st0 := (tos == op0 && !kills1) || (tos == op1 && !kills0);
    table: [] u32;
    if update_st0 table = ifx is_forward then RA_FP_FORWARD_ST0 else RA_FP_REVERSE_ST0;
    else table = ifx is_forward then RA_FP_FORWARD_STI else RA_FP_REVERSE_STI;
    nopc := ra_fp_lookup(table, opc);
    if nopc < 0 ra_fatal("Unknown TwoArgFP pseudo instruction!");
    not_tos := ifx tos == op0 then op1 else op0;
    nxt := ra_mi_next(i);
    may_raise := !ra_mi_has_flag(i, MIF_NO_FP_EXCEPT) && mcid_has(opc, MCID.MayRaiseFPException);
    ra_mi_remove_from_parent(i);
    n := ra_fps_build(s, nxt, cast(u32) nopc);
    ra_add_reg(n, ra_fps_get_st_reg(s, not_tos), 0);
    ra_add_implicit_defs_uses(n);
    if !may_raise ra_mi_set_flag(n, MIF_NO_FP_EXCEPT);
    cur := n;
    if kills0 && kills1 && op0 != op1 cur = ra_fps_pop_stack_after(s, cur);
    updated := s.reg_map[ifx update_st0 then tos else not_tos];
    s.stack[updated] = dest;
    s.reg_map[dest] = updated;
    ra_mi_delete(i);
    return cur;
}

ra_fps_handle_compare :: (s: *Ra_Fps, i_in: Mi) -> Mi {
    i := i_in;
    op0 := ra_fps_get_fp_reg(ra_op(i, 0));
    op1 := ra_fps_get_fp_reg(ra_op(i, 1));
    kills0 := ra_mi_kills_register(i, X86.FP0 + op0);
    kills1 := ra_mi_kills_register(i, X86.FP0 + op1);
    ra_fps_move_to_top(s, op0, i);
    ra_mo_set_reg(ra_op(i, 0), ra_fps_get_st_reg(s, op1));
    ra_mi_remove_operand(i, 1);
    ra_mi_set_opcode(i, ra_fp_concrete_opcode(ra_mi_opcode(i)));
    if kills0 i = ra_fps_free_stack_slot_after(s, i, op0);
    if kills1 && op0 != op1 i = ra_fps_free_stack_slot_after(s, i, op1);
    return i;
}

ra_fps_handle_cond_mov :: (s: *Ra_Fps, i_in: Mi) -> Mi {
    i := i_in;
    op0 := ra_fps_get_fp_reg(ra_op(i, 0));
    op1 := ra_fps_get_fp_reg(ra_op(i, 2));
    kills1 := ra_mi_kills_register(i, X86.FP0 + op1);
    ra_fps_move_to_top(s, op0, i);
    ra_mi_remove_operand(i, 0);
    ra_mi_remove_operand(i, 1);
    ra_mo_set_reg(ra_op(i, 0), ra_fps_get_st_reg(s, op1));
    ra_mi_set_opcode(i, ra_fp_concrete_opcode(ra_mi_opcode(i)));
    if op0 != op1 && kills1 i = ra_fps_free_stack_slot_after(s, i, op1);
    return i;
}

// handleSpecialFP; returns the instruction the iteration continues after
ra_fps_handle_special :: (s: *Ra_Fps, i: Mi) -> Mi {
    opc := ra_mi_opcode(i);
    if mcid_has(opc, MCID.Call) { ra_fps_handle_call(s, i); return i; }
    if mcid_has(opc, MCID.Return) { ra_fps_handle_return(s, i); return i; }
    if opc == {
        case X86.COPY;
            mo1 := ra_op(i, 1); mo0 := ra_op(i, 0);
            kills := ra_mi_kills_register(i, ra_mo_reg(mo1));
            dst := ra_fps_get_fp_reg(mo0);
            src := ra_fps_get_fp_reg(mo1);
            if kills {
                slot := s.reg_map[src];
                s.stack[slot] = dst;
                s.reg_map[dst] = slot;
            } else {
                ra_fps_duplicate_to_top(s, src, dst, i);
            }
        case X86.IMPLICIT_DEF;
            r := ra_mo_reg(ra_op(i, 0)) - X86.FP0;
            l := ra_fps_build(s, i, X86.LD_F0);
            ra_add_implicit_defs_uses(l);
            ra_fps_push_reg(s, r);
        case;
            ra_fatal(tprint("unsupported: SpecialFP instruction % in the FP stackifier", x86_opcode_name(opc)));
    }
    // erase the pseudo; continue from the previous instruction (or a KILL placeholder at the block start)
    prev := ra_mi_prev(i);
    ra_mi_erase(i);
    if prev == MI_NONE {
        k := ra_fps_build(s, ra_mbb_first(s.mbb), X86.KILL);
        return k;
    }
    return prev;
}

// setKillFlags: LiveRegUnits over FP0-FP7 only (FP registers share no units with anything else)
ra_fps_set_kill_flags :: (b: Mbb) {
    live: [8] bool;
    for s: ra_mbb_succs(b) for r: ra_mbb_live_ins(s) if r >= X86.FP0 && r <= X86.FP7 live[r - X86.FP0] = true;
    i := ra_mbb_last(b);
    while i != MI_NONE {
        defer i = ra_mi_prev(i);
        if ra_mi_is_debug_instr(i) continue;
        defs: [8] bool;
        uses: [..] Mo; uses.allocator = temp;
        if ra_nops(i) for k: 0..ra_nops(i)-1 {
            o := ra_op(i, k);
            if !ra_mo_is_reg(o) continue;
            r := ra_mo_reg(o) - X86.FP0;
            if ra_mo_reg(o) < X86.FP0 || r >= 8 continue;
            if ra_mo_is_def(o) {
                defs[r] = true;
                if !live[r] ra_mo_set_dead(o, true);
            } else array_add(*uses, o);
        }
        for o: uses {
            r := ra_fps_get_fp_reg(o);
            if defs[r] || !live[r] ra_mo_set_kill(o, true);
        }
        // stepBackward: regmask clobbers and defs become available, then uses become live
        if ra_nops(i) for k: 0..ra_nops(i)-1 {
            o := ra_op(i, k);
            if ra_mo_is_regmask(o) { for r: 0..7 if ra_regmask_clobbers(o, X86.FP0 + cast(u32) r) live[r] = false; continue; }
            if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
            r := ra_mo_reg(o);
            if r >= X86.FP0 && r <= X86.FP7 live[r - X86.FP0] = false;
        }
        if ra_nops(i) for k: 0..ra_nops(i)-1 {
            o := ra_op(i, k);
            if !ra_mo_is_reg(o) || ra_mo_is_def(o) || !ra_mo_reads_reg(o) continue;
            r := ra_mo_reg(o);
            if r >= X86.FP0 && r <= X86.FP7 live[r - X86.FP0] = true;
        }
    }
}

Ra_Fps_Live_Bundle :: struct { mask: u32; fix_count: u32; fix_stack: [8] u8; }
ra_fps_bundles: [..] Ra_Fps_Live_Bundle;

ra_fps_calc_live_in_mask :: (b: Mbb, remove_fps: bool) -> u32 {
    mask: u32 = 0;
    li := *mfn.blocks[b].live_ins;
    w := 0;
    for li.* {
        if it.reg >= X86.FP0 && it.reg <= X86.FP6 {
            mask |= cast(u32) 1 << (it.reg - X86.FP0);
            if remove_fps continue;
        }
        li.*[w] = it; w += 1;
    }
    if remove_fps li.count = w;
    return mask;
}

// setupBlockStack
ra_fps_setup_block_stack :: (s: *Ra_Fps) {
    s.stack_top = 0;
    bundle := *ra_fps_bundles[eb_get_bundle(mfn.blocks[s.mbb].number, false)];
    if !bundle.mask return;
    i := bundle.fix_count;
    while i > 0 { ra_fps_push_reg(s, bundle.fix_stack[i - 1]); i -= 1; }
    mask := ra_fps_calc_live_in_mask(s.mbb, true);
    ra_fps_adjust_live_regs(s, mask, ra_mbb_first(s.mbb));
}

// finishBlockStack
ra_fps_finish_block_stack :: (s: *Ra_Fps) {
    if !ra_mbb_succ_count(s.mbb) return;
    bundle := *ra_fps_bundles[eb_get_bundle(mfn.blocks[s.mbb].number, true)];
    term := ra_mbb_first_terminator(s.mbb);
    ra_fps_adjust_live_regs(s, bundle.mask, term);
    if !bundle.mask return;
    if bundle.fix_count {   // isFixed (mask != 0 here)
        // shuffleStackTop
        fix_count := bundle.fix_count;
        while fix_count > 0 {
            fix_count -= 1;
            old_reg := ra_fps_get_stack_entry(s, fix_count);
            reg := cast(u32) bundle.fix_stack[fix_count];
            if reg == old_reg continue;
            ra_fps_move_to_top(s, reg, term);
            if fix_count > 0 ra_fps_move_to_top(s, old_reg, term);
        }
    } else {
        bundle.fix_count = s.stack_top;
        for i: 0..cast(s64) s.stack_top - 1 bundle.fix_stack[i] = cast(u8) ra_fps_get_stack_entry(s, cast(u32) i);
    }
}

ra_fps_process_block :: (s: *Ra_Fps, b: Mbb) {
    s.mbb = b;
    ra_fps_setup_block_stack(s);
    i := ra_mbb_first(b);
    while i != MI_NONE {
        opc := ra_mi_opcode(i);
        cls := cast(u32) ((x86_desc(opc).ts_flags & RA_FP_TYPE_MASK) >> RA_FP_TYPE_SHIFT);
        if opc == X86.INLINEASM || opc == X86.INLINEASM_BR {
            if ra_nops(i) for k: 0..ra_nops(i)-1 {
                o := ra_op(i, k);
                if ra_mo_is_reg(o) && ra_mo_reg(o) >= X86.FP0 && ra_mo_reg(o) <= X86.FP7 ra_fatal("unsupported: x87 operands in inline asm");
            }
            cls = RA_NOT_FP;
        }
        if opc == X86.COPY {
            d := ra_mo_reg(ra_op(i, 0)); sr := ra_mo_reg(ra_op(i, 1));
            if x86_rc_contains(X86.RFP80RegClassID, d) || x86_rc_contains(X86.RFP80RegClassID, sr) cls = RA_SPECIAL_FP;
        }
        if opc == X86.IMPLICIT_DEF && x86_rc_contains(X86.RFP80RegClassID, ra_mo_reg(ra_op(i, 0))) cls = RA_SPECIAL_FP;
        if mcid_has(opc, MCID.Call) cls = RA_SPECIAL_FP;
        if opc == X86.FAKE_USE ra_fatal("unsupported: FAKE_USE in the FP stackifier");
        if cls == RA_NOT_FP { i = ra_mi_next(i); continue; }
        dead_regs: [..] u32; dead_regs.allocator = temp;
        if ra_nops(i) for k: 0..ra_nops(i)-1 {
            o := ra_op(i, k);
            if ra_mo_is_reg(o) && ra_mo_is_dead(o) array_add(*dead_regs, ra_mo_reg(o));
        }
        cur := i;
        if cls == {
            case RA_ZERO_ARG_FP; ra_fps_handle_zero_arg(s, i);
            case RA_ONE_ARG_FP; cur = ra_fps_handle_one_arg(s, i);
            case RA_ONE_ARG_FP_RW; ra_fps_handle_one_arg_rw(s, i);
            case RA_TWO_ARG_FP; cur = ra_fps_handle_two_arg(s, i);
            case RA_COMPARE_FP; cur = ra_fps_handle_compare(s, i);
            case RA_COND_MOV_FP; cur = ra_fps_handle_cond_mov(s, i);
            case RA_SPECIAL_FP; cur = ra_fps_handle_special(s, i);
        }
        for r: dead_regs {
            if r >= X86.FP0 && r <= X86.FP6 && ra_fps_is_live(s, r - X86.FP0) cur = ra_fps_free_stack_slot_after(s, cur, r - X86.FP0);
        }
        i = ra_mi_next(cur);
    }
    ra_fps_finish_block_stack(s);
}

ra_fp_stackifier_run :: () {
    // shouldRun: any use or def of FP0-FP6
    used := false;
    for r: X86.FP0..X86.FP6 if mri_reg_list_head(cast(u32) r) != MI_NONE used = true;
    if !used return;
    // bundleCFGRecomputeKillFlags
    eb_init();
    ra_fps_bundles.count = 0;
    array_resize(*ra_fps_bundles, eb_num_bundles());
    for * ra_fps_bundles it.* = .{};
    b := ra_mf_first_block();
    while b != MBB_NONE {
        ra_fps_set_kill_flags(b);
        mask := ra_fps_calc_live_in_mask(b, false);
        if mask ra_fps_bundles[eb_get_bundle(mfn.blocks[b].number, false)].mask |= mask;
        b = ra_mbb_next(b);
    }
    // blocks in depth-first order from the entry, then any unreached ones
    s: Ra_Fps;
    for * s.reg_map it.* = 0xFFFF_FFFF;
    visited: [..] bool; visited.allocator = temp;
    array_resize(*visited, mfn.blocks.count);
    stack: [..] struct { b: Mbb; next: s64; }; stack.allocator = temp;
    entry := ra_mf_first_block();
    visited[entry] = true;
    ra_fps_process_block(*s, entry);
    array_add(*stack, .{entry, 0});
    while stack.count {
        top := *stack[stack.count - 1];
        succs := ra_mbb_succs(top.b);
        if top.next >= succs.count { stack.count -= 1; continue; }
        n := succs[top.next];
        top.next += 1;
        if visited[n] continue;
        visited[n] = true;
        ra_fps_process_block(*s, n);
        array_add(*stack, .{n, 0});
    }
    b = ra_mf_first_block();
    while b != MBB_NONE {
        if !visited[b] { visited[b] = true; ra_fps_process_block(*s, b); }
        b = ra_mbb_next(b);
    }
}
