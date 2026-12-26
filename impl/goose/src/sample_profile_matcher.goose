// The stale profile matcher: port of llvm/lib/Transforms/IPO/SampleProfileMatcher.cpp (findIRAnchors,
// findProfileAnchors, functionHasProfile, isProfileUnused, functionMatchesProfile(Helper), longestCommonSequence of
// llvm/include/llvm/Transforms/Utils/LongestCommonSequence.h, matchNonCallsiteLocs, getFilteredAnchorList,
// runStaleProfileMatching, runOnFunction, recordCallsiteMatchStates, the staleness report and llvm.stats,
// findFunctionsWithoutProfile, matchFunctionsWithoutProfileByBasename, UpdateWithSalvagedProfiles,
// distributeIRToProfileLocationMap, runOnModule) and ProfileConverter::flattenProfile / flattenNestedProfile
// (llvm/include/llvm/ProfileData/SampleProf.h).
// Not ported (fail loudly): demangled base names of Itanium-mangled names (ItaniumPartialDemangler), reading more
// profiles from an ext-binary file for the call-graph matching (Reader.read(FuncsToUse)).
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
import lcg;
import ivec;
import debugify;
import add_discriminators;
import sample_prof;
import sample_prof_reader;
import sample_prof_binary;
import sample_profile_probe;
import sample_profile;

// ---------------------------------------------------------------------------------------------
// ProfileConverter::flattenProfile(InputProfiles (in iteration order), OutputProfiles map)

fn spf_flatten(inp: const i32[:], out: i32, cs: bool) {
    for fs in inp {
        if cs {
            // OutputProfiles.create(I.second.getFunction()).merge(I.second)
            let h = spid_hash(spfs[fs].fid);
            var o = spmm_find(out, h);
            if o < 0 { o = spfs_new(); spfs[o].fid = spfs[fs].fid; spmm_insert(out, h, o); }
            let _ = spfs_merge(o, fs, 1);
        } else {
            spf_flatten_nested(out, fs);
        }
    }
}
// flattenNestedProfile
recursive fn spf_flatten_nested(out: i32, fs: i32) {
    let key = sp_ctx_hash(fs);
    var p = spmm_find(out, key);
    if p < 0 {
        p = spfs_clone(fs);
        spmm_insert(out, key, p);
        spfs[p].cs = -1;          // removeAllCallsiteSamples
        spfs[p].total = 0;
    } else {
        var b = spfs[fs].body;
        while b >= 0 {
            let nb = spfs_body_at(p, spb[b].line, spb[b].disc);
            let _ = spb_merge(nb, b, 1);
            b = spb[b].next;
        }
    }
    var total = spfs[fs].total;
    var c = spfs[fs].cs;
    while c >= 0 {
        let callee = spc[c].fs;
        let he = spfs_head_estimate(callee);
        let b = spfs_body_at(p, spc[c].line, spc[c].disc);
        let _ = spb_add_samples(b, he, 1);
        let _ = spb_add_called_target(b, spfs[callee].fid, he, 1);
        let ct = spfs[callee].total;
        total = if total >= ct { total - ct } else { 0 };
        total += he;
        spf_flatten_nested(out, callee);
        c = spc[c].next;
    }
    let _ = spfs_add_total(p, total, 1);
    spfs[p].head = spfs_head_estimate(p);
}

// ---------------------------------------------------------------------------------------------
// State

var spm_flat: i32 = -1;                 // FlattenedProfiles
var spm_wo = hm_new();                  // FunctionsWithoutProfile: canonical name hash -> function
var spm_f2p_f: i32[>..];                // FuncToProfileNameMap
var spm_f2p_p: i32[>..];
var spm_cache = hm_new();               // FuncProfileMatchCache: hk2(F, ProfFunc) -> 0 / 1
var spm_anchor_cache = hm_new();        // MatchedAnchorCache: profile name hash -> function
var spm_mapping = hm_new();             // FuncMappings: function name string id -> locmap id
var spm_nlocmaps: i32 = 0;
var spm_salvage_stale: bool = false;
var spm_salvage_unused: bool = false;
var spm_report: bool = false;
var spm_persist: bool = false;
var spm_lto_phase: i64 = 0;
let SPM_UNKNOWN_INDIRECT: const u8[:] = "unknown.indirect.callee";

fn spm_pack(line: u32, disc: u32) -> u64 { ((line as u64) << 32) | (disc as u64) }

fn spm_f2p_find(f: i32) -> i64 { for k in spm_f2p_f.len { if spm_f2p_f[k] == f { return k; } } return -1; }
fn spm_f2p_set(f: i32, p: i32) { let k = spm_f2p_find(f); if k >= 0 { spm_f2p_p[k] = p; } else { spm_f2p_f.push(f); spm_f2p_p.push(p); } }

// getFlattenedSamplesFor
fn spm_flat_for_name(fid: i32) -> i32 { spmm_find(spm_flat, spid_hash(fid)) }
fn spm_flat_for(f: i32) -> i32 { spmm_find(spm_flat, md5_hash_u64(spl_canonical_name(f))) }

// getDemangledBaseName: only names that are not Itanium-mangled (partialDemangle fails: "")
fn spm_demangled_base_name(name: const u8[:]) -> const u8[:] {
    if name.len >= 2 && name[0] == '_' && name[1] == 'Z' { sp_not_ported("the demangled base name of an Itanium-mangled function (stale profile call-graph matching)"); }
    if name.len >= 3 && name[0] == '_' && name[1] == '_' && name[2] == 'Z' { sp_not_ported("the demangled base name of an Itanium-mangled function (stale profile call-graph matching)"); }
    return "";
}

// ---------------------------------------------------------------------------------------------
// Anchors: AnchorMap = std::map<LineLocation, FunctionId> as sorted lists (line, disc, fid)

var spa_line: u32[>..];
var spa_disc: u32[>..];
var spa_fid: i32[>..];
// emplace into the list at [base..): sorted, first insert wins (or `dup_unknown`: a duplicate becomes the unknown callee)
fn spa_insert(base: i64, line: u32, disc: u32, fid: i32, dup_unknown: bool) {
    var k = base;
    while k < spa_line.len && loc_cmp(spa_line[k], spa_disc[k], line, disc) < 0 { k++; }
    if k < spa_line.len && spa_line[k] == line && spa_disc[k] == disc {
        if dup_unknown { spa_fid[k] = spid_of_name(SPM_UNKNOWN_INDIRECT); }
        return;
    }
    spa_line.push(0); spa_disc.push(0); spa_fid.push(0);
    var j = spa_line.len - 1;
    while j > k { spa_line[j] = spa_line[j - 1]; spa_disc[j] = spa_disc[j - 1]; spa_fid[j] = spa_fid[j - 1]; j--; }
    spa_line[k] = line; spa_disc[k] = disc; spa_fid[k] = fid;
}
// DILocation::getSubprogramLinkageName
fn spm_subprogram_linkage_name(dl: i32) -> const u8[:] {
    let sp = di_scope_subprogram(di_slot(dl, "scope"));
    if sp < 0 { return ""; }
    let ln = di_str(sp, "linkageName");
    if ln.len > 0 { return ln; }
    return di_str(sp, "name");
}
// findIRAnchors: appended at the end of spa_*; returns the start
fn spm_find_ir_anchors(f: i32) -> i64 {
    let base = spa_line.len;
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let dl = inst_get_md(i, MDK_DBG);
            if dl >= 0 {
                if sp_is_probe_based {
                    if pp_extract(i) {
                        if di_slot(dl, "inlinedAt") >= 0 { spm_insert_top_level_inlined(base, dl); }
                        else {
                            var cname: const u8[:] = "";
                            if is_callbase(i) && !ad_is_intrinsic(i) { cname = spm_canonical_callee(i); }
                            spa_insert(base, pp_id, 0, spid_of_name(cname), false);
                        }
                    }
                } else if is_callbase(i) && !ad_is_intrinsic(i) {
                    if di_slot(dl, "inlinedAt") >= 0 { spm_insert_top_level_inlined(base, dl); }
                    else {
                        let l, d = spl_callsite_id(dl);
                        spa_insert(base, l, d, spid_of_name(spm_canonical_callee(i)), false);
                    }
                }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    return base;
}
fn spm_canonical_callee(i: i32) -> const u8[:] {
    let c = called_function(i);
    if c < 0 { return SPM_UNKNOWN_INDIRECT; }
    return spl_canonical_str(val_name(c));
}
// FindTopLevelInlinedCallsite
fn spm_insert_top_level_inlined(base: i64, dl0: i32) {
    var dl = dl0;
    var prev: i32 = -1;
    loop {
        prev = dl;
        dl = di_slot(dl, "inlinedAt");
        if di_slot(dl, "inlinedAt") < 0 { break; }
    }
    let l, d = spl_callsite_id(dl);
    spa_insert(base, l, d, spid_of_name(spm_subprogram_linkage_name(prev)), false);
}
// findProfileAnchors
fn spm_find_profile_anchors(fs: i32) -> i64 {
    let base = spa_line.len;
    var b = spfs[fs].body;
    while b >= 0 {
        if (spb[b].line & 0x8000) == 0 {
            var t = spb[b].tg;
            while t >= 0 { spa_insert(base, spb[b].line, spb[b].disc, spt[t].fid, true); t = spt[t].next; }
        }
        b = spb[b].next;
    }
    var c = spfs[fs].cs;
    while c >= 0 {
        if (spc[c].line & 0x8000) == 0 { spa_insert(base, spc[c].line, spc[c].disc, spc[c].fid, true); }
        c = spc[c].next;
    }
    return base;
}

// ---------------------------------------------------------------------------------------------
// Matching

// functionHasProfile: the function without profile of the name (-1: none, i.e. it has a profile)
fn spm_without_profile(fid: i32) -> i32 { hm_get(spm_wo, spid_hash(fid), -1) as i32 }
// isProfileUnused
fn spm_profile_unused(pfid: i32) -> bool {
    if spl_symbol_has(pfid) { return false; }
    if spm_lto_phase == 1 || !sp_is_probe_based || !spid_is_str(pfid) { return true; }
    return !ppm_has_desc(md5_hash_u64(spl_canonical_str(spid_bytes(pfid))));
}
// functionMatchesProfile(IRFuncName, ProfileFuncName, FindMatchedProfileOnly = false)
fn spm_names_match(irf: i32, pf: i32) -> bool {
    if irf == pf { return true; }
    if !spm_salvage_unused { return false; }
    let f = spm_without_profile(irf);
    if f < 0 || !spm_profile_unused(pf) { return false; }
    let key = hk2(f, pf);
    let c = hm_get(spm_cache, key, -1);
    if c >= 0 { return c == 1; }
    let m = spm_matches_helper(f, pf);
    hm_put(spm_cache, key, if m { 1 } else { 0 });
    if m { spm_f2p_set(f, pf); }
    return m;
}
// functionMatchesProfile(IRFuncName, ProfileFuncName, FindMatchedProfileOnly = true)
fn spm_names_match_fo(irf: i32, pf: i32) -> bool {
    if irf == pf { return true; }
    if !spm_salvage_unused { return false; }
    let f = spm_without_profile(irf);
    if f < 0 || !spm_profile_unused(pf) { return false; }
    let c = hm_get(spm_cache, hk2(f, pf), -1);
    return c == 1;
}
// functionMatchesProfileHelper
fn spm_matches_helper(f: i32, pf: i32) -> bool {
    let irb = spm_demangled_base_name(val_name(f));
    let pb = spm_demangled_base_name(spid_bytes(pf));
    if irb.len > 0 && irb == pb { return true; }
    var fs = spm_flat_for_name(pf);
    if fs < 0 && flag_bool("load-func-profile-for-cg-matching", true) {
        if sp_format == SPF_EXT_BINARY { sp_not_ported("reading more ext-binary profiles for the stale profile call-graph matching"); }
        // the text / raw binary / gcc readers: read(FuncsToUse) is not implemented: no profile
        return false;
    }
    if fs < 0 { return false; }
    let minf = flag_u64("min-func-count-for-cg-matching", 5);
    if (spm_num_blocks(f) as u64) < minf || (spfs_body_size(fs) as u64) < minf { return false; }
    if sp_is_probe_based {
        let g = md5_hash_u64(spl_canonical_name(f));
        if ppm_has_desc(g) && ppm_desc_hash(g) == spfs[fs].hash { return true; }
    }
    let ir0 = spm_find_ir_anchors(f);
    let ir1 = spa_line.len;
    let pr0 = spm_find_profile_anchors(fs);
    let pr1 = spa_line.len;
    // getFilteredAnchorList
    let fi0 = spa_line.len;
    for k in ir0..ir1 { if spid_len(spa_fid[k]) != 0 { spa_line.push(spa_line[k]); spa_disc.push(spa_disc[k]); spa_fid.push(spa_fid[k]); } }
    let fi1 = spa_line.len;
    for k in pr0..pr1 { spa_line.push(spa_line[k]); spa_disc.push(spa_disc[k]); spa_fid.push(spa_fid[k]); }
    let fp1 = spa_line.len;
    let minc = flag_u64("min-call-count-for-cg-matching", 3);
    var r = false;
    if ((fi1 - fi0) as u64) >= minc && ((fp1 - fi1) as u64) >= minc {
        let mark = spl_lcs_a.len;
        let n = spm_lcs_fo(fi0, fi1, fi1, fp1);
        spl_lcs_a.resize(mark); spl_lcs_b.resize(mark);
        let sim = (n as f32) / ((fp1 - fi1) as f32);
        r = sim * (100 as f32) > (flag_u64("func-profile-similarity-threshold", 80) as f32);
    }
    spa_line.resize(ir0); spa_disc.resize(ir0); spa_fid.resize(ir0);
    return r;
}
fn spm_num_blocks(f: i32) -> i64 { var n: i64 = 0; var b = func_first_block(f); while b >= 0 { n++; b = block_next(b); } return n; }

// longestCommonSequence over the anchor ranges [a0, a1) and [b0, b1): the matched (IR loc, profile loc) pairs are
// appended to spl_lcs_a / spl_lcs_b (packed locations); returns the number of distinct matched IR locations
var spl_lcs_a: u64[>..];
var spl_lcs_b: u64[>..];
fn spm_lcs(a0: i64, a1: i64, b0: i64, b1: i64) -> i64 {
    let s1 = (a1 - a0) as i32;
    let s2 = (b1 - b0) as i32;
    let maxd = s1 + s2;
    if maxd == 0 { return 0; }
    let w = (2 * maxd + 1) as i64;
    var v: i32[>..<] = [];
    for k in w { v.push(-1); }
    v[(1 + maxd) as i64] = 0;
    var trace: i32[>..<] = [];   // Trace: depth-major copies of V
    var depth: i32 = 0;
    var found = false;
    while depth <= maxd && !found {
        for k in w { trace.push(v[k]); }
        var kk = -depth;
        while kk <= depth {
            var x: i32 = 0;
            if kk == -depth || (kk != depth && v[(kk - 1 + maxd) as i64] < v[(kk + 1 + maxd) as i64]) { x = v[(kk + 1 + maxd) as i64]; }
            else { x = v[(kk - 1 + maxd) as i64] + 1; }
            var y = x - kk;
            while x < s1 && y < s2 && spm_names_match(spa_fid[a0 + x as i64], spa_fid[b0 + y as i64]) { x++; y++; }
            v[(kk + maxd) as i64] = x;
            if x >= s1 && y >= s2 { found = true; break; }
            kk += 2;
        }
        if !found { depth++; }
    }
    if !found { return 0; }
    // Backtrack
    let start = spl_lcs_a.len;
    var x = s1;
    var y = s2;
    var d = (trace.len / w) as i32 - 1;
    while x > 0 || y > 0 {
        let pb = (d as i64) * w;
        let kk = x - y;
        var pk = kk;
        if kk == -d || (kk != d && trace[pb + (kk - 1 + maxd) as i64] < trace[pb + (kk + 1 + maxd) as i64]) { pk = kk + 1; } else { pk = kk - 1; }
        let px = trace[pb + (pk + maxd) as i64];
        let py = px - pk;
        while x > px && y > py {
            x--; y--;
            // MatchedAnchors.try_emplace(A, B)
            let ka = spm_pack(spa_line[a0 + x as i64], spa_disc[a0 + x as i64]);
            var dup = false;
            for j in start..spl_lcs_a.len { if spl_lcs_a[j] == ka { dup = true; } }
            if !dup { spl_lcs_a.push(ka); spl_lcs_b.push(spm_pack(spa_line[b0 + y as i64], spa_disc[b0 + y as i64])); }
        }
        if d == 0 { break; }
        x = px;
        y = py;
        d--;
    }
    return spl_lcs_a.len - start;
}

fn spm_lcs_fo(a0: i64, a1: i64, b0: i64, b1: i64) -> i64 {
    let s1 = (a1 - a0) as i32;
    let s2 = (b1 - b0) as i32;
    let maxd = s1 + s2;
    if maxd == 0 { return 0; }
    let w = (2 * maxd + 1) as i64;
    var v: i32[>..<] = [];
    for k in w { v.push(-1); }
    v[(1 + maxd) as i64] = 0;
    var trace: i32[>..<] = [];   // Trace: depth-major copies of V
    var depth: i32 = 0;
    var found = false;
    while depth <= maxd && !found {
        for k in w { trace.push(v[k]); }
        var kk = -depth;
        while kk <= depth {
            var x: i32 = 0;
            if kk == -depth || (kk != depth && v[(kk - 1 + maxd) as i64] < v[(kk + 1 + maxd) as i64]) { x = v[(kk + 1 + maxd) as i64]; }
            else { x = v[(kk - 1 + maxd) as i64] + 1; }
            var y = x - kk;
            while x < s1 && y < s2 && spm_names_match_fo(spa_fid[a0 + x as i64], spa_fid[b0 + y as i64]) { x++; y++; }
            v[(kk + maxd) as i64] = x;
            if x >= s1 && y >= s2 { found = true; break; }
            kk += 2;
        }
        if !found { depth++; }
    }
    if !found { return 0; }
    // Backtrack
    let start = spl_lcs_a.len;
    var x = s1;
    var y = s2;
    var d = (trace.len / w) as i32 - 1;
    while x > 0 || y > 0 {
        let pb = (d as i64) * w;
        let kk = x - y;
        var pk = kk;
        if kk == -d || (kk != d && trace[pb + (kk - 1 + maxd) as i64] < trace[pb + (kk + 1 + maxd) as i64]) { pk = kk + 1; } else { pk = kk - 1; }
        let px = trace[pb + (pk + maxd) as i64];
        let py = px - pk;
        while x > px && y > py {
            x--; y--;
            // MatchedAnchors.try_emplace(A, B)
            let ka = spm_pack(spa_line[a0 + x as i64], spa_disc[a0 + x as i64]);
            var dup = false;
            for j in start..spl_lcs_a.len { if spl_lcs_a[j] == ka { dup = true; } }
            if !dup { spl_lcs_a.push(ka); spl_lcs_b.push(spm_pack(spa_line[b0 + y as i64], spa_disc[b0 + y as i64])); }
        }
        if d == 0 { break; }
        x = px;
        y = py;
        d--;
    }
    return spl_lcs_a.len - start;
}
fn spm_matched_find(start: i64, ka: u64) -> i64 { for j in start..spl_lcs_a.len { if spl_lcs_a[j] == ka { return j; } } return -1; }

// matchNonCallsiteLocs
fn spm_match_non_callsite_locs(start: i64, ir0: i64, ir1: i64, lm: i32) {
    var delta: i32 = 0;
    var last: u64[>..<] = [];
    for k in ir0..ir1 {
        let line = spa_line[k];
        let disc = spa_disc[k];
        let j = spm_matched_find(start, spm_pack(line, disc));
        var matched = false;
        if j >= 0 {
            let cl = (spl_lcs_b[j] >> 32) as u32;
            let cd = (spl_lcs_b[j] & 0xFFFFFFFF) as u32;
            spm_update_matching(lm, line, disc, cl, cd);
            delta = (cl as! i32) - (line as! i32);
            for q in ((last.len + 1) / 2)..last.len {
                let ll = (last[q] >> 32) as u32;
                let ld = (last[q] & 0xFFFFFFFF) as u32;
                let cand = ((ll as u64 + (delta as! u32) as u64) & 0xFFFFFFFF) as u32;
                spm_update_matching(lm, ll, ld, cand, ld);
            }
            matched = true;
            last.resize(0);
        }
        if !matched {
            let cand = ((line as u64 + (delta as! u32) as u64) & 0xFFFFFFFF) as u32;
            spm_update_matching(lm, line, disc, cand, disc);
            last.push(spm_pack(line, disc));
        }
    }
}
fn spm_update_matching(lm: i32, fl: u32, fd: u32, tl: u32, td: u32) {
    let key = spm_lm_key(lm, fl, fd);
    if fl != tl || fd != td { hm_put(spm_lm, key, spm_pack(tl, td) as! i64); } else { hm_del(spm_lm, key); }
}

// ---------------------------------------------------------------------------------------------
// PseudoProbeManager::profileIsValid(F, Samples)

fn ppm_profile_is_valid(f: i32, fs: i32) -> bool {
    let g = md5_hash_u64(spl_canonical_name(f));
    let avail_ext = gv_linkage_sp(f) == LK_AVAILABLE_EXTERNALLY;
    if avail_ext || !ppm_has_desc(g) { return !spl_fn_has_str_attr(f, "profile-checksum-mismatch"); }
    return ppm_desc_hash(g) == spfs[fs].hash;
}
fn gv_linkage_sp(f: i32) -> i64 { globs[glob_of(f)].linkage as i64 }

// ---------------------------------------------------------------------------------------------
// Callsite match states (the staleness report): (canonical name, location) -> state, with each name's locations

var spm_ms = hm_new();
var spm_ms_names: i32[>..];      // the names with states, and their location lists in spm_ms_locs
var spm_ms_at: i64[>..];
var spm_ms_locs: u64[>..];       // linked: location, next index (in a parallel array)
var spm_ms_next: i64[>..];
var spm_ms_head = hm_new();      // name -> first location index
fn spm_ms_key(name: i32, loc: u64) -> u64 { md5_hash_u64(str(sbytes(name), ":", loc)) }
fn spm_ms_get(name: i32, loc: u64) -> i64 { hm_get(spm_ms, spm_ms_key(name, loc), 0) }
fn spm_ms_set(name: i32, loc: u64, st: i64) {
    let k = spm_ms_key(name, loc);
    if !hm_has(spm_ms, k) {
        let h = hm_get(spm_ms_head, (name as i64) as u64, -1);
        spm_ms_locs.push(loc);
        spm_ms_next.push(h);
        hm_put(spm_ms_head, (name as i64) as u64, spm_ms_locs.len - 1);
    }
    hm_put(spm_ms, k, st);
}
fn spm_is_mismatch(st: i64) -> bool { st == 2 || st == 4 || st == 6 }

// recordCallsiteMatchStates (lm < 0: before matching)
fn spm_record_states(f: i32, ir0: i64, ir1: i64, pr0: i64, pr1: i64, lm: i32) {
    let post = lm >= 0;
    let name = intern(spl_canonical_str(val_name(f)));
    for k in ir0..ir1 {
        var pl = spa_line[k];
        var pd = spa_disc[k];
        if post { let ok, l2, d2 = spm_lm_find(lm, pl, pd); if ok { pl = l2; pd = d2; } }
        var j: i64 = -1;
        for q in pr0..pr1 { if spa_line[q] == pl && spa_disc[q] == pd { j = q; } }
        if j < 0 { continue; }
        if spa_fid[k] == spa_fid[j] {
            let loc = spm_pack(pl, pd);
            let st = spm_ms_get(name, loc);
            if st == 0 { spm_ms_set(name, loc, 1); }
            else if post {
                if st == 1 { spm_ms_set(name, loc, 3); } else if st == 2 { spm_ms_set(name, loc, 5); }
            }
        }
    }
    for q in pr0..pr1 {
        let loc = spm_pack(spa_line[q], spa_disc[q]);
        let st = spm_ms_get(name, loc);
        if st == 0 { spm_ms_set(name, loc, 2); }
        else if post {
            if st == 2 { spm_ms_set(name, loc, 4); } else if st == 1 { spm_ms_set(name, loc, 6); }
        }
    }
}

// runStaleProfileMatching
fn spm_run_stale_matching(f: i32, ir0: i64, ir1: i64, pr0: i64, pr1: i64, lm: i32, run_cfg: bool, run_cg: bool) {
    if !run_cfg && !run_cg { return; }
    // getFilteredAnchorList
    let fi0 = spa_line.len;
    for k in ir0..ir1 { if spid_len(spa_fid[k]) != 0 { spa_line.push(spa_line[k]); spa_disc.push(spa_disc[k]); spa_fid.push(spa_fid[k]); } }
    let fi1 = spa_line.len;
    for k in pr0..pr1 { spa_line.push(spa_line[k]); spa_disc.push(spa_disc[k]); spa_fid.push(spa_fid[k]); }
    let fp1 = spa_line.len;
    if fi1 == fi0 || fp1 == fi1 { return; }
    let maxc = flag_u64("salvage-stale-profile-max-callsites", 0xFFFFFFFF);
    if ((fi1 - fi0) as u64) > maxc || ((fp1 - fi1) as u64) > maxc { return; }
    let start = spl_lcs_a.len;
    let n = if run_cg { spm_lcs(fi0, fi1, fi1, fp1) } else { spm_lcs_fo(fi0, fi1, fi1, fp1) };
    // the 1:1 check of the matched anchors
    for k in ir0..ir1 {
        let callee = spm_module_function(spa_fid[k]);
        if callee < 0 { continue; }
        var panchor: i32 = -1;
        let j = spm_matched_find(start, spm_pack(spa_line[k], spa_disc[k]));
        if j < 0 {
            let q = spm_f2p_find(callee);
            if q < 0 { continue; }
            panchor = spm_f2p_p[q];
        } else {
            let bl = (spl_lcs_b[j] >> 32) as u32;
            let bd = (spl_lcs_b[j] & 0xFFFFFFFF) as u32;
            var pj: i64 = -1;
            for q in pr0..pr1 { if spa_line[q] == bl && spa_disc[q] == bd { pj = q; } }
            if pj < 0 { continue; }
            panchor = spa_fid[pj];
        }
        let ck = spid_hash(panchor);
        let cached = hm_get(spm_anchor_cache, ck, -1);
        if cached < 0 { hm_put(spm_anchor_cache, ck, callee as i64); }
        else if (cached as i32) != callee {
            sp_not_ported("stale profile matching: a profile matched to two functions (a new flattened profile for the conflict)");
        }
    }
    if run_cfg { spm_match_non_callsite_locs(start, ir0, ir1, lm); }
    spl_lcs_a.resize(start);
    spl_lcs_b.resize(start);
}
// M.getFunction(Name)
fn spm_module_function(fid: i32) -> i32 {
    if !spid_is_str(fid) { return -1; }
    let name = spid_bytes(fid);
    if name.len == 0 { return -1; }
    var f = modules[spm_module].first_func;
    while f >= 0 { if val_name(f) == name { return f; } f = globs[glob_of(f)].next; }
    return -1;
}
var spm_module: i32 = -1;

// getIRToProfileLocationMap(FS): FuncMappings[FS.getFuncName()]
fn spm_locmap_for(fs: i32) -> i32 {
    let name = (spid[spfs[fs].fid].name as i64) as u64;
    let e = hm_get(spm_mapping, name, -1);
    if e >= 0 { return e as i32; }
    let lm = spm_nlocmaps;
    spm_nlocmaps++;
    hm_put(spm_mapping, name, lm as i64);
    return lm;
}

// runOnFunction
fn spm_run_on_function(f: i32) {
    var fs = spm_flat_for(f);
    if spm_salvage_unused && fs < 0 {
        let q = spm_f2p_find(f);
        if q >= 0 {
            fs = spm_flat_for_name(spm_f2p_p[q]);
            if fs < 0 && flag_bool("load-func-profile-for-cg-matching", true) {
                fs = sp_get_samples_for_name(spid_bytes(spm_f2p_p[q]));
            }
        }
    }
    if fs < 0 { return; }
    let ir0 = spm_find_ir_anchors(f);
    let ir1 = spa_line.len;
    let pr0 = spm_find_profile_anchors(fs);
    let pr1 = spa_line.len;
    if spm_report || spm_persist { spm_record_states(f, ir0, ir1, pr0, pr1, -1); }
    if spm_salvage_stale {
        let mismatch = sp_is_probe_based && !ppm_profile_is_valid(f, fs);
        let run_cfg = !sp_is_probe_based || mismatch;
        let run_cg = spm_salvage_unused;
        if mismatch && spm_lto_phase == 1 { spm_add_fn_str_attr(f, "profile-checksum-mismatch"); }
        let lm = spm_locmap_for(fs);
        spm_run_stale_matching(f, ir0, ir1, pr0, pr1, lm, run_cfg, run_cg);
        if run_cfg && (spm_report || spm_persist) { spm_record_states(f, ir0, ir1, pr0, pr1, lm); }
    }
    spa_line.resize(ir0); spa_disc.resize(ir0); spa_fid.resize(ir0);
}

// findFunctionsWithoutProfile
fn spm_find_functions_without_profile(m: i32) {
    hm_clear(spm_wo);
    if sp_use_md5 { return; }
    var names = hm_new();
    for n in sp_name_table { if spid_is_str(n) { hm_put(names, (spid[n].name as i64) as u64, 1); } }
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) {
            let canon = spl_canonical_str(val_name(f));
            let fs = spm_flat_for(f);
            let cn = (intern(canon) as i64) as u64;
            if fs < 0 && !hm_has(names, cn) && !(sp_has_psl && sp_psl_contains(canon)) {
                hm_put(spm_wo, md5_hash_u64(canon), f as i64);
                spm_wo_list.push(f);
            }
        }
        f = globs[glob_of(f)].next;
    }
}
var spm_wo_list: i32[>..];

// matchFunctionsWithoutProfileByBasename
fn spm_match_by_basename() {
    if spm_wo_list.len == 0 || !flag_bool("load-func-profile-for-cg-matching", true) { return; }
    if sp_name_table.len == 0 { return; }
    for f in spm_wo_list { let b = spm_demangled_base_name(val_name(f)); }
    // every base name is empty (no Itanium-mangled names): OrphansByBaseName is empty
}

// UpdateWithSalvagedProfiles
fn spm_update_with_salvaged() {
    for k in spm_f2p_f.len {
        let f = spm_f2p_f[k];
        let p = spm_f2p_p[k];
        for j in k { if spm_f2p_p[j] == p { sp_not_ported("stale profile matching: two functions matched to one profile (SymbolMap emplace order)"); } }
        let fname = spid_of_name(val_name(f));
        // FuncNameToProfNameMap->emplace(FuncName, ProfName)
        if !hm_has(sp_f2p_map, spid_hash(fname)) { hm_put(sp_f2p_map, spid_hash(fname), p as i64); }
        // SymbolMap->erase(FuncName); SymbolMap->emplace(ProfName, F)
        hm_del(spl_sym, spid_hash(fname));
        hm_del(spl_sym_kind, spid_hash(fname));
        if !hm_has(spl_sym, spid_hash(p)) { hm_put(spl_sym, spid_hash(p), f as i64); hm_put(spl_sym_kind, spid_hash(p), 1); }
    }
    if spm_f2p_f.len > 0 && sp_format == SPF_EXT_BINARY { sp_not_ported("reading the salvaged profiles of an ext-binary profile (Reader.read)"); }
}

// distributeIRToProfileLocationMap
recursive fn spm_distribute(fs: i32) {
    if spid_is_str(spfs[fs].fid) {
        let e = hm_get(spm_mapping, (spid[spfs[fs].fid].name as i64) as u64, -1);
        if e >= 0 { spfs[fs].locmap = e as i32; }
    }
    var c = spfs[fs].cs;
    while c >= 0 { spm_distribute(spc[c].fs); c = spc[c].next; }
}

// ---------------------------------------------------------------------------------------------
// computeAndReportProfileStaleness

var spr_stale_fn: u64 = 0;
var spr_mismatched_fn_samples: u64 = 0;
var spr_total_fn: u64 = 0;
var spr_total_samples: u64 = 0;
var spr_mismatched_cs: u64 = 0;
var spr_recovered_cs: u64 = 0;
var spr_total_cs: u64 = 0;
var spr_mismatched_cs_samples: u64 = 0;
var spr_recovered_cs_samples: u64 = 0;
var spr_cg_fn: u64 = 0;
var spr_cg_samples: u64 = 0;

recursive fn spr_count_mismatched_fn_samples(fs: i32, top: bool) {
    let g = spfs_guid(fs);
    if !ppm_has_desc(g) { return; }
    if ppm_desc_hash(g) != spfs[fs].hash {
        if top { spr_stale_fn++; }
        spr_mismatched_fn_samples += spfs[fs].total;
        return;
    }
    var c = spfs[fs].cs;
    while c >= 0 { spr_count_mismatched_fn_samples(spc[c].fs, false); c = spc[c].next; }
}
recursive fn spr_count_mismatched_callsite_samples(fs: i32) {
    if !spid_is_str(spfs[fs].fid) { return; }
    let name = spid[spfs[fs].fid].name;
    if hm_get(spm_ms_head, (name as i64) as u64, -1) < 0 { return; }
    var b = spfs[fs].body;
    while b >= 0 {
        let st = spm_ms_get(name, spm_pack(spb[b].line, spb[b].disc));
        if spm_is_mismatch(st) { spr_mismatched_cs_samples += spb[b].samples; }
        else if st == 5 { spr_recovered_cs_samples += spb[b].samples; }
        b = spb[b].next;
    }
    var c = spfs[fs].cs;
    while c >= 0 {
        let line = spc[c].line;
        let disc = spc[c].disc;
        let st = spm_ms_get(name, spm_pack(line, disc));
        var sum: u64 = 0;
        var k = c;
        while spc_at(k, line, disc) { sum += spfs[spc[k].fs].total; k = spc[k].next; }
        if spm_is_mismatch(st) { spr_mismatched_cs_samples += sum; }
        else if st == 5 { spr_recovered_cs_samples += sum; }
        if !spm_is_mismatch(st) {
            k = c;
            while spc_at(k, line, disc) { spr_count_mismatched_callsite_samples(spc[k].fs); k = spc[k].next; }
        }
        c = k;
    }
}
fn spr_count_mismatch_callsites(fs: i32) {
    if !spid_is_str(spfs[fs].fid) { return; }
    let name = spid[spfs[fs].fid].name;
    var j = hm_get(spm_ms_head, (name as i64) as u64, -1);
    while j >= 0 {
        spr_total_cs++;
        let st = spm_ms_get(name, spm_ms_locs[j]);
        if spm_is_mismatch(st) { spr_mismatched_cs++; } else if st == 5 { spr_recovered_cs++; }
        j = spm_ms_next[j];
    }
}
recursive fn spr_count_cg_recovered(fs: i32, recovered: HMap&) {
    if hm_has(recovered, spid_hash(spfs[fs].fid)) { spr_cg_samples += spfs[fs].total; return; }
    var c = spfs[fs].cs;
    while c >= 0 { spr_count_cg_recovered(spc[c].fs, recovered); c = spc[c].next; }
}
fn spm_compute_and_report(m: i32) {
    if !spm_report && !spm_persist { return; }
    spr_stale_fn = 0; spr_mismatched_fn_samples = 0; spr_total_fn = 0; spr_total_samples = 0; spr_mismatched_cs = 0;
    spr_recovered_cs = 0; spr_total_cs = 0; spr_mismatched_cs_samples = 0; spr_recovered_cs_samples = 0; spr_cg_fn = 0;
    spr_cg_samples = 0;
    var recovered = hm_new();
    if spm_salvage_unused {
        for k in spm_f2p_f.len {
            hm_put(recovered, spid_hash(spm_f2p_p[k]), 1);
            if gv_linkage_sp(spm_f2p_f[k]) == LK_AVAILABLE_EXTERNALLY { continue; }
            spr_cg_fn++;
        }
    }
    var f = modules[m].first_func;
    while f >= 0 {
        if !spl_skip_function(f) && gv_linkage_sp(f) != LK_AVAILABLE_EXTERNALLY {
            let fs = sp_get_samples_for_name(spl_canonical_name(f));
            if fs >= 0 {
                spr_total_fn++;
                spr_total_samples += spfs[fs].total;
                if spm_salvage_unused && recovered.n > 0 { spr_count_cg_recovered(fs, recovered); }
                if sp_is_probe_based { spr_count_mismatched_fn_samples(fs, true); }
                spr_count_mismatch_callsites(fs);
                spr_count_mismatched_callsite_samples(fs);
            }
        }
        f = globs[glob_of(f)].next;
    }
    if spm_report {
        var s: u8[>..] = [];
        if sp_is_probe_based {
            s.append(str("(", spr_stale_fn, "/", spr_total_fn, ") of functions' profile are invalid and (", spr_mismatched_fn_samples, "/",
                         spr_total_samples, ") of samples are discarded due to function hash mismatch.\n"));
        }
        if spm_salvage_unused {
            s.append(str("(", spr_cg_fn, "/", spr_total_fn, ") of functions' profile are matched and (", spr_cg_samples, "/", spr_total_samples,
                         ") of samples are reused by call graph matching.\n"));
        }
        s.append(str("(", spr_mismatched_cs + spr_recovered_cs, "/", spr_total_cs, ") of callsites' profile are invalid and (",
                     spr_mismatched_cs_samples + spr_recovered_cs_samples, "/", spr_total_samples,
                     ") of samples are discarded due to callsite location mismatch.\n"));
        s.append(str("(", spr_recovered_cs, "/", spr_recovered_cs + spr_mismatched_cs, ") of callsites and (", spr_recovered_cs_samples, "/",
                     spr_recovered_cs_samples + spr_mismatched_cs_samples, ") of samples are recovered by stale profile matching.\n"));
        write_stderr(s[..]);
    }
    if spm_persist {
        var opsv: i32[>..<] = [];
        if sp_is_probe_based {
            spr_stat(opsv, "NumStaleProfileFunc", spr_stale_fn);
            spr_stat(opsv, "TotalProfiledFunc", spr_total_fn);
            spr_stat(opsv, "MismatchedFunctionSamples", spr_mismatched_fn_samples);
            spr_stat(opsv, "TotalFunctionSamples", spr_total_samples);
        }
        if spm_salvage_unused {
            spr_stat(opsv, "NumCallGraphRecoveredProfiledFunc", spr_cg_fn);
            spr_stat(opsv, "NumCallGraphRecoveredFuncSamples", spr_cg_samples);
        }
        spr_stat(opsv, "NumMismatchedCallsites", spr_mismatched_cs);
        spr_stat(opsv, "NumRecoveredCallsites", spr_recovered_cs);
        spr_stat(opsv, "TotalProfiledCallsites", spr_total_cs);
        spr_stat(opsv, "MismatchedCallsiteSamples", spr_mismatched_cs_samples);
        spr_stat(opsv, "RecoveredCallsiteSamples", spr_recovered_cs_samples);
        let md = md_get(MK_TUPLE, -1, opsv, false);
        let nmd = dbgify_named_md_get_or_insert(m, "llvm.stats");
        dbgify_named_md_add(nmd, md);
    }
}
fn spr_stat(opsv: i32[>..<]&, name: const u8[:], v: u64) {
    opsv.push(md_string(name));
    opsv.push(md_value(c_int(T_I64, v as! i64)));
}

// SampleProfileMatcher::runOnModule
fn spm_run_on_module(m: i32, lto_phase: i64) {
    spm_module = m;
    spm_lto_phase = lto_phase;
    hm_clear(spm_cache); hm_clear(spm_anchor_cache); hm_clear(spm_mapping); hm_clear(spm_lm);
    hm_clear(spm_ms); hm_clear(spm_ms_head); spm_ms_locs.resize(0); spm_ms_next.resize(0);
    spm_nlocmaps = 0;
    spm_f2p_f.resize(0); spm_f2p_p.resize(0); spm_wo_list.resize(0);
    spa_line.resize(0); spa_disc.resize(0); spa_fid.resize(0);
    spl_lcs_a.resize(0); spl_lcs_b.resize(0);
    spm_flat = spmm_new();
    var l: i32[>..<] = [];
    spm_list(l);
    spf_flatten(l[..], spm_flat, sp_is_cs);
    var nf: i64 = 0;
    var f = modules[m].first_func;
    while f >= 0 { nf++; f = globs[glob_of(f)].next; }
    spm_salvage_unused = spm_salvage_unused && (nf as u64) < flag_u64("salvage-unused-profile-max-functions", 0xFFFFFFFF);
    if spm_salvage_unused {
        spm_find_functions_without_profile(m);
        spm_match_by_basename();
    }
    // buildTopDownFuncOrder
    var order: i32[>..<] = [];
    lcg_get(m);
    lcg_build_ref_sccs();
    var r = lcg_postorder_from(0);
    while r >= 0 {
        for ci in lcg_rc_size(r) {
            let c = lcg_rc_scc(r, ci);
            for ni in lcg_scc_size(c) { let fv = lcg_fn(lcg_scc_node(c, ni)); if !spl_skip_function(fv) { order.push(fv); } }
        }
        r = lcg_postorder_next(r);
    }
    var k = order.len - 1;
    while k >= 0 { spm_run_on_function(order[k]); k--; }
    if spm_salvage_unused { spm_update_with_salvaged(); }
    if spm_salvage_stale {
        var pl: i32[>..<] = [];
        spm_list(pl);
        for fs in pl { spm_distribute(fs); }
    }
    spm_compute_and_report(m);
}

// F.addFnAttr(Kind): a string attribute without a value
fn spm_add_fn_str_attr(f: i32, k: const u8[:]) {
    let g = glob_of(f);
    let l = globs[g].attrs;
    let s = alist_fn(l);
    var xs: i32[>..<] = [];
    for j in aset_n(s) {
        let a = aset_attr(s, j);
        if attrs[a].kind == 0 && sbytes(attrs[a].skey) == k { continue; }
        xs.push(a);
    }
    xs.push(attr_str(k, "", false));
    var sets: i32[>..<] = [];
    sets.push(aset_get(xs));
    if l != 0 { for j in (alists[l].n as i64) { if j > 0 { sets.push(alist_runs[alists[l].at + j]); } } }
    globs[g].attrs = alist_get(sets);
}
