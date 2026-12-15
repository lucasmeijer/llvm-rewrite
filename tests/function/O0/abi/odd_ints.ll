; @source: tests/function/src/abi/odd_ints.c
; @llc: -O0
; @driver: tests/function/src/abi/odd_ints.driver.c
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/odd_ints.c'
source_filename = "tests/function/src/abi/odd_ints.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.c3 = type { i8, i8, i8 }
%struct.c5 = type { [5 x i8] }
%struct.s6 = type { i16, i16, i16 }
%struct.c7 = type { [7 x i8] }

@g_bf = dso_local global { i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i8 5, i8 0, i8 0, i8 64, i8 -2, i8 -1, i8 -1, i8 127, i8 50 }, align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c3(i24 %0) #0 {
  %2 = alloca %struct.c3, align 1
  store i24 %0, ptr %2, align 1
  %3 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0
  %4 = load i8, ptr %3, align 1
  %5 = sext i8 %4 to i32
  %6 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1
  %7 = load i8, ptr %6, align 1
  %8 = sext i8 %7 to i32
  %9 = mul nsw i32 %8, 3
  %10 = add nsw i32 %5, %9
  %11 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2
  %12 = load i8, ptr %11, align 1
  %13 = sext i8 %12 to i32
  %14 = mul nsw i32 %13, 5
  %15 = add nsw i32 %10, %14
  ret i32 %15
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c5(i40 %0) #0 {
  %2 = alloca %struct.c5, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = getelementptr inbounds nuw %struct.c5, ptr %2, i32 0, i32 0
  store i40 %0, ptr %5, align 1
  store i32 0, ptr %3, align 4
  store i32 0, ptr %4, align 4
  br label %6

6:                                                ; preds = %19, %1
  %7 = load i32, ptr %4, align 4
  %8 = icmp slt i32 %7, 5
  br i1 %8, label %9, label %22

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4
  %11 = mul nsw i32 %10, 3
  %12 = getelementptr inbounds nuw %struct.c5, ptr %2, i32 0, i32 0
  %13 = load i32, ptr %4, align 4
  %14 = sext i32 %13 to i64
  %15 = getelementptr inbounds [5 x i8], ptr %12, i64 0, i64 %14
  %16 = load i8, ptr %15, align 1
  %17 = sext i8 %16 to i32
  %18 = add nsw i32 %11, %17
  store i32 %18, ptr %3, align 4
  br label %19

19:                                               ; preds = %9
  %20 = load i32, ptr %4, align 4
  %21 = add nsw i32 %20, 1
  store i32 %21, ptr %4, align 4
  br label %6, !llvm.loop !5

22:                                               ; preds = %6
  %23 = load i32, ptr %3, align 4
  ret i32 %23
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_s6(i48 %0) #0 {
  %2 = alloca %struct.s6, align 2
  store i48 %0, ptr %2, align 2
  %3 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 0
  %4 = load i16, ptr %3, align 2
  %5 = sext i16 %4 to i32
  %6 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 1
  %7 = load i16, ptr %6, align 2
  %8 = sext i16 %7 to i32
  %9 = mul nsw i32 %8, 2
  %10 = sub nsw i32 %5, %9
  %11 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 2
  %12 = load i16, ptr %11, align 2
  %13 = sext i16 %12 to i32
  %14 = mul nsw i32 %13, 4
  %15 = add nsw i32 %10, %14
  ret i32 %15
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c7(i56 %0) #0 {
  %2 = alloca %struct.c7, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0
  store i56 %0, ptr %5, align 1
  store i32 0, ptr %3, align 4
  store i32 0, ptr %4, align 4
  br label %6

6:                                                ; preds = %19, %1
  %7 = load i32, ptr %4, align 4
  %8 = icmp slt i32 %7, 7
  br i1 %8, label %9, label %22

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4
  %11 = mul nsw i32 %10, 2
  %12 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0
  %13 = load i32, ptr %4, align 4
  %14 = sext i32 %13 to i64
  %15 = getelementptr inbounds [7 x i8], ptr %12, i64 0, i64 %14
  %16 = load i8, ptr %15, align 1
  %17 = sext i8 %16 to i32
  %18 = add nsw i32 %11, %17
  store i32 %18, ptr %3, align 4
  br label %19

19:                                               ; preds = %9
  %20 = load i32, ptr %4, align 4
  %21 = add nsw i32 %20, 1
  store i32 %21, ptr %4, align 4
  br label %6, !llvm.loop !7

22:                                               ; preds = %6
  %23 = load i32, ptr %3, align 4
  ret i32 %23
}

; Function Attrs: noinline nounwind uwtable
define dso_local i24 @mk_c3(i32 noundef %0) #0 {
  %2 = alloca %struct.c3, align 1
  %3 = alloca i32, align 4
  %4 = alloca i24, align 4
  store i32 %0, ptr %3, align 4
  %5 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0
  %6 = load i32, ptr %3, align 4
  %7 = trunc i32 %6 to i8
  store i8 %7, ptr %5, align 1
  %8 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1
  %9 = load i32, ptr %3, align 4
  %10 = add nsw i32 %9, 1
  %11 = trunc i32 %10 to i8
  store i8 %11, ptr %8, align 1
  %12 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2
  %13 = load i32, ptr %3, align 4
  %14 = add nsw i32 %13, 2
  %15 = trunc i32 %14 to i8
  store i8 %15, ptr %12, align 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 1 %2, i64 3, i1 false)
  %16 = load i24, ptr %4, align 4
  ret i24 %16
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i48 @mk_s6(i32 noundef %0) #0 {
  %2 = alloca %struct.s6, align 2
  %3 = alloca i32, align 4
  %4 = alloca i48, align 8
  store i32 %0, ptr %3, align 4
  %5 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 0
  %6 = load i32, ptr %3, align 4
  %7 = trunc i32 %6 to i16
  store i16 %7, ptr %5, align 2
  %8 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 1
  %9 = load i32, ptr %3, align 4
  %10 = sub nsw i32 0, %9
  %11 = trunc i32 %10 to i16
  store i16 %11, ptr %8, align 2
  %12 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 2
  %13 = load i32, ptr %3, align 4
  %14 = mul nsw i32 %13, 3
  %15 = trunc i32 %14 to i16
  store i16 %15, ptr %12, align 2
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 2 %2, i64 6, i1 false)
  %16 = load i48, ptr %4, align 8
  ret i48 %16
}

; Function Attrs: noinline nounwind uwtable
define dso_local i56 @mk_c7(i32 noundef %0) #0 {
  %2 = alloca %struct.c7, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i56, align 8
  store i32 %0, ptr %3, align 4
  store i32 0, ptr %4, align 4
  br label %6

6:                                                ; preds = %18, %1
  %7 = load i32, ptr %4, align 4
  %8 = icmp slt i32 %7, 7
  br i1 %8, label %9, label %21

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4
  %11 = load i32, ptr %4, align 4
  %12 = add nsw i32 %10, %11
  %13 = trunc i32 %12 to i8
  %14 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0
  %15 = load i32, ptr %4, align 4
  %16 = sext i32 %15 to i64
  %17 = getelementptr inbounds [7 x i8], ptr %14, i64 0, i64 %16
  store i8 %13, ptr %17, align 1
  br label %18

18:                                               ; preds = %9
  %19 = load i32, ptr %4, align 4
  %20 = add nsw i32 %19, 1
  store i32 %20, ptr %4, align 4
  br label %6, !llvm.loop !8

21:                                               ; preds = %6
  %22 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %5, ptr align 1 %22, i64 7, i1 false)
  %23 = load i56, ptr %5, align 8
  ret i56 %23
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @pass_c3(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca %struct.c3, align 1
  %6 = alloca i24, align 4
  store ptr %0, ptr %3, align 8
  store i32 %1, ptr %4, align 4
  %7 = load ptr, ptr %3, align 8
  %8 = load i32, ptr %4, align 4
  %9 = call i24 @mk_c3(i32 noundef %8)
  store i24 %9, ptr %5, align 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %6, ptr align 1 %5, i64 3, i1 false)
  %10 = load i24, ptr %6, align 4
  %11 = call i32 %7(i24 %10)
  ret i32 %11
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @bf_read() #0 {
  %1 = load i72, ptr @g_bf, align 1
  %2 = shl i72 %1, 42
  %3 = ashr i72 %2, 42
  %4 = trunc i72 %3 to i64
  %5 = load i72, ptr @g_bf, align 1
  %6 = shl i72 %5, 9
  %7 = ashr i72 %6, 39
  %8 = trunc i72 %7 to i64
  %9 = mul nsw i64 %8, 3
  %10 = add nsw i64 %4, %9
  %11 = load i72, ptr @g_bf, align 1
  %12 = ashr i72 %11, 63
  %13 = trunc i72 %12 to i64
  %14 = trunc i64 %13 to i32
  %15 = mul nsw i32 %14, 7
  %16 = sext i32 %15 to i64
  %17 = add nsw i64 %10, %16
  ret i64 %17
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @bf_write(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
  %3 = load i64, ptr %2, align 8
  %4 = zext i64 %3 to i72
  %5 = load i72, ptr @g_bf, align 1
  %6 = and i72 %4, 1073741823
  %7 = and i72 %5, -1073741824
  %8 = or i72 %7, %6
  store i72 %8, ptr @g_bf, align 1
  %9 = shl i72 %6, 42
  %10 = ashr i72 %9, 42
  %11 = trunc i72 %10 to i64
  %12 = load i64, ptr %2, align 8
  %13 = sub nsw i64 0, %12
  %14 = mul nsw i64 %13, 3
  %15 = zext i64 %14 to i72
  %16 = load i72, ptr @g_bf, align 1
  %17 = and i72 %15, 8589934591
  %18 = shl i72 %17, 30
  %19 = and i72 %16, -9223372035781033985
  %20 = or i72 %19, %18
  store i72 %20, ptr @g_bf, align 1
  %21 = shl i72 %17, 39
  %22 = ashr i72 %21, 39
  %23 = trunc i72 %22 to i64
  %24 = load i64, ptr %2, align 8
  %25 = zext i64 %24 to i72
  %26 = load i72, ptr @g_bf, align 1
  %27 = and i72 %25, 511
  %28 = shl i72 %27, 63
  %29 = and i72 %26, 9223372036854775807
  %30 = or i72 %29, %28
  store i72 %30, ptr @g_bf, align 1
  %31 = shl i72 %27, 63
  %32 = ashr i72 %31, 63
  %33 = trunc i72 %32 to i64
  ret void
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
!7 = distinct !{!7, !6}
!8 = distinct !{!8, !6}
