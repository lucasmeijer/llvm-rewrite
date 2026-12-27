// AACallEdges (CallSite / Function), the CachedReachabilityAA machinery (ReachabilityQueryInfo, checkQueryCache,
// rememberResult, updateImpl), AAIntraFnReachabilityFunction and AAInterFnReachabilityFunction: a port of their
// parts of llvm/lib/Transforms/IPO/AttributorAttributes.cpp, plus getOrCreateUniqueBlockExecutionSet from
// llvm/include/llvm/Transforms/IPO/Attributor.h.
//
// AACallEdges: h0 the callees (SetVector), b0 HasUnknownCallee, b1 HasUnknownCalleeNonAsm.
// Reachability AAs: h0 QueryVector (query ids), u0 the QueryCache map ((from, to) -> vector of query ids),
// h1 DeadEdges (packed (from, to)), h2 DeadBlocks.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import domtree;
import attributor;
import attributor_query;
import attributor_ici;
import attributor_aas;
import attributor_dead;
import attributor_pv;

// ---------------------------------------------------------------------------------------------
// AACallEdges

fn ce_construct(i: i32) { let h = av_new(); aas[i].h0 = h; aas[i].b0 = false; aas[i].b1 = false; }
fn ce_has_unknown_callee(e: i32) -> bool { aas[e].b0 }
fn ce_add_called_function(i: i32, f: i32, change: bool&) { if av_insert(aas[i].h0, f as i64) { change = true; } }
fn ce_set_has_unknown_callee(i: i32, non_asm: bool, change: bool&) {
    if !aas[i].b0 { change = true; }
    if non_asm && !aas[i].b1 { change = true; }
    if non_asm { aas[i].b1 = true; }
    aas[i].b0 = true;
}
// hasAssumption(attribute set, Name): the "llvm.assume" string attribute lists it
fn atr_has_assumption(s: i32, name: const u8[:]) -> bool {
    let a = aset_find_str(s, "llvm.assume");
    if a < 0 || attrs[a].sval < 0 { return false; }
    let v = sbytes(attrs[a].sval);
    var found = false;
    each_split(v, ',') { if it == name { found = true; } };
    return found;
}
// AACallEdgesCallSite::updateImpl
recursive fn ce_call_site_update(i: i32) -> bool {
    var change = false;
    let cb = irp_ctx_i(aas[i].pos);
    let callee = cb_callee(cb);
    if vals[callee].kind == VK_INLINEASM {
        let side_effects = atr_inline_asm_has_side_effects(callee);
        var has_no_call_asm = atr_has_assumption(alist_fn(globs[glob_of(inst_func(cb))].attrs), "ompx_no_call_asm") ||
                              atr_has_assumption(alist_fn(insts[inst_of(cb)].attrs), "ompx_no_call_asm");
        if side_effects && !has_no_call_asm { ce_set_has_unknown_callee(i, false, change); }
        return change;
    }
    if atr_call_is_indirect(cb) {
        let ici = atr_get_aa(AAK_INDIRECT_CALL_INFO, aas[i].pos, i, DEP_OPTIONAL);
        let known = if ici >= 0 { ici_known_callees(ici) } else { -1 };
        if known >= 0 {
            for k in av_len(known) { ce_add_called_function(i, av_geti(known, k), change); }
            return change;
        }
    }
    ce_process_called_operand(i, callee, cb, change);
    let m = at_mark();
    acs_callback_uses(cb);
    let cbu = av_new();
    for j in m..at_stk.len { av_push(cbu, at_stk[j]); }
    at_release(m);
    for k in av_len(cbu) { ce_process_called_operand(i, uses[av_geti(cbu, k)].val, cb, change); }
    return change;
}
fn atr_inline_asm_has_side_effects(v: i32) -> bool { asms[vals[v].sub].side != 0 }
// ProcessCalledOperand
recursive fn ce_process_called_operand(i: i32, v: i32, ctx: i32, change: bool&) {
    if is_constant(v) {
        if vals[v].kind == VK_FUNC { ce_add_called_function(i, v, change); }
        else { ce_set_has_unknown_callee(i, true, change); }
        return;
    }
    var uai = false;
    let m = at_mark();
    if !atr_get_assumed_simplified_values(irp_value(v), i, AA_ANY, uai, true) { at_stk.push(v as i64); at_stk.push(ctx as i64); }
    let vs = av_new();
    var j = m;
    while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
    at_release(m);
    for k in av_len(vs) {
        let x = av_geti(vs, k);
        if vals[x].kind == VK_FUNC { ce_add_called_function(i, x, change); }
        else { ce_set_has_unknown_callee(i, true, change); }
    }
}
// AACallEdgesFunction::updateImpl
recursive fn ce_function_update(i: i32) -> bool {
    var change = false;
    var uai = false;
    let ok = atr_check_call_like(i, uai, true, false) { cb => ce_fn_visit(i, cb, change) };
    if !ok { ce_set_has_unknown_callee(i, true, change); }
    return change;
}
recursive fn ce_fn_visit(i: i32, cb: i32, change: bool&) -> bool {
    let e = atr_get_aa(AAK_CALL_EDGES, irp_cs_function(cb), i, DEP_REQUIRED);
    if e < 0 { return false; }
    if aas[e].b1 { ce_set_has_unknown_callee(i, true, change); }
    if aas[e].b0 { ce_set_has_unknown_callee(i, false, change); }
    let h = aas[e].h0;
    for k in av_len(h) { ce_add_called_function(i, av_geti(h, k), change); }
    return true;
}

// ---------------------------------------------------------------------------------------------
// ReachabilityQueryInfo and the exclusion sets

struct RQ { from: i32, to: i32, es: i32, reachable: bool }
var rqs: RQ[>..];
var at_exclusion_sets: i32 = -1;    // vector of vectors (sorted members)

fn rq_construct(i: i32) {
    let a = av_new(); let b = av_new(); let c = av_new();
    aas[i].h0 = a; aas[i].h1 = b; aas[i].h2 = c;
    aas[i].u0 = ah_new_map() as u64;
}
fn rq_key(from: i32, to: i32) -> u64 { ((from as u64) << 32) | (to as u64) }
fn rq_new(from: i32, to: i32, es: i32, reachable: bool) -> i32 { let r = rqs.len as i32; rqs.push(RQ { from: from, to: to, es: es, reachable: reachable }); return r; }
fn rq_cache_vec(i: i32, from: i32, to: i32, create: bool) -> i32 {
    let m = aas[i].u0 as u32;
    var h = ah_get(m, rq_key(from, to), -1) as i32;
    if h < 0 && create { h = av_new(); ah_set(m, rq_key(from, to), h as i64); }
    return h;
}
fn rq_cache_find(i: i32, from: i32, to: i32, es: i32) -> i32 {
    let h = rq_cache_vec(i, from, to, false);
    if h < 0 { return -1; }
    for k in av_len(h) { let r = av_geti(h, k); if rqs[r].es == es { return r; } }
    return -1;
}
fn rq_cache_insert(i: i32, r: i32) { let h = rq_cache_vec(i, rqs[r].from, rqs[r].to, true); av_push(h, r as i64); }
fn rq_cache_erase(i: i32, r: i32) {
    let h = rq_cache_vec(i, rqs[r].from, rqs[r].to, false);
    if h < 0 { return; }
    for k in av_len(h) { if av_geti(h, k) == r { av_erase_at(h, k); return; } }
    for k in av_len(h) { if rqs[av_geti(h, k)].es == rqs[r].es { av_erase_at(h, k); return; } }
}
// getOrCreateUniqueBlockExecutionSet for the instructions on at_stk[m..] (-1: none / empty)
fn rq_exclusion_set(m: i64) -> i32 {
    if at_stk.len == m { return -1; }
    let sorted = av_new();
    for j in m..at_stk.len { av_insert(sorted, at_stk[j]); }
    let n = av_len(sorted);
    // insertion sort
    for a in 1..n {
        let x = av_get(sorted, a);
        var b = a - 1;
        while b >= 0 && av_get(sorted, b) > x { av_set(sorted, b + 1, av_get(sorted, b)); b -= 1; }
        av_set(sorted, b + 1, x);
    }
    for k in av_len(at_exclusion_sets) {
        let h = av_geti(at_exclusion_sets, k);
        if av_len(h) != n { continue; }
        var same = true;
        for j in n { if av_get(h, j) != av_get(sorted, j) { same = false; break; } }
        if same { return k as i32; }
    }
    av_push(at_exclusion_sets, sorted as i64);
    return (av_len(at_exclusion_sets) - 1) as i32;
}
fn rq_es_contains(es: i32, x: i32) -> bool {
    if es < 0 { return false; }
    return av_has(av_geti(at_exclusion_sets, es as i64), x as i64);
}
// checkQueryCache: (answered, reachable, the temporary query if not answered)
fn rq_check_query_cache(i: i32, from: i32, to: i32, es: i32) -> bool, bool, i32 {
    if !aa_is_valid(i) { return true, true, -1; }
    if es >= 0 {
        let pr = rq_cache_find(i, from, to, -1);
        if pr >= 0 && !rqs[pr].reachable { return true, false, -1; }
    }
    let r = rq_cache_find(i, from, to, es);
    if r >= 0 { return true, rqs[r].reachable, -1; }
    let s = rq_new(from, to, es, false);
    rq_cache_insert(i, s);
    return false, false, s;
}
// rememberResult
fn rq_remember_result(i: i32, r: i32, reachable: bool, used_exclusion_set: bool, temporary: bool) -> bool {
    rqs[r].reachable = reachable;
    let q = rqs[r];
    if temporary { rq_cache_erase(i, r); }
    if reachable || !used_exclusion_set {
        if rq_cache_find(i, q.from, q.to, -1) < 0 {
            let n = rq_new(q.from, q.to, -1, reachable);
            av_push(aas[i].h0, n as i64);
            rq_cache_insert(i, n);
        }
    }
    if temporary && !reachable && used_exclusion_set {
        let n = rq_new(q.from, q.to, q.es, reachable);
        av_push(aas[i].h0, n as i64);
        rq_cache_insert(i, n);
    }
    if !reachable && temporary { atr_register_for_update(i); }
    return reachable;
}
// CachedReachabilityAA::updateImpl
recursive fn rq_update(i: i32) -> bool {
    var changed = false;
    let e = av_len(aas[i].h0);
    for u in e {
        let r = av_geti(aas[i].h0, u);
        if rqs[r].reachable { continue; }
        var res = false;
        if aas[i].kind == AAK_INTRA_REACH { res = intra_is_reachable_impl(i, r, false); }
        else { res = inter_is_reachable_impl(i, r, false); }
        if res { changed = true; }
    }
    return changed;
}

// ---------------------------------------------------------------------------------------------
// AAIntraFnReachabilityFunction

recursive fn intra_update(i: i32) -> bool {
    let lv = atr_get_aa(AAK_IS_DEAD, aas[i].pos, i, DEP_OPTIONAL);
    if lv >= 0 {
        var all = true;
        let de = aas[i].h1;
        for k in av_len(de) { let x = av_get(de, k) as u64; if !dead_is_edge_dead(lv, (x >> 32) as i32, (x & 0xFFFFFFFF) as i32) { all = false; break; } }
        if all {
            let db = aas[i].h2;
            for k in av_len(db) { if !dead_is_assumed_dead_bb(lv, av_geti(db, k)) { all = false; break; } }
        }
        if all { return false; }
    }
    av_clear(aas[i].h1);
    av_clear(aas[i].h2);
    return rq_update(i);
}
// isAssumedReachable(A, From, To, ExclusionSet): the exclusion set is the instructions on at_stk[m..]
recursive fn intra_is_assumed_reachable(i: i32, from: i32, to: i32, es: i32) -> bool {
    if from == to { return true; }
    let answered, res, s = rq_check_query_cache(i, from, to, es);
    if answered { return res; }
    return intra_is_reachable_impl(i, s, true);
}
fn intra_will_reach_in_block(from: i32, to: i32, es: i32, origin: i32, used: bool&) -> bool {
    var ip = from;
    while ip >= 0 && ip != to {
        if es >= 0 && ip != origin && rq_es_contains(es, ip) { used = true; break; }
        ip = inst_next(ip);
    }
    return ip == to;
}
recursive fn intra_is_reachable_impl(i: i32, r: i32, temporary: bool) -> bool {
    let q = rqs[r];
    let origin = q.from;
    var used_es = false;
    let from_bb = inst_parent(q.from);
    let to_bb = inst_parent(q.to);
    if from_bb == to_bb && intra_will_reach_in_block(q.from, q.to, q.es, origin, used_es) { return rq_remember_result(i, r, true, used_es, temporary); }
    if !intra_will_reach_in_block(block_first(to_bb), q.to, q.es, origin, used_es) { return rq_remember_result(i, r, false, used_es, temporary); }
    let f = block_func(from_bb);
    let excl = ah_new_map();
    var nexcl: i64 = 0;
    if q.es >= 0 {
        let h = av_geti(at_exclusion_sets, q.es as i64);
        for k in av_len(h) { let x = av_geti(h, k); if inst_func(x) == f { if ah_add(excl, inst_parent(x) as u64) { nexcl += 1; } } }
    }
    if ah_has(excl, from_bb as u64) && !intra_will_reach_in_block(q.from, block_terminator(from_bb), q.es, origin, used_es) {
        return rq_remember_result(i, r, false, true, temporary);
    }
    let lv = atr_get_aa(AAK_IS_DEAD, aas[i].pos, i, DEP_OPTIONAL);
    if lv >= 0 && dead_is_assumed_dead_bb(lv, to_bb) {
        av_insert(aas[i].h2, to_bb as i64);
        return rq_remember_result(i, r, false, used_es, temporary);
    }
    let have_dt = atr_dt(f);
    let visited = ah_new_map();
    let work = av_new();
    let local_dead = av_new();
    av_push(work, from_bb as i64);
    while av_len(work) > 0 {
        let bb = av_pop(work) as i32;
        if !ah_add(visited, bb as u64) { continue; }
        let ns = block_nsucc(bb);
        for k in ns {
            let s = block_succ(bb, k);
            if lv >= 0 && dead_is_edge_dead(lv, bb, s) { av_insert(local_dead, rq_key(bb, s) as i64); continue; }
            if s == to_bb { return rq_remember_result(i, r, true, used_es, temporary); }
            if have_dt && nexcl == 0 { dt_get(f, DT_DOM); if dt_dominates_block(DT_DOM, bb, to_bb) { return rq_remember_result(i, r, true, used_es, temporary); } }
            if ah_has(excl, s as u64) { used_es = true; continue; }
            av_push(work, s as i64);
        }
    }
    for k in av_len(local_dead) { av_insert(aas[i].h1, av_get(local_dead, k)); }
    return rq_remember_result(i, r, false, used_es, temporary);
}

// ---------------------------------------------------------------------------------------------
// AAInterFnReachabilityFunction

// AAInterFnReachability::canReach
recursive fn inter_can_reach(i: i32, f: i32) -> bool {
    let scope = irp_anchor_scope(aas[i].pos);
    if scope < 0 || func_is_decl(scope) { return true; }
    return inter_instruction_can_reach(i, block_first(func_entry(scope)), f, -1);
}
// instructionCanReach
recursive fn inter_instruction_can_reach(i: i32, from: i32, to: i32, es: i32) -> bool {
    let answered, res, s = rq_check_query_cache(i, from, to, es);
    if answered { return res; }
    return inter_is_reachable_impl(i, s, true);
}
recursive fn inter_is_reachable_impl(i: i32, r: i32, temporary: bool) -> bool {
    let q = rqs[r];
    let entry = block_first(func_entry(inst_func(q.from)));
    if entry != q.from && !inter_instruction_can_reach(i, entry, q.to, -1) { return rq_remember_result(i, r, false, false, temporary); }
    let intra = atr_get_aa(AAK_INTRA_REACH, irp_function(inst_func(q.from)), i, DEP_OPTIONAL);
    var uai = false;
    let ok = atr_check_call_like(i, uai, true, false) { cb => inter_visit_call(i, cb, q, entry, intra) };
    if !ok { return rq_remember_result(i, r, true, true, temporary); }
    return rq_remember_result(i, r, false, true, temporary);
}
recursive fn inter_visit_call(i: i32, cb: i32, q: RQ, entry: i32, intra: i32) -> bool {
    if inter_check_reachable_call_base(i, cb, q.from, q.to, entry, q.es) { return true; }
    if intra >= 0 && !intra_is_assumed_reachable(intra, q.from, cb, q.es) { return true; }
    return false;
}
// CheckReachableCallBase: true if the call cannot reach `to`
recursive fn inter_check_reachable_call_base(i: i32, cb: i32, from: i32, to: i32, entry: i32, es: i32) -> bool {
    let e = atr_get_aa(AAK_CALL_EDGES, irp_cs_function(cb), i, DEP_OPTIONAL);
    if e < 0 || !aa_is_valid(e) { return false; }
    if aas[e].b0 { return false; }
    let callees = av_dup(aas[e].h0);
    for k in av_len(callees) {
        let fnv = av_geti(callees, k);
        if fnv == to { return false; }
        if func_is_decl(fnv) {
            if func_has_fn_attr(fnv, AK_NoCallback) { continue; }
            return false;
        }
        if fnv == irp_anchor_scope(aas[i].pos) {
            if entry == from { continue; }
            return false;
        }
        let ir2 = atr_get_aa(AAK_INTER_REACH, irp_function(fnv), i, DEP_OPTIONAL);
        let first = block_first(func_entry(fnv));
        if ir2 < 0 || inter_instruction_can_reach(ir2, first, to, es) { return false; }
    }
    return true;
}
