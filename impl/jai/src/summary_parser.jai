// Module summary entries in textual IR (`^N = module: ...`, `gv:`, `typeid:`, `typeidCompatibleVTable:`, `flags:`,
// `blockcount:`). Ported from llvm/lib/AsmParser/LLParser.cpp: parseSummaryEntry, skipModuleSummaryEntry,
// parseModuleEntry, parseTypeIdEntry, parseTypeIdSummary, parseTypeIdCompatibleVtableEntry, parseTypeTestResolution,
// parseOptionalWpdResolutions, parseWpdRes, parseOptionalResByArg, parseArgs, addGlobalValueToIndex,
// parseSummaryIndexFlags, parseBlockCount, parseGVEntry, parseFunctionSummary, parseVariableSummary,
// parseAliasSummary, parseFlag, parseOptionalFFlags, parseOptionalCalls, parseHotness, parseOptionalVTableFuncs,
// parseParamNo, parseParamAccessOffset, parseParamAccessCall, parseParamAccess, parseOptionalParamAccesses,
// parseOptionalRefs, parseOptionalTypeIdInfo, parseTypeTests, parseVFuncIdList, parseConstVCallList,
// parseConstVCall, parseVFuncId, parseGVFlags, parseGVarFlags, parseModuleReference, parseGVReference,
// parseOptionalAllocs, parseMemProfs, parseAllocType, parseOptionalCallsites, validateEndOfIndex.
//
// opt parses its input with parseIRFile, i.e. without a ModuleSummaryIndex (Index == nullptr), so every entry is
// skipped (only `flags:` and `blockcount:` are parsed, and their values dropped). Note LLVM's quirk, kept here:
// parseSummaryEntry turns on IgnoreColonInIdentifiers and the skip path returns without turning it off again, so
// for the rest of the file `name:` lexes as an identifier and a ':' (a metadata field label after a summary entry
// is then "expected field label here", as in llvm/test/Assembler/thinlto-summary.ll).
// With -disable-upgrade-debug-info opt parses through parseAssemblyFileWithIndexNoUpgradeDebugInfo: the entries are
// parsed into a Summary_Index (module_summary.jai), which opt then drops, so only the parse errors are observable.
// The index is built like LLVM's: a ValueInfo is a GUID entry of the index (si.gvs), forward references are
// pointers to the GUID fields that are filled in when the entry is defined (LLVM keeps ValueInfo pointers).

Sp_Fwd_Kind :: enum u8 { GUID_SLOT; ALIAS; }
Sp_Fwd :: struct {
    kind: Sp_Fwd_Kind;
    slot: *u64;              // GUID_SLOT: the GUID to fill in (call / ref / vtable function / callsite / param call)
    alias_gv: s64 = -1;      // ALIAS: the alias summary (si.gvs[alias_gv].sums[alias_sum]); -1 = still pending
    alias_sum: s64;
    loc: s64;
}
Sp_Fwd_List :: struct { id: u32; refs: [..] Sp_Fwd; }
// a forward reference in a vector being parsed: element i, the referenced ^ID, where
Sp_Pend :: struct { i: s64; id: u32; loc: s64; }

sp_state: struct {
    index: *Summary_Index;                 // null: skip entries (opt's parseIRFile)
    module_id_map: Table(u32, string);     // ModuleIdMap
    numbered: [..] s64;                    // NumberedValueInfos: index into si.gvs, -1 = none
    fwd_vis: [..] Sp_Fwd_List;             // ForwardRefValueInfos (std::map by ID; ALIAS entries: ForwardRefAliasees)
    fwd_aliasees: [..] Sp_Fwd_List;
    fwd_type_ids: [..] Sp_Fwd_List;        // ForwardRefTypeIds
    pending_aliases: [..] *Sp_Fwd;
};
parse_no_upgrade_debug_info := false;   // opt -disable-upgrade-debug-info: parse with an index, no UpgradeDebugInfo
sp_parsed_index: Summary_Index;          // the index parseAssemblyFileWithIndexNoUpgradeDebugInfo builds (opt drops it)

// LLParser::error / tokError as opt reports them (SMDiagnostic::print): "opt: <file>:<line>:<col>: error: <msg>",
// the source line (tabs expanded to 8 columns) and a caret line; exit status 1
sp_error_at :: (pos: s64, fmt: string, args: .. Any) {
    src := P.lx.src;
    p := clamp(pos, 0, src.count);
    line, col := line_col(src, p);
    ls := p;
    while ls > 0 && src[ls - 1] != #char "\n" && src[ls - 1] != #char "\r" ls -= 1;
    le := p;
    while le < src.count && src[le] != #char "\n" && src[le] != #char "\r" le += 1;
    text := slice(src, ls, le - ls);
    sb: String_Builder;
    print_to_builder(*sb, "opt: %:%:%: error: %\n", P.lx.file, line, col, tprint(fmt, ..args));
    out_col := 0;
    for i: 0..text.count-1 {
        if text[i] != #char "\t" { append(*sb, text[i]); out_col += 1; continue; }
        while true { append(*sb, #char " "); out_col += 1; if out_col % 8 == 0 break; }
    }
    append(*sb, "\n");
    caret := min(col - 1, text.count);
    out_col = 0;
    for i: 0..caret {
        c: u8 = #char " "; if i == caret c = #char "^";
        if i >= text.count || text[i] != #char "\t" { append(*sb, c); out_col += 1; continue; }
        while true { append(*sb, c); out_col += 1; if out_col % 8 == 0 break; }
    }
    append(*sb, "\n");
    write_string(builder_to_string(*sb), to_standard_error = true);
    exit(1);
}
sp_perr :: (fmt: string, args: .. Any) { sp_error_at(P.tok.pos, fmt, ..args); }

sp_fwd_list :: (lists: *[..] Sp_Fwd_List, id: u32) -> *[..] Sp_Fwd {
    pos := lists.count;
    for * lists.* {
        if it.id == id return *it.refs;
        if it.id > id { pos = it_index; break; }
    }
    e: Sp_Fwd_List; e.id = id;
    array_insert_at(lists, e, pos);
    return *lists.*[pos].refs;
}
sp_fwd_take :: (lists: *[..] Sp_Fwd_List, id: u32) -> [..] Sp_Fwd, bool {
    for lists.* if it.id == id {
        r := it.refs;
        array_ordered_remove_by_index(lists, it_index);
        return r, true;
    }
    empty: [..] Sp_Fwd;
    return empty, false;
}

// parseToken(Kind, Msg) for a keyword token
sp_expect_kw :: (kw: string, msg: string) { if !eat_kw(kw) sp_perr("%", msg); }
sp_expect :: (k: Tok, msg: string) { if !eat(k) sp_perr("%", msg); }

// parseUInt64
sp_uint64 :: () -> u64 {
    if P.tok.kind != .APSINT || P.tok.hex_kind != 0 || (P.tok.text.count && P.tok.text[0] == #char "-") sp_perr("expected integer");
    v: u64 = 0;
    for i: 0..P.tok.text.count-1 {
        d := cast(u64)(P.tok.text[i] - #char "0");
        if v > (0xFFFF_FFFF_FFFF_FFFF - d) / 10 { v = 0xFFFF_FFFF_FFFF_FFFF; break; }   // getLimitedValue
        v = v * 10 + d;
    }
    next();
    return v;
}
// parseUInt32
sp_uint32 :: () -> u32 {
    if P.tok.kind != .APSINT || P.tok.hex_kind != 0 || (P.tok.text.count && P.tok.text[0] == #char "-") sp_perr("expected integer");
    v: u64 = 0;
    for i: 0..P.tok.text.count-1 { v = v * 10 + cast(u64)(P.tok.text[i] - #char "0"); if v > 0xFFFF_FFFF break; }
    if v > 0xFFFF_FFFF sp_perr("expected 32-bit integer (too large)");
    next();
    return cast(u32) v;
}
// parseFlag
sp_flag :: () -> bool {
    if P.tok.kind != .APSINT || P.tok.hex_kind != 0 || (P.tok.text.count && P.tok.text[0] == #char "-") sp_perr("expected integer");
    nonzero := false;
    for i: 0..P.tok.text.count-1 if P.tok.text[i] != #char "0" nonzero = true;
    next();
    return nonzero;
}
// parseStringConstant
sp_string :: () -> string {
    if P.tok.kind != .STRING sp_perr("expected string constant");
    s := copy_string(P.tok.text);
    next();
    return s;
}

// LLParser::parseSummaryEntry
parse_summary_entry :: () {
    summary_id := cast(u32) P.tok.uval;
    P.lx.ignore_colon = true;
    next();
    sp_expect(.EQUAL, "expected '=' here");
    if !sp_state.index {
        sp_skip_entry();
        return;   // IgnoreColonInIdentifiers stays on (see the file comment)
    }
    if is_kw("gv") sp_parse_gv_entry(summary_id);
    else if is_kw("module") sp_parse_module_entry(summary_id);
    else if is_kw("typeid") sp_parse_type_id_entry(summary_id);
    else if is_kw("typeidCompatibleVTable") sp_parse_tid_compat_vtable_entry(summary_id);
    else if is_kw("flags") sp_parse_index_flags();
    else if is_kw("blockcount") sp_parse_block_count();
    else sp_perr("unexpected summary kind");
    P.lx.ignore_colon = false;
}

// skipModuleSummaryEntry
sp_skip_entry :: () {
    if !(is_kw("gv") || is_kw("module") || is_kw("typeid") || is_kw("typeidCompatibleVTable") || is_kw("flags") || is_kw("blockcount"))
        sp_perr("Expected 'gv', 'module', 'typeid', 'typeidCompatibleVTable', 'flags' or 'blockcount' at the start of summary entry");
    if is_kw("flags") { sp_parse_index_flags(); return; }
    if is_kw("blockcount") { sp_parse_block_count(); return; }
    next();
    sp_expect(.COLON, "expected ':' at start of summary entry");
    sp_expect(.LPAREN, "expected '(' at start of summary entry");
    open := 1;
    while open > 0 {
        if P.tok.kind == {
            case .LPAREN; open += 1;
            case .RPAREN; open -= 1;
            case .EOF; sp_perr("found end of file while parsing summary entry");
        }
        next();
    }
}

// parseSummaryIndexFlags: ModuleSummaryIndex::setFlags
sp_parse_index_flags :: () {
    next();
    sp_expect(.COLON, "expected ':' here");
    f := sp_uint64();
    si := sp_state.index;
    if !si return;
    if f > 0x7ff fatal("summary flags %: Unexpected bits in flag", f);
    if f & 0x1 si.with_dead_stripping = true;
    if f & 0x8 si.enable_split_lto_unit = true;
    if f & 0x10 si.partially_split = true;
    if f & 0x200 si.unified_lto = true;
    si.other_flags |= f & ~cast(u64) (0x1 | 0x8 | 0x10 | 0x200);
}

// parseBlockCount
sp_parse_block_count :: () {
    next();
    sp_expect(.COLON, "expected ':' here");
    c := sp_uint64();
    if sp_state.index sp_state.index.block_count = c;
}

// parseModuleEntry
sp_parse_module_entry :: (id: u32) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    sp_expect_kw("path", "expected 'path' here");
    sp_expect(.COLON, "expected ':' here");
    path := sp_string();
    sp_expect(.COMMA, "expected ',' here");
    sp_expect_kw("hash", "expected 'hash' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    for k: 0..4 {
        if k sp_expect(.COMMA, "expected ',' here");
        sp_uint32();
    }
    sp_expect(.RPAREN, "expected ')' here");
    sp_expect(.RPAREN, "expected ')' here");
    // addModule: the first entry for a path wins (StringMap::insert)
    si := sp_state.index;
    found := false;
    for si.module_paths if it == path found = true;
    if !found array_add(*si.module_paths, path);
    table_set(*sp_state.module_id_map, id, path);
}

// the ForwardRefTypeIds of `id` get the type id's GUID
sp_resolve_type_id_refs :: (id: u32, name: string) {
    refs, ok := sp_fwd_take(*sp_state.fwd_type_ids, id);
    if !ok return;
    g := guid_of_name(name);
    for refs it.slot.* = g;
}

// parseTypeIdEntry
sp_parse_type_id_entry :: (id: u32) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    sp_expect_kw("name", "expected 'name' here");
    sp_expect(.COLON, "expected ':' here");
    name := sp_string();
    si := sp_state.index;
    k := si_get_or_insert_type_id_summary(si, name);
    sp_expect(.COMMA, "expected ',' here");
    // parseTypeIdSummary
    sp_expect_kw("summary", "expected 'summary' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    tt := sp_parse_tt_res();
    wpd: [..] Wpd_Entry;
    if eat(.COMMA) wpd = sp_parse_wpd_resolutions();
    sp_expect(.RPAREN, "expected ')' here");
    sp_expect(.RPAREN, "expected ')' here");
    si.type_ids[k].tt = tt;
    for wpd sp_wpd_set(*si.type_ids[k].wpd, it);
    sp_resolve_type_id_refs(id, name);
}
// std::map<uint64_t, WholeProgramDevirtResolution>::operator[] = 
sp_wpd_set :: (list: *[..] Wpd_Entry, e: Wpd_Entry) {
    for * list.* if it.offset == e.offset { it.res = e.res; return; }
    pos := list.count;
    for list.* if it.offset > e.offset { pos = it_index; break; }
    array_insert_at(list, e, pos);
}

// parseTypeIdCompatibleVtableEntry
sp_parse_tid_compat_vtable_entry :: (id: u32) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    sp_expect_kw("name", "expected 'name' here");
    sp_expect(.COLON, "expected ':' here");
    name := sp_string();
    ti := msa_tid_compat_vtable(sp_state.index, name);
    sp_expect(.COMMA, "expected ',' here");
    sp_expect_kw("summary", "expected 'summary' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    pend: [..] Sp_Pend; pend.allocator = temp;
    while true {
        sp_expect(.LPAREN, "expected '(' here");
        sp_expect_kw("offset", "expected 'offset' here");
        sp_expect(.COLON, "expected ':' here");
        offset := sp_uint64();
        sp_expect(.COMMA, "expected ',' here");
        loc := P.tok.pos;
        guid, gvid, fwd, _ := sp_parse_gv_reference();
        if fwd array_add(*pend, .{ti.vtables.count, gvid, loc});
        array_add(*ti.vtables, .{offset, guid});
        sp_expect(.RPAREN, "expected ')' in call");
        if !eat(.COMMA) break;
    }
    sp_register_fwd_vis(pend, ti.vtables.data, size_of(Tid_Vtable), size_of(u64) /* Tid_Vtable.vtable_guid follows .offset */);
    sp_expect(.RPAREN, "expected ')' here");
    sp_expect(.RPAREN, "expected ')' here");
    sp_resolve_type_id_refs(id, name);
}

// parseTypeTestResolution
sp_parse_tt_res :: () -> Tt_Res {
    r: Tt_Res;
    sp_expect_kw("typeTestRes", "expected 'typeTestRes' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    sp_expect_kw("kind", "expected 'kind' here");
    sp_expect(.COLON, "expected ':' here");
    if is_kw("unknown") r.kind = .Unknown;
    else if is_kw("unsat") r.kind = .Unsat;
    else if is_kw("byteArray") r.kind = .ByteArray;
    else if is_kw("inline") r.kind = .Inline;
    else if is_kw("single") r.kind = .Single;
    else if is_kw("allOnes") r.kind = .AllOnes;
    else sp_perr("unexpected TypeTestResolution kind");
    next();
    sp_expect(.COMMA, "expected ',' here");
    sp_expect_kw("sizeM1BitWidth", "expected 'sizeM1BitWidth' here");
    sp_expect(.COLON, "expected ':' here");
    r.size_m1_bit_width = sp_uint32();
    while eat(.COMMA) {
        if eat_kw("alignLog2") { sp_expect(.COLON, "expected ':'"); r.align_log2 = sp_uint64(); }
        else if eat_kw("sizeM1") { sp_expect(.COLON, "expected ':'"); r.size_m1 = sp_uint64(); }
        else if eat_kw("bitMask") { sp_expect(.COLON, "expected ':'"); r.bit_mask = cast,no_check(u8) sp_uint32(); }
        else if eat_kw("inlineBits") { sp_expect(.COLON, "expected ':'"); r.inline_bits = sp_uint64(); }
        else sp_perr("expected optional TypeTestResolution field");
    }
    sp_expect(.RPAREN, "expected ')' here");
    return r;
}

// parseOptionalWpdResolutions
sp_parse_wpd_resolutions :: () -> [..] Wpd_Entry {
    out: [..] Wpd_Entry;
    sp_expect_kw("wpdResolutions", "expected 'wpdResolutions' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    while true {
        sp_expect(.LPAREN, "expected '(' here");
        sp_expect_kw("offset", "expected 'offset' here");
        sp_expect(.COLON, "expected ':' here");
        e: Wpd_Entry;
        e.offset = sp_uint64();
        sp_expect(.COMMA, "expected ',' here");
        e.res = sp_parse_wpd_res();
        sp_expect(.RPAREN, "expected ')' here");
        sp_wpd_set(*out, e);
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
    return out;
}

// parseWpdRes
sp_parse_wpd_res :: () -> Wpd_Res {
    r: Wpd_Res;
    sp_expect_kw("wpdRes", "expected 'wpdRes' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    sp_expect_kw("kind", "expected 'kind' here");
    sp_expect(.COLON, "expected ':' here");
    if is_kw("indir") r.kind = .Indir;
    else if is_kw("singleImpl") r.kind = .SingleImpl;
    else if is_kw("branchFunnel") r.kind = .BranchFunnel;
    else sp_perr("unexpected WholeProgramDevirtResolution kind");
    next();
    while eat(.COMMA) {
        if eat_kw("singleImplName") { sp_expect(.COLON, "expected ':' here"); r.single_impl_name = sp_string(); }
        else if is_kw("resByArg") sp_parse_res_by_arg(*r.res_by_arg);
        else sp_perr("expected optional WholeProgramDevirtResolution field");
    }
    sp_expect(.RPAREN, "expected ')' here");
    return r;
}

// parseOptionalResByArg (std::map<std::vector<uint64_t>, ByArg>: lexicographic order, last assignment wins)
sp_parse_res_by_arg :: (list: *[..] By_Arg_Entry) {
    sp_expect_kw("resByArg", "expected 'resByArg' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    while true {
        args := sp_parse_args();
        sp_expect(.COMMA, "expected ',' here");
        sp_expect_kw("byArg", "expected 'byArg here");
        sp_expect(.COLON, "expected ':' here");
        sp_expect(.LPAREN, "expected '(' here");
        sp_expect_kw("kind", "expected 'kind' here");
        sp_expect(.COLON, "expected ':' here");
        b: By_Arg;
        if is_kw("indir") b.kind = .Indir;
        else if is_kw("uniformRetVal") b.kind = .UniformRetVal;
        else if is_kw("uniqueRetVal") b.kind = .UniqueRetVal;
        else if is_kw("virtualConstProp") b.kind = .VirtualConstProp;
        else sp_perr("unexpected WholeProgramDevirtResolution::ByArg kind");
        next();
        while eat(.COMMA) {
            if eat_kw("info") { sp_expect(.COLON, "expected ':' here"); b.info = sp_uint64(); }
            else if eat_kw("byte") { sp_expect(.COLON, "expected ':' here"); b.byte = sp_uint32(); }
            else if eat_kw("bit") { sp_expect(.COLON, "expected ':' here"); b.bit = sp_uint32(); }
            else sp_perr("expected optional whole program devirt field");
        }
        sp_expect(.RPAREN, "expected ')' here");
        less :: (a: [] u64, b: [] u64) -> bool {
            for a { if it_index >= b.count return false; if it != b[it_index] return it < b[it_index]; }
            return a.count < b.count;
        }
        done := false;
        for * list.* if !less(it.args, args) && !less(args, it.args) { it.res = b; done = true; break; }
        if !done {
            pos := list.count;
            for list.* if less(args, it.args) { pos = it_index; break; }
            e: By_Arg_Entry; e.args = args; e.res = b;
            array_insert_at(list, e, pos);
        }
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
}

// parseArgs
sp_parse_args :: () -> [..] u64 {
    out: [..] u64;
    sp_expect_kw("args", "expected 'args' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    while true {
        array_add(*out, sp_uint64());
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
    return out;
}

// parseGVReference: (GUID, GVId, forward?, access bits). A forward reference has GUID 0 until resolved.
sp_parse_gv_reference :: () -> u64, u32, bool, u8 {
    access: u8 = 0;
    if eat_kw("readonly") access = REF_READ_ONLY;
    else if eat_kw("writeonly") access = REF_WRITE_ONLY;
    if P.tok.kind != .SUMMARY_ID sp_perr("expected GV ID");
    gvid := cast(u32) P.tok.uval;
    next();
    if gvid < sp_state.numbered.count && sp_state.numbered[gvid] >= 0
        return sp_state.index.gvs[sp_state.numbered[gvid]].guid, gvid, false, access;
    return 0, gvid, true, access;
}

// parseModuleReference
sp_parse_module_reference :: () -> string {
    sp_expect_kw("module", "expected 'module' here");
    sp_expect(.COLON, "expected ':' here");
    if P.tok.kind != .SUMMARY_ID sp_perr("expected module ID");
    id := cast(u32) P.tok.uval;
    next();
    found, path := table_find(*sp_state.module_id_map, id);
    if !found sp_perr("module summary: module ^% was not defined before its use (LLVM asserts)", id);
    return path;
}

// parseGVFlags
sp_parse_gv_flags :: (s: *Gv_Summary) {
    sp_expect_kw("flags", "expected 'flags' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    while true {
        if eat_kw("linkage") {
            sp_expect(.COLON, "expected ':'");
            // parseOptionalLinkageAux (the linkage is not optional here: LLVM asserts)
            t := ifx P.tok.kind == .KW then P.tok.text else "";
            if t == "private" s.linkage = .PRIVATE;
            else if t == "internal" s.linkage = .INTERNAL;
            else if t == "weak" s.linkage = .WEAK_ANY;
            else if t == "weak_odr" s.linkage = .WEAK_ODR;
            else if t == "linkonce" s.linkage = .LINKONCE_ANY;
            else if t == "linkonce_odr" s.linkage = .LINKONCE_ODR;
            else if t == "available_externally" s.linkage = .AVAILABLE_EXTERNALLY;
            else if t == "appending" s.linkage = .APPENDING;
            else if t == "common" s.linkage = .COMMON;
            else if t == "extern_weak" s.linkage = .EXTERN_WEAK;
            else if t == "external" s.linkage = .EXTERNAL;
            else sp_perr("module summary: expected a linkage (LLVM asserts \"Linkage not optional in summary entry\")");
            next();
        } else if eat_kw("visibility") {
            sp_expect(.COLON, "expected ':'");
            // parseOptionalVisibility
            if eat_kw("default") s.visibility = 0;
            else if eat_kw("hidden") s.visibility = 1;
            else if eat_kw("protected") s.visibility = 2;
            else s.visibility = 0;
        } else if eat_kw("notEligibleToImport") { sp_expect(.COLON, "expected ':'"); s.not_eligible_to_import = sp_flag(); }
        else if eat_kw("live") { sp_expect(.COLON, "expected ':'"); s.live = sp_flag(); }
        else if eat_kw("dsoLocal") { sp_expect(.COLON, "expected ':'"); s.dso_local = sp_flag(); }
        else if eat_kw("canAutoHide") { sp_expect(.COLON, "expected ':'"); s.can_auto_hide = sp_flag(); }
        else if eat_kw("importType") {
            sp_expect(.COLON, "expected ':'");
            if is_kw("definition") s.import_declaration = false;
            else if is_kw("declaration") s.import_declaration = true;
            else sp_perr("unknown import kind. Expect definition or declaration.");
            next();
        } else if eat_kw("noRenameOnPromotion") { sp_expect(.COLON, "expected ':'"); s.no_rename_on_promotion = sp_flag(); }
        else sp_perr("expected gv flag type");
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
}

// parseGVarFlags
sp_parse_gvar_flags :: (s: *Gv_Summary) {
    sp_expect_kw("varFlags", "expected 'varFlags' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    while true {
        if eat_kw("readonly") { sp_expect(.COLON, "expected ':'"); s.var_read_only = sp_flag(); }
        else if eat_kw("writeonly") { sp_expect(.COLON, "expected ':'"); s.var_write_only = sp_flag(); }
        else if eat_kw("constant") { sp_expect(.COLON, "expected ':'"); s.var_constant = sp_flag(); }
        else if eat_kw("vcall_visibility") { sp_expect(.COLON, "expected ':'"); s.vcall_visibility = ifx sp_flag() then cast(u8) 1 else 0; }
        else sp_perr("expected gvar flag type");
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
}

// parseGVEntry
sp_parse_gv_entry :: (id: u32) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    loc := P.tok.pos;
    name := "";
    guid: u64 = 0;
    if eat_kw("name") { sp_expect(.COLON, "expected ':' here"); name = sp_string(); }
    else if eat_kw("guid") { sp_expect(.COLON, "expected ':' here"); guid = sp_uint64(); }
    else sp_perr("expected name or guid tag");
    if !eat(.COMMA) {
        sp_expect(.RPAREN, "expected ')' here");
        sp_add_gv_to_index(name, guid, .EXTERNAL, id, null, loc);
        return;
    }
    sp_expect_kw("summaries", "expected 'summaries' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    while true {
        if is_kw("function") sp_parse_function_summary(name, guid, id);
        else if is_kw("variable") sp_parse_variable_summary(name, guid, id);
        else if is_kw("alias") sp_parse_alias_summary(name, guid, id);
        else sp_perr("expected summary type");
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
    sp_expect(.RPAREN, "expected ')' here");
}

// addGlobalValueToIndex: returns (gv index, summary index or -1)
sp_add_gv_to_index :: (name: string, guid_in: u64, linkage: Linkage, id: u32, s: *Gv_Summary, loc: s64) -> s64, s64 {
    si := sp_state.index;
    guid := guid_in;
    k: s64;
    if guid != 0 {
        k = si_gv_get_or_insert(si, guid);
    } else {
        // M is set (opt parses a module): the GUID is the global's
        g := lookup_global(name);
        if g == NONE sp_error_at(loc, "Reference to undefined global \"%\"", name);
        // getGUIDOrFallback
        m: Md_Id = NONE;
        if vkind(g) == .GLOBAL_VAR || vkind(g) == .FUNCTION || vkind(g) == .IFUNC m = get_metadata(g, MDK_UNIQUE_ID);
        guid = ifx m != NONE then const_int_zext(strip_pointer_casts(ir.mds[md_op(m, 0)].value)) else md5_hash_u64(gv_global_identifier(g));
        k = si_gv_get_or_insert(si, guid);
        si.gvs[k].name = vname(g);
        si.gvs[k].has_name = true;
    }
    // resolve forward references from calls / refs / ...
    refs, ok := sp_fwd_take(*sp_state.fwd_vis, id);
    if ok for refs it.slot.* = guid;
    sk: s64 = -1;
    if s {
        array_add(*si.gvs[k].sums, s.*);
        sk = si.gvs[k].sums.count - 1;
        // a pending forward reference of this alias to its aliasee now has a place
        for sp_state.pending_aliases { it.alias_gv = k; it.alias_sum = sk; }
        sp_state.pending_aliases.count = 0;
    }
    // resolve forward references from aliases: setAliasee(VI, Summary)
    arefs, aok := sp_fwd_take(*sp_state.fwd_aliasees, id);
    if aok for arefs {
        if sk < 0 fatal("module summary: Aliasee must be a definition");
        a := *si.gvs[it.alias_gv].sums[it.alias_sum];
        a.aliasee_guid = guid;
        a.aliasee_has_summary = true;
    }
    while sp_state.numbered.count <= id array_add(*sp_state.numbered, -1);
    sp_state.numbered[id] = k;
    return k, sk;
}

// parseFunctionSummary
sp_parse_function_summary :: (name: string, guid: u64, id: u32) {
    loc := P.tok.pos;
    next();
    s: Gv_Summary;
    s.kind = .FUNCTION;
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    s.module_path = sp_parse_module_reference();
    sp_expect(.COMMA, "expected ',' here");
    sp_parse_gv_flags(*s);
    sp_expect(.COMMA, "expected ',' here");
    sp_expect_kw("insts", "expected 'insts' here");
    sp_expect(.COLON, "expected ':' here");
    s.inst_count = sp_uint32();
    while eat(.COMMA) {
        if is_kw("funcFlags") sp_parse_fflags(*s);
        else if is_kw("calls") sp_parse_calls(*s);
        else if is_kw("typeIdInfo") sp_parse_type_id_info(*s);
        else if is_kw("refs") sp_parse_refs(*s);
        else if is_kw("params") sp_parse_param_accesses(*s);
        else if is_kw("allocs") sp_parse_allocs(*s);
        else if is_kw("callsites") sp_parse_callsites(*s);
        else sp_perr("expected optional function summary field");
    }
    sp_expect(.RPAREN, "expected ')' here");
    sp_add_gv_to_index(name, guid, s.linkage, id, *s, loc);
}

// parseVariableSummary
sp_parse_variable_summary :: (name: string, guid: u64, id: u32) {
    loc := P.tok.pos;
    next();
    s: Gv_Summary;
    s.kind = .VARIABLE;
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    s.module_path = sp_parse_module_reference();
    sp_expect(.COMMA, "expected ',' here");
    sp_parse_gv_flags(*s);
    sp_expect(.COMMA, "expected ',' here");
    sp_parse_gvar_flags(*s);
    while eat(.COMMA) {
        if is_kw("vTableFuncs") sp_parse_vtable_funcs(*s);
        else if is_kw("refs") sp_parse_refs(*s);
        else sp_perr("expected optional variable summary field");
    }
    sp_expect(.RPAREN, "expected ')' here");
    sp_add_gv_to_index(name, guid, s.linkage, id, *s, loc);
}

// parseAliasSummary
sp_parse_alias_summary :: (name: string, guid: u64, id: u32) {
    loc := P.tok.pos;
    next();
    s: Gv_Summary;
    s.kind = .ALIAS;
    s.is_alias = true;
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    s.module_path = sp_parse_module_reference();
    sp_expect(.COMMA, "expected ',' here");
    sp_parse_gv_flags(*s);
    sp_expect(.COMMA, "expected ',' here");
    sp_expect_kw("aliasee", "expected 'aliasee' here");
    sp_expect(.COLON, "expected ':' here");
    pending: *Sp_Fwd = null;
    if !eat_kw("null") {
        aguid, gvid, fwd, _ := sp_parse_gv_reference();
        if fwd {
            l := sp_fwd_list(*sp_state.fwd_aliasees, gvid);
            f: Sp_Fwd; f.kind = .ALIAS; f.loc = loc;
            array_add(l, f);
            array_add(*sp_state.pending_aliases, *l.*[l.count - 1]);
        } else {
            // findSummaryInModule(AliaseeVI, ModulePath)
            k := si_gv_index(sp_state.index, aguid);
            has := false;
            if k >= 0 for sp_state.index.gvs[k].sums if it.module_path == s.module_path has = true;
            if !has fatal("module summary: Aliasee must be a definition");
            s.aliasee_guid = aguid;
            s.aliasee_has_summary = true;
        }
    }
    sp_expect(.RPAREN, "expected ')' here");
    sp_add_gv_to_index(name, guid, s.linkage, id, *s, loc);
}

// parseOptionalFFlags
sp_parse_fflags :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' in funcFlags");
    sp_expect(.LPAREN, "expected '(' in funcFlags");
    names :: string.["readNone", "readOnly", "noRecurse", "returnDoesNotAlias", "noInline", "alwaysInline",
                     "noUnwind", "mayThrow", "hasUnknownCall", "mustBeUnreachable"];
    while true {
        bit := -1;
        for names if is_kw(it) bit = it_index;
        if bit < 0 sp_perr("expected function flag type");
        next();
        sp_expect(.COLON, "expected ':'");
        v := sp_flag();
        m := cast(u32) 1 << cast(u32) bit;
        if v s.fflags |= m; else s.fflags &= ~m;
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' in funcFlags");
}

// parseOptionalCalls
sp_parse_calls :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' in calls");
    sp_expect(.LPAREN, "expected '(' in calls");
    pend: [..] Sp_Pend; pend.allocator = temp;
    while true {
        sp_expect(.LPAREN, "expected '(' in call");
        sp_expect_kw("callee", "expected 'callee' in call");
        sp_expect(.COLON, "expected ':'");
        loc := P.tok.pos;
        guid, gvid, fwd, _ := sp_parse_gv_reference();
        e: Call_Edge; e.guid = guid;
        while eat(.COMMA) {
            if eat_kw("hotness") {
                sp_expect(.COLON, "expected ':'");
                // parseHotness
                if is_kw("unknown") e.hotness = .UNKNOWN;
                else if is_kw("cold") e.hotness = .COLD;
                else if is_kw("none") e.hotness = .NONE;
                else if is_kw("hot") e.hotness = .HOT;
                else if is_kw("critical") e.hotness = .CRITICAL;
                else sp_perr("invalid call edge hotness");
                next();
            } else if eat_kw("relbf") { sp_expect(.COLON, "expected ':'"); sp_uint32(); }
            else if eat_kw("tail") { sp_expect(.COLON, "expected ':'"); e.tail = sp_flag(); }
            else sp_perr("expected hotness, relbf, or tail");
        }
        if fwd array_add(*pend, .{s.calls.count, gvid, loc});
        array_add(*s.calls, e);
        sp_expect(.RPAREN, "expected ')' in call");
        if !eat(.COMMA) break;
    }
    sp_register_fwd_vis(pend, s.calls.data, size_of(Call_Edge), 0);
    sp_expect(.RPAREN, "expected ')' in calls");
}

// The pending forward references of a finished vector: IdToIndexMap is a std::map by ID (ascending), each with the
// indices in order; `base` + i * stride + field_offset is the GUID field of element i
sp_register_fwd_vis :: (pend: [] Sp_Pend, base: *void, stride: s64, field_offset: s64) {
    ids: [..] u32; ids.allocator = temp;
    for pend { dup := false; for x: ids if x == it.id dup = true; if !dup array_add(*ids, it.id); }
    quick_sort(ids, (a: u32, b: u32) -> s64 { return cast(s64) a - cast(s64) b; });
    for id: ids for pend if it.id == id {
        f: Sp_Fwd; f.slot = cast(*u64) (cast(*u8) base + it.i * stride + field_offset); f.loc = it.loc;
        array_add(sp_fwd_list(*sp_state.fwd_vis, id), f);
    }
}

// parseOptionalVTableFuncs
sp_parse_vtable_funcs :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' in vTableFuncs");
    sp_expect(.LPAREN, "expected '(' in vTableFuncs");
    pend: [..] Sp_Pend; pend.allocator = temp;
    while true {
        sp_expect(.LPAREN, "expected '(' in vTableFunc");
        sp_expect_kw("virtFunc", "expected 'callee' in vTableFunc");
        sp_expect(.COLON, "expected ':'");
        loc := P.tok.pos;
        guid, gvid, fwd, _ := sp_parse_gv_reference();
        sp_expect(.COMMA, "expected comma");
        sp_expect_kw("offset", "expected offset");
        sp_expect(.COLON, "expected ':'");
        offset := sp_uint64();
        if fwd array_add(*pend, .{s.vtable_funcs.count, gvid, loc});
        array_add(*s.vtable_funcs, .{guid, offset});
        sp_expect(.RPAREN, "expected ')' in vTableFunc");
        if !eat(.COMMA) break;
    }
    sp_register_fwd_vis(pend, s.vtable_funcs.data, size_of(Vtable_Func), 0);
    sp_expect(.RPAREN, "expected ')' in vTableFuncs");
}

// parseParamNo
sp_parse_param_no :: () -> u64 {
    sp_expect_kw("param", "expected 'param' here");
    sp_expect(.COLON, "expected ':' here");
    return sp_uint64();
}

// parseParamAccessOffset: '[' lo ',' hi ']' -> ConstantRange(lo, hi + 1) (64 bits; empty when lo == hi + 1 and
// that is not the max value)
sp_parse_param_access_offset :: () -> Const_Range {
    sp_expect_kw("offset", "expected 'offset' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LSQUARE, "expected '[' here");
    aps :: () -> APInt {
        if P.tok.kind != .APSINT sp_perr("expected integer");
        if P.tok.hex_kind != 0 sp_perr("module summary: hexadecimal parameter access offsets are not supported");
        t := P.tok.text;
        neg := t.count && t[0] == #char "-";
        if neg t = slice(t, 1, t.count - 1);
        v: u64 = 0;
        for i: 0..t.count-1 v = v * 10 + cast(u64)(t[i] - #char "0");   // extOrTrunc(64) keeps the low 64 bits
        next();
        a := ap_from_u64(64, v);
        if neg a = ap_neg(a);
        return a;
    }
    lo := aps();
    sp_expect(.COMMA, "expected ',' here");
    hi := aps();
    sp_expect(.RSQUARE, "expected ']' here");
    hi = ap_add_u64(hi, 1);
    // Lower == Upper && !Lower.isMaxValue() (signed APSInt: the signed max)
    if ap_eq(lo, hi) && !ap_eq(lo, ap_signed_max(64)) return cr_empty(64);
    return cr_new(lo, hi);
}

// parseOptionalParamAccesses (+ parseParamAccess, parseParamAccessCall)
sp_parse_param_accesses :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    Ctx :: struct { id: u32; loc: s64; fwd: bool; }
    ctxs: [..] Ctx; ctxs.allocator = temp;
    while true {
        pa: Param_Access;
        sp_expect(.LPAREN, "expected '(' here");
        pa.param = sp_parse_param_no();
        sp_expect(.COMMA, "expected ',' here");
        pa.use = sp_parse_param_access_offset();
        if eat(.COMMA) {
            sp_expect_kw("calls", "expected 'calls' here");
            sp_expect(.COLON, "expected ':' here");
            sp_expect(.LPAREN, "expected '(' here");
            while true {
                c: Param_Access_Call;
                sp_expect(.LPAREN, "expected '(' here");
                sp_expect_kw("callee", "expected 'callee' here");
                sp_expect(.COLON, "expected ':' here");
                loc := P.tok.pos;
                guid, gvid, fwd, _ := sp_parse_gv_reference();
                c.callee = guid;
                array_add(*ctxs, .{gvid, loc, fwd});
                sp_expect(.COMMA, "expected ',' here");
                c.param = sp_parse_param_no();
                sp_expect(.COMMA, "expected ',' here");
                c.offsets = sp_parse_param_access_offset();
                sp_expect(.RPAREN, "expected ')' here");
                array_add(*pa.calls, c);
                if !eat(.COMMA) break;
            }
            sp_expect(.RPAREN, "expected ')' here");
        }
        sp_expect(.RPAREN, "expected ')' here");
        array_add(*s.params, pa);
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
    k := 0;
    for * pa: s.params for * c: pa.calls {
        if ctxs[k].fwd {
            f: Sp_Fwd; f.slot = *c.callee; f.loc = ctxs[k].loc;
            array_add(sp_fwd_list(*sp_state.fwd_vis, ctxs[k].id), f);
        }
        k += 1;
    }
}

Sp_Ref_Ctx :: struct { guid: u64; id: u32; loc: s64; fwd: bool; access: u8; }   // ValueContext
// parseOptionalRefs: the refs are stably sorted by access specifier (plain, readonly, writeonly)
sp_parse_refs :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' in refs");
    sp_expect(.LPAREN, "expected '(' in refs");
    vcs: [..] Sp_Ref_Ctx; vcs.allocator = temp;
    while true {
        loc := P.tok.pos;
        guid, gvid, fwd, access := sp_parse_gv_reference();
        array_add(*vcs, .{guid, gvid, loc, fwd, access});
        if !eat(.COMMA) break;
    }
    // llvm::sort (std::sort, not stable) by getAccessSpecifier: 0 plain, 1 readonly, 2 writeonly
    sp_std_sort_refs(vcs);
    pend: [..] Sp_Pend; pend.allocator = temp;
    for vcs {
        if it.fwd array_add(*pend, .{s.refs.count, it.id, it.loc});
        array_add(*s.refs, it.guid);
        array_add(*s.ref_flags, it.access);
    }
    sp_register_fwd_vis(pend, s.refs.data, size_of(u64), 0);
    sp_expect(.RPAREN, "expected ')' in refs");
}
// std::sort of the ref contexts by a key with three values: libstdc++'s introsort is an insertion sort below 17
// elements (stable); a longer list with mixed access specifiers would need libstdc++'s exact algorithm
sp_std_sort_refs :: (vcs: [] Sp_Ref_Ctx) {
    if vcs.count > 16 {
        sorted := true;
        for 1..vcs.count-1 if vcs[it].access < vcs[it - 1].access sorted = false;
        if !sorted fatal("module summary: more than 16 refs with mixed readonly / writeonly order (libstdc++ std::sort order is not ported)");
        return;
    }
    for i: 1..vcs.count-1 {
        x := vcs[i];
        j := i - 1;
        while j >= 0 && vcs[j].access > x.access { vcs[j + 1] = vcs[j]; j -= 1; }
        vcs[j + 1] = x;
    }
}

// parseOptionalTypeIdInfo
sp_parse_type_id_info :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' in typeIdInfo");
    while true {
        if is_kw("typeTests") sp_parse_type_tests(s);
        else if is_kw("typeTestAssumeVCalls") sp_parse_vfunc_id_list(*s.tt_assume_vcalls);
        else if is_kw("typeCheckedLoadVCalls") sp_parse_vfunc_id_list(*s.tcl_vcalls);
        else if is_kw("typeTestAssumeConstVCalls") sp_parse_const_vcall_list(*s.tt_assume_const_vcalls);
        else if is_kw("typeCheckedLoadConstVCalls") sp_parse_const_vcall_list(*s.tcl_const_vcalls);
        else sp_perr("invalid typeIdInfo list type");
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' in typeIdInfo");
}

// the forward type id references of a finished vector (std::map by ID)
sp_register_fwd_tids :: (pend: [] Sp_Pend, base: *void, stride: s64, field_offset: s64) {
    ids: [..] u32; ids.allocator = temp;
    for pend { dup := false; for x: ids if x == it.id dup = true; if !dup array_add(*ids, it.id); }
    quick_sort(ids, (a: u32, b: u32) -> s64 { return cast(s64) a - cast(s64) b; });
    for id: ids for pend if it.id == id {
        f: Sp_Fwd; f.slot = cast(*u64) (cast(*u8) base + it.i * stride + field_offset); f.loc = it.loc;
        array_add(sp_fwd_list(*sp_state.fwd_type_ids, id), f);
    }
}

// parseTypeTests
sp_parse_type_tests :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' in typeIdInfo");
    pend: [..] Sp_Pend; pend.allocator = temp;
    start := s.type_tests.count;
    while true {
        g: u64 = 0;
        if P.tok.kind == .SUMMARY_ID {
            array_add(*pend, .{s.type_tests.count, cast(u32) P.tok.uval, P.tok.pos});
            next();
        } else g = sp_uint64();
        array_add(*s.type_tests, g);
        if !eat(.COMMA) break;
    }
    sp_register_fwd_tids(pend, s.type_tests.data, size_of(u64), 0);
    sp_expect(.RPAREN, "expected ')' in typeIdInfo");
}

// parseVFuncId
sp_parse_vfunc_id :: (pend: *[..] Sp_Pend, index: s64) -> Vfunc_Id {
    v: Vfunc_Id;
    sp_expect_kw("vFuncId", "expected 'vFuncId' here");
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    if P.tok.kind == .SUMMARY_ID {
        array_add(pend, .{index, cast(u32) P.tok.uval, P.tok.pos});
        next();
    } else {
        sp_expect_kw("guid", "expected 'guid' here");
        sp_expect(.COLON, "expected ':' here");
        v.guid = sp_uint64();
    }
    sp_expect(.COMMA, "expected ',' here");
    sp_expect_kw("offset", "expected 'offset' here");
    sp_expect(.COLON, "expected ':' here");
    v.offset = sp_uint64();
    sp_expect(.RPAREN, "expected ')' here");
    return v;
}

// parseVFuncIdList
sp_parse_vfunc_id_list :: (list: *[..] Vfunc_Id) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    pend: [..] Sp_Pend; pend.allocator = temp;
    while true {
        v := sp_parse_vfunc_id(*pend, list.count);
        array_add(list, v);
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
    sp_register_fwd_tids(pend, list.data, size_of(Vfunc_Id), 0);
}

// parseConstVCallList + parseConstVCall
sp_parse_const_vcall_list :: (list: *[..] Const_Vcall) {
    next();
    sp_expect(.COLON, "expected ':' here");
    sp_expect(.LPAREN, "expected '(' here");
    pend: [..] Sp_Pend; pend.allocator = temp;
    while true {
        c: Const_Vcall;
        sp_expect(.LPAREN, "expected '(' here");
        c.vfunc = sp_parse_vfunc_id(*pend, list.count);
        if eat(.COMMA) c.args = sp_parse_args();
        sp_expect(.RPAREN, "expected ')' here");
        array_add(list, c);
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' here");
    sp_register_fwd_tids(pend, list.data, size_of(Const_Vcall), 0);
}

// parseAllocType
sp_parse_alloc_type :: () -> u8 {
    r: u8;
    if is_kw("none") r = 0;
    else if is_kw("notcold") r = 1;
    else if is_kw("cold") r = 2;
    else if is_kw("hot") r = 4;
    else sp_perr("invalid alloc type");
    next();
    return r;
}

// parseOptionalAllocs + parseMemProfs
sp_parse_allocs :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' in allocs");
    sp_expect(.LPAREN, "expected '(' in allocs");
    while true {
        sp_expect(.LPAREN, "expected '(' in alloc");
        sp_expect_kw("versions", "expected 'versions' in alloc");
        sp_expect(.COLON, "expected ':'");
        sp_expect(.LPAREN, "expected '(' in versions");
        a: Alloc_Info;
        while true { array_add(*a.versions, sp_parse_alloc_type()); if !eat(.COMMA) break; }
        sp_expect(.RPAREN, "expected ')' in versions");
        sp_expect(.COMMA, "expected ',' in alloc");
        // parseMemProfs (LLVM asserts the memProf keyword)
        if !is_kw("memProf") sp_perr("module summary: expected 'memProf' (LLVM asserts)");
        next();
        sp_expect(.COLON, "expected ':' in memprof");
        sp_expect(.LPAREN, "expected '(' in memprof");
        while true {
            sp_expect(.LPAREN, "expected '(' in memprof");
            sp_expect_kw("type", "expected 'type' in memprof");
            sp_expect(.COLON, "expected ':'");
            m: Mib_Info;
            m.alloc_type = sp_parse_alloc_type();
            sp_expect(.COMMA, "expected ',' in memprof");
            sp_expect_kw("stackIds", "expected 'stackIds' in memprof");
            sp_expect(.COLON, "expected ':'");
            sp_expect(.LPAREN, "expected '(' in stackIds");
            if P.tok.kind != .RPAREN {
                while true { array_add(*m.stack_ids, msa_stack_id_index(sp_state.index, sp_uint64())); if !eat(.COMMA) break; }
            }
            sp_expect(.RPAREN, "expected ')' in stackIds");
            array_add(*a.mibs, m);
            sp_expect(.RPAREN, "expected ')' in memprof");
            if !eat(.COMMA) break;
        }
        sp_expect(.RPAREN, "expected ')' in memprof");
        array_add(*s.allocs, a);
        sp_expect(.RPAREN, "expected ')' in alloc");
        if !eat(.COMMA) break;
    }
    sp_expect(.RPAREN, "expected ')' in allocs");
}

// parseOptionalCallsites
sp_parse_callsites :: (s: *Gv_Summary) {
    next();
    sp_expect(.COLON, "expected ':' in callsites");
    sp_expect(.LPAREN, "expected '(' in callsites");
    pend: [..] Sp_Pend; pend.allocator = temp;
    while true {
        sp_expect(.LPAREN, "expected '(' in callsite");
        sp_expect_kw("callee", "expected 'callee' in callsite");
        sp_expect(.COLON, "expected ':'");
        c: Callsite_Info;
        loc := P.tok.pos;
        fwd := false; gvid: u32 = 0;
        if !eat_kw("null") {
            guid, id, f, _ := sp_parse_gv_reference();
            c.callee = guid; c.has_callee = true; fwd = f; gvid = id;
        }
        sp_expect(.COMMA, "expected ',' in callsite");
        sp_expect_kw("clones", "expected 'clones' in callsite");
        sp_expect(.COLON, "expected ':'");
        sp_expect(.LPAREN, "expected '(' in clones");
        while true { array_add(*c.clones, sp_uint32()); if !eat(.COMMA) break; }
        sp_expect(.RPAREN, "expected ')' in clones");
        sp_expect(.COMMA, "expected ',' in callsite");
        sp_expect_kw("stackIds", "expected 'stackIds' in callsite");
        sp_expect(.COLON, "expected ':'");
        sp_expect(.LPAREN, "expected '(' in stackIds");
        if P.tok.kind != .RPAREN {
            while true { array_add(*c.stack_ids, msa_stack_id_index(sp_state.index, sp_uint64())); if !eat(.COMMA) break; }
        }
        sp_expect(.RPAREN, "expected ')' in stackIds");
        if fwd array_add(*pend, .{s.callsites.count, gvid, loc});
        array_add(*s.callsites, c);
        sp_expect(.RPAREN, "expected ')' in callsite");
        if !eat(.COMMA) break;
    }
    sp_register_fwd_vis(pend, s.callsites.data, size_of(Callsite_Info), 0);
    // LLVM's parseOptionalCallsites ends with `if (parseToken(rparen, ...)) return false;` and no other return
    sp_expect(.RPAREN, "expected ')' in callsites");
}

// validateEndOfIndex
validate_end_of_index :: () {
    if !sp_state.index return;
    if sp_state.fwd_vis.count {
        e := sp_state.fwd_vis[0];
        sp_error_at(e.refs[0].loc, "use of undefined summary '^%'", e.id);
    }
    if sp_state.fwd_aliasees.count {
        e := sp_state.fwd_aliasees[0];
        sp_error_at(e.refs[0].loc, "use of undefined summary '^%'", e.id);
    }
    if sp_state.fwd_type_ids.count {
        e := sp_state.fwd_type_ids[0];
        sp_error_at(e.refs[0].loc, "use of undefined type id summary '^%'", e.id);
    }
}
