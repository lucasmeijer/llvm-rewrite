# L3.calls/L3.abi work kept depending on other agents' unpublished prerequisites; the O2 test-suite sweep found more than the corpus

- **Date / implementation / unit:** 2026-12-16 / jai / L3.calls, L3.abi (then -O2 sweep, DWARF EH)
- **What happened:**
  - Nearly every L3.abi exit test was blocked on something owned by another agent (ConstantFP / fmuladd: float;
    memcpy / aggregates: mem; extractvalue: misc; `<2 x float>`: l4; live-in copies: arith and misc, both of whom
    fixed it in parallel). To test my own pieces (byval, va_copy, struct-member vectors) I cherry-picked their
    unpublished commits into my branch, which later cost several rebase conflicts (patch-identical commits drop
    cleanly, but ones I had resolved conflicts in did not) and once an aborted rebase left in the shared publish
    worktree (`/work-wt/.publish-<name>`), which made the next publish fail with "already a rebase-merge directory".
  - The x64 build OOM-killed repeatedly in the first hour (six agents compiling the same tree, ~3.5 GB each) until
    build.sh got its flock; one full regeneration of the TableGen'd tables took 8.5 minutes under memory pressure.
  - Publishes waited 20-40 minutes in the queue; a check started before another agent's push was invalidated.
  - The corpus said "complete" long before real programs worked: the -O2 sweep over llvm-test-suite showed 57 C++
    programs failing on `invoke` and others on CFI (no CFIInstrInserter: unwinding through landing pads after an
    epilogue aborted) — none of which any corpus test exercises (the harness has no C++ test sources).
- **Time or effort lost:** ~1 h on OOM-killed builds and waiting for prerequisites at the start; ~45 min on rebase
  conflicts from cherry-picked commits; ~1.5 h waiting in the publish queue overall (worked in parallel meanwhile).
- **What would have helped:**
  - Landing the cross-cutting enablers (live-in copies, hasCalls, ConstantFP, memcpy, aggregates) first, by one
    agent, before splitting the backend into six parallel areas.
  - `publish.sh` cleaning up (`git rebase --abort`) its detached worktree when it is killed or finds a stale
    rebase directory.
  - C++ sources in the corpus (`tests/e2e/src/**/*.cpp` via clang++ in `from-c`), at least for exceptions, so
    "unit complete" covers EH.
  - The test-suite sweep script from the start (now `impl/jai/tools/backend_testsuite_sweep_o2.py`): it found the
    real gaps within minutes.
- **What I did instead:** cherry-picked prerequisites locally for testing only and published my commits on top of
  main once theirs landed; wrote ad-hoc C/C++ programs under /tmp to verify ABI behaviour against clang, turned four
  of them into function/abi tests; wrote the -O2 sweep script and routed its buckets to the owners.
