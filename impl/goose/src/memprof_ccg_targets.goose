// memprof-context-disambiguation, part 5: callsites whose callees differ from the profiled ones
// (llvm/lib/Transforms/IPO/MemProfContextDisambiguation.cpp: handleCallsitesWithMultipleTargets,
// partitionCallsByCallee, calleesMatch, and ModuleCallsiteContextGraph's getCalleeFunc, calleeMatchesFunc,
// sameCallee, findProfiledCalleeThroughTailCalls).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import scev;
import memloc;
import autoupgrade;
import ipo_globals;
import llvm_densemap;
import memprof_ccg;
import memprof_ccg_clone;

// CallBase::isIndirectCall
fn cg_is_indirect_call(c: i32) -> bool {
    let v = cb_callee(c);
    if is_constant(v) { return false; }
    return vals[v].kind != VK_INLINEASM;
}
// getCalleeFunc
fn cg_get_callee_func(c: i32) -> i32 {
    if cg_is_indirect_call(c) { return -1; }
    let v = strip_pointer_casts(cb_callee(c));
    if vals[v].kind == VK_ALIAS { let a = op(v, 0); return if vals[a].kind == VK_FUNC { a } else { -1 }; }
    return if vals[v].kind == VK_FUNC { v } else { -1 };
}
// sameCallee
fn cg_same_callee(c1: i32, c2: i32) -> bool {
    if cg_is_indirect_call(c1) { return false; }
    let v1 = strip_pointer_casts(cb_callee(c1));
    let f1 = if vals[v1].kind == VK_FUNC { v1 } else { -1 };
    if cg_is_indirect_call(c2) { return false; }
    let v2 = strip_pointer_casts(cb_callee(c2));
    let f2 = if vals[v2].kind == VK_FUNC { v2 } else { -1 };
    return f1 == f2;
}

// FoundCalleeChain: (call, function) pairs
var cg_chain_call: i32[>..];
var cg_chain_func: i32[>..];
var cg_chain_multiple: bool = false;
// findProfiledCalleeThroughTailCalls
recursive fn cg_find_through_tail_calls(profiled: i32, cur: i32, depth: i64) -> bool {
    if depth > flag_int("memprof-tail-call-search-depth", 5) { return false; }
    var cf = cur;
    if vals[cf].kind != VK_FUNC {
        if vals[cur].kind != VK_ALIAS || vals[op(cur, 0)].kind != VK_FUNC {
            fatal("memprof-context-disambiguation: a profiled call through a callee that is neither a function nor an alias of one (LLVM dereferences null)");
        }
        cf = op(cur, 0);
    }
    var found_single = false;
    var bb = func_entry(cf);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let ii = i;
            i = inst_next(i);
            if !is_callbase(ii) || !cb_is_tail_call(ii) { continue; }
            var cv = cb_callee(ii);
            var cfn = called_function(ii);
            if cfn < 0 {
                cv = strip_pointer_casts(cv);
                cfn = if vals[cv].kind == VK_FUNC { cv } else { -1 };
            }
            if vals[cv].kind == VK_ALIAS {
                let o = ig_aliasee_object(cv);
                cfn = if o >= 0 && vals[o].kind == VK_FUNC { o } else { -1 };
            }
            if cfn < 0 { continue; }
            if cfn == profiled {
                if found_single { cg_chain_multiple = true; return false; }
                found_single = true;
                cg_chain_call.push(ii); cg_chain_func.push(cf);
            } else if cg_find_through_tail_calls(profiled, cfn, depth + 1) {
                if found_single { cg_chain_multiple = true; return false; }
                found_single = true;
                cg_chain_call.push(ii); cg_chain_func.push(cf);
            } else if cg_chain_multiple { return false; }
        }
        bb = block_next(bb);
    }
    return found_single;
}
// calleeMatchesFunc
fn cg_callee_matches_func(c: i32, f: i32) -> bool {
    cg_chain_call.resize(0); cg_chain_func.resize(0);
    if cg_is_indirect_call(c) { return false; }
    let v = strip_pointer_casts(cb_callee(c));
    let vf = if vals[v].kind == VK_FUNC { v } else { -1 };
    if vf == f { return true; }
    if vals[v].kind == VK_ALIAS && op(v, 0) == f { return true; }
    cg_chain_multiple = false;
    return cg_find_through_tail_calls(f, v, 1);
}

var cg_tmap = CgMv { id: 0, keys: -1, nodes: -1 };   // TailCallToContextNodeMap

// calleesMatch's AddEdge(Caller, Callee); idx is the position of Edge in its caller's callee edges
fn cg_cm_add_edge(e: i32, caller: i32, callee: i32, idx: i64) -> i64 {
    let cur = cg_find_edge_from_caller(callee, caller);
    if cur >= 0 {
        ccs_insert_range(cg_edges[cur].ids, cg_edges[e].ids);
        cg_edges[cur].at |= cg_edges[e].at;
        return idx;
    }
    let ne = cg_new_edge(callee, caller, cg_edges[e].at, ldm_copy(cg_edges[e].ids));
    cgl_push(cg_nodes[callee].caller, ne as i64);
    if caller == cg_edges[e].caller {
        cgl_insert_at(cg_nodes[caller].callee, idx, ne as i64);
        return idx + 1;
    }
    cgl_push(cg_nodes[caller].callee, ne as i64);
    return idx;
}
// calleesMatch(Call, EI, TailCallToContextNodeMap): (matched, the updated iterator position)
fn cg_callees_match(c: i32, node: i32, idx0: i64) -> bool, i64 {
    var idx = idx0;
    let e = cg_ne(cg_nodes[node].callee, idx);
    let profiled = cg_nodes[cg_edges[e].callee].func;
    if !cg_callee_matches_func(c, profiled) { return false, idx; }
    if cg_chain_call.len == 0 { return true, idx; }
    var chc: i32[>..<] = [];
    var chf: i32[>..<] = [];
    for k in cg_chain_call.len { chc.push(cg_chain_call[k]); chf.push(cg_chain_func[k]); }
    var cur_callee = cg_edges[e].callee;
    for k in chc.len {
        let nc = ck(chc[k], 0);
        var nn = cg_mv_get(cg_tmap, nc);
        if nn >= 0 {
            cg_nodes[nn].at |= cg_edges[e].at;
        } else {
            cgl_push(cg_func_calls(chf[k]), nc);
            nn = cg_new_node(false, chf[k], nc);
            cg_mv_set(cg_tmap, nc, nn);
            cg_nodes[nn].at = cg_edges[e].at;
        }
        idx = cg_cm_add_edge(e, nn, cur_callee, idx);
        cur_callee = nn;
    }
    idx = cg_cm_add_edge(e, cg_edges[e].caller, cur_callee, idx);
    // removeEdgeFromGraph(Edge, &EI, CalleeIter = true), then --EI
    cg_remove_edge(e);
    return true, idx - 1;
}

// partitionCallsByCallee(Node, AllCalls, NewCallToNode)
var cg_new_call_to_node: i64[>..];   // (call, node) pairs
fn cg_partition_calls_by_callee(node: i32, all_calls: const i64[:]) -> bool {
    // CalleeFuncToCallInfo: per callee function, its calls (a list) and node
    var inf_func: i32[>..<] = [];
    var inf_calls: i32[>..<] = [];
    var inf_node: i32[>..<] = [];
    for c in all_calls {
        let f = cg_get_callee_func(ck_call(c));
        if f < 0 { continue; }
        var gi: i64 = -1;
        for k in inf_func.len { if inf_func[k] == f { gi = k; } }
        if gi < 0 { gi = inf_func.len; inf_func.push(f); inf_calls.push(cgl_new()); inf_node.push(-1); }
        cgl_push(inf_calls[gi], c);
    }
    // CalleeNodeToCallInfo: callee node -> info index
    var cn_node: i32[>..<] = [];
    var cn_info: i64[>..<] = [];
    let ce = cg_nodes[node].callee;
    for k in cgl_n(ce) {
        let callee = cg_edges[cg_ne(ce, k)].callee;
        if !cg_has_call(callee) { continue; }
        let pf = cg_nodes[callee].func;
        for q in inf_func.len {
            if inf_func[q] != pf { continue; }
            var found = false;
            for z in cn_node.len { if cn_node[z] == callee { cn_info[z] = q; found = true; } }
            if !found { cn_node.push(callee); cn_info.push(q); }
        }
    }
    if cn_node.len == 0 { return false; }
    var unmatched: i32 = -1;
    var used_orig = false;
    var edges: i32[>..<] = [];
    for k in cgl_n(ce) { edges.push(cg_ne(ce, k)); }
    for e in edges {
        let callee = cg_edges[e].callee;
        if !cg_has_call(callee) { continue; }
        var use_caller: i32 = -1;
        var info: i64 = -1;
        for z in cn_node.len { if cn_node[z] == callee { info = cn_info[z]; } }
        if info < 0 {
            if unmatched < 0 { unmatched = cg_new_node(false, cg_nodes[node].func, 0); }
            use_caller = unmatched;
        } else {
            if inf_node[info] < 0 {
                if !used_orig {
                    inf_node[info] = node;
                    cgl_clear(cg_nodes[node].matching);
                    used_orig = true;
                } else {
                    inf_node[info] = cg_new_node(false, cg_nodes[node].func, 0);
                }
                let inn = inf_node[info];
                let ic = inf_calls[info];
                cg_nodes[inn].call = cgl_at(ic, 0);
                for q in 1..cgl_n(ic) { cgl_push(cg_nodes[inn].matching, cgl_at(ic, q)); }
                cg_new_call_to_node.push(cg_nodes[inn].call);
                cg_new_call_to_node.push(inn as i64);
            }
            use_caller = inf_node[info];
        }
        if use_caller == node { continue; }
        cg_move_callee_edge_to_new_caller(e, use_caller);
    }
    for z in cn_node.len { cg_remove_none_type_caller_edges(inf_node[cn_info[z]]); }
    if unmatched >= 0 { cg_remove_none_type_caller_edges(unmatched); }
    cg_remove_none_type_caller_edges(node);
    return true;
}

// handleCallsitesWithMultipleTargets
fn cg_handle_callsites_with_multiple_targets() {
    cg_tmap = cg_mv_new();
    cg_new_call_to_node.resize(0);
    let nmk = cg_nmap.keys;
    let nmn = cg_nmap.nodes;
    for mi in cgl_n(nmn) {
        let node = cg_ne(nmn, mi);
        var all: i64[>..<] = [];
        all.push(cg_nodes[node].call);
        let ml = cg_nodes[node].matching;
        for k in cgl_n(ml) { all.push(cgl_at(ml, k)); }
        if cg_partition_calls_by_callee(node, all) { continue; }
        var it: i64 = 0;
        while it < all.len {
            let this_call = all[it];
            var matched = true;
            var ei: i64 = 0;
            while ei < cgl_n(cg_nodes[node].callee) {
                let e = cg_ne(cg_nodes[node].callee, ei);
                if !cg_has_call(cg_edges[e].callee) { ei++; continue; }
                let ok, nei = cg_callees_match(ck_call(this_call), node, ei);
                if !ok { matched = false; break; }
                ei = nei + 1;
            }
            if matched {
                if cg_nodes[node].call != this_call {
                    cg_nodes[node].call = this_call;
                    cg_new_call_to_node.push(this_call);
                    cg_new_call_to_node.push(node as i64);
                }
                break;
            }
            it++;
        }
        cgl_clear(cg_nodes[node].matching);
        if it == all.len { cg_nodes[node].call = 0; continue; }
        for j in it + 1..all.len {
            if !cg_same_callee(ck_call(cg_nodes[node].call), ck_call(all[j])) { continue; }
            cgl_push(cg_nodes[node].matching, all[j]);
        }
    }
    // remove_if(!hasCall || Call != key), then NewCallToNode, then the tail call nodes
    let nm = cg_mv_new();
    for k in cgl_n(nmk) {
        let c = cgl_at(nmk, k);
        let n = cg_ne(nmn, k);
        if !cg_has_call(n) || cg_nodes[n].call != c { continue; }
        cg_mv_set(nm, c, n);
    }
    var q: i64 = 0;
    while q < cg_new_call_to_node.len { cg_mv_set(nm, cg_new_call_to_node[q], cg_new_call_to_node[q + 1] as i32); q += 2; }
    for k in cgl_n(cg_tmap.keys) { cg_mv_set(nm, cgl_at(cg_tmap.keys, k), cg_ne(cg_tmap.nodes, k)); }
    cg_nmap = nm;
}
