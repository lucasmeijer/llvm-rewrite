; @source: tests/e2e/src/float/fp_classify_select.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_classify_select.c'
source_filename = "tests/e2e/src/float/fp_classify_select.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@vals = internal global [10 x double] [double 0.000000e+00, double -0.000000e+00, double 1.000000e+00, double -2.500000e+00, double 1.000000e-310, double -1.000000e-310, double 1.000000e+308, double +inf, double -inf, double +qnan], align 16
@.str = private unnamed_addr constant [68 x i8] c"%d: nan %d inf %d fin %d norm %d sign %d class %d fabs %g cs %g %g\0A\00", align 1
@.str.1 = private unnamed_addr constant [14 x i8] c" %d%d%d%d%d%d\00", align 1
@.str.2 = private unnamed_addr constant [3 x i8] c"%d\00", align 1
@.str.3 = private unnamed_addr constant [8 x i8] c"[%g %g]\00", align 1
@fvals = internal global [9 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float -2.500000e+00, float 9.999940e-41, float 3.000000e+38, float +inf, float -inf, float +qnan], align 16
@.str.5 = private unnamed_addr constant [56 x i8] c"f%d: nan %d inf %d fin %d norm %d sign %d fabs %g cs %g\00", align 1
@.str.6 = private unnamed_addr constant [8 x i8] c" %d%d%g\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  br label %1

1:                                                ; preds = %0, %25
  %2 = phi i64 [ 0, %0 ], [ %27, %25 ]
  %3 = getelementptr inbounds nuw [8 x i8], ptr @vals, i64 %2
  %4 = load volatile double, ptr %3, align 8, !tbaa !9
  %5 = fcmp uno double %4, 0.000000e+00
  %6 = zext i1 %5 to i32
  %7 = tail call double @llvm.fabs.f64(double %4)
  %8 = fcmp oeq double %7, +inf
  %9 = bitcast double %4 to i64
  %10 = zext i1 %8 to i32
  %11 = fcmp one double %7, +inf
  %12 = zext i1 %11 to i32
  %13 = tail call i1 @llvm.is.fpclass.f64(double %4, /* (norm) */ i32 264)
  %14 = zext i1 %13 to i32
  %15 = lshr i64 %9, 63
  %16 = trunc nuw nsw i64 %15 to i32
  %17 = fcmp oeq double %4, 0.000000e+00
  br i1 %17, label %18, label %29

18:                                               ; preds = %29, %33, %1
  %19 = phi i32 [ 2, %1 ], [ %32, %29 ], [ %35, %33 ]
  %20 = tail call double @llvm.copysign.f64(double 3.000000e+00, double %4)
  %21 = fneg double %7
  %22 = trunc nuw nsw i64 %2 to i32
  %23 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %22, i32 noundef %6, i32 noundef %10, i32 noundef %12, i32 noundef %14, i32 noundef %16, i32 noundef %19, double noundef %7, double noundef %20, double noundef %21)
  %24 = fmul double %4, 2.000000e+00
  br label %36

25:                                               ; preds = %36
  %26 = tail call i32 @putchar(i32 10)
  %27 = add nuw nsw i64 %2, 1
  %28 = icmp eq i64 %27, 10
  br i1 %28, label %63, label %1, !llvm.loop !11

29:                                               ; preds = %1
  %30 = or i1 %5, %8
  %31 = xor i1 %5, true
  %32 = zext i1 %31 to i32
  br i1 %30, label %18, label %33

33:                                               ; preds = %29
  %34 = fcmp uge double %7, f0x0010000000000000
  %35 = select i1 %34, i32 4, i32 3
  br label %18

36:                                               ; preds = %18, %36
  %37 = phi i64 [ 0, %18 ], [ %60, %36 ]
  %38 = getelementptr inbounds nuw [8 x i8], ptr @vals, i64 %37
  %39 = load volatile double, ptr %38, align 8, !tbaa !9
  %40 = fcmp olt double %4, %39
  %41 = zext i1 %40 to i32
  %42 = fcmp ole double %4, %39
  %43 = zext i1 %42 to i32
  %44 = fcmp ogt double %4, %39
  %45 = zext i1 %44 to i32
  %46 = fcmp oge double %4, %39
  %47 = zext i1 %46 to i32
  %48 = fcmp oeq double %4, %39
  %49 = zext i1 %48 to i32
  %50 = fcmp une double %4, %39
  %51 = zext i1 %50 to i32
  %52 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %41, i32 noundef %43, i32 noundef %45, i32 noundef %47, i32 noundef %49, i32 noundef %51)
  %53 = fcmp uno double %4, %39
  %54 = zext i1 %53 to i32
  %55 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %54)
  %56 = select i1 %40, double %4, double %39
  %57 = fadd double %39, -1.000000e+00
  %58 = select i1 %46, double %24, double %57
  %59 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, double noundef %56, double noundef %58)
  %60 = add nuw nsw i64 %37, 1
  %61 = icmp eq i64 %60, 10
  br i1 %61, label %25, label %36, !llvm.loop !13

62:                                               ; preds = %83
  ret i32 0

63:                                               ; preds = %25, %83
  %64 = phi i64 [ %85, %83 ], [ 0, %25 ]
  %65 = getelementptr inbounds nuw [4 x i8], ptr @fvals, i64 %64
  %66 = load volatile float, ptr %65, align 4, !tbaa !14
  %67 = fcmp uno float %66, 0.000000e+00
  %68 = zext i1 %67 to i32
  %69 = tail call float @llvm.fabs.f32(float %66)
  %70 = fcmp oeq float %69, +inf
  %71 = bitcast float %66 to i32
  %72 = zext i1 %70 to i32
  %73 = fcmp one float %69, +inf
  %74 = zext i1 %73 to i32
  %75 = tail call i1 @llvm.is.fpclass.f32(float %66, /* (norm) */ i32 264)
  %76 = zext i1 %75 to i32
  %77 = lshr i32 %71, 31
  %78 = fpext float %69 to double
  %79 = tail call float @llvm.copysign.f32(float 2.000000e+00, float %66)
  %80 = fpext float %79 to double
  %81 = trunc nuw nsw i64 %64 to i32
  %82 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %81, i32 noundef %68, i32 noundef %72, i32 noundef %74, i32 noundef %76, i32 noundef %77, double noundef %78, double noundef %80)
  br label %87

83:                                               ; preds = %87
  %84 = tail call i32 @putchar(i32 10)
  %85 = add nuw nsw i64 %64, 1
  %86 = icmp eq i64 %85, 9
  br i1 %86, label %62, label %63, !llvm.loop !16

87:                                               ; preds = %63, %87
  %88 = phi i64 [ 0, %63 ], [ %102, %87 ]
  %89 = getelementptr inbounds nuw [4 x i8], ptr @fvals, i64 %88
  %90 = load volatile float, ptr %89, align 4, !tbaa !14
  %91 = fcmp olt float %66, %90
  %92 = zext i1 %91 to i32
  %93 = load volatile float, ptr %89, align 4, !tbaa !14
  %94 = fcmp oeq float %66, %93
  %95 = zext i1 %94 to i32
  %96 = load volatile float, ptr %89, align 4, !tbaa !14
  %97 = fcmp une float %66, %96
  %98 = fneg float %96
  %99 = select i1 %97, float %66, float %98
  %100 = fpext float %99 to double
  %101 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef %92, i32 noundef %95, double noundef %100)
  %102 = add nuw nsw i64 %88, 1
  %103 = icmp eq i64 %102, 9
  br i1 %103, label %83, label %87, !llvm.loop !17
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f64(double, i32 immarg) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f32(float, i32 immarg) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.copysign.f32(float, float) #2

; Function Attrs: nofree nounwind
declare noundef i32 @putchar(i32 noundef) local_unnamed_addr #3

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nofree nounwind }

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
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = distinct !{!13, !12}
!14 = !{!15, !15, i64 0}
!15 = !{!"float", !7, i64 0}
!16 = distinct !{!16, !12}
!17 = distinct !{!17, !12}
