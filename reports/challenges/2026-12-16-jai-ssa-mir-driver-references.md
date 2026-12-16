# Checking one machine pass against llc: which reference, and which differences are real

- **Date / implementation / unit:** 2026-12-16 / jai / L5.machine-ssa (SSA machine passes)
- **What happened:** every SSA pass is checked by feeding llc's own MIR (`llc -stop-before=P`) to our pass
  (`-jai-ra-mir=… -jai-run-pass=P`) and diffing with llc's output. There are two possible references,
  `llc -stop-after=P x.ll` and `llc -run-pass=P in.mir`, and neither is exact: `-stop-after` skips the MIR round
  trip (so block numbers, use-list order, unnamed allocas and successor probabilities differ from what our parser
  rebuilds), while `-run-pass` reparses (MIParser renumbers blocks, normalizes successor probabilities, cannot link
  unnamed allocas — and llc's own stack-coloring segfaults on such MIR). On the 1933-program test-suite sweep most
  of the "diffs" were these artifacts; each one cost a round of reading 5000-line MIR to classify (peephole-opt's
  optimizeExtInstr diff, for example, was the use-list order: `-run-pass` gave exactly our output). Two agents
  (liveness and I) independently fixed the same driver gaps (stack ids with holes) on the same afternoon.
- **Time or effort lost:** ~1.5 h classifying artifact diffs; a rebase conflict in ra_mir_parse.jai.
- **What would have helped:** one shared, documented "check a machine pass" script in the repo (not in /tmp) that
  uses `-run-pass` by default, knows the known artifact classes, and that every backend agent extends — plus an
  owner for the MIR driver. A harness check kind for single machine passes would make these sweeps part of the
  ratchet instead of private /tmp tooling.
- **What you did instead:** /tmp/jai_l5_ssa/cmp.sh (RUNPASS=1 for `-run-pass`), sweep scripts over the test-suite
  IR, and fixed the driver gaps I hit (EH labels, block attributes, probability normalization, offsets without a
  pointer, inf/nan constants). Notes in impl/jai/NOTES.md "SSA machine passes".
