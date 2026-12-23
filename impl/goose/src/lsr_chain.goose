// LoopStrengthReduce, part 3: IV chains. Port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp (findIVOperand,
// getWideOperand, getExprBase, IVChain::isProfitableIncrement, isProfitableChain, LSRInstance::ChainInstruction,
// CollectChains, FinalizeChain, canFoldIVIncExpr). TTI.isProfitableLSRChainElement is false on X86;
// isNumRegsMajorCostOfLSR is true, so chains are collected. GenerateIVChain is in lsr_impl.goose.
// IVChainVec: at most MaxChains (8) chains, each a run of IVIncs in lsr_ivinc (rebuilt when it grows).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import apint;
import domtree;
import loopinfo;
import scev;
import scev_create;
import scev_eval;
import ivusers;
import lsr;
import lsr_collect;

struct IVInc { user: i32, oper: i32, inc: i32 }
struct IVChainR { at: i32, n: i32, base: i32 }
var lsr_ivinc: IVInc[>..<];
var lsr_chains: IVChainR[>..<];
// ChainUsers: FarUsers / NearUsers per chain, as (chain, inst) keys
var lsr_far = hm_new();
var lsr_near = hm_new();
var lsr_near_list: i32[>..<];   // (chain, inst) pairs, to move NearUsers into FarUsers
var lsr_ivinc_set = hm_new();   // IVIncSet: use ids

let LSR_MAX_CHAINS: i64 = 8;

fn lsr_chain_inc(c: i64, k: i64) -> IVInc { lsr_ivinc[lsr_chains[c].at + k] }
fn lsr_chain_add(c: i64, x: IVInc) {
    let r = lsr_chains[c];
    let at = lsr_ivinc.len as i32;
    for k in r.n { lsr_ivinc.push(lsr_ivinc[r.at + k]); }
    lsr_ivinc.push(x);
    lsr_chains[c].at = at;
    lsr_chains[c].n = r.n + 1;
}
fn lsr_chain_tail_user(c: i64) -> i32 { lsr_chain_inc(c, lsr_chains[c].n as i64 - 1).user }

// getWideOperand
fn lsr_wide_operand(v: i32) -> i32 { if is_inst(v) && iop(v) == OP_TRUNC { op(v, 0) } else { v } }

// getExprBase(S): -1 = nullptr
recursive fn lsr_expr_base(s: i32) -> i32 {
    let k = sc_kind(s);
    if k == SC_CONST || k == SC_VSCALE { return -1; }
    if k == SC_TRUNC || k == SC_ZEXT || k == SC_SEXT { return lsr_expr_base(sc_op(s, 0)); }
    if k == SC_ADD {
        var j = sc_nops(s) - 1;
        while j >= 0 {
            let sub = sc_op(s, j);
            if sc_kind(sub) == SC_ADD { return lsr_expr_base(sub); }
            if sc_kind(sub) != SC_MUL { return sub; }
            j--;
        }
        return s;
    }
    if k == SC_ADDREC { return lsr_expr_base(sc_op(s, 0)); }
    return s;
}

// IVChain::isProfitableIncrement
fn lsr_is_profitable_increment(c: i64, oper_expr: i32, inc: i32) -> bool {
    if !sc_is_const(inc) {
        let head = sc_get_scev(lsr_wide_operand(lsr_chain_inc(c, 0).oper));
        if sc_is_const(sc_minus(oper_expr, head)) { return false; }
    }
    var processed = hm_new();
    return !lsr_is_high_cost_expansion(inc, processed);
}

// isProfitableChain(Chain, Users = FarUsers, SE, TTI)
fn lsr_is_profitable_chain(c: i64) -> bool {
    let n = lsr_chains[c].n as i64;
    if n < 2 { return false; }
    // !Users.empty()
    if lsr_far_nonempty(c) { return false; }
    var cost: i64 = 1;
    let tail = lsr_chain_tail_user(c);
    if is_phi(tail) && sc_get_scev(tail) == lsr_chain_inc(c, 0).inc { cost--; }
    var last: i32 = -1;
    var nconst: i64 = 0;
    var nvar: i64 = 0;
    var nreused: i64 = 0;
    for k in 1..n {
        let inc = lsr_chain_inc(c, k).inc;
        if sc_is_zero(inc) { continue; }
        if sc_is_const(inc) { nconst++; continue; }
        if inc == last { nreused++; } else { nvar++; }
        last = inc;
    }
    if nconst > 1 { cost--; }
    cost += nvar;
    cost -= nreused;
    return cost < 0;
}
// FarUsers of chain c (insertion-tracked in lsr_far_list)
var lsr_far_list: i32[>..<];
fn lsr_far_nonempty(c: i64) -> bool {
    for k in lsr_far_list.len / 2 {
        let ch = lsr_far_list[2 * k];
        let i = lsr_far_list[2 * k + 1];
        if ch as i64 == c && hm_has(lsr_far, hk2(ch, i)) { return true; }
    }
    return false;
}
fn lsr_far_insert(c: i64, i: i32) {
    let key = hk2(c as i32, i);
    if hm_has(lsr_far, key) { return; }
    hm_put(lsr_far, key, 1);
    lsr_far_list.push(c as i32); lsr_far_list.push(i);
}
fn lsr_near_insert(c: i64, i: i32) {
    let key = hk2(c as i32, i);
    if hm_has(lsr_near, key) { return; }
    hm_put(lsr_near, key, 1);
    lsr_near_list.push(c as i32); lsr_near_list.push(i);
}

// ChainInstruction(UserInst, IVOper, ChainUsersVec)
fn lsr_chain_instruction(user: i32, ivoper: i32) {
    let next_iv = lsr_wide_operand(ivoper);
    let oper_expr = sc_get_scev(next_iv);
    let oper_base = lsr_expr_base(oper_expr);
    var ci: i64 = 0;
    let nchains = lsr_chains.len;
    var last_inc: i32 = -1;
    while ci < nchains {
        if lsr_chains[ci].base != oper_base { ci++; continue; }
        let prev_iv = lsr_wide_operand(lsr_chain_inc(ci, lsr_chains[ci].n as i64 - 1).oper);
        if vals[prev_iv].ty != vals[next_iv].ty { ci++; continue; }
        if is_phi(user) && is_phi(lsr_chain_tail_user(ci)) { ci++; continue; }
        let prev_expr = sc_get_scev(prev_iv);
        let inc = sc_minus(oper_expr, prev_expr);
        if sc_is_cnc(inc) || !sc_is_loop_invariant(inc, lsr_l) { ci++; continue; }
        if lsr_is_profitable_increment(ci, oper_expr, inc) { last_inc = inc; break; }
        ci++;
    }
    if ci == nchains {
        if is_phi(user) { return; }
        if nchains >= LSR_MAX_CHAINS { return; }
        last_inc = oper_expr;
        if !sc_is_addrec(last_inc) { return; }
        let at = lsr_ivinc.len as i32;
        lsr_ivinc.push(IVInc { user: user, oper: ivoper, inc: last_inc });
        lsr_chains.push(IVChainR { at: at, n: 1, base: oper_base });
    } else {
        lsr_chain_add(ci, IVInc { user: user, oper: ivoper, inc: last_inc });
    }
    if !sc_is_zero(last_inc) {
        // FarUsers.insert_range(NearUsers); NearUsers.clear()
        for k in lsr_near_list.len / 2 {
            let ch = lsr_near_list[2 * k];
            let i = lsr_near_list[2 * k + 1];
            if ch as i64 == ci && hm_has(lsr_near, hk2(ch, i)) {
                lsr_far_insert(ci, i);
                hm_del(lsr_near, hk2(ch, i));
            }
        }
    }
    var u = vals[ivoper].first_use;
    while u >= 0 {
        let other = uses[u].user;
        u = uses[u].next;
        if !is_inst(other) { continue; }
        var in_chain = false;
        for k in lsr_chains[ci].n as i64 { if lsr_chain_inc(ci, k).user == other { in_chain = true; break; } }
        if in_chain { continue; }
        if sc_is_scevable(vals[other].ty as i32) && !sc_is_unknown(sc_get_scev(other)) && hm_has(iu_processed, other as u64) { continue; }
        lsr_near_insert(ci, other);
    }
    hm_del(lsr_far, hk2(ci as i32, user));
}

// findIVOperand(OI, OE, L, SE): the next operand index that is an addrec of L, or nops
fn lsr_find_iv_operand(i: i32, from: i64) -> i64 {
    var k = from;
    while k < nops(i) {
        let o = op(i, k);
        if is_inst(o) && sc_is_scevable(vals[o].ty as i32) {
            let s = sc_get_scev(o);
            if sc_is_addrec(s) && sc_loop(s) == lsr_l { return k; }
        }
        k++;
    }
    return nops(i);
}

// CollectChains
fn lsr_collect_chains() {
    lsr_ivinc.clear();
    lsr_chains.clear();
    hm_clear(lsr_far);
    hm_clear(lsr_near);
    lsr_near_list.clear();
    lsr_far_list.clear();
    hm_clear(lsr_ivinc_set);
    var path: i32[>..<] = [];
    let header = loop_header(lsr_l);
    var rung = loop_latch(lsr_l);
    while rung != header { path.push(rung); rung = dt_idom(DT_DOM, rung); }
    path.push(header);
    var pk = path.len - 1;
    while pk >= 0 {
        let bb = path[pk];
        pk--;
        var i = block_first(bb);
        while i >= 0 {
            let nx = inst_next(i);
            if iop(i) == OP_PHI || !hm_has(iu_processed, i as u64) { i = nx; continue; }
            if hm_has(iu_eph, i as u64) { i = nx; continue; }
            if sc_is_scevable(vals[i].ty as i32) && !sc_is_unknown(sc_get_scev(i)) { i = nx; continue; }
            for c in lsr_chains.len { hm_del(lsr_near, hk2(c as i32, i)); }
            var uniq: i32[>..<] = [];
            var k = lsr_find_iv_operand(i, 0);
            while k < nops(i) {
                let ivop = op(i, k);
                if cgp_pos_lsr(uniq, ivop) < 0 {
                    uniq.push(ivop);
                    lsr_chain_instruction(i, ivop);
                }
                k = lsr_find_iv_operand(i, k + 1);
            }
            i = nx;
        }
    }
    var p = block_first(header);
    while p >= 0 && iop(p) == OP_PHI {
        if sc_is_scevable(vals[p].ty as i32) {
            let incv = phi_value_for_block_lsr(p, loop_latch(lsr_l));
            if is_inst(incv) { lsr_chain_instruction(p, incv); }
        }
        p = inst_next(p);
    }
    var keep: i64 = 0;
    for ui in lsr_chains.len {
        if !lsr_is_profitable_chain(ui) { continue; }
        if keep != ui { lsr_chains[keep] = lsr_chains[ui]; }
        lsr_finalize_chain(keep);
        keep++;
    }
    lsr_chains.resize(keep);
}
fn phi_value_for_block_lsr(p: i32, b: i32) -> i32 {
    for k in nops(p) { if phi_block(p, k) == b { return op(p, k); } }
    return -1;
}

// FinalizeChain(Chain): IVIncSet gets the IV operand use of every increment (Chain's begin() skips the head)
fn lsr_finalize_chain(c: i64) {
    for k in 1..lsr_chains[c].n as i64 {
        let x = lsr_chain_inc(c, k);
        for j in nops(x.user) {
            if op(x.user, j) == x.oper { hm_put(lsr_ivinc_set, (vals[x.user].ops + j as i32) as u64, 1); break; }
        }
    }
}

// canFoldIVIncExpr(IncExpr, UserInst, Operand, TTI)
fn lsr_can_fold_iv_inc_expr(inc: i32, user: i32, oper: i32) -> bool {
    var off: i64 = 0;
    if sc_is_const(inc) {
        if ap_sig_bits(sc_ap(inc)) > 64 { return false; }
        off = ap_sext64(sc_ap(inc));
    } else {
        if sc_kind(inc) == SC_MUL && sc_nops(inc) == 2 && sc_kind(sc_op(inc, 1)) == SC_VSCALE { lsr_np("vscale IV increments"); }
        return false;
    }
    if !lsr_is_address_use(user, oper) { return false; }
    let mty, mas = lsr_get_access_type(user, oper);
    return lsr_is_always_foldable(LU_ADDRESS, mty, mas, -1, off, false);
}
