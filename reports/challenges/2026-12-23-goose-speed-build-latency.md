# Goose speed work: every measurement costs a 25-40 minute build on a loaded machine, and a publish timed out

- **Date / implementation / unit:** 2026-12-23 / goose / opt compile time (goose_speed)
- **What happened:** Speed work is measure -> change -> rebuild -> measure. A goose build of opt (C generation of
  the 71 MB single C file, then clang) took 25-40 minutes wall-clock all day (load average 30-50 from ~10 agents;
  `goose check` alone took 5 minutes). One build's goose process was OOM-killed; a `clang -O2 -g` of the whole
  C file was OOM-killed too. The first publish ran its ratchet check and failed with `[harness] timeout (wall
  3600s)`: the build inside the check did not finish within the harness's hour, partly because my own valgrind
  benchmark runs were adding load. The message ("check --impl goose FAILED (regressions?)") read like a regression.
- **Time or effort lost:** most of the day's wall-clock was waiting for builds (about 8 profiling builds); one
  publish cycle (~1.5 h queued + check) lost to the timeout; ~10 minutes on `tools/aptest.py`, whose
  `src/aptest.goose` no longer compiles (stale since November: a recursion-cycle error through ap_to_cint).
- **What would have helped:** a way to get a line-profiled goose binary without the full C generation (or a
  shared cache of goose's generated C keyed by source hash, like build.sh's binary cache); publish.sh telling a
  build timeout apart from regressions; a note in the brief to keep valgrind sweeps off while one's publish runs;
  aptest kept building (or removed).
- **What I did instead:** batched several changes per build, kept a script that builds the split ThinLTO binary
  with `-gline-tables-only` (documented in impl/goose/NOTES.md "Compile time"), validated APInt division with a
  standalone goose test, and stopped my benchmark runs while the publish's check ran.
