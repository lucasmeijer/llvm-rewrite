; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-3.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-3.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-3.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@A0 = dso_local global double 1.000000e+00, align 8, !dbg !0
@A1 = dso_local global double f0xBFC5555555559705, align 8, !dbg !7
@A2 = dso_local global double f0x3F811111113AE9A3, align 8, !dbg !9
@A3 = dso_local global double f0x3F2A01A03FB1CA71, align 8, !dbg !11
@A4 = dso_local global double f0x3EC71DF284AA3566, align 8, !dbg !13
@A5 = dso_local global double f0x3E5AEB5A8CF8A426, align 8, !dbg !15
@A6 = dso_local global double f0x3DE68DF75229C1A6, align 8, !dbg !17
@B0 = dso_local global double 1.000000e+00, align 8, !dbg !19
@B1 = dso_local global double f0xBFDFFFFFFFFF8156, align 8, !dbg !21
@B2 = dso_local global double f0x3FA5555555290224, align 8, !dbg !23
@B3 = dso_local global double f0xBF56C16BFFE76516, align 8, !dbg !25
@B4 = dso_local global double f0x3EFA019528242DB7, align 8, !dbg !27
@B5 = dso_local global double f0xBE927BB3D47DDB8E, align 8, !dbg !29
@B6 = dso_local global double f0x3E2157B275DF182A, align 8, !dbg !31
@C0 = dso_local global double 1.000000e+00, align 8, !dbg !33
@C1 = dso_local global double f0x3FEFFFFFFE37B3E2, align 8, !dbg !35
@C2 = dso_local global double f0x3FDFFFFFCC2BA4B8, align 8, !dbg !37
@C3 = dso_local global double f0x3FC555587C476915, align 8, !dbg !39
@C4 = dso_local global double f0x3FA5555B7E795548, align 8, !dbg !41
@C5 = dso_local global double f0x3F810D9A4AD9120C, align 8, !dbg !43
@C6 = dso_local global double f0x3F5713187EDB8C05, align 8, !dbg !45
@C7 = dso_local global double f0x3F26C077C8173F3A, align 8, !dbg !47
@C8 = dso_local global double f0x3F049D03FE04B1CF, align 8, !dbg !49
@D1 = dso_local global double f0x3FA47AE143138374, align 8, !dbg !51
@D2 = dso_local global double 9.600000e-04, align 8, !dbg !53
@D3 = dso_local global double f0x3EB4B05A0FF4A728, align 8, !dbg !55
@E2 = dso_local global double 4.800000e-04, align 8, !dbg !57
@E3 = dso_local global double 4.110510e-07, align 8, !dbg !59
@.str = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !61
@.str.1 = private unnamed_addr constant [58 x i8] c"   FLOPS C Program (Double Precision), V2.0 18 Dec 1992\0A\0A\00", align 1, !dbg !67
@TLimit = dso_local global double 0.000000e+00, align 8, !dbg !91
@piref = dso_local global double 0.000000e+00, align 8, !dbg !114
@one = dso_local global double 0.000000e+00, align 8, !dbg !104
@two = dso_local global double 0.000000e+00, align 8, !dbg !106
@three = dso_local global double 0.000000e+00, align 8, !dbg !108
@four = dso_local global double 0.000000e+00, align 8, !dbg !110
@five = dso_local global double 0.000000e+00, align 8, !dbg !112
@scale = dso_local global double 0.000000e+00, align 8, !dbg !118
@.str.2 = private unnamed_addr constant [48 x i8] c"   Module     Error        RunTime      MFLOPS\0A\00", align 1, !dbg !72
@.str.3 = private unnamed_addr constant [36 x i8] c"                            (usec)\0A\00", align 1, !dbg !77
@sa = dso_local global double 0.000000e+00, align 8, !dbg !96
@sb = dso_local global double 0.000000e+00, align 8, !dbg !98
@sc = dso_local global double 0.000000e+00, align 8, !dbg !100
@.str.4 = private unnamed_addr constant [36 x i8] c"     3   %13.4lf  %10.4lf  %10.4lf\0A\00", align 1, !dbg !82
@nulltime = dso_local global double 0.000000e+00, align 8, !dbg !84
@TimeArray = dso_local global [3 x double] zeroinitializer, align 16, !dbg !86
@T = dso_local global [36 x double] zeroinitializer, align 16, !dbg !93
@sd = dso_local global double 0.000000e+00, align 8, !dbg !102
@piprg = dso_local global double 0.000000e+00, align 8, !dbg !116
@pierr = dso_local global double 0.000000e+00, align 8, !dbg !120

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !129 {
  %1 = alloca i32, align 4
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !134, !DIExpression(), !135)
    #dbg_declare(ptr %3, !136, !DIExpression(), !137)
    #dbg_declare(ptr %4, !138, !DIExpression(), !139)
    #dbg_declare(ptr %5, !140, !DIExpression(), !141)
    #dbg_declare(ptr %6, !142, !DIExpression(), !143)
    #dbg_declare(ptr %7, !144, !DIExpression(), !146)
    #dbg_declare(ptr %8, !147, !DIExpression(), !148)
    #dbg_declare(ptr %9, !149, !DIExpression(), !150)
    #dbg_declare(ptr %10, !151, !DIExpression(), !152)
    #dbg_declare(ptr %11, !153, !DIExpression(), !154)
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !155
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !156
  store i64 15625, ptr %7, align 8, !dbg !157
  store double 1.000000e+00, ptr @TLimit, align 8, !dbg !158
  store i64 512000000, ptr %8, align 8, !dbg !159
  store double f0x400921FB54442D18, ptr @piref, align 8, !dbg !160
  store double 1.000000e+00, ptr @one, align 8, !dbg !161
  store double 2.000000e+00, ptr @two, align 8, !dbg !162
  store double 3.000000e+00, ptr @three, align 8, !dbg !163
  store double 4.000000e+00, ptr @four, align 8, !dbg !164
  store double 5.000000e+00, ptr @five, align 8, !dbg !165
  %14 = load double, ptr @one, align 8, !dbg !166
  store double %14, ptr @scale, align 8, !dbg !167
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !168
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !169
  %17 = load i64, ptr %7, align 8, !dbg !170
  %18 = mul nsw i64 %17, 20000, !dbg !171
  store i64 %18, ptr %10, align 8, !dbg !172
  %19 = load double, ptr @piref, align 8, !dbg !173
  %20 = load double, ptr @three, align 8, !dbg !174
  %21 = load i64, ptr %10, align 8, !dbg !175
  %22 = sitofp i64 %21 to double, !dbg !176
  %23 = fmul double %20, %22, !dbg !177
  %24 = fdiv double %19, %23, !dbg !178
  store double %24, ptr %6, align 8, !dbg !179
  store double 0.000000e+00, ptr %2, align 8, !dbg !180
  store double 0.000000e+00, ptr %4, align 8, !dbg !181
  store i64 1, ptr %9, align 8, !dbg !182
  br label %25, !dbg !184

25:                                               ; preds = %64, %0
  %26 = load i64, ptr %9, align 8, !dbg !185
  %27 = load i64, ptr %10, align 8, !dbg !187
  %28 = sub nsw i64 %27, 1, !dbg !188
  %29 = icmp sle i64 %26, %28, !dbg !189
  br i1 %29, label %30, label %67, !dbg !190

30:                                               ; preds = %25
  %31 = load double, ptr %4, align 8, !dbg !191
  %32 = load double, ptr @one, align 8, !dbg !193
  %33 = fadd double %31, %32, !dbg !194
  store double %33, ptr %4, align 8, !dbg !195
  %34 = load double, ptr %4, align 8, !dbg !196
  %35 = load double, ptr %6, align 8, !dbg !197
  %36 = fmul double %34, %35, !dbg !198
  store double %36, ptr %3, align 8, !dbg !199
  %37 = load double, ptr %3, align 8, !dbg !200
  %38 = load double, ptr %3, align 8, !dbg !201
  %39 = fmul double %37, %38, !dbg !202
  store double %39, ptr %5, align 8, !dbg !203
  %40 = load double, ptr %2, align 8, !dbg !204
  %41 = load double, ptr %3, align 8, !dbg !205
  %42 = load double, ptr @A6, align 8, !dbg !206
  %43 = load double, ptr %5, align 8, !dbg !207
  %44 = load double, ptr @A5, align 8, !dbg !208
  %45 = fneg double %44, !dbg !209
  %46 = call double @llvm.fmuladd.f64(double %42, double %43, double %45), !dbg !209
  %47 = load double, ptr %5, align 8, !dbg !210
  %48 = load double, ptr @A4, align 8, !dbg !211
  %49 = call double @llvm.fmuladd.f64(double %46, double %47, double %48), !dbg !212
  %50 = load double, ptr %5, align 8, !dbg !213
  %51 = load double, ptr @A3, align 8, !dbg !214
  %52 = fneg double %51, !dbg !215
  %53 = call double @llvm.fmuladd.f64(double %49, double %50, double %52), !dbg !215
  %54 = load double, ptr %5, align 8, !dbg !216
  %55 = load double, ptr @A2, align 8, !dbg !217
  %56 = call double @llvm.fmuladd.f64(double %53, double %54, double %55), !dbg !218
  %57 = load double, ptr %5, align 8, !dbg !219
  %58 = load double, ptr @A1, align 8, !dbg !220
  %59 = call double @llvm.fmuladd.f64(double %56, double %57, double %58), !dbg !221
  %60 = load double, ptr %5, align 8, !dbg !222
  %61 = load double, ptr @one, align 8, !dbg !223
  %62 = call double @llvm.fmuladd.f64(double %59, double %60, double %61), !dbg !224
  %63 = call double @llvm.fmuladd.f64(double %41, double %62, double %40), !dbg !225
  store double %63, ptr %2, align 8, !dbg !226
  br label %64, !dbg !227

64:                                               ; preds = %30
  %65 = load i64, ptr %9, align 8, !dbg !228
  %66 = add nsw i64 %65, 1, !dbg !228
  store i64 %66, ptr %9, align 8, !dbg !228
  br label %25, !dbg !229, !llvm.loop !230

67:                                               ; preds = %25
  %68 = load double, ptr @piref, align 8, !dbg !233
  %69 = load double, ptr @three, align 8, !dbg !234
  %70 = fdiv double %68, %69, !dbg !235
  store double %70, ptr %3, align 8, !dbg !236
  %71 = load double, ptr %3, align 8, !dbg !237
  %72 = load double, ptr %3, align 8, !dbg !238
  %73 = fmul double %71, %72, !dbg !239
  store double %73, ptr %5, align 8, !dbg !240
  %74 = load double, ptr %3, align 8, !dbg !241
  %75 = load double, ptr @A6, align 8, !dbg !242
  %76 = load double, ptr %5, align 8, !dbg !243
  %77 = load double, ptr @A5, align 8, !dbg !244
  %78 = fneg double %77, !dbg !245
  %79 = call double @llvm.fmuladd.f64(double %75, double %76, double %78), !dbg !245
  %80 = load double, ptr %5, align 8, !dbg !246
  %81 = load double, ptr @A4, align 8, !dbg !247
  %82 = call double @llvm.fmuladd.f64(double %79, double %80, double %81), !dbg !248
  %83 = load double, ptr %5, align 8, !dbg !249
  %84 = load double, ptr @A3, align 8, !dbg !250
  %85 = fneg double %84, !dbg !251
  %86 = call double @llvm.fmuladd.f64(double %82, double %83, double %85), !dbg !251
  %87 = load double, ptr %5, align 8, !dbg !252
  %88 = load double, ptr @A2, align 8, !dbg !253
  %89 = call double @llvm.fmuladd.f64(double %86, double %87, double %88), !dbg !254
  %90 = load double, ptr %5, align 8, !dbg !255
  %91 = load double, ptr @A1, align 8, !dbg !256
  %92 = call double @llvm.fmuladd.f64(double %89, double %90, double %91), !dbg !257
  %93 = load double, ptr %5, align 8, !dbg !258
  %94 = load double, ptr @one, align 8, !dbg !259
  %95 = call double @llvm.fmuladd.f64(double %92, double %93, double %94), !dbg !260
  %96 = fmul double %74, %95, !dbg !261
  store double %96, ptr @sa, align 8, !dbg !262
  %97 = load double, ptr %6, align 8, !dbg !263
  %98 = load double, ptr @sa, align 8, !dbg !264
  %99 = load double, ptr @two, align 8, !dbg !265
  %100 = load double, ptr %2, align 8, !dbg !266
  %101 = call double @llvm.fmuladd.f64(double %99, double %100, double %98), !dbg !267
  %102 = fmul double %97, %101, !dbg !268
  %103 = load double, ptr @two, align 8, !dbg !269
  %104 = fdiv double %102, %103, !dbg !270
  store double %104, ptr @sa, align 8, !dbg !271
  store double 5.000000e-01, ptr @sb, align 8, !dbg !272
  %105 = load double, ptr @sa, align 8, !dbg !273
  %106 = load double, ptr @sb, align 8, !dbg !274
  %107 = fsub double %105, %106, !dbg !275
  store double %107, ptr @sc, align 8, !dbg !276
  %108 = load double, ptr @sc, align 8, !dbg !277
  %109 = fmul double %108, 1.000000e-30, !dbg !278
  %110 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, double noundef %109, double noundef 0.000000e+00, double noundef 0.000000e+00), !dbg !279
  ret i32 0, !dbg !280
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!122, !123, !124, !125, !126, !127}
!llvm.ident = !{!128}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "A0", scope: !2, file: !3, line: 140, type: !5, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-3.c", directory: ".", checksumkind: CSK_MD5, checksum: "80d1436606f691588e23327a5910611a")
!4 = !{!5}
!5 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!6 = !{!0, !7, !9, !11, !13, !15, !17, !19, !21, !23, !25, !27, !29, !31, !33, !35, !37, !39, !41, !43, !45, !47, !49, !51, !53, !55, !57, !59, !61, !67, !72, !77, !82, !84, !86, !91, !93, !96, !98, !100, !102, !104, !106, !108, !110, !112, !114, !116, !118, !120}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "A1", scope: !2, file: !3, line: 141, type: !5, isLocal: false, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(name: "A2", scope: !2, file: !3, line: 142, type: !5, isLocal: false, isDefinition: true)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(name: "A3", scope: !2, file: !3, line: 143, type: !5, isLocal: false, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(name: "A4", scope: !2, file: !3, line: 144, type: !5, isLocal: false, isDefinition: true)
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression())
!16 = distinct !DIGlobalVariable(name: "A5", scope: !2, file: !3, line: 145, type: !5, isLocal: false, isDefinition: true)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(name: "A6", scope: !2, file: !3, line: 146, type: !5, isLocal: false, isDefinition: true)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(name: "B0", scope: !2, file: !3, line: 148, type: !5, isLocal: false, isDefinition: true)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(name: "B1", scope: !2, file: !3, line: 149, type: !5, isLocal: false, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(name: "B2", scope: !2, file: !3, line: 150, type: !5, isLocal: false, isDefinition: true)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(name: "B3", scope: !2, file: !3, line: 151, type: !5, isLocal: false, isDefinition: true)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(name: "B4", scope: !2, file: !3, line: 152, type: !5, isLocal: false, isDefinition: true)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(name: "B5", scope: !2, file: !3, line: 153, type: !5, isLocal: false, isDefinition: true)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "B6", scope: !2, file: !3, line: 154, type: !5, isLocal: false, isDefinition: true)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "C0", scope: !2, file: !3, line: 156, type: !5, isLocal: false, isDefinition: true)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(name: "C1", scope: !2, file: !3, line: 157, type: !5, isLocal: false, isDefinition: true)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(name: "C2", scope: !2, file: !3, line: 158, type: !5, isLocal: false, isDefinition: true)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(name: "C3", scope: !2, file: !3, line: 159, type: !5, isLocal: false, isDefinition: true)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "C4", scope: !2, file: !3, line: 160, type: !5, isLocal: false, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(name: "C5", scope: !2, file: !3, line: 161, type: !5, isLocal: false, isDefinition: true)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(name: "C6", scope: !2, file: !3, line: 162, type: !5, isLocal: false, isDefinition: true)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "C7", scope: !2, file: !3, line: 163, type: !5, isLocal: false, isDefinition: true)
!49 = !DIGlobalVariableExpression(var: !50, expr: !DIExpression())
!50 = distinct !DIGlobalVariable(name: "C8", scope: !2, file: !3, line: 164, type: !5, isLocal: false, isDefinition: true)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(name: "D1", scope: !2, file: !3, line: 166, type: !5, isLocal: false, isDefinition: true)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(name: "D2", scope: !2, file: !3, line: 167, type: !5, isLocal: false, isDefinition: true)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "D3", scope: !2, file: !3, line: 168, type: !5, isLocal: false, isDefinition: true)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(name: "E2", scope: !2, file: !3, line: 170, type: !5, isLocal: false, isDefinition: true)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(name: "E3", scope: !2, file: !3, line: 171, type: !5, isLocal: false, isDefinition: true)
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(scope: null, file: !3, line: 185, type: !63, isLocal: true, isDefinition: true)
!63 = !DICompositeType(tag: DW_TAG_array_type, baseType: !64, size: 16, elements: !65)
!64 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!65 = !{!66}
!66 = !DISubrange(count: 2)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(scope: null, file: !3, line: 186, type: !69, isLocal: true, isDefinition: true)
!69 = !DICompositeType(tag: DW_TAG_array_type, baseType: !64, size: 464, elements: !70)
!70 = !{!71}
!71 = !DISubrange(count: 58)
!72 = !DIGlobalVariableExpression(var: !73, expr: !DIExpression())
!73 = distinct !DIGlobalVariable(scope: null, file: !3, line: 218, type: !74, isLocal: true, isDefinition: true)
!74 = !DICompositeType(tag: DW_TAG_array_type, baseType: !64, size: 384, elements: !75)
!75 = !{!76}
!76 = !DISubrange(count: 48)
!77 = !DIGlobalVariableExpression(var: !78, expr: !DIExpression())
!78 = distinct !DIGlobalVariable(scope: null, file: !3, line: 219, type: !79, isLocal: true, isDefinition: true)
!79 = !DICompositeType(tag: DW_TAG_array_type, baseType: !64, size: 288, elements: !80)
!80 = !{!81}
!81 = !DISubrange(count: 36)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(scope: null, file: !3, line: 262, type: !79, isLocal: true, isDefinition: true)
!84 = !DIGlobalVariableExpression(var: !85, expr: !DIExpression())
!85 = distinct !DIGlobalVariable(name: "nulltime", scope: !2, file: !3, line: 129, type: !5, isLocal: false, isDefinition: true)
!86 = !DIGlobalVariableExpression(var: !87, expr: !DIExpression())
!87 = distinct !DIGlobalVariable(name: "TimeArray", scope: !2, file: !3, line: 129, type: !88, isLocal: false, isDefinition: true)
!88 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 192, elements: !89)
!89 = !{!90}
!90 = !DISubrange(count: 3)
!91 = !DIGlobalVariableExpression(var: !92, expr: !DIExpression())
!92 = distinct !DIGlobalVariable(name: "TLimit", scope: !2, file: !3, line: 130, type: !5, isLocal: false, isDefinition: true)
!93 = !DIGlobalVariableExpression(var: !94, expr: !DIExpression())
!94 = distinct !DIGlobalVariable(name: "T", scope: !2, file: !3, line: 133, type: !95, isLocal: false, isDefinition: true)
!95 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 2304, elements: !80)
!96 = !DIGlobalVariableExpression(var: !97, expr: !DIExpression())
!97 = distinct !DIGlobalVariable(name: "sa", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!98 = !DIGlobalVariableExpression(var: !99, expr: !DIExpression())
!99 = distinct !DIGlobalVariable(name: "sb", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!100 = !DIGlobalVariableExpression(var: !101, expr: !DIExpression())
!101 = distinct !DIGlobalVariable(name: "sc", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!102 = !DIGlobalVariableExpression(var: !103, expr: !DIExpression())
!103 = distinct !DIGlobalVariable(name: "sd", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!104 = !DIGlobalVariableExpression(var: !105, expr: !DIExpression())
!105 = distinct !DIGlobalVariable(name: "one", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!106 = !DIGlobalVariableExpression(var: !107, expr: !DIExpression())
!107 = distinct !DIGlobalVariable(name: "two", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!108 = !DIGlobalVariableExpression(var: !109, expr: !DIExpression())
!109 = distinct !DIGlobalVariable(name: "three", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!110 = !DIGlobalVariableExpression(var: !111, expr: !DIExpression())
!111 = distinct !DIGlobalVariable(name: "four", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!112 = !DIGlobalVariableExpression(var: !113, expr: !DIExpression())
!113 = distinct !DIGlobalVariable(name: "five", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!114 = !DIGlobalVariableExpression(var: !115, expr: !DIExpression())
!115 = distinct !DIGlobalVariable(name: "piref", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!116 = !DIGlobalVariableExpression(var: !117, expr: !DIExpression())
!117 = distinct !DIGlobalVariable(name: "piprg", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!118 = !DIGlobalVariableExpression(var: !119, expr: !DIExpression())
!119 = distinct !DIGlobalVariable(name: "scale", scope: !2, file: !3, line: 138, type: !5, isLocal: false, isDefinition: true)
!120 = !DIGlobalVariableExpression(var: !121, expr: !DIExpression())
!121 = distinct !DIGlobalVariable(name: "pierr", scope: !2, file: !3, line: 138, type: !5, isLocal: false, isDefinition: true)
!122 = !{i32 7, !"Dwarf Version", i32 5}
!123 = !{i32 2, !"Debug Info Version", i32 3}
!124 = !{i32 8, !"PIC Level", i32 2}
!125 = !{i32 7, !"PIE Level", i32 2}
!126 = !{i32 7, !"uwtable", i32 2}
!127 = !{i32 7, !"frame-pointer", i32 2}
!128 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!129 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 173, type: !130, scopeLine: 174, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !133)
!130 = !DISubroutineType(types: !131)
!131 = !{!132}
!132 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!133 = !{}
!134 = !DILocalVariable(name: "s", scope: !129, file: !3, line: 179, type: !5)
!135 = !DILocation(line: 179, column: 11, scope: !129)
!136 = !DILocalVariable(name: "u", scope: !129, file: !3, line: 179, type: !5)
!137 = !DILocation(line: 179, column: 13, scope: !129)
!138 = !DILocalVariable(name: "v", scope: !129, file: !3, line: 179, type: !5)
!139 = !DILocation(line: 179, column: 15, scope: !129)
!140 = !DILocalVariable(name: "w", scope: !129, file: !3, line: 179, type: !5)
!141 = !DILocation(line: 179, column: 17, scope: !129)
!142 = !DILocalVariable(name: "x", scope: !129, file: !3, line: 179, type: !5)
!143 = !DILocation(line: 179, column: 19, scope: !129)
!144 = !DILocalVariable(name: "loops", scope: !129, file: !3, line: 182, type: !145)
!145 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!146 = !DILocation(line: 182, column: 9, scope: !129)
!147 = !DILocalVariable(name: "NLimit", scope: !129, file: !3, line: 182, type: !145)
!148 = !DILocation(line: 182, column: 16, scope: !129)
!149 = !DILocalVariable(name: "i", scope: !129, file: !3, line: 183, type: !145)
!150 = !DILocation(line: 183, column: 18, scope: !129)
!151 = !DILocalVariable(name: "m", scope: !129, file: !3, line: 183, type: !145)
!152 = !DILocation(line: 183, column: 21, scope: !129)
!153 = !DILocalVariable(name: "n", scope: !129, file: !3, line: 183, type: !145)
!154 = !DILocation(line: 183, column: 24, scope: !129)
!155 = !DILocation(line: 185, column: 4, scope: !129)
!156 = !DILocation(line: 186, column: 4, scope: !129)
!157 = !DILocation(line: 189, column: 10, scope: !129)
!158 = !DILocation(line: 207, column: 11, scope: !129)
!159 = !DILocation(line: 208, column: 11, scope: !129)
!160 = !DILocation(line: 210, column: 10, scope: !129)
!161 = !DILocation(line: 211, column: 10, scope: !129)
!162 = !DILocation(line: 212, column: 10, scope: !129)
!163 = !DILocation(line: 213, column: 10, scope: !129)
!164 = !DILocation(line: 214, column: 10, scope: !129)
!165 = !DILocation(line: 215, column: 10, scope: !129)
!166 = !DILocation(line: 216, column: 12, scope: !129)
!167 = !DILocation(line: 216, column: 10, scope: !129)
!168 = !DILocation(line: 218, column: 4, scope: !129)
!169 = !DILocation(line: 219, column: 4, scope: !129)
!170 = !DILocation(line: 226, column: 8, scope: !129)
!171 = !DILocation(line: 226, column: 13, scope: !129)
!172 = !DILocation(line: 226, column: 6, scope: !129)
!173 = !DILocation(line: 239, column: 8, scope: !129)
!174 = !DILocation(line: 239, column: 18, scope: !129)
!175 = !DILocation(line: 239, column: 34, scope: !129)
!176 = !DILocation(line: 239, column: 26, scope: !129)
!177 = !DILocation(line: 239, column: 24, scope: !129)
!178 = !DILocation(line: 239, column: 14, scope: !129)
!179 = !DILocation(line: 239, column: 6, scope: !129)
!180 = !DILocation(line: 240, column: 6, scope: !129)
!181 = !DILocation(line: 241, column: 6, scope: !129)
!182 = !DILocation(line: 243, column: 11, scope: !183)
!183 = distinct !DILexicalBlock(scope: !129, file: !3, line: 243, column: 4)
!184 = !DILocation(line: 243, column: 9, scope: !183)
!185 = !DILocation(line: 243, column: 17, scope: !186)
!186 = distinct !DILexicalBlock(scope: !183, file: !3, line: 243, column: 4)
!187 = !DILocation(line: 243, column: 22, scope: !186)
!188 = !DILocation(line: 243, column: 23, scope: !186)
!189 = !DILocation(line: 243, column: 19, scope: !186)
!190 = !DILocation(line: 243, column: 4, scope: !183)
!191 = !DILocation(line: 245, column: 8, scope: !192)
!192 = distinct !DILexicalBlock(scope: !186, file: !3, line: 244, column: 4)
!193 = !DILocation(line: 245, column: 12, scope: !192)
!194 = !DILocation(line: 245, column: 10, scope: !192)
!195 = !DILocation(line: 245, column: 6, scope: !192)
!196 = !DILocation(line: 246, column: 8, scope: !192)
!197 = !DILocation(line: 246, column: 12, scope: !192)
!198 = !DILocation(line: 246, column: 10, scope: !192)
!199 = !DILocation(line: 246, column: 6, scope: !192)
!200 = !DILocation(line: 247, column: 8, scope: !192)
!201 = !DILocation(line: 247, column: 12, scope: !192)
!202 = !DILocation(line: 247, column: 10, scope: !192)
!203 = !DILocation(line: 247, column: 6, scope: !192)
!204 = !DILocation(line: 248, column: 8, scope: !192)
!205 = !DILocation(line: 248, column: 12, scope: !192)
!206 = !DILocation(line: 248, column: 22, scope: !192)
!207 = !DILocation(line: 248, column: 25, scope: !192)
!208 = !DILocation(line: 248, column: 27, scope: !192)
!209 = !DILocation(line: 248, column: 26, scope: !192)
!210 = !DILocation(line: 248, column: 31, scope: !192)
!211 = !DILocation(line: 248, column: 33, scope: !192)
!212 = !DILocation(line: 248, column: 32, scope: !192)
!213 = !DILocation(line: 248, column: 37, scope: !192)
!214 = !DILocation(line: 248, column: 39, scope: !192)
!215 = !DILocation(line: 248, column: 38, scope: !192)
!216 = !DILocation(line: 248, column: 43, scope: !192)
!217 = !DILocation(line: 248, column: 45, scope: !192)
!218 = !DILocation(line: 248, column: 44, scope: !192)
!219 = !DILocation(line: 248, column: 49, scope: !192)
!220 = !DILocation(line: 248, column: 51, scope: !192)
!221 = !DILocation(line: 248, column: 50, scope: !192)
!222 = !DILocation(line: 248, column: 55, scope: !192)
!223 = !DILocation(line: 248, column: 57, scope: !192)
!224 = !DILocation(line: 248, column: 56, scope: !192)
!225 = !DILocation(line: 248, column: 10, scope: !192)
!226 = !DILocation(line: 248, column: 6, scope: !192)
!227 = !DILocation(line: 249, column: 4, scope: !192)
!228 = !DILocation(line: 243, column: 29, scope: !186)
!229 = !DILocation(line: 243, column: 4, scope: !186)
!230 = distinct !{!230, !190, !231, !232}
!231 = !DILocation(line: 249, column: 4, scope: !183)
!232 = !{!"llvm.loop.mustprogress"}
!233 = !DILocation(line: 251, column: 9, scope: !129)
!234 = !DILocation(line: 251, column: 17, scope: !129)
!235 = !DILocation(line: 251, column: 15, scope: !129)
!236 = !DILocation(line: 251, column: 7, scope: !129)
!237 = !DILocation(line: 252, column: 9, scope: !129)
!238 = !DILocation(line: 252, column: 13, scope: !129)
!239 = !DILocation(line: 252, column: 11, scope: !129)
!240 = !DILocation(line: 252, column: 7, scope: !129)
!241 = !DILocation(line: 253, column: 9, scope: !129)
!242 = !DILocation(line: 253, column: 19, scope: !129)
!243 = !DILocation(line: 253, column: 22, scope: !129)
!244 = !DILocation(line: 253, column: 24, scope: !129)
!245 = !DILocation(line: 253, column: 23, scope: !129)
!246 = !DILocation(line: 253, column: 28, scope: !129)
!247 = !DILocation(line: 253, column: 30, scope: !129)
!248 = !DILocation(line: 253, column: 29, scope: !129)
!249 = !DILocation(line: 253, column: 34, scope: !129)
!250 = !DILocation(line: 253, column: 36, scope: !129)
!251 = !DILocation(line: 253, column: 35, scope: !129)
!252 = !DILocation(line: 253, column: 40, scope: !129)
!253 = !DILocation(line: 253, column: 42, scope: !129)
!254 = !DILocation(line: 253, column: 41, scope: !129)
!255 = !DILocation(line: 253, column: 46, scope: !129)
!256 = !DILocation(line: 253, column: 48, scope: !129)
!257 = !DILocation(line: 253, column: 47, scope: !129)
!258 = !DILocation(line: 253, column: 52, scope: !129)
!259 = !DILocation(line: 253, column: 54, scope: !129)
!260 = !DILocation(line: 253, column: 53, scope: !129)
!261 = !DILocation(line: 253, column: 11, scope: !129)
!262 = !DILocation(line: 253, column: 7, scope: !129)
!263 = !DILocation(line: 255, column: 9, scope: !129)
!264 = !DILocation(line: 255, column: 15, scope: !129)
!265 = !DILocation(line: 255, column: 20, scope: !129)
!266 = !DILocation(line: 255, column: 26, scope: !129)
!267 = !DILocation(line: 255, column: 18, scope: !129)
!268 = !DILocation(line: 255, column: 11, scope: !129)
!269 = !DILocation(line: 255, column: 32, scope: !129)
!270 = !DILocation(line: 255, column: 30, scope: !129)
!271 = !DILocation(line: 255, column: 7, scope: !129)
!272 = !DILocation(line: 256, column: 7, scope: !129)
!273 = !DILocation(line: 257, column: 9, scope: !129)
!274 = !DILocation(line: 257, column: 14, scope: !129)
!275 = !DILocation(line: 257, column: 12, scope: !129)
!276 = !DILocation(line: 257, column: 7, scope: !129)
!277 = !DILocation(line: 263, column: 11, scope: !129)
!278 = !DILocation(line: 263, column: 13, scope: !129)
!279 = !DILocation(line: 262, column: 4, scope: !129)
!280 = !DILocation(line: 267, column: 4, scope: !129)
