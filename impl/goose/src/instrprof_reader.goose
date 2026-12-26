// instrprof_reader: the indexed instrumentation profile reader that opt's -pgo-test-profile-file / -profile-file
// use. Ported from llvm/lib/ProfileData/InstrProfReader.cpp (IndexedInstrProfReader::create, hasFormat,
// readHeader, readSummary, getInstrProfRecord, getMaximumFunctionCount, InstrProfLookupTrait::ReadData /
// readValueProfilingData, InstrProfReaderIndex::getRecords), llvm/lib/ProfileData/InstrProf.cpp
// (Header::readFromBuffer / size, getInstrProfErrString, ValueProfData::getValueProfData / checkIntegrity /
// deserializeTo, InstrProfRecord::addValueData without a symtab), llvm/include/llvm/Support/OnDiskHashTable.h
// (OnDiskChainedHashTable::find_hashed) and llvm/include/llvm/ProfileData/InstrProfData.inc (ValueProfRecord).
//
// opt reads only the indexed format (text and raw profiles are rejected with "bad magic"); the test corpus has
// the indexed files that LLVM's llvm-profdata made at import time. Not ported (fail loudly): the Itanium
// remapper (-pgo-test-profile-remapping-file / -profile-remapping-file). The MemProf section is not parsed
// (pgo-instr-use does not read it).
import std;
import ir;
import md5;

let PR_OK = 0;
let PR_UNKNOWN_FUNCTION = 1;
let PR_HASH_MISMATCH = 2;
let PR_MALFORMED = 3;
let PR_BAD_MAGIC = 4;
let PR_TRUNCATED = 5;
let PR_UNSUPPORTED_VERSION = 6;
let PR_UNSUPPORTED_HASH_TYPE = 7;
let PR_BAD_HEADER = 8;

// getInstrProfErrString
fn pr_error_string(e: i64) -> const u8[:] {
    if e == PR_UNKNOWN_FUNCTION { return "no profile data available for function"; }
    if e == PR_HASH_MISMATCH { return "function control flow change detected (hash mismatch)"; }
    if e == PR_MALFORMED { return "malformed instrumentation profile data"; }
    if e == PR_BAD_MAGIC { return "invalid instrumentation profile data (bad magic)"; }
    if e == PR_TRUNCATED { return "truncated profile data"; }
    if e == PR_UNSUPPORTED_VERSION { return "unsupported instrumentation profile format version"; }
    if e == PR_UNSUPPORTED_HASH_TYPE { return "unsupported instrumentation profile hash type"; }
    if e == PR_BAD_HEADER { return "invalid instrumentation profile data (file header is corrupt)"; }
    return "success";
}

let PR_MASK_LOOP_ENTRIES: u64 = 0x0080000000000000;   // 1 << 55
let PR_MASK_IR_PROF: u64 = 0x0100000000000000;        // 1 << 56
let PR_MASK_CSIR_PROF: u64 = 0x0200000000000000;      // 1 << 57
let PR_MASK_INSTR_ENTRY: u64 = 0x0400000000000000;    // 1 << 58
let PR_MASK_BYTE_COVERAGE: u64 = 0x1000000000000000;  // 1 << 60
let PR_MASK_ENTRY_ONLY: u64 = 0x2000000000000000;     // 1 << 61
let PR_MASK_MEMPROF: u64 = 0x4000000000000000;        // 1 << 62
let PR_MASK_TEMPORAL: u64 = 0x8000000000000000;       // 1 << 63

var pr_data: u8[>..];
var pr_version: u64 = 0;
var pr_hash_type: u64 = 0;
var pr_nbuckets: u64 = 0;
var pr_nentries: u64 = 0;
var pr_buckets: u64 = 0;
var pr_payload: u64 = 0;
// the summaries ([0] = PSK_Instr, [1] = PSK_CSInstr): TotalCount, MaxCount, MaxInternalCount, MaxFunctionCount,
// NumCounts, NumFunctions; the detailed entries (Cutoff, MinCount, NumCounts) tagged with the summary
var pr_sum: u64[>..<];          // 12 values: 6 per summary
var pr_sd_which: i32[>..<];
var pr_sd_cutoff: u64[>..<];
var pr_sd_min: u64[>..<];
var pr_sd_num: u64[>..<];

// the current record (NamedInstrProfRecord)
var pr_r_hash: u64 = 0;
var pr_r_counts: u64[>..<];
var pr_r_uni: u8[>..<];
var pr_r_site_kind: i32[>..<];   // one entry per value site, in order within each kind
var pr_r_site_first: i32[>..<];
var pr_r_site_n: i32[>..<];
var pr_r_vd_val: u64[>..<];
var pr_r_vd_cnt: u64[>..<];
var pr_r_nbitmap: u64 = 0;

fn pr_len() -> u64 { pr_data.len as u64 }
fn pr_rd64(off: u64) -> u64 {
    var v: u64 = 0;
    for i in 8 { v = v | ((pr_data[(off as i64) + i] as u64) << ((i as u64) * 8)); }
    return v;
}
fn pr_rd32(off: u64) -> u64 {
    var v: u64 = 0;
    for i in 4 { v = v | ((pr_data[(off as i64) + i] as u64) << ((i as u64) * 8)); }
    return v;
}
fn pr_rd16(off: u64) -> u64 { (pr_data[off as i64] as u64) | ((pr_data[(off as i64) + 1] as u64) << 8) }
fn pr_get_version() -> u64 { pr_version & 0xFFFFFFFF }   // GET_VERSION

// Header::size
fn pr_header_size(v: u64) -> u64 {
    if v >= 12 { return 72; }
    if v >= 10 { return 64; }
    if v == 9 { return 56; }
    if v == 8 { return 48; }
    return 40;
}

// readSummary(Version, Cur, UseCS): the new position, or 0xFFFF... when the data is out of bounds
fn pr_read_summary(cur: u64, which: i64) -> u64 {
    let base = (which * 6) as i64;
    if pr_get_version() < 4 {
        // InstrProfSummaryBuilder(DefaultCutoffs).getSummary() of no records
        let cutoffs: u64[16] = [10000, 100000, 200000, 300000, 400000, 500000, 600000, 700000, 800000, 900000,
                                950000, 990000, 999000, 999900, 999990, 999999];
        for c in cutoffs { pr_sd_which.push(which as i32); pr_sd_cutoff.push(c); pr_sd_min.push(0); pr_sd_num.push(0); }
        return cur;
    }
    if cur + 16 > pr_len() { return 0xFFFFFFFFFFFFFFFF; }
    let nfields = pr_rd64(cur);
    let nentries = pr_rd64(cur + 8);
    let size = 16 + nentries * 24 + nfields * 8;
    if cur + size > pr_len() { return 0xFFFFFFFFFFFFFFFF; }
    // Summary::get(K): TotalNumFunctions 0, TotalNumBlocks 1, MaxFunctionCount 2, MaxBlockCount 3,
    // MaxInternalBlockCount 4, TotalBlockCount 5
    var fld: u64[6] = [0, 0, 0, 0, 0, 0];
    for k in 6 { if (k as u64) < nfields { fld[k] = pr_rd64(cur + 16 + (k as u64) * 8); } }
    pr_sum[base] = fld[5];
    pr_sum[base + 1] = fld[3];
    pr_sum[base + 2] = fld[4];
    pr_sum[base + 3] = fld[2];
    pr_sum[base + 4] = fld[1];
    pr_sum[base + 5] = fld[0];
    let eb = cur + 16 + nfields * 8;
    for i in nentries as i64 {
        let e = eb + (i as u64) * 24;
        pr_sd_which.push(which as i32);
        pr_sd_cutoff.push(pr_rd64(e) & 0xFFFFFFFF);
        pr_sd_min.push(pr_rd64(e + 8));
        pr_sd_num.push(pr_rd64(e + 16));
    }
    return cur + size;
}

// IndexedInstrProfReader::create(Path, FS, RemappingPath) + readHeader: "" or the error message
fn pr_open(path: const u8[:], remap: const u8[:]) -> const u8[:] {
    pr_data.resize(0);
    pr_sum.clear();
    for k in 12 { pr_sum.push(0); }
    pr_sd_which.clear(); pr_sd_cutoff.clear(); pr_sd_min.clear(); pr_sd_num.clear();
    pr_version = 0; pr_nbuckets = 0; pr_nentries = 0;
    if !read_file(path, pr_data) { return "No such file or directory"; }
    if remap.len > 0 {
        var rb: u8[>..] = [];
        if !read_file(remap, rb) { return "No such file or directory"; }
        fatal("opt: pgo-instr-use: the Itanium profile remapper (-pgo-test-profile-remapping-file) is not implemented yet in the Goose opt");
    }
    // hasFormat
    if pr_len() < 8 || pr_rd64(0) != 0x8169666f72706cff { return pr_error_string(PR_BAD_MAGIC); }
    if pr_len() < 24 { return pr_error_string(PR_TRUNCATED); }
    pr_version = pr_rd64(8);
    let v = pr_get_version();
    if v > 14 { return pr_error_string(PR_UNSUPPORTED_VERSION); }
    let hsize = pr_header_size(v);
    if pr_len() < hsize { return pr_error_string(PR_TRUNCATED); }
    pr_hash_type = pr_rd64(24);
    let hash_off = pr_rd64(32);
    var cur = pr_read_summary(hsize, 0);
    if cur == 0xFFFFFFFFFFFFFFFF { return pr_error_string(PR_TRUNCATED); }
    if (pr_version & PR_MASK_CSIR_PROF) != 0 {
        cur = pr_read_summary(cur, 1);
        if cur == 0xFFFFFFFFFFFFFFFF { return pr_error_string(PR_TRUNCATED); }
    }
    if pr_hash_type > 0 { return pr_error_string(PR_UNSUPPORTED_HASH_TYPE); }
    pr_payload = cur;
    if hash_off + 16 > pr_len() { return pr_error_string(PR_TRUNCATED); }
    pr_nbuckets = pr_rd64(hash_off);
    pr_nentries = pr_rd64(hash_off + 8);
    pr_buckets = hash_off + 16;
    if v >= 9 {
        let p = pr_rd64(48);
        if p + 8 > pr_len() { return pr_error_string(PR_TRUNCATED); }
        if pr_rd64(p) % 8 != 0 { return pr_error_string(PR_BAD_HEADER); }
    }
    if v >= 10 && (pr_version & PR_MASK_TEMPORAL) != 0 {
        var p = pr_rd64(56);
        if p + 16 > pr_len() { return pr_error_string(PR_TRUNCATED); }
        let nt = pr_rd64(p);
        p += 16;
        for t in nt as i64 {
            if p + 16 > pr_len() { return pr_error_string(PR_TRUNCATED); }
            let nf = pr_rd64(p + 8);
            p += 16;
            if p + nf * 8 > pr_len() { return pr_error_string(PR_TRUNCATED); }
            p += nf * 8;
        }
    }
    return "";
}

fn pr_is_ir_level() -> bool { (pr_version & PR_MASK_IR_PROF) != 0 }
fn pr_has_cs_ir_level() -> bool { (pr_version & PR_MASK_CSIR_PROF) != 0 }
fn pr_instr_entry_enabled() -> bool { (pr_version & PR_MASK_INSTR_ENTRY) != 0 }
fn pr_loop_entries_enabled() -> bool { (pr_version & PR_MASK_LOOP_ENTRIES) != 0 }
fn pr_single_byte_coverage() -> bool { (pr_version & PR_MASK_BYTE_COVERAGE) != 0 }
fn pr_function_entry_only() -> bool { (pr_version & PR_MASK_ENTRY_ONLY) != 0 }
// getMaximumFunctionCount(UseCS)
fn pr_max_function_count(cs: bool) -> u64 { pr_sum[(if cs { 6 } else { 0 }) + 3] }
fn pr_summary_field(cs: bool, k: i64) -> u64 { pr_sum[(if cs { 6 } else { 0 }) + k] }

// OnDiskChainedHashTable::find: (found, data offset, data length)
fn pr_find(name: const u8[:]) -> bool, u64, u64 {
    if pr_nbuckets == 0 { return false, 0, 0; }
    let h = md5_hash_u64(name);
    let idx = h & (pr_nbuckets - 1);
    let off = pr_rd64(pr_buckets + 8 * idx);
    if off == 0 { return false, 0, 0; }
    var items = off;
    let n = pr_rd16(items);
    items += 2;
    for k in n as i64 {
        let ih = pr_rd64(items);
        let klen = pr_rd64(items + 8);
        let dlen = pr_rd64(items + 16);
        items += 24;
        if ih == h && klen == name.len as u64 {
            var eq = true;
            for j in klen as i64 { if pr_data[(items as i64) + j] != name[j] { eq = false; break; } }
            if eq { return true, items + klen, dlen; }
        }
        items += klen + dlen;
    }
    return false, 0, 0;
}

// readValueProfilingData: ValueProfData::getValueProfData + checkIntegrity + deserializeTo; the new
// position, or 0 on corrupt data
fn pr_read_value_prof_data(d: u64, e: u64) -> u64 {
    if d + 8 > e { return 0; }
    let total = pr_rd32(d);
    if d + total > e { return 0; }
    let nkinds = pr_rd32(d + 4);
    if nkinds > 3 || total % 8 != 0 { return 0; }
    var vr = d + 8;
    for kk in nkinds as i64 {
        if vr + 8 > d + total { return 0; }
        let kind = pr_rd32(vr);
        let nsites = pr_rd32(vr + 4);
        if kind > 2 { return 0; }
        let hsize = (8 + nsites + 7) & 0xFFFFFFFFFFFFFFF8;
        var nvd: u64 = 0;
        for s in nsites as i64 { nvd += pr_data[((vr + 8) as i64) + s] as u64; }
        let next = vr + hsize + nvd * 16;
        if next - d > total { return 0; }
        var vd = vr + hsize;
        for s in nsites as i64 {
            let cnt = pr_data[((vr + 8) as i64) + s] as i64;
            pr_r_site_kind.push(kind as i32);
            pr_r_site_first.push(pr_r_vd_val.len as i32);
            pr_r_site_n.push(cnt as i32);
            for j in cnt {
                pr_r_vd_val.push(pr_rd64(vd));
                pr_r_vd_cnt.push(pr_rd64(vd + 8));
                vd += 16;
            }
        }
        vr = next;
    }
    return d + total;
}

// one record of InstrProfLookupTrait::ReadData into pr_r_*: the next position, 0 on corrupt data
fn pr_read_record(d0: u64, e: u64) -> u64 {
    var d = d0;
    pr_r_counts.clear(); pr_r_uni.clear(); pr_r_nbitmap = 0;
    pr_r_site_kind.clear(); pr_r_site_first.clear(); pr_r_site_n.clear(); pr_r_vd_val.clear(); pr_r_vd_cnt.clear();
    let fv = pr_get_version();
    if d + 8 > e { return 0; }
    pr_r_hash = pr_rd64(d);
    d += 8;
    var ncounts = (e - d0) / 8 - 1;
    if fv != 1 {
        if d + 8 > e { return 0; }
        ncounts = pr_rd64(d);
        d += 8;
    }
    if d + ncounts * 8 > e { return 0; }
    for k in ncounts as i64 { pr_r_counts.push(pr_rd64(d)); d += 8; }
    if fv > 10 {
        if d + 8 > e { return 0; }
        let nb = pr_rd64(d);
        d += 8;
        pr_r_nbitmap = nb;
        if fv >= 14 {
            let padded = (nb + 7) & 0xFFFFFFFFFFFFFFF8;
            if d + padded > e { return 0; }
            d += padded;
            if d + 8 > e { return 0; }
            let ub = pr_rd64(d);
            d += 8;
            let up = (ub + 7) & 0xFFFFFFFFFFFFFFF8;
            if d + up > e { return 0; }
            for k in ub as i64 { pr_r_uni.push(pr_data[(d as i64) + k]); }
            d += up;
        } else {
            if d + nb * 8 > e { return 0; }
            d += nb * 8;
        }
    }
    if fv > 2 { d = pr_read_value_prof_data(d, e); }
    return d;
}

// getFuncSum
fn pr_func_sum() -> u64 {
    var sum: u64 = 0;
    for c in pr_r_counts {
        if c == 0xFFFFFFFFFFFFFFFF { continue; }
        if 0xFFFFFFFFFFFFFFFF - c <= sum { return 0xFFFFFFFFFFFFFFFF; }
        sum += c;
    }
    return sum;
}

// getRecords(FuncName) followed by the hash search of getInstrProfRecord for one name: the error code, and the
// mismatched function sum; on PR_OK the matching record is in pr_r_*
fn pr_lookup(name: const u8[:], hash: u64) -> i64, u64, bool {
    let found, d, n = pr_find(name);
    if !found { return PR_UNKNOWN_FUNCTION, 0, false; }
    if n % 8 != 0 || n == 0 { return PR_MALFORMED, 0, true; }
    // every record is parsed first (ReadData): corrupt data anywhere gives "profile data is empty"
    var p = d;
    while p < d + n { p = pr_read_record(p, d + n); if p == 0 { return PR_MALFORMED, 0, true; } }
    var cs_match = false;
    var sum: u64 = 0;
    p = d;
    while p < d + n {
        p = pr_read_record(p, d + n);
        if pr_r_hash == hash { return PR_OK, 0, true; }
        if ((pr_r_hash >> 60) & 1) == ((hash >> 60) & 1) {
            cs_match = true;
            let s = pr_func_sum();
            if s > sum { sum = s; }
        }
    }
    if cs_match { return PR_HASH_MISMATCH, sum, true; }
    return PR_UNKNOWN_FUNCTION, 0, true;
}

// IndexedInstrProfReader::getInstrProfRecord(FuncName, FuncHash, DeprecatedFuncName, &MismatchedFuncSum)
fn pr_get_instr_prof_record(name: const u8[:], hash: u64, dep_name: const u8[:]) -> i64, u64 {
    let e, s, found = pr_lookup(name, hash);
    if found { return e, s; }
    let e2, s2, found2 = pr_lookup(dep_name, hash);
    return e2, s2;
}

// InstrProfRecord::getNumValueSites(Kind)
fn pr_num_value_sites(kind: i64) -> i64 { var n: i64 = 0; for k in pr_r_site_kind { if k as i64 == kind { n++; } } return n; }
// the k-th value site of the kind: (first value data index, count)
fn pr_value_site(kind: i64, k: i64) -> i64, i64 {
    var j: i64 = 0;
    for s in pr_r_site_kind.len {
        if pr_r_site_kind[s] as i64 != kind { continue; }
        if j == k { return pr_r_site_first[s] as i64, pr_r_site_n[s] as i64; }
        j++;
    }
    return 0, 0;
}
