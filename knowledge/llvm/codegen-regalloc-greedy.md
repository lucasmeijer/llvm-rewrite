# Greedy register allocation (RAGreedy, SplitKit, InlineSpiller) on X86-64

Verified while porting (jai, L5.regalloc, 2026-12-16) by diffing against an assertions `llc -run-pass=greedy,virtregrewriter`
on LLVM's own `-stop-after=machine-scheduler` MIR, both canonicalized through `llc -run-pass=none`.

- **X86 register costs are all 0** without APX (X86RegisterInfo.td: D133902 dropped the R8-R15 costs), and
  `getCSRFirstUseCost()` is 0, so `CSRCost` is 0: `tryAssignCSRFirstTime` and the cost-limited `tryEvict` from
  `tryAssign` never run on x86-64.
- **No subregister liveness** on X86 (`enableSubRegLiveness` false): no subranges, SplitKit never builds copy
  bundles, `trySplitAroundHintReg`'s per-subrange "live after the copy" test never skips a sub-register copy.
- **Hints.** X86's `getRegAllocationHints` only adds NDD/AMX-tile hints; the rest is the generic MRI hint vector,
  filled by `VirtRegAuxInfo::weightCalcHelper` (copy hints sorted physreg-first, then by weight, non-CSR first, then
  register number). Copy hints with a sub-register on our side become the matching super-register.
- **`X86InstrInfo::isSubregFoldable()` is true**: InlineSpiller folds stack slots into sub-register operands
  (e.g. `MOV32r0` defining `%x.sub_32bit` becomes `MOV64mi32 %stack, 0`, a `TEST8rr %x.sub_8bit` reload becomes
  `CMP8mi`).
- **The LoadMI fold of `V_SET0` / `FsFLD0SD` & co. creates a constant-pool entry** (zero / all-ones of a fixed
  type: `<4 x i32>`, double, float, ...), RIP-relative.
- **Kill flags on physregs**: computing a register-unit live range (`LiveIntervalCalc::extendToUses`) clears the kill
  flags of that physreg's uses; greedy computes units lazily (`getRegUnit`) when it checks fixed interference, so
  `-stop-after=greedy` shows some physreg kills dropped. After `virtregrewriter` (`addKillFlags`) the output is
  stable either way.
- **`-run-pass=greedy` on a parsed MIR can differ from the full pipeline's greedy** (example: Shootout/ackermann
  splits %10 around its RSI hint with -run-pass but not in `llc -O2`): compare against the same entry point.
- **MIR block numbers have holes** (bb.31 missing after earlier passes); they change EdgeBundles numbering and
  therefore SpillPlacement's iteration order. A MIR reader that renumbers densely produces different region splits.
