// Sample profile readers: port of llvm/lib/ProfileData/SampleProfReader.cpp (SampleProfileReader::create, the
// format detection, SampleProfileReaderText::readImpl with ParseHead / ParseLine / parseMetadata, computeSummary,
// getSamplesFor) and llvm/include/llvm/ProfileData/SampleProfReader.h, plus SampleProfileSummaryBuilder
// (llvm/lib/ProfileData/ProfileSummaryBuilder.cpp) and ProfileSummary::getMD (llvm/lib/IR/ProfileSummary.cpp).
// The binary formats are in sample_prof_binary.goose.
//
// Errors: LLVM reports a reader error as a DiagnosticInfoSampleProfile error (`error: <file>[:<line>]: <msg>`) and
// the loader gives up, opt carries on and exits 1 without output. We print the same diagnostics and exit at once.
import std;
import ir;
import md5;
import flags;
import scev;
import debugify;
import constfold;
import sample_prof;
import mergefunc;

var sp_file: u8[>..];          // the profile file name
var sp_buf: u8[>..];           // the whole profile file
var sp_format: i64 = 0;        // SPF_*
let SPF_TEXT: i64 = 1;
let SPF_RAW_BINARY: i64 = 2;
let SPF_EXT_BINARY: i64 = 3;
let SPF_GCC: i64 = 4;
var sp_in_header: bool = false;
var sp_skip_flat_prof: bool = false;
var sp_partial: bool = false;      // ProfileSummary::isPartialProfile (ext-binary SecFlagPartial)
var sp_mask_bit_from: u32 = 0;     // MaskedBitFrom (FS discriminators)
var sp_has_psl: bool = false;      // a ProfileSymbolList was read
var sp_name_table: i32[>..];       // getNameTable (FunctionIds)

// ---------------------------------------------------------------------------------------------
// StringRef operations on slices with LLVM's size_t positions (npos = all ones)

let SR_NPOS: u64 = 0xFFFFFFFFFFFFFFFF;
fn sr_sub(s: const u8[:], start0: u64, n0: u64) -> const u8[:] {
    let len = s.len as u64;
    let start = if start0 < len { start0 } else { len };
    let n = if n0 < len - start { n0 } else { len - start };
    let a = start as i64;
    let b = (start + n) as i64;
    return s[a..b];
}
fn sr_from(s: const u8[:], start: u64) -> const u8[:] { return sr_sub(s, start, SR_NPOS); }
fn spr_find(s: const u8[:], c: u8) -> u64 {
    for k in s.len { if s[k] == c { return k as u64; } }
    return SR_NPOS;
}
fn sr_find_not(s: const u8[:], c: u8) -> u64 {
    for k in s.len { if s[k] != c { return k as u64; } }
    return SR_NPOS;
}
// rfind(C, From)
fn sr_rfind(s: const u8[:], c: u8, from: u64) -> u64 {
    var i = if from < (s.len as u64) { from } else { s.len as u64 };
    while i != 0 { i--; if s[i as i64] == c { return i; } }
    return SR_NPOS;
}
fn sr_find_str(s: const u8[:], pat: const u8[:]) -> u64 {
    if pat.len > s.len { return SR_NPOS; }
    for k in s.len - pat.len + 1 { if s[k..k + pat.len] == pat { return k as u64; } }
    return SR_NPOS;
}
fn sr_trim(s0: const u8[:]) -> const u8[:] {
    var s = s0;
    while s.len > 0 && sr_is_ws(s[0]) { s = s[1..]; }
    while s.len > 0 && sr_is_ws(s[s.len - 1]) { s = s[..s.len - 1]; }
    return s;
}
fn sr_is_ws(c: u8) -> bool { c == ' ' || c == '\t' || c == '\n' || c == 11 || c == 12 || c == '\r' }
// getAsInteger(10, uint64_t): (ok, value)
fn sr_as_u64(s: const u8[:]) -> bool, u64 {
    if s.len == 0 { return false, 0; }
    var v: u64 = 0;
    for c in s {
        if c < '0' || c > '9' { return false, 0; }
        let d = (c - '0') as u64;
        if v > (0xFFFFFFFFFFFFFFFF - d) / 10 { return false, 0; }
        v = v * 10 + d;
    }
    return true, v;
}
fn sr_as_u32(s: const u8[:]) -> bool, u32 {
    let ok, v = sr_as_u64(s);
    if !ok || v > 0xFFFFFFFF { return false, 0; }
    return true, v as u32;
}
// getAsInteger(10, int)
fn sr_as_i32(s0: const u8[:]) -> bool, i32 {
    var s = s0;
    var neg = false;
    if s.len > 0 && s[0] == '-' { neg = true; s = s[1..]; }
    let ok, v = sr_as_u64(s);
    if !ok { return false, 0; }
    if neg { if v > 0x80000000 { return false, 0; } return true, (-(v as i64)) as i32; }
    if v > 0x7FFFFFFF { return false, 0; }
    return true, v as i32;
}

// ---------------------------------------------------------------------------------------------
// Diagnostics

fn sp_diag_error(line: i64, msg: const u8[:]) {
    if sp_file.len > 0 {
        if line > 0 { write_stderr(str("error: ", sp_file[..], ":", line, ": ", msg, "\n")); }
        else { write_stderr(str("error: ", sp_file[..], ": ", msg, "\n")); }
    } else { write_stderr(str("error: ", msg, "\n")); }
}
// returning EC from create() / read()
fn spr_fail(ec_msg: const u8[:]) {
    if sp_in_header { sp_diag_error(0, str("Could not open profile: ", ec_msg)); }
    else { sp_diag_error(0, str("profile reading failed: ", ec_msg)); }
    exit(1);
}
let SP_ERR_MALFORMED: const u8[:] = "Malformed sample profile data";
let SP_ERR_TRUNCATED: const u8[:] = "Truncated profile data";
// reportError(LineNumber, Msg) and `return sampleprof_error::malformed`
fn sp_report_error(line: i64, msg: const u8[:]) {
    sp_diag_error(line, msg);
    spr_fail(SP_ERR_MALFORMED);
}
fn sp_warn(line: i64, msg: const u8[:]) {
    if line > 0 { write_stderr(str("warning: ", sp_file[..], ":", line, ": ", msg, "\n")); }
    else { write_stderr(str("warning: ", sp_file[..], ": ", msg, "\n")); }
}

// ---------------------------------------------------------------------------------------------
// SampleContext hashing and the profile map

// std::hash<std::string> (libstdc++ _Hash_bytes, 64-bit, seed 0xc70f6907)
fn sp_std_hash_string(s: const u8[:]) -> u64 {
    let mul: u64 = 0xc6a4a7935bd1e995;
    var len = s.len as u64;
    var h: u64 = 0xc70f6907 ^ (len * mul);
    var k: i64 = 0;
    let aligned = s.len - (s.len & 7);
    while k < aligned {
        var d: u64 = 0;
        for j in 8 { d = d | ((s[k + j] as u64) << ((j * 8) as u64)); }
        d = d * mul;
        d = d ^ (d >> 47);
        d = d * mul;
        h = h ^ d;
        h = h * mul;
        k += 8;
    }
    let rem = s.len & 7;
    if rem != 0 {
        var d: u64 = 0;
        var j = rem - 1;
        loop {
            d = (d << 8) + (s[aligned + j] as u64);
            if j == 0 { break; }
            j--;
        }
        h = h ^ d;
        h = h * mul;
    }
    h = h ^ (h >> 47);
    h = h * mul;
    h = h ^ (h >> 47);
    return h;
}
// SampleContextFrame::getHashCode
fn sp_frame_hash(f: i32, line: u32, disc: u32) -> u64 {
    let name_hash = if spid_is_str(f) { sp_std_hash_string(spid_bytes(f)) } else { spid_hash(f) };
    let loc_id: u64 = ((disc as u64) << 32) | (line as u64);
    return name_hash + (loc_id << 5) + loc_id;
}
// SampleContext::getHashCode
fn sp_ctx_hash(fs: i32) -> u64 {
    if !spfs_has_context(fs) { return spid_hash(spfs[fs].fid); }
    // hash_combine_range of the frames' hashes = xxh3 of their bytes ^ the release execution seed
    var buf: u8[>..<] = [];
    for k in spfs[fs].nctx as i64 {
        let fr = spfr[spfs[fs].ctx as i64 + k];
        let h = sp_frame_hash(fr.fid, fr.line, fr.disc);
        for j in 8 { buf.push(((h >> ((j * 8) as u64)) & 0xFF) as u8); }
    }
    return xxh3_64bits(buf[..]) ^ 0xff51afd7ed558ccd;
}

// Profiles.create(Ctx): fs is a fresh record carrying the context; the map's record (fs, or an existing one)
fn sp_profiles_create(fs: i32) -> i32 {
    let h = sp_ctx_hash(fs);
    let e = spm_find(h);
    if e >= 0 { return e; }
    spm_insert(h, fs);
    return fs;
}
// SampleProfileReader::getSamplesFor(StringRef)
fn sp_get_samples_for_name(name: const u8[:]) -> i32 {
    let fs = spm_find(md5_hash_u64(name));
    if fs >= 0 { return fs; }
    if sp_f2p_map.n > 0 {
        let r = hm_get(sp_f2p_map, md5_hash_u64(name), -1);
        if r >= 0 { return spm_find(md5_hash_u64(spid_bytes(r as i32))); }
    }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// The text format

var spl_pos: i64 = 0;
var spl_line: i64 = 0;
var spl_start: i64 = 0;
var spl_end: i64 = 0;
var spl_eof: bool = false;
// line_iterator(Buffer, SkipBlanks = true, CommentMarker = '#')
fn spl_next() {
    let n = sp_buf.len;
    loop {
        if spl_pos >= n { spl_eof = true; return; }
        if sp_buf[spl_pos] == '\n' { spl_pos++; spl_line++; continue; }
        if sp_buf[spl_pos] == '\r' && spl_pos + 1 < n && sp_buf[spl_pos + 1] == '\n' { spl_pos += 2; spl_line++; continue; }
        if sp_buf[spl_pos] == '#' {
            while spl_pos < n && sp_buf[spl_pos] != '\n' { spl_pos++; }
            continue;
        }
        break;
    }
    spl_start = spl_pos;
    while spl_pos < n && sp_buf[spl_pos] != '\n' && !(sp_buf[spl_pos] == '\r' && spl_pos + 1 < n && sp_buf[spl_pos + 1] == '\n') { spl_pos++; }
    spl_end = spl_pos;
    spl_line++;
    if spl_pos < n { if sp_buf[spl_pos] == '\r' { spl_pos += 2; } else { spl_pos++; } }
}
fn spl_cur() -> const u8[:] { return sp_buf[spl_start..spl_end]; }
fn spl_begin() { spl_pos = 0; spl_line = 0; spl_eof = false; spl_next(); }

// ParseHead: (ok, name start, name length, NumSamples, NumHeadSamples)
fn sp_parse_head(input: const u8[:]) -> bool, u64, u64, u64 {
    if input.len == 0 || input[0] == ' ' { return false, 0, 0, 0; }
    let n2 = sr_rfind(input, ':', SR_NPOS);
    let n1 = sr_rfind(input, ':', n2 - 1);
    let ok1, ns = sr_as_u64(sr_sub(input, n1 + 1, n2 - n1 - 1));
    if !ok1 { return false, 0, 0, 0; }
    let ok2, nh = sr_as_u64(sr_from(input, n2 + 1));
    if !ok2 { return false, 0, 0, 0; }
    return true, n1, ns, nh;
}

let SPLT_CALLSITE: i64 = 0;
let SPLT_BODY: i64 = 1;
let SPLT_METADATA: i64 = 2;
let SPLT_VTABLE: i64 = 3;
// ParseLine's outputs
var spp_type: i64 = 0;
var spp_depth: u32 = 0;
var spp_num: u64 = 0;
var spp_line: u32 = 0;
var spp_disc: u32 = 0;
var spp_callee_s: i64 = 0;     // CalleeName as a range of the current line
var spp_callee_n: i64 = 0;
var spp_tnames: i32[>..];      // TargetCountMap: names (string ids) and counts
var spp_tcounts: u64[>..];
var spp_hash: u64 = 0;
var spp_attrs: u32 = 0;
var spp_flat: bool = false;

fn spp_set_target(name: const u8[:], c: u64) {
    let n = intern(name);
    for k in spp_tnames.len { if spp_tnames[k] == n { spp_tcounts[k] = c; return; } }
    spp_tnames.push(n);
    spp_tcounts.push(c);
}
fn sp_is_offset_legal(l: u32) -> bool { (l & 0xffff) == l }
// parseMetadata
fn sp_parse_metadata(input: const u8[:]) -> bool {
    if input.len >= 13 && input[..13] == "!CFGChecksum:" {
        let ok, v = sr_as_u64(sr_trim(input[13..]));
        if ok { spp_hash = v; }
        return ok;
    }
    if input.len >= 12 && input[..12] == "!Attributes:" {
        let ok, v = sr_as_u32(sr_trim(input[12..]));
        if ok { spp_attrs = v; }
        return ok;
    }
    return false;
}
// ParseLine
fn sp_parse_line(input: const u8[:]) -> bool {
    var depth: i64 = 0;
    while depth < input.len && input[depth] == ' ' { depth++; }
    spp_depth = depth as u32;
    if depth == 0 { return false; }
    if input[depth] == '!' {
        spp_type = SPLT_METADATA;
        if input == " !Flat" { spp_flat = true; return true; }
        return sp_parse_metadata(input[depth..]);
    }
    let n1 = spr_find(input, ':');
    let loc = sr_sub(input, depth as u64, n1 - (depth as u64));
    let n2 = spr_find(loc, '.');
    if n2 == SR_NPOS {
        let ok, v = sr_as_u32(loc);
        if !ok || !sp_is_offset_legal(v) { return false; }
        spp_line = v;
        spp_disc = 0;
    } else {
        let ok, v = sr_as_u32(sr_sub(loc, 0, n2));
        if !ok { return false; }
        spp_line = v;
        let ok2, d = sr_as_u32(sr_from(loc, n2 + 1));
        if !ok2 { return false; }
        spp_disc = d;
    }
    var rest = sr_from(input, n1 + 2);
    let rest_off = input.len - rest.len;
    if rest.len > 0 && rest[0] >= '0' && rest[0] <= '9' {
        spp_type = SPLT_BODY;
        var n3 = spr_find(rest, ' ');
        if n3 == SR_NPOS {
            let ok, v = sr_as_u64(rest);
            if !ok { return false; }
            spp_num = v;
        } else {
            let ok, v = sr_as_u64(sr_sub(rest, 0, n3));
            if !ok { return false; }
            spp_num = v;
        }
        while n3 != SR_NPOS {
            n3 += sr_find_not(sr_from(rest, n3), ' ');
            rest = sr_from(rest, n3);
            n3 = spr_find(rest, ':');
            if n3 == SR_NPOS || n3 == 0 { return false; }
            var count: u64 = 0;
            var n4: u64 = 0;
            var target_n: u64 = 0;
            loop {
                let after = sr_from(rest, n3 + 1);
                target_n = n3;
                n4 = spr_find(after, ' ');
                n4 = if n4 != SR_NPOS { n3 + n4 + 1 } else { rest.len as u64 };
                let ok, c = sr_as_u64(sr_sub(rest, n3 + 1, n4 - n3 - 1));
                if ok { count = c; break; }
                let n5 = spr_find(after, ':');
                if n5 == SR_NPOS { return false; }
                n3 += n5 + 1;
            }
            spp_set_target(sr_sub(rest, 0, target_n), count);
            if n4 == (rest.len as u64) { break; }
            n3 = n4;
        }
    } else if rest.len >= 7 && rest[..7] == "vtables" {
        spp_type = SPLT_VTABLE;
        sp_not_ported("vtable type profiles in text sample profiles");
    } else {
        spp_type = SPLT_CALLSITE;
        // find_last_of(':')
        let n3 = sr_rfind(rest, ':', SR_NPOS);
        spp_callee_s = rest_off as i64;
        spp_callee_n = (sr_sub(rest, 0, n3)).len;
        let ok, v = sr_as_u64(sr_from(rest, n3 + 1));
        if !ok { return false; }
        spp_num = v;
    }
    return true;
}

// SampleContext(ContextStr, CSNameTable): a new FunctionSamples record with the context
fn sp_new_fs_for_context(name: const u8[:]) -> i32 {
    let fs = spfs_new();
    if name.len == 0 || name[0] != '[' {
        spfs[fs].fid = spid_of_name(name);
        return fs;
    }
    // createCtxVectorFromStr: strip "[" "]", split at " @ "
    var s = sr_sub(name, 1, (name.len as u64) - 2);
    let first = spfr.len as i32;
    while s.len > 0 {
        let k = sr_find_str(s, " @ ");
        let child = sr_sub(s, 0, k);
        s = if k == SR_NPOS { s[s.len..] } else { sr_from(s, k + 3) };
        // decodeContextString
        let c = spr_find(child, ':');
        let fname = sr_sub(child, 0, c);
        var line: u32 = 0;
        var disc: u32 = 0;
        let rest = if c == SR_NPOS { child[child.len..] } else { sr_from(child, c + 1) };
        if rest.len > 0 {
            let d = spr_find(rest, '.');
            let ok, lo = sr_as_i32(sr_sub(rest, 0, d));
            if ok { line = lo as! u32; }
            if d != SR_NPOS {
                let dd = sr_from(rest, d + 1);
                if dd.len > 0 { let ok2, dv = sr_as_u32(dd); if ok2 { disc = dv; } }
            }
        }
        spfr.push(SpFrame { fid: spid_of_name(fname), line: line, disc: disc });
    }
    spfs[fs].ctx = first;
    spfs[fs].nctx = (spfr.len as i32) - first;
    spfs[fs].fid = spfr[spfr.len - 1].fid;
    spfs[fs].state = SPC_RAW;
    return fs;
}

// getDiscriminatorMask
fn sp_disc_mask() -> u32 {
    if !sp_is_fs { return 0xFFFFFFFF; }
    // getN1Bits(MaskedBitFrom)
    if sp_mask_bit_from >= 31 { return 0xFFFFFFFF; }
    return ((1 as u32) << (sp_mask_bit_from + 1)) - 1;
}

// SampleProfileReaderText::hasFormat
fn sp_text_has_format() -> bool {
    spl_begin();
    if spl_eof { return false; }
    let l = spl_cur();
    if l[0] == ' ' { return false; }
    let ok, a, b, c = sp_parse_head(l);
    return ok;
}

var sp_stack: i32[>..];
// SampleProfileReaderText::readImpl
fn sp_text_read() {
    var overflow = false;
    var top_probe: i64 = 0;
    var cs_count: i64 = 0;
    var depth_md: u32 = 0;
    var flat: i32[>..<] = [];
    sp_is_fs = flag_bool("profile-isfs", false);
    if sp_is_fs { sp_mask_bit_from = 7; }   // setDiscriminatorMaskedBitFrom(FSDiscriminatorPass::Base)
    sp_stack.resize(0);
    spl_begin();
    while !spl_eof {
        let l = spl_cur();
        let pos = sr_find_not(l, ' ');
        if pos == SR_NPOS || l[pos as i64] == '#' { spl_next(); continue; }
        if l[0] != ' ' {
            let ok, n1, ns, nh = sp_parse_head(l);
            if !ok { sp_report_error(spl_line, str("Expected 'mangled_name:NUM:NUM', found ", l)); }
            depth_md = 0;
            let nfs = sp_new_fs_for_context(sr_sub(l, 0, n1));
            if spfs_has_context(nfs) { cs_count++; }
            let fs = sp_profiles_create(nfs);
            if spfs_add_total(fs, ns, 1) { overflow = true; }
            if spfs_add_head(fs, nh, 1) { overflow = true; }
            sp_stack.resize(0);
            sp_stack.push(fs);
        } else {
            spp_type = SPLT_BODY;
            spp_tnames.resize(0);
            spp_tcounts.resize(0);
            spp_hash = 0;
            spp_attrs = 0;
            spp_flat = false;
            if !sp_parse_line(l) {
                if spp_type == SPLT_METADATA { sp_report_error(spl_line, str("Cannot parse metadata: ", l)); }
                sp_report_error(spl_line, str("Expected 'NUM[.NUM]: NUM[ mangled_name:NUM]*', found ", l));
            }
            if spp_type != SPLT_METADATA && spp_depth == depth_md {
                sp_report_error(spl_line, str("Found non-metadata after metadata: ", l));
            }
            let disc = spp_disc & sp_disc_mask();
            while (sp_stack.len as u32) > spp_depth { let _ = sp_stack.pop(); }
            let cur = sp_stack[sp_stack.len - 1];
            if spp_type == SPLT_CALLSITE {
                let f = spid_of_name(l[spp_callee_s..spp_callee_s + spp_callee_n]);
                let line, d2 = spfs_map_loc(cur, spp_line, disc);
                let child = spfs_cs_get(cur, line, d2, f);
                spfs_set_function(child, f);
                if spfs_add_total(child, spp_num, 1) { overflow = true; }
                sp_stack.push(child);
                depth_md = 0;
            } else if spp_type == SPLT_BODY {
                for k in spp_tnames.len {
                    let b = spfs_body_at(cur, spp_line, disc);
                    if spb_add_called_target(b, spid_of_str(spp_tnames[k]), spp_tcounts[k], 1) { overflow = true; }
                }
                let b = spfs_body_at(cur, spp_line, disc);
                if spb_add_samples(b, spp_num, 1) { overflow = true; }
            } else if spp_type == SPLT_METADATA {
                if spp_hash != 0 {
                    spfs[cur].hash = spp_hash;
                    if spp_depth == 1 { top_probe++; }
                }
                spfs[cur].attrs = spp_attrs;
                if (spp_attrs & SPA_SHOULD_BE_INLINED) != 0 { sp_is_preinlined = true; }
                depth_md = spp_depth;
                if spp_flat {
                    if spp_depth == 1 { flat.push(cur); }
                    else { sp_warn(spl_line, "!Flat may only be used at top level function."); }
                }
            }
        }
        spl_next();
    }
    if sp_skip_flat_prof { for f in flat { spm_erase(sp_ctx_hash(f)); } }
    sp_is_cs = cs_count > 0;
    sp_is_probe_based = top_probe > 0;
    if overflow { spr_fail("Counter overflow"); }
    sp_compute_summary();
}

// ---------------------------------------------------------------------------------------------
// The profile summary

var sps_total: u64 = 0;
var sps_max: u64 = 0;
var sps_max_fn: u64 = 0;
var sps_num_counts: u64 = 0;
var sps_num_fns: u64 = 0;
var sps_counts: u64[>..];
var sps_cutoff: u32[>..];       // DetailedSummary
var sps_min: u64[>..];
var sps_num: u32[>..];
let SP_CUTOFFS: u32[16] = [10000, 100000, 200000, 300000, 400000, 500000, 600000, 700000, 800000, 900000, 950000,
                           990000, 999000, 999900, 999990, 999999];

fn sps_add_count(c: u64) {
    sps_total += c;
    if c > sps_max { sps_max = c; }
    sps_num_counts++;
    sps_counts.push(c);
}
// SampleProfileSummaryBuilder::addRecord
recursive fn sps_add_record(fs: i32, is_callsite: bool) {
    if !is_callsite {
        sps_num_fns++;
        if spfs[fs].head > sps_max_fn { sps_max_fn = spfs[fs].head; }
    } else if (spfs[fs].attrs & SPA_DUPLICATED_INTO_BASE) != 0 {
        return;
    }
    var b = spfs[fs].body;
    while b >= 0 { sps_add_count(spb[b].samples); b = spb[b].next; }
    var c = spfs[fs].cs;
    while c >= 0 { sps_add_record(spc[c].fs, true); c = spc[c].next; }
}
// computeDetailedSummary
fn sps_compute_detailed() {
    sort(sps_counts) { a, b => a > b };
    sps_cutoff.resize(0); sps_min.resize(0); sps_num.resize(0);
    var it: i64 = 0;
    var seen: u32 = 0;
    var cur: u64 = 0;
    var count: u64 = 0;
    for cutoff in SP_CUTOFFS {
        // DesiredCount = TotalCount * Cutoff / 1000000 in 128 bits
        let desired = sp_mul_div_128(sps_total, cutoff as u64, 1000000);
        while cur < desired && it < sps_counts.len {
            count = sps_counts[it];
            var freq: u32 = 0;
            while it < sps_counts.len && sps_counts[it] == count { freq++; it++; }
            cur += count * (freq as u64);
            seen += freq;
        }
        sps_cutoff.push(cutoff);
        sps_min.push(count);
        sps_num.push(seen);
    }
}
// a * b / d with a 128-bit intermediate (b, d < 2^32)
fn sp_mul_div_128(a: u64, b: u64, d: u64) -> u64 {
    let lo = (a & 0xFFFFFFFF) * b;
    let hi = (a >> 32) * b;
    // (hi << 32 + lo) / d
    let qh = hi / d;
    let rh = hi % d;
    let mid = (rh << 32) + (lo >> 32);
    let qm = mid / d;
    let rm = mid % d;
    let low = (rm << 32) + (lo & 0xFFFFFFFF);
    let ql = low / d;
    return (qh << 32) + (qm << 32) + ql;
}
// SampleProfileReader::computeSummary (computeSummaryForProfiles)
fn sp_compute_summary() {
    sps_total = 0; sps_max = 0; sps_max_fn = 0; sps_num_counts = 0; sps_num_fns = 0;
    sps_counts.resize(0);
    let ctxless = flag_given("profile-summary-contextless");
    let use_ctxless = if ctxless { flag_bool("profile-summary-contextless", false) } else { sp_is_cs };
    var l: i32[>..<] = [];
    spm_list(l);
    if use_ctxless {
        // ProfileConverter::flattenProfile(Profiles, ContextLessProfiles, ProfileIsCS = true)
        if !sp_is_cs { sp_not_ported("-profile-summary-contextless with a non-CS profile (flattenNestedProfile)"); }
        let mp = spmm_new();
        for fs in l {
            let h = spid_hash(spfs[fs].fid);
            var o = spmm_find(mp, h);
            if o < 0 { o = spfs_new(); spfs[o].fid = spfs[fs].fid; spmm_insert(mp, h, o); }
            let _ = spfs_merge(o, fs, 1);
        }
        spmm_list(mp, l);
    }
    for fs in l { sps_add_record(fs, false); }
    sps_compute_detailed();
}

// ProfileSummary::getMD(Ctx) + Module::setProfileSummary(M, PSK_Sample)
fn sp_set_profile_summary(m: i32) {
    var c: i32[>..<] = [];
    c.push(md_get(MK_TUPLE, -1, [md_string("ProfileFormat"), md_string("SampleProfile")], false));
    let keys: const u8[:][6] = ["TotalCount", "MaxCount", "MaxInternalCount", "MaxFunctionCount", "NumCounts", "NumFunctions"];
    for key, k in keys {
        var x: u64 = 0;
        if k == 0 { x = sps_total; } else if k == 1 { x = sps_max; } else if k == 3 { x = sps_max_fn; }
        else if k == 4 { x = sps_num_counts & 0xFFFFFFFF; } else if k == 5 { x = sps_num_fns & 0xFFFFFFFF; }
        let v = c_int(T_I64, x as! i64);
        c.push(md_get(MK_TUPLE, -1, [md_string(key), md_value(v)], false));
    }
    let pv = c_int(T_I64, if sp_partial { 1 } else { 0 });
    c.push(md_get(MK_TUPLE, -1, [md_string("IsPartialProfile"), md_value(pv)], false));
    let dz = c_fp_from_f64(T_DOUBLE, 0.0);
    c.push(md_get(MK_TUPLE, -1, [md_string("PartialProfileRatio"), md_value(dz)], false));
    var es: i32[>..<] = [];
    for k in sps_cutoff.len {
        let a = c_int(T_I32, sps_cutoff[k] as i64);
        let b = c_int(T_I64, sps_min[k] as! i64);
        let n = c_int(T_I32, sps_num[k] as i64);
        es.push(md_get(MK_TUPLE, -1, [md_value(a), md_value(b), md_value(n)], false));
    }
    let det = md_get(MK_TUPLE, -1, es, false);
    c.push(md_get(MK_TUPLE, -1, [md_string("DetailedSummary"), det], false));
    let summary = md_get(MK_TUPLE, -1, c, false);
    let one = c_int(T_I32, 1);
    let flag = md_get(MK_TUPLE, -1, [md_value(one), md_string("ProfileSummary"), summary], false);
    let nk = dbgify_named_md_get_or_insert(m, "llvm.module.flags");
    for j in named_mds[nk].nops {
        let f = md_ops[named_mds[nk].ops + j];
        if f < 0 || mds[f].kind != MK_TUPLE || mds[f].nops < 2 { continue; }
        let k = md_op(f, 1);
        if k >= 0 && mds[k].kind == MK_STRING && sbytes(mds[k].extra) == "ProfileSummary" { md_ops[named_mds[nk].ops + j] = flag; return; }
    }
    dbgify_named_md_add(nk, flag);
}

// ---------------------------------------------------------------------------------------------
// SampleProfileReader::create + read

fn sp_reset() {
    spm_clear();
    sp_use_md5 = false; sp_is_probe_based = false; sp_is_cs = false; sp_is_preinlined = false; sp_is_fs = false;
    sp_has_uniq_suffix = true; sp_partial = false; sp_has_psl = false;
    sp_name_table.resize(0);
    hm_clear(sp_f2p_map);
}

