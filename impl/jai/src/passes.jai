// Pass infrastructure: textual pipelines, the pass registry, pass and analysis managers, opt's command line.
// Ported from llvm/lib/Passes/PassBuilder.cpp (parsePipelineText, parsePassPipeline, parseModulePass,
// parseFunctionPass, the auto-wrapping of a pipeline whose first pass isn't a module pass), llvm/include/llvm/IR/
// PassManager.h (PreservedAnalyses, ModuleToFunctionPassAdaptor: declarations are skipped, analyses invalidated per
// function), llvm/lib/Passes/StandardInstrumentations.cpp (OptNoneInstrumentation, OptPassGateInstrumentation) and
// llvm/lib/IR/OptBisect.cpp (-opt-bisect-limit).
//
// No OOP: a parsed pipeline is a flat array of Pass_Node rows (a tree through first_child/next), every pass is a
// Pass_Kind enum value, and running a pass is a `switch` in run_function_pass (see DESIGN.md "Pass infrastructure"
// and "How to add a pass").

// ---------------------------------------------------------------- analyses

Analysis_Kind :: enum u8 { DOMTREE; POSTDOMTREE; DEMANDED_BITS; ASSUMPTIONS; MEMORYSSA; LOOPS; CYCLES; SCEV; LVI; BPI; BFI; LAST_RUN_TRACKING; EPHEMERAL_VALUES; SHOULD_NOT_RUN; AA; }
ANALYSIS_NAMES :: string.["domtree", "postdomtree", "demanded-bits", "assumptions", "memoryssa", "loops", "cycles", "scalar-evolution", "lazy-value-info", "branch-prob", "block-freq", "last-run-tracking", "ephemerals", "should-not-run-function-passes", "aa"];

// PreservedAnalyses. `cfg` = preserveSet<CFGAnalyses>().
Preserved :: struct {
    all: bool;
    cfg: bool;
    mask: u32;
    all_fn: bool;    // preserveSet<AllAnalysesOn<Function>>
    all_scc: bool;   // preserveSet<AllAnalysesOn<LazyCallGraph::SCC>>
    lcg: bool;       // preserve<LazyCallGraphAnalysis>
    abandon_globals_aa: bool;   // PA.abandon<GlobalsAA>() (sanitizers)
    abandon_aa: bool;   // PA.abandon<AAManager>() (invalidate<aa>): the only way to drop a stateless AAManager result
    // preserve<FunctionAnalysisManagerModuleProxy>(): a module pass that returns it gets its function analyses
    // invalidated per function with its PA; one that doesn't clears every function's results (InnerAM->clear(),
    // the AssumptionCache included). The function and CGSCC adaptors, GlobalOpt, IPSCCP and
    // PGOInstrumentationGenCreateVar set it.
    fam_proxy: bool;
}
PRESERVE_ALL :: Preserved.{all = true};
PRESERVE_NONE :: Preserved.{};
preserve :: (pa: *Preserved, k: Analysis_Kind) { pa.mask |= (cast(u32) 1) << cast(u32) k; }
preserved_cfg :: () -> Preserved { pa: Preserved; pa.cfg = true; return pa; }
is_preserved :: (pa: Preserved, k: Analysis_Kind) -> bool { return pa.all || (pa.mask & ((cast(u32) 1) << cast(u32) k)) != 0; }

// Whether a cached result survives (Result::invalidate). DominatorTree/PostDominatorTree are CFG analyses.
analysis_survives :: (k: Analysis_Kind, pa: Preserved) -> bool {
    // AAResults::invalidate: PA.getChecker<AAManager>().preservedWhenStateless(), i.e. kept unless abandoned (its
    // dependencies are checked in fam_invalidate)
    if k == .AA return pa.all || !pa.abandon_aa;
    if is_preserved(pa, k) return true;
    if pa.all_fn return true;   // every Analysis_Kind is a function analysis
    if k == .DOMTREE || k == .POSTDOMTREE || k == .LOOPS || k == .CYCLES || k == .BPI || k == .BFI return pa.cfg;
    return false;
}

// FunctionAnalysisManager: the cached results of one function (heap-allocated, freed on invalidation).
Fn_Analyses :: struct {
    dt: *Dom_Tree;
    pdt: *Dom_Tree;
    db: *Demanded_Bits;
    ac: *Assumption_Cache;
    mssa: *Memory_SSA;
    li: *Loop_Info;
    ci: *Cycle_Info;
    se: *Scev_State;   // ScalarEvolution (scev_print.jai get_scev)
    lvi: *Lvi;         // LazyValueInfo (lazy_value_info.jai)
    bpi: *Bpi;         // BranchProbabilityInfo (branch_prob.jai)
    bfi: *Bfi;         // BlockFrequencyInfo (block_freq.jai)
    // LastRunTrackingAnalysis (LastRunTrackingAnalysis.cpp): its TrackedPasses map. InstCombine is the only pass that
    // uses it and calls update() without options, so the map is "empty" or "{InstCombine: no check}".
    lrt_instcombine: bool;
    eph: *Eph_Cache;   // EphemeralValuesAnalysis (inline_cost.jai)
    should_not_run: bool;   // ShouldNotRunFunctionPassesAnalysis (an empty result; default invalidate())
    // AAManager (aa.jai aa_results_for): the result's AA list is fixed when it is created (GlobalsAA only if it
    // was cached then: AAManager::getModuleAAResultImpl) and lives until invalidated (fam_invalidate)
    has_aa: bool;
    aa: Aa_Results;
}
fam: Table(Value_Id, Fn_Analyses);

fam_entry :: (f: Value_Id) -> *Fn_Analyses {
    e := table_find_pointer(*fam, f);
    if e return e;
    blank: Fn_Analyses;
    table_set(*fam, f, blank);
    return table_find_pointer(*fam, f);
}

// AM.getResult<DominatorTreeAnalysis>(F)
get_domtree :: (f: Value_Id) -> *Dom_Tree {
    e := fam_entry(f);
    if !e.dt {
        e.dt = dt_new(false);
        dt_recalculate(e.dt, f);
    }
    return e.dt;
}
// AM.getResult<PostDominatorTreeAnalysis>(F)
get_postdomtree :: (f: Value_Id) -> *Dom_Tree {
    e := fam_entry(f);
    if !e.pdt {
        e.pdt = dt_new(true);
        dt_recalculate(e.pdt, f);
    }
    return e.pdt;
}
// AM.getCachedResult<...>(F)
cached_domtree :: (f: Value_Id) -> *Dom_Tree { e := table_find_pointer(*fam, f); if e return e.dt; return null; }
cached_postdomtree :: (f: Value_Id) -> *Dom_Tree { e := table_find_pointer(*fam, f); if e return e.pdt; return null; }
// AM.getResult<DemandedBitsAnalysis>(F) (DemandedBitsAnalysis::run also requests AssumptionAnalysis and DominatorTree)
get_demanded_bits :: (f: Value_Id) -> *Demanded_Bits {
    e := fam_entry(f);
    if !e.db {
        dt := get_domtree(f);
        e = fam_entry(f);
        ac := get_assumption_cache(f);
        e = fam_entry(f);
        e.db = New(Demanded_Bits);
        e.db.fn = f;
        e.db.dt = dt;
        e.db.ac = ac;
    }
    return e.db;
}

// AM.getResult<LoopAnalysis>(F): LoopAnalysis::run gets the DominatorTree and analyzes it
get_loop_info :: (f: Value_Id) -> *Loop_Info {
    e := fam_entry(f);
    if !e.li {
        dt := get_domtree(f);
        li := li_new(f);
        li_analyze(li, dt);
        e = fam_entry(f);
        e.li = li;
    }
    return e.li;
}
cached_loop_info :: (f: Value_Id) -> *Loop_Info { e := table_find_pointer(*fam, f); if e return e.li; return null; }
// AM.getResult<CycleAnalysis>(F)
get_cycle_info :: (f: Value_Id) -> *Cycle_Info {
    e := fam_entry(f);
    if !e.ci e.ci = ci_compute(f);
    return e.ci;
}
cached_cycle_info :: (f: Value_Id) -> *Cycle_Info { e := table_find_pointer(*fam, f); if e return e.ci; return null; }

// AM.getResult<AssumptionAnalysis>(F)
get_assumption_cache :: (f: Value_Id) -> *Assumption_Cache {
    e := fam_entry(f);
    if !e.ac {
        // AssumptionAnalysis::run asks for the function's TTI (which creates its subtarget)
        if tti_is_x86_triple(ir.triple) tti_get(f);
        e.ac = ac_build(f);
    }
    return e.ac;
}
// AM.getResult<LazyValueAnalysis>(F) (LazyValueAnalysis::run requests the AssumptionCache)
get_lvi :: (f: Value_Id) -> *Lvi {
    e := fam_entry(f);
    if !e.lvi {
        ac := get_assumption_cache(f);
        e = fam_entry(f);
        e.lvi = lvi_new(f, ac);
    }
    return e.lvi;
}
// AM.getResult<BranchProbabilityAnalysis>(F): LoopAnalysis, TargetLibraryAnalysis, DominatorTree, PostDominatorTree
get_bpi :: (f: Value_Id) -> *Bpi {
    e := fam_entry(f);
    if !e.bpi {
        li := get_loop_info(f);
        dt := get_domtree(f);
        pdt := get_postdomtree(f);
        b := bpi_calculate(f, li, dt, pdt);
        e = fam_entry(f);
        e.bpi = b;
    }
    return e.bpi;
}
cached_bpi :: (f: Value_Id) -> *Bpi { e := table_find_pointer(*fam, f); if e return e.bpi; return null; }
// AM.getResult<BlockFrequencyAnalysis>(F): BranchProbabilityAnalysis, LoopAnalysis
get_bfi :: (f: Value_Id) -> *Bfi {
    e := fam_entry(f);
    if !e.bfi {
        bpi := get_bpi(f);
        li := get_loop_info(f);
        b := bfi_calculate(f, bpi, li);
        e = fam_entry(f);
        e.bfi = b;
    }
    return e.bfi;
}
cached_bfi :: (f: Value_Id) -> *Bfi { e := table_find_pointer(*fam, f); if e return e.bfi; return null; }
cached_lvi :: (f: Value_Id) -> *Lvi { e := table_find_pointer(*fam, f); if e return e.lvi; return null; }
cached_assumption_cache :: (f: Value_Id) -> *Assumption_Cache { e := table_find_pointer(*fam, f); if e return e.ac; return null; }

dt_new :: (post: bool) -> *Dom_Tree {
    dt := New(Dom_Tree);
    dt.post = post;
    return dt;
}
dt_free :: (dt: *Dom_Tree) {
    array_free(dt.nodes); array_free(dt.roots); deinit(*dt.node_of); array_free(dt.node_dense);
    free(dt);
}

// AnalysisManager::invalidate(F, PA): every cached result's invalidate(), with the Invalidator dependencies.
// Ported from llvm/include/llvm/IR/PassManagerImpl.h and each analysis's Result::invalidate; see
// knowledge/llvm/analysis-manager.md.
fam_invalidate :: (f: Value_Id, pa: Preserved) {
    e := table_find_pointer(*fam, f);
    if !e return;
    if e.dt && !analysis_survives(.DOMTREE, pa) { dt_free(e.dt); e.dt = null; }
    if e.pdt && !analysis_survives(.POSTDOMTREE, pa) { dt_free(e.pdt); e.pdt = null; }
    if e.db && !analysis_survives(.DEMANDED_BITS, pa) { db_free(e.db); e.db = null; }
    // AssumptionCache::invalidate returns false: the cache stays (only fam_clear drops it), kept current by
    // registerAssumption and its value handles (ac_note_rauw; erased assumes are null handles = DEAD rows)
    if e.li && !analysis_survives(.LOOPS, pa) { li_free(e.li); e.li = null; }
    if e.ci && !analysis_survives(.CYCLES, pa) { ci_free(e.ci); e.ci = null; }
    // a DemandedBits result points at the DominatorTree it was built with
    if e.db && !e.dt { db_free(e.db); e.db = null; }
    // ScalarEvolution::invalidate: not preserved, or AssumptionCache (never) / DominatorTree / LoopInfo invalidated
    if e.se && (!analysis_survives(.SCEV, pa) || !e.dt || !e.li) { scev_free(e.se); e.se = null; }
    // AAResults::invalidate: abandoned, or one of its AAs' dependencies invalidated: BasicAA (BasicAAResult::invalidate:
    // the AssumptionCache, never, and the DominatorTree) and SCEVAA (ScalarEvolution); TBAA, ScopedNoAlias,
    // GlobalsAA (a module analysis: its outer invalidation is in mam_invalidate) are stateless
    if e.has_aa && (!analysis_survives(.AA, pa) || (e.aa.dt && !e.dt) || (e.aa.se && !e.se)) { e.has_aa = false; e.aa = .{}; }
    // LazyValueInfo::invalidate: only when not preserved
    if e.lvi && !analysis_survives(.LVI, pa) { lvi_free(e.lvi); e.lvi = null; }
    // LastRunTrackingInfo has the default invalidate(): kept only when preserved (or all preserved)
    if e.lrt_instcombine && !analysis_survives(.LAST_RUN_TRACKING, pa) e.lrt_instcombine = false;
    if e.bpi && !analysis_survives(.BPI, pa) { bpi_free(e.bpi); e.bpi = null; }
    if e.eph && !analysis_survives(.EPHEMERAL_VALUES, pa) { deinit(*e.eph.set); free(e.eph); e.eph = null; }
    if e.bfi && !analysis_survives(.BFI, pa) { bfi_free(e.bfi); e.bfi = null; }
    if e.should_not_run && !analysis_survives(.SHOULD_NOT_RUN, pa) e.should_not_run = false;
    // MemorySSAAnalysis::Result::invalidate: not preserved, or AAManager or DominatorTree invalidated
    if e.mssa && (!analysis_survives(.MEMORYSSA, pa) || !e.dt || !e.has_aa) { mssa_free(e.mssa); e.mssa = null; }
}
// FAM.clear(F): every result of F goes, the AssumptionCache included (a deleted or replaced function). The results
// are not freed: the pass that deletes the function may still hold them.
fam_clear :: (f: Value_Id) {
    table_remove(*fam, f);
}
// InnerAM->clear() (FunctionAnalysisManagerModuleProxy not preserved by a module pass): every function's results
fam_clear_all :: () {
    for * e, f: fam {
        none: Preserved;
        none.abandon_aa = true;
        fam_invalidate(f, none);
        if e.ac ac_free(e.ac);
    }
    deinit(*fam);
    fam = .{};
}
fam_require :: (f: Value_Id, k: Analysis_Kind) {
    if k == {
        case .DOMTREE; get_domtree(f);
        case .POSTDOMTREE; get_postdomtree(f);
        case .DEMANDED_BITS; get_demanded_bits(f);
        case .ASSUMPTIONS; get_assumption_cache(f);
        case .MEMORYSSA; get_memoryssa(f);
        case .LOOPS; get_loop_info(f);
        case .CYCLES; get_cycle_info(f);
        case .SCEV; get_scev(f);
        case .LVI; get_lvi(f);
        case .BPI; get_bpi(f);
        case .BFI; get_bfi(f);
        case .LAST_RUN_TRACKING;   // an empty LastRunTrackingInfo: nothing to compute
        case .EPHEMERAL_VALUES; get_eph_cache(f);
        case .SHOULD_NOT_RUN; fam_entry(f).should_not_run = true;
        case .AA; aa_results_for(f);
    }
}
fam_invalidate_one :: (f: Value_Id, k: Analysis_Kind) {
    pa := PRESERVE_ALL; pa.all = false;
    pa.mask = ~((cast(u32) 1) << cast(u32) k);
    if k == .AA pa.abandon_aa = true;
    fam_invalidate(f, pa);
}

// ---------------------------------------------------------------- the registry

Pass_Level :: enum u8 { MODULE; FUNCTION; LOOP; CGSCC; }

Pass_Kind :: enum u16 {
    // registry_gaps.jai (GAP_PASS_TABLE; Pass_Info.gap selects the pass), no-op-loopnest
    GAP_MODULE; GAP_FUNCTION; GAP_LOOP; GAP_CGSCC; NO_OP_LOOPNEST;
    // structure
    MODULE_PM; FUNCTION_ADAPTOR; LOOP_ADAPTOR; LOOP_PM;
    // analysis utilities (required: they run on optnone functions and don't count for -opt-bisect-limit)
    REQUIRE; INVALIDATE; PRINT_DOMTREE; PRINT_POSTDOMTREE; PRINT_DEMANDED_BITS; NO_OP_FUNCTION; NO_OP_MODULE;
    VERIFY_MODULE; VERIFY_FUNCTION; REQUIRE_VERIFY;   // VerifierPass, RequireAnalysisPass<VerifierAnalysis> (verifier.jai)
   
    // transforms
    DCE; ADCE; BDCE; BREAK_CRIT_EDGES; MEM2REG; INSTSIMPLIFY; SROA; INSTCOMBINE;
    // alias analysis (aa.jai)
    AA_EVAL; REQUIRE_GLOBALS_AA; PRINT_MEMORYSSA; PRINT_MEMORYSSA_NO_OPT; PRINT_MEMORYSSA_WALKER; VERIFY_MEMORYSSA;
    // loops (loop_info.jai, cycle_info.jai)
    PRINT_LOOPS; PRINT_CYCLES; LOOP_SIMPLIFY; LCSSA;
    // loop passes (loop_pm.jai)
    NO_OP_LOOP; LOOP_ROTATE; LICM; LNICM; INDVARS; LOOP_DELETION; LOOP_INSTSIMPLIFY; LOOP_SIMPLIFYCFG; LOOP_IDIOM; LOOP_REDUCE; CANON_FREEZE; LOOP_TERM_FOLD;
    // ScalarEvolution (scev_print.jai)
    PRINT_SCEV; VERIFY_SCEV; PRINT_LOOPNEST; PRINT_IV_USERS; REQUIRE_IV_USERS; PRINT_ACCESS_INFO; LOOP_LOAD_ELIM; LOOP_DISTRIBUTE;
    // TargetTransformInfo (tti.jai)
    PRINT_COST_MODEL;
    // SimplifyCFG (pass_simplifycfg*.jai)
    SIMPLIFYCFG;
    // InferFunctionAttrs (pass_inferattrs.jai)
    INFERATTRS;
    // Debugify (pass_debugify.jai)
    DEBUGIFY; CHECK_DEBUGIFY; REDUNDANT_DBG_INST_ELIM; DECLARE_TO_ASSIGN;
    // GVN (pass_gvn.jai)
    GVN;
    // NewGVN (pass_newgvn.jai), GVNSink (pass_gvn_sink.jai), GVNHoist (pass_gvn_hoist.jai)
    NEWGVN; GVN_SINK; GVN_HOIST;
    // DeadStoreElimination (pass_dse.jai), MemCpyOpt (pass_memcpyopt.jai)
    DSE; MEMCPYOPT;
    // LazyValueInfo (lazy_value_info.jai), CorrelatedValuePropagation (pass_cvp.jai), JumpThreading (pass_jump_threading.jai)
    PRINT_LVI; CVP; JUMP_THREADING;
    // BranchProbabilityInfo (branch_prob.jai), BlockFrequencyInfo (block_freq.jai)
    PRINT_BPI; PRINT_BFI;
    // analysis_printers_misc.jai
    PRINT_ASSUMPTIONS; PRINT_CALLGRAPH_SCCS; PRINT_PHI_VALUES; PRINT_MEM_DEREFS; PRINT_MUST_EXECUTE; PRINT_MUST_BE_EXECUTED_CONTEXTS;
    // pass_make_guards_explicit.jai
    MAKE_GUARDS_EXPLICIT;
    // L1.extra loop passes (pass_irce.jai, ...)
    IRCE;
    // L1.extra.cfg-structurize / scalarizer / lower-matrix / utility / analysis-misc (jai_extras_b)
    LOWER_SWITCH; UNIFY_LOOP_EXITS; FIX_IRREDUCIBLE; STRUCTURIZECFG; PRINT_REGIONS; SCALARIZER; SCALARIZE_MASKED_MEM_INTRIN_OPT; LOWER_MATRIX_INTRINSICS;
    // guards (guard_utils.jai, pass_loop_predication.jai, pass_guard_widening.jai)
    LOWER_GUARD_INTRINSIC; LOWER_WIDENABLE_CONDITION; GUARD_WIDENING; GUARD_WIDENING_LOOP; LOOP_PREDICATION;
    // pass_loop_flatten.jai, pass_loop_fuse.jai
    LOOP_FLATTEN; LOOP_FUSE;
    // pass_loop_versioning.jai, ...
    LOOP_VERSIONING; LOOP_BOUND_SPLIT; LOOP_VERSIONING_LICM; HARDWARE_LOOPS; LOOP_UNROLL_AND_JAM;
    // L1.extra.load-store-vectorizer / codegen-ir-misc / sandbox-vectorizer (jai_extras_d)
    // strength reduction (pass_nary_reassociate.jai, pass_separate_const_offset.jai, pass_slsr.jai)
    NARY_REASSOCIATE; SEPARATE_CONST_OFFSET; SLSR;
    INSTNAMER; STRIP_CONVERGENCE_INTRINSICS; REG2MEM; STRIP_SYMBOLS; STRIP_NONDEBUG; STRIP_DEAD_CG_PROFILE; METARENAMER; LOWER_GLOBAL_DTORS; LOWER_IFUNC;
    FATLTO_CLEANUP; HIPSTDPAR_INTERPOSE_ALLOC; HIPSTDPAR_MATH_FIXUP; NORMALIZE; STRIP_DEAD_DEBUG_INFO; STRIP_NONLINETABLE_DEBUGINFO; STRIP_DEBUG_DECLARE;
    PRINT_HASH_RECOGNIZE; PRINT_STRUCTURAL_HASH; PRINT_PROFILE_SUMMARY; PRINT_STACK_SAFETY_LOCAL; PRINT_STACK_SAFETY; LINT; PRINT_STACK_LIFETIME; PRINT_FUNC_PROPERTIES; PRINT_IR2VEC; PRINT_IR2VEC_VOCAB; CTX_PROF_FLATTEN;
    LOAD_STORE_VECTORIZER; LOWER_ATOMIC; LOWER_INVOKE; INDIRECTBR_EXPAND; INTERLEAVED_ACCESS; INFER_ADDRESS_SPACES; GLOBAL_MERGE; EXPAND_IR_INSTS; SANDBOX_VECTORIZER;
    // Reassociate (pass_reassociate.jai)
    REASSOCIATE;
    // ConstraintElimination (pass_constraint_elimination.jai)
    CONSTRAINT_ELIMINATION;
    // AggressiveInstCombine (pass_aggressive_instcombine.jai, aic_trunc.jai)
    AGGRESSIVE_INSTCOMBINE;
    // VectorCombine (pass_vector_combine.jai)
    VECTOR_COMBINE;
    // SLPVectorizer (slp_*.jai)
    SLP_VECTORIZER;
    // LoopUnroll (pass_loop_unroll.jai)
    LOOP_UNROLL; LOOP_UNROLL_FULL;
    // LoopVectorize (lv_pass.jai)
    LOOP_VECTORIZE;
    // SimpleLoopUnswitch (pass_simple_loop_unswitch.jai)
    SIMPLE_LOOP_UNSWITCH;
    // CGSCC pass manager (cgscc_pm.jai), LazyCallGraph (lazy_call_graph.jai)
    CGSCC_ADAPTOR; CGSCC_PM; CGSCC_FN_ADAPTOR; DEVIRT; NO_OP_CGSCC; PRINT_LCG; REQUIRE_LCG; INVALIDATE_LCG;
    // FunctionAttrs (pass_function_attrs.jai)
    FUNCTION_ATTRS; RPO_FUNCTION_ATTRS; NORECURSE_LTO_INFERENCE; ATTRIBUTOR_LIGHT; ATTRIBUTOR_LIGHT_CGSCC; ATTRIBUTOR; ATTRIBUTOR_CGSCC; PARTIAL_INLINER;
    // pass_hot_cold_split.jai, pass_loop_extract.jai
    HOT_COLD_SPLIT; LOOP_EXTRACT; EXTRACT_BLOCKS; PRINT_IR_SIMILARITY; IR_OUTLINER;
    // Inliner (pass_inliner.jai), AlwaysInliner (pass_always_inliner.jai)
    INLINE; ALWAYS_INLINE; MODULE_INLINE; INLINER_WRAPPER;
    // ProfileSummaryAnalysis (require<profile-summary>)
    REQUIRE_PROFILE_SUMMARY; REQUIRE_LIBCALL_LOWERING_INFO;
    // IPO: GlobalOpt, GlobalDCE, ConstantMerge, StripDeadPrototypes, EliminateAvailableExternally, Internalize,
    // DeadArgumentElimination, ArgumentPromotion (pass_global_opt.jai, pass_global_dce.jai, ...)
    GLOBAL_OPT; GLOBAL_DCE; CONSTANT_MERGE; STRIP_DEAD_PROTOTYPES; ELIM_AVAIL_EXTERN; INTERNALIZE; DEAD_ARG_ELIM; ARG_PROMOTION; ASSIGN_GUID;
    // L1.scalar-misc (pass_lower_expect.jai, ...; options in scalar_misc_cl.jai)
    // the profile family (pass_add_discriminators.jai, profile_cl.jai, ...)
    ADD_DISCRIMINATORS; MEMPROF; MEMPROF_MODULE; INSTRPROF; PGO_INSTR_GEN; PGO_INSTR_USE; MEMPROF_USE; CTX_INSTR_GEN; CTX_INSTR_LOWER; NOINLINE_NONPREVAILING; PGO_INSTR_GEN_CREATE_VAR; SAMPLE_PROFILE; PSEUDO_PROBE; PSEUDO_PROBE_UPDATE; PROF_INJECT; PROF_VERIFY; PGO_MEMOP_OPT;
    LOWER_EXPECT; LOWER_CONSTANT_INTRINSICS; INFER_ALIGNMENT; DIV_REM_PAIRS; FLOAT2INT; SINK; TAILCALLELIM; MLDST_MOTION; SPECULATIVE_EXECUTION; CALLSITE_SPLITTING;
    // the rest of the -O2 pipeline's small passes (pass_coroutines.jai, pass_openmp_opt.jai, pass_remark_only.jai, pass_misc_module.jai, ...)
    CORO_EARLY; CORO_CLEANUP; CORO_ELIDE; CORO_SPLIT; CORO_ANNOTATION_ELIDE; OPENMP_OPT; OPENMP_OPT_CGSCC;
    ANNOTATION2METADATA; ANNOTATION_REMARKS; FORCEATTRS; MEMPROF_REMOVE_INFO; MEMPROF_CCD; RECOMPUTE_GLOBALSAA; LOWER_COMMENT_STRING;
    INJECT_TLI_MAPPINGS; REPLACE_WITH_VECLIB; EE_INSTRUMENT; REL_LOOKUP_TABLE_CONVERTER; CG_PROFILE; ALLOC_TOKEN; LOOP_SINK; TRANSFORM_WARNING; DROP_UNNECESSARY_ASSUMES; JUMP_TABLE_TO_SWITCH; MOVE_AUTO_INIT; ALIGNMENT_FROM_ASSUMPTIONS; LIBCALLS_SHRINKWRAP; CALLED_VALUE_PROPAGATION;
    // EarlyCSE (pass_early_cse.jai)
    EARLY_CSE;
    // sanitizers (pass_asan.jai, pass_msan.jai, ...)
    ASAN; MSAN; TSAN; TSAN_MODULE; RTSAN; TYSAN; NSAN; SANCOV; SANMD; JMC; HWASAN; WIN_EH_PREPARE; DFSAN; GCOV; INSTRUMENTOR;
    // ObjC ARC (pass_objcarc.jai)
    OBJC_ARC; OBJC_ARC_CONTRACT; OBJC_ARC_EXPAND; PA_EVAL;
    // GC statepoints (pass_rs4gc.jai, pass_place_safepoints.jai)
    REWRITE_STATEPOINTS; PLACE_SAFEPOINTS; VERIFY_SAFEPOINT_IR;
    // hardening (pass_hardening.jai, pass_stack_protector.jai, pass_safe_stack.jai)
    KCFI; LOWER_ALLOW_CHECK; BOUNDS_CHECKING; STACK_PROTECTOR; SAFE_STACK;
    // SCCP, IPSCCP (pass_sccp.jai)
    SCCP; IPSCCP; PRINT_PREDICATE_INFO;
    // MergeICmps (pass_mergeicmps.jai), DFAJumpThreading (pass_dfa_jump_threading.jai)
    MERGEICMPS; DFA_JUMP_THREADING;
    // codegen IR passes (codegen_pipeline.jai, cg_*.jai, cgp_*.jai): also llc's pipeline
    CODEGENPREPARE; EXPAND_REDUCTIONS; UNREACHABLEBLOCKELIM; PRE_ISEL_INTRINSIC_LOWERING; ATOMIC_EXPAND_OPT; CONSTHOIST; PARTIALLY_INLINE_LIBCALLS;
    // the default pipelines (pass_builder_pipelines.jai): ModuleInlinerWrapperPass, ExtraLoopPassManager,
    // CoroConditionalWrapper; LoopInterchange (pass_loop_interchange.jai), ExpandMemCmp (pass_expand_memcmp.jai),
    // ControlHeightReduction (pass_chr.jai)
    INLINER_WRAPPER_PM; EXTRA_LOOP_UNSWITCH; CORO_COND; LOOP_INTERCHANGE; EXPAND_MEMCMP; CHR;
    // DependenceAnalysis (dependence_analysis.jai), Delinearization and SCEVDivision (delinearization.jai)
    PRINT_DA; PRINT_DELINEARIZATION; PRINT_LOOP_CACHE_COST; PRINT_SCEV_DIVISION;
    // the LTO pipelines' module passes (pass_lto_misc.jai), MergeFunctions (pass_merge_functions.jai)
    CROSS_DSO_CFI; GLOBAL_SPLIT; WHOLE_PROGRAM_DEVIRT; LOWER_TYPE_TESTS; DROP_TYPE_TESTS; SIMPLIFY_TYPE_TESTS;
    EXPAND_VARIADICS; PGO_ICALL_PROM; CANONICALIZE_ALIASES; NAME_ANON_GLOBALS; MERGE_FUNCTIONS; PGO_FORCE_FUNCTION_ATTRS;
}

Pass_Info :: struct {
    name: string;
    level: Pass_Level;
    kind: Pass_Kind;
    required: bool;
    analysis: Analysis_Kind;   // REQUIRE / INVALIDATE
}

// Add a row here (and a case in run_function_pass) to register a pass. Names are the PassRegistry.def names.
PASS_TABLE :: Pass_Info.[
    .{"no-op-module", .MODULE, .NO_OP_MODULE, false, .DOMTREE},
    .{"no-op-function", .FUNCTION, .NO_OP_FUNCTION, false, .DOMTREE},
    .{"dce", .FUNCTION, .DCE, false, .DOMTREE},
    .{"adce", .FUNCTION, .ADCE, false, .DOMTREE},
    .{"bdce", .FUNCTION, .BDCE, false, .DOMTREE},
    .{"reassociate", .FUNCTION, .REASSOCIATE, false, .DOMTREE},
    .{"constraint-elimination", .FUNCTION, .CONSTRAINT_ELIMINATION, false, .DOMTREE},
    .{"aggressive-instcombine", .FUNCTION, .AGGRESSIVE_INSTCOMBINE, false, .DOMTREE},
    .{"vector-combine", .FUNCTION, .VECTOR_COMBINE, false, .DOMTREE},
    .{"slp-vectorizer", .FUNCTION, .SLP_VECTORIZER, false, .DOMTREE},
    .{"break-crit-edges", .FUNCTION, .BREAK_CRIT_EDGES, false, .DOMTREE},
    .{"mem2reg", .FUNCTION, .MEM2REG, false, .DOMTREE},
    .{"sroa", .FUNCTION, .SROA, false, .DOMTREE},
    .{"sroa<preserve-cfg>", .FUNCTION, .SROA, false, .DOMTREE},
    .{"sroa<modify-cfg>", .FUNCTION, .SROA, false, .DOMTREE},
    .{"sroa<aggregate-to-vector>", .FUNCTION, .SROA, false, .DOMTREE},
    .{"sroa<preserve-cfg;aggregate-to-vector>", .FUNCTION, .SROA, false, .DOMTREE},
    .{"sroa<modify-cfg;aggregate-to-vector>", .FUNCTION, .SROA, false, .DOMTREE},
    .{"sroa<aggregate-to-vector;preserve-cfg>", .FUNCTION, .SROA, false, .DOMTREE},
    .{"sroa<aggregate-to-vector;modify-cfg>", .FUNCTION, .SROA, false, .DOMTREE},
    .{"debugify", .MODULE, .DEBUGIFY, false, .DOMTREE},
    .{"check-debugify", .MODULE, .CHECK_DEBUGIFY, false, .DOMTREE},
    .{"redundant-dbg-inst-elim", .FUNCTION, .REDUNDANT_DBG_INST_ELIM, false, .DOMTREE},
    .{"declare-to-assign", .FUNCTION, .DECLARE_TO_ASSIGN, false, .DOMTREE},
    .{"require<verify>", .MODULE, .REQUIRE_VERIFY, true, .DOMTREE},   // VerifierAnalysis: verifies and keeps the result
    .{"instsimplify", .FUNCTION, .INSTSIMPLIFY, false, .DOMTREE},
    .{"gvn", .FUNCTION, .GVN, false, .DOMTREE},   // also gvn<...> (lookup_pass)
    .{"newgvn", .FUNCTION, .NEWGVN, false, .DOMTREE},
    .{"gvn-sink", .FUNCTION, .GVN_SINK, false, .DOMTREE},
    .{"gvn-hoist", .FUNCTION, .GVN_HOIST, false, .DOMTREE},
    .{"early-cse", .FUNCTION, .EARLY_CSE, false, .DOMTREE},
    .{"early-cse<memssa>", .FUNCTION, .EARLY_CSE, false, .DOMTREE},
    .{"early-cse<>", .FUNCTION, .EARLY_CSE, false, .DOMTREE},
    .{"sccp", .FUNCTION, .SCCP, false, .DOMTREE},
    .{"ipsccp", .MODULE, .IPSCCP, false, .DOMTREE},   // also ipsccp<[no-]func-spec>
    .{"print<predicate-info>", .FUNCTION, .PRINT_PREDICATE_INFO, true, .DOMTREE},
    .{"mergeicmps", .FUNCTION, .MERGEICMPS, false, .DOMTREE},
    .{"dfa-jump-threading", .FUNCTION, .DFA_JUMP_THREADING, false, .DOMTREE},
    .{"dse", .FUNCTION, .DSE, false, .DOMTREE},
    .{"memcpyopt", .FUNCTION, .MEMCPYOPT, false, .DOMTREE},
    .{"instcombine", .FUNCTION, .INSTCOMBINE, false, .DOMTREE},
    .{"simplifycfg", .FUNCTION, .SIMPLIFYCFG, false, .DOMTREE},   // also simplifycfg<...> (lookup_pass)   // also instcombine<...> (lookup_pass)
    .{"verify", .FUNCTION, .VERIFY_FUNCTION, true, .DOMTREE},   // FUNCTION_PASS("verify"): VerifierPass::run(Function &)
    .{"verify-module", .MODULE, .VERIFY_MODULE, true, .DOMTREE},   // MODULE_PASS("verify"): parsed by parse_module_pass
    // ModuleSummaryIndexAnalysis: building the summary changes no IR
    .{"require<assumptions>", .FUNCTION, .REQUIRE, true, .ASSUMPTIONS},
    .{"invalidate<assumptions>", .FUNCTION, .INVALIDATE, true, .ASSUMPTIONS},
    .{"print<domtree>", .FUNCTION, .PRINT_DOMTREE, true, .DOMTREE},
    .{"print<postdomtree>", .FUNCTION, .PRINT_POSTDOMTREE, true, .DOMTREE},
    .{"print<demanded-bits>", .FUNCTION, .PRINT_DEMANDED_BITS, true, .DOMTREE},
    .{"print<cost-model>", .FUNCTION, .PRINT_COST_MODEL, true, .DOMTREE},
    .{"require<domtree>", .FUNCTION, .REQUIRE, true, .DOMTREE},
    .{"require<last-run-tracking>", .FUNCTION, .REQUIRE, true, .LAST_RUN_TRACKING},
    .{"invalidate<last-run-tracking>", .FUNCTION, .INVALIDATE, true, .LAST_RUN_TRACKING},
    .{"require<postdomtree>", .FUNCTION, .REQUIRE, true, .POSTDOMTREE},
    .{"require<demanded-bits>", .FUNCTION, .REQUIRE, true, .DEMANDED_BITS},
    .{"invalidate<domtree>", .FUNCTION, .INVALIDATE, true, .DOMTREE},
    .{"invalidate<postdomtree>", .FUNCTION, .INVALIDATE, true, .POSTDOMTREE},
    .{"invalidate<demanded-bits>", .FUNCTION, .INVALIDATE, true, .DEMANDED_BITS},
    .{"aa-eval", .FUNCTION, .AA_EVAL, false, .DOMTREE},
    .{"require<globals-aa>", .MODULE, .REQUIRE_GLOBALS_AA, true, .DOMTREE},
    .{"require<profile-summary>", .MODULE, .REQUIRE_PROFILE_SUMMARY, true, .DOMTREE},
    .{"require<libcall-lowering-info>", .MODULE, .REQUIRE_LIBCALL_LOWERING_INFO, true, .DOMTREE},
    .{"inferattrs", .MODULE, .INFERATTRS, false, .DOMTREE},
    .{"print<memoryssa>", .FUNCTION, .PRINT_MEMORYSSA, true, .DOMTREE},
    .{"print<memoryssa><no-ensure-optimized-uses>", .FUNCTION, .PRINT_MEMORYSSA_NO_OPT, true, .DOMTREE},
    .{"print<memoryssa-walker>", .FUNCTION, .PRINT_MEMORYSSA_WALKER, true, .DOMTREE},
    .{"verify<memoryssa>", .FUNCTION, .VERIFY_MEMORYSSA, true, .MEMORYSSA},
    .{"require<memoryssa>", .FUNCTION, .REQUIRE, true, .MEMORYSSA},
    .{"invalidate<memoryssa>", .FUNCTION, .INVALIDATE, true, .MEMORYSSA},
    .{"print<loops>", .FUNCTION, .PRINT_LOOPS, true, .LOOPS},
    .{"loop-simplify", .FUNCTION, .LOOP_SIMPLIFY, false, .DOMTREE},
    .{"lcssa", .FUNCTION, .LCSSA, false, .DOMTREE},
    .{"no-op-loop", .LOOP, .NO_OP_LOOP, false, .DOMTREE},
    .{"loop-rotate", .LOOP, .LOOP_ROTATE, false, .DOMTREE},
    .{"licm", .LOOP, .LICM, false, .DOMTREE},
    .{"lnicm", .LOOP, .LNICM, false, .DOMTREE},   // a LoopNest pass
    .{"indvars", .LOOP, .INDVARS, false, .DOMTREE},
    .{"loop-reduce", .LOOP, .LOOP_REDUCE, false, .DOMTREE},
    .{"canon-freeze", .LOOP, .CANON_FREEZE, false, .DOMTREE},
    .{"loop-term-fold", .LOOP, .LOOP_TERM_FOLD, false, .DOMTREE},
    .{"loop-deletion", .LOOP, .LOOP_DELETION, false, .DOMTREE},
    .{"loop-instsimplify", .LOOP, .LOOP_INSTSIMPLIFY, false, .DOMTREE},
    .{"loop-simplifycfg", .LOOP, .LOOP_SIMPLIFYCFG, false, .DOMTREE},
    .{"loop-idiom", .LOOP, .LOOP_IDIOM, false, .DOMTREE},
    .{"loop-unroll", .FUNCTION, .LOOP_UNROLL, false, .DOMTREE},   // also loop-unroll<...> (lookup_pass)
    .{"loop-unroll-full", .LOOP, .LOOP_UNROLL_FULL, false, .DOMTREE},
    .{"loop-vectorize", .FUNCTION, .LOOP_VECTORIZE, false, .DOMTREE},   // also loop-vectorize<...> (lookup_pass)
    .{"simple-loop-unswitch", .LOOP, .SIMPLE_LOOP_UNSWITCH, false, .DOMTREE},   // also simple-loop-unswitch<...>
    .{"print<cycles>", .FUNCTION, .PRINT_CYCLES, true, .CYCLES},
    .{"require<loops>", .FUNCTION, .REQUIRE, true, .LOOPS},
    .{"require<cycles>", .FUNCTION, .REQUIRE, true, .CYCLES},
    .{"invalidate<loops>", .FUNCTION, .INVALIDATE, true, .LOOPS},
    .{"invalidate<cycles>", .FUNCTION, .INVALIDATE, true, .CYCLES},
    // LoopVerifierPass / CycleInfoVerifierPass: assertions only in a release build (getResult and nothing else)
    .{"verify<loops>", .FUNCTION, .REQUIRE, true, .LOOPS},
    // DominatorTreeVerifierPass: getResult and an assert(DT.verify())
    .{"verify<domtree>", .FUNCTION, .REQUIRE, true, .DOMTREE},
    // TargetIRAnalysis / TargetLibraryAnalysis: no cached state here
    .{"require<target-ir>", .FUNCTION, .NO_OP_FUNCTION, true, .DOMTREE},
    // AAManager: BasicAA requests the AssumptionCache, DominatorTree and TLI; the result is cached (fam_invalidate)
    .{"require<aa>", .FUNCTION, .REQUIRE, true, .AA},
    // BasicAA alone (BasicAA.cpp BasicAA::run): the same AssumptionCache / DominatorTree / TLI requests, no state
    .{"require<basic-aa>", .FUNCTION, .REQUIRE, true, .DOMTREE},
    // OptimizationRemarkEmitterAnalysis: computes BlockFrequencyInfo only when remarks are enabled
    .{"require<opt-remark-emit>", .FUNCTION, .NO_OP_FUNCTION, true, .DOMTREE},
    .{"require<target-lib-info>", .FUNCTION, .NO_OP_FUNCTION, true, .DOMTREE},
    // PhiValuesAnalysis: no pass or analysis we have consumes it (BasicAA and MemDep stopped using it)
    .{"require<phi-values>", .FUNCTION, .NO_OP_FUNCTION, true, .DOMTREE},
    // MemoryDependenceAnalysis: a lazily filled cache; no pass we have consumes a cached result (GVN requests its own)
    .{"require<memdep>", .FUNCTION, .NO_OP_FUNCTION, true, .DOMTREE},
    .{"verify<cycles>", .FUNCTION, .REQUIRE, true, .CYCLES},
    .{"print<scalar-evolution>", .FUNCTION, .PRINT_SCEV, true, .SCEV},
    .{"print<loopnest>", .LOOP, .PRINT_LOOPNEST, true, .SCEV},
    .{"print<iv-users>", .LOOP, .PRINT_IV_USERS, true, .SCEV},
    .{"require<iv-users>", .LOOP, .REQUIRE_IV_USERS, true, .SCEV},
    .{"print<access-info>", .FUNCTION, .PRINT_ACCESS_INFO, true, .SCEV},
    .{"print<da>", .FUNCTION, .PRINT_DA, true, .SCEV},
    .{"print<da><normalized-results>", .FUNCTION, .PRINT_DA, true, .SCEV},
    .{"require<da>", .FUNCTION, .REQUIRE, true, .SCEV},   // DependenceInfo itself keeps nothing; it needs AA, SCEV, LoopInfo
    .{"print<delinearization>", .FUNCTION, .PRINT_DELINEARIZATION, true, .SCEV},
    .{"print<loop-cache-cost>", .FUNCTION, .PRINT_LOOP_CACHE_COST, true, .SCEV},
    .{"print<scev-division>", .FUNCTION, .PRINT_SCEV_DIVISION, true, .SCEV},
    .{"loop-load-elim", .FUNCTION, .LOOP_LOAD_ELIM, false, .SCEV},
    .{"loop-distribute", .FUNCTION, .LOOP_DISTRIBUTE, false, .SCEV},
    .{"verify<scalar-evolution>", .FUNCTION, .VERIFY_SCEV, true, .SCEV},
    .{"require<scalar-evolution>", .FUNCTION, .REQUIRE, true, .SCEV},
    .{"invalidate<scalar-evolution>", .FUNCTION, .INVALIDATE, true, .SCEV},
    .{"print<lazy-value-info>", .FUNCTION, .PRINT_LVI, true, .LVI},
    .{"require<lazy-value-info>", .FUNCTION, .REQUIRE, true, .LVI},
    .{"invalidate<lazy-value-info>", .FUNCTION, .INVALIDATE, true, .LVI},
    .{"correlated-propagation", .FUNCTION, .CVP, false, .DOMTREE},
    .{"jump-threading", .FUNCTION, .JUMP_THREADING, false, .DOMTREE},
    .{"print<branch-prob>", .FUNCTION, .PRINT_BPI, true, .BPI},
    .{"require<branch-prob>", .FUNCTION, .REQUIRE, true, .BPI},
    .{"invalidate<branch-prob>", .FUNCTION, .INVALIDATE, true, .BPI},
    .{"print<block-freq>", .FUNCTION, .PRINT_BFI, true, .BFI},
    .{"print<assumptions>", .FUNCTION, .PRINT_ASSUMPTIONS, true, .DOMTREE},
    .{"print-callgraph-sccs", .MODULE, .PRINT_CALLGRAPH_SCCS, true, .DOMTREE},
    .{"print<phi-values>", .FUNCTION, .PRINT_PHI_VALUES, true, .DOMTREE},
    .{"print<mem-derefs>", .FUNCTION, .PRINT_MEM_DEREFS, true, .DOMTREE},
    .{"print<must-execute>", .FUNCTION, .PRINT_MUST_EXECUTE, true, .DOMTREE},
    .{"print-must-be-executed-contexts", .MODULE, .PRINT_MUST_BE_EXECUTED_CONTEXTS, true, .DOMTREE},
    .{"make-guards-explicit", .FUNCTION, .MAKE_GUARDS_EXPLICIT, false, .DOMTREE},
    .{"irce", .FUNCTION, .IRCE, false, .DOMTREE},
    // L1.extra.cfg-structurize / scalarizer / lower-matrix / utility / analysis-misc (jai_extras_b)
    .{"lower-switch", .FUNCTION, .LOWER_SWITCH, false, .DOMTREE},
    .{"unify-loop-exits", .FUNCTION, .UNIFY_LOOP_EXITS, true, .DOMTREE},   // RequiredPassInfoMixin
    .{"fix-irreducible", .FUNCTION, .FIX_IRREDUCIBLE, false, .DOMTREE},
    .{"structurizecfg", .FUNCTION, .STRUCTURIZECFG, true, .DOMTREE},   // RequiredPassInfoMixin
    .{"print<regions>", .FUNCTION, .PRINT_REGIONS, true, .DOMTREE},
    .{"scalarizer", .FUNCTION, .SCALARIZER, false, .DOMTREE},
    .{"lower-matrix-intrinsics", .FUNCTION, .LOWER_MATRIX_INTRINSICS, true, .DOMTREE},
    .{"lower-matrix-intrinsics<>", .FUNCTION, .LOWER_MATRIX_INTRINSICS, true, .DOMTREE},
    .{"lower-matrix-intrinsics<minimal>", .FUNCTION, .LOWER_MATRIX_INTRINSICS, true, .DOMTREE},
    .{"scalarize-masked-mem-intrin", .FUNCTION, .SCALARIZE_MASKED_MEM_INTRIN_OPT, false, .DOMTREE},
    .{"lower-guard-intrinsic", .FUNCTION, .LOWER_GUARD_INTRINSIC, false, .DOMTREE},
    .{"lower-widenable-condition", .FUNCTION, .LOWER_WIDENABLE_CONDITION, false, .DOMTREE},
    .{"guard-widening", .FUNCTION, .GUARD_WIDENING, false, .DOMTREE},
    .{"guard-widening", .LOOP, .GUARD_WIDENING_LOOP, false, .DOMTREE},   // LOOP_PASS of the same name (parse_loop_pass)
    .{"loop-predication", .LOOP, .LOOP_PREDICATION, false, .DOMTREE},
    .{"loop-flatten", .LOOP, .LOOP_FLATTEN, false, .DOMTREE},   // a LoopNest pass
    .{"loop-fusion", .FUNCTION, .LOOP_FUSE, false, .DOMTREE},
    .{"loop-versioning", .FUNCTION, .LOOP_VERSIONING, false, .DOMTREE},
    .{"loop-bound-split", .LOOP, .LOOP_BOUND_SPLIT, false, .DOMTREE},
    .{"loop-versioning-licm", .LOOP, .LOOP_VERSIONING_LICM, false, .DOMTREE},
    .{"hardware-loops", .FUNCTION, .HARDWARE_LOOPS, false, .DOMTREE},   // also hardware-loops<...> (lookup_pass)
    .{"loop-unroll-and-jam", .LOOP, .LOOP_UNROLL_AND_JAM, false, .DOMTREE},   // a LoopNest pass
    // jai_extras_d
    .{"load-store-vectorizer", .FUNCTION, .LOAD_STORE_VECTORIZER, false, .DOMTREE},
    .{"nary-reassociate", .FUNCTION, .NARY_REASSOCIATE, false, .DOMTREE},
    .{"separate-const-offset-from-gep", .FUNCTION, .SEPARATE_CONST_OFFSET, false, .DOMTREE},   // also <lower-gep> (lookup_pass)
    .{"slsr", .FUNCTION, .SLSR, false, .DOMTREE},
    .{"lower-atomic", .FUNCTION, .LOWER_ATOMIC, true, .DOMTREE},   // RequiredPassInfoMixin
    .{"lower-invoke", .FUNCTION, .LOWER_INVOKE, false, .DOMTREE},
    .{"indirectbr-expand", .FUNCTION, .INDIRECTBR_EXPAND, true, .DOMTREE},   // RequiredPassInfoMixin
    .{"interleaved-access", .FUNCTION, .INTERLEAVED_ACCESS, false, .DOMTREE},
    .{"instnamer", .FUNCTION, .INSTNAMER, false, .DOMTREE},
    .{"strip-convergence-intrinsics", .FUNCTION, .STRIP_CONVERGENCE_INTRINSICS, false, .DOMTREE},
    .{"reg2mem", .FUNCTION, .REG2MEM, false, .DOMTREE},
    .{"normalize", .FUNCTION, .NORMALIZE, false, .DOMTREE},
    .{"print<hash-recognize>", .LOOP, .PRINT_HASH_RECOGNIZE, true, .SCEV},
    .{"print<structural-hash>", .MODULE, .PRINT_STRUCTURAL_HASH, true, .DOMTREE},
    .{"print-profile-summary", .MODULE, .PRINT_PROFILE_SUMMARY, true, .DOMTREE},
    .{"print<stack-safety-local>", .FUNCTION, .PRINT_STACK_SAFETY_LOCAL, true, .DOMTREE},
    .{"print-stack-safety", .MODULE, .PRINT_STACK_SAFETY, true, .DOMTREE},
    .{"print<ir2vec>", .MODULE, .PRINT_IR2VEC, true, .DOMTREE},
    .{"ctx-prof-flatten", .MODULE, .CTX_PROF_FLATTEN, false, .DOMTREE},
    .{"print<ir2vec-vocab>", .MODULE, .PRINT_IR2VEC_VOCAB, true, .DOMTREE},
    .{"lint", .FUNCTION, .LINT, true, .DOMTREE},
    .{"print<func-properties>", .FUNCTION, .PRINT_FUNC_PROPERTIES, true, .DOMTREE},
    .{"print<stack-lifetime><may>", .FUNCTION, .PRINT_STACK_LIFETIME, true, .DOMTREE},
    .{"print<stack-lifetime><must>", .FUNCTION, .PRINT_STACK_LIFETIME, true, .DOMTREE},
    .{"print<structural-hash><detailed>", .MODULE, .PRINT_STRUCTURAL_HASH, true, .DOMTREE},
    .{"print<structural-hash><call-target-ignored>", .MODULE, .PRINT_STRUCTURAL_HASH, true, .DOMTREE},
    .{"strip", .MODULE, .STRIP_SYMBOLS, false, .DOMTREE},
    .{"strip-nondebug", .MODULE, .STRIP_NONDEBUG, false, .DOMTREE},
    .{"strip-dead-cg-profile", .MODULE, .STRIP_DEAD_CG_PROFILE, false, .DOMTREE},
    .{"strip-dead-debug-info", .MODULE, .STRIP_DEAD_DEBUG_INFO, false, .DOMTREE},
    .{"strip-nonlinetable-debuginfo", .MODULE, .STRIP_NONLINETABLE_DEBUGINFO, false, .DOMTREE},
    .{"strip-debug-declare", .MODULE, .STRIP_DEBUG_DECLARE, false, .DOMTREE},
    .{"metarenamer", .MODULE, .METARENAMER, false, .DOMTREE},
    .{"lower-global-dtors", .MODULE, .LOWER_GLOBAL_DTORS, false, .DOMTREE},
    .{"lower-ifunc", .MODULE, .LOWER_IFUNC, false, .DOMTREE},
    .{"fatlto-cleanup", .MODULE, .FATLTO_CLEANUP, true, .DOMTREE},   // RequiredPassInfoMixin
    .{"hipstdpar-interpose-alloc", .MODULE, .HIPSTDPAR_INTERPOSE_ALLOC, true, .DOMTREE},
    .{"hipstdpar-math-fixup", .MODULE, .HIPSTDPAR_MATH_FIXUP, true, .DOMTREE},
    .{"infer-address-spaces", .FUNCTION, .INFER_ADDRESS_SPACES, false, .DOMTREE},
    .{"global-merge", .MODULE, .GLOBAL_MERGE, false, .DOMTREE},   // also global-merge<...>
    .{"sandbox-vectorizer", .FUNCTION, .SANDBOX_VECTORIZER, false, .DOMTREE},
    .{"expand-ir-insts", .FUNCTION, .EXPAND_IR_INSTS, true, .DOMTREE},   // RequiredPassInfoMixin; also expand-ir-insts<O0..O3>
    // DominanceFrontierAnalysis: no pass we have consumes it; computing it changes nothing
    .{"require<domfrontier>", .FUNCTION, .NO_OP_FUNCTION, true, .DOMTREE},
    .{"require<block-freq>", .FUNCTION, .REQUIRE, true, .BFI},
    .{"invalidate<block-freq>", .FUNCTION, .INVALIDATE, true, .BFI},
    .{"no-op-cgscc", .CGSCC, .NO_OP_CGSCC, false, .DOMTREE},
    .{"print-lcg", .MODULE, .PRINT_LCG, true, .DOMTREE},
    .{"require<lcg>", .MODULE, .REQUIRE_LCG, true, .DOMTREE},
    .{"invalidate<lcg>", .MODULE, .INVALIDATE_LCG, true, .DOMTREE},
    .{"function-attrs", .CGSCC, .FUNCTION_ATTRS, false, .DOMTREE},   // also function-attrs<skip-non-recursive-function-attrs>
    .{"rpo-function-attrs", .MODULE, .RPO_FUNCTION_ATTRS, false, .DOMTREE},
    .{"norecurse-lto-inference", .MODULE, .NORECURSE_LTO_INFERENCE, false, .DOMTREE},
    .{"attributor-light", .MODULE, .ATTRIBUTOR_LIGHT, false, .DOMTREE},
    .{"attributor", .MODULE, .ATTRIBUTOR, false, .DOMTREE},
    .{"partial-inliner", .MODULE, .PARTIAL_INLINER, false, .DOMTREE},
    .{"hotcoldsplit", .MODULE, .HOT_COLD_SPLIT, false, .DOMTREE},
    .{"print-ir-similarity", .MODULE, .PRINT_IR_SIMILARITY, true, .DOMTREE},
    .{"iroutliner", .MODULE, .IR_OUTLINER, false, .DOMTREE},
    .{"loop-extract", .MODULE, .LOOP_EXTRACT, false, .DOMTREE},   // also loop-extract<single> (lookup_pass)
    .{"extract-blocks", .MODULE, .EXTRACT_BLOCKS, false, .DOMTREE},
    .{"attributor-light-cgscc", .CGSCC, .ATTRIBUTOR_LIGHT_CGSCC, false, .DOMTREE},
    .{"attributor-cgscc", .CGSCC, .ATTRIBUTOR_CGSCC, false, .DOMTREE},
    .{"inline", .CGSCC, .INLINE, false, .DOMTREE},   // also inline<only-mandatory>
    .{"always-inline", .MODULE, .ALWAYS_INLINE, true, .DOMTREE},   // RequiredPassInfoMixin
    .{"module-inline", .MODULE, .MODULE_INLINE, false, .DOMTREE},
    .{"inliner-wrapper", .MODULE, .INLINER_WRAPPER, false, .DOMTREE},
    .{"globalopt", .MODULE, .GLOBAL_OPT, false, .DOMTREE},
    .{"globaldce", .MODULE, .GLOBAL_DCE, false, .DOMTREE},   // also globaldce<vfe-linkage-unit-visibility>
    .{"constmerge", .MODULE, .CONSTANT_MERGE, false, .DOMTREE},
    .{"strip-dead-prototypes", .MODULE, .STRIP_DEAD_PROTOTYPES, false, .DOMTREE},
    .{"elim-avail-extern", .MODULE, .ELIM_AVAIL_EXTERN, false, .DOMTREE},
    .{"internalize", .MODULE, .INTERNALIZE, false, .DOMTREE},   // also internalize<preserve-gv=...>
    .{"deadargelim", .MODULE, .DEAD_ARG_ELIM, false, .DOMTREE},
    .{"argpromotion", .CGSCC, .ARG_PROMOTION, false, .DOMTREE},
    .{"assign-guid", .MODULE, .ASSIGN_GUID, true, .DOMTREE},
    .{"cross-dso-cfi", .MODULE, .CROSS_DSO_CFI, false, .DOMTREE},
    .{"globalsplit", .MODULE, .GLOBAL_SPLIT, false, .DOMTREE},
    .{"wholeprogramdevirt", .MODULE, .WHOLE_PROGRAM_DEVIRT, false, .DOMTREE},
    .{"lowertypetests", .MODULE, .LOWER_TYPE_TESTS, true, .DOMTREE},
    .{"drop-type-tests", .MODULE, .DROP_TYPE_TESTS, true, .DOMTREE},   // also drop-type-tests<assume> / <all>
    .{"simplify-type-tests", .MODULE, .SIMPLIFY_TYPE_TESTS, false, .DOMTREE},
    .{"expand-variadics", .MODULE, .EXPAND_VARIADICS, false, .DOMTREE},
    .{"pgo-icall-prom", .MODULE, .PGO_ICALL_PROM, false, .DOMTREE},
    .{"canonicalize-aliases", .MODULE, .CANONICALIZE_ALIASES, false, .DOMTREE},
    .{"name-anon-globals", .MODULE, .NAME_ANON_GLOBALS, true, .DOMTREE},
    .{"mergefunc", .MODULE, .MERGE_FUNCTIONS, false, .DOMTREE},
    .{"pgo-force-function-attrs", .MODULE, .PGO_FORCE_FUNCTION_ATTRS, false, .DOMTREE},
    // L1.scalar-misc
    .{"add-discriminators", .FUNCTION, .ADD_DISCRIMINATORS, true, .DOMTREE},   // RequiredPassInfoMixin
    .{"memprof", .FUNCTION, .MEMPROF, true, .DOMTREE},
    .{"memprof-module", .MODULE, .MEMPROF_MODULE, true, .DOMTREE},
    .{"instrprof", .MODULE, .INSTRPROF, false, .DOMTREE},
    .{"pgo-instr-gen", .MODULE, .PGO_INSTR_GEN, false, .DOMTREE},
    .{"pgo-instr-use", .MODULE, .PGO_INSTR_USE, false, .DOMTREE},
    .{"memprof-use", .MODULE, .MEMPROF_USE, false, .DOMTREE},   // also memprof-use<profile-filename=...> (lookup_pass)
    .{"ctx-instr-gen", .MODULE, .CTX_INSTR_GEN, false, .DOMTREE},
    .{"ctx-instr-lower", .MODULE, .CTX_INSTR_LOWER, false, .DOMTREE},
    .{"noinline-nonprevailing", .MODULE, .NOINLINE_NONPREVAILING, false, .DOMTREE},
    .{"sample-profile", .MODULE, .SAMPLE_PROFILE, false, .DOMTREE},
    .{"pseudo-probe", .MODULE, .PSEUDO_PROBE, false, .DOMTREE},
    .{"pseudo-probe-update", .MODULE, .PSEUDO_PROBE_UPDATE, false, .DOMTREE},
    .{"prof-inject", .FUNCTION, .PROF_INJECT, false, .DOMTREE},
    .{"pgo-memop-opt", .FUNCTION, .PGO_MEMOP_OPT, false, .DOMTREE},
    .{"prof-verify", .MODULE, .PROF_VERIFY, false, .DOMTREE},
    .{"lower-expect", .FUNCTION, .LOWER_EXPECT, false, .DOMTREE},
    .{"lower-constant-intrinsics", .FUNCTION, .LOWER_CONSTANT_INTRINSICS, false, .DOMTREE},
    .{"infer-alignment", .FUNCTION, .INFER_ALIGNMENT, false, .DOMTREE},
    .{"div-rem-pairs", .FUNCTION, .DIV_REM_PAIRS, false, .DOMTREE},
    .{"float2int", .FUNCTION, .FLOAT2INT, false, .DOMTREE},
    .{"sink", .FUNCTION, .SINK, false, .DOMTREE},
    .{"tailcallelim", .FUNCTION, .TAILCALLELIM, false, .DOMTREE},
    .{"mldst-motion", .FUNCTION, .MLDST_MOTION, false, .DOMTREE},   // also mldst-motion<...>
    .{"speculative-execution", .FUNCTION, .SPECULATIVE_EXECUTION, false, .DOMTREE},   // also speculative-execution<...>
    .{"callsite-splitting", .FUNCTION, .CALLSITE_SPLITTING, false, .DOMTREE},
    .{"coro-early", .MODULE, .CORO_EARLY, true, .DOMTREE},
    .{"coro-cleanup", .MODULE, .CORO_CLEANUP, true, .DOMTREE},
    .{"coro-elide", .FUNCTION, .CORO_ELIDE, true, .DOMTREE},
    .{"coro-split", .CGSCC, .CORO_SPLIT, true, .DOMTREE},   // also coro-split<reuse-storage>
    .{"coro-annotation-elide", .CGSCC, .CORO_ANNOTATION_ELIDE, false, .DOMTREE},
    .{"openmp-opt", .MODULE, .OPENMP_OPT, false, .DOMTREE},
    .{"openmp-opt-postlink", .MODULE, .OPENMP_OPT, false, .DOMTREE},   // OpenMPOptPass(FullLTOPostLink)
    .{"openmp-opt-cgscc", .CGSCC, .OPENMP_OPT_CGSCC, false, .DOMTREE},
    .{"annotation2metadata", .MODULE, .ANNOTATION2METADATA, false, .DOMTREE},
    .{"annotation-remarks", .FUNCTION, .ANNOTATION_REMARKS, true, .DOMTREE},
    .{"forceattrs", .MODULE, .FORCEATTRS, false, .DOMTREE},
    .{"memprof-remove-attributes", .MODULE, .MEMPROF_REMOVE_INFO, false, .DOMTREE},
    .{"memprof-context-disambiguation", .MODULE, .MEMPROF_CCD, false, .DOMTREE},
    .{"recompute-globalsaa", .MODULE, .RECOMPUTE_GLOBALSAA, false, .DOMTREE},
    .{"lower-comment-string", .MODULE, .LOWER_COMMENT_STRING, true, .DOMTREE},
    .{"inject-tli-mappings", .FUNCTION, .INJECT_TLI_MAPPINGS, false, .DOMTREE},
    .{"replace-with-veclib", .FUNCTION, .REPLACE_WITH_VECLIB, true, .DOMTREE},
    .{"rel-lookup-table-converter", .MODULE, .REL_LOOKUP_TABLE_CONVERTER, false, .DOMTREE},
    .{"cg-profile", .MODULE, .CG_PROFILE, false, .DOMTREE},   // also cg-profile<in-lto-post-link>
    .{"alloc-token", .MODULE, .ALLOC_TOKEN, true, .DOMTREE},
    .{"loop-sink", .FUNCTION, .LOOP_SINK, false, .DOMTREE},
    .{"transform-warning", .FUNCTION, .TRANSFORM_WARNING, false, .DOMTREE},
    .{"drop-unnecessary-assumes", .FUNCTION, .DROP_UNNECESSARY_ASSUMES, false, .DOMTREE},   // also <drop-deref>
    .{"jump-table-to-switch", .FUNCTION, .JUMP_TABLE_TO_SWITCH, false, .DOMTREE},
    .{"move-auto-init", .FUNCTION, .MOVE_AUTO_INIT, false, .DOMTREE},
    .{"alignment-from-assumptions", .FUNCTION, .ALIGNMENT_FROM_ASSUMPTIONS, false, .DOMTREE},
    .{"libcalls-shrinkwrap", .FUNCTION, .LIBCALLS_SHRINKWRAP, false, .DOMTREE},
    .{"called-value-propagation", .MODULE, .CALLED_VALUE_PROPAGATION, false, .DOMTREE},
    .{"ee-instrument", .FUNCTION, .EE_INSTRUMENT, true, .DOMTREE},   // also ee-instrument<...>
    .{"asan", .MODULE, .ASAN, true, .DOMTREE},   // also asan<kernel;use-after-scope>
    .{"msan", .MODULE, .MSAN, true, .DOMTREE},
    .{"tsan", .FUNCTION, .TSAN, true, .DOMTREE},
    .{"tsan-module", .MODULE, .TSAN_MODULE, true, .DOMTREE},
    .{"rtsan", .MODULE, .RTSAN, true, .DOMTREE},
    .{"tysan", .MODULE, .TYSAN, true, .DOMTREE},
    .{"nsan", .MODULE, .NSAN, true, .DOMTREE},
    .{"sancov-module", .MODULE, .SANCOV, true, .DOMTREE},
    .{"sanmd-module", .MODULE, .SANMD, true, .DOMTREE},
    .{"jmc-instrumenter", .MODULE, .JMC, true, .DOMTREE},
    .{"hwasan", .MODULE, .HWASAN, true, .DOMTREE},
    .{"kcfi", .FUNCTION, .KCFI, true, .DOMTREE},
    .{"stack-protector", .FUNCTION, .STACK_PROTECTOR, true, .DOMTREE},
    .{"safe-stack", .FUNCTION, .SAFE_STACK, true, .DOMTREE},
    .{"lower-allow-check", .FUNCTION, .LOWER_ALLOW_CHECK, true, .DOMTREE},   // also lower-allow-check<...>
    .{"bounds-checking", .FUNCTION, .BOUNDS_CHECKING, true, .DOMTREE},       // also bounds-checking<...>
    .{"rewrite-statepoints-for-gc", .MODULE, .REWRITE_STATEPOINTS, false, .DOMTREE},
    .{"place-safepoints", .FUNCTION, .PLACE_SAFEPOINTS, false, .DOMTREE},
    .{"verify<safepoint-ir>", .FUNCTION, .VERIFY_SAFEPOINT_IR, true, .DOMTREE},
    .{"objc-arc", .FUNCTION, .OBJC_ARC, false, .DOMTREE},
    .{"objc-arc-contract", .FUNCTION, .OBJC_ARC_CONTRACT, false, .DOMTREE},
    .{"objc-arc-expand", .FUNCTION, .OBJC_ARC_EXPAND, false, .DOMTREE},
    .{"pa-eval", .FUNCTION, .PA_EVAL, false, .DOMTREE},
    .{"dfsan", .MODULE, .DFSAN, true, .DOMTREE},
    .{"insert-gcov-profiling", .MODULE, .GCOV, false, .DOMTREE},   // OptionalPassInfoMixin
    .{"instrumentor", .MODULE, .INSTRUMENTOR, true, .DOMTREE},      // RequiredPassInfoMixin
    .{"win-eh-prepare", .FUNCTION, .WIN_EH_PREPARE, true, .DOMTREE},   // RequiredPassInfoMixin   // also hwasan<kernel;recover>
    // AAManager keeps no state here (aa_results_for builds the result per query)
    .{"invalidate<aa>", .FUNCTION, .INVALIDATE, true, .AA},
    .{"require<should-not-run-function-passes>", .FUNCTION, .REQUIRE, true, .SHOULD_NOT_RUN},
    .{"invalidate<should-not-run-function-passes>", .FUNCTION, .INVALIDATE, true, .SHOULD_NOT_RUN},
    // ExtraLoopPassManager<ShouldRunExtraSimpleLoopUnswitch> parsed from text is empty (its printPipeline drops the
    // inner simple-loop-unswitch that -O2 puts into it), so this textual form is a no-op (a required pass)
    .{"extra-simple-loop-unswitch-passes", .LOOP, .NO_OP_LOOP, true, .DOMTREE},
    .{"coro-cond", .MODULE, .CORO_COND, true, .DOMTREE},   // only with an inner pipeline: coro-cond(...)
    .{"loop-interchange", .LOOP, .LOOP_INTERCHANGE, false, .DOMTREE},   // a LoopNest pass
    .{"expand-memcmp", .FUNCTION, .EXPAND_MEMCMP, false, .DOMTREE},
    .{"chr", .FUNCTION, .CHR, false, .DOMTREE},
    .{"codegenprepare", .FUNCTION, .CODEGENPREPARE, false, .DOMTREE},
    .{"expand-reductions", .FUNCTION, .EXPAND_REDUCTIONS, false, .DOMTREE},
    .{"unreachableblockelim", .FUNCTION, .UNREACHABLEBLOCKELIM, true, .DOMTREE},
    .{"pre-isel-intrinsic-lowering", .MODULE, .PRE_ISEL_INTRINSIC_LOWERING, true, .DOMTREE},
    .{"atomic-expand", .FUNCTION, .ATOMIC_EXPAND_OPT, true, .DOMTREE},
    .{"consthoist", .FUNCTION, .CONSTHOIST, false, .DOMTREE},
    .{"partially-inline-libcalls", .FUNCTION, .PARTIALLY_INLINE_LIBCALLS, false, .DOMTREE},
];

// Passes LLVM has that we don't: recognised so that the error says "not implemented" rather than "unknown".
pass_table: [..] Pass_Info;   // PASS_TABLE copied into memory, so that pointers to rows stay valid
lookup_pass :: (name: string) -> *Pass_Info {
    remarks_check_pipeline_pass(name);   // opt_remarks.jai: unported remarks a filter enables fail loudly
    if pass_table.count == 0 { for PASS_TABLE array_add(*pass_table, it); gap_table_init(); }   // registry_gaps.jai
    for * pass_table if it.name == name { gap_check_bare_name(it); return it; }
    gp := gap_lookup_parametrized(name); if gp return gp;   // registry_gaps.jai
    if begins_with(name, "instcombine<") return lookup_pass("instcombine");
    if begins_with(name, "gvn<") && name[name.count - 1] == #char ">" return lookup_pass("gvn");
    if begins_with(name, "ipsccp<") && name[name.count - 1] == #char ">" return lookup_pass("ipsccp");
    if begins_with(name, "simplifycfg<") && name[name.count - 1] == #char ">" return lookup_pass("simplifycfg");
    // passes whose parameters are parsed by the pass itself (LOOP_PASS_WITH_PARAMS)
    if begins_with(name, "loop-rotate<") && name[name.count - 1] == #char ">" return lookup_pass("loop-rotate");
    if begins_with(name, "scalarizer<") && name[name.count - 1] == #char ">" return lookup_pass("scalarizer");
    if begins_with(name, "normalize<") && name[name.count - 1] == #char ">" return lookup_pass("normalize");
    if name == "lint<abort-on-error>" return lookup_pass("lint");
    if begins_with(name, "licm<") && name[name.count - 1] == #char ">" return lookup_pass("licm");
    if begins_with(name, "print<access-info><") && name[name.count - 1] == #char ">" return lookup_pass("print<access-info>");
    if begins_with(name, "lnicm<") && name[name.count - 1] == #char ">" return lookup_pass("lnicm");
    if begins_with(name, "loop-unroll<") && name[name.count - 1] == #char ">" return lookup_pass("loop-unroll");
    if begins_with(name, "loop-vectorize<") && name[name.count - 1] == #char ">" return lookup_pass("loop-vectorize");
    if begins_with(name, "simple-loop-unswitch<") && name[name.count - 1] == #char ">" return lookup_pass("simple-loop-unswitch");
    if begins_with(name, "function-attrs<") && name[name.count - 1] == #char ">" return lookup_pass("function-attrs");
    if begins_with(name, "inline<") && name[name.count - 1] == #char ">" return lookup_pass("inline");
    if begins_with(name, "globaldce<") && name[name.count - 1] == #char ">" return lookup_pass("globaldce");
    if begins_with(name, "internalize<") && name[name.count - 1] == #char ">" return lookup_pass("internalize");
    if begins_with(name, "mldst-motion<") && name[name.count - 1] == #char ">" return lookup_pass("mldst-motion");
    if begins_with(name, "speculative-execution<") && name[name.count - 1] == #char ">" return lookup_pass("speculative-execution");
    if name == "coro-split<reuse-storage>" || name == "coro-split<>" return lookup_pass("coro-split");
    if name == "cg-profile<in-lto-post-link>" || name == "cg-profile<>" return lookup_pass("cg-profile");
    if begins_with(name, "drop-type-tests<") && name[name.count - 1] == #char ">" {
        // parseDropTypeTestsPassOptions: "all" / "assume" (the kind only feeds an assertion in dropTypeTests)
        if name.count > "drop-type-tests<>".count for p: split(slice(name, 16, name.count - 17), ";",, allocator = temp)
            if p != "all" && p != "assume" fatal("invalid DropTypeTestsPass parameter '%'", p);
        return lookup_pass("drop-type-tests");
    }
    if begins_with(name, "structurizecfg<") && name[name.count - 1] == #char ">" return lookup_pass("structurizecfg");   // params: structurizecfg_run
    if begins_with(name, "win-eh-prepare<") && name[name.count - 1] == #char ">" return lookup_pass("win-eh-prepare");   // params: win_eh_prepare_run
    if begins_with(name, "drop-unnecessary-assumes<") && name[name.count - 1] == #char ">" return lookup_pass("drop-unnecessary-assumes");
    if begins_with(name, "ee-instrument<") && name[name.count - 1] == #char ">" return lookup_pass("ee-instrument");
    if begins_with(name, "asan<") && name[name.count - 1] == #char ">" return lookup_pass("asan");
    if begins_with(name, "hwasan<") && name[name.count - 1] == #char ">" return lookup_pass("hwasan");
    if begins_with(name, "msan<") && name[name.count - 1] == #char ">" return lookup_pass("msan");
    if begins_with(name, "loop-extract<") && name[name.count - 1] == #char ">" return lookup_pass("loop-extract");
    if begins_with(name, "memprof-use<") && name[name.count - 1] == #char ">" return lookup_pass("memprof-use");
    if begins_with(name, "lower-allow-check<") && name[name.count - 1] == #char ">" return lookup_pass("lower-allow-check");
    if begins_with(name, "bounds-checking<") && name[name.count - 1] == #char ">" return lookup_pass("bounds-checking");
    if begins_with(name, "alloc-token<") && name[name.count - 1] == #char ">" return lookup_pass("alloc-token");
    if begins_with(name, "hardware-loops<") && name[name.count - 1] == #char ">" return lookup_pass("hardware-loops");
    if begins_with(name, "separate-const-offset-from-gep<") && name[name.count - 1] == #char ">" return lookup_pass("separate-const-offset-from-gep");
    if begins_with(name, "global-merge<") && name[name.count - 1] == #char ">" return lookup_pass("global-merge");
    if name == "expand-ir-insts<O0>" || name == "expand-ir-insts<O1>" || name == "expand-ir-insts<O2>" || name == "expand-ir-insts<O3>" return lookup_pass("expand-ir-insts");
    return null;
}

// lookup_pass, preferring a row of the first level in `levels` that has one (names registered at several levels:
// print, invalidate<all>, require<pass-instrumentation>, trigger-verifier-error, ...)
lookup_pass_at :: (name: string, levels: .. Pass_Level) -> *Pass_Info {
    p := lookup_pass(name);
    if p == null return null;
    for lv: levels {
        if p.level == lv return p;
        for * pass_table if it.name == name && it.level == lv return it;
    }
    return p;
}

// ---------------------------------------------------------------- pipeline text

Pipeline_Element :: struct {
    name: string;
    first_child: s32 = -1;
    next: s32 = -1;
    has_children: bool;   // `name(...)` even if empty
}

Pass_Node :: struct {
    kind: Pass_Kind;
    info: *Pass_Info;      // null for MODULE_PM / FUNCTION_ADAPTOR
    name: string;
    first_child: s32 = -1;
    next: s32 = -1;
    use_mssa: bool;        // LOOP_ADAPTOR: loop-mssa(...)
    count: s32;            // DEVIRT: devirt<N>
    eager_inv: bool;       // CGSCC_FN_ADAPTOR / FUNCTION_ADAPTOR: function<eager-inv>(...)
    no_rerun: bool;        // CGSCC_FN_ADAPTOR: function<no-rerun>(...) skips functions with a cached ShouldNotRunFunctionPassesAnalysis
    // parameters of passes built by the default pipelines that their printed (textual) names don't carry
    // (pass_builder_pipelines.jai); a node parsed from text keeps the defaults
    opt_level: s8 = -1;            // loop-unroll-full / loop-unroll: OptLevel; inline / module-inline: the advisor's getInlineParamsFromOptLevel
    only_when_forced: bool;        // loop-unroll-full / loop-unroll: OnlyWhenForced = !PTO.LoopUnrolling
    no_entry_count_update: bool;   // tailcallelim: UpdateFunctionEntryCount = false
    no_lifetime: bool;             // always-inline: InsertLifetimeIntrinsics = false
    early_folds_only: bool;        // vector-combine: TryEarlyFoldsOnly
    in_lto: bool;                  // jump-table-to-switch: InLTO = isLTOPostLink(Phase)
    omp_post_link: bool;           // openmp-opt(-cgscc): OpenMPPostLink (FullLTOPostLink, ThinLTOPostLink, ThinLTOPreLink)
    no_func_spec: bool;            // ipsccp: AllowFuncSpec = !isLTOPreLink(Phase)
    no_cl: bool;                   // lowertypetests / wholeprogramdevirt: built with (summary) arguments, not UseCommandLine
    wpd_speculative: bool;         // wholeprogramdevirt: WholeProgramDevirtPass(nullptr, nullptr, DevirtSpeculatively = true)
    late_first: s32 = -1;          // INLINER_WRAPPER_PM: the first of its late module passes (not printed)
    sp_file: string;               // sample-profile: SampleProfileLoaderPass(File, RemappingFile, LTOPhase, ...); pgo-instr-use / memprof-use: the profile
    sp_remap_file: string;         // pgo-instr-use: PGOInstrumentationUse(..., ProfileRemappingFile, ...)
    sp_phase: Lto_Phase;
    sp_disable_inlining: bool;
    sp_use_flattened: bool;
    icp_sample_pgo: bool;          // pgo-icall-prom: PGOIndirectCallPromotion(InLTO = in_lto, SamplePGO)
    inl_hot_cs_zero: bool;         // inline in a default pipeline: IP.HotCallSiteThreshold = 0
    inl_pgo: bool;                 // inline in a default pipeline: IP.EnableDeferral = EnablePGOInlineDeferral
    inl_preinline: bool;           // inline in addPreInlinerPasses: its own InlineParams (-preinline-threshold)
    inl_context: string;           // inline in a default pipeline: AnnotateInlinePassName(the wrapper's InlineContext)
    pgo_cs: bool;                  // pgo-instr-gen: PGOInstrumentationType::CSFDO
    ip_from_pipeline: bool;        // instrprof built by addPGOInstrPasses: InstrProfOptions below (sp_file = InstrProfileOutput)
    ip_cs: bool;                   // instrprof: IsCS
    ip_promotion: bool;            // instrprof: Options.DoCounterPromotion
    ip_use_bfi: bool;              // instrprof: Options.UseBFIInPromotion
    ip_sampling: bool;             // instrprof: Options.Sampling; PGOInstrumentationGenCreateVar: ProfileSampling
}

pipeline: struct {
    elems: [..] Pipeline_Element;
    nodes: [..] Pass_Node;
};

pipeline_error :: (fmt: string, args: .. Any) {
    msg := tprint(fmt, ..args);
    fatal("invalid pass pipeline: %", msg);
}

// PassBuilder::parsePipelineText: elements separated by ',', nesting with '(' ')'. Returns the first element of
// the top-level list.
parse_pipeline_text :: (text: string) -> s32 {
    Frame :: struct { first: s32; last: s32; parent: s32; }
    stack: [..] Frame; stack.allocator = temp;
    array_add(*stack, .{-1, -1, -1});
    pos := 0;
    append_elem :: (stack: *[..] Frame, name: string) -> s32 {
        e: Pipeline_Element; e.name = name;
        id := cast(s32) pipeline.elems.count;
        array_add(*pipeline.elems, e);
        top := *stack.*[stack.count - 1];
        if top.last >= 0 pipeline.elems[top.last].next = id; else top.first = id;
        top.last = id;
        return id;
    }
    while true {
        // find_first_of(",()")
        end := pos;
        while end < text.count && text[end] != #char "," && text[end] != #char "(" && text[end] != #char ")" end += 1;
        name := slice(text, pos, end - pos);
        id := append_elem(*stack, name);
        if end == text.count {
            pos = end;
            break;
        }
        c := text[end];
        pos = end + 1;
        if c == #char "(" {
            pipeline.elems[id].has_children = true;
            array_add(*stack, .{-1, -1, id});
            continue;
        }
        if c == #char "," continue;
        // ')': close as many levels as there are ')'
        while true {
            if stack.count <= 1 pipeline_error("unbalanced ')' in '%'", text);
            fr := pop(*stack);
            pipeline.elems[fr.parent].first_child = fr.first;
            if pos < text.count && text[pos] == #char ")" { pos += 1; continue; }
            break;
        }
        if pos == text.count break;
        if text[pos] != #char "," pipeline_error("expected ',' after ')' in '%'", text);
        pos += 1;
    }
    if stack.count != 1 pipeline_error("unbalanced '(' in '%'", text);
    for pipeline.elems if it.name.count == 0 && !it.has_children pipeline_error("empty pass name in '%'", text);
    return stack[0].first;
}

is_module_pass_name :: (name: string) -> bool {
    if name == "module" return true;
    if name == "function" || begins_with(name, "function<") return true;   // still a module-level element
    if name == "cgscc" || name == "coro-cond" || name == "verify" return true;
    if begins_with(name, "default<") || pb_is_unsupported_alias(name) || name == "scc-oz-module-inliner" return true;
    for string.["thinlto-pre-link<", "thinlto<", "lto-pre-link<", "lto<"] if begins_with(name, it) return true;
    if name == "loop" || name == "loop-mssa" return false;
    p := lookup_pass(name);
    return p != null && p.level == .MODULE;
}

// parseFunctionPipelineName: function, function<eager-inv;no-rerun> (any order) -> (ok, eager-inv, no-rerun)
parse_function_pipeline_name :: (name_in: string) -> (bool, bool, bool) {
    if !begins_with(name_in, "function") return false, false, false;
    name := slice(name_in, 8, name_in.count - 8);
    if name.count == 0 return true, false, false;
    if name[0] != #char "<" || name[name.count - 1] != #char ">" return false, false, false;
    name = slice(name, 1, name.count - 2);
    eager, no_rerun := false;
    while name.count {
        k := find_index_from_left(name, #char ";");
        front := ifx k >= 0 then slice(name, 0, k) else name;
        name = ifx k >= 0 then slice(name, k + 1, name.count - k - 1) else "";
        if front == "eager-inv" eager = true;
        else if front == "no-rerun" no_rerun = true;
        else return false, false, false;
    }
    return true, eager, no_rerun;
}

// parseDevirtPassName: devirt<N>, N >= 0
parse_devirt_pass_name :: (name: string) -> (bool, s32) {
    if !begins_with(name, "devirt<") || name[name.count - 1] != #char ">" return false, 0;
    inner := slice(name, 7, name.count - 8);
    if inner.count == 0 return false, 0;
    v, ok, rest := string_to_int(inner);
    if !ok || rest.count != 0 || v < 0 return false, 0;
    return true, cast(s32) v;
}

// isCGSCCPassName
is_cgscc_pass_name :: (name: string) -> bool {
    if name == "cgscc" || name == "function" || begins_with(name, "function<") return true;
    ok, _ := parse_devirt_pass_name(name);
    if ok return true;
    p := lookup_pass(name);
    return p != null && p.level == .CGSCC;
}

// parseCGSCCPass: one element inside a cgscc pipeline
parse_cgscc_pass :: (cgpm: s32, last: *s32, e: s32) {
    el := pipeline.elems[e];
    if el.has_children {
        if el.name == "cgscc" {
            inner := new_node(.CGSCC_PM, null, "cgscc");
            ilast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_cgscc_pass(inner, *ilast, c); c = pipeline.elems[c].next; }
            link_child(cgpm, last, inner);
            return;
        }
        okf, eager, no_rerun := parse_function_pipeline_name(el.name);
        if okf {
            fa := new_node(.CGSCC_FN_ADAPTOR, null, el.name);
            pipeline.nodes[fa].eager_inv = eager;
            pipeline.nodes[fa].no_rerun = no_rerun;
            flast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_function_pass(fa, *flast, c); c = pipeline.elems[c].next; }
            link_child(cgpm, last, fa);
            return;
        }
        ok, n := parse_devirt_pass_name(el.name);
        if ok {
            dv := new_node(.DEVIRT, null, el.name);
            pipeline.nodes[dv].count = n;
            inner := new_node(.CGSCC_PM, null, "cgscc");
            ilast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_cgscc_pass(inner, *ilast, c); c = pipeline.elems[c].next; }
            dlast: s32 = -1;
            link_child(dv, *dlast, inner);
            link_child(cgpm, last, dv);
            return;
        }
        fatal("invalid use of '%' pass as cgscc pipeline", el.name);
    }
    p := lookup_pass_at(el.name, .CGSCC, .FUNCTION, .LOOP);
    if p == null || p.level == .MODULE unknown_pass(el.name);
    if p.level == .CGSCC { link_child(cgpm, last, new_node(p.kind, p, el.name)); return; }
    // createCGSCCToFunctionPassAdaptor(CREATE_PASS) (a loop pass: of createFunctionToLoopPassAdaptor(CREATE_PASS))
    fa := new_node(.CGSCC_FN_ADAPTOR, null, "function");
    flast: s32 = -1;
    parse_function_pass(fa, *flast, e);
    link_child(cgpm, last, fa);
}

new_node :: (kind: Pass_Kind, info: *Pass_Info, name: string) -> s32 {
    n: Pass_Node; n.kind = kind; n.info = info; n.name = name;
    id := cast(s32) pipeline.nodes.count;
    array_add(*pipeline.nodes, n);
    return id;
}
link_child :: (parent: s32, last: *s32, child: s32) {
    if last.* >= 0 pipeline.nodes[last.*].next = child; else pipeline.nodes[parent].first_child = child;
    last.* = child;
}

unknown_pass :: (name: string) {
    if name == "machine-function"
        fatal("pass pipeline: '%' pass managers are not supported yet", name);
    fatal("unknown pass name '%' (not implemented in the Jai opt yet)", name);
}

// parseFunctionPass: one element inside a function pipeline
parse_function_pass :: (fpm: s32, last: *s32, e: s32) {
    el := pipeline.elems[e];
    if el.has_children {
        if el.name == "function" {
            // a nested FunctionPassManager: its passes run in order with invalidation after each, and it preserves
            // all function analyses itself, so it is the same as its passes inlined into this pipeline
            c := el.first_child;
            while c >= 0 { parse_function_pass(fpm, last, c); c = pipeline.elems[c].next; }
            return;
        }
        if el.name == "loop" || el.name == "loop-mssa" {
            la := new_node(.LOOP_ADAPTOR, null, el.name);
            pipeline.nodes[la].use_mssa = el.name == "loop-mssa";
            llast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_loop_pass(la, *llast, c); c = pipeline.elems[c].next; }
            link_child(fpm, last, la);
            return;
        }
        unknown_pass(el.name);
    }
    p := lookup_pass_at(el.name, .FUNCTION, .LOOP);
    if p == null || p.level == .MODULE unknown_pass(el.name);
    if gap_parse_function_element(fpm, last, p, el.name) return;   // registry_gaps.jai: function-simplification<O#>
    if p.level == .LOOP {
        // createFunctionToLoopPassAdaptor(CREATE_PASS, /*UseMemorySSA=*/false)
        la := new_node(.LOOP_ADAPTOR, null, "loop");
        llast: s32 = -1;
        link_child(la, *llast, new_node(p.kind, p, el.name));
        link_child(fpm, last, la);
        return;
    }
    link_child(fpm, last, new_node(p.kind, p, el.name));
}

// parseLoopPass: one element inside a loop pipeline
parse_loop_pass :: (lpm: s32, last: *s32, e: s32) {
    el := pipeline.elems[e];
    if el.has_children {
        if el.name == "loop" {
            inner := new_node(.LOOP_PM, null, "loop");
            ilast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_loop_pass(inner, *ilast, c); c = pipeline.elems[c].next; }
            link_child(lpm, last, inner);
            return;
        }
        fatal("invalid use of '%' pass as loop pipeline", el.name);
    }
    // invalidate<all> as a loop pass (InvalidateAllAnalysesPass): it drops the loop analyses, and the ones we have
    // (LoopNest, IVUsers) are recomputed by every pass that reads them
    if el.name == "invalidate<all>" { link_child(lpm, last, new_node(.NO_OP_LOOP, lookup_pass("no-op-loop"), el.name)); return; }
    p := lookup_pass_at(el.name, .LOOP);
    // a name registered both as FUNCTION_PASS and LOOP_PASS (guard-widening): the loop row
    if p != null && p.level != .LOOP for * pass_table if it.name == el.name && it.level == .LOOP { p = it; break; }
    if p == null || p.level != .LOOP unknown_pass(el.name);
    link_child(lpm, last, new_node(p.kind, p, el.name));
}

// isLoopPassName (UseMemorySSA for licm)
is_loop_pass_name :: (name: string) -> bool, bool {
    if name == "licm" || begins_with(name, "licm<") return true, true;
    if name == "lnicm" || begins_with(name, "lnicm<") return true, true;   // isLoopNestPassName
    p := lookup_pass(name);
    return p != null && p.level == .LOOP, false;
}

// parseModulePass
parse_module_pass :: (mpm: s32, last: *s32, e: s32) {
    el := pipeline.elems[e];
    if el.has_children {
        if el.name == "module" {
            inner := new_node(.MODULE_PM, null, "module");
            ilast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_module_pass(inner, *ilast, c); c = pipeline.elems[c].next; }
            link_child(mpm, last, inner);
            return;
        }
        if el.name == "cgscc" {
            ad := new_node(.CGSCC_ADAPTOR, null, "cgscc");
            alast: s32 = -1;
            inner := new_node(.CGSCC_PM, null, "cgscc");
            ilast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_cgscc_pass(inner, *ilast, c); c = pipeline.elems[c].next; }
            link_child(ad, *alast, inner);
            link_child(mpm, last, ad);
            return;
        }
        if el.name == "coro-cond" {
            inner := new_node(.CORO_COND, lookup_pass("coro-cond"), "coro-cond");
            ilast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_module_pass(inner, *ilast, c); c = pipeline.elems[c].next; }
            link_child(mpm, last, inner);
            return;
        }
        okf, eager, no_rerun := parse_function_pipeline_name(el.name);
        if okf {
            if no_rerun pipeline_error("cannot have a no-rerun module to function adaptor");
            fa := new_node(.FUNCTION_ADAPTOR, null, el.name);
            pipeline.nodes[fa].eager_inv = eager;
            flast: s32 = -1;
            c := el.first_child;
            while c >= 0 { parse_function_pass(fa, *flast, c); c = pipeline.elems[c].next; }
            link_child(mpm, last, fa);
            return;
        }
        unknown_pass(el.name);
    }
    if pb_parse_default_pipeline(mpm, last, el.name) return;   // default<O#> (pass_builder_pipelines.jai)
    if el.name == "scc-oz-module-inliner" {   // PassRegistry.def: buildInlinerPipeline(O2, ThinOrFullLTOPhase::None)
        ok, level := pb_parse_opt_level("O2");
        saved := pb_phase; pb_phase = .NONE;
        build_inliner_pipeline(mpm, last, level);
        pb_phase = saved;
        return;
    }
    if pb_parse_lto_pipeline(mpm, last, el.name) return;   // thinlto-pre-link<O#>, thinlto<O#>, lto-pre-link<O#>, lto<O#>
    if pb_is_unsupported_alias(el.name) fatal("pass pipeline '%': the FatLTO pipeline is not implemented yet", el.name);
    if el.name == "coro-cond" pipeline_error("invalid use of 'coro-cond' pass as module pipeline");
    if el.name == "verify" { link_child(mpm, last, new_node(.VERIFY_MODULE, lookup_pass("verify-module"), "verify")); return; }
    p := lookup_pass(el.name);
    if p == null unknown_pass(el.name);
    if p.level == .MODULE { link_child(mpm, last, new_node(p.kind, p, el.name)); return; }
    if p.level == .CGSCC {
        // createModuleToPostOrderCGSCCPassAdaptor(CREATE_PASS)
        ad := new_node(.CGSCC_ADAPTOR, null, "cgscc");
        alast: s32 = -1;
        link_child(ad, *alast, new_node(p.kind, p, el.name));
        link_child(mpm, last, ad);
        return;
    }
    if p.level == .FUNCTION {
        // a function pass in a module pipeline gets its own ModuleToFunctionPassAdaptor
        fa := new_node(.FUNCTION_ADAPTOR, null, "function");
        flast: s32 = -1;
        parse_function_pass(fa, *flast, e);
        link_child(mpm, last, fa);
        return;
    }
    if p.level == .LOOP {
        // createModuleToFunctionPassAdaptor(createFunctionToLoopPassAdaptor(CREATE_PASS, /*UseMemorySSA=*/false))
        fa := new_node(.FUNCTION_ADAPTOR, null, "function");
        flast: s32 = -1;
        la := new_node(.LOOP_ADAPTOR, null, "loop");
        llast: s32 = -1;
        link_child(la, *llast, new_node(p.kind, p, el.name));
        link_child(fa, *flast, la);
        link_child(mpm, last, fa);
        return;
    }
    unknown_pass(el.name);
}

// PassBuilder::parsePassPipeline(MPM, Text): returns the root MODULE_PM node.
parse_pass_pipeline :: (text: string) -> s32 {
    first := parse_pipeline_text(text);
    if first < 0 pipeline_error("empty pipeline");
    root := new_node(.MODULE_PM, null, "module");
    last: s32 = -1;
    name := pipeline.elems[first].name;
    is_loop, loop_mssa := is_loop_pass_name(name);
    if !is_module_pass_name(name) && is_cgscc_pass_name(name) {
        // Pipeline = {{"cgscc", std::move(*Pipeline)}}
        ad := new_node(.CGSCC_ADAPTOR, null, "cgscc");
        alast: s32 = -1;
        inner := new_node(.CGSCC_PM, null, "cgscc");
        ilast: s32 = -1;
        e := first;
        while e >= 0 { parse_cgscc_pass(inner, *ilast, e); e = pipeline.elems[e].next; }
        link_child(ad, *alast, inner);
        link_child(root, *last, ad);
        return root;
    }
    if !is_module_pass_name(name) && is_loop {
        // Pipeline = {{"function", {{UseMemorySSA ? "loop-mssa" : "loop", std::move(*Pipeline)}}}}
        fa := new_node(.FUNCTION_ADAPTOR, null, "function");
        flast: s32 = -1;
        la := new_node(.LOOP_ADAPTOR, null, ifx loop_mssa then "loop-mssa" else "loop");
        pipeline.nodes[la].use_mssa = loop_mssa;
        llast: s32 = -1;
        e := first;
        while e >= 0 { parse_loop_pass(la, *llast, e); e = pipeline.elems[e].next; }
        link_child(fa, *flast, la);
        link_child(root, *last, fa);
        return root;
    }
    if !is_module_pass_name(name) {
        p := lookup_pass(name);
        if (p == null || p.level != .FUNCTION) && name != "loop" && name != "loop-mssa" unknown_pass(name);
        // Pipeline = {{"function", std::move(*Pipeline)}}
        fa := new_node(.FUNCTION_ADAPTOR, null, "function");
        flast: s32 = -1;
        e := first;
        while e >= 0 { parse_function_pass(fa, *flast, e); e = pipeline.elems[e].next; }
        link_child(root, *last, fa);
        return root;
    }
    e := first;
    while e >= 0 { parse_module_pass(root, *last, e); e = pipeline.elems[e].next; }
    return root;
}

// ---------------------------------------------------------------- command-line options (cl::opt)

Cl_Kind :: enum u8 { BOOL; INT; IGNORED; STRING; TRISTATE; }   // TRISTATE: a bool stored as 0/1 in an s64 that is -1 when not given
Cl_Opt :: struct {
    name: string;
    kind: Cl_Kind;
    b: *bool;
    i: *s64;
    s: *string = null;
}

opts: struct {
    adce_remove_control_flow := true;    // ADCE.cpp -adce-remove-control-flow
    adce_remove_loops := false;          // ADCE.cpp -adce-remove-loops
    opt_bisect_limit: s64 = -1;          // OptBisect.cpp -opt-bisect-limit
    verify_dom_info := false;            // -verify-dom-info (only checks; output unaffected)
    verify_loop_info := false;           // -verify-loop-info (LoopInfo::verify: assertions only in a release build)
    verify_loop_lcssa := false;          // -verify-loop-lcssa (assertions only)
    sroa_skip_mem2reg := false;          // SROA.cpp -sroa-skip-mem2reg
    use_constant_int_for_fixed_length_splat := false;   // Constants.cpp
    use_constant_int_for_scalable_splat := false;       // Constants.cpp
    disable_simplify_libcalls := false;  // opt -disable-simplify-libcalls (TLII.disableAllFunctions)
    mtriple: string;                     // opt -mtriple
    instcombine_code_sinking := true;    // InstructionCombining.cpp -instcombine-code-sinking
    instcombine_lower_dbg_declare: s64 = 1;   // -instcombine-lower-dbg-declare (cl::opt<unsigned>, init(true))
    instcombine_max_sink_users: s64 = 32;    // -instcombine-max-sink-users
    instcombine_maxarray_size: s64 = 1024;   // -instcombine-maxarray-size
    instcombine_negator_enabled := true;     // InstCombineNegator.cpp -instcombine-negator-enabled
    disable_last_run_tracking := false;      // LastRunTrackingAnalysis.cpp -disable-last-run-tracking
};
opt_march: string;                       // opt -march
cl_data_layout: string;                  // opt -data-layout (overrides the module's datalayout)

cl_opts :: () -> [] Cl_Opt {
    // pointers into the global `opts`
    list := NewArray(14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT + TTI_CL_OPT_COUNT + SCFG_CL_OPT_COUNT + DBGIFY_CL_OPT_COUNT + LICM_CL_OPT_COUNT + GVN_CL_OPT_COUNT + DSE_CL_OPT_COUNT + MCO_CL_OPT_COUNT + INDVARS_CL_OPT_COUNT + JT_CL_OPT_COUNT + LM_CL_OPT_COUNT, Cl_Opt,, allocator = temp);
    add_indvars_cl_opts(list, list.count - INDVARS_CL_OPT_COUNT - JT_CL_OPT_COUNT - LM_CL_OPT_COUNT);
    add_jt_cl_opts(list, list.count - JT_CL_OPT_COUNT - LM_CL_OPT_COUNT);
    add_lm_cl_opts(list, list.count - LM_CL_OPT_COUNT);
    add_gvn_cl_opts(list, 14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT + TTI_CL_OPT_COUNT + SCFG_CL_OPT_COUNT + DBGIFY_CL_OPT_COUNT + LICM_CL_OPT_COUNT);
    add_dbgify_cl_opts(list, 14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT + TTI_CL_OPT_COUNT + SCFG_CL_OPT_COUNT);
    add_licm_cl_opts(list, 14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT + TTI_CL_OPT_COUNT + SCFG_CL_OPT_COUNT + DBGIFY_CL_OPT_COUNT);
    add_dse_cl_opts(list, 14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT + TTI_CL_OPT_COUNT + SCFG_CL_OPT_COUNT + DBGIFY_CL_OPT_COUNT + LICM_CL_OPT_COUNT + GVN_CL_OPT_COUNT);
    add_mco_cl_opts(list, 14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT + TTI_CL_OPT_COUNT + SCFG_CL_OPT_COUNT + DBGIFY_CL_OPT_COUNT + LICM_CL_OPT_COUNT + GVN_CL_OPT_COUNT + DSE_CL_OPT_COUNT);
    add_tti_cl_opts(list, 14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT);
    add_scfg_cl_opts(list, 14 + AA_CL_OPT_COUNT + SCEV_CL_OPT_COUNT + TTI_CL_OPT_COUNT);
    add_aa_cl_opts(list, 14);
    add_scev_cl_opts(list, 14 + AA_CL_OPT_COUNT);
    list[11] = .{"rotation-max-header-size", .INT, null, *lr_opts.rotation_max_header_size, null};
    list[12] = .{"rotation-prepare-for-lto", .BOOL, *lr_opts.rotation_prepare_for_lto, null, null};
    list[13] = .{"enable-loop-header-duplication-at-minsize", .BOOL, *lr_opts.enable_header_dup_at_minsize, null, null};
    list[9] = .{"verify-loop-info", .BOOL, *opts.verify_loop_info, null, null};
    list[10] = .{"verify-loop-lcssa", .BOOL, *opts.verify_loop_lcssa, null, null};
    list[0] = .{"adce-remove-control-flow", .BOOL, *opts.adce_remove_control_flow, null, null};
    list[1] = .{"adce-remove-loops", .BOOL, *opts.adce_remove_loops, null, null};
    list[2] = .{"opt-bisect-limit", .INT, null, *opts.opt_bisect_limit, null};
    list[3] = .{"verify-dom-info", .BOOL, *opts.verify_dom_info, null, null};
    list[4] = .{"sroa-skip-mem2reg", .BOOL, *opts.sroa_skip_mem2reg, null, null};
    list[5] = .{"use-constant-int-for-fixed-length-splat", .BOOL, *opts.use_constant_int_for_fixed_length_splat, null, null};
    list[6] = .{"use-constant-int-for-scalable-splat", .BOOL, *opts.use_constant_int_for_scalable_splat, null, null};
    list[7] = .{"disable-simplify-libcalls", .BOOL, *opts.disable_simplify_libcalls, null, null};
    list[8] = .{"mtriple", .STRING, null, null, *opts.mtriple};
    return list;
}

// LastRunTracking and the L1.loop-misc passes (LoopDeletion, LoopIdiom, LoopLoadElim, LoopDistribute, ...)
LM_CL_OPT_COUNT :: 3 + LIR_CL_OPT_COUNT + LAA_CL_OPT_COUNT + LLE_CL_OPT_COUNT + LDIST_CL_OPT_COUNT + 1;
add_lm_cl_opts :: (list: [] Cl_Opt, base: s64) {
    add_lir_cl_opts(list, base + 3);
    add_laa_cl_opts(list, base + 3 + LIR_CL_OPT_COUNT);
    add_lle_cl_opts(list, base + 3 + LIR_CL_OPT_COUNT + LAA_CL_OPT_COUNT);
    add_ldist_cl_opts(list, base + 3 + LIR_CL_OPT_COUNT + LAA_CL_OPT_COUNT + LLE_CL_OPT_COUNT);
    list[base + 3 + LIR_CL_OPT_COUNT + LAA_CL_OPT_COUNT + LLE_CL_OPT_COUNT + LDIST_CL_OPT_COUNT] = .{"loop-version-annotate-no-alias", .BOOL, *lver_opts.annotate_no_alias, null, null};
    list[base + 0] = .{"disable-last-run-tracking", .BOOL, *opts.disable_last_run_tracking, null, null};
    list[base + 1] = .{"loop-deletion-enable-symbolic-execution", .BOOL, *ld_opts.enable_symbolic_execution, null, null};
    list[base + 2] = .{"enable-loop-simplifycfg-term-folding", .BOOL, *lscfg_opts.enable_term_folding, null, null};
}

// Parse `-name`, `--name`, `-name=value`. Returns false if the option isn't known.
parse_cl_opt :: (arg: string) -> bool {
    a := arg;
    if begins_with(a, "--") a = slice(a, 2, a.count - 2); else if begins_with(a, "-") a = slice(a, 1, a.count - 1); else return false;
    name := a; value := ""; has_value := false;
    eq := find_index_from_left(a, #char "=");
    if eq >= 0 { name = slice(a, 0, eq); value = slice(a, eq + 1, a.count - eq - 1); has_value = true; }
    if tli_parse_cl_opt(name, value, has_value) return true;   // tli.jai: -disable-builtin, libcall simplifier options
    if msa_parse_cl_opt(name, value, has_value) return true;   // module_summary_analysis.jai: -module-summary, ...
    if fi_parse_cl_opt(name, value, has_value) return true;   // pass_function_import.jai: -summary-file, ...
    if parse_replexitval(name, value, has_value) return true;   // pass_indvars.jai
    if reassociate_parse_cl_opt(name, value, has_value) return true;   // pass_reassociate.jai
    if early_cse_parse_cl_opt(name, value, has_value) return true;   // pass_early_cse.jai
    if newgvn_parse_cl_opt(name, value, has_value) return true;   // pass_newgvn.jai
    if gvn_hoist_parse_cl_opt(name, value, has_value) return true;   // pass_gvn_hoist.jai
    if gvn_sink_parse_cl_opt(name, value, has_value) return true;   // pass_gvn_sink.jai
    if delinearization_parse_cl_opt(name, value, has_value) return true;   // delinearization.jai
    if loop_simplifycfg_parse_cl_opt(name, value, has_value) return true;   // pass_loop_simplifycfg.jai
    if hot_cold_split_parse_cl_opt(name, value, has_value) return true;   // pass_hot_cold_split.jai
    if irsim_parse_cl_opt(name, value, has_value) return true;   // ir_similarity.jai
    if ir_outliner_parse_cl_opt(name, value, has_value) return true;   // pass_ir_outliner.jai
    if block_extractor_parse_cl_opt(name, value, has_value) return true;   // pass_loop_extract.jai
    if fs_parse_cl_opt(name, value, has_value) return true;   // function_specialization.jai
    if dfa_parse_cl_opt(name, value, has_value) return true;   // pass_dfa_jump_threading.jai
    if constraint_elimination_parse_cl_opt(name, value, has_value) return true;   // pass_constraint_elimination.jai
    if aggressive_instcombine_parse_cl_opt(name, value, has_value) return true;   // pass_aggressive_instcombine.jai
    if vector_combine_parse_cl_opt(name, value, has_value) return true;   // pass_vector_combine.jai
    if slp_parse_cl_opt(name, value, has_value) return true;   // slp_utils.jai
    if lv_parse_cl_opt(name, value, has_value) return true;   // lv_pass.jai (LoopVectorize, before the LAA list: -force-vector-*)
    if unroll_parse_cl_opt(name, value, has_value) return true;   // pass_loop_unroll.jai
    if unswitch_parse_cl_opt(name, value, has_value) return true;   // pass_simple_loop_unswitch.jai
    if cg_parse_cl_opt(name, value, has_value) return true;   // codegen_pipeline.jai (CodeGenPrepare, LSR, llc's -disable-*)
    // -mattr is a cl::list (CommaSeparated): repeated options accumulate
    if name == "mattr" && has_value && tti_opts.mattr.count { tti_opts.mattr = sprint("%,%", tti_opts.mattr, value); return true; }
    if atr_parse_cl_opt(name, value, has_value) return true;   // attributor.jai
    if omp_parse_cl_opt(name, value, has_value) return true;   // pass_openmp_opt.jai
    if ipo_parse_cl_opt(name, value, has_value) return true;   // cgscc_pm.jai, pass_function_attrs.jai, inliner
    if globals_parse_cl_opt(name, value, has_value) return true;   // pass_global_opt.jai, internalize, globaldce, ...
    if scalar_misc_parse_cl_opt(name, value, has_value) return true;   // scalar_misc_cl.jai (L1.scalar-misc passes)
    if extras_b_parse_cl_opt(name, value, has_value) return true;
    if lm_parse_cl_opt(name, value, has_value) return true;   // pass_lower_matrix.jai   // extras_b_cl.jai (jai_extras_b's Layer-1b passes)
    if extras_d_parse_cl_opt(name, value, has_value) return true;   // extras_d_cl.jai (jai_extras_d's Layer-1b passes)
    if pb_parse_cl_opt(name, value, has_value) return true;
    if gap_parse_cl_opt(name, value, has_value) return true;   // registry_gaps.jai
    if forceattrs_parse_cl_opt(name, value, has_value) return true;   // pass_misc_module.jai
    if pgo_parse_cl_opt(name, value, has_value) return true;   // pass_lto_misc.jai
    if ltt_parse_cl_opt(name, value, has_value) return true;   // pass_lower_type_tests.jai
    if wpd_parse_cl_opt(name, value, has_value) return true;   // pass_wpd.jai
    if profile_parse_cl_opt(name, value, has_value) return true;   // profile_cl.jai (sample profile, PGO, memprof)
    if sp_parse_cl_opt(name, value, has_value) return true;   // pass_sample_profile.jai
    if prof_verify_parse_cl_opt(name, value, has_value) return true;   // pass_prof_verify.jai
    if icp_parse_cl_opt(name, value, has_value) return true;   // pass_pgo_icall_prom.jai
    if memop_parse_cl_opt(name, value, has_value) return true;   // pass_pgo_memop_opt.jai
    if chr_parse_cl_opt(name, value, has_value) return true;   // pass_chr.jai
    if ctx_prof_parse_cl_opt(name, value, has_value) return true;   // pass_ctx_prof_lowering.jai
    if spm_parse_cl_opt(name, value, has_value) return true;   // sample_profile_matcher.jai
    if merge_functions_parse_cl_opt(name, value, has_value) return true;   // pass_merge_functions.jai
    if da_parse_cl_opt(name, value, has_value) return true;   // dependence_analysis.jai (-da-*, -delinearize-*)
    if expand_memcmp_parse_cl_opt(name, value, has_value) return true;   // pass_expand_memcmp.jai
    if asan_parse_cl_opt(name, value, has_value) return true;   // pass_asan.jai (-asan-*)
    if msan_parse_cl_opt(name, value, has_value) return true;   // pass_msan.jai (-msan-*)
    if tsan_parse_cl_opt(name, value, has_value) return true;   // pass_tsan.jai (-tsan-*)
    if tysan_parse_cl_opt(name, value, has_value) return true;   // pass_tysan.jai (-tysan-*)
    if nsan_parse_cl_opt(name, value, has_value) return true;    // pass_nsan.jai (-nsan-*)
    if sancov_parse_cl_opt(name, value, has_value) return true;  // pass_sancov.jai (-sanitizer-coverage-*)
    if sanmd_parse_cl_opt(name, value, has_value) return true;   // pass_sanmd.jai (-sanitizer-metadata-*)
    if hwasan_parse_cl_opt(name, value, has_value) return true;  // pass_hwasan.jai (-hwasan-*)
    if irce_parse_cl_opt(name, value, has_value) return true;   // pass_irce.jai (-irce-*)
    if objcarc_parse_cl_opt(name, value, has_value) return true;   // objcarc.jai
    if weh_parse_cl_opt(name, value, has_value) return true;     // pass_win_eh_prepare.jai
    if dfsan_parse_cl_opt(name, value, has_value) return true;   // pass_dfsan.jai (-dfsan-*)
    if gcov_parse_cl_opt(name, value, has_value) return true;    // pass_gcov.jai
    if ins_parse_cl_opt(name, value, has_value) return true;     // pass_instrumentor.jai (-instrumentor-*)
    if lp_parse_cl_opt(name, value, has_value) return true;     // pass_loop_predication.jai (-loop-predication-*)
    if gw_parse_cl_opt(name, value, has_value) return true;     // pass_guard_widening.jai (-guard-widening-*)
    if lf_parse_cl_opt(name, value, has_value) return true;     // pass_loop_flatten.jai (-loop-flatten-*)
    if lfu_parse_cl_opt(name, value, has_value) return true;    // pass_loop_fuse.jai (-loop-fusion-*)
    if lvlicm_parse_cl_opt(name, value, has_value) return true; // pass_loop_versioning_licm.jai (-licm-versioning-*)
    if hwl_parse_cl_opt(name, value, has_value) return true;    // pass_hardware_loops.jai (legacy-pass options, ignored)
    if luj_parse_cl_opt(name, value, has_value) return true;    // pass_loop_unroll_and_jam.jai
    if rs4gc_parse_cl_opt(name, value, has_value) return true;     // pass_rs4gc.jai
    if place_safepoints_parse_cl_opt(name, value, has_value) return true;   // pass_place_safepoints.jai
    if safepoint_ir_verifier_parse_cl_opt(name, value, has_value) return true;   // safepoint_ir_verifier.jai
    if scof_parse_cl_opt(name, value, has_value) return true;   // pass_separate_const_offset.jai
    if slsr_parse_cl_opt(name, value, has_value) return true;   // pass_slsr.jai
    if hardening_parse_cl_opt(name, value, has_value) return true;   // pass_hardening.jai
    if stack_protector_parse_cl_opt(name, value, has_value) return true;   // pass_stack_protector.jai (+ safe-stack)
    if li_parse_cl_opt(name, value, has_value) return true;   // pass_loop_interchange.jai (-loop-interchange-*)   // pass_builder_pipelines.jai (PipelineTuningOptions, -enable-*)
    if lc_parse_cl_opt(name, value, has_value) return true;   // loop_cache_analysis.jai
    if mpi_parse_cl_opt(name, value, has_value) return true;   // memory_profile_info.jai
    if ccd_parse_cl_opt(name, value, has_value) return true;   // pass_memprof_ccd.jai
    if remarks_parse_cl_opt(name, value, has_value) return true;   // opt_remarks.jai
    if so_parse_cl_opt(name, value, has_value) return true;   // pass_select_optimize.jai
    if tp_parse_cl_opt(name, value, has_value) return true;   // pass_type_promotion.jai
    if gmf_parse_cl_opt(name, value, has_value) return true;   // pass_global_merge_func.jai
    if ilc_parse_cl_opt(name, value, has_value) return true;   // pass_interleaved_load_combine.jai
    if amxi_parse_cl_opt(name, value, has_value) return true;  // pass_x86_lower_amx_intrinsics.jai
    if lvi_parse_cl_opt(name, value, has_value) return true;   // lazy_value_info.jai
    if pil_parse_cl_opt(name, value, has_value) return true;   // cg_lowering_passes.jai (PreISelIntrinsicLowering)
    if lsr_parse_cl_opt(name, value, has_value) return true;   // lsr_core.jai
    if coro_annotation_elide_parse_cl_opt(name, value, has_value) return true;   // pass_coro_split.jai
    for cl_opts() {
        if it.name != name continue;
        if it.kind == .BOOL {
            if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" it.b.* = true;
            else if value == "false" || value == "0" || value == "FALSE" || value == "False" it.b.* = false;
            else fatal("invalid boolean value '%' for option -%", value, name);
        } else if it.kind == .TRISTATE {
            if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" it.i.* = 1;
            else if value == "false" || value == "0" || value == "FALSE" || value == "False" it.i.* = 0;
            else fatal("invalid boolean value '%' for option -%", value, name);
        } else if it.kind == .STRING {
            if !has_value fatal("option -% needs a value", name);
            it.s.* = value;
        } else if it.kind == .INT {
            if !has_value fatal("option -% needs a value", name);
            v, ok := string_to_int(value);
            if !ok fatal("invalid integer value '%' for option -%", value, name);
            it.i.* = v;
        }
        return true;
    }
    return false;
}

// ---------------------------------------------------------------- running

bisect_count: s64 = 0;

// ProfileSummaryAnalysis: the module result exists once require<profile-summary> ran (it is never invalidated).
// ProfileSummaryInfo is psi.jai (psi_cached_or_null / psi_pass_bfi).
psi_cached := false;
psi_has_profile_summary :: () -> bool {
    if !psi_cached return false;
    for * ir.named_md {
        if it.name != "llvm.module.flags" continue;
        for m: it.ops {
            if ir.mds[m].nops < 3 continue;
            k := md_op(m, 1);
            if k != NONE && ir.mds[k].kind == .STRING && (ir.mds[k].str == "ProfileSummary" || ir.mds[k].str == "CSProfileSummary") return true;
        }
    }
    return false;
}

// The name OptBisect prints: PIC->getPassNameForClassName(ClassName), the registered name without parameters
// PassInstrumentationCallbacks::getPassNameForClassName: the class's first name in PassRegistry.def
// (addClassToPassName keeps the first), so every pass of one class prints the same name
bisect_pass_name :: (name_in: string) -> string {
    name := name_in;
    k := find_index_from_left(name, #char "<");
    if k > 0 name = slice(name, 0, k);
    if name == {
        case "inliner-wrapper"; #through;
        case "inliner-wrapper-no-mandatory-first"; return "inliner-ml-advisor-release";   // ModuleInlinerWrapperPass
        case "pgo-instr-gen"; return "ctx-instr-gen";                  // PGOInstrumentationGen
        case "openmp-opt-postlink"; return "openmp-opt";               // OpenMPOptPass
        case "ctx-prof-flatten-prethinlink"; return "ctx-prof-flatten";   // PGOCtxProfFlatteningPass
    }
    return name;
}

// PassInstrumentation::runBeforePass: every shouldRun callback is called (OptNone, then OptPassGate).
should_run_pass :: (node: *Pass_Node, f: Value_Id) -> bool {
    if node.info && node.info.required return true;
    if node.kind == .LOOP_ADAPTOR return true;   // FunctionToLoopPassAdaptor::isRequired
    run := true;
    // OptNoneInstrumentation
    if f != NONE && attr_set_has(attr_list_fn(glob(f).attrs), .OptimizeNone) run = false;
    // OptPassGateInstrumentation -> OptBisect::shouldRunPass
    if opts.opt_bisect_limit >= 0 {
        bisect_count += 1;
        ok := bisect_count <= opts.opt_bisect_limit;
        desc := ifx f != NONE then vname(f) else "[module]";
        print_stderr("BISECT: %running pass (%) % on %\n", ifx ok then "" else "NOT ", bisect_count, bisect_pass_name(node.name), desc);
        if !ok run = false;
    }
    return run;
}

print_stderr :: (fmt: string, args: .. Any) {
    s := tprint(fmt, ..args);
    write_string(s, to_standard_error = true);
}

run_module_pm :: (n: s32) {
    c := pipeline.nodes[n].first_child;
    while c >= 0 {
        node := *pipeline.nodes[c];
        if time_passes tp_begin(node.name);
        if node.kind == {
            case .MODULE_PM; run_module_pm(c);
            case .FUNCTION_ADAPTOR; run_function_adaptor(c);
            case .NO_OP_MODULE; should_run_pass(node, NONE);
            case .GAP_MODULE; gap_run_module(node);   // registry_gaps.jai
            case .VERIFY_MODULE; if should_run_pass(node, NONE) run_verifier_pass_module();
            case .REQUIRE_VERIFY; if should_run_pass(node, NONE) verifier_module_result();
            case .DEBUGIFY; if should_run_pass(node, NONE) mam_invalidate(run_debugify_pass());
            case .CHECK_DEBUGIFY; if should_run_pass(node, NONE) { check_debugify_metadata("", "CheckModuleDebugify"); lcg_invalidate(); }
            case .REQUIRE_GLOBALS_AA; should_run_pass(node, NONE); if !globals_aa globals_aa = globals_aa_compute();
            case .REQUIRE_PROFILE_SUMMARY; should_run_pass(node, NONE); psi_cached = true;
            // LibcallLoweringModuleAnalysis: the RuntimeLibcalls of the target, which AtomicExpand and
            // PreISelIntrinsicLowering consult; it carries no state here
            case .REQUIRE_LIBCALL_LOWERING_INFO; should_run_pass(node, NONE); libcall_lowering_info_cached = true;
            case .INFERATTRS; if should_run_pass(node, NONE) mam_invalidate(inferattrs_run_module());
            case .CGSCC_ADAPTOR; mam_invalidate(run_cgscc_adaptor(c));
            case .PRINT_LCG; should_run_pass(node, NONE); lcg_printer_run();
            case .PRINT_CALLGRAPH_SCCS; should_run_pass(node, NONE); print_callgraph_sccs_run();
            case .PRINT_MUST_BE_EXECUTED_CONTEXTS; should_run_pass(node, NONE); print_must_be_executed_contexts_run();
            case .REQUIRE_LCG; should_run_pass(node, NONE); lcg_get();
            case .INVALIDATE_LCG; should_run_pass(node, NONE); lcg_invalidate();
            case .RPO_FUNCTION_ATTRS; if should_run_pass(node, NONE) mam_invalidate(rpo_function_attrs_run());
            case .NORECURSE_LTO_INFERENCE; if should_run_pass(node, NONE) mam_invalidate(norecurse_lto_inference_run());
            case .ATTRIBUTOR_LIGHT; if should_run_pass(node, NONE) mam_invalidate(attributor_light_module_run());
            case .ATTRIBUTOR; if should_run_pass(node, NONE) mam_invalidate(attributor_module_run());
            case .PARTIAL_INLINER; if should_run_pass(node, NONE) mam_invalidate(partial_inliner_run());
            case .HOT_COLD_SPLIT; if should_run_pass(node, NONE) mam_invalidate(hot_cold_split_run());
            case .PRINT_IR_SIMILARITY; should_run_pass(node, NONE); print_ir_similarity_run();
            case .IR_OUTLINER; if should_run_pass(node, NONE) mam_invalidate(ir_outliner_run());
            case .LOOP_EXTRACT; if should_run_pass(node, NONE) mam_invalidate(loop_extract_run(node.name));
            case .EXTRACT_BLOCKS; if should_run_pass(node, NONE) mam_invalidate(block_extractor_run());
            case .ALWAYS_INLINE; if should_run_pass(node, NONE) mam_invalidate(always_inliner_run(!node.no_lifetime));
            case .MODULE_INLINE; if should_run_pass(node, NONE) mam_invalidate(module_inliner_run());
            case .INLINER_WRAPPER; if should_run_pass(node, NONE) inliner_wrapper_run();
            // ModuleInlinerWrapperPass::run: its module pipeline runs with the same analysis managers (each pass
            // invalidates as it goes); the wrapper itself returns PreservedAnalyses::all() (the InlineAdvisor aside)
            case .INLINER_WRAPPER_PM; if should_run_pass(node, NONE) run_module_pm(c);
            // CoroConditionalWrapper::run (required)
            case .CORO_COND; if coro_declares_any_intrinsic() run_module_pm(c);
            case .GLOBAL_OPT; if should_run_pass(node, NONE) mam_invalidate(global_opt_run());
            case .GLOBAL_DCE; if should_run_pass(node, NONE) mam_invalidate(global_dce_run(node));
            case .CONSTANT_MERGE; if should_run_pass(node, NONE) mam_invalidate(constant_merge_run());
            case .STRIP_DEAD_PROTOTYPES; if should_run_pass(node, NONE) mam_invalidate(strip_dead_prototypes_run());
            // jai_extras_b
            case .STRIP_SYMBOLS; if should_run_pass(node, NONE) mam_invalidate(strip_symbols_run());
            case .STRIP_NONDEBUG; if should_run_pass(node, NONE) mam_invalidate(strip_nondebug_run());
            case .STRIP_DEAD_CG_PROFILE; if should_run_pass(node, NONE) mam_invalidate(strip_dead_cg_profile_run());
            case .STRIP_DEAD_DEBUG_INFO; if should_run_pass(node, NONE) mam_invalidate(strip_dead_debug_info_run());
            case .STRIP_NONLINETABLE_DEBUGINFO; if should_run_pass(node, NONE) mam_invalidate(strip_nonlinetable_debuginfo_run());
            case .STRIP_DEBUG_DECLARE; if should_run_pass(node, NONE) mam_invalidate(strip_debug_declare_run());
            case .PRINT_STRUCTURAL_HASH; should_run_pass(node, NONE); print_structural_hash_run(node.name);
            case .PRINT_PROFILE_SUMMARY; should_run_pass(node, NONE); print_profile_summary_run();
            case .PRINT_STACK_SAFETY; should_run_pass(node, NONE); print_stack_safety_global_run();
            case .PRINT_IR2VEC; should_run_pass(node, NONE); print_ir2vec_run();
            case .CTX_PROF_FLATTEN; if should_run_pass(node, NONE) mam_invalidate(ctx_prof_flatten_run());
            case .PRINT_IR2VEC_VOCAB; should_run_pass(node, NONE); print_ir2vec_vocab_run();
            case .METARENAMER; if should_run_pass(node, NONE) mam_invalidate(metarenamer_run());
            case .LOWER_GLOBAL_DTORS; if should_run_pass(node, NONE) mam_invalidate(lower_global_dtors_run());
            case .LOWER_IFUNC; if should_run_pass(node, NONE) mam_invalidate(lower_ifunc_run());
            case .FATLTO_CLEANUP; if should_run_pass(node, NONE) mam_invalidate(fatlto_cleanup_run());
            case .HIPSTDPAR_INTERPOSE_ALLOC; if should_run_pass(node, NONE) mam_invalidate(hipstdpar_interpose_alloc_run());
            case .HIPSTDPAR_MATH_FIXUP; if should_run_pass(node, NONE) mam_invalidate(hipstdpar_math_fixup_run());
            case .ELIM_AVAIL_EXTERN; if should_run_pass(node, NONE) mam_invalidate(elim_avail_extern_run());
            case .INTERNALIZE; if should_run_pass(node, NONE) mam_invalidate(internalize_run(node));
            case .ASSIGN_GUID; if should_run_pass(node, NONE) mam_invalidate(assign_guid_run());
            case .MEMPROF_MODULE; if should_run_pass(node, NONE) mam_invalidate(memprof_module_run());
            case .INSTRPROF; if should_run_pass(node, NONE) mam_invalidate(instrprof_run(node));
            case .PGO_INSTR_GEN; if should_run_pass(node, NONE) mam_invalidate(pgo_instr_gen_run(false, node.pgo_cs));
            case .PGO_INSTR_USE; if should_run_pass(node, NONE) mam_invalidate(pgo_instr_use_run(node.sp_file, node.sp_remap_file, node.pgo_cs));
            case .MEMPROF_USE; if should_run_pass(node, NONE) mam_invalidate(memprof_use_run(memprof_use_file_of(node)));
            case .PGO_INSTR_GEN_CREATE_VAR; if should_run_pass(node, NONE) mam_invalidate(pgo_instr_gen_create_var_run(node.sp_file, node.ip_sampling));
            case .CTX_INSTR_GEN; if should_run_pass(node, NONE) mam_invalidate(pgo_instr_gen_run(true));
            case .CTX_INSTR_LOWER; if should_run_pass(node, NONE) mam_invalidate(ctx_instr_lower_run());
            case .NOINLINE_NONPREVAILING; if should_run_pass(node, NONE) mam_invalidate(noinline_nonprevailing_run());
            case .PROF_VERIFY; if should_run_pass(node, NONE) mam_invalidate(prof_verify_run());
            case .PSEUDO_PROBE; if should_run_pass(node, NONE) mam_invalidate(pseudo_probe_run());
            case .PSEUDO_PROBE_UPDATE; if should_run_pass(node, NONE) mam_invalidate(pseudo_probe_update_run());
            case .SAMPLE_PROFILE; if should_run_pass(node, NONE) mam_invalidate(sample_profile_run(node.sp_file, node.sp_remap_file, node.sp_phase, node.sp_disable_inlining, node.sp_use_flattened));
            case .CROSS_DSO_CFI; if should_run_pass(node, NONE) mam_invalidate(cross_dso_cfi_run());
            case .GLOBAL_SPLIT; if should_run_pass(node, NONE) mam_invalidate(global_split_run());
            case .WHOLE_PROGRAM_DEVIRT; if should_run_pass(node, NONE) mam_invalidate(whole_program_devirt_run(!node.no_cl, node.wpd_speculative));
            case .LOWER_TYPE_TESTS; if should_run_pass(node, NONE) mam_invalidate(lower_type_tests_run(!node.no_cl));
            case .DROP_TYPE_TESTS; if should_run_pass(node, NONE) mam_invalidate(drop_type_tests_run());
            case .SIMPLIFY_TYPE_TESTS; if should_run_pass(node, NONE) mam_invalidate(simplify_type_tests_run());
            case .EXPAND_VARIADICS; if should_run_pass(node, NONE) mam_invalidate(expand_variadics_run());
            case .PGO_ICALL_PROM; if should_run_pass(node, NONE) mam_invalidate(pgo_icall_prom_run(node.in_lto, node.icp_sample_pgo));   // PGOIndirectCallPromotion(InLTO, SamplePGO)
            case .CANONICALIZE_ALIASES; if should_run_pass(node, NONE) mam_invalidate(canonicalize_aliases_run());
            case .NAME_ANON_GLOBALS; if should_run_pass(node, NONE) mam_invalidate(name_anon_globals_run());
            case .MERGE_FUNCTIONS; if should_run_pass(node, NONE) mam_invalidate(merge_functions_run());
            case .PGO_FORCE_FUNCTION_ATTRS; if should_run_pass(node, NONE) mam_invalidate(pgo_force_function_attrs_run());
            case .DEAD_ARG_ELIM; if should_run_pass(node, NONE) mam_invalidate(dead_arg_elim_run());
            case .CORO_EARLY; if should_run_pass(node, NONE) mam_invalidate(coro_early_run());
            case .CORO_CLEANUP; if should_run_pass(node, NONE) mam_invalidate(coro_cleanup_run());
            case .OPENMP_OPT; if should_run_pass(node, NONE) mam_invalidate(openmp_opt_run(node.omp_post_link || node.name == "openmp-opt-postlink"));
            case .ANNOTATION2METADATA; if should_run_pass(node, NONE) mam_invalidate(annotation2metadata_run());
            case .FORCEATTRS; if should_run_pass(node, NONE) mam_invalidate(forceattrs_run());
            case .MEMPROF_REMOVE_INFO; if should_run_pass(node, NONE) mam_invalidate(memprof_remove_info_run());
            case .MEMPROF_CCD; if should_run_pass(node, NONE) mam_invalidate(memprof_context_disambiguation_run());
            case .RECOMPUTE_GLOBALSAA; if should_run_pass(node, NONE) recompute_globalsaa_run();
            case .LOWER_COMMENT_STRING; if should_run_pass(node, NONE) mam_invalidate(lower_comment_string_run());
            case .REL_LOOKUP_TABLE_CONVERTER; if should_run_pass(node, NONE) mam_invalidate(rel_lookup_table_converter_run());
            case .CG_PROFILE; if should_run_pass(node, NONE) mam_invalidate(cg_profile_run(node.name == "cg-profile<in-lto-post-link>"));
            case .GLOBAL_MERGE; if should_run_pass(node, NONE) mam_invalidate(global_merge_run(node.name));
            case .ASAN; if should_run_pass(node, NONE) mam_invalidate(asan_run(node.name));
            case .MSAN; if should_run_pass(node, NONE) mam_invalidate(msan_run(node.name));
            case .TSAN_MODULE; if should_run_pass(node, NONE) mam_invalidate(tsan_module_run());
            case .RTSAN; if should_run_pass(node, NONE) mam_invalidate(rtsan_run());
            case .TYSAN; if should_run_pass(node, NONE) mam_invalidate(tysan_run());
            case .NSAN; if should_run_pass(node, NONE) mam_invalidate(nsan_run());
            case .SANCOV; if should_run_pass(node, NONE) mam_invalidate(sancov_run());
            case .SANMD; if should_run_pass(node, NONE) mam_invalidate(sanmd_run());
            case .JMC; if should_run_pass(node, NONE) mam_invalidate(jmc_run());
            case .REWRITE_STATEPOINTS; if should_run_pass(node, NONE) mam_invalidate(rewrite_statepoints_for_gc_run());
            case .HWASAN; if should_run_pass(node, NONE) mam_invalidate(hwasan_run(node.name));
            case .DFSAN; if should_run_pass(node, NONE) mam_invalidate(dfsan_run());
            case .GCOV; if should_run_pass(node, NONE) mam_invalidate(gcov_run());
            case .INSTRUMENTOR; if should_run_pass(node, NONE) mam_invalidate(instrumentor_run());
            case .ALLOC_TOKEN; if should_run_pass(node, NONE) mam_invalidate(alloc_token_run_impl(node.name));
            case .CALLED_VALUE_PROPAGATION; if should_run_pass(node, NONE) mam_invalidate(called_value_propagation_run());
            case .IPSCCP; if should_run_pass(node, NONE) mam_invalidate(ipsccp_run(node.name, node.no_func_spec));
            case .PRE_ISEL_INTRINSIC_LOWERING;
                if should_run_pass(node, NONE) && pre_isel_intrinsic_lowering_run() mam_invalidate(PRESERVE_NONE);
            case; fatal("internal: '%' is not a module pass", node.name);
        }
        if time_passes tp_end();
        // -verify-each (VerifyInstrumentation): after every module pass; pass managers / adaptors and the
        // VerifierPass itself are skipped (the passes inside them are verified where they run)
        if opt_verify_each && node.kind != .MODULE_PM && node.kind != .FUNCTION_ADAPTOR && node.kind != .CGSCC_ADAPTOR &&
           node.kind != .VERIFY_MODULE {
            b, d := verify_module();
            if b verifier_fatal(tprint("Broken module found after pass \"%\", compilation aborted!", node.name));
        }
        // like the function adaptor after every function pass: module passes' scratch memory is released too (it
        // used to pile up from parsing through the first function adaptor, and between module passes)
        reset_temporary_storage();
        c = pipeline.nodes[c].next;
    }
}

// MAM.invalidate(M, PA) after a module pass: the LazyCallGraph, and (FunctionAnalysisManagerModuleProxy) every
// function's analyses unless PA preserves AllAnalysesOn<Function>
mam_invalidate :: (pa: Preserved) {
    if pa.all return;
    if !pa.lcg lcg_invalidate();
    // GlobalsAAResult::invalidate: stateless, only an explicit abandon<GlobalsAA>() (sanitizers, LowerEmuTLS)
    // invalidates it, so the result computed by require<globals-aa> lives on (recompute-globalsaa refreshes it)
    globals_gone := pa.abandon_globals_aa && globals_aa != null;
    // FunctionAnalysisManagerModuleProxy::Result::invalidate
    if !pa.fam_proxy {
        fam_clear_all();
    } else {
        for f: ir.m_functions {
            // the outer invalidation an AAManager result registered when it included GlobalsAA
            e := table_find_pointer(*fam, f);
            if globals_gone && e && e.has_aa && aa_has_globals(*e.aa) {
                fpa := pa;
                fpa.abandon_aa = true;
                fam_invalidate(f, fpa);
            } else if !pa.all_fn {
                fam_invalidate(f, pa);
            }
        }
    }
    if globals_gone globals_aa = null;
}

// ModuleToFunctionPassAdaptor::run: every defined function in module order
run_function_adaptor :: (n: s32) {
    i := 0;
    while i < ir.m_functions.count {
        f := ir.m_functions[i];
        i += 1;
        if is_declaration(f) continue;
        c := pipeline.nodes[n].first_child;
        while c >= 0 {
            node := *pipeline.nodes[c];
            if should_run_pass(node, f) {
                pa := run_function_pass(node, f);
                if !pa.all { printer_note_ir_changed(); lcg_invalidate(); }
                fam_invalidate(f, pa);
                // -verify-each: LLVM names the pass by its class ("InstCombinePass"); we print the pipeline name
                if opt_verify_each && node.kind != .VERIFY_FUNCTION && verify_function(f)
                    verifier_fatal(tprint("Broken function found after pass \"%\", compilation aborted!", node.name));
            }
            reset_temporary_storage();
            c = pipeline.nodes[c].next;
        }
        // ModuleToFunctionPassAdaptor with EagerlyInvalidate: FAM.invalidate(F, PreservedAnalyses::none())
        if pipeline.nodes[n].eager_inv fam_invalidate(f, PRESERVE_NONE);
    }
}

stderr_builder: String_Builder;

run_function_pass :: (node: *Pass_Node, f: Value_Id) -> Preserved {
    if !time_passes return run_function_pass_inner(node, f);
    tp_begin(node.name);
    pa := run_function_pass_inner(node, f);
    tp_end();
    return pa;
}

run_function_pass_inner :: (node: *Pass_Node, f: Value_Id) -> Preserved {
    if node.kind == {
        case .NO_OP_FUNCTION; return PRESERVE_ALL;
        case .GAP_FUNCTION; return gap_run_function(node, f);   // registry_gaps.jai
        case .VERIFY_FUNCTION; run_verifier_pass_function(f); return PRESERVE_ALL;
        case .REQUIRE; fam_require(f, node.info.analysis); return PRESERVE_ALL;
        case .INVALIDATE; fam_invalidate_one(f, node.info.analysis); return PRESERVE_ALL;
        case .PRINT_DOMTREE;
            sb: String_Builder; sb.allocator = temp;
            print_to_builder(*sb, "DominatorTree for function: %\n", vname(f));
            dt_print(get_domtree(f), *sb);
            write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
            return PRESERVE_ALL;
        case .PRINT_POSTDOMTREE;
            sb: String_Builder; sb.allocator = temp;
            print_to_builder(*sb, "PostDominatorTree for function: %\n", vname(f));
            dt_print(get_postdomtree(f), *sb);
            write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
            return PRESERVE_ALL;
        case .PRINT_COST_MODEL; cost_model_printer_run(f); return PRESERVE_ALL;
        case .PRINT_ACCESS_INFO; return access_info_printer_run(f, node.name);
        case .PRINT_DA; return da_printer_run(f, node.name == "print<da><normalized-results>");
        case .PRINT_DELINEARIZATION; return delinearization_printer_run(f);
        case .PRINT_LOOP_CACHE_COST; return loop_cache_printer_run(f);
        case .PRINT_SCEV_DIVISION; return scev_division_printer_run(f);
        case .LOOP_LOAD_ELIM; return loop_load_elim_run(f);
        case .LOOP_DISTRIBUTE; return loop_distribute_run(f);
        case .PRINT_DEMANDED_BITS;
            sb: String_Builder; sb.allocator = temp;
            db_print(get_demanded_bits(f), *sb);
            write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
            return PRESERVE_ALL;
        case .DCE; return dce_run(f);
        case .ADCE; return adce_run(f);
        case .BDCE; return bdce_run(f);
        case .ADD_DISCRIMINATORS; return add_discriminators_run(f);
        case .MEMPROF; return memprof_run(f);
        case .LOWER_EXPECT; return lower_expect_run(f);
        case .PROF_INJECT; return prof_inject_run(f);
        case .PGO_MEMOP_OPT; return pgo_memop_opt_run(f);
        case .LOWER_CONSTANT_INTRINSICS; return lower_constant_intrinsics_run(f);
        case .INFER_ALIGNMENT; return infer_alignment_run(f);
        case .DIV_REM_PAIRS; return div_rem_pairs_run(f);
        case .FLOAT2INT; return float2int_run(f);
        case .SINK; return sink_run(f);
        case .TAILCALLELIM; return tailcallelim_run(f, !node.no_entry_count_update);
        case .EXPAND_MEMCMP; return expand_memcmp_run(f);
        case .ATOMIC_EXPAND_OPT;
            // AtomicExpandPass::run: the cached LibcallLoweringModuleAnalysis is required
            if !libcall_lowering_info_cached fatal("'LibcallLoweringModuleAnalysis' analysis required");
            if tti_get(f).kind != .X86 fatal("atomic-expand: a target machine (x86 target triple) is required");
            return atomic_expand_run(f);
        case .CODEGENPREPARE;
            // CodeGenPreparePass::run needs the TargetMachine and a cached ProfileSummaryAnalysis
            if tti_get(f).kind != .X86 fatal("codegenprepare: a target machine (x86 target triple) is required");
            if psi_cached_or_null() == null fatal("this pass requires the profile-summary module analysis to be available");
            pa := codegenprepare_run(f);
            if pa.all return pa;
            return PRESERVE_NONE;   // PA.preserve<TargetLibraryAnalysis>() / <TargetIRAnalysis>() only
        case .EXPAND_REDUCTIONS; return expand_reductions_run(f);
        case .UNREACHABLEBLOCKELIM; return unreachable_block_elim_run(f);
        case .CONSTHOIST; return consthoist_run(f);
        case .PARTIALLY_INLINE_LIBCALLS; return partially_inline_libcalls_run(f);
        case .CHR; return chr_run(f);
        case .MLDST_MOTION; return mldst_motion_run(f, node.name);
        case .SPECULATIVE_EXECUTION; return speculative_execution_run(f, node.name);
        case .CALLSITE_SPLITTING; return callsite_splitting_run(f);
        case .CORO_ELIDE; return coro_elide_run(f);
        case .ANNOTATION_REMARKS; return annotation_remarks_run(f);
        case .INJECT_TLI_MAPPINGS; return inject_tli_mappings_run(f);
        case .REPLACE_WITH_VECLIB; return replace_with_veclib_run(f);
        case .EE_INSTRUMENT; return ee_instrument_run(f, node.name);
        case .TSAN; return tsan_run(f);
        case .WIN_EH_PREPARE; return win_eh_prepare_run(f, node);
        case .OBJC_ARC; return objc_arc_run(f);
        case .OBJC_ARC_CONTRACT; return objc_arc_contract_run(f);
        case .OBJC_ARC_EXPAND; return objc_arc_expand_run(f);
        case .PA_EVAL; return pa_eval_run(f);
        case .PLACE_SAFEPOINTS; return place_safepoints_run(f);
        case .KCFI; return kcfi_run(f);
        case .STACK_PROTECTOR; return stack_protector_run(f);
        case .SAFE_STACK; return safe_stack_run(f);
        case .LOWER_ALLOW_CHECK; return lower_allow_check_run(f, node.name);
        case .BOUNDS_CHECKING; return bounds_checking_run(f, node.name);
        case .VERIFY_SAFEPOINT_IR; return safepoint_ir_verifier_run(f);
        case .LOOP_SINK; return loop_sink_run(f);
        case .TRANSFORM_WARNING; return transform_warning_run(f);
        case .DROP_UNNECESSARY_ASSUMES; return drop_unnecessary_assumes_run(f, node.name);
        case .JUMP_TABLE_TO_SWITCH; jtts_in_lto = node.in_lto; return jump_table_to_switch_run(f);
        case .MOVE_AUTO_INIT; return move_auto_init_run(f);
        case .ALIGNMENT_FROM_ASSUMPTIONS; return alignment_from_assumptions_run(f);
        case .LIBCALLS_SHRINKWRAP; return libcalls_shrinkwrap_run(f);
        case .REASSOCIATE; return reassociate_run(f);
        case .CONSTRAINT_ELIMINATION; return constraint_elimination_run(f);
        case .AGGRESSIVE_INSTCOMBINE; return aggressive_instcombine_run(f);
        case .VECTOR_COMBINE; return vector_combine_run(f, node.early_folds_only);
        case .SLP_VECTORIZER; return slp_vectorizer_run(f);
        case .LOOP_UNROLL; return loop_unroll_run(node, f);
        case .LOOP_VECTORIZE; return loop_vectorize_run(f, node.name);
        case .BREAK_CRIT_EDGES; return break_crit_edges_run(f);
        case .MEM2REG; return mem2reg_run(f);
        case .INSTSIMPLIFY; return instsimplify_run(f);
        case .DSE; return dse_run(f);
        case .MEMCPYOPT; return memcpyopt_run(f);
        case .SROA; return sroa_run(f, node.name);
        case .GVN; return gvn_run(f, node.name);
        case .NEWGVN; return newgvn_run(f);
        case .GVN_SINK; return gvn_sink_run(f);
        case .GVN_HOIST; return gvn_hoist_run(f);
        case .EARLY_CSE; return early_cse_run(f, node.name);
        case .SCCP; return sccp_run(f);
        case .MERGEICMPS; return mergeicmps_run(f);
        case .DFA_JUMP_THREADING; return dfa_jump_threading_run(f);
        case .PRINT_PREDICATE_INFO; return print_predicate_info_run(f);
        case .INSTCOMBINE; return instcombine_run(f, node.name);
        case .REDUNDANT_DBG_INST_ELIM; return redundant_dbg_inst_elim_run(f);
        case .DECLARE_TO_ASSIGN; return declare_to_assign_run(f);
        case .SIMPLIFYCFG; return simplifycfg_run(node, f);
        case .LOOP_ADAPTOR; return run_loop_adaptor(cast(s32) (node - pipeline.nodes.data), f);
        case .AA_EVAL;
            sb: String_Builder; sb.allocator = temp;
            aa_eval_run(f, aa_eval_counts_for(node), *sb);
            write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
            return PRESERVE_ALL;
        case .PRINT_SCEV; scev_printer_run(f); return PRESERVE_ALL;
        case .VERIFY_SCEV; scev_verifier_run(f); return PRESERVE_ALL;
        case .PRINT_LOOPS;
            sb: String_Builder; sb.allocator = temp;
            print_to_builder(*sb, "Loop info for function '%':\n", vname(f));
            li_print(get_loop_info(f), *sb);
            write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
            return PRESERVE_ALL;
        case .PRINT_CYCLES;
            sb: String_Builder; sb.allocator = temp;
            print_to_builder(*sb, "CycleInfo for function: %\n", vname(f));
            ci_print(get_cycle_info(f), *sb);
            write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
            return PRESERVE_ALL;
        case .LOOP_SIMPLIFY; return loop_simplify_run(f);
        case .LCSSA; return lcssa_run(f);
        case .PRINT_MEMORYSSA; mssa_printer_run(f, true); return PRESERVE_ALL;
        case .PRINT_MEMORYSSA_NO_OPT; mssa_printer_run(f, false); return PRESERVE_ALL;
        case .PRINT_MEMORYSSA_WALKER; mssa_walker_printer_run(f); return PRESERVE_ALL;
        case .VERIFY_MEMORYSSA; mssa_verifier_run(f); return PRESERVE_ALL;
        case .PRINT_LVI; return print_lazy_value_info_run(f);
        case .CVP; return cvp_run(f);
        case .JUMP_THREADING; return jump_threading_run(f);
        case .PRINT_BPI; return print_branch_prob_run(f);
        case .PRINT_BFI; return print_block_freq_run(f);
        case .PRINT_ASSUMPTIONS; return print_assumptions_run(f);
        case .PRINT_PHI_VALUES; return print_phi_values_run(f);
        case .PRINT_MEM_DEREFS; return print_mem_derefs_run(f);
        case .PRINT_MUST_EXECUTE; return print_must_execute_run(f);
        case .MAKE_GUARDS_EXPLICIT; return make_guards_explicit_run(f);
        case .IRCE; return irce_run(f);
        // jai_extras_b
        case .LOWER_SWITCH; return lower_switch_run(f);
        case .UNIFY_LOOP_EXITS; return unify_loop_exits_run(f);
        case .FIX_IRREDUCIBLE; return fix_irreducible_run(f);
        case .STRUCTURIZECFG; return structurizecfg_run(f, node);
        case .PRINT_REGIONS; return print_regions_run(f);
        case .SCALARIZER; return scalarizer_run(f, node);
        case .LOWER_MATRIX_INTRINSICS; return lower_matrix_intrinsics_run(f, node);
        case .SCALARIZE_MASKED_MEM_INTRIN_OPT; return scalarize_masked_mem_intrin_opt_run(f);
        case .LOWER_GUARD_INTRINSIC; return lower_guard_intrinsic_run(f);
        case .LOWER_WIDENABLE_CONDITION; return lower_widenable_condition_run(f);
        case .GUARD_WIDENING; return guard_widening_run(f);
        case .LOOP_FUSE; return loop_fuse_run(f);
        case .LOOP_VERSIONING; return loop_versioning_run(f);
        case .HARDWARE_LOOPS; return hardware_loops_run(node, f);
        // jai_extras_d
        case .LOAD_STORE_VECTORIZER; return load_store_vectorizer_run(f);
        case .NARY_REASSOCIATE; return nary_reassociate_run(f);
        case .SEPARATE_CONST_OFFSET; return separate_const_offset_run(node, f);
        case .SLSR; return slsr_run(f);
        case .LOWER_ATOMIC; return lower_atomic_run(f);
        case .LOWER_INVOKE; return lower_invoke_run(f);
        case .INDIRECTBR_EXPAND; return indirectbr_expand_run(f);
        case .INTERLEAVED_ACCESS; return interleaved_access_run(f);
        case .INSTNAMER; return instnamer_run(f);
        case .STRIP_CONVERGENCE_INTRINSICS; return strip_convergence_intrinsics_run(f);
        case .REG2MEM; return reg2mem_run(f);
        case .NORMALIZE; return normalize_run(f, node);
        case .PRINT_STACK_SAFETY_LOCAL; return print_stack_safety_local_run(f);
        case .LINT; return lint_run(f, node.name == "lint<abort-on-error>");
        case .PRINT_FUNC_PROPERTIES; return print_func_properties_run(f);
        case .PRINT_STACK_LIFETIME; return print_stack_lifetime_run(f, node.name == "print<stack-lifetime><must>");
        case .INFER_ADDRESS_SPACES; return infer_address_spaces_run(f);
        case .EXPAND_IR_INSTS; return expand_ir_insts_run(f);
        case .SANDBOX_VECTORIZER; return sandbox_vectorizer_run(f);
    }
    fatal("internal: '%' is not a function pass", node.name);
    return PRESERVE_NONE;
}

// ---------------------------------------------------------------- opt's main

opt_level_flag: string;      // opt -O0 .. -O3 (-Os / -Oz are rejected by parseOptLevel)
jai_print_pipeline := false;   // -jai-print-pipeline: print the parsed pipeline like -print-pipeline-passes and stop

opt_disable_verify := false;   // -disable-verify
opt_verify_each := false;      // -verify-each

opt_main :: () {
    tool_name = "opt";
    args := get_command_line_arguments();
    input := "";
    output := "-";
    passes := "";
    disable_output := false;
    have_passes := false;
    i := 1;
    while i < args.count {
        a := args[i];
        i += 1;
        if a == "-S" continue;
        // -f (write binary output to a terminal) and -emulated-tls (a TargetOptions flag of the code generator) do
        // not change what opt's IR passes do
        if a == "-f" || a == "--f" || a == "-emulated-tls" || a == "--emulated-tls" continue;
        if a == "-o" { if i >= args.count fatal("-o needs a file"); output = args[i]; i += 1; continue; }
        // cl::list / value-required options also take their value from the next argument
        if a == "-disable-builtin" || a == "--disable-builtin" || a == "-enable-builtin" || a == "--enable-builtin" ||
           a == "-internalize-public-api-list" || a == "--internalize-public-api-list" ||
           a == "-internalize-public-api-file" || a == "--internalize-public-api-file" ||
           a == "-force-attribute" || a == "--force-attribute" || a == "-force-remove-attribute" || a == "--force-remove-attribute" ||
           a == "-summary-file" || a == "--summary-file" {
            if i >= args.count fatal("option % needs a value", a);
            if !parse_cl_opt(tprint("%=%", a, args[i])) fatal("unsupported option '%'", a);
            i += 1;
            continue;
        }
        if san_takes_value(a) {   // sanitizer_common.jai: sanitizer options with a value written `-name value`
            if i >= args.count fatal("option % needs a value", a);
            if !parse_cl_opt(tprint("%=%", a, args[i])) fatal("unsupported option '%'", a);
            i += 1;
            continue;
        }
        if scalar_misc_takes_value(a) || profile_takes_value(a) || extras_d_takes_value(a) || remarks_takes_value(a) {   // scalar_misc_cl.jai, profile_cl.jai, extras_d_cl.jai: options written `-name value`
            if i >= args.count fatal("option % needs a value", a);
            if !parse_cl_opt(tprint("%=%", a, args[i])) fatal("unsupported option '%'", a);
            i += 1;
            continue;
        }
        if a == "-mtriple" || a == "--mtriple" { if i >= args.count fatal("-mtriple needs a value"); opts.mtriple = args[i]; i += 1; continue; }
        if a == "-disable-output" || a == "--disable-output" { disable_output = true; continue; }
        if begins_with(a, "-passes=") || begins_with(a, "--passes=") {
            eq := find_index_from_left(a, #char "=");
            passes = slice(a, eq + 1, a.count - eq - 1);
            have_passes = true;
            continue;
        }
        if a == "-passes" || a == "--passes" { if i >= args.count fatal("-passes needs a value"); passes = args[i]; i += 1; have_passes = true; continue; }
        if a == "-data-layout" || a == "--data-layout" { if i >= args.count fatal("-data-layout needs a value"); cl_data_layout = args[i]; i += 1; continue; }
        if begins_with(a, "-march=") || begins_with(a, "--march=") { opt_march = slice(a, find_index_from_left(a, #char "=") + 1, a.count - find_index_from_left(a, #char "=") - 1); continue; }
        if begins_with(a, "-data-layout=") || begins_with(a, "--data-layout=") {
            cl_data_layout = slice(a, find_index_from_left(a, #char "=") + 1, a.count - find_index_from_left(a, #char "=") - 1);
            continue;
        }
        if a == "-aa-pipeline" || a == "--aa-pipeline" { if i >= args.count fatal("-aa-pipeline needs a value"); aa_parse_pipeline(args[i]); i += 1; continue; }
        // -verify-each: VerifyInstrumentation verifies the IR after every pass (verifier.jai)
        if a == "-verify-each" || a == "--verify-each" { opt_verify_each = true; continue; }
        // -run-twice only acts in the legacy PM path of optdriver.cpp; with -passes / -O# (NewPMDriver) it is ignored
        if a == "-run-twice" || a == "--run-twice" continue;
        // -disable-verify: opt does not verify its input and output
        if a == "-disable-verify" || a == "--disable-verify" { opt_disable_verify = true; continue; }
        // optdriver.cpp: "if (!DisableDITypeMap) Context.enableDebugTypeODRUniquing()"
        if a == "-disable-debug-info-type-map" || a == "--disable-debug-info-type-map" { odr_uniquing_debug_types = false; continue; }
        if begins_with(a, "-aa-pipeline=") || begins_with(a, "--aa-pipeline=") {
            aa_parse_pipeline(slice(a, find_index_from_left(a, #char "=") + 1, a.count - find_index_from_left(a, #char "=") - 1));
            continue;
        }
        if a == "-O0" || a == "-O1" || a == "-O2" || a == "-O3" || a == "-Os" || a == "-Oz" || a == "--O0" || a == "--O1" || a == "--O2" || a == "--O3" || a == "--Os" || a == "--Oz" {
            // optdriver.cpp: -O# is the pipeline "default<O#>"
            if opt_level_flag.count && opt_level_flag != a fatal("Cannot specify multiple -O#");
            opt_level_flag = a;
            continue;
        }
        if a == "-jai-print-pipeline" { jai_print_pipeline = true; continue; }
        if a == "-jai-trace-create-scev" { scev_trace_create = true; continue; }
        if a == "-time-passes" || a == "--time-passes" { time_passes = true; continue; }   // time_passes.jai
        if begins_with(a, "-") && a != "-" {
            if parse_cl_opt(a) continue;
            fatal("unsupported option '%'", a);
        }
        input = a;
    }
    if opt_level_flag.count {
        if have_passes fatal("Cannot specify -O# and --passes=/--foo-pass, use -passes='default<O#>,other-pass'");
        k := find_index_from_left(opt_level_flag, #char "O");
        passes = tprint("default<%>", slice(opt_level_flag, k, opt_level_flag.count - k));
        have_passes = true;
    }
    pgo_resolve_options();   // NewPMDriver.cpp: -cspgo-kind
    root: s32 = -1;
    if have_passes root = parse_pass_pipeline(passes);
    if jai_print_pipeline && root >= 0 {
        sb: String_Builder;
        pb_print_pipeline(root, *sb);
        append(*sb, "\n");
        write_string(builder_to_string(*sb));
        return;
    }
    if input.count == 0 fatal("no input file");
    if input == "-" fatal("reading from stdin is not supported");
    src, ok := read_entire_file(input);
    if !ok fatal("could not open input file '%'", input);
    ir_init();
    ir.module_id = input;
    if time_passes tp_begin("(parse)");
    parse_module(src, input);
    if time_passes tp_end();
    if opts.mtriple.count ir.triple = normalize_triple(opts.mtriple);
    // -march only selects the target of the TargetMachine, which opt creates only for a module with a target triple
    if opt_march.count && ir.triple.count fatal("unsupported option '-march=%' (with a target triple)", opt_march);
    if opt_strip_debug strip_debug_info();   // "Strip debug info before running the verifier"
    // optdriver.cpp: "Immediately run the verifier to catch any problems before starting up the pass pipelines"
    if !opt_disable_verify opt_verify_input(input);
    reset_temporary_storage();   // parsing's and the verifier's scratch
    tti_create_target_machine();
    opt_set_function_attributes();
    if ir.source_filename.count == 0 && !saw_source_filename ir.source_filename = input;
    // optdriver.cpp: AssignGUIDPass and updateVCallVisibilityInModule under -whole-program-visibility
    wpd_opt_startup();
    msa_opt_startup();   // optdriver.cpp: -thinlto-bc module flags
    // NewPMDriver.cpp: -enable-debugify wraps the pipeline in debugify / check-debugify
    dbgify_check_level();
    if dbgify_opts.enable run_debugify_pass();
    if root >= 0 run_module_pm(root);
    // NewPMDriver.cpp: the VerifierPass at the end of the pipeline (unless -disable-verify)
    if !opt_disable_verify run_verifier_pass_module();
    if ctx_has_errors exit(1);   // NewPMDriver: a pass reported an error via LLVMContext::emitError
    if dbgify_opts.enable check_debugify_metadata("", "CheckModuleDebugify");
    defer aa_eval_print_reports();
    tp_report();
    if disable_output return;
    // NewPMDriver.cpp: with -module-summary, AssignGUIDPass runs before PrintModulePass(EmitSummaryIndex)
    if msa_opts.emit_summary_index assign_guid_run();
    release_pass_scratch();   // no pass runs after this: the printer's peak doesn't need the passes' reusable scratch
    if !print_module_to_output(output) fatal("could not write '%'", output);
}
