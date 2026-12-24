# llc's IR passes (TargetPassConfig up to x86-isel)

Facts about the IR-level part of llc's pipeline (`addIRPasses`, `addCodeGenPrepare`, `addISelPrepare` for x86-64),
which runs under the **legacy** pass manager. Verified with `llc -debug-pass=Structure -stop-before=x86-isel` and by
diffing our output against `llc -stop-before=x86-isel` (the `::isel-ir` check) on tests/e2e and tests/function.

## Pipeline shape

- At -O1+, LoopStrengthReduce runs inside a legacy `LPPassManager { CanonicalizeFreezeInLoops, IVUsers,
  LoopStrengthReduce }`, preceded by LoopSimplify (a function pass). LCSSA is **not** formed (unlike opt's
  `loop(...)` adaptor), and `LoopStrengthReduce::runOnLoop` calls ReduceLoopStrength with `PreserveLCSSA=false`.
- The LPPassManager queue (LoopPass.cpp): `for L in reverse(LoopInfo): addLoopIntoQueue(L)`, where addLoopIntoQueue
  pushes L and then recurses into `reverse(L->subloops)`; loops are popped from the back. For each loop all three
  passes run in order before the next loop (IVUsers is computed after canon-freeze changed the loop).
- `opt -passes=loop-reduce` instead goes through the new-PM loop adaptor (LoopSimplify + LCSSA first) and uses
  `PreserveLCSSA=true`. Without `-mtriple` and with no module triple, TTI is TargetTransformInfoImplBase, which changes
  LSR's answers a lot: `isLegalICmpImmediate`/`isLegalAddImmediate` are false, `isLegalAddressingMode` is
  `!BaseGV && BaseOffset == 0 && (Scale == 0 || Scale == 1)` (HasBaseReg is ignored), `getIntImmCost` is TCC_Basic
  (constants cost a setup register), `isLSRCostLess` compares NumRegs first (X86 compares Insns first).
  (tests/imported/llvm/Transforms/LoopStrengthReduce/lsr-term-fold.ll depends on all of these.)

- llc's LowerEmuTLS runs first of all (TargetPassConfig::addISelPasses, before ObjCARCContract), only when
  `TM.useEmulatedTLS()`: `-emulated-tls[=0|1]` if given, else Triple::hasDefaultEmulatedTLS (Android below API 29,
  so `x86_64-linux-android` yes and `x86_64-linux-android29` no; OpenBSD; Cygwin; OHOS / LiteOS). The
  thread_local globals and their uses stay; isel turns the accesses into `__emutls_get_address` calls. Verified
  with llvm/test/CodeGen/X86/emutls*.ll and tests/pass/lower-emutls/globals.ll under those triples.

- SafeStack's static-alloca replacements are `getelementptr i8, ptr %unsafe_stack_ptr, i32 -<off>` built next to
  each use (a PHI use: before the incoming block's terminator); the `addrspacecast` named `<alloca>.unsafe` only
  exists when the alloca's address space differs, so the GEPs are unnamed. The guard check's branch weights are
  (2147481600, 2048) on `icmp ne` (the failure edge gets the big weight), and the IntrinsicInst gcroot check in
  findInsts is dead code (CallInst is tested first). Verified with tests/imported/llvm/Transforms/SafeStack.

## LoopStrengthReduce (LoopStrengthReduce.cpp)

- Formula generation loops (`GenerateAllReuseFormulae`) iterate `for (i = 0, f = LU.Formulae.size(); i != f; ++i)`:
  the bound is fixed before the loop, so formulae inserted by one generator are only revisited by the next one.
  Re-reading the size each iteration loops forever on unrolled code (X86/iv-chain-assume-ephemeral.ll).
- `GenerateCrossUseConstantOffsets` groups registers by `ExtractImmediate` base in a `std::map<Immediate, ...>`
  (KeyOrderTargetImmediate: fixed before scalable, then by value; `insert` keeps the first register for a key) and
  compares each offset against begin, the last entry and `lower_bound(avg)`, with
  `avg = (F & L) + ((F ^ L) >> 1)` (arithmetic shift) `+ ((F ^ L) & (uint64(avg) >> 63))`. Getting the average wrong
  silently changes the chosen solution (tests/e2e/O2/control/nested_loops.ll).
- `FindUseWithSimilarFormula`, `DeleteUse` and `LSRUse::DeleteFormula` swap the victim with the last element and
  pop; `FilterOutUndesirableDedicatedRegisters` keeps indices into a list that DeleteFormula reorders, and the
  output depends on that.
- IV chains: `ChainInstruction` adds a user to the first chain whose ExprBase matches and whose increment is
  profitable; a complete chain needs the header phi as tail (`SE.getSCEV(tail) == Incs[0].IncExpr`), which is what
  makes a chain of constant increments profitable (cost 1 - 1 (phi) - 1 (more than one const inc) < 0).
- `CollectFixupsAndInitialFormulae` swaps the operands of an equality icmp so the IV operand is first
  (sets Changed even if nothing else happens).
- ReduceLoopStrength always runs `DeleteDeadPHIs`, `replaceCongruentIVs` (phi elimination, `-enable-lsr-phielim`)
  and, when the loop is recursively LCSSA and has a unique exit block, `rewriteLoopExitValues` with
  `UnusedIndVarInLoop` (exit values are rewritten only for induction PHIs used solely by PHIs and their own
  increment, or the increment of such a PHI).
- The debug-value salvage (`DbgGatherSalvagableDVI`/`DbgRewriteSalvageableDVIs`) only rewrites records that
  became kill locations during LSR.

## Other passes

- **InterleavedAccess** on x86: `X86TargetLowering::lowerInterleavedLoad/Store` only rewrites AVX groups of factor
  3/4 (`X86InterleavedAccessGroup::isSupported`). Without AVX nothing is lowered, but `lowerInterleavedLoad` still
  rewrites extractelements of the load into extracts of the de-interleave shuffles (`tryReplaceExtracts`) and
  `shuffle(binop(load, x))` into `binop(shuffle, shuffle)` before asking the target. X86 implements neither
  `lowerDeinterleaveIntrinsicToLoad` nor `lowerInterleaveIntrinsicToStore`, so the (de)interleave intrinsics are
  never touched. Max factor: 4.
- **AtomicExpand**: an idempotent atomicrmw (`add/sub/or/xor 0`, `and -1`, min/max of the extreme value) becomes
  `fence seq_cst` + `load atomic` with `getStrongestFailureOrdering` (release -> monotonic, acq_rel -> acquire),
  the RMW's align and syncscope, unless it is wider than 64 bits or is an unused `or 0` (X86ISelLowering.cpp
  lowerIdempotentRMWIntoFencedLoad; tests/e2e/O2/misc/thread_local_atomics.ll).
- **AtomicExpand on x86-64** (AtomicExpandPass.cpp + X86ISelLowering.cpp; verified by
  Transforms/AtomicExpand/X86/expand-atomic-non-integer.ll and a full-corpus sweep with and without `+cx16`):
  - as an opt pass it needs `require<libcall-lowering-info>` first, else it emits "'LibcallLoweringModuleAnalysis'
    analysis required" and changes nothing.
  - max atomic size is 128 bits with cx16, else 64; a too-big or under-aligned access becomes an `__atomic_*`
    libcall (sized `_1.._16` variant only when align >= size; i128 values passed directly, others through
    allocas with lifetime markers; orders in C ABI numbering, seq_cst = 5). An atomicrmw with no libcall (min/max,
    fp ops, a generic size for add etc.) becomes a cmpxchg loop whose cmpxchg is then turned into
    `__atomic_compare_exchange[_N]`.
  - FP atomic loads/stores and FP/pointer `xchg` are cast to the same-size integer first; pointer cmpxchg goes
    through ptrtoint/inttoptr + insertvalue rebuild. Vectors are not cast.
  - 128-bit loads become `cmpxchg 0, 0` and stores become `xchg` (then a cmpxchg loop) when cx16 is available and
    *not* (AVX && !noimplicitfloat && !soft-float); with AVX the 128-bit access stays atomic as is.
  - RMW ops other than xchg/add/sub/or/and/xor become cmpxchg loops (`atomicrmw.start` / `atomicrmw.end`, initial
    load non-atomic); or/and/xor with a used result too unless it is a single-bit test (`llvm.x86.atomic.bt*`) or
    `xor` with the sign mask. The builder is InstSimplifyFolder-based: `atomicrmw fsub x, 0.0` builds no `fsub`.
    Every instruction it creates gets the original's `!pcsections` and (memory ops) `!mmra`.
- **X86PartialReduction** rewrites the leaves of an `extractelement 0` of a log2(n)-stage add/shuffle pyramid:
  `mul` of shrinkable operands into even/odd shuffles + add + zero-concat (pmaddwd shape), `abs(sub(zext <N x i8>,
  zext))` into `llvm.x86.sse2.psad.bw` calls (AVX2 / AVX512BW variants for wide vectors).
- **CanonicalizeFreezeInLoops** (`canon-freeze`): for an induction PHI whose add/sub/mul step is loop invariant and
  that (or whose step instruction) has a freeze user, freezes the start value and the step in the preheader
  (`<name>.frozen`), drops poison flags of the step instruction and removes the freeze.
- **PreISelIntrinsicLowering** lowers `llvm.objectsize`/`llvm.is.constant` by calling `lowerConstantIntrinsics` on
  the whole caller once per call site visited (`forEachCall`); unreachable blocks keep their calls.
  On x86 it also expands every `llvm.vp.*` call (default TTI: EVL folded into the mask, ops converted to
  unpredicated ones, `-expandvp-override-*` honoured), lowers non-constant-length `memcpy.inline`/`memset.inline`
  to byte loops, `memset.pattern` to `memset_pattern16` (Darwin-only TLI) or a loop, and ObjC ARC intrinsics to
  `objc_*` calls carrying the intrinsic's tail kind (PreISelIntrinsicLowering.cpp; the PreISelIntrinsicLowering/
  tests).
- **CodeGenPrepare simplifyOffsetableRelocate**: for each gc.statepoint, a derived `gc.relocate` whose derived
  pointer is a GEP off the base with all-constant indices <= 20 is rewritten as the same GEP off the base's
  relocate (in the same block; the base relocate is moved up first). The result of the loop is `MadeChange =`,
  not `|=` (CodeGenPrepare.cpp; CodeGenPrepare/X86/statepoint-relocate.ll).
- **ExpandMemCmp** (opt -O2 runs it after mergeicmps): candidate calls are found with
  `TLI->getLibFunc(*CI, Func)`, which checks the name and prototype but **not** availability (`TLI.has`), so `bcmp`
  is expanded on triples where TLI marks it unavailable (ExpandMemCmp/X86/bcmp.ll, x86_64-unknown-unknown). x86 allows
  2 loads (also at -Os), 2 loads per block for zero-equality uses (`-memcmp-num-loads-per-block` overrides),
  overlapping loads, and 16/32/64-byte vector loads only for zero-equality comparisons. After any expansion every
  block gets `SimplifyInstructionsInBlock` (no TLI).
- **CodeGenPrepare makeBitReverse** fires only when ISD::BITREVERSE is legal or custom for the instruction's own
  (simple) integer type: on x86 i8..i64 with GFNI, i128 with SSSE3 (X86ISelLowering.cpp constructor). It reuses
  `recognizeBSwapOrBitReverseIdiom(I, false, true)` from Local.cpp.

- **CodeGenPrepare splitMergedValStore** (CodeGenPrepare.cpp:8569): a simple store of `or (zext L), (shl (zext H),
  half)` (either operand order, every link one use) where L and H are integers of at most half the width becomes two
  half-width stores (`zext` to iN, the upper half through `getelementptr iN, ptr, i32 1` with
  `commonAlignment(align, half/8)`); a bitcast L/H defined in another block is re-created before the store. On x86
  only when one side is floating point *before* its bitcast and the other integer (isMultiStoresCheaperThanBitsMerge);
  int/int pairs stay. A `{float, int}` returned in one register and stored by the caller has this shape.
  Verified: tests/pass/codegenprepare/split-merged-val-store.ll.
- **LSR** rewriting a phi operand in a landing pad block (not a loop header) uses SplitLandingPadPredecessors(Parent,
  BB, "", "", NewBBs, &DTU (eager), &LI) instead of SplitCriticalEdge: the new pads are `<name>1`, `<name>2` with
  landingpads `lpad<n>` and an `lpad.phi`, and LCSSA phis appear in them (tests/pass/loop-reduce/landing-pad-phi-operand.ll).

## WinEHPrepare (`opt -passes=win-eh-prepare`)

- Only functions with a scoped personality (MSVC C++/SEH, CoreCLR, Wasm C++) are touched. The IR work is
  removeUnreachableBlocks, colorEHFunclets, cloneCommonBlocks, demotePHIsOnFunclets, removeImplausibleInstructions,
  cleanupPreparedFunclets; the EH state numbering only fills WinEHFuncInfo for the MachineFunction.
- cloneCommonBlocks rewrites out-of-funclet uses of every cloned instruction by iterating its `ValueToValueMapTy`
  (a pointer-keyed DenseMap), one SSAUpdater per value. The output depends on that heap order only when PHIs are
  made for two values (the PHI name suffixes share the function's uniquing counter; PHIs go to the front of their
  block). CodeGen/WinEH/wineh-cloning.ll has several cloned values with uses outside, but none needing PHIs from
  two values. Verified: the 6 imported CodeGen/WinEH opt tests match the oracle (jai, pass_win_eh_prepare.jai).
- Spill slots (`.wineh.spillslot`) go at `F.getEntryBlock().begin()` (head bit set: before the block's leading debug
  records), with the preferred alignment; `.wineh.reload` loads and the stores have the ABI alignment and no
  debug location.

## Layer-1b codegen IR passes under opt (verified by the imported tests and whole-corpus sweeps, jai)

- **GlobalMerge** (new PM): options come only from `global-merge<...>` (`max-offset` defaults to 0, so
  `-passes=global-merge -global-merge-max-offset=100` changes nothing); `-global-merge-group-by-use` and
  `-global-merge-ignore-single-use` are still read by doMerge. With a target machine, only dso_local globals merge
  on ELF (shouldAssumeDSOLocal); zero-initialized non-constant globals without a section form the BSS group.
- **InferAddressSpaces**: x86 and NoTTI have no flat address space, so the pass is a no-op without
  `-assume-default-is-flat-addrspace`; X86's isNoopAddrSpaceCast is "both < 256".
- **ExpandIRInsts**: x86-64 expands div/rem wider than 128 bits (64 on i686) and fp conversions wider than 128;
  frem is never expanded. `CreateSelectWithUnknownProfile(C, T, F, "sign")` passes "sign" as the pass name.
  Block renames (`fp-to-i-entry`, `itofp-entry`, `_udiv-special-cases`) accumulate; local names are capped at 1024
  bytes and a capped name equal to the current one is uniquified (ValueSymbolTable::createValueName runs before the
  old name is dropped).
- **InterleavedAccess** as an opt pass needs a target machine; X86 lowers AVX factor-4 groups of 4 x 64-bit
  elements and factor-3/4 groups of i8 (load: factor 3 only); masked/vp loads and stores are never lowered on x86
  but getMask can still leave a dead `and` or `llvm.vector.extract` behind.
- **LowerAtomic**: lowering atomic loads/stores (ordering and syncscope reset) does not make the pass report a
  change; fences, cmpxchg and atomicrmw do (PreservedAnalyses::none()).

## Registry-gap codegen IR passes under opt (jai_registry_gap; verified by sweeps and the copied CodeGen tests)

- **dwarf-eh-prepare** needs a cached `require<libcall-lowering-info>` (else "'LibcallLoweringModuleAnalysis'
  analysis required") and a TargetMachine. Unreachable resumes are pruned (simplifyCFG on their block) only when
  the TM opt level is not None: opt's TM uses `-codegen-opt-level` (default 0), so plain opt never prunes. One
  resume becomes `call void @_Unwind_Resume(ptr %exn.obj)` (noreturn call-site attribute, C cc) + unreachable in
  place; several get a shared `unwind_resume` block with an `exn.obj` phi.
- **lower-emutls** (new PM) lowers every thread_local global, whatever `useEmulatedTLS()` says (only the legacy
  pass checks it): `__emutls_v.<name> = { word, word, ptr, ptr }` (a new unnamed struct type per variable),
  `__emutls_t.<name>` for a nonzero initializer, linkage / visibility / dso_local / comdat copied.
- **gc-lowering** asserts a cached `require<collector-metadata>`; unknown GC names are a fatal "unsupported GC"
  (builtins: erlang, ocaml, shadow-stack, statepoint-example, coreclr). **shadow-stack-gc-lowering** only acts
  when some function uses gc "shadow-stack"; the frame maps are `%gc_map.N` named structs (N = roots with
  metadata, uniqued names `gc_map.0.0`, ...), roots with metadata come first.
- **sjlj-eh-prepare** runs without a TM (DataTy i32). It declares its 9 functions/intrinsics in every module with
  a defined function, even when nothing changes (and then reports PreservedAnalyses::all()).
- **cfguard** acts only with the module flag "cfguard" = 2 (Enabled); x86-64 defaults to the dispatch mechanism
  (`cfguardtarget` bundle on a call through `__guard_dispatch_icall_fptr`); CallInst::Create(CI, Bundles) keeps the
  name (uniqued while the old call exists), attributes, cc, tail kind, FMF and !dbg, but drops other metadata.
- **inline-asm-prepare** (callbr with a used result): critical edges to indirect destinations split with
  MergeIdenticalEdges, `llvm.callbr.landingpad` at the head of each indirect destination, SSAUpdater for the uses.
- No-ops on x86 that are still registered: loop-data-prefetch (cache line size 0), loop-idiom-vectorize (needs
  scalable vectors), complex-deinterleaving (X86TargetLowering doesn't support it), x86-lower-amx-intrinsics
  (needs -enable-x86-scalar-amx). X86PassRegistry.def names are unknown to opt without an x86 TargetMachine.

## Registry-gap codegen IR passes, second round (jai_registry_gap2)

Verified by whole-corpus sweeps (0 differs) and by copies of the AArch64 / RISC-V / X86-AMX / WinEH tests retargeted
to x86 under `tests/pass/<pass>/`.

- **select-optimize** needs a TargetMachine ("pass 'select-optimize' requires TargetMachine" at parse time) and a
  cached `require<profile-summary>` (else `LLVM ERROR: this pass requires the profile-summary module analysis to be
  available`, exit 1). On x86, isPredictableSelectExpensive = SchedModel.isOutOfOrder() (MicroOpBufferSize > 1:
  every model but Atom) and the misprediction penalty is the tune CPU model's MispredictPenalty (SandyBridge 16).
  The group's branch copies prof/unpredictable/make.implicit/dbg from the *first* select, then the prof of the last
  select with weights (swapped if a `not` condition was seen, and that flag is never reset). llc does not run it
  (`-disable-select-optimize` defaults to true).
- **typepromotion** on x86: i8/i16/i32/i64 are legal, so the icmp path only fires for odd widths (i3, i7, i12, i24,
  i33...); the `zext(phi)` in a loop path fires for ordinary code. Type::getScalarSizeInBits of a pointer is 0, so a
  store of a pointer counts as a sink of any TypeSize.
- **global-merge-func** under opt runs the local merger only (no summary, no codegen data). Every function of a
  hash group that passes isProfitable (InstCount*(N-1)*1.2 > sum(params*2+1)) becomes a `tail call` thunk to its
  own internal `<name>.Tgm` copy (noinline, address space 0 because Function::Create gets no module, args unnamed,
  the call site carries the callee's whole AttributeList); the thunk loses all metadata except a re-set entry
  count. Parameter order = order of the first location of each parameter in the root's IndexOperandHashMap
  *bucket* order, after removeIdenticalIndexPair's erasures (DenseMap: linear probing, Algorithm R deletion).
- **interleaved-load-combine**: x86's max interleave factor is 4. A load whose pointer is neither a GEP nor a
  bitcast of one keeps an undefined offset polynomial (`Polynomial(...)` is a discarded temporary in
  computePolynomialFromPointer), so it never combines.
- **x86-lower-amx-type** at codegen opt level None (opt's default) also makes all tile data volatile
  (X86VolatileTileData) unless the function is optnone. `for (Use &U : V->uses())` loops that call
  replaceUsesOfWith stop after the first rewritten use (the use moves to the new value's list). LLVM 23.1.5
  segfaults on CodeGen/X86/AMX/lat-combine-amx-bitcast.ll without `--codegen-opt-level=2`.
- **x86-winehstate** runs for any x86 triple (llc adds it only for 32-bit x86). The state numbering is
  WinEHPrepare's calculateWinCXXEHStateNumbers / calculateSEHStateNumbers (recursion over EH-pad predecessors in
  use-list order); `__ehhandler$<fn>` thunks are appended to the module and inherit the comdat.
- LoopStrengthReduce `-lsr-preferred-addressing-mode` on x86 (and NoTTI), where isIndexedLoadLegal /
  isIndexedStoreLegal are false (verified: corpus sweeps with each mode, 0 differs; tests/fuzz/lsr-addressing-mode-*.ll):
  PostIndexed (or All) makes an existing phi addrec of another loop cost a register in RateRegister and drops the
  solver's required-register check for address uses; exactly PostIndexed skips CollectLoopInvariantFixupsAndFormulae;
  PreIndexed (or All) adds `offset - step` formulae for address uses with a constant-step affine addrec in
  GenerateConstantOffsetsImpl. mayUsePostIncMode, NarrowSearchSpaceByFilterPostInc and the RateRegister index
  discount are dead without indexed modes.
- `-lower-interleaved-accesses` is read only by the legacy InterleavedAccess pass; `-bbsections-guided-section-prefix`
  only with a cached basic-block-sections profile reader: both change nothing in `opt -passes=...`.

## Details that changed output (goose_cgir, verified by `-start-before=P -stop-after=P` isolation on the 261 O2 inputs)

- **LSR Expand adds the fixup offset as `SE.getUnknown(ConstantInt)`** (`Immediate::getUnknownSCEV`), not as a
  SCEVConstant, so `StrengthenNoWrapFlags` never sees a constant operand and the expanded `add` / `getelementptr`
  carries no nuw/nsw. Using `getConstant` infers flags LLVM doesn't (about a dozen inputs differed only there).
- **`for (const IVInc &Inc : Chain)` skips the head**: `IVChain::begin()` is `std::next(Incs.begin())`
  (GenerateIVChain, isProfitableChain).
- **NarrowSearchSpace heuristics run often**: unrolled loops easily reach the 65535-combination complexity limit
  (13 of the 261 O2 inputs), so DetectingSupersets / CollapsingUnrolledCode / FilterSameScaledReg /
  MergingUsesOutsideLoop / PickingWinnerRegs matter for ordinary code.
- **opt's TargetMachine has CodeGenOptLevel None** unless `-codegen-opt-level` is given (optdriver.cpp
  `GetCodeGenOptLevel` returns the unset cl::opt, 0), so `opt -passes=codegenprepare` never bypasses slow divisions
  on x86 (X86TargetLowering only adds the bypass widths at CodeGenOptLevel::Default and above).
- **X86 PredictableSelectIsExpensive = `getSchedModel().isOutOfOrder()`, i.e. MicroOpBufferSize > 1** of the
  *tuning* CPU's model. Without `-mcpu`/`tune-cpu` the tuning CPU is "i586", a `Proc<>`, which uses GenericModel
  (out of order), so CodeGenPrepare's select-to-branch is on (`-mcpu=i586` turns it off through the features, not
  the model). LoopMicroOpBufferSize is a different field.
- **placeDbgValues** moves a record after a phi with `insertDbgRecordBefore(DVR, getFirstInsertionPt())`; that
  iterator has the head bit, so the record goes to the *head* of the marker (moving several records one by one
  reverses them). After a non-phi it is `insertDbgRecordAfter` (head of the next marker).
- **CodeGenPrepare type promotion**: instructions the TypePromotionTransaction removed are only deleted at the end
  of the iteration (`deleteValue`), and `ValueAsMetadata::handleDeletion` turns debug records still pointing at them
  into `poison`; a rolled-back UsesReplacer puts its records back (`replaceVariableLocationOp(New, Inst)`), and a
  rolled-back InstructionRemover re-inserts the instruction and moves back the records that fell onto the next
  marker (`getDbgReinsertionPosition` / `reinsertInstInDbgRecords`).
- **splitBasicBlock** gives the new branch `I->getStableDebugLoc()->getWithoutAtom()` (atomGroup/atomRank dropped).
- **PreISelIntrinsicLowering's ObjC lowering** (`lowerObjCCall`): every call of an `llvm.objc.*` intrinsic becomes
  a call of the `objc_*` function (`getOrInsertFunction` with the intrinsic's type; linkage copied; `nonlazybind`
  on objc_retain/objc_release). The new call keeps the operand bundles, takes the old call's name (uniqued while
  the old one still exists), gets **no** attributes except a `returned` parameter attribute when the intrinsic has
  one, and its tail kind is `max(old, overriding)` where overriding is `tail` for retain / retainRV /
  unsafeClaimRV / autoreleaseRV and `notail` for autorelease (ObjCARCInstKind.cpp IsAlwaysTail / IsNeverTail).
  `clang.arc.attachedcall` bundle operands naming the intrinsic are pointed at the new function.
  (PreISelIntrinsicLowering/X86/objc-arc.ll, goose_cgir.)
- **PreISelIntrinsicLowering's memset.pattern**: with `memset_pattern16` emittable (Darwin), address space 0, a
  non-ConstantExpr constant value of a power-of-two size up to 16 bytes, it becomes `memset_pattern16(dst,
  @.memset_pattern, mul (allocsize, zext/trunc len))` with a private unnamed_addr align-16 global holding the value
  repeated to 16 bytes (one global per distinct pattern per module run); the call keeps the AA metadata and the
  intrinsic's parameter-0 attributes. Anything else becomes a loop of stores of the pattern type
  (`memset.pattern-expansion-main-body`). Calls are visited in use-list order (newest call first), which decides
  the global numbering. (PreISelIntrinsicLowering/X86/memset-pattern.ll, goose_cgir.)
- **LowerMemIntrinsics profile weights**: with a function entry count, the expected trip count is the constant
  length, else the rounded average of the call's `!{!"VP", i32 1, total, (value, count)*}` (memop size) profile;
  the loop latch gets `{tc - 1, 1}` (fitted), the guarding branches `createLikelyBranchWeights()`. Without an
  expected count every new branch gets `!{!"unknown", !"lower-mem-intrinsics"}`, but only in a profiled function.
  (PreISelIntrinsicLowering/X86/memcpy-inline-non-constant-len.ll.)
- **CodeGenPrepare huge functions** (`F.size() > -cgpp-huge-func`, default 10000): after the first sweep only blocks
  in FreshBBs are revisited (changed blocks, users' blocks of every `replaceAllUsesWith`, the blocks created by
  select-to-branch / despeculation, the merged predecessor of eliminateFallThrough, operand blocks of sunk
  operands), and a ModifyDT restarts the current block instead of the function. Checked with `-cgpp-huge-func=0`
  on every CGP test and the 261 O2 inputs.
- **ExpandVectorPredication on x86** (default TTI: EVL Discard, operation Convert): sanitizeStrategy turns the EVL
  strategy into Convert for every VP op that may not speculate lanes (reductions, div/rem with a non-constant
  divisor, loads, stores, gathers), so those fold the EVL into the mask (`icmp ult <0..n-1>, splat(evl)` named
  `.splatinsert` / `.splat`, or `get.active.lane.mask(0, evl)` for scalable vectors) and then get their EVL
  replaced by the static length (`vscale` * n, `mul nuw`, named `vscale` / `scalable_size`) before being lowered.
  Speculatable ones just drop the EVL. With an all-true mask the memory ops become plain loads / stores (ABI
  alignment unless the pointer argument has `align`), otherwise masked intrinsics; div/rem select a divisor of 1 in
  masked-off lanes. Either `-expandvp-override-*` flag replaces both strategies. (PreISelIntrinsicLowering/expand-vp*.ll.)
- **StackProtector on x86-64 glibc never leaves the check to SelectionDAG**: getIRStackGuard returns the TLS slot
  (`inttoptr (i32 40 to ptr addrspace(257))`), so CreatePrologue returns SupportsSelectionDAGSP = false and every
  return (and every noreturn call that may throw) gets `load volatile` of the guard, `icmp eq`, a branch to
  `SP_return` / `CallStackCheckFailBlk` (`call void @__stack_chk_fail() #noreturn` + unreachable; `!DILocation(line: 0,
  scope: <subprogram>)` when the function has one) with weights `!{!"branch_weights", i32 2147481600, i32 2048}`
  (getBranchProbStackProtector, normalized to 2^31, swapped with the successors). Without a TLS slot
  (`x86_64-unknown-unknown`, FreeBSD) the prologue stores llvm.stackguard() and, outside -O0 (fast-isel), the pass
  adds no checks. A tail call in tail-call position right before the return gets the check in front of it.
  (CodeGen/X86/stack-protector*.ll RUN lines at -stop-before=x86-isel; tests/pass/stack-protector/, goose_cgir.)
- **What ends up in SCEV's ExprValueMap decides SCEVExpander's reuse of existing instructions** (LSR expansions,
  with their poison-flag dropping). Two easy-to-miss details: LoopGuards::collectFromPHI evaluates
  `GetMinMaxConst(0)` and breaks before `GetMinMaxConst(In)` once the merged pattern is null, so later incoming
  blocks' branch conditions are never turned into SCEVs; and `forgetMemoizedResults(S)` erases ExprValueMap[S]
  as a whole (every value mapped to S), while deleting one instruction only removes that value. (sqlite3
  do_meta_command reduced with llvm-reduce, goose_cgir.)
- **LSR's getSetupCost and CollectLoopInvariantFixupsAndFormulae look through SCEVIntegralCastExpr only**
  (trunc / zext / sext): `ptrtoint` is a plain SCEVCastExpr, costs 0 in getSetupCost and stops the invariant walk.
  This flips ICmpZero formula choices (count down from n-2 instead of up from 2-n) on pointer-difference trip counts.
- **Use-list order is part of the observable state between llc's IR passes.** `Use::set` re-links the use at the
  head of the new value's list even when the value does not change; `User::replaceUsesOfWith(From, To)` returns
  at once when From == To. LSR's Rewrite calls replaceUsesOfWith for every fixup except ICmpZero ones
  (`setOperand(0, FullV)`, which does re-link), and CGP's optimizeExtUses / SinkCast walk use lists, so the order
  of later truncs depends on it. Pass-isolation runs re-parse the IR and cannot show these; compare whole
  pipelines on large programs (sqlite3, lua, SPASS, oggenc) as well. (goose_cgir.)
- **Required passes (`RequiredPassInfoMixin`, LLVM 23) run on optnone functions and ignore -opt-bisect-limit**:
  atomic-expand, stack-protector, dwarf-eh-prepare, safe-stack, replace-with-veclib, unreachableblockelim,
  x86-lower-amx-type / -intrinsics, pre-isel-intrinsic-lowering, lower-emutls, sjlj-eh-prepare, gc-lowering are;
  codegenprepare, consthoist, interleaved-access, x86-partial-reduction, objc-arc-contract, loop-reduce are not
  (grep the pass classes' mixin; tests/imported/... ObjC and AMX tests with optnone functions show it).
- **`BasicBlock::begin()` and `getFirstInsertionPt()` carry the head bit**: an instruction inserted there goes in
  front of the debug records attached to the first instruction (X86LowerAMXType's entry allocas, SafeStack's
  prologue). `IRBuilder(&BB.front())` (an Instruction*) does not.
- **X86TTIImpl does not override TTI::getTgtMemIntrinsic** (X86TargetLowering::getTgtMemIntrinsic is the DAG hook):
  LSR and EarlyCSE see no target memory intrinsics on x86, AMX tile loads included.
- **CodeGenPrepare::splitBranchCondition runs when TM.Options.EnableFastISel** (llc -O1+ with -fast-isel; X86 never
  sets JumpIsExpensive, -jump-is-expensive does): `br (and/or c1, c2)` with one-use compares becomes two branches
  through a new `<bb>.cond.split` block that the block walk visits next. Verified on the 261 O2 inputs (20 split).
- **DILocation::getMergedLocation keeps key-instruction atoms** when both locations keep the line: with the same
  inlined-at chain the lowest non-zero rank's (group, rank), otherwise a fresh group (LLVMContext's NextAtomGroup,
  one past the largest group ever created) with rank 1. clang 23 -O2 -g emits atoms; ConstantHoisting hits this.
- **ObjCARCContract's BundledRetainClaimRVs inserts retainRV calls after calls with a clang.arc.attachedcall bundle
  and erases them again in its destructor** (end of run): the visible effect is `notail` on those calls, split
  critical edges after invokes, and the uses ReplaceArgUses rewrote in between, which the erase restores.
