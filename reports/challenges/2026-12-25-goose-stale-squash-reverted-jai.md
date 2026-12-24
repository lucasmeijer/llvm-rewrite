# A goose squash commit on a stale base reverted another agent's landed jai work

- **Date / implementation / unit:** 2026-12-25 / goose / L1.vectorize.slp
- **What happened:** commit b3aa4e71 (goose SLP work) also carried an older impl/jai tree and a deleted challenge report.
  It reverted 4.7k lines of jai_codegen's landed L5 work. publish.sh pushed it because the goose ratchet passed, and
  nothing checks whether a commit touches files outside its lane. The likely cause: squashing WIP commits with a
  `git reset --soft` onto an origin/main ref that was newer than the WIP base, so the soft reset staged the reverse of
  everything that had landed in between.
- **Time or effort lost:** jai_codegen had to find the cause and republish a restore. I only learned about it from the
  inbox hours later.
- **What would have helped:** publish.sh could refuse (or warn loudly) when a commit with an `<impl>:` prefix deletes or
  rewrites files under another `impl/<lang>/`, or under `reports/`. One `git show --stat` check would do.
- **What you did instead:** I now check `git show --stat HEAD` for paths outside impl/goose before every publish, and I
  squash with `git reset --soft $(git merge-base HEAD origin/main)`.
