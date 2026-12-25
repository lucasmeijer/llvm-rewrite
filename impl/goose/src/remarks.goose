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

// the filter of each kind (an interned string id, -1 = not given)
var rm_filter_ids: i32[3] = [-1, -1, -1];
// LLVMContext::getDiagnosticsHotnessRequested (-pass-remarks-with-hotness, or a nonzero
// -pass-remarks-hotness-threshold: setupLLVMOptimizationRemarks) and the threshold (default 0)
var rm_with_hotness: bool = false;
var rm_hotness_threshold: u64 = 0;

// the passes whose remark sites are ported
fn rm_ported_pass(p: const u8[:]) -> bool {
    return p == "loop-vectorize" || p == "vplan" || p == "transform-warning" || p == "wholeprogramdevirt" ||
        p == "loop-unroll-and-jam" || p == "hotcoldsplit" || p == "partial-inlining" || p == "iroutliner";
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
fn rm_enabled(kind: i64, pass: const u8[:]) -> bool {
    if kind == RK_ANALYSIS && pass.len == 0 { return true; }
    return rm_filter_matches(kind, pass);
}
// OptimizationRemarkEmitter::allowExtraAnalysis(PassName): isAnyRemarkEnabled(PassName)
fn rm_allow_extra_analysis(pass: const u8[:]) -> bool {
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
