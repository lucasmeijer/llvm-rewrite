# publish.sh retries for an hour while origin/main moves; sweeps of file-writing tests litter the worktree

- **Date / implementation / unit:** 2026-12-03 / jai / L1.extra.instrumentation.coverage, L1.extra.memprof (resume of /root/jai_instr_rest)
- **What happened:**
  1. `scripts/publish.sh --impl jai --also goose` runs the full jai check (23k checks) and the goose ratchet on the
     rebased tree, then pushes only if origin/main has not moved. With several jai agents pushing every 10-20
     minutes, the second publish of this task kept hitting "origin/main moved during the check; retrying": each
     attempt costs ~15-20 minutes of machine time, and the default 6 tries can run out without ever landing.
  2. A plain `harness/run sweep --passes instrumentor --with-test-flags` (no `--files`) runs the Instrumentor test
     configurations that write files (`-instrumentor-write-config-file=lit-tmp.json`, runtime stubs, numbered
     configs `.0` .. `.3`) in the repository root: the worktree got untracked `default_rt.c`, `lit-tmp.json`, `.0`..`.3`
     that a careless `git add -A` would have committed. docs/testing.md says so in one sentence ("a plain sweep runs
     in the repository and leaves such files there"), easy to miss.
  3. The resumed WIP snapshot was a single "saved by /root" commit mixing harness, tests and impl changes; splitting
     it into reviewable commits by area needed manual surgery of NOTES.md / port-progress.txt hunks.
- **Time or effort lost:** ~1 h of waiting on publish retries (worked on other things meanwhile); a few minutes
  cleaning the worktree.
- **What would have helped:** publish.sh could rebase and re-run only the checks whose inputs changed (or accept a
  moved origin/main when the incoming commits touch only another impl's files / passing.txt); sweeps could always
  run tool invocations whose flags name output files in a scratch cwd (as `--files` does), or refuse without it.
- **What you did instead:** kept working in the worktree while publish.sh ran in its own; deleted the stray files
  by hand; committed with explicit paths.
