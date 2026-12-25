# Utility passes and miscellaneous analysis printers

Facts verified against LLVM 23.1.5 while porting L1.extra.utility and L1.extra.analysis-misc (impl/jai, by
jai_extras_b). "Verified" means one of: a corpus test, a whole-corpus sweep against `opt`, or a hand-made module
diffed against `opt`. Source paths are under `/opt/llvm-project-23.1.5/llvm`.

## IR layout facts that several printers depend on

- **`SwitchInst` case values are not operands in LLVM 23.** `case_values()` lives after the operand block
  (`op_begin() + ReservedSpace`, include/llvm/IR/Instructions.h). `getNumOperands()` is `2 + #cases`:
  condition, default dest, and the case destinations. `print<func-properties>` (ConstantIntOperandCount) and
  `print<structural-hash><detailed>` (operand hashes) both show this: counting the case values gives different
  numbers. Verified with test/Analysis/FunctionPropertiesAnalysis/func-properties-analysis.ll and
  tests/analysis/domtree/irreducible.ll.
- **Vector splat constants** (lib/IR/Constants.cpp `ConstantVector::getSplat`):
  - `ConstantFP` vector splats are always real `ConstantFP`s, fixed and scalable.
  - `ConstantInt` vector splats are off by default (`-use-constant-int-for-fixed-length-splat` and
    `-use-constant-int-for-scalable-splat` are both false). Instead:
    - a fixed splat is a `ConstantDataVector` when the element type allows it (i8/i16/i32/i64, half/bfloat/float/double);
    - otherwise (i1, i128, ...) it is a `ConstantVector` of N copies;
    - a scalable splat is the ConstantExpr `shufflevector (insertelement (poison, V, i64 0), poison, zeroinitializer)`.
    It still prints as `splat (...)`.
  - `ConstantByte` (`bN` types) is its own value kind.
  These matter for anything that switches on the value ID (StructuralHash, IR2Vec operand kinds). Verified with
  hand-made modules diffed against `opt -passes='print<structural-hash><detailed>'`.
- **`MetadataAsValue` is uniqued per `Metadata`.** `metadata !0` in two functions is one `Value *`, so maps keyed by
  value (StructuralHash's `ValueToId` over a whole module) give it one id. Verified with
  Transforms/SimplifyCFG/no-md-sink.ll under `print<structural-hash><detailed>`.
- **x86_fp80 `bitcastToAPInt` does not always return the parsed bits.**
  - An unnormal (exponent not 0 or 0x7fff, integer bit clear) is a NaN, and is exported with exponent 0x7fff.
  - A pseudo-denormal (exponent 0, integer bit set) is a normal, and is exported with exponent 1.
  - `0xK40590000000000000000` therefore hashes (and prints) as `+snan(0x0)`.
  Source: lib/Support/APFloat.cpp, initFromF80LongDoubleAPInt and convertF80LongDoubleAPFloatToAPInt.

## StructuralHash (lib/IR/StructuralHash.cpp, lib/Analysis/StructuralHash.cpp)

- `print<structural-hash><call-target-ignored>` prints `IndexOperandHashMap`.
  - The map is a `DenseMap<std::pair<unsigned, unsigned>, stable_hash>`, so it prints in bucket order, not sorted.
  - DenseMap (include/llvm/ADT/DenseMap.h) uses linear probing and starts with 64 buckets.
  - It grows by doubling when `(n+1)*4 >= buckets*3`, rehashing in bucket order.
  - The key hash is `densemap::detail::mix((a*37) << 32 | (b*37))`.
  - Verified on the whole corpus.
- The hash of a ConstantDataSequential that is not a string, of a ConstantByte, and of a poison or undef value
  is just the type hash (none of them is a case of `hashConstant`'s switch).
- Constant kinds that decide the hash (lib/IR/Constants.cpp ConstantVector::getSplat / ConstantVector::get, 23.1.5):
  every FP splat is a vector-typed ConstantFP (hashAPFloat of the element), scalable ones included; every byte
  (`bN`) splat is a vector-typed ConstantByte (type hash only); a vector or array of b8/b16/b32/b64 elements is a
  ConstantDataSequential (type hash only; `isString` needs i8, so a b8 array is not a string).
- `InlineAsm` is uniqued per (function type, asm string, constraints, flags), so `ValueToId` gives repeated
  `asm` callees one id, also across functions in the module hash.
  Verified (impl/goose): print<structural-hash>, <detailed> and <call-target-ignored> sweeps of the whole corpus.

## Stack safety and stack lifetime printers

- `print<stack-safety-local>` and `print-stack-safety` write their header before the analysis runs.
  `AssumptionAnalysis` asks for TTI, which builds the subtarget, which prints the "'+x' is not a recognized feature"
  warnings. Those warnings land between the header and the body.
  Verified: Transforms/LoopVectorize/X86/int128_no_gather.ll.
- `UseInfo::Calls` is a `std::map<CallInfo, ConstantRange>` ordered by `(ParamNo, Callee pointer)`. Two different
  callees for one argument number therefore print in address order. That happens in about 220 corpus files.
- `print<stack-lifetime><may|must>` prints the function through an AssemblyAnnotationWriter.
  - Before each reachable block it prints `  ; Alive: <names>`, using the block's first slot.
  - After each reachable instruction it prints `\n  ; Alive: <names>` (isAliveAfter), which leaves a blank line.
  - Names are sorted with `llvm::sort` on StringRef, so AllocaNumbering's DenseMap order never shows.

## Lint (lib/Analysis/Lint.cpp)

- `Check` returns from the whole visitor. A failed check in `visitCallBase` skips the tail-call and intrinsic checks
  of that call. `visitMemoryReference` returns only from itself.
- `findValue` on a load walks up unique predecessors with the `FindAvailableLoadedValue(L, BB, BBI, ...)` overload.
  BBI is passed by reference, so the loop stops when the scan did not reach the block's first instruction.
- Values that are not instructions print with `printAsOperand(OS, true, M)`; instructions print in full.
- With `<abort-on-error>`, any message is followed by `LLVM ERROR: linter found errors, aborting. (enabled by
  abort-on-error)` and exit 1.
- test/Other/lint.ll (102 lines of messages) is identical. It is not in the corpus, because `Other/` is not imported.

## FunctionPropertiesAnalysis (lib/Analysis/FunctionPropertiesAnalysis.cpp)

- Big, medium and small blocks are classified by the function's running `TotalInstructionCount`, not by the
  block's own size. This is an upstream bug; reproduce it.
- `IntrinsicCount` is incremented with `++`, not by `Direction`.
- `FloatingPointInstructionCount` uses `isFloatTy()` (float only). `CallReturnsFloatCount` uses
  `isFloatingPointTy()`.
- `Uses` is `F.getNumUses()` (+1 unless local linkage); a `blockaddress` is not a use of the function in LLVM 23
  (BlockAddress's only operand is the block). Operands are classified GlobalValue, ConstantInt, ConstantFP (FP
  splats are vector ConstantFPs), Constant, ...; AutoUpgrade's zero pass-throughs are ConstantAggregateZero
  (Constant), not a vector ConstantFP. Verified (impl/goose): whole-corpus sweeps, plain and detailed.

## IR2Vec (lib/Analysis/IR2Vec.cpp, include/llvm/Analysis/IR2Vec.h)

- The opcode keys are Instruction.def's names, including `UncondBr`/`CondBr`, `UserOp1`/`UserOp2` and
  `PtrToAddr`: 69 opcodes.
- The predicate keys `FCMP_<name>` and `ICMP_<name>` are looked up in the **Arguments** section.
- The weights are `cl::opt<float>`, applied as `(double) Weight`. So 0.2 scales by 0.20000000298…
- `Embedding::print` uses `format("%.2f")`: printf's exact round-half-even on the binary value.
- The FlowAware embedder's `InstVecMap` persists across the printer's three sections:
  1. the function vector, which visits blocks in `depth_first` order and fills the map;
  2. the block vectors, in function order;
  3. the instruction vectors.
  An operand whose defining instruction is not yet in the map uses its operand-kind vocabulary entry.
- `print<ir2vec-vocab>` prints every slot: opcodes, canonical types, operand kinds, predicates.
- Vocabulary error messages: `LLVM ERROR: error reading vocabulary: Missing 'Opcodes' section in vocabulary file`,
  `... Vocabulary sections have different dimensions`. Verified with test/Analysis/IR2Vec/Inputs/incorrect_vocab*.json.

## Utility passes

- `IRNormalizer::reorderInstructionOperandsByNames` sorts `(name, Value *)` pairs. Two different operands with the
  same text are therefore ordered by pointer. `printAsOperand` is called without a module slot tracker, so:
  - metadata operands print slot numbers;
  - an unnamed struct type in a constant prints as `%"type 0x…"`, an address. impl/jai fails loudly on both.
- `StripDeadDebugInfoPass` rebuilds `llvm.dbg.cu` from a `std::set<DICompileUnit *>`, which is pointer order.
- `Value::setName` creates the new name in the symbol table before removing the old one (setNameImpl). MetaRenamer's
  `bb`/`bb1` numbering depends on this. Local names are capped at `-non-global-value-max-name-size` (1024).
- `require<loops>,break-crit-edges` preserves loop-simplify form: CriticalEdgeSplittingOptions'
  `PreserveLoopSimplify` defaults to true.
- `ctx-prof-flatten` without `-use-ctx-profile` only removes the `InstrProfCntrInstBase` intrinsics. Those are cover,
  increment, increment.step, callsite, timestamp and value.profile.

## llvm::demangle (lib/Demangle/: Demangle.cpp, ItaniumDemangle.h, MicrosoftDemangle*.cpp, RustDemangle.cpp, DLangDemangle.cpp)

Used by the Instrumentor (`demangle_function_names`), asan (global names), tsan / rtsan (function names). Verified by
porting all of lib/Demangle into impl/jai (demangle*.jai) and comparing with LLVM's own code: on the 8124 mangled names
of the corpus, llvm/test (`@` names) and llvm/test/Demangle + llvm/unittests/Demangle, plus ~145k mutated names, all
identical (earlier: 6056 `_Z` names read back from `opt -passes=instrumentor` string constants).

- **Oracle.** /opt/llvm-23.1.5/bin has no llvm-cxxfilt / llvm-undname (and llvm-cxxfilt never calls the Microsoft
  demangler anyway). LLVM's demangler is self-contained: `clang++ -std=c++17 -I$LLVM/include -I<dir with an empty
  llvm/Config/llvm-config.h> driver.cpp $LLVM/lib/Demangle/*.cpp` builds a driver that prints `llvm::demangle(line)`
  for each stdin line; that is the same code opt runs (checked through the instrumentor sweep).
- `llvm::demangle` tries, in order: nonMicrosoftDemangle(name) (Itanium for `_Z`-like names, Rust v0 for `_R`, D for
  `_D`), nonMicrosoftDemangle(name minus its first `_`), microsoftDemangle; else the name unchanged.

- Order of attempts: the name as given (a leading `.` is kept and the rest demangled), then without its first `_`
  (no leading dot allowed), then the Microsoft demangler; if all fail the name is returned unchanged. A name the
  Itanium grammar rejects (e.g. trailing junk that is not a `.suffix`: `_Z3foo_unknown_mem_accessv`) is therefore
  printed as is. The Microsoft demangler ignores trailing junk (`?f@@YAXXZ_may_throw` -> `void __cdecl f(void)`).
- Itanium accepts 1-4 leading underscores before `Z` (`___Z...` is a block invocation), and `__alloc_token_[N_]` prefixes.
- A `.suffix` prints as ` (.suffix)`; template arguments print as `<a, b>` with no space before a closing `>`
  (`A<B<int>>`); a binary `>` / `>>` expression inside template arguments is parenthesized unless already in parentheses.
- Quirk kept from LLVM: the operator table gives `dv` (operator/) the precedence of an assignment, which changes
  where parentheses appear in expressions using `/`.
- Floating-point literals in template arguments (`Lf`/`Ld`/`Le` + 8/16/20 hex digits, big-endian) print with the
  host's `snprintf("%af" / "%a" / "%LaL")`. On x86-64 glibc: a float is promoted to double; normal doubles print as
  `0x1.<hex digits, trailing zeros dropped>p<+|-exp>`, subnormals as `0x0.<...>p-1022`, zero as `0x0p+0`, `inf`,
  `nan`, `-nan`; the x87 long double prints its explicit integer bit in a full leading nibble (`1.0L` = `0x8p-3L`,
  subnormals `p-16385`) and invalid x87 encodings (unnormals, pseudo-NaN / -infinity) print as `nan`.
- **Microsoft** (`?`, `??@` MD5 names kept as is, `.`-prefixed RTTI type names): trailing characters after a valid
  name are ignored. A string literal `??_C@_<0|1><size><crc>@<bytes>@` prints the decoded bytes, with the char width
  guessed from the byte count and the NULs (`"..."`, `u"..."`, `U"..."`, `L"..."`), the terminating NUL dropped and
  `...` appended when the mangling holds fewer bytes than the size. The default output flags print calling
  conventions (`__cdecl`), access (`public: `) and `static`/`virtual`.
- **Rust** v0 (`_R`; legacy Rust names are Itanium `_ZN...17h<hash>E`): the part from the first `.` is printed as
  ` (.suffix)`; a recursion limit of 500 and punycode identifiers (`u` prefix) as in RFC 2603.
- **D** (`_D`): `_Dmain` is `D main`; the whole name must be consumed; the type of a variable/function is printed
  first (`int demangle.foo`); `__initZ` / `__vtblZ` / `__ClassZ` / ... print as `initializer for x` etc.
