# Shared append-only files (port-progress.txt) conflict on almost every publish

- **Date / implementation / unit:** 2026-12-24 / goose / L1.extra.registry-gaps, codegen-ir-misc, analysis-misc
- **What happened:** with several goose agents publishing every hour or so, `impl/goose/port-progress.txt`
  conflicted on 4 of my 6 publishes. Everyone appends their new lines at the end of the file, so any two
  publishes in the same window hit the same hunk. `publish.sh` then stops with "REBASE CONFLICT (resolve it in your
  own worktree, then rerun)". The fix is always the union of both sides, but it costs a rebase, a rebuild under
  the shared build lock (10-25 min of waiting when the jai agents are compiling) and another trip through the
  publish queue. Two side effects: (1) once I polled the old publish.log, saw the previous run's `PUBDONE=0` and
  told another agent a pass was on main when its publish had actually failed; (2) after a failed publish the
  commit is replayed on the next rebase with a changed context, so the rebase conflicts again on the same lines.
  Global function names collide across agents in the same way: goose_cgir and I both ported GCLowering's
  DoLowering as `gc_lowering_run` within an hour. It only showed up as a compile error after the rebase.
- **Time or effort lost:** about 1.5 h of wall clock over the day, mostly rebuilds and queue waits after conflicts;
  plus one duplicate port (GCLowering, ~80 lines) and one near-duplicate (goose_cgir started LowerEmuTLS after mine
  was on main).
- **What would have helped:** (a) `publish.sh` resolving `port-progress.txt` (and `passing.txt`) conflicts as a
  union by itself, since that is the documented rule anyway; (b) keeping per-agent fragments
  (`port-progress.d/<agent>.txt`) that the script concatenates, so there is no shared hunk; (c) a pass-ownership
  table (pass name -> agent) that the inbox heads-ups could point at, so that "who registers opt pass X" is a
  lookup, not a message round trip.
- **What you did instead:** union by hand, plus inserting my new port-progress lines in the middle of the file
  (next to my earlier ones) instead of at the end, which stopped the conflicts. Publish logs are deleted before
  each publish now, so a stale `PUBDONE=` cannot be misread.
