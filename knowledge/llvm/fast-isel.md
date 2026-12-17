# FastISel (llc -O0's instruction selector)

Verified against LLVM 23.1.5 (`lib/CodeGen/SelectionDAG/FastISel.cpp`, `SelectionDAGISel.cpp`,
`lib/Target/X86/X86FastISel.cpp`) and by matching `llc -O0 -stats` counts exactly with the Jai port on
tests/perf/compile lua and sqlite3 (instructions selected, target-independent / target-specific, dead instructions
removed, DAG / fast blocks, entry blocks whose arguments fell back).

- `llc -O0` uses FastISel (`TM.getO0WantsFastISel()`); `-fast-isel=false` gives the plain SelectionDAG. Functions
  with a `swiftasync` argument never use it (`dontUseFastISelFor`). optnone functions at -O1+ do (OptLevelChanger).
- Per block, bottom-up from the terminator. An instruction is skipped when `!mayWriteToMemory && !isTerminator &&
  !isEHPad && !ValueMap.count(I)` (isFoldedOrDeadInstruction): operands that FastISel asked for get a vreg in the
  ValueMap (`InitializeRegForValue`) *before* their definition is reached, which is what keeps them alive.
- On failure: a `call` (no operand bundles) is selected alone by the SelectionDAG (`SelectBasicBlock(I, I+1)`,
  its result vreg pre-created) and FastISel continues above it; any other failure (including the terminator)
  hands `[block begin, I]` to one SelectionDAG. SelectionDAG code goes at the top of the block (after the local
  values), FastISel's code for later instructions stays below it.
- Values flow between the two through `FuncInfo.ValueMap`: the DAG part exports every instruction in the ValueMap
  (`CopyToExportRegsIfNeeded`), and the DAG's `getValueImpl` of a not-yet-selected instruction creates its vreg
  (InitializeRegForValue + CopyFromReg). When FastISel later defines that value in another vreg, `updateValueMap`
  records `RegFixups[old] = new`; `runOnMachineFunction` applies them (replaceRegWith, before EmitLiveInCopies).
- With FastISel enabled, SelectionDAG argument lowering exports *every used* argument
  (`isOnlyUsedInEntryBlock(A, FastISel)` is `A->use_empty()`), and the stack protector inserts its IR check
  (`SupportsSelectionDAGSP` is false).
- Local values: constants / global addresses / static alloca addresses are materialized in the "local value area"
  at the top of the block and cached in LocalValueMap only until the next instruction (`flushLocalValueMap` at the
  start of every `selectInstruction`, which also erases materializations nobody used). `setLastLocalValue` sets
  EmitStartPt too: the argument copies emitted by `fastLowerArguments` stay above everything else in the entry block.
- X86 at -O0 (static relocation model): global addresses are materialized with `MOV64ri` (`movabsq $sym`), not
  RIP-relative LEA; non-dso_local globals go through a GOTPCREL load.
- The `fastEmit_*` tables are tablegen'd (`llvm-tblgen -gen-fast-isel X86.td`); the Jai port translates
  X86GenFastISel.inc mechanically (impl/jai/gen/gen_x86_fast_isel.py).
