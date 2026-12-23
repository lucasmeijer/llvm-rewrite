# One goose build per 30-60 minutes made a port of ~6000 lines a day of waiting

- **Date / implementation / unit:** 2026-12-23 / goose / L2.link, L2.lto, L2.lto-passes, L2.thinlto
- **What happened:** every change to impl/goose needs a full `build.sh` of `opt` (the goose frontend emits one
  ~64 MB C file, then clang). On a quiet machine that is a few minutes; today, with 4-6 goose agents and several
  jai agents building at once, a goose build took 30-45 minutes, and `goose check src/opt.goose` (type errors only)
  5-12 minutes. Twice the goose frontend was OOM-killed mid-build (`build.sh: line 62: ... Killed`), once inside a
  publish, which then reported "check FAILED (regressions?)" although nothing had regressed. After jai_ir's request
  all compiles went through `flock /tmp/jai-build.lock`; from then on a build waited 20-40 minutes for the lock
  before starting. `goose -O0 src/opt.goose -- <args>` (run without building) was no faster (>10 min).
- **Time or effort lost:** roughly half the session was waiting for builds and checks. Several rounds were wasted
  on mistakes a fast compile would have caught in seconds: two goose language rules (§7.8: no growable local in
  scope across a recursive call; no indexing an array across a call that grows it), a botched text splice, a
  `-> bool` function the compiler inferred as never returning. Two publishes were also lost to rebase conflicts
  in `impl/goose/NOTES.md` and `flags.goose`, where several agents append to the same lists.
- **What would have helped:** a way to type-check one changed file (or the files it imports) instead of all of
  `opt`; a build that does not regenerate the whole C program for a one-line change (per-module C output, so the
  existing split-and-cache in build.sh could reuse unchanged parts); a publish failure message that says "build
  killed (OOM?)" instead of "regressions?"; per-agent subsections in NOTES.md (and per-area flag lists) so
  concurrent appends don't conflict.
- **What you did instead:** batched many changes per build, always ran `goose check` before `build.sh` (in one
  detached `check && build` chain under the lock), committed WIP to `wip/goose_link` before every rebase, and
  resolved the NOTES.md / flags.goose conflicts by keeping both sides. The check-then-build chain should be the
  documented way to build goose when the machine is busy.
