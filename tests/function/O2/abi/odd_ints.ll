; @source: tests/function/src/abi/odd_ints.c
; @llc: -O2
; @driver: tests/function/src/abi/odd_ints.driver.c
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/odd_ints.c'
source_filename = "tests/function/src/abi/odd_ints.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@g_bf = dso_local local_unnamed_addr global { i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i8 5, i8 0, i8 0, i8 64, i8 -2, i8 -1, i8 -1, i8 127, i8 50 }, align 16

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local range(i32 -1152, 1144) i32 @sum_c3(i24 %0) local_unnamed_addr #0 {
  %2 = zext i24 %0 to i32
  %3 = lshr i24 %0, 8
  %4 = zext nneg i24 %3 to i32
  %5 = lshr i24 %0, 16
  %6 = zext nneg i24 %5 to i32
  %7 = shl i32 %2, 24
  %8 = ashr exact i32 %7, 24
  %9 = shl i32 %4, 24
  %10 = ashr exact i32 %9, 24
  %11 = mul nsw i32 %10, 3
  %12 = add nsw i32 %11, %8
  %13 = shl nuw i32 %6, 24
  %14 = ashr exact i32 %13, 24
  %15 = mul nsw i32 %14, 5
  %16 = add nsw i32 %12, %15
  ret i32 %16
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local range(i32 -15488, 15368) i32 @sum_c5(i40 %0) local_unnamed_addr #0 {
  %2 = trunc i40 %0 to i8
  %3 = lshr i40 %0, 8
  %4 = trunc i40 %3 to i8
  %5 = lshr i40 %0, 16
  %6 = trunc i40 %5 to i8
  %7 = lshr i40 %0, 24
  %8 = trunc i40 %7 to i8
  %9 = sext i8 %2 to i32
  %10 = mul nsw i32 %9, 3
  %11 = sext i8 %4 to i32
  %12 = add nsw i32 %10, %11
  %13 = mul nsw i32 %12, 3
  %14 = sext i8 %6 to i32
  %15 = add nsw i32 %13, %14
  %16 = mul nsw i32 %15, 3
  %17 = sext i8 %8 to i32
  %18 = add nsw i32 %16, %17
  %19 = mul nsw i32 %18, 3
  %20 = ashr i40 %0, 32
  %21 = trunc nsw i40 %20 to i32
  %22 = add nsw i32 %19, %21
  ret i32 %22
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local range(i32 -229374, 229372) i32 @sum_s6(i48 %0) local_unnamed_addr #0 {
  %2 = trunc i48 %0 to i16
  %3 = lshr i48 %0, 16
  %4 = trunc i48 %3 to i16
  %5 = sext i16 %2 to i32
  %6 = sext i16 %4 to i32
  %7 = ashr i48 %0, 30
  %8 = trunc nsw i48 %7 to i32
  %9 = and i32 %8, -4
  %10 = add nsw i32 %9, %5
  %11 = shl nsw i32 %6, 1
  %12 = sub nsw i32 %10, %11
  ret i32 %12
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local range(i32 -16256, 16130) i32 @sum_c7(i56 %0) local_unnamed_addr #0 {
  %2 = trunc i56 %0 to i8
  %3 = lshr i56 %0, 8
  %4 = trunc i56 %3 to i8
  %5 = lshr i56 %0, 16
  %6 = trunc i56 %5 to i8
  %7 = lshr i56 %0, 24
  %8 = trunc i56 %7 to i8
  %9 = lshr i56 %0, 32
  %10 = trunc i56 %9 to i8
  %11 = lshr i56 %0, 40
  %12 = trunc i56 %11 to i8
  %13 = sext i8 %2 to i32
  %14 = sext i8 %4 to i32
  %15 = shl nsw i32 %13, 2
  %16 = shl nsw i32 %14, 1
  %17 = add nsw i32 %15, %16
  %18 = sext i8 %6 to i32
  %19 = add nsw i32 %17, %18
  %20 = sext i8 %8 to i32
  %21 = shl nsw i32 %19, 2
  %22 = shl nsw i32 %20, 1
  %23 = add nsw i32 %21, %22
  %24 = sext i8 %10 to i32
  %25 = add nsw i32 %23, %24
  %26 = sext i8 %12 to i32
  %27 = shl nsw i32 %25, 2
  %28 = shl nsw i32 %26, 1
  %29 = add nsw i32 %27, %28
  %30 = ashr i56 %0, 48
  %31 = trunc nsw i56 %30 to i32
  %32 = add nsw i32 %29, %31
  ret i32 %32
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local i24 @mk_c3(i32 noundef %0) local_unnamed_addr #0 {
  %2 = trunc i32 %0 to i8
  %3 = add i8 %2, 1
  %4 = add i8 %2, 2
  %5 = zext i8 %4 to i24
  %6 = shl nuw i24 %5, 16
  %7 = zext i8 %3 to i24
  %8 = shl nuw nsw i24 %7, 8
  %9 = or disjoint i24 %6, %8
  %10 = trunc i32 %0 to i24
  %11 = and i24 %10, 255
  %12 = or disjoint i24 %9, %11
  ret i24 %12
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local i48 @mk_s6(i32 noundef %0) local_unnamed_addr #0 {
  %2 = trunc i32 %0 to i16
  %3 = sub i16 0, %2
  %4 = mul i16 %2, 3
  %5 = zext i16 %4 to i48
  %6 = shl nuw i48 %5, 32
  %7 = zext i16 %3 to i48
  %8 = shl nuw nsw i48 %7, 16
  %9 = or disjoint i48 %6, %8
  %10 = and i32 %0, 65535
  %11 = zext nneg i32 %10 to i48
  %12 = or disjoint i48 %9, %11
  ret i48 %12
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local i56 @mk_c7(i32 noundef %0) local_unnamed_addr #0 {
  %2 = trunc i32 %0 to i8
  %3 = add i8 %2, 1
  %4 = trunc i32 %0 to i8
  %5 = add i8 %4, 2
  %6 = trunc i32 %0 to i8
  %7 = add i8 %6, 3
  %8 = trunc i32 %0 to i8
  %9 = add i8 %8, 4
  %10 = trunc i32 %0 to i8
  %11 = add i8 %10, 5
  %12 = trunc i32 %0 to i8
  %13 = add i8 %12, 6
  %14 = zext i8 %13 to i56
  %15 = shl nuw i56 %14, 48
  %16 = zext i8 %11 to i56
  %17 = shl nuw nsw i56 %16, 40
  %18 = or disjoint i56 %15, %17
  %19 = zext i8 %9 to i56
  %20 = shl nuw nsw i56 %19, 32
  %21 = or disjoint i56 %18, %20
  %22 = zext i8 %7 to i56
  %23 = shl nuw nsw i56 %22, 24
  %24 = or disjoint i56 %21, %23
  %25 = zext i8 %5 to i56
  %26 = shl nuw nsw i56 %25, 16
  %27 = or disjoint i56 %24, %26
  %28 = zext i8 %3 to i56
  %29 = shl nuw nsw i56 %28, 8
  %30 = and i32 %0, 255
  %31 = zext nneg i32 %30 to i56
  %32 = or disjoint i56 %27, %29
  %33 = or i56 %32, %31
  ret i56 %33
}

; Function Attrs: nounwind uwtable
define dso_local i32 @pass_c3(ptr nofree noundef readonly captures(none) %0, i32 noundef %1) local_unnamed_addr #1 {
  %3 = trunc i32 %1 to i8
  %4 = add i8 %3, 1
  %5 = add i8 %3, 2
  %6 = zext i8 %5 to i24
  %7 = shl nuw i24 %6, 16
  %8 = zext i8 %4 to i24
  %9 = shl nuw nsw i24 %8, 8
  %10 = or disjoint i24 %7, %9
  %11 = trunc i32 %1 to i24
  %12 = and i24 %11, 255
  %13 = or disjoint i24 %10, %12
  %14 = tail call i32 %0(i24 %13) #4
  ret i32 %14
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define dso_local range(i64 -13421774592, 13421774582) i64 @bf_read() local_unnamed_addr #2 {
  %1 = load i72, ptr @g_bf, align 16
  %2 = shl i72 %1, 42
  %3 = ashr exact i72 %2, 42
  %4 = trunc nsw i72 %3 to i64
  %5 = shl i72 %1, 9
  %6 = ashr i72 %5, 39
  %7 = trunc nsw i72 %6 to i64
  %8 = mul nsw i64 %7, 3
  %9 = ashr i72 %1, 63
  %10 = trunc nsw i72 %9 to i64
  %11 = mul nsw i64 %10, 7
  %12 = add nsw i64 %11, %4
  %13 = add nsw i64 %12, %8
  ret i64 %13
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @bf_write(i64 noundef %0) local_unnamed_addr #3 {
  %2 = zext i64 %0 to i72
  %3 = and i72 %2, 1073741823
  %4 = mul i64 %0, 9223372033633550336
  %5 = shl i72 %2, 63
  %6 = and i64 %4, 9223372035781033984
  %7 = zext nneg i64 %6 to i72
  %8 = or disjoint i72 %3, %7
  %9 = or disjoint i72 %8, %5
  store i72 %9, ptr @g_bf, align 16
  ret void
}

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nofree norecurse nosync nounwind willreturn memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nofree norecurse nosync nounwind willreturn memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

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
