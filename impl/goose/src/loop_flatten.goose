// LoopFlatten: port of llvm/lib/Transforms/Scalar/LoopFlatten.cpp (FlattenInfo, setLoopComponents,
// verifyTripCount, findLoopComponents, checkPHIs, checkOuterLoopInsts, checkIVUsers, checkOverflow,
// CanFlattenLoopPair, DoFlattenLoopPair, CanWidenIV, FlattenLoopPair, LoopFlattenPass::run), with
// Loop::isCanonical (LoopInfo.cpp) and isGuaranteedToExecuteForEveryIteration (ValueTracking.cpp).
// Not ported (fail loudly): SmallPtrSet<_, 4> sets that outgrow their inline storage (their order is then the
// pointers').
import std;
import ir;
import irutil;
import instinfo;
import apint;
import pm;
import datalayout;
import domtree;
import loopinfo;
import loopnest;
import loop_utils;
import lpm;
import analyses;
import mssaupdater;
import scev;
import scev_create;
import scev_btc;
import scev_eval;
import scev_update;
import scev_expander;
import simplify_indvar;
import indvars;
import speculate;
import overflow;
import vt;
import tti;
import tti_x86;
import flags;
import local;
import sroa;
import laa;
import loop_versioning;
import gen_iids;

struct LfInfo {
    outer: i32, inner: i32,
    inner_phi: i32, outer_phi: i32,
    inner_tc: i32, outer_tc: i32,
    inner_inc: i32, outer_inc: i32,
    inner_br: i32, outer_br: i32,
    widened: bool, narrow_inner: i32, narrow_outer: i32,
    new_tc: i32,
}
var lf: LfInfo;
var lf_linear_uses: i32[>..<];    // LinearIVUses (SmallPtrSet<Value *, 4>: insertion order while small)
var lf_inner_phis: i32[>..<];     // InnerPHIsToTransform
var lf_mssau: bool = false;
var lf_cost_threshold: i64 = 2;
var lf_assume_no_overflow: bool = false;
var lf_widen_iv: bool = true;
var lf_version_loops: bool = true;

fn lf_has(xs: i32[>..<]&, v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }
fn lf_set_insert(xs: i32[>..<]&, v: i32) {
    if lf_has(xs, v) { return; }
    if xs.len >= 4 { fatal("LoopFlatten: a SmallPtrSet<_, 4> with more than 4 elements (pointer order) is not ported yet"); }
    xs.push(v);
}
fn lf_use_count(v: i32) -> i64 { var n: i64 = 0; var u = vals[v].first_use; while u >= 0 { n++; u = uses[u].next; } return n; }

fn lf_is_narrow_phi(p: i32) -> bool { lf.widened && (lf.narrow_inner == p || lf.narrow_outer == p) }

// Loop::isCanonical(SE)
fn lf_is_canonical(l: i32) -> bool {
    let iv = ln_induction_variable(l);
    if iv < 0 { return false; }
    let ok, sv, bop = ln_is_induction_phi(iv, l);
    if !ok { return false; }
    if !(is_cint(sv) && ap_is_zero(ci_ap(sv))) { return false; }
    if bop < 0 || iop(bop) != OP_ADD { return false; }
    let step = sc_op(sc_get_scev(iv), 1);
    return sc_is_const(step) && sc_is_one(step);
}

fn lf_unsigned_pred(p: i64) -> i64 { pred_flipped_signedness_lf(p) }
fn pred_flipped_signedness_lf(p: i64) -> i64 {
    // ICmpInst::getUnsignedPredicate: signed -> unsigned, others unchanged
    if p == P_SGT { return P_UGT; }
    if p == P_SGE { return P_UGE; }
    if p == P_SLT { return P_ULT; }
    if p == P_SLE { return P_ULE; }
    return p;
}

// verifyTripCount(RHS, L, IterationInstructions, InductionPHI, TripCount, Increment, BackBranch, SE, IsWidened)
fn lf_verify_trip_count(rhs: i32, l: i32, iter: i32[>..<]&, inc: i32, widened: bool) -> bool, i32 {
    let btc = sc_get_backedge_taken_count(l, BTC_EXACT);
    if sc_is_cnc(btc) { return false, -1; }
    let stc = sc_trip_count_from_exit_count_ty(btc, sc_ty(btc), l);
    let srhs = sc_get_scev(rhs);
    if srhs == stc { iter.push(inc); return true, rhs; }
    if is_cint(rhs) {
        var btc_ext: i32 = -1;
        if widened {
            btc_ext = sc_get_zero_extend(btc, vals[rhs].ty, 0);
            let stc_ext = sc_trip_count_from_exit_count_ty(btc_ext, vals[rhs].ty, l);
            if srhs != btc_ext && srhs != stc_ext { return false, -1; }
        }
        if srhs == btc_ext || srhs == btc {
            let nr = c_int_ap(vals[rhs].ty, ap_add(ci_ap(rhs), ap_u64(1, ty_bits(vals[rhs].ty))));
            iter.push(inc);
            return true, nr;
        }
        iter.push(inc);
        return true, rhs;
    }
    if !widened { return false, -1; }
    if !is_inst(rhs) { return false, -1; }
    if (iop(rhs) != OP_ZEXT && iop(rhs) != OP_SEXT) || sc_get_scev(op(rhs, 0)) != stc { return false, -1; }
    iter.push(inc);
    return true, rhs;
}

// findLoopComponents(L, IterationInstructions, InductionPHI, TripCount, Increment, BackBranch, SE, IsWidened)
fn lf_find_loop_components(l: i32, iter: i32[>..<]&, widened: bool) -> bool, i32, i32, i32, i32 {
    if !ln_is_loop_simplify_form(l) { return false, -1, -1, -1, -1; }
    if !lf_is_canonical(l) { return false, -1, -1, -1, -1; }
    let latch = loop_latch(l);
    if lf_exiting_block(l) != latch { return false, -1, -1, -1, -1; }
    let phi = ln_induction_variable(l);
    if phi < 0 { return false, -1, -1, -1, -1; }
    let lt = block_terminator(latch);
    let cont_true = loop_contains(l, term_succ(lt, 0));
    let cmp = ln_latch_cmp(l);
    if cmp < 0 { return false, -1, -1, -1, -1; }
    let up = lf_unsigned_pred(insts[inst_of(cmp)].pred as i64);
    let valid = if cont_true { up == P_NE || up == P_ULT } else { up == P_EQ };
    if !valid || lf_use_count(cmp) >= 2 { return false, -1, -1, -1, -1; }
    let br = lt;
    iter.push(br);
    iter.push(cmp);
    let inc = phi_value_for_block(phi, latch);
    if !is_inst(inc) || !(iop(inc) >= OP_ADD && iop(inc) <= OP_XOR) { fatal("internal: LoopFlatten: the increment is not a binary operator"); }
    if (op(cmp, 0) != inc || lf_use_count(inc) != 2) && lf_use_count(inc) != 1 { return false, -1, -1, -1, -1; }
    let rhs = op(cmp, 1);
    let ok, tc = lf_verify_trip_count(rhs, l, iter, inc, widened);
    if !ok { return false, -1, -1, -1, -1; }
    return true, phi, tc, inc, br;
}
// Loop::getExitingBlock
fn lf_exiting_block(l: i32) -> i32 {
    var ebs: i32[>..<] = [];
    loop_exiting_blocks(l, ebs);
    return if ebs.len == 1 { ebs[0] } else { -1 };
}

// checkPHIs(FI, TTI)
fn lf_check_phis() -> bool {
    var safe: i32[>..<] = [];
    safe.push(lf.outer_phi);
    var pn = block_first(loop_header(lf.inner));
    while pn >= 0 && iop(pn) == OP_PHI {
        if pn == lf.inner_phi || lf_is_narrow_phi(pn) { pn = inst_next(pn); continue; }
        let phv = phi_value_for_block(pn, loop_preheader(lf.inner));
        let lv = phi_value_for_block(pn, loop_latch(lf.inner));
        if !(is_inst(phv) && iop(phv) == OP_PHI) || inst_parent(phv) != loop_header(lf.outer) { return false; }
        let lc = phi_value_for_block(phv, loop_latch(lf.outer));
        if !(is_inst(lc) && iop(lc) == OP_PHI) { return false; }
        if phi_has_constant_value(lc) != lv { return false; }
        if !lf_has(safe, phv) { safe.push(phv); }
        lf_set_insert(lf_inner_phis, pn);
        pn = inst_next(pn);
    }
    var op_ = block_first(loop_header(lf.outer));
    while op_ >= 0 && iop(op_) == OP_PHI {
        if !lf_is_narrow_phi(op_) && !lf_has(safe, op_) { return false; }
        op_ = inst_next(op_);
    }
    return true;
}

fn lf_is_mul_of(i: i32, a: i32, b: i32) -> bool {
    // m_c_Mul(m_Specific(A), m_Specific(B))
    if !((is_inst(i) || vals[i].kind == VK_CEXPR) && iop(i) == OP_MUL) { return false; }
    return (op(i, 0) == a && op(i, 1) == b) || (op(i, 0) == b && op(i, 1) == a);
}

// checkOuterLoopInsts(FI, IterationInstructions, TTI)
fn lf_check_outer_loop_insts(iter: i32[>..<]&) -> bool {
    var cost: i64 = 0;
    for k in loop_nblocks(lf.outer) {
        let b = loop_block(lf.outer, k);
        if loop_contains(lf.inner, b) { continue; }
        var i = block_first(b);
        while i >= 0 {
            if iop(i) != OP_PHI && !is_terminator_op(iop(i)) && !spec_safe(i, -1, false) { return false; }
            if lf_has(iter, i) { i = inst_next(i); continue; }
            if iop(i) == OP_BR && op(i, 0) == loop_header(lf.inner) { i = inst_next(i); continue; }
            if lf_is_mul_of(i, lf.outer_phi, lf.inner_tc) { i = inst_next(i); continue; }
            cost = tc_add(cost, tti_instruction_cost(i, TCK_SIZE_AND_LATENCY));
            i = inst_next(i);
        }
    }
    return cost <= lf_cost_threshold;
}

// matchLinearIVUser(U, InnerTripCount, ValidOuterPHIUses)
fn lf_match_linear_iv_user(u: i32, itc: i32, valid_outer: i32[>..<]&) -> bool {
    var mul: i32 = -1;
    var cnt: i32 = -1;
    fn is_op_(v: i32, o: i64) -> bool { (is_inst(v) || vals[v].kind == VK_CEXPR) && iop(v) == o }
    fn trunc_of(v: i32, x: i32) -> bool { is_op_(v, OP_TRUNC) && op(v, 0) == x }
    // m_c_Mul(m_Specific(P) or m_Trunc(m_Specific(P)), m_Value(C)): C or -1
    fn mul_other(m: i32, p: i32, trunc: bool) -> i32 {
        if !is_op_(m, OP_MUL) { return -1; }
        let a = op(m, 0);
        let b = op(m, 1);
        if (!trunc && a == p) || (trunc && trunc_of(a, p)) { return b; }
        if (!trunc && b == p) || (trunc && trunc_of(b, p)) { return a; }
        return -1;
    }
    var is_add = false;
    var is_add_trunc = false;
    var is_gep = false;
    // IsAdd: m_c_Add(m_Specific(InnerPHI), m_Value(Mul)) && m_c_Mul(m_Specific(OuterPHI), m_Value(Cnt))
    if is_op_(u, OP_ADD) {
        for k in 2 {
            if op(u, k) == lf.inner_phi {
                let m = op(u, 1 - k);
                let c = mul_other(m, lf.outer_phi, false);
                mul = m;
                if c >= 0 { is_add = true; cnt = c; }
                break;
            }
        }
        if !is_add {
            for k in 2 {
                if trunc_of(op(u, k), lf.inner_phi) {
                    let m = op(u, 1 - k);
                    let c = mul_other(m, lf.outer_phi, true);
                    mul = m;
                    if c >= 0 { is_add_trunc = true; cnt = c; }
                    break;
                }
            }
        }
    }
    // IsGEP: m_GEP(m_GEP(m_Value(), m_Value(Mul)), m_Specific(InnerPHI))
    if !is_add && !is_add_trunc && is_op_(u, OP_GEP) && nops(u) == 2 && op(u, 1) == lf.inner_phi {
        let g = op(u, 0);
        if is_op_(g, OP_GEP) && nops(g) == 2 {
            let m = op(g, 1);
            let c = mul_other(m, lf.outer_phi, false);
            mul = m;
            if c >= 0 { is_gep = true; cnt = c; }
        }
    }
    if cnt < 0 { return false; }
    var live: i64 = 0;
    var uu = vals[mul].first_use;
    while uu >= 0 { if !is_instruction_trivially_dead(uses[uu].user) { live++; } uu = uses[uu].next; }
    if live > 1 { return false; }
    if lf.widened && (is_add || is_gep) && is_inst(cnt) && (iop(cnt) == OP_SEXT || iop(cnt) == OP_ZEXT) { cnt = op(cnt, 0); }
    if (is_add || is_add_trunc || is_gep) && cnt == itc {
        lf_set_insert(valid_outer, mul);
        lf_set_insert(lf_linear_uses, u);
        return true;
    }
    return false;
}

// checkInnerInductionPhiUsers(ValidOuterPHIUses)
fn lf_check_inner_phi_users(valid_outer: i32[>..<]&) -> bool {
    var sitc = lf.inner_tc;
    if lf.widened && is_inst(sitc) && (iop(sitc) == OP_SEXT || iop(sitc) == OP_ZEXT) { sitc = op(sitc, 0); }
    var us: i32[>..<] = [];
    var u = vals[lf.inner_phi].first_use;
    while u >= 0 { us.push(uses[u].user); u = uses[u].next; }
    for u0 in us {
        var x = u0;
        if x == lf.inner_inc { continue; }
        if is_inst(x) && iop(x) == OP_TRUNC {
            if lf_use_count(x) != 1 { return false; }
            x = uses[vals[x].first_use].user;
        }
        if op(lf.inner_br, 0) == x { continue; }
        if !lf_match_linear_iv_user(x, sitc, valid_outer) { return false; }
    }
    return true;
}
// checkOuterInductionPhiUsers(ValidOuterPHIUses)
fn lf_check_outer_phi_users(valid_outer: i32[>..<]&) -> bool {
    var us: i32[>..<] = [];
    var u = vals[lf.outer_phi].first_use;
    while u >= 0 { us.push(uses[u].user); u = uses[u].next; }
    for x in us {
        if x == lf.outer_inc { continue; }
        if is_inst(x) && iop(x) == OP_TRUNC {
            var v = vals[x].first_use;
            while v >= 0 { if !lf_has(valid_outer, uses[v].user) { return false; } v = uses[v].next; }
            continue;
        }
        if !lf_has(valid_outer, x) { return false; }
    }
    return true;
}

// CanFlattenLoopPair(FI, DT, LI, SE, AC, TTI)
fn lf_can_flatten() -> bool {
    var iter: i32[>..<] = [];
    let ok1, ip, itc, iinc, ibr = lf_find_loop_components(lf.inner, iter, lf.widened);
    if !ok1 { return false; }
    lf.inner_phi = ip; lf.inner_tc = itc; lf.inner_inc = iinc; lf.inner_br = ibr;
    let ok2, op_, otc, oinc, obr = lf_find_loop_components(lf.outer, iter, lf.widened);
    if !ok2 { return false; }
    lf.outer_phi = op_; lf.outer_tc = otc; lf.outer_inc = oinc; lf.outer_br = obr;
    if !lf_value_invariant(lf.outer, lf.inner_tc) || !lf_value_invariant(lf.outer, lf.outer_tc) { return false; }
    if !lf_check_phis() { return false; }
    if vals[lf.inner_phi].ty != vals[lf.outer_phi].ty { return false; }
    if !lf_check_outer_loop_insts(iter) { return false; }
    var valid_outer: i32[>..<] = [];
    if !lf_check_inner_phi_users(valid_outer) { return false; }
    if !lf_check_outer_phi_users(valid_outer) { return false; }
    return true;
}
fn lf_value_invariant(l: i32, v: i32) -> bool { !is_inst(v) || !loop_contains(l, inst_parent(v)) }

// isGuaranteedToExecuteForEveryIteration(I, L)
fn lf_guaranteed_every_iteration(i: i32, l: i32) -> bool {
    if inst_parent(i) != loop_header(l) { return false; }
    var x = block_first(loop_header(l));
    while x >= 0 {
        if x == i { return true; }
        if !guaranteed_to_transfer(x) { return false; }
        x = inst_next(x);
    }
    fatal("internal: isGuaranteedToExecuteForEveryIteration: instruction not in its block");
    return false;
}

// checkOverflow(FI, DT, AC)
fn lf_check_overflow() -> i64 {
    if lf_assume_no_overflow { return OF_NEVER; }
    let r = ovf_unsigned_mul(lf.inner_tc, lf.outer_tc, block_terminator(loop_preheader(lf.outer)), false);
    if r != OF_MAY { return r; }
    fn check_gep(g: i32, gop: i32) -> bool {
        var u = vals[g].first_use;
        while u >= 0 {
            let x = uses[u].user;
            u = uses[u].next;
            if !(iop(x) == OP_LOAD || (iop(x) == OP_STORE && op(x, 1) == g)) { continue; }
            if !lf_guaranteed_every_iteration(x, lf.inner) { continue; }
            let inb = (insts[inst_of(g)].flags & GEP_INBOUNDS) != 0;
            if inb && ty_bits(vals[gop].ty) >= dl_ptr(ptr_as(vals[g].ty)).bits { return true; }
        }
        return false;
    }
    for v in lf_linear_uses {
        if is_inst(v) && iop(v) == OP_GEP && nops(v) == 2 && check_gep(v, op(v, 1)) { return OF_NEVER; }
        var u = vals[v].first_use;
        while u >= 0 {
            let x = uses[u].user;
            u = uses[u].next;
            if is_inst(x) && iop(x) == OP_GEP && check_gep(x, v) { return OF_NEVER; }
        }
    }
    return OF_MAY;
}

// DoFlattenLoopPair(FI, DT, LI, SE, AC, TTI, U, MSSAU)
fn lf_do_flatten() -> bool {
    let fv = block_func(loop_header(lf.outer));
    if lf.new_tc < 0 {
        let m = create_inst(OP_MUL, vals[lf.inner_tc].ty, [lf.inner_tc, lf.outer_tc]);
        inst_insert_before(m, block_terminator(loop_preheader(lf.outer)));
        set_name(m, "flatten.tripcount");
        lf.new_tc = m;
    }
    let ilatch = loop_latch(lf.inner);
    phi_remove_incoming_block(lf.inner_phi, ilatch, true);
    for p in lf_inner_phis { phi_remove_incoming_block(p, ilatch, true); }
    set_op(op(lf.outer_br, 0), 1, lf.new_tc);
    let iexit = lver_exit_block_lf(lf.inner);
    let iexiting = lf_exiting_block(lf.inner);
    let term = block_terminator(iexiting);
    let bi = create_inst(OP_BR, T_VOID, [iexit]);
    block_append_inst(iexiting, bi);
    let tdl = inst_get_md(term, 0);
    if tdl >= 0 { inst_set_md(bi, 0, tdl); }
    inst_erase_from_parent(term);
    dt_delete_edge(fv, DT_DOM, iexiting, loop_header(lf.inner));
    if lf_mssau { msu_remove_edge(iexiting, loop_header(lf.inner)); }
    irb_set_before(block_terminator(inst_parent(lf.outer_phi)));
    irb_set_prefix("");
    for v in lf_linear_uses {
        if is_dead(v) { fatal("internal: LoopFlatten: a linear IV use was deleted"); }
        var ov = lf.outer_phi;
        if lf.widened { ov = irb_cast(OP_TRUNC, lf.outer_phi, vals[v].ty, "flatten.trunciv", true); }
        if is_inst(v) && iop(v) == OP_GEP {
            let ig = op(v, 0);
            let base = op(ig, 0);
            let ip = if irb_pos >= 0 { irb_pos } else { -1 };
            if ip >= 0 && !dt_value_dominates_inst(base, ip) { irb_set_before(v); }
            var nm: u8[>..] = [];
            nm.append("flatten.");
            nm.append(val_name(v));
            let inb = (insts[inst_of(v)].flags & GEP_INBOUNDS) != 0 && (insts[inst_of(ig)].flags & GEP_INBOUNDS) != 0;
            ov = irb_gep(insts[inst_of(v)].ty2, base, [ov], if inb { GEP_INBOUNDS } else { 0 }, nm, true);
        }
        rauw(v, ov);
    }
    sc_forget_loop(lf.outer);
    sc_forget_block_and_loop_dispositions_all();
    lpm_mark_loop_as_deleted(lf.inner);
    lu_li_erase(fv, lf.inner);
    return true;
}
// Loop::getExitBlock
fn lver_exit_block_lf(l: i32) -> i32 {
    var xs: i32[>..<] = [];
    loop_exit_blocks(l, xs);
    if xs.len == 0 { return -1; }
    for x in xs { if x != xs[0] { return -1; } }
    return xs[0];
}

// CanWidenIV(FI, DT, LI, SE, AC, TTI)
fn lf_can_widen_iv() -> bool {
    if !lf_widen_iv { return false; }
    var maxw: i64 = 0;
    for w in dl_native { if w > maxw { maxw = w; } }
    let it: i32 = vals[lf.inner_phi].ty;
    let ot: i32 = vals[lf.outer_phi].ty;
    if it != ot || ty_bits(it) >= maxw || maxw < ty_bits(it) * 2 { return false; }
    let maxty = ty_int(maxw);
    sx_begin("loopflatten", true);
    iv_dead.clear();
    // CreateWideIV({InnerInductionPHI, MaxLegalType, false})
    let wp1 = create_wide_iv(lf.inner_phi, maxty, false, true, true);
    if wp1 < 0 { iv_dead.clear(); sx_end(); return false; }
    ivs_mssau = false;
    let deleted1 = ivs_recursively_delete_dead_phi(lf.inner_phi);
    if !deleted1 { lf_set_insert(lf_inner_phis, lf.inner_phi); }
    let wp2 = create_wide_iv(lf.outer_phi, maxty, false, true, true);
    if wp2 < 0 { iv_dead.clear(); sx_end(); return false; }
    ivs_recursively_delete_dead_phi(lf.outer_phi);
    // DeadInsts are never deleted by LoopFlatten
    iv_dead.clear();
    sx_end();
    lf.widened = true;
    lf.narrow_inner = lf.inner_phi;
    lf.narrow_outer = lf.outer_phi;
    return lf_can_flatten();
}

// FlattenLoopPair(FI, DT, LI, SE, AC, TTI, U, MSSAU, LAI)
fn lf_flatten_loop_pair() -> bool {
    if !lf_can_flatten() { return false; }
    let can = lf_can_widen_iv();
    if lf.widened && !can { return true; }
    if can { return lf_do_flatten(); }
    let r = lf_check_overflow();
    if r == OF_HIGH || r == OF_LOW { return false; }
    if r == OF_MAY {
        if !lf_version_loops { return false; }
        if !dl_is_legal_integer(ty_bits(vals[lf.outer_tc].ty)) { return false; }
        // LoopVersioning LVer(LAI, /*Checks=*/{}, OuterLoop, LI, DT, SE); LVer.versionLoop()
        let cb = loop_preheader(lf.outer);
        lai_compute(lf.outer, false);
        let none: i64[0] = [];
        lver_init(lf.outer, none);
        var defs: i32[>..<] = [];
        lver_defs_used_outside(lf.outer, defs);
        lver_version_loop(defs);
        let br = block_terminator(cb);
        if !(iop(br) == OP_CONDBR && is_cint(op(br, 0)) && ap_is_zero(ci_ap(op(br, 0)))) {
            fatal("internal: LoopFlatten: expected the versioning branch condition to be false");
        }
        irb_set_before(br);
        irb_set_prefix("");
        let ty: i32 = vals[lf.outer_tc].ty;
        let call = irb_intrinsic_call(IID_umul_with_overflow, [ty], [lf.outer_tc, lf.inner_tc], []);
        set_name(call, "flatten.mul");
        lf.new_tc = irb_extractvalue(call, [0], "flatten.tripcount");
        let ovf = irb_extractvalue(call, [1], "flatten.overflow");
        set_op(br, 0, ovf);
    }
    return lf_do_flatten();
}

fn lf_read_flags() {
    lf_cost_threshold = flag_int("loop-flatten-cost-threshold", 2);
    lf_assume_no_overflow = flag_bool("loop-flatten-assume-no-overflow", false);
    lf_widen_iv = flag_bool("loop-flatten-widen-iv", true);
    lf_version_loops = flag_bool("loop-flatten-version-loops", true);
}

// LoopNest::getLoops(): the loops of the nest in breadth-first order
fn lf_nest_loops(root: i32, out: i32[>..<]&) {
    out.push(root);
    var k: i64 = 0;
    while k < out.len {
        let l = out[k];
        for j in loop_nsubs(l) { out.push(loop_sub(l, j)); }
        k++;
    }
}

// LoopFlattenPass::run(LN, LAM, AR, U)
fn loop_flatten_run(root: i32, use_mssa: bool) -> u32 {
    lf_read_flags();
    let fv = block_func(loop_header(root));
    tti_init_function(fv, globs[glob_of(fv)].module);
    lf_mssau = use_mssa;
    if use_mssa { msu_reset(); }
    var ls: i32[>..<] = [];
    lf_nest_loops(root, ls);
    var changed = false;
    for il in ls {
        let ol = loop_parent(il);
        if ol < 0 { continue; }
        lf = LfInfo { outer: ol, inner: il, inner_phi: -1, outer_phi: -1, inner_tc: -1, outer_tc: -1, inner_inc: -1,
                      outer_inc: -1, inner_br: -1, outer_br: -1, widened: false, narrow_inner: -1, narrow_outer: -1,
                      new_tc: -1 };
        lf_linear_uses.clear();
        lf_inner_phis.clear();
        if lf_flatten_loop_pair() { changed = true; }
    }
    lf_mssau = false;
    if !changed { return PA_ALL; }
    var pa = ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
    if use_mssa { pa |= (1 as u32) << A_MEMORYSSA; }
    return pa;
}
