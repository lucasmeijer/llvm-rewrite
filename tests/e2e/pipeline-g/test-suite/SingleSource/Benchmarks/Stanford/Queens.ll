; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Queens.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Queens.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Queens.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.element = type { i32, i32 }
%struct.complex = type { float, float }

@seed = dso_local global i64 0, align 8, !dbg !0
@.str = private unnamed_addr constant [19 x i8] c" Error in Queens.\0A\00", align 1, !dbg !7
@.str.1 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !13
@value = dso_local global float 0.000000e+00, align 4, !dbg !18
@fixed = dso_local global float 0.000000e+00, align 4, !dbg !21
@floated = dso_local global float 0.000000e+00, align 4, !dbg !23
@permarray = dso_local global [11 x i32] zeroinitializer, align 16, !dbg !25
@pctr = dso_local global i32 0, align 4, !dbg !30
@tree = dso_local global ptr null, align 8, !dbg !33
@stack = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !41
@cellspace = dso_local global [19 x %struct.element] zeroinitializer, align 16, !dbg !44
@freelist = dso_local global i32 0, align 4, !dbg !51
@movesdone = dso_local global i32 0, align 4, !dbg !53
@ima = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !55
@imb = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !60
@imr = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !62
@rma = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !64
@rmb = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !67
@rmr = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !69
@piececount = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !71
@class = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !73
@piecemax = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !78
@puzzl = dso_local global [512 x i32] zeroinitializer, align 16, !dbg !80
@p = dso_local global [13 x [512 x i32]] zeroinitializer, align 16, !dbg !85
@n = dso_local global i32 0, align 4, !dbg !89
@kount = dso_local global i32 0, align 4, !dbg !91
@sortlist = dso_local global [5001 x i32] zeroinitializer, align 16, !dbg !93
@biggest = dso_local global i32 0, align 4, !dbg !98
@littlest = dso_local global i32 0, align 4, !dbg !100
@top = dso_local global i32 0, align 4, !dbg !102
@z = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !104
@w = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !113
@e = dso_local global [130 x %struct.complex] zeroinitializer, align 16, !dbg !115
@zr = dso_local global float 0.000000e+00, align 4, !dbg !120
@zi = dso_local global float 0.000000e+00, align 4, !dbg !122

; Function Attrs: nounwind uwtable
define dso_local void @Initrand() #0 !dbg !136 {
  store i64 74755, ptr @seed, align 8, !dbg !139, !tbaa !140
  ret void, !dbg !142
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !143 {
  %1 = load i64, ptr @seed, align 8, !dbg !145, !tbaa !140
  %2 = mul nsw i64 %1, 1309, !dbg !146
  %3 = add nsw i64 %2, 13849, !dbg !147
  %4 = and i64 %3, 65535, !dbg !148
  store i64 %4, ptr @seed, align 8, !dbg !149, !tbaa !140
  %5 = load i64, ptr @seed, align 8, !dbg !150, !tbaa !140
  %6 = trunc i64 %5 to i32, !dbg !151
  ret i32 %6, !dbg !152
}

; Function Attrs: nounwind uwtable
define dso_local void @Try(i32 noundef %0, ptr noundef %1, ptr noundef %2, ptr noundef %3, ptr noundef %4, ptr noundef %5) #0 !dbg !153 {
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca ptr, align 8
  %12 = alloca ptr, align 8
  %13 = alloca i32, align 4
  store i32 %0, ptr %7, align 4, !tbaa !165
    #dbg_declare(ptr %7, !158, !DIExpression(), !166)
  store ptr %1, ptr %8, align 8, !tbaa !167
    #dbg_declare(ptr %8, !159, !DIExpression(), !170)
  store ptr %2, ptr %9, align 8, !tbaa !167
    #dbg_declare(ptr %9, !160, !DIExpression(), !171)
  store ptr %3, ptr %10, align 8, !tbaa !167
    #dbg_declare(ptr %10, !161, !DIExpression(), !172)
  store ptr %4, ptr %11, align 8, !tbaa !167
    #dbg_declare(ptr %11, !162, !DIExpression(), !173)
  store ptr %5, ptr %12, align 8, !tbaa !167
    #dbg_declare(ptr %12, !163, !DIExpression(), !174)
  call void @llvm.lifetime.start.p0(ptr %13) #3, !dbg !175
    #dbg_declare(ptr %13, !164, !DIExpression(), !176)
  store i32 0, ptr %13, align 4, !dbg !177, !tbaa !165
  %14 = load ptr, ptr %8, align 8, !dbg !178, !tbaa !167
  store i32 0, ptr %14, align 4, !dbg !179, !tbaa !165
  br label %15, !dbg !180

15:                                               ; preds = %111, %6
  %16 = load ptr, ptr %8, align 8, !dbg !181, !tbaa !167
  %17 = load i32, ptr %16, align 4, !dbg !182, !tbaa !165
  %18 = icmp ne i32 %17, 0, !dbg !183
  br i1 %18, label %22, label %19, !dbg !184

19:                                               ; preds = %15
  %20 = load i32, ptr %13, align 4, !dbg !185, !tbaa !165
  %21 = icmp ne i32 %20, 8, !dbg !186
  br label %22

22:                                               ; preds = %19, %15
  %23 = phi i1 [ false, %15 ], [ %21, %19 ], !dbg !187
  br i1 %23, label %24, label %112, !dbg !188

24:                                               ; preds = %22
  %25 = load i32, ptr %13, align 4, !dbg !189, !tbaa !165
  %26 = add nsw i32 %25, 1, !dbg !191
  store i32 %26, ptr %13, align 4, !dbg !192, !tbaa !165
  %27 = load ptr, ptr %8, align 8, !dbg !193, !tbaa !167
  store i32 0, ptr %27, align 4, !dbg !194, !tbaa !165
  %28 = load ptr, ptr %10, align 8, !dbg !195, !tbaa !167
  %29 = load i32, ptr %13, align 4, !dbg !197, !tbaa !165
  %30 = sext i32 %29 to i64, !dbg !195
  %31 = getelementptr inbounds i32, ptr %28, i64 %30, !dbg !195
  %32 = load i32, ptr %31, align 4, !dbg !195, !tbaa !165
  %33 = icmp ne i32 %32, 0, !dbg !198
  br i1 %33, label %34, label %111, !dbg !199

34:                                               ; preds = %24
  %35 = load ptr, ptr %9, align 8, !dbg !200, !tbaa !167
  %36 = load i32, ptr %7, align 4, !dbg !201, !tbaa !165
  %37 = load i32, ptr %13, align 4, !dbg !202, !tbaa !165
  %38 = add nsw i32 %36, %37, !dbg !203
  %39 = sext i32 %38 to i64, !dbg !200
  %40 = getelementptr inbounds i32, ptr %35, i64 %39, !dbg !200
  %41 = load i32, ptr %40, align 4, !dbg !200, !tbaa !165
  %42 = icmp ne i32 %41, 0, !dbg !204
  br i1 %42, label %43, label %111, !dbg !205

43:                                               ; preds = %34
  %44 = load ptr, ptr %11, align 8, !dbg !206, !tbaa !167
  %45 = load i32, ptr %7, align 4, !dbg !207, !tbaa !165
  %46 = load i32, ptr %13, align 4, !dbg !208, !tbaa !165
  %47 = sub nsw i32 %45, %46, !dbg !209
  %48 = add nsw i32 %47, 7, !dbg !210
  %49 = sext i32 %48 to i64, !dbg !206
  %50 = getelementptr inbounds i32, ptr %44, i64 %49, !dbg !206
  %51 = load i32, ptr %50, align 4, !dbg !206, !tbaa !165
  %52 = icmp ne i32 %51, 0, !dbg !211
  br i1 %52, label %53, label %111, !dbg !212

53:                                               ; preds = %43
  %54 = load i32, ptr %13, align 4, !dbg !213, !tbaa !165
  %55 = load ptr, ptr %12, align 8, !dbg !215, !tbaa !167
  %56 = load i32, ptr %7, align 4, !dbg !216, !tbaa !165
  %57 = sext i32 %56 to i64, !dbg !215
  %58 = getelementptr inbounds i32, ptr %55, i64 %57, !dbg !215
  store i32 %54, ptr %58, align 4, !dbg !217, !tbaa !165
  %59 = load ptr, ptr %10, align 8, !dbg !218, !tbaa !167
  %60 = load i32, ptr %13, align 4, !dbg !219, !tbaa !165
  %61 = sext i32 %60 to i64, !dbg !218
  %62 = getelementptr inbounds i32, ptr %59, i64 %61, !dbg !218
  store i32 0, ptr %62, align 4, !dbg !220, !tbaa !165
  %63 = load ptr, ptr %9, align 8, !dbg !221, !tbaa !167
  %64 = load i32, ptr %7, align 4, !dbg !222, !tbaa !165
  %65 = load i32, ptr %13, align 4, !dbg !223, !tbaa !165
  %66 = add nsw i32 %64, %65, !dbg !224
  %67 = sext i32 %66 to i64, !dbg !221
  %68 = getelementptr inbounds i32, ptr %63, i64 %67, !dbg !221
  store i32 0, ptr %68, align 4, !dbg !225, !tbaa !165
  %69 = load ptr, ptr %11, align 8, !dbg !226, !tbaa !167
  %70 = load i32, ptr %7, align 4, !dbg !227, !tbaa !165
  %71 = load i32, ptr %13, align 4, !dbg !228, !tbaa !165
  %72 = sub nsw i32 %70, %71, !dbg !229
  %73 = add nsw i32 %72, 7, !dbg !230
  %74 = sext i32 %73 to i64, !dbg !226
  %75 = getelementptr inbounds i32, ptr %69, i64 %74, !dbg !226
  store i32 0, ptr %75, align 4, !dbg !231, !tbaa !165
  %76 = load i32, ptr %7, align 4, !dbg !232, !tbaa !165
  %77 = icmp slt i32 %76, 8, !dbg !234
  br i1 %77, label %78, label %108, !dbg !235

78:                                               ; preds = %53
  %79 = load i32, ptr %7, align 4, !dbg !236, !tbaa !165
  %80 = add nsw i32 %79, 1, !dbg !238
  %81 = load ptr, ptr %8, align 8, !dbg !239, !tbaa !167
  %82 = load ptr, ptr %9, align 8, !dbg !240, !tbaa !167
  %83 = load ptr, ptr %10, align 8, !dbg !241, !tbaa !167
  %84 = load ptr, ptr %11, align 8, !dbg !242, !tbaa !167
  %85 = load ptr, ptr %12, align 8, !dbg !243, !tbaa !167
  call void @Try(i32 noundef %80, ptr noundef %81, ptr noundef %82, ptr noundef %83, ptr noundef %84, ptr noundef %85), !dbg !244
  %86 = load ptr, ptr %8, align 8, !dbg !245, !tbaa !167
  %87 = load i32, ptr %86, align 4, !dbg !247, !tbaa !165
  %88 = icmp ne i32 %87, 0, !dbg !248
  br i1 %88, label %107, label %89, !dbg !249

89:                                               ; preds = %78
  %90 = load ptr, ptr %10, align 8, !dbg !250, !tbaa !167
  %91 = load i32, ptr %13, align 4, !dbg !252, !tbaa !165
  %92 = sext i32 %91 to i64, !dbg !250
  %93 = getelementptr inbounds i32, ptr %90, i64 %92, !dbg !250
  store i32 1, ptr %93, align 4, !dbg !253, !tbaa !165
  %94 = load ptr, ptr %9, align 8, !dbg !254, !tbaa !167
  %95 = load i32, ptr %7, align 4, !dbg !255, !tbaa !165
  %96 = load i32, ptr %13, align 4, !dbg !256, !tbaa !165
  %97 = add nsw i32 %95, %96, !dbg !257
  %98 = sext i32 %97 to i64, !dbg !254
  %99 = getelementptr inbounds i32, ptr %94, i64 %98, !dbg !254
  store i32 1, ptr %99, align 4, !dbg !258, !tbaa !165
  %100 = load ptr, ptr %11, align 8, !dbg !259, !tbaa !167
  %101 = load i32, ptr %7, align 4, !dbg !260, !tbaa !165
  %102 = load i32, ptr %13, align 4, !dbg !261, !tbaa !165
  %103 = sub nsw i32 %101, %102, !dbg !262
  %104 = add nsw i32 %103, 7, !dbg !263
  %105 = sext i32 %104 to i64, !dbg !259
  %106 = getelementptr inbounds i32, ptr %100, i64 %105, !dbg !259
  store i32 1, ptr %106, align 4, !dbg !264, !tbaa !165
  br label %107, !dbg !265

107:                                              ; preds = %89, %78
  br label %110, !dbg !266

108:                                              ; preds = %53
  %109 = load ptr, ptr %8, align 8, !dbg !267, !tbaa !167
  store i32 1, ptr %109, align 4, !dbg !268, !tbaa !165
  br label %110

110:                                              ; preds = %108, %107
  br label %111, !dbg !269

111:                                              ; preds = %110, %43, %34, %24
  br label %15, !dbg !180, !llvm.loop !270

112:                                              ; preds = %22
  call void @llvm.lifetime.end.p0(ptr %13) #3, !dbg !273
  ret void, !dbg !274
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @Doit() #0 !dbg !275 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca [9 x i32], align 16
  %4 = alloca [17 x i32], align 16
  %5 = alloca [15 x i32], align 16
  %6 = alloca [9 x i32], align 16
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !292
    #dbg_declare(ptr %1, !277, !DIExpression(), !293)
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !292
    #dbg_declare(ptr %2, !278, !DIExpression(), !294)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !295
    #dbg_declare(ptr %3, !279, !DIExpression(), !296)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !295
    #dbg_declare(ptr %4, !283, !DIExpression(), !297)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !295
    #dbg_declare(ptr %5, !287, !DIExpression(), !298)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !295
    #dbg_declare(ptr %6, !291, !DIExpression(), !299)
  store i32 -7, ptr %1, align 4, !dbg !300, !tbaa !165
  br label %7, !dbg !301

7:                                                ; preds = %35, %0
  %8 = load i32, ptr %1, align 4, !dbg !302, !tbaa !165
  %9 = icmp sle i32 %8, 16, !dbg !303
  br i1 %9, label %10, label %38, !dbg !304

10:                                               ; preds = %7
  %11 = load i32, ptr %1, align 4, !dbg !305, !tbaa !165
  %12 = icmp sge i32 %11, 1, !dbg !308
  br i1 %12, label %13, label %20, !dbg !309

13:                                               ; preds = %10
  %14 = load i32, ptr %1, align 4, !dbg !310, !tbaa !165
  %15 = icmp sle i32 %14, 8, !dbg !311
  br i1 %15, label %16, label %20, !dbg !312

16:                                               ; preds = %13
  %17 = load i32, ptr %1, align 4, !dbg !313, !tbaa !165
  %18 = sext i32 %17 to i64, !dbg !314
  %19 = getelementptr inbounds [9 x i32], ptr %3, i64 0, i64 %18, !dbg !314
  store i32 1, ptr %19, align 4, !dbg !315, !tbaa !165
  br label %20, !dbg !314

20:                                               ; preds = %16, %13, %10
  %21 = load i32, ptr %1, align 4, !dbg !316, !tbaa !165
  %22 = icmp sge i32 %21, 2, !dbg !318
  br i1 %22, label %23, label %27, !dbg !319

23:                                               ; preds = %20
  %24 = load i32, ptr %1, align 4, !dbg !320, !tbaa !165
  %25 = sext i32 %24 to i64, !dbg !321
  %26 = getelementptr inbounds [17 x i32], ptr %4, i64 0, i64 %25, !dbg !321
  store i32 1, ptr %26, align 4, !dbg !322, !tbaa !165
  br label %27, !dbg !321

27:                                               ; preds = %23, %20
  %28 = load i32, ptr %1, align 4, !dbg !323, !tbaa !165
  %29 = icmp sle i32 %28, 7, !dbg !325
  br i1 %29, label %30, label %35, !dbg !326

30:                                               ; preds = %27
  %31 = load i32, ptr %1, align 4, !dbg !327, !tbaa !165
  %32 = add nsw i32 %31, 7, !dbg !328
  %33 = sext i32 %32 to i64, !dbg !329
  %34 = getelementptr inbounds [15 x i32], ptr %5, i64 0, i64 %33, !dbg !329
  store i32 1, ptr %34, align 4, !dbg !330, !tbaa !165
  br label %35, !dbg !329

35:                                               ; preds = %30, %27
  %36 = load i32, ptr %1, align 4, !dbg !331, !tbaa !165
  %37 = add nsw i32 %36, 1, !dbg !332
  store i32 %37, ptr %1, align 4, !dbg !333, !tbaa !165
  br label %7, !dbg !301, !llvm.loop !334

38:                                               ; preds = %7
  %39 = getelementptr inbounds [17 x i32], ptr %4, i64 0, i64 0, !dbg !336
  %40 = getelementptr inbounds [9 x i32], ptr %3, i64 0, i64 0, !dbg !337
  %41 = getelementptr inbounds [15 x i32], ptr %5, i64 0, i64 0, !dbg !338
  %42 = getelementptr inbounds [9 x i32], ptr %6, i64 0, i64 0, !dbg !339
  call void @Try(i32 noundef 1, ptr noundef %2, ptr noundef %39, ptr noundef %40, ptr noundef %41, ptr noundef %42), !dbg !340
  %43 = load i32, ptr %2, align 4, !dbg !341, !tbaa !165
  %44 = icmp ne i32 %43, 0, !dbg !343
  br i1 %44, label %47, label %45, !dbg !344

45:                                               ; preds = %38
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !345
  br label %47, !dbg !345

47:                                               ; preds = %45, %38
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !346
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !346
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !346
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !346
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !346
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !346
  ret void, !dbg !347
}

declare !dbg !348 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define dso_local void @Queens(i32 noundef %0) #0 !dbg !355 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !165
    #dbg_declare(ptr %2, !359, !DIExpression(), !361)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !362
    #dbg_declare(ptr %3, !360, !DIExpression(), !363)
  store i32 1, ptr %3, align 4, !dbg !364, !tbaa !165
  br label %4, !dbg !366

4:                                                ; preds = %8, %1
  %5 = load i32, ptr %3, align 4, !dbg !367, !tbaa !165
  %6 = icmp sle i32 %5, 50, !dbg !369
  br i1 %6, label %7, label %11, !dbg !370

7:                                                ; preds = %4
  call void @Doit(), !dbg !371
  br label %8, !dbg !372

8:                                                ; preds = %7
  %9 = load i32, ptr %3, align 4, !dbg !373, !tbaa !165
  %10 = add nsw i32 %9, 1, !dbg !374
  store i32 %10, ptr %3, align 4, !dbg !375, !tbaa !165
  br label %4, !dbg !376, !llvm.loop !377

11:                                               ; preds = %4
  %12 = load i32, ptr %2, align 4, !dbg !380, !tbaa !165
  %13 = add nsw i32 %12, 1, !dbg !381
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %13), !dbg !382
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !383
  ret void, !dbg !384
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !385 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !388
    #dbg_declare(ptr %2, !387, !DIExpression(), !389)
  store i32 0, ptr %2, align 4, !dbg !390, !tbaa !165
  br label %3, !dbg !392

3:                                                ; preds = %8, %0
  %4 = load i32, ptr %2, align 4, !dbg !393, !tbaa !165
  %5 = icmp slt i32 %4, 100, !dbg !395
  br i1 %5, label %6, label %11, !dbg !396

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !397, !tbaa !165
  call void @Queens(i32 noundef %7), !dbg !398
  br label %8, !dbg !399

8:                                                ; preds = %6
  %9 = load i32, ptr %2, align 4, !dbg !400, !tbaa !165
  %10 = add nsw i32 %9, 1, !dbg !401
  store i32 %10, ptr %2, align 4, !dbg !402, !tbaa !165
  br label %3, !dbg !403, !llvm.loop !404

11:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !407
  ret i32 0, !dbg !408
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!125, !126, !127, !128, !129}
!llvm.ident = !{!130}
!llvm.errno.tbaa = !{!131}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !124, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Queens.c", directory: ".", checksumkind: CSK_MD5, checksum: "920b0dd809a190a67ca55e3d201ec3b5")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!7, !13, !18, !21, !23, !0, !25, !30, !33, !41, !44, !51, !53, !55, !60, !62, !64, !67, !69, !71, !73, !78, !80, !85, !89, !91, !93, !98, !100, !102, !104, !113, !115, !120, !122}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 174, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 152, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 19)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 180, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 32, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 4)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "value", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!20 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(name: "fixed", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(name: "floated", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(name: "permarray", scope: !2, file: !3, line: 87, type: !27, isLocal: false, isDefinition: true)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 352, elements: !28)
!28 = !{!29}
!29 = !DISubrange(count: 11)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "pctr", scope: !2, file: !3, line: 89, type: !32, isLocal: false, isDefinition: true)
!32 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "tree", scope: !2, file: !3, line: 92, type: !35, isLocal: false, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!36 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "node", file: !3, line: 45, size: 192, elements: !37)
!37 = !{!38, !39, !40}
!38 = !DIDerivedType(tag: DW_TAG_member, name: "left", scope: !36, file: !3, line: 46, baseType: !35, size: 64)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "right", scope: !36, file: !3, line: 46, baseType: !35, size: 64, offset: 64)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !36, file: !3, line: 47, baseType: !5, size: 32, offset: 128)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "stack", scope: !2, file: !3, line: 95, type: !43, isLocal: false, isDefinition: true)
!43 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 128, elements: !16)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "cellspace", scope: !2, file: !3, line: 96, type: !46, isLocal: false, isDefinition: true)
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !47, size: 1216, elements: !11)
!47 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "element", file: !3, line: 54, size: 64, elements: !48)
!48 = !{!49, !50}
!49 = !DIDerivedType(tag: DW_TAG_member, name: "discsize", scope: !47, file: !3, line: 55, baseType: !5, size: 32)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !47, file: !3, line: 56, baseType: !5, size: 32, offset: 32)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(name: "freelist", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(name: "movesdone", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "ima", scope: !2, file: !3, line: 101, type: !57, isLocal: false, isDefinition: true)
!57 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 53792, elements: !58)
!58 = !{!59, !59}
!59 = !DISubrange(count: 41)
!60 = !DIGlobalVariableExpression(var: !61, expr: !DIExpression())
!61 = distinct !DIGlobalVariable(name: "imb", scope: !2, file: !3, line: 101, type: !57, isLocal: false, isDefinition: true)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(name: "imr", scope: !2, file: !3, line: 101, type: !57, isLocal: false, isDefinition: true)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(name: "rma", scope: !2, file: !3, line: 102, type: !66, isLocal: false, isDefinition: true)
!66 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 53792, elements: !58)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(name: "rmb", scope: !2, file: !3, line: 102, type: !66, isLocal: false, isDefinition: true)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(name: "rmr", scope: !2, file: !3, line: 102, type: !66, isLocal: false, isDefinition: true)
!71 = !DIGlobalVariableExpression(var: !72, expr: !DIExpression())
!72 = distinct !DIGlobalVariable(name: "piececount", scope: !2, file: !3, line: 105, type: !43, isLocal: false, isDefinition: true)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(name: "class", scope: !2, file: !3, line: 105, type: !75, isLocal: false, isDefinition: true)
!75 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 416, elements: !76)
!76 = !{!77}
!77 = !DISubrange(count: 13)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(name: "piecemax", scope: !2, file: !3, line: 105, type: !75, isLocal: false, isDefinition: true)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(name: "puzzl", scope: !2, file: !3, line: 106, type: !82, isLocal: false, isDefinition: true)
!82 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 16384, elements: !83)
!83 = !{!84}
!84 = !DISubrange(count: 512)
!85 = !DIGlobalVariableExpression(var: !86, expr: !DIExpression())
!86 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 106, type: !87, isLocal: false, isDefinition: true)
!87 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 212992, elements: !88)
!88 = !{!77, !84}
!89 = !DIGlobalVariableExpression(var: !90, expr: !DIExpression())
!90 = distinct !DIGlobalVariable(name: "n", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!91 = !DIGlobalVariableExpression(var: !92, expr: !DIExpression())
!92 = distinct !DIGlobalVariable(name: "kount", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!93 = !DIGlobalVariableExpression(var: !94, expr: !DIExpression())
!94 = distinct !DIGlobalVariable(name: "sortlist", scope: !2, file: !3, line: 109, type: !95, isLocal: false, isDefinition: true)
!95 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 160032, elements: !96)
!96 = !{!97}
!97 = !DISubrange(count: 5001)
!98 = !DIGlobalVariableExpression(var: !99, expr: !DIExpression())
!99 = distinct !DIGlobalVariable(name: "biggest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!100 = !DIGlobalVariableExpression(var: !101, expr: !DIExpression())
!101 = distinct !DIGlobalVariable(name: "littlest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!102 = !DIGlobalVariableExpression(var: !103, expr: !DIExpression())
!103 = distinct !DIGlobalVariable(name: "top", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!104 = !DIGlobalVariableExpression(var: !105, expr: !DIExpression())
!105 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 112, type: !106, isLocal: false, isDefinition: true)
!106 = !DICompositeType(tag: DW_TAG_array_type, baseType: !107, size: 16448, elements: !111)
!107 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "complex", file: !3, line: 75, size: 64, elements: !108)
!108 = !{!109, !110}
!109 = !DIDerivedType(tag: DW_TAG_member, name: "rp", scope: !107, file: !3, line: 75, baseType: !20, size: 32)
!110 = !DIDerivedType(tag: DW_TAG_member, name: "ip", scope: !107, file: !3, line: 75, baseType: !20, size: 32, offset: 32)
!111 = !{!112}
!112 = !DISubrange(count: 257)
!113 = !DIGlobalVariableExpression(var: !114, expr: !DIExpression())
!114 = distinct !DIGlobalVariable(name: "w", scope: !2, file: !3, line: 112, type: !106, isLocal: false, isDefinition: true)
!115 = !DIGlobalVariableExpression(var: !116, expr: !DIExpression())
!116 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 112, type: !117, isLocal: false, isDefinition: true)
!117 = !DICompositeType(tag: DW_TAG_array_type, baseType: !107, size: 8320, elements: !118)
!118 = !{!119}
!119 = !DISubrange(count: 130)
!120 = !DIGlobalVariableExpression(var: !121, expr: !DIExpression())
!121 = distinct !DIGlobalVariable(name: "zr", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!122 = !DIGlobalVariableExpression(var: !123, expr: !DIExpression())
!123 = distinct !DIGlobalVariable(name: "zi", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!124 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!125 = !{i32 7, !"Dwarf Version", i32 5}
!126 = !{i32 2, !"Debug Info Version", i32 3}
!127 = !{i32 8, !"PIC Level", i32 2}
!128 = !{i32 7, !"PIE Level", i32 2}
!129 = !{i32 7, !"uwtable", i32 2}
!130 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!131 = !{!132, !133, i64 0}
!132 = !{!"__libc_errno", !133, i64 0}
!133 = !{!"int", !134, i64 0}
!134 = !{!"omnipotent char", !135, i64 0}
!135 = !{!"Simple C/C++ TBAA"}
!136 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !137, scopeLine: 115, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!137 = !DISubroutineType(types: !138)
!138 = !{null}
!139 = !DILocation(line: 116, column: 10, scope: !136, atomGroup: 1, atomRank: 1)
!140 = !{!141, !141, i64 0}
!141 = !{!"long", !134, i64 0}
!142 = !DILocation(line: 117, column: 1, scope: !136, atomGroup: 2, atomRank: 1)
!143 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !144, scopeLine: 119, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!144 = !DISubroutineType(types: !4)
!145 = !DILocation(line: 120, column: 13, scope: !143)
!146 = !DILocation(line: 120, column: 18, scope: !143)
!147 = !DILocation(line: 120, column: 26, scope: !143)
!148 = !DILocation(line: 120, column: 36, scope: !143, atomGroup: 1, atomRank: 2)
!149 = !DILocation(line: 120, column: 10, scope: !143, atomGroup: 1, atomRank: 1)
!150 = !DILocation(line: 121, column: 18, scope: !143, atomGroup: 2, atomRank: 3)
!151 = !DILocation(line: 121, column: 13, scope: !143, atomGroup: 2, atomRank: 2)
!152 = !DILocation(line: 121, column: 5, scope: !143, atomGroup: 2, atomRank: 1)
!153 = distinct !DISubprogram(name: "Try", scope: !3, file: !3, line: 137, type: !154, scopeLine: 137, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !157, keyInstructions: true)
!154 = !DISubroutineType(types: !155)
!155 = !{null, !5, !156, !156, !156, !156, !156}
!156 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !5, size: 64)
!157 = !{!158, !159, !160, !161, !162, !163, !164}
!158 = !DILocalVariable(name: "i", arg: 1, scope: !153, file: !3, line: 137, type: !5)
!159 = !DILocalVariable(name: "q", arg: 2, scope: !153, file: !3, line: 137, type: !156)
!160 = !DILocalVariable(name: "a", arg: 3, scope: !153, file: !3, line: 137, type: !156)
!161 = !DILocalVariable(name: "b", arg: 4, scope: !153, file: !3, line: 137, type: !156)
!162 = !DILocalVariable(name: "c", arg: 5, scope: !153, file: !3, line: 137, type: !156)
!163 = !DILocalVariable(name: "x", arg: 6, scope: !153, file: !3, line: 137, type: !156)
!164 = !DILocalVariable(name: "j", scope: !153, file: !3, line: 138, type: !5)
!165 = !{!133, !133, i64 0}
!166 = !DILocation(line: 137, column: 14, scope: !153)
!167 = !{!168, !168, i64 0}
!168 = !{!"p1 int", !169, i64 0}
!169 = !{!"any pointer", !134, i64 0}
!170 = !DILocation(line: 137, column: 22, scope: !153)
!171 = !DILocation(line: 137, column: 29, scope: !153)
!172 = !DILocation(line: 137, column: 38, scope: !153)
!173 = !DILocation(line: 137, column: 47, scope: !153)
!174 = !DILocation(line: 137, column: 56, scope: !153)
!175 = !DILocation(line: 138, column: 2, scope: !153)
!176 = !DILocation(line: 138, column: 10, scope: !153)
!177 = !DILocation(line: 139, column: 4, scope: !153, atomGroup: 1, atomRank: 1)
!178 = !DILocation(line: 140, column: 3, scope: !153)
!179 = !DILocation(line: 140, column: 5, scope: !153, atomGroup: 2, atomRank: 1)
!180 = !DILocation(line: 141, column: 2, scope: !153)
!181 = !DILocation(line: 141, column: 14, scope: !153)
!182 = !DILocation(line: 141, column: 13, scope: !153)
!183 = !DILocation(line: 141, column: 13, scope: !153, atomGroup: 3, atomRank: 2)
!184 = !DILocation(line: 141, column: 17, scope: !153, atomGroup: 3, atomRank: 1)
!185 = !DILocation(line: 141, column: 21, scope: !153)
!186 = !DILocation(line: 141, column: 23, scope: !153)
!187 = !DILocation(line: 0, scope: !153)
!188 = !DILocation(line: 141, column: 2, scope: !153, atomGroup: 4, atomRank: 1)
!189 = !DILocation(line: 142, column: 7, scope: !190)
!190 = distinct !DILexicalBlock(scope: !153, file: !3, line: 141, column: 31)
!191 = !DILocation(line: 142, column: 9, scope: !190, atomGroup: 5, atomRank: 2)
!192 = !DILocation(line: 142, column: 5, scope: !190, atomGroup: 5, atomRank: 1)
!193 = !DILocation(line: 143, column: 4, scope: !190)
!194 = !DILocation(line: 143, column: 6, scope: !190, atomGroup: 6, atomRank: 1)
!195 = !DILocation(line: 144, column: 8, scope: !196)
!196 = distinct !DILexicalBlock(scope: !190, file: !3, line: 144, column: 8)
!197 = !DILocation(line: 144, column: 10, scope: !196)
!198 = !DILocation(line: 144, column: 8, scope: !196, atomGroup: 7, atomRank: 2)
!199 = !DILocation(line: 144, column: 13, scope: !196, atomGroup: 7, atomRank: 1)
!200 = !DILocation(line: 144, column: 16, scope: !196)
!201 = !DILocation(line: 144, column: 18, scope: !196)
!202 = !DILocation(line: 144, column: 20, scope: !196)
!203 = !DILocation(line: 144, column: 19, scope: !196)
!204 = !DILocation(line: 144, column: 16, scope: !196, atomGroup: 8, atomRank: 2)
!205 = !DILocation(line: 144, column: 23, scope: !196, atomGroup: 8, atomRank: 1)
!206 = !DILocation(line: 144, column: 26, scope: !196)
!207 = !DILocation(line: 144, column: 28, scope: !196)
!208 = !DILocation(line: 144, column: 30, scope: !196)
!209 = !DILocation(line: 144, column: 29, scope: !196)
!210 = !DILocation(line: 144, column: 31, scope: !196)
!211 = !DILocation(line: 144, column: 26, scope: !196, atomGroup: 9, atomRank: 2)
!212 = !DILocation(line: 144, column: 23, scope: !196, atomGroup: 9, atomRank: 1)
!213 = !DILocation(line: 145, column: 11, scope: !214, atomGroup: 10, atomRank: 2)
!214 = distinct !DILexicalBlock(scope: !196, file: !3, line: 144, column: 37)
!215 = !DILocation(line: 145, column: 4, scope: !214)
!216 = !DILocation(line: 145, column: 6, scope: !214)
!217 = !DILocation(line: 145, column: 9, scope: !214, atomGroup: 10, atomRank: 1)
!218 = !DILocation(line: 146, column: 7, scope: !214)
!219 = !DILocation(line: 146, column: 9, scope: !214)
!220 = !DILocation(line: 146, column: 12, scope: !214, atomGroup: 11, atomRank: 1)
!221 = !DILocation(line: 147, column: 7, scope: !214)
!222 = !DILocation(line: 147, column: 9, scope: !214)
!223 = !DILocation(line: 147, column: 11, scope: !214)
!224 = !DILocation(line: 147, column: 10, scope: !214)
!225 = !DILocation(line: 147, column: 14, scope: !214, atomGroup: 12, atomRank: 1)
!226 = !DILocation(line: 148, column: 7, scope: !214)
!227 = !DILocation(line: 148, column: 9, scope: !214)
!228 = !DILocation(line: 148, column: 11, scope: !214)
!229 = !DILocation(line: 148, column: 10, scope: !214)
!230 = !DILocation(line: 148, column: 12, scope: !214)
!231 = !DILocation(line: 148, column: 16, scope: !214, atomGroup: 13, atomRank: 1)
!232 = !DILocation(line: 149, column: 12, scope: !233)
!233 = distinct !DILexicalBlock(scope: !214, file: !3, line: 149, column: 12)
!234 = !DILocation(line: 149, column: 14, scope: !233, atomGroup: 14, atomRank: 2)
!235 = !DILocation(line: 149, column: 14, scope: !233, atomGroup: 14, atomRank: 1)
!236 = !DILocation(line: 150, column: 12, scope: !237)
!237 = distinct !DILexicalBlock(scope: !233, file: !3, line: 149, column: 20)
!238 = !DILocation(line: 150, column: 13, scope: !237)
!239 = !DILocation(line: 150, column: 16, scope: !237)
!240 = !DILocation(line: 150, column: 18, scope: !237)
!241 = !DILocation(line: 150, column: 20, scope: !237)
!242 = !DILocation(line: 150, column: 22, scope: !237)
!243 = !DILocation(line: 150, column: 24, scope: !237)
!244 = !DILocation(line: 150, column: 8, scope: !237)
!245 = !DILocation(line: 151, column: 13, scope: !246)
!246 = distinct !DILexicalBlock(scope: !237, file: !3, line: 151, column: 10)
!247 = !DILocation(line: 151, column: 12, scope: !246)
!248 = !DILocation(line: 151, column: 12, scope: !246, atomGroup: 15, atomRank: 2)
!249 = !DILocation(line: 151, column: 10, scope: !246, atomGroup: 15, atomRank: 1)
!250 = !DILocation(line: 152, column: 6, scope: !251)
!251 = distinct !DILexicalBlock(scope: !246, file: !3, line: 151, column: 17)
!252 = !DILocation(line: 152, column: 8, scope: !251)
!253 = !DILocation(line: 152, column: 11, scope: !251, atomGroup: 16, atomRank: 1)
!254 = !DILocation(line: 153, column: 9, scope: !251)
!255 = !DILocation(line: 153, column: 11, scope: !251)
!256 = !DILocation(line: 153, column: 13, scope: !251)
!257 = !DILocation(line: 153, column: 12, scope: !251)
!258 = !DILocation(line: 153, column: 16, scope: !251, atomGroup: 17, atomRank: 1)
!259 = !DILocation(line: 154, column: 9, scope: !251)
!260 = !DILocation(line: 154, column: 11, scope: !251)
!261 = !DILocation(line: 154, column: 13, scope: !251)
!262 = !DILocation(line: 154, column: 12, scope: !251)
!263 = !DILocation(line: 154, column: 14, scope: !251)
!264 = !DILocation(line: 154, column: 18, scope: !251, atomGroup: 18, atomRank: 1)
!265 = !DILocation(line: 155, column: 5, scope: !251)
!266 = !DILocation(line: 156, column: 4, scope: !237)
!267 = !DILocation(line: 157, column: 13, scope: !233)
!268 = !DILocation(line: 157, column: 15, scope: !233, atomGroup: 19, atomRank: 1)
!269 = !DILocation(line: 158, column: 6, scope: !214)
!270 = distinct !{!270, !180, !271, !272}
!271 = !DILocation(line: 159, column: 2, scope: !153)
!272 = !{!"llvm.loop.mustprogress"}
!273 = !DILocation(line: 160, column: 1, scope: !153)
!274 = !DILocation(line: 160, column: 1, scope: !153, atomGroup: 20, atomRank: 1)
!275 = distinct !DISubprogram(name: "Doit", scope: !3, file: !3, line: 162, type: !137, scopeLine: 162, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !276, keyInstructions: true)
!276 = !{!277, !278, !279, !283, !287, !291}
!277 = !DILocalVariable(name: "i", scope: !275, file: !3, line: 163, type: !5)
!278 = !DILocalVariable(name: "q", scope: !275, file: !3, line: 163, type: !5)
!279 = !DILocalVariable(name: "a", scope: !275, file: !3, line: 164, type: !280)
!280 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 288, elements: !281)
!281 = !{!282}
!282 = !DISubrange(count: 9)
!283 = !DILocalVariable(name: "b", scope: !275, file: !3, line: 164, type: !284)
!284 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 544, elements: !285)
!285 = !{!286}
!286 = !DISubrange(count: 17)
!287 = !DILocalVariable(name: "c", scope: !275, file: !3, line: 164, type: !288)
!288 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 480, elements: !289)
!289 = !{!290}
!290 = !DISubrange(count: 15)
!291 = !DILocalVariable(name: "x", scope: !275, file: !3, line: 164, type: !280)
!292 = !DILocation(line: 163, column: 2, scope: !275)
!293 = !DILocation(line: 163, column: 6, scope: !275)
!294 = !DILocation(line: 163, column: 8, scope: !275)
!295 = !DILocation(line: 164, column: 2, scope: !275)
!296 = !DILocation(line: 164, column: 6, scope: !275)
!297 = !DILocation(line: 164, column: 12, scope: !275)
!298 = !DILocation(line: 164, column: 19, scope: !275)
!299 = !DILocation(line: 164, column: 26, scope: !275)
!300 = !DILocation(line: 165, column: 4, scope: !275, atomGroup: 1, atomRank: 1)
!301 = !DILocation(line: 166, column: 2, scope: !275)
!302 = !DILocation(line: 166, column: 10, scope: !275)
!303 = !DILocation(line: 166, column: 12, scope: !275, atomGroup: 2, atomRank: 1)
!304 = !DILocation(line: 166, column: 2, scope: !275, atomGroup: 3, atomRank: 1)
!305 = !DILocation(line: 167, column: 9, scope: !306)
!306 = distinct !DILexicalBlock(scope: !307, file: !3, line: 167, column: 8)
!307 = distinct !DILexicalBlock(scope: !275, file: !3, line: 166, column: 20)
!308 = !DILocation(line: 167, column: 11, scope: !306, atomGroup: 4, atomRank: 2)
!309 = !DILocation(line: 167, column: 17, scope: !306, atomGroup: 4, atomRank: 1)
!310 = !DILocation(line: 167, column: 21, scope: !306)
!311 = !DILocation(line: 167, column: 23, scope: !306, atomGroup: 5, atomRank: 2)
!312 = !DILocation(line: 167, column: 17, scope: !306, atomGroup: 5, atomRank: 1)
!313 = !DILocation(line: 167, column: 33, scope: !306)
!314 = !DILocation(line: 167, column: 31, scope: !306)
!315 = !DILocation(line: 167, column: 36, scope: !306, atomGroup: 6, atomRank: 1)
!316 = !DILocation(line: 168, column: 11, scope: !317)
!317 = distinct !DILexicalBlock(scope: !307, file: !3, line: 168, column: 11)
!318 = !DILocation(line: 168, column: 13, scope: !317, atomGroup: 7, atomRank: 2)
!319 = !DILocation(line: 168, column: 13, scope: !317, atomGroup: 7, atomRank: 1)
!320 = !DILocation(line: 168, column: 22, scope: !317)
!321 = !DILocation(line: 168, column: 20, scope: !317)
!322 = !DILocation(line: 168, column: 25, scope: !317, atomGroup: 8, atomRank: 1)
!323 = !DILocation(line: 169, column: 11, scope: !324)
!324 = distinct !DILexicalBlock(scope: !307, file: !3, line: 169, column: 11)
!325 = !DILocation(line: 169, column: 13, scope: !324, atomGroup: 9, atomRank: 2)
!326 = !DILocation(line: 169, column: 13, scope: !324, atomGroup: 9, atomRank: 1)
!327 = !DILocation(line: 169, column: 22, scope: !324)
!328 = !DILocation(line: 169, column: 23, scope: !324)
!329 = !DILocation(line: 169, column: 20, scope: !324)
!330 = !DILocation(line: 169, column: 27, scope: !324, atomGroup: 10, atomRank: 1)
!331 = !DILocation(line: 170, column: 10, scope: !307)
!332 = !DILocation(line: 170, column: 12, scope: !307, atomGroup: 11, atomRank: 2)
!333 = !DILocation(line: 170, column: 8, scope: !307, atomGroup: 11, atomRank: 1)
!334 = distinct !{!334, !301, !335, !272}
!335 = !DILocation(line: 171, column: 2, scope: !275)
!336 = !DILocation(line: 173, column: 13, scope: !275)
!337 = !DILocation(line: 173, column: 16, scope: !275)
!338 = !DILocation(line: 173, column: 19, scope: !275)
!339 = !DILocation(line: 173, column: 22, scope: !275)
!340 = !DILocation(line: 173, column: 2, scope: !275)
!341 = !DILocation(line: 174, column: 8, scope: !342)
!342 = distinct !DILexicalBlock(scope: !275, file: !3, line: 174, column: 7)
!343 = !DILocation(line: 174, column: 8, scope: !342, atomGroup: 12, atomRank: 2)
!344 = !DILocation(line: 174, column: 7, scope: !342, atomGroup: 12, atomRank: 1)
!345 = !DILocation(line: 174, column: 12, scope: !342)
!346 = !DILocation(line: 175, column: 1, scope: !275)
!347 = !DILocation(line: 175, column: 1, scope: !275, atomGroup: 13, atomRank: 1)
!348 = !DISubprogram(name: "printf", scope: !349, file: !349, line: 370, type: !350, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!349 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!350 = !DISubroutineType(types: !351)
!351 = !{!5, !352, null}
!352 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !353)
!353 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !354, size: 64)
!354 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
!355 = distinct !DISubprogram(name: "Queens", scope: !3, file: !3, line: 177, type: !356, scopeLine: 177, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !358, keyInstructions: true)
!356 = !DISubroutineType(types: !357)
!357 = !{null, !5}
!358 = !{!359, !360}
!359 = !DILocalVariable(name: "run", arg: 1, scope: !355, file: !3, line: 177, type: !5)
!360 = !DILocalVariable(name: "i", scope: !355, file: !3, line: 178, type: !5)
!361 = !DILocation(line: 177, column: 18, scope: !355)
!362 = !DILocation(line: 178, column: 5, scope: !355)
!363 = !DILocation(line: 178, column: 9, scope: !355)
!364 = !DILocation(line: 179, column: 13, scope: !365, atomGroup: 1, atomRank: 1)
!365 = distinct !DILexicalBlock(scope: !355, file: !3, line: 179, column: 5)
!366 = !DILocation(line: 179, column: 11, scope: !365)
!367 = !DILocation(line: 179, column: 18, scope: !368)
!368 = distinct !DILexicalBlock(scope: !365, file: !3, line: 179, column: 5)
!369 = !DILocation(line: 179, column: 20, scope: !368, atomGroup: 2, atomRank: 1)
!370 = !DILocation(line: 179, column: 5, scope: !365, atomGroup: 3, atomRank: 1)
!371 = !DILocation(line: 179, column: 33, scope: !368)
!372 = !DILocation(line: 179, column: 33, scope: !368, atomGroup: 5, atomRank: 1)
!373 = !DILocation(line: 179, column: 28, scope: !368)
!374 = !DILocation(line: 179, column: 28, scope: !368, atomGroup: 4, atomRank: 2)
!375 = !DILocation(line: 179, column: 28, scope: !368, atomGroup: 4, atomRank: 1)
!376 = !DILocation(line: 179, column: 5, scope: !368)
!377 = distinct !{!377, !378, !379, !272}
!378 = !DILocation(line: 179, column: 5, scope: !365)
!379 = !DILocation(line: 179, column: 38, scope: !365)
!380 = !DILocation(line: 180, column: 18, scope: !355)
!381 = !DILocation(line: 180, column: 22, scope: !355)
!382 = !DILocation(line: 180, column: 3, scope: !355)
!383 = !DILocation(line: 181, column: 1, scope: !355)
!384 = !DILocation(line: 181, column: 1, scope: !355, atomGroup: 6, atomRank: 1)
!385 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 183, type: !144, scopeLine: 184, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !386, keyInstructions: true)
!386 = !{!387}
!387 = !DILocalVariable(name: "i", scope: !385, file: !3, line: 185, type: !5)
!388 = !DILocation(line: 185, column: 2, scope: !385)
!389 = !DILocation(line: 185, column: 6, scope: !385)
!390 = !DILocation(line: 186, column: 9, scope: !391, atomGroup: 1, atomRank: 1)
!391 = distinct !DILexicalBlock(scope: !385, file: !3, line: 186, column: 2)
!392 = !DILocation(line: 186, column: 7, scope: !391)
!393 = !DILocation(line: 186, column: 14, scope: !394)
!394 = distinct !DILexicalBlock(scope: !391, file: !3, line: 186, column: 2)
!395 = !DILocation(line: 186, column: 16, scope: !394, atomGroup: 2, atomRank: 1)
!396 = !DILocation(line: 186, column: 2, scope: !391, atomGroup: 3, atomRank: 1)
!397 = !DILocation(line: 186, column: 35, scope: !394)
!398 = !DILocation(line: 186, column: 28, scope: !394)
!399 = !DILocation(line: 186, column: 28, scope: !394, atomGroup: 5, atomRank: 1)
!400 = !DILocation(line: 186, column: 24, scope: !394)
!401 = !DILocation(line: 186, column: 24, scope: !394, atomGroup: 4, atomRank: 2)
!402 = !DILocation(line: 186, column: 24, scope: !394, atomGroup: 4, atomRank: 1)
!403 = !DILocation(line: 186, column: 2, scope: !394)
!404 = distinct !{!404, !405, !406, !272}
!405 = !DILocation(line: 186, column: 2, scope: !391)
!406 = !DILocation(line: 186, column: 36, scope: !391)
!407 = !DILocation(line: 188, column: 1, scope: !385)
!408 = !DILocation(line: 187, column: 2, scope: !385, atomGroup: 7, atomRank: 1)
