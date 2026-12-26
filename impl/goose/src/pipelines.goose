// The default optimization pipelines: `-O0`..`-O3` and `-passes='default<O#>'`.
// Port of llvm/lib/Passes/PassBuilderPipelines.cpp: PipelineTuningOptions (with opt's NewPMDriver overrides and
// PassBuilder.cpp's setupOptionsForPipelineAlias), buildPerModuleDefaultPipeline, buildModuleSimplificationPipeline,
// buildInlinerPipeline (ModuleInlinerWrapperPass), buildModuleInlinerPipeline, buildFunctionSimplificationPipeline,
// buildO1FunctionSimplificationPipeline, addVectorPasses, buildModuleOptimizationPipeline, buildO0DefaultPipeline
// (with buildCoroWrapper) and the cl::opts of PassBuilderPipelines.cpp. The phase (pb_phase) is None or, for
// `lto-pre-link<On>` (buildLTOPreLinkDefaultPipeline), FullLTOPreLink; PGOOptions come from opt's -pgo-kind / -cspgo-kind (pb_init_pgo; IR instrumentation and use only), and every extension point (invoke*EPCallbacks) is empty: opt registers no callbacks
// without plugins / -passes-ep-* options. Os / Oz fail like parseOptLevel.
//
// The pipeline is built as PNode trees (passmgr.goose, DESIGN.md §9). Leaf passes are created from the name LLVM's
// printPipeline prints for them, through the textual parser, so `-goose-print-pipeline` can be diffed against
// `opt -print-pipeline-passes`; constructor arguments printPipeline does not show are set on the node afterwards
// (LoopFullUnrollPass's level, TailCallElimPass's UpdateFunctionEntryCount, VectorCombinePass's TryEarlyFoldsOnly,
// AlwaysInlinerPass's InsertLifetimeIntrinsics, the ModuleInlinerWrapperPass's InlineParams). The structures with
// no textual form are their own node kinds: PK_MODULE with required = false (ModuleInlinerWrapperPass, counted by
// -opt-bisect-limit as "inliner-ml-advisor-release"), PK_EXTRA (ExtraLoopPassManager<ShouldRunExtraSimpleLoopUnswitch>
// with its simple-loop-unswitch inside), PK_CORO_COND (CoroConditionalWrapper).
import std;
import ir;
import flags;
import passmgr;
import loop_unroll_pass;
import misc_passes;

// PipelineTuningOptions after NewPMDriver (PTO.LoopUnrolling = !DisableLoopUnrolling, PTO.LoopFusion =
// EnableLoopFusion) and setupOptionsForPipelineAlias (LoopVectorization / SLPVectorization = level >= O2).
var pto_loop_interleaving: bool = true;
var pto_loop_vectorization: bool = true;
var pto_slp_vectorization: bool = false;
var pto_loop_unrolling: bool = true;
var pto_loop_interchange: bool = false;
var pto_loop_fusion: bool = false;
var pto_call_graph_profile: bool = true;
var pto_merge_functions: bool = false;
var pto_eager_inv: bool = true;
var pto_devirt_spec: bool = false;

// ThinOrFullLTOPhase
let PH_NONE = 0;
let PH_THIN_PRE = 1;
let PH_THIN_POST = 2;
let PH_FULL_PRE = 3;
let PH_FULL_POST = 4;
var pb_phase: i64 = 0;
fn pb_is_lto_pre_link() -> bool { pb_phase == PH_THIN_PRE || pb_phase == PH_FULL_PRE }
// LoopRotatePass(EnableHeaderDuplication = true, PrepareForLTO = isLTOPreLink(Phase)) as printPipeline prints it
fn pb_rotate(check_exit_count: bool) -> u8[] {
    str("loop-rotate<header-duplication;", if pb_is_lto_pre_link() { "" } else { "no-" }, "prepare-for-lto;",
        if check_exit_count { "" } else { "no-" }, "check-exit-count>")
}

fn pb_init_pto(level: i64) {
    pto_loop_interleaving = true;
    pto_loop_vectorization = level >= 2;
    pto_slp_vectorization = level >= 2;
    pto_loop_unrolling = !flag_bool("disable-loop-unrolling", false);
    pto_loop_interchange = flag_bool("enable-loopinterchange", true);
    pto_loop_fusion = flag_bool("enable-loopfusion", false);
    pto_call_graph_profile = true;
    pto_merge_functions = flag_bool("enable-merge-functions", false);
    pto_eager_inv = flag_bool("eagerly-invalidate-analyses", true);
    pto_devirt_spec = flag_bool("enable-devirtualize-speculatively", false);
}

// PGOOptions (opt's NewPMDriver: -pgo-kind, -profile-file, -cspgo-kind, -cs-profilegen-file,
// -profile-remapping-file, -memory-profile-file): Action 0 none / 1 IRInstr / 2 IRUse; CSAction 0 / 1 CSIRInstr /
// 2 CSIRUse
var pgo_action: i64 = 0;
var pgo_cs_action: i64 = 0;
fn pb_pgo_file() -> const u8[:] { flag_str("profile-file") }
fn pb_init_pgo() {
    pgo_action = 0;
    pgo_cs_action = 0;
    let k = flag_str("pgo-kind");
    if flag_given("pgo-kind") {
        if k == "pgo-instr-gen-pipeline" { pgo_action = 1; }
        else if k == "pgo-instr-use-pipeline" { pgo_action = 2; }
        else if k == "pgo-sample-use-pipeline" { pgo_action = 3; }
        else if k != "nopgo" { fatal(str("opt: for the --pgo-kind option: Cannot find option named '", k, "'!")); }
    }
    if flag_str("memory-profile-file").len > 0 { pb_unsupported("-memory-profile-file (MemProfUsePass)"); }
    if flag_bool("debug-info-for-profiling", false) || flag_bool("pseudo-probe-for-profiling", false) {
        pb_unsupported("-debug-info-for-profiling / -pseudo-probe-for-profiling");
    }
    let c = flag_str("cspgo-kind");
    if flag_given("cspgo-kind") && c != "nocspgo" {
        if pgo_action == 1 || pgo_action == 3 { write_stderr("CSPGOKind cannot be used with IRInstr or SampleUse"); exit(1); }
        if c == "cspgo-instr-gen-pipeline" {
            if flag_str("cs-profilegen-file").len == 0 { write_stderr("CSInstrGen needs to specify CSProfileGenFile"); exit(1); }
            pgo_cs_action = 1;
        } else if c == "cspgo-instr-use-pipeline" {
            if pgo_action == 0 { write_stderr("CSInstrUse needs to be together with InstrUse"); exit(1); }
            pgo_cs_action = 2;
        } else { fatal(str("opt: for the --cspgo-kind option: Cannot find option named '", c, "'!")); }
    }
    if (pgo_action != 0 || pgo_cs_action != 0) && flag_str("profile-remapping-file").len > 0 {
        pb_unsupported("-profile-remapping-file (the Itanium profile remapper)");
    }
}
fn pb_has_pgo() -> bool { pgo_action != 0 || pgo_cs_action != 0 }
// PGOOptions::Action == SampleUse (pgo_action 3); DebugInfoForProfiling (SampleUse without pseudo probes)
fn pb_sample_use() -> bool { pgo_action == 3 }
fn pb_debug_info_for_profiling() -> bool { pgo_action == 3 }
// the inliner wrapper node's PGO bits (inliner.goose inl_pgo_bits): 1 EnableDeferral, 2 HotCallSiteThreshold = 0
fn pb_inliner_pgo_bits() -> i32 {
    var b: i32 = 0;
    if pb_has_pgo() { b = b | 1; }
    if pb_is_lto_pre_link() && pb_sample_use() { b = b | 2; }
    return b << 12;
}
// isInstrumentedPGOUse
fn pb_instrumented_pgo_use() -> bool { pgo_action == 2 || (flag_given("use-ctx-profile") && flag_str("use-ctx-profile").len > 0) }

// addPreInlinerPasses(MPM, Level, Phase): a ModuleInlinerWrapperPass with its own InlineParams (arg 100,
// inliner.goose), MandatoryFirst and no devirtualization repeater
fn pb_pre_inliner(mpm: i32) {
    if flag_bool("disable-preinline", false) { return; }
    let w = pb_link(mpm, new_pnode(PK_MODULE, 0, 100 | pb_inliner_pgo_bits(), false, intern("inliner-ml-advisor-release")));
    let cg = pb_link(w, new_pnode(PK_CGSCC, 0, 0, true, intern("cgscc")));
    pb_add(cg, "inline<only-mandatory>");
    pb_add(cg, "inline");
    let fa = pb_link(cg, new_pnode(PK_CGFN, 1, if pto_eager_inv { 1 } else { 0 }, true,
        intern(if pto_eager_inv { "function<eager-inv>" } else { "function" })));
    pb_add(fa, "sroa<modify-cfg>");
    pb_add(fa, "early-cse<>");
    pb_add(fa, pb_simplifycfg(pb_scfg_range()));
    pb_add(fa, PB_INSTCOMBINE);
    pb_add(mpm, "globaldce");
}
// addPostPGOLoopRotation
fn pb_post_pgo_loop_rotation(mpm: i32) {
    if !flag_bool("enable-post-pgo-loop-rotation", true) { return; }
    let fa = pb_function_adaptor(mpm, pto_eager_inv);
    let la = pb_loop_adaptor(fa, false);
    pb_add(la, pb_rotate(false));
    pb_end_loop_adaptor(la);
}
// addPGOInstrPasses(MPM, Level, RunProfileGen, IsCS, AtomicCounterUpdate = false, ProfileFile, RemappingFile)
fn pb_pgo_instr_passes(mpm: i32, gen: bool, cs: bool) {
    if !gen {
        let u = pb_add(mpm, "pgo-instr-use");
        pnodes[u].arg = if cs { 3 } else { 2 };   // bit 1: the profile file is -profile-file
        pb_add(mpm, "require<profile-summary>");
        return;
    }
    let g = pb_add(mpm, "pgo-instr-gen");
    pnodes[g].arg = if cs { 1 } else { 0 };
    pb_post_pgo_loop_rotation(mpm);
    // InstrProfOptions: DoCounterPromotion, UseBFIInPromotion = IsCS, Sampling (-enable-sampled-instr), the output
    // file (bit 5: -cs-profilegen-file for CS, -profile-file otherwise), IsCS (bit 4)
    var bits: i32 = 1;
    if cs { bits = bits | 2 | 16; }
    if flag_bool("enable-sampled-instr", false) { bits = (bits | 8) & ~1; }
    let f = if cs { flag_str("cs-profilegen-file") } else { pb_pgo_file() };
    if f.len > 0 { bits = bits | 32; }
    let ip = pb_add(mpm, "instrprof");
    pnodes[ip].arg = bits;
}

fn pb_unsupported(what: const u8[:]) {
    perr_pipeline(str("default pipeline: ", what, " is not implemented yet in the Goose opt"));
}

// The cl::opts of PassBuilderPipelines.cpp whose non-default value adds passes we do not build.
fn pb_check_cl_opts() {
    if flag_given("inline-advisor") || flag_given("enable-ml-inliner") {
        let v = flag_str(if flag_given("enable-ml-inliner") { "enable-ml-inliner" } else { "inline-advisor" });
        if v != "default" { pb_unsupported(str("-enable-ml-inliner=", v)); }
    }
    if flag_bool("enable-partial-inlining", false) { pb_unsupported("partial-inliner (-enable-partial-inlining)"); }
    if flag_bool("extra-vectorizer-passes", false) { pb_unsupported("the extra vector passes (-extra-vectorizer-passes)"); }
    if flag_bool("enable-newgvn", false) { pb_unsupported("newgvn (-enable-newgvn)"); }
    if flag_bool("enable-unroll-and-jam", false) { pb_unsupported("loop-unroll-and-jam (-enable-unroll-and-jam)"); }
    if flag_bool("enable-loop-flatten", false) { pb_unsupported("loop-flatten (-enable-loop-flatten)"); }
    if flag_bool("enable-instrumentor", false) { pb_unsupported("instrumentor (-enable-instrumentor)"); }
    if flag_bool("hot-cold-split", false) { pb_unsupported("hotcoldsplit (-hot-cold-split)"); }
    if flag_bool("ir-outliner", false) { pb_unsupported("iroutliner (-ir-outliner)"); }
    if flag_bool("enable-gvn-sink", false) { pb_unsupported("gvn-sink (-enable-gvn-sink)"); }
    if flag_bool("enable-matrix", false) { pb_unsupported("lower-matrix-intrinsics (-enable-matrix)"); }
    if flag_bool("enable-loop-versioning-licm", false) { pb_unsupported("loop-versioning-licm (-enable-loop-versioning-licm)"); }
    if flag_bool("opt-pipeline-trigger-crash", false) { pb_unsupported("-opt-pipeline-trigger-crash"); }
    if flag_bool("enable-module-inliner", false) { pb_unsupported("the module inliner pipeline (-enable-module-inliner)"); }
    if flag_bool("enable-knowledge-retention", false) { pb_unsupported("assume-simplify (-enable-knowledge-retention)"); }
    if flag_given("attributor-enable") && flag_str("attributor-enable") != "none" { pb_unsupported("the Attributor (-attributor-enable)"); }
    if pto_loop_fusion { pb_unsupported("loop-fusion (-enable-loopfusion)"); }
    if pto_devirt_spec { pb_unsupported("wholeprogramdevirt (-enable-devirtualize-speculatively)"); }
    if flag_given("inline-threshold-pipeline") { pb_unsupported("-inline-threshold-pipeline"); }
}

// ---------------------------------------------------------------------------------------------
// Building blocks

fn pb_last_child(p: i32) -> i32 {
    var c = pnodes[p].first;
    if c < 0 { return -1; }
    while pnodes[c].next >= 0 { c = pnodes[c].next; }
    return c;
}
fn pb_link(p: i32, c: i32) -> i32 {
    link_child(p, pb_last_child(p), c);
    return c;
}

// Adds the passes of pipeline text `text` (LLVM's printed names) to the pass manager node p; returns the last
// node added.
fn pb_add(p: i32, text: const u8[:]) -> i32 {
    var e = parse_pipeline_text(text);
    if e < 0 { fatal(str("internal: default pipeline text '", text, "'")); }
    let k = pnodes[p].kind as i64;
    var last: i32 = -1;
    while e >= 0 {
        var c: i32 = -1;
        if k == PK_MODULE || k == PK_CORO_COND { c = parse_module_elem(e); }
        else if k == PK_FUNCTION || k == PK_CGFN { c = parse_function_elem(e); }
        else if k == PK_LOOP || k == PK_LPM || k == PK_EXTRA { c = parse_loop_elem(e); }
        else if k == PK_CGSCC || k == PK_CGSCC_PM || k == PK_DEVIRT { c = parse_cgscc_elem(e); }
        else { fatal("internal: pb_add on a node without passes"); }
        last = pb_link(p, c);
        e = pelems[e].next;
    }
    return last;
}

// createModuleToFunctionPassAdaptor(FPM, EagerlyInvalidate)
fn pb_function_adaptor(mpm: i32, eager: bool) -> i32 {
    let n = new_pnode(PK_FUNCTION, 0, if eager { 1 } else { 0 }, true, intern(if eager { "function<eager-inv>" } else { "function" }));
    return pb_link(mpm, n);
}
// createFunctionToLoopPassAdaptor(LPM, UseMemorySSA)
fn pb_loop_adaptor(fpm: i32, mssa: bool) -> i32 {
    let n = new_loop_adaptor(mssa, intern(if mssa { "loop-mssa" } else { "loop" }));
    return pb_link(fpm, n);
}
fn pb_end_loop_adaptor(ad: i32) { check_loop_nest_mode(ad); }

// SimplifyCFGPass::printPipeline of the SimplifyCFGOptions the pipelines construct
struct PbScfg { fwd: bool, range: bool, arith: bool, lookup: bool, keep_loops: bool, hoist: bool, hoist_ldst: bool,
                sink: bool, spec_unpred: bool }
fn pb_scfg_default() -> PbScfg {
    PbScfg { fwd: false, range: false, arith: false, lookup: false, keep_loops: true, hoist: false, hoist_ldst: false,
             sink: false, spec_unpred: false }
}
// SimplifyCFGOptions().convertSwitchRangeToICmp(true)
fn pb_scfg_range() -> PbScfg { var o = pb_scfg_default(); o.range = true; return o; }
fn pb_opt(b: bool, s: const u8[:]) -> u8[] { if b { str(s) } else { str("no-", s) } }
fn pb_simplifycfg(o: PbScfg) -> u8[] {
    return str("simplifycfg<bonus-inst-threshold=1;", pb_opt(o.fwd, "forward-switch-cond"), ";",
        pb_opt(o.range, "switch-range-to-icmp"), ";", pb_opt(o.arith, "switch-to-arithmetic"), ";",
        pb_opt(o.lookup, "switch-to-lookup"), ";", pb_opt(o.keep_loops, "keep-loops"), ";",
        pb_opt(o.hoist, "hoist-common-insts"), ";", pb_opt(o.hoist_ldst, "hoist-loads-stores-with-cond-faulting"), ";",
        pb_opt(o.sink, "sink-common-insts"), ";speculate-blocks;simplify-cond-branch;",
        pb_opt(o.spec_unpred, "speculate-unpredictables"), ">");
}
let PB_INSTCOMBINE = "instcombine<max-iterations=1;no-verify-fixpoint>";

// LICMPass(PTO.LicmMssaOptCap, PTO.LicmMssaNoAccForPromotionCap, AllowSpeculation)
fn pb_licm(spec: bool) -> const u8[:] { if spec { "licm<allowspeculation>" } else { "licm<no-allowspeculation>" } }

// LoopFullUnrollPass(Level, OnlyWhenForced = !PTO.LoopUnrolling, PTO.ForgetAllSCEVInLoopUnroll)
fn pb_loop_unroll_full(lpm: i32, level: i64) {
    let n = pb_add(lpm, "loop-unroll-full");
    pnodes[n].arg = 0x100 | (level as i32) | (if pto_loop_unrolling { 0 } else { 0x10 });
}
// LoopUnrollPass(LoopUnrollOptions(Level, OnlyWhenForced = !PTO.LoopUnrolling, PTO.ForgetAllSCEVInLoopUnroll))
fn pb_loop_unroll(fpm: i32, level: i64) {
    let n = pb_add(fpm, str("loop-unroll<O", level, ">"));
    lu_opt_table[pnodes[n].arg].only_when_forced = !pto_loop_unrolling;
}
// TailCallElimPass(UpdateFunctionEntryCount = isInstrumentedPGOUse()): false without PGO
fn pb_tailcallelim(fpm: i32) {
    let n = pb_add(fpm, "tailcallelim");
    pnodes[n].arg = if pb_instrumented_pgo_use() { 0 } else { 1 };
}

// ---------------------------------------------------------------------------------------------
// The function simplification pipelines

fn pb_o1_function_simplification(fpm: i32, level: i64) {
    pb_add(fpm, "sroa<modify-cfg>");
    pb_add(fpm, "early-cse<memssa>");
    pb_add(fpm, pb_simplifycfg(pb_scfg_range()));
    pb_add(fpm, PB_INSTCOMBINE);
    pb_add(fpm, "libcalls-shrinkwrap");
    pb_add(fpm, pb_simplifycfg(pb_scfg_range()));
    pb_add(fpm, "reassociate");
    let lpm1 = pb_loop_adaptor(fpm, true);
    pb_add(lpm1, "loop-instsimplify");
    pb_add(lpm1, "loop-simplifycfg");
    pb_add(lpm1, pb_licm(false));
    pb_add(lpm1, pb_rotate(false));
    pb_add(lpm1, pb_licm(true));
    pb_add(lpm1, "simple-loop-unswitch<no-nontrivial;trivial>");
    pb_end_loop_adaptor(lpm1);
    pb_add(fpm, pb_simplifycfg(pb_scfg_range()));
    pb_add(fpm, PB_INSTCOMBINE);
    let lpm2 = pb_loop_adaptor(fpm, false);
    pb_add(lpm2, "loop-idiom");
    pb_add(lpm2, "indvars");
    pb_add(lpm2, "loop-deletion");
    if !(pb_phase == PH_THIN_PRE && pb_sample_use()) { pb_loop_unroll_full(lpm2, level); }
    pb_end_loop_adaptor(lpm2);
    pb_add(fpm, "sroa<modify-cfg>");
    pb_add(fpm, "memcpyopt");
    pb_add(fpm, "sccp");
    pb_add(fpm, "bdce");
    pb_add(fpm, PB_INSTCOMBINE);
    pb_add(fpm, "coro-elide");
    pb_add(fpm, "adce");
    pb_add(fpm, pb_simplifycfg(pb_scfg_range()));
    pb_add(fpm, PB_INSTCOMBINE);
}

fn pb_function_simplification(fpm: i32, level: i64) {
    if level == 1 { pb_o1_function_simplification(fpm, level); return; }
    pb_add(fpm, "sroa<modify-cfg>");
    pb_add(fpm, "early-cse<memssa>");
    // Hoisting of scalars and load expressions (EnableGVNHoist)
    if flag_bool("enable-gvn-hoist", false) { pb_add(fpm, "gvn-hoist"); }
    pb_add(fpm, "speculative-execution<only-if-divergent-target>");
    pb_add(fpm, "jump-threading");
    pb_add(fpm, "correlated-propagation");
    if flag_bool("enable-jump-table-to-switch", true) { pb_add(fpm, "jump-table-to-switch"); }
    pb_add(fpm, pb_simplifycfg(pb_scfg_range()));
    pb_add(fpm, PB_INSTCOMBINE);
    pb_add(fpm, "aggressive-instcombine");
    pb_add(fpm, "libcalls-shrinkwrap");
    if pgo_action == 2 { pb_add(fpm, "pgo-memop-opt"); }
    pb_tailcallelim(fpm);
    pb_add(fpm, pb_simplifycfg(pb_scfg_range()));
    pb_add(fpm, "reassociate");
    if flag_bool("enable-constraint-elimination", true) { pb_add(fpm, "constraint-elimination"); }
    let unswitch = if level == 3 { "simple-loop-unswitch<nontrivial;trivial>" } else { "simple-loop-unswitch<no-nontrivial;trivial>" };
    let lpm1 = pb_loop_adaptor(fpm, true);
    pb_add(lpm1, "loop-instsimplify");
    pb_add(lpm1, "loop-simplifycfg");
    pb_add(lpm1, pb_licm(false));
    pb_add(lpm1, pb_rotate(false));
    pb_add(lpm1, pb_licm(true));
    pb_add(lpm1, unswitch);
    pb_end_loop_adaptor(lpm1);
    pb_add(fpm, pb_simplifycfg(pb_scfg_range()));
    pb_add(fpm, PB_INSTCOMBINE);
    let lpm2 = pb_loop_adaptor(fpm, false);
    pb_add(lpm2, "loop-idiom");
    pb_add(lpm2, "indvars");
    {
        // ExtraLoopPassManager<ShouldRunExtraSimpleLoopUnswitch> with SimpleLoopUnswitchPass(NonTrivial = O3)
        let ex = pb_link(lpm2, new_pnode(PK_EXTRA, 0, 0, true, intern("extra-simple-loop-unswitch-passes")));
        pb_add(ex, unswitch);
    }
    pb_add(lpm2, "loop-deletion");
    if !(pb_phase == PH_THIN_PRE && pb_sample_use()) { pb_loop_unroll_full(lpm2, level); }
    pb_end_loop_adaptor(lpm2);
    pb_add(fpm, "sroa<modify-cfg>");
    let vc = pb_add(fpm, "vector-combine");   // VectorCombinePass(TryEarlyFoldsOnly = true)
    pnodes[vc].arg = 1;
    pb_add(fpm, "mldst-motion<no-split-footer-bb>");
    pb_add(fpm, "gvn<>");
    pb_add(fpm, "sccp");
    pb_add(fpm, "bdce");
    pb_add(fpm, PB_INSTCOMBINE);
    if flag_bool("enable-dfa-jump-thread", true) { pb_add(fpm, "dfa-jump-threading"); }
    pb_add(fpm, "jump-threading");
    pb_add(fpm, "correlated-propagation");
    pb_add(fpm, "adce");
    pb_add(fpm, "memcpyopt");
    pb_add(fpm, "dse");
    pb_add(fpm, "move-auto-init");
    let lp = pb_loop_adaptor(fpm, true);
    pb_add(lp, pb_licm(true));
    pb_end_loop_adaptor(lp);
    pb_add(fpm, "coro-elide");
    var o = pb_scfg_range();
    o.arith = true; o.hoist = true; o.sink = true;
    pb_add(fpm, pb_simplifycfg(o));
    pb_add(fpm, PB_INSTCOMBINE);
}

// ---------------------------------------------------------------------------------------------
// The inliner: buildInlinerPipeline returns a ModuleInlinerWrapperPass. Its node is a module pass manager that
// bisect counts (required = false), arg = the level + 1 (the InlineAdvisor's getInlineParamsFromOptLevel). Its
// children: the module passes, the CGSCC adaptor, then the late module passes (the last child).
fn pb_inliner_pipeline(mpm: i32, level: i64) {
    let w = pb_link(mpm, new_pnode(PK_MODULE, 0, ((level + 1) as i32) | pb_inliner_pgo_bits(), false, intern("inliner-ml-advisor-release")));
    if flag_bool("enable-global-analyses", true) {
        pb_add(w, "require<globals-aa>");
        pb_add(w, "function(invalidate<aa>)");
    }
    pb_add(w, "require<profile-summary>");
    // ModuleToPostOrderCGSCCPassAdaptor(DevirtSCCRepeatedPass(MainCGPipeline, MaxDevirtIterations))
    let ad = pb_link(w, new_pnode(PK_CGSCC, 0, 0, true, intern("cgscc")));
    let maxdv = flag_int("max-devirt-iterations", 4);
    var cg = ad;
    if maxdv != 0 {
        cg = pb_link(ad, new_pnode(PK_DEVIRT, 0, maxdv as i32, true, intern(str("devirt<", maxdv, ">"))));
    }
    // MIWP's PM: inline<only-mandatory> first with -mandatory-inlining-first, then the inliner
    if flag_bool("mandatory-inlining-first", false) { pb_add(cg, "inline<only-mandatory>"); }
    pb_add(cg, "inline");
    pb_add(cg, "function-attrs<skip-non-recursive-function-attrs>");
    if level == 3 { pb_add(cg, "argpromotion"); }
    if level == 2 || level == 3 { pb_add(cg, "openmp-opt-cgscc"); }
    let fa = pb_link(cg, new_pnode(PK_CGFN, 1, if pto_eager_inv { 3 } else { 2 }, true,
        intern(if pto_eager_inv { "function<eager-inv;no-rerun>" } else { "function<no-rerun>" })));
    pb_function_simplification(fa, level);
    pb_add(cg, "function-attrs");
    pb_add(cg, "function(require<should-not-run-function-passes>)");
    if pb_phase != PH_THIN_PRE {
        let csn = pb_add(cg, "coro-split");
        if level != 0 { pnodes[csn].arg = 1; }   // CoroSplitPass(Level != O0): OptimizeFrame, printed as plain coro-split
        pb_add(cg, "coro-annotation-elide");
    }
    // MIWP.addLateModulePass
    pb_add(w, "function(invalidate<should-not-run-function-passes>)");
}

// ---------------------------------------------------------------------------------------------
// Module pipelines

fn pb_module_simplification(mpm: i32, level: i64) {
    let thin_post = pb_phase == PH_THIN_POST;
    // LoadSampleProfile = HasSampleProfile && !(FlattenedProfileUsed && isThinLTOPostLink(Phase))
    let load_sample = pb_sample_use() && !(flag_bool("flattened-profile-used", false) && thin_post);
    // isThinLTOPostLink && !LoadSampleProfile: PGOIndirectCallPromotion(InLTO = true, SamplePGO = HasSampleProfile)
    if thin_post && !load_sample { let icp = pb_add(mpm, "pgo-icall-prom"); pnodes[icp].arg = if pb_sample_use() { 3 } else { 1 }; }
    if !thin_post {
    pb_add(mpm, "inferattrs");
    pb_add(mpm, "coro-early");
    {
        let fa = pb_function_adaptor(mpm, pto_eager_inv);
        pb_add(fa, "ee-instrument<>");
        pb_add(fa, "lower-expect");
        pb_add(fa, pb_simplifycfg(pb_scfg_default()));
        pb_add(fa, "sroa<modify-cfg>");
        pb_add(fa, "early-cse<>");
        if level == 3 { pb_add(fa, "callsite-splitting"); }
    }
    }
    if load_sample {
        // SampleProfileLoaderPass(PGOOpt->ProfileFile, PGOOpt->ProfileRemappingFile, Phase)
        let sl = pb_add(mpm, "sample-profile");
        pnodes[sl].arg = (pb_phase as i32) | 0x10;
        pb_add(mpm, "require<profile-summary>");
        if !pb_is_lto_pre_link() { let icp = pb_add(mpm, "pgo-icall-prom"); pnodes[icp].arg = 3; }
    }
    pb_add(mpm, "openmp-opt");
    if thin_post { pb_add(mpm, "drop-type-tests<assume>"); }
    let sccp = pb_add(mpm, "ipsccp");   // IPSCCPOptions(AllowFuncSpec = !isLTOPreLink(Phase))
    if pb_is_lto_pre_link() { pnodes[sccp].arg = 0; }
    pb_add(mpm, "called-value-propagation");
    pb_add(mpm, "globalopt");
    {
        let fa = pb_function_adaptor(mpm, pto_eager_inv);
        pb_add(fa, "mem2reg");
        pb_add(fa, PB_INSTCOMBINE);
        pb_add(fa, pb_simplifycfg(pb_scfg_range()));
    }
    // the PGO instrumentation / use passes of the pre-link phases
    let pgo_pre = pb_has_pgo() && !thin_post;
    if flag_given("profile-context-root") || (flag_given("use-ctx-profile") && flag_str("use-ctx-profile").len > 0) {
        if pb_has_pgo() { pb_unsupported("contextual profiling together with -pgo-kind"); }
    }
    if pgo_pre && (pgo_action == 1 || pgo_action == 2) {
        pb_pre_inliner(mpm);
        pb_pgo_instr_passes(mpm, pgo_action == 1, false);
        pb_add(mpm, "pgo-icall-prom");   // PGOIndirectCallPromotion(false, false)
    }
    if pgo_pre && pgo_cs_action == 1 {
        let cv = pb_add(mpm, "pgo-instr-gen");   // PGOInstrumentationGenCreateVar(CSProfileGenFile, EnableSampledInstr)
        pnodes[cv].arg = 2;
    }
    if pgo_action == 2 || pgo_action == 3 { pb_add(mpm, "pgo-force-function-attrs"); }
    pb_add(mpm, "always-inline");   // AlwaysInlinerPass(InsertLifetimeIntrinsics = true)
    pb_inliner_pipeline(mpm, level);
    pb_add(mpm, "deadargelim");
    if thin_post { pb_add(mpm, "simplify-type-tests"); }
    if pb_phase != PH_THIN_PRE { pb_add(mpm, "coro-cleanup"); }
    pb_add(mpm, "globalopt");
    pb_add(mpm, "globaldce");
}

fn pb_add_vector_passes(fpm: i32, level: i64) {
    let post = pb_phase == PH_FULL_POST;
    pb_add(fpm, str("loop-vectorize<", if pto_loop_interleaving { "no-" } else { "" }, "interleave-forced-only;",
        if pto_loop_vectorization { "no-" } else { "" }, "vectorize-forced-only;>"));
    if !pb_is_lto_pre_link() { pb_add(fpm, "drop-unnecessary-assumes<drop-deref>"); }
    pb_add(fpm, "infer-alignment");
    if post {
        pb_loop_unroll(fpm, level);
        pb_add(fpm, "transform-warning");
        pb_add(fpm, "sroa<preserve-cfg;aggregate-to-vector>");
    }
    if !post { pb_add(fpm, "loop-load-elim"); }
    pb_add(fpm, PB_INSTCOMBINE);
    var o = pb_scfg_range();
    o.fwd = true; o.arith = true; o.lookup = true; o.keep_loops = false; o.hoist = true; o.sink = true;
    pb_add(fpm, pb_simplifycfg(o));
    if post {
        pb_add(fpm, "sccp");
        pb_add(fpm, PB_INSTCOMBINE);
        pb_add(fpm, "bdce");
    }
    if pto_slp_vectorization { pb_add(fpm, "slp-vectorizer"); }
    pb_add(fpm, "vector-combine");
    if !post {
        pb_add(fpm, PB_INSTCOMBINE);
        pb_loop_unroll(fpm, level);
        pb_add(fpm, "transform-warning");
        pb_add(fpm, "sroa<preserve-cfg;aggregate-to-vector>");
    }
    pb_add(fpm, "infer-alignment");
    pb_add(fpm, PB_INSTCOMBINE);
    let lp = pb_loop_adaptor(fpm, true);
    pb_add(lp, pb_licm(true));
    pb_end_loop_adaptor(lp);
    pb_add(fpm, "alignment-from-assumptions");
}

fn pb_module_optimization(mpm: i32, level: i64) {
    if !pb_is_lto_pre_link() { pb_add(mpm, "elim-avail-extern"); }
    pb_add(mpm, "rpo-function-attrs");
    if !pb_is_lto_pre_link() && pb_has_pgo() {
        if pgo_cs_action == 1 { pb_pgo_instr_passes(mpm, true, true); }
        else if pgo_cs_action == 2 { pb_pgo_instr_passes(mpm, false, true); }
    }
    if flag_bool("enable-global-analyses", true) { pb_add(mpm, "recompute-globalsaa"); }
    let fa = pb_function_adaptor(mpm, pto_eager_inv);
    if !pb_is_lto_pre_link() { pb_add(fa, "drop-unnecessary-assumes"); }
    pb_add(fa, "float2int");
    pb_add(fa, "lower-constant-intrinsics");
    if flag_bool("enable-chr", true) && level == 3 { pb_add(fa, "chr"); }
    {
        let la = pb_loop_adaptor(fa, false);
        pb_add(la, pb_rotate(true));
        pb_add(la, "loop-deletion");
        if pto_loop_interchange { pb_add(la, "loop-interchange"); }
        pb_end_loop_adaptor(la);
    }
    pb_add(fa, "loop-distribute");
    pb_add(fa, "inject-tli-mappings");
    pb_add_vector_passes(fa, level);
    pb_add(fa, "loop-sink");
    pb_add(fa, "instsimplify");
    pb_add(fa, "div-rem-pairs");
    if flag_bool("enable-mergeicmps", true) { pb_add(fa, "mergeicmps"); }
    pb_add(fa, "expand-memcmp");
    pb_tailcallelim(fa);
    var o = pb_scfg_range();
    o.arith = true; o.spec_unpred = true; o.hoist_ldst = true;
    pb_add(fa, pb_simplifycfg(o));
    if !pb_is_lto_pre_link() { pb_add(mpm, "alloc-token"); }
    pb_add(mpm, "globaldce");
    pb_add(mpm, "constmerge");
    if pto_merge_functions { pb_add(mpm, "mergefunc"); }
    if pto_call_graph_profile && !pb_is_lto_pre_link() { pb_add(mpm, "cg-profile"); }
    if !pb_is_lto_pre_link() { pb_add(mpm, "rel-lookup-table-converter"); }
    pb_add(mpm, "lower-comment-string");
}

fn pb_o0_pipeline(mpm: i32) {
    pb_add(mpm, "function(ee-instrument<>)");
    let ai = pb_add(mpm, "always-inline");   // AlwaysInlinerPass(InsertLifetimeIntrinsics = false)
    pnodes[ai].arg = 1;
    if pto_merge_functions { pb_add(mpm, "mergefunc"); }
    // buildCoroWrapper
    let cw = pb_link(mpm, new_pnode(PK_CORO_COND, 0, 0, true, intern("coro-cond")));
    pb_add(cw, "coro-early");
    pb_add(cw, "cgscc(coro-split)");
    pb_add(cw, "coro-cleanup");
    pb_add(cw, "globaldce");
    if !pb_is_lto_pre_link() { pb_add(mpm, "alloc-token"); }
    pb_add(mpm, "lower-comment-string");
    if pb_is_lto_pre_link() {
        // addRequiredLTOPreLinkPasses
        pb_add(mpm, "canonicalize-aliases");
        pb_add(mpm, "name-anon-globals");
        pb_add(mpm, "assign-guid");
    }
    pb_add(mpm, "function(annotation-remarks)");
}

// `default<On>` / `lto-pre-link<On>` (parseModulePass: the per-module aliases): setupOptionsForPipelineAlias, then
// buildPerModuleDefaultPipeline (buildLTOPreLinkDefaultPipeline: the same with Phase = FullLTOPreLink); the result
// is a nested ModulePassManager (required, not counted).
fn pb_default_pipeline(name: const u8[:]) -> i32 {
    let open = find(name, "<");
    let alias = name[..open];
    let s = name[open + 1..name.len - 1];
    if s == "Os" || s == "Oz" {
        write_stderr(str("LLVM ERROR: The optimization level \"", s, "\" is no longer supported. Use O2 in conjunction with the ",
            if s == "Os" { "optsize" } else { "minsize" }, " attribute instead.\n"));
        exit(1);
    }
    var level: i64 = -1;
    if s == "O0" { level = 0; } else if s == "O1" { level = 1; } else if s == "O2" { level = 2; } else if s == "O3" { level = 3; }
    if level < 0 { perr_pipeline(str("invalid optimization level '", s, "'")); }
    pb_init_pto(level);
    pb_check_cl_opts();
    pb_init_pgo();
    if pb_has_pgo() && (alias == "lto" || level == 0) { pb_unsupported("PGO options with lto<On> or O0 (the LTO / O0 PGO passes)"); }
    pb_phase = PH_NONE;
    if alias == "lto" {
        pb_phase = PH_FULL_POST;
        let lm = new_pnode(PK_MODULE, 0, 0, true, intern("module"));
        pb_lto_pipeline(lm, level);
        pb_phase = PH_NONE;
        return lm;
    }
    if alias == "thinlto" {
        // buildThinLTODefaultPipeline(Level, ImportSummary = nullptr)
        pb_phase = PH_THIN_POST;
        let tm = new_pnode(PK_MODULE, 0, 0, true, intern("module"));
        pb_add(tm, "memprof-remove-attributes");
        if level == 0 {
            pb_add(tm, "drop-type-tests<assume>");
            pb_lto_coro_wrapper(tm);
            pb_add(tm, "alloc-token");
            pb_add(tm, "elim-avail-extern");
            pb_add(tm, "globaldce");
            pb_phase = PH_NONE;
            return tm;
        }
        if flag_given("use-ctx-profile") && flag_str("use-ctx-profile").len > 0 { pb_unsupported("thinlto with -use-ctx-profile (the module inliner pipeline)"); }
        pb_module_simplification(tm, level);
        pb_module_optimization(tm, level);
        pb_add(tm, "function(annotation-remarks)");   // addAnnotationRemarksPass
        pb_phase = PH_NONE;
        return tm;
    }
    if alias == "thinlto-pre-link" {
        // buildThinLTOPreLinkDefaultPipeline
        pb_phase = PH_THIN_PRE;
        let tm = new_pnode(PK_MODULE, 0, 0, true, intern("module"));
        if level == 0 { pb_o0_pipeline(tm); pb_phase = PH_NONE; return tm; }
        pb_add(tm, "annotation2metadata");
        pb_add(tm, "forceattrs");
        if pb_debug_info_for_profiling() { let fa = pb_function_adaptor(tm, false); pb_add(fa, "add-discriminators"); }
        pb_module_simplification(tm, level);
        pb_add(tm, "function(annotation-remarks)");   // addAnnotationRemarksPass
        pb_add(tm, "lower-comment-string");
        pb_add(tm, "canonicalize-aliases");          // addRequiredLTOPreLinkPasses
        pb_add(tm, "name-anon-globals");
        pb_add(tm, "assign-guid");
        pb_phase = PH_NONE;
        return tm;
    }
    if alias == "lto-pre-link" {
        if flag_bool("unified-lto", false) { pb_unsupported("lto-pre-link with -unified-lto (the ThinLTO pre-link pipeline)"); }
        pb_phase = PH_FULL_PRE;
    }
    let mpm = new_pnode(PK_MODULE, 0, 0, true, intern("module"));
    if level == 0 { pb_o0_pipeline(mpm); pb_phase = PH_NONE; return mpm; }
    if pb_phase == PH_NONE { pb_add(mpm, "memprof-remove-attributes"); }
    pb_add(mpm, "annotation2metadata");
    pb_add(mpm, "forceattrs");
    if pb_debug_info_for_profiling() { let fa = pb_function_adaptor(mpm, false); pb_add(fa, "add-discriminators"); }
    pb_module_simplification(mpm, level);
    pb_module_optimization(mpm, level);
    pb_add(mpm, "function(annotation-remarks)");   // addAnnotationRemarksPass
    if pb_is_lto_pre_link() {
        // addRequiredLTOPreLinkPasses
        pb_add(mpm, "canonicalize-aliases");
        pb_add(mpm, "name-anon-globals");
        pb_add(mpm, "assign-guid");
    }
    pb_phase = PH_NONE;
    return mpm;
}

// buildLTODefaultPipeline(Level, ExportSummary = nullptr): `lto<On>`. Phase FullLTOPostLink.
fn pb_lto_pipeline(mpm: i32, level: i64) {
    pb_add(mpm, "memprof-remove-attributes");   // no ExportSummary
    pb_add(mpm, "cross-dso-cfi");
    if level == 0 {
        pb_add(mpm, "wholeprogramdevirt");
        pb_add(mpm, "lowertypetests");
        pb_add(mpm, "drop-type-tests<assume>");
        pb_lto_coro_wrapper(mpm);
        pb_add(mpm, "alloc-token");
        pb_add(mpm, "function(annotation-remarks)");
        return;
    }
    pb_add(mpm, "openmp-opt");
    pb_add(mpm, "globaldce<vfe-linkage-unit-visibility>");   // GlobalDCEPass(InLTOPostLink = true)
    pb_add(mpm, "inferattrs");
    if level >= 2 {
        let fa = pb_function_adaptor(mpm, pto_eager_inv);
        pb_add(fa, "callsite-splitting");
        let icp = pb_add(mpm, "pgo-icall-prom");   // PGOIndirectCallPromotion(InLTO = true, SamplePGO = false)
        pnodes[icp].arg = 1;
        pb_add(mpm, "cgscc(function-attrs,argpromotion,function(sroa<modify-cfg>))");
        pb_add(mpm, "ipsccp");                     // IPSCCPOptions(AllowFuncSpec = true)
        pb_add(mpm, "called-value-propagation");
    }
    pb_add(mpm, "rpo-function-attrs");
    pb_add(mpm, "globalsplit");
    pb_add(mpm, "wholeprogramdevirt");
    pb_add(mpm, "norecurse-lto-inference");
    if level == 1 {
        pb_add(mpm, "lowertypetests");
        pb_add(mpm, "drop-type-tests<assume>");
        pb_lto_coro_wrapper(mpm);
        pb_add(mpm, "alloc-token");
        pb_add(mpm, "function(annotation-remarks)");
        return;
    }
    pb_add(mpm, "coro-early");
    pb_add(mpm, "globalopt");
    pb_add(mpm, "function(mem2reg)");
    pb_add(mpm, "constmerge");
    pb_add(mpm, "deadargelim");
    {
        let fa = pb_function_adaptor(mpm, pto_eager_inv);
        pb_add(fa, PB_INSTCOMBINE);
        if level >= 2 { pb_add(fa, "aggressive-instcombine"); }
    }
    pb_add(mpm, "expand-variadics");                // ExpandVariadicsPass(ExpandVariadicsMode::Optimize)
    {
        // ModuleInlinerWrapperPass(getInlineParamsFromOptLevel(Level), MandatoryFirst = true,
        // InlineContext{FullLTOPostLink, CGSCCInliner}), MaxDevirtIterations = 0: no devirt repeater, no module
        // passes before the CGSCC adaptor, an empty AfterCGMPM
        let w = pb_link(mpm, new_pnode(PK_MODULE, 0, (level + 1) as i32, false, intern("inliner-ml-advisor-release")));
        let ad = pb_link(w, new_pnode(PK_CGSCC, 0, 0, true, intern("cgscc")));
        pb_add(ad, "inline<only-mandatory>");
        pb_add(ad, "inline");
        pb_link(w, new_pnode(PK_MODULE, 0, 0, true, intern("module")));
    }
    pb_add(mpm, "globalopt");
    pb_add(mpm, "openmp-opt");
    pb_add(mpm, "globaldce<vfe-linkage-unit-visibility>");
    let lcg_node = pb_add(mpm, "cgscc(argpromotion,coro-split,coro-annotation-elide)");
    if level != 0 { pb_mark_coro_split_optimize(lcg_node); }
    {
        let fa = pb_function_adaptor(mpm, pto_eager_inv);
        pb_add(fa, PB_INSTCOMBINE);
        if flag_bool("enable-constraint-elimination", true) { pb_add(fa, "constraint-elimination"); }
        pb_add(fa, "jump-threading");
        pb_add(fa, "sroa<modify-cfg>");
        pb_tailcallelim(fa);
    }
    pb_add(mpm, "cgscc(function-attrs)");
    if flag_bool("enable-global-analyses", true) {
        pb_add(mpm, "require<globals-aa>");
        pb_add(mpm, "function(invalidate<aa>)");
    }
    // the CGSCC OpenMPOpt adaptor goes in before the MainFPM adaptor
    pb_add(mpm, "cgscc(openmp-opt-cgscc)");
    {
        let fa = pb_function_adaptor(mpm, pto_eager_inv);
        let lp = pb_loop_adaptor(fa, true);
        pb_add(lp, pb_licm(true));
        pb_end_loop_adaptor(lp);
        pb_add(fa, "gvn<>");
        pb_add(fa, "memcpyopt");
        pb_add(fa, "dse");
        pb_add(fa, "move-auto-init");
        pb_add(fa, "mldst-motion<no-split-footer-bb>");
        let la = pb_loop_adaptor(fa, false);
        pb_add(la, "indvars");
        pb_add(la, "loop-deletion");
        pb_loop_unroll_full(la, level);
        pb_end_loop_adaptor(la);
        pb_add(fa, "loop-distribute");
        pb_add_vector_passes(fa, level);
        pb_add(fa, "jump-threading");
    }
    pb_add(mpm, "lowertypetests");
    pb_add(mpm, "drop-type-tests<assume>");
    {
        let fa = pb_function_adaptor(mpm, false);
        pb_add(fa, "loop-sink");
        pb_add(fa, "div-rem-pairs");
        if flag_bool("enable-mergeicmps", true) { pb_add(fa, "mergeicmps"); }
        pb_add(fa, "expand-memcmp");
        var o = pb_scfg_range();
        o.arith = true; o.hoist = true; o.spec_unpred = true;
        pb_add(fa, pb_simplifycfg(o));
    }
    pb_add(mpm, "elim-avail-extern");
    pb_add(mpm, "globaldce<vfe-linkage-unit-visibility>");
    if pto_merge_functions { pb_add(mpm, "mergefunc"); }
    pb_add(mpm, "rel-lookup-table-converter");
    if pto_call_graph_profile { pb_add(mpm, "cg-profile"); }   // CGProfilePass(InLTOPostLink = true): only the VP symtab differs
    pb_add(mpm, "coro-cleanup");
    pb_add(mpm, "alloc-token");
    pb_add(mpm, "function(annotation-remarks)");
}

// CoroSplitPass(Level != O0) inside a pipeline text: OptimizeFrame on the coro-split nodes under n
recursive fn pb_mark_coro_split_optimize(n: i32) {
    if pnodes[n].kind == PK_PASS && pnodes[n].pass as i64 == MP_CORO_SPLIT { pnodes[n].arg = 1; }
    var c = pnodes[n].first;
    while c >= 0 { pb_mark_coro_split_optimize(c); c = pnodes[c].next; }
}

// buildCoroWrapper(FullLTOPostLink)
fn pb_lto_coro_wrapper(mpm: i32) {
    let cw = pb_link(mpm, new_pnode(PK_CORO_COND, 0, 0, true, intern("coro-cond")));
    pb_add(cw, "coro-early");
    pb_add(cw, "cgscc(coro-split)");
    pb_add(cw, "coro-cleanup");
    pb_add(cw, "globaldce");
}

// ---------------------------------------------------------------------------------------------
// -goose-print-pipeline: the pipeline in the format of `opt -print-pipeline-passes` (exact for pipelines built
// here, whose leaf names are LLVM's printed names; the -passes text otherwise).

recursive fn pb_print_children(n: i32, out: u8[>..]&, skip_last: bool) {
    var c = pnodes[n].first;
    var first = true;
    while c >= 0 {
        if skip_last && pnodes[c].next < 0 { break; }
        // an extension-point callback element added no pass
        if pnodes[c].kind != PK_PASS && pnodes[c].pass == -2 { c = pnodes[c].next; continue; }
        if !first { out.push(','); }
        first = false;
        pb_print_node(c, out);
        c = pnodes[c].next;
    }
}
recursive fn pb_print_node(n: i32, out: u8[>..]&) {
    let k = pnodes[n].kind as i64;
    let name = sbytes(pnodes[n].name);
    if k == PK_MODULE || k == PK_CGSCC_PM {
        // ModuleInlinerWrapperPass::printPipeline: its module passes and the CGSCC adaptor, not the late passes
        pb_print_children(n, out, k == PK_MODULE && !pnodes[n].required);
        return;
    }
    if k == PK_EXTRA { out.append("extra-simple-loop-unswitch-passes"); return; }
    if k == PK_PASS {
        // DropUnnecessaryAssumesPass::printPipeline does not print DropDereferenceable
        if name == "drop-unnecessary-assumes<drop-deref>" { out.append("drop-unnecessary-assumes"); }
        else { out.append(name); }
        return;
    }
    out.append(name);
    out.push('(');
    pb_print_children(n, out, false);
    out.push(')');
}
fn pb_print_pipeline(root: i32) {
    var out: u8[>..] = [];
    pb_print_node(root, out);
    out.append(",verify\n");
    write_stdout(out);
}
