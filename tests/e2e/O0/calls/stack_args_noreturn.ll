; @source: tests/e2e/src/calls/stack_args_noreturn.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/stack_args_noreturn.c'
source_filename = "tests/e2e/src/calls/stack_args_noreturn.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [8 x i8] c"%d %lu\0A\00", align 1
@seed = dso_local global i64 81985529216486895, align 8
@stdout = external global ptr, align 8

; Function Attrs: noinline nounwind uwtable
define dso_local void @show(i32 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7, i64 noundef %8) #0 {
  %10 = alloca i32, align 4
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca [8 x i64], align 16
  %20 = alloca i64, align 8
  %21 = alloca i32, align 4
  store i32 %0, ptr %10, align 4
  store i64 %1, ptr %11, align 8
  store i64 %2, ptr %12, align 8
  store i64 %3, ptr %13, align 8
  store i64 %4, ptr %14, align 8
  store i64 %5, ptr %15, align 8
  store i64 %6, ptr %16, align 8
  store i64 %7, ptr %17, align 8
  store i64 %8, ptr %18, align 8
  %22 = load i64, ptr %11, align 8
  store i64 %22, ptr %19, align 8
  %23 = getelementptr inbounds i64, ptr %19, i64 1
  %24 = load i64, ptr %12, align 8
  store i64 %24, ptr %23, align 8
  %25 = getelementptr inbounds i64, ptr %19, i64 2
  %26 = load i64, ptr %13, align 8
  store i64 %26, ptr %25, align 8
  %27 = getelementptr inbounds i64, ptr %19, i64 3
  %28 = load i64, ptr %14, align 8
  store i64 %28, ptr %27, align 8
  %29 = getelementptr inbounds i64, ptr %19, i64 4
  %30 = load i64, ptr %15, align 8
  store i64 %30, ptr %29, align 8
  %31 = getelementptr inbounds i64, ptr %19, i64 5
  %32 = load i64, ptr %16, align 8
  store i64 %32, ptr %31, align 8
  %33 = getelementptr inbounds i64, ptr %19, i64 6
  %34 = load i64, ptr %17, align 8
  store i64 %34, ptr %33, align 8
  %35 = getelementptr inbounds i64, ptr %19, i64 7
  %36 = load i64, ptr %18, align 8
  store i64 %36, ptr %35, align 8
  store i64 0, ptr %20, align 8
  store i32 0, ptr %21, align 4
  br label %37

37:                                               ; preds = %54, %9
  %38 = load i32, ptr %21, align 4
  %39 = load i32, ptr %10, align 4
  %40 = icmp slt i32 %38, %39
  br i1 %40, label %41, label %44

41:                                               ; preds = %37
  %42 = load i32, ptr %21, align 4
  %43 = icmp slt i32 %42, 8
  br label %44

44:                                               ; preds = %41, %37
  %45 = phi i1 [ false, %37 ], [ %43, %41 ]
  br i1 %45, label %46, label %57

46:                                               ; preds = %44
  %47 = load i64, ptr %20, align 8
  %48 = mul i64 %47, 31
  %49 = load i32, ptr %21, align 4
  %50 = sext i32 %49 to i64
  %51 = getelementptr inbounds [8 x i64], ptr %19, i64 0, i64 %50
  %52 = load i64, ptr %51, align 8
  %53 = add i64 %48, %52
  store i64 %53, ptr %20, align 8
  br label %54

54:                                               ; preds = %46
  %55 = load i32, ptr %21, align 4
  %56 = add nsw i32 %55, 1
  store i32 %56, ptr %21, align 4
  br label %37, !llvm.loop !5

57:                                               ; preds = %44
  %58 = load i32, ptr %10, align 4
  %59 = load i64, ptr %20, align 8
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %58, i64 noundef %59)
  ret void
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  %4 = load volatile i64, ptr @seed, align 8
  store i64 %4, ptr %2, align 8
  call void @show(i32 noundef 6, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 0, i64 noundef 0)
  %5 = load i64, ptr %2, align 8
  call void @show(i32 noundef 7, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %5, i64 noundef 0)
  %6 = load i64, ptr %2, align 8
  call void @show(i32 noundef 8, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %6)
  %7 = load i64, ptr %2, align 8
  %8 = load i64, ptr %2, align 8
  %9 = load i64, ptr %2, align 8
  %10 = load i64, ptr %2, align 8
  %11 = load i64, ptr %2, align 8
  %12 = load i64, ptr %2, align 8
  %13 = load i64, ptr %2, align 8
  %14 = load i64, ptr %2, align 8
  call void @show(i32 noundef 8, i64 noundef %7, i64 noundef %8, i64 noundef %9, i64 noundef %10, i64 noundef %11, i64 noundef %12, i64 noundef %13, i64 noundef %14)
  %15 = load volatile i64, ptr @seed, align 8
  %16 = add nsw i64 %15, 42
  store i64 %16, ptr %3, align 8
  %17 = load i64, ptr %3, align 8
  %18 = load i64, ptr %3, align 8
  %19 = add nsw i64 %18, 1
  %20 = load i64, ptr %3, align 8
  %21 = add nsw i64 %20, 2
  call void @show(i32 noundef 8, i64 noundef %17, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %19, i64 noundef %21)
  %22 = load ptr, ptr @stdout, align 8
  %23 = call i32 @fflush(ptr noundef %22)
  call void @exit(i32 noundef 0) #3
  unreachable
}

declare i32 @fflush(ptr noundef) #1

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
