; LoopVectorize's willGenerateVectors checks every type in getContainedTypes(WideTy): after inlining, the loop has a
; sadd.with.overflow call whose widened result is a struct of vectors, and each element is costed separately (we
; asked the TTI for the value type of the struct and failed). Found by scripts/fuzz (gen c, -O2; llvm-reduce'd).
; @opt: -O2
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@g_arr1 = external global [8 x i32]

define i64 @func_2(i32 %0) {
  br label %2

2:                                                ; preds = %5, %1
  %.0 = phi i32 [ 0, %1 ], [ %6, %5 ]
  %3 = icmp ult i32 %.0, %0
  br i1 %3, label %5, label %4

4:                                                ; preds = %2
  ret i64 0

5:                                                ; preds = %2
  %6 = add i32 %.0, 1
  %7 = and i32 %6, 7
  %8 = load i32, ptr @g_arr1, align 16
  %9 = call i32 @safe_add_i32(i32 %0, i32 %8)
  %10 = zext i32 %7 to i64
  %11 = getelementptr [4 x i8], ptr @g_arr1, i64 %10
  store i32 %9, ptr %11, align 4
  br label %2
}

define i32 @safe_add_i32(i32 %0, i32 %1) {
common.ret:
  %2 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %0, i32 %1)
  %3 = extractvalue { i32, i1 } %2, 1
  %. = zext i1 %3 to i32
  ret i32 %.
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #0

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
