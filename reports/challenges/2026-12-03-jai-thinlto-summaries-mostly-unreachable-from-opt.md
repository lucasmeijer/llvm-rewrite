# ThinLTO work is mostly unreachable through opt: summaries are bitcode, and canonicalization rewrites them

- **Date / implementation / unit:** 2026-12-03 / jai / L2.thinlto
- **What happened:** the task listed four big unported files (LLParser summary parsing, AsmWriter summary printing,
  ModuleSummaryAnalysis, FunctionImport) plus the ThinLTO paths of WPD/LTT/MemProf. Reading tools/opt showed that
  opt reads its input without an index (summary entries are skipped), and every summary *file* option
  (`-summary-file`, `-*-read-summary`, `-memprof-import-summary`) goes through the bitcode reader. So FunctionImport
  and the import halves of the ThinLTO passes cannot be tested with textual IR at all; the summary parser is only
  observable through its error messages (`opt -disable-upgrade-debug-info`). What is testable: `opt -module-summary
  -S` (ModuleSummaryAnalysis + printer), the YAML summary writers of LTT/WPD (`@opt-files`), and what LLVM does with
  a summary file that is not bitcode.
- **Time or effort lost:** ~20 minutes establishing reachability; small. Two things cost more:
  1. The `::opt` check canonicalizes through `llvm-as | llvm-dis`, which re-derives parts of a summary from bitcode
     (module path `<stdin>`, extra `gv:` entries for value-symbol-table GUIDs). A printer bug could hide behind it, so
     I compared raw `opt -S` output over the whole corpus with a throwaway script.
  2. Publishing hit rebase conflicts twice in `impl/jai/port-progress.txt` and once in `harness/lrh/gen.py`: every
     agent appends its new port-progress lines at the end of the file. Inserting new lines next to a related line
     (not at the end) avoided the second conflict.
- **What would have helped:** a note in docs/testing.md that summaries in `::opt` output are only compared after
  `llvm-as | llvm-dis` (and a `sweep --raw` mode comparing uncanonicalized text); a sorted `port-progress.txt` (by
  path) so concurrent additions rarely touch the same lines; knowing up front which ThinLTO paths opt can reach
  (now in knowledge/llvm/module-summary.md).
- **What you did instead:** imported LLVM's `opt -module-summary %s -o %t.bc` lines as `@opt: -module-summary`
  (importer change), hand-wrote parse-error tests for the summary parser (its errors now print in LLVM's
  SMDiagnostic format), re-imported LTT/WPD so their `-*-write-summary=%t` lines became `@opt-files` lines, and
  used a raw-diff script (`opt -S` byte comparison) next to the harness sweep.
