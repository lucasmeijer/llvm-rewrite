// SampleProfileLoaderPass: port of llvm/lib/Transforms/IPO/SampleProfile.cpp (SampleProfileLoader:
// doInitialization, runOnModule, the SymbolMap, buildFunctionOrder with the ProfiledCallGraph of
// llvm/include/llvm/Transforms/IPO/ProfiledCallGraph.h and the scc_iterator / scc_member_iterator of
// llvm/include/llvm/ADT/SCCIterator.h, runOnFunction, emitAnnotations, getInstWeight, generateMDProfMetadata)
// and of the SampleProfileLoaderBaseImpl in llvm/include/llvm/Transforms/Utils/SampleProfileLoaderBaseImpl.h
// (block weights, equivalence classes, weight propagation) with
// llvm/lib/Transforms/Utils/SampleProfileLoaderBaseUtil.cpp (callsiteIsHot, the coverage tracker).
// The inliner half (inlineHotFunctions, ICP) is in sample_profile_inline.goose.
import std;
import ir;
import irutil;
import instinfo;
import analyses;
import flags;
import scev;
import md5;
import dinfo;
import mem2reg;
import discriminator;
import domtree;
import loopinfo;
import lcg;
import ivec;
import psi;
import profdata;
import pgo_use;
import inline_function;
import sample_prof;
import sample_prof_reader;
import sample_profile_probe;
import sample_profile_inference;
import sample_context_tracker;
import remarks;

// ---------------------------------------------------------------------------------------------
// Options (cl::opts of SampleProfile.cpp and SampleProfileLoaderBaseUtil.cpp)

var spo_profile_sample_accurate: bool = false;
var spo_merge_inlinee: bool = true;
var spo_top_down: bool = true;
var spo_use_profiled_cg: bool = true;
var spo_size_inline: bool = false;
var spo_prioritized: bool = false;
var spo_use_preinliner: bool = false;
var spo_recursive_inline: bool = false;
var spo_use_profi: bool = false;
var spo_disable_inlining: bool = false;
var spo_inline_limit_min: u64 = 100;
var spo_inline_limit_max: u64 = 10000;
var spo_max_prop_iter: u64 = 100;

fn spo_bool(name: const u8[:], dflt: bool) -> bool { flag_bool(name, dflt) }
fn spo_init() {
    spo_profile_sample_accurate = spo_bool("profile-sample-accurate", false);
    spo_merge_inlinee = spo_bool("sample-profile-merge-inlinee", true);
    spo_top_down = spo_bool("sample-profile-top-down-load", true);
    spo_use_profiled_cg = spo_bool("use-profiled-call-graph", true);
    spo_size_inline = spo_bool("sample-profile-inline-size", false);
    spo_prioritized = spo_bool("sample-profile-prioritized-inline", false);
    spo_use_preinliner = spo_bool("sample-profile-use-preinliner", false);
    spo_recursive_inline = spo_bool("sample-profile-recursive-inline", false);
    spo_use_profi = spo_bool("sample-profile-use-profi", false);
    spo_disable_inlining = false;
    spo_inline_limit_min = flag_u64("sample-profile-inline-limit-min", 100);
    spo_inline_limit_max = flag_u64("sample-profile-inline-limit-max", 10000);
    spo_max_prop_iter = flag_u64("sample-profile-max-propagate-iterations", 100);
    if spo_bool("profile-sample-block-accurate", false) { sp_not_ported("-profile-sample-block-accurate"); }
    if flag_str("sample-profile-inline-replay").len > 0 { sp_not_ported("-sample-profile-inline-replay"); }
    if spo_bool("annotate-sample-profile-inline-phase", false) { sp_not_ported("-annotate-sample-profile-inline-phase"); }
    if spo_bool("sample-profile-remove-probe", false) { sp_not_ported("-sample-profile-remove-probe"); }
}

// ---------------------------------------------------------------------------------------------
// Function helpers

fn spl_fn_str_attr(f: i32, key: const u8[:]) -> const u8[:] {
    let a = aset_find_str(alist_fn(func_attrs(f)), key);
    if a < 0 || attrs[a].sval < 0 { return ""; }
    return sbytes(attrs[a].sval);
}
fn spl_fn_has_str_attr(f: i32, key: const u8[:]) -> bool { aset_find_str(alist_fn(func_attrs(f)), key) >= 0 }
// FunctionSamples::getCanonicalFnName(const Function &F)
fn spl_canonical_name(f: i32) -> const u8[:] {
    let name = val_name(f);
    let pol = sp_policy_of(spl_fn_str_attr(f, "sample-profile-suffix-elision-policy"));
    return name[..sp_canonical_len(name, pol, false)];
}
// getCanonicalFnName(StringRef) ("selected")
fn spl_canonical_str(name: const u8[:]) -> const u8[:] { return name[..sp_canonical_len(name, 1, false)]; }
// skipProfileForFunction
fn spl_skip_function(f: i32) -> bool { func_is_decl(f) || !spl_fn_has_str_attr(f, "use-sample-profile") }

// ---------------------------------------------------------------------------------------------
// The SymbolMap: FunctionId -> Function (-1 nullptr; -2 an entry whose value depends on the iteration order of the
// value symbol table: fails loudly when used)

var spl_sym = hm_new();
var spl_sym_kind = hm_new();   // 1: set from an original name, 2: from a canonical name
fn spl_symbol_lookup(fid: i32) -> i32 {
    let v = hm_get(spl_sym, spid_hash(fid), -1) as i32;
    if v == -2 {
        sp_not_ported(str("the SymbolMap entry of '", spid_bytes(fid), "' (two functions map to it; LLVM's result depends on the value symbol table order)"));
    }
    return v;
}
fn spl_symbol_has(fid: i32) -> bool { hm_has(spl_sym, spid_hash(fid)) }
fn spl_build_symbol_map(m: i32) {
    hm_clear(spl_sym);
    hm_clear(spl_sym_kind);
    var f = modules[m].first_func;
    while f >= 0 {
        let orig = val_name(f);
        if orig.len > 0 {
            let k0 = md5_hash_u64(orig);
            let old = hm_get(spl_sym_kind, k0, 0);
            if old == 2 { hm_put(spl_sym, k0, -2); hm_put(spl_sym_kind, k0, 3); }
            else if old != 3 { hm_put(spl_sym, k0, f as i64); hm_put(spl_sym_kind, k0, 1); }
            let canon = spl_canonical_name(f);
            if canon.len != orig.len && canon.len > 0 {
                let k1 = md5_hash_u64(canon);
                let o1 = hm_get(spl_sym_kind, k1, 0);
                if o1 == 0 { hm_put(spl_sym, k1, f as i64); hm_put(spl_sym_kind, k1, 2); }
                else if o1 == 1 { hm_put(spl_sym, k1, -2); hm_put(spl_sym_kind, k1, 3); }
                else if o1 == 2 { hm_put(spl_sym, k1, -1); }
            }
        }
        f = globs[glob_of(f)].next;
    }
}

// ---------------------------------------------------------------------------------------------
// ProfiledCallGraph (non-CS) and the function order

struct PcgNode { fid: i32, edges: i32 }        // edges: an ivec of edge ids sorted by target name
struct PcgEdge { src: i32, dst: i32, w: u64 }
var pcg_nodes: PcgNode[>..];
var pcg_edges: PcgEdge[>..];
var pcg_by_fid = hm_new();

fn pcg_reset() { pcg_nodes.resize(0); pcg_edges.resize(0); hm_clear(pcg_by_fid); pcg_nodes.push(PcgNode { fid: 0, edges: spv_new() }); }
// edges set: (index of target's edge or insertion point)
fn pcg_edge_find(n: i32, dst: i32) -> bool, i64 {
    let s = pcg_nodes[n].edges;
    let nm = pcg_nodes[dst].fid;
    for k in spv_len(s) {
        let c = spid_cmp(pcg_nodes[pcg_edges[spv_get(s, k)].dst].fid, nm);
        if c == 0 { return true, k; }
        if c > 0 { return false, k; }
    }
    return false, spv_len(s);
}
fn pcg_add_function(fid: i32) {
    if hm_has(pcg_by_fid, spid_hash(fid)) { return; }
    let n = pcg_nodes.len as i32;
    pcg_nodes.push(PcgNode { fid: fid, edges: spv_new() });
    hm_put(pcg_by_fid, spid_hash(fid), n as i64);
    let found, at = pcg_edge_find(0, n);
    if !found {
        pcg_edges.push(PcgEdge { src: 0, dst: n, w: 0 });
        spv_insert(pcg_nodes[0].edges, at, (pcg_edges.len - 1) as i32);
    }
}
fn pcg_add_call(caller: i32, callee: i32, w: u64) {
    let ce = hm_get(pcg_by_fid, spid_hash(callee), -1);
    if ce < 0 { return; }
    let cr = hm_get(pcg_by_fid, spid_hash(caller), -1) as i32;
    let found, at = pcg_edge_find(cr, ce as i32);
    if found {
        let e = spv_get(pcg_nodes[cr].edges, at);
        pcg_edges[e].w += w;
        return;
    }
    pcg_edges.push(PcgEdge { src: cr, dst: ce as i32, w: w });
    spv_insert(pcg_nodes[cr].edges, at, (pcg_edges.len - 1) as i32);
}
// addProfiledCalls
recursive fn pcg_add_calls(fs: i32) {
    pcg_add_function(spfs[fs].fid);
    var b = spfs[fs].body;
    while b >= 0 {
        var t = spb[b].tg;
        while t >= 0 {
            pcg_add_function(spt[t].fid);
            pcg_add_call(spfs[fs].fid, spt[t].fid, spt[t].count);
            t = spt[t].next;
        }
        b = spb[b].next;
    }
    var c = spfs[fs].cs;
    while c >= 0 {
        pcg_add_function(spc[c].fid);
        pcg_add_call(spfs[fs].fid, spc[c].fid, spfs_head_estimate(spc[c].fs));
        pcg_add_calls(spc[c].fs);
        c = spc[c].next;
    }
}

// ProfiledCallGraph(SampleContextTracker &)
fn pcg_add_cs() {
    var q: i32[>..<] = [];
    let rs = ctn[ctn_root].children;
    for k in spv_len(rs) { let c = spv_get(rs, k); pcg_add_function(ctn[c].fid); q.push(c); }
    var qi: i64 = 0;
    while qi < q.len {
        let caller = q[qi];
        qi++;
        let cfs = ctn[caller].fs;
        let s = ctn[caller].children;
        for k in spv_len(s) {
            let callee = spv_get(s, k);
            pcg_add_function(ctn[callee].fid);
            q.push(callee);
            var w: u64 = 0;
            let efs = ctn[callee].fs;
            if efs >= 0 && cfs >= 0 {
                let entry = spfs_head_estimate(efs);
                var cnt: u64 = 0;
                let b = spfs_find_call_target_map_at(cfs, ctn[callee].line, ctn[callee].disc);
                if b >= 0 { let t = spb_find_target(b, spfs[efs].fid); if t >= 0 { cnt = spt[t].count; } }
                w = if cnt > entry { cnt } else { entry };
            }
            pcg_add_call(ctn[caller].fid, ctn[callee].fid, w);
        }
    }
}

// scc_iterator over the profiled call graph from the root; each SCC goes to `spl_sccs` (runs of node ids)
var spl_scc_nodes: i32[>..];
var spl_scc_start: i64[>..];
fn pcg_sccs() {
    spl_scc_nodes.resize(0);
    spl_scc_start.resize(0);
    let n = pcg_nodes.len;
    var visit: u32[>..<] = [];
    for k in n { visit.push(0); }
    var num: u32 = 0;
    var stk: i32[>..<] = [];          // SCCNodeStack
    var vs_node: i32[>..<] = [];      // VisitStack
    var vs_next: i64[>..<] = [];
    var vs_min: u32[>..<] = [];
    // DFSVisitOne(root)
    num++; visit[0] = num; stk.push(0); vs_node.push(0); vs_next.push(0); vs_min.push(num);
    while vs_node.len > 0 {
        // DFSVisitChildren
        loop {
            let top = vs_node.len - 1;
            let nd = vs_node[top];
            let s = pcg_nodes[nd].edges;
            if vs_next[top] >= spv_len(s) { break; }
            let child = pcg_edges[spv_get(s, vs_next[top])].dst;
            vs_next[top] += 1;
            if visit[child] == 0 {
                num++; visit[child] = num; stk.push(child); vs_node.push(child); vs_next.push(0); vs_min.push(num);
                continue;
            }
            if vs_min[top] > visit[child] { vs_min[top] = visit[child]; }
        }
        let vn = vs_node.pop();
        let _ = vs_next.pop();
        let mn = vs_min.pop();
        if vs_min.len > 0 && vs_min[vs_min.len - 1] > mn { vs_min[vs_min.len - 1] = mn; }
        if mn != visit[vn] { continue; }
        spl_scc_start.push(spl_scc_nodes.len);
        loop {
            let x = stk.pop();
            spl_scc_nodes.push(x);
            visit[x] = 0xFFFFFFFF;
            if x == vn { break; }
        }
    }
    spl_scc_start.push(spl_scc_nodes.len);
}

// scc_member_iterator: the SCC's nodes ordered by an MST of the call edges
fn pcg_sort_scc(nodes: i32[>..<]&) {
    if nodes.len <= 1 { return; }
    var in_scc = hm_new();
    for x in nodes { hm_put(in_scc, (x as i64) as u64, 1); }
    // SortedEdges: a multiset by weight descending (equal weights in insertion order)
    var sorted: i32[>..<] = [];
    for x in nodes {
        let s = pcg_nodes[x].edges;
        for k in spv_len(s) {
            let e = spv_get(s, k);
            if hm_has(in_scc, (pcg_edges[e].dst as i64) as u64) { sorted.push(e); }
        }
    }
    var si: i64 = 1;
    while si < sorted.len {
        let x = sorted[si];
        var j = si;
        while j > 0 && pcg_edges[x].w > pcg_edges[sorted[j - 1]].w { sorted[j] = sorted[j - 1]; j--; }
        sorted[j] = x;
        si++;
    }
    // union-find
    var grp = hm_new();
    var rank = hm_new();
    var mst = hm_new();
    for e in sorted {
        let g1 = pcg_find(grp, pcg_edges[e].src);
        let g2 = pcg_find(grp, pcg_edges[e].dst);
        if g1 == g2 { continue; }
        let r1 = hm_get(rank, (g1 as i64) as u64, 0);
        let r2 = hm_get(rank, (g2 as i64) as u64, 0);
        if r1 < r2 { hm_put(grp, (g1 as i64) as u64, g2 as i64); }
        else { hm_put(grp, (g2 as i64) as u64, g1 as i64); if r1 == r2 { hm_put(rank, (g1 as i64) as u64, r1 + 1); } }
        hm_put(mst, (e as i64) as u64, 1);
    }
    // IncomingMSTEdges counts
    var incoming = hm_new();
    for e in sorted {
        if hm_has(mst, (e as i64) as u64) { let d = (pcg_edges[e].dst as i64) as u64; hm_put(incoming, d, hm_get(incoming, d, 0) + 1); }
    }
    var visited = hm_new();
    var queue: i32[>..<] = [];
    for e in sorted {
        let s = (pcg_edges[e].src as i64) as u64;
        if !hm_has(visited, s) && hm_get(incoming, s, 0) == 0 { queue.push(pcg_edges[e].src); hm_put(visited, s, 1); }
    }
    var out: i32[>..<] = [];
    var qi: i64 = 0;
    while qi < queue.len {
        let nd = queue[qi];
        qi++;
        out.push(nd);
        let s = pcg_nodes[nd].edges;
        for k in spv_len(s) {
            let e = spv_get(s, k);
            let d = (pcg_edges[e].dst as i64) as u64;
            if !hm_has(in_scc, d) { continue; }
            let is_mst = hm_has(mst, (e as i64) as u64);
            if is_mst { hm_put(incoming, d, hm_get(incoming, d, 0) - 1); }
            if is_mst && hm_get(incoming, d, 0) == 0 { queue.push(pcg_edges[e].dst); }
        }
    }
    if out.len != nodes.len { sp_not_ported("scc_member_iterator: an SCC whose MST misses nodes"); }
    nodes.resize(0);
    var k = out.len - 1;
    while k >= 0 { nodes.push(out[k]); k--; }
}
fn pcg_find(grp: HMap&, x: i32) -> i32 {
    var r = x;
    loop { let p = hm_get(grp, (r as i64) as u64, r as i64) as i32; if p == r { break; } r = p; }
    // path compression
    var y = x;
    while y != r { let p = hm_get(grp, (y as i64) as u64, y as i64) as i32; hm_put(grp, (y as i64) as u64, r as i64); y = p; }
    return r;
}

// buildFunctionOrder
fn spl_function_order(m: i32, out: i32[>..<]&) {
    out.resize(0);
    if !spo_top_down && spo_use_profiled_cg {
        write_stderr("WARNING: -use-profiled-call-graph ignored, should be used together with -sample-profile-top-down-load.\n");
    }
    if !spo_top_down {
        if spo_merge_inlinee { spo_merge_inlinee = false; }
        var f = modules[m].first_func;
        while f >= 0 { if !spl_skip_function(f) { out.push(f); } f = globs[glob_of(f)].next; }
        return;
    }
    if spo_use_profiled_cg || (sp_is_cs && !flag_given("use-profiled-call-graph")) {
        pcg_reset();
        if sp_is_cs { pcg_add_cs(); }
        else {
            var l: i32[>..<] = [];
            spm_list(l);
            for fs in l { pcg_add_calls(fs); }
        }
        var f = modules[m].first_func;
        while f >= 0 {
            if !spl_skip_function(f) { pcg_add_function(sp_rep_in_format(spl_canonical_name(f))); }
            f = globs[glob_of(f)].next;
        }
        pcg_sccs();
        let sort_scc = spo_bool("sort-profiled-scc-member", true);
        var scc: i32[>..<] = [];
        for k in spl_scc_start.len - 1 {
            scc.resize(0);
            for j in spl_scc_start[k]..spl_scc_start[k + 1] { scc.push(spl_scc_nodes[j]); }
            if sort_scc { pcg_sort_scc(scc); }
            for nd in scc {
                let fid = pcg_nodes[nd].fid;
                if !spl_symbol_has(fid) { continue; }
                let fv = spl_symbol_lookup(fid);
                if fv >= 0 && !spl_skip_function(fv) { out.push(fv); }
            }
        }
    } else {
        // buildTopDownFuncOrder
        lcg_get(m);
        lcg_build_ref_sccs();
        var r = lcg_postorder_from(0);
        while r >= 0 {
            for ci in lcg_rc_size(r) {
                let c = lcg_rc_scc(r, ci);
                for ni in lcg_scc_size(c) {
                    let fv = lcg_fn(lcg_scc_node(c, ni));
                    if !spl_skip_function(fv) { out.push(fv); }
                }
            }
            r = lcg_postorder_next(r);
        }
    }
    // std::reverse
    var a: i64 = 0;
    var b = out.len - 1;
    while a < b { let t = out[a]; out[a] = out[b]; out[b] = t; a++; b--; }
}

// ---------------------------------------------------------------------------------------------
// Locations

fn spl_is_indirect_call(cb: i32) -> bool {
    let v = cb_callee(cb);
    if is_constant(v) { return false; }
    return vals[v].kind != VK_INLINEASM;
}
// isa<IntrinsicInst>
fn spl_is_intrinsic(i: i32) -> bool { ad_is_intrinsic(i) }
// DILocation::getBaseDiscriminator (no FS discriminators) / getDiscriminator (-enable-fs-discriminator)
fn spl_base_disc(dl: i32) -> u32 { pp_base_discriminator(dl) }
// FunctionSamples::getOffset
fn spl_offset(dl: i32) -> u32 {
    let sp = di_scope_subprogram(di_slot(dl, "scope"));
    let sl = if sp >= 0 { di_int(sp, "line") } else { 0 };
    return ((di_int(dl, "line") - sl) & 0xffff) as u32;
}
// PseudoProbeDwarfDiscriminator::extractProbeIndex (0x1FFF when the dwarf base discriminator is encoded)
fn spl_probe_index(d: u32) -> u32 { ppd_index(d) }
// FunctionSamples::getCallSiteIdentifier(DIL, ProfileIsFS)
fn spl_callsite_id(dl: i32) -> u32, u32 {
    if sp_is_probe_based { return spl_probe_index(dil_discriminator(dl)), 0; }
    let d = if sp_is_fs { dil_discriminator(dl) } else { spl_base_disc(dl) };
    return spl_offset(dl), d;
}
// the function name of a DILocation's scope (linkage name, else name)
fn spl_scope_name(dl: i32) -> const u8[:] {
    let sp = di_scope_subprogram(di_slot(dl, "scope"));
    if sp < 0 { return ""; }
    let ln = di_str(sp, "linkageName");
    if ln.len > 0 { return ln; }
    return di_str(sp, "name");
}

// FunctionSamples::findFunctionSamplesAt(Loc, CalleeName)
fn spl_find_fs_at(fs: i32, line0: u32, disc0: u32, callee0: const u8[:]) -> i32 {
    let callee = spl_canonical_str(callee0);
    let line, disc = spfs_map_loc(fs, line0, disc0);
    let c0 = spfs_cs_first_at(fs, line, disc);
    if c0 < 0 { return -1; }
    let r = spfs_cs_find(fs, line, disc, sp_rep_in_format(callee));
    if r >= 0 { return r; }
    if sp_f2p_map.n > 0 {
        let pn = hm_get(sp_f2p_map, md5_hash_u64(callee), -1);
        if pn >= 0 {
            let r2 = spfs_cs_find(fs, line, disc, sp_rep_in_format(spid_bytes(pn as i32)));
            if r2 >= 0 { return r2; }
        }
    }
    if callee.len > 0 { return -1; }
    var maxt: u64 = 0;
    var best: i32 = -1;
    var c = c0;
    while spc_at(c, line, disc) {
        if spfs[spc[c].fs].total >= maxt { maxt = spfs[spc[c].fs].total; best = spc[c].fs; }
        c = spc[c].next;
    }
    return best;
}
// FunctionSamples::findFunctionSamples(DIL)
var spl_ia_line: u32[>..];
var spl_ia_disc: u32[>..];
var spl_ia_name: i32[>..];
fn spl_find_fs_for_dil(fs: i32, dl0: i32) -> i32 {
    spl_ia_line.resize(0); spl_ia_disc.resize(0); spl_ia_name.resize(0);
    var prev = dl0;
    var dl = di_slot(dl0, "inlinedAt");
    while dl >= 0 {
        let l, d = spl_callsite_id(dl);
        spl_ia_line.push(l);
        spl_ia_disc.push(d);
        spl_ia_name.push(intern(spl_scope_name(prev)));
        prev = dl;
        dl = di_slot(dl, "inlinedAt");
    }
    if spl_ia_line.len == 0 { return fs; }
    var cur = fs;
    var k = spl_ia_line.len - 1;
    while k >= 0 && cur >= 0 {
        cur = spl_find_fs_at(cur, spl_ia_line[k], spl_ia_disc[k], sbytes(spl_ia_name[k]));
        k--;
    }
    return cur;
}

// ---------------------------------------------------------------------------------------------
// Per-function state (SampleProfileLoaderBaseImpl)

var spl_samples: i32 = -1;          // Samples
var spl_fn: i32 = -1;
var spl_dil_cache = hm_new();       // DILocation2SampleMap: dil -> FunctionSamples + 1 (0: nullptr)
var spl_bw = hm_new();              // BlockWeights
var spl_ew = hm_new();              // EdgeWeights
var spl_vb = hm_new();              // VisitedBlocks
var spl_ve = hm_new();              // VisitedEdges
var spl_ec = hm_new();              // EquivalenceClass
var spl_pred_at = hm_new();         // Predecessors: block -> start in spl_adj
var spl_pred_n = hm_new();
var spl_succ_at = hm_new();         // Successors
var spl_succ_n = hm_new();
var spl_adj: i32[>..];
var spl_has_dt: bool = false;

fn spl_k(b: i32) -> u64 { (b as i64) as u64 }
fn spl_bw_get(b: i32) -> u64 { hm_get(spl_bw, spl_k(b), 0) as! u64 }
fn spl_bw_set(b: i32, w: u64) { hm_put(spl_bw, spl_k(b), w as! i64); }
fn spl_ew_get(a: i32, b: i32) -> u64 { hm_get(spl_ew, hk2(a, b), 0) as! u64 }
fn spl_ew_set(a: i32, b: i32, w: u64) { hm_put(spl_ew, hk2(a, b), w as! i64); }
fn spl_vb_has(b: i32) -> bool { hm_has(spl_vb, spl_k(b)) }
fn spl_ve_has(a: i32, b: i32) -> bool { hm_has(spl_ve, hk2(a, b)) }
// EquivalenceClass[BB] (operator[] inserts nullptr)
fn spl_ec_get(b: i32) -> i32 { hm_get(spl_ec, spl_k(b), -1) as i32 }

// clearFunctionData
fn spl_clear_function_data() {
    spl_cov_clear();
    hm_clear(spl_bw); hm_clear(spl_ew); hm_clear(spl_vb); hm_clear(spl_ve); hm_clear(spl_ec);
    hm_clear(spl_pred_at); hm_clear(spl_pred_n); hm_clear(spl_succ_at); hm_clear(spl_succ_n);
    spl_adj.resize(0);
    spl_has_dt = false;
}

// SampleProfileLoader::findFunctionSamples(Inst)
fn spl_find_function_samples(i: i32) -> i32 {
    if sp_is_probe_based && !spl_has_probe(i) { return -1; }
    let dl = inst_get_md(i, MDK_DBG);
    if dl < 0 { return spl_samples; }
    let k = spl_k(dl);
    let c = hm_get(spl_dil_cache, k, -1);
    if c >= 0 { return (c - 1) as i32; }
    let r = if sp_is_cs { sct_context_samples(dl) } else { spl_find_fs_for_dil(spl_samples, dl) };
    hm_put(spl_dil_cache, k, (r + 1) as i64);
    return r;
}
// findCalleeFunctionSamples
fn spl_find_callee_fs(cb: i32) -> i32 {
    let dl = inst_get_md(cb, MDK_DBG);
    if dl < 0 { return -1; }
    let callee = called_function(cb);
    let cname = if callee >= 0 { val_name(callee) } else { "" };
    if sp_is_cs { return sct_callee_context_samples(dl, cname); }
    let fs = spl_find_function_samples(cb);
    if fs < 0 { return -1; }
    let l, d = spl_callsite_id(dl);
    return spl_find_fs_at(fs, l, d, cname);
}
// pseudo probes: implemented in sample_profile_probe.goose; here only whether the instruction has one
fn spl_has_probe(i: i32) -> bool { pp_extract(i) }

// getInstWeight: (has weight, weight)
fn spl_inst_weight(i: i32) -> bool, u64 {
    if sp_is_probe_based {
        // getProbeWeight
        if !pp_extract(i) { return false, 0; }
        let pid = pp_id;
        let pdisc = pp_disc;
        let pf = pp_factor;
        let fs = spl_find_function_samples(i);
        if fs < 0 { return false, 0; }
        let ok, r = spfs_find_samples_at(fs, pid, pdisc);
        if !ok { return false, 0; }
        let samples = ((r as f32) * pf) as! u64;
        if spl_mark_samples_used(fs, pid, 0, samples) && rm_enabled(RK_ANALYSIS, "sample-profile") {
            rm_start(RK_ANALYSIS, "sample-profile", "AppliedSamples", inst_get_md(i, MDK_DBG), inst_parent(i));
            rm_str("Applied ");
            rm_nv("NumSamples", str(samples), -1);
            rm_str(" samples from profile (ProbeId=");
            rm_nv("ProbeId", str(pid), -1);
            if pdisc != 0 { rm_str("."); rm_nv("Discriminator", str(pdisc), -1); }
            rm_str(", Factor=");
            var fb: u8[>..] = [];
            spl_write_double_exp(fb, pf as f64);
            rm_nv("Factor", fb[..], -1);
            rm_str(", OriginalSamples=");
            rm_nv("OriginalSamples", str(r), -1);
            rm_str(")");
            rm_finish();
        }
        return true, samples;
    }
    let dl = inst_get_md(i, MDK_DBG);
    if dl < 0 { return false, 0; }
    let o = iop(i);
    if o == OP_BR || o == OP_CONDBR || o == OP_PHI || spl_is_intrinsic(i) { return false, 0; }
    if !sp_is_cs && is_callbase(i) && !spl_is_indirect_call(i) && spl_find_callee_fs(i) >= 0 { return true, 0; }
    // getInstWeightImpl
    let fs = spl_find_function_samples(i);
    if fs < 0 { return false, 0; }
    let off = spl_offset(dl);
    let d = if flag_bool("enable-fs-discriminator", false) { dil_discriminator(dl) } else { spl_base_disc(dl) };
    let ok, r = spfs_find_samples_at(fs, off, d);
    if ok && spl_mark_samples_used(fs, off, d, r) && rm_enabled(RK_ANALYSIS, "sample-profile") {
        rm_start(RK_ANALYSIS, "sample-profile", "AppliedSamples", dl, inst_parent(i));
        rm_str("Applied ");
        rm_nv("NumSamples", str(r), -1);
        rm_str(" samples from profile (offset: ");
        rm_nv("LineOffset", str(off), -1);
        if d != 0 { rm_str("."); rm_nv("Discriminator", str(d), -1); }
        rm_str(")");
        rm_finish();
    }
    return ok, r;
}

// SampleCoverageTracker: (FunctionSamples, location) -> count, the used records per FunctionSamples, TotalUsedSamples
var spl_cov = hm_new();
var spl_cov_n = hm_new();
var spl_cov_total: u64 = 0;
fn spl_cov_clear() { hm_clear(spl_cov); hm_clear(spl_cov_n); spl_cov_total = 0; }
// markSamplesUsed: true the first time
fn spl_mark_samples_used(fs: i32, line: u32, disc: u32, samples: u64) -> bool {
    let k = md5_hash_u64(str(fs, ":", line, ".", disc));
    let c = hm_get(spl_cov, k, 0) + 1;
    hm_put(spl_cov, k, c);
    if c == 1 {
        spl_cov_total += samples;
        hm_put(spl_cov_n, (fs as i64) as u64, hm_get(spl_cov_n, (fs as i64) as u64, 0) + 1);
        return true;
    }
    return false;
}
// countUsedRecords / countBodyRecords / countBodySamples (hot callsites only, callsiteIsHot)
recursive fn spl_cov_used_records(fs: i32, accs: bool) -> u64 {
    var n = hm_get(spl_cov_n, (fs as i64) as u64, 0) as u64;
    var c = spfs[fs].cs;
    while c >= 0 { if spl_cov_hot(spc[c].fs, accs) { n += spl_cov_used_records(spc[c].fs, accs); } c = spc[c].next; }
    return n;
}
recursive fn spl_cov_body_records(fs: i32, accs: bool) -> u64 {
    var n = spfs_body_size(fs) as u64;
    var c = spfs[fs].cs;
    while c >= 0 { if spl_cov_hot(spc[c].fs, accs) { n += spl_cov_body_records(spc[c].fs, accs); } c = spc[c].next; }
    return n;
}
recursive fn spl_cov_body_samples(fs: i32, accs: bool) -> u64 {
    var t: u64 = 0;
    var b = spfs[fs].body;
    while b >= 0 { t += spb[b].samples; b = spb[b].next; }
    var c = spfs[fs].cs;
    while c >= 0 { if spl_cov_hot(spc[c].fs, accs) { t += spl_cov_body_samples(spc[c].fs, accs); } c = spc[c].next; }
    return t;
}
fn spl_cov_hot(fs: i32, accs: bool) -> bool {
    let t = spfs[fs].total;
    if accs { return !psi_is_cold_count(t); }
    return psi_is_hot_count(t);
}

// raw_ostream << double (write_double, FloatStyle::Exponent: "%.6e")
fn spl_write_double_exp(out: u8[>..]&, v0: f64) {
    var v = v0;
    if v < 0.0 { out.push('-'); v = -v; }
    var e: i64 = 0;
    if v != 0.0 {
        while v >= 10.0 { v = v / 10.0; e++; }
        while v < 1.0 { v = v * 10.0; e--; }
    }
    var m = (v * 1000000.0 + 0.5) as u64;
    if m >= 10000000 { m = m / 10; e++; }
    format_u64_dec(out, m / 1000000);
    out.push('.');
    var frac = m % 1000000;
    var digits: u8[6] = [0, 0, 0, 0, 0, 0];
    for k in 6 { digits[5 - k] = ((frac % 10) as u8) + 48; frac = frac / 10; }
    for k in 6 { out.push(digits[k]); }
    out.push('e');
    if e < 0 { out.push('-'); e = -e; } else { out.push('+'); }
    if e < 10 { out.push('0'); }
    format_u64_dec(out, e as u64);
}
// getBlockWeight
fn spl_block_weight(bb: i32) -> bool, u64 {
    var mx: u64 = 0;
    var has = false;
    var i = block_first(bb);
    while i >= 0 {
        let ok, w = spl_inst_weight(i);
        if ok { if w > mx { mx = w; } has = true; }
        i = inst_next(i);
    }
    return has, mx;
}
// computeBlockWeights
fn spl_compute_block_weights(fv: i32) -> bool {
    var changed = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let ok, w = spl_block_weight(bb);
        if ok { spl_bw_set(bb, w); hm_put(spl_vb, spl_k(bb), 1); changed = true; }
        bb = block_next(bb);
    }
    return changed;
}

// computeDominanceAndLoopInfo
fn spl_compute_dom_and_loops(fv: i32) {
    dt_invalidate(fv, DT_DOM);
    dt_invalidate(fv, DT_POST);
    li_invalidate(fv);
    dt_get(fv, DT_DOM);
    dt_get(fv, DT_POST);
    li_get(fv);
    spl_has_dt = true;
}
// DominatorTree::getDescendants
fn spl_descendants(fv: i32, r: i32, out: i32[>..<]&) {
    out.resize(0);
    if !dt_has_node(DT_DOM, r) { return; }
    var wl: i32[>..<] = [];
    wl.push(r);
    while wl.len > 0 {
        let n = wl.pop();
        out.push(n);
        var c = dt_first_child(fv, DT_DOM, n);
        while c >= 0 { wl.push(c); c = dt_next_sibling(DT_DOM, c); }
    }
}
// findEquivalencesFor
fn spl_find_equivalences_for(fv: i32, bb1: i32, desc: const i32[:]) {
    let ec = spl_ec_get(bb1);
    var w = spl_bw_get(ec);
    for bb2 in desc {
        let is_dom_parent = dt_dominates_block(DT_POST, bb2, bb1);
        let same_loop = li_loop_for(bb1) == li_loop_for(bb2);
        if bb1 != bb2 && is_dom_parent && same_loop {
            hm_put(spl_ec, spl_k(bb2), ec as i64);
            if spl_vb_has(bb2) { hm_put(spl_vb, spl_k(ec), 1); }
            let w2 = spl_bw_get(bb2);
            if w2 > w { w = w2; }
        }
    }
    if ec == func_entry(block_func(ec)) { spl_bw_set(ec, spfs[spl_samples].head + 1); }
    else { spl_bw_set(ec, w); }
}
// findEquivalenceClasses
fn spl_find_equivalence_classes(fv: i32) {
    var desc: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        if !hm_has(spl_ec, spl_k(bb)) {
            hm_put(spl_ec, spl_k(bb), bb as i64);
            spl_descendants(fv, bb, desc);
            spl_find_equivalences_for(fv, bb, desc[..]);
        }
        bb = block_next(bb);
    }
    bb = func_first_block(fv);
    while bb >= 0 {
        let e = spl_ec_get(bb);
        if bb != e { spl_bw_set(bb, spl_bw_get(e)); }
        bb = block_next(bb);
    }
}

fn spl_preds_n(b: i32) -> i64 { hm_get(spl_pred_n, spl_k(b), 0) }
fn spl_pred(b: i32, k: i64) -> i32 { spl_adj[hm_get(spl_pred_at, spl_k(b), 0) + k] }
fn spl_succs_n(b: i32) -> i64 { hm_get(spl_succ_n, spl_k(b), 0) }
fn spl_succ(b: i32, k: i64) -> i32 { spl_adj[hm_get(spl_succ_at, spl_k(b), 0) + k] }

// buildEdges
fn spl_build_edges(fv: i32) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        let ps = spl_adj.len;
        each_pred(bb) { p =>
            var dup = false;
            for j in ps..spl_adj.len { if spl_adj[j] == p { dup = true; } }
            if !dup { spl_adj.push(p); }
        };
        hm_put(spl_pred_at, spl_k(bb), ps);
        hm_put(spl_pred_n, spl_k(bb), spl_adj.len - ps);
        let ss = spl_adj.len;
        let ns = block_nsucc(bb);
        for k in ns {
            let s = block_succ(bb, k);
            var dup = false;
            for j in ss..spl_adj.len { if spl_adj[j] == s { dup = true; } }
            if !dup { spl_adj.push(s); }
        }
        hm_put(spl_succ_at, spl_k(bb), ss);
        hm_put(spl_succ_n, spl_k(bb), spl_adj.len - ss);
        bb = block_next(bb);
    }
}

// visitEdge
var spl_nunknown: i64 = 0;
var spl_unk_a: i32 = -1;
var spl_unk_b: i32 = -1;
fn spl_visit_edge(a: i32, b: i32) -> u64 {
    if !spl_ve_has(a, b) { spl_nunknown++; spl_unk_a = a; spl_unk_b = b; return 0; }
    return spl_ew_get(a, b);
}
// propagateThroughEdges
fn spl_propagate_through_edges(fv: i32, update_block_count: bool) -> bool {
    var changed = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let ec = spl_ec_get(bb);
        for i in 2 {
            var total: u64 = 0;
            spl_nunknown = 0;
            var ntotal: i64 = 0;
            var self_a: i32 = -1;
            var self_b: i32 = -1;
            var single_a: i32 = -1;
            var single_b: i32 = -1;
            if i == 0 {
                ntotal = spl_preds_n(bb);
                for k in ntotal {
                    let p = spl_pred(bb, k);
                    total += spl_visit_edge(p, bb);
                    if p == bb { self_a = p; self_b = bb; }
                }
                if ntotal == 1 { single_a = spl_pred(bb, 0); single_b = bb; }
            } else {
                ntotal = spl_succs_n(bb);
                for k in ntotal { total += spl_visit_edge(bb, spl_succ(bb, k)); }
                if ntotal == 1 { single_a = bb; single_b = spl_succ(bb, 0); }
            }
            if spl_nunknown <= 1 {
                let bbw = spl_bw_get(ec);
                if spl_nunknown == 0 {
                    if !spl_vb_has(ec) {
                        if total > bbw { spl_bw_set(ec, total); changed = true; }
                    } else if ntotal == 1 && spl_ew_get(single_a, single_b) < spl_bw_get(ec) {
                        spl_ew_set(single_a, single_b, spl_bw_get(ec));
                        changed = true;
                    }
                } else if spl_nunknown == 1 && spl_vb_has(ec) {
                    let ua = spl_unk_a;
                    let ub = spl_unk_b;
                    if bbw >= total { spl_ew_set(ua, ub, bbw - total); } else { spl_ew_set(ua, ub, 0); }
                    let other = if i == 0 { spl_ec_get(ua) } else { spl_ec_get(ub) };
                    if spl_vb_has(other) && spl_ew_get(ua, ub) > spl_bw_get(other) { spl_ew_set(ua, ub, spl_bw_get(other)); }
                    hm_put(spl_ve, hk2(ua, ub), 1);
                    changed = true;
                }
            } else if spl_vb_has(ec) && spl_bw_get(ec) == 0 {
                if i == 0 {
                    for k in spl_preds_n(bb) { let p = spl_pred(bb, k); spl_ew_set(p, bb, 0); hm_put(spl_ve, hk2(p, bb), 1); }
                } else {
                    for k in spl_succs_n(bb) { let s = spl_succ(bb, k); spl_ew_set(bb, s, 0); hm_put(spl_ve, hk2(bb, s), 1); }
                }
            } else if self_a >= 0 && spl_vb_has(ec) {
                let bbw = spl_bw_get(bb);
                if bbw >= total { spl_ew_set(self_a, self_b, bbw - total); } else { spl_ew_set(self_a, self_b, 0); }
                hm_put(spl_ve, hk2(self_a, self_b), 1);
                changed = true;
            }
            if update_block_count && total > 0 && !spl_vb_has(ec) {
                hm_put(spl_vb, spl_k(ec), 1);
                spl_bw_set(ec, total);
                changed = true;
            }
        }
        bb = block_next(bb);
    }
    return changed;
}
// propagateWeights
fn spl_propagate_weights(fv: i32) {
    if spo_use_profi { spl_apply_profi(fv); return; }
    var bb = func_first_block(fv);
    while bb >= 0 {
        let l = li_loop_for(bb);
        if l >= 0 {
            let h = loop_header(l);
            if h >= 0 && spl_bw_get(bb) > spl_bw_get(h) { spl_bw_set(h, spl_bw_get(bb)); }
        }
        bb = block_next(bb);
    }
    var it: u64 = 0;
    var changed = true;
    while changed && it < spo_max_prop_iter { it++; changed = spl_propagate_through_edges(fv, false); }
    if changed { it++; }
    hm_clear(spl_ve);
    changed = true;
    while changed && it < spo_max_prop_iter { it++; changed = spl_propagate_through_edges(fv, false); }
    if changed { it++; }
    changed = true;
    while changed && it < spo_max_prop_iter { it++; changed = spl_propagate_through_edges(fv, true); }
}
// propagateWeights with profi: SampleProfileInference<Function>::apply (createFlowFunction, findUnlikelyJumps)
fn spl_apply_profi(fv: i32) {
    // the sample block weights
    var sbw = hm_new();
    var bb = func_first_block(fv);
    while bb >= 0 { let ok, w = spl_block_weight(bb); if ok { hm_put(sbw, spl_k(bb), w as! i64); } bb = block_next(bb); }
    // Reachable (from the entry) and InverseReachable (from the exits)
    var reach = hm_new();
    var st: i32[>..<] = [];
    st.push(func_entry(fv));
    hm_put(reach, spl_k(func_entry(fv)), 1);
    while st.len > 0 {
        let b = st.pop();
        for k in block_nsucc(b) { let sb = block_succ(b, k); if !hm_has(reach, spl_k(sb)) { hm_put(reach, spl_k(sb), 1); st.push(sb); } }
    }
    var ireach = hm_new();
    bb = func_first_block(fv);
    while bb >= 0 {
        if block_nsucc(bb) == 0 && !hm_has(ireach, spl_k(bb)) {
            hm_put(ireach, spl_k(bb), 1);
            st.push(bb);
            while st.len > 0 {
                let b = st.pop();
                each_pred(b) { p => if !hm_has(ireach, spl_k(p)) { hm_put(ireach, spl_k(p), 1); st.push(p); } };
            }
        }
        bb = block_next(bb);
    }
    var blocks: i32[>..<] = [];
    var index = hm_new();
    bb = func_first_block(fv);
    while bb >= 0 {
        if hm_has(reach, spl_k(bb)) && hm_has(ireach, spl_k(bb)) { hm_put(index, spl_k(bb), blocks.len); blocks.push(bb); }
        bb = block_next(bb);
    }
    hm_clear(spl_bw);
    hm_clear(spl_ew);
    var has = false;
    for b in blocks { let w = hm_get(sbw, spl_k(b), 0); if w > 0 { has = true; spl_bw_set(b, w as! u64); } }
    if blocks.len <= 1 || !has { return; }
    // createFlowFunction
    pf_reset();
    for b in blocks {
        if hm_has(sbw, spl_k(b)) { pf_add_block(hm_get(sbw, spl_k(b), 0) as! u64, false); } else { pf_add_block(0, true); }
    }
    for b in blocks {
        for k in spl_succs_n(b) {
            let sb = spl_succ(b, k);
            if !hm_has(index, spl_k(sb)) { continue; }
            pf_add_jump(hm_get(index, spl_k(b), 0) as u64, hm_get(index, spl_k(sb), 0) as u64, 0, true);
        }
    }
    pf_link();
    // findUnlikelyJumps
    for j in pfj_src.len {
        let b = blocks[pfj_src[j] as i64];
        let sb = blocks[pfj_dst[j] as i64];
        let ti = block_terminator(b);
        let n = spl_succs_n(b);
        if n == 2 && spl_succ(b, 1) == sb && iop(ti) == OP_INVOKE { pfj_unlikely[j] = true; }
        let sti = block_terminator(sb);
        if term_nsucc(sti) == 0 && iop(sti) == OP_UNREACHABLE { pfj_unlikely[j] = true; }
    }
    pf_entry = 0;
    for k in pf_nblocks() { if pf_is_entry(k) { pf_entry = k as u64; break; } }
    if pf_entry != 0 { sp_not_ported("profi: an entry block that is not the first block"); }
    if pfb_weight[0] == 0 && !pfb_unknown[0] { pfb_weight[0] = 1; pfb_unknown[0] = false; }
    pf_apply_flow_inference();
    for k in blocks.len { spl_bw_set(blocks[k], pfb_flow[k]); }
    for j in pfj_src.len { spl_ew_set(blocks[pfj_src[j] as i64], blocks[pfj_dst[j] as i64], pfj_flow[j]); }
}

// Function::setEntryCount(Count, &Imports)
fn spl_set_entry_count_imports(f: i32, n: u64, guids: u64[>..<]&) {
    var g: u64[>..<] = [];
    for x in guids { g.push(x); }
    sort(g);
    var opsv: i32[>..<] = [];
    opsv.push(md_string("function_entry_count"));
    opsv.push(md_value(c_int(T_I64, n as! i64)));
    for x in g { opsv.push(md_value(c_int(T_I64, x as! i64))); }
    glob_set_md(f, MDK_PROF, md_get(MK_TUPLE, -1, opsv, false));
}

// computeAndPropagateWeights (initWeightPropagation, finalizeWeightPropagation)
fn spl_compute_and_propagate(fv: i32, guids: u64[>..<]&) -> bool {
    var changed = guids.len != 0;
    if spl_compute_block_weights(fv) { changed = true; }
    if changed {
        spl_set_entry_count_imports(fv, spfs[spl_samples].head + 1, guids);
        if !spo_use_profi {
            spl_compute_dom_and_loops(fv);
            spl_find_equivalence_classes(fv);
        }
        spl_build_edges(fv);
        spl_propagate_weights(fv);
        if spo_use_profi {
            let e = func_entry(fv);
            if spl_bw_get(e) > 0 { spl_set_entry_count_imports(fv, spl_bw_get(e), guids); }
        }
    }
    return changed;
}
