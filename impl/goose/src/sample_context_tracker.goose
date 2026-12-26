// The context trie of CS sample profiles: port of llvm/lib/Transforms/IPO/SampleContextTracker.cpp
// (ContextTrieNode, SampleContextTracker: the constructor, populateFuncToCtxtMap, getCalleeContextSamplesFor,
// getIndirectCalleeContextSamplesFor, getContextSamplesFor, getBaseSamplesFor, markContextSamplesInlined,
// getContextFor, getOrCreateContextPath, promoteMergeContextSamplesTree, mergeContextNode, moveContextSamples,
// createContextLessProfileMap) and llvm/include/llvm/Transforms/IPO/SampleContextTracker.h.
//
// A node's AllChildContext (a std::map keyed by SampleContextFrame::getHashCode) is an ivec of child node ids
// sorted by that hash. LLVM moves a subtree by copying it into the new parent's map and then destroying the old
// copy; here the node ids are re-parented, which is the same as long as the old copy is never visited again
// (moveContextSamples is only reached through promoteMergeContextSamplesTree, which removes or clears it).
import std;
import ir;
import irutil;
import flags;
import scev;
import md5;
import dinfo;
import mem2reg;
import ivec;
import sample_prof;
import sample_prof_reader;

struct Ctn { parent: i32, fid: i32, fs: i32, line: u32, disc: u32, hash: u64, children: i32, dead: bool }
var ctn: Ctn[>..];
var ctn_root: i32 = -1;
var sct_node_of = hm_new();        // ProfileToNodeMap: FunctionSamples -> node
var sct_f2c_fid: i32[>..];         // FuncToCtxtProfiles: function -> its context profiles (runs in sct_f2c_list)
var sct_f2c_at = hm_new();         // function hash -> index in sct_f2c_fid
var sct_f2c_items: i32[>..];       // (index, fs) pairs flattened: index list
var sct_f2c_fs: i32[>..];
var sct_active: bool = false;

fn ctn_new(parent: i32, fid: i32, fs: i32, line: u32, disc: u32) -> i32 {
    ctn.push(Ctn { parent: parent, fid: fid, fs: fs, line: line, disc: disc, hash: sp_frame_hash(fid, line, disc),
                   children: spv_new(), dead: false });
    return (ctn.len - 1) as i32;
}
// the position of hash h among n's children: (found, index)
fn ctn_find(n: i32, h: u64) -> bool, i64 {
    let s = ctn[n].children;
    for k in spv_len(s) {
        let c = spv_get(s, k);
        if ctn[c].hash == h { return true, k; }
        if ctn[c].hash > h { return false, k; }
    }
    return false, spv_len(s);
}
// getChildContext(CallSite, ChildName) (ChildName empty: getHottestChildContext)
fn ctn_child(n: i32, line: u32, disc: u32, fid: i32) -> i32 {
    if spid_empty(fid) { return ctn_hottest_child(n, line, disc); }
    let f, k = ctn_find(n, sp_frame_hash(fid, line, disc));
    if !f { return -1; }
    return spv_get(ctn[n].children, k);
}
fn ctn_hottest_child(n: i32, line: u32, disc: u32) -> i32 {
    var best: i32 = -1;
    var mx: u64 = 0;
    let s = ctn[n].children;
    for k in spv_len(s) {
        let c = spv_get(s, k);
        if ctn[c].line != line || ctn[c].disc != disc { continue; }
        let fs = ctn[c].fs;
        if fs < 0 { continue; }
        if spfs[fs].total > mx { best = c; mx = spfs[fs].total; }
    }
    return best;
}
// getOrCreateChildContext
fn ctn_get_or_create_child(n: i32, line: u32, disc: u32, fid: i32) -> i32 {
    let h = sp_frame_hash(fid, line, disc);
    let f, k = ctn_find(n, h);
    if f { return spv_get(ctn[n].children, k); }
    let c = ctn_new(n, fid, -1, line, disc);
    spv_insert(ctn[n].children, k, c);
    return c;
}
// insert an existing node as a child of n (moveContextSamples's AllChildContext[Hash] = NodeToMove)
fn ctn_insert_child(n: i32, c: i32) {
    let f, k = ctn_find(n, ctn[c].hash);
    if f { sp_not_ported("SampleContextTracker: moving a context onto an existing node"); }
    spv_insert(ctn[n].children, k, c);
}
// removeChildContext
fn ctn_remove_child(n: i32, line: u32, disc: u32, fid: i32) {
    let f, k = ctn_find(n, sp_frame_hash(fid, line, disc));
    if !f { return; }
    spv_erase_range(ctn[n].children, k, k + 1);
}

// the trie in breadth-first order (SampleContextTracker::Iterator)
fn sct_bfs(out: i32[>..<]&) {
    out.resize(0);
    out.push(ctn_root);
    var k: i64 = 0;
    while k < out.len {
        let n = out[k];
        k++;
        let s = ctn[n].children;
        for j in spv_len(s) { out.push(spv_get(s, j)); }
    }
}

// getOrCreateContextPath(Context, AllowCreate)
fn sct_context_path(fs: i32, create: bool) -> i32 {
    var node = ctn_root;
    var line: u32 = 0;
    var disc: u32 = 0;
    for k in spfs[fs].nctx as i64 {
        let fr = spfr[(spfs[fs].ctx as i64) + k];
        if node < 0 { return -1; }
        node = if create { ctn_get_or_create_child(node, line, disc, fr.fid) } else { ctn_child(node, line, disc, fr.fid) };
        line = fr.line;
        disc = fr.disc;
    }
    return node;
}

fn sct_f2c_add(fid: i32, fs: i32) {
    let h = spid_hash(fid);
    var j = hm_get(sct_f2c_at, h, -1);
    if j < 0 { j = sct_f2c_fid.len; sct_f2c_fid.push(fid); hm_put(sct_f2c_at, h, j); }
    sct_f2c_items.push(j as i32);
    sct_f2c_fs.push(fs);
}

// SampleContextTracker(Profiles)
fn sct_build() {
    ctn.resize(0);
    hm_clear(sct_node_of);
    sct_f2c_fid.resize(0); hm_clear(sct_f2c_at); sct_f2c_items.resize(0); sct_f2c_fs.resize(0);
    ctn_root = ctn_new(-1, 0, -1, 0, 0);
    var l: i32[>..<] = [];
    spm_list(l);
    for fs in l {
        let n = sct_context_path(fs, true);
        if ctn[n].fs >= 0 { sp_not_ported("SampleContextTracker: two profiles with one context"); }
        ctn[n].fs = fs;
    }
    // populateFuncToCtxtMap
    var order: i32[>..<] = [];
    sct_bfs(order);
    for n in order {
        let fs = ctn[n].fs;
        if fs >= 0 {
            spfs[fs].state = SPC_RAW;
            hm_put(sct_node_of, (fs as i64) as u64, n as i64);
            sct_f2c_add(ctn[n].fid, fs);
        }
    }
    sct_active = true;
}
fn sct_node_for_profile(fs: i32) -> i32 { hm_get(sct_node_of, (fs as i64) as u64, -1) as i32 }

// getContextFor(DIL)
var sct_s_line: u32[>..];
var sct_s_disc: u32[>..];
var sct_s_fid: i32[>..];
fn sct_scope_name(dl: i32) -> const u8[:] {
    let sp = di_scope_subprogram(di_slot(dl, "scope"));
    if sp < 0 { return ""; }
    let ln = di_str(sp, "linkageName");
    if ln.len > 0 { return ln; }
    return di_str(sp, "name");
}
fn sct_context_for_dil(dl0: i32) -> i32 {
    sct_s_line.resize(0); sct_s_disc.resize(0); sct_s_fid.resize(0);
    var prev = dl0;
    var dl = di_slot(dl0, "inlinedAt");
    while dl >= 0 {
        let l, d = sct_callsite_id(dl);
        sct_s_line.push(l); sct_s_disc.push(d);
        sct_s_fid.push(sp_rep_in_format(sct_scope_name(prev)));
        prev = dl;
        dl = di_slot(dl, "inlinedAt");
    }
    sct_s_line.push(0); sct_s_disc.push(0);
    sct_s_fid.push(sp_rep_in_format(sct_scope_name(prev)));
    var node = ctn_root;
    var i = sct_s_line.len;
    i--;
    while i >= 0 && node >= 0 {
        node = ctn_child(node, sct_s_line[i], sct_s_disc[i], sct_s_fid[i]);
        i--;
    }
    if i < 0 { return node; }
    return -1;
}
// FunctionSamples::getCallSiteIdentifier(DIL) without ProfileIsFS (set by sample_profile.goose)
var sct_callsite_probe: bool = false;
fn sct_callsite_id(dl: i32) -> u32, u32 {
    let d = sct_discriminator(dl);
    if sp_is_probe_based {
        let idx = if (d & 0x10000000) != 0 { (d >> 3) & 0x1FFF } else { (d >> 3) & 0xFFFF };
        return idx, 0;
    }
    let sp = di_scope_subprogram(di_slot(dl, "scope"));
    let sl = if sp >= 0 { di_int(sp, "line") } else { 0 };
    let off = ((di_int(dl, "line") - sl) & 0xffff) as u32;
    // getBaseDiscriminator
    var bd: u32 = 0;
    if (d & 0x7) == 0x7 && (d & 0xFFFFFFF8) != 0 {
        bd = if (d & 0x10000000) != 0 { (d >> 16) & 0x7 } else if (d & 0x10000000) != 0 { 0 } else { (d >> 3) & 0xFFFF };
        if (d & 0x10000000) == 0 { bd = (d >> 3) & 0xFFFF; }
    } else {
        if (d & 1) != 0 { bd = 0; }
        else { let u = d >> 1; bd = if (u & 0x20) != 0 { ((u >> 1) & 0xfe0) | (u & 0x1f) } else { u & 0x1f }; }
    }
    return off, bd;
}
fn sct_discriminator(dl: i32) -> u32 {
    let sc = di_slot(dl, "scope");
    if sc >= 0 && di_kind(sc) == DIK_LEXICALBLOCKFILE { return di_int(sc, "discriminator") as! u32; }
    return 0;
}

// getCalleeContextSamplesFor(Inst, CalleeName): -1 none
fn sct_callee_context_samples(dl: i32, callee: const u8[:]) -> i32 {
    let fid = sp_rep_in_format(callee[..sp_canonical_len(callee, 1, false)]);
    let cc = sct_context_for_dil(dl);
    if cc < 0 { return -1; }
    let l, d = sct_callsite_id(dl);
    let n = ctn_child(cc, l, d, fid);
    if n < 0 { return -1; }
    return ctn[n].fs;
}
// getIndirectCalleeContextSamplesFor(DIL)
fn sct_indirect_callee_samples(dl: i32, out: i32[>..<]&) {
    out.resize(0);
    let cn = sct_context_for_dil(dl);
    if cn < 0 { sp_not_ported("SampleContextTracker: an indirect call without a context node (LLVM dereferences null)"); }
    let l, d = sct_callsite_id(dl);
    let s = ctn[cn].children;
    for k in spv_len(s) {
        let c = spv_get(s, k);
        if ctn[c].line != l || ctn[c].disc != d { continue; }
        if ctn[c].fs >= 0 { out.push(ctn[c].fs); }
    }
}
// getContextSamplesFor(DIL)
fn sct_context_samples(dl: i32) -> i32 {
    let n = sct_context_for_dil(dl);
    if n < 0 { return -1; }
    let fs = ctn[n].fs;
    if fs >= 0 && ctn[n].parent != ctn_root { spfs[fs].state = spfs[fs].state | SPC_INLINED; }
    return fs;
}
// markContextSamplesInlined
fn sct_mark_inlined(fs: i32) { spfs[fs].state = spfs[fs].state | SPC_INLINED; }

// mergeContextNode(FromNode, ToNode)
fn sct_merge_node(from: i32, to: i32) {
    let fsf = ctn[from].fs;
    let fst = ctn[to].fs;
    if fsf >= 0 && fst >= 0 {
        let _ = spfs_merge(fst, fsf, 1);
        spfs[fst].state = spfs[fst].state | SPC_SYNTHETIC;
        spfs[fsf].state = spfs[fsf].state | SPC_MERGED;
        if (spfs[fsf].attrs & SPA_SHOULD_BE_INLINED) != 0 { spfs[fst].attrs = spfs[fst].attrs | SPA_SHOULD_BE_INLINED; }
    } else if fsf >= 0 {
        ctn[to].fs = fsf;
        hm_put(sct_node_of, (fsf as i64) as u64, to as i64);
        spfs[fsf].state = spfs[fsf].state | SPC_SYNTHETIC;
    }
}
// moveContextSamples(ToNodeParent, CallSite, NodeToMove)
fn sct_move(to_parent: i32, line: u32, disc: u32, node: i32) -> i32 {
    ctn[node].line = line;
    ctn[node].disc = disc;
    ctn[node].hash = sp_frame_hash(ctn[node].fid, line, disc);
    ctn_insert_child(to_parent, node);
    ctn[node].parent = to_parent;
    var q: i32[>..<] = [];
    q.push(node);
    var k: i64 = 0;
    while k < q.len {
        let n = q[k];
        k++;
        let fs = ctn[n].fs;
        if fs >= 0 { hm_put(sct_node_of, (fs as i64) as u64, n as i64); spfs[fs].state = spfs[fs].state | SPC_SYNTHETIC; }
        let s = ctn[n].children;
        for j in spv_len(s) { let c = spv_get(s, j); ctn[c].parent = n; q.push(c); }
    }
    return node;
}
// promoteMergeContextSamplesTree(FromNode, ToNodeParent): the children of a merged node are walked from a copy on
// sct_stk (the recursion keeps no growable local)
var sct_stk: i32[>..];
recursive fn sct_promote_merge(from: i32, to_parent: i32) -> i32 {
    var nl: u32 = 0;
    var nd: u32 = 0;
    let ol = ctn[from].line;
    let od = ctn[from].disc;
    let from_parent = ctn[from].parent;
    let to_root = to_parent == ctn_root;
    if !to_root { nl = ol; nd = od; }
    var to = ctn_child(to_parent, nl, nd, ctn[from].fid);
    if to < 0 {
        // the node leaves its old parent's map first (LLVM copies it, then removes the old copy below)
        // (not at the root, the old copy stays in its parent's map until the caller clears it)
        if to_root { ctn_remove_child(from_parent, ol, od, ctn[from].fid); }
        to = sct_move(to_parent, nl, nd, from);
        return to;
    }
    sct_merge_node(from, to);
    let base = sct_stk.len;
    let s = ctn[from].children;
    for j in spv_len(s) { sct_stk.push(spv_get(s, j)); }
    let top = sct_stk.len;
    var j = base;
    while j < top {
        let _ = sct_promote_merge(sct_stk[j], to);
        j++;
    }
    sct_stk.resize(base);
    spv_clear(ctn[from].children);
    if to_root { ctn_remove_child(from_parent, ol, od, ctn[to].fid); }
    return to;
}

// getBaseSamplesFor(Name, MergeContext = true)
fn sct_base_samples_for(fid: i32) -> i32 {
    var node = ctn_child(ctn_root, 0, 0, fid);
    let j = hm_get(sct_f2c_at, spid_hash(fid), -1);
    if j >= 0 {
        for k in sct_f2c_items.len {
            if sct_f2c_items[k] != (j as i32) { continue; }
            let cs = sct_f2c_fs[k];
            if (spfs[cs].state & (SPC_INLINED | SPC_MERGED)) != 0 { continue; }
            let from = sct_node_for_profile(cs);
            if from == node { continue; }
            let to = sct_promote_merge(from, ctn_root);
            node = to;
        }
    }
    if node < 0 { return -1; }
    return ctn[node].fs;
}

// createContextLessProfileMap(ContextLessProfiles)
fn sct_context_less_profiles(out_map: i32) {
    var order: i32[>..<] = [];
    sct_bfs(order);
    for n in order {
        let fs = ctn[n].fs;
        if fs < 0 { continue; }
        let h = spid_hash(ctn[n].fid);
        var o = spmm_find(out_map, h);
        if o < 0 { o = spfs_new(); spfs[o].fid = ctn[n].fid; spmm_insert(out_map, h, o); }
        let _ = spfs_merge(o, fs, 1);
    }
}
