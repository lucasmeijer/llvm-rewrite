; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Towers.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local void @Initrand() #0 !dbg !150 {
  store i64 74755, ptr @seed, align 8, !dbg !153, !tbaa !154
  ret void, !dbg !156
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !157 {
  %1 = load i64, ptr @seed, align 8, !dbg !159, !tbaa !154
  %2 = mul nsw i64 %1, 1309, !dbg !160
  %3 = add nsw i64 %2, 13849, !dbg !161
  %4 = and i64 %3, 65535, !dbg !162
  store i64 %4, ptr @seed, align 8, !dbg !163, !tbaa !154
  %5 = load i64, ptr @seed, align 8, !dbg !164, !tbaa !154
  %6 = trunc i64 %5 to i32, !dbg !165
  ret i32 %6, !dbg !166
}

; Function Attrs: nounwind uwtable
define dso_local void @Error(ptr noundef %0) #0 !dbg !167 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !173
    #dbg_declare(ptr %2, !172, !DIExpression(), !176)
  %3 = load ptr, ptr %2, align 8, !dbg !177, !tbaa !173
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %3), !dbg !178
  ret void, !dbg !179
}

declare !dbg !180 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local void @Makenull(i32 noundef %0) #0 !dbg !187 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !192
    #dbg_declare(ptr %2, !191, !DIExpression(), !193)
  %3 = load i32, ptr %2, align 4, !dbg !194, !tbaa !192
  %4 = sext i32 %3 to i64, !dbg !195
  %5 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %4, !dbg !195
  store i32 0, ptr %5, align 4, !dbg !196, !tbaa !192
  ret void, !dbg !197
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Getelement() #0 !dbg !198 {
  %1 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !201
    #dbg_declare(ptr %1, !200, !DIExpression(), !202)
  store i32 0, ptr %1, align 4, !dbg !203, !tbaa !192
  %2 = load i32, ptr @freelist, align 4, !dbg !204, !tbaa !192
  %3 = icmp sgt i32 %2, 0, !dbg !206
  br i1 %3, label %4, label %11, !dbg !207

4:                                                ; preds = %0
  %5 = load i32, ptr @freelist, align 4, !dbg !208, !tbaa !192
  store i32 %5, ptr %1, align 4, !dbg !210, !tbaa !192
  %6 = load i32, ptr @freelist, align 4, !dbg !211, !tbaa !192
  %7 = sext i32 %6 to i64, !dbg !212
  %8 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %7, !dbg !212
  %9 = getelementptr inbounds nuw %struct.element, ptr %8, i32 0, i32 1, !dbg !213
  %10 = load i32, ptr %9, align 4, !dbg !214, !tbaa !215
  store i32 %10, ptr @freelist, align 4, !dbg !217, !tbaa !192
  br label %12, !dbg !218

11:                                               ; preds = %0
  call void @Error(ptr noundef @.str.1), !dbg !219
  br label %12

12:                                               ; preds = %11, %4
  %13 = load i32, ptr %1, align 4, !dbg !220, !tbaa !192
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !221
  ret i32 %13, !dbg !222
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nounwind uwtable
define dso_local void @Push(i32 noundef %0, i32 noundef %1) #0 !dbg !223 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !192
    #dbg_declare(ptr %3, !227, !DIExpression(), !231)
  store i32 %1, ptr %4, align 4, !tbaa !192
    #dbg_declare(ptr %4, !228, !DIExpression(), !232)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !233
    #dbg_declare(ptr %5, !229, !DIExpression(), !234)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !233
    #dbg_declare(ptr %6, !230, !DIExpression(), !235)
  store i32 0, ptr %5, align 4, !dbg !236, !tbaa !192
  %7 = load i32, ptr %4, align 4, !dbg !237, !tbaa !192
  %8 = sext i32 %7 to i64, !dbg !239
  %9 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %8, !dbg !239
  %10 = load i32, ptr %9, align 4, !dbg !239, !tbaa !192
  %11 = icmp sgt i32 %10, 0, !dbg !240
  br i1 %11, label %12, label %25, !dbg !241

12:                                               ; preds = %2
  %13 = load i32, ptr %4, align 4, !dbg !242, !tbaa !192
  %14 = sext i32 %13 to i64, !dbg !244
  %15 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %14, !dbg !244
  %16 = load i32, ptr %15, align 4, !dbg !244, !tbaa !192
  %17 = sext i32 %16 to i64, !dbg !245
  %18 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %17, !dbg !245
  %19 = getelementptr inbounds nuw %struct.element, ptr %18, i32 0, i32 0, !dbg !246
  %20 = load i32, ptr %19, align 8, !dbg !246, !tbaa !247
  %21 = load i32, ptr %3, align 4, !dbg !248, !tbaa !192
  %22 = icmp sle i32 %20, %21, !dbg !249
  br i1 %22, label %23, label %24, !dbg !250

23:                                               ; preds = %12
  store i32 1, ptr %5, align 4, !dbg !251, !tbaa !192
  call void @Error(ptr noundef @.str.2), !dbg !253
  br label %24, !dbg !254

24:                                               ; preds = %23, %12
  br label %25, !dbg !248

25:                                               ; preds = %24, %2
  %26 = load i32, ptr %5, align 4, !dbg !255, !tbaa !192
  %27 = icmp ne i32 %26, 0, !dbg !257
  br i1 %27, label %47, label %28, !dbg !258

28:                                               ; preds = %25
  %29 = call i32 @Getelement(), !dbg !259
  store i32 %29, ptr %6, align 4, !dbg !261, !tbaa !192
  %30 = load i32, ptr %4, align 4, !dbg !262, !tbaa !192
  %31 = sext i32 %30 to i64, !dbg !263
  %32 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %31, !dbg !263
  %33 = load i32, ptr %32, align 4, !dbg !264, !tbaa !192
  %34 = load i32, ptr %6, align 4, !dbg !265, !tbaa !192
  %35 = sext i32 %34 to i64, !dbg !266
  %36 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %35, !dbg !266
  %37 = getelementptr inbounds nuw %struct.element, ptr %36, i32 0, i32 1, !dbg !267
  store i32 %33, ptr %37, align 4, !dbg !268, !tbaa !215
  %38 = load i32, ptr %6, align 4, !dbg !269, !tbaa !192
  %39 = load i32, ptr %4, align 4, !dbg !270, !tbaa !192
  %40 = sext i32 %39 to i64, !dbg !271
  %41 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %40, !dbg !271
  store i32 %38, ptr %41, align 4, !dbg !272, !tbaa !192
  %42 = load i32, ptr %3, align 4, !dbg !273, !tbaa !192
  %43 = load i32, ptr %6, align 4, !dbg !274, !tbaa !192
  %44 = sext i32 %43 to i64, !dbg !275
  %45 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %44, !dbg !275
  %46 = getelementptr inbounds nuw %struct.element, ptr %45, i32 0, i32 0, !dbg !276
  store i32 %42, ptr %46, align 8, !dbg !277, !tbaa !247
  br label %47, !dbg !278

47:                                               ; preds = %28, %25
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !279
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !279
  ret void, !dbg !280
}

; Function Attrs: nounwind uwtable
define dso_local void @Init(i32 noundef %0, i32 noundef %1) #0 !dbg !281 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !192
    #dbg_declare(ptr %3, !283, !DIExpression(), !286)
  store i32 %1, ptr %4, align 4, !tbaa !192
    #dbg_declare(ptr %4, !284, !DIExpression(), !287)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !288
    #dbg_declare(ptr %5, !285, !DIExpression(), !289)
  %6 = load i32, ptr %3, align 4, !dbg !290, !tbaa !192
  call void @Makenull(i32 noundef %6), !dbg !291
  %7 = load i32, ptr %4, align 4, !dbg !292, !tbaa !192
  store i32 %7, ptr %5, align 4, !dbg !294, !tbaa !192
  br label %8, !dbg !295

8:                                                ; preds = %14, %2
  %9 = load i32, ptr %5, align 4, !dbg !296, !tbaa !192
  %10 = icmp sge i32 %9, 1, !dbg !298
  br i1 %10, label %11, label %17, !dbg !299

11:                                               ; preds = %8
  %12 = load i32, ptr %5, align 4, !dbg !300, !tbaa !192
  %13 = load i32, ptr %3, align 4, !dbg !301, !tbaa !192
  call void @Push(i32 noundef %12, i32 noundef %13), !dbg !302
  br label %14, !dbg !303

14:                                               ; preds = %11
  %15 = load i32, ptr %5, align 4, !dbg !304, !tbaa !192
  %16 = add nsw i32 %15, -1, !dbg !305
  store i32 %16, ptr %5, align 4, !dbg !306, !tbaa !192
  br label %8, !dbg !307, !llvm.loop !308

17:                                               ; preds = %8
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !312
  ret void, !dbg !313
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Pop(i32 noundef %0) #0 !dbg !314 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !192
    #dbg_declare(ptr %3, !318, !DIExpression(), !321)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !322
    #dbg_declare(ptr %4, !319, !DIExpression(), !323)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !322
    #dbg_declare(ptr %5, !320, !DIExpression(), !324)
  %7 = load i32, ptr %3, align 4, !dbg !325, !tbaa !192
  %8 = sext i32 %7 to i64, !dbg !327
  %9 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %8, !dbg !327
  %10 = load i32, ptr %9, align 4, !dbg !327, !tbaa !192
  %11 = icmp sgt i32 %10, 0, !dbg !328
  br i1 %11, label %12, label %46, !dbg !329

12:                                               ; preds = %1
  %13 = load i32, ptr %3, align 4, !dbg !330, !tbaa !192
  %14 = sext i32 %13 to i64, !dbg !332
  %15 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %14, !dbg !332
  %16 = load i32, ptr %15, align 4, !dbg !332, !tbaa !192
  %17 = sext i32 %16 to i64, !dbg !333
  %18 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %17, !dbg !333
  %19 = getelementptr inbounds nuw %struct.element, ptr %18, i32 0, i32 0, !dbg !334
  %20 = load i32, ptr %19, align 8, !dbg !335, !tbaa !247
  store i32 %20, ptr %5, align 4, !dbg !336, !tbaa !192
  %21 = load i32, ptr %3, align 4, !dbg !337, !tbaa !192
  %22 = sext i32 %21 to i64, !dbg !338
  %23 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %22, !dbg !338
  %24 = load i32, ptr %23, align 4, !dbg !338, !tbaa !192
  %25 = sext i32 %24 to i64, !dbg !339
  %26 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %25, !dbg !339
  %27 = getelementptr inbounds nuw %struct.element, ptr %26, i32 0, i32 1, !dbg !340
  %28 = load i32, ptr %27, align 4, !dbg !341, !tbaa !215
  store i32 %28, ptr %4, align 4, !dbg !342, !tbaa !192
  %29 = load i32, ptr @freelist, align 4, !dbg !343, !tbaa !192
  %30 = load i32, ptr %3, align 4, !dbg !344, !tbaa !192
  %31 = sext i32 %30 to i64, !dbg !345
  %32 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %31, !dbg !345
  %33 = load i32, ptr %32, align 4, !dbg !345, !tbaa !192
  %34 = sext i32 %33 to i64, !dbg !346
  %35 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %34, !dbg !346
  %36 = getelementptr inbounds nuw %struct.element, ptr %35, i32 0, i32 1, !dbg !347
  store i32 %29, ptr %36, align 4, !dbg !348, !tbaa !215
  %37 = load i32, ptr %3, align 4, !dbg !349, !tbaa !192
  %38 = sext i32 %37 to i64, !dbg !350
  %39 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %38, !dbg !350
  %40 = load i32, ptr %39, align 4, !dbg !351, !tbaa !192
  store i32 %40, ptr @freelist, align 4, !dbg !352, !tbaa !192
  %41 = load i32, ptr %4, align 4, !dbg !353, !tbaa !192
  %42 = load i32, ptr %3, align 4, !dbg !354, !tbaa !192
  %43 = sext i32 %42 to i64, !dbg !355
  %44 = getelementptr inbounds [4 x i32], ptr @stack, i64 0, i64 %43, !dbg !355
  store i32 %41, ptr %44, align 4, !dbg !356, !tbaa !192
  %45 = load i32, ptr %5, align 4, !dbg !357, !tbaa !192
  store i32 %45, ptr %2, align 4, !dbg !358
  store i32 1, ptr %6, align 4
  br label %48, !dbg !358

46:                                               ; preds = %1
  call void @Error(ptr noundef @.str.3), !dbg !359
  br label %47

47:                                               ; preds = %46
  store i32 0, ptr %2, align 4, !dbg !360
  store i32 1, ptr %6, align 4
  br label %48, !dbg !360

48:                                               ; preds = %47, %12
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !361
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !361
  %49 = load i32, ptr %2, align 4, !dbg !362
  ret i32 %49, !dbg !363
}

; Function Attrs: nounwind uwtable
define dso_local void @Move(i32 noundef %0, i32 noundef %1) #0 !dbg !364 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !192
    #dbg_declare(ptr %3, !366, !DIExpression(), !368)
  store i32 %1, ptr %4, align 4, !tbaa !192
    #dbg_declare(ptr %4, !367, !DIExpression(), !369)
  %5 = load i32, ptr %3, align 4, !dbg !370, !tbaa !192
  %6 = call i32 @Pop(i32 noundef %5), !dbg !371
  %7 = load i32, ptr %4, align 4, !dbg !372, !tbaa !192
  call void @Push(i32 noundef %6, i32 noundef %7), !dbg !373
  %8 = load i32, ptr @movesdone, align 4, !dbg !374, !tbaa !192
  %9 = add nsw i32 %8, 1, !dbg !375
  store i32 %9, ptr @movesdone, align 4, !dbg !376, !tbaa !192
  ret void, !dbg !377
}

; Function Attrs: nounwind uwtable
define dso_local void @tower(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !378 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !192
    #dbg_declare(ptr %4, !382, !DIExpression(), !386)
  store i32 %1, ptr %5, align 4, !tbaa !192
    #dbg_declare(ptr %5, !383, !DIExpression(), !387)
  store i32 %2, ptr %6, align 4, !tbaa !192
    #dbg_declare(ptr %6, !384, !DIExpression(), !388)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !389
    #dbg_declare(ptr %7, !385, !DIExpression(), !390)
  %8 = load i32, ptr %6, align 4, !dbg !391, !tbaa !192
  %9 = icmp eq i32 %8, 1, !dbg !393
  br i1 %9, label %10, label %13, !dbg !394

10:                                               ; preds = %3
  %11 = load i32, ptr %4, align 4, !dbg !395, !tbaa !192
  %12 = load i32, ptr %5, align 4, !dbg !396, !tbaa !192
  call void @Move(i32 noundef %11, i32 noundef %12), !dbg !397
  br label %28, !dbg !397

13:                                               ; preds = %3
  %14 = load i32, ptr %4, align 4, !dbg !398, !tbaa !192
  %15 = sub nsw i32 6, %14, !dbg !400
  %16 = load i32, ptr %5, align 4, !dbg !401, !tbaa !192
  %17 = sub nsw i32 %15, %16, !dbg !402
  store i32 %17, ptr %7, align 4, !dbg !403, !tbaa !192
  %18 = load i32, ptr %4, align 4, !dbg !404, !tbaa !192
  %19 = load i32, ptr %7, align 4, !dbg !405, !tbaa !192
  %20 = load i32, ptr %6, align 4, !dbg !406, !tbaa !192
  %21 = sub nsw i32 %20, 1, !dbg !407
  call void @tower(i32 noundef %18, i32 noundef %19, i32 noundef %21), !dbg !408
  %22 = load i32, ptr %4, align 4, !dbg !409, !tbaa !192
  %23 = load i32, ptr %5, align 4, !dbg !410, !tbaa !192
  call void @Move(i32 noundef %22, i32 noundef %23), !dbg !411
  %24 = load i32, ptr %7, align 4, !dbg !412, !tbaa !192
  %25 = load i32, ptr %5, align 4, !dbg !413, !tbaa !192
  %26 = load i32, ptr %6, align 4, !dbg !414, !tbaa !192
  %27 = sub nsw i32 %26, 1, !dbg !415
  call void @tower(i32 noundef %24, i32 noundef %25, i32 noundef %27), !dbg !416
  br label %28

28:                                               ; preds = %13, %10
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !417
  ret void, !dbg !418
}

; Function Attrs: nounwind uwtable
define dso_local void @Towers() #0 !dbg !419 {
  %1 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !422
    #dbg_declare(ptr %1, !421, !DIExpression(), !423)
  store i32 1, ptr %1, align 4, !dbg !424, !tbaa !192
  br label %2, !dbg !426

2:                                                ; preds = %12, %0
  %3 = load i32, ptr %1, align 4, !dbg !427, !tbaa !192
  %4 = icmp sle i32 %3, 18, !dbg !429
  br i1 %4, label %5, label %15, !dbg !430

5:                                                ; preds = %2
  %6 = load i32, ptr %1, align 4, !dbg !431, !tbaa !192
  %7 = sub nsw i32 %6, 1, !dbg !432
  %8 = load i32, ptr %1, align 4, !dbg !433, !tbaa !192
  %9 = sext i32 %8 to i64, !dbg !434
  %10 = getelementptr inbounds [19 x %struct.element], ptr @cellspace, i64 0, i64 %9, !dbg !434
  %11 = getelementptr inbounds nuw %struct.element, ptr %10, i32 0, i32 1, !dbg !435
  store i32 %7, ptr %11, align 4, !dbg !436, !tbaa !215
  br label %12, !dbg !437

12:                                               ; preds = %5
  %13 = load i32, ptr %1, align 4, !dbg !438, !tbaa !192
  %14 = add nsw i32 %13, 1, !dbg !439
  store i32 %14, ptr %1, align 4, !dbg !440, !tbaa !192
  br label %2, !dbg !441, !llvm.loop !442

15:                                               ; preds = %2
  store i32 18, ptr @freelist, align 4, !dbg !445, !tbaa !192
  call void @Init(i32 noundef 1, i32 noundef 14), !dbg !446
  call void @Makenull(i32 noundef 2), !dbg !447
  call void @Makenull(i32 noundef 3), !dbg !448
  store i32 0, ptr @movesdone, align 4, !dbg !449, !tbaa !192
  call void @tower(i32 noundef 1, i32 noundef 2, i32 noundef 14), !dbg !450
  %16 = load i32, ptr @movesdone, align 4, !dbg !451, !tbaa !192
  %17 = icmp ne i32 %16, 16383, !dbg !453
  br i1 %17, label %18, label %20, !dbg !454

18:                                               ; preds = %15
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !455
  br label %20, !dbg !455

20:                                               ; preds = %18, %15
  %21 = load i32, ptr @movesdone, align 4, !dbg !456, !tbaa !192
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %21), !dbg !457
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !458
  ret void, !dbg !459
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !460 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !463
    #dbg_declare(ptr %2, !462, !DIExpression(), !464)
  store i32 0, ptr %2, align 4, !dbg !465, !tbaa !192
  br label %3, !dbg !467

3:                                                ; preds = %7, %0
  %4 = load i32, ptr %2, align 4, !dbg !468, !tbaa !192
  %5 = icmp slt i32 %4, 100, !dbg !470
  br i1 %5, label %6, label %10, !dbg !471

6:                                                ; preds = %3
  call void @Towers(), !dbg !472
  br label %7, !dbg !473

7:                                                ; preds = %6
  %8 = load i32, ptr %2, align 4, !dbg !474, !tbaa !192
  %9 = add nsw i32 %8, 1, !dbg !475
  store i32 %9, ptr %2, align 4, !dbg !476, !tbaa !192
  br label %3, !dbg !477, !llvm.loop !478

10:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !481
  ret i32 0, !dbg !482
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!139, !140, !141, !142, !143}
!llvm.ident = !{!144}
!llvm.errno.tbaa = !{!145}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !138, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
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
!144 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!145 = !{!146, !147, i64 0}
!146 = !{!"__libc_errno", !147, i64 0}
!147 = !{!"int", !148, i64 0}
!148 = !{!"omnipotent char", !149, i64 0}
!149 = !{!"Simple C/C++ TBAA"}
!150 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !151, scopeLine: 115, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!151 = !DISubroutineType(types: !152)
!152 = !{null}
!153 = !DILocation(line: 116, column: 10, scope: !150, atomGroup: 1, atomRank: 1)
!154 = !{!155, !155, i64 0}
!155 = !{!"long", !148, i64 0}
!156 = !DILocation(line: 117, column: 1, scope: !150, atomGroup: 2, atomRank: 1)
!157 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !158, scopeLine: 119, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!158 = !DISubroutineType(types: !4)
!159 = !DILocation(line: 120, column: 13, scope: !157)
!160 = !DILocation(line: 120, column: 18, scope: !157)
!161 = !DILocation(line: 120, column: 26, scope: !157)
!162 = !DILocation(line: 120, column: 36, scope: !157, atomGroup: 1, atomRank: 2)
!163 = !DILocation(line: 120, column: 10, scope: !157, atomGroup: 1, atomRank: 1)
!164 = !DILocation(line: 121, column: 18, scope: !157, atomGroup: 2, atomRank: 3)
!165 = !DILocation(line: 121, column: 13, scope: !157, atomGroup: 2, atomRank: 2)
!166 = !DILocation(line: 121, column: 5, scope: !157, atomGroup: 2, atomRank: 1)
!167 = distinct !DISubprogram(name: "Error", scope: !3, file: !3, line: 127, type: !168, scopeLine: 127, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !171, keyInstructions: true)
!168 = !DISubroutineType(types: !169)
!169 = !{null, !170}
!170 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!171 = !{!172}
!172 = !DILocalVariable(name: "emsg", arg: 1, scope: !167, file: !3, line: 127, type: !170)
!173 = !{!174, !174, i64 0}
!174 = !{!"p1 omnipotent char", !175, i64 0}
!175 = !{!"any pointer", !148, i64 0}
!176 = !DILocation(line: 127, column: 19, scope: !167)
!177 = !DILocation(line: 128, column: 34, scope: !167)
!178 = !DILocation(line: 128, column: 2, scope: !167)
!179 = !DILocation(line: 129, column: 1, scope: !167, atomGroup: 1, atomRank: 1)
!180 = !DISubprogram(name: "printf", scope: !181, file: !181, line: 370, type: !182, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!181 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!182 = !DISubroutineType(types: !183)
!183 = !{!5, !184, null}
!184 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !185)
!185 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !186, size: 64)
!186 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
!187 = distinct !DISubprogram(name: "Makenull", scope: !3, file: !3, line: 131, type: !188, scopeLine: 131, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !190, keyInstructions: true)
!188 = !DISubroutineType(types: !189)
!189 = !{null, !5}
!190 = !{!191}
!191 = !DILocalVariable(name: "s", arg: 1, scope: !187, file: !3, line: 131, type: !5)
!192 = !{!147, !147, i64 0}
!193 = !DILocation(line: 131, column: 20, scope: !187)
!194 = !DILocation(line: 132, column: 8, scope: !187)
!195 = !DILocation(line: 132, column: 2, scope: !187)
!196 = !DILocation(line: 132, column: 10, scope: !187, atomGroup: 1, atomRank: 1)
!197 = !DILocation(line: 133, column: 1, scope: !187, atomGroup: 2, atomRank: 1)
!198 = distinct !DISubprogram(name: "Getelement", scope: !3, file: !3, line: 135, type: !158, scopeLine: 135, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !199, keyInstructions: true)
!199 = !{!200}
!200 = !DILocalVariable(name: "temp", scope: !198, file: !3, line: 136, type: !5)
!201 = !DILocation(line: 136, column: 2, scope: !198)
!202 = !DILocation(line: 136, column: 6, scope: !198)
!203 = !DILocation(line: 136, column: 6, scope: !198, atomGroup: 1, atomRank: 1)
!204 = !DILocation(line: 137, column: 7, scope: !205)
!205 = distinct !DILexicalBlock(scope: !198, file: !3, line: 137, column: 7)
!206 = !DILocation(line: 137, column: 15, scope: !205, atomGroup: 2, atomRank: 2)
!207 = !DILocation(line: 137, column: 15, scope: !205, atomGroup: 2, atomRank: 1)
!208 = !DILocation(line: 138, column: 13, scope: !209, atomGroup: 3, atomRank: 2)
!209 = distinct !DILexicalBlock(scope: !205, file: !3, line: 137, column: 20)
!210 = !DILocation(line: 138, column: 11, scope: !209, atomGroup: 3, atomRank: 1)
!211 = !DILocation(line: 139, column: 27, scope: !209)
!212 = !DILocation(line: 139, column: 17, scope: !209)
!213 = !DILocation(line: 139, column: 37, scope: !209)
!214 = !DILocation(line: 139, column: 37, scope: !209, atomGroup: 4, atomRank: 2)
!215 = !{!216, !147, i64 4}
!216 = !{!"element", !147, i64 0, !147, i64 4}
!217 = !DILocation(line: 139, column: 15, scope: !209, atomGroup: 4, atomRank: 1)
!218 = !DILocation(line: 140, column: 2, scope: !209)
!219 = !DILocation(line: 142, column: 6, scope: !205)
!220 = !DILocation(line: 143, column: 10, scope: !198, atomGroup: 6, atomRank: 2)
!221 = !DILocation(line: 144, column: 1, scope: !198)
!222 = !DILocation(line: 143, column: 2, scope: !198, atomGroup: 6, atomRank: 1)
!223 = distinct !DISubprogram(name: "Push", scope: !3, file: !3, line: 146, type: !224, scopeLine: 146, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !226, keyInstructions: true)
!224 = !DISubroutineType(types: !225)
!225 = !{null, !5, !5}
!226 = !{!227, !228, !229, !230}
!227 = !DILocalVariable(name: "i", arg: 1, scope: !223, file: !3, line: 146, type: !5)
!228 = !DILocalVariable(name: "s", arg: 2, scope: !223, file: !3, line: 146, type: !5)
!229 = !DILocalVariable(name: "errorfound", scope: !223, file: !3, line: 147, type: !5)
!230 = !DILocalVariable(name: "localel", scope: !223, file: !3, line: 147, type: !5)
!231 = !DILocation(line: 146, column: 15, scope: !223)
!232 = !DILocation(line: 146, column: 22, scope: !223)
!233 = !DILocation(line: 147, column: 2, scope: !223)
!234 = !DILocation(line: 147, column: 6, scope: !223)
!235 = !DILocation(line: 147, column: 18, scope: !223)
!236 = !DILocation(line: 148, column: 12, scope: !223, atomGroup: 1, atomRank: 1)
!237 = !DILocation(line: 149, column: 13, scope: !238)
!238 = distinct !DILexicalBlock(scope: !223, file: !3, line: 149, column: 7)
!239 = !DILocation(line: 149, column: 7, scope: !238)
!240 = !DILocation(line: 149, column: 16, scope: !238, atomGroup: 2, atomRank: 2)
!241 = !DILocation(line: 149, column: 16, scope: !238, atomGroup: 2, atomRank: 1)
!242 = !DILocation(line: 150, column: 24, scope: !243)
!243 = distinct !DILexicalBlock(scope: !238, file: !3, line: 150, column: 8)
!244 = !DILocation(line: 150, column: 18, scope: !243)
!245 = !DILocation(line: 150, column: 8, scope: !243)
!246 = !DILocation(line: 150, column: 28, scope: !243)
!247 = !{!216, !147, i64 0}
!248 = !DILocation(line: 150, column: 38, scope: !243)
!249 = !DILocation(line: 150, column: 36, scope: !243, atomGroup: 3, atomRank: 2)
!250 = !DILocation(line: 150, column: 36, scope: !243, atomGroup: 3, atomRank: 1)
!251 = !DILocation(line: 151, column: 14, scope: !252, atomGroup: 4, atomRank: 1)
!252 = distinct !DILexicalBlock(scope: !243, file: !3, line: 150, column: 42)
!253 = !DILocation(line: 152, column: 4, scope: !252)
!254 = !DILocation(line: 153, column: 3, scope: !252)
!255 = !DILocation(line: 154, column: 9, scope: !256)
!256 = distinct !DILexicalBlock(scope: !223, file: !3, line: 154, column: 7)
!257 = !DILocation(line: 154, column: 9, scope: !256, atomGroup: 5, atomRank: 2)
!258 = !DILocation(line: 154, column: 7, scope: !256, atomGroup: 5, atomRank: 1)
!259 = !DILocation(line: 155, column: 11, scope: !260, atomGroup: 6, atomRank: 2)
!260 = distinct !DILexicalBlock(scope: !256, file: !3, line: 154, column: 22)
!261 = !DILocation(line: 155, column: 10, scope: !260, atomGroup: 6, atomRank: 1)
!262 = !DILocation(line: 156, column: 33, scope: !260)
!263 = !DILocation(line: 156, column: 27, scope: !260)
!264 = !DILocation(line: 156, column: 27, scope: !260, atomGroup: 7, atomRank: 2)
!265 = !DILocation(line: 156, column: 13, scope: !260)
!266 = !DILocation(line: 156, column: 3, scope: !260)
!267 = !DILocation(line: 156, column: 22, scope: !260)
!268 = !DILocation(line: 156, column: 26, scope: !260, atomGroup: 7, atomRank: 1)
!269 = !DILocation(line: 157, column: 12, scope: !260, atomGroup: 8, atomRank: 2)
!270 = !DILocation(line: 157, column: 9, scope: !260)
!271 = !DILocation(line: 157, column: 3, scope: !260)
!272 = !DILocation(line: 157, column: 11, scope: !260, atomGroup: 8, atomRank: 1)
!273 = !DILocation(line: 158, column: 31, scope: !260, atomGroup: 9, atomRank: 2)
!274 = !DILocation(line: 158, column: 13, scope: !260)
!275 = !DILocation(line: 158, column: 3, scope: !260)
!276 = !DILocation(line: 158, column: 22, scope: !260)
!277 = !DILocation(line: 158, column: 30, scope: !260, atomGroup: 9, atomRank: 1)
!278 = !DILocation(line: 159, column: 2, scope: !260)
!279 = !DILocation(line: 160, column: 1, scope: !223)
!280 = !DILocation(line: 160, column: 1, scope: !223, atomGroup: 10, atomRank: 1)
!281 = distinct !DISubprogram(name: "Init", scope: !3, file: !3, line: 162, type: !224, scopeLine: 162, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !282, keyInstructions: true)
!282 = !{!283, !284, !285}
!283 = !DILocalVariable(name: "s", arg: 1, scope: !281, file: !3, line: 162, type: !5)
!284 = !DILocalVariable(name: "n", arg: 2, scope: !281, file: !3, line: 162, type: !5)
!285 = !DILocalVariable(name: "discctr", scope: !281, file: !3, line: 163, type: !5)
!286 = !DILocation(line: 162, column: 16, scope: !281)
!287 = !DILocation(line: 162, column: 23, scope: !281)
!288 = !DILocation(line: 163, column: 2, scope: !281)
!289 = !DILocation(line: 163, column: 6, scope: !281)
!290 = !DILocation(line: 164, column: 11, scope: !281)
!291 = !DILocation(line: 164, column: 2, scope: !281)
!292 = !DILocation(line: 165, column: 18, scope: !293, atomGroup: 1, atomRank: 2)
!293 = distinct !DILexicalBlock(scope: !281, file: !3, line: 165, column: 2)
!294 = !DILocation(line: 165, column: 16, scope: !293, atomGroup: 1, atomRank: 1)
!295 = !DILocation(line: 165, column: 8, scope: !293)
!296 = !DILocation(line: 165, column: 21, scope: !297)
!297 = distinct !DILexicalBlock(scope: !293, file: !3, line: 165, column: 2)
!298 = !DILocation(line: 165, column: 29, scope: !297, atomGroup: 2, atomRank: 1)
!299 = !DILocation(line: 165, column: 2, scope: !293, atomGroup: 3, atomRank: 1)
!300 = !DILocation(line: 166, column: 11, scope: !297)
!301 = !DILocation(line: 166, column: 19, scope: !297)
!302 = !DILocation(line: 166, column: 6, scope: !297)
!303 = !DILocation(line: 166, column: 6, scope: !297, atomGroup: 5, atomRank: 1)
!304 = !DILocation(line: 165, column: 42, scope: !297)
!305 = !DILocation(line: 165, column: 42, scope: !297, atomGroup: 4, atomRank: 2)
!306 = !DILocation(line: 165, column: 42, scope: !297, atomGroup: 4, atomRank: 1)
!307 = !DILocation(line: 165, column: 2, scope: !297)
!308 = distinct !{!308, !309, !310, !311}
!309 = !DILocation(line: 165, column: 2, scope: !293)
!310 = !DILocation(line: 166, column: 20, scope: !293)
!311 = !{!"llvm.loop.mustprogress"}
!312 = !DILocation(line: 167, column: 1, scope: !281)
!313 = !DILocation(line: 167, column: 1, scope: !281, atomGroup: 6, atomRank: 1)
!314 = distinct !DISubprogram(name: "Pop", scope: !3, file: !3, line: 169, type: !315, scopeLine: 169, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !317, keyInstructions: true)
!315 = !DISubroutineType(types: !316)
!316 = !{!5, !5}
!317 = !{!318, !319, !320}
!318 = !DILocalVariable(name: "s", arg: 1, scope: !314, file: !3, line: 169, type: !5)
!319 = !DILocalVariable(name: "temp", scope: !314, file: !3, line: 170, type: !5)
!320 = !DILocalVariable(name: "temp1", scope: !314, file: !3, line: 170, type: !5)
!321 = !DILocation(line: 169, column: 14, scope: !314)
!322 = !DILocation(line: 170, column: 2, scope: !314)
!323 = !DILocation(line: 170, column: 6, scope: !314)
!324 = !DILocation(line: 170, column: 12, scope: !314)
!325 = !DILocation(line: 171, column: 13, scope: !326)
!326 = distinct !DILexicalBlock(scope: !314, file: !3, line: 171, column: 7)
!327 = !DILocation(line: 171, column: 7, scope: !326)
!328 = !DILocation(line: 171, column: 16, scope: !326, atomGroup: 1, atomRank: 2)
!329 = !DILocation(line: 171, column: 16, scope: !326, atomGroup: 1, atomRank: 1)
!330 = !DILocation(line: 172, column: 27, scope: !331)
!331 = distinct !DILexicalBlock(scope: !326, file: !3, line: 171, column: 22)
!332 = !DILocation(line: 172, column: 21, scope: !331)
!333 = !DILocation(line: 172, column: 11, scope: !331)
!334 = !DILocation(line: 172, column: 31, scope: !331)
!335 = !DILocation(line: 172, column: 31, scope: !331, atomGroup: 2, atomRank: 2)
!336 = !DILocation(line: 172, column: 9, scope: !331, atomGroup: 2, atomRank: 1)
!337 = !DILocation(line: 173, column: 26, scope: !331)
!338 = !DILocation(line: 173, column: 20, scope: !331)
!339 = !DILocation(line: 173, column: 10, scope: !331)
!340 = !DILocation(line: 173, column: 30, scope: !331)
!341 = !DILocation(line: 173, column: 30, scope: !331, atomGroup: 3, atomRank: 2)
!342 = !DILocation(line: 173, column: 8, scope: !331, atomGroup: 3, atomRank: 1)
!343 = !DILocation(line: 174, column: 28, scope: !331, atomGroup: 4, atomRank: 2)
!344 = !DILocation(line: 174, column: 19, scope: !331)
!345 = !DILocation(line: 174, column: 13, scope: !331)
!346 = !DILocation(line: 174, column: 3, scope: !331)
!347 = !DILocation(line: 174, column: 23, scope: !331)
!348 = !DILocation(line: 174, column: 27, scope: !331, atomGroup: 4, atomRank: 1)
!349 = !DILocation(line: 175, column: 18, scope: !331)
!350 = !DILocation(line: 175, column: 12, scope: !331)
!351 = !DILocation(line: 175, column: 12, scope: !331, atomGroup: 5, atomRank: 2)
!352 = !DILocation(line: 175, column: 11, scope: !331, atomGroup: 5, atomRank: 1)
!353 = !DILocation(line: 176, column: 12, scope: !331, atomGroup: 6, atomRank: 2)
!354 = !DILocation(line: 176, column: 9, scope: !331)
!355 = !DILocation(line: 176, column: 3, scope: !331)
!356 = !DILocation(line: 176, column: 11, scope: !331, atomGroup: 6, atomRank: 1)
!357 = !DILocation(line: 177, column: 11, scope: !331, atomGroup: 7, atomRank: 2)
!358 = !DILocation(line: 177, column: 3, scope: !331, atomGroup: 7, atomRank: 1)
!359 = !DILocation(line: 180, column: 3, scope: !326)
!360 = !DILocation(line: 181, column: 2, scope: !314, atomGroup: 8, atomRank: 1)
!361 = !DILocation(line: 182, column: 1, scope: !314)
!362 = !DILocation(line: 182, column: 1, scope: !314, atomGroup: 9, atomRank: 2)
!363 = !DILocation(line: 182, column: 1, scope: !314, atomGroup: 9, atomRank: 1)
!364 = distinct !DISubprogram(name: "Move", scope: !3, file: !3, line: 184, type: !224, scopeLine: 184, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !365, keyInstructions: true)
!365 = !{!366, !367}
!366 = !DILocalVariable(name: "s1", arg: 1, scope: !364, file: !3, line: 184, type: !5)
!367 = !DILocalVariable(name: "s2", arg: 2, scope: !364, file: !3, line: 184, type: !5)
!368 = !DILocation(line: 184, column: 16, scope: !364)
!369 = !DILocation(line: 184, column: 24, scope: !364)
!370 = !DILocation(line: 185, column: 11, scope: !364)
!371 = !DILocation(line: 185, column: 7, scope: !364)
!372 = !DILocation(line: 185, column: 15, scope: !364)
!373 = !DILocation(line: 185, column: 2, scope: !364)
!374 = !DILocation(line: 186, column: 12, scope: !364)
!375 = !DILocation(line: 186, column: 21, scope: !364, atomGroup: 1, atomRank: 2)
!376 = !DILocation(line: 186, column: 11, scope: !364, atomGroup: 1, atomRank: 1)
!377 = !DILocation(line: 187, column: 1, scope: !364, atomGroup: 2, atomRank: 1)
!378 = distinct !DISubprogram(name: "tower", scope: !3, file: !3, line: 189, type: !379, scopeLine: 189, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !381, keyInstructions: true)
!379 = !DISubroutineType(types: !380)
!380 = !{null, !5, !5, !5}
!381 = !{!382, !383, !384, !385}
!382 = !DILocalVariable(name: "i", arg: 1, scope: !378, file: !3, line: 189, type: !5)
!383 = !DILocalVariable(name: "j", arg: 2, scope: !378, file: !3, line: 189, type: !5)
!384 = !DILocalVariable(name: "k", arg: 3, scope: !378, file: !3, line: 189, type: !5)
!385 = !DILocalVariable(name: "other", scope: !378, file: !3, line: 190, type: !5)
!386 = !DILocation(line: 189, column: 16, scope: !378)
!387 = !DILocation(line: 189, column: 23, scope: !378)
!388 = !DILocation(line: 189, column: 30, scope: !378)
!389 = !DILocation(line: 190, column: 2, scope: !378)
!390 = !DILocation(line: 190, column: 6, scope: !378)
!391 = !DILocation(line: 191, column: 7, scope: !392)
!392 = distinct !DILexicalBlock(scope: !378, file: !3, line: 191, column: 7)
!393 = !DILocation(line: 191, column: 8, scope: !392, atomGroup: 1, atomRank: 2)
!394 = !DILocation(line: 191, column: 8, scope: !392, atomGroup: 1, atomRank: 1)
!395 = !DILocation(line: 191, column: 19, scope: !392)
!396 = !DILocation(line: 191, column: 21, scope: !392)
!397 = !DILocation(line: 191, column: 14, scope: !392)
!398 = !DILocation(line: 193, column: 14, scope: !399)
!399 = distinct !DILexicalBlock(scope: !392, file: !3, line: 192, column: 7)
!400 = !DILocation(line: 193, column: 13, scope: !399)
!401 = !DILocation(line: 193, column: 16, scope: !399)
!402 = !DILocation(line: 193, column: 15, scope: !399, atomGroup: 2, atomRank: 2)
!403 = !DILocation(line: 193, column: 11, scope: !399, atomGroup: 2, atomRank: 1)
!404 = !DILocation(line: 194, column: 12, scope: !399)
!405 = !DILocation(line: 194, column: 14, scope: !399)
!406 = !DILocation(line: 194, column: 20, scope: !399)
!407 = !DILocation(line: 194, column: 21, scope: !399)
!408 = !DILocation(line: 194, column: 6, scope: !399)
!409 = !DILocation(line: 195, column: 11, scope: !399)
!410 = !DILocation(line: 195, column: 13, scope: !399)
!411 = !DILocation(line: 195, column: 6, scope: !399)
!412 = !DILocation(line: 196, column: 12, scope: !399)
!413 = !DILocation(line: 196, column: 18, scope: !399)
!414 = !DILocation(line: 196, column: 20, scope: !399)
!415 = !DILocation(line: 196, column: 21, scope: !399)
!416 = !DILocation(line: 196, column: 6, scope: !399)
!417 = !DILocation(line: 198, column: 1, scope: !378)
!418 = !DILocation(line: 198, column: 1, scope: !378, atomGroup: 3, atomRank: 1)
!419 = distinct !DISubprogram(name: "Towers", scope: !3, file: !3, line: 200, type: !151, scopeLine: 200, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !420, keyInstructions: true)
!420 = !{!421}
!421 = !DILocalVariable(name: "i", scope: !419, file: !3, line: 201, type: !5)
!422 = !DILocation(line: 201, column: 5, scope: !419)
!423 = !DILocation(line: 201, column: 9, scope: !419)
!424 = !DILocation(line: 202, column: 12, scope: !425, atomGroup: 1, atomRank: 1)
!425 = distinct !DILexicalBlock(scope: !419, file: !3, line: 202, column: 5)
!426 = !DILocation(line: 202, column: 11, scope: !425)
!427 = !DILocation(line: 202, column: 16, scope: !428)
!428 = distinct !DILexicalBlock(scope: !425, file: !3, line: 202, column: 5)
!429 = !DILocation(line: 202, column: 18, scope: !428, atomGroup: 2, atomRank: 1)
!430 = !DILocation(line: 202, column: 5, scope: !425, atomGroup: 3, atomRank: 1)
!431 = !DILocation(line: 202, column: 55, scope: !428)
!432 = !DILocation(line: 202, column: 56, scope: !428, atomGroup: 4, atomRank: 2)
!433 = !DILocation(line: 202, column: 47, scope: !428)
!434 = !DILocation(line: 202, column: 37, scope: !428)
!435 = !DILocation(line: 202, column: 50, scope: !428)
!436 = !DILocation(line: 202, column: 54, scope: !428, atomGroup: 4, atomRank: 1)
!437 = !DILocation(line: 202, column: 37, scope: !428, atomGroup: 6, atomRank: 1)
!438 = !DILocation(line: 202, column: 32, scope: !428)
!439 = !DILocation(line: 202, column: 32, scope: !428, atomGroup: 5, atomRank: 2)
!440 = !DILocation(line: 202, column: 32, scope: !428, atomGroup: 5, atomRank: 1)
!441 = !DILocation(line: 202, column: 5, scope: !428)
!442 = distinct !{!442, !443, !444, !311}
!443 = !DILocation(line: 202, column: 5, scope: !425)
!444 = !DILocation(line: 202, column: 57, scope: !425)
!445 = !DILocation(line: 203, column: 13, scope: !419, atomGroup: 7, atomRank: 1)
!446 = !DILocation(line: 204, column: 5, scope: !419)
!447 = !DILocation(line: 205, column: 5, scope: !419)
!448 = !DILocation(line: 206, column: 5, scope: !419)
!449 = !DILocation(line: 207, column: 14, scope: !419, atomGroup: 8, atomRank: 1)
!450 = !DILocation(line: 208, column: 5, scope: !419)
!451 = !DILocation(line: 209, column: 10, scope: !452)
!452 = distinct !DILexicalBlock(scope: !419, file: !3, line: 209, column: 10)
!453 = !DILocation(line: 209, column: 20, scope: !452, atomGroup: 9, atomRank: 2)
!454 = !DILocation(line: 209, column: 20, scope: !452, atomGroup: 9, atomRank: 1)
!455 = !DILocation(line: 209, column: 31, scope: !452)
!456 = !DILocation(line: 210, column: 18, scope: !419)
!457 = !DILocation(line: 210, column: 3, scope: !419)
!458 = !DILocation(line: 211, column: 1, scope: !419)
!459 = !DILocation(line: 211, column: 1, scope: !419, atomGroup: 10, atomRank: 1)
!460 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 213, type: !158, scopeLine: 214, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !461, keyInstructions: true)
!461 = !{!462}
!462 = !DILocalVariable(name: "i", scope: !460, file: !3, line: 215, type: !5)
!463 = !DILocation(line: 215, column: 2, scope: !460)
!464 = !DILocation(line: 215, column: 6, scope: !460)
!465 = !DILocation(line: 216, column: 9, scope: !466, atomGroup: 1, atomRank: 1)
!466 = distinct !DILexicalBlock(scope: !460, file: !3, line: 216, column: 2)
!467 = !DILocation(line: 216, column: 7, scope: !466)
!468 = !DILocation(line: 216, column: 14, scope: !469)
!469 = distinct !DILexicalBlock(scope: !466, file: !3, line: 216, column: 2)
!470 = !DILocation(line: 216, column: 16, scope: !469, atomGroup: 2, atomRank: 1)
!471 = !DILocation(line: 216, column: 2, scope: !466, atomGroup: 3, atomRank: 1)
!472 = !DILocation(line: 216, column: 28, scope: !469)
!473 = !DILocation(line: 216, column: 28, scope: !469, atomGroup: 5, atomRank: 1)
!474 = !DILocation(line: 216, column: 24, scope: !469)
!475 = !DILocation(line: 216, column: 24, scope: !469, atomGroup: 4, atomRank: 2)
!476 = !DILocation(line: 216, column: 24, scope: !469, atomGroup: 4, atomRank: 1)
!477 = !DILocation(line: 216, column: 2, scope: !469)
!478 = distinct !{!478, !479, !480, !311}
!479 = !DILocation(line: 216, column: 2, scope: !466)
!480 = !DILocation(line: 216, column: 35, scope: !466)
!481 = !DILocation(line: 218, column: 1, scope: !460)
!482 = !DILocation(line: 217, column: 2, scope: !460, atomGroup: 7, atomRank: 1)
