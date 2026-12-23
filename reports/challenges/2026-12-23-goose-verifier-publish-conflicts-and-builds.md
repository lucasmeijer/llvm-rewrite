# Publishing a big goose change: five rebase conflicts, OOM-killed builds, overlapping work

- **Date / implementation / unit:** 2026-12-23 / goose / L1.verifier (+ L0.print-*, AutoUpgrade x86)
- **What happened:**
  - The verifier port was ready and checked (0 regressions, ~360 tests newly passing) by 14:00 UTC; it was
    still not on origin/main at 20:00. Each `scripts/publish.sh` waited 1-2 h in the goose queue (5-6 publishes
    ahead), then died on a rebase conflict: twice in `impl/goose/port-progress.txt` (every agent appends its
    line at the end of the file, so any two publishes conflict), once in `opt.goose` (two agents added an
    import on the same line), once in `parser.goose` / `autoupgrade.goose` / `opt.goose` because goose_link had
    meanwhile landed the same things I had (summary-entry skipping, the ObjC module-flag upgrades, a metadata
    redirect in md_merge_uniqued) for its own tests. A conflicting publish only reports at the head of the queue,
    so each one cost a full queue wait.
  - Goose builds took 25-45 min under load (goose's C generation alone 15-30 min, `goose check` > 15 min), and
    four of them were OOM-killed (`oom_kill` 233 in the shared cgroup); jai builds had it worse.
  - Goose's global namespace (two files declaring `CK_NONE` or `vc_kind` collide) and a `pad` parameter
    (keyword) cost one extra build cycle each, found only by the build.
- **Time or effort lost:** ~6 h of wall time between "checked" and "landed"; ~3 h of builds lost to OOM kills
  and stale-binary checks; ~1 h on duplicate work with goose_link.
- **What would have helped:**
  - port-progress.txt sorted by path (or one file per implementation area) so appends don't collide; or
    publish.sh resolving union-conflicts in that file the way the instructions say for passing.txt.
  - publish.sh doing a trial rebase when it enters the queue (fail fast, before the wait).
  - Ownership of "the parser" being explicit when another agent's tests need parser fixes: goose_link and I
    both fixed summary entries and module flags the same day. A line in the inbox ("I'm fixing X in parser.goose")
    before starting would have avoided it; I now do that.
  - A cheap goose front-end check: `goose check` prints the first parse/name errors in seconds, but its full run
    is as slow as a build; a `--parse-only`/`--names-only` mode would catch namespace clashes in a minute.
- **What you did instead:** squashed my 15 WIP commits into one before rebasing (one conflict round instead of
  fifteen), took main's version wherever two ports overlapped, inserted my port-progress lines next to related
  entries instead of at the end, built in a side copy of impl/goose (`/tmp/<agent>/b`) so a check could keep
  using impl/goose/bin, and now run side builds under `flock /tmp/jai-build.lock`.
