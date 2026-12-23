# Compile time (LLVM 23.1.5)

How fast LLVM's own tools are, as a reference for `./harness/run perf`. All numbers are from `harness/run perf --impl
llvm` (with `--instr` for instruction counts) on the 16-core workspace VM; instruction counts are exact (cachegrind),
times approximate.

- **Executed-instruction counts are deterministic.** Two cachegrind runs of `opt -O2` on `tests/perf/compile/lua.ll`
  gave the same count to the instruction (4,540,937,588), so a ratio of counts is a fair comparison even under load.
  Hardware counters are not available: `perf_event_open` fails with `EPERM` in the container.
- **CPU time (user + system) holds up under parallel load; wall time doesn't.** Running `opt -O2` on lua 16 times at
  parallelism 1, 4, 8 and 16 gave median CPU times of 1.06, 1.04, 1.07 and 1.12 s. Up to half the cores the median is
  within a few percent of a solo run, which is why `perf` defaults to `-j` = cores/2.
- **Process startup is ~10 M instructions** for `opt` on an empty module. That's why `perf` subtracts an empty-module
  baseline before fitting scaling exponents; at the smallest sizes it's a large share of the total.
- **Most passes scale linearly on the synthetic shapes** (k between 0.85 and 1.1): parse+print, instcombine,
  early-cse, simplifycfg, mem2reg, sroa, inline, globalopt.
- **`opt -O2` is about quadratic in the number of sequential loops in one function** (`scaling/loops`, k ≈ 1.8–2.1):
  10 → 40 → 160 loops costs 36 M → 258 M → 8,451 M instructions, and 800 loops took 157 s. An implementation matching
  k ≈ 2 there is faithful, not slow. Which pass causes it hasn't been investigated.
- **mem2reg output is quadratic if the number of promoted slots grows with the number of blocks** (every slot needs a
  phi in every join block). The `allocas` shape keeps 32 slots for that reason.
- **Real programs** (`tests/perf/compile/`, pre-pipeline IR from clang): `opt -O2` takes 1–4.6 s and 4.5–17 G
  instructions; `llc -O2` on the optimized IR costs about as much as `opt -O2` itself (0.9–2.8 s).
- **Many assumes about one value are quadratic in LLVM itself.** Analysis/ScalarEvolution/avoid-assume-hang.ll
  inlines 3125 `assume(icmp ne %i.ext, C)` into one loop body; every query about `%i.ext` (computeKnownBits,
  isKnownNonEqual, simplifyICmpWithDominatingAssume, computeConstantRange, SCEV's isLoopBackedgeGuardedByCond) walks
  all of its assumes. `opt -O2` takes ~19 s CPU (release build): indvars 7.4 s, instcombine 6.1 s, gvn 1.4 s,
  instsimplify / loop-instsimplify / early-cse 1.2 s each. With 625 assumes (assume4 instead of assume5) it is
  0.66 s, with 125 0.03 s (k ≈ 2). isValidAssumeForContext's same-block scan
  (isGuaranteedToTransferExecutionToSuccessor over at most 15 instructions) is false for every assume 15 or more
  instructions after the context, whatever the instructions are.
- **llc -O2 computes ReachingDefInfo once per function on x86**, not once per user: X86's ExecutionDomainFix
  (`x86-execution-domain-fix`) requires it and `setPreservesAll()` (include/llvm/CodeGen/ExecutionDomainFix.h), so the
  following `break-false-deps` gets the same result from the legacy pass manager. It is computed even for functions
  where ExecutionDomainFix returns early (no VR128X register used). Verified with callgrind on lua: 504 calls of
  `ReachingDefInfoWrapperPass::runOnMachineFunction` for 504 functions, ~89 M instructions (1.8% of llc -O2).

## Caches LLVM keeps that a port easily misses (found profiling goose, 2026-12-23)

Each of these made a faithful-but-uncached port several times slower on some input; the source line says where
LLVM keeps the cache. Reproducing them changes no output.

- **TargetLibraryInfo: `Function::LibFuncCache`** (TargetLibraryInfo.cpp `getLibFunc(const Function &)`): the
  name lookup is done once per Function (reset when the name changes, Function.cpp `LibFuncCache =
  UnknownLibFunc`); the CallAnalyzer asks it for every call site it visits.
- **`WithCache<const Value *>`** (Analysis/WithCache.h): InstCombinerImpl::visitAdd wraps LHS/RHS once and
  getNoCommonBitsSetResult, computeOverflowForSignedAdd and computeOverflowForUnsignedAdd share their KnownBits
  (computed by the first query; ComputeNumSignBits does not use it). SimplifyDemanded's disjoint-or check and
  foldFBinOpOfIntCasts seed WithCache with KnownBits they already have.
- **LCSSA `LoopExitBlocks`** (LCSSA.cpp, a SmallDenseMap<Loop*, exit blocks>): one map per formLCSSA /
  formLCSSARecursively / formLCSSAForInstructions call, shared through the recursion and the whole worklist.
- **StructLayout member offsets** (DataLayout::getStructLayout caches the layout with every element offset) and
  **StructType's contains-scalable bit** (SCDB_ContainsScalableVector / SCDB_NotContainsScalableVector): BasicAA's
  DecomposeGEPExpression asks for both per GEP index.
- **AssumptionCache affected values** (`assumptionsFor(V)`): queries walk only V's assumptions (the quadratic case
  above is many assumes about one value).
- **TargetIRAnalysis** results never invalidate (TargetTransformInfo::invalidate returns false), so a function's
  subtarget (getSubtargetImpl: five string attributes and a StringMap key) is set up once per function per FAM.
- **AliasScopeTracker::analyse** (InstructionCombining.cpp) and **Instruction::getAAMetadata** return at once when
  the instruction has no metadata other than !dbg.
- Containers that keep big-switch inputs linear: hoistCommonCodeFromSuccessors' UniqueSuccessors (SmallSetVector),
  sinkCommonCodeFromPredecessors' IncomingVals (SmallDenseMap block -> first use) and InstructionsToSink
  (SmallPtrSet). With linear searches instead, a switch with 8000 cases made `-passes=simplifycfg` 1.6x LLVM's
  instructions and `-O2` 3.4x (goose, scaling/switch).
