; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/exptree.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @newWorkList(i32 noundef %0) #0 !dbg !87 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !91, !DIExpression(), !92)
    #dbg_declare(ptr %3, !93, !DIExpression(), !94)
  %4 = load i32, ptr %2, align 4, !dbg !95
  %5 = sext i32 %4 to i64, !dbg !95
  %6 = call noalias ptr @calloc(i64 noundef %5, i64 noundef 4) #6, !dbg !96
  store ptr %6, ptr %3, align 8, !dbg !94
  %7 = load ptr, ptr %3, align 8, !dbg !97
  %8 = icmp ne ptr %7, null, !dbg !97
  br i1 %8, label %9, label %11, !dbg !97

9:                                                ; preds = %1
  %10 = load ptr, ptr %3, align 8, !dbg !99
  ret ptr %10, !dbg !100

11:                                               ; preds = %1
  %12 = load ptr, ptr @stderr, align 8, !dbg !101
  %13 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef @.str) #7, !dbg !103
  call void @exit(i32 noundef 1) #8, !dbg !104
  unreachable, !dbg !104
}

; Function Attrs: nounwind allocsize(0,1)
declare noalias ptr @calloc(i64 noundef, i64 noundef) #1

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #2

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #3

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @newCombList(i32 noundef %0) #0 !dbg !105 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !108, !DIExpression(), !109)
    #dbg_declare(ptr %3, !110, !DIExpression(), !111)
  %4 = load i32, ptr %2, align 4, !dbg !112
  %5 = sext i32 %4 to i64, !dbg !112
  %6 = call noalias ptr @calloc(i64 noundef %5, i64 noundef 12) #6, !dbg !113
  store ptr %6, ptr %3, align 8, !dbg !111
  %7 = load ptr, ptr %3, align 8, !dbg !114
  %8 = icmp ne ptr %7, null, !dbg !114
  br i1 %8, label %9, label %11, !dbg !114

9:                                                ; preds = %1
  %10 = load ptr, ptr %3, align 8, !dbg !116
  ret ptr %10, !dbg !117

11:                                               ; preds = %1
  %12 = load ptr, ptr @stderr, align 8, !dbg !118
  %13 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef @.str.1) #7, !dbg !120
  call void @exit(i32 noundef 1) #8, !dbg !121
  unreachable, !dbg !121
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @initWorkList(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !122 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !125, !DIExpression(), !126)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !127, !DIExpression(), !128)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !129, !DIExpression(), !130)
    #dbg_declare(ptr %7, !131, !DIExpression(), !132)
  store i32 0, ptr %7, align 4, !dbg !133
  br label %8, !dbg !135

8:                                                ; preds = %22, %3
  %9 = load i32, ptr %7, align 4, !dbg !136
  %10 = load i32, ptr %6, align 4, !dbg !138
  %11 = icmp slt i32 %9, %10, !dbg !139
  br i1 %11, label %12, label %25, !dbg !140

12:                                               ; preds = %8
  %13 = load ptr, ptr %5, align 8, !dbg !141
  %14 = load i32, ptr %7, align 4, !dbg !142
  %15 = sext i32 %14 to i64, !dbg !141
  %16 = getelementptr inbounds i32, ptr %13, i64 %15, !dbg !141
  %17 = load i32, ptr %16, align 4, !dbg !141
  %18 = load ptr, ptr %4, align 8, !dbg !143
  %19 = load i32, ptr %7, align 4, !dbg !144
  %20 = sext i32 %19 to i64, !dbg !143
  %21 = getelementptr inbounds i32, ptr %18, i64 %20, !dbg !143
  store i32 %17, ptr %21, align 4, !dbg !145
  br label %22, !dbg !143

22:                                               ; preds = %12
  %23 = load i32, ptr %7, align 4, !dbg !146
  %24 = add nsw i32 %23, 1, !dbg !146
  store i32 %24, ptr %7, align 4, !dbg !146
  br label %8, !dbg !147, !llvm.loop !148

25:                                               ; preds = %8
  ret void, !dbg !151
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @initCombList(ptr noundef %0, i32 noundef %1) #0 !dbg !152 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !155, !DIExpression(), !156)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !157, !DIExpression(), !158)
    #dbg_declare(ptr %5, !159, !DIExpression(), !160)
  store i32 0, ptr %5, align 4, !dbg !161
  br label %6, !dbg !163

6:                                                ; preds = %16, %2
  %7 = load i32, ptr %5, align 4, !dbg !164
  %8 = load i32, ptr %4, align 4, !dbg !166
  %9 = icmp slt i32 %7, %8, !dbg !167
  br i1 %9, label %10, label %19, !dbg !168

10:                                               ; preds = %6
  %11 = load ptr, ptr %3, align 8, !dbg !169
  %12 = load i32, ptr %5, align 4, !dbg !170
  %13 = sext i32 %12 to i64, !dbg !169
  %14 = getelementptr inbounds %struct.Comb, ptr %11, i64 %13, !dbg !169
  %15 = getelementptr inbounds nuw %struct.Comb, ptr %14, i32 0, i32 2, !dbg !171
  store i32 0, ptr %15, align 4, !dbg !172
  br label %16, !dbg !169

16:                                               ; preds = %10
  %17 = load i32, ptr %5, align 4, !dbg !173
  %18 = add nsw i32 %17, 1, !dbg !173
  store i32 %18, ptr %5, align 4, !dbg !173
  br label %6, !dbg !174, !llvm.loop !175

19:                                               ; preds = %6
  ret void, !dbg !177
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @saveSolution(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !178 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !181, !DIExpression(), !182)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !183, !DIExpression(), !184)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !185, !DIExpression(), !186)
    #dbg_declare(ptr %7, !187, !DIExpression(), !188)
  store i32 0, ptr %7, align 4, !dbg !189
  br label %8, !dbg !191

8:                                                ; preds = %46, %3
  %9 = load i32, ptr %7, align 4, !dbg !192
  %10 = load i32, ptr %6, align 4, !dbg !194
  %11 = icmp slt i32 %9, %10, !dbg !195
  br i1 %11, label %12, label %49, !dbg !196

12:                                               ; preds = %8
  %13 = load ptr, ptr %5, align 8, !dbg !197
  %14 = load i32, ptr %7, align 4, !dbg !199
  %15 = sext i32 %14 to i64, !dbg !197
  %16 = getelementptr inbounds %struct.Comb, ptr %13, i64 %15, !dbg !197
  %17 = getelementptr inbounds nuw %struct.Comb, ptr %16, i32 0, i32 0, !dbg !200
  %18 = load i32, ptr %17, align 4, !dbg !200
  %19 = load ptr, ptr %4, align 8, !dbg !201
  %20 = load i32, ptr %7, align 4, !dbg !202
  %21 = sext i32 %20 to i64, !dbg !201
  %22 = getelementptr inbounds %struct.Comb, ptr %19, i64 %21, !dbg !201
  %23 = getelementptr inbounds nuw %struct.Comb, ptr %22, i32 0, i32 0, !dbg !203
  store i32 %18, ptr %23, align 4, !dbg !204
  %24 = load ptr, ptr %5, align 8, !dbg !205
  %25 = load i32, ptr %7, align 4, !dbg !206
  %26 = sext i32 %25 to i64, !dbg !205
  %27 = getelementptr inbounds %struct.Comb, ptr %24, i64 %26, !dbg !205
  %28 = getelementptr inbounds nuw %struct.Comb, ptr %27, i32 0, i32 1, !dbg !207
  %29 = load i32, ptr %28, align 4, !dbg !207
  %30 = load ptr, ptr %4, align 8, !dbg !208
  %31 = load i32, ptr %7, align 4, !dbg !209
  %32 = sext i32 %31 to i64, !dbg !208
  %33 = getelementptr inbounds %struct.Comb, ptr %30, i64 %32, !dbg !208
  %34 = getelementptr inbounds nuw %struct.Comb, ptr %33, i32 0, i32 1, !dbg !210
  store i32 %29, ptr %34, align 4, !dbg !211
  %35 = load ptr, ptr %5, align 8, !dbg !212
  %36 = load i32, ptr %7, align 4, !dbg !213
  %37 = sext i32 %36 to i64, !dbg !212
  %38 = getelementptr inbounds %struct.Comb, ptr %35, i64 %37, !dbg !212
  %39 = getelementptr inbounds nuw %struct.Comb, ptr %38, i32 0, i32 2, !dbg !214
  %40 = load i32, ptr %39, align 4, !dbg !214
  %41 = load ptr, ptr %4, align 8, !dbg !215
  %42 = load i32, ptr %7, align 4, !dbg !216
  %43 = sext i32 %42 to i64, !dbg !215
  %44 = getelementptr inbounds %struct.Comb, ptr %41, i64 %43, !dbg !215
  %45 = getelementptr inbounds nuw %struct.Comb, ptr %44, i32 0, i32 2, !dbg !217
  store i32 %40, ptr %45, align 4, !dbg !218
  br label %46, !dbg !219

46:                                               ; preds = %12
  %47 = load i32, ptr %7, align 4, !dbg !220
  %48 = add nsw i32 %47, 1, !dbg !220
  store i32 %48, ptr %7, align 4, !dbg !220
  br label %8, !dbg !221, !llvm.loop !222

49:                                               ; preds = %8
  %50 = load ptr, ptr %4, align 8, !dbg !224
  %51 = load i32, ptr %6, align 4, !dbg !225
  %52 = sext i32 %51 to i64, !dbg !224
  %53 = getelementptr inbounds %struct.Comb, ptr %50, i64 %52, !dbg !224
  %54 = getelementptr inbounds nuw %struct.Comb, ptr %53, i32 0, i32 2, !dbg !226
  store i32 0, ptr %54, align 4, !dbg !227
  ret void, !dbg !228
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @calculate(ptr noundef %0) #0 !dbg !229 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !232, !DIExpression(), !233)
  %4 = load ptr, ptr %3, align 8, !dbg !234
  %5 = getelementptr inbounds nuw %struct.Comb, ptr %4, i32 0, i32 2, !dbg !235
  %6 = load i32, ptr %5, align 4, !dbg !235
  switch i32 %6, label %39 [
    i32 1, label %7
    i32 2, label %15
    i32 3, label %23
    i32 4, label %31
  ], !dbg !236

7:                                                ; preds = %1
  %8 = load ptr, ptr %3, align 8, !dbg !237
  %9 = getelementptr inbounds nuw %struct.Comb, ptr %8, i32 0, i32 0, !dbg !239
  %10 = load i32, ptr %9, align 4, !dbg !239
  %11 = load ptr, ptr %3, align 8, !dbg !240
  %12 = getelementptr inbounds nuw %struct.Comb, ptr %11, i32 0, i32 1, !dbg !241
  %13 = load i32, ptr %12, align 4, !dbg !241
  %14 = add nsw i32 %10, %13, !dbg !242
  store i32 %14, ptr %2, align 4, !dbg !243
  br label %40, !dbg !243

15:                                               ; preds = %1
  %16 = load ptr, ptr %3, align 8, !dbg !244
  %17 = getelementptr inbounds nuw %struct.Comb, ptr %16, i32 0, i32 0, !dbg !245
  %18 = load i32, ptr %17, align 4, !dbg !245
  %19 = load ptr, ptr %3, align 8, !dbg !246
  %20 = getelementptr inbounds nuw %struct.Comb, ptr %19, i32 0, i32 1, !dbg !247
  %21 = load i32, ptr %20, align 4, !dbg !247
  %22 = sub nsw i32 %18, %21, !dbg !248
  store i32 %22, ptr %2, align 4, !dbg !249
  br label %40, !dbg !249

23:                                               ; preds = %1
  %24 = load ptr, ptr %3, align 8, !dbg !250
  %25 = getelementptr inbounds nuw %struct.Comb, ptr %24, i32 0, i32 0, !dbg !251
  %26 = load i32, ptr %25, align 4, !dbg !251
  %27 = load ptr, ptr %3, align 8, !dbg !252
  %28 = getelementptr inbounds nuw %struct.Comb, ptr %27, i32 0, i32 1, !dbg !253
  %29 = load i32, ptr %28, align 4, !dbg !253
  %30 = mul nsw i32 %26, %29, !dbg !254
  store i32 %30, ptr %2, align 4, !dbg !255
  br label %40, !dbg !255

31:                                               ; preds = %1
  %32 = load ptr, ptr %3, align 8, !dbg !256
  %33 = getelementptr inbounds nuw %struct.Comb, ptr %32, i32 0, i32 0, !dbg !257
  %34 = load i32, ptr %33, align 4, !dbg !257
  %35 = load ptr, ptr %3, align 8, !dbg !258
  %36 = getelementptr inbounds nuw %struct.Comb, ptr %35, i32 0, i32 1, !dbg !259
  %37 = load i32, ptr %36, align 4, !dbg !259
  %38 = sdiv i32 %34, %37, !dbg !260
  store i32 %38, ptr %2, align 4, !dbg !261
  br label %40, !dbg !261

39:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !262
  br label %40, !dbg !262

40:                                               ; preds = %39, %31, %23, %15, %7
  %41 = load i32, ptr %2, align 4, !dbg !263
  ret i32 %41, !dbg !263
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @printSolution(ptr noundef %0, i32 noundef %1) #0 !dbg !264 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !265, !DIExpression(), !266)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !267, !DIExpression(), !268)
    #dbg_declare(ptr %5, !269, !DIExpression(), !270)
  store i32 0, ptr %5, align 4, !dbg !271
  br label %6, !dbg !273

6:                                                ; preds = %64, %2
  %7 = load i32, ptr %5, align 4, !dbg !274
  %8 = load i32, ptr %4, align 4, !dbg !276
  %9 = icmp slt i32 %7, %8, !dbg !277
  br i1 %9, label %10, label %67, !dbg !278

10:                                               ; preds = %6
  %11 = load ptr, ptr %3, align 8, !dbg !279
  %12 = load i32, ptr %5, align 4, !dbg !281
  %13 = sext i32 %12 to i64, !dbg !279
  %14 = getelementptr inbounds %struct.Comb, ptr %11, i64 %13, !dbg !279
  %15 = getelementptr inbounds nuw %struct.Comb, ptr %14, i32 0, i32 0, !dbg !282
  %16 = load i32, ptr %15, align 4, !dbg !282
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %16), !dbg !283
  %18 = load ptr, ptr %3, align 8, !dbg !284
  %19 = load i32, ptr %5, align 4, !dbg !285
  %20 = sext i32 %19 to i64, !dbg !284
  %21 = getelementptr inbounds %struct.Comb, ptr %18, i64 %20, !dbg !284
  %22 = getelementptr inbounds nuw %struct.Comb, ptr %21, i32 0, i32 2, !dbg !286
  %23 = load i32, ptr %22, align 4, !dbg !286
  switch i32 %23, label %34 [
    i32 0, label %24
    i32 1, label %26
    i32 2, label %28
    i32 3, label %30
    i32 4, label %32
  ], !dbg !287

24:                                               ; preds = %10
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !288
  br label %42, !dbg !290

26:                                               ; preds = %10
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !291
  br label %42, !dbg !292

28:                                               ; preds = %10
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.5), !dbg !293
  br label %42, !dbg !294

30:                                               ; preds = %10
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str.6), !dbg !295
  br label %42, !dbg !296

32:                                               ; preds = %10
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str.7), !dbg !297
  br label %42, !dbg !298

34:                                               ; preds = %10
  %35 = load ptr, ptr %3, align 8, !dbg !299
  %36 = load i32, ptr %5, align 4, !dbg !300
  %37 = sext i32 %36 to i64, !dbg !299
  %38 = getelementptr inbounds %struct.Comb, ptr %35, i64 %37, !dbg !299
  %39 = getelementptr inbounds nuw %struct.Comb, ptr %38, i32 0, i32 2, !dbg !301
  %40 = load i32, ptr %39, align 4, !dbg !301
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %40), !dbg !302
  br label %42, !dbg !303

42:                                               ; preds = %34, %32, %30, %28, %26, %24
  %43 = load ptr, ptr %3, align 8, !dbg !304
  %44 = load i32, ptr %5, align 4, !dbg !305
  %45 = sext i32 %44 to i64, !dbg !304
  %46 = getelementptr inbounds %struct.Comb, ptr %43, i64 %45, !dbg !304
  %47 = getelementptr inbounds nuw %struct.Comb, ptr %46, i32 0, i32 1, !dbg !306
  %48 = load i32, ptr %47, align 4, !dbg !306
  %49 = load ptr, ptr %3, align 8, !dbg !307
  %50 = load i32, ptr %5, align 4, !dbg !308
  %51 = sext i32 %50 to i64, !dbg !307
  %52 = getelementptr inbounds %struct.Comb, ptr %49, i64 %51, !dbg !307
  %53 = call i32 @calculate(ptr noundef %52), !dbg !309
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %48, i32 noundef %53), !dbg !310
  %55 = load i32, ptr %5, align 4, !dbg !311
  %56 = load i32, ptr %4, align 4, !dbg !313
  %57 = sub nsw i32 %56, 1, !dbg !314
  %58 = icmp slt i32 %55, %57, !dbg !315
  br i1 %58, label %59, label %61, !dbg !315

59:                                               ; preds = %42
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str.10), !dbg !316
  br label %63, !dbg !316

61:                                               ; preds = %42
  %62 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !317
  br label %63

63:                                               ; preds = %61, %59
  br label %64, !dbg !318

64:                                               ; preds = %63
  %65 = load i32, ptr %5, align 4, !dbg !319
  %66 = add nsw i32 %65, 1, !dbg !319
  store i32 %66, ptr %5, align 4, !dbg !319
  br label %6, !dbg !320, !llvm.loop !321

67:                                               ; preds = %6
  %68 = call i32 (ptr, ...) @printf(ptr noundef @.str.12), !dbg !323
  ret void, !dbg !324
}

declare i32 @printf(ptr noundef, ...) #4

; Function Attrs: noinline nounwind uwtable
define dso_local void @printList(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !325 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !328, !DIExpression(), !329)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !330, !DIExpression(), !331)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !332, !DIExpression(), !333)
    #dbg_declare(ptr %7, !334, !DIExpression(), !335)
  store i32 0, ptr %7, align 4, !dbg !336
  br label %8, !dbg !338

8:                                                ; preds = %26, %3
  %9 = load i32, ptr %7, align 4, !dbg !339
  %10 = load i32, ptr %5, align 4, !dbg !341
  %11 = icmp slt i32 %9, %10, !dbg !342
  br i1 %11, label %12, label %29, !dbg !343

12:                                               ; preds = %8
  %13 = load i32, ptr %7, align 4, !dbg !344
  %14 = shl i32 1, %13, !dbg !347
  %15 = load i32, ptr %6, align 4, !dbg !348
  %16 = and i32 %14, %15, !dbg !349
  %17 = icmp ne i32 %16, 0, !dbg !349
  br i1 %17, label %18, label %19, !dbg !349

18:                                               ; preds = %12
  br label %26, !dbg !350

19:                                               ; preds = %12
  %20 = load ptr, ptr %4, align 8, !dbg !351
  %21 = load i32, ptr %7, align 4, !dbg !352
  %22 = sext i32 %21 to i64, !dbg !351
  %23 = getelementptr inbounds i32, ptr %20, i64 %22, !dbg !351
  %24 = load i32, ptr %23, align 4, !dbg !351
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %24), !dbg !353
  br label %26, !dbg !354

26:                                               ; preds = %19, %18
  %27 = load i32, ptr %7, align 4, !dbg !355
  %28 = add nsw i32 %27, 1, !dbg !355
  store i32 %28, ptr %7, align 4, !dbg !355
  br label %8, !dbg !356, !llvm.loop !357

29:                                               ; preds = %8
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.12), !dbg !359
  ret void, !dbg !360
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @recSearch(i32 noundef %0, i32 noundef %1) #0 !dbg !361 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !364, !DIExpression(), !365)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !366, !DIExpression(), !367)
    #dbg_declare(ptr %5, !368, !DIExpression(), !369)
    #dbg_declare(ptr %6, !370, !DIExpression(), !371)
    #dbg_declare(ptr %7, !372, !DIExpression(), !373)
    #dbg_declare(ptr %8, !374, !DIExpression(), !375)
  %12 = load i32, ptr @stopSearch, align 4, !dbg !376
  %13 = icmp ne i32 %12, 0, !dbg !376
  br i1 %13, label %14, label %15, !dbg !376

14:                                               ; preds = %2
  br label %194, !dbg !378

15:                                               ; preds = %2
  %16 = load i32, ptr @nbNodes, align 4, !dbg !379
  %17 = add nsw i32 %16, 1, !dbg !379
  store i32 %17, ptr @nbNodes, align 4, !dbg !379
  %18 = load i32, ptr %3, align 4, !dbg !380
  %19 = load i32, ptr @dmax, align 4, !dbg !382
  %20 = icmp eq i32 %18, %19, !dbg !383
  br i1 %20, label %21, label %59, !dbg !383

21:                                               ; preds = %15
  %22 = load ptr, ptr @workList, align 8, !dbg !384
  %23 = load i32, ptr @listLength, align 4, !dbg !387
  %24 = load i32, ptr %3, align 4, !dbg !388
  %25 = add nsw i32 %23, %24, !dbg !389
  %26 = sub nsw i32 %25, 1, !dbg !390
  %27 = sext i32 %26 to i64, !dbg !384
  %28 = getelementptr inbounds i32, ptr %22, i64 %27, !dbg !384
  %29 = load i32, ptr %28, align 4, !dbg !384
  %30 = load i32, ptr @goal, align 4, !dbg !391
  %31 = sub nsw i32 %29, %30, !dbg !392
  %32 = call i32 @llvm.abs.i32(i32 %31, i1 true), !dbg !393
  %33 = load i32, ptr @best, align 4, !dbg !394
  %34 = load i32, ptr @goal, align 4, !dbg !395
  %35 = sub nsw i32 %33, %34, !dbg !396
  %36 = call i32 @llvm.abs.i32(i32 %35, i1 true), !dbg !397
  %37 = icmp slt i32 %32, %36, !dbg !398
  br i1 %37, label %38, label %58, !dbg !398

38:                                               ; preds = %21
  %39 = load ptr, ptr @workList, align 8, !dbg !399
  %40 = load i32, ptr @listLength, align 4, !dbg !401
  %41 = load i32, ptr %3, align 4, !dbg !402
  %42 = add nsw i32 %40, %41, !dbg !403
  %43 = sub nsw i32 %42, 1, !dbg !404
  %44 = sext i32 %43 to i64, !dbg !399
  %45 = getelementptr inbounds i32, ptr %39, i64 %44, !dbg !399
  %46 = load i32, ptr %45, align 4, !dbg !399
  store i32 %46, ptr @best, align 4, !dbg !405
  %47 = load i32, ptr %3, align 4, !dbg !406
  store i32 %47, ptr @bestDepth, align 4, !dbg !407
  %48 = load ptr, ptr @solution, align 8, !dbg !408
  %49 = load ptr, ptr @combList, align 8, !dbg !409
  %50 = load i32, ptr %3, align 4, !dbg !410
  call void @saveSolution(ptr noundef %48, ptr noundef %49, i32 noundef %50), !dbg !411
  %51 = load i32, ptr @best, align 4, !dbg !412
  %52 = load i32, ptr @goal, align 4, !dbg !414
  %53 = icmp eq i32 %51, %52, !dbg !415
  br i1 %53, label %54, label %57, !dbg !415

54:                                               ; preds = %38
  %55 = load ptr, ptr @combList, align 8, !dbg !416
  %56 = load i32, ptr %3, align 4, !dbg !418
  call void @printSolution(ptr noundef %55, i32 noundef %56), !dbg !419
  store i32 1, ptr @stopSearch, align 4, !dbg !420
  br label %57, !dbg !421

57:                                               ; preds = %54, %38
  br label %58, !dbg !422

58:                                               ; preds = %57, %21
  br label %194, !dbg !423

59:                                               ; preds = %15
    #dbg_declare(ptr %9, !424, !DIExpression(), !426)
    #dbg_declare(ptr %10, !427, !DIExpression(), !428)
    #dbg_declare(ptr %11, !429, !DIExpression(), !430)
  store i32 1, ptr %5, align 4, !dbg !431
  br label %60, !dbg !433

60:                                               ; preds = %190, %59
  %61 = load i32, ptr %5, align 4, !dbg !434
  %62 = icmp sle i32 %61, 4, !dbg !436
  br i1 %62, label %63, label %193, !dbg !437

63:                                               ; preds = %60
  store i32 0, ptr %7, align 4, !dbg !438
  br label %64, !dbg !441

64:                                               ; preds = %186, %63
  %65 = load i32, ptr %7, align 4, !dbg !442
  %66 = load i32, ptr @listLength, align 4, !dbg !444
  %67 = load i32, ptr %3, align 4, !dbg !445
  %68 = add nsw i32 %66, %67, !dbg !446
  %69 = icmp slt i32 %65, %68, !dbg !447
  br i1 %69, label %70, label %189, !dbg !448

70:                                               ; preds = %64
  %71 = load i32, ptr %7, align 4, !dbg !449
  %72 = shl i32 1, %71, !dbg !452
  %73 = load i32, ptr %4, align 4, !dbg !453
  %74 = and i32 %72, %73, !dbg !454
  %75 = icmp ne i32 %74, 0, !dbg !454
  br i1 %75, label %76, label %77, !dbg !454

76:                                               ; preds = %70
  br label %186, !dbg !455

77:                                               ; preds = %70
  store i32 0, ptr %8, align 4, !dbg !456
  br label %78, !dbg !458

78:                                               ; preds = %182, %77
  %79 = load i32, ptr %8, align 4, !dbg !459
  %80 = load i32, ptr %7, align 4, !dbg !461
  %81 = icmp slt i32 %79, %80, !dbg !462
  br i1 %81, label %82, label %185, !dbg !463

82:                                               ; preds = %78
  %83 = load i32, ptr %8, align 4, !dbg !464
  %84 = shl i32 1, %83, !dbg !467
  %85 = load i32, ptr %4, align 4, !dbg !468
  %86 = and i32 %84, %85, !dbg !469
  %87 = icmp ne i32 %86, 0, !dbg !469
  br i1 %87, label %88, label %89, !dbg !469

88:                                               ; preds = %82
  br label %182, !dbg !470

89:                                               ; preds = %82
  %90 = load ptr, ptr @workList, align 8, !dbg !471
  %91 = load i32, ptr %7, align 4, !dbg !472
  %92 = sext i32 %91 to i64, !dbg !471
  %93 = getelementptr inbounds i32, ptr %90, i64 %92, !dbg !471
  %94 = load i32, ptr %93, align 4, !dbg !471
  store i32 %94, ptr %9, align 4, !dbg !473
  %95 = load ptr, ptr @workList, align 8, !dbg !474
  %96 = load i32, ptr %8, align 4, !dbg !475
  %97 = sext i32 %96 to i64, !dbg !474
  %98 = getelementptr inbounds i32, ptr %95, i64 %97, !dbg !474
  %99 = load i32, ptr %98, align 4, !dbg !474
  store i32 %99, ptr %10, align 4, !dbg !476
  %100 = load i32, ptr %5, align 4, !dbg !477
  %101 = icmp eq i32 %100, 3, !dbg !479
  br i1 %101, label %105, label %102, !dbg !480

102:                                              ; preds = %89
  %103 = load i32, ptr %5, align 4, !dbg !481
  %104 = icmp eq i32 %103, 4, !dbg !482
  br i1 %104, label %105, label %112, !dbg !483

105:                                              ; preds = %102, %89
  %106 = load i32, ptr %9, align 4, !dbg !484
  %107 = icmp eq i32 %106, 1, !dbg !485
  br i1 %107, label %111, label %108, !dbg !486

108:                                              ; preds = %105
  %109 = load i32, ptr %10, align 4, !dbg !487
  %110 = icmp eq i32 %109, 1, !dbg !488
  br i1 %110, label %111, label %112, !dbg !483

111:                                              ; preds = %108, %105
  br label %182, !dbg !489

112:                                              ; preds = %108, %102
  %113 = load i32, ptr %9, align 4, !dbg !490
  %114 = icmp eq i32 %113, 0, !dbg !492
  br i1 %114, label %118, label %115, !dbg !493

115:                                              ; preds = %112
  %116 = load i32, ptr %10, align 4, !dbg !494
  %117 = icmp eq i32 %116, 0, !dbg !495
  br i1 %117, label %118, label %119, !dbg !493

118:                                              ; preds = %115, %112
  br label %182, !dbg !496

119:                                              ; preds = %115
  %120 = load i32, ptr %5, align 4, !dbg !497
  %121 = icmp eq i32 %120, 4, !dbg !499
  br i1 %121, label %122, label %128, !dbg !500

122:                                              ; preds = %119
  %123 = load i32, ptr %9, align 4, !dbg !501
  %124 = load i32, ptr %10, align 4, !dbg !502
  %125 = srem i32 %123, %124, !dbg !503
  %126 = icmp ne i32 %125, 0, !dbg !503
  br i1 %126, label %127, label %128, !dbg !500

127:                                              ; preds = %122
  br label %182, !dbg !504

128:                                              ; preds = %122, %119
  %129 = load i32, ptr %5, align 4, !dbg !505
  %130 = icmp eq i32 %129, 4, !dbg !507
  br i1 %130, label %134, label %131, !dbg !508

131:                                              ; preds = %128
  %132 = load i32, ptr %5, align 4, !dbg !509
  %133 = icmp eq i32 %132, 2, !dbg !510
  br i1 %133, label %134, label %142, !dbg !511

134:                                              ; preds = %131, %128
  %135 = load i32, ptr %9, align 4, !dbg !512
  %136 = load i32, ptr %10, align 4, !dbg !513
  %137 = icmp slt i32 %135, %136, !dbg !514
  br i1 %137, label %138, label %142, !dbg !511

138:                                              ; preds = %134
  %139 = load i32, ptr %9, align 4, !dbg !515
  store i32 %139, ptr %11, align 4, !dbg !517
  %140 = load i32, ptr %10, align 4, !dbg !518
  store i32 %140, ptr %9, align 4, !dbg !519
  %141 = load i32, ptr %11, align 4, !dbg !520
  store i32 %141, ptr %10, align 4, !dbg !521
  br label %142, !dbg !522

142:                                              ; preds = %138, %134, %131
  %143 = load i32, ptr %4, align 4, !dbg !523
  %144 = load i32, ptr %7, align 4, !dbg !524
  %145 = shl i32 1, %144, !dbg !525
  %146 = or i32 %143, %145, !dbg !526
  %147 = load i32, ptr %8, align 4, !dbg !527
  %148 = shl i32 1, %147, !dbg !528
  %149 = or i32 %146, %148, !dbg !529
  store i32 %149, ptr %6, align 4, !dbg !530
  %150 = load i32, ptr %9, align 4, !dbg !531
  %151 = load ptr, ptr @combList, align 8, !dbg !532
  %152 = load i32, ptr %3, align 4, !dbg !533
  %153 = sext i32 %152 to i64, !dbg !532
  %154 = getelementptr inbounds %struct.Comb, ptr %151, i64 %153, !dbg !532
  %155 = getelementptr inbounds nuw %struct.Comb, ptr %154, i32 0, i32 0, !dbg !534
  store i32 %150, ptr %155, align 4, !dbg !535
  %156 = load i32, ptr %10, align 4, !dbg !536
  %157 = load ptr, ptr @combList, align 8, !dbg !537
  %158 = load i32, ptr %3, align 4, !dbg !538
  %159 = sext i32 %158 to i64, !dbg !537
  %160 = getelementptr inbounds %struct.Comb, ptr %157, i64 %159, !dbg !537
  %161 = getelementptr inbounds nuw %struct.Comb, ptr %160, i32 0, i32 1, !dbg !539
  store i32 %156, ptr %161, align 4, !dbg !540
  %162 = load i32, ptr %5, align 4, !dbg !541
  %163 = load ptr, ptr @combList, align 8, !dbg !542
  %164 = load i32, ptr %3, align 4, !dbg !543
  %165 = sext i32 %164 to i64, !dbg !542
  %166 = getelementptr inbounds %struct.Comb, ptr %163, i64 %165, !dbg !542
  %167 = getelementptr inbounds nuw %struct.Comb, ptr %166, i32 0, i32 2, !dbg !544
  store i32 %162, ptr %167, align 4, !dbg !545
  %168 = load ptr, ptr @combList, align 8, !dbg !546
  %169 = load i32, ptr %3, align 4, !dbg !547
  %170 = sext i32 %169 to i64, !dbg !546
  %171 = getelementptr inbounds %struct.Comb, ptr %168, i64 %170, !dbg !546
  %172 = call i32 @calculate(ptr noundef %171), !dbg !548
  %173 = load ptr, ptr @workList, align 8, !dbg !549
  %174 = load i32, ptr @listLength, align 4, !dbg !550
  %175 = load i32, ptr %3, align 4, !dbg !551
  %176 = add nsw i32 %174, %175, !dbg !552
  %177 = sext i32 %176 to i64, !dbg !549
  %178 = getelementptr inbounds i32, ptr %173, i64 %177, !dbg !549
  store i32 %172, ptr %178, align 4, !dbg !553
  %179 = load i32, ptr %3, align 4, !dbg !554
  %180 = add nsw i32 %179, 1, !dbg !555
  %181 = load i32, ptr %6, align 4, !dbg !556
  call void @recSearch(i32 noundef %180, i32 noundef %181), !dbg !557
  br label %182, !dbg !558

182:                                              ; preds = %142, %127, %118, %111, %88
  %183 = load i32, ptr %8, align 4, !dbg !559
  %184 = add nsw i32 %183, 1, !dbg !559
  store i32 %184, ptr %8, align 4, !dbg !559
  br label %78, !dbg !560, !llvm.loop !561

185:                                              ; preds = %78
  br label %186, !dbg !563

186:                                              ; preds = %185, %76
  %187 = load i32, ptr %7, align 4, !dbg !564
  %188 = add nsw i32 %187, 1, !dbg !564
  store i32 %188, ptr %7, align 4, !dbg !564
  br label %64, !dbg !565, !llvm.loop !566

189:                                              ; preds = %64
  br label %190, !dbg !568

190:                                              ; preds = %189
  %191 = load i32, ptr %5, align 4, !dbg !569
  %192 = add nsw i32 %191, 1, !dbg !569
  store i32 %192, ptr %5, align 4, !dbg !569
  br label %60, !dbg !570, !llvm.loop !571

193:                                              ; preds = %60
  br label %194

194:                                              ; preds = %14, %193, %58
  ret void, !dbg !573
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #5

; Function Attrs: noinline nounwind uwtable
define dso_local void @doSearch() #0 !dbg !574 {
  %1 = alloca i32, align 4
    #dbg_declare(ptr %1, !577, !DIExpression(), !578)
  store i32 0, ptr %1, align 4, !dbg !579
  br label %2, !dbg !581

2:                                                ; preds = %27, %0
  %3 = load i32, ptr %1, align 4, !dbg !582
  %4 = load i32, ptr @listLength, align 4, !dbg !584
  %5 = icmp slt i32 %3, %4, !dbg !585
  br i1 %5, label %6, label %30, !dbg !586

6:                                                ; preds = %2
  %7 = load ptr, ptr @workList, align 8, !dbg !587
  %8 = load i32, ptr %1, align 4, !dbg !589
  %9 = sext i32 %8 to i64, !dbg !587
  %10 = getelementptr inbounds i32, ptr %7, i64 %9, !dbg !587
  %11 = load i32, ptr %10, align 4, !dbg !587
  %12 = load i32, ptr @goal, align 4, !dbg !590
  %13 = sub nsw i32 %11, %12, !dbg !591
  %14 = call i32 @llvm.abs.i32(i32 %13, i1 true), !dbg !592
  %15 = load i32, ptr @best, align 4, !dbg !593
  %16 = load i32, ptr @goal, align 4, !dbg !594
  %17 = sub nsw i32 %15, %16, !dbg !595
  %18 = call i32 @llvm.abs.i32(i32 %17, i1 true), !dbg !596
  %19 = icmp slt i32 %14, %18, !dbg !597
  br i1 %19, label %20, label %26, !dbg !597

20:                                               ; preds = %6
  %21 = load ptr, ptr @workList, align 8, !dbg !598
  %22 = load i32, ptr %1, align 4, !dbg !600
  %23 = sext i32 %22 to i64, !dbg !598
  %24 = getelementptr inbounds i32, ptr %21, i64 %23, !dbg !598
  %25 = load i32, ptr %24, align 4, !dbg !598
  store i32 %25, ptr @best, align 4, !dbg !601
  br label %26, !dbg !602

26:                                               ; preds = %20, %6
  br label %27, !dbg !603

27:                                               ; preds = %26
  %28 = load i32, ptr %1, align 4, !dbg !604
  %29 = add nsw i32 %28, 1, !dbg !604
  store i32 %29, ptr %1, align 4, !dbg !604
  br label %2, !dbg !605, !llvm.loop !606

30:                                               ; preds = %2
  %31 = load i32, ptr @best, align 4, !dbg !608
  %32 = load i32, ptr @goal, align 4, !dbg !610
  %33 = icmp eq i32 %31, %32, !dbg !611
  br i1 %33, label %34, label %36, !dbg !611

34:                                               ; preds = %30
  %35 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !612
  br label %55, !dbg !614

36:                                               ; preds = %30
  store i32 1, ptr @dmax, align 4, !dbg !615
  br label %37, !dbg !617

37:                                               ; preds = %46, %36
  %38 = load i32, ptr @dmax, align 4, !dbg !618
  %39 = load i32, ptr @listLength, align 4, !dbg !620
  %40 = icmp slt i32 %38, %39, !dbg !621
  br i1 %40, label %41, label %49, !dbg !622

41:                                               ; preds = %37
  call void @recSearch(i32 noundef 0, i32 noundef 0), !dbg !623
  %42 = load i32, ptr @stopSearch, align 4, !dbg !625
  %43 = icmp ne i32 %42, 0, !dbg !625
  br i1 %43, label %44, label %45, !dbg !625

44:                                               ; preds = %41
  br label %49, !dbg !627

45:                                               ; preds = %41
  br label %46, !dbg !628

46:                                               ; preds = %45
  %47 = load i32, ptr @dmax, align 4, !dbg !629
  %48 = add nsw i32 %47, 1, !dbg !629
  store i32 %48, ptr @dmax, align 4, !dbg !629
  br label %37, !dbg !630, !llvm.loop !631

49:                                               ; preds = %44, %37
  %50 = load i32, ptr @stopSearch, align 4, !dbg !633
  %51 = icmp eq i32 %50, 0, !dbg !635
  br i1 %51, label %52, label %55, !dbg !635

52:                                               ; preds = %49
  %53 = load ptr, ptr @solution, align 8, !dbg !636
  %54 = load i32, ptr @bestDepth, align 4, !dbg !637
  call void @printSolution(ptr noundef %53, i32 noundef %54), !dbg !638
  br label %55, !dbg !638

55:                                               ; preds = %34, %52, %49
  ret void, !dbg !639
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @getInput() #0 !dbg !640 {
  %1 = alloca [16 x i32], align 16
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
    #dbg_declare(ptr %1, !643, !DIExpression(), !647)
    #dbg_declare(ptr %2, !648, !DIExpression(), !649)
  store i32 0, ptr %2, align 4, !dbg !649
    #dbg_declare(ptr %3, !650, !DIExpression(), !651)
  %4 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 0, !dbg !652
  store i32 13, ptr %4, align 16, !dbg !653
  %5 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 1, !dbg !654
  store i32 32, ptr %5, align 4, !dbg !655
  %6 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 2, !dbg !656
  store i32 14, ptr %6, align 8, !dbg !657
  %7 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 3, !dbg !658
  store i32 1412, ptr %7, align 4, !dbg !659
  br label %8, !dbg !660

8:                                                ; preds = %16, %0
  %9 = call i32 @getchar(), !dbg !661
  store i32 %9, ptr %3, align 4, !dbg !662
  %10 = icmp ne i32 %9, 10, !dbg !663
  br i1 %10, label %11, label %14, !dbg !664

11:                                               ; preds = %8
  %12 = load i32, ptr %3, align 4, !dbg !665
  %13 = icmp ne i32 %12, -1, !dbg !666
  br label %14

14:                                               ; preds = %11, %8
  %15 = phi i1 [ false, %8 ], [ %13, %11 ], !dbg !667
  br i1 %15, label %16, label %27, !dbg !660

16:                                               ; preds = %14
  %17 = load i32, ptr %3, align 4, !dbg !668
  %18 = load ptr, ptr @stdin, align 8, !dbg !670
  %19 = call i32 @ungetc(i32 noundef %17, ptr noundef %18), !dbg !671
  %20 = load ptr, ptr @stdin, align 8, !dbg !672
  %21 = load i32, ptr %2, align 4, !dbg !673
  %22 = sext i32 %21 to i64, !dbg !674
  %23 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 %22, !dbg !674
  %24 = call i32 (ptr, ptr, ...) @__isoc99_fscanf(ptr noundef %20, ptr noundef @.str.2, ptr noundef %23), !dbg !675
  %25 = load i32, ptr %2, align 4, !dbg !676
  %26 = add nsw i32 %25, 1, !dbg !676
  store i32 %26, ptr %2, align 4, !dbg !676
  br label %8, !dbg !660, !llvm.loop !677

27:                                               ; preds = %14
  %28 = load i32, ptr %2, align 4, !dbg !679
  %29 = icmp eq i32 %28, 0, !dbg !681
  br i1 %29, label %30, label %31, !dbg !681

30:                                               ; preds = %27
  store i32 4, ptr %2, align 4, !dbg !682
  br label %31, !dbg !683

31:                                               ; preds = %30, %27
  %32 = load i32, ptr %2, align 4, !dbg !684
  %33 = sub nsw i32 %32, 1, !dbg !685
  store i32 %33, ptr @listLength, align 4, !dbg !686
  %34 = load i32, ptr @listLength, align 4, !dbg !687
  %35 = sext i32 %34 to i64, !dbg !688
  %36 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 %35, !dbg !688
  %37 = load i32, ptr %36, align 4, !dbg !688
  store i32 %37, ptr @goal, align 4, !dbg !689
  %38 = load i32, ptr @listLength, align 4, !dbg !690
  %39 = mul nsw i32 2, %38, !dbg !691
  %40 = call ptr @newWorkList(i32 noundef %39), !dbg !692
  store ptr %40, ptr @workList, align 8, !dbg !693
  %41 = load i32, ptr @listLength, align 4, !dbg !694
  %42 = call ptr @newCombList(i32 noundef %41), !dbg !695
  store ptr %42, ptr @combList, align 8, !dbg !696
  %43 = load i32, ptr @listLength, align 4, !dbg !697
  %44 = call ptr @newCombList(i32 noundef %43), !dbg !698
  store ptr %44, ptr @solution, align 8, !dbg !699
  %45 = load ptr, ptr @workList, align 8, !dbg !700
  %46 = getelementptr inbounds [16 x i32], ptr %1, i64 0, i64 0, !dbg !701
  %47 = load i32, ptr @listLength, align 4, !dbg !702
  call void @initWorkList(ptr noundef %45, ptr noundef %46, i32 noundef %47), !dbg !703
  %48 = load ptr, ptr @combList, align 8, !dbg !704
  %49 = load i32, ptr @listLength, align 4, !dbg !705
  call void @initCombList(ptr noundef %48, i32 noundef %49), !dbg !706
  %50 = load ptr, ptr @solution, align 8, !dbg !707
  %51 = load i32, ptr @listLength, align 4, !dbg !708
  call void @initCombList(ptr noundef %50, i32 noundef %51), !dbg !709
  %52 = load i32, ptr @listLength, align 4, !dbg !710
  ret i32 %52, !dbg !711
}

declare i32 @getchar() #4

declare i32 @ungetc(i32 noundef, ptr noundef) #4

declare i32 @__isoc99_fscanf(ptr noundef, ptr noundef, ...) #4

; Function Attrs: noinline nounwind uwtable
define dso_local void @search() #0 !dbg !712 {
  store i32 0, ptr @stopSearch, align 4, !dbg !713
  store i32 0, ptr @nbNodes, align 4, !dbg !714
  call void @doSearch(), !dbg !715
  ret void, !dbg !716
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !717 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !722, !DIExpression(), !723)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !724, !DIExpression(), !725)
  %6 = call i32 @getInput(), !dbg !726
  %7 = icmp ne i32 %6, 0, !dbg !726
  br i1 %7, label %8, label %9, !dbg !726

8:                                                ; preds = %2
  call void @search(), !dbg !728
  br label %9, !dbg !728

9:                                                ; preds = %8, %2
  ret i32 0, !dbg !729
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind allocsize(0,1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind allocsize(0,1) }
attributes #7 = { nounwind }
attributes #8 = { noreturn nounwind }

!llvm.dbg.cu = !{!50}
!llvm.module.flags = !{!80, !81, !82, !83, !84, !85}
!llvm.ident = !{!86}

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
!50 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !51, globals: !61, splitDebugInlining: false, nameTableKind: None)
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
!85 = !{i32 7, !"frame-pointer", i32 2}
!86 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!87 = distinct !DISubprogram(name: "newWorkList", scope: !2, file: !2, line: 72, type: !88, scopeLine: 78, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!88 = !DISubroutineType(types: !89)
!89 = !{!52, !53}
!90 = !{}
!91 = !DILocalVariable(name: "length", arg: 1, scope: !87, file: !2, line: 72, type: !53)
!92 = !DILocation(line: 72, column: 23, scope: !87)
!93 = !DILocalVariable(name: "newList", scope: !87, file: !2, line: 79, type: !52)
!94 = !DILocation(line: 79, column: 10, scope: !87)
!95 = !DILocation(line: 79, column: 36, scope: !87)
!96 = !DILocation(line: 79, column: 28, scope: !87)
!97 = !DILocation(line: 81, column: 9, scope: !98)
!98 = distinct !DILexicalBlock(scope: !87, file: !2, line: 81, column: 9)
!99 = !DILocation(line: 81, column: 26, scope: !98)
!100 = !DILocation(line: 81, column: 19, scope: !98)
!101 = !DILocation(line: 85, column: 11, scope: !102)
!102 = distinct !DILexicalBlock(scope: !98, file: !2, line: 84, column: 5)
!103 = !DILocation(line: 85, column: 2, scope: !102)
!104 = !DILocation(line: 86, column: 2, scope: !102)
!105 = distinct !DISubprogram(name: "newCombList", scope: !2, file: !2, line: 90, type: !106, scopeLine: 96, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!106 = !DISubroutineType(types: !107)
!107 = !{!54, !53}
!108 = !DILocalVariable(name: "length", arg: 1, scope: !105, file: !2, line: 90, type: !53)
!109 = !DILocation(line: 90, column: 24, scope: !105)
!110 = !DILocalVariable(name: "newList", scope: !105, file: !2, line: 97, type: !54)
!111 = !DILocation(line: 97, column: 11, scope: !105)
!112 = !DILocation(line: 97, column: 38, scope: !105)
!113 = !DILocation(line: 97, column: 30, scope: !105)
!114 = !DILocation(line: 99, column: 9, scope: !115)
!115 = distinct !DILexicalBlock(scope: !105, file: !2, line: 99, column: 9)
!116 = !DILocation(line: 99, column: 26, scope: !115)
!117 = !DILocation(line: 99, column: 19, scope: !115)
!118 = !DILocation(line: 103, column: 11, scope: !119)
!119 = distinct !DILexicalBlock(scope: !115, file: !2, line: 102, column: 5)
!120 = !DILocation(line: 103, column: 2, scope: !119)
!121 = !DILocation(line: 104, column: 2, scope: !119)
!122 = distinct !DISubprogram(name: "initWorkList", scope: !2, file: !2, line: 108, type: !123, scopeLine: 110, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!123 = !DISubroutineType(types: !124)
!124 = !{null, !52, !52, !53}
!125 = !DILocalVariable(name: "workList", arg: 1, scope: !122, file: !2, line: 108, type: !52)
!126 = !DILocation(line: 108, column: 25, scope: !122)
!127 = !DILocalVariable(name: "givenList", arg: 2, scope: !122, file: !2, line: 108, type: !52)
!128 = !DILocation(line: 108, column: 40, scope: !122)
!129 = !DILocalVariable(name: "length", arg: 3, scope: !122, file: !2, line: 108, type: !53)
!130 = !DILocation(line: 108, column: 55, scope: !122)
!131 = !DILocalVariable(name: "i", scope: !122, file: !2, line: 111, type: !53)
!132 = !DILocation(line: 111, column: 9, scope: !122)
!133 = !DILocation(line: 113, column: 12, scope: !134)
!134 = distinct !DILexicalBlock(scope: !122, file: !2, line: 113, column: 5)
!135 = !DILocation(line: 113, column: 10, scope: !134)
!136 = !DILocation(line: 113, column: 17, scope: !137)
!137 = distinct !DILexicalBlock(scope: !134, file: !2, line: 113, column: 5)
!138 = !DILocation(line: 113, column: 21, scope: !137)
!139 = !DILocation(line: 113, column: 19, scope: !137)
!140 = !DILocation(line: 113, column: 5, scope: !134)
!141 = !DILocation(line: 114, column: 16, scope: !137)
!142 = !DILocation(line: 114, column: 26, scope: !137)
!143 = !DILocation(line: 114, column: 2, scope: !137)
!144 = !DILocation(line: 114, column: 11, scope: !137)
!145 = !DILocation(line: 114, column: 14, scope: !137)
!146 = !DILocation(line: 113, column: 30, scope: !137)
!147 = !DILocation(line: 113, column: 5, scope: !137)
!148 = distinct !{!148, !140, !149, !150}
!149 = !DILocation(line: 114, column: 27, scope: !134)
!150 = !{!"llvm.loop.mustprogress"}
!151 = !DILocation(line: 115, column: 1, scope: !122)
!152 = distinct !DISubprogram(name: "initCombList", scope: !2, file: !2, line: 117, type: !153, scopeLine: 118, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!153 = !DISubroutineType(types: !154)
!154 = !{null, !54, !53}
!155 = !DILocalVariable(name: "combList", arg: 1, scope: !152, file: !2, line: 117, type: !54)
!156 = !DILocation(line: 117, column: 26, scope: !152)
!157 = !DILocalVariable(name: "length", arg: 2, scope: !152, file: !2, line: 117, type: !53)
!158 = !DILocation(line: 117, column: 40, scope: !152)
!159 = !DILocalVariable(name: "i", scope: !152, file: !2, line: 119, type: !53)
!160 = !DILocation(line: 119, column: 9, scope: !152)
!161 = !DILocation(line: 121, column: 12, scope: !162)
!162 = distinct !DILexicalBlock(scope: !152, file: !2, line: 121, column: 5)
!163 = !DILocation(line: 121, column: 10, scope: !162)
!164 = !DILocation(line: 121, column: 17, scope: !165)
!165 = distinct !DILexicalBlock(scope: !162, file: !2, line: 121, column: 5)
!166 = !DILocation(line: 121, column: 21, scope: !165)
!167 = !DILocation(line: 121, column: 19, scope: !165)
!168 = !DILocation(line: 121, column: 5, scope: !162)
!169 = !DILocation(line: 122, column: 2, scope: !165)
!170 = !DILocation(line: 122, column: 11, scope: !165)
!171 = !DILocation(line: 122, column: 14, scope: !165)
!172 = !DILocation(line: 122, column: 24, scope: !165)
!173 = !DILocation(line: 121, column: 30, scope: !165)
!174 = !DILocation(line: 121, column: 5, scope: !165)
!175 = distinct !{!175, !168, !176, !150}
!176 = !DILocation(line: 122, column: 26, scope: !162)
!177 = !DILocation(line: 123, column: 1, scope: !152)
!178 = distinct !DISubprogram(name: "saveSolution", scope: !2, file: !2, line: 127, type: !179, scopeLine: 132, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!179 = !DISubroutineType(types: !180)
!180 = !{null, !54, !54, !53}
!181 = !DILocalVariable(name: "sol", arg: 1, scope: !178, file: !2, line: 127, type: !54)
!182 = !DILocation(line: 127, column: 26, scope: !178)
!183 = !DILocalVariable(name: "combList", arg: 2, scope: !178, file: !2, line: 127, type: !54)
!184 = !DILocation(line: 127, column: 37, scope: !178)
!185 = !DILocalVariable(name: "length", arg: 3, scope: !178, file: !2, line: 127, type: !53)
!186 = !DILocation(line: 127, column: 51, scope: !178)
!187 = !DILocalVariable(name: "i", scope: !178, file: !2, line: 133, type: !53)
!188 = !DILocation(line: 133, column: 9, scope: !178)
!189 = !DILocation(line: 135, column: 12, scope: !190)
!190 = distinct !DILexicalBlock(scope: !178, file: !2, line: 135, column: 5)
!191 = !DILocation(line: 135, column: 10, scope: !190)
!192 = !DILocation(line: 135, column: 17, scope: !193)
!193 = distinct !DILexicalBlock(scope: !190, file: !2, line: 135, column: 5)
!194 = !DILocation(line: 135, column: 21, scope: !193)
!195 = !DILocation(line: 135, column: 19, scope: !193)
!196 = !DILocation(line: 135, column: 5, scope: !190)
!197 = !DILocation(line: 137, column: 20, scope: !198)
!198 = distinct !DILexicalBlock(scope: !193, file: !2, line: 136, column: 5)
!199 = !DILocation(line: 137, column: 29, scope: !198)
!200 = !DILocation(line: 137, column: 32, scope: !198)
!201 = !DILocation(line: 137, column: 2, scope: !198)
!202 = !DILocation(line: 137, column: 6, scope: !198)
!203 = !DILocation(line: 137, column: 9, scope: !198)
!204 = !DILocation(line: 137, column: 18, scope: !198)
!205 = !DILocation(line: 138, column: 20, scope: !198)
!206 = !DILocation(line: 138, column: 29, scope: !198)
!207 = !DILocation(line: 138, column: 32, scope: !198)
!208 = !DILocation(line: 138, column: 2, scope: !198)
!209 = !DILocation(line: 138, column: 6, scope: !198)
!210 = !DILocation(line: 138, column: 9, scope: !198)
!211 = !DILocation(line: 138, column: 18, scope: !198)
!212 = !DILocation(line: 139, column: 21, scope: !198)
!213 = !DILocation(line: 139, column: 30, scope: !198)
!214 = !DILocation(line: 139, column: 33, scope: !198)
!215 = !DILocation(line: 139, column: 2, scope: !198)
!216 = !DILocation(line: 139, column: 6, scope: !198)
!217 = !DILocation(line: 139, column: 9, scope: !198)
!218 = !DILocation(line: 139, column: 19, scope: !198)
!219 = !DILocation(line: 140, column: 5, scope: !198)
!220 = !DILocation(line: 135, column: 30, scope: !193)
!221 = !DILocation(line: 135, column: 5, scope: !193)
!222 = distinct !{!222, !196, !223, !150}
!223 = !DILocation(line: 140, column: 5, scope: !190)
!224 = !DILocation(line: 142, column: 5, scope: !178)
!225 = !DILocation(line: 142, column: 9, scope: !178)
!226 = !DILocation(line: 142, column: 17, scope: !178)
!227 = !DILocation(line: 142, column: 27, scope: !178)
!228 = !DILocation(line: 144, column: 1, scope: !178)
!229 = distinct !DISubprogram(name: "calculate", scope: !2, file: !2, line: 146, type: !230, scopeLine: 151, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!230 = !DISubroutineType(types: !231)
!231 = !{!53, !54}
!232 = !DILocalVariable(name: "comb", arg: 1, scope: !229, file: !2, line: 146, type: !54)
!233 = !DILocation(line: 146, column: 22, scope: !229)
!234 = !DILocation(line: 152, column: 13, scope: !229)
!235 = !DILocation(line: 152, column: 19, scope: !229)
!236 = !DILocation(line: 152, column: 5, scope: !229)
!237 = !DILocation(line: 154, column: 19, scope: !238)
!238 = distinct !DILexicalBlock(scope: !229, file: !2, line: 153, column: 5)
!239 = !DILocation(line: 154, column: 25, scope: !238)
!240 = !DILocation(line: 154, column: 36, scope: !238)
!241 = !DILocation(line: 154, column: 42, scope: !238)
!242 = !DILocation(line: 154, column: 34, scope: !238)
!243 = !DILocation(line: 154, column: 12, scope: !238)
!244 = !DILocation(line: 155, column: 19, scope: !238)
!245 = !DILocation(line: 155, column: 25, scope: !238)
!246 = !DILocation(line: 155, column: 36, scope: !238)
!247 = !DILocation(line: 155, column: 42, scope: !238)
!248 = !DILocation(line: 155, column: 34, scope: !238)
!249 = !DILocation(line: 155, column: 12, scope: !238)
!250 = !DILocation(line: 156, column: 19, scope: !238)
!251 = !DILocation(line: 156, column: 25, scope: !238)
!252 = !DILocation(line: 156, column: 36, scope: !238)
!253 = !DILocation(line: 156, column: 42, scope: !238)
!254 = !DILocation(line: 156, column: 34, scope: !238)
!255 = !DILocation(line: 156, column: 12, scope: !238)
!256 = !DILocation(line: 157, column: 19, scope: !238)
!257 = !DILocation(line: 157, column: 25, scope: !238)
!258 = !DILocation(line: 157, column: 36, scope: !238)
!259 = !DILocation(line: 157, column: 42, scope: !238)
!260 = !DILocation(line: 157, column: 34, scope: !238)
!261 = !DILocation(line: 157, column: 12, scope: !238)
!262 = !DILocation(line: 159, column: 11, scope: !238)
!263 = !DILocation(line: 161, column: 1, scope: !229)
!264 = distinct !DISubprogram(name: "printSolution", scope: !2, file: !2, line: 165, type: !153, scopeLine: 166, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!265 = !DILocalVariable(name: "combList", arg: 1, scope: !264, file: !2, line: 165, type: !54)
!266 = !DILocation(line: 165, column: 27, scope: !264)
!267 = !DILocalVariable(name: "length", arg: 2, scope: !264, file: !2, line: 165, type: !53)
!268 = !DILocation(line: 165, column: 41, scope: !264)
!269 = !DILocalVariable(name: "i", scope: !264, file: !2, line: 167, type: !53)
!270 = !DILocation(line: 167, column: 9, scope: !264)
!271 = !DILocation(line: 169, column: 12, scope: !272)
!272 = distinct !DILexicalBlock(scope: !264, file: !2, line: 169, column: 5)
!273 = !DILocation(line: 169, column: 10, scope: !272)
!274 = !DILocation(line: 169, column: 17, scope: !275)
!275 = distinct !DILexicalBlock(scope: !272, file: !2, line: 169, column: 5)
!276 = !DILocation(line: 169, column: 21, scope: !275)
!277 = !DILocation(line: 169, column: 19, scope: !275)
!278 = !DILocation(line: 169, column: 5, scope: !272)
!279 = !DILocation(line: 171, column: 16, scope: !280)
!280 = distinct !DILexicalBlock(scope: !275, file: !2, line: 170, column: 5)
!281 = !DILocation(line: 171, column: 25, scope: !280)
!282 = !DILocation(line: 171, column: 28, scope: !280)
!283 = !DILocation(line: 171, column: 2, scope: !280)
!284 = !DILocation(line: 173, column: 10, scope: !280)
!285 = !DILocation(line: 173, column: 19, scope: !280)
!286 = !DILocation(line: 173, column: 22, scope: !280)
!287 = !DILocation(line: 173, column: 2, scope: !280)
!288 = !DILocation(line: 175, column: 17, scope: !289)
!289 = distinct !DILexicalBlock(scope: !280, file: !2, line: 174, column: 2)
!290 = !DILocation(line: 175, column: 32, scope: !289)
!291 = !DILocation(line: 176, column: 16, scope: !289)
!292 = !DILocation(line: 176, column: 31, scope: !289)
!293 = !DILocation(line: 177, column: 16, scope: !289)
!294 = !DILocation(line: 177, column: 31, scope: !289)
!295 = !DILocation(line: 178, column: 16, scope: !289)
!296 = !DILocation(line: 178, column: 31, scope: !289)
!297 = !DILocation(line: 179, column: 16, scope: !289)
!298 = !DILocation(line: 179, column: 31, scope: !289)
!299 = !DILocation(line: 181, column: 32, scope: !289)
!300 = !DILocation(line: 181, column: 41, scope: !289)
!301 = !DILocation(line: 181, column: 44, scope: !289)
!302 = !DILocation(line: 181, column: 15, scope: !289)
!303 = !DILocation(line: 182, column: 2, scope: !289)
!304 = !DILocation(line: 184, column: 19, scope: !280)
!305 = !DILocation(line: 184, column: 28, scope: !280)
!306 = !DILocation(line: 184, column: 31, scope: !280)
!307 = !DILocation(line: 184, column: 53, scope: !280)
!308 = !DILocation(line: 184, column: 62, scope: !280)
!309 = !DILocation(line: 184, column: 41, scope: !280)
!310 = !DILocation(line: 184, column: 2, scope: !280)
!311 = !DILocation(line: 186, column: 6, scope: !312)
!312 = distinct !DILexicalBlock(scope: !280, file: !2, line: 186, column: 6)
!313 = !DILocation(line: 186, column: 10, scope: !312)
!314 = !DILocation(line: 186, column: 17, scope: !312)
!315 = !DILocation(line: 186, column: 8, scope: !312)
!316 = !DILocation(line: 186, column: 23, scope: !312)
!317 = !DILocation(line: 186, column: 44, scope: !312)
!318 = !DILocation(line: 187, column: 5, scope: !280)
!319 = !DILocation(line: 169, column: 30, scope: !275)
!320 = !DILocation(line: 169, column: 5, scope: !275)
!321 = distinct !{!321, !278, !322, !150}
!322 = !DILocation(line: 187, column: 5, scope: !272)
!323 = !DILocation(line: 189, column: 5, scope: !264)
!324 = !DILocation(line: 190, column: 1, scope: !264)
!325 = distinct !DISubprogram(name: "printList", scope: !2, file: !2, line: 192, type: !326, scopeLine: 193, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!326 = !DISubroutineType(types: !327)
!327 = !{null, !52, !53, !53}
!328 = !DILocalVariable(name: "list", arg: 1, scope: !325, file: !2, line: 192, type: !52)
!329 = !DILocation(line: 192, column: 22, scope: !325)
!330 = !DILocalVariable(name: "length", arg: 2, scope: !325, file: !2, line: 192, type: !53)
!331 = !DILocation(line: 192, column: 32, scope: !325)
!332 = !DILocalVariable(name: "mask", arg: 3, scope: !325, file: !2, line: 192, type: !53)
!333 = !DILocation(line: 192, column: 44, scope: !325)
!334 = !DILocalVariable(name: "i", scope: !325, file: !2, line: 194, type: !53)
!335 = !DILocation(line: 194, column: 9, scope: !325)
!336 = !DILocation(line: 196, column: 12, scope: !337)
!337 = distinct !DILexicalBlock(scope: !325, file: !2, line: 196, column: 5)
!338 = !DILocation(line: 196, column: 10, scope: !337)
!339 = !DILocation(line: 196, column: 17, scope: !340)
!340 = distinct !DILexicalBlock(scope: !337, file: !2, line: 196, column: 5)
!341 = !DILocation(line: 196, column: 21, scope: !340)
!342 = !DILocation(line: 196, column: 19, scope: !340)
!343 = !DILocation(line: 196, column: 5, scope: !337)
!344 = !DILocation(line: 198, column: 13, scope: !345)
!345 = distinct !DILexicalBlock(scope: !346, file: !2, line: 198, column: 6)
!346 = distinct !DILexicalBlock(scope: !340, file: !2, line: 197, column: 5)
!347 = !DILocation(line: 198, column: 10, scope: !345)
!348 = !DILocation(line: 198, column: 19, scope: !345)
!349 = !DILocation(line: 198, column: 17, scope: !345)
!350 = !DILocation(line: 198, column: 26, scope: !345)
!351 = !DILocation(line: 200, column: 17, scope: !346)
!352 = !DILocation(line: 200, column: 22, scope: !346)
!353 = !DILocation(line: 200, column: 2, scope: !346)
!354 = !DILocation(line: 201, column: 5, scope: !346)
!355 = !DILocation(line: 196, column: 30, scope: !340)
!356 = !DILocation(line: 196, column: 5, scope: !340)
!357 = distinct !{!357, !343, !358, !150}
!358 = !DILocation(line: 201, column: 5, scope: !337)
!359 = !DILocation(line: 203, column: 5, scope: !325)
!360 = !DILocation(line: 204, column: 1, scope: !325)
!361 = distinct !DISubprogram(name: "recSearch", scope: !2, file: !2, line: 208, type: !362, scopeLine: 215, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!362 = !DISubroutineType(types: !363)
!363 = !{null, !53, !53}
!364 = !DILocalVariable(name: "searchDepth", arg: 1, scope: !361, file: !2, line: 208, type: !53)
!365 = !DILocation(line: 208, column: 21, scope: !361)
!366 = !DILocalVariable(name: "usedMask", arg: 2, scope: !361, file: !2, line: 208, type: !53)
!367 = !DILocation(line: 208, column: 38, scope: !361)
!368 = !DILocalVariable(name: "currOp", scope: !361, file: !2, line: 216, type: !53)
!369 = !DILocation(line: 216, column: 9, scope: !361)
!370 = !DILocalVariable(name: "newMask", scope: !361, file: !2, line: 217, type: !53)
!371 = !DILocation(line: 217, column: 9, scope: !361)
!372 = !DILocalVariable(name: "operand1", scope: !361, file: !2, line: 218, type: !53)
!373 = !DILocation(line: 218, column: 9, scope: !361)
!374 = !DILocalVariable(name: "operand2", scope: !361, file: !2, line: 219, type: !53)
!375 = !DILocation(line: 219, column: 9, scope: !361)
!376 = !DILocation(line: 221, column: 9, scope: !377)
!377 = distinct !DILexicalBlock(scope: !361, file: !2, line: 221, column: 9)
!378 = !DILocation(line: 221, column: 22, scope: !377)
!379 = !DILocation(line: 223, column: 12, scope: !361)
!380 = !DILocation(line: 225, column: 9, scope: !381)
!381 = distinct !DILexicalBlock(scope: !361, file: !2, line: 225, column: 9)
!382 = !DILocation(line: 225, column: 24, scope: !381)
!383 = !DILocation(line: 225, column: 21, scope: !381)
!384 = !DILocation(line: 228, column: 11, scope: !385)
!385 = distinct !DILexicalBlock(scope: !386, file: !2, line: 228, column: 6)
!386 = distinct !DILexicalBlock(scope: !381, file: !2, line: 226, column: 5)
!387 = !DILocation(line: 228, column: 20, scope: !385)
!388 = !DILocation(line: 228, column: 33, scope: !385)
!389 = !DILocation(line: 228, column: 31, scope: !385)
!390 = !DILocation(line: 228, column: 45, scope: !385)
!391 = !DILocation(line: 228, column: 52, scope: !385)
!392 = !DILocation(line: 228, column: 50, scope: !385)
!393 = !DILocation(line: 228, column: 6, scope: !385)
!394 = !DILocation(line: 229, column: 12, scope: !385)
!395 = !DILocation(line: 229, column: 19, scope: !385)
!396 = !DILocation(line: 229, column: 17, scope: !385)
!397 = !DILocation(line: 229, column: 7, scope: !385)
!398 = !DILocation(line: 229, column: 5, scope: !385)
!399 = !DILocation(line: 232, column: 13, scope: !400)
!400 = distinct !DILexicalBlock(scope: !385, file: !2, line: 230, column: 2)
!401 = !DILocation(line: 232, column: 22, scope: !400)
!402 = !DILocation(line: 232, column: 35, scope: !400)
!403 = !DILocation(line: 232, column: 33, scope: !400)
!404 = !DILocation(line: 232, column: 47, scope: !400)
!405 = !DILocation(line: 232, column: 11, scope: !400)
!406 = !DILocation(line: 233, column: 18, scope: !400)
!407 = !DILocation(line: 233, column: 16, scope: !400)
!408 = !DILocation(line: 234, column: 20, scope: !400)
!409 = !DILocation(line: 234, column: 30, scope: !400)
!410 = !DILocation(line: 234, column: 40, scope: !400)
!411 = !DILocation(line: 234, column: 6, scope: !400)
!412 = !DILocation(line: 236, column: 10, scope: !413)
!413 = distinct !DILexicalBlock(scope: !400, file: !2, line: 236, column: 10)
!414 = !DILocation(line: 236, column: 18, scope: !413)
!415 = !DILocation(line: 236, column: 15, scope: !413)
!416 = !DILocation(line: 238, column: 18, scope: !417)
!417 = distinct !DILexicalBlock(scope: !413, file: !2, line: 237, column: 6)
!418 = !DILocation(line: 238, column: 28, scope: !417)
!419 = !DILocation(line: 238, column: 3, scope: !417)
!420 = !DILocation(line: 239, column: 14, scope: !417)
!421 = !DILocation(line: 240, column: 6, scope: !417)
!422 = !DILocation(line: 241, column: 2, scope: !400)
!423 = !DILocation(line: 242, column: 5, scope: !386)
!424 = !DILocalVariable(name: "working1", scope: !425, file: !2, line: 246, type: !53)
!425 = distinct !DILexicalBlock(scope: !381, file: !2, line: 245, column: 5)
!426 = !DILocation(line: 246, column: 6, scope: !425)
!427 = !DILocalVariable(name: "working2", scope: !425, file: !2, line: 246, type: !53)
!428 = !DILocation(line: 246, column: 16, scope: !425)
!429 = !DILocalVariable(name: "temp", scope: !425, file: !2, line: 248, type: !53)
!430 = !DILocation(line: 248, column: 6, scope: !425)
!431 = !DILocation(line: 251, column: 14, scope: !432)
!432 = distinct !DILexicalBlock(scope: !425, file: !2, line: 251, column: 2)
!433 = !DILocation(line: 251, column: 7, scope: !432)
!434 = !DILocation(line: 251, column: 21, scope: !435)
!435 = distinct !DILexicalBlock(scope: !432, file: !2, line: 251, column: 2)
!436 = !DILocation(line: 251, column: 28, scope: !435)
!437 = !DILocation(line: 251, column: 2, scope: !432)
!438 = !DILocation(line: 253, column: 20, scope: !439)
!439 = distinct !DILexicalBlock(scope: !440, file: !2, line: 253, column: 6)
!440 = distinct !DILexicalBlock(scope: !435, file: !2, line: 252, column: 2)
!441 = !DILocation(line: 253, column: 11, scope: !439)
!442 = !DILocation(line: 253, column: 25, scope: !443)
!443 = distinct !DILexicalBlock(scope: !439, file: !2, line: 253, column: 6)
!444 = !DILocation(line: 253, column: 36, scope: !443)
!445 = !DILocation(line: 253, column: 49, scope: !443)
!446 = !DILocation(line: 253, column: 47, scope: !443)
!447 = !DILocation(line: 253, column: 34, scope: !443)
!448 = !DILocation(line: 253, column: 6, scope: !439)
!449 = !DILocation(line: 257, column: 14, scope: !450)
!450 = distinct !DILexicalBlock(scope: !451, file: !2, line: 257, column: 7)
!451 = distinct !DILexicalBlock(scope: !443, file: !2, line: 255, column: 6)
!452 = !DILocation(line: 257, column: 11, scope: !450)
!453 = !DILocation(line: 257, column: 27, scope: !450)
!454 = !DILocation(line: 257, column: 25, scope: !450)
!455 = !DILocation(line: 257, column: 38, scope: !450)
!456 = !DILocation(line: 259, column: 17, scope: !457)
!457 = distinct !DILexicalBlock(scope: !451, file: !2, line: 259, column: 3)
!458 = !DILocation(line: 259, column: 8, scope: !457)
!459 = !DILocation(line: 259, column: 22, scope: !460)
!460 = distinct !DILexicalBlock(scope: !457, file: !2, line: 259, column: 3)
!461 = !DILocation(line: 259, column: 33, scope: !460)
!462 = !DILocation(line: 259, column: 31, scope: !460)
!463 = !DILocation(line: 259, column: 3, scope: !457)
!464 = !DILocation(line: 261, column: 18, scope: !465)
!465 = distinct !DILexicalBlock(scope: !466, file: !2, line: 261, column: 11)
!466 = distinct !DILexicalBlock(scope: !460, file: !2, line: 260, column: 3)
!467 = !DILocation(line: 261, column: 15, scope: !465)
!468 = !DILocation(line: 261, column: 31, scope: !465)
!469 = !DILocation(line: 261, column: 29, scope: !465)
!470 = !DILocation(line: 261, column: 42, scope: !465)
!471 = !DILocation(line: 263, column: 18, scope: !466)
!472 = !DILocation(line: 263, column: 27, scope: !466)
!473 = !DILocation(line: 263, column: 16, scope: !466)
!474 = !DILocation(line: 264, column: 18, scope: !466)
!475 = !DILocation(line: 264, column: 27, scope: !466)
!476 = !DILocation(line: 264, column: 16, scope: !466)
!477 = !DILocation(line: 267, column: 13, scope: !478)
!478 = distinct !DILexicalBlock(scope: !466, file: !2, line: 267, column: 11)
!479 = !DILocation(line: 267, column: 20, scope: !478)
!480 = !DILocation(line: 267, column: 27, scope: !478)
!481 = !DILocation(line: 267, column: 30, scope: !478)
!482 = !DILocation(line: 267, column: 37, scope: !478)
!483 = !DILocation(line: 267, column: 46, scope: !478)
!484 = !DILocation(line: 268, column: 13, scope: !478)
!485 = !DILocation(line: 268, column: 22, scope: !478)
!486 = !DILocation(line: 268, column: 27, scope: !478)
!487 = !DILocation(line: 268, column: 30, scope: !478)
!488 = !DILocation(line: 268, column: 39, scope: !478)
!489 = !DILocation(line: 268, column: 48, scope: !478)
!490 = !DILocation(line: 271, column: 11, scope: !491)
!491 = distinct !DILexicalBlock(scope: !466, file: !2, line: 271, column: 11)
!492 = !DILocation(line: 271, column: 20, scope: !491)
!493 = !DILocation(line: 271, column: 25, scope: !491)
!494 = !DILocation(line: 271, column: 28, scope: !491)
!495 = !DILocation(line: 271, column: 37, scope: !491)
!496 = !DILocation(line: 271, column: 44, scope: !491)
!497 = !DILocation(line: 274, column: 11, scope: !498)
!498 = distinct !DILexicalBlock(scope: !466, file: !2, line: 274, column: 11)
!499 = !DILocation(line: 274, column: 18, scope: !498)
!500 = !DILocation(line: 274, column: 25, scope: !498)
!501 = !DILocation(line: 275, column: 12, scope: !498)
!502 = !DILocation(line: 275, column: 23, scope: !498)
!503 = !DILocation(line: 275, column: 21, scope: !498)
!504 = !DILocation(line: 275, column: 36, scope: !498)
!505 = !DILocation(line: 279, column: 13, scope: !506)
!506 = distinct !DILexicalBlock(scope: !466, file: !2, line: 279, column: 11)
!507 = !DILocation(line: 279, column: 20, scope: !506)
!508 = !DILocation(line: 279, column: 27, scope: !506)
!509 = !DILocation(line: 279, column: 30, scope: !506)
!510 = !DILocation(line: 279, column: 37, scope: !506)
!511 = !DILocation(line: 279, column: 46, scope: !506)
!512 = !DILocation(line: 280, column: 13, scope: !506)
!513 = !DILocation(line: 280, column: 24, scope: !506)
!514 = !DILocation(line: 280, column: 22, scope: !506)
!515 = !DILocation(line: 282, column: 11, scope: !516)
!516 = distinct !DILexicalBlock(scope: !506, file: !2, line: 281, column: 7)
!517 = !DILocation(line: 282, column: 9, scope: !516)
!518 = !DILocation(line: 283, column: 15, scope: !516)
!519 = !DILocation(line: 283, column: 13, scope: !516)
!520 = !DILocation(line: 284, column: 15, scope: !516)
!521 = !DILocation(line: 284, column: 13, scope: !516)
!522 = !DILocation(line: 285, column: 7, scope: !516)
!523 = !DILocation(line: 288, column: 17, scope: !466)
!524 = !DILocation(line: 289, column: 16, scope: !466)
!525 = !DILocation(line: 289, column: 13, scope: !466)
!526 = !DILocation(line: 288, column: 26, scope: !466)
!527 = !DILocation(line: 290, column: 16, scope: !466)
!528 = !DILocation(line: 290, column: 13, scope: !466)
!529 = !DILocation(line: 289, column: 27, scope: !466)
!530 = !DILocation(line: 288, column: 15, scope: !466)
!531 = !DILocation(line: 294, column: 4, scope: !466)
!532 = !DILocation(line: 293, column: 7, scope: !466)
!533 = !DILocation(line: 293, column: 16, scope: !466)
!534 = !DILocation(line: 293, column: 29, scope: !466)
!535 = !DILocation(line: 293, column: 38, scope: !466)
!536 = !DILocation(line: 296, column: 4, scope: !466)
!537 = !DILocation(line: 295, column: 7, scope: !466)
!538 = !DILocation(line: 295, column: 16, scope: !466)
!539 = !DILocation(line: 295, column: 29, scope: !466)
!540 = !DILocation(line: 295, column: 38, scope: !466)
!541 = !DILocation(line: 297, column: 41, scope: !466)
!542 = !DILocation(line: 297, column: 7, scope: !466)
!543 = !DILocation(line: 297, column: 16, scope: !466)
!544 = !DILocation(line: 297, column: 29, scope: !466)
!545 = !DILocation(line: 297, column: 39, scope: !466)
!546 = !DILocation(line: 300, column: 16, scope: !466)
!547 = !DILocation(line: 300, column: 25, scope: !466)
!548 = !DILocation(line: 300, column: 4, scope: !466)
!549 = !DILocation(line: 299, column: 7, scope: !466)
!550 = !DILocation(line: 299, column: 16, scope: !466)
!551 = !DILocation(line: 299, column: 29, scope: !466)
!552 = !DILocation(line: 299, column: 27, scope: !466)
!553 = !DILocation(line: 299, column: 42, scope: !466)
!554 = !DILocation(line: 303, column: 18, scope: !466)
!555 = !DILocation(line: 303, column: 30, scope: !466)
!556 = !DILocation(line: 303, column: 35, scope: !466)
!557 = !DILocation(line: 303, column: 7, scope: !466)
!558 = !DILocation(line: 304, column: 3, scope: !466)
!559 = !DILocation(line: 259, column: 51, scope: !460)
!560 = !DILocation(line: 259, column: 3, scope: !460)
!561 = distinct !{!561, !463, !562, !150}
!562 = !DILocation(line: 304, column: 3, scope: !457)
!563 = !DILocation(line: 305, column: 6, scope: !451)
!564 = !DILocation(line: 254, column: 11, scope: !443)
!565 = !DILocation(line: 253, column: 6, scope: !443)
!566 = distinct !{!566, !448, !567, !150}
!567 = !DILocation(line: 305, column: 6, scope: !439)
!568 = !DILocation(line: 306, column: 2, scope: !440)
!569 = !DILocation(line: 251, column: 42, scope: !435)
!570 = !DILocation(line: 251, column: 2, scope: !435)
!571 = distinct !{!571, !437, !572, !150}
!572 = !DILocation(line: 306, column: 2, scope: !432)
!573 = !DILocation(line: 308, column: 1, scope: !361)
!574 = distinct !DISubprogram(name: "doSearch", scope: !2, file: !2, line: 310, type: !575, scopeLine: 315, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!575 = !DISubroutineType(types: !576)
!576 = !{null}
!577 = !DILocalVariable(name: "i", scope: !574, file: !2, line: 316, type: !53)
!578 = !DILocation(line: 316, column: 9, scope: !574)
!579 = !DILocation(line: 318, column: 12, scope: !580)
!580 = distinct !DILexicalBlock(scope: !574, file: !2, line: 318, column: 5)
!581 = !DILocation(line: 318, column: 10, scope: !580)
!582 = !DILocation(line: 318, column: 17, scope: !583)
!583 = distinct !DILexicalBlock(scope: !580, file: !2, line: 318, column: 5)
!584 = !DILocation(line: 318, column: 21, scope: !583)
!585 = !DILocation(line: 318, column: 19, scope: !583)
!586 = !DILocation(line: 318, column: 5, scope: !580)
!587 = !DILocation(line: 319, column: 11, scope: !588)
!588 = distinct !DILexicalBlock(scope: !583, file: !2, line: 319, column: 6)
!589 = !DILocation(line: 319, column: 20, scope: !588)
!590 = !DILocation(line: 319, column: 25, scope: !588)
!591 = !DILocation(line: 319, column: 23, scope: !588)
!592 = !DILocation(line: 319, column: 6, scope: !588)
!593 = !DILocation(line: 319, column: 39, scope: !588)
!594 = !DILocation(line: 319, column: 46, scope: !588)
!595 = !DILocation(line: 319, column: 44, scope: !588)
!596 = !DILocation(line: 319, column: 34, scope: !588)
!597 = !DILocation(line: 319, column: 32, scope: !588)
!598 = !DILocation(line: 321, column: 13, scope: !599)
!599 = distinct !DILexicalBlock(scope: !588, file: !2, line: 320, column: 2)
!600 = !DILocation(line: 321, column: 22, scope: !599)
!601 = !DILocation(line: 321, column: 11, scope: !599)
!602 = !DILocation(line: 322, column: 2, scope: !599)
!603 = !DILocation(line: 319, column: 51, scope: !588)
!604 = !DILocation(line: 318, column: 34, scope: !583)
!605 = !DILocation(line: 318, column: 5, scope: !583)
!606 = distinct !{!606, !586, !607, !150}
!607 = !DILocation(line: 322, column: 2, scope: !580)
!608 = !DILocation(line: 324, column: 9, scope: !609)
!609 = distinct !DILexicalBlock(scope: !574, file: !2, line: 324, column: 9)
!610 = !DILocation(line: 324, column: 17, scope: !609)
!611 = !DILocation(line: 324, column: 14, scope: !609)
!612 = !DILocation(line: 326, column: 9, scope: !613)
!613 = distinct !DILexicalBlock(scope: !609, file: !2, line: 325, column: 5)
!614 = !DILocation(line: 327, column: 2, scope: !613)
!615 = !DILocation(line: 330, column: 15, scope: !616)
!616 = distinct !DILexicalBlock(scope: !574, file: !2, line: 330, column: 5)
!617 = !DILocation(line: 330, column: 10, scope: !616)
!618 = !DILocation(line: 330, column: 20, scope: !619)
!619 = distinct !DILexicalBlock(scope: !616, file: !2, line: 330, column: 5)
!620 = !DILocation(line: 330, column: 27, scope: !619)
!621 = !DILocation(line: 330, column: 25, scope: !619)
!622 = !DILocation(line: 330, column: 5, scope: !616)
!623 = !DILocation(line: 332, column: 2, scope: !624)
!624 = distinct !DILexicalBlock(scope: !619, file: !2, line: 331, column: 5)
!625 = !DILocation(line: 334, column: 6, scope: !626)
!626 = distinct !DILexicalBlock(scope: !624, file: !2, line: 334, column: 6)
!627 = !DILocation(line: 334, column: 19, scope: !626)
!628 = !DILocation(line: 335, column: 5, scope: !624)
!629 = !DILocation(line: 330, column: 43, scope: !619)
!630 = !DILocation(line: 330, column: 5, scope: !619)
!631 = distinct !{!631, !622, !632, !150}
!632 = !DILocation(line: 335, column: 5, scope: !616)
!633 = !DILocation(line: 338, column: 9, scope: !634)
!634 = distinct !DILexicalBlock(scope: !574, file: !2, line: 338, column: 9)
!635 = !DILocation(line: 338, column: 20, scope: !634)
!636 = !DILocation(line: 339, column: 17, scope: !634)
!637 = !DILocation(line: 339, column: 27, scope: !634)
!638 = !DILocation(line: 339, column: 2, scope: !634)
!639 = !DILocation(line: 340, column: 1, scope: !574)
!640 = distinct !DISubprogram(name: "getInput", scope: !2, file: !2, line: 342, type: !641, scopeLine: 343, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!641 = !DISubroutineType(types: !642)
!642 = !{!53}
!643 = !DILocalVariable(name: "nums", scope: !640, file: !2, line: 344, type: !644)
!644 = !DICompositeType(tag: DW_TAG_array_type, baseType: !53, size: 512, elements: !645)
!645 = !{!646}
!646 = !DISubrange(count: 16)
!647 = !DILocation(line: 344, column: 9, scope: !640)
!648 = !DILocalVariable(name: "i", scope: !640, file: !2, line: 345, type: !53)
!649 = !DILocation(line: 345, column: 9, scope: !640)
!650 = !DILocalVariable(name: "c", scope: !640, file: !2, line: 346, type: !53)
!651 = !DILocation(line: 346, column: 9, scope: !640)
!652 = !DILocation(line: 347, column: 5, scope: !640)
!653 = !DILocation(line: 347, column: 13, scope: !640)
!654 = !DILocation(line: 348, column: 5, scope: !640)
!655 = !DILocation(line: 348, column: 13, scope: !640)
!656 = !DILocation(line: 349, column: 5, scope: !640)
!657 = !DILocation(line: 349, column: 13, scope: !640)
!658 = !DILocation(line: 350, column: 5, scope: !640)
!659 = !DILocation(line: 350, column: 13, scope: !640)
!660 = !DILocation(line: 352, column: 5, scope: !640)
!661 = !DILocation(line: 352, column: 18, scope: !640)
!662 = !DILocation(line: 352, column: 16, scope: !640)
!663 = !DILocation(line: 352, column: 30, scope: !640)
!664 = !DILocation(line: 352, column: 38, scope: !640)
!665 = !DILocation(line: 352, column: 41, scope: !640)
!666 = !DILocation(line: 352, column: 43, scope: !640)
!667 = !DILocation(line: 0, scope: !640)
!668 = !DILocation(line: 354, column: 10, scope: !669)
!669 = distinct !DILexicalBlock(scope: !640, file: !2, line: 353, column: 5)
!670 = !DILocation(line: 354, column: 13, scope: !669)
!671 = !DILocation(line: 354, column: 2, scope: !669)
!672 = !DILocation(line: 355, column: 10, scope: !669)
!673 = !DILocation(line: 355, column: 29, scope: !669)
!674 = !DILocation(line: 355, column: 24, scope: !669)
!675 = !DILocation(line: 355, column: 2, scope: !669)
!676 = !DILocation(line: 356, column: 3, scope: !669)
!677 = distinct !{!677, !660, !678, !150}
!678 = !DILocation(line: 357, column: 5, scope: !640)
!679 = !DILocation(line: 359, column: 9, scope: !680)
!680 = distinct !DILexicalBlock(scope: !640, file: !2, line: 359, column: 9)
!681 = !DILocation(line: 359, column: 11, scope: !680)
!682 = !DILocation(line: 359, column: 20, scope: !680)
!683 = !DILocation(line: 359, column: 18, scope: !680)
!684 = !DILocation(line: 361, column: 18, scope: !640)
!685 = !DILocation(line: 361, column: 20, scope: !640)
!686 = !DILocation(line: 361, column: 16, scope: !640)
!687 = !DILocation(line: 362, column: 17, scope: !640)
!688 = !DILocation(line: 362, column: 12, scope: !640)
!689 = !DILocation(line: 362, column: 10, scope: !640)
!690 = !DILocation(line: 364, column: 33, scope: !640)
!691 = !DILocation(line: 364, column: 31, scope: !640)
!692 = !DILocation(line: 364, column: 16, scope: !640)
!693 = !DILocation(line: 364, column: 14, scope: !640)
!694 = !DILocation(line: 365, column: 29, scope: !640)
!695 = !DILocation(line: 365, column: 16, scope: !640)
!696 = !DILocation(line: 365, column: 14, scope: !640)
!697 = !DILocation(line: 366, column: 29, scope: !640)
!698 = !DILocation(line: 366, column: 16, scope: !640)
!699 = !DILocation(line: 366, column: 14, scope: !640)
!700 = !DILocation(line: 368, column: 19, scope: !640)
!701 = !DILocation(line: 368, column: 29, scope: !640)
!702 = !DILocation(line: 368, column: 35, scope: !640)
!703 = !DILocation(line: 368, column: 5, scope: !640)
!704 = !DILocation(line: 369, column: 19, scope: !640)
!705 = !DILocation(line: 369, column: 29, scope: !640)
!706 = !DILocation(line: 369, column: 5, scope: !640)
!707 = !DILocation(line: 370, column: 19, scope: !640)
!708 = !DILocation(line: 370, column: 29, scope: !640)
!709 = !DILocation(line: 370, column: 5, scope: !640)
!710 = !DILocation(line: 372, column: 13, scope: !640)
!711 = !DILocation(line: 372, column: 5, scope: !640)
!712 = distinct !DISubprogram(name: "search", scope: !2, file: !2, line: 375, type: !575, scopeLine: 376, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50)
!713 = !DILocation(line: 378, column: 16, scope: !712)
!714 = !DILocation(line: 379, column: 13, scope: !712)
!715 = !DILocation(line: 381, column: 5, scope: !712)
!716 = !DILocation(line: 382, column: 1, scope: !712)
!717 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 384, type: !718, scopeLine: 385, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !50, retainedNodes: !90)
!718 = !DISubroutineType(types: !719)
!719 = !{!53, !53, !720}
!720 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !721, size: 64)
!721 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!722 = !DILocalVariable(name: "argc", arg: 1, scope: !717, file: !2, line: 384, type: !53)
!723 = !DILocation(line: 384, column: 15, scope: !717)
!724 = !DILocalVariable(name: "argv", arg: 2, scope: !717, file: !2, line: 384, type: !720)
!725 = !DILocation(line: 384, column: 27, scope: !717)
!726 = !DILocation(line: 386, column: 9, scope: !727)
!727 = distinct !DILexicalBlock(scope: !717, file: !2, line: 386, column: 9)
!728 = !DILocation(line: 387, column: 2, scope: !727)
!729 = !DILocation(line: 388, column: 5, scope: !717)
