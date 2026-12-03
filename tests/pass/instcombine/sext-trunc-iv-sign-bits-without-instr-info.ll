; InstCombiner::ComputeNumSignBits(Op, CxtI) forwards its Depth argument (0) into llvm::ComputeNumSignBits'
; UseInstrInfo parameter, so the query ignores nsw: the add-nsw recurrence no longer makes the counter's known bits
; non-negative, computeKnownBits falls through to the loop branch (`icmp ult %next, 11`) and finds 60 sign bits for
; zext(%iv), and sext(trunc %iv) becomes zext nneg %iv instead of shl/ashr. Found by scripts/fuzz (gen c, -O2).
; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define fastcc i8 @func_3(ptr %0) {
  br label %safe_udiv_32.exit68

2:                                                ; preds = %safe_udiv_32.exit68
  ret i8 0

safe_udiv_32.exit68:                              ; preds = %safe_udiv_32.exit68, %1
  %.05475 = phi i32 [ 0, %1 ], [ %5, %safe_udiv_32.exit68 ]
  %3 = trunc i32 %.05475 to i8
  %4 = sext i8 %3 to i64
  store i64 %4, ptr %0, align 8
  %5 = add nsw i32 %.05475, 1
  %6 = icmp ult i32 %5, 11
  br i1 %6, label %safe_udiv_32.exit68, label %2
}
