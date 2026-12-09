# Sweeps after a rebase ran a stale binary; whole-corpus sweeps miss what the big perf files find

- **Date / implementation / unit:** 2026-12-03 / jai / pipeline-only silent mismatches (resume of jai_silent2)
- **What happened:**
  - After `git rebase origin/main` in my worktree I started a long sweep batch without rebuilding `bin/`. The
    sweep reported 5 new differs on `tests/e2e/*-g/*` (debug-record placement), which I bisected and reduced before
    noticing they were already fixed upstream: my binary predated the rebase. `sweep --no-build` doesn't say which
    source state the binary was built from, and `build.sh` is skipped on purpose (a rebuild while a sweep runs in
    the same worktree is forbidden).
  - Every whole-corpus sweep of the pipelines I was asked for (default<O2/O3>, thinlto, lto, PGO, a custom
    pipeline; plain and `--with-test-flags`, ~25 runs) came out at 0 differs, but the four `tests/perf/compile`
    programs, which `sweep` leaves out by default, had four more silent mismatches (ArgumentPromotion's module
    LastUnique, block numbers of a spliced body, SLP's reinsertion of removed names). They only show up on large
    real programs, where a counter that is off by one eventually meets a name collision.
  - `scripts/publish.sh` needed 3-4 attempts each time because origin/main moved during the ~10 min check.
- **Time or effort lost:** ~30 min on the stale-binary differs; publishing took 40-60 min of wall time per push
  (background, but it delays the next publish).
- **What would have helped:** `sweep` printing the source hash (or commit) the binary was built from, or warning
  when `src/` is newer than `bin/`; the Sweeps section of docs/testing.md suggesting `'tests/perf/compile/*'`
  (with `--timeout 240`) as a standard second run for whole pipelines.
- **What you did instead:** rebuilt and rechecked; ran every pipeline over tests/perf/compile as well; used a gdb
  Python breakpoint on `ValueSymbolTable::makeUniqueName` to find where a name counter diverged (recipe in
  knowledge/llvm/textual-ir.md).
