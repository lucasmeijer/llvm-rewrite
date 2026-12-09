// Optimization remarks on stderr: the -pass-remarks / -pass-remarks-missed / -pass-remarks-analysis regex filters
// (llvm/lib/IR/DiagnosticHandler.cpp, llvm::Regex in regex_ere.jai), -pass-remarks-with-hotness and
// -pass-remarks-hotness-threshold (llvm/lib/IR/LLVMRemarkStreamer.cpp setupLLVMOptimizationRemarks, LLVMContext's
// hotness state), OptimizationRemarkEmitter (llvm/lib/Analysis/OptimizationRemarkEmitter.cpp: computeHotness, the
// threshold check, the threshold taken from PSI by the analysis) and the text format of
// DiagnosticInfoOptimizationBase::print / DiagnosticInfoWithLocationBase::getLocationStr / LLVMContext::diagnose
// (llvm/lib/IR/DiagnosticInfo.cpp, LLVMContext.cpp): `remark: <file>:<line>:<col>: <msg>[ (hotness: N)]`.
//
// A remark is built in a `Remark` (the DiagnosticInfoIROptimization fields and the message text the `<<` chain of
// ore::NV arguments produces) and printed by rem_emit. Remarks never change the IR. Passes whose remarks are not
// ported fail loudly when a filter would enable them (remarks_check_pipeline_pass, REMARK_PASSES).
// -pass-remarks-output=<file> writes every remark (filtered by -pass-remarks-filter only) to a YAML file
// (llvm/lib/IR/LLVMRemarkStreamer.cpp toRemark, llvm/lib/Remarks/YAMLRemarkSerializer.cpp, the yaml::Output
// formatting of llvm/lib/Support/YAMLTraits.cpp): `rem_yaml_*`. Only passes in REMARK_YAML_PASSES build their remarks
// argument by argument as LLVM does (rem_add / rem_nv / rem_nv_value / rem_set_extra_args); a pipeline with another
// remark-emitting pass fails loudly while the file is requested.

remarks_cl: struct {
    passed: string;  has_passed: bool;   passed_re: Regex;     // -pass-remarks
    missed: string;  has_missed: bool;   missed_re: Regex;     // -pass-remarks-missed
    analysis: string; has_analysis: bool; analysis_re: Regex;  // -pass-remarks-analysis
    with_hotness: bool;                                        // -pass-remarks-with-hotness
    threshold_auto: bool;                                      // -pass-remarks-hotness-threshold=auto
    threshold_opt: u64;                                        // -pass-remarks-hotness-threshold=N (default 0)
};
// LLVMContext: DiagnosticsHotnessRequested and DiagnosticsHotnessThreshold (std::optional)
remark_ctx: struct {
    initialized: bool;
    hotness_requested: bool;
    has_threshold: bool;
    threshold: u64;
};

remarks_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    pattern :: (dst: *string, has: *bool, re: *Regex) #expand {
        if !`has_value fatal(tprint("for the --% option: requires a value!", `name));
        dst.* = copy_string(`value);
        re.* = re_compile(dst.*, tprint("-%", `name));
        has.* = true;
        `return true;
    }
    if name == {
        case "pass-remarks"; pattern(*remarks_cl.passed, *remarks_cl.has_passed, *remarks_cl.passed_re);
        case "pass-remarks-missed"; pattern(*remarks_cl.missed, *remarks_cl.has_missed, *remarks_cl.missed_re);
        case "pass-remarks-analysis"; pattern(*remarks_cl.analysis, *remarks_cl.has_analysis, *remarks_cl.analysis_re);
        case "pass-remarks-with-hotness";
            if !has_value || value == "true" || value == "1" remarks_cl.with_hotness = true;
            else if value == "false" || value == "0" remarks_cl.with_hotness = false;
            else fatal(tprint("invalid boolean value '%' for option -%", value, name));
            return true;
        case "pass-remarks-hotness-threshold";
            if !has_value fatal(tprint("for the --% option: requires a value!", name));
            if value == "auto" { remarks_cl.threshold_auto = true; return true; }
            v, ok := parse_c_uint(value);
            if !ok fatal(tprint("for the --pass-remarks-hotness-threshold option: Invalid argument '%', only integer or 'auto' is supported.", value));
            remarks_cl.threshold_auto = false;
            remarks_cl.threshold_opt = cast(u64) v;
            return true;
        case "pass-remarks-output";
            if !has_value fatal(tprint("for the --% option: requires a value!", name));
            if value == "-" fatal("unsupported option value '-pass-remarks-output=-' (remarks on stdout are not supported)");
            if !value.count return true;   // empty: no remark file
            remark_yaml.active = true;
            remark_yaml.path = copy_string(value);
            f, ok := file_open(remark_yaml.path, for_writing = true, keep_existing_content = false);
            if !ok fatal(tprint("could not open remark file '%'", remark_yaml.path));
            remark_yaml.file = f;
            return true;
        case "pass-remarks-filter";
            if !has_value fatal(tprint("for the --% option: requires a value!", name));
            remark_yaml.filter = copy_string(value);
            remark_yaml.has_filter = value.count > 0;
            if remark_yaml.has_filter remark_yaml.filter_re = re_compile(remark_yaml.filter, "-pass-remarks-filter");
            return true;
        case "pass-remarks-format";
            if !has_value fatal(tprint("for the --% option: requires a value!", name));
            if value != "yaml" fatal(tprint("unsupported option value '-pass-remarks-format=%' (only yaml is supported)", value));
            return true;
    }
    return false;
}

// the remark options are cl::ValueRequired: `-pass-remarks-hotness-threshold 15` takes the next argument
remarks_takes_value :: (a: string) -> bool {
    n := a;
    if begins_with(n, "--") n = slice(n, 2, n.count - 2); else if begins_with(n, "-") n = slice(n, 1, n.count - 1); else return false;
    return n == "pass-remarks" || n == "pass-remarks-missed" || n == "pass-remarks-analysis" || n == "pass-remarks-hotness-threshold" ||
           n == "pass-remarks-output" || n == "pass-remarks-filter" || n == "pass-remarks-format";
}

// setupLLVMOptimizationRemarks: hotness requested when -pass-remarks-with-hotness or a nonzero / `auto` threshold
remark_ctx_init :: () {
    if remark_ctx.initialized return;
    remark_ctx.initialized = true;
    thr_or_1: u64 = ifx remarks_cl.threshold_auto then cast(u64) 1 else remarks_cl.threshold_opt;
    remark_ctx.hotness_requested = remarks_cl.with_hotness || thr_or_1 != 0;
    remark_ctx.has_threshold = !remarks_cl.threshold_auto;
    remark_ctx.threshold = remarks_cl.threshold_opt;
}
// LLVMContext::getDiagnosticsHotnessThreshold
remark_threshold :: () -> u64 { remark_ctx_init(); return ifx remark_ctx.has_threshold then remark_ctx.threshold else 0xFFFF_FFFF_FFFF_FFFF; }
remark_hotness_requested :: () -> bool { remark_ctx_init(); return remark_ctx.hotness_requested; }

// OptimizationRemarkEmitterAnalysis::run (the part with an effect besides the result): with hotness requested and
// the threshold still "from PSI", a cached ProfileSummaryInfo sets it (getOrCompHotCountThreshold). Call this
// where LLVM gets the ORE through FAM.getResult<OptimizationRemarkEmitterAnalysis>.
remark_ore_analysis :: (f: Value_Id) {
    if !remarks_enabled() return;
    remark_ctx_init();
    if !remark_ctx.hotness_requested return;
    if f != NONE && !is_declaration(f) get_bfi(f);   // the ORE result holds the function's BFI
    if remark_ctx.has_threshold return;
    psi := psi_cached_or_null();
    if !psi return;
    remark_ctx.has_threshold = true;
    remark_ctx.threshold = psi_or_comp_hot_count_threshold(psi);
}

// The BFI an OptimizationRemarkEmitter computes hotness with. Normally the function's cached BFI (the ORE analysis
// holds FAM's result, which InlineFunction updates in place and FAM invalidation replaces). A pass that keeps one
// ORE result while our port invalidates the function's analyses more often than LLVM (the sample loader) pins a copy
// taken when LLVM created the ORE (remark_pin_ore_bfi) and unpins it when LLVM's would be invalidated.
// BlockFrequencyInfoImpl::getNode indexes its nodes by BasicBlock::getNumber() (an invalid node, frequency 0, past
// the end), so a BFI kept across IR changes answers for a block by the number the block has now: a snapshot holds
// the frequencies by the block numbers at the time it was computed (bfi_freq_by_number, rem_block_freq).
remark_pinned_bfi: Table(Value_Id, *Bfi);
remark_pinned_by_number: Table(Value_Id, [] u64);
remark_ore_bfi :: (f: Value_Id) -> *Bfi {
    found, b := table_find(*remark_pinned_bfi, f);
    if found return b;
    return get_bfi(f);
}
bfi_freq_by_number :: (b: *Bfi, f: Value_Id) -> [] u64 {
    ensure_block_numbers(f);
    // blocks spliced in from another function may keep numbers past NextBlockNum (not renumbered here)
    n := cast(s64) fn_max_block_number(f);
    for blk: fn_blocks(f) { k := block(blk).number; if k != BLOCK_NUMBER_NONE && cast(s64) k >= n n = cast(s64) k + 1; }
    r := NewArray(n, u64);
    for blk: fn_blocks(f) { k := block(blk).number; if k != BLOCK_NUMBER_NONE r[k] = bfi_get_block_freq(b, blk); }
    return r;
}
// the frequency the ORE's BFI gives the region block
rem_block_freq :: (f: Value_Id, b: *Bfi, region: Value_Id) -> u64 {
    found, by_num := table_find(*remark_pinned_by_number, f);
    if !found {
        if block_fn(region) == f return bfi_get_block_freq(b, region);
        by_num = bfi_freq_by_number(b, f);   // a block of another function: by its number
    }
    ensure_block_numbers(block_fn(region));
    n := block(region).number;
    return ifx n != BLOCK_NUMBER_NONE && n < by_num.count then by_num[n] else 0;
}
remark_pin_ore_bfi :: (f: Value_Id) {
    if !remarks_enabled() || !remark_hotness_requested() || is_declaration(f) return;
    src := get_bfi(f);
    b := New(Bfi);
    b.f = src.f;
    b.entry_freq = src.entry_freq;
    for v, k: src.freq table_set(*b.freq, k, v);
    for v, k: src.scaled table_set(*b.scaled, k, v);
    old_found, old := table_find(*remark_pinned_bfi, f);
    if old_found bfi_free(old);
    table_set(*remark_pinned_bfi, f, b);
    old_n_found, old_n := table_find(*remark_pinned_by_number, f);
    if old_n_found array_free(old_n);
    table_set(*remark_pinned_by_number, f, bfi_freq_by_number(src, f));
}
// OptimizationRemarkEmitter ORE(&F) created now and kept while the pass changes the IR: pin a freshly computed BFI
remark_pin_fresh_ore_bfi :: (f: Value_Id) {
    if !remarks_enabled() || !remark_hotness_requested() || is_declaration(f) return;
    o := rem_fresh_ore(f);
    old_found, old := table_find(*remark_pinned_bfi, f);
    if old_found bfi_free(old);
    table_set(*remark_pinned_bfi, f, o.bfi);
    old_n_found, old_n := table_find(*remark_pinned_by_number, f);
    if old_n_found array_free(old_n);
    table_set(*remark_pinned_by_number, f, o.by_number);
    bpi_free(o.bpi); li_free(o.li); dt_free(o.dt);
}
remark_unpin :: (f: Value_Id) {
    found, b := table_find(*remark_pinned_bfi, f);
    if found { bfi_free(b); table_remove(*remark_pinned_bfi, f); }
    found_n, n := table_find(*remark_pinned_by_number, f);
    if found_n { array_free(n); table_remove(*remark_pinned_by_number, f); }
}
remark_unpin_all :: () {
    for remark_pinned_bfi bfi_free(it);
    table_reset(*remark_pinned_bfi);
    for remark_pinned_by_number array_free(it);
    table_reset(*remark_pinned_by_number);
}

// The LLVMRemarkStreamer of -pass-remarks-output (YAML serializer)
remark_yaml: struct {
    active: bool;
    path: string;
    file: File;
    has_filter: bool;
    filter: string;
    filter_re: Regex;
    capture: *[..] string;   // a pass collecting its remarks' YAML before they are written (rem_yaml_write)
};

// OptimizationRemarkEmitter::enabled / allowExtraAnalysis: a remark streamer or DiagnosticHandler::isAnyRemarkEnabled.
// The remarks_*_enabled guards answer "would LLVM build this remark" (a streamer takes every remark); the
// rem_stderr_*_enabled ones are the DiagnosticHandler filters for printing on stderr.
remarks_enabled :: () -> bool { return remark_yaml.active || remarks_cl.has_passed || remarks_cl.has_missed || remarks_cl.has_analysis; }
remarks_passed_enabled :: (pass_name: string) -> bool { return remark_yaml.active || rem_stderr_passed_enabled(pass_name); }
remarks_missed_enabled :: (pass_name: string) -> bool { return remark_yaml.active || rem_stderr_missed_enabled(pass_name); }
remarks_analysis_enabled :: (pass_name: string) -> bool { return remark_yaml.active || rem_stderr_analysis_enabled(pass_name); }
rem_stderr_any_enabled :: (pass_name: string) -> bool { return rem_stderr_passed_enabled(pass_name) || rem_stderr_missed_enabled(pass_name) || rem_stderr_analysis_enabled(pass_name); }
rem_stderr_passed_enabled :: (pass_name: string) -> bool { return remarks_cl.has_passed && re_match(*remarks_cl.passed_re, pass_name); }
rem_stderr_missed_enabled :: (pass_name: string) -> bool { return remarks_cl.has_missed && re_match(*remarks_cl.missed_re, pass_name); }
rem_stderr_analysis_enabled :: (pass_name: string) -> bool { return remarks_cl.has_analysis && re_match(*remarks_cl.analysis_re, pass_name); }
remarks_kind_enabled :: (kind: Remark_Kind, pass_name: string) -> bool {
    if kind == .PASSED return remarks_passed_enabled(pass_name);
    if kind == .MISSED return remarks_missed_enabled(pass_name);
    return remarks_analysis_enabled(pass_name);
}
// DiagnosticHandler::isAnyRemarkEnabled(PassName) = OptimizationRemarkEmitter::allowExtraAnalysis
remarks_any_enabled :: (pass_name: string) -> bool {
    return remarks_passed_enabled(pass_name) || remarks_missed_enabled(pass_name) || remarks_analysis_enabled(pass_name);
}

Remark_Kind :: enum u8 { PASSED; MISSED; ANALYSIS; ANALYSIS_FP_COMMUTE; ANALYSIS_ALIASING; FAILURE; }

// DiagnosticInfoIROptimization: pass name, remark name, location, code region (a block), the message
Remark :: struct {
    kind: Remark_Kind;
    pass: string;
    name: string;
    fn: Value_Id = NONE;
    has_loc: bool;
    file: string;
    line: u64;
    col: u64;
    region: Value_Id = NONE;   // the code region (hotness)
    verbose: bool;
    msg: String_Builder;
    args: [..] Rem_Arg;        // the ore::NV / string arguments (YAML `Args`)
    extra_from: s64 = -1;      // FirstExtraArgIndex (setExtraArgs): later arguments are not in the text
    not_streamed: bool;        // not a DiagnosticInfoOptimizationBase (e.g. DiagnosticInfoMisExpect): never in the YAML file
    ore_fn: Value_Id = NONE;   // the function of the ORE when it is not the region's (OREGetter(Callee) for a caller block)
    hot_fixed: bool;           // hotness computed up front (rem_fix_hotness), e.g. before the region is inlined away
    fixed_has_hot: bool;
    fixed_hot: u64;
}

// DiagnosticInfoOptimizationBase::Argument (Loc: a DiagnosticLocation, valid when it has a file)
Rem_Arg :: struct { key: string; val: string; has_loc: bool; file: string; line: u64; col: u64; }

rem_new :: (kind: Remark_Kind, pass: string, name: string) -> Remark {
    r: Remark; r.kind = kind; r.pass = pass; r.name = name;
    r.msg.allocator = temp;
    r.args.allocator = temp;
    return r;
}
// DiagnosticLocation(DebugLoc)
rem_set_debug_loc :: (r: *Remark, dl: Md_Id) {
    if dl == NONE return;
    s := diloc_scope(dl);
    file := ifx s != NONE then discope_file(s) else NONE;
    r.has_loc = file != NONE;   // a location without a file is "not available"
    if file != NONE r.file = md_str_of(di_op(file, 0));
    r.line = diloc_line(dl);
    r.col = diloc_col(dl);
}
// OptimizationRemark*(PassName, RemarkName, Inst)
rem_at_inst :: (kind: Remark_Kind, pass: string, name: string, i: Value_Id) -> Remark {
    r := rem_new(kind, pass, name);
    r.fn = inst_fn(i);
    rem_set_debug_loc(*r, get_metadata(i, 0));
    r.region = inst_block(i);
    return r;
}
// OptimizationRemark*(PassName, RemarkName, DebugLoc, CodeRegion block)
rem_at_loc :: (kind: Remark_Kind, pass: string, name: string, dl: Md_Id, block: Value_Id) -> Remark {
    r := rem_new(kind, pass, name);
    r.fn = block_fn(block);
    rem_set_debug_loc(*r, dl);
    r.region = block;
    return r;
}
// OptimizationRemark*(PassName, RemarkName, Function): the subprogram's scope line, column 0; region = entry block
rem_at_fn :: (kind: Remark_Kind, pass: string, name: string, f: Value_Id) -> Remark {
    r := rem_new(kind, pass, name);
    r.fn = f;
    sp := get_metadata(f, 0);
    if sp != NONE && is_di(sp, .SUBPROGRAM) {
        file := di_op(sp, 0);
        if file != NONE { r.has_loc = true; r.file = md_str_of(di_op(file, 0)); r.line = di_int(sp, 1); r.col = 0; }
    }
    if !is_declaration(f) r.region = fn_entry(f);
    return r;
}
// `<< "text"`: a "String" argument
rem_add :: (r: *Remark, s: string) { rem_nv(r, "String", s); }
// `<< ore::NV(Key, string / number / type ...)` with an optional DebugLoc
rem_nv :: (r: *Remark, key: string, val: string, dl: Md_Id = NONE) {
    a: Rem_Arg; a.key = key; a.val = val;
    if dl != NONE {
        s := diloc_scope(dl);
        file := ifx s != NONE then discope_file(s) else NONE;
        if file != NONE { a.has_loc = true; a.file = md_str_of(di_op(file, 0)); a.line = diloc_line(dl); a.col = diloc_col(dl); }
    }
    array_add(*r.args, a);
    if r.extra_from < 0 append(*r.msg, val);
}
// `<< ore::NV(Key, const Value *)`: the value's text, the location of an instruction or a function's subprogram
rem_nv_value :: (r: *Remark, key: string, v: Value_Id) {
    rem_nv(r, key, rem_value_nv(v), ifx is_inst(v) then get_metadata(v, 0) else NONE);
    if vkind(v) == .FUNCTION {
        sp := get_metadata(v, 0);
        if sp != NONE && is_di(sp, .SUBPROGRAM) {
            file := di_op(sp, 0);
            a := *r.args[r.args.count - 1];
            if file != NONE { a.has_loc = true; a.file = md_str_of(di_op(file, 0)); a.line = di_int(sp, 1); a.col = 0; }
        }
    }
}
// a list of `<<` arguments: key "String" for a plain string
Rem_Part :: struct { key: string; val: string; }
rem_add_parts :: (r: *Remark, parts: [] Rem_Part) { for parts rem_nv(r, it.key, it.val); }
S :: (s: string) -> Rem_Part { return .{"String", s}; }
NV :: (key: string, val: string) -> Rem_Part { return .{key, val}; }
// `<< ore::NV(Key, DebugLoc)`
rem_nv_loc :: (r: *Remark, key: string, dl: Md_Id) { rem_nv(r, key, rem_debug_loc_str(dl), dl); }
// `<< ore::setExtraArgs()`
rem_set_extra_args :: (r: *Remark) { r.extra_from = r.args.count; }
// ore::NV(Key, Value *) for an instruction: "call <callee>" for an intrinsic call, else the opcode name
rem_inst_nv :: (i: Value_Id) -> string {
    if is_call_base(i) {
        f := call_called_function(i);
        if f != NONE && glob(f).intrinsic return tprint("call %", vname(f));
    }
    return opcode_name(inst_op(i));
}
// ore::NV(Key, DebugLoc): "<file>:<line>:<col>" or "<UNKNOWN LOCATION>"
rem_debug_loc_str :: (dl: Md_Id) -> string {
    if dl == NONE return "<UNKNOWN LOCATION>";
    s := diloc_scope(dl);
    file := ifx s != NONE then discope_file(s) else NONE;
    name := ifx file != NONE then md_str_of(di_op(file, 0)) else "";
    return tprint("%:%:%", name, diloc_line(dl), diloc_col(dl));
}
// ore::NV(Key, float): llvm::to_string(float) = raw_ostream << double = write_double(N, FloatStyle::Exponent): "%e"
rem_float_str :: (f: float32) -> string {
    return tprint("%", formatFloat(cast(float64) f, mode = .SCIENTIFIC, trailing_width = 6, zero_removal = .NO));
}

// DiagnosticInfoOptimizationBase::Argument(Key, const Value *): arguments and globals by name, other constants
// printed as an operand without the type, intrinsic calls as "call <name>", other instructions by opcode name,
// metadata strings by their text, anything else (a block, a non-string metadata) as ""
rem_value_nv :: (v: Value_Id) -> string {
    k := vkind(v);
    if k == .ARGUMENT || is_global_value(k) return rem_value_name(v);
    if is_inst(v) return rem_inst_nv(v);
    if k == .MD_VALUE {
        m := cast(Md_Id) ir.v_aux[v];
        if md_is_string(m) return md_str_of(m);
        return "";
    }
    if k == .BLOCK return "";
    if is_const(v) return value_as_operand(v);
    return "";
}
// ore::NV(Key, Value *) for a function or global: the name without the \1 mangling escape
rem_value_name :: (v: Value_Id) -> string {
    n := vname(v);
    if n.count && n[0] == 1 return slice(n, 1, n.count - 1);
    return n;
}

// DiagnosticInfo::isEnabled for the kind (DiagnosticHandler filters; analysis remarks with the empty "always print"
// pass name print anyway)
rem_kind_enabled :: (r: *Remark) -> bool {
    if r.kind == .PASSED return rem_stderr_passed_enabled(r.pass);
    if r.kind == .MISSED return rem_stderr_missed_enabled(r.pass);
    if r.kind == .FAILURE return true;
    return rem_stderr_analysis_enabled(r.pass) || r.pass.count == 0;
}

// OptimizationRemarkEmitter::emit + LLVMContext::diagnose
// computeHotness now (an ORE whose BFI was computed before the IR changes that follow)
rem_fix_hotness :: (r: *Remark) {
    r.hot_fixed = true;
    if remark_hotness_requested() && r.region != NONE {
        f := block_fn(r.region);
        b := remark_ore_bfi(f);
        r.fixed_has_hot, r.fixed_hot = bfi_profile_count_from_freq(b, f, rem_block_freq(f, b, r.region));
    }
}
// OptimizationRemarkEmitter(const Function *F): an ORE owning a BFI computed from scratch (DominatorTree, LoopInfo,
// BranchProbabilityInfo without TLI) when the hotness is requested
Rem_Fresh_Ore :: struct { f: Value_Id; dt: *Dom_Tree; li: *Loop_Info; bpi: *Bpi; bfi: *Bfi; by_number: [] u64; }
rem_fresh_ore :: (f: Value_Id, even_without_hotness := false) -> Rem_Fresh_Ore {
    o: Rem_Fresh_Ore; o.f = f;
    if (!even_without_hotness && !remark_hotness_requested()) || is_declaration(f) return o;
    o.dt = dt_new(false);
    dt_recalculate(o.dt, f);
    o.li = li_new(f);
    li_analyze(o.li, o.dt);
    o.bpi = bpi_calculate(f, o.li, null, null, no_tli = true);
    o.bfi = bfi_calculate(f, o.bpi, o.li);
    o.by_number = bfi_freq_by_number(o.bfi, f);
    return o;
}
rem_fresh_ore_free :: (o: *Rem_Fresh_Ore) {
    if !o.bfi return;
    bfi_free(o.bfi); bpi_free(o.bpi); li_free(o.li); dt_free(o.dt);
    array_free(o.by_number);
    o.bfi = null;
}
// computeHotness with that ORE's BFI (a block outside its function has frequency 0)
rem_fix_hotness_with :: (r: *Remark, o: *Rem_Fresh_Ore) {
    r.hot_fixed = true;
    if !o.bfi || r.region == NONE return;
    ensure_block_numbers(block_fn(r.region));
    n := block(r.region).number;   // getNode: by the block's number now, in whatever function it is
    freq: u64 = ifx n != BLOCK_NUMBER_NONE && n < o.by_number.count then o.by_number[n] else 0;
    r.fixed_has_hot, r.fixed_hot = bfi_profile_count_from_freq(o.bfi, o.f, freq);
}
// a fresh ORE for the region's function (or `f`) used for one remark
rem_fix_hotness_fresh :: (r: *Remark, f: Value_Id = NONE) {
    r.hot_fixed = true;
    if !remark_hotness_requested() || r.region == NONE return;
    o := rem_fresh_ore(ifx f != NONE then f else block_fn(r.region));
    rem_fix_hotness_with(r, *o);
    rem_fresh_ore_free(*o);
}
rem_emit :: (r: *Remark) {
    if !rem_kind_enabled(r) && !remark_yaml.active return;
    has_hot := r.fixed_has_hot;
    hot: u64 = r.fixed_hot;
    if !r.hot_fixed && remark_hotness_requested() && r.region != NONE {
        // computeHotness: BFI->getBlockProfileCount(region)
        f := ifx r.ore_fn != NONE then r.ore_fn else block_fn(r.region);
        b := remark_ore_bfi(f);
        has_hot, hot = bfi_profile_count_from_freq(b, f, rem_block_freq(f, b, r.region));
    }
    if (ifx has_hot then hot else 0) < remark_threshold() return;
    // LLVMContext::diagnose: the remark streamer first (no kind filter, no verbose check)
    if remark_yaml.active && !r.not_streamed && (!remark_yaml.has_filter || re_match(*remark_yaml.filter_re, r.pass)) {
        // (an empty pass name: LV's AlwaysPrint remarks; passes with other such remarks are rejected at parse time)
        if r.pass.count && !array_find(REMARK_YAML_NAMES, r.pass)
            fatal(tprint("-pass-remarks-output: the YAML form of '%' remarks (%) is not ported yet", r.pass, r.name));
        rem_yaml_emit(r, has_hot, hot);
    }
    if !rem_kind_enabled(r) return;
    if r.verbose && !has_hot return;   // isDiagnosticEnabled: verbose remarks need hotness
    where := ifx r.has_loc then tprint("%:%:%", r.file, r.line, r.col) else "<unknown>:0:0";
    msg := builder_to_string(*r.msg,, allocator = temp);
    prefix := ifx r.kind == .FAILURE then "warning" else "remark";
    if has_hot print_stderr("%: %: % (hotness: %)\n", prefix, where, msg, hot);
    else print_stderr("%: %: %\n", prefix, where, msg);
}

// ORE->emit(OptimizationRemark(PassName, ..., Loc, ...) << msg) for a passed remark at a DILocation (no region)
remark_emit_passed :: (pass_name: string, loc: Md_Id, msg: string) {
    if !remarks_passed_enabled(pass_name) return;
    r := rem_new(.PASSED, pass_name, "");
    rem_set_debug_loc(*r, loc);
    rem_add(*r, msg);
    rem_emit(*r);
}

// ---------------------------------------------------------------- passes whose remarks are (not) ported

// The remark pass names (DEBUG_TYPE / PassName arguments of the OptimizationRemark* constructors in LLVM's source)
// that a pass of ours may emit, and whether we emit them. A filter that enables an unported name of a pass in the
// pipeline fails loudly: we would print nothing where LLVM prints remarks.
// `ported`: the remark kinds we emit (RK_PASSED | RK_MISSED | RK_ANALYSIS)
RK_PASSED :: cast(u8) 1;
RK_MISSED :: cast(u8) 2;
RK_ANALYSIS :: cast(u8) 4;
// `unported`: further remark names the pass may emit (from shared utilities) that we never emit
Remark_Pass :: struct { pass: string; names: [] string; ported: u8; unported: [] string; }
REMARK_PASSES :: Remark_Pass.[
    .{"loop-vectorize", .["loop-vectorize", "vplan"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"slp-vectorizer", .["slp-vectorizer"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"inline", .["inline", "inline-cost", "memory-profile-info"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"always-inline", .["inline"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},   // InlineFunction gets no ORE
    .{"inliner-wrapper", .["inline", "inline-cost", "memory-profile-info"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"inliner-wrapper-no-mandatory-first", .["inline", "inline-cost", "memory-profile-info"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    // scc-oz-module-inliner expands into the inliner pipeline; its passes are checked one by one
    .{"scc-oz-module-inliner", .["inline", "inline-cost"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"module-inline", .["module-inline", "inline", "inline-cost"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"partial-inliner", .["partial-inlining", "inline-cost"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"sample-profile", .["sample-profile", "sample-profile-impl", "sample-profile-inline", "pgo-icall-prom", "misexpect"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"licm", .["licm"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"lnicm", .["licm"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"gvn", .["gvn"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-unroll", .["loop-unroll", "TTI"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-unroll-full", .["loop-unroll", "TTI"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-unroll-and-jam", .["loop-unroll-and-jam", "loop-unroll", "TTI"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"tailcallelim", .["tailcallelim"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-idiom", .["loop-idiom"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"hotcoldsplit", .["hotcoldsplit"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"instcombine", .["instcombine"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"attributor", .["attributor"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"attributor-cgscc", .["attributor"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"attributor-light", .["attributor"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"attributor-light-cgscc", .["attributor"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"lower-expect", .["misexpect"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-distribute", .["loop-distribute"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-deletion", .["loop-delete"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-interchange", .["loop-interchange"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-fusion", .["loop-fusion"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-flatten", .["loop-flatten"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-versioning-licm", .["loop-versioning-licm"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"loop-data-prefetch", .["loop-data-prefetch"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},   // a no-op on x86 (no cache line size)
    .{"transform-warning", .["transform-warning"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"constraint-elimination", .["constraint-elimination"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"dfa-jump-threading", .["dfa-jump-threading"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"argpromotion", .["argpromotion"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"deadargelim", .["deadargelim"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"coro-split", .["coro-split"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"coro-elide", .["coro-elide"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"coro-annotation-elide", .["coro-annotation-elide"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"chr", .["chr"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"openmp-opt", .["openmp-opt"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"openmp-opt-cgscc", .["openmp-opt"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"openmp-opt-postlink", .["openmp-opt"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"wholeprogramdevirt", .["wholeprogramdevirt"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"iroutliner", .["iroutliner"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"jump-table-to-switch", .["jump-table-to-switch"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"lower-matrix-intrinsics", .["lower-matrix-intrinsics"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"lower-allow-check", .["lower-allow-check"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"annotation-remarks", .["annotation-remarks"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"objc-arc", .["objc-arc-opts"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"pgo-icall-prom", .["pgo-icall-prom"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"pgo-instr-use", .["pgo-instrumentation", "misexpect"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"pgo-memop-opt", .["pgo-memop-opt", "misexpect"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"memprof-use", .["memprof", "memory-profile-info"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"memprof-context-disambiguation", .["memprof-context-disambiguation"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"alloc-token", .["alloc-token"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"hwasan", .["hwasan"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"ctx-instr-lower", .["ctx-instr-lower"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"kernel-info", .["kernel-info"], 0, .[]},
    .{"atomic-expand", .["atomic-expand"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"hardware-loops", .["hardware-loops"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"stack-protector", .["stack-protector"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"select-optimize", .["select-optimize"], RK_PASSED | RK_MISSED | RK_ANALYSIS, .[]},
    .{"interleaved-load-combine", .["interleaved-load-combine"], 0, .[]},
];

// The passes whose remarks carry LLVM's argument list (keys, values, locations, extra arguments) for the YAML file
REMARK_YAML_PASSES :: string.["gvn", "transform-warning", "loop-vectorize", "instcombine", "lower-expect", "inline", "always-inline",
    "inliner-wrapper", "inliner-wrapper-no-mandatory-first", "scc-oz-module-inliner", "module-inline", "licm", "lnicm",
    "loop-unroll", "loop-unroll-full", "loop-unroll-and-jam", "loop-deletion", "argpromotion", "deadargelim", "tailcallelim",
    "jump-table-to-switch", "constraint-elimination", "chr", "loop-distribute", "loop-idiom", "loop-interchange", "slp-vectorizer",
    "dfa-jump-threading", "coro-split", "coro-elide", "coro-annotation-elide", "sample-profile", "pgo-icall-prom", "pgo-memop-opt", "pgo-instr-use",
    "wholeprogramdevirt", "loop-fusion", "loop-flatten", "loop-versioning-licm", "lower-allow-check", "hardware-loops", "stack-protector",
    "partial-inliner", "hotcoldsplit", "atomic-expand", "loop-data-prefetch", "alloc-token", "select-optimize",
    "objc-arc", "lower-matrix-intrinsics", "hwasan", "memprof-context-disambiguation", "ctx-instr-lower", "iroutliner",
    "attributor", "attributor-cgscc", "attributor-light", "attributor-light-cgscc", "openmp-opt", "openmp-opt-cgscc", "openmp-opt-postlink", "annotation-remarks"];

// Passes whose remarks only come with rare input (OpenMP): they run with a file requested, and a remark of theirs
// fails loudly when it is emitted (rem_emit checks REMARK_YAML_NAMES)
REMARK_YAML_RUNTIME_CHECKED :: string.[];
// The remark pass names whose remarks are built argument by argument
REMARK_YAML_NAMES :: string.["gvn", "transform-warning", "loop-vectorize", "vplan", "instcombine", "misexpect", "inline", "inline-cost",
    "module-inline", "main-always-inline", "main-cgscc-inline", "main-early-inline", "main-module-inline", "prelink-cgscc-inline",
    "prelink-early-inline", "postlink-cgscc-inline", "postlink-early-inline", "licm", "loop-unroll", "TTI", "loop-unroll-and-jam", "loop-delete", "argpromotion", "deadargelim", "tailcallelim",
    "jump-table-to-switch", "constraint-elimination", "chr", "loop-distribute", "loop-idiom", "loop-interchange", "slp-vectorizer",
    "dfa-jump-threading", "coro-split", "coro-elide", "coro-annotation-elide", "sample-profile", "sample-profile-impl", "sample-profile-inline", "main-sample-profile-inline", "prelink-sample-profile-inline", "postlink-sample-profile-inline",
    "pgo-icall-prom", "pgo-memop-opt", "pgo-instrumentation", "wholeprogramdevirt", "loop-fusion", "loop-flatten", "loop-versioning-licm", "lower-allow-check",
    "hardware-loops", "stack-protector", "partial-inlining", "hotcoldsplit", "atomic-expand", "loop-data-prefetch", "alloc-token", "select-optimize",
    "objc-arc-opts", "lower-matrix-intrinsics", "hwasan", "memprof-context-disambiguation", "ctx-instr-lower", "iroutliner", "attributor", "openmp-opt", "annotation-remarks"];

// called for every pass of a parsed pipeline (and nested pipeline element): fails loudly if remarks of the pass
// would be printed by LLVM but are not ported here
remarks_check_pipeline_pass :: (pass_name: string) {
    if !remarks_enabled() return;
    base := pass_name;
    lt := find_index_from_left(base, #char "<");
    if lt >= 0 base = slice(base, 0, lt);
    for rp: REMARK_PASSES {
        if rp.pass != base continue;
        if remark_yaml.active && !array_find(REMARK_YAML_PASSES, base) && !array_find(REMARK_YAML_RUNTIME_CHECKED, base)
            fatal(tprint("-pass-remarks-output: the YAML remarks of pass '%' are not ported yet (its remark arguments are not built one by one)", base));
        for n: rp.names {
            bad := "";
            if !(rp.ported & RK_PASSED) && remarks_passed_enabled(n) bad = "passed";
            else if !(rp.ported & RK_MISSED) && remarks_missed_enabled(n) bad = "missed";
            else if !(rp.ported & RK_ANALYSIS) && remarks_analysis_enabled(n) bad = "analysis";
            if bad.count fatal(tprint("% optimization remarks of pass '%' (remark name '%') are not ported yet", bad, base, n));
        }
        for n: rp.unported if remarks_any_enabled(n) fatal(tprint("optimization remarks '%' of pass '%' are not ported yet", n, base));
    }
}

// ---------------------------------------------------------------- inliner remarks (llvm/lib/Analysis/InlineAdvisor.cpp)

// addLocationToRemarks: " at callsite <fn>:<line offset>:<col>[.<disc>][ @ ...];"
rem_add_inline_location :: (r: *Remark, dl: Md_Id) {
    if dl == NONE return;
    rem_add(r, " at callsite ");
    first := true;
    d := dl;
    while d != NONE {
        if !first rem_add(r, " @ ");
        sp := di_local_scope_subprogram(diloc_scope(d));
        offset := cast(u32) (diloc_line(d) - di_int(sp, 0));   // unsigned arithmetic
        disc := diloc_base_discriminator(d);
        name := md_str_of(di_op(sp, 3));
        if name.count == 0 name = md_str_of(di_op(sp, 2));
        rem_add(r, name);
        rem_add(r, ":");
        rem_nv(r, "Line", tprint("%", offset));
        rem_add(r, ":");
        rem_nv(r, "Column", tprint("%", diloc_col(d)));
        if disc { rem_add(r, "."); rem_nv(r, "Disc", tprint("%", disc)); }
        first = false;
        d = diloc_inlined_at(d);
    }
    rem_add(r, ";");
}
// `<< p0 << NV("Callee", Callee) << p1 << NV("Caller", Caller) << p2` (an empty p0 / p2 is not an argument)
rem_add_callee_caller :: (r: *Remark, p0: string, callee: Value_Id, p1: string, caller: Value_Id, p2 := "") {
    if p0.count rem_add(r, p0);
    rem_nv_value(r, "Callee", callee);
    rem_add(r, p1);
    rem_nv_value(r, "Caller", caller);
    if p2.count rem_add(r, p2);
}
// operator<<(RemarkT &&R, const InlineCost &IC) (InlineAdvisor.cpp)
rem_add_inline_cost :: (r: *Remark, c: Inline_Cost) {
    if ic_is_always(c) rem_add(r, "(cost=always)");
    else if ic_is_never(c) rem_add(r, "(cost=never)");
    else {
        rem_add(r, "(cost=");
        rem_nv(r, "Cost", tprint("%", c.cost));
        rem_add(r, ", threshold=");
        rem_nv(r, "Threshold", tprint("%", c.threshold));
        rem_add(r, ")");
    }
    if c.reason.count { rem_add(r, ": "); rem_nv(r, "Reason", c.reason); }
}
// emitInlinedInto. ExtraContext: ": always inline attribute" (MandatoryInlineAdvice), or emitInlinedIntoBasedOnCost's
// "[ to match profiling context] with <IC>"
Inline_Extra :: enum u8 { NONE; ALWAYS_ATTRIBUTE; COST; PROFILE_CONTEXT_COST; }
rem_emit_inlined_into :: (pass: string, dl: Md_Id, block: Value_Id, callee: Value_Id, caller: Value_Id, always: bool, extra: Inline_Extra, ic: Inline_Cost = .{}) {
    if !remarks_passed_enabled(pass) return;
    r := rem_at_loc(.PASSED, pass, ifx always then "AlwaysInline" else "Inlined", dl, block);
    rem_add_callee_caller(*r, "'", callee, "' inlined into '", caller, "'");
    if extra == .ALWAYS_ATTRIBUTE rem_add(*r, ": always inline attribute");
    if extra == .PROFILE_CONTEXT_COST rem_add(*r, " to match profiling context");
    if extra == .COST || extra == .PROFILE_CONTEXT_COST { rem_add(*r, " with "); rem_add_inline_cost(*r, ic); }
    rem_add_inline_location(*r, dl);
    rem_emit(*r);
}
rem_emit_inlined_into_based_on_cost :: (pass: string, dl: Md_Id, block: Value_Id, callee: Value_Id, caller: Value_Id, ic: Inline_Cost, for_profile_context := false) {
    rem_emit_inlined_into(pass, dl, block, callee, caller, ic_is_always(ic), ifx for_profile_context then Inline_Extra.PROFILE_CONTEXT_COST else .COST, ic);
}
// OptimizationRemarkMissed(pass, name, DLoc, Block) << "'" << NV(Callee) << p1 << NV(Caller) << p2 [<< NV("Reason", reason)]
rem_emit_not_inlined :: (pass: string, name: string, dl: Md_Id, block: Value_Id, callee: Value_Id, p1: string, caller: Value_Id, p2: string, reason: string, has_reason := true) {
    if !remarks_missed_enabled(pass) return;
    r := rem_at_loc(.MISSED, pass, name, dl, block);
    rem_add_callee_caller(*r, "'", callee, p1, caller, p2);
    if has_reason rem_nv(*r, "Reason", reason);
    rem_emit(*r);
}

// ---------------------------------------------------------------- loop-vectorize (LoopVectorizationPlanner.cpp)

// createLVAnalysis: at I (its location if it has one, else DL, else the loop's start) or at the loop
lv_analysis_remark :: (tag: string, li: *Loop_Info, l: Loop_Id, i: Value_Id = NONE, dl_in: Md_Id = NONE) -> Remark {
    region := ifx i != NONE then inst_block(i) else li_header(li, l);
    dl := dl_in;
    if i != NONE && get_metadata(i, 0) != NONE dl = get_metadata(i, 0);
    else if dl == NONE dl = li_start_loc(li, l);
    return rem_at_loc(.ANALYSIS, "loop-vectorize", tag, dl, region);
}
// reportVectorizationFailure(DebugMsg, OREMsg, ORETag, ORE, TheLoop, I)
lv_report_failure :: (ore_msg: string, tag: string, li: *Loop_Info, l: Loop_Id, i: Value_Id = NONE) {
    if !remarks_analysis_enabled("loop-vectorize") return;
    r := lv_analysis_remark(tag, li, l, i);
    rem_add(*r, "loop not vectorized: ");
    rem_add(*r, ore_msg);
    rem_emit(*r);
}
// reportVectorizationInfo(Msg, ORETag, ORE, TheLoop, I, DL)
lv_report_info :: (msg: string, tag: string, li: *Loop_Info, l: Loop_Id, i: Value_Id = NONE, dl: Md_Id = NONE) {
    if !remarks_analysis_enabled("loop-vectorize") return;
    r := lv_analysis_remark(tag, li, l, i, dl);
    rem_add(*r, msg);
    rem_emit(*r);
}

// ---------------------------------------------------------------- YAML remark file (YAMLRemarkSerializer + yaml::Output)

// yaml::needsQuotes and isNumeric: summary_yaml_writer.jai

// yaml::escape (EscapePrintable = false), ASCII only
yaml_escape :: (sb: *String_Builder, s: string) -> s64 {
    n := 0;
    for i: 0..s.count-1 {
        c := s[i];
        e := "";
        if c == #char "\\" e = "\\\\";
        else if c == #char "\"" e = "\\\"";
        else if c == 0 e = "\\0";
        else if c == 7 e = "\\a";
        else if c == 8 e = "\\b";
        else if c == 9 e = "\\t";
        else if c == 10 e = "\\n";
        else if c == 11 e = "\\v";
        else if c == 12 e = "\\f";
        else if c == 13 e = "\\r";
        else if c == 0x1B e = "\\e";
        else if c < 0x20 e = tprint("\\x%", formatInt(c, base = 16, minimum_digits = 2));
        else if c & 0x80 fatal("-pass-remarks-output: a remark string with non-ASCII characters is not supported");
        if e.count { append(sb, e); n += e.count; } else { append(sb, c); n += 1; }
    }
    return n;
}

// Output::output(S, MustQuote): returns the number of columns written
yaml_scalar :: (sb: *String_Builder, s: string, q: int) -> s64 {
    if q == 0 { append(sb, s); return s.count; }
    if q == 2 { append(sb, "\""); n := yaml_escape(sb, s); append(sb, "\""); return n + 2; }
    append(sb, "'");
    n := 2;
    for i: 0..s.count-1 {
        if s[i] == #char "'" { append(sb, "''"); n += 2; } else { append(sb, s[i]); n += 1; }
    }
    append(sb, "'");
    return n;
}

// paddedKey + the value (scalarString or, with more than one newline, blockScalarString at `depth` = StateStack size)
yaml_key_value :: (sb: *String_Builder, col: *s64, key: string, val: string, depth: int, is_number := false) {
    col.* += yaml_scalar(sb, key, yaml_needs_quotes(key, false));
    append(sb, ":");
    col.* += 1;
    pad := ifx key.count < 16 then 16 - key.count else 1;
    for 1..pad append(sb, " ");
    col.* += pad;
    nl := 0;
    for i: 0..val.count-1 if val[i] == 10 nl += 1;
    if nl > 1 {
        append(sb, " |");
        rest := val;
        while rest.count {
            k := find_index_from_left(rest, #char "\n");
            line := ifx k < 0 then rest else slice(rest, 0, k);
            rest = ifx k < 0 then "" else slice(rest, k + 1, rest.count - k - 1);
            append(sb, "\n");
            for 1..depth append(sb, "  ");
            append(sb, line);
        }
        col.* = 0;   // not used after a block scalar
        return;
    }
    if val.count == 0 { append(sb, "''"); col.* += 2; return; }
    col.* += yaml_scalar(sb, val, ifx is_number then 0 else yaml_needs_quotes(val, true));   // ScalarTraits<uint64_t>: never quoted
}

// MappingTraits<RemarkLocation> (a flow mapping; yaml::Output wraps a flow mapping past column 70)
yaml_debug_loc :: (sb: *String_Builder, col_in: s64, file: string, line: u64, c: u64) {
    col := col_in;
    append(sb, "DebugLoc:");
    col += 9;
    for 1..8 append(sb, " ");
    col += 8;
    start := col;
    append(sb, "{ ");
    col += 2;
    flow_key :: (sb: *String_Builder, col: *s64, start: s64, key: string, first: bool) {
        if !first { append(sb, ", "); col.* += 2; }
        if col.* > 70 {
            append(sb, "\n");
            for 1..start append(sb, " ");
            append(sb, "  ");
            col.* = start + 2;
        }
        append(sb, key); append(sb, ": ");
        col.* += key.count + 2;
    }
    flow_key(sb, *col, start, "File", true);
    if file.count == 0 { append(sb, "''"); col += 2; }
    else col += yaml_scalar(sb, file, yaml_needs_quotes(file, true));
    flow_key(sb, *col, start, "Line", false);
    ls := tprint("%", line); append(sb, ls); col += ls.count;
    flow_key(sb, *col, start, "Column", false);
    cs := tprint("%", c); append(sb, cs); col += cs.count;
    append(sb, " }");
}

rem_yaml_emit :: (r: *Remark, has_hot: bool, hot: u64) {
    sb: String_Builder; sb.allocator = temp;
    tag := "";
    if r.kind == {
        case .PASSED; tag = "!Passed";
        case .MISSED; tag = "!Missed";
        case .ANALYSIS; tag = "!Analysis";
        case .ANALYSIS_FP_COMMUTE; tag = "!AnalysisFPCommute";
        case .ANALYSIS_ALIASING; tag = "!AnalysisAliasing";
        case .FAILURE; tag = "!Failure";
    }
    append(*sb, "--- ");
    append(*sb, tag);
    col: s64;
    append(*sb, "\n"); col = 0; yaml_key_value(*sb, *col, "Pass", r.pass, 1);
    append(*sb, "\n"); col = 0; yaml_key_value(*sb, *col, "Name", r.name, 1);
    if r.has_loc { append(*sb, "\n"); yaml_debug_loc(*sb, 0, r.file, r.line, r.col); }
    fname := ifx r.fn != NONE then rem_value_name(r.fn) else "";
    append(*sb, "\n"); col = 0; yaml_key_value(*sb, *col, "Function", fname, 1);
    if has_hot { append(*sb, "\n"); col = 0; yaml_key_value(*sb, *col, "Hotness", tprint("%", hot), 1, is_number = true); }
    if r.args.count {
        append(*sb, "\nArgs:");
        for a: r.args {
            append(*sb, "\n  - "); col = 4;
            // ScalarTraits<std::string>: a numeric-looking value is quoted like any string
            yaml_key_value(*sb, *col, a.key, a.val, 3);
            if a.has_loc { append(*sb, "\n    "); yaml_debug_loc(*sb, 4, a.file, a.line, a.col); }
        }
    }
    append(*sb, "\n...\n");
    text := builder_to_string(*sb,, allocator = temp);
    if remark_yaml.capture array_add(remark_yaml.capture, text);
    else rem_yaml_write(text);
}
rem_yaml_write :: (text: string) {
    if !file_write(*remark_yaml.file, text.data, text.count) fatal(tprint("could not write remark file '%'", remark_yaml.path));
}
