# Profiles: sample profile loader, IR PGO helpers, profile-check passes

Verified against LLVM 23.1.5 (sources under llvm/lib/Transforms/IPO/SampleProfile*.cpp, llvm/lib/ProfileData/,
llvm/lib/Transforms/Instrumentation/, llvm/lib/Transforms/Utils/ProfileVerify.cpp) and the tests named below.

## Sample profile loader

- `getCanonicalFnName(const Function &F)` reads the `sample-profile-suffix-elision-policy` attribute; when it is
  absent the attribute value is `""`, which means "all": the name is cut at the **first** `.` (`use.i1` -> `use`).
  The StringRef overload defaults to `"selected"` (strips only `.llvm.`, `.part.`, `.__uniq.` suffixes). Both are
  used in different places (SampleProfileMatcher's callee anchors use the StringRef form).
- The loader's SymbolMap is filled while iterating the module's value symbol table (StringMap order). If a
  function's stripped name is another function's name, the entry ends up as that function or nullptr depending
  on the iteration order (SampleProfile.cpp, runOnModule, the `SymbolMap.emplace` / `r.first->second = nullptr`).
- A pseudo-probe-based profile turns on `-salvage-stale-profile` and `-salvage-unused-profile` unless given
  (doInitialization), so every probe profile runs the SampleProfileMatcher.
- `SampleProfileReader::read(FuncsToUse)` returns `not_implemented` for the text format; the matcher's
  functionMatchesProfileHelper then returns false (no call-graph match through an unloaded text profile).
- Ext-binary profiles: the loader sets the module before reading, so only the profiles of the module's functions
  (canonical names, looked up by MD5 in the function offset table) are read. `FuncOffsetTable::lookup` returns
  `std::optional<uint64_t>`: offset 0 is a hit.
- **SampleProfileMap iteration order is observable.** It is a `HashKeyMap<std::unordered_map, SampleContext,
  FunctionSamples>`: an `unordered_map<uint64_t, ...>` keyed by `SampleContext::getHashCode()`, iterated in
  libstdc++ `_Hashtable` order (std::hash<uint64_t> = the key, bucket = key % bucket count; one singly linked list,
  a new node goes to the front of its bucket's group, or to the front of the list when the bucket is empty;
  rehash reinserts in list order; `_Prime_rehash_policy` with max load 1.0: 13 buckets at the first insert, then
  the first `__prime_list` entry >= max(needed + 1, 2 * buckets)). Example: `flattenNestedProfile` copies the
  *first* profile of a function it meets (checksum included), so with a top-level `main` (checksum A) and a `main`
  inlined into `patatino` (checksum B) the flattened `main` has A or B depending on which comes first, and the
  stale-profile matcher runs on `main` or not (found by impl/jai/tools/sample_profile_fuzz.py, probe mode,
  Transforms/MetaRenamer/main.ll; modelled in sample_prof.jai and checked against the system libstdc++).
- The insertion order therefore matters too: the ext-binary reader with a module reads (inserts) the profiles in
  the iteration order of `FuncsToUse`, a `DenseSet<StringRef>` filled with the canonical names of the module's
  functions in module order (DenseMapInfo<StringRef> hash = xxh3 ^ the release execution seed, 64 buckets at
  first, linear probing). The CS and the remapper branches walk the function offset list in file order instead.
- `SampleContext::getHashCode()` of a CS context is `hash_combine_range` over the frames' `getHashCode()`
  (`NameHash + (LocId << 5) + LocId`, NameHash = libstdc++ `std::hash<std::string>` of a string name or the MD5 of
  an MD5 name, LocId = disc << 32 | line): LLVM 23's Hashing.h makes that `xxh3_64bits` of the 8-byte values XOR
  the execution seed 0xff51afd7ed558ccd (release builds).
- Ext-binary CS profiles: `readFuncProfiles` keeps the farthest ancestor context of a module function
  (`CommonContext`, `SampleContext::isPrefixOf` compares the leaf function and the leading frames with locations,
  not the leaf location) and loads every context in the ordered offset list that it is a prefix of.
- `-profile-symbol-list-cutoff=N` (SampleProf.cpp) reads only the first N names of the profile symbol list (the
  list is then not malformed even if bytes remain).
- Reader errors (doInitialization): failures of `SampleProfileReader::create` (opening, format, remapper, the
  binary formats' `readHeader`: magic, version, summary and name table of raw binary, the section table of
  ext-binary, the gcov header) print `error: <file>: Could not open profile: <msg>`; failures of `read()` print
  `error: <file>: profile reading failed: <msg>`. `readNumber` / `readString` / `readUnencodedNumber` first print
  `error: <file>: <msg>` themselves (reportError with line 0), the text reader `error: <file>:<line>: <msg>` and then
  "Malformed sample profile data"; a remapping file error prints its own line, then
  `error: <remap file>: Could not create remapper: ...`, then the "Could not open profile" line. A bad name index
  is "Truncated function name table". The text reader's counter overflows only surface at the end ("Counter
  overflow", no summary). opt carries on and exits 1 without output (checked with syntax.ll / profile-format.ll).
- `SampleProfileMatcher::matchNonCallsiteLocs` computes offsets in `uint32_t` (`Candidate.LineOffset -
  Loc.LineOffset` stored in an int32_t): a negative delta wraps.
- The loader's SymbolMap conflict (a function `f` and another whose canonical name is `f`): the entry is `f` or
  nullptr depending on the value symbol table order, but many lookups treat a declaration (or a function without
  `use-sample-profile`, or an indirect-call target that fails the promotion checks) like nullptr, so the order only
  matters when `f` would be used.
- `SampleProfileReaderGCC::hasFormat` compares the buffer *as a C string* with `"adcg*704"` (the version word
  follows, then NUL bytes). GCOV version `*704` read little-endian is `407*`, i.e. V407, the only one accepted.
- `setProbeDistributionFactor` computes `IntFactor *= Factor` with `IntFactor = UINT64_MAX` in float:
  `(float)UINT64_MAX` is 2^64, times 0.5 is 2^63 (tests/imported/llvm/Transforms/SampleProfile/pseudo-probe-update-2.ll).
- Pseudo probes (SampleProfileProber::computeProbeId) skip `isa<IntrinsicInst>` calls only; an `invoke` of an
  intrinsic is not an IntrinsicInst and gets a call probe (counted in the hash's call count).
- `DILocation::getBaseDiscriminator()` of a pseudo-probe discriminator is *not* its prefix-decoded value
  (getBaseDiscriminatorFromDiscriminator, DebugInfoMetadata.h): it is the dwarf base discriminator packed in bits
  16..18 when bit 28 is set, else the probe index. SampleProfileProber packs that value into the new call
  discriminator, so re-running `pseudo-probe` on probed IR depends on it (Transforms/SampleProfile/
  pseudo-probe-icp-factor.ll, found by the `pseudo-probe` sweep). Likewise `extractProbeIndex` is `& 0x1FFF` when
  bit 28 is set and `& 0xFFFF` otherwise; getCallSiteIdentifier of a probe profile uses it.
- `BasicBlock::isEHPad()` looks at the first non-PHI instruction: a landing pad block that starts with PHIs is an
  EH pad, so computeEHOnlyBlocks marks it EH and the prober gives it no probe (Inline/2003-09-22-PHINodeInlineFail.ll).
- SampleProfileProber iterates its BlockProbeIds / CallProbeIds DenseMaps in pointer order when inserting probes
  and rewriting call discriminators; the output does not depend on that order (each probe goes to its own block,
  DILocations are uniqued). computeEHOnlyBlocks' DenseSet worklist order does not matter either (a monotone fixed
  point).
- Every pseudo-probe-based (also CS / pre-inlined) profile switches on, unless given on the command line:
  `-sample-profile-use-profi`, `-use-iterative-bfi-inference` (a global cl::opt: later BFI computations of the same
  pipeline use the iterative inference), `-sample-profile-inline-size`, `-sample-profile-prioritized-inline`,
  `-sample-profile-recursive-inline`, and for non-CS profiles inline limits of UINT_MAX (doInitialization).
- The default `-use-profiled-call-graph` is **true**: the function order is the reversed scc_iterator order of the
  ProfiledCallGraph (Root's edges and every node's edges are a std::set ordered by callee FunctionId, so the
  SampleProfileMap iteration order does not reach it), with scc_member_iterator sorting SCC members by an MST over
  the call weights (a multiset by weight: equal weights keep insertion order). Repeated calls between the same
  pair *add* their weights (addProfiledCall erases and re-inserts the edge with the sum).
- Profiles are looked up by hash: SampleProfileMap, the loader's SymbolMap and ProfiledFunctions are HashKeyMaps
  keyed by `FunctionId::getHashCode()` = MD5 of the name, so an MD5 FunctionId and the plain name of the same
  function hit the same entry.
- Raw binary and ext-binary profiles carry their summary (readSummary / the ProfSummary section); only the text and
  GCC readers compute it (computeSummary). For a CS profile the summary is computed over the context-less
  (flattened per function) profiles unless `-profile-summary-contextless=0`.
- InlineFunction is called with IFI.UpdateProfile = false (no callee entry count update, no caller BFI update).
  The candidate counts are float products: `CallsiteCount = getHeadSamplesEstimate() * Factor` with a float
  factor (1.0 without probes), i.e. the count goes through a 24-bit float mantissa.
- The CandidateQueue is a std::priority_queue: its pop order among equal candidates is libstdc++'s push_heap /
  pop_heap (__adjust_heap) order.
- The stale profile matcher's report (`-report-profile-staleness`) and `-persist-profile-staleness` (an
  `llvm.stats` named metadata node of (name, i64) pairs) are computed after matching; verified with
  Transforms/SampleProfile/pseudo-probe-profile-mismatch.ll (stderr byte-identical).
- -pass-remarks=sample-profile also selects the loader's inliner remarks: the -pass-remarks regex is searched in the
  pass name, and the inliner's remarks use the pass name `sample-profile-inline`. The coverage warnings
  (`-sample-profile-check-*-coverage`) are `warning: <subprogram file>:<subprogram line>: ...`; computeCoverage
  works in `unsigned`.
- ProbeFactor arguments of remarks (`Factor=`) are `float` ore::NV values, printed by raw_ostream as `%e`
  (`1.000000e+00`).

## Pipelines with -pgo-kind=pgo-sample-use-pipeline

- opt builds `PGOOptions(ProfileFile = -profile-file, ..., SampleUse)`; `-sample-profile-file` still works because
  SampleProfileLoaderPass falls back to it when the file name is empty.
- buildModuleSimplificationPipeline: the loader runs right after the early function simplification, followed by
  `require<profile-summary>` and (not in LTO pre-link) `pgo-icall-prom` with InLTO = SamplePGO = true;
  `pgo-force-function-attrs` before always-inline; in ThinLTO post-link with `-flattened-profile-used` the
  profile is not reloaded and the early ICP runs instead. The inliner gets HotCallSiteThreshold = 0 in LTO
  pre-link, and every PGOOptions sets InlineParams::EnableDeferral = `-enable-npm-pgo-inline-deferral` (true).
  Full unrolling is dropped from the function simplification pipeline in ThinLTO pre-link.

## IR PGO helpers

- `InstrProfSymtab::finalizeSymtab` sorts MD5FuncMap with an unstable `llvm::sort(less_first)`: with two different
  functions of one MD5 the `getFunction` result is order dependent.
- `ICallPromotionAnalysis::getPromotionCandidatesForInstruction` reads at most `-icp-max-prom` (3) value-profile
  entries; `updateFuncValueProfiles` re-annotates with MaxMDCount = NumCandidates.
- PGOMemOPSizeOpt clears and re-annotates the memop's `!prof` *before* cloning it into the case blocks, so the
  clones carry the remaining value profile.

## prof-inject / prof-verify (ProfileVerify.cpp)

- prof-verify's per-function `Wrapper` is an `OptionalPassInfoMixin`, so OptNoneInstrumentation skips it on
  `optnone` functions (and prof-inject, a plain function pass, is skipped there too): a module with an optnone
  function and no entry count verifies fine (Goose sweep `function(prof-inject),prof-verify`, 50 files).

- BranchProbability's denominator is always 2^31, so the injected weights are numerator / gcd(numerators).
- `LLVMContext::emitError` under opt: the message is printed as `error: <msg>` and opt continues; after the pass
  pipeline NewPMDriver checks `HasErrors` and exits 1 without writing the output.

## MemProf instrumentation (memprof, memprof-module)

Verified by porting MemProfInstrumentation.cpp (impl/goose/src/memprof.goose) against the HeapProfiler tests and the
`memprof-module,function(memprof)` corpus sweep (plain and `-memprof-use-callbacks`).

- Both passes are required (they run on optnone functions). `memprof` declares the `__memprof_load/store/memmove/
  memcpy/memset` callbacks in every function it visits, even one with nothing to instrument.
- `instrumentFunction` skips functions named like `-memprof-debug-func`, whose default is the empty string: unnamed
  functions (`@0`) are never instrumented.
- Stack accesses are skipped through `getUnderlyingObject(Addr)` with the default MaxLookup of 10
  (MaxLookupSearchDepth, ValueTracking.h), not 6.

## MemProfContextDisambiguation (memprof-context-disambiguation)

Verified by porting MemProfContextDisambiguation.cpp (impl/jai/src/pass_memprof_ccd.jai) and comparing the
`-memprof-dump-ccg` graph dumps (stderr, addresses normalized) with LLVM's on every test in
llvm/test/Transforms/MemProfContextDisambiguation under ten flag combinations.

- Without `-supports-hot-cold-new` the pass does nothing (not even the metadata stripping); with
  `-memprof-import-summary` it runs the ThinLTO backend (applyImport) instead of building a graph.
- The output depends on hash-table iteration orders that are deterministic: context id sets are
  `DenseSet<uint32_t>` and identifyClones / mergeNodeCalleeClones break sort ties with `*ContextIds.begin()` (the
  first id in bucket order, hash `id * 37`); duplicated context ids (updateStackNodes) are numbered while walking
  `DenseMap<uint64_t, ...> StackIdToMatchingCalls` and each id set in bucket order. Integer keys wider than
  `unsigned` hash with `(unsigned)densemap::detail::mix(Val)` (`x *= 0xbf58476d1ce4e5b9; x ^= x >> 31`), narrower ones
  with `Val * 37` (llvm/include/llvm/ADT/DenseMapInfo.h, the integral specialization); an earlier version of this
  note said `StackId * 37`, which is wrong for uint64_t (the Goose port uses mix(); 48/48 tests and the corpus sweep
  agree, so the order rarely shows); ImportantContextIdInfo (`DenseMap<uint32_t, ...>`) is walked by fixupImportantContexts. LLVM 23's
  DenseMap has no tombstones (Knuth Algorithm R erase); `remove_if` (used by set_intersect and by set_subtract when
  the left set is smaller) rehashes into `max(64, NumBuckets)` buckets afterwards, `reserve(n)` grows to at least
  64 buckets, while `DenseSet({x})` starts with exactly 4. Pointer-keyed maps in the pass are only used for
  membership or in order-independent cleanups.
- assignFunctions records the "unassigned call clones" with `if (++I == 1 || NodeCallClones.contains(I))`: the
  key is the function clone's index plus one, not its clone number (faithfully reproduced; it only matters with
  three or more function clones).
- Only `CallInst` tail calls (`tail` / `musttail`) are searched for missing frames (findProfiledCalleeThroughTailCalls,
  depth `-memprof-tail-call-search-depth`, default 5); an alias callee is looked through.
- Function clones are `CloneFunction` copies appended to the module, renamed `<name>.memprof.<N>`; a cloned
  DISubprogram gets the new linkageName (and a uniqued copy of its declaration with it).
- assignFunctions' AssignCallsiteCloneToFuncClone rewrites the MatchingCalls of the *original* node (Node), not of
  the callsite clone; a callee of a moved caller gets `CallMap[OrigCall]`, inserting a null CallInfo when missing.
- identifyClones' backedge path assigns `CallerEdge = E` through the range-for reference into its *copy* of the caller
  edges, so later `is_contained(CallerEdges, E)` checks see the replaced edge (impl/goose memprof_ccg_clone.goose).
- `CallBase::isIndirectCall` is false for any Constant callee (an alias included), so getCalleeFunc looks through
  aliases; LLVM dereferences null when a profiled callee is neither a Function nor an alias of one.
- `-memprof-dump-ccg` and `-memprof-export-to-dot` print heap addresses (`Node 0x...`, dot node ids), so neither
  output can be compared byte for byte.

## Sample profile remapping (-sample-profile-remapping-file)

Verified with impl/jai/src/itanium_canonicalizer.jai on Transforms/SampleProfile/remap*.ll and the cases of
llvm/unittests/ProfileData/ItaniumManglingCanonicalizerTest.cpp.

- The remapping file has lines `name|type|encoding <mangling> <mangling>` ('#' comments, blank lines skipped); the
  first error stops reading and the profile fails to load.
- ItaniumManglingCanonicalizer parses with a FoldingSet allocator: identical nodes are one node, and a node of a
  registered equivalence is replaced by its partner at the moment it is made, so the parser continues with the
  partner (e.g. `type Ss NSt7__cxx1112basic_string...E` makes `_ZNSsC1Ev` parse its ctor scope as the template-id,
  not as an expanded std::string). The equivalence goes from the first to the second fragment only if the first
  was newly created and not used while parsing the second; `St` alone is accepted as a <name> for `std`.
- ForwardTemplateReferences (conversion operator templates) are never uniqued: such names never match anything,
  not even themselves.
- applyRemapping keys every name in the profiles (function, call targets, inlinees); a profile using MD5 names gets
  only a warning and no remapping. A name that does not start with 1-4 underscores and `Z` is keyed as a plain
  NameType, so `encoding 6memcpy 7memmove` can remap C names.

## Instrumentation profile use (pgo-instr-use, cspgo, memprof-use)

Verified by porting PGOInstrumentation.cpp's use side, InstrProfReader.cpp's IndexedInstrProfReader and MemProfUse.cpp
(impl/jai/src/pass_pgo_instr_use.jai, instrprof_reader.jai, memprof_reader.jai, pass_memprof_use.jai) against the
PGOProfile tests and a corpus-wide profile (impl/jai/tools/pgo_use_profile_gen.py).

- opt reads only **indexed** profiles: `IndexedInstrProfReader::create` on a `.proftext` fails with
  `error: <file>: invalid instrumentation profile data (bad magic)` (checked with LLVM 23.1.5's opt). LLVM's tests make
  the indexed file with `llvm-profdata merge`; /opt/llvm-23.1.5 has no llvm-profdata, the release tarball does
  (scripts/ensure-llvm-profdata.sh). llvm-profdata 23 writes indexed version 14 (header 72 bytes, bitmap bytes and
  uniformity bits padded to 8) and MemProf version 3 (radix-tree call stacks, 17-byte frames) by default; its output
  is deterministic.
- `PGOInstrumentationGen` prints (and `-print-after=` knows it) as `ctx-instr-gen`: the last name registered for the
  class. `-print-after=ctx-instr-gen` on `-O2 -pgo-kind=pgo-instr-gen-pipeline` dumps the IR whose CFG hashes the
  `pgo-instr-use-pipeline` sees (both run the same pre-inliner first).
- Profile summary: `getMD()` of an instrumentation summary still has `IsPartialProfile` and `PartialProfileRatio`
  (0, 0.0); `TotalCount` = TotalBlockCount, `NumCounts` = TotalNumBlocks. `PSI->refresh()` keeps an existing summary,
  so after `cspgo-instr-use` the PSI still has the non-CS summary although the module now has `CSProfileSummary`.
- `annotateAllFunctions` fixes the entry count from a fresh LoopInfo / BPI (no TLI) / BFI of the annotated function
  (`-pgo-fix-entry-count`, on by default) with plain double arithmetic: `0.5 + Entry * (SumCount / SumBFICount)`.
- The fake MST node's unknown in/out edge counters start at 2 before setupBBInfoEdges adds its edges: the fake node
  never resolves an edge count.
- Irreducible loop header weights (`!irr_loop`) go on the terminators of BFI's IsIrrLoopHeader blocks (BFI computed
  *before* annotation, the cached one) and of every indirectbr target.
- Diagnostics are `DiagnosticInfoPGOProfile`: `warning: <module id>: <msg>` (hash mismatch, missing function with
  -pgo-warn-missing-function, inconsistent counts / value sites, "partially ignored") or
  `error: <profile file>: <msg>` (opt prints nothing and exits 1). A hash mismatch also adds
  `!annotation !{!"instr_prof_hash_mismatch"}` to the function.
- MemProf stack ids are BLAKE3 (truncated to 8 bytes, little-endian) of the u64 GUID, u32 line offset and u32 column;
  the full context id hashes every frame. The leaf location's column is ignored (0) unless some profiled frame has a
  column. `handleAllocSite` walks a `DenseMap<uint64_t, AllocationInfo *>` keyed by full context id: the MIB context
  size pairs and the remarks come in its bucket order (mix() hash). LocHashToAllocInfo's `std::set` of pointers is
  in record order (the pointers point into one vector).
- SLPVectorizer's selects with unknown profile get `!{!"unknown", !"SLP"}` (DEBUG_TYPE), not "slp-vectorizer".
  `CallBase::Create(CB, Bundles)` (Call/InvokeInst::Create) copies only the debug location: GlobalOpt's
  removePreallocated and InlineFunction's funclet-bundle (PropagateOperandBundles) and deopt-bundle rewrites drop the
  `!prof` that pgo-instr-use put on an invoke. So does InstCombine's removal of a `kcfi` bundle from a call that
  became direct (`CallBase::removeOperandBundle`; the combiner adds back only `!annotation`): a sample-profile
  `!prof` on such a call disappears in `-O2` (found by impl/jai/tools/sample_profile_fuzz.py). Found by the `-pgo-instr-use-pipeline` / O0 sweeps.
- `DeprecatedFuncName` (getPGOFuncName, `file:name` for locals) is computed before `renameComdatFunction`, so with
  `-do-comdat-renaming` the use side finds a profile under the original name (comdat_rename.ll).

## IR PGO instrumentation, counter promotion, CHR (Goose port, goose_extra 2026-12-26)

Verified with impl/goose (pgo_gen, instrprof_promote, chr, pipelines) against the PGOProfile tests and corpus sweeps.

- `appendToUsed` / `appendToCompilerUsed` recreate `llvm.used` / `llvm.compiler.used` with `new GlobalVariable(M,
  ...)`, i.e. in the DataLayout's default globals address space (`G1` datalayouts give `appending addrspace(1)`);
  found by the `pgo-instr-gen,instrprof` sweep (StackSafetyAnalysis/extend-ptr.ll, GlobalOpt/global_alloca_diff_addrspaces.ll).
- Counter promotion: LoadAndStorePromoter names the new PHIs after the counter load (`pgocount`, uniqued), the exit
  blocks get `pgocount.promoted` loads; without UseBFIInPromotion the per-loop cap is
  `-max-counter-promotions-per-loop` and loops with several exiting blocks are speculative (capped by the target
  loops' pending candidates). `instrprof` from pipeline text has all InstrProfOptions off; only addPGOInstrPasses
  turns on DoCounterPromotion (and UseBFIInPromotion for CS).
- `PGOInstrumentationGenCreateVar` has no pipeline name: `opt -print-pipeline-passes` with
  `-cspgo-kind=cspgo-instr-gen-pipeline` prints its class name and reports "Could not parse dumped pass pipeline".
- CHR: `IRBuilder::CreateLogicalAnd(true, %c)` is `CreateSelect`, whose ConstantFolder folds only when all three
  operands are constants, so the merged condition starts as `select i1 true, i1 %c, i1 false`; that select (not the
  condition) gets `!prof !{!"unknown", !"chr"}` when the function has a nonzero entry count. Putting the unknown
  marker on an icmp makes the IR fail llvm-as (chr*.ll).
- A CHR sweep needs a profile summary (CHR returns early without one): `pgo-instr-use` with any indexed profile adds
  the summary, `prof-inject` the branch weights; with `-force-chr -chr-bias-threshold=0.5` CHR fires on corpus files.
- CHR's cloneScopeBlocks drops the cloned PHIs' entries from unreachable blocks with `removeIncomingValueIf`,
  which walks backwards and moves the last entry into each hole (not order preserving); the static allocas go back
  to the entry block with `moveBefore(EntryBlock->begin())`, whose head bit detaches an alloca's debug records even
  when it is already first (both found by the CHR sweep with `-chr-merge-threshold=1`).
