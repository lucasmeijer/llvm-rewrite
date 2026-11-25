; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/partialsums.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local <2 x double> @make_vec(double noundef %0, double noundef %1) #0 !dbg !55 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca <2 x double>, align 16
  %6 = alloca ptr, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !63, !DIExpression(), !64)
  store double %1, ptr %4, align 8
    #dbg_declare(ptr %4, !65, !DIExpression(), !66)
    #dbg_declare(ptr %5, !67, !DIExpression(), !68)
    #dbg_declare(ptr %6, !69, !DIExpression(), !70)
  store ptr %5, ptr %6, align 8, !dbg !71
  %7 = load double, ptr %3, align 8, !dbg !72
  %8 = load ptr, ptr %6, align 8, !dbg !73
  store double %7, ptr %8, align 8, !dbg !74
  %9 = load double, ptr %4, align 8, !dbg !75
  %10 = load ptr, ptr %6, align 8, !dbg !76
  %11 = getelementptr inbounds double, ptr %10, i64 1, !dbg !77
  store double %9, ptr %11, align 8, !dbg !78
  %12 = load <2 x double>, ptr %5, align 16, !dbg !79
  ret <2 x double> %12, !dbg !80
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @sum_vec(<2 x double> noundef %0) #0 !dbg !81 {
  %2 = alloca <2 x double>, align 16
  %3 = alloca ptr, align 8
  store <2 x double> %0, ptr %2, align 16
    #dbg_declare(ptr %2, !84, !DIExpression(), !85)
    #dbg_declare(ptr %3, !86, !DIExpression(), !87)
  store ptr %2, ptr %3, align 8, !dbg !87
  %4 = load ptr, ptr %3, align 8, !dbg !88
  %5 = load double, ptr %4, align 8, !dbg !89
  %6 = load ptr, ptr %3, align 8, !dbg !90
  %7 = getelementptr inbounds double, ptr %6, i64 1, !dbg !91
  %8 = load double, ptr %7, align 8, !dbg !91
  %9 = fadd double %5, %8, !dbg !92
  ret double %9, !dbg !93
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !94 {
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
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !100, !DIExpression(), !101)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !102, !DIExpression(), !103)
    #dbg_declare(ptr %6, !104, !DIExpression(), !105)
  store double 0.000000e+00, ptr %6, align 8, !dbg !105
    #dbg_declare(ptr %7, !106, !DIExpression(), !107)
  store double 0.000000e+00, ptr %7, align 8, !dbg !107
    #dbg_declare(ptr %8, !108, !DIExpression(), !109)
  store double 0.000000e+00, ptr %8, align 8, !dbg !109
    #dbg_declare(ptr %9, !110, !DIExpression(), !111)
  store double 0.000000e+00, ptr %9, align 8, !dbg !111
    #dbg_declare(ptr %10, !112, !DIExpression(), !113)
    #dbg_declare(ptr %11, !114, !DIExpression(), !115)
    #dbg_declare(ptr %12, !116, !DIExpression(), !117)
    #dbg_declare(ptr %13, !118, !DIExpression(), !119)
    #dbg_declare(ptr %14, !120, !DIExpression(), !121)
    #dbg_declare(ptr %15, !122, !DIExpression(), !123)
    #dbg_declare(ptr %16, !124, !DIExpression(), !125)
    #dbg_declare(ptr %17, !126, !DIExpression(), !127)
    #dbg_declare(ptr %18, !128, !DIExpression(), !129)
    #dbg_declare(ptr %19, !130, !DIExpression(), !131)
    #dbg_declare(ptr %20, !132, !DIExpression(), !133)
    #dbg_declare(ptr %21, !134, !DIExpression(), !135)
    #dbg_declare(ptr %22, !136, !DIExpression(), !137)
    #dbg_declare(ptr %23, !138, !DIExpression(), !139)
    #dbg_declare(ptr %24, !140, !DIExpression(), !141)
    #dbg_declare(ptr %25, !142, !DIExpression(), !143)
    #dbg_declare(ptr %26, !144, !DIExpression(), !145)
  store i32 2500000, ptr %26, align 4, !dbg !146
  %27 = call <2 x double> @make_vec(double noundef 0.000000e+00, double noundef 0.000000e+00), !dbg !147
  store <2 x double> %27, ptr %15, align 16, !dbg !148
  %28 = call <2 x double> @make_vec(double noundef 1.000000e+00, double noundef 1.000000e+00), !dbg !149
  store <2 x double> %28, ptr %16, align 16, !dbg !150
  %29 = call <2 x double> @make_vec(double noundef 2.000000e+00, double noundef 2.000000e+00), !dbg !151
  store <2 x double> %29, ptr %17, align 16, !dbg !152
  %30 = call <2 x double> @make_vec(double noundef -1.000000e+00, double noundef -1.000000e+00), !dbg !153
  store <2 x double> %30, ptr %19, align 16, !dbg !154
  %31 = call <2 x double> @make_vec(double noundef 1.000000e+00, double noundef 2.000000e+00), !dbg !155
  store <2 x double> %31, ptr %18, align 16, !dbg !156
  %32 = call <2 x double> @make_vec(double noundef 1.000000e+00, double noundef -1.000000e+00), !dbg !157
  store <2 x double> %32, ptr %21, align 16, !dbg !158
  %33 = load <2 x double>, ptr %15, align 16, !dbg !159
  store <2 x double> %33, ptr %14, align 16, !dbg !160
  store <2 x double> %33, ptr %13, align 16, !dbg !161
  store <2 x double> %33, ptr %12, align 16, !dbg !162
  store <2 x double> %33, ptr %11, align 16, !dbg !163
  store <2 x double> %33, ptr %10, align 16, !dbg !164
  store double 1.000000e+00, ptr %22, align 8, !dbg !165
  br label %34, !dbg !167

34:                                               ; preds = %75, %2
  %35 = load double, ptr %22, align 8, !dbg !168
  %36 = load i32, ptr %26, align 4, !dbg !170
  %37 = sitofp i32 %36 to double, !dbg !170
  %38 = fcmp ole double %35, %37, !dbg !171
  br i1 %38, label %39, label %78, !dbg !172

39:                                               ; preds = %34
  %40 = load double, ptr %22, align 8, !dbg !173
  %41 = fsub double %40, 1.000000e+00, !dbg !175
  %42 = call double @pow(double noundef f0x3FE5555555555555, double noundef %41) #4, !dbg !176
  %43 = load double, ptr %6, align 8, !dbg !177
  %44 = fadd double %43, %42, !dbg !177
  store double %44, ptr %6, align 8, !dbg !177
  %45 = load double, ptr %22, align 8, !dbg !178
  %46 = call double @sqrt(double noundef %45) #4, !dbg !179
  %47 = fdiv double 1.000000e+00, %46, !dbg !180
  %48 = load double, ptr %7, align 8, !dbg !181
  %49 = fadd double %48, %47, !dbg !181
  store double %49, ptr %7, align 8, !dbg !181
  %50 = load double, ptr %22, align 8, !dbg !182
  %51 = load double, ptr %22, align 8, !dbg !183
  %52 = fmul double %50, %51, !dbg !184
  %53 = load double, ptr %22, align 8, !dbg !185
  %54 = fmul double %52, %53, !dbg !186
  store double %54, ptr %23, align 8, !dbg !187
  %55 = load double, ptr %22, align 8, !dbg !188
  %56 = call double @sin(double noundef %55) #4, !dbg !189
  store double %56, ptr %24, align 8, !dbg !190
  %57 = load double, ptr %22, align 8, !dbg !191
  %58 = call double @cos(double noundef %57) #4, !dbg !192
  store double %58, ptr %25, align 8, !dbg !193
  %59 = load double, ptr %23, align 8, !dbg !194
  %60 = load double, ptr %24, align 8, !dbg !195
  %61 = fmul double %59, %60, !dbg !196
  %62 = load double, ptr %24, align 8, !dbg !197
  %63 = fmul double %61, %62, !dbg !198
  %64 = fdiv double 1.000000e+00, %63, !dbg !199
  %65 = load double, ptr %8, align 8, !dbg !200
  %66 = fadd double %65, %64, !dbg !200
  store double %66, ptr %8, align 8, !dbg !200
  %67 = load double, ptr %23, align 8, !dbg !201
  %68 = load double, ptr %25, align 8, !dbg !202
  %69 = fmul double %67, %68, !dbg !203
  %70 = load double, ptr %25, align 8, !dbg !204
  %71 = fmul double %69, %70, !dbg !205
  %72 = fdiv double 1.000000e+00, %71, !dbg !206
  %73 = load double, ptr %9, align 8, !dbg !207
  %74 = fadd double %73, %72, !dbg !207
  store double %74, ptr %9, align 8, !dbg !207
  br label %75, !dbg !208

75:                                               ; preds = %39
  %76 = load double, ptr %22, align 8, !dbg !209
  %77 = fadd double %76, 1.000000e+00, !dbg !209
  store double %77, ptr %22, align 8, !dbg !209
  br label %34, !dbg !210, !llvm.loop !211

78:                                               ; preds = %34
  %79 = load <2 x double>, ptr %18, align 16, !dbg !214
  store <2 x double> %79, ptr %20, align 16, !dbg !216
  br label %80, !dbg !217

80:                                               ; preds = %121, %78
  %81 = load double, ptr %20, align 16, !dbg !218
  %82 = load i32, ptr %26, align 4, !dbg !220
  %83 = sitofp i32 %82 to double, !dbg !220
  %84 = fcmp ole double %81, %83, !dbg !221
  br i1 %84, label %85, label %125, !dbg !222

85:                                               ; preds = %80
  %86 = load <2 x double>, ptr %16, align 16, !dbg !223
  %87 = load <2 x double>, ptr %20, align 16, !dbg !225
  %88 = load <2 x double>, ptr %20, align 16, !dbg !226
  %89 = load <2 x double>, ptr %16, align 16, !dbg !227
  %90 = fadd <2 x double> %88, %89, !dbg !228
  %91 = fmul <2 x double> %87, %90, !dbg !229
  %92 = fdiv <2 x double> %86, %91, !dbg !230
  %93 = load <2 x double>, ptr %12, align 16, !dbg !231
  %94 = fadd <2 x double> %93, %92, !dbg !231
  store <2 x double> %94, ptr %12, align 16, !dbg !231
  %95 = load <2 x double>, ptr %16, align 16, !dbg !232
  %96 = load <2 x double>, ptr %20, align 16, !dbg !233
  %97 = fdiv <2 x double> %95, %96, !dbg !234
  %98 = load <2 x double>, ptr %10, align 16, !dbg !235
  %99 = fadd <2 x double> %98, %97, !dbg !235
  store <2 x double> %99, ptr %10, align 16, !dbg !235
  %100 = load <2 x double>, ptr %16, align 16, !dbg !236
  %101 = load <2 x double>, ptr %20, align 16, !dbg !237
  %102 = load <2 x double>, ptr %20, align 16, !dbg !238
  %103 = fmul <2 x double> %101, %102, !dbg !239
  %104 = fdiv <2 x double> %100, %103, !dbg !240
  %105 = load <2 x double>, ptr %11, align 16, !dbg !241
  %106 = fadd <2 x double> %105, %104, !dbg !241
  store <2 x double> %106, ptr %11, align 16, !dbg !241
  %107 = load <2 x double>, ptr %21, align 16, !dbg !242
  %108 = load <2 x double>, ptr %20, align 16, !dbg !243
  %109 = fdiv <2 x double> %107, %108, !dbg !244
  %110 = load <2 x double>, ptr %13, align 16, !dbg !245
  %111 = fadd <2 x double> %110, %109, !dbg !245
  store <2 x double> %111, ptr %13, align 16, !dbg !245
  %112 = load <2 x double>, ptr %21, align 16, !dbg !246
  %113 = load <2 x double>, ptr %17, align 16, !dbg !247
  %114 = load <2 x double>, ptr %20, align 16, !dbg !248
  %115 = load <2 x double>, ptr %16, align 16, !dbg !249
  %116 = fneg <2 x double> %115, !dbg !250
  %117 = call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %113, <2 x double> %114, <2 x double> %116), !dbg !250
  %118 = fdiv <2 x double> %112, %117, !dbg !251
  %119 = load <2 x double>, ptr %14, align 16, !dbg !252
  %120 = fadd <2 x double> %119, %118, !dbg !252
  store <2 x double> %120, ptr %14, align 16, !dbg !252
  br label %121, !dbg !253

121:                                              ; preds = %85
  %122 = load <2 x double>, ptr %17, align 16, !dbg !254
  %123 = load <2 x double>, ptr %20, align 16, !dbg !255
  %124 = fadd <2 x double> %123, %122, !dbg !255
  store <2 x double> %124, ptr %20, align 16, !dbg !255
  br label %80, !dbg !256, !llvm.loop !257

125:                                              ; preds = %80
  %126 = load double, ptr %6, align 8, !dbg !259
  %127 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %126, ptr noundef @.str.1), !dbg !260
  %128 = load double, ptr %7, align 8, !dbg !261
  %129 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %128, ptr noundef @.str.2), !dbg !262
  %130 = load <2 x double>, ptr %12, align 16, !dbg !263
  %131 = call double @sum_vec(<2 x double> noundef %130), !dbg !264
  %132 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %131, ptr noundef @.str.3), !dbg !265
  %133 = load double, ptr %8, align 8, !dbg !266
  %134 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %133, ptr noundef @.str.4), !dbg !267
  %135 = load double, ptr %9, align 8, !dbg !268
  %136 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %135, ptr noundef @.str.5), !dbg !269
  %137 = load <2 x double>, ptr %10, align 16, !dbg !270
  %138 = call double @sum_vec(<2 x double> noundef %137), !dbg !271
  %139 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %138, ptr noundef @.str.6), !dbg !272
  %140 = load <2 x double>, ptr %11, align 16, !dbg !273
  %141 = call double @sum_vec(<2 x double> noundef %140), !dbg !274
  %142 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %141, ptr noundef @.str.7), !dbg !275
  %143 = load <2 x double>, ptr %13, align 16, !dbg !276
  %144 = call double @sum_vec(<2 x double> noundef %143), !dbg !277
  %145 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %144, ptr noundef @.str.8), !dbg !278
  %146 = load <2 x double>, ptr %14, align 16, !dbg !279
  %147 = call double @sum_vec(<2 x double> noundef %146), !dbg !280
  %148 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %147, ptr noundef @.str.9), !dbg !281
  ret i32 0, !dbg !282
}

; Function Attrs: nounwind
declare double @pow(double noundef, double noundef) #1

; Function Attrs: nounwind
declare double @sqrt(double noundef) #1

; Function Attrs: nounwind
declare double @sin(double noundef) #1

; Function Attrs: nounwind
declare double @cos(double noundef) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #2

declare i32 @printf(ptr noundef, ...) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="128" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!43}
!llvm.module.flags = !{!48, !49, !50, !51, !52, !53}
!llvm.ident = !{!54}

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
!43 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !44, globals: !47, splitDebugInlining: false, nameTableKind: None)
!44 = !{!45}
!45 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !46, size: 64)
!46 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!47 = !{!0, !7, !12, !17, !19, !24, !29, !31, !36, !41}
!48 = !{i32 7, !"Dwarf Version", i32 5}
!49 = !{i32 2, !"Debug Info Version", i32 3}
!50 = !{i32 8, !"PIC Level", i32 2}
!51 = !{i32 7, !"PIE Level", i32 2}
!52 = !{i32 7, !"uwtable", i32 2}
!53 = !{i32 7, !"frame-pointer", i32 2}
!54 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!55 = distinct !DISubprogram(name: "make_vec", scope: !2, file: !2, line: 12, type: !56, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !43, retainedNodes: !62)
!56 = !DISubroutineType(types: !57)
!57 = !{!58, !46, !46}
!58 = !DIDerivedType(tag: DW_TAG_typedef, name: "v2df", file: !2, line: 10, baseType: !59)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !46, size: 128, flags: DIFlagVector, elements: !60)
!60 = !{!61}
!61 = !DISubrange(count: 2)
!62 = !{}
!63 = !DILocalVariable(name: "a", arg: 1, scope: !55, file: !2, line: 12, type: !46)
!64 = !DILocation(line: 12, column: 22, scope: !55)
!65 = !DILocalVariable(name: "b", arg: 2, scope: !55, file: !2, line: 12, type: !46)
!66 = !DILocation(line: 12, column: 32, scope: !55)
!67 = !DILocalVariable(name: "v", scope: !55, file: !2, line: 14, type: !58)
!68 = !DILocation(line: 14, column: 10, scope: !55)
!69 = !DILocalVariable(name: "tmp", scope: !55, file: !2, line: 15, type: !45)
!70 = !DILocation(line: 15, column: 13, scope: !55)
!71 = !DILocation(line: 16, column: 9, scope: !55)
!72 = !DILocation(line: 16, column: 34, scope: !55)
!73 = !DILocation(line: 16, column: 27, scope: !55)
!74 = !DILocation(line: 16, column: 32, scope: !55)
!75 = !DILocation(line: 16, column: 48, scope: !55)
!76 = !DILocation(line: 16, column: 39, scope: !55)
!77 = !DILocation(line: 16, column: 37, scope: !55)
!78 = !DILocation(line: 16, column: 46, scope: !55)
!79 = !DILocation(line: 17, column: 12, scope: !55)
!80 = !DILocation(line: 17, column: 5, scope: !55)
!81 = distinct !DISubprogram(name: "sum_vec", scope: !2, file: !2, line: 20, type: !82, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !43, retainedNodes: !62)
!82 = !DISubroutineType(types: !83)
!83 = !{!46, !58}
!84 = !DILocalVariable(name: "x", arg: 1, scope: !81, file: !2, line: 20, type: !58)
!85 = !DILocation(line: 20, column: 21, scope: !81)
!86 = !DILocalVariable(name: "tmp", scope: !81, file: !2, line: 22, type: !45)
!87 = !DILocation(line: 22, column: 13, scope: !81)
!88 = !DILocation(line: 23, column: 14, scope: !81)
!89 = !DILocation(line: 23, column: 12, scope: !81)
!90 = !DILocation(line: 23, column: 23, scope: !81)
!91 = !DILocation(line: 23, column: 21, scope: !81)
!92 = !DILocation(line: 23, column: 19, scope: !81)
!93 = !DILocation(line: 23, column: 5, scope: !81)
!94 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 26, type: !95, scopeLine: 27, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !43, retainedNodes: !62)
!95 = !DISubroutineType(types: !96)
!96 = !{!97, !97, !98}
!97 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!98 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !99, size: 64)
!99 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!100 = !DILocalVariable(name: "argc", arg: 1, scope: !94, file: !2, line: 26, type: !97)
!101 = !DILocation(line: 26, column: 14, scope: !94)
!102 = !DILocalVariable(name: "argv", arg: 2, scope: !94, file: !2, line: 26, type: !98)
!103 = !DILocation(line: 26, column: 26, scope: !94)
!104 = !DILocalVariable(name: "twoThrd", scope: !94, file: !2, line: 28, type: !46)
!105 = !DILocation(line: 28, column: 13, scope: !94)
!106 = !DILocalVariable(name: "sqrts", scope: !94, file: !2, line: 28, type: !46)
!107 = !DILocation(line: 28, column: 26, scope: !94)
!108 = !DILocalVariable(name: "Flint", scope: !94, file: !2, line: 28, type: !46)
!109 = !DILocation(line: 28, column: 37, scope: !94)
!110 = !DILocalVariable(name: "Cookson", scope: !94, file: !2, line: 28, type: !46)
!111 = !DILocation(line: 28, column: 48, scope: !94)
!112 = !DILocalVariable(name: "Harmonic", scope: !94, file: !2, line: 29, type: !58)
!113 = !DILocation(line: 29, column: 13, scope: !94)
!114 = !DILocalVariable(name: "zeta", scope: !94, file: !2, line: 29, type: !58)
!115 = !DILocation(line: 29, column: 23, scope: !94)
!116 = !DILocalVariable(name: "poly", scope: !94, file: !2, line: 29, type: !58)
!117 = !DILocation(line: 29, column: 29, scope: !94)
!118 = !DILocalVariable(name: "alt", scope: !94, file: !2, line: 29, type: !58)
!119 = !DILocation(line: 29, column: 35, scope: !94)
!120 = !DILocalVariable(name: "Gregory", scope: !94, file: !2, line: 29, type: !58)
!121 = !DILocation(line: 29, column: 40, scope: !94)
!122 = !DILocalVariable(name: "zero", scope: !94, file: !2, line: 30, type: !58)
!123 = !DILocation(line: 30, column: 13, scope: !94)
!124 = !DILocalVariable(name: "one", scope: !94, file: !2, line: 30, type: !58)
!125 = !DILocation(line: 30, column: 19, scope: !94)
!126 = !DILocalVariable(name: "two", scope: !94, file: !2, line: 30, type: !58)
!127 = !DILocation(line: 30, column: 24, scope: !94)
!128 = !DILocalVariable(name: "init", scope: !94, file: !2, line: 30, type: !58)
!129 = !DILocation(line: 30, column: 29, scope: !94)
!130 = !DILocalVariable(name: "m_one", scope: !94, file: !2, line: 30, type: !58)
!131 = !DILocation(line: 30, column: 35, scope: !94)
!132 = !DILocalVariable(name: "kv", scope: !94, file: !2, line: 30, type: !58)
!133 = !DILocation(line: 30, column: 42, scope: !94)
!134 = !DILocalVariable(name: "av", scope: !94, file: !2, line: 30, type: !58)
!135 = !DILocation(line: 30, column: 46, scope: !94)
!136 = !DILocalVariable(name: "k", scope: !94, file: !2, line: 32, type: !46)
!137 = !DILocation(line: 32, column: 13, scope: !94)
!138 = !DILocalVariable(name: "k3", scope: !94, file: !2, line: 32, type: !46)
!139 = !DILocation(line: 32, column: 16, scope: !94)
!140 = !DILocalVariable(name: "s", scope: !94, file: !2, line: 32, type: !46)
!141 = !DILocation(line: 32, column: 20, scope: !94)
!142 = !DILocalVariable(name: "c", scope: !94, file: !2, line: 32, type: !46)
!143 = !DILocation(line: 32, column: 23, scope: !94)
!144 = !DILocalVariable(name: "n", scope: !94, file: !2, line: 33, type: !97)
!145 = !DILocation(line: 33, column: 9, scope: !94)
!146 = !DILocation(line: 33, column: 15, scope: !94)
!147 = !DILocation(line: 35, column: 13, scope: !94)
!148 = !DILocation(line: 35, column: 11, scope: !94)
!149 = !DILocation(line: 35, column: 44, scope: !94)
!150 = !DILocation(line: 35, column: 42, scope: !94)
!151 = !DILocation(line: 36, column: 13, scope: !94)
!152 = !DILocation(line: 36, column: 11, scope: !94)
!153 = !DILocation(line: 36, column: 44, scope: !94)
!154 = !DILocation(line: 36, column: 42, scope: !94)
!155 = !DILocation(line: 37, column: 13, scope: !94)
!156 = !DILocation(line: 37, column: 11, scope: !94)
!157 = !DILocation(line: 37, column: 44, scope: !94)
!158 = !DILocation(line: 37, column: 42, scope: !94)
!159 = !DILocation(line: 39, column: 46, scope: !94)
!160 = !DILocation(line: 39, column: 44, scope: !94)
!161 = !DILocation(line: 39, column: 34, scope: !94)
!162 = !DILocation(line: 39, column: 28, scope: !94)
!163 = !DILocation(line: 39, column: 21, scope: !94)
!164 = !DILocation(line: 39, column: 14, scope: !94)
!165 = !DILocation(line: 41, column: 11, scope: !166)
!166 = distinct !DILexicalBlock(scope: !94, file: !2, line: 41, column: 5)
!167 = !DILocation(line: 41, column: 10, scope: !166)
!168 = !DILocation(line: 41, column: 15, scope: !169)
!169 = distinct !DILexicalBlock(scope: !166, file: !2, line: 41, column: 5)
!170 = !DILocation(line: 41, column: 18, scope: !169)
!171 = !DILocation(line: 41, column: 16, scope: !169)
!172 = !DILocation(line: 41, column: 5, scope: !166)
!173 = !DILocation(line: 43, column: 33, scope: !174)
!174 = distinct !DILexicalBlock(scope: !169, file: !2, line: 42, column: 5)
!175 = !DILocation(line: 43, column: 34, scope: !174)
!176 = !DILocation(line: 43, column: 20, scope: !174)
!177 = !DILocation(line: 43, column: 17, scope: !174)
!178 = !DILocation(line: 44, column: 29, scope: !174)
!179 = !DILocation(line: 44, column: 24, scope: !174)
!180 = !DILocation(line: 44, column: 23, scope: !174)
!181 = !DILocation(line: 44, column: 17, scope: !174)
!182 = !DILocation(line: 45, column: 20, scope: !174)
!183 = !DILocation(line: 45, column: 22, scope: !174)
!184 = !DILocation(line: 45, column: 21, scope: !174)
!185 = !DILocation(line: 45, column: 24, scope: !174)
!186 = !DILocation(line: 45, column: 23, scope: !174)
!187 = !DILocation(line: 45, column: 18, scope: !174)
!188 = !DILocation(line: 46, column: 24, scope: !174)
!189 = !DILocation(line: 46, column: 20, scope: !174)
!190 = !DILocation(line: 46, column: 18, scope: !174)
!191 = !DILocation(line: 46, column: 36, scope: !174)
!192 = !DILocation(line: 46, column: 32, scope: !174)
!193 = !DILocation(line: 46, column: 30, scope: !174)
!194 = !DILocation(line: 47, column: 25, scope: !174)
!195 = !DILocation(line: 47, column: 30, scope: !174)
!196 = !DILocation(line: 47, column: 28, scope: !174)
!197 = !DILocation(line: 47, column: 32, scope: !174)
!198 = !DILocation(line: 47, column: 31, scope: !174)
!199 = !DILocation(line: 47, column: 23, scope: !174)
!200 = !DILocation(line: 47, column: 17, scope: !174)
!201 = !DILocation(line: 48, column: 25, scope: !174)
!202 = !DILocation(line: 48, column: 30, scope: !174)
!203 = !DILocation(line: 48, column: 28, scope: !174)
!204 = !DILocation(line: 48, column: 32, scope: !174)
!205 = !DILocation(line: 48, column: 31, scope: !174)
!206 = !DILocation(line: 48, column: 23, scope: !174)
!207 = !DILocation(line: 48, column: 17, scope: !174)
!208 = !DILocation(line: 49, column: 5, scope: !174)
!209 = !DILocation(line: 41, column: 22, scope: !169)
!210 = !DILocation(line: 41, column: 5, scope: !169)
!211 = distinct !{!211, !172, !212, !213}
!212 = !DILocation(line: 49, column: 5, scope: !166)
!213 = !{!"llvm.loop.mustprogress"}
!214 = !DILocation(line: 51, column: 13, scope: !215)
!215 = distinct !DILexicalBlock(scope: !94, file: !2, line: 51, column: 5)
!216 = !DILocation(line: 51, column: 12, scope: !215)
!217 = !DILocation(line: 51, column: 10, scope: !215)
!218 = !DILocation(line: 51, column: 19, scope: !219)
!219 = distinct !DILexicalBlock(scope: !215, file: !2, line: 51, column: 5)
!220 = !DILocation(line: 51, column: 37, scope: !219)
!221 = !DILocation(line: 51, column: 35, scope: !219)
!222 = !DILocation(line: 51, column: 5, scope: !215)
!223 = !DILocation(line: 53, column: 20, scope: !224)
!224 = distinct !DILexicalBlock(scope: !219, file: !2, line: 52, column: 5)
!225 = !DILocation(line: 53, column: 26, scope: !224)
!226 = !DILocation(line: 53, column: 30, scope: !224)
!227 = !DILocation(line: 53, column: 33, scope: !224)
!228 = !DILocation(line: 53, column: 32, scope: !224)
!229 = !DILocation(line: 53, column: 28, scope: !224)
!230 = !DILocation(line: 53, column: 24, scope: !224)
!231 = !DILocation(line: 53, column: 17, scope: !224)
!232 = !DILocation(line: 54, column: 20, scope: !224)
!233 = !DILocation(line: 54, column: 26, scope: !224)
!234 = !DILocation(line: 54, column: 24, scope: !224)
!235 = !DILocation(line: 54, column: 17, scope: !224)
!236 = !DILocation(line: 55, column: 20, scope: !224)
!237 = !DILocation(line: 55, column: 26, scope: !224)
!238 = !DILocation(line: 55, column: 29, scope: !224)
!239 = !DILocation(line: 55, column: 28, scope: !224)
!240 = !DILocation(line: 55, column: 24, scope: !224)
!241 = !DILocation(line: 55, column: 17, scope: !224)
!242 = !DILocation(line: 56, column: 21, scope: !224)
!243 = !DILocation(line: 56, column: 26, scope: !224)
!244 = !DILocation(line: 56, column: 24, scope: !224)
!245 = !DILocation(line: 56, column: 17, scope: !224)
!246 = !DILocation(line: 57, column: 21, scope: !224)
!247 = !DILocation(line: 57, column: 26, scope: !224)
!248 = !DILocation(line: 57, column: 30, scope: !224)
!249 = !DILocation(line: 57, column: 35, scope: !224)
!250 = !DILocation(line: 57, column: 33, scope: !224)
!251 = !DILocation(line: 57, column: 24, scope: !224)
!252 = !DILocation(line: 57, column: 17, scope: !224)
!253 = !DILocation(line: 58, column: 5, scope: !224)
!254 = !DILocation(line: 51, column: 44, scope: !219)
!255 = !DILocation(line: 51, column: 42, scope: !219)
!256 = !DILocation(line: 51, column: 5, scope: !219)
!257 = distinct !{!257, !222, !258, !213}
!258 = !DILocation(line: 58, column: 5, scope: !215)
!259 = !DILocation(line: 61, column: 31, scope: !94)
!260 = !DILocation(line: 61, column: 5, scope: !94)
!261 = !DILocation(line: 61, column: 61, scope: !94)
!262 = !DILocation(line: 61, column: 41, scope: !94)
!263 = !DILocation(line: 62, column: 33, scope: !94)
!264 = !DILocation(line: 62, column: 25, scope: !94)
!265 = !DILocation(line: 62, column: 5, scope: !94)
!266 = !DILocation(line: 62, column: 61, scope: !94)
!267 = !DILocation(line: 62, column: 41, scope: !94)
!268 = !DILocation(line: 63, column: 31, scope: !94)
!269 = !DILocation(line: 63, column: 5, scope: !94)
!270 = !DILocation(line: 63, column: 66, scope: !94)
!271 = !DILocation(line: 63, column: 58, scope: !94)
!272 = !DILocation(line: 63, column: 41, scope: !94)
!273 = !DILocation(line: 64, column: 33, scope: !94)
!274 = !DILocation(line: 64, column: 25, scope: !94)
!275 = !DILocation(line: 64, column: 5, scope: !94)
!276 = !DILocation(line: 64, column: 77, scope: !94)
!277 = !DILocation(line: 64, column: 69, scope: !94)
!278 = !DILocation(line: 64, column: 41, scope: !94)
!279 = !DILocation(line: 65, column: 30, scope: !94)
!280 = !DILocation(line: 65, column: 22, scope: !94)
!281 = !DILocation(line: 65, column: 5, scope: !94)
!282 = !DILocation(line: 67, column: 5, scope: !94)
