# impl/jai notes

- The compiler (beta 0.2.030) isn't in the workspace image, because its download URL is private. `build.sh` calls
  `scripts/ensure-jai.sh`, which installs it once into `/persistent/toolchains/jai` from the `JAI_COMPILER_URL`
  environment variable. Never write that URL into the repo, reports or logs. If it's missing, stop and say so in a
  challenge report.
- Docs: `/persistent/toolchains/jai/how_to/*.jai` (numbered tutorials), `README.txt`, `CHANGELOG.txt`, and the module
  sources in `/persistent/toolchains/jai/modules`. Training data for Jai is thin and the language changes between
  betas, so check against the how_to files and modules rather than relying on memory.
- `build.sh` compiles each `src/<tool>.jai` with the x64 backend (`-x64`, bounds checks and stack traces on) by
  default: ~3 s for all three tools. See "Build modes" below for the optimized build that `perf` uses.

## Build modes and compile-time performance

- **One binary, three names.** `build.sh` compiles `src/opt.jai` once and copies it to `bin/llc` and
  `bin/llvm-link`; `main` (opt.jai) picks the tool from the base name of argv[0]. (Until 2026-11 three programs were
  compiled, in parallel; three optimized compiles at once got OOM-killed.)
- Both modes go through the metaprogram `build.jai` (`jai build.jai - <x64|optimized> <src> <exe> <outdir>`), which
  puts `impl/jai/modules` first in the import path: its `Default_Allocator` (glibc malloc, no trimming) replaces
  Jai's stripped rpmalloc, which decommitted every empty span (madvise) and re-faulted it on the next allocation
  (~1M page faults, 3 s of system time on -O2 SPASS.ll). See "Performance" for what that exposed.
- **`JAI_BUILD=x64`** (default, what `check` builds): the x64 backend, the command line's defaults (bounds checks,
  stack traces), ~3-5 s. Its binaries are 5-8x slower than the optimized build.
- **`JAI_BUILD=optimized`** (`impl/jai/perf.env` sets it for `harness/run perf`): LLVM backend, **OPTIMIZED** (O2),
  no stack traces, **no bounds checks**, no debug info (binary 12 MB instead of 54; callgrind still shows function
  names, without file names). ~3.5 min, peak ~3.7 GB. VERY_OPTIMIZED (what this used to be, = the command line's `-o`)
  executes ~3.5% fewer instructions but its compile peaks at ~12.7 GB (it idles at 3.6 GB and spikes to 12 GB several
  times in LLVM's O3 pipeline); on the shared machine it was OOM-killed more often than not (cgroup `oom_kill`
  counter), so 2026-11 switched to OPTIMIZED. `build.sh` still retries a compile killed with exit 137 (OOM killer, or
  another agent's pkill) up to 3 times. Splitting into LLVM modules (`enable_split_modules`) builds 5x faster but the
  binary is 2.4x slower (no cross-module inlining), and stack traces cost another 2x, so neither is used. The full
  ratchet passes with the optimized binary too (`check --no-build` after a `JAI_BUILD=optimized` build), but keep
  `check` on x64: bounds checks turn silent memory bugs into loud failures.
- Both are cached in `bin/.cache/<mode>-<hash of build.sh, build.jai, modules/, src/, compiler version>/` (4 newest
  per mode); `bin/.stamp` names the installed one. Switching modes (perf, then check) is a copy. The optimized build
  compiles a snapshot of `src/` so edits during the compile can't end up under the wrong hash.
- Decision (2026-11): keep x64 for `check` and time the optimized build in `perf`.
- Profiling: `-time-passes` (time_passes.jai: CPU seconds per pass name, nested passes excluded, analyses charged to
  the pass that asked, plus the peak scratch memory of one run) gives the per-pass split to compare with LLVM's
  `opt -time-passes`; then `valgrind --tool=callgrind` (perf(1) has no hardware counters in this VM) on the optimized
  build, `--toggle-collect='<pass entry>*'` for one pass (e.g. `slp_run_impl*`, `instcombine_run*`), `--tree=caller`
  for call counts per caller. `MALLOC_PERTURB_=165 ./harness/run check --impl jai` (glibc fills freed memory) finds
  stale-pointer bugs (see "Performance").

## Speed of generated code (`perf --runtime`, L5)

`./harness/run perf --runtime --impl jai` (docs/testing.md) times the ::run programs our opt+llc build vs LLVM's.
First run, 2026-12-16 (commit 889214c2 + the harness change; 780 programs, all passing ::run; CPU ratio jai/LLVM,
geomean over programs that run >= 20 ms when built by LLVM; the ~215 shorter ones per group are ~1.00x startup):

| group | programs >= 20 ms | geomean | worst |
| --- | --- | --- | --- |
| `llc -O0` | 46 | **0.95x** | evalloop 1.44x, Shootout/sieve 1.40x, lpbench 1.18x |
| `llc -O2` (clang -O2 IR) | 45 | **1.55x** | mandel-2 3.77x, fp-convert 3.27x, BenchmarkGame/puzzle 3.24x, n-body 3.01x, flops-1 2.41x |
| `opt -O2` + `llc -O2` | 46 | **1.53x** | mandel-2 3.78x, puzzle 3.41x, fp-convert 3.33x, n-body 2.86x, flops-1 2.37x |

So -O0 code is on par; the -O2 backend leaves ~1.5x on the table, worst on FP-heavy loops (mandel, fp-convert,
n-body, flops, FloatMM): those are the first L5 targets. (Agents had reported huffbench 2.3x and TSVC
Recurrences-flt 3.5x at -O2 by hand; those programs aren't ::run tests in the corpus, so the report doesn't cover
them.) The runtime numbers don't depend on `JAI_BUILD`; `--no-build` is fine after any build.

### Hot programs (/root/jai_l5_hot, 2026-12-16)

Method: `llc -O2 -stop-after=finalize-isel` of ours vs LLVM's (with `%N` renumbered away), then the .s of the hot
loop, then timing both binaries interleaved (min of 5). Findings:
- **Shootout/sieve 1.33x: pure code alignment.** The hot loops were byte-identical; the jai binary differed only
  in `leaq main.flags+2(%rip), %r15` hoisted by MachineLICM into a callee-saved register (an extra push), which
  moved every loop by 32 bytes modulo 64. Padding the function with `.nops 32` swapped the two timings exactly.
  Root cause: `(add GlobalAddress, C)` was never folded into `GlobalAddress+C` (SelectionDAG::FoldSymbolOffset),
  so isel matched LEA64r instead of MOV32ri64 (cheap, rematerialized, not hoisted). Fixed by FoldSymbolOffset
  (/root/jai_l5_combine) plus the rest of "GA counts as a constant" (isConstantIntBuildVectorOrConstantInt:
  canonicalization in getNode, reassociateOps, the combiner's FoldConstantArithmetic, visitSUB Sym-Sym).
  Lesson: a 1.3x on identical inner loops is alignment; check `objdump` addresses mod 64 before porting anything.
- **Dhrystone/dry 1.3x -> 1.0x: store merging.** Proc0's loop stores `7,7` to Array1Glob[8..9] and `8,8` to
  Array2Glob[8][8..9]; llc merges each pair into one `movq` of a 64-bit constant (DAGCombiner::mergeConsecutiveStores),
  which needs the stores' chains parallelized first (findBetterNeighborChains / parallelizeChainedStores /
  FindBetterChain / GatherAllAliases / mayAlias with BaseIndexOffset). All ported in xl_combine_store.jai (constant
  stores only; see its header for what is not ported). X86's `useAA()` is false, so mayAlias needs no IR alias
  analysis: same base + offsets, different globals / frame objects, or relatively aligned MMO offsets.
- **matmul_f64_4x4 1.2-1.3x -> ~1.1x: load chains.** visitLOAD's FindBetterChain lets loads skip non-aliasing
  stores/loads; without it every load hung off the previous store and the scheduler kept the 4x4 loads in source
  order (spills). The isel order still differs from llc's (SHUFPD vs UNPCKLPD splats, scheduler order).
- **perlin 1.15x: vector lowering**, not fixed (reported to /root/jai_l5_combine; repro /tmp/jai_l5_hot/vsel.ll
  while it exists): v2i32 BUILD_VECTOR as two `shufps` instead of `punpckldq`, the v2i32->v2i64 mask widening
  `pshufd` placed after instead of before the compare, `shufps $68`/SHUFPD splats instead of `punpcklqdq`/UNPCKLPD,
  FP-domain andps/xorps where llc stays in the integer domain.
- **Shootout/random 1.05-1.08x -> 1.0x: visitSRL.** The i32 udiv by constant expands to a 64-bit multiply,
  `srl 32`, truncate, `srl 14`; llc folds srl(trunc(srl x, 32), 14) into one `shrq $46` (xl_visit_srl, with the
  srl-of-srl and known-zero folds).
- Still open (measured, owned by the combine work): no combineX86ShufflesRecursively (SHUFPD $0 splats where llc
  has UNPCKLPD/MOVHPD: matmul_f64_4x4, ffbench's fourn 1.15x, perlin); shift-amount narrowing / SimplifyDemandedBits
  (Regression/C/uint64_to_float 1.15-1.2x: shift amounts computed in i64 instead of i8). CoyoteBench/lpbench's
  1.15-1.5x rows are noise: identical .s files time 0.85-1.02 s run to run.
- Runtime differential check used for the DAG changes (all ::run pass too): random C (scripts/fuzz/gen_c.py
  `--rich`/`--kernels`, ~800 programs) through clang -O2 IR, both llc's, run and compare stdout; no mismatch (the
  only failures were existing "unsupported" errors).

### Code quality, swarm 2 (jai_codegen, 2026-12-23)

- **Measuring**: `/tmp`-style scripts: build both binaries from the test's IR, `valgrind --tool=callgrind
  --dump-instr=yes`, join per-instruction counts with `objdump -d` and diff the hottest ~60 instructions of LLVM's
  build against ours. Equal instruction counts mean the gap is scheduling, register allocation or alignment
  (lpbench, heapsort, flops-3/-8 have equal counts). Runtime fuzz for llc changes: gen_c.py `--rich`/`--kernels`
  and gen_vec.py through clang -O2 IR, both llc's, link, run, compare stdout; plus gen/fuzz_llc_vectors.py.
- **Target shuffle combining** (xl_shuffle_combine.jai, from X86ISelLowering.cpp combineX86ShufflesRecursively /
  combineX86ShuffleChain and their helpers; dispatched from xl_x86_perform_dag_combine for every target shuffle
  opcode). SSE2/SSE3 128-bit only; with SSSE3+/AVX it returns at once (PSHUFB, PALIGNR, BLENDI, INSERTPS and the
  SSE4.1 extension matches are not ported). It turns the `SHUFPD $0` splats of our lowering into UNPCKLPD and merges
  shuffle chains: ffbench 1.458G -> 1.326G instructions (LLVM 1.326G), matmul_f64_4x4 and fourn now have llc's
  shuffles. The file header lists the getFauxShuffleMask cases and DAG queries that are not ported or are
  conservative (MaskedVectorIsZero, isGuaranteedNotToBeUndefOrPoison).
- **SimplifyDemandedVectorElts** (xl_demanded_elts.jai: TargetLowering's generic cases, X86's target-node part with
  the target-shuffle tail, DAGCombiner's wrapper and CommitTargetLoweringOpt as `Xl_Tlo` / xl_commit_tlo; called from
  combineShuffle after the recursive combine and from a new visitEXTRACT_VECTOR_ELT that ports the visitor up to its
  demanded-elements step). `extract_elt (shufpd $1 x), 0` becomes UNPCKHPD and its store MOVHPD (ffbench, n-body now
  have llc's unpck/movhpd counts). The SimplifyDemandedBits / SimplifyMultipleUse* calls inside it are stubs
  (xl_sdb_stub, xl_smudve_stub) until those are ported.
- **SimplifyDemandedBits** (xl_demanded_bits.jai: TargetLowering::SimplifyDemandedBits with ShrinkDemandedConstant,
  ShrinkDemandedOp, X86 targetShrinkDemandedConstant and the CMOV target case; scalars of at most 64 bits on the u64
  `Sd_Known` of sd_known_bits.jai, vectors return no change) and **SimplifyMultipleUseDemandedBits /
  ...VectorElts** (xl_demanded_multi.jai: scalars plus the structural vector cases). DAGCombiner calls it at LLVM's
  positions in visitADD/MUL/UDIV/AND/XOR/SRL/TRUNCATE/SIGN_EXTEND_INREG and in new visitSHL (xl_visit_shifts.jai)
  / visitOR / visitSRA (SimplifyDemandedBits step only). Side ports it needed: LowerPARITY (CTPOP with one demanded
  bit becomes PARITY), PromoteIntRes_SIGN_EXTEND_INREG (sra (shl x, c), c on an illegal type: e2e
  2003-05-21-BitfieldHandling at -O0 failed without it).
- **visitXOR** (xl_combine.jai) now ports the scalar folds in LLVM's order (reassociation, disjoint OR, the `not`
  folds, abs, rotl) and **visitSELECT** (xl_visit_select.jai: simplifySelect, foldBoolSelectToLogic with getFreeze
  and a scalar isGuaranteedNotToBeUndefOrPoison, extractBooleanFlip, foldSelectOfConstants, the i1 sequence folds,
  UADDO). jai_isel measured foldBoolSelectToLogic as the biggest -O0 DAG-fallback difference (lua).
- **Later the same day**: SimplifySetCC's optimizeSetCCByHoistingAndByConstFromLogicalShift (X86 hasBitTest for
  scalars); X86 combineExtractVectorElt's constant fold, multi-use step and scalarizeExtEltFP (lane-0 FP math on
  scalars: `addsd` instead of `addpd`); visitFMUL's splat constants (`x * 2.0` -> `x + x` for vectors);
  X86ISD::BSR/BSF known bits (sd_known_bits.jai, with jai_isel's OK); X86 combineSub's `sub(C1, xor(X, C2))` and
  SBB folds and combineXorSubCTLZ (combineXor now stops before foldXor1SetCC until LegalizeOps, like LLVM).
  **visitCall's LibFunc lowering** (sd_libcalls.jai, hooked at the top of sdb_visit_call with jai_isel's OK):
  sqrt/sin/cos/.../ldexp/copysign calls whose call site doesn't write memory become DAG nodes (FSQRT -> sqrtsd);
  PartiallyInlineLibCalls leaves such a call in its fast path, so partialsums went from 2.5M sqrt calls to
  none: 982.97M -> 955.47M instructions (LLVM 955.47M).
- **visitOR / visitSRA** (xl_visit_logic.jai, xl_visit_shifts.jai): scalar visitOR with visitORLike,
  visitORCommutative and hoistLogicOpWithSameOpcodeHands (also called from visitXOR), visitSRA with
  visitShiftByConstant (also from visitSHL/visitSRL) and X86 combineShiftRightArithmetic: `(sra (shl x, 32), 29)`
  becomes `shl (sext_inreg x, i32), 3`, i.e. movslq + a scaled address (hash 12.754G -> 12.748G instructions, LLVM
  12.737G; the rest is a `cmp $1` + `lea` where LLVM has `dec` with the flags, scheduling/peephole).
- **visitAND / visitSRL** (xl_visit_and.jai, xl_visit_shifts.jai) replace the earlier partial visitors: visitAND's
  scalar folds in LLVM's order with **reduceLoadWidth** (also called from visitSRL/SRA/TRUNCATE: `and (load i32), 255`
  -> `movzbl (mem)`, `trunc (srl (load), 32)` -> a narrower load at +4), BackwardsPropagateMask (after type
  legalization), visitANDLike, combineShiftAnd1ToBitTest, unfoldExtremeBitClearingToShifts and foldMaskedMerge;
  visitSRL gets the shl/any_extend/ctlz/logic-of-shl/build_vector/add-nuw folds (`(srl (shl x, 8), 8)` -> `and`).
  Still missing for bit tests: X86 LowerAndToBT (`((x >> n) & 1) == 0` -> `bt`), see xl_lower_ops.jai's header.
- **Loads of constant memory** (sd_builder.jai sdb_visit_load, with jai_isel's OK): at -O1+ a load that AA says
  points to constant memory (`mloc_get` + `aa_mod_ref_mask` on `ms_codegen_aa()`) is chained to the entry node, gets
  MOInvariant and stays out of PendingLoads, like SelectionDAGBuilder::visitLoad. Without it, loads from `constant`
  tables were ordered before the next call and spilled across it (almabench planetpv).
- **Logic of setccs, extends, rotates** (xl_visit_and.jai, xl_visit_ext.jai, xl_visit_logic.jai): foldLogicOfSetCCs /
  foldAndOrOfSETCC (`(a==0)&(b==0)` -> `(a|b)==0`), visitSIGN_EXTEND / ZERO_EXTEND / ANY_EXTEND for scalars (ANY_EXTEND
  had no visitor before) with SimplifySelectCC and foldSextSetcc (`sext (setlt x, 0)` -> `sra x, 31`), and
  MatchRotate (`shl/srl/or` -> `rol`). Jai trap: `cast(u64)` of a negative s64 (a sign-extended constant) panics in
  the bounds-checked debug build; use `cast,no_check(u64)`. Also `cast(T) x & y` parses as `cast(T) (x & y)`:
  parenthesise the cast.
- **SimplifySetCC** (xl_simplify_setcc.jai) is now a scalar port of TargetLowering::SimplifySetCC plus visitSETCC /
  rebuildSetCC (the old xl_visit_setcc covered only the constant canonicalizations), with scalar isKnownNeverZero and
  isKnownToBeAPowerOfTwo. Not ported: buildUREMEqFold / buildSREMEqFold (`x % C == 0`), the shortened-load fold of
  `(and load, C) == 0`, vector setccs. **BT** (xl_lower_bt.jai, LowerAndToBT / getBT with jai_isel's OK) is hooked
  into emitFlagsForSetcc and LowerSELECT: `((x >> n) & 1) == 0` -> `bt; setae`. visitSELECT also got SimplifySelect,
  foldSelectOfBinops and combineSelectAsExtAnd.
- **Combiner visit order** (xl_combine.jai xl_dag_combine): it used to AssignTopologicalOrder and push in reverse
  (operands first), which is llc's `-combiner-topological-sorting=true`; LLVM 23.1.5's default (no target overrides
  useTopologicalSorting) pushes AllNodes in order and pops the newest node first. The order is observable (e.g.
  `(x % 3) == 0`: SimplifySetCC's buildUREMEqFold only fires when SETCC is visited before UREM); see
  knowledge/llvm/x86-selectiondag-integer-and-control.md. Fixing it changed no ratchet result.
- **visitADD / visitADDLike** (xl_visit_add.jai) in LLVM's order, with foldAddSubBoolOfMaskedVal,
  foldAddSubOfSignBit, MatchRotate(FromAdd), the no-common-bits add -> or disjoint, and the UADDO_CARRY folds of
  visitADDLikeCommutative (whose other folds stay in xl_combine_x86.jai).
- **visitBRCOND** (xl_simplify_setcc.jai: freeze folds, rebuildSetCC), **small visitors** (xl_visit_misc.jai:
  IMINMAX, ABS, ADDO/SUBO with willNotOverflowAdd/Sub, FP_ROUND, FP_EXTEND, FABS, FCOPYSIGN, FDIV's exact reciprocal,
  simplifyFPBinop) and **LowerUINT_TO_FP_i64** (xl_lower_uint_to_fp.jai, the vector punpckldq/subpd form instead of
  the scalar expansion). Measured over 51 O2 test-suite benchmarks (callgrind instructions vs llc, geomean):
  1.016 before this session's batches (origin/main 56e65e9d) -> 1.005 (Oscar 1.16 -> 1.00, richards 1.09 -> 1.01,
  whetstone 1.04 -> 1.00, partialsums -> 1.00). LowerUINT_TO_FP_i64 alone only took puzzle 1.287G -> 1.280G (llc
  1.155G; the rest is a v4i64 -> v4i32 truncate, see below). matmul_f64_4x4 1.07 and flops-2 1.05 were not register
  allocation but the BURR scheduler: both equal llc with the source scheduler (2026-12-24 section).
- **perf --runtime** (`opt -O2 | llc -O2`, 45 programs >= 20 ms, 22:00 UTC on a loaded machine, debug llc):
  geomean 1.053x -> 1.045x. matmul_f64_4x4 1.30 -> 1.14, flops-2 1.18 -> 1.03, ffbench 1.14 -> 1.03, partialsums
  1.10 -> 1.03, n-body 1.09 -> 1.03, flops-3 1.09 -> 1.00, evalloop 1.07 -> 1.01. The rows that got slower
  (lpbench 1.16 -> 1.35, heapsort 1.08 -> 1.24, hash 1.06 -> 1.20, ary3) execute the same number of instructions
  before and after (callgrind, base vs new llc): timing noise / code layout, as noted for lpbench above.
- **Remaining gaps in the measured programs are mostly outside the DAG combiner**: n-body (a `xorps` dependency
  break because sqrtsd's destination register differs from its source), flops-2 (a loop-carried `movapd` the
  coalescer leaves), matmul_f64_4x4 (spills: same instruction count otherwise), lpbench/heapsort (identical counts:
  schedule/layout). Reported to jai_machine / jai_isel.
- **Not yet**: visitShiftByConstant, SimplifySelectCC, vector SimplifyDemandedBits, combineTargetShuffle's
  per-opcode peepholes, combineExtractWithShuffle.
- **Pre-existing crash** (reported to jai_isel): x86_select_addr reads a garbage node index on some vector inputs
  (fuzz_llc_vectors seeds 9/44, gen_c --kernels 24/48, gen_vec 12), on origin/main too.

## Compile time of llc (L5.compile-time; /root/jai_l5_compile, 2026-12-16)

Tools: `llc -time-passes` (new: every machine pass by its `Mi_Pass` name, the IR passes as `cg:<PASS>`, the
SelectionDAG phases under LLVM's "Instruction Selection and Scheduling" timer names (`isel: DAG Combining 1`,
`isel: Type Legalization`, `isel: DAG Legalization`, `isel: Instruction Selection/Scheduling/Creation`; the rest
of `x86-isel` is the DAG builder and FunctionLoweringInfo), `(parse)` and `(asm-printer)`; opt got `(parse)` too).
Compare with `/opt/llvm-23.1.5/bin/llc -O2 -time-passes` (its user+system column). `JAI_RSS_TRACE=1` with
-time-passes shows which pass raised the peak RSS. `harness/run perf` now has `llc -O0` rows for
tests/perf/compile and `llc -O0/-O2 -mtriple=x86_64-unknown-linux-gnu` rows for every scaling shape (on LLVM's
output of the file's first @opt). Behaviour check used for every change: all ::run tests' .s files and the
-O0/-O2 .s of SPASS/lua/sqlite3 byte-identical to the previous build, with `JAI_TEMP_POISON=1` (scratch memory
released by a mark or sd_reset is overwritten with 0xA5).

What was slow, and the fix (all behaviour-neutral):
- **Memory grew with the module** (llc RSS 14x LLVM's on SPASS, 1.3-1.7 GB): `mi_llc_codegen` never released
  temp, and every block's SelectionDAG was dropped with `b.dag = .{}` (leaked; ~430K blocks leaked on lua).
  Now temp (ptemp and Basic's) is released after every function (module-level asm state is on the heap: A.sb,
  .Ltmp labels, symbol tables), and `sd_reset` (sdb_clear) keeps the DAG's arrays (count = 0, capacity kept;
  by reflection over Sel_Dag's `[..]` members, so new fields are covered), clears the hash tables keeping their
  memory unless much bigger than their contents, and keeps the `dag.strings` arena (CSE keys, shuffle masks)
  blocks. The DAG is carried to the next function (sdb_function_end / sdb_spare_dag). External symbol / EH label
  names outlive the DAG (MachineInstrs point at them): interned on the heap (sd_intern_symbol).
- **x86_reg_aliases** scanned all ~300 registers x regunit pairs per call: ~1/3 of every function's setup
  (ra_init_reserved, PEI, regallocfast, and now livevars / the coalescer). It returns a view of a table built once
  (don't grow the result). `x86_rc_contains` is a bitset lookup.
- The isel matcher's OpcodeOffset table was rebuilt for every block (it is global now, as LLVM computes it once).
- `tprint` and local `String_Builder`s zero-filled a 4 KB inline buffer per call (27% of llc -O0 was memset, from
  the asm printer): ir.jai overrides tprint (same storage) and `sb_init_fast` initializes a `= ---` builder.
- The SelectionDAG CSE / VT-list maps hash their u32-row keys word-at-a-time (symtab_str_hash) instead of FNV.
- RegAllocFast recomputed every register class's allocation order per function; it is cached while the reserved
  registers don't change (as RegisterClassInfo does).
- LegalizeDAG restarted its walk (new topological order + node list) after every change: quadratic in the block
  size. It now walks like SelectionDAG::Legalize (order once, backward sweeps, dead nodes deleted on the way):
  identical output on every test.

Before / after (optimized builds of the same base, origin/main 00d0a67e with the -O2 machine passes as of
13:00; lua / SPASS from tests/perf/compile after LLVM's opt -O2; instructions from cachegrind):

| | before | after | LLVM |
| --- | ---: | ---: | ---: |
| lua llc -O0 instructions | 6.63 G | 3.20 G | 1.66 G (FastISel); 2.74 G with -fast-isel=false |
| lua llc -O2 instructions | 13.78 G | 5.02 G | 4.91 G |
| SPASS llc -O0 CPU / RSS | 2.39 s / 1267 MB | 1.12 s / 136 MB | 0.71 s / 79 MB |
| SPASS llc -O2 CPU / RSS | 4.44 s / 1723 MB | 2.02 s / 165 MB | 3.36 s / 90 MB |
| lua llc -O2 CPU / RSS | 1.60 s / 655 MB | 0.77 s / 82 MB | 1.20 s / 65 MB |
| i128 block of 4000 ops, llc -O0 (x64 build) | 9.4 s / 786 MB | 3.9 s / 223 MB | 0.19 s |

Second round (same day), found with the new `llc` rows of the scaling shapes (`harness/run perf`: k = fitted
cost exponent; before the fixes diamonds k 3.45 and n8000 OOM-killed, switch -O0 k 1.61, globals -O2 k 1.62,
loops-many n8000 -O2 a segfault):
- Type legalization restarted with a new topological order after every operand legalization: a DAG of more
  than XL_TL_RESTART_LIMIT (1000) nodes now goes on along the same order (identical output below the limit, where
  all tests are; the diamonds shape's 8000-select block went from out-of-memory to linear). [2026-12-24: replaced
  by the faithful DAGTypeLegalizer worklist driver, see "jai_isel (swarm 2)".]
- Switch lowering: buildJumpTable's JTProbs / destination / Done lookups, HandlePHINodesInSuccessorBlocks'
  SuccsHandled, PHI incoming-value lookups (sd_phi_incoming_for_block indexes PHIs with > 32 operands), PHI
  elimination's per-PHI block set, RegAllocFast's mayLiveIn / traceCopies (lazy def walks, as LLVM's iterators):
  each was linear per case => quadratic in the number of cases.
- objc-arc-contract scanned every function by name, per function (42 s on 16000 functions in the x64 build).
- `mri_has_one_non_dbg_use` walked the whole use list (MachineCSE's copy propagation, LiveRangeShrink: quadratic
  on a vreg with thousands of uses); LiveRangeShrink reset a whole-function order map per block; MachineCSE's PRE
  map was scanned linearly (jai_l5_ssa fixed MachineSink's successor sort, jai_l5_postra block placement / tail
  duplication scans).
- Stack: main raises RLIMIT_STACK to 120 MB (SCEV's exit-limit recursion over 2000 sequential loops overflowed
  8 MB in llc's LSR; LLVM's own llc overflows at 8000).
- Isel releases each block's ptemp scratch; llc streams the .s per function (no whole-file builder + copy).

**Final comparison (19:10 UTC, origin/main with all L5 passes; full report: reports/compile-time-jai-vs-llvm.md,
tables from `impl/jai/gen/perf_report.py`)** — CPU jai/LLVM, geomean over tests/perf/compile (instructions, RSS):

| | cpu | instr | rss |
| --- | ---: | ---: | ---: |
| opt (parse + print) | 0.69x | 0.80x | 1.12x |
| opt -O2 | 1.33x | 1.65x (1.63x after the follow-up below) | 1.65x |
| llc -O0 | 1.48x | 1.91x | 1.22x |
| llc -O2 (LLVM's full -O2 machine pipeline incl. greedy) | 0.94x | 1.34x | 1.55x |
| full pipeline opt -O2 + llc -O2 | 1.16x | | 1.63x |

All 136 perf rows: cpu 0.83x, instr 1.09x, rss 0.93x; every llc scaling exponent within ~0.2 of LLVM's.
Start of the day (perf of 9a59b2bb, llc -O2 then still the -O0 machine pipeline): llc -O2 cpu 0.95x but RSS
10.98x (SPASS 14.4x), oggenc not compilable.

opt -O2 follow-up (/root/jai_compile2, 20:30): `matchAccessTags` cached per tag pair (`tbaa_aliases`: tags and
TBAA type nodes are uniqued, immutable, never reused within the one module of a process; the generic-tag variant
creates metadata and is not cached), `ap_set_bits` / `ap_clear_bits_range` word at a time, SimplifyCFG's
SafeToMergeTerminators without temp arrays. opt -O2 instructions -1.1% geomean (lua -1.5%, sqlite3 -2.0%),
jai/LLVM 1.65x -> 1.63x; output identical. What remains is flat (no self cost above 2.5%): see
reports/compile-time-jai-vs-llvm.md "Where the remaining time goes". Profiling recipe that worked:
`callgrind --toggle-collect='gvn_run*' --toggle-collect='simplifycfg_run*'` for a pass family, `--tree=calling`
and a callee table per function (Ir / calls = cost per call finds the outliers, e.g. 840 instructions per
`cr_to_known_bits`, 1700 per uncached `tbaa_match_access_tags`).

Remaining / next:
- llc -O0 is ~1.9x LLVM's instructions because LLVM's -O0 uses FastISel (not ported: -O0 output is
  `-fast-isel=false`'s); against LLVM's SelectionDAG at -O0 we are at ~1.15x.
- ~~Type legalization is still quadratic~~ (fixed 2026-12-24: xl_legalize_types is now DAGTypeLegalizer's
  worklist, see "jai_isel (swarm 2)"). The BURR scheduler's isel_is_reachable allocates and
  scans an N-sized `seen` array per query (0.76 s there); LLVM uses ScheduleDAGTopologicalSort (bounded DFS, reused
  BitVector).
- Per-block costs left in isel: sd_get_leaf builds its CSE key twice, single-VT lists go through the VT-list hash.
- Per-function: mf_reset frees and regrows every MachineFunction array.

## Compile time / llc speed (2026-12-17 swarm)

### Machine IR core, containers, parser, asm printer (jai_speed_mcore)

Measured by callgrind on lua/sqlite3 (LLVM's opt -O2 output). Every change was checked byte-identical on the
.s files of SPASS/lua/oggenc/sqlite3 (-O2, -O0 -fast-isel=false) and on jai opt -O2 output.
- `array_grow_for_add` (3.4% self) was ~45 instructions of overhead per growth, because Basic.array_reserve's inlined
  assert gave it a 4 KB String_Builder frame. The heap path is now `array_grow_heap` (out of line, no assert).
  ir.jai also overrides `array_reserve`, `array_resize` and `array_copy` for `[..]` (same capacities) for the same
  reason. A Basic procedure with an `assert` inlined into a hot caller costs that caller the frame plus its saves,
  so check the disassembly for `sub $0x10..,%rsp`.
- `mf_reset` keeps the function-sized mfn tables (count = 0). Growing operands (80-byte rows) and instrs again from
  8 rows, with a realloc copy per doubling, was ~1.5%. The rows' small arrays (succs/preds/live_ins/succ_probs,
  mem_ops, hints) live in `mf_arena`, which mf_reset empties, instead of a malloc and a free per row.
- `Mach_Operand` reordered to 72 bytes. `mi_add_operand`: the shift/tie renumbering is out of line, and the
  "extend the last operand array" path no longer zero-fills a row it overwrites. `mri_list_ends` is inline.
- Basic `append(*String_Builder, ...)` is overridden in ir.jai with an inline fast path (copy into the current
  buffer). The asm printer's hot `tprint`s (block labels, spill comments, symbol+offset, directives, imm and
  scale) now use `fmt_int_to` / `int_to_tstr` / `str_join` (ptemp, the same lifetime as tprint's storage in llc).
  print_to_builder costs ~600 instructions per call.
- `symtab_str_hash` (SelectionDAG CSE keys, symbol tables): the byte loop over the tail is replaced by two
  overlapping loads. The hash values are identical.
- Hash_Table: new entry arrays are zeroed with one memset instead of running Entry's initializer per slot.
- Lexer: character classes come from a 256-entry table (lex_identifier, lex_read_var_name).
Result (instructions): lua -O2 6.486G -> 6.225G (-4.0%), -O0 3.168G -> 2.877G (-9.2%); sqlite3 -O2 -3.6%,
-O0 -9.2%.
- Round 2: **4 KB stack frames from inlined failure paths.** Basic's / String's `assert` is a macro whose failure
  path (assert_helper -> tprint, a 4 KB String_Builder) is inlined; so are `fatal` and `tprint`. Any procedure that
  inlines one (String's `slice`, `begins_with`, Basic's `array_view`, `array_insert_at`, `*_remove_by_index`,
  `alloc_string`, Hash_Table's `table_add`, ...) gets a 4 KB+ frame and saves every callee-saved register: lex paid
  ~50 instructions per token, begins_with ~45 per call. ir.jai now overrides these with its own assert (failure
  path out of line), `fatal` / `tprint` / `array_grow_*` are declared `no_inline`, Hash_Table uses `table_assert`.
  This cut the optimized llc's procedures with a >= 4 KB frame from 1197 to ~440. To find more:
  list them with `objdump -d bin/llc` (functions with `sub $0x1xxx,%rsp`), then check which inlined callee brought
  the frame in.
  Trap: making array_grow_for_add small enough to be inlined (a fast path in front of no_inline slow paths) made
  LLVM inline it into every array_add site. Callers like xl_cmb_index and sd_all_nodes were then no longer inlined
  into theirs: +1.6% overall. Keep growth paths `no_inline`.
  lua -O2 6.163G (-5.0% from the start of the day), -O0 2.836G (-10.5%); sqlite3 -O2 -4.4%, -O0 -10.5%.
- Round 3: asm_emit_mc_inst reads the instruction text from the builder's inline buffer (`sb_view`, no
  builder_to_string copy); asm_line counts columns only when comments follow; "%reg" texts are cached per
  register; lex_identifier scans in two passes (keyword chars, then label chars). Also: an `assert` with message
  arguments builds its `..Any` array on every call, before the test, so keep message arguments off hot asserts
  (slice / array_view now have none). lua -O2 6.134G (-5.4%), -O0 2.796G (-11.7%); sqlite3 -O2 -4.8%, -O0 -11.7%. The parser (5% of lua -O2) is already below LLVM's LLParser (476M vs 329M), and the asm printer is at
par (LLVM emitFunctionBody 176M).

### FastISel (jai_speed_o0)

- llc -O0 now selects with FastISel like LLVM (`fi_core.jai` FastISel.cpp, `fi_x86.jai` X86FastISel.cpp,
  `fi_driver.jai` SelectAllBasicBlocks' FastISel path, `cgt_x86_fast_isel.jai` generated from X86GenFastISel.inc
  by `gen/gen_x86_fast_isel.py`). `-fast-isel=false` keeps the old SelectionDAG-only path byte-identically.
  `-jai-fast-isel-stats` prints FastISel's statistics; on lua and sqlite3 every count equals `llc -O0 -stats`
  (lua: 37214 selected, 521 DAG blocks, 8269 fast blocks, 99 argument fallbacks), so the fallback points are LLVM's.
- Hooks into sdag files: `Sd_Fli.fast_isel` (getValueImpl of a not-yet-selected instruction creates its vreg;
  SelectionDAG LowerArguments exports every used argument), `isel_finish_basic_block` / `isel_function_end`
  factored out of isel_select_all_basic_blocks; the stack protector uses the IR check under FastISel.
- Not ported (falls back to the SelectionDAG exactly where these would have been handled, so output differs there):
  inline asm with an empty constraint string, stackprotector / dbg_declare / SSE cvtt / crc32 intrinsics,
  AVX-512 SSE selects (fatal), x87 rounding of call results (fatal; not reachable on SysV x86-64).
- Remaining -O0 .s differences against LLVM are in SelectionDAG-selected parts (e.g. `select i1` becomes a CMOV
  instead of and/or, constant-pool section grouping, PHI-copy order of switch blocks), not FastISel.

### Post-RA passes (jai_speed_postra)

Measured by callgrind on lua -O2 (LLVM's opt -O2 output); post-RA region (pr_run_pass inclusive) 763M -> 543M.
- ReachingDefs (`pr_rda`, pr_break_false_deps.jai) is computed once per function by x86-execution-domain-fix and
  reused by break-false-deps (like LLVM, whose EDF preserves all analyses; knowledge/llvm/compile-time.md). The rows
  are dense per (block, unit) heap buffers reused across functions (incoming defs with RDA_DEFAULT = none, out regs);
  a block's own defs are one shared list, sorted by (unit, def) only when a query first touches the block (few
  blocks are ever queried). The per-unit loops use local pointers (the Jai LLVM backend reloads `r.x.data` per
  iteration otherwise). rda_compute 226M -> 45M self (LLVM ReachingDefInfo::run 89M).
- MachineCopyPropagation's tracker cleared all 221 units (104-byte rows) twice per block (45M); it now keeps the
  list of units made present and clears only those.
- CFIInstrInserter: the CSR saved/restored sets are two u64 words instead of 128 bools (29M -> ~3M).
- What is left in the post-RA region is mostly shared helpers: mbfi/mdt/mloop recomputation (irpasses caches them),
  mi_add_operand / mc_insert_branch building (mcore), LiveRegUnits stepping (lru_*, FixupBW, ~50M vs LLVM's whole
  FixupBW 36M; irpasses). The passes themselves are at LLVM's level: MCP ~90M vs 98M, BranchFolder 114M vs 105M,
  ExecutionDomainFix ~20M vs 20M.

### Register allocation pipeline: scheduler, LV, LIS, coalescer, greedy, two-address (jai_speed_ra)

Callgrind on lua -O2, base 2a4b6d1f: msched 474M -> 190M (LLVM 194M), LiveVariables 218M -> 173M (LLVM 191M),
LIS 150M -> 106M (LLVM 93M), coalescer 182M -> 167M (LLVM 124M), greedy 352M -> 308M (LLVM 261M), two-address
58M -> 52M (LLVM 38M), virtregrewriter 70M -> 50M (LLVM 37M). Whole llc: lua -O2 -7.3%, sqlite3 -O2 -5.7%.
- rp_get_pset_limit was 2.2%: the per-function cache recomputed every limit (2300 instructions each). The pressure
  limits and allocatable-register counts are now cached until lis.reserved changes, as RegisterClassInfo does.
- Per-call loops over all 135 register classes (isInAllocatableClass) and string prefix matching per opcode
  (isHighLatencyDef: 52M in the scheduler's latency computation) are now tables.
- ScheduleDAGInstrs: dense per-unit and per-vreg lists cleared through touched lists, instead of temp arrays grown
  per region and Tables. SUnit edge arrays are reused, the MISUnitMap is dense, LiveRegSet is a sparse set.
- InterferenceCache: lrm_tag_gen skips the per-unit tag check when no union changed. UsableRegs is a bit vector.
  UsedPhysRegMask skips masks already applied. LIS intervals and unit ranges come from free lists.
- Left: greedy +47M (InterferenceCache update 56M vs 37M, spread), coalescer +43M (spread over joinCopy;
  no single hot loop), two-address/vrm about +14M each. Array growth sites from mcore's list are still open:
  lv_run_on_instr, handle_phys_reg_def, lis_reg_nodbg_operands, jv_erase_instrs scratch arrays.

### Machine passes and core, round 2 (jai_machine, 2026-12-23)

Callgrind, optimized builds, base = the jai_speed_ra build (6378f8e8 + RA batch), new = 6486d2a2 (which also has
jai_isel's SelectionDAG/FastISel commits): llc -O2 lua 4.562G -> 4.410G, sqlite3 12.363G -> 11.523G (LLVM 4.888G /
11.883G). Self-cost deltas of this batch (sqlite3 / lua):
- RegisterCoalescer updateRegDefsUses: the SrcReg == DstReg "Visited" set was a linear-scanned temp array (quadratic
  on long use lists); a generation stamp per instruction: 335M -> 86M / ~0. copyCoalesceWorkList 989M -> 596M on
  sqlite3 (LLVM 555M).
- LiveRange segment insert/erase move the tail with memmove instead of an element loop: createDeadDef / addSegment /
  extendSegmentEndTo -177M / -4M.
- array_grow_for_add: 83% of growths are the first growth of a fresh temp array (where LLVM's SmallVector uses its
  inline storage); that case is now leaf code, the rest is array_grow_for_add_slow (still no_inline, see the trap
  above): -184M / -82M.
- InterferenceCache entries keep LLVM's RegUnitInfo rows (union / fixed range pointers, iterators, tags) and one
  BlockInterference row per block; moveToBlock's hit path is a tag compare: 424M -> ~330M / 56M -> ~43M. Entry::update
  itself is now 279M against LLVM's 298M.
- getReservedRegs: the four sets by (hasFP, hasBasePointer) are computed once and copied (~17K instructions x ~11
  passes per function before): -7M / -5M. addPristines ORs eight units at a time: -21M / -9M.
- Lexer: tokens written in place, whitespace with a local position: only -2%. Calling the sub-lexers no_inline (to
  shrink lex's 328-byte frame and six register saves per token) measured +1M on sqlite3, so they stay inlined.
- Round 3 (sqlite3 -O2 11.523G -> 11.362G, lua -0.2%): InlineSpiller::eliminateRedundantSpills iterates
  use_nodbg_bundles like LLVM (skip the following operands of the same instruction) instead of de-duplicating
  against every earlier user (quadratic: 14.5M compares on sqlite3): -72M. SpillPlacement: prepare() no longer
  zero-fills the bundle row a second time after array_resize, and the ActiveNodes / LiveBundles scans (scan, finish,
  getBundles, any, count) skip eight zero entries per load like BitVector's set_bits(): -54M. Node::update inlined
  into iterate (as in LLVM): -36M.
- Round 4: ir.jai's array_insert_at / array_ordered_remove_by_index move the tail with memmove beyond 4 elements
  (the element loop was 9 instructions per element). LiveIntervalUnion inserts / extracts are flat arrays (LLVM: an
  IntervalMap B+-tree), so this is where it showed: liu_insert -34M, lrm_unassign -10M on sqlite3.
- Left in this area, none with a single hot loop: greedy on sqlite3 ~1.45G vs LLVM 1.41G (spill weights 61M vs 51M,
  the rest spread), LiveIntervals 302M vs 278M, two-address and VirtRegRewriter ~45M vs ~38M on lua,
  mi_add_operand (~130 instructions per call; a 72-byte operand row copied with rep movsq, LLVM's is 32 bytes).
- No measurable change: shared call regmasks (mf_add_reg_mask returns the entry of an equal mask, as LLVM's calls
  share static mask arrays; BranchFolder's isIdenticalTo cost is elsewhere), mi_add_operand's tie-renumbering skip.
- Post-RA passes are called no_inline from pr_run_pass, so profiles attribute them (they were 109M / 249M of
  "pr_run_pass self"): MachineCopyPropagation is the largest (64M / 137M).
- Where it stands (sqlite3 / lua, jai vs LLVM): greedy 1.655G vs 1.413G / 284M vs 257M, LIS 302M vs 278M / 104M vs
  93M, LiveVariables 363M vs 390M / 158M vs 191M, BranchFolder 303M vs 309M, parser 566M vs 951M, asm printer 162M
  vs 392M.
- Profiling without line tables: `valgrind --tool=callgrind --dump-instr=yes --dump-line=no` (optionally
  `--toggle-collect='ga_*'`), then join the per-address costs of one procedure with `objdump -d`; shows which loop
  or copy is hot.

### IR codegen passes, SSA machine passes, CFG analyses (jai_speed_irpasses)

Instruction counts by callgrind, lua -O2: 6.486G -> 6.120G with the three commits (sqlite3 16.71G -> 15.87G).
Every change was checked byte-identical on SPASS/lua/oggenc/sqlite3 (-O2, -O0 -fast-isel=false, also with
JAI_TEMP_POISON=1) and on jai opt -O2 output.
- Machine CFG analyses were recomputed by every pass that asks (MDT ~20x/function, MLI ~14x, MBFI ~6x vs
  LLVM's 10/4/5). mdt/mpdt/mloop/mbfi_compute now reuse the last result unless `mca_before_pass` (mc_loops.jai,
  called from mi_run_machine_pass) marks one of LLVM's recompute points (taken from `llc -O2
  -debug-pass=Structure`), or the CFG snapshot changed (layout, succs, probs, preds, IR blocks). mbfi_set_block_freq
  drops the MBFI. A pass that changed the CFG still gets a recomputation. Use mca_scope_begin/end around
  several requests in a row so one snapshot serves them all. To force a recomputation, call mca_invalidate(.X).
- Hash tables replaced by dense arrays: BFI's BlockNode map, MBFI output (Bfi.dense), SemiNCA NodeInfos (by
  block number), MachineLoopInfo's BBMap (Loop_Info.loop_of_dense) and BPI's scc_iterator numbers. Per-call
  visited sets in CGP (optimizeMemoryInst, optimizeLoadExt, FindAllMemoryUses) and IVUsers use pooled Vstamp_Sets.
- clz64/ctz64 (apint.jai) are bsr/bsf. The software version made ScaledNumber compares ~110 instructions.
- Left (vs LLVM, lua -O2): LSR 253M vs 150M and CGP 168M vs 100M are spread over SCEV/IR infrastructure. Per-node
  heap arrays are in Tables of [..] (users, dispositions), 128-bit APInt division loops bit by bit, and many hot
  procedures have >= 4 KB frames from inlined assert/tprint (check with objdump, see mcore's note above).
  IR DomTree construction is ~2.5x LLVM per tree.

### opt -O2 middle end (jai_ir, 2026-12-23)

Callgrind, opt -O2 lua (tests/perf/compile/lua.ll): jai 7.76G vs LLVM 4.52G instructions. The gap is spread
evenly: nearly every pass is 2.0-2.8x LLVM (InstCombine 1757M/738M, GVN 733/388, SimplifyCFG 466/164, EarlyCSE
294/133, DSE 228/100, LICM 216/94, CVP 215/92, InferAlignment 85/38) while call counts match LLVM's. Per call, the
shared analyses are 2.5-3x LLVM (computeKnownBits 2.6x in InferAlignment, isImpliedCondition 2.6x,
isKnownNonZero 2.6x). There is no single hot spot left; what was found and fixed:
- Dominator trees: same number of constructions as LLVM (7893 vs 7906 incl. the verifier's) but 3.2x per tree
  (139M vs 44M). The SemiNCA state is pooled (snca_acquire/release; claimed NodeInfo slots recorded and cleared
  exactly), with inline fast paths for snca_info / dt_map_set.
- ScalarEvolution maps keyed by SCEV id that are never iterated (ranges, HasRec, constant multiples, wrap-tried,
  dispositions, SCEVUsers) are `Scev_Map`s: vectors indexed by id with a presence flag. Maps that scev_print or
  forgetting iterates stay Tables.
- `iiq_metadata` / `inst_md` take a fixed kind name at compile time (md_fixed); the name lookup per call was 31M.
- `type_is_sized` caches sized structs (TYF_SIZED, LLVM's SCDB_IsSized; set_struct_body clears it).
- 128-bit APInt division is word-wise (udivrem128: Hacker's Delight divlu), checked against the shift-subtract
  loop on 5M random pairs.
- Trap: a pass that stores a tprint/tconcat string in the IR (a global's section, a name) works until some
  unrelated change moves temp allocations; sancov's section names did this (tracing-comdat.ll). intern_str them.
- Effect (callgrind on x64 builds, the only ones that survived the OOM kills; opt -O2 lua): 64.50G -> 63.21G
  (-2.0%) for 3aa59269: dominator trees -14%, known bits -27%, SCEV getRangeRef -22%, CVP -10%, type_is_sized gone.
- Optimized build of 348cd568 (callgrind, opt -O2 lua): 7.76G -> 7.27G since 6378f8e8 (with the other agents'
  shared changes such as the array-growth fast path): CVP -19%, dominator trees -21%, IndVars -14%, JumpThreading
  -11%, InstCombine/GVN/SimplifyCFG/EarlyCSE -6%. After the later batches (7a9e098c): 7.22G, 1.59x LLVM
  (`harness/run perf --instr`; opt -O2 geomean over the 4 programs 1.52x instructions, 1.24x CPU).
- Next idea not taken (risk): APInt is 32 bytes (bits, v, w slice) vs LLVM's 16, so Known_Bits and Const_Range are
  64 bytes and get copied through memory on every known-bits/range call. Overlaying v with w.data would make it 24
  bytes, but every `.v` read of a possibly wide APInt (500+ `.v` sites in src/) and every `free(x.w.data)` must be
  checked first (demanded_bits.jai already guards its free).
- Measuring was blocked most of the day: optimized (~6 GB) and even x64 (~3 GB) Jai compiles were OOM-killed
  whenever goose compiles filled the shared cgroup. Byte-identity checks work with x64 builds (slower, bounds
  checked); build from a frozen `git archive` copy so the worktree can change meanwhile.

## Layout of the code

- `src/opt.jai` `#load`s the shared core: `ir.jai` (tables, use lists, RAUW, interning), `apfloat.jai` (bignum,
  APFloat decimal printing/parsing, IEEE arithmetic/compare/conversions), `apint.jai`, `datalayout.jai`,
  `lexer.jai`, `parser.jai`, `printer.jai`, `intrinsics.jai` (intrinsic IDs, signature matching, mangling,
  declarations), `autoupgrade.jai` (AutoUpgrade.cpp + a small constant-folding IRBuilder), `constfold.jai`
  (ConstantFold.cpp), `debuginfo.jai` (DI* nodes, debug records, StripDebugInfo). opt.jai's `main` also runs
  `llc_main` / `llvm_link_main` when the binary is called as llc / llvm-link.
- Generated tables (do not edit, rerun the script):
  - `gen_attrs.jai` (`gen/gen_attrs.py`: attribute kinds in TableGen order from Attributes.td),
  - `gen_cc.jai` (`gen/gen_cc.py`: calling conventions),
  - `gen_iit.jai` (`gen/gen_iit.py`: every intrinsic of Intrinsics.td + IntrinsicsX86.td with its decoded
    IITDescriptor list, in IntrinsicNameTable order; the script contains a small lazy TableGen evaluator, see
    its docstring),
  - `gen_intrinsics.jai` (`gen/gen_intrinsics.py`: the attributes the oracle prints for every intrinsic
    declaration in `opt -S` of any file in `tests/`, keyed by the names gen_iit.py evaluates; a return
    `range(iN ...)` is stored as `range(i@ ...)` and gets the return width at run time). An intrinsic that isn't
    in that table fails loudly when a declaration is created: add a test that uses it and rerun the script.
    (A faithful replacement: compute the attributes from IntrProperties like IntrinsicEmitter, or read
    `/persistent/llvm-rewrite/min-tblgen/IntrinsicImpl.inc` that impl/goose's `tools/build_min_tblgen.sh` builds.)
  - `gen_dwarf.jai` (`gen/gen_dwarf.py`: DW_TAG/ATE/LANG/LNAME/VIRTUALITY/CC/OP/MACINFO name tables from
    Dwarf.def, DIFlag/DISPFlag tables in DebugInfoFlags.def order, which is DINode::splitFlags' print order).

## Parser/printer: what is ported and where (L0.print-imported COMPLETE)

- End of module (parser.jai `validate_end_of_module`, LLParser::validateEndOfModule order): forward-referenced
  intrinsics are auto-declared in *name order* (ForwardRefVals is a std::map), per use, with mangling
  (`@llvm.smin(` -> `@llvm.smin.i32`) or via UpgradeIntrinsicFunction for invalid signatures; then metadata
  resolution, debug-record locations, DISubprogram::cleanupRetainedNodes, UpgradeTBAANode, UpgradeCallsToIntrinsic
  for every function (functions appended meanwhile are visited), UpgradeDebugInfo, UpgradeModuleFlags.
- `metadata !N` operands: the parser makes one MD_VALUE per placeholder; `merge_metadata_as_values` (end of
  metadata resolution) merges those naming the same final node into the first, with all uses re-added in parse
  order, so a MetadataAsValue is unique per metadata like LLVM's (jai_misc_tail, 2026-12: found by
  `-attributor-print-dep`, which showed one position per reference; `md_as_value(final)` now finds it too).
- AutoUpgrade: the generic upgradeIntrinsicFunction1 cases, remangling, named/packed struct returns, and the call
  rewrites for lifetime/memcpy/memset/masked.*/objectsize/ctlz/cttz/annotations/coro.end/convert.*/dbg.*.
  x86 (`autoupgrade_x86.jai`): shouldUpgradeX86Intrinsic, upgradeX86IntrinsicFunction (old-signature
  declarations: rdtscp, ptest, 8-bit immediates, masked fp compares, vpdp*, bf16, xop) with their NewFn call
  rewrites, and all of upgradeX86IntrinsicCall with its helpers, in LLVM's if/else order. Checked: every
  llvm/test/CodeGen/X86/*-upgrade.ll (41 files) prints identically with `opt -S`. The intrinsics the upgrades create
  need entries in gen_intrinsics.jai: tests/roundtrip/intrinsics/x86-upgrade-targets.ll declares the ones no other
  test declares (an upgrade that creates another unknown one fails loudly with the generator hint). C++ argument
  evaluation order (e.g. `CreateAnd(CreateBitCast(a), CreateBitCast(b))`) turned out left to right in the oracle
  binary (avx512dqvl-intrinsics-upgrade.ll mask.and.ps etc. match); the port creates instructions in that order. Other targets' intrinsics are unknown names.
- Debug info: every specialized node kind of LLParser (debuginfo.jai `DI_Kind`, incl. DIEnumerator, DIGenericSubrange,
  DIModule, DIMacro(File), DICommonBlock, DIObjCProperty, DIStringType, DISubrangeType, DIFixedPointType,
  GenericDINode) with the verifier's visit for each; checked against llvm/test/Assembler/{DICommonBlock,DIEnumerator,
  DIMacroFile,dimodule,diobjcproperty,generic-debug-node,debug-info}.ll. DIEnumerator/DIFixedPointType values wider
  than 64 bits (DIEnumeratorBig.ll) fail loudly. A `!dbg` attachment that is not a DILocation is LLParser's
  "invalid !dbg metadata" error. Operands are kept in LLVM's operand order (it decides `!N` numbering), ints
  in a per-kind layout documented next to `parse_di_node`. DICompositeType with an identifier goes through
  buildODRType (opt enables the DITypeMap, so such nodes are distinct and merged by identifier).
  UpgradeDebugInfo strips debug info without "Debug Info Version" 3; with version 3 it runs the verifier
  (verifier.jai) and strips broken debug info with LLVM's warning ("Verifier" below).
- `uselistorder` directives reorder use lists at parse time (stable sort by index).

## Debug records and metadata uses (for passes)

- `Inst_Row.records` chains the debug records before an instruction; `erase_inst` moves them to the next
  instruction like DbgMarker::removeMarker (erasing a terminator with records is fatal).
- ValueAsMetadata does not create uses. The parser updates it when a forward-reference placeholder is resolved
  (`md_value_rauw`), but `replace_all_uses_with` does not (LLVM's ValueAsMetadata::handleRAUW): a pass that
  RAUWs values referenced by `#dbg_value` must call md_value_rauw too (or ir.jai should do it).

## Verifier (L1.verifier: 224/229 ::error, Verifier dir 395/408; DESIGN.md "Verifier")

- Files: verifier.jai (state, diagnostics, the verifier's ModuleSlotTracker `vst`, drivers, globals, functions,
  blocks, non-call instructions, EH pads, dominance), verifier_md.jai (generic metadata, DI nodes, debug records,
  module flags, instruction/function attachments, TBAAVerifier), verifier_calls.jai (calls, attributes, musttail,
  inline asm), verifier_intrinsics.jai (visitIntrinsicCall, VP / constrained FP, statepoints, isSignatureValid with
  LLVM's messages, the convergence verifier). knowledge/llvm/verifier.md has the facts the messages depend on.
- opt runs it like LLVM: in UpgradeDebugInfo (debug info not an error; broken IR is `LLVM ERROR: Broken module
  found, compilation aborted!` and exit 134, broken debug info is stripped with `warning: ignoring invalid debug
  info in <file>`), on the input unless `-disable-verify` (`opt: <file>: error: input module is broken!`, exit 1),
  at the end of the pipeline (VerifierPass), for `verify` / `function(verify)` / `require<verify>`, and after every
  pass with `-verify-each` (we print the pipeline name of the pass where LLVM prints its class name).
- `vcheck` / `vcheck_di` are `#expand` macros whose message and values are `Code`: they are evaluated only when the
  check fails, like the C++ macro's Twine (eager evaluation formatted attribute strings for every call and indexed
  out of range in the phi checks). Trap: an argument with a `,,` named-argument call (`builder_to_string(*s,,
  allocator = temp)`) does not survive the `#insert`: compute it into a variable first.
- Printing goes through printer.jai with `vst_lazy()` hooks at every slot lookup (a no-op outside the verifier):
  module slots and *all* metadata at the first lookup, a function's local slots at the first lookup after an
  instruction of it was printed. The printer state is reset after each run (`vst_end`).
- Representation gaps the port works around: jai doesn't keep `dso_local` for implicitly dso_local values (that
  check is left out; it can't fire in LLVM either); FuncletPadInst keeps the parent pad last (inline_function.jai's
  `eh_parent_pad` reads operand 0, which is wrong for catchpad/cleanuppad); `set_metadata` now removes every
  attachment of the kind (LLVM's MDAttachments::set), which StripDebugInfo needs for a function with two `!dbg`.
- Not ported (unreachable here): checks of DI node kinds our parser rejects (DIEnumerator, DIGenericSubrange,
  DIStringType, DISubrangeType, DIFixedPointType, DIModule, DIMacro*, DICommonBlock, DIObjCProperty, GenericDINode),
  VerifierAMDGPU.cpp, target intrinsics outside our tables (aarch64/arm/nvvm/wasm cases), the
  `-verify-noalias-scope-decl-dom` dominance check (off by default; fails silently), "in another module" checks (one
  module per process).
- Sweeps (every round-tripping file, 10803): `--passes verify --analysis` (stderr compared), `--passes verify`
  (IR) and `--passes 'function(verify)' --analysis`: all identical (the 3 earlier differences were StripDebugInfo
  counting dropped debug records as a change, which printed a spurious "invalid version" warning; fixed).
- Remaining Verifier test failures: DIGenericSubrange (2) and DIEnumerator (4 files) are parser gaps, 3 need x86
  auto-upgrades (`llvm.x86.sse2.pshuf*`) that fail loudly.
- Cost (x64 build, sqlite3.ll, `-disable-output`): parse 0.74 s, input + output verification +0.34 s (LLVM's whole
  run 0.73 s). Caches that keep it there: per-run module flag and md-kind lookups, intrinsic ids per function
  (`vf.iid_cache`), access tags whose TBAA walk passed (`vf.tbaa_ok`), call-site (attribute list, function type)
  pairs that passed verifyFunctionAttrs (`vf.attrs_ok`), one scan of an instruction's attachments
  (`vf_visit_instruction_metadata`), the DominatorTree built on first use.

## Pass infrastructure status (see DESIGN.md §9-10)

- Passes: dce, adce (+ `-adce-remove-loops`, `-adce-remove-control-flow`), bdce, break-crit-edges; printers
  print<domtree>, print<postdomtree>, print<demanded-bits>; require<>/invalidate<> for domtree, postdomtree,
  demanded-bits. L1.analysis.domtree is COMPLETE. L1.dce: all checks that only need dce/adce/bdce pass; the rest need
  simplifycfg, sroa, gvn, licm (loop-mssa), instcombine, debugify, redundant-dbg-inst-elim, debug-info metadata,
  `--preserve-ll-uselistorder` printing or `--enable-knowledge-retention` (AssumeBundleBuilder), and fail loudly.
- Cross-checked beyond the corpus: dce, adce, adce -adce-remove-loops, bdce and break-crit-edges output, and
  print<domtree>/print<postdomtree> (also after break-crit-edges and adce with cached trees), are identical to LLVM's
  on every imported test that round-trips (6635 files), except BDCE on `InstCombine/known-bits.ll` (assume-based
  known bits).
- **Sweep beyond the unit's tests** (found 6 bugs the unit tests didn't): for every round-tripping imported file,
  run our opt and LLVM's with the same pipeline and compare canonicalized IR (`llvm-as | llvm-dis`) or, for
  printers, stderr (sorted for demanded-bits):
  `grep ::roundtrip impl/jai/passing.txt | sed 's/::roundtrip//' | grep imported | xargs -P8 -I{} cmp.sh "-passes=adce" {}`
  where cmp.sh runs both tools into a temp dir and prints OK/DIFF/JAI-FAIL. Do this for every new pass.
- known_bits.jai was replaced by the full ValueTracking port (value_tracking.jai, see "InstSimplify" below).
- TLI: the full TargetLibraryInfo is in tli.jai (see "Library calls"); the MemoryBuiltins tables, isMathLibCallNoop
  (host libm + fenv via `#foreign`) and constant folding of libm calls consult it.
- Debug info: see "Debug info utilities" below (salvageDebugInfo is ported; dce/adce/bdce/instsimplify use it).
- Perf (x64 build, sqlite3.ll, `-disable-output`): parse 1.01 s (LLVM 0.28 s); dce +0.0 s (LLVM +0.0), adce +0.23 s
  (LLVM +0.01), bdce +0.31 s (LLVM +0.03), require<domtree>,require<postdomtree> +0.01 s. ADCE/BDCE cost is in
  `Table` lookups and temp APInt allocation (every APInt op allocates); no `@perf` benchmark times these passes, so
  nothing in `harness/run perf` covers them yet.

## Jai traps hit so far

- `return f()` where `f` returns two values is an error ("Not enough return values"): write
  `a, b := f(); return a, b;`.
- Inside a `#expand` macro, `return` returns from the macro; use `` `return`` for the caller (we used plain
  procedures instead). Jai has no `break` out of an `if x == { case ...}`; wrap it in `for 0..0 { ... }`.
- Positional struct literals `.{a, b}` must give every field, even ones with defaults.
- Code is only type-checked when reachable: a new file compiles cleanly until something calls into it.

- **`cast(T) x << y` casts the whole shift**: `cast(u64) 1 << 63` computes `1 << 63` as s64 and then fails the
  cast check; `cast(u64) a << 32` with a u32 `a` shifts in 32 bits (silently 0). Write `(cast(u64) 1) << n`.
- **`a << 29 | b << 24` does not group like C**: it parses as `a << (29 | b) << 24`. Parenthesize every shift
  inside a larger expression (greedy's priority word was silently wrong because of this).
- `x := NONE` gives `x` type s64 (NONE is an untyped constant); write `x: Value_Id = NONE`.
- `for * CONST_ARRAY` iterates a temporary copy: a pointer into a `::` constant array dangles. Copy constant tables
  into a `[..]` array before handing out pointers (passes.jai `pass_table`).
- Procedure names are global across all `#load`ed files and only type-checked when used: a duplicate name added by
  another agent shows up as an "ambiguous overload" error in code that didn't change.
- `table_find` returns `(found, value)`; `found, x := table_find(...)` order matters (we got it backwards twice).

- `for i: 0..n-1` with an unsigned `n == 0` underflows and loops ~4 billion times (and then hits a bounds check).
  Loops over `u32` counts are written `if n > 0 for i: 0..n-1`, or the bound is cast to `s64`.
- `for < i: a..b` iterates from `b` down to `a` (the range is written low..high either way).
- `Basic` already defines `is_alpha`, `is_digit`, `is_alnum` (and its `is_alnum` includes `_`!). The lexer uses its
  own `c_isalpha` / `c_isdigit` / `c_isalnum` / `c_isxdigit` with C semantics.
- `is_constant` is a compiler builtin name; declaring a procedure with that name gives a baffling "'(' expected".
- A parameter named like a procedure (`print_type: bool`) shadows the procedure inside the body.
- `ifx c then #char "a" else #char "b"` is `s64`, not `u8`: cast the first branch.
- `NewArray(n, T,, allocator = temp)` / `alloc_string(n,, allocator = temp)`: the allocator goes through the `,,`
  context syntax, not a parameter.
- `Hash_Table.table_find` returns `(found: bool, value)` in this beta (bool first).
- The compiler stops at the first type error. For a type-driven refactor, typecheck directly (~1 s, no build.sh
  hashing): `jai -quiet build.jai - x64 src/opt.jai opt /tmp/<task>/out/`, and script the loop (the Cost change used
  an auto-fixer for `Type wanted: Cost; type given: s64`). `#deprecated "tag"` on a procedure or operator overload
  lists every reachable call site as a warning in one compile (how all `Cost / int` divisions were found).
- `Value_Id` variables default to 0, not NONE: `c: Value_Id;` followed by a conditional assignment needs `= NONE`.
- Interning keys are built in shared scratch buffers (`tmp_key` for constants, `type_key`, `md_key`,
  `attr_key_buf`). Never build one key and then call something that interns another kind of thing before the
  lookup (that bug made all `blockaddress` constants of a function the same).

## Design debts

- Instruction payloads live in one fixed-width `Inst_Row` (alignment, orderings, types, attribute list, u32-pool
  indices) instead of per-opcode side tables; fine for now (~64 bytes per instruction). `Inst_Row.addrspace`
  doubles as the number of indirect destinations of a `callbr`.
- MetadataAsValue rows are interned by metadata id at creation; canonicalizeMetadataForValue at resolution time
  rewrites `v_aux` without re-interning, so two MD_VALUE constants can denote the same metadata.
- constfold.jai: the `and (ptrtoint @g), C` alignment fold (needs DataLayout) fails loudly.
- ppc_fp128 (`apfloat_dd.jai`, DoubleAPFloat): words [hi, lo]. add/sub/mul/compare/next/roundToIntegral/
  convertToInteger/convertFromAPInt/ilogb/scalbn/frexp/isDenormal/... are LLVM's double-double algorithms on two
  doubles; divide/remainder/mod/fma, string conversion (parser, printer's toString round trip) and conversion from
  other IEEE formats go through semPPCDoubleDoubleLegacy, which is the internal `Type_Kind.PPC_LEGACY` (an IEEE
  format, p=106, minExponent -969; `PPC_LEGACY_EXT` has double's minExponent) handled by the generic IEEE code.
  Conversion to another format converts only the first double (APFloat::convert). The IEEE-level functions in
  apfloat*.jai dispatch on `.PPC_FP128` first; `fp_encode`/`fp_check_kind` abort if a ppc value reaches IEEE-only
  code. Checked with random ppc_fp128 folds (fadd/fsub/fmul/fdiv/frem/fcmp/fpto[su]i/[su]itofp/fptrunc/fpext,
  rounding intrinsics, fma, ldexp, frexp, min/max, literals) under instsimplify and instcombine: 0 diffs. The
  printer prints `+Inf`/`-Inf` for (inf, -0) like LLVM (toString, then an equal value converts back).
- Erased values keep their rows (`v_kind = DEAD`); nothing is compacted.

## Heap/pointer address order: fail loudly, guess only behind our flags

Policy (decided by /root): where LLVM's output depends on heap or pointer address order (DenseMap/SmallPtrSet
iteration over pointers, sorts by pointer, `std::less<T *>` tie-breaks), impl/jai fails loudly by default and guesses
(usually creation order) only behind an explicit flag of ours, `-<pass>-guess-address-order`. LLVM does not know
these flags, so they cannot be swept against the oracle; they exist to look at what the guess would print.

| Where | Fails when | Flag |
| --- | --- | --- |
| gvn-sink (`InstructionUseExpr` users sorted by address) | two candidates have the same users as a multiset in a different order | `-gvn-sink-guess-address-order` |
| newgvn (`shouldSwapOperands` rank tie, predicate copy of an equality of two different equal-rank operands) | some predicate copy saw such a tie and a second iteration with the ties broken the other way reaches a different fixpoint (reachability, leaders, phi-of-ops temporaries) | `-newgvn-guess-address-order` |
| gvn-hoist (`OutValue` is a `DenseMap<BasicBlock *>`; load keys contain the `Type *`) | an instruction hoisted into one block uses (also through GEPs) one hoisted into another block in the same round; or two loads of different types from one address hoist into one block | `-gvn-hoist-guess-address-order` |
| delinearization (`array_pod_sort` of the terms by SCEV pointer) | findArrayDimensionsRec gives another result with every group of equal-factor-count terms reversed | `-delinearize-guess-address-order` |
| loop-simplifycfg (`SmallPtrSet<BasicBlock *, 2>` of dead successors) | more than two dead successors (DT update order) | `-loop-simplifycfg-guess-address-order` |
| ir-similarity (CheckLargerCands: `DenseSet<IRSimilarityCandidate *>`, colliding group numbers) | the canonical numberings of the possible choices differ (all are computed; never on the corpus) | none |
| iroutliner (the exits of a region: `SmallPtrSet<BasicBlock *, 1>`) | two or more exit blocks contribute PHINode outputs | none |
| structurizecfg (SSAUpdaterBulk's deduplicatePass: a `SmallDenseMap<BasicBlock *, unsigned>` walk) | deduplicating one block's new phis changes whether another block's new phis are identical | `-structurizecfg-guess-address-order` |
| structurizecfg (DenseMap walks with early exits in isPredictableTrue / dominatesPredicates) | only the dominator tree's slow-query count differs; `print<domtree>` of such a tree with invalid DFS numbers fails | none |
| lower-switch (`SmallPtrSet<BasicBlock *, 8>` DeleteList) | more than 8 blocks to delete | none |
| normalize (`reorderInstructionOperandsByNames` sorts `(name, Value *)` pairs) | two different operands of a commutative instruction with the same operand text | `-normalize-guess-address-order` |
| strip-dead-debug-info (`std::set<DICompileUnit *>` LiveCUs rebuilds llvm.dbg.cu) | dead CUs are dropped and more than one CU stays live | `-strip-dead-debug-info-guess-address-order` |
| print<stack-safety-local>, print-stack-safety (`UseInfo::Calls`, a `std::map` by `(ParamNo, Callee *)`) | two different callees for one argument number of a use (~220 corpus files) | `-stack-safety-guess-address-order` |
| attributor -attributor-print-call-graph (rewritten functions join A.Functions in DenseMap<Function *> order) | more than one signature rewrite | none |
| codegenprepare, function-specialization, InstCombine fsqrt, attributor (signature rewrites), SLP reorder | already fail loudly or check order independence where they meet pointer order (see their sections) | none |

Audited and order-independent (no flag): memdep's NonLocalDepEntry sort (GVN only materializes unnamed values in
that order), LazyCallGraph::removeDeadFunctions (RefSCCs split independently), getMinMaxRecurrence's chain (equivalent
early returns), LoopSimplifyCFG/DSE/SimplifyCFG switch sets read for membership only, ScalarEvolution guards
(membership), the verifier's phi sort (only the message order on invalid IR). Sweeps after the change: newgvn 10789
identical, 0 differs, 12 loud (address order) of 10804; gvn-hoist 10809/10809; print<delinearization> 10809/10809;
print<da> 10806/10807 (the 1 differs is stderr interleaving of a `+mpx` warning, not DA); loop-mssa(loop-simplifycfg)
10805/10809 (4 loud).

## Differential fuzzing (scripts/fuzz; docs/testing.md "Fuzzing")

How to run: `impl/jai/build.sh`, copy `bin/opt` to `/tmp/<task>/opt-x` (so rebuilding doesn't change the tool under
a running reduction), then `scripts/fuzz/run.py fuzz --opt /tmp/<task>/opt-x --count 3000 --seed N -j 8 --out
/tmp/<task>/f`; read `f/summary.txt`; `scripts/fuzz/run.py reduce --bisect --opt ... f/<case>/<n>` per distinct
mismatch; after a fix `scripts/fuzz/run.py recheck f --opt <new copy>`. ~3000 inputs (1000 each of c, stress, lto)
take ~15 min at -j 8 on a loaded machine. Use new seeds each time (the seed picks the input).

What it found (2026-12-03, seeds 1-4000): llvm-stress inputs gave no silent mismatch at all; the random C programs
(through -O1/-O2/-O3 and LTO) gave ~1 per 100 inputs, from a handful of root causes:
- GEP constant expressions were not uniqued when one spelling had only `F_INBOUNDS` and another
  `F_INBOUNDS | F_NUSW` (both print `inbounds`): `const_expr` now always sets NUSW with INBOUNDS. Anything comparing
  pointers by identity (store-to-load forwarding in InstCombine, GVN, AA) missed equal constants. Most C mismatches
  (and all LTO ones) were this. Test: tests/fuzz/gep-constant-inbounds-uniquing.ll.
- simplifyICmpInst/threadCmpOverSelect/threadCmpOverPHI drop samesign when they swap operands
  (`Pred = CmpInst::getSwappedPredicate(Pred)` assigns a plain predicate). Test:
  tests/pass/instsimplify/icmp-swap-drops-samesign.ll.
- ArgumentPromotion's new function is uniqued against the old name when inserted into the module (bumps the
  module's LastUnique) before takeName; a later colliding global name (switch tables) gets the next suffix.
- SimplifyCFG's hoistLockstepIdenticalDbgVariableRecords compares DIArgLists: LLVM re-uniques a DIArgList whose
  argument is RAUW'd, so lists with the same arguments are one list; ours compares elementwise now.
- The same re-uniquing decides findDbgUsers' order: when a RAUW makes a record's DIArgList equal to another list in
  the function, the record now moves to that list (`equal_arg_list_in_fn`, dbg_records.jai) instead of re-tracking
  its own; our DIArgLists are still not uniqued in general (a design debt: lists are compared by value where it
  matters).
- InstCombiner::ComputeNumSignBits(Op, CxtI, Depth) passes Depth into llvm::ComputeNumSignBits' UseInstrInfo
  parameter: depth-0 calls ignore nsw/nuw/exact/!range, SimplifyDemandedBits' `Depth + 1` calls use them but restart
  at depth 0 (`ic_num_sign_bits`; ComputeMaxSignificantBits had the same quirk ported already). Every InstCombine
  caller of the member functions must go through ic_num_sign_bits / ic_max_significant_bits (foldFBinOpOfIntCasts
  didn't); calls of llvm::ComputeNumSignBits(V, DL, AC, CxtI, DT) with five arguments (InstCombineShifts) keep
  UseInstrInfo.
- TTI getInstructionCost of a ConstantExpr (SimplifyCFG speculation of a phi's constant) went through the
  instruction path and read the instruction table (fixed on main by fb951ce3: the opcode / source type come from
  ir.cexpr; test speculate-phi-constant-expr-cost.ll).
- The ShouldRunExtraSimpleLoopUnswitch marker (IndVarSimplify) is stateless: only the ExtraLoopPassManager's
  abandon drops it, and that only through the enclosing manager's `AM.invalidate(L, PA)`, which a skipped loop
  (revisitCurrentLoop after a nontrivial unswitch) doesn't get: on the revisit the extra unswitch runs again
  (loop_pm.jai; test tests/fuzz/extra-unswitch-marker-survives-revisit.ll).
- LoopVectorize's willGenerateVectors checks `getContainedTypes(WideTy)`: a widened `{iN, i1}` call result is
  costed per element (it failed loudly in getValueType of the struct).

2026-12-09 (seeds 20000-109000, gens c/c2/c3/lto2/lto3/stress, ~26600 inputs, ~180000 comparisons): the rate
dropped to ~1 silent mismatch per 2000 inputs, and the last ~9000 inputs (seeds 90000-109000, ~51000 comparisons)
gave none. Root causes fixed, each with a test:
- InstCombiner::addToWorklist is Worklist.push (immediate, LIFO), not the deferred Worklist.add: 16 call sites used
  `wl_add`; it decided the order of sinking after a dead edge (add-to-worklist-is-push-sink-order.ll).
- matchSimpleRecurrence(BinaryOperator) is `m_c_BinOp(m_Phi(P), m_Value())`: P binds to operand 0 if that is a phi,
  with no retry on operand 1 (simple-recurrence-binds-first-phi-operand.ll).
- An unlinked instruction that already has a name, inserted by an IRBuilder with an empty name, enters the symbol
  table (uniqued, bumping LastUnique) before InsertHelper's setName("") drops it (`icb_insert`; the Negator's select
  clone; negator-select-clone-name-bumps-unique-counter.ll).
- splitBasicBlockBefore takes the records in front of the split point into the new block (SplitEdge on a
  single-predecessor successor; last-iteration loop peeling).
- PartialInliner normalizeReturnBlock splits at getFirstNonPHIIt (head bit).
- `m_c_Mul(m_OneUse(m_SExt(m_Value(X))), m_Value(Y))` binds the first operand order that matches the pattern and
  doesn't retry the other when a later check (X is i1) fails; most `for side: 0..1` ports already `break` there,
  this one didn't (worth keeping in mind when porting any m_c_* match followed by extra conditions).
- The predicate SCEV is asked to prove keeps samesign when it comes from an instruction (eliminateIVComparison,
  makeIVComparisonInvariant, createReplacement): getMatching then pairs `samesign ule` with a signed condition
  (scev_implied.jai `pss`).
- loop-vectorize: VPTransformState::get of lane > 0 of a non-vector value is now a loud failure: LLVM 23.1.5 makes
  invalid IR there (replicated extractvalue of a widened `{iN, i1}` result) and recovers only through UB
  (knowledge/llvm/vectorizers.md).
The llvm-failed outcomes are LLVM's own `instcombine` fixpoint verification on single runs; SINGLE now uses
`instcombine<no-verify-fixpoint>`.

Option-space and vector fuzzing (jai_fuzz2, 2026-12-09; `--gen popt,corpus,cvec`, ~9000 comparisons): single
passes under random cl::opts/params/-mcpu (popt, corpus) gave no silent mismatch; vector/FP C under -O2/-O3 with
`-march=znver4` etc. (cvec) gave ~1 per 100 inputs, from these root causes:
- LLParser drops the fast-math flags of a `phi` that has a metadata attachment (parsePHI returns InstExtraComma,
  and the kw_phi case returns before setFastMathFlags); clang -g with fast-math writes `phi nsz ... !dbg`. Test
  tests/roundtrip/instructions/phi-fmf-metadata.ll. Also `uitofp <fmf> nneg` (fmf first) failed to parse.
- tti.jai's `Cost` was unscaled while LLVM 23's InstructionCost has CostGranularity 4 (X86's AVX512 interleaved
  *load* cost NumOfMoves = InstructionCost / 2 changed a VF choice; test
  tests/pass/loop-vectorize/x86-avx512-interleave-half-cost.ll). Fixed for good by jai_tti_cost (2026-12-10):
  `Cost` is now the fixed-point InstructionCost everywhere (DESIGN.md "Target cost model"); the LV `Lc`, DFA jump
  threading's quarters and LoopCacheAnalysis' `Lc_Cost` are the same type. The conversion was compiler-driven (a
  struct type, so every int/cost mix failed to compile and was fixed to match LLVM's types); side effects found on
  the way: interleaved-load-combine compared a truncated interleaved cost, ConstantHoisting's MaxCost search used
  ints, PartialInlining's `map` threshold is 4 x ratio x cost (the raw value), RS4GC's remat chain cost is a cost.
- getInstructionCost(U, Operands) of a shufflevector must use the given Operands (Args, IsUnary), not U's own:
  analyzeLoopUnrollCost passes simplified constants and X86 prices a shuffle of constants as free. Test
  tests/pass/loop-unroll/full-unroll-shuffle-of-simplified-constants.ll.
Top loud groups in that run (cl::opts not parsed; each is a gap in what can be fuzzed): -lvi-per-pred-ranges,
-mem-intrinsic-expand-size, -disable-thinlto-funcattrs, -cgscc-inline-replay-*, -enable-unsafe-globalsmodref-alias-
results, -coro-elide-branch-ratio, -lsr-* (complexity-limit, setupcost-depth-limit, insns-cost), -prefetch-distance,
-max-prefetch-iters-ahead, -disable-loop-idiom-vectorize-all; `win-eh-prepare<demote-catchswitch-only>`,
`drop-type-tests<...>` params; structurizecfg `skip-uniform-regions`; loop-unroll `-unroll-add-parallel-reductions`.
Closed by jai_tti_cost: -lvi-per-pred-ranges (LVI keeps per-predecessor results, lazy_value_info.jai), every
LoopStrengthReduce cl::opt (they existed in `lsr_cl` but were never parsed; `-lsr-preferred-addressing-mode` other
than `none` failed loudly until jai_small_gaps ported the pre/post-indexed paths that matter on x86), -unroll-add-parallel-reductions (parallel
reduction phis, loop_unroll_utils.jai), structurizecfg skip-uniform-regions (no branch divergence on x86: only the
`!structurizecfg.uniform` markers of sub-regions decide), the win-eh-prepare / drop-type-tests / structurizecfg
parameter lists (parseSinglePassOption semantics), -coro-elide-branch-ratio (with x86's float -> uint64 conversion
for ratios outside [0, 1]), -mem-intrinsic-expand-size and -disable-thinlto-funcattrs (no effect in opt: the
expansion is skipped for the libcall / only the LTO backends read it), -cgscc-inline-replay-{scope,fallback,format}
(validated; -cgscc-inline-replay=<file> itself was ported later by jai_small_gaps), the loop-data-prefetch options (prefetch
insertion with both -prefetch-distance and -cache-line-size nonzero was ported later by jai_small_gaps:
pass_loop_data_prefetch.jai). Out-of-range values: -slp-max-reg-size / -slp-min-reg-size are `unsigned` in BoUpSLP (-1 =
0xFFFFFFFF), -hotcoldsplit-cold-probability-denom converts to uint32_t (0 fails loudly; LLVM divides by zero).
Also the LoopIdiomVectorize options (no-ops without scalable vectors)
and -expand-variadics-override. After the Cost change and these (jai_tti_cost, seeds 910000-911999 cvec and
920000-921499 popt): cvec 9903 comparisons identical, 0 differs, 0 loud; popt 4404 identical, 0 differs, 33 loud
(expand-variadics-override, since parsed; -devirtualize-speculatively; newgvn address order; the outer-loop
stress test without the VPlan-native path, now an error instead of an assertion).

Option-space fuzzing round 3 (jai_small_gaps, 2026-12; seeds 940000-941499 popt, 950000-952999 popt+corpus, -j 3-4):
12502 identical, 0 differs, 40 loud. Fixed loud groups: `-avail-extern-to-local` (convertToLocalCopy:
pass_elim_avail_extern.jai), `-lsr-preferred-addressing-mode=preindexed|postindexed|all` (the paths that matter
without indexed loads/stores; lsr_cl.amk), `-lower-interleaved-accesses` and `-bbsections-guided-section-prefix`
(parsed: no effect under opt's new PM), loop-vectorize's `assert(MaxInterleaveCount > 0)` with
`-force-target-max-vector-interleave=0` (release semantics; an interleave count of 0 reaching the transform fails
loudly), prof-inject's cast of a negative `-profcheck-default-function-entry-count`. Tests in tests/fuzz/. Left:
newgvn's address-order failure (the only popt loud group in 4429 comparisons) and the outer-loop stress test
without the VPlan-native path.

Loud failures fuzzing hits (not fixed, by frequency): newgvn's address-order failure on llvm-stress inputs (~1 in
3 newgvn runs), loop-simplifycfg's address-order failure (>2 dead successors), gvn-sink's address-order failure
(rare). Both other loud groups seen (TTI of a struct type in LoopVectorize, a bounds-check failure costing a
constant expression) are fixed.

## mem2reg and SROA (L1.mem2reg 29/30, L1.sroa 57/61)

- Files: `pass_mem2reg.jai` (PromoteMemToReg; `promote_mem_to_reg(allocas, dt, ac)` is shared with SROA),
  `pass_sroa.jai` (SROA, PtrUseVisitor, Loads.cpp subset), `ssa_updater.jai` (SSAUpdater + LoadAndStorePromoter),
  `ir_builder.jai` (`Irb`: IRBuilder<ConstantFolder> with name prefix and debug-record adoption),
  `value_utils.jai` (`sv_*`: GEP constant offsets, stripInBoundsOffsets, stripAndAccumulateConstantOffsets),
  `dbg_records.jai` (record owner/erase/insert, findDbgUsers order, RAUW/deletion of ValueAsMetadata,
  DIExpression queries, DILocation::getMergedLocation, ConvertDebugDeclareToDebugValue).
- `Dbg_Record.owner` is maintained by `attach_records_before` and `erase_inst`; passes that move records must
  keep it. Since 2026-11 the plain ir.jai `replace_all_uses_with` and `erase_inst` do the ValueAsMetadata half too
  (handleRAUW for an instruction/argument within one function, handleDeletion: records get poison), like LLVM's
  Value::replaceAllUsesWith / ~Value; `rauw_with_metadata` / `erase_inst_with_metadata` are now equivalent. Not
  done implicitly: a constant/global turning into a local and a local moving to another function (LLVM drops the
  metadata there, replaceAllUsesWith(nullptr); callers like GlobalOpt handle it). Before, a forgotten `_with_metadata`
  left `<badref>` records (13 bad-ir, ~100 differs in `debugify,default<O2>`). Code that must keep the old value in
  the records uses `replace_non_metadata_uses_with`.
- Known vscale (`vscale_range(N,N)`, jai_tails 2026-11): slice sizes of scalable loads/stores are min size x N,
  `can_convert_value(old, new, vscale)` accepts fixed<->scalable vectors of equal known size (only from
  isVectorPromotionViableForSlice, through the `sroa_vscale` global set in select_partition_type), and
  `irb_bit_preserving_cast_chain` (ir_builder.jai) emits CreateBitCastLike's `llvm.vector.insert`/`extract` (no
  folding: SROA's IRBuilder uses ConstantFolder, whose FoldIntrinsic returns null). L1.sroa COMPLETE 122/122.
  Assignment tracking: see "Assignment tracking" (assignment_tracking.jai).
- Sweep (every round-tripping imported file, our output vs LLVM, canonicalized): mem2reg 6994/6994 identical;
  sroa, sroa<preserve-cfg>, sroa<aggregate-to-vector> 6989/6994 identical, the other 5 fail loudly (dbg_assign,
  known vscale).
- Perf (x64 build, tests/perf/scaling/allocas): mem2reg and sroa ~8-9x LLVM's CPU time, scaling exponent 1.12 /
  1.10 vs LLVM's 1.11 / 1.14. The ratio is the x64 backend plus Table-heavy bookkeeping; no algorithmic issue.
- Faithfulness traps found while porting: DenseMap bucket order of mem2reg's NewPhiNodes (emulated:
  `M2r_Phi_Map`), Twine "trivially empty" names (`name_ref` / `NAME_STRINGREF_EMPTY` in ir_builder.jai),
  `Instruction::insertBefore` adopting debug records (`insert_at_position`), `for < i: a..b` iterates b down
  to a (write the range ascending).

## Alias analysis and MemorySSA (L1.analysis.aa 234/237, L1.analysis.memoryssa 79/86)

- Files: `capture_tracking.jai`, `aa.jai`, `basic_aa.jai`, `tbaa.jai`, `scoped_noalias_aa.jai`, `globals_aa.jai`,
  `memoryssa.jai` (see DESIGN.md "Alias analysis and MemorySSA"). Remaining failures: `inferattrs` (3 BasicAA tests,
  pass not ported) and `loop-mssa(licm|loop-rotate|simple-loop-unswitch)` (7 MemorySSA tests).
- Sweep (every round-tripping file + tests/e2e + tests/function, ~7700 files; LLVM vs us on stderr):
  `aa-eval -print-all-alias-modref-info` (basic-aa, and default pipeline with `-evaluate-aa-metadata`),
  `require<globals-aa>,aa-eval`, `print<memoryssa>`, `print<memoryssa><no-ensure-optimized-uses>`,
  `print<memoryssa-walker>`, `-memssa-check-limit=3`: all identical except files where LLVM prints diagnostics
  (invalid debug info, unknown CPU features) or `%"type 0x…"` addresses. GlobalsAA's CallGraph handles `!callback`
  brokers like CallGraph.cpp (callback uses are not address-taking; each callback callee is an extra edge of the
  caller's node): `default<O2>` on the 17 corpus files with `!callback` 13 identical, 4 loud (OpenMP modules then).
  Sweep script:
  same scheme as "Sweep beyond the unit's tests" above (compare stderr of `-disable-output` runs).
- **For pass porters** (GVN, DSE, LICM, MemCpyOpt, EarlyCSE with MemorySSA):
  - `aar := aa_results_for(f)` once per pass run, then `q := aa_query_new(*aar)` per BatchAAResults (keep it for the
    pass if LLVM uses BatchAA; make a new one per query where LLVM calls `AA.alias(...)` on the AAResults directly).
    DSE/MemCpyOpt use `BatchAAResults(AA, &EI)`: `aa_query_new_earliest_escape(*aar, dt)`, and call
    `aa_query_remove_instruction(q, i)` where LLVM calls `EI.removeInstruction`.
  - Everything is in `temp`: an `Aa_Query` must not outlive the pass (reset_temporary_storage between passes).
  - CaptureTracking: `ct_use_capture_kind` is the full DetermineUseCaptureKind (operand bundles, `!captures`); the
    older `determine_use_capture_kind` in inst_simplify.jai fails loudly on those. `pointer_may_be_captured_before`
    has no LoopInfo/CycleInfo parameter yet (LLVM's callers that pass LI get more precise reachability).
  - MemorySSA: `get_memoryssa(f)` builds and caches it (heap). It survives a pass only if the pass preserves
    `.MEMORYSSA` and the DominatorTree and the cached AAManager result survive (see fam_invalidate). Update it with the MemorySSAUpdater (mssa_updater.jai, LLVM's method names with
    `mssau_`); `verify<memoryssa>` / `-verify-memoryssa` run `mssa_verify`. No loop-scoped MemorySSA.
  - `mssa_clobbers_query` = instructionClobbersQuery, `mssa_def_clobbers_use_or_def` = MemorySSAUtil::
    defClobbersUseOrDef, `phi_translate_value` = PHITransAddr::translateValue (no select-condition variant yet; GVN's
    MemoryDependence needs that one).
- Shared fixes made here: `get_underlying_object`'s default MaxLookup is 10 (was 6); `gv_is_interposable` now
  includes `noipa` definitions and the SemanticInterposition module flag.
- Perf (x64 build): building MemorySSA on lua.ll +0.08 s, sqlite3.ll +0.19 s over parsing (LLVM: +0.02 s each).
  `printer_begin_function` used to re-run TypeFinder and process_module for every printed function (lua
  print<memoryssa> 8.7 s vs LLVM 0.9 s); it now keeps the module part and only drops the previous function's
  metadata / attribute-group slots (print<domtree> on tests/perf/scaling/globals/n8000.ll: 100 s -> 0.5 s).
- GlobalsAA: `UnknownFunctionsWithLocalLinkage` is forced false after computing, matching LLVM's move-constructor
  quirk (knowledge/llvm/alias-analysis-and-memoryssa.md).
- Jai trap: `print`/`tprint` treat every `%` as a placeholder (even `"%/"`); write a literal percent sign as
  `"\x1f"` (Basic's formatter prints byte 31 as `%`), see `aa_eval_report`.

## InstSimplify, ValueTracking, constant folding (L1.instsimplify 238/249)

Reusable analysis modules (all take a `Simplify_Query {dt, ac, cxt, use_instr_info, can_use_undef,
allow_ephemerals, have_tli}` by value; `sq_with_instruction` / `sq_without_undef` like SimplifyQuery's helpers):
- `apint.jai`: APInt with an inline u64 for <= 64 bits (no allocation on the common path), `w` words above.
  `knownbits.jai`: KnownBits.cpp. `constant_range.jai`: ConstantRange.cpp (`cr_*`). `cmp_pred.jai`: CmpInst
  predicate algebra, isImpliedByMatchingCmp. `pattern.jai`: PatternMatch (`pm_*`) + `APFloat` value struct.
- `value_tracking.jai` / `value_tracking2.jai`: computeKnownBits (`known_bits`, `known_bits_de`), isKnownNonZero,
  isKnownToBeAPowerOfTwo, ComputeNumSignBits, isKnownNonEqual, matchSelectPattern (integer part), isImpliedCondition,
  isImpliedByDomCondition, computeConstantRange, computeOverflowFor*, canCreate(Undef)OrPoison, impliesPoison,
  isGuaranteedNotToBe(Undef)OrPoison, getUnderlyingObject, strip*/accumulate offsets.
- `fpclass.jai`: KnownFPClass (`kfpc_*`), computeKnownFPClass (`compute_known_fp_class[_de][_fmf]`),
  fcmpImpliesClass / fcmpToClassTest, ConstantFPRange (`cfr_*`), FPClassTest helpers.
- `analysis_base.jai`: Simplify_Query, AssumptionCache (`ac_*`, kept current by `replace_all_uses_with` via
  `ac_note_rauw`), dominance helpers on instructions/edges/uses, isGuaranteedToTransferExecution.
- `const_folding.jai` (ConstantFolding.cpp: `cfo_*`, loads, GEP, casts, compares, FP denormal flushing),
  `const_folding_calls.jai` (canConstantFoldCallTo / ConstantFoldCall: every non-target intrinsic plus the x86 SSE/AVX512
  conversions, libm calls evaluated with the host libm under fenv/errno checks like LLVM, and the TLI subset it needs:
  names, prototypes with LDbl = any fp type, `*_finite` only on linux-gnu, no-builtin attributes,
  `-disable-simplify-libcalls`), `apfloat_ops.jai` (APFloat with rounding modes: fma, roundToIntegral, next,
  remainder, scalbn/ilogb/frexp, convertToInteger, min/max family; everything is computed exactly and rounded once).
- `inst_simplify.jai`: InstructionSimplify.cpp, entry points `simplify_instruction(i, q)`,
  `simplify_instruction_with_operands`, `simplify_with_op_replaced`, the `simplify_*_inst` functions (binops, cmps,
  select, GEP, casts, shuffles, FP ops incl. constrained, calls/intrinsics, loads, freeze, phi).
- Sweep (every round-tripping imported file, instsimplify, canonicalized vs LLVM): 6976/6994 identical, 18 fail
  loudly (11 salvageDebugInfo, 2 ppc_fp128 arithmetic, 2 computeConstantRange of frexp, x86 hadd known bits, capture
  tracking through bundles, funclets). The 11 unit failures need instcombine (5), early-cse (3, with
  -earlycse-debug-hash), loop-unroll, jump-threading, always-inline.
- Perf (x64 build, `-disable-output`, tests/perf/scaling): linear in size; straightline n64000 0.52 s (no-op pipeline
  0.32 s, LLVM instsimplify 0.10 s), diamonds n8000 0.51 s (0.36 / 0.11). Pass cost ~2x LLVM's whole run; parsing
  dominates. No `@perf` benchmark runs instsimplify alone.
- Representation facts that matter (all verified against the oracle, see knowledge/llvm/instsimplify-jai-sweep.md):
  fixed-length int splats are ConstantDataVector (a vector-typed C_INT only with
  `-use-constant-int-for-fixed-length-splat`), `ConstantInt::get(vec, 0)` is zeroinitializer, FP vector nulls and
  splats are vector-typed ConstantFP (`dyn_cast<ConstantFP>` succeeds on them), scalable int splats are kept as
  vector-typed C_INT (LLVM builds a shufflevector expression; prints the same, `get_splat_value` sees through both).
- Not ported (answers "don't know", or fails loudly where an answer would be wrong): DomConditionCache /
  CondContext (InstSimplify passes neither), the FP half of matchSelectPattern, ppc_fp128 arithmetic.

## Loops (L1.analysis.loops COMPLETE, L1.loop-canonical 58/92 ::opt)

- Files and APIs: see DESIGN.md "Loops". print<loopnest> is loop_nest.jai (needs ScalarEvolution).
- What fails loudly (and the remaining L1.loop-canonical checks): passes not ported (indvars,
  simple-loop-unswitch, loop-deletion, loop-unroll, loop-idiom, loop-reduce, `require<domfrontier>`), LoopRotate's noalias-scope cloning, key-instruction
  atom groups, DIArgList debug locations in remapping.
- LoopRotate's header-size check uses the real cost model: CodeMetrics `num_insts` from
  `tti_instruction_cost(TCK_CODE_SIZE)` (tti.jai); the old 0..2 cost bounds are gone.
- `isSafeToSpeculativelyExecute` (pass_loop_simplify.jai) has no load support (isDereferenceableAndAlignedPointer)
  and no context instruction; its callers here never need either (makeLoopInvariant rejects loads anyway,
  shouldSpeculateInstrs only accepts a fixed opcode list). Use ValueTracking's when it lands.
- Sweeps (tools/sweep.py, every round-tripping file + e2e/function, ~7780 files): `loop-simplify`, `lcssa`,
  `loop(loop-rotate)` IR identical to LLVM wherever we don't fail loudly (loop-simplify: all; loop-rotate: 35 fail
  loudly, mostly cost bounds); `loop-simplify,lcssa,print<loops>` and `print<cycles>` identical except files where
  LLVM prints diagnostics. `tools/fuzz_cfg.py` (random CFGs; adapted from impl/goose) ran 2000+3000 programs clean
  over loops/cycles/domtree printers and loop-simplify, lcssa, loop-rotate IR. Run both after touching any of
  these files: `python3 impl/jai/tools/sweep.py 'loop(loop-rotate)'`, `python3 impl/jai/tools/fuzz_cfg.py 2000 7`.
- Perf (x64 build, tests/perf/scaling/loops-many): `-passes=loop-rotate` 3.2x (n2000) to 5.5x (n8000) LLVM's CPU
  time, mostly parse/print; scaling exponent 1.06 vs LLVM's 1.11.
- `li_erase` of a nested loop (UnloopUpdater port) is untested: no test or fuzz case reaches it yet
  (SplitBlockPredecessors erases a loop only when a split makes it irreducible).
- Traps: `for < k: a..b` iterates b down to a, so reversing over an index range is `for < k: 0..n-1`; Jai's
  formatter needs `\x1f` for a literal `%` (`loop %header` in OptBisect names); procedure names collide across
  agents' files (`block_unique_predecessor`, `drop_ub_implying_attrs_and_metadata`, `ic_clone_inst` live in
  ic_core.jai and are reused here).
- MemorySSAUpdater (all but updateForClonedLoop / updateExitBlocksForClonedLoop) is ported; `loop-mssa(loop-rotate)`
  uses `dt_apply_updates_post_view` (DT.applyUpdates(Updates, PostViewUpdates)) through `mssau_apply_updates`, and
  `idf_calculate(..., gd)` for the GraphDiff IDF of applyInsertUpdates (forward children come in *reverse* successor
  order through a GraphDiff, even an empty one). Sweeps `loop-mssa(loop-rotate),print<memoryssa>` and
  `print<memoryssa>,loop-mssa(licm),print<memoryssa>` (-verify-memoryssa) are identical except 3 files whose
  differences are inliner diagnostics that every printer sweep shows.

## LICM (L1.licm 111/134 ::opt, L1.analysis.memoryssa 39/41)

- Files: pass_licm.jai (LICM.cpp incl. LNICM and ControlFlowHoister), must_execute.jai (ICFLoopSafetyInfo,
  InstructionPrecedenceTracking, colorEHFunclets), alias_set_tracker.jai, LoadAndStorePromoter hooks in
  ssa_updater.jai (`Lsp_Hooks`, kind SROA_BASIC / LICM), `split_block_predecessors(..., use_dtu = true)` (the
  DomTreeUpdater path of UpdateAnalysisInformation: Insert/Delete updates instead of DT->splitBlock).
- LNICM: a loop pipeline with only `lnicm` runs the adaptor in LoopNestMode (top-level loops only); `lnicm` in a mixed
  pipeline runs on the outermost loop of the current one (LoopPassManager::runWithLoopNestPasses).
- Remaining unit failures need other passes (gvn, loop-deletion, loop-unroll, simple-loop-unswitch, reassociate,
  loop-simplifycfg, early-cse<memssa>, make-guards-explicit, loop-sink (needs BlockFrequencyInfo)), plus
  `--enable-knowledge-retention` (salvageKnowledge / AssumeBundleBuilder, not ported).
- Fail loudly: sinking a call that has a funclet bundle or into a funclet (needs a funclet bundle added).
- Sweeps (every round-tripping file): `licm`, `loop-mssa(licm)`, `loop-mssa(lnicm)`, `licm -licm-control-flow-hoisting=1`,
  `loop-mssa(loop-rotate,licm)` all identical (2 loop-rotate loud failures). Rerun after touching LICM, MemorySSA or
  the updater, also with `print<memoryssa>` after it (`--analysis --extra=-verify-memoryssa`).
- Trap: LICM re-reads `L->getLoopPreheader()` in hoistArithmetics and promotion (ControlFlowHoister replaces the
  preheader); only the runOnLoop guard uses the original one.
- Perf (x64, tests/perf/scaling/loops-many, `opt -passes=licm`): 5.8x LLVM CPU at n8000 (parse/print dominate),
  fitted k 1.42 vs LLVM 1.18 (both in the "too little work" range). Value-handle RAUW/deletion scans every live handle
  of the current updater call; fine for loop bodies, a candidate if a huge function shows up.

## InstCombine (L1.instcombine.arith 68/115, bitwise 40/86 ::opt; DESIGN.md §11)

- Ported completely, in LLVM's order: the driver (InstructionCombining.cpp `prepareWorklist`/`run`/sinking/
  fixpoint verification), the shared binop folds, InstCombineAddSub.cpp (incl. FAddCombine and the FP visitors),
  InstCombineNegator.cpp, InstCombineMulDivRem.cpp (int and FP), the integer half of
  InstCombineSimplifyDemanded.cpp, `convertOrOfShiftsToFunnelShift`, `mergeStoreIntoSuccessor`.
- **Bitwise (L1.instcombine.bitwise 53/86 ::opt, arith 78/115)**: InstCombineAndOrXor.cpp (ic_andorxor.jai) and
  InstCombineShifts.cpp (ic_shifts.jai) are ported completely, in LLVM's order, plus the Local.cpp
  recognizeBSwapOrBitReverseIdiom/collectBitParts that visitOr needs. A function-by-function comparison of every
  InstCombine test (only functions using int binops/icmp) and a random differential fuzzer (~40k straight-line
  functions over and/or/xor/shifts/add/sub/icmp, scalar and `<2 x i8>` with poison lanes) show no difference left
  that comes from these files. The remaining bitwise failures need the cast visitors (`zext (trunc X)` -> `and`,
  `trunc (lshr X, C) to i1` -> bit test, canEvaluateTruncated), the call visitor (fshl/fshr amount folding,
  `range` on ctpop/cttz, umin/umax, is.fpclass -> fcmp), vector ops (shufflevector/extractelement/bitcast) and
  foldVectorBinop's unshuffleConstant. Tools: `python3 impl/jai/tools/ic_funcdiff.py <files>` (per-function
  LLVM-vs-us comparison of the functions whose bodies only use ported opcodes; edit its `PORTED` set as visitors
  land) and `python3 impl/jai/tools/fuzz_bitwise.py SEED COUNT`; rerun both after touching these files.
  Fail loudly: getInsertionPointAfterDef of invoke/callbr (freelyInvert),
  replaceUsesWithIf with a constant user.
- **Partial visitors** (ic_misc.jai: their comments say where they stop): casts (commonCastTransforms; zext/sext/trunc/[su]itofp flag folds), call (InstSimplify +
  nounwind inference), phi, gep, load, freeze, extractvalue, vector ops (InstSimplify only), terminators (ret,
  unreachable, br, condbr complete; switch not at all). A fold missing from these silently does not fire, so most
  arith tests that still fail do so because of folds in those files (select/cast/call canonicalizations).
- Fail loudly (grep `not supported yet` in ic_*.jai): sin/cos -> tan, convertFSqrtDivIntoFMul, `!annotation`
  metadata, transformCallThroughTrampoline, transformConstExprCastCall of an invoke, gc.statepoint, ptrauth.
  (SimplifyDemandedFPClass, LowerDbgDeclare, debug-user sinking/salvaging, visitAtomicRMWInst and the call half of
  transformConstExprCastCall are ported now: see "InstCombine: FP classes, debug info, per-function sweep".)
- Remaining arith failures that are not about other visitors: `sdiv-1` (cgscc inline), `storemerge-dbg`
  (debugify), `fptoui-of-fdiv` (ppc_fp128 folding), `sub-gep` (scalable GEP strides), `simplify-demanded-fpclass-fdiv`,
  `fsqrtdiv-transform`.
- `instcombine` runs a second iteration and fails like LLVM (`did not reach a fixpoint`) if it changes anything;
  with this partial port that usually means a missing fold that would have revisited an instruction in iteration 1
  (fold-vector-zero.ll: the unported `icmp slt (add X, C), C2` fold is what makes LLVM revisit and infer `nsw`).
- The Negator records its instructions through `negator` (global pointer) in `icb_insert`; anything that builds
  while it runs must go through `icb_*`.
- Shared changes: Simplify_Query has `dc: *Dom_Cond_Cache` (analysis_base.jai), used by computeKnownBitsFromContext,
  isKnownToBeAPowerOfTwo, isKnownNonEqualFromContext and computeKnownFPClassFromContext like LLVM; InstSimplify does
  not set it. `cl::opt`s: `-instcombine-code-sinking`, `-instcombine-lower-dbg-declare`,
  `-instcombine-max-sink-users`, `-instcombine-maxarray-size`, `-instcombine-negator-enabled`; `-mtriple X` (space
  form) is accepted.
- Perf (x64 build, tests/perf/scaling/straightline): `opt -passes=instcombine` is ~21x (~33x with the and/or/xor/shift visitors, which add known-bits queries) LLVM's CPU time (parse
  alone 4.4x), scaling exponent 1.05 (LLVM 1.09): linear. The time is ValueTracking (computeKnownBits /
  ComputeNumSignBits with temp-allocating APInt ops, ~60% inclusive), not the combiner.
- Jai traps: `xx` is the auto-cast operator, not an identifier; `for < k: 0..n-1` iterates n-1 down to 0 (the
  reverse of what the range text suggests if you write `n-1..0`, which silently runs zero times).

## InstCombine compares (L1.instcombine.cmp 114/154: roundtrip 77/77, opt 37/77)

- `ic_compares.jai` ports InstCombineCompares.cpp completely (icmp and fcmp, every helper, LLVM's order). The
  remaining cmp/arith failures were triaged function by function: they need other visitors (select, and/or/xor,
  shifts, casts, calls incl. assume/copysign/fabs, phi, freeze, gep, shufflevector), e.g. `icmp-logical.ll` is
  and/or-of-icmps, `fcmp-*select*` is the select visitor. Only `icmp-gep.ll` fails loudly (emitGEPOffset with
  scalable strides).
- Differential fuzzing (not in the repo; generator idea): random functions of add/sub/mul/div/rem with flags feeding
  one icmp (i8..i32), and fadd/fmul/fdiv/fneg/fabs/fpext feeding one fcmp, compared with LLVM per function: all
  remaining differences were traced to unported visitors (shl canonicalization, `not` → sub, select of
  `sdiv 1, x`, fmul flag inference). Avoid power-of-two constants and `x op x` to keep the noise down.
- Shared changes: `Capture_Tracker` has an `ALLOCA_CMP` kind (foldAllocaCmp's CmpCaptureTracker);
  `const_integer_value` handles pointer types (inttoptr, folded); `fp_convert` reports overflow to infinity and
  underflow to zero as inexact (it said exact; LLParser and fcmp-of-fpext folds depend on it).
- Traps: the ICMP_*/FCMP_* constants are untyped, so `ifx c then ICMP_EQ else ICMP_NE` is s64 and does not convert
  to `u8` (write `cast(u8)` on the first branch). LLVM's `isSignTest(Pred&, C)` updates the predicate even when the
  caller's other condition then fails; foldICmpMulConstant keeps using the updated predicate.

## ScalarEvolution (L1.analysis.scev 504/505; DESIGN.md "ScalarEvolution")

- Files: scev.jai (nodes, uniquing, folding constructors, printing, std::stable_sort), scev_create.jai (getSCEV /
  createSCEV, PHIs, selects, GEPs, the rewriters, memoization bookkeeping), scev_range.jai (ranges, constant
  multiples, no-wrap inference), scev_btc.jai (trip counts, exit limits, values at scopes, constant evolution,
  quadratic solvers, howFarToZero / howManyLessThans), scev_implied.jai (SimplifyICmpOperands, isKnownPredicate,
  isImpliedCond and helpers), scev_guards.jai (dispositions, loop finiteness, LoopGuards), scev_pred.jai (SCEV
  predicates, convertSCEVToAddRecWithPredicates, createAddRecFromPHIWithCasts), scev_update.jai (forget*, value
  handles), scev_print.jai (analysis result, printer, verify, cl::opts), scev_aa.jai, loop_nest.jai, iv_users.jai.
- The one missing check is `loop(indvars),print<scalar-evolution>` (IndVarSimplify is not ported).
- Sweeps (tools/sweep.py --analysis over ~7780 files, all identical except LLVM diagnostics lines and ValueTracking
  gaps (pdep/pext/ucmp known bits, extractelement of scalable splats)): `print<scalar-evolution>`,
  `loop(loop-rotate),print<scalar-evolution>`, `print<scalar-evolution>,loop(loop-rotate),print<scalar-evolution>`
  (checks that the forget* calls leave the cached SE exactly like LLVM's), `...,verify<scalar-evolution>`,
  `print<loopnest>`, `loop(print<iv-users>)`, `aa-eval -aa-pipeline=scev-aa -print-all-alias-modref-info`.
  Rerun them after touching any scev file or any pass that runs with a ScalarEvolution.
- verify<scalar-evolution> checks the bookkeeping invariants only; LLVM's recomputation in a second
  ScalarEvolution is not ported (it can only abort, which LLVM never does on a valid test).
- Not ported (fail loudly or unreachable from the printers): ScalarEvolutionExpander, PredicatedScalarEvolution
  (getAsAddRec, addPredicate), SCEVUnionPredicate, rewriteUsingPredicate, getLoopInvariantPredicate /
  getLoopInvariantExitCondDuringFirstIterations, isKnownMultipleOf, canReuseInstruction, SCEVUnknown with a null
  value after deletion is never printed. -scalar-evolution-use-expensive-range-sharpening fails loudly when the
  constant max trip count is unknown (LLVM reads the type of SCEVCouldNotCompute there).
- The AssumptionCache: LLVM never invalidates it (AssumptionCache::invalidate returns false); ours isn't either
  (only fam_clear drops it), so the SE, LVI, MemorySSA and DemandedBits all keep pointing at the one cache.
- Perf (x64 build, print<scalar-evolution>): ~8-10x LLVM on tests/perf/scaling/loops-many (n500 1.0 s vs 0.12 s,
  n2000 47 s vs 4.8 s), the same super-linear growth as LLVM (loop guards collect every dominating exit condition of
  the 500 preceding loops into umin chains; GroupByComplexity's grouping is quadratic in LLVM too). The constant
  factor is the x64 backend plus Table lookups. (Modules with thousands of functions were dominated by the printer
  re-running process_module per function; fixed in print_util.jai, see "Alias analysis and MemorySSA".)
  loop-rotate now gets a ScalarEvolution from the loop PM: `perf 'tests/perf/scaling/loops-many/*'` k = 1.04
  (LLVM 1.11). No @perf benchmark times SCEV itself.
- Traps: `return f()` with several results, `for < i: a..b` order (gnu_merge_adaptive), Table key types, untyped
  ICMP_* constants in `ifx` (write `cast(u8) ICMP_EQ`), procedure-name collisions (`Select_Pattern`, `is_const_int`,
  `block_unique_successor`, `icmp_is_lt` existed already). value_tracking2.jai's `block_single_successor` has
  getUniqueSuccessor semantics; loop_nest.jai has the exact getSingleSuccessor (`block_get_single_successor`).

## InstCombine select and phi (L1.instcombine.select 76/98: roundtrip 49/49, opt 27/49)

- `ic_select.jai` ports InstCombineSelect.cpp completely, in LLVM's order. Helpers from other LLVM files that it
  needed and that are now shared: SimplifyDemandedVectorElts (`ic_simplify_demanded_vector_elts`, ic_demanded.jai;
  the X86 target intrinsic hook fails loudly), the FP half of matchSelectPattern + lookThroughCast/CastOp
  (`match_select_pattern_cast`, `match_decomposed_select_pattern_full`, value_tracking2.jai; plain
  `match_select_pattern` now also recognizes fcmp min/max), CondContext (`Simplify_Query.cc`, `Cond_Context`;
  dropped at every phi recursion like `getWithoutCondContext`), canIgnoreSignBitOfNaN.
- Fixed on the way: `const_is_element_wise_equal` (isElementWiseEqual) accepted non-constant/scalar operands and
  built constant expressions over instructions (corrupted use lists); hasPoisonGeneratingFlags of ctlz/cttz/abs
  with `i1 true`; dropUBImplyingAttrsAndMetadata now strips noundef/dereferenceable(_or_null) from calls.
- Remaining select failures were triaged: they need visitPHINode (phi of i1 constants → branch condition, then
  foldSelectToPhi), visitCall (min/max canonicalization, ctpop/ctlz range attributes), casts (trunc/zext/sext),
  GEP canonicalization (`gep i8`), shufflevector/extract/insertelement visitors, and the shift/and folds.
- Sweep (`sweep --passes instcombine`) vs main before this port: 168 files went differs→identical, 0 new silent
  mismatches except minmax-fold.ll (failed→differs: now runs, still differs elsewhere); 7 differs→failed (loud: X86
  SimplifyDemandedVectorElts intrinsics, unshuffleConstant, a fixpoint in assume-icmp-null-select.ll).
- `ic_phi.jai` ports InstCombinePHI.cpp completely (visitPHINode and every helper, LLVM's order). Shared pieces
  added there: `combine_metadata_for_cse` (Local.cpp combineMetadata; getMostGeneric{Range,AliasScope,NoFPClass,
  AlignmentOrDereferenceable}, MDNode::intersect, TBAA via tbaa_most_generic; merging !mmra/!prof/!memprof/
  !callsite/!llvm.access.group/!captures/!callee_type fails loudly; DIAssignID: merge_di_assign_id), `erase_unlinked_inst` (`delete I`).
  SliceUpIllegalIntegerPHI sorts its records stably (LLVM's array_pod_sort = qsort; glibc sorts small arrays by
  insertion sort). Sweep after the phi port: no file regressed from identical; 5 more fail loudly (2 fixpoint
  differences that need other visitors, !annotation, !mmra, !llvm.access.group).

## InstCombine casts, calls, X86 intrinsics (L1.instcombine.cast 29/40 ::opt; DESIGN.md §11)

- `ic_casts.jai` ports InstCombineCasts.cpp completely (LLVM's order); `ic_calls.jai` ports InstCombineCalls.cpp
  except the parts listed below; `ic_x86.jai` ports X86InstCombineIntrinsic.cpp completely (the 256-case
  ternary-logic table was generated from the C++ switch by a throwaway Python script: rerun the idea, don't hand-edit).
  Effect on the unit counts (::opt): cast 15→29/40, select 27→44/49, cmp 59→72/77, arith 78→96/115,
  bitwise 53→69/86; InstCombine directory 745→1290/1635, InstCombine/X86 1→51/55.
- Sweep `--passes instcombine` vs main before this work: identical 3603→6332 (also includes the memory unit's
  work landing meanwhile), no identical→differs; 20 identical→failed are loud X86-target or other fail-loud paths
  that the new code now reaches (gc.statepoint, ptrauth callee folds).
- Not ported in InstCombineCalls.cpp (fail loudly where they would act): `optimizeModularFormat`, the transform half of `transformConstExprCastCall` (the bail-outs
  are ported, so calls to declarations with a different prototype are fine), `transformCallThroughTrampoline`,
  ptrauth folds, `gc.statepoint`, `experimental.vp.reverse`, the ARM/AArch64/Hexagon intrinsic cases and every
  non-x86 TTI::instCombineIntrinsic (fails loudly only when the module triple selects that target),
  objectsize with `dynamic=true` (left alone: ObjectSizeOffsetEvaluator is not ported), AAMDNodes::adjustForAccess
  of `!tbaa`/`!tbaa.struct` in SimplifyAnyMemTransfer.
- Shared changes: the `ptrmask` case of SimplifyDemandedUseBits (ic_demanded.jai) and the x86 target hooks there;
  visitReturnInst uses `ic_simplify_non_null_operand`; `intrinsic_ids.jai` gained stacksave/va_*/matrix/trampoline/
  ptrauth ids; canBeCastedExactlyIntToFP moved from ic_compares.jai to ic_casts.jai.
- Traps: Jai `for k: 0..n-1` with an unsigned `n == 0` runs 2^32 times — cast loop bounds to s64; `ifx` cannot
  pick between two multi-value calls; several helpers already existed under the same name in other agents' files
  (icb_fabs, pm_extract_value_idx, call_param_align, icb_vector_splat, ...): grep `^name ::` before adding one.

## InstCombine memory, GEPs, vector ops (L1.instcombine.memory 102/102 roundtrip, 56/102 ::opt; DESIGN.md §11)

- Ported completely, in LLVM's order: InstCombineLoadStoreAlloca.cpp (ic_loadstorealloca.jai),
  InstCombineVectorOps.cpp (ic_vectorops.jai), and the remaining InstructionCombining.cpp visitors (ic_combining.jai:
  GEP, alloc sites, free, switch, extractvalue, landingpad, freeze; foldVectorBinop with unshuffleConstant, reverse,
  vp.reverse, splice and vector.insert in ic_binop.jai). Shared analyses added for them: loads.jai (Loads.cpp:
  isDereferenceableAndAlignedPointer incl. assume bundles, isSafeToLoadUnconditionally, FindAvailableLoadedValue with
  BatchAA; Value::canBeFreed, willNotFreeBetween, isBitOrNoopPointerCastable, isIdenticalToWhenDefined) and
  memory_builtins.jai (MemoryBuiltins.cpp: allocation tables with families, getAllocSize with the visitor's Mapper,
  ObjectSizeOffsetVisitor in all 4 modes incl. load tracking through AA, ObjectSizeOffsetEvaluator for dynamic
  `llvm.objectsize`, lowerObjectSizeCall; ValueTracking's getConstantDataArrayInfo/GetStringLength).
  The older tables in inst_props.jai/basic_aa.jai/aa.jai now use these.
- The 46 failing memory tests are almost all calls: LibCallSimplifier (mem*/str* families, `__*_chk`), nonnull/
  dereferenceable call-argument inference in visitCallBase, memcpy/memset folds that need AAMDNodes::adjustForAccess;
  plus `debugify` (storemerge-dbg), `-instcombine-lower-dbg-declare=0` (alloca-cast-debuginfo) and InstSimplify's
  "load folding through scalable types" (load-store-forward).
- Sweep `--passes instcombine` vs main before this work (a0f750d): identical 3716→6744, no identical→differs,
  1 identical→failed (gc.statepoint, a calls path). Remaining loud failures in these areas: LowerDbgDeclare
  (27 files, needs Local.cpp LowerDbgDeclare + RemoveRedundantDbgInstrs), the ptrauth `llvm.protected.field.ptr`
  load/store folds, TargetExtType vector elements.
- Fixed on the way (shared code): `create_shuffle`, `create_extract_value`, `icb_insert_value` copy their index
  arrays first (`shuffle_mask(sv)`/`inst_indices(i)` are views into `ir.u32_pool`; appending to the pool while
  reading such a view produced garbage masks); `ic_take_name` is a no-op on constants (LLVM's getSymTab fails, the
  source keeps its name — a folded OptimizeOverflowCheck result got named `%x`); constant-folding GEPs with a
  scalable source type is refused (isSupportedGetElementPtr); emitGEPOffset handles splatted scalar indices and
  scalable strides (CreateTypeSize: vscale * min, nuw); CommonPointerBase's no-wrap flags default to all();
  has_poison_generating_flags no longer reads `inst()` of a constant expression.
- Tools: `tools/ic_funcdiff.py` (PORTED now includes the memory/vector/cast opcodes; calls are still excluded)
  found the u32_pool bug (masks like `<3, 31721, 2, 0>`); 53 function diffs remain in InstCombine, none in these files.
- Traps: `type_info` is a reserved identifier; `xx` likewise; `for e: 0..n-1` with `n: u32 == 0` (empty structs)
  loops forever; Jai `cast(u32)` of a -1 mask element fails the bounds check — use `cast,no_check`.

## Library calls: TargetLibraryInfo, BuildLibCalls, LibCallSimplifier, inferattrs (DESIGN.md §11)

- `tli.jai` ports TargetLibraryInfo.cpp/.h (everything but the vector-library tables) and the Triple.cpp pieces it
  needs (parse, normalize, OS/environment versions, the is*() predicates). The LibFunc enum, names and signatures
  are generated: `python3 impl/jai/gen/gen_tli.py > impl/jai/src/gen_tli.jai` (from TargetLibraryInfo.td), the
  Triple OS/environment/vendor tables by `gen/gen_triple.py` (TripleName.def). Rerun both after an LLVM bump.
  `tli_for(f)` is the per-function result (no-builtins / no-builtin-<f>, cached for the run like LLVM, which never
  invalidates it); the baseline is built once from `ir.triple` plus `-disable-simplify-libcalls`,
  `-disable-builtin=`, `-enable-builtin=`. The old ad-hoc TLI helpers (`tli_available`, `tli_has`,
  `tli_valid_proto`, `mb_tli_knows`, `tli_lib_func_of_call`, `math_libfunc`) now delegate to it.
- `-vector-library=` is not ported (unknown flag, fails loudly); nothing in InstCombine asks for mappings.
- `build_lib_calls.jai` = BuildLibCalls.cpp (complete); `simplify_lib_calls.jai` + `simplify_lib_calls2.jai` =
  SimplifyLibCalls.cpp (LibCallSimplifier + FortifiedLibCallSimplifier, complete except: the iprintf /
  __small_printf `CI->clone()` rewrites (XCore/TCE/Emscripten triples only) fail loudly;
  of the optimization remarks only strlen(select)'s is emitted, the only one LLVM has). `value_tracking_strings.jai`: getConstantDataArrayInfo, getConstantStringInfo,
  GetStringLength, isOnlyUsedInZero(Equality)Comparison (the single copy: memory_builtins.jai had a second one).
  Wired in as `ic_try_optimize_call` (ic_calls.jai, tryOptimizeCall). `optimizeModularFormat` fails loudly.
- The simplifier builds with InstCombine's builder (`icb_*`). Differences from icb_* that matter: LLVM's
  CreateIntrinsic constant-folds all-constant calls without inserting a declaration, CreateUnary/BinaryIntrinsic
  insert the declaration first and then fold (`lcs_intrinsic`, `lcs_unary_intrinsic`, `lcs_binary_intrinsic`;
  the shared `icb_intrinsic` doesn't fold at all, `icb_unary/binary_intrinsic` fold without declaring — a debt of
  ic_core.jai left alone). Default operand bundles: while a call is simplified `ic.default_bundles_src` is set and
  `icb_insert` rebuilds every new call with that call's bundles (`call_with_default_bundles`).
- `inferattrs` (pass_inferattrs.jai, a module pass) = InferFunctionAttrs.cpp + Local.cpp inferAttributesFromOthers;
  L1.analysis.aa is COMPLETE with it.
- `normalize_triple` (parser.jai, `-mtriple`) is now the real Triple::normalize: `x86_64-linux-gnu` becomes
  `x86_64-unknown-linux-gnu`, `x86_64` stays `x86_64`.
- New functions (getOrInsertFunction, intrinsic declarations) are created in the DataLayout program address space.
- Sweep `--passes instcombine` vs main before this work: identical 6724 -> 7470, differs 804 -> 81, no
  identical->differs. Every remaining silent InstCombine-directory diff is outside the libcall code (fmul/fpext
  flag inference = SimplifyDemandedInstructionFPClass, is.fpclass canonicalization, vector folds, ...). Libcall
  tests that still fail loudly: modular-format,
  fputs-opt-size (`require<profile-summary>`), constant-fold-next* (isMathLibCallNoop of nextafter).
- Perf: no benchmark has library calls; straightline instcombine unchanged.

## Procedure-typed parameters that remain (audited for the "no hand-rolled vtables" rule)

No struct has a procedure-pointer field and there are no procedure-pointer tables (the SCEV `Sc_Rewriter.hook` and
`Sc_Visitor.follow/is_done` were the last; they are now `kind` enums, see DESIGN.md). What is left are plain
predicate/comparator parameters that mirror an LLVM `function_ref`, lambda template or function pointer at a single
call, not an interface with subclasses: PatternMatch predicates (`pm_int_pred`, `pm_apint_pred`, `pm_fp_pred`,
`pm_int_pred_arg`, `const_fp_all`), `phi_remove_incoming_if` (removeIncomingValueIf), `ic_remove_trivially_empty_range`,
`handle_guaranteed_{well_defined,non_poison}_ops` (function_ref Handle), `mvt_list`, the `gnu_stable_sort` comparator
(std::stable_sort's Compare) and `Host_Fn1/2` (ConstantFoldFP's `double (*NativeFP)(double)`).

## X86 TTI and print<cost-model> (L1.analysis.cost-model COMPLETE; DESIGN.md "Target cost model")

- Files: `tti.jai` (TargetTransformInfo / CostModel.cpp: `Tti`, `tti_get(f)` per-function subtarget cache,
  `tti_instruction_cost`, shuffle-mask predicates `svm_*`, cl::opts `-mcpu -mattr -cost-kind
  -intrinsic-cost-strategy -predictable-branch-threshold -costmodel-reduxcost`, opt's `-mcpu/-mattr` function
  attributes), `tti_x86.jai` (arith/cast/cmp-select/scalar memory/intrinsic tables, addressing modes),
  `tti_x86_vec.jai` (shuffles, insert/extract, scalarization overhead, replication, vector memory ops, masked and
  gather/scatter memory intrinsics, isLegal* queries), `tti_intrinsics.jai` (BasicTTI getIntrinsicInstrCost /
  getTypeBasedIntrinsicInstrCost, reductions), `x86_lowering.jai` + generated `gen_x86_lowering.jai`
  (TargetLoweringBase type legalization and operation actions), generated `gen_x86_tti.jai` (all cost tables,
  CPUs and feature implications). Regenerate with `python3 impl/jai/gen/gen_x86_tti.py > ...` /
  `gen_x86_lowering.py`; never hand-edit the gen files.
- Cost is `s64` with `COST_INVALID`; always combine with `cost_add`/`cost_mul` (raw `*` on an Invalid cost
  overflows silently).
- Still failing loudly: VP intrinsics, strided/histogram/vector.match/active.lane.mask costs, cttz.elts on
  scalable vectors, multiple-result vector libcalls (modf/sincos), MMRA combine with >1 tag per side,
  getInterleavedMemoryOpCost / getIntImmCost* / getAddressComputationCost (no pass needs them yet).
- Sweep `--passes 'print<cost-model>' --analysis`: 7750/7753 identical; the 3 left were stderr ordering/IR-reader
  issues, fixed after the sweep (UpgradeDebugInfo warning, verifier message, metadata renumbering after stripping).

## SimplifyCFG (L1.simplifycfg 288/289 ::opt, roundtrip 289/289)

- Files: `pass_simplifycfg.jai` (options, cl::opts, value-equality folding), `pass_simplifycfg2.jai` (hoist,
  sink, speculate, threading, two-entry phis, FoldBranchToCommonDest, conditional faulting),
  `pass_simplifycfg3.jai` (simplifyOnce driver, tail merging, `simplifycfg_run`), `pass_simplifycfg_switch.jai`
  (switch transforms, lookup tables, invokes, EH, stores), `scfg_util.jai` (ProfDataUtils, switch API, eager DTU,
  attribute intersection, MMRA), `local_utils.jai` (Local.cpp helpers: ConstantFoldTerminator,
  removeUnreachableBlocks, changeToCall, hoistAllInstructionsInto, `block_splice` with LLVM's debug-record splice
  rules, `inst_insert_before_adopt`).
- The only failing test is nomerge.ll (`-O1` pipeline). unreachable_assume.ll passes now that LibCallSimplifier
  folds `abs`.
- Sweeps: `--passes simplifycfg` 7753/7754 identical (1 loud: gc.relocate dereferenceability);
  `--passes 'debugify,simplifycfg'` 0 differs / 0 bad-ir (2 loud).
- Perf (tests/perf/scaling, `-passes=simplifycfg`): 3.3x-5x LLVM's time; growth k=1.35 (diamonds) / 1.24
  (switch) vs LLVM's ~1.1. The quadratic `unique_successors` on big switches is fixed; what remains is spread over
  hashing (md_kind_id string lookups, set_name uniquing, md_value_deleted on every erase), no single hotspot.
- Debug-record rule to remember: an instruction inserted at `I->getIterator()` adopts `I`'s records
  (`insert_at_position(.., head=false)`); `getFirstInsertionPt()`/`begin()` carry the head bit and insert in
  front of them. Most simplifycfg debug-info mismatches were a wrong head bit.

## Debug info utilities (debugify, salvage, dbg.declare lowering)

- Files: `pass_debugify.jai` (Debugify.cpp synthetic mode: `debugify`, `check-debugify`, `-enable-debugify`,
  `-debugify-level/-quiet/-atoms`; the DIBuilder calls it makes are inlined as `di_get` rows), `salvage_debug.jai`
  (Local.cpp salvageDebugInfo / salvageDebugInfoImpl / replaceAllDbgUsesWith / LowerDbgDeclare, BasicBlockUtils
  RemoveRedundantDbgInstrs, the `redundant-dbg-inst-elim` pass, DIExpression appendOffset / appendOpsToArg /
  prependOpcodes / append / appendToStack / appendExt / foldConstantMath, DbgVariableRecord location edits).
  `-strip-debug` is opt's StripDebugInfo after parsing (pass_simplifycfg.jai owns the flag).
- Use `dbgr_set_raw_location` / `dbgr_replace_variable_location_op` / `dbgr_add_variable_location_ops` /
  `dbgr_set_kill_location` to change a record's location: they keep the value -> records index and the
  "tracking stamp" (MetadataTracking's use-map index, which orders findDbgUsers) right. A new DIArgList is made with
  `di_arg_list_get` (it gets a tracking stamp for findDbgUsers' arg-list order).
- `md_value_rauw` keeps the old ValueAsMetadata row as an alias of the new value's row when that one already exists
  (`vam_aliases`): records keep their Md_Id, and a later RAUW/deletion of the new value updates both. Without it a
  record pointed at a dead value (`<badref>`).
- Head bits: LLVM iterators from `getFirstInsertionPt`, `getFirstNonPHIIt`, `BasicBlock::begin()` and
  `getInsertionPointAfterDef` insert *before* the records at that position; `I->getIterator()` / `Instruction*`
  positions adopt them (`insert_at_position(.., head)`, `ic_link_before(.., head)`, `irb_set_at(.., head)`).
  `moveBefore` (not Preserving) leaves the moved instruction's records behind: `inst_move_before_dbg`.
  `split_basic_block(.., head=false)` leaves the split point's records in the old block on the new branch.
- Sweeps after this work (`debugify,<pass>` vs LLVM, ~7600 files): dce/adce/bdce/sroa/mem2reg/lcssa/instsimplify 0
  silent; instcombine 89 differs, all of which also differ without debugify except ~11 (DIArgList record order after
  sinking: LLVM re-tracks an arg list when one of its values is RAUW'd onto an existing ValueAsMetadata, our
  stamps approximate that; debug locations of a few folds).

## InstCombine: FP classes, debug info, per-function sweep

- `ic_demanded_fp.jai` ports the FP half of InstCombineSimplifyDemanded.cpp completely (SimplifyDemandedFPClass,
  SimplifyDemandedUseFPClass, SimplifyMultipleUseDemandedFPClass, SimplifyDemandedInstructionFPClass and their
  helpers); it runs for `nofpclass` returns (visitReturnInst) and at the end of visitFMul. `ic_atomicrmw.jai` is
  InstCombineAtomicRMW.cpp. transformConstExprCastCall is ported for calls (invokes fail loudly).
- `sweep --per-function --passes instcombine`: 147 -> 12 differs (69329 identical of 69711). Fixed on the way:
  FPClassTest masks written `~cast(u32) FC_NAN & FC_ALL_FLAGS` (Jai's cast swallows the whole `&` expression: use
  `fc_not`), `Builder.Insert(I)` clearing an unlinked instruction's name, canRewriteGEPAsOffset's PHI-user check
  (a no-op in LLVM), m_SpecificInt(APInt) is APInt::isSameValue, OverflowTracking::applyFlags in
  foldBinopWithRecurrence, assume-align on ptradd, powi(2.0 splat), known bits of llvm.pext/pdep, call-site-only
  getParamDereferenceableBytes, memset forwarding's `APInt::ult(uint64_t)`, Negator zext-of-signbit poison lanes,
  visitMul's m_CheckedInt over vector divisors.
- Remaining per-function differs: modref/BasicAA load forwarding, ctor-memset (store to addrspacecast constant),
  icmp-shr/select/trunc/and-or poison-lane folds, objectsize of huge allocas, active.lane.mask, ppc_fp128 copysign,
  ldexp(intmin) metadata; loud: gc.statepoint, ptrauth, trampolines, nextafter folding, `!annotation`.
- `pm_specific_int_ap` allows poison lanes although LLVM's m_SpecificInt(APInt) doesn't: two callers depend on that
  (and-or-icmp-const-icmp, unsigned-add-lack-of-overflow-check) and should use an allow-poison matcher instead.

## DSE and MemCpyOpt (L1.dse COMPLETE 83/83, L1.memcpyopt COMPLETE 56/56)

- Files: `pass_dse.jai` (DeadStoreElimination.cpp, DSEState as `Dse`), `pass_memcpyopt.jai` (MemCpyOptimizer.cpp,
  `Mco`), `assume_builder.jai` (salvageKnowledge for `-enable-knowledge-retention`; only the AC = DT = null form DSE
  uses; every other pass fails loudly with that flag, see `knowledge_retention_check`).
- Shared pieces added: EarliestEscapeAnalysis with CycleInfo (`Aa_Query.ee_ci`; DSE builds `EA(DT, nullptr, &CI)`, so
  capture-before queries use CFG.cpp's cycle-aware reachability: `is_potentially_reachable_*_ci`), one EEA cache shared
  by several BatchAAs (`aa_query_new_sharing_ee`; MemCpyOpt's EEA_ lives for the whole run while every
  `BatchAAResults BAA(*AA, EEA)` has its own alias cache), `aa_is_must_alias_values` (isMustAlias(V1, V2) queries
  *precise(1)* locations, not beforeOrAfter: getting this wrong turns BasicAA's identical-GEP MustAlias into MayAlias),
  `is_bytewise_value`, `value_pointer_offset_from` (Value::getPointerOffsetFrom), `combine_aa_metadata`,
  `ci_exit_blocks` / `ci_top_level_parent`, `mi_dest` / `mi_source` (getDest/getSource strip pointer casts, incl.
  all-zero GEPs; getRawDest does not), `call_param_only_reads` now honours operand bundles instead of failing.
- Fixed on the way: `dt_find_nearest_common_dominator_inst` (FindEarliestCapture) asserted on unreachable blocks; LLVM
  returns the other instruction first.
- Sweeps (whole-file and `--per-function`, ~7750 files / ~69800 functions): `dse`, `memcpyopt`, `memcpyopt,dse`,
  `dse -enable-knowledge-retention`: 0 differs, 0 bad-ir (per-function: 2 loud ppc_fp128 parser failures);
  `dse,print<memoryssa>` and `memcpyopt,print<memoryssa>` (MemorySSA updates): identical except
  GlobalsModRef/pr12351.ll, which differs with plain `print<memoryssa>` too (debug-info version warning).
- Perf (no @perf benchmark times these passes; x64 build, `-disable-output`): sqlite3.ll dse 3.4 s (parse 0.97 s;
  LLVM 0.45 / 0.28 s), memcpyopt 1.5 s (LLVM 0.35 s); tests/perf/scaling/allocas n2000 -> n8000 dse 0.33 -> 0.99 s,
  memcpyopt 0.16 -> 0.60 s: linear, like LLVM. The DSE pass itself is ~15x LLVM's, mostly BasicAA queries.
- Traps: LLVM 23's conditional branch is a separate opcode here (`.CONDBR`, not a 3-operand `.BR`); a `defer x = next`
  in a loop also runs on `break` (it moved MemCpyOpt's memset insertion point one instruction too far);
  `Retained_Knowledge` already exists in loads.jai (assume bundles), the builder's is `Ab_Knowledge`.
## GVN (L1.gvn 397/404: roundtrip 202/202, opt 195/202)

- Files: `pass_gvn.jai` (GVN.cpp: ValueTable, LeaderMap, load elimination with MemDep or MemorySSA, load PRE,
  scalar PRE, propagateEquality, dead blocks), `memdep.jai` (MemoryDependenceAnalysis.cpp; a `*Mem_Dep_Results`
  per GVN run, in temp), `vn_coercion.jai` (VNCoercion.cpp), `phi_trans_addr.jai` (PHITransAddr.cpp, moved out of
  memoryssa.jai; select-condition translation and translateWithInsertion added).
- `merge_block_into_predecessor` takes an optional `*Lazy_Dtu` (DomTreeUpdater::Lazy: updates and deleted blocks
  queued, `lazy_dtu_flush`); `eliminate_duplicate_phi_nodes_collect` is EliminateDuplicatePHINodes(BB, ToRemove).
- MemDep keeps one EarliestEscapeAnalysis query (`md.ee`) for its lifetime and every BatchAA shares it
  (`aa_query_new_sharing_ee`, from jai_dse): the cache staleness is observable (knowledge/llvm/gvn.md).
- GVN's MemorySSA path builds `EarliestEscapeAnalysis(DT, LI)` per load; ours has no LoopInfo/CycleInfo there
  (reachability is slightly less precise). No sweep difference came from it.
- Shared fixes: `type_is_scalable` handles target extension types (layout type); `value_can_be_freed` handles the
  `statepoint-example` GC; `-capture-tracking-max-uses-to-explore` is a cl::opt (`capture_tracking_max_uses`);
  `legalize_updates` sorted with an O(n^2) insertion sort (GVN's lazy merge batch of 6000 updates took 50 s on
  diamonds/n8000; now a merge sort, same order since keys are unique).
- `gvn_gep_collect_offset` is a faithful GEPOperator::collectOffset; `gep_collect_offset_map` (simplify_lib_calls.jai)
  treats splat vector indices as constants and doesn't bail on scalable types (left alone: its callers may rely on it).
- Remaining unit failures need other passes: mldst-motion (2, + memcpyopt), loop-simplifycfg (2), sccp,
  jump-threading, `default<O1>`.
- Sweeps (every round-tripping file): `gvn`, `gvn<memoryssa>`, `require<memoryssa>,gvn -verify-memoryssa`: 7745/7754
  identical, 0 differs, 9 loud (non-GVN: nextafter folding, frexp ranges, ppc_fp128, x86 hadd known bits, capture
  tracking through bundles); `gvn --per-function`: 69569/69778 identical, 0 differs, all loud failures non-GVN.
  `gvn<memoryssa>,print<memoryssa>` (analysis): 2 differences, both printer issues outside GVN (x86_fp80 snan
  printing in print_util, a debug-info warning's position).
- Perf (x64 build, `-passes=gvn -disable-output`): sqlite3.ll 5.6 s vs LLVM 0.46 s (parse alone 1.0 s);
  diamonds n2000/n8000 0.25/0.96 s (LLVM 0.06/0.20, linear); loops-many n2000/n8000 0.23/1.84 s (LLVM 0.05/0.13):
  k ~1.5 there, from PHITransAddr scanning all users of `%p` (thousands of GEPs) with a dominance query each — LLVM
  does the same scan but its dominance check is cheaper. No `@perf` benchmark times GVN.

## IndVarSimplify and SCEVExpander (L1.indvars 434/446: roundtrip 223/223, opt 211/223; L1.analysis.scev COMPLETE)

- Files: `scev_expander.jai` (ScalarEvolutionExpander.cpp + the SE queries it needs: canReuseInstruction,
  getStrengthenedNoWrapFlagsFromBinOp, getWiderType; Loop::getCanonicalInductionVariable,
  movementPreservesLCSSAForm, normalizeForPostIncUse, X86 getIntImmCostInst for the minsize cost), `simplify_indvar.jai`
  (SimplifyIndVar.cpp: SimplifyIndvar = `Siv`, WidenIV = `Widen_IV`), `pass_indvars.jai` (IndVarSimplify.cpp,
  LoopUtils' rewriteLoopExitValues, Local.cpp's RecursivelyDeleteDeadPHINode / DeleteDeadPHIs with TLI and
  MemorySSAUpdater, mustExecuteUBIfPoisonOnPathTo), `value_handles.jai` (WeakTrackingVH / TrackingVH),
  getLoopInvariantPredicate / getLoopInvariantExitCondDuringFirstIterations / evaluatePredicateAt at the end of
  scev_implied.jai.
- **Reusable SCEVExpander API** (for LSR, LoopUnroll runtime, LoopIdiom, LoopVectorize, LoopPredication):
  `x: Scev_Expander; sx_init(*x, "name", preserve_lcssa)`; `sx_expand_code_for_at(*x, s, ty, insert_before)`,
  `sx_expand_code_for(*x, s, ty)` (at the current point), `sx_set_insert_point`, `sx_clear_insert_point`,
  `sx_is_safe_to_expand(_at)`, `sx_is_high_cost_expansion(*x, exprs, l, budget, tti, at)`
  (`scev_cheap_expansion_budget` = `-scev-cheap-expansion-budget`), `sx_has_related_existing_expansion`,
  `sx_replace_congruent_ivs`, `sx_hoist_iv_inc`, `sx_get_iv_inc_operand`, `sx_find_insert_point_after`,
  `sx_is_inserted_instruction`, `sx_all_inserted_instructions`, `sx_erase_dead_instructions`, `sx_cleanup`
  (SCEVExpanderCleaner with ResultUsed = false), modes `sx_disable_canonical_mode`, `sx_enable_lsr_mode`,
  `sx_set_post_inc` / `sx_clear_post_inc`, `sx_set_iv_inc_insert_pos`, `sx_set_chained_phi`, `sx_clear`. The
  expander works on the global `se` (set it first) and uses se.dt / se.li. Not ported: the SCEVPredicate
  expansions (`sx_expand_code_for_predicate` fails loudly).
- Also reusable: `simplify_loop_ivs(l, li, dt, tti, *dead)` (simplifyLoopIVs, for LoopUnroll),
  `simplify_users_of_iv`, `create_wide_iv`, `rewrite_loop_exit_values`, `is_almost_dead_iv`,
  `must_execute_ub_if_poison_on_path_to`, `ivs_recursively_delete_trivially_dead(v, mssau)`,
  `ivs_delete_dead_phis(bb, mssau)`, `li_canonical_induction_variable`, `li_movement_preserves_lcssa_form`,
  `form_lcssa_for_instructions(..., phis_to_remove, inserted_phis)` (the optional outputs are new).
- **Value handles**: `vh_new(v) -> Vh`, `vh_get`, `vh_set`, `vh_release_all()` (the pass that creates handles
  releases them before returning; indvars_run does). replace_all_uses_with / erase_inst call vh_note_rauw /
  vh_note_erase. Plain WeakVH / AssertingVH need nothing (ids are never reused: check `vkind != .DEAD`).
- IRBuilder flavours: the expander's own `sx_create_*` (InstSimplifyFolder + remember the instruction);
  IndVarSimplify's `IRBuilder<>` is `Irb` (ConstantFolder); `irb_trunc_flags` = CreateTrunc with nuw/nsw.
  `new X(..., InsertBefore)` is `siv_insert_before` (adopts the position's debug records, then names).
- `-replexitval=unusedindvarinloop` fails loudly (needs InductionDescriptor::isInductionPHI with its ID).
- Remaining unit failures: loop-deletion (9), simple-loop-unswitch, inline + function-attrs
  (`-disable-nounwind-inference`).
- Sweeps (every round-tripping corpus file): `loop(indvars)` 7754/7754 identical; `--per-function` 69776/69778
  identical (2 loud: ppc_fp128 literal); `sroa,loop(loop-rotate,indvars)` 7747 identical, 0 differs (7 loud, all in
  SROA / loop-rotate); `sroa,instcombine,loop-mssa(loop-rotate,licm),loop(indvars)`: the 9 differences are the
  same as without indvars (InstCombine); with a trailing instcombine ~37 more files differ, all identical after
  indvars, so they are InstCombine bugs on post-indvars IR (lftr-promote.ll, pr28705.ll, LoopVectorize/*: worth a
  look for L1.instcombine). `print<scalar-evolution>` and `loop(indvars),print<scalar-evolution>` (analysis):
  3 differences left, none from SCEV/indvars: GlobalsModRef/pr12351.ll (debug-info warning position),
  InstSimplify/ConstProp/extractelement-vscale.ll (sign bits of an extractelement from a scalable splat: LLVM
  gives full-set), LoopVectorize/X86/int128_no_gather.ll (`'+mpx' is not a recognized feature` warning printed
  before instead of after the first printer header). uscmp.ll was fixed (call_range now intersects call site and
  callee like CallBase::getRange).
- Perf (x64 build, `-passes=sroa,loop(loop-rotate,indvars)` minus `sroa,loop(loop-rotate)`): loops n2000/n8000
  +0.25/+5.0 s (LLVM +0.02/+0.24), loops-many n500/n2000 +1.7/+61 s (LLVM +0.07/+4.2). LLVM is superlinear too
  (k ~1.9 / ~2.8) because computing each sequential loop's trip count walks every dominating loop guard
  (isBasicBlockEntryGuardedByCond up the predecessor chain); ours is k ~2.2 / ~2.6 with a much larger constant
  (isImpliedCond and range computations, temp APInt allocation). No `@perf` benchmark times indvars.

## LazyValueInfo, CVP, JumpThreading, BPI/BFI (L1.cvp, L1.jump-threading, L1.analysis.lvi, L1.analysis.bfi: COMPLETE)

- Files: `value_lattice.jai`, `lazy_value_info.jai`, `pass_cvp.jai`, `pass_jump_threading.jai`, `branch_prob.jai`,
  `block_freq.jai` (DESIGN.md "LazyValueInfo, CVP, JumpThreading, BPI/BFI"). Unit counts: cvp 104/104,
  jump-threading 194/194, analysis.lvi 6/6, analysis.bfi 64/64 (roundtrip + opt/analysis).
- Sweeps (every round-tripping file; LLVM vs us): `correlated-propagation` and `jump-threading` whole-file and
  `--per-function`: 0 differs, only loud failures from the ppc_fp128 parser gap; `jump-threading,print<lazy-value-info>`,
  `print<branch-prob>`, `print<block-freq>` (--analysis): identical except GlobalsModRef/pr12351.ll (the debug-info
  version warning every printer sweep shows). Rerun after touching LVI, CVP, JT, BPI/BFI, the lazy DTU, or the
  AssumptionCache invalidation rule.
- Shared changes: `Dtu` got a Lazy mode (scfg_util.jai, see DESIGN.md); `call_range` intersects call-site and callee
  `range` (CallBase::getRange); `contains_undef_element` no longer counts poison; `block_terminating_deoptimize_call`
  matches LLVM (no extra "returns the call" check); fam_invalidate never drops the AssumptionCache (LLVM never
  invalidates the AC; see knowledge/llvm/analysis-manager.md);
  `-verify-each` (verifier.jai) and `-aa-pipeline X` (space form) are accepted.
- Fail loudly: `-lvi-per-pred-ranges` (unknown flag), JumpThreading's SplitEdge through splitBlockBefore,
  key-instruction atom groups, trailing debug records after duplicating a block into its predecessor,
  ScaledNumber printing of numbers below 2^-120 (toStringAPFloat), `-use-iterative-bfi-inference` (unknown flag).
- Value::print in annotation writers: `value_print_isolated` / `printer_isolated_inst_to_string` (value_lattice.jai)
  save and restore the AsmWriter state (`W`, `print_state`, the annotation hooks) around a print with a fresh
  SlotTracker; reuse them for any printer that prints values from inside `print_function`.
- Perf (x64 build, `-disable-output`, no @perf benchmark times these passes): diamonds n2000/n8000 jump-threading
  0.20/0.86 s (LLVM 0.11/0.30; parse alone 0.23/0.82), CVP 0.36/0.98 s (LLVM 0.13/0.20); sqlite3.ll JT 2.3 s,
  CVP 1.3 s (LLVM 0.59/0.32, parse 1.7 s). Linear; a linear `isBBPendingDeletion` scan made JT quadratic on
  diamonds before `Dtu.deleted_set`.
- Jai traps met here: `cast(u64) x << 32` is `cast(u64) (x << 32)` (the cast swallows the whole binary expression:
  write `(cast(u64) x) << 32`) — it silently collapsed LVI's (block, value) stack keys; `0xFFFF_FFFF_FFFF_FFFF >> 4`
  on an untyped literal shifts a negative s64 (cast to u64 first); `return f()` with several results, `remove` is a
  reserved word, `for < k: a..b` order, names that already existed elsewhere (`clz64`, `ctz64`, `fn_entry_count`,
  `block_terminating_deoptimize_call`).
- jai_misc_tail (2026-12): the iterative inference (`-use-iterative-bfi-inference`, on for CS/probe sample
  profiles) is ported (`bfi_apply_iterative_inference`; SampleProfile/profile-correlation-irreducible-loops.ll);
  combineWeights' DenseMap and the irreducible-headers DenseSet now probe linearly like LLVM 23's DenseMap.

## Reassociate (L1.reassociate 159/164: roundtrip 82/82, opt 77/82)

- `pass_reassociate.jai` ports Reassociate.cpp completely (rank map, LinearizeExprTree, RewriteExprTree, NegateValue,
  OptimizeAdd/Mul/Xor/AndOrXor, factoring, BreakUpSubtract/Distribute, ConvertShiftToMul, the pair map and the
  CSE-local heuristic, `-reassociate-use-cse-local`), plus ValueTracking's `may_have_non_def_use_dependency`.
  RedoInsts (SetVector over a deque) is `Ra_Set` (array + tombstones + index table). EmitAddTreeOfValues' operands
  are WeakTrackingVHs (value_handles.jai), released at the end of the run.
- The 5 failing tests need early-cse (2) or inline (3). `-run-twice` is accepted as a no-op (knowledge/llvm/reassociate.md).
- Sweeps: `reassociate` whole-file 7754/7754, `--per-function` 69776/69778 (2 loud ppc_fp128 parser), `debugify,reassociate`
  and `reassociate,reassociate -reassociate-use-cse-local=false`: 0 differs.
- Perf (x64 build, `-disable-output`, no @perf benchmark times it): straightline n16000/n64000 0.23/0.87 s (LLVM
  0.035/0.16; parse+print alone 0.07/0.33): linear, the pass itself ~7x LLVM. sqlite3.ll +0.1 s over parsing.

## ConstraintElimination (L1.constraint-elimination COMPLETE 208/208)

- `pass_constraint_elimination.jai` ports ConstraintElimination.cpp except the reproducer
  (`-constraint-elimination-dump-reproducers` fails loudly) and remarks; `constraint_system.jai` ports
  ConstraintSystem.cpp (int64 checked arithmetic: `add_ov_s64`/`sub_ov_s64`/`mul_ov_s64`, reusable). The solver
  copies the system for every query; `cs_is_condition_implied` releases those temp allocations with a
  temporary-storage mark, so a function with thousands of checks doesn't keep every copy alive.
- `gep_operator_collect_offset` is GEPOperator::collectOffset for instructions *and* constant expressions
  (gvn_gep_collect_offset only handles instructions).
- Sweeps: `constraint-elimination` whole-file 7753/7754 and `--per-function` 69774/69778 (loud: x86 hadd known bits,
  ppc_fp128 parser), `debugify,…`, `sroa,…`, `-constraint-elimination-max-rows=3`: 0 differs;
  `constraint-elimination,print<scalar-evolution>` only shows the two known printer differences.
- Perf (x64 build, `-disable-output`, no @perf benchmark): diamonds n500/n2000/n8000 0.05/0.15/0.64 s (parse alone
  0.04/0.10/0.35; LLVM 0.03/0.04/0.12): linear. sqlite3.ll +0.3 s over parsing (LLVM +0.04 s).

## AggressiveInstCombine (L1.aggressive-instcombine COMPLETE 88/88)

- `pass_aggressive_instcombine.jai` ports AggressiveInstCombine.cpp completely (merged stores get
  mergeDIAssignID); `aic_trunc.jai` ports TruncInstCombine.cpp. Two TTI hooks live in the pass file
  (`tti_have_fast_sqrt`, `tti_allows_misaligned_memory_accesses`), as do `split_block_dtu` (SplitBlock's
  DomTreeUpdater path), `aa_tags_concat` (AAMDNodes::concat), `gep_operator_collect_offset` users and
  `irb_zext_or_trunc_any` (CreateZExtOrTrunc for any int/vector type).
- Shared changes: `Simplify_Query.no_tli_libcalls` (TLI == nullptr for ConstantFoldCall; `have_tli = false` is set by
  several callers that do pass a TLI in LLVM, so it could not be reused), `simplify_instructions_in_block(bb,
  use_tli)` (JT keeps the default), ConstantFoldLoadThroughBitcast returns null for a scalable load from a fixed
  constant instead of failing. `ra_has_one_use` became `value_has_one_use` (Value::hasOneUse: false for
  ConstantData, which has no use list in LLVM).
- Sweeps: whole-file 7753/7754 + per-function 69776/69778 (loud: ppc_fp128 parser), `-mtriple=x86_64-unknown-linux-gnu`
  and `debugify,…`: 0 differs.
- Perf (x64 build, `-disable-output`, no @perf benchmark): straightline n16000/n64000 +0.01/+0.1 s over parsing,
  sqlite3.ll +0.23 s (LLVM +0.02): linear.

## L1.loop-misc: LoopDeletion, LoopInstSimplify, LoopSimplifyCFG, LoopIdiomRecognize (+ LastRunTracking)

- Files: `pass_loop_deletion.jai` (LoopDeletion.cpp, LoopUtils' deleteDeadLoop / breakLoopBackedge,
  containsIrreducibleCFG on a LoopBlocksRPO), `pass_loop_instsimplify.jai` (+ the WeakTrackingVH-list form of
  RecursivelyDeleteTriviallyDeadInstructions with MSSAU: `recursively_delete_trivially_dead_list`),
  `pass_loop_simplifycfg.jai` (ConstantTerminatorFoldingImpl = `Ctf`), `pass_loop_idiom.jai` (`Lir`),
  `hash_recognize.jai` (HashRecognize: CRC detection + Sarwate table), `loop_access.jai` (the start of the LAA port:
  getPointersDiff, isConsecutiveAccess). `require<iv-users>` computes IVUsers every time (LLVM caches it per loop;
  recomputing only repeats memoized getSCEV calls).
- **LastRunTrackingAnalysis** (passes.jai `Fn_Analyses.lrt_instcombine`, Analysis_Kind `.LAST_RUN_TRACKING`):
  InstCombine is skipped when it already ran on the function and every pass since preserved everything. This was
  the cause of the ~37 extra differences of `...,loop(indvars),instcombine`: LLVM's indvars can change flags and
  still return PreservedAnalyses::all (knowledge/llvm/indvars-and-scev-expander.md). `-disable-last-run-tracking`.
  Any pass that wrongly returns PRESERVE_ALL after changing IR (or the reverse) now changes InstCombine's output.
- Loop passes in a module pipeline (`debugify,loop-idiom`) get their own function+loop adaptor (parse_module_pass).
- Unported corners, all loud: SplitEdge through splitBlockBefore in breakLoopBackedge (never hit in the corpus),
  LoopIdiom chains of more than 8 adjacent stores (SmallPtrSet iteration order) whose AA tags differ (equal tags:
  the order only feeds the tag merge and the deletion, so it is not observable); LoopSimplifyCFG with more than two
  dead successors uses insertion order where LLVM uses pointer order (DT child order only; sweeps identical).
- Sweeps (all identical except pre-existing loud failures and the pr12351.ll diagnostic): `loop(loop-deletion)`,
  `loop-mssa(loop-deletion),print<memoryssa>` (-verify-memoryssa), `loop(loop-instsimplify)`,
  `loop-mssa(loop-instsimplify)`, `loop(loop-simplifycfg)`, `loop-mssa(loop-simplifycfg)`, `loop(loop-idiom)`
  (also `-mcpu=corei7`, `-mtriple=x86_64 -mcpu=corei7 --per-function`, and `debugify,function(loop(loop-idiom),
  loop-mssa(loop-idiom))`), `sroa,loop(loop-rotate,indvars,loop-idiom,loop-deletion)`,
  `sroa,instcombine,loop-mssa(loop-instsimplify,loop-simplifycfg,licm),loop(loop-deletion)` (+ --per-function),
  `instcombine` whole-file and `--per-function`: 0 differs.
- Perf (x64 build, no `@perf` benchmark runs these passes; tests/perf/scaling/loops-many, `-disable-output`,
  minus `loop(loop-rotate)`): n500 loop-instsimplify / loop-simplifycfg ~+0.0 s (LLVM the same), loop-idiom and
  loop-deletion +0.8 s each (LLVM +0.03 s); all four at n2000 46.6 s vs LLVM 3.2 s. The time is ScalarEvolution's
  backedge-taken counts (loop guards of every preceding loop), the same superlinear cost as indvars above.
- Shared fixes on the way: li_make_loop_invariant moves with LLVM's moveBefore (debug records stay), opt no longer
  adds `"target-cpu"` for `-mcpu` on a triple-less module, dl_type_alloc_size computes arrays in bytes.

## LoopAccessAnalysis and PredicatedScalarEvolution (L1.analysis.laa COMPLETE 72/72 + tests/analysis/access-info)

- `loop_access.jai`: LAA (`Laa` = LoopAccessInfo, `Mdc` = MemoryDepChecker, `Rpc` = RuntimePointerChecking,
  `Access_Analysis`, `Eqc` = EquivalenceClasses<MemAccessInfo> as leader -> member list, `Mai` = MemAccessInfo
  packed in a u64), print<access-info>[<allow-partial>]. `scev_pred.jai` now has PredicatedScalarEvolution (`Pse`),
  SCEVUnionPredicate as a `[..] u32` of predicate rows (`sc_union_implies/_add/_is_always_true`), and the
  SCEVPredicateRewriter's Pred form (`sc_rewrite_using_predicate`).
- The LoopAccessInfoManager is not cached across passes: each print<access-info>, loop-load-elim and loop-distribute
  run computes a fresh LAI per loop (`laa_cached_info`). LLVM keeps LAIs across passes until LoopAccessAnalysis is
  invalidated; a pipeline where that matters (two LAA users with nothing invalidating in between) may differ.
- Loud: VFDatabase mappings (calls with `vector-function-abi-variant`), printing a non-global, non-argument,
  non-instruction pointer. `getKnowledgeForValue` is ported only for the Dereferenceable bundles LAA asks for.
- `GEPOperator::hasNoUnsignedSignedWrap` is true for `inbounds` too (the jai flags keep F_INBOUNDS and F_NUSW apart).
- Sweeps: `print<access-info>` whole-file 7746/7754 identical (7 loud, pr12351 diagnostic), `--per-function` 0 differs,
  `sroa,instcombine,loop-mssa(loop-rotate,licm),print<access-info>` 0 differs from LAA.

## LoopLoadElimination, LoopDistribute, LoopVersioning (L1.loop-misc: 144/153 ::opt, 153/153 roundtrip)

- Files: `pass_loop_load_elim.jai` (LLE; `Lel` holds a *copy* of the LAI's PSE, as LLVM's member does),
  `pass_loop_distribute.jai` (`Ld_Part` / `Ld_Parts`: std::list of partitions with `removed` flags),
  `loop_versioning.jai` (LoopVersioning `Lver`, addRuntimeChecks / expandBounds, cloneLoopWithPreheader, the
  SCEVExpander predicate expansion, MDNode::concatenate, an InstSimplifyFolder IRBuilder `isf_*`).
  CloneBasicBlock / remapInstructionsInBlocks / Value_Map come from clone_function.jai / value_mapper.jai.
- `addRuntimeChecks` defaults to HoistRuntimeChecks = false and LoopVersioning does not pass it: the hoisting of
  bounds to the outer loop is only for LoopVectorize (a linpack-pc.ll sweep difference found this).
- LoopDistribute's forced-failure diagnostic (`llvm.loop.distribute.enable` and the loop is not distributed) is
  printed without LLVM's source-location prefix (stderr is not compared by ::opt).
- Remaining unit failures all need unported passes: loop-vectorize (5), simple-loop-unswitch (2), sccp (1),
  require<profile-summary> (1).
- Perf (x64 build, no `@perf` benchmark; tests/perf/scaling/loops-many/n500, minus `loop(loop-rotate)`):
  loop-load-elim / loop-distribute / print<access-info> +0.9-1.0 s each (LLVM +0.05-0.07 s). The cost is the
  symbolic max backedge-taken count every LAI asks for (the loop-guard walk, as for indvars/loop-deletion).
- Sweeps (0 differs): `loop-load-elim` whole-file and `--per-function`, `loop-distribute -enable-loop-distribute`
  whole-file and `--per-function`, `sroa,instcombine,loop-mssa(loop-rotate,licm),loop-distribute,loop-load-elim,
  loop(loop-idiom,loop-deletion)`. Loud: 6 files with VFDatabase mappings.
## LoopUnroll, runtime unrolling, peeling, ValueMapper (L1.loop-unroll 252/256: roundtrip 128/128, opt 124/128)

- Files: `pass_loop_unroll.jai` (LoopUnrollPass.cpp + LoopUnrollAnalyzer.cpp + BasicTTI's unrolling/peeling
  preferences + CodeMetrics with convergence kinds), `loop_unroll_utils.jai` (Utils/LoopUnroll.cpp, loadCSE with a
  loop-scoped MemorySSA `mssa_build_loop`), `loop_unroll_runtime.jai` (LoopUnrollRuntime.cpp, SplitEdge,
  splitBlockBefore), `loop_peel.jai` (LoopPeel.cpp), `value_mapper.jai`, `clone_function.jai`, `loop_utils.jai`
  (loop metadata helpers, BranchProbability as `Bprob`), generated `gen_x86_sched.jai` (`gen/gen_x86_sched.py`:
  CPU -> scheduling model -> LoopMicroOpBufferSize; rerun after an LLVM bump). DESIGN.md "Cloning".
- **Reusable for the inliner / LoopVersioning / unswitch**: `Value_Map` + `map_value` / `remap_instruction` /
  `remap_dbg_record_range` (RF_* flags), `clone_basic_block(bb, *vm, suffix, f)` (f = NONE: detached block, link with
  `fn_insert_detached_block_before`), `remap_instructions_in_blocks`, `identify_no_alias_scopes_to_clone` +
  `clone_and_adapt_no_alias_scopes` (jump threading still has its own copy: jt_clone_no_alias_scopes),
  `clone_loop`, `fn_splice_blocks`, `split_edge`, `split_block_before`, `unroll_loop(li, l, ulo, dt, ac, tti, ...)`,
  `peel_loop`, `compute_peel_count`, `simplify_loop_after_unroll`, `make_followup_loop_id`,
  `add_string_metadata_to_loop`, `li_set_loop_already_unrolled`, `li_loop_estimated_trip_count`, `li_*_loop_attribute`,
  `tti_instruction_cost_ops` (getInstructionCost with replacement operands). The inliner needs the MDNodeMapper
  (module-level metadata cloning) and value handles in `Value_Map`: both fail loudly / are documented as missing.
- Fail loudly: `-unroll-add-parallel-reductions` (parallel reduction phis; no x86 TTI enables AddAdditionalAccumulators),
  discriminator cloning for `debugInfoForProfiling` compile units (cloneByMultiplyingDuplicationFactor),
  key-instruction atom groups, ehAwareSplitEdge, the MDNodeMapper. `-pgso` /
  `require<profile-summary>` (PSI-based optsize) and `-O<n>` are not supported, which is what the 4 failing unit
  tests need.
- Shared fixes made here: SCEV `prove_no_wrap_by_varying_start` used signed -2/-1 deltas (LLVM's are 32-bit unsigned,
  see knowledge/llvm/loop-unroll.md); `split_landing_pad_predecessors` put the cloned landingpad before the new phis;
  `merge_block_into_predecessor` got the DT (no DTU) mode (`direct_dt`); `tti_instruction_cost` now delegates to
  `tti_instruction_cost_ops` (constant-expression users get at least 3 operand slots so the old reads stay
  identical — callers pass ConstantExprs, whose `inst_op` is garbage: a latent bug in compute_speculation_cost's use);
  `X86_Lowering.tune_cpu`; opt accepts `-disable-verify` (no input/output verification, see "Verifier") and `-disable-loop-unrolling` (no
  effect on -passes runs).
- Sweeps (whole-file and `--per-function`): `loop-unroll`, `loop(loop-unroll-full)`: 0 differs, 0 bad-ir; loud only
  ppc_fp128 literals and LoopUnroll/pr77842.ll timing out (below). Also 0 differs with `--extra` `-unroll-runtime`,
  `-unroll-runtime -unroll-runtime-epilog=false`, `-unroll-force-peel-count=2`, `-unroll-count=3`,
  `-unroll-allow-partial -unroll-runtime -unroll-threshold=300` (loud: the discriminator case, timeouts).
  `loop(indvars)` and `print<scalar-evolution>` sweeps unchanged after the SCEV fix.
- Perf (x64 build, `-disable-output`, no @perf benchmark times loop-unroll): tests/perf/scaling/loops n2000/n8000
  0.29/4.2 s (LLVM 0.04/0.27), loops-many n500/n2000 3.0/72 s (LLVM 0.18/5.2; n8000 > 300 s for LLVM too). Almost all
  of it is ScalarEvolution trip-count computation (howManyLessThans -> loop-entry guards over every preceding loop,
  the same superlinear path as indvars) and SimplifyIndVar's SCEV queries after partial unrolling; the unroller
  itself is linear. pr77842.ll (an unroll-by-2048 pragma) takes LLVM 6 s and us > 60 s (simplifyLoopIVs on the
  unrolled body); IndVarSimplify/eliminate-exit.ll with -unroll-count=3 takes LLVM 31 s.
  pr77842 profiled by jai_small_gaps (2026-12, callgrind of both tools with `-pragma-unroll-threshold=2048`, 1/8 of
  the work): **no algorithmic hot spot**. The call counts are LLVM's to the call (evaluatePredicateAt 257,
  isImpliedCond 197,898, getMinusSCEV 197,898, getAddExpr 201,509, getAddRecExpr 201,244, getRangeRef 207,222):
  isLoopBackedgeGuardedByCond walks the ~2048 dominating conditions of the unrolled body for each of ~2048 IV users
  in LLVM too (98% of LLVM's time). Every SCEV function costs ~12-13x LLVM's instructions in the x64 build (the
  backend; the optimized build is ~1.8x), uniformly: getAddExpr 23k vs 2k instructions per call,
  CollectAddOperandsWithScales 3.8k vs 294. Constant-factor fixes made (-10% instructions): sc_ap / sc_is_zero /
  sc_is_one / sc_is_all_ones read a <= 64-bit constant's word directly (no APInt copy), sc_find / sc_key_hash
  without helper calls, sc_list reserves. The walks of isLoopBackedgeGuardedByCond and
  isBasicBlockEntryGuardedByCond release each query's temp (ptemp mark) when it returns false: everything SCEV
  caches is on the heap (cr_heap ranges, heap constant multiples, heap BTI entries and tables), so a query's
  scratch is garbage once it answers; checked with JAI_TEMP_POISON=1 on the full ratchet and loop-unroll,
  loop(indvars) and licm/idiom/deletion/unroll-full sweeps (0 differs). pr77842: 5.3 GB -> 36 MB of temp,
  74.5 -> ~65 s CPU on the x64 build: still over the sweep's 60 s (the optimized build is far below).

## SimpleLoopUnswitch (L1.unswitch 130/134: roundtrip 67/67, opt 63/67)

- `pass_simple_loop_unswitch.jai` ports SimpleLoopUnswitch.cpp (everything the pass does; not the O3-only
  ShouldRunExtraSimpleLoopUnswitch analysis / extra-simple-loop-unswitch-passes), LoopUtils' hasPartialIVCondition and
  SplitBlockAndInsertIfThen with an eager DomTreeUpdater + LoopInfo. `mssa_updater.jai` got updateForClonedLoop and
  updateExitBlocksForClonedLoop (Mssa_Clone_Ctx.region_set = IsInClonedRegion over loop + exit blocks). The cl::opts
  (`-enable-nontrivial-unswitch`, `-unswitch-threshold`, `-freeze-loop-unswitch-cond`, ...) are parsed by
  `unswitch_parse_cl_opt`. TTI.hasBranchDivergence is false for every target we support.
- The 4 failing tests need cgscc(inline), scc-oz-module-inliner, loop-interchange and `default<O1/2/3>`.
- `require<profile-summary>` exists (passes.jai `psi_cached`); ProfileSummaryInfo is psi.jai (`psi_pass_bfi`).
- ValueToValueMapTy semantics that matter here: values are WeakTrackingVHs (an erased cloned block must read as
  absent: `slu_vlookup` treats DEAD values as missing), and the one key RAUW (exit-block phi -> `.us-phi`) moves the
  key like ValueMap's FollowRAUW. Nothing else RAUWs a key while the maps are used.
- Debug records: LLVM keeps the records of a block whose terminator was erased as "trailing" records, and the next
  instruction inserted at the end adopts them (also a terminator moved with non-preserving moveBefore leaves its records
  behind). `slu.trailing` + `slu_erase_terminator_keep_trailing` / `slu_append` / `slu_move_terminator_to_end` model it;
  the pass fails loudly if trailing records are left at the end. `split_block(..., head = true)` is SplitBlock at
  `BB->begin()` (the head bit survives only when no phi / EH pad is skipped).
- Shared fixes: OptBisect prints the registered pass name without parameters (`simple-loop-unswitch`, `instcombine`,
  `loop-rotate`, not `instcombine<max-iterations=1>`); repeated `-mattr` options accumulate (cl::list, CommaSeparated).
- Sweeps (every round-tripping file; whole-file, `--per-function`, `--with-test-flags`, `--per-function
  --with-test-flags`) of `simple-loop-unswitch<nontrivial>` and `loop-mssa(simple-loop-unswitch<nontrivial>)`: 0 differs
  (loud only: other passes' options, `-enable-knowledge-retention` with loop pipelines, the ppc_fp128 parser gap).
  Also 0 differs: `sroa,loop-mssa(loop-rotate,licm,simple-loop-unswitch<nontrivial>)`, `sroa,loop(loop-rotate,
  simple-loop-unswitch<nontrivial>),loop-mssa(licm,simple-loop-unswitch<nontrivial>)`, `debugify,function(loop-mssa(
  simple-loop-unswitch<nontrivial>))`, `debugify,function(sroa,loop(loop-rotate,simple-loop-unswitch<nontrivial>))`, the
  4 tests/perf/compile programs, and the analysis sweeps `...,print<memoryssa>` (-verify-memoryssa) and `...,print<loops>`.
  `...,print<domtree>` shows 2 differences that are LLVM's own nondeterminism (pointer-ordered containers; LLVM gives
  different output on repeated runs: knowledge/llvm/loops-and-cycles.md).
- Perf (x64 build, `-disable-output`, no @perf benchmark times the pass): `sroa,loop-mssa(loop-rotate,licm,
  simple-loop-unswitch<nontrivial>)` minus the same without unswitch: sqlite3.ll +0.07 s, oggenc.ll +0.18 s (LLVM
  +0.02 / +0.0); the tests/perf/scaling loop shapes have no unswitch candidates (no measurable cost).

## VectorCombine (L1.vectorize.vector-combine COMPLETE 130/130)

- Files: `pass_vector_combine.jai` (VectorCombine.cpp, every fold in LLVM's order, the worklist driver),
  `tti_vectorizer.jai` (the TTI queries vectorizers ask: register classes/widths, getVectorInstrCost with explicit
  operands, getScalarizationOverhead with demanded lanes, arithmetic/min-max/extended/mul-acc reduction costs,
  commonOperandInfo; NoTTI answers for module without an x86 triple), `vector_utils.jai` (narrow/widenShuffleMaskElts,
  propagateIRFlags, reduction-intrinsic mappings, isVectorIntrinsicWithScalarOpAtArg with the splice/war-mask cases).
- State is one global `vc: Vc_State` per run (worklist `vc.wl` + `vc.wl_map` = a second InstructionWorklist, the pass's
  IRBuilder<InstSimplifyFolder> as `vc.b` with `vcb_*` creators). Local `IRBuilder<>` builders are plain `Irb`s with
  `irb_*` (ConstantFolder).
- Use `value_has_one_use` (not `has_one_use`) for anything that can be ConstantData: LLVM 23's constants have no use
  lists (knowledge/llvm/vectorizers.md).
- Fail loudly: VP intrinsics (scalarizeVPIntrinsic, foldBitcastOfVPLoad, isVectorIntrinsicWithScalarOpAtArg of a vp.*
  id), foldSelectsFromBitcast with more than one profitable condition group (DenseMap order).
- Sweeps (`--passes vector-combine`): whole-file 7754/7754 identical; `--extra='-mtriple=x86_64-unknown-linux-gnu
  -mcpu=X'` for x86-64, corei7-avx, skylake-avx512, znver4, btver2: 7752/7752 identical (2 llvm-failed);
  `--with-test-flags` 9455 identical / 0 differs (579 loud: other passes' cl::opts, -enable-knowledge-retention);
  `--per-function --with-test-flags` 93568 identical / 0 differs (3230 loud, same causes + 2 ppc_fp128 literals).
- Perf: no `@perf` benchmark times vector-combine; on tests/perf the pass is a no-op walk.

## SLPVectorizer (L1.vectorize.slp COMPLETE 1300/1300)

- `-passes=slp-vectorizer` is registered (passes.jai) and its cl::opts are parsed (`slp_parse_cl_opt`). Files, in
  data-flow order (each names its LLVM functions in the header):
  - `slp_utils.jai` (cl::opts, static helpers, InstructionsState, getSameOpcode, SLPUtils.cpp), `slp_lookahead.jai`,
    `slp_operands.jai` (VLOperands), `slp_tree.jai` (state `slp`, Tree_Entry rows), `slp_ica.jai`
    (InstructionsCompatibilityAnalysis, PHIHandler).
  - `slp_driver.jai`: SLPVectorizerPass (complete). `slp_hor_reduction.jai`: HorizontalReduction matching,
    tryToReduce / tryToReduceOrdered with their emission (TrackedVals as WeakTrackingVHs, VectorizedVals,
    RequiredExtract, VectorValuesAndScales, const.rdx, emitScaleForReusedOps / emitReusedOps, emitReduction,
    createSingleOp, createOp, the final bool-logic-safe reduction ops), getReductionCost. The reduction has its own
    IRBuilder<TargetFolder> (`Hr_Builder`); `hrb_use(hb)` points the `sgb_*` calls at it for the rest of a scope.
  - `slp_build.jai`: BoUpSLP entry points + more state (`slpx`). `slp_build_tree.jai`: buildTree/buildTreeRec,
    legality, getScalarsVectorizationState, tryToFindDuplicates, canBuildSplitNode, canReuseExtract,
    canVectorizeLoads (with isMaskedLoadCompress and CheckForShuffledLoads; X86 has no strided accesses),
    isMaskedStoreCompress, isTreeTinyAndNotFullyVectorizable. `slp_sched.jai`: BlockScheduling (tryScheduleBundle,
    calculateDependencies, schedule) including ScheduleCopyableData (copyable elements are `Sched_Data` rows with
    `copyable` set, outside data_map; their four maps are `cd_*`), and scheduleBlock (its std::set ready list is
    `bs.ready` kept sorted by priority while `bs.sorted_ready` is set; equal priorities are one key, as in LLVM).
  - `slp_reorder.jai`: reorderTopToBottom / reorderBottomToTop (+ getReorderingData, libstdc++ heap for the
    PriorityQueue). `slp_gather.jai`: tryToGatherExtractElements, isGatherShuffledEntry,
    getLastInstructionInBundle, findReusedOrderedScalars. `slp_transform.jai`: transformNodes (incl.
    matchesShlZExt / matchesSelectOfBits / matchesInversedZExtSelect), reorderGatherNode. `slp_minbw.jai`:
    computeMinimumValueSizes / collectValuesToDemote (DenseSet<unsigned> order emulated). `slp_gathered_loads.jai`:
    gatherPossiblyVectorizableLoads, tryToVectorizeGatheredLoads.
  - The cost model: `slp_cost.jai` (getEntryCost with the GetCostDiff lambdas as `Slp_Ec` + `ec_scalar_elt_cost` /
    `ec_vector_cost` switches, loop-trip-count scales, getVectorSpillReloadCost, getGatherCost, getGEPCosts, the
    small TTI queries tti*.jai lacked), `slp_shuffle.jai` (BaseShuffleAnalysis, ShuffleCostEstimator,
    processBuildVector over `Bv_Builder`), `slp_tree_cost.jai` (buildExternalUses, getNumScalar/VectorInsts,
    calculateTreeCostAndTrimNonProfitable, getTreeCost with performExtractsShuffleAction, getSpillCost).
  - Code generation: `slp_codegen.jai` (the Builder = IRBuilder<TargetFolder> as `sgb_*` over `slpg.cb`,
    setInsertPointAfterBundle, gather, ShuffleInstructionBuilder as the `.IR` kind of `Bv_Builder` (processBuildVector
    is shared: every `bv_*` call switches on the kind; it returns `Bv_Res`), vectorizeTree(E) per opcode incl.
    compressed / masked-gather loads, expanded (masked) stores, insertvalue through a stack slot, reduced (cmp)
    bitcasts), `slp_codegen2.jai` (vectorizeTree() with postponed gathers, external-use extraction, shuffled
    insertelement users, scalar removal, removeInstructionsAndOperands, optimizeGatherSequence, ~BoUpSLP).
    TreeEntry::VectorizedValue is a WeakTrackingVH (`te_vv` / `te_set_vv` over value_handles.jai). eraseInstruction
    only marks (`slp_erase_instruction`, insertion-ordered `slpg.deleted_list`); removed-from-parent instructions
    drop their name (LLVM's symbol table forgets it) and their debug records move to the next instruction.
- Verified: every getTreeCost decision ("SLP: Found cost = ...", trees after earlier vectorizations included) on
  the whole corpus with each file's test flags equals LLVM's (`tools/slp_cost_compare.py`, 0 of 10293 runs differ).
- Frontier (fails loudly), per-function sweep: struct-typed scalars (42: calls returning structs, e.g.
  `llvm.sadd.with.overflow`, and the extractvalue nodes over them), target extension element types (7), VFDatabase
  vector variants (4); with test flags other passes' options. Strided / interleaved accesses are
  unreachable on X86 and fail loudly where LLVM would build them.
- Next steps, in order:
  1. Struct-typed scalars: getWidenedType of a struct (a struct of vectors), checkEVsForVecCalls +
     StructEVIndices (getScalarsVectorizationState 10870, buildTreeRec 13284), allStructUsersAreExtractValueInsts,
     the struct paths of buildExternalUses (9644), getEntryCost (17303), getTreeCost's extract costs (20160-20320),
     vectorizeTree (23386, 23624, the call's TysForDecl 24326, the struct external-use extraction with
     StructFieldExtracts 24869-25169) and the driver (31471, 31939).
  2. VFDatabase vector variants (`-vector-library`, vector-function-abi-variant).
  `tools/slp_cost_compare.py` compares whole decision sequences: run it with a `--with-test-flags` sweep's
  results.tsv after every change; DEBUG_SLP also dumps the module after each vectorizeTree ("DBG IR after
  vectorizeTree") and the CheckForShuffledLoads costs ("DBG cfsl").
- Compile time (x64 debug build): `-passes=slp-vectorizer` on tests/perf/compile costs ~2.5 s over parse+print for
  SPASS.ll / sqlite3.ll (LLVM: ~1 s total); no `@perf` benchmark times SLP. (`comes_before` was a linear walk; it uses the lazily renumbered `Inst_Row.order` since jai_perf2.)
- Sorting: LLVM `stable_sort`s go through `gnu_stable_sort` (scev.jai, libstdc++'s algorithm) when the comparator
  may not be a strict weak order (PHICompare, compareCmp); insertion sort elsewhere. Hash-ordered containers that
  decide results fail loudly when the order matters (collectUserStores with several store groups).
  calculateTreeCostAndTrimNonProfitable's PriorityQueue has distinct (cost, Idx) keys, so a sorted list is exact.
- REVEC (`-slp-revec`, jai_tails 2026-11): every `SLPReVec` site of SLPVectorizer.cpp is ported (gated on
  `slp_cl.revec`), plus the generic vector-"scalar" paths the old guards rejected: getWidenedType of a vector,
  transformScalarShuffleIndiciesToVector in createShuffle (cost and IR), subvector insert/extract costs and
  codegen (createInsertVector / createExtractVector), replicateMask / createReplicatedMask (gathers, masked
  loads, select conditions), getShufflevectorNumGroups / calculateShufflevectorMask (non-alternate shufflevector
  nodes), REVEC reductions (createSingleOp, getReductionCost), split nodes (getSplitMask scaled; the resize mask
  that LLVM copies past its buffer fails loudly). Sweeps with -slp-revec (plain, x86 avx2, skylake-avx512;
  --with-test-flags; --per-function avx2 84653 functions; tests/perf/compile): 0 differs.
- Fail loudly already in the helpers: struct-typed scalars, VFDatabase vector variants, operand bundles in
  getSameOpcode / generateKeySubkey, VP intrinsics, target extension element types.
- Sweeps `--passes slp-vectorizer` (0 differs / 0 bad-ir in all): whole-file 7957 identical / 23 loud;
  `--with-test-flags` 10035 identical / 258 loud; `--per-function` 70407 identical / 55 loud; tests/perf/compile 4/4
  identical.
- Debugging:
  - `DEBUG_SLP` (slp_driver.jai) is a compile-time switch for `#if DEBUG_SLP` traces (tree entries, per-entry costs,
    "SLP: Adding cost C for bundle Idx: N" and "SLP: Found cost = X ..." in LLVM's -debug-only=SLP format, minbw
    roots, gather costs). They go to stdout, so build such a binary separately (set the switch, build, copy bin/opt to
    /tmp/opt_dbg, unset, rebuild).
  - An assertions build of LLVM's opt is at /persistent/llvm-rewrite/llvm-23.1.5-assert/bin/opt (rebuild with
    `tools/build_llvm_assert.sh` if missing): `-debug-only=SLP` dumps every tree entry with its scalar/vector costs.
    For LLVM internals it does not print (ShuffleCostEstimator, matchAssociativeReduction), add temporary
    `LLVM_DEBUG(dbgs() << "TRACE ...")` lines to /persistent/llvm-rewrite/llvm-assert-src/src/llvm/lib/Transforms/
    Vectorize/SLPVectorizer.cpp, `ninja opt` in ../build (~1-2 min), copy bin/opt elsewhere, restore the file and
    rebuild (the source tree and build dir are shared by every workspace: keep the edit window short).
  - `tools/slp_cost_compare.py LIST` diffs the decision sequences of both; `-pass-remarks=slp-vectorizer
    -pass-remarks-missed=slp-vectorizer` on the release opt also reports costs.
- LLVM quirks reproduced: TreeEntry::findLaneForValue's ValueToLane cache is never invalidated (stale lanes after
  reordering are used); in isGatherShuffledSingleRegisterEntry the `break` after CheckAndUseSameNode leaves only the
  gather-node loop, but the ones in the split / vectorized-entry checks leave the whole VL loop.
- Jai traps met here (all fixed): `cast(u64) x << 32` is `cast(u64) (x << 32)` - a 32-bit `x` loses its bits (it
  broke the (entry, edge) -> operand-entry map, the alias cache and X86 load-ext actions); write `(cast(u64) x) <<
  32`. A loop step written as `defer i += k` also runs on `return` / `break`, unlike a C `for` increment.

## Performance (compile time; jai_perf task, 2026-11)

`perf --impl jai` geomean CPU ratio: 3.88x (x64 build) -> 0.78x (optimized build of the same sources) -> 0.66x
(after the changes below); `--instr` on allocas, straightline and sqlite3.ll: 0.77x LLVM's instructions. Measured
with the optimized build, callgrind instruction counts (`valgrind --tool=callgrind`,
the "Ir" totals of one run). LLVM's own counts in the last column.

| workload (instructions, M) | before | after | LLVM |
| --- | ---: | ---: | ---: |
| `-S` sqlite3.ll (parse + print) | 1371 | 1141 | 2032 |
| `-passes=gvn` sqlite3.ll | 5018 | 3711 | 2640 |
| `-passes=dse` sqlite3.ll | 3640 | 2654 | 2305 |
| `-passes=sroa` allocas/n8000 | 1823 | 713 | 897 |
| `-passes=mem2reg` allocas/n8000 | 1563 | 621 | 837 |
| `-passes=instcombine` straightline/n16000 | 1710 | 1474 | 627 |
| `loop(loop-rotate,indvars)` loops-many/n500 | 1906 | 1167 | 757 |
| `loop(loop-rotate,indvars)` loops-many/n2000 (CPU s) | 6.3 | 4.1 | 3.6 |

What changed (behaviour identical: full ratchet, and sweeps of print<scalar-evolution>, indvars, loop-unroll,
loop-deletion, mem2reg, sroa, gvn, dse, instcombine, simplifycfg, adce, licm, memcpyopt, jump-threading,
print<domtree>, reassociate, aa-eval and `sroa,loop(loop-rotate,indvars,loop-idiom,loop-deletion)` show no new
differs or failures):
- Interning keys (`Key`) were built with one `array_add` per byte (~12% of parsing): now direct little-endian stores.
- `md_kind_id(literal)` was a string-hash lookup per call (10% of GVN/DSE via get_aa_metadata and memdep): hot paths
  use the `MDK_*` constants of the fixed kinds, others go through a verified direct-mapped cache.
- `type_int` caches widths <= 256. Trap: const_folding.jai has its own `type_int :: (bits: u32)` overload; it now
  forwards to the cached one (it was bypassing every cache: all SCEV constants went through it).
- mem2reg / SROA: block numbers moved from a global Table into `Block_Row.number`; IDF's visited sets are stamp
  arrays; mem2reg's def / live-in sets are `Block_Set`s; PHI and SROA names use `tconcat` instead of `tprint`
  (4 KB memset per call): sroa/mem2reg 2.5x fewer instructions.
- `dt_node` is a dense array lookup (was a Table per query; 18% of indvars on loops-many n2000 through
  compare_scev_complexity's dominance check of AddRec loops).
- SCEV: GroupByComplexity's grouping scan is O(n^2) per run of one kind (36% of indvars on loops-many n2000: umax/umin
  of hundreds of distinct loop guards); it only acts on duplicates, so it is skipped when there are none
  (`sc_has_duplicate_ids`). constantFoldAndGroupOps erased constants one by one (quadratic in Jai, whose ordered
  remove is an element loop): one compacting pass. `sc_get_constant` has a (width, value) cache.
- DataLayout struct layouts are cached (`dl_cached_struct_layout`); GEP offsets in GVN/BasicAA recomputed them
  recursively per query.
- Stack buffers instead of temp `[..]` arrays in `simplify_instruction` and `strip_pointer_casts_for_alias_analysis`.

Still slow / known:
- instcombine on straightline is 2.3x LLVM's instructions: known-bits recursion makes about as many calls as LLVM's
  computeKnownBits, each ~2x the work (KnownBits/APInt by value, pattern helpers). No single hotspot left.
- GVN and DSE, pass only (minus parsing): ~3x LLVM's instructions; spread over memdep, BasicAA, temp arrays.
- LoopUnroll/pr77842.ll (`-passes=loop-unroll`): 9.6 s vs LLVM 5.4 s and **5.7 GB RSS**: temp storage is only reset
  between passes, and the unrolled body's SCEV folding makes ~76M temp allocations (operand lists). Resetting temp
  inside SCEV is unsafe (wide APInts and ranges in caches may live in temp); fixing it means pooled operand lists.
- Every `[..]` with `allocator = temp` costs an allocator call on its first add (~100 instructions with
  array_reserve); in SCEV that's 6-8% of the time.

## Performance, round 2 (jai_perf2, 2026-11): -O2

`./harness/run perf --impl jai --instr`, optimized build, before (origin/main 1a141d81, VERY_OPTIMIZED build) ->
after (this round, OPTIMIZED build). Ratios to LLVM; geomean over all rows: cpu 0.99x -> 0.78x, instr 1.02x ->
0.93x, rss 0.97x -> 0.78x.

| `opt -O2` on | cpu | instr | rss |
| --- | ---: | ---: | ---: |
| compile/SPASS.ll | 2.17x -> 1.38x | 2.79x -> 2.22x | 5.52x -> 3.91x |
| compile/lua.ll | 2.19x -> 1.54x | 2.63x -> 2.19x | 1.73x -> 1.84x |
| scaling/calls/n8000 | 2.75x -> 1.69x | 2.86x -> 2.26x | 5.09x -> 5.13x |
| scaling/diamonds/n8000 | 9.29x -> 2.46x | 3.11x -> 2.25x | 44.1x -> 8.84x |
| scaling/allocas/n8000 | 4.13x -> 1.53x | 2.71x -> 2.38x | 4.94x -> 2.39x |
| scaling/switch/n32000 | 3.29x -> 3.01x | 3.34x -> 3.83x | 2.01x -> 2.18x |
| scaling/straightline/n64000 | 9.26x -> 1.25x | 5.30x -> 1.37x | 1.64x -> 1.62x |

(The switch row was measured before the simplifycfg/GVN/PredicateInfo switch fixes below landed in the binary;
`-time-passes` on switch/n32000 then had gvn 11x and simplifycfg 12x LLVM's time.) Not at LLVM's speed yet: most
-O2 rows still execute 2-2.5x LLVM's instructions, spread over every pass (InstCombine ~3x, inline cost analysis
~2.5x, GVN ~2x, LVI/ConstantRange in CVP ~3x); the CPU ratio is lower than the instruction ratio (LLVM's code has
more cache misses).

What changed (behaviour unchanged: full ratchet, also under `MALLOC_PERTURB_=165`; sweeps of default<O2>,
default<O3>, instcombine, slp-vectorizer, inline, function-attrs,inline, mergefunc, simplifycfg,
constraint-elimination, gvn show no new differs or failures; L2.pipeline-O2 unchanged at 240/241):
- System time: `modules/Default_Allocator` (glibc malloc) instead of Jai's rpmalloc, which madvise'd every empty
  span away; temp storage gets an 8 MB base block and keeps its overflow pages (temp_pages.jai). SPASS: 1.26M -> 93K
  page faults, 3.2 s -> 0.3 s of system time.
- `temp` is our own bump allocator (ptemp.jai; ir.jai imports Basic `using,except(temp, reset_temporary_storage)`):
  the most recent allocation grows in place, blocks are kept across passes. ~2% of instructions.
- Quadratic or per-call costs: Instruction::comesBefore with lazily renumbered `Inst_Row.order` (was a list walk;
  ConstraintElimination's fact sort on diamonds), the DominatorTree node map indexed by block number with slots that
  name their block (was by block row from the function's lowest row: after inlining that range spans the module, and
  filling it was 5.6% of SPASS), SLP containers reused across the trees of one seed list (2.7 GB -> ~0.3 GB of temp
  on diamonds/n8000; Processed sets as "list ends with this entry"), GVN's and PredicateInfo's switch edge counts and
  SimplifyCFG's IncomingVals / duplicate-predecessor sets as hash maps, InstCombine's worklist map and deferred set as
  stamped dense arrays.
- String building on hot paths: arch_of in instCombineIntrinsic (tprint per call, 3.4% of lua), the inliner's
  inline-remark message (built for every call site even without -inline-remark-attribute), SLP's libm-name check,
  `tconcat` for value names; `md_fixed("kind")` resolves fixed metadata kinds at compile time.
- Lookups: TTI per attribute set id, TLI per function and a name cache in front of the libfunc table, intrinsic ids
  and base names in dense arrays, attribute sets carry a bitmask of their kinds (hasAttribute without a scan).
- Use-after-free bugs that the allocator switch exposed (with rpmalloc freed memory stayed intact): InstCombine's
  cached AAResults outlived the DominatorTree / AssumptionCache of an earlier run on the same function;
  AddAlignmentAssumptions, MergeFunctions (new function / alias) and InstCombine's call_with_default_bundles held a
  pointer into a table (`*Attr`, `glob()`, `inst()`) across an append that moved it. Rule: never hold `inst(x)`,
  `glob(x)`, `block(x)` or attribute pointers across code that creates values, globals or attribute sets.

Still slow / next:
- InstCombine (2-4x LLVM's instructions): no single hotspot; known bits, pattern matching, attribute and TLI queries.
- Inline cost analysis (calls/*): `simplify_binop` on every binary operator is ~4x LLVM's simplifyBinOp.
- diamonds/n8000 RSS: SLP still allocates per-tree arrays (horizontal-reduction operand lists, vl copies,
  scheduling dependencies) from temp, which is only reset between passes.
- CVP/LVI: ConstantRange multiply and the LVI cache (~3x).

## Performance, round 3 (jai_perf3, 2026-12): -O2 memory and CPU

`./harness/run perf --impl jai --instr`, optimized build. Ratios to LLVM before (round 2 / origin/main 4e56f996) ->
after (this round):

| `opt -O2` on | cpu | instr | rss | part 2 (cpu / instr / rss) |
| --- | ---: | ---: | ---: | ---: |
| compile/SPASS.ll | 1.38x -> 1.34x | 2.22x -> 1.97x | 3.91x -> 2.38x | 1.29x / 1.84x / 2.10x |
| compile/lua.ll | 1.54x -> 1.42x | 2.19x -> 2.00x | 1.84x -> 1.44x | 1.52x / 1.89x / 1.27x |
| compile/sqlite3.ll | 1.47x -> 1.42x | -> 2.07x | 3.21x -> 2.33x | 1.37x / 1.96x / 1.89x |
| compile/oggenc.ll | 1.51x -> 1.50x | -> 1.59x | 3.18x -> 2.64x | 1.39x / 1.52x / 2.68x |
| scaling/calls/n8000 | 1.69x -> 1.65x | 2.26x -> 2.19x | 5.13x -> 3.88x | 1.57x / 2.09x / 2.63x |
| scaling/diamonds/n8000 | 2.46x -> 1.69x | 2.25x -> 2.03x | 8.84x -> 2.05x | 1.38x / 1.73x / 2.06x |
| scaling/allocas/n8000 | 1.53x -> 1.73x | 2.38x -> 2.09x | 2.39x -> 1.92x | 1.27x / 1.56x / 1.88x |
| scaling/switch/n32000 | 3.01x -> 1.26x | 3.83x -> 0.84x | 2.18x -> 2.18x | 1.20x / 0.79x / 2.17x |
| scaling/loops/n8000 | 1.48x -> 1.28x | -> 1.11x | 4.46x -> 2.43x | 1.37x / 1.10x / 2.11x |
| scaling/straightline/n64000 | 1.25x -> 0.98x | 1.37x -> 1.33x | 1.62x -> 1.27x | 1.05x / 1.29x / 1.32x |

Part 2 column: `perf --impl jai --instr` at 665fa2b4 (on a machine at load ~120-160: CPU ratios are rough; the
instruction counts are exact). All rows then: geomean cpu 0.71x, instr 0.89x, rss 0.83x. Before part 2: all rows
geomean cpu 0.74x, instr 0.95x, rss 0.84x (round 2: 0.78x, 0.93x, 0.78x; the geomean includes the
parse-only and single-pass rows, where we were already faster than LLVM). CPU numbers are from a loaded 16-core
machine (other agents' checks): read differences under ~15% as noise; the instruction counts are exact. A few
round-2 cells were not recorded (`->` alone). Measured at f4b8764e; the commits after it (verifier stamps and pass
scratch freed before printing, `inst_md`, the transfer-execution fast path) take SPASS's peak RSS another ~8 MB down
and allocas' LVI queries ~15% of their instructions.

Peak RSS fell most (SPASS 4.0x -> 2.2x, diamonds 8.8x -> 2.0x); CPU and instructions by 5-10% on most rows (switch
1.7x -> ~1.0x). Not at the goal (CPU <= 1.0x, RSS <= 1.5x): what is left is spread thin (see "Still slow").

How the memory was found: `JAI_RSS_TRACE=1 opt -O2 -time-passes` (time_passes.jai) prints, after each pass that
raised the peak RSS by more than 1 MB, the pass, temp in use and glibc's heap counters; `valgrind --tool=massif` on
the optimized build names the allocation sites at the peak (ms_print). Temp blocks are attributed to whoever first
needed a new 8 MB block; to see who fills temp, a temporary hack in `ptemp_new_block` printing `context.stack_trace`
(x64 build) was the quickest tool.

What changed (behaviour unchanged: full ratchet; sweeps of -O1, -O2, -O3, instcombine, instsimplify, simplifycfg,
sroa, gvn, licm, indvars+loop-deletion, loop-unroll, loop-unroll-and-jam, slp-vectorizer (also with test flags),
adce, sccp, ipsccp, called-value-propagation, reassociate, cgscc(inline), jump-threading, newgvn, loop-reduce,
loop-vectorize, lowertypetests, print<scalar-evolution> show no new differs or failures, with `JAI_TEMP_POISON=1`):
- Temp storage is released after parsing and after every module pass (it was only reset after function passes,
  so parsing's ~35 MB and every module pass's scratch piled up). The parser releases each instruction's and each
  function's scratch (marks), and the attribute-group merge per call.
- Leaks: ScalarEvolution freed only its top-level maps (every function's SCEV leaked its lists and a dozen maps:
  ~45 MB on SPASS); names of local values that left their symbol table were never freed (~100 MB on calls/n8000;
  now freed at the next pass boundary, `free_dropped_names`, since code may hold the string until then, e.g.
  take_name).
- Value-indexed caches of per-function facts (intrinsic base name, intrinsic id, TLI) are indexed by the function's
  row in ir.globals: by value id they grew with every value ever created (12 MB + 11 MB on SPASS).
- Module-wide solvers (CalledValuePropagation, IPSCCP) keep their maps on the heap and free them: rehashing in temp
  left the old storage behind (45 MB / 30 MB of temp on SPASS).
- SLP: buildTreeRec's copy of VL, its reuse indices and tryToFindDuplicates' unique list come from a stack of
  reusable heap buffers (slp_scratch_acquire); a failed two-operand reduction attempt releases its temp
  (diamonds/n8000: SLP's temp 610 MB -> 80 MB).
- Output is streamed to the file while printing (W.buf flushed per function past 1 MB) instead of building the whole
  text; the passes' reusable scratch (stamp-set pools, InstCombine's worklist maps, SLP buffers, temp's kept blocks)
  and the verifier's stamp arrays are freed before printing, where SPASS's peak was.
- Quadratic set scans: SCCP's removal of infeasible switch edges (`block_set_contains` per successor) and ADCE's
  BlocksWithDeadTerminators (a linear erase per block; now NONE-marked with an index map). switch/n32000 -O2:
  14.5G -> ~9G instructions.
- Fewer temp allocations on hot paths: `array_grow_for_add` bump-allocates temp arrays directly (was ~100
  instructions per growth through Basic.array_reserve and the allocator interface); `Small_Vec` (8 inline values,
  then temp) for the visited sets / work lists of stripPointerCasts*, stripAndAccumulateConstantOffsets,
  getUnderlyingObjects, BasicAA's getModRefInfoMask; pooled stamp sets (`bset_acquire`, `vset_acquire`, indexed by
  block number / value id / SCEV id) instead of temp Tables in CFG walks, ADCE, SCEV forget / visitAll / defining
  scope bound / loop guards, programUndefinedIfUndefOrPoison, LICM's loop RPO.
- Smaller things: APInt udivrem uses native division when both operands fit one word (SCEV ranges divide in doubled
  widths: 1.4% of SPASS was bit-serial division); `num_successors` / `succ_operand_index` inline the branch cases;
  tconcat/tdec instead of tprint (4 KB String_Builder memset) for names; InstCombine's visitAdd shares known bits
  between haveNoCommonBitsSet and the overflow checks (WithCache, as LLVM); `inst_md` skips the kind-name lookup for
  values without attachments.
- A real bug found by the name freeing: lowertypetests passed `ir.mds[tid].str` as an argument, which Jai passes by
  reference, and importing appended to ir.mds (read after free). Rule: don't pass a field of a growing table
  (`ir.mds[x].str`, `glob(x).name`, ...) to code that may append to that table; copy it into a local first.

Testing tools added: `JAI_TEMP_POISON=1` fills memory released by `ptemp_set_mark` (and SLP's scratch buffers) with
0xA5, so a use after a mark release shows up in sweeps instead of reading intact stale data. Under MALLOC_PERTURB_=165
three passing tests fail on origin/main already (LowerTypeTests/import.ll: fixed here; Coroutines/coro-split-dbg.ll and
CodeExtractor/PartialInlineDebug.ll: garbage atomGroup / keyInstructions, an uninitialized read in the debug-info
cloning, not investigated), so the round-2 claim "full ratchet also under MALLOC_PERTURB_" no longer holds.

Part 2 (jai_perf3_r2, 2026-12-09). Instructions executed (cachegrind, `opt -O2` unless noted), before (origin/main
with instruction-row recycling) -> after: allocas/n8000 4989M -> 4391M (-12%), calls/n500 9723M -> 8884M (-9%),
calls/n500 `-passes=inline` 8892M -> 7255M (-18%), diamonds/n2000 3630M -> 3285M (-10%), lua 9060M -> 8590M (-5%),
switch/n8000 -6%, straightline/n16000 -4%, SPASS 33.0G -> 31.2G (-5%). Peak RSS: calls/n8000 355 -> 297 MB,
sqlite3 164 -> 147 MB. What changed (all keep results, value ids and every iteration order identical):
- `impl/jai/modules/Hash_Table`: a copy of the compiler's Hash_Table (first in the import path, like
  Default_Allocator) whose `expand` reinserts with the stored hash instead of calling table_add (which rehashed and
  re-checked the load per entry), whose `_internal_resize_memory` doesn't clear the hashes twice, and whose
  `table_set` / `find_or_add` walk the probe sequence once (`find_or_add_slot`: the slot table_add would fill). The
  slot layout is the same as the original's, so iteration orders don't change. build.sh hashes the module.
- ConstantInt::get for one-word scalar ints (`const_int`, `const_int_words`) looks up a (type, word) cache before
  building and hashing the byte key of const_map (~10% of `-passes=inline` on calls/*: constant folding asks for
  null / all-ones constants per binop). Misses go through const_map, so ids are assigned as before; a hit is checked
  to still be C_INT (destroy_constant marks DEAD).
- `attr_set_merge` memoizes (a, b) -> merged set (interned, immutable sets; the inliner merges the same pair per call).
- programUndefinedIfUndefOrPoison's undef scan skips, inline, the opcodes that neither have well-defined operands nor
  can stop execution (`well_defined_ops_or_transfer_matter`): it runs up to 31 instructions per
  isGuaranteedNotToBeUndefOrPoison recursion level (allocas, diamonds).
- SLP: scalar_to_tree_entries / scalars_in_split_nodes / tryToFindDuplicates' position map use find_or_add (one
  walk instead of a find then a set; 16M adds on diamonds/n8000).
- A function's local symbol table shrinks (expand to a smaller power of two) when its count falls below 1/8 of its
  capacity: Hash_Table never shrinks, and on calls/n8000 every function kept the capacity of its peak during
  inlining (86 MB). Local symbol tables are only looked up, never iterated.
- The inliner releases the temp storage of a call site's cost analysis when it does not inline it (sqlite3: one
  inliner run over a large SCC kept 42 MB of temp, and temp blocks are kept for reuse, so that was permanent RSS).
  Not with -pass-remarks-output (remark_yaml can capture remark text in temp).
- Trap found on the way: `cast(u64) a << 32` is `cast(u64) (a << 32)` in Jai (cast binds looser than the
  operators), so a u32 shifted by 32 is 0. A memo keyed that way merged the wrong attribute sets (verifier errors,
  then a 10 GB runaway). Parenthesize: `(cast(u64) a) << 32`.
- Tried and dropped: LLVM codegen `.AGGRESSIVE` (no measurable change); `target_system_cpu = "x86-64-v3"` was only
  measured with the broken memo above, not conclusive.
Verified: full ratchet; -O1/-O2/-O3 sweeps and `inline --with-test-flags` under JAI_TEMP_POISON=1;
slp-vectorizer, instcombine, inline `--with-test-flags`; the tests/perf files at -O2 byte-identical to LLVM.

Still slow / next:
- The IR never frees value ids or use rows: the columns of erased values stay (SPASS -O2 creates 773K values for
  182K live; calls/n8000 1.44M for 73K live, and 2.8M use rows). Instruction rows are now recycled at pass
  boundaries (DESIGN.md §4 "Erase"; SPASS 644K -> 148K rows, calls/n8000 RSS 437 -> 355 MB). Reusing value ids
  would change every order that follows ids (hash tables keyed by value id, sorts by id standing in for addresses).
- CPU is spread thin: no function above ~2.5% self on SPASS. Inline cost analysis (calls/*): simplifyBinOp per
  instruction (~700 instructions per xor), call attribute queries; InstCombine's icmp/add visitors (13-16K
  instructions each, deep known-bits / range recursion); Jai Hash_Table adds (~4% in all, 150-200 instructions per
  add of a small temp table: first allocation, memset, rehash). Replacing Hash_Table would change iteration orders.
- SLP on switch/n32000 still takes 167 MB of temp in matchAssociativeReduction attempts (not released: the attempt
  may query SCEV, whose caches keep temp data); reassociate's pair maps are fixed. Same on oggenc: one SLP run keeps
  ~70 MB of temp (tree builds and cost computations of every attempt in the function: convert_to, VLOperands,
  processBuildVector, isGatherShuffledEntry), which is most of its 2.7x RSS. Releasing it per attempt needs SLP's
  pass-wide state (entries whose buffers are reused across trees, its tables) and SCEV off temp first.
- Where the instructions go now (part 2 profiles): calls/* is 45% inline cost analysis (CallAnalyzer visits ~8M
  instructions on n2000; simplifyBinOp per binop ~700 instructions, ~200 per instruction of loop overhead, call
  queries: TTI cost, canConstantFoldCallTo, memory effects ~250 each); diamonds/allocas: SLP over 4096-wide lists
  (the same work as LLVM, ~1.8x its instructions per element) and known-bits / num-sign-bits recursion in
  visitAdd (~2.5K instructions per known-bits call); SPASS: flat, nothing above 2.7% self.

## Performance, round 4 (jai_perf4, 2026-12): -O2 CPU and RSS

`./harness/run perf --impl jai --instr`, optimized build, ratios to LLVM, before (origin/main 78f43b3c) -> after
part 1 (use rows, SLP arena, fast paths) -> after part 2 (value names, rebased on the day's origin/main, which also
brought other agents' changes). Instruction counts are exact; CPU ratios are from a machine at load 10-27 (read
differences under ~15% as noise).

| benchmark | cpu | instr | rss |
| --- | ---: | ---: | ---: |
| compile/SPASS.ll -O2 | 1.32x -> 1.45x -> 1.34x | 1.84x -> 1.75x -> 1.75x | 2.06x -> 1.94x -> 1.86x |
| compile/lua.ll -O2 | 1.53x -> 1.53x -> 1.38x | 1.89x -> 1.77x -> 1.76x | 1.27x -> 1.20x -> 1.16x |
| compile/oggenc.ll -O2 | 1.28x -> 1.36x -> 1.31x | 1.52x -> 1.42x -> 1.42x | 2.57x -> 1.88x -> 1.84x |
| compile/sqlite3.ll -O2 | 1.51x -> 1.38x -> 1.54x | 1.96x -> 1.84x -> 1.84x | 1.84x -> 1.77x -> 1.72x |
| scaling/calls/n8000 -O2 | 1.77x -> 1.31x -> 1.29x | 2.09x -> 1.75x -> 1.72x | 2.60x -> 2.11x -> 1.91x |
| scaling/calls/n8000 -passes=inline | 2.05x -> 1.51x -> 1.39x | 2.46x -> 1.89x -> 1.86x | 2.57x -> 1.83x -> 1.72x |
| scaling/diamonds/n8000 -O2 | 1.50x -> 1.26x -> 1.48x | 1.73x -> 1.68x -> 1.68x | 2.03x -> 1.53x -> 1.51x |
| scaling/allocas/n8000 -O2 | 1.36x -> 1.22x -> 1.42x | 1.56x -> 1.51x -> 1.52x | 1.80x -> 1.42x -> 1.38x |
| scaling/switch/n32000 -O2 | 1.31x -> 1.02x -> 1.03x | 0.79x -> 0.74x -> 0.74x | 2.16x -> 1.14x -> 1.14x |
| scaling/loops/n8000 -O2 | 1.37x -> 1.30x -> 1.33x | 1.10x -> 1.06x -> 1.07x | 2.06x -> 1.98x -> 1.96x |
| scaling/straightline/n64000 -passes=instcombine | 2.18x -> 1.80x -> 2.01x | 2.13x -> 1.93x -> 1.94x | 1.73x -> 1.69x -> 1.66x |

All 40 rows: geomean instr 0.96x -> 0.94x -> 0.94x, cpu 0.80x -> 0.76x -> 0.78x, rss 1.23x -> 1.15x -> 1.13x. The parse-only rows (`opt`
alone) got ~0.5% more instructions (the value columns grow by 1.5x now, so more copies). Not at the goal (CPU <=
1.0x on -O2): see "Still slow" below.

How it was found: callgrind of ours and of LLVM's opt (not stripped: `valgrind --tool=callgrind
/opt/llvm-23.1.5/bin/opt ...` gives LLVM's per-function counts, and `--tree=caller` the call counts) side by side.
On calls/n2000 both make the same number of simplifyXorInst calls (3.3M) and computeKnownBits calls; ours cost
5.6x and ~3x per call. So the work is mostly per-call overhead, not algorithms: Jai procedure calls (multiple
returns go through stack slots, every callee-saved register is pushed, APInt and Known_Bits are 32 / 64 bytes by
value), not inlined across small helpers. For temp memory: a sampling hack in `ptemp_alloc` (x64 build: print
`context.stack_trace` every 64 KB allocated, plus the bytes in use and every mark release) and a script that keeps
the samples no later release freed showed what SLP's peak was made of.

What changed (results identical: full ratchet; sweeps with `JAI_TEMP_POISON=1` of -O1, -O2, -O3, slp-vectorizer,
inline and instcombine `--with-test-flags`, print<scalar-evolution>: 0 differs, the loud failures are the known
unsupported options):
- **Use rows are recycled** (DESIGN.md §4 Erase): an erased instruction's operand range and the range `grow_ops`
  leaves behind go to a free list per size at the pass boundary; calls/n8000 -O2 had 2.8M use rows for ~140K live.
- **SLP releases each attempt's temp** (DESIGN.md §5): BoUpSLP's containers, the block schedules (their
  ScheduleData deps are reused across trees), BatchAA, the te-list pool and the hor-reduction window loop's
  growing lists live in `slp_arena` (ptemp.jai `Arena`, freed at the end of the run); a tree attempt in
  tryToVectorizeList / vectorizeStoreChain (also after vectorizing), a reduction window in hr_try_to_reduce and a
  whole reduction attempt that vectorized nothing release their temp (`slp_attempt_begin/end`). Stale-tree queries
  between attempts (isVectorized, isGathered, isNotScheduled, deleteTree's harvesting) only read arena containers;
  the other arrays of a dead tree's entries stay in temp and are never read again. SLP's peak temp: oggenc 63 MB ->
  1 MB, switch/n8000 41 -> 7 MB, diamonds/n2000 ~20 -> 9 MB. The hor-reduction matcher reuses its per-node lists,
  and ReducedValsToOps got a hash index (hr_rv_ops was a linear scan).
- **Inline fast paths** for the matchers and APInt ops that run on every operand: `pm_apint`, `pm_int_pred`,
  `pm_zero`, `pm_undef`, `is_null_value`, `const_ap`, `fn_iid` and the one-word cases of ap_add/sub/mul/xor/not/
  neg/shl/lshr/zext/trunc/eq/ult/ctz/cto/popcount/from_u64/all_ones are `inline` procedures that answer the common
  case (a one-word scalar ConstantInt, a non-constant, a cached id) and call a `*_slow` copy of the original
  otherwise.
- Intrinsic checks by id instead of by name: `is_volatile`, `is_debug_or_pseudo_inst`, the assume check in
  `call_memory_effects` (intrinsic_id_of_call returned the base name string; 5M calls on calls/n2000).
- Caches: `attr_set_memory` reads a `mem` field computed when the interned attribute set is made (sets are
  immutable); `const_simple` (null/zero/undef/poison/token none) has a dense (kind, type) front cache (erase_inst
  asks for the poison of every erased value's type); `tli_get_lib_func` has the name-address cache tli_lookup_name
  has; `table_find_pointer` returns at once for an empty table (no hash).
- Local symbol tables use a word-at-a-time string hash (`Local_Symtab`; only looked up, never iterated): inlined
  names get long ("a.i.i.i..."), and fnv1a hashed them byte by byte; `set_name` inserts with one probe walk
  (`find_or_add_slot`).
- Smaller: `tti_instruction_cost` skips building the operand array for non-intrinsic calls; `vmap_set` and
  `hr_rv_ops` use `find_or_add`; `ap_udivrem` divides two-word values in registers (SCEV's doubled-width ranges
  went through 128 temp APInt steps per division: 1.4% of lua); quick rejects in simplifyXorInst's
  foldAndOrNot and foldLogicOfIsFPClass; the value columns grow by 1.5x instead of 2x past 4096 values.
- Part 2: a value's name is a u32 slot in `ir.name_pool` (`vname` / `vname_set`; 0 = no name) instead of a
  16-byte string per value id; `is_volatile` and `is_debug_or_pseudo_inst` are inline with the non-intrinsic case
  answered without a call.
- Tooling: `JAI_RSS_TRACE=1` also prints the value / use / instruction-row counts and capacities.

Traps found on the way: a Python search-and-replace that turned `hr_rv_ops_reset`'s body into a call to itself
(infinite recursion, segfault without a Jai stack trace: use gdb); the ratchet caught it. And the optimized compile
was OOM-killed twice while another agent's optimized build (5.5 GB) ran: the cgroup limit is 12 GB including
kernel memory, so wait for other `jai-linux ... optimized` processes before starting one.

Still slow / next:
- **Value ids are never reused**: calls/n8000 -O2 ends with 1.44M value ids for ~73K live values; the 9 value
  columns (45 bytes per value) and every dense per-value array of a pass (InstCombine's worklist maps, the
  verifier's stamps, ADCE) are sized by that: ~110 of its ~235 MB (massif). Reusing ids changes every order that
  follows ids (hash tables keyed by value id, sorts by id); worth trying with the -O2/-O3 sweeps as the judge. On
  SPASS the instruction rows (64 bytes, still doubling) and the dense per-value stamp arrays of the verifier and
  InstCombine (~20 MB) are the next items.
- CPU is spread over per-call overhead: inline cost analysis (calls/*: CallAnalyzer ~2.5x LLVM's instructions per
  analyzed instruction, ~1100 instructions per call site visited), InstCombine (2-3x: visitXor, SimplifyDemandedBits,
  icmp), known bits (~3x per computeKnownBits call), GVN (~3x), SCCP/BDCE (~2.5x). No single function above ~5%.
  Further gains need more inline fast paths in hot matchers, or smaller APInt / Known_Bits (APInt is 32 bytes
  because of the `w: [] u64` slice; LLVM's is 16).

## CGSCC, FunctionAttrs, inliner (L2.function-attrs COMPLETE 118/118; L2.inline COMPLETE 466/466)

- Files: `lazy_call_graph.jai` (LazyCallGraph.cpp + print-lcg), `cgscc_pm.jai` (CGSCCPassManager.cpp, the
  `cgscc(...)` / `devirt<N>(...)` adaptors), `pass_function_attrs.jai` (FunctionAttrs.cpp, ConstantRangeList),
  `inline_cost.jai` (InlineCost.cpp + TTI inlining hooks + CodeMetrics ephemeral values), `inline_function.jai`
  (InlineFunction.cpp + CloneAndPruneFunctionInto), `pass_inliner.jai` (Inliner.cpp, AlwaysInliner.cpp,
  ModuleInliner.cpp, InlineOrder.cpp, the default InlineAdvisor, `inliner-wrapper`), `psi.jai` (ProfileSummaryInfo,
  ProfileSummary::getFromMD, SizeOpts' block query). DESIGN.md "CGSCC".
- Sweeps, every round-tripping corpus file, 0 differs: `cgscc(function-attrs)`, `inline`, `always-inline`,
  `module-inline`, `inliner-wrapper`, `require<profile-summary>,cgscc(inline)`, `cgscc(function-attrs,inline)`,
  `cgscc(inline,function(instcombine,simplifycfg))`, all also `--with-test-flags`;
  `cgscc(devirt<4>(inline,function(sroa,instcombine)))` 0 differs whole-file, 1 with test flags
  (InstCombine/new-delete-msvc.ll: an instcombine-only Windows `operator new/delete` pair, not an inliner issue).
  print-lcg: 7753/7754 identical; Analysis/GlobalsModRef/pr12351.ll differs (not investigated).
- APIs others can use: `lcg_get()` / `lcg_invalidate()`, `run_cgscc_adaptor`, `inline_function(cb, *ifi, merge_attrs,
  *aar, insert_lifetime, track_inlined_call_sites)`, `get_inline_cost(cb, params)`, `get_inline_params_t(threshold)`,
  `is_inline_viable(f)`, `get_attribute_based_inlining_decision`, `clone_and_prune_function_into`,
  `update_profile_callee`, `scale_prof_data`, `fn_set_entry_count`, `psi_get()` / `psi_cached_or_null()` /
  `psi_require()`, `psi_is_hot_call_site`, `should_optimize_for_size_bb(bb, psi, bfi)`, `value_is_rauwd(old, new)`
  (ValueHandleBase::ValueIsRAUWd without moving uses), `vmap_track_begin/_end` (tracking Value_Maps).
- ProfileSummaryInfo: `psi_cached` (passes.jai) = the module analysis exists; `require<profile-summary>` and
  `always-inline` (MAM.getResult) set it.
- Ported in jai_tails (2026-11): salvageKnowledge(&CB, AC) in InlineFunction (so `--enable-knowledge-retention` works
  under cgscc / the inliners), X86TTIImpl::areTypesABICompatible in areInlineCompatible (reuses attributor_mem.jai's
  ap_are_types_abi_compatible_for), tryPromoteCall's promoteCall (wpd_function_at_vtable_offset + atr_promote_call),
  strictfp hosts (PruningFunctionCloner::cloneInstruction: constrained intrinsics with round.tonearest /
  fpexcept.ignore, `strictfp` on every cloned call; the `.strict` name is overwritten by CloneBlock's suffix rename),
  inlineRetainOrClaimRVCalls, propagateMemProfMetadata with memory_profile_info.jai (MemoryProfileInfo.cpp's
  CallStackTrie built from existing MIB metadata; also for the profile passes). L2.inline COMPLETE 466/466.
  Sweeps: inline 10923/10923, --with-test-flags 0 differs, --enable-knowledge-retention and
  -memprof-callsite-cold-threshold=50 0 differs.
- Fail loudly: the ML advisors, the MDNodeMapper, -memprof-report-hinted-sizes messages.
- The CGSCC replay advisor (`-cgscc-inline-replay`, jai_small_gaps 2026-12): `cgscc_replay` (pass_inliner.jai) is a
  `Replay_Inline` (pass_sample_profile.jai, shared with the sample profile loader's replay: `replay_inline_load`,
  `replay_inline_advice`, `format_call_site_location`), loaded once at the first inliner run / inliner-wrapper.
  Sweep `inline` with an empty replay file, Module scope, AlwaysInline fallback (everything inlined): 11981 identical,
  0 differs, 2 loud (MergeFunc/crash2.ll and functions.ll: exponential inlining, LLVM writes 240 MB; we time out).
- Trap: InstCombine's transformConstExprCastCall must call `value_is_rauwd(call, new_call)` when the old call has no
  uses: the CGSCC devirt wrapper's WeakVH on the call follows it, otherwise devirt<N> sees a "new" direct call and
  repeats (Inline/inline-indirect-chain.ll).
- Perf (`./harness/run perf`, optimized build, `-passes=inline` on scaling/calls): 3.9x / 3.9x / 3.5x LLVM's time at
  n = 500 / 2000 / 8000, scaling exponent 0.92 (LLVM 0.97). callgrind (x64 build, 120 functions): the same number of
  simplifyBinOp calls as LLVM (454,972); ~90% of the time is the shared InstSimplify / ConstantFold code called by
  CallAnalyzer::visitBinaryOperator (constant creation hashes a key per folded constant).


## Attributor (`attributor`, `attributor-cgscc`, `attributor-light`, `attributor-light-cgscc`; L1.extra.attributor)

- Files (Attributor.cpp + AttributorAttributes.cpp, about 9.8k lines):
  - `attributor.jai`: the framework. IRPosition as `Irp{enc, v}` with LLVM's encoding bits, the integer states as
    `Bstate{known, assumed, best}`, `Abs_Attr` rows indexed by u32 with a per-kind extension `x` (`*_ext(i)`
    accessors), getOrCreateAAFor = `atr_get_aa`, runTillFixpoint, manifest + AttrsMap, seeding, the
    InformationCache, the MustBeExecutedContextExplorer (`mbe_*`), the cl::opts (`atr_parse_cl_opt`), the passes.
  - `attributor_aas.jai`: the dispatch (`aa_construct` / `aa_initialize` / `aa_update_impl` / `aa_manifest`,
    switches on (kind, position kind)) and the 17 light AAs.
  - `attributor_query.jai`: liveness queries, the checkForAll* iterators, AbstractCallSite (`Acs`, `acs_*`),
    checkForAllUses, getAssumedSimplifiedValues, potential copies, reachability.
  - `attributor_dead.jai` (AAIsDead, AAUndefinedBehavior), `attributor_values.jai` (AAPotentialValues,
    AAPotentialConstantValues, AAValueConstantRange, the generic clamps), `attributor_ptrinfo.jai` (AAPointerInfo),
    `attributor_misc.jai` (NoAlias, Dereferenceable, Align, NoUndef, InstanceInfo, AssumptionInfo, GlobalValueInfo,
    IndirectCallInfo, InvariantLoadPointer, AddressSpace, AllocationInfo, NonConvergent), `attributor_mem.jai`
    (HeapToStack, PrivatizablePtr), `attributor_cleanup.jai` (changeAfterManifest, cleanupIR, signature rewrites,
    indirect call specialization / promoteCall, wrappers, internalization, the CallGraphUpdater steps).
  - knowledge/llvm/attributor.md has the behaviour that matters.
- No closures in Jai: the checkForAll* walks are `for_expansion` iterators (`atr_insts`, `atr_call_like_insts`,
  `atr_rw_insts`, `atr_call_sites` with `it` the call and `acs` the AbstractCallSite) that keep LLVM's interleaving of
  liveness checks and predicate; the body clears `ok` and breaks when the predicate fails. checkForAllUses is an
  explicit walk (`atr_uses_begin` / `atr_uses_next` / `atr_uses_follow`, the EquivalentUseCB as an `EQU_*` kind).
- `optional<Value *>`: `OV_NOVAL` is std::nullopt, `NONE` is nullptr.
- Memory: one run's AAs, extensions, information cache and bookkeeping live in `atr_pool` (a Flat_Pool reset by
  `atr_reset`). Allocate AA state with `atr_new(T)`, which also points every [..] array and Table *directly inside*
  T at the pool. Arrays created later (locals stored into the state, table values) keep their allocator and leak
  per run; that is small. Without the pool the CGSCC pass grew by ~40 MB/s on SPASS.ll (every run's 1-2k AAs kept,
  OOM-killed after 3 min); with it SPASS peaks at 730 MB.
- Trap: `Mbec_State` and followUsesInMBEC hold pointers into an AA's state; follow-ups that create AAs can reach the
  AA being initialized through the map: update its state in place, never a local copy.
- Trap: `md_node_op` returns only MDNode operands; the integer operands of `!callback` encodings need `md_op`.
- Call-site-specific deduction (jai_misc_tail): `Irp.ctx` is IRPosition's CallBaseContext (NONE by default;
  `atr_get_aa` strips it unless `-attributor-enable-call-site-specific-deduction`, so the default path is
  unchanged). It is part of the AA map key: `irp_key` puts an interned context index (`atr_ctx_index`) in bits
  48..63. Threaded exactly where LLVM passes `getCallBaseContext()` (knowledge/llvm/attributor.md lists them); a
  context call with fewer arguments than the callee has parameters fails loudly (LLVM reads past the operands).
- `-attributor-print-dep` (attributor_print.jai): AADepGraph::print with every getAsStr (also the OpenMPOpt AAs),
  IRPosition printing, the potential-value set printers and the Value::print cases (instruction, global variable,
  block, constant/argument, MDString). AAAssumptionInfo's assumed set prints in DenseSet<StringRef> order, so
  `Set_Contents` is now a simulation of LLVM 23's DenseMap layout (`Str_Dset`: xxh3 ^ the release seed, linear
  probing, backward-shift deletion, remove_if + rehash for set_intersect).
- Unsupported, fails loudly: `-attributor-print-call-graph` / `-attributor-dump-dep-graph` (pointer-valued DOT output),
  several privatizing signature rewrites with call sites in one caller (DenseMap pointer order, see knowledge),
  GPU address spaces (AAAddressSpace / AANoAliasAddrSpace are pessimistic on x86), deep wrappers in the CGSCC pass,
  promoting a call with a byval/inalloca argument of another type or an invoke with another return type.
- Status: L1.extra.attributor 347/349 (the 2 left: the DenseMap-order signature rewrites, loud by policy).
  Sweeps with `-attributor-enable-call-site-specific-deduction` (`attributor`, `attributor-cgscc`, whole corpus):
  0 differs; `-attributor-print-dep` (`--analysis`, both passes, whole corpus, also with call-site-specific
  deduction over Transforms/Attributor): see the sweep notes below. Sweeps `attributor` and
  `attributor-cgscc`, plain, `--with-test-flags` and over tests/perf/compile: 0 differs, 0 bad-ir; loud: the DenseMap
  order (4 files), knownbits-x86-hadd-hsub (ValueTracking), and redundant-left-shift-input-masking-no-widen.ll
  (`i5754496`: LLVM needs 2 min; we get OOM-killed in the APInt code).
- Compile time, x64 build, SPASS.ll: `attributor` 38 s vs LLVM 4.9 s; `attributor-cgscc` 190 s vs LLVM 18 s.
  The ratio (8-10x) is the x64 build's usual one; no perf benchmark runs these passes.
- Next steps:
  1. (done) call-site-specific deduction, -attributor-print-dep.
  2. The privatizing-rewrite name order is a DenseMap<Function *> walk: only reachable by guessing allocation
     addresses; keep it loud.
  3. Profile the CGSCC pass with the optimized build (`harness/run perf` has no benchmark for it yet).

- `-attributor-print-call-graph` (jai_tails 2026-11): populateAll creates AACallEdges for every function before the
  fixpoint (this changes the IR, so it is not just a printer); print writes the DOT graph to stdout with made-up node
  addresses (LLVM prints pointers). The node and edge order matched LLVM on all Attributor tests that don't fail.

## Code extraction: CodeExtractor, PartialInliner, HotColdSplitting, LoopExtractor, BlockExtractor (L1.extra.code-extraction COMPLETE 194/194)

- Files: `code_extractor.jai` (CodeExtractor.cpp incl. the debug-info fixup), `pass_partial_inliner.jai`
  (PartialInlining.cpp, single- and multi-region), `pass_hot_cold_split.jai` (HotColdSplitting.cpp),
  `pass_loop_extract.jai` (LoopExtractor.cpp and BlockExtractor.cpp). `clone_function(f, *vm)`
  (function_specialization.jai) is LLVM's CloneFunction. `bpi_calculate(..., no_tli = true)` is
  BranchProbabilityInfo(F, LI) without a TLI, as PartialInliner builds it for the clone. Facts:
  knowledge/llvm/code-extraction.md.
- `ce_new(..., suffix, void_return_with_single_output = true)`: the default matches LLVM's constructor; PI and
  HotColdSplit pass false.
- Trap (verified against the assertions opt): computeOutliningInfo's `HasNonEntryPred` lambda captures the `Entries`
  set *by value* before the peeling loop, so a block whose predecessor was only peeled in that loop stops the
  peeling (Inline/inline-byval-bonus.ll: 2 entries, not 4).
- Moving blocks/instructions into the outlined function drops their names from the old function's symbol table and
  re-adds them in the new one (instructions, then the block), like BasicBlock::setParent.
- `ce_extract_code_region` drops the old function's cached analyses (`table_remove(*fam, old)`); LoopExtractor keeps
  using the DT / LoopInfo pointers it already holds, but a later pass recomputes LoopInfo where LLVM keeps the
  preserved (erased-loop) one.
- `inline_function(..., forward_var_args_to)` is InlineFunction's ForwardVarArgsTo (only partial inlining uses it).
- Findings outside these passes: x86_fp80 `+snan(0x0)` from the per-function split reparses to `+snan(0x1)` (the
  only per-function differences); `print<da>` interleaves a `+mpx` target warning differently on stderr.
- Not ported (fail loudly): aggregate arguments, explicit allocation/deallocation blocks, out-of-region lifetime
  markers on in-region casts of an alloca; partial inlining of a function referenced by a blockaddress.
  Remarks: see "Optimization remarks" (partial-inlining, hotcoldsplit).
- Sweeps (0 differs everywhere): `hotcoldsplit` 10807/10807, `-hotcoldsplit-threshold=-1` 10790/10791 whole-file and
  83347/83350 per function (the x86_fp80 parse issue), `--with-test-flags` (also with threshold -1) 0 differs, loud =
  other passes' options; `loop-extract` 10803/10803, `function(loop-simplify),loop-extract` 10804/10804 and per
  function 83444/83446 (x86_fp80); `extract-blocks` 10809/10809; `partial-inliner` 10806/10807 with and without
  `-skip-partial-inlining-cost-analysis`, `-min-block-execution=1`, `-pi-force-live-exit-outline` (1 loud:
  blockaddress), `--with-test-flags` 0 differs; tests/perf/compile `function(sroa),hotcoldsplit`,
  `hotcoldsplit -hotcoldsplit-threshold=-1`, `function(loop-simplify),loop-extract`, `partial-inliner` 4/4.
  Debugging aids: JAI_PI_DEBUG prints the outlining costs and the module before the partial inlining, JAI_IC_DEBUG
  prints the CallAnalyzer counters LLVM's `-debug-only=inline-cost` prints.

## IRSimilarityIdentifier, IROutliner (L1.extra.ir-outliner COMPLETE 188/188; /root/jai_outline_r)

- Files: `ir_similarity.jai` (IRSimilarityIdentifier.cpp, SuffixTree.cpp, `print-ir-similarity`),
  `pass_ir_outliner.jai` (IROutliner.cpp, `iroutliner`; also reachable through `-ir-outliner` in default<O*>).
  Facts: knowledge/llvm/ir-outliner.md.
- `Dm32` (ir_similarity.jai) is a bucket-exact model of LLVM 23's `DenseMap<unsigned, unsigned>` / `DenseSet`
  (linear probing, Algorithm R erase, clear/shrink, remove_if rehash, copy): use it wherever LLVM iterates a map with
  integer keys and the order shows. `dm32_alloc` must give the map fresh buffers: `grow` keeps reading the old ones.
- The IRInstructionDataList is rows of `irsim.data` with simple_ilist's exact link updates (row 0 = sentinel), because
  populateMapper links a row to itself and the outliner then inserts/erases around it (knowledge file).
- Address order: CheckLargerCands computes the canonical numbering for every larger-candidate choice LLVM could make
  (pointer-order DenseSets) and fails loudly only if they differ; the outliner fails loudly for a region with two or
  more exit blocks that contribute PHINode outputs (SmallPtrSet order). Neither fires on the corpus.
- Traps met: `fn_add_fn_attr` replaces by kind, and every string attribute is one kind (`.STRING_ATTR`): adding a
  string attribute with it drops the others; use `fn_add_fn_str_attr`. `attr_set_items` is a view into the attribute
  pool, which adding attributes can move: copy the items first. `inst_insert_before` does not move the position's
  debug records; LLVM's insert at an `Instruction *` (no head bit) makes the new instruction adopt them.
- `ce_extract_code_region(ce, cache, inputs_out, outputs_out)` hands back the inputs/outputs (the
  extractCodeRegion(CEAC, Inputs, Outputs) overload).
- Not ported: the multi-module
  findSimilarity(ArrayRef<Module>), SuffixTree's OutlinerLeafDescendants mode (MachineOutliner only).
- Debugging aid: JAI_IOR_DEBUG prints the module before and after each extraction and after the reattach.
- Sweeps (0 differs everywhere): `print-ir-similarity` 10812/10812 identical, `--with-test-flags` 13008/13628 (loud
  = other passes' options); `iroutliner -ir-outlining-no-cost` 10702/10702 (110 LLVM failures skipped), `iroutliner`
  (cost model) 10805/10805, `--with-test-flags` with and without the cost model 0 differs (loud = other options),
  `-no-ir-sim-branch-matching`, `-ir-sim-calls-by-name -enable-linkonceodr-ir-outlining`,
  `-no-ir-sim-intrinsics -no-ir-sim-indirect-calls` 0 differs; tests/perf/compile `iroutliner` with and without the
  cost model and `print-ir-similarity` 4/4; `-O2 -ir-outliner` 2/4 (sqlite3.ll: the PHINode-exit address order, loud;
  SPASS.ll: -O2 alone is over the CPU limit).
- Perf (x64 build, `-passes=iroutliner -disable-output`): SPASS.ll 13.5 s (LLVM 2.5 s), sqlite3.ll 10.4 s (LLVM 5.5 s
  with -ir-outlining-no-cost, 3.7 s with the cost model), lua.ll 2.4 s (0.7 s). Most of SPASS.ll's time is
  findCandidates computing the canonical numbering for every possible larger-candidate choice (354k choices);
  the CodeExtractorAnalysisCache of the analysis phase is lazy (`ce_cache_lazy`) because building it per region
  over the whole function dominated sqlite3.ll. JAI_IRSIM_TIME prints the suffix tree / findCandidates times.

## LoopVectorize (L1.vectorize.loop 463/468 opt, 468/468 roundtrip; .outer/.reductions/.tail-folding/.epilogue COMPLETE)

- Files: `iv_descriptors.jai` (IVDescriptors.cpp), `lv_legality.jai` (LoopVectorizationLegality, LoopVectorizeHints,
  isDereferenceableAndAlignedInLoop), `lv_pass.jai` (runImpl / processLoop, computeMaxVF, collectValuesToIgnore, every
  cl::opt in `lv_opts`), `lv_cm.jai` (widening decisions incl. interleave groups, uniforms, scalars, X86 masked /
  gather legality), `lv_cost.jai` (the legacy LoopVectorizationCostModel costs: getInstructionCost and its memory /
  scalarization / call / div-rem / reduction-pattern helpers, collectInstsToScalarize + computePredInstDiscount,
  expectedCost, getPredBlockCostDivisor, interleave-group costs), `lv_interleave.jai` (InterleavedAccessInfo),
  `lv_plan.jai` (plan(), tryToBuildVPlan1 / buildVPlans / tryToBuildVPlan, the recipe builder, mem-op and call
  widening decisions, reductions result computation, FOR middle users, computeMinimumValueSizes), `lv_execute.jai`
  (the processLoop tail after computeBestVF: GeneratedRTChecks, isOutsideLoopWorkProfitable, epilogue gate,
  executePlan, skeleton, loop metadata, legacyCSE), `vplan*.jai`: `vplan.jai` (data model, VPBuilder, VPDT),
  `vplan_utils.jai`, `vplan_props.jai`, `vplan_construction.jai` (incl. foldTailByMasking, LoopVersioning noalias
  metadata `Lv_Noalias`), `vplan_simplify.jai`, `vplan_transforms.jai` (optimize(), licm, truncateToMinimalBitwidths,
  reassociateHeaderMask, materializeHeaderMask, ...), `vplan_predicator.jai`, `vplan_unroll.jai` (unrollByUF,
  replicateByVF), `vplan_replicate.jai` (replicate regions: create / sink / merge, unroll by UF, dissolve by VF, block
  and region cloning), `vplan_interleave.jai` (VPInterleaveRecipe, createInterleaveGroups, the narrowInterleaveGroups
  checks), `vplan_cost.jai` (VPCostContext, every recipe's computeCost, VPlan / region / block cost, precomputeCosts,
  cost(), computeBestVF, isMoreProfitable, willGenerateVectors, calculateRegisterUsageForPlan, selectInterleaveCount),
  `vplan_exec_transforms.jai`, `vplan_execute.jai`, `vplan_print.jai`; the X86 interleaved-access costs are
  `tti_interleaved.jai` (tables generated into gen_x86_tti.jai, keyed by the factor). `lv_epilogue.jai`: epilogue
  vectorization (selectBestEpiloguePlan, preparePlanForMain/EpilogueVectorLoop, connectEpilogueVectorLoop); the two
  executePlan runs share `lvp_execute_plan` (its `kind` parameter is EpilogueVectorizationKind).
- Done: the whole cost-model path for fixed VFs (legacy + VPlan costs, VF selection with isMoreProfitable and the
  trip-count tie breaks, interleave-count selection with register usage, the runtime-check / minimum-profitable
  trip-count gate), call widening (intrinsic vs. scalarized; vector library variants still loud), predicated
  scalarization with replicate regions, interleave groups (loads and stores, gaps without masks, reverse groups),
  tail folding by masking with the data-without-lane-mask style (header mask, masked loads / stores, tail-folded
  reductions and live-outs, narrowed canonical IVs), plus everything listed for the forced-VF path before. Then
  (jai_loopvec4): epilogue vectorization incl. forced epilogue VFs, optimizeFindIVReductions (sentinel and AnyOf
  forms), handleMultiUseReductions (+ handleFirstArgMinOrMax), replaceSymbolicStrides, the narrowInterleaveGroups
  transform, vector-library / VFDatabase variants (VPWidenCallRecipe), read-only uncountable early exits (dispatch
  blocks, FirstActiveLane / cttz.elts), LastActiveLane expansion, branch weights and estimated trip counts, final
  invariant stores of reductions, switches in the loop (switch edge masks), hoistPredicatedLoads /
  sinkPredicatedStores. `-passes=loop-vectorize` on the IR LLVM's -O2 pipeline feeds to LoopVectorize for every e2e /
  function / -O2-imported / perf file (`tools/o2_lv_inputs.py`, 919 modules): all identical.
- **Costs are fixed point**: LLVM 23's InstructionCost stores 4 * the cost (CostGranularity), so a block divided by a
  block-frequency divisor gives e.g. 8.5. The LV computes in that domain: `Lc` (= Cost scaled by 4; COST_INVALID is
  still invalid), `lcv` converts a TTI answer, `lt_*` wrap the tti_* queries, `lc_value` is getValue() (truncating),
  `lc_str` prints like InstructionCost::print. Keep TTI code in plain integers; only the LV scales.
- Debugging: `JAI_LV_DEBUG=1 bin/opt ...` prints LLVM's `-debug-only=loop-vectorize` cost lines ("LV: Scalar loop
  costs", "Cost of C for VF V: <recipe>", "Cost for VF V: C", "LV: Selecting VF", "LV: IC is" ...).
  `tools/lv_cost_compare.py FILE...` (or `-l results.tsv`) runs the assertions opt and ours on each `; @opt:` line
  and prints the first differing decision line and the first differing per-recipe cost. Over all LoopVectorize tests
  only `optimal-epilog-vectorization.ll` (forced epilogue VF, loud anyway) differs. `JAI_VPLAN_DEBUG=1` dumps plans.
- Sweeps `--passes loop-vectorize` (plain 8065 identical / 14 loud; `--with-test-flags` 10260 / 183 loud;
  `--with-test-flags --per-function` 97243 / 796 loud): 0 differs, 0 bad-ir. `sroa,loop-vectorize` on tests/perf/compile/*: 4/4
  identical. LV time is negligible next to sroa there.
- `tools/o2_lv_inputs.py OUT FILE...` collects (with LLVM's `-O2 -print-before=loop-vectorize`) the modules the -O2
  pipeline hands to LoopVectorize; `--compare OUT` runs both opts on them. Useful to rank what -O2 needs.
- Traps met: VPRegionValue is a VPSymbolicValue (m_LiveIn, getValueForPart, State.get accept it); int_pred_ty matchers
  look through Broadcast; m_Not also matches `xor x, -1`; GeneratedRTChecks treat a check folded to false as no
  check; handleFindLastReductions' `hasScalarVFOnly()` is false while building; a replicate clone is unnamed;
  VPlan live-in intrinsic folding is simplifyIntrinsic; createScalarCast without flags uses getDefaultFlags; X86 does
  not override enableMaskedInterleavedAccessVectorization; `int IndexA` in analyzeInterleaving truncates;
  getCostForRecipeWithOpcode's select matchers keep their last (partial) bindings (an OR's second operand info can be
  the `true` constant); isUniformAfterVectorization returns true for VF 1 *before* the pseudo-probe check;
  supportsEfficientVectorElementLoadStore is false, so scalarized loads do pay the insert overhead; the
  interleave-group metadata (addMetadata) intersects the members in DenseMap<int32_t> order (bucket (k * 37) & 63).
  `array_add(*vb(b).succs, vp_create_basic_block(...))` is a use-after-realloc: Jai evaluates `*vb(b).succs` (a
  pointer into `vpl.blocks`) before the call grows the array; create the block into a local first (a switch with
  four cases lost a successor this way). The same holds for `vr(r)` / `vv(v)` pointers across recipe / value creation.

- jai_loopvec5 added: in-loop and ordered reductions (createInLoopReductionRecipes, VPReductionRecipe execute,
  getReductionPatternCost in the legacy model), VPExpressionRecipe + convertToAbstractRecipes (`vplan_expression.jai`:
  member recipes are unlinked rows in `expr_recipes`, placeholders are symbolic values; `vp_duplicate` rebuilds the
  members' user lists), handleMaxMinNumReductions, masked div/rem intrinsics, active lane masks (both styles, the
  ALM phi), masked interleave groups, -force-partial-aliasing-vectorization (alias mask check block), outer-loop
  vectorization (VPlan-native path; the recipe/execution code was already there, the gates were legality, the outer
  VF heuristic, nested regions with a null-typed canonical IV and tryToConvertVPInstructionsToVPRecipes), scalable VFs
  (forced `vscale x N` widths, `-scalable-vectorization` on NoTTI: scalable max VFs, vscale expansion, ScalableLast
  lanes encoded as `LANE_SCALABLE_LAST | k` in vs_get_lane, splats/step vectors/splices/reverses/interleaves via
  intrinsics), struct-typed values (sincos-style intrinsics, extractvalue widening, BuildStructVector), discriminators
  (cloneByMultiplyingDuplicationFactor, also in LoopUnroll), replicated assumes registered in the AssumptionCache,
  operand bundles on widened calls, dereferenceable assumptions, X86 reg usage of extended vector types.
- Traps met (jai_loopvec5): the VPTransformState and epilogue-resume builders are `IRBuilder<>` (ConstantFolder):
  never use InstSimplify-folding helpers (`isf_*`) there (`icmp eq (xor x, true), false` must stay); ConstantFolder
  does not fold intrinsic calls either; `int Stride = getPtrStride(...)` truncates (INT64_MAX is -1, so such
  accesses are reverse-consecutive); isOutsideLoopWorkProfitable receives processLoop's *local* SEL, not the CM's
  (which changes when tail folding fails); a NumActiveLanes VPInstruction does not name its call; outer loops get no
  computeMinimalBitwidths and no LoopAccessInfo (laa is null); a scalable forced width makes supportsScalableVectors
  true even without -force-target-supports-scalable-vectors; for scalable VFs collectLoopScalars only copies the
  uniforms and assume/lifetime replicates become single scalars; X86 getRegisterBitWidth(scalable) is 0, NoTTI's is
  `vscale x 32`. Never push from the middle of a rebase (HEAD is detached there; `git status` first).
- Sweeps at the end of jai_loopvec5: plain, `--with-test-flags`, `--with-test-flags --per-function` (0 differs),
  `sroa,loop-vectorize` on tests/perf/compile, the 919 + 76 -O2 inputs (`tools/o2_lv_inputs.py --compare`): all
  identical; plus extra-flag sweeps that found real bugs: `-prefer-inloop-reductions`, `-force-ordered-reductions`,
  tail folding styles `data` / `data-and-control` with `-tail-folding-policy=prefer-fold-tail`,
  `-force-partial-aliasing-vectorization`, masked interleaving, `-enable-vplan-native-path`,
  `-vplan-build-outerloop-stress-test`, `-force-vector-width=vscale x 4`, `-scalable-vectorization=on
  -force-target-supports-scalable-vectors`, avx2 / avx512 triples, epilogue-forced VFs: all 0 differs.

- `replace-with-veclib` (pass_replace_with_veclib.jai, ReplaceWithVeclib.cpp; jai_tails 2026-11): also llc's IR
  pass. It uses its own TTI-less isVectorIntrinsicWithOverloadTypeAtArg / ...ScalarOpAtArg (VP casts, EVL operands,
  target intrinsics fall through to the generic rules), unlike vplan_execute.jai's, which fails loudly on VP/x86.
  Sweeps: replace-with-veclib with -vector-library=AMDLIBM/SVML/LIBMVEC/sleefgnuabi/ArmPL -mattr=avx512f 10923/10923;
  inject-tli-mappings,loop-vectorize,replace-with-veclib with SVML 10917/10917; --with-test-flags 0 differs.

- Remarks (see "Optimization remarks" below): every LV / LAA / VPlan remark is ported; any `-pass-remarks*` flag
  matching `loop-vectorize` turns on ORE->allowExtraAnalysis in legality (every check runs; `lv_do_extra_analysis`)
  and ORE->enabled(), which tags the loops with `llvm.loop.vectorize.body` / `llvm.loop.vectorize.epilogue`.

- Histograms (`-enable-histogram-loop-vectorization`, jai_tails 2026-11): legality's
  canVectorizeIndirectUnsafeDependences + findHistogram (`Lvl.histograms`), widenIfHistogram in
  lvp_make_mem_op_widening_decisions (after the reduction stores and the scalar-VF clamp), VPHistogramRecipe
  execute/cost (`lv_histogram_cost`, shared with the legacy CM's Add/Sub), the X86 type-based cost of
  histogram.add (uadd.sat/umax/umin stay loud), no scalar interleaving with histograms. tests/pass/loop-vectorize/
  histogram-variants.ll covers sub, constant increments, masks (tail folding, conditional) and X86 (avx512f).
  Sweeps with the flag (plain, x86 avx2, -force-vector-width=4): 0 differs.

### LoopVectorize next steps (each fails loudly with the quoted message today)

1. Histograms (`-enable-histogram-loop-vectorization`, 1 test): LAA histogram detection, VPHistogramRecipe.
2. EVL tail folding (`-force-tail-folding-style=data-with-evl`; needs a target with active vector length, so only
   forced): VPWidenLoadEVL / StoreEVL / ReductionEVL / InterleaveEVL recipes, addExplicitVectorLength.
3. A cached ProfileSummaryInfo (`require<profile-summary>`, optsize.ll: PGSO), the `replace-with-veclib` and
   `pseudo-probe` passes (other units' tests that run LV).
4. Uncountable exits with side effects (-enable-early-exit-vectorization-with-side-effects).
5. Scalable leftovers: epilogue vectorization of scalable main loops, scalable epilogue VFs, scalable masks for gaps.
6. `-enable-wide-lane-mask` (tryToReplaceALMWithWideALM), partial reductions (only reachable on targets with
   partial-reduction costs), willGenerateVectors with an EXPRESSION recipe (llvm_unreachable in LLVM).

## IPO: GlobalOpt, GlobalDCE, ConstantMerge, Internalize, DeadArgElim, ArgumentPromotion (L2.globals 443/450, L2.ipo-args COMPLETE 206/206)

- Files: `ipo_utils.jai` (GlobalValue/GlobalVariable/Function helpers: linkage predicates, setLinkage, getComdat,
  copyAttributesFrom, setInitializer, deleteBody, eraseFromParent incl. metadata, destroyConstant,
  collectUsedGlobalVariables, CtorUtils' optimizeGlobalCtorsList, GlobalStatus, and the signature-rewriting helpers
  `ipo_fn_create` / `ipo_fn_copy_attributes_from` / `ipo_fn_splice_body` / `ipo_create_call_like`),
  `evaluator.jai` (Evaluator; MutableValue/MutableAggregate are rows), `pass_global_opt.jai`, `pass_global_dce.jai`
  (+ TypeMetadataUtils' getPointerAtOffset), `pass_constant_merge.jai`, `pass_strip_dead_prototypes.jai`,
  `pass_elim_avail_extern.jai` (+ getUniqueModuleId), `pass_internalize.jai` (+ GlobPattern matching),
  `pass_assign_guid.jai`, `md5.jai`, `pass_dead_arg_elim.jai`, `pass_arg_promotion.jai` (a CGSCC pass:
  `run_cgscc_pass` case). knowledge/llvm/ipo-globals-and-arguments.md has the LLVM facts.
- Sweeps, every round-tripping file, 0 differs plain and `--with-test-flags`: globalopt (also `--per-function`),
  globaldce, constmerge, strip-dead-prototypes, elim-avail-extern, internalize, deadargelim,
  `deadargelim,function(instcombine),function(dce)`, argpromotion. Remaining L2.globals failures need `-O2`,
  `lto<O2>`, `default<O0>` or early-cse.
- Traps: a blockaddress is a constant *user* of its function in our IR but not in LLVM 23: skip `C_BLOCKADDR` users
  whenever a pass walks a function's uses (`go_users`, `dae_call_users`, `ap_fn_users`, `fn_use_empty`;
  `fn_has_address_taken` now skips them too). RAUW of a global or argument must also move its metadata
  (`ipo_rauw` / `rauw_with_metadata`); erasing a global goes through `gv_erase_from_parent` (MetadataAsValue
  operands become `!{}`, MDTuple operands null). Module lists are plain arrays: `list_index_of_hint` keeps the
  early-inc loops linear.
- `-f` and `-emulated-tls` are accepted and ignored by opt_main (they don't change IR passes).
- Fail loudly: X86 areTypesABICompatible for extended
  value types / AVX-512 masks / bf16 across subtargets, rewriting callbr call sites, replacing the type of a uniqued
  DISubprogram.
- Perf (optimized build): `-passes=globalopt` on scaling/globals 0.73-0.87x LLVM's CPU, k = 1.00 (LLVM 1.09);
  globalopt / globaldce / deadargelim / argpromotion on SPASS.ll and sqlite3.ll are below LLVM's time.

## L1.scalar-misc: LowerExpect, LowerConstantIntrinsics, InferAlignment, DivRemPairs, Float2Int, Sink, TailCallElim, MergedLoadStoreMotion, SpeculativeExecution, CallSiteSplitting (217/218)

- Files: `pass_lower_expect.jai`, `pass_lower_constant_intrinsics.jai` (+ `replace_and_recursively_simplify`),
  `pass_infer_alignment.jai`, `pass_div_rem_pairs.jai` (+ `tti_has_div_rem_op` in tti.jai), `pass_float2int.jai`
  (its own EquivalenceClasses: Members in insertion order, leader lists), `pass_sink.jai`, `pass_tailcallelim.jai`
  (+ FoldReturnIntoUncondBranch, an eager DT+PDT updater `Tre_Dtu`), `pass_mldst_motion.jai`
  (`mldst-motion<[no-]split-footer-bb>`), `pass_speculative_execution.jai` (`<only-if-divergent-target>`: X86 and
  NoTTI have no branch divergence, so that form is a no-op), `pass_callsite_splitting.jai`. All their cl::opts are
  parsed in `scalar_misc_cl.jai`, which also lists the integer ones LLVM's tests write as `-name value`
  (`scalar_misc_takes_value`, called from opt_main).
- `require<memdep>` is a registered no-op: MemoryDependenceAnalysis is a lazily filled cache and no pass we have
  reads a *cached* memdep (GVN builds its own).
- `remap_debug_variable` (DuplicateInstructionsInSplitBetween, shared with JumpThreading) now also remaps a
  `#dbg_assign`'s address operand (RemapAssignAddress) instead of failing.
- The one remaining exit test is `MergedLoadStoreMotion/st_sink_bugfix_22613.ll` (`-O2`).
- Sweeps (every round-tripping file, plain and `--with-test-flags`, and `sroa,<pass>` on tests/perf/compile): 0
  differs / 0 bad-ir for all ten passes. Loud failures are only other passes' options (`-earlycse-debug-hash`,
  `-slp-revec`, ...), `-enable-knowledge-retention`, and 2 files with ppc_fp128 constant folding (float2int).
- Perf: no tests/perf benchmark times these passes alone (`-O2` rows don't run yet). Sink keeps its store set as a
  table (SmallPtrSet); MLSM is bounded by MagicCompileTimeControl like LLVM.

## The rest of the -O2 pipeline's small passes (jai_scalar_misc, 2026-11)

- Ported in full: `loop-sink` (pass_loop_sink.jai; profile-only, uses licm_can_sink_or_hoist_inst on a Licm state),
  `transform-warning` (warnings on stderr in the default handler's format), `drop-unnecessary-assumes[<drop-deref>]`,
  `jump-table-to-switch` (incl. value-profile weights and the !guid / MD5(PGO name) lookup), `move-auto-init`,
  `alignment-from-assumptions`, `libcalls-shrinkwrap` (incl. strictfp constrained compares),
  `called-value-propagation` (+ a SparseSolver specialized to its lattice; prefix `clv_`, `cvp_` is
  CorrelatedValuePropagation), `rel-lookup-table-converter`, `cg-profile` (indirect calls: VP targets through
  the pgo-icall-prom InstrProfSymtab, `cg-profile<in-lto-post-link>` for post-link pipelines), `ee-instrument<[post-inline]>`, `memprof-remove-attributes`, `recompute-globalsaa`.
- Early exits that are exact for every module without the feature (and fail loudly otherwise): `alloc-token` (no
  sanitize_alloc_token, no llvm.alloc.token.id), `lower-comment-string` (non-AIX), `forceattrs` (its flags are
  rejected), `inject-tli-mappings` (no
  vector library).
- Pipeline structure: `function<eager-inv;no-rerun>` (parse_function_pipeline_name; module-level eager-inv now
  invalidates after each function), `require<should-not-run-function-passes>` (Analysis_Kind.SHOULD_NOT_RUN; the
  no-rerun CGSCC adaptor skips functions that have it cached), `invalidate<aa>` (no AA state is cached),
  `extra-simple-loop-unswitch-passes` (empty when parsed from text, see knowledge/llvm/scalar-misc.md), `-relocation-model`
  (static / pic / dynamic-no-pic: X86TargetMachine's effective model; `-code-model` is still rejected).
- gen_intrinsics.jai only knows intrinsics declared somewhere in tests/: tests/roundtrip/intrinsics/pass-created.ll
  declares the ones passes create (llvm.returnaddress, llvm.load.relative); add more there.
- Sweeps (plain, every round-tripping file): 0 differs for every pass above; `--with-test-flags` for
  rel-lookup-table-converter 0 differs.
- With the 8 passes still missing removed from `default<O2>`'s printed pipeline (early-cse x2, ipsccp, sccp,
  mergeicmps, expand-memcmp, dfa-jump-threading, loop-interchange; /tmp-style: sed them out of
  `opt -passes='default<O2>' -print-pipeline-passes`), a sweep over tests/e2e/pipeline + tests/function/pipeline
  gives 170 identical / 241, 69 loud (vectorizers: InterleavedAccessInfo, SLP vectorizeTree, ...), 2 differs:
  e2e/pipeline/memory/heap.ll and calls/function_pointers.ll get `trunc nuw` where LLVM has `trunc nuw nsw` after
  the first correlated-propagation in the CGSCC pipeline (opt-bisect position 20). The same passes run standalone
  on the bisected input agree, so it is a difference in cached analysis state carried through the earlier part of
  the pipeline. Resolved in L2.pipeline-O2: it was ComputeMaxSignificantBits honouring instruction flags (LLVM's
  call passes UseInstrInfo in the Depth slot, see below).

## EarlyCSE (L1.early-cse COMPLETE 96/96)

- File: `pass_early_cse.jai` (`early-cse`, `early-cse<memssa>`, `-earlycse-mssa-optimization-cap`,
  `-earlycse-debug-hash` accepted and ignored). The five ScopedHashTables share one bucket store (`Ec_Bucket`: key of
  the first insertion + hash at insertion time, chained per hash) and one value list (`Ec_Val` = ScopedHashTableVal);
  every dominator-tree scope starts its own `next_scope` chain at -1 (forgetting that made a scope exit pop the
  parent's entries too). A lookup that would read a value LLVM has already freed (a stale bucket) fails loudly.
- `salvage_knowledge(i, ac)` (assume_builder.jai) now has LLVM's AssumptionCache form (tryToPreserveWithoutAddingAssume
  and registering the new assume); `knowledge_retention_check` allows early-cse.
- `replace_dominated_uses_with_edge` (pass_early_cse.jai) is LLVM's replaceDominatedUsesWith(From, To, DT, Edge).
- Sweeps (0 differs / 0 bad-ir): `early-cse` and `early-cse<memssa>` whole-file 7817/7826 (9 loud: nextafter,
  frexp ranges, ppc_fp128 folding, x86 hadd known bits, operand-bundle capture tracking), `--with-test-flags`
  10003/10113 (loud: other passes' options), `--per-function` 69904/70067; `sroa,early-cse[<memssa>]` on
  tests/perf/compile 4/4. No tests/perf benchmark times early-cse alone.

## SCCP, IPSCCP, PredicateInfo, FunctionSpecialization (L1.sccp COMPLETE 340/340)

- Files: `predicate_info.jai`, `sccp_solver.jai`, `pass_sccp.jai`, `function_specialization.jai` (DESIGN.md file map).
  Also imported `tests/imported/llvm/Transforms/FunctionSpecialization` (59 files; 58/59 `::opt` pass, the other needs
  `default<O3>`); `tests/imported/llvm/Transforms/Util/PredicateInfo` 8/8 `::analysis`.
- Shared changes: `isa_constant_int` (value_lattice.jai): scalable int splats are C_INT here but a shufflevector
  constant expression in LLVM, so ValueLatticeElement::markConstant must not treat them as ConstantInt (also affects
  LVI); `change_to_unreachable` now moves the erased terminator's debug records onto the new `unreachable`
  (flushTerminatorDbgRecords) instead of dropping them; `verify<domtree>` is a registered no-op requiring the DT;
  `salvage_knowledge(i, ac)`; TTI: scalar `llvm.modf/sincos/sincospi` costs no longer fail (only struct-of-vector
  results take getMultipleResultIntrinsicVectorLibCallCost).
- Data layout: one `Sccp` per pass run. `lat: [..] Vle` holds every lattice value, `value_state` / `struct_state`
  (key `v << 32 | i`) / tracked globals / return values hold indices, so references survive insertions (LLVM re-fetches
  DenseMap references in the same places). Iteration orders: TrackedRetVals / TrackedMultipleRetVals MapVectors,
  InstWorkList a SetVector popped from the back, AdditionalUsers a SetVector per value, SmallPtrSets in insertion order
  (LLVM's are in small mode at the sizes that occur; where LLVM's order is pointer order and the result depends on
  it, function specialization fails loudly: OriginalFuncs with more than 8 functions calling each other).
- FunctionSpecialization: CloneFunction maps metadata like the MDNodeMapper under createIdentityMDPredicate
  (distinct nodes reachable from the function are cloned, uniqued ones re-uniqued when an operand changed); the results
  go into the Value_Map's MD map before RemapInstruction. Uniqued metadata cycles fail
  loudly. The candidate selection uses libstdc++'s make_heap / push_heap / pop_heap (fs_make_heap & co.).
- Sweeps (0 differs / 0 bad-ir; loud only ppc_fp128 folding, other passes' options): `sccp`, `ipsccp` whole-file
  7823/7826, `--with-test-flags` ~10000/10113, `function(sroa),sccp|ipsccp` on tests/perf/compile 4/4,
  `print<predicate-info>` 7825/7826 (pr12351 debug-info warning, the known diagnostic gap). FS stress:
  `ipsccp --extra=-force-specialization` 7823/7826, `-funcspec-min-function-size=1` 7823/7826, perf/compile with
  `-force-specialization` 2 identical / 2 loud (SmallPtrSet order).
- Perf: no tests/perf benchmark times sccp/ipsccp alone.

## MergeICmps, DFAJumpThreading (L1.o2-gaps: MergeICmps 23/23, DFAJumpThreading 10/10)

- Files: `pass_mergeicmps.jai`, `pass_dfa_jump_threading.jai` (DESIGN.md file map). Imported tests:
  Transforms/MergeICmps, Transforms/DFAJumpThreading, Transforms/LoopInterchange (roadmap unit L1.o2-gaps).
- MergeICmps runs only with a target (X86's enableMemCmpExpansion; the default target has no memcmp expansion).
  `AM.getResult<AAManager>` comes first: BasicAA computes the DominatorTree, which the pass then updates through
  its eager DTU (and which a later print<domtree> shows). llvm::sort of the comparisons is an insertion sort up to
  16 elements; larger chains with equal keys fail loudly (introsort order). `EntryBlock_->isEntryBlock()` is asked
  after the merged blocks were inserted in front of it (so setNewRoot practically never runs; ported as is).
- DFAJumpThreading requests DT / LoopInfo / TTI before the optsize early exit (LoopInfo updates the DT's DFS
  numbers, visible in print<domtree>); `LI->verify(DTU->getDomTree())` in a release build only flushes the DTU.
  SSAUpdaterBulk::RewriteAllUses is ported inside the pass (new phis go to the front of the IDF blocks).
- Sweeps (0 differs / 0 bad-ir / 0 loud): `mergeicmps -mtriple=x86_64-unknown-linux-gnu` 7884/7884,
  `--with-test-flags` 10075/10189 (loud: other passes' options), `mergeicmps,print<domtree>`;
  `dfa-jump-threading` 7885/7885, stressed with `-dfa-cost-threshold=100000 -dfa-early-exit-heuristic=false
  -dfa-max-cloned-rate=1000` (also `,print<domtree>`); `function(sroa),<pass>` on tests/perf/compile 4/4 for both.
- LoopInterchange, DependenceAnalysis and Delinearization: see "Default pipelines (L2.pipeline-O2)" below.

## Optimization remarks (`-pass-remarks*`; /root/jai_misc_tail, 2026-12)

`opt_remarks.jai` ports OptimizationRemarkEmitter + the DiagnosticInfo text printing (format, NV rules, hotness and
the thresholds: knowledge/llvm/optimization-remarks.md); `regex_ere.jai` is a POSIX ERE matcher for the filters.
- A remark is a `Remark` row built with `rem_at_inst` / `rem_at_loc` / `rem_at_fn` / `rem_new`, text appended with
  `rem_add`, printed by `rem_emit` (filter, hotness, threshold). Guard expensive message building with
  `remarks_{passed,missed,analysis,kind}_enabled(pass)`; `remarks_any_enabled` is `allowExtraAnalysis`.
- Hotness: `rem_emit` uses the region's function BFI (`remark_ore_bfi`: FAM's, or a pinned snapshot). A pass whose
  LLVM ORE outlives IR changes pins at the point LLVM creates it: `remark_pin_ore_bfi(f)` (FAM's ORE analysis) or
  `remark_pin_fresh_ore_bfi(f)` (`OptimizationRemarkEmitter ORE(&F)`), `remark_unpin(f)` when LLVM's goes away.
  Pinned BFIs answer **by block number** like BlockFrequencyInfoImpl::getNode. One-off ORE(F)s:
  `rem_fix_hotness_fresh(r, f)`; `Remark.ore_fn` for a remark scored with another function's ORE.
- `REMARK_PASSES` (bottom of opt_remarks.jai) lists the remark pass names each pipeline pass may emit; a filter
  that matches a name of a pass whose remarks are not ported fails loudly (`remarks_check_pipeline_pass`, called
  for every parsed pass). Ported: inline (+ always-inline, inline-cost, memory-profile-info), sample-profile (+
  sample-profile-inline, pgo-icall-prom, misexpect), loop-vectorize (+ vplan), slp-vectorizer, licm/lnicm, gvn,
  loop-unroll/-full (+ TTI), loop-unroll-and-jam, tailcallelim, loop-idiom, hotcoldsplit, partial-inliner,
  transform-warning, loop-distribute, lower-allow-check, pgo-icall-prom, jump-table-to-switch, wholeprogramdevirt,
  openmp-opt (all three) and the attributor passes, loop-interchange, loop-deletion, deadargelim, argpromotion,
  coro-split/-elide/-annotation-elide, constraint-elimination (nothing without the loud reproducer flag),
  annotation-remarks (summaries and the auto-init MemoryOpRemark remarks; auto-init instructions at several debug
  locations fail loudly: LLVM walks them in DILocation address order), iroutliner, loop-fusion,
  loop-flatten, loop-versioning-licm, objc-arc, dfa-jump-threading, instcombine (LibCallSimplifier), lower-expect,
  chr (its Stats remark needs the entry block's profile count from the pass-start BFI), atomic-expand,
  stack-protector, lower-matrix-intrinsics (RemarkGenerator / ExprLinearizer and the OpInfo counters; a shared
  sub-expression whose other leaf has no debug location fails loudly: LLVM dereferences the null DebugLoc and
  crashes). Not ported (loud): interleaved-load-combine (registry gap), memprof-use, kernel-info,
  pgo-instr-use. Since ported too: select-optimize ("SelectOpti", Scaled64 costs via sn_to_string; the
  RelativeGain string is only built when missed remarks are on, as in LLVM), loop-data-prefetch (a no-op on x86 unless -prefetch-distance and -cache-line-size; pass_loop_data_prefetch.jai),
  memprof-context-disambiguation, hwasan, ctx-instr-lower, module-inline (NoDefinition, the advisor's remarks,
  `inline-order` missed remarks turn on the cost analyzer's ORE = full inline cost in the priorities, as in LLVM),
  pgo-memop-opt, alloc-token, annotation auto-init.
- Remarks never change our IR except where they change LLVM's: LV's extra analysis / loop tagging and
  annotation2metadata (adds `!annotation` when `annotation-remarks` remarks are enabled).
- YAML remark files (`-pass-remarks-output`, `-pass-remarks-filter`, `-pass-remarks-format=yaml`; `=-` (stdout)
  and bitstream fail loudly): `rem_yaml_emit` (opt_remarks.jai) writes LLVM's yaml::Output layout (knowledge/llvm/
  optimization-remarks.md "YAML remark files"). A `Remark` keeps the argument list (`args`: key, value, location):
  `rem_add` = `<< "text"`, `rem_nv` / `rem_nv_value` / `rem_nv_loc` = `<< ore::NV(...)`, `rem_set_extra_args`.
  `rem_add_parts(r, .[S("text"), NV("Key", value)])` for a run of them. Every ported remark is built argument by
  argument: `REMARK_YAML_PASSES` (pipeline passes) and `REMARK_YAML_NAMES` (remark pass names, checked per remark
  in rem_emit: a name missing there fails loudly) list them; a pipeline pass of `REMARK_PASSES` missing from
  `REMARK_YAML_PASSES` fails loudly at parse time when a file is requested. Left out: only the passes whose remarks
  are not ported at all (kernel-info, memprof-use, pgo-instr-use, interleaved-load-combine). To port a new remark:
  one call per `<<` (an `NV(Key, Value *)` is `rem_nv_value`: it carries the instruction's / subprogram's location),
  then sweep (below). The guards `remarks_{passed,missed,analysis}_enabled` / `remarks_any_enabled` are true with a
  file (LLVM's streamer takes every remark); `rem_stderr_*_enabled` are the -pass-remarks filters alone: use them
  where LLVM asks the DiagnosticHandler directly (the inliner's / partial inliner's / inline-order ORE for
  getInlineCost, OpenMPOpt::remarksEnabled, WPD's areRemarksEnabled).
- Pass names LLVM gives remarks that the text form hid: SampleProfileLoaderBaseImpl's AppliedSamples is
  `sample-profile-impl`; -annotate-inline-phase / -annotate-sample-profile-inline-phase rename the advisor's remarks
  (`main-cgscc-inline`, `main-always-inline` for inliner-wrapper, `<phase>-early-inline`, `main-module-inline`,
  `<phase>-sample-profile-inline`; Pass_Node.inl_context for the default pipelines). Remarks without a message have
  no `Args` (ctx-instr-lower, hwasan's per-access ones). Fixed on the way: the CoroAnnotationElide
  "caller_presplit=" missed remark and HotColdSplit's ExtractFailed were missing; PartialInliner's
  OutlineRegionTooSmall belongs to the caller's function.
- Address order (policy above): GVN's LoadClobbered remarks of one non-local load are emitted in MemDep's block
  pointer order; when two of them differ, gvn fails loudly with a file requested (`-gvn-remarks-guess-address-order`
  writes them in creation order). On the e2e `-g` corpus that is 29 of 241 files for `sroa,gvn`.
- Tests: `tests/pass/remarks-yaml/` (17 LLVM remark tests' IR and 3 `-O2`/`default<O3>` runs on clang `-g`
  modules, `@opt-files` lines comparing the file), plus the corpus's own YAML `@opt-files` lines (GVN, LV,
  transform-warning). YAML sweeps (`/tmp` scripts: every `@opt` line of a directory plus `-pass-remarks-output`,
  comparing the file, stderr and IR), 2026-12-09: all imported Transforms + Instrumentation `@opt` lines (11195
  runs) 11167 same, 0 YAML differs, 9 loud (address-order policy incl. 2 GVN LoadClobbered, unsupported
  -code-model), 13 IR / 1 stderr differences that exist without the file too; e2e pipeline-g `-O1/-O2/-O3/
  lto-pre-link/thinlto-pre-link` (+ hotness, + all stderr remarks) 218-241/241 same, the rest loud on GVN's
  address order (23 files at -O2).
- Also ported on the way: SampleProfile's coverage checks (`-sample-profile-check-*-coverage` warnings), MisExpect
  (lower-expect / sample-profile, `-pgo-warn-misexpect`), isLegalToPromote's failure reasons, UBInfo reasons in
  AAUndefinedBehavior, CodeExtractor numbering the new function's blocks from 0 (LLVM numbers blocks as inserted).
- Trap: InstructionCost is fixed point with granularity 4 in LLVM 23 (`26.5`); our `Cost` is a plain integer. Only
  DFAJumpThreading's duplication cost divides one by an integer on a path we port (now computed in quarters);
  check new ports for `InstructionCost / unsigned`.
- Verification (2026-12-03): every remark `@analysis` line (96 files) matches. Every imported Transforms and
  Instrumentation test's first `@opt` line with `-pass-remarks*='.*'` (+ `-pass-remarks-with-hotness`), stderr
  compared: 8573 same, 5 loud (address-order policy), 1 differs (a memprof `-memprof-dump-ccg` node address, not a
  remark). The same runs comparing the IR (remarks must not change it): 0 differs. e2e corpus with
  `-O2/-O1/default<O3>/thinlto-pre-link/lto-pre-link` and all remarks (+ hotness): 0 differs, 0 loud. LLVM's
  YAML-only remark tests rerun in text mode: all match except non-x86 triples (loud).

## Default pipelines, DependenceAnalysis, LoopInterchange, ExpandMemCmp (L2.pipeline-O2 240/241, L2.phase-ordering 130/144, L1.o2-gaps COMPLETE 380/380, L2.perf-corpus 54/56)

- Files: `pass_builder_pipelines.jai` (PassBuilderPipelines.cpp: `-O#`, `default<O#>`; built as Pass_Node rows,
  `-jai-print-pipeline` diffs against `opt -print-pipeline-passes`), `dependence_analysis.jai` (DependenceAnalysis.cpp,
  `print<da>`, `print<da><normalized-results>`, `require<da>`), `delinearization.jai` (Delinearization.cpp,
  ScalarEvolutionDivision.cpp, ScalarEvolution::getElementSize, `print<delinearization>`, `print<scev-division>`),
  `pass_loop_interchange.jai` (LoopInterchange.cpp). Imported: Analysis/DependenceAnalysis (72/72),
  Analysis/Delinearization (23/23), both in the L1.o2-gaps exit selector.
- Use `./harness/run bisect` for every pipeline mismatch: it names the first diverging opt-bisect position. Then
  rerun that pass (and its neighbours) standalone on LLVM's `-opt-bisect-limit=<n-1>` output: if standalone agrees,
  the difference is pipeline state, not the pass. The state differences found so far:
  - **Block numbers.** `SimplifyCFGPass::run` calls `F.renumberBlocks()` after any change (and
    `DT->updateBlockNumbers()`); mem2reg orders PHI blocks by number, so the renumbering decides the `.N` version
    suffixes of SROA's phis later (fbench.ll). `fn_renumber_blocks` in domtree.jai; nothing else renumbers IR blocks.
  - **ExprValueMap order** (fixed, linpack-pc.ll): SCEV keeps every value with the same SCEV in insertion order and
    SCEVExpander reuses the first dominating one. get_pointers_diff created getSCEV(PtrB) before getSCEV(PtrA)
    (`f(scev(b), scev(a))`); LLVM creates A first. Found by tracing createSCEV in LLVM with gdb against
    `-jai-trace-create-scev` (knowledge/llvm/scalar-evolution.md, "Creation order matters downstream").
- DependenceAnalysis is a per-query object (`da_new`): LoopInterchange builds one per run, `print<da>` one per
  function. `Da_Dependence` is one struct for Dependence and FullDependence (`confused`). Loop levels are u64 masks
  (more than 62 levels fails loudly). `findArrayDimensions` sorts terms by SCEV pointer in LLVM; we use Scev_Id
  (creation order); the following llvm::sort is stable up to 16 terms and fails loudly above.
- LoopInterchange: the LoopNest pass runs only when the LPM starts on a top-level loop; after an interchange the
  current loop is the new inner loop and the rest of the LPM runs on it (LLVM does the same). `cache` profitability:
  `loop_cache_analysis.jai` (LoopCacheAnalysis.cpp, also `print<loop-cache-cost>`; jai_tails 2026-11), computed lazily
  once per nest in `Li_Ctx.cc` like CacheCostManager. Its own saturating fixed-point `Lc_Cost` (tti.jai's `Cost` is
  unscaled). Sweeps: print<loop-cache-cost> 10860/10860 (also with -cache-line-size=64), --with-test-flags 13519
  identical / 0 differs; loop-interchange with `-loop-interchange-profitabilities=cache,instorder,vectorize` (with and
  without -cache-line-size=64) 10860/10860. -loop-interchange-reduction-to-mem is ported. `is_constant` is a Jai builtin
  (compile-time constness), not isa<Constant>: use `is_const`.
- L2.pipeline-O2 and L2.perf-corpus are COMPLETE (2026-11-13). oggenc's mergeConditionalStores and sqlite3's SLP
  external store groups were hash-order spots that provably (resp. checked by permutation) cannot change LLVM's
  output; see knowledge/llvm/simplifycfg.md and vectorizers.md. L1.o2-gaps COMPLETE 380/380 (2026-11, the `cache` rule).
- More pipeline-state fixes (each found with bisect + standalone rerun): the inliner's PHI trimming follows
  removeIncomingValueIf (backwards, last into the hole); LICM's call clones take the original name first (one
  LastUnique bump); CommonPointerBase's NW flags default to all(); ExpandMemCmp ported (pass_expand_memcmp.jai,
  X86 options; it finds memcmp/bcmp without an availability check). knowledge/llvm/dependence-and-interchange.md.
- -O2 compile time, optimized build (user s, jai vs LLVM): SPASS 8.2 vs 5.0, lua 2.3 vs 1.2, sqlite3 (up to the
  SLP failure) 5.3 vs 3.5, scaling/calls/n8000 10.0 vs 5.1, scaling/diamonds/n8000 9.3 vs 1.3 (SLP).
- Perf: tests/perf/scaling/calls/n8000 -O2 takes ~115-130 s on the x64 build (harness limit 120 s; LLVM 4.8 s):
  the inliner's cost analysis (46k CallAnalyzer runs on n500, the same count as LLVM) and instcombine's known-bits
  queries, i.e. the x64 backend's per-call overhead on small helpers (no single hotspot). Inlining the hottest
  helpers (`const_ap`, `type_bits`, `scalar_type`, attribute lookups, `call_*`), a word-wise
  `tli_are_inline_compatible` and a hashed libfunc name set cut callgrind Ir on n500 by 18%.

## llvm-link, LTO pipelines, MergeFunctions (L2.link COMPLETE 574/574, L2.lto COMPLETE 144/144, L2.lto-passes COMPLETE 160/160, L2.phase-ordering 285/288)

- Files: `linker.jai` (llvm-link: llvm-link.cpp's main/linkFiles, ModuleLinker, IRMover/IRLinker, TypeMapTy,
  IdentifiedStructTypeSet and the IRMover half of ValueMapper), `llvm_link_main` (opt's program called as llvm-link), `pass_builder_pipelines.jai` (the four LTO aliases at O0-O3 next to `default<O#>`; the phase is the
  global `pb_phase`), `pass_lto_misc.jai` (the LTO pipelines' module passes, pgo-force-function-attrs with
  `-pgo-kind` / `-pgo-cold-func-opt`), `pass_merge_functions.jai` (MergeFunctions, FunctionComparator,
  StructuralHash, xxh3_64bits), `pass_misc_module.jai` (`-force-attribute` / `-force-remove-attribute`).
- Design (DESIGN.md "llvm-link"): one world = one LLVMContext. While linking, the composite's module state is in `ir`
  and the source module's in a `Module_State` (`lk_swap_module` exchanges them; parsing a file swaps the composite
  out). `lk.owner` (by global row) says which module a global belongs to (IRLinker::materialize needs
  `SGV->getParent()`). Function bodies are moved: the new function takes the old one's argument rows
  (`arg_parents`), blocks and local symbol table, then the linker's mapper rewrites operands and types in place.
- The parser now keeps LLParser's per-module `NamedTypes` in `P.named_types`; `ir.named_types` is the context's
  table (`ctx_set_struct_name`, with `ir.named_struct_uid`). Only parser-created and linker-created structs are
  registered there; a pass that creates a named struct with `type_named_struct` would not be uniqued.
- llvm-link fails loudly on: `-override`, `-import`, ARM/AArch64 module attributes (copyModuleAttrToFunctions),
  two-field `llvm.global_ctors`, blockaddress of a function whose body is not linked yet (DelayedBBs), intrinsics
  whose name mangles a struct type (remangleIntrinsicFunction), uniqued metadata cycles that change, inline asm whose
  type changes.
- The LTO module passes expand-variadics and pgo-icall-prom are ported up to their early exits and fail loudly on
  variadic / value-profile input; drop-type-tests, canonicalize-aliases and name-anon-globals are complete. The CFI
  passes are complete (section "CFI" below).
- MergeFunctions' FnTree is a list searched for an equal node (only equality decides merges; see
  knowledge/llvm/linker-and-lto.md). Its Deferred WeakTrackingVHs follow RAUW through `mf.fwd`.
- `verify` is now also a module pass name (`verify,forceattrs` is a module pipeline, as in LLVM); before, such a
  pipeline was wrapped into one function adaptor.
- Key-instruction atom groups (clang -g emits them): `ir.next_atom_group` is the context's NextAtomGroup (raised
  by every new DILocation, debuginfo.jai `di_get`), `Value_Map.atoms` is ValueToValueMapTy::AtomMap,
  `atom_map_instance` / `atom_remap_source` are mapAtomInstance / RemapSourceAtom. Wired into loop-rotate, full /
  partial unrolling (`clone_basic_block(..., map_atoms = true)` plus the explicit remap) and remap_instruction; the
  other cloners (peeling, runtime unrolling, unswitch, loop versioning, DFA jump threading, function
  specialization, CodeGenPrepare, jump-threading, SimplifyCFG's foldBranchToCommonDest) still fail loudly on an atom
  group until each is checked against where LLVM remaps.
- Remaining: phase-ordering: knowledge retention in loop passes,
  ptrauth protected.field.ptr, LoopVectorize convertToStridedAccesses (preserve-access-group).

## llc's IR pipeline (L1.isel-ir-O0 COMPLETE; L1.codegen-ir COMPLETE)

- `bin/llc` is the opt binary under another name (`main` calls `llc_main` when argv[0] is llc). `codegen_pipeline.jai` builds TargetPassConfig's IR pass list (`Cg_Pass`, `cg_build_pipeline`) and
  runs it with the legacy FPM ordering (`cg_run_pipeline`); llc's and CodeGenPrepare's cl::opts are parsed by
  `cg_parse_cl_opt` (also reachable from opt). Every codegen IR pass also has its opt `-passes=` name
  (codegenprepare, consthoist, partially-inline-libcalls, expand-reductions, unreachableblockelim,
  pre-isel-intrinsic-lowering, atomic-expand, loop-reduce, canon-freeze, loop-term-fold). `atomic-expand` and the
  real pipeline need `require<libcall-lowering-info>` first (a no-op that only marks the module analysis cached).
- Files: `cgp_*.jai` + `bypass_slow_division.jai` (CodeGenPrepare), `pass_consthoist.jai`,
  `pass_partially_inline_libcalls.jai`, `lsr_core.jai` / `lsr_instance.jai` / `lsr_chains.jai` / `lsr_generate.jai` /
  `lsr_rewrite.jai` (LoopStrengthReduce, split in LLVM's source order), `pass_canon_freeze.jai`,
  `pass_loop_term_fold.jai`, `cg_interleaved_access.jai`, `cg_x86_partial_reduction.jai`, `cg_lowering_passes.jai`
  (PreISelIntrinsicLowering, the idempotent-RMW fenced load, ExpandIRInsts guard), `atomic_expand.jai`
  (AtomicExpand), `lower_mem_intrinsics.jai` (LowerMemIntrinsics' unknown-size and memset.pattern loops),
  `vp_expand.jai` + generated `gen_vp.jai` (ExpandVectorPredication; `gen/gen_vp.py` reads VPIntrinsics.def),
  `cg_misc_passes.jai` (UnreachableBlockElim and passes that are no-ops for our inputs, each guarded),
  `cg_todo_passes.jai` (what is left: ScalarizeMaskedMemIntrin as a no-op).
- Guards: a pass that is not fully ported fails loudly exactly where LLVM would change the IR (e.g.
  `interleaved-access: X86 lowering of an interleaved load ...` only for AVX factor-3/4 groups). Grep for
  `is not supported yet` in those files for the list.
- LSR state lives in the global `lsr` (one LSRInstance at a time); formulae are value types (`lf_copy` deep-copies
  BaseRegs). Never keep a `*Lsr_Use` / `*Lsr_Formula` across an insertion into the same array. `JAI_LSR_DEBUG=1`
  prints LLVM-style use/formula lists after each phase, the cross-use work items, the baseline cost and the chosen
  solution (LLVM's release build has no -debug-only, so compare by reasoning from these lists).
- Jai traps met here: `defer x += 1` inside a `while` body also runs on `break`; `cast(T) a >> b` parses as
  `cast(T)(a >> b)` (parenthesise the cast); a named `for` iterator still makes the inner loop's `it_index` shadow
  the outer one inside the inner loop.
- ExpandMemCmp (`pass_expand_memcmp.jai`) was ported under L2.pipeline-O2 (two of us ported it the same day; the
  rebase kept that version).
- CodeGenPrepare with a profile summary: `cgp_should_optimize_for_size` / `cgp_bfi` use the function's BFI as first
  computed; LLVM updates its BFI incrementally (setBlockFreq in dupRetToEnableTailCallOpts / select-to-branch), which
  we do not mirror: a profiled function whose CFG CGP changed before a later size query could differ.
- Not ported (fail loudly): LSR's SCEV-based debug-value salvage (5 imported files hit it), vscale steps, landing-pad
  predecessor splitting in RewriteForPHI; VP expansion of constrained-FP VP intrinsics; AtomicExpand's x86
  bit-test / compare-arithmetic RMW intrinsics (`llvm.x86.atomic.bt*`, `*.cc`), Windows' i128 libcalls.
- AtomicExpand: ReplacementIRBuilder is an InstSimplifyFolder builder (`ae_binop`/`ae_cast`/... fold through
  InstSimplify: `atomicrmw fsub x, 0.0` builds no `fsub`), and its inserter tags every new instruction with the
  replaced one's `!pcsections` / `!mmra` (`ae_md_begin`/`ae_md_end` use the monotonic Value_Id watermark). The
  libcall paths use a plain IRBuilder (no folding beyond constants, no metadata). x86's
  `shouldIssueAtomicLoadForAtomicEmulationLoop` is false: the loop's initial load is non-atomic.
- PreISelIntrinsicLowering: x86 uses the default TTI VP legalization (EVL discard, op convert); LowerMemIntrinsics'
  loop type is always i8 on x86 (no getMemcpyLoopLoweringType override), so only the unknown-size / pattern paths
  were needed.
- Sweeps (atomic-expand with `-mtriple=x86_64-linux-gnu`, with `-mattr=+cx16`, and `--with-test-flags`;
  pre-isel-intrinsic-lowering; codegenprepare): 0 differs. CGP's llvm.objectsize / is.constant are llvm_unreachable
  in LLVM (UB in a release build) and fail loudly here.
- Sweeps (`./harness/run sweep --impl jai --passes loop-reduce`, with and without `--extra=-mtriple=x86_64-unknown-linux-gnu`):
  8048-8073 of 8079 identical, 0 silent mismatches; the loud failures are the items above.

## Sweep-up of L0-L2 remainders (2026-11-13, /root/jai_sweepup)

- New files: `analysis_printers_misc.jai` (print<assumptions>, print-callgraph-sccs, print<phi-values>,
  print<mem-derefs>, print<must-execute> with SimpleLoopSafetyInfo, print-must-be-executed-contexts using
  attributor.jai's explorer with a fresh `atr`), `ic_ptrauth.jai` (ptrauth intrinsics and callees, trampolines,
  gc.statepoint, `ic_call_with_bundles` = CallBase::Create(CB, Bundles)), `pass_make_guards_explicit.jai`.
  The printer has a third annotation hook, `print_annot_info` (printInfoComment).
- **AssumptionCache is lazily scanned** like LLVM's (ac_scan on the first query; registration before that is a
  no-op). Code must read `ac_assumptions(ac)` / `ac_assumptions_for`, never `ac.assumes` before a scan.
- InstCombine's cached AAResults (`ic_aar_state`) is reset at every run: it used to keep the DT/AC pointers of an
  earlier run on the same function (freed meanwhile; the lazy AC turned that into heap corruption on lua.ll). The
  AAManager result itself is now cached in Fn_Analyses (see "Analysis manager" below).
- PSI: `psi_pass_bfi(f)` gives a pass the (PSI, BFI) LLVM's passes take (BFI only with a module profile summary);
  used by loop-unroll, loop-load-elim, the LibCallSimplifier and LoopVectorize (processLoop's OptForSize =
  shouldOptimizeForSize(header, PSI, BFI); the FAM-cached BFI is then the one getPredBlockCostDivisor reads too).
  `default<O2>` on the 54 corpus files with a ProfileSummary: 46 identical, 0 differs, 6 loud (cg-profile value
  profiles; fixed since), 2 llvm-failed; `require<profile-summary>,function(loop-vectorize)` on them + Transforms/LoopVectorize:
  519/519 identical.
- `-enable-knowledge-retention` is honoured by dce, licm (and allowed for loop-simplify, lcssa, loop-rotate,
  instcombine, the loop adaptor, which never salvage).
- `-denormal-fp-math[-f32]` add `denormal_fpenv` to every function without one (opt_set_function_attributes, which
  now also runs for an unknown-arch triple, with CPU/features cleared).
- `-verify-scev-strict` is accepted: our verify<scalar-evolution> does not recompute (it could only abort).
- Also: `print_uselistorder.jai` (`--preserve-ll-uselistorder`: all directives, globals and constants included,
  identical over the corpus with plain `opt -S` (10118 files) and 0 new differs in instcombine/simplifycfg/sroa sweeps
  with the flag; this needed in-place constant updates in `constant_handle_operand_change`, end-of-module
  dso_local_equivalent placeholders and per-clause landingpad parsing, see knowledge/llvm/textual-ir.md), VP intrinsic costs (BasicTTI's VP
  branch in tti_intrinsics.jai), optimizeModularFormat, x86 auto-upgrades for movnt/storeu/blend/kunpck/vpdp*,
  x87 pseudo-infinities and unnormals decode as NaN (they printed as an endless loop before).
- `harness check --no-build` after a manual `build.sh` can report stale results; run `check` (it builds) when in
  doubt.
- Still failing loudly (my units): SROA with
  scalable vectors and a known vscale (canConvertValue/convertValue/isVectorPromotionViable with VScale),
  LowerTypeTests CFI lowering, LoopCacheAnalysis (loop-interchange `cache`).
- Sweeps after these changes (0 differs everywhere): instcombine 8538/8550 identical (12 loud), instcombine
  --with-test-flags 10868/10927 (59 loud), simplifycfg, loop-rotate, make-guards-explicit, function(loop-mssa(licm)),
  dce/licm with --enable-knowledge-retention all 100%, slp-vectorizer --with-test-flags 10926/10982 (56 loud).

## Whole-corpus sweeps, 2026-11-25 (/root/jai_silentfix)

Every file whose `::roundtrip` passes (10817, tests/perf left out), plain and `--with-test-flags` (13633 runs);
the remaining count to the totals is `llvm-failed` (LLVM's opt fails with those arguments). `failed` with test flags
is almost all `unsupported option` for pass cl::opts we don't implement (-sbvec-*, -whole-program-visibility,
-irce-*, -dfsan-*, ...). Each row is `./harness/run sweep --impl jai --passes <p> [--with-test-flags]`.

| pass | plain: identical / differs / bad-ir / failed | --with-test-flags: identical / differs / bad-ir / failed |
| --- | --- | --- |
| `instsimplify` | 10816 / 0 / 0 / 1 | 13126 / 0 / 0 / 507 |
| `instcombine` | 10754 / 0 / 0 / 1 | 13076 / 0 / 0 / 491 |
| `simplifycfg` | 10817 / 0 / 0 / 0 | 13127 / 0 / 0 / 506 |
| `sroa` | 10809 / 0 / 0 / 8 | 13116 / 0 / 0 / 517 |
| `early-cse<memssa>` | 10816 / 0 / 0 / 1 | 13140 / 0 / 0 / 493 |
| `gvn` | 10816 / 0 / 0 / 1 | 13126 / 0 / 0 / 507 |
| `newgvn` | 10799 / 0 / 0 / 13 | 13123 / 0 / 0 / 505 |
| `sccp` | 10817 / 0 / 0 / 0 | 13141 / 0 / 0 / 492 |
| `ipsccp` | 10815 / 0 / 0 / 0 | 13138 / 0 / 0 / 492 |
| `licm` | 10817 / 0 / 0 / 0 | 13141 / 0 / 0 / 492 |
| `loop-rotate` | 10817 / 0 / 0 / 0 | 13141 / 0 / 0 / 492 |
| `indvars` | 10816 / 0 / 0 / 0 | 13135 / 0 / 0 / 496 |
| `loop-unroll` | 10816 / 0 / 0 / 1 | 13126 / 0 / 0 / 507 |
| `simple-loop-unswitch<nontrivial>` | 10816 / 0 / 0 / 0 | 13136 / 0 / 0 / 496 |
| `dse` | 10817 / 0 / 0 / 0 | 13141 / 0 / 0 / 492 |
| `memcpyopt` | 10817 / 0 / 0 / 0 | 13127 / 0 / 0 / 506 |
| `jump-threading` | 10816 / 0 / 0 / 0 | 13126 / 0 / 0 / 506 |
| `correlated-propagation` | 10816 / 0 / 0 / 0 | 13126 / 0 / 0 / 506 |
| `reassociate` | 10817 / 0 / 0 / 0 | 13127 / 0 / 0 / 506 |
| `inline` | 10804 / 0 / 0 / 13 | 13118 / 0 / 0 / 515 |
| `cgscc(function-attrs)` | 10817 / 0 / 0 / 0 | 13127 / 0 / 0 / 506 |
| `globalopt` | 10814 / 0 / 0 / 0 | 13138 / 0 / 0 / 492 |
| `loop-vectorize` | 10817 / 0 / 0 / 0 | 13126 / 0 / 0 / 507 |
| `slp-vectorizer` | 10816 / 0 / 0 / 1 | 13127 / 0 / 0 / 506 |
| `default<O2>` | 10721 / 0 / 0 / 87 | 13016 / 0 / 0 / 599 |

- The silent mismatches reported before this task (instcombine on GlobalSplit inrange GEPs and DataFlowSanitizer,
  sroa on SampleProfile and tests/lto/ipo/debug_info) were already fixed on main (f73aa02b and the dfsan work);
  this sweep found no differs/bad-ir in any of the 25 pipelines, before or after.
- `default<O2>` crashed on 4 files (loud, 91 -> 87 failed), all fixed with tests in `tests/pass/`:
  MemCpyOpt's merged memset length `End-Start` and SLP's `static_cast<uint64_t>(Dist)` must wrap like LLVM's int64
  arithmetic (Jai's checked `cast(u64)` of a negative s64 panics: use `cast,no_check`); `tti_instruction_cost` pads
  a constant expression's operand list to 3 entries, so the GEP case must only pass the GEP's own `nops` indices; and
  attribute intersection (SimplifyCFG hoist/sink) must drop `nofpclass` when the AND of the masks is 0 (LLVM's
  `addNoFPClassAttr(fcNone)` adds nothing; we printed `nofpclass(none)`, which the verifier rejects).
- Loud, not bugs: ScalarEvolution/avoid-assume-hang.ll under O2 (LLVM 15 s, our x64 build > 60 s CPU) and
  LoopUnroll/pr77842.ll under loop-unroll (LLVM 5 s, us 73 s; see Performance) time out in the sweep's 60 s limit.

## Analysis manager and pipeline-only mismatches (jai_silent2, 2026-12-03)

- **Per-function analysis caching follows LLVM's invalidate() rules** (DESIGN.md "Pass managers",
  knowledge/llvm/analysis-manager.md): the AssumptionCache is never invalidated (only `fam_clear(f)` for a deleted
  or replaced function and `fam_clear_all()` when a module pass doesn't preserve FunctionAnalysisManagerModuleProxy:
  `Preserved.fam_proxy`, set by the function/CGSCC adaptors, IPSCCP, GlobalOpt, PGOInstrumentationGenCreateVar);
  the AAManager result is cached (`Fn_Analyses.aa`), dropped by `invalidate<aa>`, by its DT (BasicAA) / SCEV (SCEVAA)
  dependencies, and by GlobalsAA's outer invalidation in `mam_invalidate`; MemorySSA goes with the DT or the AAManager.
  This fixed drop-unnecessary-assumes (GVN/critical-edge-split-failure.ll) and CVP (IndVarSimplify/
  eliminate-comparison.ll) under `-pgo-kind=pgo-instr-gen-pipeline` and LICM/assume.ll under `-profile-context-root`.
- **LoopNest construction has SCEV side effects**: run_loop_pm builds the LoopNest (getMaxPerfectDepth) before the
  first loop-nest pass on a top-level loop and after one that doesn't preserve it, as runWithLoopNestPasses does; the
  SCEVs it creates stay in the cached ScalarEvolution (LoopVectorize/X86/illegal-parallel-loop-uniform-write.ll's
  leftover SCEVExpander `add %m, -2`).
- **BFI unwrapLoop** scales a package through getPackagedLoop() (the outermost still-packaged loop): an irreducible
  loop around a reducible one (SampleProfile/profile-correlation-irreducible-loops.ll).
- **Required passes** (RequiredPassInfoMixin / isRequired) are not counted by -opt-bisect-limit and run on optnone
  functions. Audited every PASS_TABLE row against LLVM's own `-opt-bisect-limit=0` output: drop-type-tests (in every
  ThinLTO post-link pipeline: it shifted every bisect number), lowertypetests, name-anon-globals, assign-guid,
  jmc-instrumenter, replace-with-veclib, lower-matrix-intrinsics, unreachableblockelim, pre-isel-intrinsic-lowering
  and atomic-expand were wrong. Bisect prints a class's first PassRegistry.def name (`bisect_pass_name`:
  pgo-instr-gen -> ctx-instr-gen, inliner-wrapper -> inliner-ml-advisor-release, openmp-opt-postlink -> openmp-opt).
  With these, the BISECT pass lists of default<O1..O3>, thinlto-pre-link, thinlto, lto-pre-link, lto and the PGO
  pipelines are line-for-line LLVM's on LoopVectorize/X86/amdlibm-calls.ll (7000+ passes each).
- **SimplifyQuery without a TLI**: `q.have_tli = false` alone still constant-folds library calls; set
  `q.no_tli_libcalls = true` where LLVM passes a nullptr TLI (simplifyLoopAfterUnroll, UnrollRuntimeLoopRemainder,
  LoopSimplify's phis, IndVars' DL-only query, CloneFunction's pruning, InlineFunction's phi, MemCpyOpt's isZeroSize).
  Found by `thinlto<O2> --with-test-flags` on amdlibm-calls.ll (`-vector-library=AMDLIBM`: unroll folded log(992.0)).
- **ArgumentPromotion moves the module's LastUnique**: Function::Create(F->getName()) inserted into the module
  collides and is uniqued before takeName, so later uniqued globals (switch.table.f.N) take the next number
  (default<O3> / lto<O2> on sqlite3.ll, SPASS.ll). **A spliced body is renumbered in layout order** (setParent takes
  NF's NextBlockNum++); stale numbers changed mem2reg's phi order and names in promoted functions (SPASS.ll O3).
- Sweeps after these fixes (every roundtripping file; plain / `--with-test-flags`; differs is 0 everywhere):

| pipeline | plain: identical / failed | --with-test-flags: identical / failed |
| --- | --- | --- |
| `default<O1>` | 11010 / 1 | 13777 / 80 |
| `default<O2>` | 10958 / 1 | 13763 / 27 |
| `default<O3>` | 10957 / 1 | 13762 / 27 |
| `thinlto-pre-link<O2>` | 10958 / 1 | 13764 / 27 |
| `thinlto<O2>` | 11006 / 5 | 13772 / 92 (the 1 differs, amdlibm-calls.ll, fixed and rechecked) |
| `lto-pre-link<O2>` | 11009 / 1 | 13777 / 80 |
| `lto<O2>` | 10945 / 4 | 13735 / 54 |
| `function(sroa,early-cse<memssa>),cgscc(inline,function(instcombine,simplifycfg)),function(loop-mssa(licm),gvn,dse)` | 10923 / 2 | 13733 / 28 |
| `function(gvn,gvn,jump-threading,correlated-propagation,jump-threading,loop-mssa(licm),loop-mssa(licm),instcombine,instcombine)` | 10966 / 0 | 13738 / 79 |
| `-O2 -pgo-kind=pgo-sample-use-pipeline -profile-file=.../inline.prof` | 10958 / 1 | 13777 / 83 |
| `thinlto-pre-link<O2>` + the same sample profile | 11009 / 1 | 13778 / 83 |
| `-O2 -pgo-kind=pgo-instr-gen-pipeline` | 10938 / 3 | 13760 / 83 |
| `-O3 -pgo-kind=pgo-instr-gen-pipeline` | 10989 / 3 | 13760 / 83 |
| `-O2 -profile-context-root=main` | 10820 / 2 | 13623 / 89 |

  The loud failures are unsupported options (-supports-hot-cold-new, --pass-remarks=inline, -code-model, ...),
  assume-simplify (-enable-knowledge-retention) and ScalarEvolution/avoid-assume-hang.ll's CPU limit. The file
  counts grew between runs (other agents' roundtrips), so rows differ in totals. `default<Os>`/`<Oz>` are not
  pipelines in LLVM 23 (llvm-failed). The explicit-instcombine pipeline fails in LLVM itself on the perf files
  (instcombine fixpoint verification).
- tests/perf/compile (lua, oggenc, sqlite3, SPASS; `--timeout 240`): default<O2>, default<O3>, thinlto-pre-link<O2>,
  lto<O2>, the sample-use, instr-gen and profile-context-root pipelines 4/4 identical after the ArgumentPromotion
  fixes (default<O3> and lto<O2> differed on sqlite3/SPASS before).

### Pipeline sweeps, 2026-12-09 (jai_silent2_r2)

The silent mismatches listed in the profile-family and analysis-manager notes above (AssumptionCache persistence,
LoopVectorize's leftover SCEVExpander, LICM/assume.ll under -profile-context-root, BFI on irreducible loops) stay
fixed. New ones found and fixed:
- **A deleted global's DI-node users** (DITemplateValueParameter `value:`) become distinct with a null operand, like
  tuples (MDNode::handleChangedOperand); landed in parallel by another agent, test
  tests/pass/pipeline/dead-function-di-template-value.ll (inliner deleting a dead linkonce_odr callee).
- **Module summary of an alias**: isNonRenamableLocal asks GV.hasSection(), and GlobalValue::getSection() of an alias
  is its aliasee object's section (`gv_section`): InstrProfiling's private `<fn>.local` aliases of a function with a
  section are notEligibleToImport (gold/X86/global_with_section.ll under the instr-gen pipeline, --with-test-flags).
- **lto<O*> with a sample profile** was a loud error; now SampleProfileLoaderPass(FullLTOPostLink) +
  require<profile-summary> after the O0 return, and the LTO ICP in SamplePGO mode (BISECT lists equal LLVM's).
- **InstCombine's branch inversions swap the cached BPI** (`ic_swap_successors`: BPI->swapSuccEdgesProbabilities).
  The BPI computed before InstCombine survives it (CFGAnalyses preserved), so JumpThreading later reads it; without
  the swap its profile updates differed (SampleProfile/csspgo-*.ll under lto<O2> + sample profile). The other
  `swap_successors` callers (simplifycfg, loop passes, ...) don't touch a BPI in LLVM either, except IRCE (done).
- Loud crash fixed: loop-idiom's BytesWritten is an optional<int64_t> filled from getZExtValue() (wraps).
- Trap: `harness/run sweep --extra='-passes=...'` quotes the whole --extra as one argument (llvm-failed on every
  file); use `--passes '<pipeline>' --extra='<other flags>'`.

Results (every roundtripping file; `-j 4`; differs = 0 everywhere; identical / failed):

| pipeline | plain | --with-test-flags |
| --- | --- | --- |
| `default<O2>` | 11926 / 1 | 0 differs (run before the BPI fix) |
| `default<O3>` | 11925 / 1 | 14923 / 22 |
| `thinlto-pre-link<O2>` | 11927 / 1 | 14929 / 21 |
| `thinlto<O2>` | 11927 / 1 | 14925 / 30 |
| `lto-pre-link<O2>` | 11926 / 1 | 14926 / 22 |
| `lto<O2>` | 11915 / 2 | 14913 / 32 |
| `function(sroa,early-cse<memssa>),cgscc(inline,function(instcombine,simplifycfg)),function(loop-mssa(licm),gvn,dse)` | 11891 / 1 | 14894 / 21 |
| `-O2` + sample profile (inline.prof) | 11926 / 1 | 14928 / 22 |
| `thinlto-pre-link<O2>` + sample profile | 11927 / 1 | 14933 / 21 |
| `thinlto<O2>` + sample profile | 11927 / 1 | 14929 / 22 |
| `lto<O2>` + sample profile | 11915 / 2 | 14917 / 24 |
| `-O2 -pgo-kind=pgo-instr-gen-pipeline` | 11894 / 14 (10 CPU timeouts under machine load, 1 loop-idiom crash, fixed) | 14906 / 25 |
| `-O3 -pgo-kind=pgo-instr-gen-pipeline` | 11905 / 3 | 14906 / 25 |
| `-O2 -profile-context-root=main` | 11783 / 2 | 14758 / 34 |

tests/perf/compile (`--timeout 240`): default<O2>, default<O3>, thinlto-pre-link<O2>, thinlto<O2>, lto<O2>, the
custom pipeline, -O2 + sample profile, lto<O2> + sample profile, -O2 instr-gen, -O2 -profile-context-root: 4/4
identical each. The loud failures are unsupported options or constructs (operand bundles in SLP's generateKeySubkey,
-supports-hot-cold-new, ...).

## NewGVN (L1.extra.newgvn COMPLETE 296/296; /root/jai_newgvn)

- One file, `pass_newgvn.jai` (NewGVN.cpp + GVNExpression.h + VNCoercion's getConstantValueForLoad /
  getConstantMemInstValueForLoad). Expressions are `Ng_Expr` rows (`et` = the GVNExpression class), congruence classes
  `Ng_Class` rows, the expression-keyed DenseMaps are `Ng_Emap` (hash chains; equality = DenseMapInfo::isEqual, exact
  equality for the `find_as(ExactEqualsExpression)` erasures). The global `ng` is the NewGVN object of the running pass.
  Facts that decide output: knowledge/llvm/newgvn.md.
- `-newgvn-trace` (ours, not an LLVM flag) prints "Processing instruction" and each class move to stderr, to diff
  against the assertions build's `-debug-only=newgvn`.
- TarjanSCC is iterative (same visiting order as the recursive FindSCC).
- `-enable-newgvn` now selects NewGVN in default<O*> and the LTO pipeline. `-enable-knowledge-retention` is allowed
  with newgvn (salvageKnowledge(I, AC) in deleteInstructionsInBlock).
- Regenerated gen_intrinsics.jai (commute.ll needs llvm.sdiv.fix; 400 roundtrips of other directories came with it).
- Sweeps: `newgvn` 10448/10452 identical, 1 differs (SCCP/pr27712.ll: an equality of two different constants on a
  dead edge is ordered by heap address in LLVM; see knowledge), 3 loud (ppc_fp128, x86 hadd known bits);
  `--per-function` 80898/80918, 2 differs (pr27712 and InstCombine/assume.ll @debug_interference, same cause);
  since the address-order policy (section above) these fail loudly: `newgvn` 10789/10804 identical, 0 differs,
  12 loud on the address order (`-newgvn-guess-address-order` restores the old guess);
  `--with-test-flags` 12044/13234, 0 differs (loud = other passes' options); `-enable-store-refinement`,
  `-enable-phi-of-ops=false`: same as plain; tests/perf/compile `newgvn`, `function(sroa),newgvn` and
  `default<O2> -enable-newgvn` 4/4 identical.
- Perf (x64 build, `-passes=newgvn -disable-output`): sqlite3.ll 3.9 s (LLVM 0.49 s; parse 0.7 s); diamonds
  n2000/n8000 0.27/1.10 s (LLVM 0.08/0.27); loops-many n2000/n8000 0.81/16.2 s (LLVM 0.10/1.30). loops-many is
  quadratic in LLVM too (k ~1.9; ours ~2.2): the time is the number of re-evaluations of the touched instructions
  (InstSimplify of the re-numbered adds, hash lookups); no tests/perf benchmark times newgvn.

## GVNHoist, GVNSink (L1.extra.gvn-hoist-sink COMPLETE 106/106; /root/jai_newgvn)

- `pass_gvn_hoist.jai` (GVNHoist.cpp; uses pass_gvn.jai's ValueTable through a `Gvn` with only DT / AA / MemDep set,
  memdep.jai, mssa_updater.jai, the post-dominator IDF), `pass_gvn_sink.jai` (GVNSink.cpp + LockstepReverseIterator.h).
  `-enable-gvn-hoist` / `-enable-gvn-sink` are supported in default<O*>. Facts: knowledge/llvm/gvn-hoist-sink.md.
- gvn-sink fails loudly ("depend on the address order of their users") when two candidates have the same users as a
  multiset but LLVM would compare their value numbers in user-address order; `-gvn-sink-guess-address-order` (our
  flag, not LLVM's) uses creation order instead (right on 18/27 corpus files, wrong after default<O2> on
  tests/perf/compile). A decision is only flagged if the chosen candidate includes the ambiguous step.
- Sweeps: `gvn-hoist` 10803/10803 identical; `gvn-sink` 10778/10802 (0 differs, 24 loud = the address order);
  `--per-function`: 2 differs each, both a parser/printer issue outside the passes (x86_fp80 `+snan(0x0)` from the
  per-function split reparses to `+snan(0x1)`, LLVM gives `0x2000000000000000`); `--with-test-flags` 0 differs;
  `function(sroa),gvn-hoist` on tests/perf/compile 4/4; `default<O2> -enable-gvn-hoist` 3/4 (SPASS.ll exceeds the
  60 s CPU limit: our x64-build default<O2> alone takes 53 s there, gvn-hoist adds ~3 s), `-enable-gvn-sink` 4 loud.
- Perf (x64 build): `function(sroa),gvn-hoist` on SPASS.ll 2.0 s vs sroa alone 1.7 s.

## The profile family (L1.extra.sample-profile, L1.extra.pgo.instr, L1.extra.pgo.instrprof, L1.extra.memprof)

- Options of all these passes are parsed in `profile_cl.jai` (`profile_parse_cl_opt`).
- `add-discriminators` (pass_add_discriminators.jai): complete, 12/12 tests; sweep 10809/10809 identical.
  `diloc_clone_with_base_discriminator` leaves pseudo-probe discriminators alone (LLVM 23).
  `-enable-fs-discriminator` fails loudly.
- `memprof` / `memprof-module` (pass_memprof.jai, MemProfInstrumentation.cpp): complete, 11/11 HeapProfiler tests;
  sweep `function(memprof),memprof-module` 10776/10783 identical (0 differs; loud: scalable masked accesses,
  `kcfi` module flag = setKCFIType/xxHash64 not ported), `--with-test-flags` 0 differs, tests/perf/compile 4/4.
  Both passes are RequiredPassInfoMixin (they run on optnone functions); so is add-discriminators.
- `memprof-context-disambiguation` (`pass_memprof_ccd.jai`, MemProfContextDisambiguation.cpp, the regular LTO / IR
  path; /root/jai_instr_rest_r): complete, 5/5 imported tests + 25 tests in tests/pass/memprof-context-disambiguation
  (LLVM's REQUIRES-asserts tests with their -stats / -debug / remarks / dot flags dropped, every flag set of their
  RUN lines). The `-memprof-dump-ccg` graph dumps match LLVM's (addresses normalized) on all LLVM tests under ten
  flag combinations; only the attribute group numbers of the printed calls differ (`inst_to_string` numbers them
  per function). Context id sets are `Dm32` (bucket-exact DenseSet<uint32_t>, ir_similarity.jai): ties are broken by
  `*ContextIds.begin()`. Loud: -memprof-import-summary (ThinLTO backend, applyImport, ICP), the dot export,
  LLVM's null-dereference paths. Remarks are not emitted. Sweeps with `-supports-hot-cold-new`: plain 10968
  identical, `--with-test-flags` 13788 identical (20 loud: unsupported flags of other passes), the memprof /
  PGOProfile / Inline / tests/pass files 356 identical; 0 differs. Random modules (impl/jai/tools/memprof_ccd_fuzz.py,
  with and without --tail-frames): ~4000 runs over 9 flag sets identical; LLVM segfaults on ~0.5% of them (a null
  call clone reaching updateCall: we fail loudly there); six of them are tests/pass/memprof-context-disambiguation/random*. Trap: `cast(u64) x << 32` on a u32 shifts the u32
  (parenthesize the cast), as in the gcov note below.
- `module_utils.jai`: ModuleUtils.cpp (append_to_global_ctors/dtors, append_to_used / append_to_compiler_used,
  create_sanitizer_ctor_and_init_functions, declare_sanitizer_init_function), fn_create_with_default_attr,
  module_get_or_insert_global, mu_split_block_and_insert_if_then (no DTU). New globals use the DataLayout's
  default globals address space (`dl.globals_as`), like `new GlobalVariable(M, ...)`.
- Trap: `fn_add_fn_attr` with a string attribute goes through `attr_set_with`, which removes *every* string
  attribute (attr_set_remove by kind); use `fn_add_fn_str_attr` for string attributes.
- `instrprof` (pass_instrprof.jai, InstrProfiling.cpp; helpers of InstrProf.cpp in instrprof_common.jai): 19/19
  InstrProfiling tests (L1.extra.pgo.instrprof complete with PGOForceFunctionAttrs); sweep 10808/10808 identical,
  `--with-test-flags` 0 differs. Not ported (loud): GPU profile targets, -enable-vtable-value-profiling,
  -profile-correlate=binary. Counter promotion uses LoadAndStorePromoter's new `.INSTRPROF` hook kind.
- **New dependency: the system zlib** (`#system_library "libz.so.1"` in instrprof_common.jai). The PGO name blob
  (`__llvm_prf_nm`) is zlib-compressed at level 9 (compression::zlib::compress, BestSizeCompression); LLVM's opt
  links the same /usr/lib/x86_64-linux-gnu/libz.so.1 dynamically, so calling it gives byte-identical output.
  Porting deflate bit-exactly would be ~2000 lines of zlib, not LLVM code.

- `pgo-instr-gen` (pass_pgo_instr_gen.jai: PGOInstrumentation.cpp gen side, CFGMST.h, ValueProfileCollector,
  JamCRC, SplitIndirectBrCriticalEdges with IgnoreBlocksWithoutPHI=false and BPI/BFI updates, funclet bundles):
  sweep `pgo-instr-gen` and `pgo-instr-gen,instrprof` 10810/10811 identical. The one differ
  (SampleProfile/profile-correlation-irreducible-loops.ll) was a **BFI bug on irreducible loops** (block_freq.jai, fixed: unwrapLoop scales getPackagedLoop()):
  `print<block-freq>` differed there (b3/b8 masses), so the MST weights differed. Not ported (loud):
  ctx-instr-gen, vtable value profiling. `-pgo-block-coverage` is block_coverage_inference.jai (BlockSets are
  SmallSetVectors: insertion-ordered arrays); sweep `pgo-instr-gen -pgo-block-coverage` 10811/10811 identical.
  `-jai-debug-cfgmst` prints the MST edges (jai-only debugging aid).
- `pgo-icall-prom` (pass_pgo_icall_prom.jai: IndirectCallPromotion.cpp, IndirectCallPromotionAnalysis.cpp,
  InstrProfSymtab::create for functions; pgo::promoteIndirectCall and versionCallSite in call_promotion.jai):
  sweep `--with-test-flags` 0 differs. The symtab sorts by MD5 with an unstable llvm::sort: two *different*
  functions with one PGO-name MD5 fail loudly. In the pipelines the node's `in_lto` / `icp_sample_pgo` carry
  PGOIndirectCallPromotion(InLTO, SamplePGO). `-enable-vtable-profile-use` fails loudly when the module has type
  tests (computeVirtualCallSiteTypeInfoMap / vtable comparison are not ported).
- `chr` (pass_chr.jai, ControlHeightReduction.cpp; regions from region_info.jai): 8/8 tests, remarks included. The pass's DenseSets are only membership-tested, so no address-order dependence. The DT is
  only updated by SplitBlock (the clones are not in it, so `Region::contains` and `dominates` see them as LLVM does).
  Sweeps 0 differs: `require<profile-summary>,function(chr) -force-chr` (whole corpus and --with-test-flags), and
  `sample-profile,prof-inject,require<profile-summary>,function(chr)` with `-force-chr -chr-bias-threshold=0.5
  -profcheck-default-select-true-weight=1000 -profcheck-default-select-false-weight=1` (the sample profile only
  provides a ProfileSummary; this is what makes CHR fire on corpus files), also over tests/perf/compile.
- `ctx-instr-gen` (pass_pgo_instr_gen.jai, CTXPROF: the function itself as the name, llvm.instrprof.callsite, entry
  counter, no value profiling), `ctx-instr-lower` and `noinline-nonprevailing` (pass_ctx_prof_lowering.jai). The GUID
  must be assigned (assign-guid) or the lowering fails loudly (LLVM reads an empty optional). InstrProfCntrInstBase
  includes llvm.instrprof.value.profile (the lowering erases it).
- Instrumentation PGO pipelines: -pgo-kind=pgo-instr-gen-pipeline (pre-inliner = ModuleInlinerWrapperPass with its
  own InlineParams `inl_preinline`, addPGOInstrPasses, post-PGO loop rotation, instrprof with InstrProfOptions on the
  node: `ip_*`, InstrProfileOutput = `sp_file`), -O0 variant, -profile-context-root (ctx pipeline),
  -cspgo-kind=cspgo-instr-gen-pipeline (PGOInstrumentationGenCreateVar, CS gen + instrprof with UseBFIInPromotion
  after rpo-function-attrs / in the LTO pipeline). pgo-instr-use / cspgo-instr-use: see below.
- **Profile use** (jai_pgo_use): `pgo-instr-use` (pass_pgo_instr_use.jai, PGOInstrumentation.cpp's use side: PGOUseFunc
  on the gen side's Func_Pgo / Cfg_Mst, select and value-site annotation, coverage profiles, fixFuncEntryCount,
  verifyFuncBFI remarks, -pgo-emit-branch-prob remarks, the remapper), the indexed reader (instrprof_reader.jai:
  versions 1-14, summaries, value profiles, InstrProfReaderItaniumRemapper on itanium_canonicalizer.jai's
  `symbol_remapping_read`), `memprof-use` (pass_memprof_use.jai + memprof_reader.jai: MemProf versions 3 and 4,
  the radix-tree call stacks, -memprof-salvage-stale-profile's undrift with longestCommonSequence,
  -memprof-print-match-info, remarks; blake3.jai for the stack ids) and the pipelines (-pgo-kind=pgo-instr-use-pipeline
  in default / thinlto-pre-link / lto-pre-link / O0, -cspgo-kind=cspgo-instr-use-pipeline, -memory-profile-file,
  -profile-remapping-file). Loud: MemProf version 2, data access profiles (version 4 with a DAP section,
  -memprof-annotate-string-literal-section-prefix), -pgo-view-counts / -pgo-view-raw-counts.
  Tests: PGOProfile 323/323 checks (re-imported with the importer's `llvm-profdata merge` / split-file support,
  docs/testing.md), Coroutines/coro-pgo-setbranchweights.ll.
- Sweeping the use side needs profiles that match the corpus: impl/jai/tools/pgo_use_profile_gen.py instruments every
  file with LLVM's opt (or dumps a pipeline right after its pgo-instr-gen: `--pipeline '-O2
  -pgo-kind=pgo-instr-gen-pipeline'`) and writes one text profile with random counters and value profiles for all
  ~65000 functions; merge it with llvm-profdata and sweep with `--extra=-pgo-test-profile-file=...` (records are found
  by PGO name + CFG hash, so one profile serves the whole corpus; `--cs` + a CS gen pipeline for CS records; names
  starting with `$` are skipped: such a line is a bitmap line in the text format). Results (jai_pgo_use, 0 differs
  everywhere after the fixes below): `pgo-instr-use` 11927 identical, also `--with-test-flags` (15073 compared) and
  with an `:entry_first` profile; `-O2 -pgo-kind=pgo-instr-use-pipeline` 12001 identical (2 loud, other passes),
  plus `-cspgo-kind=cspgo-instr-use-pipeline` 12001, thinlto-pre-link<O2> 12003, lto-pre-link<O2> 12001,
  default<O0> 11995 (with the raw-IR profile); tests/perf/compile 4/4 for the pass and the O2 pipeline. Bugs found
  outside the pass and fixed: SLP's unknown-profile selects are tagged "SLP" (DEBUG_TYPE); GlobalOpt's
  removePreallocated and InlineFunction's funclet / deopt bundle rewrites recreate calls with CallBase::Create,
  which keeps only the debug location (they kept `!prof`); DeprecatedFuncName is taken before comdat renaming.
- MemProf: impl/jai/tools/memprof_use_fuzz.py makes random YAML MemProf profiles from the inline chains of real
  debug-info modules (malloc renamed to _Znwm), merges them with llvm-profdata and compares memprof-use (8 flag sets,
  incl. -O2 / thinlto-pre-link with -memory-profile-file; stdout IR and stderr) with LLVM: tests/e2e/O0-g 2514,
  pipeline-g after LLVM -O2 2400, corpus files with operator new 336, all identical.
- Trap (Jai compiler): `for * l: calls` over a *local* `Table` value made the compiler hang (no error, no CPU); take
  a pointer first (`cp := *calls; for * l: cp.*`).
- vtable value profiling (-enable-vtable-value-profiling: VTableProfilingPlugin, __profvt_ data, __llvm_prf_vnm) and
  ICP vtable comparison (-enable-vtable-profile-use; Dm_U64 emulates LLVM 23's SmallDenseMap<uint64_t> bucket order
  for updateVPtrValueProfiles).
- Sweeps (jai_pgo_rest): `-O2 -pgo-kind=pgo-instr-gen-pipeline` 10793/10833 identical, 3 differs; `-O2
  -profile-context-root=main` 3 differs; `ctx-instr-gen,assign-guid,ctx-instr-lower` and `pgo-instr-gen,instrprof
  -enable-vtable-value-profiling`: 1 differs (the BFI irreducible-loop bug); `pgo-icall-prom -enable-vtable-profile-use
  --with-test-flags` 0 differs; tests/perf/compile 0 differs. The remaining differs were analysis-state bugs outside
  this unit, all reproducible only in the pipeline (standalone the pass agrees); **all fixed since** (jai_silent2,
  see "Analysis manager" below; the BFI bug too):
  GVN/critical-edge-split-failure.ll (drop-unnecessary-assumes drops a peeled assume LLVM keeps: LLVM's
  AssumptionCache is never invalidated and the peeled clone is not registered; ours is rebuilt),
  IndVarSimplify/eliminate-comparison.ll (CVP: samesign missing, LVI/AC state), LoopVectorize/X86/
  illegal-parallel-loop-uniform-write.ll (a leftover SCEVExpander `add %m, -2`, cached SCEV state), LICM/assume.ll.
  Bugs found and fixed on the way: SROA's global `sroa_pending_dt_updates` kept a stale capacity into temporary storage
  reset by the CGSCC pass manager (corrupted DT updates); removeUnwindEdge did not unique the new catchswitch's name
  (LastUnique counter); hasNonDebugLocLoopMetadata on a DILocation used as !llvm.loop.
- Trap: a global `[..]` array with `allocator = temp` must be reset with `data = null; allocated = 0`, not just
  `count = 0`, at the start of each run: reset_temporary_storage between SCCs frees its buffer.
- `pgo-memop-opt` (pass_pgo_memop_opt.jai, PGOMemOPSizeOpt.cpp; setProfMetadata): 4/4 tests, sweep 0 differs.
  No DomTree updates (the function's analyses are invalidated instead).
- `prof-inject` / `prof-verify` (pass_prof_verify.jai, ProfileVerify.cpp): sweep `prof-inject` 0 differs.
  BPI probabilities all have the denominator 2^31, so the LCM/GCD weights are N / gcd(N...).
  LLVMContext::emitError is `ctx_emit_error`: prints `error: ...`, and opt exits 1 without output after the
  pipeline (NewPMDriver's HasErrors check) — reuse it for other passes that emitError.
- Sample profile loader (pass_sample_profile.jai, sample_prof*.jai, sample_profile_inference.jai,
  sample_profile_matcher.jai, pass_pseudo_probe.jai): text, raw binary, ext-binary (sections, zlib-compressed
  sections, MD5 / fixed-length MD5 name tables, function offset table + module-driven partial reading, function
  metadata, profile symbol list) and GCC (gcov V407) readers; profi; SampleProfileMatcher (anchors, Myers LCS,
  call-graph matching, staleness report / llvm.stats); SampleUse PGOOptions in default / thinlto-pre-link /
  thinlto pipelines. jai_pgo_rest added SampleContextTracker (sample_context_tracker.jai: the CS trie, children
  sorted by SampleContextFrame::getHashCode = libstdc++ _Hash_bytes; promote/merge of context trees; the CS
  ProfiledCallGraph and import walk; the matcher on CS profiles) and the ReplayInlineAdvisor
  (-sample-profile-inline-replay*, `spl_replay`): 89/91 opt. Differential check of every LLVM SampleProfile RUN line
  that does not need lit substitutions: 128/132 identical, 4 loud. Sweeps `sample-profile` with a CS profile and
  `thinlto-pre-link<O2>` SampleUse with csspgo-import-list.prof: 0 differs. Not ported (loud):
  SampleUse in the
  O0 and full-LTO pipelines, print-profile-summary, remarks.
  - Address-order policy: the SymbolMap is built from the value symbol table (a StringMap, hash order); when a
    function's stripped name (`getCanonicalFnName(F)` with no suffix-elision attribute strips at the first '.')
    is also another function's name, the entry ends up as that function or nullptr depending on the order. Such
    keys go to `spl.symbol_order_dependent`, and `spl_symbol_lookup` of one fails loudly (eagerly failing made
    ~60 corpus files fail for nothing).
  - Text-format profiles have no partial reading: SampleProfileReader::read(FuncsToUse) returns not_implemented,
    which makes functionMatchesProfileHelper give up (`spm_reader_read`).
  - Jai trap: `a << 56 | b << 48` needs parentheses (sp_magic compared wrong, every binary profile was
    "Unrecognized"). And `cast(float32) u64` of a value >= 2^63 is wrong: use `u64_to_f32`.
  - Sweeps (whole corpus; few functions have `use-sample-profile`, so they mostly exercise the early exits):
    `sample-profile -sample-profile-file=Inputs/inline.prof`, `pseudo-probe,sample-profile` with a probe profile,
    `pseudo-probe --with-test-flags`: 0 differs. `default<O2>` and `thinlto-pre-link<O2>` with
    `-pgo-kind=pgo-sample-use-pipeline -profile-file=Inputs/inline.prof`: 0 differs (the one thinlto-pre-link
    differ was dfa-jump-threading: SSAUpdaterBulk's phis take the frontier block's first debug location; only
    visible without full unrolling). The printed SampleUse pipelines equal LLVM's (`-jai-print-pipeline`).
  - SampleUse implies `DebugInfoForProfiling` (PGOOptions constructor): `function(add-discriminators)` after
    forceattrs in the per-module and ThinLTO pre-link pipelines.
  - jai_sample_profile2 (2026-12): Transforms/SampleProfile re-imported with the llvm-profdata importer (CS / MD5 /
    remapped ext-binary profiles, -profile-symbol-list-cutoff, the reader error lines): 82/82 opt, 12/12 analysis,
    2/2 error. Ported: CS context hashing (`sp_ctx_frames_hash`), readFuncProfiles' CS and remapper branches
    (`spb_read_func_profiles`), reading more ext-binary profiles for the matcher with CS / remapper / filtering
    (`spm_reader_read`), matchFunctionsWithoutProfileByBasename, LLVM's error diagnostics (`sp_fail`,
    `sp_in_header`: create vs read; opt exits right after them instead of finishing the pipeline, so only a later
    pass's own stderr could differ). **SampleProfileMap is now a model of libstdc++'s unordered_map** (`Sp_Umap`,
    iterate with `sp_profiles(r)`, never keep the list across inserts): insertion order was wrong whenever two
    profiles of one function were merged by flattening (checksums, see knowledge/llvm/profiles.md). The ext-binary
    reader inserts in the DenseSet<StringRef> order of FuncsToUse (`dense_set_str_order`, json.jai's model).
  - impl/jai/tools/sample_profile_fuzz.py: random text / CS / probe profiles for any corpus module (prepared by
    LLVM's opt: forceattrs use-sample-profile via a CSV, debugify when there is no debug info, pseudo-probe),
    converted by llvm-profdata to text / binary / ext-binary (MD5, compressed, symbol list, split, partial), compared
    under six `sample-profile` flag sets and the default / thinlto-pre-link / thinlto SampleUse pipelines.
    Whole corpus (12023 modules, text profiles in random formats, with the pipelines): 98291 identical, 0 differs
    after the fixes below, 290 loud (the SymbolMap order below; SLP's operand bundles); whole corpus, CS mode:
    65270 identical, 0 differs, 190 loud (SymbolMap order); probe mode: 65312 identical, 0 differs, 190 loud
    (SymbolMap order) + 6 (an indirectbr without destinations: `0..ns - 1` with a u32 ns, fixed); CS and probe with
    the pipelines on 1000 modules, 2 seeds: 0 differs. Found and fixed on the way: the profile map order (above),
    DenseSet order of FuncsToUse, matchNonCallsiteLocs' uint32 wrap (a bounds-check panic), InstCombine's kcfi
    bundle removal kept `!prof` (`ic_call_remove_bundle_at` now copies only the debug location, like
    CallBase::Create; KCFI and StripConvergenceIntrinsics copy the rest themselves), and **block numbers**: a
    function that was never numbered got its first new block numbered lazily at its layout position, so blocks the
    sample loader's inliner added were numbered among the old ones and mem2reg named its phis differently
    (`note_block_created` now numbers the old blocks first; sweep `function(loop-simplify,mem2reg)` 12023/12023).
  - Still loud: the SymbolMap conflict when the order of the value symbol table decides and the function would be
    used (a profiled definition `f` next to `f.x`): reproducing it needs the module's symbol-table insertion
    history (StringMap with quadratic probing and tombstones). Found by the fuzz on ~1% of corpus modules because
    it forces `use-sample-profile` on every function.
- Jai trap: an untyped constant `0xFFFF_FFFF_FFFF_FFFF :: ` is an s64 -1 in arithmetic (`X / 1000` = 0); give
  such constants an explicit `: u64 :` type.

## Sanitizers (L1.extra.sanitizers.*; jai_sanitizers, 2026-11)

- Files: `sanitizer_common.jai` (ModuleUtils.cpp / Instrumentation.cpp helpers, Function::createWithDefaultAttr,
  setKCFIType + KCFIHash, SplitBlockAndInsertIfThen/Else without DTU (`sbi_if_then`, `sbi_if_then_else`),
  SplitBlockAndInsertSimpleForLoop, ASanStackFrameLayout, replaceDbgDeclare, maybeMarkSanitizerLibraryCallNoBuiltin,
  `San_Callee` = FunctionCallee + `san_call`, `irb_alloca`, `irb_pointer_cast`, `san_takes_value` for `-opt value`
  options), `demangle.jai` (llvm::demangle; with demangle_msvc/rust/dlang.jai all of lib/Demangle, see below), `stack_safety.jai` (StackSafetyGlobalInfo + StackLifetime Must),
  `pass_asan.jai`.
- **asan** (L1.extra.sanitizers.asan): complete (all 93 opt checks). `win-eh-prepare` (pass_win_eh_prepare.jai, the IR
  part of CodeGen/WinEHPrepare.cpp; no EH state numbering) and `require<basic-aa>` were the last two; CodeGen/WinEH's
  6 opt tests are imported and identical, `win-eh-prepare` sweeps 0 differs (plain, --with-test-flags,
  -disable-cleanups). cloneCommonBlocks walks its ValueToValueMapTy in pointer order: when SSAUpdater PHIs are made
  for two cloned values (named, or in one block) we fail loudly. Sweeps, 0 differs / 0 bad-ir: `asan` whole
  corpus; `forceattrs,asan -force-attribute=sanitize_address` (instruments every function: the real test of the
  function pass) plain, --with-test-flags, with -asan-use-after-scope/-asan-use-stack-safety=0, with
  -asan-instrumentation-with-call-threshold=0/-asan-use-after-return=always/-asan-stack-dynamic-alloca=0, with
  -asan-use-after-return=never/-asan-recover/-asan-detect-invalid-pointer-pair/-asan-max-inline-poisoning-size=0, and
  `forceattrs,sroa,asan` on tests/perf/compile. Loud leftovers: a static alloca whose size overflows u64 (LLVM
  dereferences an empty optional: UB), StackSafety on pointers whose index width differs from their size.
- Traps found: `new GlobalVariable(M, ...)` without an address space uses the DataLayout's default globals address
  space (`dl.globals_as`), not 0; `ConstantExpr::getPointerCast` addrspacecasts (`san_ce_pointer_cast`); the stack
  shadow constants depend on endianness; every RAUW of an instruction/argument updates debug records (now done by
  `replace_all_uses_with` itself); `moveBefore` is `inst_move_before_dbg`; BasicBlock::splitBasicBlock gives the new branch the split
  point's location **without its atom group** (fixed in ir_edit.jai `split_basic_block`, affects every pass);
  StackSafety's getInfo is lazy (computed on the first isSafe query, on the IR at that moment).
- Intrinsics LLVM knows but gen_iit.jai does not (llvm.amdgcn.is.shared/private, declared by every asan run) get
  their attributes from `san_set_foreign_intrinsic_attributes` and no "; Unknown intrinsic" comment
  (`san_is_foreign_known_intrinsic`, printer.jai); `san_intrinsic_with_attrs` declares an intrinsic that has no
  gen_intrinsics.jai entry (llvm.asan.check.memaccess).
- Perf (x64 build, sqlite3 with forceattrs,sroa,asan): +1.1 s over forceattrs,sroa (LLVM's whole run: 0.5 s); no
  @perf benchmark times asan.
- **msan** (L1.extra.sanitizers.msan): `pass_msan.jai` (MemorySanitizer + the visitor in one `Msan` per function,
  VarArgAMD64Helper as `Msan_Va`), `msan_intrinsics.jai` (all cross-platform and x86 handlers),
  `gen_msan_switch.jai` (GENERATED by `gen/gen_msan_switch.py` from MemorySanitizer.cpp's two intrinsic switches:
  rerun it after an LLVM update; unknown handler statements stop the script). All 113 + 40 RUN lines of
  MemorySanitizer/ and MemorySanitizer/X86/ identical. Sweeps, 0 differs / 0 bad-ir: `msan` (whole corpus, with and
  without -mtriple=x86_64-unknown-linux-gnu: without a Linux/FreeBSD/NetBSD triple LLVM's msan aborts),
  `forceattrs,msan -force-attribute=sanitize_memory` plain, with -msan-track-origins=2, -msan-kernel=1, with
  call threshold 0 + origins + eager checks + poison-undef-vectors + precise-disjoint-or, --with-test-flags, and
  `forceattrs,sroa,msan` / `forceattrs,sroa,asan,msan` on tests/perf/compile. Not ported (fail loudly): the ARM SIMD
  handlers (maybeHandleArmSIMDIntrinsic, NEON/SVE) and the vararg helpers of other targets.
- msan traps: an `invoke` of an intrinsic is a plain CallBase (InstVisitor only dispatches CallInst to
  visitIntrinsicInst); `CreateAlloca(Ty, 0u)` is address space 0, not an array size; Value::setName on a folded
  constant is a no-op; `IRBuilder::CreateExtractElement/InsertElement` on constants makes constant expressions
  (`ce_*`, not `cf_*`); the shuffle mask / extractvalue indices live in `ir.u32_pool`, which every new shuffle grows,
  so copy them before building; doesNotAccessMemory of a call counts operand bundles (`call_memory_effects`);
  `PA.abandon<GlobalsAA>()` is `Preserved.abandon_globals_aa` (passes.jai, mam_invalidate drops the cached
  GlobalsAA).
- **tsan / tsan-module / rtsan** (L1.extra.sanitizers.tsan-misc): `pass_tsan.jai` (ThreadSanitizer,
  EscapeEnumerator, RealtimeSanitizer). All 29 ThreadSanitizer and 4 RealtimeSanitizer RUN lines identical. Sweeps
  0 differs: `tsan-module,function(tsan)`, the same after `forceattrs -force-attribute=sanitize_thread`, with
  -tsan-distinguish-volatile -tsan-compound-read-before-write -tsan-omit-by-pointer-capturing=0, and `forceattrs,rtsan`
  with sanitize_realtime / sanitize_realtime_blocking (0 loud since the full lib/Demangle port; before: 107). Every
  sanitizer pass is a RequiredPassInfoMixin (`required` = true in PASS_TABLE: they run on optnone functions);
  EscapeEnumerator's default personality is __gcc_personality_v0 (__gxx_personality_v0 only on PS5);
  CreateGlobalString aligns to the preferred alignment of i8 in address space 0.
- **tysan** (`pass_tysan.jai`): all 28 TypeSanitizer RUN lines identical; sweeps 0 differs: `tysan`,
  `forceattrs,tysan -force-attribute=sanitize_type` with -tysan-outline-instrumentation=0 (the inline checks),
  -tysan-writes-always-set-type, -tysan-verify-outlined-instrumentation. Traps: MemIntrinsic::getDest/getSource
  strip pointer casts; `SetInstDebugLocation(AI)` after moving the builder puts the *next* instruction's !dbg on the
  alloca; PtrShift is countr_zero(pointer bytes) (0 for 40-bit pointers); `Hash.update("\0")` hashes nothing.
- **nsan** (`pass_nsan.jai`, NumericalStabilitySanitizer): all 12 RUN lines identical; sweeps 0 differs:
  `forceattrs,nsan -force-attribute=sanitize_numerical_stability` plain and --with-test-flags over every file.
  Traps: moveFastMathFlags ORs the flags in (`setFastMathFlags` is `|=`); a splat FP vector constant is one C_FP of
  vector type (convert the scalar words); a scalable non-FT store uses the known-minimum store size (LLVM release).
  -check-functions-filter (a Regex) fails loudly.
- **sancov-module** (`pass_sancov.jai`, SanitizerCoverage + PrepareToSplitEntryBlock): all 59 SanitizerCoverage RUN
  lines identical; sweeps 0 differs / 0 bad-ir / 0 failed over the corpus with level 3 + trace-compares/divs/geps +
  pc-table + control-flow, level 4 + 8-bit counters + bool flags + stack-depth + loads/stores + entry-exit, level 2 +
  gated callbacks + stack-depth-callback-min, level 1 + no pruning on x86_64-windows-msvc. Traps: `Align(n)` of a
  store size that is not a power of two (40-bit pointers) is 1 << Log2(n) in a release build; CreateLoad/Store
  without an alignment use the ABI alignment (i1 can be 4); isa<IntrinsicInst> is any callee named llvm.*
  (an unknown `llvm.convergent` too); SplitAllCriticalEdges' IgnoreUnreachableDests is now in pass_dce.jai.
  With inline-bool-flag + stack-depth together LLVM's IRBuilder keeps inserting into the split-off head block
  (LLVM's opt crashes on most files: llvm-failed in the sweep).
- **sanmd-module** (`pass_sanmd.jai`, SanitizerBinaryMetadata): all 4 RUN lines identical; sweeps 0 differs with
  atomics+uar and covered+uar+weak-callbacks=0+nosanitize-attr=0.
- **jmc-instrumenter** (`pass_jmc.jai`, CodeGen/JMCInstrumenter.cpp; `sys_path.jai` = the sys::path subset it needs:
  posix and windows_backslash styles): both RUN lines identical; sweeps 0 differs on x86_64-linux, x86_64-msvc and
  i686-msvc (fastcall). Trap (fixed in 4 places): `ir.md_ops[ir.mds[n].ops + k] = md_tuple(...)` takes the address
  before md_tuple grows `ir.md_ops`; the write lands in the freed buffer. Build the node into a local first.
- **hwasan** (`pass_hwasan.jai`: HWAddressSanitizer + memtag:: MemoryTaggingSupport + CFG.cpp isReachableImpl with
  LoopInfo and exclusion sets; `san_inline_asm` makes InlineAsm values): all 30 RUN lines of HWAddressSanitizer/ and
  X86/ identical. Sweeps 0 differs / 0 bad-ir on x86_64-linux: `hwasan` whole corpus, `forceattrs,hwasan
  -force-attribute=sanitize_hwaddress` with callbacks (the x86-64 default), inline checks
  (-hwasan-instrument-with-calls=0), kernel+recover, page aliases, generate-tags-with-calls + libcall frame records +
  match-all-tag, ifunc/global shadow + no frame record + no use-after-scope + landing pads, no short granules +
  all-globals + tag-bits=5 (1 loud: StackSafety on pointers whose index width differs from their size).
  Not ported, loud: AArch64/RISC-V outlined checks and traps, Android/Darwin thread slots, -hwasan-random-rate.
  Traps: `ConstantInt::get(i32, ~(0x3F << 57))` keeps the high bits in a release build (no implicitTrunc), so the
  "-1" is not the canonical identity and `and %p, -1` stays an instruction (`hwasan_binop_wide_const`); for i128 it
  zero-extends. GlobalVariable::copyAttributesFrom does not copy the comdat. LLVM keeps DT/PDT/LoopInfo updated
  through a DomTreeUpdater; here every instrumented function's analyses are dropped (fam_invalidate) instead.
- **dfsan** (L1.extra.sanitizers.dfsan, complete: 45/45 opt): `pass_dfsan.jai` (DataFlowSanitizer = `Dfs`,
  DFSanFunction = `Dfsf`, the visitor is `dfsv_visit`), `special_case_list.jai` (SpecialCaseList + GlobPattern with
  brace expansion; the -dfsan-abilist files). Sweeps with `-mtriple=x86_64-unknown-linux-gnu` (LLVM's dfsan aborts
  without a Linux triple), 0 differs / 0 bad-ir: plain, --with-test-flags, track-origins=1, track-origins=2 + call
  threshold 0, debug-nonzero-labels + event + conditional callbacks, reaches-function callbacks + origins, the
  combine/gep/select/alignment flags, and ABI lists marking every function uninstrumented as custom / functional /
  discard+warning, and a mixed list (sections, `{a,b}`, `[!a-f]`, escapes, force_zero_labels), each with and without
  origins; tests/perf/compile with origins 4/4. Loud leftovers (LLVM is UB or prints unparsable IR there): origin
  loads on big-endian targets (a 32-bit shift by 32), shadow-mapping constants that don't fit a 32-bit intptr,
  extractvalue/insertvalue of an unsized aggregate (struct of mixed scalable vectors: shadow i8), wrapped calls whose
  arguments don't fit the wrapped function's type; SpecialCaseList v1 regexes beyond literal text and `*`.
- dfsan traps: LLVM 23's BlockAddress has only the block as operand, so `F.replaceUsesWithIf` does not touch
  blockaddress constants (ours have the function as an operand: skip them); `setCalledFunction(&F)` changes the
  call's function type but not its type (a call with another return type stays valid); a struct whose elements
  include scalable vectors of different types is unsized (`type_is_sized` fixed, constfold.jai); the
  DFSanFunction DominatorTree is exact during the visit (recalculated after storeOrigin's split and SplitEdge) but
  stale in the -dfsan-debug-nonzero-labels post-pass (new blocks are "unreachable": dominated by everything).
  Argument shadow loads are inserted before the entry's first instruction each time (so they appear in reverse).
- Perf (x64 build): sqlite3 with -dfsan-track-origins=1 takes 4.2 s (LLVM 0.8 s; parse+print alone 1.1 s); the
  DT recalculation after every conditional origin store is linear per store. No @perf benchmark times dfsan.
- **itanium_canonicalizer.jai** (/root/jai_instr_rest_r): ItaniumManglingCanonicalizer + SymbolRemappingReader +
  SampleProfileReaderItaniumRemapper for -sample-profile-remapping-file (remap.ll, remap-2.ll, remap-unmatched.ll
  pass). The demangler calls `dm_finish` on every finished row; with `p.canon` set that is the FoldingSet uniquing
  with remappings (`ic_make`), so a remapped node changes what the parser sees, as in LLVM. Checked against all
  cases of llvm/unittests/ProfileData/ItaniumManglingCanonicalizerTest.cpp (canonicalize, lookup, forward template
  references, invalid manglings, bad equivalence order) with a throwaway driver: all as LLVM expects. Loud: two
  profile names with the same key (LLVM keeps the first in hash order), ext-binary partial reads with a remapper.
- **demangle.jai** (/root/jai_instr_rest_r): a port of ItaniumDemangle.h (AST rows `Dmn` tagged with the C++ node
  class; printLeft / printRight / hasRHSComponent / hasArray / hasFunction / getSyntaxNode as switches; the parser
  with substitutions, template parameter scopes, forward template references, lambdas, expressions and requires
  clauses) and Demangle.cpp's fallback order. Checked against LLVM on 6056 `_Z` names (corpus + llvm/test, via
  `opt -passes=instrumentor` string constants, script idea in knowledge/llvm/utility-and-analysis-misc.md): all
  identical. Floating-point literals (/root/jai_demangle) print as glibc's printf("%a" / "%La") does, written out by
  hand (`dm_print_float_literal`; x87 long double, subnormals, NaN/inf and invalid x87 encodings checked).
- **demangle_msvc.jai / demangle_rust.jai / demangle_dlang.jai** (/root/jai_demangle): MicrosoftDemangle.cpp +
  MicrosoftDemangleNodes.cpp (node rows `Msn` tagged with the C++ class `Msk`; output / outputPre / outputPost /
  shouldOutputName are switches; children are row numbers, so never hold an `ms_node()` pointer across a call that
  allocates rows), RustDemangle.cpp and DLangDemangle.cpp (both print while parsing; D's null string_view is offset
  -1). Nothing of lib/Demangle fails loudly any more (only `internal:` for LLVM's DEMANGLE_UNREACHABLE spots).
  Verification: `bin/opt` run under the name `jai-demangle <file>` prints llvm::demangle of every line; LLVM's side is
  lib/Demangle compiled from source (knowledge/llvm/utility-and-analysis-misc.md "Oracle"). Identical on all 8124
  mangled names of the corpus + llvm/test `@` names + llvm/test/Demangle + llvm/unittests/Demangle, and on ~145k
  mutated names (102k Microsoft, 21k Rust/D, 23k Itanium) and 640 float literals. tests/pass/rtsan/demangle-names.ll
  keeps a sample in the ratchet. Found on the way: `irb_create_global_string("")` must be `[1 x i8] zeroinitializer`
  (ConstantDataArray::getString; it was `c"\00"`, seen in the instrumentor sweep on the x86-amx tests).
- **instrumentor** (`pass_instrumentor.jai`: Instrumentor.cpp, InstrumentorConfigFile.cpp, InstrumentorUtils.cpp
  (the filter language), InstrumentorStubPrinter.cpp; `json.jai` = Support/JSON.cpp; `llvm_regex.jai` = Support/Regex
  + regcomp.c's parser; `instrumentor_runtime_helper.jai` = the header text LLVM embeds; /root/jai_instr_rest_r):
  all 26 Instrumentation/Instrumentor tests (23 opt, 3 error files) pass, including the written files
  (`generate_rt.ll` writes default_rt.c/.h, `write_config.ll` the default JSON config: `@opt-files`). The importer
  copies `-flag=%S/<file>` configs and turns `-flag=%t.json` into `lit-tmp.json` (docs/testing.md).
  Traps: json::Object is a DenseMap keyed by `hash_value(StringRef)` (xxh3 ^ release seed), so the written config's
  key order is the bucket order (`lj_object_order`); `IRBuilderCallbackInserter` = `irb_insert_hook` in
  ir_builder.jai (every inserted instruction is recorded with an epoch); the "a:" datalayout spec sets the struct
  preferred alignment to the ABI alignment when only one number is given (datalayout.jai, found here).
  Sweeps: default config 10880 identical (18 of them only textually: LLVM's own output does not reassemble, so
  sweep.py says DIFF), 0 differs, 2 loud (an alloca array size wider than i64; target-ext-vector.ll, where our
  output verifier rejects the `__instrumentor_value_pack` global of a target extension type and LLVM's does not);
  before the full lib/Demangle port it was 16 loud, before the Itanium port 117. rt_config.json (everything on):
  10886 identical (18 textually), 0 differs, the same 2 loud (IR only; earlier, with `--files`: 118 loud, the
  demangler cases); load_store_config.json 10895 identical, 0 differs. Loud: llvm::Regex back-references
  and [[:<:]]; reading/writing `-` (stdin/stdout).
- **insert-gcov-profiling** (`pass_gcov.jai`, all of GCOVProfiling.cpp but XCOFF and the clang-only Filter/Exclude
  regexes; /root/jai_instr_rest): the .gcno writer (`Gcov.out` buffer, written with libc open/write), counters,
  writeout/reset/init functions; CFGMST from pass_pgo_instr_gen.jai with a gcov getInstrBB. All 10 GCOVProfiling and
  5 tests/pass/insert-gcov-profiling tests pass, **including the .gcno bytes** (@opt-files, docs/testing.md "Tool
  runs that write files"). Sweeps `--files` (scratch cwd, written files compared): plain 10918/10923 identical,
  `--with-test-flags` 13664 identical, `-gcov-atomic-counter` on tests/e2e + PGOProfile 793/793; 0 differs. Loud: 5
  files with two non-DWO compile units (LLVM reads `FileChecksums[1]` out of bounds: emitGlobalConstructor runs inside
  the CU loop after the first CU). tests/perf/compile has no debug info (nothing to instrument).
  Traps: FuncChecksum is `hash_value(std::string)` = xxh3_64bits ^ 0xff51afd7ed558ccd (release seed), truncated;
  getFirstInsertionPt has the head bit; the `Funcs` list is never cleared between compile units; the cwd comes from
  sys::fs::current_path ($PWD if it names "."); `cast(u32) x << 24` on a u8 shifts the u8 (parenthesize).
- SanitizerCoverage's allow/block lists and SanitizerBinaryMetadata's ignore list go through special_case_list.jai
  (`sancov_allowlist_files` / `sancov_blocklist_files` / `sanmd_ignorelist_files`, the pass constructors' file
  lists); opt's PassRegistry entries pass none, so no test or sweep can reach them.
  2. msan: ARM SIMD handlers.
  None of these passes is timed by a tests/perf benchmark.

## Coroutines (L1.extra.coroutines 298/310: roundtrip 155/155, opt 143/155; /root/jai_coro)

Files: coro_shape.jai (Coroutines.cpp, CoroShape.h / CoroInstr.h accessors as `coro_*` procedures on the
intrinsic calls), pass_coro_early.jai, pass_coro_cleanup.jai (+ Function::createWithDefaultAttr), pass_coro_elide.jai,
coro_spill.jai (SuspendCrossingInfo `Sci`, MaterializationUtils, SpillUtils, libstdc++ `std_sort_by`), coro_frame.jai
(CoroFrame.cpp + performOptimizedStructLayout), coro_debug.jai (frame debug info, resume labels, DIBuilder pieces),
stack_lifetime.jai (StackLifetime for `coro-split<reuse-storage>`), pass_coro_split.jai (CoroSplit, the cloner,
CoroAnnotationElide).

- The 12 `::opt` tests that needed `pgo-instr-gen` / `instrprof` / `sample-profile` pass since those landed
  (155/155).
- Sweeps (whole file, `--with-test-flags`): coro-early, coro-cleanup, coro-elide, `cgscc(coro-split)`,
  `cgscc(coro-split<reuse-storage>)`, `cgscc(coro-annotation-elide)`: 0 differs, 0 bad-ir; the failures are flag
  groups of other units. `module(coro-early),cgscc(coro-split<reuse-storage>,coro-annotation-elide),function(coro-elide),module(coro-cleanup)`:
  10808/10808 identical. `default<O2>` / `default<O0>` on Transforms/Coroutines: 0 differs.
- `coro-split` is a CGSCC pass that takes the `Cgscc_Ur` (cgscc_pm.jai dispatch): the clones go through
  `lcg_add_split_function` / `lcg_add_split_ref_recursive_functions`, then `update_cg_and_am_for_pass` (CGSCC, then
  function pass after `removeUnreachableBlocks` of the ramp), and the SCCs are pushed on `ur.cwl` like LLVM.
- OptimizeFrame: `coro-split<reuse-storage>` by name, or `Pass_Node.opt_level > 0`, which pass_builder_pipelines.jai
  sets on the coro-split nodes of non-O0 pipelines (the printed name stays `coro-split`, like LLVM's).
- Cloning reuses CloneFunctionInto from function_specialization.jai's metadata mapper (`coro_clone_function_into`),
  with a tracking Value_Map (VMap values follow RAUW like WeakTrackingVHs). The arguments map to unlinked
  `freeze poison` dummies that are RAUW'd to poison and dropped afterwards (metadata users become `poison`).
- Pointer-order traps: `sinkLifetimeStartMarkers` iterates a SmallPtrSet<BB, 4>: with more than 3 suspends the order
  is a pointer hash; we pick the unique valid block and fail loudly when several qualify. The AllocaUseVisitor's
  alias map (DenseMap) is iterated in insertion order (LLVM: pointer order; only matters with 2+ aliases created
  before coro.begin). `sinkSpillUsesAfterCoroBegin` sorts with `dominates` (not a strict weak order): std_sort_by is
  libstdc++'s introsort (fails loudly if it would fall back to heap sort).
- Fixed on the way (shared code): fs_map_md wrote a distinct clone's operand into a stale `ir.md_ops` slot when
  mapping the operand grew the array (Jai evaluates the assignment target before the call); erasing the last
  instruction of a block with debug records now leaves them as the block's trailing records
  (`trailing_dbg_records`, adopted by the next `block_append_inst`, like BasicBlock::flushTerminatorDbgRecords /
  adoptDbgRecords); `dbgr_replace_variable_location_op` replaces a #dbg_assign's address too; the ValueMapper remaps
  #dbg_assign addresses and DIAssignIDs.
- Not ported / loud: custom ABIs (`llvm.coro.begin.custom.abi` → "Custom ABI not found"),
  `-coro-elide-branch-ratio` / `-coro-elide-info-output-file`, giving an unwind destination to a catchswitch /
  cleanupret that unwinds to the caller (rewritePHIsForCleanupPad), a coro.await.suspend invoke with operand bundles.
- Perf: not measured beyond the unit (no tests/perf shape contains coroutines).

### Coroutines next steps
- None left in the unit's tests.

## Layer-1b loop passes: IRCE, guards, fusion/flatten, loop-misc extras, strength reduction (/root/jai_loopextras)

Facts that decide output: knowledge/llvm/loop-extras.md.

- **IRCE** (L1.extra.irce COMPLETE 82/82): `pass_irce.jai` = InductiveRangeCheckElimination.cpp +
  LoopConstrainer.cpp (`Loop_Structure`, `Loop_Constrainer`), plus isKnown{Negative,NonNegative,...}InLoop /
  cannotBe{Min,Max}InLoop (LoopUtils.cpp), InvertBranch and BPI swapSuccEdgesProbabilities. The `-irce-*` options are
  parsed by `irce_parse_cl_opt`. The range check's `Use` is kept as (user, operand number): use ids move when a phi
  grows. Sweeps: `irce` 10812/10812 identical, `-irce-skip-profitability-checks` 10812/10812, `--with-test-flags`
  12774/13628 (0 differs; the loud ones are other passes' options), tests/perf/compile `sroa,irce` 4/4.
- **Guards** (L1.extra.guards COMPLETE 72/72): `guard_utils.jai` = Analysis/GuardUtils.cpp + Utils/GuardUtils.cpp
  widen/setWidenableBranchCond + LowerGuardIntrinsic + LowerWidenableCondition; `pass_loop_predication.jai`,
  `pass_guard_widening.jai` (function pass `GUARD_WIDENING` and loop pass `GUARD_WIDENING_LOOP`: `parse_loop_pass`
  picks the LOOP row of a name registered at both levels). GuardWidening's `llvm::sort` of range checks goes through
  `std_sort_by` on indices. Sweeps (whole corpus, plain and `--with-test-flags`): loop-predication,
  guard-widening, loop-mssa(guard-widening), lower-guard-intrinsic, lower-widenable-condition, make-guards-explicit:
  0 differs.
- **LoopFlatten / LoopFusion** (L1.extra.loop-fusion-flatten COMPLETE 72/72): `pass_loop_flatten.jai` (LoopNest pass
  `LOOP_FLATTEN`, added to loop_pm.jai's loop-nest checks next to LNICM / loop-interchange; fails loudly with more
  than 4 linear IV uses (pointer-ordered SmallPtrSet) or when IV widening deleted one of them), `pass_loop_fuse.jai`
  (`Lfu_Dtu` is a lazy DomTreeUpdater over DT *and* PDT; MergeBlockIntoPredecessor goes through a `Lazy_Dtu` whose
  queue is moved into it), `code_mover_utils.jai`. Sweeps (whole corpus, plain + `--with-test-flags`, and after
  `loop(loop-rotate[,indvars])`, with `-loop-fusion-peel-max-count=8` / `-loop-flatten-widen-iv=false`; tests/perf/compile
  after `sroa,loop(loop-rotate)`): 0 differs.
- **Loop-misc** (L1.extra.loop-misc COMPLETE 94/94): `pass_loop_versioning.jai`, `pass_loop_bound_split.jai`,
  `pass_loop_versioning_licm.jai` (laa_compute gained `no_tti` / `no_tli`), `pass_hardware_loops.jai` (the
  loop-count intrinsics were added to gen_intrinsics.py's EXTRA_DECLS), `pass_loop_unroll_and_jam.jai` (LoopNest pass
  `LOOP_UNROLL_AND_JAM`); canon-freeze and transform-warning already existed. `invalidate<all>` inside a loop
  pipeline is a no-op loop pass. Fixed on the way (shared): `block_single_successor` (value_tracking2.jai) had
  getUniqueSuccessor semantics; it now counts successor edges like BasicBlock::getSingleSuccessor. Sweeps (whole
  corpus, plain and with the unit's flags / `--with-test-flags`): loop-versioning, loop-bound-split,
  loop-versioning-licm (+ `loop-mssa(licm)` after it), hardware-loops (forced, phi/guard/nested/64-bit variants),
  loop-unroll-and-jam (`-allow-unroll-and-jam`, `-unroll-and-jam-count=4`, `-unroll-remainder`, `-unroll-runtime`,
  after loop-rotate): 0 differs.
- **Strength reduction** (L1.extra.strength-reduction COMPLETE 60/60): `pass_nary_reassociate.jai` (also has
  `dt_blocks_preorder` = depth_first(DT)), `pass_separate_const_offset.jai` (`Scof_Gti` = gep_type_iterator, reused
  by SLSR), `pass_slsr.jai` (candidates in an array, indices for Candidate *). Sweeps (whole corpus, plain,
  `--with-test-flags`, with `-mtriple=x86_64-unknown-linux-gnu`, and after instcombine / each other): 0 differs.
- Jai trap: `cast(u64) a << 32` is `cast(u64) (a << 32)` (the shift happens in a's own 32-bit type): build 64-bit
  keys with a typed temporary (`hi: u64 = a; (hi << 32) | b`). It made SeparateConstOffsetFromGEP's map keys
  collide (found by the whole-corpus sweep).

## CFI: LowerTypeTests, CrossDSOCFI, GlobalSplit, SimplifyTypeTests (L1.extra.lowertypetests COMPLETE; /root/jai_cfi)

- Files: `pass_lower_type_tests.jai` (LowerTypeTests.cpp: BitSetBuilder, GlobalLayoutBuilder, ByteArrayBuilder,
  LowerTypeTestsModule, x86 jump tables, branch funnels, summary import/export, dropTypeTests),
  `pass_cfi_misc.jai` (CrossDSOCFI, GlobalSplit, SimplifyTypeTests), `module_summary.jai` (a small YAML reader and
  the ModuleSummaryIndex queries for `-lowertypetests-read-summary` / `-wholeprogramdevirt-read-summary`),
  `replace_constant.jai` (convertUsersOfConstantsToInstructions, ConstantExpr::getAsInstruction).
- Fails loudly: `-lowertypetests-write-summary` (no YAML writer), non-x86 jump tables (ARM/Thumb/AArch64/RISC-V/
  WASM), and a disjoint set with more than 16 type ids of equal UniqueId (std::sort's order there is
  implementation-specific; see knowledge/llvm/cfi-and-devirt.md).
- The EquivalenceClasses is `Ltt_Ec` (nodes in insertion order with leader / next links) so member iteration order
  matches LLVM's without pointer-keyed sets.
- Sweeps (whole-file, `--with-test-flags`): lowertypetests, cross-dso-cfi, globalsplit, simplify-type-tests: 0 differs
  (13156 identical; failures are unrelated unsupported options).
- MergeFunc/cfi-thunk-merging now passes (it needed lowertypetests), so L2.lto-passes is COMPLETE.

## WholeProgramDevirt (L1.extra.wholeprogramdevirt COMPLETE 66/66; /root/jai_cfi)

- `pass_wpd.jai`: DevirtModule (single-impl, uniform / unique return value, virtual constant propagation with the
  Evaluator, branch funnels, summary import and export, `-wholeprogramdevirt-check=trap`), the TypeMetadataUtils
  call finders, and `wpd_opt_startup` (optdriver's AssignGUID + updateVCallVisibilityInModule under
  `-whole-program-visibility`; called in `opt_main` after `source_filename` is set, which the private GUIDs hash).
- The Evaluator honours `cfo_no_tli` (const_folding_calls.jai): WPD's Evaluator has no TLI, so library calls do not
  fold. `llvm.debugtrap` was added to gen/gen_intrinsics.py's EXTRA_DECLS (trap mode creates it).
- Fails loudly: `-wholeprogramdevirt-write-summary` to a .bc file, devirtualizing a call with a ptrauth bundle.
  `-devirtualize-speculatively` and `-wholeprogramdevirt-check=fallback` (cp_version_call_site) and the pipeline's
  `-enable-devirtualize-speculatively` (assign-guid, WPD with a module summary from msa_build_index, which leaves
  `psi_cached` as it was: LLVM builds the summary with a ProfileSummaryInfo of its own; drop-type-tests; a second
  inliner) were added by jai_small_gaps (2026-12): sweeps `wholeprogramdevirt -devirtualize-speculatively` 12022/12022
  and `-wholeprogramdevirt-check=fallback` 12023/12023 identical, `default<O2> -enable-devirtualize-speculatively` on
  WholeProgramDevirt, PhaseOrdering, Inline and e2e/pipeline 662/662 identical. Export mode runs (summary-driven call slots,
  `.llvm.merged` promotion, exported `__typeid_*` aliases) but the resolutions it records are never written.
- Sweeps (whole-file): `wholeprogramdevirt --with-test-flags` 13226 identical / 0 differs, the same with
  `-whole-program-visibility`; on the 92 files with type tests: trap + keep-unreachable=false, export (empty and
  import-vcp.yaml summaries), import (vcp-branch-funnel, unique-ret-val1), threshold 1 + `-wholeprogramdevirt-skip`,
  and `lto<O2>` with whole program visibility: 0 differs. No perf benchmark contains type tests (perf not run).

## ObjC ARC (L1.extra.objcarc COMPLETE 104/104; /root/jai_extras_c)

- `objcarc.jai`: ARCInstKind (ObjCARCInstKind.cpp), the ObjCARCAnalysisUtils / ObjCARCUtil helpers, the runtime entry
  points, EraseInstruction, BundledRetainClaimRVs, ProvenanceAnalysis (`Arc_Pa`: the pair cache keyed by
  `(A << 32) | B`, inserted as `true` before the recursive check exactly like LLVM, and the
  GetUnderlyingObjCPtrCached cache with the WeakVH as a plain id and the WeakTrackingVH as a `Vh` slot),
  DependencyAnalysis and PtrState (TopDown / BottomUp states are one struct with `arc_td_*` / `arc_bu_*` procedures),
  objc-arc-aa (`Aa_Kind.OBJC_ARC` in aa.jai: only getModRefInfo(Call, Loc) and getMemoryEffects(F) do anything,
  alias / getModRefInfoMask reduce to AAResultBase's MayAlias / ModRef).
- `pass_objcarc.jai`: objc-arc (ObjCARCOpt), objc-arc-contract, objc-arc-expand, pa-eval. There is no
  objc-arc-apelim in LLVM 23 (apelim.ll runs objc-arc). The cl::opts `-enable-objc-arc-opts`,
  `-arc-opt-max-ptr-states`, `-arc-contract-use-objc-claim-rv` are parsed by `objcarc_parse_cl_opt`.
- Value::stripPointerCasts looks through calls with a `returned` argument; autoupgrade.jai's `strip_pointer_casts`
  does not, so the ARC code uses `arc_strip` (= `strip_pointer_casts_kind(v, .ZERO_INDICES)`). contract-marker.ll's
  `@returnsArg(ptr returned)` needs it.
- Address order: the RRInfo sets (SmallPtrSet<Instruction *, 2>) are insertion-ordered arrays. Past two elements
  LLVM iterates them in pointer order, but nothing visible depends on it: MoveCalls inserts at distinct points,
  DeadInsts erasure order and PairUpRetainsAndReleases' fixpoint are order-independent. The one place where the
  order reaches state is VisitInstructionTopDown inserting the RC identity roots of a release insertion point into
  the top-down BlotMapVector (its iteration order feeds ProvenanceAnalysis' cycle-breaking cache); that fails loudly
  when more than two roots add more than one new pointer (never on the corpus). BundledRetainClaimRVs'
  destructor walks a DenseMap, but each entry only touches its own calls.
- Not ported (debug only): GatherStatistics, the BBState / Sequence printers.
- `llvm.objc.*` runtime entry points were added to gen/gen_intrinsics.py's EXTRA_DECLS (claimAutoreleasedReturnValue
  is declared by no test).
- Sweeps (whole-file, 10823 files): objc-arc, objc-arc-contract, objc-arc-expand, objc-arc,objc-arc-contract,
  pa-eval (default AA and `-aa-pipeline=`), gvn with `-aa-pipeline=basic-aa,objc-arc-aa`: all identical
  (gvn: 1 loud, an x86 hadd known-bits gap); `--with-test-flags` objc-arc / objc-arc-contract 13325 identical,
  0 differs (314 loud, all other passes' options); `--per-function` on the ObjCARC tests 375/375 for objc-arc,
  objc-arc-contract and the pair; tests/perf/compile objc-arc / objc-arc-contract / sroa,objc-arc 4/4. No perf
  benchmark contains ARC calls (perf not run).
## CFG structurization and scalarization (L1.extra.cfg-structurize COMPLETE 109/109, L1.extra.scalarizer COMPLETE 88/88; /root/jai_extras_b)

- Files: pass_lower_switch.jai, control_flow_utils.jai (ControlFlowHub, invertCondition, SplitCallBrEdge, the
  CycleInfo update methods addBlockToCycle / getSmallestCommonCycle), pass_unify_loop_exits.jai,
  pass_fix_irreducible.jai, region_info.jai (RegionInfo, RegionNode graph and iterators, DominanceFrontier,
  `print<regions>` with `-print-region-style`), pass_structurizecfg.jai (+ SSAUpdaterBulk::RewriteAndOptimizeAllUses,
  EliminateNewDuplicatePHINodes, SSAUpdater::RewriteUseAfterInsertions), pass_scalarizer.jai,
  pass_scalarize_masked_mem_intrin.jai (also the legacy pass of llc's IR pipeline, which used to be a silent no-op
  stub in cg_todo_passes.jai), extras_b_cl.jai (the cl::opts of these passes).
- RegionInfo is computed per call of `ri_get` (not cached in the FAM; LLVM's result would be identical for the
  same IR and trees). It keeps the function's DominatorTree pointer and reads it in `ri_contains`, like LLVM, so
  StructurizeCFG's tree updates are seen by the regions. Regions and nodes are temp rows (`Region_Id`, `Rn_Id`).
- `Dom_Tree.slow_queries_unknown` (domtree.jai) marks a tree whose slow-query count depends on pointer order;
  dt_print fails loudly on it while the DFS numbers are invalid. A crossing of the 32-query threshold that happened
  in our order but not in LLVM's is not detected (a residual, never seen on the corpus).
- `-structurizecfg-trace` (ours) prints the function after each region; `-structurizecfg-guess-address-order`
  (ours) dedups in creation order instead of failing.
- Shared fixes: `replace_uses_of_with` (ic_core.jai) returns when From == To, as User::replaceUsesOfWith does
  (otherwise the use moves to the front of its list); the parser's `snan(0x0)` payload is the bit below the quiet
  bit (APFloat makeNaN), was bit 0 (x86_fp80 `+snan(0x0)` printed `+snan(0x1)`).
- Sweeps (whole corpus, 0 differs / 0 bad-ir in all): lower-switch 10817 identical; unify-loop-exits 10610 (207
  llvm-failed: LLVM asserts on switch terminators); fix-irreducible 10789; `require<loops>,fix-irreducible,
  print<loops>,print<cycles>` 10789; lower-switch,unify-loop-exits / lower-switch,fix-irreducible identical;
  print<regions> 10817; structurizecfg 10737 + 2 loud (dedup address order), per function 84168 + 2 loud;
  structurizecfg,print<domtree> 10734 + 5 loud; --with-test-flags structurizecfg 13045 identical, rest loud (other
  passes' cl::opts); sroa,structurizecfg on tests/perf/compile 4/4. scalarizer 10809 + 3 loud (untruncated
  `ConstantInt::get` indices), `scalarizer<load-store;min-bits=32>` 10811, `scalarizer<load-store;min-bits=16>,dce`
  10810, `--with-test-flags scalarizer<load-store>` 13119 (rest: other passes' flags), tests/perf/compile 4/4;
  scalarize-masked-mem-intrin 10817, --with-test-flags 13129 (rest: other passes' flags).

## GC statepoints (L1.extra.gc-statepoints COMPLETE 156/156; /root/jai_extras_c)

- `pass_rs4gc.jai`: RewriteStatepointsForGC (module pass) with its liveness (`Rs_Liveness`: Kill/Live/LiveIn/LiveOut
  SetVectors per block), findBasePointer's BDVState fixpoint, rematerialization (at uses and after statepoints,
  TTI cast costs; getAddressComputationCost is 0 without a SCEV on every target), statepoint / gc.relocate /
  gc.result creation (IRBuilder's CreateGCStatepointCall/Invoke), relocationViaAlloca + PromoteMemToReg, and
  stripNonValidData. `pass_place_safepoints.jai`: PlaceSafepoints (fresh DT / LoopInfo / SCEV like its legacy FPM,
  the poll is inlined with InlineFunction). `safepoint_ir_verifier.jai`: verify<safepoint-ir>.
- Release-build semantics: RS4GC's asserts ("support for FCA unimplemented", "non-leaf call without deopt info")
  are no-ops in LLVM's release build, so they are no-ops here (such values are never live).
- Address order: relocationViaAlloca walks a DenseMap, but only to place loads and stores that PromoteMemToReg
  removes; the allocas themselves are created in Live order. PlaceSafepoints sorts the poll locations by block name
  with std::sort: below 17 elements that is an insertion sort (stable), so ties keep their order; with more and a
  tie it fails loudly. verify<safepoint-ir> seeds its worklist from a DenseMap: the fixpoint is computed from both
  block orders and fails loudly if the reports differ.
- `for x: b..e-1` over a u32 operand range wraps when the range is empty at 0 (a zero-argument call with an empty
  `"deopt"()` bundle): iterate in s64.
- LoopInfo's `top_level` is already LLVM's TopLevelLoops order (`for (Loop *L : LI)`); iterating it reversed
  placed the polls in another order (only visible with two loops: found by the stress run below).
- `isa<IntrinsicInst>` is true for any callee named `llvm.*` (Function::isIntrinsic), also unknown ones whose
  getIntrinsicID() is not_intrinsic: test `glob(f).intrinsic`, not `call_iid != NOT_INTRINSIC`.
- Sweeps (whole-file): rewrite-statepoints-for-gc 10827/10827, place-safepoints 10743/10743, verify<safepoint-ir>
  10825/10825, rewrite-statepoints-for-gc,verify<safepoint-ir> 10824/10824 identical; `--with-test-flags` 13363 / 13276
  identical, 0 differs (280 loud: other passes' options); the RS4GC tests with -spp-rematerialization-threshold=0/100,
  -rs4gc-clobber-non-live, -rs4gc-remat-derived-at-uses=false, -spp-print-base-pointers, and PlaceSafepoints with
  every -spp-* option: 0 differs; `--per-function` 283 + 19 identical.
- The corpus has almost no gc functions, so a stress run (/tmp script, not committed) added `gc "statepoint-example"`
  to every definition of the passing files, optionally turned every `ptr` into `ptr addrspace(1)` and appended a
  gc.safepoint_poll: rewrite-statepoints-for-gc 4903/4903 identical (the rest LLVM rejects), place-safepoints
  1490/1490, function(place-safepoints),rewrite-statepoints-for-gc 796/796, + verify<safepoint-ir> 1058/1058. No perf
  benchmark has gc functions (perf not run).
## OpenMPOpt (L1.extra.openmp-opt COMPLETE 106/106; /root/jai_openmp)

- Files: `pass_openmp_opt.jai` (the passes, OMPInformationCache = `omp_ic`, OpenMPOpt = `oo`, the host
  transformations), `openmp_aas.jai` (AAICVTracker, AAExecutionDomain, AAHeapToShared, AAFoldRuntimeCall,
  registerAAs / registerAAsForFunction, AA::isPotentiallyAffectedByBarrier, AANoSync::isAlignedBarrier),
  `openmp_kernel_info.jai` (KernelInfoState, AAKernelInfo, SPMDization, the custom state machine,
  getUniqueKernelFor, rewriteDeviceCodeStateMachine), `pass_openmp_opt_merge.jai` (mergeParallelRegions with
  createParallel / createMaster / createBarrier / finalize; the IRBuilder is `omb`), `omp_ir_builder.jai`
  (OpenMPIRBuilder pieces),
  `gen_omp_kinds.jai` (generated from OMPKinds.def by `gen/gen_omp_kinds.py`: runtime functions with signatures,
  attribute sets in both OptimisticAttributes variants, ICVs). Facts: knowledge/llvm/openmp-opt.md.
- Attributor hooks added for it (attributor*.jai): AttributorConfig fields on `atr` (`default_init_live_internals`,
  `omp_init_callback`, `omp_ipo_amendable_kernels`, `max_fixpoint_iterations`), simplification callbacks with kinds
  (`Atr_Simpl_Cb`: SCB_NULL, SCB_FOLD_RUNTIME_CALL; LLVM's getAssumedSimplifiedValues / getAssumedSimplified /
  getAssumedConstant semantics), the kernel-environment GlobalVariableSimplificationCallback
  (`atr.gv_simplification_cbs`), VirtualUseCallbacks (`atr.virtual_use_cbs`, checked by checkForAllUses and
  checkForAllCallSites), the AAExecutionDomain lookups of AAIsDead (fences) and AAPointerInfo (aligned regions,
  initial-thread-only, kernel lifetime of allocas), `atr_internalize_functions`, and the CGSCC CallGraphUpdater split
  into `atr_cgscc_reanalyze` (at cleanupIR time) and `atr_cgscc_finalize` (at the end of the pass).
- A KernelInfoState holds SetVectors: copies (`StateBefore = getState()`, `getState() = FnAA->getState()`) are deep
  (`kis_assign`), Jai array copies would share buffers.
- Fixed on the way: AAHeapToStack's isGlobalizedLocal read only the call-site `alloc-family` (LLVM's
  CB.getFnAttr also looks at the callee, where OpenMPOpt puts it); AbstractCallSite recognized a broker through the
  raw callee instead of getCalledFunction (type check).
- code_extractor.jai gained AggregateArgs (`structArg`, `gep_*` / `loadgep_*` with `!align`), ExcludeArgsFromAggregate,
  AllocationBlock and ArgsInZeroAddressSpace for the parallel region outlining.
- Debug records: an instruction created before another instruction's *iterator* (`Instr->getIterator()`, an
  `Instruction *` insert position, `std::next`) adopts the records attached there; one created at `begin()`,
  `getFirstInsertionPt()` or `getFirstNonPHIIt()` (head bit) does not. `omp_insert_before` / `insert_at_position(...,
  false)` vs. a plain insert. The same rule fixed AAIndirectCallInfo's compare/clone/unreachable and
  AAPrivatizablePtr's replacement loads and `.priv` alloca (`debugify,attributor[-cgscc]` over Transforms/Attributor
  had 4 / 5 differs, now 0).
- Fails loudly: GPU triples (nvptx / amdgcn), merging parallel regions of device code, merging regions of two or
  more blocks of one SCC (BB2PRMap is pointer-ordered), more than 4 outside users of a sequential-region value
  (a SmallPtrSet), a function named `__last` matching OMPRTL___last. Remarks: see "Optimization remarks".
- Tests: `tests/pass/openmp-opt/` (32 files) are LLVM's GPU-only OpenMP tests with the target triple and the
  `-mtriple` / remark flags removed (custom state machines, SPMDization with guards, deglobalization, kernel
  environment folding, `--data-layout=A5`, OptimisticAttributes): all pass. The GPU tests that use nvvm / amdgcn
  intrinsics were left out (gen_intrinsics.jai does not know them, so their attributes and AANoSync::isAlignedBarrier
  would differ).
- Sweeps (whole corpus): `default<O2>` 10816 identical / 0 differs / 0 bad-ir / 35 loud (was 87 loud: the 25 OpenMP
  modules, 15 loop-vectorize-with-profile-summary and 13 GlobalsAA-with-!callback files all pass now); remaining
  loud: alloc-token 12, cg-profile value profiles 6, SROA dbg_assign 4, inline ObjC ARC 3, SROA known vscale 3,
  loop-rotate convergence tokens 2, 1 each: avoid-assume-hang timeout, inline strictfp, inline vtable promotion,
  x86 hadd known bits, loop-idiom store chain order. `default<O2> --with-test-flags` 13273 / 0 / 0 / 352 loud;
  tests/perf/compile 4/4. `openmp-opt`, `openmp-opt-cgscc`, `openmp-opt-postlink` (plain and `--with-test-flags`)
  and `default<O2>`, `lto<O2>`, `lto-pre-link<O2>`, `thinlto-pre-link<O2>` on the 25 OpenMP corpus files and on
  tests/pass/openmp-opt: 0 differs; the same 57 files with `-openmp-opt-enable-merging` (openmp-opt-cgscc,
  `attributor,cgscc(openmp-opt-cgscc)`, default<O2>, lto<O2>) and under `debugify,` (openmp-opt, openmp-opt-cgscc,
  attributor, attributor-cgscc, default<O2>): 0 differs.
- Perf: no benchmark has OpenMP (the passes exit early).
## LoadStoreVectorizer (L1.extra.load-store-vectorizer COMPLETE 44/44; /root/jai_extras_d)

- `pass_load_store_vectorizer.jai`, a whole-file port (the Vectorizer object is `Lsv`, chains are `[..] Lsv_Elem`
  in temp storage, the MapVector of equivalence classes is `Lsv_Class_Map` with erased flags, the MRU list of
  gatherChains is an index-linked list). Flags in `extras_d_cl.jai`.
- Address order: mergeEquivalenceClasses walks a `DenseMap<const Value *, const Value *>`; the only visible effect
  is the position of newly created target classes, so we fail loudly when one reduced key creates two or more new
  target classes (`-load-store-vectorizer-guess-address-order` guesses insertion order). deleteExtraElements walks a
  `DenseSet<Instruction *>`, but the set of deleted instructions does not depend on the order (audited).
- Shared fixes made here: `st_isUnalignedMem16Slow` (X86Subtarget clears the i586 tuning bit when SSE4.2/SSE4A is
  available; the default TuneCPU is i586, so without this every `-mattr=+avx` module looked slow at 16-byte
  unaligned accesses), and `tti_allows_misaligned_memory_accesses` now applies isMemoryAccessFast's isBitAligned
  test. `-mcpu haswell` (value as the next argument) is accepted (`extras_d_takes_value`).
- Sweeps: `load-store-vectorizer --with-test-flags` 13341 identical, 0 differs, 241 loud (none from this pass: other
  passes' options/IR); plain 10772/10777 (5 loud); `sroa,instcombine,load-store-vectorizer -mattr=+avx512f` over
  tests/perf/compile + tests/e2e 694/694. No perf shape exercises the pass (its cost is LLVM's: O(n^2) isSafeToMove
  bounded by the 64-chain MRU).

## Hardening: BoundsChecking, AllocToken, LowerAllowCheck, KCFI, SafeStack, StackProtector (L1.extra.hardening COMPLETE 144/144; /root/jai_extras_c)

- `pass_hardening.jai`: kcfi, lower-allow-check (`<cutoffs[..]=N;runtime_check=N>`), bounds-checking (`<trap|rt|rt-abort|
  min-rt|min-rt-abort;merge;handler-preserve-all-regs;guard=N>`, the NoSanitizeInserter as "mark every instruction
  created after this id"), alloc-token (all four modes, module-flag and cl::opt overrides), plus
  `create_rng` = Module::createRNG (std::mt19937_64 seeded by std::seed_seq from `-rng-seed` and the salt
  name + filename(ModuleID); libstdc++'s bernoulli_distribution is `generate_canonical<double,53>() < p`) and
  `get_stable_sip_hash` (SipHash-2-4, the key of llvm/lib/Support/SipHash.cpp). The RNG is checked by
  `alloc-token<mode=random>` (with and without -rng-seed) and `-lower-allow-check-random-rate=0.1/0.5/0.9`: identical.
- `hardening_target.jai`: the x86 TargetLowering hooks (getIRStackGuard with the TLS slot of glibc/musl/Android/
  Fuchsia, insertSSPDeclarations, getSafeStackPointerLocation, the stack-protector-guard* module flags) and the
  stack-protector / safestack rows of the x86 runtime libcall table. Non-x86 triples fail loudly (LLVM needs a
  TargetMachine; with no triple LLVM's opt stops with "pass '<name>' requires TargetMachine", as we do). The MSVC security cookie and -stack-protector-guard-symbol fail
  loudly.
- `pass_stack_protector.jai`: requiresStackProtector, InsertStackProtectors (SelectionDAG SP when the guard is not an
  IR TLS slot: only the prologue), CreateFailBB; isInTailCallPosition for the tail call before a return (aggregate or
  other returned values fail loudly). `pass_safe_stack.jai`: SafeStack + SafeStackLayout (regions as an array;
  LLVM's `Regions.insert(&R, R0); continue;` re-examines the moved region, kept as is), May-liveness live ranges from
  stack_lifetime.jai; inlining a defined __safestack_pointer_address fails loudly.
- These are RequiredPassInfoMixin passes (they also run on optnone functions): bounds-checking, kcfi,
  lower-allow-check, alloc-token, safe-stack, stack-protector, verify<safepoint-ir>.
- Shared fixes: memory_builtins.jai's ObjectSizeOffsetEvaluator cache now follows RAUW like LLVM's WeakTrackingVH
  (a size/offset phi folded to a constant left a dangling id in the cache: `<badref>` in BoundsChecking/phi.ll), it
  strips with Value::stripPointerCasts (through `returned` arguments), and ConstantPointerNull of a vector of
  pointers now has address space 0 (it read the vector's element count).
- bounds-checking fails loudly when the object size, the offset and the pointer's index type have different widths
  (an addrspacecast between address spaces of different index widths): LLVM asserts there (its release build
  compares and folds APInts of mismatched widths).
- Sweeps (whole-file, 10828 files): kcfi, lower-allow-check (+ `<cutoffs[0|1|2]=990000;runtime_check=1>`),
  alloc-token (default, increment, typehash) identical; bounds-checking (trap, rt;merge, min-rt-abort;guard=3) 10825
  identical, 0 differs, 1 loud (the index-width assertion above); stack-protector and safe-stack with -mtriple
  x86_64-pc-linux-gnu / x86_64-unknown / x86_64-linux-android / x86_64-linux-musl / x86_64-apple-darwin /
  x86_64-unknown-openbsd / x86_64-unknown-fuchsia / i386-pc-linux-gnu / x86_64-pc-windows-msvc: 0 differs (after
  fixing Darwin's PIC relocation model for __stack_chk_guard's dso_local), safe-stack with -safe-stack-coloring=0,
  -safe-stack-layout=0, -safestack-use-pointer-address: 0 differs; `--with-test-flags` kcfi / bounds-checking /
  lower-allow-check / stack-protector / safe-stack: 0 differs; tests/perf/compile: identical. The AllocToken and
  LowerAllowCheck tests with random modes / rates and -rng-seed: identical. Stress (/tmp script): sspstrong on every
  function (x86_64 linux) 1186/1186, sspreq (darwin) 597/597, safestack 1194/1194, safestack+sspstrong 796/796,
  bounds-checking<rt;guard=3> 800/800 (the rest LLVM rejects or fail loudly). No perf benchmark has these attributes.
- SafeStack sizes and offsets are LLVM's `unsigned` (32-bit): huge allocas wrap exactly as there. StackLifetime's
  constructor collects the markers, so -safe-stack-coloring=0 still erases them and the full live range has
  Instructions.size() bits.

## Utility passes and misc analysis printers (L1.extra.utility 41/44, L1.extra.analysis-misc COMPLETE 58/58; /root/jai_extras_b)

- Files: pass_utility_misc.jai (instnamer, strip-convergence-intrinsics, strip, strip-nondebug,
  strip-dead-cg-profile, metarenamer), pass_utility_module.jai (reg2mem, lower-global-dtors, lower-ifunc,
  fatlto-cleanup, hipstdpar-interpose-alloc / -math-fixup, ctx-prof-flatten), pass_normalize.jai (IRNormalizer),
  pass_strip_dead_debug_info.jai (+ DebugInfoFinder), pass_lint.jai (Lint + FindInsertedValue),
  ir2vec.jai (vocabulary JSON reader, embedders, `print<ir2vec>`, `print<ir2vec-vocab>`),
  analysis_printers_extras_b.jai (print<hash-recognize> (a loop pass), print<structural-hash>[<detailed>|
  <call-target-ignored>], print-profile-summary, print<stack-safety-local>, print-stack-safety,
  print<stack-lifetime><may|must>, print<func-properties>). The cl::opts are in extras_b_cl.jai.
- Utility remaining: 3 strip-dead-debug-info tests keep several CUs live and fail loudly on the CU set's pointer
  order (see the address-order table). strip-nonlinetable-debuginfo and strip-debug-declare are in
  pass_strip_nonlinetable_debuginfo.jai (jai_misc_tail; knowledge/llvm/debug-info.md). Not ported: hipstdpar-select-accelerator-code,
  ctx-prof-flatten with a contextual profile (`-use-ctx-profile` is not an option of ours: unsupported-option
  error) and ctx-prof-flatten-prethinlink (not registered).
- Shared fixes: `set_name` creates the new name before dropping the old one (setNameImpl; metarenamer's numbering)
  and caps local names at 1024 bytes; `Crit_Edge_Options.preserve_loop_simplify` defaults to true like LLVM's.
- ir2vec.jai calls libc `strtod` (#foreign, for JSON numbers and `cl::opt<float>` values, like LLVM's parsers) and
  formats `%.2f` itself, exactly (ir2vec_fmt2). Not a new dependency: libc is already linked.
- Known residual (silent, 1 corpus file; also `attributor -attributor-print-dep` there, which shows LLVM's extra
  AAs for the second constant): LLVM 23 has two zero constants for FP vectors that print the same:
  `ConstantAggregateZero` (AutoUpgrade's x86 maskz upgrades call `ConstantAggregateZero::get`) and a ConstantFP
  splat (`Constant::getNullValue`, the parser). impl/jai has one, so print<func-properties> counts an upgraded
  maskz zero as a ConstantFP operand (MemorySanitizer/X86/avx512-intrinsics-upgrade.ll, detailed only).
- Sweeps (whole corpus, 10828 files): instnamer, strip-convergence-intrinsics, strip-dead-cg-profile,
  lower-global-dtors, lower-ifunc, fatlto-cleanup, hipstdpar-*, metarenamer, `require<loops>,break-crit-edges`,
  ctx-prof-flatten all identical; reg2mem 10821 + 7 llvm-failed; strip-dead-debug-info 10826 + 2 loud; normalize
  10610 + 218 loud (metadata operands, same-named operands, unnamed struct types in constants), 0 differs;
  lint 10821 + 1 loud (known bits of x86 hadd) + 6 llvm-failed; print<structural-hash> / <detailed> /
  <call-target-ignored> 10828 each; print-profile-summary 10826; print<hash-recognize> 10828;
  print<stack-safety-local> / print-stack-safety 10603 + 225 loud (callee order); print<stack-lifetime><may> /
  <must> 10828; print<func-properties> (plain and detailed) identical but for the residual above; print<ir2vec>
  symbolic and flow-aware 10828 (with the dummy_3D_nonzero_opc vocabulary).

## Codegen IR passes, Layer 1b (L1.extra.codegen-ir-misc COMPLETE 116/116; /root/jai_extras_d)

- Files: `pass_lower_atomic.jai`, `pass_lower_invoke.jai`, `pass_indirectbr_expand.jai` (replaces llc's guard),
  `pass_consthoist.jai` (now also the -consthoist-gep path, -consthoist-with-block-frequency=false and the optsize
  maximizeConstantsInRange; `should_optimize_for_size_fn` in psi.jai), `cg_interleaved_access.jai` (an opt pass
  now; getMask's IR side effects for masked/vp accesses and the (de)interleave intrinsics) + `x86_interleaved_access.jai`
  (X86InterleavedAccessGroup: AVX factor-3/4 lowering), `pass_infer_address_spaces.jai`, `pass_global_merge.jai`,
  `pass_expand_ir_insts.jai` (replaces llc's guard; also IntegerDivision.cpp). cl::opts in `extras_d_cl.jai`.
- Traps found: the new-PM GlobalMergePass ignores -global-merge-max-offset (MaxOffset comes only from
  `global-merge<max-offset=N>`, default 0 = nothing merges) but doMerge reads -global-merge-group-by-use and
  -global-merge-ignore-single-use directly. InferAddressSpaces does nothing on x86 unless
  -assume-default-is-flat-addrspace. ExpandIRInsts' CreateSelectWithUnknownProfile calls pass "sign" / "saturated"
  as the *pass name* argument (the selects stay unnamed). LowerAtomic's load/store lowering does not count as a change.
- Shared fixes: `take_name` drops the destination's name when the source has none (Value::takeName);
  `set_name` caps local names at 1024 bytes (-non-global-value-max-name-size) and, like createValueName, uniquifies
  a truncated name that equals the current one (repeated block renames in ExpandIRInsts).
- Order notes: InterleavedAccess's tryReplaceExtracts walks a DenseMap of extracts: only the new extracts' use-list
  order depends on it (not printed); we use the load's user order. InferAddressSpaces / GlobalMerge maps are lookups.
- Sweeps (0 differs, 0 bad-ir everywhere): lower-atomic / lower-invoke --with-test-flags 13535 / 13527 identical;
  indirectbr-expand -mattr=+retpoline 2163/2163; consthoist --with-test-flags (also -consthoist-gep
  -consthoist-with-block-frequency=false) 13521; interleaved-access --with-test-flags 5173, -mattr=+avx2 10853/10853,
  sroa,instcombine,loop-vectorize,interleaved-access over LoopVectorize/X86 + perf + e2e 797/797;
  infer-address-spaces -assume-default-is-flat-addrspace 10859/10859, plus LLVM's own InferAddressSpaces tests
  (not imported: AMDGPU/NVPTX dirs) with the triple dropped: 44/44 identical (48/48 with -mtriple=x86_64);
  global-merge<max-offset=100|1000;merge-const;merge-const-aggressive|64;...> --with-test-flags 13555, also with
  -global-merge-group-by-use=false / -global-merge-ignore-single-use=false 10860/10860; expand-ir-insts with
  -expand-div-rem-bits=0 -expand-fp-convert-bits=0 (x86_64 and i686) 10850/10850, --with-test-flags 5191.

## LowerMatrixIntrinsics (L1.extra.lower-matrix COMPLETE 98/98; /root/jai_matrix)

- `pass_lower_matrix.jai`: `lower-matrix-intrinsics`, `lower-matrix-intrinsics<>`, `lower-matrix-intrinsics<minimal>`
  (+ TileInfo from MatrixUtils.cpp), and `-enable-matrix` in the O1-3 pipelines (`lower-matrix-intrinsics,early-cse`
  after lower-constant-intrinsics) and at -O0 (`function(lower-matrix-intrinsics<minimal>)`). All the pass's cl::opts
  are parsed (`lm_cl`). Remarks: RemarkGenerator / ExprLinearizer and the OpInfoTy counters (`Lm_Mat.oi`), see
  "Optimization remarks". `-matrix-print-after-transpose-opt` fails loudly.
- `Irb.fmf` (ir_builder.jai) is IRBuilder::setFastMathFlags: irb_insert ORs it into every FPMathOperator it inserts
  (what setFPAttrs does in CreateBinOp/CreateFNeg/CreateCast/CreateCall/CreateSelect/CreatePHI). 0 for every other
  pass, so nothing else changed. The pass relies on the builder keeping the flags after emitMatrixMultiply.
- The release-build LLVM we compare with has assertions off: `llvm.matrix.column.major.load/store` with
  `-matrix-default-layout=row-major` is lowered (row-major), not rejected; we do the same.
- Verified beyond the corpus: the 22 skipped LLVM tests of the directory (aarch64 triple / remarks / asserts) with
  their RUN lines and the triple rewritten to x86_64 or removed: all identical (tiled loop nests, alias checks with
  copies, dot products, remainder splitting, `<minimal>`); and every LLVM test file under 4 targets (none, x86_64,
  +avx2, +avx512f) x 7 argument sets (default, row-major, force-fuse, loops threshold 0, `-O2 -enable-matrix`,
  `-O0 -enable-matrix`, `<minimal>`): 1976 identical, 0 differs, 12 where LLVM itself crashes (`tools/lower_matrix_xcheck.sh`).
- Sweeps (2026-11): `lower-matrix-intrinsics` 10923/10923 identical, `<minimal>` 10923/10923, `--with-test-flags`
  13648 identical + 105 loud (other passes' flags), `-O2 -enable-matrix` 10842 identical + 71 loud (all pre-existing
  -O2 gaps), `-O0 -enable-matrix` 10920 identical, `--with-test-flags -O2 -enable-matrix` 13530 identical + 204 loud;
  0 differs / 0 bad-ir everywhere.
- Compile time: a chain of 4x4 double multiplies + fadds scales linearly (500/2000/8000 ops: 0.7/2.8/11.3 s with the
  x64 build, LLVM 0.3/1.4/6.9 s). Sinking transposes through deep add/multiply trees is exponential in LLVM too
  (it duplicates subtrees); both get killed on a 200-deep (A*A)^t + A*A chain. No tests/perf shape uses the pass.

## Assignment tracking (L1.extra.assignment-tracking)

- `assignment_tracking.jai`: the at:: helpers (getDVRAssignmentMarkers, deleteAssignmentMarkers, RAUW, remapAssignID,
  calculateFragmentIntersect), DbgVariableRecord's assign-specific setters, mergeDIAssignID (`merge_di_assign_id`,
  used by InstCombine, LICM, SLP, MemCpyOpt, AggressiveInstCombine), trackAssignments + the `declare-to-assign` pass,
  and SROA's migrateDebugInfo / calculateFragment. Users: SROA (all rewriter call sites, MigrateOne, the aggregate
  store splitter, deleteDeadInstructions, RemoveRedundantDbgInstrs at the end), mem2reg (AssignmentTrackingInfo,
  cleanUpDbgAssigns), DSE (shortenAssignment), the inliner (trackInlinedStores, fixupAssignments), ADCE (linked
  records stay), ValueMapper / llvm-link / LoopRotate remapping, the verifier.
- Marker order: getAllDbgVariableRecordUsers sorts by the DIAssignID operand's use-map index, descending. Each
  tracked operand has its own index in LLVM, so the DIAssignID stamp (`at_assign_stamp`, default = record index,
  re-stamped by `dbgr_set_assign_id`) is separate from the location stamp (`dbgr_stamp`).
- at::getAssignmentInsts is context-wide in LLVM; `at_rauw` scans every function, `dbg_assign_has_linked_insts`
  only the record's function (an ID shared across functions is invalid IR anyway). ADCE precomputes the set.
- Sweeps 2026-11 (corpus, plus 221 clang `-O2 -g -gno-key-instructions -Xclang -disable-llvm-passes` builds of
  tests/e2e/src, not committed): `declare-to-assign,X` for sroa/mem2reg/instcombine/dse/memcpyopt/simplifycfg and
  `function(declare-to-assign),cgscc(inline)`: 0 differs. `default<O2>` on the `-g` builds: 5 differs, identical with
  and without declare-to-assign (plain dbg_value/DIArgList salvage differences in the O2 pipeline, not assignment
  tracking: memory_static_local_volatile, 2003-04-22-Switch, puzzle, linpack-pc, richards_benchmark) and one loud
  "remapping a DIArgList debug location" (memory_pointers). Not investigated.
- `debugify,cgscc(inline)` (2026-11): 0 differs after making the inliner's `X::Create(.., I->getIterator())`
  insertions adopt the records in front of I (`insert_at_position(.., false)`: the invoke's normal-dest branch,
  merged deopt / funclet call rebuilds, cleanupret / catchswitch rebuilds), the CloneAndPrune simplification keep
  VMap[OrigV] = V for an erased instruction (WeakTrackingVH), and the store-to-load forwarding RAUW with metadata.
  AutoUpgrade's builder (`builder_insert`) adopts the same way (an upgraded `llvm.lifetime.start` ends up after the
  `#dbg_assign` upgraded from the intrinsic in front of the old call).
- findDbgUsers: the DIArgLists containing the value are visited in **ascending** tracking order (fixed 2026-11;
  `debugify,instcombine` 14 -> 4 differs; the last 4 are fixed, see "Debug info in the O2/O3/LTO pipelines").

## Debug info in the O2/O3/LTO pipelines (jai_debuginfo, 2026-12)

Sweeps over the whole corpus (now including the clang `-g` builds `tests/*/O0-g`, `tests/*/pipeline-g`), silent
mismatches (differs + bad-ir) / loud failures:

| sweep | 2026-11 | at resume (2026-12-02) | now |
| --- | --- | --- | --- |
| `debugify,instcombine` | 4 / - | 0 / 0 | 0 / 0 |
| `debugify,default<O2>` | 82 / - | 29 / 62 | 0 / 1 (timeout, avoid-assume-hang.ll) |
| `debugify,default<O3>` | - | - | 0 / 1 (same timeout) |
| `debugify,lto<O2>` | - | - | 0 / 3 (they fail without debugify too: a timeout, FunctionSpecialization/bug55000 broken module, >64-bit index widths) |
| `-g` tests `::opt` (pipeline-g) | - | 203 / 241 pass | 241 / 241 |
| `-g` tests `::isel-ir` | - | 423 / 482 pass | 482 / 482 |
| `default<O1/O2/O3>`, `lto-pre-link<O2>`, `lto<O2>` on the 482 `-g` files | - | - | 482 / 482 identical each |

Re-sweep after resuming (2026-12-09, corpus now 11889 files incl. the new ThinLTO/LTO imports), silent / loud:

| sweep | before (main at resume) | after |
| --- | --- | --- |
| `debugify,instcombine` | 0 / 0 | 0 / 0 |
| `debugify,default<O2>` | 1 / 1 | 0 / 1 (avoid-assume-hang timeout) |
| `debugify,default<O3>` | 1 / 1 | 0 / 1 (same) |
| `debugify,lto<O2>` | 2 / 3 | 0 / 3 (unchanged loud: timeout, bug55000, >64-bit index widths) |
| `--per-function debugify,instcombine` | 0 / 1 (panic, SROA/basictest @test21) | 0 / 0 |
| `--per-function debugify,default<O2>` | - | 0 / 0 (86936 functions) |
| `--per-function debugify,default<O3>` | - | 0 / 0 (86936 functions) |
| `--per-function debugify,lto<O2>` | 0 / 1 (panic, speculate-constexpr-gep-cost @f) | 0 / 0 |
| `--with-test-flags debugify,instcombine` | 0 / 27 | 0 / 13 (unsupported flags, none debug info) |
| `--with-test-flags debugify,default<O2>` / `<O3>` / `lto<O2>` | 0 / 28, 0 / 28, 0 / 55 | same (unsupported flags/pipelines, knowledge retention in the default pipelines) |
| `-g` tests `::opt`, `::isel-ir`, `::roundtrip` | 241, 482, 482 pass | same (`::run` needs codegen) |

Root causes: (1) deleting a global (the inliner's dead linkonce function) nulled its ConstantAsMetadata only in
tuples; DI nodes (`DITemplateValueParameter(value:)`) kept `ptr poison` and stayed uniqued, LLVM gives `value: null`
and a distinct node (ThinLTO/X86/ditemplatevalueparameter-remap.ll, dicompositetype-unique2.ll). (2) Loads.cpp's
memset containment test: `(LoadOffset - StoreOffset) * 8` wraps in int64, the Jai cast bounds check panicked.
(3) TTI::getInstructionCost of a constant-expression cast passed the constant as the instruction to
getCastContextHint (read ir.insts, panicked; LLVM passes `dyn_cast<Instruction>(U)`, null). (4) `-enable-knowledge-retention` failed loudly for `debugify` itself (Debugify.cpp never calls salvageKnowledge).

Also 0 differs: `debugify,X` for slp-vectorizer, loop-reduce, div-rem-pairs, dfa-jump-threading, jump-threading,
simplifycfg, cgscc(inline), licm, loop-unroll, gvn, loop-vectorize, indvars, simple-loop-unswitch<nontrivial>,
loop-rotate, sroa, loop-simplify.

Root causes fixed (one commit each, `jai: debug info: ...`):
- Record placement: `Instruction::insertAfter` is a plain list insert (div-rem-pairs); `moveAfter` is head
  insertion (div-rem-pairs, codegenprepare); SLP's `CloneInst->insertBefore(Inst->getIterator())` adopts;
  loop-vectorize's runtime-check unhooking is a non-preserving `moveBefore`; splitIndirectBrCriticalEdges splits at
  a head-bit iterator; simplifycfg's sinkLastInstruction moves to a head-bit getFirstInsertionPt.
- Locations: `SelectInst::Create(.., MDFrom)` copies every attachment (instcombine folds, CGP's addressing-mode
  selects); `copy_debug_loc` clears when the source has none (WidenIV); dropLocation of `llvm.*` calls without an
  intrinsic ID; call promotion's merge branch takes the call's location.
- Record values: ValueAsMetadata RAUW onto an already tracked value re-tracks the users even when the pass built no
  record index (`md_value_replace` scans the function; it was a no-op before, so the inliner's call-result records
  kept old stamps and findDbgUsers' order came out wrong); blockaddress replacement goes through handleRAUW
  (inttoptr 1, not poison); DFA jump threading does not remap cloned records; DIArgList remapping in
  RemapDbgRecordRange and insertDebugValuesForPHIs (was a loud error, 25 files).
- Key-instruction atoms (was a loud error in 36 files): CloneBasicBlock maps atoms by default, jump threading /
  simplifycfg / foldBranchToCommonDest / simple-loop-unswitch remap them, getMergedLocation allocates a new group
  across inlined-at chains.
- SLP: reusing an external-use extract does `CI->moveAfter(I)` even when CI is I (hands the adopted records back);
  loop-reduce: SCEV-based salvaging of #dbg_value (lsr_salvage.jai; was a loud error in 55 `-g` isel-ir tests), with
  IVUsers computed before the gather like LLVM (the gather's getSCEV calls otherwise changed LSR's solution).
- jump threading's SplitBlockAndInsertIfThen takes the split branch's (atom-less) location; ConstantFoldTerminator's
  indirectbr-to-unreachable keeps the trailing records; interleaved-access's binop shuffles have no location.
- findDbgUsers groups DIArgLists by their values: LLVM uniques lists per ValueAsMetadata, so a list built from an
  alias VAM node here (md_value_rauw) is the same list there (PhaseOrdering/X86/vector-reductions-expanded.ll under
  `debugify,lto<O2>`); deleting a value re-tracks its users also in passes without a record index.
- `--with-test-flags` sweeps of `debugify,default<O2>` and `debugify,lto<O2>`: 0 differs (salvage now treats
  `-use-constant-int-for-fixed-length-splat` splats as ConstantInt; heap-to-stack's cast adopts records); the loud
  failures there are unsupported flags/pipelines, unrelated to debug info.
Found on the way, not debug info: LLVM's parser drops fast-math flags on `phi` in some modules
(vector-reductions-expanded after 281 passes of `debugify,lto<O2>`: `opt -S` of its own output loses `phi fast`);
`lto<O2>` panicked in tti_instruction_cost on constant-expression GEPs (SimplifyCFG/select-gep.ll; fixed: the
padding read past the operand list and the opcode came from ir.insts) and FunctionSpecialization/bug55000 produces a
broken module (not fixed), both without debugify.

## Pass registry gaps (L1.extra.registry-gaps; /root/jai_registry_gap, 2026-11)

**Method.** Every name in `lib/Passes/PassRegistry.def` (MODULE/CGSCC/FUNCTION/LOOP/LOOPNEST passes, analyses as
`require<name>`, *_WITH_PARAMS, the *_CALLBACK pipeline names, alias analyses as `-aa-pipeline=`) and the IR passes
of `lib/Target/X86/X86PassRegistry.def`, run by both opts on a trivial x86-64 module with a loop (script: a Python
loop over the .def entries; MACHINE_FUNCTION_PASS rows are MIR and left out). A name counts as a gap when LLVM's opt
accepts it and ours says "unknown pass name". Before: **159 gaps** (of 462 IR names). After this work: **58**, all
excluded, owned by another agent, or listed under "still to port" below; LLVM itself rejects 31 names on that
module without extra arguments (`default<O#>` etc. need parameters, `function-import` a summary file), checked
separately.

**Where.** `src/registry_gaps.jai` holds `GAP_PASS_TABLE` (rows appended to `pass_table` by `lookup_pass`, with a
`Gap_Kind` per row in `pass_gap_kinds`) and the `gap_run_module/function/loop/cgscc` dispatch behind four Pass_Kind
values (GAP_MODULE, GAP_FUNCTION, GAP_LOOP, GAP_CGSCC), so passes.jai only got a handful of lines. Names registered
at several levels (`print`, `invalidate<all>`, `require<pass-instrumentation>`, `trigger-verifier-error`,
`require<verify>`) are looked up with `lookup_pass_at(name, levels...)` in each parse_*_pass. Parametrized gap
names (`*-callbacks<O#>`, `function-simplification<O#>`, `instcount<pre-opt>`) are matched by the longest row name
that prefixes `name<`.

**Ported (LLVM file, lines):**
- Pass-manager names: the 11 extension-point callbacks (opt registers none: no-ops, with LLVM's opt-level parsing),
  `require<>` of no-op / marker analyses (no-op-*, pass-instrumentation, fam-proxy, callgraph, inline-advisor,
  ir-similarity, immutable-module-summary, runtime-libcall-info, collector-metadata, access-info, ephemerals,
  should-run-extra-*, ssp-layout, uniformity, static-data-profile-info, ddg, function-level verify),
  `invalidate<all>` (module / cgscc / function), `no-op-loopnest` (a loop-nest pass: top-level loops only),
  `extra-vector-passes` (empty from text), `function-simplification<O1-3>` (expanded at parse time),
  `inliner-wrapper-no-mandatory-first`, count-visits, instcount (statistics only), helloworld (18),
  trigger-crash-*, function-level trigger-verifier-error.
- IR printers `print` at module / function / loop level (IRPrintingPasses.cpp 78, LoopInfo.cpp printLoop).
  Printing a function is Value::print: ShouldInitializeAllMetadata, which numbers every function's *metadata* but
  not their call-site attribute groups (printer.jai `process_function(md_only)`; the verifier's slot tracker had
  the same bug and is fixed too). That module part is now kept across functions (print_util.jai), so
  `function(print)` is linear: 1.5 s on SPASS.ll where LLVM's per-call ModuleSlotTracker takes 25 s.
- print<cfg-sccs> (CFGSCCPrinter.cpp 34), print<domfrontier> (DominanceFrontier.cpp 93 + Impl.h; see below),
  print<module-debuginfo> (ModuleDebugInfoPrinter.cpp 141 + DebugInfoFinder in debug_info_finder.jai),
  print<inline-cost> (InlineCost.cpp annotation writer: InstructionCostDetailMap in inline_cost.jai; the printer's
  analyzer has an ORE, so ComputeFullInlineCost is on, and no GetBFI), print<uniformity> (no target we support has
  branch divergence), print<inline-advisor> ("No Inline Advisor"; a cached advisor fails loudly).
- strip-gc-relocates (StripGCRelocates.cpp 80), flatten-cfg (FlattenCFGPass.cpp 106 + Utils/FlattenCFG.cpp 525),
  assume-builder / assume-simplify (AssumeBundleBuilder.cpp 562: salvageKnowledge now takes the DT too),
  lower-emutls (LowerEmuTLS.cpp 173: the new-PM pass lowers every thread_local global, it never asks
  useEmulatedTLS), dwarf-eh-prepare (DwarfEHPrepare.cpp 433, incl. pruneUnreachableResumes at
  -codegen-opt-level>0), sjlj-eh-prepare (SjLjEHPrepare.cpp 525), gc-lowering (GCRootLowering.cpp, IR part) with
  collector-metadata (unknown GC strategies are a fatal error like LLVM's), shadow-stack-gc-lowering
  (ShadowStackGCLowering.cpp 426).
- inline-asm-prepare (InlineAsmPrepare.cpp 268: callbr landing pads, SSAUpdater), cfguard (CFGuard.cpp 329: check
  and dispatch mechanisms).
- llc's codegen IR passes as opt passes: x86-partial-reduction (full port, cg_x86_partial_reduction.jai),
  x86-lower-amx-type (full port since the second round, below).
- Passes that are provably no-ops on x86-64 and without a target, registered with the reason in a comment:
  loop-data-prefetch (TTI cache line size and prefetch distance 0; ported for the cl::opts that set them),
  loop-idiom-vectorize (needs scalable vectors), complex-deinterleaving
  (X86TargetLowering doesn't support it), x86-lower-amx-intrinsics (-enable-x86-scalar-amx off), rewrite-symbols
  (no -rewrite-map-file), static-data-annotator (loud with a profile summary). x86-winehstate was a guard here; it is
  a full port since the second round (below).
- X86PassRegistry.def names fail as "unknown pass name" without an x86 triple, like LLVM (no TargetMachine).

**Landed by other agents while this ran:** print<stack-lifetime><may|must> (extras_b; my copy was dropped),
replace-with-veclib (jai_tails/L1.vectorize.loop; mine was dropped in the rebase), the utility and analysis-misc
units, ctx-instr-gen/lower and noinline-nonprevailing (pgo).

**Address order (fails loudly, NOTES "Heap/pointer address order"):** print<domfrontier> prints a
`std::map<BasicBlock *, ...>`: more than one entry fails unless `-domfrontier-guess-address-order` (function block
order; the frontier sets themselves are SetVectors and verified against LLVM). flatten-cfg iterates a
`SmallPtrSet<BasicBlock *, 16>` of predecessors: beyond 16 only an ambiguous LastCondBlock fails.
sjlj-eh-prepare demotes landing-pad phis from a `SmallPtrSet<PHINode *, 8>`: more than 8 fail. print<inline-cost>
prints a simplified constant with a fresh TypePrinting: an unnamed struct type prints as `%"type 0x<addr>"`, fails.

**Excluded (not portable or not x86):** MIR (mir-debugify, mir-check-debugify, mir-strip-debug, reg-usage,
print<reg-usage>, machine-function-info, free-machine-function, bb-sections-profile-reader); non-x86 targets
(dxil-*, wasm-eh-prepare, kernel-info, hipstdpar-select-accelerator-code); output contains heap addresses or
spawns a viewer (print-callgraph `<<0x...>>`, dot-callgraph, view-callgraph, print-lcg-dot, dot-cfg*, view-cfg*,
dot-dom*, view-dom*, dot-post-dom*, view-post-dom*, dot-ddg, print<ddg> "Node Address:0x..."); bitcode
(embed-bitcode, fatlto-pre-link which runs it, function-import which reads a summary file); inliner-ml-advisor-release
(not built into this LLVM).

**Owned by other agents (not touched):** lower-matrix-intrinsics, strip-debug-declare, strip-nonlinetable-debuginfo,
func-properties(-stats), stack-safety(-local), print<alias-sets>, ctx-prof-*, regions / verify<regions>,
sandbox-vectorizer, memprof-context-disambiguation, instrumentor, debug-ata / print<debug-ata>, bare
print<stack-lifetime> (LLVM defaults it to <may>; extras_b only registered the parametrized names).

**Ported in the second round (/root/jai_registry_gap2, 2026-12):**
- llc's IR pipeline runs the ports instead of the fail-loudly guards: dwarf-eh-prepare (DwarfEHPrepareLegacyPass:
  the dominator tree only at -O1+), gc-lowering + shadow-stack-gc-lowering (FPPassManager::doInitialization runs
  every function pass's doInitialization first: codegen_pipeline.jai cg_do_initialization), inline-asm-prepare,
  safe-stack, stack-protector, x86-lower-amx-type. `::isel-ir` unchanged (723/723).
- declare-runtime-libcalls (DeclareRuntimeLibcalls.cpp + RuntimeLibcalls.cpp; the TableGen'd x86 libcall sets come
  from gen/gen_runtime_libcalls.py, which reads RuntimeLibcalls.td).
- select-optimize (SelectOptimize.cpp, pass_select_optimize.jai): needs a TargetMachine and a cached
  require<profile-summary> like LLVM ("LLVM ERROR: this pass requires the profile-summary module analysis..."). The
  scheduling-model numbers (MispredictPenalty, MicroOpBufferSize = isOutOfOrder) are in gen_x86_sched.jai. Remarks
  are emitted (see Optimization remarks). Not in llc's pipeline (-disable-select-optimize defaults to true).
- typepromotion (TypePromotion.cpp): on x86 it does real work for zext(phi) in loops and for icmps of illegal
  widths (i3, i12, i24, i33...). InstsToRemove is a SmallPtrSet erased in pointer order; the order cannot show.
  Type::getScalarSizeInBits is 0 for pointers (not the DataLayout size).
- global-merge-func (GlobalMergeFunctions.cpp + the StableFunctionMap.cpp parts): opt has no module summary and no
  codegen data, so only the local merger runs. Each function of a profitable hash group becomes a thunk calling its
  own `<name>.Tgm` copy. The parameter order depends on the DenseMap<pair<unsigned,unsigned>> bucket order of the
  root function's IndexOperandHashMap after removeIdenticalIndexPair's erasures: emulated exactly (linear probing,
  combineHashValue, growth at 3/4, Knuth's algorithm R on erase). Function::Create without a module gives the copy
  address space 0; blockaddresses of the moved blocks follow them (a new constant here, the same one in LLVM, so
  the thunk's parameters are remapped).
- interleaved-load-combine (InterleavedLoadCombinePass.cpp; max factor 4 on x86): Polynomial/VectorInfo with
  LLVM's quirks (a load whose pointer is not a GEP/bitcast leaves its polynomial undefined, so it never combines).
- x86-lower-amx-type (X86LowerAMXType.cpp; opt and llc): uses loops that rewrite a use while walking the use list
  end after the first rewritten use, exactly like LLVM's range-for (the use moves to the new value's list); keep
  reading u_next after the body. X86VolatileTileData runs at codegen opt level 0 (opt's default). LLVM 23.1.5
  crashes on lat-combine-amx-bitcast.ll at -codegen-opt-level=0, so that test has no O0 line.
- x86-winehstate (X86WinEHState.cpp + the WinEHPrepare.cpp state numbering: calculateWinCXXEHStateNumbers,
  calculateSEHStateNumbers, calculateStateNumbersForInvokes; only EHPadStateMap / FuncletBaseStateMap /
  InvokeStateMap are kept, the eh-asynch block states only feed the MachineFunction). A module that already has a
  type named EHRegistrationNode / CXXExceptionRegistration / SEHExceptionRegistration fails loudly (LLVM would
  rename the new one).
- gen_intrinsics.py: EXTRA_DECLS for the intrinsics these passes create (seh.lsda/ehregnode/ehguard, AMX tile
  load/store/zero).

**Sweeps, second round (whole corpus, ~10970 files; 0 differs, 0 bad-ir for every line):**
`require<profile-summary>,function(select-optimize)` -mtriple=x86_64 (also with -disable-loop-level-heuristics, and
--with-test-flags over the X86 Transforms tests: only `-code-model=` is unsupported); `typepromotion,verify` for
x86_64 and i686 (and --with-test-flags); global-merge-func (also -global-merging-skip-no-params=false);
interleaved-load-combine -mattr=+avx2; x86-lower-amx-type; x86-winehstate for i686- and x86_64-pc-windows-msvc:
9 loud, all where LLVM reaches llvm_unreachable (a funclet personality other than __CxxFrameHandler3 /
_except_handler3/4 such as __C_specific_handler or CoreCLR, and landingpads in a function with a funclet
personality). One loud kind left for select-optimize: `x86 TTI: getValueType of type kind BYTE` (the cost model).
Registry re-scan after this round: 49 of 443 names LLVM accepts on a trivial x86-64 module are still unknown here,
all of them in the "Excluded" / "Owned by other agents" lists above.

- x86-lower-amx-intrinsics (X86LowerAMXIntrinsics.cpp; opt and llc): only with -enable-x86-scalar-amx on optnone
  functions or at codegen opt level None. LLVM keeps its DominatorTree / LoopInfo up to date for the new loops and
  preserves them; here they are dropped and recomputed (same IR; only a later pass's analysis order could differ).
  Sweep with -enable-x86-scalar-amx=true: 0 differs.

**Still to port:** nothing of the original list.

**Sweeps (whole corpus, 10923 files unless noted; 0 differs unless noted):** print, function(print),
function(loop(print)), print<cfg-sccs>: 1 differs each, `DebugInfo/Generic/assignment-tracking/parse-and-verify/
verify.ll`, the verifier's message for an invalid #dbg_assign (also with no-op-module: not these printers);
strip-gc-relocates; flatten-cfg (also debugify,flatten-cfg and the 4 perf programs); assume-builder and
assume-builder+assume-simplify with --enable-knowledge-retention; function-simplification<O2> (0 differs, 62 loud:
SROA dbg_assign, 3 Panics in the Attributor tests and an LVI assertion on SROA/select-load.ll that are not this
pipeline's own code); dwarf-eh-prepare with -mtriple (and -codegen-opt-level=2); lower-emutls; print<inline-cost>
(1 differs: LoopVectorize/X86/int128_no_gather.ll, LLVM's '+mpx' feature warning that our subtarget creation doesn't
print); print<module-debuginfo> (7 differs fixed: M.debug_compile_units() skips NoDebug CUs), print<uniformity> (int128_no_gather.ll again), x86-partial-reduction, the no-op group, gc / sjlj.
## SandboxVectorizer (L1.extra.sandbox-vectorizer 48/48; /root/jai_extras_d framework, /root/jai_sandbox the rest)

- Files: sandbox_vectorizer.jai (pass manager, regions + ScoreBoard, seed collection, transactions),
  sandbox_ir.jai (Tracker, callbacks, the IR edits and create() functions), sandbox_sched.jai (Interval,
  DependencyGraph, Scheduler), sandbox_passes.jai (Legality, InstrMaps, BottomUpVec, LoadStoreVec, PackReuse).
  Design: DESIGN.md "SandboxVectorizer"; LLVM facts: knowledge/llvm/vectorizers.md "SandboxVectorizer".
- Everything that lives for one pass run is in `temp`, and global `[..]` arrays that are reused across runs must
  drop their old buffer (`sbv_temp_array`), not just set `count = 0`: temporary storage is reset between function
  pass runs and a stale buffer with capacity is silently written into (heap corruption in the next function).
  The Tracker's arrays are on the heap (a pipeline without accept/revert keeps changes across functions).
- Loud on purpose (all address-order or LLVM-UB cases, each checked to really matter):
  - bottom-up-vec's dead-instruction erasure across blocks: dry-runs every block order (up to 5 blocks) and fails
    only when they differ; LLVM's own output is nondeterministic there (15 corpus files, e.g. cs-cs-aliasing.ll).
  - load-store-vec's >8 dead pointers (SmallPtrSet in address order): fails only when some order could erase more
    than the initially dead ones.
  - pack-reuse groups that share instructions (DenseMap group order).
  - the seed collector's pointer-keyed SeedLookupMap after seeds were freed (accept) and a newer instruction of the
    same kind is erased (sandbox_vectorizer.jai header): `maybe_extra` per bundle, loud only when allUsed /
    getNumUnusedBits could change.
  - a moved instruction still in the ready list (never seen), load-store-vec on load seeds (LLVM casts to StoreInst;
    877 files with `-sbvec-collect-seeds=stores,loads` + load-store-vec, where LLVM also crashes on 292),
    bottom-up-vec without Aux, tr-revert without tr-save, mixed-type constant vectors LLVM cannot build.
- The DAG's create / erase / set-use callbacks are ported but cannot change the output: both passes emit only after
  their last scheduling query. Only the move callback (SchedBundle::cluster) feeds back into scheduling.
- Sweeps (`--with-test-flags`, 10925 files, 0 differs and 0 bad-ir in all): default pipeline 13682 identical / 73
  loud (15 of them sandbox: the nondeterministic block order; the rest are test flags of other passes);
  `-sbvec-vec-reg-bits=1024 -sbvec-allow-non-pow2` with `seed-collection<tr-save,bottom-up-vec,tr-accept>` 13678,
  `...,tr-revert>` 13682, `...,pack-reuse,tr-accept>` 13678; `seed-collection(enable-diff-types)<load-store-vec>`
  13674 (58 loud, none from this pass once the >8-candidates check was made exact); `-mattr=+avx2` default pipeline 12784; `regions-from-bbs<tr-save,pack-reuse,tr-accept-or-revert>`
  13702 (32 loud on scalable vectors before getNumLanes/getElementType took the release-build
  path for them, now identical); `-sbvec-collect-seeds=stores,loads ... seed-collection<tr-save,bottom-up-vec,tr-accept-or-revert>`
  13364 (94 loud: 33 the
  nondeterministic block order, 8 an over-strict int64->int cast in getPointerDiffInBytes, now identical; with
  load-store-vec added instead, 877 files fail loudly on load seeds, see above).
- Compile time: the pass is noise next to parsing/printing on sqlite3.ll and lua.ll (no perf benchmark times it).

## ThinLTO summaries (L2.thinlto; /root/jai_thinlto, 2026-12)

What opt can do with summaries is small (knowledge/llvm/module-summary.md): it skips `^N = ...` entries when it parses
(summary_parser.jai: skipModuleSummaryEntry, flags, blockcount, and LLVM's quirk that IgnoreColonInIdentifiers stays
on afterwards); with `-disable-upgrade-debug-info` it parses them into an index it then drops (summary_parser.jai
ports all of LLParser's summary parsing, forward references and validateEndOfIndex; only the errors are observable,
and they are printed in LLVM's SMDiagnostic format with source line and caret, so hand-written `@error` tests in
tests/analysis/summary-index/ compare them); and `opt -module-summary -S` prints ModuleSummaryAnalysis' index after the module
(module_summary_analysis.jai builds it, summary_printer.jai is AssemblyWriter::printModuleSummaryIndex). Every
summary *file* option (`-summary-file`, `-*-read-summary`, `-memprof-import-summary`) reads bitcode (WPD/LTT fall
back to YAML, which jai reads), so FunctionImport, the ThinLTO import paths of WPD / LowerTypeTests and
MemProfContextDisambiguation's `-memprof-import-summary` stay unported; a bitcode file given to the YAML readers
fails loudly. What *is* reproducible is what LLVM does with a file that is not bitcode: `function-import`
(pass_function_import.jai) reports "Error loading file 'X': <BitcodeReader's header error>" and changes nothing, and
without -summary-file is a report_fatal_error; MemProfContextDisambiguation reports "Error parsing file ..." and runs
without the summary (tests/pass/function-import, tests/pass/memprof-import-summary).

- Tests: `import-llvm` turns `opt -module-summary %s -o %t.bc` into `@opt: -module-summary` (harness change in this
  unit) and accepts a glob (`'Assembler/thinlto-*.ll'`). Imported: Assembler/thinlto-* (7), Bitcode/thinlto-* (23),
  ThinLTO/X86 (94), Transforms/FunctionImport (11): 270 checks; plus 15 hand-written files in
  tests/analysis/summary-index (parse with an index: 5 accept, 10 errors; 20 checks). All pass.
- Also imported for this unit: LTO/X86, LTO/Resolution/X86, tools/gold/X86 (their `-module-summary` lines, 51
  files) and a re-import of Transforms/LowerTypeTests + WholeProgramDevirt (with `--remarks`, as before), whose
  `-*-write-summary=%t` lines are now `@opt-files` lines: summary_yaml_writer.jai ports yaml::Output (state stack,
  newLineCheck, padded keys, flow sequences wrapping at column 70, needsQuotes) and the output side of
  ModuleSummaryIndexYAML.h. Writing found two reader bugs: the YAML reader dropped NotEligibleToImport / Local /
  CanAutoHide / ImportType / NoRenameOnPromotion and the CFI GUIDs, and TypeTestResolution defaulted to Unsat
  (LLVM: Unknown).
- Parser debts: `parseOptionalRefs` sorts with std::sort (introsort); lists of more than 16 refs with mixed
  readonly/writeonly order fail loudly instead of reproducing libstdc++'s order (only the ref order is affected,
  which opt never prints). The general parser's errors are not in LLVM's format; the summary ones are.
- The index is the YAML readers' `Summary_Index` (module_summary.jai), extended with everything the printer needs
  (GVFlags, function / variable / alias fields, ref access bits, calls with hotness, MemProf allocs / callsites,
  param accesses, typeidCompatibleVTable map, stack ids, flags, block count). `Gv_Info.name` / `has_name` stand for
  ValueInfo's GlobalValue (HaveGVs) and its name.
- Verification beyond the tests: `sweep --passes=verify --extra=-module-summary` over all 11.3k imported / e2e /
  function / lto files: identical except 3 that fail loudly (ifunc refs: no GUID, LLVM reads an empty optional;
  unnamed functions: an assertion). A raw (uncanonicalized) diff of `opt -S` output over the same files is empty: the
  canonicalization (`llvm-as | llvm-dis`) rewrites parts of the summary, so it alone would hide printer bugs.
- Module asm: CollectAsmSymbols (MC parser + RecordStreamer) is approximated by a text scan (labels, .globl/.global/
  .weak, .symver with flushSymverDirectives' binding rules); `.set`/`.equ`/`.comm`/... and `sym = expr` fail loudly.
- Later checks (/root/jai_thinlto_r): `-module-summary -S` raw output on all 206 `Inputs/*.ll` of ThinLTO/X86,
  Transforms/FunctionImport, LTO/X86, LTO/Resolution/X86, tools/gold/X86 and Bitcode/thinlto*: 204 identical, 2
  rejected by LLVM too (the `%p/Inputs` RUN lines the importer skips). `-thinlto-bc -thinlto-split-lto-unit -S` over
  ThinLTO/X86 + LTO/X86 found three parser upgrades jai lacked (LLParser::validateEndOfModule): UpgradeCFIFunctionsMetadata
  (GUID operand), UpgradeSectionAttributes (`__DATA, __objc_catlist`), and `[0 x T] []` being poison; plus
  UpgradeNVVMAnnotations (only the "kernel" key; other upgraded keys fail loudly), which fixed
  PhaseOrdering/openmp-opt-module.ll. `require<module-summary>` builds the index only when `-module-summary-dot-file`
  is given (otherwise nothing depends on it, and without AssignGUID it would read empty GUIDs).
- Summary sweeps after optimization pipelines (whole corpus, canonicalized): `thinlto-pre-link<O2>`, `thinlto<O2>`,
  `lto-pre-link<O2>` and `canonicalize-aliases,name-anon-globals`, each with `-module-summary`: 0 differs (11.9k files
  each; the only loud one is ScalarEvolution/avoid-assume-hang.ll's CPU limit). `verify -module-summary
  --with-test-flags`: 14873 identical, 0 differs, 13 loud (unsupported options of other passes). They found two
  non-summary bugs, fixed with tests: a function deleted by the inliner left `ptr poison` in a DITemplateValueParameter
  (LLVM: distinct, `value: null`; tests/pass/thinlto-pre-link) and a cast panic in getAvailableLoadStore's memset
  size check (tests/pass/instcombine/memset-load-offset-overflow.ll).
- `-thinlto-bc` with `-S` only adds the EnableSplitLTOUnit module flag (optdriver.cpp); `-unified-lto` fails loudly
  (it changes PipelineTuningOptions).

## Loose ends from the O2/LTO sweeps (/root/jai_loose_ends, 2026-12-09)

- **avoid-assume-hang.ll** (3125 assumes about one value in one loop body; knowledge/llvm/compile-time.md): LLVM
  itself is quadratic there, 19.5 s CPU for `-O2`. The call counts of the SCEV part match LLVM's exactly (callgrind on
  both with 625 assumes: 590,000 isImpliedCond, 397,502 getMinusSCEV), so what was left was constant factors:
  isValidAssumeForContext now counts the instructions up to the assume first (the 15-instruction scan is false
  whenever there are 15 or more, so mayThrow/willReturn are only asked for nearby assumes), isImpliedCondICmps has an
  exact fast path for `X ==/!= C1` vs `X ==/!= C2` with scalar constants of 2..64 bits (computeConstantRange of a
  ConstantInt is its single element), and isEphemeralValueOf uses a Small_Vec instead of a temp table per call (the
  tables were ~60 s of page-fault system time). Before / after, CPU user+sys: x64 build 270 s / 207 s, optimized
  build 62 s / 28 s (LLVM 19.5 s); output identical. The x64 build stays over the sweeps' 60 s limit: it is ~10x
  slower than the optimized build on this APInt/ConstantRange/SCEV-heavy work (getMinusSCEV ~37K instructions per call
  in x64 vs ~2.8K in LLVM). Peak temp storage is still ~2 GB (instcombine, indvars) on this file.
- **ArgumentPromotion's DeadArgs** (FunctionSpecialization/bug55000 under lto<O2>: "Referring to an instruction in
  another function"): the dead call arguments include constants and arguments; recursively_delete_trivially_dead_
  instructions read `inst()` of a `ptr null`, whose row number is an index into another table, and erased the
  module's first instruction. It now skips non-instructions (dyn_cast_or_null<Instruction>). `inst(v)` on a
  non-instruction silently aliases another row; worth a debug-build kind check some day.
- **Index widths above 64 bits**: the inliner's escaped-locals walk, assignment tracking's getAssignmentInfo and SROA's
  getPointerOffsetFrom (debug-record migration) use the APInt stripAndAccumulateConstantOffsets
  (value_tracking2.jai) / value_pointer_offset_from; `sv_strip_and_accumulate` wraps the APInt version too (aliases,
  wider GEP indices). SROA's own slice offsets are still u64 (`sv_gep_accumulate` fails loudly above 64 bits).
- **-enable-knowledge-retention**: every pass honours it now (salvageKnowledge's only callers are DCE, DSE, EarlyCSE,
  GVN, LICM, NewGVN, the inliner and X86LowerAMXType; GVN's salvageAndRemoveInstruction was missing), and the default
  pipelines add assume-simplify after early-cse<memssa>.
- **Options**: `-code-model` (tti_x86.jai x86_code_model: rel lookup tables, isLegalAddressingMode,
  classifyLocal/GlobalReference with TargetMachine::isLargeGlobalValue and getKindForGlobal's ReadOnlyWithRel),
  `-enable-unsafe-globalsmodref-alias-results`, `-dom-tree-reachability-max-bbs-to-explore`; `-pgo-kind=pgo-instr-use-
  pipeline` in the post-link pipelines (thinlto/lto: pgo-force-function-attrs, pgo-memop-opt, TailCallElim's entry
  count update; the pre-link and O0 pipelines still fail loudly: no indexed profile reader).
- Sweeps (`--with-test-flags`; loud = failed, silent differs 0 before and after; "before" = origin/main's binary on
  every file that failed in either sweep): `-O2` 22 -> 3 loud, `lto<O2>` 32 -> 3 loud. Left in both: avoid-assume-
  hang (timeout), ConstraintElimination/reproducer-remarks.ll (-constraint-elimination-dump-reproducers: needs a
  second Module printed into a remark), LoopVectorize/outer_loop_scalable.ll (scalable VPlan-native path).
  `debugify,instcombine` 1 -> 0 loud: -constraint-elimination-dump-reproducers is accepted and fails only when
  constraint-elimination runs with its remark enabled (without the remark the reproducer module is invisible).
- **WholeProgramDevirt with a ptrauth bundle**: CallBase::removeOperandBundle makes a new call (named after the old
  one while it still has the name, so uniqued; only the debug location of the metadata), the old one is erased at the
  end of the pass (CallsWithPtrAuthBundleRemoved).

## Remaining work by size (port-progress audit, 2026-12-03; /root/jai_audit)

`scripts/port-progress.py --impl jai` after the audit: passes 85.5% (300703 of 351553 LLVM lines), ir-core 57.0%
(44153 of 77454); before it: 83.5% / 55.0%. The fractions are in `port-progress.txt` (lines marked "audit 2026-12"
were checked against `scripts/port-audit.py` and the source; "manual" means the heuristic misses renamed ports).
The 25 in-scope LLVM files with the most unported lines (lines x (1 - fraction)); "tests" says whether the corpus
exercises the missing part (counts are files whose `@opt`/`@analysis` line runs the pass, and how many jai passes):

| Unported | File (size, fraction) | Tests |
| ---: | --- | --- |
| 4125 | IPO/MemProfContextDisambiguation.cpp (4167, 0.01) | done since (0.7, /root/jai_instr_rest_r): 5 imported + 25 tests/pass files pass; the rest is the ThinLTO index path |
| 3860 | IR/Core.cpp (3860, 0) | none: the C API, no tool path reaches it |
| 2985 | IR/AutoUpgrade.cpp (5970, 0.50) | none: the missing part is NVVM/AArch64/ARM/AMDGCN upgrades; no corpus file uses those intrinsics |
| 2456 | AsmParser/LLParser.cpp (8770, 0.72) | summary entries are skipped like opt does (L2.thinlto); building the index is reachable only through `opt -disable-upgrade-debug-info` (index discarded) |
| 2126 | Vectorize/SLPVectorizer.cpp (26574, 0.92) | 653 files, all pass; missing strided loads / struct scalars are not reached on x86 |
| 2049 | IPO/AttributorAttributes.cpp (10247, 0.80) | 187 files, 183 pass (fails: ArgumentPromotion/byval, 2009-09-24-byval-ptr, cb_range_enabled, cb_liveness_enabled; the cb_* two since ported by jai_misc_tail) |
| 1893 | Support/APFloat.cpp (4206, 0.55) | indirect only; 48 files with half/bfloat/fp128/x86_fp80 hex constants all pass; FP8/FP6/FP4 formats untested |
| 1701 | IPO/Instrumentor.cpp (1701, 0) | done since (0.95, /root/jai_instr_rest_r): all 26 Instrumentation/Instrumentor files pass |
| 1582 | IPO/FunctionImport.cpp (1582, 0) | none: `-summary-file` is read as bitcode only (L2.thinlto notes) |
| 1539 | Vectorize/VPlanTransforms.cpp (5497, 0.72) | 476 loop-vectorize files, all pass; the rest is EVL / partial reductions / non-x86 paths |
| 1248 | IR/DebugInfo.cpp (1920, 0.35) | strip-nonlinetable-debuginfo: 5 files, 0 pass (since ported by jai_misc_tail: 5/5, fraction 0.47); the C API part (~200 lines) none |
| 1169 | IR/LegacyPassManager.cpp (1169, 0) | none (legacy PM is not used by opt -passes) |
| 1102 | Support/APInt.cpp (2203, 0.50) | indirect (every arithmetic fold); missing parts are unused API (string conversion variants, rarely used ops) |
| 1076 | IR/Attributes.cpp (2153, 0.50) | indirect (all roundtrip tests); missing parts mostly C++ API / AttributeMask plumbing |
| 1073 | IR/Constants.cpp (2823, 0.62) | indirect (all tests) |
| 1067 | IR/Instructions.cpp (3557, 0.70) | indirect (all tests); missing parts are C++ allocation/clone plumbing |
| 1035 | Vectorize/VPlanRecipes.cpp (4140, 0.75) | 476 loop-vectorize files, all pass; the rest is EVL / scalable / non-x86 recipes |
| 1016 | Analysis/DXILResource.cpp (1016, 0) | none (DirectX only) |
| 980 | Utils/CodeLayout.cpp (980, 0) | none in the middle end (ext-TSP block layout is used by MachineBlockPlacement) |
| 935 | Analysis/ModuleSummaryAnalysis.cpp (935, 0) | done since (0.9, /root/jai_thinlto): `opt -module-summary -S`, 129 imported @opt lines (L2.thinlto) |
| 902 | Vectorize/LoopIdiomVectorize.cpp (902, 0) | 1 file (registry-gaps target-no-ops.ll, passes: a no-op on x86) |
| 879 | IR/AsmWriter.cpp (4394, 0.80) | done since (0.97, /root/jai_thinlto): summary printing, `opt -module-summary -S` (L2.thinlto) |
| 866 | IR/DebugInfoMetadata.cpp (2165, 0.60) | indirect (565 files with DI metadata, 563 roundtrip); missing parts are C++ uniquing plumbing and small DIExpression queries |
| 834 | IR/DIBuilder.cpp (1112, 0.25) | debugify (27 files, all pass) and coroutine frame debug info use the ported builders; the rest is unused by passes |
| 794 | Analysis/ValueTracking.cpp (7938, 0.90) | indirect (InstCombine/InstSimplify suites) |

Next in line: IR/IRBuilder.cpp (786), IR/Metadata.cpp (780), Utils/LowerMemIntrinsics.cpp (742: only
unknown-size memcpy/memset loops and memset.pattern; the 10 pre-isel-intrinsic-lowering files pass), IPO/ExpandVariadics.cpp
(700: no x86 VariadicABIInfo; no tests), LoopVectorize.cpp (675), IR/DataLayout.cpp (606).
The largest real remaining pass work with tests is therefore (MemProfContextDisambiguation and Instrumentor are done
since) strip-nonlinetable-debuginfo and the four Attributor failures; most of the rest is target- or API-specific code
that no x86 opt test reaches.

## Fail-loudly inventory (/root/jai_loud_audit, 2026-12-09)

`tools/loud_inventory.py` lists every place where jai fails loudly because something is not supported / ported /
implemented or depends on address order: the `fatal(...)` calls whose message says so plus the calls of the per-pass
wrappers (`pb_unsupported`, `vp_unported`, `slp_fail`, `x86_np`, `ae_fail`). Of the 1668 `fatal` call sites in src/,
492 are such sites; the rest are LLVM's own diagnostics (option parsing, verifier, invalid IR) and internal asserts.
Classes: **a** not reachable by realistic x86-64 IR (`a-target`: other targets, scalable vectors / VP / EVL, GPU address
spaces, bitcode; `a-flag`: only with a non-default option, a printer or debug output, stdin/stdout, a profile format we
cannot read; `a-llvm`: LLVM reports the same error itself, or an internal assert), **b** heap / pointer address order
(keep loud, see "Heap/pointer address order"), **c** reachable by realistic x86 IR (`c-M` medium, `c-L` low likelihood;
a judgement, recorded as message substrings in the tool's `OV` table: rerun it after porting something).

| Area | sites | a-target | a-flag | a-llvm | b | c-M | c-L |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| driver, options, pipelines, remarks | 69 | 7 | 53 | 1 | 4 | 0 | 4 |
| IR core, analyses, utilities | 47 | 8 | 5 | 7 | 8 | 1 | 18 |
| LoopVectorize | 40 | 20 | 2 | 3 | 0 | 0 | 15 |
| scalar / vector function passes | 39 | 6 | 6 | 4 | 12 | 4 | 7 |
| IPO / inliner / cloning | 32 | 3 | 3 | 1 | 3 | 1 | 21 |
| llc IR passes (CGP, AtomicExpand, ...) | 31 | 10 | 3 | 1 | 3 | 1 | 13 |
| profiling / PGO / memprof | 31 | 5 | 21 | 3 | 1 | 0 | 1 |
| loop passes / SCEVExpander / LSR | 30 | 8 | 3 | 3 | 4 | 8 | 4 |
| SLPVectorizer | 30 | 12 | 1 | 1 | 3 | 0 | 13 |
| sanitizers | 28 | 12 | 2 | 12 | 0 | 0 | 2 |
| Attributor | 19 | 5 | 4 | 0 | 2 | 0 | 8 |
| InstCombine / InstSimplify | 19 | 4 | 0 | 2 | 1 | 5 | 7 |
| GC statepoints / ObjC ARC / OpenMP | 18 | 2 | 1 | 7 | 3 | 0 | 5 |
| LTO / CFI / WPD / summaries | 17 | 12 | 3 | 0 | 1 | 0 | 1 |
| X86 TTI cost model | 11 | 6 | 0 | 0 | 0 | 0 | 5 |
| debug info utilities | 10 | 2 | 0 | 0 | 1 | 2 | 5 |
| coroutines | 9 | 2 | 0 | 1 | 2 | 1 | 3 |
| SROA / mem2reg / assignment tracking | 8 | 2 | 0 | 0 | 0 | 5 | 1 |
| SandboxVectorizer | 4 | 0 | 0 | 0 | 0 | 0 | 4 |
| **total** | **492** | **126** | **107** | **46** | **48** | **28** | **137** |

So a 279 (126 + 107 + 46), b 48, c 165 (28 + 137).

**How likely c really is, measured.** Every .c/.cpp of llvm-test-suite compiled by clang to pre-optimization IR
(`clang -O2 -Xclang -disable-llvm-passes`, x86_64-linux; 3665 TUs plain, the same with `-g`, and 3646 with
"distribution" flags `-g -fstack-protector-strong -D_FORTIFY_SOURCE=2 -march=x86-64-v3 -fPIC`), then jai `opt -O2`,
`-O3`, `-passes=lto-pre-link<O2>`, `llc -O2 -stop-before=x86-isel` on LLVM's `opt -O2` output, and `-passes=lto<O2>` on
145 MultiSource programs linked after `lto-pre-link<O2>` (`tools/testsuite_loud.py` for the single-TU modes; for LTO each TU went through LLVM's `lto-pre-link<O2>` and `llvm-link` per program by hand).
Before this audit `llc` failed loudly on 99 (plain), 98 (`-g`) and 7 (distribution flags) TUs and crashed on 15
(`-g`), `opt -O2` / `-O3` / `lto-pre-link` failed loudly on 20 TUs each and `-O3` crashed on 3. The loud failures came
from five sites (intrinsic attribute table, isSafeToSpeculativelyExecute of a load, CodeGenPrepare inline asm and
fortified calls, StackProtector's tail-call return check), all ported now (below), plus one class-b site. After: the
only loud failure left is `inline: more than 16 inlined landing pads` (SingleSource/UnitTests/Vectorizer/early-exit.cpp,
class b); the `-O3` crashes were ArgumentPromotion's dead-argument deletion (fixed meanwhile by /root/jai_loose_ends);
every formerly failing TU now gives output identical to LLVM's (`llc` IR before isel, `opt -O2`). So the c-M / c-L sites below were not reached by any of
these ~25000 compilations of real code; c-M marks the ones a different code base could plausibly reach (mostly `-g`
record placement at block ends, C++ EH edge splitting, MemorySSA edge splitting in unswitch).

Ported in this audit (tests in tests/pass/{codegenprepare,atomic-expand,sroa,stack-protector,pipeline}/):
- Intrinsic attributes for all 2219 intrinsics of Intrinsics.td + IntrinsicsX86.td: `gen/gen_intrinsics.py` now also
  synthesizes a declaration per intrinsic from its IIT descriptors (`gen/gen_intrinsic_decls.py`, overloaded ones with
  candidate types i32/float/ptr/<4 x i32>/<4 x float>) and reads the oracle's attributes, so the table no longer stops
  at the 1326 the corpus declares (`llvm.eh.sjlj.setjmp` for `__builtin_setjmp`, `llvm.set.rounding`, most x86 builtins).
  Attributes depend on the intrinsic ID and arity only; the corpus declarations stay first and the script still warns
  when overloads disagree.
- `isSafeToSpeculativelyExecute` without a context handles loads (CodeGenPrepare's sinkSelectOperand; 70 programs).
- CodeGenPrepare: `optimizeInlineAsmInst` / `IsOperandAMemoryOperand` with InlineAsm::ParseConstraints,
  TargetLowering::ParseConstraints / ComputeConstraintToUse and X86 getConstraintType (cgp_ext.jai; still loud:
  multiple alternatives `|`, tied vector operands of different types); fortified `__*_chk` lowering
  (FortifiedLibCallSimplifier with OnlyLowerUnknownSize, run on a scratch InstCombine builder state).
- CodeGenPrepare crash: the instructions TypePromotionTransaction removed are deleted at the end of each iteration
  in LLVM, which turns debug records still pointing at them into poison; jai kept them and crashed in placeDbgValues.
- AtomicExpand: X86 `llvm.x86.atomic.{add,sub,or,and,xor}.cc` (getCmpArithCC: a C++ refcount release
  `fetch_sub(1) == 1`) and `llvm.x86.atomic.bt{s,r,c}[.rm]` (FindSingleBitChange / shouldExpandLogicAtomicRMWInIR).
- SROA's load speculation through selects / phis uses the full Loads.cpp port (`ld_is_safe_to_load_unconditionally`)
  instead of a private subset with ten loud sites (call results, !dereferenceable, !align, assumes, ...).
- StackProtector: `returnTypeIsEligibleForTailCall` for any returned value (slotOnlyDiscardsData / getNoopInput /
  firstRealType; -fstack-protector-strong builds of sqlite3, SPASS, spectral-norm, ...).

Sweeps after the ports (whole files, `--with-test-flags` for the target passes): `sroa` 12022/12022 identical (and the
4 tests/perf/compile programs); `require<profile-summary>,function(codegenprepare)` 6320 of 6334 identical, 0 differs,
14 loud (`llvm.objectsize` / `llvm.is.constant should have been lowered already`: LLVM's llvm_unreachable, reached only
when CodeGenPrepare runs on IR that skipped PreISelIntrinsicLowering); `require<libcall-lowering-info>,atomic-expand`
and `...,stack-protector` 6337/6337 identical each.

### The 28 c-M sites, second round (/root/jai_loud_audit2, 2026-12-10)

Each site was read against the LLVM source. Ported (each with a test that LLVM's opt reaches; all 6 failed loudly
before): CodeGenPrepare `splitMergedValStore` (tests/pass/codegenprepare/split-merged-val-store.ll),
tryEnforceAlignment's `MaxTLSAlign` cap for thread-local globals (InferAlignment / InstCombine;
tests/pass/infer-alignment/), `isKillLocation` of a record without location operands (an empty `!DIArgList()`;
tests/pass/sroa/empty-arglist-record.ll), LoopRotate remapping a `metadata <local>` call operand
(tests/pass/loop-rotate/), LoopSimplify's foldBranchToCommonDest copying the branch's `!annotation` onto `.not` /
`or.cond` (tests/pass/loop-simplify/), LSR splitting a landing pad's predecessors (tests/pass/loop-reduce/; uses
/root/jai_testsuite's SplitLandingPadPredecessors with a DomTreeUpdater, which also covers bb_utils.jai:196). Ported
without a reachable trigger: getInsertionPointAfterDef of an invoke in InstCombine's freelyInvert (an invoke is never
free to invert), coroutine salvageDebugInfo leaving a `#dbg_declare` in place when the storage has no insertion point
(LLVM's nullopt), JumpThreading's SplitEdge through splitBlockBefore (`split_block_before`, see below); the dead
`generic` helper in combineMetadataForCSE was removed (every kind was already merged).

Not reachable, now `internal:` asserts (out of the inventory), with the reason in the message:
- InstCombine sinking (ic_core): tryToSinkInstruction rejects terminators and catchswitch destination blocks, so the
  insertion point and the moved instruction's successor always exist. Reassociate only moves binary operators and
  negations. rewriteDebugUsers: every replaceAllDbgUsesWith caller's DomPoint is a cast, phi, alloca or widened use.
- JumpThreading: a branch created at a terminator's iterator adopts its records before the terminator is erased; in
  duplicateCondBranchOnPHIIntoPred the cloned conditional branch (simplifyInstruction never folds a terminator) adopts
  whatever collected on OldPredBranch. Its SplitEdge goes to splitBlockBefore only when BB has a single predecessor,
  which processBranchOnXOR (it rewrites the xor instead) and threadGuard (two predecessors) never pass.
- Loop deletion, SimpleLoopUnswitch with MemorySSA: SplitEdge(preheader, header) / (latch, header) where the header
  of a loop with a preheader has at least two predecessors and the preheader one successor: always SplitBlock.
- LoopSimplify: foldBranchToCommonDest runs only after every other instruction of the exiting block was hoisted.
- IPO nocall type replacement: definitions carry distinct DISubprograms (verifier). strip-debug-declare: the parser
  upgrades every llvm.dbg.declare call and an intrinsic's address cannot be taken. SCEVExpander at end(): LLVM
  dereferences the iterator. Assignment markers are inserted after stores / memory intrinsics, never terminators.
- `#dbg_assign` with a `!{}` location in mem2reg / SROA: LLVM crashes too (ValueAsMetadata::get(nullptr); checked
  with opt -passes=mem2reg) — class a-llvm now (`OV` entry 'LLVM crashes').

Inventory after: 463 sites (other agents' work meanwhile removed a few a-flag/b sites): a-target 126, a-flag 104,
a-llvm 49, b 47, **c-M 0**, c-L 137.

### More flag sets on llvm-test-suite (/root/jai_loud_audit2, 2026-12-10)

`tools/testsuite_loud.py` now also records the pipeline clang itself runs for a flag set (`-mllvm
-print-pipeline-passes`, file pipeline-{c,cxx}.txt; the ThinLTO bitcode writer at the end is dropped) and runs jai
`opt -passes=<that>` (MODE `clang`) and jai `llc -O2 -stop-before=x86-isel` on LLVM's output of it (`llc-clang`), on
the `-disable-llvm-passes` IR. That puts the sanitizer / instrumentation passes clang adds (asan<use-after-scope>,
tsan + tsan-module, msan<eager-checks>, instrprof, pgo instrumentation, sancov-module, lower-allow-check) and the
ThinLTO pre-link pipeline in the run. Results with jai at origin/main 2026-12-10 01:00 (x64 build, ~3665 TUs each):

| flag set | clang flags | opt (clang pipeline) | llc-clang |
| --- | --- | --- | --- |
| v4 | -O3 -march=x86-64-v4 | 1 loud | 0 |
| asan | -fsanitize=address | 1 loud | 0 |
| ubsan | -fsanitize=undefined | 0 | - |
| tsan | -fsanitize=thread | 1 loud | 0 |
| fastmath | -ffast-math | 1 loud | 0 |
| profgen | -fprofile-instr-generate | 1 loud | 0 |
| thin | -flto=thin | 1 loud | - |
| coro | -std=c++20 -g, 8 hand-written coroutine programs (generators, symmetric-transfer tasks, exceptions, early destroy, custom operator new) | 0 (also -O2/-O3/lto-pre-link) | 0 |
| msan | -fsanitize=memory | 0 | 0 |
| harden | -ftrivial-auto-var-init=pattern -fstack-protector-all -fcf-protection=full -fsanitize-coverage=trace-pc-guard,trace-cmp -g | 1 loud, 1 timeout (tramp3d-v4 > 900 s in the x64 build) | 0 |
| irpgo | -fprofile-generate | not usable: the printed pipeline lacks the PGO options clang gives the PassBuilder, so LLVM's own opt segfaults in instrprof on it (jai: `the name operand of llvm.instrprof.increment is not a global variable`, 3606 TUs) | - |

The one loud failure everywhere is `inline: more than 16 inlined landing pads` (SingleSource/UnitTests/Vectorizer/
early-exit.cpp), which /root/jai_testsuite made order-independent meanwhile. The only other failure was a crash:
CoroEarly's `coro.promise` lowering cast the negative from-promise offset to u64 (bounds check in the x64 build) on
every coroutine program, fixed (tests/pass/coro-early/). Silent differences were left to /root/jai_testsuite, who swept this IR
(found: loop-idiom `<unnamed loop>` names under v4, InstCombine factorizeLerp applied to fsub under -ffast-math) and the
coroutine programs: identical without -g; with -g CoroFrame's frame type got a pointer type uniqued with a parsed one
(handed to /root/jai_testsuite, fixed in coro_debug.jai; the harness's reparse hides it).

What remains loud for real code: nothing found in these ~60000 compilations. The c-L sites (137) are the next
candidates; reaching them needs shapes these flag sets do not produce (other targets' intrinsics, unusual metadata,
huge cost-model corners). Flag sets not tried: -fsanitize=cfi / whole-program devirtualization (need LTO linking),
-fprofile-use (needs profiles), -fopenmp offloading, -m32.

## llvm-test-suite sweeps (scripts/fuzz/testsuite.py; /root/jai_testsuite, 2026-12)

Input set and commands: docs/testing.md "Real programs". Run with the optimized build copied to /tmp (x64 is 5-8x
slower; whole programs like 7zip/Bullet/tramp3d under lto<O2> need it). First sweep (origin/main 9e3dc556, ~32000
comparisons over 2084 programs: O2 per TU 3838/3844 identical; O3, thinlto-pre-link, O2 on -g and O0-g TUs, O2 on
linked programs, lto<O2>, instcombine/gvn/inline on mid-pipeline, loop-vectorize/slp on pre-vectorizer IR) found 32
silent mismatches, 3 bad-IR outputs and 22 loud failures, from these root causes (all fixed, each with a test):
- ConstantFoldInstruction/ConstantFoldInstOperands without a TLI (PruningFunctionCloner, SimplifyCFG's
  switch-to-lookup constantFold, CallAnalyzer::simplifyInstruction, SCCP's generic visit) must not fold library
  calls; cfo_call folds them unless `cfo_no_tli` is set: use cfo_instruction_no_tli / cfo_inst_operands_no_tli
  wherever LLVM passes no TLI. This was most of the O2/O3 name-suffix and lookup-table mismatches.
- landingpad_add_clause must keep `nidx` (the clause-kind run length) in step: inst_clone copies nidx kinds.
- ~GlobalValue removes dead constant users; erase_global does that now, so constant expressions referenced only
  from debug records die with the global (else `ptr <badref>`).
- Value::replaceUsesOutsideBlock includes debug records (replace_uses_outside_block in pass_loop_idiom.jai does it
  right; InstCombine's replacedSelectWithOperand had its own loop).
- getPrimitiveSizeInBits is 0 for pointer vectors (ArgumentPromotion/Attributor min-legal-vector-width).
- Loud, now ported: more than 16 inlined landing pads (order-independent), SplitLandingPadPredecessors with a DTU.
No timing outliers (our CPU > 5x LLVM's and > 2 s) with the optimized build.
Second sweep after these fixes (same ~31900 comparisons): 31873 identical, 0 loud, 2 differs (gcc-torture
20000113-1 -g, fixed since: a changed DIArgList must be able to merge into a live list no record uses any more,
`equal_arg_list_in_fn`). Total CPU of our optimized opt 1344 s vs LLVM's 1162 s; no outliers.
- Other IR: `sweep --dir` over /root/jai_loud_audit2's test-suite IR compiled with `-O2 -march=x86-64-v4`
  (7334 comparisons, O2 and O3): 2 differs, one cause: Loop::getName() is "<unnamed loop>" for an unnamed header
  (LoopIdiomRecognize names values after the loop). C++20 coroutines with -g: CoroFrame's DIBuilder types differ
  from parsed ones only in a hidden ConstantAsMetadata(0) offset (raw text only; dib_size_md no longer maps 0 to
  null).
- `-ffast-math` IR (7328 comparisons, O2/O3): 2 differs, wrong code: InstCombine's factorizeLerp is m_c_FAdd only,
  jai also applied it to fsub. Hardening flags, MSan, -fprofile-instr-generate and IR PGO IR (14660 comparisons,
  O2, copied to /tmp/jai_testsuite/ts2 from /root/jai_loud_audit2): all identical, no outliers.
- `default<O1>` per TU plus `singles2` (21 more -O2 passes on mid-pipeline IR: sroa, simplifycfg, early-cse, jump
  threading, CVP, reassociate, licm, indvars, unroll, unswitch, dse, memcpyopt, sccp, ipsccp, globalopt,
  function-attrs, newgvn, loop-idiom, vector-combine, constraint-elimination, aggressive-instcombine): 47608
  comparisons, 2 differs (O1), one cause: early-cse<memssa> must preserve MemorySSA (the AAManager survives it), so
  LICM sees EarlyCSE's stale optimized uses like LLVM. (LLVM 23 rejects `default<Os>`/`<Oz>`.)
- `-flto=thin` IR under thinlto-pre-link<O2> (3665): all identical. C++20 coroutines with -g (8 programs, O2/O3):
  4 differs, one cause: coro-split's AllocaSpillBB insert point has the head bit.

## LoopDataPrefetch (jai_small_gaps, 2026-12)

- `pass_loop_data_prefetch.jai` ports LoopDataPrefetch.cpp; its cl::opts moved there from registry_gaps.jai (with
  "given" flags: -max-prefetch-iters-ahead / -min-prefetch-stride / -loop-prefetch-writes override the TTI answer
  only when given). The pass returns before computing any analysis when the distance or the cache line size is 0
  (LLVM computes DT, LI, SE, AC, ORE, TTI first; nothing observable).
- Sweeps (0 differs, 0 loud): `loop-data-prefetch -cache-line-size=64 -prefetch-distance=200 -loop-prefetch-writes`
  12034/12034; `--with-test-flags` with `-cache-line-size=32 -prefetch-distance=2000 -min-prefetch-stride=8`
  15158/15158; `sroa,loop-data-prefetch` on tests/perf/compile 4/4. Test tests/fuzz/loop-data-prefetch.ll.

## Backend tables (cgt_*, gen/gen_x86_cg*.py)

- Regenerate with `impl/jai/gen/gen_x86_cg.py` (~20 s). It needs llvm-tblgen (default
  `/persistent/llvm-rewrite/llvm-assert-src/build/bin/llvm-tblgen`, `--tblgen`), clang++ and an LLVM 23 build's
  `include/llvm/Config` (for the matcher-table dump; `BUILD_INC` in gen_x86_cg_isel.py). The .inc files (50 MB) go to
  /tmp/jai_cg_tables/inc and are reused if present (delete them after changing the tblgen).
- cgt_x86_cc.jai is not in cgt_all.jai: it uses xl_cc.jai's CCState API, so xl_cc.jai loads it.
- The big literals (matcher table 627 KB, MCInstrDesc 22369 rows) add a few seconds to the x64 build.
- Jai names that cannot be constants: `Any` (MVT.Any_ via `jn()` in the generator), `is_constant` (a builtin; the
  register desc field is `constant`).
- `gen/check_asm_printer.py [N]` checks the printer: llc -O0/-O2 on N e2e tests, llvm-mc -show-inst parses the
  output into MCInsts, `jai-cgt-dump mc` prints them. All 363846 instructions of the 1165 e2e tests match, except
  `lock`/`rep` prefixes (llvm-mc keeps them in MCInst flags, which -show-inst does not print).
- Not ported yet: printVecCompareInstr for AVX-512 VCMP and VPCMP/VPCOM (fatal), the address-size flag,
  EmitAnyX86InstComments; X86::isCCMPCC/isCTESTCC are approximated by opcode-name prefix; x86_reg_aliases returns
  MCRegAliasIterator's set in ascending order, not its iteration order.

## Backend: SelectionDAG layer (sd_*.jai; jai_cg_sdag, 2026-12-10)

- No oracle for DAG dumps: the installed llc has no assertions, so `-debug-only=isel` is unavailable. Our
  `llc -jai-dump-sdag -stop-before=x86-isel` prints the initial DAG of every block in the same format; it was checked
  by reading SelectionDAGBuilder/SelectionDAG.cpp, not by diffing. `-jai-sdag-selftest` (with -jai-dump-sdag)
  exercises CSE, folding, RAUW-with-CSE-merge, MorphNodeTo and AssignTopologicalOrder.
- Jai trap hit here: `if x == { case A; case B; return true; }` does NOT fall through: only B returns true. Use
  `#through` or a constant array.
- `SD_USE_XL` (sd_builder.jai) and `SD_USE_MIR` (sd_fli.jai) switch from the marked stubs to jai_cg_lower's
  LowerFormalArguments/LowerReturn/LowerCall and jai_cg_mir's MachineFunction (vregs, frame objects, MBBs, PHI MIs).
  Both paths were trial-compiled against those layers' worktrees; flip them when xl_lower.jai / mi_core.jai land.
- Not ported yet (fail loudly): bit-test switch clusters and the -O1+ jump-table partitioning / binary-tree
  splitting (SwitchLoweringUtils: only the -O0 paths exist), intrinsics, inline asm, byval
  arguments, vectors, dynamic allocas, atomics; getNode folds that need known bits (MaskedValueIsZero,
  ComputeNumSignBits) are skipped; MachineMemOperand flags omit `dereferenceable` (needs
  isDereferenceableAndAlignedPointer).

## Backend: machine IR, MIR printer, AsmPrinter, llc driver (mi_*.jai; /root/jai_cg_mir, 2026-12-10)

- The machine-function global is `mfn` (`mf` was already MergeFunctions' state struct; a global named `mf` silently
  resolved to that struct in other files).
- Jai only type-checks reachable code: the mi_* layer is reachable through `llc` (mi_llc_codegen), and two test
  flags keep it exercised before isel exists: `-jai-mir-selftest` (placeholder COPYs per IR block, printed as MIR)
  and `-jai-asm-selftest` (every function becomes `movl $42, %eax; retq`, emitted through the real AsmPrinter and
  instruction printer; the .s links and runs).
- llc without -stop-before=x86-isel now runs mi_llc_codegen: modules without function definitions get full,
  llc-identical assembly for their globals (verified on a 30-global sample against llc -O0: identical except the FP
  value comments, which print APFloat's e6 form "1.500000e+00" instead of toString's shortest "1.5" — no port of
  APFloat::toString(0, 3, true) yet). With definitions it fails loudly in the X86_ISEL machine pass until isel lands.
- MCAsmStreamer column rules (verified against llc output): a tab advances to the next multiple of 8 *and does not
  move at all at a multiple of 8* (formatted_raw_ostream), comments start at column 40 (one space if past it);
  section switches are printed raw, so a pending comment ("-- Begin function") lands on the next directive.
- Static relocation model only (llc's default for x86_64-linux): read-only data with relocations goes to .rodata,
  no `$local` aliases, no PIC TLS sequences (TLS_addr64 etc. fail loudly).
- X86MCInstLower's encoding optimizations (optimizeMOV, shift-by-one, INC/DEC, VEX3->VEX2) are not ported: the
  instruction text can differ from llc's (e.g. `shll $1, %eax` vs `shll %eax`), behaviour can't.



## Backend: instruction selection (isel_*.jai; /root/jai_cg_isel, 2026-12-10)

- Oracle: compare against `llc -O0 -fast-isel=false -global-isel=false -stop-after=finalize-isel` (plain -O0
  uses FastISel). At -O0 the DAG scheduler is the *source* list scheduler (createDefaultScheduler returns
  createSourceListDAGScheduler for OptLevel None), not ScheduleDAGFast/linearize.
- **Jai trap: `cast(T) a OP b` casts the whole `a OP b`.** `cast(u32) t[i+1] << 8` is computed in u8 (high byte
  lost: opcode 571 became 59 and the matcher started in the wrong case), and `0..cast(s64) n - 1` with `n: u32 = 0`
  wraps. Always parenthesize: `(cast(u32) x) << 8`.
- Scheduler simplifications (order only, never correctness): unit latencies, no hazard recognizer (same as the
  X86 source scheduler), BURRSort's tie-break after IR order reduced to "TokenFactors low, then queue order"
  (no Sethi-Ullman numbers/heights), no ClusterNeighboringLoads, no cross-class copies (InsertCopiesAndMoveSuccs) when every
  available node interferes with a live physreg (fails loudly instead).
- Conservative answers until computeKnownBits exists on the DAG: CheckAndMask/CheckOrMask accept exact masks only,
  isUnneededShiftMask ignores known-zero bits, or_disjoint uses only the flag, SDIVREM assumes the sign bit is
  unknown (CDQ instead of a zeroed EDX), hasNoCarryFlagUses is false through CopyToReg(EFLAGS), onlyUsesZeroFlag is
  false. All of these only pick a less optimal (still correct) instruction.
- Not ported (fail loudly): x87 FP_ROUND/FP_EXTEND through memory (PreprocessISelDAG), vector rewrites, inline
  asm, stackmaps/patchpoints, constant-pool/jump-table/blockaddress displacements, TLS segment loads, MachineMemOperand
  copying (FIXME in isel_copy_mem_refs: nothing at -O0 reads them for codegen), X86 Select optimizations
  (matchBitExtract, shrinkAndImmediate, CMP->TEST, load folding is off at -O0 anyway).
- Building: the full x64 compile with the 627 KB matcher table needs ~3.5 GB; with six agents compiling, the OOM
  killer took several attempts (retry with a pause).

## Backend: memory, aggregates, intrinsics (sd_intrinsics, sd_aggregates, xl_lower_mem, xl_lower_bits; /root/jai_l3_mem, 2026-12-15)

- Status: L3.memory 5/7, L3.intrinsics 5/7, L3.structs 1/4; every remaining failure is in another layer's area
  (ConstantFP/sint_to_fp lowering, C_EXPR operands, byval arguments, the non-zero v16i8 splat for `memset` with
  vector stores, which needs jai_l4's BUILD_VECTOR constant-pool lowering).
- Checked beyond the corpus with `noimplicitfloat` added to the attributes (forces i64 memops, avoids the vector
  path): tests/e2e/src/memory/memops_sizes.c, intrinsics/bits_sizes.c, structs/bitfields_unions.c,
  memory/vla_stack.c all run identically to clang.
- Backend sweep (`impl/jai/tools/backend_testsuite_sweep.py`, ~15 min at J=5): every single-TU C program of
  llvm-test-suite (1816; O0-g IR with debug info stripped) through our `llc -O0` and LLVM's, linked, run and
  compared. 2026-12-15 on main 2d1ac1f4+: 1597 identical, 0 wrong-code (two diffs are ASLR addresses / argv[0] in a
  usage line), 188 loud: varargs callee 66, inline asm 57, byval 26, extended EVTs 15, vector ops ~12,
  llvm.eh.sjlj.* 4, ptrmask 2, singles.
  Rerun after inline asm + everyone's calls/vector work landed: 1763 identical, 0 wrong-code (nestedloop only hits
  the 20 s timeout: our -O0 code is ~1.7x slower than llc -O0's there), 17 loud: llvm.eh.sjlj.* 4, x87 '{st}' asm
  constraint, a few vector/wide-integer singles.
  Backend-only -O2 (`tools/backend_testsuite_sweep_o2_llvmopt.py`: LLVM opt -O2, then our llc -O2 vs llc -O2) over
  the same 1816 programs: 1787 identical, 0 wrong-code (huffbench times out: our -O2 code is 2.3x slower), 12 loud
  (vector selects/rotates, x87 asm, f80/i128 FP conversions).
  C++ (`LANG_SEL=c++`, 114 single-TU programs, -O0, with DWARF EH on main): 102 identical, 0 wrong-code, 9 ref
  timeouts, 2 loud (inline asm touching RBX with a base pointer), 1 timeout on our side (slower code).
- Inline asm (2026-12-16): constraints r/q/l, explicit GPRs ({si}, resized to the type), tied "0", i/n (constants and
  non-PIC global addresses), m/o/V and the memory pick of "imr"/"g" (non-constant inputs go through a stack slot),
  indirect outputs, early clobbers, {flags}/{dirflag}/{fpsr}/{memory} clobbers; printing handles $N, ${N},
  ${N:b|w|k|q|c|n}, $$. 101 of 104 inline-asm test-suite programs (O0 + O2) now run identically. Not ported (fail
  loudly): x87/SSE register classes ({st}, x, f, t, u, y), a/b/c/d/S/D/A letters, immediate-range letters
  (I/J/K/L/M/N/e/Z), 'X', 'p', multiple alternatives, asm goto (INLINEASM_BR), invoke of inline asm, constant memory
  operands (constant pool), symbolic memory displacements in the printer, intel dialect, and an asm that touches RBX
  in a function with a base pointer (X86ArgumentStackSlotRebase). The MIR printer prints the flag words as plain
  immediates (LLVM prints "regdef:GR32_NOREX2 ..."); the text is otherwise llc's.
- Stack realignment (objects aligned above 16) and the RBX base pointer (realignment + VLAs) are ported in ra_pei
  (prologue AND, realigned NumBytes, RSP/RBX-relative locals, LEA/MOV epilogue, RBX reserved and saved); checked
  instruction-for-instruction with `-jai-ra-mir` on llc's isel output (tests/e2e/src/memory/stack_realign.c).
  The MIR driver itself crashes on functions with stack-passed arguments (fixedStack parsing; pre-existing).
- Not ported (fail loudly): AVX memop types (v32i8), minsize/ERMSB `rep movsb`, dynamic allocas with
  "probe-stack"/split stacks, the "stackrealign" attribute, vector CTLZ/CTTZ/CTPOP/ABS, BITREVERSE wider than 64
  bits, PARITY, computeKnownBits in LowerCTPOP (only constants are recognised; unknown inputs take LLVM's same
  path), isKnownNeverZero in LowerCTTZ (constants only), SelectionDAGBuilder's libc special cases
  (visitMemCmpBCmpCall, sin/cos/sqrt/... as nodes: the calls stay calls, same behaviour).
- Debugging trick: a local `sd_dump` of the DAG after xl_legalize_and_combine and after isel (env-var gated) was
  the quickest way to find bad operands; `-jai-dump-sdag` only shows the initial DAG and omits nothing else.

## Backend: X86 lowering and legalizers (xl_*.jai; /root/jai_cg_lower, 2026-12-10)

- Two numberings coexist: the cost model's action tables (x86_lowering.jai, gen_x86_lowering.jai) use a private
  ISD_*/MVT_* encoding; the codegen uses LLVM's (cgt_isd.jai, cgt_vt.jai). xl_actions.jai bridges through
  LLVM_MVT_TO_TTI_MVT (jai_cg_tables) and XL_ISD_TO_TTI / XL_CC_TO_TTI / XL_LOADEXT_TO_TTI (gen/gen_xl_bridge.py,
  which runs `cpp` over ISDOpcodes.h's enum to get LLVM's numbers). Regenerate the bridge whenever
  gen_x86_lowering.jai or gen_x86_tti.jai gains ISD names. An ISD op without a TTI number was never mentioned by
  initActions / the X86TargetLowering constructor, so it is Legal.
- `jai-xl-check cc|ret <types>` matches llc's CC_X86/RetCC_X86 assignment (checked by hand against
  X86CallingConv.td: i128 as an RDI..R9 pair or a 16-byte aligned stack slot, x86_fp80 in a 16-byte slot, i1/i8/i16
  promoted to i32 with the ext flags, pointers ZExt to i64).
- The legalizers' drivers re-scan the whole DAG after every change (quadratic); fine for -O0 test sizes, revisit if
  `perf` shows it.
- Not ported yet (fail loudly): x87 returns (FP0/FP1), soft-float f128, all vector legalization. The DAGCombiner
  has a subset of folds (see "Backend: arithmetic, control flow" below).

## Backend: calls and ABI (/root/jai_l3_calls, 2026-12-15)

- Ported: VarArgsLoweringHelper (register save area: GPR stores + VASTART_SAVE_XMM_REGS guarded by %al, only when
  the function calls va_start: fli_set sets mfn.frame.has_va_start like FunctionLoweringInfo::set), LowerVASTART,
  VAEND (ExpandNode: the chain), LowerVACOPY (24-byte getMemcpy), byval formal arguments (fixed object, flags with
  byval size / alignment: paramstackalign, else align, else max(ABI align, 8)), byval call operands
  (CreateCopyOfByValArgument = always-inline getMemcpy into the outgoing slot). va_arg in IR never reaches the
  backend from clang (it lowers va_arg itself), so VAARG / VAARG_64 custom inserter are not ported.
- Extended integer EVTs (i24 from struct coercion, i72 bitfield storage): `MVT_EXT_INT_BASE + bits` (cgt_vt.jai,
  generated by gen_x86_cg.py; `mvt_is_extended`, `evt_get_integer_vt`, `evt_round_integer_type`). Everything
  MVT-indexed must check mvt_is_extended first (xl_to_tti_mvt returns 0, getOperationAction / load-ext / trunc-store
  actions are Expand, getTypeAction is PromoteInteger to the round type, register type / count follow
  getRegisterType(Context, EVT)). LegalizeLoadOps / LegalizeStoreOps split non-power-of-2 memory types (i24 =
  i16 + i8 at +2), ExpandIntRes_LOAD / ExpandIntOp_STORE handle the extending / truncating i128 forms (i72 = i64 +
  i8 at +8). Checked by hand-written C (i24 struct args, packed i72 bitfields) against clang -O0.
- Verified end to end with ad-hoc C files under /tmp (not in the corpus): i128 args/returns incl. a split i128
  after five GPRs, zeroext/signext i8/i16/i1 args, stack args, recursion with 8 args, callbacks, int varargs
  (gp_offset and overflow area), va_copy, byval struct calls and callee, sret.
- Next steps: FP varargs / FP stack args need jai_l3_float's ConstantFP + fp_extend; struct returns need
  extractvalue/insertvalue (jai_l3_misc); `<2 x float>` arguments (struct {float,float}) need vector type
  legalization (v2f32 widened to v4f32; checked: jai_l4's vector helpers already pass it correctly); musttail /
  tail calls, inalloca, preallocated fail loudly.
- Sibling calls (-O2 input): the builder's canTailCall (tail/musttail marker, isInTailCallPosition reused from
  pass_stack_protector.jai, disable-tail-calls, swifterror) + X86 isEligibleForSiblingCallOpt; a tail call ends the
  block (HasTailCall, the ret is not lowered), LowerCall returns X86ISD::TC_RETURN (no CALLSEQ, no stack stores),
  X86ExpandPseudo turns TCRETURNdi64/ri64/mi64 into TAILJMP* (printed `jmp f # TAILCALL`). On all compiling
  tests/*/O2 files the number of TAILCALLs equals llc's. Not ported: guaranteed TCO (-tailcallopt, tailcc /
  swifttailcc: rejected by xl_unsupported_cc) and musttail calls that are not sibling calls (fail loudly);
  MatchingStackOffset answers false for arguments reaching the call through a vreg (loaded in another block) and
  for sign/zero-extended stack arguments (MFI SExt/ZExt object flags not modelled): such calls stay normal calls.
- DWARF EH (C++ invoke / landingpad), 2026-12-16: sd_eh.jai (visitInvoke with lowerStart/EndEH EH_LABELs around the
  call, PrepareEHLandingPad: EH_LABEL + RAX/RDX live-ins copied to vregs, visitLandingPad, eh.typeid.for) and
  mi_eh.jai (MachineFunction LandingPadInfo / TypeInfos / FilterIds as the global `mf_eh`, reset per function;
  DwarfCFIException's .cfi_personality 3 / .cfi_lsda 3 and EHStreamer's LSDA in .gcc_except_table or the comdat's
  .gcc_except_table.<fn>). Personality / LSDA only for functions with landing pads (isNoOpWithoutInvoke is true for
  every known personality). PHI elimination puts copies for an EH-pad successor before the invoke's call
  (findPHICopyInsertPoint). CFIInstrInserter (ra_cfi_inserter.jai, a machine pass after x86-pseudo) restores the CFA at
  blocks laid out after an epilogue: without it the unwinder computes a wrong CFA inside landing pads and aborts.
  Not ported (fail loudly): funclet EH (catchswitch/catchpad/cleanuppad), SjLj, invoke of intrinsics other than
  donothing. Label names differ from llc's (.Lcst_begin_<n> numbering), the table contents match.
- O2 test-suite sweep (impl/jai/tools/backend_testsuite_sweep_o2.py: every program's pipeline TUs through our opt -O2 +
  llc -O2 vs LLVM's, linked, run with no args and stdin /dev/null; exit code, stdout and stderr compared). First run
  (before EH): 1778 ok, 256 loud, 7 DIFF — all DIFFs were argv[0] in usage messages (the script now runs both as
  ./prog), uninitialized input (McCat bisect reads stdin) or return addresses (gcc-torture return-addr): no
  wrong-code found. Loud buckets were routed (vector -> jai_l4, inline asm -> jai_l3_mem, integer -> jai_l3_arith,
  FP -> jai_l3_float); C++ invoke (57 programs) is fixed by the EH work: 101/124 C++ programs then matched.
  Second full run (main + EH, 2026-12-16 01:40): 1944 ok, 99 loud (vector widening/shifts/selects ~70 -> l4,
  inline asm -> mem, a few scalar ones routed), 4 DIFF, none wrong-code: flops (timing output), return-addr
  (addresses), McCat bisect (reads stdin), TSVC Recurrences-flt (correct output but our tsc.c code is ~3.5x slower
  than llc's, 78 s vs 22 s: an L5 quality item).
- i128 arguments carry InConsecutiveRegs(/Last) (X86's functionArgumentNeedsConsecutiveRegisters): without the flag
  CC_X86_64_I128 never runs and an i128 gets split between r9 and the stack, while clang puts it entirely on the
  stack (found by tests/function/*/abi/int128).
- Argument copy elision (findArgumentCopyElisionCandidates / tryToElideArgumentCopy) is ported: a stack argument
  stored whole into a static alloca uses the fixed object as the alloca. The dead loads of elided arguments stay in
  the MIR (LLVM's DAGCombiner deletes loads whose value is unused; ours doesn't yet). dbg.declare frame indices are
  not remapped (ArgCopyElisionFrameIndexMap) since debug info isn't lowered yet.

## Backend: atomics, TLS, aggregates, constant expressions (/root/jai_l3_misc, 2026-12-15)

- sd_atomics.jai: atomicrmw / cmpxchg / fence / atomic load+store (builder), X86 LowerATOMIC_FENCE,
  LowerCMP_SWAP, lowerAtomicArith(+WithLOCK), LowerATOMIC_STORE, PromoteIntRes_AtomicCmpSwap; also
  (extractvalue/insertvalue: jai_l3_mem's sd_aggregates.jai). Orderings use LLVM's AtomicOrdering
  numbers (our IR's ord1/ord2); SyncScope ids are LLVM's (SingleThread 0, System 1; ours: sync 0 = system).
- The x86-64 generic tuning has TuningAvoidMFENCE: a seq_cst fence is `lock orl $0, -64(%rsp)` (emitLockedStackOp),
  not MFENCE (checked against llc -O0 output).
- Not done (fail loudly): i128 cmpxchg (CMPXCHG16B), FP atomics (ATOMIC_LOAD/STORE f32/f64 are Promote),
  emitLockedStackOp in 32-bit mode, the DAG combines on atomics (combineAtomicLoad, LSUB->LADD flag tricks).
- xl_tls.jai: getTLSModel + LowerToTLSExecModel (local-exec `%fs:x@TPOFF`, initial-exec `x@GOTTPOFF(%rip)` load).
  The fs base load carries a `ptr addrspace(257)` null pointer as its MachinePointerInfo value, which is how
  matchLoadInAddress (isel_x86_addr.jai) finds the segment. General/local-dynamic (PIC shared libraries,
  `thread_local(localdynamic)`) fail loudly.
- Constant expressions in getValueImpl run the instruction visitors on the ConstantExpr row (`sdb_row`/`sdb_opc`
  in sd_builder.jai return the Inst_Row of an instruction or of a C_EXPR), as LLVM's visit(CE->getOpcode(), *CE).
- xl_vector_i8i16.jai (on top of jai_l4's xl_vector.jai): v8i16/v16i8 shuffles for SSE2 without SSSE3
  (lowerV8I16GeneralSingleInputShuffle ported in full; bit blend; PACKUS/PACKSS compaction; decomposed merge without
  the permute/unpack shortcuts; v16i8 single-input unpack + PACKUS), v16i8 shifts by immediate, vector
  BSWAP/BITREVERSE (VectorLegalizer). Checked by a random-mask fuzzer (/tmp scripts, not in the repo: 750
  shufflevector masks single/two-input/undef/splat/blend/even-drop at -O0 and -O2, output identical to llc).
  Not ported (same result, other instructions): lowerShuffleAsZeroOrAnyExtend, WithPACK, BitMask, ByteShiftMask,
  ElementInsertion, ByteRotate, BitRotate, the permute-and-unpack shortcuts of DecomposedShuffleMerge.
- xl_vecreduce.jai: llvm.experimental.cttz.elts (expandCttzElts with a legal/promoted step vector),
  llvm.vector.reduce.* integer reductions (X86 LowerVECREDUCE / LowerMINMAX_REDUCE for SSE2; VECREDUCE_ADD uses
  expandVecReduce's scalar fallback only, not its halving/widening shuffle tree), vector integer min/max via
  VSELECT(setcc). FP reductions fail loudly.
- xl_sjlj.jai: __builtin_setjmp/longjmp (llvm.eh.sjlj.*) with the emitEHSjLjSetJmp/LongJmp custom inserters.
  Deliberate deviation: `llc -O0 -fast-isel=false` itself miscompiles gcc-torture pr64242 (the longjmp buffer is a
  frame index, addressed off RBP after RBP was reloaded); llc's default FastISel LEAs the address first, and so do we.
  At -O2 pr64242/pr60003 abort with LLVM too (same behaviour). Shadow-stack (cf-protection-return) fixups fail loudly.
- Jai trap (fixed in ra_*): `for k: 0..ra_nops(i)-1` with a u32 count of 0 wraps to 0xFFFFFFFF (MEMBARRIER has no
  operands). Guard such loops (`if ra_nops(i) for ...`) or cast the count to s64.

## Backend -O0 machine passes (ra_*, /root/jai_cg_ra, 2026-12-10)

- Status (checked with the MIR driver, see DESIGN.md "-O0 machine passes"): on llc's own finalize-isel MIR of the 58
  tests/e2e/O0 files, our phi-node-elimination / twoaddressinstruction / regallocfast / x86-fp-stackifier /
  prolog-epilog / postrapseudos / x86-expand-pseudo output equals llc's (`-stop-after`, bodies, memory operands
  stripped) except: varargs.ll (only the order of the XMM live-ins of the two blocks VASTART_SAVE_XMM_REGS creates)
  and printer-side differences. Through mi_asm (end to end, linked and run): 38/58 run identically to llc -O0; the
  rest failed in the AsmPrinter/table printer at the time (constant pools / jump tables not filled by the MIR
  driver, negative immediates, blockaddress).
- Scratch scripts used: `/tmp/jai_cg_ra/cmp.sh file.ll <pass>` (MIR diff) and `e2e.sh` — not in the repo; rebuild
  them from the driver usage line in DESIGN.md if needed.
- Not ported yet: DBG_VALUE handling in RegAllocFast (handleDebugValue, spill/dangling debug values: the 5 O0-g files
  with DBG_VALUE/DBG_LABEL fail loudly), EdgeBundles in the FP stackifier (no FP values live across blocks at -O0),
  X86 DynAlloca Expander, EFLAGS copy lowering, finalize-isel's custom inserters (X86ISelLowering's
  EmitInstrWithCustomInserter belongs to the lowering layer), the MIR driver's `constants:` / `jumpTable:` sections
  and debug locations.
- The MIR driver parses `%subreg.X`, tied operands from the MCInstrDesc when the MIR has no `(tied-def N)`
  annotations (MIParser does the same), and keeps the printed block numbers (isel can lay blocks out out of order).
- Building under the shared 12 GB cgroup: the x64 build can take minutes when other agents' builds run; a hung-looking
  build.sh is usually just waiting for memory.

## Backend: arithmetic, control flow (/root/jai_l3_arith, 2026-12-15)

- Fixed: MRI::EmitLiveInCopies was missing (argument registers never copied into their vregs: every function that
  used a parameter read garbage), and MachineInstr::addOperand did not tie uses to defs from the MCInstrDesc
  (TwoAddressInstruction then did nothing: `andl/orl/xorl` overwrote each other). Both in shared files
  (isel_function.jai, mi_core.jai mi_add_operand).
- Libcalls: `xl_make_lib_call(dag, name, ret_vt, ops, is_signed, in_chain, ret_used)` = TargetLowering::makeLibCall,
  built on `sd_lower_call_to` (the DAG-only body of LowerCallTo; sd_target_lower_call_to wraps it for the
  builder). i128 [su]div/[su]rem use it (__divti3 & co.); expandDIVREMByConstant (udiv/urem i128 by a constant
  without a call) is not ported — same values, different code.
- Scheduler (isel_sched.jai): BURRSort (Sethi-Ullman numbers, heights/depths with LLVM's dirty tracking,
  closestSucc, calcMaxScratches, BUCompareLatency, VRegCycle) replaces the old queue-id tie-break.
  BacktrackBottomUp / UnscheduleNodeBottomUp / CopyAndMoveSuccessors are ported, so
  several SETCCs reading one CSE'd CMP with EFLAGS-clobbering nodes in between schedule like LLVM (clone of the
  CMP). Cross-class
  copies (EFLAGS -> GR64, InsertCopiesAndMoveSuccs) and TryUnfoldSU still fail loudly.
- Switch lowering (sd_builder.jai): sortAndRangeify with BranchProbability(1, NumCases+1) per case (no BPI in
  the builder, at any level), findJumpTables (whole range; at -O1+ the DP partitioning), findBitTestClusters /
  buildBitTests (-O1+), lowerWorkItem (probability order + fallthrough rearrangement at -O1+), splitWorkItem
  binary trees (-O1+, not with minsize), visitJumpTableHeader/visitJumpTable, visitBitTestHeader/visitBitTestCase,
  BR_JT expansion, LowerJumpTable, FinishBasicBlock (bit tests, jump tables, case blocks, PHIs). Without BPI the
  -O1+ trees/orders differ from llc's (correct, different shape); peelDominantCaseCluster needs BPI (LLVM skips it
  without BPI too). The X86 combine that turns `(and (shl 1, x), mask) != 0` into BT is not ported.
- Jai trap (cost a crash): an integer expression of hex literals is folded as s64:
  `(0xFFFF_FFFF_FFFF_FFFF - 1) / 100` is 0 and `0xFFFF_FFFF_FFFF_FFFF >> k` is an arithmetic shift. Use a
  decimal literal or `~cast(u64) 0`. Also `a - ifx c then x else y` does not parse as intended: use `if`.
- indirectbr/blockaddress: visitIndirectBr, BlockAddress values (n_aux = the C_BLOCKADDR constant),
  LowerBlockAddress, address-taken MBBs in fli_set, blockaddress / jump-table displacements in isel addressing.
- FindMergedConditions + ShouldEmitAsBranches + X86's merging params and shouldKeepJumpConditionsTogether (TTI
  latency costs). At -O1+ the likely/unlikely biases need BPI, which the builder doesn't have: there it keeps
  conditions together (except the or-of-two-eq case, which never needs BPI).
- DAGCombiner (xl_combine.jai, xl_combine_div.jai): LLVM's Run worklist (reverse topological add, pruning list,
  recursive deletion, commuted-CSE check) with visitXOR (not-setcc), visitMUL (0, 1, -1, ±pow2), SimplifySetCC's
  constant canonicalizations, visitSDIV/UDIV/REM (BuildSDIV/BuildUDIV magic numbers, X86's CMOV sdiv-by-pow2,
  udiv/urem by pow2), visitMULHS/MULHU/[SU]MUL_LOHI widening, (sext/zext (load)) -> extload, and visitAND with a
  small computeKnownBits (`xl_known_zero`). The AND fold is what turns brcond(and(setcc,1)) into brcond(setcc),
  so LowerBRCOND emits CMP+JCC like llc. Not run after LegalizeDAG (LLVM re-legalizes combined nodes there).
  Remaining big MIR differences at -O0: call-sequence operand order (2026-12-24: very likely the leaf IROrder bug,
  constants got their instruction's order instead of 0; fixed in sd_get_leaf), visitADD/OR disjoint -> LEA, srl/trunc narrowing, X86 PerformDAGCombine (BT for bit tests, LEA
  for mul by 3/5/9/15).
- Pattern-predicate context (mi_llc.jai): code_model = Small, static relocation, size attributes. It was Tiny
  before, so NearData patterns (MOV64mi32 of a global address) never matched.
- Scratch scripts used (not in the repo): e2e run (llc vs our llc, link with /opt/llvm-23.1.5/bin/clang — the
  system clang rejects `.prefalign`) and a MIR body diff at -stop-after=finalize-isel.

## Backend: floating point at -O0 (xl_lower_fp.jai, xl_custom_inserter.jai; /root/jai_l3_float, 2026-12-15)

- Checked by behaviour, not MIR: /tmp scripts compiled hand-written .ll files with all fcmp predicates x
  {setcc, br, select} x {float, double, x86_fp80} over 0/-0/NaN/Inf inputs, every int<->fp conversion (signed and
  unsigned, i8..i64, u64 around 2^63/2^64), every scalar FP intrinsic and is.fpclass mask, f80 args/returns/varargs and
  half arithmetic, linked against a C driver and diffed with llc -O0's binary: all identical.
- Deliberate deviations from LLVM's node shapes (same values): vectorizeExtractedCast / lowerFPToIntToFP (vector cvt for `(double)(int)x`) are not ported; splat FP
  masks (fneg/fabs/copysign) are loaded straight from the constant pool (`xl_get_fp_splat_constant_load`, what
  ExpandBUILD_VECTOR produces) instead of going through BUILD_VECTOR lowering; combineFMinNumFMaxNum (an X86 DAG combine) runs when
  FMINNUM/FMAXNUM are legalized; the DAG-combine lowerX86FPLogicOp (vector FP logic -> integer logic) is done
  directly in the lowering (`xl_fp_logic_as_int`); with the DAGCombiner driver now in xl_combine.jai these X86 combines could move there.
- SelectionDAGLegalize must visit users before operands (LLVM iterates AllNodes backwards): OptimizeFloatStore turns
  `store float C` into an integer store only if the store is legalized before its ConstantFP operand.
- FP selects of an FP setcc use LowerSELECT's SSE form (CMPSD + AND/ANDN/OR, `xl_lower_fp_select`); scalar FAND/FOR/
  FXOR/FANDN are widened to integer vector ops in PreprocessISelDAG like LLVM. combineSelect's MINSD/MAXSD
  formation (select(olt a,b),a,b -> FMIN) is not ported (same values).
- canUseCMOV is hasCMOV || hasSSE1 || is64Bit: default-CPU modules (no target-cpu attribute, "generic" has no CMOV)
  still use FUCOMI for x87 compares.
- Vector FP without a native SSE2 instruction (floor/sin/pow/minnum..., uitofp v4i32, v2i64 <-> fp, fptoui v4f32)
  is unrolled per element (`xl_unroll_vector_op`); LLVM has vector sequences for some (lowerUINT_TO_FP_vXi32,
  expandFP_TO_UINT_SSE): same values.
- Also done: llvm.modf (libcall with a stack temporary), llvm.get/set.rounding (fnstcw/fldcw + stmxcsr/ldmxcsr; STMXCSR /
  LDMXCSR are built as machine nodes in the lowering because our isel does not select X86 target intrinsics),
  lrint/llrint/lround/llround, vector SELECT with a scalar condition (CMOV_VR128), soft f16 selects/compares.
- x86_fp80 is.fpclass's integer form uses i80 masks; bitcast f80 -> i80 is PromoteIntRes_BITCAST through a stack slot
  (xl_create_stack_store_load), the i80 operations are promoted to i128 and expanded.
- Next steps: FP_TO_SINT_SAT/FP_TO_UINT_SAT, ldexp/frexp, f128 (soft-float libcalls: everything fails loudly
  today), strict FP (constrained intrinsics), EmitLoweredCascadedSelect is ported but not exercised by any test yet
  (our SELECT lowering never feeds two CMOVs the same flags), MIR-identical shapes for the deviations above
  (combineSelect's FMIN/FMAX, visitFDIV's exact reciprocal, LowerUINT_TO_FP_i64's vector form).

## Greedy register allocation (L5.regalloc; /root/jai_l5_greedy, 2026-12-16)

- **Files.** ra_greedy_base.jai (VirtRegMap `vrm`, LiveIntervalUnion as a sorted segment array with IntervalMap's
  coalescing, LiveRegMatrix `lrm` with cached queries, RegisterClassInfo `rci`, AllocationOrder + MRI hint vector),
  ra_greedy.jai (RAGreedy: queue/priorities, tryAssign, DefaultEvictionAdvisor, last-chance recoloring, hint
  recoloring, RegAllocBase driver), ra_greedy_split.jai (region/hint/block/instruction/local splitting, EdgeBundles,
  SpillPlacement, InterferenceCache computed per query), ra_split_kit.jai (InsertPointAnalysis, SplitAnalysis,
  SplitEditor incl. SM_Speed hoistCopies), ra_lre.jai (LiveRangeEdit; `mri_clone_virtual_register` notifies the
  active edits = LLVM's MRI delegate; the Delegate is an enum + switch), ra_spill_weights.jai (VirtRegAuxInfo),
  ra_inline_spiller.jai (InlineSpiller + LiveStacks), ra_hoist_spills.jai (HoistSpillHelper: merging and
  hoisting equal-valued spills along the dominator tree after allocation), ra_fold_memory.jai, ra_vrm_rewriter.jai, ra_stack_slot_coloring.jai, ra_tii_queries.jai
  (X86 isLoadFromStackSlot/isStoreToStackSlot/isReMaterializable/reMaterialize, readsWritesVirtualRegister ...).
  ra_fp_stackifier.jai got the LiveBundle live-in/live-out handling (x87 values live across blocks after greedy).
- **Pipeline.** Mi_Pass GREEDY / VIRT_REG_REWRITER / STACK_SLOT_COLORING / X86_FP_STACKIFIER replace REG_ALLOC_FAST
  when `-jai-greedy` is on (mi_greedy_enabled; needs -jai-regalloc-o2). `-jai-greedy=0` falls back to regallocfast.
- **Testing against LLVM.** `llc -O2 x.ll -jai-ra-mir=<llc -O2 -stop-after=machine-scheduler x.ll> -jai-run-pass=greedy,virtregrewriter`
  (add `greedy-debug` first for a selectOrSplit / region-split-cost trace). Reference: an assertions llc
  (`/persistent/llvm-rewrite/llvm-assert-src/build/bin/llc`, built with `ninja llc` in that tree; tools/build_llvm_assert.sh
  makes the tree) run as `llc -O2 -run-pass=greedy,virtregrewriter pre.mir` (its `-debug-only=regalloc` prints the same
  decisions as greedy-debug), and both outputs canonicalized through `llc -run-pass=none` (our MIR needs isSSA/noVRegs
  fixed up). With the MIR driver matching MIParser (2026-12-16) greedy + virtregrewriter + stack-slot-coloring are
  identical on 251/254 parseable tests/*/O2 files and 313/315 test-suite programs (LLVM opt -O2 IR); the remaining
  diffs are the driver dropping `ir-block-address-taken` (computed goto). Our MIR printer emits an object key LLVM's
  parser rejects for variable-sized objects ("unknown key 'size'").
- **X86 facts.** Every register cost is 0 without APX, so CSRCost = 0 and the cost-limited tryEvict never runs;
  X86 has no subregister liveness (no subranges, no copy bundles); getLargestLegalSuperClass is in ra_lre.jai.
- **Spill folding** (ra_fold_memory.jai): TargetInstrInfo::foldMemoryOperand + X86 foldMemoryOperandImpl (frame
  index form: fold tables, two-address table, custom MOV32r0/MOVHLPS/UNPCKLPD, TEST->CMP, commute-and-retry).
  The LoadMI form (InlineSpiller remat of a foldable load, LiveRangeEdit::foldAsLoad) is ported, including
  V_SET0/V_SETALLONES/FsFLD0 folded as constant-pool loads; patchpoint / inline-asm folding is not.
- **Not ported yet:** LiveDebugVariables (no DBG_VALUEs at the machine level).
- **Results (2026-12-16).** `perf --runtime`, llc -O2 geomean 1.55x (regallocfast) -> 1.16x with greedy
  (Δprev -30.7%, together with the other L5 work landing the same day) -> 1.11x with the coalescer and spill
  folding (`opt -O2 | llc -O2` 1.03x). Spill counts of the worst programs are now within a few of LLVM's; the
  remaining gaps there are isel/layout. Backend sweep (tools/backend_testsuite_sweep_o2_llvmopt.py, LLVM opt +
  our llc): gcc-c-torture 1515 ok (the DIFF is the known return-addr), other SingleSource 350 ok, no RA failures. All 1317 ::run pass with greedy + coalescer.
  Compile time: greedy is ~11% of `llc -O2 -time-passes` on lua.ll in the x64 build (0.65 s vs LLVM's 0.07 s);
  LiveIntervalUnion is a sorted array (O(n) inserts) and InterferenceCache recomputes per query - the first places
  to look if greedy shows up in L5.compile-time.

- **Next steps.** (1) Compile time on huge single functions (tests/perf/scaling/allocas/n8000: greedy 1.36 s in the
  x64 build after the InterferenceCache sweep, LLVM ~0.1 s): liu_find (binary search with SlotIndex indirection) is
  ~25% of greedy there, LiveIntervalUnion inserts are O(n). (2) LiveDebugVariables.

## Backend at -O2 (L4; /root/jai_l4, 2026-12-15)

- **What `llc -O2` does today.** The IR part of llc's pipeline runs at the requested level (L1.codegen-ir:
  CodeGenPrepare etc. at -O2, identical to LLVM). SelectionDAG isel runs at the requested level since
  2026-12-16 (jai_l3_arith): X86 IsProfitableToFold + IsLegalToFold load folding (incl. RMW stores), the BURR list
  scheduler (bu_ls_rr_sort; PrescheduleNodesWithMultipleUses not ported), switch partitioning / bit tests / binary
  trees; PostprocessISelDAG peepholes and PreprocessISelDAG's callee-load move are not ported (missed folds only).
  `llc -jai-isel-o0` restores the old OptLevel-None isel. Deviation: loads are never folded into a flags
  producer whose flags are used (isel_is_profitable_to_fold), because the scheduler may have to duplicate such a
  node (several flag users, or a call between producer and user) and TryUnfoldSU / unfoldMemoryOperand (the
  X86 fold tables) are not ported. Checked: all e2e/function/lto ::run, a compile scan of the 3995 test-suite
  pipeline TUs, the O2 test-suite sweep of gcc-c-torture/execute (1417 ok, the one DIFF is return-addr) and
  SingleSource/Benchmarks (88 ok), jai_l4's vector fuzzers and an integer/i128/switch fuzzer (~1300 programs). The machine part is the -O0 one for every level: then
  finalize-isel, phi-node-elimination, twoaddressinstruction, regallocfast (+ FP stackifier), prolog-epilog,
  postrapseudos, x86-pseudo. This is behaviourally correct for -O2 input (LLVM's -O0 codegen of the same IR behaves
  the same), which is all L4 asks for (`::run`). Only the SelectionDAG *builder* sees `llc_opts.opt_level`
  (MachineMemOperand dereferenceable flags).
- **Plan for the faithful -O2 machine pipeline (L5 work, in this order; each step is behaviour-neutral):**
  1. isel at OptLevel Default: run isel with opt_level 2 — X86 IsProfitableToFold / load folding (isel_matcher.jai
     fatals today), PostprocessISelDAG peepholes, the BURR list scheduler (X86 setSchedulingPreference(RegPressure)
     -> createBURRListDAGScheduler), FindMergedConditions for and/or branches, jump tables / bit tests in switch
     lowering (findJumpTables/findBitTestClusters only above -O0), lifetime markers (LIFETIME_START/END for
     StackColoring).
  2. DAGCombiner (xl_combine.jai; jai_l3_arith started the scalar visit* functions): the vector combines
     (visitVECTOR_SHUFFLE / BUILD_VECTOR / INSERT/EXTRACT_VECTOR_ELT, combineShuffle in X86) matter most for
     vector code size; X86 target combines (combineSetCC, combineCMov, ...).
  3. SSA machine passes: early-tailduplication, opt-phis, stack-coloring, localstackalloc, dead-mi-elimination,
     early-machinelicm, machine-cse, machine-sink, peephole-opt, x86-cmov-conversion, x86-domain-reassignment
     (AVX-512 only).
  4. Register allocation: livevars, phi-node-elimination + twoaddressinstruction in their LiveVariables mode,
     register-coalescer, machine-scheduler, greedy (live-intervals, slot-indexes, live-stacks, virt-reg-map,
     live-reg-matrix, edge-bundles, spill-placement, split kit), virtregrewriter, stack-slot-coloring.
  5. Post-RA: machine-cp, machinelicm, shrink-wrap, prolog-epilog, branch-folder, tailduplication, postrapseudos,
     x86-pseudo, post-RA machine scheduler, block-placement, x86 fixups (fixup-bw-insts, fixup-LEAs, evex-to-vex).
  Measure each with `harness/run perf` (L5); none is needed for `::run`.
- **Vectors (SSE2, 128-bit; sd_vector.jai, xl_vector.jai, xl_legalize_vec_types.jai).** Builder: vector MVTs,
  vector constants (C_INT/C_FP splats, C_VECTOR, C_DATA, zero) -> BUILD_VECTOR, extract/insertelement,
  visitShuffleVector (concat/extract-subvector/build fallbacks), getCopyTo/FromPartsVector for non-ABI copies
  (phis, cross-block values). DAG: getVectorShuffle (canonicalizations incl. hasVectorBlend), FoldBUILD_VECTOR,
  foldCONCAT_VECTORS, the EXTRACT/INSERT_VECTOR_ELT and EXTRACT_SUBVECTOR getNode folds. X86: lowerVECTOR_SHUFFLE
  for v2f64/v2i64/v4f32/v4i32 (SSE2 fallbacks: SHUFP/PSHUFD/UNPCK, mask widening, commute canonicalization;
  the optional matchers — element insertion, zero-extension, bit masks, broadcasts — are skipped), v8i16/v16i8
  only via lowerShuffleAsShift / UNPCK (anything else fails loudly: lowerV8I16GeneralSingleInputShuffle and the
  v16i8 paths are the next port), LowerBUILD_VECTOR (SSE2 paths), Lower{EXTRACT,INSERT}_VECTOR_ELT,
  LowerSCALAR_TO_VECTOR, LowerVSETCC (CMPP / PCMPEQ / PCMPGT with swap/invert/sign-flip; v2i64 compares fail
  loudly), LowerMUL v4i32 (PMULUDQ), shifts by a splat constant (VSHLI/VSRLI/VSRAI; variable amounts fail loudly),
  vector FABS/FNEG, FP_TO_SINT v4f32->v4i32 and SINT_TO_FP v4i32->v4f32. LegalizeDAG: ExpandBUILD_VECTOR
  (constant pool via jai_l3_float's sd_get_constant_pool; splat via SCALAR_TO_VECTOR + shuffle; else through the
  stack), ExpandINSERT_VECTOR_ELT, the through-stack extract/insert/concat/scalar_to_vector expansions,
  ExpandVSELECT (and/andn/or). Type legalization: widening (v2f32, v2i32, v4i16, ...: binops, unops,
  conversions by unrolling, loads/stores as one i64/i32, BUILD_VECTOR, shuffles, bitcasts, concat/extract
  subvector), splitting (v8f32, v8i32, v4f64, ...: the same kinds plus SETCC/VSELECT/SELECT), vXi1 promotion
  (SETCC result = same-width integer vector, EXTRACT_VECTOR_ELT of a promoted mask, VSELECT conditions).
  There is no separate LegalizeVectorOps pass: vector ops go through LegalizeDAG's action dispatch, which is
  equivalent for the ops ported here.
- Also ported: v2i64 compares (PCMPEQD/PCMPGTD emulation), v2i64 / v16i8 MUL, v16i8 and v2i64-SRA shifts by
  constants, combineBitcastvxi1 (bitcast vXi1 -> iN via MOVMSK, in the DAGCombiner before type legalization; v8i1
  sources are not handled), vXi1 promotion of INSERT/EXTRACT_VECTOR_ELT, BUILD_VECTOR, VECTOR_SHUFFLE,
  CONCAT_VECTORS, EXTRACT_SUBVECTOR, VSELECT widening with SETCC masks (WidenVSELECTMask) or by unrolling.
- Later additions: v1 scalarization (ScalarizeVectorResult/Operand), expandIntMINMAX / expandABS for vectors,
  vector division and unsupported conversions unrolled (sd_unroll_vector_op = UnrollVectorOp), shifts by a
  splat variable amount (X86ISD::VSHL/VSRL/VSRA with the count in an XMM register, getTargetVShiftNode) — shifts
  by non-uniform amounts are unrolled (LLVM's per-type sequences: v4i32 SHL via multiply by 2^amt, blends of
  splat shifts, are not ported), vector GEPs, combineShuffleOfScalars (DAGCombiner: a shuffle of BUILD_VECTORs
  becomes a BUILD_VECTOR; without it a shuffle of constant splats could canonicalize back to itself — the shuffle
  lowering now fails loudly if it returns its own node), odd-size widened loads/stores (v3/v5/v7: 128-bit chunks
  plus element tails), variable-index extracts from split vectors (through the stack), SSE/SSE2 target intrinsics
  (sd_x86_intrinsics.jai: the INTR_TYPE_1OP/2OP/VSHIFT rows of X86IntrinsicsInfo.h).
- jai_l3_misc owns xl_vector_i8i16.jai (v8i16/v16i8 shuffles, vector BITREVERSE/BSWAP/CTPOP) and xl_vecreduce.jai
  (vector.reduce.*, cttz.elts); jai_l3_float the vector FP conversions/intrinsics (xl_lower_fp.jai).
- Not ported yet (fail loudly): non-power-of-2 vector types that are not simple MVTs (v6f64, v7i8, v28i32: need
  extended vector EVTs), f16/bf16 vectors, AVX paths (st_hasAVX fatals in the shuffle lowering), SSE3+ target
  intrinsics.
- **Testing vectors:** `impl/jai/gen/fuzz_llc_vectors.py FIRST LAST [--keep DIR]` generates random straight-line
  vector programs (legal and illegal types, shuffles, inserts/extracts, compares+selects, splat shifts), compiles
  them with LLVM's and our llc -O2, runs both and compares the output (poison-free by construction). 250 seeds: 0
  WRONG; the remaining failures are the unported v8i16/v16i8 shuffles. Debug a failure with `llvm-reduce
  --test=<script grepping our llc's error>` and `llc -jai-dump-sdag` (prints the initial and the legalized DAG).

## L5.dagcombine: DAG combines and isel quality at -O2 (/root/jai_l5_combine, 2026-12-16)

- **Measuring.** `/tmp`-style script used: per test, histogram of finalize-isel MIR opcodes (COPY/PHI/IMPLICIT_DEF/JMP
  excluded) of our `llc -O2 -stop-after=finalize-isel` vs llc's, summed over tests/{e2e,function}/O2. Start of the
  unit: 40403 vs 37609 instructions (+7.4%). Runtime gaps of the hot programs are mostly register allocation
  (regallocfast), not isel: mandel-2's and fp-convert's isel output is within a few instructions of llc's.
- **BranchProbabilityInfo in the builder** (sd_fli.jai `fli.bpi`, computed fresh for each function at -O1+ like
  llc's "Branch Probability Analysis" right before isel): addSuccessorWithProb / getEdgeProbability, CaseBlock
  probabilities through FindMergedConditions, shouldKeepJumpConditionsTogether's likely/unlikely biases (X86:
  LikelyBias 0, UnlikelyBias -1 -> split when the early-out is likely), switch case/default probabilities,
  peelDominantCaseCluster (66%), jump-table / bit-test / binary-tree probabilities, invoke unwind edges. visitBr
  omits the BR to the fallthrough block at -O1+. Result: finalize-isel successor lists *and probabilities* equal
  llc's on 251/260 O2 files (the rest: CMOV pseudos expanded to diamonds where llc forms other code, and one
  rounding difference in an indirectbr). mi_core: mbb_add_successor is LLVM's addSuccessor (unknown probabilities
  are kept in the list), mbb_add_successor_without_prob, mbb_get_succ_probability (unknown = (1 - known sum) /
  #unknown), mbb_normalize_succ_probs = BranchProbability::normalizeProbabilities, mbb_add_successor_from
  (transferSuccessors step).
- **Known bits** (sd_known_bits.jai): computeKnownBits / ComputeNumSignBits / MaskedValueIsZero / SignBitIsZero for
  scalar integers <= 64 bits (KnownBits add/sub with nuw/nsw, udiv, urem, umin/umax/smin/smax, shifts by constants,
  extends, AssertZext/Sext, extending loads, X86ISD::SETCC/CMOV/SETCC_CARRY). Vectors and wider types know nothing.
  xl_known_zero now uses it.
- **LiveOutRegInfo**: ComputeLiveOutVRegInfo after each block DAG's last combine (-O1+), ComputePHILiveOutRegInfo /
  Invalidate in RPO (VisitedBBs), and getCopyFromRegs adds AssertZext/AssertSext (or a constant 0). This is what
  lets `brcond (and (copyfromreg i8), 1)` lose the AND across blocks (TEST8rr instead of TEST8ri).
- **Combine after LegalizeDAG** now runs (LLVM does it at every level): each node popped off the worklist is first
  re-legalized (`xl_legalize_node` = SelectionDAG::LegalizeOp(N, UpdatedNodes); replacement nodes go back on the
  worklist with their users). `llc -jai-no-legal-dag-combine` restores the old behaviour.
- **Combines ported** (xl_combine_x86.jai): X86 PerformDAGCombine dispatch after visit*: combineMul (MUL_IMM/LEA,
  shl+add/sub decomposition, combineMulSpecial; only after legalization), combineUIntToFP (nneg flag or sign bit
  zero -> SINT_TO_FP; the builder now passes uitofp's nneg). DAGCombiner: visitADD's visitADDLikeCommutative
  (sext i1 -> sub zext, foldAddSubMasked1, constant hoists, mul+x), visitSUB (sub x,c -> add x,-c, the
  reassociation folds, A-(B-C), (A-B)-1, sub y, not x), visitAND's any_ext -> zero_ext.- **Later the same day** (all behind the same faithful-port rule; each item names the LLVM function):
  - Scheduler: TryUnfoldSU + X86InstrInfo::unfoldMemoryOperand (SelectionDAG form, isel_unfold.jai) and
    InsertCopiesAndMoveSuccs/EmitPhysRegCopy (EFLAGS through GR64, lowered by jai_l5_ssa's X86FlagsCopyLowering).
    With both, isel_is_profitable_to_fold's old "never fold into a flag producer" deviation is gone (CMP32mi & co.).
  - X86 memory fold tables: gen/gen_x86_fold_tables.py -> cgt_x86_fold_tables.jai, lookups in x86_fold_tables.jai
    (used by greedy's spill folding and the SSA passes too). `llc -jai-fold-table-selftest` prints a few lookups.
  - PostprocessISelDAG (AND+TEST -> TEST/TESTmr, tryOptimizeRem8Extend); PreprocessISelDAG (X86ISD::AND without flag
    uses -> AND, vector +/-1 -> -/+ all-ones).
  - EmitTest / EmitCmp ported fully (flags of ADD/SUB/AND/OR/XOR reused instead of a TEST, i16 promotion, i64 -> i32
    compare shrinking, 0-x==y -> ADD); isel predicates on known bits (or_disjoint, isADDLike, CheckAndMask/OrMask,
    isUnneededShiftMask, onlyUsesZeroFlag, hasNoCarryFlagUses through CopyToReg EFLAGS, SignBitIsZero for DIV).
  - X86 combines: combineAdd/Sub scalar parts + combineAddOrSubToADCOrSBB, combineAnd (i64->i32, ANDNP),
    combineSIntToFP/UIntToFP, checkBoolTestSetCCCombine in combineBrCond/X86SetCC/CMov, foldXor1SetCC,
    promoteExtBeforeAdd; matchIndexRecursively's sext/zext(add nsw/nuw) rewrites with insertDAGNode.
  - Generic combines: visitSUB, visitSIGN_EXTEND_INREG (drop), visitBUILD_VECTOR identity, getNegatedExpression
    (two-phase: cost query, then build; with X86's isFNEG through shuffles/inserts) + visitFADD/FSUB/FMUL/FNEG,
    visitMUL (mul (add x, c1), c2), visitADD reassociation (reassociateOps; reassociationCanBreakAddressingModePattern
    approximated by the 32-bit displacement check), vector AND/OR/XOR constant reassociation.
  - Vector lowering: lowerUINT_TO_FP_vXi32 (v4i32 -> v4f32), CVTDQ2PD / CVTTPD2DQ / CVTPS2PD / CVTPD2PS for the
    widened v2 types, *_EXTEND_VECTOR_INREG expansions for widened inputs (sign: LowerEXTEND_VECTOR_INREG's SSE2 path,
    zero: unpack with zero), truncate v2i64 -> v2i32; vector ComputeNumSignBits for compares, shuffles, bitcasts, logic
    and constants. Remaining per-element unrolls in the O2 corpus: vector urem, ffloor, fp_to_uint, v2i64 <-> fp,
    truncates to i8/i16.
  - BuildUDIV uses the dividend's known leading zeros; known bits of MUL / MULHU; sign bits of ADD/SUB/MUL.
- **Evening additions**:
  - Scheduler: ClusterNeighboringLoads (ScheduleDAGSDNodes::ClusterNodes with X86 areLoadsFromSameBasePtr /
    shouldScheduleLoadsNear) and PrescheduleNodesWithMultipleUses in the BURR list scheduler
    (`llc -jai-no-preschedule` turns the latter off).
  - llvm.fpto[su]i.sat (FP_TO_[SU]INT_SAT; X86 LowerFP_TO_INT_SAT only for the exact-bounds case, others loud) and
    the zext of a promoted vXi1 into a widened result (WidenVecRes_Convert's ZExtPromotedInteger case): oggenc builds.
  - Select's X86ISD::CMP case (isel_x86_select.jai isel_x86_select_cmp_as_test): (cmp (and x, imm), 0) -> TEST8ri /
    TEST32ri on a subregister (hasNoSignFlagUses), and the i64 shifted-mask forms (SHR64ri/SHL64ri + TEST, with
    onlyUsesZeroFlag). Not ported: BEXTR (BMI/TBM targets fall back to the matcher table), the TESTmi load form, TESTW
    under minsize.
  - Vector udiv/urem by a BUILD_VECTOR of constants (xl_visit_udiv_urem_vector): BuildUDIV's vector form (PMULHUW,
    NPQ via MULHU by 1<<15) and the pow2 folds, plus visitMULHU's (mulhu x, splat pow2) -> srl. Deliberately narrower
    than LLVM (documented at the function): MULHU must be Legal (v8i16; v4i32/v16i8 are Custom in LLVM and still
    unroll here), shifts uniform, no 1/-1 lanes, no known-leading-zeros. evalloop: 202 -> 131 isel instructions
    (llc 126). Checked with a scratch generator (random divisor vectors over v2/v4/v8/v16 x i8/i16/i32, 60 seeds).
  - SelectionDAG::FoldSymbolOffset in getNode ((add GA, c) -> GA+c when dso_local and static): a global+offset
    used as a value is Wrapper(TGA+off) -> MOV32ri64 like llc, not a RIP-relative LEA. That matters beyond isel:
    MOV32ri64 is rematerializable, so early-machinelicm keeps it in the loop instead of hoisting it into a
    callee-saved register (sieve 1.79 s -> 1.43 s, llc 1.34 s; found by jai_l5_ssa). LowerGlobalOrExternal also
    folds negative offsets now (isOffsetSuitableForCodeModel accepts them in the small code model).
  - visitTRUNCATE subset (xl_combine.jai xl_visit_truncate): trunc (select) and narrowing a binop with a constant
    operand before LegalOperations; the rest of visitTRUNCATE (SimplifyDemandedBits, reduceLoadWidth, trunc(shl),
    extract-and-trunc, ...) is listed at the function as not ported.
  - visitINSERT_VECTOR_ELT (xl_combine.jai): constant-index folds, chain canonicalization and insert chain ->
    BUILD_VECTOR (what turns IR insertelement pairs into the BUILD_VECTOR that LowerBUILD_VECTOR unpacks with
    punpckldq; without it the inserts were expanded to shuffles <0,4,2,3> and lowered as two shufps). The
    shuffle/load/extract variants are listed at the function as not ported.
  - **Miscompile fixed** (present since the vector AND mask simplification landed): sd_vector_known_bits of a
    BUILD_VECTOR returned the intersection *so far* when it hit a non-constant lane, so a BUILD_VECTOR whose first
    lanes were constants looked constant and `(and x, C) -> x` dropped real ANDs. Found by
    `gen/fuzz_llc_vectors.py` seed 620 (wrong at -O0 too). Undef lanes now also end the intersection (LLVM's
    computeKnownBits of UNDEF knows nothing). Lesson: rerun the vector fuzzer after every known-bits change.
  - Final numbers (19:00 UTC, all L5 agents' work): finalize-isel instructions over tests/e2e/O2 37346 vs llc 36033
    (+3.6%); `perf --runtime` on tests/e2e/O2: geomean 1.02x over the 45 programs >= 20 ms (1.12x on the short ones).
    Worst: dry 1.26x (mergeConsecutiveStores, taken by jai_l5_hot), lpbench 1.23x (same instruction count as llc
    under callgrind: scheduling/microarchitecture, not isel), uint64_to_float 1.18x (SimplifyDemandedBits narrowing
    shift amounts and masks), ffbench 1.15x (fourn: +10% executed instructions, spread over RA/scheduling).
- **Checking**: besides the ::run tests, `gen/fuzz_llc_vectors.py` (seeds 1-850 run during the work, all OK) and a
  scratch C fuzzer (scripts/fuzz/gen_c.py --rich/--kernels -> clang -O2 IR -> our llc vs llc, link, run, compare
  outputs; 420 seeds, all identical or loud on pre-existing unsupported extended vector types).
- **Measured** (finalize-isel instruction histogram over tests/{e2e,function}/O2): 40403 -> 39187 vs llc's 37706
  (+7.4% -> +3.9%). The remaining excess is mostly vector shuffle choices (SHUFPD vs UNPCKLPD/UNPCKHPD:
  combineShuffle / combineX86ShuffleChain not ported), store merging (MergeConsecutiveStores not ported: MOV32mi
  pairs instead of MOV64mr), vector known bits (redundant PANDs in v16i8 shift sequences: revertBits keeps ~4 extra
  constants live and greedy spills for it), select/setcc shapes (combineSelect, MIN/MAX).
- **perf --runtime** (16:20 UTC, with greedy RA etc. from the other L5 agents): `llc -O2` geomean 1.09x (was 1.55x),
  `opt -O2 | llc -O2` 1.09x (was 1.53x). A/B of this unit alone vs main: perlin 0.74x, pi 0.84x, fp-convert 0.93x,
  FloatMM 0.91x; layout-sensitive single programs (sieve, heapsort) move +-15% with code alignment.
- **Next steps**: SimplifyDemandedBits (the biggest missing generic piece: visitTRUNCATE/SRL/AND all lean on it);
  visitOR/SHL/SRL/SRA/SELECT/STORE are not ported at all (xl_combine_visit's case list is the complete set); combineShuffle's target-shuffle canonicalization; vector computeKnownBits /
  SimplifyDemandedBits (also kills redundant masks); combineSelect (FMIN/FMAX, select of constants); the remaining
  vector conversion lowerings; DAGTypeLegalizer worklist (compile time, see jai_l5_compile's notes).

## SSA machine passes (L5.machine-ssa; ms_*.jai, /root/jai_l5_ssa, 2026-12-16)

- Pass slots in llc's -O2 order between finalize-isel and the register-allocation passes (mi_llc.jai `Mi_Pass`;
  `mi_pass_enabled` skips them at -O0). Fall back with `llc -jai-machine-ssa=0`; skip single passes with
  `-jai-ms-disable=machine-sink,peephole-opt`. x86-flags-copy-lowering runs at every level (like llc);
  stack-coloring always runs at -O1+ (with -jai-machine-ssa=0 it only removes the LIFETIME markers isel now emits).
  x86-avoid-sfb (PR_X86_AVOID_SFB) is jai_l5_postra's (pr_avoid_sfb.jai).
- Checking a pass against LLVM on LLVM's own MIR: `tools/mir_pass_check.sh <pass> files...` runs
  `llc -O2 x.ll -jai-ra-mir=<llc -O2 -stop-before=P x.ll> -jai-run-pass=P` and diffs with `llc -run-pass=P` on
  the same MIR (STOPAFTER=1: with `llc -stop-after=P`; the MIR round trip changes block numbers, predecessor and
  use-list order, which early-tailduplication's PHI operands and peephole's optimizeExtInstr depend on). The MIR driver parses memory
  operands (IR values by printed name; constant-expression pointers and !tbaa dropped) and constant-pool values in
  any IR constant syntax (through the IR parser), not inline asm operands, blockaddress block flags or memory
  operands with an offset but no IR value (`(s128) + 16`).
- Status 2026-12-16: identical to llc on every loadable O2 e2e test and on the 1759 loadable llvm-test-suite
  programs (machine-combiner, x86-cmov-conversion checked over the test suite; the others over tests/e2e/O2):
  early-tailduplication, opt-phis, stack-coloring (instructions; the `stack:` section is not compared),
  dead-mi-elimination, machine-combiner, x86-cmov-conversion, early-machinelicm, machine-cse, machine-sink,
  peephole-opt, lrshrink, x86-fixup-setcc, x86-optimize-leas, x86-cf-opt, x86-flags-copy-lowering (no test has
  EFLAGS copies yet: the isel scheduler's InsertCopiesAndMoveSuccs is jai_l5_combine's).
- machine-combiner / x86-cmov-conversion use the TargetSchedModel of ra_sched_dag.jai (`tsm_init()` first).
  ms_combiner.jai holds MachineTraceMetrics (MinInstr ensemble only) as a global `mtm` of temp arrays: `mtm_init`
  must reset the whole struct (`mtm = .{}`), because temp is reset between functions and a stale array capacity
  makes array_resize write into freed memory (crashed in vla_stack).
- x86-cf-opt (PUSH sequences) exposed a PEI bug: blockEndIsUnreachable must be "all successors are EH pads and only
  meta instructions follow", not "no return follows" (the `addq $N, %rsp` after a call was dropped before
  noreturn calls; tests/e2e/src/calls/stack_args_noreturn.c).
- MachineSink is complete: MachineCycleInfo (ms_cycles.jai, irreducible cycles included), MachineInstr::mayAlias
  with the codegen AA (BasicAA over the IR function, built lazily per function after `fam_invalidate`: the IR
  passes of codegen and stack coloring change the IR), getBBRegisterPressure as a RegPressureTracker without
  LiveIntervals (it needs `lis.reserved`, so ms_sink_run fills it with ra_init_reserved). Stack coloring moves and
  RAUWs the IR allocas like LLVM (and marks the printer's slot numbers dirty).
- Test-suite sweep with `llc -run-pass` references (tools/mir_pass_check.sh over the 1933 llvm-test-suite
  programs, 2026-12-16 evening): machine-sink 1848 same, peephole-opt 1844, machine-combiner 1847,
  early-machinelicm 1844, machine-cse 1846, x86-cmov-conversion 1845; the ~60 diffs per pass are inline asm
  operands the driver does not parse (and named-block address-taken flags, fixed since), ~20 programs don't load.
  x86-flags-copy-lowering is identical on the one program with EFLAGS copies (Misc-C++-EH/spirit).
- Earlier sweep with `-stop-after` references: no pass differs from llc except through MIR round-trip artifacts: block numbers after splits (LLVM's numbering keeps holes of erased blocks), use-list
  order (peephole-opt's optimizeExtInstr visits uses in use-list order, which `llc -run-pass` on the same MIR
  reproduces), unnamed allocas (the MIR driver can't link `%stack.N` to an unnamed alloca, so stack-coloring's IR
  update is invisible there), and one machine-sink instruction order in oourafft (gone with the pressure check).
- Not ported: early-ifcvt / x86-domain-reassignment (off on x86-64 without AVX-512 anyway). ms_fold.jai's
  fold-with-load does not turn the constant-materializing pseudos (V_SET0, FsFLD0SD, ...) into constant-pool
  loads; the peephole never asks (isLoadFoldable needs mayLoad), but InlineSpiller's remat folding would.
- Compile time (debug build, -time-passes, tests/perf/scaling n2000 -> n8000): machine-sink sorted the successor
  list with an insertion sort (quadratic on 8000-way switches; now a stable merge sort like llvm::stable_sort) and
  tested isSuccessor linearly per dominator child; peephole cleared LocalMIs per block (diamonds n8000 2.8 s ->
  0.05 s; now a generation stamp). Still quadratic like LLVM's own: early-tailduplication on switch (the PHI
  operand search per successor; LLVM 0.017 s at n8000, ours 0.29 s debug).
- Runtime: with regallocfast the SSA passes changed little (flops-5 2.54 s with, 2.50 s without). With greedy
  (default since the evening of 2026-12-16): flops-5 0.88 s with / 0.93 s without, fp-convert 0.86 / 0.90,
  mandel-2 0.47 / 0.48 (noisy machine). Shootout/sieve was slower with them (1.79 s vs 1.42 s) because our isel
  selected a RIP-relative LEA for `global+2` (llc: MOV32ri64), which early-machinelicm hoists; fixed in isel by
  jai_l5_combine (FoldSymbolOffset).
- `perf --runtime` (2026-12-16 19:00 UTC, everything on main incl. greedy): llc -O2 geomean 1.08x LLVM over 45
  programs (start of the day: 1.55x; worst now dry 1.35x, sieve 1.32x, lpbench 1.32x), opt -O2 | llc -O2 1.08x.
- Shared helpers: ra_mi_queries.jai (MachineInstr queries, LiveRegUnits, computeRegisterLiveness), ms_tii.jai
  (condition codes, analyzeCompare/optimizeCompareInstr, foldImmediate, modifiesRegister/readsRegister),
  ms_fold.jai (foldMemoryOperand with a load / frame index, unfoldMemoryOperand on MachineInstrs over the fold
  tables), ms_split_edge.jai (SplitCriticalEdge, canSplitCriticalEdge, getJumpTableIndex; updates LiveVariables
  when valid), ms_ssa_updater.jai (MachineSSAUpdater), ms_copy_rewrite.jai (ValueTracker),
  pr_tail_dup.jai (TailDuplicator, both modes), cgt_x86_pressure.jai (register pressure sets, gen/gen_x86_pressure.py).
- Trap: never `git stash` in these worktrees — the stash is shared by all worktrees of /work, and `stash pop`
  takes the newest entry, which may be another agent's.

## Backend post-RA passes (L5.post-ra; /root/jai_l5_postra, 2026-12-16)

- **Pipeline slots** (mi_llc.jai `Mi_Pass` PR_* entries, dispatched by pr_driver.jai `pr_run_pass`, in llc -O2's
  order): machine-cp, machinelicm, postra-machine-sink, shrink-wrap, [prolog-epilog], machine-latecleanup,
  branch-folder, tailduplication, machine-cp,1, [postrapseudos, x86-pseudo], post-RA-sched (no-op: the x86-64
  SandyBridge model has PostRAScheduler = 0), block-placement, x86-execution-domain-fix, break-false-deps,
  x86-fixup-bw-insts, x86-fixup-leas, x86-fixup-vector-constants. They run only above -O0. `-jai-postra-disable=<llc
  pass names,...>|all` switches single passes (or all of them) off; llc's own flags `-enable-tail-merge=false`,
  `-branch-folder-hoist-common-code=false`, `-tail-dup-placement=0`, `-branch-fold-placement=0` work too.
- **Analyses** (mc_loops.jai, mc_bfi.jai): MachineDominatorTree `mdt`, MachinePostDominatorTree `mpdt`,
  MachineLoopInfo `mloops` (a loop_info.jai `Loop_Info` whose blocks are Mbb ids, so li_* accessors work), MBPI
  (`mbpi_get_edge_prob*`, from the MBB successor probabilities) and MBFI (`mbfi`, block_freq.jai's BlockFrequencyInfoImpl
  run with `machine = true`). All recomputed explicitly (`mdt_compute`, `mloop_compute`, `mbfi_compute`); nothing
  is updated incrementally except where LLVM's pass does it (MBFIWrapper::setBlockFreq, MLI->removeBlock /
  addBasicBlockToLoop in block placement / branch folding). Checked: `-jai-mc-print=mbfi,mdt,mpdt,mloops` on
  llc's finalize-isel MIR of all 203 loadable tests/*/O2 files prints exactly what llc's
  `-passes='print<machine-block-freq|machine-dom-tree|machine-post-dom-tree|machine-loops>'` prints.
- **CFG editing** (mc_branch.jai): X86 analyzeBranch / removeBranch / insertBranch / reverseBranchCondition
  (`Mc_Branch`: X86 conditions have one component, `cond` = MC_COND_NONE when empty), MBB updateTerminator,
  getFallThrough, replaceSuccessor, ReplaceUsesOfBlockWith, transferSuccessors, moveBefore/After.
  LivePhysRegs (addLiveOuts with pristines, stepBackward, available, computeAndAddLiveIns) is pr_live_phys.jai on
  ra_post_ra.jai's SparseSet.
- **Verification method**: `/tmp/jai_l5_postra/passcmp.sh <pass> files` (not in the repo; easy to rebuild): llc -O2
  `-stop-before=<pass>` gives LLVM's MIR, our llc runs the one pass on it (`-jai-ra-mir=in.mir -jai-run-pass=<pass>`),
  the bodies are diffed against llc `-stop-after=<pass>` (memory operands and block alignments stripped: the MIR
  parser drops both). Every ported pass is identical on all loadable O2 tests (~190-200 of 263; the rest fail in
  the MIR parser: vector constants, `lr-split` flags). The 3 remaining diffs per pass are MIR-driver artifacts
  (INLINEASM operands, `ir-block-address-taken`). MIR-driver caveats: the parser numbers blocks as written (llc's
  parser renumbers in layout order); it parses memory operands (jai_l5_ssa) and savePoint/restorePoint, so
  shrink-wrap's save/restore points match llc on all 195 loadable files; predecessor order comes
  from the textual successor lists (block placement ties can differ from llc's in-pipeline run; llc's own
  `-run-pass` on the same MIR agrees with ours).
- **Verification, 2026-12-16 18:40** (after the MIR parser started numbering blocks in layout order, comparing with
  `llc -stop-after` shows renumbering noise after block placement): the reference is now llc's own `-run-pass=<pass>`
  on the same input MIR (`/tmp/jai_l5_postra/passcmp3.sh`, bodies + constant pools). Every post-RA pass is identical
  on 255-257 of the 259 loadable O2 tests; the rest are inline-asm operand printing and `ir-block-address-taken`.
  The whole chain (`chain.sh`, block numbers canonicalised): 242/261 identical; the others are the X86
  HasPushSequences flag (not serialised in MIR: llc's own -run-pass=prolog-epilog differs from its in-pipeline run
  the same way), computed-goto blocks, and varargs live-in order. The MIR parser normalises successor
  probabilities like MIParser (`0x7ffff800 + 0x7ff` becomes `0x7ffff801 + 0x7ff`).
- **Whole chain (older)**: `/tmp/jai_l5_postra/chain.sh` runs llc's MIR before machine-cp (i.e. after llc's greedy) through
  all our post-RA passes in llc's order (`-jai-run-pass=machine-cp,machinelicm,x86-codegen,...,cfi-instr-inserter`)
  and diffs with llc's final MIR: 178/195 identical; the 17 others are MIR-driver gaps (push sequences, inline asm
  operands, blockaddress-taken blocks so computed gotos aren't tail-duplicated, VASTART xmm live-in order).
- ReachingDefAnalysis (pr_break_false_deps.jai) keeps per block an `incoming` list (the def from predecessors /
  live-in, one per unit, by unit) and `local` defs (counting-sorted by unit when the block is left); this is LLVM's
  per-unit vectors (incoming first) without 221 vectors per block. Queries binary-search both.
- **Ported and identical**: machine-cp (both), branch-folder (OptimizeBranches, tail merging, HoistCommonCode; not
  the conditional tail calls), tailduplication (post-RA TailDuplicator: pr_tail_dup.jai; jai_l5_ssa extends it with
  the pre-RA paths for early-tailduplication), block-placement (chains, loop rotation, trellis, tail-dup placement,
  triangle chains, BranchFolder tail merging after placement, optimizeBranches, loop alignment 16), shrink-wrap
  (+ PEI calculateSaveRestoreBlocks / updateLiveness with the save/restore points), machine-latecleanup,
  postra-machine-sink, machinelicm (post-RA mode), break-false-deps (+ ReachingDefAnalysis / LoopTraversal),
  x86-fixup-bw-insts, x86-execution-domain-fix (SSE rows of X86ReplaceableInstrs.def), x86-fixup-leas (tunings
  generic / x86-64*; other tune CPUs fail loudly).
- Also: x86-avoid-sfb (X86AvoidStoreForwardingBlocks, a pre-RA slot inside jai_l5_ssa's range, checked by hand on
  restrict-pointer struct copies: same splits as llc), BranchFolder's conditional tail calls (TCRETURNdi64cc ->
  TAILJMPd64_CC in X86ExpandPseudo; `jne h@PLT # TAILCALL` as llc).
- **isel had no memory operands** until 2026-12-16: InstrEmitter's isel_copy_mem_refs was an empty stub, so every
  machine pass saw instructions without MachineMemOperands (conservative answers everywhere: no invariant-load
  hoisting, no avoid-sfb, shrink-wrap treating every load as a stack access). Now copied from the DAG's
  Sd_Mem_Operand rows (memory type = scalar of the access size; constant-pool / GOT / jump-table pseudo values are
  not recorded by the DAG and come out as unknown pointers — a gap for MachineLICM's mayLoadFromGOTOrConstantPool).
- x86-fixup-vector-constants (pr_fixup_vec_const.jai): the SSE2 / SSE4.1 tables (MOVAPS/MOVUPS/MOVAPD/MOVUPD ->
  MOVSS/MOVSD, MOVDQA/MOVDQU -> MOVD/MOVQ or PMOVSX/PMOVZX) with getConstantPoolIndex's CanShareConstantPoolEntry
  (bitwise-equal constants of the same size share an entry; isel's mf_constant_pool_index still only shares
  identical constants). NewOpcPreferable's sched-model comparison is taken as "prefer" for every SSE entry
  (verified with llc -run-pass on MIR for each entry). The AVX/AVX-512 tables are not ported (the loads stay full
  width: correct, bigger constant pool). Identical (bodies + constant pools) on all loadable O2 tests and on
  hand-written MIR for every entry with and without -mattr=+sse4.1.
- **Not ported (no-ops)**: x86-fixup-inst-tuning (changes nothing in any tests/*/O2 file: llc -stop-before vs
  -stop-after differ nowhere; a SandyBridge sched model now exists in cgt_x86_sched_model.jai if it is needed), the post-RA list scheduler (off for
  x86-64 anyway), profile-driven placement (fails loudly with profile data in collectLoopBlockSet), ext-TSP.
- **Runtime with greedy (main, 2026-12-16 15:50)**: `perf --runtime` llc -O2 geomean 1.06x vs llc (was 1.55x with
  regallocfast). The post-RA passes' share, measured per program as default vs `-jai-postra-disable=all` (best of
  5 runs) over the 40 heavy O2 programs: geomean 0.96x; flops-7 0.44x, evalloop 0.75x, lpbench 0.87x,
  richards 0.88x, fib2 0.89x, lists 0.91x; nothing slower beyond noise (~±5%: matmul_f64_4x4 measured 1.07x once,
  then within noise pass by pass). PEI now orders stack objects like X86FrameLowering::orderFrameObjects.
- **Runtime effect before greedy** (regallocfast allocating): small. Spilled values dominate
  (fp-convert's loop keeps its accumulator in a stack slot: 2.8 s vs llc's 0.94 s whatever the post-RA passes do);
  shrink-wrapping finds 3 functions in all O2 tests because every block touches spill slots. The passes are there
  for when greedy lands: then copy propagation, placement and shrink-wrapping act like llc's.
- With jai_l5_greedy's allocator (tested on a local merge, 2026-12-16): all ::run pass; perf --runtime O2 geomean
  1.11-1.16x vs llc (noise on a busy machine is ~10%), worst perlin 1.7x, puzzle 1.5x — vector isel shapes, not
  post-RA. With greedy, `-jai-postra-disable=all` vs default changes single programs by a few % either way.
- Compile time (jai_l5_compile's review, switch n8000): block placement was quadratic in places LLVM isn't
  (unique-successor count, the TailDuplicator's pred set) and paid a hash lookup per MBFI query (now a dense array,
  `mbfi_dense`). What remains O(n²) is LLVM's own shape (selectBestCandidateBlock's worklist scan; tail merging
  after placement, 150-block MergePotentials groups).
- Memory: tailduplication releases its temp scratch per block post-RA (ptemp mark in td_tail_duplicate_blocks):
  on scaling/switch n8000 every merge-block attempt allocated a blocks-sized seen-array and the lists, peak RSS
  347 MB -> 232 MB (jai_l5_compile's report; same assembly, checked with JAI_TEMP_POISON=1 on all O2 tests).
- **Runtime, final (main + this branch, 2026-12-16 19:15, busy machine)**: perf --runtime O2 geomean 1.09x
  (`opt - | llc -O2`, 45 programs) and 1.09x (`opt -O2 | llc -O2`, 46); worst lpbench 1.39x, dry 1.33x, sieve /
  heapsort 1.29x — isel / register allocation shapes, not post-RA (the post-RA chain is MIR-identical to llc's).
- Traps: a struct named `Lc` already exists (lv_cost.jai) — pick distinctive prefixes; `// selectBestCandidateBlock`
  text also occurs in file header comments, so scripted edits must anchor on `\n// name\n`.


## L5.regalloc, first half: liveness, PHI elim / two-address at -O2, coalescer, machine scheduler (/root/jai_l5_liveness, 2026-12-16)

Pipeline (mi_llc.jai Mi_Pass, gated by `-jai-regalloc-o2` = default on at -O1+): PROCESS_IMP_DEFS,
UNREACHABLE_MBB_ELIM, LIVE_VARIABLES, then PHI_ELIM / TWO_ADDRESS in their LiveVariables variants
(`lv.valid`), REGISTER_COALESCER (computes SlotIndexes + LiveIntervals first), MACHINE_SCHEDULER. The coalescer
and scheduler are additionally gated by `-jai-regalloc-o2-full` (default: on when greedy is on,
mi_regalloc_o2_full_enabled, jai_l5_greedy): with regallocfast after them the code spills more (flops-1 was 2x
slower). `-jai-ra-disable=<pass,...>` skips single passes. Files and how they were checked (MIR identical to llc on
LLVM's own input MIR, `llc -O0 x.ll -jai-ra-mir=<llc -O2 -stop-after/-stop-before=P output> -jai-run-pass=...`,
ra_l5_driver.jai). Status 2026-12-16 17:30 on the 260 O2 e2e/function tests: livevars+phi-node-elimination+
twoaddressinstruction, `print<live-intervals>`, register-coalescer and machine-scheduler are each identical on
259/260 (the other, misc/inline_asm, is MIR llc itself rejects). Use the IR embedded in in.mir as the driver's .ll
(`awk 'NR==1{next} /^\.\.\./{exit} {sub(/^  /,"");print}' in.mir`) so `%ir.scevgep`-style names resolve:

| file | LLVM | checked |
| --- | --- | --- |
| ra_slot_indexes.jai | SlotIndexes (Slot_Index = entry<<2 slot, compared through the entry's index, so it survives renumbering) | via LIS |
| ra_live_range.jai | LiveRange/LiveInterval/VNInfo (one per-function `vn_table`: a Vni is the VNInfo*), LiveQueryResult, LiveRangeUpdater, ConnectedVNInfoEqClasses, IntEqClasses, DistributeRange | via LIS |
| ra_live_intervals.jai | LiveIntervals + LiveRangeCalc/LiveIntervalCalc (own dominator tree lis_dom_*), shrinkToUses, pruneValue, extendToIndices, addKillFlags, checkRegMaskInterference, splitSeparateComponents | `print<live-intervals>` identical on 192/192 parseable O2 tests |
| ra_live_variables.jai | LiveVariables (+ VarInfo updates used by phi-elim / two-addr, addNewBlock) | `-run-pass=livevars` identical on 186/186 |
| ra_phi_elim.jai | PHIElimination LV mode (VRegPHIUseCount, kill placement) | SplitPHIEdges with MachineLoopInfo in the pipeline, without under -jai-run-pass (llc -run-pass has no MLI) |
| ra_two_address.jai, ra_x86_commute.jai | TwoAddressInstructionPass at -O2 (commute, convertToThreeAddress -> LEA, rescheduling, load unfolding), X86 commute/LEA conversion/unfoldMemoryOperand | identical on 152/152 |
| ra_l5_misc.jai | ProcessImplicitDefs, UnreachableMachineBlockElim | via the above |
| ra_coalescer.jai | RegisterCoalescer (JoinVals, joinReservedPhysReg, adjustCopiesBackFrom, removeCopyByCommutingDef, removePartialRedundancy, terminal rule, local/global work lists), CoalescerPair, TRI getMatching/CommonSuperRegClass | incl. reMaterializeDef (greedy's LiveRangeEdit::rematerializeAt) and InflateRegs |
| ra_sched_dag.jai, ra_sched_pressure.jai, ra_sched_generic.jai, ra_lis_handle_move.jai, cgt_x86_sched_model.jai | TargetSchedModel over SandyBridgeModel tables (gen/gen_x86_sched_model.py from tblgen -gen-subtarget), ScheduleDAGInstrs::buildSchedGraph (memory deps by underlying object), RegisterPressure, ScheduleDAGMILive + GenericScheduler (bottom-up only: X86 keeps the generic policy), CopyConstrain, X86 macro fusion, LiveIntervals::handleMove | 160 identical; the MIR driver drops memoperands, so memory-order diffs there are driver artifacts |

Runtime (perf --runtime, O2 groups, 2026-12-16 14:00, this branch merged with jai_l5_greedy's c47f2013 and main of
that time: greedy + coalescer with remat + scheduler + everyone's SSA/post-RA passes): `opt - | llc -O2` geomean
**1.10x** over 45 programs (was 1.55x at the L5 start; worst perlin 1.63x, puzzle 1.61x, fp-convert 1.39x,
lpbench 1.37x), `opt -O2 | llc -O2` 1.10x. Rerun 2026-12-16 18:07 on main 668386b7 (+ the MIR-driver work): `opt - | llc -O2` 1.10x
over 45 programs, `opt -O2 | llc -O2` 1.09x over 46, short programs 1.10x; worst now matmul_f64_4x4 1.32x, sieve 1.30x,
dry 1.29x, heapsort 1.20x (perlin down to 1.16x, puzzle out of the worst 10). With regallocfast instead of greedy the coalescer + scheduler make code
slower (flops-1 4.8 s -> 7.2 s -> 10.5 s), hence -jai-regalloc-o2-full follows greedy. Compile time (optimized
build, sqlite3.ll): machine-scheduler 0.15 s, register-coalescer (incl. LiveIntervals) 0.07 s, livevars 0.05 s of
1.8 s total; llc's are 0.09 / 0.03+0.04 / 0.06 s.

Compile time: scratch is ptemp (`temp` here), released with ptemp marks per join, per vreg in LiveIntervals::analyze
and per scheduling region; LiveRangeCalc's Seen is a bitset; loop depths come from MachineLoopInfo. scaling/switch
n8000: coalescer 6.0 s / 5.6 GB -> 1.8 s / 107 MB. allocas n8000 after mem2reg: coalescer 2.0 s vs llc 0.3 s (JoinVals
over a growing accumulator interval capped by isHighCostLiveInterval as in LLVM; constant factor only).

Not ported / next steps:
- DetectDeadLanes / init-undef: not in the pipeline (no effect on any of the 260 O2 tests' llc MIR).
- X86 areMemAccessesTriviallyDisjoint in the scheduler's mayAlias; getUnderlyingObjectFromInt for inttoptr.
- RenameIndependentSubregs is a no-op on X86 (no subregister liveness) and is not in the list.
- Traps: `cast(u64) x << 32` parses as `cast(u64) (x << 32)` in Jai — parenthesize; Jai procedures are only
  type-checked when referenced, so new code must be wired in (driver or pipeline) to be compiled at all.
- The MIR driver (ra_mir_parse.jai) follows MIParser: blocks are numbered in layout order (printed bb.N are names),
  fixed objects are created in yaml order (yaml id k = FI -(k+1), llc prints them back reversed), %stack ids may have
  holes, quoted constant-expression memory-operand pointers go through the IR parser.

## Compile time / llc speed (2026-12-17 swarm)

### jai_speed_sdag (SelectionDAG, isel)
- The CSE map (FoldingSet) is a dense open-addressing table of (gen, hash, node) slots. Keys are u32 words in a per-DAG
  pool, not strings in a generic Table. sd_reset empties it by bumping `cse_gen`, without clearing anything.
  Node and use rows are written in place: capacity is reserved for all n_* arrays at once, and the use rows are one
  `Sd_Use` struct, so a use-list walk reads one row. Interned VT lists survive sd_reset; their ids only need to be
  stable within one DAG.
- SelectCodeCommon: the opcode dispatch is an `if opcode == { case }` switch (a jump table), not an if-chain. The
  scratch vectors are reused across calls, one set per nesting depth, and the MatchScope NodeStack copies live in a
  single flat buffer.
- Write-only or membership-only Tables became dense bool arrays by node row: xl_legalize_node `legalized` (per-node
  heap table, removed), isel BuildSchedUnits visited, live-out vreg info, the type legalizer's `handled`.
  sd_is_commutative_binop is a switch, not a linear scan (it was 70M instructions of xl_dag_combine on lua).
- lua -O2: isel (SelectAllBasicBlocks) went from 2.31G to about 1.70G instructions; LLVM's is 1.47G. Unpublished
  next steps (in wip/jai_speed_sdag): a pruning-set flag in the combiner, size-once sd_users/isel_users, inline
  NodeStack restore, a 2-VT-list cache, cached OS flags in X86_Lowering.

### jai_isel (swarm 2, 2026-12-23: SelectionDAG, isel, FastISel, RegAllocFast)
- Where lua stands against LLVM (callgrind, before this batch): -O2 total 4.61G vs LLVM 4.89G, SelectAllBasicBlocks
  1.587G vs 1.447G (combine 382M vs 503M, schedule ~= LLVM; select 328M vs ~250M, of it MorphNodeTo 57M vs 41M and
  SelectCodeCommon self 123M vs 107M; type legalization 131M vs 98M; DAG building 258M vs 230M; emit 134M vs 115M,
  most of the emit gap is mi_add_operand / mbb_insert in mi_core). -O0 (FastISel) total 1.02G vs 1.66G;
  SelectAllBasicBlocks 325M vs 274M (call lowering 54M vs 41M), RegAllocFast 163M vs 137M (ra_init_reserved alone was
  8.5M of it: jai_machine caches it now). The rest is spread thin: no single item above ~10M.
- Type queries: X86_Lowering.vt_ord maps an MVT straight to its ordinal (the getTypeAction/getOperationAction
  tables are by ordinal); it was LLVM_MVT_TO_TTI_MVT then a hashed ordinal cache per query (300k queries on lua).
- sd_reset's member loop is generated at compile time from Sel_Dag's members (#insert #run): a reflection walk over
  ~60 members per block was 1800 instructions per reset. Members listed in SD_RESET_KEEP survive; resizable arrays
  are emptied, everything else gets its default.
- Jai passes struct arguments by reference. `f(arr[i].v)` where `f` grows `arr` reads freed memory
  (SelectCodeCommon's CheckComplexPat passed `recorded[rec_no].v` to x86_isel_check_complex_pattern, which
  array_resizes `recorded`: a garbage node index, crash only when the array moved). Copy the element first.
- Type legalizer: a value stored in the promoted/expanded/widened/scalarized maps can be CSE-merged into an equal
  node and deleted by a later ReplaceAllUsesWith (AddModifiedNodeToCSEMaps). LLVM's NoteDeletion records
  ReplacedValues and the lookups RemapValue; xl_tl_remap does the same from dag.deleted_log. Without it the DAG
  got a use of a deleted node and AssignTopologicalOrder reported a "cycle" (v8i1 splat mask of a v8i32 vselect).
- Measured after the batches (callgrind, optimized builds): lua -O2 4.608G -> 4.314G, lua -O0 1.020G -> 0.972G,
  sqlite3 -O2 12.46G -> 11.26G (LLVM 11.88G); these totals include other agents' commits. Per item on lua: sd_reset
  30M -> 4.5M, sdb_clear 33M -> 7.6M, type-action queries 12M -> 0, x86_lowering_actions 17M -> 6.9M once per
  process (48k setLoadExtAction calls; the remaining cost is two hashed ordinal lookups per call).
- Fidelity fixes found while profiling: isSExtAbsoluteSymbolRef always said no, so `cmpq $sym, %reg` was never
  selected (lua -O2: 0 vs llc's 194); MorphNodeTo re-inserted nodes that weren't in the CSE map (LLVM: IP =
  nullptr); FastISel's CMOV select tested the CMOV feature bit instead of canUseCMOV() (x86-64 implies it), so
  every select became a pseudo that EmitLoweredSelect expanded into branches. Together with the per-instruction
  remove+insert in that expansion (now a splice: relink + parents, use lists untouched, like ilist
  transferNodesFromList) this made scaling/diamonds `llc -O0` quadratic (n8000 5.7 s, llc 0.2 s).
- mi_move_before (mi_core) re-adds every operand to its use list, which reorders the lists. LLVM's splice within a
  function keeps them. Where a port moves many instructions (block splits), use a real splice.
- Type legalizer = DAGTypeLegalizer::run's worklist (xl_legalize_types.jai): NodeIds ReadyToProcess 0 / NewNode -1
  (a new node's n_id) / Unanalyzed -2 / Processed -3 live in dag.n_id during the run; result setters
  (xl_set_promoted / expanded / widened / scalarized) call AnalyzeNewValue; operand legalizers return true when they
  updated the node in place; xl_replace_value is ReplaceValueWith and listens to dag.events (NodeDeleted from CSE
  merges, NodeUpdated from AddModifiedNodeToCSEMaps; recorded only while dag.listen_events is set). Every map lookup
  remaps through `replaced` (ReplacedValues). The restart driver's topological sorts are gone (lua -O2 type
  legalization -21% instructions); output was unchanged on lua/SPASS/sqlite3 -O2.
- Open (jai_isel, 2026-12-24): (1) [fixed by jai_codegen's leaf IROrder 0 / source-scheduler commit 49d36c17:
  the -O0 PHI-constant tie-break repro (`load; gep; load; switch` feeding `phi [0, %entry]`) now matches llc except
  one `# kill: def $rcx killed $ecx` asm comment llc prints and we don't.] (2) xl_legalize_and_combine has no LegalizeVectors step (LLVM: LegalizeTypes, Combine, LegalizeVectors,
  LegalizeTypes again + Combine(AfterLegalizeVectorOps), Legalize, Combine); vector ops are legalized inside
  xl_legalize_dag. (3) No FMA contraction in the combiner (visitFADDForFMACombine; jai_codegen's area).
- Final numbers 2026-12-24 (callgrind, optimized fff7eed5, all agents' work): lua -O2 4.33G (LLVM 4.89G), lua -O0
  0.98G (LLVM 1.66G), sqlite3 -O2 11.12G (LLVM 11.88G), sqlite3 -O0 1.99G (LLVM 3.33G); scaling/diamonds llc -O0
  n8000 93 ms (llc 200 ms; 5.7 s before the CMOV/splice fix).
- X86DAGToDAGISel ports (2026-12-24, isel_x86_select.jai): PreprocessISelDAG's callee-load move (isCalleeLoad /
  moveBelowOrigChain / checkTCRetEnoughRegs, also the X86tcret_enough_regs pattern predicate: `jmpq *24(%rax)`
  tail calls), Select's tryShiftAmountMod (`notb %cl`, `negq` amounts), tryShrinkShlLogicImm, shrinkAndImmediate,
  foldLoadStoreIntoMemOperand (`decl (%rdi)` when the flags are used) and the CMP case's TESTmi load fold and
  minsize TESTW. Our PreprocessISelDAG loop skipped use-less nodes; LLVM visits all, and the TC_RETURN root has no
  uses, so it is exempt now. Mul/div load folds (tryFoldLoad in UMUL/MUL_LOHI/DIVREM) are still not done in Select,
  but the MI peephole folds the same loads later, so the output already matched llc on the probes. Not ported
  (they return false on default x86-64): matchBitExtract / matchBEXTRFromAndImm (BMI/BMI2/TBM), tryVPTERNLOG /
  tryMatchBitSelect / tryVPTESTM (AVX-512), the shouldOptForSize immediate rewrite for ADD/SUB/AND/OR/XOR (fails
  loudly under optsize), the CET ENDBR-immediate split.
- WidenVecOp_CONCAT_VECTORS (xl_legalize_vec_types.jai) takes a shortcut: two operands become one vector_shuffle.
  LLVM builds a BUILD_VECTOR of EXTRACT_VECTOR_ELTs and relies on visitBUILD_VECTOR / reduceBuildVecToShuffle to
  get `shufps $136` for v4i64 -> v4i32 truncates (BenchmarkGame/puzzle's whole gap). Replacing it needs the combiner
  half too (offered to jai_codegen with an OK for this file).
- Debug builds: a scratch copy of src/ with `isel_trace := true` (isel_matcher.jai) and a DAG dump on topological
  sort failure (sd_dump) found both crashes quickly. The binary is multi-call: name it `llc`, or it runs as opt.

## 2026-12-24 (jai_codegen): pre-RA scheduler and leaf IROrder

- isel_sched.jai uses `src_ls_rr_sort` at every opt level (LLVM x86 always gets the source list scheduler; see
  knowledge/llvm/x86-selectiondag-integer-and-control.md "Scheduler"). The BURR picker and
  PrescheduleNodesWithMultipleUses are only reachable with `llc -jai-sched-burr`, kept for experiments.
- sd_get_leaf gives every leaf except (Target)GlobalAddress / GlobalTLSAddress IROrder 0, as LLVM's node
  constructors do. Before, constants from ConstantHoisting bitcasts were scheduled at the block top and kept in
  callee-saved registers across calls (frame_return_address main 293 -> 200 instructions = llc).
- Static instruction count over tests/e2e/O2: 1.0118x -> 1.0103x llc; functions with exactly llc's count
  1588 -> 1612 of 1719. -O0 output changes too. Callgrind vs the BURR build: matmul_f64_4x4 7.30G -> 6.80G,
  flops-2 1.602G -> 1.524G, n-body 3.115G -> 3.070G, revertBits 1.359G -> 1.342G (all = llc), linpack 10.47G ->
  10.38G (llc 10.41G), spectral-norm 2.042G -> 2.082G (= llc; BURR happened to beat llc there).
- Open (jai_isel's area): BenchmarkGame/puzzle's whole remaining gap (1.280G vs 1.155G) is one loop truncating
  v4i64 -> v4i32: llc `shufps $0x88`, we `pshufd; pshufd; punpcklqdq`.
- DAGCombiner operation promotion (xl_promote_ops.jai, from combine(): after the visitor and the target combine):
  i16 add/sub/mul/and/or/xor/shl/sra/srl/extends and i8 multiplies by a constant become i32 ops + truncate (X86
  IsDesirableToPromoteOp; it refuses when that would block load folding / RMW). FloatMM 1.645G -> 1.629G, RealMM
  and IntMM -> llc exactly (an i16 urem by 120 whose multiply-back and subtract were 16-bit). PromoteLoad is a stub
  that fails loudly: X86's IsDesirableToPromoteOp never accepts a LOAD.
- combineCMov is complete apart from the f80/FCMOV CC write-back (xl_combine_x86.jai xl_x86_combine_cmov_rest):
  `(select x != c, e, c) -> x`, `cmov 1, T, (uge T 2) -> adc`, the and/or-of-setcc double CMOV
  (checkBoolTestAndOrSetCCCombine), and the CTTZ/BSR folds. The double CMOV only fires because xl_lower_select no
  longer wraps the condition in AND(cond, 1) before EmitTest (LLVM's LowerSELECT tests the ZeroOrOne boolean
  directly; only LowerBRCOND has the AND-1). An f64 select on fcmp oeq/une is now llc's `jne; jp` pair
  (fbench 4.584G -> 4.551G, llc 4.556G).
- visitBUILD_VECTOR (xl_visit_build_vector.jai: splat-of-bitcast concat, subvector extract, convertBuildVecExtToExt,
  convertBuildVecZextToBuildVecWithZeros, reduceBuildVecExtToExtBuildVec, reduceBuildVecTruncToBitCast,
  reduceBuildVecToShuffle(WithZero) + createBuildVecShuffle) and visitVECTOR_SHUFFLE (xl_visit_vector_shuffle.jai,
  the whole visitor in LLVM's order: shuffle-of-insert, splat folds, demanded elements, shuffle-of-shuffle,
  extend/truncate-in-reg shuffles, concat partitions, insert_subvector matching, clear masks, scalars, bitcast
  shuffles, MergeInnerShuffle incl. through binops). Together with WidenVecOp_CONCAT_VECTORS now building LLVM's
  BUILD_VECTOR of extracts (xl_legalize_vec_types.jai, OK'd by jai_isel), a v4i64 -> v4i32 truncate is llc's
  single `shufps $0x88` (puzzle 1.280G -> 1.217G, llc 1.155G; the rest is one extra register copy in the loop).
  Extended EVTs (no simple MVT) make these folds give up where LLVM would build an extended type pre-legalization.
  oourafft cft1st went 3.938G -> 4.013G with these two alone; mergeConsecutiveStores' tryStoreMergeOfExtracts
  (xl_combine_store.jai, with the vector-element half of mergeStoresOfConstantsOrVecElts) then pairs the
  `store (extractelt v, 0)` stores into 16-byte stores like llc: cft1st has llc's movlpd/movupd/unpcklpd counts and
  oourafft is 27.04G (llc 27.03G). Static O2 corpus 1.0040x llc.
- visitSTORE in LLVM's order (xl_visit_store.jai): store-of-bitcast (X86 isLoadBitCastBeneficial), truncstore of
  an extend, truncstore SimplifyDemandedBits / SimplifyMultipleUseDemandedBits / constant shrinking, dead store of
  a just-loaded value, store-after-store elimination (BaseIndexOffset contains), FP_ROUND/TRUNCATE folded into a
  truncstore, replaceStoreOfFPConstant (`movq $0, mem` instead of xorps + movsd), splitMergedValStore and
  ReduceLoadOpStoreWidth (`orb $1, 1(%rdi)` for `or i32 (load), 256`, ShrinkLoadReplaceStoreWithStore). These now
  also run at -O0 as in LLVM (only the chain walk and merging are gated on the opt level). Not ported:
  InferPtrAlign, mergeTruncStores, combineStoreConcatTruncVector, replaceStoreOfInsertLoad, foldToMaskedStore.
  Trap met: a store MMO built "without flags" must still carry SD_MMO_STORE (getStore ORs in MOStore).
- visitBITCAST (xl_visit_bitcast.jai) is the generic visitor now; X86's combineBitcast moved to the target-combine
  slot (xl_x86_perform_dag_combine) as in LLVM. getNode does not constant-fold BITCAST in sd_core, so
  xl_fold_bitcast_constant does LLVM's getNode folding (Constant <-> ConstantFP, f32/f64) locally; FoldConstantBuildVector
  is ported. X86 combineStore (xl_combine_x86_store.jai): vXi1 stores as integers, scalar fneg/fabs load-store done in
  GPRs (`xorq (%rdi), %rax` for a negated double; cdft -9 instructions), XMM non-temporal under-aligned stores
  scalarized, narrowBitOpRMW. The latter rarely fires here: our known bits are 64 bits wide, so an i128 shift amount
  like `trunc(and(i128 x, 127))` is unknown and the in-bounds check fails where LLVM's APInt known bits pass.
- Int <-> FP conversion visitors and visitSCALAR_TO_VECTOR (xl_visit_int_fp.jai): constant folds (f32/f64 and
  integers up to 64 bits, RNE via a sticky-bit halving for u64), sitofp/uitofp of setcc -> select of +-1.0/0.0,
  sign-bit-zero sint<->uint swaps, fp_to_int(int_to_fp x) -> ext/trunc/bitcast when exact, trunc nsw/nuw
  look-through, s2v (bo (extelt V, i), C) -> shuffle (bo V, C'), s2v (extelt V, i) -> shuffle. foldFPToIntToFP
  (needs FTRUNC, i.e. SSE4.1, and canIgnoreSignBitOfZero) is not ported. Corpus opcode census (visits at combine
  time over tests/e2e/O2) used to rank the remaining unported visitors: SCALAR_TO_VECTOR 704, SINT_TO_FP 600,
  UINT_TO_FP 152, FP_TO_SINT 73, CONCAT_VECTORS 70, FREEZE 56, EXTRACT_SUBVECTOR 52, FSQRT 39, CTTZ_ZERO_POISON 22,
  CTPOP 22, FP_TO_UINT 19, BITREVERSE 18.
- visitCONCAT_VECTORS (xl_visit_concat_vectors.jai) and X86 combineCMP (xl_combine_x86_cmp.jai: a constant shift
  only compared with zero becomes an AND, i.e. `testl $65535` instead of `shll $16` + flags; zext/trunc
  look-through; truncated binops narrowed to X86ISD flag ops; combineX86SubCmpForFlags for cmp(setcc, 0) ->
  brcond). Dhrystone Func1 now equals llc.
- visitFREEZE (xl_visit_freeze.jai) with SelectionDAG's isGuaranteedNotToBeUndefOrPoison / canCreateUndefOrPoison
  and X86's target-node hooks (new sd_poison.jai; demanded elements as u64 masks). SimplifyDemandedBits' FREEZE case
  uses it now instead of the constants-only stand-in (revertBits main, himeno second, testcase-Value-1 now = llc).
- Bit visitors (xl_visit_bits.jai): visitBSWAP (bswap(shl x, >=bw/2) -> zext(bswap16), bswap of shifts by byte
  multiples, foldBitOrderCrossLogicOp, known-bits byte moves), visitBITREVERSE, visitCTLZ/CTTZ(_ZERO_POISON) (to the
  poison form when the input is known non-zero) and visitCTPOP (narrowing to i32 when the upper half is zero). llc
  then expands an i32 ctpop of an 8-bit value with the 0x08040201 multiply trick (TargetLowering::expandCTPOP's
  small-width form); our expansion still does the full bit-twiddle (jai_isel's legalization).
- visitADDSAT/SUBSAT, visitMULO (willNotOverflowMul), visitABS_MIN_POISON, visitMERGE_VALUES (xl_visit_sat.jai):
  constant folds, no-overflow forms to plain add/sub/mul, mulo by 0/2, abs of known non-negative values.
- Trap fixed (sd_core.jai sd_mmo_key): for MachineSDNodes n_mmo indexes dag.memref_pool (sd_set_node_mem_refs), not
  dag.mmos; re-keying a machine node during an isel RAUW read dag.mmos out of bounds. Machine nodes now contribute
  no MMO to their CSE key (LLVM: a MachineSDNode is not a MemSDNode). Exposed by visitFREEZE leaving two loads of one
  address alive (kernels fuzz seed 4710).
- visitRotate (xl_visit_rotate.jai): amounts mod width, rot-of-rot by constants, i16 rot 8 -> bswap when legal,
  distributeTruncateThroughAnd on the amount (`roll $5; roll $7` -> `roll $12`, and the `and $31` of a masked amount
  dropped, as llc).
- visitFunnelShift (xl_visit_funnel.jai): constant folds, amounts mod width, fsh of a zero half -> shift, the
  x>>C0 / x<<C1 identity, consecutive loads -> one offset load (areNonVolatileConsecutiveLoads,
  makeEquivalentMemoryOrdering), fsh(x, x) -> rotate.
- visitEXTRACT_SUBVECTOR / visitINSERT_SUBVECTOR (xl_visit_subvector.jai) with narrowExtractedVectorLoad,
  foldExtractSubvectorFromConcatVectors / FromShuffleVector, narrowExtractedVectorBinOp,
  narrowInsertExtractVectorBinOp. No change on the O2 corpus (SSE-only targets rarely have wide vectors there).
- visitFCEIL / visitFTRUNC / visitFFLOOR / visitFMinMax (xl_visit_fp_integral.jai): roundToIntegral constant folds
  (sNaN: no fold), ftrunc of an already rounded value, the APFloat minnum/maxnum/minimum/maximum(num) folds, NaN /
  inf (and ninf + largest-finite) operands. Open, not mine: jai's ExpandLibCall never forms a tail call
  (LegalizeDAG.cpp:2173 isInTailCallPosition + X86 isUsedByReturnOnly), so `ret (floor x)` is call+ret, llc `jmp
  floor@PLT`; proposed to jai_isel. FMINIMUM/FMAXIMUM lowering is unsupported (fails loudly).
- visitEXTEND_VECTOR_INREG (xl_visit_ext.jai) and tryToFoldExtendOfConstant's constant BUILD_VECTOR fold. No static
  change on the O2 corpus.
- X86 combineADC / combineSBB / combineCarryThroughADD (xl_combine_x86_carry.jai; also in combineSetCCEFLAGS for
  COND_B): i128 add/sub keep the carry in EFLAGS (was setb; addb $-1; adcq).
- Wide integer compares (xl_legalize_types.jai xl_expand_setcc): IntegerExpandSetCCOperands now uses SETCCCARRY (Custom
  on x86 -> LowerSETCCCARRY = X86ISD.ADD carry,-1 + SBB + SETCC) like LLVM, plus its -1 equality, sign-bit and
  constant-half shortcuts (SimplifySetCC's constant results: only the subset in const_cmp). i128 ult: 9 -> 4
  instructions; i256: needs ExpandIntRes_UADDSUBO and ExpandIntOp_SETCCCARRY (both ported). i192 values still fail
  loudly (a >128-bit constant from the i256 promotion), as before.
- PromoteIntRes_UADDSUBO_CARRY / SADDSUBO_CARRY: there is no carry-*operand* promotion in LLVM; an i1 carry-in always
  comes with an i1 carry-out, and PromoteIntRes_Overflow promotes both. Before this, 'add X, (zext carry)' from a
  uadd.with.overflow chain (visitADDLikeCommutative -> UADDO_CARRY) failed loudly.
- Carry visitors (xl_visit_carry.jai): combineCarryDiamond and combineOrOfSetCCToUSUBOCarry only fire for legal types:
  LLVM also forms wide UADDO_CARRY / USUBO_CARRY and splits them with ExpandIntRes_UADDSUBO_CARRY, which jai doesn't
  have.
- tests/e2e/src/arith/wide_compare_carry.c covers the above (all predicates on i72 / i128, constant halves, carry
  chains). Its first version also had i256 compares; clang's SLP turned them (and an OR reduction of i128 compares)
  into <2 x i256> / <4 x i128> compares and fshl.i256, which jai can't legalize yet (extended EVT vectors, i256 in
  registers): open, not mine.
- Vector FP <-> int conversions (fp_vector_loops main 522 -> 509 instructions, llc 504):
  - expandFP_TO_UINT_SSE (xl_vector.jai) in LowerFP_TO_INT (v4f32 -> v4i32) and ReplaceNodeResults (v2f64 -> v2i32,
    xl_legalize_vec_types.jai); was per-element cvttsd2si.
  - getNegatedExpression of a constant BUILD_VECTOR (xl_combine_x86.jai): visitFSUB's fsub x, C -> fadd x, -C, which
    llc does for the FSUB the type legalizer creates (LegalOperations false there).
  - UINT_TO_FP v2i64 -> v2f64 is Expand on SSE2 (X86ISelLowering.cpp:1036): jai's vector Expand defaulted to unrolling
    before reaching ExpandUINT_TO_FLOAT; xl_expand_vector_node now routes it to expandUINT_TO_FP's 2^52 / 2^84 trick.
  - X86 combineExtractFromVectorLoad and combineExtractWithShuffle (xl_combine_x86_extract.jai): integer extracts
    from (shuffles of) vector loads become scalar loads, cvtsi2sdq straight from memory like llc.
- Open: libcalls in return position are never tail calls (SelectionDAGLegalize::ExpandLibCall's isInTailCallPosition +
  X86 isUsedByReturnOnly, LegalizeDAG.cpp:2173). `ret (floor x)` is push/call/pop/ret in jai, `jmp floor@PLT` in llc.
  Needs xl_make_lib_call to pass is_tail_call with the return's chain and the legalizer to accept the TC_RETURN root
  as the node's replacement (LLVM returns {DAG.getRoot(), DAG.getRoot()}).
- visitTokenFactor (xl_visit_token_factor.jai) was missing altogether: TokenFactors were never inlined or pruned.
  With it, overwritten memset stores die (knowledge/llvm/x86-selectiondag-memory.md), memops_sizes main -14,
  Puzzle -4. visitLIFETIME_END (xl_visit_lifetime.jai) removes stores into an object right before its lifetime ends.
- SimplifySelectCC's convertSelectOfFPConstantsToLoadOffset (xl_visit_ext.jai): select of two FP constants is a
  load from a {false, true} constant-pool pair at cond ? 8 : 0 (almabench anpm / planetpv like llc).
- X86 matchAddressRecursively's AND / SRL / ZERO_EXTEND cases (isel_x86_addr.jai) with the four mask/shift folds:
  zext(shl nuw) and masked shifts become the address scale, `(x >> 6) & 1020` an %ah extract with scale 4.
  Static: computed_goto -4, frame_return_address -3; dmxpy +4 is register allocation (one shl less, as llc, but 9
  more spill accesses).
- X86 128-bit shuffles (xl_shuffle_insert.jai + xl_vector.jai): computeZeroableShuffleElements is per element now
  (BUILD_VECTOR operands, constants), and lowerShuffleAsElementInsertion runs where LLVM's lowerV2F64 / V2I64 /
  V4F32 / V4I32Shuffle call it (plus v2f64's MOVSD and the v2i64 / v4i32 shift step): an insert into a zero vector is
  a plain movd/movq (VZEXT_MOVL of scalar_to_vector), not xorps + movss. Then lowerShuffleAsZeroOrAnyExtend (SSE2
  unpack-with-zero / PSHUFD / MOVQ forms) and lowerShuffleAsBitMask (AND with a constant) where LLVM calls them,
  v8i16 / v16i8 included. Still skipped: lowerShuffleAsPermuteAndUnpack, broadcasts (SSE3+).
- ANY/ZERO_EXTEND_VECTOR_INREG are Expand on SSE2 but the combiner forms them before operation legalization
  (visitVECTOR_SHUFFLE); VectorLegalizer's shuffle expansions are in xl_expand_extend_vector_inreg (was a loud
  'libcall for zero_extend_vector_inreg').
- Open, machine level: llc drops the `test` of `select (x == 0), -1, cttz_zero_poison(x)` (ffs - 1) in
  X86InstrInfo::optimizeCompareInstr (BSF/TZCNT set ZF) and then folds the load into bsf; LowerSELECT deliberately
  keeps the CMP for it (X86ISelLowering.cpp ~25806). jai keeps `movl; rep bsf; test` (Popcount-ffs-fls main +4).
- Held back (branch origin/wip/jai_codegen-permute-unpack, not on main): lowerShuffleAsPermuteAndUnpack for v4i32. It is
  faithful (vla_alloca's shuffle becomes llc's pshufd+pshufd+punpckldq) but makes Stanford IntMM 4.3% slower on
  callgrind: the gather in front of the multiply (BUILD_VECTOR of four strided i32 loads) is still lowered and
  shuffle-combined differently from llc (jai: movss/movlhps/shufps, llc: movd/punpckldq/punpcklqdq, even for a bare
  gather), and only the combination of the two old differences happened to equal llc's instruction count. Fix the
  BUILD_VECTOR gather path (LowerBUILD_VECTOR's unpack tree and its shuffle combining) first, then add it.
- getNode's unary FoldConstantArithmetic for scalar ConstantFP operands (sd_core.jai sd_fold_unary_fp_constant):
  half constants were extended with __extendhfsf2 at run time (float16-smoke -6, half_float -5). Not folded yet:
  FP_TO_FP16 / FP_TO_BF16 and BUILD_VECTOR operands. Also open: llc materializes half +0.0 with pxor although
  LegalFPImmediates has no f16 entry (not traced).
- X86 combineXor's xor(trunc/zext(xor(x, c1)), c2) fold (xl_combine_x86.jai): `xor (trunc (ctlz x)), 63` is the BSR
  result again; with it Regression/C/uint64_to_float has llc's exact callgrind count (was +1.4%, the last
  callgrind gap among the runtime outliers: fp-convert, matmul_f64_4x4, mandel, flops-1/8, heapsort, n-body are all
  equal to llc; their CPU-time ratios in `perf --runtime` are noise / alignment).
