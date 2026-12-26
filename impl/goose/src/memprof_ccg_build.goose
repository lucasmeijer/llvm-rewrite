// memprof-context-disambiguation, part 2: building the graph and matching the callsites onto it
// (llvm/lib/Transforms/IPO/MemProfContextDisambiguation.cpp: the ModuleCallsiteContextGraph constructor,
// addAllocNode, addStackNodesForMIB, updateStackNodes, duplicateContextIds, propagateDuplicateContextIds,
// connectNewNode, assignStackNodesPostOrder, recordStackNode, fixupImportantContexts,
// getStackIdsWithContextNodesForCall, getLastStackId).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import scev;
import llvm_densemap;
import inline_function;
import memprof_ccg;

// ---------------------------------------------------------------------------------------------
// addStackNodesForMIB

// stack: a list of the MIB's stack ids; skip: the !callsite context's length (beginAfterSharedPrefix)
fn cg_add_stack_nodes_for_mib(an: i32, stack: i32, skip: i64, at0: u8, csi: i32) {
    var at = at0;
    if at == CG_HOT { at = CG_NOTCOLD; }
    cg_last_ctx++;
    let id = cg_last_ctx;
    cg_set_ctx_at(id, at);
    var important = false;
    if cgl_n(csi) > 0 {
        if cg_ctx_csi[id as i64] < 0 { cg_ctx_csi[id as i64] = cgl_new(); cg_num_csi++; }
        let entry = cg_ctx_csi[id as i64];
        if at == CG_COLD && cg_top_n() > 0 {
            var total: u64 = 0;
            var k: i64 = 0;
            while k < cgl_n(csi) { total += cgl_at(csi, k + 1) as! u64; k += 2; }
            let nt = cgl_n(cg_topn) / 2;
            if nt < cg_top_n() || total > (cgl_at(cg_topn, 0) as! u64) {
                if nt == cg_top_n() {
                    let rm = cgl_at(cg_topn, 1) as u32;
                    cgl_erase_at(cg_topn, 0);
                    cgl_erase_at(cg_topn, 0);
                    ldm_erase(cg_imp, rm);
                }
                // TotalSizeToContextIdTopNCold[TotalCold] = LastContextId
                var pos: i64 = 0;
                while pos < cgl_n(cg_topn) && (cgl_at(cg_topn, pos) as! u64) < total { pos += 2; }
                if pos < cgl_n(cg_topn) && (cgl_at(cg_topn, pos) as! u64) == total { cgl_set(cg_topn, pos + 1, id as i64); }
                else { cgl_insert_at(cg_topn, pos, total as! i64); cgl_insert_at(cg_topn, pos + 1, id as i64); }
                important = true;
            }
        }
        // Entry.insert(Entry.begin(), ...)
        var k2: i64 = 0;
        while k2 < cgl_n(csi) { cgl_insert_at(entry, k2, cgl_at(csi, k2)); k2++; }
    }
    cg_nodes[an].at |= at;
    var prev = an;
    var seen: u64[>..<] = [];
    var k = skip;
    if k > cgl_n(stack) { k = cgl_n(stack); }
    while k < cgl_n(stack) {
        let sid = cgl_at(stack, k) as! u64;
        if important { let ir = cg_imp_entry(id); cgl_push(cg_imp_rows[ir].stack_ids, sid as! i64); }
        var sn = cg_node_for_stack_id(sid);
        if sn < 0 {
            sn = cg_new_node(false, -1, 0);
            hm_put(cg_stack_node, cg_sid_key(sid), sn as i64);
            cg_nodes[sn].orig = sid;
        }
        if !cg_allow_recursive_callsites() {
            var dup = false;
            for x in seen { if x == sid { dup = true; } }
            if dup { cg_nodes[sn].recur = true; } else { seen.push(sid); }
        }
        cg_nodes[sn].at |= at;
        cg_add_or_update_caller_edge(prev, sn, at, id);
        prev = sn;
        k++;
    }
}

// The ModuleCallsiteContextGraph constructor up to updateStackNodes (the caller runs the rest)
fn cg_build_from_module(m: i32) {
    cg_topn = cgl_new();
    var f = modules[m].first_func;
    while f >= 0 {
        let calls = cgl_new();
        var bb = func_entry(f);
        while bb >= 0 {
            var i = block_first(bb);
            while i >= 0 {
                if is_callbase(i) {
                    let mp = inst_get_md(i, MDK_MEMPROF);
                    if mp >= 0 {
                        let c = ck(i, 0);
                        cgl_push(calls, c);
                        // addAllocNode
                        let an = cg_new_node(true, f, c);
                        cg_mv_set(cg_amap, c, an);
                        cg_nodes[an].orig = cg_last_ctx as u64;
                        let csmd = inst_get_md(i, MDK_CALLSITE);
                        if csmd < 0 { fatal("memprof-context-disambiguation: an allocation with !memprof but no !callsite (LLVM asserts)"); }
                        let skip = mds[csmd].nops as i64;
                        for j in mds[mp].nops as i64 {
                            let mib = md_op(mp, j);
                            let csi = cgl_new();
                            if mds[mib].nops > 2 {
                                for q in 2..(mds[mib].nops as i64) {
                                    let pr = md_op(mib, q);
                                    cgl_push(csi, md_cint_u64(md_op(pr, 0)) as! i64);
                                    cgl_push(csi, md_cint_u64(md_op(pr, 1)) as! i64);
                                }
                            }
                            let st = cgl_new();
                            cg_call_stack(md_op(mib, 0), st);
                            cg_add_stack_nodes_for_mib(an, st, skip, mib_alloc_type(mib) as u8, csi);
                        }
                        inst_erase_md(i, MDK_MEMPROF);
                        inst_erase_md(i, MDK_CALLSITE);
                    } else if inst_get_md(i, MDK_CALLSITE) >= 0 {
                        cgl_push(calls, ck(i, 0));
                    }
                }
                i = inst_next(i);
            }
            bb = block_next(bb);
        }
        if cgl_n(calls) > 0 { cgl_assign(cg_func_calls(f), calls); }
        f = globs[glob_of(f)].next;
    }
}

// ---------------------------------------------------------------------------------------------
// StackIdToMatchingCalls: DenseMap<uint64_t, std::vector<CallContextInfo>> in LLVM's bucket order
// (hash: mix(Val)); inserts only. The value is a list of cg_cci rows.

var cgd_key: u64[>..];
var cgd_val: i32[>..];
var cgd_used: bool[>..];
var cgd_n: i64 = 0;
struct CgCci { call: i32, ids: i32, func: i32, saved: i32 }
var cg_cci: CgCci[>..];

// DenseMapInfo<uint64_t>::getHashValue: (unsigned)densemap::detail::mix(Val) (llvm/include/llvm/ADT/DenseMapInfo.h)
fn cgd_home(k: u64, nb: i64) -> i64 {
    var x = k * 0xbf58476d1ce4e5b9;
    x ^= x >> 31;
    return ((x & 0xFFFFFFFF) as! i64) & (nb - 1);
}
fn cgd_find(k: u64) -> bool, i64 {
    let nb = cgd_key.len;
    if nb == 0 { return false, -1; }
    var b = cgd_home(k, nb);
    loop {
        if !cgd_used[b] { return false, b; }
        if cgd_key[b] == k { return true, b; }
        b = (b + 1) & (nb - 1);
    }
    return false, -1;
}
fn cgd_get(k: u64) -> i32 { let f, b = cgd_find(k); if !f { return -1; } return cgd_val[b]; }
fn cgd_insert(k: u64, v: i32) {
    var f, b = cgd_find(k);
    if f { return; }
    let nb = cgd_key.len;
    if (cgd_n + 1) * 4 >= nb * 3 {
        let nnb = ldm_round_up(nb * 2);
        var ok: u64[>..<] = [];
        var ov: i32[>..<] = [];
        for i in nb { if cgd_used[i] { ok.push(cgd_key[i]); ov.push(cgd_val[i]); } }
        cgd_key.resize(0); cgd_val.resize(0); cgd_used.resize(0);
        cgd_key.resize(nnb, 0); cgd_val.resize(nnb, 0); cgd_used.resize(nnb, false);
        for j in ok.len {
            var t = cgd_home(ok[j], nnb);
            while cgd_used[t] { t = (t + 1) & (nnb - 1); }
            cgd_used[t] = true; cgd_key[t] = ok[j]; cgd_val[t] = ov[j];
        }
        let f2, b2 = cgd_find(k);
        b = b2;
    }
    cgd_used[b] = true; cgd_key[b] = k; cgd_val[b] = v; cgd_n++;
}

// getStackIdsWithContextNodesForCall: the prefix of the !callsite ids that have nodes
fn cg_stack_ids_with_nodes(call: i32) -> i32 {
    let r = cgl_new();
    let m = inst_get_md(call, MDK_CALLSITE);
    if m < 0 { return r; }
    for k in mds[m].nops as i64 {
        let sid = md_cint_u64(md_op(m, k));
        if cg_node_for_stack_id(sid) < 0 { break; }
        cgl_push(r, sid as! i64);
    }
    return r;
}
// getLastStackId
fn cg_last_stack_id(call: i32) -> u64 {
    let m = inst_get_md(call, MDK_CALLSITE);
    return md_cint_u64(md_op(m, (mds[m].nops as i64) - 1));
}

// ---------------------------------------------------------------------------------------------
// duplicateContextIds / propagateDuplicateContextIds

var cg_o2n: i32 = -1;   // OldToNewContextIds: id -> set id
fn cg_duplicate_context_ids(ids: i32) -> i32 {
    let nw = ccs_new();
    var p = ldm_first(ids);
    while p >= 0 {
        let old = ldm_key_at(p);
        cg_last_ctx++;
        let id = cg_last_ctx;
        ccs_insert(nw, id);
        var s = ldm_get(cg_o2n, old, -1);
        if s < 0 { s = ccs_new() as i64; ldm_set(cg_o2n, old, s); }
        ccs_insert(s as i32, id);
        cg_set_ctx_at(id, cg_ctx_at[old as i64]);
        let csi = cg_ctx_csi[old as i64];
        if csi >= 0 { cg_ctx_csi[id as i64] = cgl_copy(csi); cg_num_csi++; }
        p = ldm_next(ids, p);
    }
    return nw;
}
var cg_prop_epoch: i64 = 0;
recursive fn cg_update_callers(n: i32) {
    var k: i64 = 0;
    while k < cgl_n(cg_nodes[n].caller) {
        let e = cg_ne(cg_nodes[n].caller, k);
        k++;
        if cg_edges[e].vis == cg_prop_epoch { continue; }
        cg_edges[e].vis = cg_prop_epoch;
        let next = cg_edges[e].caller;
        let nw = cg_get_new_ids(cg_edges[e].ids);
        if ccs_n(nw) != 0 {
            ccs_insert_range(cg_edges[e].ids, nw);
            cg_update_callers(next);
        }
    }
}
fn cg_get_new_ids(ids: i32) -> i32 {
    let r = ccs_new();
    var p = ldm_first(ids);
    while p >= 0 {
        let s = ldm_get(cg_o2n, ldm_key_at(p), -1);
        if s >= 0 { ccs_insert_range(r, s as i32); }
        p = ldm_next(ids, p);
    }
    return r;
}
fn cg_propagate_duplicate_context_ids() {
    cg_prop_epoch = cg_new_epoch();
    for k in cgl_n(cg_amap.nodes) { cg_update_callers(cg_ne(cg_amap.nodes, k)); }
}

// connectNewNode(NewNode, OrigNode, TowardsCallee, RemainingContextIds by value)
fn cg_connect_new_node(nn: i32, orig: i32, towards_callee: bool, rem_in: i32) {
    var remaining = ldm_copy(rem_in);
    let edges = if towards_callee { cg_nodes[orig].callee } else { cg_nodes[orig].caller };
    let recur_ids = ccs_new();
    let all = ccs_new();
    if cg_allow_recursive_callsites() {
        for k in cgl_n(edges) {
            let ids = cg_edges[cg_ne(edges, k)].ids;
            ccs_reserve(all, ccs_n(ids));
            var p = ldm_first(ids);
            while p >= 0 { let id = ldm_key_at(p); if !ccs_insert(all, id) { ccs_insert(recur_ids, id); } p = ldm_next(ids, p); }
        }
    }
    var i: i64 = 0;
    while i < cgl_n(edges) {
        let e = cg_ne(edges, i);
        let new_ids = ccs_new();
        let not_found = ccs_new();
        ccs_subtract_split(cg_edges[e].ids, remaining, new_ids, not_found);
        if ccs_n(recur_ids) == 0 {
            remaining = not_found;
        } else {
            let nr = ccs_difference(new_ids, recur_ids);
            ccs_subtract(remaining, nr);
        }
        if ccs_n(new_ids) == 0 { i++; continue; }
        let at = cg_compute_at(new_ids);
        if towards_callee {
            let ne = cg_new_edge(cg_edges[e].callee, nn, at, new_ids);
            cgl_push(cg_nodes[nn].callee, ne as i64);
            cgl_push(cg_nodes[cg_edges[ne].callee].caller, ne as i64);
        } else {
            let ne = cg_new_edge(nn, cg_edges[e].caller, at, new_ids);
            cgl_push(cg_nodes[nn].caller, ne as i64);
            cgl_push(cg_nodes[cg_edges[ne].caller].callee, ne as i64);
        }
        if ccs_n(cg_edges[e].ids) == 0 { cg_remove_edge(e); continue; }
        i++;
    }
}
