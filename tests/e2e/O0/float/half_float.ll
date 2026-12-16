; @source: tests/e2e/src/float/half_float.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/half_float.c'
source_filename = "tests/e2e/src/float/half_float.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@fs = internal global [10 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float 3.333330e-01, float -2.750000e+00, float 6.550400e+04, float 7.000000e+04, float f0x3727C5AC, float 6.100000e-05, float f0x322BCC77], align 16
@.str = private unnamed_addr constant [20 x i8] c"%d: %a %a %a %d %d\0A\00", align 1
@.str.1 = private unnamed_addr constant [8 x i8] c"acc %a\0A\00", align 1
@.str.2 = private unnamed_addr constant [15 x i8] c"i %d %a %a %a\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca half, align 2
  %4 = alloca i32, align 4
  %5 = alloca half, align 2
  %6 = alloca i32, align 4
  %7 = alloca half, align 2
  %8 = alloca half, align 2
  store i32 0, ptr %1, align 4
  store i32 10, ptr %2, align 4
  store half 0.000000e+00, ptr %3, align 2
  store i32 0, ptr %4, align 4
  br label %9

9:                                                ; preds = %47, %0
  %10 = load i32, ptr %4, align 4
  %11 = load i32, ptr %2, align 4
  %12 = icmp slt i32 %10, %11
  br i1 %12, label %13, label %50

13:                                               ; preds = %9
  %14 = load i32, ptr %4, align 4
  %15 = sext i32 %14 to i64
  %16 = getelementptr inbounds [10 x float], ptr @fs, i64 0, i64 %15
  %17 = load volatile float, ptr %16, align 4
  %18 = fptrunc float %17 to half
  store half %18, ptr %5, align 2
  %19 = load half, ptr %5, align 2
  %20 = load half, ptr %3, align 2
  %21 = call half @mad(half noundef %19, half noundef 5.000000e-01, half noundef %20)
  store half %21, ptr %3, align 2
  %22 = load i32, ptr %4, align 4
  %23 = load half, ptr %5, align 2
  %24 = fpext half %23 to double
  %25 = load half, ptr %5, align 2
  %26 = call half @neg(half noundef %25)
  %27 = fpext half %26 to double
  %28 = load half, ptr %5, align 2
  %29 = fpext half %28 to float
  %30 = fdiv float %29, 3.000000e+00
  %31 = fptrunc float %30 to half
  %32 = fpext half %31 to double
  %33 = load half, ptr %5, align 2
  %34 = fcmp olt half %33, 3.000000e+04
  br i1 %34, label %35, label %41

35:                                               ; preds = %13
  %36 = load half, ptr %5, align 2
  %37 = fcmp ogt half %36, -3.000000e+04
  br i1 %37, label %38, label %41

38:                                               ; preds = %35
  %39 = load half, ptr %5, align 2
  %40 = fptosi half %39 to i32
  br label %42

41:                                               ; preds = %35, %13
  br label %42

42:                                               ; preds = %41, %38
  %43 = phi i32 [ %40, %38 ], [ 0, %41 ]
  %44 = load half, ptr %5, align 2
  %45 = call i32 @less(half noundef %44, half noundef 1.000000e+00)
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %22, double noundef %24, double noundef %27, double noundef %32, i32 noundef %43, i32 noundef %45)
  br label %47

47:                                               ; preds = %42
  %48 = load i32, ptr %4, align 4
  %49 = add nsw i32 %48, 1
  store i32 %49, ptr %4, align 4
  br label %9, !llvm.loop !5

50:                                               ; preds = %9
  %51 = load half, ptr %3, align 2
  %52 = fpext half %51 to double
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %52)
  store i32 -3, ptr %6, align 4
  br label %54

54:                                               ; preds = %75, %50
  %55 = load i32, ptr %6, align 4
  %56 = icmp sle i32 %55, 3
  br i1 %56, label %57, label %78

57:                                               ; preds = %54
  %58 = load i32, ptr %6, align 4
  %59 = mul nsw i32 %58, 1000
  %60 = sitofp i32 %59 to half
  store half %60, ptr %7, align 2
  %61 = load i32, ptr %6, align 4
  %62 = sitofp i32 %61 to double
  %63 = fmul double %62, 1.000000e-01
  %64 = fptrunc double %63 to half
  store half %64, ptr %8, align 2
  %65 = load i32, ptr %6, align 4
  %66 = load half, ptr %7, align 2
  %67 = fpext half %66 to double
  %68 = load half, ptr %8, align 2
  %69 = fpext half %68 to double
  %70 = load i32, ptr %6, align 4
  %71 = add nsw i32 %70, 3
  %72 = uitofp i32 %71 to half
  %73 = fpext half %72 to double
  %74 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %65, double noundef %67, double noundef %69, double noundef %73)
  br label %75

75:                                               ; preds = %57
  %76 = load i32, ptr %6, align 4
  %77 = add nsw i32 %76, 1
  store i32 %77, ptr %6, align 4
  br label %54, !llvm.loop !7

78:                                               ; preds = %54
  ret i32 0
}

; Function Attrs: noinline nounwind uwtable
define internal half @mad(half noundef %0, half noundef %1, half noundef %2) #0 {
  %4 = alloca half, align 2
  %5 = alloca half, align 2
  %6 = alloca half, align 2
  store half %0, ptr %4, align 2
  store half %1, ptr %5, align 2
  store half %2, ptr %6, align 2
  %7 = load half, ptr %4, align 2
  %8 = fpext half %7 to float
  %9 = load half, ptr %5, align 2
  %10 = fpext half %9 to float
  %11 = load half, ptr %6, align 2
  %12 = fpext half %11 to float
  %13 = call float @llvm.fmuladd.f32(float %8, float %10, float %12)
  %14 = fptrunc float %13 to half
  ret half %14
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal half @neg(half noundef %0) #0 {
  %2 = alloca half, align 2
  store half %0, ptr %2, align 2
  %3 = load half, ptr %2, align 2
  %4 = fpext half %3 to float
  %5 = fneg float %4
  %6 = fptrunc float %5 to half
  ret half %6
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @less(half noundef %0, half noundef %1) #0 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2
  store half %1, ptr %4, align 2
  %5 = load half, ptr %3, align 2
  %6 = load half, ptr %4, align 2
  %7 = fcmp olt half %5, %6
  %8 = zext i1 %7 to i32
  ret i32 %8
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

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
