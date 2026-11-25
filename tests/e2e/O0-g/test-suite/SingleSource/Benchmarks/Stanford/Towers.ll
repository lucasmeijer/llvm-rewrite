; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Towers.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Towers.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Towers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.element = type { i32, i32 }
%struct.complex = type { float, float }

@seed = dso_local global i64 0, align 8, !dbg !0
@.str = private unnamed_addr constant [22 x i8] c" Error in Towers: %s\0A\00", align 1, !dbg !7
@stack = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !55
@freelist = dso_local global i32 0, align 4, !dbg !65
@cellspace = dso_local global [19 x %struct.element] zeroinitializer, align 16, !dbg !58
@.str.1 = private unnamed_addr constant [16 x i8] c"out of space   \00", align 1, !dbg !13
@.str.2 = private unnamed_addr constant [16 x i8] c"disc size error\00", align 1, !dbg !18
@.str.3 = private unnamed_addr constant [16 x i8] c"nothing to pop \00", align 1, !dbg !20
@movesdone = dso_local global i32 0, align 4, !dbg !67
@.str.4 = private unnamed_addr constant [19 x i8] c" Error in Towers.\0A\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !27
@value = dso_local global float 0.000000e+00, align 4, !dbg !32
@fixed = dso_local global float 0.000000e+00, align 4, !dbg !35
@floated = dso_local global float 0.000000e+00, align 4, !dbg !37
@permarray = dso_local global [11 x i32] zeroinitializer, align 16, !dbg !39
@pctr = dso_local global i32 0, align 4, !dbg !44
@tree = dso_local global ptr null, align 8, !dbg !47
@ima = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !69
@imb = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !74
@imr = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !76
@rma = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !78
@rmb = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !81
@rmr = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !83
@piececount = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !85
@class = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !87
@piecemax = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !92
@puzzl = dso_local global [512 x i32] zeroinitializer, align 16, !dbg !94
@p = dso_local global [13 x [512 x i32]] zeroinitializer, align 16, !dbg !99
@n = dso_local global i32 0, align 4, !dbg !103
@kount = dso_local global i32 0, align 4, !dbg !105
@sortlist = dso_local global [5001 x i32] zeroinitializer, align 16, !dbg !107
@biggest = dso_local global i32 0, align 4, !dbg !112
@littlest = dso_local global i32 0, align 4, !dbg !114
@top = dso_local global i32 0, align 4, !dbg !116
@z = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !118
@w = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !127
@e = dso_local global [130 x %struct.complex] zeroinitializer, align 16, !dbg !129
@zr = dso_local global float 0.000000e+00, align 4, !dbg !134
@zi = dso_local global float 0.000000e+00, align 4, !dbg !136

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initrand() #0 !dbg !146 {
  store i64 74755, ptr @seed, align 8, !dbg !149
  ret void, !dbg !150
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !151 {
  %1 = load i64, ptr @seed, align 8, !dbg !153
  %2 = mul nsw i64 %1, 1309, !dbg !154
  %3 = add nsw i64 %2, 13849, !dbg !155
  %4 = and i64 %3, 65535, !dbg !156
  store i64 %4, ptr @seed, align 8, !dbg !157
  %5 = load i64, ptr @seed, align 8, !dbg !158
  %6 = trunc i64 %5 to i32, !dbg !159
  ret i32 %6, !dbg !160
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Error(ptr noundef %0) #0 !dbg !161 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !166, !DIExpression(), !167)
  %3 = load ptr, ptr %2, align 8, !dbg !168
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %3), !dbg !169
  ret void, !dbg !170
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @Makenull(i32 noundef %0) #0 !dbg !171 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !174, !DIExpression(), !175)
  %3 = load i32, ptr %2, align 4, !dbg !176
  %4 = sext i32 %3 to i64, !dbg !177
  %5 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %4, !dbg !177
  store i32 0, ptr %5, align 4, !dbg !178
  ret void, !dbg !179
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Getelement() #0 !dbg !180 {
  %1 = alloca i32, align 4
    #dbg_declare(ptr %1, !181, !DIExpression(), !182)
  store i32 0, ptr %1, align 4, !dbg !182
  %2 = load i32, ptr @freelist, align 4, !dbg !183
  %3 = icmp sgt i32 %2, 0, !dbg !185
  br i1 %3, label %4, label %11, !dbg !185

4:                                                ; preds = %0
  %5 = load i32, ptr @freelist, align 4, !dbg !186
  store i32 %5, ptr %1, align 4, !dbg !188
  %6 = load i32, ptr @freelist, align 4, !dbg !189
  %7 = sext i32 %6 to i64, !dbg !190
  %8 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %7, !dbg !190
  %9 = getelementptr inbounds nuw %struct.element, ptr %8, i32 0, i32 1, !dbg !191
  %10 = load i32, ptr %9, align 4, !dbg !191
  store i32 %10, ptr @freelist, align 4, !dbg !192
  br label %12, !dbg !193

11:                                               ; preds = %0
  call void @Error(ptr noundef @.str.1), !dbg !194
  br label %12

12:                                               ; preds = %11, %4
  %13 = load i32, ptr %1, align 4, !dbg !195
  ret i32 %13, !dbg !196
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Push(i32 noundef %0, i32 noundef %1) #0 !dbg !197 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !200, !DIExpression(), !201)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !202, !DIExpression(), !203)
    #dbg_declare(ptr %5, !204, !DIExpression(), !205)
    #dbg_declare(ptr %6, !206, !DIExpression(), !207)
  store i32 0, ptr %5, align 4, !dbg !208
  %7 = load i32, ptr %4, align 4, !dbg !209
  %8 = sext i32 %7 to i64, !dbg !211
  %9 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %8, !dbg !211
  %10 = load i32, ptr %9, align 4, !dbg !211
  %11 = icmp sgt i32 %10, 0, !dbg !212
  br i1 %11, label %12, label %25, !dbg !212

12:                                               ; preds = %2
  %13 = load i32, ptr %4, align 4, !dbg !213
  %14 = sext i32 %13 to i64, !dbg !215
  %15 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %14, !dbg !215
  %16 = load i32, ptr %15, align 4, !dbg !215
  %17 = sext i32 %16 to i64, !dbg !216
  %18 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %17, !dbg !216
  %19 = getelementptr inbounds nuw %struct.element, ptr %18, i32 0, i32 0, !dbg !217
  %20 = load i32, ptr %19, align 8, !dbg !217
  %21 = load i32, ptr %3, align 4, !dbg !218
  %22 = icmp sle i32 %20, %21, !dbg !219
  br i1 %22, label %23, label %24, !dbg !219

23:                                               ; preds = %12
  store i32 1, ptr %5, align 4, !dbg !220
  call void @Error(ptr noundef @.str.2), !dbg !222
  br label %24, !dbg !223

24:                                               ; preds = %23, %12
  br label %25, !dbg !218

25:                                               ; preds = %24, %2
  %26 = load i32, ptr %5, align 4, !dbg !224
  %27 = icmp ne i32 %26, 0, !dbg !224
  br i1 %27, label %47, label %28, !dbg !226

28:                                               ; preds = %25
  %29 = call i32 @Getelement(), !dbg !227
  store i32 %29, ptr %6, align 4, !dbg !229
  %30 = load i32, ptr %4, align 4, !dbg !230
  %31 = sext i32 %30 to i64, !dbg !231
  %32 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %31, !dbg !231
  %33 = load i32, ptr %32, align 4, !dbg !231
  %34 = load i32, ptr %6, align 4, !dbg !232
  %35 = sext i32 %34 to i64, !dbg !233
  %36 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %35, !dbg !233
  %37 = getelementptr inbounds nuw %struct.element, ptr %36, i32 0, i32 1, !dbg !234
  store i32 %33, ptr %37, align 4, !dbg !235
  %38 = load i32, ptr %6, align 4, !dbg !236
  %39 = load i32, ptr %4, align 4, !dbg !237
  %40 = sext i32 %39 to i64, !dbg !238
  %41 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %40, !dbg !238
  store i32 %38, ptr %41, align 4, !dbg !239
  %42 = load i32, ptr %3, align 4, !dbg !240
  %43 = load i32, ptr %6, align 4, !dbg !241
  %44 = sext i32 %43 to i64, !dbg !242
  %45 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %44, !dbg !242
  %46 = getelementptr inbounds nuw %struct.element, ptr %45, i32 0, i32 0, !dbg !243
  store i32 %42, ptr %46, align 8, !dbg !244
  br label %47, !dbg !245

47:                                               ; preds = %28, %25
  ret void, !dbg !246
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Init(i32 noundef %0, i32 noundef %1) #0 !dbg !247 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !248, !DIExpression(), !249)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !250, !DIExpression(), !251)
    #dbg_declare(ptr %5, !252, !DIExpression(), !253)
  %6 = load i32, ptr %3, align 4, !dbg !254
  call void @Makenull(i32 noundef %6), !dbg !255
  %7 = load i32, ptr %4, align 4, !dbg !256
  store i32 %7, ptr %5, align 4, !dbg !258
  br label %8, !dbg !259

8:                                                ; preds = %14, %2
  %9 = load i32, ptr %5, align 4, !dbg !260
  %10 = icmp sge i32 %9, 1, !dbg !262
  br i1 %10, label %11, label %17, !dbg !263

11:                                               ; preds = %8
  %12 = load i32, ptr %5, align 4, !dbg !264
  %13 = load i32, ptr %3, align 4, !dbg !265
  call void @Push(i32 noundef %12, i32 noundef %13), !dbg !266
  br label %14, !dbg !266

14:                                               ; preds = %11
  %15 = load i32, ptr %5, align 4, !dbg !267
  %16 = add nsw i32 %15, -1, !dbg !267
  store i32 %16, ptr %5, align 4, !dbg !267
  br label %8, !dbg !268, !llvm.loop !269

17:                                               ; preds = %8
  ret void, !dbg !272
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Pop(i32 noundef %0) #0 !dbg !273 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !276, !DIExpression(), !277)
    #dbg_declare(ptr %4, !278, !DIExpression(), !279)
    #dbg_declare(ptr %5, !280, !DIExpression(), !281)
  %6 = load i32, ptr %3, align 4, !dbg !282
  %7 = sext i32 %6 to i64, !dbg !284
  %8 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %7, !dbg !284
  %9 = load i32, ptr %8, align 4, !dbg !284
  %10 = icmp sgt i32 %9, 0, !dbg !285
  br i1 %10, label %11, label %45, !dbg !285

11:                                               ; preds = %1
  %12 = load i32, ptr %3, align 4, !dbg !286
  %13 = sext i32 %12 to i64, !dbg !288
  %14 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %13, !dbg !288
  %15 = load i32, ptr %14, align 4, !dbg !288
  %16 = sext i32 %15 to i64, !dbg !289
  %17 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %16, !dbg !289
  %18 = getelementptr inbounds nuw %struct.element, ptr %17, i32 0, i32 0, !dbg !290
  %19 = load i32, ptr %18, align 8, !dbg !290
  store i32 %19, ptr %5, align 4, !dbg !291
  %20 = load i32, ptr %3, align 4, !dbg !292
  %21 = sext i32 %20 to i64, !dbg !293
  %22 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %21, !dbg !293
  %23 = load i32, ptr %22, align 4, !dbg !293
  %24 = sext i32 %23 to i64, !dbg !294
  %25 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %24, !dbg !294
  %26 = getelementptr inbounds nuw %struct.element, ptr %25, i32 0, i32 1, !dbg !295
  %27 = load i32, ptr %26, align 4, !dbg !295
  store i32 %27, ptr %4, align 4, !dbg !296
  %28 = load i32, ptr @freelist, align 4, !dbg !297
  %29 = load i32, ptr %3, align 4, !dbg !298
  %30 = sext i32 %29 to i64, !dbg !299
  %31 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %30, !dbg !299
  %32 = load i32, ptr %31, align 4, !dbg !299
  %33 = sext i32 %32 to i64, !dbg !300
  %34 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %33, !dbg !300
  %35 = getelementptr inbounds nuw %struct.element, ptr %34, i32 0, i32 1, !dbg !301
  store i32 %28, ptr %35, align 4, !dbg !302
  %36 = load i32, ptr %3, align 4, !dbg !303
  %37 = sext i32 %36 to i64, !dbg !304
  %38 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %37, !dbg !304
  %39 = load i32, ptr %38, align 4, !dbg !304
  store i32 %39, ptr @freelist, align 4, !dbg !305
  %40 = load i32, ptr %4, align 4, !dbg !306
  %41 = load i32, ptr %3, align 4, !dbg !307
  %42 = sext i32 %41 to i64, !dbg !308
  %43 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %42, !dbg !308
  store i32 %40, ptr %43, align 4, !dbg !309
  %44 = load i32, ptr %5, align 4, !dbg !310
  store i32 %44, ptr %2, align 4, !dbg !311
  br label %47, !dbg !311

45:                                               ; preds = %1
  call void @Error(ptr noundef @.str.3), !dbg !312
  br label %46

46:                                               ; preds = %45
  store i32 0, ptr %2, align 4, !dbg !313
  br label %47, !dbg !313

47:                                               ; preds = %46, %11
  %48 = load i32, ptr %2, align 4, !dbg !314
  ret i32 %48, !dbg !314
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Move(i32 noundef %0, i32 noundef %1) #0 !dbg !315 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !316, !DIExpression(), !317)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !318, !DIExpression(), !319)
  %5 = load i32, ptr %3, align 4, !dbg !320
  %6 = call i32 @Pop(i32 noundef %5), !dbg !321
  %7 = load i32, ptr %4, align 4, !dbg !322
  call void @Push(i32 noundef %6, i32 noundef %7), !dbg !323
  %8 = load i32, ptr @movesdone, align 4, !dbg !324
  %9 = add nsw i32 %8, 1, !dbg !325
  store i32 %9, ptr @movesdone, align 4, !dbg !326
  ret void, !dbg !327
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @tower(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !328 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !331, !DIExpression(), !332)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !333, !DIExpression(), !334)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !335, !DIExpression(), !336)
    #dbg_declare(ptr %7, !337, !DIExpression(), !338)
  %8 = load i32, ptr %6, align 4, !dbg !339
  %9 = icmp eq i32 %8, 1, !dbg !341
  br i1 %9, label %10, label %13, !dbg !341

10:                                               ; preds = %3
  %11 = load i32, ptr %4, align 4, !dbg !342
  %12 = load i32, ptr %5, align 4, !dbg !343
  call void @Move(i32 noundef %11, i32 noundef %12), !dbg !344
  br label %28, !dbg !344

13:                                               ; preds = %3
  %14 = load i32, ptr %4, align 4, !dbg !345
  %15 = sub nsw i32 6, %14, !dbg !347
  %16 = load i32, ptr %5, align 4, !dbg !348
  %17 = sub nsw i32 %15, %16, !dbg !349
  store i32 %17, ptr %7, align 4, !dbg !350
  %18 = load i32, ptr %4, align 4, !dbg !351
  %19 = load i32, ptr %7, align 4, !dbg !352
  %20 = load i32, ptr %6, align 4, !dbg !353
  %21 = sub nsw i32 %20, 1, !dbg !354
  call void @tower(i32 noundef %18, i32 noundef %19, i32 noundef %21), !dbg !355
  %22 = load i32, ptr %4, align 4, !dbg !356
  %23 = load i32, ptr %5, align 4, !dbg !357
  call void @Move(i32 noundef %22, i32 noundef %23), !dbg !358
  %24 = load i32, ptr %7, align 4, !dbg !359
  %25 = load i32, ptr %5, align 4, !dbg !360
  %26 = load i32, ptr %6, align 4, !dbg !361
  %27 = sub nsw i32 %26, 1, !dbg !362
  call void @tower(i32 noundef %24, i32 noundef %25, i32 noundef %27), !dbg !363
  br label %28

28:                                               ; preds = %13, %10
  ret void, !dbg !364
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Towers() #0 !dbg !365 {
  %1 = alloca i32, align 4
    #dbg_declare(ptr %1, !366, !DIExpression(), !367)
  store i32 1, ptr %1, align 4, !dbg !368
  br label %2, !dbg !370

2:                                                ; preds = %12, %0
  %3 = load i32, ptr %1, align 4, !dbg !371
  %4 = icmp sle i32 %3, 18, !dbg !373
  br i1 %4, label %5, label %15, !dbg !374

5:                                                ; preds = %2
  %6 = load i32, ptr %1, align 4, !dbg !375
  %7 = sub nsw i32 %6, 1, !dbg !376
  %8 = load i32, ptr %1, align 4, !dbg !377
  %9 = sext i32 %8 to i64, !dbg !378
  %10 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %9, !dbg !378
  %11 = getelementptr inbounds nuw %struct.element, ptr %10, i32 0, i32 1, !dbg !379
  store i32 %7, ptr %11, align 4, !dbg !380
  br label %12, !dbg !378

12:                                               ; preds = %5
  %13 = load i32, ptr %1, align 4, !dbg !381
  %14 = add nsw i32 %13, 1, !dbg !381
  store i32 %14, ptr %1, align 4, !dbg !381
  br label %2, !dbg !382, !llvm.loop !383

15:                                               ; preds = %2
  store i32 18, ptr @freelist, align 4, !dbg !385
  call void @Init(i32 noundef 1, i32 noundef 14), !dbg !386
  call void @Makenull(i32 noundef 2), !dbg !387
  call void @Makenull(i32 noundef 3), !dbg !388
  store i32 0, ptr @movesdone, align 4, !dbg !389
  call void @tower(i32 noundef 1, i32 noundef 2, i32 noundef 14), !dbg !390
  %16 = load i32, ptr @movesdone, align 4, !dbg !391
  %17 = icmp ne i32 %16, 16383, !dbg !393
  br i1 %17, label %18, label %20, !dbg !393

18:                                               ; preds = %15
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !394
  br label %20, !dbg !394

20:                                               ; preds = %18, %15
  %21 = load i32, ptr @movesdone, align 4, !dbg !395
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %21), !dbg !396
  ret void, !dbg !397
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !398 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !399, !DIExpression(), !400)
  store i32 0, ptr %2, align 4, !dbg !401
  br label %3, !dbg !403

3:                                                ; preds = %7, %0
  %4 = load i32, ptr %2, align 4, !dbg !404
  %5 = icmp slt i32 %4, 100, !dbg !406
  br i1 %5, label %6, label %10, !dbg !407

6:                                                ; preds = %3
  call void @Towers(), !dbg !408
  br label %7, !dbg !408

7:                                                ; preds = %6
  %8 = load i32, ptr %2, align 4, !dbg !409
  %9 = add nsw i32 %8, 1, !dbg !409
  store i32 %9, ptr %2, align 4, !dbg !409
  br label %3, !dbg !410, !llvm.loop !411

10:                                               ; preds = %3
  ret i32 0, !dbg !413
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!139, !140, !141, !142, !143, !144}
!llvm.ident = !{!145}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !138, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Towers.c", directory: ".", checksumkind: CSK_MD5, checksum: "589feb8b8c27137f6ec67a3efc2cb90d")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!7, !13, !18, !20, !22, !27, !32, !35, !37, !0, !39, !44, !47, !55, !58, !65, !67, !69, !74, !76, !78, !81, !83, !85, !87, !92, !94, !99, !103, !105, !107, !112, !114, !116, !118, !127, !129, !134, !136}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 128, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 176, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 22)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 142, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 128, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 16)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 152, type: !15, isLocal: true, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(scope: null, file: !3, line: 180, type: !15, isLocal: true, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !3, line: 209, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 152, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 19)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !3, line: 210, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 32, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 4)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(name: "value", scope: !2, file: !3, line: 81, type: !34, isLocal: false, isDefinition: true)
!34 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(name: "fixed", scope: !2, file: !3, line: 81, type: !34, isLocal: false, isDefinition: true)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(name: "floated", scope: !2, file: !3, line: 81, type: !34, isLocal: false, isDefinition: true)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(name: "permarray", scope: !2, file: !3, line: 87, type: !41, isLocal: false, isDefinition: true)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 352, elements: !42)
!42 = !{!43}
!43 = !DISubrange(count: 11)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "pctr", scope: !2, file: !3, line: 89, type: !46, isLocal: false, isDefinition: true)
!46 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "tree", scope: !2, file: !3, line: 92, type: !49, isLocal: false, isDefinition: true)
!49 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !50, size: 64)
!50 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "node", file: !3, line: 45, size: 192, elements: !51)
!51 = !{!52, !53, !54}
!52 = !DIDerivedType(tag: DW_TAG_member, name: "left", scope: !50, file: !3, line: 46, baseType: !49, size: 64)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "right", scope: !50, file: !3, line: 46, baseType: !49, size: 64, offset: 64)
!54 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !50, file: !3, line: 47, baseType: !5, size: 32, offset: 128)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "stack", scope: !2, file: !3, line: 95, type: !57, isLocal: false, isDefinition: true)
!57 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 128, elements: !30)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(name: "cellspace", scope: !2, file: !3, line: 96, type: !60, isLocal: false, isDefinition: true)
!60 = !DICompositeType(tag: DW_TAG_array_type, baseType: !61, size: 1216, elements: !25)
!61 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "element", file: !3, line: 54, size: 64, elements: !62)
!62 = !{!63, !64}
!63 = !DIDerivedType(tag: DW_TAG_member, name: "discsize", scope: !61, file: !3, line: 55, baseType: !5, size: 32)
!64 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !61, file: !3, line: 56, baseType: !5, size: 32, offset: 32)
!65 = !DIGlobalVariableExpression(var: !66, expr: !DIExpression())
!66 = distinct !DIGlobalVariable(name: "freelist", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(name: "movesdone", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(name: "ima", scope: !2, file: !3, line: 101, type: !71, isLocal: false, isDefinition: true)
!71 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 53792, elements: !72)
!72 = !{!73, !73}
!73 = !DISubrange(count: 41)
!74 = !DIGlobalVariableExpression(var: !75, expr: !DIExpression())
!75 = distinct !DIGlobalVariable(name: "imb", scope: !2, file: !3, line: 101, type: !71, isLocal: false, isDefinition: true)
!76 = !DIGlobalVariableExpression(var: !77, expr: !DIExpression())
!77 = distinct !DIGlobalVariable(name: "imr", scope: !2, file: !3, line: 101, type: !71, isLocal: false, isDefinition: true)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(name: "rma", scope: !2, file: !3, line: 102, type: !80, isLocal: false, isDefinition: true)
!80 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 53792, elements: !72)
!81 = !DIGlobalVariableExpression(var: !82, expr: !DIExpression())
!82 = distinct !DIGlobalVariable(name: "rmb", scope: !2, file: !3, line: 102, type: !80, isLocal: false, isDefinition: true)
!83 = !DIGlobalVariableExpression(var: !84, expr: !DIExpression())
!84 = distinct !DIGlobalVariable(name: "rmr", scope: !2, file: !3, line: 102, type: !80, isLocal: false, isDefinition: true)
!85 = !DIGlobalVariableExpression(var: !86, expr: !DIExpression())
!86 = distinct !DIGlobalVariable(name: "piececount", scope: !2, file: !3, line: 105, type: !57, isLocal: false, isDefinition: true)
!87 = !DIGlobalVariableExpression(var: !88, expr: !DIExpression())
!88 = distinct !DIGlobalVariable(name: "class", scope: !2, file: !3, line: 105, type: !89, isLocal: false, isDefinition: true)
!89 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 416, elements: !90)
!90 = !{!91}
!91 = !DISubrange(count: 13)
!92 = !DIGlobalVariableExpression(var: !93, expr: !DIExpression())
!93 = distinct !DIGlobalVariable(name: "piecemax", scope: !2, file: !3, line: 105, type: !89, isLocal: false, isDefinition: true)
!94 = !DIGlobalVariableExpression(var: !95, expr: !DIExpression())
!95 = distinct !DIGlobalVariable(name: "puzzl", scope: !2, file: !3, line: 106, type: !96, isLocal: false, isDefinition: true)
!96 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 16384, elements: !97)
!97 = !{!98}
!98 = !DISubrange(count: 512)
!99 = !DIGlobalVariableExpression(var: !100, expr: !DIExpression())
!100 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 106, type: !101, isLocal: false, isDefinition: true)
!101 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 212992, elements: !102)
!102 = !{!91, !98}
!103 = !DIGlobalVariableExpression(var: !104, expr: !DIExpression())
!104 = distinct !DIGlobalVariable(name: "n", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!105 = !DIGlobalVariableExpression(var: !106, expr: !DIExpression())
!106 = distinct !DIGlobalVariable(name: "kount", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!107 = !DIGlobalVariableExpression(var: !108, expr: !DIExpression())
!108 = distinct !DIGlobalVariable(name: "sortlist", scope: !2, file: !3, line: 109, type: !109, isLocal: false, isDefinition: true)
!109 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 160032, elements: !110)
!110 = !{!111}
!111 = !DISubrange(count: 5001)
!112 = !DIGlobalVariableExpression(var: !113, expr: !DIExpression())
!113 = distinct !DIGlobalVariable(name: "biggest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!114 = !DIGlobalVariableExpression(var: !115, expr: !DIExpression())
!115 = distinct !DIGlobalVariable(name: "littlest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!116 = !DIGlobalVariableExpression(var: !117, expr: !DIExpression())
!117 = distinct !DIGlobalVariable(name: "top", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!118 = !DIGlobalVariableExpression(var: !119, expr: !DIExpression())
!119 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 112, type: !120, isLocal: false, isDefinition: true)
!120 = !DICompositeType(tag: DW_TAG_array_type, baseType: !121, size: 16448, elements: !125)
!121 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "complex", file: !3, line: 75, size: 64, elements: !122)
!122 = !{!123, !124}
!123 = !DIDerivedType(tag: DW_TAG_member, name: "rp", scope: !121, file: !3, line: 75, baseType: !34, size: 32)
!124 = !DIDerivedType(tag: DW_TAG_member, name: "ip", scope: !121, file: !3, line: 75, baseType: !34, size: 32, offset: 32)
!125 = !{!126}
!126 = !DISubrange(count: 257)
!127 = !DIGlobalVariableExpression(var: !128, expr: !DIExpression())
!128 = distinct !DIGlobalVariable(name: "w", scope: !2, file: !3, line: 112, type: !120, isLocal: false, isDefinition: true)
!129 = !DIGlobalVariableExpression(var: !130, expr: !DIExpression())
!130 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 112, type: !131, isLocal: false, isDefinition: true)
!131 = !DICompositeType(tag: DW_TAG_array_type, baseType: !121, size: 8320, elements: !132)
!132 = !{!133}
!133 = !DISubrange(count: 130)
!134 = !DIGlobalVariableExpression(var: !135, expr: !DIExpression())
!135 = distinct !DIGlobalVariable(name: "zr", scope: !2, file: !3, line: 113, type: !34, isLocal: false, isDefinition: true)
!136 = !DIGlobalVariableExpression(var: !137, expr: !DIExpression())
!137 = distinct !DIGlobalVariable(name: "zi", scope: !2, file: !3, line: 113, type: !34, isLocal: false, isDefinition: true)
!138 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!139 = !{i32 7, !"Dwarf Version", i32 5}
!140 = !{i32 2, !"Debug Info Version", i32 3}
!141 = !{i32 8, !"PIC Level", i32 2}
!142 = !{i32 7, !"PIE Level", i32 2}
!143 = !{i32 7, !"uwtable", i32 2}
!144 = !{i32 7, !"frame-pointer", i32 2}
!145 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!146 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !147, scopeLine: 115, spFlags: DISPFlagDefinition, unit: !2)
!147 = !DISubroutineType(types: !148)
!148 = !{null}
!149 = !DILocation(line: 116, column: 10, scope: !146)
!150 = !DILocation(line: 117, column: 1, scope: !146)
!151 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !152, scopeLine: 119, spFlags: DISPFlagDefinition, unit: !2)
!152 = !DISubroutineType(types: !4)
!153 = !DILocation(line: 120, column: 13, scope: !151)
!154 = !DILocation(line: 120, column: 18, scope: !151)
!155 = !DILocation(line: 120, column: 26, scope: !151)
!156 = !DILocation(line: 120, column: 36, scope: !151)
!157 = !DILocation(line: 120, column: 10, scope: !151)
!158 = !DILocation(line: 121, column: 18, scope: !151)
!159 = !DILocation(line: 121, column: 13, scope: !151)
!160 = !DILocation(line: 121, column: 5, scope: !151)
!161 = distinct !DISubprogram(name: "Error", scope: !3, file: !3, line: 127, type: !162, scopeLine: 127, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!162 = !DISubroutineType(types: !163)
!163 = !{null, !164}
!164 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!165 = !{}
!166 = !DILocalVariable(name: "emsg", arg: 1, scope: !161, file: !3, line: 127, type: !164)
!167 = !DILocation(line: 127, column: 19, scope: !161)
!168 = !DILocation(line: 128, column: 34, scope: !161)
!169 = !DILocation(line: 128, column: 2, scope: !161)
!170 = !DILocation(line: 129, column: 1, scope: !161)
!171 = distinct !DISubprogram(name: "Makenull", scope: !3, file: !3, line: 131, type: !172, scopeLine: 131, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!172 = !DISubroutineType(types: !173)
!173 = !{null, !5}
!174 = !DILocalVariable(name: "s", arg: 1, scope: !171, file: !3, line: 131, type: !5)
!175 = !DILocation(line: 131, column: 20, scope: !171)
!176 = !DILocation(line: 132, column: 8, scope: !171)
!177 = !DILocation(line: 132, column: 2, scope: !171)
!178 = !DILocation(line: 132, column: 10, scope: !171)
!179 = !DILocation(line: 133, column: 1, scope: !171)
!180 = distinct !DISubprogram(name: "Getelement", scope: !3, file: !3, line: 135, type: !152, scopeLine: 135, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!181 = !DILocalVariable(name: "temp", scope: !180, file: !3, line: 136, type: !5)
!182 = !DILocation(line: 136, column: 6, scope: !180)
!183 = !DILocation(line: 137, column: 7, scope: !184)
!184 = distinct !DILexicalBlock(scope: !180, file: !3, line: 137, column: 7)
!185 = !DILocation(line: 137, column: 15, scope: !184)
!186 = !DILocation(line: 138, column: 13, scope: !187)
!187 = distinct !DILexicalBlock(scope: !184, file: !3, line: 137, column: 20)
!188 = !DILocation(line: 138, column: 11, scope: !187)
!189 = !DILocation(line: 139, column: 27, scope: !187)
!190 = !DILocation(line: 139, column: 17, scope: !187)
!191 = !DILocation(line: 139, column: 37, scope: !187)
!192 = !DILocation(line: 139, column: 15, scope: !187)
!193 = !DILocation(line: 140, column: 2, scope: !187)
!194 = !DILocation(line: 142, column: 6, scope: !184)
!195 = !DILocation(line: 143, column: 10, scope: !180)
!196 = !DILocation(line: 143, column: 2, scope: !180)
!197 = distinct !DISubprogram(name: "Push", scope: !3, file: !3, line: 146, type: !198, scopeLine: 146, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!198 = !DISubroutineType(types: !199)
!199 = !{null, !5, !5}
!200 = !DILocalVariable(name: "i", arg: 1, scope: !197, file: !3, line: 146, type: !5)
!201 = !DILocation(line: 146, column: 15, scope: !197)
!202 = !DILocalVariable(name: "s", arg: 2, scope: !197, file: !3, line: 146, type: !5)
!203 = !DILocation(line: 146, column: 22, scope: !197)
!204 = !DILocalVariable(name: "errorfound", scope: !197, file: !3, line: 147, type: !5)
!205 = !DILocation(line: 147, column: 6, scope: !197)
!206 = !DILocalVariable(name: "localel", scope: !197, file: !3, line: 147, type: !5)
!207 = !DILocation(line: 147, column: 18, scope: !197)
!208 = !DILocation(line: 148, column: 12, scope: !197)
!209 = !DILocation(line: 149, column: 13, scope: !210)
!210 = distinct !DILexicalBlock(scope: !197, file: !3, line: 149, column: 7)
!211 = !DILocation(line: 149, column: 7, scope: !210)
!212 = !DILocation(line: 149, column: 16, scope: !210)
!213 = !DILocation(line: 150, column: 24, scope: !214)
!214 = distinct !DILexicalBlock(scope: !210, file: !3, line: 150, column: 8)
!215 = !DILocation(line: 150, column: 18, scope: !214)
!216 = !DILocation(line: 150, column: 8, scope: !214)
!217 = !DILocation(line: 150, column: 28, scope: !214)
!218 = !DILocation(line: 150, column: 38, scope: !214)
!219 = !DILocation(line: 150, column: 36, scope: !214)
!220 = !DILocation(line: 151, column: 14, scope: !221)
!221 = distinct !DILexicalBlock(scope: !214, file: !3, line: 150, column: 42)
!222 = !DILocation(line: 152, column: 4, scope: !221)
!223 = !DILocation(line: 153, column: 3, scope: !221)
!224 = !DILocation(line: 154, column: 9, scope: !225)
!225 = distinct !DILexicalBlock(scope: !197, file: !3, line: 154, column: 7)
!226 = !DILocation(line: 154, column: 7, scope: !225)
!227 = !DILocation(line: 155, column: 11, scope: !228)
!228 = distinct !DILexicalBlock(scope: !225, file: !3, line: 154, column: 22)
!229 = !DILocation(line: 155, column: 10, scope: !228)
!230 = !DILocation(line: 156, column: 33, scope: !228)
!231 = !DILocation(line: 156, column: 27, scope: !228)
!232 = !DILocation(line: 156, column: 13, scope: !228)
!233 = !DILocation(line: 156, column: 3, scope: !228)
!234 = !DILocation(line: 156, column: 22, scope: !228)
!235 = !DILocation(line: 156, column: 26, scope: !228)
!236 = !DILocation(line: 157, column: 12, scope: !228)
!237 = !DILocation(line: 157, column: 9, scope: !228)
!238 = !DILocation(line: 157, column: 3, scope: !228)
!239 = !DILocation(line: 157, column: 11, scope: !228)
!240 = !DILocation(line: 158, column: 31, scope: !228)
!241 = !DILocation(line: 158, column: 13, scope: !228)
!242 = !DILocation(line: 158, column: 3, scope: !228)
!243 = !DILocation(line: 158, column: 22, scope: !228)
!244 = !DILocation(line: 158, column: 30, scope: !228)
!245 = !DILocation(line: 159, column: 2, scope: !228)
!246 = !DILocation(line: 160, column: 1, scope: !197)
!247 = distinct !DISubprogram(name: "Init", scope: !3, file: !3, line: 162, type: !198, scopeLine: 162, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!248 = !DILocalVariable(name: "s", arg: 1, scope: !247, file: !3, line: 162, type: !5)
!249 = !DILocation(line: 162, column: 16, scope: !247)
!250 = !DILocalVariable(name: "n", arg: 2, scope: !247, file: !3, line: 162, type: !5)
!251 = !DILocation(line: 162, column: 23, scope: !247)
!252 = !DILocalVariable(name: "discctr", scope: !247, file: !3, line: 163, type: !5)
!253 = !DILocation(line: 163, column: 6, scope: !247)
!254 = !DILocation(line: 164, column: 11, scope: !247)
!255 = !DILocation(line: 164, column: 2, scope: !247)
!256 = !DILocation(line: 165, column: 18, scope: !257)
!257 = distinct !DILexicalBlock(scope: !247, file: !3, line: 165, column: 2)
!258 = !DILocation(line: 165, column: 16, scope: !257)
!259 = !DILocation(line: 165, column: 8, scope: !257)
!260 = !DILocation(line: 165, column: 21, scope: !261)
!261 = distinct !DILexicalBlock(scope: !257, file: !3, line: 165, column: 2)
!262 = !DILocation(line: 165, column: 29, scope: !261)
!263 = !DILocation(line: 165, column: 2, scope: !257)
!264 = !DILocation(line: 166, column: 11, scope: !261)
!265 = !DILocation(line: 166, column: 19, scope: !261)
!266 = !DILocation(line: 166, column: 6, scope: !261)
!267 = !DILocation(line: 165, column: 42, scope: !261)
!268 = !DILocation(line: 165, column: 2, scope: !261)
!269 = distinct !{!269, !263, !270, !271}
!270 = !DILocation(line: 166, column: 20, scope: !257)
!271 = !{!"llvm.loop.mustprogress"}
!272 = !DILocation(line: 167, column: 1, scope: !247)
!273 = distinct !DISubprogram(name: "Pop", scope: !3, file: !3, line: 169, type: !274, scopeLine: 169, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!274 = !DISubroutineType(types: !275)
!275 = !{!5, !5}
!276 = !DILocalVariable(name: "s", arg: 1, scope: !273, file: !3, line: 169, type: !5)
!277 = !DILocation(line: 169, column: 14, scope: !273)
!278 = !DILocalVariable(name: "temp", scope: !273, file: !3, line: 170, type: !5)
!279 = !DILocation(line: 170, column: 6, scope: !273)
!280 = !DILocalVariable(name: "temp1", scope: !273, file: !3, line: 170, type: !5)
!281 = !DILocation(line: 170, column: 12, scope: !273)
!282 = !DILocation(line: 171, column: 13, scope: !283)
!283 = distinct !DILexicalBlock(scope: !273, file: !3, line: 171, column: 7)
!284 = !DILocation(line: 171, column: 7, scope: !283)
!285 = !DILocation(line: 171, column: 16, scope: !283)
!286 = !DILocation(line: 172, column: 27, scope: !287)
!287 = distinct !DILexicalBlock(scope: !283, file: !3, line: 171, column: 22)
!288 = !DILocation(line: 172, column: 21, scope: !287)
!289 = !DILocation(line: 172, column: 11, scope: !287)
!290 = !DILocation(line: 172, column: 31, scope: !287)
!291 = !DILocation(line: 172, column: 9, scope: !287)
!292 = !DILocation(line: 173, column: 26, scope: !287)
!293 = !DILocation(line: 173, column: 20, scope: !287)
!294 = !DILocation(line: 173, column: 10, scope: !287)
!295 = !DILocation(line: 173, column: 30, scope: !287)
!296 = !DILocation(line: 173, column: 8, scope: !287)
!297 = !DILocation(line: 174, column: 28, scope: !287)
!298 = !DILocation(line: 174, column: 19, scope: !287)
!299 = !DILocation(line: 174, column: 13, scope: !287)
!300 = !DILocation(line: 174, column: 3, scope: !287)
!301 = !DILocation(line: 174, column: 23, scope: !287)
!302 = !DILocation(line: 174, column: 27, scope: !287)
!303 = !DILocation(line: 175, column: 18, scope: !287)
!304 = !DILocation(line: 175, column: 12, scope: !287)
!305 = !DILocation(line: 175, column: 11, scope: !287)
!306 = !DILocation(line: 176, column: 12, scope: !287)
!307 = !DILocation(line: 176, column: 9, scope: !287)
!308 = !DILocation(line: 176, column: 3, scope: !287)
!309 = !DILocation(line: 176, column: 11, scope: !287)
!310 = !DILocation(line: 177, column: 11, scope: !287)
!311 = !DILocation(line: 177, column: 3, scope: !287)
!312 = !DILocation(line: 180, column: 3, scope: !283)
!313 = !DILocation(line: 181, column: 2, scope: !273)
!314 = !DILocation(line: 182, column: 1, scope: !273)
!315 = distinct !DISubprogram(name: "Move", scope: !3, file: !3, line: 184, type: !198, scopeLine: 184, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!316 = !DILocalVariable(name: "s1", arg: 1, scope: !315, file: !3, line: 184, type: !5)
!317 = !DILocation(line: 184, column: 16, scope: !315)
!318 = !DILocalVariable(name: "s2", arg: 2, scope: !315, file: !3, line: 184, type: !5)
!319 = !DILocation(line: 184, column: 24, scope: !315)
!320 = !DILocation(line: 185, column: 11, scope: !315)
!321 = !DILocation(line: 185, column: 7, scope: !315)
!322 = !DILocation(line: 185, column: 15, scope: !315)
!323 = !DILocation(line: 185, column: 2, scope: !315)
!324 = !DILocation(line: 186, column: 12, scope: !315)
!325 = !DILocation(line: 186, column: 21, scope: !315)
!326 = !DILocation(line: 186, column: 11, scope: !315)
!327 = !DILocation(line: 187, column: 1, scope: !315)
!328 = distinct !DISubprogram(name: "tower", scope: !3, file: !3, line: 189, type: !329, scopeLine: 189, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!329 = !DISubroutineType(types: !330)
!330 = !{null, !5, !5, !5}
!331 = !DILocalVariable(name: "i", arg: 1, scope: !328, file: !3, line: 189, type: !5)
!332 = !DILocation(line: 189, column: 16, scope: !328)
!333 = !DILocalVariable(name: "j", arg: 2, scope: !328, file: !3, line: 189, type: !5)
!334 = !DILocation(line: 189, column: 23, scope: !328)
!335 = !DILocalVariable(name: "k", arg: 3, scope: !328, file: !3, line: 189, type: !5)
!336 = !DILocation(line: 189, column: 30, scope: !328)
!337 = !DILocalVariable(name: "other", scope: !328, file: !3, line: 190, type: !5)
!338 = !DILocation(line: 190, column: 6, scope: !328)
!339 = !DILocation(line: 191, column: 7, scope: !340)
!340 = distinct !DILexicalBlock(scope: !328, file: !3, line: 191, column: 7)
!341 = !DILocation(line: 191, column: 8, scope: !340)
!342 = !DILocation(line: 191, column: 19, scope: !340)
!343 = !DILocation(line: 191, column: 21, scope: !340)
!344 = !DILocation(line: 191, column: 14, scope: !340)
!345 = !DILocation(line: 193, column: 14, scope: !346)
!346 = distinct !DILexicalBlock(scope: !340, file: !3, line: 192, column: 7)
!347 = !DILocation(line: 193, column: 13, scope: !346)
!348 = !DILocation(line: 193, column: 16, scope: !346)
!349 = !DILocation(line: 193, column: 15, scope: !346)
!350 = !DILocation(line: 193, column: 11, scope: !346)
!351 = !DILocation(line: 194, column: 12, scope: !346)
!352 = !DILocation(line: 194, column: 14, scope: !346)
!353 = !DILocation(line: 194, column: 20, scope: !346)
!354 = !DILocation(line: 194, column: 21, scope: !346)
!355 = !DILocation(line: 194, column: 6, scope: !346)
!356 = !DILocation(line: 195, column: 11, scope: !346)
!357 = !DILocation(line: 195, column: 13, scope: !346)
!358 = !DILocation(line: 195, column: 6, scope: !346)
!359 = !DILocation(line: 196, column: 12, scope: !346)
!360 = !DILocation(line: 196, column: 18, scope: !346)
!361 = !DILocation(line: 196, column: 20, scope: !346)
!362 = !DILocation(line: 196, column: 21, scope: !346)
!363 = !DILocation(line: 196, column: 6, scope: !346)
!364 = !DILocation(line: 198, column: 1, scope: !328)
!365 = distinct !DISubprogram(name: "Towers", scope: !3, file: !3, line: 200, type: !147, scopeLine: 200, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!366 = !DILocalVariable(name: "i", scope: !365, file: !3, line: 201, type: !5)
!367 = !DILocation(line: 201, column: 9, scope: !365)
!368 = !DILocation(line: 202, column: 12, scope: !369)
!369 = distinct !DILexicalBlock(scope: !365, file: !3, line: 202, column: 5)
!370 = !DILocation(line: 202, column: 11, scope: !369)
!371 = !DILocation(line: 202, column: 16, scope: !372)
!372 = distinct !DILexicalBlock(scope: !369, file: !3, line: 202, column: 5)
!373 = !DILocation(line: 202, column: 18, scope: !372)
!374 = !DILocation(line: 202, column: 5, scope: !369)
!375 = !DILocation(line: 202, column: 55, scope: !372)
!376 = !DILocation(line: 202, column: 56, scope: !372)
!377 = !DILocation(line: 202, column: 47, scope: !372)
!378 = !DILocation(line: 202, column: 37, scope: !372)
!379 = !DILocation(line: 202, column: 50, scope: !372)
!380 = !DILocation(line: 202, column: 54, scope: !372)
!381 = !DILocation(line: 202, column: 32, scope: !372)
!382 = !DILocation(line: 202, column: 5, scope: !372)
!383 = distinct !{!383, !374, !384, !271}
!384 = !DILocation(line: 202, column: 57, scope: !369)
!385 = !DILocation(line: 203, column: 13, scope: !365)
!386 = !DILocation(line: 204, column: 5, scope: !365)
!387 = !DILocation(line: 205, column: 5, scope: !365)
!388 = !DILocation(line: 206, column: 5, scope: !365)
!389 = !DILocation(line: 207, column: 14, scope: !365)
!390 = !DILocation(line: 208, column: 5, scope: !365)
!391 = !DILocation(line: 209, column: 10, scope: !392)
!392 = distinct !DILexicalBlock(scope: !365, file: !3, line: 209, column: 10)
!393 = !DILocation(line: 209, column: 20, scope: !392)
!394 = !DILocation(line: 209, column: 31, scope: !392)
!395 = !DILocation(line: 210, column: 18, scope: !365)
!396 = !DILocation(line: 210, column: 3, scope: !365)
!397 = !DILocation(line: 211, column: 1, scope: !365)
!398 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 213, type: !152, scopeLine: 214, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !165)
!399 = !DILocalVariable(name: "i", scope: !398, file: !3, line: 215, type: !5)
!400 = !DILocation(line: 215, column: 6, scope: !398)
!401 = !DILocation(line: 216, column: 9, scope: !402)
!402 = distinct !DILexicalBlock(scope: !398, file: !3, line: 216, column: 2)
!403 = !DILocation(line: 216, column: 7, scope: !402)
!404 = !DILocation(line: 216, column: 14, scope: !405)
!405 = distinct !DILexicalBlock(scope: !402, file: !3, line: 216, column: 2)
!406 = !DILocation(line: 216, column: 16, scope: !405)
!407 = !DILocation(line: 216, column: 2, scope: !402)
!408 = !DILocation(line: 216, column: 28, scope: !405)
!409 = !DILocation(line: 216, column: 24, scope: !405)
!410 = !DILocation(line: 216, column: 2, scope: !405)
!411 = distinct !{!411, !407, !412, !271}
!412 = !DILocation(line: 216, column: 35, scope: !402)
!413 = !DILocation(line: 217, column: 2, scope: !398)
