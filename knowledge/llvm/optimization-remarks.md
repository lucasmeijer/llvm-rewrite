# Optimization remarks (`-pass-remarks*`, LLVM 23.1.5)

Facts verified against `opt` 23.1.5 while porting the remarks in impl/jai (`opt_remarks.jai`); the tests are the
`@analysis` lines with remark flags (imported with `harness/run import-llvm --remarks`), the `@opt-files` lines that
write YAML remark files, plus ad-hoc runs of LLVM's YAML-only remark tests.

## Text format and filters

- Each remark is one stderr line `remark: <file>:<line>:<col>: <message>` (`<unknown>:0:0` without a location);
  `DiagnosticInfoOptimizationFailure` prints `warning: ...` the same way. With `-pass-remarks-with-hotness` and a
  known hotness, ` (hotness: N)` is appended. The file is the DIFile's filename only (`getRelativePath`), never
  the directory. A location from a `DISubprogram` (remarks "on a function") uses its **scopeLine**, column 0.
- `-pass-remarks` / `-pass-remarks-missed` / `-pass-remarks-analysis` are POSIX extended regexes matched (not
  anchored: `Regex::match`, a search) against the remark's *pass name* (the `DEBUG_TYPE` / PassName argument, not
  the pipeline name: LoopDeletion's is `loop-delete`, ObjCARC's `objc-arc-opts`, PartialInliner's
  `partial-inlining`, BasicTTI's call remark `TTI`, LoopVectorize's "Multi-use reduction with predicate ..."
  missed remark `vplan` (VPlanConstruction.cpp's DEBUG_TYPE: `-pass-remarks-missed=loop-vectorize` does not show
  it; select-smin-last-index.ll)).
- `OptimizationRemarkAnalysis` with the empty pass name (`AlwaysPrint`: LoopDistribute when the distribution was
  forced) prints even without any flag. LoopVectorize 23.1.5 never uses it (no `vectorizeAnalysisPassName` any
  more; grep of lib/Transforms/Vectorize): its analysis remarks, the copied LAA report included, are `loop-vectorize`. Warnings (`DiagnosticInfoOptimizationFailure`,
  transform-warning, LoopDistribute's "failed explicitly specified loop distribution") always print and get the
  hotness suffix too (they go through `ORE.emit`, except LoopDistribute's, which uses `Ctx.diagnose`: no hotness).
- `-pass-remarks-hotness-threshold=N` drops remarks whose hotness (0 when unknown) is below N; `auto` takes the
  threshold from the ProfileSummaryInfo when one is cached. Verbose remarks (`setIsVerbose`) need a hotness.
- `ore::setExtraArgs()` arguments (GVN's, LoopIdiom's FromBlock/ToBlock) are not printed in text form.

## YAML remark files (`-pass-remarks-output=<file>`)

Verified byte for byte with impl/jai's writer (`@opt-files` lines of GVN/opt-remarks.ll,
LoopVectorize/memory-dep-remarks.ll, LoopTransformWarning/*, plus ad-hoc sweeps of whole test directories and the
`-g` e2e corpus comparing the files).
- **A remark streamer takes every remark**: `LLVMContext::diagnose` hands each `DiagnosticInfoOptimizationBase` to
  the streamer *before* the `-pass-remarks*` filters, so the file gets passed/missed/analysis remarks of every
  pass, and verbose remarks too (the verbose check is in the stderr filter). Only `-pass-remarks-filter` (a regex
  on the pass name) and the hotness threshold (checked in `ORE::emit`, before diagnose) drop remarks.
  `DiagnosticInfoMisExpect` warnings are not optimization remarks and never reach the file.
- The streamer also makes `ORE::enabled()` and `allowExtraAnalysis()` true for every pass (extra analysis, LV's
  loop tagging), **but not** the places that ask the DiagnosticHandler directly: the inliner passes an ORE to
  `getInlineCost` only when `isMissedOptRemarkEnabled("inline")` (so the inline-cost remarks and the full cost
  computation need the stderr flag), likewise the PartialInliner, InlineOrder, OpenMPOpt's `remarksEnabled()`
  (`isAnyRemarkEnabled`), WholeProgramDevirt's `areRemarksEnabled` (`DI.isEnabled()`: with only a file, WPD
  emits no remarks at all).
- Remark pass names the text filters hide (a regex search matches both): SampleProfileLoaderBaseImpl.h's
  AppliedSamples remarks are `sample-profile-impl`; with `-annotate-inline-phase` the inline advisor's NotInlined /
  Inlined remarks are `<main|prelink|postlink>-<cgscc-inline|early-inline|always-inline|module-inline>` (an
  `inliner-wrapper` from the pass registry has `InlineContext{}` = `main-always-inline`; a standalone `inline`
  pass owns a `main-cgscc-inline` advisor), mandatory "AlwaysInline" remarks stay `inline`; with
  `-annotate-sample-profile-inline-phase` the sample loader's are `<phase>-sample-profile-inline`.
- A remark built without `<<` (ctx-instr-lower's Entrypoint, hwasan's ignoreAccess) has no `Args` key at all.
  `NV(Key, BasicBlock *)` is an empty value without a location; `NV(Key, bool)` is `true`/`false`; `NV(Key, float)`
  `%e`; `NV("text")` with one argument is a `String` argument. LoopDistribute's forced "failed explicitly
  specified" warning goes through `Ctx.diagnose` but is a DiagnosticInfoOptimizationBase: it is in the file with
  `Pass: ''` and `Name: ''`.
- The file is created (empty) when opt starts, even if no remark is emitted. Format (`yaml::Output`, wrap column 70):
  one document per remark, `--- !Passed|!Missed|!Analysis|!AnalysisFPCommute|!AnalysisAliasing|!Failure`, then
  `Pass`, `Name`, optional `DebugLoc` (a flow mapping `{ File: f, Line: n, Column: c }`; when the column passes 70
  before `Line`/`Column`, it wraps to a new line indented to the `{` plus two spaces), `Function` (name without the
  `\1` escape), optional `Hotness`, `Args` (omitted when empty), `...`. Keys are padded to 16 columns (`Pass:` and
  12 spaces; one space for longer keys). Each argument is `  - <Key>: <value>` with its own optional
  `    DebugLoc:` (from `NV(Key, Instruction *)`'s DebugLoc, `NV(Key, Function *)`'s DISubprogram scope line with
  column 0, `NV(Key, DebugLoc)`). Values are quoted by `yaml::needsQuotes`: single quotes for leading/trailing
  spaces, numbers/bools/null, a leading indicator, any character outside `[A-Za-z0-9_^.,- \t]` (so `/` too);
  double quotes with `\n`-style escapes for control characters. A value with more than one `\n` is a block scalar.
- Every `<<` is its own argument: `R << "a" << NV("K", v) << "b"` gives three `Args`; adjacent C string literals are
  one. A remark built from another (`OptimizationRemarkAnalysis(Pass, Prepend, Orig)`, LV's copy of the LAA report)
  keeps the original's remark name, location and argument list.
- `<< S` with an empty StringRef is still an argument: LV's `Vectorized` remark of an innermost loop
  (`<< "vectorized " << LoopType << "loop (vectorization width: "`, LoopType "") has `- String: ''` between the
  two (verified with LLVM's opt on a vectorized loop; goose remarks.goose matches). `NV` numbers are numeric
  strings, so they are single-quoted (`VectorizationFactor: '4'`).
- GVN's `LoadClobbered` remarks of one non-local load come in MemDep's NonLocalDepInfo order, sorted by
  `BasicBlock *`: their order in the file (the `ClobberedBy` locations differ) is the blocks' address order.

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
