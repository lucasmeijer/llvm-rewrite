// Optimization remarks printed to stderr: the -pass-remarks / -pass-remarks-missed / -pass-remarks-analysis
// filters (llvm/lib/IR/DiagnosticHandler.cpp: PassRemarksOpt, isPassedOptRemarkEnabled / isMissedOptRemarkEnabled /
// isAnalysisRemarkEnabled / isAnyRemarkEnabled), OptimizationRemark*::isEnabled and AlwaysPrint, the printed form
// (llvm/lib/IR/DiagnosticInfo.cpp: DiagnosticInfoOptimizationBase::print, getLocationStr, DiagnosticLocation;
// LLVMContext::diagnose: "remark: " prefix), hotness (llvm/lib/Analysis/OptimizationRemarkEmitter.cpp:
// computeHotness, the -pass-remarks-hotness-threshold check of emit; -pass-remarks-with-hotness).
//
// The filters are regexes matched anywhere in the pass name. We accept only a plain pass name as the filter,
// and only the names of passes whose remark sites are ported (rm_ported_pass), so a pass that would print a
// remark we do not port is never selected. Remarks are appended to errbuf (flushed at exit), in emission order.
import std;
import ir;
import flags;
import dinfo;
import psi;

let RK_PASSED = 0;
let RK_MISSED = 1;
let RK_ANALYSIS = 2;
// OptimizationRemarkAnalysisFPCommute / OptimizationRemarkAnalysisAliasing: analysis remarks (the same filter and
// text) with their own YAML tags
let RK_ANALYSIS_FP_COMMUTE = 3;
let RK_ANALYSIS_ALIASING = 4;
// DiagnosticInfoOptimizationFailure (transform-warning): a warning, always printed
let RK_FAILURE = 5;

// the filter of each kind (an interned string id, -1 = not given)
var rm_filter_ids: i32[3] = [-1, -1, -1];
// LLVMContext::getDiagnosticsHotnessRequested (-pass-remarks-with-hotness, or a nonzero
// -pass-remarks-hotness-threshold: setupLLVMOptimizationRemarks) and the threshold (default 0)
var rm_with_hotness: bool = false;
var rm_hotness_threshold: u64 = 0;

// the passes whose remark sites are ported
fn rm_ported_pass(p: const u8[:]) -> bool {
    return p == "loop-vectorize" || p == "vplan" || p == "transform-warning" || p == "wholeprogramdevirt" ||
        p == "loop-unroll-and-jam" || p == "hotcoldsplit" || p == "partial-inlining" || p == "iroutliner" ||
        p == "lower-allow-check" || p == "sample-profile";
}

// opt's -pass-remarks*=<filter> (kind RK_*); false if the filter is not supported
fn rm_set_filter(kind: i64, pattern: const u8[:]) -> bool {
    if !rm_ported_pass(pattern) { return false; }
    rm_filter_ids[kind] = intern(pattern);
    opt_remarks_enabled = true;
    return true;
}

fn rm_contains(hay: const u8[:], needle: const u8[:]) -> bool {
    if needle.len > hay.len { return false; }
    for s in (hay.len - needle.len + 1) {
        if hay[s..s + needle.len] == needle { return true; }
    }
    return false;
}
// DiagnosticHandler::is*RemarkEnabled(PassName): the filter (a plain name) matches anywhere in PassName
fn rm_filter_matches(kind: i64, pass: const u8[:]) -> bool {
    let id = rm_filter_ids[kind];
    return id >= 0 && rm_contains(pass, sbytes(id));
}
// OptimizationRemark / OptimizationRemarkMissed / OptimizationRemarkAnalysis::isEnabled (an analysis remark of
// pass AlwaysPrint, "", always prints)
// With a remark file every remark is built (the streamer takes them all); rm_stderr_enabled is the stderr part.
fn rm_enabled(kind: i64, pass: const u8[:]) -> bool { rm_yaml || rm_stderr_enabled(kind, pass) }
fn rm_stderr_enabled(kind: i64, pass: const u8[:]) -> bool {
    if kind == RK_ANALYSIS && pass.len == 0 { return true; }
    return rm_filter_matches(kind, pass);
}
// OptimizationRemarkEmitter::allowExtraAnalysis(PassName): a remark streamer, or isAnyRemarkEnabled(PassName)
fn rm_allow_extra_analysis(pass: const u8[:]) -> bool {
    if rm_yaml { return true; }
    return rm_filter_matches(RK_PASSED, pass) || rm_filter_matches(RK_MISSED, pass) || rm_filter_matches(RK_ANALYSIS, pass);
}

// DILocation::getFile (DIScope::getFile: a DIFile scope is its own file)
fn rm_loc_file(dl: i32) -> i32 {
    let sc = di_slot(dl, "scope");
    if sc < 0 { return -1; }
    if di_kind(sc) == DIK_FILE { return sc; }
    return di_slot(sc, "file");
}
// DiagnosticInfoOptimizationBase::Argument(Key, DebugLoc): "file:line:col" or "<UNKNOWN LOCATION>"
fn rm_debug_loc_arg(dl: i32, out: u8[>..]&) {
    if dl < 0 { out.append("<UNKNOWN LOCATION>"); return; }
    let f = rm_loc_file(dl);
    if f >= 0 { out.append(di_str(f, "filename")); }
    format(out, ":", di_int(dl, "line"), ":", di_int(dl, "column"));
}

// OptimizationRemarkEmitter: the hotness of the code-region blocks comes from the BFI computed when the emitter was
// created (before the pass changes the function); rm_begin_function takes that snapshot
var rm_hot_fn: i32 = -1;
var rm_hot: HMap;
fn rm_begin_function(fv: i32) {
    rm_hot_fn = -1;
    if !rm_with_hotness { return; }
    rm_hot = hm_new();
    rm_hot_fn = fv;
    var b = func_entry(fv);
    while b >= 0 {
        let ok, c = bfi_block_profile_count(b);
        if ok { hm_put(rm_hot, b as u64, c as! i64); }
        b = block_next(b);
    }
}
fn rm_hotness(bb: i32) -> bool, u64 {
    if bb < 0 || rm_hot_fn < 0 || block_func(bb) != rm_hot_fn { return false, 0; }
    let ok, ec = fn_entry_count(rm_hot_fn);
    if !ok { return false, 0; }
    // a block created after the snapshot has no BFI node: frequency 0
    return true, hm_get(rm_hot, bb as u64, 0) as! u64;
}

// OptimizationRemarkEmitter::emit + LLVMContext::diagnose: "remark: <file>:<line>:<col>: <msg>[ (hotness: N)]".
// dl is the remark's DILocation (or -1), bb its code region (for hotness). The caller checked rm_enabled.
fn rm_emit(dl: i32, bb: i32, msg: const u8[:]) {
    if rm_yaml { fatal("YAML remark files (-pass-remarks-output) with a remark whose arguments are not ported are not supported yet"); }
    let hok, h = rm_hotness(bb);
    if (if hok { h } else { 0 }) < rm_hotness_threshold { return; }
    var s: u8[>..] = [];
    s.append("remark: ");
    let f = if dl < 0 { -1 } else { rm_loc_file(dl) };
    if f < 0 { s.append("<unknown>:0:0"); }
    else { s.append(di_str(f, "filename")); format(s, ":", di_int(dl, "line"), ":", di_int(dl, "column")); }
    s.append(": ");
    s.append(msg);
    if hok { format(s, " (hotness: ", h, ")"); }
    s.push('\n');
    errbuf.append(s);
}

// ---------------------------------------------------------------------------------------------
// YAML remark files (-pass-remarks-output=<file>): LLVMRemarkStreamer (llvm/lib/IR/LLVMRemarkStreamer.cpp: every
// optimization remark reaches it, before the stderr filters; -pass-remarks-filter), RemarkStreamer::toRemark, and
// the YAMLRemarkSerializer (llvm/lib/Remarks/YAMLRemarkSerializer.cpp) on yaml::Output
// (llvm/lib/Support/YAMLTraits.cpp: the state stack, padding, columns, needsQuotes, block scalars).
//
// A remark is built argument by argument (rm_start, rm_str / rm_nv, rm_finish): one argument per `<<` of LLVM's
// source. The text form (rm_emit) is the concatenation; only remarks built this way can go to a file, so rm_emit
// fails loudly while a file is requested.

var rm_yaml: bool = false;           // a remark file was requested
var rm_yaml_path: u8[>..];
var rm_yaml_filter: i32 = -1;        // -pass-remarks-filter (a plain name, matched anywhere)
var rm_yaml_out: u8[>..];

// with a file, every remark is enabled (ORE::enabled, allowExtraAnalysis)
fn rm_yaml_takes(pass: const u8[:]) -> bool {
    if !rm_yaml { return false; }
    return rm_yaml_filter < 0 || rm_contains(pass, sbytes(rm_yaml_filter));
}

// the remark being built
var rb_kind: i64 = 0;
var rb_pass: i32 = -1;
var rb_name: i32 = -1;
var rb_dl: i32 = -1;
var rb_bb: i32 = -1;
var rb_key: i32[>..<];
var rb_val: i32[>..<];
var rb_adl: i32[>..<];
// OptimizationRemark*(PassName, RemarkName, Loc, CodeRegion)
fn rm_start(kind: i64, pass: const u8[:], name: const u8[:], dl: i32, bb: i32) {
    rb_kind = kind;
    rb_pass = intern(pass);
    rb_name = intern(name);
    rb_dl = dl;
    rb_bb = bb;
    rb_key.clear(); rb_val.clear(); rb_adl.clear();
}
// << "text"
fn rm_str(s: const u8[:]) { rm_nv("String", s, -1); }
// << ore::NV(Key, Value) with the value's location (-1: none)
fn rm_nv(key: const u8[:], val: const u8[:], dl: i32) { rb_key.push(intern(key)); rb_val.push(intern(val)); rb_adl.push(dl); }
// ORE.emit: the hotness threshold, the file (when requested and the filter takes the pass), then stderr when the
// -pass-remarks* filter of the kind matches
fn rm_finish() {
    let hok, h = rm_hotness(rb_bb);
    if (if hok { h } else { 0 }) < rm_hotness_threshold { return; }
    let pass = sbytes(rb_pass);
    if rm_yaml_takes(pass) { rm_yaml_remark(hok, h); }
    if rm_stderr_enabled(if rb_kind >= RK_ANALYSIS { RK_ANALYSIS } else { rb_kind }, pass) {
        var msg: u8[>..] = [];
        for v in rb_val { msg.append(sbytes(v)); }
        rm_emit_text(rb_dl, hok, h, msg);
    }
}
fn rm_emit_text(dl: i32, hok: bool, h: u64, msg: const u8[:]) {
    var s: u8[>..] = [];
    s.append("remark: ");
    let f = if dl < 0 { -1 } else { rm_loc_file(dl) };
    if f < 0 { s.append("<unknown>:0:0"); }
    else { s.append(di_str(f, "filename")); format(s, ":", di_int(dl, "line"), ":", di_int(dl, "column")); }
    s.append(": ");
    s.append(msg);
    if hok { format(s, " (hotness: ", h, ")"); }
    s.push('\n');
    errbuf.append(s);
}

// yaml::Output
let RY_MAP_FIRST: i64 = 0;
let RY_MAP_OTHER: i64 = 1;
let RY_FMAP_FIRST: i64 = 2;
let RY_FMAP_OTHER: i64 = 3;
let RY_SEQ_FIRST: i64 = 4;
let RY_SEQ_OTHER: i64 = 5;
var ry_stack: i64[>..<];
var ry_pad: u8[>..];               // Padding
var ry_pad_before: u8[>..];        // PaddingBeforeContainer
var ry_col: i64 = 0;
var ry_col_flow: i64 = 0;          // ColumnAtMapFlowStart
let RY_WRAP: i64 = 70;
fn ry_top() -> i64 { ry_stack[ry_stack.len - 1] }
fn ry_set_top(s: i64) { ry_stack[ry_stack.len - 1] = s; }
fn ry_in_seq(s: i64) -> bool { s == RY_SEQ_FIRST || s == RY_SEQ_OTHER }
fn ry_in_fmap(s: i64) -> bool { s == RY_FMAP_FIRST || s == RY_FMAP_OTHER }
fn ry_set_pad(p: const u8[:]) { ry_pad.resize(0); ry_pad.append(p); }
fn ry_output(s: const u8[:]) { ry_col += s.len; rm_yaml_out.append(s); }
fn ry_output_eol(s: const u8[:]) {
    ry_output(s);
    if ry_stack.len == 0 || !ry_in_fmap(ry_top()) { ry_set_pad("\n"); }
}
fn ry_newline() { rm_yaml_out.push('\n'); ry_col = 0; }
fn ry_newline_check() {
    if ry_pad[..] != "\n" {
        var p: u8[>..] = [];
        p.append(ry_pad[..]);
        ry_output(p);
        ry_pad.resize(0);
        return;
    }
    ry_newline();
    ry_pad.resize(0);
    if ry_stack.len == 0 { return; }
    var indent = ry_stack.len - 1;
    var nested = false;
    var i = ry_stack.len - 1;
    let t = ry_stack[i];
    if ry_in_seq(t) { nested = true; indent++; }
    else if t == RY_MAP_FIRST || t == RY_FMAP_FIRST { nested = true; i--; }
    var dashes: i64 = 0;
    if nested {
        while i >= 0 {
            let s = ry_stack[i];
            if !ry_in_seq(s) { break; }
            dashes++;
            i--;
            if s != RY_SEQ_FIRST { break; }
        }
    }
    for k in dashes..indent { ry_output("  "); }
    for k in dashes { ry_output("- "); }
}
// yaml::needsQuotes: 0 none, 1 single, 2 double
fn ry_is_numeric(s: const u8[:]) -> bool {
    if s.len == 0 || s == "+" || s == "-" { return false; }
    if s == ".nan" || s == ".NaN" || s == ".NAN" { return true; }
    var t = if s[0] == '-' || s[0] == '+' { s[1..] } else { s };
    if t == ".inf" || t == ".Inf" || t == ".INF" { return true; }
    fn all_in(x: const u8[:], set: const u8[:]) -> bool { for c in x { if find(set, [c]) < 0 { return false; } } return true; }
    if s.len >= 2 && s[0] == '0' && s[1] == 'o' { return s.len > 2 && all_in(s[2..], "01234567"); }
    if s.len >= 2 && s[0] == '0' && s[1] == 'x' { return s.len > 2 && all_in(s[2..], "0123456789abcdefABCDEF"); }
    if t.len > 0 && t[0] == '.' && (t.len == 1 || !(t[1] >= '0' && t[1] <= '9')) { return false; }
    if t.len > 0 && (t[0] == 'e' || t[0] == 'E') { return false; }
    var k: i64 = 0;
    while k < t.len && t[k] >= '0' && t[k] <= '9' { k++; }
    if k == t.len { return true; }
    var exp = false;
    if t[k] == '.' {
        k++;
        while k < t.len && t[k] >= '0' && t[k] <= '9' { k++; }
        if k == t.len { return true; }
        if t[k] == 'e' || t[k] == 'E' { exp = true; k++; } else { return false; }
    } else if t[k] == 'e' || t[k] == 'E' { exp = true; k++; } else { return false; }
    if k == t.len { return false; }
    if t[k] == '+' || t[k] == '-' { k++; if k == t.len { return false; } }
    while k < t.len && t[k] >= '0' && t[k] <= '9' { k++; }
    return exp && k == t.len;
}
fn ry_needs_quotes(s: const u8[:], preserve: bool) -> i64 {
    if s.len == 0 { return 1; }
    var q: i64 = 0;
    fn sp(c: u8) -> bool { c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == 11 || c == 12 }
    if sp(s[0]) || sp(s[s.len - 1]) { q = 1; }
    if preserve {
        if s == "null" || s == "Null" || s == "NULL" || s == "~" { q = 1; }
        if s == "true" || s == "True" || s == "TRUE" || s == "false" || s == "False" || s == "FALSE" { q = 1; }
        if ry_is_numeric(s) { q = 1; }
    }
    if find("-?:\\,[]{}#&*!|>'\"%@`", [s[0]]) >= 0 { q = 1; }
    for c in s {
        if (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') { continue; }
        if c == '_' || c == '-' || c == '^' || c == '.' || c == ',' || c == ' ' || c == 9 { continue; }
        if c == 10 || c == 13 || c == 0x7F { return 2; }
        if c <= 0x1F { return 2; }
        if (c & 0x80) != 0 { return 2; }
        q = 1;
    }
    return q;
}
// Output::output(S, MustQuote)
fn ry_output_quoted(s: const u8[:], q: i64) {
    if q == 0 { ry_output(s); return; }
    if q == 2 {
        var e: u8[>..] = [];
        e.push('"');
        for c in s {
            if c == '\\' { e.append("\\\\"); }
            else if c == '"' { e.append("\\\""); }
            else if c == 0 { e.append("\\0"); }
            else if c == 7 { e.append("\\a"); }
            else if c == 8 { e.append("\\b"); }
            else if c == 9 { e.append("\\t"); }
            else if c == 10 { e.append("\\n"); }
            else if c == 11 { e.append("\\v"); }
            else if c == 12 { e.append("\\f"); }
            else if c == 13 { e.append("\\r"); }
            else if c == 0x1B { e.append("\\e"); }
            else if c < 0x20 {
                let hx = "0123456789ABCDEF";
                e.append("\\x");
                e.push(hx[(c >> 4) as i64]);
                e.push(hx[(c & 15) as i64]);
            }
            else if (c & 0x80) != 0 { fatal("YAML remarks: non-ASCII text in a double-quoted value is not supported yet"); }
            else { e.push(c); }
        }
        e.push('"');
        ry_output(e);
        return;
    }
    var e: u8[>..] = [];
    e.push('\'');
    for c in s { if c == '\'' { e.append("''"); } else { e.push(c); } }
    e.push('\'');
    ry_output(e);
}
fn ry_padded_key(k: const u8[:]) {
    ry_output_quoted(k, ry_needs_quotes(k, false));
    ry_output(":");
    if k.len < 16 {
        var p: u8[>..] = [];
        for x in (16 - k.len) { p.push(' '); }
        ry_set_pad(p);
    } else {
        ry_set_pad(" ");
    }
}
fn ry_flow_key(k: const u8[:]) {
    if ry_top() == RY_FMAP_OTHER { ry_output(", "); }
    if ry_col > RY_WRAP {
        ry_output("\n");
        for x in ry_col_flow { ry_output(" "); }
        ry_col = ry_col_flow;
        ry_output("  ");
    }
    ry_output_quoted(k, ry_needs_quotes(k, false));
    ry_output(": ");
}
// preflightKey (a required key or an optional one with a value)
fn ry_key(k: const u8[:]) {
    if ry_in_fmap(ry_top()) { ry_flow_key(k); } else { ry_newline_check(); ry_padded_key(k); }
}
fn ry_postflight_key() {
    if ry_top() == RY_MAP_FIRST { ry_set_top(RY_MAP_OTHER); }
    else if ry_top() == RY_FMAP_FIRST { ry_set_top(RY_FMAP_OTHER); }
}
fn ry_scalar(s: const u8[:], q: i64) {
    ry_newline_check();
    if s.len == 0 { ry_output_eol("''"); return; }
    ry_output_quoted(s, q);
    ry_output_eol("");
}
fn ry_block_scalar(s: const u8[:]) {
    if ry_stack.len > 0 { ry_newline_check(); }
    ry_output(" |");
    let indent = if ry_stack.len == 0 { 1 } else { ry_stack.len };
    // line_iterator(SkipBlanks = false): every line, a trailing newline ends the last one
    var st: i64 = 0;
    var k: i64 = 0;
    while st < s.len {
        k = st;
        while k < s.len && s[k] != '\n' { k++; }
        ry_newline();
        for x in indent { ry_output("  "); }
        ry_output(s[st..k]);
        st = k + 1;
    }
    ry_output_eol("");
}
fn ry_begin_mapping() { ry_stack.push(RY_MAP_FIRST); ry_pad_before.resize(0); ry_pad_before.append(ry_pad[..]); ry_set_pad("\n"); }
fn ry_end_mapping() {
    if ry_top() == RY_MAP_FIRST {
        ry_pad.resize(0); ry_pad.append(ry_pad_before[..]);
        ry_newline_check();
        ry_output("{}");
        ry_set_pad("\n");
    }
    ry_stack.pop();
}
fn ry_begin_flow_mapping() { ry_stack.push(RY_FMAP_FIRST); ry_newline_check(); ry_col_flow = ry_col; ry_output("{ "); }
fn ry_end_flow_mapping() { ry_stack.pop(); ry_output_eol(" }"); }
fn ry_begin_sequence() { ry_stack.push(RY_SEQ_FIRST); ry_pad_before.resize(0); ry_pad_before.append(ry_pad[..]); ry_set_pad("\n"); }
fn ry_end_sequence() {
    if ry_top() == RY_SEQ_FIRST { sbv_yaml_unported("an empty sequence"); }
    ry_stack.pop();
}
fn sbv_yaml_unported(what: const u8[:]) { fatal(str("YAML remarks: ", what, " is not supported yet")); }
fn ry_postflight_element() {
    if ry_top() == RY_SEQ_FIRST { ry_set_top(RY_SEQ_OTHER); }
}
// mapTag(Tag, true) of a top-level mapping
fn ry_map_tag(tag: const u8[:]) { ry_output(" "); ry_output(tag); }
fn ry_u64_str(v: u64) -> u8[>..] { var b: u8[>..] = []; format_u64_dec(b, v); return b; }
// the flow mapping { File: f, Line: n, Column: c } of a location
fn ry_location(dl: i32) {
    let f = rm_loc_file(dl);
    let file = if f >= 0 { di_str(f, "filename") } else { "" };
    ry_begin_flow_mapping();
    ry_key("File"); ry_scalar(file, ry_needs_quotes(file, true)); ry_postflight_key();
    let ln = ry_u64_str(di_int(dl, "line") as u64);
    ry_key("Line"); ry_scalar(ln, 0); ry_postflight_key();
    let cl = ry_u64_str(di_int(dl, "column") as u64);
    ry_key("Column"); ry_scalar(cl, 0); ry_postflight_key();
    ry_end_flow_mapping();
}
// YAMLRemarkSerializer::emit: one document
fn rm_yaml_remark(hok: bool, h: u64) {
    // beginDocuments, preflightDocument(0)
    ry_output_eol("---");
    ry_begin_mapping();
    let tag = if rb_kind == RK_PASSED { "!Passed" } else if rb_kind == RK_MISSED { "!Missed" }
        else if rb_kind == RK_ANALYSIS_FP_COMMUTE { "!AnalysisFPCommute" } else if rb_kind == RK_ANALYSIS_ALIASING { "!AnalysisAliasing" }
        else if rb_kind == RK_FAILURE { "!Failure" }
        else { "!Analysis" };
    ry_map_tag(tag);
    let pass = sbytes(rb_pass);
    ry_key("Pass"); ry_scalar(pass, ry_needs_quotes(pass, true)); ry_postflight_key();
    let name = sbytes(rb_name);
    ry_key("Name"); ry_scalar(name, ry_needs_quotes(name, true)); ry_postflight_key();
    // DebugLoc: only a valid DiagnosticLocation (a DILocation with a file)
    if rb_dl >= 0 && rm_loc_file(rb_dl) >= 0 { ry_key("DebugLoc"); ry_location(rb_dl); ry_postflight_key(); }
    // Function: GlobalValue::dropLLVMManglingEscape(F.getName())
    let fv = if rb_bb >= 0 { block_func(rb_bb) } else { -1 };
    var fname: u8[>..] = [];
    if fv >= 0 && vals[fv].name >= 0 {
        let n = sbytes(vals[fv].name);
        if n.len > 0 && n[0] == 1 { fname.append(n[1..]); } else { fname.append(n); }
    }
    ry_key("Function"); ry_scalar(fname, ry_needs_quotes(fname, true)); ry_postflight_key();
    if hok { let hs = ry_u64_str(h); ry_key("Hotness"); ry_scalar(hs, 0); ry_postflight_key(); }
    if rb_key.len > 0 {
        ry_key("Args");
        ry_begin_sequence();
        for k in rb_key.len {
            ry_begin_mapping();
            let key = sbytes(rb_key[k]);
            let val = sbytes(rb_val[k]);
            ry_key(key);
            var nl: i64 = 0;
            for c in val { if c == '\n' { nl++; } }
            if nl > 1 { ry_block_scalar(val); } else { ry_scalar(val, ry_needs_quotes(val, true)); }
            ry_postflight_key();
            let adl = rb_adl[k];
            if adl >= 0 && rm_loc_file(adl) >= 0 { ry_key("DebugLoc"); ry_location(adl); ry_postflight_key(); }
            ry_end_mapping();
            ry_postflight_element();
        }
        ry_end_sequence();
        ry_postflight_key();
    }
    ry_end_mapping();
    // endDocuments
    ry_output("\n...\n");
}

// The built remark to the file only (a pass that prints its own text form); its hotness is not computed
fn rm_yaml_only() {
    if rm_with_hotness { fatal("YAML remark files with hotness for this pass are not supported yet"); }
    if rm_yaml_takes(sbytes(rb_pass)) { rm_yaml_remark(false, 0); }
}
