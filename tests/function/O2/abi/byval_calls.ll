; @source: tests/function/src/abi/byval_calls.c
; @llc: -O2
; @driver: tests/function/src/abi/byval_calls.driver.c
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/byval_calls.c'
source_filename = "tests/function/src/abi/byval_calls.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.big = type { i64, i64, i64, i32 }
%struct.mid = type { [5 x i32] }
%struct.pair = type { i64, i64 }

@__const.call_many.g = private unnamed_addr constant { i64, i64, i64, i32, [4 x i8] } { i64 1, i64 2, i64 3, i32 4, [4 x i8] zeroinitializer }, align 8

; Function Attrs: nounwind uwtable
define dso_local i64 @call_big(i64 noundef %0) local_unnamed_addr #0 {
  %2 = alloca %struct.big, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #4
  store i64 %0, ptr %2, align 8, !tbaa !9
  %3 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %4 = add nsw i64 %0, 1
  store i64 %4, ptr %3, align 8, !tbaa !12
  %5 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %6 = add nsw i64 %0, 2
  store i64 %6, ptr %5, align 8, !tbaa !13
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 24
  store i32 3, ptr %7, align 8, !tbaa !14
  %8 = getelementptr inbounds nuw i8, ptr %2, i64 28
  store i32 0, ptr %8, align 4
  %9 = tail call i64 @take_big(ptr noundef nonnull byval(%struct.big) align 8 %2) #4
  store i64 100, ptr %2, align 8, !tbaa !9
  %10 = tail call i64 @take_big(ptr noundef nonnull byval(%struct.big) align 8 %2) #4
  %11 = add nsw i64 %10, %9
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #4
  ret i64 %11
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare i64 @take_big(ptr noundef byval(%struct.big) align 8) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i64 @call_mid(i32 noundef %0) local_unnamed_addr #0 {
  %2 = alloca %struct.mid, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #4
  store i32 0, ptr %2, align 8, !tbaa !15
  %3 = getelementptr inbounds nuw i8, ptr %2, i64 4
  store i32 %0, ptr %3, align 4, !tbaa !15
  %4 = shl i32 %0, 1
  %5 = getelementptr inbounds nuw i8, ptr %2, i64 8
  store i32 %4, ptr %5, align 8, !tbaa !15
  %6 = mul i32 %0, 3
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 12
  store i32 %6, ptr %7, align 4, !tbaa !15
  %8 = shl i32 %0, 2
  %9 = getelementptr inbounds nuw i8, ptr %2, i64 16
  store i32 %8, ptr %9, align 8, !tbaa !15
  %10 = tail call i64 @take_mid(i32 noundef 2, ptr noundef nonnull byval(%struct.mid) align 8 %2, i64 noundef 9) #4
  %11 = tail call i64 @take_mid(i32 noundef 4, ptr noundef nonnull byval(%struct.mid) align 8 %2, i64 noundef -1) #4
  %12 = add nsw i64 %11, %10
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #4
  ret i64 %12
}

declare i64 @take_mid(i32 noundef, ptr noundef byval(%struct.mid) align 8, i64 noundef) local_unnamed_addr #2

; Function Attrs: nounwind uwtable
define dso_local i64 @call_pair(i64 noundef %0) local_unnamed_addr #0 {
  %2 = sub nsw i64 0, %0
  %3 = tail call i64 @take_pair(i64 %0, i64 %2, i64 7, i64 8) #4
  %4 = mul nsw i64 %3, 10
  %5 = tail call i64 @take_pair(i64 7, i64 8, i64 %0, i64 %2) #4
  %6 = add nsw i64 %4, %5
  ret i64 %6
}

declare i64 @take_pair(i64, i64, i64, i64) local_unnamed_addr #2

; Function Attrs: nounwind uwtable
define dso_local i64 @call_many(i64 noundef %0) local_unnamed_addr #0 {
  %2 = alloca %struct.pair, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #4
  store i64 %0, ptr %2, align 8, !tbaa !16
  %3 = getelementptr inbounds nuw i8, ptr %2, i64 8
  store i64 2, ptr %3, align 8, !tbaa !18
  %4 = tail call i64 @take_many(i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, ptr noundef nonnull byval(%struct.pair) align 8 %2, ptr noundef nonnull byval(%struct.big) align 8 @__const.call_many.g) #4
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #4
  ret i64 %4
}

declare i64 @take_many(i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, ptr noundef byval(%struct.pair) align 8, ptr noundef byval(%struct.big) align 8) local_unnamed_addr #2

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define dso_local i64 @recv_big(ptr nofree noundef readonly byval(%struct.big) align 8 captures(none) %0) local_unnamed_addr #3 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %3 = load i64, ptr %2, align 8, !tbaa !12
  %4 = load i64, ptr %0, align 8, !tbaa !9
  %5 = mul nsw i64 %4, 1000
  %6 = mul i64 %3, 100
  %7 = add i64 %6, 100
  %8 = add nsw i64 %5, %7
  %9 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %10 = load i64, ptr %9, align 8, !tbaa !13
  %11 = mul nsw i64 %10, 10
  %12 = add nsw i64 %8, %11
  %13 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %14 = load i32, ptr %13, align 8, !tbaa !14
  %15 = sext i32 %14 to i64
  %16 = add nsw i64 %12, %15
  ret i64 %16
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define dso_local i64 @recv_after_regs(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, ptr nofree noundef readonly byval(%struct.pair) align 8 captures(none) %6, ptr nofree noundef readonly byval(%struct.big) align 8 captures(none) %7) local_unnamed_addr #3 {
  %9 = add nsw i64 %1, %0
  %10 = add nsw i64 %9, %2
  %11 = add nsw i64 %10, %3
  %12 = add nsw i64 %11, %4
  %13 = add nsw i64 %12, %5
  %14 = load i64, ptr %6, align 8, !tbaa !16
  %15 = mul nsw i64 %14, 3
  %16 = add nsw i64 %13, %15
  %17 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %18 = load i64, ptr %17, align 8, !tbaa !18
  %19 = mul nsw i64 %18, 5
  %20 = add nsw i64 %16, %19
  %21 = load i64, ptr %7, align 8, !tbaa !9
  %22 = mul nsw i64 %21, 7
  %23 = add nsw i64 %20, %22
  %24 = getelementptr inbounds nuw i8, ptr %7, i64 24
  %25 = load i32, ptr %24, align 8, !tbaa !14
  %26 = mul nsw i32 %25, 11
  %27 = sext i32 %26 to i64
  %28 = add nsw i64 %23, %27
  ret i64 %28
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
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
!9 = !{!10, !11, i64 0}
!10 = !{!"big", !11, i64 0, !11, i64 8, !11, i64 16, !6, i64 24}
!11 = !{!"long", !7, i64 0}
!12 = !{!10, !11, i64 8}
!13 = !{!10, !11, i64 16}
!14 = !{!10, !6, i64 24}
!15 = !{!6, !6, i64 0}
!16 = !{!17, !11, i64 0}
!17 = !{!"pair", !11, i64 0, !11, i64 8}
!18 = !{!17, !11, i64 8}
