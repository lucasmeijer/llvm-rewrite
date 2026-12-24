// CodeGenPrepare's per-instruction optimizations: port of llvm/lib/CodeGen/CodeGenPrepare.cpp (SinkCast,
// OptimizeNoopCopyExpression, matchIncrement / getIVIncrement / isIVIncrement, replaceMathCmpWithIntrinsic,
// combineToUAddWithOverflow / combineToUSubWithOverflow, unfoldPowerOf2Test, sinkCmpExpression,
// foldICmpWithDominatingICmp, swapICmpOperandsToExposeCSEOpportunities, foldFCmpToFPClassTest, foldURemOfLoopIncrement,
// optimizeCmp, sinkAndCmp0Expression, despeculateCountZeros, optimizeCallInst, dupRetToEnableTailCallOpts).
// Driver and state: cgp.goose.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import analyses;
import apint;
import pm;
import domtree;
import dtu;
import loopinfo;
import bfi;
import psi;
import tli;
import gen_tli;
import tti;
import tti_x86;
import x86_lower;
import gen_x86target;
import cfgutil;
import wvh;
import salvage;
import knownbits;
import vt;
import poison;
import fpclass;
import instsimplify;
import constfold;
import cfold;
import gen_iids;
import gen_attrs;
import sroa;
import ic_calls;
import tailcallelim;
import loopsimplify;
import datalayout;
import ic_loadstorealloca;
import ic_combining;
import cgp;
import cgp_tl;
import cgp_addr;
import implied;
import ic;
import ic_builder;
import simplify_libcalls;
import simplify_libcalls_str;

fn cgp_sq_begin() -> i32, bool, bool, bool {
    let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
    kb_cxt = -1; sq_no_dt = true; sq_no_ac = true;
    return sc, sdt, sac, false;
}
fn cgp_sq_end(sc: i32, sdt: bool, sac: bool) { kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac; }
// isKnownNonZero(V, DL)
fn cgp_known_non_zero(v: i32) -> bool {
    let sc, sdt, sac, x = cgp_sq_begin();
    let r = is_known_non_zero(v, 0);
    cgp_sq_end(sc, sdt, sac);
    return r;
}

// SinkCast
fn cgp_sink_cast(ci: i32) -> bool {
    let def_bb = inst_parent(ci);
    var ins_bb: i32[>..<] = [];
    var ins_cast: i32[>..<] = [];
    var made = false;
    var u = vals[ci].first_use;
    while u >= 0 {
        let nu = uses[u].next;
        let user = uses[u].user;
        var ubb = inst_parent(user);
        if iop(user) == OP_PHI { ubb = phi_block(user, (u - vals[user].ops) as i64); }
        if inst_is_eh_pad(user) { u = nu; continue; }
        if inst_is_eh_pad(block_terminator(ubb)) { u = nu; continue; }
        if ubb == def_bb { u = nu; continue; }
        var k = cgp_pos(ins_bb, ubb);
        if k < 0 {
            let ip = first_insertion_pt(ubb);
            let c = inst_clone(ci);
            inst_insert_before_head(c, ip);
            ins_bb.push(ubb);
            ins_cast.push(c);
            k = ins_cast.len - 1;
        }
        use_set(u, ins_cast[k]);
        made = true;
        u = nu;
    }
    if vals[ci].first_use < 0 {
        salvage_debug_info(ci);
        inst_erase_from_parent(ci);
        made = true;
    }
    return made;
}

// OptimizeNoopCopyExpression
fn cgp_optimize_noop_copy_expression(ci: i32) -> bool {
    if iop(ci) == OP_ADDRSPACECAST {
        if !cgp_tl_is_free_addrspace_cast(ptr_as(vals[op(ci, 0)].ty), ptr_as(vals[ci].ty)) { return false; }
    }
    var src = x86_value_type(vals[op(ci, 0)].ty, false);
    var dst = x86_value_type(vals[ci].ty, false);
    if evt_is_int(src) != evt_is_int(dst) { return false; }
    if evt_bits(src) < evt_bits(dst) { return false; }
    if tl_type_action(src) == TA_PROMOTE { src = tl_type_to_transform_to(src); }
    if tl_type_action(dst) == TA_PROMOTE { dst = tl_type_to_transform_to(dst); }
    if src != dst { return false; }
    return cgp_sink_cast(ci);
}

// matchIncrement: (LHS, Step) or (-1, -1); a sub's step is negated
fn cgp_match_increment(i: i32) -> i32, i32 {
    if !is_inst(i) { return -1, -1; }
    let o = iop(i);
    if o == OP_ADD && is_inst(op(i, 0)) && is_constant(op(i, 1)) { return op(i, 0), op(i, 1); }
    if o == OP_EXTRACTVALUE && cgp_ev_index0(i) {
        let a = op(i, 0);
        if is_inst(a) && inst_iid(a) == IID_uadd_with_overflow && is_inst(cb_arg(a, 0)) && is_constant(cb_arg(a, 1)) {
            return cb_arg(a, 0), cb_arg(a, 1);
        }
    }
    if o == OP_SUB && is_inst(op(i, 0)) && is_constant(op(i, 1)) { return op(i, 0), cgp_ce_neg(op(i, 1)); }
    if o == OP_EXTRACTVALUE && cgp_ev_index0(i) {
        let a = op(i, 0);
        if is_inst(a) && inst_iid(a) == IID_usub_with_overflow && is_inst(cb_arg(a, 0)) && is_constant(cb_arg(a, 1)) {
            return cb_arg(a, 0), cgp_ce_neg(cb_arg(a, 1));
        }
    }
    return -1, -1;
}
fn cgp_ev_index0(ev: i32) -> bool {
    let ii = inst_of(ev);
    return insts[ii].naux == 1 && ints[insts[ii].aux] == 0;
}
// ConstantExpr::getNeg(C): sub 0, C (folded)
fn cgp_ce_neg(c: i32) -> i32 {
    let r = cf_binop(OP_SUB, c_null(vals[c].ty), c);
    if r < 0 { cgp_np("ConstantExpr::getNeg of a non-foldable constant"); }
    return r;
}

// getIVIncrement(PN, LI): (IVInc, Step) or (-1, -1)
fn cgp_get_iv_increment(pn: i32) -> i32, i32 {
    let l = li_loop_for(inst_parent(pn));
    if l < 0 || loop_header(l) != inst_parent(pn) || loop_latch(l) < 0 { return -1, -1; }
    let ivinc = phi_value_for_block(pn, loop_latch(l));
    if !is_inst(ivinc) || li_loop_for(inst_parent(ivinc)) != l { return -1, -1; }
    let lhs, step = cgp_match_increment(ivinc);
    if lhs >= 0 && lhs == pn { return ivinc, step; }
    return -1, -1;
}
fn cgp_is_iv_increment(v: i32) -> bool {
    if !is_inst(v) { return false; }
    let lhs, step = cgp_match_increment(v);
    if lhs < 0 { return false; }
    if is_phi(lhs) {
        let inc, st = cgp_get_iv_increment(lhs);
        if inc >= 0 { return inc == v; }
    }
    return false;
}

// replaceMathCmpWithIntrinsic(BO, Arg0, Arg1, Cmp, IID)
fn cgp_replace_math_cmp_with_intrinsic(bo: i32, arg0: i32, arg1_in: i32, cmp: i32, iid: i32) -> bool {
    var arg1 = arg1_in;
    if inst_parent(bo) != inst_parent(cmp) {
        // IsReplacableIVIncrement
        var ok = cgp_is_iv_increment(bo);
        if ok {
            let l = li_loop_for(inst_parent(bo));
            if li_loop_for(inst_parent(cmp)) != l { ok = false; }
            else {
                dtu_get_dt();
                if dt_dominates_block(DT_DOM, inst_parent(cmp), inst_parent(bo)) { ok = true; }
                else { ok = cgp_one_use(bo) && dt_dominates_block(DT_DOM, inst_parent(cmp), loop_latch(l)); }
            }
        }
        if !ok { return false; }
    }
    if iop(bo) == OP_ADD && iid == IID_usub_with_overflow { arg1 = cgp_ce_neg(arg1); }
    var ip: i32 = -1;
    var it = block_first(inst_parent(cmp));
    while it >= 0 {
        if (iop(bo) != OP_XOR && it == bo) || it == cmp { ip = it; break; }
        it = inst_next(it);
    }
    irb_set_prefix("");
    irb_set_before(ip);
    let mathov = irb_intrinsic_call(iid as i64, [vals[arg0].ty as i32], [arg0, arg1], []);
    if iop(bo) != OP_XOR {
        let math = irb_extractvalue(mathov, [0], "math");
        cgp_rauw(bo, math);
    }
    let ov = irb_extractvalue(mathov, [1], "ov");
    cgp_rauw(cmp, ov);
    inst_erase_from_parent(cmp);
    inst_erase_from_parent(bo);
    return true;
}

fn cgp_icmp_pred(c: i32) -> i64 { insts[inst_of(c)].pred as i64 }
fn cgp_is_all_ones_int(v: i32) -> bool { is_cint(v) && ap_is_all_ones(ci_ap(v)) }
fn cgp_is_zero_int(v: i32) -> bool { is_cint(v) && ap_is_zero(ci_ap(v)) }
fn cgp_is_one_int(v: i32) -> bool { is_cint(v) && ap_is_one(ci_ap(v)) }
// m_One(): a ConstantInt 1 or a vector splat of it
fn cgp_m_one(v: i32) -> bool {
    if cgp_is_one_int(v) { return true; }
    if !is_constant(v) || !ty_is_vector(vals[v].ty) { return false; }
    let s = splat_value(v, false);
    return s >= 0 && cgp_is_one_int(s);
}
fn cgp_is_add(v: i32) -> bool { is_inst(v) && iop(v) == OP_ADD }
// m_Not(X) on an instruction: xor X, -1 (either side); returns X or -1
fn cgp_match_not(v: i32) -> i32 {
    if !is_inst(v) || iop(v) != OP_XOR { return -1; }
    if cgp_m_all_ones(op(v, 1)) { return op(v, 0); }
    if cgp_m_all_ones(op(v, 0)) { return op(v, 1); }
    return -1;
}
// m_AllOnes(): an all-ones ConstantInt, or a vector constant whose lanes are all-ones or poison
fn cgp_m_all_ones(v: i32) -> bool {
    if cgp_is_all_ones_int(v) { return true; }
    if !is_constant(v) || !ty_is_vector(vals[v].ty) { return false; }
    let sp = splat_value(v, true);
    return sp >= 0 && cgp_is_all_ones_int(sp);
}

// m_UAddWithOverflow(m_Value(A), m_Value(B), m_BinOp(Add)): (A, B, Add) or (-1, -1, -1)
fn cgp_match_uadd_with_overflow(cmp: i32) -> i32, i32, i32 {
    if iop(cmp) != OP_ICMP { return -1, -1, -1; }
    let l = op(cmp, 0);
    let r = op(cmp, 1);
    let p = cgp_icmp_pred(cmp);
    if p == P_ULT && cgp_is_add(l) && (r == op(l, 0) || r == op(l, 1)) { return op(l, 0), op(l, 1), l; }
    if p == P_UGT && cgp_is_add(r) && (l == op(r, 0) || l == op(r, 1)) { return op(r, 0), op(r, 1), r; }
    if p == P_ULT {
        let x = cgp_match_not(l);
        if x >= 0 && cgp_one_use(l) { return x, r, l; }
    }
    if p == P_UGT {
        let x = cgp_match_not(r);
        if x >= 0 && cgp_one_use(r) { return x, l, r; }
    }
    if p == P_EQ {
        if cgp_is_add(l) && cgp_is_zero_int(r) && (cgp_is_one_int(op(l, 0)) || cgp_is_one_int(op(l, 1))) { return op(l, 0), op(l, 1), l; }
        if cgp_is_zero_int(l) && cgp_is_add(r) && (cgp_is_one_int(op(r, 0)) || cgp_is_one_int(op(r, 1))) { return op(r, 0), op(r, 1), r; }
    }
    return -1, -1, -1;
}

// ConstantInt::get(Ty, V): a splat for a vector type (ir.goose's c_int is scalar only)
fn cgp_c_int(t: i32, v: i64) -> i32 {
    if ty_is_vector(t) { return c_splat(t, c_int(ty_scalar(t), v)); }
    return c_int(t, v);
}

// matchUAddWithOverflowConstantEdgeCases: the add or -1
fn cgp_match_uadd_edge_cases(cmp: i32) -> i32 {
    let a = op(cmp, 0);
    var b = op(cmp, 1);
    if is_constant(a) { return -1; }
    let p = cgp_icmp_pred(cmp);
    if p == P_EQ && is_all_ones_value(b) { b = cgp_c_int(vals[b].ty as i32, 1); }
    else if p == P_NE && cgp_is_zero_int(b) { b = c_all_ones(vals[b].ty); }
    else { return -1; }
    var u = vals[a].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) && iop(us) == OP_ADD && op(us, 0) == a && op(us, 1) == b { return us; }
        u = uses[u].next;
    }
    return -1;
}

fn cgp_has_n_uses_or_more(v: i32, n: i64) -> bool {
    var k: i64 = 0;
    var u = vals[v].first_use;
    while u >= 0 { k++; if k >= n { return true; } u = uses[u].next; }
    return k >= n;
}

// combineToUAddWithOverflow
fn cgp_combine_to_uadd_with_overflow(cmp: i32) -> bool {
    var edge = false;
    var a, b, add = cgp_match_uadd_with_overflow(cmp);
    if add < 0 {
        add = cgp_match_uadd_edge_cases(cmp);
        if add < 0 { return false; }
        a = op(add, 0);
        b = op(add, 1);
        edge = true;
    }
    if !cgp_tl_should_form_overflow_op(XISD_UADDO, x86_value_type(vals[add].ty, false)) { return false; }
    if inst_parent(add) != inst_parent(cmp) && !cgp_one_use(add) { return false; }
    return cgp_replace_math_cmp_with_intrinsic(add, a, b, cmp, IID_uadd_with_overflow);
}

// combineToUSubWithOverflow
fn cgp_combine_to_usub_with_overflow(cmp: i32) -> bool {
    var a = op(cmp, 0);
    var b = op(cmp, 1);
    if is_constant(a) && is_constant(b) { return false; }
    var p = cgp_icmp_pred(cmp);
    if p == P_UGT { let t = a; a = b; b = t; p = P_ULT; }
    if p == P_EQ && cgp_is_zero_int(b) { b = cgp_c_int(vals[b].ty as i32, 1); p = P_ULT; }
    if p == P_NE && cgp_is_zero_int(b) { let t = a; a = b; b = t; p = P_ULT; }
    if p != P_ULT { return false; }
    let var_op = if is_constant(a) { b } else { a };
    var sub: i32 = -1;
    var u = vals[var_op].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) && iop(us) == OP_SUB && op(us, 0) == a && op(us, 1) == b { sub = us; break; }
        if is_inst(us) && iop(us) == OP_ADD && op(us, 0) == a && is_cint(op(us, 1)) && is_cint(b) {
            if ap_eq(ci_ap(op(us, 1)), ap_neg(ci_ap(b))) { sub = us; break; }
        }
        u = uses[u].next;
    }
    if sub < 0 { return false; }
    if !cgp_tl_should_form_overflow_op(XISD_USUBO, x86_value_type(vals[sub].ty, false)) { return false; }
    if inst_parent(sub) != inst_parent(cmp) && !cgp_one_use(sub) { return false; }
    return cgp_replace_math_cmp_with_intrinsic(sub, op(sub, 0), op(sub, 1), cmp, IID_usub_with_overflow);
}

// unfoldPowerOf2Test
fn cgp_unfold_power_of2_test(cmp: i32) -> bool {
    if iop(cmp) != OP_ICMP { return false; }
    let c0 = op(cmp, 0);
    if !is_inst(c0) || inst_iid(c0) != IID_ctpop { return false; }
    let x = cb_arg(c0, 0);
    let cv = op(cmp, 1);
    // m_APIntAllowPoison: a ConstantInt or a splat (poison lanes allowed)
    var c: AP = ap_zero(1);
    if is_cint(cv) { c = ci_ap(cv); }
    else {
        let sp = cgp_splat_allow_poison(cv);
        if sp < 0 || !is_cint(sp) { return false; }
        c = ci_ap(sp);
    }
    let p = cgp_icmp_pred(cmp);
    let strict = (p == P_EQ || p == P_NE) && ap_eq(c, ap_u64(1, c.w as i64));
    let or_zero = (p == P_ULT && ap_eq(c, ap_u64(2, c.w as i64))) || (p == P_UGT && ap_eq(c, ap_u64(1, c.w as i64)));
    if !strict && !or_zero { return false; }
    let opty = vals[x].ty;
    if cgp_tl_is_ctpop_fast(x86_value_type(opty, false)) {
        if !strict || !cgp_known_non_zero(op(cmp, 0)) { return false; }
        if p == P_EQ {
            set_op(cmp, 1, cgp_c_int(opty as i32, 2));
            insts[inst_of(cmp)].pred = P_ULT as u8;
        } else {
            insts[inst_of(cmp)].pred = P_UGT as u8;
        }
        return true;
    }
    var nc: i32 = -1;
    irb_set_prefix("");
    irb_set_before(cmp);
    if or_zero || (strict && cgp_known_non_zero(op(cmp, 0))) {
        let sub = irb_binop(OP_ADD, x, c_all_ones(opty), "", false);
        let andv = irb_binop(OP_AND, x, sub, "", false);
        let np = if p == P_ULT || p == P_EQ { P_EQ } else { P_NE };
        nc = cgp_irb_icmp(np, andv, c_null(opty));
    } else {
        let sub = irb_binop(OP_ADD, x, c_all_ones(opty), "", false);
        let xorv = irb_binop(OP_XOR, x, sub, "", false);
        let np = if p == P_EQ { P_UGT } else { P_ULE };
        nc = cgp_irb_icmp(np, xorv, sub);
    }
    rauw(cmp, nc);
    cu_recursively_delete_dead(cmp);
    return true;
}

// Constant::getSplatValue(AllowPoison = true); -1 = not a splat
fn cgp_splat_allow_poison(v: i32) -> i32 {
    if !ty_is_vector(vals[v].ty) { return -1; }
    if vals[v].kind == VK_CVECTOR {
        var e: i32 = -1;
        for k in nops(v) {
            let x = op(v, k);
            if vals[x].kind == VK_POISON { continue; }
            if e < 0 { e = x; } else if e != x { return -1; }
        }
        return e;
    }
    return c_splat_value_any(v);
}

// IRBuilder::CreateICmp(P, L, R, "") with the ConstantFolder
fn cgp_irb_icmp(p: i64, l: i32, r: i32) -> i32 {
    if is_constant(l) && is_constant(r) {
        let f = cf_fold_cmp_operands(p, l, r, -1);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_ICMP, cgp_cmp_result_type(vals[l].ty), [l, r]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", false);
}
fn cgp_cmp_result_type(t: i32) -> i32 { if ty_is_vector(t) { ty_vector(T_I1, ty_count(t), types[t].kind == TK_SVEC) } else { T_I1 } }

// sinkCmpExpression
fn cgp_sink_cmp_expression(cmp: i32) -> bool {
    // hasMultipleConditionRegisters: false on X86
    if x86_use_soft_float() && iop(cmp) == OP_FCMP { return false; }
    var used_here = false;
    var u = vals[cmp].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if iop(us) == OP_PHI || inst_parent(us) == inst_parent(cmp) { used_here = true; }
        u = uses[u].next;
    }
    let t0 = vals[op(cmp, 0)].ty;
    if used_here && ty_is_int(t0) && ty_bits(ty_scalar(t0)) > cgp_dl_largest_legal_int_bits() { return false; }
    var ins_bb: i32[>..<] = [];
    var ins_cmp: i32[>..<] = [];
    var made = false;
    u = vals[cmp].first_use;
    while u >= 0 {
        let nu = uses[u].next;
        let user = uses[u].user;
        if iop(user) == OP_PHI { u = nu; continue; }
        let ubb = inst_parent(user);
        let dbb = inst_parent(cmp);
        if ubb == dbb { u = nu; continue; }
        var k = cgp_pos(ins_bb, ubb);
        if k < 0 {
            let ip = first_insertion_pt(ubb);
            let nc = create_inst(iop(cmp), vals[cmp].ty, [op(cmp, 0), op(cmp, 1)]);
            insts[inst_of(nc)].pred = insts[inst_of(cmp)].pred;
            inst_insert_before_head(nc, ip);
            let dl = inst_get_md(cmp, 0);
            if dl >= 0 { inst_set_md(nc, 0, dl); } else { inst_erase_md(nc, 0); }
            ins_bb.push(ubb);
            ins_cmp.push(nc);
            k = ins_cmp.len - 1;
        }
        use_set(u, ins_cmp[k]);
        made = true;
        u = nu;
    }
    if vals[cmp].first_use < 0 {
        inst_erase_from_parent(cmp);
        made = true;
    }
    return made;
}

// DataLayout::getLargestLegalIntTypeSizeInBits
fn cgp_dl_largest_legal_int_bits() -> i64 {
    var m: i64 = 0;
    for w in dl_native { if (w as i64) > m { m = w as i64; } }
    return m;
}

// swapICmpOperandsToExposeCSEOpportunities
fn cgp_swap_icmp_operands(cmp: i32) -> bool {
    if iop(cmp) != OP_ICMP { return false; }
    let a = op(cmp, 0);
    let b = op(cmp, 1);
    if !ty_is_int(vals[a].ty) || is_constant(a) || is_constant(b) || a == b { return false; }
    var good: i64 = 0;
    var n: i64 = 0;
    var u = vals[a].first_use;
    while u >= 0 {
        n++;
        if n > 128 { return false; }
        let us = uses[u].user;
        if is_inst(us) && iop(us) == OP_SUB {
            if op(us, 0) == b && op(us, 1) == a { good++; }
            else if op(us, 0) == a && op(us, 1) == b { good--; }
        }
        u = uses[u].next;
    }
    if good > 0 {
        // CmpInst::swapOperands: swap and take the swapped predicate
        let p = cgp_icmp_pred(cmp);
        set_op(cmp, 0, b);
        set_op(cmp, 1, a);
        insts[inst_of(cmp)].pred = swapped_pred(p) as u8;
        return true;
    }
    return false;
}

// foldFCmpToFPClassTest
fn cgp_fold_fcmp_to_fp_class_test(cmp: i32) -> bool {
    if iop(cmp) != OP_FCMP { return false; }
    // isFAbsFree is false on X86, so the predicate's legality doesn't matter.
    // fcmpToClassTest(Pred, F, LHS, RHS): RHS must match m_APFloatAllowPoison
    var rc = op(cmp, 1);
    if ty_is_vector(vals[rc].ty) {
        if !is_constant(rc) { return false; }
        rc = cgp_splat_allow_poison(rc);
        if rc < 0 { return false; }
    }
    if vals[rc].kind != VK_CFP { return false; }
    let cv, test = fcmp_to_class_test(cgp_icmp_pred(cmp), inst_func(cmp), op(cmp, 0), rc);
    if cv < 0 { return false; }
    let fc_inf: u64 = 0x204;
    let fc_nan: u64 = 0x3;
    let all: u64 = 0x3FF;
    let nt = (test ^ 0xFFFFFFFFFFFFFFFF) & all;
    if !(test == fc_inf || test == (fc_inf | fc_nan) || nt == fc_inf || nt == (fc_inf | fc_nan)) { return false; }
    // IRBuilder::createIsFPClass(ClassVal, ClassTest)
    irb_set_prefix("");
    irb_set_before(cmp);
    let tc = c_int(T_I32, test as i64);
    let cty = vals[cv].ty as i32;
    let c = irb_intrinsic_call(IID_is_fpclass as i64, [cty], [cv, tc], []);
    rauw(cmp, c);
    cu_recursively_delete_dead(cmp);
    return true;
}

// isRemOfLoopIncrementWithLoopInvariant + foldURemOfLoopIncrement
fn cgp_optimize_urem(rem: i32) -> bool {
    let incr = op(rem, 0);
    let rem_amt = op(rem, 1);
    var pn: i32 = -1;
    var add_inst: i32 = -1;
    var add_off: i32 = -1;
    if is_phi(incr) { pn = incr; }
    else {
        // m_c_NUWAdd(m_Phi(PN), m_Value(AddOffset))
        if !is_inst(incr) || iop(incr) != OP_ADD || (insts[inst_of(incr)].flags & 1) == 0 { return false; }
        if is_phi(op(incr, 0)) { pn = op(incr, 0); add_off = op(incr, 1); }
        else if is_phi(op(incr, 1)) { pn = op(incr, 1); add_off = op(incr, 0); }
        else { return false; }
        add_inst = incr;
    }
    if nops(pn) != 2 { return false; }
    let l = li_loop_for(inst_parent(pn));
    if l < 0 || loop_preheader(l) < 0 || loop_latch(l) < 0 { return false; }
    if !loop_contains(l, inst_parent(rem)) { return false; }
    if !cgp_loop_invariant(l, rem_amt) { return false; }
    if add_off >= 0 && !cgp_loop_invariant(l, add_off) { return false; }
    let inc, step = cgp_get_iv_increment(pn);
    if inc < 0 { return false; }
    if !cgp_m_one(step) { return false; }
    // m_c_NUWAdd(m_Specific(PN), m_Value())
    if !(iop(inc) == OP_ADD && (insts[inst_of(inc)].flags & 1) != 0 && (op(inc, 0) == pn || op(inc, 1) == pn)) { return false; }
    // m_ImmConstant
    if is_constant(rem_amt) && !ic::contains_constant_expression(rem_amt) { return false; }
    // foldURemOfLoopIncrement: the remainder becomes its own induction variable (Start, then +1 wrapping at RemAmt)
    let ph = loop_preheader(l);
    let latch = loop_latch(l);
    var start = phi_value_for_block(pn, ph);
    let sc, sdt, sac, x = cgp_sq_begin();
    if add_inst >= 0 {
        let nsw = (insts[inst_of(add_inst)].flags & FL_NSW) != 0;
        start = simplify_add(start, add_off, nsw, true, sq_new(-1), RECURSION_LIMIT);
    }
    if start >= 0 { start = simplify_urem(start, rem_amt, sq_new(-1), RECURSION_LIMIT); }
    cgp_sq_end(sc, sdt, sac);
    if start < 0 { return false; }
    let ty = vals[rem].ty as i32;
    irb_set_prefix("");
    irb_set_before(pn);
    let nr = irb_phi(ty, 2, "");
    irb_set_before(phi_value_for_block(pn, latch));
    let one = if ty_is_vector(ty) { c_splat(ty, c_int(ty_scalar(ty), 1)) } else { c_int(ty, 1) };
    let ra = irb_binop(OP_ADD, nr, one, "", false);
    if is_inst(ra) { insts[inst_of(ra)].flags = FL_NUW; }
    var rc: i32 = -1;
    if is_constant(ra) && is_constant(rem_amt) { rc = cf_compare(P_EQ, ra, rem_amt); }
    if rc < 0 {
        let ct = if ty_is_vector(ty) { ty_vector(T_I1, ty_count(ty), types[ty].kind == TK_SVEC) } else { T_I1 };
        rc = create_inst(OP_ICMP, ct, [ra, rem_amt]);
        insts[inst_of(rc)].pred = P_EQ as u8;
        irb_insert(rc, "", false);
    }
    let z = c_null(ty);
    var rs: i32 = -1;
    if is_constant(rc) && is_constant(ra) { rs = cf_select(rc, z, ra); }
    if rs < 0 { rs = irb_insert(create_inst(OP_SELECT, ty, [rc, z, ra]), "", false); }
    phi_add_incoming(nr, start, ph);
    phi_add_incoming(nr, rs, latch);
    cgp_fresh_insert(inst_parent(pn));
    cgp_fresh_insert(latch);
    cgp_fresh_insert(inst_parent(rem));
    if add_inst >= 0 { cgp_fresh_insert(inst_parent(add_inst)); }
    cgp_rauw(rem, nr);
    inst_erase_from_parent(rem);
    if add_inst >= 0 && vals[add_inst].first_use < 0 { inst_erase_from_parent(add_inst); }
    return true;
}
fn cgp_loop_invariant(l: i32, v: i32) -> bool {
    if !is_inst(v) { return true; }
    return !loop_contains(l, inst_parent(v));
}

// optimizeCmp: (changed, ModifiedDT)
fn cgp_optimize_cmp(cmp: i32) -> bool, i64 {
    if cgp_sink_cmp_expression(cmp) { return true, CGP_NOT_MODIFY_DT; }
    if iop(cmp) == OP_ICMP {
        if cgp_combine_to_uadd_with_overflow(cmp) { return true, CGP_MODIFY_INST_DT; }
        if cgp_combine_to_usub_with_overflow(cmp) { return true, CGP_MODIFY_INST_DT; }
    }
    if cgp_unfold_power_of2_test(cmp) { return true, CGP_NOT_MODIFY_DT; }
    if cgp_fold_icmp_with_dominating_icmp(cmp) { return true, CGP_NOT_MODIFY_DT; }
    if cgp_swap_icmp_operands(cmp) { return true, CGP_NOT_MODIFY_DT; }
    if cgp_fold_fcmp_to_fp_class_test(cmp) { return true, CGP_NOT_MODIFY_DT; }
    return false, CGP_NOT_MODIFY_DT;
}

// foldICmpWithDominatingICmp: X86's isEqualityCmpFoldedWithSignedCmp is true, so only with -cgp-icmp-eq2icmp-st
fn cgp_fold_icmp_with_dominating_icmp(cmp: i32) -> bool {
    if !flag_bool("cgp-icmp-eq2icmp-st", false) { return false; }
    if iop(cmp) != OP_ICMP || cgp_icmp_pred(cmp) != P_EQ { return false; }
    var u = vals[cmp].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if iop(us) == OP_CONDBR { continue; }
        if iop(us) == OP_SELECT && op(us, 0) == cmp { continue; }
        return false;
    }
    let cbb = inst_parent(cmp);
    let dom = single_pred(cbb);
    if dom < 0 { return false; }
    let t = block_terminator(dom);
    if iop(t) != OP_CONDBR || term_succ(t, 1) != cbb { return false; }
    let dc = op(t, 0);
    if !is_inst(dc) || iop(dc) != OP_ICMP || op(dc, 0) != op(cmp, 0) || op(dc, 1) != op(cmp, 1) { return false; }
    let dp = cgp_icmp_pred(dc);
    if dp != P_SGT && dp != P_SLT { return false; }
    u = vals[cmp].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if iop(us) == OP_CONDBR { cu_swap_successors(us); continue; }
        // SelectInst::swapValues + swapProfMetadata
        cu_use_swap(vals[us].ops + 1, vals[us].ops + 2);
        cu_swap_prof_metadata(us);
    }
    insts[inst_of(cmp)].pred = pred_swapped(dp) as u8;
    return true;
}

// sinkAndCmp0Expression
fn cgp_sink_and_cmp0_expression(andi: i32) -> bool {
    let fu = vals[andi].first_use;
    if fu >= 0 && uses[fu].next < 0 && inst_parent(andi) == inst_parent(uses[fu].user) { return false; }
    let a = op(andi, 0);
    let b = op(andi, 1);
    if !is_cint(a) && !is_cint(b) && cgp_one_use(a) && cgp_one_use(b) { return false; }
    var u = fu;
    while u >= 0 {
        let us = uses[u].user;
        if iop(us) != OP_ICMP { return false; }
        let c = op(us, 1);
        if !is_cint(c) || !ap_is_zero(ci_ap(c)) { return false; }
        u = uses[u].next;
    }
    // isMaskAndCmp0FoldingBeneficial: true on X86
    u = fu;
    while u >= 0 {
        let nu = uses[u].next;
        let user = uses[u].user;
        let ip = if inst_parent(user) == inst_parent(andi) { andi } else { user };
        let na = create_inst(OP_AND, vals[andi].ty, [op(andi, 0), op(andi, 1)]);
        inst_insert_before(na, ip);
        let dl = inst_get_md(andi, 0);
        if dl >= 0 { inst_set_md(na, 0, dl); }
        use_set(u, na);
        u = nu;
    }
    inst_erase_from_parent(andi);
    return true;
}

// despeculateCountZeros: on x86-64 CMOV makes cttz / ctlz cheap to speculate
fn cgp_despeculate_count_zeros(ii: i32) -> bool, i64 {
    if cgp_is_one_int(cb_arg(ii, 1)) { return false, CGP_NOT_MODIFY_DT; }
    let ty = vals[ii].ty;
    let id = inst_iid(ii);
    if (id == IID_cttz && cgp_tl_cheap_cttz(ty)) || (id == IID_ctlz && cgp_tl_cheap_ctlz(ty)) { return false, CGP_NOT_MODIFY_DT; }
    if ty_is_vector(ty) { return false, CGP_NOT_MODIFY_DT; }
    if cgp_known_non_zero(cb_arg(ii, 0)) { return false, CGP_NOT_MODIFY_DT; }
    let bits = ty_bits(ty);
    let start = inst_parent(ii);
    let callb = cgp_split_block_at(start, ii, "cond.false", false);
    cgp_fresh_insert(callb);
    let endb = cgp_split_block_at(callb, inst_next(ii), "cond.end", true);
    cgp_fresh_insert(endb);
    irb_set_prefix("");
    irb_set_before(block_terminator(start));
    irb_dl = inst_get_md(ii, 0);
    var opv = cb_arg(ii, 0);
    if !is_guaranteed_not_to_be_undef_or_poison_no_dt(opv, -1) {
        var nm: u8[>..] = [];
        nm.append(val_name(opv));
        nm.append(".fr");
        opv = irb_insert(create_inst(OP_FREEZE, vals[opv].ty, [opv]), nm, true);
    }
    let zero = c_null(ty);
    let cmp = irb_icmp_cgp(P_EQ, opv, zero, "cmpz");
    let oldt = block_terminator(start);
    let br = create_inst(OP_CONDBR, T_VOID, [cmp, endb, callb]);
    irb_insert(br, "", false);
    inst_erase_from_parent(oldt);
    dtu_apply_updates([DTUpdate { kind: DT_INSERT, from: start, to: endb }]);
    // Builder.SetInsertPoint(EndBlock, EndBlock->begin()) (the head bit) and CreatePHI(Ty, 2, "ctz")
    let pn = new_inst(OP_PHI, ty, 2);
    vals[pn].nops = 0;
    let f = block_first(endb);
    if f >= 0 { inst_insert_before_head(pn, f); } else { block_append_inst(endb, pn); }
    set_name(pn, "ctz");
    if irb_dl >= 0 { inst_set_md(pn, 0, irb_dl); }
    cgp_rauw(ii, pn);
    phi_add_incoming(pn, c_int(ty, bits), start);
    phi_add_incoming(pn, ii, callb);
    set_op(ii, 1, c_true());
    return true, CGP_MODIFY_BB_DT;
}
// IRBuilder<>::CreateICmp (ConstantFolder)
fn irb_icmp_cgp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let r = cf_compare(p, a, b);
        if r >= 0 { return r; }
    }
    let c = create_inst(OP_ICMP, cgp_cmp_result_type(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, name, true);
}

// optimizeCallInst: (changed, ModifiedDT)
fn cgp_optimize_call_inst(ci: i32) -> bool, i64 {
    let bb = inst_parent(ci);
    if vals[cb_callee(ci)].kind == VK_INLINEASM {
        if cgp_optimize_inline_asm_inst(ci) { return true, CGP_NOT_MODIFY_DT; }
    }
    // shouldAlignPointerArgs: false on X86
    let id = inst_iid(ci);
    if id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove || id == IID_memset || id == IID_memset_inline {
        let dest_align = cgp_known_alignment(cb_arg(ci, 0));
        let mid = cgp_call_param_align(ci, 0);
        if mid == 0 || dest_align > mid { ic::cb_set_param_align(ci, 0, dest_align); }
        if id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove {
            let msa = cgp_call_param_align(ci, 1);
            let src_align = cgp_known_alignment(cb_arg(ci, 1));
            if msa == 0 || src_align > msa { ic::cb_set_param_align(ci, 1, src_align); }
        }
    }
    if call_has_fn_attr(ci, AK_Cold) && !should_optimize_for_size_bb(bb, true, true) {
        for k in cb_nargs(ci) {
            let a = cb_arg(ci, k);
            if ty_kind(vals[a].ty) != TK_PTR { continue; }
            if cgp_optimize_memory_inst(ci, a, vals[a].ty, ptr_as(vals[a].ty)) { return true, CGP_NOT_MODIFY_DT; }
        }
    }
    if id != 0 {
        if id == IID_allow_runtime_check || id == IID_allow_ubsan_check || id == IID_experimental_widenable_condition {
            if vals[ci].first_use < 0 { inst_erase_from_parent(ci); return true, CGP_NOT_MODIFY_DT; }
            // resetIteratorIfInvalidatedWhileCalling(BB, replaceAndRecursivelySimplify(CI, true, TLInfo, nullptr))
            let h = cgp_iter_handle();
            cgp_replace_and_recursively_simplify(ci, c_true());
            cgp_iter_check(h, bb);
            return true, CGP_NOT_MODIFY_DT;
        }
        if id == IID_launder_invariant_group || id == IID_strip_invariant_group {
            let av = cb_arg(ci, 0);
            cgp_large_offset_gep_rauw(ci, av);
            cgp_rauw(ci, av);
            inst_erase_from_parent(ci);
            return true, CGP_NOT_MODIFY_DT;
        }
        if id == IID_cttz || id == IID_ctlz { return cgp_despeculate_count_zeros(ci); }
        if id == IID_fshl || id == IID_fshr { return cgp_optimize_funnel_shift(ci), CGP_NOT_MODIFY_DT; }
        if id == IID_masked_gather { return cgp_optimize_gather_scatter_inst(ci, cb_arg(ci, 0)), CGP_NOT_MODIFY_DT; }
        if id == IID_masked_scatter { return cgp_optimize_gather_scatter_inst(ci, cb_arg(ci, 1)), CGP_NOT_MODIFY_DT; }
        if id == IID_masked_load {
            let t = vals[ci].ty;
            if types[t].kind == TK_FVEC && ty_count(t) == 1 {
                let p = cb_arg(ci, 0);
                if cgp_optimize_memory_inst(ci, p, ty_scalar(t), ptr_as(vals[p].ty)) { return true, CGP_NOT_MODIFY_DT; }
            }
            return false, CGP_NOT_MODIFY_DT;
        }
        if id == IID_masked_store {
            let t = vals[cb_arg(ci, 0)].ty;
            if types[t].kind == TK_FVEC && ty_count(t) == 1 {
                let p = cb_arg(ci, 1);
                if cgp_optimize_memory_inst(ci, p, ty_scalar(t), ptr_as(vals[p].ty)) { return true, CGP_NOT_MODIFY_DT; }
            }
            return false, CGP_NOT_MODIFY_DT;
        }
        if id == IID_umul_with_overflow { return cgp_optimize_mul_with_overflow(ci, false); }
        if id == IID_smul_with_overflow { return cgp_optimize_mul_with_overflow(ci, true); }
        // getAddrModeArguments: false on X86
    }
    let callee = called_function(ci);
    if callee < 0 { return false, CGP_NOT_MODIFY_DT; }
    // FortifiedLibCallSimplifier(TLInfo, OnlyLowerUnknownSize = true)
    let fv = cgp_lower_fortified(ci, callee);
    if fv >= 0 {
        cgp_rauw(ci, fv);
        inst_erase_from_parent(ci);
        return true, CGP_NOT_MODIFY_DT;
    }
    // GetUniformReturnValue for an exact definition
    if cgp_has_exact_definition(callee) {
        let rv = cgp_uniform_return_value(callee);
        if rv >= 0 {
            var made = false;
            var u = vals[rv].first_use;
            while u >= 0 {
                let nu = uses[u].next;
                let us = uses[u].user;
                if is_inst(us) && inst_parent(us) == inst_parent(ci) && comes_before(ci, us) {
                    use_set(u, ci);
                    made = true;
                }
                u = nu;
            }
            return made, CGP_NOT_MODIFY_DT;
        }
    }
    return false, CGP_NOT_MODIFY_DT;
}

// getKnownAlignment(V, DL): no context instruction, AC or DT
fn cgp_known_alignment(v: i32) -> i64 {
    let sc, sdt, sac, x = cgp_sq_begin();
    let r = ic::lsa_get_or_enforce_known_alignment(v, 0, -1);
    cgp_sq_end(sc, sdt, sac);
    return r;
}
// CallBase::getParamAlign (call-site attributes only)
fn cgp_call_param_align(ci: i32, k: i64) -> i64 { aset_int_misc(alist_param(insts[inst_of(ci)].attrs, k), AK_Alignment) as i64 }
// Value::stripPointerCasts
fn cgp_strip_pointer_casts(v0: i32) -> i32 {
    var v = v0;
    while true {
        if is_inst(v) && (iop(v) == OP_BITCAST || iop(v) == OP_ADDRSPACECAST) && ty_kind(vals[op(v, 0)].ty) == TK_PTR { v = op(v, 0); continue; }
        if is_cexpr(v) && (cexpr_op(v) == OP_BITCAST || cexpr_op(v) == OP_ADDRSPACECAST) { v = op(v, 0); continue; }
        if is_inst(v) && iop(v) == OP_GEP && cgp_gep_has_all_zero_indices(v) { v = op(v, 0); continue; }
        if is_cexpr(v) && cexpr_op(v) == OP_GEP && cgp_cgep_all_zero(v) { v = op(v, 0); continue; }
        // a call with a `returned` argument
        if is_inst(v) && (iop(v) == OP_CALL || iop(v) == OP_INVOKE || iop(v) == OP_CALLBR) {
            let ra = returned_arg_operand(v);
            if ra >= 0 { v = ra; continue; }
        }
        break;
    }
    return v;
}
fn cgp_cgep_all_zero(g: i32) -> bool {
    for k in 1..nops(g) { let x = op(g, k); if !is_null_value(x) { return false; } }
    return true;
}

// GlobalValue::hasExactDefinition: a definition that isn't mayBeDerefined (weak / linkonce / available_externally
// / interposable)
fn cgp_has_exact_definition(f: i32) -> bool {
    if func_is_decl(f) { return false; }
    let l = globs[glob_of(f)].linkage as i64;
    return !(l == LK_LINKONCE_ANY || l == LK_LINKONCE_ODR || l == LK_WEAK_ANY || l == LK_WEAK_ODR ||
             l == LK_AVAILABLE_EXTERNALLY || l == LK_EXTERN_WEAK || l == LK_COMMON);
}
fn cgp_uniform_return_value(f: i32) -> i32 {
    if ty_kind(ty_fn_ret(globs[glob_of(f)].vty)) != TK_PTR { return -1; }
    var uv: i32 = -1;
    var b = func_first_block(f);
    while b >= 0 {
        let t = block_terminator(b);
        if t >= 0 && iop(t) == OP_RET {
            let v = op(t, 0);
            if vals[v].kind == VK_GVAR {
                if uv < 0 { uv = v; } else if v != uv { return -1; }
            } else {
                return -1;
            }
        }
        b = block_next(b);
    }
    return uv;
}

// FortifiedLibCallSimplifier(TLInfo, OnlyLowerUnknownSize = true).optimizeCall(CI, IRBuilder<>(CI)): the
// replacement or -1. The simplifier is InstCombine's (simplify_libcalls_str.goose) on InstCombine's builder,
// pointed at CI; the instructions it creates go to the InstCombine worklist, which is emptied again here.
fn cgp_lower_fortified(ci: i32, callee: i32) -> i32 {
    let lf = tli_get_libfunc(callee);
    if lf < 0 { return -1; }
    let is_ccc = ic::is_calling_conv_c_compatible(insts[inst_of(ci)].cc as i64, insts[inst_of(ci)].ty2, inst_func(ci));
    let save_bb = ic::icb_bb;
    let save_pos = ic::icb_pos;
    let save_head = ic::icb_head;
    let save_dl = ic::icb_dl;
    let save_fmf = ic::icb_fmf;
    let save_ci = ic::lcs_ci;
    ic::icb_set_insert_point(ci);
    ic::icb_fmf = 0;
    ic::lcs_ci = ci;
    ic::fortified_only_lower_unknown_size = true;
    let v = ic::fortified_optimize_call(ci, lf as i64, is_ccc);
    ic::fortified_only_lower_unknown_size = false;
    ic::icb_bb = save_bb;
    ic::icb_pos = save_pos;
    ic::icb_head = save_head;
    ic::icb_dl = save_dl;
    ic::icb_fmf = save_fmf;
    ic::lcs_ci = save_ci;
    for x in ic::icw_def { ic::icw_in_def[x] = false; }
    ic::icw_def.clear();
    return v;
}

// isIntrinsicOrLFToBeTailCalled
fn cgp_is_intrinsic_or_lf_to_be_tail_called(ci: i32) -> bool {
    let id = inst_iid(ci);
    if id != 0 { return id == IID_memset || id == IID_memcpy || id == IID_memmove; }
    let callee = called_function(ci);
    if callee < 0 { return false; }
    let lf = tli_get_libfunc(callee);
    return lf == LF_strcpy || lf == LF_strncpy || lf == LF_strcat || lf == LF_strncat;
}

// dupRetToEnableTailCallOpts: (changed, ModifiedDT)
fn cgp_dup_ret_to_enable_tail_call_opts(bb: i32) -> bool, i64 {
    let reti = block_terminator(bb);
    if reti < 0 || iop(reti) != OP_RET { return false, CGP_NOT_MODIFY_DT; }
    var pn: i32 = -1;
    var evi: i32 = -1;
    var bci: i32 = -1;
    var v: i32 = if nops(reti) > 0 { op(reti, 0) } else { -1 };
    if v >= 0 {
        if is_inst(v) && iop(v) == OP_BITCAST { bci = v; v = op(v, 0); }
        if is_inst(v) && iop(v) == OP_EXTRACTVALUE {
            evi = v;
            v = op(v, 0);
            let ii = inst_of(evi);
            for k in insts[ii].naux { if ints[insts[ii].aux + k] != 0 { return false, CGP_NOT_MODIFY_DT; } }
        }
        if is_phi(v) { pn = v; }
    }
    if pn >= 0 && inst_parent(pn) != bb { return false, CGP_NOT_MODIFY_DT; }
    var fake_uses: i32[>..<] = [];
    var bi = first_non_phi(bb);
    while true {
        if bi == bci || bi == evi { bi = inst_next(bi); continue; }
        let id = inst_iid(bi);
        if id == IID_pseudoprobe { bi = inst_next(bi); continue; }
        // isLifetimeEndOrBitCastFor
        var lt = bi;
        if iop(bi) == OP_BITCAST && cgp_one_use(bi) { lt = uses[vals[bi].first_use].user; }
        if is_inst(lt) && inst_iid(lt) == IID_lifetime_end { bi = inst_next(bi); continue; }
        if id == IID_fake_use {
            if !is_phi(cb_arg(bi, 0)) { fake_uses.push(bi); }
            bi = inst_next(bi);
            continue;
        }
        break;
    }
    if bi != reti { return false, CGP_NOT_MODIFY_DT; }
    let fv = block_func(bb);
    var tcbbs: i32[>..<] = [];
    var calls: i32[>..<] = [];
    if pn >= 0 {
        for k in nops(pn) {
            let incoming = cgp_strip_pointer_casts(phi_value(pn, k));
            var ci: i32 = if is_inst(incoming) && iop(incoming) == OP_CALL { incoming } else { -1 };
            let pred = phi_block(pn, k);
            if ci >= 0 && cgp_one_use(ci) && inst_parent(ci) == pred && cgp_may_be_permitted_as_tail_call(fv, ci, reti) {
                tcbbs.push(pred);
                calls.push(ci);
            } else {
                ci = -1;
                if pred >= 0 && cgp_single_succ(pred) == bb {
                    let pv = inst_prev(block_terminator(pred));
                    if pv >= 0 && iop(pv) == OP_CALL { ci = pv; }
                }
                if ci >= 0 && vals[ci].first_use < 0 && cgp_is_intrinsic_or_lf_to_be_tail_called(ci) &&
                   incoming == cb_arg(ci, 0) && cgp_may_be_permitted_as_tail_call(fv, ci, reti) {
                    tcbbs.push(pred);
                    calls.push(ci);
                }
            }
        }
    } else {
        var visited: i32[>..<] = [];
        var ps: i32[>..<] = [];
        cu_preds(bb, ps);
        for pred in ps {
            if cgp_pos(visited, pred) >= 0 { continue; }
            visited.push(pred);
            let pi = inst_prev(block_last(pred));
            if pi >= 0 {
                if iop(pi) == OP_CALL && vals[pi].first_use < 0 && cgp_may_be_permitted_as_tail_call(fv, pi, reti) {
                    if v < 0 || cf_is_undef(v) || (cgp_is_intrinsic_or_lf_to_be_tail_called(pi) && v == cb_arg(pi, 0)) {
                        tcbbs.push(pred);
                        calls.push(pi);
                    }
                }
            }
        }
    }
    var changed = false;
    var mdt = CGP_NOT_MODIFY_DT;
    for tb in tcbbs {
        let t = block_terminator(tb);
        if iop(t) != OP_BR || term_succ(t, 0) != bb { continue; }
        tre_fold_return_into_uncond_branch(reti, bb, tb);
        let fb = bfi_freq(bb);
        let ft = bfi_freq(tb);
        bfi_set_freq(bb, if fb >= ft { fb - ft } else { 0 });
        mdt = CGP_MODIFY_BB_DT;
        changed = true;
    }
    if changed && !cu_has_address_taken(bb) && pred_count(bb) == 0 {
        for c in calls {
            for fu in fake_uses {
                let cl = inst_clone(fu);
                inst_insert_before(cl, c);
            }
        }
        dtu_delete_bb(bb);
    }
    return changed, mdt;
}

fn cgp_may_be_permitted_as_tail_call(fv: i32, ci: i32, reti: i32) -> bool {
    return cgp_tl_may_be_emitted_as_tail_call(ci) && cgp_attributes_permit_tail_call(fv, ci);
}

// replaceAndRecursivelySimplify(I, SimpleV, TLI, DT = nullptr, AC = nullptr) (InstructionSimplify.cpp)
fn cgp_replace_and_recursively_simplify(i0: i32, simple: i32) {
    var wl: i32[>..<] = [];
    var u = vals[i0].first_use;
    while u >= 0 { let us = uses[u].user; if us != i0 && cgp_pos(wl, us) < 0 { wl.push(us); } u = uses[u].next; }
    rauw(i0, simple);
    if !inst_is_eh_pad(i0) && !is_terminator_op(iop(i0)) && !inst_may_have_side_effects(i0) { inst_erase_from_parent(i0); }
    var idx: i64 = 0;
    while idx < wl.len {
        let i = wl[idx];
        idx++;
        let sv = cgp_simplify_phi(i);
        if sv < 0 { continue; }
        var w = vals[i].first_use;
        while w >= 0 { let us = uses[w].user; if cgp_pos(wl, us) < 0 { wl.push(us); } w = uses[w].next; }
        rauw(i, sv);
        if !inst_is_eh_pad(i) && !is_terminator_op(iop(i)) && !inst_may_have_side_effects(i) { inst_erase_from_parent(i); }
    }
}
