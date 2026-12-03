# Remarks: most of LLVM's remark tests are YAML-only, and publish races with a busy origin

- **Date / implementation / unit:** 2026-12-03 / jai / optimization remarks (`-pass-remarks*`, all passes)
- **What happened:**
  1. Most LLVM tests that exercise remarks check `-pass-remarks-output=%t` YAML files (all 21 X86 SLP remark tests,
     15 of 18 LoopInterchange tests, the LoopIdiom / IROutliner / LowerMatrix ones, ...). `import-llvm --remarks`
     can only turn stderr remark RUN lines into `@analysis` lines, so those tests give no evidence. I wrote an ad-hoc
     script that runs each such test's first opt RUN line in *text* mode (YAML flags dropped, `-pass-remarks*='.*'`
     added) against both opts; it caught real bugs (IROutliner emits before deduplication, NV(BasicBlock) prints
     "", InstructionCost has 2 fractional bits) that no imported test covered.
  2. Hotness depends on *which* BlockFrequencyInfo the ORE holds and *when* it was computed, and LLVM 23's BFI is
     indexed by block number, so a stale BFI answers for whatever block now has that number (HotColdSplit reports
     the frequency of the hot block). None of this is visible without `-pass-remarks-with-hotness` sweeps; I added
     them per pass.
  3. `scripts/publish.sh` gave up after 6 attempts twice: a full jai check plus the goose ratchet takes 10-15 min,
     and origin/main moved about every 10 minutes (many agents publishing). A later attempt hit a rebase conflict
     in `port-progress.txt` (another agent appended lines at the same place).
  4. Two of my own ad-hoc loops hung for 10 minutes each: `grep -m2 RUN $F` with an empty `$F` reads stdin.
- **Time or effort lost:** ~45 min of publish retries / waiting, ~20 min on the two hangs, ~1 h writing and
  running the text-mode substitute for the YAML tests.
- **What would have helped:**
  - harness support for `-pass-remarks-output` tests: a check kind that runs opt with `-pass-remarks-output=<file>`
    and compares the YAML (once an implementation can write it), or at least an import mode that rewrites YAML RUN
    lines into text-mode `@analysis` lines with the same filters (that is what my script did; the remarks in YAML
    and text come from the same `ORE.emit` calls, only `setExtraArgs` arguments are text-invisible).
  - publish.sh: an option to retry only the push when origin moved *without touching impl/<lang>/ or tests/* (the
    usual case: other agents' commits to other files), instead of a full re-check.
  - port-progress.txt kept sorted or one file per area, so concurrent appends don't conflict.
- **What you did instead:** the text-mode sweep script (`/tmp/.../yamltext.py`, described in impl/jai/NOTES.md
  "Optimization remarks"), `-pass-remarks-with-hotness` sweeps per touched directory, `-O2/-O3/lto` sweeps with
  `-pass-remarks*='.*'` over the e2e corpus (0 differs), and `--tries 30` for publish.
