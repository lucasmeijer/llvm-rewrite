; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/partialsums.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/partialsums.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/partialsums.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [9 x i8] c"%.9f\09%s\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [8 x i8] c"(2/3)^k\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [7 x i8] c"k^-0.5\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [9 x i8] c"1/k(k+1)\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [12 x i8] c"Flint Hills\00", align 1, !dbg !19
@.str.5 = private unnamed_addr constant [14 x i8] c"Cookson Hills\00", align 1, !dbg !24
@.str.6 = private unnamed_addr constant [9 x i8] c"Harmonic\00", align 1, !dbg !29
@.str.7 = private unnamed_addr constant [13 x i8] c"Riemann Zeta\00", align 1, !dbg !31
@.str.8 = private unnamed_addr constant [21 x i8] c"Alternating Harmonic\00", align 1, !dbg !36
@.str.9 = private unnamed_addr constant [8 x i8] c"Gregory\00", align 1, !dbg !41

; Function Attrs: nounwind uwtable
define dso_local <2 x double> @make_vec(double noundef %0, double noundef %1) #0 !dbg !59 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca <2 x double>, align 16
  %6 = alloca ptr, align 8
  store double %0, ptr %3, align 8, !tbaa !71
    #dbg_declare(ptr %3, !67, !DIExpression(), !73)
  store double %1, ptr %4, align 8, !tbaa !71
    #dbg_declare(ptr %4, !68, !DIExpression(), !74)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !75
    #dbg_declare(ptr %5, !69, !DIExpression(), !76)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !77
    #dbg_declare(ptr %6, !70, !DIExpression(), !78)
  store ptr %5, ptr %6, align 8, !dbg !79, !tbaa !80
  %7 = load double, ptr %3, align 8, !dbg !83, !tbaa !71
  %8 = load ptr, ptr %6, align 8, !dbg !84, !tbaa !80
  store double %7, ptr %8, align 8, !dbg !85, !tbaa !71
  %9 = load double, ptr %4, align 8, !dbg !86, !tbaa !71
  %10 = load ptr, ptr %6, align 8, !dbg !87, !tbaa !80
  %11 = getelementptr inbounds double, ptr %10, i64 1, !dbg !88
  store double %9, ptr %11, align 8, !dbg !89, !tbaa !71
  %12 = load <2 x double>, ptr %5, align 16, !dbg !90, !tbaa !91
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !92
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !92
  ret <2 x double> %12, !dbg !93
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local double @sum_vec(<2 x double> noundef %0) #0 !dbg !94 {
  %2 = alloca <2 x double>, align 16
  %3 = alloca ptr, align 8
  store <2 x double> %0, ptr %2, align 16, !tbaa !91
    #dbg_declare(ptr %2, !98, !DIExpression(), !100)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !101
    #dbg_declare(ptr %3, !99, !DIExpression(), !102)
  store ptr %2, ptr %3, align 8, !dbg !103, !tbaa !80
  %4 = load ptr, ptr %3, align 8, !dbg !104, !tbaa !80
  %5 = load double, ptr %4, align 8, !dbg !105, !tbaa !71
  %6 = load ptr, ptr %3, align 8, !dbg !106, !tbaa !80
  %7 = getelementptr inbounds double, ptr %6, i64 1, !dbg !107
  %8 = load double, ptr %7, align 8, !dbg !107, !tbaa !71
  %9 = fadd double %5, %8, !dbg !108
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !109
  ret double %9, !dbg !110
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !111 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca double, align 8
  %9 = alloca double, align 8
  %10 = alloca <2 x double>, align 16
  %11 = alloca <2 x double>, align 16
  %12 = alloca <2 x double>, align 16
  %13 = alloca <2 x double>, align 16
  %14 = alloca <2 x double>, align 16
  %15 = alloca <2 x double>, align 16
  %16 = alloca <2 x double>, align 16
  %17 = alloca <2 x double>, align 16
  %18 = alloca <2 x double>, align 16
  %19 = alloca <2 x double>, align 16
  %20 = alloca <2 x double>, align 16
  %21 = alloca <2 x double>, align 16
  %22 = alloca double, align 8
  %23 = alloca double, align 8
  %24 = alloca double, align 8
  %25 = alloca double, align 8
  %26 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !141
    #dbg_declare(ptr %4, !118, !DIExpression(), !142)
  store ptr %1, ptr %5, align 8, !tbaa !143
    #dbg_declare(ptr %5, !119, !DIExpression(), !146)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !147
    #dbg_declare(ptr %6, !120, !DIExpression(), !148)
  store double 0.000000e+00, ptr %6, align 8, !dbg !149, !tbaa !71
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !147
    #dbg_declare(ptr %7, !121, !DIExpression(), !150)
  store double 0.000000e+00, ptr %7, align 8, !dbg !151, !tbaa !71
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !147
    #dbg_declare(ptr %8, !122, !DIExpression(), !152)
  store double 0.000000e+00, ptr %8, align 8, !dbg !153, !tbaa !71
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !147
    #dbg_declare(ptr %9, !123, !DIExpression(), !154)
  store double 0.000000e+00, ptr %9, align 8, !dbg !155, !tbaa !71
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !156
    #dbg_declare(ptr %10, !124, !DIExpression(), !157)
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !156
    #dbg_declare(ptr %11, !125, !DIExpression(), !158)
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !156
    #dbg_declare(ptr %12, !126, !DIExpression(), !159)
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !156
    #dbg_declare(ptr %13, !127, !DIExpression(), !160)
  call void @llvm.lifetime.start.p0(ptr %14) #5, !dbg !156
    #dbg_declare(ptr %14, !128, !DIExpression(), !161)
  call void @llvm.lifetime.start.p0(ptr %15) #5, !dbg !162
    #dbg_declare(ptr %15, !129, !DIExpression(), !163)
  call void @llvm.lifetime.start.p0(ptr %16) #5, !dbg !162
    #dbg_declare(ptr %16, !130, !DIExpression(), !164)
  call void @llvm.lifetime.start.p0(ptr %17) #5, !dbg !162
    #dbg_declare(ptr %17, !131, !DIExpression(), !165)
  call void @llvm.lifetime.start.p0(ptr %18) #5, !dbg !162
    #dbg_declare(ptr %18, !132, !DIExpression(), !166)
  call void @llvm.lifetime.start.p0(ptr %19) #5, !dbg !162
    #dbg_declare(ptr %19, !133, !DIExpression(), !167)
  call void @llvm.lifetime.start.p0(ptr %20) #5, !dbg !162
    #dbg_declare(ptr %20, !134, !DIExpression(), !168)
  call void @llvm.lifetime.start.p0(ptr %21) #5, !dbg !162
    #dbg_declare(ptr %21, !135, !DIExpression(), !169)
  call void @llvm.lifetime.start.p0(ptr %22) #5, !dbg !170
    #dbg_declare(ptr %22, !136, !DIExpression(), !171)
  call void @llvm.lifetime.start.p0(ptr %23) #5, !dbg !170
    #dbg_declare(ptr %23, !137, !DIExpression(), !172)
  call void @llvm.lifetime.start.p0(ptr %24) #5, !dbg !170
    #dbg_declare(ptr %24, !138, !DIExpression(), !173)
  call void @llvm.lifetime.start.p0(ptr %25) #5, !dbg !170
    #dbg_declare(ptr %25, !139, !DIExpression(), !174)
  call void @llvm.lifetime.start.p0(ptr %26) #5, !dbg !175
    #dbg_declare(ptr %26, !140, !DIExpression(), !176)
  store i32 2500000, ptr %26, align 4, !dbg !177, !tbaa !141
  %27 = call <2 x double> @make_vec(double noundef 0.000000e+00, double noundef 0.000000e+00), !dbg !178
  store <2 x double> %27, ptr %15, align 16, !dbg !179, !tbaa !91
  %28 = call <2 x double> @make_vec(double noundef 1.000000e+00, double noundef 1.000000e+00), !dbg !180
  store <2 x double> %28, ptr %16, align 16, !dbg !181, !tbaa !91
  %29 = call <2 x double> @make_vec(double noundef 2.000000e+00, double noundef 2.000000e+00), !dbg !182
  store <2 x double> %29, ptr %17, align 16, !dbg !183, !tbaa !91
  %30 = call <2 x double> @make_vec(double noundef -1.000000e+00, double noundef -1.000000e+00), !dbg !184
  store <2 x double> %30, ptr %19, align 16, !dbg !185, !tbaa !91
  %31 = call <2 x double> @make_vec(double noundef 1.000000e+00, double noundef 2.000000e+00), !dbg !186
  store <2 x double> %31, ptr %18, align 16, !dbg !187, !tbaa !91
  %32 = call <2 x double> @make_vec(double noundef 1.000000e+00, double noundef -1.000000e+00), !dbg !188
  store <2 x double> %32, ptr %21, align 16, !dbg !189, !tbaa !91
  %33 = load <2 x double>, ptr %15, align 16, !dbg !190, !tbaa !91
  store <2 x double> %33, ptr %14, align 16, !dbg !191, !tbaa !91
  store <2 x double> %33, ptr %13, align 16, !dbg !192, !tbaa !91
  store <2 x double> %33, ptr %12, align 16, !dbg !193, !tbaa !91
  store <2 x double> %33, ptr %11, align 16, !dbg !194, !tbaa !91
  store <2 x double> %33, ptr %10, align 16, !dbg !195, !tbaa !91
  store double 1.000000e+00, ptr %22, align 8, !dbg !196, !tbaa !71
  br label %34, !dbg !198

34:                                               ; preds = %75, %2
  %35 = load double, ptr %22, align 8, !dbg !199, !tbaa !71
  %36 = load i32, ptr %26, align 4, !dbg !201, !tbaa !141
  %37 = sitofp i32 %36 to double, !dbg !201
  %38 = fcmp ole double %35, %37, !dbg !202
  br i1 %38, label %39, label %78, !dbg !203

39:                                               ; preds = %34
  %40 = load double, ptr %22, align 8, !dbg !204, !tbaa !71
  %41 = fsub double %40, 1.000000e+00, !dbg !206
  %42 = call double @pow(double noundef f0x3FE5555555555555, double noundef %41) #5, !dbg !207
  %43 = load double, ptr %6, align 8, !dbg !208, !tbaa !71
  %44 = fadd double %43, %42, !dbg !209
  store double %44, ptr %6, align 8, !dbg !210, !tbaa !71
  %45 = load double, ptr %22, align 8, !dbg !211, !tbaa !71
  %46 = call double @sqrt(double noundef %45) #5, !dbg !212
  %47 = fdiv double 1.000000e+00, %46, !dbg !213
  %48 = load double, ptr %7, align 8, !dbg !214, !tbaa !71
  %49 = fadd double %48, %47, !dbg !215
  store double %49, ptr %7, align 8, !dbg !216, !tbaa !71
  %50 = load double, ptr %22, align 8, !dbg !217, !tbaa !71
  %51 = load double, ptr %22, align 8, !dbg !218, !tbaa !71
  %52 = fmul double %50, %51, !dbg !219
  %53 = load double, ptr %22, align 8, !dbg !220, !tbaa !71
  %54 = fmul double %52, %53, !dbg !221
  store double %54, ptr %23, align 8, !dbg !222, !tbaa !71
  %55 = load double, ptr %22, align 8, !dbg !223, !tbaa !71
  %56 = call double @sin(double noundef %55) #5, !dbg !224
  store double %56, ptr %24, align 8, !dbg !225, !tbaa !71
  %57 = load double, ptr %22, align 8, !dbg !226, !tbaa !71
  %58 = call double @cos(double noundef %57) #5, !dbg !227
  store double %58, ptr %25, align 8, !dbg !228, !tbaa !71
  %59 = load double, ptr %23, align 8, !dbg !229, !tbaa !71
  %60 = load double, ptr %24, align 8, !dbg !230, !tbaa !71
  %61 = fmul double %59, %60, !dbg !231
  %62 = load double, ptr %24, align 8, !dbg !232, !tbaa !71
  %63 = fmul double %61, %62, !dbg !233
  %64 = fdiv double 1.000000e+00, %63, !dbg !234
  %65 = load double, ptr %8, align 8, !dbg !235, !tbaa !71
  %66 = fadd double %65, %64, !dbg !236
  store double %66, ptr %8, align 8, !dbg !237, !tbaa !71
  %67 = load double, ptr %23, align 8, !dbg !238, !tbaa !71
  %68 = load double, ptr %25, align 8, !dbg !239, !tbaa !71
  %69 = fmul double %67, %68, !dbg !240
  %70 = load double, ptr %25, align 8, !dbg !241, !tbaa !71
  %71 = fmul double %69, %70, !dbg !242
  %72 = fdiv double 1.000000e+00, %71, !dbg !243
  %73 = load double, ptr %9, align 8, !dbg !244, !tbaa !71
  %74 = fadd double %73, %72, !dbg !245
  store double %74, ptr %9, align 8, !dbg !246, !tbaa !71
  br label %75, !dbg !247

75:                                               ; preds = %39
  %76 = load double, ptr %22, align 8, !dbg !248, !tbaa !71
  %77 = fadd double %76, 1.000000e+00, !dbg !249
  store double %77, ptr %22, align 8, !dbg !250, !tbaa !71
  br label %34, !dbg !251, !llvm.loop !252

78:                                               ; preds = %34
  %79 = load <2 x double>, ptr %18, align 16, !dbg !256, !tbaa !91
  store <2 x double> %79, ptr %20, align 16, !dbg !258, !tbaa !91
  br label %80, !dbg !259

80:                                               ; preds = %121, %78
  %81 = load double, ptr %20, align 16, !dbg !260, !tbaa !71
  %82 = load i32, ptr %26, align 4, !dbg !262, !tbaa !141
  %83 = sitofp i32 %82 to double, !dbg !262
  %84 = fcmp ole double %81, %83, !dbg !263
  br i1 %84, label %85, label %125, !dbg !264

85:                                               ; preds = %80
  %86 = load <2 x double>, ptr %16, align 16, !dbg !265, !tbaa !91
  %87 = load <2 x double>, ptr %20, align 16, !dbg !267, !tbaa !91
  %88 = load <2 x double>, ptr %20, align 16, !dbg !268, !tbaa !91
  %89 = load <2 x double>, ptr %16, align 16, !dbg !269, !tbaa !91
  %90 = fadd <2 x double> %88, %89, !dbg !270
  %91 = fmul <2 x double> %87, %90, !dbg !271
  %92 = fdiv <2 x double> %86, %91, !dbg !272
  %93 = load <2 x double>, ptr %12, align 16, !dbg !273, !tbaa !91
  %94 = fadd <2 x double> %93, %92, !dbg !274
  store <2 x double> %94, ptr %12, align 16, !dbg !275, !tbaa !91
  %95 = load <2 x double>, ptr %16, align 16, !dbg !276, !tbaa !91
  %96 = load <2 x double>, ptr %20, align 16, !dbg !277, !tbaa !91
  %97 = fdiv <2 x double> %95, %96, !dbg !278
  %98 = load <2 x double>, ptr %10, align 16, !dbg !279, !tbaa !91
  %99 = fadd <2 x double> %98, %97, !dbg !280
  store <2 x double> %99, ptr %10, align 16, !dbg !281, !tbaa !91
  %100 = load <2 x double>, ptr %16, align 16, !dbg !282, !tbaa !91
  %101 = load <2 x double>, ptr %20, align 16, !dbg !283, !tbaa !91
  %102 = load <2 x double>, ptr %20, align 16, !dbg !284, !tbaa !91
  %103 = fmul <2 x double> %101, %102, !dbg !285
  %104 = fdiv <2 x double> %100, %103, !dbg !286
  %105 = load <2 x double>, ptr %11, align 16, !dbg !287, !tbaa !91
  %106 = fadd <2 x double> %105, %104, !dbg !288
  store <2 x double> %106, ptr %11, align 16, !dbg !289, !tbaa !91
  %107 = load <2 x double>, ptr %21, align 16, !dbg !290, !tbaa !91
  %108 = load <2 x double>, ptr %20, align 16, !dbg !291, !tbaa !91
  %109 = fdiv <2 x double> %107, %108, !dbg !292
  %110 = load <2 x double>, ptr %13, align 16, !dbg !293, !tbaa !91
  %111 = fadd <2 x double> %110, %109, !dbg !294
  store <2 x double> %111, ptr %13, align 16, !dbg !295, !tbaa !91
  %112 = load <2 x double>, ptr %21, align 16, !dbg !296, !tbaa !91
  %113 = load <2 x double>, ptr %17, align 16, !dbg !297, !tbaa !91
  %114 = load <2 x double>, ptr %20, align 16, !dbg !298, !tbaa !91
  %115 = load <2 x double>, ptr %16, align 16, !dbg !299, !tbaa !91
  %116 = fneg <2 x double> %115, !dbg !300
  %117 = call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %113, <2 x double> %114, <2 x double> %116), !dbg !300
  %118 = fdiv <2 x double> %112, %117, !dbg !301
  %119 = load <2 x double>, ptr %14, align 16, !dbg !302, !tbaa !91
  %120 = fadd <2 x double> %119, %118, !dbg !303
  store <2 x double> %120, ptr %14, align 16, !dbg !304, !tbaa !91
  br label %121, !dbg !305

121:                                              ; preds = %85
  %122 = load <2 x double>, ptr %17, align 16, !dbg !306, !tbaa !91
  %123 = load <2 x double>, ptr %20, align 16, !dbg !307, !tbaa !91
  %124 = fadd <2 x double> %123, %122, !dbg !308
  store <2 x double> %124, ptr %20, align 16, !dbg !309, !tbaa !91
  br label %80, !dbg !310, !llvm.loop !311

125:                                              ; preds = %80
  %126 = load double, ptr %6, align 8, !dbg !314, !tbaa !71
  %127 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %126, ptr noundef @.str.1), !dbg !315
  %128 = load double, ptr %7, align 8, !dbg !316, !tbaa !71
  %129 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %128, ptr noundef @.str.2), !dbg !317
  %130 = load <2 x double>, ptr %12, align 16, !dbg !318, !tbaa !91
  %131 = call double @sum_vec(<2 x double> noundef %130), !dbg !319
  %132 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %131, ptr noundef @.str.3), !dbg !320
  %133 = load double, ptr %8, align 8, !dbg !321, !tbaa !71
  %134 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %133, ptr noundef @.str.4), !dbg !322
  %135 = load double, ptr %9, align 8, !dbg !323, !tbaa !71
  %136 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %135, ptr noundef @.str.5), !dbg !324
  %137 = load <2 x double>, ptr %10, align 16, !dbg !325, !tbaa !91
  %138 = call double @sum_vec(<2 x double> noundef %137), !dbg !326
  %139 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %138, ptr noundef @.str.6), !dbg !327
  %140 = load <2 x double>, ptr %11, align 16, !dbg !328, !tbaa !91
  %141 = call double @sum_vec(<2 x double> noundef %140), !dbg !329
  %142 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %141, ptr noundef @.str.7), !dbg !330
  %143 = load <2 x double>, ptr %13, align 16, !dbg !331, !tbaa !91
  %144 = call double @sum_vec(<2 x double> noundef %143), !dbg !332
  %145 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %144, ptr noundef @.str.8), !dbg !333
  %146 = load <2 x double>, ptr %14, align 16, !dbg !334, !tbaa !91
  %147 = call double @sum_vec(<2 x double> noundef %146), !dbg !335
  %148 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %147, ptr noundef @.str.9), !dbg !336
  call void @llvm.lifetime.end.p0(ptr %26) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %25) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %24) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %23) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %22) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %21) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %20) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %19) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %18) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %17) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %16) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %15) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %14) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !337
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !337
  ret i32 0, !dbg !338
}

; Function Attrs: nounwind
declare !dbg !339 double @pow(double noundef, double noundef) #2

; Function Attrs: nounwind
declare !dbg !343 double @sqrt(double noundef) #2

; Function Attrs: nounwind
declare !dbg !346 double @sin(double noundef) #2

; Function Attrs: nounwind
declare !dbg !347 double @cos(double noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #3

declare !dbg !348 i32 @printf(ptr noundef, ...) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="128" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!43}
!llvm.module.flags = !{!48, !49, !50, !51, !52}
!llvm.ident = !{!53}
!llvm.errno.tbaa = !{!54}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 61, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/partialsums.c", directory: ".", checksumkind: CSK_MD5, checksum: "769f063ecb2949e09b420ca2432ae07b")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 9)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 61, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 8)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 61, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 62, type: !3, isLocal: true, isDefinition: true)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 62, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 12)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 63, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 14)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !2, line: 63, type: !3, isLocal: true, isDefinition: true)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(scope: null, file: !2, line: 64, type: !33, isLocal: true, isDefinition: true)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 13)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !2, line: 64, type: !38, isLocal: true, isDefinition: true)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !39)
!39 = !{!40}
!40 = !DISubrange(count: 21)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(scope: null, file: !2, line: 65, type: !9, isLocal: true, isDefinition: true)
!43 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !44, globals: !47, splitDebugInlining: false, nameTableKind: None)
!44 = !{!45}
!45 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !46, size: 64)
!46 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!47 = !{!0, !7, !12, !17, !19, !24, !29, !31, !36, !41}
!48 = !{i32 7, !"Dwarf Version", i32 5}
!49 = !{i32 2, !"Debug Info Version", i32 3}
!50 = !{i32 8, !"PIC Level", i32 2}
!51 = !{i32 7, !"PIE Level", i32 2}
!52 = !{i32 7, !"uwtable", i32 2}
!53 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!54 = !{!55, !56, i64 0}
!55 = !{!"__libc_errno", !56, i64 0}
!56 = !{!"int", !57, i64 0}
!57 = !{!"omnipotent char", !58, i64 0}
!58 = !{!"Simple C/C++ TBAA"}
!59 = distinct !DISubprogram(name: "make_vec", scope: !2, file: !2, line: 12, type: !60, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !43, retainedNodes: !66, keyInstructions: true)
!60 = !DISubroutineType(types: !61)
!61 = !{!62, !46, !46}
!62 = !DIDerivedType(tag: DW_TAG_typedef, name: "v2df", file: !2, line: 10, baseType: !63)
!63 = !DICompositeType(tag: DW_TAG_array_type, baseType: !46, size: 128, flags: DIFlagVector, elements: !64)
!64 = !{!65}
!65 = !DISubrange(count: 2)
!66 = !{!67, !68, !69, !70}
!67 = !DILocalVariable(name: "a", arg: 1, scope: !59, file: !2, line: 12, type: !46)
!68 = !DILocalVariable(name: "b", arg: 2, scope: !59, file: !2, line: 12, type: !46)
!69 = !DILocalVariable(name: "v", scope: !59, file: !2, line: 14, type: !62)
!70 = !DILocalVariable(name: "tmp", scope: !59, file: !2, line: 15, type: !45)
!71 = !{!72, !72, i64 0}
!72 = !{!"double", !57, i64 0}
!73 = !DILocation(line: 12, column: 22, scope: !59)
!74 = !DILocation(line: 12, column: 32, scope: !59)
!75 = !DILocation(line: 14, column: 5, scope: !59)
!76 = !DILocation(line: 14, column: 10, scope: !59)
!77 = !DILocation(line: 15, column: 5, scope: !59)
!78 = !DILocation(line: 15, column: 13, scope: !59)
!79 = !DILocation(line: 16, column: 9, scope: !59, atomGroup: 1, atomRank: 1)
!80 = !{!81, !81, i64 0}
!81 = !{!"p1 double", !82, i64 0}
!82 = !{!"any pointer", !57, i64 0}
!83 = !DILocation(line: 16, column: 34, scope: !59, atomGroup: 2, atomRank: 2)
!84 = !DILocation(line: 16, column: 27, scope: !59)
!85 = !DILocation(line: 16, column: 32, scope: !59, atomGroup: 2, atomRank: 1)
!86 = !DILocation(line: 16, column: 48, scope: !59, atomGroup: 3, atomRank: 2)
!87 = !DILocation(line: 16, column: 39, scope: !59)
!88 = !DILocation(line: 16, column: 37, scope: !59)
!89 = !DILocation(line: 16, column: 46, scope: !59, atomGroup: 3, atomRank: 1)
!90 = !DILocation(line: 17, column: 12, scope: !59, atomGroup: 5, atomRank: 2)
!91 = !{!57, !57, i64 0}
!92 = !DILocation(line: 18, column: 1, scope: !59)
!93 = !DILocation(line: 17, column: 5, scope: !59, atomGroup: 5, atomRank: 1)
!94 = distinct !DISubprogram(name: "sum_vec", scope: !2, file: !2, line: 20, type: !95, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !43, retainedNodes: !97, keyInstructions: true)
!95 = !DISubroutineType(types: !96)
!96 = !{!46, !62}
!97 = !{!98, !99}
!98 = !DILocalVariable(name: "x", arg: 1, scope: !94, file: !2, line: 20, type: !62)
!99 = !DILocalVariable(name: "tmp", scope: !94, file: !2, line: 22, type: !45)
!100 = !DILocation(line: 20, column: 21, scope: !94)
!101 = !DILocation(line: 22, column: 5, scope: !94)
!102 = !DILocation(line: 22, column: 13, scope: !94)
!103 = !DILocation(line: 22, column: 13, scope: !94, atomGroup: 1, atomRank: 1)
!104 = !DILocation(line: 23, column: 14, scope: !94)
!105 = !DILocation(line: 23, column: 12, scope: !94)
!106 = !DILocation(line: 23, column: 23, scope: !94)
!107 = !DILocation(line: 23, column: 21, scope: !94)
!108 = !DILocation(line: 23, column: 19, scope: !94, atomGroup: 3, atomRank: 2)
!109 = !DILocation(line: 24, column: 1, scope: !94)
!110 = !DILocation(line: 23, column: 5, scope: !94, atomGroup: 3, atomRank: 1)
!111 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 26, type: !112, scopeLine: 27, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !43, retainedNodes: !117, keyInstructions: true)
!112 = !DISubroutineType(types: !113)
!113 = !{!114, !114, !115}
!114 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!115 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !116, size: 64)
!116 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!117 = !{!118, !119, !120, !121, !122, !123, !124, !125, !126, !127, !128, !129, !130, !131, !132, !133, !134, !135, !136, !137, !138, !139, !140}
!118 = !DILocalVariable(name: "argc", arg: 1, scope: !111, file: !2, line: 26, type: !114)
!119 = !DILocalVariable(name: "argv", arg: 2, scope: !111, file: !2, line: 26, type: !115)
!120 = !DILocalVariable(name: "twoThrd", scope: !111, file: !2, line: 28, type: !46)
!121 = !DILocalVariable(name: "sqrts", scope: !111, file: !2, line: 28, type: !46)
!122 = !DILocalVariable(name: "Flint", scope: !111, file: !2, line: 28, type: !46)
!123 = !DILocalVariable(name: "Cookson", scope: !111, file: !2, line: 28, type: !46)
!124 = !DILocalVariable(name: "Harmonic", scope: !111, file: !2, line: 29, type: !62)
!125 = !DILocalVariable(name: "zeta", scope: !111, file: !2, line: 29, type: !62)
!126 = !DILocalVariable(name: "poly", scope: !111, file: !2, line: 29, type: !62)
!127 = !DILocalVariable(name: "alt", scope: !111, file: !2, line: 29, type: !62)
!128 = !DILocalVariable(name: "Gregory", scope: !111, file: !2, line: 29, type: !62)
!129 = !DILocalVariable(name: "zero", scope: !111, file: !2, line: 30, type: !62)
!130 = !DILocalVariable(name: "one", scope: !111, file: !2, line: 30, type: !62)
!131 = !DILocalVariable(name: "two", scope: !111, file: !2, line: 30, type: !62)
!132 = !DILocalVariable(name: "init", scope: !111, file: !2, line: 30, type: !62)
!133 = !DILocalVariable(name: "m_one", scope: !111, file: !2, line: 30, type: !62)
!134 = !DILocalVariable(name: "kv", scope: !111, file: !2, line: 30, type: !62)
!135 = !DILocalVariable(name: "av", scope: !111, file: !2, line: 30, type: !62)
!136 = !DILocalVariable(name: "k", scope: !111, file: !2, line: 32, type: !46)
!137 = !DILocalVariable(name: "k3", scope: !111, file: !2, line: 32, type: !46)
!138 = !DILocalVariable(name: "s", scope: !111, file: !2, line: 32, type: !46)
!139 = !DILocalVariable(name: "c", scope: !111, file: !2, line: 32, type: !46)
!140 = !DILocalVariable(name: "n", scope: !111, file: !2, line: 33, type: !114)
!141 = !{!56, !56, i64 0}
!142 = !DILocation(line: 26, column: 14, scope: !111)
!143 = !{!144, !144, i64 0}
!144 = !{!"p2 omnipotent char", !145, i64 0}
!145 = !{!"any p2 pointer", !82, i64 0}
!146 = !DILocation(line: 26, column: 26, scope: !111)
!147 = !DILocation(line: 28, column: 5, scope: !111)
!148 = !DILocation(line: 28, column: 13, scope: !111)
!149 = !DILocation(line: 28, column: 13, scope: !111, atomGroup: 1, atomRank: 1)
!150 = !DILocation(line: 28, column: 26, scope: !111)
!151 = !DILocation(line: 28, column: 26, scope: !111, atomGroup: 2, atomRank: 1)
!152 = !DILocation(line: 28, column: 37, scope: !111)
!153 = !DILocation(line: 28, column: 37, scope: !111, atomGroup: 3, atomRank: 1)
!154 = !DILocation(line: 28, column: 48, scope: !111)
!155 = !DILocation(line: 28, column: 48, scope: !111, atomGroup: 4, atomRank: 1)
!156 = !DILocation(line: 29, column: 5, scope: !111)
!157 = !DILocation(line: 29, column: 13, scope: !111)
!158 = !DILocation(line: 29, column: 23, scope: !111)
!159 = !DILocation(line: 29, column: 29, scope: !111)
!160 = !DILocation(line: 29, column: 35, scope: !111)
!161 = !DILocation(line: 29, column: 40, scope: !111)
!162 = !DILocation(line: 30, column: 5, scope: !111)
!163 = !DILocation(line: 30, column: 13, scope: !111)
!164 = !DILocation(line: 30, column: 19, scope: !111)
!165 = !DILocation(line: 30, column: 24, scope: !111)
!166 = !DILocation(line: 30, column: 29, scope: !111)
!167 = !DILocation(line: 30, column: 35, scope: !111)
!168 = !DILocation(line: 30, column: 42, scope: !111)
!169 = !DILocation(line: 30, column: 46, scope: !111)
!170 = !DILocation(line: 32, column: 5, scope: !111)
!171 = !DILocation(line: 32, column: 13, scope: !111)
!172 = !DILocation(line: 32, column: 16, scope: !111)
!173 = !DILocation(line: 32, column: 20, scope: !111)
!174 = !DILocation(line: 32, column: 23, scope: !111)
!175 = !DILocation(line: 33, column: 5, scope: !111)
!176 = !DILocation(line: 33, column: 9, scope: !111)
!177 = !DILocation(line: 33, column: 15, scope: !111, atomGroup: 5, atomRank: 1)
!178 = !DILocation(line: 35, column: 13, scope: !111, atomGroup: 6, atomRank: 2)
!179 = !DILocation(line: 35, column: 11, scope: !111, atomGroup: 6, atomRank: 1)
!180 = !DILocation(line: 35, column: 44, scope: !111, atomGroup: 7, atomRank: 2)
!181 = !DILocation(line: 35, column: 42, scope: !111, atomGroup: 7, atomRank: 1)
!182 = !DILocation(line: 36, column: 13, scope: !111, atomGroup: 8, atomRank: 2)
!183 = !DILocation(line: 36, column: 11, scope: !111, atomGroup: 8, atomRank: 1)
!184 = !DILocation(line: 36, column: 44, scope: !111, atomGroup: 9, atomRank: 2)
!185 = !DILocation(line: 36, column: 42, scope: !111, atomGroup: 9, atomRank: 1)
!186 = !DILocation(line: 37, column: 13, scope: !111, atomGroup: 10, atomRank: 2)
!187 = !DILocation(line: 37, column: 11, scope: !111, atomGroup: 10, atomRank: 1)
!188 = !DILocation(line: 37, column: 44, scope: !111, atomGroup: 11, atomRank: 2)
!189 = !DILocation(line: 37, column: 42, scope: !111, atomGroup: 11, atomRank: 1)
!190 = !DILocation(line: 39, column: 46, scope: !111, atomGroup: 12, atomRank: 2)
!191 = !DILocation(line: 39, column: 44, scope: !111, atomGroup: 16, atomRank: 1)
!192 = !DILocation(line: 39, column: 34, scope: !111, atomGroup: 15, atomRank: 1)
!193 = !DILocation(line: 39, column: 28, scope: !111, atomGroup: 14, atomRank: 1)
!194 = !DILocation(line: 39, column: 21, scope: !111, atomGroup: 13, atomRank: 1)
!195 = !DILocation(line: 39, column: 14, scope: !111, atomGroup: 12, atomRank: 1)
!196 = !DILocation(line: 41, column: 11, scope: !197, atomGroup: 17, atomRank: 1)
!197 = distinct !DILexicalBlock(scope: !111, file: !2, line: 41, column: 5)
!198 = !DILocation(line: 41, column: 10, scope: !197)
!199 = !DILocation(line: 41, column: 15, scope: !200)
!200 = distinct !DILexicalBlock(scope: !197, file: !2, line: 41, column: 5)
!201 = !DILocation(line: 41, column: 18, scope: !200)
!202 = !DILocation(line: 41, column: 16, scope: !200, atomGroup: 18, atomRank: 1)
!203 = !DILocation(line: 41, column: 5, scope: !197, atomGroup: 19, atomRank: 1)
!204 = !DILocation(line: 43, column: 33, scope: !205)
!205 = distinct !DILexicalBlock(scope: !200, file: !2, line: 42, column: 5)
!206 = !DILocation(line: 43, column: 34, scope: !205)
!207 = !DILocation(line: 43, column: 20, scope: !205)
!208 = !DILocation(line: 43, column: 17, scope: !205)
!209 = !DILocation(line: 43, column: 17, scope: !205, atomGroup: 20, atomRank: 2)
!210 = !DILocation(line: 43, column: 17, scope: !205, atomGroup: 20, atomRank: 1)
!211 = !DILocation(line: 44, column: 29, scope: !205)
!212 = !DILocation(line: 44, column: 24, scope: !205)
!213 = !DILocation(line: 44, column: 23, scope: !205)
!214 = !DILocation(line: 44, column: 17, scope: !205)
!215 = !DILocation(line: 44, column: 17, scope: !205, atomGroup: 21, atomRank: 2)
!216 = !DILocation(line: 44, column: 17, scope: !205, atomGroup: 21, atomRank: 1)
!217 = !DILocation(line: 45, column: 20, scope: !205)
!218 = !DILocation(line: 45, column: 22, scope: !205)
!219 = !DILocation(line: 45, column: 21, scope: !205)
!220 = !DILocation(line: 45, column: 24, scope: !205)
!221 = !DILocation(line: 45, column: 23, scope: !205, atomGroup: 22, atomRank: 2)
!222 = !DILocation(line: 45, column: 18, scope: !205, atomGroup: 22, atomRank: 1)
!223 = !DILocation(line: 46, column: 24, scope: !205)
!224 = !DILocation(line: 46, column: 20, scope: !205, atomGroup: 23, atomRank: 2)
!225 = !DILocation(line: 46, column: 18, scope: !205, atomGroup: 23, atomRank: 1)
!226 = !DILocation(line: 46, column: 36, scope: !205)
!227 = !DILocation(line: 46, column: 32, scope: !205, atomGroup: 24, atomRank: 2)
!228 = !DILocation(line: 46, column: 30, scope: !205, atomGroup: 24, atomRank: 1)
!229 = !DILocation(line: 47, column: 25, scope: !205)
!230 = !DILocation(line: 47, column: 30, scope: !205)
!231 = !DILocation(line: 47, column: 28, scope: !205)
!232 = !DILocation(line: 47, column: 32, scope: !205)
!233 = !DILocation(line: 47, column: 31, scope: !205)
!234 = !DILocation(line: 47, column: 23, scope: !205)
!235 = !DILocation(line: 47, column: 17, scope: !205)
!236 = !DILocation(line: 47, column: 17, scope: !205, atomGroup: 25, atomRank: 2)
!237 = !DILocation(line: 47, column: 17, scope: !205, atomGroup: 25, atomRank: 1)
!238 = !DILocation(line: 48, column: 25, scope: !205)
!239 = !DILocation(line: 48, column: 30, scope: !205)
!240 = !DILocation(line: 48, column: 28, scope: !205)
!241 = !DILocation(line: 48, column: 32, scope: !205)
!242 = !DILocation(line: 48, column: 31, scope: !205)
!243 = !DILocation(line: 48, column: 23, scope: !205)
!244 = !DILocation(line: 48, column: 17, scope: !205)
!245 = !DILocation(line: 48, column: 17, scope: !205, atomGroup: 26, atomRank: 2)
!246 = !DILocation(line: 48, column: 17, scope: !205, atomGroup: 26, atomRank: 1)
!247 = !DILocation(line: 49, column: 5, scope: !205, atomGroup: 28, atomRank: 1)
!248 = !DILocation(line: 41, column: 22, scope: !200)
!249 = !DILocation(line: 41, column: 22, scope: !200, atomGroup: 27, atomRank: 2)
!250 = !DILocation(line: 41, column: 22, scope: !200, atomGroup: 27, atomRank: 1)
!251 = !DILocation(line: 41, column: 5, scope: !200)
!252 = distinct !{!252, !253, !254, !255}
!253 = !DILocation(line: 41, column: 5, scope: !197)
!254 = !DILocation(line: 49, column: 5, scope: !197)
!255 = !{!"llvm.loop.mustprogress"}
!256 = !DILocation(line: 51, column: 13, scope: !257, atomGroup: 29, atomRank: 2)
!257 = distinct !DILexicalBlock(scope: !111, file: !2, line: 51, column: 5)
!258 = !DILocation(line: 51, column: 12, scope: !257, atomGroup: 29, atomRank: 1)
!259 = !DILocation(line: 51, column: 10, scope: !257)
!260 = !DILocation(line: 51, column: 19, scope: !261)
!261 = distinct !DILexicalBlock(scope: !257, file: !2, line: 51, column: 5)
!262 = !DILocation(line: 51, column: 37, scope: !261)
!263 = !DILocation(line: 51, column: 35, scope: !261, atomGroup: 30, atomRank: 1)
!264 = !DILocation(line: 51, column: 5, scope: !257, atomGroup: 31, atomRank: 1)
!265 = !DILocation(line: 53, column: 20, scope: !266)
!266 = distinct !DILexicalBlock(scope: !261, file: !2, line: 52, column: 5)
!267 = !DILocation(line: 53, column: 26, scope: !266)
!268 = !DILocation(line: 53, column: 30, scope: !266)
!269 = !DILocation(line: 53, column: 33, scope: !266)
!270 = !DILocation(line: 53, column: 32, scope: !266)
!271 = !DILocation(line: 53, column: 28, scope: !266)
!272 = !DILocation(line: 53, column: 24, scope: !266)
!273 = !DILocation(line: 53, column: 17, scope: !266)
!274 = !DILocation(line: 53, column: 17, scope: !266, atomGroup: 32, atomRank: 2)
!275 = !DILocation(line: 53, column: 17, scope: !266, atomGroup: 32, atomRank: 1)
!276 = !DILocation(line: 54, column: 20, scope: !266)
!277 = !DILocation(line: 54, column: 26, scope: !266)
!278 = !DILocation(line: 54, column: 24, scope: !266)
!279 = !DILocation(line: 54, column: 17, scope: !266)
!280 = !DILocation(line: 54, column: 17, scope: !266, atomGroup: 33, atomRank: 2)
!281 = !DILocation(line: 54, column: 17, scope: !266, atomGroup: 33, atomRank: 1)
!282 = !DILocation(line: 55, column: 20, scope: !266)
!283 = !DILocation(line: 55, column: 26, scope: !266)
!284 = !DILocation(line: 55, column: 29, scope: !266)
!285 = !DILocation(line: 55, column: 28, scope: !266)
!286 = !DILocation(line: 55, column: 24, scope: !266)
!287 = !DILocation(line: 55, column: 17, scope: !266)
!288 = !DILocation(line: 55, column: 17, scope: !266, atomGroup: 34, atomRank: 2)
!289 = !DILocation(line: 55, column: 17, scope: !266, atomGroup: 34, atomRank: 1)
!290 = !DILocation(line: 56, column: 21, scope: !266)
!291 = !DILocation(line: 56, column: 26, scope: !266)
!292 = !DILocation(line: 56, column: 24, scope: !266)
!293 = !DILocation(line: 56, column: 17, scope: !266)
!294 = !DILocation(line: 56, column: 17, scope: !266, atomGroup: 35, atomRank: 2)
!295 = !DILocation(line: 56, column: 17, scope: !266, atomGroup: 35, atomRank: 1)
!296 = !DILocation(line: 57, column: 21, scope: !266)
!297 = !DILocation(line: 57, column: 26, scope: !266)
!298 = !DILocation(line: 57, column: 30, scope: !266)
!299 = !DILocation(line: 57, column: 35, scope: !266)
!300 = !DILocation(line: 57, column: 33, scope: !266)
!301 = !DILocation(line: 57, column: 24, scope: !266)
!302 = !DILocation(line: 57, column: 17, scope: !266)
!303 = !DILocation(line: 57, column: 17, scope: !266, atomGroup: 36, atomRank: 2)
!304 = !DILocation(line: 57, column: 17, scope: !266, atomGroup: 36, atomRank: 1)
!305 = !DILocation(line: 58, column: 5, scope: !266, atomGroup: 38, atomRank: 1)
!306 = !DILocation(line: 51, column: 44, scope: !261)
!307 = !DILocation(line: 51, column: 42, scope: !261)
!308 = !DILocation(line: 51, column: 42, scope: !261, atomGroup: 37, atomRank: 2)
!309 = !DILocation(line: 51, column: 42, scope: !261, atomGroup: 37, atomRank: 1)
!310 = !DILocation(line: 51, column: 5, scope: !261)
!311 = distinct !{!311, !312, !313, !255}
!312 = !DILocation(line: 51, column: 5, scope: !257)
!313 = !DILocation(line: 58, column: 5, scope: !257)
!314 = !DILocation(line: 61, column: 31, scope: !111)
!315 = !DILocation(line: 61, column: 5, scope: !111)
!316 = !DILocation(line: 61, column: 61, scope: !111)
!317 = !DILocation(line: 61, column: 41, scope: !111)
!318 = !DILocation(line: 62, column: 33, scope: !111)
!319 = !DILocation(line: 62, column: 25, scope: !111)
!320 = !DILocation(line: 62, column: 5, scope: !111)
!321 = !DILocation(line: 62, column: 61, scope: !111)
!322 = !DILocation(line: 62, column: 41, scope: !111)
!323 = !DILocation(line: 63, column: 31, scope: !111)
!324 = !DILocation(line: 63, column: 5, scope: !111)
!325 = !DILocation(line: 63, column: 66, scope: !111)
!326 = !DILocation(line: 63, column: 58, scope: !111)
!327 = !DILocation(line: 63, column: 41, scope: !111)
!328 = !DILocation(line: 64, column: 33, scope: !111)
!329 = !DILocation(line: 64, column: 25, scope: !111)
!330 = !DILocation(line: 64, column: 5, scope: !111)
!331 = !DILocation(line: 64, column: 77, scope: !111)
!332 = !DILocation(line: 64, column: 69, scope: !111)
!333 = !DILocation(line: 64, column: 41, scope: !111)
!334 = !DILocation(line: 65, column: 30, scope: !111)
!335 = !DILocation(line: 65, column: 22, scope: !111)
!336 = !DILocation(line: 65, column: 5, scope: !111)
!337 = !DILocation(line: 68, column: 1, scope: !111)
!338 = !DILocation(line: 67, column: 5, scope: !111, atomGroup: 40, atomRank: 1)
!339 = !DISubprogram(name: "pow", scope: !340, file: !340, line: 177, type: !341, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!340 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!341 = !DISubroutineType(types: !342)
!342 = !{!46, !46, !46}
!343 = !DISubprogram(name: "sqrt", scope: !340, file: !340, line: 180, type: !344, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!344 = !DISubroutineType(types: !345)
!345 = !{!46, !46}
!346 = !DISubprogram(name: "sin", scope: !340, file: !340, line: 64, type: !344, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!347 = !DISubprogram(name: "cos", scope: !340, file: !340, line: 62, type: !344, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!348 = !DISubprogram(name: "printf", scope: !349, file: !349, line: 370, type: !350, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!349 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!350 = !DISubroutineType(types: !351)
!351 = !{!114, !352, null}
!352 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !353)
!353 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !354, size: 64)
!354 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
