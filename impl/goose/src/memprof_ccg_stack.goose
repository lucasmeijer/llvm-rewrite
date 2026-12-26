// memprof-context-disambiguation, part 3: updateStackNodes with assignStackNodesPostOrder, recordStackNode and
// fixupImportantContexts (llvm/lib/Transforms/IPO/MemProfContextDisambiguation.cpp).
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
import memprof_ccg_build;

var cg_ctm = hm_new();           // CallToMatchingCall
var cg_important_ids: i32 = -1;  // DenseSet ImportantContextIds
var cg_asn_epoch: i64 = 0;

// recordStackNode(StackIds, Node, NodeContextIds, ImportantContextIds)
fn cg_record_stack_node(stack_ids: i32, n: i32, node_ids: i32) {
    if cg_top_n() == 0 { return; }
    let ids = ccs_intersection(node_ids, cg_important_ids);
    if ccs_n(ids) == 0 { return; }
    let size = cgl_n(stack_ids);
    var p = ldm_first(ids);
    while p >= 0 {
        let row = cg_imp_entry(ldm_key_at(p));
        let keys = cg_imp_rows[row].keys;
        let nodes = cg_imp_rows[row].nodes;
        // Entry.StackIdsToNode[StackIds] = Node (std::map: lexicographic)
        var pos: i64 = 0;
        var found = false;
        while pos < cgl_n(keys) {
            let c = cgl_cmp_u64(cgl_at(keys, pos) as i32, stack_ids);
            if c == 0 { found = true; break; }
            if c > 0 { break; }
            pos++;
        }
        if found { cgl_set(nodes, pos, n as i64); }
        else { cgl_insert_at(keys, pos, cgl_copy(stack_ids) as i64); cgl_insert_at(nodes, pos, n as i64); }
        if size > cg_imp_rows[row].maxlen { cg_imp_rows[row].maxlen = size; }
        p = ldm_next(ids, p);
    }
}

// assignStackNodesPostOrder
recursive fn cg_asn_post_order(n: i32) {
    if cg_nodes[n].vis == cg_asn_epoch { return; }
    cg_nodes[n].vis = cg_asn_epoch;
    let base = cg_stk_push_list(cg_nodes[n].caller);
    let end = cg_stk.len;
    var k = base;
    while k < end {
        let e = cg_stk[k] as i32;
        k++;
        if cg_edge_removed(e) { continue; }
        cg_asn_post_order(cg_edges[e].caller);
    }
    cg_stk_release(base);
    cg_asn_node(n);
}
fn cg_asn_node(n: i32) {
    if cg_nodes[n].is_alloc { return; }
    let row = cgd_get(cg_nodes[n].orig);
    if row < 0 { return; }
    let calls = row;
    if cgl_n(calls) == 1 {
        let c = cgl_at(calls, 0);
        let cc = cg_cci[c];
        if cgl_n(cc.ids) == 1 {
            if cg_nodes[n].recur { return; }
            cg_nodes[n].call = ck(cc.call, 0);
            cg_mv_set(cg_nmap, ck(cc.call, 0), n);
            cg_nodes[n].func = cc.func;
            cg_record_stack_node(cc.ids, n, cg_node_ids(n));
            return;
        }
    }
    let last = n;
    let last_ids = cg_node_ids(last);
    for i in cgl_n(calls) {
        let c = cgl_at(calls, i);
        let cc = cg_cci[c];
        if cc.saved < 0 || ccs_n(cc.saved) == 0 {
            let mc = hm_get(cg_ctm, ck(cc.call, 0) as u64, -1);
            if mc < 0 { continue; }
            if !cg_mv_has(cg_nmap, mc) { continue; }
            cgl_push(cg_nodes[cg_mv_get(cg_nmap, mc)].matching, ck(cc.call, 0));
            continue;
        }
        let saved = cc.saved;
        ccs_intersect(saved, last_ids);
        var prev = last;
        var skip = false;
        var j = cgl_n(cc.ids) - 2;
        while j >= 0 {
            let cur = cg_node_for_stack_id(cgl_at(cc.ids, j) as! u64);
            let e = cg_find_edge_from_caller(cur, prev);
            if e < 0 { skip = true; break; }
            prev = cur;
            ccs_intersect(saved, cg_edges[e].ids);
            if ccs_n(saved) == 0 { skip = true; break; }
            j--;
        }
        if skip { continue; }
        let nn = cg_new_node(false, cc.func, ck(cc.call, 0));
        cg_mv_set(cg_nmap, ck(cc.call, 0), nn);
        cg_nodes[nn].at = cg_compute_at(saved);
        let first = cg_node_for_stack_id(cgl_at(cc.ids, 0) as! u64);
        cg_connect_new_node(nn, first, true, saved);
        cg_connect_new_node(nn, last, false, saved);
        var pv: i32 = -1;
        for q in cgl_n(cc.ids) {
            let cur = cg_node_for_stack_id(cgl_at(cc.ids, q) as! u64);
            if pv >= 0 {
                let pe = cg_find_edge_from_callee(cur, pv);
                if pe < 0 { pv = cur; continue; }
                ccs_subtract(cg_edges[pe].ids, saved);
                if ccs_n(cg_edges[pe].ids) == 0 { cg_remove_edge(pe); }
            }
            cg_nodes[cur].at = if cgl_n(cg_nodes[cur].callee) == 0 { CG_NONE } else { cg_node_compute_at(cur) };
            pv = cur;
        }
        cg_record_stack_node(cc.ids, nn, saved);
    }
}

// fixupImportantContexts
fn cg_fixup_important_contexts() {
    if ldm_n[cg_imp] == 0 { return; }
    if !flag_bool("memprof-fixup-important", true) { return; }
    var p = ldm_first(cg_imp);
    while p >= 0 {
        let cur_id = ldm_key_at(p);
        let row = ldm_val_at(p) as i64;
        p = ldm_next(cg_imp, p);
        let info = cg_imp_rows[row];
        if cgl_n(info.keys) == 0 { continue; }
        var prev: i32 = -1;
        var cur: i32 = -1;
        let ep = cg_new_epoch();
        let all = info.stack_ids;
        let na = cgl_n(all);
        var i: i64 = 0;
        while i < na {
            var len = info.maxlen;
            if len > na - i { len = na - i; }
            cur = -1;
            while len > 0 {
                for ki in cgl_n(info.keys) {
                    let key = cgl_at(info.keys, ki) as i32;
                    if cgl_n(key) != len { continue; }
                    var same = true;
                    for q in len { if cgl_at(key, q) != cgl_at(all, i + q) { same = false; break; } }
                    if same { cur = cgl_at(info.nodes, ki) as i32; break; }
                }
                if cur >= 0 { i += len - 1; break; }
                len--;
            }
            if cur < 0 { break; }
            if prev >= 0 {
                var ce = cg_find_edge_from_caller(prev, cur);
                if ce >= 0 {
                    ccs_insert(cg_edges[ce].ids, cur_id);
                } else {
                    let ids = lds_new1(cur_id);
                    let at = cg_compute_at(ids);
                    ce = cg_new_edge(prev, cur, at, ids);
                    cgl_push(cg_nodes[prev].caller, ce as i64);
                    cgl_push(cg_nodes[cur].callee, ce as i64);
                }
                cg_edges[ce].vis = ep;
                let cr = cg_nodes[prev].caller;
                for q in cgl_n(cr) {
                    let e = cg_ne(cr, q);
                    if e != ce && cg_edges[e].vis != ep { ccs_erase(cg_edges[e].ids, cur_id); }
                }
            }
            i++;
            prev = cur;
        }
    }
}

// updateStackNodes
fn cg_update_stack_nodes() {
    cgd_key.resize(0); cgd_val.resize(0); cgd_used.resize(0); cgd_n = 0;
    var rows: i32[>..<] = [];
    for fi in cg_funcs.len {
        let f = cg_funcs[fi];
        let calls = cg_fcalls[fi];
        for k in cgl_n(calls) {
            let c = cgl_at(calls, k);
            if cg_mv_has(cg_amap, c) { continue; }
            let ids = cg_stack_ids_with_nodes(ck_call(c));
            if cgl_n(ids) == 0 { continue; }
            let last = cgl_at(ids, cgl_n(ids) - 1) as! u64;
            var row = cgd_get(last);
            if row < 0 { row = cgl_new(); cgd_insert(last, row); }
            cg_cci.push(CgCci { call: ck_call(c), ids: ids, func: f, saved: -1 });
            cgl_push(row, cg_cci.len - 1);
        }
    }
    cg_o2n = ldm_new();
    hm_clear(cg_ctm);
    for bk in cgd_key.len {
        if !cgd_used[bk] { continue; }
        let calls = cgd_val[bk];
        if cgl_n(calls) == 1 && cgl_n(cg_cci[cgl_at(calls, 0)].ids) == 1 { continue; }
        cg_sort_calls(calls);
        let last_node = cg_node_for_stack_id(cgd_key[bk]);
        if cg_nodes[last_node].recur { continue; }
        let last_ids = cg_node_ids(last_node);
        var i: i64 = 0;
        while i < cgl_n(calls) {
            let c = cgl_at(calls, i);
            let cc = cg_cci[c];
            let seq = ldm_copy(last_ids);
            var prev = last_node;
            var skip = false;
            var j = cgl_n(cc.ids) - 2;
            while j >= 0 {
                let cur = cg_node_for_stack_id(cgl_at(cc.ids, j) as! u64);
                if cg_nodes[cur].recur { skip = true; break; }
                let e = cg_find_edge_from_caller(cur, prev);
                if e < 0 { skip = true; break; }
                prev = cur;
                ccs_intersect(seq, cg_edges[e].ids);
                if ccs_n(seq) == 0 { skip = true; break; }
                j--;
            }
            if skip { i++; continue; }
            if (cgl_at(cc.ids, cgl_n(cc.ids) - 1) as! u64) != cg_last_stack_id(cc.call) {
                let cr = cg_nodes[last_node].caller;
                for q in cgl_n(cr) {
                    ccs_subtract(seq, cg_edges[cg_ne(cr, q)].ids);
                    if ccs_n(seq) == 0 { break; }
                }
                if ccs_n(seq) == 0 { i++; continue; }
            }
            var duplicate = false;
            var jj = i + 1;
            while jj < cgl_n(calls) {
                let nc = cg_cci[cgl_at(calls, jj)];
                if cgl_cmp_u64(nc.ids, cc.ids) != 0 { break; }
                if nc.func != cc.func { duplicate = true; break; }
                hm_put(cg_ctm, ck(nc.call, 0) as u64, ck(cc.call, 0));
                i = jj;
                jj++;
            }
            cg_cci[c].saved = if duplicate { cg_duplicate_context_ids(seq) } else { ldm_copy(seq) };
            if !duplicate {
                ccs_subtract(last_ids, seq);
                if ccs_n(last_ids) == 0 { break; }
            }
            i++;
        }
    }
    cg_propagate_duplicate_context_ids();
    // DenseSet<uint32_t> ImportantContextIds(from_range, ImportantContextIdInfo.keys())
    var p2: i64 = 0;
    let ni = ldm_n[cg_imp];
    if ni > 0 { p2 = 1; while p2 < ni { p2 = p2 * 2; } }
    cg_important_ids = ldm_new_reserved(p2);
    var p = ldm_first(cg_imp);
    while p >= 0 { ccs_insert(cg_important_ids, ldm_key_at(p)); p = ldm_next(cg_imp, p); }
    cg_asn_epoch = cg_new_epoch();
    for k in cgl_n(cg_amap.nodes) { cg_asn_post_order(cg_ne(cg_amap.nodes, k)); }
    cg_fixup_important_contexts();
}

// the stable_sort of one StackIdToMatchingCalls entry: longer stack id lists first, then lexicographically, then by
// the function's first index in the list
fn cg_sort_calls(calls: i32) {
    let n = cgl_n(calls);
    var fidx: i64[>..<] = [];
    for k in n {
        let f = cg_cci[cgl_at(calls, k)].func;
        var first = k;
        for q in k { if cg_cci[cgl_at(calls, q)].func == f { first = q; break; } }
        fidx.push(first);
    }
    // sort (row, first index) pairs together
    var ord: i64[>..<] = [];
    for k in n { ord.push(k); }
    for i in 1..n {
        let x = ord[i];
        var j = i;
        while j > 0 && cg_call_less(cgl_at(calls, x), fidx[x], cgl_at(calls, ord[j - 1]), fidx[ord[j - 1]]) { ord[j] = ord[j - 1]; j--; }
        ord[j] = x;
    }
    var vs: i64[>..<] = [];
    for k in n { vs.push(cgl_at(calls, ord[k])); }
    for k in n { cgl_set(calls, k, vs[k]); }
}
fn cg_call_less(a: i64, fa: i64, b: i64, fb: i64) -> bool {
    let ia = cg_cci[a].ids;
    let ib = cg_cci[b].ids;
    if cgl_n(ia) != cgl_n(ib) { return cgl_n(ia) > cgl_n(ib); }
    let c = cgl_cmp_u64(ia, ib);
    if c != 0 { return c < 0; }
    return fa < fb;
}
