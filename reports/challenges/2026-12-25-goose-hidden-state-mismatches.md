# Mismatches caused by state the IR doesn't show (name counters, element-size caches) are slow to localize

- **Date / implementation / unit:** 2026-12-25 / goose / L1.vectorize.slp, L1.vectorize.loop (found by scripts/fuzz)
- **What happened:** a fuzzer `-O2` mismatch was one name suffix (`%invariant.op105` vs `104`). `-opt-bisect-limit`
  bisection pointed at LICM, which was not the cause. The real cause was SLP: LLVM's `~BoUpSLP` re-inserts
  deleted instructions before erasing them, and that advances the function's unique-name counter. The counter
  isn't printed anywhere, so every intermediate IR was identical. Two things finally worked:
  - replaying `slp-vectorizer,<pass>` on the pre-SLP IR, and appending `instnamer` to make the counter visible;
  - gdb on the assertion build. It has no debug info, so member access in breakpoint conditions silently fails;
    only plain breakpoints on `ValueSymbolTable::makeUniqueName` plus backtraces showed the destructor.

  A second case was an SLP cost decision driven by a cache filled earlier (`InstrElementSize`, set for an operand
  that was never traversed). It needed temporary prints in goose to compare skip conditions.
- **Time or effort lost:** about 1.5 hours for the two cases, mostly on the first: the bisect result was
  misleading, and so were the gdb attempts with field access on a binary without symbols.
- **What would have helped:**
  - An assertions build of opt *with* debug info (`-g`, or at least symbols with types), so gdb conditions on
    LLVM members work.
  - A note in docs/testing.md: a bisect step whose first differing pass is a pure "namer" (LICM's `.reass` /
    `invariant.op`, instnamer) can mean an earlier pass consumed a different number of unique names; replay
    with `,instnamer` appended to find it.
  - `harness/run bisect` accepting files outside the repo (it requires a path under the repo; fuzz cases live
    in /tmp).
- **What you did instead:** for name-counter mismatches, `opt -passes='function(<pass>,instnamer)'` on the IR
  before the suspect pass, then `scripts/fuzz/run.py reduce` (which accepts any directory with
  input.ll / args.txt / expected.ll / status.txt) to get a 40-line reproducer. That worked well and could be
  the documented route.
