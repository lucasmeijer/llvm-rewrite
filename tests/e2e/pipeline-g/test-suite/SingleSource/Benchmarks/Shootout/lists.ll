; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.DLL = type { i32, ptr, ptr }

@.str = private unnamed_addr constant [12 x i8] c"length: %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [28 x i8] c"i:%3d  v:%3d  n:%3d  p:%3d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [34 x i8] c"[last entry points to list head]\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [31 x i8] c"[val of next of tail is:  %d]\0A\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [27 x i8] c"li2 and li1 are not equal\0A\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [25 x i8] c"li2 should be empty now\0A\00", align 1, !dbg !27
@.str.6 = private unnamed_addr constant [25 x i8] c"li3 should be empty now\0A\00", align 1, !dbg !32
@.str.7 = private unnamed_addr constant [42 x i8] c"li1 first value wrong, wanted %d, got %d\0A\00", align 1, !dbg !34
@.str.8 = private unnamed_addr constant [37 x i8] c"last value wrong, wanted %d, got %d\0A\00", align 1, !dbg !39
@.str.9 = private unnamed_addr constant [42 x i8] c"li2 first value wrong, wanted %d, got %d\0A\00", align 1, !dbg !44
@.str.10 = private unnamed_addr constant [35 x i8] c"li1 size wrong, wanted %d, got %d\0A\00", align 1, !dbg !46
@.str.11 = private unnamed_addr constant [27 x i8] c"li1 and li2 are not equal\0A\00", align 1, !dbg !51
@.str.12 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !53

; Function Attrs: nounwind uwtable
define dso_local void @list_push_tail(ptr noundef %0, ptr noundef %1) #0 !dbg !84 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !91
    #dbg_declare(ptr %3, !88, !DIExpression(), !94)
  store ptr %1, ptr %4, align 8, !tbaa !91
    #dbg_declare(ptr %4, !89, !DIExpression(), !95)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !96
    #dbg_declare(ptr %5, !90, !DIExpression(), !97)
  %6 = load ptr, ptr %3, align 8, !dbg !98, !tbaa !91
  %7 = getelementptr inbounds nuw %struct.DLL, ptr %6, i32 0, i32 2, !dbg !99
  %8 = load ptr, ptr %7, align 8, !dbg !100, !tbaa !101
  store ptr %8, ptr %5, align 8, !dbg !103, !tbaa !91
  %9 = load ptr, ptr %4, align 8, !dbg !104, !tbaa !91
  %10 = load ptr, ptr %5, align 8, !dbg !105, !tbaa !91
  %11 = getelementptr inbounds nuw %struct.DLL, ptr %10, i32 0, i32 1, !dbg !106
  store ptr %9, ptr %11, align 8, !dbg !107, !tbaa !108
  %12 = load ptr, ptr %3, align 8, !dbg !109, !tbaa !91
  %13 = load ptr, ptr %4, align 8, !dbg !110, !tbaa !91
  %14 = getelementptr inbounds nuw %struct.DLL, ptr %13, i32 0, i32 1, !dbg !111
  store ptr %12, ptr %14, align 8, !dbg !112, !tbaa !108
  %15 = load ptr, ptr %4, align 8, !dbg !113, !tbaa !91
  %16 = load ptr, ptr %3, align 8, !dbg !114, !tbaa !91
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 2, !dbg !115
  store ptr %15, ptr %17, align 8, !dbg !116, !tbaa !101
  %18 = load ptr, ptr %5, align 8, !dbg !117, !tbaa !91
  %19 = load ptr, ptr %4, align 8, !dbg !118, !tbaa !91
  %20 = getelementptr inbounds nuw %struct.DLL, ptr %19, i32 0, i32 2, !dbg !119
  store ptr %18, ptr %20, align 8, !dbg !120, !tbaa !101
  %21 = load ptr, ptr %3, align 8, !dbg !121, !tbaa !91
  %22 = getelementptr inbounds nuw %struct.DLL, ptr %21, i32 0, i32 0, !dbg !122
  %23 = load i32, ptr %22, align 8, !dbg !123, !tbaa !124
  %24 = add nsw i32 %23, 1, !dbg !125
  store i32 %24, ptr %22, align 8, !dbg !126, !tbaa !124
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !127
  ret void, !dbg !128
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local ptr @list_pop_tail(ptr noundef %0) #0 !dbg !129 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !91
    #dbg_declare(ptr %3, !133, !DIExpression(), !136)
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !137
    #dbg_declare(ptr %4, !134, !DIExpression(), !138)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !137
    #dbg_declare(ptr %5, !135, !DIExpression(), !139)
  %7 = load ptr, ptr %3, align 8, !dbg !140, !tbaa !91
  %8 = call i32 @list_empty(ptr noundef %7), !dbg !142
  %9 = icmp ne i32 %8, 0, !dbg !143
  br i1 %9, label %10, label %11, !dbg !144

10:                                               ; preds = %1
  store ptr null, ptr %2, align 8, !dbg !145
  store i32 1, ptr %6, align 4
  br label %29, !dbg !145

11:                                               ; preds = %1
  %12 = load ptr, ptr %3, align 8, !dbg !146, !tbaa !91
  %13 = getelementptr inbounds nuw %struct.DLL, ptr %12, i32 0, i32 2, !dbg !147
  %14 = load ptr, ptr %13, align 8, !dbg !148, !tbaa !101
  store ptr %14, ptr %5, align 8, !dbg !149, !tbaa !91
  %15 = load ptr, ptr %5, align 8, !dbg !150, !tbaa !91
  %16 = getelementptr inbounds nuw %struct.DLL, ptr %15, i32 0, i32 2, !dbg !151
  %17 = load ptr, ptr %16, align 8, !dbg !152, !tbaa !101
  store ptr %17, ptr %4, align 8, !dbg !153, !tbaa !91
  %18 = load ptr, ptr %3, align 8, !dbg !154, !tbaa !91
  %19 = load ptr, ptr %4, align 8, !dbg !155, !tbaa !91
  %20 = getelementptr inbounds nuw %struct.DLL, ptr %19, i32 0, i32 1, !dbg !156
  store ptr %18, ptr %20, align 8, !dbg !157, !tbaa !108
  %21 = load ptr, ptr %4, align 8, !dbg !158, !tbaa !91
  %22 = load ptr, ptr %3, align 8, !dbg !159, !tbaa !91
  %23 = getelementptr inbounds nuw %struct.DLL, ptr %22, i32 0, i32 2, !dbg !160
  store ptr %21, ptr %23, align 8, !dbg !161, !tbaa !101
  %24 = load ptr, ptr %3, align 8, !dbg !162, !tbaa !91
  %25 = getelementptr inbounds nuw %struct.DLL, ptr %24, i32 0, i32 0, !dbg !163
  %26 = load i32, ptr %25, align 8, !dbg !164, !tbaa !124
  %27 = add nsw i32 %26, -1, !dbg !165
  store i32 %27, ptr %25, align 8, !dbg !166, !tbaa !124
  %28 = load ptr, ptr %5, align 8, !dbg !167, !tbaa !91
  store ptr %28, ptr %2, align 8, !dbg !168
  store i32 1, ptr %6, align 4
  br label %29, !dbg !168

29:                                               ; preds = %11, %10
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !169
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !169
  %30 = load ptr, ptr %2, align 8, !dbg !170
  ret ptr %30, !dbg !171
}

; Function Attrs: nounwind uwtable
define internal i32 @list_empty(ptr noundef %0) #0 !dbg !172 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !91
    #dbg_declare(ptr %2, !176, !DIExpression(), !177)
  %3 = load ptr, ptr %2, align 8, !dbg !178, !tbaa !91
  %4 = call i32 @list_length(ptr noundef %3), !dbg !179
  %5 = icmp eq i32 %4, 0, !dbg !180
  %6 = zext i1 %5 to i32, !dbg !181
  ret i32 %6, !dbg !182
}

; Function Attrs: nounwind uwtable
define dso_local void @list_push_head(ptr noundef %0, ptr noundef %1) #0 !dbg !183 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !91
    #dbg_declare(ptr %3, !185, !DIExpression(), !188)
  store ptr %1, ptr %4, align 8, !tbaa !91
    #dbg_declare(ptr %4, !186, !DIExpression(), !189)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !190
    #dbg_declare(ptr %5, !187, !DIExpression(), !191)
  %6 = load ptr, ptr %3, align 8, !dbg !192, !tbaa !91
  %7 = getelementptr inbounds nuw %struct.DLL, ptr %6, i32 0, i32 1, !dbg !193
  %8 = load ptr, ptr %7, align 8, !dbg !194, !tbaa !108
  store ptr %8, ptr %5, align 8, !dbg !195, !tbaa !91
  %9 = load ptr, ptr %4, align 8, !dbg !196, !tbaa !91
  %10 = load ptr, ptr %3, align 8, !dbg !197, !tbaa !91
  %11 = getelementptr inbounds nuw %struct.DLL, ptr %10, i32 0, i32 1, !dbg !198
  store ptr %9, ptr %11, align 8, !dbg !199, !tbaa !108
  %12 = load ptr, ptr %4, align 8, !dbg !200, !tbaa !91
  %13 = load ptr, ptr %5, align 8, !dbg !201, !tbaa !91
  %14 = getelementptr inbounds nuw %struct.DLL, ptr %13, i32 0, i32 2, !dbg !202
  store ptr %12, ptr %14, align 8, !dbg !203, !tbaa !101
  %15 = load ptr, ptr %5, align 8, !dbg !204, !tbaa !91
  %16 = load ptr, ptr %4, align 8, !dbg !205, !tbaa !91
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 1, !dbg !206
  store ptr %15, ptr %17, align 8, !dbg !207, !tbaa !108
  %18 = load ptr, ptr %3, align 8, !dbg !208, !tbaa !91
  %19 = load ptr, ptr %4, align 8, !dbg !209, !tbaa !91
  %20 = getelementptr inbounds nuw %struct.DLL, ptr %19, i32 0, i32 2, !dbg !210
  store ptr %18, ptr %20, align 8, !dbg !211, !tbaa !101
  %21 = load ptr, ptr %3, align 8, !dbg !212, !tbaa !91
  %22 = getelementptr inbounds nuw %struct.DLL, ptr %21, i32 0, i32 0, !dbg !213
  %23 = load i32, ptr %22, align 8, !dbg !214, !tbaa !124
  %24 = add nsw i32 %23, 1, !dbg !215
  store i32 %24, ptr %22, align 8, !dbg !216, !tbaa !124
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !217
  ret void, !dbg !218
}

; Function Attrs: nounwind uwtable
define dso_local ptr @list_pop_head(ptr noundef %0) #0 !dbg !219 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !91
    #dbg_declare(ptr %3, !221, !DIExpression(), !223)
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !224
    #dbg_declare(ptr %4, !222, !DIExpression(), !225)
  %6 = load ptr, ptr %3, align 8, !dbg !226, !tbaa !91
  %7 = call i32 @list_empty(ptr noundef %6), !dbg !228
  %8 = icmp ne i32 %7, 0, !dbg !229
  br i1 %8, label %9, label %10, !dbg !230

9:                                                ; preds = %1
  store ptr null, ptr %2, align 8, !dbg !231
  store i32 1, ptr %5, align 4
  br label %29, !dbg !231

10:                                               ; preds = %1
  %11 = load ptr, ptr %3, align 8, !dbg !232, !tbaa !91
  %12 = getelementptr inbounds nuw %struct.DLL, ptr %11, i32 0, i32 1, !dbg !233
  %13 = load ptr, ptr %12, align 8, !dbg !234, !tbaa !108
  store ptr %13, ptr %4, align 8, !dbg !235, !tbaa !91
  %14 = load ptr, ptr %4, align 8, !dbg !236, !tbaa !91
  %15 = getelementptr inbounds nuw %struct.DLL, ptr %14, i32 0, i32 1, !dbg !237
  %16 = load ptr, ptr %15, align 8, !dbg !238, !tbaa !108
  %17 = load ptr, ptr %3, align 8, !dbg !239, !tbaa !91
  %18 = getelementptr inbounds nuw %struct.DLL, ptr %17, i32 0, i32 1, !dbg !240
  store ptr %16, ptr %18, align 8, !dbg !241, !tbaa !108
  %19 = load ptr, ptr %3, align 8, !dbg !242, !tbaa !91
  %20 = load ptr, ptr %4, align 8, !dbg !243, !tbaa !91
  %21 = getelementptr inbounds nuw %struct.DLL, ptr %20, i32 0, i32 1, !dbg !244
  %22 = load ptr, ptr %21, align 8, !dbg !244, !tbaa !108
  %23 = getelementptr inbounds nuw %struct.DLL, ptr %22, i32 0, i32 2, !dbg !245
  store ptr %19, ptr %23, align 8, !dbg !246, !tbaa !101
  %24 = load ptr, ptr %3, align 8, !dbg !247, !tbaa !91
  %25 = getelementptr inbounds nuw %struct.DLL, ptr %24, i32 0, i32 0, !dbg !248
  %26 = load i32, ptr %25, align 8, !dbg !249, !tbaa !124
  %27 = add nsw i32 %26, -1, !dbg !250
  store i32 %27, ptr %25, align 8, !dbg !251, !tbaa !124
  %28 = load ptr, ptr %4, align 8, !dbg !252, !tbaa !91
  store ptr %28, ptr %2, align 8, !dbg !253
  store i32 1, ptr %5, align 4
  br label %29, !dbg !253

29:                                               ; preds = %10, %9
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !254
  %30 = load ptr, ptr %2, align 8, !dbg !255
  ret ptr %30, !dbg !256
}

; Function Attrs: nounwind uwtable
define dso_local i32 @list_equal(ptr noundef %0, ptr noundef %1) #0 !dbg !257 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !91
    #dbg_declare(ptr %4, !261, !DIExpression(), !265)
  store ptr %1, ptr %5, align 8, !tbaa !91
    #dbg_declare(ptr %5, !262, !DIExpression(), !266)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !267
    #dbg_declare(ptr %6, !263, !DIExpression(), !268)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !267
    #dbg_declare(ptr %7, !264, !DIExpression(), !269)
  %9 = load ptr, ptr %4, align 8, !dbg !270, !tbaa !91
  store ptr %9, ptr %6, align 8, !dbg !272, !tbaa !91
  %10 = load ptr, ptr %5, align 8, !dbg !273, !tbaa !91
  store ptr %10, ptr %7, align 8, !dbg !274, !tbaa !91
  br label %11, !dbg !275

11:                                               ; preds = %27, %2
  %12 = load ptr, ptr %6, align 8, !dbg !276, !tbaa !91
  %13 = getelementptr inbounds nuw %struct.DLL, ptr %12, i32 0, i32 1, !dbg !278
  %14 = load ptr, ptr %13, align 8, !dbg !278, !tbaa !108
  %15 = load ptr, ptr %4, align 8, !dbg !279, !tbaa !91
  %16 = icmp ne ptr %14, %15, !dbg !280
  br i1 %16, label %17, label %34, !dbg !281

17:                                               ; preds = %11
  %18 = load ptr, ptr %6, align 8, !dbg !282, !tbaa !91
  %19 = getelementptr inbounds nuw %struct.DLL, ptr %18, i32 0, i32 0, !dbg !285
  %20 = load i32, ptr %19, align 8, !dbg !285, !tbaa !124
  %21 = load ptr, ptr %7, align 8, !dbg !286, !tbaa !91
  %22 = getelementptr inbounds nuw %struct.DLL, ptr %21, i32 0, i32 0, !dbg !287
  %23 = load i32, ptr %22, align 8, !dbg !287, !tbaa !124
  %24 = icmp ne i32 %20, %23, !dbg !288
  br i1 %24, label %25, label %26, !dbg !289

25:                                               ; preds = %17
  store i32 0, ptr %3, align 4, !dbg !290
  store i32 1, ptr %8, align 4
  br label %50, !dbg !290

26:                                               ; preds = %17
  br label %27, !dbg !291

27:                                               ; preds = %26
  %28 = load ptr, ptr %6, align 8, !dbg !292, !tbaa !91
  %29 = getelementptr inbounds nuw %struct.DLL, ptr %28, i32 0, i32 1, !dbg !293
  %30 = load ptr, ptr %29, align 8, !dbg !294, !tbaa !108
  store ptr %30, ptr %6, align 8, !dbg !295, !tbaa !91
  %31 = load ptr, ptr %7, align 8, !dbg !296, !tbaa !91
  %32 = getelementptr inbounds nuw %struct.DLL, ptr %31, i32 0, i32 1, !dbg !297
  %33 = load ptr, ptr %32, align 8, !dbg !298, !tbaa !108
  store ptr %33, ptr %7, align 8, !dbg !299, !tbaa !91
  br label %11, !dbg !300, !llvm.loop !301

34:                                               ; preds = %11
  %35 = load ptr, ptr %6, align 8, !dbg !305, !tbaa !91
  %36 = getelementptr inbounds nuw %struct.DLL, ptr %35, i32 0, i32 0, !dbg !307
  %37 = load i32, ptr %36, align 8, !dbg !307, !tbaa !124
  %38 = load ptr, ptr %7, align 8, !dbg !308, !tbaa !91
  %39 = getelementptr inbounds nuw %struct.DLL, ptr %38, i32 0, i32 0, !dbg !309
  %40 = load i32, ptr %39, align 8, !dbg !309, !tbaa !124
  %41 = icmp ne i32 %37, %40, !dbg !310
  br i1 %41, label %42, label %43, !dbg !311

42:                                               ; preds = %34
  store i32 0, ptr %3, align 4, !dbg !312
  store i32 1, ptr %8, align 4
  br label %50, !dbg !312

43:                                               ; preds = %34
  %44 = load ptr, ptr %7, align 8, !dbg !313, !tbaa !91
  %45 = getelementptr inbounds nuw %struct.DLL, ptr %44, i32 0, i32 1, !dbg !314
  %46 = load ptr, ptr %45, align 8, !dbg !314, !tbaa !108
  %47 = load ptr, ptr %5, align 8, !dbg !315, !tbaa !91
  %48 = icmp eq ptr %46, %47, !dbg !316
  %49 = zext i1 %48 to i32, !dbg !317
  store i32 %49, ptr %3, align 4, !dbg !318
  store i32 1, ptr %8, align 4
  br label %50, !dbg !318

50:                                               ; preds = %43, %42, %25
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !319
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !319
  %51 = load i32, ptr %3, align 4, !dbg !320
  ret i32 %51, !dbg !321
}

; Function Attrs: nounwind uwtable
define dso_local void @list_print(ptr noundef %0, ptr noundef %1) #0 !dbg !322 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !331
    #dbg_declare(ptr %3, !326, !DIExpression(), !333)
  store ptr %1, ptr %4, align 8, !tbaa !91
    #dbg_declare(ptr %4, !327, !DIExpression(), !334)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !335
    #dbg_declare(ptr %5, !328, !DIExpression(), !336)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !335
    #dbg_declare(ptr %6, !329, !DIExpression(), !337)
  %8 = load ptr, ptr %4, align 8, !dbg !338, !tbaa !91
  %9 = getelementptr inbounds nuw %struct.DLL, ptr %8, i32 0, i32 1, !dbg !339
  %10 = load ptr, ptr %9, align 8, !dbg !340, !tbaa !108
  store ptr %10, ptr %6, align 8, !dbg !341, !tbaa !91
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !342
    #dbg_declare(ptr %7, !330, !DIExpression(), !343)
  store i32 0, ptr %7, align 4, !dbg !344, !tbaa !345
  %11 = load ptr, ptr %3, align 8, !dbg !346, !tbaa !331
  %12 = call i32 @puts(ptr noundef %11), !dbg !347
  %13 = load ptr, ptr %4, align 8, !dbg !348, !tbaa !91
  %14 = call i32 @list_length(ptr noundef %13), !dbg !349
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14), !dbg !350
  %16 = load ptr, ptr %4, align 8, !dbg !351, !tbaa !91
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 1, !dbg !353
  %18 = load ptr, ptr %17, align 8, !dbg !354, !tbaa !108
  store ptr %18, ptr %5, align 8, !dbg !355, !tbaa !91
  br label %19, !dbg !356

19:                                               ; preds = %42, %2
  %20 = load ptr, ptr %5, align 8, !dbg !357, !tbaa !91
  %21 = getelementptr inbounds nuw %struct.DLL, ptr %20, i32 0, i32 1, !dbg !359
  %22 = load ptr, ptr %21, align 8, !dbg !359, !tbaa !108
  %23 = load ptr, ptr %6, align 8, !dbg !360, !tbaa !91
  %24 = icmp ne ptr %22, %23, !dbg !361
  br i1 %24, label %25, label %46, !dbg !362

25:                                               ; preds = %19
  %26 = load i32, ptr %7, align 4, !dbg !363, !tbaa !345
  %27 = add nsw i32 %26, 1, !dbg !365
  store i32 %27, ptr %7, align 4, !dbg !366, !tbaa !345
  %28 = load ptr, ptr %5, align 8, !dbg !367, !tbaa !91
  %29 = getelementptr inbounds nuw %struct.DLL, ptr %28, i32 0, i32 0, !dbg !368
  %30 = load i32, ptr %29, align 8, !dbg !368, !tbaa !124
  %31 = load ptr, ptr %5, align 8, !dbg !369, !tbaa !91
  %32 = getelementptr inbounds nuw %struct.DLL, ptr %31, i32 0, i32 1, !dbg !370
  %33 = load ptr, ptr %32, align 8, !dbg !370, !tbaa !108
  %34 = getelementptr inbounds nuw %struct.DLL, ptr %33, i32 0, i32 0, !dbg !371
  %35 = load i32, ptr %34, align 8, !dbg !371, !tbaa !124
  %36 = load ptr, ptr %5, align 8, !dbg !372, !tbaa !91
  %37 = getelementptr inbounds nuw %struct.DLL, ptr %36, i32 0, i32 2, !dbg !373
  %38 = load ptr, ptr %37, align 8, !dbg !373, !tbaa !101
  %39 = getelementptr inbounds nuw %struct.DLL, ptr %38, i32 0, i32 0, !dbg !374
  %40 = load i32, ptr %39, align 8, !dbg !374, !tbaa !124
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %27, i32 noundef %30, i32 noundef %35, i32 noundef %40), !dbg !375
  br label %42, !dbg !376

42:                                               ; preds = %25
  %43 = load ptr, ptr %5, align 8, !dbg !377, !tbaa !91
  %44 = getelementptr inbounds nuw %struct.DLL, ptr %43, i32 0, i32 1, !dbg !378
  %45 = load ptr, ptr %44, align 8, !dbg !379, !tbaa !108
  store ptr %45, ptr %5, align 8, !dbg !380, !tbaa !91
  br label %19, !dbg !381, !llvm.loop !382

46:                                               ; preds = %19
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !385
  %48 = load ptr, ptr %5, align 8, !dbg !386, !tbaa !91
  %49 = getelementptr inbounds nuw %struct.DLL, ptr %48, i32 0, i32 1, !dbg !387
  %50 = load ptr, ptr %49, align 8, !dbg !387, !tbaa !108
  %51 = getelementptr inbounds nuw %struct.DLL, ptr %50, i32 0, i32 0, !dbg !388
  %52 = load i32, ptr %51, align 8, !dbg !388, !tbaa !124
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %52), !dbg !389
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !390
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !390
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !390
  ret void, !dbg !391
}

declare !dbg !392 i32 @puts(ptr noundef) #2

declare !dbg !398 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @list_length(ptr noundef %0) #0 !dbg !402 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !91
    #dbg_declare(ptr %2, !404, !DIExpression(), !405)
  %3 = load ptr, ptr %2, align 8, !dbg !406, !tbaa !91
  %4 = getelementptr inbounds nuw %struct.DLL, ptr %3, i32 0, i32 0, !dbg !407
  %5 = load i32, ptr %4, align 8, !dbg !408, !tbaa !124
  ret i32 %5, !dbg !409
}

; Function Attrs: nounwind uwtable
define dso_local ptr @list_new() #0 !dbg !410 {
  %1 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #7, !dbg !415
    #dbg_declare(ptr %1, !414, !DIExpression(), !416)
  %2 = call noalias ptr @malloc(i64 noundef 24) #8, !dbg !417
  store ptr %2, ptr %1, align 8, !dbg !418, !tbaa !91
  %3 = load ptr, ptr %1, align 8, !dbg !419, !tbaa !91
  %4 = load ptr, ptr %1, align 8, !dbg !420, !tbaa !91
  %5 = getelementptr inbounds nuw %struct.DLL, ptr %4, i32 0, i32 1, !dbg !421
  store ptr %3, ptr %5, align 8, !dbg !422, !tbaa !108
  %6 = load ptr, ptr %1, align 8, !dbg !423, !tbaa !91
  %7 = load ptr, ptr %1, align 8, !dbg !424, !tbaa !91
  %8 = getelementptr inbounds nuw %struct.DLL, ptr %7, i32 0, i32 2, !dbg !425
  store ptr %6, ptr %8, align 8, !dbg !426, !tbaa !101
  %9 = load ptr, ptr %1, align 8, !dbg !427, !tbaa !91
  %10 = getelementptr inbounds nuw %struct.DLL, ptr %9, i32 0, i32 0, !dbg !428
  store i32 0, ptr %10, align 8, !dbg !429, !tbaa !124
  %11 = load ptr, ptr %1, align 8, !dbg !430, !tbaa !91
  call void @llvm.lifetime.end.p0(ptr %1) #7, !dbg !431
  ret ptr %11, !dbg !432
}

; Function Attrs: nounwind allocsize(0)
declare !dbg !433 noalias ptr @malloc(i64 noundef) #3

; Function Attrs: nounwind uwtable
define dso_local ptr @list_sequence(i32 noundef %0, i32 noundef %1) #0 !dbg !440 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  store i32 %0, ptr %3, align 4, !tbaa !345
    #dbg_declare(ptr %3, !444, !DIExpression(), !451)
  store i32 %1, ptr %4, align 4, !tbaa !345
    #dbg_declare(ptr %4, !445, !DIExpression(), !452)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !453
    #dbg_declare(ptr %5, !446, !DIExpression(), !454)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !453
    #dbg_declare(ptr %6, !447, !DIExpression(), !455)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !453
    #dbg_declare(ptr %7, !448, !DIExpression(), !456)
  call void @llvm.lifetime.start.p0(ptr %8) #7, !dbg !453
    #dbg_declare(ptr %8, !449, !DIExpression(), !457)
  call void @llvm.lifetime.start.p0(ptr %9) #7, !dbg !458
    #dbg_declare(ptr %9, !450, !DIExpression(), !459)
  %10 = load i32, ptr %3, align 4, !dbg !460, !tbaa !345
  %11 = load i32, ptr %4, align 4, !dbg !462, !tbaa !345
  %12 = icmp sgt i32 %10, %11, !dbg !463
  br i1 %12, label %13, label %17, !dbg !464

13:                                               ; preds = %2
  %14 = load i32, ptr %3, align 4, !dbg !465, !tbaa !345
  store i32 %14, ptr %6, align 4, !dbg !467, !tbaa !345
  %15 = load i32, ptr %4, align 4, !dbg !468, !tbaa !345
  store i32 %15, ptr %3, align 4, !dbg !469, !tbaa !345
  %16 = load i32, ptr %6, align 4, !dbg !470, !tbaa !345
  store i32 %16, ptr %4, align 4, !dbg !471, !tbaa !345
  br label %17, !dbg !472

17:                                               ; preds = %13, %2
  %18 = load i32, ptr %4, align 4, !dbg !473, !tbaa !345
  %19 = load i32, ptr %3, align 4, !dbg !474, !tbaa !345
  %20 = sub nsw i32 %18, %19, !dbg !475
  %21 = add nsw i32 %20, 1, !dbg !476
  store i32 %21, ptr %5, align 4, !dbg !477, !tbaa !345
  %22 = load i32, ptr %5, align 4, !dbg !478, !tbaa !345
  %23 = add nsw i32 %22, 1, !dbg !479
  %24 = sext i32 %23 to i64, !dbg !480
  %25 = mul i64 %24, 24, !dbg !481
  %26 = call noalias ptr @malloc(i64 noundef %25) #8, !dbg !482
  store ptr %26, ptr %9, align 8, !dbg !483, !tbaa !91
  %27 = load i32, ptr %3, align 4, !dbg !484, !tbaa !345
  %28 = add nsw i32 %27, -1, !dbg !485
  store i32 %28, ptr %3, align 4, !dbg !486, !tbaa !345
  store i32 0, ptr %7, align 4, !dbg !487, !tbaa !345
  store i32 1, ptr %8, align 4, !dbg !489, !tbaa !345
  br label %29, !dbg !490

29:                                               ; preds = %61, %17
  %30 = load i32, ptr %7, align 4, !dbg !491, !tbaa !345
  %31 = load i32, ptr %5, align 4, !dbg !493, !tbaa !345
  %32 = icmp slt i32 %30, %31, !dbg !494
  br i1 %32, label %33, label %66, !dbg !495

33:                                               ; preds = %29
  %34 = load ptr, ptr %9, align 8, !dbg !496, !tbaa !91
  %35 = load i32, ptr %7, align 4, !dbg !498, !tbaa !345
  %36 = add nsw i32 %35, 1, !dbg !499
  %37 = sext i32 %36 to i64, !dbg !496
  %38 = getelementptr inbounds %struct.DLL, ptr %34, i64 %37, !dbg !500
  %39 = load ptr, ptr %9, align 8, !dbg !501, !tbaa !91
  %40 = load i32, ptr %7, align 4, !dbg !502, !tbaa !345
  %41 = sext i32 %40 to i64, !dbg !501
  %42 = getelementptr inbounds %struct.DLL, ptr %39, i64 %41, !dbg !501
  %43 = getelementptr inbounds nuw %struct.DLL, ptr %42, i32 0, i32 1, !dbg !503
  store ptr %38, ptr %43, align 8, !dbg !504, !tbaa !108
  %44 = load ptr, ptr %9, align 8, !dbg !505, !tbaa !91
  %45 = load i32, ptr %8, align 4, !dbg !506, !tbaa !345
  %46 = sub nsw i32 %45, 1, !dbg !507
  %47 = sext i32 %46 to i64, !dbg !505
  %48 = getelementptr inbounds %struct.DLL, ptr %44, i64 %47, !dbg !508
  %49 = load ptr, ptr %9, align 8, !dbg !509, !tbaa !91
  %50 = load i32, ptr %8, align 4, !dbg !510, !tbaa !345
  %51 = sext i32 %50 to i64, !dbg !509
  %52 = getelementptr inbounds %struct.DLL, ptr %49, i64 %51, !dbg !509
  %53 = getelementptr inbounds nuw %struct.DLL, ptr %52, i32 0, i32 2, !dbg !511
  store ptr %48, ptr %53, align 8, !dbg !512, !tbaa !101
  %54 = load i32, ptr %3, align 4, !dbg !513, !tbaa !345
  %55 = add nsw i32 %54, 1, !dbg !514
  store i32 %55, ptr %3, align 4, !dbg !515, !tbaa !345
  %56 = load ptr, ptr %9, align 8, !dbg !516, !tbaa !91
  %57 = load i32, ptr %7, align 4, !dbg !517, !tbaa !345
  %58 = sext i32 %57 to i64, !dbg !516
  %59 = getelementptr inbounds %struct.DLL, ptr %56, i64 %58, !dbg !516
  %60 = getelementptr inbounds nuw %struct.DLL, ptr %59, i32 0, i32 0, !dbg !518
  store i32 %54, ptr %60, align 8, !dbg !519, !tbaa !124
  br label %61, !dbg !520

61:                                               ; preds = %33
  %62 = load i32, ptr %7, align 4, !dbg !521, !tbaa !345
  %63 = add nsw i32 %62, 1, !dbg !522
  store i32 %63, ptr %7, align 4, !dbg !523, !tbaa !345
  %64 = load i32, ptr %8, align 4, !dbg !524, !tbaa !345
  %65 = add nsw i32 %64, 1, !dbg !525
  store i32 %65, ptr %8, align 4, !dbg !526, !tbaa !345
  br label %29, !dbg !527, !llvm.loop !528

66:                                               ; preds = %29
  %67 = load ptr, ptr %9, align 8, !dbg !531, !tbaa !91
  %68 = load i32, ptr %5, align 4, !dbg !532, !tbaa !345
  %69 = sext i32 %68 to i64, !dbg !531
  %70 = getelementptr inbounds %struct.DLL, ptr %67, i64 %69, !dbg !533
  %71 = load ptr, ptr %9, align 8, !dbg !534, !tbaa !91
  %72 = getelementptr inbounds %struct.DLL, ptr %71, i64 0, !dbg !534
  %73 = getelementptr inbounds nuw %struct.DLL, ptr %72, i32 0, i32 2, !dbg !535
  store ptr %70, ptr %73, align 8, !dbg !536, !tbaa !101
  %74 = load ptr, ptr %9, align 8, !dbg !537, !tbaa !91
  %75 = getelementptr inbounds %struct.DLL, ptr %74, i64 0, !dbg !538
  %76 = load ptr, ptr %9, align 8, !dbg !539, !tbaa !91
  %77 = load i32, ptr %5, align 4, !dbg !540, !tbaa !345
  %78 = sext i32 %77 to i64, !dbg !539
  %79 = getelementptr inbounds %struct.DLL, ptr %76, i64 %78, !dbg !539
  %80 = getelementptr inbounds nuw %struct.DLL, ptr %79, i32 0, i32 1, !dbg !541
  store ptr %75, ptr %80, align 8, !dbg !542, !tbaa !108
  %81 = load ptr, ptr %9, align 8, !dbg !543, !tbaa !91
  %82 = load i32, ptr %5, align 4, !dbg !544, !tbaa !345
  %83 = sub nsw i32 %82, 1, !dbg !545
  %84 = sext i32 %83 to i64, !dbg !543
  %85 = getelementptr inbounds %struct.DLL, ptr %81, i64 %84, !dbg !546
  %86 = load ptr, ptr %9, align 8, !dbg !547, !tbaa !91
  %87 = load i32, ptr %5, align 4, !dbg !548, !tbaa !345
  %88 = sext i32 %87 to i64, !dbg !547
  %89 = getelementptr inbounds %struct.DLL, ptr %86, i64 %88, !dbg !547
  %90 = getelementptr inbounds nuw %struct.DLL, ptr %89, i32 0, i32 2, !dbg !549
  store ptr %85, ptr %90, align 8, !dbg !550, !tbaa !101
  %91 = load i32, ptr %3, align 4, !dbg !551, !tbaa !345
  %92 = load ptr, ptr %9, align 8, !dbg !552, !tbaa !91
  %93 = load i32, ptr %5, align 4, !dbg !553, !tbaa !345
  %94 = sext i32 %93 to i64, !dbg !552
  %95 = getelementptr inbounds %struct.DLL, ptr %92, i64 %94, !dbg !552
  %96 = getelementptr inbounds nuw %struct.DLL, ptr %95, i32 0, i32 0, !dbg !554
  store i32 %91, ptr %96, align 8, !dbg !555, !tbaa !124
  %97 = load i32, ptr %5, align 4, !dbg !556, !tbaa !345
  %98 = load ptr, ptr %9, align 8, !dbg !557, !tbaa !91
  %99 = getelementptr inbounds %struct.DLL, ptr %98, i64 0, !dbg !557
  %100 = getelementptr inbounds nuw %struct.DLL, ptr %99, i32 0, i32 0, !dbg !558
  store i32 %97, ptr %100, align 8, !dbg !559, !tbaa !124
  %101 = load ptr, ptr %9, align 8, !dbg !560, !tbaa !91
  call void @llvm.lifetime.end.p0(ptr %9) #7, !dbg !561
  call void @llvm.lifetime.end.p0(ptr %8) #7, !dbg !561
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !561
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !561
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !561
  ret ptr %101, !dbg !562
}

; Function Attrs: nounwind uwtable
define dso_local ptr @list_copy(ptr noundef %0) #0 !dbg !563 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !91
    #dbg_declare(ptr %2, !565, !DIExpression(), !571)
  call void @llvm.lifetime.start.p0(ptr %3) #7, !dbg !572
    #dbg_declare(ptr %3, !566, !DIExpression(), !573)
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !572
    #dbg_declare(ptr %4, !567, !DIExpression(), !574)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !572
    #dbg_declare(ptr %5, !568, !DIExpression(), !575)
  %8 = load ptr, ptr %2, align 8, !dbg !576, !tbaa !91
  %9 = call i32 @list_length(ptr noundef %8), !dbg !577
  store i32 %9, ptr %5, align 4, !dbg !578, !tbaa !345
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !579
    #dbg_declare(ptr %6, !569, !DIExpression(), !580)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !579
    #dbg_declare(ptr %7, !570, !DIExpression(), !581)
  %10 = load i32, ptr %5, align 4, !dbg !582, !tbaa !345
  %11 = add nsw i32 %10, 1, !dbg !583
  %12 = sext i32 %11 to i64, !dbg !584
  %13 = mul i64 %12, 24, !dbg !585
  %14 = call noalias ptr @malloc(i64 noundef %13) #8, !dbg !586
  store ptr %14, ptr %7, align 8, !dbg !587, !tbaa !91
  store i32 0, ptr %3, align 4, !dbg !588, !tbaa !345
  store i32 1, ptr %4, align 4, !dbg !590, !tbaa !345
  %15 = load ptr, ptr %2, align 8, !dbg !591, !tbaa !91
  store ptr %15, ptr %6, align 8, !dbg !592, !tbaa !91
  br label %16, !dbg !593

16:                                               ; preds = %47, %1
  %17 = load i32, ptr %3, align 4, !dbg !594, !tbaa !345
  %18 = load i32, ptr %5, align 4, !dbg !596, !tbaa !345
  %19 = icmp slt i32 %17, %18, !dbg !597
  br i1 %19, label %20, label %55, !dbg !598

20:                                               ; preds = %16
  %21 = load ptr, ptr %7, align 8, !dbg !599, !tbaa !91
  %22 = load i32, ptr %4, align 4, !dbg !601, !tbaa !345
  %23 = sext i32 %22 to i64, !dbg !599
  %24 = getelementptr inbounds %struct.DLL, ptr %21, i64 %23, !dbg !602
  %25 = load ptr, ptr %7, align 8, !dbg !603, !tbaa !91
  %26 = load i32, ptr %3, align 4, !dbg !604, !tbaa !345
  %27 = sext i32 %26 to i64, !dbg !603
  %28 = getelementptr inbounds %struct.DLL, ptr %25, i64 %27, !dbg !603
  %29 = getelementptr inbounds nuw %struct.DLL, ptr %28, i32 0, i32 1, !dbg !605
  store ptr %24, ptr %29, align 8, !dbg !606, !tbaa !108
  %30 = load ptr, ptr %7, align 8, !dbg !607, !tbaa !91
  %31 = load i32, ptr %3, align 4, !dbg !608, !tbaa !345
  %32 = sext i32 %31 to i64, !dbg !607
  %33 = getelementptr inbounds %struct.DLL, ptr %30, i64 %32, !dbg !609
  %34 = load ptr, ptr %7, align 8, !dbg !610, !tbaa !91
  %35 = load i32, ptr %4, align 4, !dbg !611, !tbaa !345
  %36 = sext i32 %35 to i64, !dbg !610
  %37 = getelementptr inbounds %struct.DLL, ptr %34, i64 %36, !dbg !610
  %38 = getelementptr inbounds nuw %struct.DLL, ptr %37, i32 0, i32 2, !dbg !612
  store ptr %33, ptr %38, align 8, !dbg !613, !tbaa !101
  %39 = load ptr, ptr %6, align 8, !dbg !614, !tbaa !91
  %40 = getelementptr inbounds nuw %struct.DLL, ptr %39, i32 0, i32 0, !dbg !615
  %41 = load i32, ptr %40, align 8, !dbg !616, !tbaa !124
  %42 = load ptr, ptr %7, align 8, !dbg !617, !tbaa !91
  %43 = load i32, ptr %3, align 4, !dbg !618, !tbaa !345
  %44 = sext i32 %43 to i64, !dbg !617
  %45 = getelementptr inbounds %struct.DLL, ptr %42, i64 %44, !dbg !617
  %46 = getelementptr inbounds nuw %struct.DLL, ptr %45, i32 0, i32 0, !dbg !619
  store i32 %41, ptr %46, align 8, !dbg !620, !tbaa !124
  br label %47, !dbg !621

47:                                               ; preds = %20
  %48 = load i32, ptr %3, align 4, !dbg !622, !tbaa !345
  %49 = add nsw i32 %48, 1, !dbg !623
  store i32 %49, ptr %3, align 4, !dbg !624, !tbaa !345
  %50 = load i32, ptr %4, align 4, !dbg !625, !tbaa !345
  %51 = add nsw i32 %50, 1, !dbg !626
  store i32 %51, ptr %4, align 4, !dbg !627, !tbaa !345
  %52 = load ptr, ptr %6, align 8, !dbg !628, !tbaa !91
  %53 = getelementptr inbounds nuw %struct.DLL, ptr %52, i32 0, i32 1, !dbg !629
  %54 = load ptr, ptr %53, align 8, !dbg !630, !tbaa !108
  store ptr %54, ptr %6, align 8, !dbg !631, !tbaa !91
  br label %16, !dbg !632, !llvm.loop !633

55:                                               ; preds = %16
  %56 = load ptr, ptr %7, align 8, !dbg !636, !tbaa !91
  %57 = load i32, ptr %5, align 4, !dbg !637, !tbaa !345
  %58 = sext i32 %57 to i64, !dbg !636
  %59 = getelementptr inbounds %struct.DLL, ptr %56, i64 %58, !dbg !638
  %60 = load ptr, ptr %7, align 8, !dbg !639, !tbaa !91
  %61 = getelementptr inbounds %struct.DLL, ptr %60, i64 0, !dbg !639
  %62 = getelementptr inbounds nuw %struct.DLL, ptr %61, i32 0, i32 2, !dbg !640
  store ptr %59, ptr %62, align 8, !dbg !641, !tbaa !101
  %63 = load ptr, ptr %7, align 8, !dbg !642, !tbaa !91
  %64 = getelementptr inbounds %struct.DLL, ptr %63, i64 0, !dbg !643
  %65 = load ptr, ptr %7, align 8, !dbg !644, !tbaa !91
  %66 = load i32, ptr %5, align 4, !dbg !645, !tbaa !345
  %67 = sext i32 %66 to i64, !dbg !644
  %68 = getelementptr inbounds %struct.DLL, ptr %65, i64 %67, !dbg !644
  %69 = getelementptr inbounds nuw %struct.DLL, ptr %68, i32 0, i32 1, !dbg !646
  store ptr %64, ptr %69, align 8, !dbg !647, !tbaa !108
  %70 = load ptr, ptr %2, align 8, !dbg !648, !tbaa !91
  %71 = call ptr @list_last(ptr noundef %70), !dbg !649
  %72 = getelementptr inbounds nuw %struct.DLL, ptr %71, i32 0, i32 0, !dbg !650
  %73 = load i32, ptr %72, align 8, !dbg !651, !tbaa !124
  %74 = load ptr, ptr %7, align 8, !dbg !652, !tbaa !91
  %75 = load i32, ptr %5, align 4, !dbg !653, !tbaa !345
  %76 = sext i32 %75 to i64, !dbg !652
  %77 = getelementptr inbounds %struct.DLL, ptr %74, i64 %76, !dbg !652
  %78 = getelementptr inbounds nuw %struct.DLL, ptr %77, i32 0, i32 0, !dbg !654
  store i32 %73, ptr %78, align 8, !dbg !655, !tbaa !124
  %79 = load ptr, ptr %7, align 8, !dbg !656, !tbaa !91
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !657
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !657
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !657
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !657
  call void @llvm.lifetime.end.p0(ptr %3) #7, !dbg !657
  ret ptr %79, !dbg !658
}

; Function Attrs: nounwind uwtable
define internal ptr @list_last(ptr noundef %0) #0 !dbg !659 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !91
    #dbg_declare(ptr %2, !661, !DIExpression(), !662)
  %3 = load ptr, ptr %2, align 8, !dbg !663, !tbaa !91
  %4 = getelementptr inbounds nuw %struct.DLL, ptr %3, i32 0, i32 2, !dbg !664
  %5 = load ptr, ptr %4, align 8, !dbg !665, !tbaa !101
  ret ptr %5, !dbg !666
}

; Function Attrs: nounwind uwtable
define dso_local void @list_reverse(ptr noundef %0) #0 !dbg !667 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !91
    #dbg_declare(ptr %2, !671, !DIExpression(), !674)
  call void @llvm.lifetime.start.p0(ptr %3) #7, !dbg !675
    #dbg_declare(ptr %3, !672, !DIExpression(), !676)
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !675
    #dbg_declare(ptr %4, !673, !DIExpression(), !677)
  %5 = load ptr, ptr %2, align 8, !dbg !678, !tbaa !91
  store ptr %5, ptr %4, align 8, !dbg !679, !tbaa !91
  br label %6, !dbg !680

6:                                                ; preds = %19, %1
  %7 = load ptr, ptr %4, align 8, !dbg !681, !tbaa !91
  %8 = getelementptr inbounds nuw %struct.DLL, ptr %7, i32 0, i32 1, !dbg !683
  %9 = load ptr, ptr %8, align 8, !dbg !684, !tbaa !108
  store ptr %9, ptr %3, align 8, !dbg !685, !tbaa !91
  %10 = load ptr, ptr %4, align 8, !dbg !686, !tbaa !91
  %11 = getelementptr inbounds nuw %struct.DLL, ptr %10, i32 0, i32 2, !dbg !687
  %12 = load ptr, ptr %11, align 8, !dbg !688, !tbaa !101
  %13 = load ptr, ptr %4, align 8, !dbg !689, !tbaa !91
  %14 = getelementptr inbounds nuw %struct.DLL, ptr %13, i32 0, i32 1, !dbg !690
  store ptr %12, ptr %14, align 8, !dbg !691, !tbaa !108
  %15 = load ptr, ptr %3, align 8, !dbg !692, !tbaa !91
  %16 = load ptr, ptr %4, align 8, !dbg !693, !tbaa !91
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 2, !dbg !694
  store ptr %15, ptr %17, align 8, !dbg !695, !tbaa !101
  %18 = load ptr, ptr %3, align 8, !dbg !696, !tbaa !91
  store ptr %18, ptr %4, align 8, !dbg !697, !tbaa !91
  br label %19, !dbg !698

19:                                               ; preds = %6
  %20 = load ptr, ptr %4, align 8, !dbg !699, !tbaa !91
  %21 = load ptr, ptr %2, align 8, !dbg !700, !tbaa !91
  %22 = icmp ne ptr %20, %21, !dbg !701
  br i1 %22, label %6, label %23, !dbg !702, !llvm.loop !703

23:                                               ; preds = %19
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !705
  call void @llvm.lifetime.end.p0(ptr %3) #7, !dbg !705
  ret void, !dbg !706
}

; Function Attrs: nounwind uwtable
define dso_local i32 @test_lists() #0 !dbg !707 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #7, !dbg !715
    #dbg_declare(ptr %1, !711, !DIExpression(), !716)
  store i32 0, ptr %1, align 4, !dbg !717, !tbaa !345
  call void @llvm.lifetime.start.p0(ptr %2) #7, !dbg !718
    #dbg_declare(ptr %2, !712, !DIExpression(), !719)
  %5 = call ptr @list_sequence(i32 noundef 1, i32 noundef 100), !dbg !720
  store ptr %5, ptr %2, align 8, !dbg !721, !tbaa !91
  call void @llvm.lifetime.start.p0(ptr %3) #7, !dbg !722
    #dbg_declare(ptr %3, !713, !DIExpression(), !723)
  %6 = load ptr, ptr %2, align 8, !dbg !724, !tbaa !91
  %7 = call ptr @list_copy(ptr noundef %6), !dbg !725
  store ptr %7, ptr %3, align 8, !dbg !726, !tbaa !91
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !727
    #dbg_declare(ptr %4, !714, !DIExpression(), !728)
  %8 = call ptr @list_new(), !dbg !729
  store ptr %8, ptr %4, align 8, !dbg !730, !tbaa !91
  %9 = load ptr, ptr %3, align 8, !dbg !731, !tbaa !91
  %10 = load ptr, ptr %2, align 8, !dbg !733, !tbaa !91
  %11 = call i32 @list_equal(ptr noundef %9, ptr noundef %10), !dbg !734
  %12 = icmp ne i32 %11, 0, !dbg !735
  br i1 %12, label %15, label %13, !dbg !736

13:                                               ; preds = %0
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !737
  call void @exit(i32 noundef 1) #9, !dbg !739
  unreachable, !dbg !739

15:                                               ; preds = %0
  br label %16, !dbg !740

16:                                               ; preds = %21, %15
  %17 = load ptr, ptr %3, align 8, !dbg !741, !tbaa !91
  %18 = call i32 @list_empty(ptr noundef %17), !dbg !742
  %19 = icmp ne i32 %18, 0, !dbg !743
  %20 = xor i1 %19, true, !dbg !744
  br i1 %20, label %21, label %25, !dbg !745

21:                                               ; preds = %16
  %22 = load ptr, ptr %4, align 8, !dbg !746, !tbaa !91
  %23 = load ptr, ptr %3, align 8, !dbg !748, !tbaa !91
  %24 = call ptr @list_pop_head(ptr noundef %23), !dbg !749
  call void @list_push_tail(ptr noundef %22, ptr noundef %24), !dbg !750
  br label %16, !dbg !740, !llvm.loop !751

25:                                               ; preds = %16
  %26 = load ptr, ptr %3, align 8, !dbg !753, !tbaa !91
  %27 = call i32 @list_empty(ptr noundef %26), !dbg !755
  %28 = icmp ne i32 %27, 0, !dbg !756
  br i1 %28, label %31, label %29, !dbg !757

29:                                               ; preds = %25
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.5), !dbg !758
  call void @exit(i32 noundef 1) #9, !dbg !760
  unreachable, !dbg !760

31:                                               ; preds = %25
  br label %32, !dbg !761

32:                                               ; preds = %37, %31
  %33 = load ptr, ptr %4, align 8, !dbg !762, !tbaa !91
  %34 = call i32 @list_empty(ptr noundef %33), !dbg !763
  %35 = icmp ne i32 %34, 0, !dbg !764
  %36 = xor i1 %35, true, !dbg !765
  br i1 %36, label %37, label %41, !dbg !766

37:                                               ; preds = %32
  %38 = load ptr, ptr %3, align 8, !dbg !767, !tbaa !91
  %39 = load ptr, ptr %4, align 8, !dbg !769, !tbaa !91
  %40 = call ptr @list_pop_tail(ptr noundef %39), !dbg !770
  call void @list_push_tail(ptr noundef %38, ptr noundef %40), !dbg !771
  br label %32, !dbg !761, !llvm.loop !772

41:                                               ; preds = %32
  %42 = load ptr, ptr %4, align 8, !dbg !774, !tbaa !91
  %43 = call i32 @list_empty(ptr noundef %42), !dbg !776
  %44 = icmp ne i32 %43, 0, !dbg !777
  br i1 %44, label %47, label %45, !dbg !778

45:                                               ; preds = %41
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str.6), !dbg !779
  call void @exit(i32 noundef 1) #9, !dbg !781
  unreachable, !dbg !781

47:                                               ; preds = %41
  %48 = load ptr, ptr %2, align 8, !dbg !782, !tbaa !91
  call void @list_reverse(ptr noundef %48), !dbg !783
  %49 = load ptr, ptr %2, align 8, !dbg !784, !tbaa !91
  %50 = call ptr @list_first(ptr noundef %49), !dbg !786
  %51 = getelementptr inbounds nuw %struct.DLL, ptr %50, i32 0, i32 0, !dbg !787
  %52 = load i32, ptr %51, align 8, !dbg !787, !tbaa !124
  %53 = icmp ne i32 %52, 100, !dbg !788
  br i1 %53, label %54, label %60, !dbg !789

54:                                               ; preds = %47
  %55 = load ptr, ptr %2, align 8, !dbg !790, !tbaa !91
  %56 = call ptr @list_first(ptr noundef %55), !dbg !792
  %57 = getelementptr inbounds nuw %struct.DLL, ptr %56, i32 0, i32 0, !dbg !793
  %58 = load i32, ptr %57, align 8, !dbg !793, !tbaa !124
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef 100, i32 noundef %58), !dbg !794
  call void @exit(i32 noundef 1) #9, !dbg !795
  unreachable, !dbg !795

60:                                               ; preds = %47
  %61 = load ptr, ptr %2, align 8, !dbg !796, !tbaa !91
  %62 = call ptr @list_last(ptr noundef %61), !dbg !798
  %63 = getelementptr inbounds nuw %struct.DLL, ptr %62, i32 0, i32 0, !dbg !799
  %64 = load i32, ptr %63, align 8, !dbg !799, !tbaa !124
  %65 = icmp ne i32 %64, 1, !dbg !800
  br i1 %65, label %66, label %72, !dbg !801

66:                                               ; preds = %60
  %67 = load ptr, ptr %2, align 8, !dbg !802, !tbaa !91
  %68 = call ptr @list_last(ptr noundef %67), !dbg !804
  %69 = getelementptr inbounds nuw %struct.DLL, ptr %68, i32 0, i32 0, !dbg !805
  %70 = load i32, ptr %69, align 8, !dbg !805, !tbaa !124
  %71 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef 100, i32 noundef %70), !dbg !806
  call void @exit(i32 noundef 1) #9, !dbg !807
  unreachable, !dbg !807

72:                                               ; preds = %60
  %73 = load ptr, ptr %3, align 8, !dbg !808, !tbaa !91
  %74 = call ptr @list_first(ptr noundef %73), !dbg !810
  %75 = getelementptr inbounds nuw %struct.DLL, ptr %74, i32 0, i32 0, !dbg !811
  %76 = load i32, ptr %75, align 8, !dbg !811, !tbaa !124
  %77 = icmp ne i32 %76, 100, !dbg !812
  br i1 %77, label %78, label %84, !dbg !813

78:                                               ; preds = %72
  %79 = load ptr, ptr %3, align 8, !dbg !814, !tbaa !91
  %80 = call ptr @list_first(ptr noundef %79), !dbg !816
  %81 = getelementptr inbounds nuw %struct.DLL, ptr %80, i32 0, i32 0, !dbg !817
  %82 = load i32, ptr %81, align 8, !dbg !817, !tbaa !124
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef 100, i32 noundef %82), !dbg !818
  call void @exit(i32 noundef 1) #9, !dbg !819
  unreachable, !dbg !819

84:                                               ; preds = %72
  %85 = load ptr, ptr %3, align 8, !dbg !820, !tbaa !91
  %86 = call ptr @list_last(ptr noundef %85), !dbg !822
  %87 = getelementptr inbounds nuw %struct.DLL, ptr %86, i32 0, i32 0, !dbg !823
  %88 = load i32, ptr %87, align 8, !dbg !823, !tbaa !124
  %89 = icmp ne i32 %88, 1, !dbg !824
  br i1 %89, label %90, label %96, !dbg !825

90:                                               ; preds = %84
  %91 = load ptr, ptr %3, align 8, !dbg !826, !tbaa !91
  %92 = call ptr @list_last(ptr noundef %91), !dbg !828
  %93 = getelementptr inbounds nuw %struct.DLL, ptr %92, i32 0, i32 0, !dbg !829
  %94 = load i32, ptr %93, align 8, !dbg !829, !tbaa !124
  %95 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef 100, i32 noundef %94), !dbg !830
  call void @exit(i32 noundef 1) #9, !dbg !831
  unreachable, !dbg !831

96:                                               ; preds = %84
  %97 = load ptr, ptr %2, align 8, !dbg !832, !tbaa !91
  %98 = call i32 @list_length(ptr noundef %97), !dbg !834
  %99 = icmp ne i32 %98, 100, !dbg !835
  br i1 %99, label %100, label %104, !dbg !836

100:                                              ; preds = %96
  %101 = load ptr, ptr %2, align 8, !dbg !837, !tbaa !91
  %102 = call i32 @list_length(ptr noundef %101), !dbg !839
  %103 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef 100, i32 noundef %102), !dbg !840
  call void @exit(i32 noundef 1) #9, !dbg !841
  unreachable, !dbg !841

104:                                              ; preds = %96
  %105 = load ptr, ptr %2, align 8, !dbg !842, !tbaa !91
  %106 = load ptr, ptr %3, align 8, !dbg !844, !tbaa !91
  %107 = call i32 @list_equal(ptr noundef %105, ptr noundef %106), !dbg !845
  %108 = icmp ne i32 %107, 0, !dbg !846
  br i1 %108, label %111, label %109, !dbg !847

109:                                              ; preds = %104
  %110 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !848
  call void @exit(i32 noundef 1) #9, !dbg !850
  unreachable, !dbg !850

111:                                              ; preds = %104
  %112 = load ptr, ptr %2, align 8, !dbg !851, !tbaa !91
  %113 = call i32 @list_length(ptr noundef %112), !dbg !852
  store i32 %113, ptr %1, align 4, !dbg !853, !tbaa !345
  %114 = load ptr, ptr %2, align 8, !dbg !854, !tbaa !91
  call void @free(ptr noundef %114) #7, !dbg !855
  %115 = load ptr, ptr %3, align 8, !dbg !856, !tbaa !91
  call void @free(ptr noundef %115) #7, !dbg !857
  %116 = load ptr, ptr %4, align 8, !dbg !858, !tbaa !91
  call void @free(ptr noundef %116) #7, !dbg !859
  %117 = load i32, ptr %1, align 4, !dbg !860, !tbaa !345
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !861
  call void @llvm.lifetime.end.p0(ptr %3) #7, !dbg !861
  call void @llvm.lifetime.end.p0(ptr %2) #7, !dbg !861
  call void @llvm.lifetime.end.p0(ptr %1) #7, !dbg !861
  ret i32 %117, !dbg !862
}

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #4

; Function Attrs: nounwind uwtable
define internal ptr @list_first(ptr noundef %0) #0 !dbg !863 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !91
    #dbg_declare(ptr %2, !865, !DIExpression(), !866)
  %3 = load ptr, ptr %2, align 8, !dbg !867, !tbaa !91
  %4 = getelementptr inbounds nuw %struct.DLL, ptr %3, i32 0, i32 1, !dbg !868
  %5 = load ptr, ptr %4, align 8, !dbg !869, !tbaa !108
  ret ptr %5, !dbg !870
}

; Function Attrs: nounwind
declare !dbg !871 void @free(ptr noundef) #5

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !874 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !345
    #dbg_declare(ptr %4, !878, !DIExpression(), !882)
  store ptr %1, ptr %5, align 8, !tbaa !883
    #dbg_declare(ptr %5, !879, !DIExpression(), !886)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !887
    #dbg_declare(ptr %6, !880, !DIExpression(), !888)
  %8 = load i32, ptr %4, align 4, !dbg !889, !tbaa !345
  %9 = icmp eq i32 %8, 2, !dbg !890
  br i1 %9, label %10, label %15, !dbg !891

10:                                               ; preds = %2
  %11 = load ptr, ptr %5, align 8, !dbg !892, !tbaa !883
  %12 = getelementptr inbounds ptr, ptr %11, i64 1, !dbg !892
  %13 = load ptr, ptr %12, align 8, !dbg !892, !tbaa !331
  %14 = call i32 @atoi(ptr noundef %13) #10, !dbg !893
  br label %16, !dbg !894

15:                                               ; preds = %2
  br label %16, !dbg !894

16:                                               ; preds = %15, %10
  %17 = phi i32 [ %14, %10 ], [ 3000000, %15 ], !dbg !895
  store i32 %17, ptr %6, align 4, !dbg !896, !tbaa !345
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !897
    #dbg_declare(ptr %7, !881, !DIExpression(), !898)
  store i32 0, ptr %7, align 4, !dbg !899, !tbaa !345
  br label %18, !dbg !900

18:                                               ; preds = %22, %16
  %19 = load i32, ptr %6, align 4, !dbg !901, !tbaa !345
  %20 = add nsw i32 %19, -1, !dbg !902
  store i32 %20, ptr %6, align 4, !dbg !903, !tbaa !345
  %21 = icmp ne i32 %19, 0, !dbg !904
  br i1 %21, label %22, label %24, !dbg !905

22:                                               ; preds = %18
  %23 = call i32 @test_lists(), !dbg !906
  store i32 %23, ptr %7, align 4, !dbg !907, !tbaa !345
  br label %18, !dbg !900, !llvm.loop !908

24:                                               ; preds = %18
  %25 = load i32, ptr %7, align 4, !dbg !910, !tbaa !345
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %25), !dbg !911
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !912
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !912
  ret i32 0, !dbg !913
}

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #6 !dbg !914 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !331
    #dbg_declare(ptr %2, !916, !DIExpression(), !917)
  %3 = load ptr, ptr %2, align 8, !dbg !918, !tbaa !331
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #7, !dbg !919
  %5 = trunc i64 %4 to i32, !dbg !920
  ret i32 %5, !dbg !921
}

; Function Attrs: nounwind
declare !dbg !922 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nounwind }
attributes #8 = { nounwind allocsize(0) }
attributes #9 = { noreturn nounwind }
attributes #10 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!58}
!llvm.module.flags = !{!73, !74, !75, !76, !77}
!llvm.ident = !{!78}
!llvm.errno.tbaa = !{!79}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 79, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c", directory: ".", checksumkind: CSK_MD5, checksum: "753652da08de2ced3f8754569e524eb1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 81, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 28)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 84, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 272, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 34)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 85, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 248, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 31)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 153, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 216, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 27)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !2, line: 161, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 200, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 25)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !2, line: 171, type: !29, isLocal: true, isDefinition: true)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !2, line: 178, type: !36, isLocal: true, isDefinition: true)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 336, elements: !37)
!37 = !{!38}
!38 = !DISubrange(count: 42)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !2, line: 184, type: !41, isLocal: true, isDefinition: true)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 296, elements: !42)
!42 = !{!43}
!43 = !DISubrange(count: 37)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(scope: null, file: !2, line: 190, type: !36, isLocal: true, isDefinition: true)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(scope: null, file: !2, line: 202, type: !48, isLocal: true, isDefinition: true)
!48 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 280, elements: !49)
!49 = !{!50}
!50 = !DISubrange(count: 35)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(scope: null, file: !2, line: 208, type: !24, isLocal: true, isDefinition: true)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(scope: null, file: !2, line: 228, type: !55, isLocal: true, isDefinition: true)
!55 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !56)
!56 = !{!57}
!57 = !DISubrange(count: 4)
!58 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !59, globals: !72, splitDebugInlining: false, nameTableKind: None)
!59 = !{!60, !65, !69, !71}
!60 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !61, size: 64)
!61 = !DIDerivedType(tag: DW_TAG_typedef, name: "DLL", file: !2, line: 19, baseType: !62)
!62 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "DLL", file: !2, line: 15, size: 192, elements: !63)
!63 = !{!64, !66, !68}
!64 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !62, file: !2, line: 16, baseType: !65, size: 32)
!65 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!66 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !62, file: !2, line: 17, baseType: !67, size: 64, offset: 64)
!67 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !62, size: 64)
!68 = !DIDerivedType(tag: DW_TAG_member, name: "prev", scope: !62, file: !2, line: 18, baseType: !67, size: 64, offset: 128)
!69 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !70, size: 64)
!70 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!71 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!72 = !{!0, !7, !12, !17, !22, !27, !32, !34, !39, !44, !46, !51, !53}
!73 = !{i32 7, !"Dwarf Version", i32 5}
!74 = !{i32 2, !"Debug Info Version", i32 3}
!75 = !{i32 8, !"PIC Level", i32 2}
!76 = !{i32 7, !"PIE Level", i32 2}
!77 = !{i32 7, !"uwtable", i32 2}
!78 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!79 = !{!80, !81, i64 0}
!80 = !{!"__libc_errno", !81, i64 0}
!81 = !{!"int", !82, i64 0}
!82 = !{!"omnipotent char", !83, i64 0}
!83 = !{!"Simple C/C++ TBAA"}
!84 = distinct !DISubprogram(name: "list_push_tail", scope: !2, file: !2, line: 26, type: !85, scopeLine: 26, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !87, keyInstructions: true)
!85 = !DISubroutineType(types: !86)
!86 = !{null, !60, !60}
!87 = !{!88, !89, !90}
!88 = !DILocalVariable(name: "head", arg: 1, scope: !84, file: !2, line: 26, type: !60)
!89 = !DILocalVariable(name: "item", arg: 2, scope: !84, file: !2, line: 26, type: !60)
!90 = !DILocalVariable(name: "tail", scope: !84, file: !2, line: 27, type: !60)
!91 = !{!92, !92, i64 0}
!92 = !{!"p1 _ZTS3DLL", !93, i64 0}
!93 = !{!"any pointer", !82, i64 0}
!94 = !DILocation(line: 26, column: 26, scope: !84)
!95 = !DILocation(line: 26, column: 37, scope: !84)
!96 = !DILocation(line: 27, column: 3, scope: !84)
!97 = !DILocation(line: 27, column: 8, scope: !84)
!98 = !DILocation(line: 27, column: 15, scope: !84)
!99 = !DILocation(line: 27, column: 21, scope: !84)
!100 = !DILocation(line: 27, column: 21, scope: !84, atomGroup: 1, atomRank: 2)
!101 = !{!102, !92, i64 16}
!102 = !{!"DLL", !81, i64 0, !92, i64 8, !92, i64 16}
!103 = !DILocation(line: 27, column: 8, scope: !84, atomGroup: 1, atomRank: 1)
!104 = !DILocation(line: 28, column: 16, scope: !84, atomGroup: 2, atomRank: 2)
!105 = !DILocation(line: 28, column: 3, scope: !84)
!106 = !DILocation(line: 28, column: 9, scope: !84)
!107 = !DILocation(line: 28, column: 14, scope: !84, atomGroup: 2, atomRank: 1)
!108 = !{!102, !92, i64 8}
!109 = !DILocation(line: 29, column: 16, scope: !84, atomGroup: 3, atomRank: 2)
!110 = !DILocation(line: 29, column: 3, scope: !84)
!111 = !DILocation(line: 29, column: 9, scope: !84)
!112 = !DILocation(line: 29, column: 14, scope: !84, atomGroup: 3, atomRank: 1)
!113 = !DILocation(line: 30, column: 16, scope: !84, atomGroup: 4, atomRank: 2)
!114 = !DILocation(line: 30, column: 3, scope: !84)
!115 = !DILocation(line: 30, column: 9, scope: !84)
!116 = !DILocation(line: 30, column: 14, scope: !84, atomGroup: 4, atomRank: 1)
!117 = !DILocation(line: 31, column: 16, scope: !84, atomGroup: 5, atomRank: 2)
!118 = !DILocation(line: 31, column: 3, scope: !84)
!119 = !DILocation(line: 31, column: 9, scope: !84)
!120 = !DILocation(line: 31, column: 14, scope: !84, atomGroup: 5, atomRank: 1)
!121 = !DILocation(line: 32, column: 3, scope: !84)
!122 = !DILocation(line: 32, column: 9, scope: !84)
!123 = !DILocation(line: 32, column: 12, scope: !84)
!124 = !{!102, !81, i64 0}
!125 = !DILocation(line: 32, column: 12, scope: !84, atomGroup: 6, atomRank: 2)
!126 = !DILocation(line: 32, column: 12, scope: !84, atomGroup: 6, atomRank: 1)
!127 = !DILocation(line: 33, column: 1, scope: !84)
!128 = !DILocation(line: 33, column: 1, scope: !84, atomGroup: 7, atomRank: 1)
!129 = distinct !DISubprogram(name: "list_pop_tail", scope: !2, file: !2, line: 35, type: !130, scopeLine: 35, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !132, keyInstructions: true)
!130 = !DISubroutineType(types: !131)
!131 = !{!60, !60}
!132 = !{!133, !134, !135}
!133 = !DILocalVariable(name: "head", arg: 1, scope: !129, file: !2, line: 35, type: !60)
!134 = !DILocalVariable(name: "prev", scope: !129, file: !2, line: 36, type: !60)
!135 = !DILocalVariable(name: "tail", scope: !129, file: !2, line: 36, type: !60)
!136 = !DILocation(line: 35, column: 25, scope: !129)
!137 = !DILocation(line: 36, column: 3, scope: !129)
!138 = !DILocation(line: 36, column: 8, scope: !129)
!139 = !DILocation(line: 36, column: 15, scope: !129)
!140 = !DILocation(line: 37, column: 18, scope: !141)
!141 = distinct !DILexicalBlock(scope: !129, file: !2, line: 37, column: 7)
!142 = !DILocation(line: 37, column: 7, scope: !141)
!143 = !DILocation(line: 37, column: 7, scope: !141, atomGroup: 1, atomRank: 2)
!144 = !DILocation(line: 37, column: 7, scope: !141, atomGroup: 1, atomRank: 1)
!145 = !DILocation(line: 37, column: 25, scope: !141, atomGroup: 2, atomRank: 1)
!146 = !DILocation(line: 38, column: 10, scope: !129)
!147 = !DILocation(line: 38, column: 16, scope: !129)
!148 = !DILocation(line: 38, column: 16, scope: !129, atomGroup: 3, atomRank: 2)
!149 = !DILocation(line: 38, column: 8, scope: !129, atomGroup: 3, atomRank: 1)
!150 = !DILocation(line: 39, column: 10, scope: !129)
!151 = !DILocation(line: 39, column: 16, scope: !129)
!152 = !DILocation(line: 39, column: 16, scope: !129, atomGroup: 4, atomRank: 2)
!153 = !DILocation(line: 39, column: 8, scope: !129, atomGroup: 4, atomRank: 1)
!154 = !DILocation(line: 40, column: 16, scope: !129, atomGroup: 5, atomRank: 2)
!155 = !DILocation(line: 40, column: 3, scope: !129)
!156 = !DILocation(line: 40, column: 9, scope: !129)
!157 = !DILocation(line: 40, column: 14, scope: !129, atomGroup: 5, atomRank: 1)
!158 = !DILocation(line: 41, column: 16, scope: !129, atomGroup: 6, atomRank: 2)
!159 = !DILocation(line: 41, column: 3, scope: !129)
!160 = !DILocation(line: 41, column: 9, scope: !129)
!161 = !DILocation(line: 41, column: 14, scope: !129, atomGroup: 6, atomRank: 1)
!162 = !DILocation(line: 42, column: 3, scope: !129)
!163 = !DILocation(line: 42, column: 9, scope: !129)
!164 = !DILocation(line: 42, column: 12, scope: !129)
!165 = !DILocation(line: 42, column: 12, scope: !129, atomGroup: 7, atomRank: 2)
!166 = !DILocation(line: 42, column: 12, scope: !129, atomGroup: 7, atomRank: 1)
!167 = !DILocation(line: 43, column: 10, scope: !129, atomGroup: 8, atomRank: 2)
!168 = !DILocation(line: 43, column: 3, scope: !129, atomGroup: 8, atomRank: 1)
!169 = !DILocation(line: 44, column: 1, scope: !129)
!170 = !DILocation(line: 44, column: 1, scope: !129, atomGroup: 9, atomRank: 2)
!171 = !DILocation(line: 44, column: 1, scope: !129, atomGroup: 9, atomRank: 1)
!172 = distinct !DISubprogram(name: "list_empty", scope: !2, file: !2, line: 22, type: !173, scopeLine: 22, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !175, keyInstructions: true)
!173 = !DISubroutineType(types: !174)
!174 = !{!65, !60}
!175 = !{!176}
!176 = !DILocalVariable(name: "head", arg: 1, scope: !172, file: !2, line: 22, type: !60)
!177 = !DILocation(line: 22, column: 28, scope: !172)
!178 = !DILocation(line: 22, column: 55, scope: !172)
!179 = !DILocation(line: 22, column: 43, scope: !172)
!180 = !DILocation(line: 22, column: 61, scope: !172, atomGroup: 1, atomRank: 3)
!181 = !DILocation(line: 22, column: 61, scope: !172, atomGroup: 1, atomRank: 2)
!182 = !DILocation(line: 22, column: 36, scope: !172, atomGroup: 1, atomRank: 1)
!183 = distinct !DISubprogram(name: "list_push_head", scope: !2, file: !2, line: 46, type: !85, scopeLine: 46, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !184, keyInstructions: true)
!184 = !{!185, !186, !187}
!185 = !DILocalVariable(name: "head", arg: 1, scope: !183, file: !2, line: 46, type: !60)
!186 = !DILocalVariable(name: "item", arg: 2, scope: !183, file: !2, line: 46, type: !60)
!187 = !DILocalVariable(name: "next", scope: !183, file: !2, line: 47, type: !60)
!188 = !DILocation(line: 46, column: 26, scope: !183)
!189 = !DILocation(line: 46, column: 37, scope: !183)
!190 = !DILocation(line: 47, column: 3, scope: !183)
!191 = !DILocation(line: 47, column: 8, scope: !183)
!192 = !DILocation(line: 47, column: 15, scope: !183)
!193 = !DILocation(line: 47, column: 21, scope: !183)
!194 = !DILocation(line: 47, column: 21, scope: !183, atomGroup: 1, atomRank: 2)
!195 = !DILocation(line: 47, column: 8, scope: !183, atomGroup: 1, atomRank: 1)
!196 = !DILocation(line: 48, column: 16, scope: !183, atomGroup: 2, atomRank: 2)
!197 = !DILocation(line: 48, column: 3, scope: !183)
!198 = !DILocation(line: 48, column: 9, scope: !183)
!199 = !DILocation(line: 48, column: 14, scope: !183, atomGroup: 2, atomRank: 1)
!200 = !DILocation(line: 49, column: 16, scope: !183, atomGroup: 3, atomRank: 2)
!201 = !DILocation(line: 49, column: 3, scope: !183)
!202 = !DILocation(line: 49, column: 9, scope: !183)
!203 = !DILocation(line: 49, column: 14, scope: !183, atomGroup: 3, atomRank: 1)
!204 = !DILocation(line: 50, column: 16, scope: !183, atomGroup: 4, atomRank: 2)
!205 = !DILocation(line: 50, column: 3, scope: !183)
!206 = !DILocation(line: 50, column: 9, scope: !183)
!207 = !DILocation(line: 50, column: 14, scope: !183, atomGroup: 4, atomRank: 1)
!208 = !DILocation(line: 51, column: 16, scope: !183, atomGroup: 5, atomRank: 2)
!209 = !DILocation(line: 51, column: 3, scope: !183)
!210 = !DILocation(line: 51, column: 9, scope: !183)
!211 = !DILocation(line: 51, column: 14, scope: !183, atomGroup: 5, atomRank: 1)
!212 = !DILocation(line: 52, column: 3, scope: !183)
!213 = !DILocation(line: 52, column: 9, scope: !183)
!214 = !DILocation(line: 52, column: 12, scope: !183)
!215 = !DILocation(line: 52, column: 12, scope: !183, atomGroup: 6, atomRank: 2)
!216 = !DILocation(line: 52, column: 12, scope: !183, atomGroup: 6, atomRank: 1)
!217 = !DILocation(line: 53, column: 1, scope: !183)
!218 = !DILocation(line: 53, column: 1, scope: !183, atomGroup: 7, atomRank: 1)
!219 = distinct !DISubprogram(name: "list_pop_head", scope: !2, file: !2, line: 55, type: !130, scopeLine: 55, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !220, keyInstructions: true)
!220 = !{!221, !222}
!221 = !DILocalVariable(name: "head", arg: 1, scope: !219, file: !2, line: 55, type: !60)
!222 = !DILocalVariable(name: "next", scope: !219, file: !2, line: 56, type: !60)
!223 = !DILocation(line: 55, column: 25, scope: !219)
!224 = !DILocation(line: 56, column: 3, scope: !219)
!225 = !DILocation(line: 56, column: 8, scope: !219)
!226 = !DILocation(line: 57, column: 18, scope: !227)
!227 = distinct !DILexicalBlock(scope: !219, file: !2, line: 57, column: 7)
!228 = !DILocation(line: 57, column: 7, scope: !227)
!229 = !DILocation(line: 57, column: 7, scope: !227, atomGroup: 1, atomRank: 2)
!230 = !DILocation(line: 57, column: 7, scope: !227, atomGroup: 1, atomRank: 1)
!231 = !DILocation(line: 57, column: 25, scope: !227, atomGroup: 2, atomRank: 1)
!232 = !DILocation(line: 58, column: 10, scope: !219)
!233 = !DILocation(line: 58, column: 16, scope: !219)
!234 = !DILocation(line: 58, column: 16, scope: !219, atomGroup: 3, atomRank: 2)
!235 = !DILocation(line: 58, column: 8, scope: !219, atomGroup: 3, atomRank: 1)
!236 = !DILocation(line: 59, column: 16, scope: !219)
!237 = !DILocation(line: 59, column: 22, scope: !219)
!238 = !DILocation(line: 59, column: 22, scope: !219, atomGroup: 4, atomRank: 2)
!239 = !DILocation(line: 59, column: 3, scope: !219)
!240 = !DILocation(line: 59, column: 9, scope: !219)
!241 = !DILocation(line: 59, column: 14, scope: !219, atomGroup: 4, atomRank: 1)
!242 = !DILocation(line: 60, column: 22, scope: !219, atomGroup: 5, atomRank: 2)
!243 = !DILocation(line: 60, column: 3, scope: !219)
!244 = !DILocation(line: 60, column: 9, scope: !219)
!245 = !DILocation(line: 60, column: 15, scope: !219)
!246 = !DILocation(line: 60, column: 20, scope: !219, atomGroup: 5, atomRank: 1)
!247 = !DILocation(line: 61, column: 3, scope: !219)
!248 = !DILocation(line: 61, column: 9, scope: !219)
!249 = !DILocation(line: 61, column: 12, scope: !219)
!250 = !DILocation(line: 61, column: 12, scope: !219, atomGroup: 6, atomRank: 2)
!251 = !DILocation(line: 61, column: 12, scope: !219, atomGroup: 6, atomRank: 1)
!252 = !DILocation(line: 62, column: 10, scope: !219, atomGroup: 7, atomRank: 2)
!253 = !DILocation(line: 62, column: 3, scope: !219, atomGroup: 7, atomRank: 1)
!254 = !DILocation(line: 63, column: 1, scope: !219)
!255 = !DILocation(line: 63, column: 1, scope: !219, atomGroup: 8, atomRank: 2)
!256 = !DILocation(line: 63, column: 1, scope: !219, atomGroup: 8, atomRank: 1)
!257 = distinct !DISubprogram(name: "list_equal", scope: !2, file: !2, line: 65, type: !258, scopeLine: 65, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !260, keyInstructions: true)
!258 = !DISubroutineType(types: !259)
!259 = !{!65, !60, !60}
!260 = !{!261, !262, !263, !264}
!261 = !DILocalVariable(name: "x", arg: 1, scope: !257, file: !2, line: 65, type: !60)
!262 = !DILocalVariable(name: "y", arg: 2, scope: !257, file: !2, line: 65, type: !60)
!263 = !DILocalVariable(name: "xp", scope: !257, file: !2, line: 66, type: !60)
!264 = !DILocalVariable(name: "yp", scope: !257, file: !2, line: 66, type: !60)
!265 = !DILocation(line: 65, column: 21, scope: !257)
!266 = !DILocation(line: 65, column: 29, scope: !257)
!267 = !DILocation(line: 66, column: 3, scope: !257)
!268 = !DILocation(line: 66, column: 8, scope: !257)
!269 = !DILocation(line: 66, column: 13, scope: !257)
!270 = !DILocation(line: 68, column: 11, scope: !271, atomGroup: 1, atomRank: 2)
!271 = distinct !DILexicalBlock(scope: !257, file: !2, line: 68, column: 3)
!272 = !DILocation(line: 68, column: 10, scope: !271, atomGroup: 1, atomRank: 1)
!273 = !DILocation(line: 68, column: 17, scope: !271, atomGroup: 2, atomRank: 2)
!274 = !DILocation(line: 68, column: 16, scope: !271, atomGroup: 2, atomRank: 1)
!275 = !DILocation(line: 68, column: 8, scope: !271)
!276 = !DILocation(line: 68, column: 20, scope: !277)
!277 = distinct !DILexicalBlock(scope: !271, file: !2, line: 68, column: 3)
!278 = !DILocation(line: 68, column: 24, scope: !277)
!279 = !DILocation(line: 68, column: 32, scope: !277)
!280 = !DILocation(line: 68, column: 29, scope: !277, atomGroup: 3, atomRank: 1)
!281 = !DILocation(line: 68, column: 3, scope: !271, atomGroup: 4, atomRank: 1)
!282 = !DILocation(line: 69, column: 9, scope: !283)
!283 = distinct !DILexicalBlock(scope: !284, file: !2, line: 69, column: 9)
!284 = distinct !DILexicalBlock(scope: !277, file: !2, line: 68, column: 61)
!285 = !DILocation(line: 69, column: 13, scope: !283)
!286 = !DILocation(line: 69, column: 20, scope: !283)
!287 = !DILocation(line: 69, column: 24, scope: !283)
!288 = !DILocation(line: 69, column: 17, scope: !283, atomGroup: 5, atomRank: 2)
!289 = !DILocation(line: 69, column: 17, scope: !283, atomGroup: 5, atomRank: 1)
!290 = !DILocation(line: 69, column: 29, scope: !283, atomGroup: 6, atomRank: 1)
!291 = !DILocation(line: 70, column: 3, scope: !284, atomGroup: 9, atomRank: 1)
!292 = !DILocation(line: 68, column: 38, scope: !277)
!293 = !DILocation(line: 68, column: 42, scope: !277)
!294 = !DILocation(line: 68, column: 42, scope: !277, atomGroup: 7, atomRank: 2)
!295 = !DILocation(line: 68, column: 37, scope: !277, atomGroup: 7, atomRank: 1)
!296 = !DILocation(line: 68, column: 51, scope: !277)
!297 = !DILocation(line: 68, column: 55, scope: !277)
!298 = !DILocation(line: 68, column: 55, scope: !277, atomGroup: 8, atomRank: 2)
!299 = !DILocation(line: 68, column: 50, scope: !277, atomGroup: 8, atomRank: 1)
!300 = !DILocation(line: 68, column: 3, scope: !277)
!301 = distinct !{!301, !302, !303, !304}
!302 = !DILocation(line: 68, column: 3, scope: !271)
!303 = !DILocation(line: 70, column: 3, scope: !271)
!304 = !{!"llvm.loop.mustprogress"}
!305 = !DILocation(line: 71, column: 7, scope: !306)
!306 = distinct !DILexicalBlock(scope: !257, file: !2, line: 71, column: 7)
!307 = !DILocation(line: 71, column: 11, scope: !306)
!308 = !DILocation(line: 71, column: 18, scope: !306)
!309 = !DILocation(line: 71, column: 22, scope: !306)
!310 = !DILocation(line: 71, column: 15, scope: !306, atomGroup: 10, atomRank: 2)
!311 = !DILocation(line: 71, column: 15, scope: !306, atomGroup: 10, atomRank: 1)
!312 = !DILocation(line: 71, column: 27, scope: !306, atomGroup: 11, atomRank: 1)
!313 = !DILocation(line: 72, column: 10, scope: !257)
!314 = !DILocation(line: 72, column: 14, scope: !257)
!315 = !DILocation(line: 72, column: 22, scope: !257)
!316 = !DILocation(line: 72, column: 19, scope: !257, atomGroup: 12, atomRank: 3)
!317 = !DILocation(line: 72, column: 19, scope: !257, atomGroup: 12, atomRank: 2)
!318 = !DILocation(line: 72, column: 3, scope: !257, atomGroup: 12, atomRank: 1)
!319 = !DILocation(line: 73, column: 1, scope: !257)
!320 = !DILocation(line: 73, column: 1, scope: !257, atomGroup: 13, atomRank: 2)
!321 = !DILocation(line: 73, column: 1, scope: !257, atomGroup: 13, atomRank: 1)
!322 = distinct !DISubprogram(name: "list_print", scope: !2, file: !2, line: 75, type: !323, scopeLine: 75, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !325, keyInstructions: true)
!323 = !DISubroutineType(types: !324)
!324 = !{null, !70, !60}
!325 = !{!326, !327, !328, !329, !330}
!326 = !DILocalVariable(name: "msg", arg: 1, scope: !322, file: !2, line: 75, type: !70)
!327 = !DILocalVariable(name: "x", arg: 2, scope: !322, file: !2, line: 75, type: !60)
!328 = !DILocalVariable(name: "xp", scope: !322, file: !2, line: 76, type: !60)
!329 = !DILocalVariable(name: "first", scope: !322, file: !2, line: 76, type: !60)
!330 = !DILocalVariable(name: "i", scope: !322, file: !2, line: 77, type: !65)
!331 = !{!332, !332, i64 0}
!332 = !{!"p1 omnipotent char", !93, i64 0}
!333 = !DILocation(line: 75, column: 23, scope: !322)
!334 = !DILocation(line: 75, column: 33, scope: !322)
!335 = !DILocation(line: 76, column: 3, scope: !322)
!336 = !DILocation(line: 76, column: 8, scope: !322)
!337 = !DILocation(line: 76, column: 13, scope: !322)
!338 = !DILocation(line: 76, column: 21, scope: !322)
!339 = !DILocation(line: 76, column: 24, scope: !322)
!340 = !DILocation(line: 76, column: 24, scope: !322, atomGroup: 1, atomRank: 2)
!341 = !DILocation(line: 76, column: 13, scope: !322, atomGroup: 1, atomRank: 1)
!342 = !DILocation(line: 77, column: 3, scope: !322)
!343 = !DILocation(line: 77, column: 7, scope: !322)
!344 = !DILocation(line: 77, column: 7, scope: !322, atomGroup: 2, atomRank: 1)
!345 = !{!81, !81, i64 0}
!346 = !DILocation(line: 78, column: 8, scope: !322)
!347 = !DILocation(line: 78, column: 3, scope: !322)
!348 = !DILocation(line: 79, column: 38, scope: !322)
!349 = !DILocation(line: 79, column: 26, scope: !322)
!350 = !DILocation(line: 79, column: 3, scope: !322)
!351 = !DILocation(line: 80, column: 11, scope: !352)
!352 = distinct !DILexicalBlock(scope: !322, file: !2, line: 80, column: 3)
!353 = !DILocation(line: 80, column: 14, scope: !352)
!354 = !DILocation(line: 80, column: 14, scope: !352, atomGroup: 3, atomRank: 2)
!355 = !DILocation(line: 80, column: 10, scope: !352, atomGroup: 3, atomRank: 1)
!356 = !DILocation(line: 80, column: 8, scope: !352)
!357 = !DILocation(line: 80, column: 20, scope: !358)
!358 = distinct !DILexicalBlock(scope: !352, file: !2, line: 80, column: 3)
!359 = !DILocation(line: 80, column: 24, scope: !358)
!360 = !DILocation(line: 80, column: 32, scope: !358)
!361 = !DILocation(line: 80, column: 29, scope: !358, atomGroup: 4, atomRank: 1)
!362 = !DILocation(line: 80, column: 3, scope: !352, atomGroup: 5, atomRank: 1)
!363 = !DILocation(line: 81, column: 44, scope: !364)
!364 = distinct !DILexicalBlock(scope: !358, file: !2, line: 80, column: 52)
!365 = !DILocation(line: 81, column: 44, scope: !364, atomGroup: 6, atomRank: 2)
!366 = !DILocation(line: 81, column: 44, scope: !364, atomGroup: 6, atomRank: 1)
!367 = !DILocation(line: 82, column: 12, scope: !364)
!368 = !DILocation(line: 82, column: 16, scope: !364)
!369 = !DILocation(line: 82, column: 21, scope: !364)
!370 = !DILocation(line: 82, column: 25, scope: !364)
!371 = !DILocation(line: 82, column: 31, scope: !364)
!372 = !DILocation(line: 82, column: 36, scope: !364)
!373 = !DILocation(line: 82, column: 40, scope: !364)
!374 = !DILocation(line: 82, column: 46, scope: !364)
!375 = !DILocation(line: 81, column: 5, scope: !364)
!376 = !DILocation(line: 83, column: 3, scope: !364, atomGroup: 8, atomRank: 1)
!377 = !DILocation(line: 80, column: 42, scope: !358)
!378 = !DILocation(line: 80, column: 46, scope: !358)
!379 = !DILocation(line: 80, column: 46, scope: !358, atomGroup: 7, atomRank: 2)
!380 = !DILocation(line: 80, column: 41, scope: !358, atomGroup: 7, atomRank: 1)
!381 = !DILocation(line: 80, column: 3, scope: !358)
!382 = distinct !{!382, !383, !384, !304}
!383 = !DILocation(line: 80, column: 3, scope: !352)
!384 = !DILocation(line: 83, column: 3, scope: !352)
!385 = !DILocation(line: 84, column: 3, scope: !322)
!386 = !DILocation(line: 85, column: 45, scope: !322)
!387 = !DILocation(line: 85, column: 49, scope: !322)
!388 = !DILocation(line: 85, column: 55, scope: !322)
!389 = !DILocation(line: 85, column: 3, scope: !322)
!390 = !DILocation(line: 86, column: 1, scope: !322)
!391 = !DILocation(line: 86, column: 1, scope: !322, atomGroup: 9, atomRank: 1)
!392 = !DISubprogram(name: "puts", scope: !393, file: !393, line: 718, type: !394, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!393 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!394 = !DISubroutineType(types: !395)
!395 = !{!65, !396}
!396 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !397, size: 64)
!397 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!398 = !DISubprogram(name: "printf", scope: !393, file: !393, line: 370, type: !399, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!399 = !DISubroutineType(types: !400)
!400 = !{!65, !401, null}
!401 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !396)
!402 = distinct !DISubprogram(name: "list_length", scope: !2, file: !2, line: 21, type: !173, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !403, keyInstructions: true)
!403 = !{!404}
!404 = !DILocalVariable(name: "head", arg: 1, scope: !402, file: !2, line: 21, type: !60)
!405 = !DILocation(line: 21, column: 29, scope: !402)
!406 = !DILocation(line: 21, column: 44, scope: !402)
!407 = !DILocation(line: 21, column: 50, scope: !402)
!408 = !DILocation(line: 21, column: 50, scope: !402, atomGroup: 1, atomRank: 2)
!409 = !DILocation(line: 21, column: 37, scope: !402, atomGroup: 1, atomRank: 1)
!410 = distinct !DISubprogram(name: "list_new", scope: !2, file: !2, line: 88, type: !411, scopeLine: 88, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !413, keyInstructions: true)
!411 = !DISubroutineType(types: !412)
!412 = !{!60}
!413 = !{!414}
!414 = !DILocalVariable(name: "l", scope: !410, file: !2, line: 89, type: !60)
!415 = !DILocation(line: 89, column: 3, scope: !410)
!416 = !DILocation(line: 89, column: 8, scope: !410)
!417 = !DILocation(line: 89, column: 19, scope: !410, atomGroup: 1, atomRank: 2)
!418 = !DILocation(line: 89, column: 8, scope: !410, atomGroup: 1, atomRank: 1)
!419 = !DILocation(line: 90, column: 13, scope: !410, atomGroup: 2, atomRank: 2)
!420 = !DILocation(line: 90, column: 3, scope: !410)
!421 = !DILocation(line: 90, column: 6, scope: !410)
!422 = !DILocation(line: 90, column: 11, scope: !410, atomGroup: 2, atomRank: 1)
!423 = !DILocation(line: 91, column: 13, scope: !410, atomGroup: 3, atomRank: 2)
!424 = !DILocation(line: 91, column: 3, scope: !410)
!425 = !DILocation(line: 91, column: 6, scope: !410)
!426 = !DILocation(line: 91, column: 11, scope: !410, atomGroup: 3, atomRank: 1)
!427 = !DILocation(line: 92, column: 3, scope: !410)
!428 = !DILocation(line: 92, column: 6, scope: !410)
!429 = !DILocation(line: 92, column: 10, scope: !410, atomGroup: 4, atomRank: 1)
!430 = !DILocation(line: 93, column: 10, scope: !410, atomGroup: 6, atomRank: 2)
!431 = !DILocation(line: 94, column: 1, scope: !410)
!432 = !DILocation(line: 93, column: 3, scope: !410, atomGroup: 6, atomRank: 1)
!433 = !DISubprogram(name: "malloc", scope: !434, file: !434, line: 676, type: !435, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!434 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!435 = !DISubroutineType(types: !436)
!436 = !{!71, !437}
!437 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !438, line: 18, baseType: !439)
!438 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!439 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!440 = distinct !DISubprogram(name: "list_sequence", scope: !2, file: !2, line: 97, type: !441, scopeLine: 97, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !443, keyInstructions: true)
!441 = !DISubroutineType(types: !442)
!442 = !{!60, !65, !65}
!443 = !{!444, !445, !446, !447, !448, !449, !450}
!444 = !DILocalVariable(name: "from", arg: 1, scope: !440, file: !2, line: 97, type: !65)
!445 = !DILocalVariable(name: "to", arg: 2, scope: !440, file: !2, line: 97, type: !65)
!446 = !DILocalVariable(name: "size", scope: !440, file: !2, line: 98, type: !65)
!447 = !DILocalVariable(name: "tmp", scope: !440, file: !2, line: 98, type: !65)
!448 = !DILocalVariable(name: "i", scope: !440, file: !2, line: 98, type: !65)
!449 = !DILocalVariable(name: "j", scope: !440, file: !2, line: 98, type: !65)
!450 = !DILocalVariable(name: "l", scope: !440, file: !2, line: 99, type: !60)
!451 = !DILocation(line: 97, column: 24, scope: !440)
!452 = !DILocation(line: 97, column: 34, scope: !440)
!453 = !DILocation(line: 98, column: 3, scope: !440)
!454 = !DILocation(line: 98, column: 7, scope: !440)
!455 = !DILocation(line: 98, column: 13, scope: !440)
!456 = !DILocation(line: 98, column: 18, scope: !440)
!457 = !DILocation(line: 98, column: 21, scope: !440)
!458 = !DILocation(line: 99, column: 3, scope: !440)
!459 = !DILocation(line: 99, column: 8, scope: !440)
!460 = !DILocation(line: 100, column: 7, scope: !461)
!461 = distinct !DILexicalBlock(scope: !440, file: !2, line: 100, column: 7)
!462 = !DILocation(line: 100, column: 14, scope: !461)
!463 = !DILocation(line: 100, column: 12, scope: !461, atomGroup: 1, atomRank: 2)
!464 = !DILocation(line: 100, column: 12, scope: !461, atomGroup: 1, atomRank: 1)
!465 = !DILocation(line: 101, column: 11, scope: !466, atomGroup: 2, atomRank: 2)
!466 = distinct !DILexicalBlock(scope: !461, file: !2, line: 100, column: 18)
!467 = !DILocation(line: 101, column: 9, scope: !466, atomGroup: 2, atomRank: 1)
!468 = !DILocation(line: 101, column: 24, scope: !466, atomGroup: 3, atomRank: 2)
!469 = !DILocation(line: 101, column: 22, scope: !466, atomGroup: 3, atomRank: 1)
!470 = !DILocation(line: 101, column: 33, scope: !466, atomGroup: 4, atomRank: 2)
!471 = !DILocation(line: 101, column: 31, scope: !466, atomGroup: 4, atomRank: 1)
!472 = !DILocation(line: 102, column: 3, scope: !466)
!473 = !DILocation(line: 103, column: 10, scope: !440)
!474 = !DILocation(line: 103, column: 15, scope: !440)
!475 = !DILocation(line: 103, column: 13, scope: !440)
!476 = !DILocation(line: 103, column: 20, scope: !440, atomGroup: 5, atomRank: 2)
!477 = !DILocation(line: 103, column: 8, scope: !440, atomGroup: 5, atomRank: 1)
!478 = !DILocation(line: 104, column: 22, scope: !440)
!479 = !DILocation(line: 104, column: 26, scope: !440)
!480 = !DILocation(line: 104, column: 21, scope: !440)
!481 = !DILocation(line: 104, column: 30, scope: !440)
!482 = !DILocation(line: 104, column: 14, scope: !440, atomGroup: 6, atomRank: 2)
!483 = !DILocation(line: 104, column: 5, scope: !440, atomGroup: 6, atomRank: 1)
!484 = !DILocation(line: 105, column: 7, scope: !440)
!485 = !DILocation(line: 105, column: 7, scope: !440, atomGroup: 7, atomRank: 2)
!486 = !DILocation(line: 105, column: 7, scope: !440, atomGroup: 7, atomRank: 1)
!487 = !DILocation(line: 106, column: 9, scope: !488, atomGroup: 8, atomRank: 1)
!488 = distinct !DILexicalBlock(scope: !440, file: !2, line: 106, column: 3)
!489 = !DILocation(line: 106, column: 14, scope: !488, atomGroup: 9, atomRank: 1)
!490 = !DILocation(line: 106, column: 8, scope: !488)
!491 = !DILocation(line: 106, column: 18, scope: !492)
!492 = distinct !DILexicalBlock(scope: !488, file: !2, line: 106, column: 3)
!493 = !DILocation(line: 106, column: 20, scope: !492)
!494 = !DILocation(line: 106, column: 19, scope: !492, atomGroup: 10, atomRank: 1)
!495 = !DILocation(line: 106, column: 3, scope: !488, atomGroup: 11, atomRank: 1)
!496 = !DILocation(line: 107, column: 18, scope: !497)
!497 = distinct !DILexicalBlock(scope: !492, file: !2, line: 106, column: 36)
!498 = !DILocation(line: 107, column: 20, scope: !497)
!499 = !DILocation(line: 107, column: 21, scope: !497)
!500 = !DILocation(line: 107, column: 18, scope: !497, atomGroup: 12, atomRank: 2)
!501 = !DILocation(line: 107, column: 5, scope: !497)
!502 = !DILocation(line: 107, column: 7, scope: !497)
!503 = !DILocation(line: 107, column: 10, scope: !497)
!504 = !DILocation(line: 107, column: 15, scope: !497, atomGroup: 12, atomRank: 1)
!505 = !DILocation(line: 108, column: 18, scope: !497)
!506 = !DILocation(line: 108, column: 20, scope: !497)
!507 = !DILocation(line: 108, column: 21, scope: !497)
!508 = !DILocation(line: 108, column: 18, scope: !497, atomGroup: 13, atomRank: 2)
!509 = !DILocation(line: 108, column: 5, scope: !497)
!510 = !DILocation(line: 108, column: 7, scope: !497)
!511 = !DILocation(line: 108, column: 10, scope: !497)
!512 = !DILocation(line: 108, column: 15, scope: !497, atomGroup: 13, atomRank: 1)
!513 = !DILocation(line: 109, column: 20, scope: !497, atomGroup: 14, atomRank: 2)
!514 = !DILocation(line: 109, column: 20, scope: !497, atomGroup: 15, atomRank: 2)
!515 = !DILocation(line: 109, column: 20, scope: !497, atomGroup: 15, atomRank: 1)
!516 = !DILocation(line: 109, column: 5, scope: !497)
!517 = !DILocation(line: 109, column: 7, scope: !497)
!518 = !DILocation(line: 109, column: 10, scope: !497)
!519 = !DILocation(line: 109, column: 14, scope: !497, atomGroup: 14, atomRank: 1)
!520 = !DILocation(line: 110, column: 3, scope: !497, atomGroup: 18, atomRank: 1)
!521 = !DILocation(line: 106, column: 26, scope: !492)
!522 = !DILocation(line: 106, column: 26, scope: !492, atomGroup: 16, atomRank: 2)
!523 = !DILocation(line: 106, column: 26, scope: !492, atomGroup: 16, atomRank: 1)
!524 = !DILocation(line: 106, column: 31, scope: !492)
!525 = !DILocation(line: 106, column: 31, scope: !492, atomGroup: 17, atomRank: 2)
!526 = !DILocation(line: 106, column: 31, scope: !492, atomGroup: 17, atomRank: 1)
!527 = !DILocation(line: 106, column: 3, scope: !492)
!528 = distinct !{!528, !529, !530, !304}
!529 = !DILocation(line: 106, column: 3, scope: !488)
!530 = !DILocation(line: 110, column: 3, scope: !488)
!531 = !DILocation(line: 111, column: 16, scope: !440)
!532 = !DILocation(line: 111, column: 18, scope: !440)
!533 = !DILocation(line: 111, column: 16, scope: !440, atomGroup: 19, atomRank: 2)
!534 = !DILocation(line: 111, column: 3, scope: !440)
!535 = !DILocation(line: 111, column: 8, scope: !440)
!536 = !DILocation(line: 111, column: 13, scope: !440, atomGroup: 19, atomRank: 1)
!537 = !DILocation(line: 112, column: 19, scope: !440)
!538 = !DILocation(line: 112, column: 19, scope: !440, atomGroup: 20, atomRank: 2)
!539 = !DILocation(line: 112, column: 3, scope: !440)
!540 = !DILocation(line: 112, column: 5, scope: !440)
!541 = !DILocation(line: 112, column: 11, scope: !440)
!542 = !DILocation(line: 112, column: 16, scope: !440, atomGroup: 20, atomRank: 1)
!543 = !DILocation(line: 113, column: 19, scope: !440)
!544 = !DILocation(line: 113, column: 21, scope: !440)
!545 = !DILocation(line: 113, column: 25, scope: !440)
!546 = !DILocation(line: 113, column: 19, scope: !440, atomGroup: 21, atomRank: 2)
!547 = !DILocation(line: 113, column: 3, scope: !440)
!548 = !DILocation(line: 113, column: 5, scope: !440)
!549 = !DILocation(line: 113, column: 11, scope: !440)
!550 = !DILocation(line: 113, column: 16, scope: !440, atomGroup: 21, atomRank: 1)
!551 = !DILocation(line: 114, column: 17, scope: !440, atomGroup: 22, atomRank: 2)
!552 = !DILocation(line: 114, column: 3, scope: !440)
!553 = !DILocation(line: 114, column: 5, scope: !440)
!554 = !DILocation(line: 114, column: 11, scope: !440)
!555 = !DILocation(line: 114, column: 15, scope: !440, atomGroup: 22, atomRank: 1)
!556 = !DILocation(line: 115, column: 14, scope: !440, atomGroup: 23, atomRank: 2)
!557 = !DILocation(line: 115, column: 3, scope: !440)
!558 = !DILocation(line: 115, column: 8, scope: !440)
!559 = !DILocation(line: 115, column: 12, scope: !440, atomGroup: 23, atomRank: 1)
!560 = !DILocation(line: 116, column: 10, scope: !440, atomGroup: 25, atomRank: 2)
!561 = !DILocation(line: 117, column: 1, scope: !440)
!562 = !DILocation(line: 116, column: 3, scope: !440, atomGroup: 25, atomRank: 1)
!563 = distinct !DISubprogram(name: "list_copy", scope: !2, file: !2, line: 118, type: !130, scopeLine: 118, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !564, keyInstructions: true)
!564 = !{!565, !566, !567, !568, !569, !570}
!565 = !DILocalVariable(name: "x", arg: 1, scope: !563, file: !2, line: 118, type: !60)
!566 = !DILocalVariable(name: "i", scope: !563, file: !2, line: 119, type: !65)
!567 = !DILocalVariable(name: "j", scope: !563, file: !2, line: 119, type: !65)
!568 = !DILocalVariable(name: "size", scope: !563, file: !2, line: 119, type: !65)
!569 = !DILocalVariable(name: "xp", scope: !563, file: !2, line: 120, type: !60)
!570 = !DILocalVariable(name: "l", scope: !563, file: !2, line: 120, type: !60)
!571 = !DILocation(line: 118, column: 21, scope: !563)
!572 = !DILocation(line: 119, column: 3, scope: !563)
!573 = !DILocation(line: 119, column: 7, scope: !563)
!574 = !DILocation(line: 119, column: 10, scope: !563)
!575 = !DILocation(line: 119, column: 13, scope: !563)
!576 = !DILocation(line: 119, column: 32, scope: !563)
!577 = !DILocation(line: 119, column: 20, scope: !563, atomGroup: 1, atomRank: 2)
!578 = !DILocation(line: 119, column: 13, scope: !563, atomGroup: 1, atomRank: 1)
!579 = !DILocation(line: 120, column: 3, scope: !563)
!580 = !DILocation(line: 120, column: 8, scope: !563)
!581 = !DILocation(line: 120, column: 13, scope: !563)
!582 = !DILocation(line: 120, column: 32, scope: !563)
!583 = !DILocation(line: 120, column: 36, scope: !563)
!584 = !DILocation(line: 120, column: 31, scope: !563)
!585 = !DILocation(line: 120, column: 40, scope: !563)
!586 = !DILocation(line: 120, column: 24, scope: !563, atomGroup: 2, atomRank: 2)
!587 = !DILocation(line: 120, column: 13, scope: !563, atomGroup: 2, atomRank: 1)
!588 = !DILocation(line: 121, column: 9, scope: !589, atomGroup: 3, atomRank: 1)
!589 = distinct !DILexicalBlock(scope: !563, file: !2, line: 121, column: 3)
!590 = !DILocation(line: 121, column: 14, scope: !589, atomGroup: 4, atomRank: 1)
!591 = !DILocation(line: 121, column: 21, scope: !589, atomGroup: 5, atomRank: 2)
!592 = !DILocation(line: 121, column: 20, scope: !589, atomGroup: 5, atomRank: 1)
!593 = !DILocation(line: 121, column: 8, scope: !589)
!594 = !DILocation(line: 121, column: 24, scope: !595)
!595 = distinct !DILexicalBlock(scope: !589, file: !2, line: 121, column: 3)
!596 = !DILocation(line: 121, column: 26, scope: !595)
!597 = !DILocation(line: 121, column: 25, scope: !595, atomGroup: 6, atomRank: 1)
!598 = !DILocation(line: 121, column: 3, scope: !589, atomGroup: 7, atomRank: 1)
!599 = !DILocation(line: 122, column: 18, scope: !600)
!600 = distinct !DILexicalBlock(scope: !595, file: !2, line: 121, column: 55)
!601 = !DILocation(line: 122, column: 20, scope: !600)
!602 = !DILocation(line: 122, column: 18, scope: !600, atomGroup: 8, atomRank: 2)
!603 = !DILocation(line: 122, column: 5, scope: !600)
!604 = !DILocation(line: 122, column: 7, scope: !600)
!605 = !DILocation(line: 122, column: 10, scope: !600)
!606 = !DILocation(line: 122, column: 15, scope: !600, atomGroup: 8, atomRank: 1)
!607 = !DILocation(line: 123, column: 18, scope: !600)
!608 = !DILocation(line: 123, column: 20, scope: !600)
!609 = !DILocation(line: 123, column: 18, scope: !600, atomGroup: 9, atomRank: 2)
!610 = !DILocation(line: 123, column: 5, scope: !600)
!611 = !DILocation(line: 123, column: 7, scope: !600)
!612 = !DILocation(line: 123, column: 10, scope: !600)
!613 = !DILocation(line: 123, column: 15, scope: !600, atomGroup: 9, atomRank: 1)
!614 = !DILocation(line: 124, column: 16, scope: !600)
!615 = !DILocation(line: 124, column: 20, scope: !600)
!616 = !DILocation(line: 124, column: 20, scope: !600, atomGroup: 10, atomRank: 2)
!617 = !DILocation(line: 124, column: 5, scope: !600)
!618 = !DILocation(line: 124, column: 7, scope: !600)
!619 = !DILocation(line: 124, column: 10, scope: !600)
!620 = !DILocation(line: 124, column: 14, scope: !600, atomGroup: 10, atomRank: 1)
!621 = !DILocation(line: 125, column: 3, scope: !600, atomGroup: 14, atomRank: 1)
!622 = !DILocation(line: 121, column: 33, scope: !595)
!623 = !DILocation(line: 121, column: 33, scope: !595, atomGroup: 11, atomRank: 2)
!624 = !DILocation(line: 121, column: 33, scope: !595, atomGroup: 11, atomRank: 1)
!625 = !DILocation(line: 121, column: 38, scope: !595)
!626 = !DILocation(line: 121, column: 38, scope: !595, atomGroup: 12, atomRank: 2)
!627 = !DILocation(line: 121, column: 38, scope: !595, atomGroup: 12, atomRank: 1)
!628 = !DILocation(line: 121, column: 45, scope: !595)
!629 = !DILocation(line: 121, column: 49, scope: !595)
!630 = !DILocation(line: 121, column: 49, scope: !595, atomGroup: 13, atomRank: 2)
!631 = !DILocation(line: 121, column: 44, scope: !595, atomGroup: 13, atomRank: 1)
!632 = !DILocation(line: 121, column: 3, scope: !595)
!633 = distinct !{!633, !634, !635, !304}
!634 = !DILocation(line: 121, column: 3, scope: !589)
!635 = !DILocation(line: 125, column: 3, scope: !589)
!636 = !DILocation(line: 126, column: 16, scope: !563)
!637 = !DILocation(line: 126, column: 18, scope: !563)
!638 = !DILocation(line: 126, column: 16, scope: !563, atomGroup: 15, atomRank: 2)
!639 = !DILocation(line: 126, column: 3, scope: !563)
!640 = !DILocation(line: 126, column: 8, scope: !563)
!641 = !DILocation(line: 126, column: 13, scope: !563, atomGroup: 15, atomRank: 1)
!642 = !DILocation(line: 127, column: 19, scope: !563)
!643 = !DILocation(line: 127, column: 19, scope: !563, atomGroup: 16, atomRank: 2)
!644 = !DILocation(line: 127, column: 3, scope: !563)
!645 = !DILocation(line: 127, column: 5, scope: !563)
!646 = !DILocation(line: 127, column: 11, scope: !563)
!647 = !DILocation(line: 127, column: 16, scope: !563, atomGroup: 16, atomRank: 1)
!648 = !DILocation(line: 128, column: 27, scope: !563)
!649 = !DILocation(line: 128, column: 17, scope: !563)
!650 = !DILocation(line: 128, column: 31, scope: !563)
!651 = !DILocation(line: 128, column: 31, scope: !563, atomGroup: 17, atomRank: 2)
!652 = !DILocation(line: 128, column: 3, scope: !563)
!653 = !DILocation(line: 128, column: 5, scope: !563)
!654 = !DILocation(line: 128, column: 11, scope: !563)
!655 = !DILocation(line: 128, column: 15, scope: !563, atomGroup: 17, atomRank: 1)
!656 = !DILocation(line: 129, column: 10, scope: !563, atomGroup: 19, atomRank: 2)
!657 = !DILocation(line: 130, column: 1, scope: !563)
!658 = !DILocation(line: 129, column: 3, scope: !563, atomGroup: 19, atomRank: 1)
!659 = distinct !DISubprogram(name: "list_last", scope: !2, file: !2, line: 24, type: !130, scopeLine: 24, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !660, keyInstructions: true)
!660 = !{!661}
!661 = !DILocalVariable(name: "head", arg: 1, scope: !659, file: !2, line: 24, type: !60)
!662 = !DILocation(line: 24, column: 28, scope: !659)
!663 = !DILocation(line: 24, column: 43, scope: !659)
!664 = !DILocation(line: 24, column: 49, scope: !659)
!665 = !DILocation(line: 24, column: 49, scope: !659, atomGroup: 1, atomRank: 2)
!666 = !DILocation(line: 24, column: 36, scope: !659, atomGroup: 1, atomRank: 1)
!667 = distinct !DISubprogram(name: "list_reverse", scope: !2, file: !2, line: 132, type: !668, scopeLine: 132, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !670, keyInstructions: true)
!668 = !DISubroutineType(types: !669)
!669 = !{null, !60}
!670 = !{!671, !672, !673}
!671 = !DILocalVariable(name: "head", arg: 1, scope: !667, file: !2, line: 132, type: !60)
!672 = !DILocalVariable(name: "tmp", scope: !667, file: !2, line: 133, type: !60)
!673 = !DILocalVariable(name: "p", scope: !667, file: !2, line: 133, type: !60)
!674 = !DILocation(line: 132, column: 25, scope: !667)
!675 = !DILocation(line: 133, column: 3, scope: !667)
!676 = !DILocation(line: 133, column: 8, scope: !667)
!677 = !DILocation(line: 133, column: 14, scope: !667)
!678 = !DILocation(line: 133, column: 18, scope: !667, atomGroup: 1, atomRank: 2)
!679 = !DILocation(line: 133, column: 14, scope: !667, atomGroup: 1, atomRank: 1)
!680 = !DILocation(line: 134, column: 3, scope: !667)
!681 = !DILocation(line: 135, column: 11, scope: !682)
!682 = distinct !DILexicalBlock(scope: !667, file: !2, line: 134, column: 6)
!683 = !DILocation(line: 135, column: 14, scope: !682)
!684 = !DILocation(line: 135, column: 14, scope: !682, atomGroup: 2, atomRank: 2)
!685 = !DILocation(line: 135, column: 9, scope: !682, atomGroup: 2, atomRank: 1)
!686 = !DILocation(line: 136, column: 15, scope: !682)
!687 = !DILocation(line: 136, column: 18, scope: !682)
!688 = !DILocation(line: 136, column: 18, scope: !682, atomGroup: 3, atomRank: 2)
!689 = !DILocation(line: 136, column: 5, scope: !682)
!690 = !DILocation(line: 136, column: 8, scope: !682)
!691 = !DILocation(line: 136, column: 13, scope: !682, atomGroup: 3, atomRank: 1)
!692 = !DILocation(line: 137, column: 15, scope: !682, atomGroup: 4, atomRank: 2)
!693 = !DILocation(line: 137, column: 5, scope: !682)
!694 = !DILocation(line: 137, column: 8, scope: !682)
!695 = !DILocation(line: 137, column: 13, scope: !682, atomGroup: 4, atomRank: 1)
!696 = !DILocation(line: 138, column: 9, scope: !682, atomGroup: 5, atomRank: 2)
!697 = !DILocation(line: 138, column: 7, scope: !682, atomGroup: 5, atomRank: 1)
!698 = !DILocation(line: 139, column: 3, scope: !682)
!699 = !DILocation(line: 139, column: 12, scope: !667)
!700 = !DILocation(line: 139, column: 17, scope: !667)
!701 = !DILocation(line: 139, column: 14, scope: !667, atomGroup: 6, atomRank: 1)
!702 = !DILocation(line: 139, column: 3, scope: !682, atomGroup: 7, atomRank: 1)
!703 = distinct !{!703, !680, !704, !304}
!704 = !DILocation(line: 139, column: 21, scope: !667)
!705 = !DILocation(line: 140, column: 1, scope: !667)
!706 = !DILocation(line: 140, column: 1, scope: !667, atomGroup: 8, atomRank: 1)
!707 = distinct !DISubprogram(name: "test_lists", scope: !2, file: !2, line: 142, type: !708, scopeLine: 142, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !710, keyInstructions: true)
!708 = !DISubroutineType(types: !709)
!709 = !{!65}
!710 = !{!711, !712, !713, !714}
!711 = !DILocalVariable(name: "len", scope: !707, file: !2, line: 143, type: !65)
!712 = !DILocalVariable(name: "li1", scope: !707, file: !2, line: 145, type: !60)
!713 = !DILocalVariable(name: "li2", scope: !707, file: !2, line: 147, type: !60)
!714 = !DILocalVariable(name: "li3", scope: !707, file: !2, line: 150, type: !60)
!715 = !DILocation(line: 143, column: 3, scope: !707)
!716 = !DILocation(line: 143, column: 7, scope: !707)
!717 = !DILocation(line: 143, column: 7, scope: !707, atomGroup: 1, atomRank: 1)
!718 = !DILocation(line: 145, column: 3, scope: !707)
!719 = !DILocation(line: 145, column: 8, scope: !707)
!720 = !DILocation(line: 145, column: 14, scope: !707, atomGroup: 2, atomRank: 2)
!721 = !DILocation(line: 145, column: 8, scope: !707, atomGroup: 2, atomRank: 1)
!722 = !DILocation(line: 147, column: 3, scope: !707)
!723 = !DILocation(line: 147, column: 8, scope: !707)
!724 = !DILocation(line: 147, column: 24, scope: !707)
!725 = !DILocation(line: 147, column: 14, scope: !707, atomGroup: 3, atomRank: 2)
!726 = !DILocation(line: 147, column: 8, scope: !707, atomGroup: 3, atomRank: 1)
!727 = !DILocation(line: 150, column: 3, scope: !707)
!728 = !DILocation(line: 150, column: 8, scope: !707)
!729 = !DILocation(line: 150, column: 14, scope: !707, atomGroup: 4, atomRank: 2)
!730 = !DILocation(line: 150, column: 8, scope: !707, atomGroup: 4, atomRank: 1)
!731 = !DILocation(line: 152, column: 19, scope: !732)
!732 = distinct !DILexicalBlock(scope: !707, file: !2, line: 152, column: 7)
!733 = !DILocation(line: 152, column: 24, scope: !732)
!734 = !DILocation(line: 152, column: 8, scope: !732)
!735 = !DILocation(line: 152, column: 8, scope: !732, atomGroup: 5, atomRank: 2)
!736 = !DILocation(line: 152, column: 7, scope: !732, atomGroup: 5, atomRank: 1)
!737 = !DILocation(line: 153, column: 5, scope: !738)
!738 = distinct !DILexicalBlock(scope: !732, file: !2, line: 152, column: 30)
!739 = !DILocation(line: 154, column: 5, scope: !738)
!740 = !DILocation(line: 156, column: 3, scope: !707)
!741 = !DILocation(line: 156, column: 22, scope: !707)
!742 = !DILocation(line: 156, column: 11, scope: !707)
!743 = !DILocation(line: 156, column: 10, scope: !707)
!744 = !DILocation(line: 156, column: 10, scope: !707, atomGroup: 6, atomRank: 1)
!745 = !DILocation(line: 156, column: 3, scope: !707, atomGroup: 7, atomRank: 1)
!746 = !DILocation(line: 157, column: 20, scope: !747)
!747 = distinct !DILexicalBlock(scope: !707, file: !2, line: 156, column: 28)
!748 = !DILocation(line: 157, column: 39, scope: !747)
!749 = !DILocation(line: 157, column: 25, scope: !747)
!750 = !DILocation(line: 157, column: 5, scope: !747)
!751 = distinct !{!751, !740, !752, !304}
!752 = !DILocation(line: 158, column: 3, scope: !707)
!753 = !DILocation(line: 160, column: 19, scope: !754)
!754 = distinct !DILexicalBlock(scope: !707, file: !2, line: 160, column: 7)
!755 = !DILocation(line: 160, column: 8, scope: !754)
!756 = !DILocation(line: 160, column: 8, scope: !754, atomGroup: 8, atomRank: 2)
!757 = !DILocation(line: 160, column: 7, scope: !754, atomGroup: 8, atomRank: 1)
!758 = !DILocation(line: 161, column: 5, scope: !759)
!759 = distinct !DILexicalBlock(scope: !754, file: !2, line: 160, column: 25)
!760 = !DILocation(line: 162, column: 5, scope: !759)
!761 = !DILocation(line: 166, column: 3, scope: !707)
!762 = !DILocation(line: 166, column: 22, scope: !707)
!763 = !DILocation(line: 166, column: 11, scope: !707)
!764 = !DILocation(line: 166, column: 10, scope: !707)
!765 = !DILocation(line: 166, column: 10, scope: !707, atomGroup: 9, atomRank: 1)
!766 = !DILocation(line: 166, column: 3, scope: !707, atomGroup: 10, atomRank: 1)
!767 = !DILocation(line: 167, column: 20, scope: !768)
!768 = distinct !DILexicalBlock(scope: !707, file: !2, line: 166, column: 28)
!769 = !DILocation(line: 167, column: 39, scope: !768)
!770 = !DILocation(line: 167, column: 25, scope: !768)
!771 = !DILocation(line: 167, column: 5, scope: !768)
!772 = distinct !{!772, !761, !773, !304}
!773 = !DILocation(line: 168, column: 3, scope: !707)
!774 = !DILocation(line: 170, column: 19, scope: !775)
!775 = distinct !DILexicalBlock(scope: !707, file: !2, line: 170, column: 7)
!776 = !DILocation(line: 170, column: 8, scope: !775)
!777 = !DILocation(line: 170, column: 8, scope: !775, atomGroup: 11, atomRank: 2)
!778 = !DILocation(line: 170, column: 7, scope: !775, atomGroup: 11, atomRank: 1)
!779 = !DILocation(line: 171, column: 5, scope: !780)
!780 = distinct !DILexicalBlock(scope: !775, file: !2, line: 170, column: 25)
!781 = !DILocation(line: 172, column: 5, scope: !780)
!782 = !DILocation(line: 175, column: 16, scope: !707)
!783 = !DILocation(line: 175, column: 3, scope: !707)
!784 = !DILocation(line: 177, column: 18, scope: !785)
!785 = distinct !DILexicalBlock(scope: !707, file: !2, line: 177, column: 7)
!786 = !DILocation(line: 177, column: 7, scope: !785)
!787 = !DILocation(line: 177, column: 24, scope: !785)
!788 = !DILocation(line: 177, column: 28, scope: !785, atomGroup: 12, atomRank: 2)
!789 = !DILocation(line: 177, column: 28, scope: !785, atomGroup: 12, atomRank: 1)
!790 = !DILocation(line: 179, column: 29, scope: !791)
!791 = distinct !DILexicalBlock(scope: !785, file: !2, line: 177, column: 37)
!792 = !DILocation(line: 179, column: 18, scope: !791)
!793 = !DILocation(line: 179, column: 35, scope: !791)
!794 = !DILocation(line: 178, column: 5, scope: !791)
!795 = !DILocation(line: 180, column: 5, scope: !791)
!796 = !DILocation(line: 183, column: 17, scope: !797)
!797 = distinct !DILexicalBlock(scope: !707, file: !2, line: 183, column: 7)
!798 = !DILocation(line: 183, column: 7, scope: !797)
!799 = !DILocation(line: 183, column: 23, scope: !797)
!800 = !DILocation(line: 183, column: 27, scope: !797, atomGroup: 13, atomRank: 2)
!801 = !DILocation(line: 183, column: 27, scope: !797, atomGroup: 13, atomRank: 1)
!802 = !DILocation(line: 185, column: 28, scope: !803)
!803 = distinct !DILexicalBlock(scope: !797, file: !2, line: 183, column: 33)
!804 = !DILocation(line: 185, column: 18, scope: !803)
!805 = !DILocation(line: 185, column: 34, scope: !803)
!806 = !DILocation(line: 184, column: 5, scope: !803)
!807 = !DILocation(line: 186, column: 5, scope: !803)
!808 = !DILocation(line: 189, column: 18, scope: !809)
!809 = distinct !DILexicalBlock(scope: !707, file: !2, line: 189, column: 7)
!810 = !DILocation(line: 189, column: 7, scope: !809)
!811 = !DILocation(line: 189, column: 24, scope: !809)
!812 = !DILocation(line: 189, column: 28, scope: !809, atomGroup: 14, atomRank: 2)
!813 = !DILocation(line: 189, column: 28, scope: !809, atomGroup: 14, atomRank: 1)
!814 = !DILocation(line: 191, column: 29, scope: !815)
!815 = distinct !DILexicalBlock(scope: !809, file: !2, line: 189, column: 37)
!816 = !DILocation(line: 191, column: 18, scope: !815)
!817 = !DILocation(line: 191, column: 35, scope: !815)
!818 = !DILocation(line: 190, column: 5, scope: !815)
!819 = !DILocation(line: 192, column: 5, scope: !815)
!820 = !DILocation(line: 195, column: 17, scope: !821)
!821 = distinct !DILexicalBlock(scope: !707, file: !2, line: 195, column: 7)
!822 = !DILocation(line: 195, column: 7, scope: !821)
!823 = !DILocation(line: 195, column: 23, scope: !821)
!824 = !DILocation(line: 195, column: 27, scope: !821, atomGroup: 15, atomRank: 2)
!825 = !DILocation(line: 195, column: 27, scope: !821, atomGroup: 15, atomRank: 1)
!826 = !DILocation(line: 197, column: 28, scope: !827)
!827 = distinct !DILexicalBlock(scope: !821, file: !2, line: 195, column: 33)
!828 = !DILocation(line: 197, column: 18, scope: !827)
!829 = !DILocation(line: 197, column: 34, scope: !827)
!830 = !DILocation(line: 196, column: 5, scope: !827)
!831 = !DILocation(line: 198, column: 5, scope: !827)
!832 = !DILocation(line: 201, column: 19, scope: !833)
!833 = distinct !DILexicalBlock(scope: !707, file: !2, line: 201, column: 7)
!834 = !DILocation(line: 201, column: 7, scope: !833)
!835 = !DILocation(line: 201, column: 24, scope: !833, atomGroup: 16, atomRank: 2)
!836 = !DILocation(line: 201, column: 24, scope: !833, atomGroup: 16, atomRank: 1)
!837 = !DILocation(line: 203, column: 30, scope: !838)
!838 = distinct !DILexicalBlock(scope: !833, file: !2, line: 201, column: 33)
!839 = !DILocation(line: 203, column: 18, scope: !838)
!840 = !DILocation(line: 202, column: 5, scope: !838)
!841 = !DILocation(line: 204, column: 5, scope: !838)
!842 = !DILocation(line: 207, column: 19, scope: !843)
!843 = distinct !DILexicalBlock(scope: !707, file: !2, line: 207, column: 7)
!844 = !DILocation(line: 207, column: 24, scope: !843)
!845 = !DILocation(line: 207, column: 8, scope: !843)
!846 = !DILocation(line: 207, column: 8, scope: !843, atomGroup: 17, atomRank: 2)
!847 = !DILocation(line: 207, column: 7, scope: !843, atomGroup: 17, atomRank: 1)
!848 = !DILocation(line: 208, column: 5, scope: !849)
!849 = distinct !DILexicalBlock(scope: !843, file: !2, line: 207, column: 30)
!850 = !DILocation(line: 209, column: 5, scope: !849)
!851 = !DILocation(line: 211, column: 21, scope: !707)
!852 = !DILocation(line: 211, column: 9, scope: !707, atomGroup: 18, atomRank: 2)
!853 = !DILocation(line: 211, column: 7, scope: !707, atomGroup: 18, atomRank: 1)
!854 = !DILocation(line: 212, column: 8, scope: !707)
!855 = !DILocation(line: 212, column: 3, scope: !707)
!856 = !DILocation(line: 213, column: 8, scope: !707)
!857 = !DILocation(line: 213, column: 3, scope: !707)
!858 = !DILocation(line: 214, column: 8, scope: !707)
!859 = !DILocation(line: 214, column: 3, scope: !707)
!860 = !DILocation(line: 216, column: 10, scope: !707, atomGroup: 20, atomRank: 2)
!861 = !DILocation(line: 217, column: 1, scope: !707)
!862 = !DILocation(line: 216, column: 3, scope: !707, atomGroup: 20, atomRank: 1)
!863 = distinct !DISubprogram(name: "list_first", scope: !2, file: !2, line: 23, type: !130, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !864, keyInstructions: true)
!864 = !{!865}
!865 = !DILocalVariable(name: "head", arg: 1, scope: !863, file: !2, line: 23, type: !60)
!866 = !DILocation(line: 23, column: 29, scope: !863)
!867 = !DILocation(line: 23, column: 44, scope: !863)
!868 = !DILocation(line: 23, column: 50, scope: !863)
!869 = !DILocation(line: 23, column: 50, scope: !863, atomGroup: 1, atomRank: 2)
!870 = !DILocation(line: 23, column: 37, scope: !863, atomGroup: 1, atomRank: 1)
!871 = !DISubprogram(name: "free", scope: !434, file: !434, line: 691, type: !872, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!872 = !DISubroutineType(types: !873)
!873 = !{null, !71}
!874 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 219, type: !875, scopeLine: 219, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !877, keyInstructions: true)
!875 = !DISubroutineType(types: !876)
!876 = !{!65, !65, !69}
!877 = !{!878, !879, !880, !881}
!878 = !DILocalVariable(name: "argc", arg: 1, scope: !874, file: !2, line: 219, type: !65)
!879 = !DILocalVariable(name: "argv", arg: 2, scope: !874, file: !2, line: 219, type: !69)
!880 = !DILocalVariable(name: "n", scope: !874, file: !2, line: 225, type: !65)
!881 = !DILocalVariable(name: "result", scope: !874, file: !2, line: 226, type: !65)
!882 = !DILocation(line: 219, column: 14, scope: !874)
!883 = !{!884, !884, i64 0}
!884 = !{!"p2 omnipotent char", !885, i64 0}
!885 = !{!"any p2 pointer", !93, i64 0}
!886 = !DILocation(line: 219, column: 26, scope: !874)
!887 = !DILocation(line: 225, column: 3, scope: !874)
!888 = !DILocation(line: 225, column: 7, scope: !874)
!889 = !DILocation(line: 225, column: 13, scope: !874)
!890 = !DILocation(line: 225, column: 18, scope: !874, atomGroup: 2, atomRank: 2)
!891 = !DILocation(line: 225, column: 12, scope: !874, atomGroup: 2, atomRank: 1)
!892 = !DILocation(line: 225, column: 31, scope: !874)
!893 = !DILocation(line: 225, column: 26, scope: !874)
!894 = !DILocation(line: 225, column: 12, scope: !874)
!895 = !DILocation(line: 225, column: 12, scope: !874, atomGroup: 1, atomRank: 2)
!896 = !DILocation(line: 225, column: 7, scope: !874, atomGroup: 1, atomRank: 1)
!897 = !DILocation(line: 226, column: 3, scope: !874)
!898 = !DILocation(line: 226, column: 7, scope: !874)
!899 = !DILocation(line: 226, column: 7, scope: !874, atomGroup: 3, atomRank: 1)
!900 = !DILocation(line: 227, column: 3, scope: !874)
!901 = !DILocation(line: 227, column: 10, scope: !874)
!902 = !DILocation(line: 227, column: 10, scope: !874, atomGroup: 4, atomRank: 2)
!903 = !DILocation(line: 227, column: 10, scope: !874, atomGroup: 4, atomRank: 1)
!904 = !DILocation(line: 227, column: 3, scope: !874, atomGroup: 5, atomRank: 1)
!905 = !DILocation(line: 227, column: 3, scope: !874, atomGroup: 6, atomRank: 1)
!906 = !DILocation(line: 227, column: 23, scope: !874, atomGroup: 7, atomRank: 2)
!907 = !DILocation(line: 227, column: 21, scope: !874, atomGroup: 7, atomRank: 1)
!908 = distinct !{!908, !900, !909, !304}
!909 = !DILocation(line: 227, column: 34, scope: !874)
!910 = !DILocation(line: 228, column: 18, scope: !874)
!911 = !DILocation(line: 228, column: 3, scope: !874)
!912 = !DILocation(line: 230, column: 1, scope: !874)
!913 = !DILocation(line: 229, column: 3, scope: !874, atomGroup: 9, atomRank: 1)
!914 = distinct !DISubprogram(name: "atoi", scope: !434, file: !434, line: 485, type: !394, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !58, retainedNodes: !915, keyInstructions: true)
!915 = !{!916}
!916 = !DILocalVariable(name: "__nptr", arg: 1, scope: !914, file: !434, line: 485, type: !396)
!917 = !DILocation(line: 485, column: 26, scope: !914)
!918 = !DILocation(line: 487, column: 24, scope: !914)
!919 = !DILocation(line: 487, column: 16, scope: !914, atomGroup: 1, atomRank: 3)
!920 = !DILocation(line: 487, column: 10, scope: !914, atomGroup: 1, atomRank: 2)
!921 = !DILocation(line: 487, column: 3, scope: !914, atomGroup: 1, atomRank: 1)
!922 = !DISubprogram(name: "strtol", scope: !434, file: !434, line: 181, type: !923, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!923 = !DISubroutineType(types: !924)
!924 = !{!925, !401, !926, !65}
!925 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!926 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !69)
