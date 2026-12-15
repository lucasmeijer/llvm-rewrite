# Six agents on one backend: shared builds, a slow publish queue and cross-agent dependencies

- **Date / implementation / unit:** 2026-12-15 / jai / L3.float (and all FP at -O0)
- **What happened:** (1) In the first 20 minutes every x64 build was OOM-killed: three agents compiled at once
  (~4 GB each) in the shared 12 GB cgroup, build.sh retried, and all retries collided again (two 10-minute runs lost).
  A `flock /tmp/jai-build.lock` around the compile fixed it (landed in fbbf706e). (2) Publishing a small commit takes
  30-60 minutes: every publish runs the full 26k-check ratchet, and with up to nine publishes running at once each one
  crawls. The first publish was also blocked by a flaky ratchet test (SimpleIndirectCall prints Hello/Goodbye
  depending on garbage). (3) Two of the five L3.float tests are blocked on another agent's unpublished work
  (BUILD_VECTOR zero splats for memset, in jai_l4's branch); my FP intrinsics had to be written on top of
  cherry-picked, unpublished commits of jai_l3_mem (sd_intrinsics.jai) and jai_l3_arith (makeLibCall, live-in
  copies), so they can only land after those do.
- **Time or effort lost:** ~25 minutes of OOM-killed builds; ~1.5 hours of publish wall time (worked on other things
  meanwhile, but every rebase/reorder of cherry-picked commits cost a few minutes and some risk).
- **What would have helped:** build serialization from the start; a publish mode that runs only the backend-relevant
  part of the ratchet (`tests/e2e`, `tests/function` ::run) when a commit touches only backend files, or a shared
  queue that batches several agents' commits into one ratchet run; assigning shared prerequisites (intrinsic
  dispatch, libcall helper, BUILD_VECTOR) to one agent with a deadline before the dependent units start.
- **What you did instead:** flock in build.sh; per-unit testing with hand-written .ll files + C drivers diffed
  against llc -O0 binaries (much faster than the harness for iterating); cherry-picked the prerequisites locally and
  reordered my commits so the independent ones could be published first.
