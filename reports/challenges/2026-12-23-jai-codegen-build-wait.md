# Each debug build of impl/jai took 10-46 minutes of lock wait and OOM retries on the shared machine

- **Date / implementation / unit:** 2026-12-23 / jai / L5 code quality (jai_codegen: shuffle combining,
  SimplifyDemandedVectorElts, SimplifyDemandedBits)
- **What happened:** an x64 debug build of impl/jai compiles in seconds of CPU, but `build.sh` serializes every
  compile machine-wide on `/tmp/jai-build.lock`, and with ~10 agents building and running checks (load average
  40-60 on 16 cores, ~5 GB free) the compiles were often OOM-killed and retried. Measured today: 7m20, 7m52, 8m29,
  16m26, 12m12, and 46m26 for a build that was killed three times and failed. A compile error then costs another full
  wait, so finding three simple type errors in a new 1800-line file took about 25 minutes. The same load stretched an
  e2e `::run` sweep from 18 to 48 minutes and stalled a publish check ("worker pool stalled twice ... aborting").
  A background `until grep ...; done` waiter at the 10-minute tool limit also killed a build that was started in the
  same shell (it has to be `setsid nohup` even for a debug build).
- **Time or effort lost:** roughly 3 hours of the day waiting on builds and re-running killed ones.
- **What would have helped:** a way to type-check without producing a binary (Jai `-check` style front end only,
  without the 4 GB backend peak) that doesn't need the global lock; or a lock that admits two debug compiles while
  no optimized compile runs; or fewer agents per machine during compile-heavy phases. A note in BRIEF that even debug
  builds must be detached would have saved one killed build.
- **What you did instead:** wrote larger batches of code between builds, checked every new top-level name for
  clashes with grep before compiling (two of the first errors were name clashes), and started builds with
  `setsid nohup`.

## Also: a squash with `git reset --soft origin/main` almost reverted other agents' work

publish.sh runs `git fetch` in the shared repository, so `origin/main` can move under a worktree between a
rebase and a later `git reset --soft origin/main` (which I used to squash WIP commits). The squash commit then
carried my old tree on top of the new origin/main: 62 files, -9461 lines of other agents' changes. I noticed it
from `git diff --stat` before the queued publish got the lock and killed it. Squash with
`git reset --soft $(git merge-base HEAD origin/main)` (or rebase -i's equivalent) instead, and always look at
`git diff --stat HEAD~1` before publishing; publish.sh could refuse a commit whose diff touches other
implementations' `impl/<lang>/` directories.
