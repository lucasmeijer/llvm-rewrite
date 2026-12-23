// Summary entries (`^N = ...`) of textual IR. Port of llvm/lib/AsmParser/LLParser.cpp: parseSummaryEntry,
// skipModuleSummaryEntry, and, for opt -disable-upgrade-debug-info (parseAssemblyFileWithIndex), the index
// parsers (parseModuleEntry, parseGVEntry, parseFunctionSummary, parseVariableSummary, parseAliasSummary,
// parseTypeIdEntry, parseTypeIdCompatibleVtableEntry and what they call) with LLParser's error messages, and
// validateEndOfIndex. The parsed index itself is not kept: opt never prints it (only -module-summary prints a
// summary, one it builds from the module).
import std;
import ir;
import bignum;
import lexer;

var sp_with_index = false;         // parseAssemblyFileWithIndex (opt -disable-upgrade-debug-info)

// NumberedValueInfos / the forward references: ID -> source position of the first reference (-1 = none)
var sp_defined: bool[>..];         // ^N defined as a gv entry
var sp_fwd_vi: i64[>..];           // ForwardRefValueInfos
var sp_fwd_alias: i64[>..];        // ForwardRefAliasees
var sp_fwd_tid: i64[>..];          // ForwardRefTypeIds

fn sp_is_defined(id: i64) -> bool { id < sp_defined.len && sp_defined[id] }

fn sp_expect(c: u8, msg: const u8[:]) { if !tok_punct(c) { perr(msg); } lex(); }
fn sp_eat(c: u8) -> bool { if tok_punct(c) { lex(); return true; } return false; }
fn sp_expect_kw(k: const u8[:], msg: const u8[:]) { if !tok_is(k) { perr(msg); } lex(); }
// kw ':' (the summary grammar's "tag:" pairs)
fn sp_tag(k: const u8[:], msg: const u8[:]) { sp_expect_kw(k, msg); sp_expect(':', "expected ':' here"); }

// APSInt value limited to 64 bits (getLimitedValue)
fn sp_tok_u64() -> u64 {
    for k in 2..tnum.len { if tnum[k] != 0 { return 0xFFFFFFFFFFFFFFFF; } }
    return bn_word(tnum, 0);
}
fn sp_uint64() -> u64 {
    if tk != T_INT || tneg { perr("expected integer"); }
    let v = sp_tok_u64();
    lex();
    return v;
}
fn sp_uint32() -> u64 {
    if tk != T_INT || tneg { perr("expected integer"); }
    let v = sp_tok_u64();
    if v > 0xFFFFFFFF { perr("expected 32-bit integer (too large)"); }
    lex();
    return v;
}
fn sp_flag() { if tk != T_INT || tneg { perr("expected integer"); } lex(); }
fn sp_string() { if tk != T_STR { perr("expected string constant"); } lex(); }

fn sp_add_fwd(map: i64[>..]&, id: i64, loc: i64) {
    while map.len <= id { map.push(-1); }
    if map[id] < 0 { map[id] = loc; }
}
fn sp_resolve(map: i64[>..]&, id: i64) { if id < map.len { map[id] = -1; } }

// parseGVReference: [readonly | writeonly] ^N; a forward reference when ^N is not defined yet
fn sp_gv_ref(loc: i64, kind: i64) {
    if tok_is("readonly") { lex(); } else if tok_is("writeonly") { lex(); }
    if tk != T_CARET { perr("expected GV ID"); }
    let id = tuint;
    lex();
    if !sp_is_defined(id) {
        if kind == 0 { sp_add_fwd(sp_fwd_vi, id, loc); }
        else { sp_add_fwd(sp_fwd_alias, id, loc); }
    }
}

// parseModuleEntry
fn sp_module_entry() {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    sp_tag("path", "expected 'path' here");
    sp_string();
    sp_expect(',', "expected ',' here");
    sp_tag("hash", "expected 'hash' here");
    sp_expect('(', "expected '(' here");
    for k in 5 {
        if k > 0 { sp_expect(',', "expected ',' here"); }
        sp_uint32();
    }
    sp_expect(')', "expected ')' here");
    sp_expect(')', "expected ')' here");
}

// parseTypeTestResolution
fn sp_type_test_resolution() {
    sp_tag("typeTestRes", "expected 'typeTestRes' here");
    sp_expect('(', "expected '(' here");
    sp_tag("kind", "expected 'kind' here");
    if !(tok_is("unknown") || tok_is("unsat") || tok_is("byteArray") || tok_is("inline") || tok_is("single") || tok_is("allOnes")) {
        perr("unexpected TypeTestResolution kind");
    }
    lex();
    sp_expect(',', "expected ',' here");
    sp_tag("sizeM1BitWidth", "expected 'sizeM1BitWidth' here");
    sp_uint32();
    while sp_eat(',') {
        if tok_is("alignLog2") || tok_is("sizeM1") || tok_is("inlineBits") { lex(); sp_expect(':', "expected ':'"); sp_uint64(); }
        else if tok_is("bitMask") { lex(); sp_expect(':', "expected ':'"); sp_uint32(); }
        else { perr("expected optional TypeTestResolution field"); }
    }
    sp_expect(')', "expected ')' here");
}

// parseArgs
fn sp_args() {
    sp_tag("args", "expected 'args' here");
    sp_expect('(', "expected '(' here");
    loop { sp_uint64(); if !sp_eat(',') { break; } }
    sp_expect(')', "expected ')' here");
}

// parseOptionalResByArg
fn sp_res_by_arg() {
    sp_tag("resByArg", "expected 'resByArg' here");
    sp_expect('(', "expected '(' here");
    loop {
        sp_args();
        sp_expect(',', "expected ',' here");
        sp_tag("byArg", "expected 'byArg here");
        sp_expect('(', "expected '(' here");
        sp_tag("kind", "expected 'kind' here");
        if !(tok_is("indir") || tok_is("uniformRetVal") || tok_is("uniqueRetVal") || tok_is("virtualConstProp")) {
            perr("unexpected WholeProgramDevirtResolution::ByArg kind");
        }
        lex();
        while sp_eat(',') {
            if tok_is("info") { lex(); sp_expect(':', "expected ':' here"); sp_uint64(); }
            else if tok_is("byte") || tok_is("bit") { lex(); sp_expect(':', "expected ':' here"); sp_uint32(); }
            else { perr("expected optional whole program devirt field"); }
        }
        sp_expect(')', "expected ')' here");
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' here");
}

// parseWpdRes
fn sp_wpd_res() {
    sp_tag("wpdRes", "expected 'wpdRes' here");
    sp_expect('(', "expected '(' here");
    sp_tag("kind", "expected 'kind' here");
    if !(tok_is("indir") || tok_is("singleImpl") || tok_is("branchFunnel")) { perr("unexpected WholeProgramDevirtResolution kind"); }
    lex();
    while sp_eat(',') {
        if tok_is("singleImplName") { lex(); sp_expect(':', "expected ':' here"); sp_string(); }
        else if tok_is("resByArg") { sp_res_by_arg(); }
        else { perr("expected optional WholeProgramDevirtResolution field"); }
    }
    sp_expect(')', "expected ')' here");
}

// parseTypeIdSummary
fn sp_type_id_summary() {
    sp_tag("summary", "expected 'summary' here");
    sp_expect('(', "expected '(' here");
    sp_type_test_resolution();
    if sp_eat(',') {
        // parseOptionalWpdResolutions
        sp_tag("wpdResolutions", "expected 'wpdResolutions' here");
        sp_expect('(', "expected '(' here");
        loop {
            sp_expect('(', "expected '(' here");
            sp_tag("offset", "expected 'offset' here");
            sp_uint64();
            sp_expect(',', "expected ',' here");
            sp_wpd_res();
            sp_expect(')', "expected ')' here");
            if !sp_eat(',') { break; }
        }
        sp_expect(')', "expected ')' here");
    }
    sp_expect(')', "expected ')' here");
}

// parseTypeIdEntry
fn sp_type_id_entry(id: i64) {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    sp_tag("name", "expected 'name' here");
    sp_string();
    sp_expect(',', "expected ',' here");
    sp_type_id_summary();
    sp_expect(')', "expected ')' here");
    sp_resolve(sp_fwd_tid, id);
}

// parseTypeIdCompatibleVtableEntry
fn sp_type_id_compatible_vtable_entry(id: i64) {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    sp_tag("name", "expected 'name' here");
    sp_string();
    sp_expect(',', "expected ',' here");
    sp_tag("summary", "expected 'summary' here");
    sp_expect('(', "expected '(' here");
    loop {
        sp_expect('(', "expected '(' here");
        sp_tag("offset", "expected 'offset' here");
        sp_uint64();
        sp_expect(',', "expected ',' here");
        sp_gv_ref(ts, 0);
        sp_expect(')', "expected ')' in call");
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' here");
    sp_expect(')', "expected ')' here");
    sp_resolve(sp_fwd_tid, id);
}

// parseModuleReference
fn sp_module_ref() {
    sp_tag("module", "expected 'module' here");
    if tk != T_CARET { perr("expected module ID"); }
    lex();
}

// parseGVFlags
fn sp_gv_flags() {
    sp_tag("flags", "expected 'flags' here");
    sp_expect('(', "expected '(' here");
    loop {
        if tok_is("linkage") {
            lex(); sp_expect(':', "expected ':'");
            lex();    // parseOptionalLinkageAux: whatever the token is
        } else if tok_is("visibility") {
            lex(); sp_expect(':', "expected ':'");
            if tok_is("default") || tok_is("hidden") || tok_is("protected") { lex(); }
        } else if tok_is("notEligibleToImport") || tok_is("live") || tok_is("dsoLocal") || tok_is("canAutoHide") ||
                  tok_is("noRenameOnPromotion") {
            lex(); sp_expect(':', "expected ':'"); sp_flag();
        } else if tok_is("importType") {
            lex(); sp_expect(':', "expected ':'");
            if !tok_is("definition") && !tok_is("declaration") { perr("unknown import kind. Expect definition or declaration."); }
            lex();
        } else {
            perr("expected gv flag type");
        }
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' here");
}

// parseGVarFlags
fn sp_gvar_flags() {
    sp_tag("varFlags", "expected 'varFlags' here");
    sp_expect('(', "expected '(' here");
    loop {
        if tok_is("readonly") || tok_is("writeonly") || tok_is("constant") || tok_is("vcall_visibility") {
            lex(); sp_expect(':', "expected ':'"); sp_flag();
        } else {
            perr("expected gvar flag type");
        }
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' here");
}

// parseOptionalRefs
fn sp_refs() {
    lex();
    sp_expect(':', "expected ':' in refs");
    sp_expect('(', "expected '(' in refs");
    loop { sp_gv_ref(ts, 0); if !sp_eat(',') { break; } }
    sp_expect(')', "expected ')' in refs");
}

// parseOptionalFFlags
fn sp_fflags() {
    lex();
    sp_expect(':', "expected ':' in funcFlags");
    sp_expect('(', "expected '(' in funcFlags");
    loop {
        if tok_is("readNone") || tok_is("readOnly") || tok_is("noRecurse") || tok_is("returnDoesNotAlias") ||
           tok_is("noInline") || tok_is("alwaysInline") || tok_is("noUnwind") || tok_is("mayThrow") ||
           tok_is("hasUnknownCall") || tok_is("mustBeUnreachable") {
            lex(); sp_expect(':', "expected ':'"); sp_flag();
        } else {
            perr("expected function flag type");
        }
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' in funcFlags");
}

// parseOptionalCalls
fn sp_calls() {
    lex();
    sp_expect(':', "expected ':' in calls");
    sp_expect('(', "expected '(' in calls");
    loop {
        sp_expect('(', "expected '(' in call");
        sp_expect_kw("callee", "expected 'callee' in call");
        sp_expect(':', "expected ':'");
        sp_gv_ref(ts, 0);
        while sp_eat(',') {
            if tok_is("hotness") {
                lex(); sp_expect(':', "expected ':'");
                if !(tok_is("unknown") || tok_is("cold") || tok_is("none") || tok_is("hot") || tok_is("critical")) {
                    perr("invalid call edge hotness");
                }
                lex();
            } else if tok_is("relbf") {
                lex(); sp_expect(':', "expected ':'"); sp_uint32();
            } else if tok_is("tail") {
                lex(); sp_expect(':', "expected ':'"); sp_flag();
            } else {
                perr("expected hotness, relbf, or tail");
            }
        }
        sp_expect(')', "expected ')' in call");
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' in calls");
}

// parseVFuncId
fn sp_vfunc_id() {
    sp_expect_kw("vFuncId", "expected 'vFuncId' here");
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    if tk == T_CARET {
        let id = tuint;
        sp_add_fwd(sp_fwd_tid, id, ts);
        lex();
    } else {
        sp_tag("guid", "expected 'guid' here");
        sp_uint64();
    }
    sp_expect(',', "expected ',' here");
    sp_tag("offset", "expected 'offset' here");
    sp_uint64();
    sp_expect(')', "expected ')' here");
}

// parseOptionalTypeIdInfo
fn sp_type_id_info() {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' in typeIdInfo");
    loop {
        if tok_is("typeTests") {
            lex();
            sp_expect(':', "expected ':' here");
            sp_expect('(', "expected '(' in typeIdInfo");
            loop {
                if tk == T_CARET { sp_add_fwd(sp_fwd_tid, tuint, ts); lex(); }
                else { sp_uint64(); }
                if !sp_eat(',') { break; }
            }
            sp_expect(')', "expected ')' in typeIdInfo");
        } else if tok_is("typeTestAssumeVCalls") || tok_is("typeCheckedLoadVCalls") {
            lex();
            sp_expect(':', "expected ':' here");
            sp_expect('(', "expected '(' here");
            loop { sp_vfunc_id(); if !sp_eat(',') { break; } }
            sp_expect(')', "expected ')' here");
        } else if tok_is("typeTestAssumeConstVCalls") || tok_is("typeCheckedLoadConstVCalls") {
            lex();
            sp_expect(':', "expected ':' here");
            sp_expect('(', "expected '(' here");
            loop {
                sp_expect('(', "expected '(' here");
                sp_vfunc_id();
                if sp_eat(',') { sp_args(); }
                sp_expect(')', "expected ')' here");
                if !sp_eat(',') { break; }
            }
            sp_expect(')', "expected ')' here");
        } else {
            perr("invalid typeIdInfo list type");
        }
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' in typeIdInfo");
}

// parseParamAccessOffset: offset: [lo, hi]
fn sp_param_offset() {
    sp_tag("offset", "expected 'offset' here");
    sp_expect('[', "expected '[' here");
    if tk != T_INT { perr("expected integer"); }
    lex();
    sp_expect(',', "expected ',' here");
    if tk != T_INT { perr("expected integer"); }
    lex();
    sp_expect(']', "expected ']' here");
}
fn sp_param_no() { sp_tag("param", "expected 'param' here"); sp_uint64(); }

// parseOptionalParamAccesses
fn sp_params() {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    loop {
        sp_expect('(', "expected '(' here");
        sp_param_no();
        sp_expect(',', "expected ',' here");
        sp_param_offset();
        if sp_eat(',') {
            sp_tag("calls", "expected 'calls' here");
            sp_expect('(', "expected '(' here");
            loop {
                sp_expect('(', "expected '(' here");
                sp_tag("callee", "expected 'callee' here");
                sp_gv_ref(ts, 0);
                sp_expect(',', "expected ',' here");
                sp_param_no();
                sp_expect(',', "expected ',' here");
                sp_param_offset();
                sp_expect(')', "expected ')' here");
                if !sp_eat(',') { break; }
            }
            sp_expect(')', "expected ')' here");
        }
        sp_expect(')', "expected ')' here");
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' here");
}

fn sp_alloc_type() {
    if !(tok_is("none") || tok_is("notcold") || tok_is("cold") || tok_is("hot")) { perr("invalid alloc type"); }
    lex();
}
fn sp_stack_ids(msg: const u8[:]) {
    sp_expect_kw("stackIds", msg);
    sp_expect(':', "expected ':'");
    sp_expect('(', "expected '(' in stackIds");
    if !tok_punct(')') { loop { sp_uint64(); if !sp_eat(',') { break; } } }
    sp_expect(')', "expected ')' in stackIds");
}

// parseOptionalAllocs / parseMemProfs
fn sp_allocs() {
    lex();
    sp_expect(':', "expected ':' in allocs");
    sp_expect('(', "expected '(' in allocs");
    loop {
        sp_expect('(', "expected '(' in alloc");
        sp_expect_kw("versions", "expected 'versions' in alloc");
        sp_expect(':', "expected ':'");
        sp_expect('(', "expected '(' in versions");
        loop { sp_alloc_type(); if !sp_eat(',') { break; } }
        sp_expect(')', "expected ')' in versions");
        sp_expect(',', "expected ',' in alloc");
        // parseMemProfs (asserts the memProf keyword)
        if !tok_is("memProf") { perr("expected 'memProf' in alloc"); }
        lex();
        sp_expect(':', "expected ':' in memprof");
        sp_expect('(', "expected '(' in memprof");
        loop {
            sp_expect('(', "expected '(' in memprof");
            sp_expect_kw("type", "expected 'type' in memprof");
            sp_expect(':', "expected ':'");
            sp_alloc_type();
            sp_expect(',', "expected ',' in memprof");
            sp_stack_ids("expected 'stackIds' in memprof");
            sp_expect(')', "expected ')' in memprof");
            if !sp_eat(',') { break; }
        }
        sp_expect(')', "expected ')' in memprof");
        sp_expect(')', "expected ')' in alloc");
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' in allocs");
}

// parseOptionalCallsites
fn sp_callsites() {
    lex();
    sp_expect(':', "expected ':' in callsites");
    sp_expect('(', "expected '(' in callsites");
    loop {
        sp_expect('(', "expected '(' in callsite");
        sp_expect_kw("callee", "expected 'callee' in callsite");
        sp_expect(':', "expected ':'");
        let loc = ts;
        if tok_is("null") { lex(); } else { sp_gv_ref(loc, 0); }
        sp_expect(',', "expected ',' in callsite");
        sp_expect_kw("clones", "expected 'clones' in callsite");
        sp_expect(':', "expected ':'");
        sp_expect('(', "expected '(' in clones");
        loop { sp_uint32(); if !sp_eat(',') { break; } }
        sp_expect(')', "expected ')' in clones");
        sp_expect(',', "expected ',' in callsite");
        sp_stack_ids("expected 'stackIds' in callsite");
        sp_expect(')', "expected ')' in callsite");
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' in callsites");
}

// parseOptionalVTableFuncs
fn sp_vtable_funcs() {
    lex();
    sp_expect(':', "expected ':' in vTableFuncs");
    sp_expect('(', "expected '(' in vTableFuncs");
    loop {
        sp_expect('(', "expected '(' in vTableFunc");
        sp_expect_kw("virtFunc", "expected 'callee' in vTableFunc");
        sp_expect(':', "expected ':'");
        sp_gv_ref(ts, 0);
        sp_expect(',', "expected comma");
        sp_expect_kw("offset", "expected offset");
        sp_expect(':', "expected ':'");
        sp_uint64();
        sp_expect(')', "expected ')' in vTableFunc");
        if !sp_eat(',') { break; }
    }
    sp_expect(')', "expected ')' in vTableFuncs");
}

// parseFunctionSummary / parseVariableSummary / parseAliasSummary
fn sp_function_summary() {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    sp_module_ref();
    sp_expect(',', "expected ',' here");
    sp_gv_flags();
    sp_expect(',', "expected ',' here");
    sp_tag("insts", "expected 'insts' here");
    sp_uint32();
    while sp_eat(',') {
        if tok_is("funcFlags") { sp_fflags(); }
        else if tok_is("calls") { sp_calls(); }
        else if tok_is("typeIdInfo") { sp_type_id_info(); }
        else if tok_is("refs") { sp_refs(); }
        else if tok_is("params") { sp_params(); }
        else if tok_is("allocs") { sp_allocs(); }
        else if tok_is("callsites") { sp_callsites(); }
        else { perr("expected optional function summary field"); }
    }
    sp_expect(')', "expected ')' here");
}
fn sp_variable_summary() {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    sp_module_ref();
    sp_expect(',', "expected ',' here");
    sp_gv_flags();
    sp_expect(',', "expected ',' here");
    sp_gvar_flags();
    while sp_eat(',') {
        if tok_is("vTableFuncs") { sp_vtable_funcs(); }
        else if tok_is("refs") { sp_refs(); }
        else { perr("expected optional variable summary field"); }
    }
    sp_expect(')', "expected ')' here");
}
fn sp_alias_summary() {
    let loc = ts;
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    sp_module_ref();
    sp_expect(',', "expected ',' here");
    sp_gv_flags();
    sp_expect(',', "expected ',' here");
    sp_tag("aliasee", "expected 'aliasee' here");
    if tok_is("null") { lex(); } else { sp_gv_ref(loc, 1); }
    sp_expect(')', "expected ')' here");
}

// parseGVEntry (+ addGlobalValueToIndex's name lookup in the module)
fn sp_gv_entry(id: i64) {
    lex();
    sp_expect(':', "expected ':' here");
    sp_expect('(', "expected '(' here");
    let loc = ts;
    var name: u8[>..] = [];
    var named = false;
    if tok_is("name") {
        lex();
        sp_expect(':', "expected ':' here");
        if tk != T_STR { perr("expected string constant"); }
        name.append(tstr);
        named = true;
        lex();
    } else if tok_is("guid") {
        lex();
        sp_expect(':', "expected ':' here");
        sp_uint64();
    } else {
        perr("expected name or guid tag");
    }
    if sp_eat(',') {
        sp_tag("summaries", "expected 'summaries' here");
        sp_expect('(', "expected '(' here");
        loop {
            if tok_is("function") { sp_function_summary(); }
            else if tok_is("variable") { sp_variable_summary(); }
            else if tok_is("alias") { sp_alias_summary(); }
            else { perr("expected summary type"); }
            // addGlobalValueToIndex for this summary
            sp_add_gv(named, name, id, loc);
            if !sp_eat(',') { break; }
        }
        sp_expect(')', "expected ')' here");
        sp_expect(')', "expected ')' here");
        return;
    }
    sp_expect(')', "expected ')' here");
    sp_add_gv(named, name, id, loc);
}

fn sp_add_gv(named: bool, name: const u8[:], id: i64, loc: i64) {
    if named && symtab_lookup(modules[cur_module].symtab, intern(name)) < 0 {
        perr_at(loc, str("Reference to undefined global \"", name, "\""));
    }
    sp_resolve(sp_fwd_vi, id);
    sp_resolve(sp_fwd_alias, id);
    while sp_defined.len <= id { sp_defined.push(false); }
    sp_defined[id] = true;
}

// parseSummaryEntry; the current token is ^N
fn parse_summary_entry() {
    let id = tuint;
    ignore_colon = true;
    lex();
    sp_expect('=', "expected '=' here");
    if !sp_with_index {
        // skipModuleSummaryEntry
        if !(tok_is("gv") || tok_is("module") || tok_is("typeid") || tok_is("typeidCompatibleVTable") || tok_is("flags") || tok_is("blockcount")) {
            perr("Expected 'gv', 'module', 'typeid', 'typeidCompatibleVTable', 'flags' or 'blockcount' at the start of summary entry");
        }
        // like LLParser, the skip path returns without resetting IgnoreColonInIdentifiers: the rest of the
        // file lexes "name:" as an identifier and ':'
        if tok_is("flags") || tok_is("blockcount") {
            lex();
            sp_expect(':', "expected ':' here");
            sp_uint64();
            return;
        }
        lex();
        sp_expect(':', "expected ':' at start of summary entry");
        sp_expect('(', "expected '(' at start of summary entry");
        var open: i64 = 1;
        loop {
            if tk == T_EOF { perr("found end of file while parsing summary entry"); }
            if tok_punct('(') { open++; }
            else if tok_punct(')') { open--; }
            lex();
            if open == 0 { break; }
        }
        return;
    }
    if tok_is("gv") { sp_gv_entry(id); }
    else if tok_is("module") { sp_module_entry(); }
    else if tok_is("typeid") { sp_type_id_entry(id); }
    else if tok_is("typeidCompatibleVTable") { sp_type_id_compatible_vtable_entry(id); }
    else if tok_is("flags") || tok_is("blockcount") {
        // parseSummaryIndexFlags / parseBlockCount
        lex();
        sp_expect(':', "expected ':' here");
        sp_uint64();
    } else {
        perr("unexpected summary kind");
    }
    ignore_colon = false;
}

// validateEndOfIndex: the smallest ID still forward referenced
fn sp_first_unresolved(map: i64[>..]&) -> i64 {
    for id in map.len { if map[id] >= 0 { return id; } }
    return -1;
}
fn summary_validate_end_of_index() {
    if !sp_with_index { return; }
    var id = sp_first_unresolved(sp_fwd_vi);
    if id >= 0 { perr_at(sp_fwd_vi[id], str("use of undefined summary '^", id, "'")); }
    id = sp_first_unresolved(sp_fwd_alias);
    if id >= 0 { perr_at(sp_fwd_alias[id], str("use of undefined summary '^", id, "'")); }
    id = sp_first_unresolved(sp_fwd_tid);
    if id >= 0 { perr_at(sp_fwd_tid[id], str("use of undefined type id summary '^", id, "'")); }
}
