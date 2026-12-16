; @source: tests/function/src/abi/fp_abi.c
; @llc: -O2
; @driver: tests/function/src/abi/fp_abi.driver.c
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/fp_abi.c'
source_filename = "tests/function/src/abi/fp_abi.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local double @many_doubles(double noundef %0, double noundef %1, double noundef %2, double noundef %3, double noundef %4, double noundef %5, double noundef %6, double noundef %7, double noundef %8, double noundef %9, float noundef %10, double noundef %11) local_unnamed_addr #0 {
  %13 = fsub double %0, %1
  %14 = tail call double @llvm.fmuladd.f64(double %2, double 2.000000e+00, double %13)
  %15 = fsub double %14, %3
  %16 = tail call double @llvm.fmuladd.f64(double %4, double 3.000000e+00, double %15)
  %17 = fsub double %16, %5
  %18 = tail call double @llvm.fmuladd.f64(double %6, double 4.000000e+00, double %17)
  %19 = fsub double %18, %7
  %20 = tail call double @llvm.fmuladd.f64(double %8, double 5.000000e+00, double %19)
  %21 = fsub double %20, %9
  %22 = fmul float %10, 6.000000e+00
  %23 = fpext float %22 to double
  %24 = fadd double %21, %23
  %25 = fsub double %24, %11
  ret double %25
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef x86_fp80 @ld_mix(i32 noundef %0, x86_fp80 noundef %1, double noundef %2, x86_fp80 noundef %3, float noundef %4, x86_fp80 noundef %5) local_unnamed_addr #0 {
  %7 = sitofp i32 %0 to x86_fp80
  %8 = fpext double %2 to x86_fp80
  %9 = tail call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %7, x86_fp80 %1, x86_fp80 %8)
  %10 = fpext float %4 to x86_fp80
  %11 = fneg x86_fp80 %3
  %12 = tail call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %11, x86_fp80 %10, x86_fp80 %9)
  %13 = fadd x86_fp80 %5, %12
  ret x86_fp80 %13
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #1

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef x86_fp80 @ld_ret(x86_fp80 noundef %0) local_unnamed_addr #0 {
  %2 = tail call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %0, x86_fp80 %0, x86_fp80 -1.000000e+00)
  ret x86_fp80 %2
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef double @ld_to_d(x86_fp80 noundef %0) local_unnamed_addr #0 {
  %2 = fptrunc x86_fp80 %0 to double
  %3 = fdiv double %2, 3.000000e+00
  ret double %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef half @h_add(half noundef %0, half noundef %1) local_unnamed_addr #0 {
  %3 = fadd half %0, %1
  ret half %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef float @h_widen(half noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = fpext half %0 to float
  %4 = sitofp i32 %1 to float
  %5 = fmul float %3, %4
  ret float %5
}

; Function Attrs: nounwind uwtable
define dso_local double @callback(ptr nofree noundef readonly captures(none) %0, double noundef %1) local_unnamed_addr #2 {
  %3 = tail call double %0(double noundef %1, x86_fp80 noundef 5.000000e-01) #6
  %4 = fneg double %1
  %5 = tail call double %0(double noundef %4, x86_fp80 noundef 2.000000e+00) #6
  %6 = fadd double %3, %5
  ret double %6
}

; Function Attrs: nofree norecurse nosync nounwind uwtable
define dso_local x86_fp80 @ld_varargs(i32 noundef %0, ...) local_unnamed_addr #3 {
  %2 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #6
  call void @llvm.va_start.p0(ptr nonnull %2)
  %3 = icmp sgt i32 %0, 0
  br i1 %3, label %4, label %11

4:                                                ; preds = %1
  %5 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %6 = getelementptr inbounds nuw i8, ptr %2, i64 4
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %8 = load ptr, ptr %7, align 16
  %9 = load ptr, ptr %5, align 8
  %10 = load i32, ptr %6, align 4
  br label %13

11:                                               ; preds = %41, %1
  %12 = phi x86_fp80 [ 0.000000e+00, %1 ], [ %44, %41 ]
  call void @llvm.va_end.p0(ptr nonnull %2)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #6
  ret x86_fp80 %12

13:                                               ; preds = %4, %41
  %14 = phi i32 [ %10, %4 ], [ %42, %41 ]
  %15 = phi ptr [ %9, %4 ], [ %43, %41 ]
  %16 = phi i32 [ 0, %4 ], [ %45, %41 ]
  %17 = phi x86_fp80 [ 0.000000e+00, %4 ], [ %44, %41 ]
  %18 = and i32 %16, 1
  %19 = icmp eq i32 %18, 0
  br i1 %19, label %26, label %20

20:                                               ; preds = %13
  %21 = getelementptr inbounds nuw i8, ptr %15, i64 15
  %22 = call align 16 ptr @llvm.ptrmask.p0.i64(ptr nonnull %21, i64 -16)
  %23 = getelementptr i8, ptr %22, i64 16
  store ptr %23, ptr %5, align 8
  %24 = load x86_fp80, ptr %22, align 16, !tbaa !9
  %25 = fadd x86_fp80 %17, %24
  br label %41

26:                                               ; preds = %13
  %27 = icmp ult i32 %14, 161
  br i1 %27, label %28, label %32

28:                                               ; preds = %26
  %29 = zext nneg i32 %14 to i64
  %30 = getelementptr i8, ptr %8, i64 %29
  %31 = add nuw nsw i32 %14, 16
  store i32 %31, ptr %6, align 4
  br label %34

32:                                               ; preds = %26
  %33 = getelementptr i8, ptr %15, i64 8
  store ptr %33, ptr %5, align 8
  br label %34

34:                                               ; preds = %32, %28
  %35 = phi i32 [ %31, %28 ], [ %14, %32 ]
  %36 = phi ptr [ %15, %28 ], [ %33, %32 ]
  %37 = phi ptr [ %30, %28 ], [ %15, %32 ]
  %38 = load double, ptr %37, align 8, !tbaa !11
  %39 = fpext double %38 to x86_fp80
  %40 = fsub x86_fp80 %17, %39
  br label %41

41:                                               ; preds = %20, %34
  %42 = phi i32 [ %14, %20 ], [ %35, %34 ]
  %43 = phi ptr [ %23, %20 ], [ %36, %34 ]
  %44 = phi x86_fp80 [ %25, %20 ], [ %40, %34 ]
  %45 = add nuw nsw i32 %16, 1
  %46 = icmp eq i32 %45, %0
  br i1 %46, label %11, label %13, !llvm.loop !13
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #5

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare ptr @llvm.ptrmask.p0.i64(ptr, i64) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #5

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree norecurse nosync nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn }
attributes #6 = { nounwind }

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
!10 = !{!"long double", !7, i64 0}
!11 = !{!12, !12, i64 0}
!12 = !{!"double", !7, i64 0}
!13 = distinct !{!13, !14}
!14 = !{!"llvm.loop.mustprogress"}
