; @source: tests/function/src/abi/int128.c
; @llc: -O2
; @driver: tests/function/src/abi/int128.driver.c
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/int128.c'
source_filename = "tests/function/src/abi/int128.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local i128 @add3(i128 noundef %0, i128 noundef %1, i128 noundef %2) local_unnamed_addr #0 {
  %4 = add nsw i128 %1, %0
  %5 = add nsw i128 %4, %2
  ret i128 %5
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local range(i128 0, -36893488147419103230) i128 @mul_wide(i64 noundef %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = zext i64 %0 to i128
  %4 = zext i64 %1 to i128
  %5 = mul nuw i128 %4, %3
  ret i128 %5
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local range(i128 -170141183460469231731687303715884105727, -170141183460469231731687303715884105728) i128 @neg128(i128 noundef %0) local_unnamed_addr #0 {
  %2 = sub nsw i128 0, %0
  ret i128 %2
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local i64 @after5(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i128 noundef %5, i64 noundef %6) local_unnamed_addr #0 {
  %8 = add nsw i64 %1, %0
  %9 = add nsw i64 %8, %2
  %10 = add nsw i64 %9, %3
  %11 = add nsw i64 %10, %4
  %12 = trunc i128 %5 to i64
  %13 = add nsw i64 %11, %12
  %14 = lshr i128 %5, 64
  %15 = trunc nuw i128 %14 to i64
  %16 = add i64 %13, %6
  %17 = add i64 %16, %15
  ret i64 %17
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local i64 @after4(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i128 noundef %4, i64 noundef %5) local_unnamed_addr #0 {
  %7 = add nsw i64 %1, %0
  %8 = add nsw i64 %7, %2
  %9 = add nsw i64 %8, %3
  %10 = trunc i128 %4 to i64
  %11 = add nsw i64 %9, %10
  %12 = lshr i128 %4, 64
  %13 = trunc nuw i128 %12 to i64
  %14 = add i64 %11, %5
  %15 = sub i64 %14, %13
  ret i64 %15
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef i128 @pick(i32 noundef %0, i128 noundef %1, i128 noundef %2, i128 noundef %3, i128 noundef %4) local_unnamed_addr #0 {
  switch i32 %0, label %8 [
    i32 0, label %9
    i32 1, label %6
    i32 2, label %7
  ]

6:                                                ; preds = %5
  br label %9

7:                                                ; preds = %5
  br label %9

8:                                                ; preds = %5
  br label %9

9:                                                ; preds = %7, %5, %6, %8
  %10 = phi i128 [ %4, %8 ], [ %2, %6 ], [ %1, %5 ], [ %3, %7 ]
  ret i128 %10
}

; Function Attrs: nounwind uwtable
define dso_local i128 @call_back(ptr nofree noundef readonly captures(none) %0, i128 noundef %1) local_unnamed_addr #1 {
  %3 = tail call i128 %0(i128 noundef %1, i64 noundef 3) #2
  %4 = add nsw i128 %1, 1
  %5 = tail call i128 %0(i128 noundef %4, i64 noundef -2) #2
  %6 = add nsw i128 %5, %3
  ret i128 %6
}

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
