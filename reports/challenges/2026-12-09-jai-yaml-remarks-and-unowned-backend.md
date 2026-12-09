# YAML remark files: the harness skips almost every LLVM YAML remark test; L3 is blocked on an undecided design

- **Date / implementation / unit:** 2026-12-09 / jai / optimization remarks (YAML `-pass-remarks-output`), then
  "close any unit not done"
- **What happened:** the remaining remark gap was the YAML file (`-pass-remarks-output`). Only 7 corpus lines check it
  (`@opt-files`); `import-llvm` skips every other LLVM YAML remark RUN line, either as "writes to a file" (`-o
  /dev/null`) or "diagnostic output flag" (the same line also has `-pass-remarks=...` / `-pass-remarks-with-hotness`,
  which matter for the file's content: hotness, thresholds, and which ORE the inliner builds). So the harness could
  not tell me what was wrong; I compared files with ad-hoc `/tmp` scripts (every `@opt` line of a directory plus
  `-pass-remarks-output`, LLVM vs ours), which found real differences the text format hides (argument splitting,
  `sample-profile-impl`, remark names with `-annotate-*-phase`, a remark's function, two missing remarks).
  Afterwards `harness/run status` showed L3/L4 as the only open jai units; docs/plan.md lists the
  instruction-selection architecture as "not decided yet", so I did not start a backend.
- **Time or effort lost:** ~30 min building the sweep scripts; changing `import-llvm` would have meant re-importing
  directories whose files other implementations already pass (new `@opt-files` lines in a file goose passes would
  regress goose), so I added hand-made `tests/pass/remarks-yaml/` copies instead.
- **What would have helped:** an import rule that turns `-pass-remarks-output=%t` lines into `@opt-files` lines while
  keeping the stderr remark flags (they shape the file), applied only to new files or with a per-impl opt-in; and a
  decision (lplan) on the L3 instruction-selection architecture so the backend units can be assigned.
- **What you did instead:** `tests/pass/remarks-yaml/` (20 files, 25 `@opt-files` lines: LLVM's YAML remark tests'
  IR with their RUN flags, plus -O2/-O3 on clang `-g` modules) and the sweep numbers in impl/jai/NOTES.md.
