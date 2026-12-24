// StructurizeCFG: port of llvm/lib/Transforms/Scalar/StructurizeCFG.cpp (StructurizeCFGPass::run, addRegionIntoQueue,
// StructurizeCFG: isHoistableInstruction, hoistZeroCostElseBlockPhiValues, orderNodes (scc_iterator over the
// SubGraphTraits region-node graph), analyzeLoops, buildCondition, gatherPredicates, collectInfos,
// insertConditions, simplifyConditions, delPhiValues, addPhiValues, findUndefBlocks, mergeIfCompatible,
// setPhiValues, simplifyHoistedPhis, simplifyAffectedPhis, killTerminator, changeExit, getNextFlow, needPrefix,
// needPostfix, setPrevNode, dominatesPredicates, isPredictableTrue, wireFlow, handleLoops, createFlow, rebuildSSA,
// run; NearestCommonDominator; CondBranchWeights), plus SSAUpdaterBulk::RewriteAndOptimizeAllUses (simplifyPass,
// deduplicatePass, EliminateNewDuplicatePHINodes) and llvm/include/llvm/Analysis/RegionIterator.h's RNSuccIterator.
// Not ported (fail loudly): -structurizecfg-skip-uniform-regions (UniformityInfo).
//
// A RegionNode is an i32: a block value id (>= 0) for a BasicBlock node, -(region + 1) for a subregion node.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import cfold;
import pm;
import vt;
import domtree;
import analyses;
import instsimplify;
import instident;
import ssaupdater;
import ssa_updater_bulk;
import profdata;
import tti;
import tti_x86;
import flags;
import clone_function;
import loopsimplify;
import control_flow_hub;
import cfgutil;
import regioninfo;

fn stz_node_is_sub(n: i32) -> bool { n < 0 }
fn stz_node_region(n: i32) -> i32 { -n - 1 }
fn stz_region_node(r: i32) -> i32 { -r - 1 }
fn stz_node_entry(n: i32) -> i32 { if n >= 0 { n } else { rgns[-n - 1].entry } }

var stzf_fn: i32 = -1;
var stzf_r: i32 = -1;               // ParentRegion

// RegionBase::getSubRegionNode(BB) for ParentRegion
fn stzf_sub_region_node(bb: i32) -> i32 {
    var r = rg_get_region_for(bb);
    if r < 0 || r == stzf_r { return -1; }
    while rgn_contains_region(stzf_r, rgns[r].parent) && rgns[r].parent != stzf_r { r = rgns[r].parent; }
    if rgns[r].entry != bb { return -1; }
    return r;
}
// RegionBase::getNode(BB)
fn stzf_get_node(bb: i32) -> i32 {
    let s = stzf_sub_region_node(bb);
    return if s >= 0 { stz_region_node(s) } else { bb };
}
// RNSuccIterator: the successors of a node of ParentRegion (in order, with repeats)
fn stzf_node_succs(n: i32, out: i32[>..<]&) {
    out.clear();
    let ex = rgns[stzf_r].exit;
    if n >= 0 {
        let t = block_terminator(n);
        if t < 0 { return; }
        for k in term_nsucc(t) {
            let s = term_succ(t, k);
            if s == ex { continue; }
            out.push(stzf_get_node(s));
        }
    } else {
        let s = rgns[stz_node_region(n)].exit;
        if s == ex { return; }
        out.push(stzf_get_node(s));
    }
}

// ---------------------------------------------------------------------------------------------
// State

struct ScPred { owner: i32, loop_: bool, bb: i32, pred: i32, has_w: bool, tw: u64, fw: u64 }
var stz_preds: ScPred[>..<];        // Predicates (loop_ false) and LoopPreds (loop_ true), keyed (owner, bb)
var stz_order: i32[>..<];
var stz_visited: i32[>..<];
var stz_flowset: i32[>..<];
var stz_affected: i32[>..<];        // AffectedPhis (WeakVH: erased phis are skipped)
struct ScDel { to: i32, phi: i32, at: i64 }   // DeletedPhis[To][Phi]: incoming (bb, value) pairs in stz_del_pool runs
var stz_del: ScDel[>..<];
var stz_del_runs: i32[>..<];        // per stz_del row: list head into stz_del_items (-1 = empty), via next links
struct ScDelItem { bb: i32, v: i32, next: i32 }
var stz_del_items: ScDelItem[>..<];
var stz_del_tail: i32[>..<];
struct ScAdded { to: i32, from: i32 }   // AddedPhis entries (MapVector order of `to`, then push order)
var stz_added_to: i32[>..<];        // distinct `to` in insertion order
var stz_added: ScAdded[>..<];
var stz_conds: i32[>..<];
var stz_loop_conds: i32[>..<];
var stz_loops_k: i32[>..<];         // Loops: key -> value
var stz_loops_v: i32[>..<];
var stz_hoisted_k: i32[>..<];       // HoistedValues
var stz_hoisted_v: i32[>..<];
var stz_prev: i32 = 0;
var stz_prev_valid: bool = false;   // PrevNode != nullptr

fn stz_has(xs: i32[>..<]&, v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }
fn stz_visited_has(bb: i32) -> bool { stz_has(stz_visited, bb) }
fn stz_visited_insert(bb: i32) { if !stz_has(stz_visited, bb) { stz_visited.push(bb); } }
fn stz_loops_get(k: i32) -> i32 { for i in stz_loops_k.len { if stz_loops_k[i] == k { return stz_loops_v[i]; } } return -1; }
fn stz_loops_set(k: i32, v: i32) {
    for i in stz_loops_k.len { if stz_loops_k[i] == k { stz_loops_v[i] = v; return; } }
    stz_loops_k.push(k); stz_loops_v.push(v);
}
fn stz_pred_find(owner: i32, lp: bool, bb: i32) -> i64 {
    for i in stz_preds.len { let p = stz_preds[i]; if p.owner == owner && p.loop_ == lp && p.bb == bb { return i; } }
    return -1;
}
fn stz_pred_set(owner: i32, lp: bool, bb: i32, pred: i32, has_w: bool, tw: u64, fw: u64) {
    let i = stz_pred_find(owner, lp, bb);
    let e = ScPred { owner: owner, loop_: lp, bb: bb, pred: pred, has_w: has_w, tw: tw, fw: fw };
    if i >= 0 { stz_preds[i] = e; } else { stz_preds.push(e); }
}

// ---------------------------------------------------------------------------------------------

// isHoistableInstruction(I, BB, HoistTo)
fn stz_is_hoistable(i: i32, bb: i32, to: i32) -> bool {
    if inst_parent(i) != bb || iop(i) == OP_PHI { return false; }
    let c = tti_instruction_cost(i, TCK_LATENCY);
    let cv = if c == TTI_INVALID { 4 } else { c };   // TCC_Expensive
    if cv != 0 { return false; }
    for k in nops(i) {
        let o = op(i, k);
        if is_inst(o) && !dt_dominates_block(DT_DOM, inst_parent(o), to) { return false; }
    }
    return true;
}

// hoistZeroCostElseBlockPhiValues(ElseBB, ThenBB)
fn stz_hoist_zero_cost_else(ebb: i32, tbb: i32) {
    let es = cu_single_succ(ebb);
    let cd = dt_find_ncd(DT_DOM, ebb, tbb);
    if es < 0 || cd < 0 { return; }
    if cu_single_succ(tbb) != es || pred_count(es) != 2 { return; }
    let term = block_terminator(cd);
    var pn = block_first(es);
    while pn >= 0 && iop(pn) == OP_PHI {
        let ev = phi_value_for_block(pn, ebb);
        if is_inst(ev) && stz_is_hoistable(ev, ebb, cd) {
            inst_move_before(ev, term);
            stz_hoisted_k.push(ev);
            stz_hoisted_v.push(cd);
        }
        pn = inst_next(pn);
    }
}

// The SubGraphTraits nodes filter (-1 entries: filterAll)
var stz_filter: i32[>..<];
var stz_filter_on: bool = false;

// scc_iterator over the region-node graph from `entry` (Tarjan as in llvm/ADT/SCCIterator.h): SCCs appended to
// `out` with their sizes in `sizes`
fn stz_scc(entry: i32, out: i32[>..<]&, sizes: i64[>..<]&) {
    var num_k: i32[>..<] = [];
    var num_v: i64[>..<] = [];
    fn num_get(ks: i32[>..<]&, vs: i64[>..<]&, n: i32) -> i64 { for i in ks.len { if ks[i] == n { return vs[i]; } } return -1; }
    fn num_set(ks: i32[>..<]&, vs: i64[>..<]&, n: i32, v: i64) {
        for i in ks.len { if ks[i] == n { vs[i] = v; return; } }
        ks.push(n); vs.push(v);
    }
    var visit_num: i64 = 0;
    var scc_stack: i32[>..<] = [];
    // VisitStack: node, its successor list (a run in vsucc), next index, MinVisited
    var vs_node: i32[>..<] = [];
    var vs_at: i64[>..<] = [];
    var vs_n: i64[>..<] = [];
    var vs_next: i64[>..<] = [];
    var vs_min: i64[>..<] = [];
    var vsucc: i32[>..<] = [];
    var tmp: i32[>..<] = [];
    fn children(n: i32, tmp: i32[>..<]&, dst: i32[>..<]&) {
        stzf_node_succs(n, tmp);
        for c in tmp { if !stz_filter_on || stz_has(stz_filter, c) { dst.push(c); } }
    }
    // DFSVisitOne(entry)
    visit_num++;
    num_set(num_k, num_v, entry, visit_num);
    scc_stack.push(entry);
    vs_node.push(entry); vs_at.push(vsucc.len); children(entry, tmp, vsucc); vs_n.push(vsucc.len - vs_at[0]); vs_next.push(0); vs_min.push(visit_num);
    while vs_node.len > 0 {
        // GetNextSCC
        var got = false;
        while vs_node.len > 0 && !got {
            // DFSVisitChildren
            while true {
                let t = vs_node.len - 1;
                if vs_next[t] >= vs_n[t] { break; }
                let child = vsucc[vs_at[t] + vs_next[t]];
                vs_next[t] = vs_next[t] + 1;
                let cn = num_get(num_k, num_v, child);
                if cn < 0 {
                    visit_num++;
                    num_set(num_k, num_v, child, visit_num);
                    scc_stack.push(child);
                    let at = vsucc.len;
                    children(child, tmp, vsucc);
                    vs_node.push(child); vs_at.push(at); vs_n.push(vsucc.len - at); vs_next.push(0); vs_min.push(visit_num);
                    continue;
                }
                if vs_min[t] > cn { vs_min[t] = cn; }
            }
            let t = vs_node.len - 1;
            let vn = vs_node[t];
            let mn = vs_min[t];
            vs_node.pop(); vs_at.pop(); vs_n.pop(); vs_next.pop(); vs_min.pop();
            if vs_node.len > 0 && vs_min[vs_node.len - 1] > mn { vs_min[vs_node.len - 1] = mn; }
            if mn != num_get(num_k, num_v, vn) { continue; }
            let start = out.len;
            while true {
                let x = scc_stack[scc_stack.len - 1];
                scc_stack.pop();
                out.push(x);
                num_set(num_k, num_v, x, 0x7FFFFFFF);   // ~0U
                if x == vn { break; }
            }
            sizes.push(out.len - start);
            got = true;
        }
    }
}

// The number of nodes of ParentRegion (GraphTraits<Region *>::nodes: a DFS from the entry node)
fn stz_region_node_count() -> i64 {
    let entry = stzf_get_node(rgns[stzf_r].entry);
    var seen: i32[>..<] = [];
    var stk: i32[>..<] = [];
    var tmp: i32[>..<] = [];
    seen.push(entry);
    stk.push(entry);
    while stk.len > 0 {
        let x = stk.pop();
        stzf_node_succs(x, tmp);
        for c in tmp { if !stz_has(seen, c) { seen.push(c); stk.push(c); } }
    }
    return seen.len;
}

// orderNodes()
fn stz_order_nodes() {
    stz_order.clear();
    let total = stz_region_node_count();
    for k in total { stz_order.push(0); }
    if total == 0 { return; }
    var entry = stzf_get_node(rgns[stzf_r].entry);
    stz_filter_on = false;
    stz_filter.clear();
    var wl_i: i64[>..<] = [];
    var wl_e: i64[>..<] = [];
    var i: i64 = 0;
    var e = total;
    while true {
        var sccs: i32[>..<] = [];
        var sizes: i64[>..<] = [];
        stz_scc(entry, sccs, sizes);
        var at: i64 = 0;
        for sz in sizes {
            if sz > 2 { wl_i.push(i); wl_e.push(i + sz); }
            for k in sz {
                if i >= e { fatal("internal: StructurizeCFG: SCC size mismatch"); }
                stz_order[i] = sccs[at + k];
                i++;
            }
            at += sz;
        }
        if i != e { fatal("internal: StructurizeCFG: SCC size mismatch"); }
        if wl_i.len == 0 { break; }
        i = wl_i[wl_i.len - 1]; wl_i.pop();
        e = wl_e[wl_e.len - 1]; wl_e.pop();
        stz_filter.clear();
        for k in i..e - 1 { if !stz_has(stz_filter, stz_order[k]) { stz_filter.push(stz_order[k]); } }
        entry = stz_order[e - 1];
        stz_filter_on = true;
    }
    stz_filter_on = false;
}

// analyzeLoops(N)
fn stz_analyze_loops(n: i32) {
    if n < 0 {
        let ex = rgns[stz_node_region(n)].exit;
        if stz_visited_has(ex) { stz_loops_set(ex, stz_node_entry(n)); }
    } else {
        let t = block_terminator(n);
        if t >= 0 && (iop(t) == OP_BR || iop(t) == OP_CONDBR) {
            for k in term_nsucc(t) {
                let s = term_succ(t, k);
                if stz_visited_has(s) { stz_loops_set(s, n); }
            }
        }
    }
}

// CondBranchWeights::tryParse (extractBranchWeights(Br, T, F))
fn stz_try_parse_weights(br: i32) -> bool, u64, u64 {
    let ok, t, f = pd_extract2(br);
    return ok, t, f;
}

// buildCondition(Term, Idx, Invert): (pred, has weights, t, f)
fn stz_build_condition(term: i32, idx: i64, invert: bool) -> i32, bool, u64, u64 {
    var c = op(term, 0);
    var ok, t, f = stz_try_parse_weights(term);
    let inv: i64 = if invert { 1 } else { 0 };
    if idx != inv {
        c = cfh_invert_condition(c);
        if ok { let x = t; t = f; f = x; }
    }
    return c, ok, t, f;
}

// gatherPredicates(N)
fn stz_gather_predicates(n: i32) {
    let bb = stz_node_entry(n);
    // Predicates[BB] / LoopPreds[BB] are created on access (DenseMap operator[]): rows appear when set
    var ps: i32[>..<] = [];
    each_pred(bb) { p => ps.push(p); };
    let btrue = c_int(T_I1, 1);
    let bfalse = c_int(T_I1, 0);
    for p in ps {
        if !rgn_contains(stzf_r, p) { continue; }
        var r = rg_get_region_for(p);
        if r == stzf_r {
            let t = block_terminator(p);
            if iop(t) == OP_BR {
                if stz_visited_has(p) { stz_pred_set(bb, false, p, btrue, false, 0, 0); }
                else { stz_pred_set(bb, true, p, bfalse, false, 0, 0); }
            } else if iop(t) == OP_CONDBR {
                let idx: i64 = if term_succ(t, 0) == bb { 0 } else { 1 };
                if stz_visited_has(p) {
                    let other = term_succ(t, 1 - idx);
                    if stz_visited_has(other) && stz_loops_get(other) < 0 && stz_pred_find(bb, false, other) < 0 &&
                       stz_pred_find(bb, false, p) < 0 {
                        stz_hoist_zero_cost_else(bb, other);
                        stz_pred_set(bb, false, other, bfalse, false, 0, 0);
                        stz_pred_set(bb, false, p, btrue, false, 0, 0);
                    } else {
                        let c, ok, tw, fw = stz_build_condition(t, idx, false);
                        stz_pred_set(bb, false, p, c, ok, tw, fw);
                    }
                } else {
                    let c, ok, tw, fw = stz_build_condition(t, idx, true);
                    stz_pred_set(bb, true, p, c, ok, tw, fw);
                }
            }
        } else {
            while rgns[r].parent != stzf_r { r = rgns[r].parent; }
            if stz_region_node(r) == n { continue; }
            let en = rgns[r].entry;
            if stz_visited_has(en) { stz_pred_set(bb, false, en, btrue, false, 0, 0); }
            else { stz_pred_set(bb, true, en, bfalse, false, 0, 0); }
        }
    }
}

// collectInfos()
fn stz_collect_infos() {
    stz_preds.clear();
    stz_loops_k.clear(); stz_loops_v.clear();
    stz_visited.clear();
    var k = stz_order.len;
    while k > 0 {
        k--;
        let rn = stz_order[k];
        stz_gather_predicates(rn);
        stz_visited_insert(stz_node_entry(rn));
        stz_analyze_loops(rn);
    }
}

// NearestCommonDominator
var stz_ncd_res: i32 = -1;
var stz_ncd_rem: bool = false;
fn stz_ncd_add(bb: i32, remember: bool) {
    if stz_ncd_res < 0 { stz_ncd_res = bb; stz_ncd_rem = remember; return; }
    let nr = dt_find_ncd(DT_DOM, stz_ncd_res, bb);
    if nr != stz_ncd_res { stz_ncd_rem = false; }
    if nr == bb { stz_ncd_rem = stz_ncd_rem || remember; }
    stz_ncd_res = nr;
}

// insertConditions(Loops, PhiInserter)
fn stz_insert_conditions(loops: bool) {
    let conds_len = if loops { stz_loop_conds.len } else { stz_conds.len };
    let dflt = c_int(T_I1, if loops { 1 } else { 0 });
    for ci in conds_len {
        let term = if loops { stz_loop_conds[ci] } else { stz_conds[ci] };
        let parent = inst_parent(term);
        let st = term_succ(term, 0);
        let sf = term_succ(term, 1);
        let var_ = sbu_add_variable(-1, T_I1);
        sbu_add_available_value(var_, if loops { sf } else { parent }, dflt);
        let owner = if loops { sf } else { st };
        stz_ncd_res = -1; stz_ncd_rem = false;
        stz_ncd_add(parent, false);
        var found = false;
        var pi = ScPred { owner: -1, loop_: false, bb: -1, pred: -1, has_w: false, tw: 0, fw: 0 };
        // `for (auto [BB, PI] : Preds)` iterates a DenseMap: the values added before Parent is found are only
        // used if it is not found, and then every entry is added, so the order doesn't matter
        for p in stz_preds {
            if p.owner != owner || p.loop_ != loops { continue; }
            if p.bb == parent { found = true; pi = p; break; }
        }
        if !found {
            for p in stz_preds {
                if p.owner != owner || p.loop_ != loops { continue; }
                sbu_add_available_value(var_, p.bb, p.pred);
                stz_ncd_add(p.bb, true);
            }
        }
        if found {
            set_op(term, 0, pi.pred);
            if pi.has_w {
                let ws: u64[2] = [pi.tw & 0xFFFFFFFF, pi.fw & 0xFFFFFFFF];
                pd_set(term, ws, false, false);
            }
        } else {
            if !stz_ncd_rem { sbu_add_available_value(var_, stz_ncd_res, dflt); }
            sbu_add_use(var_, vals[term].ops);
        }
    }
}

// simplifyConditions()
fn stz_simplify_conditions() {
    var to_erase: i32[>..<] = [];
    for p in stz_preds {
        let c = p.pred;
        let inv = cfh_match_not(c);
        if inv >= 0 && is_inst(inv) && has_one_use_sc(inv) && vals[c].first_use >= 0 && is_inst(c) {
            if iop(inv) == OP_ICMP || iop(inv) == OP_FCMP {
                insts[inst_of(inv)].pred = cmp_inverse_pred(insts[inst_of(inv)].pred as i64) as u8;
                rauw(c, inv);
                to_erase.push(c);
            }
        }
    }
    for i in to_erase { if !is_dead(i) { inst_erase_from_parent(i); } }
}
fn has_one_use_sc(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }

// DeletedPhis helpers
fn stz_del_find(to: i32, phi: i32) -> i64 { for i in stz_del.len { if stz_del[i].to == to && stz_del[i].phi == phi { return i; } } return -1; }
// DeletedPhis keys: DeletedPhis[To] is created by every delPhiValues(_, To) and by mergeIfCompatible's lookups
var stz_del_tos: i32[>..<];
fn stz_del_has_to(to: i32) -> bool { stz_has(stz_del_tos, to) }
fn stz_del_touch(to: i32) { if !stz_has(stz_del_tos, to) { stz_del_tos.push(to); } }
fn stz_del_row(to: i32, phi: i32) -> i64 {
    stz_del_touch(to);
    let i = stz_del_find(to, phi);
    if i >= 0 { return i; }
    stz_del.push(ScDel { to: to, phi: phi, at: 0 });
    stz_del_runs.push(-1);
    stz_del_tail.push(-1);
    return stz_del.len - 1;
}
fn stz_del_append(row: i64, bb: i32, v: i32) {
    let it = stz_del_items.len as i32;
    stz_del_items.push(ScDelItem { bb: bb, v: v, next: -1 });
    if stz_del_tail[row] < 0 { stz_del_runs[row] = it; } else { stz_del_items[stz_del_tail[row]].next = it; }
    stz_del_tail[row] = it;
}
fn stz_del_items_of(row: i64, bbs: i32[>..<]&, vs: i32[>..<]&) {
    bbs.clear(); vs.clear();
    var it = stz_del_runs[row];
    while it >= 0 { bbs.push(stz_del_items[it].bb); vs.push(stz_del_items[it].v); it = stz_del_items[it].next; }
}
fn stz_del_assign(row: i64, bbs: i32[>..<]&, vs: i32[>..<]&) {
    stz_del_runs[row] = -1;
    stz_del_tail[row] = -1;
    for k in bbs.len { stz_del_append(row, bbs[k], vs[k]); }
}

// delPhiValues(From, To)
fn stz_del_phi_values(from: i32, to: i32) {
    stz_del_touch(to);
    var pn = block_first(to);
    while pn >= 0 && iop(pn) == OP_PHI {
        var recorded = false;
        while phi_block_index(pn, from) >= 0 {
            let d = phi_remove_incoming_block(pn, from, false);
            let row = stz_del_row(to, pn);
            stz_del_append(row, from, d);
            if !recorded { stz_affected.push(pn); recorded = true; }
        }
        pn = inst_next(pn);
    }
}
// addPhiValues(From, To)
fn stz_add_phi_values(from: i32, to: i32) {
    var pn = block_first(to);
    while pn >= 0 && iop(pn) == OP_PHI {
        phi_add_incoming(pn, c_poison(vals[pn].ty), from);
        pn = inst_next(pn);
    }
    if !stz_has(stz_added_to, to) { stz_added_to.push(to); }
    stz_added.push(ScAdded { to: to, from: from });
}

// findUndefBlocks(PHIBlock, Incomings, UndefBlks)
fn stz_find_undef_blocks(phib: i32, incomings: i32[>..<]&, undef: i32[>..<]&) {
    var visited: i32[>..<] = [];
    var stk: i32[>..<] = [];
    if phib == rgns[stzf_r].exit {
        each_pred(phib) { p => if rgn_contains(stzf_r, p) { stk.push(p); } };
    } else {
        each_pred(phib) { p => stk.push(p); };
    }
    while stk.len > 0 {
        let cur = stk.pop();
        if stz_has(visited, cur) { continue; }
        visited.push(cur);
        if stz_has(stz_flowset, cur) { each_pred(cur) { p => stk.push(p); }; }
        else if !stz_has(incomings, cur) { undef.push(cur); }
    }
}

// EquivalenceClasses<PHINode *>: leader per member (-1 = not inserted)
var stz_eq_k: i32[>..<];
var stz_eq_leader: i32[>..<];
fn stz_eq_insert(p: i32) { if !stz_has(stz_eq_k, p) { stz_eq_k.push(p); stz_eq_leader.push(p); } }
fn stz_eq_find(p: i32) -> i32 { for i in stz_eq_k.len { if stz_eq_k[i] == p { return stz_eq_leader[i]; } } return -1; }
fn stz_eq_union(la: i32, lb: i32) { for i in stz_eq_k.len { if stz_eq_leader[i] == lb { stz_eq_leader[i] = la; } } }

// mergeIfCompatible(PhiClasses, A, B)
fn stz_merge_if_compatible(a: i32, b: i32) {
    stz_eq_insert(a);
    stz_eq_insert(b);
    let la = stz_eq_find(a);
    let lb = stz_eq_find(b);
    if la == lb { return; }
    let ra = stz_del_row(inst_parent(la), la);
    let rb = stz_del_row(inst_parent(lb), lb);
    var abbs: i32[>..<] = [];
    var avs: i32[>..<] = [];
    var bbbs: i32[>..<] = [];
    var bvs: i32[>..<] = [];
    stz_del_items_of(ra, abbs, avs);
    stz_del_items_of(rb, bbbs, bvs);
    // DenseMap<BasicBlock *, Value *> Mergeable(IncomingA): first value per block
    var mb: i32[>..<] = [];
    var mv: i32[>..<] = [];
    for k in abbs.len { if !stz_has(mb, abbs[k]) { mb.push(abbs[k]); mv.push(avs[k]); } }
    for k in bbbs.len {
        var idx: i64 = -1;
        for j in mb.len { if mb[j] == bbbs[k] { idx = j; } }
        if idx >= 0 && mv[idx] != bvs[k] { return; }
        if idx < 0 { mb.push(bbbs[k]); mv.push(bvs[k]); }
    }
    // IncomingA.assign(Mergeable): the order of a DenseMap; its only readers (SSAUpdater::AddAvailableValue per
    // block, any_of over the constant ones) don't depend on it
    stz_del_assign(ra, mb, mv);
    stz_eq_union(la, lb);
}

// setPhiValues()
fn stz_set_phi_values() {
    var inserted: i32[>..<] = [];
    var undef_to: i32[>..<] = [];
    var undef_at: i64[>..<] = [];
    var undef_n: i64[>..<] = [];
    var undef_pool: i32[>..<] = [];
    stz_eq_k.clear(); stz_eq_leader.clear();
    for to in stz_added_to {
        if !stz_del_has_to(to) { continue; }
        var ub: i32[>..<] = [];
        var incs: i32[>..<] = [];
        var first_row: i64 = -1;
        for i in stz_del.len { if stz_del[i].to == to { first_row = i; break; } }
        if first_row >= 0 {
            var bbs: i32[>..<] = [];
            var vs: i32[>..<] = [];
            stz_del_items_of(first_row, bbs, vs);
            for b in bbs { if !stz_has(incs, b) { incs.push(b); } }
            stz_find_undef_blocks(to, incs, ub);
        }
        undef_to.push(to);
        undef_at.push(undef_pool.len);
        for b in ub { undef_pool.push(b); }
        undef_n.push(ub.len);
        for i in stz_del.len {
            if stz_del[i].to != to { continue; }
            let phi = stz_del[i].phi;
            var bbs: i32[>..<] = [];
            var vs: i32[>..<] = [];
            stz_del_items_of(i, bbs, vs);
            var ips: i32[>..<] = [];
            for v in vs { if is_inst(v) && iop(v) == OP_PHI { ips.push(v); } }
            for op_ in ips {
                if !stz_del_has_to(inst_parent(op_)) { continue; }
                stz_merge_if_compatible(phi, op_);
            }
        }
    }
    for to in stz_added_to {
        if !stz_del_has_to(to) { continue; }
        var ui: i64 = -1;
        for k in undef_to.len { if undef_to[k] == to { ui = k; } }
        for i in stz_del.len {
            if stz_del[i].to != to { continue; }
            let phi = stz_del[i].phi;
            let ty: i32 = vals[phi].ty;
            let poison = c_poison(ty);
            ssa_init(ty, "");
            ssa_add_available_value(func_entry(stzf_fn), poison);
            ssa_add_available_value(to, poison);
            let leader = stz_eq_find(phi);
            let use_leader = leader >= 0 && leader != phi;
            let row = if use_leader { stz_del_row(inst_parent(leader), leader) } else { i };
            var bbs: i32[>..<] = [];
            var vs: i32[>..<] = [];
            stz_del_items_of(row, bbs, vs);
            var cps: i32[>..<] = [];
            for k in bbs.len {
                ssa_add_available_value(bbs[k], vs[k]);
                if is_constant(vs[k]) { cps.push(bbs[k]); }
            }
            if ui >= 0 {
                for k in undef_n[ui] {
                    let ub = undef_pool[undef_at[ui] + k];
                    var dom = false;
                    for cp in cps { if dt_dominates_block(DT_DOM, cp, ub) { dom = true; } }
                    if dom { continue; }
                    if ssa_has_value_for_block(ub) { continue; }
                    ssa_add_available_value(ub, poison);
                }
            }
            for a in stz_added {
                if a.to != to { continue; }
                let v = ssa_get_value_at_end_of_block(a.from);
                // PHINode::setIncomingValueForBlock(FI, V): every entry of FI from the first one on
                let fi = phi_block_index(phi, a.from);
                if fi < 0 { fatal("internal: StructurizeCFG: missing incoming block"); }
                for k in fi..nops(phi) { if op_aux(phi, k) == a.from { set_op(phi, k, v); } }
            }
            stz_affected.push(phi);
            for x in ssa_inserted { inserted.push(x); }
        }
    }
    for x in inserted { stz_affected.push(x); }
}

fn stz_phi_alive(p: i32) -> bool { p >= 0 && !is_dead(p) && is_inst(p) && iop(p) == OP_PHI }
fn stz_hoisted_get(v: i32) -> i32 { for k in stz_hoisted_k.len { if stz_hoisted_k[k] == v { return stz_hoisted_v[k]; } } return -1; }

// simplifyHoistedPhis()
fn stz_simplify_hoisted_phis() {
    for phi in stz_affected {
        if !stz_phi_alive(phi) || nops(phi) != 2 { continue; }
        for i in 2 {
            let v = op(phi, i);
            let hb = stz_hoisted_get(v);
            if hb < 0 { continue; }
            let ov = op(phi, 1 - i);
            if !(is_inst(ov) && iop(ov) == OP_PHI) { continue; }
            var pidx: i64 = -1;
            for k in nops(ov) { if vals[op(ov, k)].kind == VK_POISON { pidx = k; break; } }
            if pidx < 0 || !dt_dominates_block(DT_DOM, hb, op_aux(ov, pidx)) { continue; }
            set_op(ov, pidx, v);
            if dt_value_dominates_inst(ov, phi) { set_op(phi, i, ov); }
        }
    }
}

// simplifyAffectedPhis()
fn stz_simplify_affected_phis() {
    var changed = true;
    while changed {
        changed = false;
        for phi in stz_affected {
            if !stz_phi_alive(phi) { continue; }
            let mark = is_ops.len;
            let n = nops(phi);
            for k in n { is_ops.push(op(phi, k)); }
            var r = simplify_inst_with_ops(phi, mark, n, sq_without_undef(sq_new(-1)), RECURSION_LIMIT);
            is_ops.resize(mark);
            if r == phi { r = c_poison(vals[phi].ty); }
            if r >= 0 {
                rauw(phi, r);
                inst_erase_from_parent(phi);
                changed = true;
            }
        }
    }
}

// killTerminator(BB): the terminator's debug location (-1 = none)
fn stz_kill_terminator(bb: i32) -> i32 {
    let t = block_terminator(bb);
    if t < 0 { return -1; }
    var ss: i32[>..<] = [];
    for k in term_nsucc(t) { ss.push(term_succ(t, k)); }
    for s in ss { stz_del_phi_values(bb, s); }
    let dl = inst_get_md(t, 0);
    inst_erase_from_parent(t);
    return dl;
}

// changeExit(Node, NewExit, IncludeDominator)
fn stz_change_exit(node: i32, nex: i32, incl: bool) {
    if node < 0 {
        let sr = stz_node_region(node);
        let old = rgns[sr].exit;
        var dom: i32 = -1;
        var ps: i32[>..<] = [];
        each_pred(old) { p => ps.push(p); };
        for bb in ps {
            if !rgn_contains(sr, bb) { continue; }
            stz_del_phi_values(bb, old);
            // BB->getTerminator()->replaceUsesOfWith(OldExit, NewExit): nothing when they are equal
            let t = block_terminator(bb);
            if old != nex { for k in nops(t) { if op(t, k) == old { set_op(t, k, nex); } } }
            stz_add_phi_values(bb, nex);
            if incl { dom = if dom < 0 { bb } else { dt_find_ncd(DT_DOM, dom, bb) }; }
        }
        if dom >= 0 { dt_change_idom(stzf_fn, DT_DOM, nex, dom); }
        rgns[sr].exit = nex;
    } else {
        let bb = node;
        let dl = stz_kill_terminator(bb);
        let br = create_inst(OP_BR, T_VOID, [nex]);
        block_append_inst(bb, br);
        if dl >= 0 { inst_set_md(br, 0, dl); }
        stz_add_phi_values(bb, nex);
        if incl { dt_change_idom(stzf_fn, DT_DOM, nex, bb); }
    }
}

// getNextFlow(Dominator)
fn stz_get_next_flow(dom: i32) -> i32 {
    let ins = if stz_order.len == 0 { rgns[stzf_r].exit } else { stz_node_entry(stz_order[stz_order.len - 1]) };
    let flow = create_block_before(stzf_fn, ins, "Flow");
    stz_flowset.push(flow);
    dt_add_new_block(stzf_fn, DT_DOM, flow, dom);
    rg_set_region_for(flow, stzf_r);
    return flow;
}

// needPrefix(NeedEmpty): (block, debug location)
fn stz_need_prefix(need_empty: bool) -> i32, i32 {
    let en = stz_node_entry(stz_prev);
    if stz_prev >= 0 {
        let dl = stz_kill_terminator(en);
        if !need_empty || first_insertion_pt_cfh(en) < 0 { return en, dl; }
    }
    let flow = stz_get_next_flow(en);
    stz_change_exit(stz_prev, flow, true);
    stz_prev = flow;
    stz_prev_valid = true;
    return flow, -1;
}
// needPostfix(Flow, ExitUseAllowed)
fn stz_need_postfix(flow: i32, exit_use_allowed: bool) -> i32 {
    if stz_order.len > 0 || !exit_use_allowed { return stz_get_next_flow(flow); }
    let ex = rgns[stzf_r].exit;
    dt_change_idom(stzf_fn, DT_DOM, ex, flow);
    stz_add_phi_values(flow, ex);
    return ex;
}
// setPrevNode(BB)
fn stz_set_prev_node(bb: i32) {
    if rgn_contains(stzf_r, bb) { stz_prev = bb; stz_prev_valid = true; } else { stz_prev_valid = false; }
}
// dominatesPredicates(BB, Node)
fn stz_dominates_predicates(bb: i32, node: i32) -> bool {
    let en = stz_node_entry(node);
    for p in stz_preds { if p.owner == en && !p.loop_ && !dt_dominates_block(DT_DOM, bb, p.bb) { return false; } }
    return true;
}
// isPredictableTrue(Node)
fn stz_is_predictable_true(node: i32) -> bool {
    let en = stz_node_entry(node);
    if !stz_prev_valid { return true; }
    var dominated = false;
    let btrue = c_int(T_I1, 1);
    for p in stz_preds {
        if p.owner != en || p.loop_ { continue; }
        if p.pred != btrue { return false; }
        if !dominated && dt_dominates_block(DT_DOM, p.bb, stz_node_entry(stz_prev)) { dominated = true; }
    }
    return dominated;
}

fn stz_new_condbr(bb: i32, t: i32, f: i32, dl: i32) -> i32 {
    let br = create_inst(OP_CONDBR, T_VOID, [c_poison(T_I1), t, f]);
    block_append_inst(bb, br);
    if dl >= 0 { inst_set_md(br, 0, dl); }
    return br;
}

// wireFlow(ExitUseAllowed, LoopEnd)
recursive fn stz_wire_flow(exit_use_allowed: bool, loop_end: i32) {
    let node = stz_order[stz_order.len - 1];
    stz_order.pop();
    stz_visited_insert(stz_node_entry(node));
    if stz_is_predictable_true(node) {
        if stz_prev_valid { stz_change_exit(stz_prev, stz_node_entry(node), true); }
        stz_prev = node;
        stz_prev_valid = true;
    } else {
        let flow, dl = stz_need_prefix(false);
        let en = stz_node_entry(node);
        let next = stz_need_postfix(flow, exit_use_allowed);
        let br = stz_new_condbr(flow, en, next, dl);
        stz_conds.push(br);
        stz_add_phi_values(flow, en);
        dt_change_idom(stzf_fn, DT_DOM, en, flow);
        stz_prev = node;
        stz_prev_valid = true;
        while stz_order.len > 0 && !(loop_end >= 0 && stz_visited_has(loop_end)) &&
              stz_dominates_predicates(en, stz_order[stz_order.len - 1]) {
            stz_handle_loops(false, loop_end);
        }
        stz_change_exit(stz_prev, next, false);
        stz_set_prev_node(next);
    }
}

// handleLoops(ExitUseAllowed, LoopEnd)
recursive fn stz_handle_loops(exit_use_allowed: bool, loop_end0: i32) {
    let node = stz_order[stz_order.len - 1];
    var loop_start = stz_node_entry(node);
    if stz_loops_get(loop_start) < 0 {
        stz_wire_flow(exit_use_allowed, loop_end0);
        return;
    }
    if !stz_is_predictable_true(node) { let f, d = stz_need_prefix(true); loop_start = f; }
    var loop_end = stz_loops_get(stz_node_entry(node));
    stz_wire_flow(false, loop_end);
    while !stz_visited_has(loop_end) { stz_handle_loops(false, loop_end); }
    let le, dl = stz_need_prefix(false);
    loop_end = le;
    let next = stz_need_postfix(loop_end, exit_use_allowed);
    let br = stz_new_condbr(loop_end, next, loop_start, dl);
    stz_loop_conds.push(br);
    stz_add_phi_values(loop_end, loop_start);
    stz_set_prev_node(next);
}

// createFlow()
fn stz_create_flow() {
    let ex = rgns[stzf_r].exit;
    let edx = dt_dominates_block(DT_DOM, rgns[stzf_r].entry, ex);
    stz_affected.clear();
    stz_del.clear(); stz_del_runs.clear(); stz_del_tail.clear(); stz_del_items.clear(); stz_del_tos.clear();
    stz_added_to.clear(); stz_added.clear();
    stz_conds.clear(); stz_loop_conds.clear();
    stz_prev_valid = false;
    stz_visited.clear();
    while stz_order.len > 0 { stz_handle_loops(edx, -1); }
    if stz_prev_valid { stz_change_exit(stz_prev, ex, edx); }
}

// ParentRegion->blocks(): a DFS from the entry that does not cross the exit
fn stz_region_blocks(out: i32[>..<]&) {
    let ex = rgns[stzf_r].exit;
    var seen: i32[>..<] = [];
    seen.push(ex);
    var stk: i32[>..<] = [];
    var nxt: i64[>..<] = [];
    let en = rgns[stzf_r].entry;
    seen.push(en);
    out.push(en);
    stk.push(en); nxt.push(0);
    while stk.len > 0 {
        let t = stk.len - 1;
        let b = stk[t];
        let term = block_terminator(b);
        let n = if term < 0 { 0 } else { term_nsucc(term) };
        if nxt[t] >= n { stk.pop(); nxt.pop(); continue; }
        let s = term_succ(term, nxt[t]);
        nxt[t] = nxt[t] + 1;
        if stz_has(seen, s) { continue; }
        seen.push(s);
        out.push(s);
        stk.push(s); nxt.push(0);
    }
}

// rebuildSSA()
fn stz_rebuild_ssa() {
    var bbs: i32[>..<] = [];
    stz_region_blocks(bbs);
    for bb in bbs {
        var i = block_first(bb);
        while i >= 0 {
            var initialized = false;
            var us: i32[>..<] = [];
            var u = vals[i].first_use;
            while u >= 0 { us.push(u); u = uses[u].next; }
            for x in us {
                let user = uses[x].user;
                if !is_inst(user) { continue; }
                if inst_parent(user) == bb { continue; }
                if iop(user) == OP_PHI && phi_block(user, (x - vals[user].ops) as i64) == bb { continue; }
                if dt_value_dominates_inst(i, user) { continue; }
                if !initialized {
                    ssa_init(vals[i].ty, "");
                    ssa_add_available_value(func_entry(stzf_fn), c_poison(vals[i].ty));
                    ssa_add_available_value(bb, i);
                    initialized = true;
                }
                ssa_rewrite_use_after_insertions(x);
            }
            i = inst_next(i);
        }
    }
}

// SSAUpdaterBulk::RewriteAndOptimizeAllUses(DT)
fn stz_rewrite_and_optimize_all_uses() {
    sbu_rewrite_all_uses(stzf_fn);
    var phis: i32[>..<] = [];
    for p in sbu_inserted { phis.push(p); }
    if phis.len == 0 { return; }
    // simplifyPass: simplifyInstruction(PHI, DL) (no dominator tree)
    let s = sq_no_dt;
    sq_no_dt = true;
    for k in phis.len {
        let p = phis[k];
        let r = simplify_instruction(p);
        if r >= 0 {
            rauw(p, r);
            inst_erase_from_parent(p);
            phis[k] = -1;
        }
    }
    sq_no_dt = s;
    // deduplicatePass: per block (independently), EliminateNewDuplicatePHINodes on its first NumNewPHIs PHIs
    var bbs: i32[>..<] = [];
    var cnt: i64[>..<] = [];
    for p in phis {
        if p < 0 { continue; }
        let b = inst_parent(p);
        var idx: i64 = -1;
        for j in bbs.len { if bbs[j] == b { idx = j; } }
        if idx < 0 { bbs.push(b); cnt.push(1); } else { cnt[idx] = cnt[idx] + 1; }
    }
    // `for (auto [BB, NumNewPHIs] : BBs)` iterates a SmallDenseMap keyed by block pointers. Each block is
    // deduplicated on its own, but replacing a PHI in one block can make two PHIs of another block identical:
    // then the result depends on the pointer order. We process the blocks in our order and fail loudly if a merge
    // needed a replacement made in another block (stz_snap: the operands before the pass), or if a merge that
    // another order would make is left undone.
    stz_snap_k.clear(); stz_snap_at.clear(); stz_snap_v.clear();
    for b in bbs {
        var ps: i32[>..<] = [];
        stz_phi_list(b, ps);
        for p in ps {
            stz_snap_k.push(p);
            stz_snap_at.push(stz_snap_v.len);
            for k in nops(p) { stz_snap_v.push(op(p, k)); }
        }
    }
    stz_dedup_checking = true;
    for j in bbs.len { stz_eliminate_new_duplicate_phis(bbs[j], cnt[j]); }
    stz_dedup_checking = false;
    if bbs.len >= 2 {
        for b in bbs {
            var ps: i32[>..<] = [];
            stz_phi_list(b, ps);
            var news: i32[>..<] = [];
            for p in ps { if stz_has(phis, p) { news.push(p); } }
            for i in news.len {
                for x in ps {
                    if x == news[i] { continue; }
                    if stz_has(news, x) && cfh_index_of(news, x) < i { continue; }
                    if ii_is_identical_when_defined(news[i], x, false) {
                        fatal("StructurizeCFG: deduplicating new PHIs depends on the SmallDenseMap pointer order (not ported)");
                    }
                }
            }
        }
    }
}
fn stz_phi_list(bb: i32, out: i32[>..<]&) {
    out.clear();
    var i = block_first(bb);
    while i >= 0 && iop(i) == OP_PHI { out.push(i); i = inst_next(i); }
}
var stz_snap_k: i32[>..<];
var stz_snap_at: i64[>..<];
var stz_snap_v: i32[>..<];
var stz_dedup_checking: bool = false;
fn stz_snap_same(a: i32, b: i32) -> bool {
    var ia: i64 = -1;
    var ib: i64 = -1;
    for k in stz_snap_k.len { if stz_snap_k[k] == a { ia = k; } if stz_snap_k[k] == b { ib = k; } }
    if ia < 0 || ib < 0 { return false; }
    for k in nops(a) { if stz_snap_v[stz_snap_at[ia] + k] != stz_snap_v[stz_snap_at[ib] + k] { return false; } }
    return true;
}
fn stz_replace_if_identical(phi: i32, repl: i32) -> bool {
    if !ii_is_identical_when_defined(phi, repl, false) { return false; }
    if stz_dedup_checking && !stz_snap_same(phi, repl) {
        fatal("StructurizeCFG: deduplicating new PHIs depends on the SmallDenseMap pointer order (not ported)");
    }
    rauw(phi, repl);
    inst_erase_from_parent(phi);
    return true;
}
// EliminateNewDuplicatePHINodes(BB, FirstExistingPN): the first n PHIs are the new ones
fn stz_eliminate_new_duplicate_phis(bb: i32, n0: i64) {
    var n = n0;
    var ps: i32[>..<] = [];
    stz_phi_list(bb, ps);
    var first_existing: i32 = if (n as i64) < ps.len { ps[n] } else { -1 };
    // new PHIs among themselves
    var i: i64 = 0;
    while true {
        stz_phi_list(bb, ps);
        var news: i64 = 0;
        while news < ps.len && ps[news] != first_existing { news++; }
        if i >= news { break; }
        let a = ps[i];
        var j = i + 1;
        while true {
            stz_phi_list(bb, ps);
            var nn: i64 = 0;
            while nn < ps.len && ps[nn] != first_existing { nn++; }
            if j >= nn { break; }
            if !stz_replace_if_identical(ps[j], a) { j++; }
        }
        i++;
    }
    // existing PHIs: replace identical new ones
    if first_existing < 0 { return; }
    var e = first_existing;
    while e >= 0 && iop(e) == OP_PHI {
        stz_phi_list(bb, ps);
        var k: i64 = 0;
        while true {
            stz_phi_list(bb, ps);
            var nn: i64 = 0;
            while nn < ps.len && ps[nn] != first_existing { nn++; }
            if k >= nn { break; }
            if !stz_replace_if_identical(ps[k], e) { k++; }
        }
        stz_phi_list(bb, ps);
        if ps.len > 0 && ps[0] == first_existing { return; }
        e = inst_next(e);
    }
}

// StructurizeCFG::run(R, DT, TTI)
fn stz_run_region(r: i32) -> bool {
    if rgns[r].exit < 0 { return false; }
    let et = block_terminator(rgns[r].entry);
    if et >= 0 && iop(et) == OP_CALLBR { return false; }
    stzf_r = r;
    stz_hoisted_k.clear(); stz_hoisted_v.clear();
    stz_flowset.clear();
    stz_order_nodes();
    stz_collect_infos();
    stz_create_flow();
    sbu_begin();
    stz_insert_conditions(false);
    stz_insert_conditions(true);
    stz_rewrite_and_optimize_all_uses();
    stz_set_phi_values();
    stz_simplify_hoisted_phis();
    stz_simplify_conditions();
    stz_simplify_affected_phis();
    stz_rebuild_ssa();
    stz_order.clear(); stz_visited.clear(); stz_preds.clear(); stz_conds.clear(); stz_loops_k.clear(); stz_loops_v.clear();
    stz_loop_conds.clear(); stz_flowset.clear();
    return true;
}

// addRegionIntoQueue(R, Regions)
recursive fn stz_add_region_into_queue(r: i32, q: i32[>..<]&) {
    q.push(r);
    var k: i64 = 0;
    while k < rgn_kids.len { if rgn_kids[k] == r { stz_add_region_into_queue(rgn_kids[k + 1], q); } k += 2; }
}

// StructurizeCFGPass::run
fn structurize_cfg_run(fv: i32, skip_uniform: bool) -> u32 {
    var skip = skip_uniform;
    if flag_given("structurizecfg-skip-uniform-regions") { skip = flag_bool("structurizecfg-skip-uniform-regions", false); }
    if skip { fatal("structurizecfg: skip-uniform-regions (UniformityInfo) is not ported yet"); }
    stzf_fn = fv;
    dt_get(fv, DT_DOM);
    ri_compute(fv);
    tti_init_function(fv, globs[glob_of(fv)].module);
    var q: i32[>..<] = [];
    stz_add_region_into_queue(ri_top, q);
    var changed = false;
    while q.len > 0 {
        let r = q.pop();
        if stz_run_region(r) { changed = true; }
    }
    if !changed { return PA_ALL; }
    return (1 as u32) << A_DOMTREE;
}
