# Register allocation infrastructure at -O2: liveness, coalescing, pre-RA scheduling

Facts verified against llc 23.1.5 (by diffing MIR after `-run-pass=` / `-passes='print<live-intervals>'` on
llc -O2 output for the tests/e2e and tests/function O2 corpus; /root/jai_l5_liveness, 2026-12-16).

- `llc -O2 -debug-pass=Structure`: ... X86 DynAlloca Expander, MDT, MLI, Tile Register Pre-configure, Detect Dead
  Lanes, Init Undef, Process Implicit Definitions, Remove unreachable machine basic blocks, Live Variable Analysis,
  Eliminate PHI nodes, Two-Address instruction pass, Slot index numbering, Live Interval Analysis, Register
  Coalescer, Rename Disconnected Subregister Components, MBFI, Machine Instruction Scheduler, ..., Greedy.
- `llc -O2 -regalloc=fast` keeps that whole optimized pipeline (coalescer, scheduler) and runs RegAllocFast in place
  of greedy; useful as an end-to-end reference before greedy exists. Coalesced code allocated by the fast
  allocator is slower than uncoalesced code (long live ranges spill at every block boundary).
- `llc -x mir in.mir -passes='print<live-intervals>'` prints LiveIntervals (register units named by their root
  registers, vregs as `%N [start,end:valno)... valno@def  weight:0.000000e+00`, then `RegMasks:`). Register unit
  ranges appear only when computed: live-ins of the entry block (and EH pads) eagerly, others lazily.
- SlotIndexes numbers instructions 16 apart (InstrDist = 4 * 4 slots: B, e, r, d) starting at 0 for the first
  block's start; one blank entry between blocks; debug instructions and pseudo probes get no index.
- X86 has subregister liveness off: no subranges anywhere, RenameIndependentSubregs does nothing,
  ScheduleDAGInstrs TrackLaneMasks is false.
- The coalescer runs with JoinGlobalCopies = true (X86 enableMachineScheduler), JoinSplitEdges = false,
  terminal rule on. Rematerialization (reMaterializeDef) is a large part of its effect: MOV32r0 / MOV32ri64 @global
  feeding a physreg copy get rematerialized as `$rdi = MOV32ri64 @str`, `dead $eax = MOV32r0 ..., implicit-def $al`.
  When the copy is partial (`$al = COPY %x.sub_8bit`) reMaterializeDef computes the register unit ranges of the
  destination, and computing a unit range clears the kill flags of every use of the unit's super-registers
  (LiveIntervalCalc::extendToUses), which is why `RET 0, killed $eax` loses its `killed` after coalescing.
- The pre-RA GenericScheduler on X86 is bottom-up only (default policy; X86 does not override
  overrideSchedPolicy), tracks register pressure only for regions with more than half the allocatable GR64
  registers of instructions (> 7), uses SandyBridgeModel for "generic"/"x86-64" (IssueWidth 4, MicroOpBufferSize
  168), no hazard recognizer, no memop clustering; macro fusion (TuningMacroFusion) clusters the cmp/test/add/...
  feeding the region's exit JCC with ExitSU.
- TwoAddress at -O2 unfolds a folded load when the tied source is not killed (ADD32rm -> MOV32rm + ADD32rr) using
  the reverse memory-fold tables.

## Comparing single passes on llc's MIR (`-stop-before=P` then `-x mir -run-pass=P`)

- The MIR parser renumbers: blocks get numbers in layout order (MIParser.cpp:828 `CreateMachineBasicBlock`), so
  `bb.N` in the input is only a name, and a split-edge block printed as `bb.7` between `bb.3` and `bb.4` comes back as
  `bb.4`. Fixed objects are created in yaml order (MIRParser::initializeFrameInfo), so yaml id k becomes FI -(k+1)
  and is printed back as `fixed-stack.(n-1-k)`: a round trip reverses fixed-stack ids. `%stack` ids may have holes.
  Verified by diffing `llc -x mir -run-pass=register-coalescer` output against its input on tests/e2e/O2.
- Under `-run-pass` there is no MachineLoopInfo, so PHIElimination's SplitPHIEdges (getAnalysisIfAvailable) runs with
  MLI == nullptr and splits more critical edges than in the full pipeline, where MLI is available.
