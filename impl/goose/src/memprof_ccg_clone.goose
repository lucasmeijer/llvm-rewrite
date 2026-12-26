// memprof-context-disambiguation, part 4: edge moves and cloning (llvm/lib/Transforms/IPO/
// MemProfContextDisambiguation.cpp: moveEdgeToNewCalleeClone, moveEdgeToExistingCalleeClone,
// moveCalleeEdgeToNewCaller, markBackedges, recursivelyRemoveNoneTypeCalleeEdges, identifyClones,
// allocTypesMatch, allocTypesMatchClone).
import std;
import ir;
import flags;
import scev;
import llvm_densemap;
import memprof_ccg;

// moveEdgeToExistingCalleeClone(Edge, NewCallee, NewClone, ContextIdsToMove); ids_in < 0 = {}
fn cg_move_edge_to_existing_callee_clone(e: i32, new_callee: i32, new_clone: bool, ids_in: i32) {
    if cg_edge_removed(e) { fatal("memprof-context-disambiguation: moving an edge that was removed from the graph (LLVM dereferences null)"); }
    let recursive_edge = cg_edges[e].callee == cg_edges[e].caller;
    let old_callee = cg_edges[e].callee;
    let existing = cg_find_edge_from_caller(new_callee, cg_edges[e].caller);
    var to_move = if ids_in >= 0 { ldm_copy(ids_in) } else { ccs_new() };
    if ccs_n(to_move) == 0 { ldm_assign(to_move, cg_edges[e].ids); }
    if ccs_n(cg_edges[e].ids) == ccs_n(to_move) {
        cg_nodes[new_callee].at |= cg_edges[e].at;
        if existing >= 0 {
            ccs_insert_range(cg_edges[existing].ids, to_move);
            cg_edges[existing].at |= cg_edges[e].at;
            cg_remove_edge(e);
        } else {
            cg_edges[e].callee = new_callee;
            cgl_push(cg_nodes[new_callee].caller, e as i64);
            cgl_erase_val(cg_nodes[old_callee].caller, e as i64);
        }
    } else {
        let cat = cg_compute_at(to_move);
        if existing >= 0 {
            ccs_insert_range(cg_edges[existing].ids, to_move);
            cg_edges[existing].at |= cat;
        } else {
            let ne = cg_new_edge(new_callee, cg_edges[e].caller, cat, ldm_copy(to_move));
            cgl_push(cg_nodes[cg_edges[e].caller].callee, ne as i64);
            cgl_push(cg_nodes[new_callee].caller, ne as i64);
        }
        cg_nodes[new_callee].at |= cat;
        ccs_subtract(cg_edges[e].ids, to_move);
        cg_edges[e].at = cg_compute_at(cg_edges[e].ids);
    }
    var k: i64 = 0;
    while k < cgl_n(cg_nodes[old_callee].callee) {
        let oce = cg_ne(cg_nodes[old_callee].callee, k);
        k++;
        var callee_to_use = cg_edges[oce].callee;
        if callee_to_use == old_callee {
            if recursive_edge { continue; }
            callee_to_use = new_callee;
        }
        let mv = ccs_intersection(cg_edges[oce].ids, to_move);
        ccs_subtract(cg_edges[oce].ids, mv);
        cg_edges[oce].at = cg_compute_at(cg_edges[oce].ids);
        if !new_clone {
            let nce = cg_find_edge_from_callee(new_callee, callee_to_use);
            if nce >= 0 {
                ccs_insert_range(cg_edges[nce].ids, mv);
                cg_edges[nce].at |= cg_compute_at(mv);
                continue;
            }
        }
        let ne = cg_new_edge(callee_to_use, new_callee, cg_compute_at(mv), mv);
        cgl_push(cg_nodes[new_callee].callee, ne as i64);
        cgl_push(cg_nodes[callee_to_use].caller, ne as i64);
    }
    cg_nodes[old_callee].at = cg_node_compute_at(old_callee);
}

// moveEdgeToNewCalleeClone(Edge, ContextIdsToMove)
fn cg_move_edge_to_new_callee_clone(e: i32, ids_in: i32) -> i32 {
    let n = cg_edges[e].callee;
    let clone = cg_new_node(cg_nodes[n].is_alloc, cg_nodes[n].func, cg_nodes[n].call);
    cg_add_clone(n, clone);
    cgl_assign(cg_nodes[clone].matching, cg_nodes[n].matching);
    cg_move_edge_to_existing_callee_clone(e, clone, true, ids_in);
    return clone;
}

// moveCalleeEdgeToNewCaller(Edge, NewCaller)
fn cg_move_callee_edge_to_new_caller(e: i32, new_caller: i32) {
    let old_callee = cg_edges[e].callee;
    var new_callee = old_callee;
    let rec = cg_edges[e].caller == cg_edges[e].callee;
    if rec { new_callee = new_caller; }
    let old_caller = cg_edges[e].caller;
    cgl_erase_val(cg_nodes[old_caller].callee, e as i64);
    let existing = cg_find_edge_from_callee(new_caller, new_callee);
    if existing >= 0 {
        ccs_insert_range(cg_edges[existing].ids, cg_edges[e].ids);
        cg_edges[existing].at |= cg_edges[e].at;
        ldm_clear(cg_edges[e].ids);
        cg_edges[e].at = CG_NONE;
        cgl_erase_val(cg_nodes[old_callee].caller, e as i64);
    } else {
        cg_edges[e].caller = new_caller;
        cgl_push(cg_nodes[new_caller].callee, e as i64);
        if rec {
            cg_edges[e].callee = new_callee;
            cgl_push(cg_nodes[new_callee].caller, e as i64);
            cgl_erase_val(cg_nodes[old_callee].caller, e as i64);
        }
    }
    cg_nodes[new_caller].at |= cg_edges[e].at;
    if !rec {
        var k: i64 = 0;
        while k < cgl_n(cg_nodes[old_caller].caller) {
            let oce = cg_ne(cg_nodes[old_caller].caller, k);
            k++;
            let occ = cg_edges[oce].caller;
            let mv = ccs_intersection(cg_edges[oce].ids, cg_edges[e].ids);
            if old_caller == occ { continue; }
            ccs_subtract(cg_edges[oce].ids, mv);
            cg_edges[oce].at = cg_compute_at(cg_edges[oce].ids);
            let ece = cg_find_edge_from_caller(new_caller, occ);
            if ece >= 0 {
                ccs_insert_range(cg_edges[ece].ids, mv);
                cg_edges[ece].at |= cg_compute_at(mv);
                continue;
            }
            let ne = cg_new_edge(new_caller, occ, cg_compute_at(mv), mv);
            cgl_push(cg_nodes[new_caller].caller, ne as i64);
            cgl_push(cg_nodes[occ].callee, ne as i64);
        }
    }
    cg_nodes[old_caller].at = cg_node_compute_at(old_caller);
}

// markBackedges
var cg_mb_vis: i64 = 0;
var cg_mb_stk: i64 = 0;
recursive fn cg_mark_backedges_rec(n: i32) {
    cg_nodes[n].vis = cg_mb_vis;
    var k: i64 = 0;
    while k < cgl_n(cg_nodes[n].callee) {
        let ce = cg_ne(cg_nodes[n].callee, k);
        k++;
        let callee = cg_edges[ce].callee;
        if cg_nodes[callee].vis == cg_mb_vis {
            if cg_nodes[callee].stk == cg_mb_stk { cg_edges[ce].be = true; }
            continue;
        }
        cg_nodes[callee].stk = cg_mb_stk;
        cg_mark_backedges_rec(callee);
        cg_nodes[callee].stk = 0;
    }
}
fn cg_mark_backedges() {
    if !cg_clone_recursive_contexts() { return; }
    cg_mb_vis = cg_new_epoch();
    cg_mb_stk = cg_new_epoch();
    for k in cgl_n(cg_nmap.nodes) {
        let n = cg_ne(cg_nmap.nodes, k);
        if cg_node_removed(n) { continue; }
        if cgl_n(cg_nodes[n].caller) != 0 { continue; }
        cg_mark_backedges_rec(n);
    }
}

// recursivelyRemoveNoneTypeCalleeEdges
var cg_rr_vis: i64 = 0;
recursive fn cg_rec_remove_none_type_callee_edges(n: i32) {
    if cg_nodes[n].vis == cg_rr_vis { return; }
    cg_nodes[n].vis = cg_rr_vis;
    cg_remove_none_type_callee_edges(n);
    var k: i64 = 0;
    while k < cgl_n(cg_nodes[n].clones) { cg_rec_remove_none_type_callee_edges(cg_ne(cg_nodes[n].clones, k)); k++; }
    let base = cg_stk_push_list(cg_nodes[n].caller);
    let end = cg_stk.len;
    var q = base;
    while q < end {
        let e = cg_stk[q] as i32;
        q++;
        if cg_edge_removed(e) { continue; }
        cg_rec_remove_none_type_callee_edges(cg_edges[e].caller);
    }
    cg_stk_release(base);
}

// allocTypesMatch(InAllocTypes = cg_stk[at_base..], Node's callee edges)
fn cg_alloc_types_match(at_base: i64, n: i32) -> bool {
    let l = cg_nodes[n].callee;
    for i in cgl_n(l) {
        let t = cg_stk[at_base + i] as u8;
        let r = cg_edges[cg_ne(l, i)].at;
        if t == CG_NONE || r == CG_NONE { continue; }
        if cg_at_to_use(t) != cg_at_to_use(r) { return false; }
    }
    return true;
}
// allocTypesMatchClone
fn cg_alloc_types_match_clone(at_base: i64, clone: i32) -> bool {
    let n = cg_nodes[clone].clone_of;
    let cl = cg_nodes[clone].callee;
    let nl = cg_nodes[n].callee;
    for i in cgl_n(nl) {
        let callee = cg_edges[cg_ne(nl, i)].callee;
        var found = false;
        var at: u8 = 0;
        for j in cgl_n(cl) { let e = cg_ne(cl, j); if cg_edges[e].callee == callee { found = true; at = cg_edges[e].at; } }
        if !found { continue; }
        let t = cg_stk[at_base + i] as u8;
        if t == CG_NONE || at == CG_NONE { continue; }
        if cg_at_to_use(at) != cg_at_to_use(t) { return false; }
    }
    return true;
}
fn cg_push_callee_ats(n: i32, ctx: i32) {
    let l = cg_nodes[n].callee;
    for i in cgl_n(l) { cg_stk.push(cg_intersect_at(cg_edges[cg_ne(l, i)].ids, ctx) as i64); }
}

var cg_ic_vis: i64 = 0;
let CG_PRIO: u32[4] = [3, 4, 1, 2];
fn cg_caller_less(a: i32, b: i32) -> bool {
    if ccs_n(cg_edges[a].ids) == 0 { return false; }
    if ccs_n(cg_edges[b].ids) == 0 { return true; }
    if cg_edges[a].at == cg_edges[b].at { return ccs_first(cg_edges[a].ids) < ccs_first(cg_edges[b].ids); }
    return CG_PRIO[cg_edges[a].at as i64] < CG_PRIO[cg_edges[b].at as i64];
}
fn cg_sort_caller_edges(n: i32) {
    let l = cg_nodes[n].caller;
    for i in 1..cgl_n(l) {
        let x = cgl_at(l, i);
        var j = i;
        while j > 0 && cg_caller_less(x as i32, cgl_at(l, j - 1) as i32) { cgl_set(l, j, cgl_at(l, j - 1)); j--; }
        cgl_set(l, j, x);
    }
}
fn cg_recursive_ids(n: i32) -> i32 {
    let rec = ccs_new();
    if cg_allow_recursive_callsites() && !cg_allow_recursive_contexts() {
        let all = ccs_new();
        let l = cg_nodes[n].caller;
        for k in cgl_n(l) {
            let ids = cg_edges[cg_ne(l, k)].ids;
            ccs_reserve(all, ccs_n(ids));
            var p = ldm_first(ids);
            while p >= 0 { let id = ldm_key_at(p); if !ccs_insert(all, id) { ccs_insert(rec, id); } p = ldm_next(ids, p); }
        }
    }
    return rec;
}

// identifyClones(Node, Visited, AllocContextIds)
recursive fn cg_identify_clones(n: i32, alloc_ids: i32) {
    if !cg_has_call(n) { return; }
    if cg_single_at(cg_nodes[n].at) { return; }
    cg_nodes[n].vis = cg_ic_vis;
    let b0 = cg_stk_push_list(cg_nodes[n].caller);
    let e0 = cg_stk.len;
    var q = b0;
    while q < e0 {
        let e = cg_stk[q] as i32;
        q++;
        if cg_edge_removed(e) { continue; }
        if cg_edges[e].be { continue; }
        let c = cg_edges[e].caller;
        if cg_nodes[c].vis != cg_ic_vis && cg_nodes[c].clone_of < 0 { cg_identify_clones(c, alloc_ids); }
    }
    cg_stk_release(b0);
    if cg_single_at(cg_nodes[n].at) || cgl_n(cg_nodes[n].caller) <= 1 { return; }
    cg_sort_caller_edges(n);
    let rec = cg_recursive_ids(n);
    let base = cg_stk_push_list(cg_nodes[n].caller);
    let end = cg_stk.len;
    var i = base;
    while i < end {
        var ce = cg_stk[i] as i32;
        let slot = i;
        i++;
        if cg_edge_removed(ce) { continue; }
        if cg_single_at(cg_nodes[n].at) || cgl_n(cg_nodes[n].caller) <= 1 { break; }
        if !cg_has_call(cg_edges[ce].caller) { continue; }
        var ctx = ccs_intersection(cg_edges[ce].ids, alloc_ids);
        if ccs_n(rec) != 0 { ctx = ccs_difference(ctx, rec); }
        if ccs_n(ctx) == 0 { continue; }
        var cat = cg_compute_at(ctx);
        let atb = cg_stk.len;
        cg_push_callee_ats(n, ctx);
        if !cg_edges[ce].be && cg_at_to_use(cat) == cg_at_to_use(cg_nodes[n].at) && cg_alloc_types_match(atb, n) {
            cg_stk_release(atb);
            continue;
        }
        let caller0 = cg_edges[ce].caller;
        if cg_edges[ce].be && cg_nodes[caller0].clone_of < 0 && cg_nodes[caller0].vis != cg_ic_vis {
            let orig_count = ccs_n(cg_edges[ce].ids);
            cg_stk_release(atb);
            cg_identify_clones(caller0, ctx);
            if cg_edge_removed(ce) { fatal("memprof-context-disambiguation: a back edge removed while cloning its caller (LLVM dereferences null)"); }
            cg_remove_none_type_callee_edges(cg_edges[ce].caller);
            var updated = false;
            if orig_count > ccs_n(cg_edges[ce].ids) {
                let cl = cg_nodes[n].caller;
                for k in cgl_n(cl) {
                    let e2 = cg_ne(cl, k);
                    if cg_nodes[cg_edges[e2].caller].clone_of != cg_edges[ce].caller { continue; }
                    let nw = ccs_intersection(ctx, cg_edges[e2].ids);
                    if ccs_n(nw) == 0 { continue; }
                    var contained = false;
                    for z in base..end { if cg_stk[z] == (e2 as i64) { contained = true; } }
                    if contained { continue; }
                    ctx = nw;
                    ce = e2;
                    cg_stk[slot] = e2 as i64;   // CallerEdge is a reference into the copied vector
                    updated = true;
                    break;
                }
            }
            if cg_edge_removed(ce) { continue; }
            if !updated {
                ctx = ccs_intersection(ctx, cg_edges[ce].ids);
                if ccs_n(ctx) == 0 { continue; }
            }
            cat = cg_compute_at(ctx);
            cg_push_callee_ats(n, ctx);
        }
        var clone: i32 = -1;
        let cls = cg_nodes[n].clones;
        for k in cgl_n(cls) {
            let cur = cg_ne(cls, k);
            if cg_at_to_use(cg_nodes[cur].at) != cg_at_to_use(cat) { continue; }
            let both = cg_single_at(cg_nodes[cur].at) && cg_single_at(cat);
            if both || cg_alloc_types_match_clone(atb, cur) { clone = cur; break; }
        }
        if clone >= 0 { cg_move_edge_to_existing_callee_clone(ce, clone, false, ctx); }
        else { cg_move_edge_to_new_callee_clone(ce, ctx); }
        cg_stk_release(atb);
    }
    cg_stk_release(base);
}

// identifyClones()
fn cg_identify_clones_all() {
    for k in cgl_n(cg_amap.nodes) {
        let n = cg_ne(cg_amap.nodes, k);
        cg_ic_vis = cg_new_epoch();
        cg_identify_clones(n, cg_node_ids(n));
    }
    cg_rr_vis = cg_new_epoch();
    for k in cgl_n(cg_amap.nodes) { cg_rec_remove_none_type_callee_edges(cg_ne(cg_amap.nodes, k)); }
}
