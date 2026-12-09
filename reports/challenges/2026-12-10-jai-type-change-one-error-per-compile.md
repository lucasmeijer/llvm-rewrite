# Changing a pervasive type in jai: the compiler reports one error per compile

- **Date / implementation / unit:** 2026-12-10 / jai / design debt (TTI `Cost` -> fixed-point InstructionCost)
- **What happened:** the task was to make jai's cost type match LLVM's fixed-point `InstructionCost` everywhere
  (54 files, ~230 cost-returning procedures, ~570 `cost_add` calls). Turning `Cost` from `s64` into a struct with
  operator overloads makes every int/cost mix a compile error, which is exactly the audit wanted, but the Jai compiler
  stops at the first type error, so ~420 sites meant ~420 compiles.
- **Time or effort lost:** little, because a typecheck-only compile (`jai build.jai - x64 src/opt.jai opt <tmp dir>`)
  takes ~1 s; without that the loop would have taken hours of tool calls.
- **What would have helped:** a note in impl/jai/NOTES.md that the typecheck error appears in ~1 s with a direct
  compiler call (build.sh hashes the whole tree first), and that `#deprecated "tag"` on a procedure makes the compiler
  list *every* call site as a warning in one compile (I used it to find all `Cost / int` divisions at once).
- **What you did instead:** a small script that runs the compile, parses the first `Type wanted: Cost; type given:
  s64` error and wraps the expression in `C(...)` (InstructionCost(CostType), which is what LLVM's implicit
  conversion does at the same place), logging every edit for review; anything else stopped the loop for a manual
  fix against the LLVM source. Worth keeping as the standard way to do a type-driven refactor in jai.
