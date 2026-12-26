// Sample profile data: port of llvm/include/llvm/ProfileData/SampleProf.h and llvm/lib/ProfileData/SampleProf.cpp
// (FunctionId from llvm/include/llvm/ProfileData/FunctionId.h, LineLocation, SampleRecord, SampleContext,
// FunctionSamples, findFunctionSamples / findFunctionSamplesAt, getCanonicalFnName, getOffset,
// getCallSiteIdentifier), the SampleProfileMap (HashKeyMap over a libstdc++ unordered_map, see sp_map_*), and
// SampleProfileSummaryBuilder / ProfileSummaryBuilder::computeDetailedSummary
// (llvm/lib/ProfileData/ProfileSummaryBuilder.cpp) with ProfileSummary::getMD (llvm/lib/IR/ProfileSummary.cpp).
//
// Everything is in global tables addressed by i32 ids:
// - FunctionId: `spid` (a name string id, or only an MD5 hash). Ids are interned, so equality is id equality.
// - FunctionSamples: `spfs`. Its BodySampleMap is a list of `spb` records sorted by LineLocation, each with a list
//   of call targets (`spt`, CallTargetMap); its CallsiteSampleMap is a list of `spc` records sorted by
//   (LineLocation, callee FunctionId), each owning the callee's FunctionSamples.
// - SampleContext frames (CS profiles): runs in `spfr`.
import std;
import ir;
import md5;
import flags;
import scev;

// ---------------------------------------------------------------------------------------------
// FunctionId

struct SpId { name: i32, h: u64 }   // name = string id (-1: an MD5 id, h = the hash)
var spid: SpId[>..];
var spid_by_name = hm_new();
var spid_by_hash = hm_new();

fn spid_init() {
    if spid.len > 0 { return; }
    spid.push(SpId { name: -1, h: 0 });   // 0 = FunctionId()
}
// FunctionId(StringRef)
fn spid_of_name(s: const u8[:]) -> i32 {
    spid_init();
    let n = intern(s);
    let j = hm_get(spid_by_name, (n as i64) as u64, -1);
    if j >= 0 { return j as i32; }
    let id = spid.len as i32;
    spid.push(SpId { name: n, h: md5_hash_u64(s) });
    hm_put(spid_by_name, (n as i64) as u64, id as i64);
    return id;
}
fn spid_of_str(n: i32) -> i32 { return spid_of_name(sbytes(n)); }
// FunctionId(uint64_t HashCode)
fn spid_of_hash(h: u64) -> i32 {
    spid_init();
    if h == 0 { return 0; }
    let j = hm_get(spid_by_hash, h, -1);
    if j >= 0 { return j as i32; }
    let id = spid.len as i32;
    spid.push(SpId { name: -1, h: h });
    hm_put(spid_by_hash, h, id as i64);
    return id;
}
fn spid_is_str(f: i32) -> bool { spid[f].name >= 0 }
fn spid_hash(f: i32) -> u64 { spid[f].h }   // getHashCode
fn spid_empty(f: i32) -> bool { if spid[f].name >= 0 { strs[spid[f].name].len == 0 } else { spid[f].h == 0 } }
fn spid_bytes(f: i32) -> const u8[:] { if spid[f].name >= 0 { sbytes(spid[f].name) } else { "" } }   // stringRef
fn spid_len(f: i32) -> u64 { if spid[f].name >= 0 { strs[spid[f].name].len as u64 } else { spid[f].h } }
// FunctionId::str
fn spid_str(f: i32, out: u8[>..]&) {
    if spid[f].name >= 0 { out.append(sbytes(spid[f].name)); return; }
    if spid[f].h != 0 { format_u64_dec(out, spid[f].h); }
}
// FunctionId::compare (compareMemory: equal pointers compare equal; a null Data is smaller)
fn spid_cmp(a: i32, b: i32) -> i64 {
    if a == b { return 0; }
    let la = spid_len(a);
    let lb = spid_len(b);
    var r: i64 = 0;
    let an = spid[a].name >= 0;
    let bn = spid[b].name >= 0;
    if !an && !bn { r = 0; }
    else if !an { r = -1; }
    else if !bn { r = 1; }
    else {
        let sa = sbytes(spid[a].name);
        let sb = sbytes(spid[b].name);
        let n = if la < lb { la } else { lb };
        for k in n as i64 {
            if sa[k] != sb[k] { r = if sa[k] < sb[k] { -1 } else { 1 }; break; }
        }
    }
    if r != 0 { return r; }
    if la == lb { return 0; }
    return if la < lb { -1 } else { 1 };
}

// ---------------------------------------------------------------------------------------------
// FunctionSamples statics and flags

var sp_use_md5: bool = false;            // FunctionSamples::UseMD5
var sp_is_probe_based: bool = false;     // ProfileIsProbeBased
var sp_is_cs: bool = false;              // ProfileIsCS
var sp_is_preinlined: bool = false;      // ProfileIsPreInlined
var sp_is_fs: bool = false;              // ProfileIsFS
var sp_has_uniq_suffix: bool = true;     // HasUniqSuffix

// getRepInFormat(Name)
fn sp_rep_in_format(s: const u8[:]) -> i32 {
    if s.len == 0 || !sp_use_md5 { return spid_of_name(s); }
    return spid_of_hash(md5_hash_u64(s));
}

// ContextStateMask / ContextAttributeMask
let SPC_UNKNOWN: u32 = 0;
let SPC_RAW: u32 = 1;
let SPC_SYNTHETIC: u32 = 2;
let SPC_INLINED: u32 = 4;
let SPC_MERGED: u32 = 8;
let SPA_WAS_INLINED: u32 = 1;
let SPA_SHOULD_BE_INLINED: u32 = 2;
let SPA_DUPLICATED_INTO_BASE: u32 = 4;

// ---------------------------------------------------------------------------------------------
// Records

struct SpFs {
    fid: i32,          // Context.Func
    total: u64,
    head: u64,
    hash: u64,         // FunctionHash
    state: u32,        // Context.State
    attrs: u32,        // Context.Attributes
    ctx: i32,          // FullContext: a run in spfr (-1: none)
    nctx: i32,
    body: i32,         // first spb record
    cs: i32,           // first spc record
    locmap: i32,       // IRToProfileLocationMap (-1: none)
    has_guid_map: bool
}
struct SpBody { line: u32, disc: u32, samples: u64, tg: i32, next: i32 }
struct SpTgt { fid: i32, count: u64, next: i32 }
struct SpCs { line: u32, disc: u32, fid: i32, fs: i32, next: i32 }
struct SpFrame { fid: i32, line: u32, disc: u32 }

var spfs: SpFs[>..];
var spb: SpBody[>..];
var spt: SpTgt[>..];
var spc: SpCs[>..];
var spfr: SpFrame[>..];

fn sp_not_ported(what: const u8[:]) { fatal(str("sample-profile: ", what, " is not ported yet")); }

fn spfs_new() -> i32 {
    spfs.push(SpFs { fid: 0, total: 0, head: 0, hash: 0, state: SPC_UNKNOWN, attrs: 0, ctx: -1, nctx: 0, body: -1, cs: -1,
                     locmap: -1, has_guid_map: false });
    return (spfs.len - 1) as i32;
}

// SaturatingMultiplyAdd(X, Y, A): (result, overflowed)
fn sp_sat_mul_add(x: u64, y: u64, a: u64) -> u64, bool {
    let MAX: u64 = 0xFFFFFFFFFFFFFFFF;
    // SaturatingMultiply
    var p: u64 = 0;
    var ov = false;
    if x != 0 && y != 0 {
        if x > MAX / y { ov = true; p = MAX; } else { p = x * y; }
    }
    if ov { return MAX, true; }
    // SaturatingAdd
    if p > MAX - a { return MAX, true; }
    return p + a, false;
}

fn loc_cmp(l1: u32, d1: u32, l2: u32, d2: u32) -> i64 {
    if l1 != l2 { return if l1 < l2 { -1 } else { 1 }; }
    if d1 != d2 { return if d1 < d2 { -1 } else { 1 }; }
    return 0;
}

// --- SampleRecord

fn spb_find_target(b: i32, f: i32) -> i32 {
    var t = spb[b].tg;
    while t >= 0 { if spt[t].fid == f { return t; } t = spt[t].next; }
    return -1;
}
// addSamples: true on overflow
fn spb_add_samples(b: i32, s: u64, w: u64) -> bool {
    let v, o = sp_sat_mul_add(s, w, spb[b].samples);
    spb[b].samples = v;
    return o;
}
fn spb_remove_samples(b: i32, s0: u64) -> u64 {
    var s = s0;
    if s > spb[b].samples { s = spb[b].samples; }
    spb[b].samples -= s;
    return s;
}
fn spb_add_called_target(b: i32, f: i32, s: u64, w: u64) -> bool {
    var t = spb_find_target(b, f);
    if t < 0 {
        spt.push(SpTgt { fid: f, count: 0, next: -1 });
        t = (spt.len - 1) as i32;
        // append at the end (CallTargetMap order is never observable: every use sums or sorts)
        if spb[b].tg < 0 { spb[b].tg = t; }
        else { var e = spb[b].tg; while spt[e].next >= 0 { e = spt[e].next; } spt[e].next = t; }
    }
    let v, o = sp_sat_mul_add(s, w, spt[t].count);
    spt[t].count = v;
    return o;
}
fn spb_remove_called_target(b: i32, f: i32) -> u64 {
    var prev: i32 = -1;
    var t = spb[b].tg;
    while t >= 0 {
        if spt[t].fid == f {
            if prev < 0 { spb[b].tg = spt[t].next; } else { spt[prev].next = spt[t].next; }
            return spt[t].count;
        }
        prev = t;
        t = spt[t].next;
    }
    return 0;
}
fn spb_target_sum(b: i32) -> u64 {
    var s: u64 = 0;
    var t = spb[b].tg;
    while t >= 0 { s += spt[t].count; t = spt[t].next; }
    return s;
}
fn spb_num_targets(b: i32) -> i64 { var n: i64 = 0; var t = spb[b].tg; while t >= 0 { n++; t = spt[t].next; } return n; }
// SampleRecord::merge
fn spb_merge(b: i32, o: i32, w: u64) -> bool {
    var ov = spb_add_samples(b, spb[o].samples, w);
    var t = spb[o].tg;
    while t >= 0 { if spb_add_called_target(b, spt[t].fid, spt[t].count, w) { ov = true; } t = spt[t].next; }
    return ov;
}
// SampleRecord::sortCallTargets: the targets (spt ids) by count descending, then FunctionId ascending
fn spb_sorted_targets(b: i32, out: i32[>..<]&) {
    out.resize(0);
    var t = spb[b].tg;
    while t >= 0 { out.push(t); t = spt[t].next; }
    sort(out) { x, y => spt[x].count > spt[y].count || (spt[x].count == spt[y].count && spid_cmp(spt[x].fid, spt[y].fid) < 0) };
}

// --- FunctionSamples maps

// lower_bound in the body map: (previous record, record at or after loc)
fn spfs_body_lower(fs: i32, line: u32, disc: u32) -> i32, i32 {
    var prev: i32 = -1;
    var b = spfs[fs].body;
    while b >= 0 && loc_cmp(spb[b].line, spb[b].disc, line, disc) < 0 { prev = b; b = spb[b].next; }
    return prev, b;
}
fn spfs_body_find(fs: i32, line: u32, disc: u32) -> i32 {
    let p, b = spfs_body_lower(fs, line, disc);
    if b >= 0 && spb[b].line == line && spb[b].disc == disc { return b; }
    return -1;
}
// BodySamples[Loc]
fn spfs_body_at(fs: i32, line: u32, disc: u32) -> i32 {
    let p, b = spfs_body_lower(fs, line, disc);
    if b >= 0 && spb[b].line == line && spb[b].disc == disc { return b; }
    spb.push(SpBody { line: line, disc: disc, samples: 0, tg: -1, next: b });
    let n = (spb.len - 1) as i32;
    if p < 0 { spfs[fs].body = n; } else { spb[p].next = n; }
    return n;
}
fn spfs_body_erase(fs: i32, line: u32, disc: u32) {
    let p, b = spfs_body_lower(fs, line, disc);
    if b < 0 || spb[b].line != line || spb[b].disc != disc { return; }
    if p < 0 { spfs[fs].body = spb[b].next; } else { spb[p].next = spb[b].next; }
}
fn spfs_body_size(fs: i32) -> i64 { var n: i64 = 0; var b = spfs[fs].body; while b >= 0 { n++; b = spb[b].next; } return n; }

// the first callsite record at `loc` (-1 when the CallsiteSampleMap has no entry there)
fn spfs_cs_first_at(fs: i32, line: u32, disc: u32) -> i32 {
    var c = spfs[fs].cs;
    while c >= 0 {
        let r = loc_cmp(spc[c].line, spc[c].disc, line, disc);
        if r == 0 { return c; }
        if r > 0 { return -1; }
        c = spc[c].next;
    }
    return -1;
}
// is c (a callsite record) still at loc
fn spc_at(c: i32, line: u32, disc: u32) -> bool { c >= 0 && spc[c].line == line && spc[c].disc == disc }
fn spfs_cs_find(fs: i32, line: u32, disc: u32, f: i32) -> i32 {
    var c = spfs_cs_first_at(fs, line, disc);
    while spc_at(c, line, disc) { if spc[c].fid == f { return spc[c].fs; } c = spc[c].next; }
    return -1;
}
// CallsiteSamples[Loc][F]: the callee's FunctionSamples (default-constructed when new)
fn spfs_cs_get(fs: i32, line: u32, disc: u32, f: i32) -> i32 {
    var prev: i32 = -1;
    var c = spfs[fs].cs;
    while c >= 0 {
        var r = loc_cmp(spc[c].line, spc[c].disc, line, disc);
        if r == 0 { r = spid_cmp(spc[c].fid, f); }
        if r == 0 { return spc[c].fs; }
        if r > 0 { break; }
        prev = c;
        c = spc[c].next;
    }
    let nfs = spfs_new();
    spc.push(SpCs { line: line, disc: disc, fid: f, fs: nfs, next: c });
    let n = (spc.len - 1) as i32;
    if prev < 0 { spfs[fs].cs = n; } else { spc[prev].next = n; }
    return nfs;
}
// FunctionSamplesMap::erase(F) at loc; the location entry stays (an empty FunctionSamplesMap is not observable
// except through findFunctionSamplesMapAt, see spfs_cs_has_loc)
fn spfs_cs_erase(fs: i32, line: u32, disc: u32, f: i32) {
    var prev: i32 = -1;
    var c = spfs[fs].cs;
    while c >= 0 {
        if spc[c].line == line && spc[c].disc == disc && spc[c].fid == f {
            if prev < 0 { spfs[fs].cs = spc[c].next; } else { spc[prev].next = spc[c].next; }
            return;
        }
        prev = c;
        c = spc[c].next;
    }
}

// The stale profile matcher's LocToLocMaps (FuncMappings): (locmap id, IR location) -> profile location
var spm_lm = hm_new();
fn spm_lm_key(lm: i32, line: u32, disc: u32) -> u64 { ((lm as u64) << 48) | (((line & 0xFFFF) as u64) << 32) | (disc as u64) }
fn spm_lm_find(lm: i32, line: u32, disc: u32) -> bool, u32, u32 {
    if line > 0xFFFF { return false, line, disc; }
    let v = hm_get(spm_lm, spm_lm_key(lm, line, disc), -1);
    if v < 0 { return false, line, disc; }
    let x = v as! u64;
    return true, (x >> 32) as u32, (x & 0xFFFFFFFF) as u32;
}
// mapIRLocToProfileLoc
fn spfs_map_loc(fs: i32, line: u32, disc: u32) -> u32, u32 {
    if spfs[fs].locmap < 0 { return line, disc; }
    let ok, l, d = spm_lm_find(spfs[fs].locmap, line, disc);
    return l, d;
}
// FuncNameToProfNameMap (call-graph stale profile matching): function name hash -> profile FunctionId
var sp_f2p_map = hm_new();
// findSamplesAt: (found, samples)
fn spfs_find_samples_at(fs: i32, line0: u32, disc0: u32) -> bool, u64 {
    let line, disc = spfs_map_loc(fs, line0, disc0);
    let b = spfs_body_find(fs, line, disc);
    if b < 0 { return false, 0; }
    return true, spb[b].samples;
}
// findCallTargetMapAt: the body record (-1: none)
fn spfs_find_call_target_map_at(fs: i32, line0: u32, disc0: u32) -> i32 {
    let line, disc = spfs_map_loc(fs, line0, disc0);
    return spfs_body_find(fs, line, disc);
}

fn spfs_add_total(fs: i32, n: u64, w: u64) -> bool { let v, o = sp_sat_mul_add(n, w, spfs[fs].total); spfs[fs].total = v; return o; }
fn spfs_add_head(fs: i32, n: u64, w: u64) -> bool { let v, o = sp_sat_mul_add(n, w, spfs[fs].head); spfs[fs].head = v; return o; }
fn spfs_remove_total(fs: i32, n: u64) { if spfs[fs].total < n { spfs[fs].total = 0; } else { spfs[fs].total -= n; } }
fn spfs_set_function(fs: i32, f: i32) { spfs[fs].fid = f; spfs[fs].ctx = -1; spfs[fs].nctx = 0; spfs[fs].state = SPC_UNKNOWN; }
fn spfs_guid(fs: i32) -> u64 { spid_hash(spfs[fs].fid) }
fn spfs_has_context(fs: i32) -> bool { spfs[fs].state != SPC_UNKNOWN }

// getHeadSamplesEstimate
recursive fn spfs_head_estimate(fs: i32) -> u64 {
    if sp_is_cs && spfs[fs].head != 0 { return spfs[fs].head; }
    var count: u64 = 0;
    let b = spfs[fs].body;
    let c = spfs[fs].cs;
    if b >= 0 && (c < 0 || loc_cmp(spb[b].line, spb[b].disc, spc[c].line, spc[c].disc) < 0) {
        count = spb[b].samples;
    } else if c >= 0 {
        let line = spc[c].line;
        let disc = spc[c].disc;
        var k = c;
        while spc_at(k, line, disc) { count += spfs_head_estimate(spc[k].fs); k = spc[k].next; }
    }
    if count != 0 { return count; }
    return if spfs[fs].total > 0 { 1 } else { 0 };
}
// getMaxCountInside
recursive fn spfs_max_count_inside(fs: i32, skip_callsite: bool) -> u64 {
    var m: u64 = 0;
    var b = spfs[fs].body;
    while b >= 0 { if spb[b].samples > m { m = spb[b].samples; } b = spb[b].next; }
    if skip_callsite { return m; }
    var c = spfs[fs].cs;
    while c >= 0 { let x = spfs_max_count_inside(spc[c].fs, false); if x > m { m = x; } c = spc[c].next; }
    return m;
}
recursive fn spfs_set_context_synthetic(fs: i32) {
    spfs[fs].state = spfs[fs].state | SPC_SYNTHETIC;
    var c = spfs[fs].cs;
    while c >= 0 { spfs_set_context_synthetic(spc[c].fs); c = spc[c].next; }
}
recursive fn spfs_set_context_attribute(fs: i32, a: u32) {
    spfs[fs].attrs = spfs[fs].attrs | a;
    var c = spfs[fs].cs;
    while c >= 0 { spfs_set_context_attribute(spc[c].fs, a); c = spc[c].next; }
}
// updateTotalSamples
recursive fn spfs_update_total_samples(fs: i32) {
    spfs[fs].total = 0;
    var b = spfs[fs].body;
    while b >= 0 { let _ = spfs_add_total(fs, spb[b].samples, 1); b = spb[b].next; }
    var c = spfs[fs].cs;
    while c >= 0 { spfs_update_total_samples(spc[c].fs); let _ = spfs_add_total(fs, spfs[spc[c].fs].total, 1); c = spc[c].next; }
}
// updateCallsiteSamples
fn spfs_update_callsite_samples(fs: i32) {
    var b = spfs[fs].body;
    while b >= 0 {
        let t = spb_target_sum(b);
        if t > spb[b].samples { let _ = spb_add_samples(b, t - spb[b].samples, 1); }
        b = spb[b].next;
    }
}

// FunctionSamples::merge: true on success (false = hash_mismatch: nothing merged); overflows are ignored
recursive fn spfs_merge(fs: i32, o: i32, w: u64) -> bool {
    if !spfs[fs].has_guid_map { spfs[fs].has_guid_map = spfs[o].has_guid_map; }
    if spid_empty(spfs[fs].fid) {
        spfs[fs].fid = spfs[o].fid;
        spfs[fs].state = spfs[o].state;
        spfs[fs].attrs = spfs[o].attrs;
        spfs[fs].ctx = spfs[o].ctx;
        spfs[fs].nctx = spfs[o].nctx;
    }
    if spfs[fs].hash == 0 { spfs[fs].hash = spfs[o].hash; }
    else if spfs[fs].hash != spfs[o].hash { return false; }
    let _ = spfs_add_total(fs, spfs[o].total, w);
    let _ = spfs_add_head(fs, spfs[o].head, w);
    var b = spfs[o].body;
    while b >= 0 {
        let nb = spfs_body_at(fs, spb[b].line, spb[b].disc);
        let _ = spb_merge(nb, b, w);
        b = spb[b].next;
    }
    var c = spfs[o].cs;
    while c >= 0 {
        let line, disc = spfs_map_loc(fs, spc[c].line, spc[c].disc);
        let dst = spfs_cs_get(fs, line, disc, spc[c].fid);
        let _ = spfs_merge(dst, spc[c].fs, w);
        c = spc[c].next;
    }
    return true;
}

// a deep copy (the FunctionSamples copy constructor)
recursive fn spfs_clone(o: i32) -> i32 {
    let fs = spfs_new();
    spfs[fs] = spfs[o];
    spfs[fs].body = -1;
    spfs[fs].cs = -1;
    var last: i32 = -1;
    var b = spfs[o].body;
    while b >= 0 {
        spb.push(SpBody { line: spb[b].line, disc: spb[b].disc, samples: spb[b].samples, tg: -1, next: -1 });
        let nb = (spb.len - 1) as i32;
        if last < 0 { spfs[fs].body = nb; } else { spb[last].next = nb; }
        last = nb;
        var t = spb[b].tg;
        var lt: i32 = -1;
        while t >= 0 {
            spt.push(SpTgt { fid: spt[t].fid, count: spt[t].count, next: -1 });
            let nt = (spt.len - 1) as i32;
            if lt < 0 { spb[nb].tg = nt; } else { spt[lt].next = nt; }
            lt = nt;
            t = spt[t].next;
        }
        b = spb[b].next;
    }
    var lc: i32 = -1;
    var c = spfs[o].cs;
    while c >= 0 {
        let child = spfs_clone(spc[c].fs);
        spc.push(SpCs { line: spc[c].line, disc: spc[c].disc, fid: spc[c].fid, fs: child, next: -1 });
        let nc = (spc.len - 1) as i32;
        if lc < 0 { spfs[fs].cs = nc; } else { spc[lc].next = nc; }
        lc = nc;
        c = spc[c].next;
    }
    return fs;
}

// ---------------------------------------------------------------------------------------------
// getCanonicalFnName(FnName, Suffixes, Attr)

let SP_LLVM_SUFFIX: const u8[:] = ".llvm.";
let SP_PART_SUFFIX: const u8[:] = ".part.";
let SP_UNIQ_SUFFIX: const u8[:] = ".__uniq.";

fn sp_rfind_str(s: const u8[:], pat: const u8[:]) -> i64 {
    if pat.len > s.len { return -1; }
    var k = s.len - pat.len;
    loop {
        if s[k..k + pat.len] == pat { return k; }
        if k == 0 { return -1; }
        k--;
    }
    return -1;
}
fn sp_rfind_char(s: const u8[:], ch: u8) -> i64 {
    var k = s.len;
    while k > 0 { k--; if s[k] == ch { return k; } }
    return -1;
}
// the length of the canonical prefix of `name`; policy: 0 = "all" / "", 1 = "selected", 2 = "none"
fn sp_canonical_len(name: const u8[:], policy: i64, coro: bool) -> i64 {
    if policy == 0 {
        for k in name.len { if name[k] == '.' { return k; } }
        return name.len;
    }
    if policy == 2 { return name.len; }
    var n = name.len;
    let nsuf: i64 = if coro { 4 } else { 3 };
    for si in nsuf {
        let suf: const u8[:] = if coro { if si == 0 { ".cleanup" } else if si == 1 { ".destroy" } else if si == 2 { ".resume" } else { SP_LLVM_SUFFIX } }
                               else { if si == 0 { SP_LLVM_SUFFIX } else if si == 1 { SP_PART_SUFFIX } else { SP_UNIQ_SUFFIX } };
        if !coro && si == 2 && sp_has_uniq_suffix { continue; }
        let it = sp_rfind_str(name[..n], suf);
        if it < 0 { continue; }
        let dit = sp_rfind_char(name[..n], '.');
        if dit == it || dit == it + suf.len - 1 { n = it; }
    }
    return n;
}
fn sp_policy_of(attr: const u8[:]) -> i64 {
    if attr.len == 0 || attr == "all" { return 0; }
    if attr == "selected" { return 1; }
    if attr == "none" { return 2; }
    return 2;
}

// ---------------------------------------------------------------------------------------------
// The SampleProfileMap: HashKeyMap<std::unordered_map, SampleContext, FunctionSamples> = an unordered_map<uint64_t,
// FunctionSamples> keyed by SampleContext::getHashCode(). Its iteration order is observable, so it is modelled on
// libstdc++'s _Hashtable (std::hash<uint64_t> is the key; bucket = key % bucket count; _Prime_rehash_policy with max
// load factor 1.0): one singly linked node list, each bucket's nodes contiguous; a new node goes to the front of its
// bucket, or to the front of the list when its bucket is empty; a rehash relinks the nodes in list order. Ported
// from impl/jai/src/sample_prof.jai's Sp_Umap, which was checked against the system libstdc++.
// Node links: -1 = nil, -2 = &_M_before_begin.

// Nodes of all maps live in one pool; each map's buckets are a region of spm_bkt (a rehash takes a new region).
struct SpmMap { nb: u64, next_resize: u64, head: i32, count: i64, bkt: i64 }
var spm_maps: SpmMap[>..];     // map 0: the reader's SampleProfileMap
var spm_key: u64[>..];         // node -> key
var spm_fs: i32[>..];          // node -> FunctionSamples
var spm_next: i32[>..];        // node -> next node
var spm_bkt: i32[>..];         // bucket regions: the node before the bucket's first node (-1: empty, -2: before_begin)

// libstdc++'s __prime_list for 64-bit size_t (without its sentinel)
let SPM_PRIMES: u64[304] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 103, 109, 113, 127, 137, 139, 149, 157, 167, 179, 193, 199, 211, 227, 241, 257, 277, 293, 313, 337, 359, 383, 409, 439, 467, 503, 541, 577, 619, 661, 709, 761, 823, 887, 953, 1031, 1109, 1193, 1289, 1381, 1493, 1613, 1741, 1879, 2029, 2179, 2357, 2549, 2753, 2971, 3209, 3469, 3739, 4027, 4349, 4703, 5087, 5503, 5953, 6427, 6949, 7517, 8123, 8783, 9497, 10273, 11113, 12011, 12983, 14033, 15173, 16411, 17749, 19183, 20753, 22447, 24281, 26267, 28411, 30727, 33223, 35933, 38873, 42043, 45481, 49201, 53201, 57557, 62233, 67307, 72817, 78779, 85229, 92203, 99733, 107897, 116731, 126271, 136607, 147793, 159871, 172933, 187091, 202409, 218971, 236897, 256279, 277261, 299951, 324503, 351061, 379787, 410857, 444487, 480881, 520241, 562841, 608903, 658753, 712697, 771049, 834181, 902483, 976369, 1056323, 1142821, 1236397, 1337629, 1447153, 1565659, 1693859, 1832561, 1982627, 2144977, 2320627, 2510653, 2716249, 2938679, 3179303, 3439651, 3721303, 4026031, 4355707, 4712381, 5098259, 5515729, 5967347, 6456007, 6984629, 7556579, 8175383, 8844859, 9569143, 10352717, 11200489, 12117689, 13109983, 14183539, 15345007, 16601593, 17961079, 19431899, 21023161, 22744717, 24607243, 26622317, 28802401, 31160981, 33712729, 36473443, 39460231, 42691603, 46187573, 49969847, 54061849, 58488943, 63278561, 68460391, 74066549, 80131819, 86693767, 93793069, 101473717, 109783337, 118773397, 128499677, 139022417, 150406843, 162723577, 176048909, 190465427, 206062531, 222936881, 241193053, 260944219, 282312799, 305431229, 330442829, 357502601, 386778277, 418451333, 452718089, 489790921, 529899637, 573292817, 620239453, 671030513, 725980837, 785430967, 849749479, 919334987, 994618837, 1076067617, 1164186217, 1259520799, 1362662261, 1474249943, 1594975441, 1725587117, 1866894511, 2019773507, 2185171673, 2364114217, 2557710269, 2767159799, 2993761039, 3238918481, 3504151727, 3791104843, 4101556399, 4294967291, 6442450933, 8589934583, 12884901857, 17179869143, 25769803693, 34359738337, 51539607367, 68719476731, 103079215087, 137438953447, 206158430123, 274877906899, 412316860387, 549755813881, 824633720731, 1099511627689, 1649267441579, 2199023255531, 3298534883309, 4398046511093, 6597069766607, 8796093022151, 13194139533241, 17592186044399, 26388279066581, 35184372088777, 52776558133177, 70368744177643, 105553116266399, 140737488355213, 211106232532861, 281474976710597, 562949953421231, 1125899906842597, 2251799813685119, 4503599627370449, 9007199254740881, 18014398509481951, 36028797018963913, 72057594037927931, 144115188075855859, 288230376151711717, 576460752303423433, 1152921504606846883, 2305843009213693951, 4611686018427387847, 9223372036854775783, 18446744073709551557];

fn spmm_new() -> i32 {
    spm_maps.push(SpmMap { nb: 1, next_resize: 0, head: -1, count: 0, bkt: -1 });
    return (spm_maps.len - 1) as i32;
}
fn spmm_clear(mp: i32) {
    spm_maps[mp].nb = 1; spm_maps[mp].next_resize = 0; spm_maps[mp].head = -1; spm_maps[mp].count = 0; spm_maps[mp].bkt = -1;
}
fn spm_clear() {
    spm_key.resize(0); spm_fs.resize(0); spm_next.resize(0); spm_bkt.resize(0); spm_maps.resize(0);
    let _ = spmm_new();
}
// _Prime_rehash_policy::_M_next_bkt
fn spmm_next_bkt(mp: i32, n: u64) -> u64 {
    let FAST: u64[14] = [2, 2, 2, 3, 5, 5, 7, 7, 11, 11, 11, 11, 13, 13];
    if n < 14 {
        if n == 0 { return 1; }
        spm_maps[mp].next_resize = FAST[n as i64];
        return FAST[n as i64];
    }
    var lo: i64 = 6;
    var hi: i64 = SPM_PRIMES.len - 1;
    while lo < hi { let mid = (lo + hi) / 2; if SPM_PRIMES[mid] < n { lo = mid + 1; } else { hi = mid; } }
    spm_maps[mp].next_resize = if lo == SPM_PRIMES.len - 1 { 0xFFFFFFFFFFFFFFFF } else { SPM_PRIMES[lo] };
    return SPM_PRIMES[lo];
}
// _M_need_rehash(n_bkt, n_elt, 1): 0 = no rehash
fn spmm_need_rehash(mp: i32) -> u64 {
    let n = (spm_maps[mp].count as u64) + 1;
    if n <= spm_maps[mp].next_resize { return 0; }
    var min_bkts = n;
    if spm_maps[mp].next_resize == 0 && min_bkts < 11 { min_bkts = 11; }
    let nb = spm_maps[mp].nb;
    if min_bkts >= nb {
        var want = min_bkts + 1;
        if want < nb * 2 { want = nb * 2; }
        return spmm_next_bkt(mp, want);
    }
    spm_maps[mp].next_resize = nb;
    return 0;
}
fn spmm_next_of(mp: i32, n: i32) -> i32 { if n == -2 { spm_maps[mp].head } else { spm_next[n] } }
fn spmm_set_next(mp: i32, n: i32, v: i32) { if n == -2 { spm_maps[mp].head = v; } else { spm_next[n] = v; } }
fn spmm_bkt_of(mp: i32, n: i32) -> i64 { (spm_key[n] % spm_maps[mp].nb) as! i64 }
fn spmm_b(mp: i32, b: i64) -> i64 { spm_maps[mp].bkt + b }
// _M_rehash_aux(n, true_type)
fn spmm_rehash(mp: i32, nb: u64) {
    let off = spm_bkt.len;
    for k in nb as i64 { spm_bkt.push(-1); }
    spm_maps[mp].bkt = off;
    spm_maps[mp].nb = nb;
    var p = spm_maps[mp].head;
    spm_maps[mp].head = -1;
    var bbegin_bkt: i64 = 0;
    while p != -1 {
        let nxt = spm_next[p];
        let b = spmm_bkt_of(mp, p);
        if spm_bkt[off + b] == -1 {
            spm_next[p] = spm_maps[mp].head;
            spm_maps[mp].head = p;
            spm_bkt[off + b] = -2;
            if spm_next[p] != -1 { spm_bkt[off + bbegin_bkt] = p; }
            bbegin_bkt = b;
        } else {
            spm_next[p] = spmm_next_of(mp, spm_bkt[off + b]);
            spmm_set_next(mp, spm_bkt[off + b], p);
        }
        p = nxt;
    }
}
// the node of key k (-1: none): a walk of the key's bucket
fn spmm_find_node(mp: i32, k: u64) -> i32 {
    if spm_maps[mp].bkt < 0 || spm_maps[mp].count == 0 { return -1; }
    let b = (k % spm_maps[mp].nb) as! i64;
    let before = spm_bkt[spmm_b(mp, b)];
    if before == -1 { return -1; }
    var n = spmm_next_of(mp, before);
    while n != -1 && spmm_bkt_of(mp, n) == b {
        if spm_key[n] == k { return n; }
        n = spm_next[n];
    }
    return -1;
}
fn spmm_find(mp: i32, k: u64) -> i32 { let n = spmm_find_node(mp, k); if n < 0 { -1 } else { spm_fs[n] } }
// _M_insert_unique_node (k not present)
fn spmm_insert(mp: i32, k: u64, fs: i32) {
    let nb = spmm_need_rehash(mp);
    if nb != 0 { spmm_rehash(mp, nb); }
    if spm_maps[mp].bkt < 0 { spm_maps[mp].bkt = spm_bkt.len; spm_bkt.push(-1); }
    let n = spm_key.len as i32;
    spm_key.push(k);
    spm_fs.push(fs);
    spm_next.push(-1);
    let b = spmm_b(mp, spmm_bkt_of(mp, n));
    if spm_bkt[b] != -1 {
        spm_next[n] = spmm_next_of(mp, spm_bkt[b]);
        spmm_set_next(mp, spm_bkt[b], n);
    } else {
        spm_next[n] = spm_maps[mp].head;
        spm_maps[mp].head = n;
        if spm_next[n] != -1 { spm_bkt[spmm_b(mp, spmm_bkt_of(mp, spm_next[n]))] = n; }
        spm_bkt[b] = -2;
    }
    spm_maps[mp].count++;
}
// _M_erase(bkt, prev, n)
fn spmm_erase(mp: i32, k: u64) {
    let n = spmm_find_node(mp, k);
    if n < 0 { return; }
    let bi = spmm_bkt_of(mp, n);
    let b = spmm_b(mp, bi);
    var prev = spm_bkt[b];
    while spmm_next_of(mp, prev) != n { prev = spmm_next_of(mp, prev); }
    let nxt = spm_next[n];
    if prev == spm_bkt[b] {
        let next_bkt: i64 = if nxt != -1 { spmm_bkt_of(mp, nxt) } else { 0 };
        if nxt == -1 || next_bkt != bi {
            if nxt != -1 { spm_bkt[spmm_b(mp, next_bkt)] = spm_bkt[b]; }
            if spm_bkt[b] == -2 { spm_maps[mp].head = nxt; }
            spm_bkt[b] = -1;
        }
    } else if nxt != -1 {
        let next_bkt = spmm_bkt_of(mp, nxt);
        if next_bkt != bi { spm_bkt[spmm_b(mp, next_bkt)] = prev; }
    }
    spmm_set_next(mp, prev, nxt);
    spm_maps[mp].count--;
}
fn spmm_list(mp: i32, out: i32[>..<]&) {
    out.resize(0);
    var p = spm_maps[mp].head;
    while p != -1 { out.push(spm_fs[p]); p = spm_next[p]; }
}
fn spmm_size(mp: i32) -> i64 { spm_maps[mp].count }
// map 0 (the reader's profiles)
fn spm_find(k: u64) -> i32 { spmm_find(0, k) }
fn spm_insert(k: u64, fs: i32) { spmm_insert(0, k, fs); }
fn spm_erase(k: u64) { spmm_erase(0, k); }
fn spm_list(out: i32[>..<]&) { spmm_list(0, out); }

// ---------------------------------------------------------------------------------------------
// Growable i32 vectors of the sample profile code (a copy of ivec.goose with its own pools: the LazyCallGraph
// drops every ivec with iv_reset() when it is rebuilt, which the matcher's buildTopDownFuncOrder does)
struct SpvRec { at: i32, n: i32, cap: i32 }
var spvr: SpvRec[>..];
var spvd: i32[>..];
fn spv_new() -> i32 { let h = spvr.len as i32; spvr.push(SpvRec { at: 0, n: 0, cap: 0 }); return h; }
fn spv_len(h: i32) -> i64 { spvr[h].n as i64 }
fn spv_get(h: i32, k: i64) -> i32 { spvd[(spvr[h].at as i64) + k] }
fn spv_set(h: i32, k: i64, v: i32) { spvd[(spvr[h].at as i64) + k] = v; }
fn spv_clear(h: i32) { spvr[h].n = 0; }
fn spv_reserve(h: i32, need: i64) {
    let cap = spvr[h].cap as i64;
    if need <= cap { return; }
    var ncap = cap * 2;
    if ncap < 4 { ncap = 4; }
    while ncap < need { ncap *= 2; }
    let nat = spvd.len;
    let at = spvr[h].at as i64;
    let n = spvr[h].n as i64;
    for k in n { let e = spvd[at + k]; spvd.push(e); }
    for k in ncap - n { spvd.push(-1); }
    spvr[h].at = nat as i32;
    spvr[h].cap = ncap as i32;
}
fn spv_push(h: i32, v: i32) {
    let n = spv_len(h);
    spv_reserve(h, n + 1);
    spvd[(spvr[h].at as i64) + n] = v;
    spvr[h].n = (n + 1) as i32;
}
fn spv_insert(h: i32, at: i64, v: i32) {
    let n = spv_len(h);
    spv_reserve(h, n + 1);
    spvr[h].n = (n + 1) as i32;
    var k = n - 1;
    while k >= at { spv_set(h, k + 1, spv_get(h, k)); k--; }
    spv_set(h, at, v);
}
fn spv_erase_range(h: i32, b: i64, e: i64) {
    let n = spv_len(h);
    let d = e - b;
    for k in e..n { spv_set(h, k - d, spv_get(h, k)); }
    spvr[h].n = (n - d) as i32;
}
