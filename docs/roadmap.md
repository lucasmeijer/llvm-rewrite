# Roadmap

Units of work, shared by every implementation. A unit is **complete for an implementation** when

```
./harness/run check --impl <lang> --unit <ID>
```

reports `COMPLETE`: every test its `exit` selector matches passes, every `exit-file` exists in `impl/<lang>/`, and the
ratchet holds. `./harness/run status` shows the unit × implementation table.

Format (parsed by `harness/lrh/roadmap.py`; keep it exact):

- A unit is a `###` heading whose first word is its ID (`L<layer>.<name>`), then ` — ` and a title.
- `- deps:` units that should be complete first (advice for whoever picks work, not enforced).
- `- exit:` comma-separated test-ID globs (`<path glob>::<check>`; `*` also matches `/`).
- `- exit-file:` files that must exist in `impl/<lang>/`.

Rules for changing this file:

- Add a unit when you find work that deserves its own exit criterion. Split a unit that turned out too large (and
  write a challenge report saying so). Do not loosen an exit selector to make a unit pass.
- A unit whose selector matches no tests shows `no tests` in `status`. Its first step is writing those tests.
- Imported LLVM tests are per pass directory, so `tests/imported/llvm/Transforms/<Pass>/*::opt` is the natural exit for
  porting `<Pass>`, together with `…/<Pass>/*::roundtrip` for the same files. Pass units depend on `L0.print-clang`
  and round-trip only their own directory's inputs, so pass work doesn't wait for all of `L0.print-imported`.
  Import more directories with `./harness/run import-llvm Transforms/<Pass>`.

## Order of work

The middle end comes first: after the IR core (L0), work goes into the optimization passes one at a time (L1), then
interprocedural optimization and the full `opt -O2` pipeline (L2). Everything there is judged by exact IR against
`opt`, so it needs no backend. Code generation (L3, L4) and backend optimization (L5) come later. Don't start an L3+
unit until the human running the agents says so.

Compile-time performance (`./harness/run perf`, see `docs/testing.md`) is reported, not gated: no unit requires a
speed. Look at it after porting a pass, and write down bad scaling in `NOTES.md`.

## Layer 0: IR core (parse, print, verify)

### L0.design — Write the implementation's data-oriented design doc
- deps: none
- exit-file: DESIGN.md

### L0.print-basic — Parse and print hand-written IR exactly like `opt -S`
- deps: L0.design
- exit: tests/roundtrip/*::roundtrip

### L0.print-clang — Round-trip every clang-generated test file
- deps: L0.print-basic
- exit: tests/e2e/*::roundtrip, tests/function/*::roundtrip

### L0.print-imported — Round-trip the inputs of LLVM's own regression tests
- deps: L0.print-clang
- exit: tests/imported/*::roundtrip

## Layer 1: analyses and scalar/loop/vector passes (exact IR)

One pass (or a small family) per unit, checked with `opt -passes=<pass> -S` on LLVM's own tests for that pass.
Analyses (dominator tree, loop info, alias analysis, ScalarEvolution, MemorySSA, …) are built as passes need them.
The last two units are llc's IR-level passes (everything before instruction selection): IR in, IR out, matched
exactly, so they belong here and not with the backend.

### L1.verifier — The IR Verifier (`verify`, and opt's implicit verification of its input and output) with LLVM's messages
- deps: L0.print-clang
- exit: tests/imported/llvm/Verifier/*::error, tests/imported/llvm/Verifier/*::analysis, tests/imported/llvm/Verifier/*::opt, tests/imported/llvm/Verifier/*::roundtrip

A port of lib/IR/Verifier.cpp including the debug-info checks (a module whose only problems are in its debug info
loses the debug info with `warning: ignoring invalid debug info in <file>`, like UpgradeDebugInfo does), the
intrinsic signature checks, dominance, the convergence-control verifier and the TBAA verifier. Diagnostics go to
stderr byte-identical to LLVM's (`::error`, `docs/testing.md`), which means printing values and metadata with
the verifier's ModuleSlotTracker numbering. A `--passes verify` sweep over the corpus must stay identical.

### L1.harness-analysis — Every hand-written analysis-printer test in `tests/analysis` (the harness support is done)
- deps: L1.analysis.domtree, L1.analysis.loops, L1.analysis.scev, L1.analysis.aa, L1.analysis.memoryssa, L1.analysis.demanded-bits, L1.analysis.lvi, L1.analysis.bfi, L1.analysis.laa, L1.analysis.cost-model
- exit: tests/analysis/*::analysis

Analysis units check an analysis directly through its printer (`::analysis`, see `docs/testing.md`), on hand-written
tests in `tests/analysis/<printer>/` and LLVM's own tests in `tests/imported/llvm/Analysis/<Dir>/`. A pass needs the
analysis's results, not its printer, so pass units don't depend on these; but when a pass diverges, the printer of the
analysis it uses is the quickest way to tell whether the analysis or the pass is wrong. The `::opt` checks in
`tests/imported/llvm/Analysis/` (mostly GVN, DSE and LICM run over interesting alias or MemorySSA cases) belong to no
unit yet.

### L1.analysis.domtree — DominatorTree and PostDominatorTree (`print<domtree>`, `print<postdomtree>`)
- deps: L0.print-clang
- exit: tests/analysis/domtree/*::roundtrip, tests/analysis/domtree/*::analysis, tests/analysis/postdomtree/*::roundtrip, tests/analysis/postdomtree/*::analysis, tests/imported/llvm/Analysis/Dominators/*::roundtrip, tests/imported/llvm/Analysis/Dominators/*::analysis, tests/imported/llvm/Analysis/PostDominators/*::roundtrip, tests/imported/llvm/Analysis/PostDominators/*::analysis

### L1.analysis.loops — LoopInfo, CycleInfo, LoopNest (`print<loops>`, `print<cycles>`, `print<loopnest>`)
- deps: L1.analysis.domtree
- exit: tests/analysis/loops/*::roundtrip, tests/analysis/loops/*::analysis, tests/analysis/cycles/*::roundtrip, tests/analysis/cycles/*::analysis, tests/imported/llvm/Analysis/LoopInfo/*::roundtrip, tests/imported/llvm/Analysis/LoopInfo/*::analysis, tests/imported/llvm/Analysis/CycleInfo/*::roundtrip, tests/imported/llvm/Analysis/CycleInfo/*::analysis, tests/imported/llvm/Analysis/LoopNestAnalysis/*::roundtrip, tests/imported/llvm/Analysis/LoopNestAnalysis/*::analysis

### L1.analysis.scev — ScalarEvolution (`print<scalar-evolution>`)
- deps: L1.analysis.loops
- exit: tests/analysis/scev/*::roundtrip, tests/analysis/scev/*::analysis, tests/imported/llvm/Analysis/ScalarEvolution/*::roundtrip, tests/imported/llvm/Analysis/ScalarEvolution/*::analysis

### L1.analysis.aa — Alias analysis: BasicAA, TBAA, ScopedNoAliasAA, GlobalsModRef (`aa-eval -print-all-alias-modref-info`)
- deps: L1.analysis.domtree
- exit: tests/analysis/aa/*::roundtrip, tests/analysis/aa/*::analysis, tests/imported/llvm/Analysis/BasicAA/*::roundtrip, tests/imported/llvm/Analysis/BasicAA/*::analysis, tests/imported/llvm/Analysis/TypeBasedAliasAnalysis/*::roundtrip, tests/imported/llvm/Analysis/TypeBasedAliasAnalysis/*::analysis, tests/imported/llvm/Analysis/ScopedNoAliasAA/*::roundtrip, tests/imported/llvm/Analysis/ScopedNoAliasAA/*::analysis, tests/imported/llvm/Analysis/GlobalsModRef/*::roundtrip, tests/imported/llvm/Analysis/GlobalsModRef/*::analysis

### L1.analysis.memoryssa — MemorySSA (`print<memoryssa>`, `print<memoryssa-walker>`)
- deps: L1.analysis.aa
- exit: tests/analysis/memoryssa/*::roundtrip, tests/analysis/memoryssa/*::analysis, tests/imported/llvm/Analysis/MemorySSA/*::roundtrip, tests/imported/llvm/Analysis/MemorySSA/*::analysis

### L1.analysis.demanded-bits — DemandedBits (`print<demanded-bits>`, compared unordered)
- deps: L0.print-clang
- exit: tests/analysis/demanded-bits/*::roundtrip, tests/analysis/demanded-bits/*::analysis, tests/imported/llvm/Analysis/DemandedBits/*::roundtrip, tests/imported/llvm/Analysis/DemandedBits/*::analysis

### L1.analysis.lvi — LazyValueInfo (`print<lazy-value-info>` after jump-threading's queries)
- deps: L1.analysis.domtree, L1.jump-threading
- exit: tests/analysis/lvi/*::roundtrip, tests/analysis/lvi/*::analysis, tests/imported/llvm/Analysis/LazyValueAnalysis/*::roundtrip, tests/imported/llvm/Analysis/LazyValueAnalysis/*::analysis

### L1.analysis.bfi — BranchProbabilityInfo and BlockFrequencyInfo (`print<branch-prob>`, `print<block-freq>`)
- deps: L1.analysis.loops
- exit: tests/analysis/branch-prob/*::roundtrip, tests/analysis/branch-prob/*::analysis, tests/analysis/block-freq/*::roundtrip, tests/analysis/block-freq/*::analysis, tests/imported/llvm/Analysis/BranchProbabilityInfo/*::roundtrip, tests/imported/llvm/Analysis/BranchProbabilityInfo/*::analysis, tests/imported/llvm/Analysis/BlockFrequencyInfo/*::roundtrip, tests/imported/llvm/Analysis/BlockFrequencyInfo/*::analysis

### L1.analysis.laa — LoopAccessAnalysis (`print<access-info>`)
- deps: L1.analysis.scev, L1.analysis.aa
- exit: tests/analysis/access-info/*::roundtrip, tests/analysis/access-info/*::analysis, tests/imported/llvm/Analysis/LoopAccessAnalysis/*::roundtrip, tests/imported/llvm/Analysis/LoopAccessAnalysis/*::analysis

### L1.analysis.cost-model — The x86 TargetTransformInfo cost model (`print<cost-model>`)
- deps: L0.print-clang
- exit: tests/analysis/cost-model/*::roundtrip, tests/analysis/cost-model/*::analysis, tests/imported/llvm/Analysis/CostModel/*::roundtrip, tests/imported/llvm/Analysis/CostModel/*::analysis

### L1.analysis.misc — PhiValues, MustExecute, AssumptionCache, ValueTracking, IVUsers, LazyCallGraph, CallGraph printers
- deps: L1.analysis.scev
- exit: tests/imported/llvm/Analysis/PhiValues/*::roundtrip, tests/imported/llvm/Analysis/PhiValues/*::analysis, tests/imported/llvm/Analysis/MustExecute/*::roundtrip, tests/imported/llvm/Analysis/MustExecute/*::analysis, tests/imported/llvm/Analysis/AssumptionCache/*::roundtrip, tests/imported/llvm/Analysis/AssumptionCache/*::analysis, tests/imported/llvm/Analysis/ValueTracking/*::roundtrip, tests/imported/llvm/Analysis/ValueTracking/*::analysis, tests/imported/llvm/Analysis/IVUsers/*::roundtrip, tests/imported/llvm/Analysis/IVUsers/*::analysis, tests/imported/llvm/Analysis/LazyCallGraph/*::roundtrip, tests/imported/llvm/Analysis/LazyCallGraph/*::analysis, tests/imported/llvm/Analysis/CallGraph/*::roundtrip, tests/imported/llvm/Analysis/CallGraph/*::analysis

### L1.instsimplify — InstSimplify
- deps: L0.print-clang
- exit: tests/imported/llvm/Transforms/InstSimplify/*::roundtrip, tests/imported/llvm/Transforms/InstSimplify/*::opt

### L1.dce — DCE, ADCE, BDCE
- deps: L0.print-clang
- exit: tests/imported/llvm/Transforms/DCE/*::roundtrip, tests/imported/llvm/Transforms/ADCE/*::roundtrip, tests/imported/llvm/Transforms/BDCE/*::roundtrip, tests/imported/llvm/Transforms/DCE/*::opt, tests/imported/llvm/Transforms/ADCE/*::opt, tests/imported/llvm/Transforms/BDCE/*::opt

### L1.mem2reg — mem2reg (PromoteMemToReg)
- deps: L0.print-clang
- exit: tests/imported/llvm/Transforms/Mem2Reg/*::roundtrip, tests/imported/llvm/Transforms/Mem2Reg/*::opt

### L1.sroa — SROA
- deps: L1.mem2reg
- exit: tests/imported/llvm/Transforms/SROA/*::roundtrip, tests/imported/llvm/Transforms/SROA/*::opt, tests/pass/sroa/*::roundtrip, tests/pass/sroa/*::opt

### L1.early-cse — EarlyCSE
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/EarlyCSE/*::roundtrip, tests/imported/llvm/Transforms/EarlyCSE/*::opt

### L1.sccp — SCCP and IPSCCP
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/SCCP/*::roundtrip, tests/imported/llvm/Transforms/SCCP/*::opt

### L1.simplifycfg — SimplifyCFG
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/SimplifyCFG/*::roundtrip, tests/imported/llvm/Transforms/SimplifyCFG/*::opt

### L1.instcombine.arith — InstCombine: add, sub, mul, div, rem
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/InstCombine/add*::roundtrip, tests/imported/llvm/Transforms/InstCombine/sub*::roundtrip, tests/imported/llvm/Transforms/InstCombine/mul*::roundtrip, tests/imported/llvm/Transforms/InstCombine/*div*::roundtrip, tests/imported/llvm/Transforms/InstCombine/*rem*::roundtrip, tests/imported/llvm/Transforms/InstCombine/add*::opt, tests/imported/llvm/Transforms/InstCombine/sub*::opt, tests/imported/llvm/Transforms/InstCombine/mul*::opt, tests/imported/llvm/Transforms/InstCombine/*div*::opt, tests/imported/llvm/Transforms/InstCombine/*rem*::opt

### L1.instcombine.bitwise — InstCombine: and, or, xor, shifts
- deps: L1.instcombine.arith
- exit: tests/imported/llvm/Transforms/InstCombine/and*::roundtrip, tests/imported/llvm/Transforms/InstCombine/or*::roundtrip, tests/imported/llvm/Transforms/InstCombine/xor*::roundtrip, tests/imported/llvm/Transforms/InstCombine/sh*::roundtrip, tests/imported/llvm/Transforms/InstCombine/lshr*::roundtrip, tests/imported/llvm/Transforms/InstCombine/ashr*::roundtrip, tests/imported/llvm/Transforms/InstCombine/and*::opt, tests/imported/llvm/Transforms/InstCombine/or*::opt, tests/imported/llvm/Transforms/InstCombine/xor*::opt, tests/imported/llvm/Transforms/InstCombine/sh*::opt, tests/imported/llvm/Transforms/InstCombine/lshr*::opt, tests/imported/llvm/Transforms/InstCombine/ashr*::opt

### L1.instcombine.cmp — InstCombine: icmp, fcmp
- deps: L1.instcombine.arith
- exit: tests/imported/llvm/Transforms/InstCombine/icmp*::roundtrip, tests/imported/llvm/Transforms/InstCombine/fcmp*::roundtrip, tests/imported/llvm/Transforms/InstCombine/icmp*::opt, tests/imported/llvm/Transforms/InstCombine/fcmp*::opt

### L1.instcombine.select — InstCombine: select
- deps: L1.instcombine.cmp
- exit: tests/imported/llvm/Transforms/InstCombine/select*::roundtrip, tests/imported/llvm/Transforms/InstCombine/select*::opt

### L1.instcombine.cast — InstCombine: casts
- deps: L1.instcombine.arith
- exit: tests/imported/llvm/Transforms/InstCombine/cast*::roundtrip, tests/imported/llvm/Transforms/InstCombine/trunc*::roundtrip, tests/imported/llvm/Transforms/InstCombine/sext*::roundtrip, tests/imported/llvm/Transforms/InstCombine/zext*::roundtrip, tests/imported/llvm/Transforms/InstCombine/cast*::opt, tests/imported/llvm/Transforms/InstCombine/trunc*::opt, tests/imported/llvm/Transforms/InstCombine/sext*::opt, tests/imported/llvm/Transforms/InstCombine/zext*::opt

### L1.instcombine.memory — InstCombine: loads, stores, allocas, GEPs, mem intrinsics
- deps: L1.instcombine.arith
- exit: tests/imported/llvm/Transforms/InstCombine/load*::roundtrip, tests/imported/llvm/Transforms/InstCombine/store*::roundtrip, tests/imported/llvm/Transforms/InstCombine/alloca*::roundtrip, tests/imported/llvm/Transforms/InstCombine/gep*::roundtrip, tests/imported/llvm/Transforms/InstCombine/getelementptr*::roundtrip, tests/imported/llvm/Transforms/InstCombine/mem*::roundtrip, tests/imported/llvm/Transforms/InstCombine/load*::opt, tests/imported/llvm/Transforms/InstCombine/store*::opt, tests/imported/llvm/Transforms/InstCombine/alloca*::opt, tests/imported/llvm/Transforms/InstCombine/gep*::opt, tests/imported/llvm/Transforms/InstCombine/getelementptr*::opt, tests/imported/llvm/Transforms/InstCombine/mem*::opt

### L1.instcombine — All of InstCombine
- deps: L1.instcombine.select, L1.instcombine.bitwise, L1.instcombine.cast, L1.instcombine.memory
- exit: tests/imported/llvm/Transforms/InstCombine/*::roundtrip, tests/imported/llvm/Transforms/InstCombine/*::opt

### L1.aggressive-instcombine — AggressiveInstCombine
- deps: L1.instcombine
- exit: tests/imported/llvm/Transforms/AggressiveInstCombine/*::roundtrip, tests/imported/llvm/Transforms/AggressiveInstCombine/*::opt

### L1.reassociate — Reassociate
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/Reassociate/*::roundtrip, tests/imported/llvm/Transforms/Reassociate/*::opt

### L1.cvp — CorrelatedValuePropagation (LazyValueInfo)
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/CorrelatedValuePropagation/*::roundtrip, tests/imported/llvm/Transforms/CorrelatedValuePropagation/*::opt

### L1.jump-threading — JumpThreading
- deps: L1.cvp, L1.simplifycfg
- exit: tests/imported/llvm/Transforms/JumpThreading/*::roundtrip, tests/imported/llvm/Transforms/JumpThreading/*::opt

### L1.constraint-elimination — ConstraintElimination
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/ConstraintElimination/*::roundtrip, tests/imported/llvm/Transforms/ConstraintElimination/*::opt

### L1.gvn — GVN (MemoryDependence, alias analysis)
- deps: L1.early-cse
- exit: tests/imported/llvm/Transforms/GVN/*::roundtrip, tests/imported/llvm/Transforms/GVN/*::opt

### L1.dse — DeadStoreElimination (MemorySSA)
- deps: L1.gvn
- exit: tests/imported/llvm/Transforms/DeadStoreElimination/*::roundtrip, tests/imported/llvm/Transforms/DeadStoreElimination/*::opt

### L1.memcpyopt — MemCpyOpt
- deps: L1.dse
- exit: tests/imported/llvm/Transforms/MemCpyOpt/*::roundtrip, tests/imported/llvm/Transforms/MemCpyOpt/*::opt

### L1.loop-canonical — LoopSimplify, LCSSA, LoopRotate
- deps: L1.simplifycfg
- exit: tests/imported/llvm/Transforms/LoopSimplify/*::roundtrip, tests/imported/llvm/Transforms/LCSSA/*::roundtrip, tests/imported/llvm/Transforms/LoopRotate/*::roundtrip, tests/imported/llvm/Transforms/LoopSimplify/*::opt, tests/imported/llvm/Transforms/LCSSA/*::opt, tests/imported/llvm/Transforms/LoopRotate/*::opt, tests/pass/loop-simplify/*::roundtrip, tests/pass/loop-simplify/*::opt, tests/pass/loop-rotate/*::roundtrip, tests/pass/loop-rotate/*::opt

### L1.licm — LICM
- deps: L1.loop-canonical
- exit: tests/imported/llvm/Transforms/LICM/*::roundtrip, tests/imported/llvm/Transforms/LICM/*::opt

### L1.indvars — IndVarSimplify (ScalarEvolution)
- deps: L1.loop-canonical
- exit: tests/imported/llvm/Transforms/IndVarSimplify/*::roundtrip, tests/imported/llvm/Transforms/IndVarSimplify/*::opt

### L1.loop-misc — LoopDeletion, LoopIdiom, LoopInstSimplify, LoopSimplifyCFG, LoopLoadElim, LoopDistribute
- deps: L1.indvars
- exit: tests/imported/llvm/Transforms/LoopDeletion/*::roundtrip, tests/imported/llvm/Transforms/LoopIdiom/*::roundtrip, tests/imported/llvm/Transforms/LoopInstSimplify/*::roundtrip, tests/imported/llvm/Transforms/LoopSimplifyCFG/*::roundtrip, tests/imported/llvm/Transforms/LoopLoadElim/*::roundtrip, tests/imported/llvm/Transforms/LoopDistribute/*::roundtrip, tests/imported/llvm/Transforms/LoopDeletion/*::opt, tests/imported/llvm/Transforms/LoopIdiom/*::opt, tests/imported/llvm/Transforms/LoopInstSimplify/*::opt, tests/imported/llvm/Transforms/LoopSimplifyCFG/*::opt, tests/imported/llvm/Transforms/LoopLoadElim/*::opt, tests/imported/llvm/Transforms/LoopDistribute/*::opt

### L1.loop-unroll — LoopUnroll
- deps: L1.indvars
- exit: tests/imported/llvm/Transforms/LoopUnroll/*::roundtrip, tests/imported/llvm/Transforms/LoopUnroll/*::opt

### L1.unswitch — SimpleLoopUnswitch
- deps: L1.licm
- exit: tests/imported/llvm/Transforms/SimpleLoopUnswitch/*::roundtrip, tests/imported/llvm/Transforms/SimpleLoopUnswitch/*::opt

### L1.vectorize.vector-combine — VectorCombine (x86 cost model)
- deps: L1.instcombine, L1.analysis.cost-model
- exit: tests/imported/llvm/Transforms/VectorCombine/*::roundtrip, tests/imported/llvm/Transforms/VectorCombine/*::opt

### L1.vectorize.slp — SLPVectorizer (x86 cost model)
- deps: L1.vectorize.vector-combine
- exit: tests/imported/llvm/Transforms/SLPVectorizer/*::roundtrip, tests/imported/llvm/Transforms/SLPVectorizer/*::opt

### L1.vectorize.loop — LoopVectorize (x86 cost model)
- deps: L1.loop-unroll, L1.instcombine, L1.analysis.laa
- exit: tests/imported/llvm/Transforms/LoopVectorize/*::roundtrip, tests/imported/llvm/Transforms/LoopVectorize/*::opt

### L1.vectorize.loop.x86 — LoopVectorize: the X86 cost model tests (VF / interleave-count selection on x86 targets)
- deps: L1.vectorize.loop.interleave, L1.vectorize.loop.tail-folding
- exit: tests/imported/llvm/Transforms/LoopVectorize/X86/*::opt

### L1.vectorize.loop.interleave — LoopVectorize: interleave groups
- deps: L1.analysis.laa
- exit: tests/imported/llvm/Transforms/LoopVectorize/*interleav*::opt

### L1.vectorize.loop.tail-folding — LoopVectorize: tail folding by masking
- deps: L1.analysis.laa
- exit: tests/imported/llvm/Transforms/LoopVectorize/*tail-fold*::opt

### L1.vectorize.loop.epilogue — LoopVectorize: epilogue vectorization
- deps: L1.vectorize.loop.x86
- exit: tests/imported/llvm/Transforms/LoopVectorize/*epilog*::opt

### L1.vectorize.loop.reductions — LoopVectorize: reductions (in-loop, ordered, FindIV / FindLast, AnyOf, min/max)
- deps: L1.analysis.laa
- exit: tests/imported/llvm/Transforms/LoopVectorize/*reduction*::opt

### L1.vectorize.loop.outer — LoopVectorize: outer-loop vectorization (the VPlan-native path)
- deps: L1.analysis.laa
- exit: tests/imported/llvm/Transforms/LoopVectorize/*outer*::opt

### L1.vectorize — LoopVectorize, SLPVectorizer, VectorCombine (x86 cost model)
- deps: L1.vectorize.vector-combine, L1.vectorize.slp, L1.vectorize.loop
- exit: tests/imported/llvm/Transforms/LoopVectorize/*::roundtrip, tests/imported/llvm/Transforms/SLPVectorizer/*::roundtrip, tests/imported/llvm/Transforms/VectorCombine/*::roundtrip, tests/imported/llvm/Transforms/LoopVectorize/*::opt, tests/imported/llvm/Transforms/SLPVectorizer/*::opt, tests/imported/llvm/Transforms/VectorCombine/*::opt

### L1.scalar-misc — The remaining small scalar passes in the O2 pipeline
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/TailCallElim/*::roundtrip, tests/imported/llvm/Transforms/Float2Int/*::roundtrip, tests/imported/llvm/Transforms/DivRemPairs/*::roundtrip, tests/imported/llvm/Transforms/SpeculativeExecution/*::roundtrip, tests/imported/llvm/Transforms/MergedLoadStoreMotion/*::roundtrip, tests/imported/llvm/Transforms/Sink/*::roundtrip, tests/imported/llvm/Transforms/LowerExpectIntrinsic/*::roundtrip, tests/imported/llvm/Transforms/LowerConstantIntrinsics/*::roundtrip, tests/imported/llvm/Transforms/InferAlignment/*::roundtrip, tests/imported/llvm/Transforms/CallSiteSplitting/*::roundtrip, tests/imported/llvm/Transforms/TailCallElim/*::opt, tests/imported/llvm/Transforms/Float2Int/*::opt, tests/imported/llvm/Transforms/DivRemPairs/*::opt, tests/imported/llvm/Transforms/SpeculativeExecution/*::opt, tests/imported/llvm/Transforms/MergedLoadStoreMotion/*::opt, tests/imported/llvm/Transforms/Sink/*::opt, tests/imported/llvm/Transforms/LowerExpectIntrinsic/*::opt, tests/imported/llvm/Transforms/LowerConstantIntrinsics/*::opt, tests/imported/llvm/Transforms/InferAlignment/*::opt, tests/imported/llvm/Transforms/CallSiteSplitting/*::opt, tests/pass/infer-alignment/*::roundtrip, tests/pass/infer-alignment/*::opt

### L1.o2-gaps — MergeICmps, DFAJumpThreading, LoopInterchange with DependenceAnalysis and Delinearization (the last default<O2> passes outside codegen)
- deps: L1.scalar-misc
- exit: tests/imported/llvm/Transforms/MergeICmps/*::roundtrip, tests/imported/llvm/Transforms/DFAJumpThreading/*::roundtrip, tests/imported/llvm/Transforms/LoopInterchange/*::roundtrip, tests/imported/llvm/Transforms/MergeICmps/*::opt, tests/imported/llvm/Transforms/DFAJumpThreading/*::opt, tests/imported/llvm/Transforms/LoopInterchange/*::opt, tests/imported/llvm/Analysis/DependenceAnalysis/*::roundtrip, tests/imported/llvm/Analysis/DependenceAnalysis/*::analysis, tests/imported/llvm/Analysis/Delinearization/*::roundtrip, tests/imported/llvm/Analysis/Delinearization/*::analysis

### L1.codegen-ir — llc -O2's IR passes (CodeGenPrepare, LSR, ExpandMemCmp, …) match exactly
- deps: L1.instcombine, L1.indvars
- exit: tests/imported/llvm/Transforms/CodeGenPrepare/*::roundtrip, tests/pass/codegenprepare/*::roundtrip, tests/pass/codegenprepare/*::opt, tests/pass/atomic-expand/*::roundtrip, tests/pass/atomic-expand/*::opt, tests/imported/llvm/Transforms/LoopStrengthReduce/*::roundtrip, tests/imported/llvm/Transforms/ExpandMemCmp/*::roundtrip, tests/imported/llvm/Transforms/AtomicExpand/*::roundtrip, tests/imported/llvm/Transforms/PreISelIntrinsicLowering/*::roundtrip, tests/imported/llvm/Transforms/PartiallyInlineLibCalls/*::roundtrip, tests/imported/llvm/Transforms/CodeGenPrepare/*::opt, tests/imported/llvm/Transforms/LoopStrengthReduce/*::opt, tests/imported/llvm/Transforms/ExpandMemCmp/*::opt, tests/imported/llvm/Transforms/AtomicExpand/*::opt, tests/imported/llvm/Transforms/PreISelIntrinsicLowering/*::opt, tests/imported/llvm/Transforms/PartiallyInlineLibCalls/*::opt, tests/e2e/O2/*::isel-ir, tests/function/O2/*::isel-ir, tests/e2e/pipeline/*::isel-ir, tests/function/pipeline/*::isel-ir, tests/pass/loop-reduce/*::roundtrip, tests/pass/loop-reduce/*::opt

### L1.isel-ir-O0 — llc -O0's IR-level passes (before instruction selection) match exactly
- deps: L0.print-clang
- exit: tests/e2e/O0/*::isel-ir, tests/function/O0/*::isel-ir

### L1.codegen-ir-debuginfo — llc's IR passes on `-g` IR (LSR's debug-value salvage, CodeGenPrepare's record moves)
- deps: L1.codegen-ir, L1.isel-ir-O0
- exit: tests/e2e/O0-g/*::isel-ir, tests/function/O0-g/*::isel-ir, tests/e2e/pipeline-g/*::isel-ir, tests/function/pipeline-g/*::isel-ir

## Layer 1b: passes outside the default pipelines (exact IR)

The goal is every LLVM middle-end pass, not only those `default<O2>` and `llc -O2` run. These units cover the rest:
instrumentation (sanitizers, coverage, PGO and sample profiles), alternative or experimental optimizations (NewGVN,
GVNHoist/GVNSink, LoopFusion, IRCE, the Attributor, …), language-runtime support (coroutines, ObjC ARC, GC
statepoints, CFI), passes other targets' codegen pipelines use (StructurizeCFG, LoadStoreVectorizer, …) and utility
passes. Each is checked exactly like an L1 pass, with `opt -passes=<pass> -S` on LLVM's own tests (the x86-64 and
target-independent ones; `SKIPPED.md` in each directory lists what was left out and why). None of them blocks
L2.pipeline-O2; pick them up after the L1 unit they depend on. Tests that read a profile or summary file reference a
copy under the test directory's `Inputs/` by a path relative to the repository (the tools' working directory).

### L1.extra.attributor — Attributor (the fixpoint IPO attribute deducer, not in default<O2>)
- deps: L2.function-attrs, L2.ipo-args
- exit: tests/imported/llvm/Transforms/Attributor/*::roundtrip, tests/imported/llvm/Transforms/Attributor/*::opt, tests/imported/llvm/Transforms/Attributor/*::analysis

### L1.extra.coroutines — Coroutine lowering: coro-early, coro-split, coro-elide, coro-cleanup, coro-annotation-elide
- deps: L1.sroa, L1.simplifycfg, L2.inline
- exit: tests/imported/llvm/Transforms/Coroutines/*::roundtrip, tests/imported/llvm/Transforms/Coroutines/*::opt, tests/pass/coro-early/*::roundtrip, tests/pass/coro-early/*::opt

### L1.extra.newgvn — NewGVN (MemorySSA-based global value numbering)
- deps: L1.analysis.memoryssa, L1.instsimplify
- exit: tests/imported/llvm/Transforms/NewGVN/*::roundtrip, tests/imported/llvm/Transforms/NewGVN/*::opt

### L1.extra.gvn-hoist-sink — GVNHoist and GVNSink
- deps: L1.analysis.memoryssa, L1.gvn
- exit: tests/imported/llvm/Transforms/GVNHoist/*::roundtrip, tests/imported/llvm/Transforms/GVNHoist/*::opt, tests/imported/llvm/Transforms/GVNSink/*::roundtrip, tests/imported/llvm/Transforms/GVNSink/*::opt, tests/imported/llvm/Transforms/GVNSink/*::analysis

### L1.extra.sanitizers.msan — MemorySanitizer instrumentation (x86-64 parts)
- deps: L1.instsimplify
- exit: tests/imported/llvm/Instrumentation/MemorySanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/MemorySanitizer/*::opt

### L1.extra.sanitizers.asan — AddressSanitizer instrumentation (x86-64 parts)
- deps: L1.instsimplify
- exit: tests/imported/llvm/Instrumentation/AddressSanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/AddressSanitizer/*::opt

### L1.extra.sanitizers.dfsan — DataFlowSanitizer instrumentation
- deps: L1.instsimplify
- exit: tests/imported/llvm/Instrumentation/DataFlowSanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/DataFlowSanitizer/*::opt

### L1.extra.sanitizers.tsan-misc — ThreadSanitizer, TypeSanitizer, NumericalStabilitySanitizer, RealtimeSanitizer
- deps: L1.instsimplify
- exit: tests/imported/llvm/Instrumentation/ThreadSanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/ThreadSanitizer/*::opt, tests/imported/llvm/Instrumentation/TypeSanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/TypeSanitizer/*::opt, tests/imported/llvm/Instrumentation/NumericalStabilitySanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/NumericalStabilitySanitizer/*::opt, tests/imported/llvm/Instrumentation/RealtimeSanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/RealtimeSanitizer/*::opt, tests/pass/rtsan/*::opt

### L1.extra.sanitizers.hwasan — HWAddressSanitizer instrumentation (x86-64 parts: aliasing mode, no tagged pointers in hardware)
- deps: L1.extra.sanitizers.asan
- exit: tests/imported/llvm/Instrumentation/HWAddressSanitizer/*::roundtrip, tests/imported/llvm/Instrumentation/HWAddressSanitizer/*::opt

### L1.extra.instrumentation.coverage — SanitizerCoverage, SanitizerBinaryMetadata, GCOVProfiling, JustMyCode, Instrumentor
- deps: L1.instsimplify
- exit: tests/imported/llvm/Instrumentation/SanitizerCoverage/*::roundtrip, tests/imported/llvm/Instrumentation/SanitizerCoverage/*::opt, tests/imported/llvm/Instrumentation/SanitizerBinaryMetadata/*::roundtrip, tests/imported/llvm/Instrumentation/SanitizerBinaryMetadata/*::opt, tests/imported/llvm/Transforms/GCOVProfiling/*::roundtrip, tests/imported/llvm/Transforms/GCOVProfiling/*::opt, tests/pass/insert-gcov-profiling/*::roundtrip, tests/pass/insert-gcov-profiling/*::opt, tests/pass/insert-gcov-profiling/*::error, tests/imported/llvm/Instrumentation/JustMyCode/*::roundtrip, tests/imported/llvm/Instrumentation/JustMyCode/*::opt, tests/imported/llvm/Instrumentation/Instrumentor/*::roundtrip, tests/imported/llvm/Instrumentation/Instrumentor/*::opt

### L1.extra.hardening — Run-time checks and hardening: BoundsChecking, AllocToken, LowerAllowCheck, KCFI, SafeStack, StackProtector
- deps: L1.instsimplify, L1.analysis.scev
- exit: tests/imported/llvm/Instrumentation/BoundsChecking/*::roundtrip, tests/imported/llvm/Instrumentation/BoundsChecking/*::opt, tests/imported/llvm/Instrumentation/AllocToken/*::roundtrip, tests/imported/llvm/Instrumentation/AllocToken/*::opt, tests/imported/llvm/Transforms/LowerAllowCheck/*::roundtrip, tests/imported/llvm/Transforms/LowerAllowCheck/*::opt, tests/imported/llvm/Transforms/KCFI/*::roundtrip, tests/imported/llvm/Transforms/KCFI/*::opt, tests/imported/llvm/Transforms/SafeStack/*::roundtrip, tests/imported/llvm/Transforms/SafeStack/*::opt, tests/imported/llvm/Transforms/StackProtector/*::roundtrip, tests/imported/llvm/Transforms/StackProtector/*::opt, tests/pass/stack-protector/*::roundtrip, tests/pass/stack-protector/*::opt

### L1.extra.pgo.instr — IR PGO: pgo-instr-gen / pgo-instr-use, indirect-call promotion, memop optimization (PGOProfile)
- deps: L1.analysis.bfi, L2.inline
- exit: tests/imported/llvm/Transforms/PGOProfile/*::roundtrip, tests/imported/llvm/Transforms/PGOProfile/*::opt

### L1.extra.pgo.instrprof — InstrProfiling lowering (instrprof), PGOForceFunctionAttrs
- deps: L1.extra.pgo.instr
- exit: tests/imported/llvm/Instrumentation/InstrProfiling/*::roundtrip, tests/imported/llvm/Instrumentation/InstrProfiling/*::opt, tests/imported/llvm/Instrumentation/PGOForceFunctionAttrs/*::roundtrip, tests/imported/llvm/Instrumentation/PGOForceFunctionAttrs/*::opt

### L1.extra.memprof — Heap profiling instrumentation (memprof) and MemProfContextDisambiguation
- deps: L2.inline
- exit: tests/imported/llvm/Instrumentation/HeapProfiler/*::roundtrip, tests/imported/llvm/Instrumentation/HeapProfiler/*::opt, tests/imported/llvm/Transforms/MemProfContextDisambiguation/*::roundtrip, tests/imported/llvm/Transforms/MemProfContextDisambiguation/*::opt, tests/pass/memprof-context-disambiguation/*::roundtrip, tests/pass/memprof-context-disambiguation/*::opt

### L1.extra.sample-profile — SampleProfile loader (profiles copied to `Inputs/`), AddDiscriminators
- deps: L1.analysis.bfi, L2.inline
- exit: tests/imported/llvm/Transforms/SampleProfile/*::roundtrip, tests/imported/llvm/Transforms/SampleProfile/*::opt, tests/imported/llvm/Transforms/SampleProfile/*::analysis, tests/imported/llvm/Transforms/AddDiscriminators/*::roundtrip, tests/imported/llvm/Transforms/AddDiscriminators/*::opt

### L1.extra.lowertypetests — Control-flow integrity: LowerTypeTests, CrossDSOCFI, SimplifyTypeTests, GlobalSplit
- deps: L2.globals
- exit: tests/imported/llvm/Transforms/LowerTypeTests/*::roundtrip, tests/imported/llvm/Transforms/LowerTypeTests/*::opt, tests/imported/llvm/Transforms/CrossDSOCFI/*::roundtrip, tests/imported/llvm/Transforms/CrossDSOCFI/*::opt, tests/imported/llvm/Transforms/SimplifyTypeTests/*::roundtrip, tests/imported/llvm/Transforms/SimplifyTypeTests/*::opt, tests/imported/llvm/Transforms/GlobalSplit/*::roundtrip, tests/imported/llvm/Transforms/GlobalSplit/*::opt

### L1.extra.wholeprogramdevirt — WholeProgramDevirt (summaries copied to `Inputs/`)
- deps: L1.extra.lowertypetests
- exit: tests/imported/llvm/Transforms/WholeProgramDevirt/*::roundtrip, tests/imported/llvm/Transforms/WholeProgramDevirt/*::opt

### L1.extra.ir-outliner — IROutliner and the IRSimilarityIdentifier analysis
- deps: L1.simplifycfg
- exit: tests/imported/llvm/Transforms/IROutliner/*::roundtrip, tests/imported/llvm/Transforms/IROutliner/*::opt, tests/imported/llvm/Analysis/IRSimilarityIdentifier/*::roundtrip, tests/imported/llvm/Analysis/IRSimilarityIdentifier/*::analysis

### L1.extra.code-extraction — CodeExtractor, HotColdSplitting, PartialInlining
- deps: L1.analysis.bfi, L1.simplifycfg
- exit: tests/imported/llvm/Transforms/CodeExtractor/*::roundtrip, tests/imported/llvm/Transforms/CodeExtractor/*::opt, tests/imported/llvm/Transforms/CodeExtractor/*::analysis, tests/imported/llvm/Transforms/HotColdSplit/*::roundtrip, tests/imported/llvm/Transforms/HotColdSplit/*::opt, tests/imported/llvm/Transforms/PartialInlining/*::roundtrip, tests/imported/llvm/Transforms/PartialInlining/*::opt

### L1.extra.gc-statepoints — RewriteStatepointsForGC and PlaceSafepoints
- deps: L1.analysis.loops, L1.simplifycfg
- exit: tests/imported/llvm/Transforms/RewriteStatepointsForGC/*::roundtrip, tests/imported/llvm/Transforms/RewriteStatepointsForGC/*::opt, tests/imported/llvm/Transforms/PlaceSafepoints/*::roundtrip, tests/imported/llvm/Transforms/PlaceSafepoints/*::opt

### L1.extra.objcarc — ObjCARC optimizations (objc-arc, objc-arc-contract, objc-arc-expand, objc-arc-apelim)
- deps: L1.analysis.aa
- exit: tests/imported/llvm/Transforms/ObjCARC/*::roundtrip, tests/imported/llvm/Transforms/ObjCARC/*::opt, tests/imported/llvm/Transforms/ObjCARC/*::analysis

### L1.extra.lower-matrix — LowerMatrixIntrinsics
- deps: L1.instcombine
- exit: tests/imported/llvm/Transforms/LowerMatrixIntrinsics/*::roundtrip, tests/imported/llvm/Transforms/LowerMatrixIntrinsics/*::opt

### L1.extra.scalarizer — Scalarizer and ScalarizeMaskedMemIntrin
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/Scalarizer/*::roundtrip, tests/imported/llvm/Transforms/Scalarizer/*::opt, tests/imported/llvm/Transforms/ScalarizeMaskedMemIntrin/*::roundtrip, tests/imported/llvm/Transforms/ScalarizeMaskedMemIntrin/*::opt

### L1.extra.irce — InductiveRangeCheckElimination
- deps: L1.indvars, L1.loop-canonical
- exit: tests/imported/llvm/Transforms/IRCE/*::roundtrip, tests/imported/llvm/Transforms/IRCE/*::opt

### L1.extra.guards — Guards and widenable conditions: LoopPredication, GuardWidening, LowerGuardIntrinsic, MakeGuardsExplicit, LowerWidenableCondition
- deps: L1.indvars, L1.loop-canonical
- exit: tests/imported/llvm/Transforms/LoopPredication/*::roundtrip, tests/imported/llvm/Transforms/LoopPredication/*::opt, tests/imported/llvm/Transforms/GuardWidening/*::roundtrip, tests/imported/llvm/Transforms/GuardWidening/*::opt, tests/imported/llvm/Transforms/LowerGuardIntrinsic/*::roundtrip, tests/imported/llvm/Transforms/LowerGuardIntrinsic/*::opt, tests/imported/llvm/Transforms/MakeGuardsExplicit/*::roundtrip, tests/imported/llvm/Transforms/MakeGuardsExplicit/*::opt, tests/imported/llvm/Transforms/LowerWidenableCondition/*::roundtrip, tests/imported/llvm/Transforms/LowerWidenableCondition/*::opt

### L1.extra.loop-fusion-flatten — LoopFusion and LoopFlatten
- deps: L1.indvars, L1.o2-gaps
- exit: tests/imported/llvm/Transforms/LoopFusion/*::roundtrip, tests/imported/llvm/Transforms/LoopFusion/*::opt, tests/imported/llvm/Transforms/LoopFlatten/*::roundtrip, tests/imported/llvm/Transforms/LoopFlatten/*::opt

### L1.extra.loop-misc — LoopUnrollAndJam, LoopVersioning, LoopVersioningLICM, LoopBoundSplit, CanonicalizeFreezeInLoops, HardwareLoops, transform warnings
- deps: L1.loop-unroll, L1.licm, L1.analysis.laa
- exit: tests/imported/llvm/Transforms/LoopUnrollAndJam/*::roundtrip, tests/imported/llvm/Transforms/LoopUnrollAndJam/*::opt, tests/imported/llvm/Transforms/LoopUnrollAndJam/*::analysis, tests/imported/llvm/Transforms/LoopVersioning/*::roundtrip, tests/imported/llvm/Transforms/LoopVersioning/*::opt, tests/imported/llvm/Transforms/LoopVersioningLICM/*::roundtrip, tests/imported/llvm/Transforms/LoopVersioningLICM/*::opt, tests/imported/llvm/Transforms/LoopBoundSplit/*::roundtrip, tests/imported/llvm/Transforms/LoopBoundSplit/*::opt, tests/imported/llvm/Transforms/CanonicalizeFreezeInLoops/*::roundtrip, tests/imported/llvm/Transforms/CanonicalizeFreezeInLoops/*::opt, tests/imported/llvm/Transforms/HardwareLoops/*::roundtrip, tests/imported/llvm/Transforms/HardwareLoops/*::opt, tests/imported/llvm/Transforms/LoopTransformWarning/*::roundtrip, tests/imported/llvm/Transforms/LoopTransformWarning/*::analysis

### L1.extra.strength-reduction — NaryReassociate, StraightLineStrengthReduce, SeparateConstOffsetFromGEP
- deps: L1.reassociate, L1.analysis.scev
- exit: tests/imported/llvm/Transforms/NaryReassociate/*::roundtrip, tests/imported/llvm/Transforms/NaryReassociate/*::opt, tests/imported/llvm/Transforms/StraightLineStrengthReduce/*::roundtrip, tests/imported/llvm/Transforms/StraightLineStrengthReduce/*::opt, tests/imported/llvm/Transforms/SeparateConstOffsetFromGEP/*::roundtrip, tests/imported/llvm/Transforms/SeparateConstOffsetFromGEP/*::opt

### L1.extra.cfg-structurize — StructurizeCFG, FixIrreducible, UnifyLoopExits, LowerSwitch, RegionInfo
- deps: L1.analysis.loops, L1.analysis.domtree
- exit: tests/imported/llvm/Transforms/StructurizeCFG/*::roundtrip, tests/imported/llvm/Transforms/StructurizeCFG/*::opt, tests/imported/llvm/Transforms/FixIrreducible/*::roundtrip, tests/imported/llvm/Transforms/FixIrreducible/*::opt, tests/imported/llvm/Transforms/FixIrreducible/*::analysis, tests/imported/llvm/Transforms/UnifyLoopExits/*::roundtrip, tests/imported/llvm/Transforms/UnifyLoopExits/*::opt, tests/imported/llvm/Transforms/LowerSwitch/*::roundtrip, tests/imported/llvm/Transforms/LowerSwitch/*::opt, tests/imported/llvm/Analysis/RegionInfo/*::roundtrip, tests/imported/llvm/Analysis/RegionInfo/*::analysis

### L1.extra.load-store-vectorizer — LoadStoreVectorizer (x86 parts)
- deps: L1.analysis.aa, L1.analysis.cost-model
- exit: tests/imported/llvm/Transforms/LoadStoreVectorizer/*::roundtrip, tests/imported/llvm/Transforms/LoadStoreVectorizer/*::opt

### L1.extra.sandbox-vectorizer — SandboxVectorizer (x86 parts)
- deps: L1.vectorize.slp
- exit: tests/imported/llvm/Transforms/SandboxVectorizer/*::roundtrip, tests/imported/llvm/Transforms/SandboxVectorizer/*::opt

### L1.extra.openmp-opt — OpenMPOpt (host-side x86-64 parts)
- deps: L2.inline, L1.extra.attributor
- exit: tests/imported/llvm/Transforms/OpenMP/*::roundtrip, tests/imported/llvm/Transforms/OpenMP/*::opt, tests/pass/openmp-opt/*::roundtrip, tests/pass/openmp-opt/*::opt

### L1.extra.assignment-tracking — Debug-info assignment tracking (#dbg_assign, !DIAssignID) through every pass that touches it, declare-to-assign
- deps: L1.sroa, L2.inline
- exit: tests/imported/llvm/DebugInfo/Generic/assignment-tracking/*::roundtrip, tests/imported/llvm/DebugInfo/Generic/assignment-tracking/*::opt

### L1.extra.codegen-ir-misc — Further IR passes llc and targets run: ConstantHoisting, InterleavedAccess, ExpandIRInsts, GlobalMerge, IndirectBrExpand, InferAddressSpaces, LowerInvoke, LowerAtomic
- deps: L1.codegen-ir
- exit: tests/imported/llvm/Transforms/ConstantHoisting/*::roundtrip, tests/imported/llvm/Transforms/ConstantHoisting/*::opt, tests/imported/llvm/Transforms/InterleavedAccess/*::roundtrip, tests/imported/llvm/Transforms/InterleavedAccess/*::opt, tests/imported/llvm/Transforms/ExpandIRInsts/*::roundtrip, tests/imported/llvm/Transforms/ExpandIRInsts/*::opt, tests/imported/llvm/Transforms/GlobalMerge/*::roundtrip, tests/imported/llvm/Transforms/GlobalMerge/*::opt, tests/imported/llvm/Transforms/IndirectBrExpand/*::roundtrip, tests/imported/llvm/Transforms/IndirectBrExpand/*::opt, tests/imported/llvm/Transforms/InferAddressSpaces/*::roundtrip, tests/imported/llvm/Transforms/InferAddressSpaces/*::opt, tests/imported/llvm/Transforms/LowerInvoke/*::roundtrip, tests/imported/llvm/Transforms/LowerInvoke/*::opt, tests/imported/llvm/Transforms/LowerAtomic/*::roundtrip, tests/imported/llvm/Transforms/LowerAtomic/*::opt

### L1.extra.utility — Utility and module passes: StripSymbols, MetaRenamer, InstNamer, Reg2Mem, IRNormalizer, LowerGlobalDestructors, LowerIFunc, AssignGUID, FatLTOCleanup, StripConvergenceIntrinsics, HipStdPar
- deps: L0.print-clang
- exit: tests/imported/llvm/Transforms/StripSymbols/*::roundtrip, tests/imported/llvm/Transforms/StripSymbols/*::opt, tests/imported/llvm/Transforms/MetaRenamer/*::roundtrip, tests/imported/llvm/Transforms/MetaRenamer/*::opt, tests/imported/llvm/Transforms/InstNamer/*::roundtrip, tests/imported/llvm/Transforms/InstNamer/*::opt, tests/imported/llvm/Transforms/Reg2Mem/*::roundtrip, tests/imported/llvm/Transforms/Reg2Mem/*::opt, tests/imported/llvm/Transforms/IRNormalizer/*::roundtrip, tests/imported/llvm/Transforms/IRNormalizer/*::opt, tests/imported/llvm/Transforms/LowerGlobalDestructors/*::roundtrip, tests/imported/llvm/Transforms/LowerGlobalDestructors/*::opt, tests/imported/llvm/Transforms/LowerIFunc/*::roundtrip, tests/imported/llvm/Transforms/LowerIFunc/*::opt, tests/imported/llvm/Transforms/AssignGUID/*::roundtrip, tests/imported/llvm/Transforms/AssignGUID/*::opt, tests/imported/llvm/Transforms/FatLTOCleanup/*::roundtrip, tests/imported/llvm/Transforms/FatLTOCleanup/*::opt, tests/imported/llvm/Transforms/StripConvergenceIntrinsics/*::roundtrip, tests/imported/llvm/Transforms/StripConvergenceIntrinsics/*::opt, tests/imported/llvm/Transforms/HipStdPar/*::roundtrip, tests/imported/llvm/Transforms/HipStdPar/*::opt

### L1.extra.analysis-misc — Analysis printers outside the pipelines: Lint, IR2Vec, StackSafety, AliasSet, CtxProf, FunctionProperties, HashRecognize, ProfileSummary, SCEV division, StructuralHash
- deps: L1.analysis.scev
- exit: tests/imported/llvm/Analysis/Lint/*::roundtrip, tests/imported/llvm/Analysis/Lint/*::opt, tests/imported/llvm/Analysis/Lint/*::analysis, tests/imported/llvm/Analysis/IR2Vec/*::roundtrip, tests/imported/llvm/Analysis/IR2Vec/*::analysis, tests/imported/llvm/Analysis/StackSafetyAnalysis/*::roundtrip, tests/imported/llvm/Analysis/StackSafetyAnalysis/*::analysis, tests/imported/llvm/Analysis/AliasSet/*::roundtrip, tests/imported/llvm/Analysis/AliasSet/*::opt, tests/imported/llvm/Analysis/CtxProfAnalysis/*::roundtrip, tests/imported/llvm/Analysis/CtxProfAnalysis/*::opt, tests/imported/llvm/Analysis/FunctionPropertiesAnalysis/*::roundtrip, tests/imported/llvm/Analysis/FunctionPropertiesAnalysis/*::analysis, tests/imported/llvm/Analysis/HashRecognize/*::roundtrip, tests/imported/llvm/Analysis/HashRecognize/*::analysis, tests/imported/llvm/Analysis/ProfileSummary/*::roundtrip, tests/imported/llvm/Analysis/ProfileSummary/*::analysis, tests/imported/llvm/Analysis/ScalarEvolutionDivision/*::roundtrip, tests/imported/llvm/Analysis/ScalarEvolutionDivision/*::analysis, tests/imported/llvm/Analysis/StructuralHash/*::roundtrip, tests/imported/llvm/Analysis/StructuralHash/*::analysis

### L1.extra.registry-gaps — The rest of PassRegistry.def: IR printers (`print`), pipeline callbacks, no-op and marker analyses, invalidate<all>, print<cfg-sccs>, print<inline-cost>, print<module-debuginfo>, print<uniformity>, FlattenCFG, StripGCRelocates, AssumeBuilder/AssumeSimplify, DwarfEHPrepare, LowerEmuTLS, GCLowering, ShadowStackGCLowering, SjLjEHPrepare, InlineAsmPrepare, CFGuard
- deps: L1.analysis.domtree, L2.inline
- exit: tests/analysis/print-ir/*::roundtrip, tests/analysis/print-ir/*::analysis, tests/analysis/cfg-sccs/*::roundtrip, tests/analysis/cfg-sccs/*::analysis, tests/analysis/inline-cost/*::roundtrip, tests/analysis/inline-cost/*::analysis, tests/analysis/module-debuginfo/*::roundtrip, tests/analysis/module-debuginfo/*::analysis, tests/pass/registry-gaps/*::roundtrip, tests/pass/registry-gaps/*::opt, tests/pass/dwarf-eh-prepare/*::roundtrip, tests/pass/dwarf-eh-prepare/*::opt, tests/pass/lower-emutls/*::roundtrip, tests/pass/lower-emutls/*::opt, tests/pass/gc-lowering/*::roundtrip, tests/pass/gc-lowering/*::opt, tests/pass/shadow-stack-gc-lowering/*::roundtrip, tests/pass/shadow-stack-gc-lowering/*::opt, tests/pass/sjlj-eh-prepare/*::roundtrip, tests/pass/sjlj-eh-prepare/*::opt, tests/pass/inline-asm-prepare/*::roundtrip, tests/pass/inline-asm-prepare/*::opt, tests/pass/cfguard/*::roundtrip, tests/pass/cfguard/*::opt, tests/analysis/uniformity/*::roundtrip, tests/analysis/uniformity/*::analysis, tests/imported/llvm/Transforms/Util/flatten-cfg.ll::opt, tests/imported/llvm/Transforms/Util/strip-gc-relocates.ll::opt, tests/imported/llvm/Transforms/Util/assume-builder.ll::opt, tests/imported/llvm/Transforms/Util/assume-builder-atomics.ll::opt, tests/imported/llvm/Transforms/Util/assume-simplify.ll::opt

## Layer 2: interprocedural and whole-program optimization (exact IR)

### L2.function-attrs — FunctionAttrs, InferFunctionAttrs
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/FunctionAttrs/*::roundtrip, tests/imported/llvm/Transforms/InferFunctionAttrs/*::roundtrip, tests/imported/llvm/Transforms/FunctionAttrs/*::opt, tests/imported/llvm/Transforms/InferFunctionAttrs/*::opt

### L2.inline — The inliner and its cost model
- deps: L2.function-attrs
- exit: tests/imported/llvm/Transforms/Inline/*::roundtrip, tests/imported/llvm/Transforms/Inline/*::opt

### L2.globals — GlobalOpt, GlobalDCE, ConstantMerge, StripDeadPrototypes, EliminateAvailableExternally
- deps: L1.instsimplify
- exit: tests/imported/llvm/Transforms/GlobalOpt/*::roundtrip, tests/imported/llvm/Transforms/GlobalDCE/*::roundtrip, tests/imported/llvm/Transforms/ConstantMerge/*::roundtrip, tests/imported/llvm/Transforms/StripDeadPrototypes/*::roundtrip, tests/imported/llvm/Transforms/EliminateAvailableExternally/*::roundtrip, tests/imported/llvm/Transforms/GlobalOpt/*::opt, tests/imported/llvm/Transforms/GlobalDCE/*::opt, tests/imported/llvm/Transforms/ConstantMerge/*::opt, tests/imported/llvm/Transforms/StripDeadPrototypes/*::opt, tests/imported/llvm/Transforms/EliminateAvailableExternally/*::opt

### L2.ipo-args — ArgumentPromotion, DeadArgElim, Internalize
- deps: L2.function-attrs
- exit: tests/imported/llvm/Transforms/ArgumentPromotion/*::roundtrip, tests/imported/llvm/Transforms/DeadArgElim/*::roundtrip, tests/imported/llvm/Transforms/Internalize/*::roundtrip, tests/imported/llvm/Transforms/ArgumentPromotion/*::opt, tests/imported/llvm/Transforms/DeadArgElim/*::opt, tests/imported/llvm/Transforms/Internalize/*::opt

### L2.phase-ordering — LLVM's whole-pipeline regression tests
- deps: L2.inline, L1.vectorize
- exit: tests/imported/llvm/Transforms/PhaseOrdering/*::roundtrip, tests/imported/llvm/Transforms/PhaseOrdering/*::opt

### L2.pipeline-O2 — `opt -O2` on clang's pre-optimization IR matches exactly
- deps: L2.phase-ordering
- exit: tests/e2e/pipeline/*::opt, tests/function/pipeline/*::opt

### L2.pipeline-O2-debuginfo — `opt -O2` on clang `-O2 -g` IR (debug records, DILocations, key-instruction atoms) matches exactly
- deps: L2.pipeline-O2
- exit: tests/e2e/pipeline-g/*::roundtrip, tests/function/pipeline-g/*::roundtrip, tests/e2e/O0-g/*::roundtrip, tests/function/O0-g/*::roundtrip, tests/e2e/pipeline-g/*::opt, tests/function/pipeline-g/*::opt

### L2.link — `llvm-link`: LLVM's own linker tests (type merging, comdats, linkage resolution, appending globals, metadata)
- deps: L0.print-imported
- exit: tests/imported/llvm/Linker/*::roundtrip, tests/imported/llvm/Linker/*::link

### L2.lto — Multi-module programs: `lto-pre-link<O2>` per module, llvm-link, then `internalize,lto<O2>`, exact IR
- deps: L2.pipeline-O2, L2.link
- exit: tests/lto/*::roundtrip, tests/lto/*::link, tests/lto/*::opt

### L2.lto-passes — The module passes only the LTO and phase-ordering pipelines use: mergefunc, forceattrs, canonicalize-aliases, name-anon-globals
- deps: L2.lto
- exit: tests/imported/llvm/Transforms/MergeFunc/*, tests/imported/llvm/Transforms/ForcedFunctionAttrs/*, tests/imported/llvm/Transforms/CanonicalizeAliases/*, tests/imported/llvm/Transforms/NameAnonGlobals/*

### L2.thinlto — ThinLTO summaries in textual IR: parsing `^N = ...` entries (skipped, or into an index with -disable-upgrade-debug-info), `opt -module-summary -S` (ModuleSummaryAnalysis + the summary printer, -module-summary-dot-file); importing (FunctionImport) needs bitcode summaries and is out of reach
- deps: L2.lto-passes
- exit: tests/imported/llvm/Assembler/thinlto-*, tests/imported/llvm/Bitcode/thinlto-*, tests/imported/llvm/ThinLTO/*, tests/imported/llvm/Transforms/FunctionImport/*, tests/analysis/summary-index/*, tests/pass/function-import/*, tests/pass/memprof-import-summary/*, tests/imported/llvm/LTO/*, tests/imported/llvm/tools/gold/*, tests/pass/thinlto-pre-link/*

### L2.perf-corpus — Correct output on the compile-time performance corpus (real programs, scaling shapes)
- deps: L2.pipeline-O2
- exit: tests/perf/*::roundtrip, tests/perf/*::opt

## Layer 3: -O0 code generation (x86-64 SysV, AT&T assembly)

Tests in this layer use `llc -O0`. `::run` checks compile, link and run. (The IR that llc's own IR-level passes hand
to instruction selection, `::isel-ir`, is matched earlier, in L1.isel-ir-O0.)

### L3.return — main returns a constant or simple expression (no calls)
- deps: L0.print-basic
- exit: tests/e2e/O0/return/*::run

### L3.basic — Locals, arithmetic, branches, loops, direct calls (no libc)
- deps: L3.return
- exit: tests/e2e/O0/arith/add_sub.ll::run, tests/e2e/O0/control/if_else.ll::run, tests/e2e/O0/control/while_loop.ll::run, tests/e2e/O0/calls/simple_call.ll::run, tests/e2e/O0/memory/local_array.ll::run

### L3.libc-calls — Calling libc: puts, then printf (varargs caller side)
- deps: L3.basic
- exit: tests/e2e/O0/libc/hello_puts.ll::run, tests/e2e/O0/libc/printf_int.ll::run

### L3.arith — Integer arithmetic of every width, including i128
- deps: L3.libc-calls
- exit: tests/e2e/O0/arith/*::run

### L3.control — Branches, loops, switches, short-circuit, goto
- deps: L3.libc-calls
- exit: tests/e2e/O0/control/*::run

### L3.calls — Calls: many args, recursion, function pointers, varargs callee
- deps: L3.libc-calls
- exit: tests/e2e/O0/calls/*::run

### L3.memory — Globals, arrays, pointers, heap, VLAs
- deps: L3.libc-calls
- exit: tests/e2e/O0/memory/*::run

### L3.structs — Aggregates, by-value passing and returning, unions, bitfields
- deps: L3.calls, L3.memory
- exit: tests/e2e/O0/structs/*::run

### L3.float — float, double, x86_fp80, conversions, libm
- deps: L3.libc-calls
- exit: tests/e2e/O0/float/*::run

### L3.intrinsics — memcpy/memset/memmove, bit intrinsics, overflow intrinsics, libc helpers
- deps: L3.calls, L3.memory
- exit: tests/e2e/O0/intrinsics/*::run, tests/e2e/O0/libc/*::run

### L3.misc — Vectors, complex, TLS, atomics, indirectbr, setjmp, small programs
- deps: L3.structs, L3.float, L3.intrinsics
- exit: tests/e2e/O0/misc/*::run, tests/e2e/O0/basic/*::run

### L3.abi — Function tests: our code called from (and calling back into) clang-compiled C
- deps: L3.structs, L3.float
- exit: tests/function/O0/*::run

### L3.test-suite — llvm-test-suite programs at -O0
- deps: L3.misc
- exit: tests/e2e/O0/test-suite/*::run

## Layer 4: code generation for optimized IR

Input is clang -O2 IR (phis, selects, vectors, intrinsics everywhere), compiled with `llc -O2`. Only `::run` here: the
backend may lower however it likes. llc -O2's IR passes are matched exactly in L1.codegen-ir.

### L4.core — Optimized IR for the core areas
- deps: L3.misc
- exit: tests/e2e/O2/return/*::run, tests/e2e/O2/arith/*::run, tests/e2e/O2/control/*::run, tests/e2e/O2/calls/*::run, tests/e2e/O2/memory/*::run

### L4.all — All optimized-IR programs and function tests
- deps: L4.core, L3.abi
- exit: tests/e2e/O2/*::run, tests/function/O2/*::run

### L4.pipeline-run — Our opt -O2 + our llc -O2, run end to end
- deps: L2.pipeline-O2, L4.all
- exit: tests/e2e/pipeline/*::run, tests/function/pipeline/*::run

### L4.debuginfo-run — `-g` programs (O0-g, pipeline-g) through our tools, run end to end
- deps: L4.pipeline-run, L3.test-suite
- exit: tests/e2e/O0-g/*::run, tests/function/O0-g/*::run, tests/e2e/pipeline-g/*::run, tests/function/pipeline-g/*::run

### L4.lto-run — Multi-module programs through our opt and our llc, run end to end
- deps: L2.lto, L4.all
- exit: tests/lto/*::run

## Layer 5: backend optimization (measured, not matched)

### L5.harness-perf — Extend `harness/run perf` to the speed of generated programs (runtime vs `llc -O2`), and a unit per optimization
- deps: L4.all
- exit: none

Harness-only, done: `./harness/run perf --runtime --impl <lang>` (docs/testing.md, "Performance of generated programs")
reports the runtime of every `::run` program our tools build vs LLVM's build. There is no per-implementation exit;
the "unit per optimization" part becomes new L5 units, each judged by that report (report only, like compile-time perf).

The faithful `llc -O2` machine pipeline, one unit per stage (plan: impl/jai/NOTES.md "Backend at -O2"). Each is
judged by `./harness/run perf --runtime` (generated-code speed vs llc -O2, report only) while every `::run` check keeps
passing; where cheap, compare MIR with `llc -O2 -stop-after=<pass>`. Exit is "none": the target is runtime geomean
≈1.0x and no program >1.3x.

### L5.dagcombine — DAGCombiner and X86 target combines at -O2
- deps: L4.all
- exit: none

### L5.machine-ssa — SSA machine passes (early tail dup, opt-phis, stack coloring, dead-mi-elim, MachineLICM, MachineCSE, MachineSink, peephole-opt, x86 cmov conversion, flags-copy lowering)
- deps: L4.all
- exit: none

### L5.regalloc — LiveVariables/LiveIntervals, register coalescer, machine scheduler, greedy register allocator, VirtRegRewriter, stack-slot coloring
- deps: L5.machine-ssa
- exit: none

### L5.post-ra — Post-RA passes: machine copy propagation, shrink-wrapping, branch folding, tail duplication, block placement, post-RA scheduling, x86 fixups
- deps: L5.regalloc
- exit: none

### L5.compile-time — jai's opt/llc compile time vs LLVM's C++ build (report: `./harness/run perf --impl jai`)
- deps: L4.all
- exit: none
