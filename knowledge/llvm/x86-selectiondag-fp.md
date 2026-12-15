# X86 SelectionDAG: floating point at -O0

Facts about how llc lowers FP for x86_64-linux (SSE2 baseline, x87 for x86_fp80), verified against the LLVM 23.1.5
source and by running llc -O0 -fast-isel=false output.

- **Legal FP immediates** (X86ISelLowering.cpp ~798-854): +0.0f, +0.0 (xorps/xorpd) and, for f80, +-0.0 and +-1.0
  (fldz/fld1 + fchs). Every other ConstantFP becomes a constant-pool load (LegalizeDAG ExpandConstantFP). f80
  constants that are exact in f32/f64 are shrunk (ShouldShrinkFPConstant is true only for f80 with SSE2) and loaded
  with an extending x87 load (`flds .LCPI0_0`).
- **`store float/double C`** becomes an integer store of the bit pattern (LegalizeDAG OptimizeFloatStore:
  `movabsq $bits, %rax; movq %rax, (%rdi)`), except for f64 +0.0. This only happens because SelectionDAG::Legalize
  walks AllNodes backwards (users before operands): the store is legalized before its ConstantFP operand.
- **fneg/fabs/copysign** on f32/f64 use a 16-byte splat mask from the constant pool and an integer vector op
  (`pxor`/`pand`/`por` on the scalar copied into an xmm): LowerFABSorFNEG builds X86ISD::FXOR on v2f64/v4f32 and the
  combine lowerX86FPLogicOp (it runs at -O0 too) turns it into XOR on v2i64/v4i32.
- **oeq/une** compares are Expand condition codes on X86: LegalizeSetCCCondCode turns `setcc oeq` into
  `and (setcc eq), (setcc o)` (and une into `or (setcc ne), (setcc uo)`); BRCOND on oeq/une is special-cased in
  LowerBRCOND (two jumps).
- **Conversions**: u32 -> fp is `zext to i64` + cvtsi2sd; i16 -> fp is `sext to i32`; i8 is promoted to i16 first
  (PromoteLegalINT_TO_FP picks the next legal-or-custom integer type). u64 -> f32 is the __floatundisf select
  sequence (ExpandLegalINT_TO_FP), which needs the CMOV_FR32 custom inserter. fp -> u64 uses two cvttsd2si and
  `small | (big & (small >> 63))`. fp -> u32 is fp -> i64 + truncate. f80 <-> int goes through memory (FILD, and FIST
  inside an `fnstcw / orl $0xC00 / fldcw` round-toward-zero bracket from the FP*_TO_INT*_IN_MEM custom inserter).
- **x87 <-> SSE** FP_EXTEND/FP_ROUND are rewritten in X86 PreprocessISelDAG to a truncating store + extending load
  through a stack temporary.
- **x86_fp80 returns** are not CopyToReg'd: the value is an extra operand of RET (`RET 0, %3:rfp80`) and the FP
  stackifier puts it in st(0); call results are `COPY $fp0` with the CALL implicitly defining $fp0.
- **half without F16C/FP16**: f16 is a legal type (FR16) but every arithmetic op is Promote (done in f32); f16 <-> f32
  conversions are libcalls `__extendhfsf2` / `__truncsfhf2` (`__truncdfhf2` from f64), passed in xmm0. FR16 spills use
  the MOVSHPrm/MOVSHPmr pseudos, expanded after RA to movss.
- **canUseCMOV()** is `hasCMOV() || hasSSE1() || is64Bit()` (X86Subtarget.h): on x86-64 x87 compares always use
  FUCOMI, even for the "generic" CPU, which has no FeatureCMOV.
