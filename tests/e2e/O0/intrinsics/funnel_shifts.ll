; @source: tests/e2e/src/intrinsics/funnel_shifts.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/funnel_shifts.c'
source_filename = "tests/e2e/src/intrinsics/funnel_shifts.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [44 x i8] c"%02x %02x %04x %04x %08x %016llx %02x %04x\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  store i32 0, ptr %2, align 4
  br label %3

3:                                                ; preds = %33, %0
  %4 = load i32, ptr %2, align 4
  %5 = icmp slt i32 %4, 70
  br i1 %5, label %6, label %36

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4
  %8 = trunc i32 %7 to i8
  %9 = call zeroext i8 @f8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %8)
  %10 = zext i8 %9 to i32
  %11 = load i32, ptr %2, align 4
  %12 = trunc i32 %11 to i8
  %13 = call zeroext i8 @r8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %12)
  %14 = zext i8 %13 to i32
  %15 = load i32, ptr %2, align 4
  %16 = trunc i32 %15 to i16
  %17 = call zeroext i16 @f16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %16)
  %18 = zext i16 %17 to i32
  %19 = load i32, ptr %2, align 4
  %20 = trunc i32 %19 to i16
  %21 = call zeroext i16 @r16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %20)
  %22 = zext i16 %21 to i32
  %23 = load i32, ptr %2, align 4
  %24 = call i32 @f32(i32 noundef 305419896, i32 noundef -1698898192, i32 noundef %23)
  %25 = load i32, ptr %2, align 4
  %26 = sext i32 %25 to i64
  %27 = call i64 @r64(i64 noundef 81985529216486895, i64 noundef -81985529216486896, i64 noundef %26)
  %28 = call zeroext i8 @f8(i8 noundef zeroext -127, i8 noundef zeroext 126, i8 noundef zeroext 3)
  %29 = zext i8 %28 to i32
  %30 = call zeroext i16 @r16(i16 noundef zeroext -32767, i16 noundef zeroext 32766, i16 noundef zeroext 5)
  %31 = zext i16 %30 to i32
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10, i32 noundef %14, i32 noundef %18, i32 noundef %22, i32 noundef %24, i64 noundef %27, i32 noundef %29, i32 noundef %31)
  br label %33

33:                                               ; preds = %6
  %34 = load i32, ptr %2, align 4
  %35 = add nsw i32 %34, 3
  store i32 %35, ptr %2, align 4
  br label %3, !llvm.loop !5

36:                                               ; preds = %3
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal zeroext i8 @f8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1
  store i8 %1, ptr %5, align 1
  store i8 %2, ptr %6, align 1
  %7 = load i8, ptr %4, align 1
  %8 = load i8, ptr %5, align 1
  %9 = load i8, ptr %6, align 1
  %10 = call i8 @llvm.fshl.i8(i8 %7, i8 %8, i8 %9)
  ret i8 %10
}

; Function Attrs: noinline nounwind uwtable
define internal zeroext i8 @r8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1
  store i8 %1, ptr %5, align 1
  store i8 %2, ptr %6, align 1
  %7 = load i8, ptr %4, align 1
  %8 = load i8, ptr %5, align 1
  %9 = load i8, ptr %6, align 1
  %10 = call i8 @llvm.fshr.i8(i8 %7, i8 %8, i8 %9)
  ret i8 %10
}

; Function Attrs: noinline nounwind uwtable
define internal zeroext i16 @f16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2
  store i16 %1, ptr %5, align 2
  store i16 %2, ptr %6, align 2
  %7 = load i16, ptr %4, align 2
  %8 = load i16, ptr %5, align 2
  %9 = load i16, ptr %6, align 2
  %10 = call i16 @llvm.fshl.i16(i16 %7, i16 %8, i16 %9)
  ret i16 %10
}

; Function Attrs: noinline nounwind uwtable
define internal zeroext i16 @r16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2
  store i16 %1, ptr %5, align 2
  store i16 %2, ptr %6, align 2
  %7 = load i16, ptr %4, align 2
  %8 = load i16, ptr %5, align 2
  %9 = load i16, ptr %6, align 2
  %10 = call i16 @llvm.fshr.i16(i16 %7, i16 %8, i16 %9)
  ret i16 %10
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f32(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
  store i32 %1, ptr %5, align 4
  store i32 %2, ptr %6, align 4
  %7 = load i32, ptr %4, align 4
  %8 = load i32, ptr %5, align 4
  %9 = load i32, ptr %6, align 4
  %10 = call i32 @llvm.fshl.i32(i32 %7, i32 %8, i32 %9)
  ret i32 %10
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @r64(i64 noundef %0, i64 noundef %1, i64 noundef %2) #0 {
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  store i64 %0, ptr %4, align 8
  store i64 %1, ptr %5, align 8
  store i64 %2, ptr %6, align 8
  %7 = load i64, ptr %4, align 8
  %8 = load i64, ptr %5, align 8
  %9 = load i64, ptr %6, align 8
  %10 = call i64 @llvm.fshr.i64(i64 %7, i64 %8, i64 %9)
  ret i64 %10
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshl.i8(i8, i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshr.i8(i8, i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshl.i16(i16, i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshr.i16(i16, i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
