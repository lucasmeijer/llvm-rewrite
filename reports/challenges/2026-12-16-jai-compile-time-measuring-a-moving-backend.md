# Compile-time work on a backend that five other agents were rewriting the same day

- **Date / implementation / unit:** 2026-12-16 / jai / L5.compile-time
- **What happened:** The task was to make jai's llc/opt build programs fast compared with LLVM and to watch the
  new -O2 machine passes as they landed. Three things got in the way. (1) The perf corpus had no `llc -O0` rows
  and no llc rows at all for the scaling shapes, so the worst problems (a quadratic type legalizer that OOM-killed
  the diamonds shape, quadratic switch lowering, a per-function module scan in objc-arc-contract, a stack overflow
  in SCEV) were invisible until I added those rows; `llc` had no `-time-passes` either. (2) Every comparison needs
  a reference build of exactly the same base, but origin/main moved every 20-30 minutes (other agents landing
  passes), and the optimized build takes 5-9 minutes under load, so most "before/after" numbers needed a rebuilt
  reference worktree first. (3) The publish queue: one publish took ~70 minutes of waiting, and I was asked to
  withdraw one to let another agent through.
- **Time or effort lost:** ~1 h waiting for optimized builds, ~1.5 h in the publish queue (most of it in
  parallel with other work), ~20 min rebuilding reference trees after rebases.
- **What would have helped:** llc rows (both levels) in the perf corpus from the start of L3 — a backend unit
  should be judged by compile-time scaling too, not only `::run`; a harness command that diffs one implementation's
  generated `.s` of every `::run` test against another build (I wrote /tmp scripts for it: `asmdiff.py`, compare
  with `JAI_TEMP_POISON=1`); and a cheaper "optimized-enough" build mode for profiling (the x64 build is 5-8x
  slower and its profile is misleading, the optimized one takes 5-9 min).
- **What you did instead:** added the rows to `harness/lrh/perfgen.py` (`llc -O0/-O2 -mtriple=...` per shape,
  `llc -O0` per program), added `llc -time-passes` (per machine pass and per SelectionDAG phase), wrote
  `impl/jai/gen/perf_report.py` for the tables, and used ".s byte-identical on all 780 ::run tests + the three big
  programs at -O0/-O2, with temp poisoning" as the behaviour check for every change. Reporting the other agents'
  blow-ups to them (with a repro command and the callgrind toggle) worked well: all of them fixed theirs within
  an hour.
