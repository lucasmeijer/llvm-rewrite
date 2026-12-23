// LoopStrengthReduce, part 5: filtering and solving. Port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp
// (LSRInstance::FilterOutUndesirableDedicatedRegisters, EstimateSearchSpaceComplexity,
// NarrowSearchSpaceUsingHeuristics, SolveRecurse, Solve). shouldDropLSRSolutionIfLessProfitable is false on X86.
// Not ported (fail loudly): the NarrowSearchSpace* heuristics, which only act once the search space complexity
// reaches -lsr-complexity-limit (65535).
import std;
import ir;
import irutil;
import flags;
import scev;
import lsr;
import lsr_collect;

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

// NarrowSearchSpaceUsingHeuristics: every heuristic starts with the complexity check
fn lsr_narrow_search_space_using_heuristics() {
    if lsr_estimate_search_space_complexity() >= flag_int("lsr-complexity-limit", 65535) {
        lsr_np("the NarrowSearchSpace heuristics (search space complexity at the limit)");
    }
}

// SolveRecurse: Workspace is lsr_ws (formula copies), the solution lsr_sol; CurRegs is lsr_sv[cur_mark..cur_end)
var lsr_ws: LF[>..<];
var lsr_sol: LF[>..<];
var lsr_sol_cost: LCost;
recursive fn lsr_solve_recurse(cur: LCost, cur_mark: i64, cur_end: i64) {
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
