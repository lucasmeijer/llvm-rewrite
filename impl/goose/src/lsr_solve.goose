// LoopStrengthReduce, part 5: filtering and solving. Port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp
// (LSRInstance::FilterOutUndesirableDedicatedRegisters, EstimateSearchSpaceComplexity,
// NarrowSearchSpaceUsingHeuristics, SolveRecurse, Solve). shouldDropLSRSolutionIfLessProfitable is false on X86.
// The NarrowSearchSpace* heuristics (DetectingSupersets, CollapsingUnrolledCode, RefilteringUndesirable-
// DedicatedRegisters, FilterFormulaWithSameScaledReg, FilterPostInc, MergingUsesOutsideLoop, PickingWinnerRegs,
// IsSimplerBaseSCEVForTarget). Not ported (fails loudly): -lsr-exp-narrow (NarrowSearchSpaceByDeletingCostlyFormulas).
import std;
import ir;
import irutil;
import flags;
import scev;
import lsr;
import lsr_collect;
import apint;
import scev_pred;

// FilterOutUndesirableDedicatedRegisters
fn lsr_filter_out_undesirable_dedicated_registers() {
    hm_clear(lsr_visited);
    hm_clear(lsr_losers);
    lsr_regs_mode = 0;
    // BestFormulae: sorted key of the regs used by other uses -> formula index
    var best_h = hm_new();
    var bk: i32[>..<] = [];          // key runs
    var be_at: i32[>..<] = [];
    var be_n: i32[>..<] = [];
    var be_idx: i64[>..<] = [];
    var be_next: i32[>..<] = [];
    for u in lsr_uses.len {
        var any = false;
        var fidx: i64 = 0;
        var nforms = lu_nf(u);
        while fidx != nforms {
            let f = lu_f(u, fidx);
            var cf = lc_new();
            hm_clear(lsr_regs_hm);
            lc_rate_formula(cf, f, u, lsr_hwloop, true);
            if !lc_is_loser(cf) {
                lsr_key.clear();
                for k in f.n { let r = lf_reg(f, k); if ru_is_reg_used_by_uses_other_than(r, u) { lsr_key.push(r); } }
                if f.sreg >= 0 && ru_is_reg_used_by_uses_other_than(f.sreg, u) { lsr_key.push(f.sreg); }
                sort(lsr_key) { a, b => a < b };
                var h: u64 = 0x9E37;
                for x in lsr_key { h = (h ^ ((x as i64) as u64)) * 0x100000001B3; }
                var e = hm_get(best_h, h, -1) as i32;
                var found: i64 = -1;
                while e >= 0 {
                    if be_n[e] as i64 == lsr_key.len {
                        var same = true;
                        for k in be_n[e] { if bk[be_at[e] + k] != lsr_key[k] { same = false; break; } }
                        if same { found = e as i64; break; }
                    }
                    e = be_next[e];
                }
                if found < 0 {
                    let at = bk.len as i32;
                    for x in lsr_key { bk.push(x); }
                    be_at.push(at);
                    be_n.push(lsr_key.len as i32);
                    be_idx.push(fidx);
                    be_next.push(hm_get(best_h, h, -1) as i32);
                    hm_put(best_h, h, (be_at.len - 1) as i64);
                    fidx++;
                    continue;
                }
                let bi = be_idx[found];
                let best = lu_f(u, bi);
                var cb = lc_new();
                hm_clear(lsr_regs_hm);
                lc_rate_formula(cb, best, u, lsr_hwloop, false);
                if lc_is_less(cf, cb) {
                    // std::swap(F, Best)
                    lu_set_f(u, fidx, best);
                    lu_set_f(u, bi, f);
                }
            }
            lu_delete_formula(u, fidx);
            nforms--;
            any = true;
        }
        if any { lu_recompute_regs(u); }
        hm_clear(best_h);
        bk.clear(); be_at.clear(); be_n.clear(); be_idx.clear(); be_next.clear();
    }
}

// EstimateSearchSpaceComplexity
fn lsr_estimate_search_space_complexity() -> i64 {
    let limit = flag_int("lsr-complexity-limit", 65535);
    var power: i64 = 1;
    for u in lsr_uses.len {
        let fs = lu_nf(u);
        if fs >= limit { power = limit; break; }
        power *= fs;
        if power >= limit { break; }
    }
    return power;
}

fn lsr_complexity_limit() -> i64 { flag_int("lsr-complexity-limit", 65535) }

// NarrowSearchSpaceByDetectingSupersets
fn lsr_narrow_by_detecting_supersets() {
    if lsr_estimate_search_space_complexity() < lsr_complexity_limit() { return; }
    for u in lsr_uses.len {
        var any = false;
        var i: i64 = 0;
        var e = lu_nf(u);
        while i != e {
            let f = lu_f(u, i);
            var deleted = false;
            for k in f.n {
                let r = lf_reg(f, k);
                if sc_is_const(r) {
                    var nf = f;
                    nf.boff = ((nf.boff as! u64) + (ap_sext64(sc_ap(r)) as! u64)) as! i64;
                    lf_own(nf);
                    lsr_erase_base_reg(nf, k);
                    if lu_has_formula_with_same_regs(u, nf) {
                        lu_delete_formula(u, i);
                        deleted = true;
                        break;
                    }
                } else if sc_is_unknown(r) && is_global(sc_value(r)) {
                    if f.gv < 0 {
                        var nf = f;
                        nf.gv = sc_value(r);
                        lf_own(nf);
                        lsr_erase_base_reg(nf, k);
                        if lu_has_formula_with_same_regs(u, nf) {
                            lu_delete_formula(u, i);
                            deleted = true;
                            break;
                        }
                    }
                }
            }
            if deleted { e--; any = true; } else { i++; }
        }
        if any { lu_recompute_regs(u); }
    }
}
// BaseRegs.erase(begin() + k): keeps the order
fn lsr_erase_base_reg(f: LF&, k: i64) {
    var j = k;
    while j + 1 < f.n as i64 { lsr_rp[f.at + j] = lsr_rp[f.at + j + 1]; j++; }
    f.n -= 1;
}

// NarrowSearchSpaceByCollapsingUnrolledCode
fn lsr_narrow_by_collapsing_unrolled_code() {
    if lsr_estimate_search_space_complexity() < lsr_complexity_limit() { return; }
    var u: i64 = 0;
    var nuses = lsr_uses.len;
    while u != nuses {
        var deleted = false;
        for fi in lu_nf(u) {
            let f = lu_f(u, fi);
            if f.boff == 0 || (f.scale != 0 && f.scale != 1) { continue; }
            let has = lsr_find_use_with_similar_formula(f, u);
            if has < 0 { continue; }
            let kind = lsr_uses[u].kind;
            if !lsr_reconcile_new_offset(has, f.boff, false, kind, lsr_uses[u].mty, lsr_uses[u].mas) { continue; }
            lsr_uses[has].all_out = lsr_uses[has].all_out && lsr_uses[u].all_out;
            lsr_uses[has].all_uncond = lsr_uses[has].all_uncond && lsr_uses[u].all_uncond;
            for q in lu_nfx(u) {
                let fid = lu_fxi(u, q);
                var fx = lsr_fx[fid];
                fx.off = ((fx.off as! u64) + (f.boff as! u64)) as! i64;
                lsr_fx[fid] = fx;
                lu_push_fixup(has, fx);
            }
            var any = false;
            var i: i64 = 0;
            var e = lu_nf(has);
            while i != e {
                if !lsr_is_legal_use_f(has, lu_f(has, i)) {
                    lu_delete_formula(has, i);
                    e--;
                    any = true;
                } else {
                    i++;
                }
            }
            if any { lu_recompute_regs(has); }
            lsr_delete_use(u);
            nuses--;
            deleted = true;
            break;
        }
        if !deleted { u++; }
    }
}

// NarrowSearchSpaceByFilterFormulaWithSameScaledReg (-lsr-filter-same-scaled-reg, default true)
fn lsr_narrow_by_filter_same_scaled_reg() {
    if lsr_estimate_search_space_complexity() < lsr_complexity_limit() { return; }
    hm_clear(lsr_visited);
    lsr_regs_mode = 0;
    var best_h = hm_new();   // (ScaledReg, Scale) -> formula index
    let nuses = lsr_uses.len;
    for u in nuses {
        var any = false;
        var fidx: i64 = 0;
        var nforms = lu_nf(u);
        while fidx != nforms {
            let f = lu_f(u, fidx);
            if f.sreg < 0 { fidx++; continue; }
            let key = hk2(f.sreg, 0) ^ ((f.scale as! u64) * 0x9E3779B97F4A7C15);
            // a collision-free key: probe for the exact (reg, scale) pair
            var slot = key;
            var found: i64 = -1;
            loop {
                if !hm_has(best_h, slot) { break; }
                let bi = hm_get(best_h, slot, -1);
                let b = lu_f(u, bi);
                if b.sreg == f.sreg && b.scale == f.scale { found = bi; break; }
                slot = slot * 0x100000001B3 + 1;
            }
            if found < 0 {
                hm_put(best_h, slot, fidx);
                fidx++;
                continue;
            }
            let best = lu_f(u, found);
            if lsr_is_better_than(f, best, u, nuses) {
                lu_set_f(u, fidx, best);
                lu_set_f(u, found, f);
            }
            lu_delete_formula(u, fidx);
            nforms--;
            any = true;
        }
        if any { lu_recompute_regs(u); }
        hm_clear(best_h);
    }
}
fn lsr_is_better_than(fa: LF, fb: LF, u: i64, nuses: i64) -> bool {
    var na: i64 = 0;
    for k in fa.n { na += nuses - ru_used_by_count(lf_reg(fa, k)) + 1; }
    var nb: i64 = 0;
    for k in fb.n { nb += nuses - ru_used_by_count(lf_reg(fb, k)) + 1; }
    if na != nb { return na < nb; }
    var ca = lc_new();
    var cb = lc_new();
    hm_clear(lsr_regs_hm);
    lc_rate_formula(ca, fa, u, lsr_hwloop, false);
    hm_clear(lsr_regs_hm);
    lc_rate_formula(cb, fb, u, lsr_hwloop, false);
    return lc_is_less(ca, cb);
}

// NarrowSearchSpaceByMergingUsesOutsideLoop
fn lsr_narrow_by_merging_uses_outside_loop() {
    if lsr_estimate_search_space_complexity() < lsr_complexity_limit() { return; }
    var u: i64 = 0;
    var nuses = lsr_uses.len;
    while u != nuses {
        let x = lsr_uses[u];
        if !x.all_out || lu_nf(u) == 0 || x.kind == LU_ICMPZERO { u++; continue; }
        var with: i64 = -1;
        let tf = lu_f(u, 0);
        for o in lsr_uses.len {
            let y = lsr_uses[o];
            if y.all_out || y.kind == LU_ICMPZERO || lu_nf(o) == 0 { continue; }
            var bad = false;
            for k in lu_nf(o) {
                let f = lu_f(o, k);
                if !lsr_is_legal_use(x.minoff, x.maxoff, y.kind, y.mty, y.mas, f.gv, f.boff, f.has_base, f.scale) { bad = true; break; }
            }
            if bad { continue; }
            let of = lu_f(o, 0);
            if lsr_same_base_regs(tf, of) && tf.sreg == of.sreg && tf.gv == of.gv && tf.scale == of.scale &&
               tf.unf == of.unf && tf.boff == of.boff {
                with = o;
                break;
            }
        }
        if with < 0 { u++; continue; }
        for q in lu_nfx(u) { lu_push_fixup(with, lsr_fx[lu_fxi(u, q)]); }
        lsr_delete_use(u);
        nuses--;
    }
}

// IsSimplerBaseSCEVForTarget(TTI, SE, Best, Reg, AccessType)
fn lsr_is_simpler_base_scev(best: i32, reg: i32, mty: i32, mas: i64) -> bool {
    if sc_ty(best) != sc_ty(reg) { return false; }
    if sc_is_addrec(best) && sc_is_addrec(reg) && sc_loop(best) != sc_loop(reg) { return false; }
    let ok, diff = sc_compute_constant_difference(best, reg);
    if !ok { return false; }
    let d = ap_sext64(diff);
    return lsr_tti_legal_am(mty, -1, d, true, 0, mas) && !lsr_tti_legal_am(mty, -1, 0 - d, true, 0, mas);
}
fn lsr_ru_find_first(reg: i32) -> i64 {
    let n = ru_used_by_size(reg);
    for k in n { if ru_used_by(reg, k) { return k; } }
    return -1;
}

// NarrowSearchSpaceByPickingWinnerRegs (-lsr-exp-narrow is false)
fn lsr_narrow_by_picking_winner_regs() {
    var taken = hm_new();
    while lsr_estimate_search_space_complexity() >= lsr_complexity_limit() {
        var best: i32 = -1;
        var best_num: i64 = 0;
        for reg in lsr_ru_seq {
            if hm_has(taken, reg as u64) { continue; }
            if best < 0 {
                best = reg;
                best_num = ru_used_by_count(reg);
            } else {
                let count = ru_used_by_count(reg);
                if count > best_num {
                    best = reg;
                    best_num = count;
                }
                if count == best_num {
                    let lu = lsr_ru_find_first(reg);
                    if lu >= 0 && lsr_uses[lu].kind == LU_ADDRESS &&
                       lsr_is_simpler_base_scev(best, reg, lsr_uses[lu].mty, lsr_uses[lu].mas) {
                        best = reg;
                        best_num = count;
                    }
                }
            }
        }
        if best < 0 { fatal("loop-reduce: Failed to find best LSRUse candidate"); }
        hm_put(taken, best as u64, 1);
        for u in lsr_uses.len {
            if !lu_reg_has(u, best) { continue; }
            var any = false;
            var i: i64 = 0;
            var e = lu_nf(u);
            while i != e {
                if !lf_references_reg(lu_f(u, i), best) {
                    lu_delete_formula(u, i);
                    e--;
                    any = true;
                    if e == 0 { fatal("loop-reduce: Use has no formulae left! Is Regs inconsistent?"); }
                    continue;
                }
                i++;
            }
            if any { lu_recompute_regs(u); }
        }
    }
}

// NarrowSearchSpaceUsingHeuristics (X86: AMK_None, so NarrowSearchSpaceByFilterPostInc does nothing)
fn lsr_narrow_search_space_using_heuristics() {
    lsr_narrow_by_detecting_supersets();
    lsr_narrow_by_collapsing_unrolled_code();
    if lsr_estimate_search_space_complexity() >= lsr_complexity_limit() { lsr_filter_out_undesirable_dedicated_registers(); }
    if flag_bool("lsr-filter-same-scaled-reg", true) { lsr_narrow_by_filter_same_scaled_reg(); }
    lsr_narrow_by_merging_uses_outside_loop();
    if flag_bool("lsr-exp-narrow", false) { lsr_np("-lsr-exp-narrow (NarrowSearchSpaceByDeletingCostlyFormulas)"); }
    lsr_narrow_by_picking_winner_regs();
}

// SolveRecurse: Workspace is lsr_ws (formula copies), the solution lsr_sol; CurRegs is lsr_sv[cur_mark..cur_end)
var lsr_ws: LF[>..<];
var lsr_sol: LF[>..<];
var lsr_sol_cost: LsrCost;
recursive fn lsr_solve_recurse(cur: LsrCost, cur_mark: i64, cur_end: i64) {
    let u = lsr_ws.len;
    // ReqRegs: CurRegs that this use's Regs contain (only counted)
    let rq_mark = lsr_sv.len;
    for k in cur_mark..cur_end { let s = lsr_sv[k]; if lu_reg_has(u, s) { lsr_sv.push(s); } }
    let rq_end = lsr_sv.len;
    let nreq = rq_end - rq_mark;
    for fi in lu_nf(u) {
        let f = lu_f(u, fi);
        // AMK_PostIndexed is not X86's mode
        var to_find = lf_num_regs(f);
        if nreq < to_find { to_find = nreq; }
        for k in rq_mark..rq_end {
            let r = lsr_sv[k];
            if (f.sreg >= 0 && f.sreg == r) || lsr_base_regs_contain(f, r) {
                to_find--;
                if to_find == 0 { break; }
            }
        }
        if to_find != 0 { continue; }
        // NewRegs = CurRegs (a copy on top of the stack)
        let nm = lsr_sv.len;
        for k in cur_mark..cur_end { lsr_sv.push(lsr_sv[k]); }
        var nc = cur;
        lsr_regs_mode = 1;
        lsr_regs_mark = nm;
        lc_rate_formula(nc, f, u, lsr_hwloop, false);
        let ne = lsr_sv.len;
        if lc_is_less(nc, lsr_sol_cost) {
            lsr_ws.push(f);
            if lsr_ws.len != lsr_uses.len {
                lsr_solve_recurse(nc, nm, ne);
                if lf_num_regs(f) == 1 && lsr_ws.len == 1 {
                    hm_put(lsr_visited, (if f.sreg >= 0 { f.sreg } else { lf_reg(f, 0) }) as u64, 1);
                }
            } else {
                lsr_sol_cost = nc;
                lsr_sol.clear();
                for w in lsr_ws { lsr_sol.push(w); }
            }
            lsr_ws.pop();
        }
        lsr_sv.resize(nm);
    }
    lsr_sv.resize(rq_mark);
}
fn lsr_base_regs_contain(f: LF, r: i32) -> bool {
    for k in f.n { if lf_reg(f, k) == r { return true; } }
    return false;
}

// Solve(Solution)
fn lsr_solve() {
    lsr_ws.clear();
    lsr_sol.clear();
    lsr_sv.clear();
    lsr_sol_cost = lc_new();
    lc_lose(lsr_sol_cost);
    hm_clear(lsr_visited);
    lsr_solve_recurse(lc_new(), 0, 0);
    lsr_regs_mode = 0;
    if lsr_sol.len == 0 { return; }
    // BaselineCost.isLess(SolutionCost) only prints a note: the solution is kept (lsr-drop-solution unset)
}
