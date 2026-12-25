# Debug info: debugify, debug records, salvaging

Facts verified against LLVM 23.1.5 (sources named per item; checked by `sweep --passes 'debugify,<pass>'` against
the oracle unless noted).

## debugify (lib/Transforms/Utils/Debugify.cpp, synthetic mode)

- Skips the module (prints `ModuleDebugify: Skipping module with debug info` unless `-debugify-quiet`) when
  `!llvm.dbg.cu` exists. Otherwise: one `DIFile(filename: <module id>, directory: "/")`, one distinct
  `DICompileUnit(DW_LANG_C, producer "debugify", isOptimized, FullDebug)` appended to `!llvm.dbg.cu`, then per
  function that is a definition with an exact definition (not available_externally / linkonce_odr / weak_odr /
  interposable / `nobuiltin`): a distinct `DISubprogram(name = linkageName = function name, scope null, line =
  scopeLine = next line, type !DISubroutineType(types: !{}), spFlags Definition|Optimized [|LocalToUnit for
  private/internal])`.
- Every instruction gets `!DILocation(line: N, column: 1)` with N counting up across the module. Every non-void
  instruction before the block's terminating instruction (a musttail or deoptimize call counts as the terminator)
  gets a `#dbg_value` of itself with a fresh `DILocalVariable(name: "<k>", line: <its line>, type:
  DIBasicType("ty<alloc size in bits>", DW_ATE_unsigned))`, appended to the records before the next instruction;
  phis' (and EH pads') records all go before the first insertion point. EH-pad blocks get no records. A function
  without any record gets one `#dbg_value(i32 0, ...)` before the entry block's terminator. The variables are the
  subprogram's `retainedNodes` (DIBuilder::finalizeSubprogram, creation order).
- `!llvm.debugify = !{!{i32 <lines>}, !{i32 <vars>}}`, and `!{i32 2, !"Debug Info Version", i32 3}` is appended to
  `!llvm.module.flags` if missing. `check-debugify` only prints (stderr) unless Strip.
- "Exact definition" also excludes `noipa` functions (GlobalValue::isInterposable(CheckNoIPA = true), Globals.cpp)
  and, with the `SemanticInterposition` module flag, non-dso_local ones (*/noipa.ll in the sweep).
- With `-debugify-level=locations` (or a function without records) the subprogram's retainedNodes stays the
  temporary `!{}` from createFunction, which the printer omits: no `retainedNodes:` field.
- `-enable-debugify` adds NewPMDebugifyPass before and NewPMCheckDebugifyPass after the `-passes` pipeline
  (NewPMDriver.cpp); `-strip-debug` runs StripDebugInfo right after parsing (optdriver.cpp).
  Verified: goose `sweep --passes debugify` and `debugify,check-debugify --analysis` identical on 7595 files.

## Debug records

- **Head bit.** `BasicBlock::begin()`, `getFirstNonPHIIt()`, `getFirstInsertionPt()` and
  `getInsertionPointAfterDef()` return iterators with the head bit set: an instruction inserted there comes before
  the records attached to that position. `I->getIterator()` (and `Instruction*` insert points) has it clear: the
  new instruction adopts the records in front of `I` (Instruction::insertBefore, Instruction.cpp:150). `++It`
  clears the bit.
- `Instruction::moveBefore(It)` (not `moveBeforePreserving`) leaves the moved instruction's records at its old
  place (they go to the next instruction) and absorbs the records at the destination unless the head bit is set
  (Instruction::moveBeforeImpl). InstCombine's `foldShiftedShift` relies on it: `and` is created at the outer shift
  and moved before the inner one.
- **Trailing records.** Erasing the last instruction of a block (usually the terminator) moves its records to the
  block's trailing marker (DbgMarker::removeMarker, DebugProgramInstruction.cpp:646); the next instruction inserted
  at end() adopts them, and inserting a terminator flushes them onto it (flushTerminatorDbgRecords). So
  "erase the terminator, then create a new branch" keeps the records (simplifycfg with debugify).
- `BasicBlock::splitBasicBlock(I)` with an `Instruction*` leaves I's records in the old block (spliceDebugInfo with
  First.HeadBit = false); they end up before the new unconditional branch.
- `IRBuilder::Insert(I)` with no name calls `I->setName("")`: a name set on an unlinked instruction before
  `Builder.Insert(I)` is dropped (Negator's select swap `.neg`, foldSignExtendingValue's `.sext`).
- findDbgUsers order (DebugInfo.cpp findDbgIntrinsics, Metadata.cpp getAllDbgVariableRecordUsers /
  getAllArgListUsers): direct ValueAsMetadata users by **descending** tracking index, then the DIArgLists containing
  the value in **ascending** index order (`getAllArgListUsers` sorts `<`), each with its record users by descending
  index; a record is listed once. Every ReplaceableMetadataImpl (a VAM, a DIArgList) has its own NextIndex. A record
  changing location re-tracks (new index); handleRAUW onto a value that already has a ValueAsMetadata moves the
  users over with new indices in their old (ascending) order; RAUW onto a value without one updates the VAM in
  place (users keep their indices). Local -> constant RAUW gives the records the ConstantAsMetadata; a deleted
  value (`~Value`, handleDeletion) gives records `poison` of its type (DebugValueUser::handleChangedValue) and
  DIArgList arguments poison (DIArgList::handleChangedOperand). A deleted *global* (inliner's dead linkonce function)
  is different for MDNodes: every node operand that was its ConstantAsMetadata becomes null and a uniqued node turns
  distinct (MDNode::handleChangedOperand, "deleted constants"); DI nodes too, e.g. `distinct
  !DITemplateValueParameter(..., value: null)` (ThinLTO/X86/ditemplatevalueparameter-remap.ll under default<O2>). DIArgList::handleChangedOperand mutates the list in
  place (same object, users keep indices, args re-tracked) unless an equal list already exists, then RAUWs onto it.
  `Value::replaceAllUsesWith` does all this itself (`isUsedByMetadata`); goose: `rauw` and the erase functions call
  dinfo.goose's `vam_handle_rauw` / `vam_handle_deletion`, so passes need no per-pass record lists.
- Insertion iterators (head bit): `getFirstInsertionPt()` always sets it, also after skipping an EH pad
  (BasicBlock.cpp:366, set after `++`); `getFirstNonPHIIt()` and `begin()` set it; `getFirstNonPHIOrDbgOrAlloca()`
  clears it (BasicBlock.cpp:392); `getInsertionPointAfterDef()` sets it (also for `std::next(this)`);
  InstCombine's freezeOtherUses then clears it again (`MoveBefore.setHeadBit(false)`, InstructionCombining.cpp:5384):
  the moved freeze ends up after the records. `Instruction::insertAfter` is a plain list insertion (no adoption):
  the records at the next instruction stay there, after the new one. `moveAfter` uses `std::next` with the head
  bit. `BasicBlock::insertDbgRecordBefore(DR, It)` inserts at the head of the marker iff It has the head bit (so
  ConvertDebugDeclareToDebugValue at a PHI's getFirstInsertionPt goes in front of existing records);
  `insertDbgRecordAfter(DR, I)` at the head of the next position's marker.
- `BasicBlock::splice` moves records per spliceDebugInfo (BasicBlock.cpp:737-960): MergeBlockIntoPredecessor's
  `splice(PTI, BB, begin(), STI)` puts STI's records at PTI (they end up on the moved terminator via the trailing
  marker and flushTerminatorDbgRecords); MergeBasicBlockIntoOnlyPred's `splice(begin(), PredBB)` puts PredBB's
  trailing records (of its erased terminator) at the head of DestBB's first instruction, before its own.
- Inserting a terminator flushes the block's trailing records onto it, after its own (flushTerminatorDbgRecords).
- SimplifyCFG: FoldBranchToCommonDest clones each bonus instruction's records and remaps their locations through
  the clone map (RemapDbgRecordRange, RF_IgnoreMissingLocals: unmapped locals stay), and the branch's records onto
  the predecessor's terminator; FoldCondBranchOnValueKnownInPredecessor clones records of cloned and folded-away
  instructions (SrcDbgCursor) **without** remapping. simplifyUnreachable flushes trailing records, drops the
  unreachable's own records and those of every instruction it deletes before it.
- `SelectInst::Create(..., MDFrom)` copies every attachment of MDFrom including `!dbg` (copyMetadata); IRBuilder's
  `CreateSelect(..., MDFrom)` copies only `!prof` and `!unpredictable`. Visible only with debug info: a fold that
  returns `SelectInst::Create(C, A, B, "", nullptr, SI)` keeps SI's location (InstCombineLoadStoreAlloca.cpp:1169).
- InstCombine lowers `#dbg_declare` by default (`-instcombine-lower-dbg-declare` is `cl::init(true)`): LowerDbgDeclare
  (Local.cpp) for scalar, constant-size allocas without volatile accesses, then RemoveRedundantDbgInstrs on every block.
- `SplitBlock(BB, BB->begin(), ...)` (SimpleLoopUnswitch's exit splits, SimpleLoopUnswitch.cpp:721/999/1026/1330)
  passes a head-bit iterator, so the records in front of the first instruction move to the new tail block with it;
  SplitBlockImpl's `++SplitIt` over phis / EH pads clears the bit, and an `Instruction*` split point never has it.
  Seen with `debugify,...,simple-loop-unswitch<nontrivial>` on LICM/callbr-crash.ll.
- `~BasicBlock` deletes the trailing marker: records of instructions erased last-first while deleting a block
  (they pile up in the trailing marker) stop using their values. A port that keeps them tracked lets later
  findDbgValues callers (LCSSA) see records of dead blocks. And a block can legitimately keep trailing records after
  changeToUnreachable (unreachable inserted before the old terminator, which is then erased): LCSSA's
  `DVR->getMarker()->getParent()` is that block (`debugify,function(sroa,loop-simplify,lcssa)`, SPASS
  @red_SearchTerminator).
- LoopRotate (LoopRotationUtils.cpp:481-595) clones header records through `NextDbgInsts`, the record range of the
  next header instruction captured *before* the current one is hoisted (a hoisted instruction's own records fall
  down onto the next one; cloning from the captured start skips them). A hoisted instruction's records are cloned
  onto the preheader branch, a duplicated one's onto the clone; after a duplicated instruction NextDbgInsts becomes
  empty and is only refilled by the next hoist, so in a run of duplicated instructions only the first gets its
  records cloned. Clones are remapped (RF_IgnoreMissingLocals) and dropped if (location ops, variable, expression)
  equals a record the preheader branch had before rotation. Then: flushTerminatorDbgRecords, findDbgValues
  rewriting of uses outside the header (preheader → the mapped value, else the SSAUpdater's value or poison),
  insertDebugValuesForPHIs for the new phis (each clone inserted at the head of getFirstInsertionPt's marker), and
  RemoveRedundantDbgInstrs on the predecessor after the final merge (not after simplifyLoopLatch's merge).
  Verified: goose `sweep --passes 'debugify,function(loop(loop-rotate))'` 0 differs on 7600+ files, LoopRotate
  dbg-value-duplicates*.ll, dbgvalue.ll, delete-dbg-values.ll, phi-dbgvalue.ll.
- `#dbg_value` on a phi is invalid IR (`PHI Node must not have any attached DbgRecords`): an LLVM phi inserted
  before a block's records always uses a head-bit iterator.

- More placement rules found with `debugify,default<O2|O3>` (jai, 2026-12; each verified by bisecting a sweep
  difference with `-opt-bisect-limit` and reading the source):
  - DFAJumpThreading's cloned blocks (cloneBlockAndUpdatePredecessor) only get `RemapInstruction`: their cloned
    records keep referring to the *original* values (they become poison later), DFAJumpThreading.cpp:1268.
  - LoopVectorize's GeneratedRTChecks unhooks a check block with `Term->moveBefore(Preheader->getTerminator())`
    (non-preserving): the moved terminator adopts the records in front of the preheader's old terminator; its own
    records stay in the check block (trailing, then on the new `unreachable`) and die with it.
  - SLP: the clone of an `ExternalUsesAsOriginalScalar` instruction is `CloneInst->insertBefore(Inst->getIterator())`
    and adopts Inst's records. CodeGenPrepare's addressing-mode select placeholders are `SelectInst::Create(...,
    CurrentSelect)` (all attachments incl. `!dbg`); `splitIndirectBrCriticalEdges` splits at `getFirstNonPHIIt()`
    (head bit: the records go with the body block); `moveAfter` (ExtFedByLoad, ITrunc) is head insertion.
  - `Instruction::dropLocation` on a call to any `llvm.*` function (an IntrinsicInst even without an intrinsic ID,
    e.g. `@llvm.noduplicate`): `mayLowerToFunctionCall(not_intrinsic)` is false, so the location is dropped
    (not line 0); DebugInfo.cpp:1077.
  - Destroying a block whose address is taken RAUWs its blockaddress with `inttoptr (i32 1 to ptr)`
    (BasicBlock.cpp:181, MergeBasicBlockIntoOnlyPred, IndirectBrExpand): records that held the blockaddress get
    that constant through handleRAUW, not poison.
  - `I->setDebugLoc(Other->getDebugLoc())` clears I's location when Other has none (WidenIV's widened increment
    takes the narrow increment's empty location, SimplifyIndVar.cpp:2125).
- Key-instruction atoms (clang `-g` emits them by default): `CloneBasicBlock` has `MapAtoms = true` by default, so
  every caller (loop unroll/peel/versioning, unswitch, DFA jump threading, CHR, function cloning) gives the clones
  new atom groups through mapAtomInstance + RemapInstruction's RemapSourceAtom; JumpThreading, SimplifyCFG
  (FoldCondBranchOnValueKnownInPredecessor, foldBranchToCommonDest incl. the pred terminator taking BB's
  terminator's remapped atom when it has none and the same source location) and SimpleLoopUnswitch map atoms
  explicitly. `DILocation::getMergedLocation` on the same line with differing inlined-at chains allocates a new
  group with rank 1 (`incNextDILocationAtomGroup`, DebugInfoMetadata.cpp:375); the counter starts above every
  group parsed.
- DIArgLists are uniqued by their ValueAsMetadata operands, and there is one VAM per value: `DIArgList::get` with
  the same values returns the existing list, and `handleChangedOperand` (an argument RAUW'd or deleted) untracks,
  updates and re-tracks **all** arguments unless the result equals an existing list, which then absorbs this one's
  users (DebugInfoMetadata.cpp:2668). For findDbgUsers that means: all records using lists with equal values are
  ordered together by record index, under the oldest list's index (seen in PhaseOrdering/X86/
  vector-reductions-expanded.ll, InstCombine sinking a load whose records were salvaged into an existing list).
- SLP's reuse of an external-use extract (ExtractAndExtendIfNeeded, SLPVectorizer.cpp:24905) is
  `I->moveBefore(*BB, InsertPt)` (I adopts the user's records) followed by `CI->moveAfter(I)` where CI is the
  extended value and **is I itself when there is no cast**: `I->moveAfter(I)` sets the head bit at `std::next(I)`
  and, since that is not I's own iterator, hands I's records on to the user again. Net effect without a cast: the
  extract ends up in front of the user's records (InstCombine/xor.ll @xor_orn_commute3_1use,
  SLPVectorizer/X86/horizontal-list.ll @bar); with a cast (PhaseOrdering/minmax.ll) the cast moves and the extract
  keeps them.

- `DbgVariableRecord::isKillLocation` is true for an MDNode location (`!{}`), for **no location operands** (an empty
  `!DIArgList()`) unless the expression is complex, and when any operand is undef/poison (DebugProgramInstruction.cpp:386;
  tests/pass/sroa/empty-arglist-record.ll). A `#dbg_assign` with an MDNode location (`!{}`) crashes LLVM's mem2reg and
  SROA (`DbgAssign->getValue()` is null, then ValueAsMetadata::get(nullptr)); verified with opt 23.1.5 -passes=mem2reg.
- Many "record at the end of a block" cases cannot occur: InstCombine never sinks into a catchswitch block and never
  moves a terminator, rewriteDebugUsers' DomPoint is never a terminator (its callers pass casts, phis, allocas and
  widened uses), JumpThreading's new branches are inserted at the old terminator's iterator (no head bit) and adopt its
  records, and in duplicateCondBranchOnPHIIntoPred the cloned conditional branch (never simplified) adopts everything
  that collected on OldPredBranch. Assignment markers follow stores / memory intrinsics, never terminators.

## Salvaging (lib/Transforms/Utils/Local.cpp, lib/IR/DIExpressionOptimizer.cpp)

- Who salvages: ADCE (every dead instruction, reverse order, before dropAllReferences), BDCE (reverse worklist),
  DCE, EarlyCSE, RecursivelyDeleteTriviallyDeadInstructions (so SimplifyCFG's dead conditions and InstSimplify),
  InstCombine's eraseInstFromFunction and its prepareWorklist DCE, SimplifyDemandedBits/FPClass (the replaced
  operand). Not: mem2reg, SROA, InstCombine's constant-folding in prepareWorklist, plain `eraseFromParent`.
- `CastInst::isNoopCast` for ptrtoaddr compares the *pointer* size (getIntPtrType), like ptrtoint, not the index
  size (Instructions.cpp:2860), so a ptrtoaddr to the address size of a `pe1:64:64:64:32` pointer is not salvaged.
- salvageDebugInfoForDbgValues `break`s out of the loop over users at the first user it can't salvage; only if
  nothing was salvaged are all users killed (poison). Casts other than trunc/zext/sext/inttoptr/ptrtoint (and
  no-op casts, which salvage to the operand) are not salvaged; loads never are.
- GEP salvage uses GEPOperator::collectOffset: variable indices become `DW_OP_LLVM_arg n, DW_OP_constu stride,
  DW_OP_mul, DW_OP_plus` with the index as an extra DIArgList value.
- Every salvaged expression goes through `foldConstantMath`, which turns `plus_uconst` into `constu, plus`, folds
  constant pairs and commutative chains, and turns `constu 0` into `lit0` and `constu C, plus` back into
  `plus_uconst C`.
- RemoveRedundantDbgInstrs' backward scan resets its seen-set at every instruction (records attached to one
  instruction are one "sequence") and keys on (variable, fragment, inlinedAt), declares included; the forward scan
  skips declares and keys on (variable, inlinedAt) without fragment, comparing the list of location values (a
  one-element DIArgList equals the plain value) and the expression. `redundant-dbg-inst-elim` (DCE.cpp) runs it on
  every block and preserves the CFG.

## Assignment tracking (`#dbg_assign`, `!DIAssignID`; lib/IR/DebugInfo.cpp, SROA.cpp, PromoteMemoryToRegister.cpp)

Verified with the imported DebugInfo/Generic/assignment-tracking tests (jai, all 124 checks) and
`declare-to-assign,<pass>` sweeps on clang `-O2 -g -Xclang -disable-llvm-passes` IR.

- `at::getDVRAssignmentMarkers(I)` = `DIAssignID::getAllDbgVariableRecordUsers()`: sorted by the use-map index of
  the record's DIAssignID operand, **descending** (most recently tracked first; parsed records: reverse file order).
  Location, address and ID are three separately tracked operands, each with its own index; `setAssignId` (also via
  `at::RAUW`, which moves the users in ascending index order) re-tracks. The verifier's
  visitDIAssignIDMetadata walks the same list (it also contains records using the ID as location or address), and
  CheckDI returns at the first failure.
- `BasicBlock::insertDbgRecordAfter(DR, I)` inserts at the **head** of the next instruction's marker, so
  `createLinkedDVRAssign` for several variables of one store (trackAssignments) leaves them in reverse VarRecord order.
- `declare-to-assign` (AssignmentTrackingPass, a function pass): skipped for optnone; only `#dbg_declare`s with an
  empty expression on a static, non-scalable alloca (through stripPointerCasts); every alloca/store/memcpy/memmove/
  memset whose destination strips (constant offsets, non-inbounds allowed, offset not negative) to such an alloca gets
  a DIAssignID and one `#dbg_assign` per variable (value: stored value; `i1 poison` for alloca/memtransfer, `i8 0`
  only for a zero memset); a fragment unless the store covers the whole variable; the declares are deleted. Sets the
  module flag `!{i32 7, !"debug-info-assignment-tracking", i1 true}` only if something changed.
- SROA: `migrateDebugInfo` steals the markers when the store is not split (new DIAssignID, address = new pointer,
  value op 0 replaced) and otherwise creates new ones placed *before each old marker*; `RemoveRedundantDbgInstrs` on
  every block at the end when the module flag is set. MigrateOne for an alloca's markers puts the fragment in the
  value expression and the offset in the address expression and gives the new alloca a DIAssignID.
- mem2reg: a deleted store's markers become `#dbg_value`s right before them (the markers are erased at the very end,
  cleanUpDbgAssigns); variables of the alloca's markers without a marker on that store get
  ConvertDebugDeclareToDebugValue; new phis get them too (updateForNewPhi).
- SROA details (SROA.cpp 23.1.5): presplitLoadsAndStores copies the store's DIAssignID onto every split store
  (copyMetadata with MD_DIAssignID), so they share the markers; an unsplittable memcpy into the slice only rewrites
  the markers' address; FCA store splitting migrates with the offset *within the aggregate store* and deletes the
  old markers; migrateDebugInfo for a transfer out of the new alloca uses the destination's own base alloca.
  Verified: all 19 assignment-tracking/sroa tests and `declare-to-assign,sroa` sweeps (goose).
- mem2reg's per-alloca list keeps the first marker of each DebugVariable (variable, fragment, inlinedAt); a
  store's markers become `#dbg_value`s inserted right before each marker. ValueMapper remaps a marker's address
  (kill address when unmapped) and re-tracks its ID (setAssignId always re-tracks, even to the same ID).
- DSE shortenAssignment: an unlinked clone (one fresh DIAssignID shared by all clones of one call) with the dead
  fragment and a poison address after every overlapping marker; when the intersection cannot be computed, or covers
  the whole variable, the marker itself loses its link and address.
- Inliner: callee stores into caller allocas passed as arguments become assignments of the caller's variables
  (trackInlinedStores, markers without inlinedAt only), then all inlined IDs are made unique (fixupAssignments).
- ADCE keeps a `#dbg_assign` of a dead scope if an instruction carries its ID.
- `mergeDIAssignID`: the first ID among the sources then the instruction itself wins; the others are RAUW'd.
- SLP merges the DIAssignIDs of every removed scalar (and dead intermediate vector instruction) into the tree root's
  vectorized instruction; LoopVectorize runs `RemoveRedundantDbgInstrs` on every block after changing anything when
  the module flag is set (LoopVectorizePass::run). Verified: assignment-tracking/slp-vectorizer/merge-scalars.ll,
  loop-vectorize/remove-redundant-dbg.ll (goose).
- `RemoveRedundantDbgInstrs` never deletes a `#dbg_assign` that an instruction links to (`at::getAssignmentInsts`
  non-empty); an unlinked one behaves like a `#dbg_value`. In the entry block (module flag set) it first runs
  removeUndefDbgAssignsFromEntryBlock: kill-location unlinked `#dbg_assign`s before any other definition of their
  aggregate variable (variable + inlinedAt) are deleted.
- salvageDebugInfo of an instruction a `#dbg_assign` uses as its address salvages the address
  (salvageDbgAssignAddress: no stack_value, a kill address when extra values would be needed) and counts as
  salvaged; the value is then salvaged only if it is the instruction too.

## strip-nonlinetable-debuginfo (lib/IR/DebugInfo.cpp stripNonLineTableDebugInfo, DebugTypeInfoRemoval)

Verified with impl/jai's port (pass_strip_nonlinetable_debuginfo.jai): the 5 Transforms/Util tests and a whole-corpus
sweep with `--with-test-flags` (0 differs).

- Every global variable loses `!dbg`; every instruction loses its debug records and `!heapallocsite`. Other
  attachments (`!tbaa`, `!DIAssignID`, ...) keep pointing at the old nodes.
- Remapping is a post-order DFS from each function's `!dbg` subprogram, each `!dbg` location's scope and inlinedAt,
  and each operand of *every* named metadata node (also `!llvm.module.flags`, `!llvm.ident`). It does not descend
  into a subprogram's `retainedNodes` or into compile units below the root. Replacements: DISubprogram → a new one
  (scope = file = the old file, linkageName only if the name is empty, the type → `!DISubroutineType(types: !{})`,
  unit remapped, no declaration / retainedNodes / templateParams / thrownTypes / annotations / targetFuncName,
  `keyInstructions` dropped; distinct stays distinct, a uniqued one becomes distinct only if another uniqued
  replacement with another old linkage name already maps to the same node); DICompileUnit → a distinct
  `emissionKind: LineTablesOnly` copy without enums / retainedTypes / globals / imports (a CU with a dwoId is dropped,
  null); DIFile → itself; lexical blocks → the replacement of their scope; DILocation → line/column/scope/inlinedAt
  only (atom group/rank and isImplicitCode dropped); any other DINode → null; other MDNodes (generic tuples,
  DIExpression, DIGlobalVariableExpression, ...) → a *uniqued* `MDNode::get` of their mapped non-null operands (a
  distinct generic tuple in named metadata becomes uniqued).
- Instruction locations are rebuilt with `DILocation::get` (never distinct). `!llvm.loop` always becomes a fresh
  distinct node (updateLoopMetadataDebugLocations), DILocations in it remapped; a DILocation used as the loop ID
  itself (IndVarSimplify/X86/indvar-debug-value.ll) has one operand when it has no inlinedAt.
- Named metadata is rewritten only once something changed (`Changed` counts only node replacements: subprograms,
  scopes, inlinedAt, named-metadata operands), and null operands are dropped then.
- `strip-debug-declare` (StripSymbols.cpp) is a no-op on parsed IR: the parser upgrades every `llvm.dbg.declare`
  call to a `#dbg_declare` record and the intrinsic declaration is gone.
