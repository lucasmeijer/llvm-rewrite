# Module summaries (ThinLTO) in opt and textual IR

Facts about `^N = ...` summary entries and `opt -module-summary`, verified against LLVM 23.1.5 (sources under
`/opt/llvm-project-23.1.5/llvm`, tests under `tests/imported/llvm/{Assembler,Bitcode,ThinLTO,Transforms/FunctionImport}`).

## What opt can do with textual summaries

- **opt never keeps a parsed summary.** `optdriver.cpp` reads its input with `parseIRFile` (Index == nullptr), so
  `LLParser::parseSummaryEntry` takes the skip path (`skipModuleSummaryEntry`: tag, `:`, then balanced parentheses).
  Only `flags:` and `blockcount:` entries are parsed (their values are dropped). With `-disable-upgrade-debug-info`
  opt uses `parseAssemblyFileWithIndexNoUpgradeDebugInfo` and does parse the index fully, but then keeps only `.Mod`:
  the index only matters for its parse errors.
- **The skip path leaves `IgnoreColonInIdentifiers` on** for the rest of the file (`parseSummaryEntry` sets it and
  returns from the skip branch before resetting it). A metadata field label after a summary entry then lexes as an
  identifier plus `:`: `opt` rejects `llvm/test/Assembler/thinlto-summary.ll` with "expected field label here" while
  `llvm-as` (which parses with an index and resets the flag) accepts it. `parseMemoryAttr` resets the flag too.
- **Summary files are bitcode only.** `-summary-file` (function-import), `-wholeprogramdevirt-read-summary`,
  `-lowertypetests-read-summary` and `-memprof-import-summary` read with `getModuleSummaryIndex(ForFile)`, the bitcode
  reader (WPD/LTT fall back to YAML; there is no textual-IR path: `parseSummaryIndexAssemblyFile` is used by no tool).
  The FunctionImport tests all need `llvm-lto`/`llvm-lto2` combined indexes and bitcode modules. A file that is not
  bitcode is not fatal: `function-import` prints `Error loading file '<f>': <msg>` and returns
  PreservedAnalyses::all(); MemProfContextDisambiguation prints `Error parsing file '<f>': <msg>` (`Error loading
  file` if it cannot be opened) and runs without an import summary. `<msg>` comes from BitcodeReader's `initStream`:
  size not a multiple of 4 -> "Invalid bitcode signature", empty -> "file too small to contain bitcode header",
  otherwise "file doesn't start with bitcode header". `-passes=function-import` without `-summary-file` is
  `LLVM ERROR: error: -function-import requires -summary-file` (plus an empty line: the message ends in `\n`).
- **`opt -module-summary -S` prints the summary** (`NewPMDriver.cpp`): `AssignGUIDPass` runs before
  `PrintModulePass(..., EmitSummaryIndex)`, so the printed module has `!guid` attachments on every definition, and
  after the module comes `ModuleSummaryIndexAnalysis`'s result. `buildModuleSummaryIndex` never adds a module path,
  so PrintModulePass adds `""`, printed as `^0 = module: (path: "[Regular LTO]", hash: (0, 0, 0, 0, 0))`; every
  summary has module `^0`. With `-disable-output` nothing is computed. `-module-hash`, `-thinlto-split-lto-unit` only
  matter for bitcode output; `-thinlto-bc` with `-S` prints assembly but still adds the module flag
  `!{i32 1, !"EnableSplitLTOUnit", i32 <split>}` first (`optdriver.cpp`, before the pipeline).
- The harness canonicalizes `::opt` output with `llvm-as | llvm-dis`, which re-derives parts of the summary from the
  bitcode (module path becomes `<stdin>`, value-symbol-table GUIDs such as intrinsics get `gv:` entries). Compare
  raw `opt -S` output too when working on the printer: jai's is byte-identical on every corpus file it accepts (11k).

## buildModuleSummaryIndex details that decide the printed text

- GUIDs come from `GlobalValue::getGUID`: the `!guid` metadata, else (declarations, aliases, `llvm.*`) the MD5 of
  the global identifier (`<source_filename>;name` for locals). An ifunc never gets `!guid` (AssignGUIDPass only
  visits globals and functions), so a reference to an ifunc reads an empty `std::optional` (an assertion; release
  builds print `guid = 0`): jai fails loudly there.
- Printing order: module paths (sorted), then `gv:` entries sorted by GUID (slots in that order), then `typeid:`
  (multimap by GUID), then `typeidCompatibleVTable:` (std::map by name), then `flags:` (only if non-zero) and
  `blockcount:`. Slot numbers: modules, GUIDs, *typeidCompatibleVTable*, then typeids (printed in the other order).
- A `gv:` entry prints `name: "<raw GV name>"` (not escaped) when a GlobalValue was recorded for the GUID, else
  `guid: N` (GUID-only entries come from VP metadata: indirect-call targets and vtable profiles).
- Ref edges: `findRefEdges` walks operands depth-first with an explicit stack (pop_back), skipping callee operands;
  LLVM 23's `BlockAddress` has **no operands**, so `blockaddress(@f, %bb)` never makes `@f` a ref. Under ThinLTO
  (module flag `ThinLTO` absent or 1) non-volatile loads/stores are deferred: refs only loaded become `readonly`,
  only stored-to become `writeonly`, both become plain refs; they are appended after the plain refs.
- `calls:` is a MapVector in first-seen order; hotness only when the call's block has a profile count
  (`PSI->getProfileCount`: needs a function entry count, or a sample profile); intrinsic calls go to
  `addIntrinsicToSummary` (type tests / type.checked.load) and are not edges. `tail: 1` for `tail`/`musttail` calls.
- `getImportGUIDs` (extra operands of `!prof function_entry_count`) is a DenseSet: its edges come in bucket order.
- `params:` (StackSafety parameter accesses) are computed for every function as soon as one function in the module
  is `sanitize_memtag` (or `-stack-safety-run`); calls inside a param access are sorted by (param, callee GUID).
- A function's own `funcFlags` are printed only if any flag is set; `readOnly` is `onlyReadsMemory && !readNone`.
- `-passes='require<module-summary>'` without `-module-summary` builds the index *without* AssignGUIDPass: every
  definition lacking `!guid` takes `getGUIDIfAssigned`'s last path (`Module::getGUID`, the bitcode GUID table, empty
  for textual IR) and `getGUID()` dereferences an empty optional (assert; release builds use whatever is in it). The
  IR is unaffected, so only the `-module-summary-dot-file` written then depends on it (checked: release opt writes a
  dot file for ThinLTO/X86/funcimport.ll; declarations, aliases and `llvm.*` hash their name and are fine).
- `-module-summary-dot-file` is written while the index is built (before the `""` module path is added), so the
  cluster is `cluster_0` with an empty label.
