; @source: tests/e2e/src/memory/stack_realign.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/stack_realign.c'
source_filename = "tests/e2e/src/memory/stack_realign.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  store i64 0, ptr %2, align 8
  store i32 1, ptr %3, align 4
  br label %4

4:                                                ; preds = %23, %0
  %5 = load i32, ptr %3, align 4
  %6 = icmp slt i32 %5, 10
  br i1 %6, label %7, label %26

7:                                                ; preds = %4
  %8 = load i32, ptr %3, align 4
  %9 = call i32 @f32(i32 noundef %8)
  %10 = load i32, ptr %3, align 4
  %11 = call i32 @f64v(i32 noundef %10)
  %12 = add nsw i32 %9, %11
  %13 = sext i32 %12 to i64
  %14 = load i32, ptr %3, align 4
  %15 = sext i32 %14 to i64
  %16 = load i32, ptr %3, align 4
  %17 = mul nsw i32 %16, 3
  %18 = sext i32 %17 to i64
  %19 = call i64 @many(i64 noundef %15, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %18)
  %20 = add nsw i64 %13, %19
  %21 = load i64, ptr %2, align 8
  %22 = add nsw i64 %21, %20
  store i64 %22, ptr %2, align 8
  br label %23

23:                                               ; preds = %7
  %24 = load i32, ptr %3, align 4
  %25 = add nsw i32 %24, 1
  store i32 %25, ptr %3, align 4
  br label %4, !llvm.loop !5

26:                                               ; preds = %4
  %27 = load i64, ptr %2, align 8
  %28 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %27)
  ret i32 0
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f32(i32 noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca [40 x i8], align 32
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
  %6 = load i32, ptr %2, align 4
  store i32 %6, ptr %4, align 4
  store i32 0, ptr %5, align 4
  br label %7

7:                                                ; preds = %17, %1
  %8 = load i32, ptr %5, align 4
  %9 = zext i32 %8 to i64
  %10 = icmp ult i64 %9, 40
  br i1 %10, label %11, label %20

11:                                               ; preds = %7
  %12 = load i32, ptr %2, align 4
  %13 = trunc i32 %12 to i8
  %14 = load i32, ptr %5, align 4
  %15 = zext i32 %14 to i64
  %16 = getelementptr inbounds nuw [40 x i8], ptr %3, i64 0, i64 %15
  store i8 %13, ptr %16, align 1
  br label %17

17:                                               ; preds = %11
  %18 = load i32, ptr %5, align 4
  %19 = add i32 %18, 1
  store i32 %19, ptr %5, align 4
  br label %7, !llvm.loop !7

20:                                               ; preds = %7
  %21 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 0
  %22 = call i32 @check(ptr noundef %21, i64 noundef 32)
  %23 = mul nsw i32 %22, 1000
  %24 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 39
  %25 = load i8, ptr %24, align 1
  %26 = sext i8 %25 to i32
  %27 = add nsw i32 %23, %26
  %28 = load i32, ptr %4, align 4
  %29 = add nsw i32 %27, %28
  ret i32 %29
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f64v(i32 noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca [3 x i32], align 64
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  store i32 %0, ptr %2, align 4
  %8 = load i32, ptr %2, align 4
  %9 = zext i32 %8 to i64
  %10 = call ptr @llvm.stacksave.p0()
  store ptr %10, ptr %4, align 8
  %11 = alloca i32, i64 %9, align 16
  store i64 %9, ptr %5, align 8
  store i32 0, ptr %6, align 4
  br label %12

12:                                               ; preds = %21, %1
  %13 = load i32, ptr %6, align 4
  %14 = load i32, ptr %2, align 4
  %15 = icmp slt i32 %13, %14
  br i1 %15, label %16, label %24

16:                                               ; preds = %12
  %17 = load i32, ptr %6, align 4
  %18 = load i32, ptr %6, align 4
  %19 = sext i32 %18 to i64
  %20 = getelementptr inbounds i32, ptr %11, i64 %19
  store i32 %17, ptr %20, align 4
  br label %21

21:                                               ; preds = %16
  %22 = load i32, ptr %6, align 4
  %23 = add nsw i32 %22, 1
  store i32 %23, ptr %6, align 4
  br label %12, !llvm.loop !8

24:                                               ; preds = %12
  %25 = load i32, ptr %2, align 4
  %26 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0
  store i32 %25, ptr %26, align 64
  %27 = load i32, ptr %2, align 4
  %28 = sub nsw i32 %27, 1
  %29 = sext i32 %28 to i64
  %30 = getelementptr inbounds i32, ptr %11, i64 %29
  %31 = load i32, ptr %30, align 4
  %32 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1
  store i32 %31, ptr %32, align 4
  %33 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0
  %34 = call i32 @check(ptr noundef %33, i64 noundef 64)
  %35 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2
  store i32 %34, ptr %35, align 8
  %36 = load i32, ptr %2, align 4
  %37 = mul nsw i32 %36, 2
  %38 = zext i32 %37 to i64
  %39 = alloca i32, i64 %38, align 16
  store i64 %38, ptr %7, align 8
  %40 = load i32, ptr %2, align 4
  %41 = mul nsw i32 %40, 2
  %42 = sub nsw i32 %41, 1
  %43 = sext i32 %42 to i64
  %44 = getelementptr inbounds i32, ptr %39, i64 %43
  store i32 7, ptr %44, align 4
  %45 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0
  %46 = load i32, ptr %45, align 64
  %47 = mul nsw i32 %46, 100
  %48 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1
  %49 = load i32, ptr %48, align 4
  %50 = mul nsw i32 %49, 10
  %51 = add nsw i32 %47, %50
  %52 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2
  %53 = load i32, ptr %52, align 8
  %54 = add nsw i32 %51, %53
  %55 = load i32, ptr %2, align 4
  %56 = mul nsw i32 %55, 2
  %57 = sub nsw i32 %56, 1
  %58 = sext i32 %57 to i64
  %59 = getelementptr inbounds i32, ptr %39, i64 %58
  %60 = load i32, ptr %59, align 4
  %61 = mul nsw i32 %60, 1000
  %62 = add nsw i32 %54, %61
  %63 = call i32 @check(ptr noundef %11, i64 noundef 4)
  %64 = mul nsw i32 %63, 10000
  %65 = add nsw i32 %62, %64
  %66 = load ptr, ptr %4, align 8
  call void @llvm.stackrestore.p0(ptr %66)
  ret i32 %65
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @many(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7) #0 {
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca [4 x i64], align 128
  store i64 %0, ptr %9, align 8
  store i64 %1, ptr %10, align 8
  store i64 %2, ptr %11, align 8
  store i64 %3, ptr %12, align 8
  store i64 %4, ptr %13, align 8
  store i64 %5, ptr %14, align 8
  store i64 %6, ptr %15, align 8
  store i64 %7, ptr %16, align 8
  %18 = load i64, ptr %9, align 8
  %19 = load i64, ptr %13, align 8
  %20 = add nsw i64 %18, %19
  store i64 %20, ptr %17, align 8
  %21 = getelementptr inbounds i64, ptr %17, i64 1
  %22 = load i64, ptr %10, align 8
  %23 = load i64, ptr %14, align 8
  %24 = add nsw i64 %22, %23
  store i64 %24, ptr %21, align 8
  %25 = getelementptr inbounds i64, ptr %17, i64 2
  %26 = load i64, ptr %11, align 8
  %27 = load i64, ptr %15, align 8
  %28 = add nsw i64 %26, %27
  store i64 %28, ptr %25, align 8
  %29 = getelementptr inbounds i64, ptr %17, i64 3
  %30 = load i64, ptr %12, align 8
  %31 = load i64, ptr %16, align 8
  %32 = add nsw i64 %30, %31
  store i64 %32, ptr %29, align 8
  %33 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0
  %34 = load i64, ptr %33, align 128
  %35 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 1
  %36 = load i64, ptr %35, align 8
  %37 = mul nsw i64 %34, %36
  %38 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 2
  %39 = load i64, ptr %38, align 16
  %40 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 3
  %41 = load i64, ptr %40, align 8
  %42 = mul nsw i64 %39, %41
  %43 = add nsw i64 %37, %42
  %44 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0
  %45 = call i32 @check(ptr noundef %44, i64 noundef 128)
  %46 = sext i32 %45 to i64
  %47 = add nsw i64 %43, %46
  ret i64 %47
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @check(ptr noundef %0, i64 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store ptr %0, ptr %3, align 8
  store i64 %1, ptr %4, align 8
  %5 = load ptr, ptr %3, align 8
  %6 = ptrtoint ptr %5 to i64
  %7 = load i64, ptr %4, align 8
  %8 = urem i64 %6, %7
  %9 = icmp eq i64 %8, 0
  %10 = zext i1 %9 to i32
  ret i32 %10
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn }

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
