; @source: tests/e2e/src/calls/stack_args_noreturn.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/stack_args_noreturn.c'
source_filename = "tests/e2e/src/calls/stack_args_noreturn.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [8 x i8] c"%d %lu\0A\00", align 1
@seed = dso_local global i64 81985529216486895, align 8
@stdout = external global ptr, align 8

; Function Attrs: noinline nounwind uwtable
define dso_local void @show(i32 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7, i64 noundef %8) #0 {
  %10 = alloca i32, align 4
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca [8 x i64], align 16
  %20 = alloca i64, align 8
  %21 = alloca i32, align 4
  store i32 %0, ptr %10, align 4, !tbaa !9
  store i64 %1, ptr %11, align 8, !tbaa !10
  store i64 %2, ptr %12, align 8, !tbaa !10
  store i64 %3, ptr %13, align 8, !tbaa !10
  store i64 %4, ptr %14, align 8, !tbaa !10
  store i64 %5, ptr %15, align 8, !tbaa !10
  store i64 %6, ptr %16, align 8, !tbaa !10
  store i64 %7, ptr %17, align 8, !tbaa !10
  store i64 %8, ptr %18, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %19) #5
  %22 = load i64, ptr %11, align 8, !tbaa !10
  store i64 %22, ptr %19, align 8, !tbaa !10
  %23 = getelementptr inbounds i64, ptr %19, i64 1
  %24 = load i64, ptr %12, align 8, !tbaa !10
  store i64 %24, ptr %23, align 8, !tbaa !10
  %25 = getelementptr inbounds i64, ptr %19, i64 2
  %26 = load i64, ptr %13, align 8, !tbaa !10
  store i64 %26, ptr %25, align 8, !tbaa !10
  %27 = getelementptr inbounds i64, ptr %19, i64 3
  %28 = load i64, ptr %14, align 8, !tbaa !10
  store i64 %28, ptr %27, align 8, !tbaa !10
  %29 = getelementptr inbounds i64, ptr %19, i64 4
  %30 = load i64, ptr %15, align 8, !tbaa !10
  store i64 %30, ptr %29, align 8, !tbaa !10
  %31 = getelementptr inbounds i64, ptr %19, i64 5
  %32 = load i64, ptr %16, align 8, !tbaa !10
  store i64 %32, ptr %31, align 8, !tbaa !10
  %33 = getelementptr inbounds i64, ptr %19, i64 6
  %34 = load i64, ptr %17, align 8, !tbaa !10
  store i64 %34, ptr %33, align 8, !tbaa !10
  %35 = getelementptr inbounds i64, ptr %19, i64 7
  %36 = load i64, ptr %18, align 8, !tbaa !10
  store i64 %36, ptr %35, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %20) #5
  store i64 0, ptr %20, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %21) #5
  store i32 0, ptr %21, align 4, !tbaa !9
  br label %37

37:                                               ; preds = %55, %9
  %38 = load i32, ptr %21, align 4, !tbaa !9
  %39 = load i32, ptr %10, align 4, !tbaa !9
  %40 = icmp slt i32 %38, %39
  br i1 %40, label %41, label %44

41:                                               ; preds = %37
  %42 = load i32, ptr %21, align 4, !tbaa !9
  %43 = icmp slt i32 %42, 8
  br label %44

44:                                               ; preds = %41, %37
  %45 = phi i1 [ false, %37 ], [ %43, %41 ]
  br i1 %45, label %47, label %46

46:                                               ; preds = %44
  call void @llvm.lifetime.end.p0(ptr %21) #5
  br label %58

47:                                               ; preds = %44
  %48 = load i64, ptr %20, align 8, !tbaa !10
  %49 = mul i64 %48, 31
  %50 = load i32, ptr %21, align 4, !tbaa !9
  %51 = sext i32 %50 to i64
  %52 = getelementptr inbounds [8 x i64], ptr %19, i64 0, i64 %51
  %53 = load i64, ptr %52, align 8, !tbaa !10
  %54 = add i64 %49, %53
  store i64 %54, ptr %20, align 8, !tbaa !10
  br label %55

55:                                               ; preds = %47
  %56 = load i32, ptr %21, align 4, !tbaa !9
  %57 = add nsw i32 %56, 1
  store i32 %57, ptr %21, align 4, !tbaa !9
  br label %37, !llvm.loop !12

58:                                               ; preds = %46
  %59 = load i32, ptr %10, align 4, !tbaa !9
  %60 = load i64, ptr %20, align 8, !tbaa !10
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %59, i64 noundef %60)
  call void @llvm.lifetime.end.p0(ptr %20) #5
  call void @llvm.lifetime.end.p0(ptr %19) #5
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #3 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5
  %4 = load volatile i64, ptr @seed, align 8, !tbaa !10
  store i64 %4, ptr %2, align 8, !tbaa !10
  call void @show(i32 noundef 6, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 0, i64 noundef 0)
  %5 = load i64, ptr %2, align 8, !tbaa !10
  call void @show(i32 noundef 7, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %5, i64 noundef 0)
  %6 = load i64, ptr %2, align 8, !tbaa !10
  call void @show(i32 noundef 8, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %6)
  %7 = load i64, ptr %2, align 8, !tbaa !10
  %8 = load i64, ptr %2, align 8, !tbaa !10
  %9 = load i64, ptr %2, align 8, !tbaa !10
  %10 = load i64, ptr %2, align 8, !tbaa !10
  %11 = load i64, ptr %2, align 8, !tbaa !10
  %12 = load i64, ptr %2, align 8, !tbaa !10
  %13 = load i64, ptr %2, align 8, !tbaa !10
  %14 = load i64, ptr %2, align 8, !tbaa !10
  call void @show(i32 noundef 8, i64 noundef %7, i64 noundef %8, i64 noundef %9, i64 noundef %10, i64 noundef %11, i64 noundef %12, i64 noundef %13, i64 noundef %14)
  call void @llvm.lifetime.start.p0(ptr %3) #5
  %15 = load volatile i64, ptr @seed, align 8, !tbaa !10
  %16 = add nsw i64 %15, 42
  store i64 %16, ptr %3, align 8, !tbaa !10
  %17 = load i64, ptr %3, align 8, !tbaa !10
  %18 = load i64, ptr %3, align 8, !tbaa !10
  %19 = add nsw i64 %18, 1
  %20 = load i64, ptr %3, align 8, !tbaa !10
  %21 = add nsw i64 %20, 2
  call void @show(i32 noundef 8, i64 noundef %17, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %19, i64 noundef %21)
  %22 = load ptr, ptr @stdout, align 8, !tbaa !14
  %23 = call i32 @fflush(ptr noundef %22)
  call void @exit(i32 noundef 0) #6
  unreachable
}

declare i32 @fflush(ptr noundef) #2

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #4

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { noreturn nounwind }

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
!11 = !{!"long", !7, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = !{!15, !15, i64 0}
!15 = !{!"p1 _ZTS8_IO_FILE", !16, i64 0}
!16 = !{!"any pointer", !7, i64 0}
