// x86 intrinsic call upgrades. Port of llvm/lib/IR/AutoUpgrade.cpp: upgradeX86IntrinsicCall and its helpers
// (upgradeX86PSLLDQIntrinsics ... upgradeMaskedMove, getX86MaskVec, emitX86Select, ...). Builder calls follow
// IRBuilder<> with the default ConstantFolder (constant operands fold; names as LLVM gives them), inserting before
// the call, with the call's !dbg and (for FP math) its fast-math flags (xb_* in autoupgrade_x86.goose).
import std;
import ir;
import irutil;
import calls;
import intrinsics;
import constfold;
import datalayout;
import autoupgrade;
import autoupgrade_x86;
import gen_iids;
import gen_attrs;
import memintr;
import os;
import verifier;

// ---------------------------------------------------------------------------------------------
// More of the IRBuilder subset

fn xc_named(v: i32, name: const u8[:]) -> i32 { if name.len > 0 && vals[v].kind == VK_INST && vals[v].name < 0 { set_name(v, name); } return v; }
// CreateBitCast(V, Ty, Name)
fn xc_bitcast(ci: i32, v: i32, ty: i32, name: const u8[:]) -> i32 { xb_cast(ci, OP_BITCAST, v, ty, name) }
fn xc_shuffle(ci: i32, a: i32, b: i32, mask: const i32[:], name: const u8[:]) -> i32 {
    let r = xb_shuffle(ci, a, b, mask);
    return xc_named(r, name);
}
// CreateSelect(C, True, False, Name)
fn xc_select(ci: i32, c: i32, t: i32, f: i32, name: const u8[:]) -> i32 {
    if is_constant(c) && is_constant(t) && is_constant(f) {
        let r = cf_select(c, t, f);
        if r >= 0 { return r; }
    }
    let v = new_inst(OP_SELECT, vals[t].ty, 3);
    set_op(v, 0, c); set_op(v, 1, t); set_op(v, 2, f);
    if xb_is_fp_math(vals[t].ty) && xb_is_fp_math(vals[ci].ty) { insts[inst_of(v)].fmf = insts[inst_of(ci)].fmf; }
    return xb_insert(ci, v, name);
}
// CreateExtractElement(Vec, uint64_t Idx)
fn xc_extract(ci: i32, vec: i32, k: i64) -> i32 { xb_extractelement(ci, vec, c_int(T_I64, k)) }
fn xc_insert(ci: i32, vec: i32, elt: i32, k: i64) -> i32 { xb_insertelement(ci, vec, elt, c_int(T_I64, k)) }
fn xc_binop(ci: i32, opc: i64, a: i32, b: i32, name: const u8[:]) -> i32 { xc_named(xb_binop(ci, opc, a, b), name) }
// CreateNot: xor with all ones
fn xc_not(ci: i32, a: i32) -> i32 { xb_binop(ci, OP_XOR, a, c_all_ones(vals[a].ty)) }
// CreateNeg: sub 0, a
fn xc_neg(ci: i32, a: i32) -> i32 { xb_binop(ci, OP_SUB, c_null(vals[a].ty), a) }
// CreateFNeg
fn xc_fneg(ci: i32, a: i32) -> i32 {
    if is_constant(a) { let r = cf_unary(OP_FNEG, a); if r >= 0 { return r; } }
    let v = new_inst(OP_FNEG, vals[a].ty, 1);
    set_op(v, 0, a);
    if xb_is_fp_math(vals[ci].ty) { insts[inst_of(v)].fmf = insts[inst_of(ci)].fmf; }
    return xb_insert(ci, v, "");
}
fn xc_icmp(ci: i32, pred: i64, a: i32, b: i32) -> i32 { xb_icmp(ci, pred, a, b) }
// CreateFCmp(Pred, A, B)
fn xc_fcmp(ci: i32, pred: i64, a: i32, b: i32) -> i32 {
    if is_constant(a) && is_constant(b) { let f = cf_compare(pred, a, b); if f >= 0 { return f; } }
    let at = vals[a].ty;
    let rt = if ty_is_vector(at) { ty_vector(T_I1, types[at].cnt, types[at].kind == TK_SVEC) } else { T_I1 };
    let v = new_inst(OP_FCMP, rt, 2);
    set_op(v, 0, a); set_op(v, 1, b);
    insts[inst_of(v)].pred = pred as u8;
    if xb_is_fp_math(vals[ci].ty) { insts[inst_of(v)].fmf = insts[inst_of(ci)].fmf; }
    return xb_insert(ci, v, "");
}
// CreateIntCast(V, DestTy, isSigned)
fn xc_int_cast(ci: i32, v: i32, ty: i32, signed: bool) -> i32 {
    let sb = ty_bits(ty_scalar(vals[v].ty));
    let db = ty_bits(ty_scalar(ty));
    let opc = if sb == db { OP_BITCAST } else if sb > db { OP_TRUNC } else if signed { OP_SEXT } else { OP_ZEXT };
    return xb_cast(ci, opc, v, ty, "");
}
// CreateVectorSplat(NumElts, V): insertelement poison + shufflevector zeroinitializer
fn xc_splat(ci: i32, n: i64, v: i32) -> i32 {
    let vt = ty_vector(vals[v].ty, n, false);
    if is_constant(v) { return c_splat(vt, v); }
    // the names are Name + ".splatinsert" / Name + ".splat" (Name empty here)
    let ins = xc_named(xb_insertelement(ci, c_poison(vt), v, c_int(T_I64, 0)), ".splatinsert");
    var m: i32[>..<] = [];
    for k in n { m.push(0); }
    let r = xc_named(xb_shuffle(ci, ins, c_poison(vt), m), ".splat");
    return r;
}
// CreateAlignedLoad / CreateAlignedStore
fn xc_load(ci: i32, ty: i32, p: i32, al: i64) -> i32 {
    let li = create_inst(OP_LOAD, ty, [p]);
    insts[inst_of(li)].align = xc_align_code(al);
    return xb_insert(ci, li, "");
}
fn xc_store(ci: i32, v: i32, p: i32, al: i64) -> i32 {
    let si = create_inst(OP_STORE, T_VOID, [v, p]);
    insts[inst_of(si)].align = xc_align_code(al);
    return xb_insert(ci, si, "");
}
fn xc_set_param_align(c: i32, k: i64, al: i64) { mi_set_param_align(c, k, al as u64); }
fn xc_align_code(al: i64) -> u8 { var k: u8 = 0; var x = al; while x > 1 { x = x / 2; k++; } return k + 1; }
fn xc_ci(ci: i32, k: i64) -> i32 { op(ci, k) }
fn xc_rty(ci: i32) -> i32 { vals[ci].ty as i32 }
fn xc_nelts(t: i32) -> i64 { types[t].cnt as i64 }
fn xc_ebits(t: i32) -> i64 { ty_scalar_bits(t) }
fn xc_vbits(t: i32) -> i64 { xc_nelts(t) * xc_ebits(t) }
fn xc_is_all_ones_const(v: i32) -> bool { is_constant(v) && is_all_ones_value(v) }
fn xc_zext_val(v: i32) -> u64 { cint_lo(v) }
fn xc_intrinsic(ci: i32, id: i64, ov: const i32[:], argsv: const i32[:], name: const u8[:]) -> i32 {
    let d = au_get_declaration(id, ov);
    return xc_named(au_create_call(ci, d, argsv), name);
}

// ---------------------------------------------------------------------------------------------
// Helpers

// upgradeX86PSLLDQIntrinsics
fn x86_pslldq(ci: i32, op0: i32, shift: u64) -> i32 {
    let rt = vals[op0].ty as i32;
    let n = xc_nelts(rt) * 8;
    let vt = ty_vector(T_I8, n, false);
    let o = xc_bitcast(ci, op0, vt, "cast");
    var res = c_null(vt);
    if shift < 16 {
        var idx: i32[>..<] = [];
        var l: i64 = 0;
        while l < n {
            for i in 16 {
                var k: i64 = n + i - (shift as! i64);
                if k < n { k -= n - 16; }
                idx.push((k + l) as i32);
            }
            l += 16;
        }
        res = xc_shuffle(ci, res, o, idx, "");
    }
    return xc_bitcast(ci, res, rt, "cast");
}

// upgradeX86PSRLDQIntrinsics
fn x86_psrldq(ci: i32, op0: i32, shift: u64) -> i32 {
    let rt = vals[op0].ty as i32;
    let n = xc_nelts(rt) * 8;
    let vt = ty_vector(T_I8, n, false);
    let o = xc_bitcast(ci, op0, vt, "cast");
    var res = c_null(vt);
    if shift < 16 {
        var idx: i32[>..<] = [];
        var l: i64 = 0;
        while l < n {
            for i in 16 {
                var k: i64 = i + (shift as! i64);
                if k >= 16 { k += n - 16; }
                idx.push((k + l) as i32);
            }
            l += 16;
        }
        res = xc_shuffle(ci, o, res, idx, "");
    }
    return xc_bitcast(ci, res, rt, "cast");
}

// getX86MaskVec
fn x86_mask_vec(ci: i32, mask0: i32, n: i64) -> i32 {
    let mt = ty_vector(T_I1, ty_bits(vals[mask0].ty), false);
    var m = xc_bitcast(ci, mask0, mt, "");
    if n <= 4 {
        var idx: i32[>..<] = [];
        for i in n { idx.push(i as i32); }
        m = xc_shuffle(ci, m, m, idx, "extract");
    }
    return m;
}

// emitX86Select
fn x86_select(ci: i32, mask0: i32, op0: i32, op1: i32) -> i32 {
    if xc_is_all_ones_const(mask0) { return op0; }
    let m = x86_mask_vec(ci, mask0, xc_nelts(vals[op0].ty));
    return xc_select(ci, m, op0, op1, "");
}

// emitX86ScalarSelect
fn x86_scalar_select(ci: i32, mask0: i32, op0: i32, op1: i32) -> i32 {
    if xc_is_all_ones_const(mask0) { return op0; }
    let mt = ty_vector(T_I1, ty_bits(vals[mask0].ty), false);
    var m = xc_bitcast(ci, mask0, mt, "");
    m = xc_extract(ci, m, 0);
    return xc_select(ci, m, op0, op1, "");
}

// upgradeX86ALIGNIntrinsics
fn x86_align(ci: i32, op00: i32, op10: i32, shift: i32, passthru: i32, mask: i32, is_valign: bool) -> i32 {
    var sv = (cint_lo(shift) & 0xFFFFFFFF) as! i64;
    var op0 = op00;
    var op1 = op10;
    let n = xc_nelts(vals[op0].ty);
    if is_valign { sv = sv & (n - 1); }
    if sv >= 32 { return c_null(vals[op0].ty); }
    if sv > 16 {
        sv -= 16;
        op1 = op0;
        op0 = c_null(vals[op0].ty);
    }
    var idx: i32[>..<] = [];
    var l: i64 = 0;
    while l < n {
        for i in 16 {
            var k = sv + i;
            if !is_valign && k >= 16 { k += n - 16; }
            idx.push((k + l) as i32);
        }
        l += 16;
    }
    idx.resize(n);
    let al = xc_shuffle(ci, op1, op0, idx, "palignr");
    return x86_select(ci, mask, al, passthru);
}

// upgradeX86VPERMT2Intrinsics
fn x86_vpermt2(ci: i32, zero_mask: bool, index_form: bool) -> i32 {
    let ty = xc_rty(ci);
    let vw = xc_vbits(ty);
    let ew = xc_ebits(ty);
    let fl = ty_is_fp(ty_scalar(ty));
    var nm = "";
    if vw == 128 && ew == 32 && fl { nm = "llvm.x86.avx512.vpermi2var.ps.128"; }
    else if vw == 128 && ew == 32 { nm = "llvm.x86.avx512.vpermi2var.d.128"; }
    else if vw == 128 && ew == 64 && fl { nm = "llvm.x86.avx512.vpermi2var.pd.128"; }
    else if vw == 128 && ew == 64 { nm = "llvm.x86.avx512.vpermi2var.q.128"; }
    else if vw == 256 && ew == 32 && fl { nm = "llvm.x86.avx512.vpermi2var.ps.256"; }
    else if vw == 256 && ew == 32 { nm = "llvm.x86.avx512.vpermi2var.d.256"; }
    else if vw == 256 && ew == 64 && fl { nm = "llvm.x86.avx512.vpermi2var.pd.256"; }
    else if vw == 256 && ew == 64 { nm = "llvm.x86.avx512.vpermi2var.q.256"; }
    else if vw == 512 && ew == 32 && fl { nm = "llvm.x86.avx512.vpermi2var.ps.512"; }
    else if vw == 512 && ew == 32 { nm = "llvm.x86.avx512.vpermi2var.d.512"; }
    else if vw == 512 && ew == 64 && fl { nm = "llvm.x86.avx512.vpermi2var.pd.512"; }
    else if vw == 512 && ew == 64 { nm = "llvm.x86.avx512.vpermi2var.q.512"; }
    else if vw == 128 && ew == 16 { nm = "llvm.x86.avx512.vpermi2var.hi.128"; }
    else if vw == 256 && ew == 16 { nm = "llvm.x86.avx512.vpermi2var.hi.256"; }
    else if vw == 512 && ew == 16 { nm = "llvm.x86.avx512.vpermi2var.hi.512"; }
    else if vw == 128 && ew == 8 { nm = "llvm.x86.avx512.vpermi2var.qi.128"; }
    else if vw == 256 && ew == 8 { nm = "llvm.x86.avx512.vpermi2var.qi.256"; }
    else if vw == 512 && ew == 8 { nm = "llvm.x86.avx512.vpermi2var.qi.512"; }
    else { fatal("upgradeX86VPERMT2Intrinsics: unexpected intrinsic"); }
    var a0 = op(ci, 0);
    var a1 = op(ci, 1);
    let a2 = op(ci, 2);
    if !index_form { let t = a0; a0 = a1; a1 = t; }
    let v = xc_intrinsic(ci, intr_lookup(nm), [], [a0, a1, a2], "");
    // ConstantAggregateZero::get (not getNullValue, a vector ConstantFP for FP elements)
    let pt = if zero_mask { c_simple(VK_AGGZERO, ty) } else { xc_bitcast(ci, op(ci, 1), ty, "") };
    return x86_select(ci, op(ci, 3), v, pt);
}

// upgradeX86BinaryIntrinsics
fn x86_binary_intr(ci: i32, iname: const u8[:]) -> i32 {
    let ty = xc_rty(ci);
    var res = xc_intrinsic(ci, intr_lookup(iname), [ty], [op(ci, 0), op(ci, 1)], "");
    if cb_nargs(ci) == 4 { res = x86_select(ci, op(ci, 3), res, op(ci, 2)); }
    return res;
}

// upgradeX86Rotate
fn x86_rotate(ci: i32, right: bool) -> i32 {
    let ty = xc_rty(ci);
    let src = op(ci, 0);
    var amt = op(ci, 1);
    if vals[amt].ty != ty {
        let n = xc_nelts(ty);
        amt = xc_int_cast(ci, amt, ty_scalar(ty), false);
        amt = xc_splat(ci, n, amt);
    }
    var res = xc_intrinsic(ci, if right { IID_fshr } else { IID_fshl }, [ty], [src, src, amt], "");
    if cb_nargs(ci) == 4 { res = x86_select(ci, op(ci, 3), res, op(ci, 2)); }
    return res;
}

// upgradeX86vpcom
fn x86_vpcom(ci: i32, imm: u64, signed: bool) -> i32 {
    let ty = xc_rty(ci);
    let lhs = op(ci, 0);
    let rhs = op(ci, 1);
    var pred: i64 = 0;
    if imm == 0 { pred = if signed { 40 } else { 36 }; }
    else if imm == 1 { pred = if signed { 41 } else { 37 }; }
    else if imm == 2 { pred = if signed { 38 } else { 34 }; }
    else if imm == 3 { pred = if signed { 39 } else { 35 }; }
    else if imm == 4 { pred = 32; }
    else if imm == 5 { pred = 33; }
    else if imm == 6 { return c_null(ty); }
    else if imm == 7 { return c_all_ones(ty); }
    else { fatal("Unknown XOP vpcom/vpcomu predicate"); }
    let c = xc_icmp(ci, pred, lhs, rhs);
    return xb_cast(ci, OP_SEXT, c, ty, "");
}

// upgradeX86ConcatShift
fn x86_concat_shift(ci: i32, right: bool, zero_mask: bool) -> i32 {
    let ty = xc_rty(ci);
    var op0 = op(ci, 0);
    var op1 = op(ci, 1);
    var amt = op(ci, 2);
    if right { let t = op0; op0 = op1; op1 = t; }
    if vals[amt].ty != ty {
        let n = xc_nelts(ty);
        amt = xc_int_cast(ci, amt, ty_scalar(ty), false);
        amt = xc_splat(ci, n, amt);
    }
    var res = xc_intrinsic(ci, if right { IID_fshr } else { IID_fshl }, [ty], [op0, op1, amt], "");
    let na = cb_nargs(ci);
    if na >= 4 {
        let src = if na == 5 { op(ci, 3) } else if zero_mask { c_null(ty) } else { op(ci, 0) };
        res = x86_select(ci, op(ci, na - 1), res, src);
    }
    return res;
}

// CreateMaskedStore / CreateMaskedLoad (llvm.masked.store / llvm.masked.load; LLVM 23: alignment as the
// pointer argument's align attribute)
fn xc_masked_store(ci: i32, data: i32, p: i32, al: i64, mask: i32) -> i32 {
    let c = xc_intrinsic(ci, IID_masked_store, [vals[data].ty as i32, vals[p].ty as i32], [data, p, mask], "");
    xc_set_param_align(c, 1, al);
    return c;
}
fn xc_masked_load(ci: i32, ty: i32, p: i32, al: i64, mask: i32, passthru: i32) -> i32 {
    let c = xc_intrinsic(ci, IID_masked_load, [ty, vals[p].ty as i32], [p, mask, passthru], "");
    xc_set_param_align(c, 0, al);
    return c;
}

// upgradeMaskedStore
fn x86_masked_store(ci: i32, p: i32, data: i32, mask0: i32, aligned: bool) -> i32 {
    let al = if aligned { xc_vbits(vals[data].ty) / 8 } else { 1 };
    if xc_is_all_ones_const(mask0) { return xc_store(ci, data, p, al); }
    let n = xc_nelts(vals[data].ty);
    let m = x86_mask_vec(ci, mask0, n);
    return xc_masked_store(ci, data, p, al, m);
}

// upgradeMaskedLoad
fn x86_masked_load(ci: i32, p: i32, passthru: i32, mask0: i32, aligned: bool) -> i32 {
    let vt = vals[passthru].ty as i32;
    let al = if aligned { xc_vbits(vt) / 8 } else { 1 };
    if xc_is_all_ones_const(mask0) { return xc_load(ci, vt, p, al); }
    let n = xc_nelts(vt);
    let m = x86_mask_vec(ci, mask0, n);
    return xc_masked_load(ci, vt, p, al, m, passthru);
}

// upgradeAbs
fn x86_abs(ci: i32) -> i32 {
    let ty = xc_rty(ci);
    let f0 = c_int(T_I1, 0);
    var res = xc_intrinsic(ci, IID_abs, [ty], [op(ci, 0), f0], "");
    if cb_nargs(ci) == 3 { res = x86_select(ci, op(ci, 2), res, op(ci, 1)); }
    return res;
}

// upgradePMULDQ
fn x86_pmuldq(ci: i32, signed: bool) -> i32 {
    let ty = xc_rty(ci);
    var l = xc_bitcast(ci, op(ci, 0), ty, "");
    var r = xc_bitcast(ci, op(ci, 1), ty, "");
    if signed {
        let sh = c_splat(ty, c_int(ty_scalar(ty), 32));
        l = xb_binop(ci, OP_SHL, l, sh);
        l = xb_binop(ci, OP_ASHR, l, sh);
        r = xb_binop(ci, OP_SHL, r, sh);
        r = xb_binop(ci, OP_ASHR, r, sh);
    } else {
        let m = c_splat(ty, c_int(ty_scalar(ty), 0xffffffff));
        l = xb_binop(ci, OP_AND, l, m);
        r = xb_binop(ci, OP_AND, r, m);
    }
    var res = xb_binop(ci, OP_MUL, l, r);
    if cb_nargs(ci) == 4 { res = x86_select(ci, op(ci, 3), res, op(ci, 2)); }
    return res;
}

// applyX86MaskOn1BitsVec (mask = -1: none)
fn x86_mask_on_1bits(ci: i32, vec0: i32, mask: i32) -> i32 {
    var vec = vec0;
    let n = xc_nelts(vals[vec].ty);
    if mask >= 0 {
        if !xc_is_all_ones_const(mask) { vec = xb_binop(ci, OP_AND, vec, x86_mask_vec(ci, mask, n)); }
    }
    if n < 8 {
        var idx: i32[>..<] = [];
        for i in n { idx.push(i as i32); }
        var i = n;
        while i != 8 { idx.push((n + i % n) as i32); i++; }
        vec = xc_shuffle(ci, vec, c_null(vals[vec].ty), idx, "");
    }
    return xc_bitcast(ci, vec, ty_int(if n > 8 { n } else { 8 }), "");
}

// upgradeMaskedCompare
fn x86_masked_compare(ci: i32, cc: u64, signed: bool) -> i32 {
    let op0 = op(ci, 0);
    let n = xc_nelts(vals[op0].ty);
    var cmp: i32 = -1;
    if cc == 3 { cmp = c_null(ty_vector(T_I1, n, false)); }
    else if cc == 7 { cmp = c_all_ones(ty_vector(T_I1, n, false)); }
    else {
        var pred: i64 = 0;
        if cc == 0 { pred = 32; }
        else if cc == 1 { pred = if signed { 40 } else { 36 }; }
        else if cc == 2 { pred = if signed { 41 } else { 37 }; }
        else if cc == 4 { pred = 33; }
        else if cc == 5 { pred = if signed { 39 } else { 35 }; }
        else if cc == 6 { pred = if signed { 38 } else { 34 }; }
        else { fatal("Unknown condition code"); }
        cmp = xc_icmp(ci, pred, op0, op(ci, 1));
    }
    let mask = op(ci, cb_nargs(ci) - 1);
    return x86_mask_on_1bits(ci, cmp, mask);
}

// upgradeX86MaskedShift
fn x86_masked_shift(ci: i32, id: i64) -> i32 {
    let rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1)], "");
    return x86_select(ci, op(ci, 3), rep, op(ci, 2));
}

// upgradeMaskedMove
fn x86_masked_move(ci: i32) -> i32 {
    let a = op(ci, 0);
    let b = op(ci, 1);
    let src = op(ci, 2);
    let mask = op(ci, 3);
    let an = xb_binop(ci, OP_AND, mask, c_int(T_I8, 1));
    // CreateIsNotNull: icmp ne V, null
    let cmp = xc_icmp(ci, 33, an, c_null(vals[an].ty));
    let e1 = xc_extract(ci, b, 0);
    let e2 = xc_extract(ci, src, 0);
    let sel = xc_select(ci, cmp, e1, e2, "");
    return xc_insert(ci, a, sel, 0);
}

// upgradeMaskToInt
fn x86_mask_to_int(ci: i32) -> i32 {
    let rt = xc_rty(ci);
    let m = x86_mask_vec(ci, op(ci, 0), xc_nelts(rt));
    return xb_cast(ci, OP_SEXT, m, rt, "vpmovm2");
}

// upgradeAVX512MaskToSelect (name without "avx512.mask."): the replacement, or -1 when not one of these
fn x86_avx512_mask_to_select(name: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    let vw = xc_vbits(rt);
    let ew = xc_ebits(rt);
    var id: i64 = 0;
    if starts_with(name, "max.p") {
        if vw == 128 && ew == 32 { id = IID_x86_sse_max_ps; } else if vw == 128 && ew == 64 { id = IID_x86_sse2_max_pd; }
        else if vw == 256 && ew == 32 { id = IID_x86_avx_max_ps_256; } else if vw == 256 && ew == 64 { id = IID_x86_avx_max_pd_256; }
        else { fatal("Unexpected intrinsic"); }
    } else if starts_with(name, "min.p") {
        if vw == 128 && ew == 32 { id = IID_x86_sse_min_ps; } else if vw == 128 && ew == 64 { id = IID_x86_sse2_min_pd; }
        else if vw == 256 && ew == 32 { id = IID_x86_avx_min_ps_256; } else if vw == 256 && ew == 64 { id = IID_x86_avx_min_pd_256; }
        else { fatal("Unexpected intrinsic"); }
    } else if starts_with(name, "pshuf.b.") {
        id = xc_by_width(vw, IID_x86_ssse3_pshuf_b_128, IID_x86_avx2_pshuf_b, IID_x86_avx512_pshuf_b_512);
    } else if starts_with(name, "pmul.hr.sw.") {
        id = xc_by_width(vw, IID_x86_ssse3_pmul_hr_sw_128, IID_x86_avx2_pmul_hr_sw, IID_x86_avx512_pmul_hr_sw_512);
    } else if starts_with(name, "pmulh.w.") {
        id = xc_by_width(vw, IID_x86_sse2_pmulh_w, IID_x86_avx2_pmulh_w, IID_x86_avx512_pmulh_w_512);
    } else if starts_with(name, "pmulhu.w.") {
        id = xc_by_width(vw, IID_x86_sse2_pmulhu_w, IID_x86_avx2_pmulhu_w, IID_x86_avx512_pmulhu_w_512);
    } else if starts_with(name, "pmaddw.d.") {
        id = xc_by_width(vw, IID_x86_sse2_pmadd_wd, IID_x86_avx2_pmadd_wd, IID_x86_avx512_pmaddw_d_512);
    } else if starts_with(name, "pmaddubs.w.") {
        id = xc_by_width(vw, IID_x86_ssse3_pmadd_ub_sw_128, IID_x86_avx2_pmadd_ub_sw, IID_x86_avx512_pmaddubs_w_512);
    } else if starts_with(name, "packsswb.") {
        id = xc_by_width(vw, IID_x86_sse2_packsswb_128, IID_x86_avx2_packsswb, IID_x86_avx512_packsswb_512);
    } else if starts_with(name, "packssdw.") {
        id = xc_by_width(vw, IID_x86_sse2_packssdw_128, IID_x86_avx2_packssdw, IID_x86_avx512_packssdw_512);
    } else if starts_with(name, "packuswb.") {
        id = xc_by_width(vw, IID_x86_sse2_packuswb_128, IID_x86_avx2_packuswb, IID_x86_avx512_packuswb_512);
    } else if starts_with(name, "packusdw.") {
        id = xc_by_width(vw, IID_x86_sse41_packusdw, IID_x86_avx2_packusdw, IID_x86_avx512_packusdw_512);
    } else if starts_with(name, "vpermilvar.") {
        if vw == 128 && ew == 32 { id = IID_x86_avx_vpermilvar_ps; } else if vw == 128 && ew == 64 { id = IID_x86_avx_vpermilvar_pd; }
        else if vw == 256 && ew == 32 { id = IID_x86_avx_vpermilvar_ps_256; } else if vw == 256 && ew == 64 { id = IID_x86_avx_vpermilvar_pd_256; }
        else if vw == 512 && ew == 32 { id = IID_x86_avx512_vpermilvar_ps_512; } else if vw == 512 && ew == 64 { id = IID_x86_avx512_vpermilvar_pd_512; }
        else { fatal("Unexpected intrinsic"); }
    } else if name == "cvtpd2dq.256" { id = IID_x86_avx_cvt_pd2dq_256; }
    else if name == "cvtpd2ps.256" { id = IID_x86_avx_cvt_pd2_ps_256; }
    else if name == "cvttpd2dq.256" { id = IID_x86_avx_cvtt_pd2dq_256; }
    else if name == "cvttps2dq.128" { id = IID_x86_sse2_cvttps2dq; }
    else if name == "cvttps2dq.256" { id = IID_x86_avx_cvtt_ps2dq_256; }
    else if starts_with(name, "permvar.") {
        let fl = ty_is_fp(ty_scalar(rt));
        if vw == 256 && ew == 32 && fl { id = IID_x86_avx2_permps; } else if vw == 256 && ew == 32 { id = IID_x86_avx2_permd; }
        else if vw == 256 && ew == 64 && fl { id = IID_x86_avx512_permvar_df_256; } else if vw == 256 && ew == 64 { id = IID_x86_avx512_permvar_di_256; }
        else if vw == 512 && ew == 32 && fl { id = IID_x86_avx512_permvar_sf_512; } else if vw == 512 && ew == 32 { id = IID_x86_avx512_permvar_si_512; }
        else if vw == 512 && ew == 64 && fl { id = IID_x86_avx512_permvar_df_512; } else if vw == 512 && ew == 64 { id = IID_x86_avx512_permvar_di_512; }
        else if vw == 128 && ew == 16 { id = IID_x86_avx512_permvar_hi_128; } else if vw == 256 && ew == 16 { id = IID_x86_avx512_permvar_hi_256; }
        else if vw == 512 && ew == 16 { id = IID_x86_avx512_permvar_hi_512; } else if vw == 128 && ew == 8 { id = IID_x86_avx512_permvar_qi_128; }
        else if vw == 256 && ew == 8 { id = IID_x86_avx512_permvar_qi_256; } else if vw == 512 && ew == 8 { id = IID_x86_avx512_permvar_qi_512; }
        else { fatal("Unexpected intrinsic"); }
    } else if starts_with(name, "dbpsadbw.") {
        id = xc_by_width(vw, IID_x86_avx512_dbpsadbw_128, IID_x86_avx512_dbpsadbw_256, IID_x86_avx512_dbpsadbw_512);
    } else if starts_with(name, "pmultishift.qb.") {
        id = xc_by_width(vw, IID_x86_avx512_pmultishift_qb_128, IID_x86_avx512_pmultishift_qb_256, IID_x86_avx512_pmultishift_qb_512);
    } else if starts_with(name, "conflict.") {
        let c = name[9];
        if c == 'd' { id = xc_by_width(vw, IID_x86_avx512_conflict_d_128, IID_x86_avx512_conflict_d_256, IID_x86_avx512_conflict_d_512); }
        else if c == 'q' { id = xc_by_width(vw, IID_x86_avx512_conflict_q_128, IID_x86_avx512_conflict_q_256, IID_x86_avx512_conflict_q_512); }
        else { fatal("Unexpected intrinsic"); }
    } else if starts_with(name, "pavg.") {
        let c = name[5];
        if c == 'b' { id = xc_by_width(vw, IID_x86_sse2_pavg_b, IID_x86_avx2_pavg_b, IID_x86_avx512_pavg_b_512); }
        else if c == 'w' { id = xc_by_width(vw, IID_x86_sse2_pavg_w, IID_x86_avx2_pavg_w, IID_x86_avx512_pavg_w_512); }
        else { fatal("Unexpected intrinsic"); }
    } else { return -1; }
    let na = cb_nargs(ci);
    var args: i32[>..<] = [];
    for k in na - 2 { args.push(op(ci, k)); }
    let rep = xc_intrinsic(ci, id, [], args, "");
    return x86_select(ci, op(ci, na - 1), rep, op(ci, na - 2));
}
fn xc_by_width(vw: i64, a: i64, b: i64, c: i64) -> i64 {
    if vw == 128 { return a; }
    if vw == 256 { return b; }
    if vw == 512 { return c; }
    xc_fatal("Unexpected intrinsic");
    return 0;
}

// ---------------------------------------------------------------------------------------------
// upgradeX86IntrinsicCall (name without "llvm.x86."): the replacement value, or -1 (no replacement: the call is
// only erased)

fn xc_nontemporal(si: i32) {
    let node = md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, 1))], false);
    inst_set_md(si, md_kind_id("nontemporal"), node);
}

// reportFatalUsageErrorWithCI: the call (CI->print), then "LLVM ERROR: <reason>", exit 1
var xc_cur_ci: i32 = -1;
fn xc_fatal(reason: const u8[:]) {
    if xc_cur_ci >= 0 { vf_wv(xc_cur_ci); }
    write_stderr(errbuf);
    write_stderr(str("LLVM ERROR: ", reason, "\n"));
    exit(1);
}

fn upgrade_x86_call(name: const u8[:], ci: i32) -> i32 {
    xc_cur_ci = ci;
    let rt = xc_rty(ci);
    let na = cb_nargs(ci);
    var rep: i32 = -1;
    if starts_with(name, "sse4a.movnt.") {
        let a0 = op(ci, 0);
        let a1 = op(ci, 1);
        let ex = xc_named(xc_extract(ci, a1, 0), "extractelement");
        let si = xc_store(ci, ex, a0, 1);
        xc_nontemporal(si);
    } else if starts_with(name, "avx.movnt.") || starts_with(name, "avx512.storent.") {
        let a0 = op(ci, 0);
        let a1 = op(ci, 1);
        let si = xc_store(ci, a1, a0, xc_vbits(vals[a1].ty) / 8);
        xc_nontemporal(si);
    } else if name == "sse2.storel.dq" {
        let a0 = op(ci, 0);
        let a1 = op(ci, 1);
        let bc = xc_bitcast(ci, a1, ty_vector(T_I64, 2, false), "cast");
        let e = xc_extract(ci, bc, 0);
        xc_store(ci, e, a0, 1);
    } else if starts_with(name, "sse.storeu.") || starts_with(name, "sse2.storeu.") || starts_with(name, "avx.storeu.") {
        xc_store(ci, op(ci, 1), op(ci, 0), 1);
    } else if name == "avx512.mask.store.ss" {
        let m = xb_binop(ci, OP_AND, op(ci, 2), c_int(T_I8, 1));
        x86_masked_store(ci, op(ci, 0), op(ci, 1), m, false);
    } else if starts_with(name, "avx512.mask.store") {
        let aligned = name[17] != 'u';
        x86_masked_store(ci, op(ci, 0), op(ci, 1), op(ci, 2), aligned);
    } else if starts_with(name, "sse2.pcmp") || starts_with(name, "avx2.pcmp") {
        let eq = name[9] == 'e';
        rep = xc_icmp(ci, if eq { 32 } else { 38 }, op(ci, 0), op(ci, 1));
        rep = xb_cast(ci, OP_SEXT, rep, rt, "");
    } else if starts_with(name, "avx512.broadcastm") {
        var ext = T_I32;
        let t0 = vals[op(ci, 0)].ty;
        if ty_is_int(t0) && ty_bits(t0) == 8 { ext = T_I64; }
        let n = xc_vbits(rt) / ty_bits(ext);
        rep = xb_cast(ci, OP_ZEXT, op(ci, 0), ext, "");
        rep = xc_splat(ci, n, rep);
    } else if name == "sse.sqrt.ss" || name == "sse2.sqrt.sd" {
        let vec = op(ci, 0);
        var e0 = xc_extract(ci, vec, 0);
        e0 = xc_intrinsic(ci, IID_sqrt, [vals[e0].ty as i32], [e0], "");
        rep = xc_insert(ci, vec, e0, 0);
    } else if starts_with(name, "avx.sqrt.p") || starts_with(name, "sse2.sqrt.p") || starts_with(name, "sse.sqrt.p") {
        rep = xc_intrinsic(ci, IID_sqrt, [rt], [op(ci, 0)], "");
    } else if starts_with(name, "avx512.mask.sqrt.p") {
        if na == 4 && (vals[op(ci, 3)].kind != VK_CINT || cint_lo(op(ci, 3)) != 4) {
            let id = if name[18] == 's' { IID_x86_avx512_sqrt_ps_512 } else { IID_x86_avx512_sqrt_pd_512 };
            rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 3)], "");
        } else {
            rep = xc_intrinsic(ci, IID_sqrt, [rt], [op(ci, 0)], "");
        }
        rep = x86_select(ci, op(ci, 2), rep, op(ci, 1));
    } else if starts_with(name, "avx512.ptestm") || starts_with(name, "avx512.ptestnm") {
        let op0 = op(ci, 0);
        let op1 = op(ci, 1);
        let mask = op(ci, 2);
        rep = xb_binop(ci, OP_AND, op0, op1);
        let zero = c_null(vals[op0].ty);
        let pred = if starts_with(name, "avx512.ptestm") { 33 } else { 32 };
        rep = xc_icmp(ci, pred, rep, zero);
        rep = x86_mask_on_1bits(ci, rep, mask);
    } else if starts_with(name, "avx512.mask.pbroadcast") {
        let n = xc_nelts(vals[op(ci, 1)].ty);
        rep = xc_splat(ci, n, op(ci, 0));
        rep = x86_select(ci, op(ci, 2), rep, op(ci, 1));
    } else if starts_with(name, "avx512.kunpck") {
        let n = ty_bits(rt);
        var lhs = x86_mask_vec(ci, op(ci, 0), n);
        var rhs = x86_mask_vec(ci, op(ci, 1), n);
        var half: i32[>..<] = [];
        for i in n / 2 { half.push(i as i32); }
        var all: i32[>..<] = [];
        for i in n { all.push(i as i32); }
        lhs = xc_shuffle(ci, lhs, lhs, half, "");
        rhs = xc_shuffle(ci, rhs, rhs, half, "");
        rep = xc_shuffle(ci, rhs, lhs, all, "");
        rep = xc_bitcast(ci, rep, rt, "");
    } else if name == "avx512.kand.w" || name == "avx512.kandn.w" || name == "avx512.kor.w" || name == "avx512.kxor.w" || name == "avx512.kxnor.w" {
        var lhs = x86_mask_vec(ci, op(ci, 0), 16);
        let rhs = x86_mask_vec(ci, op(ci, 1), 16);
        if name == "avx512.kandn.w" || name == "avx512.kxnor.w" { lhs = xc_not(ci, lhs); }
        let o = if name == "avx512.kand.w" || name == "avx512.kandn.w" { OP_AND } else if name == "avx512.kor.w" { OP_OR } else { OP_XOR };
        rep = xb_binop(ci, o, lhs, rhs);
        rep = xc_bitcast(ci, rep, rt, "");
    } else if name == "avx512.knot.w" {
        rep = x86_mask_vec(ci, op(ci, 0), 16);
        rep = xc_not(ci, rep);
        rep = xc_bitcast(ci, rep, rt, "");
    } else if name == "avx512.kortestz.w" || name == "avx512.kortestc.w" {
        let lhs = x86_mask_vec(ci, op(ci, 0), 16);
        let rhs = x86_mask_vec(ci, op(ci, 1), 16);
        rep = xb_binop(ci, OP_OR, lhs, rhs);
        rep = xc_bitcast(ci, rep, ty_int(16), "");
        let c = if name[14] == 'c' { c_all_ones(ty_int(16)) } else { c_null(ty_int(16)) };
        rep = xc_icmp(ci, 32, rep, c);
        rep = xb_cast(ci, OP_ZEXT, rep, T_I32, "");
    } else if name == "sse.add.ss" || name == "sse2.add.sd" || name == "sse.sub.ss" || name == "sse2.sub.sd" ||
              name == "sse.mul.ss" || name == "sse2.mul.sd" || name == "sse.div.ss" || name == "sse2.div.sd" {
        let e0 = xb_extractelement(ci, op(ci, 0), c_int(T_I32, 0));
        let e1 = xb_extractelement(ci, op(ci, 1), c_int(T_I32, 0));
        var o = OP_FDIV;
        if find(name, ".add.") >= 0 { o = OP_FADD; } else if find(name, ".sub.") >= 0 { o = OP_FSUB; } else if find(name, ".mul.") >= 0 { o = OP_FMUL; }
        let r = xb_binop(ci, o, e0, e1);
        rep = xb_insertelement(ci, op(ci, 0), r, c_int(T_I32, 0));
    } else if starts_with(name, "avx512.mask.pcmp") {
        let eq = name[16] == 'e';
        rep = x86_masked_compare(ci, if eq { 0 } else { 6 }, true);
    } else {
        rep = upgrade_x86_call2(name, ci);
    }
    return rep;
}

fn upgrade_x86_call2(name: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    let na = cb_nargs(ci);
    var rep: i32 = -1;
    if starts_with(name, "avx512.mask.vpshufbitqmb.") {
        let vw = xc_vbits(vals[op(ci, 0)].ty);
        let id = xc_by_width(vw, IID_x86_avx512_vpshufbitqmb_128, IID_x86_avx512_vpshufbitqmb_256, IID_x86_avx512_vpshufbitqmb_512);
        rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1)], "");
        rep = x86_mask_on_1bits(ci, rep, op(ci, 2));
    } else if starts_with(name, "avx512.mask.fpclass.p") {
        let ot = vals[op(ci, 0)].ty as i32;
        let vw = xc_vbits(ot);
        let ew = xc_ebits(ot);
        var id: i64 = 0;
        if vw == 128 && ew == 32 { id = IID_x86_avx512_fpclass_ps_128; } else if vw == 256 && ew == 32 { id = IID_x86_avx512_fpclass_ps_256; }
        else if vw == 512 && ew == 32 { id = IID_x86_avx512_fpclass_ps_512; } else if vw == 128 && ew == 64 { id = IID_x86_avx512_fpclass_pd_128; }
        else if vw == 256 && ew == 64 { id = IID_x86_avx512_fpclass_pd_256; } else if vw == 512 && ew == 64 { id = IID_x86_avx512_fpclass_pd_512; }
        else { xc_fatal("Unexpected intrinsic"); }
        rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1)], "");
        rep = x86_mask_on_1bits(ci, rep, op(ci, 2));
    } else if starts_with(name, "avx512.cmp.p") {
        var args: i32[>..<] = [];
        for k in na { args.push(op(ci, k)); }
        let ot = vals[args[0]].ty as i32;
        let vw = xc_vbits(ot);
        let ew = xc_ebits(ot);
        var id: i64 = 0;
        if vw == 128 && ew == 32 { id = IID_x86_avx512_mask_cmp_ps_128; } else if vw == 256 && ew == 32 { id = IID_x86_avx512_mask_cmp_ps_256; }
        else if vw == 512 && ew == 32 { id = IID_x86_avx512_mask_cmp_ps_512; } else if vw == 128 && ew == 64 { id = IID_x86_avx512_mask_cmp_pd_128; }
        else if vw == 256 && ew == 64 { id = IID_x86_avx512_mask_cmp_pd_256; } else if vw == 512 && ew == 64 { id = IID_x86_avx512_mask_cmp_pd_512; }
        else { xc_fatal("Unexpected intrinsic"); }
        var mask = c_all_ones(rt);
        if vw == 512 { let t = mask; mask = args[args.len - 1]; args[args.len - 1] = t; }
        args.push(mask);
        rep = xc_intrinsic(ci, id, [], args, "");
    } else if starts_with(name, "avx512.mask.cmp.") {
        rep = x86_masked_compare(ci, cint_lo(op(ci, 2)) & 0xFFFFFFFF, true);
    } else if starts_with(name, "avx512.mask.ucmp.") {
        rep = x86_masked_compare(ci, cint_lo(op(ci, 2)) & 0xFFFFFFFF, false);
    } else if starts_with(name, "avx512.cvtb2mask.") || starts_with(name, "avx512.cvtw2mask.") ||
              starts_with(name, "avx512.cvtd2mask.") || starts_with(name, "avx512.cvtq2mask.") {
        let o = op(ci, 0);
        rep = xc_icmp(ci, 40, o, c_null(vals[o].ty));
        rep = x86_mask_on_1bits(ci, rep, -1);
    } else if name == "ssse3.pabs.b.128" || name == "ssse3.pabs.w.128" || name == "ssse3.pabs.d.128" ||
              starts_with(name, "avx2.pabs") || starts_with(name, "avx512.mask.pabs") {
        rep = x86_abs(ci);
    } else if name == "sse41.pmaxsb" || name == "sse2.pmaxs.w" || name == "sse41.pmaxsd" || starts_with(name, "avx2.pmaxs") || starts_with(name, "avx512.mask.pmaxs") {
        rep = x86_binary_intr(ci, "llvm.smax");
    } else if name == "sse2.pmaxu.b" || name == "sse41.pmaxuw" || name == "sse41.pmaxud" || starts_with(name, "avx2.pmaxu") || starts_with(name, "avx512.mask.pmaxu") {
        rep = x86_binary_intr(ci, "llvm.umax");
    } else if name == "sse41.pminsb" || name == "sse2.pmins.w" || name == "sse41.pminsd" || starts_with(name, "avx2.pmins") || starts_with(name, "avx512.mask.pmins") {
        rep = x86_binary_intr(ci, "llvm.smin");
    } else if name == "sse2.pminu.b" || name == "sse41.pminuw" || name == "sse41.pminud" || starts_with(name, "avx2.pminu") || starts_with(name, "avx512.mask.pminu") {
        rep = x86_binary_intr(ci, "llvm.umin");
    } else if name == "sse2.pmulu.dq" || name == "avx2.pmulu.dq" || name == "avx512.pmulu.dq.512" || starts_with(name, "avx512.mask.pmulu.dq.") {
        rep = x86_pmuldq(ci, false);
    } else if name == "sse41.pmuldq" || name == "avx2.pmul.dq" || name == "avx512.pmul.dq.512" || starts_with(name, "avx512.mask.pmul.dq.") {
        rep = x86_pmuldq(ci, true);
    } else if name == "sse.cvtsi2ss" || name == "sse2.cvtsi2sd" || name == "sse.cvtsi642ss" || name == "sse2.cvtsi642sd" {
        rep = xb_cast(ci, OP_SITOFP, op(ci, 1), ty_elem(rt), "");
        rep = xc_insert(ci, op(ci, 0), rep, 0);
    } else if name == "avx512.cvtusi2sd" {
        rep = xb_cast(ci, OP_UITOFP, op(ci, 1), ty_elem(rt), "");
        rep = xc_insert(ci, op(ci, 0), rep, 0);
    } else if name == "sse2.cvtss2sd" {
        rep = xc_extract(ci, op(ci, 1), 0);
        rep = xb_cast(ci, OP_FPEXT, rep, ty_elem(rt), "");
        rep = xc_insert(ci, op(ci, 0), rep, 0);
    } else if name == "sse2.cvtdq2pd" || name == "sse2.cvtdq2ps" || name == "avx.cvtdq2.pd.256" || name == "avx.cvtdq2.ps.256" ||
              starts_with(name, "avx512.mask.cvtdq2pd.") || starts_with(name, "avx512.mask.cvtudq2pd.") ||
              starts_with(name, "avx512.mask.cvtdq2ps.") || starts_with(name, "avx512.mask.cvtudq2ps.") ||
              starts_with(name, "avx512.mask.cvtqq2pd.") || starts_with(name, "avx512.mask.cvtuqq2pd.") ||
              name == "avx512.mask.cvtqq2ps.256" || name == "avx512.mask.cvtqq2ps.512" ||
              name == "avx512.mask.cvtuqq2ps.256" || name == "avx512.mask.cvtuqq2ps.512" || name == "sse2.cvtps2pd" ||
              name == "avx.cvt.ps2.pd.256" || name == "avx512.mask.cvtps2pd.128" || name == "avx512.mask.cvtps2pd.256" {
        let dt = rt;
        rep = op(ci, 0);
        let st = vals[rep].ty as i32;
        if xc_nelts(dt) < xc_nelts(st) { rep = xc_shuffle(ci, rep, rep, [0, 1], ""); }
        let ps2pd = ty_kind(ty_elem(st)) == TK_FLOAT;
        let uns = find(name, "cvtu") >= 0;
        if ps2pd { rep = xb_cast(ci, OP_FPEXT, rep, dt, "cvtps2pd"); }
        else if na == 4 && (vals[op(ci, 3)].kind != VK_CINT || cint_lo(op(ci, 3)) != 4) {
            let id = if uns { IID_x86_avx512_uitofp_round } else { IID_x86_avx512_sitofp_round };
            rep = xc_intrinsic(ci, id, [dt, st], [rep, op(ci, 3)], "");
        } else {
            rep = xb_cast(ci, if uns { OP_UITOFP } else { OP_SITOFP }, rep, dt, "cvt");
        }
        if na >= 3 { rep = x86_select(ci, op(ci, 2), rep, op(ci, 1)); }
    } else if starts_with(name, "avx512.mask.vcvtph2ps.") || starts_with(name, "vcvtph2ps.") {
        let dt = rt;
        rep = op(ci, 0);
        let st = vals[rep].ty as i32;
        let n = xc_nelts(dt);
        if n != xc_nelts(st) { rep = xc_shuffle(ci, rep, rep, [0, 1, 2, 3], ""); }
        rep = xc_bitcast(ci, rep, ty_vector(ty_simple(TK_HALF), n, false), "");
        rep = xb_cast(ci, OP_FPEXT, rep, dt, "cvtph2ps");
        if na >= 3 { rep = x86_select(ci, op(ci, 2), rep, op(ci, 1)); }
    } else if starts_with(name, "avx512.mask.load") {
        let aligned = name[16] != 'u';
        rep = x86_masked_load(ci, op(ci, 0), op(ci, 1), op(ci, 2), aligned);
    } else if starts_with(name, "avx512.mask.expand.load.") {
        let pt = vals[op(ci, 0)].ty as i32;
        let mv = x86_mask_vec(ci, op(ci, 2), xc_nelts(rt));
        rep = xc_intrinsic(ci, IID_masked_expandload, [rt, pt], [op(ci, 0), mv, op(ci, 1)], "");
    } else if starts_with(name, "avx512.mask.compress.store.") {
        let vt = vals[op(ci, 1)].ty as i32;
        let pt = vals[op(ci, 0)].ty as i32;
        let mv = x86_mask_vec(ci, op(ci, 2), xc_nelts(vt));
        rep = xc_intrinsic(ci, IID_masked_compressstore, [vt, pt], [op(ci, 1), op(ci, 0), mv], "");
    } else if starts_with(name, "avx512.mask.compress.") || starts_with(name, "avx512.mask.expand.") {
        let mv = x86_mask_vec(ci, op(ci, 2), xc_nelts(rt));
        let id = if name[12] == 'c' { IID_x86_avx512_mask_compress } else { IID_x86_avx512_mask_expand };
        rep = xc_intrinsic(ci, id, [rt], [op(ci, 0), op(ci, 1), mv], "");
    } else {
        rep = upgrade_x86_call3(name, ci);
    }
    return rep;
}

// CreateShuffleVector(V, Mask): the second operand is poison
fn xc_shuffle1(ci: i32, v: i32, mask: const i32[:]) -> i32 { xb_shuffle(ci, v, c_poison(vals[v].ty), mask) }

fn upgrade_x86_call3(name: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    let na = cb_nargs(ci);
    var rep: i32 = -1;
    if starts_with(name, "xop.vpcom") {
        var signed = false;
        if ends_with(name, "ub") || ends_with(name, "uw") || ends_with(name, "ud") || ends_with(name, "uq") { signed = false; }
        else if ends_with(name, "b") || ends_with(name, "w") || ends_with(name, "d") || ends_with(name, "q") { signed = true; }
        else { xc_fatal("Intrinsic has unknown suffix"); }
        var imm: u64 = 0;
        if na == 3 { imm = cint_lo(op(ci, 2)) & 0xFFFFFFFF; }
        else {
            let r = name[9..];
            if starts_with(r, "lt") { imm = 0; } else if starts_with(r, "le") { imm = 1; } else if starts_with(r, "gt") { imm = 2; }
            else if starts_with(r, "ge") { imm = 3; } else if starts_with(r, "eq") { imm = 4; } else if starts_with(r, "ne") { imm = 5; }
            else if starts_with(r, "false") { imm = 6; } else if starts_with(r, "true") { imm = 7; }
            else { xc_fatal("Unknown condition"); }
        }
        rep = x86_vpcom(ci, imm, signed);
    } else if starts_with(name, "xop.vpcmov") {
        let sel = op(ci, 2);
        let nsel = xc_not(ci, sel);
        let s0 = xb_binop(ci, OP_AND, op(ci, 0), sel);
        let s1 = xb_binop(ci, OP_AND, op(ci, 1), nsel);
        rep = xb_binop(ci, OP_OR, s0, s1);
    } else if starts_with(name, "xop.vprot") || starts_with(name, "avx512.prol") || starts_with(name, "avx512.mask.prol") {
        rep = x86_rotate(ci, false);
    } else if starts_with(name, "avx512.pror") || starts_with(name, "avx512.mask.pror") {
        rep = x86_rotate(ci, true);
    } else if starts_with(name, "avx512.vpshld.") || starts_with(name, "avx512.mask.vpshld") || starts_with(name, "avx512.maskz.vpshld") {
        rep = x86_concat_shift(ci, false, name[11] == 'z');
    } else if starts_with(name, "avx512.vpshrd.") || starts_with(name, "avx512.mask.vpshrd") || starts_with(name, "avx512.maskz.vpshrd") {
        rep = x86_concat_shift(ci, true, name[11] == 'z');
    } else if name == "sse42.crc32.64.8" {
        let t0 = xb_cast(ci, OP_TRUNC, op(ci, 0), T_I32, "");
        rep = xc_intrinsic(ci, IID_x86_sse42_crc32_32_8, [], [t0, op(ci, 1)], "");
        rep = xb_cast(ci, OP_ZEXT, rep, rt, "");
    } else if starts_with(name, "avx.vbroadcast.s") || starts_with(name, "avx512.vbroadcast.s") {
        let et = ty_elem(rt);
        let n = xc_nelts(rt);
        let ld = xc_load(ci, et, op(ci, 0), dl_align(et, true));
        rep = c_poison(rt);
        for i in n { rep = xb_insertelement(ci, rep, ld, c_int(T_I32, i)); }
    } else if starts_with(name, "sse41.pmovsx") || starts_with(name, "sse41.pmovzx") || starts_with(name, "avx2.pmovsx") ||
              starts_with(name, "avx2.pmovzx") || starts_with(name, "avx512.mask.pmovsx") || starts_with(name, "avx512.mask.pmovzx") {
        let n = xc_nelts(rt);
        var m: i32[>..<] = [];
        for i in n { m.push(i as i32); }
        let sv = xc_shuffle1(ci, op(ci, 0), m);
        let sext = find(name, "pmovsx") >= 0;
        rep = xb_cast(ci, if sext { OP_SEXT } else { OP_ZEXT }, sv, rt, "");
        if na == 3 { rep = x86_select(ci, op(ci, 2), rep, op(ci, 1)); }
    } else if name == "avx512.mask.pmov.qd.256" || name == "avx512.mask.pmov.qd.512" || name == "avx512.mask.pmov.wb.256" || name == "avx512.mask.pmov.wb.512" {
        let ty = vals[op(ci, 1)].ty as i32;
        rep = xb_cast(ci, OP_TRUNC, op(ci, 0), ty, "");
        rep = x86_select(ci, op(ci, 2), rep, op(ci, 1));
    } else if starts_with(name, "avx.vbroadcastf128") || name == "avx2.vbroadcasti128" {
        let et = ty_elem(rt);
        let ns = 128 / ty_scalar_bits(et);
        let vt = ty_vector(et, ns, false);
        let ld = xc_load(ci, vt, op(ci, 0), 1);
        if ns == 2 { rep = xc_shuffle1(ci, ld, [0, 1, 0, 1]); }
        else { rep = xc_shuffle1(ci, ld, [0, 1, 2, 3, 0, 1, 2, 3]); }
    } else if starts_with(name, "avx512.mask.shuf.i") || starts_with(name, "avx512.mask.shuf.f") {
        let imm = cint_lo(op(ci, 2)) & 0xFFFFFFFF;
        let nl = xc_vbits(rt) / 128;
        let nel = 128 / xc_ebits(rt);
        let cbm = (nl - 1) as u64;
        let ncb = (nl / 2) as u64;
        var m: i32[>..<] = [];
        for l in nl {
            var lm = (imm >> ((l as u64) * ncb)) & cbm;
            if l >= nl / 2 { lm += nl as u64; }
            for i in nel { m.push(((lm as! i64) * nel + i) as i32); }
        }
        rep = xb_shuffle(ci, op(ci, 0), op(ci, 1), m);
        rep = x86_select(ci, op(ci, 4), rep, op(ci, 3));
    } else if starts_with(name, "avx512.mask.broadcastf") || starts_with(name, "avx512.mask.broadcasti") {
        let ns = xc_nelts(vals[op(ci, 0)].ty);
        let nd = xc_nelts(rt);
        var m: i32[>..<] = [];
        for i in nd { m.push((i % ns) as i32); }
        rep = xb_shuffle(ci, op(ci, 0), op(ci, 0), m);
        rep = x86_select(ci, op(ci, 2), rep, op(ci, 1));
    } else if starts_with(name, "avx2.pbroadcast") || starts_with(name, "avx2.vbroadcast") || starts_with(name, "avx512.pbroadcast") || starts_with(name, "avx512.mask.broadcast.s") {
        let n = xc_nelts(rt);
        var m: i32[>..<] = [];
        for i in n { m.push(0); }
        rep = xc_shuffle1(ci, op(ci, 0), m);
        if na == 3 { rep = x86_select(ci, op(ci, 2), rep, op(ci, 1)); }
    } else if starts_with(name, "sse2.padds.") || starts_with(name, "avx2.padds.") || starts_with(name, "avx512.padds.") || starts_with(name, "avx512.mask.padds.") {
        rep = x86_binary_intr(ci, "llvm.sadd.sat");
    } else if starts_with(name, "sse2.psubs.") || starts_with(name, "avx2.psubs.") || starts_with(name, "avx512.psubs.") || starts_with(name, "avx512.mask.psubs.") {
        rep = x86_binary_intr(ci, "llvm.ssub.sat");
    } else if starts_with(name, "sse2.paddus.") || starts_with(name, "avx2.paddus.") || starts_with(name, "avx512.mask.paddus.") {
        rep = x86_binary_intr(ci, "llvm.uadd.sat");
    } else if starts_with(name, "sse2.psubus.") || starts_with(name, "avx2.psubus.") || starts_with(name, "avx512.mask.psubus.") {
        rep = x86_binary_intr(ci, "llvm.usub.sat");
    } else if starts_with(name, "avx512.mask.palignr.") {
        rep = x86_align(ci, op(ci, 0), op(ci, 1), op(ci, 2), op(ci, 3), op(ci, 4), false);
    } else if starts_with(name, "avx512.mask.valign.") {
        rep = x86_align(ci, op(ci, 0), op(ci, 1), op(ci, 2), op(ci, 3), op(ci, 4), true);
    } else if name == "sse2.psll.dq" || name == "avx2.psll.dq" {
        rep = x86_pslldq(ci, op(ci, 0), (cint_lo(op(ci, 1)) & 0xFFFFFFFF) / 8);
    } else if name == "sse2.psrl.dq" || name == "avx2.psrl.dq" {
        rep = x86_psrldq(ci, op(ci, 0), (cint_lo(op(ci, 1)) & 0xFFFFFFFF) / 8);
    } else if name == "sse2.psll.dq.bs" || name == "avx2.psll.dq.bs" || name == "avx512.psll.dq.512" {
        rep = x86_pslldq(ci, op(ci, 0), cint_lo(op(ci, 1)) & 0xFFFFFFFF);
    } else if name == "sse2.psrl.dq.bs" || name == "avx2.psrl.dq.bs" || name == "avx512.psrl.dq.512" {
        rep = x86_psrldq(ci, op(ci, 0), cint_lo(op(ci, 1)) & 0xFFFFFFFF);
    } else {
        rep = upgrade_x86_call4(name, ci);
    }
    return rep;
}

fn xc_imm(ci: i32, k: i64) -> u64 { cint_lo(op(ci, k)) & 0xFFFFFFFF }

fn upgrade_x86_call4(name: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    let na = cb_nargs(ci);
    var rep: i32 = -1;
    if name == "sse41.pblendw" || starts_with(name, "sse41.blendp") || starts_with(name, "avx.blend.p") || name == "avx2.pblendw" || starts_with(name, "avx2.pblendd.") {
        let imm = xc_imm(ci, 2);
        let n = xc_nelts(rt);
        var m: i32[>..<] = [];
        for i in n { m.push(if ((imm >> ((i % 8) as u64)) & 1) != 0 { (i + n) as i32 } else { i as i32 }); }
        rep = xb_shuffle(ci, op(ci, 0), op(ci, 1), m);
    } else if starts_with(name, "avx.vinsertf128.") || name == "avx2.vinserti128" || starts_with(name, "avx512.mask.insert") {
        let op0 = op(ci, 0);
        let op1 = op(ci, 1);
        var imm = xc_imm(ci, 2);
        let dn = xc_nelts(rt);
        let sn = xc_nelts(vals[op1].ty);
        let scale = dn / sn;
        imm = imm % (scale as u64);
        var m: i32[>..<] = [];
        for i in sn { m.push(i as i32); }
        for i in sn..dn { m.push(sn as i32); }
        rep = xc_shuffle1(ci, op1, m);
        for i in dn { m[i] = i as i32; }
        for i in sn { m[i + (imm as! i64) * sn] = (i + dn) as i32; }
        rep = xb_shuffle(ci, op0, rep, m);
        if na == 5 { rep = x86_select(ci, op(ci, 4), rep, op(ci, 3)); }
    } else if starts_with(name, "avx.vextractf128.") || name == "avx2.vextracti128" || starts_with(name, "avx512.mask.vextract") {
        let op0 = op(ci, 0);
        var imm = xc_imm(ci, 1);
        let dn = xc_nelts(rt);
        let sn = xc_nelts(vals[op0].ty);
        imm = imm % ((sn / dn) as u64);
        var m: i32[>..<] = [];
        for i in dn { m.push((i + (imm as! i64) * dn) as i32); }
        rep = xb_shuffle(ci, op0, op0, m);
        if na == 4 { rep = x86_select(ci, op(ci, 3), rep, op(ci, 2)); }
    } else if starts_with(name, "avx512.mask.perm.df.") || starts_with(name, "avx512.mask.perm.di.") {
        let op0 = op(ci, 0);
        let imm = xc_imm(ci, 1);
        let n = xc_nelts(rt);
        var m: i32[>..<] = [];
        for i in n { m.push(((i & ~3) + ((imm >> (2 * (i & 3)) as u64) & 3) as! i64) as i32); }
        rep = xb_shuffle(ci, op0, op0, m);
        if na == 4 { rep = x86_select(ci, op(ci, 3), rep, op(ci, 2)); }
    } else if starts_with(name, "avx.vperm2f128.") || name == "avx2.vperm2i128" {
        let imm = cint_lo(op(ci, 2)) & 0xFF;
        let n = xc_nelts(rt);
        let half = n / 2;
        var v0 = if (imm & 2) != 0 { op(ci, 1) } else { op(ci, 0) };
        var v1 = if (imm & 0x20) != 0 { op(ci, 1) } else { op(ci, 0) };
        // ConstantAggregateZero::get
        if (imm & 8) != 0 { v0 = c_simple(VK_AGGZERO, rt); }
        if (imm & 0x80) != 0 { v1 = c_simple(VK_AGGZERO, rt); }
        var m: i32[>..<] = [];
        var st = if (imm & 1) != 0 { half } else { 0 };
        for i in half { m.push((st + i) as i32); }
        st = if (imm & 0x10) != 0 { half } else { 0 };
        for i in half { m.push((n + st + i) as i32); }
        rep = xb_shuffle(ci, v0, v1, m);
    } else if starts_with(name, "avx.vpermil.") || name == "sse2.pshuf.d" || starts_with(name, "avx512.mask.vpermil.p") || starts_with(name, "avx512.mask.pshuf.d.") {
        let op0 = op(ci, 0);
        let imm = xc_imm(ci, 1);
        let n = xc_nelts(rt);
        let isz = 64 / xc_ebits(rt);
        let imask = (1 << isz) - 1;
        var m: i32[>..<] = [];
        for i in n { let sh = ((i * isz) % 8) as u64; let bits = ((imm >> sh) as! i64) & imask; m.push((bits | (i & ~imask)) as i32); }
        rep = xb_shuffle(ci, op0, op0, m);
        if na == 4 { rep = x86_select(ci, op(ci, 3), rep, op(ci, 2)); }
    } else if name == "sse2.pshufl.w" || starts_with(name, "avx512.mask.pshufl.w.") {
        let op0 = op(ci, 0);
        let imm = xc_imm(ci, 1);
        let n = xc_nelts(rt);
        if name == "sse2.pshufl.w" && n % 8 != 0 { xc_fatal("Intrinsic has invalid signature"); }
        var m: i32[>..<] = [];
        m.resize(n, 0);
        var l: i64 = 0;
        while l < n {
            for i in 4 { m[i + l] = ((((imm >> (2 * i) as u64) & 3) as! i64) + l) as i32; }
            for i in 4..8 { m[i + l] = (i + l) as i32; }
            l += 8;
        }
        rep = xb_shuffle(ci, op0, op0, m);
        if na == 4 { rep = x86_select(ci, op(ci, 3), rep, op(ci, 2)); }
    } else if name == "sse2.pshufh.w" || starts_with(name, "avx512.mask.pshufh.w.") {
        let op0 = op(ci, 0);
        let imm = xc_imm(ci, 1);
        let n = xc_nelts(rt);
        if name == "sse2.pshufh.w" && n % 8 != 0 { xc_fatal("Intrinsic has invalid signature"); }
        var m: i32[>..<] = [];
        m.resize(n, 0);
        var l: i64 = 0;
        while l < n {
            for i in 4 { m[i + l] = (i + l) as i32; }
            for i in 4 { m[i + l + 4] = ((((imm >> (2 * i) as u64) & 3) as! i64) + 4 + l) as i32; }
            l += 8;
        }
        rep = xb_shuffle(ci, op0, op0, m);
        if na == 4 { rep = x86_select(ci, op(ci, 3), rep, op(ci, 2)); }
    } else if starts_with(name, "avx512.mask.shuf.p") {
        let imm = xc_imm(ci, 2);
        let n = xc_nelts(rt);
        let nle = 128 / xc_ebits(rt);
        let hle = nle / 2;
        var m: i32[>..<] = [];
        for i in n {
            var x = i - (i % nle);
            if (i % nle) >= hle { x += n; }
            x += ((imm >> (((i * hle) % 8) as u64)) as! i64) & ((1 << hle) - 1);
            m.push(x as i32);
        }
        rep = xb_shuffle(ci, op(ci, 0), op(ci, 1), m);
        rep = x86_select(ci, op(ci, 4), rep, op(ci, 3));
    } else {
        rep = upgrade_x86_call5(name, ci);
    }
    return rep;
}

// VectorType::getInteger
fn xc_int_vec(t: i32) -> i32 { ty_vector(ty_int(xc_ebits(t)), xc_nelts(t), types[t].kind == TK_SVEC) }

fn upgrade_x86_call5(name: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    var rep: i32 = -1;
    if starts_with(name, "avx512.mask.movddup") || starts_with(name, "avx512.mask.movshdup") || starts_with(name, "avx512.mask.movsldup") {
        let op0 = op(ci, 0);
        let n = xc_nelts(rt);
        let nle = 128 / xc_ebits(rt);
        let off: i64 = if starts_with(name, "avx512.mask.movshdup.") { 1 } else { 0 };
        var m: i32[>..<] = [];
        m.resize(n, 0);
        var l: i64 = 0;
        while l < n {
            var i: i64 = 0;
            while i < nle { m[i + l] = (i + l + off) as i32; m[i + l + 1] = (i + l + off) as i32; i += 2; }
            l += nle;
        }
        rep = xb_shuffle(ci, op0, op0, m);
        rep = x86_select(ci, op(ci, 2), rep, op(ci, 1));
    } else if starts_with(name, "avx512.mask.punpckl") || starts_with(name, "avx512.mask.unpckl.") ||
              starts_with(name, "avx512.mask.punpckh") || starts_with(name, "avx512.mask.unpckh.") {
        let hi = starts_with(name, "avx512.mask.punpckh") || starts_with(name, "avx512.mask.unpckh.");
        let n = xc_nelts(rt);
        let nle = 128 / xc_ebits(rt);
        var m: i32[>..<] = [];
        m.resize(n, 0);
        var l: i64 = 0;
        while l < n {
            for i in nle { m[i + l] = ((if hi { nle / 2 } else { 0 }) + l + (i / 2) + n * (i % 2)) as i32; }
            l += nle;
        }
        rep = xb_shuffle(ci, op(ci, 0), op(ci, 1), m);
        rep = x86_select(ci, op(ci, 3), rep, op(ci, 2));
    } else if starts_with(name, "avx512.mask.and.") || starts_with(name, "avx512.mask.pand.") ||
              starts_with(name, "avx512.mask.andn.") || starts_with(name, "avx512.mask.pandn.") ||
              starts_with(name, "avx512.mask.or.") || starts_with(name, "avx512.mask.por.") ||
              starts_with(name, "avx512.mask.xor.") || starts_with(name, "avx512.mask.pxor.") {
        let it = xc_int_vec(rt);
        let andn = starts_with(name, "avx512.mask.andn.") || starts_with(name, "avx512.mask.pandn.");
        if andn {
            rep = xc_not(ci, xc_bitcast(ci, op(ci, 0), it, ""));
            rep = xb_binop(ci, OP_AND, rep, xc_bitcast(ci, op(ci, 1), it, ""));
        } else {
            let o = if starts_with(name, "avx512.mask.and.") || starts_with(name, "avx512.mask.pand.") { OP_AND }
                    else if starts_with(name, "avx512.mask.or.") || starts_with(name, "avx512.mask.por.") { OP_OR } else { OP_XOR };
            let a = xc_bitcast(ci, op(ci, 0), it, "");
            let b = xc_bitcast(ci, op(ci, 1), it, "");
            rep = xb_binop(ci, o, a, b);
        }
        rep = xc_bitcast(ci, rep, rt, "");
        rep = x86_select(ci, op(ci, 3), rep, op(ci, 2));
    } else if starts_with(name, "avx512.mask.padd.") || starts_with(name, "avx512.mask.psub.") || starts_with(name, "avx512.mask.pmull.") {
        let o = if starts_with(name, "avx512.mask.padd.") { OP_ADD } else if starts_with(name, "avx512.mask.psub.") { OP_SUB } else { OP_MUL };
        rep = xb_binop(ci, o, op(ci, 0), op(ci, 1));
        rep = x86_select(ci, op(ci, 3), rep, op(ci, 2));
    } else if starts_with(name, "avx512.mask.add.p") || starts_with(name, "avx512.mask.div.p") || starts_with(name, "avx512.mask.mul.p") || starts_with(name, "avx512.mask.sub.p") {
        let k = name[12];
        if ends_with(name, ".512") {
            let ps = name[17] == 's';
            var id: i64 = 0;
            if k == 'a' { id = if ps { IID_x86_avx512_add_ps_512 } else { IID_x86_avx512_add_pd_512 }; }
            else if k == 'd' { id = if ps { IID_x86_avx512_div_ps_512 } else { IID_x86_avx512_div_pd_512 }; }
            else if k == 'm' { id = if ps { IID_x86_avx512_mul_ps_512 } else { IID_x86_avx512_mul_pd_512 }; }
            else { id = if ps { IID_x86_avx512_sub_ps_512 } else { IID_x86_avx512_sub_pd_512 }; }
            rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1), op(ci, 4)], "");
        } else {
            let o = if k == 'a' { OP_FADD } else if k == 'd' { OP_FDIV } else if k == 'm' { OP_FMUL } else { OP_FSUB };
            rep = xb_binop(ci, o, op(ci, 0), op(ci, 1));
        }
        rep = x86_select(ci, op(ci, 3), rep, op(ci, 2));
    } else if (starts_with(name, "avx512.mask.max.p") || starts_with(name, "avx512.mask.min.p")) && name.len > 18 && name[18..] == ".512" {
        let dbl = name[17] == 'd';
        let mn = name[13] == 'i';
        let id = if mn { if dbl { IID_x86_avx512_min_pd_512 } else { IID_x86_avx512_min_ps_512 } } else { if dbl { IID_x86_avx512_max_pd_512 } else { IID_x86_avx512_max_ps_512 } };
        rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1), op(ci, 4)], "");
        rep = x86_select(ci, op(ci, 3), rep, op(ci, 2));
    } else if starts_with(name, "avx512.mask.lzcnt.") {
        let f0 = c_int(T_I1, 0);
        rep = xc_intrinsic(ci, IID_ctlz, [rt], [op(ci, 0), f0], "");
        rep = x86_select(ci, op(ci, 2), rep, op(ci, 1));
    } else {
        rep = upgrade_x86_call6(name, ci);
    }
    return rep;
}

fn xc_nc(s: const u8[:], i: i64) -> u8 { if i < s.len { s[i] } else { 0 } }

// the avx512.mask.psll / psrl / psra cases: kind 0 = shl, 1 = lshr, 2 = ashr
fn x86_mask_shift_id(name: const u8[:], kind: i64) -> i64 {
    let imm = xc_nc(name, 16) == 'i' || (name.len > 18 && name[18] == 'i');
    let var_ = xc_nc(name, 16) == 'v';
    let sz = if xc_nc(name, 16) == '.' { xc_nc(name, 17) } else if xc_nc(name, 17) == '.' { xc_nc(name, 18) } else if xc_nc(name, 18) == '.' { xc_nc(name, 19) } else { xc_nc(name, 20) };
    let c17 = xc_nc(name, 17);
    let c18 = xc_nc(name, 18);
    if var_ && c17 != '.' {
        if kind == 0 {
            if sz == 'd' && c17 == '2' { return IID_x86_avx2_psllv_q; }
            if sz == 'd' && c17 == '4' { return IID_x86_avx2_psllv_q_256; }
            if sz == 's' && c17 == '4' { return IID_x86_avx2_psllv_d; }
            if sz == 's' && c17 == '8' { return IID_x86_avx2_psllv_d_256; }
            if sz == 'h' && c17 == '8' { return IID_x86_avx512_psllv_w_128; }
            if sz == 'h' && c17 == '1' { return IID_x86_avx512_psllv_w_256; }
            if c17 == '3' && c18 == '2' { return IID_x86_avx512_psllv_w_512; }
        } else if kind == 1 {
            if sz == 'd' && c17 == '2' { return IID_x86_avx2_psrlv_q; }
            if sz == 'd' && c17 == '4' { return IID_x86_avx2_psrlv_q_256; }
            if sz == 's' && c17 == '4' { return IID_x86_avx2_psrlv_d; }
            if sz == 's' && c17 == '8' { return IID_x86_avx2_psrlv_d_256; }
            if sz == 'h' && c17 == '8' { return IID_x86_avx512_psrlv_w_128; }
            if sz == 'h' && c17 == '1' { return IID_x86_avx512_psrlv_w_256; }
            if c17 == '3' && c18 == '2' { return IID_x86_avx512_psrlv_w_512; }
        } else {
            if sz == 's' && c17 == '4' { return IID_x86_avx2_psrav_d; }
            if sz == 's' && c17 == '8' { return IID_x86_avx2_psrav_d_256; }
            if sz == 'h' && c17 == '8' { return IID_x86_avx512_psrav_w_128; }
            if sz == 'h' && c17 == '1' { return IID_x86_avx512_psrav_w_256; }
            if c17 == '3' && c18 == '2' { return IID_x86_avx512_psrav_w_512; }
        }
        xc_fatal("Intrinsic has unexpected size");
    } else if ends_with(name, ".128") {
        if kind == 0 {
            if sz == 'd' { return if imm { IID_x86_sse2_pslli_d } else { IID_x86_sse2_psll_d }; }
            if sz == 'q' { return if imm { IID_x86_sse2_pslli_q } else { IID_x86_sse2_psll_q }; }
            if sz == 'w' { return if imm { IID_x86_sse2_pslli_w } else { IID_x86_sse2_psll_w }; }
        } else if kind == 1 {
            if sz == 'd' { return if imm { IID_x86_sse2_psrli_d } else { IID_x86_sse2_psrl_d }; }
            if sz == 'q' { return if imm { IID_x86_sse2_psrli_q } else { IID_x86_sse2_psrl_q }; }
            if sz == 'w' { return if imm { IID_x86_sse2_psrli_w } else { IID_x86_sse2_psrl_w }; }
        } else {
            if sz == 'd' { return if imm { IID_x86_sse2_psrai_d } else { IID_x86_sse2_psra_d }; }
            if sz == 'q' { return if imm { IID_x86_avx512_psrai_q_128 } else if var_ { IID_x86_avx512_psrav_q_128 } else { IID_x86_avx512_psra_q_128 }; }
            if sz == 'w' { return if imm { IID_x86_sse2_psrai_w } else { IID_x86_sse2_psra_w }; }
        }
        xc_fatal("Intrinsic has unexpected size");
    } else if ends_with(name, ".256") {
        if kind == 0 {
            if sz == 'd' { return if imm { IID_x86_avx2_pslli_d } else { IID_x86_avx2_psll_d }; }
            if sz == 'q' { return if imm { IID_x86_avx2_pslli_q } else { IID_x86_avx2_psll_q }; }
            if sz == 'w' { return if imm { IID_x86_avx2_pslli_w } else { IID_x86_avx2_psll_w }; }
        } else if kind == 1 {
            if sz == 'd' { return if imm { IID_x86_avx2_psrli_d } else { IID_x86_avx2_psrl_d }; }
            if sz == 'q' { return if imm { IID_x86_avx2_psrli_q } else { IID_x86_avx2_psrl_q }; }
            if sz == 'w' { return if imm { IID_x86_avx2_psrli_w } else { IID_x86_avx2_psrl_w }; }
        } else {
            if sz == 'd' { return if imm { IID_x86_avx2_psrai_d } else { IID_x86_avx2_psra_d }; }
            if sz == 'q' { return if imm { IID_x86_avx512_psrai_q_256 } else if var_ { IID_x86_avx512_psrav_q_256 } else { IID_x86_avx512_psra_q_256 }; }
            if sz == 'w' { return if imm { IID_x86_avx2_psrai_w } else { IID_x86_avx2_psra_w }; }
        }
        xc_fatal("Intrinsic has unexpected size");
    } else {
        if kind == 0 {
            if sz == 'd' { return if imm { IID_x86_avx512_pslli_d_512 } else if var_ { IID_x86_avx512_psllv_d_512 } else { IID_x86_avx512_psll_d_512 }; }
            if sz == 'q' { return if imm { IID_x86_avx512_pslli_q_512 } else if var_ { IID_x86_avx512_psllv_q_512 } else { IID_x86_avx512_psll_q_512 }; }
            if sz == 'w' { return if imm { IID_x86_avx512_pslli_w_512 } else { IID_x86_avx512_psll_w_512 }; }
        } else if kind == 1 {
            if sz == 'd' { return if imm { IID_x86_avx512_psrli_d_512 } else if var_ { IID_x86_avx512_psrlv_d_512 } else { IID_x86_avx512_psrl_d_512 }; }
            if sz == 'q' { return if imm { IID_x86_avx512_psrli_q_512 } else if var_ { IID_x86_avx512_psrlv_q_512 } else { IID_x86_avx512_psrl_q_512 }; }
            if sz == 'w' { return if imm { IID_x86_avx512_psrli_w_512 } else { IID_x86_avx512_psrl_w_512 }; }
        } else {
            if sz == 'd' { return if imm { IID_x86_avx512_psrai_d_512 } else if var_ { IID_x86_avx512_psrav_d_512 } else { IID_x86_avx512_psra_d_512 }; }
            if sz == 'q' { return if imm { IID_x86_avx512_psrai_q_512 } else if var_ { IID_x86_avx512_psrav_q_512 } else { IID_x86_avx512_psra_q_512 }; }
            if sz == 'w' { return if imm { IID_x86_avx512_psrai_w_512 } else { IID_x86_avx512_psra_w_512 }; }
        }
        xc_fatal("Intrinsic has unexpected size");
    }
    return 0;
}

fn upgrade_x86_call6(name: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    var rep: i32 = -1;
    if starts_with(name, "avx512.mask.psll") {
        rep = x86_masked_shift(ci, x86_mask_shift_id(name, 0));
    } else if starts_with(name, "avx512.mask.psrl") {
        rep = x86_masked_shift(ci, x86_mask_shift_id(name, 1));
    } else if starts_with(name, "avx512.mask.psra") {
        rep = x86_masked_shift(ci, x86_mask_shift_id(name, 2));
    } else if starts_with(name, "avx512.mask.move.s") {
        rep = x86_masked_move(ci);
    } else if starts_with(name, "avx512.cvtmask2") {
        rep = x86_mask_to_int(ci);
    } else if ends_with(name, ".movntdqa") {
        let li = xc_load(ci, rt, op(ci, 0), xc_vbits(rt) / 8);
        xc_nontemporal(li);
        rep = li;
    } else {
        rep = upgrade_x86_call7(name, ci);
    }
    return rep;
}

fn xc_fma(ci: i32, a: i32, b: i32, c: i32) -> i32 { xc_intrinsic(ci, IID_fma, [vals[a].ty as i32], [a, b, c], "") }
fn xc_rounding_not_4(ci: i32, k: i64) -> bool { let v = op(ci, k); vals[v].kind != VK_CINT || cint_lo(v) != 4 }

fn upgrade_x86_call7(name0: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    let na = cb_nargs(ci);
    var rep: i32 = -1;
    let name = name0;
    if starts_with(name, "fma.vfmadd.") || starts_with(name, "fma.vfmsub.") || starts_with(name, "fma.vfnmadd.") || starts_with(name, "fma.vfnmsub.") {
        let negmul = name[6] == 'n';
        let negacc = if negmul { name[8] == 's' } else { name[7] == 's' };
        let scalar = if negmul { name[12] == 's' } else { name[11] == 's' };
        var o0 = op(ci, 0);
        var o1 = op(ci, 1);
        var o2 = op(ci, 2);
        if scalar { o0 = xc_extract(ci, o0, 0); o1 = xc_extract(ci, o1, 0); o2 = xc_extract(ci, o2, 0); }
        if negmul && !scalar { o0 = xc_fneg(ci, o0); }
        if negmul && scalar { o1 = xc_fneg(ci, o1); }
        if negacc { o2 = xc_fneg(ci, o2); }
        rep = xc_intrinsic(ci, IID_fma, [vals[o0].ty as i32], [o0, o1, o2], "");
        if scalar { rep = xc_insert(ci, op(ci, 0), rep, 0); }
    } else if starts_with(name, "fma4.vfmadd.s") {
        let o0 = xc_extract(ci, op(ci, 0), 0);
        let o1 = xc_extract(ci, op(ci, 1), 0);
        let o2 = xc_extract(ci, op(ci, 2), 0);
        rep = xc_intrinsic(ci, IID_fma, [vals[o0].ty as i32], [o0, o1, o2], "");
        rep = xc_insert(ci, c_null(rt), rep, 0);
    } else if starts_with(name, "avx512.mask.vfmadd.s") || starts_with(name, "avx512.maskz.vfmadd.s") || starts_with(name, "avx512.mask3.vfmadd.s") ||
              starts_with(name, "avx512.mask3.vfmsub.s") || starts_with(name, "avx512.mask3.vfnmsub.s") {
        let m3 = name[11] == '3';
        let mz = name[11] == 'z';
        let n = name[(if m3 || mz { 13 } else { 12 })..];
        let negmul = n[2] == 'n';
        let negacc = if negmul { n[4] == 's' } else { n[3] == 's' };
        var a = op(ci, 0);
        var b = op(ci, 1);
        var c = op(ci, 2);
        if negmul && (m3 || mz) { a = xc_fneg(ci, a); }
        if negmul && !(m3 || mz) { b = xc_fneg(ci, b); }
        if negacc { c = xc_fneg(ci, c); }
        a = xc_extract(ci, a, 0);
        b = xc_extract(ci, b, 0);
        c = xc_extract(ci, c, 0);
        if xc_rounding_not_4(ci, 4) {
            let id = if n[n.len - 1] == 'd' { IID_x86_avx512_vfmadd_f64 } else { IID_x86_avx512_vfmadd_f32 };
            rep = xc_intrinsic(ci, id, [], [a, b, c, op(ci, 4)], "");
        } else {
            rep = xc_fma(ci, a, b, c);
        }
        var pt = if mz { c_null(vals[rep].ty) } else if m3 { c } else { a };
        if negacc && m3 { pt = xc_extract(ci, op(ci, 2), 0); }
        rep = x86_scalar_select(ci, op(ci, 3), rep, pt);
        rep = xc_insert(ci, op(ci, if m3 { 2 } else { 0 }), rep, 0);
    } else if starts_with(name, "avx512.mask.vfmadd.p") || starts_with(name, "avx512.mask.vfnmadd.p") || starts_with(name, "avx512.mask.vfnmsub.p") ||
              starts_with(name, "avx512.mask3.vfmadd.p") || starts_with(name, "avx512.mask3.vfmsub.p") || starts_with(name, "avx512.mask3.vfnmsub.p") ||
              starts_with(name, "avx512.maskz.vfmadd.p") {
        let m3 = name[11] == '3';
        let mz = name[11] == 'z';
        let n = name[(if m3 || mz { 13 } else { 12 })..];
        let negmul = n[2] == 'n';
        let negacc = if negmul { n[4] == 's' } else { n[3] == 's' };
        var a = op(ci, 0);
        var b = op(ci, 1);
        var c = op(ci, 2);
        if negmul && (m3 || mz) { a = xc_fneg(ci, a); }
        if negmul && !(m3 || mz) { b = xc_fneg(ci, b); }
        if negacc { c = xc_fneg(ci, c); }
        if na == 5 && xc_rounding_not_4(ci, 4) {
            let id = if n[n.len - 5] == 's' { IID_x86_avx512_vfmadd_ps_512 } else { IID_x86_avx512_vfmadd_pd_512 };
            rep = xc_intrinsic(ci, id, [], [a, b, c, op(ci, 4)], "");
        } else {
            rep = xc_fma(ci, a, b, c);
        }
        let pt = if mz { c_null(rt) } else if m3 { op(ci, 2) } else { op(ci, 0) };
        rep = x86_select(ci, op(ci, 3), rep, pt);
    } else if starts_with(name, "fma.vfmsubadd.p") {
        let vw = xc_vbits(rt);
        let ew = xc_ebits(rt);
        var id: i64 = 0;
        if vw == 128 && ew == 32 { id = IID_x86_fma_vfmaddsub_ps; } else if vw == 256 && ew == 32 { id = IID_x86_fma_vfmaddsub_ps_256; }
        else if vw == 128 && ew == 64 { id = IID_x86_fma_vfmaddsub_pd; } else if vw == 256 && ew == 64 { id = IID_x86_fma_vfmaddsub_pd_256; }
        else { xc_fatal("Unexpected intrinsic"); }
        let o2 = xc_fneg(ci, op(ci, 2));
        rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1), o2], "");
    } else if starts_with(name, "avx512.mask.vfmaddsub.p") || starts_with(name, "avx512.mask3.vfmaddsub.p") ||
              starts_with(name, "avx512.maskz.vfmaddsub.p") || starts_with(name, "avx512.mask3.vfmsubadd.p") {
        let m3 = name[11] == '3';
        let mz = name[11] == 'z';
        let n = name[(if m3 || mz { 13 } else { 12 })..];
        let subadd = n[3] == 's';
        if na == 5 {
            let id = if n[n.len - 5] == 's' { IID_x86_avx512_vfmaddsub_ps_512 } else { IID_x86_avx512_vfmaddsub_pd_512 };
            var o2 = op(ci, 2);
            if subadd { o2 = xc_fneg(ci, o2); }
            rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1), o2, op(ci, 4)], "");
        } else {
            let ne = xc_nelts(rt);
            let ot = vals[op(ci, 0)].ty as i32;
            var odd = xc_intrinsic(ci, IID_fma, [ot], [op(ci, 0), op(ci, 1), op(ci, 2)], "");
            let o2 = xc_fneg(ci, op(ci, 2));
            var even = xc_intrinsic(ci, IID_fma, [ot], [op(ci, 0), op(ci, 1), o2], "");
            if subadd { let t = even; even = odd; odd = t; }
            var m: i32[>..<] = [];
            for i in ne { m.push((i + (i % 2) * ne) as i32); }
            rep = xb_shuffle(ci, even, odd, m);
        }
        let pt = if mz { c_null(rt) } else if m3 { op(ci, 2) } else { op(ci, 0) };
        rep = x86_select(ci, op(ci, 3), rep, pt);
    } else {
        rep = upgrade_x86_call8(name, ci);
    }
    return rep;
}

// CreateExtractValue(Agg, {k}) on a struct value
fn xc_extract_value(ci: i32, agg: i32, k: i64) -> i32 {
    if is_constant(agg) { let r = cf_extractvalue(agg, [k as i32]); if r >= 0 { return r; } }
    let e = create_inst(OP_EXTRACTVALUE, ty_field(vals[agg].ty, k), [agg]);
    let at = ints.len as i32;
    ints.push(k as i32);
    insts[inst_of(e)].aux = at;
    insts[inst_of(e)].naux = 1;
    return xb_insert(ci, e, "");
}

fn upgrade_x86_call8(name: const u8[:], ci: i32) -> i32 {
    let rt = xc_rty(ci);
    var rep: i32 = -1;
    if starts_with(name, "avx512.mask.pternlog.") || starts_with(name, "avx512.maskz.pternlog.") {
        let zm = name[11] == 'z';
        let vw = xc_vbits(rt);
        let ew = xc_ebits(rt);
        var id: i64 = 0;
        if vw == 128 && ew == 32 { id = IID_x86_avx512_pternlog_d_128; } else if vw == 256 && ew == 32 { id = IID_x86_avx512_pternlog_d_256; }
        else if vw == 512 && ew == 32 { id = IID_x86_avx512_pternlog_d_512; } else if vw == 128 && ew == 64 { id = IID_x86_avx512_pternlog_q_128; }
        else if vw == 256 && ew == 64 { id = IID_x86_avx512_pternlog_q_256; } else if vw == 512 && ew == 64 { id = IID_x86_avx512_pternlog_q_512; }
        else { xc_fatal("Unexpected intrinsic"); }
        rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1), op(ci, 2), op(ci, 3)], "");
        let pt = if zm { c_null(rt) } else { op(ci, 0) };
        rep = x86_select(ci, op(ci, 4), rep, pt);
    } else if starts_with(name, "avx512.mask.vpmadd52") || starts_with(name, "avx512.maskz.vpmadd52") {
        let zm = name[11] == 'z';
        let high = name[20] == 'h' || name[21] == 'h';
        let vw = xc_vbits(rt);
        let id = if high { xc_by_width(vw, IID_x86_avx512_vpmadd52h_uq_128, IID_x86_avx512_vpmadd52h_uq_256, IID_x86_avx512_vpmadd52h_uq_512) }
                 else { xc_by_width(vw, IID_x86_avx512_vpmadd52l_uq_128, IID_x86_avx512_vpmadd52l_uq_256, IID_x86_avx512_vpmadd52l_uq_512) };
        rep = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1), op(ci, 2)], "");
        let pt = if zm { c_null(rt) } else { op(ci, 0) };
        rep = x86_select(ci, op(ci, 3), rep, pt);
    } else if starts_with(name, "avx512.mask.vpermi2var.") || starts_with(name, "avx512.mask.vpermt2var.") || starts_with(name, "avx512.maskz.vpermt2var.") {
        rep = x86_vpermt2(ci, name[11] == 'z', name[17] == 'i');
    } else if starts_with(name, "avx512.mask.vpdpbusd.") || starts_with(name, "avx512.maskz.vpdpbusd.") ||
              starts_with(name, "avx512.mask.vpdpbusds.") || starts_with(name, "avx512.maskz.vpdpbusds.") ||
              starts_with(name, "avx512.mask.vpdpwssd.") || starts_with(name, "avx512.maskz.vpdpwssd.") ||
              starts_with(name, "avx512.mask.vpdpwssds.") || starts_with(name, "avx512.maskz.vpdpwssds.") {
        let zm = name[11] == 'z';
        let sat = name[if zm { 21 } else { 20 }] == 's';
        let bytes = find(name, "vpdpbusd") >= 0;
        let vw = xc_vbits(rt);
        var id: i64 = 0;
        if bytes { id = if sat { xc_by_width(vw, IID_x86_avx512_vpdpbusds_128, IID_x86_avx512_vpdpbusds_256, IID_x86_avx512_vpdpbusds_512) } else { xc_by_width(vw, IID_x86_avx512_vpdpbusd_128, IID_x86_avx512_vpdpbusd_256, IID_x86_avx512_vpdpbusd_512) }; }
        else { id = if sat { xc_by_width(vw, IID_x86_avx512_vpdpwssds_128, IID_x86_avx512_vpdpwssds_256, IID_x86_avx512_vpdpwssds_512) } else { xc_by_width(vw, IID_x86_avx512_vpdpwssd_128, IID_x86_avx512_vpdpwssd_256, IID_x86_avx512_vpdpwssd_512) }; }
        var a1 = op(ci, 1);
        var a2 = op(ci, 2);
        let t1 = vals[a1].ty as i32;
        let t2 = vals[a2].ty as i32;
        if ty_is_vector(t1) && ty_is_int(ty_elem(t1)) && ty_bits(ty_elem(t1)) == 32 && ty_is_vector(t2) && ty_is_int(ty_elem(t2)) && ty_bits(ty_elem(t2)) == 32 {
            let et = if bytes { T_I8 } else { ty_int(16) };
            let nt = ty_vector(et, vw / ty_bits(et), false);
            if !(vw == 128 || vw == 256 || vw == 512) { xc_fatal("Intrinsic has unexpected vector bit width"); }
            a1 = xc_bitcast(ci, a1, nt, "");
            a2 = xc_bitcast(ci, a2, nt, "");
        }
        rep = xc_intrinsic(ci, id, [], [op(ci, 0), a1, a2], "");
        let pt = if zm { c_null(rt) } else { op(ci, 0) };
        rep = x86_select(ci, op(ci, 3), rep, pt);
    } else if name == "addcarryx.u32" || name == "addcarryx.u64" || name == "addcarry.u32" || name == "addcarry.u64" || name == "subborrow.u32" || name == "subborrow.u64" {
        let last = name[name.len - 1];
        var id: i64 = 0;
        if name[0] == 'a' && last == '2' { id = IID_x86_addcarry_32; }
        else if name[0] == 'a' && last == '4' { id = IID_x86_addcarry_64; }
        else if name[0] == 's' && last == '2' { id = IID_x86_subborrow_32; }
        else { id = IID_x86_subborrow_64; }
        let nc = xc_intrinsic(ci, id, [], [op(ci, 0), op(ci, 1), op(ci, 2)], "");
        let data = xc_extract_value(ci, nc, 1);
        xc_store(ci, data, op(ci, 3), 1);
        let cf = xc_extract_value(ci, nc, 0);
        rauw(ci, cf);
        rep = -1;
    } else if starts_with(name, "avx512.mask.") {
        rep = x86_avx512_mask_to_select(name[12..], ci);
        if rep < 0 { rep = upgrade_x86_call9(name, ci); }
    } else {
        rep = upgrade_x86_call9(name, ci);
    }
    return rep;
}

fn upgrade_x86_call9(name: const u8[:], ci: i32) -> i32 {
    if starts_with(name, "bmi.pdep.") { return x86_binary_intr(ci, "llvm.pdep"); }
    if starts_with(name, "bmi.pext.") { return x86_binary_intr(ci, "llvm.pext"); }
    xc_fatal("Unexpected intrinsic");
    return -1;
}

// ---------------------------------------------------------------------------------------------
// upgradeX86IntrinsicFunction after shouldUpgradeX86Intrinsic (xn: the name without "x86."): (upgraded, NewFn)

fn xf_rename_decl(f: i32, id: i64) -> bool, i32 { au_rename_old(f); return true, au_get_declaration(id, []); }
fn xf_is_vec_of_int(t: i32, bits: i64) -> bool { ty_is_vector(t) && ty_is_int(ty_elem(t)) && ty_bits(ty_elem(t)) == bits }
// upgradeX86MultiplyAddBytes / Words
fn xf_mul_add(f: i32, id: i64, bits: i64) -> bool, i32 {
    let a1 = au_param_type(f, 1);
    let a2 = au_param_type(f, 2);
    if xf_is_vec_of_int(a1, bits) && xf_is_vec_of_int(a2, bits) { return false, -1; }
    return xf_rename_decl(f, id);
}

fn x86_upgrade_function(f: i32, xn: const u8[:]) -> bool, i32 {
    let np = ty_fn_nparams(globs[glob_of(f)].vty);
    if xn == "rdtscp" {
        if np == 0 { return false, -1; }
        return xf_rename_decl(f, IID_x86_rdtscp);
    }
    if starts_with(xn, "sse41.ptest") {
        let s = xn[11..];
        var id: i64 = 0;
        if s == "c" { id = IID_x86_sse41_ptestc; } else if s == "z" { id = IID_x86_sse41_ptestz; } else if s == "nzc" { id = IID_x86_sse41_ptestnzc; }
        if id == 0 { return false, -1; }
        // upgradePTESTIntrinsic: only the old <4 x float> signature
        if au_param_type(f, 0) != ty_vector(T_FLOAT, 4, false) { return false, -1; }
        return xf_rename_decl(f, id);
    }
    var id8: i64 = 0;
    if xn == "sse41.insertps" { id8 = IID_x86_sse41_insertps; } else if xn == "sse41.dppd" { id8 = IID_x86_sse41_dppd; }
    else if xn == "sse41.dpps" { id8 = IID_x86_sse41_dpps; } else if xn == "sse41.mpsadbw" { id8 = IID_x86_sse41_mpsadbw; }
    else if xn == "avx.dp.ps.256" { id8 = IID_x86_avx_dp_ps_256; } else if xn == "avx2.mpsadbw" { id8 = IID_x86_avx2_mpsadbw; }
    if id8 != 0 {
        // upgradeX86IntrinsicsWith8BitMask: the last argument was an i32
        let lt = au_param_type(f, np - 1);
        if !(ty_is_int(lt) && ty_bits(lt) == 32) { return false, -1; }
        return xf_rename_decl(f, id8);
    }
    if starts_with(xn, "avx512.") {
        let n = xn[7..];
        if starts_with(n, "mask.cmp.") {
            let s = n[9..];
            var id: i64 = 0;
            if s == "pd.128" { id = IID_x86_avx512_mask_cmp_pd_128; } else if s == "pd.256" { id = IID_x86_avx512_mask_cmp_pd_256; }
            else if s == "pd.512" { id = IID_x86_avx512_mask_cmp_pd_512; } else if s == "ps.128" { id = IID_x86_avx512_mask_cmp_ps_128; }
            else if s == "ps.256" { id = IID_x86_avx512_mask_cmp_ps_256; } else if s == "ps.512" { id = IID_x86_avx512_mask_cmp_ps_512; }
            if id != 0 {
                // upgradeX86MaskedFPCompare: the old scalar (integer mask) return type
                if ty_is_vector(au_ret_type(f)) { return false, -1; }
                return xf_rename_decl(f, id);
            }
        } else if starts_with(n, "vpdpbusd.") || starts_with(n, "vpdpbusds.") {
            var id: i64 = 0;
            if n == "vpdpbusd.128" { id = IID_x86_avx512_vpdpbusd_128; } else if n == "vpdpbusd.256" { id = IID_x86_avx512_vpdpbusd_256; }
            else if n == "vpdpbusd.512" { id = IID_x86_avx512_vpdpbusd_512; } else if n == "vpdpbusds.128" { id = IID_x86_avx512_vpdpbusds_128; }
            else if n == "vpdpbusds.256" { id = IID_x86_avx512_vpdpbusds_256; } else if n == "vpdpbusds.512" { id = IID_x86_avx512_vpdpbusds_512; }
            if id != 0 { return xf_mul_add(f, id, 8); }
        } else if starts_with(n, "vpdpwssd.") || starts_with(n, "vpdpwssds.") {
            var id: i64 = 0;
            if n == "vpdpwssd.128" { id = IID_x86_avx512_vpdpwssd_128; } else if n == "vpdpwssd.256" { id = IID_x86_avx512_vpdpwssd_256; }
            else if n == "vpdpwssd.512" { id = IID_x86_avx512_vpdpwssd_512; } else if n == "vpdpwssds.128" { id = IID_x86_avx512_vpdpwssds_128; }
            else if n == "vpdpwssds.256" { id = IID_x86_avx512_vpdpwssds_256; } else if n == "vpdpwssds.512" { id = IID_x86_avx512_vpdpwssds_512; }
            if id != 0 { return xf_mul_add(f, id, 16); }
        }
        return false, -1;
    }
    if starts_with(xn, "avx2.") || starts_with(xn, "avx10.") {
        let is2 = starts_with(xn, "avx2.");
        let n = xn[(if is2 { 5 } else { 6 })..];
        if starts_with(n, "vpdpb") || starts_with(n, "vpdpw") {
            let bytes = starts_with(n, "vpdpb");
            let s = n[5..];
            // "vpdpb" ssd/ssds/sud/suds/uud/uuds, "vpdpw" sud/suds/usd/usds/uud/uuds, .128/.256 (avx2) or .512 (avx10)
            var full: u8[>..] = [];
            full.append("llvm.x86.");
            full.append(xn);
            let id = intr_lookup(full);
            var ok = false;
            let sz = if is2 { s == "ssd.128" || s == "ssd.256" || s == "ssds.128" || s == "ssds.256" || s == "sud.128" || s == "sud.256" ||
                               s == "suds.128" || s == "suds.256" || s == "uud.128" || s == "uud.256" || s == "uuds.128" || s == "uuds.256" ||
                               s == "usd.128" || s == "usd.256" || s == "usds.128" || s == "usds.256" }
                      else { s == "ssd.512" || s == "ssds.512" || s == "sud.512" || s == "suds.512" || s == "uud.512" || s == "uuds.512" ||
                             s == "usd.512" || s == "usds.512" };
            if bytes { ok = sz && !(starts_with(s, "usd") ); } else { ok = sz && !starts_with(s, "ssd"); }
            if ok && id != 0 { return xf_mul_add(f, id, if bytes { 8 } else { 16 }); }
        }
        return false, -1;
    }
    if starts_with(xn, "avx512bf16.") {
        let n = xn[11..];
        var id: i64 = 0;
        if n == "cvtne2ps2bf16.128" { id = IID_x86_avx512bf16_cvtne2ps2bf16_128; } else if n == "cvtne2ps2bf16.256" { id = IID_x86_avx512bf16_cvtne2ps2bf16_256; }
        else if n == "cvtne2ps2bf16.512" { id = IID_x86_avx512bf16_cvtne2ps2bf16_512; } else if n == "mask.cvtneps2bf16.128" { id = IID_x86_avx512bf16_mask_cvtneps2bf16_128; }
        else if n == "cvtneps2bf16.256" { id = IID_x86_avx512bf16_cvtneps2bf16_256; } else if n == "cvtneps2bf16.512" { id = IID_x86_avx512bf16_cvtneps2bf16_512; }
        if id != 0 {
            if ty_kind(ty_scalar(au_ret_type(f))) == TK_BFLOAT { return false, -1; }
            return xf_rename_decl(f, id);
        }
        if n == "dpbf16ps.128" { id = IID_x86_avx512bf16_dpbf16ps_128; } else if n == "dpbf16ps.256" { id = IID_x86_avx512bf16_dpbf16ps_256; }
        else if n == "dpbf16ps.512" { id = IID_x86_avx512bf16_dpbf16ps_512; }
        if id != 0 {
            if ty_kind(ty_scalar(au_param_type(f, 1))) == TK_BFLOAT { return false, -1; }
            return xf_rename_decl(f, id);
        }
        return false, -1;
    }
    if starts_with(xn, "xop.") {
        let n = xn[4..];
        var id: i64 = 0;
        if starts_with(n, "vpermil2") {
            let it = au_param_type(f, 2);
            if ty_is_fp(ty_scalar(it)) {
                let isz = xc_vbits(it);
                let esz = xc_ebits(it);
                if esz == 64 && isz == 128 { id = IID_x86_xop_vpermil2pd; }
                else if esz == 32 && isz == 128 { id = IID_x86_xop_vpermil2ps; }
                else if esz == 64 && isz == 256 { id = IID_x86_xop_vpermil2pd_256; }
                else { id = IID_x86_xop_vpermil2ps_256; }
            }
        } else if np == 2 {
            if n == "vfrcz.ss" { id = IID_x86_xop_vfrcz_ss; } else if n == "vfrcz.sd" { id = IID_x86_xop_vfrcz_sd; }
        }
        if id != 0 { return xf_rename_decl(f, id); }
        return false, -1;
    }
    if xn == "seh.recoverfp" { return true, au_get_declaration(IID_eh_recoverfp, []); }
    return false, -1;
}

// The x86 cases of UpgradeIntrinsicCall with a new declaration. Returns false when nf is not one of them.
fn upgrade_x86_newfn_call(ci: i32, nf: i32) -> bool {
    let id = func_iid(nf);
    let na = cb_nargs(ci);
    var nc: i32 = -1;
    if id == IID_x86_xop_vfrcz_ss || id == IID_x86_xop_vfrcz_sd {
        nc = au_create_call(ci, nf, [op(ci, 1)]);
    } else if id == IID_x86_xop_vpermil2pd || id == IID_x86_xop_vpermil2ps || id == IID_x86_xop_vpermil2pd_256 || id == IID_x86_xop_vpermil2ps_256 {
        var args: i32[>..<] = [];
        for k in na { args.push(op(ci, k)); }
        args[2] = xc_bitcast(ci, args[2], xc_int_vec(vals[args[2]].ty), "");
        nc = au_create_call(ci, nf, args);
    } else if id == IID_x86_sse41_ptestc || id == IID_x86_sse41_ptestz || id == IID_x86_sse41_ptestnzc {
        let a0 = op(ci, 0);
        if vals[a0].ty != ty_vector(T_FLOAT, 4, false) { return true; }
        let nt = ty_vector(T_I64, 2, false);
        let b0 = xc_bitcast(ci, a0, nt, "cast");
        let b1 = xc_bitcast(ci, op(ci, 1), nt, "cast");
        nc = au_create_call(ci, nf, [b0, b1]);
    } else if id == IID_x86_rdtscp {
        if nops(ci) == 0 { return true; }
        nc = au_create_call(ci, nf, []);
        let data = xc_extract_value(ci, nc, 1);
        xc_store(ci, data, op(ci, 0), 1);
        let tsc = xc_extract_value(ci, nc, 0);
        au_take_name_rauw_erase(ci, nc, tsc);
        return true;
    } else if id == IID_x86_sse41_insertps || id == IID_x86_sse41_dppd || id == IID_x86_sse41_dpps || id == IID_x86_sse41_mpsadbw ||
              id == IID_x86_avx_dp_ps_256 || id == IID_x86_avx2_mpsadbw {
        var args: i32[>..<] = [];
        for k in na { args.push(op(ci, k)); }
        args[na - 1] = xb_cast(ci, OP_TRUNC, args[na - 1], T_I8, "trunc");
        nc = au_create_call(ci, nf, args);
    } else if id == IID_x86_avx512_mask_cmp_pd_128 || id == IID_x86_avx512_mask_cmp_pd_256 || id == IID_x86_avx512_mask_cmp_pd_512 ||
              id == IID_x86_avx512_mask_cmp_ps_128 || id == IID_x86_avx512_mask_cmp_ps_256 || id == IID_x86_avx512_mask_cmp_ps_512 {
        var args: i32[>..<] = [];
        for k in na { args.push(op(ci, k)); }
        args[3] = x86_mask_vec(ci, args[3], xc_nelts(vals[args[0]].ty));
        nc = au_create_call(ci, nf, args);
        let res = x86_mask_on_1bits(ci, nc, -1);
        au_take_name_rauw_erase(ci, nc, res);
        return true;
    } else if id == IID_x86_avx512bf16_cvtne2ps2bf16_128 || id == IID_x86_avx512bf16_cvtne2ps2bf16_256 || id == IID_x86_avx512bf16_cvtne2ps2bf16_512 ||
              id == IID_x86_avx512bf16_mask_cvtneps2bf16_128 || id == IID_x86_avx512bf16_cvtneps2bf16_256 || id == IID_x86_avx512bf16_cvtneps2bf16_512 {
        var args: i32[>..<] = [];
        for k in na { args.push(op(ci, k)); }
        let n = xc_nelts(xc_rty(ci));
        if id == IID_x86_avx512bf16_mask_cvtneps2bf16_128 { args[1] = xc_bitcast(ci, args[1], ty_vector(ty_simple(TK_BFLOAT), n, false), ""); }
        nc = au_create_call(ci, nf, args);
        let res = xc_bitcast(ci, nc, ty_vector(ty_int(16), n, false), "");
        au_take_name_rauw_erase(ci, nc, res);
        return true;
    } else if id == IID_x86_avx512bf16_dpbf16ps_128 || id == IID_x86_avx512bf16_dpbf16ps_256 || id == IID_x86_avx512bf16_dpbf16ps_512 {
        var args: i32[>..<] = [];
        for k in na { args.push(op(ci, k)); }
        let n = xc_nelts(xc_rty(ci)) * 2;
        let bt = ty_vector(ty_simple(TK_BFLOAT), n, false);
        args[1] = xc_bitcast(ci, args[1], bt, "");
        args[2] = xc_bitcast(ci, args[2], bt, "");
        nc = au_create_call(ci, nf, args);
    } else if xc_is_mul_add_bytes(id) || xc_is_mul_add_words(id) {
        let bytes = xc_is_mul_add_bytes(id);
        let n = xc_vbits(xc_rty(ci)) / (if bytes { 8 } else { 16 });
        let nt = ty_vector(if bytes { T_I8 } else { ty_int(16) }, n, false);
        let a1 = xc_bitcast(ci, op(ci, 1), nt, "");
        let a2 = xc_bitcast(ci, op(ci, 2), nt, "");
        nc = au_create_call(ci, nf, [op(ci, 0), a1, a2]);
    } else {
        return false;
    }
    au_replace_call(ci, nc);
    return true;
}

fn xc_is_mul_add_bytes(id: i64) -> bool {
    let nm = intr_name(id);
    return starts_with(nm, "llvm.x86.avx512.vpdpbusd") || starts_with(nm, "llvm.x86.avx2.vpdpb") || starts_with(nm, "llvm.x86.avx10.vpdpb");
}
fn xc_is_mul_add_words(id: i64) -> bool {
    let nm = intr_name(id);
    return starts_with(nm, "llvm.x86.avx512.vpdpwssd") || starts_with(nm, "llvm.x86.avx2.vpdpw") || starts_with(nm, "llvm.x86.avx10.vpdpw");
}

// NewCall->takeName(CI); CI->replaceAllUsesWith(Res); CI->eraseFromParent()
fn au_take_name_rauw_erase(ci: i32, nc: i32, res: i32) {
    if vals[ci].name >= 0 {
        let st = symtab_for(ci);
        let nm = vals[ci].name;
        symtab_remove(st, ci);
        vals[ci].name = -1;
        vals[nc].name = nm;
        symtab_insert_raw(st, nc);
    }
    rauw(ci, res);
    au_erase_inst(ci);
}
