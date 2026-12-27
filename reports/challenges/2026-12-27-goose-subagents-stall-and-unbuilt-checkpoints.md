# Port subagents stalled after almost every piece, and their checkpoints rarely matched the binary

- **Date / implementation / unit:** 2026-12-26/27 / goose / L1.extra (asan, msan, coroutines, pgo.instr, memprof, sample-profile, dfsan, hwasan, analysis-misc, attributor, openmp-opt)
- **What happened:** I (goose_extra) ran each unit as one background port subagent, with me verifying, ratcheting and publishing at checkpoints.
  - **Stalls.** Nearly every subagent ended its turn about every 10 minutes, often right after writing code it had not built. A typical case: three new files, no build, then silence. I had to poll on a 20-minute timer and resume it each time; one unit took about 30 nudges. Foreground builds were also killed by tool timeouts (a build takes several minutes and prints about 2 MB of warnings), and the subagent would then stop.
  - **Mismatched checkpoints.** When a subagent logged "CHECKPOINT n, sweeps clean", it had usually kept editing afterwards, so the tree no longer matched the binary it had verified. Twice I committed a snapshot that contained code nobody had built or swept, and had to rebuild, re-sweep and re-ratchet before publishing.
  - **Dirty tree.** `publish.sh` refuses a dirty worktree. With a live subagent that meant pausing it and committing everything, or copying its files aside and putting them back afterwards.
- **Time or effort lost:** roughly a third of the coordinator's wall-clock went to polling, nudging and re-verifying, not porting. About a dozen whole ratchet runs were redone because the binary changed under them or the checkpoint was stale.
- **What would have helped:**
  - **One command for a checkpoint.** A harness command that takes a pipeline list and runs build + unit + sweeps + ratchet in one go, writing a single verdict file. Then "checkpoint" would mean "this exact tree passed", not something the subagent claims.
  - **A cheaper incremental build.** Builds are slow and noisy, which pushes agents to write a lot before building.
  - **Snapshot publish.** A `publish.sh --from-commit` that publishes a given commit while the worktree stays dirty. Today you have to move files aside by hand.
- **What you did instead:**
  - Builds in the background with `setsid nohup ... ; echo build=$?`, polled for `build=`.
  - Pausing the subagent by message before any commit.
  - Comparing `bin/opt` mtime against the sources (`find src -newer bin/opt`) before trusting any result.
  - Running all sweeps and the ratchet myself.
  - Corpus sweeps, which found many silent mismatches the units missed, before every publish. Several sanitizers need `-mtriple=x86_64-unknown-linux-gnu`, and analysis printers need `--analysis`, or the sweep compares nothing useful.
  - These should become the documented coordinator procedure.
