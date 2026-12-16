; @source: tests/e2e/src/calls/stack_args_noreturn.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/stack_args_noreturn.c'
source_filename = "tests/e2e/src/calls/stack_args_noreturn.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [8 x i8] c"%d %lu\0A\00", align 1
@seed = dso_local global i64 81985529216486895, align 8
@stdout = external local_unnamed_addr global ptr, align 8

; Function Attrs: nofree noinline nounwind uwtable
define dso_local void @show(i32 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7, i64 noundef %8) local_unnamed_addr #0 {
  %10 = icmp sgt i32 %0, 0
  br i1 %10, label %14, label %11

11:                                               ; preds = %14, %16, %20, %24, %28, %32, %36, %40, %9
  %12 = phi i64 [ 0, %9 ], [ %1, %14 ], [ %18, %16 ], [ %22, %20 ], [ %26, %24 ], [ %30, %28 ], [ %34, %32 ], [ %38, %36 ], [ %42, %40 ]
  %13 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %0, i64 noundef %12)
  ret void

14:                                               ; preds = %9
  %15 = icmp eq i32 %0, 1
  br i1 %15, label %11, label %16

16:                                               ; preds = %14
  %17 = mul i64 %1, 31
  %18 = add i64 %2, %17
  %19 = icmp eq i32 %0, 2
  br i1 %19, label %11, label %20

20:                                               ; preds = %16
  %21 = mul i64 %18, 31
  %22 = add i64 %3, %21
  %23 = icmp eq i32 %0, 3
  br i1 %23, label %11, label %24

24:                                               ; preds = %20
  %25 = mul i64 %22, 31
  %26 = add i64 %4, %25
  %27 = icmp eq i32 %0, 4
  br i1 %27, label %11, label %28

28:                                               ; preds = %24
  %29 = mul i64 %26, 31
  %30 = add i64 %5, %29
  %31 = icmp eq i32 %0, 5
  br i1 %31, label %11, label %32

32:                                               ; preds = %28
  %33 = mul i64 %30, 31
  %34 = add i64 %6, %33
  %35 = icmp eq i32 %0, 6
  br i1 %35, label %11, label %36

36:                                               ; preds = %32
  %37 = mul i64 %34, 31
  %38 = add i64 %7, %37
  %39 = icmp eq i32 %0, 7
  br i1 %39, label %11, label %40

40:                                               ; preds = %36
  %41 = mul i64 %38, 31
  %42 = add i64 %8, %41
  br label %11
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: nofree noreturn nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #2 {
  %1 = load volatile i64, ptr @seed, align 8, !tbaa !9
  tail call void @show(i32 noundef 6, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 0, i64 noundef 0)
  tail call void @show(i32 noundef 7, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %1, i64 noundef 0)
  tail call void @show(i32 noundef 8, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %1)
  tail call void @show(i32 noundef 8, i64 noundef %1, i64 noundef %1, i64 noundef %1, i64 noundef %1, i64 noundef %1, i64 noundef %1, i64 noundef %1, i64 noundef %1)
  %2 = load volatile i64, ptr @seed, align 8, !tbaa !9
  %3 = add nsw i64 %2, 42
  %4 = add nsw i64 %2, 43
  %5 = add nsw i64 %2, 44
  tail call void @show(i32 noundef 8, i64 noundef %3, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %4, i64 noundef %5)
  %6 = load ptr, ptr @stdout, align 8, !tbaa !11
  %7 = tail call i32 @fflush(ptr noundef %6)
  tail call void @exit(i32 noundef 0) #4
  unreachable
}

; Function Attrs: nofree nounwind
declare noundef i32 @fflush(ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: nofree noreturn nounwind
declare void @exit(i32 noundef) local_unnamed_addr #3

attributes #0 = { nofree noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree noreturn nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind }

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
!10 = !{!"long", !7, i64 0}
!11 = !{!12, !12, i64 0}
!12 = !{!"p1 _ZTS8_IO_FILE", !13, i64 0}
!13 = !{!"any pointer", !7, i64 0}
