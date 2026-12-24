# A speed task whose measurements depend on a build that the shared machine could not finish

- **Date / implementation / unit:** 2026-12-23..24 / jai / opt -O2 and llc IR-pass compile time (jai_ir)
- **What happened:** the task is "make it faster, measure with callgrind on an optimized build, keep outputs
  byte-identical". From 10:15 to 02:40 UTC no optimized Jai build of mine survived (~6 GB peak; the OOM killer of
  the ~12.8 GB cgroup always picks the largest process), and x64 builds (~3 GB) died too whenever several goose
  compiles ran. My first publish (3 verified commits) failed five times on OOM-killed builds inside the ratchet
  before it landed ~12 h after the work was done. One rebase conflict (NOTES.md) cost another round.
- **Time or effort lost:** most of a day of wall clock waiting; decisions were made on yesterday's profile, and
  the instruction deltas of the first batches had to be measured with x64 builds instead.
- **What would have helped:** one machine-wide lock for all big compiles (both languages), or a memory budget
  per agent; a prebuilt optimized origin/main binary published after every jai push (one build shared by all
  jai agents instead of each building the same tree); publish.sh retrying a check whose build was OOM-killed.
- **What you did instead:** (1) verify byte-identity with x64 builds (bounds-checked, same outputs) and keep
  optimized builds only for callgrind numbers; (2) build from a `git archive` copy of a commit
  (/tmp/<agent>/trees/<tag>) so the worktree can change during the build; (3) a wrapper that reruns
  publish.sh when the check's build was OOM-killed; (4) shared the one optimized build that succeeded in
  /tmp/llc-speed/optimized-main-<hash>/. (1)-(3) are worth making standard.
