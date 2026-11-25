; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/exptree.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/exptree.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/exptree.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.Comb = type { i32, i32, i32 }

@stderr = external global ptr, align 8
@.str = private unnamed_addr constant [29 x i8] c"Out of memory for work list\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [36 x i8] c"Out of memory for combination list\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [2 x i8] c" \00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [2 x i8] c"+\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [2 x i8] c"-\00", align 1, !dbg !24
@.str.6 = private unnamed_addr constant [2 x i8] c"*\00", align 1, !dbg !26
@.str.7 = private unnamed_addr constant [2 x i8] c":\00", align 1, !dbg !28
@.str.8 = private unnamed_addr constant [6 x i8] c" d%d \00", align 1, !dbg !30
@.str.9 = private unnamed_addr constant [6 x i8] c"%d=%d\00", align 1, !dbg !35
@.str.10 = private unnamed_addr constant [3 x i8] c"; \00", align 1, !dbg !37
@.str.11 = private unnamed_addr constant [3 x i8] c".\0A\00", align 1, !dbg !39
@.str.12 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !41
@.str.13 = private unnamed_addr constant [4 x i8] c"%d \00", align 1, !dbg !43
@stopSearch = internal global i32 0, align 4, !dbg !48
@nbNodes = internal global i32 0, align 4, !dbg !74
@dmax = internal global i32 0, align 4, !dbg !72
@workList = internal global ptr null, align 8, !dbg !66
@listLength = internal global i32 0, align 4, !dbg !64
@goal = internal global i32 0, align 4, !dbg !62
@best = internal global i32 0, align 4, !dbg !76
@bestDepth = internal global i32 0, align 4, !dbg !78
@solution = internal global ptr null, align 8, !dbg !70
@combList = internal global ptr null, align 8, !dbg !68
@stdin = external global ptr, align 8

; Function Attrs: nounwind uwtable
define dso_local ptr @newWorkList(i32 noundef %0) #0 !dbg !91 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4, !tbaa !97
    #dbg_declare(ptr %2, !95, !DIExpression(), !98)
  call void @llvm.lifetime.start.p0(ptr %3) #8, !dbg !99
    #dbg_declare(ptr %3, !96, !DIExpression(), !100)
  %4 = load i32, ptr %2, align 4, !dbg !101, !tbaa !97
  %5 = sext i32 %4 to i64, !dbg !101
  %6 = call noalias ptr @calloc(i64 noundef %5, i64 noundef 4) #9, !dbg !102
  store ptr %6, ptr %3, align 8, !dbg !103, !tbaa !104
  %7 = load ptr, ptr %3, align 8, !dbg !107, !tbaa !104
  %8 = icmp ne ptr %7, null, !dbg !109
  br i1 %8, label %9, label %11, !dbg !110

9:                                                ; preds = %1
  %10 = load ptr, ptr %3, align 8, !dbg !111, !tbaa !104
  call void @llvm.lifetime.end.p0(ptr %3) #8, !dbg !112
  ret ptr %10, !dbg !113

11:                                               ; preds = %1
  %12 = load ptr, ptr @stderr, align 8, !dbg !114, !tbaa !116
  %13 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef @.str) #8, !dbg !118
  call void @exit(i32 noundef 1) #10, !dbg !119
  unreachable, !dbg !119
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind allocsize(0,1)
declare !dbg !120 noalias ptr @calloc(i64 noundef, i64 noundef) #2

; Function Attrs: nounwind
declare !dbg !128 i32 @fprintf(ptr noundef, ptr noundef, ...) #3

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local ptr @newCombList(i32 noundef %0) #0 !dbg !198 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4, !tbaa !97
    #dbg_declare(ptr %2, !202, !DIExpression(), !204)
  call void @llvm.lifetime.start.p0(ptr %3) #8, !dbg !205
    #dbg_declare(ptr %3, !203, !DIExpression(), !206)
  %4 = load i32, ptr %2, align 4, !dbg !207, !tbaa !97
  %5 = sext i32 %4 to i64, !dbg !207
  %6 = call noalias ptr @calloc(i64 noundef %5, i64 noundef 12) #9, !dbg !208
  store ptr %6, ptr %3, align 8, !dbg !209, !tbaa !210
  %7 = load ptr, ptr %3, align 8, !dbg !211, !tbaa !210
  %8 = icmp ne ptr %7, null, !dbg !213
  br i1 %8, label %9, label %11, !dbg !214

9:                                                ; preds = %1
  %10 = load ptr, ptr %3, align 8, !dbg !215, !tbaa !210
  call void @llvm.lifetime.end.p0(ptr %3) #8, !dbg !216
  ret ptr %10, !dbg !217

11:                                               ; preds = %1
  %12 = load ptr, ptr @stderr, align 8, !dbg !218, !tbaa !116
  %13 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef @.str.1) #8, !dbg !220
  call void @exit(i32 noundef 1) #10, !dbg !221
  unreachable, !dbg !221
}

; Function Attrs: nounwind uwtable
define dso_local void @initWorkList(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !222 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !104
    #dbg_declare(ptr %4, !226, !DIExpression(), !230)
  store ptr %1, ptr %5, align 8, !tbaa !104
    #dbg_declare(ptr %5, !227, !DIExpression(), !231)
  store i32 %2, ptr %6, align 4, !tbaa !97
    #dbg_declare(ptr %6, !228, !DIExpression(), !232)
  call void @llvm.lifetime.start.p0(ptr %7) #8, !dbg !233
    #dbg_declare(ptr %7, !229, !DIExpression(), !234)
  store i32 0, ptr %7, align 4, !dbg !235, !tbaa !97
  br label %8, !dbg !237

8:                                                ; preds = %22, %3
  %9 = load i32, ptr %7, align 4, !dbg !238, !tbaa !97
  %10 = load i32, ptr %6, align 4, !dbg !240, !tbaa !97
  %11 = icmp slt i32 %9, %10, !dbg !241
  br i1 %11, label %12, label %25, !dbg !242

12:                                               ; preds = %8
  %13 = load ptr, ptr %5, align 8, !dbg !243, !tbaa !104
  %14 = load i32, ptr %7, align 4, !dbg !244, !tbaa !97
  %15 = sext i32 %14 to i64, !dbg !243
  %16 = getelementptr inbounds i32, ptr %13, i64 %15, !dbg !243
  %17 = load i32, ptr %16, align 4, !dbg !245, !tbaa !97
  %18 = load ptr, ptr %4, align 8, !dbg !246, !tbaa !104
  %19 = load i32, ptr %7, align 4, !dbg !247, !tbaa !97
  %20 = sext i32 %19 to i64, !dbg !246
  %21 = getelementptr inbounds i32, ptr %18, i64 %20, !dbg !246
  store i32 %17, ptr %21, align 4, !dbg !248, !tbaa !97
  br label %22, !dbg !249

22:                                               ; preds = %12
  %23 = load i32, ptr %7, align 4, !dbg !250, !tbaa !97
  %24 = add nsw i32 %23, 1, !dbg !251
  store i32 %24, ptr %7, align 4, !dbg !252, !tbaa !97
  br label %8, !dbg !253, !llvm.loop !254

25:                                               ; preds = %8
  call void @llvm.lifetime.end.p0(ptr %7) #8, !dbg !258
  ret void, !dbg !259
}

; Function Attrs: nounwind uwtable
define dso_local void @initCombList(ptr noundef %0, i32 noundef %1) #0 !dbg !260 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !210
    #dbg_declare(ptr %3, !264, !DIExpression(), !267)
  store i32 %1, ptr %4, align 4, !tbaa !97
    #dbg_declare(ptr %4, !265, !DIExpression(), !268)
  call void @llvm.lifetime.start.p0(ptr %5) #8, !dbg !269
    #dbg_declare(ptr %5, !266, !DIExpression(), !270)
  store i32 0, ptr %5, align 4, !dbg !271, !tbaa !97
  br label %6, !dbg !273

6:                                                ; preds = %16, %2
  %7 = load i32, ptr %5, align 4, !dbg !274, !tbaa !97
  %8 = load i32, ptr %4, align 4, !dbg !276, !tbaa !97
  %9 = icmp slt i32 %7, %8, !dbg !277
  br i1 %9, label %10, label %19, !dbg !278

10:                                               ; preds = %6
  %11 = load ptr, ptr %3, align 8, !dbg !279, !tbaa !210
  %12 = load i32, ptr %5, align 4, !dbg !280, !tbaa !97
  %13 = sext i32 %12 to i64, !dbg !279
  %14 = getelementptr inbounds %struct.Comb, ptr %11, i64 %13, !dbg !279
  %15 = getelementptr inbounds nuw %struct.Comb, ptr %14, i32 0, i32 2, !dbg !281
  store i32 0, ptr %15, align 4, !dbg !282, !tbaa !283
  br label %16, !dbg !285

16:                                               ; preds = %10
  %17 = load i32, ptr %5, align 4, !dbg !286, !tbaa !97
  %18 = add nsw i32 %17, 1, !dbg !287
  store i32 %18, ptr %5, align 4, !dbg !288, !tbaa !97
  br label %6, !dbg !289, !llvm.loop !290

19:                                               ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %5) #8, !dbg !293
  ret void, !dbg !294
}

; Function Attrs: nounwind uwtable
define dso_local void @saveSolution(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !295 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !210
    #dbg_declare(ptr %4, !299, !DIExpression(), !303)
  store ptr %1, ptr %5, align 8, !tbaa !210
    #dbg_declare(ptr %5, !300, !DIExpression(), !304)
  store i32 %2, ptr %6, align 4, !tbaa !97
    #dbg_declare(ptr %6, !301, !DIExpression(), !305)
  call void @llvm.lifetime.start.p0(ptr %7) #8, !dbg !306
    #dbg_declare(ptr %7, !302, !DIExpression(), !307)
  store i32 0, ptr %7, align 4, !dbg !308, !tbaa !97
  br label %8, !dbg !310

8:                                                ; preds = %46, %3
  %9 = load i32, ptr %7, align 4, !dbg !311, !tbaa !97
  %10 = load i32, ptr %6, align 4, !dbg !313, !tbaa !97
  %11 = icmp slt i32 %9, %10, !dbg !314
  br i1 %11, label %12, label %49, !dbg !315

12:                                               ; preds = %8
  %13 = load ptr, ptr %5, align 8, !dbg !316, !tbaa !210
  %14 = load i32, ptr %7, align 4, !dbg !318, !tbaa !97
  %15 = sext i32 %14 to i64, !dbg !316
  %16 = getelementptr inbounds %struct.Comb, ptr %13, i64 %15, !dbg !316
  %17 = getelementptr inbounds nuw %struct.Comb, ptr %16, i32 0, i32 0, !dbg !319
  %18 = load i32, ptr %17, align 4, !dbg !320, !tbaa !321
  %19 = load ptr, ptr %4, align 8, !dbg !322, !tbaa !210
  %20 = load i32, ptr %7, align 4, !dbg !323, !tbaa !97
  %21 = sext i32 %20 to i64, !dbg !322
  %22 = getelementptr inbounds %struct.Comb, ptr %19, i64 %21, !dbg !322
  %23 = getelementptr inbounds nuw %struct.Comb, ptr %22, i32 0, i32 0, !dbg !324
  store i32 %18, ptr %23, align 4, !dbg !325, !tbaa !321
  %24 = load ptr, ptr %5, align 8, !dbg !326, !tbaa !210
  %25 = load i32, ptr %7, align 4, !dbg !327, !tbaa !97
  %26 = sext i32 %25 to i64, !dbg !326
  %27 = getelementptr inbounds %struct.Comb, ptr %24, i64 %26, !dbg !326
  %28 = getelementptr inbounds nuw %struct.Comb, ptr %27, i32 0, i32 1, !dbg !328
  %29 = load i32, ptr %28, align 4, !dbg !329, !tbaa !330
  %30 = load ptr, ptr %4, align 8, !dbg !331, !tbaa !210
  %31 = load i32, ptr %7, align 4, !dbg !332, !tbaa !97
  %32 = sext i32 %31 to i64, !dbg !331
  %33 = getelementptr inbounds %struct.Comb, ptr %30, i64 %32, !dbg !331
  %34 = getelementptr inbounds nuw %struct.Comb, ptr %33, i32 0, i32 1, !dbg !333
  store i32 %29, ptr %34, align 4, !dbg !334, !tbaa !330
  %35 = load ptr, ptr %5, align 8, !dbg !335, !tbaa !210
  %36 = load i32, ptr %7, align 4, !dbg !336, !tbaa !97
  %37 = sext i32 %36 to i64, !dbg !335
  %38 = getelementptr inbounds %struct.Comb, ptr %35, i64 %37, !dbg !335
  %39 = getelementptr inbounds nuw %struct.Comb, ptr %38, i32 0, i32 2, !dbg !337
  %40 = load i32, ptr %39, align 4, !dbg !338, !tbaa !283
  %41 = load ptr, ptr %4, align 8, !dbg !339, !tbaa !210
  %42 = load i32, ptr %7, align 4, !dbg !340, !tbaa !97
  %43 = sext i32 %42 to i64, !dbg !339
  %44 = getelementptr inbounds %struct.Comb, ptr %41, i64 %43, !dbg !339
  %45 = getelementptr inbounds nuw %struct.Comb, ptr %44, i32 0, i32 2, !dbg !341
  store i32 %40, ptr %45, align 4, !dbg !342, !tbaa !283
  br label %46, !dbg !343

46:                                               ; preds = %12
  %47 = load i32, ptr %7, align 4, !dbg !344, !tbaa !97
  %48 = add nsw i32 %47, 1, !dbg !345
  store i32 %48, ptr %7, align 4, !dbg !346, !tbaa !97
  br label %8, !dbg !347, !llvm.loop !348

49:                                               ; preds = %8
  %50 = load ptr, ptr %4, align 8, !dbg !351, !tbaa !210
  %51 = load i32, ptr %6, align 4, !dbg !352, !tbaa !97
  %52 = sext i32 %51 to i64, !dbg !351
  %53 = getelementptr inbounds %struct.Comb, ptr %50, i64 %52, !dbg !351
  %54 = getelementptr inbounds nuw %struct.Comb, ptr %53, i32 0, i32 2, !dbg !353
  store i32 0, ptr %54, align 4, !dbg !354, !tbaa !283
  call void @llvm.lifetime.end.p0(ptr %7) #8, !dbg !355
  ret void, !dbg !356
}

; Function Attrs: nounwind uwtable
define dso_local i32 @calculate(ptr noundef %0) #0 !dbg !357 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !210
    #dbg_declare(ptr %3, !361, !DIExpression(), !362)
  %4 = load ptr, ptr %3, align 8, !dbg !363, !tbaa !210
  %5 = getelementptr inbounds nuw %struct.Comb, ptr %4, i32 0, i32 2, !dbg !364
  %6 = load i32, ptr %5, align 4, !dbg !365, !tbaa !283
  switch i32 %6, label %39 [
    i32 1, label %7
    i32 2, label %15
    i32 3, label %23
    i32 4, label %31
  ], !dbg !366

7:                                                ; preds = %1
  %8 = load ptr, ptr %3, align 8, !dbg !367, !tbaa !210
  %9 = getelementptr inbounds nuw %struct.Comb, ptr %8, i32 0, i32 0, !dbg !369
  %10 = load i32, ptr %9, align 4, !dbg !369, !tbaa !321
  %11 = load ptr, ptr %3, align 8, !dbg !370, !tbaa !210
  %12 = getelementptr inbounds nuw %struct.Comb, ptr %11, i32 0, i32 1, !dbg !371
  %13 = load i32, ptr %12, align 4, !dbg !371, !tbaa !330
  %14 = add nsw i32 %10, %13, !dbg !372
  store i32 %14, ptr %2, align 4, !dbg !373
  br label %40, !dbg !373

15:                                               ; preds = %1
  %16 = load ptr, ptr %3, align 8, !dbg !374, !tbaa !210
  %17 = getelementptr inbounds nuw %struct.Comb, ptr %16, i32 0, i32 0, !dbg !375
  %18 = load i32, ptr %17, align 4, !dbg !375, !tbaa !321
  %19 = load ptr, ptr %3, align 8, !dbg !376, !tbaa !210
  %20 = getelementptr inbounds nuw %struct.Comb, ptr %19, i32 0, i32 1, !dbg !377
  %21 = load i32, ptr %20, align 4, !dbg !377, !tbaa !330
  %22 = sub nsw i32 %18, %21, !dbg !378
  store i32 %22, ptr %2, align 4, !dbg !379
  br label %40, !dbg !379

23:                                               ; preds = %1
  %24 = load ptr, ptr %3, align 8, !dbg !380, !tbaa !210
  %25 = getelementptr inbounds nuw %struct.Comb, ptr %24, i32 0, i32 0, !dbg !381
  %26 = load i32, ptr %25, align 4, !dbg !381, !tbaa !321
  %27 = load ptr, ptr %3, align 8, !dbg !382, !tbaa !210
  %28 = getelementptr inbounds nuw %struct.Comb, ptr %27, i32 0, i32 1, !dbg !383
  %29 = load i32, ptr %28, align 4, !dbg !383, !tbaa !330
  %30 = mul nsw i32 %26, %29, !dbg !384
  store i32 %30, ptr %2, align 4, !dbg !385
  br label %40, !dbg !385

31:                                               ; preds = %1
  %32 = load ptr, ptr %3, align 8, !dbg !386, !tbaa !210
  %33 = getelementptr inbounds nuw %struct.Comb, ptr %32, i32 0, i32 0, !dbg !387
  %34 = load i32, ptr %33, align 4, !dbg !387, !tbaa !321
  %35 = load ptr, ptr %3, align 8, !dbg !388, !tbaa !210
  %36 = getelementptr inbounds nuw %struct.Comb, ptr %35, i32 0, i32 1, !dbg !389
  %37 = load i32, ptr %36, align 4, !dbg !389, !tbaa !330
  %38 = sdiv i32 %34, %37, !dbg !390
  store i32 %38, ptr %2, align 4, !dbg !391
  br label %40, !dbg !391

39:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !392
  br label %40, !dbg !392

40:                                               ; preds = %39, %31, %23, %15, %7
  %41 = load i32, ptr %2, align 4, !dbg !393
  ret i32 %41, !dbg !394
}

; Function Attrs: nounwind uwtable
define dso_local void @printSolution(ptr noundef %0, i32 noundef %1) #0 !dbg !395 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !210
    #dbg_declare(ptr %3, !397, !DIExpression(), !400)
  store i32 %1, ptr %4, align 4, !tbaa !97
    #dbg_declare(ptr %4, !398, !DIExpression(), !401)
  call void @llvm.lifetime.start.p0(ptr %5) #8, !dbg !402
    #dbg_declare(ptr %5, !399, !DIExpression(), !403)
  store i32 0, ptr %5, align 4, !dbg !404, !tbaa !97
  br label %6, !dbg !406

6:                                                ; preds = %64, %2
  %7 = load i32, ptr %5, align 4, !dbg !407, !tbaa !97
  %8 = load i32, ptr %4, align 4, !dbg !409, !tbaa !97
  %9 = icmp slt i32 %7, %8, !dbg !410
  br i1 %9, label %10, label %67, !dbg !411

10:                                               ; preds = %6
  %11 = load ptr, ptr %3, align 8, !dbg !412, !tbaa !210
  %12 = load i32, ptr %5, align 4, !dbg !414, !tbaa !97
  %13 = sext i32 %12 to i64, !dbg !412
  %14 = getelementptr inbounds %struct.Comb, ptr %11, i64 %13, !dbg !412
  %15 = getelementptr inbounds nuw %struct.Comb, ptr %14, i32 0, i32 0, !dbg !415
  %16 = load i32, ptr %15, align 4, !dbg !415, !tbaa !321
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %16), !dbg !416
  %18 = load ptr, ptr %3, align 8, !dbg !417, !tbaa !210
  %19 = load i32, ptr %5, align 4, !dbg !418, !tbaa !97
  %20 = sext i32 %19 to i64, !dbg !417
  %21 = getelementptr inbounds %struct.Comb, ptr %18, i64 %20, !dbg !417
  %22 = getelementptr inbounds nuw %struct.Comb, ptr %21, i32 0, i32 2, !dbg !419
  %23 = load i32, ptr %22, align 4, !dbg !420, !tbaa !283
  switch i32 %23, label %34 [
    i32 0, label %24
    i32 1, label %26
    i32 2, label %28
    i32 3, label %30
    i32 4, label %32
  ], !dbg !421

24:                                               ; preds = %10
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !422
  br label %42, !dbg !424

26:                                               ; preds = %10
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !425
  br label %42, !dbg !426

28:                                               ; preds = %10
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.5), !dbg !427
  br label %42, !dbg !428

30:                                               ; preds = %10
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str.6), !dbg !429
  br label %42, !dbg !430

32:                                               ; preds = %10
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str.7), !dbg !431
  br label %42, !dbg !432

34:                                               ; preds = %10
  %35 = load ptr, ptr %3, align 8, !dbg !433, !tbaa !210
  %36 = load i32, ptr %5, align 4, !dbg !434, !tbaa !97
  %37 = sext i32 %36 to i64, !dbg !433
  %38 = getelementptr inbounds %struct.Comb, ptr %35, i64 %37, !dbg !433
  %39 = getelementptr inbounds nuw %struct.Comb, ptr %38, i32 0, i32 2, !dbg !435
  %40 = load i32, ptr %39, align 4, !dbg !435, !tbaa !283
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %40), !dbg !436
  br label %42, !dbg !437

42:                                               ; preds = %34, %32, %30, %28, %26, %24
  %43 = load ptr, ptr %3, align 8, !dbg !438, !tbaa !210
  %44 = load i32, ptr %5, align 4, !dbg !439, !tbaa !97
  %45 = sext i32 %44 to i64, !dbg !438
  %46 = getelementptr inbounds %struct.Comb, ptr %43, i64 %45, !dbg !438
  %47 = getelementptr inbounds nuw %struct.Comb, ptr %46, i32 0, i32 1, !dbg !440
  %48 = load i32, ptr %47, align 4, !dbg !440, !tbaa !330
  %49 = load ptr, ptr %3, align 8, !dbg !441, !tbaa !210
  %50 = load i32, ptr %5, align 4, !dbg !442, !tbaa !97
  %51 = sext i32 %50 to i64, !dbg !441
  %52 = getelementptr inbounds %struct.Comb, ptr %49, i64 %51, !dbg !441
  %53 = call i32 @calculate(ptr noundef %52), !dbg !443
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %48, i32 noundef %53), !dbg !444
  %55 = load i32, ptr %5, align 4, !dbg !445, !tbaa !97
  %56 = load i32, ptr %4, align 4, !dbg !447, !tbaa !97
  %57 = sub nsw i32 %56, 1, !dbg !448
  %58 = icmp slt i32 %55, %57, !dbg !449
  br i1 %58, label %59, label %61, !dbg !450

59:                                               ; preds = %42
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str.10), !dbg !451
  br label %63, !dbg !451

61:                                               ; preds = %42
  %62 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !452
  br label %63

63:                                               ; preds = %61, %59
  br label %64, !dbg !453

64:                                               ; preds = %63
  %65 = load i32, ptr %5, align 4, !dbg !454, !tbaa !97
  %66 = add nsw i32 %65, 1, !dbg !455
  store i32 %66, ptr %5, align 4, !dbg !456, !tbaa !97
  br label %6, !dbg !457, !llvm.loop !458

67:                                               ; preds = %6
  %68 = call i32 (ptr, ...) @printf(ptr noundef @.str.12), !dbg !461
  call void @llvm.lifetime.end.p0(ptr %5) #8, !dbg !462
  ret void, !dbg !463
}

declare !dbg !464 i32 @printf(ptr noundef, ...) #5

; Function Attrs: nounwind uwtable
define dso_local void @printList(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !467 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !104
    #dbg_declare(ptr %4, !471, !DIExpression(), !475)
  store i32 %1, ptr %5, align 4, !tbaa !97
    #dbg_declare(ptr %5, !472, !DIExpression(), !476)
  store i32 %2, ptr %6, align 4, !tbaa !97
    #dbg_declare(ptr %6, !473, !DIExpression(), !477)
  call void @llvm.lifetime.start.p0(ptr %7) #8, !dbg !478
    #dbg_declare(ptr %7, !474, !DIExpression(), !479)
  store i32 0, ptr %7, align 4, !dbg !480, !tbaa !97
  br label %8, !dbg !482

8:                                                ; preds = %26, %3
  %9 = load i32, ptr %7, align 4, !dbg !483, !tbaa !97
  %10 = load i32, ptr %5, align 4, !dbg !485, !tbaa !97
  %11 = icmp slt i32 %9, %10, !dbg !486
  br i1 %11, label %12, label %29, !dbg !487

12:                                               ; preds = %8
  %13 = load i32, ptr %7, align 4, !dbg !488, !tbaa !97
  %14 = shl i32 1, %13, !dbg !491
  %15 = load i32, ptr %6, align 4, !dbg !492, !tbaa !97
  %16 = and i32 %14, %15, !dbg !493
  %17 = icmp ne i32 %16, 0, !dbg !494
  br i1 %17, label %18, label %19, !dbg !495

18:                                               ; preds = %12
  br label %26, !dbg !496

19:                                               ; preds = %12
  %20 = load ptr, ptr %4, align 8, !dbg !497, !tbaa !104
  %21 = load i32, ptr %7, align 4, !dbg !498, !tbaa !97
  %22 = sext i32 %21 to i64, !dbg !497
  %23 = getelementptr inbounds i32, ptr %20, i64 %22, !dbg !497
  %24 = load i32, ptr %23, align 4, !dbg !497, !tbaa !97
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %24), !dbg !499
  br label %26, !dbg !500

26:                                               ; preds = %19, %18
  %27 = load i32, ptr %7, align 4, !dbg !501, !tbaa !97
  %28 = add nsw i32 %27, 1, !dbg !502
  store i32 %28, ptr %7, align 4, !dbg !503, !tbaa !97
  br label %8, !dbg !504, !llvm.loop !505

29:                                               ; preds = %8
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.12), !dbg !508
  call void @llvm.lifetime.end.p0(ptr %7) #8, !dbg !509
  ret void, !dbg !510
}

; Function Attrs: nounwind uwtable
define dso_local void @recSearch(i32 noundef %0, i32 noundef %1) #0 !dbg !511 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !97
    #dbg_declare(ptr %3, !515, !DIExpression(), !526)
  store i32 %1, ptr %4, align 4, !tbaa !97
    #dbg_declare(ptr %4, !516, !DIExpression(), !527)
  call void @llvm.lifetime.start.p0(ptr %5) #8, !dbg !528
    #dbg_declare(ptr %5, !517, !DIExpression(), !529)
  call void @llvm.lifetime.start.p0(ptr %6) #8, !dbg !530
    #dbg_declare(ptr %6, !518, !DIExpression(), !531)
  call void @llvm.lifetime.start.p0(ptr %7) #8, !dbg !532
    #dbg_declare(ptr %7, !519, !DIExpression(), !533)
  call void @llvm.lifetime.start.p0(ptr %8) #8, !dbg !534
    #dbg_declare(ptr %8, !520, !DIExpression(), !535)
  %13 = load i32, ptr @stopSearch, align 4, !dbg !536, !tbaa !97
  %14 = icmp ne i32 %13, 0, !dbg !538
  br i1 %14, label %15, label %16, !dbg !539

15:                                               ; preds = %2
  store i32 1, ptr %9, align 4
  br label %196, !dbg !540

16:                                               ; preds = %2
  %17 = load i32, ptr @nbNodes, align 4, !dbg !541, !tbaa !97
  %18 = add nsw i32 %17, 1, !dbg !542
  store i32 %18, ptr @nbNodes, align 4, !dbg !543, !tbaa !97
  %19 = load i32, ptr %3, align 4, !dbg !544, !tbaa !97
  %20 = load i32, ptr @dmax, align 4, !dbg !545, !tbaa !97
  %21 = icmp eq i32 %19, %20, !dbg !546
  br i1 %21, label %22, label %60, !dbg !547

22:                                               ; preds = %16
  %23 = load ptr, ptr @workList, align 8, !dbg !548, !tbaa !104
  %24 = load i32, ptr @listLength, align 4, !dbg !551, !tbaa !97
  %25 = load i32, ptr %3, align 4, !dbg !552, !tbaa !97
  %26 = add nsw i32 %24, %25, !dbg !553
  %27 = sub nsw i32 %26, 1, !dbg !554
  %28 = sext i32 %27 to i64, !dbg !548
  %29 = getelementptr inbounds i32, ptr %23, i64 %28, !dbg !548
  %30 = load i32, ptr %29, align 4, !dbg !548, !tbaa !97
  %31 = load i32, ptr @goal, align 4, !dbg !555, !tbaa !97
  %32 = sub nsw i32 %30, %31, !dbg !556
  %33 = call i32 @llvm.abs.i32(i32 %32, i1 true), !dbg !557
  %34 = load i32, ptr @best, align 4, !dbg !558, !tbaa !97
  %35 = load i32, ptr @goal, align 4, !dbg !559, !tbaa !97
  %36 = sub nsw i32 %34, %35, !dbg !560
  %37 = call i32 @llvm.abs.i32(i32 %36, i1 true), !dbg !561
  %38 = icmp slt i32 %33, %37, !dbg !562
  br i1 %38, label %39, label %59, !dbg !563

39:                                               ; preds = %22
  %40 = load ptr, ptr @workList, align 8, !dbg !564, !tbaa !104
  %41 = load i32, ptr @listLength, align 4, !dbg !566, !tbaa !97
  %42 = load i32, ptr %3, align 4, !dbg !567, !tbaa !97
  %43 = add nsw i32 %41, %42, !dbg !568
  %44 = sub nsw i32 %43, 1, !dbg !569
  %45 = sext i32 %44 to i64, !dbg !564
  %46 = getelementptr inbounds i32, ptr %40, i64 %45, !dbg !564
  %47 = load i32, ptr %46, align 4, !dbg !570, !tbaa !97
  store i32 %47, ptr @best, align 4, !dbg !571, !tbaa !97
  %48 = load i32, ptr %3, align 4, !dbg !572, !tbaa !97
  store i32 %48, ptr @bestDepth, align 4, !dbg !573, !tbaa !97
  %49 = load ptr, ptr @solution, align 8, !dbg !574, !tbaa !210
  %50 = load ptr, ptr @combList, align 8, !dbg !575, !tbaa !210
  %51 = load i32, ptr %3, align 4, !dbg !576, !tbaa !97
  call void @saveSolution(ptr noundef %49, ptr noundef %50, i32 noundef %51), !dbg !577
  %52 = load i32, ptr @best, align 4, !dbg !578, !tbaa !97
  %53 = load i32, ptr @goal, align 4, !dbg !580, !tbaa !97
  %54 = icmp eq i32 %52, %53, !dbg !581
  br i1 %54, label %55, label %58, !dbg !582

55:                                               ; preds = %39
  %56 = load ptr, ptr @combList, align 8, !dbg !583, !tbaa !210
  %57 = load i32, ptr %3, align 4, !dbg !585, !tbaa !97
  call void @printSolution(ptr noundef %56, i32 noundef %57), !dbg !586
  store i32 1, ptr @stopSearch, align 4, !dbg !587, !tbaa !97
  br label %58, !dbg !588

58:                                               ; preds = %55, %39
  br label %59, !dbg !589

59:                                               ; preds = %58, %22
  br label %195, !dbg !590

60:                                               ; preds = %16
  call void @llvm.lifetime.start.p0(ptr %10) #8, !dbg !591
    #dbg_declare(ptr %10, !521, !DIExpression(), !592)
  call void @llvm.lifetime.start.p0(ptr %11) #8, !dbg !591
    #dbg_declare(ptr %11, !524, !DIExpression(), !593)
  call void @llvm.lifetime.start.p0(ptr %12) #8, !dbg !594
    #dbg_declare(ptr %12, !525, !DIExpression(), !595)
  store i32 1, ptr %5, align 4, !dbg !596, !tbaa !97
  br label %61, !dbg !598

61:                                               ; preds = %191, %60
  %62 = load i32, ptr %5, align 4, !dbg !599, !tbaa !97
  %63 = icmp sle i32 %62, 4, !dbg !601
  br i1 %63, label %64, label %194, !dbg !602

64:                                               ; preds = %61
  store i32 0, ptr %7, align 4, !dbg !603, !tbaa !97
  br label %65, !dbg !606

65:                                               ; preds = %187, %64
  %66 = load i32, ptr %7, align 4, !dbg !607, !tbaa !97
  %67 = load i32, ptr @listLength, align 4, !dbg !609, !tbaa !97
  %68 = load i32, ptr %3, align 4, !dbg !610, !tbaa !97
  %69 = add nsw i32 %67, %68, !dbg !611
  %70 = icmp slt i32 %66, %69, !dbg !612
  br i1 %70, label %71, label %190, !dbg !613

71:                                               ; preds = %65
  %72 = load i32, ptr %7, align 4, !dbg !614, !tbaa !97
  %73 = shl i32 1, %72, !dbg !617
  %74 = load i32, ptr %4, align 4, !dbg !618, !tbaa !97
  %75 = and i32 %73, %74, !dbg !619
  %76 = icmp ne i32 %75, 0, !dbg !620
  br i1 %76, label %77, label %78, !dbg !621

77:                                               ; preds = %71
  br label %187, !dbg !622

78:                                               ; preds = %71
  store i32 0, ptr %8, align 4, !dbg !623, !tbaa !97
  br label %79, !dbg !625

79:                                               ; preds = %183, %78
  %80 = load i32, ptr %8, align 4, !dbg !626, !tbaa !97
  %81 = load i32, ptr %7, align 4, !dbg !628, !tbaa !97
  %82 = icmp slt i32 %80, %81, !dbg !629
  br i1 %82, label %83, label %186, !dbg !630

83:                                               ; preds = %79
  %84 = load i32, ptr %8, align 4, !dbg !631, !tbaa !97
  %85 = shl i32 1, %84, !dbg !634
  %86 = load i32, ptr %4, align 4, !dbg !635, !tbaa !97
  %87 = and i32 %85, %86, !dbg !636
  %88 = icmp ne i32 %87, 0, !dbg !637
  br i1 %88, label %89, label %90, !dbg !638

89:                                               ; preds = %83
  br label %183, !dbg !639

90:                                               ; preds = %83
  %91 = load ptr, ptr @workList, align 8, !dbg !640, !tbaa !104
  %92 = load i32, ptr %7, align 4, !dbg !641, !tbaa !97
  %93 = sext i32 %92 to i64, !dbg !640
  %94 = getelementptr inbounds i32, ptr %91, i64 %93, !dbg !640
  %95 = load i32, ptr %94, align 4, !dbg !642, !tbaa !97
  store i32 %95, ptr %10, align 4, !dbg !643, !tbaa !97
  %96 = load ptr, ptr @workList, align 8, !dbg !644, !tbaa !104
  %97 = load i32, ptr %8, align 4, !dbg !645, !tbaa !97
  %98 = sext i32 %97 to i64, !dbg !644
  %99 = getelementptr inbounds i32, ptr %96, i64 %98, !dbg !644
  %100 = load i32, ptr %99, align 4, !dbg !646, !tbaa !97
  store i32 %100, ptr %11, align 4, !dbg !647, !tbaa !97
  %101 = load i32, ptr %5, align 4, !dbg !648, !tbaa !97
  %102 = icmp eq i32 %101, 3, !dbg !650
  br i1 %102, label %106, label %103, !dbg !651

103:                                              ; preds = %90
  %104 = load i32, ptr %5, align 4, !dbg !652, !tbaa !97
  %105 = icmp eq i32 %104, 4, !dbg !653
  br i1 %105, label %106, label %113, !dbg !654

106:                                              ; preds = %103, %90
  %107 = load i32, ptr %10, align 4, !dbg !655, !tbaa !97
  %108 = icmp eq i32 %107, 1, !dbg !656
  br i1 %108, label %112, label %109, !dbg !657

109:                                              ; preds = %106
  %110 = load i32, ptr %11, align 4, !dbg !658, !tbaa !97
  %111 = icmp eq i32 %110, 1, !dbg !659
  br i1 %111, label %112, label %113, !dbg !660

112:                                              ; preds = %109, %106
  br label %183, !dbg !661

113:                                              ; preds = %109, %103
  %114 = load i32, ptr %10, align 4, !dbg !662, !tbaa !97
  %115 = icmp eq i32 %114, 0, !dbg !664
  br i1 %115, label %119, label %116, !dbg !665

116:                                              ; preds = %113
  %117 = load i32, ptr %11, align 4, !dbg !666, !tbaa !97
  %118 = icmp eq i32 %117, 0, !dbg !667
  br i1 %118, label %119, label %120, !dbg !668

119:                                              ; preds = %116, %113
  br label %183, !dbg !669

120:                                              ; preds = %116
  %121 = load i32, ptr %5, align 4, !dbg !670, !tbaa !97
  %122 = icmp eq i32 %121, 4, !dbg !672
  br i1 %122, label %123, label %129, !dbg !673

123:                                              ; preds = %120
  %124 = load i32, ptr %10, align 4, !dbg !674, !tbaa !97
  %125 = load i32, ptr %11, align 4, !dbg !675, !tbaa !97
  %126 = srem i32 %124, %125, !dbg !676
  %127 = icmp ne i32 %126, 0, !dbg !677
  br i1 %127, label %128, label %129, !dbg !678

128:                                              ; preds = %123
  br label %183, !dbg !679

129:                                              ; preds = %123, %120
  %130 = load i32, ptr %5, align 4, !dbg !680, !tbaa !97
  %131 = icmp eq i32 %130, 4, !dbg !682
  br i1 %131, label %135, label %132, !dbg !683

132:                                              ; preds = %129
  %133 = load i32, ptr %5, align 4, !dbg !684, !tbaa !97
  %134 = icmp eq i32 %133, 2, !dbg !685
  br i1 %134, label %135, label %143, !dbg !686

135:                                              ; preds = %132, %129
  %136 = load i32, ptr %10, align 4, !dbg !687, !tbaa !97
  %137 = load i32, ptr %11, align 4, !dbg !688, !tbaa !97
  %138 = icmp slt i32 %136, %137, !dbg !689
  br i1 %138, label %139, label %143, !dbg !690

139:                                              ; preds = %135
  %140 = load i32, ptr %10, align 4, !dbg !691, !tbaa !97
  store i32 %140, ptr %12, align 4, !dbg !693, !tbaa !97
  %141 = load i32, ptr %11, align 4, !dbg !694, !tbaa !97
  store i32 %141, ptr %10, align 4, !dbg !695, !tbaa !97
  %142 = load i32, ptr %12, align 4, !dbg !696, !tbaa !97
  store i32 %142, ptr %11, align 4, !dbg !697, !tbaa !97
  br label %143, !dbg !698

143:                                              ; preds = %139, %135, %132
  %144 = load i32, ptr %4, align 4, !dbg !699, !tbaa !97
  %145 = load i32, ptr %7, align 4, !dbg !700, !tbaa !97
  %146 = shl i32 1, %145, !dbg !701
  %147 = or i32 %144, %146, !dbg !702
  %148 = load i32, ptr %8, align 4, !dbg !703, !tbaa !97
  %149 = shl i32 1, %148, !dbg !704
  %150 = or i32 %147, %149, !dbg !705
  store i32 %150, ptr %6, align 4, !dbg !706, !tbaa !97
  %151 = load i32, ptr %10, align 4, !dbg !707, !tbaa !97
  %152 = load ptr, ptr @combList, align 8, !dbg !708, !tbaa !210
  %153 = load i32, ptr %3, align 4, !dbg !709, !tbaa !97
  %154 = sext i32 %153 to i64, !dbg !708
  %155 = getelementptr inbounds %struct.Comb, ptr %152, i64 %154, !dbg !708
  %156 = getelementptr inbounds nuw %struct.Comb, ptr %155, i32 0, i32 0, !dbg !710
  store i32 %151, ptr %156, align 4, !dbg !711, !tbaa !321
  %157 = load i32, ptr %11, align 4, !dbg !712, !tbaa !97
  %158 = load ptr, ptr @combList, align 8, !dbg !713, !tbaa !210
  %159 = load i32, ptr %3, align 4, !dbg !714, !tbaa !97
  %160 = sext i32 %159 to i64, !dbg !713
  %161 = getelementptr inbounds %struct.Comb, ptr %158, i64 %160, !dbg !713
  %162 = getelementptr inbounds nuw %struct.Comb, ptr %161, i32 0, i32 1, !dbg !715
  store i32 %157, ptr %162, align 4, !dbg !716, !tbaa !330
  %163 = load i32, ptr %5, align 4, !dbg !717, !tbaa !97
  %164 = load ptr, ptr @combList, align 8, !dbg !718, !tbaa !210
  %165 = load i32, ptr %3, align 4, !dbg !719, !tbaa !97
  %166 = sext i32 %165 to i64, !dbg !718
  %167 = getelementptr inbounds %struct.Comb, ptr %164, i64 %166, !dbg !718
  %168 = getelementptr inbounds nuw %struct.Comb, ptr %167, i32 0, i32 2, !dbg !720
  store i32 %163, ptr %168, align 4, !dbg !721, !tbaa !283
  %169 = load ptr, ptr @combList, align 8, !dbg !722, !tbaa !210
  %170 = load i32, ptr %3, align 4, !dbg !723, !tbaa !97
  %171 = sext i32 %170 to i64, !dbg !722
  %172 = getelementptr inbounds %struct.Comb, ptr %169, i64 %171, !dbg !722
  %173 = call i32 @calculate(ptr noundef %172), !dbg !724
  %174 = load ptr, ptr @workList, align 8, !dbg !725, !tbaa !104
  %175 = load i32, ptr @listLength, align 4, !dbg !726, !tbaa !97
  %176 = load i32, ptr %3, align 4, !dbg !727, !tbaa !97
  %177 = add nsw i32 %175, %176, !dbg !728
  %178 = sext i32 %177 to i64, !dbg !725
  %179 = getelementptr inbounds i32, ptr %174, i64 %178, !dbg !725
  store i32 %173, ptr %179, align 4, !dbg !729, !tbaa !97
  %180 = load i32, ptr %3, align 4, !dbg !730, !tbaa !97
  %181 = add nsw i32 %180, 1, !dbg !731
  %182 = load i32, ptr %6, align 4, !dbg !732, !tbaa !97
  call void @recSearch(i32 noundef %181, i32 noundef %182), !dbg !733
  br label %183, !dbg !734

183:                                              ; preds = %143, %128, %119, %112, %89
  %184 = load i32, ptr %8, align 4, !dbg !735, !tbaa !97
  %185 = add nsw i32 %184, 1, !dbg !736
  store i32 %185, ptr %8, align 4, !dbg !737, !tbaa !97
  br label %79, !dbg !738, !llvm.loop !739

186:                                              ; preds = %79
  br label %187, !dbg !742

187:                                              ; preds = %186, %77
  %188 = load i32, ptr %7, align 4, !dbg !743, !tbaa !97
  %189 = add nsw i32 %188, 1, !dbg !744
  store i32 %189, ptr %7, align 4, !dbg !745, !tbaa !97
  br label %65, !dbg !746, !llvm.loop !747

190:                                              ; preds = %65
  br label %191, !dbg !750

191:                                              ; preds = %190
  %192 = load i32, ptr %5, align 4, !dbg !751, !tbaa !97
  %193 = add nsw i32 %192, 1, !dbg !752
  store i32 %193, ptr %5, align 4, !dbg !753, !tbaa !97
  br label %61, !dbg !754, !llvm.loop !755

194:                                              ; preds = %61
  call void @llvm.lifetime.end.p0(ptr %12) #8, !dbg !758
  call void @llvm.lifetime.end.p0(ptr %11) #8, !dbg !758
  call void @llvm.lifetime.end.p0(ptr %10) #8, !dbg !758
  br label %195

195:                                              ; preds = %194, %59
  store i32 0, ptr %9, align 4, !dbg !759
  br label %196, !dbg !759

196:                                              ; preds = %195, %15
  call void @llvm.lifetime.end.p0(ptr %8) #8, !dbg !759
  call void @llvm.lifetime.end.p0(ptr %7) #8, !dbg !759
  call void @llvm.lifetime.end.p0(ptr %6) #8, !dbg !759
  call void @llvm.lifetime.end.p0(ptr %5) #8, !dbg !759
  %197 = load i32, ptr %9, align 4
  switch i32 %197, label %199 [
    i32 0, label %198
    i32 1, label %198
  ]

198:                                              ; preds = %196, %196
  ret void, !dbg !760

199:                                              ; preds = %196
  unreachable
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #6

; Function Attrs: nounwind uwtable
define dso_local void @doSearch() #0 !dbg !761 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #8, !dbg !766
    #dbg_declare(ptr %1, !765, !DIExpression(), !767)
  store i32 0, ptr %1, align 4, !dbg !768, !tbaa !97
  br label %3, !dbg !770

3:                                                ; preds = %28, %0
  %4 = load i32, ptr %1, align 4, !dbg !771, !tbaa !97
  %5 = load i32, ptr @listLength, align 4, !dbg !773, !tbaa !97
  %6 = icmp slt i32 %4, %5, !dbg !774
  br i1 %6, label %7, label %31, !dbg !775

7:                                                ; preds = %3
  %8 = load ptr, ptr @workList, align 8, !dbg !776, !tbaa !104
  %9 = load i32, ptr %1, align 4, !dbg !778, !tbaa !97
  %10 = sext i32 %9 to i64, !dbg !776
  %11 = getelementptr inbounds i32, ptr %8, i64 %10, !dbg !776
  %12 = load i32, ptr %11, align 4, !dbg !776, !tbaa !97
  %13 = load i32, ptr @goal, align 4, !dbg !779, !tbaa !97
  %14 = sub nsw i32 %12, %13, !dbg !780
  %15 = call i32 @llvm.abs.i32(i32 %14, i1 true), !dbg !781
  %16 = load i32, ptr @best, align 4, !dbg !782, !tbaa !97
  %17 = load i32, ptr @goal, align 4, !dbg !783, !tbaa !97
  %18 = sub nsw i32 %16, %17, !dbg !784
  %19 = call i32 @llvm.abs.i32(i32 %18, i1 true), !dbg !785
  %20 = icmp slt i32 %15, %19, !dbg !786
  br i1 %20, label %21, label %27, !dbg !787

21:                                               ; preds = %7
  %22 = load ptr, ptr @workList, align 8, !dbg !788, !tbaa !104
  %23 = load i32, ptr %1, align 4, !dbg !790, !tbaa !97
  %24 = sext i32 %23 to i64, !dbg !788
  %25 = getelementptr inbounds i32, ptr %22, i64 %24, !dbg !788
  %26 = load i32, ptr %25, align 4, !dbg !791, !tbaa !97
  store i32 %26, ptr @best, align 4, !dbg !792, !tbaa !97
  br label %27, !dbg !793

27:                                               ; preds = %21, %7
  br label %28, !dbg !794

28:                                               ; preds = %27
  %29 = load i32, ptr %1, align 4, !dbg !795, !tbaa !97
  %30 = add nsw i32 %29, 1, !dbg !796
  store i32 %30, ptr %1, align 4, !dbg !797, !tbaa !97
  br label %3, !dbg !798, !llvm.loop !799

31:                                               ; preds = %3
  %32 = load i32, ptr @best, align 4, !dbg !802, !tbaa !97
  %33 = load i32, ptr @goal, align 4, !dbg !804, !tbaa !97
  %34 = icmp eq i32 %32, %33, !dbg !805
  br i1 %34, label %35, label %37, !dbg !806

35:                                               ; preds = %31
  %36 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !807
  store i32 1, ptr %2, align 4
  br label %57, !dbg !809

37:                                               ; preds = %31
  store i32 1, ptr @dmax, align 4, !dbg !810, !tbaa !97
  br label %38, !dbg !812

38:                                               ; preds = %47, %37
  %39 = load i32, ptr @dmax, align 4, !dbg !813, !tbaa !97
  %40 = load i32, ptr @listLength, align 4, !dbg !815, !tbaa !97
  %41 = icmp slt i32 %39, %40, !dbg !816
  br i1 %41, label %42, label %50, !dbg !817

42:                                               ; preds = %38
  call void @recSearch(i32 noundef 0, i32 noundef 0), !dbg !818
  %43 = load i32, ptr @stopSearch, align 4, !dbg !820, !tbaa !97
  %44 = icmp ne i32 %43, 0, !dbg !822
  br i1 %44, label %45, label %46, !dbg !823

45:                                               ; preds = %42
  br label %50, !dbg !824

46:                                               ; preds = %42
  br label %47, !dbg !825

47:                                               ; preds = %46
  %48 = load i32, ptr @dmax, align 4, !dbg !826, !tbaa !97
  %49 = add nsw i32 %48, 1, !dbg !827
  store i32 %49, ptr @dmax, align 4, !dbg !828, !tbaa !97
  br label %38, !dbg !829, !llvm.loop !830

50:                                               ; preds = %45, %38
  %51 = load i32, ptr @stopSearch, align 4, !dbg !833, !tbaa !97
  %52 = icmp eq i32 %51, 0, !dbg !835
  br i1 %52, label %53, label %56, !dbg !836

53:                                               ; preds = %50
  %54 = load ptr, ptr @solution, align 8, !dbg !837, !tbaa !210
  %55 = load i32, ptr @bestDepth, align 4, !dbg !838, !tbaa !97
  call void @printSolution(ptr noundef %54, i32 noundef %55), !dbg !839
  br label %56, !dbg !839

56:                                               ; preds = %53, %50
  store i32 0, ptr %2, align 4, !dbg !840
  br label %57, !dbg !840

57:                                               ; preds = %56, %35
  call void @llvm.lifetime.end.p0(ptr %1) #8, !dbg !840
  %58 = load i32, ptr %2, align 4
  switch i32 %58, label %60 [
    i32 0, label %59
    i32 1, label %59
  ]

59:                                               ; preds = %57, %57
  ret void, !dbg !841

60:                                               ; preds = %57
  unreachable
}

; Function Attrs: nounwind uwtable
define dso_local i32 @getInput() #0 !dbg !842 {
  %1 = alloca [16 x i32], align 16
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #8, !dbg !852
    #dbg_declare(ptr %1, !846, !DIExpression(), !853)
  call void @llvm.lifetime.start.p0(ptr %2) #8, !dbg !854
    #dbg_declare(ptr %2, !850, !DIExpression(), !855)
  store i32 0, ptr %2, align 4, !dbg !856, !tbaa !97
  call void @llvm.lifetime.start.p0(ptr %3) #8, !dbg !857
    #dbg_declare(ptr %3, !851, !DIExpression(), !858)
  %4 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 0, !dbg !859
  store i32 13, ptr %4, align 16, !dbg !860, !tbaa !97
  %5 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 1, !dbg !861
  store i32 32, ptr %5, align 4, !dbg !862, !tbaa !97
  %6 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 2, !dbg !863
  store i32 14, ptr %6, align 8, !dbg !864, !tbaa !97
  %7 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 3, !dbg !865
  store i32 1412, ptr %7, align 4, !dbg !866, !tbaa !97
  br label %8, !dbg !867

8:                                                ; preds = %16, %0
  %9 = call i32 @getchar(), !dbg !868
  store i32 %9, ptr %3, align 4, !dbg !869, !tbaa !97
  %10 = icmp ne i32 %9, 10, !dbg !870
  br i1 %10, label %11, label %14, !dbg !871

11:                                               ; preds = %8
  %12 = load i32, ptr %3, align 4, !dbg !872, !tbaa !97
  %13 = icmp ne i32 %12, -1, !dbg !873
  br label %14

14:                                               ; preds = %11, %8
  %15 = phi i1 [ false, %8 ], [ %13, %11 ], !dbg !874
  br i1 %15, label %16, label %27, !dbg !875

16:                                               ; preds = %14
  %17 = load i32, ptr %3, align 4, !dbg !876, !tbaa !97
  %18 = load ptr, ptr @stdin, align 8, !dbg !878, !tbaa !116
  %19 = call i32 @ungetc(i32 noundef %17, ptr noundef %18), !dbg !879
  %20 = load ptr, ptr @stdin, align 8, !dbg !880, !tbaa !116
  %21 = load i32, ptr %2, align 4, !dbg !881, !tbaa !97
  %22 = sext i32 %21 to i64, !dbg !882
  %23 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 %22, !dbg !882
  %24 = call i32 (ptr, ptr, ...) @__isoc99_fscanf(ptr noundef %20, ptr noundef @.str.2, ptr noundef %23), !dbg !883
  %25 = load i32, ptr %2, align 4, !dbg !884, !tbaa !97
  %26 = add nsw i32 %25, 1, !dbg !885
  store i32 %26, ptr %2, align 4, !dbg !886, !tbaa !97
  br label %8, !dbg !867, !llvm.loop !887

27:                                               ; preds = %14
  %28 = load i32, ptr %2, align 4, !dbg !889, !tbaa !97
  %29 = icmp eq i32 %28, 0, !dbg !891
  br i1 %29, label %30, label %31, !dbg !892

30:                                               ; preds = %27
  store i32 4, ptr %2, align 4, !dbg !893, !tbaa !97
  br label %31, !dbg !894

31:                                               ; preds = %30, %27
  %32 = load i32, ptr %2, align 4, !dbg !895, !tbaa !97
  %33 = sub nsw i32 %32, 1, !dbg !896
  store i32 %33, ptr @listLength, align 4, !dbg !897, !tbaa !97
  %34 = load i32, ptr @listLength, align 4, !dbg !898, !tbaa !97
  %35 = sext i32 %34 to i64, !dbg !899
  %36 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 %35, !dbg !899
  %37 = load i32, ptr %36, align 4, !dbg !900, !tbaa !97
  store i32 %37, ptr @goal, align 4, !dbg !901, !tbaa !97
  %38 = load i32, ptr @listLength, align 4, !dbg !902, !tbaa !97
  %39 = mul nsw i32 2, %38, !dbg !903
  %40 = call ptr @newWorkList(i32 noundef %39), !dbg !904
  store ptr %40, ptr @workList, align 8, !dbg !905, !tbaa !104
  %41 = load i32, ptr @listLength, align 4, !dbg !906, !tbaa !97
  %42 = call ptr @newCombList(i32 noundef %41), !dbg !907
  store ptr %42, ptr @combList, align 8, !dbg !908, !tbaa !210
  %43 = load i32, ptr @listLength, align 4, !dbg !909, !tbaa !97
  %44 = call ptr @newCombList(i32 noundef %43), !dbg !910
  store ptr %44, ptr @solution, align 8, !dbg !911, !tbaa !210
  %45 = load ptr, ptr @workList, align 8, !dbg !912, !tbaa !104
  %46 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 0, !dbg !913
  %47 = load i32, ptr @listLength, align 4, !dbg !914, !tbaa !97
  call void @initWorkList(ptr noundef %45, ptr noundef %46, i32 noundef %47), !dbg !915
  %48 = load ptr, ptr @combList, align 8, !dbg !916, !tbaa !210
  %49 = load i32, ptr @listLength, align 4, !dbg !917, !tbaa !97
  call void @initCombList(ptr noundef %48, i32 noundef %49), !dbg !918
  %50 = load ptr, ptr @solution, align 8, !dbg !919, !tbaa !210
  %51 = load i32, ptr @listLength, align 4, !dbg !920, !tbaa !97
  call void @initCombList(ptr noundef %50, i32 noundef %51), !dbg !921
  %52 = load i32, ptr @listLength, align 4, !dbg !922, !tbaa !97
  call void @llvm.lifetime.end.p0(ptr %3) #8, !dbg !923
  call void @llvm.lifetime.end.p0(ptr %2) #8, !dbg !923
  call void @llvm.lifetime.end.p0(ptr %1) #8, !dbg !923
  ret i32 %52, !dbg !924
}

; Function Attrs: inlinehint nounwind uwtable
define available_externally i32 @getchar() #7 !dbg !925 {
  %1 = load ptr, ptr @stdin, align 8, !dbg !927, !tbaa !116
  %2 = call i32 @getc(ptr noundef %1), !dbg !928
  ret i32 %2, !dbg !929
}

declare !dbg !930 i32 @ungetc(i32 noundef, ptr noundef) #5

declare !dbg !933 i32 @__isoc99_fscanf(ptr noundef, ptr noundef, ...) #5

; Function Attrs: nounwind uwtable
define dso_local void @search() #0 !dbg !934 {
  store i32 0, ptr @stopSearch, align 4, !dbg !935, !tbaa !97
  store i32 0, ptr @nbNodes, align 4, !dbg !936, !tbaa !97
  call void @doSearch(), !dbg !937
  ret void, !dbg !938
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !939 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !97
    #dbg_declare(ptr %4, !944, !DIExpression(), !946)
  store ptr %1, ptr %5, align 8, !tbaa !947
    #dbg_declare(ptr %5, !945, !DIExpression(), !950)
  %6 = call i32 @getInput(), !dbg !951
  %7 = icmp ne i32 %6, 0, !dbg !953
  br i1 %7, label %8, label %9, !dbg !954

8:                                                ; preds = %2
  call void @search(), !dbg !955
  br label %9, !dbg !955

9:                                                ; preds = %8, %2
  ret i32 0, !dbg !956
}

declare !dbg !957 i32 @getc(ptr noundef) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allocsize(0,1) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { inlinehint nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nounwind }
attributes #9 = { nounwind allocsize(0,1) }
attributes #10 = { noreturn nounwind }

!llvm.dbg.cu = !{!50}
!llvm.module.flags = !{!80, !81, !82, !83, !84}
!llvm.ident = !{!85}
!llvm.errno.tbaa = !{!86}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 85, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/exptree.c", directory: ".", checksumkind: CSK_MD5, checksum: "26c5dd28583cde80d3f4d23ebd956fea")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 29)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 103, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 288, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 36)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 171, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 3)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 175, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 2)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 176, type: !19, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 177, type: !19, isLocal: true, isDefinition: true)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !2, line: 178, type: !19, isLocal: true, isDefinition: true)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !2, line: 179, type: !19, isLocal: true, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(scope: null, file: !2, line: 181, type: !32, isLocal: true, isDefinition: true)
!32 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !33)
!33 = !{!34}
!34 = !DISubrange(count: 6)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(scope: null, file: !2, line: 184, type: !32, isLocal: true, isDefinition: true)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(scope: null, file: !2, line: 186, type: !14, isLocal: true, isDefinition: true)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !2, line: 186, type: !14, isLocal: true, isDefinition: true)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(scope: null, file: !2, line: 189, type: !19, isLocal: true, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !2, line: 200, type: !45, isLocal: true, isDefinition: true)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !46)
!46 = !{!47}
!47 = !DISubrange(count: 4)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(name: "stopSearch", scope: !50, file: !2, line: 64, type: !53, isLocal: true, isDefinition: true)
!50 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !51, globals: !61, splitDebugInlining: false, nameTableKind: None)
!51 = !{!52, !54}
!52 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !53, size: 64)
!53 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!54 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !55, size: 64)
!55 = !DIDerivedType(tag: DW_TAG_typedef, name: "Comb", file: !2, line: 53, baseType: !56)
!56 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 48, size: 96, elements: !57)
!57 = !{!58, !59, !60}
!58 = !DIDerivedType(tag: DW_TAG_member, name: "operand1", scope: !56, file: !2, line: 50, baseType: !53, size: 32)
!59 = !DIDerivedType(tag: DW_TAG_member, name: "operand2", scope: !56, file: !2, line: 50, baseType: !53, size: 32, offset: 32)
!60 = !DIDerivedType(tag: DW_TAG_member, name: "operation", scope: !56, file: !2, line: 51, baseType: !53, size: 32, offset: 64)
!61 = !{!0, !7, !12, !17, !22, !24, !26, !28, !30, !35, !37, !39, !41, !43, !62, !64, !66, !68, !70, !72, !48, !74, !76, !78}
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(name: "goal", scope: !50, file: !2, line: 57, type: !53, isLocal: true, isDefinition: true)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(name: "listLength", scope: !50, file: !2, line: 58, type: !53, isLocal: true, isDefinition: true)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(name: "workList", scope: !50, file: !2, line: 59, type: !52, isLocal: true, isDefinition: true)
!68 = !DIGlobalVariableExpression(var: !69, expr: !DIExpression())
!69 = distinct !DIGlobalVariable(name: "combList", scope: !50, file: !2, line: 60, type: !54, isLocal: true, isDefinition: true)
!70 = !DIGlobalVariableExpression(var: !71, expr: !DIExpression())
!71 = distinct !DIGlobalVariable(name: "solution", scope: !50, file: !2, line: 61, type: !54, isLocal: true, isDefinition: true)
!72 = !DIGlobalVariableExpression(var: !73, expr: !DIExpression())
!73 = distinct !DIGlobalVariable(name: "dmax", scope: !50, file: !2, line: 63, type: !53, isLocal: true, isDefinition: true)
!74 = !DIGlobalVariableExpression(var: !75, expr: !DIExpression())
!75 = distinct !DIGlobalVariable(name: "nbNodes", scope: !50, file: !2, line: 67, type: !53, isLocal: true, isDefinition: true)
!76 = !DIGlobalVariableExpression(var: !77, expr: !DIExpression())
!77 = distinct !DIGlobalVariable(name: "best", scope: !50, file: !2, line: 62, type: !53, isLocal: true, isDefinition: true)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(name: "bestDepth", scope: !50, file: !2, line: 65, type: !53, isLocal: true, isDefinition: true)
!80 = !{i32 7, !"Dwarf Version", i32 5}
!81 = !{i32 2, !"Debug Info Version", i32 3}
!82 = !{i32 8, !"PIC Level", i32 2}
!83 = !{i32 7, !"PIE Level", i32 2}
!84 = !{i32 7, !"uwtable", i32 2}
!85 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!86 = !{!87, !88, i64 0}
!87 = !{!"__libc_errno", !88, i64 0}
!88 = !{!"int", !89, i64 0}
!89 = !{!"omnipotent char", !90, i64 0}
!90 = !{!"Simple C/C++ TBAA"}
!91 = distinct !DISubprogram(name: "newWorkList", scope: !2, file: !2, line: 72, type: !92, scopeLine: 78, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !94, keyInstructions: true)
!92 = !DISubroutineType(types: !93)
!93 = !{!52, !53}
!94 = !{!95, !96}
!95 = !DILocalVariable(name: "length", arg: 1, scope: !91, file: !2, line: 72, type: !53)
!96 = !DILocalVariable(name: "newList", scope: !91, file: !2, line: 79, type: !52)
!97 = !{!88, !88, i64 0}
!98 = !DILocation(line: 72, column: 23, scope: !91)
!99 = !DILocation(line: 79, column: 5, scope: !91)
!100 = !DILocation(line: 79, column: 10, scope: !91)
!101 = !DILocation(line: 79, column: 36, scope: !91)
!102 = !DILocation(line: 79, column: 28, scope: !91, atomGroup: 1, atomRank: 2)
!103 = !DILocation(line: 79, column: 10, scope: !91, atomGroup: 1, atomRank: 1)
!104 = !{!105, !105, i64 0}
!105 = !{!"p1 int", !106, i64 0}
!106 = !{!"any pointer", !89, i64 0}
!107 = !DILocation(line: 81, column: 9, scope: !108)
!108 = distinct !DILexicalBlock(scope: !91, file: !2, line: 81, column: 9)
!109 = !DILocation(line: 81, column: 9, scope: !108, atomGroup: 2, atomRank: 2)
!110 = !DILocation(line: 81, column: 9, scope: !108, atomGroup: 2, atomRank: 1)
!111 = !DILocation(line: 81, column: 26, scope: !108, atomGroup: 4, atomRank: 2)
!112 = !DILocation(line: 88, column: 1, scope: !91)
!113 = !DILocation(line: 81, column: 19, scope: !108, atomGroup: 4, atomRank: 1)
!114 = !DILocation(line: 85, column: 11, scope: !115)
!115 = distinct !DILexicalBlock(scope: !108, file: !2, line: 84, column: 5)
!116 = !{!117, !117, i64 0}
!117 = !{!"p1 _ZTS8_IO_FILE", !106, i64 0}
!118 = !DILocation(line: 85, column: 2, scope: !115)
!119 = !DILocation(line: 86, column: 2, scope: !115)
!120 = !DISubprogram(name: "calloc", scope: !121, file: !121, line: 679, type: !122, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!121 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!122 = !DISubroutineType(types: !123)
!123 = !{!124, !125, !125}
!124 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!125 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !126, line: 18, baseType: !127)
!126 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!127 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!128 = !DISubprogram(name: "fprintf", scope: !129, file: !129, line: 364, type: !130, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!129 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!130 = !DISubroutineType(types: !131)
!131 = !{!53, !132, !195, null}
!132 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !133)
!133 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !134, size: 64)
!134 = !DIDerivedType(tag: DW_TAG_typedef, name: "FILE", file: !135, line: 7, baseType: !136)
!135 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/FILE.h", directory: "", checksumkind: CSK_MD5, checksum: "571f9fb6223c42439075fdde11a0de5d")
!136 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_FILE", file: !137, line: 51, size: 1728, elements: !138)
!137 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/struct_FILE.h", directory: "", checksumkind: CSK_MD5, checksum: "fb9728f37a625f64c00e558d69e0dbad")
!138 = !{!139, !140, !142, !143, !144, !145, !146, !147, !148, !149, !150, !151, !152, !155, !157, !158, !159, !163, !167, !169, !171, !172, !175, !177, !180, !183, !184, !185, !187, !188, !189, !191}
!139 = !DIDerivedType(tag: DW_TAG_member, name: "_flags", scope: !136, file: !137, line: 53, baseType: !53, size: 32)
!140 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_ptr", scope: !136, file: !137, line: 56, baseType: !141, size: 64, offset: 64)
!141 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!142 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_end", scope: !136, file: !137, line: 57, baseType: !141, size: 64, offset: 128)
!143 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_base", scope: !136, file: !137, line: 58, baseType: !141, size: 64, offset: 192)
!144 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_base", scope: !136, file: !137, line: 59, baseType: !141, size: 64, offset: 256)
!145 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_ptr", scope: !136, file: !137, line: 60, baseType: !141, size: 64, offset: 320)
!146 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_end", scope: !136, file: !137, line: 61, baseType: !141, size: 64, offset: 384)
!147 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_buf_base", scope: !136, file: !137, line: 62, baseType: !141, size: 64, offset: 448)
!148 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_buf_end", scope: !136, file: !137, line: 63, baseType: !141, size: 64, offset: 512)
!149 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_save_base", scope: !136, file: !137, line: 66, baseType: !141, size: 64, offset: 576)
!150 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_backup_base", scope: !136, file: !137, line: 67, baseType: !141, size: 64, offset: 640)
!151 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_save_end", scope: !136, file: !137, line: 68, baseType: !141, size: 64, offset: 704)
!152 = !DIDerivedType(tag: DW_TAG_member, name: "_markers", scope: !136, file: !137, line: 70, baseType: !153, size: 64, offset: 768)
!153 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !154, size: 64)
!154 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_marker", file: !137, line: 38, flags: DIFlagFwdDecl)
!155 = !DIDerivedType(tag: DW_TAG_member, name: "_chain", scope: !136, file: !137, line: 72, baseType: !156, size: 64, offset: 832)
!156 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !136, size: 64)
!157 = !DIDerivedType(tag: DW_TAG_member, name: "_fileno", scope: !136, file: !137, line: 74, baseType: !53, size: 32, offset: 896)
!158 = !DIDerivedType(tag: DW_TAG_member, name: "_flags2", scope: !136, file: !137, line: 75, baseType: !53, size: 24, offset: 928, flags: DIFlagBitField, extraData: i64 928)
!159 = !DIDerivedType(tag: DW_TAG_member, name: "_short_backupbuf", scope: !136, file: !137, line: 77, baseType: !160, size: 8, offset: 952)
!160 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 8, elements: !161)
!161 = !{!162}
!162 = !DISubrange(count: 1)
!163 = !DIDerivedType(tag: DW_TAG_member, name: "_old_offset", scope: !136, file: !137, line: 78, baseType: !164, size: 64, offset: 960)
!164 = !DIDerivedType(tag: DW_TAG_typedef, name: "__off_t", file: !165, line: 152, baseType: !166)
!165 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!166 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!167 = !DIDerivedType(tag: DW_TAG_member, name: "_cur_column", scope: !136, file: !137, line: 81, baseType: !168, size: 16, offset: 1024)
!168 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!169 = !DIDerivedType(tag: DW_TAG_member, name: "_vtable_offset", scope: !136, file: !137, line: 82, baseType: !170, size: 8, offset: 1040)
!170 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!171 = !DIDerivedType(tag: DW_TAG_member, name: "_shortbuf", scope: !136, file: !137, line: 83, baseType: !160, size: 8, offset: 1048)
!172 = !DIDerivedType(tag: DW_TAG_member, name: "_lock", scope: !136, file: !137, line: 85, baseType: !173, size: 64, offset: 1088)
!173 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !174, size: 64)
!174 = !DIDerivedType(tag: DW_TAG_typedef, name: "_IO_lock_t", file: !137, line: 45, baseType: null)
!175 = !DIDerivedType(tag: DW_TAG_member, name: "_offset", scope: !136, file: !137, line: 93, baseType: !176, size: 64, offset: 1152)
!176 = !DIDerivedType(tag: DW_TAG_typedef, name: "__off64_t", file: !165, line: 153, baseType: !166)
!177 = !DIDerivedType(tag: DW_TAG_member, name: "_codecvt", scope: !136, file: !137, line: 95, baseType: !178, size: 64, offset: 1216)
!178 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !179, size: 64)
!179 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_codecvt", file: !137, line: 39, flags: DIFlagFwdDecl)
!180 = !DIDerivedType(tag: DW_TAG_member, name: "_wide_data", scope: !136, file: !137, line: 96, baseType: !181, size: 64, offset: 1280)
!181 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !182, size: 64)
!182 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_wide_data", file: !137, line: 40, flags: DIFlagFwdDecl)
!183 = !DIDerivedType(tag: DW_TAG_member, name: "_freeres_list", scope: !136, file: !137, line: 97, baseType: !156, size: 64, offset: 1344)
!184 = !DIDerivedType(tag: DW_TAG_member, name: "_freeres_buf", scope: !136, file: !137, line: 98, baseType: !124, size: 64, offset: 1408)
!185 = !DIDerivedType(tag: DW_TAG_member, name: "_prevchain", scope: !136, file: !137, line: 99, baseType: !186, size: 64, offset: 1472)
!186 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !156, size: 64)
!187 = !DIDerivedType(tag: DW_TAG_member, name: "_mode", scope: !136, file: !137, line: 100, baseType: !53, size: 32, offset: 1536)
!188 = !DIDerivedType(tag: DW_TAG_member, name: "_unused3", scope: !136, file: !137, line: 102, baseType: !53, size: 32, offset: 1568)
!189 = !DIDerivedType(tag: DW_TAG_member, name: "_total_written", scope: !136, file: !137, line: 104, baseType: !190, size: 64, offset: 1600)
!190 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !165, line: 45, baseType: !127)
!191 = !DIDerivedType(tag: DW_TAG_member, name: "_unused2", scope: !136, file: !137, line: 109, baseType: !192, size: 64, offset: 1664)
!192 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !193)
!193 = !{!194}
!194 = !DISubrange(count: 8)
!195 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !196)
!196 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !197, size: 64)
!197 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!198 = distinct !DISubprogram(name: "newCombList", scope: !2, file: !2, line: 90, type: !199, scopeLine: 96, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !201, keyInstructions: true)
!199 = !DISubroutineType(types: !200)
!200 = !{!54, !53}
!201 = !{!202, !203}
!202 = !DILocalVariable(name: "length", arg: 1, scope: !198, file: !2, line: 90, type: !53)
!203 = !DILocalVariable(name: "newList", scope: !198, file: !2, line: 97, type: !54)
!204 = !DILocation(line: 90, column: 24, scope: !198)
!205 = !DILocation(line: 97, column: 5, scope: !198)
!206 = !DILocation(line: 97, column: 11, scope: !198)
!207 = !DILocation(line: 97, column: 38, scope: !198)
!208 = !DILocation(line: 97, column: 30, scope: !198, atomGroup: 1, atomRank: 2)
!209 = !DILocation(line: 97, column: 11, scope: !198, atomGroup: 1, atomRank: 1)
!210 = !{!106, !106, i64 0}
!211 = !DILocation(line: 99, column: 9, scope: !212)
!212 = distinct !DILexicalBlock(scope: !198, file: !2, line: 99, column: 9)
!213 = !DILocation(line: 99, column: 9, scope: !212, atomGroup: 2, atomRank: 2)
!214 = !DILocation(line: 99, column: 9, scope: !212, atomGroup: 2, atomRank: 1)
!215 = !DILocation(line: 99, column: 26, scope: !212, atomGroup: 4, atomRank: 2)
!216 = !DILocation(line: 106, column: 1, scope: !198)
!217 = !DILocation(line: 99, column: 19, scope: !212, atomGroup: 4, atomRank: 1)
!218 = !DILocation(line: 103, column: 11, scope: !219)
!219 = distinct !DILexicalBlock(scope: !212, file: !2, line: 102, column: 5)
!220 = !DILocation(line: 103, column: 2, scope: !219)
!221 = !DILocation(line: 104, column: 2, scope: !219)
!222 = distinct !DISubprogram(name: "initWorkList", scope: !2, file: !2, line: 108, type: !223, scopeLine: 110, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !225, keyInstructions: true)
!223 = !DISubroutineType(types: !224)
!224 = !{null, !52, !52, !53}
!225 = !{!226, !227, !228, !229}
!226 = !DILocalVariable(name: "workList", arg: 1, scope: !222, file: !2, line: 108, type: !52)
!227 = !DILocalVariable(name: "givenList", arg: 2, scope: !222, file: !2, line: 108, type: !52)
!228 = !DILocalVariable(name: "length", arg: 3, scope: !222, file: !2, line: 108, type: !53)
!229 = !DILocalVariable(name: "i", scope: !222, file: !2, line: 111, type: !53)
!230 = !DILocation(line: 108, column: 25, scope: !222)
!231 = !DILocation(line: 108, column: 40, scope: !222)
!232 = !DILocation(line: 108, column: 55, scope: !222)
!233 = !DILocation(line: 111, column: 5, scope: !222)
!234 = !DILocation(line: 111, column: 9, scope: !222)
!235 = !DILocation(line: 113, column: 12, scope: !236, atomGroup: 1, atomRank: 1)
!236 = distinct !DILexicalBlock(scope: !222, file: !2, line: 113, column: 5)
!237 = !DILocation(line: 113, column: 10, scope: !236)
!238 = !DILocation(line: 113, column: 17, scope: !239)
!239 = distinct !DILexicalBlock(scope: !236, file: !2, line: 113, column: 5)
!240 = !DILocation(line: 113, column: 21, scope: !239)
!241 = !DILocation(line: 113, column: 19, scope: !239, atomGroup: 2, atomRank: 1)
!242 = !DILocation(line: 113, column: 5, scope: !236, atomGroup: 3, atomRank: 1)
!243 = !DILocation(line: 114, column: 16, scope: !239)
!244 = !DILocation(line: 114, column: 26, scope: !239)
!245 = !DILocation(line: 114, column: 16, scope: !239, atomGroup: 4, atomRank: 2)
!246 = !DILocation(line: 114, column: 2, scope: !239)
!247 = !DILocation(line: 114, column: 11, scope: !239)
!248 = !DILocation(line: 114, column: 14, scope: !239, atomGroup: 4, atomRank: 1)
!249 = !DILocation(line: 114, column: 2, scope: !239, atomGroup: 6, atomRank: 1)
!250 = !DILocation(line: 113, column: 30, scope: !239)
!251 = !DILocation(line: 113, column: 30, scope: !239, atomGroup: 5, atomRank: 2)
!252 = !DILocation(line: 113, column: 30, scope: !239, atomGroup: 5, atomRank: 1)
!253 = !DILocation(line: 113, column: 5, scope: !239)
!254 = distinct !{!254, !255, !256, !257}
!255 = !DILocation(line: 113, column: 5, scope: !236)
!256 = !DILocation(line: 114, column: 27, scope: !236)
!257 = !{!"llvm.loop.mustprogress"}
!258 = !DILocation(line: 115, column: 1, scope: !222)
!259 = !DILocation(line: 115, column: 1, scope: !222, atomGroup: 7, atomRank: 1)
!260 = distinct !DISubprogram(name: "initCombList", scope: !2, file: !2, line: 117, type: !261, scopeLine: 118, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !263, keyInstructions: true)
!261 = !DISubroutineType(types: !262)
!262 = !{null, !54, !53}
!263 = !{!264, !265, !266}
!264 = !DILocalVariable(name: "combList", arg: 1, scope: !260, file: !2, line: 117, type: !54)
!265 = !DILocalVariable(name: "length", arg: 2, scope: !260, file: !2, line: 117, type: !53)
!266 = !DILocalVariable(name: "i", scope: !260, file: !2, line: 119, type: !53)
!267 = !DILocation(line: 117, column: 26, scope: !260)
!268 = !DILocation(line: 117, column: 40, scope: !260)
!269 = !DILocation(line: 119, column: 5, scope: !260)
!270 = !DILocation(line: 119, column: 9, scope: !260)
!271 = !DILocation(line: 121, column: 12, scope: !272, atomGroup: 1, atomRank: 1)
!272 = distinct !DILexicalBlock(scope: !260, file: !2, line: 121, column: 5)
!273 = !DILocation(line: 121, column: 10, scope: !272)
!274 = !DILocation(line: 121, column: 17, scope: !275)
!275 = distinct !DILexicalBlock(scope: !272, file: !2, line: 121, column: 5)
!276 = !DILocation(line: 121, column: 21, scope: !275)
!277 = !DILocation(line: 121, column: 19, scope: !275, atomGroup: 2, atomRank: 1)
!278 = !DILocation(line: 121, column: 5, scope: !272, atomGroup: 3, atomRank: 1)
!279 = !DILocation(line: 122, column: 2, scope: !275)
!280 = !DILocation(line: 122, column: 11, scope: !275)
!281 = !DILocation(line: 122, column: 14, scope: !275)
!282 = !DILocation(line: 122, column: 24, scope: !275, atomGroup: 4, atomRank: 1)
!283 = !{!284, !88, i64 8}
!284 = !{!"", !88, i64 0, !88, i64 4, !88, i64 8}
!285 = !DILocation(line: 122, column: 2, scope: !275, atomGroup: 6, atomRank: 1)
!286 = !DILocation(line: 121, column: 30, scope: !275)
!287 = !DILocation(line: 121, column: 30, scope: !275, atomGroup: 5, atomRank: 2)
!288 = !DILocation(line: 121, column: 30, scope: !275, atomGroup: 5, atomRank: 1)
!289 = !DILocation(line: 121, column: 5, scope: !275)
!290 = distinct !{!290, !291, !292, !257}
!291 = !DILocation(line: 121, column: 5, scope: !272)
!292 = !DILocation(line: 122, column: 26, scope: !272)
!293 = !DILocation(line: 123, column: 1, scope: !260)
!294 = !DILocation(line: 123, column: 1, scope: !260, atomGroup: 7, atomRank: 1)
!295 = distinct !DISubprogram(name: "saveSolution", scope: !2, file: !2, line: 127, type: !296, scopeLine: 132, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !298, keyInstructions: true)
!296 = !DISubroutineType(types: !297)
!297 = !{null, !54, !54, !53}
!298 = !{!299, !300, !301, !302}
!299 = !DILocalVariable(name: "sol", arg: 1, scope: !295, file: !2, line: 127, type: !54)
!300 = !DILocalVariable(name: "combList", arg: 2, scope: !295, file: !2, line: 127, type: !54)
!301 = !DILocalVariable(name: "length", arg: 3, scope: !295, file: !2, line: 127, type: !53)
!302 = !DILocalVariable(name: "i", scope: !295, file: !2, line: 133, type: !53)
!303 = !DILocation(line: 127, column: 26, scope: !295)
!304 = !DILocation(line: 127, column: 37, scope: !295)
!305 = !DILocation(line: 127, column: 51, scope: !295)
!306 = !DILocation(line: 133, column: 5, scope: !295)
!307 = !DILocation(line: 133, column: 9, scope: !295)
!308 = !DILocation(line: 135, column: 12, scope: !309, atomGroup: 1, atomRank: 1)
!309 = distinct !DILexicalBlock(scope: !295, file: !2, line: 135, column: 5)
!310 = !DILocation(line: 135, column: 10, scope: !309)
!311 = !DILocation(line: 135, column: 17, scope: !312)
!312 = distinct !DILexicalBlock(scope: !309, file: !2, line: 135, column: 5)
!313 = !DILocation(line: 135, column: 21, scope: !312)
!314 = !DILocation(line: 135, column: 19, scope: !312, atomGroup: 2, atomRank: 1)
!315 = !DILocation(line: 135, column: 5, scope: !309, atomGroup: 3, atomRank: 1)
!316 = !DILocation(line: 137, column: 20, scope: !317)
!317 = distinct !DILexicalBlock(scope: !312, file: !2, line: 136, column: 5)
!318 = !DILocation(line: 137, column: 29, scope: !317)
!319 = !DILocation(line: 137, column: 32, scope: !317)
!320 = !DILocation(line: 137, column: 32, scope: !317, atomGroup: 4, atomRank: 2)
!321 = !{!284, !88, i64 0}
!322 = !DILocation(line: 137, column: 2, scope: !317)
!323 = !DILocation(line: 137, column: 6, scope: !317)
!324 = !DILocation(line: 137, column: 9, scope: !317)
!325 = !DILocation(line: 137, column: 18, scope: !317, atomGroup: 4, atomRank: 1)
!326 = !DILocation(line: 138, column: 20, scope: !317)
!327 = !DILocation(line: 138, column: 29, scope: !317)
!328 = !DILocation(line: 138, column: 32, scope: !317)
!329 = !DILocation(line: 138, column: 32, scope: !317, atomGroup: 5, atomRank: 2)
!330 = !{!284, !88, i64 4}
!331 = !DILocation(line: 138, column: 2, scope: !317)
!332 = !DILocation(line: 138, column: 6, scope: !317)
!333 = !DILocation(line: 138, column: 9, scope: !317)
!334 = !DILocation(line: 138, column: 18, scope: !317, atomGroup: 5, atomRank: 1)
!335 = !DILocation(line: 139, column: 21, scope: !317)
!336 = !DILocation(line: 139, column: 30, scope: !317)
!337 = !DILocation(line: 139, column: 33, scope: !317)
!338 = !DILocation(line: 139, column: 33, scope: !317, atomGroup: 6, atomRank: 2)
!339 = !DILocation(line: 139, column: 2, scope: !317)
!340 = !DILocation(line: 139, column: 6, scope: !317)
!341 = !DILocation(line: 139, column: 9, scope: !317)
!342 = !DILocation(line: 139, column: 19, scope: !317, atomGroup: 6, atomRank: 1)
!343 = !DILocation(line: 140, column: 5, scope: !317, atomGroup: 8, atomRank: 1)
!344 = !DILocation(line: 135, column: 30, scope: !312)
!345 = !DILocation(line: 135, column: 30, scope: !312, atomGroup: 7, atomRank: 2)
!346 = !DILocation(line: 135, column: 30, scope: !312, atomGroup: 7, atomRank: 1)
!347 = !DILocation(line: 135, column: 5, scope: !312)
!348 = distinct !{!348, !349, !350, !257}
!349 = !DILocation(line: 135, column: 5, scope: !309)
!350 = !DILocation(line: 140, column: 5, scope: !309)
!351 = !DILocation(line: 142, column: 5, scope: !295)
!352 = !DILocation(line: 142, column: 9, scope: !295)
!353 = !DILocation(line: 142, column: 17, scope: !295)
!354 = !DILocation(line: 142, column: 27, scope: !295, atomGroup: 9, atomRank: 1)
!355 = !DILocation(line: 144, column: 1, scope: !295)
!356 = !DILocation(line: 144, column: 1, scope: !295, atomGroup: 10, atomRank: 1)
!357 = distinct !DISubprogram(name: "calculate", scope: !2, file: !2, line: 146, type: !358, scopeLine: 151, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !360, keyInstructions: true)
!358 = !DISubroutineType(types: !359)
!359 = !{!53, !54}
!360 = !{!361}
!361 = !DILocalVariable(name: "comb", arg: 1, scope: !357, file: !2, line: 146, type: !54)
!362 = !DILocation(line: 146, column: 22, scope: !357)
!363 = !DILocation(line: 152, column: 13, scope: !357)
!364 = !DILocation(line: 152, column: 19, scope: !357)
!365 = !DILocation(line: 152, column: 19, scope: !357, atomGroup: 1, atomRank: 2)
!366 = !DILocation(line: 152, column: 5, scope: !357, atomGroup: 1, atomRank: 1)
!367 = !DILocation(line: 154, column: 19, scope: !368)
!368 = distinct !DILexicalBlock(scope: !357, file: !2, line: 153, column: 5)
!369 = !DILocation(line: 154, column: 25, scope: !368)
!370 = !DILocation(line: 154, column: 36, scope: !368)
!371 = !DILocation(line: 154, column: 42, scope: !368)
!372 = !DILocation(line: 154, column: 34, scope: !368, atomGroup: 2, atomRank: 2)
!373 = !DILocation(line: 154, column: 12, scope: !368, atomGroup: 2, atomRank: 1)
!374 = !DILocation(line: 155, column: 19, scope: !368)
!375 = !DILocation(line: 155, column: 25, scope: !368)
!376 = !DILocation(line: 155, column: 36, scope: !368)
!377 = !DILocation(line: 155, column: 42, scope: !368)
!378 = !DILocation(line: 155, column: 34, scope: !368, atomGroup: 3, atomRank: 2)
!379 = !DILocation(line: 155, column: 12, scope: !368, atomGroup: 3, atomRank: 1)
!380 = !DILocation(line: 156, column: 19, scope: !368)
!381 = !DILocation(line: 156, column: 25, scope: !368)
!382 = !DILocation(line: 156, column: 36, scope: !368)
!383 = !DILocation(line: 156, column: 42, scope: !368)
!384 = !DILocation(line: 156, column: 34, scope: !368, atomGroup: 4, atomRank: 2)
!385 = !DILocation(line: 156, column: 12, scope: !368, atomGroup: 4, atomRank: 1)
!386 = !DILocation(line: 157, column: 19, scope: !368)
!387 = !DILocation(line: 157, column: 25, scope: !368)
!388 = !DILocation(line: 157, column: 36, scope: !368)
!389 = !DILocation(line: 157, column: 42, scope: !368)
!390 = !DILocation(line: 157, column: 34, scope: !368, atomGroup: 5, atomRank: 2)
!391 = !DILocation(line: 157, column: 12, scope: !368, atomGroup: 5, atomRank: 1)
!392 = !DILocation(line: 159, column: 11, scope: !368, atomGroup: 6, atomRank: 1)
!393 = !DILocation(line: 161, column: 1, scope: !357, atomGroup: 7, atomRank: 2)
!394 = !DILocation(line: 161, column: 1, scope: !357, atomGroup: 7, atomRank: 1)
!395 = distinct !DISubprogram(name: "printSolution", scope: !2, file: !2, line: 165, type: !261, scopeLine: 166, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !396, keyInstructions: true)
!396 = !{!397, !398, !399}
!397 = !DILocalVariable(name: "combList", arg: 1, scope: !395, file: !2, line: 165, type: !54)
!398 = !DILocalVariable(name: "length", arg: 2, scope: !395, file: !2, line: 165, type: !53)
!399 = !DILocalVariable(name: "i", scope: !395, file: !2, line: 167, type: !53)
!400 = !DILocation(line: 165, column: 27, scope: !395)
!401 = !DILocation(line: 165, column: 41, scope: !395)
!402 = !DILocation(line: 167, column: 5, scope: !395)
!403 = !DILocation(line: 167, column: 9, scope: !395)
!404 = !DILocation(line: 169, column: 12, scope: !405, atomGroup: 1, atomRank: 1)
!405 = distinct !DILexicalBlock(scope: !395, file: !2, line: 169, column: 5)
!406 = !DILocation(line: 169, column: 10, scope: !405)
!407 = !DILocation(line: 169, column: 17, scope: !408)
!408 = distinct !DILexicalBlock(scope: !405, file: !2, line: 169, column: 5)
!409 = !DILocation(line: 169, column: 21, scope: !408)
!410 = !DILocation(line: 169, column: 19, scope: !408, atomGroup: 2, atomRank: 1)
!411 = !DILocation(line: 169, column: 5, scope: !405, atomGroup: 3, atomRank: 1)
!412 = !DILocation(line: 171, column: 16, scope: !413)
!413 = distinct !DILexicalBlock(scope: !408, file: !2, line: 170, column: 5)
!414 = !DILocation(line: 171, column: 25, scope: !413)
!415 = !DILocation(line: 171, column: 28, scope: !413)
!416 = !DILocation(line: 171, column: 2, scope: !413)
!417 = !DILocation(line: 173, column: 10, scope: !413)
!418 = !DILocation(line: 173, column: 19, scope: !413)
!419 = !DILocation(line: 173, column: 22, scope: !413)
!420 = !DILocation(line: 173, column: 22, scope: !413, atomGroup: 4, atomRank: 2)
!421 = !DILocation(line: 173, column: 2, scope: !413, atomGroup: 4, atomRank: 1)
!422 = !DILocation(line: 175, column: 17, scope: !423)
!423 = distinct !DILexicalBlock(scope: !413, file: !2, line: 174, column: 2)
!424 = !DILocation(line: 175, column: 32, scope: !423, atomGroup: 5, atomRank: 1)
!425 = !DILocation(line: 176, column: 16, scope: !423)
!426 = !DILocation(line: 176, column: 31, scope: !423, atomGroup: 6, atomRank: 1)
!427 = !DILocation(line: 177, column: 16, scope: !423)
!428 = !DILocation(line: 177, column: 31, scope: !423, atomGroup: 7, atomRank: 1)
!429 = !DILocation(line: 178, column: 16, scope: !423)
!430 = !DILocation(line: 178, column: 31, scope: !423, atomGroup: 8, atomRank: 1)
!431 = !DILocation(line: 179, column: 16, scope: !423)
!432 = !DILocation(line: 179, column: 31, scope: !423, atomGroup: 9, atomRank: 1)
!433 = !DILocation(line: 181, column: 32, scope: !423)
!434 = !DILocation(line: 181, column: 41, scope: !423)
!435 = !DILocation(line: 181, column: 44, scope: !423)
!436 = !DILocation(line: 181, column: 15, scope: !423)
!437 = !DILocation(line: 182, column: 2, scope: !423)
!438 = !DILocation(line: 184, column: 19, scope: !413)
!439 = !DILocation(line: 184, column: 28, scope: !413)
!440 = !DILocation(line: 184, column: 31, scope: !413)
!441 = !DILocation(line: 184, column: 53, scope: !413)
!442 = !DILocation(line: 184, column: 62, scope: !413)
!443 = !DILocation(line: 184, column: 41, scope: !413)
!444 = !DILocation(line: 184, column: 2, scope: !413)
!445 = !DILocation(line: 186, column: 6, scope: !446)
!446 = distinct !DILexicalBlock(scope: !413, file: !2, line: 186, column: 6)
!447 = !DILocation(line: 186, column: 10, scope: !446)
!448 = !DILocation(line: 186, column: 17, scope: !446)
!449 = !DILocation(line: 186, column: 8, scope: !446, atomGroup: 10, atomRank: 2)
!450 = !DILocation(line: 186, column: 8, scope: !446, atomGroup: 10, atomRank: 1)
!451 = !DILocation(line: 186, column: 23, scope: !446)
!452 = !DILocation(line: 186, column: 44, scope: !446)
!453 = !DILocation(line: 187, column: 5, scope: !413, atomGroup: 12, atomRank: 1)
!454 = !DILocation(line: 169, column: 30, scope: !408)
!455 = !DILocation(line: 169, column: 30, scope: !408, atomGroup: 11, atomRank: 2)
!456 = !DILocation(line: 169, column: 30, scope: !408, atomGroup: 11, atomRank: 1)
!457 = !DILocation(line: 169, column: 5, scope: !408)
!458 = distinct !{!458, !459, !460, !257}
!459 = !DILocation(line: 169, column: 5, scope: !405)
!460 = !DILocation(line: 187, column: 5, scope: !405)
!461 = !DILocation(line: 189, column: 5, scope: !395)
!462 = !DILocation(line: 190, column: 1, scope: !395)
!463 = !DILocation(line: 190, column: 1, scope: !395, atomGroup: 13, atomRank: 1)
!464 = !DISubprogram(name: "printf", scope: !129, file: !129, line: 370, type: !465, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!465 = !DISubroutineType(types: !466)
!466 = !{!53, !195, null}
!467 = distinct !DISubprogram(name: "printList", scope: !2, file: !2, line: 192, type: !468, scopeLine: 193, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !470, keyInstructions: true)
!468 = !DISubroutineType(types: !469)
!469 = !{null, !52, !53, !53}
!470 = !{!471, !472, !473, !474}
!471 = !DILocalVariable(name: "list", arg: 1, scope: !467, file: !2, line: 192, type: !52)
!472 = !DILocalVariable(name: "length", arg: 2, scope: !467, file: !2, line: 192, type: !53)
!473 = !DILocalVariable(name: "mask", arg: 3, scope: !467, file: !2, line: 192, type: !53)
!474 = !DILocalVariable(name: "i", scope: !467, file: !2, line: 194, type: !53)
!475 = !DILocation(line: 192, column: 22, scope: !467)
!476 = !DILocation(line: 192, column: 32, scope: !467)
!477 = !DILocation(line: 192, column: 44, scope: !467)
!478 = !DILocation(line: 194, column: 5, scope: !467)
!479 = !DILocation(line: 194, column: 9, scope: !467)
!480 = !DILocation(line: 196, column: 12, scope: !481, atomGroup: 1, atomRank: 1)
!481 = distinct !DILexicalBlock(scope: !467, file: !2, line: 196, column: 5)
!482 = !DILocation(line: 196, column: 10, scope: !481)
!483 = !DILocation(line: 196, column: 17, scope: !484)
!484 = distinct !DILexicalBlock(scope: !481, file: !2, line: 196, column: 5)
!485 = !DILocation(line: 196, column: 21, scope: !484)
!486 = !DILocation(line: 196, column: 19, scope: !484, atomGroup: 2, atomRank: 1)
!487 = !DILocation(line: 196, column: 5, scope: !481, atomGroup: 3, atomRank: 1)
!488 = !DILocation(line: 198, column: 13, scope: !489)
!489 = distinct !DILexicalBlock(scope: !490, file: !2, line: 198, column: 6)
!490 = distinct !DILexicalBlock(scope: !484, file: !2, line: 197, column: 5)
!491 = !DILocation(line: 198, column: 10, scope: !489)
!492 = !DILocation(line: 198, column: 19, scope: !489)
!493 = !DILocation(line: 198, column: 17, scope: !489)
!494 = !DILocation(line: 198, column: 17, scope: !489, atomGroup: 4, atomRank: 2)
!495 = !DILocation(line: 198, column: 17, scope: !489, atomGroup: 4, atomRank: 1)
!496 = !DILocation(line: 198, column: 26, scope: !489, atomGroup: 5, atomRank: 1)
!497 = !DILocation(line: 200, column: 17, scope: !490)
!498 = !DILocation(line: 200, column: 22, scope: !490)
!499 = !DILocation(line: 200, column: 2, scope: !490)
!500 = !DILocation(line: 201, column: 5, scope: !490, atomGroup: 7, atomRank: 1)
!501 = !DILocation(line: 196, column: 30, scope: !484)
!502 = !DILocation(line: 196, column: 30, scope: !484, atomGroup: 6, atomRank: 2)
!503 = !DILocation(line: 196, column: 30, scope: !484, atomGroup: 6, atomRank: 1)
!504 = !DILocation(line: 196, column: 5, scope: !484)
!505 = distinct !{!505, !506, !507, !257}
!506 = !DILocation(line: 196, column: 5, scope: !481)
!507 = !DILocation(line: 201, column: 5, scope: !481)
!508 = !DILocation(line: 203, column: 5, scope: !467)
!509 = !DILocation(line: 204, column: 1, scope: !467)
!510 = !DILocation(line: 204, column: 1, scope: !467, atomGroup: 8, atomRank: 1)
!511 = distinct !DISubprogram(name: "recSearch", scope: !2, file: !2, line: 208, type: !512, scopeLine: 215, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !514, keyInstructions: true)
!512 = !DISubroutineType(types: !513)
!513 = !{null, !53, !53}
!514 = !{!515, !516, !517, !518, !519, !520, !521, !524, !525}
!515 = !DILocalVariable(name: "searchDepth", arg: 1, scope: !511, file: !2, line: 208, type: !53)
!516 = !DILocalVariable(name: "usedMask", arg: 2, scope: !511, file: !2, line: 208, type: !53)
!517 = !DILocalVariable(name: "currOp", scope: !511, file: !2, line: 216, type: !53)
!518 = !DILocalVariable(name: "newMask", scope: !511, file: !2, line: 217, type: !53)
!519 = !DILocalVariable(name: "operand1", scope: !511, file: !2, line: 218, type: !53)
!520 = !DILocalVariable(name: "operand2", scope: !511, file: !2, line: 219, type: !53)
!521 = !DILocalVariable(name: "working1", scope: !522, file: !2, line: 246, type: !53)
!522 = distinct !DILexicalBlock(scope: !523, file: !2, line: 245, column: 5)
!523 = distinct !DILexicalBlock(scope: !511, file: !2, line: 225, column: 9)
!524 = !DILocalVariable(name: "working2", scope: !522, file: !2, line: 246, type: !53)
!525 = !DILocalVariable(name: "temp", scope: !522, file: !2, line: 248, type: !53)
!526 = !DILocation(line: 208, column: 21, scope: !511)
!527 = !DILocation(line: 208, column: 38, scope: !511)
!528 = !DILocation(line: 216, column: 5, scope: !511)
!529 = !DILocation(line: 216, column: 9, scope: !511)
!530 = !DILocation(line: 217, column: 5, scope: !511)
!531 = !DILocation(line: 217, column: 9, scope: !511)
!532 = !DILocation(line: 218, column: 5, scope: !511)
!533 = !DILocation(line: 218, column: 9, scope: !511)
!534 = !DILocation(line: 219, column: 5, scope: !511)
!535 = !DILocation(line: 219, column: 9, scope: !511)
!536 = !DILocation(line: 221, column: 9, scope: !537)
!537 = distinct !DILexicalBlock(scope: !511, file: !2, line: 221, column: 9)
!538 = !DILocation(line: 221, column: 9, scope: !537, atomGroup: 1, atomRank: 2)
!539 = !DILocation(line: 221, column: 9, scope: !537, atomGroup: 1, atomRank: 1)
!540 = !DILocation(line: 221, column: 22, scope: !537, atomGroup: 2, atomRank: 1)
!541 = !DILocation(line: 223, column: 12, scope: !511)
!542 = !DILocation(line: 223, column: 12, scope: !511, atomGroup: 3, atomRank: 2)
!543 = !DILocation(line: 223, column: 12, scope: !511, atomGroup: 3, atomRank: 1)
!544 = !DILocation(line: 225, column: 9, scope: !523)
!545 = !DILocation(line: 225, column: 24, scope: !523)
!546 = !DILocation(line: 225, column: 21, scope: !523, atomGroup: 4, atomRank: 2)
!547 = !DILocation(line: 225, column: 21, scope: !523, atomGroup: 4, atomRank: 1)
!548 = !DILocation(line: 228, column: 11, scope: !549)
!549 = distinct !DILexicalBlock(scope: !550, file: !2, line: 228, column: 6)
!550 = distinct !DILexicalBlock(scope: !523, file: !2, line: 226, column: 5)
!551 = !DILocation(line: 228, column: 20, scope: !549)
!552 = !DILocation(line: 228, column: 33, scope: !549)
!553 = !DILocation(line: 228, column: 31, scope: !549)
!554 = !DILocation(line: 228, column: 45, scope: !549)
!555 = !DILocation(line: 228, column: 52, scope: !549)
!556 = !DILocation(line: 228, column: 50, scope: !549)
!557 = !DILocation(line: 228, column: 6, scope: !549)
!558 = !DILocation(line: 229, column: 12, scope: !549)
!559 = !DILocation(line: 229, column: 19, scope: !549)
!560 = !DILocation(line: 229, column: 17, scope: !549)
!561 = !DILocation(line: 229, column: 7, scope: !549)
!562 = !DILocation(line: 229, column: 5, scope: !549, atomGroup: 5, atomRank: 2)
!563 = !DILocation(line: 229, column: 5, scope: !549, atomGroup: 5, atomRank: 1)
!564 = !DILocation(line: 232, column: 13, scope: !565)
!565 = distinct !DILexicalBlock(scope: !549, file: !2, line: 230, column: 2)
!566 = !DILocation(line: 232, column: 22, scope: !565)
!567 = !DILocation(line: 232, column: 35, scope: !565)
!568 = !DILocation(line: 232, column: 33, scope: !565)
!569 = !DILocation(line: 232, column: 47, scope: !565)
!570 = !DILocation(line: 232, column: 13, scope: !565, atomGroup: 6, atomRank: 2)
!571 = !DILocation(line: 232, column: 11, scope: !565, atomGroup: 6, atomRank: 1)
!572 = !DILocation(line: 233, column: 18, scope: !565, atomGroup: 7, atomRank: 2)
!573 = !DILocation(line: 233, column: 16, scope: !565, atomGroup: 7, atomRank: 1)
!574 = !DILocation(line: 234, column: 20, scope: !565)
!575 = !DILocation(line: 234, column: 30, scope: !565)
!576 = !DILocation(line: 234, column: 40, scope: !565)
!577 = !DILocation(line: 234, column: 6, scope: !565)
!578 = !DILocation(line: 236, column: 10, scope: !579)
!579 = distinct !DILexicalBlock(scope: !565, file: !2, line: 236, column: 10)
!580 = !DILocation(line: 236, column: 18, scope: !579)
!581 = !DILocation(line: 236, column: 15, scope: !579, atomGroup: 8, atomRank: 2)
!582 = !DILocation(line: 236, column: 15, scope: !579, atomGroup: 8, atomRank: 1)
!583 = !DILocation(line: 238, column: 18, scope: !584)
!584 = distinct !DILexicalBlock(scope: !579, file: !2, line: 237, column: 6)
!585 = !DILocation(line: 238, column: 28, scope: !584)
!586 = !DILocation(line: 238, column: 3, scope: !584)
!587 = !DILocation(line: 239, column: 14, scope: !584, atomGroup: 9, atomRank: 1)
!588 = !DILocation(line: 240, column: 6, scope: !584)
!589 = !DILocation(line: 241, column: 2, scope: !565)
!590 = !DILocation(line: 242, column: 5, scope: !550)
!591 = !DILocation(line: 246, column: 2, scope: !522)
!592 = !DILocation(line: 246, column: 6, scope: !522)
!593 = !DILocation(line: 246, column: 16, scope: !522)
!594 = !DILocation(line: 248, column: 2, scope: !522)
!595 = !DILocation(line: 248, column: 6, scope: !522)
!596 = !DILocation(line: 251, column: 14, scope: !597, atomGroup: 10, atomRank: 1)
!597 = distinct !DILexicalBlock(scope: !522, file: !2, line: 251, column: 2)
!598 = !DILocation(line: 251, column: 7, scope: !597)
!599 = !DILocation(line: 251, column: 21, scope: !600)
!600 = distinct !DILexicalBlock(scope: !597, file: !2, line: 251, column: 2)
!601 = !DILocation(line: 251, column: 28, scope: !600, atomGroup: 11, atomRank: 1)
!602 = !DILocation(line: 251, column: 2, scope: !597, atomGroup: 12, atomRank: 1)
!603 = !DILocation(line: 253, column: 20, scope: !604, atomGroup: 13, atomRank: 1)
!604 = distinct !DILexicalBlock(scope: !605, file: !2, line: 253, column: 6)
!605 = distinct !DILexicalBlock(scope: !600, file: !2, line: 252, column: 2)
!606 = !DILocation(line: 253, column: 11, scope: !604)
!607 = !DILocation(line: 253, column: 25, scope: !608)
!608 = distinct !DILexicalBlock(scope: !604, file: !2, line: 253, column: 6)
!609 = !DILocation(line: 253, column: 36, scope: !608)
!610 = !DILocation(line: 253, column: 49, scope: !608)
!611 = !DILocation(line: 253, column: 47, scope: !608)
!612 = !DILocation(line: 253, column: 34, scope: !608, atomGroup: 14, atomRank: 1)
!613 = !DILocation(line: 253, column: 6, scope: !604, atomGroup: 15, atomRank: 1)
!614 = !DILocation(line: 257, column: 14, scope: !615)
!615 = distinct !DILexicalBlock(scope: !616, file: !2, line: 257, column: 7)
!616 = distinct !DILexicalBlock(scope: !608, file: !2, line: 255, column: 6)
!617 = !DILocation(line: 257, column: 11, scope: !615)
!618 = !DILocation(line: 257, column: 27, scope: !615)
!619 = !DILocation(line: 257, column: 25, scope: !615)
!620 = !DILocation(line: 257, column: 25, scope: !615, atomGroup: 16, atomRank: 2)
!621 = !DILocation(line: 257, column: 25, scope: !615, atomGroup: 16, atomRank: 1)
!622 = !DILocation(line: 257, column: 38, scope: !615, atomGroup: 17, atomRank: 1)
!623 = !DILocation(line: 259, column: 17, scope: !624, atomGroup: 18, atomRank: 1)
!624 = distinct !DILexicalBlock(scope: !616, file: !2, line: 259, column: 3)
!625 = !DILocation(line: 259, column: 8, scope: !624)
!626 = !DILocation(line: 259, column: 22, scope: !627)
!627 = distinct !DILexicalBlock(scope: !624, file: !2, line: 259, column: 3)
!628 = !DILocation(line: 259, column: 33, scope: !627)
!629 = !DILocation(line: 259, column: 31, scope: !627, atomGroup: 19, atomRank: 1)
!630 = !DILocation(line: 259, column: 3, scope: !624, atomGroup: 20, atomRank: 1)
!631 = !DILocation(line: 261, column: 18, scope: !632)
!632 = distinct !DILexicalBlock(scope: !633, file: !2, line: 261, column: 11)
!633 = distinct !DILexicalBlock(scope: !627, file: !2, line: 260, column: 3)
!634 = !DILocation(line: 261, column: 15, scope: !632)
!635 = !DILocation(line: 261, column: 31, scope: !632)
!636 = !DILocation(line: 261, column: 29, scope: !632)
!637 = !DILocation(line: 261, column: 29, scope: !632, atomGroup: 21, atomRank: 2)
!638 = !DILocation(line: 261, column: 29, scope: !632, atomGroup: 21, atomRank: 1)
!639 = !DILocation(line: 261, column: 42, scope: !632, atomGroup: 22, atomRank: 1)
!640 = !DILocation(line: 263, column: 18, scope: !633)
!641 = !DILocation(line: 263, column: 27, scope: !633)
!642 = !DILocation(line: 263, column: 18, scope: !633, atomGroup: 23, atomRank: 2)
!643 = !DILocation(line: 263, column: 16, scope: !633, atomGroup: 23, atomRank: 1)
!644 = !DILocation(line: 264, column: 18, scope: !633)
!645 = !DILocation(line: 264, column: 27, scope: !633)
!646 = !DILocation(line: 264, column: 18, scope: !633, atomGroup: 24, atomRank: 2)
!647 = !DILocation(line: 264, column: 16, scope: !633, atomGroup: 24, atomRank: 1)
!648 = !DILocation(line: 267, column: 13, scope: !649)
!649 = distinct !DILexicalBlock(scope: !633, file: !2, line: 267, column: 11)
!650 = !DILocation(line: 267, column: 20, scope: !649, atomGroup: 25, atomRank: 2)
!651 = !DILocation(line: 267, column: 27, scope: !649, atomGroup: 25, atomRank: 1)
!652 = !DILocation(line: 267, column: 30, scope: !649)
!653 = !DILocation(line: 267, column: 37, scope: !649, atomGroup: 26, atomRank: 2)
!654 = !DILocation(line: 267, column: 46, scope: !649, atomGroup: 26, atomRank: 1)
!655 = !DILocation(line: 268, column: 13, scope: !649)
!656 = !DILocation(line: 268, column: 22, scope: !649, atomGroup: 27, atomRank: 2)
!657 = !DILocation(line: 268, column: 27, scope: !649, atomGroup: 27, atomRank: 1)
!658 = !DILocation(line: 268, column: 30, scope: !649)
!659 = !DILocation(line: 268, column: 39, scope: !649, atomGroup: 28, atomRank: 2)
!660 = !DILocation(line: 267, column: 46, scope: !649, atomGroup: 28, atomRank: 1)
!661 = !DILocation(line: 268, column: 48, scope: !649, atomGroup: 29, atomRank: 1)
!662 = !DILocation(line: 271, column: 11, scope: !663)
!663 = distinct !DILexicalBlock(scope: !633, file: !2, line: 271, column: 11)
!664 = !DILocation(line: 271, column: 20, scope: !663, atomGroup: 30, atomRank: 2)
!665 = !DILocation(line: 271, column: 25, scope: !663, atomGroup: 30, atomRank: 1)
!666 = !DILocation(line: 271, column: 28, scope: !663)
!667 = !DILocation(line: 271, column: 37, scope: !663, atomGroup: 31, atomRank: 2)
!668 = !DILocation(line: 271, column: 25, scope: !663, atomGroup: 31, atomRank: 1)
!669 = !DILocation(line: 271, column: 44, scope: !663, atomGroup: 32, atomRank: 1)
!670 = !DILocation(line: 274, column: 11, scope: !671)
!671 = distinct !DILexicalBlock(scope: !633, file: !2, line: 274, column: 11)
!672 = !DILocation(line: 274, column: 18, scope: !671, atomGroup: 33, atomRank: 2)
!673 = !DILocation(line: 274, column: 25, scope: !671, atomGroup: 33, atomRank: 1)
!674 = !DILocation(line: 275, column: 12, scope: !671)
!675 = !DILocation(line: 275, column: 23, scope: !671)
!676 = !DILocation(line: 275, column: 21, scope: !671)
!677 = !DILocation(line: 275, column: 21, scope: !671, atomGroup: 34, atomRank: 2)
!678 = !DILocation(line: 274, column: 25, scope: !671, atomGroup: 34, atomRank: 1)
!679 = !DILocation(line: 275, column: 36, scope: !671, atomGroup: 35, atomRank: 1)
!680 = !DILocation(line: 279, column: 13, scope: !681)
!681 = distinct !DILexicalBlock(scope: !633, file: !2, line: 279, column: 11)
!682 = !DILocation(line: 279, column: 20, scope: !681, atomGroup: 36, atomRank: 2)
!683 = !DILocation(line: 279, column: 27, scope: !681, atomGroup: 36, atomRank: 1)
!684 = !DILocation(line: 279, column: 30, scope: !681)
!685 = !DILocation(line: 279, column: 37, scope: !681, atomGroup: 37, atomRank: 2)
!686 = !DILocation(line: 279, column: 46, scope: !681, atomGroup: 37, atomRank: 1)
!687 = !DILocation(line: 280, column: 13, scope: !681)
!688 = !DILocation(line: 280, column: 24, scope: !681)
!689 = !DILocation(line: 280, column: 22, scope: !681, atomGroup: 38, atomRank: 2)
!690 = !DILocation(line: 279, column: 46, scope: !681, atomGroup: 38, atomRank: 1)
!691 = !DILocation(line: 282, column: 11, scope: !692, atomGroup: 39, atomRank: 2)
!692 = distinct !DILexicalBlock(scope: !681, file: !2, line: 281, column: 7)
!693 = !DILocation(line: 282, column: 9, scope: !692, atomGroup: 39, atomRank: 1)
!694 = !DILocation(line: 283, column: 15, scope: !692, atomGroup: 40, atomRank: 2)
!695 = !DILocation(line: 283, column: 13, scope: !692, atomGroup: 40, atomRank: 1)
!696 = !DILocation(line: 284, column: 15, scope: !692, atomGroup: 41, atomRank: 2)
!697 = !DILocation(line: 284, column: 13, scope: !692, atomGroup: 41, atomRank: 1)
!698 = !DILocation(line: 285, column: 7, scope: !692)
!699 = !DILocation(line: 288, column: 17, scope: !633)
!700 = !DILocation(line: 289, column: 16, scope: !633)
!701 = !DILocation(line: 289, column: 13, scope: !633)
!702 = !DILocation(line: 288, column: 26, scope: !633)
!703 = !DILocation(line: 290, column: 16, scope: !633)
!704 = !DILocation(line: 290, column: 13, scope: !633)
!705 = !DILocation(line: 289, column: 27, scope: !633, atomGroup: 42, atomRank: 2)
!706 = !DILocation(line: 288, column: 15, scope: !633, atomGroup: 42, atomRank: 1)
!707 = !DILocation(line: 294, column: 4, scope: !633, atomGroup: 43, atomRank: 2)
!708 = !DILocation(line: 293, column: 7, scope: !633)
!709 = !DILocation(line: 293, column: 16, scope: !633)
!710 = !DILocation(line: 293, column: 29, scope: !633)
!711 = !DILocation(line: 293, column: 38, scope: !633, atomGroup: 43, atomRank: 1)
!712 = !DILocation(line: 296, column: 4, scope: !633, atomGroup: 44, atomRank: 2)
!713 = !DILocation(line: 295, column: 7, scope: !633)
!714 = !DILocation(line: 295, column: 16, scope: !633)
!715 = !DILocation(line: 295, column: 29, scope: !633)
!716 = !DILocation(line: 295, column: 38, scope: !633, atomGroup: 44, atomRank: 1)
!717 = !DILocation(line: 297, column: 41, scope: !633, atomGroup: 45, atomRank: 2)
!718 = !DILocation(line: 297, column: 7, scope: !633)
!719 = !DILocation(line: 297, column: 16, scope: !633)
!720 = !DILocation(line: 297, column: 29, scope: !633)
!721 = !DILocation(line: 297, column: 39, scope: !633, atomGroup: 45, atomRank: 1)
!722 = !DILocation(line: 300, column: 16, scope: !633)
!723 = !DILocation(line: 300, column: 25, scope: !633)
!724 = !DILocation(line: 300, column: 4, scope: !633, atomGroup: 46, atomRank: 2)
!725 = !DILocation(line: 299, column: 7, scope: !633)
!726 = !DILocation(line: 299, column: 16, scope: !633)
!727 = !DILocation(line: 299, column: 29, scope: !633)
!728 = !DILocation(line: 299, column: 27, scope: !633)
!729 = !DILocation(line: 299, column: 42, scope: !633, atomGroup: 46, atomRank: 1)
!730 = !DILocation(line: 303, column: 18, scope: !633)
!731 = !DILocation(line: 303, column: 30, scope: !633)
!732 = !DILocation(line: 303, column: 35, scope: !633)
!733 = !DILocation(line: 303, column: 7, scope: !633)
!734 = !DILocation(line: 304, column: 3, scope: !633, atomGroup: 48, atomRank: 1)
!735 = !DILocation(line: 259, column: 51, scope: !627)
!736 = !DILocation(line: 259, column: 51, scope: !627, atomGroup: 47, atomRank: 2)
!737 = !DILocation(line: 259, column: 51, scope: !627, atomGroup: 47, atomRank: 1)
!738 = !DILocation(line: 259, column: 3, scope: !627)
!739 = distinct !{!739, !740, !741, !257}
!740 = !DILocation(line: 259, column: 3, scope: !624)
!741 = !DILocation(line: 304, column: 3, scope: !624)
!742 = !DILocation(line: 305, column: 6, scope: !616, atomGroup: 50, atomRank: 1)
!743 = !DILocation(line: 254, column: 11, scope: !608)
!744 = !DILocation(line: 254, column: 11, scope: !608, atomGroup: 49, atomRank: 2)
!745 = !DILocation(line: 254, column: 11, scope: !608, atomGroup: 49, atomRank: 1)
!746 = !DILocation(line: 253, column: 6, scope: !608)
!747 = distinct !{!747, !748, !749, !257}
!748 = !DILocation(line: 253, column: 6, scope: !604)
!749 = !DILocation(line: 305, column: 6, scope: !604)
!750 = !DILocation(line: 306, column: 2, scope: !605, atomGroup: 52, atomRank: 1)
!751 = !DILocation(line: 251, column: 42, scope: !600)
!752 = !DILocation(line: 251, column: 42, scope: !600, atomGroup: 51, atomRank: 2)
!753 = !DILocation(line: 251, column: 42, scope: !600, atomGroup: 51, atomRank: 1)
!754 = !DILocation(line: 251, column: 2, scope: !600)
!755 = distinct !{!755, !756, !757, !257}
!756 = !DILocation(line: 251, column: 2, scope: !597)
!757 = !DILocation(line: 306, column: 2, scope: !597)
!758 = !DILocation(line: 307, column: 5, scope: !523)
!759 = !DILocation(line: 308, column: 1, scope: !511)
!760 = !DILocation(line: 308, column: 1, scope: !511, atomGroup: 53, atomRank: 1)
!761 = distinct !DISubprogram(name: "doSearch", scope: !2, file: !2, line: 310, type: !762, scopeLine: 315, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !764, keyInstructions: true)
!762 = !DISubroutineType(types: !763)
!763 = !{null}
!764 = !{!765}
!765 = !DILocalVariable(name: "i", scope: !761, file: !2, line: 316, type: !53)
!766 = !DILocation(line: 316, column: 5, scope: !761)
!767 = !DILocation(line: 316, column: 9, scope: !761)
!768 = !DILocation(line: 318, column: 12, scope: !769, atomGroup: 1, atomRank: 1)
!769 = distinct !DILexicalBlock(scope: !761, file: !2, line: 318, column: 5)
!770 = !DILocation(line: 318, column: 10, scope: !769)
!771 = !DILocation(line: 318, column: 17, scope: !772)
!772 = distinct !DILexicalBlock(scope: !769, file: !2, line: 318, column: 5)
!773 = !DILocation(line: 318, column: 21, scope: !772)
!774 = !DILocation(line: 318, column: 19, scope: !772, atomGroup: 2, atomRank: 1)
!775 = !DILocation(line: 318, column: 5, scope: !769, atomGroup: 3, atomRank: 1)
!776 = !DILocation(line: 319, column: 11, scope: !777)
!777 = distinct !DILexicalBlock(scope: !772, file: !2, line: 319, column: 6)
!778 = !DILocation(line: 319, column: 20, scope: !777)
!779 = !DILocation(line: 319, column: 25, scope: !777)
!780 = !DILocation(line: 319, column: 23, scope: !777)
!781 = !DILocation(line: 319, column: 6, scope: !777)
!782 = !DILocation(line: 319, column: 39, scope: !777)
!783 = !DILocation(line: 319, column: 46, scope: !777)
!784 = !DILocation(line: 319, column: 44, scope: !777)
!785 = !DILocation(line: 319, column: 34, scope: !777)
!786 = !DILocation(line: 319, column: 32, scope: !777, atomGroup: 4, atomRank: 2)
!787 = !DILocation(line: 319, column: 32, scope: !777, atomGroup: 4, atomRank: 1)
!788 = !DILocation(line: 321, column: 13, scope: !789)
!789 = distinct !DILexicalBlock(scope: !777, file: !2, line: 320, column: 2)
!790 = !DILocation(line: 321, column: 22, scope: !789)
!791 = !DILocation(line: 321, column: 13, scope: !789, atomGroup: 5, atomRank: 2)
!792 = !DILocation(line: 321, column: 11, scope: !789, atomGroup: 5, atomRank: 1)
!793 = !DILocation(line: 322, column: 2, scope: !789)
!794 = !DILocation(line: 319, column: 51, scope: !777, atomGroup: 7, atomRank: 1)
!795 = !DILocation(line: 318, column: 34, scope: !772)
!796 = !DILocation(line: 318, column: 34, scope: !772, atomGroup: 6, atomRank: 2)
!797 = !DILocation(line: 318, column: 34, scope: !772, atomGroup: 6, atomRank: 1)
!798 = !DILocation(line: 318, column: 5, scope: !772)
!799 = distinct !{!799, !800, !801, !257}
!800 = !DILocation(line: 318, column: 5, scope: !769)
!801 = !DILocation(line: 322, column: 2, scope: !769)
!802 = !DILocation(line: 324, column: 9, scope: !803)
!803 = distinct !DILexicalBlock(scope: !761, file: !2, line: 324, column: 9)
!804 = !DILocation(line: 324, column: 17, scope: !803)
!805 = !DILocation(line: 324, column: 14, scope: !803, atomGroup: 8, atomRank: 2)
!806 = !DILocation(line: 324, column: 14, scope: !803, atomGroup: 8, atomRank: 1)
!807 = !DILocation(line: 326, column: 9, scope: !808)
!808 = distinct !DILexicalBlock(scope: !803, file: !2, line: 325, column: 5)
!809 = !DILocation(line: 327, column: 2, scope: !808, atomGroup: 9, atomRank: 1)
!810 = !DILocation(line: 330, column: 15, scope: !811, atomGroup: 10, atomRank: 1)
!811 = distinct !DILexicalBlock(scope: !761, file: !2, line: 330, column: 5)
!812 = !DILocation(line: 330, column: 10, scope: !811)
!813 = !DILocation(line: 330, column: 20, scope: !814)
!814 = distinct !DILexicalBlock(scope: !811, file: !2, line: 330, column: 5)
!815 = !DILocation(line: 330, column: 27, scope: !814)
!816 = !DILocation(line: 330, column: 25, scope: !814, atomGroup: 11, atomRank: 1)
!817 = !DILocation(line: 330, column: 5, scope: !811, atomGroup: 12, atomRank: 1)
!818 = !DILocation(line: 332, column: 2, scope: !819)
!819 = distinct !DILexicalBlock(scope: !814, file: !2, line: 331, column: 5)
!820 = !DILocation(line: 334, column: 6, scope: !821)
!821 = distinct !DILexicalBlock(scope: !819, file: !2, line: 334, column: 6)
!822 = !DILocation(line: 334, column: 6, scope: !821, atomGroup: 13, atomRank: 2)
!823 = !DILocation(line: 334, column: 6, scope: !821, atomGroup: 13, atomRank: 1)
!824 = !DILocation(line: 334, column: 19, scope: !821, atomGroup: 14, atomRank: 1)
!825 = !DILocation(line: 335, column: 5, scope: !819, atomGroup: 16, atomRank: 1)
!826 = !DILocation(line: 330, column: 43, scope: !814)
!827 = !DILocation(line: 330, column: 43, scope: !814, atomGroup: 15, atomRank: 2)
!828 = !DILocation(line: 330, column: 43, scope: !814, atomGroup: 15, atomRank: 1)
!829 = !DILocation(line: 330, column: 5, scope: !814)
!830 = distinct !{!830, !831, !832, !257}
!831 = !DILocation(line: 330, column: 5, scope: !811)
!832 = !DILocation(line: 335, column: 5, scope: !811)
!833 = !DILocation(line: 338, column: 9, scope: !834)
!834 = distinct !DILexicalBlock(scope: !761, file: !2, line: 338, column: 9)
!835 = !DILocation(line: 338, column: 20, scope: !834, atomGroup: 17, atomRank: 2)
!836 = !DILocation(line: 338, column: 20, scope: !834, atomGroup: 17, atomRank: 1)
!837 = !DILocation(line: 339, column: 17, scope: !834)
!838 = !DILocation(line: 339, column: 27, scope: !834)
!839 = !DILocation(line: 339, column: 2, scope: !834)
!840 = !DILocation(line: 340, column: 1, scope: !761)
!841 = !DILocation(line: 340, column: 1, scope: !761, atomGroup: 18, atomRank: 1)
!842 = distinct !DISubprogram(name: "getInput", scope: !2, file: !2, line: 342, type: !843, scopeLine: 343, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !845, keyInstructions: true)
!843 = !DISubroutineType(types: !844)
!844 = !{!53}
!845 = !{!846, !850, !851}
!846 = !DILocalVariable(name: "nums", scope: !842, file: !2, line: 344, type: !847)
!847 = !DICompositeType(tag: DW_TAG_array_type, baseType: !53, size: 512, elements: !848)
!848 = !{!849}
!849 = !DISubrange(count: 16)
!850 = !DILocalVariable(name: "i", scope: !842, file: !2, line: 345, type: !53)
!851 = !DILocalVariable(name: "c", scope: !842, file: !2, line: 346, type: !53)
!852 = !DILocation(line: 344, column: 5, scope: !842)
!853 = !DILocation(line: 344, column: 9, scope: !842)
!854 = !DILocation(line: 345, column: 5, scope: !842)
!855 = !DILocation(line: 345, column: 9, scope: !842)
!856 = !DILocation(line: 345, column: 9, scope: !842, atomGroup: 1, atomRank: 1)
!857 = !DILocation(line: 346, column: 5, scope: !842)
!858 = !DILocation(line: 346, column: 9, scope: !842)
!859 = !DILocation(line: 347, column: 5, scope: !842)
!860 = !DILocation(line: 347, column: 13, scope: !842, atomGroup: 2, atomRank: 1)
!861 = !DILocation(line: 348, column: 5, scope: !842)
!862 = !DILocation(line: 348, column: 13, scope: !842, atomGroup: 3, atomRank: 1)
!863 = !DILocation(line: 349, column: 5, scope: !842)
!864 = !DILocation(line: 349, column: 13, scope: !842, atomGroup: 4, atomRank: 1)
!865 = !DILocation(line: 350, column: 5, scope: !842)
!866 = !DILocation(line: 350, column: 13, scope: !842, atomGroup: 5, atomRank: 1)
!867 = !DILocation(line: 352, column: 5, scope: !842)
!868 = !DILocation(line: 352, column: 18, scope: !842, atomGroup: 6, atomRank: 2)
!869 = !DILocation(line: 352, column: 16, scope: !842, atomGroup: 6, atomRank: 1)
!870 = !DILocation(line: 352, column: 30, scope: !842, atomGroup: 7, atomRank: 2)
!871 = !DILocation(line: 352, column: 38, scope: !842, atomGroup: 7, atomRank: 1)
!872 = !DILocation(line: 352, column: 41, scope: !842)
!873 = !DILocation(line: 352, column: 43, scope: !842)
!874 = !DILocation(line: 0, scope: !842)
!875 = !DILocation(line: 352, column: 5, scope: !842, atomGroup: 8, atomRank: 1)
!876 = !DILocation(line: 354, column: 10, scope: !877)
!877 = distinct !DILexicalBlock(scope: !842, file: !2, line: 353, column: 5)
!878 = !DILocation(line: 354, column: 13, scope: !877)
!879 = !DILocation(line: 354, column: 2, scope: !877)
!880 = !DILocation(line: 355, column: 10, scope: !877)
!881 = !DILocation(line: 355, column: 29, scope: !877)
!882 = !DILocation(line: 355, column: 24, scope: !877)
!883 = !DILocation(line: 355, column: 2, scope: !877)
!884 = !DILocation(line: 356, column: 3, scope: !877)
!885 = !DILocation(line: 356, column: 3, scope: !877, atomGroup: 9, atomRank: 2)
!886 = !DILocation(line: 356, column: 3, scope: !877, atomGroup: 9, atomRank: 1)
!887 = distinct !{!887, !867, !888, !257}
!888 = !DILocation(line: 357, column: 5, scope: !842)
!889 = !DILocation(line: 359, column: 9, scope: !890)
!890 = distinct !DILexicalBlock(scope: !842, file: !2, line: 359, column: 9)
!891 = !DILocation(line: 359, column: 11, scope: !890, atomGroup: 10, atomRank: 2)
!892 = !DILocation(line: 359, column: 11, scope: !890, atomGroup: 10, atomRank: 1)
!893 = !DILocation(line: 359, column: 20, scope: !890, atomGroup: 11, atomRank: 1)
!894 = !DILocation(line: 359, column: 18, scope: !890)
!895 = !DILocation(line: 361, column: 18, scope: !842)
!896 = !DILocation(line: 361, column: 20, scope: !842, atomGroup: 12, atomRank: 2)
!897 = !DILocation(line: 361, column: 16, scope: !842, atomGroup: 12, atomRank: 1)
!898 = !DILocation(line: 362, column: 17, scope: !842)
!899 = !DILocation(line: 362, column: 12, scope: !842)
!900 = !DILocation(line: 362, column: 12, scope: !842, atomGroup: 13, atomRank: 2)
!901 = !DILocation(line: 362, column: 10, scope: !842, atomGroup: 13, atomRank: 1)
!902 = !DILocation(line: 364, column: 33, scope: !842)
!903 = !DILocation(line: 364, column: 31, scope: !842)
!904 = !DILocation(line: 364, column: 16, scope: !842, atomGroup: 14, atomRank: 2)
!905 = !DILocation(line: 364, column: 14, scope: !842, atomGroup: 14, atomRank: 1)
!906 = !DILocation(line: 365, column: 29, scope: !842)
!907 = !DILocation(line: 365, column: 16, scope: !842, atomGroup: 15, atomRank: 2)
!908 = !DILocation(line: 365, column: 14, scope: !842, atomGroup: 15, atomRank: 1)
!909 = !DILocation(line: 366, column: 29, scope: !842)
!910 = !DILocation(line: 366, column: 16, scope: !842, atomGroup: 16, atomRank: 2)
!911 = !DILocation(line: 366, column: 14, scope: !842, atomGroup: 16, atomRank: 1)
!912 = !DILocation(line: 368, column: 19, scope: !842)
!913 = !DILocation(line: 368, column: 29, scope: !842)
!914 = !DILocation(line: 368, column: 35, scope: !842)
!915 = !DILocation(line: 368, column: 5, scope: !842)
!916 = !DILocation(line: 369, column: 19, scope: !842)
!917 = !DILocation(line: 369, column: 29, scope: !842)
!918 = !DILocation(line: 369, column: 5, scope: !842)
!919 = !DILocation(line: 370, column: 19, scope: !842)
!920 = !DILocation(line: 370, column: 29, scope: !842)
!921 = !DILocation(line: 370, column: 5, scope: !842)
!922 = !DILocation(line: 372, column: 13, scope: !842, atomGroup: 18, atomRank: 2)
!923 = !DILocation(line: 373, column: 1, scope: !842)
!924 = !DILocation(line: 372, column: 5, scope: !842, atomGroup: 18, atomRank: 1)
!925 = distinct !DISubprogram(name: "getchar", scope: !926, file: !926, line: 47, type: !843, scopeLine: 48, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, keyInstructions: true)
!926 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "3977a006005327a12b072ae1b535fd6e")
!927 = !DILocation(line: 49, column: 16, scope: !925)
!928 = !DILocation(line: 49, column: 10, scope: !925, atomGroup: 1, atomRank: 2)
!929 = !DILocation(line: 49, column: 3, scope: !925, atomGroup: 1, atomRank: 1)
!930 = !DISubprogram(name: "ungetc", scope: !129, file: !129, line: 725, type: !931, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!931 = !DISubroutineType(types: !932)
!932 = !{!53, !53, !133}
!933 = !DISubprogram(name: "fscanf", linkageName: "__isoc99_fscanf", scope: !129, file: !129, line: 470, type: !130, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!934 = distinct !DISubprogram(name: "search", scope: !2, file: !2, line: 375, type: !762, scopeLine: 376, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, keyInstructions: true)
!935 = !DILocation(line: 378, column: 16, scope: !934, atomGroup: 1, atomRank: 1)
!936 = !DILocation(line: 379, column: 13, scope: !934, atomGroup: 2, atomRank: 1)
!937 = !DILocation(line: 381, column: 5, scope: !934)
!938 = !DILocation(line: 382, column: 1, scope: !934, atomGroup: 3, atomRank: 1)
!939 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 384, type: !940, scopeLine: 385, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !50, retainedNodes: !943, keyInstructions: true)
!940 = !DISubroutineType(types: !941)
!941 = !{!53, !53, !942}
!942 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !141, size: 64)
!943 = !{!944, !945}
!944 = !DILocalVariable(name: "argc", arg: 1, scope: !939, file: !2, line: 384, type: !53)
!945 = !DILocalVariable(name: "argv", arg: 2, scope: !939, file: !2, line: 384, type: !942)
!946 = !DILocation(line: 384, column: 15, scope: !939)
!947 = !{!948, !948, i64 0}
!948 = !{!"p2 omnipotent char", !949, i64 0}
!949 = !{!"any p2 pointer", !106, i64 0}
!950 = !DILocation(line: 384, column: 27, scope: !939)
!951 = !DILocation(line: 386, column: 9, scope: !952)
!952 = distinct !DILexicalBlock(scope: !939, file: !2, line: 386, column: 9)
!953 = !DILocation(line: 386, column: 9, scope: !952, atomGroup: 1, atomRank: 2)
!954 = !DILocation(line: 386, column: 9, scope: !952, atomGroup: 1, atomRank: 1)
!955 = !DILocation(line: 387, column: 2, scope: !952)
!956 = !DILocation(line: 388, column: 5, scope: !939, atomGroup: 2, atomRank: 1)
!957 = !DISubprogram(name: "getc", scope: !129, file: !129, line: 583, type: !958, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!958 = !DISubroutineType(types: !959)
!959 = !{!53, !133}
