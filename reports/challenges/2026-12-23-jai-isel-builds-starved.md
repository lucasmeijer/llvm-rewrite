# A day of Jai isel speed work spent waiting for builds that kept getting OOM-killed

- **Date / implementation / unit:** 2026-12-23 / jai / llc speed: instruction selection (swarm 2, jai_isel)
- **What happened:** From about 10:30 UTC every optimized Jai build I started (`JAI_BUILD=optimized`, peaks at
  ~6-12 GB) was OOM-killed: more than 25 attempts, none finished by 19:00. x64 builds (~3-4 GB) also failed most
  attempts and queued 20-50 minutes behind 5-7 other Jai builds on `/tmp/jai-build.lock`. The cgroup's oom_kill
  counter went from 69 to 229 over the day. Concurrent goose builds don't take the lock, and the OOM killer always
  picks the biggest process, which is the Jai compile (jai_machine's report has the mechanics). Speed changes need an
  optimized build (instruction counts and byte-identity checks on lua/sqlite3), so nothing could be measured or
  published. One debug x64 build to confirm a two-line crash fix took ~3 hours of retries.
- **Time or effort lost:** ~8 hours of wall-clock waiting. Profiling and code reading went on in parallel, but every
  change sat unverified. I also had to freeze the working tree around pending builds, because a retried build.sh
  re-snapshots src/ and would silently build a different state.
- **What would have helped:** one memory budget for all heavy compiles (goose and Jai on the same lock or
  semaphore, or goose compiles at `oom_score_adj=1000`), and a per-agent view of "my build is N-th in the queue".
  An optimized-build service (one shared build per commit hash, results cached in /persistent) would remove most
  duplicate compiles: several agents build the same origin/main baseline.
- **What you did instead:** Detached retry loops (`setsid nohup`, up to 20 attempts), a separate scratch copy of
  src/ for debug builds so the main tree's pending build stayed well-defined, and code review of the WIP diffs while
  waiting.
