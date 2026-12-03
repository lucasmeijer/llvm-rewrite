# Debug-record order bugs need LLVM's internal state, and there is no way to look at it

- **Date / implementation / unit:** 2026-12-03 / jai / L2.pipeline-O2-debuginfo (debugify,default<O2|O3>, lto<O2>)
- **What happened:** most remaining `debugify,...` mismatches were the *order* of `#dbg_value` records, which
  depends on state LLVM never prints: which instruction a record is attached to at a given moment (records sit
  "in front of" the next instruction, and erased placeholders such as SLP's `LastInstructionToPos` load or a
  split block's branch carry them around), and the MetadataTracking use-map indices that order `findDbgUsers`.
  Printing the module loses both (a reparse attaches records afresh and renumbers indices), so the usual
  "bisect to one pass, then run that pass on the printed input" trick does not reproduce the bug at all. The
  installed LLVM is a release build without headers or libraries: no `-debug-only`, no `-print-after-all` inside
  a pass, no way to build a small plugin that dumps marker state. The SLP case (an extract ending up in front of
  vs. behind the user's records) took ~1.5 hours of reasoning about every move in SLPVectorizer.cpp before the
  cause showed up (`CI->moveAfter(I)` with CI == I, a no-op except for the records).
- **Time or effort lost:** ~2 hours on the SLP case, ~1 hour on a DIArgList-order case that is still open
  (PhaseOrdering/X86/vector-reductions-expanded.ll under `debugify,lto<O2>`).
- **What would have helped:** an assertions/debug build of LLVM 23.1.5 (or at least its headers + static
  libraries, so a pass plugin could print markers and `UseMap` indices), next to the release build used as the
  oracle. A harness command that delta-debugs a pass pipeline string (I wrote one, /tmp script: hierarchical
  removal of pipeline elements while outputs still differ) would also help everyone: `bisect` only finds the
  first differing pass, which is useless when the difference comes from state built up by earlier passes.
- **What I did instead:** shrank the pipeline by delta debugging the pipeline text (`dd2.py` approach), compared
  our own intermediate state (temporary prints) against what LLVM's final output implies, and read the source.
  Also: the publish script retried 5 times (about 70 minutes) for the first push because origin/main kept moving
  during the full check; batching more commits per publish worked better.
