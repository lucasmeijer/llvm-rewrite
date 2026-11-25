; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-2.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-2.c"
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
@sb = dso_local global double 0.000000e+00, align 8, !dbg !99
@piprg = dso_local global double 0.000000e+00, align 8, !dbg !117
@pierr = dso_local global double 0.000000e+00, align 8, !dbg !121
@.str.4 = private unnamed_addr constant [36 x i8] c"     2   %13.4lf  %10.4lf  %10.4lf\0A\00", align 1, !dbg !83
@nulltime = dso_local global double 0.000000e+00, align 8, !dbg !85
@TimeArray = dso_local global [3 x double] zeroinitializer, align 16, !dbg !87
@T = dso_local global [36 x double] zeroinitializer, align 16, !dbg !94
@sd = dso_local global double 0.000000e+00, align 8, !dbg !103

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
  %19 = load double, ptr @five, align 8, !dbg !173
  %20 = fneg double %19, !dbg !174
  store double %20, ptr %2, align 8, !dbg !175
  %21 = load double, ptr @one, align 8, !dbg !176
  %22 = fneg double %21, !dbg !177
  store double %22, ptr @sa, align 8, !dbg !178
  store i64 1, ptr %9, align 8, !dbg !179
  br label %23, !dbg !181

23:                                               ; preds = %33, %0
  %24 = load i64, ptr %9, align 8, !dbg !182
  %25 = load i64, ptr %10, align 8, !dbg !184
  %26 = icmp sle i64 %24, %25, !dbg !185
  br i1 %26, label %27, label %36, !dbg !186

27:                                               ; preds = %23
  %28 = load double, ptr %2, align 8, !dbg !187
  %29 = fneg double %28, !dbg !189
  store double %29, ptr %2, align 8, !dbg !190
  %30 = load double, ptr @sa, align 8, !dbg !191
  %31 = load double, ptr %2, align 8, !dbg !192
  %32 = fadd double %30, %31, !dbg !193
  store double %32, ptr @sa, align 8, !dbg !194
  br label %33, !dbg !195

33:                                               ; preds = %27
  %34 = load i64, ptr %9, align 8, !dbg !196
  %35 = add nsw i64 %34, 1, !dbg !196
  store i64 %35, ptr %9, align 8, !dbg !196
  br label %23, !dbg !197, !llvm.loop !198

36:                                               ; preds = %23
  %37 = load i64, ptr %10, align 8, !dbg !201
  %38 = sitofp i64 %37 to double, !dbg !202
  store double %38, ptr @sc, align 8, !dbg !203
  %39 = load double, ptr @sa, align 8, !dbg !204
  store double %39, ptr %3, align 8, !dbg !205
  store double 0.000000e+00, ptr %4, align 8, !dbg !206
  store double 0.000000e+00, ptr %5, align 8, !dbg !207
  store double 0.000000e+00, ptr %6, align 8, !dbg !208
  store i64 1, ptr %9, align 8, !dbg !209
  br label %40, !dbg !211

40:                                               ; preds = %68, %36
  %41 = load i64, ptr %9, align 8, !dbg !212
  %42 = load i64, ptr %10, align 8, !dbg !214
  %43 = icmp sle i64 %41, %42, !dbg !215
  br i1 %43, label %44, label %71, !dbg !216

44:                                               ; preds = %40
  %45 = load double, ptr %2, align 8, !dbg !217
  %46 = fneg double %45, !dbg !219
  store double %46, ptr %2, align 8, !dbg !220
  %47 = load double, ptr @sa, align 8, !dbg !221
  %48 = load double, ptr %2, align 8, !dbg !222
  %49 = fadd double %47, %48, !dbg !223
  store double %49, ptr @sa, align 8, !dbg !224
  %50 = load double, ptr %3, align 8, !dbg !225
  %51 = load double, ptr @two, align 8, !dbg !226
  %52 = fadd double %50, %51, !dbg !227
  store double %52, ptr %3, align 8, !dbg !228
  %53 = load double, ptr %6, align 8, !dbg !229
  %54 = load double, ptr %2, align 8, !dbg !230
  %55 = load double, ptr %3, align 8, !dbg !231
  %56 = fsub double %54, %55, !dbg !232
  %57 = fadd double %53, %56, !dbg !233
  store double %57, ptr %6, align 8, !dbg !234
  %58 = load double, ptr %4, align 8, !dbg !235
  %59 = load double, ptr %2, align 8, !dbg !236
  %60 = load double, ptr %3, align 8, !dbg !237
  %61 = fneg double %59, !dbg !238
  %62 = call double @llvm.fmuladd.f64(double %61, double %60, double %58), !dbg !238
  store double %62, ptr %4, align 8, !dbg !239
  %63 = load double, ptr %5, align 8, !dbg !240
  %64 = load double, ptr %2, align 8, !dbg !241
  %65 = load double, ptr %3, align 8, !dbg !242
  %66 = fdiv double %64, %65, !dbg !243
  %67 = fadd double %63, %66, !dbg !244
  store double %67, ptr %5, align 8, !dbg !245
  br label %68, !dbg !246

68:                                               ; preds = %44
  %69 = load i64, ptr %9, align 8, !dbg !247
  %70 = add nsw i64 %69, 1, !dbg !247
  store i64 %70, ptr %9, align 8, !dbg !247
  br label %40, !dbg !248, !llvm.loop !249

71:                                               ; preds = %40
  %72 = load double, ptr @sa, align 8, !dbg !251
  %73 = load double, ptr %6, align 8, !dbg !252
  %74 = fmul double %72, %73, !dbg !253
  %75 = load double, ptr @sc, align 8, !dbg !254
  %76 = fdiv double %74, %75, !dbg !255
  %77 = fptosi double %76 to i64, !dbg !256
  store i64 %77, ptr %10, align 8, !dbg !257
  %78 = load double, ptr @four, align 8, !dbg !258
  %79 = load double, ptr %5, align 8, !dbg !259
  %80 = fmul double %78, %79, !dbg !260
  %81 = load double, ptr @five, align 8, !dbg !261
  %82 = fdiv double %80, %81, !dbg !262
  store double %82, ptr @sa, align 8, !dbg !263
  %83 = load double, ptr @sa, align 8, !dbg !264
  %84 = load double, ptr @five, align 8, !dbg !265
  %85 = load double, ptr %4, align 8, !dbg !266
  %86 = fdiv double %84, %85, !dbg !267
  %87 = fadd double %83, %86, !dbg !268
  store double %87, ptr @sb, align 8, !dbg !269
  store double 3.125000e+01, ptr @sc, align 8, !dbg !270
  %88 = load double, ptr @sb, align 8, !dbg !271
  %89 = load double, ptr @sc, align 8, !dbg !272
  %90 = load double, ptr %4, align 8, !dbg !273
  %91 = load double, ptr %4, align 8, !dbg !274
  %92 = fmul double %90, %91, !dbg !275
  %93 = load double, ptr %4, align 8, !dbg !276
  %94 = fmul double %92, %93, !dbg !277
  %95 = fdiv double %89, %94, !dbg !278
  %96 = fsub double %88, %95, !dbg !279
  store double %96, ptr @piprg, align 8, !dbg !280
  %97 = load double, ptr @piprg, align 8, !dbg !281
  %98 = load double, ptr @piref, align 8, !dbg !282
  %99 = fsub double %97, %98, !dbg !283
  store double %99, ptr @pierr, align 8, !dbg !284
  %100 = load double, ptr @pierr, align 8, !dbg !285
  %101 = fmul double %100, 1.000000e-30, !dbg !286
  %102 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, double noundef %101, double noundef 0.000000e+00, double noundef 0.000000e+00), !dbg !287
  ret i32 0, !dbg !288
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
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-2.c", directory: ".", checksumkind: CSK_MD5, checksum: "d8034cb729afffb9baa39af1be178545")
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
!84 = distinct !DIGlobalVariable(scope: null, file: !3, line: 268, type: !80, isLocal: true, isDefinition: true)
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
!170 = !DILocation(line: 233, column: 8, scope: !130)
!171 = !DILocation(line: 233, column: 13, scope: !130)
!172 = !DILocation(line: 233, column: 6, scope: !130)
!173 = !DILocation(line: 235, column: 10, scope: !130)
!174 = !DILocation(line: 235, column: 9, scope: !130)
!175 = !DILocation(line: 235, column: 7, scope: !130)
!176 = !DILocation(line: 236, column: 10, scope: !130)
!177 = !DILocation(line: 236, column: 9, scope: !130)
!178 = !DILocation(line: 236, column: 7, scope: !130)
!179 = !DILocation(line: 238, column: 12, scope: !180)
!180 = distinct !DILexicalBlock(scope: !130, file: !3, line: 238, column: 4)
!181 = !DILocation(line: 238, column: 10, scope: !180)
!182 = !DILocation(line: 238, column: 18, scope: !183)
!183 = distinct !DILexicalBlock(scope: !180, file: !3, line: 238, column: 4)
!184 = !DILocation(line: 238, column: 23, scope: !183)
!185 = !DILocation(line: 238, column: 20, scope: !183)
!186 = !DILocation(line: 238, column: 4, scope: !180)
!187 = !DILocation(line: 240, column: 10, scope: !188)
!188 = distinct !DILexicalBlock(scope: !183, file: !3, line: 239, column: 4)
!189 = !DILocation(line: 240, column: 9, scope: !188)
!190 = !DILocation(line: 240, column: 7, scope: !188)
!191 = !DILocation(line: 241, column: 9, scope: !188)
!192 = !DILocation(line: 241, column: 14, scope: !188)
!193 = !DILocation(line: 241, column: 12, scope: !188)
!194 = !DILocation(line: 241, column: 7, scope: !188)
!195 = !DILocation(line: 242, column: 4, scope: !188)
!196 = !DILocation(line: 238, column: 28, scope: !183)
!197 = !DILocation(line: 238, column: 4, scope: !183)
!198 = distinct !{!198, !186, !199, !200}
!199 = !DILocation(line: 242, column: 4, scope: !180)
!200 = !{!"llvm.loop.mustprogress"}
!201 = !DILocation(line: 244, column: 19, scope: !130)
!202 = !DILocation(line: 244, column: 11, scope: !130)
!203 = !DILocation(line: 244, column: 9, scope: !130)
!204 = !DILocation(line: 246, column: 8, scope: !130)
!205 = !DILocation(line: 246, column: 6, scope: !130)
!206 = !DILocation(line: 247, column: 6, scope: !130)
!207 = !DILocation(line: 248, column: 6, scope: !130)
!208 = !DILocation(line: 249, column: 6, scope: !130)
!209 = !DILocation(line: 251, column: 12, scope: !210)
!210 = distinct !DILexicalBlock(scope: !130, file: !3, line: 251, column: 4)
!211 = !DILocation(line: 251, column: 10, scope: !210)
!212 = !DILocation(line: 251, column: 18, scope: !213)
!213 = distinct !DILexicalBlock(scope: !210, file: !3, line: 251, column: 4)
!214 = !DILocation(line: 251, column: 23, scope: !213)
!215 = !DILocation(line: 251, column: 20, scope: !213)
!216 = !DILocation(line: 251, column: 4, scope: !210)
!217 = !DILocation(line: 253, column: 10, scope: !218)
!218 = distinct !DILexicalBlock(scope: !213, file: !3, line: 252, column: 4)
!219 = !DILocation(line: 253, column: 9, scope: !218)
!220 = !DILocation(line: 253, column: 7, scope: !218)
!221 = !DILocation(line: 254, column: 9, scope: !218)
!222 = !DILocation(line: 254, column: 14, scope: !218)
!223 = !DILocation(line: 254, column: 12, scope: !218)
!224 = !DILocation(line: 254, column: 7, scope: !218)
!225 = !DILocation(line: 255, column: 9, scope: !218)
!226 = !DILocation(line: 255, column: 13, scope: !218)
!227 = !DILocation(line: 255, column: 11, scope: !218)
!228 = !DILocation(line: 255, column: 7, scope: !218)
!229 = !DILocation(line: 256, column: 9, scope: !218)
!230 = !DILocation(line: 256, column: 13, scope: !218)
!231 = !DILocation(line: 256, column: 17, scope: !218)
!232 = !DILocation(line: 256, column: 15, scope: !218)
!233 = !DILocation(line: 256, column: 11, scope: !218)
!234 = !DILocation(line: 256, column: 7, scope: !218)
!235 = !DILocation(line: 257, column: 9, scope: !218)
!236 = !DILocation(line: 257, column: 13, scope: !218)
!237 = !DILocation(line: 257, column: 17, scope: !218)
!238 = !DILocation(line: 257, column: 11, scope: !218)
!239 = !DILocation(line: 257, column: 7, scope: !218)
!240 = !DILocation(line: 258, column: 9, scope: !218)
!241 = !DILocation(line: 258, column: 13, scope: !218)
!242 = !DILocation(line: 258, column: 17, scope: !218)
!243 = !DILocation(line: 258, column: 15, scope: !218)
!244 = !DILocation(line: 258, column: 11, scope: !218)
!245 = !DILocation(line: 258, column: 7, scope: !218)
!246 = !DILocation(line: 259, column: 4, scope: !218)
!247 = !DILocation(line: 251, column: 28, scope: !213)
!248 = !DILocation(line: 251, column: 4, scope: !213)
!249 = distinct !{!249, !216, !250, !200}
!250 = !DILocation(line: 259, column: 4, scope: !210)
!251 = !DILocation(line: 261, column: 17, scope: !130)
!252 = !DILocation(line: 261, column: 22, scope: !130)
!253 = !DILocation(line: 261, column: 20, scope: !130)
!254 = !DILocation(line: 261, column: 27, scope: !130)
!255 = !DILocation(line: 261, column: 25, scope: !130)
!256 = !DILocation(line: 261, column: 9, scope: !130)
!257 = !DILocation(line: 261, column: 7, scope: !130)
!258 = !DILocation(line: 262, column: 9, scope: !130)
!259 = !DILocation(line: 262, column: 16, scope: !130)
!260 = !DILocation(line: 262, column: 14, scope: !130)
!261 = !DILocation(line: 262, column: 20, scope: !130)
!262 = !DILocation(line: 262, column: 18, scope: !130)
!263 = !DILocation(line: 262, column: 7, scope: !130)
!264 = !DILocation(line: 263, column: 9, scope: !130)
!265 = !DILocation(line: 263, column: 14, scope: !130)
!266 = !DILocation(line: 263, column: 21, scope: !130)
!267 = !DILocation(line: 263, column: 19, scope: !130)
!268 = !DILocation(line: 263, column: 12, scope: !130)
!269 = !DILocation(line: 263, column: 7, scope: !130)
!270 = !DILocation(line: 264, column: 7, scope: !130)
!271 = !DILocation(line: 265, column: 12, scope: !130)
!272 = !DILocation(line: 265, column: 17, scope: !130)
!273 = !DILocation(line: 265, column: 23, scope: !130)
!274 = !DILocation(line: 265, column: 27, scope: !130)
!275 = !DILocation(line: 265, column: 25, scope: !130)
!276 = !DILocation(line: 265, column: 31, scope: !130)
!277 = !DILocation(line: 265, column: 29, scope: !130)
!278 = !DILocation(line: 265, column: 20, scope: !130)
!279 = !DILocation(line: 265, column: 15, scope: !130)
!280 = !DILocation(line: 265, column: 10, scope: !130)
!281 = !DILocation(line: 266, column: 12, scope: !130)
!282 = !DILocation(line: 266, column: 20, scope: !130)
!283 = !DILocation(line: 266, column: 18, scope: !130)
!284 = !DILocation(line: 266, column: 10, scope: !130)
!285 = !DILocation(line: 269, column: 11, scope: !130)
!286 = !DILocation(line: 269, column: 16, scope: !130)
!287 = !DILocation(line: 268, column: 4, scope: !130)
!288 = !DILocation(line: 273, column: 4, scope: !130)
