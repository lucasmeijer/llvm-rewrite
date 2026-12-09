; `mul (sext X), Y -> select X, -Y, 0` matches m_c_Mul(m_OneUse(m_SExt(m_Value(X))), m_Value(Y)): operand 0 is a
; one-use sext (of an i32), so X binds to it and the i1 check fails; the matcher doesn't backtrack to the sext of the
; i1 in operand 1. We tried both orders and made a select. Found by scripts/fuzz (gen c, -O1/-O2/-O3; bisected,
; llvm-reduce'd).
; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i64 @func_3(i32 %0, i1 %1) {
safe_udiv_32.exit:
  %2 = sext i32 %0 to i64
  %.neg = sext i1 %1 to i64
  %3 = mul i64 %2, %.neg
  ret i64 %3
}
