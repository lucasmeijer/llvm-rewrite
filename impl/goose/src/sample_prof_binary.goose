// The binary sample profile readers: port of llvm/lib/ProfileData/SampleProfReader.cpp (SampleProfileReaderBinary:
// readNumber, readString, readUnencodedNumber, readStringFromTable, readContextFromTable,
// readSampleContextFromTable, readProfile, readFuncProfile, readImpl, readNameTable, readMagicIdent, readHeader,
// readSummary; SampleProfileReaderExtBinaryBase: readOneSection, useFuncOffsetList, collectFuncsFromModule,
// readFuncOffsetTable, readFuncProfiles, readProfileSymbolList, decompressSection, readImpl, readNameTableSec,
// readCSNameTableSec, readFuncMetadata, readSecHdrTable, readHeader; SampleProfileReaderGCC with GCOVBuffer from
// llvm/include/llvm/ProfileData/GCOV.h) and ProfileSymbolList::read (llvm/lib/ProfileData/SampleProf.cpp).
// Not ported (fail loudly): vtable type profiles (SecFlagHasVTableTypeProf), the remapper.
import std;
import ir;
import md5;
import flags;
import scev;
import mergefunc;
import instrprof;
import sample_prof;
import sample_prof_reader;
import instinfo;

let SPS_PROF_SUMMARY: u64 = 1;
let SPS_NAME_TABLE: u64 = 2;
let SPS_PROFILE_SYMBOL_LIST: u64 = 3;
let SPS_FUNC_OFFSET_TABLE: u64 = 4;
let SPS_FUNC_METADATA: u64 = 5;
let SPS_CS_NAME_TABLE: u64 = 6;
let SPS_LBR_PROFILE: u64 = 32;

var spz_buf: u8[>..];         // a decompressed section
var spb_z: bool = false;      // reading spz_buf (else sp_buf)
var spb_pos: i64 = 0;
var spb_end: i64 = 0;
var spb_ctx_hash: u64[>..];   // MD5SampleContextTable (0: not computed yet)
var spb_cs_at: i32[>..];      // CSNameTable: frame runs in spfr
var spb_cs_n: i32[>..];
var spb_sec_type: u64[>..];   // SecHdrTable
var spb_sec_flags: u64[>..];
var spb_sec_off: u64[>..];
var spb_sec_size: u64[>..];
var spb_fol_fs: i32[>..];     // FuncOffsetList: a context (an spfs record holding it) and the offset
var spb_fol_off: u64[>..];
var spb_fot = hm_new();       // FuncOffsetTable: hash -> offset + 1
var spb_has_attr: bool = false;
var spb_md5: bool = false;    // ProfileIsMD5
var spb_cs_count: i64 = 0;
var spb_psl = hm_new();       // ProfileSymbolList: string id -> 1
var spb_module: i32 = -1;     // setModule

fn spb_len() -> i64 { if spb_z { spz_buf.len } else { sp_buf.len } }
fn spb_at(p: i64) -> u8 { if spb_z { spz_buf[p] } else { sp_buf[p] } }
fn spb_report(msg: const u8[:]) { sp_diag_error(0, msg); spr_fail(msg); }

// readNumber<T> (max: T's maximum)
fn spb_read_number(max: u64) -> u64 {
    var v: u64 = 0;
    var shift: u64 = 0;
    var p = spb_pos;
    let n = spb_len();
    loop {
        if p >= n { p++; break; }
        let c = spb_at(p) as u64;
        let sl = c & 0x7f;
        if shift >= 63 && ((shift == 63 && ((sl << 63) >> 63) != sl) || (shift > 63 && sl != 0)) { v = 0; break; }
        if shift < 64 { v += sl << shift; }
        shift += 7;
        p++;
        if (c & 0x80) == 0 { break; }
    }
    if v > max { spb_report(SP_ERR_MALFORMED); }
    if p > spb_end { spb_report(SP_ERR_TRUNCATED); }
    spb_pos = p;
    return v;
}
fn spb_u64() -> u64 { spb_read_number(0xFFFFFFFFFFFFFFFF) }
fn spb_u32() -> u32 { spb_read_number(0xFFFFFFFF) as u32 }
// readString: the string's (start, length)
fn spb_read_string() -> i64, i64 {
    var p = spb_pos;
    let n = spb_len();
    while p < n && spb_at(p) != 0 { p++; }
    if p + 1 > spb_end { spb_report(SP_ERR_TRUNCATED); }
    let s = spb_pos;
    spb_pos = p + 1;
    return s, p - s;
}
fn spb_str(s: i64, l: i64) -> const u8[:] { if spb_z { spz_buf[s..s + l] } else { sp_buf[s..s + l] } }
// readUnencodedNumber<uint64_t>
fn spb_read_u64_le() -> u64 {
    if spb_pos + 8 > spb_end { spb_report(SP_ERR_TRUNCATED); }
    var v: u64 = 0;
    for k in 8 { v = v | ((spb_at(spb_pos + k) as u64) << ((k * 8) as u64)); }
    spb_pos += 8;
    return v;
}
fn spb_offset_legal(l: u64) -> bool { (l & 0xFFFF) == l }

// readStringFromTable: (FunctionId, index)
fn spb_read_string_from_table() -> i32, i64 {
    let idx = spb_u64();
    if idx >= (sp_name_table.len as u64) { spr_fail("Truncated function name table"); }
    return sp_name_table[idx as i64], idx as i64;
}
// readSampleContextFromTable: a new FunctionSamples record carrying the context, and its hash
fn spb_read_sample_context() -> i32, u64 {
    let fs = spfs_new();
    var idx: i64 = 0;
    if sp_is_cs {
        let k = spb_u64();
        if k >= (spb_cs_at.len as u64) { spr_fail("Truncated function name table"); }
        idx = k as i64;
        spfs[fs].ctx = spb_cs_at[idx];
        spfs[fs].nctx = spb_cs_n[idx];
        spfs[fs].fid = spfr[(spb_cs_at[idx] + spb_cs_n[idx] - 1) as i64].fid;
        spfs[fs].state = SPC_RAW;
    } else {
        let f, i = spb_read_string_from_table();
        idx = i;
        spfs[fs].fid = f;
    }
    var h = spb_ctx_hash[idx];
    if h == 0 { h = sp_ctx_hash(fs); spb_ctx_hash[idx] = h; }
    return fs, h;
}

// readProfile
recursive fn spb_read_profile(fs: i32) {
    let _ = spfs_add_total(fs, spb_u64(), 1);
    let nrec = spb_u32();
    for r in nrec as i64 {
        let line = spb_u64();
        if !spb_offset_legal(line) { spr_fail("Illegal line offset in sample profile data"); }
        let disc = spb_u64();
        let n = spb_u64();
        let ncalls = spb_u32();
        let d = ((disc & 0xFFFFFFFF) as u32) & sp_disc_mask();
        for j in ncalls as i64 {
            let f, i = spb_read_string_from_table();
            let c = spb_u64();
            let b = spfs_body_at(fs, line as u32, d);
            let _ = spb_add_called_target(b, f, c, 1);
        }
        let b = spfs_body_at(fs, line as u32, d);
        let _ = spb_add_samples(b, n, 1);
    }
    let ncs = spb_u32();
    for j in ncs as i64 {
        let line = spb_u64();
        let disc = spb_u64();
        let f, i = spb_read_string_from_table();
        let d = ((disc & 0xFFFFFFFF) as u32) & sp_disc_mask();
        let ml, md = spfs_map_loc(fs, (line & 0xFFFFFFFF) as u32, d);
        let callee = spfs_cs_get(fs, ml, md, f);
        spfs_set_function(callee, f);
        spb_read_profile(callee);
    }
    if spb_vtable { sp_not_ported("vtable type profiles in binary sample profiles"); }
}
var spb_vtable: bool = false;

// readFuncProfile(Start)
fn spb_read_func_profile(start: i64) {
    spb_pos = start;
    let nh = spb_u64();
    let nfs, h = spb_read_sample_context();
    var fs = spm_find(h);
    if fs < 0 { spm_insert(h, nfs); fs = nfs; }
    // setContext(FContext)
    spfs[fs].fid = spfs[nfs].fid;
    spfs[fs].ctx = spfs[nfs].ctx;
    spfs[fs].nctx = spfs[nfs].nctx;
    spfs[fs].state = spfs[nfs].state;
    spfs[fs].attrs = spfs[nfs].attrs;
    let _ = spfs_add_head(fs, nh, 1);
    if spfs_has_context(nfs) { spb_cs_count++; }
    spb_read_profile(fs);
}

// readNameTable (raw binary / plain ext-binary name tables)
fn spb_read_name_table() {
    let size = spb_u64();
    sp_name_table.resize(0);
    if !sp_is_cs { spb_ctx_hash.resize(0); }
    for k in size as i64 {
        let s, l = spb_read_string();
        let name = spb_str(s, l);
        if spb_md5 {
            sp_not_ported("an MD5 string name table");
        }
        sp_name_table.push(spid_of_name(name));
        if !sp_is_cs { spb_ctx_hash.push(0); }
    }
}
// readNameTableSec
fn spb_read_name_table_sec(is_md5: bool, fixed: bool) {
    if fixed {
        if !is_md5 { write_stderr("If FixedLengthMD5 is true, UseMD5 has to be true"); }
        let size = spb_u64();
        if (spb_pos as u64) + size * 8 > (spb_end as u64) { spr_fail(SP_ERR_TRUNCATED); }
        sp_name_table.resize(0);
        if !sp_is_cs { spb_ctx_hash.resize(0); }
        for k in size as i64 {
            var v: u64 = 0;
            for j in 8 { v = v | ((spb_at(spb_pos + k * 8 + j) as u64) << ((j * 8) as u64)); }
            sp_name_table.push(spid_of_hash(v));
            if !sp_is_cs { spb_ctx_hash.push(v); }
        }
        spb_pos += (size * 8) as i64;
        return;
    }
    if is_md5 {
        let size = spb_u64();
        sp_name_table.resize(0);
        if !sp_is_cs { spb_ctx_hash.resize(0); }
        for k in size as i64 {
            let v = spb_u64();
            if !sp_is_cs { spb_ctx_hash.push(v); }
            sp_name_table.push(spid_of_hash(v));
        }
        return;
    }
    spb_read_name_table();
}
// readCSNameTableSec
fn spb_read_cs_name_table_sec() {
    let size = spb_u64();
    spb_cs_at.resize(0);
    spb_cs_n.resize(0);
    if sp_is_cs { spb_ctx_hash.resize(0); for k in size as i64 { spb_ctx_hash.push(0); } }
    for k in size as i64 {
        let n = spb_u32();
        let at = spfr.len as i32;
        for j in n as i64 {
            let f, i = spb_read_string_from_table();
            let line = spb_u64();
            if !spb_offset_legal(line) { spr_fail("Illegal line offset in sample profile data"); }
            let disc = spb_u64();
            spfr.push(SpFrame { fid: f, line: line as u32, disc: (disc & 0xFFFFFFFF) as u32 });
        }
        spb_cs_at.push(at);
        spb_cs_n.push(n as i32);
    }
}

// readFuncMetadata(ProfileHasAttribute, FProfile)
recursive fn spb_read_func_metadata_one(fs: i32) {
    if spb_pos >= spb_end { return; }
    if sp_is_probe_based {
        let h = spb_u64();
        if fs >= 0 { spfs[fs].hash = h; }
    }
    if spb_has_attr {
        let a = spb_u32();
        if fs >= 0 { spfs[fs].attrs = a; }
    }
    if !sp_is_cs {
        let ncs = spb_u32();
        for j in ncs as i64 {
            let line = spb_u64();
            let disc = spb_u64();
            let cfs, h = spb_read_sample_context();
            var callee: i32 = -1;
            if fs >= 0 { callee = spfs_cs_get(fs, (line & 0xFFFFFFFF) as u32, (disc & 0xFFFFFFFF) as u32, spfs[cfs].fid); }
            spb_read_func_metadata_one(callee);
        }
    }
}
// readFuncMetadata(ProfileHasAttribute)
fn spb_read_func_metadata() {
    while spb_pos < spb_end {
        let cfs, h = spb_read_sample_context();
        let fs = spm_find(h);
        spb_read_func_metadata_one(fs);
    }
}

// useFuncOffsetList
fn spb_use_func_offset_list() -> bool { sp_is_cs }
// readFuncOffsetTable
fn spb_read_func_offset_table() {
    hm_clear(spb_fot);
    spb_fol_fs.resize(0);
    spb_fol_off.resize(0);
    let size = spb_u64();
    let use_list = spb_use_func_offset_list();
    for k in size as i64 {
        let cfs, h = spb_read_sample_context();
        let off = spb_u64();
        if use_list { spb_fol_fs.push(cfs); spb_fol_off.push(off); }
        else if !hm_has(spb_fot, h) { hm_put(spb_fot, h, (off + 1) as! i64); }
    }
}

// the iteration order of a DenseSet<StringRef> filled with these distinct names in order (LLVM 23 DenseMap:
// hash = xxh3_64bits ^ the execution seed, truncated to 32 bits; linear probing; 64 buckets at first, doubling once
// 4 * (entries + 1) reaches 3 * buckets, rehashing in bucket order)
fn spb_dense_set_str_order(names: const i32[:], out: i32[>..<]&) {
    var nb: u64 = 0;
    var bk: i64[>..<] = [];
    var count: u64 = 0;
    for k in names.len {
        if (count + 1) * 4 >= nb * 3 {
            let nnb = if nb == 0 { 64 } else { nb * 2 };
            var old: i64[>..<] = [];
            for x in bk { old.push(x); }
            bk.resize(0);
            for j in nnb as i64 { bk.push(-1); }
            for x in old { if x >= 0 { spb_dset_insert(bk, nnb, names, x); } }
            nb = nnb;
        }
        spb_dset_insert(bk, nb, names, k);
        count++;
    }
    out.resize(0);
    for x in bk { if x >= 0 { out.push(names[x]); } }
}
fn spb_dset_insert(bk: i64[>..<]&, nb: u64, names: const i32[:], k: i64) {
    let h = (xxh3_64bits(sbytes(names[k])) ^ 0xff51afd7ed558ccd) & 0xFFFFFFFF;
    var b = (h & (nb - 1)) as i64;
    while bk[b] >= 0 { b = (((b as u64) + 1) & (nb - 1)) as i64; }
    bk[b] = k;
}

// readFuncProfiles(FuncsToUse, Profiles) for the module's functions
fn spb_read_func_profiles_for_module(start: i64) {
    // collectFuncsFromModule: the canonical names of the module's functions (a DenseSet)
    var names: i32[>..<] = [];
    var seen = hm_new();
    var f = modules[spb_module].first_func;
    while f >= 0 {
        let n = intern(sp_fn_canonical_name(f));
        if !hm_has(seen, (n as i64) as u64) { hm_put(seen, (n as i64) as u64, 1); names.push(n); }
        f = globs[glob_of(f)].next;
    }
    var order: i32[>..<] = [];
    spb_dense_set_str_order(names[..], order);
    if sp_is_cs {
        var md5s = hm_new();
        var namesset = hm_new();
        for n in order {
            if spb_md5 { hm_put(md5s, md5_hash_u64(sbytes(n)), 1); } else { hm_put(namesset, (n as i64) as u64, 1); }
        }
        var common: i32 = -1;
        for k in spb_fol_fs.len {
            let c = spb_fol_fs[k];
            let fid = spfs[c].fid;
            var hit = false;
            if spb_md5 { hit = hm_has(md5s, spid_hash(fid)); }
            else { hit = spid_is_str(fid) && hm_has(namesset, (spid[fid].name as i64) as u64); }
            if hit { if common < 0 || !spb_ctx_is_prefix_of(common, c) { common = c; } }
            if common == c || (common >= 0 && spb_ctx_is_prefix_of(common, c)) {
                spb_read_func_profile(start + (spb_fol_off[k] as i64));
            }
        }
    } else {
        for n in order {
            let j = hm_get(spb_fot, md5_hash_u64(sbytes(n)), -1);
            if j >= 0 { spb_read_func_profile(start + ((j - 1) as! i64)); }
        }
    }
}
// SampleContext::isPrefixOf(That): the leaf function and the leading frames (with locations) of This
fn spb_ctx_is_prefix_of(a: i32, b: i32) -> bool {
    let na = spfs[a].nctx as i64;
    let nb = spfs[b].nctx as i64;
    if nb < na || na == 0 { return false; }
    let fa = spfr[(spfs[a].ctx as i64) + na - 1];
    let fb = spfr[(spfs[b].ctx as i64) + na - 1];
    if fa.fid != fb.fid { return false; }
    for k in na - 1 {
        let x = spfr[(spfs[a].ctx as i64) + k];
        let y = spfr[(spfs[b].ctx as i64) + k];
        if x.fid != y.fid || x.line != y.line || x.disc != y.disc { return false; }
    }
    return true;
}
// FunctionSamples::getCanonicalFnName(F) (also in sample_profile.goose; repeated here to keep the reader below it)
fn sp_fn_canonical_name(f: i32) -> const u8[:] {
    let name = if vals[f].name >= 0 { sbytes(vals[f].name) } else { "" };
    let a = aset_find_str(alist_fn(globs[glob_of(f)].attrs), "sample-profile-suffix-elision-policy");
    let pol = sp_policy_of(if a < 0 || attrs[a].sval < 0 { "" } else { sbytes(attrs[a].sval) });
    return name[..sp_canonical_len(name, pol, false)];
}

// readSummary
fn spb_read_summary() {
    sps_total = spb_u64();
    sps_max = spb_u64();
    sps_max_fn = spb_u64();
    sps_num_counts = spb_u64();
    sps_num_fns = spb_u64();
    let n = spb_u64();
    sps_cutoff.resize(0); sps_min.resize(0); sps_num.resize(0);
    for k in n as i64 {
        let c = spb_u64();
        let m = spb_u64();
        let nb = spb_u64();
        sps_cutoff.push((c & 0xFFFFFFFF) as u32);
        sps_min.push(m);
        sps_num.push((nb & 0xFFFFFFFF) as u32);
    }
}
// readMagicIdent
fn spb_read_magic(fmt: u64) {
    let magic = spb_u64();
    if magic != spb_magic(fmt) { spr_fail("Invalid sample profile data (bad magic)"); }
    let v = spb_u64();
    if v < 103 || v > 104 { spr_fail("Unsupported sample profile format version"); }
}
fn spb_magic(fmt: u64) -> u64 {
    return (('S' as u64) << 56) | (('P' as u64) << 48) | (('R' as u64) << 40) | (('O' as u64) << 32) |
           (('F' as u64) << 24) | (('4' as u64) << 16) | (('2' as u64) << 8) | fmt;
}
// hasFormat of the raw / ext binary readers
fn spb_has_format(fmt: u64) -> bool {
    spb_z = false;
    spb_pos = 0;
    spb_end = sp_buf.len;
    var v: u64 = 0;
    var shift: u64 = 0;
    var p: i64 = 0;
    loop {
        if p >= sp_buf.len { break; }
        let c = sp_buf[p] as u64;
        if shift < 64 { v += (c & 0x7f) << shift; }
        shift += 7;
        p++;
        if (c & 0x80) == 0 { break; }
    }
    return v == spb_magic(fmt);
}

// SampleProfileReaderRawBinary: readHeader + readImpl
fn spb_raw_read_header() {
    spb_z = false; spb_pos = 0; spb_end = sp_buf.len;
    spb_read_magic(0xff);
    spb_read_summary();
    spb_read_name_table();
}
fn spb_raw_read() {
    sp_is_fs = flag_bool("profile-isfs", false);
    if sp_is_fs { sp_mask_bit_from = 7; }
    while spb_pos < spb_end { spb_read_func_profile(spb_pos); }
}

// SampleProfileReaderExtBinary: readHeader (magic + section header table)
fn spb_ext_read_header() {
    spb_z = false; spb_pos = 0; spb_end = sp_buf.len;
    spb_md5 = false;
    spb_read_magic(4);
    spb_sec_type.resize(0); spb_sec_flags.resize(0); spb_sec_off.resize(0); spb_sec_size.resize(0);
    let n = spb_read_u64_le();
    for k in n as i64 {
        spb_sec_type.push(spb_read_u64_le());
        spb_sec_flags.push(spb_read_u64_le());
        spb_sec_off.push(spb_read_u64_le());
        spb_sec_size.push(spb_read_u64_le());
    }
}
fn spb_flag(k: i64, f: u64, common: bool) -> bool { if common { (spb_sec_flags[k] & f) != 0 } else { (spb_sec_flags[k] & (f << 32)) != 0 } }

extern fn goose_zlib_uncompress(src: const u8[:], dst: u8[:]) -> i64;

// readImpl
fn spb_ext_read() {
    sp_is_fs = false;
    spb_cs_count = 0;
    for k in spb_sec_type.len {
        if spb_sec_size[k] == 0 { continue; }
        if sp_skip_flat_prof && spb_flag(k, 2, true) { continue; }
        spb_z = false;
        var start = spb_sec_off[k] as i64;
        var size = spb_sec_size[k] as i64;
        let compressed = spb_flag(k, 1, true);
        if compressed {
            // decompressSection
            spb_pos = start;
            spb_end = start + size;
            let dsize = spb_u64();
            let csize = spb_u64();
            spz_buf.resize(0);
            for j in dsize as i64 { spz_buf.push(0); }
            let src_end = spb_pos + (csize as i64);
            if src_end > sp_buf.len { spr_fail("Uncompress failure"); }
            let r = goose_zlib_uncompress(sp_buf[spb_pos..src_end], spz_buf[..]);
            if r == -1 { spr_fail("Zlib is unavailable"); }
            if r < 0 { spr_fail("Uncompress failure"); }
            spb_z = true;
            start = 0;
            size = dsize as i64;
        }
        spb_pos = start;
        spb_end = start + size;
        spb_read_one_section(k);
        if spb_pos != start + size { spr_fail(SP_ERR_MALFORMED); }
    }
    spb_z = false;
}
// readOneSection
fn spb_read_one_section(k: i64) {
    let t = spb_sec_type[k];
    if t == SPS_PROF_SUMMARY {
        spb_read_summary();
        if spb_flag(k, 1, false) { sp_partial = true; }
        if spb_flag(k, 2, false) { sp_is_cs = true; }
        if spb_flag(k, 16, false) { sp_is_preinlined = true; }
        if spb_flag(k, 4, false) { sp_is_fs = true; sp_mask_bit_from = 7; }
        if spb_flag(k, 32, false) { spb_vtable = true; }
    } else if t == SPS_NAME_TABLE {
        let fixed = spb_flag(k, 2, false);
        let md5 = spb_flag(k, 1, false);
        spb_md5 = spb_md5 || md5;
        sp_has_uniq_suffix = spb_flag(k, 4, false);
        spb_read_name_table_sec(md5, fixed);
    } else if t == SPS_CS_NAME_TABLE {
        spb_read_cs_name_table_sec();
    } else if t == SPS_LBR_PROFILE {
        let start = spb_pos;
        if spb_module < 0 {
            while spb_pos < spb_end { spb_read_func_profile(spb_pos); }
        } else {
            let end = spb_end;
            spb_read_func_profiles_for_module(start);
            spb_pos = end;
            spb_end = end;
        }
    } else if t == SPS_FUNC_OFFSET_TABLE {
        if spb_module < 0 { spb_pos = spb_end; } else { spb_read_func_offset_table(); }
    } else if t == SPS_FUNC_METADATA {
        sp_is_probe_based = spb_flag(k, 1, false);
        spb_has_attr = spb_flag(k, 2, false);
        spb_read_func_metadata();
    } else if t == SPS_PROFILE_SYMBOL_LIST {
        spb_read_profile_symbol_list();
    } else {
        // readCustomSection: nothing for the ext-binary reader
        spb_pos = spb_end;
    }
}
// ProfileSymbolList::read
fn spb_read_profile_symbol_list() {
    sp_has_psl = true;
    let cutoff = flag_u64("profile-symbol-list-cutoff", 0xFFFFFFFFFFFFFFFF);
    let list = spb_end - spb_pos;
    var size: i64 = 0;
    var num: u64 = 0;
    while size < list && num < cutoff {
        var p = spb_pos + size;
        let s = p;
        while p < spb_len() && spb_at(p) != 0 { p++; }
        let n = intern(spb_str(s, p - s));
        hm_put(spb_psl, (n as i64) as u64, 1);
        size += (p - s) + 1;
        num++;
    }
    if size != list && num != cutoff { spr_fail(SP_ERR_MALFORMED); }
    spb_pos = spb_end;
}
fn sp_psl_contains(name: const u8[:]) -> bool { hm_has(spb_psl, (intern(name) as i64) as u64) }

// ---------------------------------------------------------------------------------------------
// SampleProfileReaderGCC (GCOVBuffer, little-endian "adcg" files)

fn spg_has_format() -> bool {
    // StringRef(Buffer.getBufferStart()) == "adcg*704" (a C string)
    let magic: const u8[:] = "adcg*704";
    if sp_buf.len < 9 { return false; }
    for k in 8 { if sp_buf[k] != magic[k] { return false; } }
    return sp_buf[8] == 0;
}
var spg_pos: i64 = 0;
var spg_names: i32[>..];
fn spg_read_int() -> bool, u32 {
    if spg_pos + 4 > sp_buf.len { write_stderr(str("unexpected end of memory buffer: ", spg_pos - 4, "\n")); return false, 0; }
    var v: u32 = 0;
    for k in 4 { v = v | ((sp_buf[spg_pos + k] as u32) << ((k * 8) as u32)); }
    spg_pos += 4;
    return true, v;
}
fn spg_int() -> u32 { let ok, v = spg_read_int(); if !ok { spr_fail(SP_ERR_TRUNCATED); } return v; }
fn spg_int64() -> u64 { let lo = spg_int(); let hi = spg_int(); return ((hi as u64) << 32) | (lo as u64); }
fn spg_read_header() {
    // readGCDAFormat ("adcg": little endian) and readGCOVVersion: "*704" reversed is "407*": V407
    spg_pos = 4;
    if sp_buf.len < 8 { spr_fail("Unrecognized sample profile encoding format"); }
    spg_pos = 8;
    let _ = spg_int();   // skipNextWord
}
fn spg_read_section_tag(expected: u32) {
    let t = spg_int();
    if t != expected { spr_fail(SP_ERR_MALFORMED); }
    let _ = spg_int();
}
fn spg_read_string() -> i32 {
    let len = spg_int();
    if len == 0 { spr_fail(SP_ERR_TRUNCATED); }
    let n = (len as i64) * 4;
    if spg_pos + n > sp_buf.len { spr_fail(SP_ERR_TRUNCATED); }
    var e = spg_pos;
    while e < spg_pos + n && sp_buf[e] != 0 { e++; }
    let s = intern(sp_buf[spg_pos..e]);
    spg_pos += n;
    return s;
}
var spg_stack: i32[>..];
// readOneFunctionProfile(InlineStack = spg_stack[base..], Update, Offset)
recursive fn spg_read_one_function_profile(base: i64, update0: bool, offset: u32) {
    var update = update0;
    let depth = spg_stack.len - base;
    var head: u64 = 0;
    if depth == 0 { head = spg_int64(); }
    let ni = spg_int();
    if (ni as i64) >= spg_names.len { sp_not_ported("an out-of-range name index in a GCC profile"); }
    let name = spg_names[ni as i64];
    let npos = spg_int();
    let ncs = spg_int();
    var fs: i32 = -1;
    let fid = spid_of_str(name);
    if depth == 0 {
        let h = spid_hash(fid);
        fs = spm_find(h);
        if fs < 0 { fs = spfs_new(); spm_insert(h, fs); }
        let _ = spfs_add_head(fs, head, 1);
        if spfs[fs].total > 0 { update = false; }
    } else {
        let caller = spg_stack[spg_stack.len - 1];
        fs = spfs_cs_get(caller, offset >> 16, offset & 0xffff, fid);
    }
    spfs_set_function(fs, fid);
    for p in npos as i64 {
        let off = spg_int();
        let nt = spg_int();
        let count = spg_int64();
        let line = off >> 16;
        let disc = off & 0xffff;
        if update {
            let _ = spfs_add_total(fs, count, 1);
            for j in base..spg_stack.len { let _ = spfs_add_total(spg_stack[j], count, 1); }
            let b = spfs_body_at(fs, line, disc);
            let _ = spb_add_samples(b, count, 1);
        }
        for j in nt as i64 {
            let hv = spg_int();
            if hv != 7 { spr_fail(SP_ERR_MALFORMED); }
            let ti = spg_int64();
            if ti >= (spg_names.len as u64) { sp_not_ported("an out-of-range name index in a GCC profile"); }
            let tc = spg_int64();
            if update {
                let b = spfs_body_at(fs, line, disc);
                let _ = spb_add_called_target(b, spid_of_str(spg_names[ti as i64]), tc, 1);
            }
        }
    }
    for j in ncs as i64 {
        let off = spg_int();
        // NewStack = [FProfile] + InlineStack: kept as a stack whose top is the innermost
        let nb = spg_stack.len;
        for x in base..nb { spg_stack.push(spg_stack[x]); }
        spg_stack.push(fs);
        spg_read_one_function_profile(nb, update, off);
        spg_stack.resize(nb);
    }
}
fn spg_read() {
    spg_names.resize(0);
    spg_read_section_tag(0xaa000000);
    let n = spg_int();
    for k in n as i64 { spg_names.push(spg_read_string()); }
    spg_read_section_tag(0xac000000);
    let nf = spg_int();
    spg_stack.resize(0);
    for k in nf as i64 { spg_read_one_function_profile(0, true, 0); }
    sp_compute_summary();
}

// ---------------------------------------------------------------------------------------------
// SampleProfileReader::create (format detection, readHeader) and read()

fn sp_create(file: const u8[:], remap: const u8[:], module: i32) {
    sp_reset();
    spb_module = module;
    spb_vtable = false;
    spb_md5 = false;
    hm_clear(spb_psl);
    sp_file.resize(0);
    sp_file.append(file);
    sp_in_header = true;
    sp_buf.resize(0);
    if !read_file(file, sp_buf) { spr_fail("No such file or directory"); }
    if spb_has_format(0xff) { sp_format = SPF_RAW_BINARY; }
    else if spb_has_format(4) { sp_format = SPF_EXT_BINARY; }
    else if spg_has_format() { sp_format = SPF_GCC; }
    else if sp_text_has_format() { sp_format = SPF_TEXT; }
    else { spr_fail("Unrecognized sample profile encoding format"); }
    if remap.len > 0 { sp_not_ported("-sample-profile-remapping-file (the Itanium remapper)"); }
    if sp_format == SPF_RAW_BINARY { spb_raw_read_header(); }
    else if sp_format == SPF_EXT_BINARY { spb_ext_read_header(); }
    else if sp_format == SPF_GCC { spg_read_header(); }
    sp_in_header = false;
}
fn sp_read_profile() {
    if sp_format == SPF_TEXT { sp_text_read(); }
    else if sp_format == SPF_RAW_BINARY { spb_raw_read(); }
    else if sp_format == SPF_EXT_BINARY { spb_ext_read(); }
    else if sp_format == SPF_GCC { spg_read(); }
    sp_use_md5 = spb_md5;
}
