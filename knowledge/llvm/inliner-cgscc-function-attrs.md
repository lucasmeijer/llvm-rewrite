# CGSCC pipeline, FunctionAttrs and the inliner: behaviour that decides output

Verified with the Jai port (impl/jai/src/lazy_call_graph.jai, cgscc_pm.jai, pass_function_attrs.jai, inline_cost.jai,
inline_function.jai, pass_inliner.jai, psi.jai): the sweeps `cgscc(function-attrs)`, `inline`, `always-inline`,
`module-inline`, `require<profile-summary>,cgscc(inline)` and `cgscc(devirt<4>(inline,function(sroa,instcombine)))`
are identical to opt 23.1.5 on every round-tripping corpus file (also with each test's own flags), and 205/233
`::opt` checks of Transforms/Inline pass (the rest are `-O<n>` pipelines or fail loudly).

## Pass structure and analyses

- `-passes=inline` is ModuleInlinerWrapperPass: `cgscc(devirt<4>(inline))` with an InlineAdvisorAnalysis around it;
  `cgscc(inline)` is the bare InlinerPass. Neither *computes* ProfileSummaryInfo: the inliner, the advisor, the
  module inliner and InlineOrder all use `getCachedResult<ProfileSummaryAnalysis>`, so without
  `require<profile-summary>` earlier in the pipeline there is no PSI (no hot/cold call-site thresholds from the
  module summary, no function-entry-count updates). AlwaysInlinerPass uses `getResult`, so it always has a PSI and
  caches it for later passes. (Inliner.cpp:209, InlineAdvisor.cpp:147, AlwaysInliner.cpp:289.)
- With a PSI (even without a module summary) InlineCostCallAnalyzer::updateThreshold treats a callee with the `cold`
  attribute as a cold callee (isFunctionEntryCold), which disables all bonuses and caps the threshold at
  `-inlinecold-threshold`. With PSI null this branch is skipped.
- The cost-benefit analysis only runs with a PSI whose summary is an *instrumentation* profile (or with
  `-inline-enable-cost-benefit-analysis`), a caller with an entry count, a hot call site and a callee with a nonzero
  entry count. The X86 TTI does not override the savings multipliers: both are 8 (the cl::opt default of
  `-inline-savings-profitable-multiplier`, 4, applies only when the option is given).
- `Function::getEntryCount()` ignores `synthetic_function_entry_count` and treats `-1` as no count.

## Profile updates when inlining

- updateCallProfile runs for every inline with a callee entry count. The call-site count is
  `PSI->getProfileCount(CB, CallerBFI)` (the `!prof` total for a sample profile, else BFI's block count = entry count *
  block freq / entry freq, rounded, 128-bit). With no PSI or no BFI (always-inline passes no BFI) the count is 0, so
  the callee's count is unchanged but the *cloned* calls are still scaled by 0/CalleeCount
  (Inline/prof-update-sample-alwaysinline.ll).
- scaleProfData only rewrites "count type" profiles: `VP` value profiles, and a call's `branch_weights` only when it
  is *not* isBranchWeightMD, i.e. has a single weight (MinBWOps = 3 operands counts as branch weights). The rewritten
  node keeps just the name and the first weight (an `expected` origin is dropped); VP counts equal to
  NOMORE_ICP_MAGICNUM (-1) are kept. The vtable load of an indirect call (tryGetVTableInstruction) is scaled too.
- setEntryCount keeps the import GUIDs of the old `function_entry_count` node, deduplicated and sorted.

## Cost analysis details

- CallAnalyzer constant-folds calls with `ConstantFoldCall(&Call, F, Args)` but without a TargetLibraryInfo, so a
  library function (`fabsf(2.0)`) is *not* folded; only intrinsics are. A recursive call to such a function stays a
  recursive call (TailCallElim/inf-recursion.ll with `-passes=inline`).
- A `blockaddress` is not a user of its function in LLVM 23 (it has no operands), so it does not count as a live use
  for isSoleCallToLocalFunction / the dead-function check, and `Value::removeDeadConstantUsers` on the function never
  destroys it: a blockaddress left dead by GlobalOpt erasing its global keeps the block address-taken (SimplifyCFG
  then won't merge it) until GlobalDCE destroys the initializer (GlobalDCE/deadblockaddr.ll at -O2).
- AddReturnAttributes' MayContainThrowingOrExitingCallAfterCB scans with ScanLimit =
  `-max-inst-checked-for-throw-during-inlining` (4) + 1 and `--ScanLimit == 0` fails first: at most 4 instructions
  between the returned call and the `ret`, a 5th makes it give up (Shootout/lists.ll at -O2: no `noundef` on the
  inlined malloc). CallBase::hasRetAttr also looks at the callee's return attributes.
- Static allocas move with `Caller->getEntryBlock().splice(Caller->begin()->begin(), ...)` and byval copies are
  inserted at `Caller->begin()->begin()`; the byval memcpy uses `IRBuilder(InsertBlock, InsertBlock->begin())`. All
  three iterators carry the head bit: the instructions go in front of the debug records at the insertion point.
- AddAlignmentAssumptions (`-preserve-alignment-assumptions-during-inlining`) emits
  `call void @llvm.assume(i1 true) [ "align"(ptr %p, i64 A) ]`: the alignment is always i64.

## CGSCC update details

- DevirtSCCRepeatedPass counts direct and indirect calls through WeakVHs on the call instructions. InstCombine's
  transformConstExprCastCall replaces a call whose result is unused with `ValueHandleBase::ValueIsRAUWd(Caller, NC)`
  (InstCombineCalls.cpp), so the handle follows the new call: no "devirtualized" call appears, and the SCC is not
  re-run. Without that, `devirt<4>` repeats the pipeline and inlines more (Inline/inline-indirect-chain.ll).

## InlineFunction details (verified by the Goose port, impl/goose/src/inline_function.goose)

- BlockFrequencyInfo is cached per function and goes *stale*: the CGSCC inliner invalidates a caller's analyses only
  after all of its calls are processed (Inliner.cpp:547), the module inliner never does. Later cost queries in the
  same caller read the stale BFI; a block it does not know has frequency 0, which makes its call sites *cold*
  (threshold 45). InlineFunction keeps the stale BFI usable: `updateCallerBFI` runs on every inline (IFI.UpdateProfile
  defaults to true, not only with entry counts) and gives each cloned block its callee frequency (the max when
  several callee blocks fold into one clone), scaled so the entry clone gets the call site block's frequency; the
  split-off AfterCallBB gets OrigBB's frequency. The IFI constructor computes the caller's and the callee's BFI
  before inlining. (Inline/nested-inline.ll under both `inline` and `module-inline`.)
- `CallBase::isIndirectCall` is false for any Constant callee, so `call void undef()` is not "originally indirect"
  and gets no `!inline_history` (Inline/pr28298.ll).
- `Function::isIntrinsic()` is name based: a declaration `@llvm.unknown` (no intrinsic ID) is an intrinsic, so its
  calls are not InlinedCallSites and get no `!inline_history` (GVN/intrinsics_in_cg.ll with `module-inline`).
- AddParamAndFnBasicAttributes finds the argument behind an inner call's pointer operand with getUnderlyingObject's
  default MaxLookup = 10 (through launder/strip.invariant.group); with 6 the deeper calls lose `readnone`
  (Inline/launder.invariant.group.ll under `cgscc(devirt<4>(inline,function-attrs))`).
- The lifetime.start markers and llvm.stacksave are built at `FirstNewBlock->begin()`, an iterator with the head
  bit: they go *before* the debug records of the first instruction, and get its debug location
  (Inline/inline-skip-use-empty-alloca.ll).
- PruningFunctionCloner names a cloned terminator before inserting it, so the name is uniqued on insertion with the
  function's symbol table counter; re-creating a call with merged deopt bundles (`CallBase::Create(CB, Bundles)`)
  takes the old name while it is still live, so the new call is `%v.i1` and later uniqued names shift
  (Inline/deopt-bundles.ll).
- Deleting a function runs ~GlobalValue's removeDeadConstantUsers (e.g. `ptrtoint (ptr @f to i64)` left by an
  inlined call's argument), and the blockaddresses of its blocks die with the body (Inline/last-callsite.ll,
  GlobalOpt/2012-05-11-blockaddress.ll with `inline`).
- X86TTIImpl::areInlineCompatible with different features checks every non-intrinsic call of the callee whose
  argument/return types are vectors or aggregates: each ComputeValueVTs leaf must get the same
  `getRegisterTypeForCallingConv(callee CC)` under the caller's and the callee's subtargets
  (Inline/X86/call-abi-compatibility.ll).
- Funclet EH (HandleInlinedEHPad): calls inside an inlined funclet whose unwind destination stays inside the inlinee
  (getUnwindDestToken returns a pad, not ConstantTokenNone) remain calls; the cleanuprets/catchswitches that unwind
  to caller are re-created with the invoke's unwind dest *before* the calls are converted, and their pads are
  memoized as "unwind to caller" so later queries don't see the new edge (Inline/inline-funclets.ll).
- PropagateOperandBundles re-creates every inlined call without a funclet bundle (except nounwind intrinsics that
  can't lower to calls) with `CallBase::Create` + `takeName`: the name is uniqued once while the old call lives,
  which bumps the symbol table's suffix counter.
- CallBase::addOperandBundle (inlineRetainOrClaimRVCalls) does *not* takeName: the new call keeps the uniqued
  `name1` style name.
- A strictfp caller turns the inlinee's FP instructions and FP intrinsics into constrained intrinsics with
  `round.tonearest` (only when the intrinsic has a rounding operand) and `fpexcept.ignore`; the new calls have no
  metadata (no !dbg) and all inlined calls get `strictfp` (Inline/inline-strictfp.ll).
- AttributeFuncs::areInlineCompatible's checkStrictFP rejects a strictfp *callee* in a non-strictfp caller
  (Attributes.cpp:2599); the other direction is allowed (and is what the constrained cloning is for).
- propagateMemProfMetadata walks the whole VMap; the per-entry updates are independent, so iterating the callee's
  instructions in order gives the same result as LLVM's DenseMap order. The CallStackTrie rebuilt from existing
  metadata keeps every cold context's size info (BuiltFromExistingMetadata) and never applies the "mostly cold"
  pruning; caller nodes are visited in `std::map<uint64_t>` (unsigned stack id) order.
- tryPromoteCall in the CGSCC inliner (not the module inliner, which only does it in ctxprof-specialized modules)
  needs ConstantFolding of GEPs whose `inrange` gets re-based by the folded offset (Inline/devirtualize-4.ll).


## InlineFunction details (verified on Transforms/Inline, 2026-11)
- `salvageKnowledge(&CB, AC)` runs after AddAlignmentAssumptions and before cloning, with the caller's
  AssumptionCache when the inliner has one (inline-noalias / arg-attr-propagation with `--enable-knowledge-retention`).
- Strictfp host: PruningFunctionCloner turns FP instructions and the FP intrinsics of ConstrainedOps.def into
  `llvm.experimental.constrained.*` calls (round.tonearest only when the intrinsic takes a rounding mode, always
  fpexcept.ignore; fcmp becomes the quiet `constrained.fcmp`), and adds `strictfp` to every cloned call. The
  `<name>.strict` name it creates is immediately replaced by CloneBlock's `<name><suffix>`.
- tryPromoteCall (Inliner.cpp, on newly inlined indirect calls): vtable load from an alloca'd object whose vtable
  pointer store is found by FindAvailableLoadedValue; then promoteCall (drops !prof and !callees).
- propagateMemProfMetadata walks the ValueMap (DenseMap order), but each cloned call is updated independently, so
  the output does not depend on it. MDNode::concatenate dedups operands (SetVector), and CallStackTrie callers are a
  std::map (sorted by stack id).
- `-cgscc-inline-replay=<file>` (Inliner.cpp, ReplayInlineAdvisor.cpp; verified with tests/fuzz/cgscc-inline-replay.ll
  and an `inline` sweep with an empty replay file, Module scope, AlwaysInline fallback: 0 differs): the replay
  advisor wraps the default advisor of a standalone InlinerPass (built on the first SCC) and of the
  InlineAdvisorAnalysis (`tryCreate`, so also inliner-wrapper and the default pipelines; not module-inline, which
  passes no replay settings). A call site is looked up as `<callee name><formatCallSiteLocation(DebugLoc, format)>`;
  outside the scope (Function scope: callers named in the remarks) or on a miss with fallback Original, the default
  advisor decides. A hit inlines with `InlineCost::getAlways("previously inlined")`, fallback AlwaysInline with
  `getAlways("AlwaysInline Fallback")` (the remark reason), a negative remark or NeverInline is a DefaultInlineAdvice
  without cost: not inlined, no remark. The remark pass name with `-annotate-inline-phase` is
  `main-replay-cgscc-inline` for a standalone pass's replay decisions (and its mandatory advice), else the wrapper's.
  The file is read with line_iterator(SkipBlanks); an unreadable file or a line without callee / caller / call site
  is a fatal usage error.
