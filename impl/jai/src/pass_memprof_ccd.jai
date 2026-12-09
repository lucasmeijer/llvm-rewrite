// MemProfContextDisambiguation ("memprof-context-disambiguation"): a port of
// llvm/lib/Transforms/IPO/MemProfContextDisambiguation.cpp, the regular LTO (IR) path: the CallsiteContextGraph
// with ModuleCallsiteContextGraph (graph build from !memprof / !callsite, updateStackNodes with
// assignStackNodesPostOrder and the important-context fixup, handleCallsitesWithMultipleTargets with
// partitionCallsByCallee and the tail call search, markBackedges, identifyClones, mergeClones, assignFunctions with
// CloneFunction-based function clones, updateCall / updateAllocationCall), the -memprof-dump-ccg printer and
// printTotalSizes (-memprof-report-hinted-sizes). MemProfRemoveInfo is in pass_misc_module.jai.
// Not ported (fail loudly): the ThinLTO summary path (-memprof-import-summary: IndexCallsiteContextGraph,
// applyImport, ICP) and the dot export (-memprof-export-to-dot: its node ids are heap addresses). Optimization
// remarks are not emitted (no -pass-remarks support). -memprof-verify-ccg / -memprof-verify-nodes only assert in
// LLVM (nothing in a release build), so they are accepted and do nothing.
//
// Data layout: nodes are rows of `Ccd.nodes` (NodeId = row + 1), edges rows of `Ccd.edges`; a node's edge lists hold
// edge rows (the shared_ptr copies of LLVM; a removed edge keeps its row with callee = caller = -1). Context id sets
// are `Dm32` (ir_similarity.jai), the bucket-exact model of LLVM 23's DenseSet<uint32_t>, because the pass breaks
// ties with `*ContextIds.begin()` and numbers duplicated context ids in set iteration order. StackIdToMatchingCalls
// is iterated, so its DenseMap<uint64_t> bucket order is modelled too (`Ccd_Dm64`).

ccd_cl: struct {
    supports_hot_cold_new := false;     // -supports-hot-cold-new
    export_to_dot := false;             // -memprof-export-to-dot
    do_merge_iteration := true;         // -memprof-merge-iteration
    dump_ccg := false;                  // -memprof-dump-ccg
    import_summary := "";               // -memprof-import-summary
    tail_call_search_depth: u32 = 5;    // -memprof-tail-call-search-depth
    allow_recursive_callsites := true;  // -memprof-allow-recursive-callsites
    clone_recursive_contexts := true;   // -memprof-clone-recursive-contexts
    merge_clones := true;               // -memprof-merge-clones
    allow_recursive_contexts := true;   // -memprof-allow-recursive-contexts
    top_n_important: u32 = 10;          // -memprof-top-n-important
    fixup_important := true;            // -memprof-fixup-important
    dot_options_given := false;         // -memprof-dot-* (only meaningful with the dot export)
    enable_in_pipelines := false;       // -enable-memprof-context-disambiguation (the full LTO pipeline)
};

ccd_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    b :: (name: string, value: string, has_value: bool) -> bool {
        if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" return true;
        if value == "false" || value == "0" || value == "FALSE" || value == "False" return false;
        fatal("invalid boolean value '%' for option -%", value, name);
        return false;
    }
    u :: (name: string, value: string, has_value: bool) -> u32 {
        v, ok := string_to_int(value);
        if !has_value || !ok || v < 0 || v > 0xFFFF_FFFF fatal("invalid integer value '%' for option -%", value, name);
        return cast(u32) v;
    }
    if name == {
        case "supports-hot-cold-new"; ccd_cl.supports_hot_cold_new = b(name, value, has_value);
        case "enable-memprof-context-disambiguation"; ccd_cl.enable_in_pipelines = b(name, value, has_value);
        case "memprof-export-to-dot"; ccd_cl.export_to_dot = b(name, value, has_value);
        case "memprof-merge-iteration"; ccd_cl.do_merge_iteration = b(name, value, has_value);
        case "memprof-dump-ccg"; ccd_cl.dump_ccg = b(name, value, has_value);
        case "memprof-verify-ccg"; b(name, value, has_value);      // assertions only
        case "memprof-verify-nodes"; b(name, value, has_value);    // assertions only
        case "memprof-import-summary"; ccd_cl.import_summary = copy_string(value);
        case "memprof-tail-call-search-depth"; ccd_cl.tail_call_search_depth = u(name, value, has_value);
        case "memprof-allow-recursive-callsites"; ccd_cl.allow_recursive_callsites = b(name, value, has_value);
        case "memprof-clone-recursive-contexts"; ccd_cl.clone_recursive_contexts = b(name, value, has_value);
        case "memprof-merge-clones"; ccd_cl.merge_clones = b(name, value, has_value);
        case "memprof-allow-recursive-contexts"; ccd_cl.allow_recursive_contexts = b(name, value, has_value);
        case "memprof-top-n-important"; ccd_cl.top_n_important = u(name, value, has_value);
        case "memprof-fixup-important"; ccd_cl.fixup_important = b(name, value, has_value);
        case "memprof-dot-file-path-prefix"; #through;
        case "memprof-dot-scope"; #through;
        case "memprof-dot-alloc-id"; #through;
        case "memprof-dot-context-id"; ccd_cl.dot_options_given = true;
        case; return false;
    }
    return true;
}

// ---------------------------------------------------------------- DenseSet<uint32_t> operations (Dm32)

// DenseSet() : no buckets
ccd_set_empty :: () -> Dm32 { m: Dm32; dm32_alloc(*m, 0); return m; }
// DenseMap::reserve
ccd_set_reserve :: (m: *Dm32, n: u32) {
    if n == 0 return;
    nb := cast(u32) dm32_next_pow2(cast(u64) (n * 4 / 3 + 1));
    if nb > dm32_nb(m) dm32_grow(m, nb);
}
ccd_set_insert_range :: (dst: *Dm32, src: *Dm32) {
    for b: 0..src.keys.count - 1 if src.used[b] dm32_insert(dst, src.keys[b]);
}
// DenseMap::remove_if: unset every match, then (if any) grow(NumBuckets), which rehashes into at least 64 buckets
ccd_set_remove_if :: (m: *Dm32, other: *Dm32, keep_if_in_other: bool) {
    removed := false;
    for b: 0..m.keys.count - 1 {
        if !m.used[b] continue;
        in_other := dm32_contains(other, m.keys[b]);
        if in_other != keep_if_in_other { m.used[b] = false; m.n -= 1; removed = true; }
    }
    if removed dm32_grow(m, dm32_nb(m));
}
// set_intersect(S1, S2): S1.remove_if(!S2.count)
ccd_set_intersect :: (s1: *Dm32, s2: *Dm32) { ccd_set_remove_if(s1, s2, true); }
// set_intersection(S1, S2): iterate the smaller one
ccd_set_intersection :: (s1: *Dm32, s2: *Dm32) -> Dm32 {
    a, b := s1, s2;
    if !(s1.n < s2.n) { a = s2; b = s1; }
    r := ccd_set_empty();
    for k: 0..a.keys.count - 1 if a.used[k] && dm32_contains(b, a.keys[k]) dm32_insert(*r, a.keys[k]);
    return r;
}
// set_difference(S1, S2)
ccd_set_difference :: (s1: *Dm32, s2: *Dm32) -> Dm32 {
    r := ccd_set_empty();
    for k: 0..s1.keys.count - 1 if s1.used[k] && !dm32_contains(s2, s1.keys[k]) dm32_insert(*r, s1.keys[k]);
    return r;
}
// set_subtract(S1, S2)
ccd_set_subtract :: (s1: *Dm32, s2: *Dm32) {
    if s1.n < s2.n { ccd_set_remove_if(s1, s2, false); return; }
    keys := dm32_keys(s2);
    for keys dm32_erase(s1, it);
}
// set_subtract(S1, S2, Removed, Remaining)
ccd_set_subtract_split :: (s1: *Dm32, s2: *Dm32, removed: *Dm32, remaining: *Dm32) {
    for k: 0..s2.keys.count - 1 {
        if !s2.used[k] continue;
        e := s2.keys[k];
        if dm32_erase(s1, e) dm32_insert(removed, e);
        else dm32_insert(remaining, e);
    }
}
ccd_set_intersects :: (s1: *Dm32, s2: *Dm32) -> bool {
    a, b := s1, s2;
    if !(s1.n < s2.n) { a = s2; b = s1; }
    for k: 0..a.keys.count - 1 if a.used[k] && dm32_contains(b, a.keys[k]) return true;
    return false;
}

// DenseMap<uint64_t, T> bucket order (hash (unsigned)(Val * 37ULL)), inserts only: key -> value row
Ccd_Dm64 :: struct { keys: [..] u64; vals: [..] s32; used: [..] bool; n: u32; }
ccd_dm64_alloc :: (m: *Ccd_Dm64, nb: u32) {
    empty: Ccd_Dm64;
    m.keys = empty.keys; m.vals = empty.vals; m.used = empty.used;
    m.keys.allocator = temp; m.vals.allocator = temp; m.used.allocator = temp;
    array_resize(*m.keys, nb, initialize = false);
    array_resize(*m.vals, nb, initialize = false);
    array_resize(*m.used, nb);
    for * m.used it.* = false;
    m.n = 0;
}
ccd_dm64_home :: (k: u64, nb: u32) -> u32 { return (cast,trunc(u32) (k * 37)) & (nb - 1); }
ccd_dm64_find :: (m: *Ccd_Dm64, k: u64) -> found: bool, bucket: s64 {
    nb := cast(u32) m.keys.count;
    if nb == 0 return false, -1;
    b := ccd_dm64_home(k, nb);
    while true {
        if !m.used[b] return false, b;
        if m.keys[b] == k return true, b;
        b = (b + 1) & (nb - 1);
    }
    return false, -1;
}
ccd_dm64_get :: (m: *Ccd_Dm64, k: u64) -> s32 {
    f, b := ccd_dm64_find(m, k);
    if !f return -1;
    return m.vals[b];
}
ccd_dm64_insert :: (m: *Ccd_Dm64, k: u64, v: s32) {
    f, b := ccd_dm64_find(m, k);
    if f return;
    nb := cast(u32) m.keys.count;
    if (m.n + 1) * 4 >= nb * 3 {
        new_nb: u32 = 64;
        if nb * 2 > 0 { p := dm32_next_pow2(cast(u64) (nb * 2 - 1)); if p > 64 new_nb = cast(u32) p; }
        old := m.*;
        ccd_dm64_alloc(m, new_nb);
        for ob: 0..old.keys.count - 1 {
            if !old.used[ob] continue;
            t := ccd_dm64_home(old.keys[ob], new_nb);
            while m.used[t] t = (t + 1) & (new_nb - 1);
            m.used[t] = true; m.keys[t] = old.keys[ob]; m.vals[t] = old.vals[ob];
        }
        m.n = old.n;
        f, b = ccd_dm64_find(m, k);
    }
    m.used[b] = true; m.keys[b] = k; m.vals[b] = v; m.n += 1;
}

// ---------------------------------------------------------------- the graph

CCD_NO : s32 : -1;
Ccd_Call :: struct { call: Value_Id = NONE; clone_no: u32; }   // CallInfo
ccd_call_key :: inline (c: Ccd_Call) -> u64 { return ((cast(u64) c.call) << 32) | c.clone_no; }
ccd_call_eq :: inline (a: Ccd_Call, b: Ccd_Call) -> bool { return a.call == b.call && a.clone_no == b.clone_no; }

Ccd_Node :: struct {
    is_alloc: bool;
    recursive: bool;
    alloc_types: u8;
    call: Ccd_Call;
    matching: [..] Ccd_Call;
    orig_id: u64;               // OrigStackOrAllocId
    callee_edges: [..] s32;
    caller_edges: [..] s32;
    clones: [..] s32;
    clone_of: s32 = CCD_NO;
    func: Value_Id = NONE;      // NodeToCallingFunc
}
Ccd_Edge :: struct {
    callee: s32;
    caller: s32;
    alloc_types: u8;
    is_backedge: bool;
    ids: Dm32;
}
// MapVector<CallInfo, ContextNode *>
Ccd_Call_Map :: struct {
    calls: [..] Ccd_Call;
    nodes: [..] s32;
    index: Table(u64, s64);
}
Ccd_Func_Calls :: struct { func: Value_Id; calls: [..] Ccd_Call; }
Ccd_Important :: struct {
    stack_ids: [..] u64;
    max_length: u32;
    keys: [..] [] u64;          // std::map<std::vector<uint64_t>, ContextNode *>: kept sorted
    vals: [..] s32;
}
Ccd_Ctx_Size :: struct { full_stack_id: u64; total_size: u64; }

Ccd :: struct {
    nodes: [..] Ccd_Node;
    edges: [..] Ccd_Edge;
    func_calls: [..] Ccd_Func_Calls;        // FuncToCallsWithMetadata
    func_index: Table(Value_Id, s64);
    alloc_map: Ccd_Call_Map;                // AllocationCallToContextNodeMap
    nonalloc_map: Ccd_Call_Map;             // NonAllocationCallToContextNodeMap
    ctx_alloc_type: [..] u8;                // ContextIdToAllocationType (by id)
    ctx_sizes: [..] [..] Ccd_Ctx_Size;      // ContextIdToContextSizeInfos (by id)
    ctx_has_sizes: [..] bool;
    num_ctx_sizes: s64;
    stack_node: Table(u64, s32);            // StackEntryIdToContextNodeMap
    important: Dm32;                        // ImportantContextIdInfo: id -> row of important_rows
    important_rows: [..] Ccd_Important;
    last_context_id: u32;
}

ccd_nd :: inline (g: *Ccd, n: s32) -> *Ccd_Node { return *g.nodes[n]; }
ccd_ed :: inline (g: *Ccd, e: s32) -> *Ccd_Edge { return *g.edges[e]; }

ccd_map_get :: (m: *Ccd_Call_Map, c: Ccd_Call) -> s32 {
    found, i := table_find(*m.index, ccd_call_key(c));
    if !found return CCD_NO;
    return m.nodes[i];
}
ccd_map_contains :: (m: *Ccd_Call_Map, c: Ccd_Call) -> bool { return table_contains(*m.index, ccd_call_key(c)); }
ccd_map_set :: (m: *Ccd_Call_Map, c: Ccd_Call, n: s32) {
    found, i := table_find(*m.index, ccd_call_key(c));
    if found { m.nodes[i] = n; return; }
    table_set(*m.index, ccd_call_key(c), m.calls.count);
    array_add(*m.calls, c);
    array_add(*m.nodes, n);
}

// createNewNode
ccd_new_node :: (g: *Ccd, is_alloc: bool, f: Value_Id = NONE, c := Ccd_Call.{}) -> s32 {
    n: Ccd_Node;
    n.is_alloc = is_alloc;
    n.call = c;
    if f != NONE n.func = f;
    array_add(*g.nodes, n);
    return cast(s32) (g.nodes.count - 1);
}
ccd_node_id :: inline (n: s32) -> s64 { return cast(s64) n + 1; }
ccd_has_call :: inline (g: *Ccd, n: s32) -> bool { return g.nodes[n].call.call != NONE; }
ccd_orig_node :: (g: *Ccd, n: s32) -> s32 { if g.nodes[n].clone_of == CCD_NO return n; return g.nodes[n].clone_of; }
ccd_add_clone :: (g: *Ccd, n: s32, clone: s32) {
    of := g.nodes[n].clone_of;
    if of != CCD_NO { array_add(*g.nodes[of].clones, clone); g.nodes[clone].clone_of = of; }
    else { array_add(*g.nodes[n].clones, clone); g.nodes[clone].clone_of = n; }
}

ccd_new_edge :: (g: *Ccd, callee: s32, caller: s32, at: u8, ids: Dm32) -> s32 {
    e: Ccd_Edge; e.callee = callee; e.caller = caller; e.alloc_types = at; e.ids = ids;
    array_add(*g.edges, e);
    return cast(s32) (g.edges.count - 1);
}
ccd_edge_removed :: inline (g: *Ccd, e: s32) -> bool { return g.edges[e].callee == CCD_NO && g.edges[e].caller == CCD_NO; }

ccd_list_erase :: (l: *[..] s32, e: s32) {
    for l.* if it == e { array_ordered_remove_by_index(l, it_index); return; }
    fatal("internal: memprof-context-disambiguation: erasing an edge that is not in the list");
}
ccd_list_contains :: (l: [..] s32, e: s32) -> bool { for l if it == e return true; return false; }
ccd_list_copy :: (l: [..] s32) -> [..] s32 {
    r: [..] s32; r.allocator = temp;
    array_copy(*r, l);
    return r;
}
ccd_find_edge_from_callee :: (g: *Ccd, n: s32, callee: s32) -> s32 {
    for g.nodes[n].callee_edges if g.edges[it].callee == callee return it;
    return CCD_NO;
}
ccd_find_edge_from_caller :: (g: *Ccd, n: s32, caller: s32) -> s32 {
    for g.nodes[n].caller_edges if g.edges[it].caller == caller return it;
    return CCD_NO;
}

// ContextNode::getContextIds
ccd_node_context_ids :: (g: *Ccd, n: s32) -> Dm32 {
    nd := *g.nodes[n];
    count: u32 = 0;
    src := ifx nd.callee_edges.count == 0 then nd.caller_edges else nd.callee_edges;
    for src count += g.edges[it].ids.n;
    ids := ccd_set_empty();
    ccd_set_reserve(*ids, count);
    for nd.callee_edges ccd_set_insert_range(*ids, *g.edges[it].ids);
    if ccd_use_caller_edges(g, n) for nd.caller_edges ccd_set_insert_range(*ids, *g.edges[it].ids);
    return ids;
}
// useCallerEdgesForContextInfo
ccd_use_caller_edges :: inline (g: *Ccd, n: s32) -> bool { return g.nodes[n].is_alloc || ccd_cl.clone_recursive_contexts; }
// ContextNode::computeAllocType
ccd_node_compute_alloc_type :: (g: *Ccd, n: s32) -> u8 {
    both := MPI_COLD | MPI_NOT_COLD;
    at: u8 = 0;
    for g.nodes[n].callee_edges { at |= g.edges[it].alloc_types; if at == both return at; }
    if ccd_use_caller_edges(g, n) for g.nodes[n].caller_edges { at |= g.edges[it].alloc_types; if at == both return at; }
    return at;
}
// ContextNode::emptyContextIds
ccd_node_empty_context_ids :: (g: *Ccd, n: s32) -> bool {
    for g.nodes[n].callee_edges if g.edges[it].ids.n != 0 return false;
    if ccd_use_caller_edges(g, n) for g.nodes[n].caller_edges if g.edges[it].ids.n != 0 return false;
    return true;
}
ccd_node_removed :: inline (g: *Ccd, n: s32) -> bool { return g.nodes[n].alloc_types == MPI_NONE; }

// CallsiteContextGraph::computeAllocType(ContextIds)
ccd_compute_alloc_type :: (g: *Ccd, ids: *Dm32) -> u8 {
    both := MPI_COLD | MPI_NOT_COLD;
    at: u8 = 0;
    for k: 0..ids.keys.count - 1 {
        if !ids.used[k] continue;
        at |= g.ctx_alloc_type[ids.keys[k]];
        if at == both return at;
    }
    return at;
}
// intersectAllocTypes
ccd_intersect_alloc_types :: (g: *Ccd, a: *Dm32, b: *Dm32) -> u8 {
    s1, s2 := a, b;
    if !(a.n < b.n) { s1 = b; s2 = a; }
    both := MPI_COLD | MPI_NOT_COLD;
    at: u8 = 0;
    for k: 0..s1.keys.count - 1 {
        if !s1.used[k] || !dm32_contains(s2, s1.keys[k]) continue;
        at |= g.ctx_alloc_type[s1.keys[k]];
        if at == both return at;
    }
    return at;
}
// allocTypeToUse
ccd_alloc_type_to_use :: (t: u8) -> u8 {
    if t == (MPI_NOT_COLD | MPI_COLD) return MPI_NOT_COLD;
    return t;
}
// getAllocTypeString
ccd_alloc_type_string :: (t: u8) -> string {
    if t == 0 return "None";
    s := "";
    if t & MPI_NOT_COLD s = "NotCold";
    if t & MPI_COLD s = tconcat(s, "Cold");
    return s;
}

// ContextNode::addOrUpdateCallerEdge
ccd_add_or_update_caller_edge :: (g: *Ccd, n: s32, caller: s32, at: u8, id: u32) {
    for g.nodes[n].caller_edges {
        e := *g.edges[it];
        if e.caller == caller { e.alloc_types |= at; dm32_insert(*e.ids, id); return; }
    }
    e := ccd_new_edge(g, n, caller, at, dm32_set_of(id));
    array_add(*g.nodes[n].caller_edges, e);
    array_add(*g.nodes[caller].callee_edges, e);
}
// removeEdgeFromGraph (the iterator variants erase the same element)
ccd_remove_edge_from_graph :: (g: *Ccd, e: s32) {
    callee := g.edges[e].callee;
    caller := g.edges[e].caller;
    ccd_edge_clear(g, e);
    ccd_list_erase(*g.nodes[callee].caller_edges, e);
    ccd_list_erase(*g.nodes[caller].callee_edges, e);
}
ccd_edge_clear :: (g: *Ccd, e: s32) {
    ed := *g.edges[e];
    dm32_clear(*ed.ids);
    ed.alloc_types = MPI_NONE;
    ed.caller = CCD_NO;
    ed.callee = CCD_NO;
}
// removeNoneTypeCalleeEdges
ccd_remove_none_type_callee_edges :: (g: *Ccd, n: s32) {
    i := 0;
    while i < g.nodes[n].callee_edges.count {
        e := g.nodes[n].callee_edges[i];
        if g.edges[e].alloc_types == MPI_NONE ccd_remove_edge_from_graph(g, e);
        else i += 1;
    }
}
// removeNoneTypeCallerEdges (the edge is not cleared)
ccd_remove_none_type_caller_edges :: (g: *Ccd, n: s32) {
    i := 0;
    while i < g.nodes[n].caller_edges.count {
        e := g.nodes[n].caller_edges[i];
        if g.edges[e].alloc_types == MPI_NONE {
            ccd_list_erase(*g.nodes[g.edges[e].caller].callee_edges, e);
            array_ordered_remove_by_index(*g.nodes[n].caller_edges, i);
        } else i += 1;
    }
}

ccd_set_ctx_alloc_type :: (g: *Ccd, id: u32, at: u8) {
    while g.ctx_alloc_type.count <= id { array_add(*g.ctx_alloc_type, 0); array_add(*g.ctx_has_sizes, false); empty: [..] Ccd_Ctx_Size; array_add(*g.ctx_sizes, empty); }
    g.ctx_alloc_type[id] = at;
}

ccd_get_node_for_stack_id :: (g: *Ccd, id: u64) -> s32 {
    found, n := table_find(*g.stack_node, id);
    if found return n;
    return CCD_NO;
}
ccd_get_node_for_inst :: (g: *Ccd, c: Ccd_Call) -> s32 {
    n := ccd_map_get(*g.alloc_map, c);
    if n != CCD_NO return n;
    return ccd_map_get(*g.nonalloc_map, c);
}

// CallStack over an MDNode: the zext of every ConstantInt operand
ccd_call_stack :: (m: Md_Id) -> [..] u64 {
    r: [..] u64; r.allocator = temp;
    if m == NONE return r;
    for k: 0..cast(s64) ir.mds[m].nops - 1 array_add(*r, mpi_md_zext(md_op(m, cast(u32) k)));
    return r;
}

ccd_important_entry :: (g: *Ccd, id: u32) -> *Ccd_Important {
    b, inserted := dm32_insert(*g.important, id, cast(u32) g.important_rows.count);
    if inserted { row: Ccd_Important; array_add(*g.important_rows, row); }
    return *g.important_rows[g.important.vals[b]];
}

// addStackNodesForMIB
Ccd_Top_N :: struct { size: u64; id: u32; }   // std::map<uint64_t, uint32_t> entry (kept sorted by size)
ccd_add_stack_nodes_for_mib :: (g: *Ccd, alloc_node: s32, stack: [] u64, callsite_len: s64, at_in: u8, sizes: [] Ccd_Ctx_Size, top_n: *[..] Ccd_Top_N) {
    at := at_in;
    if at == MPI_HOT at = MPI_NOT_COLD;
    g.last_context_id += 1;
    id := g.last_context_id;
    ccd_set_ctx_alloc_type(g, id, at);
    is_important := false;
    if sizes.count {
        if at == MPI_COLD && ccd_cl.top_n_important > 0 {
            total_cold: u64 = 0;
            for sizes total_cold += it.total_size;
            if top_n.count < cast(s64) ccd_cl.top_n_important || total_cold > top_n.*[0].size {
                if top_n.count == cast(s64) ccd_cl.top_n_important {
                    to_remove := top_n.*[0].id;
                    array_ordered_remove_by_index(top_n, 0);
                    dm32_erase(*g.important, to_remove);
                }
                // TotalSizeToContextIdTopNCold[TotalCold] = LastContextId
                pos := 0;
                while pos < top_n.count && top_n.*[pos].size < total_cold pos += 1;
                if pos < top_n.count && top_n.*[pos].size == total_cold top_n.*[pos].id = id;
                else array_insert_at(top_n, .{total_cold, id}, pos);
                is_important = true;
            }
        }
        if !g.ctx_has_sizes[id] { g.ctx_has_sizes[id] = true; g.num_ctx_sizes += 1; }
        // Entry.insert(Entry.begin(), ...)
        old := g.ctx_sizes[id];
        nw: [..] Ccd_Ctx_Size;
        for sizes array_add(*nw, it);
        for old array_add(*nw, it);
        g.ctx_sizes[id] = nw;
    }
    g.nodes[alloc_node].alloc_types |= at;
    prev := alloc_node;
    seen: [..] u64; seen.allocator = temp;
    for k: min(callsite_len, stack.count)..stack.count - 1 {
        sid := stack[k];
        if is_important array_add(*ccd_important_entry(g, id).stack_ids, sid);
        sn := ccd_get_node_for_stack_id(g, sid);
        if sn == CCD_NO {
            sn = ccd_new_node(g, false);
            table_set(*g.stack_node, sid, sn);
            g.nodes[sn].orig_id = sid;
        }
        if !ccd_cl.allow_recursive_callsites {
            dup := false;
            for seen if it == sid { dup = true; break; }
            if dup g.nodes[sn].recursive = true; else array_add(*seen, sid);
        }
        g.nodes[sn].alloc_types |= at;
        ccd_add_or_update_caller_edge(g, prev, sn, at, id);
        prev = sn;
    }
}

// duplicateContextIds
ccd_duplicate_context_ids :: (g: *Ccd, ids: *Dm32, old_to_new: *Table(u32, Dm32)) -> Dm32 {
    nw := ccd_set_empty();
    for k: 0..ids.keys.count - 1 {
        if !ids.used[k] continue;
        old := ids.keys[k];
        g.last_context_id += 1;
        dm32_insert(*nw, g.last_context_id);
        p := table_find_pointer(old_to_new, old);
        if !p { p = table_set(old_to_new, old, ccd_set_empty()); }
        dm32_insert(p, g.last_context_id);
        ccd_set_ctx_alloc_type(g, g.last_context_id, g.ctx_alloc_type[old]);
        if g.ctx_has_sizes[old] {
            g.ctx_has_sizes[g.last_context_id] = true; g.num_ctx_sizes += 1;
            c: [..] Ccd_Ctx_Size;
            array_copy(*c, g.ctx_sizes[old]);
            g.ctx_sizes[g.last_context_id] = c;
        }
    }
    return nw;
}

// propagateDuplicateContextIds
ccd_propagate_duplicate_context_ids :: (g: *Ccd, old_to_new: *Table(u32, Dm32)) {
    visited: Table(s32, bool); visited.allocator = temp;
    update_callers :: (g: *Ccd, n: s32, visited: *Table(s32, bool), old_to_new: *Table(u32, Dm32)) {
        for e: g.nodes[n].caller_edges {
            if table_contains(visited, e) continue;
            table_set(visited, e, true);
            next := g.edges[e].caller;
            new_ids := ccd_set_empty();
            ids := *g.edges[e].ids;
            for k: 0..ids.keys.count - 1 {
                if !ids.used[k] continue;
                p := table_find_pointer(old_to_new, ids.keys[k]);
                if p ccd_set_insert_range(*new_ids, p);
            }
            if new_ids.n != 0 {
                ccd_set_insert_range(*g.edges[e].ids, *new_ids);
                update_callers(g, next, visited, old_to_new);
            }
        }
    }
    for g.alloc_map.nodes update_callers(g, it, *visited, old_to_new);
}

// connectNewNode
ccd_connect_new_node :: (g: *Ccd, new_node: s32, orig_node: s32, towards_callee: bool, remaining_in: *Dm32) {
    remaining := dm32_copy(remaining_in);
    orig_edges :: (g: *Ccd, n: s32, towards_callee: bool) -> *[..] s32 {
        if towards_callee return *g.nodes[n].callee_edges;
        return *g.nodes[n].caller_edges;
    }
    recursive := ccd_set_empty();
    all_caller := ccd_set_empty();
    if ccd_cl.allow_recursive_callsites {
        for ce: orig_edges(g, orig_node, towards_callee).* {
            ids := *g.edges[ce].ids;
            ccd_set_reserve(*all_caller, ids.n);
            for k: 0..ids.keys.count - 1 {
                if !ids.used[k] continue;
                _, ins := dm32_insert(*all_caller, ids.keys[k]);
                if !ins dm32_insert(*recursive, ids.keys[k]);
            }
        }
    }
    i := 0;
    while i < orig_edges(g, orig_node, towards_callee).count {
        e := orig_edges(g, orig_node, towards_callee).*[i];
        new_edge_ids := ccd_set_empty();
        not_found := ccd_set_empty();
        ccd_set_subtract_split(*g.edges[e].ids, *remaining, *new_edge_ids, *not_found);
        if recursive.n == 0 {
            remaining = not_found;
        } else {
            non_rec := ccd_set_difference(*new_edge_ids, *recursive);
            ccd_set_subtract(*remaining, *non_rec);
        }
        if new_edge_ids.n == 0 { i += 1; continue; }
        at := ccd_compute_alloc_type(g, *new_edge_ids);
        if towards_callee {
            ne := ccd_new_edge(g, g.edges[e].callee, new_node, at, new_edge_ids);
            array_add(*g.nodes[new_node].callee_edges, ne);
            array_add(*g.nodes[g.edges[ne].callee].caller_edges, ne);
        } else {
            ne := ccd_new_edge(g, new_node, g.edges[e].caller, at, new_edge_ids);
            array_add(*g.nodes[new_node].caller_edges, ne);
            array_add(*g.nodes[g.edges[ne].caller].callee_edges, ne);
        }
        if g.edges[e].ids.n == 0 { ccd_remove_edge_from_graph(g, e); continue; }
        i += 1;
    }
}

// ---------------------------------------------------------------- updateStackNodes

Ccd_Call_Ctx :: struct {   // CallContextInfo
    call: Value_Id;
    stack_ids: [..] u64;
    func: Value_Id;
    ids: Dm32;
}

ccd_record_stack_node :: (g: *Ccd, stack_ids: [] u64, n: s32, node_ids: *Dm32, important_ids: *Dm32) {
    if ccd_cl.top_n_important == 0 return;
    ids := ccd_set_intersection(node_ids, important_ids);
    if ids.n == 0 return;
    for k: 0..ids.keys.count - 1 {
        if !ids.used[k] continue;
        entry := ccd_important_entry(g, ids.keys[k]);
        // Entry.StackIdsToNode[StackIds] = Node (std::map, lexicographic)
        pos := 0;
        found := false;
        while pos < entry.keys.count {
            c := ccd_cmp_u64s(entry.keys[pos], stack_ids);
            if c == 0 { found = true; break; }
            if c > 0 break;
            pos += 1;
        }
        if found entry.vals[pos] = n;
        else {
            key: [..] u64;
            array_copy(*key, stack_ids);
            array_insert_at(*entry.keys, key, pos);
            array_insert_at(*entry.vals, n, pos);
        }
        if stack_ids.count > cast(s64) entry.max_length entry.max_length = cast(u32) stack_ids.count;
    }
}
// lexicographic std::vector<uint64_t> comparison
ccd_cmp_u64s :: (a: [] u64, b: [] u64) -> s32 {
    n := min(a.count, b.count);
    for k: 0..n - 1 {
        if a[k] < b[k] return -1;
        if a[k] > b[k] return 1;
    }
    if a.count < b.count return -1;
    if a.count > b.count return 1;
    return 0;
}

ccd_assign_stack_nodes_post_order :: (g: *Ccd, n: s32, visited: *Table(s32, bool), by_stack: *Ccd_Dm64, rows: *[..] [..] Ccd_Call_Ctx,
                                      call_to_matching: *Table(u64, Ccd_Call), important_ids: *Dm32) {
    if table_contains(visited, n) return;
    table_set(visited, n, true);
    caller_edges := ccd_list_copy(g.nodes[n].caller_edges);
    for e: caller_edges {
        if ccd_edge_removed(g, e) continue;
        ccd_assign_stack_nodes_post_order(g, g.edges[e].caller, visited, by_stack, rows, call_to_matching, important_ids);
    }
    if g.nodes[n].is_alloc return;
    row := ccd_dm64_get(by_stack, g.nodes[n].orig_id);
    if row < 0 return;
    calls := *rows.*[row];
    if calls.count == 1 {
        c := *calls.*[0];
        if c.stack_ids.count == 1 {
            if g.nodes[n].recursive return;
            g.nodes[n].call = .{c.call, 0};
            ccd_map_set(*g.nonalloc_map, .{c.call, 0}, n);
            g.nodes[n].func = c.func;
            nids := ccd_node_context_ids(g, n);
            ccd_record_stack_node(g, c.stack_ids, n, *nids, important_ids);
            return;
        }
    }
    last_node := n;
    last_ids := ccd_node_context_ids(g, last_node);
    for i: 0..calls.count - 1 {
        c := *calls.*[i];
        if c.ids.n == 0 {
            found, mc := table_find(call_to_matching, ccd_call_key(.{c.call, 0}));
            if !found continue;
            if !ccd_map_contains(*g.nonalloc_map, mc) continue;
            array_add(*g.nodes[ccd_map_get(*g.nonalloc_map, mc)].matching, .{c.call, 0});
            continue;
        }
        ccd_set_intersect(*c.ids, *last_ids);
        prev := last_node;
        skip := false;
        k := c.stack_ids.count - 2;
        while k >= 0 {
            cur := ccd_get_node_for_stack_id(g, c.stack_ids[k]);
            e := ccd_find_edge_from_caller(g, cur, prev);
            if e == CCD_NO { skip = true; break; }
            prev = cur;
            ccd_set_intersect(*c.ids, *g.edges[e].ids);
            if c.ids.n == 0 { skip = true; break; }
            k -= 1;
        }
        if skip continue;
        new_node := ccd_new_node(g, false, c.func, .{c.call, 0});
        ccd_map_set(*g.nonalloc_map, .{c.call, 0}, new_node);
        g.nodes[new_node].alloc_types = ccd_compute_alloc_type(g, *c.ids);
        first_node := ccd_get_node_for_stack_id(g, c.stack_ids[0]);
        ccd_connect_new_node(g, new_node, first_node, true, *c.ids);
        ccd_connect_new_node(g, new_node, last_node, false, *c.ids);
        prev = CCD_NO;
        for sid: c.stack_ids {
            cur := ccd_get_node_for_stack_id(g, sid);
            if prev != CCD_NO {
                pe := ccd_find_edge_from_callee(g, cur, prev);
                if pe == CCD_NO { prev = cur; continue; }
                ccd_set_subtract(*g.edges[pe].ids, *c.ids);
                if g.edges[pe].ids.n == 0 ccd_remove_edge_from_graph(g, pe);
            }
            g.nodes[cur].alloc_types = ifx g.nodes[cur].callee_edges.count == 0 then MPI_NONE else ccd_node_compute_alloc_type(g, cur);
            prev = cur;
        }
        ccd_record_stack_node(g, c.stack_ids, new_node, *c.ids, important_ids);
    }
}

// fixupImportantContexts
ccd_fixup_important_contexts :: (g: *Ccd) {
    if g.important.n == 0 return;
    if !ccd_cl.fixup_important return;
    for b: 0..g.important.keys.count - 1 {
        if !g.important.used[b] continue;
        cur_id := g.important.keys[b];
        info := *g.important_rows[g.important.vals[b]];
        if info.keys.count == 0 continue;
        prev := CCD_NO;
        cur := CCD_NO;
        visited: [..] s32; visited.allocator = temp;
        all := info.stack_ids;
        i := 0;
        while i < all.count {
            len := cast(s64) info.max_length;
            if len > all.count - i len = all.count - i;
            cur = CCD_NO;
            while len > 0 {
                check: [] u64; check.data = all.data + i; check.count = len;
                for key, ki: info.keys if ccd_cmp_u64s(key, check) == 0 { cur = info.vals[ki]; break; }
                if cur != CCD_NO { i += len - 1; break; }
                len -= 1;
            }
            if cur == CCD_NO break;
            if prev != CCD_NO {
                ce := ccd_find_edge_from_caller(g, prev, cur);
                if ce != CCD_NO {
                    dm32_insert(*g.edges[ce].ids, cur_id);
                } else {
                    ids := dm32_set_of(cur_id);
                    at := ccd_compute_alloc_type(g, *ids);
                    ce = ccd_new_edge(g, prev, cur, at, ids);
                    array_add(*g.nodes[prev].caller_edges, ce);
                    array_add(*g.nodes[cur].callee_edges, ce);
                }
                array_add(*visited, ce);
                for e: g.nodes[prev].caller_edges {
                    if e != ce && !ccd_list_contains(visited, e) dm32_erase(*g.edges[e].ids, cur_id);
                }
            }
            i += 1;
            prev = cur;
        }
    }
}

ccd_last_stack_id :: (call: Value_Id) -> u64 {
    cs := ccd_call_stack(get_metadata(call, md_fixed("callsite")));
    return cs[cs.count - 1];
}
// getStackIdsWithContextNodesForCall
ccd_stack_ids_with_context_nodes :: (g: *Ccd, call: Value_Id) -> [..] u64 {
    r: [..] u64;
    cs := ccd_call_stack(get_metadata(call, md_fixed("callsite")));
    for cs {
        if ccd_get_node_for_stack_id(g, it) == CCD_NO break;
        array_add(*r, it);
    }
    return r;
}

ccd_update_stack_nodes :: (g: *Ccd) {
    by_stack: Ccd_Dm64; ccd_dm64_alloc(*by_stack, 0);
    rows: [..] [..] Ccd_Call_Ctx; rows.allocator = temp;
    for * fc: g.func_calls {
        for c: fc.calls {
            if ccd_map_contains(*g.alloc_map, c) continue;
            ids := ccd_stack_ids_with_context_nodes(g, c.call);
            if ids.count == 0 continue;
            last := ids[ids.count - 1];
            row := ccd_dm64_get(*by_stack, last);
            if row < 0 {
                row = cast(s32) rows.count;
                empty: [..] Ccd_Call_Ctx;
                array_add(*rows, empty);
                ccd_dm64_insert(*by_stack, last, row);
            }
            cc: Ccd_Call_Ctx; cc.call = c.call; cc.stack_ids = ids; cc.func = fc.func; cc.ids = ccd_set_empty();
            array_add(*rows[row], cc);
        }
    }

    old_to_new: Table(u32, Dm32); old_to_new.allocator = temp;
    call_to_matching: Table(u64, Ccd_Call); call_to_matching.allocator = temp;
    for bk: 0..by_stack.keys.count - 1 {
        if !by_stack.used[bk] continue;
        calls := *rows[by_stack.vals[bk]];
        if calls.count == 1 && calls.*[0].stack_ids.count == 1 continue;
        // stable sort: longer stack id lists first, then lexicographically, then by the function's first index
        func_to_index: Table(Value_Id, s64); func_to_index.allocator = temp;
        for calls.* if !table_contains(*func_to_index, it.func) table_set(*func_to_index, it.func, it_index);
        less :: (a: *Ccd_Call_Ctx, b: *Ccd_Call_Ctx, fi: *Table(Value_Id, s64)) -> bool {
            if a.stack_ids.count != b.stack_ids.count return a.stack_ids.count > b.stack_ids.count;
            c := ccd_cmp_u64s(a.stack_ids, b.stack_ids);
            if c != 0 return c < 0;
            _, ia := table_find(fi, a.func);
            _, ib := table_find(fi, b.func);
            return ia < ib;
        }
        for i: 1..calls.count - 1 {
            x := calls.*[i];
            j := i;
            while j > 0 && less(*x, *calls.*[j - 1], *func_to_index) { calls.*[j] = calls.*[j - 1]; j -= 1; }
            calls.*[j] = x;
        }
        last_id := by_stack.keys[bk];
        last_node := ccd_get_node_for_stack_id(g, last_id);
        if g.nodes[last_node].recursive continue;
        last_ids := ccd_node_context_ids(g, last_node);
        i := 0;
        while i < calls.count {
            c := *calls.*[i];
            seq := dm32_copy(*last_ids);
            prev := last_node;
            skip := false;
            k := c.stack_ids.count - 2;
            while k >= 0 {
                cur := ccd_get_node_for_stack_id(g, c.stack_ids[k]);
                if g.nodes[cur].recursive { skip = true; break; }
                e := ccd_find_edge_from_caller(g, cur, prev);
                if e == CCD_NO { skip = true; break; }
                prev = cur;
                ccd_set_intersect(*seq, *g.edges[e].ids);
                if seq.n == 0 { skip = true; break; }
                k -= 1;
            }
            if skip { i += 1; continue; }
            if c.stack_ids[c.stack_ids.count - 1] != ccd_last_stack_id(c.call) {
                for pe: g.nodes[last_node].caller_edges {
                    ccd_set_subtract(*seq, *g.edges[pe].ids);
                    if seq.n == 0 break;
                }
                if seq.n == 0 { i += 1; continue; }
            }
            duplicate := false;
            j := i + 1;
            while j < calls.count {
                nc := *calls.*[j];
                if ccd_cmp_u64s(nc.stack_ids, c.stack_ids) != 0 break;
                if nc.func != c.func { duplicate = true; break; }
                table_set(*call_to_matching, ccd_call_key(.{nc.call, 0}), .{c.call, 0});
                i = j;
                j += 1;
            }
            if duplicate c.ids = ccd_duplicate_context_ids(g, *seq, *old_to_new);
            else c.ids = dm32_copy(*seq);
            if !duplicate {
                ccd_set_subtract(*last_ids, *seq);
                if last_ids.n == 0 break;
            }
            i += 1;
        }
    }

    ccd_propagate_duplicate_context_ids(g, *old_to_new);

    visited: Table(s32, bool); visited.allocator = temp;
    // DenseSet<uint32_t> ImportantContextIds(from_range, keys)
    important_ids: Dm32;
    {
        p2: u32 = 0;
        if g.important.n > 0 { p2 = 1; while p2 < g.important.n p2 <<= 1; }
        dm32_init(*important_ids, p2);
        for b: 0..g.important.keys.count - 1 if g.important.used[b] dm32_insert(*important_ids, g.important.keys[b]);
    }
    for g.alloc_map.nodes ccd_assign_stack_nodes_post_order(g, it, *visited, *by_stack, *rows, *call_to_matching, *important_ids);

    ccd_fixup_important_contexts(g);
}

// ---------------------------------------------------------------- ModuleCallsiteContextGraph callee queries

ccd_is_indirect_call :: (cb: Value_Id) -> bool {
    v := call_callee(cb);
    k := vkind(v);
    if is_constant_kind(k) return false;
    return k != .INLINE_ASM;
}
ccd_get_callee_func :: (call: Value_Id) -> Value_Id {
    if call_callee(call) == NONE || ccd_is_indirect_call(call) return NONE;
    v := strip_pointer_casts(call_callee(call));
    if vkind(v) == .ALIAS {
        a := op(v, 0);
        if vkind(a) == .FUNCTION return a;
        return NONE;
    }
    if vkind(v) == .FUNCTION return v;
    return NONE;
}
ccd_same_callee :: (c1: Value_Id, c2: Value_Id) -> bool {
    if call_callee(c1) == NONE || ccd_is_indirect_call(c1) return false;
    v1 := strip_pointer_casts(call_callee(c1));
    f1 := ifx vkind(v1) == .FUNCTION then v1 else NONE;
    if call_callee(c2) == NONE || ccd_is_indirect_call(c2) return false;
    v2 := strip_pointer_casts(call_callee(c2));
    f2 := ifx vkind(v2) == .FUNCTION then v2 else NONE;
    return f1 == f2;
}
Ccd_Chain :: struct { call: Value_Id; func: Value_Id; }
// findProfiledCalleeThroughTailCalls
ccd_find_profiled_callee_through_tail_calls :: (profiled: Value_Id, cur_callee: Value_Id, depth: u32, chain: *[..] Ccd_Chain, multiple: *bool) -> bool {
    if depth > ccd_cl.tail_call_search_depth return false;
    callee_func := cur_callee;
    if vkind(callee_func) != .FUNCTION {
        callee_func = op(cur_callee, 0);   // a GlobalAlias: its aliasee
    }
    found_single := false;
    for bb: fn_blocks(callee_func) for i: block_insts(bb) {
        if !is_call_base(i) || inst_op(i) != .CALL || !cgp_call_is_tail_call(i) continue;
        called_value := call_callee(i);
        called_function := call_called_function(i);
        if called_value != NONE && called_function == NONE {
            called_value = strip_pointer_casts(called_value);
            if vkind(called_value) == .FUNCTION called_function = called_value;
        }
        if called_value != NONE && vkind(called_value) == .ALIAS {
            o := gv_aliasee_object(called_value);
            called_function = ifx o != NONE && vkind(o) == .FUNCTION then o else NONE;
        }
        if called_function == NONE continue;
        if called_function == profiled {
            if found_single { multiple.* = true; return false; }
            found_single = true;
            array_add(chain, .{i, callee_func});
        } else if ccd_find_profiled_callee_through_tail_calls(profiled, called_function, depth + 1, chain, multiple) {
            if found_single { multiple.* = true; return false; }
            found_single = true;
            array_add(chain, .{i, callee_func});
        } else if multiple.* return false;
    }
    return found_single;
}
// calleeMatchesFunc
ccd_callee_matches_func :: (call: Value_Id, func: Value_Id, chain: *[..] Ccd_Chain) -> bool {
    if call_callee(call) == NONE || ccd_is_indirect_call(call) return false;
    v := strip_pointer_casts(call_callee(call));
    if vkind(v) == .FUNCTION && v == func return true;
    if vkind(v) == .ALIAS && op(v, 0) == func return true;
    multiple := false;
    // findProfiledCalleeThroughTailCalls casts a non-Function callee to GlobalAlias and dereferences its aliasee
    if vkind(v) != .FUNCTION && vkind(v) != .ALIAS
        fatal("memprof-context-disambiguation: a profiled call whose callee is neither a Function nor an alias (LLVM dereferences null)");
    if vkind(v) == .ALIAS && vkind(op(v, 0)) != .FUNCTION
        fatal("memprof-context-disambiguation: a call through an alias whose aliasee is not a Function (LLVM dereferences null)");
    return ccd_find_profiled_callee_through_tail_calls(func, v, 1, chain, *multiple);
}


// calleesMatch: `idx` is the position of the edge in `node`'s callee edge list; when a tail call chain is spliced
// in it is left one before the next edge to visit (LLVM's --EI)
ccd_callees_match :: (g: *Ccd, call: Value_Id, node: s32, idx: *s64, tail_calls: *Ccd_Call_Map) -> bool {
    e := g.nodes[node].callee_edges[idx.*];
    profiled := g.nodes[g.edges[e].callee].func;
    chain: [..] Ccd_Chain; chain.allocator = temp;
    if !ccd_callee_matches_func(call, profiled, *chain) return false;
    if chain.count == 0 return true;
    add_edge :: (g: *Ccd, e: s32, caller: s32, callee: s32, node: s32, idx: *s64) {
        cur := ccd_find_edge_from_caller(g, callee, caller);
        if cur != CCD_NO {
            ccd_set_insert_range(*g.edges[cur].ids, *g.edges[e].ids);
            g.edges[cur].alloc_types |= g.edges[e].alloc_types;
            return;
        }
        ne := ccd_new_edge(g, callee, caller, g.edges[e].alloc_types, dm32_copy(*g.edges[e].ids));
        array_add(*g.nodes[callee].caller_edges, ne);
        if caller == g.edges[e].caller {
            array_insert_at(*g.nodes[caller].callee_edges, ne, idx.*);
            idx.* += 1;
        } else array_add(*g.nodes[caller].callee_edges, ne);
    }
    cur_callee := g.edges[e].callee;
    for chain {
        nn := ccd_map_get(tail_calls, .{it.call, 0});
        if nn != CCD_NO {
            g.nodes[nn].alloc_types |= g.edges[e].alloc_types;
        } else {
            ccd_func_calls_add(g, it.func, .{it.call, 0});
            nn = ccd_new_node(g, false, it.func, .{it.call, 0});
            ccd_map_set(tail_calls, .{it.call, 0}, nn);
            g.nodes[nn].alloc_types = g.edges[e].alloc_types;
        }
        add_edge(g, e, nn, cur_callee, node, idx);
        cur_callee = nn;
    }
    add_edge(g, e, g.edges[e].caller, cur_callee, node, idx);
    ccd_remove_edge_from_graph(g, e);
    idx.* -= 1;
    return true;
}

ccd_func_calls_add :: (g: *Ccd, f: Value_Id, c: Ccd_Call) {
    found, i := table_find(*g.func_index, f);
    if !found {
        i = g.func_calls.count;
        fc: Ccd_Func_Calls; fc.func = f;
        array_add(*g.func_calls, fc);
        table_set(*g.func_index, f, i);
    }
    array_add(*g.func_calls[i].calls, c);
}

// ---------------------------------------------------------------- edge moves

// moveCalleeEdgeToNewCaller
ccd_move_callee_edge_to_new_caller :: (g: *Ccd, e: s32, new_caller: s32) {
    old_callee := g.edges[e].callee;
    new_callee := old_callee;
    recursive := g.edges[e].caller == g.edges[e].callee;
    if recursive new_callee = new_caller;
    old_caller := g.edges[e].caller;
    ccd_list_erase(*g.nodes[old_caller].callee_edges, e);
    existing := ccd_find_edge_from_callee(g, new_caller, new_callee);
    if existing != CCD_NO {
        ccd_set_insert_range(*g.edges[existing].ids, *g.edges[e].ids);
        g.edges[existing].alloc_types |= g.edges[e].alloc_types;
        dm32_clear(*g.edges[e].ids);
        g.edges[e].alloc_types = MPI_NONE;
        ccd_list_erase(*g.nodes[old_callee].caller_edges, e);
    } else {
        g.edges[e].caller = new_caller;
        array_add(*g.nodes[new_caller].callee_edges, e);
        if recursive {
            g.edges[e].callee = new_callee;
            array_add(*g.nodes[new_callee].caller_edges, e);
            ccd_list_erase(*g.nodes[old_callee].caller_edges, e);
        }
    }
    g.nodes[new_caller].alloc_types |= g.edges[e].alloc_types;
    if !recursive {
        k := 0;
        while k < g.nodes[old_caller].caller_edges.count {
            oce := g.nodes[old_caller].caller_edges[k];
            k += 1;
            occ := g.edges[oce].caller;
            to_move := ccd_set_intersection(*g.edges[oce].ids, *g.edges[e].ids);
            if old_caller == occ continue;
            ccd_set_subtract(*g.edges[oce].ids, *to_move);
            g.edges[oce].alloc_types = ccd_compute_alloc_type(g, *g.edges[oce].ids);
            ece := ccd_find_edge_from_caller(g, new_caller, occ);
            if ece != CCD_NO {
                ccd_set_insert_range(*g.edges[ece].ids, *to_move);
                g.edges[ece].alloc_types |= ccd_compute_alloc_type(g, *to_move);
                continue;
            }
            ne := ccd_new_edge(g, new_caller, occ, ccd_compute_alloc_type(g, *to_move), dm32_copy(*to_move));
            array_add(*g.nodes[new_caller].caller_edges, ne);
            array_add(*g.nodes[occ].callee_edges, ne);
        }
    }
    g.nodes[old_caller].alloc_types = ccd_node_compute_alloc_type(g, old_caller);
}

// moveEdgeToNewCalleeClone
ccd_move_edge_to_new_callee_clone :: (g: *Ccd, e: s32, ids_to_move: *Dm32 = null) -> s32 {
    n := g.edges[e].callee;
    clone := ccd_new_node(g, g.nodes[n].is_alloc, g.nodes[n].func, g.nodes[n].call);
    ccd_add_clone(g, n, clone);
    array_copy(*g.nodes[clone].matching, g.nodes[n].matching);
    ccd_move_edge_to_existing_callee_clone(g, e, clone, true, ids_to_move);
    return clone;
}

// moveEdgeToExistingCalleeClone
ccd_move_edge_to_existing_callee_clone :: (g: *Ccd, e: s32, new_callee: s32, new_clone: bool, ids_to_move_in: *Dm32 = null) {
    if ccd_edge_removed(g, e) fatal("memprof-context-disambiguation: moving an edge that was removed from the graph (LLVM dereferences null)");
    edge_is_recursive := g.edges[e].callee == g.edges[e].caller;
    old_callee := g.edges[e].callee;
    existing := ccd_find_edge_from_caller(g, new_callee, g.edges[e].caller);
    to_move: Dm32;
    if ids_to_move_in && ids_to_move_in.n != 0 to_move = dm32_copy(ids_to_move_in);
    else to_move = dm32_copy(*g.edges[e].ids);
    if g.edges[e].ids.n == to_move.n {
        g.nodes[new_callee].alloc_types |= g.edges[e].alloc_types;
        if existing != CCD_NO {
            ccd_set_insert_range(*g.edges[existing].ids, *to_move);
            g.edges[existing].alloc_types |= g.edges[e].alloc_types;
            ccd_remove_edge_from_graph(g, e);
        } else {
            g.edges[e].callee = new_callee;
            array_add(*g.nodes[new_callee].caller_edges, e);
            ccd_list_erase(*g.nodes[old_callee].caller_edges, e);
        }
    } else {
        cat := ccd_compute_alloc_type(g, *to_move);
        if existing != CCD_NO {
            ccd_set_insert_range(*g.edges[existing].ids, *to_move);
            g.edges[existing].alloc_types |= cat;
        } else {
            ne := ccd_new_edge(g, new_callee, g.edges[e].caller, cat, dm32_copy(*to_move));
            array_add(*g.nodes[g.edges[e].caller].callee_edges, ne);
            array_add(*g.nodes[new_callee].caller_edges, ne);
        }
        g.nodes[new_callee].alloc_types |= cat;
        ccd_set_subtract(*g.edges[e].ids, *to_move);
        g.edges[e].alloc_types = ccd_compute_alloc_type(g, *g.edges[e].ids);
    }
    k := 0;
    while k < g.nodes[old_callee].callee_edges.count {
        oce := g.nodes[old_callee].callee_edges[k];
        k += 1;
        callee_to_use := g.edges[oce].callee;
        if callee_to_use == old_callee {
            if edge_is_recursive continue;
            callee_to_use = new_callee;
        }
        m := ccd_set_intersection(*g.edges[oce].ids, *to_move);
        ccd_set_subtract(*g.edges[oce].ids, *m);
        g.edges[oce].alloc_types = ccd_compute_alloc_type(g, *g.edges[oce].ids);
        if !new_clone {
            nce := ccd_find_edge_from_callee(g, new_callee, callee_to_use);
            if nce != CCD_NO {
                ccd_set_insert_range(*g.edges[nce].ids, *m);
                g.edges[nce].alloc_types |= ccd_compute_alloc_type(g, *m);
                continue;
            }
        }
        ne := ccd_new_edge(g, callee_to_use, new_callee, ccd_compute_alloc_type(g, *m), dm32_copy(*m));
        array_add(*g.nodes[new_callee].callee_edges, ne);
        array_add(*g.nodes[callee_to_use].caller_edges, ne);
    }
    g.nodes[old_callee].alloc_types = ccd_node_compute_alloc_type(g, old_callee);
}

// ---------------------------------------------------------------- handleCallsitesWithMultipleTargets

Ccd_Call_Node :: struct { call: Ccd_Call; node: s32; }
Ccd_Same_Callee :: struct { calls: [..] Ccd_Call; node: s32 = CCD_NO; }

// partitionCallsByCallee
ccd_partition_calls_by_callee :: (g: *Ccd, node: s32, all_calls: [] Ccd_Call, new_call_to_node: *[..] Ccd_Call_Node) -> bool {
    infos: [..] Ccd_Same_Callee; infos.allocator = temp;
    func_to_info: Table(Value_Id, s64); func_to_info.allocator = temp;
    for c: all_calls {
        f := ccd_get_callee_func(c.call);
        if f == NONE continue;
        found, i := table_find(*func_to_info, f);
        if !found { i = infos.count; x: Ccd_Same_Callee; x.calls.allocator = temp; array_add(*infos, x); table_set(*func_to_info, f, i); }
        array_add(*infos[i].calls, c);
    }
    node_to_info: Table(s32, s64); node_to_info.allocator = temp;
    node_to_info_order: [..] s64; node_to_info_order.allocator = temp;
    for e: g.nodes[node].callee_edges {
        callee := g.edges[e].callee;
        if !ccd_has_call(g, callee) continue;
        found, i := table_find(*func_to_info, g.nodes[callee].func);
        if found { table_set(*node_to_info, callee, i); array_add(*node_to_info_order, i); }
    }
    if node_to_info.count == 0 return false;
    unmatched := CCD_NO;
    used_orig := false;
    edges := ccd_list_copy(g.nodes[node].callee_edges);
    for e: edges {
        if !ccd_has_call(g, g.edges[e].callee) continue;
        caller_to_use := CCD_NO;
        found, i := table_find(*node_to_info, g.edges[e].callee);
        if !found {
            if unmatched == CCD_NO unmatched = ccd_new_node(g, false, g.nodes[node].func);
            caller_to_use = unmatched;
        } else {
            info := *infos[i];
            if info.node == CCD_NO {
                if !used_orig {
                    info.node = node;
                    g.nodes[node].matching.count = 0;
                    used_orig = true;
                } else info.node = ccd_new_node(g, false, g.nodes[node].func);
                g.nodes[info.node].call = info.calls[0];
                for k: 1..info.calls.count - 1 array_add(*g.nodes[info.node].matching, info.calls[k]);
                array_add(new_call_to_node, .{g.nodes[info.node].call, info.node});
            }
            caller_to_use = info.node;
        }
        if caller_to_use == node continue;
        ccd_move_callee_edge_to_new_caller(g, e, caller_to_use);
    }
    for node_to_info_order ccd_remove_none_type_caller_edges(g, infos[it].node);
    if unmatched != CCD_NO ccd_remove_none_type_caller_edges(g, unmatched);
    ccd_remove_none_type_caller_edges(g, node);
    return true;
}

ccd_handle_callsites_with_multiple_targets :: (g: *Ccd) {
    tail_calls: Ccd_Call_Map;
    new_call_to_node: [..] Ccd_Call_Node; new_call_to_node.allocator = temp;
    for mi: 0..g.nonalloc_map.nodes.count - 1 {
        node := g.nonalloc_map.nodes[mi];
        all_calls: [..] Ccd_Call; all_calls.allocator = temp;
        array_add(*all_calls, g.nodes[node].call);
        for g.nodes[node].matching array_add(*all_calls, it);
        if ccd_partition_calls_by_callee(g, node, all_calls, *new_call_to_node) continue;
        k := 0;
        while k < all_calls.count {
            this_call := all_calls[k];
            match := true;
            ei: s64 = 0;
            while ei < g.nodes[node].callee_edges.count {
                e := g.nodes[node].callee_edges[ei];
                if !ccd_has_call(g, g.edges[e].callee) { ei += 1; continue; }
                if !ccd_callees_match(g, this_call.call, node, *ei, *tail_calls) { match = false; break; }
                ei += 1;
            }
            if match {
                if !ccd_call_eq(g.nodes[node].call, this_call) {
                    g.nodes[node].call = this_call;
                    array_add(*new_call_to_node, .{this_call, node});
                }
                break;
            }
            k += 1;
        }
        g.nodes[node].matching.count = 0;
        if k == all_calls.count {
            g.nodes[node].call = .{};
            continue;
        }
        for j: k + 1..all_calls.count - 1 {
            if !ccd_same_callee(g.nodes[node].call.call, all_calls[j].call) continue;
            array_add(*g.nodes[node].matching, all_calls[j]);
        }
    }
    // remove_if(!hasCall || Call != key), then the new entries
    old := g.nonalloc_map;
    nm: Ccd_Call_Map;
    for c, i: old.calls {
        n := old.nodes[i];
        if !ccd_has_call(g, n) || !ccd_call_eq(g.nodes[n].call, c) continue;
        ccd_map_set(*nm, c, n);
    }
    for new_call_to_node ccd_map_set(*nm, it.call, it.node);
    for c, i: tail_calls.calls ccd_map_set(*nm, c, tail_calls.nodes[i]);
    g.nonalloc_map = nm;
}

// ---------------------------------------------------------------- markBackedges, identifyClones

ccd_mark_backedges :: (g: *Ccd) {
    if !ccd_cl.clone_recursive_contexts return;
    visited: Table(s32, bool); visited.allocator = temp;
    stack: Table(s32, bool); stack.allocator = temp;
    mark :: (g: *Ccd, n: s32, visited: *Table(s32, bool), stack: *Table(s32, bool)) {
        table_set(visited, n, true);
        for ce: g.nodes[n].callee_edges {
            callee := g.edges[ce].callee;
            if table_contains(visited, callee) {
                if table_contains(stack, callee) g.edges[ce].is_backedge = true;
                continue;
            }
            table_set(stack, callee, true);
            mark(g, callee, visited, stack);
            table_remove(stack, callee);
        }
    }
    for n: g.nonalloc_map.nodes {
        if ccd_node_removed(g, n) continue;
        if g.nodes[n].caller_edges.count != 0 continue;
        mark(g, n, *visited, *stack);
    }
}

ccd_recursively_remove_none_type_callee_edges :: (g: *Ccd, n: s32, visited: *Table(s32, bool)) {
    if table_contains(visited, n) return;
    table_set(visited, n, true);
    ccd_remove_none_type_callee_edges(g, n);
    k := 0;
    while k < g.nodes[n].clones.count { ccd_recursively_remove_none_type_callee_edges(g, g.nodes[n].clones[k], visited); k += 1; }
    callers := ccd_list_copy(g.nodes[n].caller_edges);
    for e: callers {
        if ccd_edge_removed(g, e) continue;
        ccd_recursively_remove_none_type_callee_edges(g, g.edges[e].caller, visited);
    }
}

ccd_identify_clones_all :: (g: *Ccd) {
    visited: Table(s32, bool); visited.allocator = temp;
    for n: g.alloc_map.nodes {
        table_reset(*visited);
        ids := ccd_node_context_ids(g, n);
        ccd_identify_clones(g, n, *visited, *ids);
    }
    table_reset(*visited);
    for n: g.alloc_map.nodes ccd_recursively_remove_none_type_callee_edges(g, n, *visited);
}

// allocTypesMatch
ccd_alloc_types_match :: (g: *Ccd, in_types: [] u8, edges: [] s32) -> bool {
    for t, i: in_types {
        r := g.edges[edges[i]].alloc_types;
        if t == MPI_NONE || r == MPI_NONE continue;
        if ccd_alloc_type_to_use(t) != ccd_alloc_type_to_use(r) return false;
    }
    return true;
}
// allocTypesMatchClone
ccd_alloc_types_match_clone :: (g: *Ccd, in_types: [] u8, clone: s32) -> bool {
    n := g.nodes[clone].clone_of;
    m: Table(s32, u8); m.allocator = temp;
    for e: g.nodes[clone].callee_edges table_set(*m, g.edges[e].callee, g.edges[e].alloc_types);
    for e, i: g.nodes[n].callee_edges {
        found, at := table_find(*m, g.edges[e].callee);
        if !found continue;
        if in_types[i] == MPI_NONE || at == MPI_NONE continue;
        if ccd_alloc_type_to_use(at) != ccd_alloc_type_to_use(in_types[i]) return false;
    }
    return true;
}

ccd_identify_clones :: (g: *Ccd, n: s32, visited: *Table(s32, bool), alloc_ids: *Dm32) {
    if !ccd_has_call(g, n) return;
    if mpi_has_single_alloc_type(g.nodes[n].alloc_types) return;
    table_set(visited, n, true);
    {
        callers := ccd_list_copy(g.nodes[n].caller_edges);
        for e: callers {
            if ccd_edge_removed(g, e) continue;
            if g.edges[e].is_backedge continue;
            c := g.edges[e].caller;
            if !table_contains(visited, c) && g.nodes[c].clone_of == CCD_NO ccd_identify_clones(g, c, visited, alloc_ids);
        }
    }
    if mpi_has_single_alloc_type(g.nodes[n].alloc_types) || g.nodes[n].caller_edges.count <= 1 return;

    // stable_sort of the caller edges: non-empty first, then by AllocTypeCloningPriority, then by first context id
    PRIO :: u32.[3, 4, 1, 2];
    less :: (g: *Ccd, a: s32, b: s32) -> bool {
        ea := *g.edges[a]; eb := *g.edges[b];
        if ea.ids.n == 0 return false;
        if eb.ids.n == 0 return true;
        if ea.alloc_types == eb.alloc_types return dm32_first(*ea.ids) < dm32_first(*eb.ids);
        return PRIO[ea.alloc_types] < PRIO[eb.alloc_types];
    }
    {
        l := *g.nodes[n].caller_edges;
        for i: 1..l.count - 1 {
            x := l.*[i];
            j := i;
            while j > 0 && less(g, x, l.*[j - 1]) { l.*[j] = l.*[j - 1]; j -= 1; }
            l.*[j] = x;
        }
    }

    recursive_ids := ccd_set_empty();
    if ccd_cl.allow_recursive_callsites && !ccd_cl.allow_recursive_contexts {
        all := ccd_set_empty();
        for ce: g.nodes[n].caller_edges {
            ids := *g.edges[ce].ids;
            ccd_set_reserve(*all, ids.n);
            for k: 0..ids.keys.count - 1 {
                if !ids.used[k] continue;
                _, ins := dm32_insert(*all, ids.keys[k]);
                if !ins dm32_insert(*recursive_ids, ids.keys[k]);
            }
        }
    }

    callers := ccd_list_copy(g.nodes[n].caller_edges);
    for caller_edge_in: callers {
        ce := caller_edge_in;
        if ccd_edge_removed(g, ce) continue;
        if mpi_has_single_alloc_type(g.nodes[n].alloc_types) || g.nodes[n].caller_edges.count <= 1 break;
        if !ccd_has_call(g, g.edges[ce].caller) continue;
        ctx := ccd_set_intersection(*g.edges[ce].ids, alloc_ids);
        if recursive_ids.n != 0 ctx = ccd_set_difference(*ctx, *recursive_ids);
        if ctx.n == 0 continue;
        cat := ccd_compute_alloc_type(g, *ctx);
        callee_ats: [..] u8; callee_ats.allocator = temp;
        for e: g.nodes[n].callee_edges array_add(*callee_ats, ccd_intersect_alloc_types(g, *g.edges[e].ids, *ctx));
        if !g.edges[ce].is_backedge && ccd_alloc_type_to_use(cat) == ccd_alloc_type_to_use(g.nodes[n].alloc_types) &&
           ccd_alloc_types_match(g, callee_ats, g.nodes[n].callee_edges) continue;
        if g.edges[ce].is_backedge && g.nodes[g.edges[ce].caller].clone_of == CCD_NO && !table_contains(visited, g.edges[ce].caller) {
            orig_count := g.edges[ce].ids.n;
            caller := g.edges[ce].caller;
            ccd_identify_clones(g, caller, visited, *ctx);
            if ccd_edge_removed(g, ce)
                fatal("memprof-context-disambiguation: a back edge removed while cloning its caller (LLVM dereferences null)");
            ccd_remove_none_type_callee_edges(g, g.edges[ce].caller);
            updated := false;
            if orig_count > g.edges[ce].ids.n {
                for e2: g.nodes[n].caller_edges {
                    if g.nodes[g.edges[e2].caller].clone_of != g.edges[ce].caller continue;
                    nw := ccd_set_intersection(*ctx, *g.edges[e2].ids);
                    if nw.n == 0 continue;
                    if ccd_list_contains(callers, e2) continue;
                    ctx = nw;
                    ce = e2;
                    updated = true;
                    break;
                }
            }
            if ccd_edge_removed(g, ce) continue;
            if !updated {
                ctx = ccd_set_intersection(*ctx, *g.edges[ce].ids);
                if ctx.n == 0 continue;
            }
            cat = ccd_compute_alloc_type(g, *ctx);
            callee_ats.count = 0;
            for e: g.nodes[n].callee_edges array_add(*callee_ats, ccd_intersect_alloc_types(g, *g.edges[e].ids, *ctx));
        }
        clone := CCD_NO;
        for cur: g.nodes[n].clones {
            if ccd_alloc_type_to_use(g.nodes[cur].alloc_types) != ccd_alloc_type_to_use(cat) continue;
            both_single := mpi_has_single_alloc_type(g.nodes[cur].alloc_types) && mpi_has_single_alloc_type(cat);
            if both_single || ccd_alloc_types_match_clone(g, callee_ats, cur) { clone = cur; break; }
        }
        if clone != CCD_NO ccd_move_edge_to_existing_callee_clone(g, ce, clone, false, *ctx);
        else ccd_move_edge_to_new_callee_clone(g, ce, *ctx);
    }
}

// ---------------------------------------------------------------- mergeClones

ccd_merge_clones_all :: (g: *Ccd) {
    if !ccd_cl.merge_clones return;
    ctx_to_alloc: Table(u32, s32); ctx_to_alloc.allocator = temp;
    for n: g.alloc_map.nodes {
        ids := ccd_node_context_ids(g, n);
        for k: dm32_keys(*ids) table_set(*ctx_to_alloc, k, ccd_orig_node(g, n));
        for c: g.nodes[n].clones {
            cids := ccd_node_context_ids(g, c);
            for k: dm32_keys(*cids) table_set(*ctx_to_alloc, k, ccd_orig_node(g, c));
        }
    }
    visited: Table(s32, bool); visited.allocator = temp;
    for n: g.alloc_map.nodes {
        ccd_merge_clones(g, n, *visited, *ctx_to_alloc);
        clones := ccd_list_copy(g.nodes[n].clones);
        for c: clones ccd_merge_clones(g, c, *visited, *ctx_to_alloc);
    }
    if ccd_cl.dump_ccg { print_to_stderr("CCG after merging:\n"); ccd_print(g); }
}

ccd_merge_clones :: (g: *Ccd, n: s32, visited: *Table(s32, bool), ctx_to_alloc: *Table(u32, s32)) {
    if table_contains(visited, n) return;
    table_set(visited, n, true);
    found_unvisited := true;
    while found_unvisited {
        found_unvisited = false;
        callers := ccd_list_copy(g.nodes[n].caller_edges);
        for ce: callers {
            if g.edges[ce].callee != n continue;
            if ccd_cl.do_merge_iteration && !table_contains(visited, g.edges[ce].caller) found_unvisited = true;
            ccd_merge_clones(g, g.edges[ce].caller, visited, ctx_to_alloc);
        }
    }
    ccd_merge_node_callee_clones(g, n, ctx_to_alloc);
}

ccd_merge_node_callee_clones :: (g: *Ccd, n: s32, ctx_to_alloc: *Table(u32, s32)) {
    if ccd_node_empty_context_ids(g, n) return;
    bases: [..] s32; bases.allocator = temp;
    groups: [..] [..] s32; groups.allocator = temp;
    for e: g.nodes[n].callee_edges {
        callee := g.edges[e].callee;
        if g.nodes[callee].clone_of == CCD_NO && g.nodes[callee].clones.count == 0 continue;
        base := ccd_orig_node(g, callee);
        gi := -1;
        for bases if it == base { gi = it_index; break; }
        if gi < 0 { gi = bases.count; array_add(*bases, base); empty: [..] s32; empty.allocator = temp; array_add(*groups, empty); }
        array_add(*groups[gi], e);
    }
    less :: (g: *Ccd, a: s32, b: s32) -> bool {
        ca := g.edges[a].callee; cb := g.edges[b].callee;
        na := g.nodes[ca].caller_edges.count; nb := g.nodes[cb].caller_edges.count;
        if na != nb return na < nb;
        if g.nodes[ca].clone_of != CCD_NO && g.nodes[cb].clone_of == CCD_NO return true;
        else if g.nodes[ca].clone_of == CCD_NO && g.nodes[cb].clone_of != CCD_NO return false;
        if g.edges[a].ids.n == 0 || g.edges[b].ids.n == 0
            fatal("memprof-context-disambiguation: comparing callee edges without context ids (LLVM reads past the end of a DenseSet)");
        return dm32_first(*g.edges[a].ids) < dm32_first(*g.edges[b].ids);
    }
    for group_in: groups {
        edges := ccd_list_copy(group_in);
        if edges.count == 1 continue;
        for i: 1..edges.count - 1 {
            x := edges[i];
            j := i;
            while j > 0 && less(g, x, edges[j - 1]) { edges[j] = edges[j - 1]; j -= 1; }
            edges[j] = x;
        }
        others := ccd_find_other_callers_to_share_merge(g, n, edges, ctx_to_alloc);
        merge_node := CCD_NO;
        for ce: edges {
            if ccd_edge_removed(g, ce) fatal("memprof-context-disambiguation: merging through a removed callee edge (LLVM dereferences null)");
            orig_callee := g.edges[ce].callee;
            if merge_node == CCD_NO {
                if g.nodes[orig_callee].caller_edges.count == 1 { merge_node = orig_callee; continue; }
                if others.count != 0 {
                    move_all := true;
                    for cce: g.nodes[orig_callee].caller_edges {
                        if cce == ce continue;
                        if !table_contains(*others, g.edges[cce].caller) { move_all = false; break; }
                    }
                    if move_all { merge_node = orig_callee; continue; }
                }
            }
            if merge_node != CCD_NO ccd_move_edge_to_existing_callee_clone(g, ce, merge_node, false);
            else merge_node = ccd_move_edge_to_new_callee_clone(g, ce);
            if others.count != 0 {
                occ := ccd_list_copy(g.nodes[orig_callee].caller_edges);
                for cce: occ {
                    if cce == ce continue;
                    if !table_contains(*others, g.edges[cce].caller) continue;
                    ccd_move_edge_to_existing_callee_clone(g, cce, merge_node, false);
                }
            }
            ccd_remove_none_type_callee_edges(g, orig_callee);
            ccd_remove_none_type_callee_edges(g, merge_node);
        }
    }
}

// findOtherCallersToShareMerge
ccd_find_other_callers_to_share_merge :: (g: *Ccd, n: s32, edges: [] s32, ctx_to_alloc: *Table(u32, s32)) -> Table(s32, bool) {
    others: Table(s32, bool); others.allocator = temp;
    num := cast(u32) edges.count;
    counts: Table(s32, u32); counts.allocator = temp;
    possible: u32 = 0;
    if g.nodes[g.edges[edges[0]].callee].caller_edges.count < 2 return others;
    edge_allocs: Table(s32, Table(s32, bool)); edge_allocs.allocator = temp;
    for ce: edges {
        for cce: g.nodes[g.edges[ce].callee].caller_edges {
            c := g.edges[cce].caller;
            if c == n continue;
            p := table_find_pointer(*counts, c);
            if !p p = table_set(*counts, c, 0);
            p.* += 1;
            if p.* == num possible += 1;
        }
        for id: dm32_keys(*g.edges[ce].ids) {
            found, alloc := table_find(ctx_to_alloc, id);
            if !found || alloc == CCD_NO continue;
            s := table_find_pointer(*edge_allocs, ce);
            if !s { t: Table(s32, bool); t.allocator = temp; s = table_set(*edge_allocs, ce, t); }
            table_set(s, alloc, true);
        }
    }
    for ce: edges {
        if possible == 0 break;
        cur_allocs := table_find_pointer(*edge_allocs, ce);
        for cce: g.nodes[g.edges[ce].callee].caller_edges {
            if cce == ce continue;
            c := g.edges[cce].caller;
            p := table_find_pointer(*counts, c);
            if !p p = table_set(*counts, c, 0);
            if p.* != num continue;
            for id: dm32_keys(*g.edges[cce].ids) {
                found, alloc := table_find(ctx_to_alloc, id);
                if !found || alloc == CCD_NO continue;
                if !cur_allocs || !table_contains(cur_allocs, alloc) {
                    p.* = 0;
                    possible = cast,no_check(u32) (possible - 1);
                    break;
                }
            }
        }
    }
    if possible == 0 return others;
    for count, caller: counts if count == num table_set(*others, caller, true);
    return others;
}

// ---------------------------------------------------------------- assignFunctions

Ccd_Func_Info :: struct { func: Value_Id = NONE; clone_no: u32; }   // FuncInfo
ccd_fi_key :: inline (f: Ccd_Func_Info) -> u64 { return ((cast(u64) f.func) << 32) | f.clone_no; }
ccd_fi_eq :: inline (a: Ccd_Func_Info, b: Ccd_Func_Info) -> bool { return a.func == b.func && a.clone_no == b.clone_no; }
Ccd_Func_Clone :: struct { fc: Ccd_Func_Info; call_map: Table(u64, Ccd_Call); }
Ccd_Unassigned :: struct { clone_no: u32; calls: [..] Ccd_Call; }

Ccd_Assign :: struct {
    callsite_to_callee: Table(s32, Ccd_Func_Info);
    unassigned: Table(s32, [..] Ccd_Unassigned);    // sorted by clone number
}

ccd_assign_functions :: (g: *Ccd) -> bool {
    changed := false;
    ccd_merge_clones_all(g);
    a: Ccd_Assign;
    a.callsite_to_callee.allocator = temp;
    a.unassigned.allocator = temp;

    for fci: 0..g.func_calls.count - 1 {
        func := g.func_calls[fci].func;
        calls := g.func_calls[fci].calls;
        orig := Ccd_Func_Info.{func, 0};
        infos: [..] Ccd_Func_Clone; infos.allocator = temp;
        for call: calls {
            node := ccd_get_node_for_inst(g, call);
            if node == CCD_NO || g.nodes[node].clones.count == 0 continue;
            f2n: Table(u64, s32); f2n.allocator = temp;

            assign :: (g: *Ccd, f2n: *Table(u64, s32), infos: *[..] Ccd_Func_Clone, node: s32, fc: Ccd_Func_Info, call: Ccd_Call, clone: s32) {
                table_set(f2n, ccd_fi_key(fc), clone);
                cm := *infos.*[fc.clone_no].call_map;
                cc := call;
                found, mapped := table_find(cm, ccd_call_key(call));
                if found cc = mapped;
                g.nodes[clone].call = cc;
                for * m: g.nodes[node].matching {
                    f2, mc := table_find(cm, ccd_call_key(m.*));
                    if f2 m.* = mc;
                }
            }
            move_and_setup :: (g: *Ccd, a: *Ccd_Assign, e: s32) -> s32 {
                orig_callee := g.edges[e].callee;
                nc := ccd_move_edge_to_new_callee_clone(g, e);
                ccd_remove_none_type_callee_edges(g, nc);
                found, fc := table_find(*a.callsite_to_callee, orig_callee);
                if found table_set(*a.callsite_to_callee, nc, fc);
                return nc;
            }

            worklist: [..] s32; worklist.allocator = temp;
            if !ccd_node_empty_context_ids(g, node) array_add(*worklist, node);
            for g.nodes[node].clones array_add(*worklist, it);
            head := 0;
            node_clone_count := 0;
            while head < worklist.count {
                clone := worklist[head];
                head += 1;
                node_clone_count += 1;
                if infos.count < node_clone_count {
                    if node_clone_count == 1 {
                        fcl: Ccd_Func_Clone; fcl.fc = orig; fcl.call_map.allocator = temp;
                        array_add(*infos, fcl);
                        assign(g, *f2n, *infos, node, orig, call, clone);
                        for ce: g.nodes[clone].caller_edges {
                            if !ccd_has_call(g, g.edges[ce].caller) continue;
                            table_set(*a.callsite_to_callee, g.edges[ce].caller, orig);
                        }
                        continue;
                    }
                    prev_assigned: Ccd_Func_Info;
                    caller_assigned := false;
                    for ce: g.nodes[clone].caller_edges {
                        found, fc := table_find(*a.callsite_to_callee, g.edges[ce].caller);
                        if found { prev_assigned = fc; caller_assigned = true; break; }
                    }
                    clone_no := cast(u32) infos.count;
                    new_fc, new_map := ccd_clone_function_for_callsite(orig, calls, clone_no);
                    fcl: Ccd_Func_Clone; fcl.fc = new_fc; fcl.call_map = new_map;
                    array_add(*infos, fcl);
                    changed = true;
                    if !caller_assigned {
                        assign(g, *f2n, *infos, node, new_fc, call, clone);
                        for ce: g.nodes[clone].caller_edges {
                            if !ccd_has_call(g, g.edges[ce].caller) continue;
                            table_set(*a.callsite_to_callee, g.edges[ce].caller, new_fc);
                        }
                        continue;
                    }
                    callers := ccd_list_copy(g.nodes[clone].caller_edges);
                    for ce: callers {
                        if ccd_edge_removed(g, ce) continue;
                        caller := g.edges[ce].caller;
                        if !ccd_has_call(g, caller) continue;
                        found, fc := table_find(*a.callsite_to_callee, caller);
                        if !found || !ccd_fi_eq(fc, prev_assigned) continue;
                        table_set(*a.callsite_to_callee, caller, new_fc);
                        callee_edges := ccd_list_copy(g.nodes[caller].callee_edges);
                        for cee: callee_edges {
                            if ccd_edge_removed(g, cee) continue;
                            callee := g.edges[cee].callee;
                            if callee == clone || !ccd_has_call(g, callee) continue;
                            if callee == g.edges[cee].caller continue;
                            nc := move_and_setup(g, *a, cee);
                            ccd_remove_none_type_callee_edges(g, callee);
                            oc := g.nodes[ccd_orig_node(g, callee)].call;
                            oc.clone_no = 0;
                            cm := *infos[new_fc.clone_no].call_map;
                            // CallMap[OrigCall]: a missing entry (only asserted against) is inserted as a null call
                            call_map_get :: (cm: *Table(u64, Ccd_Call), c: Ccd_Call) -> Ccd_Call {
                                found, r := table_find(cm, ccd_call_key(c));
                                if found return r;
                                table_set(cm, ccd_call_key(c), .{});
                                return .{};
                            }
                            g.nodes[nc].call = call_map_get(cm, oc);
                            for * m: g.nodes[nc].matching {
                                om := m.*; om.clone_no = 0;
                                m.* = call_map_get(cm, om);
                            }
                        }
                    }
                }

                find_first_avail :: (infos: [] Ccd_Func_Clone, f2n: *Table(u64, s32)) -> Ccd_Func_Info {
                    for infos if !table_contains(f2n, ccd_fi_key(it.fc)) return it.fc;
                    fatal("memprof-context-disambiguation: no available function clone for a callsite clone (LLVM: unreachable)");
                    return .{};
                }
                f2new: Table(u64, s32); f2new.allocator = temp;
                assigned: Ccd_Func_Info;
                callers := ccd_list_copy(g.nodes[clone].caller_edges);
                for e: callers {
                    if ccd_edge_removed(g, e) continue;
                    caller := g.edges[e].caller;
                    if !ccd_has_call(g, caller) continue;
                    found, fcc := table_find(*a.callsite_to_callee, caller);
                    if found {
                        f1, cur := table_find(*f2n, ccd_fi_key(fcc));
                        if (f1 && cur != clone) || (assigned.func != NONE && !ccd_fi_eq(assigned, fcc)) {
                            f2, nc := table_find(*f2new, ccd_fi_key(fcc));
                            if f2 {
                                ccd_move_edge_to_existing_callee_clone(g, e, nc, false);
                                ccd_remove_none_type_callee_edges(g, nc);
                            } else {
                                nc2 := move_and_setup(g, *a, e);
                                table_set(*f2new, ccd_fi_key(fcc), nc2);
                                array_add(*worklist, nc2);
                            }
                            ccd_remove_none_type_callee_edges(g, clone);
                            continue;
                        }
                        if assigned.func == NONE {
                            assigned = fcc;
                            assign(g, *f2n, *infos, node, fcc, call, clone);
                        }
                    } else {
                        if assigned.func == NONE {
                            assigned = find_first_avail(infos, *f2n);
                            assign(g, *f2n, *infos, node, assigned, call, clone);
                        }
                        table_set(*a.callsite_to_callee, caller, assigned);
                    }
                }
                if assigned.func == NONE {
                    assigned = find_first_avail(infos, *f2n);
                    assign(g, *f2n, *infos, node, assigned, call, clone);
                }
            }
        }

        if infos.count < 2 continue;
        for call: calls {
            node := ccd_get_node_for_inst(g, call);
            if node == CCD_NO || !ccd_has_call(g, node) || ccd_node_empty_context_ids(g, node) continue;
            if g.nodes[node].clones.count + 1 >= infos.count continue;
            clone_nos: [..] u32; clone_nos.allocator = temp;
            for c: g.nodes[node].clones array_add(*clone_nos, g.nodes[c].call.clone_no);
            i: u32 = 0;
            for * fcl: infos {
                i += 1;
                if i == 1 continue;
                skip := false;
                for clone_nos if it == i { skip = true; break; }
                if skip continue;
                lst := table_find_pointer(*a.unassigned, node);
                if !lst { empty: [..] Ccd_Unassigned; empty.allocator = temp; lst = table_set(*a.unassigned, node, empty); }
                pos := 0;
                while pos < lst.count && lst.*[pos].clone_no < i pos += 1;
                if pos == lst.count || lst.*[pos].clone_no != i {
                    u: Ccd_Unassigned; u.clone_no = i; u.calls.allocator = temp;
                    array_insert_at(lst, u, pos);
                }
                vec := *lst.*[pos].calls;
                f1, cc := table_find(*fcl.call_map, ccd_call_key(call));
                if f1 array_add(vec, cc);
                for m: g.nodes[node].matching {
                    f2, mc := table_find(*fcl.call_map, ccd_call_key(m));
                    if f2 array_add(vec, mc);
                }
            }
        }
    }

    visited: Table(s32, bool); visited.allocator = temp;
    for n: g.alloc_map.nodes ccd_update_calls(g, *a, n, *visited);
    return changed;
}

ccd_update_calls :: (g: *Ccd, a: *Ccd_Assign, n: s32, visited: *Table(s32, bool)) {
    if table_contains(visited, n) return;
    table_set(visited, n, true);
    k := 0;
    while k < g.nodes[n].clones.count { ccd_update_calls(g, a, g.nodes[n].clones[k], visited); k += 1; }
    k = 0;
    while k < g.nodes[n].caller_edges.count { ccd_update_calls(g, a, g.edges[g.nodes[n].caller_edges[k]].caller, visited); k += 1; }
    if !ccd_has_call(g, n) || ccd_node_empty_context_ids(g, n) return;
    both := MPI_COLD | MPI_NOT_COLD;
    if g.nodes[n].is_alloc {
        at := ccd_alloc_type_to_use(g.nodes[n].alloc_types);
        if g.nodes[n].alloc_types == both && mpi_cl.min_cloned_cold_byte_percent < 100 && g.num_ctx_sizes > 0 {
            total_cold: u64 = 0;
            total: u64 = 0;
            ids := ccd_node_context_ids(g, n);
            for id: dm32_keys(*ids) {
                if !g.ctx_has_sizes[id] continue;
                for g.ctx_sizes[id] {
                    total += it.total_size;
                    if g.ctx_alloc_type[id] == MPI_COLD total_cold += it.total_size;
                }
            }
            if total_cold * 100 >= total * mpi_cl.min_cloned_cold_byte_percent at = MPI_COLD;
        }
        ccd_update_allocation_call(g.nodes[n].call, at);
        return;
    }
    found, cf := table_find(*a.callsite_to_callee, n);
    if !found return;
    ccd_update_call(g.nodes[n].call, cf);
    for g.nodes[n].matching ccd_update_call(it, cf);
    lst := table_find_pointer(*a.unassigned, n);
    if !lst return;
    clone_nos: [..] u32; clone_nos.allocator = temp;
    for c: g.nodes[n].clones array_add(*clone_nos, g.nodes[c].call.clone_no);
    for u: lst.* {
        skip := false;
        for clone_nos if it == u.clone_no { skip = true; break; }
        if skip continue;
        for u.calls ccd_update_call(it, cf);
    }
}

// ModuleCallsiteContextGraph::updateAllocationCall
ccd_update_allocation_call :: (c: Ccd_Call, at: u8) {
    s := mpi_alloc_type_string(at);
    mpi_remove_any_existing_ambiguous_attribute(c.call);
    mpi_add_memprof_attr(c.call, s);
    if remarks_passed_enabled("memprof-context-disambiguation") {
        r := rem_at_inst(.PASSED, "memprof-context-disambiguation", "MemprofAttribute", c.call);
        rem_nv_value(*r, "AllocationCall", c.call);
        rem_add(*r, " in clone ");
        rem_nv_value(*r, "Caller", inst_fn(c.call));
        rem_add_parts(*r, .[S(" marked with memprof allocation attribute "), NV("Attribute", s)]);
        rem_emit(*r);
    }
}
// ModuleCallsiteContextGraph::getAllocationCallType
ccd_get_allocation_call_type :: (c: Ccd_Call) -> u8 {
    for attr_set_items(attr_list_fn(inst(c.call).attrs)) if it.kind == .STRING_ATTR && it.key == "memprof" {
        return ifx it.val == "cold" then MPI_COLD else MPI_NOT_COLD;
    }
    return MPI_NONE;
}
// ModuleCallsiteContextGraph::updateCall
ccd_update_call :: (c: Ccd_Call, callee: Ccd_Func_Info) {
    if c.call == NONE fatal("memprof-context-disambiguation: updating a null call clone (a callsite missing from a function clone's call map; LLVM dereferences null)");
    cur := ccd_get_callee_func(c.call);
    if cur == NONE fatal("memprof-context-disambiguation: updating a call without a known callee (LLVM dereferences null)");
    if callee.clone_no > 0 call_set_called_function(c.call, callee.func);
    if remarks_passed_enabled("memprof-context-disambiguation") {
        r := rem_at_inst(.PASSED, "memprof-context-disambiguation", "MemprofCall", c.call);
        rem_nv_value(*r, "Call", c.call);
        rem_add(*r, " in clone ");
        rem_nv_value(*r, "Caller", inst_fn(c.call));
        rem_add(*r, " assigned to call function clone ");
        rem_nv_value(*r, "Callee", callee.func);
        rem_emit(*r);
    }
}

// cloneFunctionForCallsite
ccd_clone_function_for_callsite :: (f: Ccd_Func_Info, calls: [] Ccd_Call, clone_no: u32) -> Ccd_Func_Info, Table(u64, Ccd_Call) {
    vm: Value_Map; vmap_init(*vm);
    nf := clone_function(f.func, *vm);
    name := tprint("%.memprof.%", vname(f.func), clone_no);
    set_name(nf, name);
    ccd_update_subprogram_linkage_name(nf, vname(nf));
    cm: Table(u64, Ccd_Call); cm.allocator = temp;
    for calls {
        ni := vmap_lookup(*vm, it.call);
        if ni == NONE fatal("internal: memprof-context-disambiguation: a call missing from CloneFunction's value map");
        table_set(*cm, ccd_call_key(it), .{ni, clone_no});
    }
    if remarks_passed_enabled("memprof-context-disambiguation") {
        r := rem_at_fn(.PASSED, "memprof-context-disambiguation", "MemprofClone", f.func);
        rem_add(*r, "created clone ");
        rem_nv_value(*r, "NewFunction", nf);
        rem_emit(*r);
    }
    return .{nf, clone_no}, cm;
}
// updateSubprogramLinkageName
ccd_update_subprogram_linkage_name :: (nf: Value_Id, name: string) {
    sp := fn_subprogram(nf);
    if sp == NONE return;
    mdn := md_string(name);
    if ir.mds[sp].nops <= 6 fatal("internal: memprof-context-disambiguation: a DISubprogram with too few operands");
    if !ir.mds[sp].distinct fatal("memprof-context-disambiguation: renaming a uniqued DISubprogram is not supported");
    ir.md_ops[ir.mds[sp].ops + 3] = mdn;
    decl := md_op(sp, 6);
    if decl == NONE return;
    r := ir.mds[decl];
    ops := NewArray(r.nops, Md_Id,, temp);
    for k: 0..cast(s64) r.nops - 1 ops[k] = ir.md_ops[r.ops + k];
    ops[3] = mdn;
    ints := NewArray(r.nints, u64,, temp);
    for k: 0..cast(s64) r.nints - 1 ints[k] = ir.md_ints[r.ints + k];
    nd := di_get(.SUBPROGRAM, false, ops, ints);
    ir.md_ops[ir.mds[sp].ops + 6] = nd;
}

// ---------------------------------------------------------------- printing (-memprof-dump-ccg, -memprof-report-hinted-sizes)

// The node and edge addresses LLVM prints are heap pointers; we print stand-ins derived from the row numbers
// (stderr only, never compared).
ccd_fake_node_ptr :: (n: s32) -> string { return tprint("0x%", formatInt(0x1000_0000 + cast(s64) n * 0x100, base = 16)); }

ccd_call_string :: (c: Ccd_Call) -> string {
    if c.call == NONE return "null Call";
    return tprint("%\t(clone %)", inst_to_string(c.call), c.clone_no);
}
ccd_sorted_ids :: (ids: *Dm32) -> string {
    keys := dm32_keys(ids);
    quick_sort(keys, (a: u32, b: u32) -> s64 { return cast(s64) a - cast(s64) b; });
    sb: String_Builder; sb.allocator = temp;
    for keys print_to_builder(*sb, " %", it);
    return builder_to_string(*sb,, temp);
}
ccd_edge_string :: (g: *Ccd, e: s32) -> string {
    ed := *g.edges[e];
    return tprint("Edge from Callee % to Caller: %% AllocTypes: % ContextIds:%",
        ifx ed.callee == CCD_NO then "0x0" else ccd_fake_node_ptr(ed.callee),
        ifx ed.caller == CCD_NO then "0x0" else ccd_fake_node_ptr(ed.caller),
        ifx ed.is_backedge then " (BE)" else "", ccd_alloc_type_string(ed.alloc_types), ccd_sorted_ids(*ed.ids));
}
ccd_print :: (g: *Ccd) {
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "Callsite Context Graph:\n");
    for nd, n: g.nodes {
        ni := cast(s32) n;
        if ccd_node_removed(g, ni) continue;
        print_to_builder(*sb, "Node %\n\t%", ccd_fake_node_ptr(ni), ccd_call_string(nd.call));
        if nd.recursive append(*sb, " (recursive)");
        append(*sb, "\n");
        if nd.matching.count {
            append(*sb, "\tMatchingCalls:\n");
            for nd.matching print_to_builder(*sb, "\t%\n", ccd_call_string(it));
        }
        print_to_builder(*sb, "\tNodeId: %\n", ccd_node_id(ni));
        print_to_builder(*sb, "\tAllocTypes: %\n", ccd_alloc_type_string(nd.alloc_types));
        ids := ccd_node_context_ids(g, ni);
        print_to_builder(*sb, "\tContextIds:%\n", ccd_sorted_ids(*ids));
        append(*sb, "\tCalleeEdges:\n");
        for nd.callee_edges print_to_builder(*sb, "\t\t% (Callee NodeId: %)\n", ccd_edge_string(g, it), ccd_node_id(g.edges[it].callee));
        append(*sb, "\tCallerEdges:\n");
        for nd.caller_edges print_to_builder(*sb, "\t\t% (Caller NodeId: %)\n", ccd_edge_string(g, it), ccd_node_id(g.edges[it].caller));
        if nd.clones.count {
            append(*sb, "\tClones: ");
            for nd.clones {
                if it_index > 0 append(*sb, ", ");
                print_to_builder(*sb, "% NodeId: %", ccd_fake_node_ptr(it), ccd_node_id(it));
            }
            append(*sb, "\n");
        } else if nd.clone_of != CCD_NO {
            print_to_builder(*sb, "\tClone of % NodeId: %\n", ccd_fake_node_ptr(nd.clone_of), ccd_node_id(nd.clone_of));
        }
        append(*sb, "\n");
    }
    print_to_stderr("%", builder_to_string(*sb,, temp));
}

// printTotalSizes (only with -memprof-report-hinted-sizes for regular LTO)
ccd_print_total_sizes :: (g: *Ccd) {
    sb: String_Builder; sb.allocator = temp;
    for nd, n: g.nodes {
        ni := cast(s32) n;
        if ccd_node_removed(g, ni) continue;
        if !nd.is_alloc continue;
        ids := ccd_node_context_ids(g, ni);
        from_call := ccd_get_allocation_call_type(nd.call);
        keys := dm32_keys(*ids);
        quick_sort(keys, (a: u32, b: u32) -> s64 { return cast(s64) a - cast(s64) b; });
        for id: keys {
            t := g.ctx_alloc_type[id];
            suffix := "";
            if ccd_alloc_type_to_use(nd.alloc_types) != from_call
                suffix = tprint(" marked % due to cold byte percent", ccd_alloc_type_string(from_call));
            if g.ctx_has_sizes[id] {
                for info: g.ctx_sizes[id]
                    print_to_builder(*sb, "MemProf hinting: % full allocation context % with total size % is % after cloning% (internal context id %)\n",
                        ccd_alloc_type_string(t), info.full_stack_id, info.total_size, ccd_alloc_type_string(nd.alloc_types), suffix, id);
            } else {
                print_to_builder(*sb, "MemProf hinting: % context is % after cloning% (internal context id %)\n",
                    ccd_alloc_type_string(t), ccd_alloc_type_string(nd.alloc_types), suffix, id);
            }
        }
    }
    print_to_stderr("%", builder_to_string(*sb,, temp));
}

// ---------------------------------------------------------------- the pass

// ModuleCallsiteContextGraph::ModuleCallsiteContextGraph
ccd_build :: (g: *Ccd) {
    g.important = ccd_set_empty();
    ccd_set_ctx_alloc_type(g, 0, 0);
    top_n: [..] Ccd_Top_N; top_n.allocator = temp;
    memprof_k := md_fixed("memprof");
    callsite_k := md_fixed("callsite");
    for f: ir.m_functions {
        calls: [..] Ccd_Call;
        for bb: fn_blocks(f) for i: block_insts(bb) {
            if !is_call_base(i) continue;
            mp := get_metadata(i, memprof_k);
            if mp != NONE {
                array_add(*calls, .{i, 0});
                // addAllocNode
                an := ccd_new_node(g, true, f, .{i, 0});
                ccd_map_set(*g.alloc_map, .{i, 0}, an);
                g.nodes[an].orig_id = g.last_context_id;
                cs_md := get_metadata(i, callsite_k);
                if cs_md == NONE fatal("memprof-context-disambiguation: an allocation with !memprof but no !callsite (LLVM asserts)");
                callsite := ccd_call_stack(cs_md);
                for k: 0..cast(s64) ir.mds[mp].nops - 1 {
                    mib := md_op(mp, cast(u32) k);
                    sizes: [..] Ccd_Ctx_Size; sizes.allocator = temp;
                    if ir.mds[mib].nops > 2 {
                        for j: 2..cast(s64) ir.mds[mib].nops - 1 {
                            pair := md_op(mib, cast(u32) j);
                            array_add(*sizes, .{mpi_md_zext(md_op(pair, 0)), mpi_md_zext(md_op(pair, 1))});
                        }
                    }
                    stack := ccd_call_stack(mpi_mib_stack_node(mib));
                    ccd_add_stack_nodes_for_mib(g, an, stack, callsite.count, mpi_mib_alloc_type(mib), sizes, *top_n);
                }
                set_metadata(i, memprof_k, NONE);
                set_metadata(i, callsite_k, NONE);
            } else if get_metadata(i, callsite_k) != NONE {
                array_add(*calls, .{i, 0});
            }
        }
        if calls.count {
            found, idx := table_find(*g.func_index, f);
            if found g.func_calls[idx].calls = calls;
            else { fc: Ccd_Func_Calls; fc.func = f; fc.calls = calls; table_set(*g.func_index, f, g.func_calls.count); array_add(*g.func_calls, fc); }
        }
    }
    if ccd_cl.dump_ccg { print_to_stderr("CCG before updating call stack chains:\n"); ccd_print(g); }
    ccd_update_stack_nodes(g);
    ccd_handle_callsites_with_multiple_targets(g);
    ccd_mark_backedges(g);
    for * fc: g.func_calls for c: fc.calls set_metadata(c.call, callsite_k, NONE);
}

memprof_context_disambiguation_run :: () -> Preserved {
    if ccd_cl.dot_options_given || ccd_cl.export_to_dot
        fatal("memprof-context-disambiguation: the dot graph export (-memprof-export-to-dot, -memprof-dot-*) is not supported (its node ids are heap addresses)");
    if ccd_cl.import_summary.count {
        // The MemProfContextDisambiguation constructor: a file that is not a bitcode summary is reported and the
        // pass runs without an import summary (the regular LTO path)
        err := summary_file_load_error(ccd_cl.import_summary);
        if err.count == 0 fatal("memprof-context-disambiguation: the ThinLTO backend (-memprof-import-summary with a bitcode summary) is not supported");
        if err == "No such file or directory" print_to_stderr("Error loading file '%': %\n", ccd_cl.import_summary, err);
        else print_to_stderr("Error parsing file '%': %\n", ccd_cl.import_summary, err);
    }
    if !ccd_cl.supports_hot_cold_new return PRESERVE_ALL;
    g: Ccd;
    g.func_index.allocator = temp;
    g.stack_node.allocator = temp;
    ccd_build(*g);
    // process
    if ccd_cl.dump_ccg { print_to_stderr("CCG before cloning:\n"); ccd_print(*g); }
    ccd_identify_clones_all(*g);
    if ccd_cl.dump_ccg { print_to_stderr("CCG after cloning:\n"); ccd_print(*g); }
    changed := ccd_assign_functions(*g);
    if ccd_cl.dump_ccg { print_to_stderr("CCG after assigning function clones:\n"); ccd_print(*g); }
    if mpi_cl.report_hinted_sizes ccd_print_total_sizes(*g);
    if g.func_calls.count printer_note_ir_changed();   // the !memprof / !callsite metadata is gone
    if !changed return PRESERVE_ALL;
    return PRESERVE_NONE;
}
