# Publishing small fuzz fixes took hours: the full check races a fast-moving main and gets OOM-killed

- **Date / implementation / unit:** 2026-12-09 / jai / differential fuzzing (scripts/fuzz)
- **What happened:** each fuzz fix is a few lines plus one test, but `scripts/publish.sh` reruns the full ~30 min
  ratchet on a rebased tree. With many agents pushing, origin/main moved during almost every check: one publish
  needed 5 attempts (~2.5 h), another ran out of its 6 tries with a passing.txt rebase conflict in its own
  bookkeeping commit. Two attempts died outright because the machine was overloaded (the Jai compiler and the check
  were OOM-killed, tmux was restarted and took the publish and fuzz sessions with it); the log then only said
  "check FAILED (regressions?)" with no regression listed.
- **Time or effort lost:** ~5 hours of wall clock waiting on publishes; about 1 hour re-running killed jobs and
  checking whether a "FAILED" was real.
- **What would have helped:** publish.sh telling a killed check (signal / OOM) apart from a real regression, and
  re-checking on a moved main only the tests whose files changed (or accepting a check result that is at most N
  commits old when the new commits don't touch impl/<lang>/ or shared files).
- **What you did instead:** batched several fixes per publish, ran `--tries 10`, kept fuzzing at -j 3 between
  publishes, and reran publish after `git pull --rebase` when its own passing.txt commit conflicted.
