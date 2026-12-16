# Testing

The harness compares an implementation against LLVM 23.1.5. All of it is `./harness/run <command>`
(source in `harness/lrh/`, Python 3, standard library only).

## Test files and checks

A test is any `.ll` file under `tests/` (or a directory with a `test.lto` manifest: multi-module tests, below). Directives in its leading comment block decide which checks it has:

```llvm
; @opt: -passes=instcombine     IR->IR check (repeatable for imported tests: all must match)
; @opt-files: -passes=insert-gcov-profiling    an @opt line whose run writes files (see below); also part of ::opt
; @analysis: -passes='print<domtree>'               analysis-printer check (repeatable: all must match)
; @analysis-unordered: -passes='print<demanded-bits>'   the same, comparing lines as a sorted multiset
; @error: -passes=verify         expected failure: opt must fail with LLVM's stderr (repeatable; no ::roundtrip then)
; @llc: -O0                     enables ::isel-ir and ::run
; @driver: tests/function/src/abi/x.driver.c    C file linked in for ::run (function tests)
; @source: tests/e2e/src/arith/x.c              the C the IR came from (informational)
; @origin / @generated          provenance (informational)
```

A test ID is `<repo-relative path>::<check>`, e.g. `tests/e2e/O0/calls/varargs.ll::run`.

| Check | Every file? | What must match |
| --- | --- | --- |
| `roundtrip` | yes | `opt -S in.ll` with no passes: our printed text is **byte-identical** to LLVM's. Tests the parser and printer. |
| `opt` | if `@opt` | `opt <args> -S`: both outputs canonicalized via `llvm-as \| llvm-dis` (so value numbering etc. can't cause false failures), then identical. Our output must also pass LLVM's verifier. |
| `opt` (`@opt-files` lines) | if `@opt-files` | The same, run in a fresh scratch directory, and every file opt writes there must be **byte-identical** to the files LLVM's opt writes (see "Tool runs that write files"). |
| `analysis` | if `@analysis` | `opt <args> -disable-output in.ll`: exit status 0, and stdout and stderr **byte-identical** to LLVM's (see below). |
| `error` | if `@error` | `opt <args> -disable-output in.ll` **fails** (nonzero exit, like LLVM) and stderr is byte-identical to LLVM's after two normalizations (see below). A file with `@error` has no `::roundtrip`. |
| `isel-ir` | if `@llc` | The IR that reaches instruction selection, `llc <args> -stop-before=x86-isel`. Input is LLVM's opt output, so this is isolated from `opt`. Canonicalized and identical. |
| `run` | if `@llc` | Full pipeline with *our* tools (our opt if `@opt`, then our llc), linked by clang with `-no-pie`, executed: stdout and exit code identical to the LLVM-built program. |
| `link` | LTO tests | See "Multi-module (LTO) tests" below. |

Outcomes: `pass`, `fail`, or `invalid`. `invalid` means LLVM itself fails on the test, so the test is broken.

### Multi-module (LTO) tests (`::link`, and `::opt` / `::run` on the linked program)

Whole-program optimization is LLVM's full LTO: every translation unit goes through the pre-link pipeline, the
modules are linked, and the post-link pipeline runs on the result (docs/plan.md, decision 6). A multi-module test is a
**directory** containing a manifest `test.lto` plus its modules; the test ID's path is the directory
(`tests/lto/split/sieve::opt`). The manifest uses the same directive syntax:

```llvm
; @modules: main.ll sieve.ll        link order (required); paths relative to the directory (Inputs/x.ll is fine)
; @link: -only-needed              extra llvm-link arguments (optional)
; @opt: -passes='internalize,lto<O2>' -internalize-public-api-list=main     the post-link pipeline (repeatable)
; @llc: -O2                         enables ::run
; @source / @origin / @generated    provenance (informational)
```

The modules are ordinary test files as well: each has its own `::roundtrip`, and a C-generated module carries the
pre-link pipeline as its `@opt` line (`-passes='lto-pre-link<O2>'`), so the pre-link pipeline is an ordinary `::opt`
check of that file.

| Check | When | What must match |
| --- | --- | --- |
| `link` | always | `llvm-link <@link> -S <modules>`, run in a scratch directory on relative names. Inputs: LLVM's `opt` output of each module's first `@opt` (its pre-link pipeline), or the module itself if it has none. Canonicalized, identical. |
| `opt` | if `@opt` | `opt <args> -S` on **LLVM's** linked module (isolated from `::link`, like `::isel-ir`). Canonicalized, identical. |
| `run` | if `@llc` | Everything with our tools: pre-link `opt` per module, our `llvm-link`, our `opt <@opt>`, our `llc`, then clang links and runs. Same stdout and exit code as the LLVM-built program. |

Why the post-link line is `internalize,lto<O2>` with `-internalize-public-api-list=main`: a linker doing full LTO for
an executable tells LLVM which symbols are visible outside the IR (only `main` here) and internalizes the rest
(lib/LTO/LTO.cpp, `runRegularLTO`) before it runs `lto<O2>`; `opt -passes=lto<O2>` alone keeps every external
symbol, so cross-module inlining could never delete the callee. Clang's `-O2 -flto` is
`clang -O2 -flto -Xclang -disable-llvm-passes` followed by `lto-pre-link<O2>` (verified on the corpus: identical
IR except two module flags, `ThinLTO` and `EnableSplitLTOUnit`, and the module summary clang appends when writing
LTO output; the summary is ignored by full LTO and our parser has no summary support).

Where they come from: `tests/lto/<area>/<name>/` from C (`./harness/run from-c tests/lto/src/<area>/<name>/`: a
directory of at least two `.c` translation units plus headers, optional `cflags` file with extra clang flags such as
`-g`; validated like every C test, compiled all together), `tests/lto/link/*` hand-written IR for linker features,
and `tests/imported/llvm/Linker/<test>[.runN]/` from LLVM's own linker tests (`./harness/run import-llvm Linker`: one
directory per usable `llvm-link` RUN line, inputs `%s`, `%p/Inputs/*.ll`, `%t` files made by `llvm-as` from those
or from `echo "..." | llvm-as`; skipped RUN lines are listed in its `SKIPPED.md`). `bisect` on an LTO test bisects
the post-link pipeline on LLVM's linked module.

### Tool runs that write files (`@opt-files`)

Some passes write files into opt's working directory: GCOVProfiling writes `<compile unit>.gcno` (or the name an
`!llvm.gcov` node gives), the Instrumentor its runtime stubs. An `@opt-files` line is an `@opt` line (it belongs to
`::opt`, and everything that reads `@opt` lines sees it) whose tool runs go into a scratch cwd:

- LLVM's opt and ours each run in a fresh directory `/tmp/lrh-cwd/<16 hex digits>` (one fixed root, so every scratch
  path has the same length) that holds only a symlink `tests` -> `<repo>/tests`. The input is passed by its usual
  repo-relative path through that symlink, so `; ModuleID`, relative `-flag=tests/...` files and relative existence
  checks (GCOV's `getFilename` prefers a DIFile name that exists relative to the cwd) behave as in the repository.
  `-o` points outside the directory.
- Afterwards every file left in the directory (except the symlink; subdirectories included) is collected. In those
  files and in the output IR the scratch path is replaced by the same-length placeholder
  `/tmp/lrh-cwd/0000000000000000`: LLVM embeds the cwd (GCOV's gcda path `"<cwd>/a.gcda"` comes from
  `sys::fs::current_path`), and the same length keeps `[N x i8]` string types and length-prefixed binary records
  valid. LLVM's IR and files (base64) are cached under that normalization.
- Pass: the canonicalized IR is identical (as for `@opt`), the same set of file names was written, and each file is
  byte-identical. A mismatch reports the first differing offset and a diff: of the text for text files, of a
  hexdump for binary ones (a NUL byte or not UTF-8); artifacts `expected.file.<name>[.hex]`,
  `actual.file.<name>[.hex]`, `diff.file.<name>.txt`.
- `import-llvm` turns a RUN line whose oracle run creates files in its cwd into an `@opt-files` line (typically
  after a `mkdir -p %t && cd %t` RUN line, which is skipped as "not an opt invocation").

`sweep --files` runs a whole sweep that way (IR mode, whole files: not with `--analysis` or `--per-function`), so the
written files are compared over the corpus too; a plain sweep runs in the repository and leaves such files there.

### Analysis printers (`::analysis`)

An analysis is checked through LLVM's printer pass for it: `print<domtree>`, `print<postdomtree>`, `print<loops>`,
`print<cycles>`, `print<scalar-evolution>`, `print<memoryssa>`, `print<demanded-bits>`, `print<lazy-value-info>`,
`print<branch-prob>`, `print<block-freq>`, `print<access-info>`, `print<cost-model>`, `aa-eval`, … Printers write to
stderr. The `<args>` of an `@analysis` line are ordinary opt arguments and may contain transforms before the printer
(`-passes='require<domtree>,break-crit-edges,print<domtree>'`) and the flags that control what a printer prints
(`-aa-pipeline=basic-aa -passes=aa-eval -print-all-alias-modref-info`). The harness appends `-disable-output`, so no
IR is written and the transforms in the line are checked only through what the printers show.

Canonicalization: none. Printer output shows names the way the IR printer does (`%5`, `%entry`), so it already depends
on the implementation getting the IR exactly right. The one exception is `@analysis-unordered`, for printers that
iterate a map keyed by pointers (`print<demanded-bits>`; LLVM's own tests use `CHECK-DAG` for them): both outputs are
compared after sorting their lines. Per-function headers are sorted along with everything else there, so keep such
tests to lines that are unique on their own.

Determinism: LLVM's output is computed twice (once, then cached); if the runs differ, the test is `invalid`, with a
hint to use `@analysis-unordered` when only the order changed. Two runs can agree by chance, so when you write an
analysis test for a new printer, run LLVM's opt on it a few times yourself. `import-llvm` runs each printer line six
times and picks `@analysis`, `@analysis-unordered` or (when the content itself changes, e.g. printed addresses as in
`print<alias-sets>` or `print-callgraph`) skips it.

### Expected failures (`::error`)

For IR that LLVM rejects: the verifier's diagnostics (`opt` verifies its input unless `-disable-verify`, prints the
failed checks and `opt: in.ll: error: input module is broken!`, exits 1), `verify` passes that abort with
`LLVM ERROR: Broken module found, compilation aborted!`, and the like. The check runs
`opt <args> -disable-output in.ll`; both tools must exit nonzero and stderr must be identical after:

- the tool name at the start of a line, `<any path>/opt: `, becomes `opt: ` (LLVM prints its `argv[0]`);
- everything from a line starting `PLEASE submit a bug report` or `Stack dump:` on is dropped (the crash report
  `report_fatal_error` ends with; its addresses change from run to run). The exit status itself is not compared
  beyond being nonzero (an abort is 134, a plain error 1).

LLVM's stderr is computed twice; if the runs differ (the verifier prints metadata that has no slot as its address,
`<0x...>`), the test is `invalid`. `import-llvm` turns `not opt ...` and `not llvm-as ...` RUN lines into `@error`
lines (`llvm-as` lines become `opt -passes=verify`, which is the same parse + verify; a line without a pipeline gets
`-passes=verify`), and keeps only those that fail in the verifier: a failure that is a parse error
(`opt: file:line:col: error: ...`) is a parser test and is listed in `SKIPPED.md` instead. `llvm-as` lines that
succeed become `@analysis: -passes=verify` lines, so warnings on stderr (`warning: ignoring invalid debug info in
...`) are compared too.

## Corpus layout

```
tests/roundtrip/<area>/*.ll          hand-written IR for parser/printer work (roundtrip only)
tests/e2e/src/<area>/*.c             C programs (source of truth; not tests themselves)
tests/e2e/O0/<area>/*.ll             clang -O0 -Xclang -disable-O0-optnone; @llc -O0
tests/e2e/O2/<area>/*.ll             clang -O2;                              @llc -O2
tests/e2e/pipeline/<area>/*.ll       clang -O2 -Xclang -disable-llvm-passes; @opt -O2, @llc -O2
tests/e2e/O0-g/<area>/*.ll           clang -O0 -g -Xclang -disable-O0-optnone; @llc -O0
tests/e2e/pipeline-g/<area>/*.ll     clang -O2 -g -Xclang -disable-llvm-passes; @opt -O2, @llc -O2
tests/function/src/<area>/x.c + x.driver.c    same five configurations, with @driver
tests/analysis/<printer>/*.ll        hand-written IR for analysis printers; @analysis
tests/lto/src/<area>/<name>/*.c      multi-TU C programs (source of truth)
tests/lto/<area>/<name>/             one multi-module test: test.lto + one .ll per TU (@opt lto-pre-link<O2>)
tests/lto/link/<name>/               hand-written multi-module IR for linker features
tests/imported/llvm/Linker/<test>/   LLVM's linker tests, one directory per llvm-link RUN line
tests/imported/llvm/Transforms/<Pass>/*.ll    LLVM's regression tests, original paths kept; SKIPPED.md per dir
tests/imported/llvm/Analysis/<Dir>/*.ll       LLVM's analysis tests: @analysis for printer RUN lines, @opt for the rest
tests/imported/llvm/Instrumentation/<Dir>/*.ll  LLVM's instrumentation tests (sanitizers, coverage, profiling)
tests/imported/llvm/Verifier/*.ll    LLVM's verifier tests: @error for RUN lines expecting failure, @analysis for llvm-as
tests/perf/compile/<program>.ll      whole llvm-test-suite programs, one linked module each; @opt -O2, @perf (opt, opt -O2, llc -O0/-O2)
tests/perf/scaling/<shape>/n<N>.ll   synthetic IR of one shape at three sizes; @opt per pass, @perf (+ llc -O0/-O2 -mtriple), @perf-size
```

How `import-llvm` turns a RUN line into an `@opt` line: `opt … -S < %s | FileCheck` keeps the opt arguments;
`2>&1` is dropped (the check compares the IR; stderr is ignored); legacy pass flags (`-safe-stack`, `-structurizecfg`,
`-lowerswitch`, …, list in `harness/lrh/gen.py`) become `-passes=` when the line has none; `-flag=%S/Inputs/<file>`
(sample profiles, devirtualization summaries, IR2Vec vocabularies) points at a copy in the test's directory,
`-flag=tests/imported/llvm/<Dir>/Inputs/<file>`, a path relative to the repository, which is the tools' working
directory. `-flag=%S/<file>[,%S/<file>...]` (files next to the test, not `.ll`: the Instrumentor's JSON
configurations) points at copies the same way; when such a file is a list of further sibling file names, one per line
(`-instrumentor-read-config-paths-file`), those are copied too. `-flag=%t<suffix>` (an output file of the run,
`-instrumentor-write-config-file=%t.json`) becomes `-flag=lit-tmp<suffix>`, a file in the working directory; such a
line is kept only if it becomes an `@opt-files` line whose run really writes the file (otherwise it is listed in
`SKIPPED.md`). Lines that need other `%t` files, other tools, other targets, or `REQUIRES: asserts` are skipped. A line whose oracle run
creates files in its working directory (GCOVProfiling's `.gcno`, the Instrumentor's runtime stubs) becomes an
`@opt-files` line (see "Tool runs that write files"; only `Transforms/GCOVProfiling` and
`Instrumentation/Instrumentor` have been re-imported since this rule exists).
`llvm-profdata merge <inputs> [flags] -o %t<suffix>` lines (instrumentation, MemProf and sample profiles made from
text, YAML or raw inputs) are run at import time with LLVM 23.1.5's `llvm-profdata` (not in /opt/llvm-23.1.5:
`scripts/ensure-llvm-profdata.sh` extracts it once from the official release, whose `opt` is byte-identical to ours),
and the result is stored next to the test as `Inputs/<first input's stem>[.<hash of the flags>].profdata`; the later
RUN lines read that file instead of `%t<suffix>` (opt's `-pgo-test-profile-file`, `-profile-file`,
`memprof-use<profile-filename=...>` accept only the indexed format, never the text one). A `-passes=` pipeline may
name such inputs in pass parameters (`memprof-use<profile-filename=%S/Inputs/x>`). A test starting with
`[rm -rf %t &&] split-file %s %t` is cut into its parts: every IR part that RUN lines read (`opt < %t/x.ll`) becomes a
test (named like the source if it is the only one, else `<source stem>.<part stem>.ll`, `@origin` says which part);
the other parts can be `llvm-profdata merge` inputs (generated profiles are then named
`Inputs/<source stem>.<part stem>.profdata`). `REQUIRES: zlib` is accepted (the release build has zlib).
Lines with `-pass-remarks*` flags are skipped (diagnostic output) unless `import-llvm --remarks` is given: then a line
that prints remarks to stderr (not `-pass-remarks-output`) becomes an `@analysis` line keeping the remark flags, so
the check compares the remark text. (Imported so far with only the remark lines kept: the directories with remark
tests under Transforms/, 2026-12.)
Every kept line is run through LLVM's opt first; one that fails is listed in `SKIPPED.md` as `oracle fails`.
Re-importing a directory imported before these rules existed can add `@opt` lines to files already in a `passing.txt`.

The two `-g` configurations are the only real clang debug info in the corpus (`#dbg_declare`/`#dbg_value` records,
DILocations with key-instruction atoms, which clang 23 emits by default); everything else with debug info is
LLVM's own tests or synthetic `debugify` output. Both add `-fdebug-compilation-dir=.`, so the DICompileUnit's
`directory:` is `.` and not the path of the checkout (worktrees generate identical files). `from-c` without `--force`
generates only the configurations whose file is missing, so a configuration added later leaves the others alone.

The `.ll` files in `O0/`, `O2/`, `pipeline/`, `O0-g/`, `pipeline-g/`, `imported/` and `perf/` are generated (`perf/` by `gen-perf`). Regenerate them, never edit them by hand.

## Commands

```bash
./harness/run check --impl rust                          # everything; enforces the ratchet
./harness/run check --impl rust --unit L1.sroa           # a unit's exit tests; reports COMPLETE or not
./harness/run check --impl rust 'tests/e2e/O0/calls/*'   # by glob (path or test ID; * matches /)
./harness/run check --impl rust --ratchet-only           # only tests already in passing.txt (fast)
./harness/run check --impl rust --update                 # record newly passing tests in passing.txt
./harness/run check --impl rust -v                       # print failure details
./harness/run show tests/e2e/O0/calls/varargs.ll --impl rust     # one file (or one ::check), full details
./harness/run bisect tests/e2e/pipeline/misc/sieve.ll --impl rust  # first pass where an @opt pipeline diverges
./harness/run status                                     # unit x implementation scoreboard (runs nothing)
./harness/run jobs [--watch 1]                           # machine-wide job slots in use (see Job slots)
./harness/run sweep --impl rust --passes sroa            # one pipeline over the whole corpus, vs LLVM (see Sweeps)
./harness/run check --impl llvm                          # self-test: LLVM against itself; finds invalid tests

./harness/run from-c tests/e2e/src/<area>/x.c            # C -> five .ll tests (O0, O2, pipeline, O0-g, pipeline-g)
./harness/run import-llvm Transforms/LICM                # import LLVM's tests for a pass
./harness/run import-llvm Analysis/ScalarEvolution       # or for an analysis (printer RUN lines become @analysis)
./harness/run import-llvm Verifier                       # LLVM's verifier tests (`not opt`/`not llvm-as` -> @error)
./harness/run import-test-suite SingleSource/UnitTests   # import llvm-test-suite programs

./harness/run perf --impl rust                           # compile-time report vs LLVM, ~25 s (see Performance)
./harness/run perf --impl rust --instr                   # plus exact instruction counts (valgrind; slow, cached)
./harness/run perf --impl rust,zig 'tests/perf/scaling/allocas/*'   # several impls side by side, some benchmarks
./harness/run gen-perf                                   # regenerate tests/perf
```

`check` runs `impl/<lang>/build.sh` first (skip with `--no-build`), then the checks in `-j` worker processes (default:
all cores), every tool run holding one of the machine-wide job slots (see Job slots). Timing, 16 cores, warm oracle cache: the goose ratchet (`--ratchet-only`, ~10700 checks) takes 10-20 s and
the whole goose check (`--update`, ~16500) under a minute; with a cold cache (after a cache wipe, or where many
outputs changed) under a minute too. The build is usually the larger part (goose ~2 min from scratch), and both scale
with how loaded the machine is (other agents' sweeps). For every failing check it writes artifacts to
`.harness-out/<impl>/<test path>/<check>/`: `message.txt`, `expected.ll` and `actual.ll` (canonicalized), `diff.txt`,
`input.ll`, `out.s`, `expected.stdout` and `actual.stdout`, `stderr.txt`; for `::analysis`, `args.txt`,
`expected.stderr`, `actual.stderr`, `diff.stderr.txt` (and the same for stdout if it differs).

`from-c` rejects programs that are nondeterministic, time out (10 s), or behave differently between clang `-O0`,
`-O2` and `-O1 -fsanitize=address,undefined`, because that indicates UB and the test would be meaningless.

## Timeouts

Our tools (`impl/<lang>/bin/opt`, `llc`, in `check` and `sweep`) are limited by **CPU time** (user+sys), not wall
time: 240 CPU seconds per invocation in `check` (`LRH_CPU_LIMIT=<s>` overrides it), `--timeout` (default 60) in
`sweep`. CPU time barely changes with machine load, so a slow but correct input passes or times out the same way at
load 1 and at load 40; a wall-clock limit made such tests flap. The limit is `RLIMIT_CPU`, set before the tool starts
and inherited by anything it starts (SIGXCPU at the limit, SIGKILL 5 s later). A **wall-clock backstop** of 4x the
limit (960 s in `check`) kills a tool that hangs without computing (sleep, deadlock, blocked read). The tool runs in
its own process group; a timeout kills the whole group. Messages say which limit hit, distinct from a failure:
`opt timeout (cpu 240s)` or `opt timeout (wall 960s; cpu 3s used)` instead of `opt exited with N`; `sweep` groups
them under `[timeout (cpu 60s)]`.

A ratchet test (in `passing.txt`) that times out is **retried once** before it counts as a regression (`retrying N
timed-out ratchet test(s) once`). A test that times out twice is a real regression: something got slower.
`check` also lists newly passing tests whose slowest tool run used more than half the CPU limit (they are still
recorded): a modest slowdown would turn them into regressions, so speed them up or keep an eye on them.

LLVM's own tools (the oracle side, and `--impl llvm`), clang, and the compiled test programs (10 s) keep plain
wall-clock limits; `perf` has no limit.

## Job slots (a machine-wide limit shared by all harness instances)

Several agents share one machine, and each `check`/`sweep` defaults to `-j` = all cores; without a shared limit six
of them put the load at ~200, which makes every check slow and CPU-time limits and `perf` numbers noisy. So, like
make's jobserver, every harness process takes a **job slot** around each process it starts: our tools
(`proc.run_limited`), LLVM's tools on the oracle side, clang, valgrind and the compiled test programs (`proc.run`).
There are `LRH_MAX_JOBS` slots (default: `nproc`; `0` turns the limit off), so all harness instances on the machine
together run about one tool per core; `-j` still bounds a single instance (how many workers it has queueing for
slots). `impl/<lang>/build.sh` and `git` don't take a slot (a build runs its own parallel jobs).

- **Mechanism:** a slot is a file `/tmp/lrh-jobs/slot-<i>` (`i < LRH_MAX_JOBS`; `LRH_JOBS_DIR` moves the directory)
  held with `flock`. `/tmp` and not `/persistent`, because the limit is per machine and `/persistent` is shared with
  workspaces on other machines. Each thread opens its own descriptors, since flock locks belong to the open file
  description. Waiting is polling (2-50 ms, randomized); an uncontended slot costs a few syscalls.
- **No deadlocks, no leaks:** a thread never waits for a slot while holding one (a nested acquire is a no-op), and the
  kernel releases a flock when its process dies, so a killed harness (Ctrl-C, SIGKILL) frees its slots at once.
  The time spent waiting for a slot is not counted against any timeout: the slot is taken before the tool starts.
  If the harness dies while a tool runs, the orphaned tool no longer holds a slot.
- **`perf`** takes **two slots per timed run** (its own and an idle one), so while it times, the machine stays at
  about half load (where CPU time is within a few percent of a solo run; it grows once both hyperthreads of a core
  are busy). With the default `-j` (half the cores) a running `perf` therefore holds all slots, and other agents'
  checks wait for the ~10-30 s it takes; that is the price of usable numbers. Multi-slot requests are gathered one
  slot at a time under a machine-wide `gather` lock (one gatherer at a time), so they can't deadlock and aren't
  starved by single-slot takers. `--instr` (valgrind) runs take one slot: instruction counts don't depend on load.
- `./harness/run jobs` prints how many slots are held right now and the load; `--watch 1` repeats it every second.

Measured (16 cores, other agents also busy; `procs_running` sampled every 0.5 s, 2026-11-13):

| Scenario | runnable tasks, mean / max | wall |
| --- | --- | --- |
| 3 x goose `--ratchet-only` at once, `LRH_MAX_JOBS=0` (no limit) | 54 / 100, 49 / 85 | 122 s, 112 s |
| the same with job slots | 28 / 59, 21 / 48 | 172 s, 120 s |
| `perf --impl llvm 'tests/perf/compile/*'` during 2 goose ratchets, no limit | 50-53 / 71 | 15 s; LLVM CPU +13-20% |
| the same with job slots | 23-26 / 39 | 9-10 s; LLVM CPU +0-5% |

(The "LLVM CPU" column is the summed minimum CPU time over the 12 benchmarks against the same run on the quiet
machine, 20.9-22.2 s.) Wall time for checks is about the same either way (the work is CPU-bound and the machine is
saturated in both cases; the 172 s run overlapped other agents' load); what the slots buy is a load near the core
count instead of several times it, steadier CPU times under the CPU limits, and `perf` numbers that mean something.

## Sweeps (one pipeline over the whole corpus; report only)

A unit's exit tests are a few hundred files written for that pass. Running the pass over *every* file the
implementation can parse and print and comparing with LLVM finds many bugs they miss (wrong results on IR the pass's
own tests never contain, shared ValueTracking/printer bugs). `sweep` does that:

```bash
./harness/run sweep --impl rust --passes sroa                          # IR mode: like ::opt
./harness/run sweep --impl rust --passes 'function(loop-mssa(licm))' 'tests/imported/*'   # only some files
./harness/run sweep --impl rust --passes 'print<scalar-evolution>' --analysis           # like ::analysis
./harness/run sweep --impl rust --passes 'print<demanded-bits>' --unordered             # like @analysis-unordered
./harness/run sweep --impl rust --passes aa-eval --analysis --extra='-aa-pipeline=basic-aa -print-all-alias-modref-info'
./harness/run sweep --impl rust --extra=-O2                             # no --passes: any opt arguments
./harness/run sweep --impl llvm --passes sroa                          # self-test: everything identical
./harness/run sweep --impl rust --passes instcombine --per-function    # one module per defined function (below)
./harness/run sweep --impl rust --passes instcombine --with-test-flags # plus each file's own -mtriple/-mattr/... (below)
./harness/run sweep --impl rust --passes insert-gcov-profiling --files # scratch cwd; written files compared too
```

Files: by default every file whose `::roundtrip` is in `impl/<lang>/passing.txt` (for `--impl llvm`, and with
`--all-files`, every corpus file), except the big `tests/perf/` files; globs restrict the set (and can select
`tests/perf/` files). For each file it runs `opt <args> -S` (IR mode) or `opt <args> -disable-output`
(`--analysis`) with LLVM (cached in the oracle cache) and with the implementation, in parallel (`-j`), and compares
exactly like the `::opt` check (both canonicalized through `llvm-as | llvm-dis`, ours must pass the verifier) or the
`::analysis` check (exit status, stdout and stderr byte-identical; sorted lines with `--unordered`). Outcomes:

| Outcome | Meaning |
| --- | --- |
| `identical` | same output |
| `differs` | **silent mismatch**: our opt exited 0 with different output. The worst kind; listed first, fix these first |
| `bad-ir` | also silent: our opt exited 0 but its output fails `llvm-as` (parser or verifier) |
| `failed` | loud: nonzero exit, crash or timeout (`--timeout`, default 60 CPU seconds; see Timeouts). Grouped by the first error line (file name and line numbers taken out), most frequent first |
| `llvm-failed` | LLVM's opt itself fails on the file with these arguments (or, in analysis mode, prints different output on two runs): skipped |

Artifacts go to `.harness-out/sweep/<impl>/<args>/` (replaced on every run of the same arguments): `results.tsv`
(status, file, error group for every file), `summary.json` (counts, silent mismatches, failure groups with all their
files), and `<test path>/` for every non-identical file with `message.txt` and the same files `check` writes
(`expected.ll`, `actual.ll`, `diff.txt`, `stderr.txt`, `expected.stderr`, …). `-v` prints the diff of each silent
mismatch. `sweep` never touches `passing.txt` and exits 0; it is a report. A full sweep of ~7800 files takes well
under a minute on 16 cores once LLVM's outputs are cached. Expected before finishing a pass unit (see the `port-pass`
skill): no silent mismatches, or ones that are understood and written down in `NOTES.md`.

### `--per-function`

A file is one comparison, and an implementation stops at the first construct it hasn't ported, so a whole-file sweep
compares only the files whose *every* function is supported. `--per-function` cuts each selected file into one module
per defined function and compares every piece on its own, so the supported functions of a file still get compared
(InstCombine on the corpus: ~7700 files become ~70000 functions). Everything else is as above (same file selection,
IR or `--analysis` mode, outcomes, failure groups), counted per function:

- **Splitting**: `llvm-extract --keep-const-init --func=<name>` on the file. The piece keeps the function, declarations
  of what it calls (other functions become declarations; calls between functions are fine), the globals it
  references (initializers only of constants), the metadata it uses, attributes, datalayout and triple. Unnamed
  functions (`@0`) cannot be named for llvm-extract, so for those the file first goes through
  `opt -passes=name-anon-globals` (the piece then calls them `@anon.<hash>.<n>`).
- **Each piece is a new input, not a slice of the old output.** llvm-extract changes linkage (internal/private become
  external `hidden`, linkonce becomes weak), drops module inline asm, unreferenced globals and non-constant
  initializers. LLVM and the implementation both run on the same piece, so the comparison stays exact, but the
  result is not the function's part of the whole-file output: anything that depends on other function bodies or on
  linkage (inlining, IPSCCP, globalopt, function-attrs of callers, dead-function removal) sees a different module.
  For module and CGSCC passes a per-function sweep is still a valid comparison, just on less interesting inputs.
- The piece is run as `input.ll` in a temporary directory with the cwd there, so outputs don't contain paths.
- `llvm-failed` also covers pieces llvm-extract can't make valid (aliases whose type no longer fits, `llvm.localrecover`
  of a function that became a declaration; a handful in the corpus) and files LLVM can't parse.
- Splitting and LLVM's results on every piece are cached in the oracle cache. The first InstCombine sweep over the
  corpus takes ~10 minutes on 16 cores; after that ~1 minute plus the implementation's own time (worker processes,
  `-j`).

Artifacts go to `.harness-out/sweep/<impl>/per-function_<args>/`: `results.tsv` has four columns (status, file,
function as `@name`, error group), `summary.json` lists silent mismatches and failure groups as `<file> @<function>`,
and every non-identical function has `<test path>/<n>-<function>/` (`n` = its position among the file's
definitions) with `input.ll` (the piece; reproduce with `opt <args> -S input.ll` in that directory), `message.txt`
and the usual `expected.ll`, `actual.ll`, `diff.txt`, `stderr.txt`. A whole-file and a per-function sweep of the same
arguments don't overwrite each other.

### `--with-test-flags`

A sweep runs every file with only the sweep's arguments, so a module without a `target triple` gets no target and
code behind `-mtriple`/`-mattr`/`-mcpu` (TTI hooks such as X86 intrinsic folds, cost models) or behind a pass
`cl::opt` is never exercised: those tests set it on their RUN line. `--with-test-flags` runs each file once per
distinct *flag set* of its own directives and reports one outcome per (file, flag set) (per (function, flag set)
with `--per-function`; works with `--analysis` too):

- **Which directives**: every `@opt`, `@analysis` and `@analysis-unordered` of the file (in IR and in analysis mode
  alike: the flags describe the context the module is meant to be compiled in). Each directive gives one flag set;
  identical sets are run once. A file without directives, or whose directives carry no flags, is run once without
  flags (as in a plain sweep). Files are not run additionally without their flags; a plain sweep does that.
- **Which flags are carried**: everything except the pipeline and the output mode, which the sweep supplies:
  `-passes`/`--passes`/`-p` (also `-passes X`), `-O0`…`-O3`/`-Os`/`-Oz`, `-S`, `-o`, `-disable-output`, `-f`, and the
  pass-selection/debug-output flags `-opt-bisect-limit`, `-run-twice`, `-debug-pass-manager`, `-print-after-all`,
  `-print-before-all`, `-print-changed`, `-time-passes`. So `-mtriple`, `-mattr`, `-mcpu`, `-data-layout`,
  `-aa-pipeline`, `-disable-builtin`, `-verify-*` and every pass `cl::opt` are carried, in their original order and
  spelling (`-mtriple x86_64` stays two tokens). An option the sweep's own arguments already set (`--extra=-mattr=…`)
  is not taken from the test (no duplicate options).
- The flags are appended after the sweep's arguments. An implementation that doesn't support one of them must fail
  loudly; such runs show up as a `failed` group (e.g. "unknown option -cost-kind"), not as mismatches.
- Over the corpus: ~7800 files give ~10000 runs (most files have one set; cost-model tests up to 16), ~1300 distinct
  flag sets. LLVM's results are cached per argument string, so the first such sweep runs LLVM again on the files
  that have flags.

Artifacts go to `.harness-out/sweep/<impl>/[per-function_]with-test-flags_<args>/`; `results.tsv` gets a flags
column after the file (empty = no flags), `summary.json` and the printed lists show `<file> [<flags>]`, and the
artifact directory of a non-identical run is `<test path>/with-<flags slug>/` (then `<n>-<function>/` per
function); its `message.txt` starts with the flags. To reproduce: `opt <sweep args> <flags> -S <file>`.

## Fuzzing (random inputs; report only)

The corpus and sweeps only show inputs someone wrote or imported. `scripts/fuzz/run.py` (Python, standard library;
uses `harness/lrh/proc.py` for job slots and CPU limits) makes random inputs, runs LLVM's opt and an
implementation's opt on them, and compares like `::opt` (both outputs through `llvm-as | llvm-dis`):

```bash
scripts/fuzz/run.py fuzz --impl jai --count 3000 --seed 1000 -j 8 --out /tmp/<task>/f1   # c, stress, lto in turn
scripts/fuzz/run.py fuzz --gen c --count 500 --singles 5 --out /tmp/<task>/f2           # only C, 5 single passes each
scripts/fuzz/run.py recheck /tmp/<task>/f1 --impl jai          # after a fix: rerun every kept comparison
scripts/fuzz/run.py reduce --bisect /tmp/<task>/f1/c-1087/0 --opt /tmp/<task>/opt-copy   # narrow + llvm-reduce
```

- **Inputs** (`--gen`, one seed per input, reproducible): `c` = `scripts/fuzz/gen_c.py SEED`, a csmith-like random C
  program that is UB-free by construction (wrapping unsigned arithmetic, `safe_*` helpers for signed arithmetic,
  masked shifts, guarded division, `% N` array indices, pointers only to live locals and globals, bounded loops, an
  acyclic call graph; checked: 400 seeds give identical output at -O0, -O2 and under ASan+UBSan), compiled by clang
  like the corpus's `pipeline`, `pipeline-g` or `O0` configuration; `stress` = `llvm-stress` (built from the
  assertions tree by `impl/jai/tools/build_llvm_assert.sh`, installed as
  `/persistent/llvm-rewrite/llvm-23.1.5-assert/bin/llvm-stress`), half with the x86-64 triple; `lto` = two
  translation units (`gen_c.py SEED --lto DIR`), each compared under `lto-pre-link<O2>`, then LLVM's two outputs
  linked and compared under `internalize,lto<O2>` with `-internalize-public-api-list=main` (as `::opt` of an LTO test).
  `c2` and `lto2` are the same with `gen_c.py --rich`: bit-manipulation builtins, rotate idioms, min/max/abs and
  saturation idioms, floating point (converted back through a clamp) and struct copies. `c3` and `lto3` use
  `gen_c.py --kernels` (`--rich` plus loops over the global arrays: reductions, element-wise and conditional updates,
  fills and copies, reverse, strided and early-exit loops, runtime trip counts; for the vectorizers, LoopIdiom and
  IndVars; checked like the others: 400 seeds identical at -O0 and under ASan+UBSan at -O2). `--gen` defaults to
  `c,stress,lto`; a seed gives the same program with each generator version as long as gen_c.py's default output is
  kept stable (new constructs go behind a flag).
- **Option-space inputs** (`scripts/fuzz/cl_opts.py` reads PassRegistry.def and the pass's LLVM sources:
  `cl_opts.py table instcombine` lists what it found): `popt` = an llvm-stress input, each comparison one random
  pass the implementation accepts, with random textual parameters (`simplifycfg<bonus-inst-threshold=3;...>`),
  random values for 0-4 of the cl::opts declared in the .cpp files implementing it (plus the analyses it leans on:
  SCEV, LAA, MemorySSA, InlineCost, ...) and, for target-dependent passes on x86 inputs, a random `-mcpu`/`-mattr`;
  `corpus` = a random `::opt` test from the implementation's passing.txt, one of its `@opt` lines plus random
  cl::opts of the passes it names, or with its functions' `"target-cpu"` rewritten to a random CPU; `cvec` =
  `scripts/fuzz/gen_vec.py SEED` (vector/floating-point kernels: element-wise loops over float, double, _Float16
  and narrow integers, reductions, widening integer idioms, complex arithmetic, predicated and reversed loops,
  early-exit searches, struct-of-floats, SLP groups, vector extensions with shuffles), compiled with random
  fast-math flags and `-march` variants (AVX512, AVX512-FP16, Atom, ...), compared under `-O2`, `-O3` and random
  vectorizer-neighbourhood single passes with random cl::opts. An `unsupported option` loud failure is a cl::opt
  the implementation doesn't parse yet.
- **Pipelines**: C inputs under `-O1`, `-O2`, `-O3`, plus `--singles` (default 3) random single passes from a list
  of ~60 on a mid-pipeline input (LLVM's `opt -O2 -opt-bisect-limit=K`, random K); llvm-stress inputs under `-O2`
  plus the single passes on the raw input.
- **Outcomes** as in a sweep: identical, differs, bad-ir, loud, llvm-failed. Only non-identical comparisons are kept
  (`OUT/<gen>-<seed>/<n>/`: `input.ll`, `args.txt`, `expected.ll`, `actual.ll`, `diff.txt`, `stderr.txt`); cases
  with only identical results are deleted, so the output directory stays small. `OUT/summary.txt` has the counts
  per (generator, pipeline) and the mismatch and failure groups (by the first differing line, names blurred).
- **Reduction**: `reduce DIR` runs `llvm-reduce` with `run.py interesting` as the test (LLVM's opt succeeds, ours
  exits 0, and the canonical outputs still differ, or with `--want bad-ir` ours doesn't assemble; `--match REGEX`
  pins the diff to one bug). `--bisect` first finds the first pass after which the outputs differ (binary search
  over `-opt-bisect-limit` on both tools) and, when running that pass alone (as the pipeline spells it, e.g.
  `instcombine<max-iterations=1;no-verify-fixpoint>`, wrapped in `function(...)`/`loop(...)`/`cgscc(...)` as
  needed) on LLVM's output before it reproduces the mismatch, reduces that much smaller case in `DIR/bisect/0/`.
  It doesn't always reproduce: the pass may depend on state the text doesn't carry (use-list order, cached
  analyses, a constant that prints like another but isn't uniqued with it); then the whole pipeline is reduced.
  Pass `--opt` a copy of your binary while you keep rebuilding, or the test changes under llvm-reduce.
- Turn each distinct root cause into a test (`tests/pass/<pass>/` for one pass, `tests/fuzz/` for a pipeline;
  skill `write-test`) with the reduced input and its `@opt` line.

## Real programs: llvm-test-suite as IR (report only)

The corpus has four whole programs (`tests/perf/compile/`); real code keeps finding bugs that unit tests and random
programs miss (C++ EH, debug info at scale, big inlining decisions). `scripts/fuzz/testsuite.py` compiles every
llvm-test-suite program to IR once and sweeps an implementation's opt against LLVM's over it, like `::opt`
(outputs canonicalized through `llvm-as | llvm-dis`, ours under a CPU limit). The inputs live **outside** the
repository, in `/persistent/llvm-rewrite/test-suite-ir/` (~3.6 GB; safe to delete, `build` regenerates it in ~10
minutes at `-j 6`):

```bash
scripts/fuzz/testsuite.py build                                    # the IR set (skips programs already built)
scripts/fuzz/testsuite.py sweep --opt /tmp/<task>/opt-copy --out /tmp/<task>/s1 -j 6 \
    --pipelines O2,O3,thinlto,O2-g,O2-O0g,O2-linked,lto,singles   # ~30000 comparisons, ~25 min (optimized jai build)
scripts/fuzz/run.py recheck /tmp/<task>/s1 --opt <new copy>       # after a fix: rerun the kept mismatches
scripts/fuzz/run.py reduce --bisect --opt <copy> /tmp/<task>/s1/<case>/<n>   # narrow to one pass, llvm-reduce
```

- **Programs**: `scripts/fuzz/testsuite_programs.py` evaluates the test-suite's `CMakeLists.txt` (a small CMake
  interpreter: if/else with x86-64 Linux clang settings, `list(APPEND CFLAGS ...)`, `llvm_singlesource`,
  `llvm_multisource`, `set_property(... C_STANDARD)`; every `*.c` of gcc-c-torture is a program). 2130 programs, 3912
  translation units, C and C++. Programs clang rejects are retried with permissive flags (`-std=gnu89` and
  `-Wno-error=` for old C, `-std=gnu++98` for old C++) and otherwise dropped; 2084 build (`programs.tsv` lists every
  program, its status and flags; the dropped ones are 44 gcc-torture tests using GCC extensions and ALAC).
- **Layout**: `<config>/<program>/<tu>.ll` per translation unit for `pipeline` (`clang -O2 -Xclang
  -disable-llvm-passes`), `pipeline-g` (plus `-g -fdebug-compilation-dir=.`) and `O0-g` (`-O0 -g -Xclang
  -disable-O0-optnone`), plus `linked.ll` (llvm-link) for the 153 multi-TU programs; `lto/<program>/linked.ll` =
  LLVM's `lto-pre-link<O2>` of every TU, linked (the post-link input); `mid/<program>/{mid,prevec}.ll` = LLVM's
  `-O2` on the program stopped by `-opt-bisect-limit` halfway / just before the first `loop-vectorize` (inputs for
  single passes).
- **Pipelines** (`--pipelines`): `O2`, `O3`, `thinlto` (`default<O2>`, `default<O3>`, `thinlto-pre-link<O2>` per
  pipeline TU), `O2-g`, `O2-O0g` (`default<O2>` on the `-g` TUs), `O2-linked` (whole multi-TU programs), `lto`
  (`internalize,lto<O2>` with `-internalize-public-api-list=main` on `lto/`), `singles` (`instcombine`, `gvn`,
  `inline` on `mid.ll`; `loop-vectorize`, `slp-vectorizer` on `prevec.ll`), `O1` (per pipeline TU; LLVM 23 rejects `default<Os>`/`<Oz>`),
  `singles2` (21 more passes of the -O2 pipeline on `mid.ll`: sroa, simplifycfg, early-cse, jump-threading, licm,
  indvars, loop-unroll, unswitch, dse, memcpyopt, sccp, ipsccp, globalopt, function-attrs, newgvn, ...).
- **Output**: `OUT/results.tsv` (status, input, arguments, group, our CPU s, LLVM's CPU s), `OUT/summary.txt`
  (counts per pipeline, mismatch and loud-failure groups, timing outliers: our CPU > 5x LLVM's and > 2 s), and the
  `run.py` layout for every non-identical comparison (`OUT/<input path with ~>/<n>/`). A rerun into the same `OUT`
  skips comparisons already in `results.tsv`. Use one sweep at a time on the shared machine and run
  `scripts/prune-oracle-cache.sh` afterwards if you also swept the corpus.
- **Other IR**: `sweep --dir IRDIR --args="-passes='default<O2>';-O3"` sweeps every `.ll` under any directory the
  same way (e.g. the test-suite compiled with other flags by `impl/jai/tools/testsuite_loud.py compile`).
- Turn each root cause into a `tests/pass/<pass>/` test with the reduced input (skill `write-test`).

## Performance (compile time; report only)

`./harness/run perf --impl <lang>[,<lang>…]` measures how fast our tools are compared with LLVM's. It never fails and
doesn't touch `passing.txt`; correctness is still `check`'s job. Every `; @perf: <tool> <args>` line in `tests/perf/`
is one benchmark: `opt` alone is parse + print, `opt -O2` or `opt -passes=…` times a pipeline, `llc -O2` times the
backend on LLVM's `opt` output for the file's first `@opt`.

| Column | Meaning |
| --- | --- |
| `llvm cpu s` | LLVM's CPU time (user + system), the minimum over the runs |
| `cpu` | our CPU time ÷ LLVM's |
| `rss` | our peak resident memory ÷ LLVM's (max over the runs; never under valgrind) |
| `instr` | only with `--instr`: our executed instructions ÷ LLVM's (see below) |
| `Δprev` | change in our ratio to LLVM since the previous `perf` run of this implementation (from the history); `=` within the noise (10% for cpu, 0.05% for instr) |
| `ok` | whether we pass the correctness check for that output (`::roundtrip` or `::opt`, from `passing.txt`); `-` if none |

Below the table: the geometric mean of the ratios, and for `tests/perf/scaling/` a fitted exponent k (cost ~ n^k,
over three sizes, after subtracting the cost of the same command on an empty module). A k well above LLVM's means an
algorithm with worse complexity than LLVM's, even when the absolute numbers are still small. `(k)` in parentheses
means there was too little work above process startup to measure. LLVM's own k isn't always 1 (e.g. `-O2` on many
sequential loops is about 2).

**Speed and noise.** Runs go in parallel on half the cores (`-j`), LLVM and implementations in the same batch, biggest
first, each holding two machine-wide job slots so that other harness instances can't load the machine past half
while it times (see Job slots); each benchmark repeats until it has about a second of samples (at most 15 runs, `--reps N` to fix it), and
the minimum counts. The whole corpus takes about 25 s (6 s for `tests/perf/compile/*` with stub implementations).
Measured with LLVM against itself: half the rows are within 3% of 1.00x, 90% within 10%, the worst about 20%. So
read single-row differences under ~15% as noise; the geomean is good to a few percent.

**Exact numbers: `--instr`.** Adds instructions executed, counted with `valgrind --tool=cachegrind` (the VM exposes
no hardware counters). Repeatable to the instruction, so it shows 1% differences, but valgrind is about 40 times
slower: a full run with a freshly built implementation takes several minutes. Counts are cached by (binary, args,
input), so LLVM's are paid once and an unchanged binary is free. With `--instr`, scaling exponents and `Δprev` use
instruction counts.

**How RSS is measured.** Each timed run goes through a tiny C helper (source in `harness/lrh/perf.py`, built once
with LLVM's clang into `.harness-out/perf/rss-helper-<hash>`) that forks the tool and reports the tool's own `wait4`
rusage: CPU time and `ru_maxrss`. Taking `wait4` directly from the harness doesn't work: Linux carries a process's
pre-exec memory high-water mark over `exec`, so a child forked from the ~160 MB harness Python process reports at
least 160 MB whatever it runs (before 2026-11, every row read ~1.00x because of this). The helper's floor is under
1 MB. `RUSAGE_CHILDREN` isn't used either: it's the maximum over all children, not this one.

**Per-implementation environment: `impl/<lang>/perf.env`.** Optional; `KEY=VALUE` lines (`#` comments, no quoting
or expansion). `perf` sets these variables for that implementation's `build.sh` and for every run it measures
(timed and valgrind), so all perf numbers of a run come from one binary. Instruction counts are cached with the
environment as part of the key. Use it for settings valgrind needs, e.g. goose's `GOOSE_STACK_RESERVE=128M` (its
~490 data stacks reserve 2 GB of address space each by default, more than valgrind gives a client). Note that a
build-time variable makes `check`'s next build rebuild with the default.

Results: `.harness-out/perf/<impl>.json`; every run is appended to `/persistent/llvm-rewrite/perf-history/<impl>.jsonl`
(with commit and dirty flag) unless `--no-history`.

## Performance of generated programs (runtime; report only)

`./harness/run perf --runtime --impl <lang>[,<lang>…] [globs]` measures how fast the programs our backend generates
run, against the same program built by LLVM. Like `perf` it never fails and never touches `passing.txt`.

- **What runs.** The single-module `::run` tests selected by the globs (default `tests/{e2e,function}/{O0,O2,pipeline}/*`;
  the `-g` copies and LTO tests are left out) whose `::run` the implementation passes. Each is built exactly as the
  `::run` check builds it: `opt <@opt>` if the test has one, `llc <@llc>`, `clang -no-pie -O1` links the `.s` (and the
  `@driver`) with `-lm`. Once with LLVM's opt+llc and once with the implementation's.
- **How it's timed.** Both binaries run with stdin/stdout on `/dev/null`, through the same `timed()` helper as compile-time
  `perf` (user+sys CPU of the program via the fork+wait4 helper, two job slots per run, half the cores in parallel).
  Each program repeats until it has about a second of samples (at least 3, at most 15 runs; `--reps N` fixes it); the
  minimum counts.
- **Report.** One block per `@opt`/`@llc` combination (`opt - | llc -O0`, `opt - | llc -O2`, `opt -O2 | llc -O2`): the worst 10
  programs by CPU ratio impl/LLVM (`--all` lists all), with rss ratio and `Δprev` (change since the previous runtime run,
  `=` within 10%), then the geometric mean (its `Δprev` is over the programs measured both times). Programs that run under 20 ms when built by LLVM are mostly process startup:
  they're excluded from the geomean and summarised on a separate `short programs` line.
- **Caching.** LLVM's binaries are cached under `<oracle cache>/runtime-bin/` (key: test text, `@opt`, `@llc`, driver),
  and their timings in the oracle cache (key: binary, CPU model, core count, repetition policy), so a rerun only builds
  and times the implementation's side. `--retime-llvm` ignores the cached timings, e.g. if the machine was busy when
  they were taken; the LLVM-vs-LLVM noise is the same as for compile-time `perf` (read single rows under ~15% as noise).
- **Output.** `.harness-out/perf/<impl>-runtime.json` (every row, plus a per-group summary) and a history line in
  `/persistent/llvm-rewrite/perf-history/<impl>-runtime.jsonl` unless `--no-history`.

A full jai run (780 programs, 16 cores) takes about 2.5 minutes with jai already built; LLVM's side is free on reruns.

## The CLI contract for our tools

`impl/<lang>/build.sh` must produce `impl/<lang>/bin/{opt,llc,llvm-link}`. The harness invokes them exactly like this
(the same command lines it uses for LLVM's tools):

```
opt <args> -S <in.ll> -o <out.ll>               # <args> empty = parse and print only (roundtrip)
llc <args> -stop-before=x86-isel <in.ll> -o <out>   # write the module as textual IR (LLVM writes MIR; either is accepted)
llc <args> <in.ll> -o <out.s>                   # AT&T assembly for x86_64-unknown-linux-gnu
opt <args> -opt-bisect-limit=<N> -S <in> -o <out>   # used by `bisect`; count passes exactly like LLVM
opt <args> -disable-output <in.ll>              # ::analysis: printers write to stderr; no IR is written
llvm-link <args> -S <a.ll> <b.ll> ... -o <out.ll>   # ::link, ::run of LTO tests; cwd = a scratch dir with the modules
```

`<args>` come from `@opt`, `@analysis` and `@llc` lines and from LLVM's own RUN lines: `-passes=<pipeline>`, `-O0`…`-O3`,
`-mtriple=…`, `-mattr=…`, and occasionally pass-specific `cl::opt` flags. An implementation that doesn't support a
flag must exit nonzero with a clear message. The working directory is the repository root, and `<in.ll>` is a
repo-relative path (it shows up in `; ModuleID = '…'`).

### Stalls

`check` runs every check as its own future in a worker pool. If no check finishes for `LRH_STALL_SECONDS` (default 900)
the pool counts as hung (seen once: every worker idle in a futex wait): its workers are killed and the unfinished
checks rerun once in a fresh pool; a second stall aborts with an error instead of hanging.
