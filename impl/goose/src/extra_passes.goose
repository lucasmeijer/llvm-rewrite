// Registration and dispatch of the passes outside the default pipelines (the L1.extra.* units; pass ids
// 1600..1999). passmgr.goose calls xp_parse_* while parsing a pipeline and xp_run_* for these ids, like
// misc_passes.goose does for 1400..1599. Parameter parsing follows llvm/lib/Passes/PassBuilder.cpp.
import std;
import stack_safety;
import hash_recognize;
import ir;
import irutil;
import instinfo;
import psi;
import ic;
import analyses;
import flags;
import scalarizer;
import scalarize_masked;
import guards;
import guard_widening;
import loop_predication;
import irce;
import lower_switch;
import unify_loop_exits;
import fix_irreducible;
import regioninfo;
import structurize_cfg;
import loop_flatten;
import loop_fusion;
import nary_reassociate;
import separate_const_offset_from_gep;
import slsr;
import loop_bound_split;
import loop_versioning_licm;
import hardware_loops;
import loop_unroll_and_jam;
import lower_matrix;
import utility_passes;
import ir_normalizer;
import assume;
import lint;
import expand_ir_insts;
import gvn_hoist;
import gvn_sink;
import code_extractor;
import hot_cold_split;
import partial_inliner;
import predicate_info;
import newgvn;
import ir_similarity;
import ir_outliner;
import lsv;
import objcarc_opts;
import sbv_pass;
import rs4gc;
import place_safepoints;
import safepoint_verifier;
import declare_to_assign;
import ir2vec;
import structural_hash;
import func_properties;
import ctx_prof_flatten;
import kcfi;
import gcov;
import jmc;
import instrprof;
import pgo_gen;
import pgo_use;
import pgo_memop;
import prof_verify;
import instrumentor;
import sancov;
import tsan;
import rtsan;
import tysan;
import asan;
import nsan;
import msan;
import sanmd;
import lower_allow_check;
import bounds_checking;
import infer_address_spaces;
import memprof;
import memprof_ccg_build;
import memprof_ccg_stack;
import memprof_ccg_clone;
import memprof_ccg_pass;
import memprof_use;
import add_discriminators;
import sample_profile_pass;
import sample_profile_probe;
import dfsan;
import hwasan;

let XP_SCALARIZER = 1600;   // arg: bit 0 = variable-insert-extract, bit 1 = load-store, bits 8.. = min-bits
let XP_SCALARIZE_MASKED = 1601;
let XP_LOWER_GUARD_INTRINSIC = 1602;
let XP_MAKE_GUARDS_EXPLICIT = 1603;
let XP_LOWER_WIDENABLE_CONDITION = 1604;
let XP_GUARD_WIDENING = 1605;
let XP_IRCE = 1606;
let XP_LOWER_SWITCH = 1607;
let XP_UNIFY_LOOP_EXITS = 1608;
let XP_FIX_IRREDUCIBLE = 1609;
let XP_PRINT_REGIONS = 1610;
let XP_LOOP_FUSION = 1612;
let XP_NARY_REASSOCIATE = 1613;
let XP_SEPARATE_CONST_OFFSET_FROM_GEP = 1614;   // arg: 1 = lower-gep
let XP_SLSR = 1615;
let XP_HARDWARE_LOOPS = 1616;   // arg: hwl_parse_options
let XP_INVALIDATE_ALL = 1617;   // InvalidateAllAnalysesPass
let XP_LOWER_MATRIX = 1618;     // arg: 1 = minimal
let XP_INSTNAMER = 1619;
let XP_STRIP_CONVERGENCE = 1620;
let XP_REG2MEM = 1621;
let XP_NORMALIZE = 1622;   // arg: irn_parse_options
let XP_PRINT_CFG_SCCS = 1623;
let XP_STRIP_GC_RELOCATES = 1624;
let XP_CFGUARD = 1625;
let XP_LOOP_DATA_PREFETCH = 1647;
let XP_PRINT_PREDICATE_INFO = 1650;
let XP_NEWGVN = 1651;
let XP_LOAD_STORE_VECTORIZER = 1652;
let XP_OBJC_ARC = 1654;
let XP_PA_EVAL = 1655;
let XP_SANDBOX_VECTORIZER = 1653;
let XP_PLACE_SAFEPOINTS = 1656;
let XP_VERIFY_SAFEPOINT_IR = 1657;
let XP_DECLARE_TO_ASSIGN = 1658;
let XP_ADD_DISCRIMINATORS = 1671;
// Names that leave the IR alone: analyses nothing here prints (RequireAnalysisPass; arg = which, for the class
// name; function ones use XP_REQUIRE_NOOP_FN with arg >= 10), the statistics passes and ExtraFunctionPassManager<ShouldRunExtraVectorPasses> parsed from text (empty)
let XP_STATS_NOOP_FN = 1660;
let XP_EXTRA_VECTOR_PASSES = 1661;
let XP_PRINT_FUNC_PROPERTIES = 1662;
let XP_KCFI = 1664;
let XP_LOWER_ALLOW_CHECK = 1665;
let XP_BOUNDS_CHECKING = 1666;   // arg: bounds_checking.goose's BC_* option bits
let XP_INFER_ADDRESS_SPACES = 1663;
let XP_COMPLEX_DEINTERLEAVING = 1648;
let XP_X86_LOWER_AMX_INTRINSICS = 1649;
let XP_LOOP_IDIOM_VECTORIZE = 1808;
let XP_REQUIRE_DDG = 1809;
let XP_REQUIRE_NOOP_LOOP = 1810;
let XP_NOOP_LOOPNEST = 1811;
let XP_FLATTEN_CFG = 1626;
let XP_ASSUME_BUILDER = 1627;
let XP_ASSUME_SIMPLIFY = 1628;
let XP_REQUIRE_ASSUMPTIONS = 1629;
let XP_INVALIDATE_ASSUMPTIONS = 1630;
let XP_PRINT_UNIFORMITY = 1631;
let XP_PRINT_FUNCTION = 1633;
let XP_HELLOWORLD = 1634;
let XP_INLINE_ASM_PREPARE = 1635;
let XP_SJLJ_EH_PREPARE = 1636;
let XP_GC_LOWERING = 1637;
let XP_LOWER_INVOKE = 1638;
let XP_LOWER_ATOMIC = 1639;
let XP_INDIRECTBR_EXPAND = 1640;
let XP_LINT = 1641;
let XP_EXPAND_IR_INSTS = 1642;
let XP_PRINT_INLINE_COST = 1643;
let XP_GVN_HOIST = 1644;
let XP_GVN_SINK = 1645;
let XP_PRINT_ASSUMPTIONS = 1646;
let XP_REQUIRE_NOOP_FN = 1632;      // require<uniformity>, require<ssp-layout> (analyses without IR effects)
// module passes
let XP_METARENAMER = 1900;
let XP_STRIP = 1901;
let XP_STRIP_NONDEBUG = 1902;
let XP_STRIP_DEAD_CG_PROFILE = 1903;
let XP_LOWER_GLOBAL_DTORS = 1904;
let XP_LOWER_IFUNC = 1905;
let XP_FATLTO_CLEANUP = 1906;
let XP_STRIP_DEAD_DEBUG_INFO = 1907;
let XP_HIPSTDPAR_INTERPOSE_ALLOC = 1908;
let XP_HIPSTDPAR_MATH_FIXUP = 1909;
let XP_PRINT_MODULE_DEBUGINFO = 1910;
let XP_LOWER_EMUTLS = 1911;
let XP_PRINT_INLINE_ADVISOR = 1912;
let XP_PRINT_MODULE = 1914;
let XP_SHADOW_STACK_GC_LOWERING = 1915;
let XP_REQUIRE_COLLECTOR_METADATA = 1916;
let XP_GLOBAL_MERGE = 1917;
let XP_PRINT_PROFILE_SUMMARY = 1918;
let XP_LOOP_EXTRACT = 1919;
let XP_HOT_COLD_SPLIT = 1920;
let XP_PARTIAL_INLINER = 1921;
let XP_BLOCK_EXTRACTOR = 1922;
let XP_REWRITE_SYMBOLS = 1923;
let XP_STATIC_DATA_ANNOTATOR = 1924;
let XP_X86_WINEHSTATE = 1925;
let XP_REQUIRE_STATIC_DATA_PROFILE_INFO = 1926;
let XP_PRINT_IR_SIMILARITY = 1927;
let XP_IR_OUTLINER = 1928;
let XP_RS4GC = 1929;
let XP_REQUIRE_NOOP_MODULE = 1930;
let XP_INVALIDATE_ALL_MODULE = 1931;
let XP_PRINT_IR2VEC = 1932;
let XP_PRINT_IR2VEC_VOCAB = 1933;
let XP_PRINT_STRUCTURAL_HASH = 1934;
let XP_CTX_PROF_FLATTEN = 1935;
let XP_JMC = 1936;
let XP_INSTRPROF = 1937;
let XP_INSTRUMENTOR = 1938;
let XP_SANCOV = 1939;
let XP_SANMD = 1940;
let XP_GCOV = 1941;
let XP_TSAN_MODULE = 1942;
let XP_RTSAN = 1943;
let XP_TYSAN = 1944;
let XP_NSAN = 1945;
let XP_ASAN = 1946;   // arg: bit 0 = kernel, bit 1 = use-after-scope
let XP_MSAN = 1947;   // arg: bit 0 = recover, bit 1 = kernel, bit 2 = eager-checks, arg >> 3 = track-origins
let XP_PGO_INSTR_GEN = 1948;   // arg: 1 = CSFDO
let XP_PGO_INSTR_USE = 1949;   // arg: 1 = CS
let XP_PROF_VERIFY = 1950;
let XP_PGO_FORCE_FUNCTION_ATTRS = 1951;
let XP_TSAN = 1667;
let XP_PGO_MEMOP_OPT = 1668;
let XP_PROF_INJECT = 1669;
let XP_MEMPROF = 1670;
let XP_MEMPROF_MODULE = 1952;
let XP_MEMPROF_CCD = 1953;
let XP_MEMPROF_USE = 1954;
let XP_SAMPLE_PROFILE = 1955;
let XP_PSEUDO_PROBE = 1956;
let XP_PSEUDO_PROBE_UPDATE = 1957;
let XP_DFSAN = 1958;
let XP_HWASAN = 1959;   // arg: bit 0 = kernel, bit 1 = recover
let XP_PRINT_STACK_SAFETY = 1960;
let XP_PRINT_STACK_SAFETY_LOCAL = 1672;
let XP_PRINT_STACK_LIFETIME = 1673;   // arg: 1 = must
let XP_PRINT_HASH_RECOGNIZE = 1812;
let XP_REQUIRE_INLINE_ADVISOR = 1913;
let XP_STRUCTURIZE_CFG = 1611;   // arg: 1 = skip-uniform-regions
// loop passes
let XP_GUARD_WIDENING_LOOP = 1800;
let XP_LOOP_PREDICATION = 1801;
let XP_LOOP_FLATTEN = 1802;       // a loop-nest pass
let XP_LOOP_BOUND_SPLIT = 1803;
let XP_LOOP_VERSIONING_LICM = 1804;
let XP_LOOP_UNROLL_AND_JAM = 1805;   // a loop-nest pass
let XP_INVALIDATE_ALL_LOOP = 1806;
let XP_PRINT_LOOP = 1807;

fn xp_params(name: const u8[:], base: const u8[:]) -> const u8[:] {
    if name.len <= base.len { return ""; }
    return name[base.len + 1..name.len - 1];
}
fn xp_param_name_is(name: const u8[:], base: const u8[:]) -> bool {
    if !starts_with(name, base) { return false; }
    let rest = name[base.len..];
    if rest.len == 0 { return true; }
    return rest[0] == '<' && rest[rest.len - 1] == '>';
}
// parseGlobalMergeOptions (llvm/lib/Passes/PassBuilder.cpp) -> global_merge_run's arg: max-offset << 8 | bits
// (1 group-by-use, 2 merge-const, 4 merge-const-aggressive, 8 merge-external, 16 ignore-single-use)
fn xp_global_merge_params(params0: const u8[:]) -> i32 {
    var bits: i32 = 1 | 8 | 16;
    var off: i64 = 0;
    var params = params0;
    while params.len > 0 {
        var e: i64 = 0;
        while e < params.len && params[e] != ';' { e++; }
        var p = params[..e];
        params = if e < params.len { params[e + 1..] } else { params[params.len..] };
        var enable = true;
        if starts_with(p, "no-") { enable = false; p = p[3..]; }
        var bit: i32 = 0;
        if p == "group-by-use" { bit = 1; }
        else if p == "ignore-single-use" { bit = 16; }
        else if p == "merge-const" { bit = 2; }
        else if p == "merge-const-aggressive" { bit = 4; }
        else if p == "merge-external" { bit = 8; }
        else if starts_with(p, "max-offset=") {
            let v, ok = xp_parse_uint(p[11..]);
            if !ok || v > 0xFFFFFFFF { xp_perr(str("invalid GlobalMergePass parameter '", p[11..], "'")); }
            if v > 0x7FFFFF { fatal("global-merge: max-offset over 2^23 is not supported"); }
            off = v;
        } else {
            // LLVM's message names the parameters after this one
            xp_perr(str("invalid global-merge pass parameter '", params, "'"));
        }
        if bit != 0 { if enable { bits |= bit; } else { bits &= ~bit; } }
    }
    return bits | ((off as i32) << 8);
}

fn xp_not_ported(what: const u8[:]) { fatal(str(what, " is not ported yet")); }
fn xp_perr(msg: const u8[:]) {
    write_stderr(str("opt: ", msg, "\n"));
    exit(1);
}
fn xp_parse_uint(s: const u8[:]) -> i64, bool {
    // StringRef::getAsInteger(0, unsigned): decimal, 0x hex, 0 octal
    if s.len == 0 { return 0, false; }
    var radix: i64 = 10;
    var k: i64 = 0;
    if s.len > 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X') { radix = 16; k = 2; }
    else if s.len > 1 && s[0] == '0' { radix = 8; k = 1; }
    var v: i64 = 0;
    while k < s.len {
        let c = s[k];
        var d: i64 = -1;
        if c >= '0' && c <= '9' { d = (c - '0') as i64; }
        else if c >= 'a' && c <= 'f' { d = (c - 'a') as i64 + 10; }
        else if c >= 'A' && c <= 'F' { d = (c - 'A') as i64 + 10; }
        if d < 0 || d >= radix { return 0, false; }
        v = v * radix + d;
        if v > 0xFFFFFFFF { return 0, false; }
        k++;
    }
    return v, true;
}

// parseScalarizerOptions
fn xp_parse_scalarizer(ps: const u8[:]) -> i32 {
    var vie = true;
    var ls = false;
    var mb: i64 = 0;
    var st: i64 = 0;
    for j in 0..ps.len + 1 {
        if j < ps.len && ps[j] != ';' { continue; }
        var pn = ps[st..j];
        st = j + 1;
        if j == ps.len && pn.len == 0 { break; }
        if starts_with(pn, "min-bits=") {
            let v, ok = xp_parse_uint(pn[9..]);
            if !ok { xp_perr(str("invalid argument to Scalarizer pass min-bits parameter: '", pn[9..], "'")); }
            mb = v;
            continue;
        }
        var en = true;
        if starts_with(pn, "no-") { en = false; pn = pn[3..]; }
        if pn == "load-store" { ls = en; }
        else if pn == "variable-insert-extract" { vie = en; }
        else { xp_perr(str("invalid Scalarizer pass parameter '", pn, "'")); }
    }
    if mb > 0x7FFFFF { xp_perr("Scalarizer min-bits above 2^23 is not supported in the Goose opt"); }
    var a: i32 = (mb as i32) << 8;
    if vie { a |= 1; }
    if ls { a |= 2; }
    return a;
}

// A function pass name -> (pass id, arg, required); pass id -1 if not ours.
fn xp_parse_function(name: const u8[:]) -> i32, i32, bool {
    if xp_param_name_is(name, "scalarizer") {
        return XP_SCALARIZER as i32, xp_parse_scalarizer(xp_params(name, "scalarizer")), false;
    }
    if name == "scalarize-masked-mem-intrin" { return XP_SCALARIZE_MASKED as i32, 0, false; }
    if name == "pgo-memop-opt" { return XP_PGO_MEMOP_OPT as i32, 0, false; }
    if name == "prof-inject" { return XP_PROF_INJECT as i32, 0, false; }
    if name == "lower-guard-intrinsic" { return XP_LOWER_GUARD_INTRINSIC as i32, 0, false; }
    if name == "make-guards-explicit" { return XP_MAKE_GUARDS_EXPLICIT as i32, 0, false; }
    if name == "lower-widenable-condition" { return XP_LOWER_WIDENABLE_CONDITION as i32, 0, false; }
    if name == "guard-widening" { return XP_GUARD_WIDENING as i32, 0, false; }
    if name == "irce" { return XP_IRCE as i32, 0, false; }
    if name == "lower-switch" { return XP_LOWER_SWITCH as i32, 0, false; }
    if name == "unify-loop-exits" { return XP_UNIFY_LOOP_EXITS as i32, 0, true; }   // RequiredPassInfoMixin
    if name == "fix-irreducible" { return XP_FIX_IRREDUCIBLE as i32, 0, false; }
    if name == "print<regions>" { return XP_PRINT_REGIONS as i32, 0, true; }
    if name == "loop-fusion" { return XP_LOOP_FUSION as i32, 0, false; }
    if name == "nary-reassociate" { return XP_NARY_REASSOCIATE as i32, 0, false; }
    if name == "slsr" { return XP_SLSR as i32, 0, false; }
    if name == "load-store-vectorizer" { return XP_LOAD_STORE_VECTORIZER as i32, 0, false; }
    if name == "sandbox-vectorizer" { return XP_SANDBOX_VECTORIZER as i32, 0, false; }
    if name == "invalidate<all>" { return XP_INVALIDATE_ALL as i32, 0, false; }
    if name == "instnamer" { return XP_INSTNAMER as i32, 0, false; }
    if name == "strip-convergence-intrinsics" { return XP_STRIP_CONVERGENCE as i32, 0, false; }
    if name == "reg2mem" { return XP_REG2MEM as i32, 0, false; }
    if name == "print<cfg-sccs>" { return XP_PRINT_CFG_SCCS as i32, 0, true; }
    if name == "strip-gc-relocates" { return XP_STRIP_GC_RELOCATES as i32, 0, false; }
    if name == "cfguard" { return XP_CFGUARD as i32, 0, false; }
    if name == "loop-data-prefetch" { return XP_LOOP_DATA_PREFETCH as i32, 0, false; }
    if name == "print<predicate-info>" { return XP_PRINT_PREDICATE_INFO as i32, 0, true; }
    if name == "newgvn" { return XP_NEWGVN as i32, 0, false; }
    if name == "objc-arc" { return XP_OBJC_ARC as i32, 0, false; }
    if name == "pa-eval" { return XP_PA_EVAL as i32, 0, true; }
    if name == "place-safepoints" { return XP_PLACE_SAFEPOINTS as i32, 0, false; }
    if name == "verify<safepoint-ir>" { return XP_VERIFY_SAFEPOINT_IR as i32, 0, true; }
    if name == "declare-to-assign" { return XP_DECLARE_TO_ASSIGN as i32, 0, false; }
    if name == "add-discriminators" { return XP_ADD_DISCRIMINATORS as i32, 0, false; }
    if name == "require<no-op-function>" { return XP_REQUIRE_NOOP_FN as i32, 10, true; }
    if name == "require<access-info>" { return XP_REQUIRE_NOOP_FN as i32, 11, true; }
    if name == "require<ephemerals>" { return XP_REQUIRE_NOOP_FN as i32, 12, true; }
    if name == "count-visits" { return XP_STATS_NOOP_FN as i32, 0, false; }
    if name == "instcount" || name == "instcount<pre-opt>" { return XP_STATS_NOOP_FN as i32, 1, false; }
    if name == "extra-vector-passes" { return XP_EXTRA_VECTOR_PASSES as i32, 0, true; }
    if name == "print<func-properties>" { return XP_PRINT_FUNC_PROPERTIES as i32, 0, true; }
    if name == "kcfi" { return XP_KCFI as i32, 0, true; }
    if name == "tsan" { return XP_TSAN as i32, 0, true; }
    if name == "memprof" { return XP_MEMPROF as i32, 0, true; }
    if xp_param_name_is(name, "lower-allow-check") {
        return XP_LOWER_ALLOW_CHECK as i32, lower_allow_check_parse(xp_params(name, "lower-allow-check")), true;
    }
    if xp_param_name_is(name, "bounds-checking") {
        return XP_BOUNDS_CHECKING as i32, bounds_checking_parse(xp_params(name, "bounds-checking")), true;
    }
    if name == "infer-address-spaces" { return XP_INFER_ADDRESS_SPACES as i32, 0, false; }
    if name == "complex-deinterleaving" { return XP_COMPLEX_DEINTERLEAVING as i32, 0, false; }
    if name == "x86-lower-amx-intrinsics" { return XP_X86_LOWER_AMX_INTRINSICS as i32, 0, false; }
    if name == "flatten-cfg" { return XP_FLATTEN_CFG as i32, 0, false; }
    if name == "assume-builder" { return XP_ASSUME_BUILDER as i32, 0, false; }
    if name == "assume-simplify" { return XP_ASSUME_SIMPLIFY as i32, 0, false; }
    if name == "require<assumptions>" { return XP_REQUIRE_ASSUMPTIONS as i32, 0, true; }
    if name == "invalidate<assumptions>" { return XP_INVALIDATE_ASSUMPTIONS as i32, 0, true; }
    if name == "print<uniformity>" { return XP_PRINT_UNIFORMITY as i32, 0, true; }
    if name == "print<inline-cost>" { return XP_PRINT_INLINE_COST as i32, 0, true; }
    if name == "gvn-hoist" { return XP_GVN_HOIST as i32, 0, false; }
    if name == "gvn-sink" { return XP_GVN_SINK as i32, 0, false; }
    if name == "print<assumptions>" { return XP_PRINT_ASSUMPTIONS as i32, 0, true; }
    if name == "print<stack-safety-local>" { return XP_PRINT_STACK_SAFETY_LOCAL as i32, 0, true; }
    if xp_param_name_is(name, "print<stack-lifetime>") {
        // parseStackLifetimeOptions
        var ps = xp_params(name, "print<stack-lifetime>");
        var must: i32 = 0;
        while ps.len > 0 {
            var k: i64 = 0;
            while k < ps.len && ps[k] != ';' { k++; }
            let pn = ps[..k];
            if pn == "may" { must = 0; }
            else if pn == "must" { must = 1; }
            else { xp_perr(str("invalid StackLifetime parameter '", pn, "'")); }
            ps = if k < ps.len { ps[k + 1..] } else { ps[ps.len..] };
        }
        return XP_PRINT_STACK_LIFETIME as i32, must, true;
    }
    if name == "print" { return XP_PRINT_FUNCTION as i32, 0, true; }
    if name == "helloworld" { return XP_HELLOWORLD as i32, 0, false; }
    if name == "inline-asm-prepare" { return XP_INLINE_ASM_PREPARE as i32, 0, true; }
    if name == "sjlj-eh-prepare" { return XP_SJLJ_EH_PREPARE as i32, 0, true; }
    if name == "gc-lowering" { return XP_GC_LOWERING as i32, 0, true; }
    if name == "lower-invoke" { return XP_LOWER_INVOKE as i32, 0, false; }
    if name == "lower-atomic" { return XP_LOWER_ATOMIC as i32, 0, true; }
    if name == "indirectbr-expand" { return XP_INDIRECTBR_EXPAND as i32, 0, true; }
    if xp_param_name_is(name, "expand-ir-insts") {
        // parseExpandIRInstsOptions: O0..O3 (the level only decides whether an AssumptionCache is passed, which only
        // FRem expansion uses)
        let ps = xp_params(name, "expand-ir-insts");
        if ps.len > 0 && ps != "O0" && ps != "O1" && ps != "O2" && ps != "O3" { xp_perr(str("invalid expand-ir-insts pass parameter '", ps, "'")); }
        return XP_EXPAND_IR_INSTS as i32, 0, true;
    }
    if xp_param_name_is(name, "lint") {
        // parseLintOptions: parseSinglePassOption(Params, "abort-on-error", "LintPass")
        let ps = xp_params(name, "lint");
        var arg: i32 = 0;
        if ps.len > 0 {
            if ps == "abort-on-error" { arg = 1; }
            else { xp_perr(str("invalid LintPass pass parameter '", ps, "'")); }
        }
        return XP_LINT as i32, arg, true;
    }
    if name == "require<uniformity>" || name == "invalidate<uniformity>" { return XP_REQUIRE_NOOP_FN as i32, 0, true; }
    if name == "require<ssp-layout>" || name == "invalidate<ssp-layout>" { return XP_REQUIRE_NOOP_FN as i32, 1, true; }
    if xp_param_name_is(name, "normalize") { return XP_NORMALIZE as i32, irn_parse_options(xp_params(name, "normalize")), false; }
    if xp_param_name_is(name, "lower-matrix-intrinsics") {
        // parseSinglePassOption(Params, "minimal", "LowerMatrixIntrinsics")
        var ps = xp_params(name, "lower-matrix-intrinsics");
        var arg: i32 = 0;
        while ps.len > 0 {
            var j: i64 = 0;
            while j < ps.len && ps[j] != ';' { j++; }
            let pn = ps[..j];
            if pn == "minimal" { arg = 1; }
            else { xp_perr(str("invalid LowerMatrixIntrinsics pass parameter '", pn, "'")); }
            ps = if j < ps.len { ps[j + 1..] } else { ps[ps.len..] };
        }
        return XP_LOWER_MATRIX as i32, arg, true;
    }
    if xp_param_name_is(name, "hardware-loops") {
        return XP_HARDWARE_LOOPS as i32, hwl_parse_options(xp_params(name, "hardware-loops")), false;
    }
    if xp_param_name_is(name, "separate-const-offset-from-gep") {
        // parseSinglePassOption(Params, "lower-gep", "SeparateConstOffsetFromGEP")
        var ps = xp_params(name, "separate-const-offset-from-gep");
        var arg: i32 = 0;
        while ps.len > 0 {
            var j: i64 = 0;
            while j < ps.len && ps[j] != ';' { j++; }
            let pn = ps[..j];
            if pn == "lower-gep" { arg = 1; }
            else { xp_perr(str("invalid SeparateConstOffsetFromGEP pass parameter '", pn, "'")); }
            ps = if j < ps.len { ps[j + 1..] } else { ps[ps.len..] };
        }
        return XP_SEPARATE_CONST_OFFSET_FROM_GEP as i32, arg, false;
    }
    if xp_param_name_is(name, "structurizecfg") {
        // parseStructurizeCFGPassOptions: skip-uniform-regions
        let ps = xp_params(name, "structurizecfg");
        var arg: i32 = 0;
        if ps.len > 0 {
            if ps == "skip-uniform-regions" { arg = 1; }
            else if ps == "no-skip-uniform-regions" { arg = 0; }
            else { xp_perr(str("invalid StructurizeCFG pass parameter '", ps, "'")); }
        }
        return XP_STRUCTURIZE_CFG as i32, arg, true;   // RequiredPassInfoMixin
    }
    return -1, 0, false;
}

// A loop pass name -> (pass id, arg, required); pass id -1 if not ours.
fn xp_parse_loop(name: const u8[:]) -> i32, i32, bool {
    if name == "guard-widening" { return XP_GUARD_WIDENING_LOOP as i32, 0, false; }
    if name == "loop-predication" { return XP_LOOP_PREDICATION as i32, 0, false; }
    if name == "loop-flatten" { return XP_LOOP_FLATTEN as i32, 0, false; }
    if name == "loop-bound-split" { return XP_LOOP_BOUND_SPLIT as i32, 0, false; }
    if name == "loop-versioning-licm" { return XP_LOOP_VERSIONING_LICM as i32, 0, false; }
    if name == "loop-unroll-and-jam" { return XP_LOOP_UNROLL_AND_JAM as i32, 0, false; }
    if name == "invalidate<all>" { return XP_INVALIDATE_ALL_LOOP as i32, 0, false; }
    if name == "print" { return XP_PRINT_LOOP as i32, 0, true; }
    if name == "loop-idiom-vectorize" { return XP_LOOP_IDIOM_VECTORIZE as i32, 0, false; }
    if name == "require<ddg>" { return XP_REQUIRE_DDG as i32, 0, true; }
    if name == "require<no-op-loop>" { return XP_REQUIRE_NOOP_LOOP as i32, 0, true; }
    if name == "require<should-run-extra-simple-loop-unswitch>" { return XP_REQUIRE_NOOP_LOOP as i32, 1, true; }
    if name == "no-op-loopnest" { return XP_NOOP_LOOPNEST as i32, 0, false; }
    if name == "print<hash-recognize>" { return XP_PRINT_HASH_RECOGNIZE as i32, 0, true; }
    return -1, 0, false;
}

// WinEHStateFnPassImpl::runOnFunction does nothing unless a function (not available_externally) has a funclet
// personality and an EH pad
fn xp_x86_winehstate_check(m: i32) {
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) && globs[glob_of(f)].linkage as i64 != LK_AVAILABLE_EXTERNALLY {
            let p = ic::classify_eh_personality(f);
            if p == ic::EHP_MSVC_CXX || p == ic::EHP_MSVC_X86SEH || p == ic::EHP_MSVC_TABLESEH || p == ic::EHP_CORECLR {
                var bb = func_first_block(f);
                while bb >= 0 {
                    let fnp = first_non_phi(bb);
                    if fnp >= 0 && inst_is_eh_pad(fnp) { xp_not_ported("x86-winehstate on a function with funclet EH pads"); }
                    bb = block_next(bb);
                }
            }
        }
        f = globs[glob_of(f)].next;
    }
}

// A module pass name -> (pass id, arg, required); pass id -1 if not ours.
fn xp_parse_module(name: const u8[:]) -> i32, i32, bool {
    if name == "metarenamer" { return XP_METARENAMER as i32, 0, false; }
    if name == "require<no-op-module>" { return XP_REQUIRE_NOOP_MODULE as i32, 0, true; }
    if name == "require<callgraph>" { return XP_REQUIRE_NOOP_MODULE as i32, 1, true; }
    if name == "require<inline-advisor>" { return XP_REQUIRE_NOOP_MODULE as i32, 2, true; }
    if name == "require<ir-similarity>" { return XP_REQUIRE_NOOP_MODULE as i32, 3, true; }
    if name == "invalidate<all>" { return XP_INVALIDATE_ALL_MODULE as i32, 0, false; }
    if name == "print<ir2vec>" { return XP_PRINT_IR2VEC as i32, 0, true; }
    if name == "ctx-prof-flatten" { return XP_CTX_PROF_FLATTEN as i32, 0, false; }
    if name == "jmc-instrumenter" { return XP_JMC as i32, 0, true; }
    if name == "instrprof" { return XP_INSTRPROF as i32, 0, false; }
    if name == "pgo-instr-gen" { return XP_PGO_INSTR_GEN as i32, 0, false; }
    if name == "pgo-instr-use" { return XP_PGO_INSTR_USE as i32, 0, false; }
    if name == "prof-verify" { return XP_PROF_VERIFY as i32, 0, false; }
    if name == "pgo-force-function-attrs" { return XP_PGO_FORCE_FUNCTION_ATTRS as i32, 0, false; }
    if name == "instrumentor" { return XP_INSTRUMENTOR as i32, 0, true; }
    if name == "sancov-module" { return XP_SANCOV as i32, 0, true; }
    if name == "memprof-module" { return XP_MEMPROF_MODULE as i32, 0, true; }
    if name == "memprof-context-disambiguation" { return XP_MEMPROF_CCD as i32, 0, false; }
    if name == "sample-profile" { return XP_SAMPLE_PROFILE as i32, 0, false; }
    if name == "pseudo-probe" { return XP_PSEUDO_PROBE as i32, 0, false; }
    if name == "dfsan" { return XP_DFSAN as i32, 0, true; }
    if name == "pseudo-probe-update" { return XP_PSEUDO_PROBE_UPDATE as i32, 0, false; }
    if xp_param_name_is(name, "memprof-use") {
        // parseMemProfUsePassOptions: the argument is the interned file name
        var ps = xp_params(name, "memprof-use");
        var file: const u8[:] = "";
        while ps.len > 0 {
            var k: i64 = 0;
            while k < ps.len && ps[k] != ';' { k++; }
            let pn = ps[0..k];
            if starts_with(pn, "profile-filename=") { file = pn[17..]; }
            else { xp_perr(str("invalid MemProfUse pass parameter '", pn, "'")); }
            ps = if k < ps.len { ps[k + 1..] } else { ps[ps.len..] };
        }
        return XP_MEMPROF_USE as i32, intern(file), false;
    }
    if name == "tsan-module" { return XP_TSAN_MODULE as i32, 0, true; }
    if name == "rtsan" { return XP_RTSAN as i32, 0, true; }
    if name == "tysan" { return XP_TYSAN as i32, 0, true; }
    if name == "nsan" { return XP_NSAN as i32, 0, true; }
    if xp_param_name_is(name, "asan") {
        // parseASanPassOptions
        var ps = xp_params(name, "asan");
        var arg: i32 = 0;
        while ps.len > 0 {
            var k: i64 = 0;
            while k < ps.len && ps[k] != ';' { k++; }
            let pn = ps[0..k];
            if pn == "kernel" { arg |= 1; }
            else if pn == "use-after-scope" { arg |= 2; }
            else { fatal(str("opt: invalid AddressSanitizer pass parameter '", pn, "'")); }
            ps = if k < ps.len { ps[k + 1..] } else { ps[ps.len..] };
        }
        return XP_ASAN as i32, arg, true;
    }
    if xp_param_name_is(name, "hwasan") {
        // parseHWASanPassOptions
        var ps = xp_params(name, "hwasan");
        var arg: i32 = 0;
        while ps.len > 0 {
            var k: i64 = 0;
            while k < ps.len && ps[k] != ';' { k++; }
            let pn = ps[0..k];
            if pn == "kernel" { arg |= 1; }
            else if pn == "recover" { arg |= 2; }
            else { fatal(str("opt: invalid HWAddressSanitizer pass parameter '", pn, "'")); }
            ps = if k < ps.len { ps[k + 1..] } else { ps[ps.len..] };
        }
        return XP_HWASAN as i32, arg, true;
    }
    if xp_param_name_is(name, "msan") {
        // parseMSanPassOptions
        var ps = xp_params(name, "msan");
        var bits: i64 = 0;
        var to: i64 = 0;
        while ps.len > 0 {
            var k: i64 = 0;
            while k < ps.len && ps[k] != ';' { k++; }
            let pn = ps[0..k];
            if pn == "recover" { bits |= 1; }
            else if pn == "kernel" { bits |= 2; }
            else if pn == "eager-checks" { bits |= 4; }
            else if starts_with(pn, "track-origins=") {
                let v, ok = parse_int(pn[14..]);
                if !ok { fatal(str("opt: invalid argument to MemorySanitizer pass track-origins parameter: '", pn[14..], "'")); }
                to = v;
            }
            else { fatal(str("opt: invalid MemorySanitizer pass parameter '", pn, "'")); }
            ps = if k < ps.len { ps[k + 1..] } else { ps[ps.len..] };
        }
        return XP_MSAN as i32, (bits + to * 8) as i32, true;
    }
    if name == "sanmd-module" { return XP_SANMD as i32, 0, true; }
    if name == "insert-gcov-profiling" { gcv_check_options(); return XP_GCOV as i32, 0, false; }
    if name == "print<ir2vec-vocab>" { return XP_PRINT_IR2VEC_VOCAB as i32, 0, true; }
    if name == "print-stack-safety" { return XP_PRINT_STACK_SAFETY as i32, 0, true; }
    if xp_param_name_is(name, "print<structural-hash>") {
        // parseStructuralHashPrinterPassOptions
        let ps = xp_params(name, "print<structural-hash>");
        if ps.len == 0 { return XP_PRINT_STRUCTURAL_HASH as i32, 0, true; }
        if ps == "detailed" { return XP_PRINT_STRUCTURAL_HASH as i32, 1, true; }
        if ps == "call-target-ignored" { return XP_PRINT_STRUCTURAL_HASH as i32, 2, true; }
        fatal(str("opt: invalid structural hash printer parameter '", ps, "'"));
    }
    if name == "strip" { return XP_STRIP as i32, 0, false; }
    if name == "strip-nondebug" { return XP_STRIP_NONDEBUG as i32, 0, false; }
    if name == "strip-dead-cg-profile" { return XP_STRIP_DEAD_CG_PROFILE as i32, 0, false; }
    if name == "lower-global-dtors" { return XP_LOWER_GLOBAL_DTORS as i32, 0, false; }
    if name == "lower-ifunc" { return XP_LOWER_IFUNC as i32, 0, false; }
    if name == "fatlto-cleanup" { return XP_FATLTO_CLEANUP as i32, 0, true; }
    if name == "strip-dead-debug-info" { return XP_STRIP_DEAD_DEBUG_INFO as i32, 0, false; }
    if name == "hipstdpar-interpose-alloc" { return XP_HIPSTDPAR_INTERPOSE_ALLOC as i32, 0, true; }
    if name == "hipstdpar-math-fixup" { return XP_HIPSTDPAR_MATH_FIXUP as i32, 0, true; }
    if name == "print<module-debuginfo>" { return XP_PRINT_MODULE_DEBUGINFO as i32, 0, true; }
    if name == "lower-emutls" { return XP_LOWER_EMUTLS as i32, 0, true; }
    if name == "print<inline-advisor>" { return XP_PRINT_INLINE_ADVISOR as i32, 0, true; }
    if name == "print" { return XP_PRINT_MODULE as i32, 0, true; }
    if name == "shadow-stack-gc-lowering" { return XP_SHADOW_STACK_GC_LOWERING as i32, 0, true; }
    if name == "print-profile-summary" { return XP_PRINT_PROFILE_SUMMARY as i32, 0, true; }
    if name == "loop-extract" { return XP_LOOP_EXTRACT as i32, 0, false; }
    if name == "loop-extract<single>" { return XP_LOOP_EXTRACT as i32, 1, false; }
    if name == "hotcoldsplit" { return XP_HOT_COLD_SPLIT as i32, 0, false; }
    if name == "partial-inliner" { return XP_PARTIAL_INLINER as i32, 0, false; }
    if name == "extract-blocks" { return XP_BLOCK_EXTRACTOR as i32, 0, false; }
    if name == "rewrite-symbols" { return XP_REWRITE_SYMBOLS as i32, 0, false; }
    if name == "static-data-annotator" { return XP_STATIC_DATA_ANNOTATOR as i32, 0, false; }
    if name == "x86-winehstate" { return XP_X86_WINEHSTATE as i32, 0, false; }
    if name == "require<static-data-profile-info>" { return XP_REQUIRE_STATIC_DATA_PROFILE_INFO as i32, 0, true; }
    if name == "print-ir-similarity" { return XP_PRINT_IR_SIMILARITY as i32, 0, true; }
    if name == "iroutliner" { return XP_IR_OUTLINER as i32, 0, false; }
    if name == "rewrite-statepoints-for-gc" { return XP_RS4GC as i32, 0, false; }
    if xp_param_name_is(name, "global-merge") { return XP_GLOBAL_MERGE as i32, xp_global_merge_params(xp_params(name, "global-merge")), false; }
    if name == "require<collector-metadata>" { return XP_REQUIRE_COLLECTOR_METADATA as i32, 0, true; }
    if name == "invalidate<collector-metadata>" { return XP_REQUIRE_COLLECTOR_METADATA as i32, 1, true; }
    if name == "require<inline-advisor>" { return XP_REQUIRE_INLINE_ADVISOR as i32, 0, true; }
    return -1, 0, false;
}

fn xp_is_ours(p: i64) -> bool { p >= 1600 && p < 2000 }
// LOOPNEST_PASS entries (run on outermost loops only)
fn xp_is_nest_pass(p: i64) -> bool { p == XP_LOOP_FLATTEN || p == XP_LOOP_UNROLL_AND_JAM || p == XP_NOOP_LOOPNEST }

fn xp_class_name(p: i64) -> const u8[:] {
    return match p {
        XP_SCALARIZER => "ScalarizerPass",
        XP_SCALARIZE_MASKED => "ScalarizeMaskedMemIntrinPass",
        XP_LOWER_GUARD_INTRINSIC => "LowerGuardIntrinsicPass",
        XP_MAKE_GUARDS_EXPLICIT => "MakeGuardsExplicitPass",
        XP_LOWER_WIDENABLE_CONDITION => "LowerWidenableConditionPass",
        XP_GUARD_WIDENING => "GuardWideningPass",
        XP_IRCE => "IRCEPass",
        XP_LOWER_SWITCH => "LowerSwitchPass",
        XP_UNIFY_LOOP_EXITS => "UnifyLoopExitsPass",
        XP_FIX_IRREDUCIBLE => "FixIrreduciblePass",
        XP_PRINT_REGIONS => "RegionInfoPrinterPass",
        XP_STRUCTURIZE_CFG => "StructurizeCFGPass",
        XP_LOOP_FUSION => "LoopFusePass",
        XP_NARY_REASSOCIATE => "NaryReassociatePass",
        XP_SEPARATE_CONST_OFFSET_FROM_GEP => "SeparateConstOffsetFromGEPPass",
        XP_SLSR => "StraightLineStrengthReducePass",
        XP_LOAD_STORE_VECTORIZER => "LoadStoreVectorizerPass",
        XP_SANDBOX_VECTORIZER => "SandboxVectorizerPass",
        XP_HARDWARE_LOOPS => "HardwareLoopsPass",
        XP_INVALIDATE_ALL => "InvalidateAllAnalysesPass",
        XP_LOWER_MATRIX => "LowerMatrixIntrinsicsPass",
        XP_INSTNAMER => "InstructionNamerPass",
        XP_METARENAMER => "MetaRenamerPass",
        XP_STRIP => "StripSymbolsPass",
        XP_STRIP_NONDEBUG => "StripNonDebugSymbolsPass",
        XP_STRIP_DEAD_CG_PROFILE => "StripDeadCGProfilePass",
        XP_LOWER_GLOBAL_DTORS => "LowerGlobalDtorsPass",
        XP_LOWER_IFUNC => "LowerIFuncPass",
        XP_FATLTO_CLEANUP => "FatLtoCleanup",
        XP_STRIP_DEAD_DEBUG_INFO => "StripDeadDebugInfoPass",
        XP_HIPSTDPAR_INTERPOSE_ALLOC => "HipStdParAllocationInterpositionPass",
        XP_HIPSTDPAR_MATH_FIXUP => "HipStdParMathFixupPass",
        XP_PRINT_MODULE_DEBUGINFO => "ModuleDebugInfoPrinterPass",
        XP_LOWER_EMUTLS => "LowerEmuTLSPass",
        XP_PRINT_INLINE_ADVISOR => "InlineAdvisorAnalysisPrinterPass",
        XP_REQUIRE_INLINE_ADVISOR => "RequireAnalysisPass",
        XP_STRIP_CONVERGENCE => "StripConvergenceIntrinsicsPass",
        XP_REG2MEM => "RegToMemPass",
        XP_NORMALIZE => "IRNormalizerPass",
        XP_PRINT_CFG_SCCS => "CFGSCCPrinterPass",
        XP_STRIP_GC_RELOCATES => "StripGCRelocates",
        XP_CFGUARD => "CFGuardPass",
        XP_LOOP_DATA_PREFETCH => "LoopDataPrefetchPass",
        XP_PRINT_PREDICATE_INFO => "PredicateInfoPrinterPass",
        XP_NEWGVN => "NewGVNPass",
        XP_OBJC_ARC => "ObjCARCOptPass",
        XP_PA_EVAL => "PAEvalPass",
        XP_PLACE_SAFEPOINTS => "PlaceSafepointsPass",
        XP_VERIFY_SAFEPOINT_IR => "SafepointIRVerifierPass",
        XP_DECLARE_TO_ASSIGN => "AssignmentTrackingPass",
        XP_ADD_DISCRIMINATORS => "AddDiscriminatorsPass",
        XP_STATS_NOOP_FN => "InstCountPass",
        XP_PRINT_FUNC_PROPERTIES => "FunctionPropertiesPrinterPass",
        XP_KCFI => "KCFIPass",
        XP_TSAN => "ThreadSanitizerPass",
        XP_MEMPROF => "MemProfilerPass",
        XP_MEMPROF_MODULE => "ModuleMemProfilerPass",
        XP_MEMPROF_CCD => "MemProfContextDisambiguation",
        XP_MEMPROF_USE => "MemProfUsePass",
        XP_TSAN_MODULE => "ModuleThreadSanitizerPass",
        XP_RTSAN => "RealtimeSanitizerPass",
        XP_TYSAN => "TypeSanitizerPass",
        XP_NSAN => "NumericalStabilitySanitizerPass",
        XP_ASAN => "AddressSanitizerPass",
        XP_MSAN => "MemorySanitizerPass",
        XP_LOWER_ALLOW_CHECK => "LowerAllowCheckPass",
        XP_BOUNDS_CHECKING => "BoundsCheckingPass",
        XP_INFER_ADDRESS_SPACES => "InferAddressSpacesPass",
        XP_EXTRA_VECTOR_PASSES => "ExtraFunctionPassManager<llvm::ShouldRunExtraVectorPasses>",
        XP_REQUIRE_NOOP_LOOP => "RequireAnalysisPass",
        XP_NOOP_LOOPNEST => "NoOpLoopNestPass",
        XP_REQUIRE_NOOP_MODULE => "RequireAnalysisPass",
        XP_INVALIDATE_ALL_MODULE => "InvalidateAllAnalysesPass",
        XP_PRINT_IR2VEC => "IR2VecPrinterPass",
        XP_PRINT_STACK_SAFETY => "StackSafetyGlobalPrinterPass",
        XP_PRINT_STACK_SAFETY_LOCAL => "StackSafetyPrinterPass",
        XP_PRINT_STACK_LIFETIME => "StackLifetimePrinterPass",
        XP_PRINT_HASH_RECOGNIZE => "HashRecognizePrinterPass",
        XP_PRINT_IR2VEC_VOCAB => "IR2VecVocabPrinterPass",
        XP_PRINT_STRUCTURAL_HASH => "StructuralHashPrinterPass",
        XP_CTX_PROF_FLATTEN => "PGOCtxProfFlatteningPass",
        XP_JMC => "JMCInstrumenterPass",
        XP_INSTRPROF => "InstrProfilingLoweringPass",
        XP_PGO_INSTR_GEN => "PGOInstrumentationGen",
        XP_PGO_MEMOP_OPT => "PGOMemOPSizeOpt",
        XP_PROF_INJECT => "ProfileInjectorPass",
        XP_PROF_VERIFY => "ProfileVerifierPass",
        XP_PGO_FORCE_FUNCTION_ATTRS => "PGOForceFunctionAttrsPass",
        XP_PGO_INSTR_USE => "PGOInstrumentationUse",
        XP_SAMPLE_PROFILE => "SampleProfileLoaderPass",
        XP_PSEUDO_PROBE => "SampleProfileProbePass",
        XP_PSEUDO_PROBE_UPDATE => "PseudoProbeUpdatePass",
        XP_DFSAN => "DataFlowSanitizerPass",
        XP_HWASAN => "HWAddressSanitizerPass",
        XP_INSTRUMENTOR => "InstrumentorPass",
        XP_SANCOV => "SanitizerCoveragePass",
        XP_SANMD => "SanitizerBinaryMetadataPass",
        XP_GCOV => "GCOVProfilerPass",
        XP_COMPLEX_DEINTERLEAVING => "ComplexDeinterleavingPass",
        XP_X86_LOWER_AMX_INTRINSICS => "X86LowerAMXIntrinsicsPass",
        XP_LOOP_IDIOM_VECTORIZE => "LoopIdiomVectorizePass",
        XP_FLATTEN_CFG => "FlattenCFGPass",
        XP_ASSUME_BUILDER => "AssumeBuilderPass",
        XP_ASSUME_SIMPLIFY => "AssumeSimplifyPass",
        XP_REQUIRE_ASSUMPTIONS => "RequireAnalysisPass<llvm::AssumptionAnalysis, llvm::Function, llvm::AnalysisManager<Function>>",
        XP_INVALIDATE_ASSUMPTIONS => "InvalidateAnalysisPass<llvm::AssumptionAnalysis>",
        XP_PRINT_UNIFORMITY => "UniformityInfoPrinterPass",
        XP_PRINT_INLINE_COST => "InlineCostAnnotationPrinterPass",
        XP_GVN_HOIST => "GVNHoistPass",
        XP_GVN_SINK => "GVNSinkPass",
        XP_PRINT_ASSUMPTIONS => "AssumptionPrinterPass",
        XP_PRINT_FUNCTION => "PrintFunctionPass",
        XP_HELLOWORLD => "HelloWorldPass",
        XP_INLINE_ASM_PREPARE => "InlineAsmPreparePass",
        XP_SJLJ_EH_PREPARE => "SjLjEHPreparePass",
        XP_GC_LOWERING => "GCLoweringPass",
        XP_LOWER_INVOKE => "LowerInvokePass",
        XP_LOWER_ATOMIC => "LowerAtomicPass",
        XP_INDIRECTBR_EXPAND => "IndirectBrExpandPass",
        XP_LINT => "LintPass",
        XP_EXPAND_IR_INSTS => "ExpandIRInstsPass",
        XP_SHADOW_STACK_GC_LOWERING => "ShadowStackGCLoweringPass",
        XP_GLOBAL_MERGE => "GlobalMergePass",
        XP_PRINT_PROFILE_SUMMARY => "ProfileSummaryPrinterPass",
        XP_LOOP_EXTRACT => "LoopExtractorPass",
        XP_HOT_COLD_SPLIT => "HotColdSplittingPass",
        XP_PARTIAL_INLINER => "PartialInlinerPass",
        XP_BLOCK_EXTRACTOR => "BlockExtractorPass",
        XP_REWRITE_SYMBOLS => "RewriteSymbolPass",
        XP_STATIC_DATA_ANNOTATOR => "StaticDataAnnoatorPass",
        XP_X86_WINEHSTATE => "X86WinEHStatePass",
        XP_REQUIRE_STATIC_DATA_PROFILE_INFO => "RequireAnalysisPass<llvm::StaticDataProfileInfoAnalysis, llvm::Module>",
        XP_PRINT_IR_SIMILARITY => "IRSimilarityAnalysisPrinterPass",
        XP_IR_OUTLINER => "IROutlinerPass",
        XP_RS4GC => "RewriteStatepointsForGC",
        XP_REQUIRE_DDG => "RequireAnalysisPass<llvm::DDGAnalysis, llvm::Loop>",
        XP_REQUIRE_COLLECTOR_METADATA => "RequireAnalysisPass",
        XP_PRINT_LOOP => "PrintLoopPass",
        XP_PRINT_MODULE => "PrintModulePass",
        XP_REQUIRE_NOOP_FN => "RequireAnalysisPass",
        XP_INVALIDATE_ALL_LOOP => "InvalidateAllAnalysesPass",
        XP_GUARD_WIDENING_LOOP => "GuardWideningPass",
        XP_LOOP_PREDICATION => "LoopPredicationPass",
        XP_LOOP_FLATTEN => "LoopFlattenPass",
        XP_LOOP_BOUND_SPLIT => "LoopBoundSplitPass",
        XP_LOOP_VERSIONING_LICM => "LoopVersioningLICMPass",
        XP_LOOP_UNROLL_AND_JAM => "LoopUnrollAndJamPass",
        _ => "Pass",
    };
}

fn xp_run_function(p: i64, arg: i32, fv: i32) -> u32 {
    match p {
        XP_SCALARIZER => { return scalarizer_run(fv, (arg & 1) != 0, (arg & 2) != 0, (arg >> 8) as i64); },
        XP_SCALARIZE_MASKED => { return scalarize_masked_run(fv); },
        XP_PGO_MEMOP_OPT => { return pgo_memop_opt_run(fv); },
        XP_PROF_INJECT => { return prof_inject_run(fv); },
        XP_LOWER_GUARD_INTRINSIC => { return lower_guard_intrinsic_run(fv); },
        XP_MAKE_GUARDS_EXPLICIT => { return make_guards_explicit_run(fv); },
        XP_LOWER_WIDENABLE_CONDITION => { return lower_widenable_condition_run(fv); },
        XP_GUARD_WIDENING => { return guard_widening_run(fv); },
        XP_IRCE => { return irce_run(fv); },
        XP_LOWER_SWITCH => { return lower_switch_run(fv); },
        XP_UNIFY_LOOP_EXITS => { return unify_loop_exits_run(fv); },
        XP_FIX_IRREDUCIBLE => { return fix_irreducible_run(fv); },
        XP_PRINT_REGIONS => { print_regions(fv); return PA_ALL; },
        XP_STRUCTURIZE_CFG => { return structurize_cfg_run(fv, arg == 1); },
        XP_LOOP_FUSION => { return loop_fusion_run(fv); },
        XP_NARY_REASSOCIATE => { return nary_reassociate_run(fv); },
        XP_SEPARATE_CONST_OFFSET_FROM_GEP => { return separate_const_offset_from_gep_run(fv, arg == 1); },
        XP_SLSR => { return slsr_run(fv); },
        XP_LOAD_STORE_VECTORIZER => { return if lsv_run(fv) { PA_CFG } else { PA_ALL }; },
        XP_SANDBOX_VECTORIZER => { return if sbv_run(fv) { PA_CFG } else { PA_ALL }; },
        XP_HARDWARE_LOOPS => { return hardware_loops_run(fv, arg); },
        XP_INVALIDATE_ALL => { return PA_NONE; },
        XP_LOWER_MATRIX => { return lower_matrix_intrinsics_run(fv, arg == 1); },
        XP_INSTNAMER => { return instnamer_run(fv); },
        XP_STRIP_CONVERGENCE => { return strip_convergence_intrinsics_run(fv); },
        XP_REG2MEM => { return reg2mem_run(fv); },
        XP_NORMALIZE => { return ir_normalizer_run(fv, arg); },
        XP_PRINT_CFG_SCCS => { cfg_sccs_print(fv); return PA_ALL; },
        XP_STRIP_GC_RELOCATES => { return strip_gc_relocates_run(fv); },
        XP_CFGUARD => { return cfguard_run(fv); },
        // LoopDataPrefetch::run: nothing without a prefetch distance and a cache line size (X86's subtarget has
        // neither; only -prefetch-distance with -cache-line-size give them)
        XP_LOOP_DATA_PREFETCH => {
            if flag_int("prefetch-distance", 0) != 0 && flag_int("cache-line-size", 0) != 0 { xp_not_ported("loop-data-prefetch with -prefetch-distance and -cache-line-size"); }
            return PA_ALL;
        },
        // ComplexDeinterleaving::runOnFunction: X86TargetLowering::isComplexDeinterleavingSupported is false
        XP_COMPLEX_DEINTERLEAVING => { return PA_ALL; },
        XP_PRINT_PREDICATE_INFO => { predicate_info_print(fv); return PA_ALL; },
        XP_NEWGVN => { return newgvn_run(fv); },
        XP_OBJC_ARC => { return objcarc_opts_run(fv); },
        XP_PA_EVAL => { pa_eval_run(fv); return PA_ALL; },
        XP_PLACE_SAFEPOINTS => { return place_safepoints_run(fv); },
        XP_VERIFY_SAFEPOINT_IR => { safepoint_verifier_run(fv); return PA_ALL; },
        XP_DECLARE_TO_ASSIGN => { return declare_to_assign_run(fv); },
        XP_ADD_DISCRIMINATORS => { return add_discriminators_run(fv); },
        XP_STATS_NOOP_FN => { return PA_ALL; },
        XP_EXTRA_VECTOR_PASSES => { return PA_ALL; },
        XP_PRINT_FUNC_PROPERTIES => { func_properties_print(fv); return PA_ALL; },
        XP_KCFI => { return kcfi_run(fv); },
        XP_TSAN => { return tsan_run(fv); },
        XP_MEMPROF => { return memprof_run(fv); },
        XP_LOWER_ALLOW_CHECK => { return lower_allow_check_run(fv, arg); },
        XP_BOUNDS_CHECKING => { return bounds_checking_run(fv, arg); },
        XP_INFER_ADDRESS_SPACES => { return infer_address_spaces_run(fv); },
        // shouldRunLowerAMXIntrinsics: only with -enable-x86-scalar-amx
        XP_X86_LOWER_AMX_INTRINSICS => {
            if flag_bool("enable-x86-scalar-amx", false) { xp_not_ported("x86-lower-amx-intrinsics with -enable-x86-scalar-amx"); }
            return PA_ALL;
        },
        XP_FLATTEN_CFG => { return flatten_cfg_run(fv); },
        XP_ASSUME_BUILDER => { return assume_builder_run(fv); },
        XP_ASSUME_SIMPLIFY => { return assume_simplify_run(fv); },
        XP_REQUIRE_ASSUMPTIONS => { ac_build(fv); return PA_ALL; },
        XP_INVALIDATE_ASSUMPTIONS => { ac_clear(fv); return PA_ALL; },
        XP_PRINT_UNIFORMITY => { uniformity_print(fv); return PA_ALL; },
        XP_PRINT_INLINE_COST => { inline_cost_print(fv); return PA_ALL; },
        XP_GVN_HOIST => { return gvn_hoist_run(fv); },
        XP_GVN_SINK => { return gvn_sink_run(fv); },
        XP_PRINT_ASSUMPTIONS => { assumptions_print(fv); return PA_ALL; },
        XP_PRINT_STACK_SAFETY_LOCAL => { stk_print_local(fv); return PA_ALL; },
        XP_PRINT_STACK_LIFETIME => { stk_print_lifetime(fv, arg == 1); return PA_ALL; },
        XP_PRINT_FUNCTION => { print_function_pass(fv); return PA_ALL; },
        XP_HELLOWORLD => { return helloworld_run(fv); },
        XP_INLINE_ASM_PREPARE => { return inline_asm_prepare_run(fv); },
        XP_SJLJ_EH_PREPARE => { return sjlj_eh_prepare_run(fv); },
        XP_GC_LOWERING => { return gc_lowering_opt_run(fv); },
        XP_LOWER_INVOKE => { return lower_invoke_run(fv); },
        XP_LOWER_ATOMIC => { return lower_atomic_run(fv); },
        XP_INDIRECTBR_EXPAND => { return indirectbr_expand_run(fv); },
        XP_LINT => { return lint_run(fv, arg != 0); },
        XP_EXPAND_IR_INSTS => { return expand_ir_insts_run(fv); },
        XP_REQUIRE_NOOP_FN => { if arg == 0 { uniformity_check_target(fv); } return PA_ALL; },
        _ => { fatal("internal: unknown extra function pass id"); return PA_ALL; },
    }
}

fn xp_run_loop(p: i64, arg: i32, l: i32, use_mssa: bool) -> u32 {
    match p {
        XP_GUARD_WIDENING_LOOP => { return guard_widening_loop_run(l, use_mssa); },
        XP_LOOP_PREDICATION => { return loop_predication_run(l, use_mssa); },
        XP_LOOP_FLATTEN => { return loop_flatten_run(l, use_mssa); },
        XP_LOOP_BOUND_SPLIT => { return loop_bound_split_run(l, use_mssa); },
        XP_LOOP_VERSIONING_LICM => { return loop_versioning_licm_run(l, use_mssa); },
        XP_LOOP_UNROLL_AND_JAM => { return loop_unroll_and_jam_run(l, use_mssa); },
        XP_INVALIDATE_ALL_LOOP => { return PA_NONE; },
        XP_PRINT_LOOP => { print_loop_pass(l); return PA_ALL; },
        // LoopIdiomVectorize::run: both idioms need TTI.supportsScalableVectors(), false on X86
        XP_LOOP_IDIOM_VECTORIZE => { return PA_ALL; },
        // the DataDependenceGraph is not printed by anything here
        XP_REQUIRE_DDG => { return PA_ALL; },
        XP_REQUIRE_NOOP_LOOP => { return PA_ALL; },
        XP_NOOP_LOOPNEST => { return PA_ALL; },
        XP_PRINT_HASH_RECOGNIZE => { hr_print(l); return PA_ALL; },
        _ => { fatal("internal: unknown extra loop pass id"); return PA_ALL; },
    }
}

// Returns the module pass's preserved set (PA_ALL = no change).
fn xp_run_module(p: i64, arg: i32, m: i32) -> u32 {
    match p {
        XP_METARENAMER => { return metarenamer_run(m); },
        XP_STRIP => { return strip_symbols_run(m); },
        XP_STRIP_NONDEBUG => { return strip_nondebug_run(m); },
        XP_STRIP_DEAD_CG_PROFILE => { return strip_dead_cg_profile_run(m); },
        XP_LOWER_GLOBAL_DTORS => { return lower_global_dtors_run(m); },
        XP_LOWER_IFUNC => { return lower_ifunc_run(m); },
        XP_FATLTO_CLEANUP => { return fatlto_cleanup_run(m); },
        XP_STRIP_DEAD_DEBUG_INFO => { return strip_dead_debug_info_run(m); },
        XP_HIPSTDPAR_INTERPOSE_ALLOC => { return hipstdpar_interpose_alloc_run(m); },
        XP_HIPSTDPAR_MATH_FIXUP => { return hipstdpar_math_fixup_run(m); },
        XP_PRINT_MODULE_DEBUGINFO => { module_debuginfo_print(m); return PA_ALL; },
        XP_LOWER_EMUTLS => { return lower_emutls_run(m); },
        XP_PRINT_INLINE_ADVISOR => { inline_advisor_print(); return PA_ALL; },
        XP_PRINT_MODULE => { print_module_pass(m); return PA_ALL; },
        XP_SHADOW_STACK_GC_LOWERING => { return shadow_stack_gc_lowering_run(m); },
        XP_GLOBAL_MERGE => { return global_merge_run(m, arg); },
        XP_PRINT_PROFILE_SUMMARY => { profile_summary_print(m); return PA_ALL; },
        XP_LOOP_EXTRACT => { return loop_extractor_run(m, arg as i64); },
        XP_HOT_COLD_SPLIT => { return hot_cold_split_run(m); },
        XP_PARTIAL_INLINER => { return partial_inliner_run(m); },
        XP_BLOCK_EXTRACTOR => { return block_extractor_run(m); },
        // RewriteSymbolPass(): the descriptors come from -rewrite-map-file only
        XP_REWRITE_SYMBOLS => {
            if flag_given("rewrite-map-file") { xp_not_ported("rewrite-symbols with -rewrite-map-file"); }
            return PA_ALL;
        },
        // annotateModule: nothing without a profile summary
        XP_STATIC_DATA_ANNOTATOR => {
            psi_get(m);
            if psi_has_summary { xp_not_ported("static-data-annotator with a profile summary"); }
            return PA_ALL;
        },
        XP_X86_WINEHSTATE => { xp_x86_winehstate_check(m); return PA_ALL; },
        XP_REQUIRE_STATIC_DATA_PROFILE_INFO => { return PA_ALL; },
        XP_PRINT_IR_SIMILARITY => { ir_similarity_print(m); return PA_ALL; },
        XP_IR_OUTLINER => { return ir_outliner_run(m); },
        XP_RS4GC => { return rewrite_statepoints_run(m); },
        XP_REQUIRE_NOOP_MODULE => { return PA_ALL; },
        XP_INVALIDATE_ALL_MODULE => { return PA_NONE; },
        XP_PRINT_IR2VEC => { ir2vec_print(m); return PA_ALL; },
        XP_PRINT_STACK_SAFETY => { stk_print_global(m); return PA_ALL; },
        XP_PRINT_IR2VEC_VOCAB => { ir2vec_vocab_print(m); return PA_ALL; },
        XP_PRINT_STRUCTURAL_HASH => { structural_hash_print(m, arg); return PA_ALL; },
        XP_CTX_PROF_FLATTEN => { return ctx_prof_flatten_run(m); },
        XP_JMC => { return jmc_run(m); },
        XP_INSTRPROF => { return instrprof_run_opts(m, arg); },
        XP_PGO_INSTR_GEN => { return if arg == 2 { pgo_instr_gen_create_var(m) } else { pgo_instr_gen_run(m, arg != 0) }; },
        XP_PGO_INSTR_USE => { return pgo_instr_use_run(m, if (arg & 2) != 0 { flag_str("profile-file") } else { "" }, "", (arg & 1) != 0); },
        XP_PROF_VERIFY => { return prof_verify_run(m); },
        // PGOForceFunctionAttrsPass(ColdType = -pgo-cold-func-opt): nothing for ColdFuncOpt::Default
        XP_PGO_FORCE_FUNCTION_ATTRS => {
            if flag_given("pgo-cold-func-opt") && flag_str("pgo-cold-func-opt") != "default" { xp_not_ported("pgo-force-function-attrs with -pgo-cold-func-opt"); }
            return PA_ALL;
        },
        XP_INSTRUMENTOR => { return instrumentor_run(m); },
        XP_SANCOV => { return sancov_run(m); },
        XP_TSAN_MODULE => { return tsan_module_run(m); },
        XP_MEMPROF_MODULE => { return memprof_module_run(m); },
        XP_MEMPROF_CCD => { return memprof_context_disambiguation_run(m); },
        XP_MEMPROF_USE => { return memprof_use_run(m, sbytes(arg)); },
        // arg: the LTO phase (bits 0..3); bit 4: PGOOptions::ProfileFile (-profile-file)
        XP_SAMPLE_PROFILE => { return sample_profile_run(m, if (arg & 0x10) != 0 { flag_str("profile-file") } else { "" }, (arg & 0xF) as i64); },
        XP_PSEUDO_PROBE => { return pseudo_probe_run(m); },
        XP_PSEUDO_PROBE_UPDATE => { return pseudo_probe_update_run(m); },
        XP_DFSAN => { return dfsan_run(m); },
        XP_HWASAN => { return hwasan_run(m, arg); },
        XP_RTSAN => { return rtsan_run(m); },
        XP_TYSAN => { return tysan_run(m); },
        XP_NSAN => { return nsan_run(m); },
        XP_ASAN => { return asan_run(m, arg); },
        XP_MSAN => { return msan_run(m, arg); },
        XP_SANMD => { return sanmd_run(m); },
        XP_GCOV => { return gcov_run(m); },
        XP_REQUIRE_COLLECTOR_METADATA => {
            if arg == 0 { collector_metadata_run(m); xp_collector_metadata_cached = true; } else { xp_collector_metadata_cached = false; }
            return PA_ALL;
        },
        XP_REQUIRE_INLINE_ADVISOR => { xp_inline_advisor_cached = true; return PA_ALL; },
        _ => { fatal("internal: unknown extra module pass id"); return PA_ALL; },
    }
}
