# Porting llc's IR passes: no LLVM debug traces, slow shared builds, and a publish that rebases behind your back

- **Date / implementation / unit:** 2026-12-24 / goose / L1.codegen-ir, L1.codegen-ir-debuginfo
- **What happened:**
  - LoopStrengthReduce is ~7000 lines of heuristics whose result (the chosen solution) depends on hundreds of
    intermediate decisions. The release LLVM in /opt rejects `-debug-only=loop-reduce`, so when our solution differed
    there was no way to see LLVM's formulae, costs or narrowing steps. Every mismatch had to be explained by reading
    the source and reasoning backwards from the final IR (e.g. an extra `nsw` on an expanded add turned out to be
    `Immediate::getUnknownSCEV` building a SCEVUnknown of a ConstantInt instead of a SCEVConstant).
  - Isolating one pass with `llc -stop-before=P` + `-start-before=P -stop-after=P` on both sides worked very well and
    found every bug quickly once the pass was ported; that method is the thing to copy.
  - Builds: `goose check` of opt took 3-10 minutes and a full build 20-30 minutes while other agents built; a jai
    agent asked goose agents to serialize compiles behind their lock, which would have meant 20+ minute waits per
    check. A harness `check --unit` run that is building while I keep editing the sources fails with errors from
    half-written code (twice), costing a full rebuild each time.
  - After a publish, my worktree still held the pre-publish commits (publish rebases in its own worktree), so the next
    publish hit a rebase conflict on NOTES.md/port-progress.txt; I had to `git rebase --onto origin/main <last
    published commit>` by hand. Launching publish while a local rebase was stopped on a conflict was only saved by
    publish's "uncommitted changes" check.
- **Time or effort lost:** a few hours of reasoning about LSR differences that a trace would have answered in
  minutes; ~1.5 h of builds that failed or waited on locks; ~20 min on rebase conflicts.
- **What would have helped:** an assertions-enabled LLVM 23.1.5 build (`opt`/`llc` with `-debug-only`) next to the
  release one, even if only for a handful of passes; publish.sh resetting the caller's branch to what it pushed (or
  printing the exact `git rebase --onto` to run); a note in CLAUDE.md that harness checks read the sources while
  building, so you must not edit during a `check`.
- **What you did instead:** added a `-debug-only=loop-reduce` trace to our LSR in LLVM's format (lsr_debug.goose)
  to read our own decisions; serialized my own compiles on a private lock; isolation scripts per pass under /tmp.
