; @source: tests/e2e/src/intrinsics/frame_return_address.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/frame_return_address.c'
source_filename = "tests/e2e/src/intrinsics/frame_return_address.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [12 x i8] c"%ld %ld %d\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca [64 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6
  call void @llvm.lifetime.start.p0(ptr %3) #6
  store i32 0, ptr %3, align 4, !tbaa !9
  br label %7

7:                                                ; preds = %33, %0
  %8 = load i32, ptr %3, align 4, !tbaa !9
  %9 = icmp slt i32 %8, 64
  br i1 %9, label %11, label %10

10:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %3) #6
  br label %36

11:                                               ; preds = %7
  %12 = load i32, ptr %3, align 4, !tbaa !9
  %13 = add nsw i32 %12, 8
  %14 = icmp slt i32 %13, 64
  br i1 %14, label %15, label %18

15:                                               ; preds = %11
  %16 = load i32, ptr %3, align 4, !tbaa !9
  %17 = add nsw i32 %16, 8
  br label %20

18:                                               ; preds = %11
  %19 = load i32, ptr %3, align 4, !tbaa !9
  br label %20

20:                                               ; preds = %18, %15
  %21 = phi i32 [ %17, %15 ], [ %19, %18 ]
  %22 = sext i32 %21 to i64
  %23 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %22
  call void @llvm.prefetch.p0(ptr %23, i32 0, i32 3, i32 1)
  %24 = load i32, ptr %3, align 4, !tbaa !9
  %25 = sext i32 %24 to i64
  %26 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %25
  call void @llvm.prefetch.p0(ptr %26, i32 1, i32 1, i32 1)
  %27 = load i32, ptr %3, align 4, !tbaa !9
  %28 = load i32, ptr %3, align 4, !tbaa !9
  %29 = mul nsw i32 %27, %28
  %30 = load i32, ptr %3, align 4, !tbaa !9
  %31 = sext i32 %30 to i64
  %32 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %31
  store i32 %29, ptr %32, align 4, !tbaa !9
  br label %33

33:                                               ; preds = %20
  %34 = load i32, ptr %3, align 4, !tbaa !9
  %35 = add nsw i32 %34, 1
  store i32 %35, ptr %3, align 4, !tbaa !9
  br label %7, !llvm.loop !10

36:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(ptr %4) #6
  store i64 0, ptr %4, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %5) #6
  store i32 0, ptr %5, align 4, !tbaa !9
  br label %37

37:                                               ; preds = %49, %36
  %38 = load i32, ptr %5, align 4, !tbaa !9
  %39 = icmp slt i32 %38, 64
  br i1 %39, label %41, label %40

40:                                               ; preds = %37
  call void @llvm.lifetime.end.p0(ptr %5) #6
  br label %52

41:                                               ; preds = %37
  %42 = load i32, ptr %5, align 4, !tbaa !9
  %43 = sext i32 %42 to i64
  %44 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %43
  %45 = load i32, ptr %44, align 4, !tbaa !9
  %46 = sext i32 %45 to i64
  %47 = load i64, ptr %4, align 8, !tbaa !12
  %48 = add nsw i64 %47, %46
  store i64 %48, ptr %4, align 8, !tbaa !12
  br label %49

49:                                               ; preds = %41
  %50 = load i32, ptr %5, align 4, !tbaa !9
  %51 = add nsw i32 %50, 1
  store i32 %51, ptr %5, align 4, !tbaa !9
  br label %37, !llvm.loop !14

52:                                               ; preds = %40
  call void @llvm.lifetime.start.p0(ptr %6) #6
  %53 = call i32 @inner(ptr noundef %6)
  %54 = load i64, ptr %4, align 8, !tbaa !12
  %55 = call i64 @callee()
  %56 = load ptr, ptr %6, align 8, !tbaa !15
  %57 = icmp ne ptr %56, null
  %58 = zext i1 %57 to i32
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %54, i64 noundef %55, i32 noundef %58)
  call void @llvm.lifetime.end.p0(ptr %6) #6
  call void @llvm.lifetime.end.p0(ptr %4) #6
  call void @llvm.lifetime.end.p0(ptr %2) #6
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @llvm.prefetch.p0(ptr readonly captures(none), i32 immarg range(i32 0, 2), i32 immarg range(i32 0, 4), i32 immarg range(i32 0, 2)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @inner(ptr noundef %0) #3 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !17
  %3 = call ptr @llvm.frameaddress.p0(i32 0)
  %4 = load ptr, ptr %2, align 8, !tbaa !17
  store ptr %3, ptr %4, align 8, !tbaa !15
  ret i32 1
}

declare i32 @printf(ptr noundef, ...) #4

; Function Attrs: noinline nounwind uwtable
define internal i64 @callee() #3 {
  %1 = alloca ptr, align 8
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #6
  %5 = call ptr @frame0()
  store ptr %5, ptr %1, align 8, !tbaa !15
  call void @llvm.lifetime.start.p0(ptr %2) #6
  %6 = call ptr @llvm.frameaddress.p0(i32 0)
  store ptr %6, ptr %2, align 8, !tbaa !15
  call void @llvm.lifetime.start.p0(ptr %3) #6
  %7 = call ptr @frame1()
  store ptr %7, ptr %3, align 8, !tbaa !15
  call void @llvm.lifetime.start.p0(ptr %4) #6
  %8 = call ptr @ret0()
  store ptr %8, ptr %4, align 8, !tbaa !15
  %9 = load ptr, ptr %1, align 8, !tbaa !15
  %10 = load ptr, ptr %2, align 8, !tbaa !15
  %11 = icmp ult ptr %9, %10
  %12 = zext i1 %11 to i32
  %13 = mul nsw i32 %12, 1
  %14 = load ptr, ptr %3, align 8, !tbaa !15
  %15 = load ptr, ptr %2, align 8, !tbaa !15
  %16 = icmp eq ptr %14, %15
  %17 = zext i1 %16 to i32
  %18 = mul nsw i32 %17, 2
  %19 = add nsw i32 %13, %18
  %20 = load ptr, ptr %4, align 8, !tbaa !15
  %21 = icmp ne ptr %20, null
  %22 = zext i1 %21 to i32
  %23 = mul nsw i32 %22, 4
  %24 = add nsw i32 %19, %23
  %25 = sext i32 %24 to i64
  call void @llvm.lifetime.end.p0(ptr %4) #6
  call void @llvm.lifetime.end.p0(ptr %3) #6
  call void @llvm.lifetime.end.p0(ptr %2) #6
  call void @llvm.lifetime.end.p0(ptr %1) #6
  ret i64 %25
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.frameaddress.p0(i32 immarg) #5

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame0() #3 {
  %1 = call ptr @llvm.frameaddress.p0(i32 0)
  ret ptr %1
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame1() #3 {
  %1 = call ptr @llvm.frameaddress.p0(i32 1)
  ret ptr %1
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @ret0() #3 {
  %1 = call ptr @llvm.returnaddress.p0(i32 0)
  ret ptr %1
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.returnaddress.p0(i32 immarg) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #3 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(none) }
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
!9 = !{!6, !6, i64 0}
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.mustprogress"}
!12 = !{!13, !13, i64 0}
!13 = !{!"long", !7, i64 0}
!14 = distinct !{!14, !11}
!15 = !{!16, !16, i64 0}
!16 = !{!"any pointer", !7, i64 0}
!17 = !{!18, !18, i64 0}
!18 = !{!"any p2 pointer", !16, i64 0}
