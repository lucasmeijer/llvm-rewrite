// The MemProf part of the indexed profile (IndexedMemProfReader). Ported from llvm/lib/ProfileData/
// IndexedMemProfData.cpp (IndexedMemProfReader::deserialize, deserializeRadixTreeBased), llvm/lib/ProfileData/
// InstrProfReader.cpp (getMemProfRecord, getMemProfCallerCalleePairs), llvm/lib/ProfileData/MemProf.cpp
// (readMemProfSchema, IndexedMemProfRecord::deserialize V3/V4, toMemProfRecord), llvm/include/llvm/ProfileData/
// MemProf.h (PortableMemInfoBlock, Frame, RecordLookupTrait), MIBEntryDef.inc, MemProfRadixTree.h
// (LinearFrameIdConverter, LinearCallStackIdConverter, CallerCalleePairExtractor) and MemProfSummary.cpp.
// Version 2 (hash-table call stacks) and data access profiles (version 4) fail loudly.

// MIBEntryDef.inc: the byte size of each Meta tag (1..27)
MP_META_SIZE :: u8.[0, 4, 8, 8, 8, 8, 4, 4, 4, 4, 8, 4, 4, 4, 4, 4, 4, 4, 4, 8, 8, 4, 4, 8, 4, 4, 4, 8];
MP_META_ALLOC_COUNT :: 1;
MP_META_TOTAL_SIZE :: 5;
MP_META_TOTAL_LIFETIME :: 10;
MP_META_TOTAL_LIFETIME_ACCESS_DENSITY :: 23;
MP_META_COUNT :: 28;   // Meta::Size

Mp_Frame :: struct { function: u64; line_offset: u32; column: u32; is_inline: bool; }
// PortableMemInfoBlock: the fields MemProfUse reads (every field of the schema is read; these are kept)
Mp_Mib :: struct {
    vals: [MP_META_COUNT] u64;
}
Mp_Alloc :: struct { info: Mp_Mib; call_stack: [] Mp_Frame; }
Mp_Call_Site :: struct { frames: [] Mp_Frame; callee_guids: [] u64; }
Mp_Record :: struct { alloc_sites: [..] Mp_Alloc; call_sites: [..] Mp_Call_Site; }
// the linear call stack ids of a record, before conversion (getMemProfCallerCalleePairs walks them)
Mp_Indexed_Record :: struct { alloc_cs: [..] u32; alloc_info: [..] Mp_Mib; site_cs: [..] u32; site_guids: [..] [] u64; }

Mp_Reader :: struct {
    present: bool;
    version: u64;
    schema: [..] u64;
    frame_base: u64;          // file offsets
    call_stack_base: u64;
    radix_tree_size: u64;
    table_buckets: u64;       // the record hash table: bucket array (after NumBuckets/NumEntries)
    table_num_buckets: u64;
    table_num_entries: u64;
    table_payload: u64;
    has_summary: bool;
    max_cold_total_size: u64;
}
mp_reader: Mp_Reader;

// IndexedMemProfReader::deserialize
memprof_reader_deserialize :: (r: *Ipr_Reader, off: u64) -> string {
    m := *mp_reader;
    m.* = .{};
    m.schema.allocator = temp;
    p := off;
    first := ipr_rd64(r, p); p += 8;
    if first < 2 || first > 4
        return ipr_error_string(.UNSUPPORTED_VERSION, tprint("MemProf version % not supported; requires version between 2 and 4, inclusive", first));
    m.version = first;
    if first == 2 fatal("memprof-use: MemProf version 2 profiles (call stack hash tables) are not ported (%)", r.file);
    // deserializeRadixTreeBased
    call_stack_payload := ipr_rd64(r, p); p += 8;
    record_payload := ipr_rd64(r, p); p += 8;
    record_table := ipr_rd64(r, p); p += 8;
    if first >= 4 {
        dap := ipr_rd64(r, p); p += 8;
        // MemProfSummary::deserialize
        nfields := cast(u64) ipr_rd32(r, p);
        p += 4;
        m.has_summary = true;
        m.max_cold_total_size = ipr_rd64(r, p + 24);
        p += nfields * 8;
        if dap > record_table fatal("memprof-use: data access profiles (MemProf version 4) are not ported (%)", r.file);
    }
    // readMemProfSchema
    n := ipr_rd64(r, p); p += 8;
    if n > MP_META_COUNT return ipr_error_string(.MALFORMED, "memprof schema invalid");
    for 1..n {
        tag := ipr_rd64(r, p); p += 8;
        if tag >= MP_META_COUNT return ipr_error_string(.MALFORMED, "memprof schema invalid");
        array_add(*m.schema, tag);
    }
    m.frame_base = p;
    m.call_stack_base = call_stack_payload;
    m.radix_tree_size = (record_payload - call_stack_payload) / 4;
    m.table_num_buckets = ipr_rd64(r, record_table);
    m.table_num_entries = ipr_rd64(r, record_table + 8);
    m.table_buckets = record_table + 16;
    m.table_payload = record_payload;
    m.present = true;
    return "";
}

mp_mib_size :: (m: *Mp_Reader) -> u64 { s: u64 = 0; for m.schema s += MP_META_SIZE[it]; return s; }

// IndexedMemProfRecord::deserialize (V3 / V4)
mp_read_indexed_record :: (r: *Ipr_Reader, d_in: u64) -> Mp_Indexed_Record {
    m := *mp_reader;
    rec: Mp_Indexed_Record;
    rec.alloc_cs.allocator = temp; rec.alloc_info.allocator = temp; rec.site_cs.allocator = temp; rec.site_guids.allocator = temp;
    d := d_in;
    nodes := ipr_rd64(r, d); d += 8;
    size := mp_mib_size(m);
    for 1..nodes {
        array_add(*rec.alloc_cs, ipr_rd32(r, d)); d += 4;
        mib: Mp_Mib;
        q := d;
        for tag: m.schema {
            sz := MP_META_SIZE[tag];
            mib.vals[tag] = ifx sz == 8 then ipr_rd64(r, q) else cast(u64) ipr_rd32(r, q);
            q += sz;
        }
        array_add(*rec.alloc_info, mib);
        d += size;
    }
    nctx := ipr_rd64(r, d); d += 8;
    for 1..nctx {
        array_add(*rec.site_cs, ipr_rd32(r, d)); d += 4;
        guids: [] u64;
        if m.version >= 4 {
            ng := ipr_rd64(r, d); d += 8;
            guids = NewArray(cast(s64) ng, u64,, temp);
            for k: 0..cast(s64) ng - 1 { guids[k] = ipr_rd64(r, d); d += 8; }
        }
        array_add(*rec.site_guids, guids);
    }
    return rec;
}

// Frame::deserialize at a linear frame id
mp_frame :: (r: *Ipr_Reader, id: u32) -> Mp_Frame {
    p := mp_reader.frame_base + cast(u64) id * 17;
    f: Mp_Frame;
    f.function = ipr_rd64(r, p);
    f.line_offset = ipr_rd32(r, p + 8);
    f.column = ipr_rd32(r, p + 12);
    f.is_inline = r.data[cast(s64) (p + 16)] != 0;
    return f;
}

// LinearCallStackIdConverter
mp_call_stack :: (r: *Ipr_Reader, cs: u32) -> [] Mp_Frame {
    out: [..] Mp_Frame; out.allocator = temp;
    p := mp_reader.call_stack_base + cast(u64) cs * 4;
    n := ipr_rd32(r, p); p += 4;
    while n > 0 {
        e := ipr_rd32(r, p);
        if cast,no_check(s32) e < 0 {
            p += cast(u64) (-cast,no_check(s32) e) * 4;
            e = ipr_rd32(r, p);
        }
        array_add(*out, mp_frame(r, e));
        p += 4;
        n -= 1;
    }
    return out;
}

// the record table's find(GUID): (found, data offset)
mp_find :: (r: *Ipr_Reader, guid: u64) -> bool, u64 {
    m := *mp_reader;
    if m.table_num_buckets == 0 return false, 0;
    idx := guid & (m.table_num_buckets - 1);
    off := ipr_rd64(r, m.table_buckets + 8 * idx);
    if off == 0 return false, 0;
    items := off;
    n := ipr_rd16(r, items); items += 2;
    for 1..n {
        h := ipr_rd64(r, items);
        klen := ipr_rd64(r, items + 8);
        dlen := ipr_rd64(r, items + 16);
        items += 24;
        if h == guid && ipr_rd64(r, items) == guid return true, items + klen;
        items += klen + dlen;
    }
    return false, 0;
}

// IndexedMemProfReader::getMemProfRecord: the record, or the error and its message
mp_get_record :: (r: *Ipr_Reader, guid: u64) -> (Mp_Record, Ipr_Error, string) {
    rec: Mp_Record;
    rec.alloc_sites.allocator = temp; rec.call_sites.allocator = temp;
    if !mp_reader.present return rec, .INVALID_PROF, "no memprof data available in profile";
    found, d := mp_find(r, guid);
    if !found return rec, .UNKNOWN_FUNCTION, tprint("memprof record not found for function hash %", guid);
    ir_rec := mp_read_indexed_record(r, d);
    for ir_rec.alloc_cs array_add(*rec.alloc_sites, .{ir_rec.alloc_info[it_index], mp_call_stack(r, it)});
    for ir_rec.site_cs array_add(*rec.call_sites, .{mp_call_stack(r, it), ir_rec.site_guids[it_index]});
    return rec, .SUCCESS, "";
}

// all record keys and data offsets in payload order (MemProfRecordTable->data())
mp_all_records :: (r: *Ipr_Reader) -> [..] u64 {
    m := *mp_reader;
    out: [..] u64; out.allocator = temp;
    p := m.table_payload;
    left := m.table_num_entries;
    while left > 0 {
        n := ipr_rd16(r, p); p += 2;
        for 1..n {
            klen := ipr_rd64(r, p + 8);
            dlen := ipr_rd64(r, p + 16);
            p += 24;
            array_add(*out, p + klen);
            p += klen + dlen;
            left -= 1;
        }
    }
    return out;
}

// CallEdgeTy: (LineLocation(LineOffset, Column), callee GUID)
Mp_Call_Edge :: struct { loc: Line_Loc; guid: u64; }
mp_edge_cmp :: (a: Mp_Call_Edge, b: Mp_Call_Edge) -> s64 {
    c := loc_cmp(a.loc, b.loc);
    if c != 0 return c;
    if a.guid != b.guid return ifx a.guid < b.guid then -1 else 1;
    return 0;
}
// llvm::sort + unique of each call list
mp_sort_unique_edges :: (l: *[..] Mp_Call_Edge) {
    quick_sort(l.*, mp_edge_cmp);
    o := 0;
    for e: l.* {
        if o > 0 && mp_edge_cmp(l.*[o - 1], e) == 0 continue;
        l.*[o] = e; o += 1;
    }
    l.count = o;
}

// getMemProfCallerCalleePairs (CallerCalleePairExtractor over the set bits of the allocation call stack ids)
mp_caller_callee_pairs :: (r: *Ipr_Reader, out: *Table(u64, [..] Mp_Call_Edge)) {
    m := *mp_reader;
    worklist := NewArray(cast(s64) m.radix_tree_size, bool,, temp);
    for d: mp_all_records(r) {
        rec := mp_read_indexed_record(r, d);
        for rec.alloc_cs worklist[it] = true;
    }
    visited := NewArray(cast(s64) m.radix_tree_size, bool,, temp);
    for set, cs: worklist {
        if !set continue;
        p := m.call_stack_base + cast(u64) cs * 4;
        n := ipr_rd32(r, p); p += 4;
        callee: u64 = 0;
        while n > 0 {
            e := ipr_rd32(r, p);
            if cast,no_check(s32) e < 0 {
                p += cast(u64) (-cast,no_check(s32) e) * 4;
                e = ipr_rd32(r, p);
            }
            f := mp_frame(r, e);
            l := table_find_pointer(out, f.function);
            if !l { x: [..] Mp_Call_Edge; x.allocator = temp; l = table_add(out, f.function, x); }
            array_add(l, .{.{f.line_offset, f.column}, callee});
            o := cast(s64) ((p - m.call_stack_base) / 4);
            if visited[o] break;
            visited[o] = true;
            p += 4;
            callee = f.function;
            n -= 1;
        }
    }
    for * l: out.* mp_sort_unique_edges(l);
}
