; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/richards_benchmark.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/richards_benchmark.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/richards_benchmark.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.task = type { ptr, i32, i32, ptr, i32, ptr, i64, i64 }
%struct.packet = type { ptr, i32, i32, i32, [4 x i8] }

@alphabet = dso_local global [28 x i8] c"0ABCDEFGHIJKLMNOPQRSTUVWXYZ\00", align 16, !dbg !0
@tasktab = dso_local global [11 x ptr] zeroinitializer, align 16, !dbg !34
@tasklist = dso_local global ptr null, align 8, !dbg !39
@qpktcount = dso_local global i32 0, align 4, !dbg !41
@holdcount = dso_local global i32 0, align 4, !dbg !43
@tracing = dso_local global i32 1, align 4, !dbg !45
@layout = dso_local global i32 0, align 4, !dbg !47
@.str = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !49
@.str.1 = private unnamed_addr constant [3 x i8] c"%c\00", align 1, !dbg !54
@tcb = dso_local global ptr null, align 8, !dbg !98
@taskid = dso_local global i64 0, align 8, !dbg !100
@v1 = dso_local global i64 0, align 8, !dbg !102
@v2 = dso_local global i64 0, align 8, !dbg !104
@.str.2 = private unnamed_addr constant [17 x i8] c"\0ABad task id %d\0A\00", align 1, !dbg !59
@.str.3 = private unnamed_addr constant [21 x i8] c"Bench mark starting\0A\00", align 1, !dbg !64
@.str.4 = private unnamed_addr constant [10 x i8] c"Starting\0A\00", align 1, !dbg !69
@.str.5 = private unnamed_addr constant [10 x i8] c"finished\0A\00", align 1, !dbg !74
@.str.6 = private unnamed_addr constant [33 x i8] c"qpkt count = %d  holdcount = %d\0A\00", align 1, !dbg !76
@.str.7 = private unnamed_addr constant [19 x i8] c"These results are \00", align 1, !dbg !81
@.str.8 = private unnamed_addr constant [8 x i8] c"correct\00", align 1, !dbg !86
@.str.9 = private unnamed_addr constant [10 x i8] c"incorrect\00", align 1, !dbg !91
@.str.10 = private unnamed_addr constant [13 x i8] c"\0Aend of run\0A\00", align 1, !dbg !93

; Function Attrs: nounwind uwtable
define dso_local void @createtask(i32 noundef %0, i32 noundef %1, ptr noundef %2, i32 noundef %3, ptr noundef %4, i64 noundef %5, i64 noundef %6) #0 !dbg !120 {
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca ptr, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca ptr, align 8
  store i32 %0, ptr %8, align 4, !tbaa !132
    #dbg_declare(ptr %8, !124, !DIExpression(), !133)
  store i32 %1, ptr %9, align 4, !tbaa !132
    #dbg_declare(ptr %9, !125, !DIExpression(), !134)
  store ptr %2, ptr %10, align 8, !tbaa !135
    #dbg_declare(ptr %10, !126, !DIExpression(), !138)
  store i32 %3, ptr %11, align 4, !tbaa !132
    #dbg_declare(ptr %11, !127, !DIExpression(), !139)
  store ptr %4, ptr %12, align 8, !tbaa !140
    #dbg_declare(ptr %12, !128, !DIExpression(), !141)
  store i64 %5, ptr %13, align 8, !tbaa !142
    #dbg_declare(ptr %13, !129, !DIExpression(), !144)
  store i64 %6, ptr %14, align 8, !tbaa !142
    #dbg_declare(ptr %14, !130, !DIExpression(), !145)
  call void @llvm.lifetime.start.p0(ptr %15) #4, !dbg !146
    #dbg_declare(ptr %15, !131, !DIExpression(), !147)
  %16 = call noalias ptr @malloc(i64 noundef 56) #5, !dbg !148
  store ptr %16, ptr %15, align 8, !dbg !149, !tbaa !150
  %17 = load ptr, ptr %15, align 8, !dbg !152, !tbaa !150
  %18 = load i32, ptr %8, align 4, !dbg !153, !tbaa !132
  %19 = sext i32 %18 to i64, !dbg !154
  %20 = getelementptr inbounds [11 x ptr], ptr @tasktab, i64 0, i64 %19, !dbg !154
  store ptr %17, ptr %20, align 8, !dbg !155, !tbaa !150
  %21 = load ptr, ptr @tasklist, align 8, !dbg !156, !tbaa !150
  %22 = load ptr, ptr %15, align 8, !dbg !157, !tbaa !150
  %23 = getelementptr inbounds nuw %struct.task, ptr %22, i32 0, i32 0, !dbg !158
  store ptr %21, ptr %23, align 8, !dbg !159, !tbaa !160
  %24 = load i32, ptr %8, align 4, !dbg !162, !tbaa !132
  %25 = load ptr, ptr %15, align 8, !dbg !163, !tbaa !150
  %26 = getelementptr inbounds nuw %struct.task, ptr %25, i32 0, i32 1, !dbg !164
  store i32 %24, ptr %26, align 8, !dbg !165, !tbaa !166
  %27 = load i32, ptr %9, align 4, !dbg !167, !tbaa !132
  %28 = load ptr, ptr %15, align 8, !dbg !168, !tbaa !150
  %29 = getelementptr inbounds nuw %struct.task, ptr %28, i32 0, i32 2, !dbg !169
  store i32 %27, ptr %29, align 4, !dbg !170, !tbaa !171
  %30 = load ptr, ptr %10, align 8, !dbg !172, !tbaa !135
  %31 = load ptr, ptr %15, align 8, !dbg !173, !tbaa !150
  %32 = getelementptr inbounds nuw %struct.task, ptr %31, i32 0, i32 3, !dbg !174
  store ptr %30, ptr %32, align 8, !dbg !175, !tbaa !176
  %33 = load i32, ptr %11, align 4, !dbg !177, !tbaa !132
  %34 = load ptr, ptr %15, align 8, !dbg !178, !tbaa !150
  %35 = getelementptr inbounds nuw %struct.task, ptr %34, i32 0, i32 4, !dbg !179
  store i32 %33, ptr %35, align 8, !dbg !180, !tbaa !181
  %36 = load ptr, ptr %12, align 8, !dbg !182, !tbaa !140
  %37 = load ptr, ptr %15, align 8, !dbg !183, !tbaa !150
  %38 = getelementptr inbounds nuw %struct.task, ptr %37, i32 0, i32 5, !dbg !184
  store ptr %36, ptr %38, align 8, !dbg !185, !tbaa !186
  %39 = load i64, ptr %13, align 8, !dbg !187, !tbaa !142
  %40 = load ptr, ptr %15, align 8, !dbg !188, !tbaa !150
  %41 = getelementptr inbounds nuw %struct.task, ptr %40, i32 0, i32 6, !dbg !189
  store i64 %39, ptr %41, align 8, !dbg !190, !tbaa !191
  %42 = load i64, ptr %14, align 8, !dbg !192, !tbaa !142
  %43 = load ptr, ptr %15, align 8, !dbg !193, !tbaa !150
  %44 = getelementptr inbounds nuw %struct.task, ptr %43, i32 0, i32 7, !dbg !194
  store i64 %42, ptr %44, align 8, !dbg !195, !tbaa !196
  %45 = load ptr, ptr %15, align 8, !dbg !197, !tbaa !150
  store ptr %45, ptr @tasklist, align 8, !dbg !198, !tbaa !150
  call void @llvm.lifetime.end.p0(ptr %15) #4, !dbg !199
  ret void, !dbg !200
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind allocsize(0)
declare !dbg !201 noalias ptr @malloc(i64 noundef) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local ptr @pkt(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !209 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8, !tbaa !135
    #dbg_declare(ptr %4, !213, !DIExpression(), !218)
  store i32 %1, ptr %5, align 4, !tbaa !132
    #dbg_declare(ptr %5, !214, !DIExpression(), !219)
  store i32 %2, ptr %6, align 4, !tbaa !132
    #dbg_declare(ptr %6, !215, !DIExpression(), !220)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !221
    #dbg_declare(ptr %7, !216, !DIExpression(), !222)
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !223
    #dbg_declare(ptr %8, !217, !DIExpression(), !224)
  %9 = call noalias ptr @malloc(i64 noundef 24) #5, !dbg !225
  store ptr %9, ptr %8, align 8, !dbg !226, !tbaa !135
  store i32 0, ptr %7, align 4, !dbg !227, !tbaa !132
  br label %10, !dbg !229

10:                                               ; preds = %19, %3
  %11 = load i32, ptr %7, align 4, !dbg !230, !tbaa !132
  %12 = icmp sle i32 %11, 3, !dbg !232
  br i1 %12, label %13, label %22, !dbg !233

13:                                               ; preds = %10
  %14 = load ptr, ptr %8, align 8, !dbg !234, !tbaa !135
  %15 = getelementptr inbounds nuw %struct.packet, ptr %14, i32 0, i32 4, !dbg !235
  %16 = load i32, ptr %7, align 4, !dbg !236, !tbaa !132
  %17 = sext i32 %16 to i64, !dbg !234
  %18 = getelementptr inbounds [4 x i8], ptr %15, i64 0, i64 %17, !dbg !234
  store i8 0, ptr %18, align 1, !dbg !237, !tbaa !238
  br label %19, !dbg !239

19:                                               ; preds = %13
  %20 = load i32, ptr %7, align 4, !dbg !240, !tbaa !132
  %21 = add nsw i32 %20, 1, !dbg !241
  store i32 %21, ptr %7, align 4, !dbg !242, !tbaa !132
  br label %10, !dbg !243, !llvm.loop !244

22:                                               ; preds = %10
  %23 = load ptr, ptr %4, align 8, !dbg !248, !tbaa !135
  %24 = load ptr, ptr %8, align 8, !dbg !249, !tbaa !135
  %25 = getelementptr inbounds nuw %struct.packet, ptr %24, i32 0, i32 0, !dbg !250
  store ptr %23, ptr %25, align 8, !dbg !251, !tbaa !252
  %26 = load i32, ptr %5, align 4, !dbg !254, !tbaa !132
  %27 = load ptr, ptr %8, align 8, !dbg !255, !tbaa !135
  %28 = getelementptr inbounds nuw %struct.packet, ptr %27, i32 0, i32 1, !dbg !256
  store i32 %26, ptr %28, align 8, !dbg !257, !tbaa !258
  %29 = load i32, ptr %6, align 4, !dbg !259, !tbaa !132
  %30 = load ptr, ptr %8, align 8, !dbg !260, !tbaa !135
  %31 = getelementptr inbounds nuw %struct.packet, ptr %30, i32 0, i32 2, !dbg !261
  store i32 %29, ptr %31, align 4, !dbg !262, !tbaa !263
  %32 = load ptr, ptr %8, align 8, !dbg !264, !tbaa !135
  %33 = getelementptr inbounds nuw %struct.packet, ptr %32, i32 0, i32 3, !dbg !265
  store i32 0, ptr %33, align 8, !dbg !266, !tbaa !267
  %34 = load ptr, ptr %8, align 8, !dbg !268, !tbaa !135
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !269
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !269
  ret ptr %34, !dbg !270
}

; Function Attrs: nounwind uwtable
define dso_local void @trace(i8 noundef signext %0) #0 !dbg !271 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1, !tbaa !238
    #dbg_declare(ptr %2, !275, !DIExpression(), !276)
  %3 = load i32, ptr @layout, align 4, !dbg !277, !tbaa !132
  %4 = add nsw i32 %3, -1, !dbg !279
  store i32 %4, ptr @layout, align 4, !dbg !280, !tbaa !132
  %5 = icmp sle i32 %4, 0, !dbg !281
  br i1 %5, label %6, label %8, !dbg !282

6:                                                ; preds = %1
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !283
  store i32 50, ptr @layout, align 4, !dbg !285, !tbaa !132
  br label %8, !dbg !286

8:                                                ; preds = %6, %1
  %9 = load i8, ptr %2, align 1, !dbg !287, !tbaa !238
  %10 = sext i8 %9 to i32, !dbg !287
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %10), !dbg !288
  ret void, !dbg !289
}

declare !dbg !290 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind uwtable
define dso_local void @schedule() #0 !dbg !297 {
  %1 = alloca ptr, align 8
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  br label %4, !dbg !304

4:                                                ; preds = %66, %0
  %5 = load ptr, ptr @tcb, align 8, !dbg !305, !tbaa !150
  %6 = icmp ne ptr %5, null, !dbg !306
  br i1 %6, label %7, label %67, !dbg !307

7:                                                ; preds = %4
  call void @llvm.lifetime.start.p0(ptr %1) #4, !dbg !308
    #dbg_declare(ptr %1, !301, !DIExpression(), !309)
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !310
    #dbg_declare(ptr %2, !303, !DIExpression(), !311)
  store ptr null, ptr %1, align 8, !dbg !312, !tbaa !135
  %8 = load ptr, ptr @tcb, align 8, !dbg !313, !tbaa !150
  %9 = getelementptr inbounds nuw %struct.task, ptr %8, i32 0, i32 4, !dbg !314
  %10 = load i32, ptr %9, align 8, !dbg !315, !tbaa !181
  switch i32 %10, label %62 [
    i32 3, label %11
    i32 0, label %28
    i32 1, label %28
    i32 2, label %58
    i32 4, label %58
    i32 5, label %58
    i32 6, label %58
    i32 7, label %58
  ], !dbg !316

11:                                               ; preds = %7
  %12 = load ptr, ptr @tcb, align 8, !dbg !317, !tbaa !150
  %13 = getelementptr inbounds nuw %struct.task, ptr %12, i32 0, i32 3, !dbg !319
  %14 = load ptr, ptr %13, align 8, !dbg !320, !tbaa !176
  store ptr %14, ptr %1, align 8, !dbg !321, !tbaa !135
  %15 = load ptr, ptr %1, align 8, !dbg !322, !tbaa !135
  %16 = getelementptr inbounds nuw %struct.packet, ptr %15, i32 0, i32 0, !dbg !323
  %17 = load ptr, ptr %16, align 8, !dbg !324, !tbaa !252
  %18 = load ptr, ptr @tcb, align 8, !dbg !325, !tbaa !150
  %19 = getelementptr inbounds nuw %struct.task, ptr %18, i32 0, i32 3, !dbg !326
  store ptr %17, ptr %19, align 8, !dbg !327, !tbaa !176
  %20 = load ptr, ptr @tcb, align 8, !dbg !328, !tbaa !150
  %21 = getelementptr inbounds nuw %struct.task, ptr %20, i32 0, i32 3, !dbg !329
  %22 = load ptr, ptr %21, align 8, !dbg !329, !tbaa !176
  %23 = icmp eq ptr %22, null, !dbg !330
  %24 = zext i1 %23 to i64, !dbg !328
  %25 = select i1 %23, i32 0, i32 1, !dbg !331
  %26 = load ptr, ptr @tcb, align 8, !dbg !332, !tbaa !150
  %27 = getelementptr inbounds nuw %struct.task, ptr %26, i32 0, i32 4, !dbg !333
  store i32 %25, ptr %27, align 8, !dbg !334, !tbaa !181
  br label %28, !dbg !332

28:                                               ; preds = %7, %7, %11
  %29 = load ptr, ptr @tcb, align 8, !dbg !335, !tbaa !150
  %30 = getelementptr inbounds nuw %struct.task, ptr %29, i32 0, i32 1, !dbg !336
  %31 = load i32, ptr %30, align 8, !dbg !337, !tbaa !166
  %32 = sext i32 %31 to i64, !dbg !338
  store i64 %32, ptr @taskid, align 8, !dbg !339, !tbaa !142
  %33 = load ptr, ptr @tcb, align 8, !dbg !340, !tbaa !150
  %34 = getelementptr inbounds nuw %struct.task, ptr %33, i32 0, i32 6, !dbg !341
  %35 = load i64, ptr %34, align 8, !dbg !342, !tbaa !191
  store i64 %35, ptr @v1, align 8, !dbg !343, !tbaa !142
  %36 = load ptr, ptr @tcb, align 8, !dbg !344, !tbaa !150
  %37 = getelementptr inbounds nuw %struct.task, ptr %36, i32 0, i32 7, !dbg !345
  %38 = load i64, ptr %37, align 8, !dbg !346, !tbaa !196
  store i64 %38, ptr @v2, align 8, !dbg !347, !tbaa !142
  %39 = load i32, ptr @tracing, align 4, !dbg !348, !tbaa !132
  %40 = icmp eq i32 %39, 1, !dbg !350
  br i1 %40, label %41, label %45, !dbg !351

41:                                               ; preds = %28
  %42 = load i64, ptr @taskid, align 8, !dbg !352, !tbaa !142
  %43 = add nsw i64 %42, 48, !dbg !353
  %44 = trunc i64 %43 to i8, !dbg !352
  call void @trace(i8 noundef signext %44), !dbg !354
  br label %45, !dbg !354

45:                                               ; preds = %41, %28
  %46 = load ptr, ptr @tcb, align 8, !dbg !355, !tbaa !150
  %47 = getelementptr inbounds nuw %struct.task, ptr %46, i32 0, i32 5, !dbg !356
  %48 = load ptr, ptr %47, align 8, !dbg !356, !tbaa !186
  %49 = load ptr, ptr %1, align 8, !dbg !357, !tbaa !135
  %50 = call ptr %48(ptr noundef %49), !dbg !358
  store ptr %50, ptr %2, align 8, !dbg !359, !tbaa !150
  %51 = load i64, ptr @v1, align 8, !dbg !360, !tbaa !142
  %52 = load ptr, ptr @tcb, align 8, !dbg !361, !tbaa !150
  %53 = getelementptr inbounds nuw %struct.task, ptr %52, i32 0, i32 6, !dbg !362
  store i64 %51, ptr %53, align 8, !dbg !363, !tbaa !191
  %54 = load i64, ptr @v2, align 8, !dbg !364, !tbaa !142
  %55 = load ptr, ptr @tcb, align 8, !dbg !365, !tbaa !150
  %56 = getelementptr inbounds nuw %struct.task, ptr %55, i32 0, i32 7, !dbg !366
  store i64 %54, ptr %56, align 8, !dbg !367, !tbaa !196
  %57 = load ptr, ptr %2, align 8, !dbg !368, !tbaa !150
  store ptr %57, ptr @tcb, align 8, !dbg !369, !tbaa !150
  br label %63, !dbg !370

58:                                               ; preds = %7, %7, %7, %7, %7
  %59 = load ptr, ptr @tcb, align 8, !dbg !371, !tbaa !150
  %60 = getelementptr inbounds nuw %struct.task, ptr %59, i32 0, i32 0, !dbg !372
  %61 = load ptr, ptr %60, align 8, !dbg !373, !tbaa !160
  store ptr %61, ptr @tcb, align 8, !dbg !374, !tbaa !150
  br label %63, !dbg !375

62:                                               ; preds = %7
  store i32 1, ptr %3, align 4
  br label %64, !dbg !376

63:                                               ; preds = %58, %45
  store i32 0, ptr %3, align 4, !dbg !377
  br label %64, !dbg !377

64:                                               ; preds = %63, %62
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !377
  call void @llvm.lifetime.end.p0(ptr %1) #4, !dbg !377
  %65 = load i32, ptr %3, align 4
  switch i32 %65, label %68 [
    i32 0, label %66
    i32 1, label %67
  ]

66:                                               ; preds = %64
  br label %4, !dbg !304, !llvm.loop !378

67:                                               ; preds = %64, %4
  ret void, !dbg !379

68:                                               ; preds = %64
  unreachable
}

; Function Attrs: nounwind uwtable
define dso_local ptr @Wait() #0 !dbg !380 {
  %1 = load ptr, ptr @tcb, align 8, !dbg !383, !tbaa !150
  %2 = getelementptr inbounds nuw %struct.task, ptr %1, i32 0, i32 4, !dbg !384
  %3 = load i32, ptr %2, align 8, !dbg !385, !tbaa !181
  %4 = or i32 %3, 2, !dbg !386
  store i32 %4, ptr %2, align 8, !dbg !387, !tbaa !181
  %5 = load ptr, ptr @tcb, align 8, !dbg !388, !tbaa !150
  ret ptr %5, !dbg !389
}

; Function Attrs: nounwind uwtable
define dso_local ptr @holdself() #0 !dbg !390 {
  %1 = load i32, ptr @holdcount, align 4, !dbg !391, !tbaa !132
  %2 = add nsw i32 %1, 1, !dbg !392
  store i32 %2, ptr @holdcount, align 4, !dbg !393, !tbaa !132
  %3 = load ptr, ptr @tcb, align 8, !dbg !394, !tbaa !150
  %4 = getelementptr inbounds nuw %struct.task, ptr %3, i32 0, i32 4, !dbg !395
  %5 = load i32, ptr %4, align 8, !dbg !396, !tbaa !181
  %6 = or i32 %5, 4, !dbg !397
  store i32 %6, ptr %4, align 8, !dbg !398, !tbaa !181
  %7 = load ptr, ptr @tcb, align 8, !dbg !399, !tbaa !150
  %8 = getelementptr inbounds nuw %struct.task, ptr %7, i32 0, i32 0, !dbg !400
  %9 = load ptr, ptr %8, align 8, !dbg !401, !tbaa !160
  ret ptr %9, !dbg !402
}

; Function Attrs: nounwind uwtable
define dso_local ptr @findtcb(i32 noundef %0) #0 !dbg !403 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4, !tbaa !132
    #dbg_declare(ptr %2, !407, !DIExpression(), !409)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !410
    #dbg_declare(ptr %3, !408, !DIExpression(), !411)
  store ptr null, ptr %3, align 8, !dbg !412, !tbaa !150
  %4 = load i32, ptr %2, align 4, !dbg !413, !tbaa !132
  %5 = icmp sle i32 1, %4, !dbg !415
  br i1 %5, label %6, label %15, !dbg !416

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !417, !tbaa !132
  %8 = sext i32 %7 to i64, !dbg !417
  %9 = icmp sle i64 %8, 10, !dbg !418
  br i1 %9, label %10, label %15, !dbg !419

10:                                               ; preds = %6
  %11 = load i32, ptr %2, align 4, !dbg !420, !tbaa !132
  %12 = sext i32 %11 to i64, !dbg !421
  %13 = getelementptr inbounds [11 x ptr], ptr @tasktab, i64 0, i64 %12, !dbg !421
  %14 = load ptr, ptr %13, align 8, !dbg !422, !tbaa !150
  store ptr %14, ptr %3, align 8, !dbg !423, !tbaa !150
  br label %15, !dbg !424

15:                                               ; preds = %10, %6, %1
  %16 = load ptr, ptr %3, align 8, !dbg !425, !tbaa !150
  %17 = icmp eq ptr %16, null, !dbg !427
  br i1 %17, label %18, label %21, !dbg !428

18:                                               ; preds = %15
  %19 = load i32, ptr %2, align 4, !dbg !429, !tbaa !132
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %19), !dbg !430
  br label %21, !dbg !430

21:                                               ; preds = %18, %15
  %22 = load ptr, ptr %3, align 8, !dbg !431, !tbaa !150
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !432
  ret ptr %22, !dbg !433
}

; Function Attrs: nounwind uwtable
define dso_local ptr @release(i32 noundef %0) #0 !dbg !434 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !132
    #dbg_declare(ptr %3, !436, !DIExpression(), !438)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !439
    #dbg_declare(ptr %4, !437, !DIExpression(), !440)
  %6 = load i32, ptr %3, align 4, !dbg !441, !tbaa !132
  %7 = call ptr @findtcb(i32 noundef %6), !dbg !442
  store ptr %7, ptr %4, align 8, !dbg !443, !tbaa !150
  %8 = load ptr, ptr %4, align 8, !dbg !444, !tbaa !150
  %9 = icmp eq ptr %8, null, !dbg !446
  br i1 %9, label %10, label %11, !dbg !447

10:                                               ; preds = %1
  store ptr null, ptr %2, align 8, !dbg !448
  store i32 1, ptr %5, align 4
  br label %27, !dbg !448

11:                                               ; preds = %1
  %12 = load ptr, ptr %4, align 8, !dbg !449, !tbaa !150
  %13 = getelementptr inbounds nuw %struct.task, ptr %12, i32 0, i32 4, !dbg !450
  %14 = load i32, ptr %13, align 8, !dbg !451, !tbaa !181
  %15 = and i32 %14, 65531, !dbg !452
  store i32 %15, ptr %13, align 8, !dbg !453, !tbaa !181
  %16 = load ptr, ptr %4, align 8, !dbg !454, !tbaa !150
  %17 = getelementptr inbounds nuw %struct.task, ptr %16, i32 0, i32 2, !dbg !456
  %18 = load i32, ptr %17, align 4, !dbg !456, !tbaa !171
  %19 = load ptr, ptr @tcb, align 8, !dbg !457, !tbaa !150
  %20 = getelementptr inbounds nuw %struct.task, ptr %19, i32 0, i32 2, !dbg !458
  %21 = load i32, ptr %20, align 4, !dbg !458, !tbaa !171
  %22 = icmp sgt i32 %18, %21, !dbg !459
  br i1 %22, label %23, label %25, !dbg !460

23:                                               ; preds = %11
  %24 = load ptr, ptr %4, align 8, !dbg !461, !tbaa !150
  store ptr %24, ptr %2, align 8, !dbg !462
  store i32 1, ptr %5, align 4
  br label %27, !dbg !462

25:                                               ; preds = %11
  %26 = load ptr, ptr @tcb, align 8, !dbg !463, !tbaa !150
  store ptr %26, ptr %2, align 8, !dbg !464
  store i32 1, ptr %5, align 4
  br label %27, !dbg !464

27:                                               ; preds = %25, %23, %10
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !465
  %28 = load ptr, ptr %2, align 8, !dbg !466
  ret ptr %28, !dbg !467
}

; Function Attrs: nounwind uwtable
define dso_local ptr @qpkt(ptr noundef %0) #0 !dbg !468 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !135
    #dbg_declare(ptr %3, !470, !DIExpression(), !472)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !473
    #dbg_declare(ptr %4, !471, !DIExpression(), !474)
  %6 = load ptr, ptr %3, align 8, !dbg !475, !tbaa !135
  %7 = getelementptr inbounds nuw %struct.packet, ptr %6, i32 0, i32 1, !dbg !476
  %8 = load i32, ptr %7, align 8, !dbg !476, !tbaa !258
  %9 = call ptr @findtcb(i32 noundef %8), !dbg !477
  store ptr %9, ptr %4, align 8, !dbg !478, !tbaa !150
  %10 = load ptr, ptr %4, align 8, !dbg !479, !tbaa !150
  %11 = icmp eq ptr %10, null, !dbg !481
  br i1 %11, label %12, label %14, !dbg !482

12:                                               ; preds = %1
  %13 = load ptr, ptr %4, align 8, !dbg !483, !tbaa !150
  store ptr %13, ptr %2, align 8, !dbg !484
  store i32 1, ptr %5, align 4
  br label %51, !dbg !484

14:                                               ; preds = %1
  %15 = load i32, ptr @qpktcount, align 4, !dbg !485, !tbaa !132
  %16 = add nsw i32 %15, 1, !dbg !486
  store i32 %16, ptr @qpktcount, align 4, !dbg !487, !tbaa !132
  %17 = load ptr, ptr %3, align 8, !dbg !488, !tbaa !135
  %18 = getelementptr inbounds nuw %struct.packet, ptr %17, i32 0, i32 0, !dbg !489
  store ptr null, ptr %18, align 8, !dbg !490, !tbaa !252
  %19 = load i64, ptr @taskid, align 8, !dbg !491, !tbaa !142
  %20 = trunc i64 %19 to i32, !dbg !492
  %21 = load ptr, ptr %3, align 8, !dbg !493, !tbaa !135
  %22 = getelementptr inbounds nuw %struct.packet, ptr %21, i32 0, i32 1, !dbg !494
  store i32 %20, ptr %22, align 8, !dbg !495, !tbaa !258
  %23 = load ptr, ptr %4, align 8, !dbg !496, !tbaa !150
  %24 = getelementptr inbounds nuw %struct.task, ptr %23, i32 0, i32 3, !dbg !498
  %25 = load ptr, ptr %24, align 8, !dbg !498, !tbaa !176
  %26 = icmp eq ptr %25, null, !dbg !499
  br i1 %26, label %27, label %45, !dbg !500

27:                                               ; preds = %14
  %28 = load ptr, ptr %3, align 8, !dbg !501, !tbaa !135
  %29 = load ptr, ptr %4, align 8, !dbg !503, !tbaa !150
  %30 = getelementptr inbounds nuw %struct.task, ptr %29, i32 0, i32 3, !dbg !504
  store ptr %28, ptr %30, align 8, !dbg !505, !tbaa !176
  %31 = load ptr, ptr %4, align 8, !dbg !506, !tbaa !150
  %32 = getelementptr inbounds nuw %struct.task, ptr %31, i32 0, i32 4, !dbg !507
  %33 = load i32, ptr %32, align 8, !dbg !508, !tbaa !181
  %34 = or i32 %33, 1, !dbg !509
  store i32 %34, ptr %32, align 8, !dbg !510, !tbaa !181
  %35 = load ptr, ptr %4, align 8, !dbg !511, !tbaa !150
  %36 = getelementptr inbounds nuw %struct.task, ptr %35, i32 0, i32 2, !dbg !513
  %37 = load i32, ptr %36, align 4, !dbg !513, !tbaa !171
  %38 = load ptr, ptr @tcb, align 8, !dbg !514, !tbaa !150
  %39 = getelementptr inbounds nuw %struct.task, ptr %38, i32 0, i32 2, !dbg !515
  %40 = load i32, ptr %39, align 4, !dbg !515, !tbaa !171
  %41 = icmp sgt i32 %37, %40, !dbg !516
  br i1 %41, label %42, label %44, !dbg !517

42:                                               ; preds = %27
  %43 = load ptr, ptr %4, align 8, !dbg !518, !tbaa !150
  store ptr %43, ptr %2, align 8, !dbg !519
  store i32 1, ptr %5, align 4
  br label %51, !dbg !519

44:                                               ; preds = %27
  br label %49, !dbg !520

45:                                               ; preds = %14
  %46 = load ptr, ptr %3, align 8, !dbg !521, !tbaa !135
  %47 = load ptr, ptr %4, align 8, !dbg !523, !tbaa !150
  %48 = getelementptr inbounds nuw %struct.task, ptr %47, i32 0, i32 3, !dbg !524
  call void @append(ptr noundef %46, ptr noundef %48), !dbg !525
  br label %49

49:                                               ; preds = %45, %44
  %50 = load ptr, ptr @tcb, align 8, !dbg !526, !tbaa !150
  store ptr %50, ptr %2, align 8, !dbg !527
  store i32 1, ptr %5, align 4
  br label %51, !dbg !527

51:                                               ; preds = %49, %42, %12
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !528
  %52 = load ptr, ptr %2, align 8, !dbg !529
  ret ptr %52, !dbg !530
}

; Function Attrs: nounwind uwtable
define dso_local void @append(ptr noundef %0, ptr noundef %1) #0 !dbg !531 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !135
    #dbg_declare(ptr %3, !535, !DIExpression(), !537)
  store ptr %1, ptr %4, align 8, !tbaa !135
    #dbg_declare(ptr %4, !536, !DIExpression(), !538)
  %5 = load ptr, ptr %3, align 8, !dbg !539, !tbaa !135
  %6 = getelementptr inbounds nuw %struct.packet, ptr %5, i32 0, i32 0, !dbg !540
  store ptr null, ptr %6, align 8, !dbg !541, !tbaa !252
  br label %7, !dbg !542

7:                                                ; preds = %12, %2
  %8 = load ptr, ptr %4, align 8, !dbg !543, !tbaa !135
  %9 = getelementptr inbounds nuw %struct.packet, ptr %8, i32 0, i32 0, !dbg !544
  %10 = load ptr, ptr %9, align 8, !dbg !544, !tbaa !252
  %11 = icmp ne ptr %10, null, !dbg !545
  br i1 %11, label %12, label %16, !dbg !546

12:                                               ; preds = %7
  %13 = load ptr, ptr %4, align 8, !dbg !547, !tbaa !135
  %14 = getelementptr inbounds nuw %struct.packet, ptr %13, i32 0, i32 0, !dbg !548
  %15 = load ptr, ptr %14, align 8, !dbg !549, !tbaa !252
  store ptr %15, ptr %4, align 8, !dbg !550, !tbaa !135
  br label %7, !dbg !542, !llvm.loop !551

16:                                               ; preds = %7
  %17 = load ptr, ptr %3, align 8, !dbg !552, !tbaa !135
  %18 = load ptr, ptr %4, align 8, !dbg !553, !tbaa !135
  %19 = getelementptr inbounds nuw %struct.packet, ptr %18, i32 0, i32 0, !dbg !554
  store ptr %17, ptr %19, align 8, !dbg !555, !tbaa !252
  ret void, !dbg !556
}

; Function Attrs: nounwind uwtable
define dso_local ptr @idlefn(ptr noundef %0) #0 !dbg !557 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !135
    #dbg_declare(ptr %3, !559, !DIExpression(), !560)
  %4 = load i64, ptr @v2, align 8, !dbg !561, !tbaa !142
  %5 = add nsw i64 %4, -1, !dbg !562
  store i64 %5, ptr @v2, align 8, !dbg !563, !tbaa !142
  %6 = load i64, ptr @v2, align 8, !dbg !564, !tbaa !142
  %7 = icmp eq i64 %6, 0, !dbg !566
  br i1 %7, label %8, label %10, !dbg !567

8:                                                ; preds = %1
  %9 = call ptr @holdself(), !dbg !568
  store ptr %9, ptr %2, align 8, !dbg !569
  br label %25, !dbg !569

10:                                               ; preds = %1
  %11 = load i64, ptr @v1, align 8, !dbg !570, !tbaa !142
  %12 = and i64 %11, 1, !dbg !572
  %13 = icmp eq i64 %12, 0, !dbg !573
  br i1 %13, label %14, label %19, !dbg !574

14:                                               ; preds = %10
  %15 = load i64, ptr @v1, align 8, !dbg !575, !tbaa !142
  %16 = ashr i64 %15, 1, !dbg !577
  %17 = and i64 %16, 32767, !dbg !578
  store i64 %17, ptr @v1, align 8, !dbg !579, !tbaa !142
  %18 = call ptr @release(i32 noundef 5), !dbg !580
  store ptr %18, ptr %2, align 8, !dbg !581
  br label %25, !dbg !581

19:                                               ; preds = %10
  %20 = load i64, ptr @v1, align 8, !dbg !582, !tbaa !142
  %21 = ashr i64 %20, 1, !dbg !584
  %22 = and i64 %21, 32767, !dbg !585
  %23 = xor i64 %22, 53256, !dbg !586
  store i64 %23, ptr @v1, align 8, !dbg !587, !tbaa !142
  %24 = call ptr @release(i32 noundef 6), !dbg !588
  store ptr %24, ptr %2, align 8, !dbg !589
  br label %25, !dbg !589

25:                                               ; preds = %19, %14, %8
  %26 = load ptr, ptr %2, align 8, !dbg !590
  ret ptr %26, !dbg !591
}

; Function Attrs: nounwind uwtable
define dso_local ptr @workfn(ptr noundef %0) #0 !dbg !592 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !135
    #dbg_declare(ptr %3, !594, !DIExpression(), !598)
  %5 = load ptr, ptr %3, align 8, !dbg !599, !tbaa !135
  %6 = icmp eq ptr %5, null, !dbg !600
  br i1 %6, label %7, label %9, !dbg !601

7:                                                ; preds = %1
  %8 = call ptr @Wait(), !dbg !602
  store ptr %8, ptr %2, align 8, !dbg !603
  br label %42, !dbg !603

9:                                                ; preds = %1
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !604
    #dbg_declare(ptr %4, !595, !DIExpression(), !605)
  %10 = load i64, ptr @v1, align 8, !dbg !606, !tbaa !142
  %11 = sub nsw i64 7, %10, !dbg !607
  store i64 %11, ptr @v1, align 8, !dbg !608, !tbaa !142
  %12 = load i64, ptr @v1, align 8, !dbg !609, !tbaa !142
  %13 = trunc i64 %12 to i32, !dbg !610
  %14 = load ptr, ptr %3, align 8, !dbg !611, !tbaa !135
  %15 = getelementptr inbounds nuw %struct.packet, ptr %14, i32 0, i32 1, !dbg !612
  store i32 %13, ptr %15, align 8, !dbg !613, !tbaa !258
  %16 = load ptr, ptr %3, align 8, !dbg !614, !tbaa !135
  %17 = getelementptr inbounds nuw %struct.packet, ptr %16, i32 0, i32 3, !dbg !615
  store i32 0, ptr %17, align 8, !dbg !616, !tbaa !267
  store i32 0, ptr %4, align 4, !dbg !617, !tbaa !132
  br label %18, !dbg !619

18:                                               ; preds = %36, %9
  %19 = load i32, ptr %4, align 4, !dbg !620, !tbaa !132
  %20 = icmp sle i32 %19, 3, !dbg !622
  br i1 %20, label %21, label %39, !dbg !623

21:                                               ; preds = %18
  %22 = load i64, ptr @v2, align 8, !dbg !624, !tbaa !142
  %23 = add nsw i64 %22, 1, !dbg !626
  store i64 %23, ptr @v2, align 8, !dbg !627, !tbaa !142
  %24 = load i64, ptr @v2, align 8, !dbg !628, !tbaa !142
  %25 = icmp sgt i64 %24, 26, !dbg !630
  br i1 %25, label %26, label %27, !dbg !631

26:                                               ; preds = %21
  store i64 1, ptr @v2, align 8, !dbg !632, !tbaa !142
  br label %27, !dbg !633

27:                                               ; preds = %26, %21
  %28 = load i64, ptr @v2, align 8, !dbg !634, !tbaa !142
  %29 = getelementptr inbounds [28 x i8], ptr @alphabet, i64 0, i64 %28, !dbg !635
  %30 = load i8, ptr %29, align 1, !dbg !636, !tbaa !238
  %31 = load ptr, ptr %3, align 8, !dbg !637, !tbaa !135
  %32 = getelementptr inbounds nuw %struct.packet, ptr %31, i32 0, i32 4, !dbg !638
  %33 = load i32, ptr %4, align 4, !dbg !639, !tbaa !132
  %34 = sext i32 %33 to i64, !dbg !640
  %35 = getelementptr inbounds [4 x i8], ptr %32, i64 0, i64 %34, !dbg !640
  store i8 %30, ptr %35, align 1, !dbg !641, !tbaa !238
  br label %36, !dbg !642

36:                                               ; preds = %27
  %37 = load i32, ptr %4, align 4, !dbg !643, !tbaa !132
  %38 = add nsw i32 %37, 1, !dbg !644
  store i32 %38, ptr %4, align 4, !dbg !645, !tbaa !132
  br label %18, !dbg !646, !llvm.loop !647

39:                                               ; preds = %18
  %40 = load ptr, ptr %3, align 8, !dbg !650, !tbaa !135
  %41 = call ptr @qpkt(ptr noundef %40), !dbg !651
  store ptr %41, ptr %2, align 8, !dbg !652
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !653
  br label %42

42:                                               ; preds = %39, %7
  %43 = load ptr, ptr %2, align 8, !dbg !654
  ret ptr %43, !dbg !655
}

; Function Attrs: nounwind uwtable
define dso_local ptr @handlerfn(ptr noundef %0) #0 !dbg !656 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !135
    #dbg_declare(ptr %3, !658, !DIExpression(), !666)
  %8 = load ptr, ptr %3, align 8, !dbg !667, !tbaa !135
  %9 = icmp ne ptr %8, null, !dbg !669
  br i1 %9, label %10, label %18, !dbg !670

10:                                               ; preds = %1
  %11 = load ptr, ptr %3, align 8, !dbg !671, !tbaa !135
  %12 = load ptr, ptr %3, align 8, !dbg !672, !tbaa !135
  %13 = getelementptr inbounds nuw %struct.packet, ptr %12, i32 0, i32 2, !dbg !673
  %14 = load i32, ptr %13, align 4, !dbg !673, !tbaa !263
  %15 = icmp eq i32 %14, 1001, !dbg !674
  %16 = zext i1 %15 to i64, !dbg !672
  %17 = select i1 %15, ptr @v1, ptr @v2, !dbg !672
  call void @append(ptr noundef %11, ptr noundef %17), !dbg !675
  br label %18, !dbg !675

18:                                               ; preds = %10, %1
  %19 = load i64, ptr @v1, align 8, !dbg !676, !tbaa !142
  %20 = icmp ne i64 %19, 0, !dbg !677
  br i1 %20, label %21, label %67, !dbg !678

21:                                               ; preds = %18
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !679
    #dbg_declare(ptr %4, !659, !DIExpression(), !680)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !681
    #dbg_declare(ptr %5, !662, !DIExpression(), !682)
  %22 = load i64, ptr @v1, align 8, !dbg !683, !tbaa !142
  %23 = inttoptr i64 %22 to ptr, !dbg !684
  store ptr %23, ptr %5, align 8, !dbg !685, !tbaa !135
  %24 = load ptr, ptr %5, align 8, !dbg !686, !tbaa !135
  %25 = getelementptr inbounds nuw %struct.packet, ptr %24, i32 0, i32 3, !dbg !687
  %26 = load i32, ptr %25, align 8, !dbg !688, !tbaa !267
  store i32 %26, ptr %4, align 4, !dbg !689, !tbaa !132
  %27 = load i32, ptr %4, align 4, !dbg !690, !tbaa !132
  %28 = icmp sgt i32 %27, 3, !dbg !692
  br i1 %28, label %29, label %37, !dbg !693

29:                                               ; preds = %21
  %30 = load i64, ptr @v1, align 8, !dbg !694, !tbaa !142
  %31 = inttoptr i64 %30 to ptr, !dbg !696
  %32 = getelementptr inbounds nuw %struct.packet, ptr %31, i32 0, i32 0, !dbg !697
  %33 = load ptr, ptr %32, align 8, !dbg !698, !tbaa !252
  %34 = ptrtoint ptr %33 to i64, !dbg !699
  store i64 %34, ptr @v1, align 8, !dbg !700, !tbaa !142
  %35 = load ptr, ptr %5, align 8, !dbg !701, !tbaa !135
  %36 = call ptr @qpkt(ptr noundef %35), !dbg !702
  store ptr %36, ptr %2, align 8, !dbg !703
  store i32 1, ptr %6, align 4
  br label %64, !dbg !703

37:                                               ; preds = %21
  %38 = load i64, ptr @v2, align 8, !dbg !704, !tbaa !142
  %39 = icmp ne i64 %38, 0, !dbg !705
  br i1 %39, label %40, label %63, !dbg !706

40:                                               ; preds = %37
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !707
    #dbg_declare(ptr %7, !663, !DIExpression(), !708)
  %41 = load i64, ptr @v2, align 8, !dbg !709, !tbaa !142
  %42 = inttoptr i64 %41 to ptr, !dbg !710
  store ptr %42, ptr %7, align 8, !dbg !711, !tbaa !135
  %43 = load i64, ptr @v2, align 8, !dbg !712, !tbaa !142
  %44 = inttoptr i64 %43 to ptr, !dbg !713
  %45 = getelementptr inbounds nuw %struct.packet, ptr %44, i32 0, i32 0, !dbg !714
  %46 = load ptr, ptr %45, align 8, !dbg !715, !tbaa !252
  %47 = ptrtoint ptr %46 to i64, !dbg !716
  store i64 %47, ptr @v2, align 8, !dbg !717, !tbaa !142
  %48 = load ptr, ptr %5, align 8, !dbg !718, !tbaa !135
  %49 = getelementptr inbounds nuw %struct.packet, ptr %48, i32 0, i32 4, !dbg !719
  %50 = load i32, ptr %4, align 4, !dbg !720, !tbaa !132
  %51 = sext i32 %50 to i64, !dbg !718
  %52 = getelementptr inbounds [4 x i8], ptr %49, i64 0, i64 %51, !dbg !718
  %53 = load i8, ptr %52, align 1, !dbg !721, !tbaa !238
  %54 = sext i8 %53 to i32, !dbg !722
  %55 = load ptr, ptr %7, align 8, !dbg !723, !tbaa !135
  %56 = getelementptr inbounds nuw %struct.packet, ptr %55, i32 0, i32 3, !dbg !724
  store i32 %54, ptr %56, align 8, !dbg !725, !tbaa !267
  %57 = load i32, ptr %4, align 4, !dbg !726, !tbaa !132
  %58 = add nsw i32 %57, 1, !dbg !727
  %59 = load ptr, ptr %5, align 8, !dbg !728, !tbaa !135
  %60 = getelementptr inbounds nuw %struct.packet, ptr %59, i32 0, i32 3, !dbg !729
  store i32 %58, ptr %60, align 8, !dbg !730, !tbaa !267
  %61 = load ptr, ptr %7, align 8, !dbg !731, !tbaa !135
  %62 = call ptr @qpkt(ptr noundef %61), !dbg !732
  store ptr %62, ptr %2, align 8, !dbg !733
  store i32 1, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !734
  br label %64

63:                                               ; preds = %37
  store i32 0, ptr %6, align 4, !dbg !735
  br label %64, !dbg !735

64:                                               ; preds = %63, %40, %29
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !735
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !735
  %65 = load i32, ptr %6, align 4
  switch i32 %65, label %71 [
    i32 0, label %66
    i32 1, label %69
  ]

66:                                               ; preds = %64
  br label %67, !dbg !736

67:                                               ; preds = %66, %18
  %68 = call ptr @Wait(), !dbg !737
  store ptr %68, ptr %2, align 8, !dbg !738
  br label %69, !dbg !738

69:                                               ; preds = %67, %64
  %70 = load ptr, ptr %2, align 8, !dbg !739
  ret ptr %70, !dbg !740

71:                                               ; preds = %64
  unreachable
}

; Function Attrs: nounwind uwtable
define dso_local ptr @devfn(ptr noundef %0) #0 !dbg !741 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !135
    #dbg_declare(ptr %3, !743, !DIExpression(), !744)
  %4 = load ptr, ptr %3, align 8, !dbg !745, !tbaa !135
  %5 = icmp eq ptr %4, null, !dbg !747
  br i1 %5, label %6, label %16, !dbg !748

6:                                                ; preds = %1
  %7 = load i64, ptr @v1, align 8, !dbg !749, !tbaa !142
  %8 = icmp eq i64 %7, 0, !dbg !752
  br i1 %8, label %9, label %11, !dbg !753

9:                                                ; preds = %6
  %10 = call ptr @Wait(), !dbg !754
  store ptr %10, ptr %2, align 8, !dbg !755
  br label %28, !dbg !755

11:                                               ; preds = %6
  %12 = load i64, ptr @v1, align 8, !dbg !756, !tbaa !142
  %13 = inttoptr i64 %12 to ptr, !dbg !757
  store ptr %13, ptr %3, align 8, !dbg !758, !tbaa !135
  store i64 0, ptr @v1, align 8, !dbg !759, !tbaa !142
  %14 = load ptr, ptr %3, align 8, !dbg !760, !tbaa !135
  %15 = call ptr @qpkt(ptr noundef %14), !dbg !761
  store ptr %15, ptr %2, align 8, !dbg !762
  br label %28, !dbg !762

16:                                               ; preds = %1
  %17 = load ptr, ptr %3, align 8, !dbg !763, !tbaa !135
  %18 = ptrtoint ptr %17 to i64, !dbg !765
  store i64 %18, ptr @v1, align 8, !dbg !766, !tbaa !142
  %19 = load i32, ptr @tracing, align 4, !dbg !767, !tbaa !132
  %20 = icmp eq i32 %19, 1, !dbg !769
  br i1 %20, label %21, label %26, !dbg !770

21:                                               ; preds = %16
  %22 = load ptr, ptr %3, align 8, !dbg !771, !tbaa !135
  %23 = getelementptr inbounds nuw %struct.packet, ptr %22, i32 0, i32 3, !dbg !772
  %24 = load i32, ptr %23, align 8, !dbg !772, !tbaa !267
  %25 = trunc i32 %24 to i8, !dbg !771
  call void @trace(i8 noundef signext %25), !dbg !773
  br label %26, !dbg !773

26:                                               ; preds = %21, %16
  %27 = call ptr @holdself(), !dbg !774
  store ptr %27, ptr %2, align 8, !dbg !775
  br label %28, !dbg !775

28:                                               ; preds = %26, %11, %9
  %29 = load ptr, ptr %2, align 8, !dbg !776
  ret ptr %29, !dbg !777
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !778 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !784
    #dbg_declare(ptr %2, !782, !DIExpression(), !785)
  store ptr null, ptr %2, align 8, !dbg !786, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !787
    #dbg_declare(ptr %3, !783, !DIExpression(), !788)
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !789
  %5 = load ptr, ptr %2, align 8, !dbg !790, !tbaa !135
  call void @createtask(i32 noundef 1, i32 noundef 0, ptr noundef %5, i32 noundef 0, ptr noundef @idlefn, i64 noundef 1, i64 noundef 10000000), !dbg !791
  %6 = call ptr @pkt(ptr noundef null, i32 noundef 0, i32 noundef 1001), !dbg !792
  store ptr %6, ptr %2, align 8, !dbg !793, !tbaa !135
  %7 = load ptr, ptr %2, align 8, !dbg !794, !tbaa !135
  %8 = call ptr @pkt(ptr noundef %7, i32 noundef 0, i32 noundef 1001), !dbg !795
  store ptr %8, ptr %2, align 8, !dbg !796, !tbaa !135
  %9 = load ptr, ptr %2, align 8, !dbg !797, !tbaa !135
  call void @createtask(i32 noundef 2, i32 noundef 1000, ptr noundef %9, i32 noundef 3, ptr noundef @workfn, i64 noundef 3, i64 noundef 0), !dbg !798
  %10 = call ptr @pkt(ptr noundef null, i32 noundef 5, i32 noundef 1000), !dbg !799
  store ptr %10, ptr %2, align 8, !dbg !800, !tbaa !135
  %11 = load ptr, ptr %2, align 8, !dbg !801, !tbaa !135
  %12 = call ptr @pkt(ptr noundef %11, i32 noundef 5, i32 noundef 1000), !dbg !802
  store ptr %12, ptr %2, align 8, !dbg !803, !tbaa !135
  %13 = load ptr, ptr %2, align 8, !dbg !804, !tbaa !135
  %14 = call ptr @pkt(ptr noundef %13, i32 noundef 5, i32 noundef 1000), !dbg !805
  store ptr %14, ptr %2, align 8, !dbg !806, !tbaa !135
  %15 = load ptr, ptr %2, align 8, !dbg !807, !tbaa !135
  call void @createtask(i32 noundef 3, i32 noundef 2000, ptr noundef %15, i32 noundef 3, ptr noundef @handlerfn, i64 noundef 0, i64 noundef 0), !dbg !808
  %16 = call ptr @pkt(ptr noundef null, i32 noundef 6, i32 noundef 1000), !dbg !809
  store ptr %16, ptr %2, align 8, !dbg !810, !tbaa !135
  %17 = load ptr, ptr %2, align 8, !dbg !811, !tbaa !135
  %18 = call ptr @pkt(ptr noundef %17, i32 noundef 6, i32 noundef 1000), !dbg !812
  store ptr %18, ptr %2, align 8, !dbg !813, !tbaa !135
  %19 = load ptr, ptr %2, align 8, !dbg !814, !tbaa !135
  %20 = call ptr @pkt(ptr noundef %19, i32 noundef 6, i32 noundef 1000), !dbg !815
  store ptr %20, ptr %2, align 8, !dbg !816, !tbaa !135
  %21 = load ptr, ptr %2, align 8, !dbg !817, !tbaa !135
  call void @createtask(i32 noundef 4, i32 noundef 3000, ptr noundef %21, i32 noundef 3, ptr noundef @handlerfn, i64 noundef 0, i64 noundef 0), !dbg !818
  store ptr null, ptr %2, align 8, !dbg !819, !tbaa !135
  %22 = load ptr, ptr %2, align 8, !dbg !820, !tbaa !135
  call void @createtask(i32 noundef 5, i32 noundef 4000, ptr noundef %22, i32 noundef 2, ptr noundef @devfn, i64 noundef 0, i64 noundef 0), !dbg !821
  %23 = load ptr, ptr %2, align 8, !dbg !822, !tbaa !135
  call void @createtask(i32 noundef 6, i32 noundef 5000, ptr noundef %23, i32 noundef 2, ptr noundef @devfn, i64 noundef 0, i64 noundef 0), !dbg !823
  %24 = load ptr, ptr @tasklist, align 8, !dbg !824, !tbaa !150
  store ptr %24, ptr @tcb, align 8, !dbg !825, !tbaa !150
  store i32 0, ptr @holdcount, align 4, !dbg !826, !tbaa !132
  store i32 0, ptr @qpktcount, align 4, !dbg !827, !tbaa !132
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !828
  store i32 0, ptr @tracing, align 4, !dbg !829, !tbaa !132
  store i32 0, ptr @layout, align 4, !dbg !830, !tbaa !132
  call void @schedule(), !dbg !831
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.5), !dbg !832
  %27 = load i32, ptr @qpktcount, align 4, !dbg !833, !tbaa !132
  %28 = load i32, ptr @holdcount, align 4, !dbg !834, !tbaa !132
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %27, i32 noundef %28), !dbg !835
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.7), !dbg !836
  %31 = load i32, ptr @qpktcount, align 4, !dbg !837, !tbaa !132
  %32 = icmp eq i32 %31, 23263894, !dbg !839
  br i1 %32, label %33, label %38, !dbg !840

33:                                               ; preds = %0
  %34 = load i32, ptr @holdcount, align 4, !dbg !841, !tbaa !132
  %35 = icmp eq i32 %34, 9305557, !dbg !842
  br i1 %35, label %36, label %38, !dbg !843

36:                                               ; preds = %33
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str.8), !dbg !844
  store i32 0, ptr %3, align 4, !dbg !846, !tbaa !132
  br label %40, !dbg !847

38:                                               ; preds = %33, %0
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str.9), !dbg !848
  store i32 1, ptr %3, align 4, !dbg !850, !tbaa !132
  br label %40

40:                                               ; preds = %38, %36
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.10), !dbg !851
  %42 = load i32, ptr %3, align 4, !dbg !852, !tbaa !132
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !853
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !853
  ret i32 %42, !dbg !854
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { nounwind allocsize(0) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!109, !110, !111, !112, !113}
!llvm.ident = !{!114}
!llvm.errno.tbaa = !{!115}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "alphabet", scope: !2, file: !3, line: 86, type: !106, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !33, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/richards_benchmark.c", directory: ".", checksumkind: CSK_MD5, checksum: "00983277097b7c88449ee835a4aa57ac")
!4 = !{!5, !13, !31}
!5 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !6, size: 64)
!6 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "task", file: !3, line: 74, size: 448, elements: !7)
!7 = !{!8, !9, !11, !12, !25, !26, !30, !32}
!8 = !DIDerivedType(tag: DW_TAG_member, name: "t_link", scope: !6, file: !3, line: 76, baseType: !5, size: 64)
!9 = !DIDerivedType(tag: DW_TAG_member, name: "t_id", scope: !6, file: !3, line: 77, baseType: !10, size: 32, offset: 64)
!10 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!11 = !DIDerivedType(tag: DW_TAG_member, name: "t_pri", scope: !6, file: !3, line: 78, baseType: !10, size: 32, offset: 96)
!12 = !DIDerivedType(tag: DW_TAG_member, name: "t_wkq", scope: !6, file: !3, line: 79, baseType: !13, size: 64, offset: 128)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!14 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "packet", file: !3, line: 65, size: 192, elements: !15)
!15 = !{!16, !17, !18, !19, !20}
!16 = !DIDerivedType(tag: DW_TAG_member, name: "p_link", scope: !14, file: !3, line: 67, baseType: !13, size: 64)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "p_id", scope: !14, file: !3, line: 68, baseType: !10, size: 32, offset: 64)
!18 = !DIDerivedType(tag: DW_TAG_member, name: "p_kind", scope: !14, file: !3, line: 69, baseType: !10, size: 32, offset: 96)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "p_a1", scope: !14, file: !3, line: 70, baseType: !10, size: 32, offset: 128)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "p_a2", scope: !14, file: !3, line: 71, baseType: !21, size: 32, offset: 160)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 32, elements: !23)
!22 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!23 = !{!24}
!24 = !DISubrange(count: 4)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "t_state", scope: !6, file: !3, line: 80, baseType: !10, size: 32, offset: 192)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "t_fn", scope: !6, file: !3, line: 81, baseType: !27, size: 64, offset: 256)
!27 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !28, size: 64)
!28 = !DISubroutineType(types: !29)
!29 = !{!5, !13}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "t_v1", scope: !6, file: !3, line: 82, baseType: !31, size: 64, offset: 320)
!31 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "t_v2", scope: !6, file: !3, line: 83, baseType: !31, size: 64, offset: 384)
!33 = !{!0, !34, !39, !41, !43, !45, !47, !49, !54, !59, !64, !69, !74, !76, !81, !86, !91, !93, !98, !100, !102, !104}
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(name: "tasktab", scope: !2, file: !3, line: 87, type: !36, isLocal: false, isDefinition: true)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 704, elements: !37)
!37 = !{!38}
!38 = !DISubrange(count: 11)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(name: "tasklist", scope: !2, file: !3, line: 88, type: !5, isLocal: false, isDefinition: true)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "qpktcount", scope: !2, file: !3, line: 93, type: !10, isLocal: false, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(name: "holdcount", scope: !2, file: !3, line: 94, type: !10, isLocal: false, isDefinition: true)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(name: "tracing", scope: !2, file: !3, line: 95, type: !10, isLocal: false, isDefinition: true)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "layout", scope: !2, file: !3, line: 96, type: !10, isLocal: false, isDefinition: true)
!49 = !DIGlobalVariableExpression(var: !50, expr: !DIExpression())
!50 = distinct !DIGlobalVariable(scope: null, file: !3, line: 142, type: !51, isLocal: true, isDefinition: true)
!51 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 16, elements: !52)
!52 = !{!53}
!53 = !DISubrange(count: 2)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(scope: null, file: !3, line: 146, type: !56, isLocal: true, isDefinition: true)
!56 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 24, elements: !57)
!57 = !{!58}
!58 = !DISubrange(count: 3)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(scope: null, file: !3, line: 211, type: !61, isLocal: true, isDefinition: true)
!61 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 136, elements: !62)
!62 = !{!63}
!63 = !DISubrange(count: 17)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(scope: null, file: !3, line: 355, type: !66, isLocal: true, isDefinition: true)
!66 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 168, elements: !67)
!67 = !{!68}
!68 = !DISubrange(count: 21)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(scope: null, file: !3, line: 384, type: !71, isLocal: true, isDefinition: true)
!71 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 80, elements: !72)
!72 = !{!73}
!73 = !DISubrange(count: 10)
!74 = !DIGlobalVariableExpression(var: !75, expr: !DIExpression())
!75 = distinct !DIGlobalVariable(scope: null, file: !3, line: 391, type: !71, isLocal: true, isDefinition: true)
!76 = !DIGlobalVariableExpression(var: !77, expr: !DIExpression())
!77 = distinct !DIGlobalVariable(scope: null, file: !3, line: 393, type: !78, isLocal: true, isDefinition: true)
!78 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 264, elements: !79)
!79 = !{!80}
!80 = !DISubrange(count: 33)
!81 = !DIGlobalVariableExpression(var: !82, expr: !DIExpression())
!82 = distinct !DIGlobalVariable(scope: null, file: !3, line: 396, type: !83, isLocal: true, isDefinition: true)
!83 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 152, elements: !84)
!84 = !{!85}
!85 = !DISubrange(count: 19)
!86 = !DIGlobalVariableExpression(var: !87, expr: !DIExpression())
!87 = distinct !DIGlobalVariable(scope: null, file: !3, line: 398, type: !88, isLocal: true, isDefinition: true)
!88 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 64, elements: !89)
!89 = !{!90}
!90 = !DISubrange(count: 8)
!91 = !DIGlobalVariableExpression(var: !92, expr: !DIExpression())
!92 = distinct !DIGlobalVariable(scope: null, file: !3, line: 401, type: !71, isLocal: true, isDefinition: true)
!93 = !DIGlobalVariableExpression(var: !94, expr: !DIExpression())
!94 = distinct !DIGlobalVariable(scope: null, file: !3, line: 405, type: !95, isLocal: true, isDefinition: true)
!95 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 104, elements: !96)
!96 = !{!97}
!97 = !DISubrange(count: 13)
!98 = !DIGlobalVariableExpression(var: !99, expr: !DIExpression())
!99 = distinct !DIGlobalVariable(name: "tcb", scope: !2, file: !3, line: 89, type: !5, isLocal: false, isDefinition: true)
!100 = !DIGlobalVariableExpression(var: !101, expr: !DIExpression())
!101 = distinct !DIGlobalVariable(name: "taskid", scope: !2, file: !3, line: 90, type: !31, isLocal: false, isDefinition: true)
!102 = !DIGlobalVariableExpression(var: !103, expr: !DIExpression())
!103 = distinct !DIGlobalVariable(name: "v1", scope: !2, file: !3, line: 91, type: !31, isLocal: false, isDefinition: true)
!104 = !DIGlobalVariableExpression(var: !105, expr: !DIExpression())
!105 = distinct !DIGlobalVariable(name: "v2", scope: !2, file: !3, line: 92, type: !31, isLocal: false, isDefinition: true)
!106 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 224, elements: !107)
!107 = !{!108}
!108 = !DISubrange(count: 28)
!109 = !{i32 7, !"Dwarf Version", i32 5}
!110 = !{i32 2, !"Debug Info Version", i32 3}
!111 = !{i32 8, !"PIC Level", i32 2}
!112 = !{i32 7, !"PIE Level", i32 2}
!113 = !{i32 7, !"uwtable", i32 2}
!114 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!115 = !{!116, !117, i64 0}
!116 = !{!"__libc_errno", !117, i64 0}
!117 = !{!"int", !118, i64 0}
!118 = !{!"omnipotent char", !119, i64 0}
!119 = !{!"Simple C/C++ TBAA"}
!120 = distinct !DISubprogram(name: "createtask", scope: !3, file: !3, line: 100, type: !121, scopeLine: 107, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !123, keyInstructions: true)
!121 = !DISubroutineType(types: !122)
!122 = !{null, !10, !10, !13, !10, !27, !31, !31}
!123 = !{!124, !125, !126, !127, !128, !129, !130, !131}
!124 = !DILocalVariable(name: "id", arg: 1, scope: !120, file: !3, line: 100, type: !10)
!125 = !DILocalVariable(name: "pri", arg: 2, scope: !120, file: !3, line: 101, type: !10)
!126 = !DILocalVariable(name: "wkq", arg: 3, scope: !120, file: !3, line: 102, type: !13)
!127 = !DILocalVariable(name: "state", arg: 4, scope: !120, file: !3, line: 103, type: !10)
!128 = !DILocalVariable(name: "fn", arg: 5, scope: !120, file: !3, line: 104, type: !27)
!129 = !DILocalVariable(name: "v1", arg: 6, scope: !120, file: !3, line: 105, type: !31)
!130 = !DILocalVariable(name: "v2", arg: 7, scope: !120, file: !3, line: 106, type: !31)
!131 = !DILocalVariable(name: "t", scope: !120, file: !3, line: 108, type: !5)
!132 = !{!117, !117, i64 0}
!133 = !DILocation(line: 100, column: 21, scope: !120)
!134 = !DILocation(line: 101, column: 21, scope: !120)
!135 = !{!136, !136, i64 0}
!136 = !{!"p1 _ZTS6packet", !137, i64 0}
!137 = !{!"any pointer", !118, i64 0}
!138 = !DILocation(line: 102, column: 32, scope: !120)
!139 = !DILocation(line: 103, column: 21, scope: !120)
!140 = !{!137, !137, i64 0}
!141 = !DILocation(line: 104, column: 32, scope: !120)
!142 = !{!143, !143, i64 0}
!143 = !{!"long", !118, i64 0}
!144 = !DILocation(line: 105, column: 22, scope: !120)
!145 = !DILocation(line: 106, column: 22, scope: !120)
!146 = !DILocation(line: 108, column: 5, scope: !120)
!147 = !DILocation(line: 108, column: 18, scope: !120)
!148 = !DILocation(line: 108, column: 37, scope: !120, atomGroup: 1, atomRank: 2)
!149 = !DILocation(line: 108, column: 18, scope: !120, atomGroup: 1, atomRank: 1)
!150 = !{!151, !151, i64 0}
!151 = !{!"p1 _ZTS4task", !137, i64 0}
!152 = !DILocation(line: 110, column: 19, scope: !120, atomGroup: 2, atomRank: 2)
!153 = !DILocation(line: 110, column: 13, scope: !120)
!154 = !DILocation(line: 110, column: 5, scope: !120)
!155 = !DILocation(line: 110, column: 17, scope: !120, atomGroup: 2, atomRank: 1)
!156 = !DILocation(line: 111, column: 19, scope: !120, atomGroup: 3, atomRank: 2)
!157 = !DILocation(line: 111, column: 5, scope: !120)
!158 = !DILocation(line: 111, column: 8, scope: !120)
!159 = !DILocation(line: 111, column: 17, scope: !120, atomGroup: 3, atomRank: 1)
!160 = !{!161, !151, i64 0}
!161 = !{!"task", !151, i64 0, !117, i64 8, !117, i64 12, !136, i64 16, !117, i64 24, !137, i64 32, !143, i64 40, !143, i64 48}
!162 = !DILocation(line: 112, column: 19, scope: !120, atomGroup: 4, atomRank: 2)
!163 = !DILocation(line: 112, column: 5, scope: !120)
!164 = !DILocation(line: 112, column: 8, scope: !120)
!165 = !DILocation(line: 112, column: 17, scope: !120, atomGroup: 4, atomRank: 1)
!166 = !{!161, !117, i64 8}
!167 = !DILocation(line: 113, column: 19, scope: !120, atomGroup: 5, atomRank: 2)
!168 = !DILocation(line: 113, column: 5, scope: !120)
!169 = !DILocation(line: 113, column: 8, scope: !120)
!170 = !DILocation(line: 113, column: 17, scope: !120, atomGroup: 5, atomRank: 1)
!171 = !{!161, !117, i64 12}
!172 = !DILocation(line: 114, column: 19, scope: !120, atomGroup: 6, atomRank: 2)
!173 = !DILocation(line: 114, column: 5, scope: !120)
!174 = !DILocation(line: 114, column: 8, scope: !120)
!175 = !DILocation(line: 114, column: 17, scope: !120, atomGroup: 6, atomRank: 1)
!176 = !{!161, !136, i64 16}
!177 = !DILocation(line: 115, column: 19, scope: !120, atomGroup: 7, atomRank: 2)
!178 = !DILocation(line: 115, column: 5, scope: !120)
!179 = !DILocation(line: 115, column: 8, scope: !120)
!180 = !DILocation(line: 115, column: 17, scope: !120, atomGroup: 7, atomRank: 1)
!181 = !{!161, !117, i64 24}
!182 = !DILocation(line: 116, column: 19, scope: !120, atomGroup: 8, atomRank: 2)
!183 = !DILocation(line: 116, column: 5, scope: !120)
!184 = !DILocation(line: 116, column: 8, scope: !120)
!185 = !DILocation(line: 116, column: 17, scope: !120, atomGroup: 8, atomRank: 1)
!186 = !{!161, !137, i64 32}
!187 = !DILocation(line: 117, column: 19, scope: !120, atomGroup: 9, atomRank: 2)
!188 = !DILocation(line: 117, column: 5, scope: !120)
!189 = !DILocation(line: 117, column: 8, scope: !120)
!190 = !DILocation(line: 117, column: 17, scope: !120, atomGroup: 9, atomRank: 1)
!191 = !{!161, !143, i64 40}
!192 = !DILocation(line: 118, column: 19, scope: !120, atomGroup: 10, atomRank: 2)
!193 = !DILocation(line: 118, column: 5, scope: !120)
!194 = !DILocation(line: 118, column: 8, scope: !120)
!195 = !DILocation(line: 118, column: 17, scope: !120, atomGroup: 10, atomRank: 1)
!196 = !{!161, !143, i64 48}
!197 = !DILocation(line: 119, column: 19, scope: !120, atomGroup: 11, atomRank: 2)
!198 = !DILocation(line: 119, column: 17, scope: !120, atomGroup: 11, atomRank: 1)
!199 = !DILocation(line: 120, column: 1, scope: !120)
!200 = !DILocation(line: 120, column: 1, scope: !120, atomGroup: 12, atomRank: 1)
!201 = !DISubprogram(name: "malloc", scope: !202, file: !202, line: 676, type: !203, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!202 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!203 = !DISubroutineType(types: !204)
!204 = !{!205, !206}
!205 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!206 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !207, line: 18, baseType: !208)
!207 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!208 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!209 = distinct !DISubprogram(name: "pkt", scope: !3, file: !3, line: 122, type: !210, scopeLine: 123, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !212, keyInstructions: true)
!210 = !DISubroutineType(types: !211)
!211 = !{!13, !13, !10, !10}
!212 = !{!213, !214, !215, !216, !217}
!213 = !DILocalVariable(name: "link", arg: 1, scope: !209, file: !3, line: 122, type: !13)
!214 = !DILocalVariable(name: "id", arg: 2, scope: !209, file: !3, line: 122, type: !10)
!215 = !DILocalVariable(name: "kind", arg: 3, scope: !209, file: !3, line: 122, type: !10)
!216 = !DILocalVariable(name: "i", scope: !209, file: !3, line: 124, type: !10)
!217 = !DILocalVariable(name: "p", scope: !209, file: !3, line: 125, type: !13)
!218 = !DILocation(line: 122, column: 35, scope: !209)
!219 = !DILocation(line: 122, column: 45, scope: !209)
!220 = !DILocation(line: 122, column: 53, scope: !209)
!221 = !DILocation(line: 124, column: 5, scope: !209)
!222 = !DILocation(line: 124, column: 9, scope: !209)
!223 = !DILocation(line: 125, column: 5, scope: !209)
!224 = !DILocation(line: 125, column: 20, scope: !209)
!225 = !DILocation(line: 125, column: 41, scope: !209, atomGroup: 1, atomRank: 2)
!226 = !DILocation(line: 125, column: 20, scope: !209, atomGroup: 1, atomRank: 1)
!227 = !DILocation(line: 127, column: 11, scope: !228, atomGroup: 2, atomRank: 1)
!228 = distinct !DILexicalBlock(scope: !209, file: !3, line: 127, column: 5)
!229 = !DILocation(line: 127, column: 10, scope: !228)
!230 = !DILocation(line: 127, column: 15, scope: !231)
!231 = distinct !DILexicalBlock(scope: !228, file: !3, line: 127, column: 5)
!232 = !DILocation(line: 127, column: 16, scope: !231, atomGroup: 3, atomRank: 1)
!233 = !DILocation(line: 127, column: 5, scope: !228, atomGroup: 4, atomRank: 1)
!234 = !DILocation(line: 128, column: 9, scope: !231)
!235 = !DILocation(line: 128, column: 12, scope: !231)
!236 = !DILocation(line: 128, column: 17, scope: !231)
!237 = !DILocation(line: 128, column: 20, scope: !231, atomGroup: 5, atomRank: 1)
!238 = !{!118, !118, i64 0}
!239 = !DILocation(line: 128, column: 9, scope: !231, atomGroup: 7, atomRank: 1)
!240 = !DILocation(line: 127, column: 28, scope: !231)
!241 = !DILocation(line: 127, column: 28, scope: !231, atomGroup: 6, atomRank: 2)
!242 = !DILocation(line: 127, column: 28, scope: !231, atomGroup: 6, atomRank: 1)
!243 = !DILocation(line: 127, column: 5, scope: !231)
!244 = distinct !{!244, !245, !246, !247}
!245 = !DILocation(line: 127, column: 5, scope: !228)
!246 = !DILocation(line: 128, column: 22, scope: !228)
!247 = !{!"llvm.loop.mustprogress"}
!248 = !DILocation(line: 130, column: 17, scope: !209, atomGroup: 8, atomRank: 2)
!249 = !DILocation(line: 130, column: 5, scope: !209)
!250 = !DILocation(line: 130, column: 8, scope: !209)
!251 = !DILocation(line: 130, column: 15, scope: !209, atomGroup: 8, atomRank: 1)
!252 = !{!253, !136, i64 0}
!253 = !{!"packet", !136, i64 0, !117, i64 8, !117, i64 12, !117, i64 16, !118, i64 20}
!254 = !DILocation(line: 131, column: 15, scope: !209, atomGroup: 9, atomRank: 2)
!255 = !DILocation(line: 131, column: 5, scope: !209)
!256 = !DILocation(line: 131, column: 8, scope: !209)
!257 = !DILocation(line: 131, column: 13, scope: !209, atomGroup: 9, atomRank: 1)
!258 = !{!253, !117, i64 8}
!259 = !DILocation(line: 132, column: 17, scope: !209, atomGroup: 10, atomRank: 2)
!260 = !DILocation(line: 132, column: 5, scope: !209)
!261 = !DILocation(line: 132, column: 8, scope: !209)
!262 = !DILocation(line: 132, column: 15, scope: !209, atomGroup: 10, atomRank: 1)
!263 = !{!253, !117, i64 12}
!264 = !DILocation(line: 133, column: 5, scope: !209)
!265 = !DILocation(line: 133, column: 8, scope: !209)
!266 = !DILocation(line: 133, column: 13, scope: !209, atomGroup: 11, atomRank: 1)
!267 = !{!253, !117, i64 16}
!268 = !DILocation(line: 135, column: 13, scope: !209, atomGroup: 13, atomRank: 2)
!269 = !DILocation(line: 136, column: 1, scope: !209)
!270 = !DILocation(line: 135, column: 5, scope: !209, atomGroup: 13, atomRank: 1)
!271 = distinct !DISubprogram(name: "trace", scope: !3, file: !3, line: 138, type: !272, scopeLine: 139, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !274, keyInstructions: true)
!272 = !DISubroutineType(types: !273)
!273 = !{null, !22}
!274 = !{!275}
!275 = !DILocalVariable(name: "a", arg: 1, scope: !271, file: !3, line: 138, type: !22)
!276 = !DILocation(line: 138, column: 17, scope: !271)
!277 = !DILocation(line: 140, column: 9, scope: !278)
!278 = distinct !DILexicalBlock(scope: !271, file: !3, line: 140, column: 9)
!279 = !DILocation(line: 140, column: 9, scope: !278, atomGroup: 1, atomRank: 2)
!280 = !DILocation(line: 140, column: 9, scope: !278, atomGroup: 1, atomRank: 1)
!281 = !DILocation(line: 140, column: 18, scope: !278, atomGroup: 2, atomRank: 2)
!282 = !DILocation(line: 140, column: 18, scope: !278, atomGroup: 2, atomRank: 1)
!283 = !DILocation(line: 142, column: 9, scope: !284)
!284 = distinct !DILexicalBlock(scope: !278, file: !3, line: 141, column: 4)
!285 = !DILocation(line: 143, column: 16, scope: !284, atomGroup: 3, atomRank: 1)
!286 = !DILocation(line: 144, column: 5, scope: !284)
!287 = !DILocation(line: 146, column: 18, scope: !271)
!288 = !DILocation(line: 146, column: 5, scope: !271)
!289 = !DILocation(line: 147, column: 1, scope: !271, atomGroup: 4, atomRank: 1)
!290 = !DISubprogram(name: "printf", scope: !291, file: !291, line: 370, type: !292, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!291 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!292 = !DISubroutineType(types: !293)
!293 = !{!10, !294, null}
!294 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !295)
!295 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !296, size: 64)
!296 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !22)
!297 = distinct !DISubprogram(name: "schedule", scope: !3, file: !3, line: 149, type: !298, scopeLine: 150, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !300, keyInstructions: true)
!298 = !DISubroutineType(types: !299)
!299 = !{null}
!300 = !{!301, !303}
!301 = !DILocalVariable(name: "pkt", scope: !302, file: !3, line: 153, type: !13)
!302 = distinct !DILexicalBlock(scope: !297, file: !3, line: 152, column: 5)
!303 = !DILocalVariable(name: "newtcb", scope: !302, file: !3, line: 154, type: !5)
!304 = !DILocation(line: 151, column: 5, scope: !297)
!305 = !DILocation(line: 151, column: 13, scope: !297)
!306 = !DILocation(line: 151, column: 17, scope: !297, atomGroup: 1, atomRank: 1)
!307 = !DILocation(line: 151, column: 5, scope: !297, atomGroup: 2, atomRank: 1)
!308 = !DILocation(line: 153, column: 9, scope: !302)
!309 = !DILocation(line: 153, column: 24, scope: !302)
!310 = !DILocation(line: 154, column: 9, scope: !302)
!311 = !DILocation(line: 154, column: 22, scope: !302)
!312 = !DILocation(line: 156, column: 12, scope: !302, atomGroup: 3, atomRank: 1)
!313 = !DILocation(line: 158, column: 18, scope: !302)
!314 = !DILocation(line: 158, column: 23, scope: !302)
!315 = !DILocation(line: 158, column: 23, scope: !302, atomGroup: 4, atomRank: 2)
!316 = !DILocation(line: 158, column: 9, scope: !302, atomGroup: 4, atomRank: 1)
!317 = !DILocation(line: 161, column: 23, scope: !318)
!318 = distinct !DILexicalBlock(scope: !302, file: !3, line: 159, column: 9)
!319 = !DILocation(line: 161, column: 28, scope: !318)
!320 = !DILocation(line: 161, column: 28, scope: !318, atomGroup: 5, atomRank: 2)
!321 = !DILocation(line: 161, column: 21, scope: !318, atomGroup: 5, atomRank: 1)
!322 = !DILocation(line: 162, column: 30, scope: !318)
!323 = !DILocation(line: 162, column: 35, scope: !318)
!324 = !DILocation(line: 162, column: 35, scope: !318, atomGroup: 6, atomRank: 2)
!325 = !DILocation(line: 162, column: 17, scope: !318)
!326 = !DILocation(line: 162, column: 22, scope: !318)
!327 = !DILocation(line: 162, column: 28, scope: !318, atomGroup: 6, atomRank: 1)
!328 = !DILocation(line: 163, column: 32, scope: !318)
!329 = !DILocation(line: 163, column: 37, scope: !318)
!330 = !DILocation(line: 163, column: 43, scope: !318)
!331 = !DILocation(line: 163, column: 32, scope: !318, atomGroup: 7, atomRank: 2)
!332 = !DILocation(line: 163, column: 17, scope: !318)
!333 = !DILocation(line: 163, column: 22, scope: !318)
!334 = !DILocation(line: 163, column: 30, scope: !318, atomGroup: 7, atomRank: 1)
!335 = !DILocation(line: 167, column: 26, scope: !318)
!336 = !DILocation(line: 167, column: 31, scope: !318)
!337 = !DILocation(line: 167, column: 31, scope: !318, atomGroup: 8, atomRank: 3)
!338 = !DILocation(line: 167, column: 26, scope: !318, atomGroup: 8, atomRank: 2)
!339 = !DILocation(line: 167, column: 24, scope: !318, atomGroup: 8, atomRank: 1)
!340 = !DILocation(line: 168, column: 22, scope: !318)
!341 = !DILocation(line: 168, column: 27, scope: !318)
!342 = !DILocation(line: 168, column: 27, scope: !318, atomGroup: 9, atomRank: 2)
!343 = !DILocation(line: 168, column: 20, scope: !318, atomGroup: 9, atomRank: 1)
!344 = !DILocation(line: 169, column: 22, scope: !318)
!345 = !DILocation(line: 169, column: 27, scope: !318)
!346 = !DILocation(line: 169, column: 27, scope: !318, atomGroup: 10, atomRank: 2)
!347 = !DILocation(line: 169, column: 20, scope: !318, atomGroup: 10, atomRank: 1)
!348 = !DILocation(line: 170, column: 21, scope: !349)
!349 = distinct !DILexicalBlock(scope: !318, file: !3, line: 170, column: 21)
!350 = !DILocation(line: 170, column: 28, scope: !349, atomGroup: 11, atomRank: 2)
!351 = !DILocation(line: 170, column: 28, scope: !349, atomGroup: 11, atomRank: 1)
!352 = !DILocation(line: 170, column: 42, scope: !349)
!353 = !DILocation(line: 170, column: 48, scope: !349)
!354 = !DILocation(line: 170, column: 36, scope: !349)
!355 = !DILocation(line: 172, column: 29, scope: !318)
!356 = !DILocation(line: 172, column: 34, scope: !318)
!357 = !DILocation(line: 172, column: 41, scope: !318)
!358 = !DILocation(line: 172, column: 26, scope: !318, atomGroup: 12, atomRank: 2)
!359 = !DILocation(line: 172, column: 24, scope: !318, atomGroup: 12, atomRank: 1)
!360 = !DILocation(line: 173, column: 29, scope: !318, atomGroup: 13, atomRank: 2)
!361 = !DILocation(line: 173, column: 17, scope: !318)
!362 = !DILocation(line: 173, column: 22, scope: !318)
!363 = !DILocation(line: 173, column: 27, scope: !318, atomGroup: 13, atomRank: 1)
!364 = !DILocation(line: 174, column: 29, scope: !318, atomGroup: 14, atomRank: 2)
!365 = !DILocation(line: 174, column: 17, scope: !318)
!366 = !DILocation(line: 174, column: 22, scope: !318)
!367 = !DILocation(line: 174, column: 27, scope: !318, atomGroup: 14, atomRank: 1)
!368 = !DILocation(line: 175, column: 23, scope: !318, atomGroup: 15, atomRank: 2)
!369 = !DILocation(line: 175, column: 21, scope: !318, atomGroup: 15, atomRank: 1)
!370 = !DILocation(line: 176, column: 17, scope: !318, atomGroup: 16, atomRank: 1)
!371 = !DILocation(line: 183, column: 23, scope: !318)
!372 = !DILocation(line: 183, column: 28, scope: !318)
!373 = !DILocation(line: 183, column: 28, scope: !318, atomGroup: 17, atomRank: 2)
!374 = !DILocation(line: 183, column: 21, scope: !318, atomGroup: 17, atomRank: 1)
!375 = !DILocation(line: 184, column: 17, scope: !318, atomGroup: 18, atomRank: 1)
!376 = !DILocation(line: 187, column: 17, scope: !318, atomGroup: 19, atomRank: 1)
!377 = !DILocation(line: 189, column: 5, scope: !297)
!378 = distinct !{!378, !304, !377, !247}
!379 = !DILocation(line: 190, column: 1, scope: !297, atomGroup: 20, atomRank: 1)
!380 = distinct !DISubprogram(name: "Wait", scope: !3, file: !3, line: 192, type: !381, scopeLine: 193, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!381 = !DISubroutineType(types: !382)
!382 = !{!5}
!383 = !DILocation(line: 194, column: 5, scope: !380)
!384 = !DILocation(line: 194, column: 10, scope: !380)
!385 = !DILocation(line: 194, column: 18, scope: !380)
!386 = !DILocation(line: 194, column: 18, scope: !380, atomGroup: 1, atomRank: 2)
!387 = !DILocation(line: 194, column: 18, scope: !380, atomGroup: 1, atomRank: 1)
!388 = !DILocation(line: 195, column: 13, scope: !380, atomGroup: 2, atomRank: 2)
!389 = !DILocation(line: 195, column: 5, scope: !380, atomGroup: 2, atomRank: 1)
!390 = distinct !DISubprogram(name: "holdself", scope: !3, file: !3, line: 198, type: !381, scopeLine: 199, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!391 = !DILocation(line: 200, column: 5, scope: !390)
!392 = !DILocation(line: 200, column: 5, scope: !390, atomGroup: 1, atomRank: 2)
!393 = !DILocation(line: 200, column: 5, scope: !390, atomGroup: 1, atomRank: 1)
!394 = !DILocation(line: 201, column: 5, scope: !390)
!395 = !DILocation(line: 201, column: 10, scope: !390)
!396 = !DILocation(line: 201, column: 18, scope: !390)
!397 = !DILocation(line: 201, column: 18, scope: !390, atomGroup: 2, atomRank: 2)
!398 = !DILocation(line: 201, column: 18, scope: !390, atomGroup: 2, atomRank: 1)
!399 = !DILocation(line: 202, column: 13, scope: !390)
!400 = !DILocation(line: 202, column: 18, scope: !390)
!401 = !DILocation(line: 202, column: 18, scope: !390, atomGroup: 3, atomRank: 2)
!402 = !DILocation(line: 202, column: 5, scope: !390, atomGroup: 3, atomRank: 1)
!403 = distinct !DISubprogram(name: "findtcb", scope: !3, file: !3, line: 205, type: !404, scopeLine: 206, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !406, keyInstructions: true)
!404 = !DISubroutineType(types: !405)
!405 = !{!5, !10}
!406 = !{!407, !408}
!407 = !DILocalVariable(name: "id", arg: 1, scope: !403, file: !3, line: 205, type: !10)
!408 = !DILocalVariable(name: "t", scope: !403, file: !3, line: 207, type: !5)
!409 = !DILocation(line: 205, column: 26, scope: !403)
!410 = !DILocation(line: 207, column: 5, scope: !403)
!411 = !DILocation(line: 207, column: 18, scope: !403)
!412 = !DILocation(line: 207, column: 18, scope: !403, atomGroup: 1, atomRank: 1)
!413 = !DILocation(line: 209, column: 12, scope: !414)
!414 = distinct !DILexicalBlock(scope: !403, file: !3, line: 209, column: 9)
!415 = !DILocation(line: 209, column: 10, scope: !414, atomGroup: 2, atomRank: 2)
!416 = !DILocation(line: 209, column: 15, scope: !414, atomGroup: 2, atomRank: 1)
!417 = !DILocation(line: 209, column: 18, scope: !414)
!418 = !DILocation(line: 209, column: 20, scope: !414, atomGroup: 3, atomRank: 2)
!419 = !DILocation(line: 209, column: 15, scope: !414, atomGroup: 3, atomRank: 1)
!420 = !DILocation(line: 210, column: 17, scope: !414)
!421 = !DILocation(line: 210, column: 9, scope: !414)
!422 = !DILocation(line: 210, column: 9, scope: !414, atomGroup: 4, atomRank: 2)
!423 = !DILocation(line: 210, column: 7, scope: !414, atomGroup: 4, atomRank: 1)
!424 = !DILocation(line: 210, column: 5, scope: !414)
!425 = !DILocation(line: 211, column: 9, scope: !426)
!426 = distinct !DILexicalBlock(scope: !403, file: !3, line: 211, column: 9)
!427 = !DILocation(line: 211, column: 10, scope: !426, atomGroup: 5, atomRank: 2)
!428 = !DILocation(line: 211, column: 10, scope: !426, atomGroup: 5, atomRank: 1)
!429 = !DILocation(line: 211, column: 44, scope: !426)
!430 = !DILocation(line: 211, column: 15, scope: !426)
!431 = !DILocation(line: 212, column: 12, scope: !403, atomGroup: 7, atomRank: 2)
!432 = !DILocation(line: 213, column: 1, scope: !403)
!433 = !DILocation(line: 212, column: 5, scope: !403, atomGroup: 7, atomRank: 1)
!434 = distinct !DISubprogram(name: "release", scope: !3, file: !3, line: 215, type: !404, scopeLine: 216, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !435, keyInstructions: true)
!435 = !{!436, !437}
!436 = !DILocalVariable(name: "id", arg: 1, scope: !434, file: !3, line: 215, type: !10)
!437 = !DILocalVariable(name: "t", scope: !434, file: !3, line: 217, type: !5)
!438 = !DILocation(line: 215, column: 26, scope: !434)
!439 = !DILocation(line: 217, column: 5, scope: !434)
!440 = !DILocation(line: 217, column: 18, scope: !434)
!441 = !DILocation(line: 219, column: 17, scope: !434)
!442 = !DILocation(line: 219, column: 9, scope: !434, atomGroup: 1, atomRank: 2)
!443 = !DILocation(line: 219, column: 7, scope: !434, atomGroup: 1, atomRank: 1)
!444 = !DILocation(line: 220, column: 10, scope: !445)
!445 = distinct !DILexicalBlock(scope: !434, file: !3, line: 220, column: 10)
!446 = !DILocation(line: 220, column: 11, scope: !445, atomGroup: 2, atomRank: 2)
!447 = !DILocation(line: 220, column: 11, scope: !445, atomGroup: 2, atomRank: 1)
!448 = !DILocation(line: 220, column: 17, scope: !445, atomGroup: 3, atomRank: 1)
!449 = !DILocation(line: 222, column: 5, scope: !434)
!450 = !DILocation(line: 222, column: 8, scope: !434)
!451 = !DILocation(line: 222, column: 16, scope: !434)
!452 = !DILocation(line: 222, column: 16, scope: !434, atomGroup: 4, atomRank: 2)
!453 = !DILocation(line: 222, column: 16, scope: !434, atomGroup: 4, atomRank: 1)
!454 = !DILocation(line: 223, column: 10, scope: !455)
!455 = distinct !DILexicalBlock(scope: !434, file: !3, line: 223, column: 10)
!456 = !DILocation(line: 223, column: 13, scope: !455)
!457 = !DILocation(line: 223, column: 21, scope: !455)
!458 = !DILocation(line: 223, column: 26, scope: !455)
!459 = !DILocation(line: 223, column: 19, scope: !455, atomGroup: 5, atomRank: 2)
!460 = !DILocation(line: 223, column: 19, scope: !455, atomGroup: 5, atomRank: 1)
!461 = !DILocation(line: 223, column: 42, scope: !455, atomGroup: 6, atomRank: 2)
!462 = !DILocation(line: 223, column: 34, scope: !455, atomGroup: 6, atomRank: 1)
!463 = !DILocation(line: 225, column: 13, scope: !434, atomGroup: 7, atomRank: 2)
!464 = !DILocation(line: 225, column: 5, scope: !434, atomGroup: 7, atomRank: 1)
!465 = !DILocation(line: 226, column: 1, scope: !434)
!466 = !DILocation(line: 226, column: 1, scope: !434, atomGroup: 8, atomRank: 2)
!467 = !DILocation(line: 226, column: 1, scope: !434, atomGroup: 8, atomRank: 1)
!468 = distinct !DISubprogram(name: "qpkt", scope: !3, file: !3, line: 229, type: !28, scopeLine: 230, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !469, keyInstructions: true)
!469 = !{!470, !471}
!470 = !DILocalVariable(name: "pkt", arg: 1, scope: !468, file: !3, line: 229, type: !13)
!471 = !DILocalVariable(name: "t", scope: !468, file: !3, line: 231, type: !5)
!472 = !DILocation(line: 229, column: 34, scope: !468)
!473 = !DILocation(line: 231, column: 5, scope: !468)
!474 = !DILocation(line: 231, column: 18, scope: !468)
!475 = !DILocation(line: 233, column: 17, scope: !468)
!476 = !DILocation(line: 233, column: 22, scope: !468)
!477 = !DILocation(line: 233, column: 9, scope: !468, atomGroup: 1, atomRank: 2)
!478 = !DILocation(line: 233, column: 7, scope: !468, atomGroup: 1, atomRank: 1)
!479 = !DILocation(line: 234, column: 9, scope: !480)
!480 = distinct !DILexicalBlock(scope: !468, file: !3, line: 234, column: 9)
!481 = !DILocation(line: 234, column: 10, scope: !480, atomGroup: 2, atomRank: 2)
!482 = !DILocation(line: 234, column: 10, scope: !480, atomGroup: 2, atomRank: 1)
!483 = !DILocation(line: 234, column: 23, scope: !480, atomGroup: 3, atomRank: 2)
!484 = !DILocation(line: 234, column: 15, scope: !480, atomGroup: 3, atomRank: 1)
!485 = !DILocation(line: 236, column: 14, scope: !468)
!486 = !DILocation(line: 236, column: 14, scope: !468, atomGroup: 4, atomRank: 2)
!487 = !DILocation(line: 236, column: 14, scope: !468, atomGroup: 4, atomRank: 1)
!488 = !DILocation(line: 238, column: 5, scope: !468)
!489 = !DILocation(line: 238, column: 10, scope: !468)
!490 = !DILocation(line: 238, column: 17, scope: !468, atomGroup: 5, atomRank: 1)
!491 = !DILocation(line: 239, column: 17, scope: !468, atomGroup: 6, atomRank: 3)
!492 = !DILocation(line: 239, column: 17, scope: !468, atomGroup: 6, atomRank: 2)
!493 = !DILocation(line: 239, column: 5, scope: !468)
!494 = !DILocation(line: 239, column: 10, scope: !468)
!495 = !DILocation(line: 239, column: 15, scope: !468, atomGroup: 6, atomRank: 1)
!496 = !DILocation(line: 241, column: 8, scope: !497)
!497 = distinct !DILexicalBlock(scope: !468, file: !3, line: 241, column: 8)
!498 = !DILocation(line: 241, column: 11, scope: !497)
!499 = !DILocation(line: 241, column: 16, scope: !497, atomGroup: 7, atomRank: 2)
!500 = !DILocation(line: 241, column: 16, scope: !497, atomGroup: 7, atomRank: 1)
!501 = !DILocation(line: 243, column: 20, scope: !502, atomGroup: 8, atomRank: 2)
!502 = distinct !DILexicalBlock(scope: !497, file: !3, line: 242, column: 5)
!503 = !DILocation(line: 243, column: 9, scope: !502)
!504 = !DILocation(line: 243, column: 12, scope: !502)
!505 = !DILocation(line: 243, column: 18, scope: !502, atomGroup: 8, atomRank: 1)
!506 = !DILocation(line: 244, column: 9, scope: !502)
!507 = !DILocation(line: 244, column: 12, scope: !502)
!508 = !DILocation(line: 244, column: 20, scope: !502)
!509 = !DILocation(line: 244, column: 20, scope: !502, atomGroup: 9, atomRank: 2)
!510 = !DILocation(line: 244, column: 20, scope: !502, atomGroup: 9, atomRank: 1)
!511 = !DILocation(line: 245, column: 13, scope: !512)
!512 = distinct !DILexicalBlock(scope: !502, file: !3, line: 245, column: 13)
!513 = !DILocation(line: 245, column: 16, scope: !512)
!514 = !DILocation(line: 245, column: 24, scope: !512)
!515 = !DILocation(line: 245, column: 29, scope: !512)
!516 = !DILocation(line: 245, column: 22, scope: !512, atomGroup: 10, atomRank: 2)
!517 = !DILocation(line: 245, column: 22, scope: !512, atomGroup: 10, atomRank: 1)
!518 = !DILocation(line: 245, column: 44, scope: !512, atomGroup: 11, atomRank: 2)
!519 = !DILocation(line: 245, column: 36, scope: !512, atomGroup: 11, atomRank: 1)
!520 = !DILocation(line: 246, column: 5, scope: !502)
!521 = !DILocation(line: 249, column: 16, scope: !522)
!522 = distinct !DILexicalBlock(scope: !497, file: !3, line: 248, column: 5)
!523 = !DILocation(line: 249, column: 40, scope: !522)
!524 = !DILocation(line: 249, column: 43, scope: !522)
!525 = !DILocation(line: 249, column: 9, scope: !522)
!526 = !DILocation(line: 252, column: 13, scope: !468, atomGroup: 12, atomRank: 2)
!527 = !DILocation(line: 252, column: 5, scope: !468, atomGroup: 12, atomRank: 1)
!528 = !DILocation(line: 253, column: 1, scope: !468)
!529 = !DILocation(line: 253, column: 1, scope: !468, atomGroup: 13, atomRank: 2)
!530 = !DILocation(line: 253, column: 1, scope: !468, atomGroup: 13, atomRank: 1)
!531 = distinct !DISubprogram(name: "append", scope: !3, file: !3, line: 341, type: !532, scopeLine: 342, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !534, keyInstructions: true)
!532 = !DISubroutineType(types: !533)
!533 = !{null, !13, !13}
!534 = !{!535, !536}
!535 = !DILocalVariable(name: "pkt", arg: 1, scope: !531, file: !3, line: 341, type: !13)
!536 = !DILocalVariable(name: "ptr", arg: 2, scope: !531, file: !3, line: 341, type: !13)
!537 = !DILocation(line: 341, column: 28, scope: !531)
!538 = !DILocation(line: 341, column: 48, scope: !531)
!539 = !DILocation(line: 343, column: 5, scope: !531)
!540 = !DILocation(line: 343, column: 10, scope: !531)
!541 = !DILocation(line: 343, column: 17, scope: !531, atomGroup: 1, atomRank: 1)
!542 = !DILocation(line: 345, column: 5, scope: !531)
!543 = !DILocation(line: 345, column: 13, scope: !531)
!544 = !DILocation(line: 345, column: 18, scope: !531)
!545 = !DILocation(line: 345, column: 5, scope: !531, atomGroup: 2, atomRank: 1)
!546 = !DILocation(line: 345, column: 5, scope: !531, atomGroup: 3, atomRank: 1)
!547 = !DILocation(line: 345, column: 33, scope: !531)
!548 = !DILocation(line: 345, column: 38, scope: !531)
!549 = !DILocation(line: 345, column: 38, scope: !531, atomGroup: 4, atomRank: 2)
!550 = !DILocation(line: 345, column: 31, scope: !531, atomGroup: 4, atomRank: 1)
!551 = distinct !{!551, !542, !548, !247}
!552 = !DILocation(line: 347, column: 19, scope: !531, atomGroup: 5, atomRank: 2)
!553 = !DILocation(line: 347, column: 5, scope: !531)
!554 = !DILocation(line: 347, column: 10, scope: !531)
!555 = !DILocation(line: 347, column: 17, scope: !531, atomGroup: 5, atomRank: 1)
!556 = !DILocation(line: 348, column: 1, scope: !531, atomGroup: 6, atomRank: 1)
!557 = distinct !DISubprogram(name: "idlefn", scope: !3, file: !3, line: 255, type: !28, scopeLine: 256, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !558, keyInstructions: true)
!558 = !{!559}
!559 = !DILocalVariable(name: "pkt", arg: 1, scope: !557, file: !3, line: 255, type: !13)
!560 = !DILocation(line: 255, column: 36, scope: !557)
!561 = !DILocation(line: 257, column: 5, scope: !557)
!562 = !DILocation(line: 257, column: 5, scope: !557, atomGroup: 1, atomRank: 2)
!563 = !DILocation(line: 257, column: 5, scope: !557, atomGroup: 1, atomRank: 1)
!564 = !DILocation(line: 258, column: 10, scope: !565)
!565 = distinct !DILexicalBlock(scope: !557, file: !3, line: 258, column: 10)
!566 = !DILocation(line: 258, column: 12, scope: !565, atomGroup: 2, atomRank: 2)
!567 = !DILocation(line: 258, column: 12, scope: !565, atomGroup: 2, atomRank: 1)
!568 = !DILocation(line: 258, column: 27, scope: !565, atomGroup: 3, atomRank: 2)
!569 = !DILocation(line: 258, column: 18, scope: !565, atomGroup: 3, atomRank: 1)
!570 = !DILocation(line: 260, column: 11, scope: !571)
!571 = distinct !DILexicalBlock(scope: !557, file: !3, line: 260, column: 10)
!572 = !DILocation(line: 260, column: 13, scope: !571)
!573 = !DILocation(line: 260, column: 17, scope: !571, atomGroup: 4, atomRank: 2)
!574 = !DILocation(line: 260, column: 17, scope: !571, atomGroup: 4, atomRank: 1)
!575 = !DILocation(line: 262, column: 16, scope: !576)
!576 = distinct !DILexicalBlock(scope: !571, file: !3, line: 261, column: 5)
!577 = !DILocation(line: 262, column: 18, scope: !576)
!578 = !DILocation(line: 262, column: 23, scope: !576, atomGroup: 5, atomRank: 2)
!579 = !DILocation(line: 262, column: 12, scope: !576, atomGroup: 5, atomRank: 1)
!580 = !DILocation(line: 263, column: 18, scope: !576, atomGroup: 6, atomRank: 2)
!581 = !DILocation(line: 263, column: 9, scope: !576, atomGroup: 6, atomRank: 1)
!582 = !DILocation(line: 267, column: 17, scope: !583)
!583 = distinct !DILexicalBlock(scope: !571, file: !3, line: 266, column: 5)
!584 = !DILocation(line: 267, column: 19, scope: !583)
!585 = !DILocation(line: 267, column: 24, scope: !583)
!586 = !DILocation(line: 267, column: 34, scope: !583, atomGroup: 7, atomRank: 2)
!587 = !DILocation(line: 267, column: 12, scope: !583, atomGroup: 7, atomRank: 1)
!588 = !DILocation(line: 268, column: 18, scope: !583, atomGroup: 8, atomRank: 2)
!589 = !DILocation(line: 268, column: 9, scope: !583, atomGroup: 8, atomRank: 1)
!590 = !DILocation(line: 270, column: 1, scope: !557, atomGroup: 9, atomRank: 2)
!591 = !DILocation(line: 270, column: 1, scope: !557, atomGroup: 9, atomRank: 1)
!592 = distinct !DISubprogram(name: "workfn", scope: !3, file: !3, line: 272, type: !28, scopeLine: 273, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !593, keyInstructions: true)
!593 = !{!594, !595}
!594 = !DILocalVariable(name: "pkt", arg: 1, scope: !592, file: !3, line: 272, type: !13)
!595 = !DILocalVariable(name: "i", scope: !596, file: !3, line: 277, type: !10)
!596 = distinct !DILexicalBlock(scope: !597, file: !3, line: 276, column: 5)
!597 = distinct !DILexicalBlock(scope: !592, file: !3, line: 274, column: 10)
!598 = !DILocation(line: 272, column: 36, scope: !592)
!599 = !DILocation(line: 274, column: 10, scope: !597)
!600 = !DILocation(line: 274, column: 13, scope: !597, atomGroup: 1, atomRank: 2)
!601 = !DILocation(line: 274, column: 13, scope: !597, atomGroup: 1, atomRank: 1)
!602 = !DILocation(line: 274, column: 28, scope: !597, atomGroup: 2, atomRank: 2)
!603 = !DILocation(line: 274, column: 19, scope: !597, atomGroup: 2, atomRank: 1)
!604 = !DILocation(line: 277, column: 9, scope: !596)
!605 = !DILocation(line: 277, column: 13, scope: !596)
!606 = !DILocation(line: 279, column: 40, scope: !596)
!607 = !DILocation(line: 279, column: 38, scope: !596, atomGroup: 3, atomRank: 2)
!608 = !DILocation(line: 279, column: 12, scope: !596, atomGroup: 3, atomRank: 1)
!609 = !DILocation(line: 280, column: 21, scope: !596, atomGroup: 4, atomRank: 3)
!610 = !DILocation(line: 280, column: 21, scope: !596, atomGroup: 4, atomRank: 2)
!611 = !DILocation(line: 280, column: 9, scope: !596)
!612 = !DILocation(line: 280, column: 14, scope: !596)
!613 = !DILocation(line: 280, column: 19, scope: !596, atomGroup: 4, atomRank: 1)
!614 = !DILocation(line: 282, column: 9, scope: !596)
!615 = !DILocation(line: 282, column: 14, scope: !596)
!616 = !DILocation(line: 282, column: 19, scope: !596, atomGroup: 5, atomRank: 1)
!617 = !DILocation(line: 283, column: 15, scope: !618, atomGroup: 6, atomRank: 1)
!618 = distinct !DILexicalBlock(scope: !596, file: !3, line: 283, column: 9)
!619 = !DILocation(line: 283, column: 14, scope: !618)
!620 = !DILocation(line: 283, column: 19, scope: !621)
!621 = distinct !DILexicalBlock(scope: !618, file: !3, line: 283, column: 9)
!622 = !DILocation(line: 283, column: 20, scope: !621, atomGroup: 7, atomRank: 1)
!623 = !DILocation(line: 283, column: 9, scope: !618, atomGroup: 8, atomRank: 1)
!624 = !DILocation(line: 285, column: 15, scope: !625)
!625 = distinct !DILexicalBlock(scope: !621, file: !3, line: 284, column: 9)
!626 = !DILocation(line: 285, column: 15, scope: !625, atomGroup: 9, atomRank: 2)
!627 = !DILocation(line: 285, column: 15, scope: !625, atomGroup: 9, atomRank: 1)
!628 = !DILocation(line: 286, column: 18, scope: !629)
!629 = distinct !DILexicalBlock(scope: !625, file: !3, line: 286, column: 18)
!630 = !DILocation(line: 286, column: 21, scope: !629, atomGroup: 10, atomRank: 2)
!631 = !DILocation(line: 286, column: 21, scope: !629, atomGroup: 10, atomRank: 1)
!632 = !DILocation(line: 286, column: 31, scope: !629, atomGroup: 11, atomRank: 1)
!633 = !DILocation(line: 286, column: 28, scope: !629)
!634 = !DILocation(line: 287, column: 39, scope: !625)
!635 = !DILocation(line: 287, column: 30, scope: !625)
!636 = !DILocation(line: 287, column: 30, scope: !625, atomGroup: 12, atomRank: 2)
!637 = !DILocation(line: 287, column: 14, scope: !625)
!638 = !DILocation(line: 287, column: 19, scope: !625)
!639 = !DILocation(line: 287, column: 25, scope: !625)
!640 = !DILocation(line: 287, column: 13, scope: !625)
!641 = !DILocation(line: 287, column: 28, scope: !625, atomGroup: 12, atomRank: 1)
!642 = !DILocation(line: 288, column: 9, scope: !625, atomGroup: 14, atomRank: 1)
!643 = !DILocation(line: 283, column: 32, scope: !621)
!644 = !DILocation(line: 283, column: 32, scope: !621, atomGroup: 13, atomRank: 2)
!645 = !DILocation(line: 283, column: 32, scope: !621, atomGroup: 13, atomRank: 1)
!646 = !DILocation(line: 283, column: 9, scope: !621)
!647 = distinct !{!647, !648, !649, !247}
!648 = !DILocation(line: 283, column: 9, scope: !618)
!649 = !DILocation(line: 288, column: 9, scope: !618)
!650 = !DILocation(line: 289, column: 23, scope: !596)
!651 = !DILocation(line: 289, column: 18, scope: !596, atomGroup: 15, atomRank: 2)
!652 = !DILocation(line: 289, column: 9, scope: !596, atomGroup: 15, atomRank: 1)
!653 = !DILocation(line: 290, column: 5, scope: !597)
!654 = !DILocation(line: 291, column: 1, scope: !592, atomGroup: 16, atomRank: 2)
!655 = !DILocation(line: 291, column: 1, scope: !592, atomGroup: 16, atomRank: 1)
!656 = distinct !DISubprogram(name: "handlerfn", scope: !3, file: !3, line: 293, type: !28, scopeLine: 294, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !657, keyInstructions: true)
!657 = !{!658, !659, !662, !663}
!658 = !DILocalVariable(name: "pkt", arg: 1, scope: !656, file: !3, line: 293, type: !13)
!659 = !DILocalVariable(name: "count", scope: !660, file: !3, line: 300, type: !10)
!660 = distinct !DILexicalBlock(scope: !661, file: !3, line: 299, column: 5)
!661 = distinct !DILexicalBlock(scope: !656, file: !3, line: 298, column: 9)
!662 = !DILocalVariable(name: "workpkt", scope: !660, file: !3, line: 301, type: !13)
!663 = !DILocalVariable(name: "devpkt", scope: !664, file: !3, line: 312, type: !13)
!664 = distinct !DILexicalBlock(scope: !665, file: !3, line: 311, column: 9)
!665 = distinct !DILexicalBlock(scope: !660, file: !3, line: 310, column: 14)
!666 = !DILocation(line: 293, column: 39, scope: !656)
!667 = !DILocation(line: 295, column: 9, scope: !668)
!668 = distinct !DILexicalBlock(scope: !656, file: !3, line: 295, column: 9)
!669 = !DILocation(line: 295, column: 12, scope: !668, atomGroup: 1, atomRank: 2)
!670 = !DILocation(line: 295, column: 12, scope: !668, atomGroup: 1, atomRank: 1)
!671 = !DILocation(line: 295, column: 24, scope: !668)
!672 = !DILocation(line: 296, column: 41, scope: !668)
!673 = !DILocation(line: 296, column: 46, scope: !668)
!674 = !DILocation(line: 296, column: 52, scope: !668)
!675 = !DILocation(line: 295, column: 17, scope: !668)
!676 = !DILocation(line: 298, column: 9, scope: !661)
!677 = !DILocation(line: 298, column: 11, scope: !661, atomGroup: 2, atomRank: 2)
!678 = !DILocation(line: 298, column: 11, scope: !661, atomGroup: 2, atomRank: 1)
!679 = !DILocation(line: 300, column: 9, scope: !660)
!680 = !DILocation(line: 300, column: 13, scope: !660)
!681 = !DILocation(line: 301, column: 9, scope: !660)
!682 = !DILocation(line: 301, column: 24, scope: !660)
!683 = !DILocation(line: 301, column: 51, scope: !660, atomGroup: 3, atomRank: 3)
!684 = !DILocation(line: 301, column: 34, scope: !660, atomGroup: 3, atomRank: 2)
!685 = !DILocation(line: 301, column: 24, scope: !660, atomGroup: 3, atomRank: 1)
!686 = !DILocation(line: 302, column: 17, scope: !660)
!687 = !DILocation(line: 302, column: 26, scope: !660)
!688 = !DILocation(line: 302, column: 26, scope: !660, atomGroup: 4, atomRank: 2)
!689 = !DILocation(line: 302, column: 15, scope: !660, atomGroup: 4, atomRank: 1)
!690 = !DILocation(line: 304, column: 14, scope: !691)
!691 = distinct !DILexicalBlock(scope: !660, file: !3, line: 304, column: 14)
!692 = !DILocation(line: 304, column: 20, scope: !691, atomGroup: 5, atomRank: 2)
!693 = !DILocation(line: 304, column: 20, scope: !691, atomGroup: 5, atomRank: 1)
!694 = !DILocation(line: 306, column: 42, scope: !695)
!695 = distinct !DILexicalBlock(scope: !691, file: !3, line: 305, column: 9)
!696 = !DILocation(line: 306, column: 25, scope: !695)
!697 = !DILocation(line: 306, column: 47, scope: !695)
!698 = !DILocation(line: 306, column: 47, scope: !695, atomGroup: 6, atomRank: 3)
!699 = !DILocation(line: 306, column: 17, scope: !695, atomGroup: 6, atomRank: 2)
!700 = !DILocation(line: 306, column: 15, scope: !695, atomGroup: 6, atomRank: 1)
!701 = !DILocation(line: 307, column: 26, scope: !695)
!702 = !DILocation(line: 307, column: 21, scope: !695, atomGroup: 7, atomRank: 2)
!703 = !DILocation(line: 307, column: 12, scope: !695, atomGroup: 7, atomRank: 1)
!704 = !DILocation(line: 310, column: 14, scope: !665)
!705 = !DILocation(line: 310, column: 16, scope: !665, atomGroup: 8, atomRank: 2)
!706 = !DILocation(line: 310, column: 16, scope: !665, atomGroup: 8, atomRank: 1)
!707 = !DILocation(line: 312, column: 13, scope: !664)
!708 = !DILocation(line: 312, column: 28, scope: !664)
!709 = !DILocation(line: 314, column: 39, scope: !664, atomGroup: 9, atomRank: 3)
!710 = !DILocation(line: 314, column: 22, scope: !664, atomGroup: 9, atomRank: 2)
!711 = !DILocation(line: 314, column: 20, scope: !664, atomGroup: 9, atomRank: 1)
!712 = !DILocation(line: 315, column: 43, scope: !664)
!713 = !DILocation(line: 315, column: 26, scope: !664)
!714 = !DILocation(line: 315, column: 48, scope: !664)
!715 = !DILocation(line: 315, column: 48, scope: !664, atomGroup: 10, atomRank: 3)
!716 = !DILocation(line: 315, column: 18, scope: !664, atomGroup: 10, atomRank: 2)
!717 = !DILocation(line: 315, column: 16, scope: !664, atomGroup: 10, atomRank: 1)
!718 = !DILocation(line: 316, column: 28, scope: !664)
!719 = !DILocation(line: 316, column: 37, scope: !664)
!720 = !DILocation(line: 316, column: 42, scope: !664)
!721 = !DILocation(line: 316, column: 28, scope: !664, atomGroup: 11, atomRank: 3)
!722 = !DILocation(line: 316, column: 28, scope: !664, atomGroup: 11, atomRank: 2)
!723 = !DILocation(line: 316, column: 13, scope: !664)
!724 = !DILocation(line: 316, column: 21, scope: !664)
!725 = !DILocation(line: 316, column: 26, scope: !664, atomGroup: 11, atomRank: 1)
!726 = !DILocation(line: 317, column: 29, scope: !664)
!727 = !DILocation(line: 317, column: 34, scope: !664, atomGroup: 12, atomRank: 2)
!728 = !DILocation(line: 317, column: 13, scope: !664)
!729 = !DILocation(line: 317, column: 22, scope: !664)
!730 = !DILocation(line: 317, column: 27, scope: !664, atomGroup: 12, atomRank: 1)
!731 = !DILocation(line: 318, column: 26, scope: !664)
!732 = !DILocation(line: 318, column: 21, scope: !664, atomGroup: 13, atomRank: 2)
!733 = !DILocation(line: 318, column: 13, scope: !664, atomGroup: 13, atomRank: 1)
!734 = !DILocation(line: 319, column: 9, scope: !665)
!735 = !DILocation(line: 320, column: 5, scope: !661)
!736 = !DILocation(line: 320, column: 5, scope: !660)
!737 = !DILocation(line: 321, column: 14, scope: !656, atomGroup: 14, atomRank: 2)
!738 = !DILocation(line: 321, column: 5, scope: !656, atomGroup: 14, atomRank: 1)
!739 = !DILocation(line: 322, column: 1, scope: !656, atomGroup: 15, atomRank: 2)
!740 = !DILocation(line: 322, column: 1, scope: !656, atomGroup: 15, atomRank: 1)
!741 = distinct !DISubprogram(name: "devfn", scope: !3, file: !3, line: 324, type: !28, scopeLine: 325, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !742, keyInstructions: true)
!742 = !{!743}
!743 = !DILocalVariable(name: "pkt", arg: 1, scope: !741, file: !3, line: 324, type: !13)
!744 = !DILocation(line: 324, column: 35, scope: !741)
!745 = !DILocation(line: 326, column: 10, scope: !746)
!746 = distinct !DILexicalBlock(scope: !741, file: !3, line: 326, column: 10)
!747 = !DILocation(line: 326, column: 13, scope: !746, atomGroup: 1, atomRank: 2)
!748 = !DILocation(line: 326, column: 13, scope: !746, atomGroup: 1, atomRank: 1)
!749 = !DILocation(line: 328, column: 14, scope: !750)
!750 = distinct !DILexicalBlock(scope: !751, file: !3, line: 328, column: 14)
!751 = distinct !DILexicalBlock(scope: !746, file: !3, line: 327, column: 5)
!752 = !DILocation(line: 328, column: 16, scope: !750, atomGroup: 2, atomRank: 2)
!753 = !DILocation(line: 328, column: 16, scope: !750, atomGroup: 2, atomRank: 1)
!754 = !DILocation(line: 328, column: 31, scope: !750, atomGroup: 3, atomRank: 2)
!755 = !DILocation(line: 328, column: 22, scope: !750, atomGroup: 3, atomRank: 1)
!756 = !DILocation(line: 329, column: 32, scope: !751, atomGroup: 4, atomRank: 3)
!757 = !DILocation(line: 329, column: 15, scope: !751, atomGroup: 4, atomRank: 2)
!758 = !DILocation(line: 329, column: 13, scope: !751, atomGroup: 4, atomRank: 1)
!759 = !DILocation(line: 330, column: 12, scope: !751, atomGroup: 5, atomRank: 1)
!760 = !DILocation(line: 331, column: 23, scope: !751)
!761 = !DILocation(line: 331, column: 18, scope: !751, atomGroup: 6, atomRank: 2)
!762 = !DILocation(line: 331, column: 9, scope: !751, atomGroup: 6, atomRank: 1)
!763 = !DILocation(line: 335, column: 20, scope: !764, atomGroup: 7, atomRank: 3)
!764 = distinct !DILexicalBlock(scope: !746, file: !3, line: 334, column: 5)
!765 = !DILocation(line: 335, column: 14, scope: !764, atomGroup: 7, atomRank: 2)
!766 = !DILocation(line: 335, column: 12, scope: !764, atomGroup: 7, atomRank: 1)
!767 = !DILocation(line: 336, column: 13, scope: !768)
!768 = distinct !DILexicalBlock(scope: !764, file: !3, line: 336, column: 13)
!769 = !DILocation(line: 336, column: 20, scope: !768, atomGroup: 8, atomRank: 2)
!770 = !DILocation(line: 336, column: 20, scope: !768, atomGroup: 8, atomRank: 1)
!771 = !DILocation(line: 336, column: 34, scope: !768)
!772 = !DILocation(line: 336, column: 39, scope: !768)
!773 = !DILocation(line: 336, column: 28, scope: !768)
!774 = !DILocation(line: 337, column: 18, scope: !764, atomGroup: 9, atomRank: 2)
!775 = !DILocation(line: 337, column: 9, scope: !764, atomGroup: 9, atomRank: 1)
!776 = !DILocation(line: 339, column: 1, scope: !741, atomGroup: 10, atomRank: 2)
!777 = !DILocation(line: 339, column: 1, scope: !741, atomGroup: 10, atomRank: 1)
!778 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 350, type: !779, scopeLine: 351, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !781, keyInstructions: true)
!779 = !DISubroutineType(types: !780)
!780 = !{!10}
!781 = !{!782, !783}
!782 = !DILocalVariable(name: "wkq", scope: !778, file: !3, line: 352, type: !13)
!783 = !DILocalVariable(name: "retval", scope: !778, file: !3, line: 353, type: !10)
!784 = !DILocation(line: 352, column: 5, scope: !778)
!785 = !DILocation(line: 352, column: 20, scope: !778)
!786 = !DILocation(line: 352, column: 20, scope: !778, atomGroup: 1, atomRank: 1)
!787 = !DILocation(line: 353, column: 5, scope: !778)
!788 = !DILocation(line: 353, column: 9, scope: !778)
!789 = !DILocation(line: 355, column: 5, scope: !778)
!790 = !DILocation(line: 357, column: 27, scope: !778)
!791 = !DILocation(line: 357, column: 5, scope: !778)
!792 = !DILocation(line: 359, column: 11, scope: !778, atomGroup: 2, atomRank: 2)
!793 = !DILocation(line: 359, column: 9, scope: !778, atomGroup: 2, atomRank: 1)
!794 = !DILocation(line: 360, column: 15, scope: !778)
!795 = !DILocation(line: 360, column: 11, scope: !778, atomGroup: 3, atomRank: 2)
!796 = !DILocation(line: 360, column: 9, scope: !778, atomGroup: 3, atomRank: 1)
!797 = !DILocation(line: 362, column: 30, scope: !778)
!798 = !DILocation(line: 362, column: 5, scope: !778)
!799 = !DILocation(line: 364, column: 11, scope: !778, atomGroup: 4, atomRank: 2)
!800 = !DILocation(line: 364, column: 9, scope: !778, atomGroup: 4, atomRank: 1)
!801 = !DILocation(line: 365, column: 15, scope: !778)
!802 = !DILocation(line: 365, column: 11, scope: !778, atomGroup: 5, atomRank: 2)
!803 = !DILocation(line: 365, column: 9, scope: !778, atomGroup: 5, atomRank: 1)
!804 = !DILocation(line: 366, column: 15, scope: !778)
!805 = !DILocation(line: 366, column: 11, scope: !778, atomGroup: 6, atomRank: 2)
!806 = !DILocation(line: 366, column: 9, scope: !778, atomGroup: 6, atomRank: 1)
!807 = !DILocation(line: 368, column: 34, scope: !778)
!808 = !DILocation(line: 368, column: 5, scope: !778)
!809 = !DILocation(line: 370, column: 11, scope: !778, atomGroup: 7, atomRank: 2)
!810 = !DILocation(line: 370, column: 9, scope: !778, atomGroup: 7, atomRank: 1)
!811 = !DILocation(line: 371, column: 15, scope: !778)
!812 = !DILocation(line: 371, column: 11, scope: !778, atomGroup: 8, atomRank: 2)
!813 = !DILocation(line: 371, column: 9, scope: !778, atomGroup: 8, atomRank: 1)
!814 = !DILocation(line: 372, column: 15, scope: !778)
!815 = !DILocation(line: 372, column: 11, scope: !778, atomGroup: 9, atomRank: 2)
!816 = !DILocation(line: 372, column: 9, scope: !778, atomGroup: 9, atomRank: 1)
!817 = !DILocation(line: 374, column: 34, scope: !778)
!818 = !DILocation(line: 374, column: 5, scope: !778)
!819 = !DILocation(line: 376, column: 9, scope: !778, atomGroup: 10, atomRank: 1)
!820 = !DILocation(line: 377, column: 30, scope: !778)
!821 = !DILocation(line: 377, column: 5, scope: !778)
!822 = !DILocation(line: 378, column: 30, scope: !778)
!823 = !DILocation(line: 378, column: 5, scope: !778)
!824 = !DILocation(line: 380, column: 11, scope: !778, atomGroup: 11, atomRank: 2)
!825 = !DILocation(line: 380, column: 9, scope: !778, atomGroup: 11, atomRank: 1)
!826 = !DILocation(line: 382, column: 27, scope: !778, atomGroup: 13, atomRank: 1)
!827 = !DILocation(line: 382, column: 15, scope: !778, atomGroup: 12, atomRank: 1)
!828 = !DILocation(line: 384, column: 5, scope: !778)
!829 = !DILocation(line: 386, column: 13, scope: !778, atomGroup: 14, atomRank: 1)
!830 = !DILocation(line: 387, column: 12, scope: !778, atomGroup: 15, atomRank: 1)
!831 = !DILocation(line: 389, column: 5, scope: !778)
!832 = !DILocation(line: 391, column: 5, scope: !778)
!833 = !DILocation(line: 394, column: 12, scope: !778)
!834 = !DILocation(line: 394, column: 23, scope: !778)
!835 = !DILocation(line: 393, column: 5, scope: !778)
!836 = !DILocation(line: 396, column: 5, scope: !778)
!837 = !DILocation(line: 397, column: 9, scope: !838)
!838 = distinct !DILexicalBlock(scope: !778, file: !3, line: 397, column: 9)
!839 = !DILocation(line: 397, column: 19, scope: !838, atomGroup: 16, atomRank: 2)
!840 = !DILocation(line: 397, column: 35, scope: !838, atomGroup: 16, atomRank: 1)
!841 = !DILocation(line: 397, column: 38, scope: !838)
!842 = !DILocation(line: 397, column: 48, scope: !838, atomGroup: 17, atomRank: 2)
!843 = !DILocation(line: 397, column: 35, scope: !838, atomGroup: 17, atomRank: 1)
!844 = !DILocation(line: 398, column: 7, scope: !845)
!845 = distinct !DILexicalBlock(scope: !838, file: !3, line: 397, column: 65)
!846 = !DILocation(line: 399, column: 14, scope: !845, atomGroup: 18, atomRank: 1)
!847 = !DILocation(line: 400, column: 5, scope: !845)
!848 = !DILocation(line: 401, column: 7, scope: !849)
!849 = distinct !DILexicalBlock(scope: !838, file: !3, line: 400, column: 12)
!850 = !DILocation(line: 402, column: 14, scope: !849, atomGroup: 19, atomRank: 1)
!851 = !DILocation(line: 405, column: 5, scope: !778)
!852 = !DILocation(line: 406, column: 12, scope: !778, atomGroup: 21, atomRank: 2)
!853 = !DILocation(line: 407, column: 1, scope: !778)
!854 = !DILocation(line: 406, column: 5, scope: !778, atomGroup: 21, atomRank: 1)
