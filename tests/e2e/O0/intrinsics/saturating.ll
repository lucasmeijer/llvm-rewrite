; @source: tests/e2e/src/intrinsics/saturating.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/saturating.c'
source_filename = "tests/e2e/src/intrinsics/saturating.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [35 x i8] c"%d %d %u %u %d %d %llu %llu %d %d\0A\00", align 1
@s8 = internal global [7 x i8] c"\00\01\FF\7F\80d\9C", align 1
@u8 = internal global [7 x i8] c"\00\01\FF\80\C87\03", align 1
@s32 = internal global [7 x i32] [i32 0, i32 1, i32 -1, i32 2147483647, i32 -2147483648, i32 2000000000, i32 -2000000000], align 16
@u64 = internal global [7 x i64] [i64 0, i64 1, i64 -1, i64 -9223372036854775808, i64 12345678901234, i64 5, i64 3], align 16
@s16 = internal global [7 x i16] [i16 0, i16 1, i16 -1, i16 32767, i16 -32768, i16 30000, i16 -30000], align 2

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  store i32 0, ptr %2, align 4
  br label %4

4:                                                ; preds = %113, %0
  %5 = load i32, ptr %2, align 4
  %6 = icmp slt i32 %5, 7
  br i1 %6, label %7, label %116

7:                                                ; preds = %4
  store i32 0, ptr %3, align 4
  br label %8

8:                                                ; preds = %109, %7
  %9 = load i32, ptr %3, align 4
  %10 = icmp slt i32 %9, 7
  br i1 %10, label %11, label %112

11:                                               ; preds = %8
  %12 = load i32, ptr %2, align 4
  %13 = sext i32 %12 to i64
  %14 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %13
  %15 = load i8, ptr %14, align 1
  %16 = load i32, ptr %3, align 4
  %17 = sext i32 %16 to i64
  %18 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %17
  %19 = load i8, ptr %18, align 1
  %20 = call i8 @llvm.sadd.sat.i8(i8 %15, i8 %19)
  %21 = sext i8 %20 to i32
  %22 = load i32, ptr %2, align 4
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %23
  %25 = load i8, ptr %24, align 1
  %26 = load i32, ptr %3, align 4
  %27 = sext i32 %26 to i64
  %28 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %27
  %29 = load i8, ptr %28, align 1
  %30 = call i8 @llvm.ssub.sat.i8(i8 %25, i8 %29)
  %31 = sext i8 %30 to i32
  %32 = load i32, ptr %2, align 4
  %33 = sext i32 %32 to i64
  %34 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %33
  %35 = load i8, ptr %34, align 1
  %36 = load i32, ptr %3, align 4
  %37 = sext i32 %36 to i64
  %38 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %37
  %39 = load i8, ptr %38, align 1
  %40 = call i8 @llvm.uadd.sat.i8(i8 %35, i8 %39)
  %41 = zext i8 %40 to i32
  %42 = load i32, ptr %2, align 4
  %43 = sext i32 %42 to i64
  %44 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %43
  %45 = load i8, ptr %44, align 1
  %46 = load i32, ptr %3, align 4
  %47 = sext i32 %46 to i64
  %48 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %47
  %49 = load i8, ptr %48, align 1
  %50 = call i8 @llvm.usub.sat.i8(i8 %45, i8 %49)
  %51 = zext i8 %50 to i32
  %52 = load i32, ptr %2, align 4
  %53 = sext i32 %52 to i64
  %54 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %53
  %55 = load i32, ptr %54, align 4
  %56 = load i32, ptr %3, align 4
  %57 = sext i32 %56 to i64
  %58 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %57
  %59 = load i32, ptr %58, align 4
  %60 = call i32 @llvm.sadd.sat.i32(i32 %55, i32 %59)
  %61 = load i32, ptr %2, align 4
  %62 = sext i32 %61 to i64
  %63 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %62
  %64 = load i32, ptr %63, align 4
  %65 = load i32, ptr %3, align 4
  %66 = sext i32 %65 to i64
  %67 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %66
  %68 = load i32, ptr %67, align 4
  %69 = call i32 @llvm.ssub.sat.i32(i32 %64, i32 %68)
  %70 = load i32, ptr %2, align 4
  %71 = sext i32 %70 to i64
  %72 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %71
  %73 = load i64, ptr %72, align 8
  %74 = load i32, ptr %3, align 4
  %75 = sext i32 %74 to i64
  %76 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %75
  %77 = load i64, ptr %76, align 8
  %78 = call i64 @llvm.uadd.sat.i64(i64 %73, i64 %77)
  %79 = load i32, ptr %2, align 4
  %80 = sext i32 %79 to i64
  %81 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %80
  %82 = load i64, ptr %81, align 8
  %83 = load i32, ptr %3, align 4
  %84 = sext i32 %83 to i64
  %85 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %84
  %86 = load i64, ptr %85, align 8
  %87 = call i64 @llvm.usub.sat.i64(i64 %82, i64 %86)
  %88 = load i32, ptr %2, align 4
  %89 = sext i32 %88 to i64
  %90 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %89
  %91 = load i16, ptr %90, align 2
  %92 = load i32, ptr %3, align 4
  %93 = sext i32 %92 to i64
  %94 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %93
  %95 = load i16, ptr %94, align 2
  %96 = call i16 @llvm.sadd.sat.i16(i16 %91, i16 %95)
  %97 = sext i16 %96 to i32
  %98 = load i32, ptr %2, align 4
  %99 = sext i32 %98 to i64
  %100 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %99
  %101 = load i16, ptr %100, align 2
  %102 = load i32, ptr %3, align 4
  %103 = sext i32 %102 to i64
  %104 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %103
  %105 = load i16, ptr %104, align 2
  %106 = call i16 @llvm.ssub.sat.i16(i16 %101, i16 %105)
  %107 = sext i16 %106 to i32
  %108 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21, i32 noundef %31, i32 noundef %41, i32 noundef %51, i32 noundef %60, i32 noundef %69, i64 noundef %78, i64 noundef %87, i32 noundef %97, i32 noundef %107)
  br label %109

109:                                              ; preds = %11
  %110 = load i32, ptr %3, align 4
  %111 = add nsw i32 %110, 1
  store i32 %111, ptr %3, align 4
  br label %8, !llvm.loop !5

112:                                              ; preds = %8
  br label %113

113:                                              ; preds = %112
  %114 = load i32, ptr %2, align 4
  %115 = add nsw i32 %114, 1
  store i32 %115, ptr %2, align 4
  br label %4, !llvm.loop !7

116:                                              ; preds = %4
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.sadd.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ssub.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.uadd.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.usub.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.sadd.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.sadd.sat.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ssub.sat.i16(i16, i16) #2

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
!7 = distinct !{!7, !6}
