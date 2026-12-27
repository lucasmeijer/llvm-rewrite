// Registration and dispatch of the small passes of L1.scalar-misc / L1.o2-gaps and the other small passes of
// default<O2> (pass ids 1400..1599). passmgr.goose calls mp_parse_* while parsing a pipeline and mp_run_* for
// these ids, so the pass table there doesn't need a row per pass.
import std;
import pgo_icp;
import ir;
import veclib;
import irutil;
import analyses;
import flags;
import os;
import lower_expect;
import lower_constant_intrinsics;
import sink;
import speculative_execution;
import div_rem_pairs;
import float2int;
import infer_alignment;
import mldst_motion;
import tailcallelim;
import callsite_splitting;
import subtarget;
import o2_small;
import openmp_opt;
import coro_base;
import coro_sci;
import coro_frame;
import coro_spill;
import coro_layout;
import coro_insert;
import coro_clone;
import coro_split;
import coro_elide;
import dfa_jump_threading;
import delinearization;
import dependence_analysis;
import loop_cache_analysis;
import loop_sink;
import mergeicmps;
import jump_table_to_switch;
import called_value_propagation;
import alignment_from_assumptions;
import drop_unnecessary_assumes;
import move_auto_init;
import libcalls_shrinkwrap;
import lcg;
import lto_passes;
import ltt;
import mergefunc;
import summary;
import alloc_token;
import attributor;

let MP_LOWER_EXPECT = 1400;
let MP_LOWER_CONSTANT_INTRINSICS = 1401;
let MP_SINK = 1402;
let MP_SPECULATIVE_EXECUTION = 1403;    // arg: 1 = only-if-divergent-target
let MP_DIV_REM_PAIRS = 1404;
let MP_FLOAT2INT = 1405;
let MP_INFER_ALIGNMENT = 1406;
let MP_MLDST_MOTION = 1407;             // arg: 1 = split-footer-bb
let MP_TAILCALLELIM = 1408;
let MP_CALLSITE_SPLITTING = 1409;
let MP_EE_INSTRUMENT = 1410;            // arg: 1 = post-inline
let MP_TRANSFORM_WARNING = 1411;
let MP_ANNOTATION_REMARKS = 1412;
let MP_CORO_ELIDE = 1413;
let MP_INJECT_TLI_MAPPINGS = 1414;
let MP_ALIGNMENT_FROM_ASSUMPTIONS = 1415;
let MP_DROP_UNNECESSARY_ASSUMES = 1416;  // arg: 1 = drop-deref
let MP_MOVE_AUTO_INIT = 1417;
let MP_LIBCALLS_SHRINKWRAP = 1418;
let MP_JUMP_TABLE_TO_SWITCH = 1419;
let MP_LOOP_SINK = 1420;
let MP_MERGEICMPS = 1421;
let MP_DFA_JUMP_THREADING = 1422;
let MP_PRINT_DELINEARIZATION = 1423;
let MP_PRINT_SCEV_DIVISION = 1424;
let MP_PRINT_DA = 1425;                 // arg: 1 = normalized-results
let MP_REQUIRE_DA = 1426;
let MP_PRINT_LOOP_CACHE_COST = 1428;
// module passes
let MP_FORCEATTRS = 1500;
let MP_MEMPROF_REMOVE_ATTRIBUTES = 1501;
let MP_RECOMPUTE_GLOBALSAA = 1502;
let MP_LOWER_COMMENT_STRING = 1503;
let MP_ALLOC_TOKEN = 1504;
let MP_ANNOTATION2METADATA = 1505;
let MP_CORO_EARLY = 1506;
let MP_CORO_CLEANUP = 1507;
let MP_OPENMP_OPT = 1508;
let MP_ATTRIBUTOR = 1525;               // attributor.goose
let MP_CALLED_VALUE_PROPAGATION = 1509;
let MP_CG_PROFILE = 1510;
let MP_REL_LOOKUP_TABLE_CONVERTER = 1511;
let MP_CANONICALIZE_ALIASES = 1512;     // lto_passes.goose
let MP_NAME_ANON_GLOBALS = 1513;        // lto_passes.goose
let MP_CROSS_DSO_CFI = 1514;            // lto_passes.goose
let MP_GLOBALSPLIT = 1515;              // lto_passes.goose
let MP_WHOLEPROGRAMDEVIRT = 1516;       // lto_passes.goose
let MP_LOWERTYPETESTS = 1517;           // lto_passes.goose
let MP_DROP_TYPE_TESTS = 1518;          // lto_passes.goose; arg: 1 = all
let MP_EXPAND_VARIADICS = 1519;         // lto_passes.goose
let MP_PGO_ICALL_PROM = 1520;           // lto_passes.goose
let MP_MERGEFUNC = 1521;                // mergefunc.goose
let MP_FUNCTION_IMPORT = 1522;          // lto_passes.goose
let MP_REQUIRE_MODULE_SUMMARY = 1523;   // summary.goose (require<module-summary>; invalidate<> is a no-op)
let MP_SIMPLIFY_TYPE_TESTS = 1524;      // ltt.goose
// CGSCC passes
let MP_CORO_SPLIT = 1550;
let MP_CORO_ANNOTATION_ELIDE = 1551;
let MP_OPENMP_OPT_CGSCC = 1552;
let MP_ATTRIBUTOR_CGSCC = 1553;        // attributor.goose
let MP_ATTRIBUTOR_LIGHT = 1554;        // attributor.goose
let MP_ATTRIBUTOR_LIGHT_CGSCC = 1555;  // attributor.goose
let MP_NOOP_REQUIRE = 1499;             // require<memdep> / invalidate<memdep>: nothing observable to compute

// A pass parameter list `name<a;b>` -> the parameters; `ok` false if the name has no parameter list
fn mp_params(name: const u8[:], base: const u8[:]) -> const u8[:] {
    if name.len <= base.len { return ""; }
    return name[base.len + 1..name.len - 1];
}
fn mp_param_name_is(name: const u8[:], base: const u8[:]) -> bool {
    if !starts_with(name, base) { return false; }
    let rest = name[base.len..];
    if rest.len == 0 { return true; }
    return rest[0] == '<' && rest[rest.len - 1] == '>';
}
fn mp_perr(msg: const u8[:]) {
    write_stderr(str("opt: ", msg, "\n"));
    exit(1);
}

// A function pass name -> (pass id, arg, required); pass id -1 if not ours.
fn mp_parse_function(name: const u8[:]) -> i32, i32, bool {
    if name == "lower-expect" { return MP_LOWER_EXPECT as i32, 0, false; }
    if name == "require<memdep>" || name == "invalidate<memdep>" { return MP_NOOP_REQUIRE as i32, 0, true; }
    if name == "lower-constant-intrinsics" { return MP_LOWER_CONSTANT_INTRINSICS as i32, 0, false; }
    if name == "sink" { return MP_SINK as i32, 0, false; }
    if mp_param_name_is(name, "speculative-execution") {
        let ps = mp_params(name, "speculative-execution");
        var a: i32 = 0;
        if ps == "only-if-divergent-target" { a = 1; }
        else if ps.len > 0 { mp_perr(str("invalid SpeculativeExecutionPass parameter '", ps, "'")); }
        return MP_SPECULATIVE_EXECUTION as i32, a, false;
    }
    if name == "div-rem-pairs" { return MP_DIV_REM_PAIRS as i32, 0, false; }
    if name == "float2int" { return MP_FLOAT2INT as i32, 0, false; }
    if name == "infer-alignment" { return MP_INFER_ALIGNMENT as i32, 0, false; }
    if mp_param_name_is(name, "mldst-motion") {
        let ps = mp_params(name, "mldst-motion");
        var a: i32 = 0;
        var st: i64 = 0;
        for j in 0..ps.len + 1 {
            if j < ps.len && ps[j] != ';' { continue; }
            let pn = ps[st..j];
            st = j + 1;
            if pn.len == 0 { continue; }
            if pn == "split-footer-bb" { a = 1; }
            else if pn == "no-split-footer-bb" { a = 0; }
            else { mp_perr(str("invalid MergedLoadStoreMotion pass parameter '", pn, "'")); }
        }
        return MP_MLDST_MOTION as i32, a, false;
    }
    if name == "tailcallelim" { return MP_TAILCALLELIM as i32, 0, false; }
    if mp_param_name_is(name, "ee-instrument") {
        let ps = mp_params(name, "ee-instrument");
        var a: i32 = 0;
        if ps == "post-inline" { a = 1; }
        else if ps.len > 0 { mp_perr(str("invalid EntryExitInstrumenter pass parameter '", ps, "'")); }
        return MP_EE_INSTRUMENT as i32, a, true;
    }
    if name == "transform-warning" { return MP_TRANSFORM_WARNING as i32, 0, false; }
    if name == "annotation-remarks" { return MP_ANNOTATION_REMARKS as i32, 0, true; }
    if name == "coro-elide" { return MP_CORO_ELIDE as i32, 0, true; }
    if name == "inject-tli-mappings" { return MP_INJECT_TLI_MAPPINGS as i32, 0, false; }
    if name == "alignment-from-assumptions" { return MP_ALIGNMENT_FROM_ASSUMPTIONS as i32, 0, false; }
    if mp_param_name_is(name, "drop-unnecessary-assumes") {
        let ps = mp_params(name, "drop-unnecessary-assumes");
        var a: i32 = 0;
        var st: i64 = 0;
        for j in 0..ps.len + 1 {
            if j < ps.len && ps[j] != ';' { continue; }
            let pn = ps[st..j];
            st = j + 1;
            if pn.len == 0 { continue; }
            if pn == "drop-deref" { a = 1; }
            else { mp_perr(str("invalid DropUnnecessaryAssumes pass parameter '", pn, "'")); }
        }
        return MP_DROP_UNNECESSARY_ASSUMES as i32, a, false;
    }
    if name == "move-auto-init" { return MP_MOVE_AUTO_INIT as i32, 0, false; }
    if name == "libcalls-shrinkwrap" { return MP_LIBCALLS_SHRINKWRAP as i32, 0, false; }
    if name == "jump-table-to-switch" { return MP_JUMP_TABLE_TO_SWITCH as i32, 0, false; }
    if name == "loop-sink" { return MP_LOOP_SINK as i32, 0, false; }
    if name == "mergeicmps" { return MP_MERGEICMPS as i32, 0, false; }
    if name == "dfa-jump-threading" { return MP_DFA_JUMP_THREADING as i32, 0, false; }
    if name == "print<delinearization>" { return MP_PRINT_DELINEARIZATION as i32, 0, true; }
    if name == "print<scev-division>" { return MP_PRINT_SCEV_DIVISION as i32, 0, true; }
    if name == "print<loop-cache-cost>" { return MP_PRINT_LOOP_CACHE_COST as i32, 0, true; }
    if name == "print<da>" { return MP_PRINT_DA as i32, 0, true; }
    if name == "print<da><normalized-results>" { return MP_PRINT_DA as i32, 1, true; }
    if name == "require<da>" || name == "invalidate<da>" { return MP_REQUIRE_DA as i32, 0, true; }
    if name == "callsite-splitting" { return MP_CALLSITE_SPLITTING as i32, 0, false; }
    return -1, 0, false;
}

// A module pass name -> (pass id, arg, required); pass id -1 if not ours.
fn mp_parse_module(name: const u8[:]) -> i32, i32, bool {
    if name == "forceattrs" { return MP_FORCEATTRS as i32, 0, false; }
    if name == "memprof-remove-attributes" { return MP_MEMPROF_REMOVE_ATTRIBUTES as i32, 0, false; }
    if name == "recompute-globalsaa" { return MP_RECOMPUTE_GLOBALSAA as i32, 0, false; }
    if name == "lower-comment-string" { return MP_LOWER_COMMENT_STRING as i32, 0, true; }
    if mp_param_name_is(name, "alloc-token") {
        // parseAllocTokenPassOptions (alloc_token.goose)
        let ps = if name.len > 11 { name[12..name.len - 1] } else { "" };
        return MP_ALLOC_TOKEN as i32, alloc_token_parse(ps), true;
    }
    if name == "annotation2metadata" { return MP_ANNOTATION2METADATA as i32, 0, false; }
    if name == "coro-early" { return MP_CORO_EARLY as i32, 0, true; }
    if name == "coro-cleanup" { return MP_CORO_CLEANUP as i32, 0, true; }
    if name == "openmp-opt" { return MP_OPENMP_OPT as i32, 0, false; }
    if name == "openmp-opt-postlink" { return MP_OPENMP_OPT as i32, 1, false; }
    if name == "attributor" { return MP_ATTRIBUTOR as i32, 0, false; }
    if name == "attributor-light" { return MP_ATTRIBUTOR_LIGHT as i32, 0, false; }
    if name == "called-value-propagation" { return MP_CALLED_VALUE_PROPAGATION as i32, 0, false; }
    if mp_param_name_is(name, "cg-profile") {
        let ps = mp_params(name, "cg-profile");
        if ps.len > 0 && ps != "in-lto-post-link" { mp_perr(str("invalid CGProfile pass parameter '", ps, "'")); }
        return MP_CG_PROFILE as i32, 0, false;
    }
    if name == "rel-lookup-table-converter" { return MP_REL_LOOKUP_TABLE_CONVERTER as i32, 0, false; }
    if name == "canonicalize-aliases" { return MP_CANONICALIZE_ALIASES as i32, 0, false; }
    if name == "name-anon-globals" { return MP_NAME_ANON_GLOBALS as i32, 0, false; }
    if name == "cross-dso-cfi" { return MP_CROSS_DSO_CFI as i32, 0, false; }
    if name == "globalsplit" { return MP_GLOBALSPLIT as i32, 0, false; }
    if name == "wholeprogramdevirt" { return MP_WHOLEPROGRAMDEVIRT as i32, 0, false; }
    if name == "lowertypetests" { return MP_LOWERTYPETESTS as i32, 0, false; }
    if name == "simplify-type-tests" { return MP_SIMPLIFY_TYPE_TESTS as i32, 0, false; }
    if name == "expand-variadics" { return MP_EXPAND_VARIADICS as i32, 0, false; }
    if name == "pgo-icall-prom" { return MP_PGO_ICALL_PROM as i32, 0, false; }
    if name == "mergefunc" { return MP_MERGEFUNC as i32, 0, false; }
    if name == "function-import" { return MP_FUNCTION_IMPORT as i32, 0, false; }
    if name == "require<module-summary>" { return MP_REQUIRE_MODULE_SUMMARY as i32, 0, true; }
    if name == "invalidate<module-summary>" { return MP_REQUIRE_MODULE_SUMMARY as i32, 1, true; }
    if mp_param_name_is(name, "drop-type-tests") {
        // parseDropTypeTestsPassOptions: default Assume
        var all: i32 = 0;
        each_split(mp_params(name, "drop-type-tests"), ';') {
            if it == "all" { all = 1; }
            else if it == "assume" { all = 0; }
            else if it.len > 0 { mp_perr(str("invalid DropTypeTestsPass parameter '", it, "'")); }
        };
        return MP_DROP_TYPE_TESTS as i32, all, false;
    }
    return -1, 0, false;
}

fn mp_is_ours(p: i64) -> bool { p >= 1400 && p < 1600 }

// A CGSCC pass name -> (pass id, arg, required); pass id -1 if not ours.
fn mp_parse_cgscc(name: const u8[:]) -> i32, i32, bool {
    if mp_param_name_is(name, "coro-split") {
        // parseCoroSplitPassOptions: parseSinglePassOption(Params, "reuse-storage", "CoroSplitPass")
        let ps = mp_params(name, "coro-split");
        var a: i32 = 0;
        if ps == "reuse-storage" { a = 1; }
        else if ps.len > 0 { mp_perr(str("invalid CoroSplitPass pass parameter '", ps, "'")); }
        return MP_CORO_SPLIT as i32, a, true;
    }
    if name == "coro-annotation-elide" { return MP_CORO_ANNOTATION_ELIDE as i32, 0, false; }
    if name == "openmp-opt-cgscc" { return MP_OPENMP_OPT_CGSCC as i32, 0, false; }
    if name == "attributor-cgscc" { return MP_ATTRIBUTOR_CGSCC as i32, 0, false; }
    if name == "attributor-light-cgscc" { return MP_ATTRIBUTOR_LIGHT_CGSCC as i32, 0, false; }
    return -1, 0, false;
}

fn mp_run_cgscc(p: i64, arg: i32, c: i32) -> u32 {
    match p {
        MP_CORO_SPLIT => { return coro_split_run_scc(c, arg != 0); },
        MP_CORO_ANNOTATION_ELIDE => { return coro_annotation_elide_run_scc(c); },
        MP_OPENMP_OPT_CGSCC => { return openmp_opt_cgscc_run(c, arg != 0); },
        MP_ATTRIBUTOR_CGSCC => { return attributor_cgscc_run(c); },
        MP_ATTRIBUTOR_LIGHT_CGSCC => { return attributor_light_cgscc_run(c); },
        _ => { fatal("internal: unknown misc CGSCC pass id"); return PA_ALL; },
    }
}

fn mp_class_name(p: i64) -> const u8[:] {
    return match p {
        MP_LOWER_EXPECT => "LowerExpectIntrinsicPass",
        MP_LOWER_CONSTANT_INTRINSICS => "LowerConstantIntrinsicsPass",
        MP_SINK => "SinkingPass",
        MP_SPECULATIVE_EXECUTION => "SpeculativeExecutionPass",
        MP_DIV_REM_PAIRS => "DivRemPairsPass",
        MP_FLOAT2INT => "Float2IntPass",
        MP_INFER_ALIGNMENT => "InferAlignmentPass",
        MP_MLDST_MOTION => "MergedLoadStoreMotionPass",
        MP_TAILCALLELIM => "TailCallElimPass",
        MP_CALLSITE_SPLITTING => "CallSiteSplittingPass",
        MP_EE_INSTRUMENT => "EntryExitInstrumenterPass",
        MP_TRANSFORM_WARNING => "WarnMissedTransformationsPass",
        MP_ANNOTATION_REMARKS => "AnnotationRemarksPass",
        MP_CORO_ELIDE => "CoroElidePass",
        MP_INJECT_TLI_MAPPINGS => "InjectTLIMappings",
        MP_ALIGNMENT_FROM_ASSUMPTIONS => "AlignmentFromAssumptionsPass",
        MP_DROP_UNNECESSARY_ASSUMES => "DropUnnecessaryAssumesPass",
        MP_MOVE_AUTO_INIT => "MoveAutoInitPass",
        MP_LIBCALLS_SHRINKWRAP => "LibCallsShrinkWrapPass",
        MP_JUMP_TABLE_TO_SWITCH => "JumpTableToSwitchPass",
        MP_LOOP_SINK => "LoopSinkPass",
        MP_MERGEICMPS => "MergeICmpsPass",
        MP_DFA_JUMP_THREADING => "DFAJumpThreadingPass",
        MP_PRINT_DELINEARIZATION => "DelinearizationPrinterPass",
        MP_PRINT_SCEV_DIVISION => "SCEVDivisionPrinterPass",
        MP_PRINT_DA => "DependenceAnalysisPrinterPass",
        1427 => "LoopInterchangePass",
        MP_PRINT_LOOP_CACHE_COST => "LoopCachePrinterPass",
        MP_CALLED_VALUE_PROPAGATION => "CalledValuePropagationPass",
        MP_CG_PROFILE => "CGProfilePass",
        MP_REL_LOOKUP_TABLE_CONVERTER => "RelLookupTableConverterPass",
        MP_CANONICALIZE_ALIASES => "CanonicalizeAliasesPass",
        MP_NAME_ANON_GLOBALS => "NameAnonGlobalPass",
        MP_CROSS_DSO_CFI => "CrossDSOCFIPass",
        MP_GLOBALSPLIT => "GlobalSplitPass",
        MP_WHOLEPROGRAMDEVIRT => "WholeProgramDevirtPass",
        MP_LOWERTYPETESTS => "LowerTypeTestsPass",
        MP_SIMPLIFY_TYPE_TESTS => "SimplifyTypeTestsPass",
        MP_DROP_TYPE_TESTS => "DropTypeTestsPass",
        MP_EXPAND_VARIADICS => "ExpandVariadicsPass",
        MP_PGO_ICALL_PROM => "PGOIndirectCallPromotion",
        MP_MERGEFUNC => "MergeFunctionsPass",
        MP_FUNCTION_IMPORT => "FunctionImportPass",
        MP_REQUIRE_MODULE_SUMMARY => "RequireAnalysisPass<ModuleSummaryIndexAnalysis>",
        MP_FORCEATTRS => "ForceFunctionAttrsPass",
        MP_MEMPROF_REMOVE_ATTRIBUTES => "MemProfRemoveInfo",
        MP_RECOMPUTE_GLOBALSAA => "RecomputeGlobalsAAPass",
        MP_LOWER_COMMENT_STRING => "LowerCommentStringPass",
        MP_ALLOC_TOKEN => "AllocTokenPass",
        MP_ANNOTATION2METADATA => "Annotation2MetadataPass",
        MP_CORO_EARLY => "CoroEarlyPass",
        MP_CORO_CLEANUP => "CoroCleanupPass",
        MP_OPENMP_OPT => "OpenMPOptPass",
        MP_ATTRIBUTOR => "AttributorPass",
        MP_ATTRIBUTOR_CGSCC => "AttributorCGSCCPass",
        MP_ATTRIBUTOR_LIGHT => "AttributorLightPass",
        MP_ATTRIBUTOR_LIGHT_CGSCC => "AttributorLightCGSCCPass",
        MP_CORO_SPLIT => "CoroSplitPass",
        MP_CORO_ANNOTATION_ELIDE => "CoroAnnotationElidePass",
        MP_OPENMP_OPT_CGSCC => "OpenMPOptCGSCCPass",
        _ => "Pass",
    };
}

fn mp_run_function(p: i64, arg: i32, fv: i32) -> u32 {
    match p {
        MP_LOWER_EXPECT => { return lower_expect_run(fv); },
        MP_NOOP_REQUIRE => { return PA_ALL; },
        MP_LOWER_CONSTANT_INTRINSICS => { st_touch(fv); return lower_constant_intrinsics_run(fv); },
        MP_SINK => { st_touch(fv); return sink_run(fv); },
        MP_SPECULATIVE_EXECUTION => { st_touch(fv); return speculative_execution_run(fv, arg != 0); },
        MP_DIV_REM_PAIRS => { st_touch(fv); return div_rem_pairs_run(fv); },
        MP_FLOAT2INT => { return float2int_run(fv); },
        MP_INFER_ALIGNMENT => { st_touch(fv); return infer_alignment_run(fv); },
        MP_MLDST_MOTION => { st_touch(fv); return mldst_motion_run(fv, arg != 0); },
        // arg 1: TailCallElimPass(UpdateFunctionEntryCount = false), as the default pipelines construct it
        MP_TAILCALLELIM => { st_touch(fv); return tailcallelim_run(fv, arg == 0); },
        MP_CALLSITE_SPLITTING => { st_touch(fv); return callsite_splitting_run(fv); },
        MP_EE_INSTRUMENT => { return ee_instrument_run(fv, arg != 0); },
        MP_TRANSFORM_WARNING => { return transform_warning_run(fv); },
        MP_ANNOTATION_REMARKS => { return PA_ALL; },
        MP_CORO_ELIDE => { return coro_elide_run(fv); },
        MP_INJECT_TLI_MAPPINGS => { if vl_active() { vl_inject_tli_mappings(fv); } return PA_ALL; },
        MP_ALIGNMENT_FROM_ASSUMPTIONS => { st_touch(fv); return alignment_from_assumptions_run(fv); },
        MP_DROP_UNNECESSARY_ASSUMES => { st_touch(fv); return drop_unnecessary_assumes_run(fv, arg != 0); },
        MP_MOVE_AUTO_INIT => { st_touch(fv); return move_auto_init_run(fv); },
        MP_LIBCALLS_SHRINKWRAP => { return libcalls_shrinkwrap_run(fv); },
        MP_JUMP_TABLE_TO_SWITCH => { return jump_table_to_switch_run(fv); },
        MP_LOOP_SINK => { return loop_sink_run(fv); },
        MP_MERGEICMPS => { st_touch(fv); return mergeicmps_run(fv); },
        MP_DFA_JUMP_THREADING => { st_touch(fv); return dfa_jump_threading_run(fv); },
        MP_PRINT_DELINEARIZATION => { print_delinearization(fv); return PA_ALL; },
        MP_PRINT_SCEV_DIVISION => { print_scev_division(fv); return PA_ALL; },
        MP_PRINT_DA => { print_da(fv, arg != 0); return PA_ALL; },
        MP_REQUIRE_DA => { return PA_ALL; },
        MP_PRINT_LOOP_CACHE_COST => { print_loop_cache_cost(fv); return PA_ALL; },
        _ => { fatal("internal: unknown misc function pass id"); return PA_ALL; },
    }
}

// Returns the module pass's preserved set (PA_ALL = no change).
fn mp_run_module(p: i64, arg: i32, m: i32) -> u32 {
    match p {
        MP_FORCEATTRS => { return if forceattrs_run(m) { PA_NONE } else { PA_ALL }; },
        MP_MEMPROF_REMOVE_ATTRIBUTES => { return memprof_remove_info_run(m); },
        MP_RECOMPUTE_GLOBALSAA => { return recompute_globalsaa_run(m); },
        MP_LOWER_COMMENT_STRING => { return lower_comment_string_run(m); },
        MP_ALLOC_TOKEN => { return alloc_token_full_run(m, arg); },
        MP_ANNOTATION2METADATA => { return PA_ALL; },
        MP_CORO_EARLY => { return coro_early_run(m); },
        MP_CORO_CLEANUP => { return coro_cleanup_run(m); },
        MP_OPENMP_OPT => { return openmp_opt_module_run(m, arg != 0); },
        MP_ATTRIBUTOR => { return attributor_module_run(m); },
        MP_ATTRIBUTOR_LIGHT => { return attributor_light_module_run(m); },
        MP_CALLED_VALUE_PROPAGATION => { return called_value_propagation_run(m); },
        MP_CG_PROFILE => { return cg_profile_run(m); },
        MP_REL_LOOKUP_TABLE_CONVERTER => { return rel_lookup_table_converter_run(m); },
        MP_CANONICALIZE_ALIASES => { return if canonicalize_aliases_run(m) { PA_NONE } else { PA_ALL }; },
        MP_NAME_ANON_GLOBALS => { return if name_anon_globals_run(m) { PA_NONE } else { PA_ALL }; },
        MP_CROSS_DSO_CFI => { return if cross_dso_cfi_run(m) { PA_NONE } else { PA_ALL }; },
        MP_GLOBALSPLIT => { return if globalsplit_run(m) { PA_NONE } else { PA_ALL }; },
        MP_WHOLEPROGRAMDEVIRT => { return if wholeprogramdevirt_run(m) { PA_NONE } else { PA_ALL }; },
        MP_LOWERTYPETESTS => { return if lowertypetests_run(m) { PA_NONE } else { PA_ALL }; },
        MP_SIMPLIFY_TYPE_TESTS => { return if simplify_type_tests_run(m) { PA_NONE } else { PA_ALL }; },
        MP_DROP_TYPE_TESTS => { return if drop_type_tests_run(m, arg != 0) { PA_NONE } else { PA_ALL }; },
        MP_EXPAND_VARIADICS => { return if expand_variadics_run(m) { PA_NONE } else { PA_ALL }; },
        MP_PGO_ICALL_PROM => { return if pgo_icp_run(m, (arg & 1) != 0, (arg & 2) != 0) { PA_NONE } else { PA_ALL }; },
        MP_MERGEFUNC => { return if mergefunc_run(m) { PA_NONE } else { PA_ALL }; },
        MP_FUNCTION_IMPORT => { function_import_run(m); return PA_ALL; },
        // ModuleSummaryIndexAnalysis: nothing is printed unless -module-summary-dot-file names a file
        MP_REQUIRE_MODULE_SUMMARY => { if arg == 0 { sm_build(m); } return PA_ALL; },
        _ => { fatal("internal: unknown misc module pass id"); return PA_ALL; },
    }
}
