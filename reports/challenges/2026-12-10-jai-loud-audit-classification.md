# "Medium-likelihood" fail-loudly sites were mostly unreachable; a keyword-based inventory overstates the work

- **Date / implementation / unit:** 2026-12-10 / jai / fail-loudly audit round 2 (28 c-M sites + test-suite flag sets)
- **What happened:** of the 28 c-M sites, 17 turned out to be unreachable once the LLVM caller was read (e.g. "debug
  records at the end of a block" where the instruction can never be a terminator, SplitEdge variants whose callers
  always split preheader -> header, a `#dbg_assign` case where LLVM itself crashes). The inventory's classification
  came from message keywords plus an override table (`'debug record' -> c-M`), so every message mentioning debug
  records was "medium" regardless of reachability. Only 7 needed a port, and each had an LLVM-reachable trigger that
  took minutes to write. Of the new flag sets, `-fprofile-generate` could not be tested at all: the pipeline clang
  prints with `-mllvm -print-pipeline-passes` omits the PGO options it passes to the PassBuilder, and LLVM's own opt
  segfaults on it. Also: `tmux has-session -t NAME` matches by prefix, so a "wait until session X ends" loop that
  runs inside a session named X2 waits forever (cost ~10 minutes of sweep time).
- **Time or effort lost:** about an hour reading callers to prove unreachability; ~10 minutes on the tmux wait.
- **What would have helped:** the first audit recording *why* a site is reachable (a caller chain) rather than a
  keyword class; unreachable branches written as `internal:` asserts from the start.
- **What you did instead:** turned the unreachable sites into `internal:` asserts with the reason in the message, and
  documented the per-site reasoning in impl/jai/NOTES.md "The 28 c-M sites, second round". Use `-t =NAME` for exact
  tmux matches.
