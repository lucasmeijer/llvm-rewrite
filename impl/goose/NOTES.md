# impl/goose notes

- Goose is [aardappel/goose](https://github.com/aardappel/goose), installed at `/opt/goose-v2026.4` (`goose` on PATH).
  It's a very new language, so you have almost no prior knowledge of it. Read the docs before writing code:
  `/opt/goose-v2026.4/docs/` has `tutorial.md`, `reference.md`, `goose_spec.md`, `stdlib.md`,
  `command_line.md`, and "Goose for C++ and Rust Programmers Translating Common Patterns.md". There are also
  31 programs in `/opt/goose-v2026.4/samples/`.
- Goose's memory model shapes the design: there's no heap, no allocator, no GC. All dynamic data lives on
  compiler-managed data stacks, with at most one growable value on top of each stack, freed at scope exit.
  Recursive functions can't keep growable data across a recursive call. See `DESIGN.md` for how the IR lives in
  global id-indexed tables because of this.
- `build.sh` builds `bin/<tool>` from `src/<tool>.goose`: by default goose writes the C and `tools/splitc.py` splits it
  into parallel ThinLTO translation units; `GOOSE_BUILD=whole` (what perf.env sets) runs plain `goose build`. See
  "Build" below. `goose build --debug` (or `tools/gb.sh src/opt.goose /tmp/opt --debug`) turns on overflow, range
  and tag checks. Use it when chasing a crash.
- `llc` runs only the IR half of the codegen pipeline (`-stop-before=x86-isel`, see "llc's IR pipeline" below);
  `llvm-link` is still a placeholder that exits with "not implemented yet". `opt` runs `-passes=`
  pipelines (DESIGN.md §9) with dce, adce, bdce and the domtree/postdomtree/demanded-bits printers; `-O<n>` and
  unported passes exit 1 with "not implemented yet".

## Status

- L2.pipeline-O2 176/241 (2026-11-13), L2.phase-ordering 245/288, L2.perf-corpus 52/56. With
  `-vectorize-slp=false -vectorize-loops=false -interleave-loops=false` (both opts) all 241 pipeline-O2 tests and all
  27 tests/perf files are identical, so the 65 pipeline-O2 tests left are blocked only by LoopVectorize / SLPVectorizer
  (none by DFAJumpThreading). Corpus sweeps `-O0`/`-O1`/`-O2`/`-O3`: 0 differs, 0 bad-ir. See "Default pipelines".

- L2.inline 449/466 opt+roundtrip (all roundtrips). The 17 left need other units: `-O1/-O2/-O3`/`default<On>`
  pipelines (13, incl. devirtualize-4's second RUN line), `partial-inliner` (2; PartialInlining + CodeExtractor),
  `mergefunc` (1) and `scc-oz-module-inliner` (1, the Oz inliner pipeline). L2.function-attrs 106/118:
  the 12 left are `attributor-light` (11) and `-O3`. Whole-file sweeps `inline`, `always-inline`, `module-inline`,
  `cgscc(function-attrs)`, `cgscc(devirt<4>(inline,function-attrs))`, plain and `--with-test-flags`, plus
  tests/perf/compile and tests/perf/scaling: 0 differs, 0 bad-ir; the only loud failures left are other passes'
  options (`--with-test-flags`) and one >64-bit pattern-match constant. Speed: `-passes=inline` on sqlite3 0.34 s vs
  LLVM 0.56 s, lua 0.18 s vs 0.29 s; scaling/calls is linear (k 0.91 vs LLVM 0.97) but 2.3-2.9x LLVM's CPU time
  (the per-call-site InlineCost walk; not profiled yet).

- L2.ipo-args COMPLETE (206/206: ArgumentPromotion 55/55, DeadArgElim 39/39, Internalize 9/9 roundtrip + opt).
  L2.globals 445/450 (all 225 roundtrip, 220/225 opt): the 5 left run `-O2`, `lto<O2>` or `default<O0>`
  pipelines. See "IPO over globals and arguments" below for the sweeps (0 differs everywhere).
- L1.vectorize.slp: milestone 3 (copyables, reordering, transformNodes, minbw, the cost model; slp*.goose): 708/1300.
  Every decision is verified line by line against LLVM's -debug-only=SLP trace (0 of 1326 runs differ, 953778 lines,
  including every per-entry cost dump and "Found cost"); a tree LLVM would vectorize fails loudly at vectorizeTree
  (codegen not ported), so the pass still never changes IR. Sweeps: see "SLPVectorizer".

- L1.vectorize.vector-combine COMPLETE (130/130: 65 roundtrip, 65 opt). Sweeps of `vector-combine`: whole-file
  8064 identical / 0 differs (16 loud: VP intrinsics, a 16-bit triple), `--with-test-flags` 9822 identical / 0 differs
  (the loud ones are other passes' options), `--per-function` 70741 identical / 0 differs (4 loud: ppc_fp128, x32),
  `instcombine,vector-combine` 0 differs, tests/perf/compile `sroa,vector-combine` 4/4 identical. See
  "VectorCombine" below.

- L1.loop-unroll 248/256 (all 128 roundtrip, 120/128 opt). The 8 left: `-O1`/`-O2` pipelines (3), `-pgso` with
  `require<profile-summary>` (1), X86 CPUs the TTI didn't know then (`nehalem`, `znver3`; 2; now known), X86 getIntrinsicInstrCost
  of `llvm.experimental.guard` (1), and one more pipeline/flag test. Sweeps (every round-tripping corpus file): `loop-unroll` whole-file (7687 identical, 0 differs) and
  `--per-function` (0 differs), `--with-test-flags` (0 differs), `loop(loop-unroll-full)` (0 differs), and
  `--extra` `-unroll-runtime`, `-unroll-runtime -unroll-runtime-epilog=false`, `-unroll-force-peel-count=2`,
  `-unroll-count=3`, `-unroll-allow-partial -unroll-runtime -unroll-threshold=300`: 0 differs;
  `-unroll-runtime -unroll-count=4 -unroll-remainder`: 2 differs (ConstraintElimination/monotonic-int-phis-multiples.ll,
  function/O2/memory/buffers.ll): after the remainder loop is fully unrolled, our simplifyLoopIVs on the main loop puts
  `nuw` on `%niter.next.3`, LLVM's doesn't (SCEV state after the nested UnrollLoop; not yet explained; non-default flag).
  tests/perf/compile with `sroa,loop-unroll`: 3 of 4 identical (oggenc stops at an X86 intrinsic cost).
- L1.unswitch 130/134 (all 67 roundtrip, 63/67 opt; the 4 left run inliner/loop-interchange/default<O1>/an
  instcombine `resume` visitor). Sweeps: `simple-loop-unswitch<nontrivial>` whole-file and `--per-function`,
  `loop-mssa(simple-loop-unswitch<nontrivial>)` with `-verify-memoryssa`, `--with-test-flags`, and
  `loop-mssa(simple-loop-unswitch<nontrivial>),print<memoryssa>` (--analysis): 0 differs.
  tests/perf/compile with `sroa,loop-mssa(loop-rotate,licm,simple-loop-unswitch<nontrivial>)`: 2 of 4 identical
  (the others stop at X86 intrinsic costs: fabs/floor variants not covered, memcpy in sqlite3 before the fix).
  Speed (by hand): like LLVM's or faster; loops-many n2000 `sroa,loop-unroll` 4.8 s vs LLVM 6.1 s (both
  superlinear, SCEV forgetTopmostLoop), loops n8000 0.58 s vs 0.43 s.

- L1.loop-misc 298/306 (all 153 roundtrip, 145/153 opt): LoopDeletion 30/30, LoopInstSimplify 2/2, LoopSimplifyCFG
  7/9, LoopIdiom 63/63, LoopLoadElim 28/31, LoopDistribute 25/28; the 8 left run loop-vectorize (5) or
  simple-loop-unswitch (2), or need PGSO with a profile summary (1). L1.analysis.laa 144/145 (73/73 roundtrip, 71/72 analysis; the one
  left needs createAddRecFromPHIWithCasts in SCEV). Details and sweeps in "Loop passes and LoopAccessAnalysis".

- L1.gvn 397/404 (all 202 roundtrip, 195/202 opt). Left, all outside GVN: `mldst-motion` ×2, `loop-simplifycfg` ×2,
  `default<O1>` (opaque-ptr.ll's `-use-constant-int-for-fixed-length-splat` lines and masked-load-store.ll's
  `<128 x i8>` lanes pass since the vector-infrastructure work below). Sweeps `gvn`, `gvn<memoryssa>` (whole files and
  `--per-function`), `debugify,gvn`, `debugify,gvn<memoryssa>`, `require<memoryssa>,gvn,print<memoryssa>` and
  `gvn<memoryssa>,print<memoryssa>` (`--analysis`): 0 silent mismatches.

- L1.analysis.lvi, L1.cvp, L1.analysis.bfi, L1.jump-threading COMPLETE (lvi 6/6, cvp 104/104, bfi 64/64 incl.
  branch-prob, jump-threading 194/194). Sweeps over every round-tripping corpus file, whole-file and
  `--per-function`: `correlated-propagation`, `jump-threading`, `require<branch-prob>,require<block-freq>,jump-threading`,
  `jump-threading,correlated-propagation`, and `--analysis` `jump-threading,print<lazy-value-info>`,
  `print<branch-prob>`, `print<block-freq>`: 0 differs, 0 bad-ir. The loud ones are other files' gaps (X86 CPUs the
  TTI doesn't know, separate_storage in BasicAA, inttoptr offsets in ValueTracking, getMostGenericTBAA, is.constant
  folding, dbg_assign in RemoveRedundantDbgInstrs, ppc_fp128 literals). Speed (by hand, no `@perf` line times them):
  on the four tests/perf/compile programs CVP/JT/BPI/BFI cost about what LLVM's do (SPASS: `sroa,correlated-propagation`
  0.20 s vs LLVM 0.35 s); linear on every tests/perf/scaling shape after three fixes (see "LVI, CVP, JumpThreading").

- L1.simplifycfg 563/578 (all 289 roundtrip, 274/289 opt). Left, other passes/flags: debugify ×3,
  `-strip-debug`, `-O1`, instcombine visitors/LibCallSimplifier ×4 (`duplicate-phis`, `merge-cond-stores`,
  `unreachable_assume`, ...); SimplifyCFG pieces still failing loudly: cloning debug records (bonus instructions,
  threading), salvageDebugInfo on erase (`speculate-dbgvalue`), mergeDIAssignID, conditional-faulting
  load/store hoisting (`+cf`), isSafeToSpeculateStore from a preceding load (isWritableObject), X86
  getShuffleCost. Speed (`perf`): diamonds k 1.01 (LLVM 1.19); switch k 1.57 vs LLVM 1.15: n32000 is 1.8x
  LLVM's time, something per-case is linear in the case count (debt, not yet looked at).
- L1.instcombine.cmp 99/154 (all 77 roundtrip, 22/77 opt); L1.instcombine.arith now 143/230 (28/115 opt).
  InstCombineCompares.cpp is ported whole (ic_compares.goose: visitICmpInst, visitFCmpInst, every helper in
  file order, incl. GEP/load-from-global/alloca compares). The remaining cmp tests stop at other visitors
  (first blockers: select 17, store 4, phi 4, getelementptr 3, ...; `tools/ic_failures.py 'icmp*' 'fcmp*'`),
  not at compares. Per-function differential check (llvm-extract each function, compare `instcombine` output
  with LLVM wherever our opt exits 0; /tmp script, worth a harness command): 1537 icmp*/fcmp* functions
  identical, 0 differ; over all InstCombine tests 4526 identical, the remaining 14 diffs are in calls,
  alloc-size attributes, shifts and nofpclass, not compares. `sweep --passes instcombine`: 0 differs.
  Left (fail loudly): APFloat::next for x86_fp80/ppc_fp128 (foldFCmpFpTrunc), replaceUsesOutsideBlock with a
  constant user.
- L1.instcombine.bitwise 109/172 (all 86 roundtrip, 23/86 opt) and L1.instcombine.arith 143/230 (28/115 opt) after
  the and/or/xor port (InstCombineAndOrXor.cpp whole, ic_andorxor.goose; InstCombineShifts.cpp complete). Every
  remaining bitwise test stops loudly in another visitor (select 19, store 10, shufflevector 7, phi, insertelement,
  load, bitcast, intrinsics). Silent mismatches: the `instcombine` sweep has 0 `differs`; the per-function sweep
  (`tools/ic_func_sweep.py`, below) compares 10482 functions of the InstCombine tests identically and finds 3
  differences outside this unit (icmp of `mul nsw` by a constant: icmp.ll @icmp_mul_nsw_neg, known-bits.ll
  @mul_nuw_nsw_nonneg_const_missing_nuw, reported to the cmp porter; exact.ll @mul_of_sdiv_non_splat in
  MulDivRem). `tools/fuzz_ic.py` (random and/or/xor/shift/icmp/ext programs, scalar and `--vec`) ran ~17000
  programs clean apart from that same icmp-of-mul bug. Speed: `-passes=instcombine` on scaling/straightline is
  ~2.3x LLVM's CPU time, linear (k 1.09 vs 1.11).
- L1.early-cse 93/96 (all 48 roundtrip, 45/48 opt). Left: `math-2.ll` (ConstantFolding of `remainder`),
  `masked-intrinsics.ll` (ValueTracking demanded elements of a `<128 x i8>`), `reuse-preserved-memoryssa.ll`
  (runs `gvn`). early-cse, early-cse<memssa> (both also with `--enable-knowledge-retention`), instsimplify and dce
  give output identical to LLVM's on all 5007 `tests/imported/llvm/Transforms/*/*.ll` files that don't stop
  loudly (~75 do), on every tests/e2e and tests/function O0/pipeline input after sroa, and on the four
  tests/perf/compile programs. Speed (`perf`, scaling/straightline is the only `@perf` line): 0.5-0.65x LLVM's
  time, k 1.04 (LLVM 1.15); by hand `sroa,early-cse<memssa>` on sqlite3/SPASS is 0.30/0.29 s vs LLVM's
  0.38/0.49 s, and every tests/perf/scaling shape is 1-4.5x faster than LLVM. Found by the sweeps and fixed on
  the way: InstSimplify silently differed (isEliminableCastPair needs the DataLayout; BinaryOp_match matches no
  ConstantExprs; findScalarElement; m_FPOne; isAssumeWithEmptyBundle; InstSimplifyPass checks deadness without
  TLI; the dereferenceable-argument case of isKnownNonNullFromDominatingCondition), and x86 cvt folding.
- L1.sccp 331/340 (all 170 roundtrip, 161/170 opt). Left: 7 tests run other passes (simplifycfg ×2,
  loop-deletion, internalize, deadargelim, instcombine, debugify); `2007-05-16-InvokeCrash.ll` needs libm folding of `sin`
  (ConstantFolding uses the host's libm; Goose's std has no libm). sccp and ipsccp also agree with LLVM
  on 6711 of the other imported test files (the rest stop loudly, mostly in ConstantFolding; one silent
  difference: InstSimplify/ConstProp/avx512.ll, x86 avx512 cvt intrinsics not folded) and on all tests/e2e O0
  inputs after sroa. Speed (by hand, no `@perf` line times them): `sroa,sccp` on sqlite3 is 0.29 s vs LLVM's
  0.38 s (sccp itself +0.06 s vs +0.04 s); same picture on SPASS and lua. ipsccp on those programs stops at
  the function-specialization check (below). Linear on every tests/perf/scaling shape and faster than LLVM on
  all but loops-many (n8000: 74 ms vs 63 ms). Perf trap fixed on the way: `Instruction::comesBefore` by
  walking the list made the worklist push quadratic on one big block (scaling/straightline n64000 took 2 s);
  the solver now numbers each block's instructions once (the IR doesn't change while it runs).
- L1.analysis.aa 79/84 analysis (+153 roundtrip). Left: `128-bit-ptr.ll` and `pr35843.ll` need APInt offsets
  wider than 64 bits in BasicAA (fails loudly); `libfuncs.ll`, `libfuncs-darwin.ll`, `memset-pattern.ll` run
  `-mtriple=… -passes=inferattrs,…` (opt's `-mtriple`, the InferFunctionAttrs pass with BuildLibCalls' attribute
  table, and a Darwin TLI are not ported). L1.analysis.memoryssa 84/86: the 2 left run
  `simple-loop-unswitch` (and loop-rotate). aa-eval and both MemorySSA printers agree with LLVM on
  every one of the 5007 `tests/imported/llvm/Transforms/*/*.ll` files except a few parser/printer issues
  (below) and give byte-identical `print<memoryssa>` on sqlite3.ll. Speed (by hand; no `@perf` line times
  them): building MemorySSA is faster than LLVM (sqlite3 +0.03 s vs +0.05 s) and linear on tests/perf/scaling;
  aa-eval is ~2.5x slower than LLVM's on sqlite3 (2.8 s vs 1.1 s; per-query attribute/TLI lookups), same
  O(pointers²) shape.

- L1.mem2reg 59/60 (the one left runs `instcombine`). L1.sroa 119/122 (left: 2 tests run `debugify`, 1 runs
  `gvn,instcombine,simplifycfg`). Both give output identical to LLVM's on all tests/e2e O0 and pipeline inputs
  and on the four tests/perf/compile programs, and run 1.3-2.5x faster than LLVM there; linear on
  scaling/allocas (k 1.04 mem2reg, 1.07 sroa; LLVM 1.19, 1.25).
- L1.indvars 434/446 (all 223 roundtrip, 211/223 opt). The 12 left run other passes (loop-deletion ×9,
  simple-loop-unswitch, inline+function-attrs with `-disable-nounwind-inference`) or stop in InstSimplify's
  vscale_range decoding (rewrite-loop-exit-value.ll). New: SCEVExpander (scev_expander.goose), IndVarSimplify +
  rewriteLoopExitValues (indvars.goose), SimplifyIndVar + WidenIV (simplify_indvar.goose), value handles
  (wvh.goose), ScalarEvolution's value-handle callbacks and forgetLoop/forgetTopmostLoop/forgetValue
  (scev_update.goose), libstdc++'s std::stable_sort / std::sort (stdsort.goose). Sweeps: `loop(indvars)` and
  `sroa,loop(loop-rotate,indvars)`, whole-file and `--per-function` (69778 functions), and `loop(indvars)
  --with-test-flags`: 0 differs; `print<scalar-evolution>` --analysis: 0 differs. Byte-identical (after
  llvm-as|llvm-dis) on the four tests/perf/compile programs with `sroa,loop(loop-rotate,indvars)`; that check found
  a WidenIV bug no corpus file hits (see "IndVarSimplify" below). Known: `loop(indvars),print<scalar-evolution>`
  differs on one file (LoopVectorize/pr58811-scev-expansion.ll @test2: cached signed ranges of `%p.1` after
  rewriteLoopExitValues; our values equal a fresh ScalarEvolution, LLVM's keep older ones), not yet explained.
  Speed (by hand, no `@perf` line times indvars): `sroa,loop(loop-rotate,indvars)` minus `sroa,loop(loop-rotate)`
  is +0.27 s on SPASS (LLVM +0.13), +0.20 s on oggenc (+0.09), +0.13 s sqlite3 (+0.12), +0.03 s lua (+0.03);
  the whole pipeline stays faster than LLVM's. scaling/loops-many n2000 4.7 s vs 3.7 s, n8000 585 s vs 531 s:
  both superlinear in the same way (forgetTopmostLoop over a function with thousands of loops).
- L1.analysis.scev complete: IVUsers (ivusers.goose, print<iv-users>, with the post-increment normalization
  rewriter in scev_create.goose) and SCEVAA (scevaa.goose, `-aa-pipeline=scev-aa`). `print<scalar-evolution>`
  also matches LLVM on all 723 tests/e2e and tests/function inputs, the four tests/perf/compile programs and
  the round-tripping corpus (sweep: 0 differs). `loop(print<iv-users>)` and `aa-eval -aa-pipeline=scev-aa`
  sweeps: 0 differs. Speed: like LLVM's or faster on tests/perf/scaling (both are superlinear on
  `loops-many`: n500 0.16 s / 0.11 s, n2000 5.1 s / 5.0 s, LLVM vs Goose); no `@perf` line times it.
- L1.analysis.loops complete (print<loopnest> through the loop pass manager).
- L1.licm 243/268 (all 134 roundtrip, 109/134 opt). Every test left runs another unported pass (loop-rotate,
  simple-loop-unswitch, loop-sink, loop-deletion, loop-unroll, loop-idiom, gvn, reassociate, loop-simplifycfg,
  make-guards-explicit) except `vector-intrinsics.ll` (LoopSimplify's exit merging, loud). Sweeps (every
  round-tripping corpus file, whole-file and `--per-function`): `licm`, `loop-mssa(licm)` with
  `print<memoryssa>` after it (`-verify-memoryssa`), `loop-mssa(lnicm)`, `licm<no-allowspeculation>`,
  `licm -licm-control-flow-hoisting=1`: 0 differs; the loud ones are X86 CPUs the TTI
  doesn't know (isFoldableInLoop's GEP cost), Darwin's shouldAssumeDSOLocal, simplifyPHINode with undef inputs
  (ssaupdater.goose's partial port). Byte-identical on the four tests/perf/compile programs, including
  `print<memoryssa>` after LICM. Speed: `perf` (scaling/loops-many): 0.6-0.9x LLVM's time, k 1.01 (LLVM 1.39);
  by hand the pass itself (minus parsing) costs 0.31 s on SPASS and 0.20 s on oggenc vs LLVM's 0.14/0.10 s (lua,
  sqlite3: 0.07/0.15 s vs 0.09/0.11 s): ~2x on big functions, not profiled yet.
- L1.loop-canonical 151/184 (all 92 roundtrip, 59/92 opt) with LoopRotate (looprotate.goose): 21/34 LoopRotate
  tests; the rest have noalias scope declarations in the header or run unported passes (loop-reduce,
  `require<assumptions>`). Debug records are ported (cloneDebugInfoFrom with NextDbgInsts, RemapDbgRecordRange, the
  duplicate-record hashes, findDbgValues rewriting, insertDebugValuesForPHIs, RemoveRedundantDbgInstrs; see
  knowledge/llvm/debug-info.md); only #dbg_assign records in the header fail loudly.
  Sweeps `loop-rotate`, `loop-rotate<header-duplication;check-exit-count>`, `loop-mssa(loop-rotate,licm)` (whole
  file and per function) and `loop-mssa(loop-rotate),print<memoryssa>` / `loop(loop-rotate),print<scalar-evolution>`
  --analysis: 0 differs. LoopRotate keeps a cached ScalarEvolution up to date like LLVM (forgetTopmostLoop,
  forgetBlockAndLoopDispositions, forgetValue of the rewritten header values). Speed (`perf`
  loops-many): 0.5-0.9x LLVM's time, k (0.84) vs LLVM (1.14).
- L1.analysis.domtree and L1.analysis.demanded-bits complete. L1.loop-canonical: loop-simplify and
  lcssa pass 31 of their 58 `::opt` tests; every other one stops loudly (other passes in the pipeline: licm,
  loop-mssa, instcombine, debugify, verify<scalar-evolution>, -keep-loops; and LoopSimplify's exit merging,
  which needs SimplifyCFG's foldBranchToCommonDest). loop-simplify, lcssa, break-crit-edges and adce give
  byte-identical `-S` output (use-list order included) on all four tests/perf/compile programs and run faster
  than LLVM's there and on tests/perf/scaling (no `@perf` line times them; measured by hand). L1.dce 99/112 (the 13 left need other passes, `--preserve-ll-uselistorder`,
  `--enable-knowledge-retention` or salvageDebugInfo). dce/adce/bdce run 2-4x faster than LLVM's on
  tests/perf/compile and scale linearly on tests/perf/scaling (measured by hand: no `@perf` line times them).
  bdce on sqlite3.ll stops at a loud "isKnownNonZero not ported".
- L0.design, L0.print-basic, L0.print-clang, L0.print-imported complete (6994/6994). Parse+print is ~3x faster
  than LLVM's opt (`perf`). x86 intrinsic upgrades: `shouldUpgradeX86Intrinsic` is ported whole, but only the
  call rewrites the corpus needs (autoupgrade_x86.goose); any other upgraded name stops loudly.

## Source map

| File | What |
| --- | --- |
| `src/ir.goose` | All IR tables: strings, types, values, uses, constants, instructions, blocks, globals, symbol tables, attributes, metadata |
| `src/lexer.goose` | LLLexer port (tokens as global state; `lex_save`/restore by position) |
| `src/parser.goose` | LLParser port: module, globals, functions, instructions, constants, attributes, metadata, forward refs |
| `src/printer.goose` | AsmWriter port: SlotTracker, TypeFinder, all printing, attribute `getAsString` |
| `src/apfloat.goose` | FP formats: decompose/encode, correctly rounded decimal parsing, `APFloat::toString` port |
| `src/bignum.goose` | u32-limb bignums for wide ints and exact FP conversion |
| `src/datalayout.goose` | DataLayout (sizes, alignments, struct layout) and x86 `computeDataLayout` |
| `src/gen_attrs.goose` | generated by `tools/gen_tables.py`: AttrKind enum order and names, fixed metadata kinds |
| `src/gen_intrinsics.goose` | generated by `tools/gen_intrinsics.py` from TableGen's IntrinsicImpl.inc (`tools/build_min_tblgen.sh` builds llvm-min-tblgen from the LLVM sources, ~15 s): names, overload bits, IIT signatures, attributes |
| `src/intrinsics.goose` | Intrinsics.cpp port: `intr_lookup` (lookupIntrinsicID), `func_iid`, signature matching, `intr_get_type`, name mangling, `intr_attributes` |
| `src/autoupgrade.goose` | AutoUpgrade.cpp subset: intrinsic remangling/renames, masked/mem*/lifetime/objectsize/annotation/coro.end/convert.fp16/struct-return upgrades, dbg intrinsics -> records, TBAA tags, module flags, UpgradeDebugInfo/StripDebugInfo |
| `src/autoupgrade_x86.goose` | shouldUpgradeX86Intrinsic (whole) and an IRBuilder-with-ConstantFolder subset for the ported x86 call upgrades |
| `src/calls.goose` | CallBase layout accessors (`cb_*`): args, operand bundles, invoke/callbr destinations |
| `src/dinfo.goose` | `!DI*` node schemas (field order/types/defaults, MDNode operand order), DWARF name tables, debug records |
| `src/constfold.goose` | ConstantFold.cpp + `ConstantExpr::get*` (`ce_*` create-or-fold, `cf_*` fold-or-`-1`), any width via apint.goose |
| `src/apint.goose` | APInt of any width (DESIGN.md §10); `tools/aptest.py` tests it against Python |
| `src/hostmath.goose`, `src/hostmath.c`, `src/opt.build` | host libm for FP constant folding (DESIGN.md §11) |
| `src/gen_dwarf.goose`, `src/gen_cc.goose` | generated by `tools/gen_dwarf.py` / `tools/gen_cc.py` from Dwarf.def, DebugInfoFlags.def, CallingConv.h and AsmWriter |
| `src/apint.goose`, `src/constrange.goose` | APInt (any width), ConstantRange.cpp (`rg_*`, `CRange`) |
| `src/ipo_globals.goose` | GlobalStatus, CtorUtils, global-value helpers (`ig_*`: linkage, comdat, create/erase/RAUW of globals with metadata), StripDeadPrototypes, ElimAvailExtern, ConstantMerge, GlobalDCE (+ TypeMetadataUtils' getPointerAtOffset), assign-guid |
| `src/globalopt.goose`, `src/evaluator.goose` | GlobalOpt and the static-constructor Evaluator |
| `src/ipo_args.goose`, `src/argpromotion.goose` | Internalize (+ GlobPattern), DeadArgumentElimination, function-signature rewriting helpers (`ig_new_function`, `ig_splice_body`, `ig_create_call_like`); ArgumentPromotion (CGSCC) |
| `src/md5.goose` | MD5 (MD5Hash for GUIDs, getUniqueModuleId) |
| `src/valuelattice.goose`, `src/predinfo.goose`, `src/sccp.goose` | ValueLatticeElement, PredicateInfo, SCCP solver + sccp/ipsccp |
| `src/domtree.goose`, `src/dtu.goose` | Dominator trees with incremental updates; DomTreeUpdater |
| `src/loopinfo.goose`, `src/cycleinfo.goose` | LoopInfo (+ update API, loop metadata), CycleInfo |
| `src/breakcrit.goose`, `src/loopsimplify.goose`, `src/lcssa.goose` | SplitCriticalEdge/break-crit-edges, SplitBlockPredecessors + LoopSimplify, LCSSA |
| `src/lpm.goose` | Loop pass manager worklist (SmallPriorityWorklist) and LPMUpdater; the adaptor runs in passmgr.goose |
| `src/pipelines.goose` | PassBuilderPipelines.cpp: `-O#` / `default<On>` pipelines, PipelineTuningOptions, `-goose-print-pipeline` |
| `src/expand_memcmp.goose` | ExpandMemCmp.cpp + X86TTIImpl::enableMemCmpExpansion |
| `tools/obisect.py` | bisect any opt arguments between LLVM and goose on one file (-opt-bisect-limit) |
| `src/scev.goose` | ScalarEvolution nodes, uniquing, folding constructors (add/mul/udiv/addrec/min/max/casts), complexity order, printing |
| `src/scev_create.goose` | getSCEV/createSCEV, AddRecs from PHIs, selects, GEPs, value maps, forgetMemoizedResults, rewriters |
| `src/scev_range.goose` | Constant multiples, ranges, isKnown* sign queries |
| `src/scev_update.goose` | ScalarEvolution value-handle callbacks (scev_note_erase/rauw), forgetLoop/forgetTopmostLoop/forgetValue/forgetLcssaPhiWithNewPredecessor, getSCEVValues, canReuseInstruction, getStrengthenedNoWrapFlagsFromBinOp, getLoopInvariantPredicate, getLoopInvariantExitCondDuringFirstIterations, evaluatePredicate(At) |
| `src/scev_expander.goose` | SCEVExpander (one at a time: sx_begin/sx_end) and its IRBuilder<InstSimplifyFolder> (sxb_*); replaceCongruentIVs, isHighCostExpansion, isSafeToExpand(At), LoopInfo LCSSA queries |
| `src/simplify_indvar.goose`, `src/indvars.goose` | SimplifyIndVar.cpp (SimplifyIndvar, WidenIV); IndVarSimplify.cpp + rewriteLoopExitValues and the Local.cpp deletion helpers |
| `src/ivusers.goose`, `src/scevaa.goose` | IVUsers (print<iv-users>), SCEVAA |
| `src/wvh.goose`, `src/stdsort.goose` | WeakVH/WeakTrackingVH/TrackingVH; libstdc++ std::stable_sort and std::sort (exact comparison sequence) |
| `src/scev_btc.goose`, `src/scev_lt.goose` | Backedge-taken counts and exit limits; howManyLessThans/GreaterThans, SCEV predicates |
| `src/scev_eval.goose` | evaluateAtIteration, constant evolution, getSCEVAtScope, howFarToZero, quadratic solvers, dispositions |
| `src/scev_pred.goose`, `src/scev_guards.goose` | isKnownPredicate / isImpliedCond families; LoopGuards |
| `src/scev_print.goose`, `src/loopnest.goose` | print<scalar-evolution>; print<loopnest> (LoopNest, Loop::getBounds, isInductionPHI) |
| `src/analyses.goose` | Analysis ids, preserved sets |
| `src/memloc.goose` | MemoryLocation/LocationSize, ModRef, MemoryEffects, CaptureInfo, CallBase operand attribute queries, identified objects, stripPointerCastsForAliasAnalysis |
| `src/aa.goose` | AAResults aggregation, AAQueryInfo (cache, assumptions, capture analyses), BasicAA, getBaseObjectSize |
| `src/tbaa.goose`, `src/globalsaa.goose` | TypeBasedAA + ScopedNoAliasAA; GlobalsAA with CallGraph and Tarjan SCCs |
| `src/capture.goose`, `src/aautil.goose` | CaptureTracking (3 trackers); private stamp sets (`ss_*`) and CFG reachability (`cfr_*`) |
| `src/memoryssa.goose`, `src/phitrans.goose` | MemorySSA (build, walker, OptimizeUses, printers); PHITransAddr |
| `src/aaeval.goose` | the aa-eval pass |
| `src/mssaupdater.goose` | MemorySSAUpdater (insert/move/remove/CFG updates/cloning into a predecessor), MemorySSA's mutation API, verifyMemorySSA |
| `src/loopsimplify_pass.goose` | LoopSimplify's driver (simplifyOneLoop, simplifyLoop, LoopSimplifyPass::run), split off so its exit merging can call simplifycfg.goose's foldBranchToCommonDest |
| `src/looprotate.goose` | LoopRotate (LoopRotation.cpp, LoopRotationUtils.cpp), CodeMetrics for the header, MergeBlockIntoPredecessor with LoopInfo/MemorySSA/two successors |
| `src/value_mapper.goose`, `src/clone_function.goose` | ValueToValueMapTy (`vmm_*`) + ValueMapper (RemapInstruction, RemapDbgRecord, MapValue); CloneBasicBlock, cloneLoopWithPreheader, remapInstructionsInBlocks, noalias-scope cloning |
| `src/dfa_jump_threading.goose`, `src/ssa_updater_bulk.goose` | DFAJumpThreading (dfa-jump-threading); SSAUpdaterBulk (`sbu_*`, RewriteAllUses with its IDF) |
| `src/loop_md.goose`, `src/unroll_utils.goose` | loop metadata (unroll/followup IDs, estimated trip counts, loop probabilities); LoopInfo::erase, LoopBlocksDFS, Merge/Split helpers with DT+LI(+MSSAU), cloneLoop |
| `src/loop_unroll_pass.goose`, `src/loop_unroll.goose`, `src/loop_unroll_runtime.goose`, `src/loop_peel.goose` | LoopUnrollPass + LoopUnrollAnalyzer + CodeMetrics(loop); UnrollLoop + loadCSE (+ MemorySSA(Loop&)); runtime remainder; LoopPeel |
| `src/simple_loop_unswitch.goose`, `src/simple_loop_unswitch_ntc.goose`, `src/simple_loop_unswitch_nt.goose` | SimpleLoopUnswitch: trivial; cloning and loop rebuilding; non-trivial + the pass |
| `src/licm.goose`, `src/mustexec.goose`, `src/ast.goose` | LICM / LNICM (with LoadAndStorePromoter); ICFLoopSafetyInfo, InstructionPrecedenceTracking, colorEHFunclets; AliasSetTracker |
| `src/earlycse.goose` | EarlyCSE (early-cse, early-cse<memssa>): scoped hash tables, combineMetadataForCSE, replaceDominatedUsesWith |
| `src/gvn.goose`, `src/memdep.goose`, `src/vncoerce.goose` | GVN (gvn, gvn<...>), MemoryDependenceAnalysis, VNCoercion |
| `src/instident.goose` | isIdenticalToWhenDefined, hasSameSpecialState, attribute intersection, andIRFlags |
| `src/salvage.goose` | salvageDebugInfo and the DIExpression helpers it needs (foldConstantMath, appendOpsToArg, ...) |
| `src/knowledge.goose` | salvageKnowledge (`--enable-knowledge-retention`, AssumeBundleBuilder) |
| `src/lvi.goose` | LazyValueInfo.cpp: the cache, the solver, the query interface (`lvi_*`), print<lazy-value-info> |
| `src/cvp.goose` | CorrelatedValuePropagation.cpp |
| `src/jt.goose` | JumpThreading.cpp + SimplifyInstructionsInBlock, cloneNoAliasScopes & co, findAvailablePtrLoadStore, DuplicateInstructionsInSplitBetween |
| `src/bpi.goose`, `src/bfi.goose` | BranchProbability + BranchProbabilityInfo.cpp (`bp_*`, `bpi_*`); ScaledNumber, BlockFrequencyInfoImpl, BlockFrequencyInfo (`sn_*`, `bf_*`, `bfi_*`) |
| `src/simplifycfg.goose` | SimplifyCFG.cpp + SimplifyCFGPass.cpp: `simplifycfg_run(fv, SCOpts)`, every `simplifycfg<...>` option (`scf_` prefix) |
| `src/cfgutil.goose` | Local.cpp/BasicBlockUtils.cpp CFG helpers (`cu_*`): ConstantFoldTerminator, MergeBlockIntoPredecessor, removeUnreachableBlocks, DeleteDeadBlocks, changeToUnreachable, combineMetadata, SplitBlockPredecessors, block RAUW incl. BlockAddress, debug-record splice/drop |
| `src/speculate.goose` | isSafeToSpeculativelyExecute (`spec_safe`), isDereferenceableAndAlignedPointer incl. assume bundles, canBeFreed, willNotFreeBetween |
| `src/profdata.goose` | branch weights (`pd_*`), SwitchInstProfUpdateWrapper (`swp_*`), switch accessors (`sw_*`) |
| `src/tti.goose` | TargetTransformInfo front end: the `tti_*` entry points, getInstructionCost (CRTP base, shuffles included), getOperandInfo, NoTTIImpl, print<cost-model> (CostModel.cpp) |
| `src/tti_x86.goose` | X86 subtarget (per function, cached by key), getTypeLegalizationCost, cost-table lookup, arithmetic / cast / cmp-select / CF costs, addressing modes |
| `src/tti_x86_vec.goose` | shuffle masks (pool `mk_pool`), getShuffleCost, getVectorInstrCost, scalarization overhead, replication, memory / masked / gather-scatter / interleaved costs, reductions, register and legality queries |
| `src/tti_x86_intr.goose` | IntrinsicCostAttributes (pool `ica_tab`), X86 + BasicTTIImplBase getIntrinsicInstrCost, getTypeBasedIntrinsicInstrCost, VP intrinsics |
| `src/x86_lower.goose` | X86 TargetLowering state: MVT/EVT queries, action tables, computeRegisterProperties, getTypeConversion, `tl_*` legality queries |
| `src/gen_x86target.goose`, `src/gen_x86costs.goose` | generated by `tools/gen_x86target.py`: MVTs, ISD opcodes, X86 features + getters `xst_*`, all 136 CPUs, scheduling models, VP intrinsic table; all 119 cost tables |
| `src/gen_x86lower.goose` | generated by `tools/gen_x86lower.py`: TargetLoweringBase::initActions + the X86TargetLowering constructor's actions, translated from C++ |
| `src/subtarget.goose`, `src/gen_x86st.goose` | x86 subtarget creation diagnostics ("'+mpx' is not a recognized feature"); CPU/feature names generated by `tools/gen_x86st.py` from `llc -mattr=help` |
| `src/loop_utils.goose` | deleteDeadLoop, breakLoopBackedge, LoopInfo::erase, LoopBlocksDFS/RPO, containsIrreducibleCFG, SplitBlock/SplitEdge, changeToUnreachable, RecursivelyDeleteTriviallyDeadInstructions with MSSAU |
| `src/loop_deletion.goose`, `src/loop_instsimplify.goose`, `src/loop_simplifycfg.goose` | LoopDeletion, LoopInstSimplify, LoopSimplifyCFG |
| `src/loop_idiom.goose`, `src/hash_recognize.goose` | LoopIdiomRecognize (memset/memcpy/memmove, CRC table, strlen/wcslen, popcount, ctlz/cttz, shift idioms); HashRecognize |
| `src/laa.goose`, `src/pse.goose` | LoopAccessAnalysis + print<access-info>; PredicatedScalarEvolution |
| `src/vector_combine.goose`, `src/vector_combine2.goose` | VectorCombine (VectorCombine.cpp, whole): worklist, IRBuilder<InstSimplifyFolder> `vcb_*`, every fold, the driver |
| `src/slp*.goose` | SLPVectorizer: driver, tree building, scheduling, reduction matching (fails loudly before the reordering / cost model) |
| `src/tti_vec.goose` | the vectorizers' TTI front end `tv_*` (X86 or NoTTIImpl): shuffle / insert-extract / arith / cast / memory / scalarization / intrinsic / reduction costs, register queries |
| `src/vecutils.goose` | VectorUtils + LoopUtils helpers `vu_*`: scalar-op / overload-type intrinsic args, splat values, mask narrowing/widening, reduction intrinsic mapping, copyIRFlags/andIRFlags/propagateIRFlags, getLosslessInvCast |
| `src/extra_passes.goose` | registration and dispatch of the L1.extra.* passes (pass ids 1600..1999, `xp_*`; passmgr.goose calls it after misc_passes) |
| `src/scalarizer.goose`, `src/scalarize_masked.goose` | Scalarizer (Scalarizer.cpp) and ScalarizeMaskedMemIntrin (ScalarizeMaskedMemIntrin.cpp, whole; entry `scalarize_masked_run`) |
| `src/guard_utils.goose`, `src/guards.goose`, `src/guard_widening.goose`, `src/loop_predication.goose` | GuardUtils (Analysis + Utils), LowerGuardIntrinsic / MakeGuardsExplicit / LowerWidenableCondition, GuardWidening (function and loop pass), LoopPredication |
| `src/irce.goose` | InductiveRangeCheckElimination (IRCE.cpp) and LoopConstrainer (Utils/LoopConstrainer.cpp), plus LoopUtils' isKnown{Non,}NegativeInLoop / cannotBe{Min,Max}InLoop |
| `src/lower_switch.goose`, `src/control_flow_hub.goose`, `src/unify_loop_exits.goose`, `src/fix_irreducible.goose`, `src/regioninfo.goose`, `src/structurize_cfg.goose` | LowerSwitch, ControlFlowHub (ControlFlowUtils.cpp) + invertCondition, UnifyLoopExits + SplitCallBrEdge, FixIrreducible, RegionInfo (+ forward DominanceFrontier, print<regions>), StructurizeCFG |
| `src/loop_flatten.goose` | LoopFlatten (LoopFlatten.cpp; Loop::isCanonical, isGuaranteedToExecuteForEveryIteration) |
| `src/loop_fusion.goose` | LoopFusion (LoopFuse.cpp) and CodeMoverUtils (isSafeToMoveBefore, moveInstructionsToTheBeginning/End) |
| `tools/splitc.py` | used by build.sh: splits goose's generated C into parallel translation units ("Build") |
| `tools/gb.sh` | `tools/gb.sh src/opt.goose bin/opt` builds with warnings hidden (Goose has no `-w`) |

## Build (build.sh, tools/splitc.py; 2026-11-13)

Where a build of `opt` goes (measured on the shared 16-core box, load 10-20 from other agents):

| step | time |
| --- | --- |
| goose frontend (`goose -o opt.c`; `goose check` alone is 45 s of it), single-threaded | 45-55 s |
| clang -O2 of the one 64 MB / 1.74 M-line `opt.c` (`goose build`), single-threaded | ~255 s |
| same file at -O1 / -O0 | 150 s / 16 s |
| 16 split parts, clang -O2 in parallel | 27 s |
| 16 split parts, clang -O2 -flto=thin in parallel + lld ThinLTO link (16 threads) | 7 s + 17 s |

So the old `goose build` path cost ~5.5 min cold (331 s measured), and every source edit paid it again. The
frontend has no knob that matters (-O0/-O1 change goose's inlining but not its speed, and its typecheck is most
of it). `build.sh` now:

- **Splits the C** (`GOOSE_BUILD=split`, the default). goose v2026.4's C has a fixed layout: runtime header, types,
  data (string and `gs_loc` constants, the globals struct), `/* ---- prototypes ---- */` (one line per program
  function), `/* ---- code ---- */` (one function definition after another, `main` last). `tools/splitc.py`
  gives every part the prelude, the prototypes and every `GS_INLINE` definition; the other definitions are cut
  into contiguous ranges of equal size. Prototyped functions lose `static` (hidden visibility, so ThinLTO
  internalizes them again), and the 5 mutable file-scope statics (`gs_stks`, `gs_nstks`, `gs_gl`,
  `gs_program_initialized`, `gs_globals_main`) are defined in part 0 and `extern` elsewhere. Everything it
  doesn't recognise (another mutable static, found by a small tokenizer independent of the rewrite; a local
  static in a `GS_INLINE` function; an unexpected top-level line) makes it exit 3 and build.sh compiles the file
  whole, with a message. A goose upgrade that changes the layout therefore costs speed, not correctness.
- **ThinLTO**: plain split -O2 objects made `-passes=instcombine` on scaling/straightline 25-30% slower (calls
  between parts can't inline; geomean over tests/perf +1.6%). With ThinLTO the gap on that benchmark is ~9%
  (0.51 s whole vs 0.56 s split), elsewhere noise. perf.env sets `GOOSE_BUILD=whole` so `perf` keeps timing
  the single-TU build, comparable with the history.
- **Hash-based up-to-date check**: a SHA-256 over all of `src/` (`.goose`, `opt.build`, `hostmath.c`, ...),
  `build.sh`, `tools/splitc.py`, the goose and clang versions, the mode and the reserve, taken before the build
  and again after it. The old `find src -name '*.goose' -newer bin/opt` missed edits saved while a build ran
  (binary newer than the edit, reported twice) and ignored `opt.build`/`hostmath.c`. A build whose inputs
  changed while it ran isn't stamped, so the next call rebuilds.
- **Caches** in `$GOOSE_BUILD_CACHE` (default `~/.cache/llvm-rewrite-goose`, shared by all worktrees in the
  container, pruned after 2 days): finished binaries by input hash (switching check ↔ perf reserve, `whole` ↔
  `split`, or back to a source state some worktree already built is a copy), part objects by content hash,
  and lld's ThinLTO cache. Part objects rarely hit after a real edit: goose renumbers strings and `gs_loc`s
  (which hold line numbers) in the prelude every part includes.
- `bin/.lock` (flock) serializes concurrent builds in one worktree.

Timings after (same box, load ~10): cold (empty caches) **72 s** (was 331 s); after an edit that changes the C
**~70 s** (was ~5.5 min); no change **0 s**; revert to an already built state or switch check ↔ perf reserve
**0 s** when cached. `GOOSE_BUILD_JOBS` caps the parallel clang processes (default nproc). llc and llvm-link are
placeholders whose builds take ~1 s; when they grow real, they will import most of `src/` and pay the same
frontend cost each: then consider one multi-call binary dispatching on `argv[0]` (one frontend run instead of three).

## Goose traps (cost me time)

- `block`, `type`, `in`, `self`, `pad` are keywords: they can't be field names.
- `vpr[vpb_nary(...)].def` (indexing a growable global with a call that appends to the same table) reads the table's
  length before the call runs: "index 40 out of bounds (length 40)" at run time. Bind the call to a local first, or
  use an accessor (`vp_val(vpb_nary(...))`). The same goes for `vals[create_inst(...)]` and similar.
- Integers don't mix: `u32 + i32` is an error, `i32` into an `i64` parameter is fine, the reverse needs `as`.
  `x as T` is range-checked in `--debug`, `as!` never. `%` is Euclidean, `/` truncates.
  Every `as i64` of a narrower value is a *warning* ("redundant"), and the compiler prints hundreds of them; there is
  no flag to silence warnings, hence `tools/gb.sh`.
- Error line numbers are sometimes beyond the end of the file (`src/ir.goose:1371` for a 1100-line file); search for
  the quoted source line instead.
- `std::split` returns slices whose root the checker ties to unrelated arrays. Calling a function that shrinks a
  global (`src.resize(...)`) while such slices are live is rejected. Parse by index instead (see `dl_parse`).
- A function whose result is a slice of a global (`fn sbytes(id) -> const u8[:]`) is fine; storing those slices in
  growing tables is not what we do: all cross-references are `i32` ids.
- Recursive functions (type/constant/metadata parsing and printing) must not have growable locals in scope at a
  recursive call; they use shared global stacks (`tstack`, `vstack`, `mstack`, `astack`) with a mark and `resize`.
- A grow-only global can be shrunk (`resize`) when nothing points into it.
- All modules share one namespace for functions: two files defining `is_cint` make every caller ambiguous
  ("multiple overloads match equally well"). Prefix helpers of a new file (`cf_*`, `au_*`, `di_*`).
- `var`, `f32` (and other type names) can't be used as field or variable names.
- A call cycle through several functions needs every function on it declared `recursive fn`; the compiler names
  one per error, so adding constant folding (mutually recursive `ce_*`/`cf_*`) took a loop of rebuilds.
- Array literals with ~10^4 elements make `goose build` take minutes (gen_intrinsics first took 4m43s); one long
  string literal decoded at run time compiles in a second.
- A function that can shrink a global (`out.resize`) may not be called inside a `for` over a literal array of
  strings (the checker assumes the strings may point into the global). Write into a local buffer instead.
- Trailing blocks as comparators work: `sort(xs) { a, b => ... }`.
- C interop: `extern fn name(x: u64, ok: i32&) -> u64;` binds a C function; the C file is listed in the root's
  sidecar (`src/opt.build`: `c_sources = [...]`). Only the root file's sidecar counts, so every root that
  (transitively) imports a module with `extern fn`s needs one. Pass doubles as u64 bit patterns to keep the
  conversion out of Goose.

- **Index types** (`TyId = u16 in types`, DESIGN.md §2.5): a `u16 in a` converts implicitly to `i32`, a
  `u32 in a` does not (only to `u32`/`u64`/`i64`), which is why `TyId` is 16 bits. `var t = vals[x].ty` infers
  `TyId`, so a later `t = ty_elem(t)` is an error: write `var t: i32 = vals[x].ty`. An array literal takes its
  first element's type: `[vals[x].ty, ...]` is a `TyId[N]`, not an `i32[:]`: write `[vals[x].ty as i32, ...]`.
  A generic accessor `fn ty_kind<T>(t: T)` gets a check-free instantiation for a `TyId` argument and a checked one
  for an `i32`, so call sites don't change. A constant never converts to an index type, and `t == -1` on one is
  a compile error ("constant -1 does not fit u16").
- Bounds-check elimination proves `if p >= 0 && p < a.len { a[p] }` but not `if (p as u64) < (a.len as u64)`,
  so a hand-written unsigned compare doesn't save the check (one compare either way).
- Every global resizable array is a data stack with a 2 GB address-space reservation (~490 of them, `goose
  --stacks src/opt.goose`): valgrind can't host that, see "Measuring" below.

## Measuring (layout work, 2026-11-08)

- `GOOSE_STACK_RESERVE=128M ./harness/run perf --impl goose --instr` gives instruction counts; with the default
  2 GB reservation every goose run under valgrind dies with "cannot reserve data stack address space" (and 256M
  leaves valgrind too little room for itself on sqlite3). build.sh rebuilds when the variable changes; run plain
  `./build.sh` (or any check) afterwards to get the default binary back. 128M per stack is plenty: after the
  scratch-table change the largest table on SPASS is a few MB.
- **The harness's `rss` column is not the tool's RSS**: it reads `ru_maxrss` from `wait4` of a child forked from
  the ~160 MB harness Python process, and Linux carries the pre-exec maximum over, so every row shows the parent's
  size (1.00x for everything). `tools/rss.c` forks from a small process and prints the real peak RSS and CPU.
- `-goose-layout-stats` (opt) prints the sizes of the IR tables and scratch tables, dead values and uses outside
  live operand runs, on stderr after the pipeline.
- `tools/check_profile.py build` builds an opt that counts executed bounds checks per source line, and one with
  bounds checks compiled out (an upper bound on what index types can save: 12-25% of instructions).
- Instruction counts change whenever main moves; compare a change against a binary built from the commit it is
  based on (a second worktree), not against an older baseline.

## Compile time: opt vs LLVM's opt (goose_speed, 2026-12-23)

Report with before/after numbers: `reports/compile-time-goose-vs-llvm.md`. Rule for this work (the user's): only
changes C++ LLVM could not equally have made (layout, caching exactly what LLVM caches, removing overhead the port
added); opt output stays byte-identical.

- **How to profile.** Instruction counts with callgrind against `/opt/llvm-23.1.5/bin/opt` (it has symbols). For
  line-level goose profiles build the C yourself with line tables: `goose -O2 --stack-reserve 64M -o x.c
  src/opt.goose`, `goose --emit-runtime rt.c`, `tools/splitc.py x.c parts 16`, compile the parts and rt.c and
  src/hostmath.c with `clang -O2 -flto=thin -gline-tables-only`, link with lld. `-g` on the whole 70 MB C file
  is OOM-killed on this machine; the split build is ~2-4% slower than the whole one but profiles the same.
  GOOSE_STACK_RESERVE must be <= 64M under valgrind now (1400 data stacks).
- **The gap is mostly uniform.** On calls/n500 `-passes=inline` and lua `-O2` every big LLVM function has a goose
  counterpart 2.5-4x as expensive (simplifyXorInst, visitAdd, BasicAA, MemDep, ...), with no single hot spot: the
  per-operation tax of the generated C (bounds checks, `gs_sp` threading, 28-byte `Val` copies, calls goose does not
  inline). What *was* concentrated: work LLVM caches and the port recomputed, and a few port-made O(n^2) loops.
- **Caches LLVM has that the port lacked** (now ported): Function::LibFuncCache (tli_get_libfunc), WithCache
  KnownBits in visitAdd (no-common-bits + both overflow checks), LCSSA's LoopExitBlocks map (lua recomputed exit
  blocks 1.57M times), StructLayout member offsets (dl_struct_offset recomputed them per GEP index: BasicAA's
  DecomposeGEP), StructType's contains-scalable bit, a function's TTI/subtarget (set up per pass before; LLVM's
  TargetIRAnalysis result never invalidates), LLVMContext::MD_* fixed kind ids (md_kind_id("x") interned the name),
  AssumptionCache's per-value lists (`ac_first_for` / `ac_next_for` in assume.goose: walk only V's entries, in
  registration order; every KnownBits query used to scan all of the function's assumption entries), the fixed
  IntegerTypes (ty_int: a slot per width up to 256).
- **Port-made quadratic loops** with a switch of n cases (scaling/switch k 1.5 vs LLVM 1.1): hoistCommonCode's
  UniqueSuccessors and sinkCommonCode's IncomingVals / InstructionsToSink were linear searches where LLVM has
  SetVector / DenseMap / SmallPtrSet; the SCCP edge set's hash used the middle bits of one multiply (long probe
  chains for the edges of one block). `cu_push_unique` is O(n) per insert: fine for small sets, wrong for successor
  or predecessor lists of a big switch (simplifycfg.goose still has a few, used once per fold).
- **ConstantInt::get** went through the generic constant table (hash of a 43-byte Cst, two dependent loads per
  probe): ~200 instructions. ConstantInts of <= 128 bits now have their own table (ci_tab in ir.goose, entries
  inline), like LLVMContextImpl::IntConstants; rebuild_cst_tab skips them.
- **Goose trap: cold-arm callees are GS_NOINLINE.** Goose treats an arm that ends in `return` while the other path
  continues as cold, and a callee used only there (and above the size thresholds) is emitted out of line and
  `GS_NOINLINE` (implementation.md "cold branch"). So `if fast { return helper(...); }` keeps `helper` a call even on
  the hot path. Mark such fast-path helpers `inline fn` (int_pred64, m_cint_pred's scalar path).
- **CallAnalyzer maps**: one shared hash map keyed (analyzer, kind, value); a per-analyzer bit mask of kinds that have
  entries makes lookups in still-empty maps free (LLVM's separate DenseMaps return at once when empty).

## Design debts / things a pass porter must know

- **Ids, not references.** Every entity is an `i32` index; `-1` is none. `vals[v].sub` points into the kind's
  table (`insts`, `blocks`, `globs`, `csts`, `args_parent`). `op(v, k)` / `set_op(v, k, x)` / `push_op` are the
  operand API; `set_op` is `Use::set` (pushes at the head of the new value's use list). `rauw` is LLVM's loop.
  The parser uses `rauw_with_constants`, which re-uniques constant users (`handleOperandChange`).
- **Erase**: passes use `inst_erase_from_parent` (irutil.goose), which also removes the name from the symbol
  table (the raw `inst_erase` doesn't). Value ids are never reused (DESIGN.md §2.3, §8). Code that erases by
  hand must end with `drop_all_refs(v); val_set_dead(v)`, not `vals[v].kind = VK_DEAD`: it frees the operand run
  (reused, so use ids are not stable across an erase) and sets `ops = -1`, so `op()` of a dead value aborts.
- **Operand growth**: `add_op_slot` grows like `PHINode::growOperands` via `grow_ops`, which reproduces
  `growHungoffUses`' use-list effect. Switch (`3n`) and indirectbr (`2n`) growth must call `grow_ops` with their
  own capacity first.
- **Constants are folded on creation** like LLVM: the parser builds constant expressions only through
  constfold.goose (`ce_cast`, `ce_binop`, `ce_gep`, `ce_extractelement`, ...). `c_splat` is ConstantVector::getSplat
  (a scalable splat is a `shufflevector(insertelement ...)` expression, printed `splat (...)`); a null vector of
  pointers is a vector-typed `VK_CNULL`.
- **Metadata**: specialized nodes are `MK_DI` with one slot per schema field (dinfo.goose; integers are
  `MK_INTLIT`, normalized to -1 when equal to the default so uniquing matches). `MK_DIEXPR` is a node without a
  slot, `MK_DIARGLIST` is not a node. Forward references are temporaries overwritten in place; `md_merge_uniqued`
  (end of parse) merges uniqued nodes that became equal, like re-uniquing after RAUW. SlotTracker/TypeFinder walk DI
  operands in LLVM's MDNode operand order (`DIK_OPORDER`), not field order.
- **Debug records** (`dinfo.goose`): `inst_first_dbg(iv)`/`dbgrecs[r].next`. See "Debug records (central)" below.
- **Intrinsics**: all ~16400 intrinsics are known (`func_iid`), with exact attributes and signatures. Re-run
  `tools/build_min_tblgen.sh && python3 tools/gen_intrinsics.py` only when LLVM changes; then rerun
  `tools/gen_iids.py` (IID_* constants are derived from the names table). Big generated tables are hex strings:
  Goose takes minutes to compile array literals with tens of thousands of elements, seconds for one long string.
- **Not parsed yet** (fail loudly): `GenericDINode`, hex float literals (`0x1.8p+1`), most x86 intrinsic call
  upgrades (see autoupgrade_x86.goose for the ported ones), arm/aarch64/nvvm/amdgcn upgrades, `llvm.dbg.addr`,
  ppc_fp128 values that need two doubles.
- **DataLayout inference** only knows x86 triples; other triples fail loudly.
- The IR Verifier: see "The IR Verifier" below.

## The IR Verifier (L1.verifier; verifier*.goose, goose_verify 2026-12-23)

- Port of lib/IR/Verifier.cpp in eight files: `verifier.goose` (module, globals, functions, blocks, instructions,
  printing of values/metadata/types into `errbuf` with the all-metadata slot tracker), `verifier_md.goose`
  (metadata and debug info), `verifier_calls.goose` (calls, attributes, inline asm, musttail), `verifier_intr.goose`
  (visitIntrinsicCall, verifyStatepoint, VP and constrained-FP checks, frame escape, deoptimize CCs,
  noalias.scope.decl, the funclet-token check), `verifier_sig.goose` (the matchIntrinsicType *messages*; it runs only
  after `intrinsics.goose`'s `intr_signature_valid` failed, on the same decoded table), `verifier_tbaa.goose`
  (TBAAVerifier), `verifier_eh.goose` (catchpad/cleanuppad/catchswitch/catchret/cleanupret, sibling unwinds),
  `verifier_conv.goose` (GenericConvergenceVerifier).
- Hooks: opt verifies its input after parsing (`verify_input_module`), `UpgradeDebugInfo` verifies with broken debug
  info allowed and strips it (`autoupgrade.goose`, which also ports `stripDebugLocFromLoopID`), `-passes=verify` is
  `verify_pass`. `odr_uniquing_types` (parser.goose) is opt's `enableDebugTypeODRUniquing` (off with
  `-disable-debug-info-type-map`): it makes identified DICompositeTypes distinct ODR types and turns
  verifyCompileUnits off. A tool that parses IR without it (llc) leaves it false, as LLVM does.
- **Check scoping is the main trap**: `Check` returns from the visit method it is written in. Every
  `visitXMetadata`, `visitDIType`, `visitConstantExpr`, the `VisitDebugLoc` lambda, `visitCallStackMetadata`,
  `visitAliasScopeMetadata`, ... is its own method, so a failed check there must not stop the caller (the goose
  helpers return a bool that callers of those must ignore: `let _ = vf_visit_x(...)`). Only checks written inline
  in visitInstruction / visitIntrinsicCall end those.
- `vf_call_iid` is CallBase::getIntrinsicID (the callee operand's intrinsic even when the call's type differs);
  `vf_typed_iid` is getCalledFunction()-based, for `isa<IntrinsicInst>` / `isa<GCStatepointInst>` / `isa<GCRelocateInst>`.
- Not ported: verifyAMDGPUIntrinsicCall,
  `convert.{to,from}.arbitrary.fp` (fails loudly), the noalias.scope.decl domination check (off by default).
- Globals of all goose files share one namespace: prefix new verifier globals (`vcv_`, `ve_`, `vt_`, `sg_`).
- Parser: when a `!N = !{...}` definition equals an existing uniqued node (it has the placeholder of !N as an
  operand, like `!1 = !{!2}` `!2 = !{!2}`), LLParser's MDTuple::get returns that node, the RAUW of the placeholder
  makes it self-referencing and so distinct, and !1 and !2 are one node (`md_alias_from`, parse_md_def).
- L1.verifier is COMPLETE (408/408, 2026-12-24).
- AutoUpgrade's x86 part is ported in full in `autoupgrade_x86c.goose` (upgradeX86IntrinsicCall in nine chained
  functions upgrade_x86_call..9 because of its size, upgradeX86IntrinsicFunction = x86_upgrade_function, the x86
  cases of UpgradeIntrinsicCall = upgrade_x86_newfn_call); `xc_*` are the IRBuilder<> + ConstantFolder subset.
  UpgradeNVVMAnnotations is in autoupgrade.goose. Not ported: upgradePtrauthInitFiniArrays (AArch64 only).

## Pass infrastructure (L1.dce)

- Files: `passmgr.goose` (pipeline + dispatch), `flags.goose` (cl::opt, errs, value printing for printers),
  `irutil.goose` (CFG, mutation, scratch sets), `instinfo.goose` (instruction/call properties), `domtree.goose`,
  `anaprint.goose`, `tli.goose` + `gen_tli.goose` (`tools/gen_tli.py`), `local.goose` (Local.cpp dead predicates),
  `knownbits.goose`, `demandedbits.goose`, `dce.goose`, `adce.goose`, `bdce.goose`, `gen_passes.goose`
  (`tools/gen_passes.py`), `gen_iids.goose` (`tools/gen_iids.py`, reads `gen_intrinsics.goose`: rerun it when that
  file is regenerated).
- Goose trap: `a[f()]` where `f` grows `a` reads `a`'s bounds before `f` runs ("index out of bounds (length 0)").
  Compute the index into a local first. domtree.goose grows its tables in `dt_compute` only for this reason.
- Goose trap: mutually recursive functions all need `recursive fn`, including the entry of the cycle as seen from
  outside (parse_module_list, not only parse_module_elem).
- Goose trap: a `const u8[:][]` parameter can't take a literal list; declare it `const u8[:][:]`.
- Goose trap: `let X = 3;` is an i64 constant; tables of i32 ids (gen_triple.goose) declare `let X: i32 = 3;` so they
  can be returned and stored as i32 without casts. `let IID_*` are i64: an i32 id compares with them, but a literal
  list of them is `const i64[:]`.
- Goose trap: the checker assumes a slice returned by `tli_name()` may point into tli.goose's tables, so passing it
  to a call that can (re)build them (anything reaching `tli_init`, e.g. emit helpers) is rejected ("shrinks
  tli_state while name is still used"): copy the name into a local `u8[>..]` first.
- `pad` is a keyword (also as a local name).
- TLI covers every triple (tli.goose, see the InstCombine calls section); vector function libraries are not ported.
- computeKnownBits (knownbits.goose) is a full port for integers of any width; what remains fails loudly (see the
  file header). isImpliedCondition (implied.goose) is fully ported, including fcmps (fpclass.goose).
- ADCE perf trap: LLVM's `SetVector::remove` and the IDF priority queue were first ported as linear scans, which
  made ADCE quadratic on `scaling/switch`; membership is now the scratch set and the queue a heap. Integers > 64 bits fail loudly in DemandedBits (KnownBits is any width).
- ADCE/BDCE/DCE salvage debug info like LLVM (ADCE: every dead instruction in reverse order before
  dropAllReferences; BDCE: reverse worklist). Not ported in ADCE/BDCE: `--enable-knowledge-retention`. ADCE
  applies its deleted edges to DT/PDT with an eager DomTreeUpdater and preserves both, as LLVM does.

## CFG analyses and loop canonicalization (domtree, dtu, loopinfo, cycleinfo, breakcrit, loopsimplify, lcssa)

- How to keep a cached tree up to date: change the CFG first, then `dt_apply_updates(fv, DT_DOM, ups)` (or through
  `dtu_begin/dtu_apply_updates/dtu_end`), and return the tree's bit in the preserved set. Pass a tree only if LLVM
  has it (`getCachedResult` = `dt_valid`; `getResult` = `dt_get` first). Recomputing instead gives a different
  child order and different DFS numbers / slow-query counts, which `print<domtree>` shows and passes that walk the
  tree see. Any pass that computes IDFs (mem2reg, ADCE) must call `dt_update_dfs_numbers` like
  `IDFCalculatorBase::calculate` does.
- `dt_dominates_block` mutates the tree (SlowQueries, DFS numbers after 33 slow queries), exactly like LLVM; don't
  call it where LLVM doesn't (use `dt_has_node`/levels for internal checks).
- `tools/fuzz_cfg.py [count] [seed]` compares random CFGs (branches, switches, unreachable regions, PHIs) against
  LLVM through the dominator/post-dominator/loop/cycle printers before and after break-crit-edges, adce and
  loop-simplify, and the `-S` output of loop-simplify, lcssa, break-crit-edges and adce. Run it after touching
  any of these files; 4000 programs ran clean when this was written.
- LoopSimplify/LCSSA fail loudly on: LoopInfo::erase, the exit-merging foldBranchToCommonDest (only when it would
  fold, or when the exiting block has bonus instructions), PreserveLCSSA paths, isGuaranteedNotToBePoison beyond
  constants (simplifyPHINode with undef inputs), setExplicitlyUnknownBranchWeightsIfProfiled.
  simplifyPHINode (ssaupdater.goose) and isSafeToSpeculativelyExecute (loopsimplify.goose) are local partial
  ports; switch to InstSimplify's / ValueTracking's when they land.
- SSAUpdater (ssaupdater.goose): one updater at a time (`ssa_init(ty, name)`, `ssa_add_available_value`,
  `ssa_get_value_in_middle_of_block`, `ssa_get_value_at_end_of_block`, `ssa_rewrite_use(use id)`,
  `ssa_rewrite_use_after_insertions`); inserted PHIs are in `ssa_inserted`. Uses are use ids, which change when a
  user's operand list grows (`grow_ops`): don't hold use ids across adding operands to their user.
- `inst_clone` (irutil.goose) is Instruction::clone: operands, flags, attributes, metadata; no name, no debug
  records, not inserted.
- The loop pass manager is in passmgr.goose/lpm.goose (DESIGN.md §9), with `loop-mssa` (MemorySSA from the
  adaptor, kept up to date by the loop passes) and loop-nest mode (`lnicm`).
- `print<demanded-bits>` prints in instruction order; LLVM's order is a DenseMap's, the test compares sorted lines.
- L1.dce can't be COMPLETE on its own: its exit selector includes tests whose pipelines need simplifycfg, sroa, gvn,
  licm, instcombine, debugify, redundant-dbg-inst-elim, and `--preserve-ll-uselistorder`, plus debug-info parsing.

## mem2reg / SROA (mem2reg.goose, sroa.goose)

- mem2reg ports `NewPhiNodes` (a `DenseMap<pair<unsigned,unsigned>, PHINode*>`) bit for bit (`m2r_pm_*`: LLVM 23's
  linear-probing, tombstone-free DenseMap with the splitmix `mix` hash and rehash after `remove_if`), because PHI
  simplification and the poison-filling loop walk it in bucket order. Keys use `BasicBlock::getNumber`, which is
  now tracked (`block_set_parent` / `block_number` in ir.goose: numbers are assigned from a per-function counter
  when a block's parent changes, exactly like `BasicBlock::setParent`). Any code that moves a block into a
  function must go through `block_set_parent`.
- mem2reg/SROA erase without salvaging (`m2r_erase` = `inst_erase_from_parent`), as LLVM does: records of an
  erased value become poison through the central handleDeletion. `m2r_recs` (from `m2r_collect_records`) is only
  "the records of this function" now; `m2r_dbg_rauw` is a no-op kept for old call sites (rauw does it).
- SROA's IRBuilder (`irb_*`): insertion point, current debug location (set from the insertion instruction, as
  `SetInsertPoint(Instruction*)` does), name prefix (`IRBuilderPrefixedInserter`; a `StringRef` name that is empty
  still gets the prefix, a literal `""` does not: pass `named = false` for the latter), ConstantFolder semantics
  through constfold.goose. Different LLVM builders (rewriter, runOnAlloca's, presplit, `IRBuilder<>`) are the one
  global builder with the prefix reset at each switch; forgetting a reset shows up as `%a.sroa.3.4.` name prefixes.
- SROA scratch: its own 20-slot stamped sets/maps over value and use ids (`sr_*`, slots `S_*` listed in
  sroa.goose). It calls `promote_mem_to_reg`, which uses VM_PASS0/1, VS_PASS0/1, so SROA doesn't use those.
- Partitions are materialized up front (`compute_partitions`) with the partition_iterator's exact advance/end
  logic; the slices don't change while one partition walk runs.
- isSafeToLoadUnconditionally / isDereferenceableAndAlignedPointer are partial ports inside sroa.goose (allocas,
  arguments with dereferenceable, globals, GEP/bitcast/select/addrspacecast recursion, the block scan); calls,
  !dereferenceable loads, byval/sret arguments fail loudly.
- Not ported (fail loudly): assignment tracking (dbg_assign/DIAssignID) in both passes, migrating dbg_value records
  of split allocas, DIArgList locations in SROA debug migration, DW_OP_LLVM_extract_bits fragments.
- Goose trap: two files defining the same function name (`cint_sext`, `cint_is_zero`) is an "ambiguous call" error
  at every caller in *other* files. Prefix pass-private helpers (`sr_`, `m2r_`).
- Process trap: another agent's commit (77b3349) silently deleted sroa.goose and reverted several files while
  resolving a merge; check `git show --stat` of upstream commits that touch your files after a rebase.

## SCCP / IPSCCP (sccp.goose, predinfo.goose, valuelattice.goose, constrange.goose)

- Files: `constrange.goose` (ConstantRange.cpp, whole, on apint.goose's AP: `rg_*`, type `CRange`),
  `valuelattice.goose` (ValueLatticeElement: `vl_*`, type `VL`; merges take `VL&` and return "changed"),
  `predinfo.goose` (PredicateInfo: `pi_reset`, `pi_build(fv)`, `pi_info_for(v)`, `pi_constraint(info)`),
  `sccp.goose` (solver `sc_*`, `sccp_run(fv)`, `ipsccp_run(m, func_spec)`). Facts: knowledge/llvm/sccp.md.
- One solver at a time: `sc_init()` bumps the epoch of the per-value `ScRec` table. Lattice elements live in
  `sc_vls` and are addressed by index; the Goose trap "`a[f()]` where f grows a" bites here, so read them via
  `sc_gv(v)` / `sc_vsv(v)` / `sc_gsv(v, i)` (index computed first), never `sc_vls[sc_gvs(v)]`.
- Debug records: rauw and erasing keep them up to date centrally (see "Debug records (central)").
- Function specialization (FunctionSpecialization.cpp, with CodeMetrics and the TTI code-size model) is not
  ported. `ipsccp` enables it by default; we fail loudly only when a function passes `isCandidateFunction`,
  has an executable direct call site that passes a candidate constant to an interesting argument (or is
  recursive with pointer arguments), and an over-estimate of its code size reaches 500. That still trips on
  real programs (sqlite3's vxprintf, lua's lua_replace, SPASS), although LLVM's output there equals the
  no-specialization output: porting the specializer's cost model is the next step for `-O2`.
- `ipsccp<func-spec|no-func-spec>` is parsed; `no-func-spec` skips the check.
- Changes in shared files: cfold.goose (FlushFPConstant/denormal modes from `denormal_fpenv` for FP binops
  and fcmp, Dynamic without a context instruction; constrained fcmp/fcmps folding; FoldBitCast for
  vector->scalar and element-count-changing vector bitcasts; scalable GEP source types are not folded;
  uniform loads need size == store size), datalayout.goose `dl_gep_stride` (vector elements use the store size;
  used by cfold and vt), flags.goose (`-use-constant-*-splat=false` accepted, `=true` fails loudly).

## InstSimplify and the value-tracking analyses (L1.instsimplify)

- Files and entry points, all usable by later passes (instcombine, early-cse, gvn, sccp, simplifycfg):
  - `instsimplify.goose`: `simplify_instruction(iv)`, `simplify_inst_with_ops`, `simplify_binop`, `simplify_cmp`,
    `simplify_with_op_replaced`, `instsimplify_run`. Query = `SQ { cxt, undef }`; recursion operands live on the
    global `is_ops` stack (mark/resize), because Goose can't keep growable locals across recursive calls.
  - `pm.goose` (PatternMatch: `m_apint`, `m_not`, `m_minmax` → `mm_a/mm_b`, `m_logical` → `lg_a/lg_b`; copy the
    globals before recursing), `vt.goose` (isKnownNonZero, isKnownToBeAPowerOfTwo, isKnownNonEqual,
    ComputeNumSignBits, dominance helpers, getUnderlyingObject(s), stripAndAccumulateConstantOffsets → `vt_off`,
    matchSelectPattern, computeConstantRange), `poison.goose`, `knownbits.goose`, `fpclass.goose`
    (computeKnownFPClass: `known_fp_class(v, interested, fmf, depth)`, `known_fp_class_de`,
    `cannot_be_negative_zero`, `is_known_never_nan/_infinity/_inf_or_nan`, fcmpImpliesClass/fcmpToClassTest,
    ConstantFPRange subset `fpr_*`), `assume.goose` (AssumptionCache), `implied.goose`
    (`implied_condition`, `implied_condition_v`, `implied_by_dom_condition`), `constrange.goose` (ConstantRange, any width; crange.goose's 64-bit CR is BasicAA's only),
    `cfold.goose` (Analysis/ConstantFolding with a DataLayout), `fpu.goose` (exact IEEE arithmetic).
  - Context: analyses read the context instruction from the global `kb_cxt`; DT from `dt_get(fv, DT_DOM)`.
    `sq_no_dt` / `sq_no_ac` / `sq_no_tli` (vt.goose) model a SimplifyQuery without DT/AC/TLI (SCCP uses them).
  - Denormal modes come from `denormal_fpenv` (`fn_denormal_mode`); constant folding still fails loudly on it.
- Integers are arbitrary-width everywhere in InstSimplify/ValueTracking/KnownBits/ConstantRange/constant folding
  (apint.goose, DESIGN.md §10). In new code use `ci_ap(c)` (AP of a ConstantInt of any width), `c_int_ap(ty, AP)`,
  `m_specific_int_apv`; `ci_val` still fails loudly above 64 bits and is only right where LLVM takes
  `getZExtValue()`. `m_specific_int(v, u64)` has LLVM's `uint64_t` semantics (no truncation of the constant).
  Still 64-bit (fail loudly): DemandedBits, GEP offset accumulation (index widths > 64), crange.goose's `CR`
  (BasicAA only). Demanded-element masks are APs (any vector length; see "Vector infrastructure" below).
- FP call folding (cfold.goose, DESIGN.md §11): math intrinsics and libcalls through the host libm, exact
  rounding/fma/scalbn/fptoi.sat/frexp. Not ported (fail loudly): canonicalize, constrained-FP rounding and
  arithmetic, fp128 `log`/`logl` (logf128), remainder, nextafter/nexttoward, nvvm/amdgcn/wasm intrinsics,
  scalable-vector calls, byte-typed vector bitcasts.
- Not ported (fail loudly): scalable-vector call folding; non-integral address spaces; vscale_range;
  gc.relocate, load.relative, capture tracking; ConstantFPRange for x86_fp80/fp128/ppc_fp128.
- Goose traps met here: `self` is a keyword; a `fn` returning two values must `let a, b = f(); return a, b;`
  (not `{ f() }`); name clashes across modules (apfloat's FC_NAN vs FPClassTest → `FCL_*`).
- Perf: no `@opt -passes=instsimplify` perf benchmark exists. Timed by hand: straightline n4000/n16000/n64000 took
  0.026/0.037/0.062 s (LLVM 0.031/0.045/0.099 s), so it scales linearly.

## Vector infrastructure: vector-typed ConstantInt splats, long vectors, vector call folding

- `-use-constant-int-for-fixed-length-splat` / `-use-constant-int-for-scalable-splat` (Constants.cpp cl::opts) are
  read in opt.goose *before* parsing (`cl_ci_fixed_splat`, `cl_ci_scalable_splat` in ir.goose): the parser builds
  constants through ConstantVector::get/getSplat, so the representation is decided at parse time. With a flag,
  `c_aggregate` (ConstantVector::getImpl, fixed) and `c_splat` (getSplat, fixed and scalable) turn a splat of one
  non-zero integer ConstantInt into `c_int_vec`: a `VK_CINT` whose type is the vector and whose payload is the
  element's value. Zero stays `zeroinitializer`; ConstantByte splats (VK_CINT of a byte type) are not affected.
  Width of a CINT is always `ty_bits(ty_scalar(vals[v].ty))` (cst_hash/cst_eq, cint_sext, ap_from_cint, put_cint).
- Rule for porters: port `isa<ConstantInt>` / `dyn_cast<ConstantInt>` / `m_ConstantInt` as `kind == VK_CINT`
  *without* a `!ty_is_vector` guard, and build results with `c_int_ap(ty, ..)` / `c_int_ty` (ConstantInt::get(Ty),
  a splat for vector types). Keep the guard only where LLVM also has one (e.g. accumulateConstantOffset's
  `getType()->isIntegerTy()`). Fixed so far: m_ConstantInt, cf_is_cint (ConstantFold binop/icmp/extract/insert),
  FoldBitCast (vector CI -> FP/byte vector), SCCP getConstantInt and getExpressionForConstant, GEP
  hasAllConstantIndices, dyn_castNegVal, getFlippedStrictnessPredicateAndConstant, m_CheckedInt,
  foldICmpInstWithConstant's select case, processUMulZExtIdiom, SROA foldPHINodeOrSelectInst, isNotOneValue,
  isNotMinSignedValue, isGuaranteedNotToBeUndefOrPoison, PHITransAddr, Reassociate, shuffle masks
  (getShuffleMask via getAggregateElement). Not reviewed (scalar by construction, or other owners' files):
  cvp/lvi/jt (`jt_is_cint`), simplifycfg `get_constant_int`, memcpyopt/dse lengths, simplify_libcalls sizes.
- Whole-corpus sweeps with both flags (`--extra='-use-constant-int-for-fixed-length-splat
  -use-constant-int-for-scalable-splat'`): instsimplify, instcombine, sccp, gvn, reassociate: 0 differs, 0 crashes
  (2026-11-09). Use that sweep after touching any isa<ConstantInt> site. `--with-test-flags` sweeps before -> after
  this work (identical runs; 0 differs and no identical -> other in all): instsimplify 8072 -> 8147, sccp 8098 ->
  8172, gvn 8054 -> 8131, memcpyopt 8142 -> 8208 (of 10034), instcombine `--per-function` 75656 -> 78329 (of
  96729). Speed unchanged (instcombine on scaling/straightline ~2.2x LLVM, k 1.05 vs 1.10).
- Demanded-elements masks are APs (`AP`, apint.goose `de_get`/`de_scalar`): computeKnownBits (`kb_compute`),
  isKnownNonZero (`ikz`), isKnownNonEqual, ComputeNumSignBits (`ncsb`), computeKnownFPClass (`kfc_compute`),
  getShuffleDemandedElts, the X86 intrinsic callers. Width = the fixed vector's element count, `APInt(1, 1)` for
  scalars and scalable vectors; `de_get` returns false past the width. SimplifyDemandedVectorElts already was AP.
  For <= 64 lanes an AP is a register value, so this costs nothing measurable.
- ConstantFoldScalableVectorCall is ported (convert_from_svbool, get_active_lane_mask, interleaveN splats,
  trivially-vectorizable intrinsics on splat operands); ConstantFoldFixedVectorCall gained get_active_lane_mask,
  arm.mve.vctp*, vector.extract, vector.insert (LLVM's `I - IdxN` wraps for I < IdxN, so a non-zero index never
  folds) and vector.interleaveN. Still loud: vector.deinterleave, wasm.dot, byte-vector bitcasts.
- ppc_fp128 arithmetic/classification (APFloat's DoubleAPFloat) is still not ported: see
  knowledge/llvm/instsimplify-and-value-tracking.md for what it would take.

## Memory analyses (aa, memoryssa)

- API and data layout: DESIGN.md §8.6. Call `aa_begin(fv)` before any AA query (it also sets `tli_cur_fn` and
  computes the DT). Every query takes an AAQueryInfo `q` (`aq_push`/`aq_pop`, stack order); use one `q` for what
  LLVM does with one BatchAAResults, a fresh one per query where LLVM uses `AAResults::alias(...)` directly
  (`aa_*_simple`). Results depend on this (assumption-based PHI caching).
- `get_underlying_object` must be called with 10 (MaxLookupSearchDepth); vt.goose/instsimplify still pass 6 in a
  few places (reported to the instsimplify owner).
- AA files keep private stamp sets (`aautil.goose` `SS_*`) so they never touch the pass scratch slots of
  irutil.goose; a pass may hold any VS_/VM_ slot across AA queries.
- MemorySSA: one instance (`mssa_fn`); `mssa_get(fv)` builds; invalidated by `invalidate_function` unless the
  pass preserves `A_MEMORYSSA` and `A_DOMTREE` (AAManager is stateless: only `invalidate<aa>` abandons it, which
  is the preserved set `PA_ALL & ~A_AA`). A pass that keeps it updates it through mssaupdater.goose (DESIGN.md
  §8.6: the whole MemorySSAUpdater except updateForClonedLoop). GVN's MemoryDependenceAnalysis is memdep.goose.
- Not ported (fail loudly or absent): separate_storage assumptions in BasicAA, APInt widths over 64 bits,
  `!callback` metadata in the CallGraph, MemorySSA's loop constructor, the
  `scev-aa`, `objc-arc-aa`. EarliestEscapeAnalysis and the CFG reachability with LoopInfo/CycleInfo are ported
  but no printer exercises them (first checked by DSE/MemCpyOpt).
- Printer issues seen in the sweeps (not AA bugs): `errs_inst` numbers metadata like a function-local SlotTracker;
  LLVM uses a module-wide one (`ShouldInitializeAllMetadata`) when the instruction has an MDNode operand
  (`llvm.read_register(metadata !1)` prints `!1` in LLVM, `!0` here). The parser now prints LLVM's debug-info
  warnings (see Sweeps).
- Goose: `block` is a keyword (MemoryAccess's field is `bb`); helper names collide across modules, so every AA
  helper has a prefix (`aa_ bas_ ml_ ct_ cfr_ ss_ tb_ sna_ gm_ cg_ mssa_ ma_ mphi_ cw_ mo_ pta_`).
- DataLayout now caches StructLayout per type (dl_struct_layout; cleared by dl_reset/dl_set_spec), and attribute
  sets carry a bitmap of their enum kinds (aset_find of an absent kind is O(1)); both were the top of the aa-eval
  profile.

## ScalarEvolution (scev.goose, scev_create, scev_range, scev_btc, scev_pred, scev_eval, scev_lt, scev_guards, scev_print)

- Layout and conventions: DESIGN.md §8.7. Every function in these files is `recursive fn` (one cycle, like LLVM's).
  A function with a growable local can't be in the cycle: use the mark-based scratch stacks.
- Goose trap: `ss[b] = f(...)` where `f` may shrink `ss` is rejected; bind the call result first.
- Goose trap: `var x = -1;` is an i64; SCEV ids are i32 (`var x: i32 = -1;`).
- Order traps found by the port (all verified against opt): `AddRec->getNoWrapFlags(ComputeFlags(...))` evaluates
  ComputeFlags first (it adds flags to the AddRec through its range computation); loop guards erase an entry
  before re-rewriting it; nested sequential-min/max deduplicators have their own SeenOps; computeKnownBits without
  a context uses the instruction itself (`safeCxtI`); getConstantMultiple allows ephemeral assumptions.
- Fails loudly: createAddRecFromPHIWithCasts (casted-PHI predicated rewrites), sizeof of aggregates with scalable
  vectors, scalable allocas; ValueTracking gaps it relies on (vectors > 64 lanes, pext/pdep, ...).
- Not ported: PredicatedScalarEvolution, `verify<scalar-evolution>` (accepted, prints nothing: LLVM only prints on
  a mismatch), forgetAllLoops.
- A cached ScalarEvolution now follows IR changes like LLVM's: ir.goose's `val_set_dead` / `rauw` call
  scev_note_erase / scev_note_rauw while `sc_valid` (SCEVCallbackVH / SCEVUnknown callbacks; rauw notifies before
  the uses change, as Value::doRAUW does). So a pass that erases or RAUWs values while ScalarEvolution is cached
  (every loop pass, and any function pass after one until invalidation) pays a hash lookup per value and real
  forget work for mapped values. Passes that change instructions in place (setOperand, setPredicate) must call
  the forget functions themselves, exactly where LLVM does: SCEV is not told otherwise.
- Dispositions are erased per SCEV (LoopDispositions.erase(S)) through a per-node disposition generation plus a
  cache epoch (scev_eval.goose `sc_ldisp_erase`); forgetBlockAndLoopDispositions(V) is exact now.
- SCEVUsers does not record constant operands (registerUser): forgetting a constant must not forget every
  expression containing it. BECountUsers entries name the BTC instance (its first exit entry), so a stale entry no
  longer forgets a recomputed BTC.
- `-goose-scev-trace` (development only) prints ValueExprMap insertions/erasures, forgets and RAUW callbacks.
- The function names use the prefix `sc_`, which SCCP also uses for a few helpers (`sc_alist_set`, ...): check for
  a clash before adding one.
- `tools`: /tmp scripts were used to sweep `print<scalar-evolution>` over the corpus in parallel (compare stdout+
  stderr with LLVM's for every file); worth turning into a harness command.

## InstCombine (ic*.goose)

- Layout, conventions and how to add a fold: DESIGN.md §12. Everything is in `namespace ic;` because common
  helper names (`has_nsw`, `opcode_name`, `minmax_pred`) collide with global functions of other files.
- Development tools: `tools/ic_failures.py [globs]` summarizes the first error of each failing InstCombine test
  from `.harness-out` (run a `check` first); `opt -goose-ic-lenient` makes unported visitors no-ops (never use
  it for real output: it can be wrong) to find tests that only need already-ported folds.
- The DomConditionCache (domcond.goose) hooks into knownbits/vt/fpclass behind `dc_active`; other passes
  never set it. Keep `kb_cxt` set right before each ValueTracking call: InstSimplify and other helpers overwrite it.
- Names: set them on unattached instructions freely (stored, registered at insertion by `ic_register_name`);
  never pass a `val_name(...)` slice to `set_name` directly when the target may grow the string pool (copy it).
- Fixed in shared code on the way: TLI size_t is now the DataLayout index size of AS 0 (`tli_sizet_bits`,
  was a constant 64); `ac_register_assumption` / `ac_update_affected` (assume.goose) for assumes created or
  changed by a pass.
- Not ported / known gaps (fail loudly): OptimizePointerDifference, LibCallSimplifier, salvaging
  debug info (erasing an instruction used by a debug record), dropDroppableUses when sinking, AliasScopeTracker,
  LowerDbgDeclare, the !annotation copy, branch-weight updates, visitFDiv's sin/cos -> tan (needs BuildLibCalls'
  hasFloatFn/emitUnaryFloatFnCall), MDNode::getMostGenericFPMath of two different nodes, convertFSqrtDivIntoFMul
  with more than two R1/R2 instructions (SmallPtrSet big-mode order).
- FP visitors (ic_fp_addsub.goose, ic_fp_muldivrem.goose, ic_demanded_fp.goose): visitFNeg/FAdd/FSub with
  FAddCombine (FAddendCoef as a small value struct, addend tables in globals), visitFMul/FDiv/FRem with every helper,
  foldFBinOpOfIntCasts, SimplifyDemandedFPClass whole (`sd_fp_class(i, opno, demanded, cx, depth) -> bool, KFC`;
  the SimplifyQuery context is the `cx` parameter, set into kb_cxt before each ValueTracking call; Builder
  InsertPointGuard = sdf_guard_begin/end). FP builders in ic_builder.goose: `icb_fbinop_fmf`, `icb_fneg_fmf`,
  `ic_new_fbinop_fmf`, `ic_new_fneg_fmf`, `icb_*intrinsic_fmf`, `icb_fcmp_fmf` (pass `fmf_of(src)` for an
  FMFSource). `is_fp_math_operator` includes fptrunc/fpext/uitofp/sitofp (LLVM 23 FPMathOperator).
  `tools/fuzz_ic_fp.py [count] [seed] [--vec]` is a differential fuzzer for FP binops/fneg/fcmp/select with random
  FMF and nofpclass returns (6000 scalar + 2000 vector programs clean when written). Per-function instcombine sweep:
  28401 -> 60593 identical over this work (with the memory/calls agents), no identical -> differs; the
  simplify-demanded-fpclass*/nofpclass tests: 2444/2569 functions identical, the rest stop at LibCallSimplifier
  and canonicalize folding.
- Traps found on the way: `IRBuilder<> B(&I)` (foldFDivConstantDivisor's copysign) uses a ConstantFolder, which
  never folds intrinsics, and its instruction is not added to the worklist (`irb_insert_before`);
  FMaxMin_match binds the *fcmp's* operands and uses the inverse (not swapped) predicate when the select arms are
  reversed (ic_select's sl_ord_or_unord_fminmax had both wrong: minnum operand order differed).
- Perf: not measurable yet (`tests/perf/scaling/straightline/*` has an `@perf: opt -passes=instcombine` line,
  but it stops at the unported `xor` visitor). Known linear scans to revisit when it matters: removing an
  entry from the deferred worklist, DeadEdges, DomConditionCache dedupe per value, the cast TypeEvaluationHelper
  visited map, the Negator cache (all small in practice).

- and/or/xor (ic_andorxor.goose): a port of the whole of InstCombineAndOrXor.cpp in file order, plus
  recognizeBSwapOrBitReverseIdiom/collectBitParts (Local.cpp; the BitPart map is a linear table `bp_ents`, entries
  created before recursing as in the std::map), decomposeBitTest (the ICmp part is ic_compares'
  icc_decompose_bit_test_icmp), isKnownInversion, matchSimpleRecurrence, foldAndOrOfSelectUsingImpliedCond
  (InstCombineSelect.cpp), Constant::mergeUndefsWith (`ao_merge_undefs_with`). Exported for other visitors:
  `fold_and_or_of_icmps`, `fold_boolean_and_or`, `fold_logic_of_fcmps`, `fold_xor_of_icmps`, `fold_not`,
  `sink_not_into_logical_op`, `sink_not_into_other_hand_of_logical_op`, `match_bswap_or_bitreverse`,
  `convert_or_of_shifts_to_funnel_shift` (also used by SimplifyDemandedBits now), `fold_disjoint_or`,
  `fold_casted_bitwise_logic`, `insert_range_test`, `fold_binop_of_displaced_shifts` (moved here from ic_addsub).
  getMaskedTypeForICmpPair's outputs are the globals `mk_*`: copy them before calling it again.
  Still loud: setExplicitlyUnknownBranchWeightsIfProfiled in reassociateBooleanAndOr (profiled functions),
  shufflevector of constants in foldIntegerPackFromVector, APFloat negation of ppc_fp128.
- memory/GEP/vector (ic_loadstorealloca.goose, ic_combining.goose, ic_vectorops.goose, loads.goose,
  memorybuiltins.goose): InstCombineLoadStoreAlloca.cpp and InstCombineVectorOps.cpp whole, in file order; the
  InstructionCombining.cpp visitors for GEP, alloc sites, free, switch, extractvalue, landingpad, freeze and
  foldVectorBinop (ic_common's `fold_vector_binop` forwards to `fold_vector_binop_impl`). Shared pieces:
  loads.goose (global: `ld_safe_to_load_unconditionally(_ty)` on top of speculate.goose's spec_deref_aligned,
  `ld_find_available_loaded_value(li, q, max)` + `ld_is_load_cse`, `ld_is_bit_or_noop_ptr_castable`),
  memorybuiltins.goose (global: `mb_alloc_data`, `mb_allocation_family` (families generated into gen_tli.goose by
  tools/gen_tli.py), `mb_initial_value_of_allocation`, `mb_reallocated_operand`, `mb_get_alloc_size`,
  `mb_get_object_size` = ObjectSizeOffsetVisitor in all four modes, `mb_lower_object_size_call` (static path),
  `mb_memloc_for_dest`), builders in ic_builder.goose (`icb_load_like/icb_aligned_load/icb_aligned_store/icb_alloca/
  icb_extract_value/icb_insert_value/icb_extract_element/icb_insert_element/icb_shuffle(1)/ic_new_shuffle(1)/
  icb_phi/icb_bit_or_pointer_cast/icb_type_size`), `ic_sdve(v, demanded, allow_multi)`, `lsa_copy_metadata_for_load`
  (copyMetadataForLoad with copyNonnull/RangeMetadata), `lsa_get_or_enforce_known_alignment`, `inst_copy_all_md`.
  AA: `ic_aa_ensure()` calls aa_begin once per InstCombinePass run; FindAvailableLoadedValue uses one BatchAA
  query context per load (aq_push/aq_pop).
  Masks of shufflevectors are runs in `ints`; every fold copies a mask into a local array before creating
  instructions (`sv_mask`, `shuf_mask_copy`) because creating a shuffle appends to the pool.
  Still loud: ObjectSizeOffsetEvaluator (dynamic objectsize) and findLoadOffsetRange (objectsize of a loaded
  pointer), getAllocSize of strdup-like calls (GetStringLength), visitAllocSite of a removable alloca that debug
  records describe (ConvertDebugDeclareToDebugValue), mergeDIAssignID, getMostGenericTBAA of different tags in
  AAMDNodes::merge, the ptrauth `llvm.protected.field.ptr` load/store folds, tryEnforceAlignment of a thread-local
  global. The memory unit's remaining failures are LibCallSimplifier/memory intrinsics (InstCombineCalls.cpp).
  Shared fixes found by the per-function sweep (all in knowledge/llvm/instcombine.md): ic.goose
  handleUnreachableFrom erased the whole block when started at the terminator; canRewriteGEPAsOffset's phi check;
  stripPointerCasts follows `returned` arguments; non-integral (`ni:`) = unstable representation (load folding, GEP
  folding to inttoptr); top-level ComputeNumSignBits without the DomConditionCache (vt `num_sign_bits` at depth 0;
  `ncsb_q` keeps it for computeOverflowForSigned*); unnamed_addr is `Glob.unnamed == 2`; isStaticAlloca's inalloca
  bit is `Inst.bits & 1`; dereferenceable arguments are not "can be null" in null_pointer_is_valid functions; byte
  all-ones/zero constants; array counts print unsigned; no constant GEPs of scalable source types.
  Per-function sweep `--passes instcombine`: 21403 identical / 2 differs before (main at 6a83260) -> 44866 identical
  / 0 differs (with the select/phi, FP and calls ports landing at the same time).
- select/phi (ic_select.goose, ic_phi.goose, ic_demanded_elts.goose): InstCombineSelect.cpp and InstCombinePHI.cpp
  whole, in file order, and SimplifyDemandedVectorElts (entries `ic_simplify_demanded_vector_elts(v, demanded, depth,
  allow_multi) -> i32, AP` and `ic_simplify_demanded_vector_elts_root`). matchSelectPattern with a CastOp
  (lookThroughCast) and SelectPatternResult::Ordered are local to ic_select (`sl_match_select_pattern_cast`,
  `sp_ordered` set by vt's FP path). visitPHINode's PredOrder map is per InstCombinerImpl: `ic_phi_reset_pred_order()`
  runs at the start of every iteration (ic.goose). The select-arm known-bits fold needs a CondContext: knownbits.goose
  `kb_cc_cond/kb_cc_invert/kb_cc_aff` (consulted by kb_from_context and kfc_from_context, cleared around phi
  recursion in computeKnownBits/computeKnownFPClass; isKnownNonZero/isKnownToBeAPowerOfTwo/ComputeNumSignBits/
  isKnownNonEqual phis fail loudly under a CondContext via `kb_cc_check_phi`). simplifyWithOpReplaced's DropFlags
  vector is `swo_drop_on/swo_drop` in instsimplify.goose. setExplicitlyUnknownBranchWeightsIfProfiled is
  `ic_set_unknown_branch_weights_if_profiled` (ic_builder.goose; entry count > 0 -> !{!"unknown", !"instcombine"}).
  Shared fixes found once selects/phis ran: matchSymmetricPhiNodesPair (was a stub), foldBinOpOfSelectAndCastOf-
  SelectCondition arms were swapped, the Negator's swapped select must stay unnamed (Builder.Insert names it ""),
  Constant::containsUndefElement excludes poison, `(mul (div exact X, C0), C1)` checks every lane (m_CheckedInt).
  Checked with tools/ic_func_sweep.py (per function, all InstCombine tests: 0 differ) and a select-heavy variant of
  tools/fuzz_ic.py (8000 scalar + vector cases, 0 differ).
- Matcher traps found by the per-function sweep (also in knowledge/llvm/instcombine.md): `m_ConstantInt(uint64_t&)`
  matches splat vectors (fixed in ic_shifts, ic_casts canEvaluateZExtd, ic_demanded's packed-element select);
  `m_Power2/m_NegatedPower2/m_LowBitMask(const APInt*&)` allow poison lanes; fcmpToClassTest's LookThroughSrc
  defaults to true (fpclass.goose `fcmp_to_class_test` now passes true; it takes the scalar APFloat constant, the
  `Value*` overload is `ao_fcmp_to_class_test_v`); Constant::isElementWiseEqual accepts a poison compare.
- Loose end from earlier agents: many `is_op(...)` call sites in instsimplify.goose/vt.goose may still let
  BinaryOp/Cast matchers match constant expressions (LLVM 23 matchers match instructions only). ic_andorxor uses
  `bo`/`is_inst_op` throughout; the instsimplify sweep is clean, so no case is known to be wrong yet.
- Testing tools: `tools/ic_func_sweep.py [globs] [--passes P]` splits every test file into one-function modules
  (llvm-extract) and compares each with LLVM, so files that stop loudly in one function still test the others
  (~2 min for all InstCombine tests); `tools/fuzz_ic.py [count] [seed] [--vec] [--intr]` is a random differential
  fuzzer for integer/bitwise IR. Run both after touching ic_*.goose.
- annotateAnyAllocSite (ic_visit_misc.goose): the allocalign part is ported (LLVM runs it on every call, not only
  on allocation functions); TLI allocation functions and allocsize still fail loudly. Calls with a
  `"modular-format"` attribute fail loudly (optimizeModularFormat was silently skipped).

## Debugify (debugify.goose)

- `debugify`, `check-debugify` (module passes), opt's `-enable-debugify`, `-strip-debug`, `-debugify-quiet`,
  `-debugify-level`, `-debugify-atoms`. DI nodes are built slot by slot like the parser stores them (defaults left
  unset so uniquing matches). `-debugify-each` and the original-debuginfo mode fail loudly.
- Sweeps: `debugify` and `debugify,check-debugify --analysis` identical on all 7595 files;
  `debugify,{sroa,dce,early-cse},check-debugify` 0 differs. `debugify,simplifycfg` still has 42 silent differs:
  SimplifyCFG drops or misplaces debug records in several folds (e.g. records of erased instructions,
  speculation order) — a SimplifyCFG debug-record task, not debugify.
- Debug records now have block trailing records (dinfo.goose `block_trail`, LLVM's DbgMarker at end()): erasing a
  block's last instruction keeps its records, and the next instruction appended to the block (block_append_inst)
  adopts them. ConstantFoldTerminator's new branch adopts the old terminator's records (cfgutil
  cu_create_br_before). Together these fixed 57 of the 99 `debugify,simplifycfg` differs.

## EarlyCSE (earlycse.goose, mssaupdater.goose, instident.goose, salvage.goose, knowledge.goose)

- Design: DESIGN.md §13. Facts: knowledge/llvm/early-cse.md.
- `-earlycse-debug-hash` is accepted and ignored: it only changes hashing under `#ifndef NDEBUG`, and the LLVM we
  compare with is a release build. The tests that pass it check release behaviour.
- `simplify_instruction` is called on every instruction (EarlyCSE does, InstSimplifyPass only on used ones), so
  InstSimplify must not choke on stores, branches or void calls.
- The sweep that found every silent mismatch here: run LLVM's and our opt with one pipeline on every
  `tests/imported/llvm/Transforms/*/*.ll`, canonicalize both with llvm-as|llvm-dis, compare (16 parallel jobs,
  ~20 s). `./harness/run sweep` now does this; run it after touching instsimplify, cfold or vt.
- Not ported (fail loudly): combineMetadataForCSE for `!fpmath`/`!captures` that differ, DIAssignID, `!mmra`,
  `!memprof`, `!callsite`, `!prof`, `!callee_type`; GEP offsets with index widths over 64 bits; dbg_assign address
  salvaging. TTI.getTgtMemIntrinsic is false (x86 and the default target have no target memory intrinsics).
- Trap: `msu_remove_memory_access` is recursive (through tryRemoveTrivialPhi), so its PhisToCheck set lives on the
  global `msu_check` stack with a mark, not in a local growable array.

## SimplifyCFG and the TTI (simplifycfg, cfgutil, speculate, profdata, tti, tti_x86)

- Reusable entry points: `cu_*` in cfgutil.goose (set `cu_dtu` + `dtu_begin` when a DomTreeUpdater is wanted;
  `cu_dead_ba` holds destroyed BlockAddresses), `spec_safe(i, cxt, use_ac)`, `pd_*`/`swp_*`, and the TTI:
  call `tti_init_function(fv, module)` at the start of a pass, then `tti_instruction_cost(i, kind)`,
  `tti_arith_cost`, `tti_cast_cost_i`, `tti_cmpsel_cost_i`, `tti_memory_op_cost_i`, `tti_intrinsic_cost(_args)`,
  `tti_is_type_legal`, `tti_branch_mispredict_penalty`, ... (all dispatch on `tti_kind`).
- X86 TTI: see "X86 TTI and print<cost-model>" below.
- opt applies -mcpu/-mattr to every function as "target-cpu"/"target-features" attributes (opt.goose
  `set_function_attributes`, codegen::setFunctionAttributes) — this shows up in the printed IR.
- Debug records: insertion, moves and splices go through the central head-bit API (see "Debug records
  (central)"); the old local compensation (`scf_adopt_records`, `cu_splice_before_dbg`, `cu_prepend_records`) is
  gone. Record cloning (bonus instructions + RemapDbgRecordRange, the folded branch, threading's SrcDbgCursor),
  simplifyUnreachable's flush/drop and salvaging in RecursivelyDeleteTriviallyDeadInstructions are ported.

## Sweeps (`./harness/run sweep`, 2026-11-08: every round-tripping corpus file, ~7750)

Silent mismatches (`differs` + `bad-ir`) per pipeline, before and after the sweep-fix round; `failed` (loud) are
not counted. Rerun after touching a shared file (ValueTracking, constant folding, printers, the parser).

| Pipeline | before | after |
| --- | --- | --- |
| `instsimplify` | 2 (21 earlier the same day) | 0 |
| `print<scalar-evolution>` --analysis | 4 | 0 |
| `print<demanded-bits>` --unordered | 154 | 0 |
| `aa-eval` (basic-aa / default / tbaa,scoped-noalias-aa,basic-aa, `-print-all-alias-modref-info`) | 4 | 0 |
| `print<memoryssa>`, `print<memoryssa-walker>`, `print<loopnest>` | 4 each | 0 |
| `print<domtree>`, `print<postdomtree>`, `print<loops>`, `print<cycles>` | 3 each | 0 |
| `sccp`, `ipsccp`, `ipsccp<no-func-spec>` | 4 each | 0 |
| `bdce` | 1 | 0 |
| `dce`, `adce`, `mem2reg`, `sroa`, `sroa<modify-cfg>`, `break-crit-edges`, `loop-simplify`, `lcssa`, `sroa,sccp`, `mem2reg,instsimplify`, `bdce,adce,dce`, `loop-simplify,lcssa,print<scalar-evolution>` | 0 | 0 |

What they were:
- stderr diagnostics (every analysis printer): the parser's debug-info warnings were missing or short
  (`ignoring debug info with an invalid version (0) in <file>`, the Verifier's `inlinable function call ... must
  have a !dbg location` + instruction, `ignoring invalid debug info in <file>`); x86 subtarget warnings for
  unknown `target-features` (subtarget.goose: printed when a pass first asks for TTI/AssumptionCache, see
  knowledge/llvm/tools-and-flags.md). Unknown `target-cpu`/`tune-cpu`/`-mcpu` names fail loudly. Printing the
  Verifier's instruction numbers the module's metadata, so it must reset all slots afterwards
  (`slots_reset_all`), or the stripped debug metadata keeps its numbers in the final printout.
- DemandedBits: its DeadUses lived in scratch slot VS_ANA1, which ValueTracking (poison.goose, getUnderlyingObjects)
  also uses during the known-bits queries: uses came out dead (0x0). Now private stamped arrays. Non-integer
  operands print the DataLayout size (pointers are 32 bits under `p:32`).
- SCCP erased folded math libcalls (`log(1.0)`): its wouldInstructionBeTriviallyDead has no TLI, so
  `local_have_tli` must be off too, not only `sq_no_tli`.
- InstSimplify: `"align"(ptr, A, Off)` assume bundles imply non-null (assumeBundleImpliesNonNull); x86 SSE cvt
  intrinsics don't fold a vector-typed ConstantFP (`zeroinitializer`, FP splats). The FP-vector null from
  `c_null`/`c_splat` (LLVM's getNullValue/getSplat: a ConstantFP) is now a VK_AGGZERO with `flags = 1`, distinct
  from the ConstantAggregateZero that `c_aggregate` makes of all-zero elements (`c_is_vector_cfp`).
- bdce (freeze-signedness-missed.ll) was the same DeadUses clobbering.
- After rebasing onto salvageDebugInfo (salvage.goose), `instsimplify` showed 1 new `differs`: zext salvaging
  wrote `DW_ATE_unsigned_char` (8) for `DW_ATE_unsigned` (7). Fixed.

## Multi-pass pipeline sweeps (`tools/pipeline_sweeps.sh`, 2026-11-12)

Single-pass sweeps miss bugs that need IR shaped by an earlier pass, or state kept between passes (analysis caches,
symbol-table counters, debug records). `impl/goose/tools/pipeline_sweeps.sh [-k N]` runs 14 O2-like fragments over
the corpus (whole file, and "split": every top-level pass in its own `function(...)` adaptor), tests/perf/compile
(whole program and `--per-function`, `instcombine<no-verify-fixpoint>`), each also under `debugify`. Takes ~1.5 h.

Silent mismatches (differs + bad-ir), first recorded run → now; every cell is 0 now. `before` is the first run of
each cell (the crashed goose_pipeline_fix agent's journal), so cells first recorded later look cleaner than they were.

| # | Pipeline (abridged) | corpus | split | perf-fn | dbg corpus | dbg perf-fn |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | sroa,early-cse<memssa>,instcombine,simplifycfg | 0 | 2 → 0 | 7 → 0 | 0 | 7 → 0 |
| 2 | … gvn,sccp,instcombine,jump-threading,cvp,dse,adce,simplifycfg | 1 → 0 | 24 → 0 | 7 → 0 | 21 → 0 | 1 → 0 |
| 3 | sroa,instcombine,loop-mssa(loop-rotate,licm) | 2 → 0 (eliminate-backedge.ll, lua.ll) | 0 | 0 | loud | loud |
| 4-6 | loop-instsimplify/simplifycfg/licm/rotate, simple-loop-unswitch<nontrivial>, loop(idiom,indvars,deletion) | 0 | 0 | 0 | #5: 2 → 0 | 0 |
| 7 | … loop(loop-idiom,indvars,loop-deletion,loop-unroll-full) | 17 → 0 | 0 | 16 → 0 | 4 → 0 | 3 → 0 |
| 8 | ~O2 function simplification pipeline (28 passes) | 0 | 0 | 0 | 0 | 0 |
| 9 | … loop(indvars),loop-distribute,loop-load-elim,… | 0 | 0 | 11 → 0 | 0 | 2 → 0 |
| 10 | … constraint-elimination,instcombine,dse,adce | 2 → 0 | 0 | 0 | 2 → 0 | 0 |
| 11 | cgscc(function-attrs),function(…),cgscc(function-attrs),function(gvn,instcombine) | 0 | 0 | 0 | 0 | 0 |
| 12 | … loop(indvars,loop-deletion),loop-unroll<O2>,sroa,instcombine,licm<allowspeculation>,… (new) | 1 → 0 | 25 → 0 (loud) | 0 | 1 → 0 | 1 → 0 |
| 13 | module(ipsccp<no-func-spec>),cgscc(inline,function-attrs,function(…)),function(gvn,…) (new) | 0 | 0 | 0 | 3 → 0 | 0 |
| 14 | simplifycfg with the two O2 option sets (new) | 0 | 0 | 0 | 0 | 0 |

Loud failures under debugify fell sharply once LoopRotate handled debug records: `dbg perf-fn` identical functions for
the loop pipelines went from ~4860-5017 to ~6440-6528 of ~6540, `dbg corpus` from ~6630 to ~7180. Split sweeps of
pipelines with a ScalarEvolution user after indvars/loop-rotate (#7, #8, #9, #12) now stop loudly on ~400-1000
files (see below) where they used to be identical or silently wrong.

Root causes fixed (all found only by multi-pass pipelines):
- isGuaranteedNotToBePoison with no context also has no DominatorTree; constant uniquing probed past a parser
  tombstone (a second `i32 35`); PHINode::removeIncomingValueIf is swap-with-last; LazyValueInfo is one result per
  function; InstCombine's addToWorklist is a push; inbounds GEPs made by AggressiveInstCombine/SimplifyCFG lacked
  nusw; swapOperands/commute are Use::swap; ComputeMaxSignificantBits uses UseInstrInfo=false; intersectWith drops
  an empty nofpclass (commit c6b9e3d).
- Head-bit iterators: mergeConditionalStores' predicate/split, SimpleLoopUnswitch's `SplitBlock(BB, BB->begin())`,
  the inliner's static-alloca splice, byval alloca and byval memcpy.
- LoopRotate debug records ported (it failed loudly in every function with records).
- Records left in the trailing marker of an erased block stayed tracked (findDbgValues then saw dead blocks: LCSSA
  crashed); LCSSA must accept records in a trailing marker (changeToUnreachable leaves them).
- ValueMap follows RAUW of its keys (SimpleLoopUnswitch exit `.us-phi`): `vmm_follow_rauw`.
- Peel-last guard branch and LoopPeel phi debug locations; LibCallSimplifier's isKnownNonZero is DL-only.
- LICM: a sunk call's clone is first named like the original (CallInst::Create(CI, Bundles)), which bumps LastUnique.
- getUnderlyingObject's default MaxLookup is 10 (LLVM 23), not 6, at 10 call sites.
- A blockaddress is not a live use of its function (inliner's dead-callee check); erasing a function body drops its
  BlockAddresses like ~BasicBlock.

The cross-adaptor ScalarEvolution gap is closed. It used to fail loudly (`sc_lost`); see "Analysis manager" below.

## Analysis manager: one result per function (2026-11-12, DESIGN §9.1)

- Every function analysis now keeps one result per function across adaptors, invalidated only by LLVM's
  per-analysis `invalidate()` rules (passmgr.goose `invalidate_function`, `fam_clear`, `module_invalidate`).
  ScalarEvolution, MemorySSA and the AssumptionCache keep a loaded instance plus an archive of snapshots
  (archive.goose, scev_archive.goose); BPI became per function; `PA_CFG` gained the BPI/BFI bits; the
  AssumptionCache is never invalidated (only FAM.clear: deleted functions, module PAs without `A_FAM_MPROXY`);
  `ac_invalidate()` is gone. The inliner's private AssumptionCache lists (inline_cost.goose) are now the real one.
  AAManager results remember whether GlobalsAA was cached at creation (`aa_res`).
- Traps: a new SCEV cache must be listed in scev_archive.goose (or it leaks between functions). Anything that keeps
  a SCEV/MemorySSA/AC id must not outlive a function switch (one pass on one function is safe). `fam_enter(fv)` must
  run before a pass changes fv (callbacks only reach the loaded instance).
- GlobalsAA now stays cached like LLVM's stateless result (L2.pipeline-O2, DESIGN §9.1); only
  `invalidate<globals-aa>` drops it. Not modelled: DemandedBits, LoopAccessInfo, IVUsers and other loop-analysis results across passes (no pass
  preserves them across passes in our pipelines).
- Tests: tests/pass/pass-manager/{scev-cached-across-adaptors,mssa-cached-across-adaptors,bpi-kept-with-cfg}.ll
  (the old binary fails all three: one loudly, two silently).
- Split pipeline sweeps (`NO_WHOLE=1 NO_PERF=1 NO_DEBUGIFY=1 tools/pipeline_sweeps.sh`; NO_WHOLE is new), before →
  after, identical / failed (differs and bad-ir 0 in all): #1-#6, #10, #11, #13, #14 unchanged; #7 6793/1249 →
  7598/444; #8 7032/1000 → 7472/560; #9 6499/1534 → 7577/456; #12 6744/1286 → 7581/449. All the whole-file, perf,
  perf-fn and debugify cells are unchanged (0 silent), and so are the single-pass sweeps of the passes that lost
  `ac_invalidate` (simplifycfg, instcombine, gvn, early-cse, dse, memcpyopt, instsimplify, infer-alignment, sroa,
  mem2reg, inline, ...). Perf: a 3000-function loop module through 6 split loop adaptors runs in 0.62 s (LLVM 0.74 s).

## InstCombine calls, casts, libcalls (ic_calls, ic_casts2, ic_x86, simplify_libcalls, build_libcalls)

- ic_calls.goose: visitCallInst (generic prologue, mem intrinsics, the whole intrinsic switch, the post-switch
  select/phi/shuffle/reverse/recurrence folds), visitCallBase (alloc-site annotation, nonnull args,
  transformConstExprCastCall, convergent, mismatched calling conventions, null/undef callees, inline asm,
  returned args, callee_type/kcfi, alloc sites), visitFence/Invoke/CallBr/VAEnd. Builder helpers with an FMFSource are
  `icx_*` (CreateUnary/BinaryIntrinsic declare the intrinsic *before* folding; CreateIntrinsic does not).
  Still loud: ptrauth callee folds, trampolines, gc.statepoint relocate folding, optimizeModularFormat, Hexagon.
- ic_casts2.goose: FP casts, inttoptr/ptrtoint/ptrtoaddr, bitcast, addrspacecast (second half of InstCombineCasts.cpp).
  goose keeps FP splats as data vectors: LLVM's `dyn_cast<ConstantFP>` of a vector splat is `icx_cfp_scalar`.
- ic_x86.goose: X86TTIImpl::simplifyDemandedUseBitsIntrinsic / simplifyDemandedVectorEltsIntrinsic;
  ic_x86_intr.goose: X86TTIImpl::instCombineIntrinsic, whole. simplifyTernarylogic's 256-case switch is data
  (gen_x86_ternlog.goose, `tools/gen_x86_ternlog.py`: per immediate the `if (XIsConst) Res = Expr;` statements in
  source order), interpreted by `xi_tl_eval` with the truth-table verification LLVM asserts. X86 tests need the
  RUN line's `-mtriple` (the sweep has no triple for them, so it hardly reaches this code: use
  `check 'tests/imported/llvm/Transforms/InstCombine/X86/*::opt'`). Left: 'core-avx2' and other CPU names the TTI
  table lacks (tti_x86.goose).
- simplify_libcalls.goose (dispatch, str/mem len/cmp/chr, printf/puts, int calls, sqrt/exp2/fmin/fmax/cabs,
  double->float shrinking, trig pairs, atoi/strtol), simplify_libcalls_str.goose (strcpy/stpcpy/strncpy/strlcpy,
  strcat/strncat, strpbrk/strspn/strcspn/strstr, strndup, memccpy/mempcpy/realloc/bcopy, hot/cold operator new
  with the `-optimize-hot-cold-new` family of flags, sprintf/snprintf/fprintf/fwrite/fputs, the iprintf and
  __small_printf rewrites, error reporting, FortifiedLibCallSimplifier and the BuildLibCalls emit helpers they use),
  simplify_libcalls_fp.goose (pow, log, fmod, sinpi/cospi, remquo, fdim, nan, the LibFunc forms of
  emitUnary/BinaryFloatFnCall). That is all of SimplifyLibCalls.cpp. APFloat statuses the folds test (divide's
  opInexact vs. underflow/overflow, remainder, convertToInteger) are computed exactly on bignums in
  simplify_libcalls_fp.goose; `std::log2(float)` is the host's log2f (hostmath.c). Also the ValueTracking helpers
  getConstantDataArrayInfo / getConstantStringInfo / GetStringLength (`get_string_length`, used by memorybuiltins).
  The builder's default operand bundles are the simplified call's (`lcs_ci`). Replacer/Eraser are
  `ic_replace_inst_uses_with` / `ic_erase` (substituteInParent, sincospi, strstr == a).
- build_libcalls.goose: inferNonMandatoryLibFuncAttrs is the statement program of gen_libfunc_attrs.goose
  (`tools/gen_libfunc_attrs.py` parses BuildLibCalls.cpp's switch: fallthroughs, `return Changed`, ternary
  families); getOrInsertLibFunc (names through TLI::getName: custom names such as `__exp10` on macOS), the extension
  attributes of PPC64/SystemZ/MIPS/RISCV64/LoongArch fail loudly), isLibFuncEmittable, hasFloatFn, emitLibCall; the
  `inferattrs` module pass (InferFunctionAttrs.cpp) + inferAttributesFromOthers.
- TLI (tli.goose): one module for TargetLibraryInfoImpl + TargetLibraryInfo: initializeBase/initializeLibCalls for
  every triple (Darwin/iOS versions, Windows MSVC/MinGW/Cygwin, FreeBSD, PS4/5, Android, AMDGPU/DXIL/NVPTX, AIX),
  AvailabilityState with custom names (`tli_name`), opt's `-disable-simplify-libcalls`, `-disable-builtin`,
  `-enable-builtin` (also the `-x name` form; unknown names fail like opt), the per-function no-builtin overrides,
  getIntSize (16 on AVR/MSP430), getWCharSize, hasOptimizedCodeGen, isCallingConvCCompatible (ic_calls delegates
  to it). Triples: triple.goose (Triple(Str), normalize, versions, predicates; tables from TripleName.def /
  Triple.h / Triple.cpp by `tools/gen_triple.py`); opt's `-mtriple` uses its normalize, ic_loadstorealloca's ELF
  test its object format. Not ported: vector function libraries (`-vector-library` stays an unknown option).
  LLVM 23's FreeFnData has no plain `free`: isLibFreeFunction falls back to the callee's allockind("free")
  (`blc_is_lib_free_function`, used by getFreedOperand in local.goose).
- Sweep (`sweep --impl goose --passes instcombine --per-function`): 28401 identical / 1 differs before the calls
  work, 66689 / 0 after it (2026-11-11); 67744 identical / 0 differs / 0 bad-ir after the libcalls/TLI/X86 work
  (no identical function regressed, no libcall/TLI failure group left). L1.instcombine ::opt 1297 -> 1437 of
  1635; InstCombine/X86 53/55.

## LICM and the MemorySSA updater (licm, mustexec, ast, mssaupdater)

- LICM state is global (`lc_*`, one run at a time); ControlFlowHoister's two DenseMaps are vectors (`cfh_dest`,
  `cfh_br`; LLVM only iterates them order-independently). The IRBuilder<> (ConstantFolder) is `lb_*`; its insert
  point adopts the debug records there (an iterator without the head bit), like `new X(..., I->getIterator())`.
  Where LLVM inserts at `getFirstInsertionPt()`/`begin()`/`getFirstNonPHIIt()` (head bit) it must not adopt.
- `Instruction::moveBefore` (not Preserving) is `lc_move_before`: the moved instruction's own records move to its
  next instruction, and without the head bit it absorbs the destination's records.
- LICM: `salvage_debug_info` and `salvage_knowledge(i, false)` before erasing dead instructions, as LLVM does;
  RAUW/erase keep records up to date centrally.
- Sinking splits exit predecessors with loopsimplify.goose's `split_block_predecessors` in DomTreeUpdater mode
  (`ls_split_dtu`: the lazy DTU is flushed at once, so the DT gets {Insert New->BB, Insert P->New, Delete P->BB}
  through applyUpdates) with `ls_mssau` (MemorySSAUpdater::wireOldPredecessorsToNewImmediatePredecessor).
  `ls_mssau` is also set by loop-simplify when MemorySSA is cached (LoopSimplifyPass then preserves it).
- ICFLoopSafetyInfo's FirstSpecialInsts caches are lazy and can be stale exactly where LLVM's are (mustexec.goose);
  BlockColors (funclets) are computed for scoped EH personalities; sinking a call into a funclet fails loudly.
- MemorySSAUpdater value handles: `vh_new(a, tracking)`; they live until the outermost `msu_enter`/`msu_leave`
  pair returns. Every public updater function brackets itself. Never keep a handle id across updater calls.
- ScalarEvolution: `sc_forget_loop_dispositions` is exact; `sc_forget_block_and_loop_dispositions(v)` clears both
  disposition caches when v has a SCEV (LLVM erases only v's SCEV and its users'): a superset that can only
  differ from LLVM where LLVM keeps a stale disposition.
- TTI is set up lazily (only isFoldableInLoop's GEP cost needs it), so a TTI gap fails loudly only when LLVM would
  really ask for a cost.
- Not ported (fail loudly): sinking calls into funclets or calls with funclet bundles, mergeDIAssignID of promoted
  stores with DIAssignID attachments; optimization remarks are never printed (no `-pass-remarks`).
- LoopRotate uses VM_PASS0 (ValueMap) and VM_PASS1 (ValueMapMSSA, handed to msu_update_for_cloned_block_into_pred),
  VS_PASS2/VS_PASS3 (ephemeral values / visited). SplitCriticalEdge (breakcrit.goose) now takes `mssau` and
  `preserve_lcssa` (createPHIsForSplitLoopExit).
- LoopSimplify's exit merging now runs SimplifyCFG's foldBranchToCommonDest (no DTU, TTI or AC: `scf_fbcd_no_ac`;
  the cached MemorySSA through `scf_mssau`, addPredecessorToBlock's MemoryPhi update) and deletes the exiting block
  as LLVM does (LoopInfo, DT children re-parented, MSSAU removeBlocks). `sweep --passes loop-simplify --per-function`
  0 differs. Fixed on the way: Loop::getStartLoc never found the loop ID's DILocation (it tested a metadata kind
  DILocations don't have), and makeLoopInvariant now sets `!prof !{"unknown", "LoopInfo"}` on hoisted selects in
  profiled functions (setExplicitlyUnknownBranchWeightsIfProfiled).
- `slots_invalidate` (after any changing pass) forgets the module's slot numbers too: a pass can add declarations
  (LICM's `llvm.umin` for hoistMinMax) whose attribute groups a later per-function print must number, as LLVM's
  fresh SlotTracker does (`loop-mssa(licm),print<memoryssa>` on ScalarEvolution/lt-overflow.ll).
- Seen in sweeps, not ours to fix here: `early-cse<memssa>` leaves `bitcast (i8 42 to b8)` unfolded (byte types;
  InstSimplify/load.ll, ConstProp/loads.ll; invisible after llvm-as canonicalization, visible in printers).
- Trap found by the `loop-mssa(licm),print<scalar-evolution>` sweep: SCEV's pointer range asked isKnownNonZero
  with whatever `kb_cxt`/`sq_no_*` the last pass left (LICM left a context, so a dominating null check made a
  `malloc` result non-null). LLVM's query there is `isKnownNonZero(V, DL)`: no context, DT, AC or TLI. Any
  analysis that calls ValueTracking with a fixed query must set and restore those globals itself.

## Debug records (central: dinfo.goose, dbgutil.goose, ir.goose/irutil.goose insertion API)

- **Tracking.** Every record location/address that is a ValueAsMetadata or DIArgList is tracked like LLVM's
  ReplaceableMetadataImpl (dinfo.goose `trk_*`): per md a user list with LLVM's tracking indices, `val_vam[v]` = the
  value's VAM (IsUsedByMD). `rauw` calls `vam_handle_rauw`, `inst_erase`/`inst_erase_from_parent` call
  `vam_handle_deletion` (records get poison). `find_dbg_users`/`find_dbg_values` return LLVM's order. Tracking
  starts at the end of parse_module (`dbg_track_module`, program order); after that **never assign
  `dbgrecs[r].loc/.addr` directly**: use `dbg_set_loc`/`dbg_set_addr`, `dbg_track_new(r)` for a new record,
  `dbg_delete_record(r)` to delete one (`dbg_erase_record` only unlinks it from its marker), `dbg_clone_record`.
  DIArgList identity: LLVM mutates a DIArgList in place; ours are hash-consed, so an in-place change moves the users
  to the new md id (`md_al_fwd` forwards stale owners). Function-local metadata as call operands
  (MetadataAsValue) is not tracked.
- **Insertion API = LLVM iterators.** `inst_insert_before(iv, pos)` is `insertBefore(Instruction*)`: the new
  instruction **adopts** the records at pos. `inst_insert_before_head(iv, pos)` is an iterator with the head bit
  (`begin()`, `getFirstNonPHIIt()`, `getFirstInsertionPt()`, `getInsertionPointAfterDef()`): it goes in front of
  them; PHIs must always use it. `inst_insert_at(iv, bb, pos, head)` is the general form (pos -1 = end()).
  `block_append_inst` adopts trailing records; inserting a terminator flushes them. `inst_insert_after` is a plain
  list insertion (Instruction::insertAfter). Moves: `inst_move_before` / `_head` / `_preserving`,
  `inst_move_after(_preserving)`, `inst_move_to_end`, all `inst_move_impl` (moveBeforeImpl). Splices:
  `block_splice(dest_bb, dest_pos, dest_head, src_bb, first, first_head, last, last_tail)` (spliceDebugInfo);
  `split_block` uses it. Erasing/removing moves an instruction's records to the next instruction or to the block's
  trailing marker (`block_trail`, owner = -2 - block). InstCombine's builder carries the head bit (`icb_head`,
  `icb_set_insert_point_head`); restore sites reset it to false.
- When porting an insertion, look at the LLVM iterator: `X->getIterator()`/`Instruction*` adopts, the four
  functions above don't (but freezeOtherUses clears the bit again; getFirstNonPHIOrDbgOrAlloca clears it).
- dbgutil.goose: `replace_all_dbg_uses_with` (replaceAllDbgUsesWith), `lower_dbg_declare` (LowerDbgDeclare, run by
  instcombine unless `-instcombine-lower-dbg-declare=0`), `remove_redundant_dbg_instrs` and the
  `redundant-dbg-inst-elim` pass. salvage.goose: salvageDebugInfo / salvageDebugInfoForDbgValues.
- Not ported (fail loudly): dbg_assign (assignment tracking) everywhere, SROA's migration of dbg_value records of
  split allocas, debugify's size of scalable types.

### Sweeps after the debug-record infrastructure (2026-11-13; silent = differs + bad-ir, loud failures in brackets)

| Pipeline | before | after |
| --- | --- | --- |
| `simplifycfg` | 10 (`.old` naming of unnamed bonus instructions, dbgvalue.ll trailing records) [93] | 0 [87] |
| `debugify,simplifycfg` | 42 [1211] | 0 [88] |
| `debugify,adce` | 23 [1351] | 0 [6] |
| `debugify,bdce` | 0 [1592] | 0 [225] |
| `debugify,dce` | 0 [5] | 0 [4] |
| `debugify,sroa` | 5 [168] | 0 [168, SROA dbg_value migration of split allocas] |
| `debugify,mem2reg` | 1 [0] | 0 [0] |
| `debugify,instsimplify` | 1 [77] | 0 [76] |
| `debugify,licm` | - | 0 [0] |
| `debugify,instcombine` --per-function | 17 [47850] | 2 [2793] |
| `instcombine` --per-function | 8 | 0 |
| `instsimplify`, `early-cse`, `sccp`, `sroa`, `mem2reg`, `dce`, `adce`, `bdce`, `licm` | 0 | 0 |

Left in `debugify,instcombine`: frexp.ll `frexp_poison_scaleable_vector` (debugify names the variable type of a
scalable struct `ty0`, we say `ty128`) and predicatedinst-loop-invariant.ll `loop_invariant_srem` (a loop phi's
records end up `i8 0` instead of `poison`: InstCombine reaches the same IR through a different fold order).

## DSE and MemCpyOpt (dse.goose, memintr.goose)

- L1.dse COMPLETE (166/166). L1.memcpyopt 112/112 (store-to-memset-constant-splat.ll's
  `-use-constant-int-for-fixed-length-splat` passes since the vector-infrastructure work below). dse.goose ports DeadStoreElimination.cpp whole except shortenAssignment's dbg_assign
  updates (fails loudly when the shortened intrinsic has a DIAssignID). DSEState is the `ds_*` globals; maps and
  sets keyed by values/blocks are fields of a per-value record `ds_v` stamped with the run's epoch, sets keyed by
  memory accesses fields of `ds_a`; each set gets a fresh stamp from `ds_tick`, so creating a set is O(1).
  IOLs (MapVector of MapVector of std::map) are block list + per-block entry chain + sorted interval lists.
- memcpyopt.goose ports MemCpyOptimizer.cpp whole except mergeDIAssignID (loud). MemCpyOptPass's members are
  `mc_*`; BBI is `mc_bbi` (-1 = end()); the EarliestEscapeAnalysis lives for the run (`ea_begin` once) while each
  `BatchAAResults BAA(*AA, EEA)` is a fresh `aq_push(CA_EARLIEST)` popped by the wrapper function (`*_q` split:
  every return path pops); `AA->...` calls are the `aa_*_simple` entry points. Its IRBuilder (`mcb_*`) folds
  like ConstantFolder (constant GEPs, zext, icmp, sub, select) and inserts before the builder's instruction
  with its `!dbg` (`inst_insert_before`: the new instruction adopts the records there, like `IRBuilder<>(I)`).
  Value::getPointerOffsetFrom is `mc_pointer_offset_from`; PostDominatorTree::dominates(Instruction,
  Instruction) is `mc_pdt_dominates_inst`.
- Shared fix: BasicAA's aliasGEP range of a GEP index wider than 64 bits (an `i128` index truncated to the
  index width) failed loudly converting the APInt ConstantRange to the 64-bit CR; it now evaluates the CastedValue
  on the any-width CRange first (`rg_cv_eval`, aa.goose) and converts after the sextOrTrunc to the index width.
- memintr.goose (shared with MemCpyOpt): the IntrinsicInst.h mem-intrinsic classes (`mi_*`), isBytewiseValue,
  MemoryLocation::getForDest(CallBase, TLI) (`ml_for_dest_call`; memorybuiltins' `mb_memloc_for_dest` only returns
  the pointer), BatchAA isMustAlias (`aa_is_must_alias_vals`: precise(1) locations, see knowledge).
- Goose trap (again): `ds_v[ds_vr(x)]` where ds_vr grows ds_v reads the old length first ("index 34 out of bounds
  (length 0)"); always bind the index to a local first.
- opt now accepts `-data-layout <s>` (separate argument) and `-march=<x>` (ignored without a target triple, as
  opt only reads it when it creates a TargetMachine; fails loudly with a triple).
- Fixed in shared code: vt.goose gep_accumulate_constant_offset bailed on any GEP with a scalable source type;
  LLVM (GEPOperator::accumulateConstantOffset) only bails on a *non-zero* index into a scalable indexed type, so
  `gep <vscale x 4 x i32>, ptr %p, i64 0, i64 1` is %p + 4 (seen as a print<memoryssa> difference after DSE's
  setOptimized on GVN/vscale.ll).
- Sweeps (whole file and --per-function, every round-tripping file): `dse`, `memcpyopt`, `memcpyopt,dse`,
  `dse -enable-knowledge-retention`, `debugify,dse`, `dse,print<memoryssa>` and `memcpyopt,print<memoryssa>`
  --analysis, `dse` / `memcpyopt --with-test-flags`: 0 differs, 0 bad-ir; loud: separate_storage assumptions,
  APInt widths over 64 bits in BasicAA/ValueTracking, ppc_fp128 literals (and, with the test flags, other
  passes' unknown cl::opts).
- Speed (no `@perf` line times these passes; by hand, `-disable-output`, pass time = total - parse): sqlite3 dse
  +0.17 s (LLVM +0.16 s), memcpyopt +0.03 s (+0.07 s); SPASS dse +0.30 s (+0.38 s), memcpyopt +0.09 s (+0.12 s);
  every tests/perf/scaling shape is linear and as fast as LLVM or faster (allocas n2000 -> n8000 dse
  +0.017 -> +0.076 s).

## GVN and MemoryDependence (gvn, memdep, vncoerce, phitrans)

- Design: DESIGN.md §14. Facts: knowledge/llvm/gvn.md.
- One MemoryDependenceResults per GVN run (`mdep_begin`), started fresh every run: LLVM keeps a cached MemDep
  across passes only while nothing changed, and only GVN reads it. Its EarliestEscapeAnalysis is aa.goose's single
  EEA instance; the MemorySSA path makes a fresh one per load (`ea_begin(true, false)`). Both together
  (`-enable-gvn-memoryssa` without `gvn<memoryssa>`, so calls through MemDep and loads through MemorySSA) fails
  loudly: two EEAs would have to live at once.
- Every RAUW goes through `gvn_rauw` (`ac_rauw` first): the AssumptionCache must follow replacements like LLVM's
  AffectedValueCallbackVH (knowledge/llvm/gvn.md). New passes that RAUW should do the same.
- PHITransAddr translators are records (phitrans.goose `pta_new/pta_copy`, released with `pta_mark/pta_release`):
  MemDep's recursion and GVN's DependencyBlockInfo hold many at once. MemorySSA's walker uses them too.
- Goose trap (again): `getNonLocalPointerDepFromBB` is recursive, so its Worklist and PredList are global stacks
  (`md_wl`, `md_pl_bb`, `md_pl_pta`) with per-call bases; every return path must truncate them.
- ICF (ImplicitControlFlowTracking) reuses mustexec.goose's FirstSpecialInsts cache (`icf_*` wrappers in gvn.goose;
  `cleanupGlobalSets` bumps `lsi_icf_epoch`): the same lazily stale cache LLVM has.
- Fixed on the way (shared files): `GEPOperator::accumulateConstantOffset` (vt.goose) is now a faithful port (scalar
  ConstantInt indices only, zero indices skipped before the scalable test, the `i8` fast path); `simplifyCall` tests
  musttail (`Inst.pred == 2`, not `bits & 8`); alloca dereferenceable bytes of scalable types; globals' store size;
  int<->byte bitcast folding (`cf_scalar_size` of `bN`); x87 unnormals are NaNs (apfloat.goose); masked.load
  constant folding; `getMostGenericTBAA` in cfgutil's combineMetadata; canBeFreed with the statepoint-example GC.
- Speed (no `@perf` row times GVN; measured with tools/rss.c): `sroa,early-cse,gvn` minus `sroa,early-cse` on
  tests/perf/compile is 1.2-2x LLVM's GVN time. Scaling shapes at the largest size: allocas 1.0x (after replacing
  the comparison sort of MemDep caches by a radix sort: it was 2.2x), switch 0.45x (the switch's edge counts were
  a linear `position` per case, quadratic), loops-many 2.4x: PHITransAddr's scan of every user of a GEP base is
  quadratic in LLVM too (same algorithm), our dominance query per user is ~3x LLVM's cost.
- Not ported: optimization remarks (never printed); `-enable-gvn-memoryssa` together with MemDep (loud).

## LVI, CVP, JumpThreading, BPI/BFI (lvi, cvp, jt, bpi, bfi)

- Facts: knowledge/llvm/lazy-value-info-and-jump-threading.md. LazyValueInfo is one result at a time (`lvi_get(fv)`,
  `A_LVI`), lazy like LLVM's (the Impl exists after the first query). It survives passes that preserve it
  (JumpThreading), so cached lattice values store wide APInts as IR constants (`lv_store`/`lv_load`: the AP pool is
  reset after every pass).
- LVIValueHandle without callbacks: while LVI holds handles (`vh_lvi_n > 0`), ir.goose's `rauw` and `val_set_dead`
  queue the value (`vh_lvi_events`); every LVI entry point drains the queue first (`lvi_drain` = eraseValue). LVI never
  changes IR, so draining lazily is exact. Code that replaces uses without `rauw` (Use::set, replaceUsesWithIf) does
  not fire the handle, exactly like LLVM.
- The AssumptionCache LVI uses is assume.goose's per-function cache, built once (`ac_build`) and never invalidated
  by CVP/JT (LLVM's isn't either: stale after SSAUpdater rewrites). Passes RAUW through `cv_rauw`/`jt_rauw`, which
  also call `ac_rauw` (AffectedValueCallbackVH).
- JT's BatchAAResults has the DT disabled: `jt_mod_ref` sets `sq_no_dt` around `aa_inst_loc_mr`, or BasicAA's
  ValueTracking queries read the lazily-updated (stale) DT; with it, pr79175.ll PRE'd a load across an aliasing store.
- BPI/BFI are one result each (`bpi_fn`, `bf_fn`, `A_BPI`, `A_BFI`), invalidated unless preserved or PA_CFG is.
  JT computes them only for threaded blocks with branch weights (runExternalAnalysis invalidates loops, cycles,
  postdom, MemorySSA, SCEV and flushes the DTU first) and keeps them up to date. `bfi_freq`/`bfi_set_freq` are
  getBlockFreq/setBlockFreq (named so they don't clash with the analysis getter `bfi_get(fv)`).
- Perf traps fixed: Intrinsic::getDeclarationIfExists for the guard intrinsic is a symbol-table lookup (a scan of the
  module's functions per LVI Impl made CVP quadratic in the number of functions: SPASS 0.5 s -> 0.2 s);
  DomTreeUpdater's DeletedBBs membership is a stamp per block (dtu.goose; a linear `position` made JT quadratic on
  scaling/diamonds and allocas); processSwitch's SuccessorsCount is a hash map (was quadratic on scaling/switch).
- Shared fixes on the way: splitBasicBlock's new branch gets the split point's debug location (irutil `split_block`);
  DominatorTree::dominates(Instruction*, BasicBlock*) for invoke/callbr definitions (edge dominance, domtree.goose);
  MergeBasicBlockIntoOnlyPred of an address-taken block (cfgutil); opt accepts `-aa-pipeline <value>` and
  `-verify-each`; ConstantRange getEquivalentPredWithFlippedSignedness / areInsensitiveToSignedness*.
- Not ported (fail loudly): -lvi-per-pred-ranges (unknown flag), key-instruction atom groups in JT cloning,
  DebugLoc::getMergedLocation of two different locations (unfoldSelectInstr), SplitEdge through splitBlockBefore,
  -use-iterative-bfi-inference, ScaledNumber printing of numbers that need the x87 APFloat fallback. BPI's SccInfo
  iterates SccBlocks in insertion order (LLVM: DenseMap pointer order); nothing in the corpus depends on it.

## Reassociate (reassociate.goose)

- L1.reassociate 79/82 ::opt (all roundtrips). Left: three tests run `inline` (cgscc pipeline not ported);
  fast-ReassociateVector.ll's `-use-constant-int-for-fixed-length-splat` line is identical since `ra_isa_cint`
  accepts vector-typed ConstantInts.
- State and containers: file header. RedoInsts/ToRedo are SetVectors over a deque (array with tombstones + HMap
  index); ValueRankMap/RankMap are HMaps read with DenseMap::operator[] semantics (a lookup inserts 0, which
  EraseInst's `ValueRankMap.contains` sees). EmitAddTreeOfValues' operands are WeakTrackingVHs (wvh.goose).
- Trap: scalable FP splats are shufflevector constant expressions here (constfold.goose `c_splat`), ConstantFPs in
  LLVM (`ConstantVector::getSplat` of a ConstantFP). Every `isa<ConstantFP>` in the port goes through `ra_isa_cfp`,
  which also accepts that CE form (fast-ReassociateVector.ll `@test19_scalable_vector` factors a scalable -0.0).
- Sweeps (`reassociate`: whole-file, `--per-function`, `--with-test-flags`, `debugify,reassociate`,
  `-reassociate-use-cse-local=false`): 0 differs, 0 bad-ir; loud: and(ptrtoint(@g), C) folding, ppc_fp128
  literals, dbg_assign salvaging (and other passes' unknown flags with the test flags).
- Speed (no `@perf` line times it; by hand, `-disable-output`): sqlite3/SPASS `sroa,reassociate` minus `sroa`
  +0.03/+0.02 s (LLVM ~0/+0.04 s); straightline n4000/n16000/n64000 0.036/0.048/0.104 s (LLVM 0.041/0.050/0.157 s):
  linear.

## ConstraintElimination (constraint_elimination.goose)

- L1.constraint-elimination COMPLETE (104/104). Data layout: file header. Both ConstraintSystems share one entry
  pool; rows are linked per system and never edited, so `isConditionImplied`'s copy of the system is a list of
  row descriptors (`fm_rows`) whose new FM rows are appended to the pool and truncated afterwards.
- Goose recursion: decompose is recursive and doesHold/isValid are mutually recursive, so Decompositions,
  coefficient vectors and preconditions are runs on global stacks (`dc_vars`, `ce_coef`, `ce_pre`); a `CT` names
  its runs and `ct_release` truncates them. GEP variable offsets (`co_vals`/`co_scale`) likewise.
- The worklist sort's `comesBefore` uses positions computed once per function (`ce_pos`); comes_before (vt.goose)
  is a linear scan.
- Matchers: m_Add/m_ZExt/m_SExt/m_DisjointOr/trunc match instructions only, m_NSWAdd & co
  (OverflowingBinaryOperator) also constant expressions (`ce_obo`).
- Shared fix: ScalarEvolution's HasGuards / getDeclarationIfExists(experimental_guard) scanned every function of
  the module per SCEV instance (scev_pred.goose), making any pass that asks for SCEV quadratic in the number of
  functions: `-passes=constraint-elimination` on scaling/globals n8000 1.38 -> 0.07 s (LLVM 0.37 s). Now a
  symbol-table lookup.
- Sweeps (`constraint-elimination` whole-file, `--per-function`, `--with-test-flags`; `sroa,constraint-elimination`,
  `debugify,constraint-elimination`, `-constraint-elimination-max-rows=3`,
  `constraint-elimination,print<scalar-evolution>` --analysis): 0 differs, 0 bad-ir; loud: computeKnownBits gaps
  (vectors > 64 lanes, GEP index width != pointer width), ppc_fp128, SCEV gaps.
- Speed: sqlite3/SPASS/lua `sroa,constraint-elimination` minus `sroa` +0.03/+0.03(after the SCEV fix)/+0.01 s
  (LLVM +0.00/+0.09/+0.01 s); every scaling shape at its largest size is as fast as LLVM or faster.

## IndVarSimplify and SCEVExpander (indvars, simplify_indvar, scev_expander, wvh)

- DeadInsts are WeakTrackingVH handles in `iv_dead` (simplify_indvar.goose); handles are a stack (`wvh_mark` /
  `wvh_release`); the expander releases its own (InsertedExpressions' TrackingVHs, InsertedIVs' WeakVHs) in
  `sx_end`. Never keep a handle id past the release of its mark.
- One SCEVExpander at a time: `sx_begin(name, preserve_lcssa)` ... `sx_end()`; `sx_clear()` is Rewriter.clear().
  The expand/visit cycle is `recursive fn`: OpsAndLoops runs live on `sx_ol`, scratch on `sx_tmp`; the builder
  state (`sxb_*`) and SCEVInsertPointGuard stack (`sx_guards`) are globals. getAllInsertedInstructions iterates
  insertion order (LLVM iterates a DenseSet; only SCEVExpanderCleaner/eraseDeadInstructions use it).
- The expander's IRBuilder folds with InstSimplify under a bare SimplifyQuery(DL): `sxf_begin` sets
  sq_no_dt/ac/tli and clears dc_active. Other IRBuilder<> uses in indvars are ConstantFolder (`ib_*`).
- WidenIV trap (found only on tests/perf/compile): when the cloned wide use's SCEV does not match the expected
  AddRec, tryAddRecExpansion returns null and widenIVUse goes on to widenLoopCompare / widenWithVariantUse; it
  does not return. (`sext(sub nsw a, b)` is built as `sext(a) - sext(b)` by createSCEV, so the clone's SCEV and the
  recurrence differ whenever the sext node of the narrow operand already exists.)
- Exit-block sorts are llvm::sort = std::sort and comparators make DT queries; stdsort.goose reproduces libstdc++
  exactly (also used for LoopCompare and replaceCongruentIVs' stable_sort).
- LoopSimplify now keeps a cached ScalarEvolution up to date (forgetLoop in separateNestedLoop, forgetValue on
  simplified header PHIs, forgetTopmostLoop when anything changed, makeLoopInvariant's dispositions) and simplifies
  PHIs with InstSimplify (`ls_simplify_inst`, DT and AC, no TLI) instead of ssaupdater's partial simplifyPHINode;
  LCSSA calls getSCEV on new LCSSA PHIs of values with a cached SCEV (`lcssa_se`).
- X86 TTI: BasicTTIImpl's fallback for scalar integer ops/casts that are Legal on x86 (shl/lshr/ashr/add/sub/
  and/or/xor, zext/sext/trunc on i8..i64) was missing; isHighCostExpansion asks for them. tti_is_truncate_free and
  tti_int_imm_cost_inst (NoTTIImpl only; X86's fails loudly) are new.
- Not ported (fail loudly): `-replexitval=unusedindvarinloop` (InductionDescriptor), SCEVExpander predicate checks
  and post-increment expansion (LSR / vectorizer runtime checks).

## AggressiveInstCombine (aggressive_instcombine.goose, aic_trunc.goose)

- L1.aggressive-instcombine 43/44. Left: X86/fptosisat.ll needs RecipThroughput costs the X86 TTI doesn't have
  yet: fptosi of half (getCastInstrCost through promoted types) and vector fptosi.sat (BasicTTIImpl's
  minnum/maxnum/fcmp/select expansion with scalarization). The scalar fptosi.sat cost (Custom: 2 * LT.first) is
  in tti_x86.goose; the other functions of that test pass.
- aic_trunc.goose also holds the IRBuilder<> with ConstantFolder semantics (`ab_*`: FoldBinOp/FoldCast/FoldCmp/
  FoldSelect, CreateIntrinsic never folds, the insert point's debug location, the iterator head bit) for passes
  that use a plain IRBuilder; ic_builder.goose is the TargetFolder one.
- TTI is created lazily (`ai_tti()` before the first query): only a real query reaches x86_subtarget_init and its
  unsupported CPUs, as LICM does. haveFastSqrt and allowsMisalignedMemoryAccesses (X86TargetLowering: any
  misaligned access allowed; 128/256-bit "fast" unless slow-unaligned-mem-16/32) are local to the pass.
- The final cleanup is SimplifyInstructionsInBlock with TLI = nullptr (`local_have_tli = false`, `sq_no_tli`):
  dead libm calls are kept and not folded (knowledge/llvm/aggressive-instcombine.md).
- Shared fixes: Value::getPointerDereferenceableBytes for calls (return attributes of the call and the callee),
  loads and inttoptr (!dereferenceable / !dereferenceable_or_null) in instsimplify.goose `pointer_deref_bytes`
  (was a loud gap; the strncmp inliner asks it).
- Sweeps (`aggressive-instcombine` whole-file, `--per-function`, `--with-test-flags`, with
  `-mtriple=x86_64-unknown-linux-gnu` (whole-file and per function), `debugify,aggressive-instcombine`): 0 differs,
  0 bad-ir; loud: separate_storage assumptions (BasicAA), and(ptrtoint(@g), C) folding, ppc_fp128, the fptosi.sat
  costs above.
- Speed: within the noise of a loaded machine on sqlite3/SPASS/lua and every scaling shape (`sroa,
  aggressive-instcombine` vs `sroa`: +0.00..0.07 s; LLVM +0.00..0.12 s).

## Loop passes and LoopAccessAnalysis (L1.loop-misc, L1.analysis.laa: loop_utils, loop_deletion, loop_instsimplify, loop_simplifycfg, loop_idiom, hash_recognize, laa, pse)

- Files: `loop_utils.goose` (deleteDeadLoop, breakLoopBackedge, LoopInfo::erase with UnloopUpdater, LoopBlocksDFS/
  RPO with a private stamp table, containsIrreducibleCFG, SplitBlock/SplitEdge with DT+LI+MSSAU,
  changeToUnreachable with PreserveLCSSA/eager DTU/MSSAU, RecursivelyDeleteTriviallyDeadInstructions with MSSAU,
  getBooleanLoopAttribute), `loop_deletion.goose`, `loop_instsimplify.goose`, `loop_simplifycfg.goose`,
  `loop_idiom.goose` (+ its IRBuilder<> `lrb_*`), `hash_recognize.goose`, `laa.goose` (LAA + print<access-info>),
  `pse.goose` (PredicatedScalarEvolution). Union predicates, implies/isAlwaysTrue and the Pred form of
  SCEVPredicateRewriter are in scev_lt.goose (`su_*`, `sc_rewrite_using_predicate`; `RW.becond` holds the union
  in RW_PREDICATE mode).
- `require<iv-users>` in a loop pipeline builds IVUsers every time (LLVM caches it per loop; rebuilding only repeats
  memoized getSCEV calls).
- One LoopAccessInfo at a time (lai_*/mdc_*/rpc_*/acc_* globals); the LoopAccessInfoManager is not cached across
  passes. PSEs are ids (several can live: LLE copies the LAI's), reset with `pse_reset()` after the pass.
- X86 CPUs: tools/gen_x86costs.py now also generates the feature/tuning lists of the CPUs the corpus uses (`foreach P
  = [...]` ProcModels too); CPUs whose lists use !listremove (alderlake, znver3+) or the nameless ProcIntelAtom
  (bonnell, atom) were skipped (all 136 CPUs are generated from TableGen records now: gen_x86target.py).
- Goose trap: an array literal of `vals[x].ty as i32` followed by a call that can grow the constant table
  (`c_false()`) in the same statement is rejected ("shrinks cst_tab"); hoist the constant into a local first.
- Unit status: L1.loop-misc: LoopDeletion 30/30 ::opt, LoopInstSimplify 2/2, LoopSimplifyCFG 7/9 (2 run
  simple-loop-unswitch), LoopIdiom 63/63. L1.analysis.laa 71/72 analysis lines (left:
  retry-runtime-checks-non-addrec-after-predicates.ll needs createAddRecFromPHIWithCasts in SCEV). LoopLoadElim
  28/31, LoopDistribute 25/28 (left: loop-vectorize in the pipeline, PGSO).
- LoopLoadElimination (`lle.goose`), LoopDistribute (`loop_distribute.goose`), LoopVersioning
  (`loop_versioning.goose`: versionLoop, addRuntimeChecks/expandBounds, the noalias scopes, CloneBasicBlock /
  cloneLoopWithPreheader / remapInstructionsInBlocks for innermost loops; VMaps are one HMap keyed by (VMap id, value),
  id 0 = LoopVersioning's, 1 + partition for LoopDistribute). SCEVExpander's predicate expansion is at the end of
  scev_expander.goose. LLE's getPtrStride runs against its PSE copy with `laa_no_strides` (empty StridesMap).
  Not ported (loud): cloning loops with subloops, dbg_assign records in cloned blocks, metadata-as-value operands
  that need remapping, PGSO with a cached ProfileSummaryInfo.
- More sweeps (0 differs, 0 bad-ir): loop-load-elim, loop-distribute -enable-loop-distribute, loop-versioning
  (whole-file, --per-function, --with-test-flags each); `sroa,loop-mssa(loop-rotate,licm),loop-distribute,
  loop-load-elim,loop(loop-idiom,loop-deletion)` and `sroa,loop-mssa(loop-rotate,licm),loop-versioning` over the corpus
  and tests/perf/compile; `sroa,loop(loop-rotate,indvars,loop-idiom,loop-deletion)` and
  `sroa,loop(loop-instsimplify,loop-simplifycfg,loop-deletion)` on tests/perf/compile. (The `instcombine`-in-front
  differences on IndVarSimplify/eliminate-backedge.ll and lua.ll are fixed: see "Multi-pass pipeline sweeps".)
- Speed (by hand, no `@perf` line times these passes; tests/perf/scaling/loops-many, CPU s, LLVM vs Goose): n500
  every pass 0.01-0.06 vs 0.01-0.09; n2000 loop-deletion 2.96/3.27, loop-idiom 3.18/3.24, loop-load-elim 2.89/3.25,
  loop-distribute 2.81/3.29, loop-versioning 2.84/3.28, print<access-info> 3.01/3.19, loop-instsimplify and
  loop-simplifycfg 0.02/0.02. The superlinear part is ScalarEvolution's loop guards (every preceding loop), the same in
  LLVM; Goose is within 1.2x.
- Sweeps (0 differs, 0 bad-ir; whole-file, --per-function, --with-test-flags and both): loop(loop-deletion),
  loop-mssa(loop-deletion), loop(loop-instsimplify), loop-mssa(loop-instsimplify), loop(loop-simplifycfg),
  loop-mssa(loop-simplifycfg), loop(loop-idiom), loop-mssa(loop-idiom) -verify-memoryssa, loop(loop-idiom) with
  `-mtriple=x86_64 -mcpu=corei7`; print<access-info> and print<access-info><allow-partial> (--analysis). Loud
  leftovers: separate_storage, unknown X86 CPUs, index widths
  over 64 bits, a global with metadata in a check group.

## LoopUnroll, LoopPeel, the runtime remainder (loop_unroll*.goose, loop_peel.goose, value_mapper, clone_function)

- ValueToValueMapTy is `vmm_*` (value_mapper.goose): maps live on a stack (`vmm_mark` / `vmm_release`, released by the
  pass around each loop), keys are value ids or `-2 - md` for the MD() map, values plain ids; an erased mapped value
  reads as -1 (WeakTrackingVH), RAUW is not followed (goose_inline plans a tracking flag). `remap_instruction` sets
  every mapped operand, identity mappings of globals/constants included (Use::set changes use-list order).
- CloneBasicBlock has two naming orders: with F (peel, unswitch, runtime) the block is appended and named first;
  without F followed by F->insert (UnrollLoop) the instructions' names are registered first, then the block's
  (`clone_basic_block_insert`).
- UnrollRuntimeLoopRemainder's own UnrollLoop call (-unroll-remainder) is made by unroll_loop right after it
  returns (no recursion: unroll_loop is phase1 / runtime / remainder-unroll / phase2); same order as LLVM.
- The AssumptionCache is never invalidated in LLVM (AssumptionCache::invalidate returns false): loop-unroll keeps
  the cache across loops and registers cloned assumes like LLVM; peeled clones are *not* registered (LLVM doesn't).
  SCEV now reads AC.assumptions() (`ac_assumptions`, registration order) instead of scanning the function.
  Since the analysis-manager work (DESIGN §9.1) there is one cache per function, never invalidated (only
  `fam_clear`), `ac_invalidate()` is gone, and ir.goose's `rauw` calls `ac_rauw` itself (the explicit calls left in
  passes are harmless).
- `vt_fn_has_assumes` caches "this function has an assume": code that inserts the first llvm.assume must call
  `vt_invalidate_assumes()` (ConnectEpilog does).
- loadCSE builds the loop-scoped MemorySSA in the function's MemorySSA tables (`mssa_build_loop`) and invalidates
  them afterwards; loop-unroll doesn't preserve MemorySSA anyway.
- TTI: unrolling/peeling preferences of BasicTTIImplBase for x86 (`tti_get_unrolling_preferences`, scheduling model
  of the TuneCPU, `x86_tune_sched`); getInstructionCost with simplified operands (`tti_ovr_inst/tti_ovr_ops`); scalar
  getIntrinsicInstrCost fallbacks for memcpy (4), memset/memmove (1), fabs (2), fmuladd (FMA legal or fmul+fadd,
  x86_fp80 too), sin/cos/exp*/log*/pow (libcall cost), floor/ceil/trunc (SSE4.1 or libcall). Anything else still fails
  loudly (since replaced by the full x86 TTI, see "X86 TTI and print<cost-model>").
- inst_set_md(iv, kind, -1) now erases the attachment (setMetadata(K, nullptr)).
- Not ported (loud): -forget-scev-loop-unroll, -unroll-add-parallel-reductions, PGSO, -disable-advanced-peeling,
  SplitEdge of a critical edge, splitBlockBefore of a multi-predecessor block, FS discriminators, atom groups.

## SimpleLoopUnswitch (simple_loop_unswitch*.goose)

- MemorySSAUpdater::updateForClonedLoop / updateExitBlocksForClonedLoop are in mssaupdater.goose
  (`msu_update_for_cloned_loop`, `msu_update_exit_blocks_for_cloned_loop`): the clone helpers take a vmm map
  (`msu_vmm`) and a block set as the cloned region (`msu_region = -2`).
- Two SwitchInstProfUpdateWrappers are alive at once in unswitchTrivialSwitch; profdata's wrapper is a single global,
  so the switch's weights are handled with local arrays there.
- collectUnswitchCandidatesWithInjections iterates a DenseMap keyed by pointers: with candidates for more than one
  compared value the order isn't reproducible, so that case fails loudly.
- Uses goose_loopmisc's loop_utils.goose (containsIrreducibleCFG, LoopBlocksRPO, RecursivelyDeleteTriviallyDead with
  MSSAU); unroll_utils.goose and loop_utils.goose both port LoopInfo::erase (written concurrently; merge later).

## SLPVectorizer (slp*.goose): state and next steps for a successor

- **Done (milestone 2, tree building, 2026-11-12; milestone 3, up to the cost decision, 2026-11-13):** everything from
  the seeds to "SLP: Found cost" for store chains and lists, verified against the assertions opt's `-debug-only=SLP`
  trace (below). Files, in data-flow order (each names its LLVM functions in the header):
  - `slp_util.goose`: SLPUtils.cpp and the helpers at the top of SLPVectorizer.cpp (BinOpSameOpcodeHelper,
    InstructionsState as `SIS {main, alt, copy}`, getSameOpcode, convertTo, isCommutative, getNumberOfParts, the
    mask/order helpers), the SLP scratch hash table `sh_*` (64 slots keyed by (slot, a, b), O(1) clear per slot; keys
    must stay below 2^56, sh_k1 checks) and the `-debug-only=SLP` trace helpers (slp_dv prints a GlobalVariable as
    its definition line, as `OS << *GV` does).
  - `slp_tree.goose`: BoUpSLP's state: TreeEntry rows `slp_te` (MinBWs live in `mbw`/`mbw_s`) with runs in `slp_vp`,
    `slp_ip`, `slp_opl`; the slot registry `SH_*`; ExtraBitWidthNodes as an emulated DenseSet<unsigned> (`ebw_*`,
    bucket order = begin() order, persists per function like LLVM's).
  - `slp_ops.goose`, `slp_loads.goose`, `slp_build.goose`, `slp_stores.goose`, `slp_phis.goose`: as before.
  - `slp_sched.goose`: BlockScheduling including ScheduleCopyableData (a copyable is an `slp_sd` row with `cd` set;
    its four maps are global slots whose rows carry their `bs`; reads filter by bs and region).
  - `slp_keys.goose`: generateKeySubkey, getRdxKind, AnalyzedReductionVals (shared by slp_hr and slp_transform).
  - `slp_gather.goose`: getLastInstructionInBundle, tryToGatherExtractElements, isGatherShuffledEntry, getGatherCost,
    isUndefVector with a use mask, getOperandInfo.
  - `slp_reorder.goose`: getReorderingData (+ findReusedOrderedScalars, clusterSortPtrAccesses, the PHI order),
    isProfitableToReorder, reorderTopToBottom, reorderBottomToTop (libstdc++ heap), external store users.
    `-slp-reorder-debug` (goose only) prints the orders.
  - `slp_transform.goose`: transformNodes, reorderGatherNode, canConvertToFMA, the select matchers.
  - `slp_minbw.goose`: computeMinimumValueSizes / collectValuesToDemote (BitWidth and IsProfitableToDemote are the
    globals `mb_bw` / `mb_prof`, shared by reference across the recursion as in LLVM).
  - `slp_bvcost.goose`: BaseShuffleAnalysis (peekThroughShuffles, createShuffle), ShuffleCostEstimator and
    processBuildVector for the cost. Made-up constant vectors are `cv_*` (negative "values").
  - `slp_entrycost.goose`: getEntryCost and helpers; `slp_treecost.goose`: buildExternalUses, inst counts,
    loop-aware scaling, calculateTreeCostAndTrimNonProfitable, getTreeCost, isPoorThroughputOp.
  - `slp_pipeline.goose`: the sequence after buildTree for stores and lists; reductions call
    slp_after_tree_reduction, which stops at the cost model (HR's getReductionCost is not ported).
- **Verification:** `tools/slp_debug_compare.py LIST` runs the assertions opt (`/persistent/llvm-rewrite/llvm-23.1.5-
  assert/bin/opt -debug-only=SLP`) and ours (`bin/opt -debug-only=SLP`, which prints the same LLVM_DEBUG lines on
  stderr) and checks that our filtered trace is a prefix of LLVM's (ours stops at its first loud failure). Over the
  1326 RUN lines of tests/imported/llvm/Transforms/SLPVectorizer (LIST: one `x<TAB>file<TAB>flags` line per RUN line,
  built from each file's `; @opt:` flags): 0 differ, 953778 trace lines compared. The block after "SLP: Recalculate
  costs after tree trimming." is skipped (LLVM iterates a pointer-keyed DenseMap there). Add new line kinds to its
  `KINDS` list as their LLVM_DEBUG lines get ported.
- **The boundary**, loud failures over those 1326 runs: vectorizeTree (codegen) 837; reductions at the cost model 128;
  tryToVectorizeGatheredLoads 86; struct-returning calls 67; const.rdx 16; strided/compressed load costs 14;
  vectorizeGEPIndices 11; getWidenedType of a struct 7; matchesShlZExt 4; tryToReduceOrdered 4;
  emitScaleForReusedOps 4; getVectorCallCosts without a target 4; poor-throughput seeds 3; 137 run to the end.
- **Sweeps** `--passes slp-vectorizer` (0 differs / 0 bad-ir everywhere; the rest loud): whole-file 7233 identical
  of 8594, `--per-function` 67526 of 71571, `--with-test-flags` 8495 of 10974, tests/perf/compile 4/4 loud; no
  failure group other than "not ported" / "not supported".
- **Codegen (2026-12-23, goose_vector):** slp_vec.goose ports vectorizeTree() / vectorizeTree(E), the
  ShuffleInstructionBuilder, gather, processBuildVector's codegen, the postponed gathers (needToDelay: a stub
  `load <VF x ty>, ptr poison` replaced after the root is emitted), optimizeGatherSequence and the deferred deletion.
  slp_gload.goose ports gatherPossiblyVectorizableLoads + tryToVectorizeGatheredLoads (its segmented-load branch is
  dead on X86: isLegalInterleavedAccessType is false). Note LLVM 23.1.5's gatherPossiblyVectorizableLoads appends
  *two* identical new lists for a load that matches no list (`emplace_back().append(Data)` then
  `AddNewLoads(emplace_back())`); ported as is. L1.vectorize.slp opt 61 -> 360, L2.pipeline-O2 201 -> 232.
- **Reductions (2026-12-23, goose_vector):** slp_hr.goose now ports all of tryToReduce (TrackedVals as
  WeakTrackingVH handles, VectorizedVals, RequiredExtract, LocalExternallyUsedValues, getReductionCost, the
  emission: createOp, createSingleOp, both emitReduction, emitScaleForReusedOps, emitReusedOps, FinalGen /
  FixBoolLogicalOps) and tryToReduceOrdered; slp_vec.goose's slp_vectorize_tree_rdx is vectorizeTree(
  ExternallyUsedValues, ReductionRoot, VectorValuesAndScales) and SplitVectorize nodes are emitted (slp_vt_split).
  Trap met: after a successful TryToVectorizeHelper, tryToVectorizeSequence keeps the *previous* candidates
  (VL.swap(Candidates)), not the vectorized list; getting that wrong produced wrong output. Traps:
  - The HorizontalReduction has its own IRBuilder (insert point, debug location, FastMathFlags) next to BoUpSLP's;
    both are vcb_*, so hr_try_to_reduce saves/restores the insert point around vectorizeTree and applies its FMF
    (`hrb_fmf`) to every FP instruction it creates (IRBuilder::setFPAttrs).
  - Both builders are IRBuilder<TargetFolder>: `vcb_tf` (vector_combine.goose) makes vcb_* fold intrinsics with all
    constant operands, casts via ConstantFoldCastOperand and runs ConstantFoldConstant on folded constant
    expressions (that is what turns a `gep (i8, @a, i16 1)` element into `i64 1`).
  - Never hold a SH_TMP* slot across transformNodes / the cost model: tryToReduce's sets have slots 57-62.
  - tryToReduce calls calculateTreeCostAndTrimNonProfitable(VL) without the RdxRoot (only tryToReduceOrdered
    passes it); matchOrderedReduction reverses the leaves to the accumulation order.
- **Next steps, in order:**
  1. REVEC (-slp-revec, slp_revec) is ported: vector-typed "scalars" widen to <VF*n x T>; masks over elements
     become lane masks in BaseShuffleAnalysis::createShuffle (sib_create_shuffle / bsa_create_shuffle_cost, by the
     builder's ScalarTy) and in the split / alternate / compress codegen; BaseShuffleAnalysis::getVF is in ScalarTy
     units (sib_get_vf / ce_get_vf) while `getNumElements() != Mask.size()` checks stay in lanes; the
     ShuffleCostEstimator's null / all-ones constants (cv_new) are widened like getWidenedType (lanes of the element
     type). LLVM's split-node resize copies createReplicatedMask(Scale, VF*Scale) into a CommonVF-sized buffer,
     which overflows when VF*Scale*Scale > CommonVF: that path fails loudly.
  - Struct-returning calls (checkEVsForVecCalls) are done: an ExtractValue node with STE.struct_ev (LLVM's
    StructEVIndices; the indices are those of the node's main extractvalue) has the calls as operand 0;
    getWidenedType of a struct is a struct of vectors (slp_num_elements = getNumElements of struct-of-vectors);
    external uses of a struct scalar are keyed by (scalar, extractvalue indices) in ScalarToEEs / StructFieldExtracts
    / ExtractCostCalculated, and the extractvalue user is RAUWed and erased.
- **Design notes:** buildTreeRec can't hold growable locals across its recursion, so every list it passes down is a
  run of the tree pools (appended, never shrunk until deleteTree); the operand lists built for a node *are* the node's
  operands (TreeEntry::setOperands copies in LLVM, but nothing changes the local copy afterwards). Helpers it calls
  are non-recursive and may use locals. The `SH_TMP*` slots are short-lived scratch: never hold one across a call
  that can reach buildTree or the scheduler (the scheduler uses SH_TMP0..4); long-lived sets get their own slot.
  generateKeySubkey's hash_codes are reproduced as 64-bit mixes of the same components (only equality matters).
- Pass registration: P_SLP_VECTORIZER (421); accepted flags: vectorize-slp, slp-vectorize-hor(-store),
  slp-postprocess-stores-operands, slp-non-vectorizables-as-reductions, slp-vectorize-poor-throughput,
  slp-threshold, slp-recursion-max-depth, slp-max-reg-size, slp-min-reg-size, debug-only (traces). The code also
  reads (defaults only, the flags are still unknown options) slp-max-look-ahead-depth, slp-copyable-elements,
  slp-split-alternate-instructions, slp-phi-vectorization-budget, slp-enable-masked-stores, slp-schedule-budget,
  slp-cost-loop-trip-count, slp-min-tree-size, slp-max-vf, slp-vectorize-non-power-of-2: add them to KNOWN_FLAGS
  once the cost model exists (their effects reach it).
- Perf: no `@perf` benchmark times SLP; the pass fails loudly on tests/perf/compile (trees reach the cost model).
- Goose traps met here: `slp_vp[x as i64..y]` parses `as i64..` as a type ("variable mode (..) applies only to ADT
  type names"): write `slp_vp[(x as i64)..y]`. ic_common.goose's helpers are in `namespace ic` (unknown function
  otherwise). A function that shrinks a pool can't be called while a slice of that pool is a live argument.
## VectorCombine and the vectorizer TTI layer (vector_combine.goose, vector_combine2.goose, tti_vec.goose, vecutils.goose)

- vector_combine.goose: state, InstructionWorklist (vc_wl + VM_PASS0 as WorklistMap), replaceValue / eraseInstruction /
  RecursivelyDeleteTriviallyDeadInstructions with the NextInst callback (VS_PASS1 = Visited), the builder, and the
  folds from vectorizeLoadInsert to foldConcatOfBoolMasks; vector_combine2.goose: the rest of the folds, FoldInst and
  vector_combine_run. Fold-local sets use VS_PASS0.
- The builder `vcb_*` is IRBuilder<InstSimplifyFolder> (SimplifyQuery(DL): vcf_begin sets sq_no_dt/ac/tli and clears
  dc_active). The folds that make a local `IRBuilder<> Builder(I)` call vcb_local(I), which switches the same global
  builder to ConstantFolder mode (vcb_cf) until the next FoldInst. CreateUnaryIntrinsic inserts the declaration before
  folding; CreateIntrinsic(RetTy, ...) finds the overload types by matching the signature (vc_decl_for_signature).
- instsimplify.goose has simplify_shufflevector_mask (simplifyShuffleVectorInst on a mask in is_ops) for the
  folder; simplify_shufflevector is a wrapper. loads.goose has ld_safe_to_load_unconditionally_ty_acdt
  (isSafeToLoadUnconditionally with the caller's AC and DT, which also makes ScanFrom the context instruction).
- tti_vec.goose (`tv_*`) is the TTI front end for the vectorizers: every query dispatches to X86TTIImpl or the
  NoTTIImpl defaults (shuffles/inserts/extracts/memory/reductions 1, scalarization overhead 0, register width 32,
  min vector register width 128, 8 registers) and copies masks / demanded elements into mk_pool. SLP should use it.
- foldSelectShuffle's AddShuffleMaskAdjustedCost divides an InstructionCost (fixed point, granularity 4): its costs
  are kept in quarter units (vcq) so fractional results compare like LLVM's.
- Not ported (fail loudly): scalarizeVPIntrinsic past its splat/all-true-mask checks, foldBitcastOfVPLoad of a
  vp.load, foldSelectsFromBitcast with more than one condition group (DenseMap order), CreateInBoundsGEP in
  ConstantFolder mode (no caller). foldSelectShuffle's null-dereference paths (non-instruction binop operands that
  pass the use checks, a -1 inner mask index) fail loudly where LLVM would crash.
- Perf: VectorCombine is a single pass over the function plus a worklist; no scaling benchmark exercises it (the
  perf corpus is scalar after sroa), so no number yet.

## X86 TTI and print<cost-model> (tti*.goose, x86_lower.goose, gen_x86*.goose)

- L1.analysis.cost-model COMPLETE: all 122 imported CostModel tests (941 RUN lines, all four cost kinds, 136 CPUs
  reachable) and the hand-written tests/analysis/cost-model/*. Sweeps with `--with-test-flags`:
  `print<cost-model> --analysis` 9662 identical / 0 differs (the 525 loud ones are other passes' cl::opts in the
  files' RUN lines); `simplifycfg`, `loop-unroll`, `licm`, `aggressive-instcombine`: 0 differs and no TTI loud
  failures left (before: ~200-350 per pass, mostly unknown CPUs and unported fallbacks).
- tests/perf/compile (not in sweeps): `print<cost-model> -cost-kind=all` output is byte-identical to LLVM's on
  oggenc, SPASS and sqlite3; goose takes 0.29 / 0.72 / 0.21 s (LLVM 23 / 54 / 13 s, dominated by its unbuffered
  stderr, so no meaningful ratio). No perf benchmark times the TTI by itself.
- Structure follows LLVM's: `x86_*` = X86TTIImpl (and every `thisT()->` call), `bt_*` = BasicTTIImplBase bodies,
  `base_*` = TargetTransformInfoImplBase, `tl_*`/`xl_*` = TargetLowering. Nearly everything is `recursive fn`
  (the cost functions call each other in cycles), so shuffle masks / demanded-element sets are runs in the global
  `mk_pool` (mark/release) and IntrinsicCostAttributes rows in `ica_tab` (ica_mark/ica_release); never keep a
  growable local in these functions.
- Costs: i64 InstructionCost with `TTI_INVALID`; combine with `tc_add`/`tc_mul` only. Operand infos are
  `kind * 4 + props` (tti_operand_info).
- MVT = MVT::SimpleValueType number (gen_x86target.goose), EVT = i64 (x86_lower.goose header): ranges like
  `MVT_FIRST_INTEGER..MVT_LAST_INTEGER` come from `llvm-min-tblgen -gen-vt`, so ordering-dependent loops of
  computeRegisterProperties are exact.
- The subtarget: x86_subtarget_init(triple, fv) rebuilds the lowering tables (xl_build: initActions, the generated
  constructor, computeRegisterProperties; ~150 KB of tables) only when the (triple, cpu, tune, features, widths,
  soft-float) key changes. Callers switching between functions (inline_cost.goose's areInlineCompatible) pay one
  rebuild per switch.
- Generators: `python3 tools/gen_x86target.py` (needs `tools/build_min_tblgen.sh`'s llvm-min-tblgen and clang for
  VPIntrinsics.def) and `python3 tools/gen_x86lower.py` (reads gen_x86target.goose for the getter names). CPU and
  feature lists come from TableGen's own `--print-records` of X86.td, so `!listremove` lists (alderlake, znver4,
  ...) and nameless features (ProcIntelAtom) are exact. gen_x86lower.py is a small C++ statement/expression
  parser; anything it doesn't know stops it (add the construct, don't hand-edit the output).
- Not ported (fail loudly): getVectorTypeBreakdown / getNumRegisters of scalable types, vp.icmp/vp.fcmp with an
  instruction (VPCmpIntrinsic::getPredicate), vp.strided memory intrinsics, modf/sincos/sincospi vector libcalls,
  loop.dependence masks, get.active.lane.mask / vector.match / histogram, getIntImmCostInst of an icmp with an
  instruction (computeKnownBits). Not ported, no caller yet: getAddressComputationCost, getPointersChainCost,
  getIntImmCostIntrin, getPartialReductionCost, enableMemCmpExpansion, isLSRCostLess.
- getInterleavedMemoryOpCost (AVX512/AVX2/SSE and the BasicTTI fallback) and the register-class / legality
  queries (getRegisterBitWidth, getNumberOfRegisters, getMaxInterleaveFactor, isLegalMasked*, getStoreMinimumVF,
  isLegalAltInstr, ...) are ported for the vectorizers but not reachable from print<cost-model>, so untested.
- Traps: a `pad` variable name is a keyword; generated getters must skip non-identifier subtarget fields
  (`ReservedRReg[X86::EDI]`); `isa<IntrinsicInst>` holds for calls of any `llvm.*` function, known or not.
- Process: run the full check *after* every rebase. Twice the rebase pulled in other goose commits (L2.inline)
  that used the old TTI helpers; the first push broke the build until 32e6b80.

## CGSCC, FunctionAttrs and the inliner (lcg, cgscc, function_attrs, inline_cost, inline_function, inliner, psi)

- The inliner's state lives in globals that are reset per InlineFunction call (`ifi_*`, `cci_*`, the funclet unwind
  memo `uw_memo_*`, the memprof trie `tr_*`); none of it survives a call, so nested users must not interleave.
- Goose forbids growable locals live across a call into the same recursive cycle (§7.8): recursive walks (the memprof
  trie, getUnwindDestToken) keep their worklists/buffers in globals with marks, or iterate linked lists in place
  (the trie's caller lists are kept sorted on insertion to reproduce `std::map` order without sorting arrays).
- `pad` is a Goose keyword (cost a build); EH pad variables are `ehp`.
- Funclet EH: `eh_parent_pad` reads a funclet pad's parent from its *last* operand (the parser's layout) and a
  catchswitch's from operand 0; a catchswitch has an unwind dest iff `bits & 1`. ConstantTokenNone is
  `c_simple(VK_CTOKENNONE, T_TOKEN)`.
- `checkStrictFP` had its direction reversed until 2026-11 (a strictfp *callee* can't go into a non-strictfp caller);
  the sweeps did not notice because the corpus has a single strictfp inlining test. The expected output of that test
  shows `nobuiltin` call-site attributes the pass never adds: the harness canonicalizes through llvm-as/llvm-dis and
  the bitcode reader's UpgradeFunctionAttributes (StrictFPUpgradeVisitor) rewrites strictfp call sites in
  non-strictfp functions.
- tryPromoteCall needed ConstantFolding of GEPs with `inrange` (cfold.goose symbolic_gep: the ranges are shifted by
  the accumulated offset and intersected; only non-wrapping 64-bit ranges, loud otherwise).
- BasicAA now reads `separate_storage` assumptions (aa.goose bas_separate_storage) instead of refusing them.


## IPO over globals and arguments (L2.globals, L2.ipo-args: ipo_globals, globalopt, evaluator, ipo_args, argpromotion)

- **Sweeps** (2026-11, every round-tripping corpus file, ~8080): `globalopt` (8078 identical, 1 loud: explicitly
  unknown branch weights when shrinking a global to bool in a profiled function), `globaldce`, `constmerge`,
  `strip-dead-prototypes`, `elim-avail-extern`, `internalize`, `deadargelim`, `assign-guid`, `argpromotion`,
  `argpromotion,function(mem2reg)`: 0 differs, 0 bad-ir, 0 loud. `--with-test-flags` for globalopt, globaldce,
  constmerge, deadargelim, internalize, elim-avail-extern, argpromotion: 0 differs (the ~626 loud ones are other
  passes' cl::opts). `globalopt --per-function`: 70742 identical, 0 differs (3 loud: ppc_fp128 literals).
  tests/perf/compile: globalopt, globaldce, deadargelim, constmerge, internalize, elim-avail-extern, argpromotion,
  `function(sroa),globalopt,globaldce,constmerge`, `cgscc(inline,argpromotion)`,
  `function(sroa),globalopt,cgscc(argpromotion),deadargelim,globaldce`: all identical.
- **Speed**: `perf` scaling/globals `-passes=globalopt`: k = 1.01 (LLVM 1.08), 0.4-1x LLVM's CPU. By hand on the
  four perf/compile programs every IPO pass costs about the same as LLVM's or less. Every set that LLVM keeps in a
  SmallPtrSet/DenseMap is a hash set here (visited users, comdat members, dependency edges, the changeable-CC
  cache); linear `position()` scans made globaldce on sqlite3 and C++ modules with many comdats quadratic.
- **A blockaddress is a user of its function here** (operand 0), not in LLVM 23: every use walk of a function skips
  VK_BLOCKADDR (`ig_use_empty`, `go_users`, `ia_has_address_taken`). When a body moves to a new function
  (`ig_splice_body`), the blockaddresses are re-pointed with `const_handle_operand_change`. Erasing a block whose
  address is still used replaces the blockaddress by `inttoptr (i32 1 to ptr)` like ~BasicBlock
  (`ipo_drop_block_addresses` in ipoutil.goose; func_erase_from_parent / func_drop_all_references call it).
- **RAUW of a global or constant** must re-unique its constant users: use `ig_rauw` (value handles, debug-record
  tracking, ConstantAsMetadata in MDTuples/DI nodes and `metadata` call operands, then `rauw_with_constants`),
  never the plain `rauw`. Erasing a global goes through `ig_erase_global(v, salvage)`.
- **Function signature rewriting** (DAE, ArgumentPromotion): `ig_new_function` (unlinked, unnamed arguments, own
  symbol table), `ig_fn_copy_attributes_from`, `ig_insert_global_before`, `ig_take_name`, `ig_create_call_like`
  (fresh call: tail kind, cc, attributes and !prof/!dbg are set by the caller), `ig_splice_body`. ArgumentPromotion
  creates NF *with* F's name, so inserting it bumps the module's unique-name counter before takeName (as in LLVM).
- **Evaluator**: one instance (`ev_begin`/`ev_end`); MutableValue/MutableAggregate are records, the ValueStack a
  hash map keyed by (frame serial, value), ExecutedBlocks the same map with negative keys. Alloca temporaries are
  detached globals, destroyed (uses -> null) in `ev_end` as ~Evaluator does.
- **Not ported (loud)**: SRA of a global with debug info (transferSRADebugInfo), `-avail-extern-to-local` for
  functions, `-internalize-public-api-file`, glob brace expansion, ArgumentPromotion of a function with `!type`
  metadata. OptimizeNonTrivialIFuncs is not ported: TTI::isMultiversionedFunction is false on X86, so it never
  changes anything; coldcc needs BFI only when TTI::useColdCCForColdCall, false on X86.
- datalayout.goose now parses `A<n>` (alloca address space, `dl_alloca_addr_space`); vt.goose's
  stripAndAccumulateConstantOffsets handles addrspacecasts between index widths (GEP offsets at the GEP's own width,
  stop when they don't fit).

## LoopVectorize (in progress; DESIGN.md §17)

- Register pressure in computeBestVF (2026-12-25): shouldConsiderRegPressureForVF (-vectorizer-consider-reg-pressure,
  else only VFs above MaxPermissibleVFWithoutMaxBW with -vectorizer-maximize-bandwidth) adds VPRegisterUsage::
  spillCost (vru_spill_cost: 2 per register over the budget, -force-target-num-vector-regs overriding every class).
  Found by sweeping `-vectorizer-maximize-bandwidth -mattr=+avx2` (8 silent before, 0 after). The
  -enable-ind-var-reg-heur flag was read under a wrong name (enable-ind-var-register-heur).
- `-scalable-vectorization=on|preferred` (2026-12-25) is SK_PreferScalable. X86 has no scalable registers; the
  base TTI reports 32 bits for every register kind, so under `-force-target-supports-scalable-vectors` without a
  target a loop whose widest type fits in 32 bits has a `vscale x 1` candidate (cfg_scalable_candidates): planning
  fails loudly there (scalable VF candidates are not ported: the CM keys, the vf > 1 sites and computeBestVF across
  fixed and scalable plans would all need the scalability). Sweep with
  `-scalable-vectorization=on -force-target-supports-scalable-vectors` over LoopVectorize: 0 silent, 298 loud.
- YAML remark files (2026-12-25): remarks.goose has a structured remark (rm_start, rm_str = `<< "text"`, rm_nv =
  `<< ore::NV(Key, Value)` with the value's location, rm_finish: hotness threshold, then the file, then stderr) and
  a port of yaml::Output's state machine (ry_*: state stack, Padding, Column, flow-mapping wrap at column 70,
  needsQuotes, block scalars). Every LV / LAA / VPlanConstruction remark is built that way, with LLVM's remark names
  (lv_report_failure / lv_report_info take the ORETag; LAA's report keeps its name and argument list, which LV
  re-emits after "loop not vectorized: "); transform-warning (o2_small.goose tw_warn) writes `!Failure` documents.
  rm_emit (text only) fails loudly while a file is requested, and opt.goose rm_yaml_check_pipeline accepts only
  adaptors, analyses, loop-vectorize, transform-warning and passes whose LLVM sources emit no remarks (instcombine,
  simplifycfg, sroa, ...). Not supported: `-pass-remarks-output=-`, the bitstream format, regex filters, hotness
  for transform-warning. Verified: every LoopVectorize `@opt` line with a remark file, and loop-vectorize with a file
  (also with hotness) over all imported Transforms tests.

- **Epilogue vectorization (2026-12-23, goose_vector): lv_epilogue.goose.** selectBestEpiloguePlan (ProfitableVFs
  are recorded in lv_pass's computeBestVF loop; the epilogue plan is a duplicated archive slot), preparePlanForMain/
  EpilogueVectorLoop, the epilogue skeleton (lv_exec's lvx_epilogue_skeleton), connectEpilogueVectorLoop.
  lvx_execute_plan_kind is executePlan with its EpilogueVectorizationKind (no expandSCEVsToVPInstructions for the
  main/epilogue kinds, removeBranchOnConst(OnlyLatches)). Only one plan is loaded at a time, so what the epilogue
  needs from the executed main plan (the ResumeForEpilogue IR values, keyed by the scalar header's IR phis) is read
  out before switching (lve_read_main_resume_values). With -force-vector-width and -epilogue-vectorization-force-VF
  plan() builds the epilogue VF's plan first and computeBestVF picks the second one, as LLVM does. VP branch weights
  (min-iteration check, runtime check blocks, middle terminator, the epilogue check) are vp_md_set + pd_create.
  Not supported (loud): FindIV reductions with a sunk expression in the epilogue (LLVM rejects them too), partial
  sub-reductions.

- **Reductions, recurrences, early exits (2026-12-25, goose_vector).** Fixed-order recurrences (vplan_construct
  sink/hoist + FirstOrderRecurrenceSplice; vplan_transforms adjustFirstOrderRecurrenceMiddleUsers); AnyOf in
  lv_plan's addReductionResultComputation; FindLast -> FindIV with a sentinel or a boolean any-of fallback
  (vpt_optimize_find_iv_reductions), handleFindLastReductions (ExtractLastActive), handleMultiUseReductions +
  handleFirstArgMinOrMax (argmin/argmax), the epilogue resume values and frozen starts of AnyOf / FindIV
  (lv_epilogue). Uncountable early exits, read-only style (vplan_early_exit.goose: areAllLoadsDereferenceable,
  handleUncountableEarlyExits with the vector.early.exit dispatch chain; expandBranchOnTwoConds; FirstActiveLane /
  ExtractLane / LastActiveLane / MaskedCond lowering and execution; the dispatch blocks' LoopInfo;
  optimizeEarlyExitInductionUser). The side-effect style (MaskedHandleExitInScalarLoop) fails loudly.
  Traps found on the way: `ty_bits` is 0 for FP types (use `cf_prim_bits` for getScalarSizeInBits); `vp_live_in(-1)`
  used to alias another VPValue silently (now fatal); addReductionResultComputation must keep the exiting value it
  read *before* dropping the header-mask select from the phi (tail-folded reductions reduce the select);
  LoopVectorize's OptForSize uses shouldOptimizeForSize with the cached PSI (PGSO with require<profile-summary>).
- **In-loop and ordered reductions (2026-12-25).** lv_cost's lv_collect_in_loop_reductions fills lvp_in_loop_rdx and
  InLoopReductionImmediateChains (lvc_inloop_chain); cm_reduction_pattern_cost is getReductionPatternCost. VPlan:
  vpt_create_in_loop_reduction_recipes (VPR_REDUCTION = VPReductionRecipe: ops chain, vec op, optional condition),
  its execute / computeCost / unrolling (ordered chains run through the phi's parts). convertToAbstractRecipes
  makes the same matches and cost decisions as LLVM (incl. ExtendAndReplaceConstantOp's plan change) but fails
  loudly where LLVM would build a VPExpressionRecipe. Quirk kept: LLVM's legacy pattern cost passes the descriptor's
  FMF and the VPlan cost passes the recipe's FMF (an engaged empty FMF makes TTI cost an *ordered* reduction).
- **More LV pieces (2026-12-25).** handleMaxMinNumReductions (NaN early exit), truncated reductions, FMin/FMax as
  compare + select (explicitly unknown !prof "loop-utils" when profiled), reverse masked accesses, masked div/rem
  intrinsics (+ narrowing), widened pointer inductions, FP scalar IV steps, reverse interleave groups, replicated
  llvm.assume (AssumptionCache), the llvm.loop.vectorize.body / .epilogue tags with remarks enabled
  (opt_remarks_enabled in flags.goose, set by opt.goose). SCEV: createAddRecFromPHIWithCasts with its
  PredicatedSCEVRewrites cache (scev_lt sc_prw_*), IVDescriptors getCastsForInductionPHI. minsize functions use
  TCK_CodeSize (LV_KIND in lv_cost.goose is VFSelectionContext::CostKind; convertToAbstractRecipes' two
  TCK_RecipThroughput queries stay fixed, as in VPlanTransforms.cpp), with the tie-break and the pred-block divisor;
  sweeps of `forceattrs,loop-vectorize -force-attribute=minsize` (also +avx2): 0 silent (2026-12-25). Still loud: scalable VFs, VPExpressionRecipe, active lane masks, masked
  interleave groups, partial-alias masking, struct-returning vector variants. Struct-typed values (with.overflow /
  sincos-style calls: toVectorizedTy of a struct = lv_vec_ty, BuildStructVector, widened extractvalue) are ported.
  Switches in the loop (plain-CFG Switch VPInstruction, createSwitchEdgeMasks) and followup loop metadata
  (loop_md make_followup_loop_id) are ported.
- -vector-library: veclib.goose (the TLI vector tables, from gen_vecfuncs.goose = tools/gen_vecfuncs.py over
  VecFuncs.def; InjectTLIMappings; isTLIScalarize; the TTI frem-with-TLI cost at the three LV / VPlan / SLP call
  sites that pass a TLI). opt accepts the flag only with inject-tli-mappings / loop-vectorize / slp-vectorizer
  pipelines (vl_check_pipeline): the other readers of the tables (replace-with-veclib, declare-runtime-libcalls,
  LazyCallGraph, RuntimeLibcalls, the default pipelines) are not ported and must fail loudly. llc does not know the
  flag.
- Vector-function-abi-variant mappings: vfabi.goose (tryDemangleForVFABI, getVectorVariantNames, VFDatabase). The
  demangled VFInfos are a stack (vfi_mark / vfi_release around each getMappings use). Users: LAA (calls with mappings
  and no pointer args), legality (VecCallVariantsFound, masked variants in blockCanBePredicated), the legacy cost
  (getVectorLibraryVariantFor, isScalarWithPredication), lv_plan decideCallWidening (findVectorVariant,
  areVFParamsOk; the decision packs the variant as CWD_VARIANT | fn << 8), VPWidenCallRecipe (cost = getCallInstrCost
  = 10 on X86), SLP (getSameOpcode, the call build check, getVectorCallCosts, codegen).
- Files: iv_descriptors (RecurrenceDescriptor / InductionDescriptor), lv_legality (hints, legality, LAA glue),
  lv_interleave (InterleavedAccessInfo), lv_cm (widening / uniform / scalar decisions), lv_cost (the legacy
  LoopVectorizationCostModel costs, incl. interleave groups and minimal-bitwidth truncation), lv_minbw
  (computeMinimumValueSizes + EquivalenceClasses), lv_rtchecks (GeneratedRTChecks, addDiffRuntimeChecks), lv_plan
  (tryToBuildVPlan1 / buildVPlans / tryToBuildVPlan, recipe builder, call widening decisions, replaceSymbolicStrides,
  addReductionResultComputation), vplan / vplan_utils / vplan_props (data model, matchers, recipe queries),
  vplan_construct, vplan_predicate (VPPredicator, foldTailByMasking, blends, replicate regions, hoist/sink of
  predicated memory ops, header masks), vplan_interleave (createInterleaveGroups, VPInterleaveRecipe,
  narrowInterleaveGroups), vplan_transforms, vplan_exec_transforms (unrollByUF incl. replicate regions,
  replicateByVF incl. region dissolution, convertToConcreteRecipes), vplan_execute, vplan_cost (recipe costs,
  precomputeCosts, computeBestVF pieces, register usage, selectInterleaveCount, isOutsideLoopWorkProfitable), lv_exec
  (processLoop tail, attachRuntimeChecks, loop metadata + profile weights), lv_pass (driver, computeMaxVF,
  plan()/computeBestVF).
- Done: legality; VPlan construction/execution of straight-line and if-converted inner loops; the legacy and VPlan
  cost models; plain out-of-loop reductions (incl. through header-mask blends); interleaving and scalar interleaving;
  interleave groups (no masks, no reverse groups) and narrowInterleaveGroups; runtime memory checks (diff checks,
  pointer-bound checks with hoisting, LoopVersioning noalias metadata) and SCEV predicate checks; widened intrinsic
  calls; symbolic strides; tail folding by masking (DataWithoutLaneMask) and predication with replicate regions;
  reverse accesses; minimal bitwidths; scalarized pointer inductions.
- Verification: `GOOSE_LV_DEBUG=1 bin/opt ...` prints the `-debug-only=loop-vectorize` decision and cost lines.
  Compare with `OURS_OPT=impl/goose/bin/opt scripts/lv_cost_compare.py -l LIST` (the assert opt is
  /persistent/llvm-rewrite/llvm-23.1.5-assert/bin/opt). The -O2 inputs of loop-vectorize: `scripts/o2_lv_inputs.py`
  (collect into a directory, then `--compare DIR impl/goose/bin/opt`): 887 of 919 identical, 0 differ (2026-11-13);
  imported LoopVectorize `::opt` 192 of 468.
- Next steps (each fails loudly today; rough -O2 / imported-test counts in parentheses):
  1. epilogue vectorization: selectBestEpiloguePlan (ProfitableVFs), preparePlanForMain/EpilogueVectorLoop,
     addMinimumVectorEpilogueIterationCheck, EpilogueVectorizerEpilogueLoop skeleton, connectEpilogueVectorLoop
     (15 / 29 + 9 forced-VF);
  2. uncountable early exits (10 / 3);
  3. vector-library variants: done (struct-returning variants still loud);
  4. AnyOf / FindIV / FindLast / in-loop / ordered reductions, fixed-order recurrences, stores of reductions to
     invariant addresses (3 / 45);
  5. optimizeVectorInductionWidthForTCAndVFUF (2 / 12), a new wide IV for the wide canonical IV (needs the spill
     cost of calculateRegisterUsageForPlan) (0 / 13), masked interleave groups and masked/gathered memory recipes,
     active lane masks, widened pointer inductions, switches, outer loops, scalable VFs.
- Speed: no `@perf` line times loop-vectorize. On the 919 -O2 loop-vectorize inputs (one process each), goose takes
  about a third of LLVM's user time (process start-up dominates both); no scaling problem seen.
- Outer loops (-enable-vplan-native-path; unit L1.vectorize.loop.outer): collectSupportedLoops takes outer loops with
  an explicit vectorize hint (lv_is_explicit_vec_outer_loop), legality is canVectorizeOuterLoop / isUniformLoopNest /
  setupOuterLoopInductions, computeMaxVF is computeVPlanOuterloopVF, and the plan is VPlan0 with nested loop regions
  (inner regions get a canonical IV without a type, so `vp_is_replicator` stays false for them), no predication,
  tryToConvertVPInstructionsToVPRecipes (lv_plan) and optimizeInductionLiveOutUsers. The rest of the pipeline
  (optimize, executePlan, dissolveLoopRegions) handles the nested regions unchanged.
- A goose runtime error ("index -1 out of bounds ...") has no backtrace; under gdb a debug build gives one:
  `gdb -batch -ex "break exit" -ex "break _exit" -ex run -ex bt --args /tmp/opt-dbg ...` (frames are `<fn>_g`).
- Debug builds (`goose build --debug --stack-reserve 2G --cc /opt/llvm-23.1.5/bin/clang`, ~1 min instead of ~4.5 min)
  catch `as` range errors that release builds wrap. Build into /tmp, copy to bin/opt and sweep with `--no-build`;
  remove bin/opt before the real check so build.sh rebuilds the release binary.
- Goose traps: `vpr[f()]` (or `lec_val[f(g())]`) where f() pushes into the indexed table evaluates the array before the
  call (index out of bounds); bind the id first. A `recursive fn` cycle may not call back while a growable local is in
  scope: pass runs of a global scratch stack instead (vig_stk in vplan_interleave.goose). Mutual imports work (lv_cm <->
  lv_cost, lv_plan <-> vplan_interleave). Phi incoming blocks are not operands: replacing a block's uses
  (BasicBlock::replaceAllUsesWith) needs `block_replace_phi_uses_with` on its successors too (lv_rtchecks).
- **Scalable VFs, phase 1 (2026-12-25).** A user-forced scalable VF (`-force-vector-width='vscale x N'`, or hints with
  scalable.enable when the target "supports" them) is planned with the VF's known minimum in the usual i64 and the
  global `lv_sc` (lv_legality.goose) = "the VF in use is scalable", set for the whole of lv_plan_and_execute: plans
  never mix kinds, and only the user VF is planned. Everything that builds a vector type of VF lanes passes `lv_sc`;
  runtime VFs are `vxb_element_count` (IRBuilder, execute time), `vpb_element_count` (VPlan), `lrt_runtime_vf`
  (runtime checks), `vpx_scev_element_count` (SCEV). Loud: scalable VF candidates (`-scalable-vectorization=on`,
  phase 2: the cost-model maps are keyed by the plain VF), vscale x 1, the X86 cost model with scalable types,
  vscale_range, epilogue vectorization, a forced epilogue VF, a minimum profitable trip count, isOutsideLoopWork-
  Profitable with a scalar cost (only reached with candidates). Sweeps with `'vscale x 4'` and `'vscale x 2'
  -force-vector-interleave=2` over the corpus: 0 silent (they also found a fixed-VF bug, the commuted `add (sub 0, x)`
  simplification).
- **Partial-alias masking and active lane masks (2026-12-25).** `-force-partial-aliasing-vectorization`
  (tryToEnablePartialAliasMasking in lv_pass: diff checks, no fixed-order recurrences, no reverse accesses): the CM's
  isUniform / isUniformMemOp see an unknown VF (`cm_is_uniform`), no memory runtime checks, a predicated reduction
  select, attachAliasMaskToHeaderMask (vplan_transforms) at plan construction, materializeAliasMask(CheckBlock)
  (lv_exec: `llvm.loop.dependence.war.mask` per diff check, NumActiveLanes as the clamped VF/VFxUF, the
  "vector.clamped.vf.check" block), IC 1, no epilogue. Tail-folding styles `data` (ActiveLaneMask header mask) and
  `data-and-control` (addVPLaneMaskPhiAndUpdateExitBranch, VPActiveLaneMaskPHIRecipe) are ported; loud: X86
  get_active_lane_mask costs (BasicTTI expands it via uadd_sat), unrolled lane-mask phis, wide lane masks.
- Masked interleave groups (block masks replicated per member, constant gaps masks, masked.load / masked.store;
  `llvm.vector.interleaveN` of the block mask for scalable VFs) and LV duplication-factor discriminators
  (debug-info-for-profiling: `vts_set_debug_loc_from` multiplies by UF * VF via discriminator.goose, the port of
  Support/Discriminator.h and the DILocation discriminator methods; loop_unroll / unroll-and-jam still fail loudly
  and could use `dil_clone_by_multiplying_duplication_factor`).
- VPExpressionRecipe (2026-12-25, vplan_props.goose `vp_new_expression`): members (removed from their blocks) and
  one VVK_SYMBOLIC placeholder per external operand in `expr_recipes`; members with outside users get a clone first;
  `vp_clone` of an expression clones its members (`vp_clone_plain` keeps the call graph acyclic for goose's recursion
  rule); costs (vpc_expression_cost), memory / side-effect / single-scalar queries; decompose in
  convertToConcreteRecipes. willGenerateVectors still fails loudly on one (LLVM's switch has `llvm_unreachable` there:
  undefined behaviour in a release build). Histograms (-enable-histogram-loop-vectorization):
  canVectorizeIndirectUnsafeDependences / findHistogram, widenIfHistogram, VPHistogramRecipe execute and costs (loud
  on X86: BasicTTI scalarizes the intrinsic), the interleave rule of processLoop.
- Known silent mismatches (pre-existing, only with tail folding + `-force-target-supports-masked-memory-ops`, e.g.
  `-tail-folding-policy=must-fold-tail`): pointers with huge strides (2^62+1 in
  Analysis/LoopAccessAnalysis/inbounds-gep-in-predicated-blocks.ll, 2^63-1 in DependenceAnalysis/
  rdiv-minor-algebra.ll and strong-siv-addrec-wrap.ll): LLVM widens them as (reverse) consecutive accesses under a
  SCEV no-wrap predicate, goose scalarizes them (getPtrStride / isConsecutivePtr with Assume in predicated blocks).
- **Optimization remarks (2026-12-24, remarks.goose).** `-pass-remarks{,-missed,-analysis}=` accept only the plain
  name of a pass whose remark sites are ported (`rm_ported_pass`: loop-vectorize, vplan, transform-warning,
  wholeprogramdevirt, loop-unroll-and-jam); a regex or another pass fails loudly. `-pass-remarks-with-hotness` and a
  numeric `-pass-remarks-hotness-threshold` work (`rm_begin_function` snapshots the block profile counts when LV
  starts, like the ORE's BFI); `auto` and `-pass-remarks-output` are rejected. Remarks and transform-warning's
  warnings both go to `errbuf` (flushed at exit) so their order holds. LV's sites: `lv_report_failure` /
  `lv_report_info` (createLVAnalysis), `lvh_emit_remark_with_hints`, `lv_decide_and_report` (the processLoop
  VecDiagMsg / IntDiagMsg tail, also used by the no-plan and only-VF-1 shortcuts), LAA's report with its
  location (`lai_record_at`). With remarks for loop-vectorize enabled legality runs every check
  (`lv_extra_analysis`); emitInvalidCostRemarks only checks that no recipe cost is invalid (loud otherwise). All 33
  `@analysis` lines with LV remark flags match except the scalable-codegen one; ported remark sites are every
  reportVectorizationFailure/Info and ORE->emit of LoopVectorize.cpp, LoopVectorizationLegality.cpp,
  LoopVectorizationPlanner.cpp and VPlanConstruction.cpp whose code path is ported (the scalable, divergent-target,
  histogram and epilogue-tail-folding ones stay behind their loud checks). The remark sweeps found two silent
  legality bugs that only remarks expose: canUncountableExitConditionLoadBeMoved was skipped without the
  side-effects flag, and a header phi in a cycle of phis was taken as a min/max reduction of kind None.
- One SCEVExpander at a time: GeneratedRTChecks' two expanders (SCEVExp, MemCheckExp) run one after the other; each
  phase snapshots the inserted instructions and original poison flags for the destructor's cleanup.
- IRBuilder::SetInsertPoint(Instruction) also takes the instruction's debug location: VPIRBasicBlock::execute sets
  vxb_dl from the IR block's terminator, and VPIRInstruction::execute from the next instruction (SetInsertPoint(BB,
  IP) takes IP's location), which the next created block's `unreachable` (and so its branch) inherits.

## Small passes of default<O2>, FunctionSpecialization, MergeICmps (misc_passes.goose and friends)

- **Registration**: misc_passes.goose owns pass ids 1400..1599 (`mp_is_ours`); passmgr.goose/cgscc.goose only call
  `mp_parse_function/module/cgscc` and `mp_run_*`. Pick new ids for other passes outside that range: the first range
  (400..599) clashed with vector-combine/slp-vectorizer (420/421) and silently ran the wrong pass. Their cl::opts are
  `KNOWN_FLAGS_MISC` (flags.goose); `VALUE_FLAGS_MISC` lists the non-bool ones that may be given as `-x v`.
- Full ports: lower-expect, lower-constant-intrinsics, sink, speculative-execution, div-rem-pairs, float2int,
  infer-alignment, mldst-motion, tailcallelim, callsite-splitting, alignment-from-assumptions, drop-unnecessary-assumes,
  move-auto-init, libcalls-shrinkwrap (incl. constrained fcmp in strictfp), jump-table-to-switch, called-value-propagation,
  ee-instrument, transform-warning, memprof-remove-attributes, recompute-globalsaa, loop-sink, mergeicmps, and IPSCCP's
  FunctionSpecialization (funcspec.goose).
- Early exits only (o2_small.goose; the transformation fails loudly when LLVM would start it): forceattrs, coro-early/
  cleanup/elide/split/annotation-elide, openmp-opt(-cgscc), alloc-token, annotation2metadata, annotation-remarks,
  inject-tli-mappings, lower-comment-string, cg-profile (any entry count: loud; 116 corpus files), rel-lookup-table-converter
  (x86-64 Darwin/Windows with a candidate table: loud; `-relocation-model` is not an opt option yet).
- dfa-jump-threading (dfa_jump_threading.goose, ssa_updater_bulk.goose): the whole pass (select unfolding, path
  enumeration, cost checks with CodeMetrics + getEstimatedNumberOfCaseClusters, TransformDFA, SSAUpdaterBulk with a
  live-in-pruned IDF, lazy DTU). 10/10 imported tests. Sweeps: whole corpus (plain, stressed with
  `-dfa-cost-threshold=100000 -dfa-early-exit-heuristic=false -dfa-max-cloned-rate=1000 -dfa-max-out-use-blocks=100000`,
  and `,print<domtree>`), `--with-test-flags`, `function(sroa),dfa-jump-threading` on tests/perf/compile: 0 differs;
  plus the modules LLVM's -O2 hands the pass in sqlite3/SPASS/lua/oggenc (`-opt-bisect-limit=<dfa index - 1>`, the
  only inputs where it threads anything: sqlite3AffinityType, dfg_lex, ia_lex): identical, also stressed.
  TTI is initialised only at the cost check (x32 triples fail loudly in tti_init_function, and LLVM's
  TargetIRAnalysis is harmless there). No optimization remarks.
- The lexer took `...` in `..._crit_edge_crit_edge.i_crit_edge:` (a label lua gets at -O2) for the varargs token;
  LLLexer checks isLabelTail first (fixed).
- DependenceAnalysis (dependence_analysis.goose: `print<da>`, `print<da><normalized-results>`, `require<da>`; every
  test incl. Banerjee; results in `da_res_*` globals, one query at a time), Delinearization + SCEVDivision
  (delinearization.goose: `print<delinearization>`, `print<scev-division>`; SCEVParameterRewriter is the RW_PARAM
  rewriter kind in scev_create.goose) and LoopInterchange (loop_interchange.goose; a LOOPNEST pass, id 1427
  P_LOOP_INTERCHANGE in passmgr.goose, recognised by is_nest_pass_node like lnicm). Imported tests: DA 72/72,
  Delinearization 23/23, LoopInterchange 62/62, Analysis/LoopCacheAnalysis 5/5 (loop_cache_analysis.goose:
  IndexedReference, CacheCost, `print<loop-cache-cost>`; the `cache` rule's CacheCostManager is computed once per
  loop list). CacheCostTy is LLVM's fixed-point InstructionCost (raw value = 4 x cost, saturating, printed with
  fractions) in `LCost`; X86 and NoTTI have cache line size 0 unless `-cache-line-size`. Sweeps, 0 differs / 0 bad-ir: `print<da>` (plain, `--with-test-flags`,
  `<normalized-results> -da-enable-dependence-test=all`), `print<delinearization>`, `print<scev-division>` (vector
  sdivs fail loudly), `print<loop-cache-cost>` (also `-cache-line-size=64`), `loop-interchange` (plain, `-loop-interchange-profitabilities=ignore`, `=cache,instorder,vectorize`, `=cache,vectorize -cache-line-size=64`, + `-loop-interchange-
  reduction-to-mem -da-disable-delinearization-checks`, `--with-test-flags`), and on the modules LLVM's -O2 hands
  loop-interchange in the four tests/perf/compile programs (opt-bisect quartiles): identical. Loud left in the DA
  sweep: SCEV of scalable aggregates/allocas (scev.goose).
- Traps found: getUnderlyingObject's default MaxLookup is 10 (MaxLookupSearchDepth), not 6; the ScalarEvolution
  overload of InductionDescriptor::isInductionPHI has no FP inductions (only the PSE one does); a failed fixed-size
  delinearization can leave SrcSubscripts behind and computeAccessFunctions keeps them when it has no sizes.
  iv_descriptors.goose: getReductionOpChain of select min/max now uses matchSelectPattern (was loud).
- dfa-jump-threading's `DuplicationCost > CostThreshold` is now compared in InstructionCost units (4 x).
- Not done (fail loudly): dynamic llvm.objectsize
  (ObjectSizeOffsetEvaluator), ObjectSizeVisitor::visitLoadInst, #dbg_assign remapping in callsite-splitting,
  FunctionSpecialization rounds with more than 8 specialized originals (LLVM iterates a SmallPtrSet in pointer order:
  sqlite3/oggenc/SPASS with -force-specialization hit it; the default thresholds don't).
- FunctionSpecialization: CloneFunction is ported in funcspec.goose (au_create_function + attribute copy, clone_basic_block,
  a metadata mapper with createIdentityMDPredicate premapping every node the body refers to, then RemapInstruction with
  RF_None). The solver gained SB_INVAL (the Invalidated set; sc_solve clears it) and the specializer entry points.
  Sweeps: `ipsccp`, `ipsccp -force-specialization`, `ipsccp -funcspec-min-function-size=1` (whole corpus) and
  `--with-test-flags`: 0 differs; `function(sroa),ipsccp` on the four tests/perf/compile programs: identical.
- Sweeps (whole corpus, `--with-test-flags`, and `function(sroa,<pass>)` on tests/perf/compile) for every pass above:
  0 differs, 0 bad-ir after two fixes they found: InferAlignment's `m_PtrToIntOrAddr` matches constant expressions, and
  SplitEdge's non-critical split names the new block `<old>.split` before DuplicateInstructionsInSplitBetween renames it
  (the second name bumps the function's unique counter: lua's `.split14` vs `.split13`).
- Speed: not measured with `perf` (no @perf line times these passes); the sweeps over tests/perf/compile run in seconds.

## Passes outside the default pipelines (L1.extra.*: extra_passes.goose and the files it imports)

- Registration: `xp_parse_function` / `xp_parse_module` map a pass name (with parameters) to an id in 1600..1999;
  `xp_run_function` / `xp_run_module` dispatch. Add a pass there, not in passmgr.goose.
- SandboxVectorizer (L1.extra.sandbox-vectorizer, sbv.goose + sbv_pass.goose, 2026-12-25): all 24 imported tests
  pass. sbv.goose is the SandboxIR layer (values are the IR values; the tracker logs UseSet / EraseFromParent /
  MoveInstr / CreateAndInsertInst; an erased instruction is unlinked, keeps its id and is deleted at accept), the
  regions with their metadata and score, the seed collector, the dependency graph and the bottom-up scheduler;
  sbv_pass.goose the pipeline parser and the passes. Callbacks are flags called in LLVM's registration order (seed
  collector, live regions, graph, scheduler), not a registry. Loud: the DenseMap block order of tryEraseDeadInstrs
  when a dry run of every order shows it matters (knowledge/llvm/vectorizers.md), pack-reuse with several reusable
  groups, stale Retry slots in tryScheduleUntil, -sbvec-allow-files regexes beyond literals / `.` / brackets /
  `* + ?`, inserting at a block end (the builder's stale debug location). Name clashes bit twice: goose has one
  namespace, so rg_ / sb_ / sc_ prefixes collided with constrange / simplifycfg / sccp; the files use sbr_ / ssb_ /
  ssc_.
- LoadStoreVectorizer (L1.extra.load-store-vectorizer, lsv.goose, 2026-12-25): all 22 imported tests pass; sweeps of
  `load-store-vectorizer` alone and with `-mattr=+avx2` / `+avx512f` over the corpus: 0 differs, 0 bad-ir. The one
  mismatch the first sweep found was in the shared subtarget: tti_x86.goose did not clear TuningSlowUAMem16 for
  SSE4.2 / SSE4A (X86Subtarget::initSubtargetFeatures), so `+avx` functions did not merge misaligned 16-byte
  accesses; it now does (only aggressive_instcombine and lsv read that bit). opt now also takes `-mcpu X` as two
  arguments (LSV tests use it). Loud: pointer index widths over 64 bits, and mergeEquivalenceClasses creating more
  than one new target class (DenseMap order). The pass keeps its own instruction-order cache (`lsv_pos`, rebuilt
  after every IR change via `lsv_touch`); chains are (start, length) runs of one arena, copied to the end when they
  grow.
- Scalarizer (L1.extra.scalarizer, 2026-12-23): sweeps `scalarizer`, `scalarizer<load-store;min-bits=32>` and
  `scalarize-masked-mem-intrin -mtriple=x86_64-linux-gnu` over the whole corpus: 0 differs, 0 bad-ir. Traps the sweep
  found: `unsigned Idx = CI->getZExtValue()` truncates a constant insert/extractelement index to 32 bits (an
  `i64 4294967296` index is element 0); `ConstantInt::get(IdxTy, I)` without ImplicitTrunc keeps the bits above an
  i1 index's width in a release build, so the `.is.N` compares print `true` for every N >= 1; `Value::takeName` onto
  a folded constant only clears the source's name; byte types (`bN`) have a scalar size (intrinsics.goose's
  `ty_scalar_bits` returns 0 for them; scalarizer.goose has its own `sz_scalar_bits`).
- Namespaces: ic_*.goose declare `namespace ic;`. Calling their helpers (cb_param_align, inst_copy_metadata,
  vu_is_splat_value(v, index, depth), aset_int) from elsewhere needs `ic::`, else "unknown function".
- Whole builds (`tools/gb.sh`, one 64 MB translation unit) get OOM-killed when the machine is busy; use build.sh.
- Guards (L1.extra.guards, 2026-12-23): loop passes of extra_passes.goose go through `xp_parse_loop` /
  `xp_run_loop` (passmgr.goose parse_loop_elem / run_loop_pass). Sweeps of guard-widening, loop-predication (also
  in loop-mssa), lower-guard-intrinsic, make-guards-explicit, lower-widenable-condition over the 76 corpus files that
  contain guards or widenable conditions: all identical. Traps: `-loop-predication-latch-probability-scale` is a
  float but `LatchExitProbability * ScaleFactor` uses BranchProbability::operator*(uint32_t), so 1.9 acts as 1;
  GuardWidening's combineRangeChecks sorts with std::sort (insertion sort, stable, below 17 elements: more fail
  loudly).
- Sweeping the whole corpus takes about an hour per pipeline when the machine is loaded; for passes that do nothing
  without some intrinsic, sweep only the files that mention it (`sweep ... <paths>`).
- IRCE (L1.extra.irce, 2026-12-23): IRCEPass keeps its own SmallPriorityWorklist (`ir_wl`); LPMAddNewLoop is called
  before the cloned loop has subloops, so it never adds anything. BPI is computed before simplifyLoop and kept (stale
  edges answer 1/n like LLVM's map); BFI is dropped after every CFG change. Trap: `IndVarStartV->setName("indvar.start")`
  also renames a function argument the expander returned as is.
- cfg-structurize (2026-12-23): sweeps of fix-irreducible (12023 files) and unify-loop-exits (11824) identical;
  lower-switch over the 625 files with a switch: identical after the fix for `getFirstNonPHIOrDbg()` skipping
  llvm.pseudoprobe (defaultDestUnreachable). LowerSwitch re-reads the switch condition after removePredecessor
  (it may have RAUWed it), and creates NodeBlock/Pivot after both halves (names register in that order).
  FixIrreducible's reconnectChildLoops uses std::partition: libstdc++'s bidirectional __partition is reproduced.
  StructurizeCFG: RegionNodes are i32 (block id, or -(region+1)); DenseMap iteration orders were checked to not
  reach the output (see the comments in insertConditions / mergeIfCompatible), except SSAUpdaterBulk's
  deduplicatePass (a SmallDenseMap of blocks): we fail loudly when its order could matter (a merge that needed a
  replacement in another block, or a cascade left undone). StructurizeCFGPass and UnifyLoopExitsPass are
  RequiredPassInfoMixin (they run on optnone functions). `User::replaceUsesOfWith(X, X)` does nothing (the use
  stays where it is in X's use list; set_op would move it to the head and change predecessor order).
  Sweep structurizecfg: 11967 identical, 0 differs (2 loud: the pointer-order case, an x32 triple).
- LoopFlatten (loop-flatten, a loop-nest pass: xp_is_nest_pass) and LoopFusion (L1.extra.loop-fusion-flatten,
  2026-12-24): 72/72. loop_versioning.goose's clone now handles loop nests (LoopFlatten versions the outer loop
  of a pair; its LAI has no predicates since LAA only analyzes innermost loops, so the check is `false` and the
  umul.with.overflow condition replaces it). LoopFusion's DA queries use the SameSD levels of
  dependence_analysis.goose; `moveInstructionsToTheEnd` would loop forever on an unmovable instruction in LLVM (we
  fail loudly). `guard` is a Goose keyword (not usable as a field name). Sweep loop(loop-flatten): 0 differs.
- Strength reduction (L1.extra.strength-reduction, 2026-12-24): nary_reassociate.goose,
  separate_const_offset_from_gep.goose (both `<lower-gep>` modes), slsr.goose; 30/30. Traps: `iop()` on a constant
  expression is not its opcode (use `opcode_of`; PatternMatch's m_Add / m_PtrAdd also match ConstantExprs).
  `sc_get_gep_expr(base, b, ...)` and the other SCEV n-ary builders pop their operands off `ss` (resize to `b`),
  so an index list that is reused must live in a local array and be pushed again for each call. Without a target
  triple, TTI's isLegalAddressingMode rejects every nonzero offset, so SeparateConstOffsetFromGEP mostly just
  rewrites flags there. SLSR's maps (DependencyGraph = MapVector, CandidateDict and SCEVToInsts only looked up)
  do not leak DenseMap order. Sweeps: nary-reassociate 0 differs, separate-const-offset-from-gep (both modes) 0 differs,
  slsr 0 differs.
- L1.extra.loop-misc (107/108; the last needs LoopVectorize to set llvm.loop.vectorize.body / .epilogue, which
  transform-warning's kind prefix reads): loop_bound_split.goose, loop_versioning_licm.goose (over
  loop_versioning.goose and ast.goose; AliasSetTracker::add now skips instructions that neither read nor write
  memory, as addUnknown does), hardware_loops.goose (the new-PM pass reads only its `<...>` parameters; the
  `-force-hardware-loops`... cl::opts are accepted and ignored like LLVM's HardwareLoopsPass does; X86 never finds
  a hardware loop profitable, so nothing happens without `force-hardware-loops`), loop_unroll_and_jam.goose (a
  loop-nest pass; its FullyUnrolled / PartialUnrolled remarks are printed for `-pass-remarks=loop-unroll-and-jam`).
  LLVM 23's UnrollAndJamLoop passes its `Loop **EpilogueLoop` as UnrollRuntimeLoopRemainder's `bool
  RuntimeUnrollMultiExit` (multi-exit on, no epilogue loop returned): ported as is. MergeBlockSuccessorsIntoGivenBlocks
  gives the same IR in any order, so the >16-block SmallPtrSet (hash order) is not a problem. transform-warning
  was already in o2_small.goose: opt accepts `-pass-remarks{,-missed,-analysis}=transform-warning` (warnings,
  printed anyway). Also `invalidate<all>` at function and loop level (PA_NONE) and an empty `-aa-pipeline=`
  (aa.goose now splits the list like PassBuilder::parseAAPipeline). Sweeps: loop-bound-split, loop-unroll-and-jam
  (-allow-unroll-and-jam), loop-versioning-licm: 0 differs; hardware-loops<force-hardware-loops>: 1 bad-ir from a
  core bug (an erased value used only through a call's `metadata` argument is left dangling instead of becoming
  poison; dce/adce/instcombine show it too).
- LowerMatrixIntrinsics (L1.extra.lower-matrix, 2026-12-24): lower_matrix.goose, 49/49; sweeps over the 56 corpus
  files with matrix intrinsics (default, row-major, -matrix-allow-contract -force-fuse-matrix): 0 differs.
  MatrixTy is a run of vectors in lm_vecs; ShapeMap and Inst2ColumnMatrix are only looked up (the MapVector is
  iterated by the RemarkGenerator, not ported: opt rejects -pass-remarks for this pass). sroa.goose's irb_* has no
  FastMathFlags, so lower_matrix.goose keeps the builder's FMF in lm_fmf and sets it on each FPMathOperator it
  creates (setFPAttrs). ConstantAggregateZero::get (getZeroMatrix, the tile PHIs) is c_simple(VK_AGGZERO, ...):
  c_null of an FP vector is a ConstantFP splat in LLVM 23 and would break the isa<ConstantAggregateZero> test.
  getNonAliasingPointer updates the DT with DT->applyUpdates after three DTU-less SplitBlocks (eager dtu).
- L1.extra.utility (2026-12-24): utility_passes.goose (instnamer, strip-convergence-intrinsics, reg2mem with
  DemoteRegToStack / DemotePHIToStack, metarenamer, strip / strip-nondebug / strip-dead-cg-profile /
  strip-dead-debug-info with the CU-finding part of DebugInfoFinder, lower-global-dtors, lower-ifunc,
  fatlto-cleanup, hipstdpar-interpose-alloc / hipstdpar-math-fixup) and ir_normalizer.goose (normalize<...>);
  44/44. Core naming fixes in ir.goose that every pass sees: (1) LLVM 23's Value::setNameImpl creates the new
  symbol-table entry before it drops the old name, so renaming "call1" to "call" next to an existing "call" gives
  "call2" (set_name passes the old name to symtab_set_name_taken as still taken); an unchanged name returns
  early. (2) A function's symbol table caps names at 1024 bytes (ValueSymbolTable::createValueName,
  NonGlobalValueMaxNameSize; other values of -non-global-value-max-name-size fail loudly). Traps:
  getFirstInsertionPt() and BB->begin() carry the head bit (insert in front of the debug records there,
  inst_insert_before_head); Module::debug_compile_units() skips emissionKind NoDebug CUs; strip-dead-debug-info's
  LiveCUs is a std::set by pointer (creation order here); hipstdpar-math-fixup's not_intrinsic case falls through
  in LLVM 23 and also adds "__hipstdpar" + name[4..] declarations (ported as is); Reg2Mem ignores a failed
  SplitCriticalEdge like the release build. IRNormalizer's printAsOperand is put_operand into printer's `out`
  (unnamed values and metadata operands fail loudly). instsimplify.goose's ty_is_sized treats target extension
  types as sized (reg2mem checks the layout type itself).
- L1.extra.registry-gaps COMPLETE 2026-12-25. Pass-manager-only names: the `*-callbacks<On>` extension-point names
  (pm_callback_level in passmgr.goose) leave an empty manager node (pass = -2, skipped by the pipeline printer and
  check_loop_nest_mode; Os/Oz hit LLVM's report_fatal_error); function-simplification<On> is a nested function
  manager filled after parsing (pb_pending_fs); the no-op analyses / statistics passes are XP ids that return
  PA_ALL (XP_REQUIRE_NOOP_FN arg >= 10, XP_REQUIRE_NOOP_LOOP, XP_REQUIRE_NOOP_MODULE); invalidate<all> exists at
  every level now (module XP_INVALIDATE_ALL_MODULE, CGSCC P_CG_INVALIDATE arg 1). InstCombine's gc-live shrinking
  re-creates the statepoint with the other bundles first and the new gc-live last (CallBase::Create(CB, OpB)).
- L1.extra.registry-gaps (2026-12-24, partly): utility_passes.goose also has strip-gc-relocates, lower-emutls,
  cfguard, flatten-cfg, assume-builder / assume-simplify (+ require<assumptions>), print (module, function, loop),
  helloworld, print<uniformity> (no branch divergence on X86: a fixed line), print<inline-advisor> (no cached
  advisor), inline-asm-prepare, sjlj-eh-prepare, gc-lowering / shadow-stack-gc-lowering (+ require<collector-metadata>).
  dwarf-eh-prepare is goose_cgir's (dwarf_eh_prepare.goose). Not done: print<inline-cost> (needs
  InlineCostAnnotationWriter's per-instruction cost/threshold records and the stats in inline_cost.goose),
  pass-manager-names (EP callback names, no-op analyses) and target-no-ops (loop-data-prefetch & co.).
  Traps: (1) Value::print of a Function makes a fresh ModuleSlotTracker that initializes all metadata, so
  printer.goose's process_module numbers every function's metadata first (pr_init_all_md) and attribute groups
  are the module's function attributes plus the printed function's call sites; a BasicBlock print incorporates
  only its function. printer_reset_slots() gives the fresh tracker. (2) printLoop prints "; Loop:" only after a
  preheader. (3) The required flag matters for optnone functions: LLVM 23 marks passes with
  RequiredPassInfoMixin in the header (SjLjEHPrepare, InlineAsmPrepare, LowerEmuTLS, LowerMatrix, GCLowering,
  ShadowStack, the printers); extra_passes.goose now matches. (4) vt.goose strip_and_accumulate_offsets has the
  Visited set of Value::stripAndAccumulateConstantOffsets (a self-referencing GEP in unreachable code looped
  100000 times). (5) getKnowledgeFromBundle's non-constant argument default is 0 for dereferenceable(_or_null), 1
  for align (knowledge.goose). (6) AssumeSimplify's dropRedundantKnowledge `continue`s only the inner Lookup
  loop, so a removed bundle is still pushed into the Knowledge list (ported as is). (7) FlattenCFG's Preds is a
  SmallPtrSet<,16>: past 16 predecessors only LastCondBlock depends on the order, so that fails loudly only with
  several candidates.
- L1.extra.codegen-ir-misc (2026-12-24, partly; goose_cgir did ConstantHoisting / InterleavedAccess): lower-invoke,
  lower-atomic, indirectbr-expand, global-merge in utility_passes.goose. Traps: (1) the new-PM GlobalMergePass takes
  MaxOffset / merge-const / merge-const-aggressive only from its parameters (-global-merge-max-offset and
  -global-merge-on-const are legacy-only), but doMerge reads -global-merge-group-by-use and
  -global-merge-ignore-single-use directly; GlobalMergeOptions::GroupByUse / IgnoreSingleUse are unused.
  (2) Replacing a global needs ig_rauw (ValueAsMetadata::handleRAUW too), not rauw_with_constants, or !implicit.ref
  style metadata ends up null. (3) LowerInvoke's branch has no debug location, unlike changeToCall's (cu_change_to_call).
  (4) LowerAtomic uses a plain IRBuilder (ConstantFolder): cg_atomic.goose's cab_* builder folds with
  InstSimplifyFolder (ReplacementIRBuilder), so it is not reused. (5) A module without a target triple has
  modules[m].triple = -1: ut_triple(m).
- L1.extra.analysis-misc (2026-12-24, partly): lint.goose (13/13 Lint tests; corpus sweep of `lint` 0 silent apart
  from a verifier-message difference) and print-profile-summary (utility_passes.goose). Lint prints each message's
  instruction with a fresh slot tracker (Value::print) and the gc.relocate info comment; it touches the function's
  subtarget (st_touch) because LLVM's analyses do, which prints the "'+x' is not a recognized feature" warnings.
  flags.goose has flag_u64 for cl::opt<uint64_t> (-profile-summary-{hot,cold}-count accept 2^64-1).
  2026-12-25: ir2vec.goose (print<ir2vec>, print<ir2vec-vocab>; all 5 IR2Vec tests). Its JSON reader parses
  numbers with apfloat's fp_parse_decimal (correctly rounded, like strtod); the weights are cl::opt<float>, so they
  are parsed to float and widened. A switch's case values are not operands in LLVM 23: iv_operands skips them.
  The function vector adds per-block sums (FuncVector += BB vector), not the instruction vectors directly.
  structural_hash.goose (print<structural-hash>[<detailed|call-target-ignored>]) builds on mergefunc.goose's xxh3;
  hashConstant mirrors LLVM's constant kinds where goose's differ (scalable FP / byte splats are constant
  expressions here, byte vectors VK_CVECTOR); a growable local may not live across its recursion, so the Hashes
  vector is a run on the global sh_stk.
  func_properties.goose (print<func-properties>, -enable-detailed-function-properties): a BlockAddress is not a use
  of its function in LLVM 23 (its only operand is the block), but it is one here. AutoUpgrade's x86 maskz
  vpermt2var / vperm2f128 zero vectors are ConstantAggregateZero::get, not getNullValue (which is a vector
  ConstantFP for FP elements): autoupgrade_x86c.goose builds VK_AGGZERO there.
- InferAddressSpaces (2026-12-25, L1.extra.codegen-ir-misc COMPLETE): infer_address_spaces.goose. A no-op on x86 unless
  -assume-default-is-flat-addrspace (flat AS 0). It only needs "is the target x86" (from the triple), not
  tti_init_function, whose X86 set-up fails loudly for x32 / 16-bit triples. Not ported because X86 / NoTTI never
  reach them: assumed / predicated address spaces, getIntToPtrPointerOperand (the preserved pointer mask is 0),
  target intrinsic rewriting; loud: ptrmask with a mask narrower than the pointer, rebuilding exotic constant
  expressions. Sweeps with and without the flag: 0 differs.
- L1.extra.sanitizers.asan (2026-12-26): asan_common.goose (options, shadow mapping, RuntimeCallInserter with the
  funclet bundles, ctor with the version check), asan.goose (AddressSanitizer + the pass entry), asan_stack.goose
  (FunctionStackPoisoner, ASanStackFrameLayout), asan_globals.goose (ModuleAddressSanitizer: ELF / COFF / Mach-O /
  metadata-array registration, ODR indicators, private aliases, initializer poisoning), stack_safety.goose
  (StackSafetyGlobalInfo, used by default: -asan-use-stack-safety is on). Traps: the stack-safety info is computed
  lazily at the first query (the first instrumented memory access), over the module *as it is then*: functions
  instrumented before that point are analysed in their instrumented form, exactly like LLVM's lazy getInfo().
  StackSafety needs StackLifetime with LivenessType::Must (safe_stack.goose sl_must). SplitBlock names the new block
  "<old>.split" (the scalable masked-access loops). The Itanium demangler subset (instrumentor_util.goose) now has
  local names (_ZZ...E) and the MSVC "??_C@_0" string literals (narrow, printable ASCII only). Constant folding of
  and(ptrtoint(@g), C) now uses the global's alignment (functions: 4 without an F DataLayout spec).
  Fails loudly: non-x86 / AMDGPU targets, -asan-instrument-address-spaces, integer stack addresses of another width
  than a pointer, unusual Mach-O section types, other manglings. Tests needing other passes: asan-funclet
  (win-eh-prepare), asan-vs-gvn (require<basic-aa>), coro-byval-param / skip-coro (coro-early / coro-cleanup).
- L1.extra.sanitizers.msan (2026-12-26): msan.goose (options, memory maps, callbacks, the ctor, the pass entry),
  msan_core.goose (MemorySanitizerVisitor shadow / origin bookkeeping, checks, stores, KMSAN prologue),
  msan_visit.goose (instruction visitors, the AMD64 vararg helper, runOnFunction), msan_intr.goose (intrinsic
  handlers), msan_switch.goose (GENERATED by tools/gen_msan_switch.py from MemorySanitizer.cpp's two intrinsic
  switches: rerun it, never hand-edit). Only x86-64 targets; other targets' vararg helpers, SystemZ KMSAN metadata
  and ARM / AArch64 SIMD handlers fail loudly. Sweep trap: LLVM's opt rejects msan on a module without a supported
  triple, so a plain `--passes msan` sweep covers ~2600 files only; sweep with
  `--passes forceattrs,msan --extra='-force-attribute=sanitize_memory -mtriple=x86_64-unknown-linux-gnu'`
  (12091 identical, 0 differs; also with -msan-track-origins=2 and -msan-eager-checks). Unknown llvm.* calls are
  handled as call bases (delegated by intrinsic ID); irb_shuffle keeps a scalable V1 scalable (sroa.goose).
- L1.extra.hardening (2026-12-25, partly): kcfi.goose; lower_allow_check.goose with an exact libstdc++
  std::mt19937_64 + std::seed_seq + bernoulli_distribution (Module::createRNG; checked against opt with rates 0.3 /
  0.5 / 0.9 and -rng-seed) and its stderr remarks (added to remarks.goose rm_ported_pass and the flags.goose
  -pass-remarks gate). goose opt reads its input from a path only (no stdin): the module id is the path, as in opt.
  bounds_checking.goose with object_size_eval.goose (ObjectSizeOffsetEvaluator, emitGEPOffset and a TargetFolder
  builder tfb_*); alloc_token.goose (all four modes, SipHash-2-4 type hashes, fast ABI, llvm.alloc.token.id; the
  random mode reuses lower_allow_check.goose's mt19937_64). datalayout.goose's dl_ty_scalable counts a target
  extension type laid out as a scalable vector (Type::isScalableTy), e.g. target("aarch64.svcount"). Left in the
  unit: AllocToken/hot-cold-new.ll (needs the thinlto<O2> post-link pipeline). Loud in bounds-checking sweeps:
  address-space casts changing the index width (memorybuiltins.goose) and index widths over 64 bits.
- NumericalStabilitySanitizer (nsan.goose, 2026-12-26): all 8 NSan tests; sweeps plain / dqq and with
  forceattrs + -force-attribute=sanitize_numerical_stability: 0 differs. Loud: shadow mappings LLVM rejects (LLVM's
  own errors), FP instructions LLVM does not handle, FP constants that narrow inexactly into the shadow type,
  verifier-invalid shadow casts / runtime calls. Note for sweeps: -force-attribute only acts with `forceattrs`
  in the pipeline (the tsan / tysan / nsan forced sweeps were rerun that way: 0 differs).
- TypeSanitizer (tysan.goose, 2026-12-25): all 15 TypeSanitizer tests; sweeps (inline / outlined, with and without
  -force-attribute=sanitize_type): 0 differs. Loud: malformed TBAA type nodes / offsets, llvm.tysan.globals entries
  that are malformed or outside address space 0, scalable byval arguments, name clashes.
- ThreadSanitizer / RealtimeSanitizer (tsan.goose, rtsan.goose, 2026-12-25): all imported TSan / RTSan tests; sweeps of
  tsan, tsan-module+tsan (also -tsan-instrument-atomics=0, -tsan-distinguish-volatile, -force-attribute=
  sanitize_thread) and rtsan: 0 differs. Loud: malformed !tbaa tags, consume ordering, scoped EH personalities
  (LLVM also errors), ctors with the kcfi flag, and rtsan's demangling beyond instrumentor_util.goose's Itanium
  subset (tests/pass/rtsan/demangle-names.ll needs all of lib/Demangle).
- GCOVProfiling (gcov.goose, 2026-12-25): insert-gcov-profiling with .gcno writing; hostfs.c (libc only: stat,
  current_path, open/write of the notes file; in opt.build and llc.build) is the real file system. All 18 GCOV
  tests; sweeps with --files (the written files compared too), plain and -gcov-atomic-counter: 0 differs. Loud: a
  module with more compile units than file checksums when the writeout is built (LLVM reads past the end: UB),
  XCOFF, a notes file named '-'.
- SanitizerCoverage / SanitizerBinaryMetadata (sancov.goose, sanmd.goose, 2026-12-25): all their tests but
  tracing-comdat.ll (needs asan). Sweeps of four sancov option sets and sanmd: 0 differs. Loud: sanitizer ctors in
  a module with the kcfi flag (setKCFIType), callback names taken by non-functions. LLVM prints the module and
  exits 1 after its "should not be declared by the user" / gated-callbacks errors; goose exits 1 without output.
- Instrumentor (2026-12-25; instrumentor.goose, instrumentor_cfg.goose (config data, JSON read / write, stub
  printer), instrumentor_json.goose, instrumentor_util.goose (regex, Itanium demangler subset, filters),
  instrumentor_rt_helper.goose): all 26 Instrumentor checks; corpus sweeps of the default config and four test
  configs: 0 differs. Loud: demangling beyond plain Itanium function names (templates, operators, ctors, special
  names, clone suffixes, non-Itanium schemes), regex bounds / back-references / bracket classes, named sync
  scopes, '-' as a file name. The demangler's nested-name rule: every prefix is a substitution, the complete
  name only when it is a type. Shared fixes found by the sweeps: CreateGlobalString aligns to the DataLayout's
  preferred i8 alignment (here and in simplify_libcalls / stack_protector); sroa.goose's irb_gep does not fold a
  GEP over a scalable source type (ConstantFolder::FoldGEP's isSupportedGetElementPtr); an alloca's address
  space is insts[].as_ (set it with the A<n> alloca address space); irb_track / irb_tracked record the
  builder's insertions (IRBuilderCallbackInserter).
- instrprof (instrprof.goose, 2026-12-25; L1.extra.pgo.instrprof): InstrLowerer with the __llvm_prf_* globals, value
  profiling, bitmaps, counter relocation / atomic / conditional updates, ELF / COFF / MachO sections. NEW DEPENDENCY:
  hostzlib.c (in opt.build / llc.build) loads the system libz.so.1 with dlopen at run time, because LLVM's opt
  zlib-compresses the name blob (compress2 at BestSizeCompression) and the bytes must match; no headers or
  link-time library are needed, and a missing libz fails loudly. New globals go into the DataLayout's
  default globals address space (datalayout.goose dl_globals_as, the `G<n>` spec, now parsed). Many older
  ig_new_gvar(..., 0) call sites still pass address space 0 where LLVM uses the default globals AS: audit them
  when a G<n> module mismatches.
- jmc-instrumenter (jmc.goose, 2026-12-25): sys_path.goose ports LLVM's sys::path (posix and windows_backslash) for
  getFlagName; the DIBuilder finalize rebuilds the CU's enums / retainedTypes / globals / imports (/ macros) as
  uniqued tuples. Sweeps with linux, x86_64 MSVC and i686 MSVC triples: 0 differs.
- thinlto<On> (2026-12-25): pb_default_pipeline's "thinlto" alias (buildThinLTODefaultPipeline without an import
  summary; PH_THIN_POST in pb_module_simplification: pgo-icall-prom first, no inferattrs / coro-early / early FPM,
  drop-type-tests<assume> after openmp-opt, simplify-type-tests after deadargelim). -goose-print-pipeline equals
  opt -print-pipeline-passes for O0-O3. pgo-icall-prom computes the PSI first (later InstCombine sees it cached),
  and simplify_libcalls' lcs_opt_for_size is llvm::shouldOptimizeForSize(BB, PSI, BFI) (PGSO), as LLVM's
  fputs / strcmp / memcmp sites use. ipo_metadata_handle_deletion now covers every MDNode kind (DI nodes too:
  DITemplateValueParameter gets value: null and becomes distinct) and IPSCCP's global erase calls it.
- ctx-prof-flatten (ctx_prof_flatten.goose): without -use-ctx-profile it only removes the counter intrinsics
  (removeInstrumentation); a profile or ctx-prof-flatten-prethinlink fail loudly.
- ExpandIRInsts (2026-12-24): expand_ir_insts.goose, 14/14; `expand_ir_insts_run(fv)` is what llc can call
  (goose_cgir's cg_check_expand_ir_insts guards it today). Traps: CreateSelectWithUnknownProfile's 4th argument is
  the PassName (the "sign" / "saturated" selects stay unnamed and get !{!"unknown", !"sign"} in a profiled
  function); IntegerDivision's unknown-weights marker says "integer-division"; the likely/unlikely branch weights
  (applyProfMetadataIfEnabled) are added whether or not the function has a profile; IRBuilder::CreateSwitch
  reserves 10 cases. -expand-div-rem-bits / -expand-fp-convert-bits take "-x v" (VALUE_FLAGS_MISC).
- print<inline-cost> (2026-12-24): utility_passes.goose's inline_cost_print with hooks in inline_cost.goose
  (ic_print_comments: onInstructionAnalysisStart/Finish records, the print statistics n_* in CAS). The printer pass
  passes an ORE (ComputeFullInlineCost = true) and no GetTLI (isLoweredToCall skips the libfunc check).
  TTI::isLoweredToCall is false for any "llvm." name (Function::isIntrinsic), known or not (tti.goose).
- GVNHoist (L1.extra.gvn-hoist-sink, 2026-12-24): gvn_hoist.goose, 32/37 (the rest run newgvn); corpus sweep
  0 silent. Uses gvn.goose's ValueTable with MemDep and without MemorySSA (gv_md / gv_mssa / gv_mssa_enabled /
  gv_fn saved and restored), the post-dominator tree's virtual root (dt_root(fv, DT_POST) == DT_VROOT; dt_has_node
  must not be asked about DT_VROOT) and its own ReverseIDFCalculator. OutValue is a DenseMap by block pointer in
  LLVM; here its blocks are walked in first-CHI order (hoists into different blocks commute in practice).
  -enable-gvn-hoist adds it to pb_function_simplification (pipelines.goose).
- GVNSink (2026-12-24): gvn_sink.goose, 15/15 + print<assumptions> (utility_passes.goose). GVNSink's ValueTable
  numbers an instruction by the hash of its users' numbers (ExpressionNumbering is keyed by pointer, so only
  HashNumbering matches); the users are pointer-sorted, so users with different numbers fail loudly, as does a
  tie in VNums (DenseMap<unsigned> order). SinkingInstructionCandidate::calculateCost is unsigned arithmetic
  (NumPHIs can drop below NumOrigPHIs).
- CodeExtractor + LoopExtractor + HotColdSplitting (L1.extra.code-extraction, 2026-12-24): code_extractor.goose,
  hot_cold_split.goose. One extractor is active at a time (the ce_* globals). HotColdSplitting builds an extractor
  per region before extracting any, so the worklist keeps each extractor's block set and restores it into ce_blocks
  (ce_init with no blocks, then append) right before extracting. The CodeExtractor constructor defaults to
  VoidReturnWithSingleOutput = true (LoopExtractor gets the `.loc` alloca + reload); HotColdSplitting passes false
  (a single output with a common exit is returned). fixupDebugInfoPostExtraction is ported whole, with
  cloneScopeForSubprogram / replaceInlinedAtSubprogram (these rebuild DILocations without isImplicitCode or atoms,
  and lexical blocks as uniqued nodes). The new subprogram's retainedNodes stays null unless createAutoVariable
  ran (its getSubprogramNodesTrackingVector lookup creates the entry that finalizeSubprogram turns into !{}).
  markFunctionCold always sets the outlined function's entry count to 0. Goose has a separate OP_CONDBR
  (OP_BR is UncondBr). Sweeps: function(loop-simplify),loop-extract and hotcoldsplit -hotcoldsplit-threshold=0,
  0 silent. Still loud: BFI/BPI updates (PartialInlining), lifetime markers on an in-region cast (lt.cast),
  findOrCreateBlockForHoisting with several region predecessors (now ported).
- PartialInlining (2026-12-24): partial_inliner.goose, 44/44 opt + the remark tests. The clone reuses funcspec's
  CloneFunction metadata mapper (fm_*) with ig_fn_copy_attributes_from; its blocks map to the original's by
  position. Traps: HasNonEntryPred captures the Entries set by value (the blocks peeled later are not "entries");
  normalizeReturnBlock splits at getFirstNonPHIIt() (head bit: split_block_head); MinOutlineRegionCost is
  OverallFunctionCost.map(...), and map passes the raw fixed-point value (4 x the cost). InlineFunction's
  ForwardVarArgsTo is the global if_forward_varargs_to (inline_function.goose), set around the call. CodeExtractor
  now does the BFI/BPI updates (EntryFreq, ExitWeights, the codeRepl frequency, the outlined entry count,
  calculateNewCallTerminatorWeights through bfi.goose's Distribution). LLVM keeps each function's BFI cached for
  the whole pass, stale after inlining into it (a call in a new block gets frequency 0, which makes it a cold call
  site for getInlineCost). Goose's BFI holds one function, so pi_bfi_before_change saves a queried caller's block
  frequencies before the first inlining into it and pi_bfi_emulate_stale writes them back (0 for new blocks) over
  the recomputed BFI right before getInlineCost. With a profile summary other functions' BFI is read in between,
  so a stale query fails loudly there. BlockExtractor (extract-blocks, -extract-blocks-file) is in
  code_extractor.goose.
- NewGVN (L1.extra.newgvn, 2026-12-25): newgvn.goose, 148/148 (also the 5 GVNHoist tests that run newgvn);
  print<predicate-info> (predicate_info.goose) over SCCP's predinfo.goose. NewGVN's SimplifyQuery has
  UseInstrInfo = false: InstSimplify now reads nsw/nuw/exact/!range through the iiq_* helpers (pm.goose) exactly
  where LLVM uses Q.IIQ, and NewGVN sets iiq_off around its simplify calls (other callers are unchanged: iiq_off
  defaults to false). LLVM APIs that take a DataLayout instead of a SimplifyQuery build a fresh query with
  UseInstrInfo on, so their goose counterparts clear iiq_off for their duration: isImpliedCondition /
  isImpliedByDomCondition (implied.goose entry points, implied_condition_fcmp), and InstSimplify's
  isKnownToBeAPowerOfTwo(V, Q.DL, ...) / ComputeNumSignBits(V, Q.DL, ...) (q_pow2, q_signbits). Some LLVM sites
  read a flag directly even under a query without instruction info (setLimitsForBinOp's `shl nsw`: vt.goose). NewGVN sorts the dominator tree's children into RPO in place (the DT stays preserved).
  Congruence class members emulate SmallPtrSet<_, 4>'s small-mode order (insertion order, erase moves the last
  member into the hole); after a class held more than 4 members LLVM iterates it in pointer-hash order, so
  findPHIOfOpsLeader with several candidates in such a class fails loudly, as do ties LLVM breaks by address
  (shouldSwapOperands between two constants only matters for EQ / OEQ predicate copies, where it picks the copy's
  value; two defs at one elimination position). The one tie accepted is between two constant expressions this
  run created (folded in the same order as LLVM, so value ids follow allocation order); a tie like i1 true vs
  false (lazily made by anything; tests/imported/llvm/Transforms/SCCP/pr27712.ll) is loud. A function with a
  metadata-as-value operand naming an instruction is loud (untracked MetadataAsValue, see dinfo.goose). DFSToInstr holds -2 - access for MemoryPhis. -enable-newgvn / -enable-gvn-sink /
  -hot-cold-split / -enable-partial-inlining are still rejected by pipelines.goose (no test uses them; the
  passes exist now).
- IROutliner (L1.extra.ir-outliner, 2026-12-25): ir_similarity.goose (IRSimilarityIdentifier, SuffixTree,
  print-ir-similarity), ir_outliner.goose, over llvm_densemap.goose: a pooled LLVM 23 DenseMap<unsigned> with the
  exact bucket layout (iteration order is what the analysis prints and how it picks set elements; use it for any
  other port that iterates a DenseMap of integers). The IRInstructionData records are indexed by InstrList
  position, and the IRInstructionDataList is emulated with simple_ilist's exact pointer updates and a sentinel
  (IDL_SENT), self-linked tail rows included (knowledge/llvm/ir-outliner.md). Address-ordered choices: candidates
  whose canonical numbering would differ between the possible orders get `cd_amb`, and the outliner fails loudly
  on them (no corpus file does). Sweeps: print-ir-similarity 12167/12168 identical (the other is a Verifier message
  on invalid input), `iroutliner` with and without -ir-outlining-no-cost: every compared file identical; about 2x
  LLVM's time (oourafft.ll, 4.7k lines). The cost model needs tti_init_function per costed function. Goose-specific trap the
  sweep found: AttributeLists holding `range(...)` (or initializes) are not uniqued by content, so equal call
  attribute lists can have different ids; cu_call_attrs_same and ii_has_same_special_state now fall back to
  ii_alist_equal.
- ObjC ARC (L1.extra.objcarc, 2026-12-25): objcarc_opts.goose (objc-arc = ObjCARCOpts with PtrState and
  BlotMapVector, pa-eval) over goose_cgir's objcarc_util.goose (now with the NeedsPositiveRetainCount,
  AutoreleasePoolBoundary and CanChangeRetainCount dependency flavors) and objcarc_contract.goose's
  BundledRetainClaimRVs (occ_rv_calls); objc-arc-aa is an aa.goose kind (AAK_OBJC_ARC). PtrStates are plain structs:
  their RRInfo instruction sets are immutable pooled lists (ss_*), so copying a BlotMapVector copies values only.
  Funclet colors come from mustexec.goose's lsi_color_eh_funclets. Sweeps: objc-arc over the corpus 12168/12168,
  gvn with objc-arc-aa and pa-eval on the ObjCARC/GVN/BasicAA tests all identical.
- GC statepoints (L1.extra.gc-statepoints, 2026-12-25): rs4gc.goose (rewrite-statepoints-for-gc), place_safepoints.goose
  (place-safepoints), and InstCombine's gc.statepoint case (icc_visit_gc_statepoint in ic_calls.goose: relocate
  folding, nonnull, gc-live shrinking, calls and invokes). RS4GC's MapVectors / SetVectors are insertion-ordered
  lists (rsv_* pool, ptb_* for PointerToBase); LLVM's vector BDV of a constant is ConstantAggregateZero (VK_AGGZERO),
  not the vector ConstantPointerNull that `splat (ptr null)` parses to, which decides whether an insertelement BDV
  can be pruned. Sweeps: rewrite-statepoints-for-gc and place-safepoints over the corpus identical; a stress run
  adding gc "statepoint-example" to every function of 900 e2e / InstCombine files: identical. verify<safepoint-ir> is
  safepoint_verifier.goose (SafepointIRVerifier); its print-only reports were checked on 51 RS4GC outputs with
  relocated uses turned back into unrelocated ones: identical.
- Assignment tracking (L1.extra.assignment-tracking, COMPLETE 2026-12-25): declare_to_assign.goose (declare-to-assign,
  plus the inliner's trackInlinedStores / fixupAssignments), LICM's / InstCombine's / MemCpyOpt's / mldst-motion's /
  combineMetadata's mergeDIAssignID (inst_merge_di_assign_id), SimplifyAnyMemSet's DIAssignID, ADCE keeping linked
  #dbg_assigns, mem2reg's AssignmentTrackingInfo, SROA's migrateDebugInfo (and MigrateOne / insertNewDbgInst for
  markers, the presplit stores sharing the DIAssignID, RemoveRedundantDbgInstrs at the end), DSE shortenAssignment,
  SimplifyCFG's speculated-store select, ValueMapper's #dbg_assign remap.
  - Marker order (`at_markers`, dbgutil.goose): the alive DR_ASSIGN records with the ID sorted by `at_seq`
    descending. `at_seq` is the record id until some record re-tracks its ID (`at_set_assign_id`, `at_rauw_ids`);
    from then on `new_dbgrec` stamps every new record from `rec_aid_counter` too (dinfo.goose), so the order stays
    "most recently tracked first". at_markers scans all records: fine because it returns at once for an instruction
    without a DIAssignID.
  - `dbg_insert_record_before` (dinfo.goose) is DbgMarker::insertDbgRecord(New, InsertBefore).
  - SROA's old "debug records using a split load" stop was unnecessary: the placeholder dance needs no record
    handling (sweep of sroa / declare-to-assign,sroa on the files it stopped: identical).

## llc's IR pipeline (llc.goose, cg_pipeline.goose, cg_preisel.goose, cg_simple.goose)

- `llc` only supports `-stop-before=x86-isel` and prints the IR module (the harness's `extract_ir` passes plain IR
  through; LLVM prints MIR with the IR in a YAML block). Anything else exits 1.
- llc.cpp's SetDataLayout callback replaces the module's data layout with the target's: `llc_prescan_triple` reads
  the `target triple` line before parsing and `cl_datalayout` overrides the parsed one (`-mtriple` wins).
- cg_pipeline.goose mirrors `TargetPassConfig::addISelPasses` for X86 (checked against `llc -debug-pass=Structure`).
  The legacy PM runs consecutive function passes per function (all passes on F1, then F2, ...); the module pass
  PreISelIntrinsicLowering splits the runs. Passes not ported yet fail loudly as soon as they could change the IR
  (`cg_np`, `cg_check_*`): at -O0 only UnreachableBlockElim changes IR on the corpus.
- `src/llc.build` names hostmath.c like opt.build (the APFloat host math); without it the link fails.
- Building all three tools at once was OOM-killed on the shared machine (137); `TOOLS=llc` builds with a copy of
  build.sh whose tool list is `${TOOLS}` and `GOOSE_BUILD_JOBS=6` were fine for iteration.
- Debugging one pass: llc accepts `-start-before/-start-after/-stop-before/-stop-after=<legacy pass name>` for the
  IR passes (cg_pipeline.goose CG_PASS_NAMES). Take LLVM's IR right before the pass (`llc -stop-before=P`), then run
  `llc -start-before=P -stop-after=P` with both llcs and diff after llvm-as | llvm-dis: every pass can be checked
  in isolation even while a later or earlier one is missing.
- Pass files: consthoist.goose (ConstantHoisting), pilc.goose (PartiallyInlineLibCalls), expand_reductions.goose,
  interleaved_access.goose (the generic part; X86's lowering needs AVX and fails loudly), x86_partial_reduction.goose
  (pmaddwd rewrite; psadbw fails loudly), cg_atomic.goose (AtomicExpand's X86 decisions only: anything it would
  change fails loudly), cgp*.goose (CodeGenPrepare: cgp.goose driver, cgp_inst.goose instructions, cgp_addr.goose
  address sinking with the TypePromotionTransaction undo log, cgp_ext.goose extensions / selects / switches /
  BypassSlowDivision, cgp_tl.goose the X86TargetLowering hooks).
- CodeGenPrepare traps: optimizeExtUses iterates `Src->uses()` while redirecting uses, so after `U = Trunc` the
  iterator follows the trunc's use list (LLVM stops after the first new trunc per pass over the block); ported as
  is. SplitBlock / getFirstInsertionPt iterators carry the head bit (inst_insert_before_head). The legacy CGP
  preserves nothing, so later passes recompute the dominator tree. On x86-64 generic, BypassSlowDivision (64 -> 32)
  is active at -O2 and select-to-branch needs a one-use compare and an operand expensive to speculate (fdiv, div).
- Volatile is `insts[].bits & 1` for load / store / atomicrmw / cmpxchg (not `flags`, which holds nuw/nsw/exact).
- Status 2026-12-24: on the 261 O2 inputs (tests/e2e/O2, tests/function/O2) and the 86 pipeline inputs with an
  `@llc` line, the IR at `-stop-before=x86-isel` is identical to LLVM's for every file (isolation scripts under
  /tmp are throwaway: `llc -stop-before=P` with LLVM, then both llcs `-start-before=P -stop-after=P`).
- **LoopStrengthReduce** (lsr.goose data structures and cost model, lsr_collect.goose IVUsers extras and use
  collection, lsr_chain.goose IV chains, lsr_gen.goose formula generation, lsr_solve.goose narrowing heuristics and
  the solver, lsr_impl.goose rewriting and the pass, lsr_debug.goose `-debug-only=loop-reduce` traces,
  canon_freeze.goose CanonicalizeFreezeInLoops). llc runs it in the legacy LPPassManager: loops are queued as
  reverse(top-level loops), each followed by reverse(its subloops) recursively, and popped from the back; canon-freeze,
  IVUsers and LSR run per loop. Traps that cost time:
  - `Immediate::getUnknownSCEV` is `SE.getUnknown(ConstantInt)`, a SCEVUnknown, not a SCEVConstant: Expand adds the
    fixup offset that way, so StrengthenNoWrapFlags sees no constant operand and the expanded add / GEP gets no
    nuw/nsw. With a SCEVConstant ours inferred flags LLVM doesn't (a dozen files differed only in `nuw`/`nsw`).
  - `for (const IVInc &Inc : Chain)` skips the head: IVChain::begin() is `std::next(Incs.begin())`.
  - Expand uses SCEVExpander post-increment mode (setPostInc + expandAddRecExprLiterally's post-inc branch), now in
    scev_expander.goose; rewriteLoopExitValues runs with UnusedIndVarInLoop (indvars.goose ivs_unused_ind_var_in_loop).
  - The NarrowSearchSpace heuristics trigger often (search space >= 65535 formula combinations is common in
    unrolled loops); all of them except -lsr-exp-narrow are ported.
  - ScalarEvolutionIVs are only read by debug-value salvaging, which fails loudly (any #dbg_value in the loop).
  - Found on lua / sqlite3 (/tmp/llc-speed/inputs, not in the corpus): getSetupCost and
    CollectLoopInvariantFixupsAndFormulae look through SCEVIntegralCastExpr only (trunc / zext / sext), not
    ptrtoint (a SCEVCastExpr); LoopGuards::collectFromPHI stops at the first incoming block without a min/max
    constant *before* collecting the next one, so it never computes SCEVs of that block's conditions. Both decide
    which values are in ExprValueMap, i.e. whether SCEVExpander reuses an existing instruction.
  - `-start-before=loop-reduce` / `-stop-before=loop-reduce` follow the legacy PM: LoopSimplify and IVUsers are LSR's
    required passes (always run), canon-freeze is a separate addPass (cg_lsr_mode in cg_pipeline.goose).
  - `User::replaceUsesOfWith` returns early when From == To; setting an operand (Use::set) always moves the use
    to the head of the value's use list, even to the same value. LSR's rewrite used to re-set unchanged operands,
    and CGP's optimizeExtUses (which follows the use list) then built sqlite3's truncs in the other order. Such
    use-list differences survive no print / parse, so isolation runs (`-start-before=P`) cannot see them; only
    whole-pipeline comparisons do.
  - A good reducer for an LSR difference: llvm-reduce with "LLVM's and goose's llc -start-before=loop-reduce
    -stop-after=loop-reduce differ" (it found the collectFromPHI one in a 39-line function); -goose-scev-trace
    (llc too now) prints every ValueExprMap insertion / erasure.
- More CodeGenPrepare traps found by the imported ::opt tests (each silently wrong before):
  `GetElementPtrInst::hasAllZeroIndices` wants ConstantInt indices (a vector zeroinitializer is not one, so a
  `gep T, p, <4 x i64> zeroinitializer` must not become a bitcast); optimizeInlineAsmInst advances ArgNo only for
  indirect C_Memory operands and inputs, so after an indirect non-memory output ("=*imr" tied to an input) it
  optimizes the wrong argument, as LLVM does; X86's PredictableSelectIsExpensive is MicroOpBufferSize > 1 of the
  tuning model (not LoopMicroOpBufferSize); splitMergedValStore was stubbed to false and is ported now.
- AtomicExpand (cg_atomic.goose) now expands what x86-64 needs: CastToInteger (fp loads / stores, fp / pointer
  xchg), pointer cmpxchg, idempotent RMWs into `fence seq_cst` + atomic load, cmpxchg loops (nand, min / max, fp
  ops, logic ops with a used result), the bit-test and cmp-arith intrinsics, 128-bit loads / stores (cmpxchg16b
  or `__atomic_load_16` / `__atomic_store_16`). Its builder is an InstSimplifyFolder one (sxf_* of
  scev_expander.goose) that copies !mmra / !pcsections; Type::getPrimitiveSizeInBits is 0 for pointers and
  vectors of pointers, which decides needsCmpXchgNb.
- CodeGenPrepare's fortified `__*_chk` lowering reuses InstCombine's FortifiedLibCallSimplifier
  (simplify_libcalls_str.goose, `fortified_only_lower_unknown_size`) on InstCombine's builder pointed at the call;
  cgp_lower_fortified empties the InstCombine worklist again afterwards (IC's zap asserts it is empty). Huge
  functions (`-cgpp-huge-func`, F.size() above it) use the FreshBBs worklist (cgp_huge / cgp_fresh in cgp.goose):
  checked by running every CGP test and the 261 O2 inputs with `-cgpp-huge-func=0` against LLVM.
- cg_lower_mem.goose (LowerMemIntrinsics): X86 keeps the default i8 getMemcpyLoopLoweringType, so the loops move
  one unit per iteration and no residual loop is requested; known-size and memmove loops are not ported (X86 leaves
  memcpy / memset / memmove to libcalls). getAverageMemOpLoopTripCount reads the length of a constant
  memset.pattern as bytes (it is the element count), as LLVM does. PreISelIntrinsicLowering walks a function's
  users in use-list order (newest call first), so `.memset_pattern` globals are numbered from the last call up.
- cg_expand_vp.goose (ExpandVectorPredication) reads the VPIntrinsics.def tables from gen_vp.goose, generated by
  tools/gen_vp.py with LLVM's clang preprocessor; the table holds numbers (Intrinsic IDs, OP_* opcodes), because
  the OP_ / IID_ globals are not initialized yet when a generated table is: rerun gen_vp.py after gen_iids.goose or
  the opcodes change. vecutils.goose and ic_calls.goose still fail loudly on VP intrinsics; evp_row / VP_EVL_POS
  are what they need.
- x86_interleaved.goose (X86InterleavedAccess.cpp) lowers interleaved loads / stores with AVX; checked on the
  imported tests and the 261 O2 llc inputs with -mattr=+avx2 and +avx512f,+avx512bw,+avx512vl.
- AtomicExpand's libcalls (unaligned or oversized atomics): `__atomic_*_N` when canUseSizedAtomicCall, else the
  generic `__atomic_load` / `store` / `exchange` / `compare_exchange` with entry-block allocas (AllocaBuilder keeps
  the entry's original front as its insertion point, so the allocas come out in creation order) and lifetime
  markers; an RMW without a generic libcall becomes a cmpxchg loop whose cmpxchg is expanded to
  `__atomic_compare_exchange` at once (no fp-to-int bitcasts on that path). Checked on 48 CodeGen/X86/atomic*.ll /
  cmpxchg*.ll RUN lines and the AtomicExpand/X86 tests (scripts/cmprun.sh style: RUN lines, -stop-before=x86-isel).
- stack_protector.goose (StackProtector.cpp): llc runs it for every ssp / sspstrong / sspreq function; opt registers
  "stack-protector" (needs require<libcall-lowering-info>, like LLVM). On glibc / musl / Android / Fuchsia the guard is
  `load volatile ptr, ptr addrspace(257) inttoptr (i32 40 ...)` and SelectionDAG's check is never used, so every
  return and every throwing noreturn call gets an IR check (`SP_return`, `CallStackCheckFailBlk`); elsewhere
  (`x86_64-unknown-unknown`, FreeBSD) the prologue uses llvm.stackguard + `__stack_chk_guard` and, unless fast-isel
  (-O0), no IR checks. The check moves in front of a tail call in tail-call position (isInTailCallPosition with the
  whole returnTypeIsEligibleForTailCall path walk). Loud: Windows cookies, OpenBSD, -stack-protector-guard-symbol.
- dwarf_eh_prepare.goose (DwarfEHPrepare.cpp): `resume` becomes `call void @_Unwind_Resume(ptr) #noreturn` +
  unreachable (one resume in place, several through an `unwind_resume` block with an `exn.obj` phi); above -O0
  resumes no cleanup landing pad reaches are pruned with isPotentiallyReachable (aautil.goose) and a one-block
  simplifyCFG. opt registers "dwarf-eh-prepare" (TM opt level = -codegen-opt-level).
- llc accepts `-relocation-model=static|pic|dynamic-no-pic` (X86 getEffectiveRelocModel in tti_x86.goose:
  x86_pic / x86_reloc_static); it reaches the IR passes through isLegalAddressingMode (CGP, LSR) and
  addressingModeSupportsTLS (TargetMachine::getTLSModel with the module's "PIE Level"). Checked with the 261 O2
  inputs, the big programs and a TLS test (-fPIC / -fPIE / default IR) under every model.
- llc options that reach the IR passes: `-frame-pointer`, `-disable-tail-calls`, `-stackrealign` become function
  attributes (setFunctionAttributes in cg_set_function_attributes), `-tailcallopt` is GuaranteedTailCallOpt in
  StackProtector's isInTailCallPosition. `-global-isel` (on) and `-code-model` other than small fail loudly.
  Backend-only options (CG_KNOWN_FLAGS second half) are accepted and ignored; `--opt` is the same as `-opt`.
  Re-scanned the CodeGen/X86 RUN lines using them: 745 more pass, none differ.
- LowerEmuTLS: llc runs goose_extra's lower_emutls_run (utility_passes.goose) for emulated-TLS triples
  (cg_use_emulated_tls; a module pass at the head of the pipeline). The Android / OHOS triples used to differ
  silently.
- llc also calls goose_extra's shadow_stack_gc_lowering (ssg_do_initialization at FPPassManager initialization,
  ssg_run_on_function per function), inline_asm_prepare_run and indirectbr_expand_run (utility_passes.goose).
- Code models (tti_x86.goose x86_code_model): `-code-model`, else llc applies the module's "Code Model" flag
  (opt does not); `-large-data-threshold` (default 0). isOffsetSuitableForCodeModel, classifyLocal/GlobalReference
  and TargetMachine::isLargeGlobalValue (with getKindForGlobal's isReadOnlyWithRel) are ported; the kernel model
  moves the TLS stack guard to %gs. Checked: the 261 O2 inputs and the big programs under large / medium+pic /
  kernel / large+pic. StackProtector also has OpenBSD's __guard_local + __stack_smash_handler(SSH string) and
  the "stack-protector-guard-symbol" module flag.
- The llc driver takes `-opt value` for the options in CG_VALUE_FLAGS (cl::opt with a required value).
- `-exception-model=sjlj` runs goose_extra's SjLjEHPrepare before DwarfEHPrepare, which then calls
  `_Unwind_SjLj_Resume` (RuntimeLibcalls' UNWIND_RESUME under SjLj); wineh / wasm fail loudly. Checked with the
  11 test-suite C++ programs with landing pads at -O0 / -O2.
- CodeGenPrepare's splitBranchCondition runs with `-fast-isel` at -O1+ (TM.Options.EnableFastISel; X86 never
  sets JumpIsExpensive, `-jump-is-expensive` does). It was a stub that only held while llc rejected -fast-isel
  above -O0: when an option starts being accepted, check every stub that assumed it was off.
- ObjCARCContract (objcarc_contract.goose) on objcarc_util.goose (ARCInstKind, RC identity, ProvenanceAnalysis,
  the two DependencyAnalysis flavors it needs, ARCRuntimeEntryPoints): llc at -O1+ when the module has ARC calls,
  and opt `objc-arc-contract`. The inserted retainRV calls of BundledRetainClaimRVs are erased again at the end of
  run (its destructor), so their net effect is `notail` on the annotated calls and the split invoke edges. Funclet
  colors (scoped EH personalities) fail loudly. inline_function.goose has its own arc_* helpers, hence the arcu_
  names. Checked: the 13 contract-only ObjCARC tests and clang -fobjc-arc (gnustep) programs at -O1..-O3.
- X86LowerAMXType (x86_lower_amx_type.goose), llc and opt `x86-lower-amx-type`. Its use-list walks read the next
  use after the body like LLVM's use_iterator, so when a use moves to the new tile load the walk ends where
  LLVM's does (LLVM even crashes on two of its own -O0 tests that way). Allocas go to the entry block's begin()
  (head bit: in front of debug records). X86LowerAMXIntrinsics is a no-op unless -enable-x86-scalar-amx (loud).
  Checked: every CodeGen/X86/AMX test through llc and through opt at -codegen-opt-level 0 and 2.
- opt registrations of the codegen passes carry LLVM's RequiredPassInfoMixin as "required" (atomic-expand,
  stack-protector, dwarf-eh-prepare, safe-stack, replace-with-veclib, unreachableblockelim, the AMX passes,
  pre-isel-intrinsic-lowering): they also run on optnone functions.
- LSR: TTI.getTgtMemIntrinsic is false for every intrinsic on X86 (X86TTIImpl does not override it).
- Speed of the IR part of llc (`-stop-before=x86-isel`, parse to print, wall clock, 2026-12-24): goose / LLVM =
  0.41 / 0.73 (SPASS -O0 / -O2), 0.53 / 0.60 (lua), 0.57 / 0.81 (oggenc), 0.45 / 0.59 (sqlite3), 0.32 / 0.41
  (tramp3d-v4 -O2 -g, 97 MB of IR). No scaling problem seen.
- ObjCARCExpand (objcarc_expand.goose, opt `objc-arc-expand`). ObjCARCOpts (`objc-arc`, the rest of
  L1.extra.objcarc, ~3000 lines with PtrState) and the objc-arc-aa alias analysis are not ported; objc-arc-apelim
  no longer exists in LLVM 23.
- Option names are checked against LLVM: every CG_KNOWN_FLAGS entry must be a string literal somewhere in
  llvm/lib or llvm/tools (two were misspelled: -disable-preheader-prot, -disable-replace-with-vec-lib).
- InterleavedAccess with masked / vp loads and stores and (de)interleave intrinsics: X86 never lowers them, but
  getMask runs first and can leave a dead `and` (CreateAnd of two masks) or an llvm.vector.extract of a shuffled
  mask in the IR. Checked with the AArch64 / RISC-V masked interleave tests retargeted to x86-64 (avx2, avx512).
- SafeStack (safe_stack.goose: SafeStack.cpp, SafeStackLayout.cpp and StackLifetime's May liveness), in llc and
  opt `safe-stack`. It shares StackProtector's guard code (sp_ir_stack_guard = getIRStackGuard,
  sp_insert_ssp_declarations). Not ported (fail loudly): inlining a defined __safestack_pointer_address
  (TryInlinePointerAddress), -safe-stack-layout=0, byval arguments outside the alloca address space. The
  legacy pass builds its own ScalarEvolution (scev_invalidate + scev_get). Checked with the 46 imported SafeStack
  tests, CodeGen/X86/safestack*.ll, 136 test-suite files built with -fsanitize=safe-stack -fstack-protector-strong,
  the 23 test-suite programs (C++ EH, -g) and sqlite3 / lua / SPASS with `safestack` added to every function.
- ReplaceWithVeclib (replace_with_veclib.goose) on goose_vector's veclib.goose tables, in llc (-vector-library)
  and opt `replace-with-veclib` (allowed by vl_check_pipeline). Without a library it returns before looking at any
  call (vu_overload_type_at_arg is loud for VP intrinsics). Operand bundles on a replaced call fail loudly.
  Checked: the Generic / AArch64 / RISC-V replace-with-veclib tests retargeted to x86-64 under all libraries,
  CodeGen/X86/veclib-llvm.sincos.ll, tests/pass/replace-with-veclib.
- A scan of every x86-64 llc RUN line of llvm/test/CodeGen/X86 (scripts/cmprun.sh; ~6700 pass at
  -stop-before=x86-isel) found and fixed: vector m_Not / vector constants in CGP (andn sinking, ispow2),
  LSR OptimizeMax, ConstantHoisting's PGSO query (shouldOptimizeForSize with PSI / BFI), GCLowering (gcroot /
  gcread / gcwrite; strategies other than shadow-stack), X86PartialReduction's psadbw rewrite and the VNNI
  VPDPBUSD check. What it still reports for us: other triples (i386, Darwin, Windows), backend-only options,
  -code-model, emulated TLS (Android), shadow-stack GC, AMX, ExpandIRInsts beyond 128 bits.
- Whole-program checks beyond the corpus (scripts/cmpbig.sh, -O0 and -O2, -stop-before=x86-isel): sqlite3, lua,
  SPASS, oggenc, and test-suite SIBsim4, aha, treecc, hbd, minisat, consumer-jpeg, dijkstra, spirit, Shootout-C++
  EH tests, plus -fstack-protector-strong builds: identical to LLVM.
- CGP optimizePhiType is ported; its PhiNodes / Defs / Uses are SmallPtrSet<_, 4>, iterated in insertion order only
  while they hold at most 4 elements, so a web with more nodes of a kind fails loudly.
- ConstantHoisting's -consthoist-gep is ported (checked with -consthoist-gep=1 on every
  ConstantHoisting test and the 261 O2 llc inputs).
- opt registration: cg_opt_passes.goose (ids 2000..2199) hooks codegenprepare, atomic-expand, loop-reduce,
  canon-freeze, loop-term-fold, pre-isel-intrinsic-lowering, partially-inline-libcalls, consthoist,
  interleaved-access, expand-reductions, x86-partial-reduction and require<libcall-lowering-info> into
  passmgr.goose. opt's
  TargetMachine has CodeGenOptLevel `-codegen-opt-level` (unset = 0 = None, optdriver.cpp), so X86's
  BypassSlowDivision is off under opt; the new-PM LSR preserves LCSSA (SCEVExpander and SplitCriticalEdge).


## llvm-link, LTO pipelines, MergeFunctions, module summaries (goose_link, 2026-12-23)

Files: linker.goose (IRMover + LinkModules + the ValueMapper/MDNodeMapper subset), llvm_link.goose (driver; opt's
binary dispatches on argv[0], build.sh hard-links bin/llvm-link to bin/opt), lto_passes.goose, mergefunc.goose,
summary.goose (ModuleSummaryAnalysis + the index printer), summary_parser.goose (`^N = ...` entries),
pipelines.goose (`pb_phase`: lto-pre-link, thinlto-pre-link, lto).

- **One context for every module**: llvm-link parses all files into the same IR tables, so anything the parser keeps
  per module (md_slots, numbered types, attribute groups) is reset in parse_module, and anything that is per
  context in LLVM (struct names: `ty_set_struct_name` with the context-wide `.N` counter; uniqued metadata; the ODR
  type map `odr_types`) is not. Two parser traps this exposed: md_merge_uniqued must also remap named-metadata
  operands (a later module can define a node equal to an earlier module's, which replaces the placeholder), and a
  forward-referenced ODR-uniqued DICompositeType must redirect to the node in `odr_types` (`md_redirect`), not
  become a copy.
- **MergeFunctions**: the FnTree is buckets of equal StructuralHash searched for an *equal* node (see the header of
  mergefunc.goose for why ordering doesn't matter). Goose encodings that bit me: the call tail kind is
  `insts[].pred` (1 tail, 2 musttail, 3 notail), not `bits`; range / initializes attribute payloads are not uniqued
  by content (compare with `ii_attr_same`); a function that gets a body must have `globs[].is_decl = 0` or it
  prints as a declaration; GEP inrange is an index into `gep_inranges`.
- **Module summary** (`opt -module-summary -S`): AssignGUIDPass runs first (the `!guid` attachments are part of
  the output), then the module, then the index. The GUID entries print in GUID order with slots after the single
  "[Regular LTO]" module path. Fail loudly: value profiles (VP) on calls, MemProf metadata, module inline asm
  (CollectAsmSymbols needs an asm parser), vtables with `!type` and no EnableSplitLTOUnit, stack safety.
- **Status (2026-12-24)**: L2.link complete; L2.lto 141/144, L2.lto-passes 159/160, L2.thinlto 397/401. What is
  left belongs to other files: SLPVectorizer (getWidenedType of a struct), InlineFunction (key-instruction atom
  groups), SROA (debug records on a split load), MemProfContextDisambiguation's -memprof-import-summary, the pseudo-probe
  pass, and ValueAsMetadata::handleDeletion for a deleted global named by a uniqued DITemplateValueParameter
  (tests/pass/thinlto-pre-link/template-value-param-deleted.ll). No `harness/run perf` benchmark times
  llvm-link, mergefunc or the summary, so there is no perf report for them.
- **CFI / devirtualization** (cfi.goose, ltt.goose, wpd.goose, summary_yaml.goose): CrossDSOCFI, GlobalSplit,
  LowerTypeTests (with SimplifyTypeTests) and WholeProgramDevirt, including the ThinLTO import / export phases of
  the command-line test mode (`-lowertypetests-summary-action`, `-wholeprogramdevirt-summary-action`, the YAML
  `-read-summary` / `-write-summary` files). summary_yaml.goose holds only what the YAML form has (no call edges:
  WPD's addCalls is a no-op); its reader iterates GlobalValueMap keys in StringMap order (xxh3), as
  yaml::Input::keys() does, and its writer is yaml::Output's state machine. Bitcode summaries fail loudly. Still
  missing: DevirtIndex, -devirtualize-speculatively, -wholeprogramdevirt-check, non-x86 jump tables.
  WPD's remarks need `-pass-remarks=wholeprogramdevirt` (remarks.goose rm_ported_pass lists the passes with
  ported remarks) and go to `errbuf` as `remark: file:line:col: ...`. opt.goose calls
  `wpd_opt_startup` before the pipeline (-whole-program-visibility: AssignGUID + updateVCallVisibilityInModule, as
  optdriver.cpp does). ltt.goose also has small ports of convertUsersOfConstantsToInstructions
  (ReplaceConstant.cpp), ConstantExpr::getAsInstruction and appendToGlobalCtors (ModuleUtils.cpp) for the
  extern_weak jump table members.
- **Module inline asm in summaries** (asm_symbols.goose): RecordStreamer's states over a statement scanner;
  instruction operands mark every identifier used (registers, `@` specifiers and numbers excepted); directives
  outside the list (and numeric local labels, instruction prefixes) fail loudly.
- **Builds on a loaded machine**: `goose check src/opt.goose` reports parse/type errors in seconds and full
  checks in 5-10 min; a full build took 30-45 min while 4-5 agents built at once, and twice the goose frontend
  was OOM-killed (`build.sh: line 62: ... Killed`), once inside a publish. Always `goose check` before building.

## Coroutines (L1.extra.coroutines: coro_base, coro_shape, coro_sci, coro_frame, coro_spill, coro_layout, coro_insert, coro_frame_dbg, coro_clone, coro_split, coro_elide)

- Files: `coro_base.goose` (Coroutines.cpp helpers, the CoroInstr.h accessors as `cor_*`, CoroEarly, CoroCleanup with
  NoopCoroElider), `coro_shape.goose` (Shape: the `cs_*` globals, analyze / invalidate / clean, the ABI inits and
  checkWellFormed), `coro_sci.goose` (SuspendCrossingInfo, MaterializationUtils), `coro_frame.goose`
  (normalizeCoroutine: splitAround, rewritePHIs + ehAwareSplitEdge, swifterror), `coro_spill.goose` (SpillUtils:
  AllocaUseVisitor, spill collection), `coro_layout.goose` (FrameTypeBuilder, performOptimizedStructLayout,
  buildFrameLayout), `coro_insert.goose` (insertSpills, sinkLifetimeStartMarkers, lowerLocalAllocas,
  coro::salvageDebugInfo, buildCoroutineFrame), `coro_frame_dbg.goose` (buildFrameDebugInfo + the DIBuilder
  pieces), `coro_clone.goose` (BaseCloner / SwitchCloner, CloneFunctionInto on funcspec.goose's `fm_*` metadata
  mapper), `coro_split.goose` (CoroSplitPass, the switch / retcon / async splitters, the `.noalloc` variant,
  LazyCallGraph::addSplitFunction / addSplitRefRecursiveFunctions), `coro_elide.goose` (CoroElide,
  CoroAnnotationElide). Registration stays in misc_passes.goose (MP_CORO_*).
- One coroutine is split at a time: the Shape is global state (`cs_*`), as are the cloner (`cl_*`, a tracking VMap
  so mapped values follow RAUW like WeakTrackingVHs) and the frame data (`fd_*` hash maps, `fl_*` fields).
- The coro passes start from a fresh IRBuilder: `cor_irb_reset()` clears sroa.goose's `irb_prefix` (SROA leaves
  its ".0." prefix behind; it showed up as `%.0.async.ctx.frameptr` after default<O2>) and the tracking/debug
  location state.
- OptimizeFrame: `coro-split<reuse-storage>` gives arg 1; pipelines.goose sets arg 1 on the default pipelines'
  coro-split nodes when Level != O0 (they print as plain `coro-split`, like LLVM). StackLifetime (May) is
  safe_stack.goose's `sl_*`.
- CoroCleanup's inner SimplifyCFG run goes through the instrumentation by hand (`cor_run_simplifycfg`: bisect
  count, optnone skip).
- coro-cond (PK_CORO_COND) now runs its children when the module declares a coroutine intrinsic (passmgr.goose).
- Shared changes made for this unit: sroa.goose irb_insertvalue folds constants (ConstantFolder::FoldInsertValue)
  instead of failing; passmgr.goose accepts `function<>` and `simplifycfg<>` (empty parameter lists).
- Integer DI fields of type `U` / `I` (size, offset, ...) hold `md_value(c_int(i64, v))`, not `md_int(v)`; a 0 stays
  unset (-1) like the parser's normalization. Writing md_int there prints `size: <unknown metadata>`.
- Fails loudly: custom ABIs (`coro.begin.custom.abi`), a coro.await.suspend invoke with operand bundles,
  coro-annotation-elide of a call with bundles, `-coro-elide-branch-ratio`, sinkLifetimeStartMarkers with more
  than four candidate blocks (SmallPtrSet pointer order) when several qualify, giving an unwind destination to a
  catchswitch / cleanupret that unwinds to the caller, cloning a coroutine whose block addresses are taken.
  Optimization remarks of the coro passes are not emitted.
- Remaining unit failures (13): all need pgo-instr-gen / pgo-instr-use / sample-profile (other units).

## IR PGO (L1.extra.pgo.instr: pgo_gen, instrprof_reader, pgo_use, pgo_icp, pgo_memop, prof_verify, instrprof_promote, chr; goose_extra 2026-12-26)

- `pgo-instr-gen` (pgo_gen.goose): FuncPGOInstrumentation, the CFGMST (pg_e_* edge arrays + pg_bi union-find keyed
  by block + 1, -1 = the fake node), JamCRC hash, select / memop / indirect-call value profiling, comdat renaming,
  funclet bundles from lsi_color_eh_funclets. SplitIndirectBrCriticalEdges(IgnoreBlocksWithoutPHI = false) is gcov's
  `gcv_split_indirectbr_critical_edges` (the same LLVM function). The MST and the value-site lists are shared with
  the use side (pg_func_info builds them; create_var = false there). ctx-instr-gen, -pgo-block-coverage
  (BlockCoverageInference) and -enable-vtable-value-profiling fail loudly.
- The indexed profile reader (instrprof_reader.goose) keeps the whole file in `pr_data` and parses one record at a
  time into `pr_r_*` (counts, uniformity bits, value sites as (kind, first, n) runs over pr_r_vd_*). Only indexed
  profiles (versions 1..14); the MemProf section is not parsed; the Itanium remapper fails loudly.
- `pgo-instr-use` (pgo_use.goose): PGOUseBBInfo lives in arrays parallel to pg_bi (`pu_*`), the In/OutEdges lists are
  linked runs in pu_l_*. fixFuncEntryCount recomputes LI / BPI / BFI after invalidating the function's cached ones
  (the CFG changed through critical edge splitting). The profile summary goes in with the PSI refreshed only if it had
  none (PSI->refresh keeps an existing summary). -pgo-warn-misexpect prints the warning (location from the
  condition's DILocation); remarks (-pgo-emit-branch-prob, verifyFuncBFI) are not emitted.
- `pgo-icall-prom` (pgo_icp.goose): the InstrProfSymtab is a flat (MD5, function) list; two different functions
  with one MD5 fail loudly. CallPromotionUtils (versionCallSite, promoteCall with argument / return casts, musttail)
  live there too (inliner.goose has its own smaller promote_call for tryPromoteCall). The vtable comparison
  (-enable-vtable-profile-use) fails loudly. Pipelines pass InLTO through the node arg (bit 0; bit 1 = SamplePGO).
- `pgo-memop-opt` (pgo_memop.goose): drops the cached DominatorTree instead of updating it.
- `prof-inject` / `prof-verify` (prof_verify.goose): the verifier's per-function wrapper is optional, so optnone
  functions are skipped; errors are printed through errs() and set `inm_had_error` (opt exits 1 afterwards, like
  NewPMDriver's HasErrors).
- Counter promotion (instrprof_promote.goose): LoopToCandidates is a flat (loop, load, store) list; the recursion of
  getMaxNumOfPromotionsInLoop keeps its target loops on `ipp_stk`. With UseBFIInPromotion (CS pipelines) a fresh BPI /
  BFI of the function is computed and dropped again. Sampling (-sampled-instrumentation) is in instrprof.goose.
  InstrProfOptions come from the instrprof node's arg (ipl_opts bits, see instrprof.goose); text `instrprof` has none.
- `chr` (chr.goose): CHRScope records with their RegInfos / Subs / CHRRegions as runs in pools (ch_rpool / ch_spool /
  ch_cpool; appending moves a run to the pool end), sets as bits in one HMap keyed (owner, id), condition-value sets
  as runs in ch_cv. The recursive steps (findScopes, splitScope, checkHoistValue, setCHRRegions, hoistValue) keep
  their per-call vectors on shared global stacks with base marks (Goose forbids growable locals across recursion).
  Region::blocks() / elements() are implemented here over regioninfo.goose's tree. The DominatorTree is updated only
  by SplitBlock (as in LLVM: the clones are not in it, which Region::contains relies on).
  Trap: IRBuilder::CreateLogicalAnd folds only when all three select operands are constants (CreateSelect's
  ConstantFolder), so the first merged condition is `select i1 true, i1 %c, i1 false`, and it gets the
  `!{!"unknown", !"chr"}` !prof.
- PGO pipelines (pipelines.goose `pb_init_pgo`): -pgo-kind=pgo-instr-gen/use-pipeline and -cspgo-kind; the
  pre-inliner is a ModuleInlinerWrapperPass node with arg 100 (inliner.goose `inl_preinline_params`); pgo-instr-gen's
  node arg 2 is PGOInstrumentationGenCreateVar (no textual name in LLVM). Sample-profile use, memory profiles and
  PGO with lto<On> / O0 fail loudly.
- Sweeps (0 differs, 0 bad-ir): pgo-instr-gen; pgo-instr-gen,instrprof (plain, -do-counter-promotion,
  -sampled-instrumentation); pgo-memop-opt; pgo-icall-prom; function(prof-inject),prof-verify;
  require<profile-summary>,function(chr) -force-chr; and a CHR sweep that fires:
  `pgo-instr-use,function(prof-inject),require<profile-summary>,function(chr)` with
  `-pgo-test-profile-file=<any test profdata> -force-chr -chr-bias-threshold=0.5
  -profcheck-default-select-true-weight=1000 -profcheck-default-select-false-weight=1` (pgo-instr-use provides the
  profile summary, prof-inject the branch weights).
- Remaining PGOProfile failures (17): memprof-use and its flags (10, a separate pass), -pgo-block-coverage (2),
  ctx-instr-gen / noinline-nonprevailing (2), vtable value profiling and vtable ICP (2), the Itanium remapper (1).
- CHR traps found by the sweeps: PHINode::removeIncomingValueIf fills holes from the end (phi_remove_incoming
  backwards), and the static allocas are moved with the head bit even when already first.
- CHR on `-g` modules with key-instruction atoms fails loudly in the ValueMapper (mapAtomInstance is not ported):
  63 loud files in the firing sweep.

## MemProf (L1.extra.memprof: memprof, memprof_ccg*, memprof_reader, memprof_use, blake3; goose_extra 2026-12-26)

- `memprof` / `memprof-module` (memprof.goose, MemProfInstrumentation.cpp): complete, HeapProfiler 11/11. Reuses
  sancov.goose's san_* module helpers and asan_common.goose's ctor with the version-check call. Loud: masked
  loads / stores of scalable vectors (LLVM's cast<FixedVectorType> asserts). Traps the sweep found: unnamed functions
  are skipped (`-memprof-debug-func` defaults to ""), getUnderlyingObject's default MaxLookup is 10.
- `memprof-context-disambiguation` (MemProfContextDisambiguation.cpp, the IR / regular LTO path), split in files by
  LLVM's sections: memprof_ccg.goose (data: nodes / edges, cgl list pool, DenseSet<uint32_t> set operations on
  llvm_densemap.goose, MapVector<CallInfo, node> as lists + one HMap keyed by (map id, call)), memprof_ccg_build
  (constructor, addStackNodesForMIB, duplicate / propagate context ids, connectNewNode, the bucket-exact
  DenseMap<uint64_t> `cgd_*` used for StackIdToMatchingCalls and memprof-use's UniqueFullContextIdAllocInfo),
  memprof_ccg_stack (updateStackNodes, assignStackNodesPostOrder, fixupImportantContexts), memprof_ccg_clone (edge
  moves, markBackedges, identifyClones), memprof_ccg_targets (handleCallsitesWithMultipleTargets, partition, tail-call
  search), memprof_ccg_assign (mergeClones, CloneFunction copy of funcspec.goose's with the call map), memprof_ccg_pass
  (assignFunctions, updateCalls, -memprof-dump-ccg / -memprof-report-hinted-sizes printing, run). 48/48 with the
  HeapProfiler tests; sweep `memprof-context-disambiguation -supports-hot-cold-new`: 12170 identical, 0 loud.
  A CallInfo is an i64 `(call + 1) << 32 | clone`, a FuncInfo likewise. Recursive steps copy edge lists onto the
  global `cg_stk` and truncate back (Goose forbids growable locals across recursion); visited sets are epoch stamps in
  the node / edge records (`vis`, `stk`). Loud: -memprof-import-summary (ThinLTO backend), the dot export, LLVM's
  null-dereference paths (updating a null call clone, a callee that is neither a function nor an alias).
  -memprof-dump-ccg prints stand-in addresses (0x10000000 + 256 * row); the "CCG after merging" dump is missing
  (stderr only). Trap: `cg_imp_rows[cg_imp_entry(id)]` (indexing a table with a call that appends to it) read a stale
  length; bind the call first.
- `memprof-use<profile-filename=F>` (memprof_use.goose + memprof_reader.goose + blake3.goose): the pass arg is the
  interned file name. The indexed header comes from instrprof_reader.goose's pr_open; memprof_reader reads MemProf
  V3 / V4 (radix-tree call stacks, 17-byte frames) into flat pools (mrf_* frames, mra_* alloc sites with 28 MIB
  values each, mrc_* call sites). The CallStackTrie from profile data is memprof_use's own (mt_*; the inliner's in
  inline_function.goose is the BuiltFromExistingMetadata variant). PGOProfile memprof*.ll 9/10. Loud:
  -memprof-salvage-stale-profile (undrift: extractCallsFromIR, getMemProfCallerCalleePairs, longestCommonSequence,
  getCanonicalFnName), -memprof-annotate-static-data-prefix, a non-default
  -memprof-lifetime-access-density-cold-threshold (a float cl::opt), merging callee GUIDs into existing !prof,
  memprof remarks, MemProf V2 and data access profiles. `-memory-profile-file` in the default pipelines is still loud
  (pipelines.goose).
- DenseMap<uint64_t> hashes with `mix()`, not `* 37` (knowledge/llvm/profiles.md was wrong; fixed).
- Sweeps (0 differs, 0 bad-ir): `memprof-module,function(memprof)` and with `-memprof-use-callbacks` (4 loud: scalable
  masked accesses); `memprof-context-disambiguation` with `-supports-hot-cold-new`; `memprof-use<profile-filename=
  tests/imported/llvm/Transforms/PGOProfile/Inputs/memprof.ac1f7caa.profdata>` (see the final report for its counts).

## Sample profiles (L1.extra.sample-profile: add_discriminators, sample_prof*, sample_profile*, sample_context_tracker; goose_extra 2026-12-26)

- `add-discriminators` (add_discriminators.goose): complete, 12/12; sweep 12170 identical. `-enable-fs-discriminator`
  fails loudly. `dil_clone_with_base_discriminator` leaves pseudo-probe discriminators alone.
- Data model (sample_prof.goose): FunctionId = an interned `spid` (a name string id, or an MD5 hash only; equality
  is id equality; `spid_cmp` is FunctionId::compare with compareMemory's null-is-smaller). FunctionSamples = `spfs`
  records; the BodySampleMap is a linked list of `spb` records sorted by LineLocation, each with a list of call
  targets (`spt`); the CallsiteSampleMap is one linked list of `spc` records sorted by (LineLocation, callee
  FunctionId), each owning the callee's FunctionSamples. CS contexts are runs in `spfr`. Lookups are linear scans
  (profiles per function are small; a big profile would make this quadratic). `spfs_clone` is the deep copy.
- The SampleProfileMap is a model of libstdc++'s unordered_map<uint64_t, ...> (`spmm_*`, several instances, map 0
  = the reader's profiles; nodes in one pool, each map's buckets a region of `spm_bkt`; ported from Jai's Sp_Umap,
  checked there against the system libstdc++): its iteration order is observable (flattening, the summary of a
  CS profile, the matcher's distribution, the reader's insertion order). Never keep a list across inserts.
- Readers: sample_prof_reader.goose (text, the summary builder, ProfileSummary::getMD), sample_prof_binary.goose
  (raw binary, ext-binary with zlib sections, MD5 / fixed-length MD5 name tables, function metadata, profile symbol
  list, module-filtered reading in the DenseSet<StringRef> order of the canonical names, CS context lists; GCC V407)
  and `sp_create` / `sp_read_profile`. zlib uncompress goes through hostzlib.c (`goose_zlib_uncompress`, dlopen of
  libz.so.1, like the compress path). Reader errors print LLVM's diagnostics and exit 1 at once.
- The loader: sample_profile.goose (options, SymbolMap, ProfiledCallGraph + scc_iterator + scc_member_iterator,
  findFunctionSamples, the base impl: block weights, equivalence classes, propagation, profi glue, coverage tracker,
  AppliedSamples remarks), sample_profile_inline.goose (inlineHotFunctions(WithPriority) with the libstdc++
  push_heap / pop_heap CandidateQueue, ICP through pgo_icp.goose, updateIDTMetaData, findExternalInlineCandidate,
  promoteMergeNotInlinedContextSamples, inliner remarks), sample_profile_pass.goose (generateMDProfMetadata,
  emitAnnotations, runOnFunction, the pass entry with the CS / probe tweaks, rejectHighStalenessProfile, coverage
  warnings, PopularDest remarks).
  - InlineFunction runs with `ifi_update_profile = false` (IFI.UpdateProfile; a switch added to inline_function.goose,
    default true for every other caller).
  - The SymbolMap is keyed by the MD5 of the name (HashKeyMap). An entry whose value depends on the value symbol
    table order (a function `f` and another whose canonical name is `f`) is -2 and fails loudly when used.
  - The node arg of `sample-profile` is the LTO phase (bits 0..3) plus bit 4 = use PGOOptions::ProfileFile.
- Pseudo probes (sample_profile_probe.goose): `pseudo-probe`, `pseudo-probe-update`, extractProbe,
  setProbeDistributionFactor, PseudoProbeManager. Sweeps `pseudo-probe` 12053 identical; `pseudo-probe,simplifycfg`
  needed three SimplifyCFG fixes (probes skipped by getFirstNonPHIOrDbg) and one pre-existing critedge fix
  (knowledge/llvm/simplifycfg.md). `-verify-pseudo-probe` fails loudly.
- profi (sample_profile_inference.goose): MinCostMaxFlow with a CSR edge array (rev = the partner's global index),
  even flow distribution (findAugmentingDAG / augmentFlowAlongDAG), FlowAdjuster (join islands, rebalance unknown
  subgraphs). The Function specializations (isExit, findUnlikelyJumps) and SampleProfileInference::apply are in
  sample_profile.goose `spl_apply_profi`.
- The stale profile matcher (sample_profile_matcher.goose) and flattenProfile: anchors as sorted (line, disc, fid)
  ranges on a global stack (`spa_*`), Myers LCS in two copies (`spm_lcs` may match unused functions, `spm_lcs_fo`
  only cached ones) because the call-graph matching recurses into an LCS and Goose forbids growable locals across
  recursion. The LocToLocMaps are one HMap keyed (locmap, IR loc) in sample_prof.goose (`spm_lm`), used by
  `spfs_map_loc`. Loud: Itanium demangled base names, extra ext-binary reads for the call-graph matching, a profile
  matched to two functions.
- CS profiles (sample_context_tracker.goose): the trie's AllChildContext is a vector of child ids sorted by
  SampleContextFrame::getHashCode (std::hash<std::string> = libstdc++ _Hash_bytes for names); moving a subtree
  re-parents the ids (LLVM copies, then destroys the old copy). The CS profiled call graph is `pcg_add_cs`.
- Trap: the LazyCallGraph drops *every* ivec (`iv_reset`) when it is rebuilt (the matcher's buildTopDownFuncOrder
  does), which corrupted the trie's and the profiled call graph's vectors: the sample code has its own copy
  (`spv_*` in sample_prof.goose). Any new module-level structure built on ivec.goose must not live across an
  lcg rebuild.
- Sample-use pipelines (pipelines.goose `pgo_action == 3`): default / thinlto-pre-link / thinlto; the inliner
  wrapper node's arg carries PGO bits (`<< 12`: 1 EnableDeferral = -enable-npm-pgo-inline-deferral for every
  PGOOptions, 2 HotCallSiteThreshold = 0 in an LTO pre-link with SampleUse), decoded in passmgr.goose into
  inliner.goose's `inl_pgo_bits`. Sample use with lto<On> or O0 fails loudly.
- Remarks: `-pass-remarks=sample-profile` / `-pass-remarks-analysis=sample-profile` (AppliedSamples, PopularDest,
  InlineAttempt, InlineFail, Inlined, NotInline) and the coverage warnings go to errbuf (the order with the remarks
  matters). `-pass-remarks=inline` stays rejected: accepting it would silently drop the CGSCC inliner's remarks.
- Loud: the Itanium remapper (-sample-profile-remapping-file), -sample-profile-inline-replay, vtable type profiles,
  -sample-profile-remove-probe, -annotate-sample-profile-inline-phase, FS discriminators, remark hotness, the later
  BFI computations under -use-iterative-bfi-inference (set by probe / CS profiles).
- Unit: 87/94 opt + 8/12 analysis (+ Coroutines/coro-inline.ll). Remaining: remap*.ll (3, remapper),
  function_metadata.ll / csspgo-import-list.ll (inline replay), pseudo-probe-update.ll and
  profile-correlation-irreducible-loops.ll::analysis (iterative BFI), remarks-hotness.ll (hotness threshold auto),
  csspgo-inline / csspgo-use-preinliner / remarks-hotness ::analysis (-pass-remarks=inline).
- Sweeps (0 differs, 0 bad-ir): add-discriminators; pseudo-probe; pseudo-probe,simplifycfg; sample-profile with
  Inputs/inline.prof (also -sample-profile-use-profi), inline.extbinary.afdo, profile-context-tracker.prof (CS text)
  and profile-context-tracker.5a57ba0d.profdata (CS ext-binary); pseudo-probe,sample-profile with
  pseudo-probe-profile.prof (6 loud: SymbolMap order); the sample-use pipelines (default / thinlto-pre-link /
  thinlto <O2> with inline.prof, thinlto-pre-link with csspgo-import-list.prof) over SampleProfile, Inline, e2e/O2.
- Perf: not measured; the body / callsite maps are linear lists and the coverage keys are MD5s of strings.

## DataFlowSanitizer (dfsan.goose, dfsan_fn.goose, dfsan_visit.goose, special_case_list.goose)

- dfsan.goose: options, ABI list, module setup / wrappers / runImpl; dfsan_fn.goose: DFSanFunction (maps, shadow
  and origin load / store, combine*); dfsan_visit.goose: the visitor and the per-function driver.
- LLVM's nested local IRBuilders are emulated with the global irb_* state: every dfs_ function that makes its own
  builder saves / restores the caller's (msn_irb_save / msn_irb_restore); dfs_at(pos) = IRBuilder(Pos).
- DenseMaps keyed by value id are id-indexed i32 tables plus a key list for the reset (dfs_mget / dfs_mset /
  dfs_mclear); CachedShadows chains (lo, hi) pairs from a head table; ShadowElements are runs in one pool.
- The DominatorTree is recalculated (dt_recalculate) after every CFG change during the visit (LLVM updates it
  through SplitEdge / a lazy DomTreeUpdater) and deliberately left stale during the -dfsan-debug-nonzero-labels
  post-pass, as in LLVM.
- special_case_list.goose keeps one live list (scl_create_or_die resets it). Reuse it for sancov / sanitizer
  ignorelists; GlobMatcher's RadixTree filter is not ported (it only filters: every glob is matched).
- Loud failures: callbr return values, extractvalue / insertvalue of an unsized aggregate (shadow i8, UB in LLVM),
  shadow-mapping constants that do not fit a <64-bit intptr, `#!special-case-list-v1` regexes with metacharacters,
  calls of a wrapper whose arguments do not fit F's type.
- Perf: CachedShadows / ShadowElements lookups are linear in the set sizes, unwrapped-function lookup is linear in
  the number of wrappers.

## HWAddressSanitizer (hwasan.goose, hwasan_fn.goose, hwasan_stack.goose; goose_extra 2026-12-26)

- hwasan.goose: options, ShadowMapping::init, initializeModule (removeASanIncompatibleFnAttributes with ReadsArgMem,
  the ctor / comdat, the .note.hwasan.globals note, instrumentGlobals / instrumentGlobal with the descriptors and the
  tagged aliases, the personality thunks, __hwasan_tls), the pass entry `hwasan` / `hwasan<kernel;recover>`
  (XP_HWASAN = 1959, arg bit 0 kernel, bit 1 recover). hwasan_fn.goose: callbacks, interesting operands, the callback
  / inline checks (int3 trap), mem intrinsics, the prologue (fixed / TLS / frame records), landing pads,
  -hwasan-percentile-cutoff-hot (consthoist.goose ch_fn_in_call_graph) and -hwasan-random-rate (lower_allow_check's
  mt19937_64, seeded like Module::createRNG("hwasan")), sanitizeFunction. hwasan_stack.goose: memtag::StackInfoBuilder,
  isSupportedLifetime / forAllReachableExits with a port of CFG.cpp's isReachableImpl that takes a stop set, an
  exclusion set and LoopInfo (aautil.goose's cfr_* has no exclusion sets), tagAlloca, annotateDebugRecords,
  alignAndPadAlloca.
- StackSafety is reused from asan (stack_safety.goose, lazy at the first query; stk_reset at the pass start).
- The DT / PDT / LoopInfo are recomputed for the stack instrumentation and invalidated after each sanitized function
  (LLVM keeps them updated through the DomTreeUpdater; nothing later in the pass reads them).
- SplitBlockAndInsertIfThen with a given ThenBlock (the inline check's shared fail block) is hwa_split_if_then.
- Trap found by the forced sweep: MemIntrinsic::getDest() / getSource() strip pointer casts, so ignoreMemIntrinsic
  must look through `addrspacecast (ptr addrspace(1) @g to ptr)` (cgp_strip_pointer_casts).
- Targets: x86-64 and targets with no special handling (no triple: tag shift 56, mask 0xFF, the FastMasks retag list,
  untagPointerOperand rewrites the access). Loud: AArch64 / RISC-V (outlined checks, Android TLS slot, brk / ebreak),
  inline checks on generic targets (LLVM's "unsupported architecture" fatal error; every checked access without -hwasan-instrument-with-calls), sized checks of scalable
  accesses, -pass-remarks=hwasan and remark files, an entry block that changed during instrumentation.
- Unit: 14/14 opt. Sweeps (0 differs, 0 bad-ir): see SWEEPS CLEAN in the report.

## L1.extra.analysis-misc (print<stack-safety-local>, print-stack-safety, print<stack-lifetime><may|must>, print<hash-recognize>)
- Printers live in stack_safety.goose (stk_print_local / stk_print_global / stk_errs_global_info / stk_print_lifetime)
  and hash_recognize.goose (hr_print; recognizeCRC's failure reason is hr_reason / hr_reason_str). Registered in
  extra_passes.goose (XP_PRINT_STACK_SAFETY_LOCAL 1672, XP_PRINT_STACK_LIFETIME 1673 (arg 1 = must),
  XP_PRINT_HASH_RECOGNIZE 1812 (loop), XP_PRINT_STACK_SAFETY 1960 (module)). There is no `print<stack-safety>`
  in LLVM; the module printer is `print-stack-safety`. -stack-safety-print is now ported (it prints from getInfo).
- printer.goose has a printInfoComment hook, pr_info_set(v, text): text printed after an instruction and before its
  newline (after the gc.relocate comment). pr_annot_reset clears it. The StackLifetime annotation writer uses it.
- UseInfo::Calls is a std::map ordered by (ParamNo, Callee *). Parsed functions follow value-id order. A declaration
  that AutoUpgrade creates (llvm.va_start -> llvm.va_start.p0, masked.load.*.p -> .p0) gets an address that malloc
  reuses from freed old declarations; LLVM printed va_end before va_start. autoupgrade.goose now marks these
  declarations (au_is_new_decl), and the printer fails loudly when such a callee shares a ParamNo with another call.
- The print<stack-safety-local> / print-stack-safety printers call st_touch (the AssumptionCache that SCEV needs gets TTI,
  so LLVM prints the subtarget's unknown-feature warnings after the header line).
- getSCEVAsPointer on an integer of any width: getTruncateOrZeroExtend to the intptr type. The getMinusSCEV from
  the pointer base then gives CouldNotCompute, so the result is an unknown range. This used to fail loudly for
  widths other than 64.
- Sweeps (--analysis, -j 12) for all four printers: 0 differs apart from the known verify.ll. The remaining failures are
  loud: the auto-upgraded callee order (14), plus SCEV's scalable allocas and aggregates.

## Attributor (L1.extra.attributor)

Files: `attributor.goose` (the framework: pools, IRPosition, states, the AA table, getOrCreateAAFor / updateAA /
runTillFixpoint, manifest + AttrsMap, InformationCache, the MustBeExecutedContextExplorer, seeding, the module /
CGSCC / light drivers, shallow and deep wrappers), `attributor_query.goose` (liveness, checkForAll*,
AbstractCallSite, checkForAllUses with its EquivalentUseCB kinds), `attributor_aas.goose` (the kind dispatch:
construct / initialize / update / manifest / deduced attribute / optimistic / pessimistic), `attributor_cleanup.goose`
(cleanupIR, the CallGraphUpdater), `attributor_rewrite.goose` (registerFunctionSignatureRewrite,
rewriteFunctionSignatures, the AAPrivatizablePtr repair callbacks), one file per AA family (`_fn`, `_memory`,
`_dead`, `_ub`, `_h2s`, `_pv`, `_pcv`, `_vcr`, `_nn`, `_reach`, `_misc`, `_pi`, `_ptr`, `_priv`, `_ici`).

Design:
- One row per AA in `aas: AA[>..]`: kind, position kind, `Irp {enc, v, ctx}`, the state `BS {known, assumed, best,
  worst, mode}` (bit or increasing-integer state), the dependences, and generic payload slots (`x`, `h0..h3` pool
  vector handles, `u0`, `u1`, `b0`, `b1`). Each kind documents what its slots hold at the top of its section. Kinds
  with more state have their own side tables (`pias`, `pies`, `cpxs`, `vces`, `pcv_aps`, `dfes`, `ubes`, `rqs`, the
  `rw_*` rewrite rows); all of them are reset in `atr_reset_ext_tables`.
- Pool vectors (`av_*` over `avr` / `avd`) and one open-addressing hash table `ah_tab` keyed by (map id, key) replace
  every SmallVector / DenseMap / SetVector. Map ids are only valid until the next `ah_reset` (per Attributor run).
- Recursion: the AA updates call each other through `atr_get_aa`. No growable local can be in scope at a call into the
  cycle, so temporaries go on the global `at_stk` (`at_mark` / `at_release`) or into pool vectors. Every function in
  the cycle is `recursive fn`.

Traps:
- The output depends on the number of fixpoint iterations (LLVM gives AAs that still change after
  `-attributor-max-iterations` a pessimistic fixpoint). Every checkForAll* call must pass LLVM's exact liveness flags
  (`bb_only` = CheckBBLivenessOnly, `pot_dead` = CheckPotentiallyDead): one wrong flag creates AAs earlier and shifts
  the iteration count. `-goose-atr-trace` prints our AAs in creation order on stderr, in the shape of LLVM's
  `-attributor-print-dep` lines; diff it against LLVM's `-attributor-print-dep`. When our own fixpoint does not
  converge, Goose fails loudly: the corpus has files where LLVM does not converge either (break_continue_goto.ll).
- `atr_change_after_manifest(p, v, change_droppable)`: LLVM's default is `true`.
- `rewriteFunctionSignatures` walks a DenseMap keyed by Function pointers. When two rewrites create the same value name
  in one caller, LLVM's order is not reproducible; this fails loudly (`rw_check_name_order`).
- Insertion at `getFirstInsertionPt()` / `BasicBlock::begin()` has the head bit: use `inst_insert_before_head`.
- `attributor-light` (module pass) uses only cached analyses. If an earlier pass left DT / LI / CI / SCEV / LVI
  results, it fails loudly instead of modelling which results LLVM's FAM would have.

What fails loudly (by sweep frequency): a fixpoint that does not converge; AAValueConstantRange /
AAPotentialConstantValues of integers wider than 64 bits; computeKnownFPClass of aggregates and scalable vectors
(AANoFPClass); index widths over 64 bits; the pointer-order rewrite name conflict; `-attributor-print-dep`,
`-attributor-print-call-graph`, dot graphs, `-attributor-seed-allow-list`; remarks; `-attributor-assume-closed-world`
(and AAIndirectCallInfo in a closed world); GPU address spaces; deep wrappers in the CGSCC pass; the OpenMPOpt AAs
(AAExecutionDomain and others).

Perf: not measured yet (`./harness/run perf --impl goose` on the attributor benchmarks is still to do).

## OpenMPOpt (L1.extra.openmp-opt: openmp_opt, openmp_aas, openmp_icv, openmp_ed, openmp_ki, openmp_ki_manifest, gen_omp_kinds)

Files: `openmp_opt.goose` (cl::opts, OMPInformationCache = `omp_rfi_decl` / `omp_rfi_map` (UsesMap: (function + 1) ->
pool vector of uses), the OpenMPIRBuilder pieces (addAttributes, getOrCreateRuntimeFunction, SrcLocStr / Ident maps),
OpenMPOpt::run and the host transformations, getUniqueKernelFor, rewriteDeviceCodeStateMachine, internalizeFunctions,
the module / CGSCC / postlink drivers), `openmp_aas.goose` (registerAAs, registerAAsForFunction, AAHeapToShared),
`openmp_icv.goose` (AAICVTracker), `openmp_ed.goose` (AAExecutionDomain, AA::isPotentiallyAffectedByBarrier,
AANoSync::isAlignedBarrier, the kernel environment accessors), `openmp_ki.goose` (KernelInfoState, AAKernelInfo
function / call site, AAFoldRuntimeCall, the virtual-use and kernel-environment callbacks), `openmp_ki_manifest.goose`
(SPMDization with guarded regions, forceSingleThreadPerWorkgroup, buildCustomStateMachine). `gen_omp_kinds.goose` is
generated by `tools/gen_omp_kinds.py` from OMPKinds.def (runtime functions + signatures, attribute sets in both
OptimisticAttributes variants, ICVs); rerun it after an LLVM update.

Design:
- The pass resets the Attributor (`atr_reset`) *before* building the information cache: the UsesMap and every OpenMP
  side table live in the Attributor's pools / hash maps, valid for one pass run.
- AttributorConfig: `at_default_init_live_internals = false`, `at_rewrite_signatures = false`, `at_delete_fns = true`,
  `at_max_iterations` (32 host, -openmp-opt-max-iterations device), `at_omp_init_callback` (markLiveInternalFunction
  calls omp_register_aas_for_function), `at_ipo_amendable_kernels` (module pass: "kernel" functions are IPO amendable).
- New AA kinds in the shared dispatch (attributor_aas.goose): AAK_ICV_TRACKER (optional<Value*> in u0 with OV_NOVAL),
  AAK_EXECUTION_DOMAIN (side table `edes`; ExecutionDomainTy rows in `edvs`, -1 = a default-constructed one),
  AAK_HEAP_TO_SHARED (h0 MallocCalls, h1 PotentialRemovedFreeCalls, u0 SharedMemoryUsed), AAK_KERNEL_INFO (side table
  `kiss`, not a BS state: aa_is_valid / is_fix / optimistic / pessimistic dispatch on it), AAK_FOLD_RUNTIME_CALL (u0
  SimplifiedValue, u1 the runtime function; its pessimistic fixpoint sets nullptr).
- Hooks in shared Attributor code: VirtualUseCallbacks (`ki_virtual_uses_ok`, called by checkForAllUses /
  checkForAllCallSites), the simplification callback kind SCB_FOLD_RUNTIME_CALL, the kernel environment
  GlobalVariableSimplificationCallback in atr_get_initial_value_for_obj, AAIsDead's isDeadFence and AAPointerInfo's
  CanIgnoreThreadingForInst (both look the AAExecutionDomain up), identifyDeadInternalFunctions' TLI getLibFunc check
  in the CGSCC pass (tli_get_libfunc: name and prototype).
- KernelInfoState copies are deep (`kis_copy` / `kis_assign`); StateBefore is a fresh row per update (pools are reset
  per run). GuardedInstructions is not part of the state.

Traps:
- `guard` is a keyword (a statement): `var guard` does not parse.
- `cmp_is_equality` (simplifycfg.goose) and `asi_has_assumption` (attributor_misc.goose) already exist; same-name
  helpers in another file make every call ambiguous. Grep before adding a helper.
- ic_combining / ic_calls functions need `ic::` (first_non_phi_or_dbg_or_alloca, icx_ret_align).
- New instructions of OMPIRBuilder at `getFirstInsertionPt()` / `begin()` use the head bit (inst_insert_before_head);
  `Instr->getIterator()` / `CallInst::Create(..., I)` do not (inst_insert_before).
- IRBuilder::SetInsertPoint(BB, It) also takes It's debug location (the hideMemTransfersLatency handle alloca).

Fails loudly: -openmp-opt-enable-merging (mergeParallelRegions is not ported), every OpenMPOpt remark (when
-pass-remarks* selects openmp-opt), -openmp-print-icv-values / -openmp-print-gpu-kernels / -openmp-opt-verbose-remarks,
GPU triples (nvptx / amdgcn: Config.IsGPU and the GPU address spaces), integer-extension attributes for targets that
want them, creating a __kmpc_fork_call declaration (the !callback metadata), a function named __last, a global thread
id passed as a variadic argument, internalizing a function whose block addresses are taken, a kernel calling another
kernel (LLVM's llvm_unreachable).

Sweeps (2026-12-27): openmp-opt / openmp-opt-cgscc 12170 / 12170 identical; attributor / attributor-cgscc (with
-attributor-manifest-internal -attributor-annotate-decl-cs) 11502 / 11570 identical, all 0 differs, 0 bad-ir.
Unit: 52/53 opt (parallel_region_merging.ll loud). Attributor unit 168/173 (the 4 OpenMP reduced tests pass now).
Perf: no benchmark has OpenMP (the passes exit early without the "openmp" module flag).
