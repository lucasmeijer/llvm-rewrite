; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%0.9f\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local double @eval_A(i32 noundef %0, i32 noundef %1) #0 !dbg !25 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !32
    #dbg_declare(ptr %3, !30, !DIExpression(), !33)
  store i32 %1, ptr %4, align 4, !tbaa !32
    #dbg_declare(ptr %4, !31, !DIExpression(), !34)
  %5 = load i32, ptr %3, align 4, !dbg !35, !tbaa !32
  %6 = load i32, ptr %4, align 4, !dbg !36, !tbaa !32
  %7 = add nsw i32 %5, %6, !dbg !37
  %8 = load i32, ptr %3, align 4, !dbg !38, !tbaa !32
  %9 = load i32, ptr %4, align 4, !dbg !39, !tbaa !32
  %10 = add nsw i32 %8, %9, !dbg !40
  %11 = add nsw i32 %10, 1, !dbg !41
  %12 = mul nsw i32 %7, %11, !dbg !42
  %13 = sdiv i32 %12, 2, !dbg !43
  %14 = load i32, ptr %3, align 4, !dbg !44, !tbaa !32
  %15 = add nsw i32 %13, %14, !dbg !45
  %16 = add nsw i32 %15, 1, !dbg !46
  %17 = sitofp i32 %16 to double, !dbg !47
  %18 = fdiv double 1.000000e+00, %17, !dbg !48
  ret double %18, !dbg !49
}

; Function Attrs: nounwind uwtable
define dso_local void @eval_A_times_u(i32 noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !50 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !32
    #dbg_declare(ptr %4, !57, !DIExpression(), !62)
  store ptr %1, ptr %5, align 8, !tbaa !63
    #dbg_declare(ptr %5, !58, !DIExpression(), !66)
  store ptr %2, ptr %6, align 8, !tbaa !63
    #dbg_declare(ptr %6, !59, !DIExpression(), !67)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !68
    #dbg_declare(ptr %7, !60, !DIExpression(), !69)
  call void @llvm.lifetime.start.p0(ptr %8) #7, !dbg !68
    #dbg_declare(ptr %8, !61, !DIExpression(), !70)
  store i32 0, ptr %7, align 4, !dbg !71, !tbaa !32
  br label %9, !dbg !73

9:                                                ; preds = %41, %3
  %10 = load i32, ptr %7, align 4, !dbg !74, !tbaa !32
  %11 = load i32, ptr %4, align 4, !dbg !76, !tbaa !32
  %12 = icmp slt i32 %10, %11, !dbg !77
  br i1 %12, label %13, label %44, !dbg !78

13:                                               ; preds = %9
  %14 = load ptr, ptr %6, align 8, !dbg !79, !tbaa !63
  %15 = load i32, ptr %7, align 4, !dbg !81, !tbaa !32
  %16 = sext i32 %15 to i64, !dbg !79
  %17 = getelementptr inbounds double, ptr %14, i64 %16, !dbg !79
  store double 0.000000e+00, ptr %17, align 8, !dbg !82, !tbaa !83
  store i32 0, ptr %8, align 4, !dbg !85, !tbaa !32
  br label %18, !dbg !87

18:                                               ; preds = %37, %13
  %19 = load i32, ptr %8, align 4, !dbg !88, !tbaa !32
  %20 = load i32, ptr %4, align 4, !dbg !90, !tbaa !32
  %21 = icmp slt i32 %19, %20, !dbg !91
  br i1 %21, label %22, label %40, !dbg !92

22:                                               ; preds = %18
  %23 = load i32, ptr %7, align 4, !dbg !93, !tbaa !32
  %24 = load i32, ptr %8, align 4, !dbg !94, !tbaa !32
  %25 = call double @eval_A(i32 noundef %23, i32 noundef %24), !dbg !95
  %26 = load ptr, ptr %5, align 8, !dbg !96, !tbaa !63
  %27 = load i32, ptr %8, align 4, !dbg !97, !tbaa !32
  %28 = sext i32 %27 to i64, !dbg !96
  %29 = getelementptr inbounds double, ptr %26, i64 %28, !dbg !96
  %30 = load double, ptr %29, align 8, !dbg !96, !tbaa !83
  %31 = load ptr, ptr %6, align 8, !dbg !98, !tbaa !63
  %32 = load i32, ptr %7, align 4, !dbg !99, !tbaa !32
  %33 = sext i32 %32 to i64, !dbg !98
  %34 = getelementptr inbounds double, ptr %31, i64 %33, !dbg !98
  %35 = load double, ptr %34, align 8, !dbg !100, !tbaa !83
  %36 = call double @llvm.fmuladd.f64(double %25, double %30, double %35), !dbg !101
  store double %36, ptr %34, align 8, !dbg !102, !tbaa !83
  br label %37, !dbg !103

37:                                               ; preds = %22
  %38 = load i32, ptr %8, align 4, !dbg !104, !tbaa !32
  %39 = add nsw i32 %38, 1, !dbg !105
  store i32 %39, ptr %8, align 4, !dbg !106, !tbaa !32
  br label %18, !dbg !107, !llvm.loop !108

40:                                               ; preds = %18
  br label %41, !dbg !112

41:                                               ; preds = %40
  %42 = load i32, ptr %7, align 4, !dbg !113, !tbaa !32
  %43 = add nsw i32 %42, 1, !dbg !114
  store i32 %43, ptr %7, align 4, !dbg !115, !tbaa !32
  br label %9, !dbg !116, !llvm.loop !117

44:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #7, !dbg !120
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !120
  ret void, !dbg !121
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @eval_At_times_u(i32 noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !122 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !32
    #dbg_declare(ptr %4, !124, !DIExpression(), !129)
  store ptr %1, ptr %5, align 8, !tbaa !63
    #dbg_declare(ptr %5, !125, !DIExpression(), !130)
  store ptr %2, ptr %6, align 8, !tbaa !63
    #dbg_declare(ptr %6, !126, !DIExpression(), !131)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !132
    #dbg_declare(ptr %7, !127, !DIExpression(), !133)
  call void @llvm.lifetime.start.p0(ptr %8) #7, !dbg !132
    #dbg_declare(ptr %8, !128, !DIExpression(), !134)
  store i32 0, ptr %7, align 4, !dbg !135, !tbaa !32
  br label %9, !dbg !137

9:                                                ; preds = %41, %3
  %10 = load i32, ptr %7, align 4, !dbg !138, !tbaa !32
  %11 = load i32, ptr %4, align 4, !dbg !140, !tbaa !32
  %12 = icmp slt i32 %10, %11, !dbg !141
  br i1 %12, label %13, label %44, !dbg !142

13:                                               ; preds = %9
  %14 = load ptr, ptr %6, align 8, !dbg !143, !tbaa !63
  %15 = load i32, ptr %7, align 4, !dbg !145, !tbaa !32
  %16 = sext i32 %15 to i64, !dbg !143
  %17 = getelementptr inbounds double, ptr %14, i64 %16, !dbg !143
  store double 0.000000e+00, ptr %17, align 8, !dbg !146, !tbaa !83
  store i32 0, ptr %8, align 4, !dbg !147, !tbaa !32
  br label %18, !dbg !149

18:                                               ; preds = %37, %13
  %19 = load i32, ptr %8, align 4, !dbg !150, !tbaa !32
  %20 = load i32, ptr %4, align 4, !dbg !152, !tbaa !32
  %21 = icmp slt i32 %19, %20, !dbg !153
  br i1 %21, label %22, label %40, !dbg !154

22:                                               ; preds = %18
  %23 = load i32, ptr %8, align 4, !dbg !155, !tbaa !32
  %24 = load i32, ptr %7, align 4, !dbg !156, !tbaa !32
  %25 = call double @eval_A(i32 noundef %23, i32 noundef %24), !dbg !157
  %26 = load ptr, ptr %5, align 8, !dbg !158, !tbaa !63
  %27 = load i32, ptr %8, align 4, !dbg !159, !tbaa !32
  %28 = sext i32 %27 to i64, !dbg !158
  %29 = getelementptr inbounds double, ptr %26, i64 %28, !dbg !158
  %30 = load double, ptr %29, align 8, !dbg !158, !tbaa !83
  %31 = load ptr, ptr %6, align 8, !dbg !160, !tbaa !63
  %32 = load i32, ptr %7, align 4, !dbg !161, !tbaa !32
  %33 = sext i32 %32 to i64, !dbg !160
  %34 = getelementptr inbounds double, ptr %31, i64 %33, !dbg !160
  %35 = load double, ptr %34, align 8, !dbg !162, !tbaa !83
  %36 = call double @llvm.fmuladd.f64(double %25, double %30, double %35), !dbg !163
  store double %36, ptr %34, align 8, !dbg !164, !tbaa !83
  br label %37, !dbg !165

37:                                               ; preds = %22
  %38 = load i32, ptr %8, align 4, !dbg !166, !tbaa !32
  %39 = add nsw i32 %38, 1, !dbg !167
  store i32 %39, ptr %8, align 4, !dbg !168, !tbaa !32
  br label %18, !dbg !169, !llvm.loop !170

40:                                               ; preds = %18
  br label %41, !dbg !173

41:                                               ; preds = %40
  %42 = load i32, ptr %7, align 4, !dbg !174, !tbaa !32
  %43 = add nsw i32 %42, 1, !dbg !175
  store i32 %43, ptr %7, align 4, !dbg !176, !tbaa !32
  br label %9, !dbg !177, !llvm.loop !178

44:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #7, !dbg !181
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !181
  ret void, !dbg !182
}

; Function Attrs: nounwind uwtable
define dso_local void @eval_AtA_times_u(i32 noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !183 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i64, align 8
  store i32 %0, ptr %4, align 4, !tbaa !32
    #dbg_declare(ptr %4, !185, !DIExpression(), !194)
  store ptr %1, ptr %5, align 8, !tbaa !63
    #dbg_declare(ptr %5, !186, !DIExpression(), !195)
  store ptr %2, ptr %6, align 8, !tbaa !63
    #dbg_declare(ptr %6, !187, !DIExpression(), !196)
  %9 = load i32, ptr %4, align 4, !dbg !197, !tbaa !32
  %10 = zext i32 %9 to i64, !dbg !198
  %11 = call ptr @llvm.stacksave.p0(), !dbg !198
  store ptr %11, ptr %7, align 8, !dbg !198
  %12 = alloca double, i64 %10, align 16, !dbg !198
  store i64 %10, ptr %8, align 8, !dbg !198
    #dbg_declare(ptr %8, !188, !DIExpression(), !199)
    #dbg_declare(ptr %12, !190, !DIExpression(), !200)
  %13 = load i32, ptr %4, align 4, !dbg !201, !tbaa !32
  %14 = load ptr, ptr %5, align 8, !dbg !202, !tbaa !63
  call void @eval_A_times_u(i32 noundef %13, ptr noundef %14, ptr noundef %12), !dbg !203
  %15 = load i32, ptr %4, align 4, !dbg !204, !tbaa !32
  %16 = load ptr, ptr %6, align 8, !dbg !205, !tbaa !63
  call void @eval_At_times_u(i32 noundef %15, ptr noundef %12, ptr noundef %16), !dbg !206
  %17 = load ptr, ptr %7, align 8, !dbg !207
  call void @llvm.stackrestore.p0(ptr %17), !dbg !207
  ret void, !dbg !208
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #3

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #3

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !209 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !32
    #dbg_declare(ptr %4, !213, !DIExpression(), !229)
  store ptr %1, ptr %5, align 8, !tbaa !230
    #dbg_declare(ptr %5, !214, !DIExpression(), !233)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !234
    #dbg_declare(ptr %6, !215, !DIExpression(), !235)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !236
    #dbg_declare(ptr %7, !216, !DIExpression(), !237)
  %13 = load i32, ptr %4, align 4, !dbg !238, !tbaa !32
  %14 = icmp eq i32 %13, 2, !dbg !239
  br i1 %14, label %15, label %20, !dbg !240

15:                                               ; preds = %2
  %16 = load ptr, ptr %5, align 8, !dbg !241, !tbaa !230
  %17 = getelementptr inbounds ptr, ptr %16, i64 1, !dbg !241
  %18 = load ptr, ptr %17, align 8, !dbg !241, !tbaa !242
  %19 = call i32 @atoi(ptr noundef %18) #8, !dbg !244
  br label %21, !dbg !245

20:                                               ; preds = %2
  br label %21, !dbg !245

21:                                               ; preds = %20, %15
  %22 = phi i32 [ %19, %15 ], [ 2000, %20 ], !dbg !246
  store i32 %22, ptr %7, align 4, !dbg !247, !tbaa !32
  %23 = load i32, ptr %7, align 4, !dbg !248, !tbaa !32
  %24 = zext i32 %23 to i64, !dbg !249
  %25 = call ptr @llvm.stacksave.p0(), !dbg !249
  store ptr %25, ptr %8, align 8, !dbg !249
  %26 = alloca double, i64 %24, align 16, !dbg !249
  store i64 %24, ptr %9, align 8, !dbg !249
    #dbg_declare(ptr %9, !217, !DIExpression(), !250)
    #dbg_declare(ptr %26, !218, !DIExpression(), !251)
  %27 = load i32, ptr %7, align 4, !dbg !252, !tbaa !32
  %28 = zext i32 %27 to i64, !dbg !249
  %29 = alloca double, i64 %28, align 16, !dbg !249
  store i64 %28, ptr %10, align 8, !dbg !249
    #dbg_declare(ptr %10, !222, !DIExpression(), !250)
    #dbg_declare(ptr %29, !223, !DIExpression(), !253)
  call void @llvm.lifetime.start.p0(ptr %11) #7, !dbg !249
    #dbg_declare(ptr %11, !227, !DIExpression(), !254)
  call void @llvm.lifetime.start.p0(ptr %12) #7, !dbg !249
    #dbg_declare(ptr %12, !228, !DIExpression(), !255)
  store i32 0, ptr %6, align 4, !dbg !256, !tbaa !32
  br label %30, !dbg !258

30:                                               ; preds = %38, %21
  %31 = load i32, ptr %6, align 4, !dbg !259, !tbaa !32
  %32 = load i32, ptr %7, align 4, !dbg !261, !tbaa !32
  %33 = icmp slt i32 %31, %32, !dbg !262
  br i1 %33, label %34, label %41, !dbg !263

34:                                               ; preds = %30
  %35 = load i32, ptr %6, align 4, !dbg !264, !tbaa !32
  %36 = sext i32 %35 to i64, !dbg !265
  %37 = getelementptr inbounds double, ptr %26, i64 %36, !dbg !265
  store double 1.000000e+00, ptr %37, align 8, !dbg !266, !tbaa !83
  br label %38, !dbg !267

38:                                               ; preds = %34
  %39 = load i32, ptr %6, align 4, !dbg !268, !tbaa !32
  %40 = add nsw i32 %39, 1, !dbg !269
  store i32 %40, ptr %6, align 4, !dbg !270, !tbaa !32
  br label %30, !dbg !271, !llvm.loop !272

41:                                               ; preds = %30
  store i32 0, ptr %6, align 4, !dbg !275, !tbaa !32
  br label %42, !dbg !277

42:                                               ; preds = %48, %41
  %43 = load i32, ptr %6, align 4, !dbg !278, !tbaa !32
  %44 = icmp slt i32 %43, 10, !dbg !280
  br i1 %44, label %45, label %51, !dbg !281

45:                                               ; preds = %42
  %46 = load i32, ptr %7, align 4, !dbg !282, !tbaa !32
  call void @eval_AtA_times_u(i32 noundef %46, ptr noundef %26, ptr noundef %29), !dbg !284
  %47 = load i32, ptr %7, align 4, !dbg !285, !tbaa !32
  call void @eval_AtA_times_u(i32 noundef %47, ptr noundef %29, ptr noundef %26), !dbg !286
  br label %48, !dbg !287

48:                                               ; preds = %45
  %49 = load i32, ptr %6, align 4, !dbg !288, !tbaa !32
  %50 = add nsw i32 %49, 1, !dbg !289
  store i32 %50, ptr %6, align 4, !dbg !290, !tbaa !32
  br label %42, !dbg !291, !llvm.loop !292

51:                                               ; preds = %42
  store double 0.000000e+00, ptr %12, align 8, !dbg !295, !tbaa !83
  store double 0.000000e+00, ptr %11, align 8, !dbg !296, !tbaa !83
  store i32 0, ptr %6, align 4, !dbg !297, !tbaa !32
  br label %52, !dbg !299

52:                                               ; preds = %77, %51
  %53 = load i32, ptr %6, align 4, !dbg !300, !tbaa !32
  %54 = load i32, ptr %7, align 4, !dbg !302, !tbaa !32
  %55 = icmp slt i32 %53, %54, !dbg !303
  br i1 %55, label %56, label %80, !dbg !304

56:                                               ; preds = %52
  %57 = load i32, ptr %6, align 4, !dbg !305, !tbaa !32
  %58 = sext i32 %57 to i64, !dbg !307
  %59 = getelementptr inbounds double, ptr %26, i64 %58, !dbg !307
  %60 = load double, ptr %59, align 8, !dbg !307, !tbaa !83
  %61 = load i32, ptr %6, align 4, !dbg !308, !tbaa !32
  %62 = sext i32 %61 to i64, !dbg !309
  %63 = getelementptr inbounds double, ptr %29, i64 %62, !dbg !309
  %64 = load double, ptr %63, align 8, !dbg !309, !tbaa !83
  %65 = load double, ptr %11, align 8, !dbg !310, !tbaa !83
  %66 = call double @llvm.fmuladd.f64(double %60, double %64, double %65), !dbg !311
  store double %66, ptr %11, align 8, !dbg !312, !tbaa !83
  %67 = load i32, ptr %6, align 4, !dbg !313, !tbaa !32
  %68 = sext i32 %67 to i64, !dbg !314
  %69 = getelementptr inbounds double, ptr %29, i64 %68, !dbg !314
  %70 = load double, ptr %69, align 8, !dbg !314, !tbaa !83
  %71 = load i32, ptr %6, align 4, !dbg !315, !tbaa !32
  %72 = sext i32 %71 to i64, !dbg !316
  %73 = getelementptr inbounds double, ptr %29, i64 %72, !dbg !316
  %74 = load double, ptr %73, align 8, !dbg !316, !tbaa !83
  %75 = load double, ptr %12, align 8, !dbg !317, !tbaa !83
  %76 = call double @llvm.fmuladd.f64(double %70, double %74, double %75), !dbg !318
  store double %76, ptr %12, align 8, !dbg !319, !tbaa !83
  br label %77, !dbg !320

77:                                               ; preds = %56
  %78 = load i32, ptr %6, align 4, !dbg !321, !tbaa !32
  %79 = add nsw i32 %78, 1, !dbg !322
  store i32 %79, ptr %6, align 4, !dbg !323, !tbaa !32
  br label %52, !dbg !324, !llvm.loop !325

80:                                               ; preds = %52
  %81 = load double, ptr %11, align 8, !dbg !328, !tbaa !83
  %82 = load double, ptr %12, align 8, !dbg !329, !tbaa !83
  %83 = fdiv double %81, %82, !dbg !330
  %84 = call double @sqrt(double noundef %83) #7, !dbg !331
  %85 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %84), !dbg !332
  store i32 0, ptr %3, align 4, !dbg !333
  call void @llvm.lifetime.end.p0(ptr %12) #7, !dbg !334
  call void @llvm.lifetime.end.p0(ptr %11) #7, !dbg !334
  %86 = load ptr, ptr %8, align 8, !dbg !334
  call void @llvm.stackrestore.p0(ptr %86), !dbg !334
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !334
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !334
  %87 = load i32, ptr %3, align 4, !dbg !335
  ret i32 %87, !dbg !336
}

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #4 !dbg !337 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !242
    #dbg_declare(ptr %2, !344, !DIExpression(), !345)
  %3 = load ptr, ptr %2, align 8, !dbg !346, !tbaa !242
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #7, !dbg !347
  %5 = trunc i64 %4 to i32, !dbg !348
  ret i32 %5, !dbg !349
}

declare !dbg !350 i32 @printf(ptr noundef, ...) #5

; Function Attrs: nounwind
declare !dbg !355 double @sqrt(double noundef) #6

; Function Attrs: nounwind
declare !dbg !359 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #6

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nounwind }
attributes #8 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 51, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c", directory: ".", checksumkind: CSK_MD5, checksum: "7bab3abcef9ce375e5e050bb4d5eb571")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !13, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10, !12}
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !11, size: 64)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!13 = !{!0}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "eval_A", scope: !2, file: !2, line: 13, type: !26, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28, !9, !9}
!28 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!29 = !{!30, !31}
!30 = !DILocalVariable(name: "i", arg: 1, scope: !25, file: !2, line: 13, type: !9)
!31 = !DILocalVariable(name: "j", arg: 2, scope: !25, file: !2, line: 13, type: !9)
!32 = !{!22, !22, i64 0}
!33 = !DILocation(line: 13, column: 19, scope: !25)
!34 = !DILocation(line: 13, column: 26, scope: !25)
!35 = !DILocation(line: 13, column: 44, scope: !25)
!36 = !DILocation(line: 13, column: 46, scope: !25)
!37 = !DILocation(line: 13, column: 45, scope: !25)
!38 = !DILocation(line: 13, column: 50, scope: !25)
!39 = !DILocation(line: 13, column: 52, scope: !25)
!40 = !DILocation(line: 13, column: 51, scope: !25)
!41 = !DILocation(line: 13, column: 53, scope: !25)
!42 = !DILocation(line: 13, column: 48, scope: !25)
!43 = !DILocation(line: 13, column: 56, scope: !25)
!44 = !DILocation(line: 13, column: 59, scope: !25)
!45 = !DILocation(line: 13, column: 58, scope: !25)
!46 = !DILocation(line: 13, column: 60, scope: !25)
!47 = !DILocation(line: 13, column: 42, scope: !25)
!48 = !DILocation(line: 13, column: 41, scope: !25, atomGroup: 1, atomRank: 2)
!49 = !DILocation(line: 13, column: 31, scope: !25, atomGroup: 1, atomRank: 1)
!50 = distinct !DISubprogram(name: "eval_A_times_u", scope: !2, file: !2, line: 15, type: !51, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !56, keyInstructions: true)
!51 = !DISubroutineType(types: !52)
!52 = !{null, !9, !53, !55}
!53 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !54, size: 64)
!54 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !28)
!55 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !28, size: 64)
!56 = !{!57, !58, !59, !60, !61}
!57 = !DILocalVariable(name: "N", arg: 1, scope: !50, file: !2, line: 15, type: !9)
!58 = !DILocalVariable(name: "u", arg: 2, scope: !50, file: !2, line: 15, type: !53)
!59 = !DILocalVariable(name: "Au", arg: 3, scope: !50, file: !2, line: 15, type: !55)
!60 = !DILocalVariable(name: "i", scope: !50, file: !2, line: 17, type: !9)
!61 = !DILocalVariable(name: "j", scope: !50, file: !2, line: 17, type: !9)
!62 = !DILocation(line: 15, column: 25, scope: !50)
!63 = !{!64, !64, i64 0}
!64 = !{!"p1 double", !65, i64 0}
!65 = !{!"any pointer", !23, i64 0}
!66 = !DILocation(line: 15, column: 41, scope: !50)
!67 = !DILocation(line: 15, column: 53, scope: !50)
!68 = !DILocation(line: 17, column: 3, scope: !50)
!69 = !DILocation(line: 17, column: 7, scope: !50)
!70 = !DILocation(line: 17, column: 9, scope: !50)
!71 = !DILocation(line: 18, column: 8, scope: !72, atomGroup: 1, atomRank: 1)
!72 = distinct !DILexicalBlock(scope: !50, file: !2, line: 18, column: 3)
!73 = !DILocation(line: 18, column: 7, scope: !72)
!74 = !DILocation(line: 18, column: 11, scope: !75)
!75 = distinct !DILexicalBlock(scope: !72, file: !2, line: 18, column: 3)
!76 = !DILocation(line: 18, column: 13, scope: !75)
!77 = !DILocation(line: 18, column: 12, scope: !75, atomGroup: 2, atomRank: 1)
!78 = !DILocation(line: 18, column: 3, scope: !72, atomGroup: 3, atomRank: 1)
!79 = !DILocation(line: 20, column: 7, scope: !80)
!80 = distinct !DILexicalBlock(scope: !75, file: !2, line: 19, column: 5)
!81 = !DILocation(line: 20, column: 10, scope: !80)
!82 = !DILocation(line: 20, column: 12, scope: !80, atomGroup: 4, atomRank: 1)
!83 = !{!84, !84, i64 0}
!84 = !{!"double", !23, i64 0}
!85 = !DILocation(line: 21, column: 12, scope: !86, atomGroup: 5, atomRank: 1)
!86 = distinct !DILexicalBlock(scope: !80, file: !2, line: 21, column: 7)
!87 = !DILocation(line: 21, column: 11, scope: !86)
!88 = !DILocation(line: 21, column: 15, scope: !89)
!89 = distinct !DILexicalBlock(scope: !86, file: !2, line: 21, column: 7)
!90 = !DILocation(line: 21, column: 17, scope: !89)
!91 = !DILocation(line: 21, column: 16, scope: !89, atomGroup: 6, atomRank: 1)
!92 = !DILocation(line: 21, column: 7, scope: !86, atomGroup: 7, atomRank: 1)
!93 = !DILocation(line: 21, column: 38, scope: !89)
!94 = !DILocation(line: 21, column: 40, scope: !89)
!95 = !DILocation(line: 21, column: 31, scope: !89)
!96 = !DILocation(line: 21, column: 43, scope: !89)
!97 = !DILocation(line: 21, column: 45, scope: !89)
!98 = !DILocation(line: 21, column: 24, scope: !89)
!99 = !DILocation(line: 21, column: 27, scope: !89)
!100 = !DILocation(line: 21, column: 29, scope: !89)
!101 = !DILocation(line: 21, column: 29, scope: !89, atomGroup: 8, atomRank: 2)
!102 = !DILocation(line: 21, column: 29, scope: !89, atomGroup: 8, atomRank: 1)
!103 = !DILocation(line: 21, column: 24, scope: !89, atomGroup: 10, atomRank: 1)
!104 = !DILocation(line: 21, column: 20, scope: !89)
!105 = !DILocation(line: 21, column: 20, scope: !89, atomGroup: 9, atomRank: 2)
!106 = !DILocation(line: 21, column: 20, scope: !89, atomGroup: 9, atomRank: 1)
!107 = !DILocation(line: 21, column: 7, scope: !89)
!108 = distinct !{!108, !109, !110, !111}
!109 = !DILocation(line: 21, column: 7, scope: !86)
!110 = !DILocation(line: 21, column: 46, scope: !86)
!111 = !{!"llvm.loop.mustprogress"}
!112 = !DILocation(line: 22, column: 5, scope: !80, atomGroup: 12, atomRank: 1)
!113 = !DILocation(line: 18, column: 16, scope: !75)
!114 = !DILocation(line: 18, column: 16, scope: !75, atomGroup: 11, atomRank: 2)
!115 = !DILocation(line: 18, column: 16, scope: !75, atomGroup: 11, atomRank: 1)
!116 = !DILocation(line: 18, column: 3, scope: !75)
!117 = distinct !{!117, !118, !119, !111}
!118 = !DILocation(line: 18, column: 3, scope: !72)
!119 = !DILocation(line: 22, column: 5, scope: !72)
!120 = !DILocation(line: 23, column: 1, scope: !50)
!121 = !DILocation(line: 23, column: 1, scope: !50, atomGroup: 13, atomRank: 1)
!122 = distinct !DISubprogram(name: "eval_At_times_u", scope: !2, file: !2, line: 25, type: !51, scopeLine: 26, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !123, keyInstructions: true)
!123 = !{!124, !125, !126, !127, !128}
!124 = !DILocalVariable(name: "N", arg: 1, scope: !122, file: !2, line: 25, type: !9)
!125 = !DILocalVariable(name: "u", arg: 2, scope: !122, file: !2, line: 25, type: !53)
!126 = !DILocalVariable(name: "Au", arg: 3, scope: !122, file: !2, line: 25, type: !55)
!127 = !DILocalVariable(name: "i", scope: !122, file: !2, line: 27, type: !9)
!128 = !DILocalVariable(name: "j", scope: !122, file: !2, line: 27, type: !9)
!129 = !DILocation(line: 25, column: 26, scope: !122)
!130 = !DILocation(line: 25, column: 42, scope: !122)
!131 = !DILocation(line: 25, column: 54, scope: !122)
!132 = !DILocation(line: 27, column: 3, scope: !122)
!133 = !DILocation(line: 27, column: 7, scope: !122)
!134 = !DILocation(line: 27, column: 9, scope: !122)
!135 = !DILocation(line: 28, column: 8, scope: !136, atomGroup: 1, atomRank: 1)
!136 = distinct !DILexicalBlock(scope: !122, file: !2, line: 28, column: 3)
!137 = !DILocation(line: 28, column: 7, scope: !136)
!138 = !DILocation(line: 28, column: 11, scope: !139)
!139 = distinct !DILexicalBlock(scope: !136, file: !2, line: 28, column: 3)
!140 = !DILocation(line: 28, column: 13, scope: !139)
!141 = !DILocation(line: 28, column: 12, scope: !139, atomGroup: 2, atomRank: 1)
!142 = !DILocation(line: 28, column: 3, scope: !136, atomGroup: 3, atomRank: 1)
!143 = !DILocation(line: 30, column: 7, scope: !144)
!144 = distinct !DILexicalBlock(scope: !139, file: !2, line: 29, column: 5)
!145 = !DILocation(line: 30, column: 10, scope: !144)
!146 = !DILocation(line: 30, column: 12, scope: !144, atomGroup: 4, atomRank: 1)
!147 = !DILocation(line: 31, column: 12, scope: !148, atomGroup: 5, atomRank: 1)
!148 = distinct !DILexicalBlock(scope: !144, file: !2, line: 31, column: 7)
!149 = !DILocation(line: 31, column: 11, scope: !148)
!150 = !DILocation(line: 31, column: 15, scope: !151)
!151 = distinct !DILexicalBlock(scope: !148, file: !2, line: 31, column: 7)
!152 = !DILocation(line: 31, column: 17, scope: !151)
!153 = !DILocation(line: 31, column: 16, scope: !151, atomGroup: 6, atomRank: 1)
!154 = !DILocation(line: 31, column: 7, scope: !148, atomGroup: 7, atomRank: 1)
!155 = !DILocation(line: 31, column: 38, scope: !151)
!156 = !DILocation(line: 31, column: 40, scope: !151)
!157 = !DILocation(line: 31, column: 31, scope: !151)
!158 = !DILocation(line: 31, column: 43, scope: !151)
!159 = !DILocation(line: 31, column: 45, scope: !151)
!160 = !DILocation(line: 31, column: 24, scope: !151)
!161 = !DILocation(line: 31, column: 27, scope: !151)
!162 = !DILocation(line: 31, column: 29, scope: !151)
!163 = !DILocation(line: 31, column: 29, scope: !151, atomGroup: 8, atomRank: 2)
!164 = !DILocation(line: 31, column: 29, scope: !151, atomGroup: 8, atomRank: 1)
!165 = !DILocation(line: 31, column: 24, scope: !151, atomGroup: 10, atomRank: 1)
!166 = !DILocation(line: 31, column: 20, scope: !151)
!167 = !DILocation(line: 31, column: 20, scope: !151, atomGroup: 9, atomRank: 2)
!168 = !DILocation(line: 31, column: 20, scope: !151, atomGroup: 9, atomRank: 1)
!169 = !DILocation(line: 31, column: 7, scope: !151)
!170 = distinct !{!170, !171, !172, !111}
!171 = !DILocation(line: 31, column: 7, scope: !148)
!172 = !DILocation(line: 31, column: 46, scope: !148)
!173 = !DILocation(line: 32, column: 5, scope: !144, atomGroup: 12, atomRank: 1)
!174 = !DILocation(line: 28, column: 16, scope: !139)
!175 = !DILocation(line: 28, column: 16, scope: !139, atomGroup: 11, atomRank: 2)
!176 = !DILocation(line: 28, column: 16, scope: !139, atomGroup: 11, atomRank: 1)
!177 = !DILocation(line: 28, column: 3, scope: !139)
!178 = distinct !{!178, !179, !180, !111}
!179 = !DILocation(line: 28, column: 3, scope: !136)
!180 = !DILocation(line: 32, column: 5, scope: !136)
!181 = !DILocation(line: 33, column: 1, scope: !122)
!182 = !DILocation(line: 33, column: 1, scope: !122, atomGroup: 13, atomRank: 1)
!183 = distinct !DISubprogram(name: "eval_AtA_times_u", scope: !2, file: !2, line: 35, type: !51, scopeLine: 36, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !184, keyInstructions: true)
!184 = !{!185, !186, !187, !188, !190}
!185 = !DILocalVariable(name: "N", arg: 1, scope: !183, file: !2, line: 35, type: !9)
!186 = !DILocalVariable(name: "u", arg: 2, scope: !183, file: !2, line: 35, type: !53)
!187 = !DILocalVariable(name: "AtAu", arg: 3, scope: !183, file: !2, line: 35, type: !55)
!188 = !DILocalVariable(name: "__vla_expr0", scope: !183, type: !189, flags: DIFlagArtificial)
!189 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!190 = !DILocalVariable(name: "v", scope: !183, file: !2, line: 36, type: !191)
!191 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, elements: !192)
!192 = !{!193}
!193 = !DISubrange(count: !188)
!194 = !DILocation(line: 35, column: 27, scope: !183)
!195 = !DILocation(line: 35, column: 43, scope: !183)
!196 = !DILocation(line: 35, column: 55, scope: !183)
!197 = !DILocation(line: 36, column: 12, scope: !183)
!198 = !DILocation(line: 36, column: 3, scope: !183)
!199 = !DILocation(line: 0, scope: !183)
!200 = !DILocation(line: 36, column: 10, scope: !183)
!201 = !DILocation(line: 36, column: 31, scope: !183)
!202 = !DILocation(line: 36, column: 33, scope: !183)
!203 = !DILocation(line: 36, column: 16, scope: !183)
!204 = !DILocation(line: 36, column: 55, scope: !183)
!205 = !DILocation(line: 36, column: 59, scope: !183)
!206 = !DILocation(line: 36, column: 39, scope: !183)
!207 = !DILocation(line: 36, column: 66, scope: !183)
!208 = !DILocation(line: 36, column: 66, scope: !183, atomGroup: 1, atomRank: 1)
!209 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 38, type: !210, scopeLine: 39, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !212, keyInstructions: true)
!210 = !DISubroutineType(types: !211)
!211 = !{!9, !9, !10}
!212 = !{!213, !214, !215, !216, !217, !218, !222, !223, !227, !228}
!213 = !DILocalVariable(name: "argc", arg: 1, scope: !209, file: !2, line: 38, type: !9)
!214 = !DILocalVariable(name: "argv", arg: 2, scope: !209, file: !2, line: 38, type: !10)
!215 = !DILocalVariable(name: "i", scope: !209, file: !2, line: 40, type: !9)
!216 = !DILocalVariable(name: "N", scope: !209, file: !2, line: 41, type: !9)
!217 = !DILocalVariable(name: "__vla_expr0", scope: !209, type: !189, flags: DIFlagArtificial)
!218 = !DILocalVariable(name: "u", scope: !209, file: !2, line: 42, type: !219)
!219 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, elements: !220)
!220 = !{!221}
!221 = !DISubrange(count: !217)
!222 = !DILocalVariable(name: "__vla_expr1", scope: !209, type: !189, flags: DIFlagArtificial)
!223 = !DILocalVariable(name: "v", scope: !209, file: !2, line: 42, type: !224)
!224 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, elements: !225)
!225 = !{!226}
!226 = !DISubrange(count: !222)
!227 = !DILocalVariable(name: "vBv", scope: !209, file: !2, line: 42, type: !28)
!228 = !DILocalVariable(name: "vv", scope: !209, file: !2, line: 42, type: !28)
!229 = !DILocation(line: 38, column: 14, scope: !209)
!230 = !{!231, !231, i64 0}
!231 = !{!"p2 omnipotent char", !232, i64 0}
!232 = !{!"any p2 pointer", !65, i64 0}
!233 = !DILocation(line: 38, column: 26, scope: !209)
!234 = !DILocation(line: 40, column: 3, scope: !209)
!235 = !DILocation(line: 40, column: 7, scope: !209)
!236 = !DILocation(line: 41, column: 3, scope: !209)
!237 = !DILocation(line: 41, column: 7, scope: !209)
!238 = !DILocation(line: 41, column: 13, scope: !209)
!239 = !DILocation(line: 41, column: 18, scope: !209, atomGroup: 2, atomRank: 2)
!240 = !DILocation(line: 41, column: 12, scope: !209, atomGroup: 2, atomRank: 1)
!241 = !DILocation(line: 41, column: 31, scope: !209)
!242 = !{!243, !243, i64 0}
!243 = !{!"p1 omnipotent char", !65, i64 0}
!244 = !DILocation(line: 41, column: 26, scope: !209)
!245 = !DILocation(line: 41, column: 12, scope: !209)
!246 = !DILocation(line: 41, column: 12, scope: !209, atomGroup: 1, atomRank: 2)
!247 = !DILocation(line: 41, column: 7, scope: !209, atomGroup: 1, atomRank: 1)
!248 = !DILocation(line: 42, column: 12, scope: !209)
!249 = !DILocation(line: 42, column: 3, scope: !209)
!250 = !DILocation(line: 0, scope: !209)
!251 = !DILocation(line: 42, column: 10, scope: !209)
!252 = !DILocation(line: 42, column: 17, scope: !209)
!253 = !DILocation(line: 42, column: 15, scope: !209)
!254 = !DILocation(line: 42, column: 20, scope: !209)
!255 = !DILocation(line: 42, column: 24, scope: !209)
!256 = !DILocation(line: 43, column: 8, scope: !257, atomGroup: 3, atomRank: 1)
!257 = distinct !DILexicalBlock(scope: !209, file: !2, line: 43, column: 3)
!258 = !DILocation(line: 43, column: 7, scope: !257)
!259 = !DILocation(line: 43, column: 11, scope: !260)
!260 = distinct !DILexicalBlock(scope: !257, file: !2, line: 43, column: 3)
!261 = !DILocation(line: 43, column: 13, scope: !260)
!262 = !DILocation(line: 43, column: 12, scope: !260, atomGroup: 4, atomRank: 1)
!263 = !DILocation(line: 43, column: 3, scope: !257, atomGroup: 5, atomRank: 1)
!264 = !DILocation(line: 43, column: 22, scope: !260)
!265 = !DILocation(line: 43, column: 20, scope: !260)
!266 = !DILocation(line: 43, column: 24, scope: !260, atomGroup: 6, atomRank: 1)
!267 = !DILocation(line: 43, column: 20, scope: !260, atomGroup: 8, atomRank: 1)
!268 = !DILocation(line: 43, column: 16, scope: !260)
!269 = !DILocation(line: 43, column: 16, scope: !260, atomGroup: 7, atomRank: 2)
!270 = !DILocation(line: 43, column: 16, scope: !260, atomGroup: 7, atomRank: 1)
!271 = !DILocation(line: 43, column: 3, scope: !260)
!272 = distinct !{!272, !273, !274, !111}
!273 = !DILocation(line: 43, column: 3, scope: !257)
!274 = !DILocation(line: 43, column: 25, scope: !257)
!275 = !DILocation(line: 44, column: 8, scope: !276, atomGroup: 9, atomRank: 1)
!276 = distinct !DILexicalBlock(scope: !209, file: !2, line: 44, column: 3)
!277 = !DILocation(line: 44, column: 7, scope: !276)
!278 = !DILocation(line: 44, column: 11, scope: !279)
!279 = distinct !DILexicalBlock(scope: !276, file: !2, line: 44, column: 3)
!280 = !DILocation(line: 44, column: 12, scope: !279, atomGroup: 10, atomRank: 1)
!281 = !DILocation(line: 44, column: 3, scope: !276, atomGroup: 11, atomRank: 1)
!282 = !DILocation(line: 46, column: 24, scope: !283)
!283 = distinct !DILexicalBlock(scope: !279, file: !2, line: 45, column: 5)
!284 = !DILocation(line: 46, column: 7, scope: !283)
!285 = !DILocation(line: 47, column: 24, scope: !283)
!286 = !DILocation(line: 47, column: 7, scope: !283)
!287 = !DILocation(line: 48, column: 5, scope: !283, atomGroup: 13, atomRank: 1)
!288 = !DILocation(line: 44, column: 17, scope: !279)
!289 = !DILocation(line: 44, column: 17, scope: !279, atomGroup: 12, atomRank: 2)
!290 = !DILocation(line: 44, column: 17, scope: !279, atomGroup: 12, atomRank: 1)
!291 = !DILocation(line: 44, column: 3, scope: !279)
!292 = distinct !{!292, !293, !294, !111}
!293 = !DILocation(line: 44, column: 3, scope: !276)
!294 = !DILocation(line: 48, column: 5, scope: !276)
!295 = !DILocation(line: 49, column: 9, scope: !209, atomGroup: 15, atomRank: 1)
!296 = !DILocation(line: 49, column: 6, scope: !209, atomGroup: 14, atomRank: 1)
!297 = !DILocation(line: 50, column: 8, scope: !298, atomGroup: 16, atomRank: 1)
!298 = distinct !DILexicalBlock(scope: !209, file: !2, line: 50, column: 3)
!299 = !DILocation(line: 50, column: 7, scope: !298)
!300 = !DILocation(line: 50, column: 11, scope: !301)
!301 = distinct !DILexicalBlock(scope: !298, file: !2, line: 50, column: 3)
!302 = !DILocation(line: 50, column: 13, scope: !301)
!303 = !DILocation(line: 50, column: 12, scope: !301, atomGroup: 17, atomRank: 1)
!304 = !DILocation(line: 50, column: 3, scope: !298, atomGroup: 18, atomRank: 1)
!305 = !DILocation(line: 50, column: 29, scope: !306)
!306 = distinct !DILexicalBlock(scope: !301, file: !2, line: 50, column: 20)
!307 = !DILocation(line: 50, column: 27, scope: !306)
!308 = !DILocation(line: 50, column: 34, scope: !306)
!309 = !DILocation(line: 50, column: 32, scope: !306)
!310 = !DILocation(line: 50, column: 25, scope: !306)
!311 = !DILocation(line: 50, column: 25, scope: !306, atomGroup: 19, atomRank: 2)
!312 = !DILocation(line: 50, column: 25, scope: !306, atomGroup: 19, atomRank: 1)
!313 = !DILocation(line: 50, column: 44, scope: !306)
!314 = !DILocation(line: 50, column: 42, scope: !306)
!315 = !DILocation(line: 50, column: 49, scope: !306)
!316 = !DILocation(line: 50, column: 47, scope: !306)
!317 = !DILocation(line: 50, column: 40, scope: !306)
!318 = !DILocation(line: 50, column: 40, scope: !306, atomGroup: 20, atomRank: 2)
!319 = !DILocation(line: 50, column: 40, scope: !306, atomGroup: 20, atomRank: 1)
!320 = !DILocation(line: 50, column: 53, scope: !306, atomGroup: 22, atomRank: 1)
!321 = !DILocation(line: 50, column: 16, scope: !301)
!322 = !DILocation(line: 50, column: 16, scope: !301, atomGroup: 21, atomRank: 2)
!323 = !DILocation(line: 50, column: 16, scope: !301, atomGroup: 21, atomRank: 1)
!324 = !DILocation(line: 50, column: 3, scope: !301)
!325 = distinct !{!325, !326, !327, !111}
!326 = !DILocation(line: 50, column: 3, scope: !298)
!327 = !DILocation(line: 50, column: 53, scope: !298)
!328 = !DILocation(line: 51, column: 25, scope: !209)
!329 = !DILocation(line: 51, column: 29, scope: !209)
!330 = !DILocation(line: 51, column: 28, scope: !209)
!331 = !DILocation(line: 51, column: 20, scope: !209)
!332 = !DILocation(line: 51, column: 3, scope: !209)
!333 = !DILocation(line: 52, column: 3, scope: !209, atomGroup: 23, atomRank: 1)
!334 = !DILocation(line: 53, column: 1, scope: !209)
!335 = !DILocation(line: 53, column: 1, scope: !209, atomGroup: 24, atomRank: 2)
!336 = !DILocation(line: 53, column: 1, scope: !209, atomGroup: 24, atomRank: 1)
!337 = distinct !DISubprogram(name: "atoi", scope: !338, file: !338, line: 485, type: !339, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !343, keyInstructions: true)
!338 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!339 = !DISubroutineType(types: !340)
!340 = !{!9, !341}
!341 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !342, size: 64)
!342 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!343 = !{!344}
!344 = !DILocalVariable(name: "__nptr", arg: 1, scope: !337, file: !338, line: 485, type: !341)
!345 = !DILocation(line: 485, column: 26, scope: !337)
!346 = !DILocation(line: 487, column: 24, scope: !337)
!347 = !DILocation(line: 487, column: 16, scope: !337, atomGroup: 1, atomRank: 3)
!348 = !DILocation(line: 487, column: 10, scope: !337, atomGroup: 1, atomRank: 2)
!349 = !DILocation(line: 487, column: 3, scope: !337, atomGroup: 1, atomRank: 1)
!350 = !DISubprogram(name: "printf", scope: !351, file: !351, line: 370, type: !352, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!351 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!352 = !DISubroutineType(types: !353)
!353 = !{!9, !354, null}
!354 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !341)
!355 = !DISubprogram(name: "sqrt", scope: !356, file: !356, line: 180, type: !357, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!356 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!357 = !DISubroutineType(types: !358)
!358 = !{!28, !28}
!359 = !DISubprogram(name: "strtol", scope: !338, file: !338, line: 181, type: !360, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!360 = !DISubroutineType(types: !361)
!361 = !{!362, !354, !363, !9}
!362 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!363 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !10)
