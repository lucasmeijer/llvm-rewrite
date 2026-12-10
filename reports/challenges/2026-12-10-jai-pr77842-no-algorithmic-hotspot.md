# A "fix the algorithmic hot spot" task where the profile showed none

- **Date / implementation / unit:** 2026-12-10 / jai / jai_small_gaps (LoopUnroll/pr77842.ll under `loop-unroll`)
- **What happened:** the task said pr77842 takes >60 s CPU on the x64 check build vs LLVM ~9 s and asked to "profile
  and fix the algorithmic hot spot". callgrind of both tools on a 1/8-size variant (`-pragma-unroll-threshold=2048`)
  showed identical call counts to the call (isImpliedCond 197,898, getMinusSCEV 197,898, getAddExpr 201,509, ...):
  the quadratic walk is LLVM's own (isLoopBackedgeGuardedByCond over ~2048 dominating branches per IV user, 98% of
  LLVM's time too). Every SCEV function costs a uniform ~12-13x LLVM's instructions in the x64 build. What was really
  wrong was memory: 5.3 GB of temp, because nothing released a query's scratch memory until the pass ended.
- **Time or effort lost:** ~1.5 h: building the comparison (gdb sampling needs the process under gdb, ptrace
  attach is not permitted; callgrind of the full case takes many minutes), then constant-factor tuning that only got
  74 -> 65 s.
- **What would have helped:** a note in the task of how the time ratio was measured (x64 vs LLVM release) and that
  the x64 backend alone is 5-8x; the NOTES.md perf section already said the optimized build is within 2x of LLVM
  here. A harness helper that runs callgrind on our tool and LLVM's and diffs call counts per function name (the
  mapping is manual today) would make "is it algorithmic?" a two-minute question.
- **What you did instead:** released each guard query's temp in the dominator walks (5.3 GB -> 36 MB, checked
  with JAI_TEMP_POISON=1 on the full ratchet), a few hot-path constant-factor fixes, and documented the profile in
  impl/jai/NOTES.md. The test still exceeds the sweep's 60 s on the x64 build (~65 s).
