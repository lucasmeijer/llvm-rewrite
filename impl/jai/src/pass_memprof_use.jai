// MemProf profile use (`memprof-use<profile-filename=...>`, MemProfUsePass; -memory-profile-file in the default
// pipelines): matches the allocation contexts and call sites of the indexed profile's MemProf records
// (memprof_reader.jai) to calls through their inlined debug locations and attaches !memprof / !callsite metadata,
// "memprof" attributes and indirect-call value profiles. Ported from llvm/lib/Transforms/Instrumentation/
// MemProfUse.cpp (MemProfUsePass::run, readMemprof, handleAllocSite, handleCallSite, addVPMetadata,
// dumpInlineCallStack, extractCallsFromIR, computeUndriftMap, undriftMemProfRecord, annotateGlobalVariables),
// llvm/lib/ProfileData/MemProfCommon.cpp (getAllocType, computeFullStackId) and
// llvm/include/llvm/Transforms/Utils/LongestCommonSequence.h. The CallStackTrie is memory_profile_info.jai; the
// stack ids are BLAKE3 hashes (blake3.jai). Data access profiles (static data section prefixes) fail loudly.

memprof_use_cl: struct {
    match_hot_cold_new := false;           // -memprof-match-hot-cold-new
    print_match_info := false;             // -memprof-print-match-info
    print_matched_alloc_stack := false;    // -memprof-print-matched-alloc-stack
    print_function_guids := false;         // -memprof-print-function-guids
    salvage_stale_profile := false;        // -memprof-salvage-stale-profile
    attach_callee_guids := true;           // -memprof-attach-calleeguids
    min_matched_cold_byte_percent: u64 = 100;   // -memprof-matching-cold-threshold
    annotate_static_data_prefix := false;  // -memprof-annotate-static-data-prefix
    // MemProfCommon.cpp
    lifetime_access_density_cold_threshold: float32 = 0.05;   // -memprof-lifetime-access-density-cold-threshold
    ave_lifetime_cold_threshold: u32 = 200;                    // -memprof-ave-lifetime-cold-threshold
    min_ave_lifetime_access_density_hot_threshold: u32 = 1000; // -memprof-min-ave-lifetime-access-density-hot-threshold
    use_hot_hints := false;                                    // -memprof-use-hot-hints
};

memprof_use_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    o := *memprof_use_cl;
    if name == {
        case "memprof-match-hot-cold-new"; o.match_hot_cold_new = smisc_bool(name, value, has_value);
        case "memprof-print-match-info"; o.print_match_info = smisc_bool(name, value, has_value);
        case "memprof-print-matched-alloc-stack"; o.print_matched_alloc_stack = smisc_bool(name, value, has_value);
        case "memprof-print-function-guids"; o.print_function_guids = smisc_bool(name, value, has_value);
        case "memprof-salvage-stale-profile"; o.salvage_stale_profile = smisc_bool(name, value, has_value);
        case "memprof-attach-calleeguids"; o.attach_callee_guids = smisc_bool(name, value, has_value);
        case "memprof-matching-cold-threshold"; o.min_matched_cold_byte_percent = cast(u64) smisc_int(name, value, has_value);
        case "memprof-annotate-static-data-prefix"; o.annotate_static_data_prefix = smisc_bool(name, value, has_value);
        case "memprof-lifetime-access-density-cold-threshold";
            v, ok := string_to_float(prof_str(name, value, has_value));
            if !ok fatal("invalid value '%' for -%", value, name);
            o.lifetime_access_density_cold_threshold = v;
        case "memprof-ave-lifetime-cold-threshold"; o.ave_lifetime_cold_threshold = cast(u32) smisc_int(name, value, has_value);
        case "memprof-min-ave-lifetime-access-density-hot-threshold"; o.min_ave_lifetime_access_density_hot_threshold = cast(u32) smisc_int(name, value, has_value);
        case "memprof-use-hot-hints"; o.use_hot_hints = smisc_bool(name, value, has_value);
        case "memprof-annotate-string-literal-section-prefix";
            if smisc_bool(name, value, has_value) fatal("unsupported option '-%' (data access profiles are not ported)", name);
        case; return false;
    }
    return true;
}
memprof_use_takes_value :: (n: string) -> bool {
    for string.["memprof-matching-cold-threshold", "memprof-lifetime-access-density-cold-threshold",
                "memprof-ave-lifetime-cold-threshold", "memprof-min-ave-lifetime-access-density-hot-threshold"] if n == it return true;
    return false;
}

memprof_use_file_of :: (node: *Pass_Node) -> string {
    if begins_with(node.name, "memprof-use<") {
        p := slice(node.name, 12, node.name.count - 13);
        file := "";
        for part: split(p, ";") {
            if begins_with(part, "profile-filename=") file = slice(part, 17, part.count - 17);
            else if part.count pipeline_error("invalid MemProfUse pass parameter '%'", part);
        }
        return file;
    }
    return node.sp_file;
}

// getAllocType(TotalLifetimeAccessDensity, AllocCount, TotalLifetime) (float arithmetic as in LLVM)
memprof_alloc_type :: (density: u64, count: u64, lifetime: u64) -> u8 {
    o := *memprof_use_cl;
    if (cast(float32) density) / cast(float32) count / 100.0 < o.lifetime_access_density_cold_threshold &&
       (cast(float32) lifetime) / cast(float32) count >= cast(float32) (o.ave_lifetime_cold_threshold * 1000)
        return MPI_COLD;
    if o.use_hot_hints && (cast(float32) density) / cast(float32) count / 100.0 > cast(float32) o.min_ave_lifetime_access_density_hot_threshold
        return MPI_HOT;
    return MPI_NOT_COLD;
}
mp_alloc_info_type :: (a: *Mp_Alloc) -> u8 {
    return memprof_alloc_type(a.info.vals[MP_META_TOTAL_LIFETIME_ACCESS_DENSITY], a.info.vals[MP_META_ALLOC_COUNT], a.info.vals[MP_META_TOTAL_LIFETIME]);
}

// computeStackId(Function, LineOffset, Column): BLAKE3 of the little-endian fields, truncated to 8 bytes
mp_stack_id :: (function: u64, line_offset: u32, column: u32) -> u64 {
    b: [16] u8;
    for 0..7 b[it] = cast(u8) ((function >> (8 * cast(u64) it)) & 0xff);
    for 0..3 b[8 + it] = cast(u8) ((line_offset >> (8 * cast(u32) it)) & 0xff);
    for 0..3 b[12 + it] = cast(u8) ((column >> (8 * cast(u32) it)) & 0xff);
    return blake3_u64(b);
}
mp_frame_stack_id :: (f: Mp_Frame) -> u64 { return mp_stack_id(f.function, f.line_offset, f.column); }
// computeFullStackId
mp_full_stack_id :: (frames: [] Mp_Frame) -> u64 {
    b := NewArray(frames.count * 16, u8,, temp);
    for f, k: frames {
        for 0..7 b[k * 16 + it] = cast(u8) ((f.function >> (8 * cast(u64) it)) & 0xff);
        for 0..3 b[k * 16 + 8 + it] = cast(u8) ((f.line_offset >> (8 * cast(u32) it)) & 0xff);
        for 0..3 b[k * 16 + 12 + it] = cast(u8) ((f.column >> (8 * cast(u32) it)) & 0xff);
    }
    return blake3_u64(b);
}

// stackFrameIncludesInlinedCallStack
mp_stack_includes :: (profile: [] Mp_Frame, inlined: [] u64) -> bool {
    if profile.count < inlined.count return false;
    for inlined if mp_frame_stack_id(profile[it_index]) != it return false;
    return true;
}

// isAllocationWithHotColdVariant
mp_is_allocation_with_hot_cold_variant :: (callee: Value_Id) -> bool {
    if callee == NONE return false;
    ok, lf := tli_lookup_fn(callee);
    if !ok || !tli_func_has(tli_for(callee), lf) return false;
    if lf == {
        case .Znwm; #through; case .ZnwmRKSt9nothrow_t; #through; case .ZnwmSt11align_val_t; #through;
        case .ZnwmSt11align_val_tRKSt9nothrow_t; #through; case .Znam; #through; case .ZnamRKSt9nothrow_t; #through;
        case .ZnamSt11align_val_t; #through; case .ZnamSt11align_val_tRKSt9nothrow_t; #through;
        case .size_returning_new; #through; case .size_returning_new_aligned;
            return true;
        case .Znwm12__hot_cold_t; #through; case .ZnwmRKSt9nothrow_t12__hot_cold_t; #through;
        case .ZnwmSt11align_val_t12__hot_cold_t; #through; case .ZnwmSt11align_val_tRKSt9nothrow_t12__hot_cold_t; #through;
        case .Znam12__hot_cold_t; #through; case .ZnamRKSt9nothrow_t12__hot_cold_t; #through;
        case .ZnamSt11align_val_t12__hot_cold_t; #through; case .ZnamSt11align_val_tRKSt9nothrow_t12__hot_cold_t; #through;
        case .size_returning_new_hot_cold; #through; case .size_returning_new_aligned_hot_cold;
            return memprof_use_cl.match_hot_cold_new;
    }
    return false;
}

// the GetOffset lambda: (line - subprogram line) & 0xffff
mp_dil_offset :: (dil: Md_Id) -> u32 { return sp_offset(dil); }
// DIL->getScope()->getSubprogram(): its linkage name, else its name
mp_dil_name :: (dil: Md_Id) -> string { return sp_dil_subprogram_linkage_name(dil); }
// memprof::getGUID: the GUID of getCanonicalFnName(name) (the "selected" suffixes)
mp_get_guid :: (name: string) -> u64 { return md5_hash_u64(sp_canonical_fn_name(name)); }

// AllocMatchInfo
Mp_Alloc_Match :: struct { full_stack_id: u64; total_size: u64; alloc_type: u8; frames_set: [..] u64; call_stack: [] Mp_Frame; }

Memprof_Use_State :: struct {
    reader: *Ipr_Reader;
    max_cold_size: u64;
    alloc_matches: [..] Mp_Alloc_Match;       // std::map<uint64_t, AllocMatchInfo> (sorted when printed)
    matched_call_sites: [..] [] u64;          // std::set<std::vector<uint64_t>>
    seen_stacks: Table(string, bool);
    seen_frames: Table(u64, bool);
    undrift_of: Table(u64, s64);              // caller GUID -> index in undrift_maps
    undrift_maps: [..] Table(u64, Line_Loc);  // loc_hash(profile loc) -> IR loc (UndriftMaps' LocToLocMap)
}
mu: Memprof_Use_State;

mu_alloc_match :: (id: u64) -> *Mp_Alloc_Match, bool {
    for * mu.alloc_matches if it.full_stack_id == id return it, false;
    m: Mp_Alloc_Match; m.full_stack_id = id; m.frames_set.allocator = temp;
    array_add(*mu.alloc_matches, m);
    return *mu.alloc_matches[mu.alloc_matches.count - 1], true;
}

// the iteration order of a DenseMap<uint64_t, ...> built by inserting `keys` in order (LLVM 23: linear probing,
// mix() hash, growth at 3/4 to max(64, 2 * NumBuckets)); returns the indexes of the first insertion of each key
densemap_u64_order :: (keys: [] u64) -> [..] s64 {
    buckets: [..] s64; buckets.allocator = temp;
    hash :: (k: u64) -> u64 { x := k * 0xbf58476d1ce4e5b9; x ^= x >> 31; return x & 0xFFFF_FFFF; }
    place :: (b: *[..] s64, keys: [] u64, e: s64) {
        mask := cast(u64) (b.count - 1);
        i := hash(keys[e]) & mask;
        while b.*[i] >= 0 i = (i + 1) & mask;
        b.*[i] = e;
    }
    entries: [..] s64; entries.allocator = temp;
    for k, e: keys {
        if buckets.count {
            mask := cast(u64) (buckets.count - 1);
            i := hash(k) & mask;
            found := false;
            while buckets[i] >= 0 { if keys[buckets[i]] == k { found = true; break; } i = (i + 1) & mask; }
            if found continue;
        }
        if (entries.count + 1) * 4 >= buckets.count * 3 {
            nb := max(64, buckets.count * 2);
            buckets.count = 0;
            for 0..nb - 1 array_add(*buckets, -1);
            for entries place(*buckets, keys, it);
        }
        array_add(*entries, e);
        place(*buckets, keys, e);
    }
    r: [..] s64; r.allocator = temp;
    for buckets if it >= 0 array_add(*r, it);
    return r;
}

// handleAllocSite
mu_handle_alloc_site :: (ci: Value_Id, inlined: [] u64, alloc_infos: [] *Mp_Alloc) {
    // UniqueFullContextIdAllocInfo: keep the larger context (or the non-cold one of equal size) per full stack id
    ids: [..] u64; ids.allocator = temp;
    chosen: [..] *Mp_Alloc; chosen.allocator = temp;
    for ai: alloc_infos {
        id := mp_full_stack_id(ai.call_stack);
        k := -1;
        for ids if it == id { k = it_index; break; }
        if k < 0 { array_add(*ids, id); array_add(*chosen, ai); continue; }
        cur := chosen[k].info.vals[MP_META_TOTAL_SIZE];
        new := ai.info.vals[MP_META_TOTAL_SIZE];
        if cur > new || (cur == new && mp_alloc_info_type(ai) != MPI_NOT_COLD) continue;
        chosen[k] = ai;
    }
    trie: Mpi_Trie;
    trie.nodes.allocator = temp;
    trie.ore = true;
    trie.max_cold_size = mu.max_cold_size;
    total: u64 = 0; total_cold: u64 = 0;
    for e: densemap_u64_order(ids) {
        id := ids[e];
        ai := chosen[e];
        if !mp_stack_includes(ai.call_stack, inlined) continue;
        // addCallStack
        stack_ids := NewArray(ai.call_stack.count, u64,, temp);
        for ai.call_stack stack_ids[it_index] = mp_frame_stack_id(it);
        at := mp_alloc_info_type(ai);
        sizes: [..] Mpi_Ctx_Size; sizes.allocator = temp;
        size := ai.info.vals[MP_META_TOTAL_SIZE];
        if mpi_record_context_size_info_for_analysis() array_add(*sizes, .{id, size, 0});
        mpi_add_call_stack_ids(*trie, at, stack_ids, sizes);
        total += size;
        if at == MPI_COLD total_cold += size;
        if memprof_use_cl.print_match_info {
            m, inserted := mu_alloc_match(id);
            if inserted { m.total_size = size; m.alloc_type = at; }
            if !array_find(m.frames_set, cast(u64) inlined.count) array_add(*m.frames_set, cast(u64) inlined.count);
            if inserted && memprof_use_cl.print_matched_alloc_stack m.call_stack = ai.call_stack;
        }
        if remarks_passed_enabled("memprof") {
            r := rem_at_inst(.PASSED, "memprof", "MemProfUse", ci);
            rem_nv_value(*r, "AllocationCall", ci);
            rem_add(*r, " in function ");
            rem_nv_value(*r, "Caller", inst_fn(ci));
            rem_add(*r, " matched alloc context with alloc type ");
            rem_nv(*r, "Attribute", mpi_alloc_type_string(at));
            rem_add(*r, " total size ");
            rem_nv(*r, "Size", tprint("%", size));
            rem_add(*r, " full context id ");
            rem_nv(*r, "Context", tprint("%", id));
            rem_add(*r, " frame count ");
            rem_nv(*r, "Frames", tprint("%", inlined.count));
            rem_emit(*r);
        }
    }
    p := memprof_use_cl.min_matched_cold_byte_percent;
    if total_cold < total && p < 100 && total_cold * 100 >= p * total {
        mpi_add_single_alloc_type_attribute(*trie, ci, MPI_COLD, "dominant");
        return;
    }
    if trie.alloc >= 0 {
        if mpi_build_and_attach_mib_metadata(*trie, ci)
            set_metadata(ci, md_fixed("callsite"), mpi_build_callstack_metadata(inlined));
    }
}

// handleCallSite
Mp_Call_Site_Entry :: struct { frames: [] Mp_Frame; callee_guids: [] u64; }
mu_handle_call_site :: (i: Value_Id, called: Value_Id, inlined: [] u64, entries: [] Mp_Call_Site_Entry) {
    callee_guids: [..] u64; callee_guids.allocator = temp;   // SetVector
    md_added := false;
    for e: entries {
        if !mp_stack_includes(e.frames, inlined) continue;
        if !md_added {
            set_metadata(i, md_fixed("callsite"), mpi_build_callstack_metadata(inlined));
            if memprof_use_cl.print_match_info {
                dup := false;
                for s: mu.matched_call_sites {
                    if s.count != inlined.count continue;
                    same := true;
                    for s if it != inlined[it_index] { same = false; break; }
                    if same { dup = true; break; }
                }
                if !dup {
                    c := NewArray(inlined.count, u64,, temp);
                    for inlined c[it_index] = it;
                    array_add(*mu.matched_call_sites, c);
                }
            }
            if remarks_passed_enabled("memprof") {
                r := rem_at_inst(.PASSED, "memprof", "MemProfUse", i);
                rem_nv_value(*r, "CallSite", i);
                rem_add(*r, " in function ");
                rem_nv_value(*r, "Caller", inst_fn(i));
                rem_add(*r, " matched callsite with frame count ");
                rem_nv(*r, "Frames", tprint("%", inlined.count));
                rem_add(*r, " and stack ids");
                for inlined { rem_add(*r, " "); rem_nv(*r, "StackId", tprint("%", it)); }
                rem_emit(*r);
            }
            if called != NONE break;
            md_added = true;
        }
        for g: e.callee_guids if !array_find(callee_guids, g) array_add(*callee_guids, g);
    }
    mu_add_vp_metadata(i, callee_guids);
}

// addVPMetadata
mu_add_vp_metadata :: (i: Value_Id, guids: [] u64) {
    if !memprof_use_cl.attach_callee_guids || guids.count == 0 return;
    vds: [..] Vp_Data; vds.allocator = temp;
    total: u64 = 0;
    if get_metadata(i, md_fixed("prof")) != NONE {
        got, _, t := vp_get_value_prof_data(i, IPVK_INDIRECT_CALL_TARGET, 0xFFFF_FFFF, false);
        for got array_add(*vds, it);
        total = t;
    }
    original := vds.count;
    existing: [..] u64; existing.allocator = temp;
    for vds if !array_find(existing, it.value) array_add(*existing, it.value);
    for g: guids {
        if array_find(existing, g) continue;
        array_add(*existing, g);
        array_add(*vds, .{g, 1});
        total += 1;
    }
    if vds.count == original return;
    set_metadata(i, md_fixed("prof"), NONE);
    vp_annotate_value_site(i, vds, total, IPVK_INDIRECT_CALL_TARGET, cast(u32) vds.count);
}

// dumpInlineCallStack (analysis remarks with -pass-remarks-analysis=memprof)
mu_dump_inline_call_stack :: (i: Value_Id, has_columns: bool) {
    sb: String_Builder; sb.allocator = temp;
    first := true;
    dil := get_metadata(i, 0);
    while dil != NONE {
        name := mp_dil_name(dil);
        guid := md5_hash_u64(name);
        col := ifx has_columns then cast(u32) diloc_col(dil) else 0;
        id := mp_stack_id(guid, mp_dil_offset(dil), col);
        if !table_contains(*mu.seen_frames, id) {
            table_set(*mu.seen_frames, id, true);
            r := rem_at_inst(.ANALYSIS, "memprof", "MemProfUse", i);
            rem_add(*r, tprint("frame: % %:%:%", id, name, mp_dil_offset(dil), col));
            rem_emit(*r);
        }
        if first first = false; else append(*sb, ",");
        print_to_builder(*sb, "%", id);
        dil = diloc_inlined_at(dil);
    }
    stack := builder_to_string(*sb,, allocator = temp);
    if !table_contains(*mu.seen_stacks, stack) {
        table_set(*mu.seen_stacks, copy_string(stack,, temp), true);
        r := rem_at_inst(.ANALYSIS, "memprof", "MemProfUse", i);
        rem_add(*r, tprint("inline call stack: %", stack));
        rem_emit(*r);
    }
}

// undriftMemProfRecord
mu_undrift_stack :: (frames: [] Mp_Frame) {
    for * f: frames {
        fm, mi := table_find(*mu.undrift_of, f.function);
        if !fm continue;
        found, nl := table_find(*mu.undrift_maps[mi], loc_hash(.{f.line_offset, f.column}));
        if !found continue;
        f.line_offset = nl.line;
        f.column = nl.disc;
    }
}

// readMemprof
mu_read_memprof :: (f: Value_Id) {
    name := vname(f);
    guid := md5_hash_u64(name);
    if memprof_use_cl.print_function_guids print_to_stderr("MemProf: Function GUID % is %\n", guid, name);
    rec, e, msg := mp_get_record(mu.reader, guid);
    if e != .SUCCESS {
        skip := false;
        if e == .UNKNOWN_FUNCTION skip = !pgo_use_cl.warn_missing;
        else if e == .HASH_MISMATCH skip = pgo_use_cl.no_warn_mismatch || (pgo_use_cl.no_warn_mismatch_comdat_weak && (glob(f).comdat >= 0 || glob(f).linkage == .AVAILABLE_EXTERNALLY));
        if skip return;
        pgo_diag_warning(ir.module_id, tprint("% % Hash = %", ipr_error_string(e, msg), name, guid));
        return;
    }
    if memprof_use_cl.salvage_stale_profile {
        for rec.alloc_sites mu_undrift_stack(it.call_stack);
        for rec.call_sites mu_undrift_stack(it.frames);
    }
    has_columns := false;
    // LocHashToAllocInfo (std::map of std::set by address = record order) and LocHashToCallSites
    Alloc_Bucket :: struct { id: u64; infos: [..] *Mp_Alloc; }
    Site_Bucket :: struct { id: u64; entries: [..] Mp_Call_Site_Entry; }
    alloc_map: [..] Alloc_Bucket; alloc_map.allocator = temp;
    site_map: [..] Site_Bucket; site_map.allocator = temp;
    for * ai: rec.alloc_sites {
        id := mp_frame_stack_id(ai.call_stack[0]);
        b: *Alloc_Bucket;
        for * alloc_map if it.id == id { b = it; break; }
        if !b { nb: Alloc_Bucket; nb.id = id; nb.infos.allocator = temp; array_add(*alloc_map, nb); b = *alloc_map[alloc_map.count - 1]; }
        array_add(*b.infos, ai);
        if ai.call_stack[0].column has_columns = true;
    }
    for cs: rec.call_sites {
        idx := 0;
        for sf: cs.frames {
            id := mp_frame_stack_id(sf);
            slice_frames := array_view(cs.frames, idx, cs.frames.count - idx);
            idx += 1;
            guids: [] u64;
            if idx == 1 guids = cs.callee_guids;
            else { g := NewArray(1, u64,, temp); g[0] = cs.frames[idx - 2].function; guids = g; }
            b: *Site_Bucket;
            for * site_map if it.id == id { b = it; break; }
            if !b { nb: Site_Bucket; nb.id = id; nb.entries.allocator = temp; array_add(*site_map, nb); b = *site_map[site_map.count - 1]; }
            array_add(*b.entries, .{slice_frames, guids});
            if sf.column has_columns = true;
            if sf.function == guid break;
        }
    }
    extra_analysis := rem_stderr_any_enabled("memprof") || remark_yaml.active;
    for bb: fn_blocks(f) for i: block_insts(bb) {
        if is_debug_or_pseudo_inst(i) continue;
        if !is_call_base(i) continue;
        called := call_called_function(i);
        if called != NONE && glob(called).intrinsic continue;
        if extra_analysis mu_dump_inline_call_stack(i, has_columns);
        inlined: [..] u64; inlined.allocator = temp;
        leaf_found := false;
        alloc_b: *Alloc_Bucket;
        site_b: *Site_Bucket;
        dil := get_metadata(i, 0);
        while dil != NONE {
            callee_guid := md5_hash_u64(mp_dil_name(dil));
            id := mp_stack_id(callee_guid, mp_dil_offset(dil), ifx has_columns then cast(u32) diloc_col(dil) else 0);
            if !leaf_found {
                alloc_b = null; site_b = null;
                for * alloc_map if it.id == id { alloc_b = it; break; }
                for * site_map if it.id == id { site_b = it; break; }
                if alloc_b || site_b leaf_found = true;
            }
            if leaf_found array_add(*inlined, id);
            dil = diloc_inlined_at(dil);
        }
        if !leaf_found continue;
        if alloc_b && mp_is_allocation_with_hot_cold_variant(called) mu_handle_alloc_site(i, inlined, alloc_b.infos);
        else if site_b mu_handle_call_site(i, called, inlined, site_b.entries);
    }
}

// extractCallsFromIR
mu_extract_calls_from_ir :: (from_profile: *Table(u64, [..] Mp_Call_Edge)) -> Table(u64, [..] Mp_Call_Edge) {
    calls: Table(u64, [..] Mp_Call_Edge); calls.allocator = temp;
    for f: ir.m_functions {
        if is_declaration(f) continue;
        for bb: fn_blocks(f) for i: block_insts(bb) {
            if !is_call_base(i) || call_iid(i) != NOT_INTRINSIC continue;
            called := call_called_function(i);
            if called == NONE || glob(called).intrinsic continue;
            callee_name := vname(called);
            is_alloc := mp_is_allocation_with_hot_cold_variant(called);
            is_leaf := true;
            dil := get_metadata(i, 0);
            while dil != NONE {
                caller_name := sp_dil_subprogram_linkage_name(dil);
                caller_guid := mp_get_guid(caller_name);
                callee_guid := mp_get_guid(callee_name);
                if is_alloc {
                    if is_leaf callee_guid = 0;
                    else if !table_contains(from_profile, callee_guid) callee_guid = 0;
                    else is_alloc = false;
                }
                l := table_find_pointer(*calls, caller_guid);
                if !l { x: [..] Mp_Call_Edge; x.allocator = temp; l = table_add(*calls, caller_guid, x); }
                array_add(l, .{.{mp_dil_offset(dil), cast(u32) diloc_col(dil)}, callee_guid});
                callee_name = caller_name;
                is_leaf = false;
                dil = diloc_inlined_at(dil);
            }
        }
    }
    cp := *calls;   // (`for * l: calls` on a local Table hangs the Jai compiler)
    for * l: cp.* mp_sort_unique_edges(l);
    return calls;
}

// longestCommonSequence over (location, GUID) anchors, matching equal GUIDs; Matchings.try_emplace
mu_longest_common_sequence :: (l1: [] Mp_Call_Edge, l2: [] Mp_Call_Edge, out: *Table(u64, Line_Loc)) {
    size1 := cast(s32) l1.count; size2 := cast(s32) l2.count;
    max_depth := size1 + size2;
    if max_depth == 0 return;
    idx :: (i: s32) -> s64 #expand { return cast(s64) (i + max_depth); }
    v := NewArray(2 * max_depth + 1, s32,, allocator = temp);
    for * v it.* = -1;
    v[idx(1)] = 0;
    trace: [..] [] s32; trace.allocator = temp;
    for depth: 0..max_depth {
        snap := NewArray(v.count, s32,, allocator = temp);
        for v snap[it_index] = it;
        array_add(*trace, snap);
        k := -depth;
        while k <= depth {
            x: s32 = 0;
            if k == -depth || (k != depth && v[idx(k - 1)] < v[idx(k + 1)]) x = v[idx(k + 1)];
            else x = v[idx(k - 1)] + 1;
            y := x - k;
            while x < size1 && y < size2 && l1[x].guid == l2[y].guid { x += 1; y += 1; }
            v[idx(k)] = x;
            if x >= size1 && y >= size2 {
                bx := size1; by := size2;
                d := cast(s32) trace.count - 1;
                while bx > 0 || by > 0 {
                    p := trace[d];
                    kk := bx - by;
                    prev_k: s32;
                    if kk == -d || (kk != d && p[idx(kk - 1)] < p[idx(kk + 1)]) prev_k = kk + 1;
                    else prev_k = kk - 1;
                    prev_x := p[idx(prev_k)];
                    prev_y := prev_x - prev_k;
                    while bx > prev_x && by > prev_y {
                        bx -= 1; by -= 1;
                        h := loc_hash(l1[bx].loc);
                        if !table_contains(out, h) table_set(out, h, l2[by].loc);
                    }
                    if d == 0 break;
                    bx = prev_x; by = prev_y;
                    d -= 1;
                }
                return;
            }
            k += 2;
        }
    }
}

// computeUndriftMap
mu_compute_undrift_map :: () {
    from_profile: Table(u64, [..] Mp_Call_Edge); from_profile.allocator = temp;
    mp_caller_callee_pairs(mu.reader, *from_profile);
    from_ir := mu_extract_calls_from_ir(*from_profile);
    for ir_anchors, caller: from_ir {
        prof := table_find_pointer(*from_profile, caller);
        if !prof continue;
        m: Table(u64, Line_Loc); m.allocator = temp;
        mu_longest_common_sequence(prof.*, ir_anchors, *m);
        array_add(*mu.undrift_maps, m);
        table_set(*mu.undrift_of, caller, mu.undrift_maps.count - 1);
    }
}

memprof_use_reader: Ipr_Reader;

// MemProfUsePass::run
memprof_use_run :: (file: string) -> Preserved {
    if ir.m_functions.count == 0 && ir.m_globals.count == 0 return PRESERVE_ALL;
    r := *memprof_use_reader;
    err := ipr_open(r, file, "");
    if err.count { pgo_diag_error(file, err); return PRESERVE_ALL; }
    if !ipr_has_memory_profile(r) { pgo_diag_error(file, "Not a memory profile"); return PRESERVE_ALL; }
    changed := false;
    // annotateGlobalVariables
    if memprof_use_cl.annotate_static_data_prefix && ir.m_globals.count {
        // no data access profile in this reader (version-4 profiles with one fail loudly in memprof_reader.jai)
        san_add_module_flag_int(2, "EnableDataAccessProf", 0);
    }
    if ir.m_functions.count == 0 return ifx changed then PRESERVE_NONE else PRESERVE_ALL;
    mu = .{};
    mu.reader = r;
    mu.alloc_matches.allocator = temp; mu.matched_call_sites.allocator = temp;
    mu.seen_stacks.allocator = temp; mu.seen_frames.allocator = temp; mu.undrift_of.allocator = temp; mu.undrift_maps.allocator = temp;
    if memprof_use_cl.salvage_stale_profile mu_compute_undrift_map();
    if mp_reader.has_summary mu.max_cold_size = mp_reader.max_cold_total_size;
    for f: ir.m_functions {
        if is_declaration(f) continue;
        mu_read_memprof(f);
    }
    if memprof_use_cl.print_match_info {
        quick_sort(mu.alloc_matches, (a: Mp_Alloc_Match, b: Mp_Alloc_Match) -> s64 {
            if a.full_stack_id == b.full_stack_id return 0;
            return ifx a.full_stack_id < b.full_stack_id then -1 else 1;
        });
        for m: mu.alloc_matches {
            frames := m.frames_set;
            quick_sort(frames, (a: u64, b: u64) -> s64 { if a == b return 0; return ifx a < b then -1 else 1; });
            for fr: frames {
                sb: String_Builder; sb.allocator = temp;
                print_to_builder(*sb, "MemProf % context with id % has total profiled size % is matched with % frames", mpi_alloc_type_string(m.alloc_type), m.full_stack_id, m.total_size, fr);
                if memprof_use_cl.print_matched_alloc_stack {
                    append(*sb, " and call stack");
                    for m.call_stack print_to_builder(*sb, " %", mp_frame_stack_id(it));
                }
                append(*sb, "\n");
                write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
            }
        }
        // std::set<std::vector<uint64_t>>: lexicographic order
        sites := mu.matched_call_sites;
        quick_sort(sites, (a: [] u64, b: [] u64) -> s64 {
            n := min(a.count, b.count);
            for 0..n - 1 if a[it] != b[it] return ifx a[it] < b[it] then -1 else 1;
            if a.count == b.count return 0;
            return ifx a.count < b.count then -1 else 1;
        });
        for s: sites {
            sb: String_Builder; sb.allocator = temp;
            append(*sb, "MemProf callsite match for inline call stack");
            for s print_to_builder(*sb, " %", it);
            append(*sb, "\n");
            write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
        }
    }
    printer_note_ir_changed();
    return PRESERVE_NONE;
}
