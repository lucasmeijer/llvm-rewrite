; @source: tests/function/src/abi/fp_abi.c
; @llc: -O0
; @driver: tests/function/src/abi/fp_abi.driver.c
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/fp_abi.c'
source_filename = "tests/function/src/abi/fp_abi.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: noinline nounwind uwtable
define dso_local double @many_doubles(double noundef %0, double noundef %1, double noundef %2, double noundef %3, double noundef %4, double noundef %5, double noundef %6, double noundef %7, double noundef %8, double noundef %9, float noundef %10, double noundef %11) #0 {
  %13 = alloca double, align 8
  %14 = alloca double, align 8
  %15 = alloca double, align 8
  %16 = alloca double, align 8
  %17 = alloca double, align 8
  %18 = alloca double, align 8
  %19 = alloca double, align 8
  %20 = alloca double, align 8
  %21 = alloca double, align 8
  %22 = alloca double, align 8
  %23 = alloca float, align 4
  %24 = alloca double, align 8
  store double %0, ptr %13, align 8
  store double %1, ptr %14, align 8
  store double %2, ptr %15, align 8
  store double %3, ptr %16, align 8
  store double %4, ptr %17, align 8
  store double %5, ptr %18, align 8
  store double %6, ptr %19, align 8
  store double %7, ptr %20, align 8
  store double %8, ptr %21, align 8
  store double %9, ptr %22, align 8
  store float %10, ptr %23, align 4
  store double %11, ptr %24, align 8
  %25 = load double, ptr %13, align 8
  %26 = load double, ptr %14, align 8
  %27 = fsub double %25, %26
  %28 = load double, ptr %15, align 8
  %29 = call double @llvm.fmuladd.f64(double %28, double 2.000000e+00, double %27)
  %30 = load double, ptr %16, align 8
  %31 = fsub double %29, %30
  %32 = load double, ptr %17, align 8
  %33 = call double @llvm.fmuladd.f64(double %32, double 3.000000e+00, double %31)
  %34 = load double, ptr %18, align 8
  %35 = fsub double %33, %34
  %36 = load double, ptr %19, align 8
  %37 = call double @llvm.fmuladd.f64(double %36, double 4.000000e+00, double %35)
  %38 = load double, ptr %20, align 8
  %39 = fsub double %37, %38
  %40 = load double, ptr %21, align 8
  %41 = call double @llvm.fmuladd.f64(double %40, double 5.000000e+00, double %39)
  %42 = load double, ptr %22, align 8
  %43 = fsub double %41, %42
  %44 = load float, ptr %23, align 4
  %45 = fmul float %44, 6.000000e+00
  %46 = fpext float %45 to double
  %47 = fadd double %43, %46
  %48 = load double, ptr %24, align 8
  %49 = fsub double %47, %48
  ret double %49
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: noinline nounwind uwtable
define dso_local x86_fp80 @ld_mix(i32 noundef %0, x86_fp80 noundef %1, double noundef %2, x86_fp80 noundef %3, float noundef %4, x86_fp80 noundef %5) #0 {
  %7 = alloca i32, align 4
  %8 = alloca x86_fp80, align 16
  %9 = alloca double, align 8
  %10 = alloca x86_fp80, align 16
  %11 = alloca float, align 4
  %12 = alloca x86_fp80, align 16
  store i32 %0, ptr %7, align 4
  store x86_fp80 %1, ptr %8, align 16
  store double %2, ptr %9, align 8
  store x86_fp80 %3, ptr %10, align 16
  store float %4, ptr %11, align 4
  store x86_fp80 %5, ptr %12, align 16
  %13 = load i32, ptr %7, align 4
  %14 = sitofp i32 %13 to x86_fp80
  %15 = load x86_fp80, ptr %8, align 16
  %16 = load double, ptr %9, align 8
  %17 = fpext double %16 to x86_fp80
  %18 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %14, x86_fp80 %15, x86_fp80 %17)
  %19 = load x86_fp80, ptr %10, align 16
  %20 = load float, ptr %11, align 4
  %21 = fpext float %20 to x86_fp80
  %22 = fneg x86_fp80 %19
  %23 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %22, x86_fp80 %21, x86_fp80 %18)
  %24 = load x86_fp80, ptr %12, align 16
  %25 = fadd x86_fp80 %23, %24
  ret x86_fp80 %25
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #1

; Function Attrs: noinline nounwind uwtable
define dso_local x86_fp80 @ld_ret(x86_fp80 noundef %0) #0 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16
  %3 = load x86_fp80, ptr %2, align 16
  %4 = load x86_fp80, ptr %2, align 16
  %5 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %3, x86_fp80 %4, x86_fp80 -1.000000e+00)
  ret x86_fp80 %5
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @ld_to_d(x86_fp80 noundef %0) #0 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16
  %3 = load x86_fp80, ptr %2, align 16
  %4 = fptrunc x86_fp80 %3 to double
  %5 = fdiv double %4, 3.000000e+00
  ret double %5
}

; Function Attrs: noinline nounwind uwtable
define dso_local half @h_add(half noundef %0, half noundef %1) #0 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2
  store half %1, ptr %4, align 2
  %5 = load half, ptr %3, align 2
  %6 = fpext half %5 to float
  %7 = load half, ptr %4, align 2
  %8 = fpext half %7 to float
  %9 = fadd float %6, %8
  %10 = fptrunc float %9 to half
  ret half %10
}

; Function Attrs: noinline nounwind uwtable
define dso_local float @h_widen(half noundef %0, i32 noundef %1) #0 {
  %3 = alloca half, align 2
  %4 = alloca i32, align 4
  store half %0, ptr %3, align 2
  store i32 %1, ptr %4, align 4
  %5 = load half, ptr %3, align 2
  %6 = fpext half %5 to float
  %7 = load i32, ptr %4, align 4
  %8 = sitofp i32 %7 to float
  %9 = fmul float %6, %8
  ret float %9
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @callback(ptr noundef %0, double noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca double, align 8
  store ptr %0, ptr %3, align 8
  store double %1, ptr %4, align 8
  %5 = load ptr, ptr %3, align 8
  %6 = load double, ptr %4, align 8
  %7 = call double %5(double noundef %6, x86_fp80 noundef 5.000000e-01)
  %8 = load ptr, ptr %3, align 8
  %9 = load double, ptr %4, align 8
  %10 = fneg double %9
  %11 = call double %8(double noundef %10, x86_fp80 noundef 2.000000e+00)
  %12 = fadd double %7, %11
  ret double %12
}

; Function Attrs: noinline nounwind uwtable
define dso_local x86_fp80 @ld_varargs(i32 noundef %0, ...) #0 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  call void @llvm.va_start.p0(ptr %6)
  store x86_fp80 0.000000e+00, ptr %4, align 16
  store i32 0, ptr %5, align 4
  br label %7

7:                                                ; preds = %46, %1
  %8 = load i32, ptr %5, align 4
  %9 = load i32, ptr %2, align 4
  %10 = icmp slt i32 %8, %9
  br i1 %10, label %11, label %49

11:                                               ; preds = %7
  %12 = load i32, ptr %5, align 4
  %13 = srem i32 %12, 2
  %14 = icmp ne i32 %13, 0
  br i1 %14, label %15, label %25

15:                                               ; preds = %11
  %16 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  %17 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %16, i32 0, i32 2
  %18 = load ptr, ptr %17, align 8
  %19 = getelementptr inbounds i8, ptr %18, i32 15
  %20 = call ptr @llvm.ptrmask.p0.i64(ptr %19, i64 -16)
  %21 = getelementptr i8, ptr %20, i32 16
  store ptr %21, ptr %17, align 8
  %22 = load x86_fp80, ptr %20, align 16
  %23 = load x86_fp80, ptr %4, align 16
  %24 = fadd x86_fp80 %23, %22
  store x86_fp80 %24, ptr %4, align 16
  br label %45

25:                                               ; preds = %11
  %26 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 1
  %28 = load i32, ptr %27, align 4
  %29 = icmp ule i32 %28, 160
  br i1 %29, label %30, label %35

30:                                               ; preds = %25
  %31 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 3
  %32 = load ptr, ptr %31, align 16
  %33 = getelementptr i8, ptr %32, i32 %28
  %34 = add i32 %28, 16
  store i32 %34, ptr %27, align 4
  br label %39

35:                                               ; preds = %25
  %36 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 2
  %37 = load ptr, ptr %36, align 8
  %38 = getelementptr i8, ptr %37, i32 8
  store ptr %38, ptr %36, align 8
  br label %39

39:                                               ; preds = %35, %30
  %40 = phi ptr [ %33, %30 ], [ %37, %35 ]
  %41 = load double, ptr %40, align 8
  %42 = fpext double %41 to x86_fp80
  %43 = load x86_fp80, ptr %4, align 16
  %44 = fsub x86_fp80 %43, %42
  store x86_fp80 %44, ptr %4, align 16
  br label %45

45:                                               ; preds = %39, %15
  br label %46

46:                                               ; preds = %45
  %47 = load i32, ptr %5, align 4
  %48 = add nsw i32 %47, 1
  store i32 %48, ptr %5, align 4
  br label %7, !llvm.loop !5

49:                                               ; preds = %7
  %50 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  call void @llvm.va_end.p0(ptr %50)
  %51 = load x86_fp80, ptr %4, align 16
  ret x86_fp80 %51
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare ptr @llvm.ptrmask.p0.i64(ptr, i64) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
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
