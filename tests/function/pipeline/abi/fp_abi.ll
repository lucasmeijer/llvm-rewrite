; @source: tests/function/src/abi/fp_abi.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/fp_abi.driver.c
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/fp_abi.c'
source_filename = "tests/function/src/abi/fp_abi.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: nounwind uwtable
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
  store double %0, ptr %13, align 8, !tbaa !9
  store double %1, ptr %14, align 8, !tbaa !9
  store double %2, ptr %15, align 8, !tbaa !9
  store double %3, ptr %16, align 8, !tbaa !9
  store double %4, ptr %17, align 8, !tbaa !9
  store double %5, ptr %18, align 8, !tbaa !9
  store double %6, ptr %19, align 8, !tbaa !9
  store double %7, ptr %20, align 8, !tbaa !9
  store double %8, ptr %21, align 8, !tbaa !9
  store double %9, ptr %22, align 8, !tbaa !9
  store float %10, ptr %23, align 4, !tbaa !11
  store double %11, ptr %24, align 8, !tbaa !9
  %25 = load double, ptr %13, align 8, !tbaa !9
  %26 = load double, ptr %14, align 8, !tbaa !9
  %27 = fsub double %25, %26
  %28 = load double, ptr %15, align 8, !tbaa !9
  %29 = call double @llvm.fmuladd.f64(double %28, double 2.000000e+00, double %27)
  %30 = load double, ptr %16, align 8, !tbaa !9
  %31 = fsub double %29, %30
  %32 = load double, ptr %17, align 8, !tbaa !9
  %33 = call double @llvm.fmuladd.f64(double %32, double 3.000000e+00, double %31)
  %34 = load double, ptr %18, align 8, !tbaa !9
  %35 = fsub double %33, %34
  %36 = load double, ptr %19, align 8, !tbaa !9
  %37 = call double @llvm.fmuladd.f64(double %36, double 4.000000e+00, double %35)
  %38 = load double, ptr %20, align 8, !tbaa !9
  %39 = fsub double %37, %38
  %40 = load double, ptr %21, align 8, !tbaa !9
  %41 = call double @llvm.fmuladd.f64(double %40, double 5.000000e+00, double %39)
  %42 = load double, ptr %22, align 8, !tbaa !9
  %43 = fsub double %41, %42
  %44 = load float, ptr %23, align 4, !tbaa !11
  %45 = fmul float %44, 6.000000e+00
  %46 = fpext float %45 to double
  %47 = fadd double %43, %46
  %48 = load double, ptr %24, align 8, !tbaa !9
  %49 = fsub double %47, %48
  ret double %49
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: nounwind uwtable
define dso_local x86_fp80 @ld_mix(i32 noundef %0, x86_fp80 noundef %1, double noundef %2, x86_fp80 noundef %3, float noundef %4, x86_fp80 noundef %5) #0 {
  %7 = alloca i32, align 4
  %8 = alloca x86_fp80, align 16
  %9 = alloca double, align 8
  %10 = alloca x86_fp80, align 16
  %11 = alloca float, align 4
  %12 = alloca x86_fp80, align 16
  store i32 %0, ptr %7, align 4, !tbaa !13
  store x86_fp80 %1, ptr %8, align 16, !tbaa !14
  store double %2, ptr %9, align 8, !tbaa !9
  store x86_fp80 %3, ptr %10, align 16, !tbaa !14
  store float %4, ptr %11, align 4, !tbaa !11
  store x86_fp80 %5, ptr %12, align 16, !tbaa !14
  %13 = load i32, ptr %7, align 4, !tbaa !13
  %14 = sitofp i32 %13 to x86_fp80
  %15 = load x86_fp80, ptr %8, align 16, !tbaa !14
  %16 = load double, ptr %9, align 8, !tbaa !9
  %17 = fpext double %16 to x86_fp80
  %18 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %14, x86_fp80 %15, x86_fp80 %17)
  %19 = load x86_fp80, ptr %10, align 16, !tbaa !14
  %20 = load float, ptr %11, align 4, !tbaa !11
  %21 = fpext float %20 to x86_fp80
  %22 = fneg x86_fp80 %19
  %23 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %22, x86_fp80 %21, x86_fp80 %18)
  %24 = load x86_fp80, ptr %12, align 16, !tbaa !14
  %25 = fadd x86_fp80 %23, %24
  ret x86_fp80 %25
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #1

; Function Attrs: nounwind uwtable
define dso_local x86_fp80 @ld_ret(x86_fp80 noundef %0) #0 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16, !tbaa !14
  %3 = load x86_fp80, ptr %2, align 16, !tbaa !14
  %4 = load x86_fp80, ptr %2, align 16, !tbaa !14
  %5 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %3, x86_fp80 %4, x86_fp80 -1.000000e+00)
  ret x86_fp80 %5
}

; Function Attrs: nounwind uwtable
define dso_local double @ld_to_d(x86_fp80 noundef %0) #0 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16, !tbaa !14
  %3 = load x86_fp80, ptr %2, align 16, !tbaa !14
  %4 = fptrunc x86_fp80 %3 to double
  %5 = fdiv double %4, 3.000000e+00
  ret double %5
}

; Function Attrs: nounwind uwtable
define dso_local half @h_add(half noundef %0, half noundef %1) #0 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2, !tbaa !16
  store half %1, ptr %4, align 2, !tbaa !16
  %5 = load half, ptr %3, align 2, !tbaa !16
  %6 = fpext half %5 to float
  %7 = load half, ptr %4, align 2, !tbaa !16
  %8 = fpext half %7 to float
  %9 = fadd float %6, %8
  %10 = fptrunc float %9 to half
  ret half %10
}

; Function Attrs: nounwind uwtable
define dso_local float @h_widen(half noundef %0, i32 noundef %1) #0 {
  %3 = alloca half, align 2
  %4 = alloca i32, align 4
  store half %0, ptr %3, align 2, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !13
  %5 = load half, ptr %3, align 2, !tbaa !16
  %6 = fpext half %5 to float
  %7 = load i32, ptr %4, align 4, !tbaa !13
  %8 = sitofp i32 %7 to float
  %9 = fmul float %6, %8
  ret float %9
}

; Function Attrs: nounwind uwtable
define dso_local double @callback(ptr noundef %0, double noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca double, align 8
  store ptr %0, ptr %3, align 8, !tbaa !18
  store double %1, ptr %4, align 8, !tbaa !9
  %5 = load ptr, ptr %3, align 8, !tbaa !18
  %6 = load double, ptr %4, align 8, !tbaa !9
  %7 = call double %5(double noundef %6, x86_fp80 noundef 5.000000e-01)
  %8 = load ptr, ptr %3, align 8, !tbaa !18
  %9 = load double, ptr %4, align 8, !tbaa !9
  %10 = fneg double %9
  %11 = call double %8(double noundef %10, x86_fp80 noundef 2.000000e+00)
  %12 = fadd double %7, %11
  ret double %12
}

; Function Attrs: nounwind uwtable
define dso_local x86_fp80 @ld_varargs(i32 noundef %0, ...) #0 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !13
  call void @llvm.lifetime.start.p0(ptr %3) #4
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  call void @llvm.va_start.p0(ptr %6)
  call void @llvm.lifetime.start.p0(ptr %4) #4
  store x86_fp80 0.000000e+00, ptr %4, align 16, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %5) #4
  store i32 0, ptr %5, align 4, !tbaa !13
  br label %7

7:                                                ; preds = %47, %1
  %8 = load i32, ptr %5, align 4, !tbaa !13
  %9 = load i32, ptr %2, align 4, !tbaa !13
  %10 = icmp slt i32 %8, %9
  br i1 %10, label %12, label %11

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %5) #4
  br label %50

12:                                               ; preds = %7
  %13 = load i32, ptr %5, align 4, !tbaa !13
  %14 = srem i32 %13, 2
  %15 = icmp ne i32 %14, 0
  br i1 %15, label %16, label %26

16:                                               ; preds = %12
  %17 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 2
  %19 = load ptr, ptr %18, align 8
  %20 = getelementptr inbounds i8, ptr %19, i32 15
  %21 = call ptr @llvm.ptrmask.p0.i64(ptr %20, i64 -16)
  %22 = getelementptr i8, ptr %21, i32 16
  store ptr %22, ptr %18, align 8
  %23 = load x86_fp80, ptr %21, align 16, !tbaa !14
  %24 = load x86_fp80, ptr %4, align 16, !tbaa !14
  %25 = fadd x86_fp80 %24, %23
  store x86_fp80 %25, ptr %4, align 16, !tbaa !14
  br label %46

26:                                               ; preds = %12
  %27 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  %28 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %27, i32 0, i32 1
  %29 = load i32, ptr %28, align 4
  %30 = icmp ule i32 %29, 160
  br i1 %30, label %31, label %36

31:                                               ; preds = %26
  %32 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %27, i32 0, i32 3
  %33 = load ptr, ptr %32, align 16
  %34 = getelementptr i8, ptr %33, i32 %29
  %35 = add i32 %29, 16
  store i32 %35, ptr %28, align 4
  br label %40

36:                                               ; preds = %26
  %37 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %27, i32 0, i32 2
  %38 = load ptr, ptr %37, align 8
  %39 = getelementptr i8, ptr %38, i32 8
  store ptr %39, ptr %37, align 8
  br label %40

40:                                               ; preds = %36, %31
  %41 = phi ptr [ %34, %31 ], [ %38, %36 ]
  %42 = load double, ptr %41, align 8, !tbaa !9
  %43 = fpext double %42 to x86_fp80
  %44 = load x86_fp80, ptr %4, align 16, !tbaa !14
  %45 = fsub x86_fp80 %44, %43
  store x86_fp80 %45, ptr %4, align 16, !tbaa !14
  br label %46

46:                                               ; preds = %40, %16
  br label %47

47:                                               ; preds = %46
  %48 = load i32, ptr %5, align 4, !tbaa !13
  %49 = add nsw i32 %48, 1
  store i32 %49, ptr %5, align 4, !tbaa !13
  br label %7, !llvm.loop !20

50:                                               ; preds = %11
  %51 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0
  call void @llvm.va_end.p0(ptr %51)
  %52 = load x86_fp80, ptr %4, align 16, !tbaa !14
  call void @llvm.lifetime.end.p0(ptr %4) #4
  call void @llvm.lifetime.end.p0(ptr %3) #4
  ret x86_fp80 %52
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare ptr @llvm.ptrmask.p0.i64(ptr, i64) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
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
!9 = !{!10, !10, i64 0}
!10 = !{!"double", !7, i64 0}
!11 = !{!12, !12, i64 0}
!12 = !{!"float", !7, i64 0}
!13 = !{!6, !6, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"long double", !7, i64 0}
!16 = !{!17, !17, i64 0}
!17 = !{!"_Float16", !7, i64 0}
!18 = !{!19, !19, i64 0}
!19 = !{!"any pointer", !7, i64 0}
!20 = distinct !{!20, !21}
!21 = !{!"llvm.loop.mustprogress"}
