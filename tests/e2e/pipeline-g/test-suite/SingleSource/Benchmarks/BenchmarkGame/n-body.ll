; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.planet = type { double, double, double, double, double, double, double }

@bodies = dso_local global [5 x %struct.planet] [%struct.planet { double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double f0x4043BD3CC9BE45DE }, %struct.planet { double f0x40135DA0343CD92C, double f0xBFF290ABC01FDB7C, double f0xBFBA86F96C25EBF0, double f0x3FE367069B93CCBC, double f0x40067EF2F57D949B, double f0xBF99D2D79A5A0715, double f0x3FA34C95D9AB33D8 }, %struct.planet { double f0x4020AFCDC332CA67, double f0x40107FCB31DE01B0, double f0xBFD9D353E1EB467C, double f0xBFF02C21B8879442, double f0x3FFD35E9BF1F8F13, double f0x3F813C485F1123B4, double f0x3F871D490D07C637 }, %struct.planet { double f0x4029C9EACEA7D9CF, double f0xC02E38E8D626667E, double f0xBFCC9557BE257DA0, double f0x3FF1531CA9911BEF, double f0x3FEBCC7F3E54BBC5, double f0xBF862F6BFAF23E7C, double f0x3F5C3DD29CF41EB3 }, %struct.planet { double f0x402EC267A905572A, double f0xC039EB5833C8A220, double f0x3FC6F1F393ABE540, double f0x3FEF54B61659BC4A, double f0x3FE307C631C4FBA3, double f0xBFA1CB88587665F6, double f0x3F60A8F3531799AC }], align 16, !dbg !0
@.str = private unnamed_addr constant [6 x i8] c"%.9f\0A\00", align 1, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local void @advance(i32 noundef %0, ptr noundef %1, double noundef %2) #0 !dbg !35 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca double, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  %14 = alloca double, align 8
  %15 = alloca double, align 8
  %16 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4, !tbaa !63
    #dbg_declare(ptr %4, !41, !DIExpression(), !64)
  store ptr %1, ptr %5, align 8, !tbaa !65
    #dbg_declare(ptr %5, !42, !DIExpression(), !68)
  store double %2, ptr %6, align 8, !tbaa !69
    #dbg_declare(ptr %6, !43, !DIExpression(), !71)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !72
    #dbg_declare(ptr %7, !44, !DIExpression(), !73)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !72
    #dbg_declare(ptr %8, !45, !DIExpression(), !74)
  store i32 0, ptr %7, align 4, !dbg !75, !tbaa !63
  br label %17, !dbg !76

17:                                               ; preds = %142, %3
  %18 = load i32, ptr %7, align 4, !dbg !77, !tbaa !63
  %19 = load i32, ptr %4, align 4, !dbg !78, !tbaa !63
  %20 = icmp slt i32 %18, %19, !dbg !79
  br i1 %20, label %21, label %145, !dbg !80

21:                                               ; preds = %17
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !81
    #dbg_declare(ptr %9, !46, !DIExpression(), !82)
  %22 = load ptr, ptr %5, align 8, !dbg !83, !tbaa !65
  %23 = load i32, ptr %7, align 4, !dbg !84, !tbaa !63
  %24 = sext i32 %23 to i64, !dbg !83
  %25 = getelementptr inbounds %struct.planet, ptr %22, i64 %24, !dbg !85
  store ptr %25, ptr %9, align 8, !dbg !86, !tbaa !65
  %26 = load i32, ptr %7, align 4, !dbg !87, !tbaa !63
  %27 = add nsw i32 %26, 1, !dbg !88
  store i32 %27, ptr %8, align 4, !dbg !89, !tbaa !63
  br label %28, !dbg !90

28:                                               ; preds = %138, %21
  %29 = load i32, ptr %8, align 4, !dbg !91, !tbaa !63
  %30 = load i32, ptr %4, align 4, !dbg !92, !tbaa !63
  %31 = icmp slt i32 %29, %30, !dbg !93
  br i1 %31, label %32, label %141, !dbg !94

32:                                               ; preds = %28
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !95
    #dbg_declare(ptr %10, !50, !DIExpression(), !96)
  %33 = load ptr, ptr %5, align 8, !dbg !97, !tbaa !65
  %34 = load i32, ptr %8, align 4, !dbg !98, !tbaa !63
  %35 = sext i32 %34 to i64, !dbg !97
  %36 = getelementptr inbounds %struct.planet, ptr %33, i64 %35, !dbg !99
  store ptr %36, ptr %10, align 8, !dbg !100, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !101
    #dbg_declare(ptr %11, !54, !DIExpression(), !102)
  %37 = load ptr, ptr %9, align 8, !dbg !103, !tbaa !65
  %38 = getelementptr inbounds nuw %struct.planet, ptr %37, i32 0, i32 0, !dbg !104
  %39 = load double, ptr %38, align 8, !dbg !104, !tbaa !105
  %40 = load ptr, ptr %10, align 8, !dbg !107, !tbaa !65
  %41 = getelementptr inbounds nuw %struct.planet, ptr %40, i32 0, i32 0, !dbg !108
  %42 = load double, ptr %41, align 8, !dbg !108, !tbaa !105
  %43 = fsub double %39, %42, !dbg !109
  store double %43, ptr %11, align 8, !dbg !110, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !111
    #dbg_declare(ptr %12, !55, !DIExpression(), !112)
  %44 = load ptr, ptr %9, align 8, !dbg !113, !tbaa !65
  %45 = getelementptr inbounds nuw %struct.planet, ptr %44, i32 0, i32 1, !dbg !114
  %46 = load double, ptr %45, align 8, !dbg !114, !tbaa !115
  %47 = load ptr, ptr %10, align 8, !dbg !116, !tbaa !65
  %48 = getelementptr inbounds nuw %struct.planet, ptr %47, i32 0, i32 1, !dbg !117
  %49 = load double, ptr %48, align 8, !dbg !117, !tbaa !115
  %50 = fsub double %46, %49, !dbg !118
  store double %50, ptr %12, align 8, !dbg !119, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !120
    #dbg_declare(ptr %13, !56, !DIExpression(), !121)
  %51 = load ptr, ptr %9, align 8, !dbg !122, !tbaa !65
  %52 = getelementptr inbounds nuw %struct.planet, ptr %51, i32 0, i32 2, !dbg !123
  %53 = load double, ptr %52, align 8, !dbg !123, !tbaa !124
  %54 = load ptr, ptr %10, align 8, !dbg !125, !tbaa !65
  %55 = getelementptr inbounds nuw %struct.planet, ptr %54, i32 0, i32 2, !dbg !126
  %56 = load double, ptr %55, align 8, !dbg !126, !tbaa !124
  %57 = fsub double %53, %56, !dbg !127
  store double %57, ptr %13, align 8, !dbg !128, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %14) #5, !dbg !129
    #dbg_declare(ptr %14, !57, !DIExpression(), !130)
  %58 = load double, ptr %11, align 8, !dbg !131, !tbaa !69
  %59 = load double, ptr %11, align 8, !dbg !132, !tbaa !69
  %60 = load double, ptr %12, align 8, !dbg !133, !tbaa !69
  %61 = load double, ptr %12, align 8, !dbg !134, !tbaa !69
  %62 = fmul double %60, %61, !dbg !135
  %63 = call double @llvm.fmuladd.f64(double %58, double %59, double %62), !dbg !136
  %64 = load double, ptr %13, align 8, !dbg !137, !tbaa !69
  %65 = load double, ptr %13, align 8, !dbg !138, !tbaa !69
  %66 = call double @llvm.fmuladd.f64(double %64, double %65, double %63), !dbg !139
  %67 = call double @sqrt(double noundef %66) #5, !dbg !140
  store double %67, ptr %14, align 8, !dbg !141, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %15) #5, !dbg !142
    #dbg_declare(ptr %15, !58, !DIExpression(), !143)
  %68 = load double, ptr %6, align 8, !dbg !144, !tbaa !69
  %69 = load double, ptr %14, align 8, !dbg !145, !tbaa !69
  %70 = load double, ptr %14, align 8, !dbg !146, !tbaa !69
  %71 = fmul double %69, %70, !dbg !147
  %72 = load double, ptr %14, align 8, !dbg !148, !tbaa !69
  %73 = fmul double %71, %72, !dbg !149
  %74 = fdiv double %68, %73, !dbg !150
  store double %74, ptr %15, align 8, !dbg !151, !tbaa !69
  %75 = load double, ptr %11, align 8, !dbg !152, !tbaa !69
  %76 = load ptr, ptr %10, align 8, !dbg !153, !tbaa !65
  %77 = getelementptr inbounds nuw %struct.planet, ptr %76, i32 0, i32 6, !dbg !154
  %78 = load double, ptr %77, align 8, !dbg !154, !tbaa !155
  %79 = fmul double %75, %78, !dbg !156
  %80 = load double, ptr %15, align 8, !dbg !157, !tbaa !69
  %81 = load ptr, ptr %9, align 8, !dbg !158, !tbaa !65
  %82 = getelementptr inbounds nuw %struct.planet, ptr %81, i32 0, i32 3, !dbg !159
  %83 = load double, ptr %82, align 8, !dbg !160, !tbaa !161
  %84 = fneg double %79, !dbg !160
  %85 = call double @llvm.fmuladd.f64(double %84, double %80, double %83), !dbg !162
  store double %85, ptr %82, align 8, !dbg !163, !tbaa !161
  %86 = load double, ptr %12, align 8, !dbg !164, !tbaa !69
  %87 = load ptr, ptr %10, align 8, !dbg !165, !tbaa !65
  %88 = getelementptr inbounds nuw %struct.planet, ptr %87, i32 0, i32 6, !dbg !166
  %89 = load double, ptr %88, align 8, !dbg !166, !tbaa !155
  %90 = fmul double %86, %89, !dbg !167
  %91 = load double, ptr %15, align 8, !dbg !168, !tbaa !69
  %92 = load ptr, ptr %9, align 8, !dbg !169, !tbaa !65
  %93 = getelementptr inbounds nuw %struct.planet, ptr %92, i32 0, i32 4, !dbg !170
  %94 = load double, ptr %93, align 8, !dbg !171, !tbaa !172
  %95 = fneg double %90, !dbg !171
  %96 = call double @llvm.fmuladd.f64(double %95, double %91, double %94), !dbg !173
  store double %96, ptr %93, align 8, !dbg !174, !tbaa !172
  %97 = load double, ptr %13, align 8, !dbg !175, !tbaa !69
  %98 = load ptr, ptr %10, align 8, !dbg !176, !tbaa !65
  %99 = getelementptr inbounds nuw %struct.planet, ptr %98, i32 0, i32 6, !dbg !177
  %100 = load double, ptr %99, align 8, !dbg !177, !tbaa !155
  %101 = fmul double %97, %100, !dbg !178
  %102 = load double, ptr %15, align 8, !dbg !179, !tbaa !69
  %103 = load ptr, ptr %9, align 8, !dbg !180, !tbaa !65
  %104 = getelementptr inbounds nuw %struct.planet, ptr %103, i32 0, i32 5, !dbg !181
  %105 = load double, ptr %104, align 8, !dbg !182, !tbaa !183
  %106 = fneg double %101, !dbg !182
  %107 = call double @llvm.fmuladd.f64(double %106, double %102, double %105), !dbg !184
  store double %107, ptr %104, align 8, !dbg !185, !tbaa !183
  %108 = load double, ptr %11, align 8, !dbg !186, !tbaa !69
  %109 = load ptr, ptr %9, align 8, !dbg !187, !tbaa !65
  %110 = getelementptr inbounds nuw %struct.planet, ptr %109, i32 0, i32 6, !dbg !188
  %111 = load double, ptr %110, align 8, !dbg !188, !tbaa !155
  %112 = fmul double %108, %111, !dbg !189
  %113 = load double, ptr %15, align 8, !dbg !190, !tbaa !69
  %114 = load ptr, ptr %10, align 8, !dbg !191, !tbaa !65
  %115 = getelementptr inbounds nuw %struct.planet, ptr %114, i32 0, i32 3, !dbg !192
  %116 = load double, ptr %115, align 8, !dbg !193, !tbaa !161
  %117 = call double @llvm.fmuladd.f64(double %112, double %113, double %116), !dbg !194
  store double %117, ptr %115, align 8, !dbg !195, !tbaa !161
  %118 = load double, ptr %12, align 8, !dbg !196, !tbaa !69
  %119 = load ptr, ptr %9, align 8, !dbg !197, !tbaa !65
  %120 = getelementptr inbounds nuw %struct.planet, ptr %119, i32 0, i32 6, !dbg !198
  %121 = load double, ptr %120, align 8, !dbg !198, !tbaa !155
  %122 = fmul double %118, %121, !dbg !199
  %123 = load double, ptr %15, align 8, !dbg !200, !tbaa !69
  %124 = load ptr, ptr %10, align 8, !dbg !201, !tbaa !65
  %125 = getelementptr inbounds nuw %struct.planet, ptr %124, i32 0, i32 4, !dbg !202
  %126 = load double, ptr %125, align 8, !dbg !203, !tbaa !172
  %127 = call double @llvm.fmuladd.f64(double %122, double %123, double %126), !dbg !204
  store double %127, ptr %125, align 8, !dbg !205, !tbaa !172
  %128 = load double, ptr %13, align 8, !dbg !206, !tbaa !69
  %129 = load ptr, ptr %9, align 8, !dbg !207, !tbaa !65
  %130 = getelementptr inbounds nuw %struct.planet, ptr %129, i32 0, i32 6, !dbg !208
  %131 = load double, ptr %130, align 8, !dbg !208, !tbaa !155
  %132 = fmul double %128, %131, !dbg !209
  %133 = load double, ptr %15, align 8, !dbg !210, !tbaa !69
  %134 = load ptr, ptr %10, align 8, !dbg !211, !tbaa !65
  %135 = getelementptr inbounds nuw %struct.planet, ptr %134, i32 0, i32 5, !dbg !212
  %136 = load double, ptr %135, align 8, !dbg !213, !tbaa !183
  %137 = call double @llvm.fmuladd.f64(double %132, double %133, double %136), !dbg !214
  store double %137, ptr %135, align 8, !dbg !215, !tbaa !183
  call void @llvm.lifetime.end.p0(ptr %15) #5, !dbg !216
  call void @llvm.lifetime.end.p0(ptr %14) #5, !dbg !216
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !216
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !216
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !216
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !216
  br label %138, !dbg !217

138:                                              ; preds = %32
  %139 = load i32, ptr %8, align 4, !dbg !218, !tbaa !63
  %140 = add nsw i32 %139, 1, !dbg !219
  store i32 %140, ptr %8, align 4, !dbg !220, !tbaa !63
  br label %28, !dbg !221, !llvm.loop !222

141:                                              ; preds = %28
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !226
  br label %142, !dbg !227

142:                                              ; preds = %141
  %143 = load i32, ptr %7, align 4, !dbg !228, !tbaa !63
  %144 = add nsw i32 %143, 1, !dbg !229
  store i32 %144, ptr %7, align 4, !dbg !230, !tbaa !63
  br label %17, !dbg !231, !llvm.loop !232

145:                                              ; preds = %17
  store i32 0, ptr %7, align 4, !dbg !235, !tbaa !63
  br label %146, !dbg !236

146:                                              ; preds = %179, %145
  %147 = load i32, ptr %7, align 4, !dbg !237, !tbaa !63
  %148 = load i32, ptr %4, align 4, !dbg !238, !tbaa !63
  %149 = icmp slt i32 %147, %148, !dbg !239
  br i1 %149, label %150, label %182, !dbg !240

150:                                              ; preds = %146
  call void @llvm.lifetime.start.p0(ptr %16) #5, !dbg !241
    #dbg_declare(ptr %16, !59, !DIExpression(), !242)
  %151 = load ptr, ptr %5, align 8, !dbg !243, !tbaa !65
  %152 = load i32, ptr %7, align 4, !dbg !244, !tbaa !63
  %153 = sext i32 %152 to i64, !dbg !243
  %154 = getelementptr inbounds %struct.planet, ptr %151, i64 %153, !dbg !245
  store ptr %154, ptr %16, align 8, !dbg !246, !tbaa !65
  %155 = load double, ptr %6, align 8, !dbg !247, !tbaa !69
  %156 = load ptr, ptr %16, align 8, !dbg !248, !tbaa !65
  %157 = getelementptr inbounds nuw %struct.planet, ptr %156, i32 0, i32 3, !dbg !249
  %158 = load double, ptr %157, align 8, !dbg !249, !tbaa !161
  %159 = load ptr, ptr %16, align 8, !dbg !250, !tbaa !65
  %160 = getelementptr inbounds nuw %struct.planet, ptr %159, i32 0, i32 0, !dbg !251
  %161 = load double, ptr %160, align 8, !dbg !252, !tbaa !105
  %162 = call double @llvm.fmuladd.f64(double %155, double %158, double %161), !dbg !253
  store double %162, ptr %160, align 8, !dbg !254, !tbaa !105
  %163 = load double, ptr %6, align 8, !dbg !255, !tbaa !69
  %164 = load ptr, ptr %16, align 8, !dbg !256, !tbaa !65
  %165 = getelementptr inbounds nuw %struct.planet, ptr %164, i32 0, i32 4, !dbg !257
  %166 = load double, ptr %165, align 8, !dbg !257, !tbaa !172
  %167 = load ptr, ptr %16, align 8, !dbg !258, !tbaa !65
  %168 = getelementptr inbounds nuw %struct.planet, ptr %167, i32 0, i32 1, !dbg !259
  %169 = load double, ptr %168, align 8, !dbg !260, !tbaa !115
  %170 = call double @llvm.fmuladd.f64(double %163, double %166, double %169), !dbg !261
  store double %170, ptr %168, align 8, !dbg !262, !tbaa !115
  %171 = load double, ptr %6, align 8, !dbg !263, !tbaa !69
  %172 = load ptr, ptr %16, align 8, !dbg !264, !tbaa !65
  %173 = getelementptr inbounds nuw %struct.planet, ptr %172, i32 0, i32 5, !dbg !265
  %174 = load double, ptr %173, align 8, !dbg !265, !tbaa !183
  %175 = load ptr, ptr %16, align 8, !dbg !266, !tbaa !65
  %176 = getelementptr inbounds nuw %struct.planet, ptr %175, i32 0, i32 2, !dbg !267
  %177 = load double, ptr %176, align 8, !dbg !268, !tbaa !124
  %178 = call double @llvm.fmuladd.f64(double %171, double %174, double %177), !dbg !269
  store double %178, ptr %176, align 8, !dbg !270, !tbaa !124
  call void @llvm.lifetime.end.p0(ptr %16) #5, !dbg !271
  br label %179, !dbg !272

179:                                              ; preds = %150
  %180 = load i32, ptr %7, align 4, !dbg !273, !tbaa !63
  %181 = add nsw i32 %180, 1, !dbg !274
  store i32 %181, ptr %7, align 4, !dbg !275, !tbaa !63
  br label %146, !dbg !276, !llvm.loop !277

182:                                              ; preds = %146
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !280
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !280
  ret void, !dbg !281
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !282 double @sqrt(double noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local double @energy(i32 noundef %0, ptr noundef %1) #0 !dbg !286 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  store i32 %0, ptr %3, align 4, !tbaa !63
    #dbg_declare(ptr %3, !290, !DIExpression(), !307)
  store ptr %1, ptr %4, align 8, !tbaa !65
    #dbg_declare(ptr %4, !291, !DIExpression(), !308)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !309
    #dbg_declare(ptr %5, !292, !DIExpression(), !310)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !311
    #dbg_declare(ptr %6, !293, !DIExpression(), !312)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !311
    #dbg_declare(ptr %7, !294, !DIExpression(), !313)
  store double 0.000000e+00, ptr %5, align 8, !dbg !314, !tbaa !69
  store i32 0, ptr %6, align 4, !dbg !315, !tbaa !63
  br label %14, !dbg !316

14:                                               ; preds = %107, %2
  %15 = load i32, ptr %6, align 4, !dbg !317, !tbaa !63
  %16 = load i32, ptr %3, align 4, !dbg !318, !tbaa !63
  %17 = icmp slt i32 %15, %16, !dbg !319
  br i1 %17, label %18, label %110, !dbg !320

18:                                               ; preds = %14
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !321
    #dbg_declare(ptr %8, !295, !DIExpression(), !322)
  %19 = load ptr, ptr %4, align 8, !dbg !323, !tbaa !65
  %20 = load i32, ptr %6, align 4, !dbg !324, !tbaa !63
  %21 = sext i32 %20 to i64, !dbg !323
  %22 = getelementptr inbounds %struct.planet, ptr %19, i64 %21, !dbg !325
  store ptr %22, ptr %8, align 8, !dbg !326, !tbaa !65
  %23 = load ptr, ptr %8, align 8, !dbg !327, !tbaa !65
  %24 = getelementptr inbounds nuw %struct.planet, ptr %23, i32 0, i32 6, !dbg !328
  %25 = load double, ptr %24, align 8, !dbg !328, !tbaa !155
  %26 = fmul double 5.000000e-01, %25, !dbg !329
  %27 = load ptr, ptr %8, align 8, !dbg !330, !tbaa !65
  %28 = getelementptr inbounds nuw %struct.planet, ptr %27, i32 0, i32 3, !dbg !331
  %29 = load double, ptr %28, align 8, !dbg !331, !tbaa !161
  %30 = load ptr, ptr %8, align 8, !dbg !332, !tbaa !65
  %31 = getelementptr inbounds nuw %struct.planet, ptr %30, i32 0, i32 3, !dbg !333
  %32 = load double, ptr %31, align 8, !dbg !333, !tbaa !161
  %33 = load ptr, ptr %8, align 8, !dbg !334, !tbaa !65
  %34 = getelementptr inbounds nuw %struct.planet, ptr %33, i32 0, i32 4, !dbg !335
  %35 = load double, ptr %34, align 8, !dbg !335, !tbaa !172
  %36 = load ptr, ptr %8, align 8, !dbg !336, !tbaa !65
  %37 = getelementptr inbounds nuw %struct.planet, ptr %36, i32 0, i32 4, !dbg !337
  %38 = load double, ptr %37, align 8, !dbg !337, !tbaa !172
  %39 = fmul double %35, %38, !dbg !338
  %40 = call double @llvm.fmuladd.f64(double %29, double %32, double %39), !dbg !339
  %41 = load ptr, ptr %8, align 8, !dbg !340, !tbaa !65
  %42 = getelementptr inbounds nuw %struct.planet, ptr %41, i32 0, i32 5, !dbg !341
  %43 = load double, ptr %42, align 8, !dbg !341, !tbaa !183
  %44 = load ptr, ptr %8, align 8, !dbg !342, !tbaa !65
  %45 = getelementptr inbounds nuw %struct.planet, ptr %44, i32 0, i32 5, !dbg !343
  %46 = load double, ptr %45, align 8, !dbg !343, !tbaa !183
  %47 = call double @llvm.fmuladd.f64(double %43, double %46, double %40), !dbg !344
  %48 = load double, ptr %5, align 8, !dbg !345, !tbaa !69
  %49 = call double @llvm.fmuladd.f64(double %26, double %47, double %48), !dbg !346
  store double %49, ptr %5, align 8, !dbg !347, !tbaa !69
  %50 = load i32, ptr %6, align 4, !dbg !348, !tbaa !63
  %51 = add nsw i32 %50, 1, !dbg !349
  store i32 %51, ptr %7, align 4, !dbg !350, !tbaa !63
  br label %52, !dbg !351

52:                                               ; preds = %103, %18
  %53 = load i32, ptr %7, align 4, !dbg !352, !tbaa !63
  %54 = load i32, ptr %3, align 4, !dbg !353, !tbaa !63
  %55 = icmp slt i32 %53, %54, !dbg !354
  br i1 %55, label %56, label %106, !dbg !355

56:                                               ; preds = %52
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !356
    #dbg_declare(ptr %9, !299, !DIExpression(), !357)
  %57 = load ptr, ptr %4, align 8, !dbg !358, !tbaa !65
  %58 = load i32, ptr %7, align 4, !dbg !359, !tbaa !63
  %59 = sext i32 %58 to i64, !dbg !358
  %60 = getelementptr inbounds %struct.planet, ptr %57, i64 %59, !dbg !360
  store ptr %60, ptr %9, align 8, !dbg !361, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !362
    #dbg_declare(ptr %10, !303, !DIExpression(), !363)
  %61 = load ptr, ptr %8, align 8, !dbg !364, !tbaa !65
  %62 = getelementptr inbounds nuw %struct.planet, ptr %61, i32 0, i32 0, !dbg !365
  %63 = load double, ptr %62, align 8, !dbg !365, !tbaa !105
  %64 = load ptr, ptr %9, align 8, !dbg !366, !tbaa !65
  %65 = getelementptr inbounds nuw %struct.planet, ptr %64, i32 0, i32 0, !dbg !367
  %66 = load double, ptr %65, align 8, !dbg !367, !tbaa !105
  %67 = fsub double %63, %66, !dbg !368
  store double %67, ptr %10, align 8, !dbg !369, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !370
    #dbg_declare(ptr %11, !304, !DIExpression(), !371)
  %68 = load ptr, ptr %8, align 8, !dbg !372, !tbaa !65
  %69 = getelementptr inbounds nuw %struct.planet, ptr %68, i32 0, i32 1, !dbg !373
  %70 = load double, ptr %69, align 8, !dbg !373, !tbaa !115
  %71 = load ptr, ptr %9, align 8, !dbg !374, !tbaa !65
  %72 = getelementptr inbounds nuw %struct.planet, ptr %71, i32 0, i32 1, !dbg !375
  %73 = load double, ptr %72, align 8, !dbg !375, !tbaa !115
  %74 = fsub double %70, %73, !dbg !376
  store double %74, ptr %11, align 8, !dbg !377, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !378
    #dbg_declare(ptr %12, !305, !DIExpression(), !379)
  %75 = load ptr, ptr %8, align 8, !dbg !380, !tbaa !65
  %76 = getelementptr inbounds nuw %struct.planet, ptr %75, i32 0, i32 2, !dbg !381
  %77 = load double, ptr %76, align 8, !dbg !381, !tbaa !124
  %78 = load ptr, ptr %9, align 8, !dbg !382, !tbaa !65
  %79 = getelementptr inbounds nuw %struct.planet, ptr %78, i32 0, i32 2, !dbg !383
  %80 = load double, ptr %79, align 8, !dbg !383, !tbaa !124
  %81 = fsub double %77, %80, !dbg !384
  store double %81, ptr %12, align 8, !dbg !385, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !386
    #dbg_declare(ptr %13, !306, !DIExpression(), !387)
  %82 = load double, ptr %10, align 8, !dbg !388, !tbaa !69
  %83 = load double, ptr %10, align 8, !dbg !389, !tbaa !69
  %84 = load double, ptr %11, align 8, !dbg !390, !tbaa !69
  %85 = load double, ptr %11, align 8, !dbg !391, !tbaa !69
  %86 = fmul double %84, %85, !dbg !392
  %87 = call double @llvm.fmuladd.f64(double %82, double %83, double %86), !dbg !393
  %88 = load double, ptr %12, align 8, !dbg !394, !tbaa !69
  %89 = load double, ptr %12, align 8, !dbg !395, !tbaa !69
  %90 = call double @llvm.fmuladd.f64(double %88, double %89, double %87), !dbg !396
  %91 = call double @sqrt(double noundef %90) #5, !dbg !397
  store double %91, ptr %13, align 8, !dbg !398, !tbaa !69
  %92 = load ptr, ptr %8, align 8, !dbg !399, !tbaa !65
  %93 = getelementptr inbounds nuw %struct.planet, ptr %92, i32 0, i32 6, !dbg !400
  %94 = load double, ptr %93, align 8, !dbg !400, !tbaa !155
  %95 = load ptr, ptr %9, align 8, !dbg !401, !tbaa !65
  %96 = getelementptr inbounds nuw %struct.planet, ptr %95, i32 0, i32 6, !dbg !402
  %97 = load double, ptr %96, align 8, !dbg !402, !tbaa !155
  %98 = fmul double %94, %97, !dbg !403
  %99 = load double, ptr %13, align 8, !dbg !404, !tbaa !69
  %100 = fdiv double %98, %99, !dbg !405
  %101 = load double, ptr %5, align 8, !dbg !406, !tbaa !69
  %102 = fsub double %101, %100, !dbg !407
  store double %102, ptr %5, align 8, !dbg !408, !tbaa !69
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !409
  br label %103, !dbg !410

103:                                              ; preds = %56
  %104 = load i32, ptr %7, align 4, !dbg !411, !tbaa !63
  %105 = add nsw i32 %104, 1, !dbg !412
  store i32 %105, ptr %7, align 4, !dbg !413, !tbaa !63
  br label %52, !dbg !414, !llvm.loop !415

106:                                              ; preds = %52
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !418
  br label %107, !dbg !419

107:                                              ; preds = %106
  %108 = load i32, ptr %6, align 4, !dbg !420, !tbaa !63
  %109 = add nsw i32 %108, 1, !dbg !421
  store i32 %109, ptr %6, align 4, !dbg !422, !tbaa !63
  br label %14, !dbg !423, !llvm.loop !424

110:                                              ; preds = %14
  %111 = load double, ptr %5, align 8, !dbg !427, !tbaa !69
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !428
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !428
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !428
  ret double %111, !dbg !429
}

; Function Attrs: nounwind uwtable
define dso_local void @offset_momentum(i32 noundef %0, ptr noundef %1) #0 !dbg !430 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !63
    #dbg_declare(ptr %3, !434, !DIExpression(), !440)
  store ptr %1, ptr %4, align 8, !tbaa !65
    #dbg_declare(ptr %4, !435, !DIExpression(), !441)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !442
    #dbg_declare(ptr %5, !436, !DIExpression(), !443)
  store double 0.000000e+00, ptr %5, align 8, !dbg !444, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !442
    #dbg_declare(ptr %6, !437, !DIExpression(), !445)
  store double 0.000000e+00, ptr %6, align 8, !dbg !446, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !442
    #dbg_declare(ptr %7, !438, !DIExpression(), !447)
  store double 0.000000e+00, ptr %7, align 8, !dbg !448, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !449
    #dbg_declare(ptr %8, !439, !DIExpression(), !450)
  store i32 0, ptr %8, align 4, !dbg !451, !tbaa !63
  br label %9, !dbg !453

9:                                                ; preds = %56, %2
  %10 = load i32, ptr %8, align 4, !dbg !454, !tbaa !63
  %11 = load i32, ptr %3, align 4, !dbg !456, !tbaa !63
  %12 = icmp slt i32 %10, %11, !dbg !457
  br i1 %12, label %13, label %59, !dbg !458

13:                                               ; preds = %9
  %14 = load ptr, ptr %4, align 8, !dbg !459, !tbaa !65
  %15 = load i32, ptr %8, align 4, !dbg !461, !tbaa !63
  %16 = sext i32 %15 to i64, !dbg !459
  %17 = getelementptr inbounds %struct.planet, ptr %14, i64 %16, !dbg !459
  %18 = getelementptr inbounds nuw %struct.planet, ptr %17, i32 0, i32 3, !dbg !462
  %19 = load double, ptr %18, align 8, !dbg !462, !tbaa !161
  %20 = load ptr, ptr %4, align 8, !dbg !463, !tbaa !65
  %21 = load i32, ptr %8, align 4, !dbg !464, !tbaa !63
  %22 = sext i32 %21 to i64, !dbg !463
  %23 = getelementptr inbounds %struct.planet, ptr %20, i64 %22, !dbg !463
  %24 = getelementptr inbounds nuw %struct.planet, ptr %23, i32 0, i32 6, !dbg !465
  %25 = load double, ptr %24, align 8, !dbg !465, !tbaa !155
  %26 = load double, ptr %5, align 8, !dbg !466, !tbaa !69
  %27 = call double @llvm.fmuladd.f64(double %19, double %25, double %26), !dbg !467
  store double %27, ptr %5, align 8, !dbg !468, !tbaa !69
  %28 = load ptr, ptr %4, align 8, !dbg !469, !tbaa !65
  %29 = load i32, ptr %8, align 4, !dbg !470, !tbaa !63
  %30 = sext i32 %29 to i64, !dbg !469
  %31 = getelementptr inbounds %struct.planet, ptr %28, i64 %30, !dbg !469
  %32 = getelementptr inbounds nuw %struct.planet, ptr %31, i32 0, i32 4, !dbg !471
  %33 = load double, ptr %32, align 8, !dbg !471, !tbaa !172
  %34 = load ptr, ptr %4, align 8, !dbg !472, !tbaa !65
  %35 = load i32, ptr %8, align 4, !dbg !473, !tbaa !63
  %36 = sext i32 %35 to i64, !dbg !472
  %37 = getelementptr inbounds %struct.planet, ptr %34, i64 %36, !dbg !472
  %38 = getelementptr inbounds nuw %struct.planet, ptr %37, i32 0, i32 6, !dbg !474
  %39 = load double, ptr %38, align 8, !dbg !474, !tbaa !155
  %40 = load double, ptr %6, align 8, !dbg !475, !tbaa !69
  %41 = call double @llvm.fmuladd.f64(double %33, double %39, double %40), !dbg !476
  store double %41, ptr %6, align 8, !dbg !477, !tbaa !69
  %42 = load ptr, ptr %4, align 8, !dbg !478, !tbaa !65
  %43 = load i32, ptr %8, align 4, !dbg !479, !tbaa !63
  %44 = sext i32 %43 to i64, !dbg !478
  %45 = getelementptr inbounds %struct.planet, ptr %42, i64 %44, !dbg !478
  %46 = getelementptr inbounds nuw %struct.planet, ptr %45, i32 0, i32 5, !dbg !480
  %47 = load double, ptr %46, align 8, !dbg !480, !tbaa !183
  %48 = load ptr, ptr %4, align 8, !dbg !481, !tbaa !65
  %49 = load i32, ptr %8, align 4, !dbg !482, !tbaa !63
  %50 = sext i32 %49 to i64, !dbg !481
  %51 = getelementptr inbounds %struct.planet, ptr %48, i64 %50, !dbg !481
  %52 = getelementptr inbounds nuw %struct.planet, ptr %51, i32 0, i32 6, !dbg !483
  %53 = load double, ptr %52, align 8, !dbg !483, !tbaa !155
  %54 = load double, ptr %7, align 8, !dbg !484, !tbaa !69
  %55 = call double @llvm.fmuladd.f64(double %47, double %53, double %54), !dbg !485
  store double %55, ptr %7, align 8, !dbg !486, !tbaa !69
  br label %56, !dbg !487

56:                                               ; preds = %13
  %57 = load i32, ptr %8, align 4, !dbg !488, !tbaa !63
  %58 = add nsw i32 %57, 1, !dbg !489
  store i32 %58, ptr %8, align 4, !dbg !490, !tbaa !63
  br label %9, !dbg !491, !llvm.loop !492

59:                                               ; preds = %9
  %60 = load double, ptr %5, align 8, !dbg !495, !tbaa !69
  %61 = fneg double %60, !dbg !496
  %62 = fdiv double %61, f0x4043BD3CC9BE45DE, !dbg !497
  %63 = load ptr, ptr %4, align 8, !dbg !498, !tbaa !65
  %64 = getelementptr inbounds %struct.planet, ptr %63, i64 0, !dbg !498
  %65 = getelementptr inbounds nuw %struct.planet, ptr %64, i32 0, i32 3, !dbg !499
  store double %62, ptr %65, align 8, !dbg !500, !tbaa !161
  %66 = load double, ptr %6, align 8, !dbg !501, !tbaa !69
  %67 = fneg double %66, !dbg !502
  %68 = fdiv double %67, f0x4043BD3CC9BE45DE, !dbg !503
  %69 = load ptr, ptr %4, align 8, !dbg !504, !tbaa !65
  %70 = getelementptr inbounds %struct.planet, ptr %69, i64 0, !dbg !504
  %71 = getelementptr inbounds nuw %struct.planet, ptr %70, i32 0, i32 4, !dbg !505
  store double %68, ptr %71, align 8, !dbg !506, !tbaa !172
  %72 = load double, ptr %7, align 8, !dbg !507, !tbaa !69
  %73 = fneg double %72, !dbg !508
  %74 = fdiv double %73, f0x4043BD3CC9BE45DE, !dbg !509
  %75 = load ptr, ptr %4, align 8, !dbg !510, !tbaa !65
  %76 = getelementptr inbounds %struct.planet, ptr %75, i64 0, !dbg !510
  %77 = getelementptr inbounds nuw %struct.planet, ptr %76, i32 0, i32 5, !dbg !511
  store double %74, ptr %77, align 8, !dbg !512, !tbaa !183
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !513
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !513
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !513
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !513
  ret void, !dbg !514
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !515 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !63
    #dbg_declare(ptr %4, !521, !DIExpression(), !525)
  store ptr %1, ptr %5, align 8, !tbaa !526
    #dbg_declare(ptr %5, !522, !DIExpression(), !529)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !530
    #dbg_declare(ptr %6, !523, !DIExpression(), !531)
  store i32 5000000, ptr %6, align 4, !dbg !532, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !533
    #dbg_declare(ptr %7, !524, !DIExpression(), !534)
  call void @offset_momentum(i32 noundef 5, ptr noundef @bodies), !dbg !535
  %8 = call double @energy(i32 noundef 5, ptr noundef @bodies), !dbg !536
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %8), !dbg !537
  store i32 1, ptr %7, align 4, !dbg !538, !tbaa !63
  br label %10, !dbg !540

10:                                               ; preds = %15, %2
  %11 = load i32, ptr %7, align 4, !dbg !541, !tbaa !63
  %12 = load i32, ptr %6, align 4, !dbg !543, !tbaa !63
  %13 = icmp sle i32 %11, %12, !dbg !544
  br i1 %13, label %14, label %18, !dbg !545

14:                                               ; preds = %10
  call void @advance(i32 noundef 5, ptr noundef @bodies, double noundef 1.000000e-02), !dbg !546
  br label %15, !dbg !547

15:                                               ; preds = %14
  %16 = load i32, ptr %7, align 4, !dbg !548, !tbaa !63
  %17 = add nsw i32 %16, 1, !dbg !549
  store i32 %17, ptr %7, align 4, !dbg !550, !tbaa !63
  br label %10, !dbg !551, !llvm.loop !552

18:                                               ; preds = %10
  %19 = call double @energy(i32 noundef 5, ptr noundef @bodies), !dbg !555
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %19), !dbg !556
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !557
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !557
  ret i32 0, !dbg !558
}

declare !dbg !559 i32 @printf(ptr noundef, ...) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!24, !25, !26, !27, !28}
!llvm.ident = !{!29}
!llvm.errno.tbaa = !{!30}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "bodies", scope: !2, file: !3, line: 88, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c", directory: ".", checksumkind: CSK_MD5, checksum: "6aa85ab4e24871c0729366fd616dde31")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 136, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 48, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 6)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 2240, elements: !22)
!12 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "planet", file: !3, line: 17, size: 448, elements: !13)
!13 = !{!14, !16, !17, !18, !19, !20, !21}
!14 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !12, file: !3, line: 18, baseType: !15, size: 64)
!15 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!16 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !12, file: !3, line: 18, baseType: !15, size: 64, offset: 64)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "z", scope: !12, file: !3, line: 18, baseType: !15, size: 64, offset: 128)
!18 = !DIDerivedType(tag: DW_TAG_member, name: "vx", scope: !12, file: !3, line: 19, baseType: !15, size: 64, offset: 192)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "vy", scope: !12, file: !3, line: 19, baseType: !15, size: 64, offset: 256)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "vz", scope: !12, file: !3, line: 19, baseType: !15, size: 64, offset: 320)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "mass", scope: !12, file: !3, line: 20, baseType: !15, size: 64, offset: 384)
!22 = !{!23}
!23 = !DISubrange(count: 5)
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"__libc_errno", !32, i64 0}
!32 = !{!"int", !33, i64 0}
!33 = !{!"omnipotent char", !34, i64 0}
!34 = !{!"Simple C/C++ TBAA"}
!35 = distinct !DISubprogram(name: "advance", scope: !3, file: !3, line: 23, type: !36, scopeLine: 24, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !40, keyInstructions: true)
!36 = !DISubroutineType(types: !37)
!37 = !{null, !38, !39, !15}
!38 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!39 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !12, size: 64)
!40 = !{!41, !42, !43, !44, !45, !46, !50, !54, !55, !56, !57, !58, !59}
!41 = !DILocalVariable(name: "nbodies", arg: 1, scope: !35, file: !3, line: 23, type: !38)
!42 = !DILocalVariable(name: "bodies", arg: 2, scope: !35, file: !3, line: 23, type: !39)
!43 = !DILocalVariable(name: "dt", arg: 3, scope: !35, file: !3, line: 23, type: !15)
!44 = !DILocalVariable(name: "i", scope: !35, file: !3, line: 25, type: !38)
!45 = !DILocalVariable(name: "j", scope: !35, file: !3, line: 25, type: !38)
!46 = !DILocalVariable(name: "b", scope: !47, file: !3, line: 28, type: !39)
!47 = distinct !DILexicalBlock(scope: !48, file: !3, line: 27, column: 33)
!48 = distinct !DILexicalBlock(scope: !49, file: !3, line: 27, column: 3)
!49 = distinct !DILexicalBlock(scope: !35, file: !3, line: 27, column: 3)
!50 = !DILocalVariable(name: "b2", scope: !51, file: !3, line: 30, type: !39)
!51 = distinct !DILexicalBlock(scope: !52, file: !3, line: 29, column: 39)
!52 = distinct !DILexicalBlock(scope: !53, file: !3, line: 29, column: 5)
!53 = distinct !DILexicalBlock(scope: !47, file: !3, line: 29, column: 5)
!54 = !DILocalVariable(name: "dx", scope: !51, file: !3, line: 31, type: !15)
!55 = !DILocalVariable(name: "dy", scope: !51, file: !3, line: 32, type: !15)
!56 = !DILocalVariable(name: "dz", scope: !51, file: !3, line: 33, type: !15)
!57 = !DILocalVariable(name: "distance", scope: !51, file: !3, line: 34, type: !15)
!58 = !DILocalVariable(name: "mag", scope: !51, file: !3, line: 35, type: !15)
!59 = !DILocalVariable(name: "b", scope: !60, file: !3, line: 45, type: !39)
!60 = distinct !DILexicalBlock(scope: !61, file: !3, line: 44, column: 33)
!61 = distinct !DILexicalBlock(scope: !62, file: !3, line: 44, column: 3)
!62 = distinct !DILexicalBlock(scope: !35, file: !3, line: 44, column: 3)
!63 = !{!32, !32, i64 0}
!64 = !DILocation(line: 23, column: 18, scope: !35)
!65 = !{!66, !66, i64 0}
!66 = !{!"p1 _ZTS6planet", !67, i64 0}
!67 = !{!"any pointer", !33, i64 0}
!68 = !DILocation(line: 23, column: 43, scope: !35)
!69 = !{!70, !70, i64 0}
!70 = !{!"double", !33, i64 0}
!71 = !DILocation(line: 23, column: 58, scope: !35)
!72 = !DILocation(line: 25, column: 3, scope: !35)
!73 = !DILocation(line: 25, column: 7, scope: !35)
!74 = !DILocation(line: 25, column: 10, scope: !35)
!75 = !DILocation(line: 27, column: 10, scope: !49, atomGroup: 1, atomRank: 1)
!76 = !DILocation(line: 27, column: 8, scope: !49)
!77 = !DILocation(line: 27, column: 15, scope: !48)
!78 = !DILocation(line: 27, column: 19, scope: !48)
!79 = !DILocation(line: 27, column: 17, scope: !48, atomGroup: 2, atomRank: 1)
!80 = !DILocation(line: 27, column: 3, scope: !49, atomGroup: 3, atomRank: 1)
!81 = !DILocation(line: 28, column: 5, scope: !47)
!82 = !DILocation(line: 28, column: 21, scope: !47)
!83 = !DILocation(line: 28, column: 27, scope: !47)
!84 = !DILocation(line: 28, column: 34, scope: !47)
!85 = !DILocation(line: 28, column: 27, scope: !47, atomGroup: 4, atomRank: 2)
!86 = !DILocation(line: 28, column: 21, scope: !47, atomGroup: 4, atomRank: 1)
!87 = !DILocation(line: 29, column: 14, scope: !53)
!88 = !DILocation(line: 29, column: 16, scope: !53, atomGroup: 5, atomRank: 2)
!89 = !DILocation(line: 29, column: 12, scope: !53, atomGroup: 5, atomRank: 1)
!90 = !DILocation(line: 29, column: 10, scope: !53)
!91 = !DILocation(line: 29, column: 21, scope: !52)
!92 = !DILocation(line: 29, column: 25, scope: !52)
!93 = !DILocation(line: 29, column: 23, scope: !52, atomGroup: 6, atomRank: 1)
!94 = !DILocation(line: 29, column: 5, scope: !53, atomGroup: 7, atomRank: 1)
!95 = !DILocation(line: 30, column: 7, scope: !51)
!96 = !DILocation(line: 30, column: 23, scope: !51)
!97 = !DILocation(line: 30, column: 30, scope: !51)
!98 = !DILocation(line: 30, column: 37, scope: !51)
!99 = !DILocation(line: 30, column: 30, scope: !51, atomGroup: 8, atomRank: 2)
!100 = !DILocation(line: 30, column: 23, scope: !51, atomGroup: 8, atomRank: 1)
!101 = !DILocation(line: 31, column: 7, scope: !51)
!102 = !DILocation(line: 31, column: 14, scope: !51)
!103 = !DILocation(line: 31, column: 19, scope: !51)
!104 = !DILocation(line: 31, column: 22, scope: !51)
!105 = !{!106, !70, i64 0}
!106 = !{!"planet", !70, i64 0, !70, i64 8, !70, i64 16, !70, i64 24, !70, i64 32, !70, i64 40, !70, i64 48}
!107 = !DILocation(line: 31, column: 26, scope: !51)
!108 = !DILocation(line: 31, column: 30, scope: !51)
!109 = !DILocation(line: 31, column: 24, scope: !51, atomGroup: 9, atomRank: 2)
!110 = !DILocation(line: 31, column: 14, scope: !51, atomGroup: 9, atomRank: 1)
!111 = !DILocation(line: 32, column: 7, scope: !51)
!112 = !DILocation(line: 32, column: 14, scope: !51)
!113 = !DILocation(line: 32, column: 19, scope: !51)
!114 = !DILocation(line: 32, column: 22, scope: !51)
!115 = !{!106, !70, i64 8}
!116 = !DILocation(line: 32, column: 26, scope: !51)
!117 = !DILocation(line: 32, column: 30, scope: !51)
!118 = !DILocation(line: 32, column: 24, scope: !51, atomGroup: 10, atomRank: 2)
!119 = !DILocation(line: 32, column: 14, scope: !51, atomGroup: 10, atomRank: 1)
!120 = !DILocation(line: 33, column: 7, scope: !51)
!121 = !DILocation(line: 33, column: 14, scope: !51)
!122 = !DILocation(line: 33, column: 19, scope: !51)
!123 = !DILocation(line: 33, column: 22, scope: !51)
!124 = !{!106, !70, i64 16}
!125 = !DILocation(line: 33, column: 26, scope: !51)
!126 = !DILocation(line: 33, column: 30, scope: !51)
!127 = !DILocation(line: 33, column: 24, scope: !51, atomGroup: 11, atomRank: 2)
!128 = !DILocation(line: 33, column: 14, scope: !51, atomGroup: 11, atomRank: 1)
!129 = !DILocation(line: 34, column: 7, scope: !51)
!130 = !DILocation(line: 34, column: 14, scope: !51)
!131 = !DILocation(line: 34, column: 30, scope: !51)
!132 = !DILocation(line: 34, column: 35, scope: !51)
!133 = !DILocation(line: 34, column: 40, scope: !51)
!134 = !DILocation(line: 34, column: 45, scope: !51)
!135 = !DILocation(line: 34, column: 43, scope: !51)
!136 = !DILocation(line: 34, column: 38, scope: !51)
!137 = !DILocation(line: 34, column: 50, scope: !51)
!138 = !DILocation(line: 34, column: 55, scope: !51)
!139 = !DILocation(line: 34, column: 48, scope: !51)
!140 = !DILocation(line: 34, column: 25, scope: !51, atomGroup: 12, atomRank: 2)
!141 = !DILocation(line: 34, column: 14, scope: !51, atomGroup: 12, atomRank: 1)
!142 = !DILocation(line: 35, column: 7, scope: !51)
!143 = !DILocation(line: 35, column: 14, scope: !51)
!144 = !DILocation(line: 35, column: 20, scope: !51)
!145 = !DILocation(line: 35, column: 26, scope: !51)
!146 = !DILocation(line: 35, column: 37, scope: !51)
!147 = !DILocation(line: 35, column: 35, scope: !51)
!148 = !DILocation(line: 35, column: 48, scope: !51)
!149 = !DILocation(line: 35, column: 46, scope: !51)
!150 = !DILocation(line: 35, column: 23, scope: !51, atomGroup: 13, atomRank: 2)
!151 = !DILocation(line: 35, column: 14, scope: !51, atomGroup: 13, atomRank: 1)
!152 = !DILocation(line: 36, column: 16, scope: !51)
!153 = !DILocation(line: 36, column: 21, scope: !51)
!154 = !DILocation(line: 36, column: 25, scope: !51)
!155 = !{!106, !70, i64 48}
!156 = !DILocation(line: 36, column: 19, scope: !51)
!157 = !DILocation(line: 36, column: 32, scope: !51)
!158 = !DILocation(line: 36, column: 7, scope: !51)
!159 = !DILocation(line: 36, column: 10, scope: !51)
!160 = !DILocation(line: 36, column: 13, scope: !51)
!161 = !{!106, !70, i64 24}
!162 = !DILocation(line: 36, column: 13, scope: !51, atomGroup: 14, atomRank: 2)
!163 = !DILocation(line: 36, column: 13, scope: !51, atomGroup: 14, atomRank: 1)
!164 = !DILocation(line: 37, column: 16, scope: !51)
!165 = !DILocation(line: 37, column: 21, scope: !51)
!166 = !DILocation(line: 37, column: 25, scope: !51)
!167 = !DILocation(line: 37, column: 19, scope: !51)
!168 = !DILocation(line: 37, column: 32, scope: !51)
!169 = !DILocation(line: 37, column: 7, scope: !51)
!170 = !DILocation(line: 37, column: 10, scope: !51)
!171 = !DILocation(line: 37, column: 13, scope: !51)
!172 = !{!106, !70, i64 32}
!173 = !DILocation(line: 37, column: 13, scope: !51, atomGroup: 15, atomRank: 2)
!174 = !DILocation(line: 37, column: 13, scope: !51, atomGroup: 15, atomRank: 1)
!175 = !DILocation(line: 38, column: 16, scope: !51)
!176 = !DILocation(line: 38, column: 21, scope: !51)
!177 = !DILocation(line: 38, column: 25, scope: !51)
!178 = !DILocation(line: 38, column: 19, scope: !51)
!179 = !DILocation(line: 38, column: 32, scope: !51)
!180 = !DILocation(line: 38, column: 7, scope: !51)
!181 = !DILocation(line: 38, column: 10, scope: !51)
!182 = !DILocation(line: 38, column: 13, scope: !51)
!183 = !{!106, !70, i64 40}
!184 = !DILocation(line: 38, column: 13, scope: !51, atomGroup: 16, atomRank: 2)
!185 = !DILocation(line: 38, column: 13, scope: !51, atomGroup: 16, atomRank: 1)
!186 = !DILocation(line: 39, column: 17, scope: !51)
!187 = !DILocation(line: 39, column: 22, scope: !51)
!188 = !DILocation(line: 39, column: 25, scope: !51)
!189 = !DILocation(line: 39, column: 20, scope: !51)
!190 = !DILocation(line: 39, column: 32, scope: !51)
!191 = !DILocation(line: 39, column: 7, scope: !51)
!192 = !DILocation(line: 39, column: 11, scope: !51)
!193 = !DILocation(line: 39, column: 14, scope: !51)
!194 = !DILocation(line: 39, column: 14, scope: !51, atomGroup: 17, atomRank: 2)
!195 = !DILocation(line: 39, column: 14, scope: !51, atomGroup: 17, atomRank: 1)
!196 = !DILocation(line: 40, column: 17, scope: !51)
!197 = !DILocation(line: 40, column: 22, scope: !51)
!198 = !DILocation(line: 40, column: 25, scope: !51)
!199 = !DILocation(line: 40, column: 20, scope: !51)
!200 = !DILocation(line: 40, column: 32, scope: !51)
!201 = !DILocation(line: 40, column: 7, scope: !51)
!202 = !DILocation(line: 40, column: 11, scope: !51)
!203 = !DILocation(line: 40, column: 14, scope: !51)
!204 = !DILocation(line: 40, column: 14, scope: !51, atomGroup: 18, atomRank: 2)
!205 = !DILocation(line: 40, column: 14, scope: !51, atomGroup: 18, atomRank: 1)
!206 = !DILocation(line: 41, column: 17, scope: !51)
!207 = !DILocation(line: 41, column: 22, scope: !51)
!208 = !DILocation(line: 41, column: 25, scope: !51)
!209 = !DILocation(line: 41, column: 20, scope: !51)
!210 = !DILocation(line: 41, column: 32, scope: !51)
!211 = !DILocation(line: 41, column: 7, scope: !51)
!212 = !DILocation(line: 41, column: 11, scope: !51)
!213 = !DILocation(line: 41, column: 14, scope: !51)
!214 = !DILocation(line: 41, column: 14, scope: !51, atomGroup: 19, atomRank: 2)
!215 = !DILocation(line: 41, column: 14, scope: !51, atomGroup: 19, atomRank: 1)
!216 = !DILocation(line: 42, column: 5, scope: !52)
!217 = !DILocation(line: 42, column: 5, scope: !51, atomGroup: 21, atomRank: 1)
!218 = !DILocation(line: 29, column: 35, scope: !52)
!219 = !DILocation(line: 29, column: 35, scope: !52, atomGroup: 20, atomRank: 2)
!220 = !DILocation(line: 29, column: 35, scope: !52, atomGroup: 20, atomRank: 1)
!221 = !DILocation(line: 29, column: 5, scope: !52)
!222 = distinct !{!222, !223, !224, !225}
!223 = !DILocation(line: 29, column: 5, scope: !53)
!224 = !DILocation(line: 42, column: 5, scope: !53)
!225 = !{!"llvm.loop.mustprogress"}
!226 = !DILocation(line: 43, column: 3, scope: !48)
!227 = !DILocation(line: 43, column: 3, scope: !47, atomGroup: 23, atomRank: 1)
!228 = !DILocation(line: 27, column: 29, scope: !48)
!229 = !DILocation(line: 27, column: 29, scope: !48, atomGroup: 22, atomRank: 2)
!230 = !DILocation(line: 27, column: 29, scope: !48, atomGroup: 22, atomRank: 1)
!231 = !DILocation(line: 27, column: 3, scope: !48)
!232 = distinct !{!232, !233, !234, !225}
!233 = !DILocation(line: 27, column: 3, scope: !49)
!234 = !DILocation(line: 43, column: 3, scope: !49)
!235 = !DILocation(line: 44, column: 10, scope: !62, atomGroup: 24, atomRank: 1)
!236 = !DILocation(line: 44, column: 8, scope: !62)
!237 = !DILocation(line: 44, column: 15, scope: !61)
!238 = !DILocation(line: 44, column: 19, scope: !61)
!239 = !DILocation(line: 44, column: 17, scope: !61, atomGroup: 25, atomRank: 1)
!240 = !DILocation(line: 44, column: 3, scope: !62, atomGroup: 26, atomRank: 1)
!241 = !DILocation(line: 45, column: 5, scope: !60)
!242 = !DILocation(line: 45, column: 21, scope: !60)
!243 = !DILocation(line: 45, column: 27, scope: !60)
!244 = !DILocation(line: 45, column: 34, scope: !60)
!245 = !DILocation(line: 45, column: 27, scope: !60, atomGroup: 27, atomRank: 2)
!246 = !DILocation(line: 45, column: 21, scope: !60, atomGroup: 27, atomRank: 1)
!247 = !DILocation(line: 46, column: 13, scope: !60)
!248 = !DILocation(line: 46, column: 18, scope: !60)
!249 = !DILocation(line: 46, column: 21, scope: !60)
!250 = !DILocation(line: 46, column: 5, scope: !60)
!251 = !DILocation(line: 46, column: 8, scope: !60)
!252 = !DILocation(line: 46, column: 10, scope: !60)
!253 = !DILocation(line: 46, column: 10, scope: !60, atomGroup: 28, atomRank: 2)
!254 = !DILocation(line: 46, column: 10, scope: !60, atomGroup: 28, atomRank: 1)
!255 = !DILocation(line: 47, column: 13, scope: !60)
!256 = !DILocation(line: 47, column: 18, scope: !60)
!257 = !DILocation(line: 47, column: 21, scope: !60)
!258 = !DILocation(line: 47, column: 5, scope: !60)
!259 = !DILocation(line: 47, column: 8, scope: !60)
!260 = !DILocation(line: 47, column: 10, scope: !60)
!261 = !DILocation(line: 47, column: 10, scope: !60, atomGroup: 29, atomRank: 2)
!262 = !DILocation(line: 47, column: 10, scope: !60, atomGroup: 29, atomRank: 1)
!263 = !DILocation(line: 48, column: 13, scope: !60)
!264 = !DILocation(line: 48, column: 18, scope: !60)
!265 = !DILocation(line: 48, column: 21, scope: !60)
!266 = !DILocation(line: 48, column: 5, scope: !60)
!267 = !DILocation(line: 48, column: 8, scope: !60)
!268 = !DILocation(line: 48, column: 10, scope: !60)
!269 = !DILocation(line: 48, column: 10, scope: !60, atomGroup: 30, atomRank: 2)
!270 = !DILocation(line: 48, column: 10, scope: !60, atomGroup: 30, atomRank: 1)
!271 = !DILocation(line: 49, column: 3, scope: !61)
!272 = !DILocation(line: 49, column: 3, scope: !60, atomGroup: 32, atomRank: 1)
!273 = !DILocation(line: 44, column: 29, scope: !61)
!274 = !DILocation(line: 44, column: 29, scope: !61, atomGroup: 31, atomRank: 2)
!275 = !DILocation(line: 44, column: 29, scope: !61, atomGroup: 31, atomRank: 1)
!276 = !DILocation(line: 44, column: 3, scope: !61)
!277 = distinct !{!277, !278, !279, !225}
!278 = !DILocation(line: 44, column: 3, scope: !62)
!279 = !DILocation(line: 49, column: 3, scope: !62)
!280 = !DILocation(line: 50, column: 1, scope: !35)
!281 = !DILocation(line: 50, column: 1, scope: !35, atomGroup: 33, atomRank: 1)
!282 = !DISubprogram(name: "sqrt", scope: !283, file: !283, line: 180, type: !284, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!283 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!284 = !DISubroutineType(types: !285)
!285 = !{!15, !15}
!286 = distinct !DISubprogram(name: "energy", scope: !3, file: !3, line: 52, type: !287, scopeLine: 53, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !289, keyInstructions: true)
!287 = !DISubroutineType(types: !288)
!288 = !{!15, !38, !39}
!289 = !{!290, !291, !292, !293, !294, !295, !299, !303, !304, !305, !306}
!290 = !DILocalVariable(name: "nbodies", arg: 1, scope: !286, file: !3, line: 52, type: !38)
!291 = !DILocalVariable(name: "bodies", arg: 2, scope: !286, file: !3, line: 52, type: !39)
!292 = !DILocalVariable(name: "e", scope: !286, file: !3, line: 54, type: !15)
!293 = !DILocalVariable(name: "i", scope: !286, file: !3, line: 55, type: !38)
!294 = !DILocalVariable(name: "j", scope: !286, file: !3, line: 55, type: !38)
!295 = !DILocalVariable(name: "b", scope: !296, file: !3, line: 59, type: !39)
!296 = distinct !DILexicalBlock(scope: !297, file: !3, line: 58, column: 33)
!297 = distinct !DILexicalBlock(scope: !298, file: !3, line: 58, column: 3)
!298 = distinct !DILexicalBlock(scope: !286, file: !3, line: 58, column: 3)
!299 = !DILocalVariable(name: "b2", scope: !300, file: !3, line: 62, type: !39)
!300 = distinct !DILexicalBlock(scope: !301, file: !3, line: 61, column: 39)
!301 = distinct !DILexicalBlock(scope: !302, file: !3, line: 61, column: 5)
!302 = distinct !DILexicalBlock(scope: !296, file: !3, line: 61, column: 5)
!303 = !DILocalVariable(name: "dx", scope: !300, file: !3, line: 63, type: !15)
!304 = !DILocalVariable(name: "dy", scope: !300, file: !3, line: 64, type: !15)
!305 = !DILocalVariable(name: "dz", scope: !300, file: !3, line: 65, type: !15)
!306 = !DILocalVariable(name: "distance", scope: !300, file: !3, line: 66, type: !15)
!307 = !DILocation(line: 52, column: 19, scope: !286)
!308 = !DILocation(line: 52, column: 44, scope: !286)
!309 = !DILocation(line: 54, column: 3, scope: !286)
!310 = !DILocation(line: 54, column: 10, scope: !286)
!311 = !DILocation(line: 55, column: 3, scope: !286)
!312 = !DILocation(line: 55, column: 7, scope: !286)
!313 = !DILocation(line: 55, column: 10, scope: !286)
!314 = !DILocation(line: 57, column: 5, scope: !286, atomGroup: 1, atomRank: 1)
!315 = !DILocation(line: 58, column: 10, scope: !298, atomGroup: 2, atomRank: 1)
!316 = !DILocation(line: 58, column: 8, scope: !298)
!317 = !DILocation(line: 58, column: 15, scope: !297)
!318 = !DILocation(line: 58, column: 19, scope: !297)
!319 = !DILocation(line: 58, column: 17, scope: !297, atomGroup: 3, atomRank: 1)
!320 = !DILocation(line: 58, column: 3, scope: !298, atomGroup: 4, atomRank: 1)
!321 = !DILocation(line: 59, column: 5, scope: !296)
!322 = !DILocation(line: 59, column: 21, scope: !296)
!323 = !DILocation(line: 59, column: 27, scope: !296)
!324 = !DILocation(line: 59, column: 34, scope: !296)
!325 = !DILocation(line: 59, column: 27, scope: !296, atomGroup: 5, atomRank: 2)
!326 = !DILocation(line: 59, column: 21, scope: !296, atomGroup: 5, atomRank: 1)
!327 = !DILocation(line: 60, column: 16, scope: !296)
!328 = !DILocation(line: 60, column: 19, scope: !296)
!329 = !DILocation(line: 60, column: 14, scope: !296)
!330 = !DILocation(line: 60, column: 27, scope: !296)
!331 = !DILocation(line: 60, column: 30, scope: !296)
!332 = !DILocation(line: 60, column: 35, scope: !296)
!333 = !DILocation(line: 60, column: 38, scope: !296)
!334 = !DILocation(line: 60, column: 43, scope: !296)
!335 = !DILocation(line: 60, column: 46, scope: !296)
!336 = !DILocation(line: 60, column: 51, scope: !296)
!337 = !DILocation(line: 60, column: 54, scope: !296)
!338 = !DILocation(line: 60, column: 49, scope: !296)
!339 = !DILocation(line: 60, column: 41, scope: !296)
!340 = !DILocation(line: 60, column: 59, scope: !296)
!341 = !DILocation(line: 60, column: 62, scope: !296)
!342 = !DILocation(line: 60, column: 67, scope: !296)
!343 = !DILocation(line: 60, column: 70, scope: !296)
!344 = !DILocation(line: 60, column: 57, scope: !296)
!345 = !DILocation(line: 60, column: 7, scope: !296)
!346 = !DILocation(line: 60, column: 7, scope: !296, atomGroup: 6, atomRank: 2)
!347 = !DILocation(line: 60, column: 7, scope: !296, atomGroup: 6, atomRank: 1)
!348 = !DILocation(line: 61, column: 14, scope: !302)
!349 = !DILocation(line: 61, column: 16, scope: !302, atomGroup: 7, atomRank: 2)
!350 = !DILocation(line: 61, column: 12, scope: !302, atomGroup: 7, atomRank: 1)
!351 = !DILocation(line: 61, column: 10, scope: !302)
!352 = !DILocation(line: 61, column: 21, scope: !301)
!353 = !DILocation(line: 61, column: 25, scope: !301)
!354 = !DILocation(line: 61, column: 23, scope: !301, atomGroup: 8, atomRank: 1)
!355 = !DILocation(line: 61, column: 5, scope: !302, atomGroup: 9, atomRank: 1)
!356 = !DILocation(line: 62, column: 7, scope: !300)
!357 = !DILocation(line: 62, column: 23, scope: !300)
!358 = !DILocation(line: 62, column: 30, scope: !300)
!359 = !DILocation(line: 62, column: 37, scope: !300)
!360 = !DILocation(line: 62, column: 30, scope: !300, atomGroup: 10, atomRank: 2)
!361 = !DILocation(line: 62, column: 23, scope: !300, atomGroup: 10, atomRank: 1)
!362 = !DILocation(line: 63, column: 7, scope: !300)
!363 = !DILocation(line: 63, column: 14, scope: !300)
!364 = !DILocation(line: 63, column: 19, scope: !300)
!365 = !DILocation(line: 63, column: 22, scope: !300)
!366 = !DILocation(line: 63, column: 26, scope: !300)
!367 = !DILocation(line: 63, column: 30, scope: !300)
!368 = !DILocation(line: 63, column: 24, scope: !300, atomGroup: 11, atomRank: 2)
!369 = !DILocation(line: 63, column: 14, scope: !300, atomGroup: 11, atomRank: 1)
!370 = !DILocation(line: 64, column: 7, scope: !300)
!371 = !DILocation(line: 64, column: 14, scope: !300)
!372 = !DILocation(line: 64, column: 19, scope: !300)
!373 = !DILocation(line: 64, column: 22, scope: !300)
!374 = !DILocation(line: 64, column: 26, scope: !300)
!375 = !DILocation(line: 64, column: 30, scope: !300)
!376 = !DILocation(line: 64, column: 24, scope: !300, atomGroup: 12, atomRank: 2)
!377 = !DILocation(line: 64, column: 14, scope: !300, atomGroup: 12, atomRank: 1)
!378 = !DILocation(line: 65, column: 7, scope: !300)
!379 = !DILocation(line: 65, column: 14, scope: !300)
!380 = !DILocation(line: 65, column: 19, scope: !300)
!381 = !DILocation(line: 65, column: 22, scope: !300)
!382 = !DILocation(line: 65, column: 26, scope: !300)
!383 = !DILocation(line: 65, column: 30, scope: !300)
!384 = !DILocation(line: 65, column: 24, scope: !300, atomGroup: 13, atomRank: 2)
!385 = !DILocation(line: 65, column: 14, scope: !300, atomGroup: 13, atomRank: 1)
!386 = !DILocation(line: 66, column: 7, scope: !300)
!387 = !DILocation(line: 66, column: 14, scope: !300)
!388 = !DILocation(line: 66, column: 30, scope: !300)
!389 = !DILocation(line: 66, column: 35, scope: !300)
!390 = !DILocation(line: 66, column: 40, scope: !300)
!391 = !DILocation(line: 66, column: 45, scope: !300)
!392 = !DILocation(line: 66, column: 43, scope: !300)
!393 = !DILocation(line: 66, column: 38, scope: !300)
!394 = !DILocation(line: 66, column: 50, scope: !300)
!395 = !DILocation(line: 66, column: 55, scope: !300)
!396 = !DILocation(line: 66, column: 48, scope: !300)
!397 = !DILocation(line: 66, column: 25, scope: !300, atomGroup: 14, atomRank: 2)
!398 = !DILocation(line: 66, column: 14, scope: !300, atomGroup: 14, atomRank: 1)
!399 = !DILocation(line: 67, column: 13, scope: !300)
!400 = !DILocation(line: 67, column: 16, scope: !300)
!401 = !DILocation(line: 67, column: 23, scope: !300)
!402 = !DILocation(line: 67, column: 27, scope: !300)
!403 = !DILocation(line: 67, column: 21, scope: !300)
!404 = !DILocation(line: 67, column: 35, scope: !300)
!405 = !DILocation(line: 67, column: 33, scope: !300)
!406 = !DILocation(line: 67, column: 9, scope: !300)
!407 = !DILocation(line: 67, column: 9, scope: !300, atomGroup: 15, atomRank: 2)
!408 = !DILocation(line: 67, column: 9, scope: !300, atomGroup: 15, atomRank: 1)
!409 = !DILocation(line: 68, column: 5, scope: !301)
!410 = !DILocation(line: 68, column: 5, scope: !300, atomGroup: 17, atomRank: 1)
!411 = !DILocation(line: 61, column: 35, scope: !301)
!412 = !DILocation(line: 61, column: 35, scope: !301, atomGroup: 16, atomRank: 2)
!413 = !DILocation(line: 61, column: 35, scope: !301, atomGroup: 16, atomRank: 1)
!414 = !DILocation(line: 61, column: 5, scope: !301)
!415 = distinct !{!415, !416, !417, !225}
!416 = !DILocation(line: 61, column: 5, scope: !302)
!417 = !DILocation(line: 68, column: 5, scope: !302)
!418 = !DILocation(line: 69, column: 3, scope: !297)
!419 = !DILocation(line: 69, column: 3, scope: !296, atomGroup: 19, atomRank: 1)
!420 = !DILocation(line: 58, column: 29, scope: !297)
!421 = !DILocation(line: 58, column: 29, scope: !297, atomGroup: 18, atomRank: 2)
!422 = !DILocation(line: 58, column: 29, scope: !297, atomGroup: 18, atomRank: 1)
!423 = !DILocation(line: 58, column: 3, scope: !297)
!424 = distinct !{!424, !425, !426, !225}
!425 = !DILocation(line: 58, column: 3, scope: !298)
!426 = !DILocation(line: 69, column: 3, scope: !298)
!427 = !DILocation(line: 70, column: 10, scope: !286, atomGroup: 21, atomRank: 2)
!428 = !DILocation(line: 71, column: 1, scope: !286)
!429 = !DILocation(line: 70, column: 3, scope: !286, atomGroup: 21, atomRank: 1)
!430 = distinct !DISubprogram(name: "offset_momentum", scope: !3, file: !3, line: 73, type: !431, scopeLine: 74, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !433, keyInstructions: true)
!431 = !DISubroutineType(types: !432)
!432 = !{null, !38, !39}
!433 = !{!434, !435, !436, !437, !438, !439}
!434 = !DILocalVariable(name: "nbodies", arg: 1, scope: !430, file: !3, line: 73, type: !38)
!435 = !DILocalVariable(name: "bodies", arg: 2, scope: !430, file: !3, line: 73, type: !39)
!436 = !DILocalVariable(name: "px", scope: !430, file: !3, line: 75, type: !15)
!437 = !DILocalVariable(name: "py", scope: !430, file: !3, line: 75, type: !15)
!438 = !DILocalVariable(name: "pz", scope: !430, file: !3, line: 75, type: !15)
!439 = !DILocalVariable(name: "i", scope: !430, file: !3, line: 76, type: !38)
!440 = !DILocation(line: 73, column: 26, scope: !430)
!441 = !DILocation(line: 73, column: 51, scope: !430)
!442 = !DILocation(line: 75, column: 3, scope: !430)
!443 = !DILocation(line: 75, column: 10, scope: !430)
!444 = !DILocation(line: 75, column: 10, scope: !430, atomGroup: 1, atomRank: 1)
!445 = !DILocation(line: 75, column: 20, scope: !430)
!446 = !DILocation(line: 75, column: 20, scope: !430, atomGroup: 2, atomRank: 1)
!447 = !DILocation(line: 75, column: 30, scope: !430)
!448 = !DILocation(line: 75, column: 30, scope: !430, atomGroup: 3, atomRank: 1)
!449 = !DILocation(line: 76, column: 3, scope: !430)
!450 = !DILocation(line: 76, column: 7, scope: !430)
!451 = !DILocation(line: 77, column: 10, scope: !452, atomGroup: 4, atomRank: 1)
!452 = distinct !DILexicalBlock(scope: !430, file: !3, line: 77, column: 3)
!453 = !DILocation(line: 77, column: 8, scope: !452)
!454 = !DILocation(line: 77, column: 15, scope: !455)
!455 = distinct !DILexicalBlock(scope: !452, file: !3, line: 77, column: 3)
!456 = !DILocation(line: 77, column: 19, scope: !455)
!457 = !DILocation(line: 77, column: 17, scope: !455, atomGroup: 5, atomRank: 1)
!458 = !DILocation(line: 77, column: 3, scope: !452, atomGroup: 6, atomRank: 1)
!459 = !DILocation(line: 78, column: 11, scope: !460)
!460 = distinct !DILexicalBlock(scope: !455, file: !3, line: 77, column: 33)
!461 = !DILocation(line: 78, column: 18, scope: !460)
!462 = !DILocation(line: 78, column: 21, scope: !460)
!463 = !DILocation(line: 78, column: 26, scope: !460)
!464 = !DILocation(line: 78, column: 33, scope: !460)
!465 = !DILocation(line: 78, column: 36, scope: !460)
!466 = !DILocation(line: 78, column: 8, scope: !460)
!467 = !DILocation(line: 78, column: 8, scope: !460, atomGroup: 7, atomRank: 2)
!468 = !DILocation(line: 78, column: 8, scope: !460, atomGroup: 7, atomRank: 1)
!469 = !DILocation(line: 79, column: 11, scope: !460)
!470 = !DILocation(line: 79, column: 18, scope: !460)
!471 = !DILocation(line: 79, column: 21, scope: !460)
!472 = !DILocation(line: 79, column: 26, scope: !460)
!473 = !DILocation(line: 79, column: 33, scope: !460)
!474 = !DILocation(line: 79, column: 36, scope: !460)
!475 = !DILocation(line: 79, column: 8, scope: !460)
!476 = !DILocation(line: 79, column: 8, scope: !460, atomGroup: 8, atomRank: 2)
!477 = !DILocation(line: 79, column: 8, scope: !460, atomGroup: 8, atomRank: 1)
!478 = !DILocation(line: 80, column: 11, scope: !460)
!479 = !DILocation(line: 80, column: 18, scope: !460)
!480 = !DILocation(line: 80, column: 21, scope: !460)
!481 = !DILocation(line: 80, column: 26, scope: !460)
!482 = !DILocation(line: 80, column: 33, scope: !460)
!483 = !DILocation(line: 80, column: 36, scope: !460)
!484 = !DILocation(line: 80, column: 8, scope: !460)
!485 = !DILocation(line: 80, column: 8, scope: !460, atomGroup: 9, atomRank: 2)
!486 = !DILocation(line: 80, column: 8, scope: !460, atomGroup: 9, atomRank: 1)
!487 = !DILocation(line: 81, column: 3, scope: !460, atomGroup: 11, atomRank: 1)
!488 = !DILocation(line: 77, column: 29, scope: !455)
!489 = !DILocation(line: 77, column: 29, scope: !455, atomGroup: 10, atomRank: 2)
!490 = !DILocation(line: 77, column: 29, scope: !455, atomGroup: 10, atomRank: 1)
!491 = !DILocation(line: 77, column: 3, scope: !455)
!492 = distinct !{!492, !493, !494, !225}
!493 = !DILocation(line: 77, column: 3, scope: !452)
!494 = !DILocation(line: 81, column: 3, scope: !452)
!495 = !DILocation(line: 82, column: 20, scope: !430)
!496 = !DILocation(line: 82, column: 18, scope: !430)
!497 = !DILocation(line: 82, column: 23, scope: !430, atomGroup: 12, atomRank: 2)
!498 = !DILocation(line: 82, column: 3, scope: !430)
!499 = !DILocation(line: 82, column: 13, scope: !430)
!500 = !DILocation(line: 82, column: 16, scope: !430, atomGroup: 12, atomRank: 1)
!501 = !DILocation(line: 83, column: 20, scope: !430)
!502 = !DILocation(line: 83, column: 18, scope: !430)
!503 = !DILocation(line: 83, column: 23, scope: !430, atomGroup: 13, atomRank: 2)
!504 = !DILocation(line: 83, column: 3, scope: !430)
!505 = !DILocation(line: 83, column: 13, scope: !430)
!506 = !DILocation(line: 83, column: 16, scope: !430, atomGroup: 13, atomRank: 1)
!507 = !DILocation(line: 84, column: 20, scope: !430)
!508 = !DILocation(line: 84, column: 18, scope: !430)
!509 = !DILocation(line: 84, column: 23, scope: !430, atomGroup: 14, atomRank: 2)
!510 = !DILocation(line: 84, column: 3, scope: !430)
!511 = !DILocation(line: 84, column: 13, scope: !430)
!512 = !DILocation(line: 84, column: 16, scope: !430, atomGroup: 14, atomRank: 1)
!513 = !DILocation(line: 85, column: 1, scope: !430)
!514 = !DILocation(line: 85, column: 1, scope: !430, atomGroup: 15, atomRank: 1)
!515 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 130, type: !516, scopeLine: 131, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !520, keyInstructions: true)
!516 = !DISubroutineType(types: !517)
!517 = !{!38, !38, !518}
!518 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !519, size: 64)
!519 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!520 = !{!521, !522, !523, !524}
!521 = !DILocalVariable(name: "argc", arg: 1, scope: !515, file: !3, line: 130, type: !38)
!522 = !DILocalVariable(name: "argv", arg: 2, scope: !515, file: !3, line: 130, type: !518)
!523 = !DILocalVariable(name: "n", scope: !515, file: !3, line: 132, type: !38)
!524 = !DILocalVariable(name: "i", scope: !515, file: !3, line: 133, type: !38)
!525 = !DILocation(line: 130, column: 14, scope: !515)
!526 = !{!527, !527, i64 0}
!527 = !{!"p2 omnipotent char", !528, i64 0}
!528 = !{!"any p2 pointer", !67, i64 0}
!529 = !DILocation(line: 130, column: 28, scope: !515)
!530 = !DILocation(line: 132, column: 3, scope: !515)
!531 = !DILocation(line: 132, column: 7, scope: !515)
!532 = !DILocation(line: 132, column: 7, scope: !515, atomGroup: 1, atomRank: 1)
!533 = !DILocation(line: 133, column: 3, scope: !515)
!534 = !DILocation(line: 133, column: 7, scope: !515)
!535 = !DILocation(line: 135, column: 3, scope: !515)
!536 = !DILocation(line: 136, column: 21, scope: !515)
!537 = !DILocation(line: 136, column: 3, scope: !515)
!538 = !DILocation(line: 137, column: 10, scope: !539, atomGroup: 2, atomRank: 1)
!539 = distinct !DILexicalBlock(scope: !515, file: !3, line: 137, column: 3)
!540 = !DILocation(line: 137, column: 8, scope: !539)
!541 = !DILocation(line: 137, column: 15, scope: !542)
!542 = distinct !DILexicalBlock(scope: !539, file: !3, line: 137, column: 3)
!543 = !DILocation(line: 137, column: 20, scope: !542)
!544 = !DILocation(line: 137, column: 17, scope: !542, atomGroup: 3, atomRank: 1)
!545 = !DILocation(line: 137, column: 3, scope: !539, atomGroup: 4, atomRank: 1)
!546 = !DILocation(line: 138, column: 5, scope: !542)
!547 = !DILocation(line: 138, column: 5, scope: !542, atomGroup: 6, atomRank: 1)
!548 = !DILocation(line: 137, column: 24, scope: !542)
!549 = !DILocation(line: 137, column: 24, scope: !542, atomGroup: 5, atomRank: 2)
!550 = !DILocation(line: 137, column: 24, scope: !542, atomGroup: 5, atomRank: 1)
!551 = !DILocation(line: 137, column: 3, scope: !542)
!552 = distinct !{!552, !553, !554, !225}
!553 = !DILocation(line: 137, column: 3, scope: !539)
!554 = !DILocation(line: 138, column: 34, scope: !539)
!555 = !DILocation(line: 139, column: 21, scope: !515)
!556 = !DILocation(line: 139, column: 3, scope: !515)
!557 = !DILocation(line: 141, column: 1, scope: !515)
!558 = !DILocation(line: 140, column: 3, scope: !515, atomGroup: 8, atomRank: 1)
!559 = !DISubprogram(name: "printf", scope: !560, file: !560, line: 370, type: !561, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!560 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!561 = !DISubroutineType(types: !562)
!562 = !{!38, !563, null}
!563 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !564)
!564 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !565, size: 64)
!565 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
