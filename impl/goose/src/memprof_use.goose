// memprof-use: port of llvm/lib/Transforms/Instrumentation/MemProfUse.cpp (MemProfUsePass::run, readMemprof,
// handleAllocSite, handleCallSite, addCallStack, computeStackId, stackFrameIncludesInlinedCallStack,
// isAllocationWithHotColdVariant, addVPMetadata, the -memprof-print-match-info output) with the profile-use half of
// llvm/lib/Analysis/MemoryProfileInfo.cpp (CallStackTrie: addCallStack, buildAndAttachMIBMetadata, buildMIBNodes,
// createMIBNode, saveFilteredNewMIBNodes, collectContextInfo, convertHotToNotCold, addSingleAllocTypeAttribute) and
// llvm/lib/ProfileData/MemProfCommon.cpp (getAllocType, computeFullStackId).
// Not ported (fail loudly): -memprof-salvage-stale-profile (undrifting), -memprof-annotate-static-data-prefix, a
// non-default -memprof-lifetime-access-density-cold-threshold, -pass-remarks for memprof (remarks are not emitted).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import scev;
import dinfo;
import mem2reg;
import tli;
import gen_tli;
import md5;
import blake3;
import instrprof_reader;
import memprof_reader;
import pgo_use;
import inline_function;
import memprof_ccg;
import memprof_ccg_build;

fn mpu_np(what: const u8[:]) { fatal(str("opt: memprof-use: ", what, " is not supported by the Goose opt")); }

// computeStackId(Function, LineOffset, Column)
fn mpu_stack_id(f: u64, line: u64, col: u64) -> u64 {
    b3_in.resize(0);
    b3_add_u64(f); b3_add_u32(line); b3_add_u32(col);
    return blake3_u64();
}
fn mpu_frame_id(k: i64) -> u64 { mpu_stack_id(mrf_func[k], mrf_line[k], mrf_col[k]) }
// computeFullStackId over the frames [first, first + n)
fn mpu_full_stack_id(first: i64, n: i64) -> u64 {
    b3_in.resize(0);
    for k in first..first + n { b3_add_u64(mrf_func[k]); b3_add_u32(mrf_line[k]); b3_add_u32(mrf_col[k]); }
    return blake3_u64();
}

// getAllocType(TotalLifetimeAccessDensity, AllocCount, TotalLifetime)
fn mpu_alloc_type(a: i64) -> u8 {
    let tlad = mra_val(a, MR_TOTAL_LIFETIME_ACCESS_DENSITY);
    let cnt = mra_val(a, MR_ALLOC_COUNT);
    let tl = mra_val(a, MR_TOTAL_LIFETIME);
    let dthr: f32 = 0.05;
    let cold_thr = (flag_int("memprof-ave-lifetime-cold-threshold", 200) * 1000) as u64;
    let fc: f32 = cnt;
    let d: f32 = tlad;
    let l: f32 = tl;
    let cthr: f32 = (cold_thr & 0xFFFFFFFF);
    if d / fc / 100 < dthr && l / fc >= cthr { return CG_COLD; }
    if flag_bool("memprof-use-hot-hints", false) {
        let hthr: f32 = flag_int("memprof-min-ave-lifetime-access-density-hot-threshold", 1000);
        if d / fc / 100 > hthr { return CG_HOT; }
    }
    return CG_NOTCOLD;
}

fn mpu_includes_all_ctx_size_info() -> bool {
    flag_bool("memprof-report-hinted-sizes", false) || flag_bool("memprof-keep-context-size-info", false) ||
    flag_int("memprof-cloning-cold-threshold", 100) < 100
}
fn mpu_record_ctx_size_info() -> bool {
    mpu_includes_all_ctx_size_info() || flag_int("memprof-min-percent-max-cold-size", 100) < 100 ||
    flag_int("memprof-callsite-cold-threshold", 100) < 100
}

// ---------------------------------------------------------------------------------------------
// CallStackTrie (built from profile data)

struct MtNode { types: u8, callers: i32, ctx: i32 }   // callers: (stack id, node) pairs sorted by id; ctx: (id, size, type) triples
var mt_nodes: MtNode[>..];
var mt_alloc: i32 = -1;
var mt_alloc_id: u64 = 0;
var mt_max_cold: u64 = 0;

fn mt_reset() { mt_nodes.resize(0); mt_alloc = -1; mt_alloc_id = 0; }
fn mt_new(t: u8) -> i32 { mt_nodes.push(MtNode { types: t, callers: cgl_new(), ctx: cgl_new() }); return (mt_nodes.len - 1) as i32; }

// addCallStack(AllocType, StackIds = mpu_ids, ContextSizeInfo = one (id, size) pair or none)
var mpu_ids: u64[>..];
fn mt_add_call_stack(at: u8, has_csi: bool, fsid: u64, size: u64) {
    var cur: i32 = -1;
    for k in mpu_ids.len {
        let sid = mpu_ids[k];
        if k == 0 {
            if mt_alloc >= 0 { mt_nodes[mt_alloc].types |= at; } else { mt_alloc_id = sid; mt_alloc = mt_new(at); }
            cur = mt_alloc;
            continue;
        }
        let cl = mt_nodes[cur].callers;
        var pos: i64 = 0;
        while pos < cgl_n(cl) && (cgl_at(cl, pos) as! u64) < sid { pos += 2; }
        if pos < cgl_n(cl) && (cgl_at(cl, pos) as! u64) == sid {
            cur = cgl_at(cl, pos + 1) as i32;
            mt_nodes[cur].types |= at;
            continue;
        }
        let nn = mt_new(at);
        cgl_insert_at(cl, pos, sid as! i64);
        cgl_insert_at(cl, pos + 1, nn as i64);
        cur = nn;
    }
    if has_csi {
        let c = mt_nodes[cur].ctx;
        cgl_push(c, fsid as! i64); cgl_push(c, size as! i64); cgl_push(c, at as i64);
    }
}
// collectContextInfo: appended to mt_cbuf
var mt_cbuf: i64[>..];
recursive fn mt_collect(n: i32) {
    let c = mt_nodes[n].ctx;
    for k in cgl_n(c) { mt_cbuf.push(cgl_at(c, k)); }
    let cl = mt_nodes[n].callers;
    var q: i64 = 0;
    while q < cgl_n(cl) { mt_collect(cgl_at(cl, q + 1) as i32); q += 2; }
}
recursive fn mt_hot_to_notcold(n: i32) {
    if (mt_nodes[n].types & CG_HOT) != 0 { mt_nodes[n].types = (mt_nodes[n].types & ~CG_HOT) | CG_NOTCOLD; }
    let cl = mt_nodes[n].callers;
    var q: i64 = 0;
    while q < cgl_n(cl) { mt_hot_to_notcold(cgl_at(cl, q + 1) as i32); q += 2; }
}
fn mt_md_i64(x: u64) -> i32 { md_value(c_int(T_I64, x as! i64)) }

var mt_stack: u64[>..];     // MIBCallStack
var mt_mibs: i32[>..];      // MIB node stack (each level's NewMIBNodes start at its mark)
var mt_total: u64 = 0;       // the TotalBytes / ColdBytes accumulators of the current level
var mt_cold: u64 = 0;

// createMIBNode(MIBCallStack, AllocType, ContextInfo = mt_cbuf[cb..]): pushed to mt_mibs
fn mt_create_mib(at: u8, cb: i64) {
    var sv: i32[>..<] = [];
    for id in mt_stack { sv.push(mt_md_i64(id)); }
    let stack = md_get(MK_TUPLE, -1, sv, false);
    let ats = md_string(at_string(at as i64));
    var payload: i32[>..<] = [];
    payload.push(stack);
    payload.push(ats);
    var k = cb;
    while k < mt_cbuf.len {
        let fsid = mt_cbuf[k] as! u64;
        let size = mt_cbuf[k + 1] as! u64;
        k += 3;
        mt_total += size;
        var large = false;
        if at == CG_COLD {
            mt_cold += size;
            let pct = flag_int("memprof-min-percent-max-cold-size", 100);
            if mt_max_cold > 0 && pct < 100 && size * 100 >= mt_max_cold * (pct as u64) { large = true; }
        }
        if mpu_includes_all_ctx_size_info() || large {
            let a = mt_md_i64(fsid);
            let b = mt_md_i64(size);
            let pr: i32[2] = [a, b];
            payload.push(md_get(MK_TUPLE, -1, pr[..], false));
        }
    }
    mt_mibs.push(md_get(MK_TUPLE, -1, payload, false));
}

fn mt_emit_removed(mib: i32, tag: const u8[:], extra: const u8[:]) {
    for k in 2..(mds[mib].nops as i64) {
        let pr = md_op(mib, k);
        write_stderr(str("MemProf hinting: Total size for ", tag, " non-cold full allocation context hash ", md_cint_u64(md_op(pr, 0)),
                         extra, ": ", md_cint_u64(md_op(pr, 1)), "\n"));
    }
}
// format(" for %5.2f%% cold bytes", PercentCold)
fn mt_percent_str(cold: u64, total: u64) -> u8[>..] {
    let pc: f64 = (cold as f64) * 100.0 / (total as f64);
    let scaled = (pc * 100.0 + 0.5) as i64;
    var r: u8[>..] = [];
    var ip: u8[>..] = [];
    ip.append(str(scaled / 100));
    r.append(" for ");
    for k in 5 - 3 - ip.len { r.push(' '); }
    r.append(ip);
    r.push('.');
    let fr = scaled % 100;
    if fr < 10 { r.push('0'); }
    r.append(str(fr));
    r.append("% cold bytes");
    return r;
}

// saveFilteredNewMIBNodes(NewMIBNodes = mt_mibs[mark..], SavedMIBNodes = mt_mibs[..mark])
fn mt_save_filtered(mark: i64, caller_len: i64, total: u64, cold: u64) {
    var newn: i32[>..<] = [];
    for k in mark..mt_mibs.len { newn.push(mt_mibs[k]); }
    mt_mibs.resize(mark);
    let ccp = flag_int("memprof-callsite-cold-threshold", 100);
    let mostly_cold = ccp < 100 && cold > 0 && cold * 100 >= (ccp as u64) * total;
    if flag_bool("memprof-keep-all-not-cold-contexts", false) && !mostly_cold {
        for x in newn { mt_mibs.push(x); }
        return;
    }
    let report = flag_bool("memprof-report-hinted-sizes", false);
    if mostly_cold {
        for x in newn {
            if mib_alloc_type(x) == AT_COLD { mt_mibs.push(x); continue; }
            if report { let ps = mt_percent_str(cold, total); mt_emit_removed(x, "discarded", ps); }
        }
        return;
    }
    var longer = false;
    for x in newn {
        if mib_alloc_type(x) == AT_COLD { continue; }
        if (mds[md_op(x, 0)].nops as i64) > caller_len { longer = true; break; }
    }
    var keep_first = !longer;
    for x in newn {
        if mib_alloc_type(x) != AT_COLD {
            if (mds[md_op(x, 0)].nops as i64) > caller_len { mt_mibs.push(x); continue; }
            if keep_first { keep_first = false; mt_mibs.push(x); continue; }
            if report { mt_emit_removed(x, "pruned", ""); }
            continue;
        }
        mt_mibs.push(x);
    }
}

// buildMIBNodes(Node, MIBCallStack, MIBNodes, CalleeHasAmbiguousCallerContext, TotalBytes, ColdBytes); the byte
// counts are added to mt_total / mt_cold
recursive fn mt_build_mib_nodes(n: i32, callee_ambiguous: bool) -> bool {
    if cg_single_at(mt_nodes[n].types) {
        let cb = mt_cbuf.len;
        mt_collect(n);
        mt_create_mib(mt_nodes[n].types, cb);
        mt_cbuf.resize(cb);
        return true;
    }
    let cl = mt_nodes[n].callers;
    if cgl_n(cl) > 0 {
        let ambiguous = cgl_n(cl) > 2;
        var all = true;
        let mark = mt_mibs.len;
        let st = mt_total;
        let sc = mt_cold;
        mt_total = 0;
        mt_cold = 0;
        var q: i64 = 0;
        while q < cgl_n(cl) {
            mt_stack.push(cgl_at(cl, q) as! u64);
            let r = mt_build_mib_nodes(cgl_at(cl, q + 1) as i32, ambiguous);
            all = all && r;
            mt_stack.resize(mt_stack.len - 1);
            q += 2;
        }
        let ct = mt_total;
        let cc = mt_cold;
        mt_save_filtered(mark, mt_stack.len + 1, ct, cc);
        mt_total = st + ct;
        mt_cold = sc + cc;
        if all { return true; }
    }
    if !callee_ambiguous { return false; }
    let cb = mt_cbuf.len;
    mt_collect(n);
    mt_create_mib(CG_NOTCOLD, cb);
    mt_cbuf.resize(cb);
    return true;
}

// addSingleAllocTypeAttribute(CI, AT, Descriptor)
fn mt_add_single_alloc_type_attribute(c: i32, at: u8, desc: const u8[:]) {
    let s = at_string(at as i64);
    if cb_fn_str_attr(c, "memprof") >= 0 { cb_remove_fn_str_attr(c, "memprof"); }
    cb_put_fn_str_attr(c, "memprof", s);
    mt_cbuf.resize(0);
    mt_collect(mt_alloc);
    if !flag_bool("memprof-report-hinted-sizes", false) { mt_cbuf.resize(0); return; }
    var k: i64 = 0;
    while k < mt_cbuf.len {
        let fsid = mt_cbuf[k] as! u64;
        let size = mt_cbuf[k + 1] as! u64;
        let oat = mt_cbuf[k + 2] as u8;
        k += 3;
        if at != oat {
            write_stderr(str("MemProf hinting: Total size for ignored non-cold full allocation context hash ", fsid, ": ", size, "\n"));
            continue;
        }
        write_stderr(str("MemProf hinting: Total size for full allocation context hash ", fsid, " and ", desc, " alloc type ", s, ": ", size, "\n"));
    }
    mt_cbuf.resize(0);
}
// buildAndAttachMIBMetadata(CI)
fn mt_build_and_attach(c: i32) -> bool {
    if cg_single_at(mt_nodes[mt_alloc].types) { mt_add_single_alloc_type_attribute(c, mt_nodes[mt_alloc].types, "single"); return false; }
    if (mt_nodes[mt_alloc].types & CG_HOT) != 0 {
        mt_hot_to_notcold(mt_alloc);
        if cg_single_at(mt_nodes[mt_alloc].types) { mt_add_single_alloc_type_attribute(c, mt_nodes[mt_alloc].types, "single"); return false; }
    }
    mt_stack.resize(0);
    mt_stack.push(mt_alloc_id);
    mt_mibs.resize(0);
    mt_cbuf.resize(0);
    mt_total = 0;
    mt_cold = 0;
    if mt_build_mib_nodes(mt_alloc, false) {
        var ms: i32[>..<] = [];
        for x in mt_mibs { ms.push(x); }
        inst_set_md(c, MDK_MEMPROF, md_get(MK_TUPLE, -1, ms, false));
        if flag_bool("memprof-ambiguous-attributes", true) && cb_fn_str_attr(c, "memprof") < 0 { cb_put_fn_str_attr(c, "memprof", "ambiguous"); }
        return true;
    }
    mt_add_single_alloc_type_attribute(c, CG_NOTCOLD, "indistinguishable");
    return false;
}

// ---------------------------------------------------------------------------------------------
// The pass

// FullStackIdToAllocMatchInfo (std::map): kept sorted by id; frames: a sorted set of counts; cs: stack ids
var mpm_id: u64[>..];
var mpm_size: u64[>..];
var mpm_at: u8[>..];
var mpm_frames: i32[>..];
var mpm_cs: i32[>..];
var mpu_matched_cs: i32[>..];   // MatchedCallSites (std::set<std::vector<uint64_t>>): sorted lists

fn mpu_lib_has_hot_cold_variant(f: i32) -> bool {
    if f < 0 { return false; }
    let lf = tli_lib_func_available(f);
    if lf < 0 { return false; }
    if lf == LF_Znwm || lf == LF_ZnwmRKSt9nothrow_t || lf == LF_ZnwmSt11align_val_t || lf == LF_ZnwmSt11align_val_tRKSt9nothrow_t ||
       lf == LF_Znam || lf == LF_ZnamRKSt9nothrow_t || lf == LF_ZnamSt11align_val_t || lf == LF_ZnamSt11align_val_tRKSt9nothrow_t ||
       lf == LF_size_returning_new || lf == LF_size_returning_new_aligned { return true; }
    if lf == LF_Znwm12__hot_cold_t || lf == LF_ZnwmRKSt9nothrow_t12__hot_cold_t || lf == LF_ZnwmSt11align_val_t12__hot_cold_t ||
       lf == LF_ZnwmSt11align_val_tRKSt9nothrow_t12__hot_cold_t || lf == LF_Znam12__hot_cold_t ||
       lf == LF_ZnamRKSt9nothrow_t12__hot_cold_t || lf == LF_ZnamSt11align_val_t12__hot_cold_t ||
       lf == LF_ZnamSt11align_val_tRKSt9nothrow_t12__hot_cold_t || lf == LF_size_returning_new_hot_cold ||
       lf == LF_size_returning_new_aligned_hot_cold { return flag_bool("memprof-match-hot-cold-new", false); }
    return false;
}

// stackFrameIncludesInlinedCallStack(frames [first, first + n), InlinedCallStack = mpu_ics)
var mpu_ics: u64[>..];
fn mpu_frames_include_ics(first: i64, n: i64) -> bool {
    if n < mpu_ics.len { return false; }
    for k in mpu_ics.len { if mpu_frame_id(first + k) != mpu_ics[k] { return false; } }
    return true;
}
// buildCallstackMetadata(InlinedCallStack) as !callsite
fn mpu_add_callsite_md(i: i32) {
    var sv: i32[>..<] = [];
    for id in mpu_ics { sv.push(mt_md_i64(id)); }
    inst_set_md(i, MDK_CALLSITE, md_get(MK_TUPLE, -1, sv, false));
}

// handleAllocSite(I, CI, InlinedCallStack, MaxColdSize, AllocInfoSet = the alloc sites in `set`)
fn mpu_handle_alloc_site(i: i32, set: i32) {
    // UniqueFullContextIdAllocInfo: DenseMap<uint64_t, const AllocationInfo *> in bucket order
    cgd_key.resize(0); cgd_val.resize(0); cgd_used.resize(0); cgd_n = 0;
    for k in cgl_n(set) {
        let a = cgl_at(set, k);
        let fsid = mpu_full_stack_id(mra_first[a], mra_n[a]);
        let cur = cgd_get(fsid);
        if cur < 0 { cgd_insert(fsid, a as i32); continue; }
        let cs = mra_val(cur as i64, MR_TOTAL_SIZE);
        let ns = mra_val(a, MR_TOTAL_SIZE);
        if cs > ns || (cs == ns && mpu_alloc_type(a) != CG_NOTCOLD) { continue; }
        let f, b = cgd_find(fsid);
        cgd_val[b] = a as i32;
    }
    mt_reset();
    var total: u64 = 0;
    var total_cold: u64 = 0;
    let print = flag_bool("memprof-print-match-info", false);
    for b in cgd_key.len {
        if !cgd_used[b] { continue; }
        let fsid = cgd_key[b];
        let a = cgd_val[b] as i64;
        if !mpu_frames_include_ics(mra_first[a], mra_n[a]) { continue; }
        // addCallStack(AllocTrie, AllocInfo, FullStackId)
        mpu_ids.resize(0);
        for k in mra_first[a]..mra_first[a] + mra_n[a] { mpu_ids.push(mpu_frame_id(k)); }
        let at = mpu_alloc_type(a);
        let size = mra_val(a, MR_TOTAL_SIZE);
        mt_add_call_stack(at, mpu_record_ctx_size_info(), fsid, size);
        total += size;
        if at == CG_COLD { total_cold += size; }
        if print { mpu_note_match(fsid, size, at, a); }
    }
    let mcp = flag_int("memprof-matching-cold-threshold", 100);
    if total_cold < total && mcp < 100 && total_cold * 100 >= (mcp as u64) * total {
        mt_add_single_alloc_type_attribute(i, CG_COLD, "dominant");
        return;
    }
    if mt_alloc >= 0 {
        if mt_build_and_attach(i) { mpu_add_callsite_md(i); }
    }
}
fn mpu_note_match(fsid: u64, size: u64, at: u8, a: i64) {
    var pos: i64 = 0;
    while pos < mpm_id.len && mpm_id[pos] < fsid { pos++; }
    if pos == mpm_id.len || mpm_id[pos] != fsid {
        // try_emplace: a new entry (inserted at pos, by shifting)
        mpm_id.push(0); mpm_size.push(0); mpm_at.push(0); mpm_frames.push(-1); mpm_cs.push(-1);
        var j = mpm_id.len - 1;
        while j > pos {
            mpm_id[j] = mpm_id[j - 1]; mpm_size[j] = mpm_size[j - 1]; mpm_at[j] = mpm_at[j - 1];
            mpm_frames[j] = mpm_frames[j - 1]; mpm_cs[j] = mpm_cs[j - 1];
            j--;
        }
        mpm_id[pos] = fsid; mpm_size[pos] = size; mpm_at[pos] = at; mpm_frames[pos] = cgl_new(); mpm_cs[pos] = cgl_new();
        if flag_bool("memprof-print-matched-alloc-stack", false) {
            let cs = mpm_cs[pos];
            for k in mra_first[a]..mra_first[a] + mra_n[a] { cgl_push(cs, mpu_frame_id(k) as! i64); }
        }
    }
    let fl = mpm_frames[pos];
    let nf = mpu_ics.len;
    var q: i64 = 0;
    while q < cgl_n(fl) && cgl_at(fl, q) < nf { q++; }
    if q == cgl_n(fl) || cgl_at(fl, q) != nf { cgl_insert_at(fl, q, nf); }
}

// handleCallSite(I, CalledFunction, InlinedCallStack, CallSiteEntries = mpu_cse[cb..ce])
var mpu_cse: i64[>..];   // (frame first, frame count, guid first, guid count, single guid + 1 or 0) per entry
fn mpu_handle_call_site(i: i32, called: i32, cb: i64, ce: i64) {
    var guids: u64[>..<] = [];
    var added = false;
    var e = cb;
    while e < ce {
        let ff = mpu_cse[e];
        let fnn = mpu_cse[e + 1];
        let gf = mpu_cse[e + 2];
        let gn = mpu_cse[e + 3];
        let single = mpu_cse[e + 4];
        e += 5;
        if !mpu_frames_include_ics(ff, fnn) { continue; }
        if !added {
            mpu_add_callsite_md(i);
            if flag_bool("memprof-print-match-info", false) { mpu_note_callsite(); }
            if called >= 0 { break; }
            added = true;
        }
        if single != 0 {
            let g = (single - 1) as! u64;
            var dup = false;
            for x in guids { if x == g { dup = true; } }
            if !dup { guids.push(g); }
        } else {
            for k in gn {
                let g = mrc_guids[gf + k];
                var dup = false;
                for x in guids { if x == g { dup = true; } }
                if !dup { guids.push(g); }
            }
        }
    }
    // addVPMetadata
    if !flag_bool("memprof-attach-calleeguids", true) || guids.len == 0 { return; }
    if inst_get_md(i, MDK_PROF) >= 0 { mpu_np("merging callee GUIDs into existing !prof metadata"); }
    var vals: i32[>..<] = [];
    vals.push(md_string("VP"));
    vals.push(md_value(c_int(T_I32, 0)));
    vals.push(mt_md_i64(guids.len as u64));
    var nmd = guids.len;
    for g in guids {
        vals.push(mt_md_i64(g));
        vals.push(mt_md_i64(1));
        nmd--;
        if nmd == 0 { break; }
    }
    if vals.len >= 5 { inst_set_md(i, MDK_PROF, md_get(MK_TUPLE, -1, vals, false)); }
}
fn mpu_note_callsite() {
    let l = cgl_new();
    for id in mpu_ics { cgl_push(l, id as! i64); }
    var pos: i64 = 0;
    while pos < mpu_matched_cs.len && cgl_cmp_u64(mpu_matched_cs[pos], l) < 0 { pos++; }
    if pos < mpu_matched_cs.len && cgl_cmp_u64(mpu_matched_cs[pos], l) == 0 { return; }
    mpu_matched_cs.push(-1);
    var j = mpu_matched_cs.len - 1;
    while j > pos { mpu_matched_cs[j] = mpu_matched_cs[j - 1]; j--; }
    mpu_matched_cs[pos] = l;
}

// GetOffset(DIL)
fn mpu_offset(dl: i32) -> u64 {
    let sp = di_scope_subprogram(di_slot(dl, "scope"));
    let spl = if sp >= 0 { di_int(sp, "line") } else { 0 };
    return ((di_int(dl, "line") - spl) & 0xFFFF) as u64;
}
fn mpu_dil_name(dl: i32) -> const u8[:] {
    let sp = di_scope_subprogram(di_slot(dl, "scope"));
    if sp < 0 { return ""; }
    let ln = di_str(sp, "linkageName");
    if ln.len > 0 { return ln; }
    return di_str(sp, "name");
}

// readMemprof(M, F, ...)
fn mpu_read_memprof(m: i32, f: i32, file: const u8[:]) {
    let guid = md5_hash_u64(val_name(f));
    if flag_bool("memprof-print-function-guids", false) { write_stderr(str("MemProf: Function GUID ", guid, " is ", val_name(f), "\n")); }
    let r = mr_get_record(guid);
    if r != MR_OK {
        if r == MR_UNKNOWN_FUNCTION {
            if !flag_bool("pgo-warn-missing-function", false) { return; }
            pu_warn_mp(m, str("no profile data available for function: memprof record not found for function hash ", guid, " ", val_name(f), " Hash = ", guid));
            return;
        }
        pu_warn_mp(m, str("no memprof data available in profile ", val_name(f), " Hash = ", guid));
        return;
    }
    // LocHashToAllocInfo (std::map of std::set): (stack id, alloc site list) sorted by id
    var la_id: u64[>..<] = [];
    var la_set: i32[>..<] = [];
    var has_cols = false;
    for a in mra_first.len {
        let sid = mpu_frame_id(mra_first[a]);
        var pos: i64 = 0;
        while pos < la_id.len && la_id[pos] < sid { pos++; }
        if pos == la_id.len || la_id[pos] != sid {
            la_id.push(0); la_set.push(-1);
            var j = la_id.len - 1;
            while j > pos { la_id[j] = la_id[j - 1]; la_set[j] = la_set[j - 1]; j--; }
            la_id[pos] = sid; la_set[pos] = cgl_new();
        }
        cgl_push(la_set[pos], a);
        if mrf_col[mra_first[a]] != 0 { has_cols = true; }
    }
    // LocHashToCallSites: (stack id, entry list in mpu_cse) sorted by id; entries are lists of mpu_cse offsets
    mpu_cse.resize(0);
    var lc_id: u64[>..<] = [];
    var lc_list: i32[>..<] = [];
    for c in mrc_first.len {
        let first = mrc_first[c];
        let n = mrc_n[c];
        var idx: i64 = 0;
        for k in first..first + n {
            let sid = mpu_frame_id(k);
            idx++;
            var pos: i64 = 0;
            while pos < lc_id.len && lc_id[pos] < sid { pos++; }
            if pos == lc_id.len || lc_id[pos] != sid {
                lc_id.push(0); lc_list.push(-1);
                var j = lc_id.len - 1;
                while j > pos { lc_id[j] = lc_id[j - 1]; lc_list[j] = lc_list[j - 1]; j--; }
                lc_id[pos] = sid; lc_list[pos] = cgl_new();
            }
            cgl_push(lc_list[pos], mpu_cse.len);
            mpu_cse.push(k); mpu_cse.push(n - (idx - 1));
            if idx == 1 { mpu_cse.push(mrc_gfirst[c]); mpu_cse.push(mrc_gn[c]); mpu_cse.push(0); }
            else { mpu_cse.push(0); mpu_cse.push(0); mpu_cse.push((mrf_func[k - 1] as! i64) + 1); }
            if mrf_col[k] != 0 { has_cols = true; }
            if mrf_func[k] == guid { break; }
        }
    }
    var bb = func_entry(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let ii = i;
            i = inst_next(i);
            if inst_iid(ii) == IID_pseudoprobe { continue; }
            if !is_callbase(ii) { continue; }
            let called = called_function(ii);
            if called >= 0 && func_iid(called) != 0 { continue; }
            mpu_ics.resize(0);
            var leaf = false;
            var ai: i64 = -1;
            var ci: i64 = -1;
            var dl = inst_get_md(ii, 0);
            while dl >= 0 {
                let cg = md5_hash_u64(mpu_dil_name(dl));
                let sid = mpu_stack_id(cg, mpu_offset(dl), if has_cols { di_int(dl, "column") as u64 } else { 0 });
                if !leaf {
                    for k in la_id.len { if la_id[k] == sid { ai = k; } }
                    for k in lc_id.len { if lc_id[k] == sid { ci = k; } }
                    if ai >= 0 || ci >= 0 { leaf = true; }
                }
                if leaf { mpu_ics.push(sid); }
                dl = di_slot(dl, "inlinedAt");
            }
            if !leaf { continue; }
            if ai >= 0 && mpu_lib_has_hot_cold_variant(called) {
                mpu_handle_alloc_site(ii, la_set[ai]);
            } else if ci >= 0 {
                let l = lc_list[ci];
                // the entries of this stack id, copied contiguously
                let cb = mpu_cse.len;
                for k in cgl_n(l) { let o = cgl_at(l, k); for q in 5 { mpu_cse.push(mpu_cse[o + q]); } }
                let ce = mpu_cse.len;
                mpu_handle_call_site(ii, called, cb, ce);
                mpu_cse.resize(cb);
            }
        }
        bb = block_next(bb);
    }
}
fn pu_warn_mp(m: i32, msg: const u8[:]) {
    let s = modules[m].module_id;
    let name: const u8[:] = if s >= 0 { sbytes(s) } else { "" };
    write_stderr(str("warning: ", name, ": ", msg, "\n"));
}

// MemProfUsePass::run(M, AM)
fn memprof_use_run(m: i32, file: const u8[:]) -> u32 {
    if modules[m].first_func < 0 && modules[m].first_gvar < 0 { return PA_ALL; }
    if flag_bool("memprof-salvage-stale-profile", false) { mpu_np("-memprof-salvage-stale-profile (undrifting stale profiles)"); }
    if flag_bool("memprof-annotate-static-data-prefix", false) { mpu_np("-memprof-annotate-static-data-prefix"); }
    if flag_given("memprof-lifetime-access-density-cold-threshold") { mpu_np("-memprof-lifetime-access-density-cold-threshold"); }
    if flag_given("pass-remarks") || flag_given("pass-remarks-analysis") { mpu_np("memprof-use remarks"); }
    let err = pr_open(file, "");
    if err.len > 0 { pu_error(file, err); }
    mr_present = false;
    if pr_get_version() >= 8 && (pr_version & PR_MASK_MEMPROF) != 0 {
        let e2 = mr_deserialize(pr_rd64(40));
        if e2.len > 0 { pu_error(file, e2); }
    }
    if (pr_version & PR_MASK_MEMPROF) == 0 { pu_error(file, "Not a memory profile"); }
    if modules[m].first_func < 0 { return PA_ALL; }
    mt_max_cold = if mr_version >= 4 { mr_max_cold_total_size } else { 0 };
    mpm_id.resize(0); mpm_size.resize(0); mpm_at.resize(0); mpm_frames.resize(0); mpm_cs.resize(0);
    mpu_matched_cs.resize(0);
    cgl_h.resize(0); cgl_p.resize(0);
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) {
            tli_cur_fn = f;
            tli_init(m);
            mpu_read_memprof(m, f, file);
        }
        f = globs[glob_of(f)].next;
    }
    if flag_bool("memprof-print-match-info", false) {
        for k in mpm_id.len {
            let fl = mpm_frames[k];
            for q in cgl_n(fl) {
                var s: u8[>..] = [];
                s.append(str("MemProf ", at_string(mpm_at[k] as i64), " context with id ", mpm_id[k], " has total profiled size ", mpm_size[k],
                             " is matched with ", cgl_at(fl, q), " frames"));
                if flag_bool("memprof-print-matched-alloc-stack", false) {
                    s.append(" and call stack");
                    let cs = mpm_cs[k];
                    for z in cgl_n(cs) { s.append(str(" ", cgl_at(cs, z) as! u64)); }
                }
                s.append("\n");
                write_stderr(s);
            }
        }
        for l in mpu_matched_cs {
            var s: u8[>..] = [];
            s.append("MemProf callsite match for inline call stack");
            for z in cgl_n(l) { s.append(str(" ", cgl_at(l, z) as! u64)); }
            s.append("\n");
            write_stderr(s);
        }
    }
    return PA_NONE;
}
