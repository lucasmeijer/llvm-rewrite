// ItaniumManglingCanonicalizer (llvm/lib/ProfileData/ItaniumManglingCanonicalizer.cpp), SymbolRemappingReader
// (llvm/lib/ProfileData/SymbolRemappingReader.cpp) and SampleProfileReaderItaniumRemapper (applyRemapping,
// lookUpNameInProfile, create: llvm/lib/ProfileData/SampleProfReader.cpp), for -sample-profile-remapping-file.
//
// LLVM's CanonicalizingDemangler parses with a FoldingSet allocator: every node the parser makes is uniqued by its
// kind and constructor arguments (children by identity), and a node registered in an equivalence is replaced by its
// partner whenever it is made again (so the parser sees the partner, kind included). Here the demangler
// (demangle.jai) calls `ic_make` from dm_finish for every finished row while `p.canon` is set: the rows live in
// `Ic_Canon.nodes` across parses, a node's key is its kind and fields (children as row numbers), and a duplicate
// row is dropped again. A canonical key is a row number + 1 (0 = no node); a ForwardTemplateReference is never
// uniqued.

Ic_Canon :: struct {
    nodes: [..] Dmn;            // every node made with this canonicalizer
    table: Table(string, s32);  // FoldingSet: node key -> row
    remap: Table(s32, s32);     // Remappings
    create_new := true;         // CreateNewNodes
    most_recent: s32 = DM_NONE; // MostRecentlyCreated
    tracked: s32 = DM_NONE;     // TrackedNode
    tracked_used: bool;         // TrackedNodeIsUsed
}
ic_canon: Ic_Canon;

// the FoldingSetNodeID of a node: its kind and constructor arguments (the caches are derived from them)
ic_node_key :: (nd: *Dmn) -> string {
    sb: String_Builder; sb.allocator = temp;
    print_to_builder(*sb, "%|%:%|%:%|%|%|%|%|%|%|%|%|%|%|", cast(s64) nd.kind, nd.s1.count, nd.s1, nd.s2.count, nd.s2,
                     nd.a, nd.b, nd.c, nd.d, nd.quals, nd.refq, nd.num, nd.flag, nd.flag2, nd.prec);
    print_to_builder(*sb, "[%:", nd.list1.count);
    for nd.list1 print_to_builder(*sb, "%,", it);
    print_to_builder(*sb, "][%:", nd.list2.count);
    for nd.list2 print_to_builder(*sb, "%,", it);
    append(*sb, "]");
    return builder_to_string(*sb,, temp);
}

// CanonicalizerAllocator::makeNodeSimple for the finished last row `n`
ic_make :: (c: *Ic_Canon, p: *Dmp, n: s32) -> s32 {
    if n != cast(s32) p.nodes.count - 1 fatal("internal: demangle: a canonicalized node that is not the last row");
    nd := *p.nodes[n];
    if nd.kind == .FWD_TEMPLATE_REF {   // never uniqued: always a new node
        c.most_recent = n;
        return n;
    }
    key := ic_node_key(nd);
    found, existing := table_find(*c.table, key);
    if found {
        p.nodes.count -= 1;
        r := existing;
        fr, mapped := table_find(*c.remap, existing);
        if fr r = mapped;
        if r == c.tracked c.tracked_used = true;
        return r;
    }
    if !c.create_new { p.nodes.count -= 1; return DM_NONE; }
    table_set(*c.table, copy_string(key), n);
    c.most_recent = n;
    return n;
}

// a parser over the canonicalizer's node rows (Demangler::reset: MostRecentlyCreated is cleared)
ic_begin :: (c: *Ic_Canon, s: string) -> Dmp {
    p: Dmp;
    p.s = s;
    p.nodes = c.nodes;
    p.names.allocator = temp; p.subs.allocator = temp; p.outer.allocator = temp;
    p.lists.allocator = temp; p.tparams.allocator = temp; p.fwd_refs.allocator = temp;
    p.canon = c;
    c.most_recent = DM_NONE;
    return p;
}
ic_end :: (c: *Ic_Canon, p: *Dmp, s: string) {
    c.nodes = p.nodes;
}

// FragmentKind
IC_NAME :: 0; IC_TYPE :: 1; IC_ENCODING :: 2;
// EquivalenceError
IC_SUCCESS :: 0; IC_ALREADY_USED :: 1; IC_INVALID_FIRST :: 2; IC_INVALID_SECOND :: 3;

// ItaniumManglingCanonicalizer::addEquivalence
ic_add_equivalence :: (c: *Ic_Canon, kind: int, first: string, second: string) -> int {
    c.create_new = true;
    parse :: (c: *Ic_Canon, kind: int, s: string) -> s32, bool {
        p := ic_begin(c, s);
        n := DM_NONE;
        if kind == IC_NAME {
            if s.count == 2 && dm_consume_str(*p, "St") n = dm_name_node(*p, "std");
            else if begins_with(s, "S") n = dm_parse_type(*p);
            else n = dm_parse_name(*p, null);
        } else if kind == IC_TYPE n = dm_parse_type(*p);
        else n = dm_parse_encoding(*p, true);
        if dm_num_left(*p) != 0 n = DM_NONE;
        ic_end(c, *p, s);
        return n, n != DM_NONE && c.most_recent == n;
    }
    first_node, first_new := parse(c, kind, first);
    if first_node == DM_NONE return IC_INVALID_FIRST;
    c.tracked = first_node;
    c.tracked_used = false;
    second_node, second_new := parse(c, kind, second);
    if second_node == DM_NONE return IC_INVALID_SECOND;
    if first_node == second_node return IC_SUCCESS;
    if first_new && !c.tracked_used table_set(*c.remap, first_node, second_node);
    else if second_new table_set(*c.remap, second_node, first_node);
    else return IC_ALREADY_USED;
    return IC_SUCCESS;
}

// parseMaybeMangledName: canonicalize (create) / lookup (no new nodes); 0 = no key
ic_key :: (c: *Ic_Canon, mangling: string, create: bool) -> s32 {
    c.create_new = create;
    p := ic_begin(c, mangling);
    n: s32;
    if begins_with(mangling, "_Z") || begins_with(mangling, "__Z") || begins_with(mangling, "___Z") || begins_with(mangling, "____Z")
        n = dm_parse(*p);
    else n = dm_name_node(*p, mangling);
    ic_end(c, *p, mangling);
    return n + 1;
}

// ---------------------------------------------------------------- SampleProfileReaderItaniumRemapper

sp_remap: struct {
    file: string;
    name_map: Table(s32, string);   // NameMap: key -> name in the profile
};

// SampleProfileReaderItaniumRemapper::create
sp_remapper_create :: (file: string) {
    if !file_readable(file) {
        sp_diag_error(file, 0, "Could not create remapper: No such file or directory");
        sp_fail("No such file or directory");
    }
    err, line := symbol_remapping_read(file);
    if err.count {
        // the SymbolRemappingParseError as a DiagnosticInfoSampleProfile, then "Could not create remapper" and
        // create()'s "Could not open profile"
        sp_diag_error(file, line, err);
        sp_diag_error(file, 0, "Could not create remapper: Malformed sample profile data");
        sp_fail(SP_ERR_MALFORMED);
    }
    sp_remap.file = copy_string(file);
    sp_reader.remapper_present = true;
}

// SymbolRemappingReader::read (llvm/lib/ProfileData/SymbolRemappingReader.cpp) into ic_canon. Returns "" or the
// SymbolRemappingParseError message and its line number.
symbol_remapping_read :: (file: string) -> (string, s64) {
    data, ok := read_entire_file(file, log_errors = false);
    if !ok return tprint("%: No such file or directory", file), 0;
    line_no := 0;
    for raw_line: split(data, "\n") {
        line_no += 1;
        line := raw_line;
        if line.count && line[line.count - 1] == #char "\r" line = slice(line, 0, line.count - 1);
        // line_iterator(SkipBlanks, '#'), then ltrim(' '): blank and comment lines are skipped
        while line.count && line[0] == #char " " line = slice(line, 1, line.count - 1);
        if line.count == 0 || line[0] == #char "#" continue;
        parts: [..] string; parts.allocator = temp;
        for split(line, " ") if it.count array_add(*parts, it);
        if parts.count != 3 return tprint("Expected 'kind mangled_name mangled_name', found '%'", line), line_no;
        kind := -1;
        if parts[0] == "name" kind = IC_NAME;
        else if parts[0] == "type" kind = IC_TYPE;
        else if parts[0] == "encoding" kind = IC_ENCODING;
        if kind < 0 return tprint("Invalid kind, expected 'name', 'type', or 'encoding', found '%'", parts[0]), line_no;
        r := ic_add_equivalence(*ic_canon, kind, parts[1], parts[2]);
        if r == IC_ALREADY_USED return tprint("Manglings '%' and '%' have both been used in prior remappings. Move this remapping earlier in the file.", parts[1], parts[2]), line_no;
        if r == IC_INVALID_FIRST return tprint("Could not demangle '%' as a <%>; invalid mangling?", parts[1], parts[0]), line_no;
        if r == IC_INVALID_SECOND return tprint("Could not demangle '%' as a <%>; invalid mangling?", parts[2], parts[0]), line_no;
    }
    return "", 0;
}

// SampleProfileReaderItaniumRemapper::applyRemapping
sp_remapper_apply :: () {
    if sp_reader.use_md5 {
        print_to_stderr("warning: %: Profile data remapping cannot be applied to profile data using MD5 names (original mangled names are not available).\n", sp_reader.file);
        return;
    }
    for fs: sp_profiles(*sp_reader) {
        names: [..] Fid; names.allocator = temp;
        fs_find_all_names(fs, *names);
        for names {
            name := fid_str(it);
            key := ic_key(*ic_canon, name, true);
            if key == 0 continue;
            found, cur := table_find(*sp_remap.name_map, key);
            if found {
                // NameMap.insert keeps the first; which one comes first is a hash-table walk in LLVM
                if cur != name fatal("sample-profile remapping: the profile names '%' and '%' remap to the same symbol (LLVM keeps whichever its hash tables visit first)", cur, name);
                continue;
            }
            table_set(*sp_remap.name_map, key, copy_string(name));
        }
    }
}

// SampleProfileReaderItaniumRemapper::lookUpNameInProfile
sp_remapper_lookup :: (name: string) -> (bool, string) {
    key := ic_key(*ic_canon, name, false);
    if key == 0 return false, "";
    found, r := table_find(*sp_remap.name_map, key);
    if !found || r.count == 0 return false, "";
    return true, r;
}
