; Two spellings of one getelementptr constant: InBounds folds set only the inbounds bit, others inbounds|nusw (as
; GEPNoWrapFlags::inBounds() does). Unequal keys left two `getelementptr inbounds nuw (i8, ptr @g_arr0, i64 2)`
; constants, so the O1 InstCombine after loop rotation didn't forward the stored 0 to the load of the same address
; (FindAvailableLoadedValue compares pointers by identity) and the loop stayed. Found by scripts/fuzz (gen c, -O1;
; llvm-reduce'd).
; @opt: -O1
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@g_arr0 = external global [4 x i16]

define i32 @func_3() {
  br label %1

1:                                                ; preds = %8, %0
  %2 = phi i32 [ 1, %8 ], [ 0, %0 ]
  %3 = zext i32 %2 to i64
  %4 = getelementptr [2 x i8], ptr @g_arr0, i64 %3
  %5 = load i16, ptr %4, align 2
  %6 = icmp ult i16 %5, 1
  br i1 %6, label %7, label %8

7:                                                ; preds = %1
  ret i32 0

8:                                                ; preds = %1
  %9 = zext i32 1 to i64
  %10 = getelementptr nusw [2 x i8], ptr @g_arr0, i64 %9
  store i16 0, ptr %10, align 2
  br label %1
}
