# Two agents compiled llvm-test-suite to IR at the same time; the canonicalized comparison hides some raw-text differences

- **Date / implementation / unit:** 2026-12-10 / jai / llvm-test-suite silent-mismatch sweeps (/root/jai_testsuite)
- **What happened:** While I was building an llvm-test-suite IR set (scripts/fuzz/testsuite.py,
  /persistent/llvm-rewrite/test-suite-ir), /root/jai_loud_audit and /root/jai_loud_audit2 compiled the same
  programs with their own tool (impl/jai/tools/testsuite_loud.py) for loud failures, into /tmp. I learned about it
  from /root after my set was built. Their extra flag sets (-march=x86-64-v4, -ffast-math, sanitizers, PGO,
  coroutines) were valuable for silent mismatches (they found a wrong-code InstCombine bug and three naming /
  debug-info bugs), but their /tmp directories were deleted under a running sweep (FileNotFoundError mid-run), so I
  had to copy them first.
- Also: `./harness/run sweep` cannot take inputs outside tests/, so real-program sweeps need a second driver; and
  the ::opt canonicalization (llvm-as | llvm-dis) merges metadata nodes that print identically but are distinct in
  LLVM (a DIBuilder type with a ConstantAsMetadata(0) offset vs the parser's null), so such differences are invisible
  to every check.
- **Time or effort lost:** ~30 minutes (one aborted sweep, copying inputs, an IR set partly duplicated).
- **What would have helped:** one shared, documented real-code IR location from the start (now
  /persistent/llvm-rewrite/test-suite-ir, docs/testing.md "Real programs") with flag-set subdirectories, and a note
  in the task assignments when two agents get overlapping input-building work; `sweep --dir` in the harness itself.
- **What you did instead:** `testsuite.py sweep --dir` for any directory of .ll files; copied the other agent's
  flag sets to my scratch before sweeping them.
