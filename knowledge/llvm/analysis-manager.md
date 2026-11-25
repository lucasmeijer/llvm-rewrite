# The analysis managers: how long analysis results live

Facts about LLVM 23.1.5's FunctionAnalysisManager / ModuleAnalysisManager (llvm/include/llvm/IR/PassManager.h,
PassManagerImpl.h, lib/IR/PassManager.cpp) that change optimized output, for implementations that cache analyses.

## Results persist across adaptors

- A function analysis result lives until `invalidate(F, PA)` drops it, also across separate `function(...)`
  adaptors and across module passes that preserve FunctionAnalysisManagerModuleProxy. A later pass on F gets the
  cached result, which may be *stale but kept up to date* (and so differ from a recomputation):
  - ScalarEvolution kept by indvars: `function(loop(indvars,loop-deletion)),function(loop-unroll<O2>)` unrolls
    with the cached trip count (tests/pass/pass-manager/scev-cached-across-adaptors.ll; differs from
    `invalidate<scalar-evolution>` in between). See also scalar-evolution.md.
  - MemorySSA kept by early-cse<memssa>: `function(early-cse<memssa>),function(print<memoryssa>)` prints the
    access ids of the updated result, with gaps (tests/pass/pass-manager/mssa-cached-across-adaptors.ll).
  - BranchProbabilityInfo kept by instcombine, though it changed the branch condition (next section).
- ModuleToFunctionPassAdaptor returns `preserveSet<AllAnalysesOn<Function>>` + the proxy (PassManager.cpp:146):
  the per-function invalidation already happened after each pass.

## Who drops what (each analysis's `invalidate()`)

- DominatorTree, PostDominatorTree, LoopInfo, CycleInfo, BranchProbabilityInfo, BlockFrequencyInfo: kept if
  preserved, `AllAnalysesOn<Function>` or `CFGAnalyses` is (Dominators.cpp:114, LoopInfo.cpp:905,
  CycleAnalysis.cpp:25, BranchProbabilityInfo.cpp:1305, BlockFrequencyInfo.cpp:175). So BPI/BFI survive every
  CFG-preserving pass even when branch conditions change: `function(require<branch-prob>),function(instcombine),
  function(print<branch-prob>)` prints 50% for an `icmp sgt 0, %x` that instcombine turned into `icmp slt %x, 0`
  (37.5% when recomputed) (tests/pass/pass-manager/bpi-kept-with-cfg.ll).
- ScalarEvolution: dropped if not preserved, or if AssumptionCache, DominatorTree or LoopInfo is invalidated
  (ScalarEvolution.cpp:15156). MemorySSA: if not preserved, or AAManager or DominatorTree is (MemorySSA.cpp:2376).
  LazyValueInfo: only if not preserved. LoopAccessInfoManager: if not preserved, or AA, SCEV, LoopInfo or DT is.
- AAManager (AAResults::invalidate): stateless, so only `abandon<AAManager>` (`invalidate<aa>`) or an invalidated
  dependency drops it; BasicAA depends on the DominatorTree (and the AssumptionCache), so AA goes with the DT.
  SCEVAA (only with `-aa-pipeline=...,scev-aa`) depends on ScalarEvolution; TBAA and ScopedNoAlias have no
  dependencies. The result's AA list is fixed at creation, which is why the inliner pipeline runs
  `function(invalidate<aa>)` right after `require<globals-aa>` (PassBuilderPipelines.cpp buildInlinerPipeline).
  InstCombinePass::run gets the AAManager (and AC, DT) before its LastRunTracking early exit, so the result exists
  even for skipped runs.
- **AssumptionCache::invalidate always returns false**: no PreservedAnalyses drops it. Only `FAM.clear(F)` does: a
  deleted function (GlobalOpt, the inliners, ArgumentPromotion call `FAM.clear(F, name)`), or a module pass whose PA
  doesn't preserve FunctionAnalysisManagerModuleProxy (`InnerAM->clear()`: every function). So the cache keeps its
  scan-then-registration order across passes, and an assume created by a pass that doesn't call
  `registerAssumption` (loop peeling, JumpThreading's cloning) is never seen by later passes.
  Erased assumes stay in it as null handles (`WeakVH`: deletion nulls them, RAUW does not move them), so
  `assumptions().empty()` stays false. Verified: tests/imported/llvm/Transforms/GVN/critical-edge-split-failure.ll
  under `-O2 -pgo-kind=pgo-instr-gen-pipeline` (drop-unnecessary-assumes keeps a peeled assume that is not in the
  cache) and LICM/assume.ll under `-O2 -profile-context-root=main`; impl/jai rebuilt the cache before and differed. Passes that register:
  InstCombine (builder callback), SimplifyCFG (3 sites), PromoteMemToReg, InlineFunction, LoopRotate, LoopUnroll,
  UnrollRuntime, SimpleLoopUnswitch, AssumeBundleBuilder, VPlan.
- **The AssumptionCache scans lazily**: `AssumptionAnalysis::run` returns an empty cache; `scanFunction` runs on the
  first `assumptions()` / `assumptionsFor()` query, and `registerAssumption` is a no-op before that. So assumes a
  pass inserts before anyone queries (e.g. `salvageKnowledge(I)` without AC in LICM with
  `-enable-knowledge-retention`) are found by the scan, in function order, and then help later queries in the same
  pass (GVN/pr64598.ll under `licm --enable-knowledge-retention`: the salvaged deref assume lets LICM promote).
  Verified with impl/jai (ac_scan in analysis_base.jai).
- GlobalsAA (a module analysis) is stateless too: only an explicit abandon (`invalidate<globals-aa>`) drops it
  (GlobalsModRef.cpp:824).

## Module passes and the proxy

- Module passes that preserve FunctionAnalysisManagerModuleProxy (function analyses are then invalidated per
  function with the same PA): the function and CGSCC adaptors, IPSCCP (also DT, PDT), GlobalOpt (also CFG; its
  ChangedCFGCallback is `FAM.invalidate(F, none())`, which keeps the AssumptionCache, and DeleteFnCallback
  `FAM.clear(F)`), PGOInstrumentationGenCreateVar (also AllAnalysesOn<Function>), Debugify only when applied to
  MachineFunctions (opt's `debugify` clears everything). `grep -rn "FunctionAnalysisManagerModuleProxy>()" lib`
  lists them all. Everything returning `PreservedAnalyses::none()` (inferattrs,
  deadargelim, internalize, globaldce, constmerge, ModuleInlinerPass, ...) clears every function's results, the
  AssumptionCache included.
- AlwaysInlinerPass returns `preserveSet<AllAnalysesOn<Function>>` without the proxy (AlwaysInliner.cpp:298), so
  it clears every function too. ModuleInlinerWrapperPass returns `all()` minus InlineAdvisorAnalysis: its nested
  module pass manager already invalidated.
- CGSCC: FunctionAnalysisManagerCGSCCProxy never clears, it invalidates the SCC's functions with the PA
  (CGSCCPassManager.cpp:694).

## Outer-analysis proxies

- An AAManager result includes GlobalsAA only if GlobalsAA was cached when the result was created
  (AAManager::getModuleAAResultImpl), and then registers an outer invalidation: when GlobalsAA is invalidated, the
  module proxy abandons that function's AAManager (and so its MemorySSA). A function whose AA result was created
  before `require<globals-aa>` doesn't use GlobalsAA until its AA result is recomputed.

- GlobalsAA is stateless for the analysis manager: only `invalidate<globals-aa>` drops it, so the AAManager results
  that registered the outer invalidation stay valid through the whole -O2 pipeline (default-pipelines.md).

## Analyses created as side effects of the pass managers

- **LoopNest** (LoopPassManager::runWithLoopNestPasses, LoopPassManager.cpp:100): before the first loop-nest pass on
  a top-level loop (loop-interchange in `default<O1..O3>`, lnicm, loop-flatten, loop-unroll-and-jam), and again
  after a pass that doesn't preserve LoopNestAnalysis or calls `markLoopNestChanged`, it builds
  `LoopNest::getLoopNest(Root, SE)`. The constructor's getMaxPerfectDepth runs analyzeLoopNestForPerfectNest ->
  Loop::getBounds -> getInductionVariable -> InductionDescriptor::isInductionPHI, which creates SCEVs of the outer
  loop's header phis (and through them their select-like latch phis and branch conditions). Those stay in the cached
  ScalarEvolution: `function(loop(loop-interchange),loop-vectorize)` on
  tests/imported/llvm/Transforms/LoopVectorize/X86/illegal-parallel-loop-uniform-write.ll (after `-O2
  -pgo-kind=pgo-instr-gen-pipeline -opt-bisect-limit=184`) reuses an existing `add nsw i32 %m, -2` through the
  ExprValueMap only if the LoopNest was built (found with gdb on createSCEV, recipe in scalar-evolution.md).

## Not cached in impl/jai yet

- LoopAccessInfoManager::invalidate keeps the LAIs unless LoopAccessAnalysis is not preserved (and not in
  AllAnalysesOn<Function>) or AA / SCEV / LoopInfo / DT is invalidated. LoopVectorize preserves it (and clears it
  after a loop once anything changed); a pass that returns all() (loop-distribute without a distribution,
  inject-tli-mappings or infer-alignment without a change) passes the LAIs on to the next LAA user. No corpus sweep
  difference is known from computing them again.
