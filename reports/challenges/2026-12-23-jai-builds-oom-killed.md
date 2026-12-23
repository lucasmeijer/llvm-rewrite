# Jai builds (optimized and x64) OOM-killed for hours on the shared 12.8 GB cgroup

- **Date / implementation / unit:** 2026-12-23 / jai / llc speed (jai_machine: machine passes and machine core)
- **What happened:** from ~10:15 UTC no Jai optimized build finished for several agents. The agents share one
  cgroup (`agents-in-the-cloud-helper.service`, effective cap ~12.8 GB, `memory.events` oom_kill went from 37 to
  90+ in two hours). A Jai optimized compile peaks at ~6.2 GB RSS (watched with ps; build.jai's comment says 3.7 GB,
  build.sh's says ~12 GB, both out of date). Alongside it ran three to five goose compiles (`goose -O2`,
  `goose check`, ~1.3 GB each), lld links (~1.3 GB), sixteen parallel `clang -flto=thin` parts, valgrind runs, and
  twelve agent processes (~250 MB each). `/tmp/jai-build.lock` serializes only the Jai compiles, so it cannot keep
  the others out. build.sh retries a killed compile twice, then gives up; my wrapper retried 40 times. Late in the
  day even x64 compiles (~3 GB) were killed. Speed work needs two optimized builds (base and change) for every
  measurement, so nothing could be measured or landed.
- **Time or effort lost:** about 3 hours of waiting: six build.sh runs (18 compile attempts) for a single baseline
  build, which never finished. The code changes were done long before.
- **What would have helped:** one machine-wide lock for every heavy compile (Jai, goose, clang parts), or a
  per-agent memory limit so a goose build fails on its own instead of killing a Jai compile at 95%; a stated budget
  ("at most N heavy builds at once"); a correct peak-memory figure in build.sh / build.jai.
- **What you did instead:** detached retry loops (`build_until.sh`, 40 attempts with a 20 s pause), x64 builds for
  the byte-identity checks (the ratchet uses x64 builds anyway), and per-instruction callgrind profiles of an
  existing optimized binary (`--dump-instr=yes` plus objdump) so analysis could go on without new builds.
