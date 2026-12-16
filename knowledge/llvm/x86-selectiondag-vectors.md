# X86 SelectionDAG: SSE2 vectors (llc -O0 and -O2 alike)

Verified while porting the jai backend's vector support (impl/jai/src/sd_vector.jai, xl_vector.jai,
xl_legalize_vec_types.jai); behaviour checked by running programs against `llc -O2` (impl/jai/gen/fuzz_llc_vectors.py
and clang -O2 output of scripts/fuzz/gen_c.py / gen_vec.py: ~1000 programs, identical output).

- **Type actions with plain SSE2 (no -mattr):** legal v16i8 v8i16 v4i32 v2i64 v4f32 v2f64; widened v2f32 v2i32
  v4i16 v8i8 v2i16 v4i8 v2i8 (to the 128-bit type with the same element); split v8f32 v4f64 v8i32 v4i64 v16i16
  v32i8 (and wider); vXi1 promoted to the same-count integer vector of the element width of the compare
  (v4i1 -> v4i32, v2i1 -> v2i64, v8i1 -> v8i16, v16i1 -> v16i8); v1 types scalarized. Non-power-of-2 element
  counts that are simple MVTs (v3/v5/v7...) widen to the next power of two. `getRegisterType` / `getNumRegisters`
  follow the same breakdown (a v8f32 value lives in two VR128 vregs, a v2f32 in one v4f32 vreg).
- **getSetCCResultType** for vectors without AVX-512 is `VT.changeVectorElementTypeToInteger()`; vector booleans
  are ZeroOrNegativeOne, so PromoteTargetBoolean sign-extends.
- **getVectorShuffle** canonicalizes before CSE: both undef -> undef; `shuffle v, v` -> `shuffle v, undef`;
  undef first operand commutes; X86 `hasVectorBlend()` is true, so lanes taken from a splat BUILD_VECTOR operand are
  re-pointed at their own lane (BlendSplat); all-LHS / all-RHS masks drop the other operand; identity returns the
  operand; a shuffle of a constant splat returns it. Consequence: a shuffle of two constant splat BUILD_VECTORs can
  canonicalize back to itself during X86 lowering (lowerShuffleAsDecomposedShuffleMerge) — LLVM never sees it
  because DAGCombiner's combineShuffleOfScalars folds such shuffles into one BUILD_VECTOR first.
- **X86 materializeVectorConstant:** an all-zeros BUILD_VECTOR of any 128-bit type is legal as is (immAllZerosV ->
  V_SET0 for every type); all-ones is legal only as v4i32 (others become `bitcast (v4i32 all-ones)`, getOnesVector).
  Other constant BUILD_VECTORs are left to LegalizeDAG's ExpandBUILD_VECTOR -> a constant-pool load.
- **SSE2 shuffles:** every v4f32 / v4i32 / v2f64 / v2i64 mask is reachable through SHUFPS / PSHUFD / SHUFPD /
  UNPCKL/H (lowerShuffleWithSHUFPS handles every 2-input v4 mask); masks of 8/16-bit elements are first widened to
  32/64-bit elements when every pair is adjacent (canWidenShuffleElements). Integer vectors fall back to the FP
  shuffle through bitcasts for two-input masks.
- **Element access:** EXTRACT_VECTOR_ELT of element 0 of a 32/64-bit type is legal (MOVD / MOVSD patterns);
  other indices shuffle the element to lane 0 first; i16 elements use PEXTRW; variable indices go through a stack
  slot (index clamped to the element count when it's a power of two). INSERT_VECTOR_ELT without SSE4.1 is
  PINSRW for v8i16 and otherwise ExpandINSERT_VECTOR_ELT: SCALAR_TO_VECTOR + a blend shuffle.
- **Arithmetic without native ops on SSE2:** v4i32 MUL = two PMULUDQ (even/odd lanes) + shuffle; v2i64 MUL =
  three PMULUDQ of 32-bit halves; v16i8 MUL = unpack to v8i16, PMULLW, mask, PACKUS; v2i64 compares are emulated
  with PCMPEQD / PCMPGTD and shuffles (sign bits flipped); v16i8 shifts by constants are v8i16 shifts plus an AND
  mask (SRA via xor/sub, SRA 7 = PCMPGT with zero); v2i64 SRA by a constant combines PSRAD and PSRLQ halves;
  integer min/max other than the legal v8i16 SMIN/SMAX and v16i8 UMIN/UMAX expand to VSELECT of SETCC (UMIN/UMAX
  of v8i16 through USUBSAT); VSELECT has no SSE2 form and expands to AND/ANDN/OR; vector integer division is
  unrolled.
- **bitcast <N x i1> to iN** is combined before type legalization (X86 combineBitcastvxi1): sign-extend to the
  vector type above, MOVMSK (PMOVMSKB for bytes; v8i1 goes through v16i16 -> truncate v16i8).
