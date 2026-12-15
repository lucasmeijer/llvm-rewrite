; @source: tests/e2e/src/intrinsics/funnel_shifts.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/funnel_shifts.c'
source_filename = "tests/e2e/src/intrinsics/funnel_shifts.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [44 x i8] c"%02x %02x %04x %04x %08x %016llx %02x %04x\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4
  store i32 0, ptr %2, align 4, !tbaa !9
  br label %3

3:                                                ; preds = %34, %0
  %4 = load i32, ptr %2, align 4, !tbaa !9
  %5 = icmp slt i32 %4, 70
  br i1 %5, label %7, label %6

6:                                                ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #4
  br label %37

7:                                                ; preds = %3
  %8 = load i32, ptr %2, align 4, !tbaa !9
  %9 = trunc i32 %8 to i8
  %10 = call zeroext i8 @f8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %9)
  %11 = zext i8 %10 to i32
  %12 = load i32, ptr %2, align 4, !tbaa !9
  %13 = trunc i32 %12 to i8
  %14 = call zeroext i8 @r8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %13)
  %15 = zext i8 %14 to i32
  %16 = load i32, ptr %2, align 4, !tbaa !9
  %17 = trunc i32 %16 to i16
  %18 = call zeroext i16 @f16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %17)
  %19 = zext i16 %18 to i32
  %20 = load i32, ptr %2, align 4, !tbaa !9
  %21 = trunc i32 %20 to i16
  %22 = call zeroext i16 @r16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %21)
  %23 = zext i16 %22 to i32
  %24 = load i32, ptr %2, align 4, !tbaa !9
  %25 = call i32 @f32(i32 noundef 305419896, i32 noundef -1698898192, i32 noundef %24)
  %26 = load i32, ptr %2, align 4, !tbaa !9
  %27 = sext i32 %26 to i64
  %28 = call i64 @r64(i64 noundef 81985529216486895, i64 noundef -81985529216486896, i64 noundef %27)
  %29 = call zeroext i8 @f8(i8 noundef zeroext -127, i8 noundef zeroext 126, i8 noundef zeroext 3)
  %30 = zext i8 %29 to i32
  %31 = call zeroext i16 @r16(i16 noundef zeroext -32767, i16 noundef zeroext 32766, i16 noundef zeroext 5)
  %32 = zext i16 %31 to i32
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %11, i32 noundef %15, i32 noundef %19, i32 noundef %23, i32 noundef %25, i64 noundef %28, i32 noundef %30, i32 noundef %32)
  br label %34

34:                                               ; preds = %7
  %35 = load i32, ptr %2, align 4, !tbaa !9
  %36 = add nsw i32 %35, 3
  store i32 %36, ptr %2, align 4, !tbaa !9
  br label %3, !llvm.loop !10

37:                                               ; preds = %6
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal zeroext i8 @f8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1, !tbaa !12
  store i8 %1, ptr %5, align 1, !tbaa !12
  store i8 %2, ptr %6, align 1, !tbaa !12
  %7 = load i8, ptr %4, align 1, !tbaa !12
  %8 = load i8, ptr %5, align 1, !tbaa !12
  %9 = load i8, ptr %6, align 1, !tbaa !12
  %10 = call i8 @llvm.fshl.i8(i8 %7, i8 %8, i8 %9)
  ret i8 %10
}

; Function Attrs: nounwind uwtable
define internal zeroext i8 @r8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1, !tbaa !12
  store i8 %1, ptr %5, align 1, !tbaa !12
  store i8 %2, ptr %6, align 1, !tbaa !12
  %7 = load i8, ptr %4, align 1, !tbaa !12
  %8 = load i8, ptr %5, align 1, !tbaa !12
  %9 = load i8, ptr %6, align 1, !tbaa !12
  %10 = call i8 @llvm.fshr.i8(i8 %7, i8 %8, i8 %9)
  ret i8 %10
}

; Function Attrs: nounwind uwtable
define internal zeroext i16 @f16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2, !tbaa !13
  store i16 %1, ptr %5, align 2, !tbaa !13
  store i16 %2, ptr %6, align 2, !tbaa !13
  %7 = load i16, ptr %4, align 2, !tbaa !13
  %8 = load i16, ptr %5, align 2, !tbaa !13
  %9 = load i16, ptr %6, align 2, !tbaa !13
  %10 = call i16 @llvm.fshl.i16(i16 %7, i16 %8, i16 %9)
  ret i16 %10
}

; Function Attrs: nounwind uwtable
define internal zeroext i16 @r16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2, !tbaa !13
  store i16 %1, ptr %5, align 2, !tbaa !13
  store i16 %2, ptr %6, align 2, !tbaa !13
  %7 = load i16, ptr %4, align 2, !tbaa !13
  %8 = load i16, ptr %5, align 2, !tbaa !13
  %9 = load i16, ptr %6, align 2, !tbaa !13
  %10 = call i16 @llvm.fshr.i16(i16 %7, i16 %8, i16 %9)
  ret i16 %10
}

; Function Attrs: nounwind uwtable
define internal i32 @f32(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !9
  store i32 %1, ptr %5, align 4, !tbaa !9
  store i32 %2, ptr %6, align 4, !tbaa !9
  %7 = load i32, ptr %4, align 4, !tbaa !9
  %8 = load i32, ptr %5, align 4, !tbaa !9
  %9 = load i32, ptr %6, align 4, !tbaa !9
  %10 = call i32 @llvm.fshl.i32(i32 %7, i32 %8, i32 %9)
  ret i32 %10
}

; Function Attrs: nounwind uwtable
define internal i64 @r64(i64 noundef %0, i64 noundef %1, i64 noundef %2) #0 {
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  store i64 %0, ptr %4, align 8, !tbaa !15
  store i64 %1, ptr %5, align 8, !tbaa !15
  store i64 %2, ptr %6, align 8, !tbaa !15
  %7 = load i64, ptr %4, align 8, !tbaa !15
  %8 = load i64, ptr %5, align 8, !tbaa !15
  %9 = load i64, ptr %6, align 8, !tbaa !15
  %10 = call i64 @llvm.fshr.i64(i64 %7, i64 %8, i64 %9)
  ret i64 %10
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshl.i8(i8, i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshr.i8(i8, i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshl.i16(i16, i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshr.i16(i16, i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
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
!9 = !{!6, !6, i64 0}
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.mustprogress"}
!12 = !{!7, !7, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"short", !7, i64 0}
!15 = !{!16, !16, i64 0}
!16 = !{!"long long", !7, i64 0}
