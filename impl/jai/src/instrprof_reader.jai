// The indexed instrumentation profile reader (what opt's -pgo-test-profile-file / -profile-file / memprof-use read).
// Ported from llvm/lib/ProfileData/InstrProfReader.cpp (IndexedInstrProfReader: hasFormat, readHeader, readSummary,
// getInstrProfRecord, getMaximumFunctionCount, InstrProfLookupTrait::ReadData / readValueProfilingData,
// InstrProfReaderItaniumRemapper), llvm/lib/ProfileData/InstrProf.cpp (Header::readFromBuffer / size,
// ValueProfData::getValueProfData / checkIntegrity / deserializeTo, InstrProfRecord::addValueData, the error strings),
// llvm/include/llvm/Support/OnDiskHashTable.h (OnDiskChainedHashTable::find_hashed, the iterable table's keys()) and
// llvm/include/llvm/ProfileData/InstrProfData.inc (ValueProfRecord layout). The MemProf part is memprof_reader.jai.
//
// opt reads only this indexed format: text (.proftext) and raw profiles are rejected with "bad magic"
// (IndexedInstrProfReader::create). The test corpus has the indexed files made by LLVM's llvm-profdata at import
// time (docs/testing.md, "import-llvm").

IPR_MAGIC :: 0x8169666f72706cff;
IPR_VARIANT_MASKS_ALL : u64 : 0xffffffff00000000;
IPR_VARIANT_MASK_INSTR_LOOP_ENTRIES : u64 : 1 << 55;
IPR_VARIANT_MASK_IR_PROF : u64 : 1 << 56;
IPR_VARIANT_MASK_CSIR_PROF : u64 : 1 << 57;
IPR_VARIANT_MASK_INSTR_ENTRY : u64 : 1 << 58;
IPR_VARIANT_MASK_DBG_CORRELATE : u64 : 1 << 59;
IPR_VARIANT_MASK_BYTE_COVERAGE : u64 : 1 << 60;
IPR_VARIANT_MASK_FUNCTION_ENTRY_ONLY : u64 : 1 << 61;
IPR_VARIANT_MASK_MEMPROF : u64 : 1 << 62;
IPR_VARIANT_MASK_TEMPORAL_PROF : u64 : 1 << 63;
IPR_CURRENT_VERSION :: 14;

// instrprof_error
Ipr_Error :: enum u8 {
    SUCCESS; EOF; UNRECOGNIZED_FORMAT; BAD_MAGIC; BAD_HEADER; UNSUPPORTED_VERSION; UNSUPPORTED_HASH_TYPE; TOO_LARGE;
    TRUNCATED; MALFORMED; MISSING_CORRELATION_INFO; UNEXPECTED_CORRELATION_INFO; UNABLE_TO_CORRELATE_PROFILE;
    UNKNOWN_FUNCTION; INVALID_PROF; HASH_MISMATCH; COUNT_MISMATCH; BITMAP_MISMATCH; COUNTER_OVERFLOW;
    VALUE_SITE_COUNT_MISMATCH; COMPRESS_FAILED; UNCOMPRESS_FAILED; EMPTY_RAW_PROFILE; ZLIB_UNAVAILABLE;
    RAW_PROFILE_VERSION_MISMATCH; COUNTER_VALUE_TOO_LARGE;
}

// getInstrProfErrString
ipr_error_string :: (e: Ipr_Error, msg := "") -> string {
    s: string;
    if e == {
        case .SUCCESS; s = "success";
        case .EOF; s = "end of File";
        case .UNRECOGNIZED_FORMAT; s = "unrecognized instrumentation profile encoding format";
        case .BAD_MAGIC; s = "invalid instrumentation profile data (bad magic)";
        case .BAD_HEADER; s = "invalid instrumentation profile data (file header is corrupt)";
        case .UNSUPPORTED_VERSION; s = "unsupported instrumentation profile format version";
        case .UNSUPPORTED_HASH_TYPE; s = "unsupported instrumentation profile hash type";
        case .TOO_LARGE; s = "too much profile data";
        case .TRUNCATED; s = "truncated profile data";
        case .MALFORMED; s = "malformed instrumentation profile data";
        case .MISSING_CORRELATION_INFO; s = "debug info/binary for correlation is required";
        case .UNEXPECTED_CORRELATION_INFO; s = "debug info/binary for correlation is not necessary";
        case .UNABLE_TO_CORRELATE_PROFILE; s = "unable to correlate profile";
        case .INVALID_PROF; s = "invalid profile created. Please file a bug at: https://github.com/llvm/llvm-project/issues and include the profraw files that caused this error.";
        case .UNKNOWN_FUNCTION; s = "no profile data available for function";
        case .HASH_MISMATCH; s = "function control flow change detected (hash mismatch)";
        case .COUNT_MISMATCH; s = "function basic block count change detected (counter mismatch)";
        case .BITMAP_MISMATCH; s = "function bitmap size change detected (bitmap size mismatch)";
        case .COUNTER_OVERFLOW; s = "counter overflow";
        case .VALUE_SITE_COUNT_MISMATCH; s = "function value site count change detected (counter mismatch)";
        case .COMPRESS_FAILED; s = "failed to compress data (zlib)";
        case .UNCOMPRESS_FAILED; s = "failed to uncompress data (zlib)";
        case .EMPTY_RAW_PROFILE; s = "empty raw profile file";
        case .ZLIB_UNAVAILABLE; s = "profile uses zlib compression but the profile reader was built without zlib support";
        case .RAW_PROFILE_VERSION_MISMATCH; s = "raw profile version mismatch";
        case .COUNTER_VALUE_TOO_LARGE; s = "excessively large counter value suggests corrupted profile data";
    }
    if msg.count return tprint("%: %", s, msg);
    return s;
}

// A NamedInstrProfRecord (value data per kind and site; the values of indirect-call / vtable sites are MD5 hashes,
// as written by llvm-profdata)
Ipr_Record :: struct {
    name: string;
    hash: u64;
    counts: [..] u64;
    bitmap: [..] u8;
    uniformity: [..] u8;
    sites: [IPVK_LAST + 1] [..] [] Vp_Data;   // ValueSites per kind: each site's InstrProfValueData
}

Ipr_Summary :: struct {
    present: bool;
    s: Sp_Summary;   // ProfileSummary fields (PSK_Instr / PSK_CSInstr)
}

Ipr_Reader :: struct {
    file: string;
    data: string;        // the whole file (heap)
    version: u64;        // Header->Version (with the variant bits)
    hash_type: u64;
    hash_offset: u64;
    memprof_offset: u64;
    binary_id_offset: u64;
    temporal_offset: u64;
    vtable_names_offset: u64;
    summary: Ipr_Summary;
    cs_summary: Ipr_Summary;
    // the on-disk hash table: buckets at hash_offset, items relative to the file start (Base)
    num_buckets: u64;
    num_entries: u64;
    buckets: u64;        // file offset of the bucket array
    payload: u64;        // file offset of the first item (after the summaries)
    // InstrProfReaderItaniumRemapper
    remapper_present: bool;
    mapped_names: Table(s32, string);   // canonical key -> the name in the profile
}

ipr_rd64 :: (r: *Ipr_Reader, off: u64) -> u64 {
    v: u64 = 0;
    for i: 0..7 v |= (cast(u64) r.data[cast(s64) off + i]) << (8 * cast(u64) i);
    return v;
}
ipr_rd32 :: (r: *Ipr_Reader, off: u64) -> u32 {
    v: u32 = 0;
    for i: 0..3 v |= (cast(u32) r.data[cast(s64) off + i]) << (8 * cast(u32) i);
    return v;
}
ipr_rd16 :: (r: *Ipr_Reader, off: u64) -> u16 {
    return cast(u16) r.data[cast(s64) off] | ((cast(u16) r.data[cast(s64) off + 1]) << 8);
}
ipr_get_version :: (v: u64) -> u64 { return v & ~IPR_VARIANT_MASKS_ALL; }   // GET_VERSION

// IndexedInstrProf::Header::size
ipr_header_size :: (v: u64) -> u64 {
    if v >= 12 return 72;
    if v >= 10 return 64;
    if v == 9 return 56;
    if v == 8 return 48;
    return 40;   // versions 1..7
}

// readSummary (version 4 and later: the summary is stored; older versions get an empty one)
ipr_read_summary :: (r: *Ipr_Reader, cur: u64, use_cs: bool) -> u64, bool {
    sm := ifx use_cs then *r.cs_summary else *r.summary;
    sm.present = true;
    sm.s = .{};
    sm.s.detailed.allocator = temp;
    if ipr_get_version(r.version) < 4 {
        // InstrProfSummaryBuilder(DefaultCutoffs).getSummary() of no records: all zero, one entry per cutoff
        for SP_DEFAULT_CUTOFFS array_add(*sm.s.detailed, .{cast(u64) it, 0, 0});
        return cur, true;
    }
    if cur + 16 > cast(u64) r.data.count return cur, false;
    nfields := ipr_rd64(r, cur);
    nentries := ipr_rd64(r, cur + 8);
    size := 16 + nentries * 24 + nfields * 8;
    if cur + size > cast(u64) r.data.count return cur, false;
    field :: (r: *Ipr_Reader, cur: u64, nfields: u64, k: u64) -> u64 {
        // Summary::get(K): the fields array always has NumKinds slots in memory (allocSummary zeroes it)
        if k >= nfields return 0;
        return ipr_rd64(r, cur + 16 + k * 8);
    }
    ebase := cur + 16 + nfields * 8;
    for i: 0..cast(s64) nentries - 1 {
        e := ebase + cast(u64) i * 24;
        array_add(*sm.s.detailed, .{cast(u64) cast(u32) ipr_rd64(r, e), ipr_rd64(r, e + 8), ipr_rd64(r, e + 16)});
    }
    // ProfileSummary(Kind, DetailedSummary, TotalCount = TotalBlockCount, MaxCount = MaxBlockCount,
    //                MaxInternalCount = MaxInternalBlockCount, MaxFunctionCount, NumCounts = TotalNumBlocks,
    //                NumFunctions = TotalNumFunctions)
    sm.s.total_count = field(r, cur, nfields, 5);
    sm.s.max_count = field(r, cur, nfields, 3);
    sm.s.max_internal_count = field(r, cur, nfields, 4);
    sm.s.max_function_count = field(r, cur, nfields, 2);
    sm.s.num_counts = field(r, cur, nfields, 1);
    sm.s.num_functions = field(r, cur, nfields, 0);
    return cur + size, true;
}

// IndexedInstrProfReader::create(Path, FS, RemappingPath) + readHeader. Returns "" or the error message
// (DiagnosticInfoPGOProfile's message).
ipr_open :: (r: *Ipr_Reader, file: string, remap_file: string) -> string {
    r.* = .{};
    r.file = copy_string(file);
    data, ok := read_entire_file(file, log_errors = false);
    if !ok return "No such file or directory";
    r.data = data;
    if remap_file.count {
        // setupMemoryBuffer(RemappingPath) happens before the header is read
        if !file_readable(remap_file) return "No such file or directory";
    }
    if r.data.count < 8 || ipr_rd64(r, 0) != IPR_MAGIC return ipr_error_string(.BAD_MAGIC);
    if r.data.count < 24 return ipr_error_string(.TRUNCATED);
    // Header::readFromBuffer
    r.version = ipr_rd64(r, 8);
    v := ipr_get_version(r.version);
    if v > IPR_CURRENT_VERSION return ipr_error_string(.UNSUPPORTED_VERSION);
    hsize := ipr_header_size(v);
    if cast(u64) r.data.count < hsize return ipr_error_string(.TRUNCATED);
    r.hash_type = ipr_rd64(r, 24);
    r.hash_offset = ipr_rd64(r, 32);
    if v >= 8 r.memprof_offset = ipr_rd64(r, 40);
    if v >= 9 r.binary_id_offset = ipr_rd64(r, 48);
    if v >= 10 r.temporal_offset = ipr_rd64(r, 56);
    if v >= 12 r.vtable_names_offset = ipr_rd64(r, 64);
    cur := hsize;
    cur, ok = ipr_read_summary(r, cur, false);
    if !ok return ipr_error_string(.TRUNCATED);
    if r.version & IPR_VARIANT_MASK_CSIR_PROF {
        cur, ok = ipr_read_summary(r, cur, true);
        if !ok return ipr_error_string(.TRUNCATED);
    }
    if r.hash_type > 0 return ipr_error_string(.UNSUPPORTED_HASH_TYPE);
    r.payload = cur;
    r.buckets = r.hash_offset;
    if r.buckets + 16 > cast(u64) r.data.count return ipr_error_string(.TRUNCATED);
    r.num_buckets = ipr_rd64(r, r.buckets);
    r.num_entries = ipr_rd64(r, r.buckets + 8);
    r.buckets += 16;
    if v >= 8 && (r.version & IPR_VARIANT_MASK_MEMPROF) {
        err := memprof_reader_deserialize(r, r.memprof_offset);
        if err.count return err;
    }
    if v >= 9 {
        p := r.binary_id_offset;
        size := ipr_rd64(r, p);
        if size % 8 return ipr_error_string(.BAD_HEADER);
    }
    if v >= 10 && (r.version & IPR_VARIANT_MASK_TEMPORAL_PROF) {
        // the traces are only used by llvm-profdata (temporal profile ordering); check their bounds as LLVM does
        p := r.temporal_offset;
        if p + 16 > cast(u64) r.data.count return ipr_error_string(.TRUNCATED);
        num_traces := ipr_rd64(r, p); p += 16;
        for 1..num_traces {
            if p + 16 > cast(u64) r.data.count return ipr_error_string(.TRUNCATED);
            nf := ipr_rd64(r, p + 8); p += 16;
            if p + nf * 8 > cast(u64) r.data.count return ipr_error_string(.TRUNCATED);
            p += nf * 8;
        }
    }
    if remap_file.count {
        err := ipr_populate_remappings(r, remap_file);
        if err.count return err;
    }
    return "";
}

ipr_is_ir_level_profile :: (r: *Ipr_Reader) -> bool { return (r.version & IPR_VARIANT_MASK_IR_PROF) != 0; }
ipr_has_cs_ir_level_profile :: (r: *Ipr_Reader) -> bool { return (r.version & IPR_VARIANT_MASK_CSIR_PROF) != 0; }
ipr_instr_entry_bb_enabled :: (r: *Ipr_Reader) -> bool { return (r.version & IPR_VARIANT_MASK_INSTR_ENTRY) != 0; }
ipr_instr_loop_entries_enabled :: (r: *Ipr_Reader) -> bool { return (r.version & IPR_VARIANT_MASK_INSTR_LOOP_ENTRIES) != 0; }
ipr_has_single_byte_coverage :: (r: *Ipr_Reader) -> bool { return (r.version & IPR_VARIANT_MASK_BYTE_COVERAGE) != 0; }
ipr_function_entry_only :: (r: *Ipr_Reader) -> bool { return (r.version & IPR_VARIANT_MASK_FUNCTION_ENTRY_ONLY) != 0; }
ipr_has_memory_profile :: (r: *Ipr_Reader) -> bool { return (r.version & IPR_VARIANT_MASK_MEMPROF) != 0; }
// getMaximumFunctionCount(UseCS)
ipr_max_function_count :: (r: *Ipr_Reader, use_cs: bool) -> u64 {
    return ifx use_cs then r.cs_summary.s.max_function_count else r.summary.s.max_function_count;
}

// OnDiskChainedHashTable::find: returns the file offset and length of the key's data (0 = not found)
ipr_find :: (r: *Ipr_Reader, name: string) -> (found: bool, data: u64, len: u64) {
    if r.num_buckets == 0 return false, 0, 0;
    h := md5_hash_u64(name);
    idx := h & (r.num_buckets - 1);
    off := ipr_rd64(r, r.buckets + 8 * idx);
    if off == 0 return false, 0, 0;
    items := off;
    n := ipr_rd16(r, items); items += 2;
    for 1..n {
        ih := ipr_rd64(r, items);
        klen := ipr_rd64(r, items + 8);
        dlen := ipr_rd64(r, items + 16);
        items += 24;
        if ih == h {
            k: string; k.data = r.data.data + items; k.count = cast(s64) klen;
            if k == name return true, items + klen, dlen;
        }
        items += klen + dlen;
    }
    return false, 0, 0;
}

// the keys in on-disk order (OnDiskIterableChainedHashTable::keys: the payload walked item by item)
ipr_keys :: (r: *Ipr_Reader) -> [..] string {
    out: [..] string; out.allocator = temp;
    p := r.payload;
    left := r.num_entries;
    while left > 0 {
        n := ipr_rd16(r, p); p += 2;
        for 1..n {
            klen := ipr_rd64(r, p + 8);
            dlen := ipr_rd64(r, p + 16);
            p += 24;
            k: string; k.data = r.data.data + p; k.count = cast(s64) klen;
            array_add(*out, k);
            p += klen + dlen;
            left -= 1;
        }
    }
    return out;
}

// InstrProfLookupTrait::ReadData (an empty result = corrupt data)
ipr_read_data :: (r: *Ipr_Reader, key: string, d_in: u64, n: u64) -> [..] Ipr_Record {
    out: [..] Ipr_Record; out.allocator = temp;
    if n % 8 return out;
    d := d_in;
    e := d + n;
    fv := ipr_get_version(r.version);
    while d < e {
        rec: Ipr_Record;
        rec.name = key;
        rec.counts.allocator = temp; rec.bitmap.allocator = temp; rec.uniformity.allocator = temp;
        for * rec.sites it.allocator = temp;
        if d + 8 > e { out.count = 0; return out; }
        rec.hash = ipr_rd64(r, d); d += 8;
        counts_size := n / 8 - 1;
        if fv != 1 {
            if d + 8 > e { out.count = 0; return out; }
            counts_size = ipr_rd64(r, d); d += 8;
        }
        if d + counts_size * 8 > e { out.count = 0; return out; }
        for 1..counts_size { array_add(*rec.counts, ipr_rd64(r, d)); d += 8; }
        if fv > 10 {
            if d + 8 > e { out.count = 0; return out; }
            bitmap_bytes := ipr_rd64(r, d); d += 8;
            if fv >= 14 {
                padded := (bitmap_bytes + 7) & ~cast(u64) 7;
                if d + padded > e { out.count = 0; return out; }
                for 0..cast(s64) bitmap_bytes - 1 array_add(*rec.bitmap, cast(u8) r.data[cast(s64) d + it]);
                d += padded;
                if d + 8 > e { out.count = 0; return out; }
                ub := ipr_rd64(r, d); d += 8;
                upadded := (ub + 7) & ~cast(u64) 7;
                if d + upadded > e { out.count = 0; return out; }
                for 0..cast(s64) ub - 1 array_add(*rec.uniformity, cast(u8) r.data[cast(s64) d + it]);
                d += upadded;
            } else {
                if d + bitmap_bytes * 8 > e { out.count = 0; return out; }
                for 1..bitmap_bytes { array_add(*rec.bitmap, cast(u8) ipr_rd64(r, d)); d += 8; }
            }
        }
        // Read value profiling data (version > 2)
        if fv > 2 {
            ok: bool;
            d, ok = ipr_read_value_prof_data(r, *rec, d, e);
            if !ok { out.count = 0; return out; }
        }
        array_add(*out, rec);
    }
    return out;
}

// readValueProfilingData: ValueProfData::getValueProfData + checkIntegrity + deserializeTo
ipr_read_value_prof_data :: (r: *Ipr_Reader, rec: *Ipr_Record, d: u64, e: u64) -> u64, bool {
    if d + 8 > e return d, false;   // sizeof(ValueProfData) = TotalSize + NumValueKinds
    total := cast(u64) ipr_rd32(r, d);
    if d + total > e return d, false;
    num_kinds := cast(u64) ipr_rd32(r, d + 4);
    // checkIntegrity
    if num_kinds > IPVK_LAST + 1 return d, false;
    if total % 8 return d, false;
    vr := d + 8;
    for 1..num_kinds {
        if vr + 8 > d + total return d, false;
        kind := ipr_rd32(r, vr);
        nsites := cast(u64) ipr_rd32(r, vr + 4);
        if kind > IPVK_LAST return d, false;
        hsize := (8 + nsites + 7) & ~cast(u64) 7;   // getValueProfRecordHeaderSize
        nvd: u64 = 0;
        for s: 0..cast(s64) nsites - 1 nvd += cast(u64) r.data[cast(s64) (vr + 8) + s];
        next := vr + hsize + nvd * 16;
        if next - d > total return d, false;
        // ValueProfRecord::deserializeTo: reserveSites, one addValueData per site (no symtab: values unchanged)
        vd := vr + hsize;
        sites := *rec.sites[kind];
        for s: 0..cast(s64) nsites - 1 {
            cnt := cast(s64) r.data[cast(s64) (vr + 8) + s];
            arr := NewArray(cnt, Vp_Data,, temp);
            for k: 0..cnt - 1 {
                arr[k].value = ipr_rd64(r, vd);
                arr[k].count = ipr_rd64(r, vd + 8);
                vd += 16;
            }
            array_add(sites, arr);
        }
        vr = next;
    }
    return d + total, true;
}

// InstrProfReaderIndex::getRecords(FuncName) through the remapper
ipr_get_records_raw :: (r: *Ipr_Reader, name: string) -> ([..] Ipr_Record, Ipr_Error) {
    found, d, n := ipr_find(r, name);
    if !found { e: [..] Ipr_Record; return e, .UNKNOWN_FUNCTION; }
    recs := ipr_read_data(r, name, d, n);
    if recs.count == 0 return recs, .MALFORMED;   // "profile data is empty"
    return recs, .SUCCESS;
}

// InstrProfReaderItaniumRemapper::extractName
ipr_extract_name :: (name: string) -> string {
    rest := name;
    while true {
        first := rest;
        second := "";
        found := false;
        for i: 0..rest.count - 1 if rest[i] == #char ";" {
            first = slice(rest, 0, i);
            second = slice(rest, i + 1, rest.count - i - 1);
            found = true;
            break;
        }
        if begins_with(first, "_Z") return first;
        if !found || second.count == 0 return name;
        rest = second;
    }
    return name;
}

// InstrProfReaderItaniumRemapper::populateRemappings (SymbolRemappingReader::read, then every key of the table)
ipr_populate_remappings :: (r: *Ipr_Reader, remap_file: string) -> string {
    err, line := symbol_remapping_read(remap_file);
    if err.count return ifx line > 0 then tprint("%:%: %", remap_file, line, err) else err;
    for name: ipr_keys(r) {
        real := ipr_extract_name(name);
        key := ic_key(*ic_canon, real, true);
        if key == 0 continue;
        if !table_contains(*r.mapped_names, key) table_set(*r.mapped_names, key, copy_string(real));
    }
    r.remapper_present = true;
    return "";
}

ipr_get_records :: (r: *Ipr_Reader, func_name_in: string) -> ([..] Ipr_Record, Ipr_Error) {
    func_name := func_name_in;
    if r.remapper_present {
        real := ipr_extract_name(func_name);
        key := ic_key(*ic_canon, real, false);
        if key != 0 {
            found, remapped := table_find(*r.mapped_names, key);
            if found && remapped.count {
                if real.data == func_name.data && real.count == func_name.count func_name = remapped;
                else {
                    // rebuild the name around the remapped mangled part
                    pre := cast(s64) (real.data - func_name.data);
                    recon := tconcat(slice(func_name, 0, pre), remapped, slice(func_name, pre + real.count, func_name.count - pre - real.count));
                    recs, e := ipr_get_records_raw(r, recon);
                    if e == .SUCCESS || e != .UNKNOWN_FUNCTION return recs, e;
                }
            }
        }
    }
    recs, e := ipr_get_records_raw(r, func_name);
    return recs, e;
}

// IndexedInstrProfReader::getInstrProfRecord(FuncName, FuncHash, DeprecatedFuncName, &MismatchedFuncSum)
ipr_get_instr_prof_record :: (r: *Ipr_Reader, func_name: string, func_hash: u64, deprecated_name: string) -> (Ipr_Record, Ipr_Error, u64) {
    none: Ipr_Record;
    recs, e := ipr_get_records(r, func_name);
    if e != .SUCCESS {
        if e != .UNKNOWN_FUNCTION return none, e, 0;
        recs, e = ipr_get_records(r, deprecated_name);
        if e != .SUCCESS return none, e, 0;
    }
    cs_bit_match := false;
    func_sum: u64 = 0;
    get_func_sum :: (counts: [] u64) -> u64 {
        sum: u64 = 0;
        for c: counts {
            if c == 0xFFFF_FFFF_FFFF_FFFF continue;
            if 0xFFFF_FFFF_FFFF_FFFF - c <= sum return 0xFFFF_FFFF_FFFF_FFFF;
            sum += c;
        }
        return sum;
    }
    for recs {
        if it.hash == func_hash return it, .SUCCESS, 0;
        if ((it.hash >> 60) & 1) == ((func_hash >> 60) & 1) {
            cs_bit_match = true;
            func_sum = max(func_sum, get_func_sum(it.counts));
        }
    }
    if cs_bit_match return none, .HASH_MISMATCH, func_sum;
    return none, .UNKNOWN_FUNCTION, 0;
}

// InstrProfRecord::getCountPseudoKind
IPR_NOT_PSEUDO :: 0; IPR_PSEUDO_HOT :: 1; IPR_PSEUDO_WARM :: 2;
ipr_count_pseudo_kind :: (rec: *Ipr_Record) -> int {
    first := rec.counts[0];
    if first == 0xFFFF_FFFF_FFFF_FFFF return IPR_PSEUDO_HOT;   // HotFunctionVal = -1
    if first == 0xFFFF_FFFF_FFFF_FFFE return IPR_PSEUDO_WARM;  // WarmFunctionVal = -2
    return IPR_NOT_PSEUDO;
}
// InstrProfRecord::isBlockUniform
ipr_is_block_uniform :: (rec: *Ipr_Record, idx: u64) -> bool {
    if rec.uniformity.count == 0 return true;
    if idx / 8 >= cast(u64) rec.uniformity.count return true;
    return ((rec.uniformity[cast(s64) (idx / 8)] >> cast(u8) (idx % 8)) & 1) != 0;
}

file_readable :: (path: string) -> bool {
    _, ok := read_entire_file(path, log_errors = false);
    return ok;
}
