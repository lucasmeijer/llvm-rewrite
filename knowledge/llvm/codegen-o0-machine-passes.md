# The -O0 machine passes after instruction selection (x86-64)

Verified with `/opt/llvm-23.1.5/bin/llc -O0 -fast-isel=false` on tests/e2e/O0 (58 files) by running the Jai port on
llc's own `-stop-after=finalize-isel` MIR and diffing every later `-stop-after` stage (impl/jai ra_mir_parse.jai).

- Pass names for `-stop-after` in LLVM 23: `phi-node-elimination`, `twoaddressinstruction`, `regallocfast`,
  `prolog-epilog` (not `prologepilog`: "pass is not registered"), `postrapseudos`, `x86-expand-pseudo`
  (not `x86-pseudo`). `llc -O0 -debug-pass=Structure` lists the full pipeline.
- No LiveVariables / LiveIntervals at -O0: PHI elimination splits no critical edges and sets no kill flags;
  TwoAddressInstructionPass's tryInstructionTransform returns false (no commuting / 3-address conversion), so every
  tied pair becomes `%a = COPY %b` + rewrite (source TwoAddressInstructionPass.cpp:1358).
- RegAllocFast allocates bottom-up per block; RegisterClassInfo's order is the TableGen raw order minus reserved
  registers with CSR-aliasing registers moved to the end (so rbx/r12-r15 are used last). Values live across blocks
  are spilled right after their def and reloaded at block entry / before use.
- PEI: X86FrameLowering::assignCalleeSavedSpillSlots creates the FP slot (fixed, -16) and removes RBP from CSI.
  updateLiveness without save/restore points only adds CSR live-ins to the *entry* block (Save == Entry, so the
  worklist is empty) — not to every block.
- Leaf functions use the red zone (`has128ByteRedZone` unless `noredzone`): StackSize shrinks by up to 128 bytes.
  An 8-byte SP adjustment becomes `PUSH64r undef $rax` / `$rcx = POP64r` (emitSPUpdate + findDeadCallerSavedReg).
- `MachineOperand::setReg` clears IsRenamable (MachineOperand.cpp setReg): e.g. MOV32ri64 expansion prints
  `$edi = MOV32ri @.str, implicit-def $rdi` without `renamable`.
- MIR fixed stack objects: yaml `fixedStack` id k is FI k - NumFixedObjects (MIRPrinter numbers from
  getObjectIndexBegin), while CreateFixedObject hands out -1, -2, ... in creation order.
- LivePhysRegs (used by VASTART_SAVE_XMM_REGS expansion) is a SparseSet: erase moves the last element into the hole,
  so live-in lists of the new blocks come out in a scrambled order. Our order of XMM live-ins still differs from llc
  there (alias iteration order of RBP when its PUSH kills it) — harmless, only the live-in list order.
