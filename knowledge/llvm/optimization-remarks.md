# Optimization remarks (`-pass-remarks*`, LLVM 23.1.5)

Facts verified against `opt` 23.1.5 while porting the remarks in impl/jai (`opt_remarks.jai`); the tests are the
`@analysis` lines with remark flags (imported with `harness/run import-llvm --remarks`) plus ad-hoc runs of LLVM's
YAML-only remark tests in text mode.

## Text format and filters

- Each remark is one stderr line `remark: <file>:<line>:<col>: <message>` (`<unknown>:0:0` without a location);
  `DiagnosticInfoOptimizationFailure` prints `warning: ...` the same way. With `-pass-remarks-with-hotness` and a
  known hotness, ` (hotness: N)` is appended. The file is the DIFile's filename only (`getRelativePath`), never
  the directory. A location from a `DISubprogram` (remarks "on a function") uses its **scopeLine**, column 0.
- `-pass-remarks` / `-pass-remarks-missed` / `-pass-remarks-analysis` are POSIX extended regexes matched (not
  anchored: `Regex::match`, a search) against the remark's *pass name* (the `DEBUG_TYPE` / PassName argument, not
  the pipeline name: LoopDeletion's is `loop-delete`, ObjCARC's `objc-arc-opts`, PartialInliner's
  `partial-inlining`, BasicTTI's call remark `TTI`).
- `OptimizationRemarkAnalysis` with the empty pass name (`AlwaysPrint`, LoopDistribute and LoopVectorize when the
  transformation was forced) prints even without any flag. Warnings (`DiagnosticInfoOptimizationFailure`,
  transform-warning, LoopDistribute's "failed explicitly specified loop distribution") always print and get the
  hotness suffix too (they go through `ORE.emit`, except LoopDistribute's, which uses `Ctx.diagnose`: no hotness).
- `-pass-remarks-hotness-threshold=N` drops remarks whose hotness (0 when unknown) is below N; `auto` takes the
  threshold from the ProfileSummaryInfo when one is cached. Verbose remarks (`setIsVerbose`) need a hotness.
- `ore::setExtraArgs()` arguments (GVN's, LoopIdiom's FromBlock/ToBlock) are not printed in text form.

## `ore::NV` formatting (DiagnosticInfo.cpp Argument constructors)

- `Value *`: arguments and globals print their name (minus the `\1` mangling escape); other constants print as an
  operand **without the type** (`7`, `null`); an intrinsic call prints `call <intrinsic name>`; another instruction
  its **opcode name** (`load`, `call`); a `MetadataAsValue` of an MDString its text; **anything else prints
  nothing — a `BasicBlock *` gives an empty string** (PartialInliner's "Failed to extract region at block ").
- `InstructionCost`: `Invalid` or the value; **InstructionCost is fixed point with `CostGranularity = 4`**: dividing
  by an integer keeps quarters, and `print` writes `26.5`, `3.25` (DFAJumpThreading's duplication cost). Comparisons
  with integer thresholds happen in quarters.
- `float`: `llvm::to_string(float)` = `%e` (`2.500000e+01`). `DebugLoc`: `<file>:<line>:<col>` or
  `<UNKNOWN LOCATION>`. Unsigned/`uint64_t`/`size_t`: decimal.

## Hotness: which BFI, and when

- `computeHotness` is `BFI->getBlockProfileCount(region block)` of the **ORE's** BFI: FAM's
  `OptimizationRemarkEmitterAnalysis` (the cached BlockFrequencyAnalysis at the time the pass requested the ORE) or
  an `OptimizationRemarkEmitter(F)` built on the spot, which computes its own BFI from a fresh DominatorTree /
  LoopInfo / BranchProbabilityInfo (no TLI) **at construction**.
- **`BlockFrequencyInfoImpl::getNode` indexes by `BasicBlock::getNumber()`** (`Nodes[BlockNumber]`, an invalid node
  = frequency 0 past the end; the epoch assert is debug-only). A BFI kept while the pass changes the CFG answers for a
  block by the number the block has *now*: new blocks get numbers past the old ones (frequency 0), and a block moved
  into another function by CodeExtractor is renumbered there (`newFuncRoot` = 0, the moved blocks 1, 2, ...), so
  HotColdSplit's "split cold code" remark reports the frequency of whatever block had that number in the original
  function (coldentrycount.ll: 94, the *hot* block's count). Verified with hand-written variants.
- Passes whose ORE is built before the transformation and used after it (LoopUnrollPass's FAM ORE across runtime
  unrolling, LoopDistribute, JumpTableToSwitch, InstCombine, LoopFuse, DFAJumpThreading's `ORE(&F)`,
  LoopInterchange, LoopUnrollAndJam, LoopDeletion, LoopVersioningLICM) report pre-transformation frequencies.
  PartialInliner builds a **new** `ORE(Caller)` per call site, so the second call site of the same caller sees the
  CFG after the first inlining (PartialInlineEntryUpdate.ll). CoroAnnotationElide uses the *callee's* ORE for a
  remark on the caller (by block number).

## Per-pass notes

- **IROutliner** emits "outlined N regions ..." *before* `deduplicateExtractedSections` (the region's front
  instruction still has its debug location there; moveFunctionData drops it afterwards).
- **Annotation2Metadata changes the IR only when remarks for `annotation-remarks` are enabled**
  (`allowExtraAnalysis`): `!annotation` metadata from `llvm.global.annotations` on every instruction of the
  annotated functions.
- **OpenMPOpt / Attributor**: `emitRemark` appends ` [OMPnnn]` to remarks whose name starts with `OMP`; the
  Attributor emits only with an `OREGetter` (AttributorPass, AttributorCGSCCPass, OpenMPOpt — not AttributorLight)
  and with `AC.PassName` as the pass name (`attributor` / `openmp-opt`). `analysisGlobalization` (OMP112) runs only
  when `isAnyRemarkEnabled("openmp-opt")`.
- **LoopVectorize** tags loops with `llvm.loop.vectorize.body` / `.epilogue` only when the ORE is enabled, and
  `allowExtraAnalysis` makes legality run every check: remark flags change the IR there.
- **SampleProfile coverage** (`-sample-profile-check-{record,sample}-coverage`): `warning: <file>:<line>: U of T
  available profile records (P%) were applied` (`DiagnosticInfoSampleProfile`, file = the subprogram's filename,
  line = its line); `computeCoverage(unsigned, unsigned)` truncates sample totals to 32 bits.
- **MisExpect** (lower-expect frontend checks, sample-profile backend checks) emits remark `misexpect` with
  `Annotation was correct on 0.50% (10 / 2000) of profiled executions.` and, with `-pgo-warn-misexpect`, the
  warning `<loc>: 0.50% (10 / 2000)`.
- **TailCallElim**'s readnone remark fires for calls whose `Arg.getUser()` (the call itself) is neither a constant
  nor an argument — i.e. only for calls without arguments.
