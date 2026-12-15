; @source: tests/e2e/src/intrinsics/frame_return_address.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/frame_return_address.c'
source_filename = "tests/e2e/src/intrinsics/frame_return_address.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [12 x i8] c"%ld %ld %d\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca [64 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  store i32 0, ptr %3, align 4
  br label %7

7:                                                ; preds = %32, %0
  %8 = load i32, ptr %3, align 4
  %9 = icmp slt i32 %8, 64
  br i1 %9, label %10, label %35

10:                                               ; preds = %7
  %11 = load i32, ptr %3, align 4
  %12 = add nsw i32 %11, 8
  %13 = icmp slt i32 %12, 64
  br i1 %13, label %14, label %17

14:                                               ; preds = %10
  %15 = load i32, ptr %3, align 4
  %16 = add nsw i32 %15, 8
  br label %19

17:                                               ; preds = %10
  %18 = load i32, ptr %3, align 4
  br label %19

19:                                               ; preds = %17, %14
  %20 = phi i32 [ %16, %14 ], [ %18, %17 ]
  %21 = sext i32 %20 to i64
  %22 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %21
  call void @llvm.prefetch.p0(ptr %22, i32 0, i32 3, i32 1)
  %23 = load i32, ptr %3, align 4
  %24 = sext i32 %23 to i64
  %25 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %24
  call void @llvm.prefetch.p0(ptr %25, i32 1, i32 1, i32 1)
  %26 = load i32, ptr %3, align 4
  %27 = load i32, ptr %3, align 4
  %28 = mul nsw i32 %26, %27
  %29 = load i32, ptr %3, align 4
  %30 = sext i32 %29 to i64
  %31 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %30
  store i32 %28, ptr %31, align 4
  br label %32

32:                                               ; preds = %19
  %33 = load i32, ptr %3, align 4
  %34 = add nsw i32 %33, 1
  store i32 %34, ptr %3, align 4
  br label %7, !llvm.loop !5

35:                                               ; preds = %7
  store i64 0, ptr %4, align 8
  store i32 0, ptr %5, align 4
  br label %36

36:                                               ; preds = %47, %35
  %37 = load i32, ptr %5, align 4
  %38 = icmp slt i32 %37, 64
  br i1 %38, label %39, label %50

39:                                               ; preds = %36
  %40 = load i32, ptr %5, align 4
  %41 = sext i32 %40 to i64
  %42 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %41
  %43 = load i32, ptr %42, align 4
  %44 = sext i32 %43 to i64
  %45 = load i64, ptr %4, align 8
  %46 = add nsw i64 %45, %44
  store i64 %46, ptr %4, align 8
  br label %47

47:                                               ; preds = %39
  %48 = load i32, ptr %5, align 4
  %49 = add nsw i32 %48, 1
  store i32 %49, ptr %5, align 4
  br label %36, !llvm.loop !7

50:                                               ; preds = %36
  %51 = call i32 @inner(ptr noundef %6)
  %52 = load i64, ptr %4, align 8
  %53 = call i64 @callee()
  %54 = load ptr, ptr %6, align 8
  %55 = icmp ne ptr %54, null
  %56 = zext i1 %55 to i32
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %52, i64 noundef %53, i32 noundef %56)
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @llvm.prefetch.p0(ptr readonly captures(none), i32 immarg range(i32 0, 2), i32 immarg range(i32 0, 4), i32 immarg range(i32 0, 2)) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @inner(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = call ptr @llvm.frameaddress.p0(i32 0)
  %4 = load ptr, ptr %2, align 8
  store ptr %3, ptr %4, align 8
  ret i32 1
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i64 @callee() #0 {
  %1 = alloca ptr, align 8
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = call ptr @frame0()
  store ptr %5, ptr %1, align 8
  %6 = call ptr @llvm.frameaddress.p0(i32 0)
  store ptr %6, ptr %2, align 8
  %7 = call ptr @frame1()
  store ptr %7, ptr %3, align 8
  %8 = call ptr @ret0()
  store ptr %8, ptr %4, align 8
  %9 = load ptr, ptr %1, align 8
  %10 = load ptr, ptr %2, align 8
  %11 = icmp ult ptr %9, %10
  %12 = zext i1 %11 to i32
  %13 = mul nsw i32 %12, 1
  %14 = load ptr, ptr %3, align 8
  %15 = load ptr, ptr %2, align 8
  %16 = icmp eq ptr %14, %15
  %17 = zext i1 %16 to i32
  %18 = mul nsw i32 %17, 2
  %19 = add nsw i32 %13, %18
  %20 = load ptr, ptr %4, align 8
  %21 = icmp ne ptr %20, null
  %22 = zext i1 %21 to i32
  %23 = mul nsw i32 %22, 4
  %24 = add nsw i32 %19, %23
  %25 = sext i32 %24 to i64
  ret i64 %25
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.frameaddress.p0(i32 immarg) #3

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame0() #0 {
  %1 = call ptr @llvm.frameaddress.p0(i32 0)
  ret ptr %1
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame1() #0 {
  %1 = call ptr @llvm.frameaddress.p0(i32 1)
  ret ptr %1
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @ret0() #0 {
  %1 = call ptr @llvm.returnaddress.p0(i32 0)
  ret ptr %1
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.returnaddress.p0(i32 immarg) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
!7 = distinct !{!7, !6}
