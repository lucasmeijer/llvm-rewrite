// memprof-context-disambiguation, part 6: merging and function assignment (llvm/lib/Transforms/IPO/
// MemProfContextDisambiguation.cpp: mergeClones, mergeNodeCalleeClones, findOtherCallersToShareMerge,
// assignFunctions with its UpdateCalls, ModuleCallsiteContextGraph::updateAllocationCall / updateCall /
// cloneFunctionForCallsite with updateSubprogramLinkageName, and CloneFunction from
// llvm/lib/Transforms/Utils/CloneFunction.cpp as funcspec.goose ports it).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import scev;
import dinfo;
import value_mapper;
import clone_function;
import funcspec;
import ipo_globals;
import sccp;
import autoupgrade;
import inline_function;
import llvm_densemap;
import memprof_ccg;
import memprof_ccg_clone;
import memprof_ccg_targets;

// ---------------------------------------------------------------------------------------------
// mergeClones

var cg_ctx_alloc = hm_new();   // ContextIdToAllocationNode
var cg_mc_vis: i64 = 0;

fn cg_note_ctx_alloc(n: i32) {
    let ids = cg_node_ids(n);
    var p = ldm_first(ids);
    while p >= 0 { hm_put(cg_ctx_alloc, ldm_key_at(p) as u64, cg_orig_node(n) as i64); p = ldm_next(ids, p); }
}
fn cg_merge_clones_all() {
    if !flag_bool("memprof-merge-clones", true) { return; }
    hm_clear(cg_ctx_alloc);
    for k in cgl_n(cg_amap.nodes) {
        let n = cg_ne(cg_amap.nodes, k);
        cg_note_ctx_alloc(n);
        let cl = cg_nodes[n].clones;
        for q in cgl_n(cl) { cg_note_ctx_alloc(cg_ne(cl, q)); }
    }
    cg_mc_vis = cg_new_epoch();
    for k in cgl_n(cg_amap.nodes) {
        let n = cg_ne(cg_amap.nodes, k);
        cg_merge_clones(n);
        let base = cg_stk_push_list(cg_nodes[n].clones);
        let end = cg_stk.len;
        for q in base..end { cg_merge_clones(cg_stk[q] as i32); }
        cg_stk_release(base);
    }
}
recursive fn cg_merge_clones(n: i32) {
    if cg_nodes[n].vis == cg_mc_vis { return; }
    cg_nodes[n].vis = cg_mc_vis;
    let iter = flag_bool("memprof-merge-iteration", true);
    var found = true;
    while found {
        found = false;
        let base = cg_stk_push_list(cg_nodes[n].caller);
        let end = cg_stk.len;
        var q = base;
        while q < end {
            let ce = cg_stk[q] as i32;
            q++;
            if cg_edges[ce].callee != n { continue; }
            if iter && cg_nodes[cg_edges[ce].caller].vis != cg_mc_vis { found = true; }
            cg_merge_clones(cg_edges[ce].caller);
        }
        cg_stk_release(base);
    }
    cg_merge_node_callee_clones(n);
}

fn cg_callee_caller_less(a: i32, b: i32) -> bool {
    let ca = cg_edges[a].callee;
    let cb = cg_edges[b].callee;
    let na = cgl_n(cg_nodes[ca].caller);
    let nb = cgl_n(cg_nodes[cb].caller);
    if na != nb { return na < nb; }
    if cg_nodes[ca].clone_of >= 0 && cg_nodes[cb].clone_of < 0 { return true; }
    if cg_nodes[ca].clone_of < 0 && cg_nodes[cb].clone_of >= 0 { return false; }
    return ccs_first(cg_edges[a].ids) < ccs_first(cg_edges[b].ids);
}

// mergeNodeCalleeClones
fn cg_merge_node_callee_clones(n: i32) {
    if cg_node_empty_ids(n) { return; }
    // OrigNodeToCloneEdges (MapVector): bases in first-seen order, each with a list of edges
    var bases: i32[>..<] = [];
    var groups: i32[>..<] = [];
    let ce = cg_nodes[n].callee;
    for k in cgl_n(ce) {
        let e = cg_ne(ce, k);
        let callee = cg_edges[e].callee;
        if cg_nodes[callee].clone_of < 0 && cgl_n(cg_nodes[callee].clones) == 0 { continue; }
        let base = cg_orig_node(callee);
        var gi: i64 = -1;
        for q in bases.len { if bases[q] == base { gi = q; } }
        if gi < 0 { gi = bases.len; bases.push(base); groups.push(cgl_new()); }
        cgl_push(groups[gi], e as i64);
    }
    for g in groups {
        let num = cgl_n(g);
        if num == 1 { continue; }
        for i in 1..num {
            let x = cgl_at(g, i);
            var j = i;
            while j > 0 && cg_callee_caller_less(x as i32, cgl_at(g, j - 1) as i32) { cgl_set(g, j, cgl_at(g, j - 1)); j--; }
            cgl_set(g, j, x);
        }
        let others = cg_find_other_callers_to_share_merge(n, g);
        var merge: i32 = -1;
        for k in num {
            let e = cg_ne(g, k);
            if cg_edge_removed(e) { fatal("memprof-context-disambiguation: merging through a removed callee edge (LLVM dereferences null)"); }
            let orig_callee = cg_edges[e].callee;
            if merge < 0 {
                if cgl_n(cg_nodes[orig_callee].caller) == 1 { merge = orig_callee; continue; }
                if cgl_n(others) != 0 {
                    var move_all = true;
                    let cl = cg_nodes[orig_callee].caller;
                    for q in cgl_n(cl) {
                        let cce = cg_ne(cl, q);
                        if cce == e { continue; }
                        if cgl_find(others, cg_edges[cce].caller as i64) < 0 { move_all = false; break; }
                    }
                    if move_all { merge = orig_callee; continue; }
                }
            }
            if merge >= 0 { cg_move_edge_to_existing_callee_clone(e, merge, false, -1); }
            else { merge = cg_move_edge_to_new_callee_clone(e, -1); }
            if cgl_n(others) != 0 {
                let occ = cgl_copy(cg_nodes[orig_callee].caller);
                for q in cgl_n(occ) {
                    let cce = cg_ne(occ, q);
                    if cce == e { continue; }
                    if cg_edge_removed(cce) { fatal("memprof-context-disambiguation: merging a removed caller edge (LLVM dereferences null)"); }
                    if cgl_find(others, cg_edges[cce].caller as i64) < 0 { continue; }
                    cg_move_edge_to_existing_callee_clone(cce, merge, false, -1);
                }
            }
            cg_remove_none_type_callee_edges(orig_callee);
            cg_remove_none_type_callee_edges(merge);
        }
    }
}

// findOtherCallersToShareMerge: the set as a list of nodes (membership only)
fn cg_find_other_callers_to_share_merge(n: i32, edges: i32) -> i32 {
    let others = cgl_new();
    let num = cgl_n(edges);
    if cgl_n(cg_nodes[cg_edges[cg_ne(edges, 0)].callee].caller) < 2 { return others; }
    // OtherCallersToSharedCalleeEdgeCount: (caller, count) in first-seen order
    var oc_node: i32[>..<] = [];
    var oc_count: i64[>..<] = [];
    var possible: i64 = 0;
    // CalleeEdgeToAllocNodes: per edge (index in `edges`), a list of alloc nodes
    var allocs: i32[>..<] = [];
    for k in num {
        let e = cg_ne(edges, k);
        let cl = cg_nodes[cg_edges[e].callee].caller;
        for q in cgl_n(cl) {
            let c = cg_edges[cg_ne(cl, q)].caller;
            if c == n { continue; }
            var gi: i64 = -1;
            for z in oc_node.len { if oc_node[z] == c { gi = z; } }
            if gi < 0 { gi = oc_node.len; oc_node.push(c); oc_count.push(0); }
            oc_count[gi] += 1;
            if oc_count[gi] == num { possible++; }
        }
        let al = cgl_new();
        let ids = cg_edges[e].ids;
        var p = ldm_first(ids);
        while p >= 0 {
            let a = hm_get(cg_ctx_alloc, ldm_key_at(p) as u64, -1);
            if a >= 0 && cgl_find(al, a) < 0 { cgl_push(al, a); }
            p = ldm_next(ids, p);
        }
        allocs.push(al);
    }
    for k in num {
        if possible == 0 { break; }
        let e = cg_ne(edges, k);
        let cur = allocs[k];
        let cl = cg_nodes[cg_edges[e].callee].caller;
        for q in cgl_n(cl) {
            let cce = cg_ne(cl, q);
            if cce == e { continue; }
            let c = cg_edges[cce].caller;
            var gi: i64 = -1;
            for z in oc_node.len { if oc_node[z] == c { gi = z; } }
            if gi < 0 { gi = oc_node.len; oc_node.push(c); oc_count.push(0); }
            if oc_count[gi] != num { continue; }
            let ids = cg_edges[cce].ids;
            var p = ldm_first(ids);
            while p >= 0 {
                let a = hm_get(cg_ctx_alloc, ldm_key_at(p) as u64, -1);
                p = ldm_next(ids, p);
                if a < 0 { continue; }
                if cgl_find(cur, a) < 0 { oc_count[gi] = 0; possible--; break; }
            }
        }
    }
    if possible == 0 { return others; }
    for z in oc_node.len { if oc_count[z] == num { cgl_push(others, oc_node[z] as i64); } }
    return others;
}

// ---------------------------------------------------------------------------------------------
// The IR updates

// updateAllocationCall
fn cg_update_allocation_call(c: i64, at: u8) {
    let i = ck_call(c);
    let s = at_string(at as i64);
    if cb_fn_str_attr(i, "memprof") >= 0 { cb_remove_fn_str_attr(i, "memprof"); }
    cb_put_fn_str_attr(i, "memprof", s);
}
// updateCall
fn cg_update_call(c: i64, callee_func: i32, callee_cno: i64) {
    if !ck_has(c) { fatal("memprof-context-disambiguation: updating a null call clone (LLVM dereferences null)"); }
    let i = ck_call(c);
    if cg_get_callee_func(i) < 0 { fatal("memprof-context-disambiguation: updating a call without a known callee (LLVM dereferences null)"); }
    if callee_cno > 0 {
        set_op(i, nops(i) - 1, callee_func);
        insts[inst_of(i)].ty2 = globs[glob_of(callee_func)].vty;
    }
}

// CloneFunction(F, VMap) with LocalChangesOnly metadata cloning; the clone of each call of `calls` is recorded in
// `map` as (orig key, clone key) pairs
fn cg_clone_function(f: i32, calls: i32, cno: i64, map: i32) -> i32 {
    let g = glob_of(f);
    let m = globs[g].module;
    cur_module = m;
    let mark = vmm_mark();
    fm_vm = vmm_new();
    hm_clear(fm_inprog);
    var fname: u8[>..] = [];
    fname.append(val_name(f));
    let nf = au_create_function(fname, globs[g].vty);
    let ng = glob_of(nf);
    globs[ng].linkage = globs[g].linkage;
    globs[ng].addrspace = globs[g].addrspace;
    for k in func_nargs(f) {
        let oa = func_arg(f, k);
        let na = func_arg(nf, k);
        if vals[oa].name >= 0 { set_name(na, val_name(oa)); }
        vmm_set(fm_vm, oa, na);
    }
    globs[ng].vis = globs[g].vis;
    globs[ng].unnamed = globs[g].unnamed;
    globs[ng].tls = globs[g].tls;
    globs[ng].dll = globs[g].dll;
    globs[ng].dso_local = globs[g].dso_local;
    globs[ng].partition = globs[g].partition;
    globs[ng].sanitizer = globs[g].sanitizer;
    globs[ng].align = globs[g].align;
    globs[ng].section = globs[g].section;
    globs[ng].cc = globs[g].cc;
    globs[ng].gc = globs[g].gc;
    globs[ng].attrs = globs[g].attrs;
    globs[ng].is_decl = 0;
    if globs[g].has_personality != 0 || globs[g].has_prefix != 0 || globs[g].has_prologue != 0 {
        fatal("memprof-context-disambiguation: cloning a function with personality / prefix / prologue data is not ported");
    }
    fm_sp = func_get_md_fs(f, 0);
    var bb = func_first_block(f);
    while bb >= 0 {
        let cbb = clone_basic_block(bb, fm_vm, "", nf, true);
        vmm_set(fm_vm, bb, cbb);
        if sc_block_address_taken(bb) { fatal("memprof-context-disambiguation: cloning a function whose block addresses are taken is not ported"); }
        bb = block_next(bb);
    }
    for k in globs[g].nmd { fm_map(md_att[globs[g].md + 2 * k + 1]); }
    var cb = func_first_block(nf);
    while cb >= 0 {
        var i = block_first(cb);
        while i >= 0 { fm_premap_inst(i); i = inst_next(i); }
        cb = block_next(cb);
    }
    for k in globs[g].nmd {
        let kind = md_att[globs[g].md + 2 * k];
        let node = md_att[globs[g].md + 2 * k + 1];
        glob_add_md(nf, kind, fm_map(node));
    }
    cb = func_first_block(nf);
    while cb >= 0 {
        var i = block_first(cb);
        while i >= 0 {
            remap_instruction(i, fm_vm, 0);
            remap_dbg_record_range(i, fm_vm, 0);
            i = inst_next(i);
        }
        cb = block_next(cb);
    }
    fm_cleanup_retained_nodes(func_get_md_fs(nf, 0));
    for k in cgl_n(calls) {
        let c = cgl_at(calls, k);
        let ni = vmm_get(fm_vm, ck_call(c));
        if ni < 0 { fatal("internal: memprof-context-disambiguation: a call missing from CloneFunction's value map"); }
        cg_map_set(map, c, ck(ni, cno));
    }
    vmm_release(mark);
    // getMemProfFuncName, setName, updateSubprogramLinkageName
    set_name(nf, str(val_name(f), ".memprof.", cno));
    func_update_iid(nf);
    let sp = func_get_md_fs(nf, 0);
    if sp >= 0 {
        let nln = md_string(val_name(nf));
        let li = di_field_index(DIK_SUBPROGRAM, "linkageName");
        md_ops[mds[sp].ops + li] = nln;
        let decl = di_slot(sp, "declaration");
        if decl >= 0 {
            var ops: i32[>..<] = [];
            for k in mds[decl].nops as i64 { ops.push(md_op(decl, k)); }
            ops[li] = nln;
            let nd = md_get(MK_DI, DIK_SUBPROGRAM as i32, ops, false);
            md_ops[mds[sp].ops + di_field_index(DIK_SUBPROGRAM, "declaration")] = nd;
        }
    }
    return nf;
}

// DenseMap<CallInfo, CallInfo> as a list of (key, value) pairs
fn cg_map_find(map: i32, c: i64) -> i64 {
    var k: i64 = 0;
    while k < cgl_n(map) { if cgl_at(map, k) == c { return k + 1; } k += 2; }
    return -1;
}
fn cg_map_set(map: i32, c: i64, v: i64) {
    let at = cg_map_find(map, c);
    if at >= 0 { cgl_set(map, at, v); return; }
    cgl_push(map, c);
    cgl_push(map, v);
}
// operator[]: a missing entry is inserted as the null CallInfo
fn cg_map_index(map: i32, c: i64) -> i64 {
    let at = cg_map_find(map, c);
    if at >= 0 { return cgl_at(map, at); }
    cgl_push(map, c);
    cgl_push(map, 0);
    return 0;
}
