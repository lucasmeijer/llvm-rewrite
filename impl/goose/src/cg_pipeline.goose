// llc's IR pipeline up to instruction selection: port of the IR half of llvm/lib/CodeGen/TargetPassConfig.cpp
// (addISelPasses -> addIRPasses, addCodeGenPrepare, addPassesToHandleExceptions, addISelPrepare) with
// llvm/lib/Target/X86/X86TargetMachine.cpp (X86PassConfig::addIRPasses / addISelPrepare), and
// codegen::setFunctionAttributes (llvm/lib/CodeGen/CommandFlags.cpp) as llc.cpp calls it.
//
// The legacy pass manager runs consecutive function passes as one FPPassManager: every pass on the first function,
// then every pass on the second, ... The module pass PreISelIntrinsicLowering splits the function pass runs.
// Passes not ported yet fail loudly as soon as they would look at IR they could change (cg_np).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import analyses;
import passmgr;
import loopinfo;
import loopsimplify_pass;
import gen_iids;
import intrinsics;
import gen_attrs;
import tti;
import tti_x86;
import gen_x86target;
import triple;
import cg_preisel;
import cg_simple;
import consthoist;
import pilc;
import cg_atomic;
import stack_protector;
import safe_stack;
import expand_ir_insts;
import replace_with_veclib;
import dwarf_eh_prepare;
import utility_passes;
import gen_triple;
import o2_small;
import lsr_impl;
import x86_partial_reduction;
import interleaved_access;
import scalarize_masked;
import expand_reductions;
import cgp;
import cgp_tl;

// TargetMachine::getOptLevel(): llc's -O level (CodeGenOptLevel: 0 None, 1 Less, 2 Default, 3 Aggressive)
var cg_opt_level: i64 = 2;
// TargetMachine::useEmulatedTLS()
var cg_emutls = false;

let CG_OBJC_ARC_CONTRACT = 0;
let CG_PRE_ISEL = 1;   // module pass
let CG_EXPAND_IR_INSTS = 2;
let CG_ATOMIC_EXPAND = 3;
let CG_X86_LOWER_AMX_INTRINSICS = 4;
let CG_X86_LOWER_AMX_TYPE = 5;
let CG_LOOP_SIMPLIFY = 6;
let CG_LSR = 7;   // LPPassManager { canon-freeze, iv-users, loop-reduce }
let CG_GC_LOWERING = 8;
let CG_SHADOW_STACK_GC = 9;
let CG_UNREACHABLE_BLOCK_ELIM = 10;
let CG_CONSTANT_HOISTING = 11;
let CG_REPLACE_WITH_VECLIB = 12;
let CG_PARTIALLY_INLINE_LIBCALLS = 13;
let CG_POST_INLINE_EE = 14;
let CG_SCALARIZE_MASKED = 15;
let CG_EXPAND_REDUCTIONS = 16;
let CG_INTERLEAVED_ACCESS = 17;
let CG_X86_PARTIAL_REDUCTION = 18;
let CG_INDIRECTBR_EXPAND = 19;
let CG_CODEGENPREPARE = 20;
let CG_DWARF_EH_PREPARE = 21;
let CG_INLINE_ASM_PREPARE = 22;
let CG_SAFE_STACK = 23;
let CG_STACK_PROTECTOR = 24;
let CG_LOWER_EMU_TLS = 25;   // module pass
let CG_SJLJ_EH_PREPARE = 26;

// The legacy pass names (-stop-after / -stop-before), indexed by CG_* id
let CG_PASS_NAMES: const u8[:][] = [
    "objc-arc-contract", "pre-isel-intrinsic-lowering", "expand-ir-insts", "atomic-expand",
    "x86-lower-amx-intrinsics", "x86-lower-amx-type", "loop-simplify", "loop-reduce", "gc-lowering",
    "shadow-stack-gc-lowering", "unreachableblockelim", "consthoist", "replace-with-veclib",
    "partially-inline-libcalls", "post-inline-ee-instrument", "scalarize-masked-mem-intrin", "expand-reductions",
    "interleaved-access", "x86-partial-reduction", "indirectbr-expand", "codegenprepare", "dwarf-eh-prepare",
    "inline-asm-prepare", "safe-stack", "stack-protector", "lower-emutls", "sjlj-eh-prepare",
];
// -stop-after=<pass> / -stop-before=<pass> of an IR pass: the pipeline is cut there (-1 = run everything)
var cg_stop_at: i64 = -1;
// -start-after=<pass> / -start-before=<pass>: the passes before it are skipped (same encoding)
var cg_start_at: i64 = -1;
// The LPPassManager { canon-freeze, iv-users, loop-reduce } under -start-before / -stop-before=loop-reduce:
// canon-freeze is its own addPass (it runs when stopping before LSR, not when starting at it); LoopSimplify and
// IVUsers are LSR's required passes, scheduled by the legacy pass manager whatever the start point.
// 0: all of it, 1: canon-freeze only, 2: no canon-freeze.
var cg_lsr_mode: i64 = 0;

fn cg_set_start(name: const u8[:], after: bool) -> bool {
    for k in CG_PASS_NAMES.len {
        if CG_PASS_NAMES[k] == name { cg_start_at = if after { (k as i64) * 2 + 1 } else { (k as i64) * 2 }; return true; }
    }
    return false;
}

fn cg_set_stop(name: const u8[:], after: bool) -> bool {
    for k in CG_PASS_NAMES.len {
        if CG_PASS_NAMES[k] == name { cg_stop_at = if after { (k as i64) * 2 + 1 } else { (k as i64) * 2 }; return true; }
    }
    return false;
}

// cl::opts of TargetPassConfig and the codegen IR passes that llc accepts
let CG_KNOWN_FLAGS: const u8[:][] = [
    "disable-lsr", "disable-cgp", "disable-constant-hoisting", "disable-partial-libcall-inlining",
    "disable-expand-reductions", "disable-replace-with-vec-lib", "lower-interleaved-accesses",
    "debug-only",                                        // -debug-only=loop-reduce: LSR traces (release LLVM rejects it)
    "lsr-complexity-limit", "enable-lsr-phielim", "lsr-filter-same-scaled-reg", "lsr-exp-narrow", "lsr-insns-cost",
    "lsr-setupcost-depth-limit", "disable-cgp-branch-opts", "disable-complex-addr-modes", "cgp-verify-bfi-updates",
    "cgp-icmp-eq2icmp-st", "cgp-optimize-phi-types", "cgp-type-promotion-merge", "disable-cgp-delete-phis",
    "disable-cgp-ext-ld-promotion", "disable-preheader-prot", "enable-andcmp-sinking", "cgp-freq-ratio-to-skip-merge",
    "cgp-max-address-users-to-scan", "cgpp-huge-func", "profile-guided-section-prefix", "profile-unknown-in-special-section",
    "disable-cgp-select2branch", "addr-sink-using-gep", "addr-sink-new-phis", "addr-sink-new-select", "force-split-store",
    "expandvp-override-evl-transform", "expandvp-override-mask-transform", "consthoist-gep", "consthoist-with-block-frequency",
    "fast-isel", "enable-selectiondag-sp", "disable-check-noreturn-call", "relocation-model",
    "goose-scev-trace",                                  // development: SCEV value-map trace (scev.goose)
    "frame-pointer", "disable-tail-calls", "stackrealign", "tailcallopt", "global-isel", "code-model", "emulated-tls", "large-data-threshold",
    "safe-stack-coloring", "safe-stack-layout", "safestack-use-pointer-address", "vector-library",
    // backend-only options: nothing before instruction selection reads them
    "disable-peephole", "show-mc-encoding", "fast-isel-abort", "function-sections", "data-sections",
    "no-integrated-as", "stack-symbol-ordering", "stats", "asm-verbose", "x86-asm-syntax", "pre-RA-sched",
    "enable-misched", "misched", "regalloc", "join-liveintervals", "post-RA-scheduler", "enable-machine-outliner",
    "unique-section-names", "emit-call-site-info", "debugger-tune", "align-loops", "x86-use-vzeroupper",
    "x86-cmov-converter", "split-machine-functions", "basic-block-sections", "enable-ipra",
    "global-isel-abort", "basic-block-address-map", "unique-basic-block-section-names", "info-output-file", "dwarf64",
    "trap-unreachable", "fixup-byte-word-insts", "enable-legalize-types-checking", "enable-shrink-wrap",
    "mul-constant-optimization", "machine-combiner-verify-pattern-order", "no-x86-call-frame-opt", "enable-tail-merge",
    "x86-use-fsrm-for-memcpy", "x86-speculative-load-hardening",
    // only asserts on the DomTreeUpdater simplifyCFG gets (DwarfEHPrepare already passes one)
    "simplifycfg-require-and-preserve-domtree",
    "large-eh-encoding", "restrict-statepoint-remat", "max-registers-for-gc-values", "use-registers-for-deopt-values",
    "fixup-allow-gcptr-in-csr", "debug-entry-values", "exception-model", "jump-is-expensive", "print-after", "print-before", "debug-pass",
    "optimize-regalloc", "enable-fs-discriminator", "pgo-analysis-map", "binutils-version", "enable-implicit-null-checks",
    "x86-early-ifcvt", "use-ctors", "early-live-intervals", "x86-relax-relocations", "swift-async-fp", "no-stack-coloring",
    "machine-combiner-inc-threshold", "jump-table-density", "experimental-debug-variable-locations", "dwarf-version",
    "disable-block-placement", "x86-use-base-pointer", "x86-seses-enable-without-lvi-cfi",
];

// the known options that are not cl::opt<bool> (cl::ValueRequired): "-name value" is "-name=value"
let CG_VALUE_FLAGS: const u8[:][] = [
    "vector-library", "exception-model", "code-model", "relocation-model", "frame-pointer", "large-data-threshold", "x86-asm-syntax", "regalloc", "misched",
    "pre-RA-sched", "debugger-tune", "align-loops", "basic-block-sections", "info-output-file", "fast-isel-abort",
    "global-isel-abort", "debug-only", "lsr-complexity-limit", "lsr-setupcost-depth-limit", "cgp-freq-ratio-to-skip-merge",
    "cgp-max-address-users-to-scan", "expandvp-override-evl-transform", "expandvp-override-mask-transform",
];
// TargetMachine::useEmulatedTLS(): -emulated-tls if given, else Triple::hasDefaultEmulatedTLS (CommandFlags.cpp)
fn cg_use_emulated_tls(m: i32) -> bool {
    if flag_given("emulated-tls") { return flag_bool("emulated-tls", true); }
    let t = triple_parse(if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" });
    return (tt_is_android(t) && tt_android_version_lt(t, 29)) || t.os == TOS_OpenBSD || tt_is_windows_cygwin(t) ||
        t.env == TENV_OpenHOS || t.os == TOS_LiteOS;
}

fn cg_flag_takes_value(name: const u8[:]) -> bool {
    for k in CG_VALUE_FLAGS { if k == name { return true; } }
    return false;
}

fn cg_flag_known(name: const u8[:]) -> bool {
    for k in CG_KNOWN_FLAGS { if k == name { return true; } }
    return false;
}

fn cg_is_x86_64_elf(t: const u8[:]) -> bool {
    let tr = triple_parse(t);
    return tr.arch == TA_x86_64 && tt_is_elf(tr) && tr.env != TENV_GNUX32;
}

// TargetPassConfig::addISelPasses for X86 up to (not including) x86-isel. SelectOptimize is off
// (-disable-select-optimize defaults to true), LoopTermFold too (-enable-loop-term-fold=false).
fn cg_build_pipeline(out: i32[>..<]&) {
    let o = cg_opt_level;
    if cg_emutls { out.push(CG_LOWER_EMU_TLS); }
    if o > 0 { out.push(CG_OBJC_ARC_CONTRACT); }
    out.push(CG_PRE_ISEL);
    out.push(CG_EXPAND_IR_INSTS);
    out.push(CG_ATOMIC_EXPAND);
    out.push(CG_X86_LOWER_AMX_INTRINSICS);
    out.push(CG_X86_LOWER_AMX_TYPE);
    if o > 0 && !flag_bool("disable-lsr", false) { out.push(CG_LOOP_SIMPLIFY); out.push(CG_LSR); }
    out.push(CG_GC_LOWERING);
    out.push(CG_SHADOW_STACK_GC);
    out.push(CG_UNREACHABLE_BLOCK_ELIM);
    if o > 0 && !flag_bool("disable-constant-hoisting", false) { out.push(CG_CONSTANT_HOISTING); }
    if o > 0 && !flag_bool("disable-replace-with-vec-lib", false) { out.push(CG_REPLACE_WITH_VECLIB); }
    if o > 0 && !flag_bool("disable-partial-libcall-inlining", false) { out.push(CG_PARTIALLY_INLINE_LIBCALLS); }
    out.push(CG_POST_INLINE_EE);
    out.push(CG_SCALARIZE_MASKED);
    if !flag_bool("disable-expand-reductions", false) { out.push(CG_EXPAND_REDUCTIONS); }
    if o > 0 {
        if flag_bool("lower-interleaved-accesses", true) { out.push(CG_INTERLEAVED_ACCESS); }
        out.push(CG_X86_PARTIAL_REDUCTION);
    }
    out.push(CG_INDIRECTBR_EXPAND);
    if o > 0 && !flag_bool("disable-cgp", false) { out.push(CG_CODEGENPREPARE); }
    // addPassesToHandleExceptions: the ELF default is DwarfCFI; SjLj runs SjLjEHPrepare first
    if deh_sjlj { out.push(CG_SJLJ_EH_PREPARE); }
    out.push(CG_DWARF_EH_PREPARE);
    out.push(CG_INLINE_ASM_PREPARE);
    out.push(CG_SAFE_STACK);
    out.push(CG_STACK_PROTECTOR);
    if cg_stop_at >= 0 {
        let id = cg_stop_at / 2;
        let after = cg_stop_at % 2 == 1;
        var found = false;
        for k in out.len {
            if out[k] as i64 == id {
                var n = if after { k + 1 } else { k };
                if id == CG_LSR && !after { n = k + 1; cg_lsr_mode = 1; }
                while out.len > n { out.pop(); }
                found = true;
                break;
            }
        }
        if !found { fatal(str("llc: the pass '", CG_PASS_NAMES[id], "' is not in the pipeline")); }
    }
    if cg_start_at >= 0 {
        let id = cg_start_at / 2;
        let after = cg_start_at % 2 == 1;
        for k in out.len {
            if out[k] as i64 == id {
                let n = if after { k + 1 } else { k };
                var rest: i32[>..<] = [];
                if id == CG_LSR && !after { rest.push(CG_LOOP_SIMPLIFY as i32); cg_lsr_mode = 2; }
                for j in n..out.len { rest.push(out[j]); }
                out.clear();
                for x in rest { out.push(x); }
                return;
            }
        }
        fatal(str("llc: the pass '", CG_PASS_NAMES[id], "' is not in the pipeline"));
    }
}

fn cg_run(m: i32) {
    flags_check_unsupported();
    // -exception-model (TargetOptions::ExceptionModel, MCAsmInfo::setExceptionsType)
    if flag_given("exception-model") {
        let em = flag_str("exception-model");
        if em == "sjlj" { deh_sjlj = true; }
        else if !(em == "default" || em == "dwarf" || em == "arm") { cg_np(str("-exception-model=", em)); }
    }
    // GlobalISel replaces SelectionDAG (and fast-isel) and changes what StackProtector and others see
    if flag_given("global-isel") && flag_bool("global-isel", true) { cg_np("-global-isel"); }
    // llc: Target->setCodeModel(*M->getCodeModel()) when -code-model is not given (before any TTI is built)
    x86_cm_module = x86_module_flag_int(m, "Code Model");
    tti_last_kind = -1;
    st_init_target_machine(m);
    cg_emutls = cg_use_emulated_tls(m);
    var passes: i32[>..<] = [];
    cg_build_pipeline(passes);
    var i: i64 = 0;
    while i < passes.len {
        if passes[i] == CG_LOWER_EMU_TLS {
            lower_emutls_run(m);
            i++;
            continue;
        }
        if passes[i] == CG_PRE_ISEL {
            if pre_isel_intrinsic_lowering_run(m) { invalidate_module_functions(m, PA_NONE); }
            ap_pool_reset();
            i++;
            continue;
        }
        var j = i;
        while j < passes.len && passes[j] != CG_PRE_ISEL && passes[j] != CG_LOWER_EMU_TLS { j++; }
        cg_do_initialization(m, passes[i..j]);
        // FPPassManager::runOnModule: function definitions in module order
        var f = modules[m].first_func;
        while f >= 0 {
            let nf = globs[glob_of(f)].next;
            if !func_is_decl(f) {
                for k in i..j {
                    fam_enter(f);
                    tti_init_function(f, m);
                    let pa = cg_run_function_pass(passes[k], f);
                    invalidate_function(f, pa);
                    ap_pool_reset();
                }
            }
            f = nf;
        }
        i = j;
    }
}

// FPPassManager::doInitialization: every function pass's doInitialization(M), in pass order
fn cg_do_initialization(m: i32, passes: const i32[:]) {
    for p in passes {
        if p == CG_OBJC_ARC_CONTRACT {
            // ObjCARCContract::init: Run = ModuleHasARC(M)
            if cg_module_has_arc(m) { cg_np("objc-arc-contract (a module with ObjC ARC calls)"); }
        }
        if p == CG_GC_LOWERING || p == CG_SHADOW_STACK_GC {
            // LowerIntrinsics::doInitialization (GCModuleInfo::getFunctionInfo instantiates each function's strategy:
            // llvm::getGCStrategy fails on an unknown name) / ShadowStackGCLowering::doInitialization
            var f = modules[m].first_func;
            while f >= 0 {
                let g = globs[glob_of(f)].gc;
                if g >= 0 {
                    let name = sbytes(g);
                    if !func_is_decl(f) && !(name == "erlang" || name == "ocaml" || name == "shadow-stack" ||
                                             name == "statepoint-example" || name == "coreclr") {
                        fatal(str("unsupported GC: ", name));
                    }
                }
                f = globs[glob_of(f)].next;
            }
        }
        // ShadowStackGCLowering::doInitialization (utility_passes.goose)
        if p == CG_SHADOW_STACK_GC { ssg_do_initialization(m); }
    }
}

fn cg_np(what: const u8[:]) {
    fatal(str("llc: ", what, " is not implemented yet in the Goose llc"));
}

// skipFunction(F) of a legacy FunctionPass: optnone (OptBisect is not used by llc)
fn cg_skip_function(fv: i32) -> bool { func_has_fn_attr(fv, AK_OptimizeNone) }

fn cg_run_function_pass(p: i32, fv: i32) -> u32 {
    if p == CG_OBJC_ARC_CONTRACT { return PA_ALL; }   // init found no ARC (else cg_do_initialization failed)
    // ExpandIRInstsLegacyPass (goose_extra's expand_ir_insts.goose; the AssumptionCache only matters for FRem)
    if p == CG_EXPAND_IR_INSTS { return expand_ir_insts_run(fv); }
    if p == CG_ATOMIC_EXPAND { return cg_atomic_expand_run(fv); }
    if p == CG_X86_LOWER_AMX_INTRINSICS || p == CG_X86_LOWER_AMX_TYPE { cg_check_amx(fv); return PA_ALL; }
    if p == CG_LOOP_SIMPLIFY { return loop_simplify_run(fv); }
    if p == CG_LSR {
        if cg_skip_function(fv) { return PA_ALL; }
        return lsr_run(fv, cg_lsr_mode);
    }
    if p == CG_GC_LOWERING { if gc_lowering_run(fv) { return PA_NONE; } return PA_ALL; }
    if p == CG_SHADOW_STACK_GC { if ssg_run_on_function(fv) { return PA_NONE; } return PA_ALL; }
    if p == CG_UNREACHABLE_BLOCK_ELIM { return unreachable_block_elim_run(fv); }
    if p == CG_CONSTANT_HOISTING { if cg_skip_function(fv) { return PA_ALL; } return consthoist_run(fv); }
    // ReplaceWithVeclibLegacy: setPreservesCFG
    if p == CG_REPLACE_WITH_VECLIB { if replace_with_veclib_run(fv) { return PA_CFG; } return PA_ALL; }
    if p == CG_PARTIALLY_INLINE_LIBCALLS { if cg_skip_function(fv) { return PA_ALL; } return pilc_run(fv); }
    // PostInlineEntryExitInstrumenter: EntryExitInstrumenter's runOnFunction(F, PostInlining = true)
    if p == CG_POST_INLINE_EE { return ee_instrument_run(fv, true); }
    if p == CG_SCALARIZE_MASKED { return scalarize_masked_run(fv); }
    if p == CG_EXPAND_REDUCTIONS { return expand_reductions_run(fv); }
    if p == CG_INTERLEAVED_ACCESS { if cg_skip_function(fv) { return PA_ALL; } return interleaved_access_run(fv); }
    if p == CG_X86_PARTIAL_REDUCTION { if cg_skip_function(fv) { return PA_ALL; } return x86_partial_reduction_run(fv); }
    // IndirectBrExpandLegacyPass (utility_passes.goose): STI.enableIndirectBrExpand() = useIndirectThunkBranches()
    if p == CG_INDIRECTBR_EXPAND { return indirectbr_expand_run(fv); }
    if p == CG_CODEGENPREPARE {
        if cg_skip_function(fv) { return PA_ALL; }
        cgp_tl_opt_level = cg_opt_level;
        return cgp_entry(fv);
    }
    if p == CG_SJLJ_EH_PREPARE { return sjlj_eh_prepare_run(fv); }
    if p == CG_DWARF_EH_PREPARE { if dwarf_eh_prepare_run(fv, cg_opt_level == 0) { return PA_NONE; } return PA_ALL; }
    if p == CG_INLINE_ASM_PREPARE { return inline_asm_prepare_run(fv); }
    // SafeStackLegacyPass: the DominatorTree is kept up to date only when one exists; we drop it
    if p == CG_SAFE_STACK { if safe_stack_run(fv) { return PA_NONE; } return PA_ALL; }
    if p == CG_STACK_PROTECTOR {
        // TM.Options.EnableFastISel: -fast-isel, else the -O0 default (TargetPassConfig::addCoreISelPasses)
        let fast_isel = if flag_given("fast-isel") { flag_bool("fast-isel", false) } else { cg_opt_level == 0 };
        if stack_protector_run(fv, fast_isel) { return PA_NONE; }
        return PA_ALL;
    }
    fatal("llc: internal: unknown codegen pass");
    return PA_ALL;
}

// codegen::setFunctionAttributes(CPU, Features, M): -mcpu becomes "target-cpu" (unless present); -mattr is
// appended to "target-features"; -frame-pointer (unless present), -disable-tail-calls and -stackrealign become
// attributes too. -denormal-fp-math* and -trap-func are not accepted.
fn cg_set_function_attributes(m: i32) {
    let fp = flag_given("frame-pointer");
    let dtc = flag_given("disable-tail-calls");
    let sr = flag_given("stackrealign") && flag_bool("stackrealign", false);
    if fp {
        let v = flag_str("frame-pointer");
        if !(v == "all" || v == "non-leaf" || v == "non-leaf-no-reserve" || v == "reserved" || v == "none") {
            fatal(str("llc: for the --frame-pointer option: Cannot find option named '", v, "'!"));
        }
    }
    if cl_mcpu.len == 0 && cl_mattr.len == 0 && !fp && !dtc && !sr { return; }
    var f = modules[m].first_func;
    while f >= 0 {
        let g = glob_of(f);
        let l = globs[g].attrs;
        let s = alist_fn(l);
        var xs: i32[>..] = [];
        for k in aset_n(s) { xs.push(aset_attr(s, k)); }
        if cl_mcpu.len > 0 && aset_find_str(s, "target-cpu") < 0 { xs.push(attr_str("target-cpu", cl_mcpu, true)); }
        if cl_mattr.len > 0 {
            let old = aset_find_str(s, "target-features");
            var nf: u8[>..] = [];
            if old >= 0 && attrs[old].sval >= 0 && sbytes(attrs[old].sval).len > 0 { nf.append(sbytes(attrs[old].sval)); nf.push(','); }
            nf.append(cl_mattr);
            xs.push(attr_str("target-features", nf, true));
        }
        if fp && aset_find_str(s, "frame-pointer") < 0 { xs.push(attr_str("frame-pointer", flag_str("frame-pointer"), true)); }
        // NewAttrs override the function's own
        if dtc {
            let v: const u8[:] = if flag_bool("disable-tail-calls", false) { "true" } else { "false" };
            var ys: i32[>..] = [];
            for a in xs { if !(attrs[a].skey >= 0 && sbytes(attrs[a].skey) == "disable-tail-calls") { ys.push(a); } }
            ys.push(attr_str("disable-tail-calls", v, true));
            xs.clear();
            for a in ys { xs.push(a); }
        }
        if sr && aset_find_str(s, "stackrealign") < 0 { xs.push(attr_str("stackrealign", "", false)); }
        globs[g].attrs = alist_with_fn(l, aset_get(xs));
        f = globs[g].next;
    }
}

// ModuleHasARC(M) (llvm/include/llvm/Analysis/ObjCARCAnalysisUtils.h): a declaration of one of these
// non-overloaded intrinsics exists
let CG_ARC_IIDS: const i32[] = [
    IID_objc_retain, IID_objc_release, IID_objc_autorelease, IID_objc_retainAutoreleasedReturnValue,
    IID_objc_retainBlock, IID_objc_autoreleaseReturnValue, IID_objc_autoreleasePoolPush,
    IID_objc_loadWeakRetained, IID_objc_loadWeak, IID_objc_destroyWeak, IID_objc_initWeak, IID_objc_copyWeak,
    IID_objc_retainedObject, IID_objc_unretainedObject, IID_objc_unretainedPointer,
    IID_objc_clang_arc_noop_use, IID_objc_clang_arc_use,
];
fn cg_module_has_arc(m: i32) -> bool {
    var f = modules[m].first_func;
    while f >= 0 {
        let id = func_iid(f) as i32;
        for k in CG_ARC_IIDS { if k == id { return true; } }
        f = globs[glob_of(f)].next;
    }
    return false;
}
