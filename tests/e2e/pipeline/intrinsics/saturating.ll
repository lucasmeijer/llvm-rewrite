; @source: tests/e2e/src/intrinsics/saturating.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4
  store i32 0, ptr %2, align 4, !tbaa !9
  br label %5

5:                                                ; preds = %116, %0
  %6 = load i32, ptr %2, align 4, !tbaa !9
  %7 = icmp slt i32 %6, 7
  br i1 %7, label %9, label %8

8:                                                ; preds = %5
  store i32 2, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %2) #4
  br label %119

9:                                                ; preds = %5
  call void @llvm.lifetime.start.p0(ptr %4) #4
  store i32 0, ptr %4, align 4, !tbaa !9
  br label %10

10:                                               ; preds = %112, %9
  %11 = load i32, ptr %4, align 4, !tbaa !9
  %12 = icmp slt i32 %11, 7
  br i1 %12, label %14, label %13

13:                                               ; preds = %10
  store i32 5, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #4
  br label %115

14:                                               ; preds = %10
  %15 = load i32, ptr %2, align 4, !tbaa !9
  %16 = sext i32 %15 to i64
  %17 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %16
  %18 = load i8, ptr %17, align 1, !tbaa !10
  %19 = load i32, ptr %4, align 4, !tbaa !9
  %20 = sext i32 %19 to i64
  %21 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %20
  %22 = load i8, ptr %21, align 1, !tbaa !10
  %23 = call i8 @llvm.sadd.sat.i8(i8 %18, i8 %22)
  %24 = sext i8 %23 to i32
  %25 = load i32, ptr %2, align 4, !tbaa !9
  %26 = sext i32 %25 to i64
  %27 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %26
  %28 = load i8, ptr %27, align 1, !tbaa !10
  %29 = load i32, ptr %4, align 4, !tbaa !9
  %30 = sext i32 %29 to i64
  %31 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %30
  %32 = load i8, ptr %31, align 1, !tbaa !10
  %33 = call i8 @llvm.ssub.sat.i8(i8 %28, i8 %32)
  %34 = sext i8 %33 to i32
  %35 = load i32, ptr %2, align 4, !tbaa !9
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %36
  %38 = load i8, ptr %37, align 1, !tbaa !10
  %39 = load i32, ptr %4, align 4, !tbaa !9
  %40 = sext i32 %39 to i64
  %41 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %40
  %42 = load i8, ptr %41, align 1, !tbaa !10
  %43 = call i8 @llvm.uadd.sat.i8(i8 %38, i8 %42)
  %44 = zext i8 %43 to i32
  %45 = load i32, ptr %2, align 4, !tbaa !9
  %46 = sext i32 %45 to i64
  %47 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %46
  %48 = load i8, ptr %47, align 1, !tbaa !10
  %49 = load i32, ptr %4, align 4, !tbaa !9
  %50 = sext i32 %49 to i64
  %51 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %50
  %52 = load i8, ptr %51, align 1, !tbaa !10
  %53 = call i8 @llvm.usub.sat.i8(i8 %48, i8 %52)
  %54 = zext i8 %53 to i32
  %55 = load i32, ptr %2, align 4, !tbaa !9
  %56 = sext i32 %55 to i64
  %57 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %56
  %58 = load i32, ptr %57, align 4, !tbaa !9
  %59 = load i32, ptr %4, align 4, !tbaa !9
  %60 = sext i32 %59 to i64
  %61 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %60
  %62 = load i32, ptr %61, align 4, !tbaa !9
  %63 = call i32 @llvm.sadd.sat.i32(i32 %58, i32 %62)
  %64 = load i32, ptr %2, align 4, !tbaa !9
  %65 = sext i32 %64 to i64
  %66 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %65
  %67 = load i32, ptr %66, align 4, !tbaa !9
  %68 = load i32, ptr %4, align 4, !tbaa !9
  %69 = sext i32 %68 to i64
  %70 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %69
  %71 = load i32, ptr %70, align 4, !tbaa !9
  %72 = call i32 @llvm.ssub.sat.i32(i32 %67, i32 %71)
  %73 = load i32, ptr %2, align 4, !tbaa !9
  %74 = sext i32 %73 to i64
  %75 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %74
  %76 = load i64, ptr %75, align 8, !tbaa !11
  %77 = load i32, ptr %4, align 4, !tbaa !9
  %78 = sext i32 %77 to i64
  %79 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %78
  %80 = load i64, ptr %79, align 8, !tbaa !11
  %81 = call i64 @llvm.uadd.sat.i64(i64 %76, i64 %80)
  %82 = load i32, ptr %2, align 4, !tbaa !9
  %83 = sext i32 %82 to i64
  %84 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %83
  %85 = load i64, ptr %84, align 8, !tbaa !11
  %86 = load i32, ptr %4, align 4, !tbaa !9
  %87 = sext i32 %86 to i64
  %88 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %87
  %89 = load i64, ptr %88, align 8, !tbaa !11
  %90 = call i64 @llvm.usub.sat.i64(i64 %85, i64 %89)
  %91 = load i32, ptr %2, align 4, !tbaa !9
  %92 = sext i32 %91 to i64
  %93 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %92
  %94 = load i16, ptr %93, align 2, !tbaa !13
  %95 = load i32, ptr %4, align 4, !tbaa !9
  %96 = sext i32 %95 to i64
  %97 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %96
  %98 = load i16, ptr %97, align 2, !tbaa !13
  %99 = call i16 @llvm.sadd.sat.i16(i16 %94, i16 %98)
  %100 = sext i16 %99 to i32
  %101 = load i32, ptr %2, align 4, !tbaa !9
  %102 = sext i32 %101 to i64
  %103 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %102
  %104 = load i16, ptr %103, align 2, !tbaa !13
  %105 = load i32, ptr %4, align 4, !tbaa !9
  %106 = sext i32 %105 to i64
  %107 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %106
  %108 = load i16, ptr %107, align 2, !tbaa !13
  %109 = call i16 @llvm.ssub.sat.i16(i16 %104, i16 %108)
  %110 = sext i16 %109 to i32
  %111 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %24, i32 noundef %34, i32 noundef %44, i32 noundef %54, i32 noundef %63, i32 noundef %72, i64 noundef %81, i64 noundef %90, i32 noundef %100, i32 noundef %110)
  br label %112

112:                                              ; preds = %14
  %113 = load i32, ptr %4, align 4, !tbaa !9
  %114 = add nsw i32 %113, 1
  store i32 %114, ptr %4, align 4, !tbaa !9
  br label %10, !llvm.loop !15

115:                                              ; preds = %13
  br label %116

116:                                              ; preds = %115
  %117 = load i32, ptr %2, align 4, !tbaa !9
  %118 = add nsw i32 %117, 1
  store i32 %118, ptr %2, align 4, !tbaa !9
  br label %5, !llvm.loop !17

119:                                              ; preds = %8
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.sadd.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ssub.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.uadd.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.usub.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.sadd.sat.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.sadd.sat.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ssub.sat.i16(i16, i16) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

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
!10 = !{!7, !7, i64 0}
!11 = !{!12, !12, i64 0}
!12 = !{!"long long", !7, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"short", !7, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16}
