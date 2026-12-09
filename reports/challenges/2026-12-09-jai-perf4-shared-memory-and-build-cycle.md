# Perf round 4: optimized builds OOM-killed by other agents' builds, and a publish failed on a CPU-time limit under memory pressure

- **Date / implementation / unit:** 2026-12-09 / jai / compile-time round 4 (opt -O2 CPU and RSS)
- **What happened:** Every measurement needs the optimized Jai build (LLVM backend, ~4-5.5 GB peak, 10-15 minutes
  on the loaded machine). Two of my optimized compiles were OOM-killed (exit 137, no message: the output file was
  0 bytes) while another agent's optimized build (5.5 GB RSS) ran in the same cgroup; `memory.max` is 12 GB and
  counts kernel memory (3-4 GB at times), so two optimized builds plus a check do not fit. Separately, the first
  `scripts/publish.sh` attempt failed its ratchet on `tests/perf/scaling/calls/n8000.ll::opt` with
  `opt exited with -24` (SIGXCPU, the 240 s CPU limit) twice, although the same x64 binary takes 64-67 s of CPU on
  that test when the machine is calmer: under cgroup memory pressure, reclaim runs in the allocating process and
  is charged to its system time, so the CPU-time limit is not load-independent after all.
- **Time or effort lost:** ~45 minutes of rebuilds (two killed compiles of ~10 minutes each, found only by the
  missing binary), ~40 minutes for the failed publish attempt, plus the rebase it forced.
- **What would have helped:** a machine-wide slot for optimized Jai builds (like the harness job slots, e.g. a
  flock in /tmp that build.sh takes for `JAI_BUILD=optimized`), and build.sh / the harness printing "killed
  (OOM?)" when a compile dies with 137 (build.sh retries it, but a direct compile into /tmp, needed to build while
  a check uses bin/, does not). For the CPU limit: report the user/system split in the timeout message, so a
  system-time blowup is recognizable as memory pressure rather than a slow algorithm.
- **What you did instead:** a small wrapper script that waits until no `jai-linux ... optimized` process runs,
  then compiles into /tmp and retries on exit 137; checked `/sys/fs/cgroup/memory.events` (`oom_kill`) to confirm.
  For publish: timed the test with both binaries (new 64 s vs old 74 s CPU), rebased, reran the ratchet when the
  load was lower.
