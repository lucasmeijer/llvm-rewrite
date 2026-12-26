# Sanitizer and coverage instrumentation passes (LLVM 23.1.5)

Facts that bite every port of lib/Transforms/Instrumentation. Verified by matching the oracle on the imported tests
and on whole-corpus sweeps (`./harness/run sweep --passes 'forceattrs,X' --extra='-force-attribute=sanitize_...'`).

- **Every sanitizer pass is required** (`isRequired() = true`): it runs on `optnone` functions. JMCInstrumenterPass is
  not required.
- **The oracle is a release build, and some instrumentation code relies on behaviour that only exists there:**
  - `ConstantInt::get(i32, uint64_t V)` with a `V` that does not fit (`~(0x3F << 57)` in HWASan's untagPointer for
    32-bit pointers) has no implicit truncation: the APInt keeps the high bits, the constant prints as `-1` but is not
    the uniqued all-ones value, so `and %p, -1` is neither folded by the IRBuilder nor by ConstantFoldBinaryInstruction
    (identity check by pointer). For widths above 64 the value is zero-extended (`i128 9367487224930631679`).
    Verified: HWAddressSanitizer with `-force-attribute=sanitize_hwaddress` on the 32-bit-pointer InstCombine tests.
  - `Align(n)` for an `n` that is not a power of two (SanitizerCoverage's `Align(StoreSize(ptr))` with 40-bit
    pointers) becomes `1 << Log2(n)` (align 4 for 5 bytes).
  - `TypeSize::getFixedValue()` on a scalable size returns the known minimum (NumericalStabilitySanitizer's non-FT
    store of a scalable vector).
- **`MemIntrinsic::getDest()` / `getSource()` strip pointer casts** (an `addrspacecast` to address space 0 is looked
  through, so an access to addrspace(1) memory is ignored by HWASan / TySan).
- **HWASan's instrumented global is created in the default globals address space, not the original's**: `@g =
  addrspace(1) global` becomes `@g.hwasan = private global` (address space 0) plus `@g = alias`, whose aliasee is
  `inttoptr (... to ptr addrspace(1))`. Verified: forceattrs,hwasan on Transforms/GlobalOpt/memset.ll.
- **HWASan with no target triple takes the generic paths**: PointerTagShift 56, TagMaskByte 0xFF (no tag `and`),
  the FastMasks retag list, a frame record plus TLS shadow. Callbacks are off there by default, so a checked access
  is an inline check, a fatal "unsupported architecture"; with -hwasan-instrument-with-calls, untagPointerOperand
  rewrites the access's pointer to `inttoptr (and (ptrtoint p), 0x00FFFFFFFFFFFFFF)`. Verified:
  Instrumentation/HWAddressSanitizer/pgo-opt-out-no-ps.ll (stack tagging only).
- **HWASan's getOrInsertGlobal results are not cast**: `__hwasan_tls` / `__hwasan_shadow` are used as created, so
  under a `G1` datalayout the TLS load is `load i64, ptr addrspace(1) @__hwasan_tls`. Verified:
  forceattrs,hwasan on Transforms/OpenMP/values_in_offload_arrays.alloca.ll.
- **`GlobalVariable::copyAttributesFrom` does not copy the comdat**; ASan copies it explicitly, HWASan's
  instrumented globals end up without one.
- **`isa<IntrinsicInst>` is any call whose callee's name starts with `llvm.`**, including names that are not real
  intrinsics (`llvm.convergent` in a test): SanitizerCoverage's leaf-function check counts those calls as intrinsics.
- **`Instruction::setFastMathFlags` ORs** the flags in (`copyFastMathFlags` overwrites); NSan's moveFastMathFlags
  relies on it.
- **CreateLoad/CreateStore without an alignment use the ABI alignment** of the type, which for `i1` can be 4 under a
  custom datalayout (SanitizerCoverage's bool flags).
- **SanitizerCoverage `-sanitizer-coverage-inline-bool-flag` with `-sanitizer-coverage-stack-depth`** keeps inserting
  through an IRBuilder whose block was split off; LLVM's opt crashes on most functions (the sweep reports them as
  llvm-failed).
- **MSan without a Linux/FreeBSD/NetBSD triple aborts** ("unsupported operating system"), so whole-corpus msan sweeps
  need `-mtriple=x86_64-unknown-linux-gnu`.
- **DFSan without a Linux triple aborts** ("unsupported operating system"), like MSan: sweep with
  `-mtriple=x86_64-unknown-linux-gnu`.
- **LLVM 23's `BlockAddress` has a single operand, the block** (the function is the block's parent), so it is not a
  use of the function: DFSan's `F.replaceUsesWithIf(Wrapper, ...)` leaves `blockaddress(@F, %bb)` alone. An IR model
  that keeps the function as an operand must skip blockaddress users there. Verified: dfsan with an ABI list marking
  every function uninstrumented on tests/e2e/*/misc/computed_goto.ll.
- **A struct with scalable-vector members of different types is unsized** (`StructType::isSized`: only homogeneous
  scalable-vector structs are sized), so DFSan gives it the primitive shadow `i8`; an `extractvalue` of that shadow
  then goes through `ConstantInt::getAggregateElement`'s unchecked `cast<VectorType>` (UB in a release build).
- **`CallBase::setCalledFunction(Function *)` replaces the call's function type, not its result type**: a call
  `call float @f(...)` of `i32 @f(...)` prints as `call i32 @f` afterwards and still verifies (DFSan's wrapper
  kinds warning / discard / functional do this).
- **SpecialCaseList (v2 default) = globs with `{a,b}` brace expansion (at most 1024 sub-patterns), `[..]` classes with
  `!`/`^`, `\` escapes; the last matching line of the newest matching section wins** (`inSection` walks sections in
  reverse; each section name is itself a glob, "*" for the implicit first one). `#!special-case-list-v1` switches
  patterns to regexes (`*` becomes `.*`). Verified: dfsan sweeps with hand-written ABI lists (jai NOTES.md).

## GCOVProfiling (insert-gcov-profiling)

Verified by byte-comparing the .gcno files with LLVM's (`@opt-files` tests, `sweep --files`; jai pass_gcov.jai).

- **opt writes `<CU file stem>.gcno` into the cwd** and embeds `<cwd>/<stem>.gcda` in the IR (mangleName; the cwd is
  `sys::fs::current_path`: `$PWD` when it names the same directory as `.`, else getcwd). An `!llvm.gcov` node
  `!{!"path", CU}` gives both names (extension replaced); `!{!"x.gcno", !"y.gcda", CU}` gives them verbatim. A notes
  file that cannot be opened is an `LLVMContext::emitError` (opt exits 1 after the pipeline).
- The notes header is `oncg` + the version reversed (little endian) or `gcno` + version (big endian, from the
  DataLayout), then the CRC stamp (JamCRC of the arc destination block numbers, byte-split), `"."` as the cwd
  string, 0. Versions below 111 (the default `0000`) become `B11*`; the gcda version argument is `read32be("B11*")`.
- FuncChecksum = `(uint32_t)hash_value(linkageName-or-name + line)`: xxh3_64bits of the bytes XOR the release
  execution seed `0xff51afd7ed558ccd`.
- Function EndLine is the line of the *first* instruction with a non-zero line (functionHasLines returns early),
  not the maximum.
- The function records accumulate across compile units (`Funcs` is never cleared) and FunctionIdent restarts per CU;
  `emitGlobalConstructor` runs inside the CU loop right after the first non-DWO CU, so a second CU reads
  `FileChecksums[1]` out of bounds (UB).
- **ASan's StackSafetyGlobalInfo is computed lazily, on the module as it is at the first query.** With the default
  -asan-use-stack-safety, `ignoreAccess` calls `SSGI->stackAccessIsSafe(*Inst)` for the first load/store of the first
  sanitize_address function, so every function is analysed then (functions instrumented earlier in their
  instrumented form). Verified by reading AddressSanitizer.cpp (ignoreAccess, isInterestingAlloca) and
  StackSafetyAnalysis.cpp (StackSafetyGlobalInfo::getInfo); the goose port follows it and passes the 83 asan tests.
- **ASan's `SplitBlockAndInsertSimpleForLoop` blocks are named "<old>.split" and "<old>.split.split"** (SplitBlock
  with an empty name uses Old->getName() + ".split"); for an unnamed block that is ".split" (asan-masked-load-store.ll).
- **ASan's masked store alignment is `CI->getParamAlign(0)`**, the value operand's, so masked stores are instrumented
  as if unaligned unless that parameter has an align attribute (AddressSanitizer.cpp getInterestingMemoryOperands).

## MemorySanitizer (msan)

- `opt -passes=msan` aborts with `LLVM ERROR: unsupported operating system` on a module without a target triple
  (and on e.g. x86_64-pc-windows-msvc), even when no function has `sanitize_memory`: MemorySanitizer::initializeModule
  picks the memory map from the triple up front. Verified with opt 23.1.5 on a one-function module. Corpus sweeps
  therefore need `-mtriple=x86_64-unknown-linux-gnu` (plus `forceattrs` with `-force-attribute=sanitize_memory` to
  instrument anything).

## DataFlowSanitizer (dfsan)

- Linux only: any other OS (including a module without a triple) is `report_fatal_error("unsupported operating
  system")`; arches aarch64 / x86_64 / loongarch64 / systemz. A sweep over the corpus therefore needs
  `-mtriple=x86_64-unknown-linux-gnu` (9566 files fail in LLVM without it). Source: `initializeModule`.
- The TLS globals keep the DataLayout's globals address space and are used directly, except the return-value shadow:
  `getRetvalTLS` is `CreatePointerCast(RetvalTLS, ptr)`, so with `G200` / `G1` every `_dfsret` load and return
  shadow store goes through `addrspacecast (ptr addrspace(N) @__dfsan_retval_tls to ptr)`. `@__dfsan_arg_tls`,
  `@__dfsan_arg_origin_tls` and `@__dfsan_retval_origin_tls` stay in addrspace(N). (Sweep: InstCombine/malloc-free-addrspace.ll.)
- Origin and label loads / stores made with `CreateLoad` / `CreateStore` (argument origins, `_dfsret_o`, the return
  origin store, `labelreturn` loads) take the DataLayout's ABI alignment of i32 / i8: `align 8` under `i32:64`,
  `align 1` under `i32:8`. The shadow TLS accesses always use `align 2`. (Sweep: ScalarEvolution/pr35890.ll, InstCombine/overflow-mul.ll.)
- Instrumented functions and aliases get the `.dfsan` suffix (also inside module asm `.symver` lines); uninstrumented
  ones get a `dfsw$` / `dfso$` linkonce_odr wrapper, and uses of the original in icmp are not replaced (extern_weak
  null checks). `labelreturn`, `originreturn`, `labelva`, `originva` are `new AllocaInst(..., entry.begin())`:
  each new one goes in front of the previous ones. (Tests: Instrumentation/DataFlowSanitizer/*.)
- The ABI list is a SpecialCaseList (`[dataflow]` section implied by `*`, `fun:` / `src:` / `global:` / `type:`
  prefixes, `=category`); in a matcher the highest-index (last) matching glob wins.
