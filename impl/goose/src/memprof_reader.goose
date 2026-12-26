// The MemProf section of an indexed profile: llvm/lib/ProfileData/IndexedMemProfData.cpp
// (IndexedMemProfReader::deserialize, deserializeRadixTreeBased), llvm/lib/ProfileData/MemProf.cpp
// (readMemProfSchema, IndexedMemProfRecord::deserialize for V3 / V4, toMemProfRecord), MemProf.h
// (PortableMemInfoBlock::deserialize, Frame, RecordLookupTrait), MIBEntryDef.inc, MemProfRadixTree.h
// (LinearFrameIdConverter, LinearCallStackIdConverter) and MemProfSummary.cpp (deserialize), plus
// IndexedInstrProfReader::getMemProfRecord (llvm/lib/ProfileData/InstrProfReader.cpp).
// The rest of the indexed file (the header) is read by instrprof_reader.goose's pr_open.
// Not ported (fail loudly): MemProf version 2 (hash-table call stacks), data access profiles (a version 4 profile
// with a data access section).
import std;
import instrprof_reader;

// MIBEntryDef.inc: the byte size of each Meta tag (1..27)
let MR_META_SIZE: u64[28] = [0, 4, 8, 8, 8, 8, 4, 4, 4, 4, 8, 4, 4, 4, 4, 4, 4, 4, 4, 8, 8, 4, 4, 8, 4, 4, 4, 8];
let MR_ALLOC_COUNT: i64 = 1;
let MR_TOTAL_SIZE: i64 = 5;
let MR_TOTAL_LIFETIME: i64 = 10;
let MR_TOTAL_LIFETIME_ACCESS_DENSITY: i64 = 23;

var mr_present: bool = false;
var mr_err: u8[>..];
var mr_version: u64 = 0;
var mr_schema: u64[>..];
var mr_frame_base: u64 = 0;
var mr_cs_base: u64 = 0;
var mr_tab_buckets: u64 = 0;
var mr_tab_nbuckets: u64 = 0;
var mr_max_cold_total_size: u64 = 0;

// the record read by mr_get_record: frames, alloc sites (frame run + 28 MIB values each), call sites (frame run +
// callee GUID run)
var mrf_func: u64[>..];
var mrf_line: u64[>..];
var mrf_col: u64[>..];
var mra_first: i64[>..];
var mra_n: i64[>..];
var mra_mib: u64[>..];
var mrc_first: i64[>..];
var mrc_n: i64[>..];
var mrc_gfirst: i64[>..];
var mrc_gn: i64[>..];
var mrc_guids: u64[>..];

fn mr_fail(what: const u8[:]) { fatal(str("opt: memprof-use: ", what, " is not supported by the Goose opt")); }

// IndexedMemProfReader::deserialize(Start, MemProfOffset): "" or the error message
fn mr_deserialize(off: u64) -> const u8[:] {
    mr_present = false;
    mr_schema.resize(0);
    mr_max_cold_total_size = 0;
    var p = off;
    let first = pr_rd64(p); p += 8;
    if first < 2 || first > 4 {
        mr_err.clear();
        mr_err.append(str("unsupported instrumentation profile format version: MemProf version ", first, " not supported; requires version between 2 and 4, inclusive"));
        return mr_err;
    }
    mr_version = first;
    if first == 2 { mr_fail("MemProf version 2 profiles (call stack hash tables)"); }
    let cs_payload = pr_rd64(p); p += 8;
    let rec_payload = pr_rd64(p); p += 8;
    let rec_table = pr_rd64(p); p += 8;
    if first >= 4 {
        let dap = pr_rd64(p); p += 8;
        // MemProfSummary::deserialize: NumSummaryFields, then the fields (MaxColdTotalSize is the 4th)
        let nfields = pr_rd32(p); p += 4;
        mr_max_cold_total_size = pr_rd64(p + 24);
        p += nfields * 8;
        if dap > rec_table { mr_fail("data access profiles (MemProf version 4 with a data access section)"); }
    }
    // readMemProfSchema
    let n = pr_rd64(p); p += 8;
    if n > 28 { return "malformed instrumentation profile data: memprof schema invalid"; }
    for k in n as i64 {
        let tag = pr_rd64(p); p += 8;
        if tag >= 28 || tag == 0 { return "malformed instrumentation profile data: memprof schema invalid"; }
        mr_schema.push(tag);
    }
    mr_frame_base = p;
    mr_cs_base = cs_payload;
    mr_tab_nbuckets = pr_rd64(rec_table);
    mr_tab_buckets = rec_table + 16;
    mr_present = true;
    return "";
}

fn mr_mib_size() -> u64 { var s: u64 = 0; for t in mr_schema { s += MR_META_SIZE[t as i64]; } return s; }

// Frame::deserialize at a linear frame id: appended to the frame pool
fn mr_push_frame(id: u64) {
    let p = mr_frame_base + id * 17;
    mrf_func.push(pr_rd64(p));
    mrf_line.push(pr_rd32(p + 8));
    mrf_col.push(pr_rd32(p + 12));
}
// LinearCallStackIdConverter: the frames of call stack `cs` appended to the pool; (first, count)
fn mr_push_call_stack(cs: u64) -> i64, i64 {
    let first = mrf_func.len;
    var p = mr_cs_base + cs * 4;
    var n = pr_rd32(p); p += 4;
    while n > 0 {
        var e = pr_rd32(p);
        if (e & 0x80000000) != 0 {
            let back = (0x100000000 - e);
            p += back * 4;
            e = pr_rd32(p);
        }
        mr_push_frame(e);
        p += 4;
        n--;
    }
    return first, mrf_func.len - first;
}

// the record table's find(GUID): (found, data offset)
fn mr_find(guid: u64) -> bool, u64 {
    if mr_tab_nbuckets == 0 { return false, 0; }
    let idx = guid & (mr_tab_nbuckets - 1);
    let off = pr_rd64(mr_tab_buckets + 8 * idx);
    if off == 0 { return false, 0; }
    var items = off;
    let n = pr_rd16(items); items += 2;
    for k in n as i64 {
        let h = pr_rd64(items);
        let klen = pr_rd64(items + 8);
        let dlen = pr_rd64(items + 16);
        items += 24;
        if h == guid && pr_rd64(items) == guid { return true, items + klen; }
        items += klen + dlen;
    }
    return false, 0;
}

let MR_OK = 0;
let MR_NO_DATA = 1;
let MR_UNKNOWN_FUNCTION = 2;
// IndexedMemProfReader::getMemProfRecord(GUID) into the mr* pools
fn mr_get_record(guid: u64) -> i64 {
    mrf_func.resize(0); mrf_line.resize(0); mrf_col.resize(0);
    mra_first.resize(0); mra_n.resize(0); mra_mib.resize(0);
    mrc_first.resize(0); mrc_n.resize(0); mrc_gfirst.resize(0); mrc_gn.resize(0); mrc_guids.resize(0);
    if !mr_present { return MR_NO_DATA; }
    let found, d0 = mr_find(guid);
    if !found { return MR_UNKNOWN_FUNCTION; }
    var d = d0;
    let nodes = pr_rd64(d); d += 8;
    let size = mr_mib_size();
    var css: u64[>..<] = [];
    for k in nodes as i64 {
        css.push(pr_rd32(d)); d += 4;
        var vals: u64[28] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
        var q = d;
        for t in mr_schema {
            let sz = MR_META_SIZE[t as i64];
            vals[t as i64] = if sz == 8 { pr_rd64(q) } else { pr_rd32(q) };
            q += sz;
        }
        for v in vals { mra_mib.push(v); }
        d += size;
    }
    let nctx = pr_rd64(d); d += 8;
    var scs: u64[>..<] = [];
    for k in nctx as i64 {
        scs.push(pr_rd32(d)); d += 4;
        mrc_gfirst.push(mrc_guids.len);
        if mr_version >= 4 {
            let ng = pr_rd64(d); d += 8;
            for j in ng as i64 { mrc_guids.push(pr_rd64(d)); d += 8; }
        }
        mrc_gn.push(mrc_guids.len - mrc_gfirst[mrc_gfirst.len - 1]);
    }
    for cs in css { let f, n = mr_push_call_stack(cs); mra_first.push(f); mra_n.push(n); }
    for cs in scs { let f, n = mr_push_call_stack(cs); mrc_first.push(f); mrc_n.push(n); }
    return MR_OK;
}
fn mra_val(a: i64, tag: i64) -> u64 { mra_mib[a * 28 + tag] }
