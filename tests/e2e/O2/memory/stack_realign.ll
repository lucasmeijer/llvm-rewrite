; @source: tests/e2e/src/memory/stack_realign.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/stack_realign.c'
source_filename = "tests/e2e/src/memory/stack_realign.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = tail call fastcc i32 @f32(i32 noundef 1)
  %2 = tail call fastcc i32 @f64v(i32 noundef 1)
  %3 = add nsw i32 %2, %1
  %4 = sext i32 %3 to i64
  %5 = tail call fastcc i64 @many(i64 noundef 1, i64 noundef 3)
  %6 = add i64 %5, %4
  %7 = tail call fastcc i32 @f32(i32 noundef 2)
  %8 = tail call fastcc i32 @f64v(i32 noundef 2)
  %9 = add nsw i32 %8, %7
  %10 = sext i32 %9 to i64
  %11 = tail call fastcc i64 @many(i64 noundef 2, i64 noundef 6)
  %12 = add i64 %11, %6
  %13 = add i64 %12, %10
  %14 = tail call fastcc i32 @f32(i32 noundef 3)
  %15 = tail call fastcc i32 @f64v(i32 noundef 3)
  %16 = add nsw i32 %15, %14
  %17 = sext i32 %16 to i64
  %18 = tail call fastcc i64 @many(i64 noundef 3, i64 noundef 9)
  %19 = add i64 %18, %13
  %20 = add i64 %19, %17
  %21 = tail call fastcc i32 @f32(i32 noundef 4)
  %22 = tail call fastcc i32 @f64v(i32 noundef 4)
  %23 = add nsw i32 %22, %21
  %24 = sext i32 %23 to i64
  %25 = tail call fastcc i64 @many(i64 noundef 4, i64 noundef 12)
  %26 = add i64 %25, %20
  %27 = add i64 %26, %24
  %28 = tail call fastcc i32 @f32(i32 noundef 5)
  %29 = tail call fastcc i32 @f64v(i32 noundef 5)
  %30 = add nsw i32 %29, %28
  %31 = sext i32 %30 to i64
  %32 = tail call fastcc i64 @many(i64 noundef 5, i64 noundef 15)
  %33 = add i64 %32, %27
  %34 = add i64 %33, %31
  %35 = tail call fastcc i32 @f32(i32 noundef 6)
  %36 = tail call fastcc i32 @f64v(i32 noundef 6)
  %37 = add nsw i32 %36, %35
  %38 = sext i32 %37 to i64
  %39 = tail call fastcc i64 @many(i64 noundef 6, i64 noundef 18)
  %40 = add i64 %39, %34
  %41 = add i64 %40, %38
  %42 = tail call fastcc i32 @f32(i32 noundef 7)
  %43 = tail call fastcc i32 @f64v(i32 noundef 7)
  %44 = add nsw i32 %43, %42
  %45 = sext i32 %44 to i64
  %46 = tail call fastcc i64 @many(i64 noundef 7, i64 noundef 21)
  %47 = add i64 %46, %41
  %48 = add i64 %47, %45
  %49 = tail call fastcc i32 @f32(i32 noundef 8)
  %50 = tail call fastcc i32 @f64v(i32 noundef 8)
  %51 = add nsw i32 %50, %49
  %52 = sext i32 %51 to i64
  %53 = tail call fastcc i64 @many(i64 noundef 8, i64 noundef 24)
  %54 = add i64 %53, %48
  %55 = add i64 %54, %52
  %56 = tail call fastcc i32 @f32(i32 noundef 9)
  %57 = tail call fastcc i32 @f64v(i32 noundef 9)
  %58 = add nsw i32 %57, %56
  %59 = sext i32 %58 to i64
  %60 = tail call fastcc i64 @many(i64 noundef 9, i64 noundef 27)
  %61 = add i64 %60, %55
  %62 = add i64 %61, %59
  %63 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %62)
  ret i32 0
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc range(i32 -2147482776, 1137) i32 @f32(i32 noundef range(i32 -2147483648, 10) %0) unnamed_addr #1 {
  %2 = shl i32 %0, 24
  %3 = ashr exact i32 %2, 24
  %4 = add nsw i32 %0, 1000
  %5 = add nsw i32 %4, %3
  ret i32 %5
}

; Function Attrs: nofree noinline norecurse nosync nounwind memory(none) uwtable
define internal fastcc range(i32 -2147476648, -2147483648) i32 @f64v(i32 noundef range(i32 -2147483648, 10) %0) unnamed_addr #2 {
  %2 = zext i32 %0 to i64
  %3 = alloca i32, i64 %2, align 16
  %4 = icmp sgt i32 %0, 0
  br i1 %4, label %5, label %29

5:                                                ; preds = %1
  %6 = and i64 %2, 7
  %7 = icmp ult i32 %0, 8
  br i1 %7, label %12, label %8

8:                                                ; preds = %5
  %9 = and i64 %2, 2147483640
  br label %34

10:                                               ; preds = %34
  %11 = icmp eq i64 %6, 0
  br i1 %11, label %23, label %12

12:                                               ; preds = %10, %5
  %13 = phi i64 [ 0, %5 ], [ %60, %10 ]
  %14 = icmp ne i64 %6, 0
  tail call void @llvm.assume(i1 %14)
  br label %15

15:                                               ; preds = %15, %12
  %16 = phi i64 [ %20, %15 ], [ %13, %12 ]
  %17 = phi i64 [ %21, %15 ], [ 0, %12 ]
  %18 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %16
  %19 = trunc nuw nsw i64 %16 to i32
  store i32 %19, ptr %18, align 4, !tbaa !9
  %20 = add nuw nsw i64 %16, 1
  %21 = add i64 %17, 1
  %22 = icmp eq i64 %21, %6
  br i1 %22, label %23, label %15, !llvm.loop !10

23:                                               ; preds = %15, %10
  %24 = zext nneg i32 %0 to i64
  %25 = getelementptr [4 x i8], ptr %3, i64 %24
  %26 = getelementptr i8, ptr %25, i64 -4
  %27 = load i32, ptr %26, align 4, !tbaa !9
  %28 = mul nsw i32 %27, 10
  br label %29

29:                                               ; preds = %1, %23
  %30 = phi i32 [ %28, %23 ], [ 0, %1 ]
  %31 = mul nsw i32 %0, 100
  %32 = add nsw i32 %31, 17001
  %33 = add i32 %32, %30
  ret i32 %33

34:                                               ; preds = %34, %8
  %35 = phi i64 [ 0, %8 ], [ %60, %34 ]
  %36 = phi i64 [ 0, %8 ], [ %61, %34 ]
  %37 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %35
  %38 = trunc nuw nsw i64 %35 to i32
  store i32 %38, ptr %37, align 16, !tbaa !9
  %39 = or disjoint i64 %35, 1
  %40 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %39
  %41 = trunc nuw nsw i64 %39 to i32
  store i32 %41, ptr %40, align 4, !tbaa !9
  %42 = or disjoint i64 %35, 2
  %43 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %42
  %44 = trunc nuw nsw i64 %42 to i32
  store i32 %44, ptr %43, align 8, !tbaa !9
  %45 = or disjoint i64 %35, 3
  %46 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %45
  %47 = trunc nuw nsw i64 %45 to i32
  store i32 %47, ptr %46, align 4, !tbaa !9
  %48 = or disjoint i64 %35, 4
  %49 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %48
  %50 = trunc nuw nsw i64 %48 to i32
  store i32 %50, ptr %49, align 16, !tbaa !9
  %51 = or disjoint i64 %35, 5
  %52 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %51
  %53 = trunc nuw nsw i64 %51 to i32
  store i32 %53, ptr %52, align 4, !tbaa !9
  %54 = or disjoint i64 %35, 6
  %55 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %54
  %56 = trunc nuw nsw i64 %54 to i32
  store i32 %56, ptr %55, align 8, !tbaa !9
  %57 = or disjoint i64 %35, 7
  %58 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %57
  %59 = trunc nuw nsw i64 %57 to i32
  store i32 %59, ptr %58, align 4, !tbaa !9
  %60 = add nuw nsw i64 %35, 8
  %61 = add i64 %36, 8
  %62 = icmp eq i64 %61, %9
  br i1 %62, label %10, label %34, !llvm.loop !12
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc range(i64 -38654705583, 424) i64 @many(i64 noundef range(i64 -2147483648, 10) %0, i64 noundef range(i64 -2147483648, 28) %1) unnamed_addr #1 {
  %3 = shl nsw i64 %0, 3
  %4 = mul nsw i64 %1, 10
  %5 = add nsw i64 %3, 81
  %6 = add nsw i64 %5, %4
  ret i64 %6
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #4

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree noinline norecurse nosync nounwind memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }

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
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.unroll.disable"}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
