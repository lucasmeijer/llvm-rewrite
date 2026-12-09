# Compile-time work on an overloaded machine: CPU numbers were noise, a memory runaway was hard to attribute

- **Date / implementation / unit:** 2026-12-09 / jai / compile-time round 3 (resumed after a model outage)
- **What happened:** the machine ran at load 85-165 on 16 cores for most of the day. `-time-passes` gave 0.40 s and
  1.23 s for the same pass on two consecutive runs, and the `perf` CPU column moves by tens of percent between runs,
  so every decision had to be made on cachegrind instruction counts (`--instr`, exact but ~40x slower: the final
  `perf --impl jai --instr` took 52 minutes). At one point the machine ran out of memory (30 GB used, 0 free);
  processes of several agents (mine and LLVM's own opt) were OOM-killed and the tmux server was restarted, which
  killed my sessions (a callgrind run and the verification chain) and needed manual restarts. Separately, one of my
  own changes made `opt` run away to 10-20 GB (a Jai precedence trap: `cast(u64) a << 32` is `cast(u64)(a << 32)`,
  so a memo key collapsed and merged the wrong attribute sets); I first blamed a build-flag experiment I was trying
  at the same time, because both binaries showed it.
- **Time or effort lost:** ~1.5 h waiting for checks/perf under load, ~30 min misattributing the runaway, ~30 min
  redoing work lost with the tmux sessions.
- **What would have helped:** a per-process memory cap in the harness and in ad-hoc runs (`ulimit -v`): a runaway
  binary on a shared machine takes others down with it. A note in AGENTS.md that CPU timings are only meaningful
  when `uptime` load is below the core count, and that `--instr` is the measure to decide on otherwise.
- **What you did instead:** decided only on cachegrind counts (a small fixed set run in parallel), and ran every new
  optimized binary under `ulimit -v 3000000` first. Recorded the cast trap in impl/jai/NOTES.md. Both should be the
  standard way.
