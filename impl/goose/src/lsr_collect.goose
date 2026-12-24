// LoopStrengthReduce, part 2: port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp (LSRInstance::
// OptimizeShadowIV, FindIVUserForCond, OptimizeMax, OptimizeLoopTermCond, reconcileNewOffset, getUse, DeleteUse,
// FindUseWithSimilarFormula, CollectInterestingTypesAndFactors) and the parts of llvm/lib/Analysis/IVUsers.cpp
// ivusers.goose leaves out (IVUsers::getExpr, findAddRecForLoop, getStride, AddUser, IVStrideUse::
// transformToPostInc / setUser; an IVStrideUse whose user is deleted leaves the list, as its CallbackVH does:
// lsr_iu_live).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import apint;
import pm;
import domtree;
import loopinfo;
import scev;
import scev_create;
import scev_eval;
import scev_btc;
import ivusers;
import tti;
import tti_x86;
import salvage;
import constfold;
import apfloat;
import ic_casts2;
import lsr;
import lsr_chain;

// ---------------------------------------------------------------------------------------------
// IVUsers extras

fn lsr_iu_live(k: i64) -> bool { let u = iu_uses[k].user; u >= 0 && !is_dead(u) }
// the use's PostIncLoops as the normalization loop set
fn lsr_iu_set_norm_loops(k: i64) {
    sc_norm_loops.clear();
    let x = iu_uses[k];
    for j in x.npl { sc_norm_loops.push(iu_pl(k, j as i64)); }
}
// IVUsers::getExpr(IU): normalizeForPostIncUse(getSCEV(Operand), PostIncLoops) (-1 if not invertible)
fn lsr_iu_get_expr(k: i64) -> i32 {
    let r = sc_get_scev(iu_uses[k].oper);
    lsr_iu_set_norm_loops(k);
    let s = sc_normalize_for_post_inc_use(r, true);
    sc_norm_loops.clear();
    return s;
}
// findAddRecForLoop(S, L)
recursive fn lsr_find_addrec_for_loop(s: i32, l: i32) -> i32 {
    if sc_is_addrec(s) {
        if sc_loop(s) == l { return s; }
        return lsr_find_addrec_for_loop(sc_op(s, 0), l);
    }
    if sc_kind(s) == SC_ADD {
        for k in sc_nops(s) { let ar = lsr_find_addrec_for_loop(sc_op(s, k), l); if ar >= 0 { return ar; } }
        return -1;
    }
    return -1;
}
// IVUsers::getStride(IU, L)
fn lsr_iu_get_stride(k: i64, l: i32) -> i32 {
    let s = lsr_iu_get_expr(k);
    if s < 0 { return -1; }
    let ar = lsr_find_addrec_for_loop(s, l);
    if ar >= 0 { return sc_get_step_recurrence(ar); }
    return -1;
}
// IVStrideUse::transformToPostInc(L)
fn lsr_iu_transform_to_post_inc(k: i64, l: i32) {
    let x = iu_uses[k];
    for j in x.npl { if iu_pl(k, j as i64) == l { return; } }
    if x.npl == 0 { iu_uses[k].pl0 = l; iu_uses[k].npl = 1; return; }
    if x.npl == 1 { iu_uses[k].pl1 = l; iu_uses[k].npl = 2; return; }
    // a third or later loop: the extras move to a new run at the end of the pool
    let at = iu_plx.len as i32;
    for j in 2..(x.npl as i64) { iu_plx.push(iu_pl(k, j)); }
    iu_plx.push(l);
    iu_uses[k].plx = at;
    iu_uses[k].npl = x.npl + 1;
}
// IVUsers::AddUser(User, Operand)
fn lsr_iu_add_user(user: i32, oper: i32) -> i64 {
    iu_uses.push(IUse { user: user, oper: oper, pl0: -1, pl1: -1, npl: 0, plx: -1 });
    return iu_uses.len - 1;
}

// ---------------------------------------------------------------------------------------------
// OptimizeShadowIV

var lsr_changed: bool = false;

fn lsr_optimize_shadow_iv() {
    let btc = sc_get_backedge_taken_count(lsr_l, BTC_EXACT);
    if sc_is_cnc(btc) { return; }
    for k in iu_uses.len {
        if !lsr_iu_live(k) { continue; }
        let shadow = iu_uses[k].user;
        var dest: i32 = -1;
        var signed = false;
        if iop(shadow) == OP_UITOFP { signed = false; dest = vals[shadow].ty as i32; }
        else if iop(shadow) == OP_SITOFP { signed = true; dest = vals[shadow].ty as i32; }
        if dest < 0 { continue; }
        if !tti_is_type_legal(dest) { continue; }
        let ph = op(shadow, 0);
        if !is_phi(ph) { continue; }
        if nops(ph) != 2 { continue; }
        let ar = sc_get_scev(ph);
        if !sc_is_addrec(ar) { continue; }
        if signed && !sc_has_nsw(ar) { continue; }
        if !signed && !sc_has_nuw(ar) { continue; }
        let src = vals[ph].ty as i32;
        let mantissa = ic::fp_mantissa_width(dest);
        if mantissa == -1 { continue; }
        if sc_type_bits(src) > mantissa { continue; }
        var entry: i64 = 1;
        var latch: i64 = 0;
        if phi_block(ph, 0) == loop_preheader(lsr_l) { entry = 0; latch = 1; }
        let init = phi_value(ph, entry);
        if !is_cint(init) { continue; }
        let iap = ci_ap(init);
        let ninit = c_fp_from_f64(dest, if signed { ap_sext64(iap) as f64 } else { ap_zext64(iap) as f64 });
        let incr = phi_value(ph, latch);
        if !is_inst(incr) || !is_binary_op(iop(incr)) { continue; }
        if iop(incr) != OP_ADD && iop(incr) != OP_SUB { continue; }
        var c: i32 = -1;
        if op(incr, 0) == ph { c = op(incr, 1); }
        else if op(incr, 1) == ph { c = op(incr, 0); }
        else { continue; }
        if !is_cint(c) { continue; }
        let cap = ci_ap(c);
        if ap_is_zero(cap) || ap_is_neg(cap) { continue; }
        // PHINode::Create(DestTy, 2, "IV.S.", PH)
        let nph = new_inst(OP_PHI, dest, 2);
        vals[nph].nops = 0;
        inst_insert_before(nph, ph);
        set_name(nph, "IV.S.");
        let pdl = inst_get_md(ph, 0);
        if pdl >= 0 { inst_set_md(nph, 0, pdl); }
        let cfp = c_fp_from_f64(dest, ap_zext64(cap) as f64);
        let ninc = create_inst(if iop(incr) == OP_ADD { OP_FADD } else { OP_FSUB }, dest, [nph, cfp]);
        inst_insert_before(ninc, incr);
        set_name(ninc, "IV.S.next.");
        let idl = inst_get_md(incr, 0);
        if idl >= 0 { inst_set_md(ninc, 0, idl); }
        phi_add_incoming(nph, ninit, phi_block(ph, entry));
        phi_add_incoming(nph, ninc, phi_block(ph, latch));
        rauw(shadow, nph);
        inst_erase_from_parent(shadow);
        lsr_changed = true;
        break;
    }
}

// FindIVUserForCond(Cond, CondUse): the IVUsers index or -1
fn lsr_find_iv_user_for_cond(cond: i32) -> i64 {
    for k in iu_uses.len { if lsr_iu_live(k) && iu_uses[k].user == cond { return k; } }
    return -1;
}

// OptimizeMax(Cond, CondUse): the (possibly new) condition
fn lsr_optimize_max(cond: i32, cu: i64) -> i32 {
    let p = insts[inst_of(cond)].pred as i64;
    if p != P_EQ && p != P_NE { return cond; }
    let sel = op(cond, 1);
    if !(is_inst(sel) && iop(sel) == OP_SELECT) || !cgp_one_use_lsr(sel) { return cond; }
    let btc = sc_get_backedge_taken_count(lsr_l, BTC_EXACT);
    if sc_is_cnc(btc) { return cond; }
    let one = sc_get_one(sc_ty(btc));
    let ic = sc_add(one, btc);
    if ic != sc_get_scev(sel) { return cond; }
    // the max: smax backedge-taken count (SLE), smax / umax iteration count (SLT / ULT)
    var pr: i64 = -1;
    var mx: i32 = -1;
    if sc_kind(btc) == SC_SMAX { pr = P_SLE; mx = btc; }
    else if sc_kind(ic) == SC_SMAX { pr = P_SLT; mx = ic; }
    else if sc_kind(ic) == SC_UMAX { pr = P_ULT; mx = ic; }
    else { return cond; }
    if sc_nops(mx) != 2 { return cond; }
    let ml = sc_op(mx, 0);
    let mr = sc_op(mx, 1);
    let true_when_eq = pr == P_SLE;
    if true_when_eq { if !(sc_is_const(ml) && ap_is_zero(sc_ap(ml))) { return cond; } }
    else if ml != one { return cond; }
    // m_scev_AffineAddRec(m_scev_SpecificInt(1), m_scev_SpecificInt(1))
    let iv = sc_get_scev(op(cond, 0));
    if !(sc_is_addrec(iv) && sc_nops(iv) == 2 && lsr_sc_is_int(sc_op(iv, 0), 1) && lsr_sc_is_int(sc_op(iv, 1), 1)) { return cond; }
    var nrhs: i32 = -1;
    if true_when_eq {
        // AddOperator (instruction or constant expression) with a ConstantInt 1 as its second operand
        for k in 1..3 {
            let bo = op(sel, k);
            let is_add = (is_inst(bo) && iop(bo) == OP_ADD) || (is_cexpr(bo) && cexpr_op(bo) == OP_ADD);
            if is_add && is_cint(op(bo, 1)) && ap_is_one(ci_ap(op(bo, 1))) && sc_get_scev(op(bo, 0)) == mr { nrhs = op(bo, 0); }
        }
        if nrhs < 0 { return cond; }
    } else if sc_get_scev(op(sel, 1)) == mr { nrhs = op(sel, 1); }
    else if sc_get_scev(op(sel, 2)) == mr { nrhs = op(sel, 2); }
    else if sc_is_unknown(mr) { nrhs = sc_value(mr); }
    else { return cond; }
    if p == P_EQ {
        // CmpInst::getInversePredicate
        pr = if pr == P_SLE { P_SGT } else if pr == P_SLT { P_SGE } else { P_UGE };
    }
    // new ICmpInst(Cond, Pred, Cond->getOperand(0), NewRHS, "scmp")
    let nc = create_inst(OP_ICMP, vals[cond].ty as i32, [op(cond, 0), nrhs]);
    insts[inst_of(nc)].pred = pr as u8;
    inst_insert_before(nc, cond);
    set_name(nc, "scmp");
    let dl = inst_get_md(cond, 0);
    if dl >= 0 { inst_set_md(nc, 0, dl); }
    rauw(cond, nc);
    iu_uses[cu].user = nc;
    let cmp = op(sel, 0);
    inst_erase_from_parent(cond);
    inst_erase_from_parent(sel);
    if is_inst(cmp) && vals[cmp].first_use < 0 {
        salvage_debug_info(cmp);
        inst_erase_from_parent(cmp);
    }
    return nc;
}
fn lsr_sc_is_int(s: i32, v: u64) -> bool { sc_is_const(s) && ap_active_bits(sc_ap(s)) <= 64 && ap_zext64(sc_ap(s)) == v }
fn cgp_one_use_lsr(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }

// OptimizeLoopTermCond: sets lsr_iv_inc_pos
var lsr_iv_inc_pos: i32 = -1;
fn lsr_optimize_loop_term_cond() {
    let latch = loop_latch(lsr_l);
    var exiting: i32[>..<] = [];
    loop_exiting_blocks(lsr_l, exiting);
    var has = false;
    for e in exiting { if e == latch { has = true; } }
    if !has { lsr_iv_inc_pos = block_terminator(latch); return; }
    var post_incs: i32[>..<] = [];
    for eb in exiting {
        let tb = block_terminator(eb);
        if iop(tb) != OP_CONDBR { continue; }
        var cond = op(tb, 0);
        var extract = -1;
        if is_inst(cond) && iop(cond) == OP_EXTRACTELEMENT { extract = cond; cond = op(cond, 0); }
        if !is_inst(cond) { continue; }
        var cu = lsr_find_iv_user_for_cond(cond);
        if cu < 0 { continue; }
        if iop(cond) == OP_ICMP { cond = lsr_optimize_max(cond, cu); }
        if !dt_dominates_block(DT_DOM, eb, latch) { continue; }
        var decline = false;
        if latch != eb {
            for k in iu_uses.len {
                if !lsr_iu_live(k) || k == cu { continue; }
                if dt_properly_dominates_block(DT_DOM, inst_parent(iu_uses[k].user), eb) { continue; }
                var a = lsr_iu_get_stride(cu, lsr_l);
                var b = lsr_iu_get_stride(k, lsr_l);
                if a < 0 || b < 0 { continue; }
                if sc_type_bits(sc_ty(a)) != sc_type_bits(sc_ty(b)) {
                    if sc_type_bits(sc_ty(a)) > sc_type_bits(sc_ty(b)) { b = sc_get_sign_extend(b, sc_ty(a), 0); }
                    else { a = sc_get_sign_extend(a, sc_ty(b), 0); }
                }
                let d = lsr_exact_sdiv(b, a, false);
                if d >= 0 && sc_is_const(d) {
                    let c = sc_ap(d);
                    if ap_is_one(c) || ap_is_all_ones(c) { decline = true; break; }
                    if ap_sig_bits(c) >= 64 || ap_is_min_signed(c) { decline = true; break; }
                    let ui = iu_uses[k].user;
                    let uo = iu_uses[k].oper;
                    if lsr_is_address_use(ui, uo) {
                        let mty, mas = lsr_get_access_type(ui, uo);
                        let scale = ap_sext64(c);
                        if lsr_tti_legal_am(mty, -1, 0, true, scale, mas) { decline = true; break; }
                        if lsr_tti_legal_am(mty, -1, 0, true, 0 - scale, mas) { decline = true; break; }
                    }
                }
            }
        }
        if decline { continue; }
        if iop(cond) == OP_ICMP || iop(cond) == OP_FCMP {
            if inst_next(cond) != tb && extract < 0 {
                if cgp_one_use_lsr(cond) {
                    inst_move_before(cond, tb);
                } else {
                    let old = cond;
                    let nc = inst_clone(old);
                    var nm: u8[>..] = [];
                    nm.append(val_name(loop_header(lsr_l)));
                    nm.append(".termcond");
                    inst_insert_before(nc, tb);
                    set_name(nc, nm);
                    cu = lsr_iu_add_user(nc, iu_uses[cu].oper);
                    for j in nops(tb) { if op(tb, j) == old { set_op(tb, j, nc); } }
                    cond = nc;
                }
            }
        }
        lsr_iu_transform_to_post_inc(cu, lsr_l);
        lsr_changed = true;
        if cgp_pos_lsr(post_incs, cond) < 0 { post_incs.push(cond); }
    }
    lsr_iv_inc_pos = block_terminator(loop_latch(lsr_l));
    for i in post_incs { lsr_iv_inc_pos = lsr_find_ncd_inst(lsr_iv_inc_pos, i); }
}
fn cgp_pos_lsr(xs: i32[>..<]&, v: i32) -> i64 { for x, i in xs { if x == v { return i; } } return -1; }

// DominatorTree::findNearestCommonDominator(Instruction *I1, Instruction *I2)
fn lsr_find_ncd_inst(a: i32, b: i32) -> i32 {
    let ba = inst_parent(a);
    let bb = inst_parent(b);
    if ba != bb {
        let d = dt_find_ncd(DT_DOM, ba, bb);
        if d == ba { return a; }
        if d == bb { return b; }
        return block_terminator(d);
    }
    return if comes_before_lsr(a, b) { a } else { b };
}
fn comes_before_lsr(a: i32, b: i32) -> bool {
    var x = inst_next(a);
    while x >= 0 { if x == b { return true; } x = inst_next(x); }
    return false;
}

// ---------------------------------------------------------------------------------------------
// Uses

// UseMap: (Expr, Kind) -> LUIdx
var lsr_usemap = hm_new();

// reconcileNewOffset(LU, NewOffset, HasBaseReg, Kind, AccessTy)
fn lsr_reconcile_new_offset(u: i64, noff: i64, has_base: bool, kind: i32, mty: i32, mas: i64) -> bool {
    var nmin = lsr_uses[u].minoff;
    var nmax = lsr_uses[u].maxoff;
    var nty = mty;
    var nas = mas;
    if lsr_uses[u].kind != kind { return false; }
    if kind == LU_ADDRESS {
        if mty != lsr_uses[u].mty { nty = T_VOID; }
    }
    if noff < lsr_uses[u].minoff {
        if !lsr_is_always_foldable(kind, nty, nas, -1, ((lsr_uses[u].maxoff as! u64) - (noff as! u64)) as! i64, has_base) { return false; }
        nmin = noff;
    } else if noff > lsr_uses[u].maxoff {
        if !lsr_is_always_foldable(kind, nty, nas, -1, ((noff as! u64) - (lsr_uses[u].minoff as! u64)) as! i64, has_base) { return false; }
        nmax = noff;
    }
    lsr_uses[u].minoff = nmin;
    lsr_uses[u].maxoff = nmax;
    lsr_uses[u].mty = nty;
    lsr_uses[u].mas = nas;
    return true;
}

// getUse(Expr, Kind, AccessTy): (LUIdx, Offset, the rewritten Expr)
fn lsr_get_use(expr0: i32, kind: i32, mty: i32, mas: i64) -> i64, i64, i32 {
    var expr = expr0;
    let copy = expr;
    var off, e2 = lsr_extract_immediate(expr);
    expr = e2;
    if !lsr_is_always_foldable(kind, mty, mas, -1, off, true) {
        expr = copy;
        off = 0;
    }
    let key = hk2(expr, kind);
    if hm_has(lsr_usemap, key) {
        let u = hm_get(lsr_usemap, key, -1);
        if lsr_reconcile_new_offset(u, off, true, kind, mty, mas) { return u, off, expr; }
    }
    let u = lu_new(kind, mty, mas);
    hm_put(lsr_usemap, key, u);
    lsr_uses[u].minoff = off;
    lsr_uses[u].maxoff = off;
    return u, off, expr;
}

// DeleteUse(LU, LUIdx)
fn lsr_delete_use(u: i64) {
    let last = lsr_uses.len - 1;
    if u != last {
        let t = lsr_uses[u];
        lsr_uses[u] = lsr_uses[last];
        lsr_uses[last] = t;
    }
    lsr_uses.pop();
    ru_swap_and_drop_use(u, lsr_uses.len);
}

// FindUseWithSimilarFormula(OrigF, OrigLU): -1 = nullptr
fn lsr_find_use_with_similar_formula(of: LF, ou: i64) -> i64 {
    let o = lsr_uses[ou];
    for u in lsr_uses.len {
        let x = lsr_uses[u];
        if u != ou && x.kind != LU_ICMPZERO && x.kind == o.kind && x.mty == o.mty && x.mas == o.mas &&
           lu_has_formula_with_same_regs(u, of) {
            for k in lu_nf(u) {
                let f = lu_f(u, k);
                if lsr_same_base_regs(f, of) && f.sreg == of.sreg && f.gv == of.gv && f.scale == of.scale && f.unf == of.unf {
                    if f.boff == 0 { return u; }
                    break;
                }
            }
        }
    }
    return -1;
}
fn lsr_same_base_regs(a: LF, b: LF) -> bool {
    if a.n != b.n { return false; }
    for k in a.n { if lf_reg(a, k) != lf_reg(b, k) { return false; } }
    return true;
}

// ---------------------------------------------------------------------------------------------
// CollectInterestingTypesAndFactors

var lsr_factors: i64[>..<];     // a SetVector
var lsr_types: i32[>..<];       // a SmallSetVector

fn lsr_collect_interesting_types_and_factors() {
    var strides: i32[>..<] = [];
    var wl: i32[>..<] = [];
    for k in iu_uses.len {
        if !lsr_iu_live(k) { continue; }
        let e = lsr_iu_get_expr(k);
        if e < 0 { continue; }
        let t = sc_effective_ty(sc_ty(e));
        if cgp_pos_lsr(lsr_types, t) < 0 { lsr_types.push(t); }
        wl.push(e);
        while wl.len > 0 {
            let s = wl.pop();
            if sc_is_addrec(s) {
                if sc_loop(s) == lsr_l {
                    let st = sc_get_step_recurrence(s);
                    if cgp_pos_lsr(strides, st) < 0 { strides.push(st); }
                }
                wl.push(sc_op(s, 0));
            } else if sc_kind(s) == SC_ADD {
                for j in sc_nops(s) { wl.push(sc_op(s, j)); }
            }
        }
    }
    for i in strides.len {
        for j in i + 1..strides.len {
            var olds = strides[i];
            var news = strides[j];
            if sc_type_bits(sc_ty(olds)) != sc_type_bits(sc_ty(news)) {
                if sc_type_bits(sc_ty(olds)) > sc_type_bits(sc_ty(news)) { news = sc_get_sign_extend(news, sc_ty(olds), 0); }
                else { olds = sc_get_sign_extend(olds, sc_ty(news), 0); }
            }
            let f1 = lsr_exact_sdiv(news, olds, true);
            if f1 >= 0 && sc_is_const(f1) {
                if ap_sig_bits(sc_ap(f1)) <= 64 && !sc_is_zero(f1) { lsr_factor_insert(ap_sext64(sc_ap(f1))); }
            } else {
                let f2 = lsr_exact_sdiv(olds, news, true);
                if f2 >= 0 && sc_is_const(f2) {
                    if ap_sig_bits(sc_ap(f2)) <= 64 && !sc_is_zero(f2) { lsr_factor_insert(ap_sext64(sc_ap(f2))); }
                }
            }
        }
    }
    if lsr_types.len == 1 { lsr_types.clear(); }
}
fn lsr_factor_insert(f: i64) {
    for x in lsr_factors { if x == f { return; } }
    lsr_factors.push(f);
}

// ---------------------------------------------------------------------------------------------
// Fixups and initial formulae

var lsr_baseline: LsrCost;
var lsr_hwloop: bool = false;

// CountRegisters(F, LUIdx)
fn lsr_count_registers(f: LF, u: i64) {
    if f.sreg >= 0 { ru_count_register(f.sreg, u); }
    for k in f.n { ru_count_register(lf_reg(f, k), u); }
}
// InsertFormula(LU, LUIdx, F)
fn lsr_insert_formula(u: i64, f: LF) -> bool {
    if !lu_insert_formula(u, f, lsr_l) { return false; }
    lsr_count_registers(f, u);
    return true;
}
// InsertInitialFormula(S, LU, LUIdx)
fn lsr_insert_initial_formula(s: i32, u: i64) {
    if !sx_is_safe_to_expand(s) { lsr_uses[u].rigid = true; }
    var f = lf_new();
    lf_initial_match(f, s, lsr_l);
    lsr_insert_formula(u, f);
}
// InsertSupplementalFormula(S, LU, LUIdx)
fn lsr_insert_supplemental_formula(s: i32, u: i64) {
    var f = lf_new();
    lf_push_reg(f, s);
    f.has_base = true;
    lsr_insert_formula(u, f);
}
// IsFixupExecutedEachIncrement(LF)
fn lsr_is_fixup_executed_each_increment(fx: LFX) -> bool {
    return dt_dominates_block(DT_DOM, inst_parent(fx.user), inst_parent(lsr_iv_inc_pos));
}
fn lsr_last_formula(u: i64) -> LF { lu_f(u, lu_nf(u) - 1) }

// CollectFixupsAndInitialFormulae (canSaveCmp is false on X86)
fn lsr_collect_fixups_and_initial_formulae() {
    // Regs (shared by every use) and an empty VisitedRegs
    lsr_regs_mode = 0;
    hm_clear(lsr_regs_hm);
    hm_clear(lsr_visited);
    var visited_lu = hm_new();
    for k in iu_uses.len {
        if !lsr_iu_live(k) { continue; }
        let user = iu_uses[k].user;
        let oper = iu_uses[k].oper;
        var use_id: i32 = -1;
        for j in nops(user) { if op(user, j) == oper { use_id = vals[user].ops + j as i32; break; } }
        if use_id < 0 { fatal("loop-reduce: cannot find IV operand"); }
        if hm_has(lsr_ivinc_set, use_id as u64) { continue; }
        var kind = LU_BASIC;
        var mty: i32 = -1;
        var mas: i64 = LSR_UNKNOWN_AS;
        if lsr_is_address_use(user, oper) {
            kind = LU_ADDRESS;
            let t, a = lsr_get_access_type(user, oper);
            mty = t;
            mas = a;
        }
        var s = lsr_iu_get_expr(k);
        if s < 0 { continue; }
        if iop(user) == OP_ICMP {
            let p = insts[inst_of(user)].pred as i64;
            if p == P_EQ || p == P_NE {
                var nv = op(user, 1);
                if nv == oper {
                    set_op(user, 1, op(user, 0));
                    set_op(user, 0, nv);
                    nv = op(user, 1);
                    lsr_changed = true;
                }
                var n = sc_get_scev(nv);
                let nptr = ty_kind(vals[nv].ty as i32) == TK_PTR;
                if sc_is_loop_invariant(n, lsr_l) && sx_is_safe_to_expand(n) &&
                   (!nptr || sc_get_pointer_base(n) == sc_get_pointer_base(s)) {
                    lsr_iu_set_norm_loops(k);
                    n = sc_normalize_for_post_inc_use(n, true);
                    sc_norm_loops.clear();
                    if n < 0 { continue; }
                    kind = LU_ICMPZERO;
                    s = sc_minus(n, s);
                } else if lsr_loop_invariant_value(nv) && (!is_inst(nv) || dt_value_dominates_block_lsr(nv, loop_header(lsr_l))) && !nptr {
                    n = sc_get_unknown(nv);
                    lsr_iu_set_norm_loops(k);
                    n = sc_normalize_for_post_inc_use(n, true);
                    sc_norm_loops.clear();
                    if n < 0 { continue; }
                    kind = LU_ICMPZERO;
                    s = sc_minus(n, s);
                }
                let nf = lsr_factors.len;
                for j in nf { if lsr_factors[j] != -1 { lsr_factor_insert(((0 as u64) - (lsr_factors[j] as! u64)) as! i64); } }
                lsr_factor_insert(-1);
            }
        }
        let u, off, s2 = lsr_get_use(s, kind, mty, mas);
        s = s2;
        let fid = lu_new_fixup(u);
        let x = iu_uses[k];
        let pat = lsr_pil.len as i32;
        for j in x.npl { lsr_pil.push(iu_pl(k, j as i64)); }
        lsr_fx[fid] = LFX { user: user, oper: oper, pil: pat, npil: x.npl, off: off };
        let fx = lsr_fx[fid];
        lsr_uses[u].all_out = lsr_uses[u].all_out && lfx_is_use_fully_outside_loop(fx, lsr_l);
        lsr_uses[u].all_uncond = lsr_uses[u].all_uncond && lsr_is_fixup_executed_each_increment(fx);
        if !hm_has(visited_lu, u as u64) && !lfx_is_use_fully_outside_loop(fx, lsr_l) {
            var f = lf_new();
            lf_initial_match(f, s, lsr_l);
            lc_rate_formula(lsr_baseline, f, u, lsr_hwloop, false);
            hm_put(visited_lu, u as u64, 1);
        }
        if lu_nf(u) == 0 {
            lsr_insert_initial_formula(s, u);
            lsr_count_registers(lsr_last_formula(u), u);
        }
    }
}
// L->isLoopInvariant(V): not an instruction of the loop
fn lsr_loop_invariant_value(v: i32) -> bool { !is_inst(v) || !loop_contains(lsr_l, inst_parent(v)) }
// DT.dominates(Instruction, BasicBlock)
fn dt_value_dominates_block_lsr(i: i32, bb: i32) -> bool { dt_inst_dominates_block(i, bb) }

// CollectLoopInvariantFixupsAndFormulae (AMK is AMK_None on X86)
fn lsr_collect_loop_invariant_fixups_and_formulae() {
    var wl: i32[>..<] = [];
    for r in lsr_ru_seq { wl.push(r); }
    var visited = hm_new();
    let fv = block_func(loop_header(lsr_l));
    while wl.len > 0 {
        let s = wl.pop();
        if hm_has(visited, s as u64) { continue; }
        hm_put(visited, s as u64, 1);
        let k = sc_kind(s);
        if sc_is_nary_kind(k) { for j in sc_nops(s) { wl.push(sc_op(s, j)); } continue; }
        // SCEVIntegralCastExpr only: a ptrtoint / ptrtoaddr is not looked through
        if k == SC_TRUNC || k == SC_ZEXT || k == SC_SEXT { wl.push(sc_op(s, 0)); continue; }
        if k == SC_UDIV { wl.push(sc_op(s, 0)); wl.push(sc_op(s, 1)); continue; }
        if k != SC_UNKNOWN { continue; }
        let v = sc_value(s);
        if is_inst(v) { if loop_contains(lsr_l, inst_parent(v)) { continue; } }
        else if is_constant(v) { continue; }
        var u = vals[v].first_use;
        while u >= 0 {
            let user = uses[u].user;
            let opno = (u - vals[user].ops) as i64;
            u = uses[u].next;
            if !is_inst(user) { continue; }
            if inst_is_eh_pad(user) { continue; }
            if inst_func(user) != fv { continue; }
            let use_bb = if iop(user) != OP_PHI { inst_parent(user) } else { phi_block(user, opno) };
            if !dt_dominates_block(DT_DOM, loop_header(lsr_l), use_bb) { continue; }
            if inst_is_eh_pad(block_terminator(use_bb)) { continue; }
            if iop(user) == OP_PHI {
                var bad = false;
                for j in nops(user) {
                    if op(user, j) == v && inst_is_eh_pad(block_terminator(phi_block(user, j))) { bad = true; break; }
                }
                if bad { continue; }
            }
            if iop(block_terminator(inst_parent(user))) == OP_CATCHSWITCH { continue; }
            if sc_is_scevable(vals[user].ty as i32) {
                let us = sc_get_scev(user);
                if !sc_is_unknown(us) { continue; }
                if us == s { wl.push(sc_get_unknown(user)); continue; }
            }
            if iop(user) == OP_ICMP {
                let other = op(user, if opno == 0 { 1 } else { 0 });
                if sc_has_computable_loop_evolution(sc_get_scev(other), lsr_l) { continue; }
            }
            if inst_is_lifetime_start_or_end(user) { continue; }
            let lu, off, s2 = lsr_get_use(s, LU_BASIC, -1, LSR_UNKNOWN_AS);
            let fid = lu_new_fixup(lu);
            lsr_fx[fid] = LFX { user: user, oper: v, pil: 0, npil: 0, off: off };
            let fx = lsr_fx[fid];
            lsr_uses[lu].all_out = lsr_uses[lu].all_out && lfx_is_use_fully_outside_loop(fx, lsr_l);
            lsr_uses[lu].all_uncond = lsr_uses[lu].all_uncond && lsr_is_fixup_executed_each_increment(fx);
            lsr_insert_supplemental_formula(s, lu);
            // CountRegisters(LU.Formulae.back(), Uses.size() - 1), as LLVM does
            lsr_count_registers(lsr_last_formula(lu), lsr_uses.len - 1);
            break;
        }
    }
}
