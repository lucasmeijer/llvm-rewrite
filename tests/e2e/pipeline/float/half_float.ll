; @source: tests/e2e/src/float/half_float.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/half_float.c'
source_filename = "tests/e2e/src/float/half_float.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@fs = internal global [10 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float 3.333330e-01, float -2.750000e+00, float 6.550400e+04, float 7.000000e+04, float f0x3727C5AC, float 6.100000e-05, float f0x322BCC77], align 16
@.str = private unnamed_addr constant [20 x i8] c"%d: %a %a %a %d %d\0A\00", align 1
@.str.1 = private unnamed_addr constant [8 x i8] c"acc %a\0A\00", align 1
@.str.2 = private unnamed_addr constant [15 x i8] c"i %d %a %a %a\0A\00", align 1

; Function Attrs: nounwind uwtable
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
  call void @llvm.lifetime.start.p0(ptr %2) #4
  store i32 10, ptr %2, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #4
  store half 0.000000e+00, ptr %3, align 2, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %4) #4
  store i32 0, ptr %4, align 4, !tbaa !9
  br label %9

9:                                                ; preds = %48, %0
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = load i32, ptr %2, align 4, !tbaa !9
  %12 = icmp slt i32 %10, %11
  br i1 %12, label %14, label %13

13:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %4) #4
  br label %51

14:                                               ; preds = %9
  call void @llvm.lifetime.start.p0(ptr %5) #4
  %15 = load i32, ptr %4, align 4, !tbaa !9
  %16 = sext i32 %15 to i64
  %17 = getelementptr inbounds [10 x float], ptr @fs, i64 0, i64 %16
  %18 = load volatile float, ptr %17, align 4, !tbaa !12
  %19 = fptrunc float %18 to half
  store half %19, ptr %5, align 2, !tbaa !10
  %20 = load half, ptr %5, align 2, !tbaa !10
  %21 = load half, ptr %3, align 2, !tbaa !10
  %22 = call half @mad(half noundef %20, half noundef 5.000000e-01, half noundef %21)
  store half %22, ptr %3, align 2, !tbaa !10
  %23 = load i32, ptr %4, align 4, !tbaa !9
  %24 = load half, ptr %5, align 2, !tbaa !10
  %25 = fpext half %24 to double
  %26 = load half, ptr %5, align 2, !tbaa !10
  %27 = call half @neg(half noundef %26)
  %28 = fpext half %27 to double
  %29 = load half, ptr %5, align 2, !tbaa !10
  %30 = fpext half %29 to float
  %31 = fdiv float %30, 3.000000e+00
  %32 = fptrunc float %31 to half
  %33 = fpext half %32 to double
  %34 = load half, ptr %5, align 2, !tbaa !10
  %35 = fcmp olt half %34, 3.000000e+04
  br i1 %35, label %36, label %42

36:                                               ; preds = %14
  %37 = load half, ptr %5, align 2, !tbaa !10
  %38 = fcmp ogt half %37, -3.000000e+04
  br i1 %38, label %39, label %42

39:                                               ; preds = %36
  %40 = load half, ptr %5, align 2, !tbaa !10
  %41 = fptosi half %40 to i32
  br label %43

42:                                               ; preds = %36, %14
  br label %43

43:                                               ; preds = %42, %39
  %44 = phi i32 [ %41, %39 ], [ 0, %42 ]
  %45 = load half, ptr %5, align 2, !tbaa !10
  %46 = call i32 @less(half noundef %45, half noundef 1.000000e+00)
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, double noundef %25, double noundef %28, double noundef %33, i32 noundef %44, i32 noundef %46)
  call void @llvm.lifetime.end.p0(ptr %5) #4
  br label %48

48:                                               ; preds = %43
  %49 = load i32, ptr %4, align 4, !tbaa !9
  %50 = add nsw i32 %49, 1
  store i32 %50, ptr %4, align 4, !tbaa !9
  br label %9, !llvm.loop !14

51:                                               ; preds = %13
  %52 = load half, ptr %3, align 2, !tbaa !10
  %53 = fpext half %52 to double
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %53)
  call void @llvm.lifetime.start.p0(ptr %6) #4
  store i32 -3, ptr %6, align 4, !tbaa !9
  br label %55

55:                                               ; preds = %77, %51
  %56 = load i32, ptr %6, align 4, !tbaa !9
  %57 = icmp sle i32 %56, 3
  br i1 %57, label %59, label %58

58:                                               ; preds = %55
  call void @llvm.lifetime.end.p0(ptr %6) #4
  br label %80

59:                                               ; preds = %55
  call void @llvm.lifetime.start.p0(ptr %7) #4
  %60 = load i32, ptr %6, align 4, !tbaa !9
  %61 = mul nsw i32 %60, 1000
  %62 = sitofp i32 %61 to half
  store half %62, ptr %7, align 2, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %8) #4
  %63 = load i32, ptr %6, align 4, !tbaa !9
  %64 = sitofp i32 %63 to double
  %65 = fmul double %64, 1.000000e-01
  %66 = fptrunc double %65 to half
  store half %66, ptr %8, align 2, !tbaa !10
  %67 = load i32, ptr %6, align 4, !tbaa !9
  %68 = load half, ptr %7, align 2, !tbaa !10
  %69 = fpext half %68 to double
  %70 = load half, ptr %8, align 2, !tbaa !10
  %71 = fpext half %70 to double
  %72 = load i32, ptr %6, align 4, !tbaa !9
  %73 = add nsw i32 %72, 3
  %74 = uitofp i32 %73 to half
  %75 = fpext half %74 to double
  %76 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %67, double noundef %69, double noundef %71, double noundef %75)
  call void @llvm.lifetime.end.p0(ptr %8) #4
  call void @llvm.lifetime.end.p0(ptr %7) #4
  br label %77

77:                                               ; preds = %59
  %78 = load i32, ptr %6, align 4, !tbaa !9
  %79 = add nsw i32 %78, 1
  store i32 %79, ptr %6, align 4, !tbaa !9
  br label %55, !llvm.loop !16

80:                                               ; preds = %58
  call void @llvm.lifetime.end.p0(ptr %3) #4
  call void @llvm.lifetime.end.p0(ptr %2) #4
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal half @mad(half noundef %0, half noundef %1, half noundef %2) #0 {
  %4 = alloca half, align 2
  %5 = alloca half, align 2
  %6 = alloca half, align 2
  store half %0, ptr %4, align 2, !tbaa !10
  store half %1, ptr %5, align 2, !tbaa !10
  store half %2, ptr %6, align 2, !tbaa !10
  %7 = load half, ptr %4, align 2, !tbaa !10
  %8 = fpext half %7 to float
  %9 = load half, ptr %5, align 2, !tbaa !10
  %10 = fpext half %9 to float
  %11 = load half, ptr %6, align 2, !tbaa !10
  %12 = fpext half %11 to float
  %13 = call float @llvm.fmuladd.f32(float %8, float %10, float %12)
  %14 = fptrunc float %13 to half
  ret half %14
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal half @neg(half noundef %0) #0 {
  %2 = alloca half, align 2
  store half %0, ptr %2, align 2, !tbaa !10
  %3 = load half, ptr %2, align 2, !tbaa !10
  %4 = fpext half %3 to float
  %5 = fneg float %4
  %6 = fptrunc float %5 to half
  ret half %6
}

; Function Attrs: nounwind uwtable
define internal i32 @less(half noundef %0, half noundef %1) #0 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2, !tbaa !10
  store half %1, ptr %4, align 2, !tbaa !10
  %5 = load half, ptr %3, align 2, !tbaa !10
  %6 = load half, ptr %4, align 2, !tbaa !10
  %7 = fcmp olt half %5, %6
  %8 = zext i1 %7 to i32
  ret i32 %8
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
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
!9 = !{!6, !6, i64 0}
!10 = !{!11, !11, i64 0}
!11 = !{!"_Float16", !7, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"float", !7, i64 0}
!14 = distinct !{!14, !15}
!15 = !{!"llvm.loop.mustprogress"}
!16 = distinct !{!16, !15}
