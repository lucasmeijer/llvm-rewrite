; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/richards_benchmark.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local void @createtask(i32 noundef %0, i32 noundef %1, ptr noundef %2, i32 noundef %3, ptr noundef %4, i64 noundef %5, i64 noundef %6) #0 !dbg !116 {
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca ptr, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca ptr, align 8
  store i32 %0, ptr %8, align 4
    #dbg_declare(ptr %8, !120, !DIExpression(), !121)
  store i32 %1, ptr %9, align 4
    #dbg_declare(ptr %9, !122, !DIExpression(), !123)
  store ptr %2, ptr %10, align 8
    #dbg_declare(ptr %10, !124, !DIExpression(), !125)
  store i32 %3, ptr %11, align 4
    #dbg_declare(ptr %11, !126, !DIExpression(), !127)
  store ptr %4, ptr %12, align 8
    #dbg_declare(ptr %12, !128, !DIExpression(), !129)
  store i64 %5, ptr %13, align 8
    #dbg_declare(ptr %13, !130, !DIExpression(), !131)
  store i64 %6, ptr %14, align 8
    #dbg_declare(ptr %14, !132, !DIExpression(), !133)
    #dbg_declare(ptr %15, !134, !DIExpression(), !135)
  %16 = call noalias ptr @malloc(i64 noundef 56) #3, !dbg !136
  store ptr %16, ptr %15, align 8, !dbg !135
  %17 = load ptr, ptr %15, align 8, !dbg !137
  %18 = load i32, ptr %8, align 4, !dbg !138
  %19 = sext i32 %18 to i64, !dbg !139
  %20 = getelementptr inbounds [11 x ptr], ptr @tasktab, i64 0, i64 %19, !dbg !139
  store ptr %17, ptr %20, align 8, !dbg !140
  %21 = load ptr, ptr @tasklist, align 8, !dbg !141
  %22 = load ptr, ptr %15, align 8, !dbg !142
  %23 = getelementptr inbounds nuw %struct.task, ptr %22, i32 0, i32 0, !dbg !143
  store ptr %21, ptr %23, align 8, !dbg !144
  %24 = load i32, ptr %8, align 4, !dbg !145
  %25 = load ptr, ptr %15, align 8, !dbg !146
  %26 = getelementptr inbounds nuw %struct.task, ptr %25, i32 0, i32 1, !dbg !147
  store i32 %24, ptr %26, align 8, !dbg !148
  %27 = load i32, ptr %9, align 4, !dbg !149
  %28 = load ptr, ptr %15, align 8, !dbg !150
  %29 = getelementptr inbounds nuw %struct.task, ptr %28, i32 0, i32 2, !dbg !151
  store i32 %27, ptr %29, align 4, !dbg !152
  %30 = load ptr, ptr %10, align 8, !dbg !153
  %31 = load ptr, ptr %15, align 8, !dbg !154
  %32 = getelementptr inbounds nuw %struct.task, ptr %31, i32 0, i32 3, !dbg !155
  store ptr %30, ptr %32, align 8, !dbg !156
  %33 = load i32, ptr %11, align 4, !dbg !157
  %34 = load ptr, ptr %15, align 8, !dbg !158
  %35 = getelementptr inbounds nuw %struct.task, ptr %34, i32 0, i32 4, !dbg !159
  store i32 %33, ptr %35, align 8, !dbg !160
  %36 = load ptr, ptr %12, align 8, !dbg !161
  %37 = load ptr, ptr %15, align 8, !dbg !162
  %38 = getelementptr inbounds nuw %struct.task, ptr %37, i32 0, i32 5, !dbg !163
  store ptr %36, ptr %38, align 8, !dbg !164
  %39 = load i64, ptr %13, align 8, !dbg !165
  %40 = load ptr, ptr %15, align 8, !dbg !166
  %41 = getelementptr inbounds nuw %struct.task, ptr %40, i32 0, i32 6, !dbg !167
  store i64 %39, ptr %41, align 8, !dbg !168
  %42 = load i64, ptr %14, align 8, !dbg !169
  %43 = load ptr, ptr %15, align 8, !dbg !170
  %44 = getelementptr inbounds nuw %struct.task, ptr %43, i32 0, i32 7, !dbg !171
  store i64 %42, ptr %44, align 8, !dbg !172
  %45 = load ptr, ptr %15, align 8, !dbg !173
  store ptr %45, ptr @tasklist, align 8, !dbg !174
  ret void, !dbg !175
}

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #1

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @pkt(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !176 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !179, !DIExpression(), !180)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !181, !DIExpression(), !182)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !183, !DIExpression(), !184)
    #dbg_declare(ptr %7, !185, !DIExpression(), !186)
    #dbg_declare(ptr %8, !187, !DIExpression(), !188)
  %9 = call noalias ptr @malloc(i64 noundef 24) #3, !dbg !189
  store ptr %9, ptr %8, align 8, !dbg !188
  store i32 0, ptr %7, align 4, !dbg !190
  br label %10, !dbg !192

10:                                               ; preds = %19, %3
  %11 = load i32, ptr %7, align 4, !dbg !193
  %12 = icmp sle i32 %11, 3, !dbg !195
  br i1 %12, label %13, label %22, !dbg !196

13:                                               ; preds = %10
  %14 = load ptr, ptr %8, align 8, !dbg !197
  %15 = getelementptr inbounds nuw %struct.packet, ptr %14, i32 0, i32 4, !dbg !198
  %16 = load i32, ptr %7, align 4, !dbg !199
  %17 = sext i32 %16 to i64, !dbg !197
  %18 = getelementptr inbounds [4 x i8], ptr %15, i64 0, i64 %17, !dbg !197
  store i8 0, ptr %18, align 1, !dbg !200
  br label %19, !dbg !197

19:                                               ; preds = %13
  %20 = load i32, ptr %7, align 4, !dbg !201
  %21 = add nsw i32 %20, 1, !dbg !201
  store i32 %21, ptr %7, align 4, !dbg !201
  br label %10, !dbg !202, !llvm.loop !203

22:                                               ; preds = %10
  %23 = load ptr, ptr %4, align 8, !dbg !206
  %24 = load ptr, ptr %8, align 8, !dbg !207
  %25 = getelementptr inbounds nuw %struct.packet, ptr %24, i32 0, i32 0, !dbg !208
  store ptr %23, ptr %25, align 8, !dbg !209
  %26 = load i32, ptr %5, align 4, !dbg !210
  %27 = load ptr, ptr %8, align 8, !dbg !211
  %28 = getelementptr inbounds nuw %struct.packet, ptr %27, i32 0, i32 1, !dbg !212
  store i32 %26, ptr %28, align 8, !dbg !213
  %29 = load i32, ptr %6, align 4, !dbg !214
  %30 = load ptr, ptr %8, align 8, !dbg !215
  %31 = getelementptr inbounds nuw %struct.packet, ptr %30, i32 0, i32 2, !dbg !216
  store i32 %29, ptr %31, align 4, !dbg !217
  %32 = load ptr, ptr %8, align 8, !dbg !218
  %33 = getelementptr inbounds nuw %struct.packet, ptr %32, i32 0, i32 3, !dbg !219
  store i32 0, ptr %33, align 8, !dbg !220
  %34 = load ptr, ptr %8, align 8, !dbg !221
  ret ptr %34, !dbg !222
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @trace(i8 noundef signext %0) #0 !dbg !223 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1
    #dbg_declare(ptr %2, !226, !DIExpression(), !227)
  %3 = load i32, ptr @layout, align 4, !dbg !228
  %4 = add nsw i32 %3, -1, !dbg !228
  store i32 %4, ptr @layout, align 4, !dbg !228
  %5 = icmp sle i32 %4, 0, !dbg !230
  br i1 %5, label %6, label %8, !dbg !230

6:                                                ; preds = %1
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !231
  store i32 50, ptr @layout, align 4, !dbg !233
  br label %8, !dbg !234

8:                                                ; preds = %6, %1
  %9 = load i8, ptr %2, align 1, !dbg !235
  %10 = sext i8 %9 to i32, !dbg !235
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %10), !dbg !236
  ret void, !dbg !237
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define dso_local void @schedule() #0 !dbg !238 {
  %1 = alloca ptr, align 8
  %2 = alloca ptr, align 8
  br label %3, !dbg !241

3:                                                ; preds = %62, %0
  %4 = load ptr, ptr @tcb, align 8, !dbg !242
  %5 = icmp ne ptr %4, null, !dbg !243
  br i1 %5, label %6, label %63, !dbg !241

6:                                                ; preds = %3
    #dbg_declare(ptr %1, !244, !DIExpression(), !246)
    #dbg_declare(ptr %2, !247, !DIExpression(), !248)
  store ptr null, ptr %1, align 8, !dbg !249
  %7 = load ptr, ptr @tcb, align 8, !dbg !250
  %8 = getelementptr inbounds nuw %struct.task, ptr %7, i32 0, i32 4, !dbg !251
  %9 = load i32, ptr %8, align 8, !dbg !251
  switch i32 %9, label %61 [
    i32 3, label %10
    i32 0, label %27
    i32 1, label %27
    i32 2, label %57
    i32 4, label %57
    i32 5, label %57
    i32 6, label %57
    i32 7, label %57
  ], !dbg !252

10:                                               ; preds = %6
  %11 = load ptr, ptr @tcb, align 8, !dbg !253
  %12 = getelementptr inbounds nuw %struct.task, ptr %11, i32 0, i32 3, !dbg !255
  %13 = load ptr, ptr %12, align 8, !dbg !255
  store ptr %13, ptr %1, align 8, !dbg !256
  %14 = load ptr, ptr %1, align 8, !dbg !257
  %15 = getelementptr inbounds nuw %struct.packet, ptr %14, i32 0, i32 0, !dbg !258
  %16 = load ptr, ptr %15, align 8, !dbg !258
  %17 = load ptr, ptr @tcb, align 8, !dbg !259
  %18 = getelementptr inbounds nuw %struct.task, ptr %17, i32 0, i32 3, !dbg !260
  store ptr %16, ptr %18, align 8, !dbg !261
  %19 = load ptr, ptr @tcb, align 8, !dbg !262
  %20 = getelementptr inbounds nuw %struct.task, ptr %19, i32 0, i32 3, !dbg !263
  %21 = load ptr, ptr %20, align 8, !dbg !263
  %22 = icmp eq ptr %21, null, !dbg !264
  %23 = zext i1 %22 to i64, !dbg !262
  %24 = select i1 %22, i32 0, i32 1, !dbg !262
  %25 = load ptr, ptr @tcb, align 8, !dbg !265
  %26 = getelementptr inbounds nuw %struct.task, ptr %25, i32 0, i32 4, !dbg !266
  store i32 %24, ptr %26, align 8, !dbg !267
  br label %27, !dbg !265

27:                                               ; preds = %6, %6, %10
  %28 = load ptr, ptr @tcb, align 8, !dbg !268
  %29 = getelementptr inbounds nuw %struct.task, ptr %28, i32 0, i32 1, !dbg !269
  %30 = load i32, ptr %29, align 8, !dbg !269
  %31 = sext i32 %30 to i64, !dbg !268
  store i64 %31, ptr @taskid, align 8, !dbg !270
  %32 = load ptr, ptr @tcb, align 8, !dbg !271
  %33 = getelementptr inbounds nuw %struct.task, ptr %32, i32 0, i32 6, !dbg !272
  %34 = load i64, ptr %33, align 8, !dbg !272
  store i64 %34, ptr @v1, align 8, !dbg !273
  %35 = load ptr, ptr @tcb, align 8, !dbg !274
  %36 = getelementptr inbounds nuw %struct.task, ptr %35, i32 0, i32 7, !dbg !275
  %37 = load i64, ptr %36, align 8, !dbg !275
  store i64 %37, ptr @v2, align 8, !dbg !276
  %38 = load i32, ptr @tracing, align 4, !dbg !277
  %39 = icmp eq i32 %38, 1, !dbg !279
  br i1 %39, label %40, label %44, !dbg !279

40:                                               ; preds = %27
  %41 = load i64, ptr @taskid, align 8, !dbg !280
  %42 = add nsw i64 %41, 48, !dbg !281
  %43 = trunc i64 %42 to i8, !dbg !280
  call void @trace(i8 noundef signext %43), !dbg !282
  br label %44, !dbg !282

44:                                               ; preds = %40, %27
  %45 = load ptr, ptr @tcb, align 8, !dbg !283
  %46 = getelementptr inbounds nuw %struct.task, ptr %45, i32 0, i32 5, !dbg !284
  %47 = load ptr, ptr %46, align 8, !dbg !284
  %48 = load ptr, ptr %1, align 8, !dbg !285
  %49 = call ptr %47(ptr noundef %48), !dbg !286
  store ptr %49, ptr %2, align 8, !dbg !287
  %50 = load i64, ptr @v1, align 8, !dbg !288
  %51 = load ptr, ptr @tcb, align 8, !dbg !289
  %52 = getelementptr inbounds nuw %struct.task, ptr %51, i32 0, i32 6, !dbg !290
  store i64 %50, ptr %52, align 8, !dbg !291
  %53 = load i64, ptr @v2, align 8, !dbg !292
  %54 = load ptr, ptr @tcb, align 8, !dbg !293
  %55 = getelementptr inbounds nuw %struct.task, ptr %54, i32 0, i32 7, !dbg !294
  store i64 %53, ptr %55, align 8, !dbg !295
  %56 = load ptr, ptr %2, align 8, !dbg !296
  store ptr %56, ptr @tcb, align 8, !dbg !297
  br label %62, !dbg !298

57:                                               ; preds = %6, %6, %6, %6, %6
  %58 = load ptr, ptr @tcb, align 8, !dbg !299
  %59 = getelementptr inbounds nuw %struct.task, ptr %58, i32 0, i32 0, !dbg !300
  %60 = load ptr, ptr %59, align 8, !dbg !300
  store ptr %60, ptr @tcb, align 8, !dbg !301
  br label %62, !dbg !302

61:                                               ; preds = %6
  br label %63, !dbg !303

62:                                               ; preds = %57, %44
  br label %3, !dbg !241, !llvm.loop !304

63:                                               ; preds = %61, %3
  ret void, !dbg !306
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @Wait() #0 !dbg !307 {
  %1 = load ptr, ptr @tcb, align 8, !dbg !310
  %2 = getelementptr inbounds nuw %struct.task, ptr %1, i32 0, i32 4, !dbg !311
  %3 = load i32, ptr %2, align 8, !dbg !312
  %4 = or i32 %3, 2, !dbg !312
  store i32 %4, ptr %2, align 8, !dbg !312
  %5 = load ptr, ptr @tcb, align 8, !dbg !313
  ret ptr %5, !dbg !314
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @holdself() #0 !dbg !315 {
  %1 = load i32, ptr @holdcount, align 4, !dbg !316
  %2 = add nsw i32 %1, 1, !dbg !316
  store i32 %2, ptr @holdcount, align 4, !dbg !316
  %3 = load ptr, ptr @tcb, align 8, !dbg !317
  %4 = getelementptr inbounds nuw %struct.task, ptr %3, i32 0, i32 4, !dbg !318
  %5 = load i32, ptr %4, align 8, !dbg !319
  %6 = or i32 %5, 4, !dbg !319
  store i32 %6, ptr %4, align 8, !dbg !319
  %7 = load ptr, ptr @tcb, align 8, !dbg !320
  %8 = getelementptr inbounds nuw %struct.task, ptr %7, i32 0, i32 0, !dbg !321
  %9 = load ptr, ptr %8, align 8, !dbg !321
  ret ptr %9, !dbg !322
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @findtcb(i32 noundef %0) #0 !dbg !323 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !326, !DIExpression(), !327)
    #dbg_declare(ptr %3, !328, !DIExpression(), !329)
  store ptr null, ptr %3, align 8, !dbg !329
  %4 = load i32, ptr %2, align 4, !dbg !330
  %5 = icmp sle i32 1, %4, !dbg !332
  br i1 %5, label %6, label %15, !dbg !333

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !334
  %8 = sext i32 %7 to i64, !dbg !334
  %9 = icmp sle i64 %8, 10, !dbg !335
  br i1 %9, label %10, label %15, !dbg !333

10:                                               ; preds = %6
  %11 = load i32, ptr %2, align 4, !dbg !336
  %12 = sext i32 %11 to i64, !dbg !337
  %13 = getelementptr inbounds [11 x ptr], ptr @tasktab, i64 0, i64 %12, !dbg !337
  %14 = load ptr, ptr %13, align 8, !dbg !337
  store ptr %14, ptr %3, align 8, !dbg !338
  br label %15, !dbg !339

15:                                               ; preds = %10, %6, %1
  %16 = load ptr, ptr %3, align 8, !dbg !340
  %17 = icmp eq ptr %16, null, !dbg !342
  br i1 %17, label %18, label %21, !dbg !342

18:                                               ; preds = %15
  %19 = load i32, ptr %2, align 4, !dbg !343
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %19), !dbg !344
  br label %21, !dbg !344

21:                                               ; preds = %18, %15
  %22 = load ptr, ptr %3, align 8, !dbg !345
  ret ptr %22, !dbg !346
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @release(i32 noundef %0) #0 !dbg !347 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !348, !DIExpression(), !349)
    #dbg_declare(ptr %4, !350, !DIExpression(), !351)
  %5 = load i32, ptr %3, align 4, !dbg !352
  %6 = call ptr @findtcb(i32 noundef %5), !dbg !353
  store ptr %6, ptr %4, align 8, !dbg !354
  %7 = load ptr, ptr %4, align 8, !dbg !355
  %8 = icmp eq ptr %7, null, !dbg !357
  br i1 %8, label %9, label %10, !dbg !357

9:                                                ; preds = %1
  store ptr null, ptr %2, align 8, !dbg !358
  br label %26, !dbg !358

10:                                               ; preds = %1
  %11 = load ptr, ptr %4, align 8, !dbg !359
  %12 = getelementptr inbounds nuw %struct.task, ptr %11, i32 0, i32 4, !dbg !360
  %13 = load i32, ptr %12, align 8, !dbg !361
  %14 = and i32 %13, 65531, !dbg !361
  store i32 %14, ptr %12, align 8, !dbg !361
  %15 = load ptr, ptr %4, align 8, !dbg !362
  %16 = getelementptr inbounds nuw %struct.task, ptr %15, i32 0, i32 2, !dbg !364
  %17 = load i32, ptr %16, align 4, !dbg !364
  %18 = load ptr, ptr @tcb, align 8, !dbg !365
  %19 = getelementptr inbounds nuw %struct.task, ptr %18, i32 0, i32 2, !dbg !366
  %20 = load i32, ptr %19, align 4, !dbg !366
  %21 = icmp sgt i32 %17, %20, !dbg !367
  br i1 %21, label %22, label %24, !dbg !367

22:                                               ; preds = %10
  %23 = load ptr, ptr %4, align 8, !dbg !368
  store ptr %23, ptr %2, align 8, !dbg !369
  br label %26, !dbg !369

24:                                               ; preds = %10
  %25 = load ptr, ptr @tcb, align 8, !dbg !370
  store ptr %25, ptr %2, align 8, !dbg !371
  br label %26, !dbg !371

26:                                               ; preds = %24, %22, %9
  %27 = load ptr, ptr %2, align 8, !dbg !372
  ret ptr %27, !dbg !372
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @qpkt(ptr noundef %0) #0 !dbg !373 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !374, !DIExpression(), !375)
    #dbg_declare(ptr %4, !376, !DIExpression(), !377)
  %5 = load ptr, ptr %3, align 8, !dbg !378
  %6 = getelementptr inbounds nuw %struct.packet, ptr %5, i32 0, i32 1, !dbg !379
  %7 = load i32, ptr %6, align 8, !dbg !379
  %8 = call ptr @findtcb(i32 noundef %7), !dbg !380
  store ptr %8, ptr %4, align 8, !dbg !381
  %9 = load ptr, ptr %4, align 8, !dbg !382
  %10 = icmp eq ptr %9, null, !dbg !384
  br i1 %10, label %11, label %13, !dbg !384

11:                                               ; preds = %1
  %12 = load ptr, ptr %4, align 8, !dbg !385
  store ptr %12, ptr %2, align 8, !dbg !386
  br label %50, !dbg !386

13:                                               ; preds = %1
  %14 = load i32, ptr @qpktcount, align 4, !dbg !387
  %15 = add nsw i32 %14, 1, !dbg !387
  store i32 %15, ptr @qpktcount, align 4, !dbg !387
  %16 = load ptr, ptr %3, align 8, !dbg !388
  %17 = getelementptr inbounds nuw %struct.packet, ptr %16, i32 0, i32 0, !dbg !389
  store ptr null, ptr %17, align 8, !dbg !390
  %18 = load i64, ptr @taskid, align 8, !dbg !391
  %19 = trunc i64 %18 to i32, !dbg !391
  %20 = load ptr, ptr %3, align 8, !dbg !392
  %21 = getelementptr inbounds nuw %struct.packet, ptr %20, i32 0, i32 1, !dbg !393
  store i32 %19, ptr %21, align 8, !dbg !394
  %22 = load ptr, ptr %4, align 8, !dbg !395
  %23 = getelementptr inbounds nuw %struct.task, ptr %22, i32 0, i32 3, !dbg !397
  %24 = load ptr, ptr %23, align 8, !dbg !397
  %25 = icmp eq ptr %24, null, !dbg !398
  br i1 %25, label %26, label %44, !dbg !398

26:                                               ; preds = %13
  %27 = load ptr, ptr %3, align 8, !dbg !399
  %28 = load ptr, ptr %4, align 8, !dbg !401
  %29 = getelementptr inbounds nuw %struct.task, ptr %28, i32 0, i32 3, !dbg !402
  store ptr %27, ptr %29, align 8, !dbg !403
  %30 = load ptr, ptr %4, align 8, !dbg !404
  %31 = getelementptr inbounds nuw %struct.task, ptr %30, i32 0, i32 4, !dbg !405
  %32 = load i32, ptr %31, align 8, !dbg !406
  %33 = or i32 %32, 1, !dbg !406
  store i32 %33, ptr %31, align 8, !dbg !406
  %34 = load ptr, ptr %4, align 8, !dbg !407
  %35 = getelementptr inbounds nuw %struct.task, ptr %34, i32 0, i32 2, !dbg !409
  %36 = load i32, ptr %35, align 4, !dbg !409
  %37 = load ptr, ptr @tcb, align 8, !dbg !410
  %38 = getelementptr inbounds nuw %struct.task, ptr %37, i32 0, i32 2, !dbg !411
  %39 = load i32, ptr %38, align 4, !dbg !411
  %40 = icmp sgt i32 %36, %39, !dbg !412
  br i1 %40, label %41, label %43, !dbg !412

41:                                               ; preds = %26
  %42 = load ptr, ptr %4, align 8, !dbg !413
  store ptr %42, ptr %2, align 8, !dbg !414
  br label %50, !dbg !414

43:                                               ; preds = %26
  br label %48, !dbg !415

44:                                               ; preds = %13
  %45 = load ptr, ptr %3, align 8, !dbg !416
  %46 = load ptr, ptr %4, align 8, !dbg !418
  %47 = getelementptr inbounds nuw %struct.task, ptr %46, i32 0, i32 3, !dbg !419
  call void @append(ptr noundef %45, ptr noundef %47), !dbg !420
  br label %48

48:                                               ; preds = %44, %43
  %49 = load ptr, ptr @tcb, align 8, !dbg !421
  store ptr %49, ptr %2, align 8, !dbg !422
  br label %50, !dbg !422

50:                                               ; preds = %48, %41, %11
  %51 = load ptr, ptr %2, align 8, !dbg !423
  ret ptr %51, !dbg !423
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @append(ptr noundef %0, ptr noundef %1) #0 !dbg !424 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !427, !DIExpression(), !428)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !429, !DIExpression(), !430)
  %5 = load ptr, ptr %3, align 8, !dbg !431
  %6 = getelementptr inbounds nuw %struct.packet, ptr %5, i32 0, i32 0, !dbg !432
  store ptr null, ptr %6, align 8, !dbg !433
  br label %7, !dbg !434

7:                                                ; preds = %12, %2
  %8 = load ptr, ptr %4, align 8, !dbg !435
  %9 = getelementptr inbounds nuw %struct.packet, ptr %8, i32 0, i32 0, !dbg !436
  %10 = load ptr, ptr %9, align 8, !dbg !436
  %11 = icmp ne ptr %10, null, !dbg !434
  br i1 %11, label %12, label %16, !dbg !434

12:                                               ; preds = %7
  %13 = load ptr, ptr %4, align 8, !dbg !437
  %14 = getelementptr inbounds nuw %struct.packet, ptr %13, i32 0, i32 0, !dbg !438
  %15 = load ptr, ptr %14, align 8, !dbg !438
  store ptr %15, ptr %4, align 8, !dbg !439
  br label %7, !dbg !434, !llvm.loop !440

16:                                               ; preds = %7
  %17 = load ptr, ptr %3, align 8, !dbg !441
  %18 = load ptr, ptr %4, align 8, !dbg !442
  %19 = getelementptr inbounds nuw %struct.packet, ptr %18, i32 0, i32 0, !dbg !443
  store ptr %17, ptr %19, align 8, !dbg !444
  ret void, !dbg !445
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @idlefn(ptr noundef %0) #0 !dbg !446 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !447, !DIExpression(), !448)
  %4 = load i64, ptr @v2, align 8, !dbg !449
  %5 = add nsw i64 %4, -1, !dbg !449
  store i64 %5, ptr @v2, align 8, !dbg !449
  %6 = load i64, ptr @v2, align 8, !dbg !450
  %7 = icmp eq i64 %6, 0, !dbg !452
  br i1 %7, label %8, label %10, !dbg !452

8:                                                ; preds = %1
  %9 = call ptr @holdself(), !dbg !453
  store ptr %9, ptr %2, align 8, !dbg !454
  br label %25, !dbg !454

10:                                               ; preds = %1
  %11 = load i64, ptr @v1, align 8, !dbg !455
  %12 = and i64 %11, 1, !dbg !457
  %13 = icmp eq i64 %12, 0, !dbg !458
  br i1 %13, label %14, label %19, !dbg !458

14:                                               ; preds = %10
  %15 = load i64, ptr @v1, align 8, !dbg !459
  %16 = ashr i64 %15, 1, !dbg !461
  %17 = and i64 %16, 32767, !dbg !462
  store i64 %17, ptr @v1, align 8, !dbg !463
  %18 = call ptr @release(i32 noundef 5), !dbg !464
  store ptr %18, ptr %2, align 8, !dbg !465
  br label %25, !dbg !465

19:                                               ; preds = %10
  %20 = load i64, ptr @v1, align 8, !dbg !466
  %21 = ashr i64 %20, 1, !dbg !468
  %22 = and i64 %21, 32767, !dbg !469
  %23 = xor i64 %22, 53256, !dbg !470
  store i64 %23, ptr @v1, align 8, !dbg !471
  %24 = call ptr @release(i32 noundef 6), !dbg !472
  store ptr %24, ptr %2, align 8, !dbg !473
  br label %25, !dbg !473

25:                                               ; preds = %19, %14, %8
  %26 = load ptr, ptr %2, align 8, !dbg !474
  ret ptr %26, !dbg !474
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @workfn(ptr noundef %0) #0 !dbg !475 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !476, !DIExpression(), !477)
  %5 = load ptr, ptr %3, align 8, !dbg !478
  %6 = icmp eq ptr %5, null, !dbg !480
  br i1 %6, label %7, label %9, !dbg !480

7:                                                ; preds = %1
  %8 = call ptr @Wait(), !dbg !481
  store ptr %8, ptr %2, align 8, !dbg !482
  br label %42, !dbg !482

9:                                                ; preds = %1
    #dbg_declare(ptr %4, !483, !DIExpression(), !485)
  %10 = load i64, ptr @v1, align 8, !dbg !486
  %11 = sub nsw i64 7, %10, !dbg !487
  store i64 %11, ptr @v1, align 8, !dbg !488
  %12 = load i64, ptr @v1, align 8, !dbg !489
  %13 = trunc i64 %12 to i32, !dbg !489
  %14 = load ptr, ptr %3, align 8, !dbg !490
  %15 = getelementptr inbounds nuw %struct.packet, ptr %14, i32 0, i32 1, !dbg !491
  store i32 %13, ptr %15, align 8, !dbg !492
  %16 = load ptr, ptr %3, align 8, !dbg !493
  %17 = getelementptr inbounds nuw %struct.packet, ptr %16, i32 0, i32 3, !dbg !494
  store i32 0, ptr %17, align 8, !dbg !495
  store i32 0, ptr %4, align 4, !dbg !496
  br label %18, !dbg !498

18:                                               ; preds = %36, %9
  %19 = load i32, ptr %4, align 4, !dbg !499
  %20 = icmp sle i32 %19, 3, !dbg !501
  br i1 %20, label %21, label %39, !dbg !502

21:                                               ; preds = %18
  %22 = load i64, ptr @v2, align 8, !dbg !503
  %23 = add nsw i64 %22, 1, !dbg !503
  store i64 %23, ptr @v2, align 8, !dbg !503
  %24 = load i64, ptr @v2, align 8, !dbg !505
  %25 = icmp sgt i64 %24, 26, !dbg !507
  br i1 %25, label %26, label %27, !dbg !507

26:                                               ; preds = %21
  store i64 1, ptr @v2, align 8, !dbg !508
  br label %27, !dbg !509

27:                                               ; preds = %26, %21
  %28 = load i64, ptr @v2, align 8, !dbg !510
  %29 = getelementptr inbounds [28 x i8], ptr @alphabet, i64 0, i64 %28, !dbg !511
  %30 = load i8, ptr %29, align 1, !dbg !511
  %31 = load ptr, ptr %3, align 8, !dbg !512
  %32 = getelementptr inbounds nuw %struct.packet, ptr %31, i32 0, i32 4, !dbg !513
  %33 = load i32, ptr %4, align 4, !dbg !514
  %34 = sext i32 %33 to i64, !dbg !515
  %35 = getelementptr inbounds [4 x i8], ptr %32, i64 0, i64 %34, !dbg !515
  store i8 %30, ptr %35, align 1, !dbg !516
  br label %36, !dbg !517

36:                                               ; preds = %27
  %37 = load i32, ptr %4, align 4, !dbg !518
  %38 = add nsw i32 %37, 1, !dbg !518
  store i32 %38, ptr %4, align 4, !dbg !518
  br label %18, !dbg !519, !llvm.loop !520

39:                                               ; preds = %18
  %40 = load ptr, ptr %3, align 8, !dbg !522
  %41 = call ptr @qpkt(ptr noundef %40), !dbg !523
  store ptr %41, ptr %2, align 8, !dbg !524
  br label %42, !dbg !524

42:                                               ; preds = %39, %7
  %43 = load ptr, ptr %2, align 8, !dbg !525
  ret ptr %43, !dbg !525
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @handlerfn(ptr noundef %0) #0 !dbg !526 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !527, !DIExpression(), !528)
  %7 = load ptr, ptr %3, align 8, !dbg !529
  %8 = icmp ne ptr %7, null, !dbg !531
  br i1 %8, label %9, label %17, !dbg !531

9:                                                ; preds = %1
  %10 = load ptr, ptr %3, align 8, !dbg !532
  %11 = load ptr, ptr %3, align 8, !dbg !533
  %12 = getelementptr inbounds nuw %struct.packet, ptr %11, i32 0, i32 2, !dbg !534
  %13 = load i32, ptr %12, align 4, !dbg !534
  %14 = icmp eq i32 %13, 1001, !dbg !535
  %15 = zext i1 %14 to i64, !dbg !533
  %16 = select i1 %14, ptr @v1, ptr @v2, !dbg !533
  call void @append(ptr noundef %10, ptr noundef %16), !dbg !536
  br label %17, !dbg !536

17:                                               ; preds = %9, %1
  %18 = load i64, ptr @v1, align 8, !dbg !537
  %19 = icmp ne i64 %18, 0, !dbg !539
  br i1 %19, label %20, label %63, !dbg !539

20:                                               ; preds = %17
    #dbg_declare(ptr %4, !540, !DIExpression(), !542)
    #dbg_declare(ptr %5, !543, !DIExpression(), !544)
  %21 = load i64, ptr @v1, align 8, !dbg !545
  %22 = inttoptr i64 %21 to ptr, !dbg !546
  store ptr %22, ptr %5, align 8, !dbg !544
  %23 = load ptr, ptr %5, align 8, !dbg !547
  %24 = getelementptr inbounds nuw %struct.packet, ptr %23, i32 0, i32 3, !dbg !548
  %25 = load i32, ptr %24, align 8, !dbg !548
  store i32 %25, ptr %4, align 4, !dbg !549
  %26 = load i32, ptr %4, align 4, !dbg !550
  %27 = icmp sgt i32 %26, 3, !dbg !552
  br i1 %27, label %28, label %36, !dbg !552

28:                                               ; preds = %20
  %29 = load i64, ptr @v1, align 8, !dbg !553
  %30 = inttoptr i64 %29 to ptr, !dbg !555
  %31 = getelementptr inbounds nuw %struct.packet, ptr %30, i32 0, i32 0, !dbg !556
  %32 = load ptr, ptr %31, align 8, !dbg !556
  %33 = ptrtoint ptr %32 to i64, !dbg !557
  store i64 %33, ptr @v1, align 8, !dbg !558
  %34 = load ptr, ptr %5, align 8, !dbg !559
  %35 = call ptr @qpkt(ptr noundef %34), !dbg !560
  store ptr %35, ptr %2, align 8, !dbg !561
  br label %65, !dbg !561

36:                                               ; preds = %20
  %37 = load i64, ptr @v2, align 8, !dbg !562
  %38 = icmp ne i64 %37, 0, !dbg !564
  br i1 %38, label %39, label %62, !dbg !564

39:                                               ; preds = %36
    #dbg_declare(ptr %6, !565, !DIExpression(), !567)
  %40 = load i64, ptr @v2, align 8, !dbg !568
  %41 = inttoptr i64 %40 to ptr, !dbg !569
  store ptr %41, ptr %6, align 8, !dbg !570
  %42 = load i64, ptr @v2, align 8, !dbg !571
  %43 = inttoptr i64 %42 to ptr, !dbg !572
  %44 = getelementptr inbounds nuw %struct.packet, ptr %43, i32 0, i32 0, !dbg !573
  %45 = load ptr, ptr %44, align 8, !dbg !573
  %46 = ptrtoint ptr %45 to i64, !dbg !574
  store i64 %46, ptr @v2, align 8, !dbg !575
  %47 = load ptr, ptr %5, align 8, !dbg !576
  %48 = getelementptr inbounds nuw %struct.packet, ptr %47, i32 0, i32 4, !dbg !577
  %49 = load i32, ptr %4, align 4, !dbg !578
  %50 = sext i32 %49 to i64, !dbg !576
  %51 = getelementptr inbounds [4 x i8], ptr %48, i64 0, i64 %50, !dbg !576
  %52 = load i8, ptr %51, align 1, !dbg !576
  %53 = sext i8 %52 to i32, !dbg !576
  %54 = load ptr, ptr %6, align 8, !dbg !579
  %55 = getelementptr inbounds nuw %struct.packet, ptr %54, i32 0, i32 3, !dbg !580
  store i32 %53, ptr %55, align 8, !dbg !581
  %56 = load i32, ptr %4, align 4, !dbg !582
  %57 = add nsw i32 %56, 1, !dbg !583
  %58 = load ptr, ptr %5, align 8, !dbg !584
  %59 = getelementptr inbounds nuw %struct.packet, ptr %58, i32 0, i32 3, !dbg !585
  store i32 %57, ptr %59, align 8, !dbg !586
  %60 = load ptr, ptr %6, align 8, !dbg !587
  %61 = call ptr @qpkt(ptr noundef %60), !dbg !588
  store ptr %61, ptr %2, align 8, !dbg !589
  br label %65, !dbg !589

62:                                               ; preds = %36
  br label %63, !dbg !590

63:                                               ; preds = %62, %17
  %64 = call ptr @Wait(), !dbg !591
  store ptr %64, ptr %2, align 8, !dbg !592
  br label %65, !dbg !592

65:                                               ; preds = %63, %39, %28
  %66 = load ptr, ptr %2, align 8, !dbg !593
  ret ptr %66, !dbg !593
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @devfn(ptr noundef %0) #0 !dbg !594 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !595, !DIExpression(), !596)
  %4 = load ptr, ptr %3, align 8, !dbg !597
  %5 = icmp eq ptr %4, null, !dbg !599
  br i1 %5, label %6, label %16, !dbg !599

6:                                                ; preds = %1
  %7 = load i64, ptr @v1, align 8, !dbg !600
  %8 = icmp eq i64 %7, 0, !dbg !603
  br i1 %8, label %9, label %11, !dbg !603

9:                                                ; preds = %6
  %10 = call ptr @Wait(), !dbg !604
  store ptr %10, ptr %2, align 8, !dbg !605
  br label %28, !dbg !605

11:                                               ; preds = %6
  %12 = load i64, ptr @v1, align 8, !dbg !606
  %13 = inttoptr i64 %12 to ptr, !dbg !607
  store ptr %13, ptr %3, align 8, !dbg !608
  store i64 0, ptr @v1, align 8, !dbg !609
  %14 = load ptr, ptr %3, align 8, !dbg !610
  %15 = call ptr @qpkt(ptr noundef %14), !dbg !611
  store ptr %15, ptr %2, align 8, !dbg !612
  br label %28, !dbg !612

16:                                               ; preds = %1
  %17 = load ptr, ptr %3, align 8, !dbg !613
  %18 = ptrtoint ptr %17 to i64, !dbg !615
  store i64 %18, ptr @v1, align 8, !dbg !616
  %19 = load i32, ptr @tracing, align 4, !dbg !617
  %20 = icmp eq i32 %19, 1, !dbg !619
  br i1 %20, label %21, label %26, !dbg !619

21:                                               ; preds = %16
  %22 = load ptr, ptr %3, align 8, !dbg !620
  %23 = getelementptr inbounds nuw %struct.packet, ptr %22, i32 0, i32 3, !dbg !621
  %24 = load i32, ptr %23, align 8, !dbg !621
  %25 = trunc i32 %24 to i8, !dbg !620
  call void @trace(i8 noundef signext %25), !dbg !622
  br label %26, !dbg !622

26:                                               ; preds = %21, %16
  %27 = call ptr @holdself(), !dbg !623
  store ptr %27, ptr %2, align 8, !dbg !624
  br label %28, !dbg !624

28:                                               ; preds = %26, %11, %9
  %29 = load ptr, ptr %2, align 8, !dbg !625
  ret ptr %29, !dbg !625
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !626 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !629, !DIExpression(), !630)
  store ptr null, ptr %2, align 8, !dbg !630
    #dbg_declare(ptr %3, !631, !DIExpression(), !632)
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !633
  %5 = load ptr, ptr %2, align 8, !dbg !634
  call void @createtask(i32 noundef 1, i32 noundef 0, ptr noundef %5, i32 noundef 0, ptr noundef @idlefn, i64 noundef 1, i64 noundef 10000000), !dbg !635
  %6 = call ptr @pkt(ptr noundef null, i32 noundef 0, i32 noundef 1001), !dbg !636
  store ptr %6, ptr %2, align 8, !dbg !637
  %7 = load ptr, ptr %2, align 8, !dbg !638
  %8 = call ptr @pkt(ptr noundef %7, i32 noundef 0, i32 noundef 1001), !dbg !639
  store ptr %8, ptr %2, align 8, !dbg !640
  %9 = load ptr, ptr %2, align 8, !dbg !641
  call void @createtask(i32 noundef 2, i32 noundef 1000, ptr noundef %9, i32 noundef 3, ptr noundef @workfn, i64 noundef 3, i64 noundef 0), !dbg !642
  %10 = call ptr @pkt(ptr noundef null, i32 noundef 5, i32 noundef 1000), !dbg !643
  store ptr %10, ptr %2, align 8, !dbg !644
  %11 = load ptr, ptr %2, align 8, !dbg !645
  %12 = call ptr @pkt(ptr noundef %11, i32 noundef 5, i32 noundef 1000), !dbg !646
  store ptr %12, ptr %2, align 8, !dbg !647
  %13 = load ptr, ptr %2, align 8, !dbg !648
  %14 = call ptr @pkt(ptr noundef %13, i32 noundef 5, i32 noundef 1000), !dbg !649
  store ptr %14, ptr %2, align 8, !dbg !650
  %15 = load ptr, ptr %2, align 8, !dbg !651
  call void @createtask(i32 noundef 3, i32 noundef 2000, ptr noundef %15, i32 noundef 3, ptr noundef @handlerfn, i64 noundef 0, i64 noundef 0), !dbg !652
  %16 = call ptr @pkt(ptr noundef null, i32 noundef 6, i32 noundef 1000), !dbg !653
  store ptr %16, ptr %2, align 8, !dbg !654
  %17 = load ptr, ptr %2, align 8, !dbg !655
  %18 = call ptr @pkt(ptr noundef %17, i32 noundef 6, i32 noundef 1000), !dbg !656
  store ptr %18, ptr %2, align 8, !dbg !657
  %19 = load ptr, ptr %2, align 8, !dbg !658
  %20 = call ptr @pkt(ptr noundef %19, i32 noundef 6, i32 noundef 1000), !dbg !659
  store ptr %20, ptr %2, align 8, !dbg !660
  %21 = load ptr, ptr %2, align 8, !dbg !661
  call void @createtask(i32 noundef 4, i32 noundef 3000, ptr noundef %21, i32 noundef 3, ptr noundef @handlerfn, i64 noundef 0, i64 noundef 0), !dbg !662
  store ptr null, ptr %2, align 8, !dbg !663
  %22 = load ptr, ptr %2, align 8, !dbg !664
  call void @createtask(i32 noundef 5, i32 noundef 4000, ptr noundef %22, i32 noundef 2, ptr noundef @devfn, i64 noundef 0, i64 noundef 0), !dbg !665
  %23 = load ptr, ptr %2, align 8, !dbg !666
  call void @createtask(i32 noundef 6, i32 noundef 5000, ptr noundef %23, i32 noundef 2, ptr noundef @devfn, i64 noundef 0, i64 noundef 0), !dbg !667
  %24 = load ptr, ptr @tasklist, align 8, !dbg !668
  store ptr %24, ptr @tcb, align 8, !dbg !669
  store i32 0, ptr @holdcount, align 4, !dbg !670
  store i32 0, ptr @qpktcount, align 4, !dbg !671
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !672
  store i32 0, ptr @tracing, align 4, !dbg !673
  store i32 0, ptr @layout, align 4, !dbg !674
  call void @schedule(), !dbg !675
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.5), !dbg !676
  %27 = load i32, ptr @qpktcount, align 4, !dbg !677
  %28 = load i32, ptr @holdcount, align 4, !dbg !678
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %27, i32 noundef %28), !dbg !679
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.7), !dbg !680
  %31 = load i32, ptr @qpktcount, align 4, !dbg !681
  %32 = icmp eq i32 %31, 23263894, !dbg !683
  br i1 %32, label %33, label %38, !dbg !684

33:                                               ; preds = %0
  %34 = load i32, ptr @holdcount, align 4, !dbg !685
  %35 = icmp eq i32 %34, 9305557, !dbg !686
  br i1 %35, label %36, label %38, !dbg !684

36:                                               ; preds = %33
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str.8), !dbg !687
  store i32 0, ptr %3, align 4, !dbg !689
  br label %40, !dbg !690

38:                                               ; preds = %33, %0
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str.9), !dbg !691
  store i32 1, ptr %3, align 4, !dbg !693
  br label %40

40:                                               ; preds = %38, %36
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.10), !dbg !694
  %42 = load i32, ptr %3, align 4, !dbg !695
  ret i32 %42, !dbg !696
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!109, !110, !111, !112, !113, !114}
!llvm.ident = !{!115}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "alphabet", scope: !2, file: !3, line: 86, type: !106, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !33, splitDebugInlining: false, nameTableKind: None)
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
!114 = !{i32 7, !"frame-pointer", i32 2}
!115 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!116 = distinct !DISubprogram(name: "createtask", scope: !3, file: !3, line: 100, type: !117, scopeLine: 107, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!117 = !DISubroutineType(types: !118)
!118 = !{null, !10, !10, !13, !10, !27, !31, !31}
!119 = !{}
!120 = !DILocalVariable(name: "id", arg: 1, scope: !116, file: !3, line: 100, type: !10)
!121 = !DILocation(line: 100, column: 21, scope: !116)
!122 = !DILocalVariable(name: "pri", arg: 2, scope: !116, file: !3, line: 101, type: !10)
!123 = !DILocation(line: 101, column: 21, scope: !116)
!124 = !DILocalVariable(name: "wkq", arg: 3, scope: !116, file: !3, line: 102, type: !13)
!125 = !DILocation(line: 102, column: 32, scope: !116)
!126 = !DILocalVariable(name: "state", arg: 4, scope: !116, file: !3, line: 103, type: !10)
!127 = !DILocation(line: 103, column: 21, scope: !116)
!128 = !DILocalVariable(name: "fn", arg: 5, scope: !116, file: !3, line: 104, type: !27)
!129 = !DILocation(line: 104, column: 32, scope: !116)
!130 = !DILocalVariable(name: "v1", arg: 6, scope: !116, file: !3, line: 105, type: !31)
!131 = !DILocation(line: 105, column: 22, scope: !116)
!132 = !DILocalVariable(name: "v2", arg: 7, scope: !116, file: !3, line: 106, type: !31)
!133 = !DILocation(line: 106, column: 22, scope: !116)
!134 = !DILocalVariable(name: "t", scope: !116, file: !3, line: 108, type: !5)
!135 = !DILocation(line: 108, column: 18, scope: !116)
!136 = !DILocation(line: 108, column: 37, scope: !116)
!137 = !DILocation(line: 110, column: 19, scope: !116)
!138 = !DILocation(line: 110, column: 13, scope: !116)
!139 = !DILocation(line: 110, column: 5, scope: !116)
!140 = !DILocation(line: 110, column: 17, scope: !116)
!141 = !DILocation(line: 111, column: 19, scope: !116)
!142 = !DILocation(line: 111, column: 5, scope: !116)
!143 = !DILocation(line: 111, column: 8, scope: !116)
!144 = !DILocation(line: 111, column: 17, scope: !116)
!145 = !DILocation(line: 112, column: 19, scope: !116)
!146 = !DILocation(line: 112, column: 5, scope: !116)
!147 = !DILocation(line: 112, column: 8, scope: !116)
!148 = !DILocation(line: 112, column: 17, scope: !116)
!149 = !DILocation(line: 113, column: 19, scope: !116)
!150 = !DILocation(line: 113, column: 5, scope: !116)
!151 = !DILocation(line: 113, column: 8, scope: !116)
!152 = !DILocation(line: 113, column: 17, scope: !116)
!153 = !DILocation(line: 114, column: 19, scope: !116)
!154 = !DILocation(line: 114, column: 5, scope: !116)
!155 = !DILocation(line: 114, column: 8, scope: !116)
!156 = !DILocation(line: 114, column: 17, scope: !116)
!157 = !DILocation(line: 115, column: 19, scope: !116)
!158 = !DILocation(line: 115, column: 5, scope: !116)
!159 = !DILocation(line: 115, column: 8, scope: !116)
!160 = !DILocation(line: 115, column: 17, scope: !116)
!161 = !DILocation(line: 116, column: 19, scope: !116)
!162 = !DILocation(line: 116, column: 5, scope: !116)
!163 = !DILocation(line: 116, column: 8, scope: !116)
!164 = !DILocation(line: 116, column: 17, scope: !116)
!165 = !DILocation(line: 117, column: 19, scope: !116)
!166 = !DILocation(line: 117, column: 5, scope: !116)
!167 = !DILocation(line: 117, column: 8, scope: !116)
!168 = !DILocation(line: 117, column: 17, scope: !116)
!169 = !DILocation(line: 118, column: 19, scope: !116)
!170 = !DILocation(line: 118, column: 5, scope: !116)
!171 = !DILocation(line: 118, column: 8, scope: !116)
!172 = !DILocation(line: 118, column: 17, scope: !116)
!173 = !DILocation(line: 119, column: 19, scope: !116)
!174 = !DILocation(line: 119, column: 17, scope: !116)
!175 = !DILocation(line: 120, column: 1, scope: !116)
!176 = distinct !DISubprogram(name: "pkt", scope: !3, file: !3, line: 122, type: !177, scopeLine: 123, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!177 = !DISubroutineType(types: !178)
!178 = !{!13, !13, !10, !10}
!179 = !DILocalVariable(name: "link", arg: 1, scope: !176, file: !3, line: 122, type: !13)
!180 = !DILocation(line: 122, column: 35, scope: !176)
!181 = !DILocalVariable(name: "id", arg: 2, scope: !176, file: !3, line: 122, type: !10)
!182 = !DILocation(line: 122, column: 45, scope: !176)
!183 = !DILocalVariable(name: "kind", arg: 3, scope: !176, file: !3, line: 122, type: !10)
!184 = !DILocation(line: 122, column: 53, scope: !176)
!185 = !DILocalVariable(name: "i", scope: !176, file: !3, line: 124, type: !10)
!186 = !DILocation(line: 124, column: 9, scope: !176)
!187 = !DILocalVariable(name: "p", scope: !176, file: !3, line: 125, type: !13)
!188 = !DILocation(line: 125, column: 20, scope: !176)
!189 = !DILocation(line: 125, column: 41, scope: !176)
!190 = !DILocation(line: 127, column: 11, scope: !191)
!191 = distinct !DILexicalBlock(scope: !176, file: !3, line: 127, column: 5)
!192 = !DILocation(line: 127, column: 10, scope: !191)
!193 = !DILocation(line: 127, column: 15, scope: !194)
!194 = distinct !DILexicalBlock(scope: !191, file: !3, line: 127, column: 5)
!195 = !DILocation(line: 127, column: 16, scope: !194)
!196 = !DILocation(line: 127, column: 5, scope: !191)
!197 = !DILocation(line: 128, column: 9, scope: !194)
!198 = !DILocation(line: 128, column: 12, scope: !194)
!199 = !DILocation(line: 128, column: 17, scope: !194)
!200 = !DILocation(line: 128, column: 20, scope: !194)
!201 = !DILocation(line: 127, column: 28, scope: !194)
!202 = !DILocation(line: 127, column: 5, scope: !194)
!203 = distinct !{!203, !196, !204, !205}
!204 = !DILocation(line: 128, column: 22, scope: !191)
!205 = !{!"llvm.loop.mustprogress"}
!206 = !DILocation(line: 130, column: 17, scope: !176)
!207 = !DILocation(line: 130, column: 5, scope: !176)
!208 = !DILocation(line: 130, column: 8, scope: !176)
!209 = !DILocation(line: 130, column: 15, scope: !176)
!210 = !DILocation(line: 131, column: 15, scope: !176)
!211 = !DILocation(line: 131, column: 5, scope: !176)
!212 = !DILocation(line: 131, column: 8, scope: !176)
!213 = !DILocation(line: 131, column: 13, scope: !176)
!214 = !DILocation(line: 132, column: 17, scope: !176)
!215 = !DILocation(line: 132, column: 5, scope: !176)
!216 = !DILocation(line: 132, column: 8, scope: !176)
!217 = !DILocation(line: 132, column: 15, scope: !176)
!218 = !DILocation(line: 133, column: 5, scope: !176)
!219 = !DILocation(line: 133, column: 8, scope: !176)
!220 = !DILocation(line: 133, column: 13, scope: !176)
!221 = !DILocation(line: 135, column: 13, scope: !176)
!222 = !DILocation(line: 135, column: 5, scope: !176)
!223 = distinct !DISubprogram(name: "trace", scope: !3, file: !3, line: 138, type: !224, scopeLine: 139, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!224 = !DISubroutineType(types: !225)
!225 = !{null, !22}
!226 = !DILocalVariable(name: "a", arg: 1, scope: !223, file: !3, line: 138, type: !22)
!227 = !DILocation(line: 138, column: 17, scope: !223)
!228 = !DILocation(line: 140, column: 9, scope: !229)
!229 = distinct !DILexicalBlock(scope: !223, file: !3, line: 140, column: 9)
!230 = !DILocation(line: 140, column: 18, scope: !229)
!231 = !DILocation(line: 142, column: 9, scope: !232)
!232 = distinct !DILexicalBlock(scope: !229, file: !3, line: 141, column: 4)
!233 = !DILocation(line: 143, column: 16, scope: !232)
!234 = !DILocation(line: 144, column: 5, scope: !232)
!235 = !DILocation(line: 146, column: 18, scope: !223)
!236 = !DILocation(line: 146, column: 5, scope: !223)
!237 = !DILocation(line: 147, column: 1, scope: !223)
!238 = distinct !DISubprogram(name: "schedule", scope: !3, file: !3, line: 149, type: !239, scopeLine: 150, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!239 = !DISubroutineType(types: !240)
!240 = !{null}
!241 = !DILocation(line: 151, column: 5, scope: !238)
!242 = !DILocation(line: 151, column: 13, scope: !238)
!243 = !DILocation(line: 151, column: 17, scope: !238)
!244 = !DILocalVariable(name: "pkt", scope: !245, file: !3, line: 153, type: !13)
!245 = distinct !DILexicalBlock(scope: !238, file: !3, line: 152, column: 5)
!246 = !DILocation(line: 153, column: 24, scope: !245)
!247 = !DILocalVariable(name: "newtcb", scope: !245, file: !3, line: 154, type: !5)
!248 = !DILocation(line: 154, column: 22, scope: !245)
!249 = !DILocation(line: 156, column: 12, scope: !245)
!250 = !DILocation(line: 158, column: 18, scope: !245)
!251 = !DILocation(line: 158, column: 23, scope: !245)
!252 = !DILocation(line: 158, column: 9, scope: !245)
!253 = !DILocation(line: 161, column: 23, scope: !254)
!254 = distinct !DILexicalBlock(scope: !245, file: !3, line: 159, column: 9)
!255 = !DILocation(line: 161, column: 28, scope: !254)
!256 = !DILocation(line: 161, column: 21, scope: !254)
!257 = !DILocation(line: 162, column: 30, scope: !254)
!258 = !DILocation(line: 162, column: 35, scope: !254)
!259 = !DILocation(line: 162, column: 17, scope: !254)
!260 = !DILocation(line: 162, column: 22, scope: !254)
!261 = !DILocation(line: 162, column: 28, scope: !254)
!262 = !DILocation(line: 163, column: 32, scope: !254)
!263 = !DILocation(line: 163, column: 37, scope: !254)
!264 = !DILocation(line: 163, column: 43, scope: !254)
!265 = !DILocation(line: 163, column: 17, scope: !254)
!266 = !DILocation(line: 163, column: 22, scope: !254)
!267 = !DILocation(line: 163, column: 30, scope: !254)
!268 = !DILocation(line: 167, column: 26, scope: !254)
!269 = !DILocation(line: 167, column: 31, scope: !254)
!270 = !DILocation(line: 167, column: 24, scope: !254)
!271 = !DILocation(line: 168, column: 22, scope: !254)
!272 = !DILocation(line: 168, column: 27, scope: !254)
!273 = !DILocation(line: 168, column: 20, scope: !254)
!274 = !DILocation(line: 169, column: 22, scope: !254)
!275 = !DILocation(line: 169, column: 27, scope: !254)
!276 = !DILocation(line: 169, column: 20, scope: !254)
!277 = !DILocation(line: 170, column: 21, scope: !278)
!278 = distinct !DILexicalBlock(scope: !254, file: !3, line: 170, column: 21)
!279 = !DILocation(line: 170, column: 28, scope: !278)
!280 = !DILocation(line: 170, column: 42, scope: !278)
!281 = !DILocation(line: 170, column: 48, scope: !278)
!282 = !DILocation(line: 170, column: 36, scope: !278)
!283 = !DILocation(line: 172, column: 29, scope: !254)
!284 = !DILocation(line: 172, column: 34, scope: !254)
!285 = !DILocation(line: 172, column: 41, scope: !254)
!286 = !DILocation(line: 172, column: 26, scope: !254)
!287 = !DILocation(line: 172, column: 24, scope: !254)
!288 = !DILocation(line: 173, column: 29, scope: !254)
!289 = !DILocation(line: 173, column: 17, scope: !254)
!290 = !DILocation(line: 173, column: 22, scope: !254)
!291 = !DILocation(line: 173, column: 27, scope: !254)
!292 = !DILocation(line: 174, column: 29, scope: !254)
!293 = !DILocation(line: 174, column: 17, scope: !254)
!294 = !DILocation(line: 174, column: 22, scope: !254)
!295 = !DILocation(line: 174, column: 27, scope: !254)
!296 = !DILocation(line: 175, column: 23, scope: !254)
!297 = !DILocation(line: 175, column: 21, scope: !254)
!298 = !DILocation(line: 176, column: 17, scope: !254)
!299 = !DILocation(line: 183, column: 23, scope: !254)
!300 = !DILocation(line: 183, column: 28, scope: !254)
!301 = !DILocation(line: 183, column: 21, scope: !254)
!302 = !DILocation(line: 184, column: 17, scope: !254)
!303 = !DILocation(line: 187, column: 17, scope: !254)
!304 = distinct !{!304, !241, !305, !205}
!305 = !DILocation(line: 189, column: 5, scope: !238)
!306 = !DILocation(line: 190, column: 1, scope: !238)
!307 = distinct !DISubprogram(name: "Wait", scope: !3, file: !3, line: 192, type: !308, scopeLine: 193, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2)
!308 = !DISubroutineType(types: !309)
!309 = !{!5}
!310 = !DILocation(line: 194, column: 5, scope: !307)
!311 = !DILocation(line: 194, column: 10, scope: !307)
!312 = !DILocation(line: 194, column: 18, scope: !307)
!313 = !DILocation(line: 195, column: 13, scope: !307)
!314 = !DILocation(line: 195, column: 5, scope: !307)
!315 = distinct !DISubprogram(name: "holdself", scope: !3, file: !3, line: 198, type: !308, scopeLine: 199, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2)
!316 = !DILocation(line: 200, column: 5, scope: !315)
!317 = !DILocation(line: 201, column: 5, scope: !315)
!318 = !DILocation(line: 201, column: 10, scope: !315)
!319 = !DILocation(line: 201, column: 18, scope: !315)
!320 = !DILocation(line: 202, column: 13, scope: !315)
!321 = !DILocation(line: 202, column: 18, scope: !315)
!322 = !DILocation(line: 202, column: 5, scope: !315)
!323 = distinct !DISubprogram(name: "findtcb", scope: !3, file: !3, line: 205, type: !324, scopeLine: 206, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!324 = !DISubroutineType(types: !325)
!325 = !{!5, !10}
!326 = !DILocalVariable(name: "id", arg: 1, scope: !323, file: !3, line: 205, type: !10)
!327 = !DILocation(line: 205, column: 26, scope: !323)
!328 = !DILocalVariable(name: "t", scope: !323, file: !3, line: 207, type: !5)
!329 = !DILocation(line: 207, column: 18, scope: !323)
!330 = !DILocation(line: 209, column: 12, scope: !331)
!331 = distinct !DILexicalBlock(scope: !323, file: !3, line: 209, column: 9)
!332 = !DILocation(line: 209, column: 10, scope: !331)
!333 = !DILocation(line: 209, column: 15, scope: !331)
!334 = !DILocation(line: 209, column: 18, scope: !331)
!335 = !DILocation(line: 209, column: 20, scope: !331)
!336 = !DILocation(line: 210, column: 17, scope: !331)
!337 = !DILocation(line: 210, column: 9, scope: !331)
!338 = !DILocation(line: 210, column: 7, scope: !331)
!339 = !DILocation(line: 210, column: 5, scope: !331)
!340 = !DILocation(line: 211, column: 9, scope: !341)
!341 = distinct !DILexicalBlock(scope: !323, file: !3, line: 211, column: 9)
!342 = !DILocation(line: 211, column: 10, scope: !341)
!343 = !DILocation(line: 211, column: 44, scope: !341)
!344 = !DILocation(line: 211, column: 15, scope: !341)
!345 = !DILocation(line: 212, column: 12, scope: !323)
!346 = !DILocation(line: 212, column: 5, scope: !323)
!347 = distinct !DISubprogram(name: "release", scope: !3, file: !3, line: 215, type: !324, scopeLine: 216, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!348 = !DILocalVariable(name: "id", arg: 1, scope: !347, file: !3, line: 215, type: !10)
!349 = !DILocation(line: 215, column: 26, scope: !347)
!350 = !DILocalVariable(name: "t", scope: !347, file: !3, line: 217, type: !5)
!351 = !DILocation(line: 217, column: 18, scope: !347)
!352 = !DILocation(line: 219, column: 17, scope: !347)
!353 = !DILocation(line: 219, column: 9, scope: !347)
!354 = !DILocation(line: 219, column: 7, scope: !347)
!355 = !DILocation(line: 220, column: 10, scope: !356)
!356 = distinct !DILexicalBlock(scope: !347, file: !3, line: 220, column: 10)
!357 = !DILocation(line: 220, column: 11, scope: !356)
!358 = !DILocation(line: 220, column: 17, scope: !356)
!359 = !DILocation(line: 222, column: 5, scope: !347)
!360 = !DILocation(line: 222, column: 8, scope: !347)
!361 = !DILocation(line: 222, column: 16, scope: !347)
!362 = !DILocation(line: 223, column: 10, scope: !363)
!363 = distinct !DILexicalBlock(scope: !347, file: !3, line: 223, column: 10)
!364 = !DILocation(line: 223, column: 13, scope: !363)
!365 = !DILocation(line: 223, column: 21, scope: !363)
!366 = !DILocation(line: 223, column: 26, scope: !363)
!367 = !DILocation(line: 223, column: 19, scope: !363)
!368 = !DILocation(line: 223, column: 42, scope: !363)
!369 = !DILocation(line: 223, column: 34, scope: !363)
!370 = !DILocation(line: 225, column: 13, scope: !347)
!371 = !DILocation(line: 225, column: 5, scope: !347)
!372 = !DILocation(line: 226, column: 1, scope: !347)
!373 = distinct !DISubprogram(name: "qpkt", scope: !3, file: !3, line: 229, type: !28, scopeLine: 230, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!374 = !DILocalVariable(name: "pkt", arg: 1, scope: !373, file: !3, line: 229, type: !13)
!375 = !DILocation(line: 229, column: 34, scope: !373)
!376 = !DILocalVariable(name: "t", scope: !373, file: !3, line: 231, type: !5)
!377 = !DILocation(line: 231, column: 18, scope: !373)
!378 = !DILocation(line: 233, column: 17, scope: !373)
!379 = !DILocation(line: 233, column: 22, scope: !373)
!380 = !DILocation(line: 233, column: 9, scope: !373)
!381 = !DILocation(line: 233, column: 7, scope: !373)
!382 = !DILocation(line: 234, column: 9, scope: !383)
!383 = distinct !DILexicalBlock(scope: !373, file: !3, line: 234, column: 9)
!384 = !DILocation(line: 234, column: 10, scope: !383)
!385 = !DILocation(line: 234, column: 23, scope: !383)
!386 = !DILocation(line: 234, column: 15, scope: !383)
!387 = !DILocation(line: 236, column: 14, scope: !373)
!388 = !DILocation(line: 238, column: 5, scope: !373)
!389 = !DILocation(line: 238, column: 10, scope: !373)
!390 = !DILocation(line: 238, column: 17, scope: !373)
!391 = !DILocation(line: 239, column: 17, scope: !373)
!392 = !DILocation(line: 239, column: 5, scope: !373)
!393 = !DILocation(line: 239, column: 10, scope: !373)
!394 = !DILocation(line: 239, column: 15, scope: !373)
!395 = !DILocation(line: 241, column: 8, scope: !396)
!396 = distinct !DILexicalBlock(scope: !373, file: !3, line: 241, column: 8)
!397 = !DILocation(line: 241, column: 11, scope: !396)
!398 = !DILocation(line: 241, column: 16, scope: !396)
!399 = !DILocation(line: 243, column: 20, scope: !400)
!400 = distinct !DILexicalBlock(scope: !396, file: !3, line: 242, column: 5)
!401 = !DILocation(line: 243, column: 9, scope: !400)
!402 = !DILocation(line: 243, column: 12, scope: !400)
!403 = !DILocation(line: 243, column: 18, scope: !400)
!404 = !DILocation(line: 244, column: 9, scope: !400)
!405 = !DILocation(line: 244, column: 12, scope: !400)
!406 = !DILocation(line: 244, column: 20, scope: !400)
!407 = !DILocation(line: 245, column: 13, scope: !408)
!408 = distinct !DILexicalBlock(scope: !400, file: !3, line: 245, column: 13)
!409 = !DILocation(line: 245, column: 16, scope: !408)
!410 = !DILocation(line: 245, column: 24, scope: !408)
!411 = !DILocation(line: 245, column: 29, scope: !408)
!412 = !DILocation(line: 245, column: 22, scope: !408)
!413 = !DILocation(line: 245, column: 44, scope: !408)
!414 = !DILocation(line: 245, column: 36, scope: !408)
!415 = !DILocation(line: 246, column: 5, scope: !400)
!416 = !DILocation(line: 249, column: 16, scope: !417)
!417 = distinct !DILexicalBlock(scope: !396, file: !3, line: 248, column: 5)
!418 = !DILocation(line: 249, column: 40, scope: !417)
!419 = !DILocation(line: 249, column: 43, scope: !417)
!420 = !DILocation(line: 249, column: 9, scope: !417)
!421 = !DILocation(line: 252, column: 13, scope: !373)
!422 = !DILocation(line: 252, column: 5, scope: !373)
!423 = !DILocation(line: 253, column: 1, scope: !373)
!424 = distinct !DISubprogram(name: "append", scope: !3, file: !3, line: 341, type: !425, scopeLine: 342, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!425 = !DISubroutineType(types: !426)
!426 = !{null, !13, !13}
!427 = !DILocalVariable(name: "pkt", arg: 1, scope: !424, file: !3, line: 341, type: !13)
!428 = !DILocation(line: 341, column: 28, scope: !424)
!429 = !DILocalVariable(name: "ptr", arg: 2, scope: !424, file: !3, line: 341, type: !13)
!430 = !DILocation(line: 341, column: 48, scope: !424)
!431 = !DILocation(line: 343, column: 5, scope: !424)
!432 = !DILocation(line: 343, column: 10, scope: !424)
!433 = !DILocation(line: 343, column: 17, scope: !424)
!434 = !DILocation(line: 345, column: 5, scope: !424)
!435 = !DILocation(line: 345, column: 13, scope: !424)
!436 = !DILocation(line: 345, column: 18, scope: !424)
!437 = !DILocation(line: 345, column: 33, scope: !424)
!438 = !DILocation(line: 345, column: 38, scope: !424)
!439 = !DILocation(line: 345, column: 31, scope: !424)
!440 = distinct !{!440, !434, !438, !205}
!441 = !DILocation(line: 347, column: 19, scope: !424)
!442 = !DILocation(line: 347, column: 5, scope: !424)
!443 = !DILocation(line: 347, column: 10, scope: !424)
!444 = !DILocation(line: 347, column: 17, scope: !424)
!445 = !DILocation(line: 348, column: 1, scope: !424)
!446 = distinct !DISubprogram(name: "idlefn", scope: !3, file: !3, line: 255, type: !28, scopeLine: 256, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!447 = !DILocalVariable(name: "pkt", arg: 1, scope: !446, file: !3, line: 255, type: !13)
!448 = !DILocation(line: 255, column: 36, scope: !446)
!449 = !DILocation(line: 257, column: 5, scope: !446)
!450 = !DILocation(line: 258, column: 10, scope: !451)
!451 = distinct !DILexicalBlock(scope: !446, file: !3, line: 258, column: 10)
!452 = !DILocation(line: 258, column: 12, scope: !451)
!453 = !DILocation(line: 258, column: 27, scope: !451)
!454 = !DILocation(line: 258, column: 18, scope: !451)
!455 = !DILocation(line: 260, column: 11, scope: !456)
!456 = distinct !DILexicalBlock(scope: !446, file: !3, line: 260, column: 10)
!457 = !DILocation(line: 260, column: 13, scope: !456)
!458 = !DILocation(line: 260, column: 17, scope: !456)
!459 = !DILocation(line: 262, column: 16, scope: !460)
!460 = distinct !DILexicalBlock(scope: !456, file: !3, line: 261, column: 5)
!461 = !DILocation(line: 262, column: 18, scope: !460)
!462 = !DILocation(line: 262, column: 23, scope: !460)
!463 = !DILocation(line: 262, column: 12, scope: !460)
!464 = !DILocation(line: 263, column: 18, scope: !460)
!465 = !DILocation(line: 263, column: 9, scope: !460)
!466 = !DILocation(line: 267, column: 17, scope: !467)
!467 = distinct !DILexicalBlock(scope: !456, file: !3, line: 266, column: 5)
!468 = !DILocation(line: 267, column: 19, scope: !467)
!469 = !DILocation(line: 267, column: 24, scope: !467)
!470 = !DILocation(line: 267, column: 34, scope: !467)
!471 = !DILocation(line: 267, column: 12, scope: !467)
!472 = !DILocation(line: 268, column: 18, scope: !467)
!473 = !DILocation(line: 268, column: 9, scope: !467)
!474 = !DILocation(line: 270, column: 1, scope: !446)
!475 = distinct !DISubprogram(name: "workfn", scope: !3, file: !3, line: 272, type: !28, scopeLine: 273, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!476 = !DILocalVariable(name: "pkt", arg: 1, scope: !475, file: !3, line: 272, type: !13)
!477 = !DILocation(line: 272, column: 36, scope: !475)
!478 = !DILocation(line: 274, column: 10, scope: !479)
!479 = distinct !DILexicalBlock(scope: !475, file: !3, line: 274, column: 10)
!480 = !DILocation(line: 274, column: 13, scope: !479)
!481 = !DILocation(line: 274, column: 28, scope: !479)
!482 = !DILocation(line: 274, column: 19, scope: !479)
!483 = !DILocalVariable(name: "i", scope: !484, file: !3, line: 277, type: !10)
!484 = distinct !DILexicalBlock(scope: !479, file: !3, line: 276, column: 5)
!485 = !DILocation(line: 277, column: 13, scope: !484)
!486 = !DILocation(line: 279, column: 40, scope: !484)
!487 = !DILocation(line: 279, column: 38, scope: !484)
!488 = !DILocation(line: 279, column: 12, scope: !484)
!489 = !DILocation(line: 280, column: 21, scope: !484)
!490 = !DILocation(line: 280, column: 9, scope: !484)
!491 = !DILocation(line: 280, column: 14, scope: !484)
!492 = !DILocation(line: 280, column: 19, scope: !484)
!493 = !DILocation(line: 282, column: 9, scope: !484)
!494 = !DILocation(line: 282, column: 14, scope: !484)
!495 = !DILocation(line: 282, column: 19, scope: !484)
!496 = !DILocation(line: 283, column: 15, scope: !497)
!497 = distinct !DILexicalBlock(scope: !484, file: !3, line: 283, column: 9)
!498 = !DILocation(line: 283, column: 14, scope: !497)
!499 = !DILocation(line: 283, column: 19, scope: !500)
!500 = distinct !DILexicalBlock(scope: !497, file: !3, line: 283, column: 9)
!501 = !DILocation(line: 283, column: 20, scope: !500)
!502 = !DILocation(line: 283, column: 9, scope: !497)
!503 = !DILocation(line: 285, column: 15, scope: !504)
!504 = distinct !DILexicalBlock(scope: !500, file: !3, line: 284, column: 9)
!505 = !DILocation(line: 286, column: 18, scope: !506)
!506 = distinct !DILexicalBlock(scope: !504, file: !3, line: 286, column: 18)
!507 = !DILocation(line: 286, column: 21, scope: !506)
!508 = !DILocation(line: 286, column: 31, scope: !506)
!509 = !DILocation(line: 286, column: 28, scope: !506)
!510 = !DILocation(line: 287, column: 39, scope: !504)
!511 = !DILocation(line: 287, column: 30, scope: !504)
!512 = !DILocation(line: 287, column: 14, scope: !504)
!513 = !DILocation(line: 287, column: 19, scope: !504)
!514 = !DILocation(line: 287, column: 25, scope: !504)
!515 = !DILocation(line: 287, column: 13, scope: !504)
!516 = !DILocation(line: 287, column: 28, scope: !504)
!517 = !DILocation(line: 288, column: 9, scope: !504)
!518 = !DILocation(line: 283, column: 32, scope: !500)
!519 = !DILocation(line: 283, column: 9, scope: !500)
!520 = distinct !{!520, !502, !521, !205}
!521 = !DILocation(line: 288, column: 9, scope: !497)
!522 = !DILocation(line: 289, column: 23, scope: !484)
!523 = !DILocation(line: 289, column: 18, scope: !484)
!524 = !DILocation(line: 289, column: 9, scope: !484)
!525 = !DILocation(line: 291, column: 1, scope: !475)
!526 = distinct !DISubprogram(name: "handlerfn", scope: !3, file: !3, line: 293, type: !28, scopeLine: 294, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!527 = !DILocalVariable(name: "pkt", arg: 1, scope: !526, file: !3, line: 293, type: !13)
!528 = !DILocation(line: 293, column: 39, scope: !526)
!529 = !DILocation(line: 295, column: 9, scope: !530)
!530 = distinct !DILexicalBlock(scope: !526, file: !3, line: 295, column: 9)
!531 = !DILocation(line: 295, column: 12, scope: !530)
!532 = !DILocation(line: 295, column: 24, scope: !530)
!533 = !DILocation(line: 296, column: 41, scope: !530)
!534 = !DILocation(line: 296, column: 46, scope: !530)
!535 = !DILocation(line: 296, column: 52, scope: !530)
!536 = !DILocation(line: 295, column: 17, scope: !530)
!537 = !DILocation(line: 298, column: 9, scope: !538)
!538 = distinct !DILexicalBlock(scope: !526, file: !3, line: 298, column: 9)
!539 = !DILocation(line: 298, column: 11, scope: !538)
!540 = !DILocalVariable(name: "count", scope: !541, file: !3, line: 300, type: !10)
!541 = distinct !DILexicalBlock(scope: !538, file: !3, line: 299, column: 5)
!542 = !DILocation(line: 300, column: 13, scope: !541)
!543 = !DILocalVariable(name: "workpkt", scope: !541, file: !3, line: 301, type: !13)
!544 = !DILocation(line: 301, column: 24, scope: !541)
!545 = !DILocation(line: 301, column: 51, scope: !541)
!546 = !DILocation(line: 301, column: 34, scope: !541)
!547 = !DILocation(line: 302, column: 17, scope: !541)
!548 = !DILocation(line: 302, column: 26, scope: !541)
!549 = !DILocation(line: 302, column: 15, scope: !541)
!550 = !DILocation(line: 304, column: 14, scope: !551)
!551 = distinct !DILexicalBlock(scope: !541, file: !3, line: 304, column: 14)
!552 = !DILocation(line: 304, column: 20, scope: !551)
!553 = !DILocation(line: 306, column: 42, scope: !554)
!554 = distinct !DILexicalBlock(scope: !551, file: !3, line: 305, column: 9)
!555 = !DILocation(line: 306, column: 25, scope: !554)
!556 = !DILocation(line: 306, column: 47, scope: !554)
!557 = !DILocation(line: 306, column: 17, scope: !554)
!558 = !DILocation(line: 306, column: 15, scope: !554)
!559 = !DILocation(line: 307, column: 26, scope: !554)
!560 = !DILocation(line: 307, column: 21, scope: !554)
!561 = !DILocation(line: 307, column: 12, scope: !554)
!562 = !DILocation(line: 310, column: 14, scope: !563)
!563 = distinct !DILexicalBlock(scope: !541, file: !3, line: 310, column: 14)
!564 = !DILocation(line: 310, column: 16, scope: !563)
!565 = !DILocalVariable(name: "devpkt", scope: !566, file: !3, line: 312, type: !13)
!566 = distinct !DILexicalBlock(scope: !563, file: !3, line: 311, column: 9)
!567 = !DILocation(line: 312, column: 28, scope: !566)
!568 = !DILocation(line: 314, column: 39, scope: !566)
!569 = !DILocation(line: 314, column: 22, scope: !566)
!570 = !DILocation(line: 314, column: 20, scope: !566)
!571 = !DILocation(line: 315, column: 43, scope: !566)
!572 = !DILocation(line: 315, column: 26, scope: !566)
!573 = !DILocation(line: 315, column: 48, scope: !566)
!574 = !DILocation(line: 315, column: 18, scope: !566)
!575 = !DILocation(line: 315, column: 16, scope: !566)
!576 = !DILocation(line: 316, column: 28, scope: !566)
!577 = !DILocation(line: 316, column: 37, scope: !566)
!578 = !DILocation(line: 316, column: 42, scope: !566)
!579 = !DILocation(line: 316, column: 13, scope: !566)
!580 = !DILocation(line: 316, column: 21, scope: !566)
!581 = !DILocation(line: 316, column: 26, scope: !566)
!582 = !DILocation(line: 317, column: 29, scope: !566)
!583 = !DILocation(line: 317, column: 34, scope: !566)
!584 = !DILocation(line: 317, column: 13, scope: !566)
!585 = !DILocation(line: 317, column: 22, scope: !566)
!586 = !DILocation(line: 317, column: 27, scope: !566)
!587 = !DILocation(line: 318, column: 26, scope: !566)
!588 = !DILocation(line: 318, column: 21, scope: !566)
!589 = !DILocation(line: 318, column: 13, scope: !566)
!590 = !DILocation(line: 320, column: 5, scope: !541)
!591 = !DILocation(line: 321, column: 14, scope: !526)
!592 = !DILocation(line: 321, column: 5, scope: !526)
!593 = !DILocation(line: 322, column: 1, scope: !526)
!594 = distinct !DISubprogram(name: "devfn", scope: !3, file: !3, line: 324, type: !28, scopeLine: 325, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!595 = !DILocalVariable(name: "pkt", arg: 1, scope: !594, file: !3, line: 324, type: !13)
!596 = !DILocation(line: 324, column: 35, scope: !594)
!597 = !DILocation(line: 326, column: 10, scope: !598)
!598 = distinct !DILexicalBlock(scope: !594, file: !3, line: 326, column: 10)
!599 = !DILocation(line: 326, column: 13, scope: !598)
!600 = !DILocation(line: 328, column: 14, scope: !601)
!601 = distinct !DILexicalBlock(scope: !602, file: !3, line: 328, column: 14)
!602 = distinct !DILexicalBlock(scope: !598, file: !3, line: 327, column: 5)
!603 = !DILocation(line: 328, column: 16, scope: !601)
!604 = !DILocation(line: 328, column: 31, scope: !601)
!605 = !DILocation(line: 328, column: 22, scope: !601)
!606 = !DILocation(line: 329, column: 32, scope: !602)
!607 = !DILocation(line: 329, column: 15, scope: !602)
!608 = !DILocation(line: 329, column: 13, scope: !602)
!609 = !DILocation(line: 330, column: 12, scope: !602)
!610 = !DILocation(line: 331, column: 23, scope: !602)
!611 = !DILocation(line: 331, column: 18, scope: !602)
!612 = !DILocation(line: 331, column: 9, scope: !602)
!613 = !DILocation(line: 335, column: 20, scope: !614)
!614 = distinct !DILexicalBlock(scope: !598, file: !3, line: 334, column: 5)
!615 = !DILocation(line: 335, column: 14, scope: !614)
!616 = !DILocation(line: 335, column: 12, scope: !614)
!617 = !DILocation(line: 336, column: 13, scope: !618)
!618 = distinct !DILexicalBlock(scope: !614, file: !3, line: 336, column: 13)
!619 = !DILocation(line: 336, column: 20, scope: !618)
!620 = !DILocation(line: 336, column: 34, scope: !618)
!621 = !DILocation(line: 336, column: 39, scope: !618)
!622 = !DILocation(line: 336, column: 28, scope: !618)
!623 = !DILocation(line: 337, column: 18, scope: !614)
!624 = !DILocation(line: 337, column: 9, scope: !614)
!625 = !DILocation(line: 339, column: 1, scope: !594)
!626 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 350, type: !627, scopeLine: 351, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !119)
!627 = !DISubroutineType(types: !628)
!628 = !{!10}
!629 = !DILocalVariable(name: "wkq", scope: !626, file: !3, line: 352, type: !13)
!630 = !DILocation(line: 352, column: 20, scope: !626)
!631 = !DILocalVariable(name: "retval", scope: !626, file: !3, line: 353, type: !10)
!632 = !DILocation(line: 353, column: 9, scope: !626)
!633 = !DILocation(line: 355, column: 5, scope: !626)
!634 = !DILocation(line: 357, column: 27, scope: !626)
!635 = !DILocation(line: 357, column: 5, scope: !626)
!636 = !DILocation(line: 359, column: 11, scope: !626)
!637 = !DILocation(line: 359, column: 9, scope: !626)
!638 = !DILocation(line: 360, column: 15, scope: !626)
!639 = !DILocation(line: 360, column: 11, scope: !626)
!640 = !DILocation(line: 360, column: 9, scope: !626)
!641 = !DILocation(line: 362, column: 30, scope: !626)
!642 = !DILocation(line: 362, column: 5, scope: !626)
!643 = !DILocation(line: 364, column: 11, scope: !626)
!644 = !DILocation(line: 364, column: 9, scope: !626)
!645 = !DILocation(line: 365, column: 15, scope: !626)
!646 = !DILocation(line: 365, column: 11, scope: !626)
!647 = !DILocation(line: 365, column: 9, scope: !626)
!648 = !DILocation(line: 366, column: 15, scope: !626)
!649 = !DILocation(line: 366, column: 11, scope: !626)
!650 = !DILocation(line: 366, column: 9, scope: !626)
!651 = !DILocation(line: 368, column: 34, scope: !626)
!652 = !DILocation(line: 368, column: 5, scope: !626)
!653 = !DILocation(line: 370, column: 11, scope: !626)
!654 = !DILocation(line: 370, column: 9, scope: !626)
!655 = !DILocation(line: 371, column: 15, scope: !626)
!656 = !DILocation(line: 371, column: 11, scope: !626)
!657 = !DILocation(line: 371, column: 9, scope: !626)
!658 = !DILocation(line: 372, column: 15, scope: !626)
!659 = !DILocation(line: 372, column: 11, scope: !626)
!660 = !DILocation(line: 372, column: 9, scope: !626)
!661 = !DILocation(line: 374, column: 34, scope: !626)
!662 = !DILocation(line: 374, column: 5, scope: !626)
!663 = !DILocation(line: 376, column: 9, scope: !626)
!664 = !DILocation(line: 377, column: 30, scope: !626)
!665 = !DILocation(line: 377, column: 5, scope: !626)
!666 = !DILocation(line: 378, column: 30, scope: !626)
!667 = !DILocation(line: 378, column: 5, scope: !626)
!668 = !DILocation(line: 380, column: 11, scope: !626)
!669 = !DILocation(line: 380, column: 9, scope: !626)
!670 = !DILocation(line: 382, column: 27, scope: !626)
!671 = !DILocation(line: 382, column: 15, scope: !626)
!672 = !DILocation(line: 384, column: 5, scope: !626)
!673 = !DILocation(line: 386, column: 13, scope: !626)
!674 = !DILocation(line: 387, column: 12, scope: !626)
!675 = !DILocation(line: 389, column: 5, scope: !626)
!676 = !DILocation(line: 391, column: 5, scope: !626)
!677 = !DILocation(line: 394, column: 12, scope: !626)
!678 = !DILocation(line: 394, column: 23, scope: !626)
!679 = !DILocation(line: 393, column: 5, scope: !626)
!680 = !DILocation(line: 396, column: 5, scope: !626)
!681 = !DILocation(line: 397, column: 9, scope: !682)
!682 = distinct !DILexicalBlock(scope: !626, file: !3, line: 397, column: 9)
!683 = !DILocation(line: 397, column: 19, scope: !682)
!684 = !DILocation(line: 397, column: 35, scope: !682)
!685 = !DILocation(line: 397, column: 38, scope: !682)
!686 = !DILocation(line: 397, column: 48, scope: !682)
!687 = !DILocation(line: 398, column: 7, scope: !688)
!688 = distinct !DILexicalBlock(scope: !682, file: !3, line: 397, column: 65)
!689 = !DILocation(line: 399, column: 14, scope: !688)
!690 = !DILocation(line: 400, column: 5, scope: !688)
!691 = !DILocation(line: 401, column: 7, scope: !692)
!692 = distinct !DILexicalBlock(scope: !682, file: !3, line: 400, column: 12)
!693 = !DILocation(line: 402, column: 14, scope: !692)
!694 = !DILocation(line: 405, column: 5, scope: !626)
!695 = !DILocation(line: 406, column: 12, scope: !626)
!696 = !DILocation(line: 406, column: 5, scope: !626)
