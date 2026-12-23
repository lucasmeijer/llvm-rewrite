// GuardWidening: port of llvm/lib/Transforms/Scalar/GuardWidening.cpp (GuardWideningImpl: run,
// eliminateInstrViaWidening, computeWideningScore, canBeHoistedTo, makeAvailableAt, getFreezeInsertPt,
// freezeAndPush, mergeChecks, hoistChecks, parseRangeChecks, combineRangeChecks; the function and loop passes).
// The dominator-tree walk keeps df_iterator's path (root .. current block) explicitly.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import apint;
import constrange;
import cfold;
import domtree;
import loopinfo;
import analyses;
import memoryssa;
import mssaupdater;
import knownbits;
import poison;
import speculate;
import cfgutil;
import flags;
import guard_utils;
import ic_combining;
import sroa;
import pm;
import vt;
import constfold;
import implied;

let GW_ILLEGAL = 0;    // WS_IllegalOrNegative
let GW_NEUTRAL = 1;
let GW_POSITIVE = 2;
let GW_VERY_POSITIVE = 3;

var gw_widen_branch_guards: bool = true;   // -guard-widening-widen-branch-guards
var gw_fn: i32 = -1;
var gw_use_pdt: bool = false;
var gw_mssa: bool = false;
var gw_loop: i32 = -1;                     // the loop pass's L (-1: function pass, every block passes the filter)
var gw_root_bb: i32 = -1;
var gw_eliminated: i32[>..<];              // EliminatedGuardsAndBranches
var gw_widened: i32[>..<];                 // WidenedGuards (a set; membership only)
// GuardsInBlock: per block (by block index), a run in gw_gpool
var gw_gstart: i64[>..<];
var gw_gcount: i64[>..<];
var gw_gpool: i32[>..<];

fn gw_filter(bb: i32) -> bool { gw_loop < 0 || bb == gw_root_bb || loop_contains(gw_loop, bb) }
fn gw_is_supported(i: i32) -> bool {
    if gu_is_guard(i) { return true; }
    if gw_widen_branch_guards && gu_is_guard_as_widenable_branch(i) { return true; }
    return false;
}
fn gw_has(xs: i32[>..<]&, v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }

// getCondition(I)
fn gw_get_condition(i: i32) -> i32 {
    if gu_is_guard(i) { return cb_arg(i, 0); }
    let ok, c, wc = gu_parse_widenable_branch(i);
    if ok { return c; }
    return op(i, 0);
}
// setCondition(I, NewCond)
fn gw_set_condition(i: i32, nc: i32) {
    if gu_is_guard(i) { set_op(i, 0, nc); return; }
    set_op(i, 0, nc);
}

// findInsertionPointForWideCondition: -1 = std::nullopt
fn gw_find_insertion_point(i: i32) -> i32 {
    if gu_is_guard(i) { return i; }
    return gu_extract_widenable_condition(i);
}

// DT.dominates(Inst, Loc)
fn gw_dominates(def: i32, loc: i32) -> bool { dt_value_dominates_inst(def, loc) }

// canBeHoistedTo(V, Loc, Visited)
recursive fn gw_can_be_hoisted_to(v: i32, loc: i32, visited: i32[>..<]&) -> bool {
    if !is_inst(v) || gw_dominates(v, loc) || gw_has(visited, v) { return true; }
    spec_use_dt = true;
    let safe = spec_safe(v, loc, true);
    spec_use_dt = false;
    if !safe || inst_may_read_memory(v) { return false; }
    visited.push(v);
    for k in nops(v) { if !gw_can_be_hoisted_to(op(v, k), loc, visited) { return false; } }
    return true;
}
fn gw_can_hoist(v: i32, loc: i32) -> bool { var vis: i32[>..<] = []; return gw_can_be_hoisted_to(v, loc, vis); }
fn gw_can_hoist_all(cs: i32[>..<]&, loc: i32) -> bool {
    for c in cs { if !gw_can_hoist(c, loc) { return false; } }
    return true;
}

// makeAvailableAt(V, Loc)
recursive fn gw_make_available_at(v: i32, loc: i32) {
    if !is_inst(v) || gw_dominates(v, loc) { return; }
    for k in nops(v) { gw_make_available_at(op(v, k), loc); }
    inst_move_before(v, loc);
}

// getFreezeInsertPt(V, DT): -1 = std::nullopt
fn gw_freeze_insert_pt(v: i32) -> i32 {
    if !is_inst(v) { return ic::first_non_phi_or_dbg_or_alloca(func_entry(gw_fn)); }
    let r = ic::insertion_point_after_def(v);
    if r < 0 || !gw_dominates(v, r) { return -1; }
    var u = vals[v].first_use;
    while u >= 0 {
        let user = uses[u].user;
        if user != r && gw_dominates(v, user) && !gw_dominates(r, user) { return -1; }
        u = uses[u].next;
    }
    return r;
}
fn gw_new_freeze(v: i32, name: const u8[:], at: i32) -> i32 {
    let fi = create_inst(OP_FREEZE, vals[v].ty, [v]);
    inst_insert_before(fi, at);
    set_name(fi, name);
    return fi;
}
fn gw_not_poison(v: i32, at: i32) -> bool {
    // isGuaranteedNotToBePoison(V, /*AC=*/nullptr, CtxI, &DT)
    let s = sq_no_ac;
    sq_no_ac = true;
    let r = is_guaranteed_not_to_be_poison(v, at, 0);
    sq_no_ac = s;
    return r;
}

// freezeAndPush(Orig, InsertPt)
fn gw_freeze_and_push(orig: i32, ip: i32) -> i32 {
    if gw_not_poison(orig, ip) { return orig; }
    let at_def = gw_freeze_insert_pt(orig);
    if at_def < 0 { return gw_new_freeze(orig, "gw.freeze", ip); }
    if is_constant(orig) { return gw_new_freeze(orig, "gw.freeze", at_def); }
    var visited: i32[>..<] = [];
    var wl: i32[>..<] = [];
    var drop: i32[>..<] = [];
    var need: i32[>..<] = [];
    var cache_k: i32[>..<] = [];
    var cache_v: i32[>..<] = [];
    wl.push(orig);
    while wl.len > 0 {
        let v = wl[wl.len - 1];
        wl.pop();
        if gw_has(visited, v) { continue; }
        visited.push(v);
        if gw_not_poison(v, ip) { continue; }
        if !is_inst(v) || can_create_undef_or_poison(v, false) { need.push(v); continue; }
        var bad = false;
        for k in nops(v) { let o = op(v, k); if is_inst(o) && gw_freeze_insert_pt(o) < 0 { bad = true; break; } }
        if bad { need.push(v); continue; }
        if !gw_has(drop, v) { drop.push(v); }
        for k in nops(v) {
            let d = op(v, k);
            // handleConstantOrGlobal(U)
            if is_constant(d) {
                if !gw_has(visited, d) {
                    visited.push(d);
                    if !gw_not_poison(d, ip) {
                        let at = gw_freeze_insert_pt(d);
                        var nm: u8[>..] = [];
                        nm.append(val_name(d));
                        nm.append(".gw.fr");
                        let fi = gw_new_freeze(d, nm, at);
                        cache_k.push(d);
                        cache_v.push(fi);
                    }
                }
                for j in cache_k.len { if cache_k[j] == d { set_op(v, k, cache_v[j]); break; } }
                continue;
            }
            wl.push(d);
        }
    }
    for i in drop { drop_poison_generating_annotations(i); }
    var result = orig;
    for v in need {
        let at = gw_freeze_insert_pt(v);
        var nm: u8[>..] = [];
        nm.append(val_name(v));
        nm.append(".gw.fr");
        let fi = gw_new_freeze(v, nm, at);
        if v == orig { result = fi; }
        // V->replaceUsesWithIf(FI, U.getUser() != FI)
        var us: i32[>..<] = [];
        var u = vals[v].first_use;
        while u >= 0 { if uses[u].user != fi { us.push(u); } u = uses[u].next; }
        for x in us { set_op(uses[x].user, (x - vals[uses[x].user].ops) as i64, fi); }
    }
    return result;
}

// RangeCheck: Base + Offset u< Length
struct GwRC { base: i32, off: AP, len: i32, chk: i32 }

// parseRangeChecks(CheckCond, Checks)
fn gw_parse_range_check(cc: i32, out: GwRC[>..<]&) -> bool {
    if !(is_inst(cc) && iop(cc) == OP_ICMP) { return false; }
    if !ty_is_int(vals[op(cc, 0)].ty) { return false; }
    let p = insts[inst_of(cc)].pred as i64;
    if p != P_ULT && p != P_UGT { return false; }
    var l = op(cc, 0);
    var r = op(cc, 1);
    if p == P_UGT { let t = l; l = r; r = t; }
    var rc = GwRC { base: l, off: ap_zero(ty_bits(vals[r].ty)), len: r, chk: cc };
    kb_cxt = -1;
    if !kb_is_nonneg(kb_compute_all(rc.len, 0)) { return false; }
    while true {
        let b = rc.base;
        var changed = false;
        if is_bin_op(b, OP_ADD) && is_cint(op(b, 1)) {
            rc.base = op(b, 0);
            rc.off = ap_add(rc.off, ci_ap(op(b, 1)));
            changed = true;
        } else if is_bin_op(b, OP_OR) && is_cint(op(b, 1)) {
            kb_cxt = -1;
            let known = kb_compute_all(op(b, 0), 0);
            let c = ci_ap(op(b, 1));
            if ap_eq(ap_and(c, known.z), c) {
                rc.base = op(b, 0);
                rc.off = ap_add(rc.off, c);
                changed = true;
            }
        }
        if !changed { break; }
    }
    out.push(rc);
    return true;
}
// m_Add / m_Or: an instruction or a constant expression with that opcode
fn is_bin_op(v: i32, o: i64) -> bool { (is_inst(v) || vals[v].kind == VK_CEXPR) && iop(v) == o }

// combineRangeChecks(Checks, RangeChecksOut)
fn gw_combine_range_checks(checks: GwRC[>..<]&, out: GwRC[>..<]&) -> bool {
    let old = checks.len;
    while checks.len > 0 {
        let cb = checks[0].base;
        let cl = checks[0].len;
        var cur: GwRC[>..<] = [];
        var rest: GwRC[>..<] = [];
        for c in checks { if c.base == cb && c.len == cl { cur.push(c); } else { rest.push(c); } }
        checks.clear();
        for c in rest { checks.push(c); }
        if cur.len < 3 { for c in cur { out.push(c); } continue; }
        // llvm::sort (std::sort: insertion sort below 17 elements, so stable here)
        if cur.len > 16 { fatal("GuardWidening: more than 16 range checks on one base (std::sort order) is not ported yet"); }
        for i in 1..cur.len {
            var j = i;
            while j > 0 && ap_slt(cur[j].off, cur[j - 1].off) {
                let t = cur[j]; cur[j] = cur[j - 1]; cur[j - 1] = t;
                j--;
            }
        }
        let mn = cur[0].off;
        let mx = cur[cur.len - 1].off;
        let w = mx.w as i64;
        if ap_ugt(ap_sub(mx, mn), ap_signed_min_value(w)) { return false; }
        let md = ap_sub(mx, mn);
        if ap_is_zero(md) { return false; }
        for k in 1..cur.len { if !ap_ult(ap_sub(mx, cur[k].off), md) { return false; } }
        out.push(cur[0]);
        out.push(cur[cur.len - 1]);
    }
    return out.len != old;
}
fn ap_signed_min_value(w: i64) -> AP { ap_one_bit(w, w - 1) }

// mergeChecks(ChecksToHoist, ChecksToWiden, InsertPt): ok, result (ip -1 = std::nullopt: nothing is created)
fn gw_merge_checks(hoist: i32[>..<]&, widen: i32[>..<]&, ip: i32) -> bool, i32 {
    var result: i32 = -1;
    if widen.len == 1 && hoist.len == 1 {
        let w0 = widen[0];
        let h0 = hoist[0];
        if is_inst(w0) && iop(w0) == OP_ICMP && is_cint(op(w0, 1)) && is_inst(h0) && iop(h0) == OP_ICMP &&
           op(h0, 0) == op(w0, 0) && is_cint(op(h0, 1)) {
            let lhs = op(w0, 0);
            let cr0 = rg_exact_icmp(insts[inst_of(w0)].pred as i64, ci_ap(op(w0, 1)));
            let cr1 = rg_exact_icmp(insts[inst_of(h0)].pred as i64, ci_ap(op(h0, 1)));
            let ok, inter = rg_exact_intersect(cr0, cr1);
            if ok {
                let eq, p, rhs = rg_equivalent_icmp(inter);
                if eq {
                    if ip >= 0 {
                        let nr = c_int_ap(vals[lhs].ty, rhs);
                        gw_make_available_at(lhs, ip);
                        let c = create_inst(OP_ICMP, cmp_result_ty(vals[lhs].ty), [lhs, nr]);
                        insts[inst_of(c)].pred = p as u8;
                        inst_insert_before(c, ip);
                        set_name(c, "wide.chk");
                        result = c;
                    }
                    return true, result;
                }
            }
        }
    }
    var checks: GwRC[>..<] = [];
    var comb: GwRC[>..<] = [];
    var ok = true;
    for c in widen { if !gw_parse_range_check(c, checks) { ok = false; break; } }
    if ok { for c in hoist { if !gw_parse_range_check(c, checks) { ok = false; break; } } }
    if ok && gw_combine_range_checks(checks, comb) {
        if ip >= 0 {
            for rc in comb {
                gw_make_available_at(rc.chk, ip);
                if result >= 0 {
                    let a = create_inst(OP_AND, vals[rc.chk].ty, [rc.chk, result]);
                    inst_insert_before(a, ip);
                    result = a;
                } else {
                    result = rc.chk;
                }
            }
            set_name(result, "wide.chk");
            result = gw_freeze_and_push(result, ip);
        }
        return true, result;
    }
    return false, -1;
}

// hoistChecks(ChecksToHoist, OldCondition, InsertPt)
fn gw_hoist_checks(hoist: i32[>..<]&, oldc: i32, ip: i32) -> i32 {
    irb_set_at(inst_parent(ip), ip, false);
    irb_set_prefix("");
    for c in hoist { gw_make_available_at(c, ip); }
    gw_make_available_at(oldc, ip);
    var r = hoist[0];
    for k in 1..hoist.len { r = irb_binop(OP_AND, r, hoist[k], "", false); }
    r = gw_freeze_and_push(r, ip);
    r = irb_binop(OP_AND, oldc, r, "", false);
    if !is_constant(r) { set_name(r, "wide.chk"); }
    return r;
}

// widenGuard(ChecksToHoist, ChecksToWiden, ToWiden)
fn gw_widen_guard(hoist: i32[>..<]&, widen: i32[>..<]&, tw: i32) {
    let ip = gw_find_insertion_point(tw);
    let ok, m = gw_merge_checks(hoist, widen, ip);
    let r = if ok { m } else { gw_hoist_checks(hoist, gw_get_condition(tw), ip) };
    if gu_is_guard_as_widenable_branch(tw) { gu_set_widenable_branch_cond(tw, r); return; }
    gw_set_condition(tw, r);
}

// GetLikelySuccessor
fn gw_likely_successor(bb: i32) -> i32 {
    let us = cu_unique_succ(bb);
    if us >= 0 { return us; }
    let t = block_terminator(bb);
    if t < 0 || iop(t) != OP_CONDBR { return -1; }
    let c = op(t, 0);
    let it = term_succ(t, 0);
    let iff = term_succ(t, 1);
    if is_cint(c) { return if is_all_ones_value(c) { it } else { iff }; }
    if gu_postdominating_deoptimize_call(iff) >= 0 { return it; }
    if gu_postdominating_deoptimize_call(it) >= 0 { return iff; }
    return -1;
}

// computeWideningScore(DominatedInstr, ToWiden, WideningPoint, ChecksToHoist, ChecksToWiden)
fn gw_score(dominated: i32, tw: i32, wp: i32, hoist: i32[>..<]&, widen: i32[>..<]&) -> i64 {
    let dl = li_loop_for(inst_parent(dominated));
    let gl = li_loop_for(inst_parent(wp));
    var out_of_loop = false;
    if gl != dl {
        if gl >= 0 && !loop_contains_loop(gl, dl) { return GW_ILLEGAL; }
        out_of_loop = true;
    }
    if !gw_can_hoist_all(hoist, wp) { return GW_ILLEGAL; }
    if !gw_can_hoist(gw_get_condition(tw), wp) { return GW_ILLEGAL; }
    let ok, m = gw_merge_checks(hoist, widen, -1);
    if ok { return if out_of_loop { GW_VERY_POSITIVE } else { GW_POSITIVE }; }
    if out_of_loop { return GW_POSITIVE; }
    // MaybeHoistingToHotterBlock
    var dom = inst_parent(wp);
    let domd = inst_parent(dominated);
    while domd != dom {
        let ls = gw_likely_successor(dom);
        if ls < 0 { break; }
        if !dt_properly_dominates_block(DT_DOM, dom, ls) { break; }
        dom = ls;
    }
    var hotter = false;
    if domd == dom { hotter = false; }
    else if !dt_dominates_block(DT_DOM, dom, domd) { hotter = true; }
    else if !gw_use_pdt { hotter = true; }
    else { hotter = !dt_dominates_block(DT_POST, domd, dom); }
    return if hotter { GW_ILLEGAL } else { GW_NEUTRAL };
}

fn gw_block_guards(bb: i32) -> i64, i64 {
    let b = block_of(bb) as i64;
    if b >= gw_gstart.len || gw_gstart[b] < 0 { return -1, 0; }
    return gw_gstart[b], gw_gcount[b];
}

// eliminateInstrViaWidening(Instr, DFSI, GuardsInBlock)
fn gw_eliminate(instr: i32, path: i32[>..<]&) -> bool {
    var hoist: i32[>..<] = [];
    gu_parse_widenable_guard(instr, hoist);
    if hoist.len == 0 || (hoist.len == 1 && is_cint(hoist[0])) { return false; }
    var best: i32 = -1;
    var best_score = GW_ILLEGAL;
    for pi in path.len {
        let cur = path[pi];
        if !gw_filter(cur) { break; }
        let st, n = gw_block_guards(cur);
        if st < 0 { fatal("internal: GuardWidening: block without a guard list"); }
        for k in n {
            let cand = gw_gpool[st + k];
            if inst_parent(instr) == cur && cand == instr { break; }
            let wp = gw_find_insertion_point(cand);
            if wp < 0 { continue; }
            var cc: i32[>..<] = [];
            gu_parse_widenable_guard(cand, cc);
            let s = gw_score(instr, cand, wp, hoist, cc);
            if s > best_score { best_score = s; best = cand; }
        }
    }
    if best_score == GW_ILLEGAL { return false; }
    var widen: i32[>..<] = [];
    gu_parse_widenable_guard(best, widen);
    gw_widen_guard(hoist, widen, best);
    gw_set_condition(instr, c_int(T_I1, 1));
    gw_eliminated.push(instr);
    if !gw_has(gw_widened, best) { gw_widened.push(best); }
    return true;
}

// GuardWideningImpl::run from the DT node of `root`
fn gw_run_impl(root: i32) -> bool {
    gw_eliminated.clear();
    gw_widened.clear();
    gw_gpool.clear();
    let nb = blocks.len;
    gw_gstart.clear();
    gw_gcount.clear();
    for k in nb { gw_gstart.push(-1); gw_gcount.push(0); }
    var changed = false;
    // df_iterator over the dominator tree: path = the stack of nodes from root to the current one
    var path: i32[>..<] = [];
    var next_child: i32[>..<] = [];   // per path entry: the next child to visit (-1 = none left)
    path.push(root);
    next_child.push(dt_first_child(gw_fn, DT_DOM, root));
    var visit = true;
    while path.len > 0 {
        if visit {
            let bb = path[path.len - 1];
            if gw_filter(bb) {
                let b = block_of(bb) as i64;
                gw_gstart[b] = gw_gpool.len;
                var i = block_first(bb);
                while i >= 0 { if gw_is_supported(i) { gw_gpool.push(i); } i = inst_next(i); }
                gw_gcount[b] = gw_gpool.len - gw_gstart[b];
                for k in gw_gcount[b] {
                    let ii = gw_gpool[gw_gstart[b] + k];
                    if gw_eliminate(ii, path) { changed = true; }
                }
            }
        }
        let top = path.len - 1;
        let c = next_child[top];
        if c >= 0 {
            next_child[top] = dt_next_sibling(DT_DOM, c);
            path.push(c);
            next_child.push(dt_first_child(gw_fn, DT_DOM, c));
            visit = true;
        } else {
            path.pop();
            next_child.pop();
            visit = false;
        }
    }
    for i in gw_eliminated {
        if gw_has(gw_widened, i) { continue; }
        if gw_is_supported(i) {
            if gw_mssa { msu_remove_inst_access(i, false); }
            inst_erase_from_parent(i);
        }
    }
    return changed;
}

fn gw_module_has_guards(m: i32) -> bool {
    let gd = gu_decl_if_exists(m, IID_experimental_guard);
    let wd = gu_decl_if_exists(m, IID_experimental_widenable_condition);
    return (gd >= 0 && vals[gd].first_use >= 0) || (wd >= 0 && vals[wd].first_use >= 0);
}

// GuardWideningPass::run(Function &F, ...)
fn guard_widening_run(fv: i32) -> u32 {
    if !gw_module_has_guards(globs[glob_of(fv)].module) { return PA_ALL; }
    gw_widen_branch_guards = flag_bool("guard-widening-widen-branch-guards", true);
    gw_fn = fv;
    dt_get(fv, DT_DOM);
    li_get(fv);
    dt_get(fv, DT_POST);
    gw_use_pdt = true;
    gw_mssa = mssa_valid(fv);
    if gw_mssa { mssa_get(fv); msu_reset(); }
    gw_loop = -1;
    gw_root_bb = -1;
    let changed = gw_run_impl(func_entry(fv));
    gw_use_pdt = false;
    gw_mssa = false;
    if !changed { return PA_ALL; }
    return PA_CFG | ((1 as u32) << A_MEMORYSSA);
}

// GuardWideningPass::run(Loop &L, ...)
fn guard_widening_loop_run(l: i32, use_mssa: bool) -> u32 {
    gw_widen_branch_guards = flag_bool("guard-widening-widen-branch-guards", true);
    let h = loop_header(l);
    gw_fn = block_func(h);
    var rb = loop_predecessor(l);
    if rb < 0 { rb = h; }
    gw_root_bb = rb;
    gw_loop = l;
    gw_use_pdt = false;
    gw_mssa = use_mssa;
    if use_mssa { msu_reset(); }
    let changed = gw_run_impl(rb);
    gw_loop = -1;
    gw_mssa = false;
    if !changed { return PA_ALL; }
    // getLoopPassPreservedAnalyses (+ MemorySSA)
    var pa = ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
    if use_mssa { pa |= (1 as u32) << A_MEMORYSSA; }
    return pa;
}
