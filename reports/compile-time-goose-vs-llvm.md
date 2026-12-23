# Compile time: goose's opt vs LLVM 23.1.5's C++ opt

*goose_speed, 2026-12-23. Instruction counts from callgrind (`valgrind --tool=callgrind`, exact; the machine had a
load average of 30-50 all day, so CPU times were not usable for decisions). Goose binaries: the split ThinLTO build
with line tables (NOTES.md "Compile time"), GOOSE_STACK_RESERVE=64M; LLVM: `/opt/llvm-23.1.5/bin/opt`. "before" is
origin/main 56e65e9d, "after" is this work (four commits "goose: opt speed: ..."). Every change is behaviour-neutral: `opt -O2 -vectorize-slp=false
-vectorize-loops=false -interleave-loops=false` of the four tests/perf/compile programs and `-O2` / `-passes=inline`
of every tests/perf/scaling shape at n500 and n2000 are byte-identical before and after (and the four programs'
-O2 outputs equal LLVM's).*

## The rule

Only changes C++ LLVM could not equally have made: caching exactly what LLVM caches, the containers LLVM uses
where the port had linear searches, dense id-indexed tables instead of hashing, cold paths out of line. No
skipped work, no heuristic or order change.

## Results (instructions, millions)

Millions of instructions; "before" = origin/main 56e65e9d, "after" = this work (commit "goose: opt speed: 128/64
APInt division..."). `-O2` of tests/perf/compile runs with `-vectorize-slp=false -vectorize-loops=false
-interleave-loops=false` for both tools (goose's vectorizers do not generate code yet; the harness's `opt -O2` rows
fail on them).

| input | command | LLVM | goose before | goose after | before/LLVM | after/LLVM | change |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| compile/lua.ll | `opt -S (parse + print)` | 736 | 280 | 271 | 0.38x | 0.37x | -3.2% |
| compile/sqlite3.ll | `opt -S (parse + print)` | 2,032 | 792 | 766 | 0.39x | 0.38x | -3.3% |
| compile/lua.ll | `-O2 (no vectorizers)` | 4,294 | 10,183 | 8,872 | 2.37x | 2.07x | -12.9% |
| compile/sqlite3.ll | `-O2 (no vectorizers)` | 11,771 | 28,656 | 25,437 | 2.43x | 2.16x | -11.2% |
| compile/oggenc.ll | `-O2 (no vectorizers)` | 5,345 | 11,797 | 10,368 | 2.21x | 1.94x | -12.1% |
| compile/lua.ll | `-passes=inline` | 1,372 | 1,401 | 1,273 | 1.02x | 0.93x | -9.1% |
| compile/sqlite3.ll | `-passes=inline` | 2,916 | 2,551 | 2,325 | 0.87x | 0.80x | -8.9% |
| compile/lua.ll | `-passes=sroa,aa-eval` | 1,003 | 1,720 | 1,360 | 1.71x | 1.36x | -20.9% |
| compile/sqlite3.ll | `-passes=sroa,aa-eval` | 6,431 | 19,276 | 13,585 | 3.00x | 2.11x | -29.5% |
| compile/oggenc.ll | `-passes=sroa,aa-eval` | 1,870 | 4,223 | 2,929 | 2.26x | 1.57x | -30.6% |
| scaling/calls/n500 | `-passes=inline` | 2,586 | 9,154 | 7,591 | 3.54x | 2.94x | -17.1% |
| scaling/calls/n2000 | `-passes=inline` | 7,628 | 25,216 | 21,361 | 3.31x | 2.80x | -15.3% |
| scaling/calls/n2000 | `-O2` | 10,631 | 34,395 | 30,662 | 3.24x | 2.88x | -10.9% |
| scaling/switch/n2000 | `-O2` | 232 | 578 | 342 | 2.49x | 1.47x | -40.8% |
| scaling/switch/n8000 | `-passes=simplifycfg` | 309 | 485 | 162 | 1.57x | 0.52x | -66.6% |
| scaling/switch/n8000 | `-O2` | 1,112 | 3,779 | 1,367 | 3.40x | 1.23x | -63.8% |
| scaling/straightline/n16000 | `-passes=instcombine` | 627 | 1,654 | 1,530 | 2.64x | 2.44x | -7.5% |
| scaling/diamonds/n2000 | `-O2` | 1,726 | 4,939 | 4,330 | 2.86x | 2.51x | -12.3% |
| scaling/loops/n2000 | `-O2` | 257 | 507 | 433 | 1.97x | 1.68x | -14.6% |
| scaling/allocas/n2000 | `-O2` | 695 | 1,805 | 1,676 | 2.60x | 2.41x | -7.1% |

- Geomean after/LLVM over these 20 rows: 1.47x (before: 1.90x).
- Instruction ratios overstate CPU ratios: the goose binary runs more, simpler instructions (bounds checks are a
  compare and a predicted branch). Before this work, by hand on a quiet moment: lua `-O2` 1.47 s vs LLVM 1.02 s
  (1.44x CPU at 2.37x instructions), sqlite3 3.98 vs 2.81 s (1.42x at 2.43x).
- The parse + print rows and `-passes=inline` on the real programs were already at or below LLVM.

## Where the time went, and what changed

1. **Caches LLVM has that the port did not** (the biggest single wins):
   - LCSSA's `LoopExitBlocks` map (formLCSSAForInstructions / formLCSSARecursively share it): lua recomputed loop
     exit blocks 1.57M times (~250M instructions).
   - `StructLayout` member offsets: `dl_struct_offset` recomputed every field's alignment and size per GEP index in
     BasicAA's DecomposeGEPExpression; plus StructType's contains-scalable bit. `sroa,aa-eval` on lua 1.66G -> 1.36G.
   - TargetLibraryInfo's per-Function `LibFuncCache` (binary search of the libfunc names per call site in the
     inline cost walk), `WithCache` KnownBits in visitAdd (shared by getNoCommonBitsSetResult and both overflow
     checks), the subtarget/TTI of a function (TargetIRAnalysis results never invalidate; the port rebuilt the
     subtarget key and re-read five string attributes per pass), the fixed metadata kind ids (`md_kind_id("x")`
     interned the name: 1.5M interns on lua).
   - AssumptionCache's per-value index (`assumptionsFor(V)`): every KnownBits / range / non-zero query scanned all
     assumption entries of the function.
2. **Port-made quadratic loops** (scaling/switch k 1.5 vs LLVM 1.1): hoistCommonCode's UniqueSuccessors,
   sinkCommonCode's IncomingVals and InstructionsToSink were linear searches where LLVM has SetVector / DenseMap /
   SmallPtrSet; the SCCP KnownFeasibleEdges hash took the middle bits of one multiply. switch/n8000 simplifycfg
   483M -> 164M (LLVM 309M), -O2 3.75G -> 1.37G (LLVM 1.11G).
3. **ConstantInt::get** went through the generic constant uniquing table (hash of a 43-byte record, two dependent
   loads per probe, ~200 instructions). It now has its own table keyed by (type, value), like
   LLVMContextImpl::IntConstants.
4. **Hot leaves**: canConstantFoldCallTo's name test as LLVM's first-letter switch (it did ~90 string compares per
   call), pattern-match int predicates without building an APInt and with the scalar path inlined (goose had made
   it a call: see "goose trap" in NOTES.md), short division for one-digit APInt divisors (LLVM's divide; the
   bit-serial loop cost ~10K instructions per 128-bit division in the inliner's BFI update), the CallAnalyzer's
   per-analyzer "map kind is empty" mask, single-probe hash-map insert, integer types by width.

## What is left

The remaining gap is uniform rather than concentrated: every hot LLVM function has a goose counterpart 2.5-4x as
expensive in instructions (simplifyXorInst and the CallAnalyzer visitors 3.5x, BasicAA 3.5x, MemDep 2.5x,
InstCombine visitors 3.3x, KnownBits per query ~3x), with no single hot spot. That is the per-operation tax of the
generated C: a bounds check per table access (12-25% of instructions, DESIGN.md §2.5), the data-stack pointer
threaded through every call, record copies, and calls goose does not inline. Closing it needs index types for the
IR tables end to end (DESIGN.md §2.5 explains why that is not mechanical) or compiler-level changes, not more
caching. Parse + print is 0.35-0.4x LLVM's instructions.
