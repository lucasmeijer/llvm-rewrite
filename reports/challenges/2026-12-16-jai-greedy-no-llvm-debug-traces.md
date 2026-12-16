# Porting RAGreedy without LLVM's -debug-only=regalloc traces, and six agents sharing helper names

- **Date / implementation / unit:** 2026-12-16 / jai / L5.regalloc (greedy half)
- **What happened:** The greedy allocator, SplitKit, InlineSpiller and the rewriter were ported and checked by
  diffing `llc -stop-after=virtregrewriter` against our passes run on LLVM's own `-stop-after=machine-scheduler`
  MIR (the `-jai-ra-mir` driver). That got 171/204 parseable files identical. The remaining differences are
  register choices or split decisions between near-equal candidates; explaining them needs LLVM's
  `-debug-only=regalloc` output (selectOrSplit trace, eviction costs, region split costs), but the LLVM in
  /opt/llvm-23.1.5 is a release build without assertions, so those flags don't exist. I reasoned through several
  cases by hand from the C++ and could not find the divergence.
  Second: six agents ported mutually dependent pieces at once (LiveIntervals / greedy / MI queries / machine loops /
  fold tables). Jai procedure names are global, so every rebase produced "matches 2 possible overloads" errors for
  helpers two agents wrote independently (mi_all_defs_are_dead, mbb_is_return_block, mri_clone_virtual_register,
  mi_modifies_register, mri_is_constant_phys_reg, X86_ADDR_NUM_OPERANDS, ...), and temporary local copies of another
  agent's not-yet-published file had to be deleted by whoever landed second.
- **Time or effort lost:** ~1 hour on unexplained residual diffs; ~1 hour on rebases/duplicate-name fixes and on
  the publish queue (one publish waited ~2 hours and then failed its rebase because main had moved).
- **What would have helped:** an assertions-enabled `llc` (even only `llc`) next to the release toolchain, for
  `-debug-only=...` traces when porting heuristic passes; a convention for shared helper files (one owner per
  `mi_*`/`tii_*` helper file, others only add to it) agreed before parallel L5 work starts; and a publish queue that
  rebases right before the check instead of failing on conflicts after waiting.
- **What you did instead:** squashed my work into one commit to make rebases cheap, named temporary copies
  `ra_greedy_tmp_*.jai` and told the owners to delete them when landing; left the unexplained diffs documented in
  NOTES.md (they are behaviour-neutral: every ::run passes).
