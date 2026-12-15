; @source: tests/function/src/abi/int128.c
; @llc: -O0
; @driver: tests/function/src/abi/int128.driver.c
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/int128.c'
source_filename = "tests/function/src/abi/int128.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @add3(i128 noundef %0, i128 noundef %1, i128 noundef %2) #0 {
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  %6 = alloca i128, align 16
  store i128 %0, ptr %4, align 16
  store i128 %1, ptr %5, align 16
  store i128 %2, ptr %6, align 16
  %7 = load i128, ptr %4, align 16
  %8 = load i128, ptr %5, align 16
  %9 = add nsw i128 %7, %8
  %10 = load i128, ptr %6, align 16
  %11 = add nsw i128 %9, %10
  ret i128 %11
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @mul_wide(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
  store i64 %1, ptr %4, align 8
  %5 = load i64, ptr %3, align 8
  %6 = zext i64 %5 to i128
  %7 = load i64, ptr %4, align 8
  %8 = zext i64 %7 to i128
  %9 = mul i128 %6, %8
  ret i128 %9
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @neg128(i128 noundef %0) #0 {
  %2 = alloca i128, align 16
  store i128 %0, ptr %2, align 16
  %3 = load i128, ptr %2, align 16
  %4 = sub nsw i128 0, %3
  ret i128 %4
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @after5(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i128 noundef %5, i64 noundef %6) #0 {
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i128, align 16
  %14 = alloca i64, align 8
  store i64 %0, ptr %8, align 8
  store i64 %1, ptr %9, align 8
  store i64 %2, ptr %10, align 8
  store i64 %3, ptr %11, align 8
  store i64 %4, ptr %12, align 8
  store i128 %5, ptr %13, align 16
  store i64 %6, ptr %14, align 8
  %15 = load i64, ptr %8, align 8
  %16 = load i64, ptr %9, align 8
  %17 = add nsw i64 %15, %16
  %18 = load i64, ptr %10, align 8
  %19 = add nsw i64 %17, %18
  %20 = load i64, ptr %11, align 8
  %21 = add nsw i64 %19, %20
  %22 = load i64, ptr %12, align 8
  %23 = add nsw i64 %21, %22
  %24 = load i128, ptr %13, align 16
  %25 = trunc i128 %24 to i64
  %26 = add nsw i64 %23, %25
  %27 = load i128, ptr %13, align 16
  %28 = ashr i128 %27, 64
  %29 = trunc i128 %28 to i64
  %30 = add nsw i64 %26, %29
  %31 = load i64, ptr %14, align 8
  %32 = add nsw i64 %30, %31
  ret i64 %32
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @after4(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i128 noundef %4, i64 noundef %5) #0 {
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i128, align 16
  %12 = alloca i64, align 8
  store i64 %0, ptr %7, align 8
  store i64 %1, ptr %8, align 8
  store i64 %2, ptr %9, align 8
  store i64 %3, ptr %10, align 8
  store i128 %4, ptr %11, align 16
  store i64 %5, ptr %12, align 8
  %13 = load i64, ptr %7, align 8
  %14 = load i64, ptr %8, align 8
  %15 = add nsw i64 %13, %14
  %16 = load i64, ptr %9, align 8
  %17 = add nsw i64 %15, %16
  %18 = load i64, ptr %10, align 8
  %19 = add nsw i64 %17, %18
  %20 = load i128, ptr %11, align 16
  %21 = trunc i128 %20 to i64
  %22 = add nsw i64 %19, %21
  %23 = load i128, ptr %11, align 16
  %24 = ashr i128 %23, 64
  %25 = trunc i128 %24 to i64
  %26 = sub nsw i64 %22, %25
  %27 = load i64, ptr %12, align 8
  %28 = add nsw i64 %26, %27
  ret i64 %28
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @pick(i32 noundef %0, i128 noundef %1, i128 noundef %2, i128 noundef %3, i128 noundef %4) #0 {
  %6 = alloca i32, align 4
  %7 = alloca i128, align 16
  %8 = alloca i128, align 16
  %9 = alloca i128, align 16
  %10 = alloca i128, align 16
  store i32 %0, ptr %6, align 4
  store i128 %1, ptr %7, align 16
  store i128 %2, ptr %8, align 16
  store i128 %3, ptr %9, align 16
  store i128 %4, ptr %10, align 16
  %11 = load i32, ptr %6, align 4
  %12 = icmp eq i32 %11, 0
  br i1 %12, label %13, label %15

13:                                               ; preds = %5
  %14 = load i128, ptr %7, align 16
  br label %31

15:                                               ; preds = %5
  %16 = load i32, ptr %6, align 4
  %17 = icmp eq i32 %16, 1
  br i1 %17, label %18, label %20

18:                                               ; preds = %15
  %19 = load i128, ptr %8, align 16
  br label %29

20:                                               ; preds = %15
  %21 = load i32, ptr %6, align 4
  %22 = icmp eq i32 %21, 2
  br i1 %22, label %23, label %25

23:                                               ; preds = %20
  %24 = load i128, ptr %9, align 16
  br label %27

25:                                               ; preds = %20
  %26 = load i128, ptr %10, align 16
  br label %27

27:                                               ; preds = %25, %23
  %28 = phi i128 [ %24, %23 ], [ %26, %25 ]
  br label %29

29:                                               ; preds = %27, %18
  %30 = phi i128 [ %19, %18 ], [ %28, %27 ]
  br label %31

31:                                               ; preds = %29, %13
  %32 = phi i128 [ %14, %13 ], [ %30, %29 ]
  ret i128 %32
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @call_back(ptr noundef %0, i128 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i128, align 16
  store ptr %0, ptr %3, align 8
  store i128 %1, ptr %4, align 16
  %5 = load ptr, ptr %3, align 8
  %6 = load i128, ptr %4, align 16
  %7 = call i128 %5(i128 noundef %6, i64 noundef 3)
  %8 = load ptr, ptr %3, align 8
  %9 = load i128, ptr %4, align 16
  %10 = add nsw i128 %9, 1
  %11 = call i128 %8(i128 noundef %10, i64 noundef -2)
  %12 = add nsw i128 %7, %11
  ret i128 %12
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
