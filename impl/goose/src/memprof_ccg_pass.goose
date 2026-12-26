// memprof-context-disambiguation, part 7: assignFunctions (with its lambdas AssignCallsiteCloneToFuncClone,
// MoveEdgeToNewCalleeCloneAndSetUp, FindFirstAvailFuncClone, UpdateCalls), CallsiteContextGraph::process,
// printTotalSizes, print (-memprof-dump-ccg) and MemProfContextDisambiguation::run for IR modules
// (llvm/lib/Transforms/IPO/MemProfContextDisambiguation.cpp).
// Not ported (fail loudly): the ThinLTO backend (-memprof-import-summary), the dot export (-memprof-export-to-dot,
// -memprof-dot-*). -memprof-verify-ccg / -memprof-verify-nodes only assert in LLVM: accepted, no effect.
// -memprof-dump-ccg prints heap addresses in LLVM; we print stand-ins derived from the node and edge rows.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import scev;
import printer;
import analyses;
import inline_function;
import llvm_densemap;
import memprof_ccg;
import memprof_ccg_build;
import memprof_ccg_stack;
import memprof_ccg_clone;
import memprof_ccg_targets;
import memprof_ccg_assign;

// FuncInfo keys: (func + 1) << 32 | clone number; 0 = the null FuncInfo
fn fik(f: i32, cno: i64) -> i64 { (((f as i64) + 1) << 32) | cno }
fn fik_func(k: i64) -> i32 { ((k >> 32) - 1) as i32 }
fn fik_cno(k: i64) -> i64 { k & 0xFFFFFFFF }

var cg_c2c = hm_new();        // CallsiteToCalleeFuncCloneMap: node -> FuncInfo key
var cg_unassigned = hm_new(); // UnassignedCallClones: node -> list of (clone number, call list) pairs sorted by number
// the function clones of the function being processed
var cg_fci_key: i64[>..];
var cg_fci_map: i32[>..];

fn cg_record_callee(caller: i32, fk: i64) { hm_put(cg_c2c, caller as u64, fk); }

// a std::map<FuncInfo, ContextNode *> as a list of pairs (lookups only)
fn cg_pm_get(l: i32, k: i64) -> i64 {
    var q: i64 = 0;
    while q < cgl_n(l) { if cgl_at(l, q) == k { return cgl_at(l, q + 1); } q += 2; }
    return -1;
}
fn cg_pm_set(l: i32, k: i64, v: i64) {
    var q: i64 = 0;
    while q < cgl_n(l) { if cgl_at(l, q) == k { cgl_set(l, q + 1, v); return; } q += 2; }
    cgl_push(l, k);
    cgl_push(l, v);
}

// AssignCallsiteCloneToFuncClone(FuncClone, Call, CallsiteClone)
fn cg_assign_to_func_clone(node: i32, cur_map: i32, fk: i64, call: i64, clone: i32) {
    cg_pm_set(cur_map, fk, clone as i64);
    let map = cg_fci_map[fik_cno(fk)];
    var cc = call;
    let at = cg_map_find(map, call);
    if at >= 0 { cc = cgl_at(map, at); }
    cg_nodes[clone].call = cc;
    let ml = cg_nodes[node].matching;
    for k in cgl_n(ml) {
        let a = cg_map_find(map, cgl_at(ml, k));
        if a >= 0 { cgl_set(ml, k, cgl_at(map, a)); }
    }
}
// MoveEdgeToNewCalleeCloneAndSetUp
fn cg_move_and_setup(e: i32) -> i32 {
    let orig = cg_edges[e].callee;
    let nc = cg_move_edge_to_new_callee_clone(e, -1);
    cg_remove_none_type_callee_edges(nc);
    let f = hm_get(cg_c2c, orig as u64, -1);
    if f >= 0 { cg_record_callee(nc, f); }
    return nc;
}
// FindFirstAvailFuncClone
fn cg_first_avail(cur_map: i32) -> i64 {
    for k in cg_fci_key.len { if cg_pm_get(cur_map, cg_fci_key[k]) < 0 { return cg_fci_key[k]; } }
    fatal("memprof-context-disambiguation: no available function clone for a callsite clone (LLVM: unreachable)");
    return 0;
}

fn cg_assign_functions() -> bool {
    var changed = false;
    cg_merge_clones_all();
    hm_clear(cg_c2c);
    hm_clear(cg_unassigned);
    for fi in cg_funcs.len {
        let func = cg_funcs[fi];
        let calls = cg_fcalls[fi];
        let orig = fik(func, 0);
        cg_fci_key.resize(0);
        cg_fci_map.resize(0);
        for ci in cgl_n(calls) {
            let call = cgl_at(calls, ci);
            let node = cg_node_for_inst(call);
            if node < 0 || cgl_n(cg_nodes[node].clones) == 0 { continue; }
            let cur_map = cgl_new();   // FuncCloneToCurNodeCloneMap
            var wl: i32[>..<] = [];
            if !cg_node_empty_ids(node) { wl.push(node); }
            for k in cgl_n(cg_nodes[node].clones) { wl.push(cg_ne(cg_nodes[node].clones, k)); }
            var head: i64 = 0;
            var count: i64 = 0;
            while head < wl.len {
                let clone = wl[head];
                head++;
                count++;
                if cg_fci_key.len < count {
                    if count == 1 {
                        cg_fci_key.push(orig);
                        cg_fci_map.push(cgl_new());
                        cg_assign_to_func_clone(node, cur_map, orig, call, clone);
                        let cl = cg_nodes[clone].caller;
                        for k in cgl_n(cl) {
                            let c = cg_edges[cg_ne(cl, k)].caller;
                            if !cg_has_call(c) { continue; }
                            cg_record_callee(c, orig);
                        }
                        continue;
                    }
                    var prev_assigned: i64 = 0;
                    var caller_assigned = false;
                    let cl0 = cg_nodes[clone].caller;
                    for k in cgl_n(cl0) {
                        let f = hm_get(cg_c2c, cg_edges[cg_ne(cl0, k)].caller as u64, -1);
                        if f >= 0 { prev_assigned = f; caller_assigned = true; break; }
                    }
                    let cno = cg_fci_key.len;
                    let nmap = cgl_new();
                    let nf = cg_clone_function(func, calls, cno, nmap);
                    let nfk = fik(nf, cno);
                    cg_fci_key.push(nfk);
                    cg_fci_map.push(nmap);
                    changed = true;
                    if !caller_assigned {
                        cg_assign_to_func_clone(node, cur_map, nfk, call, clone);
                        let cl = cg_nodes[clone].caller;
                        for k in cgl_n(cl) {
                            let c = cg_edges[cg_ne(cl, k)].caller;
                            if !cg_has_call(c) { continue; }
                            cg_record_callee(c, nfk);
                        }
                        continue;
                    }
                    let callers = cgl_copy(cg_nodes[clone].caller);
                    for k in cgl_n(callers) {
                        let ce = cg_ne(callers, k);
                        if cg_edge_removed(ce) { continue; }
                        let caller = cg_edges[ce].caller;
                        if !cg_has_call(caller) { continue; }
                        let f = hm_get(cg_c2c, caller as u64, -1);
                        if f < 0 || f != prev_assigned { continue; }
                        cg_record_callee(caller, nfk);
                        let cees = cgl_copy(cg_nodes[caller].callee);
                        for q in cgl_n(cees) {
                            let cee = cg_ne(cees, q);
                            if cg_edge_removed(cee) { continue; }
                            let callee = cg_edges[cee].callee;
                            if callee == clone || !cg_has_call(callee) { continue; }
                            if callee == cg_edges[cee].caller { continue; }
                            let nc = cg_move_and_setup(cee);
                            cg_remove_none_type_callee_edges(callee);
                            let oc = cg_nodes[cg_orig_node(callee)].call;
                            let oc0 = ck(ck_call(oc), 0);
                            let map = cg_fci_map[cno];
                            cg_nodes[nc].call = cg_map_index(map, oc0);
                            let ml = cg_nodes[nc].matching;
                            for z in cgl_n(ml) {
                                let om = ck(ck_call(cgl_at(ml, z)), 0);
                                cgl_set(ml, z, cg_map_index(map, om));
                            }
                        }
                    }
                }
                let new_map = cgl_new();   // FuncCloneToNewCallsiteCloneMap
                var assigned: i64 = 0;
                let ccs = cgl_copy(cg_nodes[clone].caller);
                for k in cgl_n(ccs) {
                    let e = cg_ne(ccs, k);
                    if cg_edge_removed(e) { continue; }
                    let caller = cg_edges[e].caller;
                    if !cg_has_call(caller) { continue; }
                    let fcc = hm_get(cg_c2c, caller as u64, -1);
                    if fcc >= 0 {
                        let cur = cg_pm_get(cur_map, fcc);
                        if (cur >= 0 && cur != (clone as i64)) || (assigned != 0 && assigned != fcc) {
                            let nc0 = cg_pm_get(new_map, fcc);
                            if nc0 >= 0 {
                                cg_move_edge_to_existing_callee_clone(e, nc0 as i32, false, -1);
                                cg_remove_none_type_callee_edges(nc0 as i32);
                            } else {
                                let nc = cg_move_and_setup(e);
                                cg_pm_set(new_map, fcc, nc as i64);
                                wl.push(nc);
                            }
                            cg_remove_none_type_callee_edges(clone);
                            continue;
                        }
                        if assigned == 0 {
                            assigned = fcc;
                            cg_assign_to_func_clone(node, cur_map, fcc, call, clone);
                        }
                    } else {
                        if assigned == 0 {
                            assigned = cg_first_avail(cur_map);
                            cg_assign_to_func_clone(node, cur_map, assigned, call, clone);
                        }
                        cg_record_callee(caller, assigned);
                    }
                }
                if assigned == 0 {
                    assigned = cg_first_avail(cur_map);
                    cg_assign_to_func_clone(node, cur_map, assigned, call, clone);
                }
            }
        }
        if cg_fci_key.len < 2 { continue; }
        for ci in cgl_n(calls) {
            let call = cgl_at(calls, ci);
            let node = cg_node_for_inst(call);
            if node < 0 || !cg_has_call(node) || cg_node_empty_ids(node) { continue; }
            let cls = cg_nodes[node].clones;
            if cgl_n(cls) + 1 >= cg_fci_key.len { continue; }
            var i: i64 = 0;
            for fk in cg_fci_key.len {
                i++;
                var skip = i == 1;
                for q in cgl_n(cls) { if ck_cno(cg_nodes[cg_ne(cls, q)].call) == i { skip = true; } }
                if skip { continue; }
                let vec = cg_unassigned_vec(node, i);
                let map = cg_fci_map[fk];
                let a = cg_map_find(map, call);
                if a >= 0 { cgl_push(vec, cgl_at(map, a)); }
                let ml = cg_nodes[node].matching;
                for z in cgl_n(ml) {
                    let b = cg_map_find(map, cgl_at(ml, z));
                    if b >= 0 { cgl_push(vec, cgl_at(map, b)); }
                }
            }
        }
    }
    cg_uc_vis = cg_new_epoch();
    for k in cgl_n(cg_amap.nodes) { cg_update_calls(cg_ne(cg_amap.nodes, k)); }
    return changed;
}

// UnassignedCallClones[Node][I]
fn cg_unassigned_vec(node: i32, i: i64) -> i32 {
    var l = hm_get(cg_unassigned, node as u64, -1) as i32;
    if l < 0 { l = cgl_new(); hm_put(cg_unassigned, node as u64, l as i64); }
    var pos: i64 = 0;
    while pos < cgl_n(l) && cgl_at(l, pos) < i { pos += 2; }
    if pos < cgl_n(l) && cgl_at(l, pos) == i { return cgl_at(l, pos + 1) as i32; }
    let v = cgl_new();
    cgl_insert_at(l, pos, i);
    cgl_insert_at(l, pos + 1, v as i64);
    return v;
}

var cg_uc_vis: i64 = 0;
// UpdateCalls
recursive fn cg_update_calls(n: i32) {
    if cg_nodes[n].vis == cg_uc_vis { return; }
    cg_nodes[n].vis = cg_uc_vis;
    var k: i64 = 0;
    while k < cgl_n(cg_nodes[n].clones) { cg_update_calls(cg_ne(cg_nodes[n].clones, k)); k++; }
    k = 0;
    while k < cgl_n(cg_nodes[n].caller) { cg_update_calls(cg_edges[cg_ne(cg_nodes[n].caller, k)].caller); k++; }
    cg_update_node_calls(n);
}
fn cg_update_node_calls(n: i32) {
    if !cg_has_call(n) || cg_node_empty_ids(n) { return; }
    if cg_nodes[n].is_alloc {
        var at = cg_at_to_use(cg_nodes[n].at);
        let pct = flag_int("memprof-cloning-cold-threshold", 100);
        if cg_nodes[n].at == CG_BOTH && pct < 100 && cg_num_csi > 0 {
            var total_cold: u64 = 0;
            var total: u64 = 0;
            let ids = cg_node_ids(n);
            var p = ldm_first(ids);
            while p >= 0 {
                let id = ldm_key_at(p) as i64;
                p = ldm_next(ids, p);
                let csi = cg_ctx_csi[id];
                if csi < 0 { continue; }
                var q: i64 = 0;
                while q < cgl_n(csi) {
                    let sz = cgl_at(csi, q + 1) as! u64;
                    total += sz;
                    if cg_ctx_at[id] == CG_COLD { total_cold += sz; }
                    q += 2;
                }
            }
            if total_cold * 100 >= total * (pct as u64) { at = CG_COLD; }
        }
        cg_update_allocation_call(cg_nodes[n].call, at);
        return;
    }
    let cf = hm_get(cg_c2c, n as u64, -1);
    if cf < 0 { return; }
    cg_update_call(cg_nodes[n].call, fik_func(cf), fik_cno(cf));
    let ml = cg_nodes[n].matching;
    for k in cgl_n(ml) { cg_update_call(cgl_at(ml, k), fik_func(cf), fik_cno(cf)); }
    let l = hm_get(cg_unassigned, n as u64, -1) as i32;
    if l < 0 { return; }
    let cls = cg_nodes[n].clones;
    var q: i64 = 0;
    while q < cgl_n(l) {
        let cno = cgl_at(l, q);
        let v = cgl_at(l, q + 1) as i32;
        q += 2;
        var skip = false;
        for z in cgl_n(cls) { if ck_cno(cg_nodes[cg_ne(cls, z)].call) == cno { skip = true; } }
        if skip { continue; }
        for z in cgl_n(v) { cg_update_call(cgl_at(v, z), fik_func(cf), fik_cno(cf)); }
    }
}

// ---------------------------------------------------------------------------------------------
// Printing (stderr): -memprof-dump-ccg (LLVM prints heap addresses: we print stand-ins from the rows) and
// printTotalSizes (-memprof-report-hinted-sizes)

fn cg_at_str(t: u8) -> const u8[:] {
    if t == 0 { return "None"; }
    if t == CG_BOTH { return "NotColdCold"; }
    if t == CG_NOTCOLD { return "NotCold"; }
    if t == CG_COLD { return "Cold"; }
    if t == 5 { return "NotCold"; }
    if t == 6 { return "Cold"; }
    if t == 7 { return "NotColdCold"; }
    return "";
}
fn cg_fake_ptr(n: i32, base: i64) -> u8[>..] {
    var r: u8[>..] = [];
    if n < 0 { r.append("0x0"); return r; }
    let v = base + (n as i64) * 256;
    r.append("0x");
    var d: u8[>..] = [];
    var x = v;
    while x > 0 { let q = x % 16; d.push(if q < 10 { ('0' as i64 + q) as u8 } else { ('a' as i64 + q - 10) as u8 }); x = x / 16; }
    var k = d.len - 1;
    while k >= 0 { r.push(d[k]); k--; }
    return r;
}
fn cg_sorted_ids(ids: i32) {
    var keys: u32[>..<] = [];
    ldm_keys(ids, keys);
    sort(keys) { a, b => a < b };
    for k in keys { errbuf.append(str(" ", k)); }
}
fn cg_print_call(c: i64) {
    if !ck_has(c) { errbuf.append("null Call"); return; }
    let i = ck_call(c);
    errs_inst(i, inst_func(i));
    errbuf.append(str("\t(clone ", ck_cno(c), ")"));
}
fn cg_print_edge(e: i32) {
    errbuf.append("Edge from Callee ");
    errbuf.append(cg_fake_ptr(cg_edges[e].callee, 0x10000000));
    errbuf.append(" to Caller: ");
    errbuf.append(cg_fake_ptr(cg_edges[e].caller, 0x10000000));
    if cg_edges[e].be { errbuf.append(" (BE)"); }
    errbuf.append(" AllocTypes: ");
    errbuf.append(cg_at_str(cg_edges[e].at));
    errbuf.append(" ContextIds:");
    cg_sorted_ids(cg_edges[e].ids);
}
fn cg_print(title: const u8[:]) {
    slots_reset_all();   // the IR changed since the last dump (new attribute sets, function clones)
    errbuf.append(title);
    errbuf.append("Callsite Context Graph:\n");
    for n0 in cg_nodes.len {
        let n = n0 as i32;
        if cg_node_removed(n) { continue; }
        errbuf.append("Node ");
        errbuf.append(cg_fake_ptr(n, 0x10000000));
        errbuf.append("\n\t");
        cg_print_call(cg_nodes[n].call);
        if cg_nodes[n].recur { errbuf.append(" (recursive)"); }
        errbuf.append("\n");
        let ml = cg_nodes[n].matching;
        if cgl_n(ml) > 0 {
            errbuf.append("\tMatchingCalls:\n");
            for k in cgl_n(ml) { errbuf.append("\t"); cg_print_call(cgl_at(ml, k)); errbuf.append("\n"); }
        }
        errbuf.append(str("\tNodeId: ", n0 + 1, "\n\tAllocTypes: ", cg_at_str(cg_nodes[n].at), "\n\tContextIds:"));
        cg_sorted_ids(cg_node_ids(n));
        errbuf.append("\n\tCalleeEdges:\n");
        let ce = cg_nodes[n].callee;
        for k in cgl_n(ce) { let e = cg_ne(ce, k); errbuf.append("\t\t"); cg_print_edge(e); errbuf.append(str(" (Callee NodeId: ", cg_edges[e].callee as i64 + 1, ")\n")); }
        errbuf.append("\tCallerEdges:\n");
        let cr = cg_nodes[n].caller;
        for k in cgl_n(cr) { let e = cg_ne(cr, k); errbuf.append("\t\t"); cg_print_edge(e); errbuf.append(str(" (Caller NodeId: ", cg_edges[e].caller as i64 + 1, ")\n")); }
        let cl = cg_nodes[n].clones;
        if cgl_n(cl) > 0 {
            errbuf.append("\tClones: ");
            for k in cgl_n(cl) {
                if k > 0 { errbuf.append(", "); }
                let c = cg_ne(cl, k);
                errbuf.append(cg_fake_ptr(c, 0x10000000));
                errbuf.append(str(" NodeId: ", c as i64 + 1));
            }
            errbuf.append("\n");
        } else if cg_nodes[n].clone_of >= 0 {
            errbuf.append("\tClone of ");
            errbuf.append(cg_fake_ptr(cg_nodes[n].clone_of, 0x10000000));
            errbuf.append(str(" NodeId: ", cg_nodes[n].clone_of as i64 + 1, "\n"));
        }
        errbuf.append("\n");
        write_stderr(errbuf);
        errbuf.clear();
    }
    write_stderr(errbuf);
    errbuf.clear();
    slots_reset_all();
}
// getAllocationCallType
fn cg_alloc_call_type(c: i64) -> u8 {
    let i = ck_call(c);
    let a = cb_fn_str_attr(i, "memprof");
    if a < 0 { return CG_NONE; }
    return if sbytes(attrs[a].sval) == "cold" { CG_COLD } else { CG_NOTCOLD };
}
fn cg_print_total_sizes() {
    for n0 in cg_nodes.len {
        let n = n0 as i32;
        if cg_node_removed(n) || !cg_nodes[n].is_alloc { continue; }
        let from_call = cg_alloc_call_type(cg_nodes[n].call);
        var keys: u32[>..<] = [];
        ldm_keys(cg_node_ids(n), keys);
        sort(keys) { a, b => a < b };
        for id in keys {
            let t = cg_ctx_at[id as i64];
            let csi = cg_ctx_csi[id as i64];
            var suffix: u8[>..] = [];
            if cg_at_to_use(cg_nodes[n].at) != from_call { suffix.append(str(" marked ", cg_at_str(from_call), " due to cold byte percent")); }
            if csi >= 0 {
                var q: i64 = 0;
                while q < cgl_n(csi) {
                    errbuf.append(str("MemProf hinting: ", cg_at_str(t), " full allocation context ", cgl_at(csi, q) as! u64,
                                      " with total size ", cgl_at(csi, q + 1) as! u64, " is ", cg_at_str(cg_nodes[n].at), " after cloning"));
                    errbuf.append(suffix);
                    errbuf.append(str(" (internal context id ", id, ")\n"));
                    q += 2;
                }
            } else {
                errbuf.append(str("MemProf hinting: ", cg_at_str(t), " context is ", cg_at_str(cg_nodes[n].at), " after cloning"));
                errbuf.append(suffix);
                errbuf.append(str(" (internal context id ", id, ")\n"));
            }
        }
    }
    write_stderr(errbuf);
    errbuf.clear();
}

// ---------------------------------------------------------------------------------------------
// The pass

fn cg_reset() {
    cgl_h.resize(0); cgl_p.resize(0); cg_stk.resize(0);
    cg_nodes.resize(0); cg_edges.resize(0);
    cg_ctx_at.resize(0); cg_ctx_csi.resize(0); cg_num_csi = 0;
    hm_clear(cg_mv_idx); cg_mv_next = 0;
    hm_clear(cg_stack_node);
    cg_funcs.resize(0); cg_fcalls.resize(0); hm_clear(cg_fidx);
    cg_imp_rows.resize(0);
    cg_cci.resize(0);
    cg_last_ctx = 0;
    ldm_reset_all();
    cg_imp = ldm_new();
    cg_amap = cg_mv_new();
    cg_nmap = cg_mv_new();
    cg_set_ctx_at(0, 0);
}

// MemProfContextDisambiguation::run (processModule without an import summary)
fn memprof_context_disambiguation_run(m: i32) -> u32 {
    if flag_bool("memprof-export-to-dot", false) || flag_given("memprof-dot-scope") || flag_given("memprof-dot-alloc-id") ||
       flag_given("memprof-dot-context-id") || flag_given("memprof-dot-file-path-prefix") {
        fatal("memprof-context-disambiguation: the dot graph export (-memprof-export-to-dot, -memprof-dot-*) is not supported");
    }
    if flag_str("memprof-import-summary").len > 0 {
        fatal("memprof-context-disambiguation: the ThinLTO backend (-memprof-import-summary) is not supported");
    }
    if !flag_bool("supports-hot-cold-new", false) { return PA_ALL; }
    cur_module = m;
    cg_reset();
    let dump = flag_bool("memprof-dump-ccg", false);
    cg_build_from_module(m);
    if dump { cg_print("CCG before updating call stack chains:\n"); }
    cg_update_stack_nodes();
    cg_handle_callsites_with_multiple_targets();
    cg_mark_backedges();
    for fi in cg_funcs.len {
        let l = cg_fcalls[fi];
        for k in cgl_n(l) { inst_erase_md(ck_call(cgl_at(l, k)), MDK_CALLSITE); }
    }
    // process()
    if dump { cg_print("CCG before cloning:\n"); }
    cg_identify_clones_all();
    if dump { cg_print("CCG after cloning:\n"); }
    let changed = cg_assign_functions();
    if dump { cg_print("CCG after assigning function clones:\n"); }
    if flag_bool("memprof-report-hinted-sizes", false) { cg_print_total_sizes(); }
    if !changed { return PA_ALL; }
    return PA_NONE;
}
