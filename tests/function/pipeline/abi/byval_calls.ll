; @source: tests/function/src/abi/byval_calls.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/byval_calls.driver.c
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/byval_calls.c'
source_filename = "tests/function/src/abi/byval_calls.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.pair = type { i64, i64 }
%struct.big = type { i64, i64, i64, i32 }
%struct.mid = type { [5 x i32] }

@__const.call_pair.q = private unnamed_addr constant %struct.pair { i64 7, i64 8 }, align 8
@__const.call_many.g = private unnamed_addr constant { i64, i64, i64, i32, [4 x i8] } { i64 1, i64 2, i64 3, i32 4, [4 x i8] zeroinitializer }, align 8

; Function Attrs: nounwind uwtable
define dso_local i64 @call_big(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.big, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #4
  %5 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0
  %6 = load i64, ptr %2, align 8, !tbaa !9
  store i64 %6, ptr %5, align 8, !tbaa !11
  %7 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 1
  %8 = load i64, ptr %2, align 8, !tbaa !9
  %9 = add nsw i64 %8, 1
  store i64 %9, ptr %7, align 8, !tbaa !13
  %10 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 2
  %11 = load i64, ptr %2, align 8, !tbaa !9
  %12 = add nsw i64 %11, 2
  store i64 %12, ptr %10, align 8, !tbaa !14
  %13 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 3
  store i32 3, ptr %13, align 8, !tbaa !15
  %14 = getelementptr i8, ptr %3, i64 28
  call void @llvm.memset.p0.i64(ptr align 4 %14, i8 0, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %4) #4
  %15 = call i64 @take_big(ptr noundef byval(%struct.big) align 8 %3)
  store i64 %15, ptr %4, align 8, !tbaa !9
  %16 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0
  store i64 100, ptr %16, align 8, !tbaa !11
  %17 = load i64, ptr %4, align 8, !tbaa !9
  %18 = call i64 @take_big(ptr noundef byval(%struct.big) align 8 %3)
  %19 = add nsw i64 %17, %18
  call void @llvm.lifetime.end.p0(ptr %4) #4
  call void @llvm.lifetime.end.p0(ptr %3) #4
  ret i64 %19
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

declare i64 @take_big(ptr noundef byval(%struct.big) align 8) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i64 @call_mid(i32 noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca %struct.mid, align 8
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %3) #4
  call void @llvm.lifetime.start.p0(ptr %4) #4
  store i32 0, ptr %4, align 4, !tbaa !16
  br label %5

5:                                                ; preds = %17, %1
  %6 = load i32, ptr %4, align 4, !tbaa !16
  %7 = icmp slt i32 %6, 5
  br i1 %7, label %9, label %8

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #4
  br label %20

9:                                                ; preds = %5
  %10 = load i32, ptr %2, align 4, !tbaa !16
  %11 = load i32, ptr %4, align 4, !tbaa !16
  %12 = mul nsw i32 %10, %11
  %13 = getelementptr inbounds nuw %struct.mid, ptr %3, i32 0, i32 0
  %14 = load i32, ptr %4, align 4, !tbaa !16
  %15 = sext i32 %14 to i64
  %16 = getelementptr inbounds [5 x i32], ptr %13, i64 0, i64 %15
  store i32 %12, ptr %16, align 4, !tbaa !16
  br label %17

17:                                               ; preds = %9
  %18 = load i32, ptr %4, align 4, !tbaa !16
  %19 = add nsw i32 %18, 1
  store i32 %19, ptr %4, align 4, !tbaa !16
  br label %5, !llvm.loop !17

20:                                               ; preds = %8
  %21 = call i64 @take_mid(i32 noundef 2, ptr noundef byval(%struct.mid) align 8 %3, i64 noundef 9)
  %22 = call i64 @take_mid(i32 noundef 4, ptr noundef byval(%struct.mid) align 8 %3, i64 noundef -1)
  %23 = add nsw i64 %21, %22
  call void @llvm.lifetime.end.p0(ptr %3) #4
  ret i64 %23
}

declare i64 @take_mid(i32 noundef, ptr noundef byval(%struct.mid) align 8, i64 noundef) #3

; Function Attrs: nounwind uwtable
define dso_local i64 @call_pair(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.pair, align 8
  %4 = alloca %struct.pair, align 8
  store i64 %0, ptr %2, align 8, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #4
  %5 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 0
  %6 = load i64, ptr %2, align 8, !tbaa !9
  store i64 %6, ptr %5, align 8, !tbaa !19
  %7 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 1
  %8 = load i64, ptr %2, align 8, !tbaa !9
  %9 = sub nsw i64 0, %8
  store i64 %9, ptr %7, align 8, !tbaa !21
  call void @llvm.lifetime.start.p0(ptr %4) #4
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.call_pair.q, i64 16, i1 false)
  %10 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0
  %11 = load i64, ptr %10, align 8
  %12 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0
  %15 = load i64, ptr %14, align 8
  %16 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1
  %17 = load i64, ptr %16, align 8
  %18 = call i64 @take_pair(i64 %11, i64 %13, i64 %15, i64 %17)
  %19 = mul nsw i64 %18, 10
  %20 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0
  %21 = load i64, ptr %20, align 8
  %22 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1
  %23 = load i64, ptr %22, align 8
  %24 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0
  %25 = load i64, ptr %24, align 8
  %26 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1
  %27 = load i64, ptr %26, align 8
  %28 = call i64 @take_pair(i64 %21, i64 %23, i64 %25, i64 %27)
  %29 = add nsw i64 %19, %28
  call void @llvm.lifetime.end.p0(ptr %4) #4
  call void @llvm.lifetime.end.p0(ptr %3) #4
  ret i64 %29
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i64 @take_pair(i64, i64, i64, i64) #3

; Function Attrs: nounwind uwtable
define dso_local i64 @call_many(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.pair, align 8
  %4 = alloca %struct.big, align 8
  store i64 %0, ptr %2, align 8, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #4
  %5 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 0
  %6 = load i64, ptr %2, align 8, !tbaa !9
  store i64 %6, ptr %5, align 8, !tbaa !19
  %7 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 1
  store i64 2, ptr %7, align 8, !tbaa !21
  call void @llvm.lifetime.start.p0(ptr %4) #4
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.call_many.g, i64 32, i1 false)
  %8 = call i64 @take_many(i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, ptr noundef byval(%struct.pair) align 8 %3, ptr noundef byval(%struct.big) align 8 %4)
  call void @llvm.lifetime.end.p0(ptr %4) #4
  call void @llvm.lifetime.end.p0(ptr %3) #4
  ret i64 %8
}

declare i64 @take_many(i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, ptr noundef byval(%struct.pair) align 8, ptr noundef byval(%struct.big) align 8) #3

; Function Attrs: nounwind uwtable
define dso_local i64 @recv_big(ptr noundef byval(%struct.big) align 8 %0) #0 {
  %2 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1
  %3 = load i64, ptr %2, align 8, !tbaa !13
  %4 = add nsw i64 %3, 1
  store i64 %4, ptr %2, align 8, !tbaa !13
  %5 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0
  %6 = load i64, ptr %5, align 8, !tbaa !11
  %7 = mul nsw i64 %6, 1000
  %8 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1
  %9 = load i64, ptr %8, align 8, !tbaa !13
  %10 = mul nsw i64 %9, 100
  %11 = add nsw i64 %7, %10
  %12 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 2
  %13 = load i64, ptr %12, align 8, !tbaa !14
  %14 = mul nsw i64 %13, 10
  %15 = add nsw i64 %11, %14
  %16 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 3
  %17 = load i32, ptr %16, align 8, !tbaa !15
  %18 = sext i32 %17 to i64
  %19 = add nsw i64 %15, %18
  ret i64 %19
}

; Function Attrs: nounwind uwtable
define dso_local i64 @recv_after_regs(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, ptr noundef byval(%struct.pair) align 8 %6, ptr noundef byval(%struct.big) align 8 %7) #0 {
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  store i64 %0, ptr %9, align 8, !tbaa !9
  store i64 %1, ptr %10, align 8, !tbaa !9
  store i64 %2, ptr %11, align 8, !tbaa !9
  store i64 %3, ptr %12, align 8, !tbaa !9
  store i64 %4, ptr %13, align 8, !tbaa !9
  store i64 %5, ptr %14, align 8, !tbaa !9
  %15 = load i64, ptr %9, align 8, !tbaa !9
  %16 = load i64, ptr %10, align 8, !tbaa !9
  %17 = add nsw i64 %15, %16
  %18 = load i64, ptr %11, align 8, !tbaa !9
  %19 = add nsw i64 %17, %18
  %20 = load i64, ptr %12, align 8, !tbaa !9
  %21 = add nsw i64 %19, %20
  %22 = load i64, ptr %13, align 8, !tbaa !9
  %23 = add nsw i64 %21, %22
  %24 = load i64, ptr %14, align 8, !tbaa !9
  %25 = add nsw i64 %23, %24
  %26 = getelementptr inbounds nuw %struct.pair, ptr %6, i32 0, i32 0
  %27 = load i64, ptr %26, align 8, !tbaa !19
  %28 = mul nsw i64 %27, 3
  %29 = add nsw i64 %25, %28
  %30 = getelementptr inbounds nuw %struct.pair, ptr %6, i32 0, i32 1
  %31 = load i64, ptr %30, align 8, !tbaa !21
  %32 = mul nsw i64 %31, 5
  %33 = add nsw i64 %29, %32
  %34 = getelementptr inbounds nuw %struct.big, ptr %7, i32 0, i32 0
  %35 = load i64, ptr %34, align 8, !tbaa !11
  %36 = mul nsw i64 %35, 7
  %37 = add nsw i64 %33, %36
  %38 = getelementptr inbounds nuw %struct.big, ptr %7, i32 0, i32 3
  %39 = load i32, ptr %38, align 8, !tbaa !15
  %40 = mul nsw i32 %39, 11
  %41 = sext i32 %40 to i64
  %42 = add nsw i64 %37, %41
  ret i64 %42
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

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
!11 = !{!12, !10, i64 0}
!12 = !{!"big", !10, i64 0, !10, i64 8, !10, i64 16, !6, i64 24}
!13 = !{!12, !10, i64 8}
!14 = !{!12, !10, i64 16}
!15 = !{!12, !6, i64 24}
!16 = !{!6, !6, i64 0}
!17 = distinct !{!17, !18}
!18 = !{!"llvm.loop.mustprogress"}
!19 = !{!20, !10, i64 0}
!20 = !{!"pair", !10, i64 0, !10, i64 8}
!21 = !{!20, !10, i64 8}
