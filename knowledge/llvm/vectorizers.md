# Vectorizers: VectorCombine, SLPVectorizer (and the TTI queries they share)

Facts about LLVM 23.1.5's vector passes that an implementation needs to match `opt` exactly. Verified against the
source (`llvm/lib/Transforms/Vectorize/*.cpp`) and the imported tests unless stated otherwise.

## InstructionCost (every TTI-driven pass)

Verified from `include/llvm/Support/InstructionCost.h` and `lib/Support/InstructionCost.cpp` (23.1.5), and by jai's
port (`impl/jai/src/tti.jai` `Cost`): print<cost-model> with every `-cost-kind` and the loop-vectorize, slp-vectorizer,
simplifycfg and loop-unroll sweeps with test flags are identical.
- The stored `Value` is 4 x the cost (`CostGranularity = 4`), int64, every operator saturates at INT64_MIN/MAX.
  `InstructionCost(int)` multiplies by 4; `a * b` is `a.V * b.V / 4` (C truncation); `a / b` (two costs, and also
  `cost / unsigned`, which converts the integer first) is `a.V * 4 / b.V`; the member `/= CostType` divides `V`
  directly. So `Cost / 2` keeps the half (prints `8.5`), and so does `Cost * 3 / 4`.
- Fractions come only from divisions: in 23.1.5 X86's AVX512 interleaved load (`NumOfMoves = NumOfResults *
  NumOfShufflesPerResult / 2`), LoopVectorize's block-frequency divisors and `Cost / NumMembers` of interleave
  groups, VPlan's predicated-recipe divisors, VectorCombine's `ShuffleCost * NumUniqueGroups / NumGroups`, the IR
  outliner's `RegionBenefit / NumRegions`, DFAJumpThreading's `NumInsts / CondBranches`, SelectOptimize's
  divideNearest and LoopCacheAnalysis. Integer `unsigned` table entries (`CostTblEntry::Cost`) stay integers until
  converted (`divideCeil(NumMembers * Entry->Cost, Factor)` is unsigned).
- `getValue()` truncates toward zero (callers that store an `unsigned`: CodeMetrics users, getNumberOfParts,
  ConstantHoisting's `addUser`, FunctionSpecialization's `getCostValue`, SelectOptimize's `Scaled64::get`).
- Comparisons are lexicographic on `(State, Value)`: an invalid cost is greater than every valid one, and two
  invalid costs compare by their values (arithmetic keeps updating the value of an invalid cost).
- `map(F)` passes the raw value: PartialInlining's `OverallFunctionCost.map(Cost * MinRegionSizeRatio)` gives a
  threshold of 4 x ratio x the printed cost (float arithmetic, truncated, then converted again).

## VectorCombine

- **It runs without a target too.** `run()` bails only when `TTI.getNumberOfRegisters(getRegisterClassForType(true))`
  is 0. NoTTIImpl answers 8, so a module without a triple is combined with the base cost model
  (TargetTransformInfoImplBase: shuffles, insert/extract, memory ops and reductions cost 1, scalarization overhead 0,
  `getRegisterBitWidth` 32, `getMinVectorRegisterBitWidth` 128). On x86 only `-mattr=-sse` (no SSE1) disables it.
- **Driver order.** One pass over the reachable blocks in layout order (unreachable blocks are skipped, debug and
  pseudo-probe intrinsics too), then the InstructionWorklist (LIFO, `removeOne` may return a nulled slot) until empty;
  a trivially dead instruction taken from the worklist is erased instead of visited. `NextInst` is advanced when the
  recursive dead-instruction deletion erases it. Folds are tried in the fixed order of `FoldInst` (VectorCombine.cpp
  `run`): the first one that returns true wins.
- **`foldExtractedCmps` passes the cost kind as the preferred extract index**: `getShuffleExtract(Ext0, Ext1,
  CostKind)` binds `CostKind` (0 for throughput, 2 for `optsize`) to the `unsigned PreferredExtractIndex` parameter,
  so with equal extract costs an extract from lane 0 (or 2 under optsize) is the one kept. Reproduce it, it changes
  which lane is shuffled.
- **ConstantData has no use list in LLVM 23**: `hasOneUse()` of a `poison`/`undef`/`ConstantInt`/... is false. This
  matters in `foldShuffleOfShuffles` (the fake all-poison inner shuffle: `!OuterV1->hasOneUse()` is true for a poison
  operand, so its "inner cost" — `getInstructionCost` of the poison constant = TCC_Basic = 1 — is added to the new
  cost) and wherever an `m_OneUse` sees a constant.
- `getExtendedReductionCost(..., FastMathFlags(), ...)` passes an engaged `std::optional<FastMathFlags>` with no
  flags, so even integer reductions take `requiresOrderedReduction` = true inside X86's `getArithmeticReductionCost`
  (the ordered, scalarized cost). `getArithmeticReductionCost(..., std::nullopt, ...)` does not.
- `scalarizeOpOrCmp` renames whatever the scalar op folds to (`Scalar->setName(I.getName() + ".scalar")`), which
  can be an existing argument or instruction when InstSimplify returns an operand; `setName` on a constant is a no-op.
- New names: `foldBitOpOfCastops`/`foldBitOpOfCastConstant` name the inner op `<name>.inner` (`.inner` when the
  original is unnamed); scalarized loads are `<extract name>.scalar` and then take the extract's name via
  `replaceValue` (so they end up unnamed when the extract is unnamed: `takeName` drops the target's own name first).
- `foldSelectsFromBitcast` groups the selects in a `DenseMap<Value *, ...>` keyed by the condition and creates one
  vector select per group in map order (pointer hash); the jai port fails loudly when more than one group would be
  transformed.
- The pass's Builder is `IRBuilder<InstSimplifyFolder>` with `SimplifyQuery(DL)` (no TLI/DT/AC/context);
  `vectorizeLoadInsert`, `widenSubvectorLoad`, `foldInterleaveIntrinsics`, `foldDeinterleaveIntrinsics`,
  `shrinkLoadForShuffles` and `shrinkPhiOfShuffles` use a local `IRBuilder<>` (ConstantFolder) instead.

- `m_FNeg` (foldInsExtFNeg) also matches `fsub nsz +0.0, X`: with `nsz` any zero is accepted as the minuend.
- foldSignBitReductionCmp's `isIntN(BitWidth, NumSources * NumElts)` is the *signed* range: a reduce.add over
  `<2 x i2>` (count 2) or `<5 x i3>` (count 5) is not folded (VectorCombine/X86/fold-signbit-reduction-cmp.ll).
- foldSelectShuffle: `checkSVNonOpUses(I)` returns true (= bail out) for a null input or one whose operand 0 type is
  not the shuffle type, so non-shuffle binop operands only survive when they are instructions of that type; and
  `AddShuffleMaskAdjustedCost` computes `ShuffleCost * NumUniqueGroups / NumGroups` on InstructionCost, whose
  division is fixed point (granularity 4), so the costs compared there can be fractional.

## SLPVectorizer (structure facts for porters; from reading SLPVectorizer.cpp of 23.1.5)

- Size and shape: 33.3k lines in one file (+ SLPVectorizer/SLPUtils.cpp). Roughly: helpers and
  `InstructionsState`/`getSameOpcode` (lines 100-1980), the `BoUpSLP` class body with `LookAheadHeuristics`,
  `VLOperands`, `TreeEntry`, the scheduler classes and `BlockScheduling` (1980-6540), then the out-of-line BoUpSLP
  methods: reordering (6600-9600), external uses and `buildTree`/`buildTreeRec`/`getScalarsVectorizationState`/
  `InstructionsCompatibilityAnalysis` (9600-13660), transforms (`transformNodes`, 15111), the cost model
  (`ShuffleCostEstimator` 15729, `getEntryCost` 17029, `getSpillCost`, `getTreeCost` 19859), code generation
  (`ShuffleInstructionBuilder` 22131, `vectorizeTree` 23272-25490), scheduling (25642-26866), minimum bit widths
  (26866-27780), and the pass driver (`SLPVectorizerPass`, 27779-end, with `HorizontalReduction` 29003-31460).
- The pass asks for TLI with `getCachedResult` (it is always cached in practice: ScalarEvolution and BasicAA, which
  are fetched first, require it).
- Defaults that make "simple" bundles complex: copyable elements are on (`-slp-copyable-elements`), loop-aware cost
  scaling by trip counts is on (`-slp-cost-loop-trip-count=2`, `-slp-per-lane-gather-scale`), masked stores are on,
  poor-throughput seeds (`fdiv`/`frem`/`sqrt`-like ops, `-slp-vectorize-poor-throughput`) are on.
- Seed collection: per block in post order (EH pads and blocks ending in `unreachable` skipped), stores grouped in
  a MapVector by `getUnderlyingObject` of the pointer, single-index non-constant-index GEPs by pointer operand; then
  store chains, `vectorizeChainsInBlock` (phis, reductions from phis and from roots without users, inserts,
  compares, non-vectorizable roots, FMA candidates last), GEP indices. Several sort comparators order by
  `Type::getTypeID()` and `Value::getValueID()` (the enum orders of Type.h / Value.def matter, e.g.
  UndefValue < PoisonValue < ConstantAggregateZero < ... < Argument < BasicBlock < ... < Instruction+opcode) and by
  dominator-tree DFS-in numbers (`DT->updateDFSNumbers()` is called first).
- `VLOperands::getBestLaneToStartReordering` keys a MapVector by a `hash_combine` of
  `(OpIdx + 1) * (ValueID + 1)` per operand; only equality of those hashes matters, so a port can key by the exact
  sequence instead of reproducing `hash_combine`.
- X86 target facts the SLP port relies on (X86TargetTransformInfo.h/.cpp): `preferAlternateOpcodeVectorization()`
  is **false** on X86 (true in the base), so split-vectorize nodes (canBuildSplitNode) are built for alternating
  bundles of more than 4 lanes; `isLegalStridedLoadStore` and `isLegalInterleavedAccessType` are the base `false`
  (no strided load/store nodes, no store interleave factor); `isLegalAltInstr` only accepts fsub/fadd alternation
  on float (SSE3, VF % 4 == 0) and double (SSE3, VF % 2 == 0).
- `getStoreMinimumVF` (BasicTTIImpl) uses `TLI->isOperationCustom(ISD::STORE, VT)`, which has **no** type-legality
  check (unlike isOperationLegal): X86 marks stores of v2i8/v4i8/v8i8/... Custom, so the VF halves down to 2 and
  4 x i8 store chains are tried.
- `getVectorCallCosts` retries an over-limit intrinsic cost with argument-aware IntrinsicCostAttributes; that query
  is not type-based, so BasicTTI recomputes the scalarization overhead from the arguments and ignores the
  ScalarLimit it was given (e.g. `powi(x, %n)` costs 10 for v4f32 instead of 10000 + 4).
- `HorizontalReduction::optimizeReducedVals` calls `buildInstructionsState(Ops, R, true, true)` with a
  "TryCopyableElementsVectorization" comment, but the two bools bind to WithProfitabilityCheck and
  SkipSameCodeCheck.
- `areAllUsersVectorized(I, VectorizedVals)`: with a non-null set, `hasOneUse()` only counts when `I` itself is in
  the set; the users are always checked with isVectorized / isVectorLikeInstWithConstOps / gathered extracts.
- Order-sensitive containers: `reorderBottomToTop`'s PriorityQueue (equal user indices: libstdc++ heap order decides
  OrdersUses' insertion order and so ties), `computeMinimumValueSizes`' `ExtraBitWidthNodes` (DenseSet<unsigned>:
  begin() is bucket order, hash = key * 37 in 64 buckets), `collectUserStores` (DenseMap keyed by pointers: hash
  order). The collectUserStores order is only read by reorderTopToBottom's OrdersUses (ExternalUserReorderMap), so
  the jai port picks an order and recomputes the chosen best order for every permutation of each ambiguous list,
  failing loudly only if the choice differs (sqlite3.ll -O2 has several groups but one answer; LLVM's output is the
  same with very different heap layouts, e.g. `GLIBC_TUNABLES=glibc.malloc.mmap_threshold=4096`).
- VectorInstrContext hints only reach BasicTTI's getVectorInstrCost, which ignores them: on X86 they do not change
  any cost.

- **`m_SMax` / `m_SMin` / `m_UMax` / `m_UMin` match only the intrinsics in LLVM 23** (PatternMatch.h 2850-2867), not
  `select (icmp)` patterns. So `HorizontalReduction::getRdxKind` classifies a `select(icmp ult a, b), a, b` chain only
  through its own select fallback, which requires the non-compared operands to be identical extractelements: plain
  select-based min/max chains are *not* reductions (verified with an assertions opt: matchAssociativeReduction fails
  on SLPVectorizer/X86/vectorize-reorder-reuse.ll). The same holds for computeMinimumValueSizes' IsSignedCmp.
- `canConvertToFMA`'s `CheckForContractable` lambda captures the fadd's InstructionsState `S`; when it is applied to
  the fmul operands, `S.getMatchingMainOpOrAltOp(fmul)` is null, so every fmul is skipped and the check passes
  whatever the fmuls' flags are (only the fadds need `contract`). This decides FMA candidates in the driver and
  `getNumScalarInsts`.
- `TTI::getNumberOfParts` (BasicTTIImpl) is `ceil(N / legal subvector elements)` for a non-power-of-2 fixed vector
  whose legal type has the same element type, not the legalization split count: `<6 x i64>` on SSE2 is 3 parts (the
  split count is 4). SLP's `::getNumberOfParts` then accepts it (6 % 3 == 0), which changes how gathers are sliced.
- getTreeCost returns early, before any external-use extract cost, when `Cost >= -SLPCostThreshold` and no external
  user is an insertelement (and when the cost is >= 100 over the threshold on small trees); calculateTreeCost...
  scales node costs by loop trip counts (`-slp-cost-loop-trip-count=2` for unknown trip counts, products over the
  loop nest), and gathers by the per-lane average (`-slp-per-lane-gather-scale`). Verified tree by tree against
  `-debug-only=SLP` of an assertions opt on the whole corpus.
- Debugging without a debug build: `-pass-remarks=slp-vectorizer -pass-remarks-missed=slp-vectorizer` prints the
  cost of vectorized lists/stores/reductions and of rejected lists. An assertions build of opt 23.1.5 (for
  `-debug-only=SLP`) is at /persistent/llvm-rewrite/llvm-23.1.5-assert/bin/opt (impl/jai/tools/build_llvm_assert.sh).

- SLP's driver reaches BoUpSLP or HorizontalReduction for almost every function with arithmetic: every
  instruction without users (stores, void calls, returns through the post-process sets) sends its operands to
  vectorizeRootInstruction, whose queue walk calls HorizontalReduction::matchAssociativeReduction on every binop,
  select or min/max intrinsic up to `-slp-recursion-max-depth` (12) levels deep in the same block. Over the corpus
  only ~30% of files (33% of functions) never get there (measured with goose's driver-only port, which fails
  loudly at those entries).
- `getAggregateSize` reads `getElementType(0)` of an empty struct (out of bounds) for `insertvalue` chains of
  `{}` fields; `vectorizeInsertValueInst` checks `canMapToVector` first, which rejects empty types
  (SLPVectorizer/empty-struct.ll).

- `isUndefVector<IsPoisonOnly>(V)` with an empty UseMask builds a one-bit SmallBitVector, and `Res.reset(I)` for
  I >= 1 is masked off (SmallBitVector::setSmallBits), so for a constant vector `.all()` is "lane 0 is undef/poison"
  (SLPVectorizer.cpp 687; read from the source, the goose port relies on it and its traces match).
- `isAlternateInstruction` for compares tries `isCmpSameOrSwapped(Main, I)` (false), then `isCmpSameOrSwapped(Alt,
  I)` (true) before looking at predicates: two compares with the alternate predicate but compatible operands with
  the main one count as main. Decides operand swapping of alternate compare nodes (found by the trace compare on
  SLPVectorizer/X86/alternate-cmp-swapped-pred.ll).
- NoTTIImpl's `getNumberOfParts` is 1 (TargetTransformInfoImpl.h), so without a target triple no VF is skipped by
  tryToVectorizeList's "NumberOfParts == VF" check; NoTTI register width 32 limits the VFs instead.
- The tree builder's decisions can be checked without the cost model: `-debug-only=SLP` prints every bundle check,
  scheduler step and TreeEntry dump in buildTreeRec order (impl/goose/tools/slp_debug_compare.py compares those
  lines; goose's port matches all 1326 SLPVectorizer RUN lines up to its first unported step).

### SLP code generation (verified by matching the whole corpus, sweeps with 0 differs)

- BoUpSLP's Builder is an `IRBuilder<TargetFolder>` without fast-math flags; a horizontal reduction uses its own
  IRBuilder<TargetFolder> and gives it the reduction ops' flags (`setFastMathFlags(RdxFMF)`) only right before the
  first vectorizeTree, so const.rdx / scaled reused values built earlier get the empty flags (createOp then copies the
  IR flags of ReductionOps[0], without nuw/nsw). Constant vectors fold through TargetFolder, so a reduction of a
  constant-folded tree is itself folded (ConstantFoldIntrinsic).
- `TreeEntry::VectorizedValue` is a WeakTrackingVH: the RAUW of a postponed gather's stub load (and of extracted
  scalars) moves every entry that pointed at it. Postponed gathers are `load <VF x ty>, ptr poison` stubs;
  setInsertPointAfterBundle also inserts (and immediately marks deleted) a `load ptr, ptr poison` as an insertion
  anchor after the bundle's last instruction, cached per last instruction in LastInstructionToPos. Both stay in the IR
  until ~BoUpSLP and are visible to later trees of the same function.
- eraseInstruction only marks; removeInstructionsAndOperands removes the scalars from their blocks (their names
  leave the symbol table, their debug records move to the next instruction) and deletes trivially dead operands;
  everything marked is erased in ~BoUpSLP (after optimizeGatherSequence, which runs once per function).
- scheduleBlock moves instructions with `moveAfter(LastScheduledInst->getPrevNode())`: the moved instruction leaves
  its debug records behind and is inserted at the head of the next instruction's records.
- tryToVectorizeSequence after a successful attempt does `VL.swap(Candidates); Candidates.clear();` and then refills
  Candidates from VL, i.e. from the *previous* candidates, not from the just-vectorized list (so the leftovers of a
  successful list are not retried in the final same-type attempt).
- getTreeCost's instruction-count check (`-slp-inst-count-check`, VF 2, threshold 0) applies to insertelement roots
  too: its `!SLPReVec || !isa<VectorType>(...)` guard is true whenever REVEC is off.
- canVectorizeLoads' masked-gather check costs through `getMemIntrinsicInstrCost` (X86: getGatherScatterOpCost for
  gathers, getMaskedMemoryOpCost for masked loads); CheckForShuffledLoads only recurses (with TryRecursiveCheck off)
  for lists of 4+ loads, and on 8 x i32 the only VF it tries is 4 (getFloorFullVectorNumberOfElements(3) is 0).

## LoopVectorize (from LoopVectorize.cpp, LoopVectorizationLegality.cpp, LoopVectorizationPlanner.cpp, VPlan*.cpp of 23.1.5)

- Costs are InstructionCost, fixed point with CostGranularity 4 (prints `9.5`). Besides divisions by the
  predicated-block divisor, X86TTIImpl::getInterleavedMemoryOpCostAVX512 can return a half unit for a *load*:
  `NumOfMoves = NumOfResults * NumOfShufflesPerResult / 2` is an InstructionCost division (the store path's
  NumOfMoves is `unsigned`). With 3 loaded members of a factor-4 double group on znver4: 9.5 for VF 4, 26.5 for VF 8;
  truncating ties VF 4 and 8 at 8.5 per lane and picks 4, LLVM picks 8 (verified:
  tests/pass/loop-vectorize/x86-avx512-interleave-half-cost.ll, `-debug-only=loop-vectorize` of the assertions build).

- **The pass changes IR even when it vectorizes nothing**: `runImpl` runs `simplifyLoop` (LoopSimplify, no LCSSA
  preservation) on every top-level loop and `formLCSSARecursively` on every candidate loop (innermost loops with
  reducible CFG, collected in `LI` top-level order and popped from the back) before `processLoop`. It bails out before
  any of that only when the target has no vector registers *and* `getMaxInterleaveFactor(VF=1)` < 2 (X86 without
  SSE).
- **NoTTI vectorizes narrow types**: without a target triple, `getRegisterBitWidth(FixedWidthVector)` is 32, so a loop
  whose widest load/store/reduction type is i8 or i16 gets MaxVF 4 or 2 and is costed with the base cost model. With
  i32 and wider the maximum VF is 1. `getMaxInterleaveFactor` is 1 for NoTTI and for X86 at VF 1, so a scalar-only loop
  is never interleaved unless the user forces an interleave count; `selectInterleaveCount` then returns 1 on every
  path (its loop-cost and register-usage computations do not matter).
- `LoopVectorizeHints`: `llvm.loop.isvectorized` is implied when the width and the interleave count are both 1
  (`-force-vector-width=1 -force-vector-interleave=1` disables the pass). `-force-vector-width` does not set the
  `Force` hint: `isOutsideLoopWorkProfitable` still runs, but with the user VF the scalar cost is 0 and it returns true.
- `VFDatabase::getMappings` reads `vector-function-abi-variant` through `CallBase::getFnAttr`, i.e. the call site's
  attributes and then the called function's (a declaration-level attribute counts).
- Legality's `canVectorizeWithIfConvert` computes "safe pointers" with `isDereferenceableAndAlignedInLoop`, but the
  answer only decides which loads of predicated blocks are masked; it never makes legality fail.
- `computeMinimumValueSizes(Blocks, DB, &TTI)`: with NoTTI `isTypeLegal` is false for every type, so a loop with any
  zext/sext and a trunc/icmp root is analysed; without a zext/sext the result is empty. On X86 i8..i64 are legal, so only a zext/sext
  *from* an illegal type (i1, odd widths) gets past the early exit, and a trunc to a legal type is no root
  (verified: the -O2 loop-vectorize inputs of the corpus, 25 of which zext/sext legal types without MinBWs).
- **VPlan user lists are ordered**: `VPValue::Users` is a SmallVector (push_back on addOperand, erase of the first
  match on removeUser). `VPlan::duplicate()` clones the blocks and then `remapOperands` re-points every operand in deep
  RPO / recipe / operand order, so the copy's user lists are in that order, not the original's.
- `VPlanTransforms::makeMemOpWideningDecisions` widens unit-stride accesses itself (`widenConsecutiveMemOps`, from the
  SCEV of the VPlan address) before consulting the legacy cost model's decisions for the rest.
- **Executing a plan** (LoopVectorizationPlanner::executePlan, verified by the forced-VF LoopVectorize tests): the
  scalar preheader is a new block `scalar.ph` split off the original preheader (createVectorizedLoopSkeleton); the
  vector preheader / body / middle blocks are created by VPBasicBlock::execute *before* that block (CFG.ExitBB), so
  the block order is entry, [check blocks], vector.ph, vector.body, middle.block, scalar.ph, loop. When the middle
  block's `cmp.n` folds to true (constant trip count multiple of VF*UF), removeBranchOnConst disconnects the scalar
  loop and VPlan::execute deletes it (DeleteDeadBlocks).
- `VPReplicateRecipe::execute` clones the instruction and names the clone `<name>.cloned`, but IRBuilder::Insert
  then calls `setName("")`, so replicated scalars are unnamed in the output.
- GeneratedRTChecks: `getSCEVChecks()` / `getMemRuntimeChecks()` return "no check" when the condition folded to
  `false`; such a check block is never attached and the destructor erases it. Whether a SCEV check block is created
  at all is `!PSE.getPredicate().isAlwaysTrue()`, evaluated with the AddRecs' flags at that time. Checks are created
  for VF > 1 or a selected interleave count > 1, before the profitability decision; with a forced VF the scalar cost
  is 0, so isOutsideLoopWorkProfitable accepts any valid check cost.
- LoopVersioning's alias scopes are only attached (in the plain-CFG builder) when the loop has pointer checks that
  are not diff checks (`!RtPtrChecking.getDiffChecks()`); then every load/store of a checked pointer gets
  `!alias.scope` (its group) and `!noalias` (the groups it was checked against).
- VPlan's live-in folding (tryToFoldLiveIns) uses InstSimplifyFolder: intrinsics go through `simplifyIntrinsic`,
  which returns poison for poison-propagating intrinsics before `umax(x, poison) -> -1`-style undef rules
  (seen with a poison induction step: the vector trip count becomes poison).
- X86: `prefersVectorizedAddressing()` is `supportsGather()` (AVX-512, or AVX2 with fast gather); without it loads
  that feed addresses are scalarized (setCostBasedWideningDecision's address scalarization and the VPlan
  `makeVPlanMemOpDecision` step). `enableMaskedInterleavedAccessVectorization()` is not overridden (false).
- InterleavedAccessInfo::analyzeInterleaving commits the strided-access SCEV predicates to the PSE as soon as any
  candidate group was formed, even if every group is released afterwards.
- **InstructionCost is fixed point in LLVM 23** (Support/InstructionCost.h: `CostGranularity = 4`; the value is stored
  times 4, `getValue()` divides back and truncates, `operator/(CostType)` divides the raw value). LoopVectorize divides
  block costs by `getPredBlockCostDivisor` (BFI header/block frequency, `std::round`), so costs like 8.5 are real and
  decide VFs; `print` writes the fraction ("8.5", "0.25"). isOutsideLoopWorkProfitable and selectInterleaveCount's
  `SmallLoopCost / LoopCost.getValue()` use the truncated integer.
- **computeBestVF**: with a single VPlan (a user VF, or only VF 1 feasible) no cost is computed; otherwise the scalar
  cost is `CM.expectedCost(1)` (legacy) and every vector VF is `precomputeCosts` (legacy costs of inductions, branches,
  forced scalars, InstsToScalarize — except div/rem) + `VPlan::cost` (recipes, skipping instructions already costed or
  in ValuesToIgnore) + the backedge. `selectInterleaveCount` computes the plan cost itself when it gets cost 0 (user
  VF). The legacy/VPlan cross-check assertion of earlier releases is gone.
- `VPRecipeWithIRFlags::getCostForRecipeWithOpcode` for selects runs four matchers in a row (m_c_LogicalAnd,
  m_c_LogicalOr, then the inverted forms) whose `m_VPValue` bindings persist even when a later operand fails, so the
  operand infos passed for a logical-or select can come from the `true` constant.
- LoopVectorizationCostModel::getScalarizationOverhead does add the insert cost for loads:
  `supportsEfficientVectorElementLoadStore()` is false on X86 (and in the base TTI).
- **IVDescriptors' getMinMaxRecurrence** uses m_UMin/m_UMax/m_SMax/m_SMin, which in LLVM 23 match only the
  intrinsics: `select (icmp sgt %phi, 10), %phi, 10` is not an SMax recurrence but an AnyOf one
  (LoopVectorize/select-reduction.ll). The FP ones (m_OrdOrUnordFMin/FMax) still match select(fcmp).
- X86's interleaved-access cost tables (`getInterleavedMemoryOpCost`, AVX512/AVX2/SSSE3/SSE2) are `CostTblEntry`
  keyed by the interleave factor instead of an ISD opcode; AVX-512 uses a formula with table exceptions. Masked
  (predicated or gap) groups fall back to BasicTTIImpl's scalarization-based estimate.
- VPReplicateRecipe::computeCost for loads/stores bails to the legacy cost when the address SCEV cannot be computed for
  the VPValue (e.g. an address loaded inside the loop), so the replicated load's cost is the legacy widening decision's.
- `InterleaveGroup::addMetadata` propagates metadata over `Members` (DenseMap<int32_t>) in bucket order:
  `(unsigned)(Key * 37) & 63` for groups of up to 48 members.
- Tail folding (LLVM 23) is control flow first: `foldTailByMasking` splits the header, branches on the abstract header
  mask to a new `vector.latch`, adds scalar phis for header-phi backedges and live-outs, and makes live-out extracts
  `ExtractLane(LastActiveLane(header mask), x)`; the predicator turns it into masks. `materializeHeaderMask` (after
  optimize) makes it `icmp ule (WIDEN-CANONICAL-INDUCTION), BTC` for the data-without-lane-mask style (X86's default).
  Reductions drop the header-mask select from the backedge unless `-prefer-predicated-reduction-select`.
- Debugging: `-debug-only=loop-vectorize` of the assertions opt prints "LV: Scalar loop costs", every recipe's
  "Cost of C for VF V", "Cost for VF V: C (Estimated cost per lane ...)", "LV: Selecting VF", "LV: IC is". The jai port
  prints the same lines with `JAI_LV_DEBUG=1`, the goose port with `GOOSE_LV_DEBUG=1`;
  `scripts/lv_cost_compare.py` diffs them (`OURS_OPT=impl/<lang>/bin/opt`; also in impl/jai/tools).
- **Epilogue vectorization** (verified by the X86 LoopVectorize tests with AVX/AVX-512, where VF * IC >= 16 makes
  `isEpilogueVectorizationProfitable` true): the epilogue plan is a `duplicate()` of the plan for the chosen VF
  (`ProfitableVFs` from computeBestVF, skipping VFs > the main VF or > the remaining iterations), and both plans run
  through `executePlan` in sequence. The main run skips `removeBranchOnConst(OnlyLatches=false)` and
  `expandSCEVsToVPInstructions`; the epilogue reuses the main run's IR for every `EXPAND SCEV` (the SCEV -> Value map
  `expandSCEVs` returns). The epilogue's canonical IV starts at `vec.epilog.resume.val` through an
  `add(CanIV, resume)` that `simplifyRecipe`'s "phi(0, IVInc) + Y" fold turns into the phi's start value. Block names:
  `iter.check` (the old preheader), `vector.main.loop.iter.check`, `vec.epilog.iter.check` / `vec.epilog.ph` /
  `vec.epilog.vector.body` / `vec.epilog.middle.block` / `vec.epilog.scalar.ph`; `min.epilog.iters.check` gets
  branch weights {min(main step, epi step), main step - that}. `hasUnsupportedHeaderPhiRecipe` disables it for
  fixed-order recurrences, FMinNum/FMaxNum and FindLast reductions, and FindIV results with sunk expressions.
- `VPTransformState::get` broadcasts an instruction after `getInsertionPointAfterDef()`: for an `invoke` that is the
  first insertion point of the normal destination, not the end of the invoke's block.
- `optimizeFindIVReductions` turns a FindLast reduction of an affine induction (or of `binop(IV, invariant)`, sunk to
  the middle block when no sentinel exists for the expression itself) into a FindIV phi reduced with smax/umax (step >
  0) or smin/umin and a sentinel outside the IV's signed (tried first) or unsigned range; without a sentinel but with
  nsw/nuw it adds a boolean `or` reduction phi and `rdx.select`. `handleMultiUseReductions` then pairs a min/max
  reduction with its FindIV user (strict predicates: `handleFirstArgMinOrMax` with a umin over a canonical wide IV).
- `narrowInterleaveGroups` (VF-wide full interleave groups of a single-block loop storing loaded groups or matching
  wide ops): the narrowed plan keeps only that VF, replaces VF by 1 and VFxUF by UF, and the un-narrowed copy for the
  other VFs is pushed *before* it in VPlans. Epilogue selection uses the effective VF 1 for such plans.
- `replaceSymbolicStrides` runs twice (before and after createHeaderPhiRecipes), only for strides PSE folds to a
  constant, in blocks dominated by the vector preheader; it also rewrites sext/zext users and the entry's EXPAND SCEVs
  (SCEVParameterRewriter).
- **Uncountable early exits** (default: read-only loops only; loops with stores are rejected by processLoop unless
  `-enable-early-exit-vectorization-with-side-effects`): legality accepts non-dereferenceable unit-stride loads, but
  `handleEarlyExits` then requires every load to be dereferenceable for the maximum trip count
  (`areAllLoadsDereferenceable`) or no plan is built. Every early exit (countable ones too) gets a `MaskedCond`, the
  latch ends in `branch-on-two-conds(any-of(conds), latch cond)` with successors (dispatch, middle, header), and a
  `vector.early.exit` block extracts exit values at `first-active-lane` (`cttz.elts`, costed through the type-based
  intrinsic cost = scalarization). Interleaving is disabled (IC 1). Dispatch blocks get LoopInfo of the innermost loop
  containing all their in-loop successors.
- Vector-library calls: the legacy cost (`getVectorCallCost`) and `isScalarWithPredication` look only at the
  call's `VFDatabase` mappings declared in the module with a matching VF (masked if required); the VPlan decision
  (`findVectorVariant`) also checks `areVFParamsOk` (uniform / linear parameters) and prefers an intrinsic when it is
  at least as cheap. A masked variant gets the block mask or `true` as an extra trailing argument.
- Switches inside the loop: the plain CFG gives the block successors (default, case dests...) with duplicates, and
  `createSwitchEdgeMasks` emits `icmp eq` per case in the first successor block visited (where the builder is), ORs
  per destination and `not(or of all)` for the default.
- `hoistPredicatedLoads` / `sinkPredicatedStores`: all predicated replicate loads (stores) of one address SCEV and
  type form one group (sorted by dominance) when the first one's mask is the `not` of another's; they become one
  unpredicated replicate (stores: a select chain of the values) when scoped-noalias metadata proves the blocks
  between don't alias (stores also need an `!alias.scope` and skip group members and stores at a constant distance
  >= maxVF * max store size).
- With a module profile summary (`require<profile-summary>`), `shouldOptimizeForSize(Header, PSI, BFI)` (PGSO) can
  make processLoop optimize for size; LoopVectorize/optsize.ll's `foo_pgso` is not vectorized.
- `processLoop`'s OptForSize is `shouldOptimizeForSize(Header, PSI, BFI)`, which is true for any `optsize` / `minsize`
  function before PSI is looked at: legality then gets `AllowRuntimeSCEVChecks = false` (no stride predicates from
  isConsecutivePtr, so `cm_array[zext(i16 a + iv)]` is scalarized) and computeBestVF skips plans with replicate
  regions (LoopVectorize/optsize.ll @pr43371).
- `VPInstructionWithType::execute` creates scalar casts with `CreateCast(Op, Ty)` and no name, although the
  VPInstruction carries the underlying instruction's name (the EMIT-SCALAR trunc of a truncated induction).
- `VPLane::getAsRuntimeExpr` gives fixed lanes as `i64` constants: extracts of lane k are `extractelement ..., i64 k`
  (LoopVectorize/step-vector-i1-wrapping.ll).
- `VPIRBasicBlock::execute` sets the builder with `SetInsertPoint(IRBB->getTerminator())`, which also takes the
  terminator's debug location; the next VPBasicBlock's placeholder `unreachable` (and the `br` replacing it) gets that
  location (vector.ph's `br` carries the preheader branch's `!dbg`, LoopVectorize/dbg.value.ll).
- Profile after vectorizing (`updateLoopMetadataAndProfileInfo`): without an estimated trip count on the original
  loop but with a non-zero function entry count, the vector loop gets `llvm.loop.estimated_trip_count` =
  SE.getSmallConstantTripCount of the *new* vector loop and latch weights {TC - 1, 1} (invocation weight 1); the
  remainder loop gets TC % (VF * UF) (LoopVectorize/exact.ll).
- licm's `cannotHoistOrSinkRecipe` for replicated memory recipes: getMemoryLocation only carries the scoped-noalias
  tags (`!alias.scope`, `!noalias`), so without them every write in the loop region aliases; `SinkStoreInfo(R)`
  without a PSE only skips R itself.

- The VPTransformState builder and the epilogue resume-value builder in preparePlanForEpilogueVectorLoop are plain
  `IRBuilder<>` (ConstantFolder): `icmp eq (xor %m, true), false` in FirstActiveLane for VF 1 and
  `icmp ne %bc.merge.rdx, 0` of a resume phi with identical incomings are kept as instructions, and intrinsic calls
  with constant operands are never folded (ConstantFolder::FoldIntrinsic returns null). Only GeneratedRTChecks and
  addDiffRuntimeChecks use InstSimplifyFolder (verified: first-order-recurrence-tail-folding.ll, the avx2 sweep of
  select-cmp-blend-chain.ll).
- `LoopVectorizationLegality::isConsecutivePtr` stores getPtrStride's int64_t in an `int`: a stride of INT64_MAX
  becomes -1 and the access is widened as reverse-consecutive (DependenceAnalysis/rdiv-minor-algebra.ll under
  prefer-fold-tail).
- isOutsideLoopWorkProfitable gets processLoop's local EpilogueLowering, not the cost model's: with
  `-tail-folding-policy=prefer-fold-tail` on a loop that cannot fold its tail, the minimum profitable trip count is
  not rounded up to a multiple of VF (X86/cost-model.ll `multi_exit`: 23, not 24).
- In-loop reductions: createInLoopReductionRecipes places each VPReductionRecipe at the end of its block (before the
  latch's last two recipes); with tail folding, reduce(mul) chains become VPExpressionRecipes (MulAcc) when
  getMulAccReductionCost (BasicTTI: red + mul + 2 ext) beats the widened mul + reduction cost, which moves the mul
  next to its reduction at execution (reduction-inloop-pred.ll).
- usePredicatedReductionSelect is forced with alias masking: the header-mask select of a reduction stays in the loop.
- A scalable `-force-vector-width=vscale x N` alone makes supportsScalableVectors true. For scalable VFs
  collectLoopScalars only copies the uniforms, assume / lifetime calls become single-scalar replicates, the last lane
  is `vscale * N - 1` (i32 arithmetic), the FOR init lane is `vscale * N - 1`, and splices / reverses / interleaves /
  step vectors are intrinsics. TTIImplBase::getRegisterBitWidth(RGK_ScalableVector) is `vscale x 32`; X86's is 0.
- Outer loops (VPlan-native path): computeMaxVF returns bit_floor(register width / widest type) (or the user VF);
  nested loop regions get a null-typed canonical IV; introduceMasksAndLinearize is skipped; computeBestVF returns the
  single plan; no IC selection or runtime checks; `-vplan-build-outerloop-stress-test` bails after computeBestVF.
- getScalarizationOverhead (legacy and VPCostContext) sums the insert overhead over each contained type of a struct
  result (`{<8 x float>, <8 x float>}` for sincos), which is what makes widening llvm.sincos win over scalarizing.

## Vector-function-abi-variant mappings and -vector-library (verified by the LV / SLP variant and veclib tests, goose)

- VFDatabase::getMappings comes only from the `"vector-function-abi-variant"` attribute (call site first, else the
  callee's); a mapping counts only if it demangles against the call's function type, its scalar name is the callee's
  name and the vector function exists in the module. `-vector-library` reaches the vectorizers only through
  InjectTLIMappings (which adds the attribute and the declarations, appended to `@llvm.compiler.used`), plus
  isTLIScalarize in LV legality and the TTI frem cost: `getArithmeticInstrCost(FRem, <N x double|float>, ...,
  TLI)` is the call cost (10 on X86) when fmod / fmodf has a vector function at N. Only three callers pass a TLI:
  the LV legacy binop cost, VPWidenRecipe::computeCost and SLP's binop entry cost.
- LV's decideCallWidening prefers the intrinsic when its cost is valid and <= both the scalarized and the variant
  cost; a variant wins only if it is <= the scalarized cost. A masked variant (one more parameter than the call)
  gets the recipe's mask, or `true` when the call is unmasked. isScalarWithPredication of a call is false when a
  variant exists at that VF (masked if the call needs a mask).

## Struct-returning sincos / sincospi / modf costs with -vector-library (BasicTTIImpl.h getMultipleResultIntrinsicVectorLibCallCost; verified by SLPVectorizer/X86/sincos.ll and SLP / LV sweeps with -vector-library=AMDLIBM and sleefgnuabi, goose)

- For a vectorized struct return (an unpacked literal struct of vectors of one element count), the cost is that of a
  call to the vector library routine RTLIB::getSINCOS / getSINCOSPI / getMODF picks for the first member's MVT, when
  RuntimeLibcallsInfo has an implementation: 10 (BasicTTIImplBase::getCallInstrCost), plus a broadcast of the mask
  for masked routines, plus one load per struct member (modf's first member is returned by value, so not loaded).
  Without one the switch breaks to the default scalarization cost.
- The implementations come from the -vector-library sets in RuntimeLibcalls.cpp, whatever the target: AMDLIBM
  has sincos only, for v4f32 / v8f32 / v16f32 and v2f64 / v4f64 / v8f64; sleefgnuabi and ArmPL have sincos,
  sincospi and modf for v4f32 / v2f64 and nxv4f32 / nxv2f64 (ArmPL's scalable ones take a mask). So on x86 with
  `-vector-library=sleefgnuabi` a <2 x double> sincos is costed as the AArch64 SLEEF call.

## SLPVectorizer naming side effects (verified with gdb on makeUniqueName in the assertions build, goose)

- ~BoUpSLP re-inserts every deleted instruction that is no longer in a block (entry block terminator; a phi at the
  first non-phi) before erasing them. Re-insertion puts the name back through ValueSymbolTable::reinsertValue: a name
  taken meanwhile is uniqued, which advances the function's LastUnique counter although the instruction is erased
  right after. Nothing in SLP's own output shows it; a later pass's suffixes do (`-O2`: LICM's `%invariant.op105` vs
  `104`; `function(slp-vectorizer,instnamer)` on tests/pass/slp-vectorizer/rdx-deleted-reinsert-names.ll).

- getVectorElementSize's operand walk does `Visited.insert(J).second && (isa<PHINode>(I) || J->getParent() ==
  Parent)`: an operand in another block is not traversed but is still in Visited, so InstrElementSize caches it with
  the width of the traversal that saw it. Later queries for it (transformNodes' MinVF for a gather node starting
  with it) get that width, not its own load's (tests/pass/slp-vectorizer/element-size-visited-other-block.ll).
- VPTransformState::get(Def) for a vector of a replicated value: the InsertPointGuard saves and restores the debug
  location too, and SetInsertPoint(after the last lane) takes the location of the instruction there, often the
  block's temporary `unreachable` (which has the builder's location from when the block was created), not the
  user's (fuzzer case, `-g` input).

## SLP cost model facts (verified with the -debug-only=SLP trace compare, impl/goose/tools/slp_debug_compare.py)

- `getSpillCost()` is always 0 on X86 and without a target: it only sums `TTI::getCostOfKeepingLiveOverCall`, which
  neither X86TTIImpl nor the base implementation overrides (TargetTransformInfoImpl.h returns 0). "SLP: Spill Cost"
  prints 0 when the tree is profitable and `<skipped>` otherwise.
- `slp-vectorize-poor-throughput` defaults to true; besides the seeds it lets getTreeCost bypass the VF=2
  instruction-count check ("SLP: Inst count check") when a vectorized entry is an fdiv/frem/sqrt-like op.
- The "SLP: Adding cost" lines after "SLP: Recalculate costs after tree trimming." iterate `NodesCosts`, a
  pointer-keyed SmallDenseMap: their order is not reproducible (the sum is).
- `StoreChainContext::checkTreeSizes` computes `(P - Mean) * (P - Mean)` with P promoted to uint64_t: the square of
  the distance, not of a 32-bit wrapped difference.
- `TreeEntry::CombinedOpcode` values start above `Instruction::OtherOpsEnd`; getEntryCost switches over opcodes and
  combined opcodes together, so an implementation must keep them disjoint from opcode numbers (a collision with
  Freeze sent freeze nodes to the MinMax cost).
- `ExtraBitWidthNodes` is a `DenseSet<unsigned>`; computeMinimumValueSizes takes `*begin()`, i.e. bucket order
  (hash `k * 37`, quadratic probing, at least 64 buckets), and the set lives as long as BoUpSLP (one function).
- `getExtractWithExtendCost` is 1 without a target (TargetTransformInfoImplBase), extract + cast on X86 (BasicTTIImpl).
- X86 `enableInterleavedAccessVectorization()` is `!isAtom()`: with `-mcpu=atom` no interleave groups are formed
  (LoopVectorize/X86/interleaving.ll's atom run scalarizes the strided loads).
- `optimizeInductionLiveOutUsers` creates every induction end value with one `VPBuilder(VectorPH, VectorPH->begin())`:
  they appear in header-phi order before the preheader's first recipe (X86/consecutive-ptr-cg-bug.ll).
- `narrowInterleaveGroups` compares `GroupElementTy->getScalarSizeInBits() * VF` with the fixed-width register size;
  for pointers getScalarSizeInBits is 0, so groups of pointers are never narrowed. It runs before costing, so the
  narrowed plan (VF-wide full groups become plain wide loads/stores, VF 1, step UF) is what computeBestVF costs
  (an -O2 sweep found the difference: InstCombine/assume-redundant.ll's loop).
- `simplifyRecipe` folds `mul x, 2^k` to `shl` and `udiv x, 2^k` to `lshr` only for recipes without an underlying
  value (`CanCreateNewRecipe`), keeping nsw only when k != bitwidth - 1.
- `VPIRInstruction::execute` is `SetInsertPoint(BB, next(I))`, which also sets the builder's debug location to the
  next instruction's: after the plan entry's last VPIRInstruction it is the entry terminator's, which vector.ph's
  `br` then carries (LoopVectorize/i8-induction.ll with debugify).
- `hoistPredicatedLoads` / `sinkPredicatedStores` run before `optimize` on every plan; with predication they turn
  complementary-masked accesses of one address SCEV into one unpredicated replicate (SimplifyCFG/X86/
  combine-parallel-mem-md.ll vectorizes only because of it).
- Replicate recipes carry `computeScalarType(I, Operands)`: after truncateToMinimalBitwidths a single-scalar select
  can produce `i16` from an `i32` select, and `VPReplicateRecipe::execute` mutates the clone's type
  (LoopVectorize/single-scalar-cast-minbw.ll).
- Tail folding at -O2 is mostly unrolled remainder loops (`epil`) whose trip count is below the unroll factor:
  `CM_EpilogueNotAllowedLowTripLoop` makes the planner fold the tail, the stores become predicated replicates in
  `pred.store` regions on SSE (no masked stores), and the cost model then rejects vectorization. Getting these right
  needs the whole predication / replicate-region / header-mask path, even though nothing is emitted.
- SLP: the reduced-bitcast combine of a `Shl` root (zext+shl+disjoint-or reduction to a bitcast/bswap/load) and
  matchesSelectOfBits both return early on a big-endian DataLayout (SLPVectorizer.cpp:15047, 15608):
  AggressiveInstCombine/X86/or-load.ll with `-data-layout=E-n64`, InstCombine/or-packed-int-vecs.ll with `-data-layout=E`.

## LoadStoreVectorizer (LoadStoreVectorizer.cpp of 23.1.5; verified by the imported tests and a full-corpus sweep with test flags, jai)

- Without a target (`NoTTIImpl`) getLoadStoreVecRegBitWidth is 128, allowsMisalignedMemoryAccesses and
  isLegalMaskedLoad/Store are false, so only accesses whose alignment is a multiple of the vector size are merged
  and gaps are never filled. On x86 the register width is getRegisterBitWidth(fixed vector) (prefer-vector-width
  applies), and misaligned vector accesses are allowed; whether they are "fast" comes from
  X86TargetLowering::isMemoryAccessFast on the *integer* EVT of the access size.
- With no `-mcpu`/`tune-cpu`, X86Subtarget's TuneCPU is "i586", which has TuningSlowUAMem16; initSubtargetFeatures
  then clears IsUnalignedMem16Slow when SSE4.2 or SSE4A is available. So a plain x86-64 module does not merge two
  8-byte-aligned i64 loads into a 16-byte vector, but the same module with `-mattr=+sse4.2` or `+avx` does
  (SLPVectorizer/X86/ctpop.ll under `-passes=load-store-vectorizer` shows both).
- Redundant chains (two loads at one offset) give NumElem == 1: the "vector" is a scalar load and each original
  gets its own bitcast/inttoptr; the RAUW also retargets debug records (InstCombine/debuginfo-dce.ll).
- The only heap-order dependence is mergeEquivalenceClasses' DenseMap walk (position of new target classes).

## LoopVectorize with remarks enabled (verified by sweeping `--pass-remarks=loop-vectorize`)
- Any `-pass-remarks*` option makes `ORE->enabled()` true, and VPlan.cpp's updateLoopMetadataAndProfileInfo then
  adds `!{!"llvm.loop.vectorize.body", i32 1}` to the vector loop and `!{!"llvm.loop.vectorize.epilogue", i32 1}` to
  a reachable scalar remainder: the IR changes, not just stderr.
- `ORE->allowExtraAnalysis("loop-vectorize")` (remarks for LV enabled) makes legality run every check instead of
  returning at the first failure (canVectorize, canVectorizeLoopCFG/NestCFG, canVectorizeOuterLoop,
  canVectorizeInstrs); the verdict is the same.
- Passed remarks print as `remark: <DIFile filename or <unknown>>:<line>:<col>: vectorized loop (vectorization
  width: N, interleaved count: M)` (or `interleaved loop (interleaved count: M)` for VF 1) with Loop::getStartLoc.
- Extra analysis also reaches canUncountableExitConditionLoadBeMoved for every early-exit loop with simple stores,
  with or without `-enable-early-exit-vectorization-with-side-effects` (its failure remarks, then
  emitRemarkWithHints' missed "loop not vectorized"); processLoop's "...side effects is not enabled" only comes
  when that check passed (control-flow.ll, test-remarks-leak.ll).
- Every processLoop exit through a VF decision ends in the VecDiagMsg / IntDiagMsg pair: both as *missed* remarks
  when neither vectorizing nor interleaving (also when computeMaxVF returned None: computeBestVF gives the scalar
  VF without a plan, so "the cost-model indicates that vectorization is not beneficial" + "... interleaving is not
  beneficial"), else the other one as an *analysis* remark. checkMixedPrecision (fpext feeding float stores,
  at the fpext's DebugLoc) runs after the "vectorized loop" remark, only with extra analysis.
- The `-vectorize-memory-check-threshold` cl::opt (default 128) is GeneratedRTChecks' "too many memory checks"
  cutoff and the interleave-only runtime-check limit of isOutsideLoopWorkProfitable; LAA's
  `-runtime-memory-check-threshold` (default 8) is a different option.
- LAA's report keeps recordAnalysis' location (the instruction's DebugLoc, else Loop::getStartLoc) and block;
  LV re-emits it as `loop not vectorized: <report>`. The "Memory location is the same as accessed at" argument is
  `NV(DebugLoc)`: `file:line:col` with no inlined-at part, also in `print<access-info>`'s `Report:` line.

## LoopVectorize with a scalable VF (verified on the imported scalable tests and sweeps with `-force-vector-width='vscale x 4'` / `'vscale x 2' -force-vector-interleave=2`)
- `VFSelectionContext::supportsScalableVectors()` is also true when `-force-vector-width` itself is scalable, so
  `'-force-vector-width=vscale x N'` vectorizes target-less modules (NoTTI) with `<vscale x N x T>`; the hints become
  SK_AlwaysScalable and `getWidth()` is scalable for PreferScalable and AlwaysScalable. A valid scalable UserVF gives
  MaxFactors (fixed N, vscale x N) and one plan for UserVF only.
- Runtime VF: VPlan's `createElementCount` is `vscale` (a scalar `VPInstruction::Intrinsic`) then `mul nuw` by N
  (simplifyRecipes later turns a mul by 2^k into `shl nuw`); IRBuilder's `getRuntimeVF` / `CreateElementCount`
  (execute-time: last-lane extracts, first-order-recurrence init, ExtractLane, FirstActiveLane, the diff runtime
  checks' threshold) emits a fresh `llvm.vscale` call and a `mul nuw` (no shl). A ScalableLast lane is
  `RuntimeVF(i32) - (N - lane)`, so the last-lane index is `sub i32 (vscale*N), 1` (fixed lanes are i64 constants).
- SCEV side: the min-iters step, `materializeConstantVectorTripCount` and the VF*UF compares of
  `simplifyBranchConditionForVFAndUF` use `SE.getElementCount` = `N * vscale`, so a constant trip count is no longer
  folded into a constant vector trip count; VPSCEVExpander expands `scVScale` to `createVScale`.
- Cost model: every scalarization is Invalid for scalable VFs (getScalarizationOverhead, getMemInstScalarizationCost,
  getVectorCallCost's scalar path, div/rem speculation, branches of predicated blocks, alloca, VPReplicateRecipe
  unless single-scalar, replicate regions), `collectInstsToScalarize` does nothing, Scalars = Uniforms, and
  `isUniform` is false for anything but loop invariants (no uniformity rewriter). An Invalid plan cost makes LLVM
  print "UserVF ignored because of invalid costs." and choose among the fixed *and* scalable candidates.
  Uniform stores are only scalarized with tail folding when the stored value is invariant; assume and
  lifetime.start/end replicates become uniform (first lane only); legalizeAndOptimizeInductions hands scalar steps
  only to users of the first lane (the rest keep the widened IV and extract the last lane); a pointer IV is
  scalarized only if just its first lane is used. isIndvarOverflowCheckKnownFalse needs a maximum vscale (none on X86
  and NoTTI: no vscale_range), so `index.next` has no nuw.
- narrowInterleaveGroups works for scalable VFs (the VF/step become `vscale` / `vscale * UF`), but NoTTI's
  `getRegisterBitWidth` is 32 for every register kind, so `vscale x 4` of i8 counts as filling a register;
  canNarrowLoad refuses BuildVectors and shared wide loads for scalable VFs. Interleave groups use
  `llvm.vector.(de)interleaveN` (deinterleave + extractvalue, interleave overloaded on the wide type); reverses use
  `llvm.vector.reverse`, the recurrence splice `llvm.vector.splice.right(V1, V2, i32 1)` (named, unlike the fixed
  shufflevector).
- VPlan simplifyRecipe's `m_c_Add(m_VPValue(X), m_Sub(m_ZeroInt(), m_VPValue(Y)))` tries the sub as operand 1
  first: `add (sub 0, A), (sub 0, B)` becomes `sub (sub 0, A), B` (reverse end pointers of part > 0).

## LoopVectorize partial-alias masking (`-force-partial-aliasing-vectorization`, verified on the imported alias-mask*.ll)
- Only with tail folding, diff checks, no fixed-order recurrence and no reverse access; then the cost model asks
  isUniform / isUniformMemOp without a VF (the runtime VF is anywhere in [2, VF]), GeneratedRTChecks creates no memory
  check block, reductions keep the predicated select, and the plan's header mask users get `HeaderMask &
  incoming.alias.mask`. executePlan then (after replicateByVF) builds "vector.clamped.vf.check": the AND of
  `llvm.loop.dependence.war.mask(src, sink, size)` over the diff checks (ptrtoaddr ints, frozen when needed),
  `num.active.lanes` = reduce.add of its zext (index type of address space 0, zext/trunc to the IV type), bypass when
  `clampedVF <=u 1` or `(UMAX - TC) <u clampedVF`; the vector trip count is materialized with VFxUF as the step and
  VF / VFxUF become the clamped VF (so `index.next` adds it, without nuw). IC is forced to 1, no epilogue.

## SLP REVEC (`-slp-revec`), verified on SLPVectorizer/revec*.ll and -slp-revec sweeps
- A vector-typed "scalar" `<n x T>` is vectorized as a wider `<VF*n x T>` (getWidenedType); every mask over
  "elements" is expanded to lanes with transformScalarShuffleIndiciesToVector (createShuffle for cost and codegen,
  split nodes, alternate shuffles, compress masks), constants with replicateMask, i1 select conditions with
  createReplicatedMask. Inserting/extracting a "scalar" is SK_InsertSubvector / SK_ExtractSubvector costed and
  emitted as shufflevectors (createInsertVector / createExtractVector), never llvm.vector.insert.
- With REVEC, getValueType no longer looks through insertelement; non-alternate shufflevector bundles are
  vectorizable when they form getShufflevectorNumGroups groups of extract-subvector shuffles of one source, and
  are free when every group extracts its source in order (else a single-source permute of
  calculateShufflevectorMask).
- TreeEntry::getSplitMask and the split-node codegen scale by the scalar's element count; the split-node resize
  copies createReplicatedMask(Scale, VF*Scale) into a CommonVF-sized mask, which overflows the buffer when
  VF*Scale*Scale > CommonVF (only reachable with Scale > 1).

## SandboxVectorizer (lib/Transforms/Vectorize/SandboxVectorizer + lib/SandboxIR of 23.1.5; verified by the 24 imported tests and corpus sweeps with test flags, jai)

- **Nondeterministic in LLVM itself**: BottomUpVec::tryEraseDeadInstrs groups the dead candidates per block in a
  `DenseMap<BasicBlock *, ...>` and erases block by block (bottom-up within a block). When a candidate in one block
  is only used by candidates in another (typically the GEP of a vectorized store that lives in the entry block),
  whether it is erased depends on the block addresses, which ASLR changes: `opt -passes=sandbox-vectorizer
  tests/imported/llvm/Transforms/DeadStoreElimination/cs-cs-aliasing.ll` printed 3 different outputs in 12 runs.
  An implementation must fail loudly there (dry-running every block order shows when it matters).
- The ScoreBoard only sees erasures: Region's create callback calls `addRaw` (not the virtual `add`), so created
  vector instructions add no cost. Erasing an instruction of the region subtracts its cost from AfterCost, erasing
  one outside the region adds it to BeforeCost; `tr-accept-or-revert` accepts iff `After - Before < -threshold`.
  RegionsFromBBs uses `add` (all original instructions count in AfterCost). Every *live* region gets every
  callback (regions-from-bbs keeps one region per block alive at once), so the last-registered region's
  `!sandboxvec` node wins on created instructions.
- Revert order effects: an erased instruction is removed (name out of the symbol table, operands dropped) and kept
  until accept; reverting re-inserts it before its old next instruction and re-registers it, which runs the create
  callbacks — so it gets `!sandboxvec` back but not `!sandboxaux` (dropped by removeFromAux, not tracked), and seeds
  stay "used" in their SeedBundle after a revert. RAUW's metadata half (debug records) is not undone either.
- SeedCollection builds `{SC.getStoreSeeds(), SC.getLoadSeeds()}` up front, so the load range's begin() is taken
  before any store bundle is vectorized: the first load bundle is visited even if it is used up by then (LLVM then
  reads `Seeds[size]`).
- getInsertPointAfterInstrs, with no value of the list in the block, inserts *after* the block's first instruction
  (after the PHIs if it starts with PHIs), not before it.
- Scheduler::tryScheduleUntil walks its Retry SmallVector with make_early_inc_range while erasing from it: the walk's
  end is fixed and slots past the shrunk size keep their old values (stale elements are visited); a `Finished`
  result during the retry walk is ignored, and the bundle is then reported as not schedulable.
- LoadStoreVec with mixed-type constant operands (`seed-collection(enable-diff-types)`): ConstantVector::get takes
  the first constant's type; the identity-based zero/splat checks fail, and the ConstantDataVector path truncates
  every value to that width (`store i8 42; store i16 43; store i8 44` -> `store <3 x i8> <i8 42, i8 43, i8 44>`).
- emitUnpacksForExternalUses RAUWs inside a `users()` loop; the loop then continues on the unpack's use list, so the
  net effect is exactly one unpack per lane that has any non-vectorized user.
- Utils::getPointerDiffInBytes returns `false` for pointers with different underlying objects, which converts to an
  engaged `std::optional<int>` holding 0: such accesses are "not consecutive" and never "at a lower address", rather
  than unknown (Utils.h; goose sbv.goose `sbv_ptr_diff`).
- The Scheduler's ReadyList comparator (PriorityCmp) is a strict total order on distinct instructions (terminators
  last, PHIs first, then `I2->comesBefore(I1)`), so any implementation that pops the maximum reproduces
  std::priority_queue (goose scans a list).
- Interval::touches on an *empty* interval compares null Top/Bottom with the neighbours: it is true for the first and
  the last instruction of a block, so DependencyGraph::notifyCreateInstr extends an empty graph to such an
  instruction (Interval.h `touches`, DependencyGraph.cpp `notifyCreateInstr`).
- The Context's IRBuilder sets its debug location from the instruction at the insertion point
  (Instruction::setInsertPos -> SetInsertPoint(I)); inserting at a block's end keeps the previous location, across
  regions and functions (goose fails loudly there; no test reaches it).
- `-sbvec-always-verify` only exists in assertion builds (release opt rejects it); there is no `-sbvec-allow-reuse`.
- VPTransformState::get(Def, Lane) on a Def whose generated value isn't a vector asserts `Lane.isFirstLane()`; a
  release build returns the value for every lane. LLVM 23.1.5 reaches this when a replicated extractvalue reads a
  widened `{<VF x iN>, <VF x i1>}` overflow-intrinsic result: the clone keeps its scalar type with the struct of
  vectors as operand (invalid IR; standalone `-passes=loop-vectorize<...>` fails the verifier), and inside -O2 a later
  InstCombine folds it back to valid IR only through `cast<VectorType>` on a scalar ConstantInt (undefined behaviour).
  Found by scripts/fuzz (gen c2 seed 21620); the jai port fails loudly there.
