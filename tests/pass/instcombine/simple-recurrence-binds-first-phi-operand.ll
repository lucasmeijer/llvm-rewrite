; matchSimpleRecurrence(BinaryOperator) is match(I, m_c_BinOp(m_Phi(P), m_Value())): P binds to operand 0 when that
; is a phi, and a failed recurrence check on it does not retry operand 1. Here %4 = and %.3, %.4 is the step of the
; recurrence %.4 but operand 0 is the phi %.3, so LLVM doesn't fold the and recurrence (and start, step); we tried
; operand 1 too and folded everything to 0. Found by scripts/fuzz (gen c, -O1/-O2/-O3; bisected, llvm-reduce'd).
; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i32 @func_0(i1 %.not) {
  br label %1

1:                                                ; preds = %2, %0
  %.3 = phi i16 [ 0, %0 ], [ %.4, %2 ]
  br label %2

2:                                                ; preds = %3, %1
  %.4 = phi i16 [ 0, %1 ], [ %4, %3 ]
  br i1 %.not, label %1, label %3

3:                                                ; preds = %2
  %4 = and i16 %.3, %.4
  br label %2
}
