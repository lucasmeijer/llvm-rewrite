// ExpandIRInsts: port of llvm/lib/CodeGen/ExpandIRInsts.cpp (ExpandIRInstsPass::run, runImpl, addToWorklist,
// scalarize, expandPow2DivRem, addSignedBias, isConstantPowerOfTwo, expandFPToI, expandIToFP) and
// llvm/lib/Transforms/Utils/IntegerDivision.cpp (expandDivision, expandRemainder, generate{Signed,Unsigned}
// {Division,Remainder}Code). X86's TargetLowering: MaxDivRemBitWidthSupported = MaxLargeFPConvertBitWidthSupported =
// 128, FREM is a libcall (FRemExpander does nothing; not ported). All IRBuilders here use the ConstantFolder.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import gen_iids;
import datalayout;
import apint;
import constfold;
import cfold;
import poison;
import vt;
import sroa;
import autoupgrade;
import psi;
import ic;
import tti;
import tti_x86;
import pm;
import profdata;
import gen_attrs;

let EII_MAX_INT_BITS: i64 = 8388608;    // IntegerType::MAX_INT_BITS

// ---------------------------------------------------------------------------------------------
// IRBuilder<> pieces (ConstantFolder); the insertion point and debug location are sroa.goose's irb_* state

fn eb_bin(o: i64, a: i32, b: i32, name: const u8[:]) -> i32 { irb_binop(o, a, b, name, name.len > 0) }
fn eb_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let f = cf_fold_cmp_operands(p, a, b, -1);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_ICMP, ty_cmp_result(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, name, name.len > 0);
}
fn eb_fcmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let f = cf_fold_cmp_operands(p, a, b, -1);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_FCMP, ty_cmp_result(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, name, name.len > 0);
}
fn ty_cmp_result(t: i32) -> i32 { if ty_is_vector(t) { ty_vector(T_I1, ty_count(t), types[t].kind == TK_SVEC) } else { T_I1 } }
fn eb_cast(o: i64, v: i32, t: i32, name: const u8[:]) -> i32 { irb_cast(o, v, t, name, name.len > 0) }
fn eb_zext_or_trunc(v: i32, t: i32) -> i32 {
    let a = ty_bits(vals[v].ty);
    let b = ty_bits(t);
    if a < b { return eb_cast(OP_ZEXT, v, t, ""); }
    if a > b { return eb_cast(OP_TRUNC, v, t, ""); }
    return v;
}
// CreateIntCast(V, DestTy, isSigned)
fn eb_int_cast(v: i32, t: i32, signed: bool) -> i32 {
    let a = ty_bits(vals[v].ty);
    let b = ty_bits(t);
    if a == b { return v; }
    if a > b { return eb_cast(OP_TRUNC, v, t, ""); }
    return eb_cast(if signed { OP_SEXT } else { OP_ZEXT }, v, t, "");
}
fn eb_freeze(v: i32, name: const u8[:]) -> i32 {
    let f = create_inst(OP_FREEZE, vals[v].ty, [v]);
    return irb_insert(f, name, name.len > 0);
}
fn eb_select(c: i32, t: i32, f: i32, name: const u8[:]) -> i32 {
    if is_constant(c) && is_constant(t) && is_constant(f) {
        if vals[c].kind == VK_CINT { return if cint_is_zero(c) { f } else { t }; }
        fatal("ExpandIRInsts: a constant-folded select of a non-integer condition is not ported");
    }
    let s = create_inst(OP_SELECT, vals[t].ty, [c, t, f]);
    return irb_insert(s, name, name.len > 0);
}
// CreateSelectWithUnknownProfile(C, True, False, PassName): an unnamed select, then
// setExplicitlyUnknownBranchWeightsIfProfiled(*SI, PassName) (callers pass "sign" / "saturated" as the PassName)
fn eb_select_unknown_prof(c: i32, t: i32, f: i32, pass: const u8[:]) -> i32 {
    let s = eb_select(c, t, f, "");
    if is_inst(s) && iop(s) == OP_SELECT { eii_unknown_if_profiled_pass(s, pass); }
    return s;
}
fn eb_call(fv: i32, argsv: const i32[:], name: const u8[:]) -> i32 {
    let fty = globs[glob_of(fv)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(fv);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    return irb_insert(c, name, name.len > 0);
}
fn eb_br(d: i32) -> i32 { return irb_insert(create_inst(OP_BR, T_VOID, [d]), "", false); }
fn eb_condbr(c: i32, t: i32, f: i32) -> i32 { return irb_insert(create_inst(OP_CONDBR, T_VOID, [c, t, f]), "", false); }
fn eb_phi(t: i32, n: i64) -> i32 { return irb_phi(t, n, ""); }
fn eb_int(w: i64, v: i64) -> i32 { c_int(ty_int(w), v) }

// MDBuilder::createLikelyBranchWeights / createUnlikelyBranchWeights (applyProfMetadataIfEnabled with
// -profcheck-disable-metadata-fixes off)
fn eii_fixes() -> bool { !flag_bool("profcheck-disable-metadata-fixes", false) }
fn eii_set_likely(i: i32) {
    if !eii_fixes() || !is_inst(i) { return; }
    let w: u64[2] = [1048575, 1];
    inst_set_md(i, MDK_PROF, pd_create(w, false));
}
fn eii_set_unlikely(i: i32) {
    if !eii_fixes() || !is_inst(i) { return; }
    let w: u64[2] = [1, 1048575];
    inst_set_md(i, MDK_PROF, pd_create(w, false));
}
// setExplicitlyUnknownBranchWeightsIfProfiled(I, DEBUG_TYPE, F)
// (setExplicitlyUnknownBranchWeights: !prof !{!"unknown", !"expand-ir-insts"})
fn eii_unknown_if_profiled(i: i32) { eii_unknown_if_profiled_pass(i, "expand-ir-insts"); }
fn eii_unknown_if_profiled_pass(i: i32, pass: const u8[:]) {
    let ok, c = fn_entry_count(inst_func(i));
    if ok && c > 0 {
        inst_set_md(i, MDK_PROF, md_get(MK_TUPLE, -1, [md_string("unknown"), md_string(pass)], false));
    }
}

fn eii_not_undef_or_poison(v: i32) -> bool {
    let sdt = sq_no_dt; let sac = sq_no_ac;
    sq_no_dt = true; sq_no_ac = true;
    let r = is_guaranteed_not_to_be_undef_or_poison(v, -1, 0);
    sq_no_dt = sdt; sq_no_ac = sac;
    return r;
}

fn eii_erase_replaced(i: i32, v: i32) {
    rauw(i, v);
    drop_all_refs(i);
    inst_erase_from_parent(i);
}

// BasicBlock::Create(Ctx, Name, F, InsertBefore)
fn eii_new_block_before(fv: i32, name: const u8[:], before: i32) -> i32 {
    let p = block_prev(before);
    if p < 0 { fatal("internal: ExpandIRInsts: a new block before the entry block"); }
    return create_block_after(fv, p, name);
}

fn eii_append_block_name(bb: i32, suffix: const u8[:]) {
    var nm: u8[>..] = [];
    nm.append(val_name(bb));
    nm.append(suffix);
    set_name(bb, nm);
}

// ---------------------------------------------------------------------------------------------
// IntegerDivision.cpp

// generateSignedRemainderCode: (SRem, the new urem)
fn eii_gen_signed_rem(dividend0: i32, divisor0: i32) -> i32, i32 {
    let bw = ty_bits(vals[dividend0].ty);
    let shift = eb_int(bw, bw - 1);
    let dividend = eb_freeze(dividend0, "");
    let divisor = eb_freeze(divisor0, "");
    let dsign = eb_bin(OP_ASHR, dividend, shift, "");
    let vsign = eb_bin(OP_ASHR, divisor, shift, "");
    let dxor = eb_bin(OP_XOR, dividend, dsign, "");
    let vxor = eb_bin(OP_XOR, divisor, vsign, "");
    let udvd = eb_bin(OP_SUB, dxor, dsign, "");
    let udvs = eb_bin(OP_SUB, vxor, vsign, "");
    let urem = eb_bin(OP_UREM, udvd, udvs, "");
    let xored = eb_bin(OP_XOR, urem, dsign, "");
    let srem = eb_bin(OP_SUB, xored, dsign, "");
    if is_inst(urem) { irb_set_before(urem); }
    return srem, urem;
}

fn eii_gen_unsigned_rem(dividend0: i32, divisor0: i32) -> i32, i32 {
    let dividend = eb_freeze(dividend0, "");
    let divisor = eb_freeze(divisor0, "");
    let q = eb_bin(OP_UDIV, dividend, divisor, "");
    let p = eb_bin(OP_MUL, divisor, q, "");
    let r = eb_bin(OP_SUB, dividend, p, "");
    if is_inst(q) { irb_set_before(q); }
    return r, q;
}

fn eii_gen_signed_div(dividend0: i32, divisor0: i32) -> i32, i32 {
    let bw = ty_bits(vals[dividend0].ty);
    let shift = eb_int(bw, bw - 1);
    let dividend = eb_freeze(dividend0, "");
    let divisor = eb_freeze(divisor0, "");
    let tmp = eb_bin(OP_ASHR, dividend, shift, "");
    let tmp1 = eb_bin(OP_ASHR, divisor, shift, "");
    let tmp2 = eb_bin(OP_XOR, tmp, dividend, "");
    let udvnd = eb_bin(OP_SUB, tmp2, tmp, "");
    let tmp3 = eb_bin(OP_XOR, tmp1, divisor, "");
    let udvsr = eb_bin(OP_SUB, tmp3, tmp1, "");
    let qsgn = eb_bin(OP_XOR, tmp1, tmp, "");
    let qmag = eb_bin(OP_UDIV, udvnd, udvsr, "");
    let tmp4 = eb_bin(OP_XOR, qmag, qsgn, "");
    let q = eb_bin(OP_SUB, tmp4, qsgn, "");
    if is_inst(qmag) { irb_set_before(qmag); }
    return q, qmag;
}

// generateUnsignedDivisionCode (the builder's insertion point is in front of the division)
fn eii_gen_unsigned_div(dividend0: i32, divisor0: i32) -> i32 {
    let dt: i32 = vals[dividend0].ty;
    let bw = ty_bits(dt);
    let zero = c_int(dt, 0);
    let one = c_int(dt, 1);
    let negone = c_int(dt, -1);
    let msb = c_int(dt, bw - 1);
    let tru = c_true();
    let ibb = irb_bb;
    let fv = block_func(ibb);
    let ctlz = au_get_declaration(IID_ctlz, [dt]);
    let special = ibb;
    eii_append_block_name(special, "_udiv-special-cases");
    let end = split_block(special, irb_pos, "udiv-end");
    let loop_exit = eii_new_block_before(fv, "udiv-loop-exit", end);
    let do_while = eii_new_block_before(fv, "udiv-do-while", end);
    let preheader = eii_new_block_before(fv, "udiv-preheader", end);
    let bb1 = eii_new_block_before(fv, "udiv-bb1", end);
    inst_erase_from_parent(block_terminator(special));
    irb_set_end(special);
    let divisor = eb_freeze(divisor0, "");
    let dividend = eb_freeze(dividend0, "");
    let r0_1 = eb_icmp(32, divisor, zero, "");
    let r0_2 = eb_icmp(32, dividend, zero, "");
    let r0_3 = eb_bin(OP_OR, r0_1, r0_2, "");
    let t0 = eb_call(ctlz, [divisor, tru], "");
    let t1 = eb_call(ctlz, [dividend, tru], "");
    let sr = eb_bin(OP_SUB, t0, t1, "");
    let r0_4 = eb_icmp(34, sr, msb, "");
    let ret0 = eb_select(r0_3, c_all_ones(vals[r0_4].ty), r0_4, "");
    eii_set_unlikely(ret0);
    let ret_dividend = eb_icmp(32, sr, msb, "");
    let retval = eb_select(ret0, zero, dividend, "");
    if eii_fixes() && is_inst(retval) { eii_unknown_if_profiled_pass(retval, "integer-division"); }
    let early = eb_select(ret0, c_all_ones(vals[ret_dividend].ty), ret_dividend, "");
    if eii_fixes() && is_inst(early) { eii_unknown_if_profiled_pass(early, "integer-division"); }
    let br_sc = eb_condbr(early, end, bb1);
    eii_set_unlikely(br_sc);

    irb_set_end(bb1);
    let sr_1 = eb_bin(OP_ADD, sr, one, "");
    let tmp2 = eb_bin(OP_SUB, msb, sr, "");
    let q = eb_bin(OP_SHL, dividend, tmp2, "");
    let skip = eb_icmp(32, sr_1, zero, "");
    let br_bb1 = eb_condbr(skip, loop_exit, preheader);
    eii_set_unlikely(br_bb1);

    irb_set_end(preheader);
    let tmp3 = eb_bin(OP_LSHR, dividend, sr_1, "");
    let tmp4 = eb_bin(OP_ADD, divisor, negone, "");
    eb_br(do_while);

    irb_set_end(do_while);
    let carry_1 = eb_phi(dt, 2);
    let sr_3 = eb_phi(dt, 2);
    let r_1 = eb_phi(dt, 2);
    let q_2 = eb_phi(dt, 2);
    let tmp5 = eb_bin(OP_SHL, r_1, one, "");
    let tmp6 = eb_bin(OP_LSHR, q_2, msb, "");
    let tmp7 = eb_bin(OP_OR, tmp5, tmp6, "");
    let tmp8 = eb_bin(OP_SHL, q_2, one, "");
    let q_1 = eb_bin(OP_OR, carry_1, tmp8, "");
    let tmp9 = eb_bin(OP_SUB, tmp4, tmp7, "");
    let tmp10 = eb_bin(OP_ASHR, tmp9, msb, "");
    let carry = eb_bin(OP_AND, tmp10, one, "");
    let tmp11 = eb_bin(OP_AND, tmp10, divisor, "");
    let r = eb_bin(OP_SUB, tmp7, tmp11, "");
    let sr_2 = eb_bin(OP_ADD, sr_3, negone, "");
    let tmp12 = eb_icmp(32, sr_2, zero, "");
    let br_dw = eb_condbr(tmp12, loop_exit, do_while);
    eii_set_unlikely(br_dw);

    irb_set_end(loop_exit);
    let carry_2 = eb_phi(dt, 2);
    let q_3 = eb_phi(dt, 2);
    let tmp13 = eb_bin(OP_SHL, q_3, one, "");
    let q_4 = eb_bin(OP_OR, carry_2, tmp13, "");
    eb_br(end);

    irb_set_at(end, block_first(end), true);
    let q_5 = eb_phi(dt, 2);
    phi_add_incoming(carry_1, zero, preheader);
    phi_add_incoming(carry_1, carry, do_while);
    phi_add_incoming(sr_3, sr_1, preheader);
    phi_add_incoming(sr_3, sr_2, do_while);
    phi_add_incoming(r_1, tmp3, preheader);
    phi_add_incoming(r_1, r, do_while);
    phi_add_incoming(q_2, q, preheader);
    phi_add_incoming(q_2, q_1, do_while);
    phi_add_incoming(carry_2, zero, bb1);
    phi_add_incoming(carry_2, carry, do_while);
    phi_add_incoming(q_3, q, bb1);
    phi_add_incoming(q_3, q_1, do_while);
    phi_add_incoming(q_5, q_4, loop_exit);
    phi_add_incoming(q_5, retval, special);
    return q_5;
}

// expandDivision(Div)
fn eii_expand_division(div0: i32) {
    var div = div0;
    irb_set_prefix("");
    irb_set_before(div);
    if ty_is_vector(vals[div].ty) { fatal("ExpandIRInsts: division of vectors (assert)"); }
    if iop(div) == OP_SDIV {
        let quot, qmag = eii_gen_signed_div(op(div, 0), op(div, 1));
        let is_ip = irb_pos == div;
        eii_erase_replaced(div, quot);
        if is_ip { return; }
        div = irb_pos;
        if !is_inst(div) || !is_binary_op(iop(div)) { fatal("internal: ExpandIRInsts: the insertion point is not a binary operator"); }
    }
    let q = eii_gen_unsigned_div(op(div, 0), op(div, 1));
    eii_erase_replaced(div, q);
}

// expandRemainder(Rem)
fn eii_expand_remainder(rem0: i32) {
    var rem = rem0;
    irb_set_prefix("");
    irb_set_before(rem);
    if ty_is_vector(vals[rem].ty) { fatal("ExpandIRInsts: remainder of vectors (assert)"); }
    if iop(rem) == OP_SREM {
        let r, urem = eii_gen_signed_rem(op(rem, 0), op(rem, 1));
        let is_ip = irb_pos == rem;
        eii_erase_replaced(rem, r);
        if is_ip { return; }
        rem = irb_pos;
        if !is_inst(rem) || !is_binary_op(iop(rem)) { fatal("internal: ExpandIRInsts: the insertion point is not a binary operator"); }
    }
    let r, q = eii_gen_unsigned_rem(op(rem, 0), op(rem, 1));
    eii_erase_replaced(rem, r);
    let ip = irb_pos;
    if ip >= 0 && is_inst(ip) && is_binary_op(iop(ip)) {
        if iop(ip) != OP_UDIV { fatal("internal: ExpandIRInsts: non-udiv in expansion"); }
        eii_expand_division(ip);
    }
}

// ---------------------------------------------------------------------------------------------
// ExpandIRInsts.cpp

fn eii_is_constant_pow2(v: i32, signed: bool) -> bool {
    if vals[v].kind != VK_CINT || ty_is_vector(vals[v].ty) { return false; }
    var a = ci_ap(v);
    if signed && ap_is_neg(a) { a = ap_neg(a); }
    return ap_is_pow2(a);
}

fn eii_add_signed_bias(x: i32, bw: i64, sh: i64) -> i32 {
    let t = vals[x].ty;
    let sign = eb_bin(OP_ASHR, x, c_int(t, bw - 1), "sign");
    let bias = eb_bin(OP_LSHR, sign, c_int(t, bw - sh), "bias");
    return eb_bin(OP_ADD, x, bias, "adjusted");
}

// CreateAShr/CreateLShr(V, Amt, Name, isExact)
fn eb_shr_exact(o: i64, x: i32, amt: i32, name: const u8[:], exact: bool) -> i32 {
    let r = eb_bin(o, x, amt, name);
    if exact && is_inst(r) && r != x { insts[inst_of(r)].flags |= FL_EXACT; }
    return r;
}
// CreateNeg(V): sub 0, V
fn eb_neg(v: i32) -> i32 { eb_bin(OP_SUB, c_null(vals[v].ty), v, "") }

fn eii_expand_pow2_divrem(bo: i32) {
    let o = iop(bo);
    let is_div = o == OP_UDIV || o == OP_SDIV;
    let is_signed = o == OP_SDIV || o == OP_SREM;
    let is_exact = is_div && (op_flags(bo) & FL_EXACT) != 0;
    var x = op(bo, 0);
    let c = op(bo, 1);
    let ty: i32 = vals[bo].ty;
    let bw = ty_bits(ty);
    let dv = ci_ap(c);
    let neg = is_signed && ap_is_neg(dv);
    let sh = ap_countr_zero(dv);
    irb_set_prefix("");
    irb_set_before(bo);
    var result: i32 = -1;
    if sh == 0 {
        if is_div { result = if neg { eb_neg(x) } else { x }; }
        else { result = c_int(ty, 0); }
    } else if is_signed {
        if !is_exact && !eii_not_undef_or_poison(x) {
            var nm: u8[>..] = [];
            nm.append(val_name(x));
            nm.append(".fr");
            x = eb_freeze(x, nm);
        }
        let dividend = if is_exact { x } else { eii_add_signed_bias(x, bw, sh) };
        let quot = eb_shr_exact(OP_ASHR, dividend, c_int(ty, sh), if is_div && neg { "pre.neg" } else { "shifted" }, is_exact);
        if is_div {
            result = if neg { eb_neg(quot) } else { quot };
        } else {
            let tr = eb_bin(OP_SHL, quot, c_int(ty, sh), "truncated");
            result = eb_bin(OP_SUB, x, tr, "");
        }
    } else {
        if is_div {
            result = eb_shr_exact(OP_LSHR, x, c_int(ty, sh), "", is_exact);
        } else {
            result = eb_bin(OP_AND, x, c_int_ap(ty, ap_low_bits(bw, sh)), "");
        }
    }
    rauw(bo, result);
    if result != x && is_inst(result) {
        // RI->takeName(BO): BO's name, or none
        var nm: u8[>..] = [];
        nm.append(val_name(bo));
        set_name(bo, "");
        set_name(result, nm);
    }
    drop_all_refs(bo);
    inst_erase_from_parent(bo);
}

// Type::getFPMantissaWidth
fn eii_fp_mantissa_width(t: i32) -> i64 {
    let k = types[t].kind;
    if k == TK_HALF { return 11; }
    if k == TK_BFLOAT { return 8; }
    if k == TK_FLOAT { return 24; }
    if k == TK_DOUBLE { return 53; }
    if k == TK_X86_FP80 { return 64; }
    if k == TK_FP128 { return 113; }
    fatal("ExpandIRInsts: ppc_fp128 conversions are not ported");
    return 0;
}
fn eii_pow2_ceil(x: i64) -> i64 { var p: i64 = 1; while p < x { p *= 2; } return p; }

// expandFPToI(FPToI, IsSaturating, IsSigned)
fn eii_expand_fp_to_i(fti: i32, sat: bool, signed: bool) {
    irb_set_prefix("");
    irb_set_before(fti);
    var fval = op(fti, 0);
    let ity: i32 = vals[fti].ty;
    let bw = ty_bits(ity);
    let ft: i32 = vals[fval].ty;
    var mw = eii_fp_mantissa_width(ft) - 1;
    if types[ft].kind == TK_HALF && bw >= 32 {
        var a1: i32 = -1;
        if iop(fti) == OP_FPTOUI {
            let a0 = eb_cast(OP_FPTOUI, fval, T_I32, "");
            a1 = eb_cast(OP_ZEXT, a0, ity, "");
        } else {
            let a0 = eb_cast(OP_FPTOSI, fval, T_I32, "");
            a1 = eb_cast(OP_SEXT, a0, ity, "");
        }
        eii_erase_replaced(fti, a1);
        return;
    }
    if mw == 63 { mw = 112; }
    let fw = eii_pow2_ceil(dl_size_bits(ft));
    let ew = fw - mw - 1;
    let eb = (1 << (ew - 1)) - 1;
    let fity = ty_int(fw);
    let implicit = c_int_ap(fity, ap_one_bit(fw, mw));
    let smask = c_int_ap(fity, ap_low_bits(fw, mw));
    let entry = irb_bb;
    let fv = block_func(entry);
    eii_append_block_name(entry, "fp-to-i-entry");
    let end = split_block(entry, irb_pos, "fp-to-i-cleanup");
    var check_sat: i32 = -1;
    var sat_bb: i32 = -1;
    if sat {
        check_sat = eii_new_block_before(fv, "fp-to-i-if-check.saturate", end);
        sat_bb = eii_new_block_before(fv, "fp-to-i-if-saturate", end);
    }
    let check_exp = eii_new_block_before(fv, "fp-to-i-if-check.exp.size", end);
    let exp_small = eii_new_block_before(fv, "fp-to-i-if-exp.small", end);
    let exp_large = eii_new_block_before(fv, "fp-to-i-if-exp.large", end);
    inst_erase_from_parent(block_terminator(entry));
    irb_set_end(entry);
    if !eii_not_undef_or_poison(fval) { fval = eb_freeze(fval, ""); }
    if types[ft].kind == TK_X86_FP80 { fval = eb_cast(OP_FPEXT, fval, ty_simple(TK_FP128), ""); }
    let arep = eb_cast(OP_BITCAST, fval, fity, "");
    var pos_or_neg: i32 = -1;
    var sign: i32 = -1;
    if signed {
        pos_or_neg = eb_icmp(38, arep, c_int(fity, -1), "");
        sign = eb_select_unknown_prof(pos_or_neg, c_int(ity, 1), c_int(ity, -1), "sign");
    }
    let andv = eb_bin(OP_LSHR, arep, eb_int(fw, mw), "");
    let biased = eb_bin(OP_AND, andv, eb_int(fw, (1 << ew) - 1), "biased.exp");
    let absv = eb_bin(OP_AND, arep, smask, "");
    let signif = eb_bin(OP_OR, absv, implicit, "significand");
    var zcond = eb_icmp(36, biased, eb_int(fw, eb), "exp.is.negative");
    if sat {
        let is_nan = eb_fcmp(8, fval, fval, "is.nan");
        zcond = eb_bin(OP_OR, zcond, is_nan, "");
        if !signed {
            // CreateIsNeg(ARep): icmp slt ARep, 0
            let is_neg = eb_icmp(40, arep, c_null(fity), "");
            zcond = eb_bin(OP_OR, zcond, is_neg, "");
        }
    }
    let cbr = eb_condbr(zcond, end, if sat { check_sat } else { check_exp });
    eii_unknown_if_profiled(cbr);
    var saturated: i32 = -1;
    if sat {
        irb_set_end(check_sat);
        var sbe = eb + bw - (if signed { 1 } else { 0 });
        let maxbe = (1 << ew) - 1;
        if sbe > maxbe { sbe = maxbe; }
        let cmp3 = eb_icmp(35, biased, c_int(fity, sbe), "");
        let cbs = eb_condbr(cmp3, sat_bb, check_exp);
        eii_set_unlikely(cbs);
        irb_set_end(sat_bb);
        if signed {
            let smax = c_int_ap(ity, ap_smax_val(bw));
            let smin = c_int_ap(ity, ap_smin_val(bw));
            saturated = eb_select_unknown_prof(pos_or_neg, smax, smin, "saturated");
        } else {
            saturated = c_all_ones(ity);
        }
        eb_br(end);
    }
    irb_set_end(check_exp);
    let esmw = eb_icmp(36, biased, eb_int(fw, eb + mw), "exp.smaller.mantissa.width");
    let cbr2 = eb_condbr(esmw, exp_small, exp_large);
    if eii_fixes() { eii_unknown_if_profiled(cbr2); }
    irb_set_end(exp_small);
    let sub13 = eb_bin(OP_SUB, eb_int(fw, eb + mw), biased, "");
    var small_res = eb_zext_or_trunc(eb_bin(OP_LSHR, signif, sub13, ""), ity);
    if signed { small_res = eb_bin(OP_MUL, small_res, sign, ""); }
    eb_br(end);
    irb_set_end(exp_large);
    let sub15 = eb_bin(OP_ADD, biased, c_int(fity, -(eb + mw)), "");
    let scast = eb_zext_or_trunc(signif, ity);
    var large_res = eb_bin(OP_SHL, scast, eb_zext_or_trunc(sub15, ity), "");
    if signed { large_res = eb_bin(OP_MUL, large_res, sign, ""); }
    eb_br(end);
    irb_set_at(end, block_first(end), true);
    let ret = eb_phi(ity, 3 + (if sat { 1 } else { 0 }));
    if sat { phi_add_incoming(ret, saturated, sat_bb); }
    phi_add_incoming(ret, small_res, exp_small);
    phi_add_incoming(ret, large_res, exp_large);
    phi_add_incoming(ret, eb_int(bw, 0), entry);
    eii_erase_replaced(fti, ret);
}

// expandIToFP(IToFP)
fn eii_expand_i_to_fp(itf: i32) {
    irb_set_prefix("");
    irb_set_before(itf);
    var ival = op(itf, 0);
    var ity: i32 = vals[ival].ty;
    var bw = ty_bits(ity);
    let ft: i32 = vals[itf].ty;
    var mw = eii_fp_mantissa_width(ft) - 1;
    if mw == 63 { mw = 112; }
    if mw == 10 { mw = 23; }
    if mw == 7 { mw = 23; }
    let fw = eii_pow2_ceil(mw);
    let signed = iop(itf) == OP_SITOFP;
    if !eii_not_undef_or_poison(ival) { ival = eb_freeze(ival, ""); }
    if bw < fw {
        bw = fw;
        ity = ty_int(bw);
        ival = eb_int_cast(ival, ity, signed);
    }
    let temp1 = eb_bin(OP_SHL, eb_int(bw, 1), eb_int(bw, mw + 3), "");
    let entry = irb_bb;
    let fv = block_func(entry);
    eii_append_block_name(entry, "itofp-entry");
    let end = split_block(entry, irb_pos, "itofp-return");
    let if_end = eii_new_block_before(fv, "itofp-if-end", end);
    let if_then4 = eii_new_block_before(fv, "itofp-if-then4", end);
    let sw_bb = eii_new_block_before(fv, "itofp-sw-bb", end);
    let sw_default = eii_new_block_before(fv, "itofp-sw-default", end);
    let sw_epilog = eii_new_block_before(fv, "itofp-sw-epilog", end);
    let if_then20 = eii_new_block_before(fv, "itofp-if-then20", end);
    let if_else = eii_new_block_before(fv, "itofp-if-else", end);
    let if_end26 = eii_new_block_before(fv, "itofp-if-end26", end);
    inst_erase_from_parent(block_terminator(entry));
    let ctlz = au_get_declaration(IID_ctlz, [ity]);
    let tru = c_true();
    irb_set_end(entry);
    let cmp = eb_icmp(32, ival, c_int(ity, 0), "");
    let cbe = eb_condbr(cmp, end, if_end);
    eii_set_unlikely(cbe);

    irb_set_end(if_end);
    let shr = eb_bin(OP_ASHR, ival, eb_int(bw, bw - 1), "");
    let xorv = eb_bin(OP_XOR, shr, ival, "");
    let sub = eb_bin(OP_SUB, xorv, shr, "");
    let src = if signed { sub } else { ival };
    let call = eb_call(ctlz, [src, tru], "");
    let cast = eb_cast(OP_TRUNC, call, T_I32, "");
    let bwn = if fw == 128 { bw } else { 32 };
    let cc = if fw == 128 { call } else { cast };
    let sub1 = eb_bin(OP_SUB, eb_int(bwn, bw), cc, "");
    let sub2 = eb_bin(OP_SUB, eb_int(bwn, bw - 1), cc, "");
    let cmp3 = eb_icmp(38, sub1, eb_int(bwn, mw + 1), "");
    let cbi = eb_condbr(cmp3, if_then4, if_else);
    eii_set_likely(cbi);

    irb_set_end(if_then4);
    let si = create_inst(OP_SWITCH, T_VOID, [sub1, sw_default]);
    // IRBuilder::CreateSwitch(V, Dest, NumCases = 10)
    grow_ops(si, 2 * 12 - 2);
    irb_insert(si, "", false);
    sw_add_case_raw(si, eb_int(bwn, mw + 2), sw_bb);
    sw_add_case_raw(si, eb_int(bwn, mw + 3), sw_epilog);
    if eii_fixes() {
        let w: u64[3] = [1048575, 1, 1];
        inst_set_md(si, MDK_PROF, pd_create(w, false));
    }

    irb_set_end(sw_bb);
    let shl = eb_bin(OP_SHL, src, eb_int(bw, 1), "");
    eb_br(sw_epilog);

    irb_set_end(sw_default);
    let sub5 = eb_bin(OP_SUB, eb_int(bwn, bw - mw - 3), cc, "");
    let shprom = eb_cast(OP_ZEXT, sub5, ity, "");
    let shr6 = eb_bin(OP_LSHR, src, if fw == 128 { sub5 } else { shprom }, "");
    let sub8 = eb_bin(OP_ADD, cc, eb_int(bwn, mw + 3), "");
    let shprom9 = eb_cast(OP_ZEXT, sub8, ity, "");
    let shr9 = eb_bin(OP_LSHR, c_int(ity, -1), if fw == 128 { sub8 } else { shprom9 }, "");
    let andv = eb_bin(OP_AND, shr9, src, "");
    let cmp10 = eb_icmp(33, andv, eb_int(bw, 0), "");
    let conv11 = eb_cast(OP_ZEXT, cmp10, ity, "");
    let orv = eb_bin(OP_OR, shr6, conv11, "");
    eb_br(sw_epilog);

    irb_set_end(sw_epilog);
    let aaddr0 = eb_phi(ity, 3);
    phi_add_incoming(aaddr0, orv, sw_default);
    phi_add_incoming(aaddr0, src, if_then4);
    phi_add_incoming(aaddr0, shl, sw_bb);
    let a0 = eb_cast(OP_TRUNC, aaddr0, T_I32, "");
    let a1 = eb_bin(OP_LSHR, a0, c_int(T_I32, 2), "");
    let a2 = eb_bin(OP_AND, a1, c_int(T_I32, 1), "");
    let conv16 = eb_cast(OP_ZEXT, a2, ity, "");
    let or17 = eb_bin(OP_OR, aaddr0, conv16, "");
    let inc = eb_bin(OP_ADD, or17, eb_int(bw, 1), "");
    let shr18 = eb_bin(if signed { OP_ASHR } else { OP_LSHR }, inc, eb_int(bw, 2), "");
    let a3 = eb_bin(OP_AND, inc, temp1, "a3");
    let pon = eb_icmp(32, a3, eb_int(bw, 0), "");
    let extract_t60 = eb_cast(OP_TRUNC, shr18, ty_int(fw), "");
    let extract63 = eb_bin(OP_LSHR, shr18, eb_int(bw, 32), "");
    let extract_t64 = if fw > 80 { eb_cast(OP_TRUNC, sub2, T_I64, "") } else { eb_cast(OP_TRUNC, extract63, T_I32, "") };
    let cbsw = eb_condbr(pon, if_end26, if_then20);
    eii_set_likely(cbsw);

    irb_set_end(if_then20);
    let shr21 = eb_bin(if signed { OP_ASHR } else { OP_LSHR }, inc, eb_int(bw, 3), "");
    let extract_t = eb_cast(OP_TRUNC, shr21, ty_int(fw), "");
    let extract = eb_bin(OP_LSHR, shr21, eb_int(bw, 32), "");
    let extract_t62 = if fw > 80 { eb_cast(OP_TRUNC, sub1, T_I64, "") } else { eb_cast(OP_TRUNC, extract, T_I32, "") };
    eb_br(if_end26);

    irb_set_end(if_else);
    let sub24 = eb_bin(OP_ADD, cc, c_int(ty_int(bwn), -(bw - mw - 1)), "");
    let shprom25 = eb_cast(OP_ZEXT, sub24, ity, "");
    let shl26 = eb_bin(OP_SHL, src, if fw == 128 { sub24 } else { shprom25 }, "");
    let extract_t61 = eb_cast(OP_TRUNC, shl26, ty_int(fw), "");
    let extract65 = eb_bin(OP_LSHR, shl26, eb_int(bw, 32), "");
    let extract_t66 = if fw > 80 { eb_cast(OP_TRUNC, sub2, T_I64, "") } else { eb_cast(OP_TRUNC, extract65, T_I32, "") };
    eb_br(if_end26);

    irb_set_end(if_end26);
    let off0 = eb_phi(ty_int(fw), 3);
    phi_add_incoming(off0, extract_t, if_then20);
    phi_add_incoming(off0, extract_t60, sw_epilog);
    phi_add_incoming(off0, extract_t61, if_else);
    var off32: i32 = -1;
    if fw > 32 {
        off32 = eb_phi(ty_int(if fw > 80 { 64 } else { 32 }), 3);
        phi_add_incoming(off32, extract_t62, if_then20);
        phi_add_incoming(off32, extract_t64, sw_epilog);
        phi_add_incoming(off32, extract_t66, if_else);
    }
    var e0: i32 = -1;
    if fw <= 80 {
        e0 = eb_phi(ty_int(bwn), 3);
        phi_add_incoming(e0, sub1, if_then20);
        phi_add_incoming(e0, sub2, sw_epilog);
        phi_add_incoming(e0, sub2, if_else);
    }
    var and29: i32 = -1;
    if fw > 80 {
        let temp2 = eb_bin(OP_SHL, eb_int(bw, 1), eb_int(bw, 63), "");
        and29 = eb_bin(OP_AND, shr, temp2, "and29");
    } else {
        let conv28 = eb_cast(OP_TRUNC, shr, T_I32, "");
        and29 = eb_bin(OP_AND, conv28, c_int_ap(T_I32, ap_sign_mask(32)), "");
    }
    var temp_mod = mw % 32;
    var and34: i32 = -1;
    var shl30: i32 = -1;
    if fw > 80 {
        temp_mod += 32;
        let add = eb_bin(OP_SHL, off32, c_int(T_I64, temp_mod), "");
        let k = (((1 as u64) << ((62 - temp_mod) as u64)) - 1) << (temp_mod as u64);
        shl30 = eb_bin(OP_ADD, add, c_int(T_I64, k as! i64), "");
        and34 = eb_cast(OP_ZEXT, shl30, ty_int(128), "");
    } else {
        let add = eb_bin(OP_SHL, e0, c_int(T_I32, temp_mod), "");
        shl30 = eb_bin(OP_ADD, add, c_int(T_I32, ((1 << (30 - temp_mod)) - 1) << temp_mod), "");
        and34 = eb_bin(OP_AND, if fw > 32 { off32 } else { off0 }, c_int(T_I32, (1 << temp_mod) - 1), "");
    }
    var or35: i32 = -1;
    if fw > 80 {
        let and29t = eb_cast(OP_TRUNC, and29, ty_int(128), "");
        let or31 = eb_bin(OP_OR, and29t, and34, "");
        let or34 = eb_bin(OP_SHL, or31, eb_int(128, 64), "");
        let temp3 = eb_bin(OP_SHL, eb_int(128, 1), eb_int(128, mw), "");
        let temp4 = eb_bin(OP_SUB, temp3, eb_int(128, 1), "");
        let a6 = eb_bin(OP_AND, off0, temp4, "");
        or35 = eb_bin(OP_OR, or34, a6, "");
    } else {
        let or31 = eb_bin(OP_OR, and34, and29, "");
        or35 = eb_bin(OP_OR, if signed { or31 } else { and34 }, shl30, "");
    }
    var a4: i32 = -1;
    let fk = types[ft].kind;
    if fk == TK_DOUBLE {
        let zext1 = eb_cast(OP_ZEXT, or35, ty_int(fw), "");
        let shl1 = eb_bin(OP_SHL, zext1, eb_int(fw, 32), "");
        let and1 = eb_bin(OP_AND, off0, eb_int(fw, 0xFFFFFFFF), "");
        let or1 = eb_bin(OP_OR, shl1, and1, "");
        a4 = eb_cast(OP_BITCAST, or1, ft, "");
    } else if fk == TK_X86_FP80 {
        let a40 = eb_cast(OP_BITCAST, or35, ty_simple(TK_FP128), "");
        a4 = eb_cast(OP_FPTRUNC, a40, ft, "");
    } else if fk == TK_HALF || fk == TK_BFLOAT {
        let a40 = eb_cast(OP_BITCAST, or35, T_FLOAT, "");
        a4 = eb_cast(OP_FPTRUNC, a40, ft, "");
    } else {
        a4 = eb_cast(OP_BITCAST, or35, ft, "");
    }
    let ew = fw - mw - 1;
    let min_inf_exp: i64 = 1 << (ew - 1);
    if bw - 1 >= min_inf_exp {
        let mie = eb_int(bwn, min_inf_exp);
        let ovf = eb_icmp(35, sub2, mie, "");
        var inf = ic::c_fp_inf_ty(ft, false);
        if signed {
            let ninf = ic::c_fp_inf_ty(ft, true);
            let isneg = eb_icmp(40, ival, c_null(ity), "");
            inf = eb_select_unknown_prof(isneg, ninf, inf, "expand-ir-insts");
        }
        a4 = eb_select(ovf, inf, a4, "");
        eii_set_unlikely(a4);
    }
    eb_br(end);
    irb_set_at(end, block_first(end), true);
    let ret = eb_phi(ft, 2);
    phi_add_incoming(ret, a4, if_end26);
    phi_add_incoming(ret, ic::c_fp_zero_ty(ft, false), entry);
    eii_erase_replaced(itf, ret);
}

// scalarize(I, Worklist)
fn eii_scalarize(i: i32, wl: i32[>..<]&) {
    let vt: i32 = vals[i].ty;
    if types[vt].kind == TK_SVEC { fatal("ExpandIRInsts: scalable vectors (cast<FixedVectorType>)"); }
    irb_set_prefix("");
    irb_set_before(i);
    let n = ty_count(vt);
    var result = c_poison(vt);
    let o = iop(i);
    for k in n {
        let ext = eb_extractelement(op(i, 0), k);
        var nop: i32 = -1;
        if is_binary_op(o) {
            nop = eb_bin(o, ext, eb_extractelement(op(i, 1), k), "");
        } else if is_cast_op(o) {
            nop = eb_cast(o, ext, ty_scalar(vt), "");
        } else {
            let id = func_iid(cb_callee(i));
            let rt: i32 = ty_scalar(vt);
            let at: i32 = vals[ext].ty;
            nop = irb_intrinsic_call(id, [rt, at], [ext], []);
        }
        result = eb_insertelement(result, nop, k);
        if is_inst(nop) {
            ic::copy_ir_flags(nop, i);
            wl.push(nop);
        }
    }
    rauw(i, result);
    drop_all_refs(i);
    inst_erase_from_parent(i);
}
fn eb_extractelement(v: i32, k: i64) -> i32 {
    let idx = c_int(T_I64, k);
    if is_constant(v) {
        let f = cf_extractelement(v, idx);
        if f >= 0 { return f; }
    }
    let e = create_inst(OP_EXTRACTELEMENT, ty_scalar(vals[v].ty), [v, idx]);
    return irb_insert(e, "", false);
}
fn eb_insertelement(v: i32, x: i32, k: i64) -> i32 {
    let idx = c_int(T_I64, k);
    if is_constant(v) && is_constant(x) {
        let f = cf_insertelement(v, x, idx);
        if f >= 0 { return f; }
    }
    let e = create_inst(OP_INSERTELEMENT, vals[v].ty, [v, x, idx]);
    return irb_insert(e, "", false);
}

fn expand_ir_insts_run(fv: i32) -> u32 {
    tti_init_function(fv, globs[glob_of(fv)].module);
    if tti_kind != TTI_X86 { fatal("expand-ir-insts needs an X86 target machine"); }
    var max_fp: i64 = 128;
    if flag_given("expand-fp-convert-bits") { max_fp = flag_int("expand-fp-convert-bits", EII_MAX_INT_BITS); }
    var max_dr: i64 = 128;
    if flag_given("expand-div-rem-bits") { max_dr = flag_int("expand-div-rem-bits", EII_MAX_INT_BITS); }
    if max_fp == EII_MAX_INT_BITS { max_fp = 128; }
    if max_dr == EII_MAX_INT_BITS { max_dr = 128; }
    let no_fp = max_fp >= EII_MAX_INT_BITS;
    let no_dr = max_dr >= EII_MAX_INT_BITS;
    // FRemExpander::shouldExpandAnyFremType: X86 makes FREM a libcall for every type
    if no_fp && no_dr { return PA_ALL; }
    var wl: i32[>..<] = [];
    var modified = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let next = inst_next(i);
            if eii_should_handle(i, no_fp, max_fp, no_dr, max_dr) {
                if ty_is_vector(vals[op(i, 0)].ty) { eii_scalarize(i, wl); } else { wl.push(i); }
                modified = true;
            }
            i = next;
        }
        bb = block_next(bb);
    }
    while wl.len > 0 {
        let i = wl.pop();
        let o = iop(i);
        if o == OP_FPTOUI { eii_expand_fp_to_i(i, false, false); }
        else if o == OP_FPTOSI { eii_expand_fp_to_i(i, false, true); }
        else if o == OP_UITOFP || o == OP_SITOFP { eii_expand_i_to_fp(i); }
        else if o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM {
            if eii_is_constant_pow2(op(i, 1), o == OP_SDIV || o == OP_SREM) { eii_expand_pow2_divrem(i); }
            else if o == OP_UDIV || o == OP_SDIV { eii_expand_division(i); }
            else { eii_expand_remainder(i); }
        } else if o == OP_CALL {
            eii_expand_fp_to_i(i, true, func_iid(cb_callee(i)) == IID_fptosi_sat);
        } else if o == OP_FREM {
            fatal("ExpandIRInsts: frem expansion is not ported");
        }
    }
    return if modified { PA_NONE } else { PA_ALL };
}

fn eii_should_handle(i: i32, no_fp: bool, max_fp: i64, no_dr: bool, max_dr: i64) -> bool {
    let t = vals[i].ty;
    if types[t].kind == TK_SVEC { return false; }
    let o = iop(i);
    if o == OP_FPTOUI || o == OP_FPTOSI { return !no_fp && ty_bits(ty_scalar(t)) > max_fp; }
    if o == OP_UITOFP || o == OP_SITOFP { return !no_fp && ty_bits(ty_scalar(vals[op(i, 0)].ty)) > max_fp; }
    if o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM { return !no_dr && ty_bits(ty_scalar(t)) > max_dr; }
    if o == OP_CALL {
        let c = cb_callee(i);
        if vals[c].kind == VK_FUNC {
            let id = func_iid(c);
            if id == IID_fptoui_sat || id == IID_fptosi_sat { return !no_fp && ty_bits(ty_scalar(t)) > max_fp; }
        }
    }
    return false;
}
