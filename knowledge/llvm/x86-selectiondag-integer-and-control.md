# SelectionDAG (x86-64): integer arithmetic, control flow, combiner and scheduler facts

Verified against `/opt/llvm-23.1.5/bin/llc -O0 -fast-isel=false -global-isel=false -stop-after=finalize-isel`
(MIR diffs of the Jai port on tests/e2e/O0 and scratch programs) and by reading the cited sources.

## DAGCombiner visit order

- `DAGCombiner::Run` (DAGCombiner.cpp ~1850) only sorts the DAG topologically when `TLI.useTopologicalSorting()`
  (or `-combiner-topological-sorting`) is true. In 23.1.5 **no target overrides it** (grep the tree: only the
  `TargetLowering.h` default `return false` exists), so for x86 it pushes `DAG.allnodes()` in list order and
  `getNextWorklistEntry` pops the back: the most recently created node is visited first (users before operands
  in the first combine, where AllNodes is in creation order; reverse topological order after the type legalizer
  and LegalizeDAG, which call AssignTopologicalOrder).
- The order is observable: `(urem x, 3) == 0` becomes `imul; cmp` only because SETCC is visited before UREM
  (SimplifySetCC's buildUREMEqFold); `llc -O2 -combiner-topological-sorting=true` visits UREM first and emits the
  magic-multiply remainder instead. Verified on a scratch test against /opt/llvm-23.1.5/bin/llc (jai_codegen).

## -O0 still runs much of the SelectionDAG machinery

- Plain `llc -O0` uses **FastISel**; `-fast-isel=false` gives the SelectionDAG path, which is what the Jai port
  mirrors. Runtime of -O0 programs differs between the two (e.g. Shootout/sieve: FastISel 4.0 s user, DAG path
  5.9 s), so a DAG-path -O0 binary near the harness's 10 s run limit can time out where FastISel's doesn't.
- The **DAGCombiner runs at -O0** (CodeGenAndEmitDAG calls Combine at every level). Visible effects: `x * 2^k`
  becomes a shift, `x / c` and `x % c` become multiply-by-magic sequences (BuildSDIV/BuildUDIV; X86
  `isIntDivCheap` is only true with minsize), `(sext/zext (load))` becomes an extending load,
  `xor (setcc), 1` becomes the inverted setcc, `setcc x, C, ge` becomes `gt C-1`, and
  `brcond (and (setcc), 1)` loses the AND through SimplifyDemandedBits, so X86 LowerBRCOND sees the SETCC and
  emits `CMP; JCC` instead of `SETCC; TEST; JCC`.
- **Switch lowering at -O0** (SwitchLoweringUtils.cpp): the *whole-range* jump table is tried (min 4 clusters,
  density ≥ 10 %, range ≤ UINT_MAX); the partitioning, bit tests, binary trees and dominant-case peeling are
  skipped (`OptLevel == None` returns). `buildJumpTable` still declines ranges that `isSuitableForBitTests`, which
  then stay a comparison chain.
- **FindMergedConditions runs at -O0**: `br (and/or i1 a, b)` is split into branches unless X86's
  `getJumpConditionMergingParams` + `shouldKeepJumpConditionsTogether` keep them (base cost 2, +1 for and-of-two-eq;
  or-of-two-eq always splits). Without BPI (-O0) the likely/unlikely biases never apply.

## Scheduler (ScheduleDAGRRList: the source list scheduler at every opt level)

- **x86 uses the source list scheduler at -O2 too, not BURR/ILP.** `createDefaultScheduler`
  (SelectionDAGISel.cpp:311) returns `createSourceListDAGScheduler` when
  `ST.enableMachineScheduler() && ST.enableMachineSchedDefaultSched()`, before it looks at the TLI preference, and
  `X86Subtarget::enableMachineScheduler()` returns true (X86Subtarget.h:436). X86's `setSchedulingPreference(ILP /
  RegPressure)` is therefore dead. Verified: `llc -O2` output is byte-identical to `llc -O2 -pre-RA-sched=source`
  and differs from `-pre-RA-sched=list-burr` (tests/e2e/O2/intrinsics/frame_return_address.ll). The source queue
  also skips `PrescheduleNodesWithMultipleUses` (`initNodes`: `!TracksRegPressure && !SrcOrder`).
- **Leaf nodes have IROrder 0**, except `GlobalAddressSDNode`: `ConstantSDNode`, `ConstantFPSDNode`, `RegisterSDNode`,
  `FrameIndexSDNode`, `ConstantPoolSDNode`, `ExternalSymbolSDNode`, `JumpTableSDNode`, `BlockAddressSDNode`, ... are
  all constructed as `SDNode(opc, 0, DebugLoc(), VTs)` (SelectionDAGNodes.h), and a CSE hit keeps
  `min(0, order)` (UpdateSDLocOnMergeSDNode). `src_ls_rr_sort` then ranks them by BURRSort only, so a constant is
  materialized next to its use. Giving them the creating instruction's order makes ConstantHoisting's
  `bitcast i64 C to i64` (placed at the block top) pin `movabs` there, live across every call in the block.
- `createSourceListDAGScheduler` = bottom-up RR list scheduling with `src_ls_rr_sort`: IR order first, then
  BURRSort. Unit latencies (`forceUnitLatencies`), TokenFactor latency 0, no hazard recognizer, no ready filter.
- `RegReductionPQBase::getNodePriority` compares `getOpcode()` with `TargetOpcode::EXTRACT_SUBREG` /
  `SUBREG_TO_REG` / `INSERT_SUBREG`, but machine nodes' `getOpcode()` is `~MachineOpcode`, so that early return
  never fires (ScheduleDAGRRList.cpp getNodePriority).
- Several SETCCs reading one CSE'd compare with EFLAGS-clobbering nodes between them need **backtracking or
  cloning** (`PickNodeToScheduleBottomUp` → `BacktrackBottomUp` / `CopyAndMoveSuccessors`); EFLAGS'
  cross-copy class (GR64) differs from CCR, so the CMP is duplicated rather than copied.

## Type legalization

- i128 `sdiv/udiv/srem/urem` are libcalls `__divti3/__udivti3/__modti3/__umodti3` (makeLibCall from
  ExpandIntRes_*), chained to the entry node; the result is SplitInteger'd (`trunc`, `trunc (srl 64)`).
- `PromoteIntRes_TRUNCATE` with an *expanded* operand truncates the unexpanded value (a no-op when it already has
  the promoted type) — LSR at -O2 creates i65 IVs (`zext i64 to i65`, `mul i65`) that exercise this and
  `ExpandIntRes_*_EXTEND` from a promoted type wider than the half.

## Misc

- `SelectionDAGISel::runOnMachineFunction` emits the argument live-in COPYs at the top of the entry block after
  selecting all blocks (`MachineRegisterInfo::EmitLiveInCopies`, last-added first).
- `MachineInstr::addOperand` ties explicit uses to defs from the MCInstrDesc `TIED_TO` constraints; without that
  TwoAddressInstruction does nothing.
- Symbol addresses as immediates: `X86DAGToDAGISel::isSExtAbsoluteSymbolRef(32, N)` is true for any
  `Wrapper(GlobalAddress)` without `!absolute_symbol` when the code model isn't Large and the global isn't
  `TM.isLargeGlobalValue`. So with the small code model and dso_local globals, `icmp eq ptr %p, @g` selects
  `cmpq $g, %rdi` (CMP64ri32 via `i64relocImmSExt32_su`), not `movl $g` + `cmpq %reg`. lua -O2 has 194 of these.
  With `!absolute_symbol` the range decides; `classifyGlobalReference` then returns MO_ABS8 (umax < 128) or
  MO_NO_FLAG before any dso_local logic, and `getGlobalWrapperKind` never makes it RIP-relative. Verified with a
  small test (dso_local constant, `code_model "large"` global, `!absolute_symbol !{i64 0, i64 256}`)
  against llc 23.1.5, X86ISelDAGToDAG.cpp isSExtAbsoluteSymbolRef / selectMOV64Imm32 / selectRelocImm.
- `X86DAGToDAGISel::PreprocessISelDAG` visits every node in AllNodes, dead ones too. The tail call's
  `X86ISD::TC_RETURN` is the root and has no uses; its callee-load move (`isCalleeLoad` + `moveBelowOrigChain`,
  only above -O0) gives `jmpq *24(%rax)`. If you skip use-less nodes, that move never happens. Note `isCalleeLoad`'s
  `Callee.hasOneUse()` is the value's use count: the load node also has its chain use. The pattern predicate
  `X86tcret_enough_regs` calls `checkTCRetEnoughRegs` (GR64_TC: 10 registers minus RSP/RIP, minus 2 for the load's
  base/index; each GPR argument register operand of the TC_RETURN counts). Verified with small tail-call / indirect
  call tests against llc 23.1.5.
- Flag-using read-modify-write ops (`decl (%rdi)` followed by a branch on ZF) are formed only by
  `foldLoadStoreIntoMemOperand` in `Select(ISD::STORE)`; the tablegen RMW patterns cover only the cases where the
  flags are unused. Shift amounts: `tryShiftAmountMod` turns `shl x, (63 ^ n)` into `notb %cl` and `shl x, (96 - n)`
  into `leaq 96(%rsi), %rcx; negq %rcx`. Both run at every opt level (they are in Select, not in a combine).
