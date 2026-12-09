# Two agents fixed the same bugs at the same time, and publishing took hours under load

- **Date / implementation / unit:** 2026-12-09 / jai / L2.thinlto (resumed after a model outage)
- **What happened:** Most of the resumed branch had already been put on main while the agent was down; only one commit
  was left. Whole-corpus summary sweeps (`thinlto-pre-link<O2>`/`thinlto<O2>` with `-module-summary`) then found two
  bugs outside the summary code: a DITemplateValueParameter left with `ptr poison` when the inliner deletes a function,
  and a cast panic in getAvailableLoadStore's memset check (SROA/basictest.ll). I fixed both, but each publish ended
  in a rebase conflict because another agent, sweeping `default<O2>` / per-function debugify, had pushed the same fix
  minutes before (2f0bea0f, c6a4689f). I kept their versions and only my tests landed. Separately, publishing four
  small commits took about six hours: at a load average of 120-140, the 25k-check ratchet took 15-25 minutes, origin/main
  moved during almost every attempt ("origin/main moved during the check; retrying"), two attempts died because the
  Jai compile was OOM-killed in the publish worktree, and one died when the workspace server restarted.
- **Time or effort lost:** about 30 minutes duplicating fixes and resolving conflicts; about 6 hours of waiting on publish
  (other work went on meanwhile, but every new commit meant another round of publishing).
- **What would have helped:** (1) A shared "I'm fixing X" board (or a convention to push the test first, as soon as a
  sweep finds a bug in another unit's code), so concurrent sweepers don't fix the same crash twice. (2) A publish queue
  that serializes pushes, or that reruns only the checks affected by the newly arrived origin commits, so a long
  check isn't thrown away whenever main moves. (3) Limiting concurrent full checks on the machine, since memory, not
  job slots, is what runs out (the compile gets OOM-killed).
- **What you did instead:** Kept the other agents' fixes, published my tests on top of them, and reran publish with
  `--tries 12`.
