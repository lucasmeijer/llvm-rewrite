# A fail-loudly audit from the code side mostly finds sites no real program reaches; compiling real code finds the ones that matter

- **Date / implementation / unit:** 2026-12-09 / jai / fail-loudly audit (no roadmap unit)
- **What happened:** the task was to inventory every fail-loudly site in impl/jai/src (492 after grouping) and to port
  the ones realistic x86 IR reaches, "in descending likelihood". Judging likelihood from the message alone was guesswork:
  most of the sites that sound plausible (debug records at block ends, C++ EH edge splitting, SROA dereferenceability)
  were never hit, while the six sites real programs did hit were not on anyone's list (an intrinsic missing from the
  generated attribute table because no corpus file declared it, `isSafeToSpeculativelyExecute` of a load inside
  CodeGenPrepare, inline asm memory constraints, `_FORTIFY_SOURCE` calls, `-fstack-protector-strong` tail calls) plus a
  crash on `-g` input. Those came from compiling llvm-test-suite with clang (plain, `-g`, distribution flags) and running
  jai's opt / llc on the ~11000 TUs (impl/jai/tools/testsuite_loud.py).
- **Time or effort lost:** about an hour classifying sites by hand before the empirical run made most of that ranking
  moot; several hours of waiting for publish: origin/main moved during almost every 25-minute ratchet run, and one run
  failed on a SIGXCPU of tests/perf/compile/oggenc.ll::opt (25 s of CPU when rerun alone, limit 120 s) under a load of 20+.
- **What would have helped:** a shared "real code" corpus step in the harness: clang the test-suite once into
  pre-optimization IR (and `-g` / hardening-flag variants), keep it in /persistent, and let `sweep` select it
  (`tests/perf/compile` has four such programs; the loud sites above needed hundreds of TUs). For publishing, a
  ratchet that can reuse the check of an unchanged tree after a rebase that only touched other implementations.
- **What you did instead:** wrote impl/jai/tools/testsuite_loud.py and the inventory script impl/jai/tools/loud_inventory.py;
  reran publish until it went through.
