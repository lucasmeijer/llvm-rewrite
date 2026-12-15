; @source: tests/e2e/src/intrinsics/saturating.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/saturating.c'
source_filename = "tests/e2e/src/intrinsics/saturating.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [35 x i8] c"%d %d %u %u %d %d %llu %llu %d %d\0A\00", align 1
@s8 = internal unnamed_addr constant [7 x i8] c"\00\01\FF\7F\80d\9C", align 1
@u8 = internal unnamed_addr constant [7 x i8] c"\00\01\FF\80\C87\03", align 1
@s32 = internal unnamed_addr constant [7 x i32] [i32 0, i32 1, i32 -1, i32 2147483647, i32 -2147483648, i32 2000000000, i32 -2000000000], align 16
@u64 = internal unnamed_addr constant [7 x i64] [i64 0, i64 1, i64 -1, i64 -9223372036854775808, i64 12345678901234, i64 5, i64 3], align 16
@s16 = internal unnamed_addr constant [7 x i16] [i16 0, i16 1, i16 -1, i16 32767, i16 -32768, i16 30000, i16 -30000], align 2

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  br label %1

1:                                                ; preds = %0, %14
  %2 = phi i64 [ 0, %0 ], [ %15, %14 ]
  %3 = getelementptr inbounds nuw i8, ptr @s8, i64 %2
  %4 = load i8, ptr %3, align 1, !tbaa !9
  %5 = getelementptr inbounds nuw i8, ptr @u8, i64 %2
  %6 = load i8, ptr %5, align 1, !tbaa !9
  %7 = getelementptr inbounds nuw [4 x i8], ptr @s32, i64 %2
  %8 = load i32, ptr %7, align 4, !tbaa !10
  %9 = getelementptr inbounds nuw [8 x i8], ptr @u64, i64 %2
  %10 = load i64, ptr %9, align 8, !tbaa !11
  %11 = getelementptr inbounds nuw [2 x i8], ptr @s16, i64 %2
  %12 = load i16, ptr %11, align 2, !tbaa !13
  br label %17

13:                                               ; preds = %14
  ret i32 0

14:                                               ; preds = %17
  %15 = add nuw nsw i64 %2, 1
  %16 = icmp eq i64 %15, 7
  br i1 %16, label %13, label %1, !llvm.loop !15

17:                                               ; preds = %1, %17
  %18 = phi i64 [ 0, %1 ], [ %46, %17 ]
  %19 = getelementptr inbounds nuw i8, ptr @s8, i64 %18
  %20 = load i8, ptr %19, align 1, !tbaa !9
  %21 = tail call i8 @llvm.sadd.sat.i8(i8 %4, i8 %20)
  %22 = sext i8 %21 to i32
  %23 = tail call i8 @llvm.ssub.sat.i8(i8 %4, i8 %20)
  %24 = sext i8 %23 to i32
  %25 = getelementptr inbounds nuw i8, ptr @u8, i64 %18
  %26 = load i8, ptr %25, align 1, !tbaa !9
  %27 = tail call i8 @llvm.uadd.sat.i8(i8 %6, i8 %26)
  %28 = zext i8 %27 to i32
  %29 = tail call i8 @llvm.usub.sat.i8(i8 %6, i8 %26)
  %30 = zext i8 %29 to i32
  %31 = getelementptr inbounds nuw [4 x i8], ptr @s32, i64 %18
  %32 = load i32, ptr %31, align 4, !tbaa !10
  %33 = tail call i32 @llvm.sadd.sat.i32(i32 %8, i32 %32)
  %34 = tail call i32 @llvm.ssub.sat.i32(i32 %8, i32 %32)
  %35 = getelementptr inbounds nuw [8 x i8], ptr @u64, i64 %18
  %36 = load i64, ptr %35, align 8, !tbaa !11
  %37 = tail call i64 @llvm.uadd.sat.i64(i64 %10, i64 %36)
  %38 = tail call i64 @llvm.usub.sat.i64(i64 %10, i64 %36)
  %39 = getelementptr inbounds nuw [2 x i8], ptr @s16, i64 %18
  %40 = load i16, ptr %39, align 2, !tbaa !13
  %41 = tail call i16 @llvm.sadd.sat.i16(i16 %12, i16 %40)
  %42 = sext i16 %41 to i32
  %43 = tail call i16 @llvm.ssub.sat.i16(i16 %12, i16 %40)
  %44 = sext i16 %43 to i32
  %45 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %22, i32 noundef %24, i32 noundef %28, i32 noundef %30, i32 noundef %33, i32 noundef %34, i64 noundef %37, i64 noundef %38, i32 noundef %42, i32 noundef %44)
  %46 = add nuw nsw i64 %18, 1
  %47 = icmp eq i64 %46, 7
  br i1 %47, label %14, label %17, !llvm.loop !17
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.sadd.sat.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ssub.sat.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.uadd.sat.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.usub.sat.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.sadd.sat.i32(i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.sadd.sat.i16(i16, i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ssub.sat.i16(i16, i16) #2

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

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
!9 = !{!7, !7, i64 0}
!10 = !{!6, !6, i64 0}
!11 = !{!12, !12, i64 0}
!12 = !{!"long long", !7, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"short", !7, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16}
