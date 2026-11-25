; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-7.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-7.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-7.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@A0 = dso_local global double 1.000000e+00, align 8, !dbg !0
@A1 = dso_local global double f0xBFC5555555559705, align 8, !dbg !8
@A2 = dso_local global double f0x3F811111113AE9A3, align 8, !dbg !10
@A3 = dso_local global double f0x3F2A01A03FB1CA71, align 8, !dbg !12
@A4 = dso_local global double f0x3EC71DF284AA3566, align 8, !dbg !14
@A5 = dso_local global double f0x3E5AEB5A8CF8A426, align 8, !dbg !16
@A6 = dso_local global double f0x3DE68DF75229C1A6, align 8, !dbg !18
@B0 = dso_local global double 1.000000e+00, align 8, !dbg !20
@B1 = dso_local global double f0xBFDFFFFFFFFF8156, align 8, !dbg !22
@B2 = dso_local global double f0x3FA5555555290224, align 8, !dbg !24
@B3 = dso_local global double f0xBF56C16BFFE76516, align 8, !dbg !26
@B4 = dso_local global double f0x3EFA019528242DB7, align 8, !dbg !28
@B5 = dso_local global double f0xBE927BB3D47DDB8E, align 8, !dbg !30
@B6 = dso_local global double f0x3E2157B275DF182A, align 8, !dbg !32
@C0 = dso_local global double 1.000000e+00, align 8, !dbg !34
@C1 = dso_local global double f0x3FEFFFFFFE37B3E2, align 8, !dbg !36
@C2 = dso_local global double f0x3FDFFFFFCC2BA4B8, align 8, !dbg !38
@C3 = dso_local global double f0x3FC555587C476915, align 8, !dbg !40
@C4 = dso_local global double f0x3FA5555B7E795548, align 8, !dbg !42
@C5 = dso_local global double f0x3F810D9A4AD9120C, align 8, !dbg !44
@C6 = dso_local global double f0x3F5713187EDB8C05, align 8, !dbg !46
@C7 = dso_local global double f0x3F26C077C8173F3A, align 8, !dbg !48
@C8 = dso_local global double f0x3F049D03FE04B1CF, align 8, !dbg !50
@D1 = dso_local global double f0x3FA47AE143138374, align 8, !dbg !52
@D2 = dso_local global double 9.600000e-04, align 8, !dbg !54
@D3 = dso_local global double f0x3EB4B05A0FF4A728, align 8, !dbg !56
@E2 = dso_local global double 4.800000e-04, align 8, !dbg !58
@E3 = dso_local global double 4.110510e-07, align 8, !dbg !60
@.str = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !62
@.str.1 = private unnamed_addr constant [58 x i8] c"   FLOPS C Program (Double Precision), V2.0 18 Dec 1992\0A\0A\00", align 1, !dbg !68
@TLimit = dso_local global double 0.000000e+00, align 8, !dbg !92
@piref = dso_local global double 0.000000e+00, align 8, !dbg !115
@one = dso_local global double 0.000000e+00, align 8, !dbg !105
@two = dso_local global double 0.000000e+00, align 8, !dbg !107
@three = dso_local global double 0.000000e+00, align 8, !dbg !109
@four = dso_local global double 0.000000e+00, align 8, !dbg !111
@five = dso_local global double 0.000000e+00, align 8, !dbg !113
@scale = dso_local global double 0.000000e+00, align 8, !dbg !119
@.str.2 = private unnamed_addr constant [48 x i8] c"   Module     Error        RunTime      MFLOPS\0A\00", align 1, !dbg !73
@.str.3 = private unnamed_addr constant [36 x i8] c"                            (usec)\0A\00", align 1, !dbg !78
@sa = dso_local global double 0.000000e+00, align 8, !dbg !97
@sc = dso_local global double 0.000000e+00, align 8, !dbg !101
@.str.4 = private unnamed_addr constant [36 x i8] c"     7   %13.4lf  %10.4lf  %10.4lf\0A\00", align 1, !dbg !83
@nulltime = dso_local global double 0.000000e+00, align 8, !dbg !85
@TimeArray = dso_local global [3 x double] zeroinitializer, align 16, !dbg !87
@T = dso_local global [36 x double] zeroinitializer, align 16, !dbg !94
@sb = dso_local global double 0.000000e+00, align 8, !dbg !99
@sd = dso_local global double 0.000000e+00, align 8, !dbg !103
@piprg = dso_local global double 0.000000e+00, align 8, !dbg !117
@pierr = dso_local global double 0.000000e+00, align 8, !dbg !121

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !130 {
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
    #dbg_declare(ptr %2, !135, !DIExpression(), !136)
    #dbg_declare(ptr %3, !137, !DIExpression(), !138)
    #dbg_declare(ptr %4, !139, !DIExpression(), !140)
    #dbg_declare(ptr %5, !141, !DIExpression(), !142)
    #dbg_declare(ptr %6, !143, !DIExpression(), !144)
    #dbg_declare(ptr %7, !145, !DIExpression(), !146)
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
  %18 = mul nsw i64 %17, 10000, !dbg !171
  store i64 %18, ptr %10, align 8, !dbg !172
  store double 0.000000e+00, ptr %2, align 8, !dbg !173
  %19 = load double, ptr @one, align 8, !dbg !174
  store double %19, ptr %5, align 8, !dbg !175
  store double f0x40599541F7F192A4, ptr @sa, align 8, !dbg !176
  %20 = load double, ptr @sa, align 8, !dbg !177
  %21 = load i64, ptr %10, align 8, !dbg !178
  %22 = sitofp i64 %21 to double, !dbg !179
  %23 = fdiv double %20, %22, !dbg !180
  store double %23, ptr %4, align 8, !dbg !181
  store i64 1, ptr %9, align 8, !dbg !182
  br label %24, !dbg !184

24:                                               ; preds = %57, %0
  %25 = load i64, ptr %9, align 8, !dbg !185
  %26 = load i64, ptr %10, align 8, !dbg !187
  %27 = sub nsw i64 %26, 1, !dbg !188
  %28 = icmp sle i64 %25, %27, !dbg !189
  br i1 %28, label %29, label %60, !dbg !190

29:                                               ; preds = %24
  %30 = load i64, ptr %9, align 8, !dbg !191
  %31 = sitofp i64 %30 to double, !dbg !193
  %32 = load double, ptr %4, align 8, !dbg !194
  %33 = fmul double %31, %32, !dbg !195
  store double %33, ptr %6, align 8, !dbg !196
  %34 = load double, ptr %6, align 8, !dbg !197
  %35 = load double, ptr %6, align 8, !dbg !198
  %36 = fmul double %34, %35, !dbg !199
  store double %36, ptr %3, align 8, !dbg !200
  %37 = load double, ptr %2, align 8, !dbg !201
  %38 = load double, ptr %5, align 8, !dbg !202
  %39 = load double, ptr %6, align 8, !dbg !203
  %40 = load double, ptr %5, align 8, !dbg !204
  %41 = fadd double %39, %40, !dbg !205
  %42 = fdiv double %38, %41, !dbg !206
  %43 = fsub double %37, %42, !dbg !207
  %44 = load double, ptr %6, align 8, !dbg !208
  %45 = load double, ptr %3, align 8, !dbg !209
  %46 = load double, ptr %5, align 8, !dbg !210
  %47 = fadd double %45, %46, !dbg !211
  %48 = fdiv double %44, %47, !dbg !212
  %49 = fsub double %43, %48, !dbg !213
  %50 = load double, ptr %3, align 8, !dbg !214
  %51 = load double, ptr %6, align 8, !dbg !215
  %52 = load double, ptr %3, align 8, !dbg !216
  %53 = load double, ptr %5, align 8, !dbg !217
  %54 = call double @llvm.fmuladd.f64(double %51, double %52, double %53), !dbg !218
  %55 = fdiv double %50, %54, !dbg !219
  %56 = fsub double %49, %55, !dbg !220
  store double %56, ptr %2, align 8, !dbg !221
  br label %57, !dbg !222

57:                                               ; preds = %29
  %58 = load i64, ptr %9, align 8, !dbg !223
  %59 = add nsw i64 %58, 1, !dbg !223
  store i64 %59, ptr %9, align 8, !dbg !223
  br label %24, !dbg !224, !llvm.loop !225

60:                                               ; preds = %24
  %61 = load double, ptr @sa, align 8, !dbg !228
  store double %61, ptr %6, align 8, !dbg !229
  %62 = load double, ptr %6, align 8, !dbg !230
  %63 = load double, ptr %6, align 8, !dbg !231
  %64 = fmul double %62, %63, !dbg !232
  store double %64, ptr %3, align 8, !dbg !233
  %65 = load double, ptr %5, align 8, !dbg !234
  %66 = fneg double %65, !dbg !235
  %67 = load double, ptr %5, align 8, !dbg !236
  %68 = load double, ptr %6, align 8, !dbg !237
  %69 = load double, ptr %5, align 8, !dbg !238
  %70 = fadd double %68, %69, !dbg !239
  %71 = fdiv double %67, %70, !dbg !240
  %72 = fsub double %66, %71, !dbg !241
  %73 = load double, ptr %6, align 8, !dbg !242
  %74 = load double, ptr %3, align 8, !dbg !243
  %75 = load double, ptr %5, align 8, !dbg !244
  %76 = fadd double %74, %75, !dbg !245
  %77 = fdiv double %73, %76, !dbg !246
  %78 = fsub double %72, %77, !dbg !247
  %79 = load double, ptr %3, align 8, !dbg !248
  %80 = load double, ptr %6, align 8, !dbg !249
  %81 = load double, ptr %3, align 8, !dbg !250
  %82 = load double, ptr %5, align 8, !dbg !251
  %83 = call double @llvm.fmuladd.f64(double %80, double %81, double %82), !dbg !252
  %84 = fdiv double %79, %83, !dbg !253
  %85 = fsub double %78, %84, !dbg !254
  store double %85, ptr @sa, align 8, !dbg !255
  %86 = load double, ptr %4, align 8, !dbg !256
  %87 = fmul double 1.800000e+01, %86, !dbg !257
  %88 = load double, ptr @sa, align 8, !dbg !258
  %89 = load double, ptr @two, align 8, !dbg !259
  %90 = load double, ptr %2, align 8, !dbg !260
  %91 = call double @llvm.fmuladd.f64(double %89, double %90, double %88), !dbg !261
  %92 = fmul double %87, %91, !dbg !262
  store double %92, ptr @sa, align 8, !dbg !263
  %93 = load double, ptr @sa, align 8, !dbg !264
  %94 = fptosi double %93 to i64, !dbg !265
  %95 = mul nsw i64 -2000, %94, !dbg !266
  store i64 %95, ptr %10, align 8, !dbg !267
  %96 = load i64, ptr %10, align 8, !dbg !268
  %97 = sitofp i64 %96 to double, !dbg !269
  %98 = load double, ptr @scale, align 8, !dbg !270
  %99 = fdiv double %97, %98, !dbg !271
  %100 = fptosi double %99 to i64, !dbg !272
  store i64 %100, ptr %10, align 8, !dbg !273
  %101 = load double, ptr @sa, align 8, !dbg !274
  %102 = fadd double %101, 5.002000e+02, !dbg !275
  store double %102, ptr @sc, align 8, !dbg !276
  %103 = load double, ptr @sc, align 8, !dbg !277
  %104 = fmul double %103, 1.000000e-30, !dbg !278
  %105 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, double noundef %104, double noundef 0.000000e+00, double noundef 0.000000e+00), !dbg !279
  ret i32 0, !dbg !280
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!123, !124, !125, !126, !127, !128}
!llvm.ident = !{!129}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "A0", scope: !2, file: !3, line: 140, type: !5, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !7, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-7.c", directory: ".", checksumkind: CSK_MD5, checksum: "176b6bf950715b421ed25895ca9e3451")
!4 = !{!5, !6}
!5 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!6 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!7 = !{!0, !8, !10, !12, !14, !16, !18, !20, !22, !24, !26, !28, !30, !32, !34, !36, !38, !40, !42, !44, !46, !48, !50, !52, !54, !56, !58, !60, !62, !68, !73, !78, !83, !85, !87, !92, !94, !97, !99, !101, !103, !105, !107, !109, !111, !113, !115, !117, !119, !121}
!8 = !DIGlobalVariableExpression(var: !9, expr: !DIExpression())
!9 = distinct !DIGlobalVariable(name: "A1", scope: !2, file: !3, line: 141, type: !5, isLocal: false, isDefinition: true)
!10 = !DIGlobalVariableExpression(var: !11, expr: !DIExpression())
!11 = distinct !DIGlobalVariable(name: "A2", scope: !2, file: !3, line: 142, type: !5, isLocal: false, isDefinition: true)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(name: "A3", scope: !2, file: !3, line: 143, type: !5, isLocal: false, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(name: "A4", scope: !2, file: !3, line: 144, type: !5, isLocal: false, isDefinition: true)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "A5", scope: !2, file: !3, line: 145, type: !5, isLocal: false, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "A6", scope: !2, file: !3, line: 146, type: !5, isLocal: false, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(name: "B0", scope: !2, file: !3, line: 148, type: !5, isLocal: false, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(name: "B1", scope: !2, file: !3, line: 149, type: !5, isLocal: false, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(name: "B2", scope: !2, file: !3, line: 150, type: !5, isLocal: false, isDefinition: true)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(name: "B3", scope: !2, file: !3, line: 151, type: !5, isLocal: false, isDefinition: true)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(name: "B4", scope: !2, file: !3, line: 152, type: !5, isLocal: false, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "B5", scope: !2, file: !3, line: 153, type: !5, isLocal: false, isDefinition: true)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(name: "B6", scope: !2, file: !3, line: 154, type: !5, isLocal: false, isDefinition: true)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(name: "C0", scope: !2, file: !3, line: 156, type: !5, isLocal: false, isDefinition: true)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(name: "C1", scope: !2, file: !3, line: 157, type: !5, isLocal: false, isDefinition: true)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(name: "C2", scope: !2, file: !3, line: 158, type: !5, isLocal: false, isDefinition: true)
!40 = !DIGlobalVariableExpression(var: !41, expr: !DIExpression())
!41 = distinct !DIGlobalVariable(name: "C3", scope: !2, file: !3, line: 159, type: !5, isLocal: false, isDefinition: true)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(name: "C4", scope: !2, file: !3, line: 160, type: !5, isLocal: false, isDefinition: true)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "C5", scope: !2, file: !3, line: 161, type: !5, isLocal: false, isDefinition: true)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "C6", scope: !2, file: !3, line: 162, type: !5, isLocal: false, isDefinition: true)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(name: "C7", scope: !2, file: !3, line: 163, type: !5, isLocal: false, isDefinition: true)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(name: "C8", scope: !2, file: !3, line: 164, type: !5, isLocal: false, isDefinition: true)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "D1", scope: !2, file: !3, line: 166, type: !5, isLocal: false, isDefinition: true)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(name: "D2", scope: !2, file: !3, line: 167, type: !5, isLocal: false, isDefinition: true)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "D3", scope: !2, file: !3, line: 168, type: !5, isLocal: false, isDefinition: true)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(name: "E2", scope: !2, file: !3, line: 170, type: !5, isLocal: false, isDefinition: true)
!60 = !DIGlobalVariableExpression(var: !61, expr: !DIExpression())
!61 = distinct !DIGlobalVariable(name: "E3", scope: !2, file: !3, line: 171, type: !5, isLocal: false, isDefinition: true)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(scope: null, file: !3, line: 185, type: !64, isLocal: true, isDefinition: true)
!64 = !DICompositeType(tag: DW_TAG_array_type, baseType: !65, size: 16, elements: !66)
!65 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!66 = !{!67}
!67 = !DISubrange(count: 2)
!68 = !DIGlobalVariableExpression(var: !69, expr: !DIExpression())
!69 = distinct !DIGlobalVariable(scope: null, file: !3, line: 186, type: !70, isLocal: true, isDefinition: true)
!70 = !DICompositeType(tag: DW_TAG_array_type, baseType: !65, size: 464, elements: !71)
!71 = !{!72}
!72 = !DISubrange(count: 58)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(scope: null, file: !3, line: 218, type: !75, isLocal: true, isDefinition: true)
!75 = !DICompositeType(tag: DW_TAG_array_type, baseType: !65, size: 384, elements: !76)
!76 = !{!77}
!77 = !DISubrange(count: 48)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(scope: null, file: !3, line: 219, type: !80, isLocal: true, isDefinition: true)
!80 = !DICompositeType(tag: DW_TAG_array_type, baseType: !65, size: 288, elements: !81)
!81 = !{!82}
!82 = !DISubrange(count: 36)
!83 = !DIGlobalVariableExpression(var: !84, expr: !DIExpression())
!84 = distinct !DIGlobalVariable(scope: null, file: !3, line: 269, type: !80, isLocal: true, isDefinition: true)
!85 = !DIGlobalVariableExpression(var: !86, expr: !DIExpression())
!86 = distinct !DIGlobalVariable(name: "nulltime", scope: !2, file: !3, line: 129, type: !5, isLocal: false, isDefinition: true)
!87 = !DIGlobalVariableExpression(var: !88, expr: !DIExpression())
!88 = distinct !DIGlobalVariable(name: "TimeArray", scope: !2, file: !3, line: 129, type: !89, isLocal: false, isDefinition: true)
!89 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 192, elements: !90)
!90 = !{!91}
!91 = !DISubrange(count: 3)
!92 = !DIGlobalVariableExpression(var: !93, expr: !DIExpression())
!93 = distinct !DIGlobalVariable(name: "TLimit", scope: !2, file: !3, line: 130, type: !5, isLocal: false, isDefinition: true)
!94 = !DIGlobalVariableExpression(var: !95, expr: !DIExpression())
!95 = distinct !DIGlobalVariable(name: "T", scope: !2, file: !3, line: 133, type: !96, isLocal: false, isDefinition: true)
!96 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 2304, elements: !81)
!97 = !DIGlobalVariableExpression(var: !98, expr: !DIExpression())
!98 = distinct !DIGlobalVariable(name: "sa", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!99 = !DIGlobalVariableExpression(var: !100, expr: !DIExpression())
!100 = distinct !DIGlobalVariable(name: "sb", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!101 = !DIGlobalVariableExpression(var: !102, expr: !DIExpression())
!102 = distinct !DIGlobalVariable(name: "sc", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!103 = !DIGlobalVariableExpression(var: !104, expr: !DIExpression())
!104 = distinct !DIGlobalVariable(name: "sd", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!105 = !DIGlobalVariableExpression(var: !106, expr: !DIExpression())
!106 = distinct !DIGlobalVariable(name: "one", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!107 = !DIGlobalVariableExpression(var: !108, expr: !DIExpression())
!108 = distinct !DIGlobalVariable(name: "two", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!109 = !DIGlobalVariableExpression(var: !110, expr: !DIExpression())
!110 = distinct !DIGlobalVariable(name: "three", scope: !2, file: !3, line: 136, type: !5, isLocal: false, isDefinition: true)
!111 = !DIGlobalVariableExpression(var: !112, expr: !DIExpression())
!112 = distinct !DIGlobalVariable(name: "four", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!113 = !DIGlobalVariableExpression(var: !114, expr: !DIExpression())
!114 = distinct !DIGlobalVariable(name: "five", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!115 = !DIGlobalVariableExpression(var: !116, expr: !DIExpression())
!116 = distinct !DIGlobalVariable(name: "piref", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!117 = !DIGlobalVariableExpression(var: !118, expr: !DIExpression())
!118 = distinct !DIGlobalVariable(name: "piprg", scope: !2, file: !3, line: 137, type: !5, isLocal: false, isDefinition: true)
!119 = !DIGlobalVariableExpression(var: !120, expr: !DIExpression())
!120 = distinct !DIGlobalVariable(name: "scale", scope: !2, file: !3, line: 138, type: !5, isLocal: false, isDefinition: true)
!121 = !DIGlobalVariableExpression(var: !122, expr: !DIExpression())
!122 = distinct !DIGlobalVariable(name: "pierr", scope: !2, file: !3, line: 138, type: !5, isLocal: false, isDefinition: true)
!123 = !{i32 7, !"Dwarf Version", i32 5}
!124 = !{i32 2, !"Debug Info Version", i32 3}
!125 = !{i32 8, !"PIC Level", i32 2}
!126 = !{i32 7, !"PIE Level", i32 2}
!127 = !{i32 7, !"uwtable", i32 2}
!128 = !{i32 7, !"frame-pointer", i32 2}
!129 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!130 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 173, type: !131, scopeLine: 174, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !134)
!131 = !DISubroutineType(types: !132)
!132 = !{!133}
!133 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!134 = !{}
!135 = !DILocalVariable(name: "s", scope: !130, file: !3, line: 179, type: !5)
!136 = !DILocation(line: 179, column: 11, scope: !130)
!137 = !DILocalVariable(name: "u", scope: !130, file: !3, line: 179, type: !5)
!138 = !DILocation(line: 179, column: 13, scope: !130)
!139 = !DILocalVariable(name: "v", scope: !130, file: !3, line: 179, type: !5)
!140 = !DILocation(line: 179, column: 15, scope: !130)
!141 = !DILocalVariable(name: "w", scope: !130, file: !3, line: 179, type: !5)
!142 = !DILocation(line: 179, column: 17, scope: !130)
!143 = !DILocalVariable(name: "x", scope: !130, file: !3, line: 179, type: !5)
!144 = !DILocation(line: 179, column: 19, scope: !130)
!145 = !DILocalVariable(name: "loops", scope: !130, file: !3, line: 182, type: !6)
!146 = !DILocation(line: 182, column: 9, scope: !130)
!147 = !DILocalVariable(name: "NLimit", scope: !130, file: !3, line: 182, type: !6)
!148 = !DILocation(line: 182, column: 16, scope: !130)
!149 = !DILocalVariable(name: "i", scope: !130, file: !3, line: 183, type: !6)
!150 = !DILocation(line: 183, column: 18, scope: !130)
!151 = !DILocalVariable(name: "m", scope: !130, file: !3, line: 183, type: !6)
!152 = !DILocation(line: 183, column: 21, scope: !130)
!153 = !DILocalVariable(name: "n", scope: !130, file: !3, line: 183, type: !6)
!154 = !DILocation(line: 183, column: 24, scope: !130)
!155 = !DILocation(line: 185, column: 4, scope: !130)
!156 = !DILocation(line: 186, column: 4, scope: !130)
!157 = !DILocation(line: 189, column: 10, scope: !130)
!158 = !DILocation(line: 207, column: 11, scope: !130)
!159 = !DILocation(line: 208, column: 11, scope: !130)
!160 = !DILocation(line: 210, column: 10, scope: !130)
!161 = !DILocation(line: 211, column: 10, scope: !130)
!162 = !DILocation(line: 212, column: 10, scope: !130)
!163 = !DILocation(line: 213, column: 10, scope: !130)
!164 = !DILocation(line: 214, column: 10, scope: !130)
!165 = !DILocation(line: 215, column: 10, scope: !130)
!166 = !DILocation(line: 216, column: 12, scope: !130)
!167 = !DILocation(line: 216, column: 10, scope: !130)
!168 = !DILocation(line: 218, column: 4, scope: !130)
!169 = !DILocation(line: 219, column: 4, scope: !130)
!170 = !DILocation(line: 226, column: 8, scope: !130)
!171 = !DILocation(line: 226, column: 13, scope: !130)
!172 = !DILocation(line: 226, column: 6, scope: !130)
!173 = !DILocation(line: 242, column: 6, scope: !130)
!174 = !DILocation(line: 243, column: 8, scope: !130)
!175 = !DILocation(line: 243, column: 6, scope: !130)
!176 = !DILocation(line: 244, column: 7, scope: !130)
!177 = !DILocation(line: 245, column: 8, scope: !130)
!178 = !DILocation(line: 245, column: 21, scope: !130)
!179 = !DILocation(line: 245, column: 13, scope: !130)
!180 = !DILocation(line: 245, column: 11, scope: !130)
!181 = !DILocation(line: 245, column: 6, scope: !130)
!182 = !DILocation(line: 247, column: 12, scope: !183)
!183 = distinct !DILexicalBlock(scope: !130, file: !3, line: 247, column: 4)
!184 = !DILocation(line: 247, column: 10, scope: !183)
!185 = !DILocation(line: 247, column: 18, scope: !186)
!186 = distinct !DILexicalBlock(scope: !183, file: !3, line: 247, column: 4)
!187 = !DILocation(line: 247, column: 23, scope: !186)
!188 = !DILocation(line: 247, column: 24, scope: !186)
!189 = !DILocation(line: 247, column: 20, scope: !186)
!190 = !DILocation(line: 247, column: 4, scope: !183)
!191 = !DILocation(line: 249, column: 16, scope: !192)
!192 = distinct !DILexicalBlock(scope: !186, file: !3, line: 248, column: 4)
!193 = !DILocation(line: 249, column: 8, scope: !192)
!194 = !DILocation(line: 249, column: 20, scope: !192)
!195 = !DILocation(line: 249, column: 18, scope: !192)
!196 = !DILocation(line: 249, column: 6, scope: !192)
!197 = !DILocation(line: 250, column: 8, scope: !192)
!198 = !DILocation(line: 250, column: 12, scope: !192)
!199 = !DILocation(line: 250, column: 10, scope: !192)
!200 = !DILocation(line: 250, column: 6, scope: !192)
!201 = !DILocation(line: 251, column: 8, scope: !192)
!202 = !DILocation(line: 251, column: 12, scope: !192)
!203 = !DILocation(line: 251, column: 18, scope: !192)
!204 = !DILocation(line: 251, column: 22, scope: !192)
!205 = !DILocation(line: 251, column: 20, scope: !192)
!206 = !DILocation(line: 251, column: 14, scope: !192)
!207 = !DILocation(line: 251, column: 10, scope: !192)
!208 = !DILocation(line: 251, column: 28, scope: !192)
!209 = !DILocation(line: 251, column: 34, scope: !192)
!210 = !DILocation(line: 251, column: 38, scope: !192)
!211 = !DILocation(line: 251, column: 36, scope: !192)
!212 = !DILocation(line: 251, column: 30, scope: !192)
!213 = !DILocation(line: 251, column: 26, scope: !192)
!214 = !DILocation(line: 251, column: 44, scope: !192)
!215 = !DILocation(line: 251, column: 50, scope: !192)
!216 = !DILocation(line: 251, column: 54, scope: !192)
!217 = !DILocation(line: 251, column: 58, scope: !192)
!218 = !DILocation(line: 251, column: 56, scope: !192)
!219 = !DILocation(line: 251, column: 46, scope: !192)
!220 = !DILocation(line: 251, column: 42, scope: !192)
!221 = !DILocation(line: 251, column: 6, scope: !192)
!222 = !DILocation(line: 252, column: 4, scope: !192)
!223 = !DILocation(line: 247, column: 30, scope: !186)
!224 = !DILocation(line: 247, column: 4, scope: !186)
!225 = distinct !{!225, !190, !226, !227}
!226 = !DILocation(line: 252, column: 4, scope: !183)
!227 = !{!"llvm.loop.mustprogress"}
!228 = !DILocation(line: 256, column: 9, scope: !130)
!229 = !DILocation(line: 256, column: 7, scope: !130)
!230 = !DILocation(line: 257, column: 9, scope: !130)
!231 = !DILocation(line: 257, column: 13, scope: !130)
!232 = !DILocation(line: 257, column: 11, scope: !130)
!233 = !DILocation(line: 257, column: 7, scope: !130)
!234 = !DILocation(line: 258, column: 10, scope: !130)
!235 = !DILocation(line: 258, column: 9, scope: !130)
!236 = !DILocation(line: 258, column: 14, scope: !130)
!237 = !DILocation(line: 258, column: 20, scope: !130)
!238 = !DILocation(line: 258, column: 24, scope: !130)
!239 = !DILocation(line: 258, column: 22, scope: !130)
!240 = !DILocation(line: 258, column: 16, scope: !130)
!241 = !DILocation(line: 258, column: 12, scope: !130)
!242 = !DILocation(line: 258, column: 30, scope: !130)
!243 = !DILocation(line: 258, column: 36, scope: !130)
!244 = !DILocation(line: 258, column: 40, scope: !130)
!245 = !DILocation(line: 258, column: 38, scope: !130)
!246 = !DILocation(line: 258, column: 32, scope: !130)
!247 = !DILocation(line: 258, column: 28, scope: !130)
!248 = !DILocation(line: 258, column: 46, scope: !130)
!249 = !DILocation(line: 258, column: 52, scope: !130)
!250 = !DILocation(line: 258, column: 56, scope: !130)
!251 = !DILocation(line: 258, column: 60, scope: !130)
!252 = !DILocation(line: 258, column: 58, scope: !130)
!253 = !DILocation(line: 258, column: 48, scope: !130)
!254 = !DILocation(line: 258, column: 44, scope: !130)
!255 = !DILocation(line: 258, column: 7, scope: !130)
!256 = !DILocation(line: 259, column: 16, scope: !130)
!257 = !DILocation(line: 259, column: 14, scope: !130)
!258 = !DILocation(line: 259, column: 21, scope: !130)
!259 = !DILocation(line: 259, column: 26, scope: !130)
!260 = !DILocation(line: 259, column: 32, scope: !130)
!261 = !DILocation(line: 259, column: 24, scope: !130)
!262 = !DILocation(line: 259, column: 18, scope: !130)
!263 = !DILocation(line: 259, column: 7, scope: !130)
!264 = !DILocation(line: 261, column: 23, scope: !130)
!265 = !DILocation(line: 261, column: 17, scope: !130)
!266 = !DILocation(line: 261, column: 15, scope: !130)
!267 = !DILocation(line: 261, column: 7, scope: !130)
!268 = !DILocation(line: 262, column: 24, scope: !130)
!269 = !DILocation(line: 262, column: 16, scope: !130)
!270 = !DILocation(line: 262, column: 28, scope: !130)
!271 = !DILocation(line: 262, column: 26, scope: !130)
!272 = !DILocation(line: 262, column: 8, scope: !130)
!273 = !DILocation(line: 262, column: 6, scope: !130)
!274 = !DILocation(line: 264, column: 9, scope: !130)
!275 = !DILocation(line: 264, column: 12, scope: !130)
!276 = !DILocation(line: 264, column: 7, scope: !130)
!277 = !DILocation(line: 270, column: 11, scope: !130)
!278 = !DILocation(line: 270, column: 13, scope: !130)
!279 = !DILocation(line: 269, column: 4, scope: !130)
!280 = !DILocation(line: 275, column: 4, scope: !130)
