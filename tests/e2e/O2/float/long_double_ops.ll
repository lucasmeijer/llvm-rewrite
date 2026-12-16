; @source: tests/e2e/src/float/long_double_ops.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/long_double_ops.c'
source_filename = "tests/e2e/src/float/long_double_ops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@vals = internal global [10 x x86_fp80] [x86_fp80 0.000000e+00, x86_fp80 -0.000000e+00, x86_fp80 1.000000e+00, x86_fp80 -1.500000e+00, x86_fp80 f0x4000C90FDAA22168C233, x86_fp80 1.000000e+20, x86_fp80 f0xC03DFFFFFFFFFFFFFFF0, x86_fp80 f0x403EFFFFFFFFFFFFFFFF, x86_fp80 f0x3FFDAAAAAAAAAAAAAAAB, x86_fp80 1.000000e-4000], align 16
@.str = private unnamed_addr constant [12 x i8] c"sum %.21Lg\0A\00", align 1
@.str.1 = private unnamed_addr constant [33 x i8] c"%d: %.21Lg %.21Lg %.21Lg %.21Lg\0A\00", align 1
@.str.2 = private unnamed_addr constant [18 x i8] c"   d %.17g f %.9g\00", align 1
@.str.3 = private unnamed_addr constant [10 x i8] c" s64 %lld\00", align 1
@.str.4 = private unnamed_addr constant [10 x i8] c" u64 %llu\00", align 1
@.str.5 = private unnamed_addr constant [14 x i8] c" s32 %d u8 %u\00", align 1
@.str.6 = private unnamed_addr constant [8 x i8] c" u32 %u\00", align 1
@.str.7 = private unnamed_addr constant [39 x i8] c" fabs %.21Lg floor %.21Lg sqrt %.21Lg\0A\00", align 1
@.str.8 = private unnamed_addr constant [8 x i8] c"%d%d%d \00", align 1
@.str.10 = private unnamed_addr constant [16 x i8] c"u64->ld %.21Lg\0A\00", align 1
@.str.11 = private unnamed_addr constant [16 x i8] c"s64->ld %.21Lg\0A\00", align 1
@.str.12 = private unnamed_addr constant [21 x i8] c"i->ld %.21Lg %.21Lg\0A\00", align 1
@.str.13 = private unnamed_addr constant [25 x i8] c"ldexp %.21Lg pow %.21Lg\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = load volatile x86_fp80, ptr @vals, align 16, !tbaa !9
  %2 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 16), align 16, !tbaa !9
  %3 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 32), align 16, !tbaa !9
  %4 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 48), align 16, !tbaa !9
  %5 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 64), align 16, !tbaa !9
  %6 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 80), align 16, !tbaa !9
  %7 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 96), align 16, !tbaa !9
  %8 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 112), align 16, !tbaa !9
  %9 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 128), align 16, !tbaa !9
  %10 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 144), align 16, !tbaa !9
  %11 = fadd x86_fp80 %1, 0.000000e+00
  %12 = fadd x86_fp80 %11, %2
  %13 = fadd x86_fp80 %12, %3
  %14 = fadd x86_fp80 %13, %4
  %15 = fadd x86_fp80 %14, %5
  %16 = fadd x86_fp80 %15, %6
  %17 = fadd x86_fp80 %16, %7
  %18 = fadd x86_fp80 %17, %8
  %19 = fadd x86_fp80 %18, %9
  %20 = fadd x86_fp80 %19, %10
  %21 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, x86_fp80 noundef %20)
  br label %22

22:                                               ; preds = %0, %72
  %23 = phi i64 [ 0, %0 ], [ %74, %72 ]
  %24 = getelementptr inbounds nuw [16 x i8], ptr @vals, i64 %23
  %25 = load volatile x86_fp80, ptr %24, align 16, !tbaa !9
  %26 = fmul x86_fp80 %25, 3.000000e+00
  %27 = fdiv x86_fp80 %25, 7.000000e+00
  %28 = fadd x86_fp80 %25, -1.000000e-01
  %29 = tail call noundef x86_fp80 @llvm.fmuladd.f80(x86_fp80 %25, x86_fp80 -3.000000e+00, x86_fp80 2.500000e-01)
  %30 = trunc nuw nsw i64 %23 to i32
  %31 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %30, x86_fp80 noundef %26, x86_fp80 noundef %27, x86_fp80 noundef %28, x86_fp80 noundef %29)
  %32 = fptrunc x86_fp80 %25 to double
  %33 = fptrunc x86_fp80 %25 to float
  %34 = fpext float %33 to double
  %35 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, double noundef %32, double noundef %34)
  %36 = tail call x86_fp80 @llvm.fabs.f80(x86_fp80 %25)
  %37 = fcmp olt x86_fp80 %36, 9.300000e+18
  br i1 %37, label %38, label %44

38:                                               ; preds = %22
  %39 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 96), align 16, !tbaa !9
  %40 = fcmp une x86_fp80 %25, %39
  br i1 %40, label %41, label %44

41:                                               ; preds = %38
  %42 = fptosi x86_fp80 %25 to i64
  %43 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, i64 noundef %42)
  br label %44

44:                                               ; preds = %41, %38, %22
  %45 = fcmp oge x86_fp80 %25, 0.000000e+00
  %46 = fcmp olt x86_fp80 %25, 1.800000e+19
  %47 = and i1 %45, %46
  br i1 %47, label %48, label %51

48:                                               ; preds = %44
  %49 = fptoui x86_fp80 %25 to i64
  %50 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, i64 noundef %49)
  br label %51

51:                                               ; preds = %48, %44
  %52 = fcmp ogt x86_fp80 %25, f0xC01E8000000100000000
  %53 = fcmp olt x86_fp80 %25, f0x401E8000000000000000
  %54 = and i1 %52, %53
  br i1 %54, label %55, label %59

55:                                               ; preds = %51
  %56 = fptosi x86_fp80 %25 to i32
  %57 = and i32 %56, 255
  %58 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %56, i32 noundef %57)
  br label %59

59:                                               ; preds = %55, %51
  %60 = fcmp olt x86_fp80 %25, f0x401F8000000000000000
  %61 = and i1 %45, %60
  br i1 %61, label %62, label %65

62:                                               ; preds = %59
  %63 = fptoui x86_fp80 %25 to i32
  %64 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef %63)
  br label %65

65:                                               ; preds = %62, %59
  %66 = tail call x86_fp80 @llvm.floor.f80(x86_fp80 %25)
  br i1 %45, label %67, label %69

67:                                               ; preds = %65
  %68 = tail call x86_fp80 @sqrtl(x86_fp80 noundef %25) #5
  br label %69

69:                                               ; preds = %65, %67
  %70 = phi x86_fp80 [ %68, %67 ], [ -1.000000e+00, %65 ]
  %71 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, x86_fp80 noundef %36, x86_fp80 noundef %66, x86_fp80 noundef %70)
  br label %93

72:                                               ; preds = %93
  %73 = tail call i32 @putchar(i32 10)
  %74 = add nuw nsw i64 %23, 1
  %75 = icmp eq i64 %74, 10
  br i1 %75, label %76, label %22, !llvm.loop !11

76:                                               ; preds = %72
  %77 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, x86_fp80 noundef 0.000000e+00)
  %78 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, x86_fp80 noundef 1.000000e+00)
  %79 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, x86_fp80 noundef f0x403E8000000000000000)
  %80 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, x86_fp80 noundef f0x403EFFFFFFFFFFFFFFFF)
  %81 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, x86_fp80 noundef 0.000000e+00)
  %82 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, x86_fp80 noundef -1.000000e+00)
  %83 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, x86_fp80 noundef f0xC03E8000000000000000)
  %84 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, x86_fp80 noundef f0x402DE0910C1BBEF20000)
  %85 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, x86_fp80 noundef -2.000000e+03, x86_fp80 noundef f0x401EFFFFFFF200000000)
  %86 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, x86_fp80 noundef -1.000000e+03, x86_fp80 noundef f0x401EFFFFFFF900000000)
  %87 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, x86_fp80 noundef 0.000000e+00, x86_fp80 noundef 0.000000e+00)
  %88 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, x86_fp80 noundef 1.000000e+03, x86_fp80 noundef 7.000000e+00)
  %89 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, x86_fp80 noundef 2.000000e+03, x86_fp80 noundef 1.400000e+01)
  %90 = tail call x86_fp80 @ldexpl(x86_fp80 noundef 1.250000e+00, i32 noundef 40) #5
  %91 = tail call x86_fp80 @exp2l(x86_fp80 5.000000e-01) #5
  %92 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.13, x86_fp80 noundef %90, x86_fp80 noundef %91)
  ret i32 0

93:                                               ; preds = %69, %93
  %94 = phi i64 [ 0, %69 ], [ %108, %93 ]
  %95 = getelementptr inbounds nuw [16 x i8], ptr @vals, i64 %94
  %96 = load volatile x86_fp80, ptr %95, align 16, !tbaa !9
  %97 = fcmp olt x86_fp80 %25, %96
  %98 = zext i1 %97 to i32
  %99 = load volatile x86_fp80, ptr %95, align 16, !tbaa !9
  %100 = fcmp oeq x86_fp80 %25, %99
  %101 = zext i1 %100 to i32
  %102 = load volatile x86_fp80, ptr %95, align 16, !tbaa !9
  %103 = fcmp ogt x86_fp80 %25, %102
  %104 = select i1 %103, x86_fp80 %25, x86_fp80 %102
  %105 = fcmp oeq x86_fp80 %104, %25
  %106 = zext i1 %105 to i32
  %107 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.8, i32 noundef %98, i32 noundef %101, i32 noundef %106)
  %108 = add nuw nsw i64 %94, 1
  %109 = icmp eq i64 %108, 10
  br i1 %109, label %72, label %93, !llvm.loop !13
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fabs.f80(x86_fp80) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.floor.f80(x86_fp80) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare x86_fp80 @sqrtl(x86_fp80 noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare x86_fp80 @ldexpl(x86_fp80 noundef, i32 noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #2

declare x86_fp80 @exp2l(x86_fp80) local_unnamed_addr

; Function Attrs: nofree nounwind
declare noundef i32 @putchar(i32 noundef) local_unnamed_addr #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind }
attributes #5 = { nounwind }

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
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = distinct !{!13, !12}
