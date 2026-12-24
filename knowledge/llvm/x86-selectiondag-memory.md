# X86 SelectionDAG: memory intrinsics, aggregates, bit operations (llc -O0, SelectionDAG path)

Verified against `llc -O0 -fast-isel=false -global-isel=false -stop-after=finalize-isel` (LLVM 23.1.5) and the
sources named. Plain `llc -O0` uses FastISel, which lowers some of these differently (e.g. a call to `memcpy` where
SelectionDAG emits `rep movsq`); the behaviour is the same.

## memcpy / memmove / memset (SelectionDAG.cpp getMemcpy & co., X86ISelLoweringCall.cpp getOptimalMemOpType)

- Constant sizes first try loads/stores: limits MaxStoresPerMemcpy = 8, MaxStoresPerMemmove = 8,
  MaxStoresPerMemset = 16 (half that under optsize/minsize). If that fails, X86SelectionDAGInfo tries REP MOVS /
  REP STOS for constant sizes <= 128 bytes (getMaxInlineSizeThreshold) with alignment >= 4 (block type from the
  alignment: i32 for 4, i64 for >= 8; the 1-7 byte tail is a nested getMemcpy/getMemset). Otherwise a libcall
  (`memcpy`, `memmove`, `memset`; no `bzero` on Linux). Example: a 72-byte struct copy, align 8, becomes
  `rep;movsq` (9 i64 stores > 8).
- The memop type is v16i8 for sizes >= 16 even when unaligned: generic x86-64 tuning does not have
  TuningSlowUAMem16, so `isUnalignedMem16Slow()` is false (MOVUPS loads, MOVAPS stores to raised stack slots).
  With the `noimplicitfloat` attribute it is i64 (sizes >= 8) or i32.
- Leftovers after a vector type use i64/i32, then smaller integers; a non-volatile copy may instead use one
  overlapping, unaligned access of the previous type (7 bytes = two overlapping i32s).
- A destination that is a non-fixed stack object gets its alignment raised to the ABI alignment of the first memop
  type (16 for v16i8, clamped to the 16-byte stack alignment).
- A memcpy from a constant global (any initializer, read through ReadByteArrayFromGlobal) turns integer chunks into
  immediate stores (`MOV32mi ... 114`); vector chunks are still loaded unless the source bytes are all zero.
- memset's value for a v16i8 store is a splat BUILD_VECTOR (zero: V_SET0; other constants: a constant-pool load).

## Aggregates (SelectionDAGBuilder.cpp)

- First-class aggregate loads/stores become one load/store per leaf (ComputeValueVTs offsets), chained through a
  TokenFactor; extractvalue/insertvalue are MERGE_VALUES of leaf values located with ComputeLinearIndex.

## Bit operations on baseline x86-64 (no POPCNT/LZCNT/BMI)

- CTLZ: BSR + CMOV (zero input -> 2*bits-1) + XOR bits-1; i8 is zero-extended to i32. CTTZ: BSF + CMOV; i8/i16
  CTTZ are promoted to i32 with the bit just above the type set (no CMOV needed). CTPOP: the i8 multiply trick,
  otherwise the generic bit-parallel expansion with a 0x0101.. multiply. ABS i16-i64: NEG + CMOVNS. SMIN/SMAX/
  UMIN/UMAX: setcc + select. FSHL/FSHR i32/i64 stay SHLD/SHRD; i16 becomes X86ISD::FSHL with the amount & 15; i8
  with a variable amount goes through an i32 double-width shift.
- After CSE an X86 IMPLICIT_DEF (from a pattern like `(X86bsr undef, x)`) can collide with the IMPLICIT_DEF that
  Select_UNDEF morphs another `undef` into: SelectNodeTo must then RAUW the old node (it is not "the caller's
  problem").

## Overwritten memset stores die in the DAG combiner, in three steps

A memset expanded to stores followed by stores that overwrite it (e.g. `memset(p, 0, 48)` then two 16-byte stores of
constants to p and p+16) keeps only the memset store nobody overwrote. It takes three combines working together
(verified with a 48-byte repro: llc keeps one `movaps %xmm0, 32(%rsp)`):
1. visitSTORE -> findBetterNeighborChains / FindBetterChain moves each later store's chain from the memset's
   TokenFactor to the one memset store it overlaps (GatherAllAliases).
2. visitTokenFactor of the TokenFactor that joins everything: it inlines the single-use memset TokenFactor and
   then prunes the operands that are chain predecessors of other operands (a covered memset store is the chain of
   the store that overwrites it). That leaves each covered memset store with one use.
3. visitSTORE of the later store again: its chain is now a single-use store that it contains (BaseIndexOffset
   contains), so `CombineTo(ST1, ST1->getChain())` deletes it.
Without visitTokenFactor (jai before dc26d23f) step 3 never fires: the stores stay as dead writes.
visitLIFETIME_END does the same for stores right before `lifetime.end` of the object they write into.
