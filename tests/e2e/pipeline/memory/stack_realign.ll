; @source: tests/e2e/src/memory/stack_realign.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/stack_realign.c'
source_filename = "tests/e2e/src/memory/stack_realign.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5
  store i64 0, ptr %2, align 8, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #5
  store i32 1, ptr %3, align 4, !tbaa !11
  br label %4

4:                                                ; preds = %24, %0
  %5 = load i32, ptr %3, align 4, !tbaa !11
  %6 = icmp slt i32 %5, 10
  br i1 %6, label %8, label %7

7:                                                ; preds = %4
  call void @llvm.lifetime.end.p0(ptr %3) #5
  br label %27

8:                                                ; preds = %4
  %9 = load i32, ptr %3, align 4, !tbaa !11
  %10 = call i32 @f32(i32 noundef %9)
  %11 = load i32, ptr %3, align 4, !tbaa !11
  %12 = call i32 @f64v(i32 noundef %11)
  %13 = add nsw i32 %10, %12
  %14 = sext i32 %13 to i64
  %15 = load i32, ptr %3, align 4, !tbaa !11
  %16 = sext i32 %15 to i64
  %17 = load i32, ptr %3, align 4, !tbaa !11
  %18 = mul nsw i32 %17, 3
  %19 = sext i32 %18 to i64
  %20 = call i64 @many(i64 noundef %16, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %19)
  %21 = add nsw i64 %14, %20
  %22 = load i64, ptr %2, align 8, !tbaa !9
  %23 = add nsw i64 %22, %21
  store i64 %23, ptr %2, align 8, !tbaa !9
  br label %24

24:                                               ; preds = %8
  %25 = load i32, ptr %3, align 4, !tbaa !11
  %26 = add nsw i32 %25, 1
  store i32 %26, ptr %3, align 4, !tbaa !11
  br label %4, !llvm.loop !12

27:                                               ; preds = %7
  %28 = load i64, ptr %2, align 8, !tbaa !9
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %28)
  call void @llvm.lifetime.end.p0(ptr %2) #5
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @f32(i32 noundef %0) #2 {
  %2 = alloca i32, align 4
  %3 = alloca [40 x i8], align 32
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr %3) #5
  call void @llvm.lifetime.start.p0(ptr %4) #5
  %6 = load i32, ptr %2, align 4, !tbaa !11
  store i32 %6, ptr %4, align 4, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr %5) #5
  store i32 0, ptr %5, align 4, !tbaa !11
  br label %7

7:                                                ; preds = %18, %1
  %8 = load i32, ptr %5, align 4, !tbaa !11
  %9 = zext i32 %8 to i64
  %10 = icmp ult i64 %9, 40
  br i1 %10, label %12, label %11

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %5) #5
  br label %21

12:                                               ; preds = %7
  %13 = load i32, ptr %2, align 4, !tbaa !11
  %14 = trunc i32 %13 to i8
  %15 = load i32, ptr %5, align 4, !tbaa !11
  %16 = zext i32 %15 to i64
  %17 = getelementptr inbounds nuw [40 x i8], ptr %3, i64 0, i64 %16
  store i8 %14, ptr %17, align 1, !tbaa !14
  br label %18

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !tbaa !11
  %20 = add i32 %19, 1
  store i32 %20, ptr %5, align 4, !tbaa !11
  br label %7, !llvm.loop !15

21:                                               ; preds = %11
  %22 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 0
  %23 = call i32 @check(ptr noundef %22, i64 noundef 32)
  %24 = mul nsw i32 %23, 1000
  %25 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 39
  %26 = load i8, ptr %25, align 1, !tbaa !14
  %27 = sext i8 %26 to i32
  %28 = add nsw i32 %24, %27
  %29 = load i32, ptr %4, align 4, !tbaa !11
  %30 = add nsw i32 %28, %29
  call void @llvm.lifetime.end.p0(ptr %4) #5
  call void @llvm.lifetime.end.p0(ptr %3) #5
  ret i32 %30
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f64v(i32 noundef %0) #2 {
  %2 = alloca i32, align 4
  %3 = alloca [3 x i32], align 64
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  store i32 %0, ptr %2, align 4, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr %3) #5
  %8 = load i32, ptr %2, align 4, !tbaa !11
  %9 = zext i32 %8 to i64
  %10 = call ptr @llvm.stacksave.p0()
  store ptr %10, ptr %4, align 8
  %11 = alloca i32, i64 %9, align 16
  store i64 %9, ptr %5, align 8
  call void @llvm.lifetime.start.p0(ptr %6) #5
  store i32 0, ptr %6, align 4, !tbaa !11
  br label %12

12:                                               ; preds = %22, %1
  %13 = load i32, ptr %6, align 4, !tbaa !11
  %14 = load i32, ptr %2, align 4, !tbaa !11
  %15 = icmp slt i32 %13, %14
  br i1 %15, label %17, label %16

16:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %6) #5
  br label %25

17:                                               ; preds = %12
  %18 = load i32, ptr %6, align 4, !tbaa !11
  %19 = load i32, ptr %6, align 4, !tbaa !11
  %20 = sext i32 %19 to i64
  %21 = getelementptr inbounds i32, ptr %11, i64 %20
  store i32 %18, ptr %21, align 4, !tbaa !11
  br label %22

22:                                               ; preds = %17
  %23 = load i32, ptr %6, align 4, !tbaa !11
  %24 = add nsw i32 %23, 1
  store i32 %24, ptr %6, align 4, !tbaa !11
  br label %12, !llvm.loop !16

25:                                               ; preds = %16
  %26 = load i32, ptr %2, align 4, !tbaa !11
  %27 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0
  store i32 %26, ptr %27, align 64, !tbaa !11
  %28 = load i32, ptr %2, align 4, !tbaa !11
  %29 = sub nsw i32 %28, 1
  %30 = sext i32 %29 to i64
  %31 = getelementptr inbounds i32, ptr %11, i64 %30
  %32 = load i32, ptr %31, align 4, !tbaa !11
  %33 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1
  store i32 %32, ptr %33, align 4, !tbaa !11
  %34 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0
  %35 = call i32 @check(ptr noundef %34, i64 noundef 64)
  %36 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2
  store i32 %35, ptr %36, align 8, !tbaa !11
  %37 = load i32, ptr %2, align 4, !tbaa !11
  %38 = mul nsw i32 %37, 2
  %39 = zext i32 %38 to i64
  %40 = alloca i32, i64 %39, align 16
  store i64 %39, ptr %7, align 8
  %41 = load i32, ptr %2, align 4, !tbaa !11
  %42 = mul nsw i32 %41, 2
  %43 = sub nsw i32 %42, 1
  %44 = sext i32 %43 to i64
  %45 = getelementptr inbounds i32, ptr %40, i64 %44
  store i32 7, ptr %45, align 4, !tbaa !11
  %46 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0
  %47 = load i32, ptr %46, align 64, !tbaa !11
  %48 = mul nsw i32 %47, 100
  %49 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1
  %50 = load i32, ptr %49, align 4, !tbaa !11
  %51 = mul nsw i32 %50, 10
  %52 = add nsw i32 %48, %51
  %53 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2
  %54 = load i32, ptr %53, align 8, !tbaa !11
  %55 = add nsw i32 %52, %54
  %56 = load i32, ptr %2, align 4, !tbaa !11
  %57 = mul nsw i32 %56, 2
  %58 = sub nsw i32 %57, 1
  %59 = sext i32 %58 to i64
  %60 = getelementptr inbounds i32, ptr %40, i64 %59
  %61 = load i32, ptr %60, align 4, !tbaa !11
  %62 = mul nsw i32 %61, 1000
  %63 = add nsw i32 %55, %62
  %64 = call i32 @check(ptr noundef %11, i64 noundef 4)
  %65 = mul nsw i32 %64, 10000
  %66 = add nsw i32 %63, %65
  %67 = load ptr, ptr %4, align 8
  call void @llvm.stackrestore.p0(ptr %67)
  call void @llvm.lifetime.end.p0(ptr %3) #5
  ret i32 %66
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @many(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7) #2 {
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca [4 x i64], align 128
  store i64 %0, ptr %9, align 8, !tbaa !9
  store i64 %1, ptr %10, align 8, !tbaa !9
  store i64 %2, ptr %11, align 8, !tbaa !9
  store i64 %3, ptr %12, align 8, !tbaa !9
  store i64 %4, ptr %13, align 8, !tbaa !9
  store i64 %5, ptr %14, align 8, !tbaa !9
  store i64 %6, ptr %15, align 8, !tbaa !9
  store i64 %7, ptr %16, align 8, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %17) #5
  %18 = load i64, ptr %9, align 8, !tbaa !9
  %19 = load i64, ptr %13, align 8, !tbaa !9
  %20 = add nsw i64 %18, %19
  store i64 %20, ptr %17, align 8, !tbaa !9
  %21 = getelementptr inbounds i64, ptr %17, i64 1
  %22 = load i64, ptr %10, align 8, !tbaa !9
  %23 = load i64, ptr %14, align 8, !tbaa !9
  %24 = add nsw i64 %22, %23
  store i64 %24, ptr %21, align 8, !tbaa !9
  %25 = getelementptr inbounds i64, ptr %17, i64 2
  %26 = load i64, ptr %11, align 8, !tbaa !9
  %27 = load i64, ptr %15, align 8, !tbaa !9
  %28 = add nsw i64 %26, %27
  store i64 %28, ptr %25, align 8, !tbaa !9
  %29 = getelementptr inbounds i64, ptr %17, i64 3
  %30 = load i64, ptr %12, align 8, !tbaa !9
  %31 = load i64, ptr %16, align 8, !tbaa !9
  %32 = add nsw i64 %30, %31
  store i64 %32, ptr %29, align 8, !tbaa !9
  %33 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0
  %34 = load i64, ptr %33, align 128, !tbaa !9
  %35 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 1
  %36 = load i64, ptr %35, align 8, !tbaa !9
  %37 = mul nsw i64 %34, %36
  %38 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 2
  %39 = load i64, ptr %38, align 16, !tbaa !9
  %40 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 3
  %41 = load i64, ptr %40, align 8, !tbaa !9
  %42 = mul nsw i64 %39, %41
  %43 = add nsw i64 %37, %42
  %44 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0
  %45 = call i32 @check(ptr noundef %44, i64 noundef 128)
  %46 = sext i32 %45 to i64
  %47 = add nsw i64 %43, %46
  call void @llvm.lifetime.end.p0(ptr %17) #5
  ret i64 %47
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind uwtable
define internal i32 @check(ptr noundef %0, i64 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store ptr %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !9
  %5 = load ptr, ptr %3, align 8, !tbaa !17
  %6 = ptrtoint ptr %5 to i64
  %7 = load i64, ptr %4, align 8, !tbaa !9
  %8 = urem i64 %6, %7
  %9 = icmp eq i64 %8, 0
  %10 = zext i1 %9 to i32
  ret i32 %10
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #4

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn }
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
!10 = !{!"long", !7, i64 0}
!11 = !{!6, !6, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = !{!7, !7, i64 0}
!15 = distinct !{!15, !13}
!16 = distinct !{!16, !13}
!17 = !{!18, !18, i64 0}
!18 = !{!"any pointer", !7, i64 0}
