; @source: tests/e2e/src/float/half_float.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/half_float.c'
source_filename = "tests/e2e/src/float/half_float.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@fs = internal global [10 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float 3.333330e-01, float -2.750000e+00, float 6.550400e+04, float 7.000000e+04, float f0x3727C5AC, float 6.100000e-05, float f0x322BCC77], align 16
@.str = private unnamed_addr constant [20 x i8] c"%d: %a %a %a %d %d\0A\00", align 1
@.str.1 = private unnamed_addr constant [8 x i8] c"acc %a\0A\00", align 1
@.str.2 = private unnamed_addr constant [15 x i8] c"i %d %a %a %a\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  br label %4

1:                                                ; preds = %4
  %2 = fpext half %13 to double
  %3 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, double noundef %2)
  br label %30

4:                                                ; preds = %0, %4
  %5 = phi i64 [ 0, %0 ], [ %27, %4 ]
  %6 = phi half [ 0.000000e+00, %0 ], [ %13, %4 ]
  %7 = getelementptr inbounds nuw [4 x i8], ptr @fs, i64 %5
  %8 = load volatile float, ptr %7, align 4, !tbaa !9
  %9 = fptrunc float %8 to half
  %10 = fpext half %9 to float
  %11 = fpext half %6 to float
  %12 = tail call float @llvm.fmuladd.f32(float %10, float 5.000000e-01, float %11)
  %13 = fptrunc float %12 to half
  %14 = fpext half %9 to double
  %15 = fneg half %9
  %16 = fpext half %15 to double
  %17 = fdiv half %9, 3.000000e+00
  %18 = fpext half %17 to double
  %19 = tail call float @llvm.fabs.f32(float %8)
  %20 = fcmp olt float %19, f0x46EA5001
  %21 = fptosi half %9 to i32
  %22 = select i1 %20, i32 %21, i32 0
  %23 = fcmp olt float %8, f0x3F7FF000
  %24 = zext i1 %23 to i32
  %25 = trunc nuw nsw i64 %5 to i32
  %26 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %25, double noundef %14, double noundef %16, double noundef %18, i32 noundef %22, i32 noundef %24)
  %27 = add nuw nsw i64 %5, 1
  %28 = icmp eq i64 %27, 10
  br i1 %28, label %1, label %4, !llvm.loop !11

29:                                               ; preds = %30
  ret i32 0

30:                                               ; preds = %1, %30
  %31 = phi i32 [ -3, %1 ], [ %43, %30 ]
  %32 = mul nsw i32 %31, 1000
  %33 = sitofp i32 %32 to half
  %34 = sitofp i32 %31 to double
  %35 = fmul nnan double %34, 1.000000e-01
  %36 = fptrunc double %35 to half
  %37 = fpext half %33 to double
  %38 = fpext half %36 to double
  %39 = add nsw i32 %31, 3
  %40 = uitofp i32 %39 to half
  %41 = fpext half %40 to double
  %42 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %31, double noundef %37, double noundef %38, double noundef %41)
  %43 = add nsw i32 %31, 1
  %44 = icmp eq i32 %43, 4
  br i1 %44, label %29, label %30, !llvm.loop !13
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #3

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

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
!10 = !{!"float", !7, i64 0}
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = distinct !{!13, !12}
