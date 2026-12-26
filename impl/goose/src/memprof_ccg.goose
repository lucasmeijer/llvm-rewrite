// memprof-context-disambiguation, part 1: the CallsiteContextGraph data (nodes, edges, context id sets) and the
// graph build of llvm/lib/Transforms/IPO/MemProfContextDisambiguation.cpp for IR modules
// (ModuleCallsiteContextGraph's constructor, addAllocNode, addStackNodesForMIB, addOrUpdateCallerEdge,
// removeEdgeFromGraph, removeNoneTypeCallee/CallerEdges, computeAllocType, intersectAllocTypes, the ContextNode
// queries), with llvm/include/llvm/ADT/SetOperations.h over DenseSet<uint32_t> (llvm_densemap.goose, bucket exact:
// the pass breaks ties with *ContextIds.begin() and numbers duplicated ids in set order).
// Data: nodes are rows of cg_nodes (NodeId = row + 1), edges rows of cg_edges (a removed edge keeps its row with
// callee = caller = -1, LLVM's cleared shared_ptr). Variable-length lists (edge lists, clones, matching calls,
// stack id vectors) are runs of the cgl pool, moved to the end when they grow. A CallInfo is an i64 key
// ((call + 1) << 32 | clone number; 0 = the null CallInfo).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import scev;
import llvm_densemap;
import inline_function;

// ---------------------------------------------------------------------------------------------
// Lists (std::vector / SmallVector): runs in one pool

struct CgList { off: i64, len: i64, cap: i64 }
var cgl_h: CgList[>..];
var cgl_p: i64[>..];

fn cgl_new() -> i32 { cgl_h.push(CgList { off: 0, len: 0, cap: 0 }); return (cgl_h.len - 1) as i32; }
fn cgl_n(l: i32) -> i64 { cgl_h[l].len }
fn cgl_at(l: i32, k: i64) -> i64 { cgl_p[cgl_h[l].off + k] }
fn cgl_set(l: i32, k: i64, v: i64) { cgl_p[cgl_h[l].off + k] = v; }
fn cgl_reserve(l: i32, n: i64) {
    let h = cgl_h[l];
    if n <= h.cap { return; }
    var nc = if h.cap < 4 { 4 } else { h.cap * 2 };
    while nc < n { nc *= 2; }
    let off = cgl_p.len;
    for k in h.len { cgl_p.push(cgl_p[h.off + k]); }
    for k in nc - h.len { cgl_p.push(0); }
    cgl_h[l].off = off;
    cgl_h[l].cap = nc;
}
fn cgl_push(l: i32, v: i64) {
    cgl_reserve(l, cgl_h[l].len + 1);
    cgl_p[cgl_h[l].off + cgl_h[l].len] = v;
    cgl_h[l].len += 1;
}
fn cgl_clear(l: i32) { cgl_h[l].len = 0; }
fn cgl_erase_at(l: i32, k: i64) {
    let off = cgl_h[l].off;
    let n = cgl_h[l].len;
    var j = k;
    while j + 1 < n { cgl_p[off + j] = cgl_p[off + j + 1]; j++; }
    cgl_h[l].len = n - 1;
}
fn cgl_insert_at(l: i32, k: i64, v: i64) {
    cgl_reserve(l, cgl_h[l].len + 1);
    let off = cgl_h[l].off;
    var j = cgl_h[l].len;
    while j > k { cgl_p[off + j] = cgl_p[off + j - 1]; j--; }
    cgl_p[off + k] = v;
    cgl_h[l].len += 1;
}
fn cgl_find(l: i32, v: i64) -> i64 {
    for k in cgl_n(l) { if cgl_at(l, k) == v { return k; } }
    return -1;
}
fn cgl_erase_val(l: i32, v: i64) {
    let k = cgl_find(l, v);
    if k < 0 { fatal("internal: memprof-context-disambiguation: erasing an element that is not in the list"); }
    cgl_erase_at(l, k);
}
fn cgl_copy(l: i32) -> i32 {
    let r = cgl_new();
    cgl_reserve(r, cgl_n(l));
    for k in cgl_n(l) { cgl_push(r, cgl_at(l, k)); }
    return r;
}
fn cgl_assign(dst: i32, src: i32) {
    cgl_clear(dst);
    for k in cgl_n(src) { cgl_push(dst, cgl_at(src, k)); }
}
// lexicographic comparison of two lists of u64 (std::vector<uint64_t>::operator<)
fn cgl_cmp_u64(a: i32, b: i32) -> i64 {
    let na = cgl_n(a);
    let nb = cgl_n(b);
    var k: i64 = 0;
    while k < na && k < nb {
        let x = cgl_at(a, k) as! u64;
        let y = cgl_at(b, k) as! u64;
        if x < y { return -1; }
        if x > y { return 1; }
        k++;
    }
    if na < nb { return -1; }
    if na > nb { return 1; }
    return 0;
}

// The scratch stack for copies of edge lists made by recursive steps (each truncates back to its base)
var cg_stk: i64[>..];
fn cg_stk_push_list(l: i32) -> i64 {
    let base = cg_stk.len;
    for k in cgl_n(l) { cg_stk.push(cgl_at(l, k)); }
    return base;
}
fn cg_stk_release(base: i64) { cg_stk.resize(base); }

// ---------------------------------------------------------------------------------------------
// DenseSet<uint32_t> and SetOperations.h

fn ccs_new() -> i32 { ldm_new() }
fn ccs_n(s: i32) -> i64 { ldm_n[s] }
fn ccs_has(s: i32, k: u32) -> bool { ldm_contains(s, k) }
fn ccs_insert(s: i32, k: u32) -> bool { let ins, at = ldm_insert(s, k, 0); return ins; }
fn ccs_erase(s: i32, k: u32) -> bool { ldm_erase(s, k) }
// DenseMap::reserve(NumEntries)
fn ccs_reserve(s: i32, n: i64) {
    if n == 0 { return; }
    let nb = ldm_next_pow2((n * 4 / 3 + 1) as u64) as i64;
    if nb > ldm_nb[s] { ldm_grow(s, nb); }
}
fn ccs_insert_range(dst: i32, src: i32) {
    if dst == src { return; }
    var at = ldm_first(src);
    while at >= 0 { ccs_insert(dst, ldm_key_at(at)); at = ldm_next(src, at); }
}
// the first key in iteration order (*begin()); LLVM reads past the end of an empty set
fn ccs_first(s: i32) -> u32 {
    let at = ldm_first(s);
    if at < 0 { fatal("memprof-context-disambiguation: *begin() of an empty context id set (LLVM reads an invalid bucket)"); }
    return ldm_key_at(at);
}
// DenseSet::remove_if(Pred) with Pred = (other contains k) != keep_if_in
fn ccs_remove_if(s: i32, other: i32, keep_if_in: bool) {
    let off = ldm_off[s];
    var removed = false;
    for i in ldm_nb[s] {
        if !ldp_used[off + i] { continue; }
        if ldm_contains(other, ldp_key[off + i]) != keep_if_in {
            ldp_used[off + i] = false;
            ldm_n[s] -= 1;
            removed = true;
        }
    }
    if removed { ldm_grow(s, ldm_nb[s]); }
}
// set_intersect(S1, S2)
fn ccs_intersect(s1: i32, s2: i32) { ccs_remove_if(s1, s2, true); }
// set_intersection(S1, S2): iterate the smaller one
fn ccs_intersection(s1: i32, s2: i32) -> i32 {
    var a = s1;
    var b = s2;
    if !(ccs_n(s1) < ccs_n(s2)) { a = s2; b = s1; }
    let r = ccs_new();
    var at = ldm_first(a);
    while at >= 0 { let k = ldm_key_at(at); if ccs_has(b, k) { ccs_insert(r, k); } at = ldm_next(a, at); }
    return r;
}
// set_difference(S1, S2)
fn ccs_difference(s1: i32, s2: i32) -> i32 {
    let r = ccs_new();
    var at = ldm_first(s1);
    while at >= 0 { let k = ldm_key_at(at); if !ccs_has(s2, k) { ccs_insert(r, k); } at = ldm_next(s1, at); }
    return r;
}
// set_subtract(S1, S2)
fn ccs_subtract(s1: i32, s2: i32) {
    if ccs_n(s1) < ccs_n(s2) { ccs_remove_if(s1, s2, false); return; }
    var keys: u32[>..<] = [];
    ldm_keys(s2, keys);
    for k in keys { ccs_erase(s1, k); }
}
// set_subtract(S1, S2, Removed, Remaining)
fn ccs_subtract_split(s1: i32, s2: i32, removed: i32, remaining: i32) {
    var at = ldm_first(s2);
    while at >= 0 {
        let k = ldm_key_at(at);
        if ccs_erase(s1, k) { ccs_insert(removed, k); } else { ccs_insert(remaining, k); }
        at = ldm_next(s2, at);
    }
}

// ---------------------------------------------------------------------------------------------
// The graph

let CG_NONE: u8 = 0;
let CG_NOTCOLD: u8 = 1;
let CG_COLD: u8 = 2;
let CG_HOT: u8 = 4;
let CG_BOTH: u8 = 3;

struct CgNode { is_alloc: bool, recur: bool, at: u8, call: i64, orig: u64, callee: i32, caller: i32, clones: i32,
                matching: i32, clone_of: i32, func: i32, vis: i64, stk: i64 }
struct CgEdge { callee: i32, caller: i32, at: u8, be: bool, ids: i32, vis: i64 }
var cg_nodes: CgNode[>..];
var cg_edges: CgEdge[>..];
var cg_epoch: i64 = 0;
fn cg_new_epoch() -> i64 { cg_epoch++; return cg_epoch; }

fn ck(call: i32, cno: i64) -> i64 { (((call as i64) + 1) << 32) | (cno & 0xFFFFFFFF) }
fn ck_call(k: i64) -> i32 { ((k >> 32) - 1) as i32 }
fn ck_cno(k: i64) -> i64 { k & 0xFFFFFFFF }
fn ck_has(k: i64) -> bool { ck_call(k) >= 0 }

// The options
fn cg_allow_recursive_callsites() -> bool { flag_bool("memprof-allow-recursive-callsites", true) }
fn cg_clone_recursive_contexts() -> bool { flag_bool("memprof-clone-recursive-contexts", true) }
fn cg_allow_recursive_contexts() -> bool { flag_bool("memprof-allow-recursive-contexts", true) }
fn cg_top_n() -> i64 { flag_int("memprof-top-n-important", 10) }

// createNewNode
fn cg_new_node(is_alloc: bool, f: i32, call: i64) -> i32 {
    cg_nodes.push(CgNode { is_alloc: is_alloc, recur: false, at: 0, call: call, orig: 0, callee: cgl_new(), caller: cgl_new(),
                           clones: cgl_new(), matching: cgl_new(), clone_of: -1, func: f, vis: 0, stk: 0 });
    return (cg_nodes.len - 1) as i32;
}
fn cg_new_edge(callee: i32, caller: i32, at: u8, ids: i32) -> i32 {
    cg_edges.push(CgEdge { callee: callee, caller: caller, at: at, be: false, ids: ids, vis: 0 });
    return (cg_edges.len - 1) as i32;
}
fn cg_has_call(n: i32) -> bool { ck_has(cg_nodes[n].call) }
fn cg_edge_removed(e: i32) -> bool { cg_edges[e].callee < 0 && cg_edges[e].caller < 0 }
fn cg_orig_node(n: i32) -> i32 { if cg_nodes[n].clone_of < 0 { n } else { cg_nodes[n].clone_of } }
// addClone
fn cg_add_clone(n: i32, clone: i32) {
    let of = cg_nodes[n].clone_of;
    if of >= 0 { cgl_push(cg_nodes[of].clones, clone as i64); cg_nodes[clone].clone_of = of; }
    else { cgl_push(cg_nodes[n].clones, clone as i64); cg_nodes[clone].clone_of = n; }
}
fn cg_ne(l: i32, k: i64) -> i32 { cgl_at(l, k) as i32 }
fn cg_find_edge_from_callee(n: i32, callee: i32) -> i32 {
    let l = cg_nodes[n].callee;
    for k in cgl_n(l) { let e = cg_ne(l, k); if cg_edges[e].callee == callee { return e; } }
    return -1;
}
fn cg_find_edge_from_caller(n: i32, caller: i32) -> i32 {
    let l = cg_nodes[n].caller;
    for k in cgl_n(l) { let e = cg_ne(l, k); if cg_edges[e].caller == caller { return e; } }
    return -1;
}
// useCallerEdgesForContextInfo
fn cg_use_caller_edges(n: i32) -> bool { cg_nodes[n].is_alloc || cg_clone_recursive_contexts() }
// ContextNode::getContextIds
fn cg_node_ids(n: i32) -> i32 {
    let ce = cg_nodes[n].callee;
    let cr = cg_nodes[n].caller;
    let src = if cgl_n(ce) == 0 { cr } else { ce };
    var count: i64 = 0;
    for k in cgl_n(src) { count += ccs_n(cg_edges[cg_ne(src, k)].ids); }
    let ids = ccs_new();
    ccs_reserve(ids, count & 0xFFFFFFFF);
    for k in cgl_n(ce) { ccs_insert_range(ids, cg_edges[cg_ne(ce, k)].ids); }
    if cg_use_caller_edges(n) { for k in cgl_n(cr) { ccs_insert_range(ids, cg_edges[cg_ne(cr, k)].ids); } }
    return ids;
}
// ContextNode::computeAllocType
fn cg_node_compute_at(n: i32) -> u8 {
    var at: u8 = 0;
    let ce = cg_nodes[n].callee;
    for k in cgl_n(ce) { at |= cg_edges[cg_ne(ce, k)].at; if at == CG_BOTH { return at; } }
    if cg_use_caller_edges(n) {
        let cr = cg_nodes[n].caller;
        for k in cgl_n(cr) { at |= cg_edges[cg_ne(cr, k)].at; if at == CG_BOTH { return at; } }
    }
    return at;
}
// ContextNode::emptyContextIds
fn cg_node_empty_ids(n: i32) -> bool {
    let ce = cg_nodes[n].callee;
    for k in cgl_n(ce) { if ccs_n(cg_edges[cg_ne(ce, k)].ids) != 0 { return false; } }
    if cg_use_caller_edges(n) {
        let cr = cg_nodes[n].caller;
        for k in cgl_n(cr) { if ccs_n(cg_edges[cg_ne(cr, k)].ids) != 0 { return false; } }
    }
    return true;
}
fn cg_node_removed(n: i32) -> bool { cg_nodes[n].at == CG_NONE }

// ContextIdToAllocationType and ContextIdToContextSizeInfos (by id; a size info list holds (full stack id, size)
// pairs, -1 = no entry)
var cg_ctx_at: u8[>..];
var cg_ctx_csi: i32[>..];
var cg_num_csi: i64 = 0;
fn cg_set_ctx_at(id: u32, at: u8) {
    while cg_ctx_at.len <= (id as i64) { cg_ctx_at.push(0); cg_ctx_csi.push(-1); }
    cg_ctx_at[id as i64] = at;
}
// CallsiteContextGraph::computeAllocType(ContextIds)
fn cg_compute_at(ids: i32) -> u8 {
    var at: u8 = 0;
    var p = ldm_first(ids);
    while p >= 0 { at |= cg_ctx_at[ldm_key_at(p) as i64]; if at == CG_BOTH { return at; } p = ldm_next(ids, p); }
    return at;
}
// intersectAllocTypes
fn cg_intersect_at(a: i32, b: i32) -> u8 {
    var s1 = a;
    var s2 = b;
    if !(ccs_n(a) < ccs_n(b)) { s1 = b; s2 = a; }
    var at: u8 = 0;
    var p = ldm_first(s1);
    while p >= 0 {
        let k = ldm_key_at(p);
        if ccs_has(s2, k) { at |= cg_ctx_at[k as i64]; if at == CG_BOTH { return at; } }
        p = ldm_next(s1, p);
    }
    return at;
}
// allocTypeToUse
fn cg_at_to_use(t: u8) -> u8 { if t == CG_BOTH { CG_NOTCOLD } else { t } }
fn cg_single_at(t: u8) -> bool { t == 1 || t == 2 || t == 4 }

// addOrUpdateCallerEdge
fn cg_add_or_update_caller_edge(n: i32, caller: i32, at: u8, id: u32) {
    let cr = cg_nodes[n].caller;
    for k in cgl_n(cr) {
        let e = cg_ne(cr, k);
        if cg_edges[e].caller == caller { cg_edges[e].at |= at; ccs_insert(cg_edges[e].ids, id); return; }
    }
    let e = cg_new_edge(n, caller, at, lds_new1(id));
    cgl_push(cg_nodes[n].caller, e as i64);
    cgl_push(cg_nodes[caller].callee, e as i64);
}
fn cg_edge_clear(e: i32) {
    ldm_clear(cg_edges[e].ids);
    cg_edges[e].at = CG_NONE;
    cg_edges[e].caller = -1;
    cg_edges[e].callee = -1;
}
// removeEdgeFromGraph (the iterator variants erase the same element)
fn cg_remove_edge(e: i32) {
    let callee = cg_edges[e].callee;
    let caller = cg_edges[e].caller;
    cg_edge_clear(e);
    cgl_erase_val(cg_nodes[callee].caller, e as i64);
    cgl_erase_val(cg_nodes[caller].callee, e as i64);
}
// removeNoneTypeCalleeEdges
fn cg_remove_none_type_callee_edges(n: i32) {
    var i: i64 = 0;
    while i < cgl_n(cg_nodes[n].callee) {
        let e = cg_ne(cg_nodes[n].callee, i);
        if cg_edges[e].at == CG_NONE { cg_remove_edge(e); } else { i++; }
    }
}
// removeNoneTypeCallerEdges (the edge is not cleared)
fn cg_remove_none_type_caller_edges(n: i32) {
    var i: i64 = 0;
    while i < cgl_n(cg_nodes[n].caller) {
        let e = cg_ne(cg_nodes[n].caller, i);
        if cg_edges[e].at == CG_NONE {
            cgl_erase_val(cg_nodes[cg_edges[e].caller].callee, e as i64);
            cgl_erase_at(cg_nodes[n].caller, i);
        } else { i++; }
    }
}

// ---------------------------------------------------------------------------------------------
// Maps

// MapVector<CallInfo, ContextNode *>: keys / nodes lists plus an index in cg_mv_idx keyed by (map id, call)
struct CgMv { id: i64, keys: i32, nodes: i32 }
var cg_mv_idx = hm_new();
var cg_mv_next: i64 = 0;
fn cg_mv_new() -> CgMv { cg_mv_next++; return CgMv { id: cg_mv_next, keys: cgl_new(), nodes: cgl_new() }; }
fn cg_mv_key(m: CgMv, c: i64) -> u64 {
    if ck_cno(c) >= (1 << 26) || ck_call(c) >= (1 << 28) || m.id >= 1024 { fatal("memprof-context-disambiguation: too many clones or maps"); }
    return ((((ck_call(c) as i64) + 1) << 36) | (ck_cno(c) << 10) | m.id) as u64;
}
fn cg_mv_get(m: CgMv, c: i64) -> i32 {
    let i = hm_get(cg_mv_idx, cg_mv_key(m, c), -1);
    if i < 0 { return -1; }
    return cgl_at(m.nodes, i) as i32;
}
fn cg_mv_has(m: CgMv, c: i64) -> bool { hm_has(cg_mv_idx, cg_mv_key(m, c)) }
fn cg_mv_set(m: CgMv, c: i64, n: i32) {
    let i = hm_get(cg_mv_idx, cg_mv_key(m, c), -1);
    if i >= 0 { cgl_set(m.nodes, i, n as i64); return; }
    hm_put(cg_mv_idx, cg_mv_key(m, c), cgl_n(m.keys));
    cgl_push(m.keys, c);
    cgl_push(m.nodes, n as i64);
}

var cg_amap = CgMv { id: 0, keys: -1, nodes: -1 };   // AllocationCallToContextNodeMap
var cg_nmap = CgMv { id: 0, keys: -1, nodes: -1 };   // NonAllocationCallToContextNodeMap
var cg_stack_node = hm_new();                        // StackEntryIdToContextNodeMap
fn cg_sid_key(id: u64) -> u64 {
    if id == HM_EMPTY || id == HM_TOMB { fatal("memprof-context-disambiguation: a stack id of 2^64-1 or 2^64-2 is not supported"); }
    return id;
}
fn cg_node_for_stack_id(id: u64) -> i32 { hm_get(cg_stack_node, cg_sid_key(id), -1) as i32 }
fn cg_node_for_inst(c: i64) -> i32 {
    let n = cg_mv_get(cg_amap, c);
    if n >= 0 { return n; }
    return cg_mv_get(cg_nmap, c);
}

// FuncToCallsWithMetadata: MapVector<Function *, std::vector<CallInfo>>
var cg_funcs: i32[>..];
var cg_fcalls: i32[>..];
var cg_fidx = hm_new();
fn cg_func_calls(f: i32) -> i32 {
    let i = hm_get(cg_fidx, f as u64, -1);
    if i >= 0 { return cg_fcalls[i]; }
    hm_put(cg_fidx, f as u64, cg_funcs.len);
    cg_funcs.push(f);
    let l = cgl_new();
    cg_fcalls.push(l);
    return l;
}

// ImportantContextIdInfo: DenseMap<uint32_t, ImportantContextInfo> (cg_imp: id -> row); StackIdsToNode is a sorted
// list of (stack id list, node)
struct CgImp { stack_ids: i32, maxlen: i64, keys: i32, nodes: i32 }
var cg_imp: i32 = -1;
var cg_imp_rows: CgImp[>..];
fn cg_imp_entry(id: u32) -> i64 {
    let ins, at = ldm_insert(cg_imp, id, cg_imp_rows.len);
    if ins { cg_imp_rows.push(CgImp { stack_ids: cgl_new(), maxlen: 0, keys: cgl_new(), nodes: cgl_new() }); }
    return ldm_val_at(at);
}

var cg_last_ctx: u32 = 0;
var cg_topn: i32 = -1;   // TotalSizeToContextIdTopNCold: (size, id) pairs sorted by size

// MDNode CallStack: the ids of a !callsite / MIB stack node, appended to list l
fn cg_call_stack(m: i32, l: i32) {
    if m < 0 { return; }
    for k in mds[m].nops as i64 { cgl_push(l, md_cint_u64(md_op(m, k)) as! i64); }
}
