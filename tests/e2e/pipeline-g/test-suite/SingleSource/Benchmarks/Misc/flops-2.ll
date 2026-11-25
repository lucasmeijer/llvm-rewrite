; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/flops-2.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !134 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !149
    #dbg_declare(ptr %2, !139, !DIExpression(), !150)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !149
    #dbg_declare(ptr %3, !140, !DIExpression(), !151)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !149
    #dbg_declare(ptr %4, !141, !DIExpression(), !152)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !149
    #dbg_declare(ptr %5, !142, !DIExpression(), !153)
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !149
    #dbg_declare(ptr %6, !143, !DIExpression(), !154)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !155
    #dbg_declare(ptr %7, !144, !DIExpression(), !156)
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !155
    #dbg_declare(ptr %8, !145, !DIExpression(), !157)
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !158
    #dbg_declare(ptr %9, !146, !DIExpression(), !159)
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !158
    #dbg_declare(ptr %10, !147, !DIExpression(), !160)
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !158
    #dbg_declare(ptr %11, !148, !DIExpression(), !161)
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !162
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !163
  store i64 15625, ptr %7, align 8, !dbg !164, !tbaa !165
  store double 1.000000e+00, ptr @TLimit, align 8, !dbg !167, !tbaa !168
  store i64 512000000, ptr %8, align 8, !dbg !170, !tbaa !165
  store double f0x400921FB54442D18, ptr @piref, align 8, !dbg !171, !tbaa !168
  store double 1.000000e+00, ptr @one, align 8, !dbg !172, !tbaa !168
  store double 2.000000e+00, ptr @two, align 8, !dbg !173, !tbaa !168
  store double 3.000000e+00, ptr @three, align 8, !dbg !174, !tbaa !168
  store double 4.000000e+00, ptr @four, align 8, !dbg !175, !tbaa !168
  store double 5.000000e+00, ptr @five, align 8, !dbg !176, !tbaa !168
  %14 = load double, ptr @one, align 8, !dbg !177, !tbaa !168
  store double %14, ptr @scale, align 8, !dbg !178, !tbaa !168
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !179
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !180
  %17 = load i64, ptr %7, align 8, !dbg !181, !tbaa !165
  %18 = mul nsw i64 %17, 10000, !dbg !182
  store i64 %18, ptr %10, align 8, !dbg !183, !tbaa !165
  %19 = load double, ptr @five, align 8, !dbg !184, !tbaa !168
  %20 = fneg double %19, !dbg !185
  store double %20, ptr %2, align 8, !dbg !186, !tbaa !168
  %21 = load double, ptr @one, align 8, !dbg !187, !tbaa !168
  %22 = fneg double %21, !dbg !188
  store double %22, ptr @sa, align 8, !dbg !189, !tbaa !168
  store i64 1, ptr %9, align 8, !dbg !190, !tbaa !165
  br label %23, !dbg !192

23:                                               ; preds = %33, %0
  %24 = load i64, ptr %9, align 8, !dbg !193, !tbaa !165
  %25 = load i64, ptr %10, align 8, !dbg !195, !tbaa !165
  %26 = icmp sle i64 %24, %25, !dbg !196
  br i1 %26, label %27, label %36, !dbg !197

27:                                               ; preds = %23
  %28 = load double, ptr %2, align 8, !dbg !198, !tbaa !168
  %29 = fneg double %28, !dbg !200
  store double %29, ptr %2, align 8, !dbg !201, !tbaa !168
  %30 = load double, ptr @sa, align 8, !dbg !202, !tbaa !168
  %31 = load double, ptr %2, align 8, !dbg !203, !tbaa !168
  %32 = fadd double %30, %31, !dbg !204
  store double %32, ptr @sa, align 8, !dbg !205, !tbaa !168
  br label %33, !dbg !206

33:                                               ; preds = %27
  %34 = load i64, ptr %9, align 8, !dbg !207, !tbaa !165
  %35 = add nsw i64 %34, 1, !dbg !208
  store i64 %35, ptr %9, align 8, !dbg !209, !tbaa !165
  br label %23, !dbg !210, !llvm.loop !211

36:                                               ; preds = %23
  %37 = load i64, ptr %10, align 8, !dbg !215, !tbaa !165
  %38 = sitofp i64 %37 to double, !dbg !216
  store double %38, ptr @sc, align 8, !dbg !217, !tbaa !168
  %39 = load double, ptr @sa, align 8, !dbg !218, !tbaa !168
  store double %39, ptr %3, align 8, !dbg !219, !tbaa !168
  store double 0.000000e+00, ptr %4, align 8, !dbg !220, !tbaa !168
  store double 0.000000e+00, ptr %5, align 8, !dbg !221, !tbaa !168
  store double 0.000000e+00, ptr %6, align 8, !dbg !222, !tbaa !168
  store i64 1, ptr %9, align 8, !dbg !223, !tbaa !165
  br label %40, !dbg !225

40:                                               ; preds = %68, %36
  %41 = load i64, ptr %9, align 8, !dbg !226, !tbaa !165
  %42 = load i64, ptr %10, align 8, !dbg !228, !tbaa !165
  %43 = icmp sle i64 %41, %42, !dbg !229
  br i1 %43, label %44, label %71, !dbg !230

44:                                               ; preds = %40
  %45 = load double, ptr %2, align 8, !dbg !231, !tbaa !168
  %46 = fneg double %45, !dbg !233
  store double %46, ptr %2, align 8, !dbg !234, !tbaa !168
  %47 = load double, ptr @sa, align 8, !dbg !235, !tbaa !168
  %48 = load double, ptr %2, align 8, !dbg !236, !tbaa !168
  %49 = fadd double %47, %48, !dbg !237
  store double %49, ptr @sa, align 8, !dbg !238, !tbaa !168
  %50 = load double, ptr %3, align 8, !dbg !239, !tbaa !168
  %51 = load double, ptr @two, align 8, !dbg !240, !tbaa !168
  %52 = fadd double %50, %51, !dbg !241
  store double %52, ptr %3, align 8, !dbg !242, !tbaa !168
  %53 = load double, ptr %6, align 8, !dbg !243, !tbaa !168
  %54 = load double, ptr %2, align 8, !dbg !244, !tbaa !168
  %55 = load double, ptr %3, align 8, !dbg !245, !tbaa !168
  %56 = fsub double %54, %55, !dbg !246
  %57 = fadd double %53, %56, !dbg !247
  store double %57, ptr %6, align 8, !dbg !248, !tbaa !168
  %58 = load double, ptr %4, align 8, !dbg !249, !tbaa !168
  %59 = load double, ptr %2, align 8, !dbg !250, !tbaa !168
  %60 = load double, ptr %3, align 8, !dbg !251, !tbaa !168
  %61 = fneg double %59, !dbg !252
  %62 = call double @llvm.fmuladd.f64(double %61, double %60, double %58), !dbg !253
  store double %62, ptr %4, align 8, !dbg !254, !tbaa !168
  %63 = load double, ptr %5, align 8, !dbg !255, !tbaa !168
  %64 = load double, ptr %2, align 8, !dbg !256, !tbaa !168
  %65 = load double, ptr %3, align 8, !dbg !257, !tbaa !168
  %66 = fdiv double %64, %65, !dbg !258
  %67 = fadd double %63, %66, !dbg !259
  store double %67, ptr %5, align 8, !dbg !260, !tbaa !168
  br label %68, !dbg !261

68:                                               ; preds = %44
  %69 = load i64, ptr %9, align 8, !dbg !262, !tbaa !165
  %70 = add nsw i64 %69, 1, !dbg !263
  store i64 %70, ptr %9, align 8, !dbg !264, !tbaa !165
  br label %40, !dbg !265, !llvm.loop !266

71:                                               ; preds = %40
  %72 = load double, ptr @sa, align 8, !dbg !269, !tbaa !168
  %73 = load double, ptr %6, align 8, !dbg !270, !tbaa !168
  %74 = fmul double %72, %73, !dbg !271
  %75 = load double, ptr @sc, align 8, !dbg !272, !tbaa !168
  %76 = fdiv double %74, %75, !dbg !273
  %77 = fptosi double %76 to i64, !dbg !274
  store i64 %77, ptr %10, align 8, !dbg !275, !tbaa !165
  %78 = load double, ptr @four, align 8, !dbg !276, !tbaa !168
  %79 = load double, ptr %5, align 8, !dbg !277, !tbaa !168
  %80 = fmul double %78, %79, !dbg !278
  %81 = load double, ptr @five, align 8, !dbg !279, !tbaa !168
  %82 = fdiv double %80, %81, !dbg !280
  store double %82, ptr @sa, align 8, !dbg !281, !tbaa !168
  %83 = load double, ptr @sa, align 8, !dbg !282, !tbaa !168
  %84 = load double, ptr @five, align 8, !dbg !283, !tbaa !168
  %85 = load double, ptr %4, align 8, !dbg !284, !tbaa !168
  %86 = fdiv double %84, %85, !dbg !285
  %87 = fadd double %83, %86, !dbg !286
  store double %87, ptr @sb, align 8, !dbg !287, !tbaa !168
  store double 3.125000e+01, ptr @sc, align 8, !dbg !288, !tbaa !168
  %88 = load double, ptr @sb, align 8, !dbg !289, !tbaa !168
  %89 = load double, ptr @sc, align 8, !dbg !290, !tbaa !168
  %90 = load double, ptr %4, align 8, !dbg !291, !tbaa !168
  %91 = load double, ptr %4, align 8, !dbg !292, !tbaa !168
  %92 = fmul double %90, %91, !dbg !293
  %93 = load double, ptr %4, align 8, !dbg !294, !tbaa !168
  %94 = fmul double %92, %93, !dbg !295
  %95 = fdiv double %89, %94, !dbg !296
  %96 = fsub double %88, %95, !dbg !297
  store double %96, ptr @piprg, align 8, !dbg !298, !tbaa !168
  %97 = load double, ptr @piprg, align 8, !dbg !299, !tbaa !168
  %98 = load double, ptr @piref, align 8, !dbg !300, !tbaa !168
  %99 = fsub double %97, %98, !dbg !301
  store double %99, ptr @pierr, align 8, !dbg !302, !tbaa !168
  %100 = load double, ptr @pierr, align 8, !dbg !303, !tbaa !168
  %101 = fmul double %100, 1.000000e-30, !dbg !304
  %102 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, double noundef %101, double noundef 0.000000e+00, double noundef 0.000000e+00), !dbg !305
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !306
  ret i32 0, !dbg !307
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !308 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!123, !124, !125, !126, !127}
!llvm.ident = !{!128}
!llvm.errno.tbaa = !{!129}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "A0", scope: !2, file: !3, line: 140, type: !5, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !7, splitDebugInlining: false, nameTableKind: None)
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
!128 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!129 = !{!130, !131, i64 0}
!130 = !{!"__libc_errno", !131, i64 0}
!131 = !{!"int", !132, i64 0}
!132 = !{!"omnipotent char", !133, i64 0}
!133 = !{!"Simple C/C++ TBAA"}
!134 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 173, type: !135, scopeLine: 174, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !138, keyInstructions: true)
!135 = !DISubroutineType(types: !136)
!136 = !{!137}
!137 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!138 = !{!139, !140, !141, !142, !143, !144, !145, !146, !147, !148}
!139 = !DILocalVariable(name: "s", scope: !134, file: !3, line: 179, type: !5)
!140 = !DILocalVariable(name: "u", scope: !134, file: !3, line: 179, type: !5)
!141 = !DILocalVariable(name: "v", scope: !134, file: !3, line: 179, type: !5)
!142 = !DILocalVariable(name: "w", scope: !134, file: !3, line: 179, type: !5)
!143 = !DILocalVariable(name: "x", scope: !134, file: !3, line: 179, type: !5)
!144 = !DILocalVariable(name: "loops", scope: !134, file: !3, line: 182, type: !6)
!145 = !DILocalVariable(name: "NLimit", scope: !134, file: !3, line: 182, type: !6)
!146 = !DILocalVariable(name: "i", scope: !134, file: !3, line: 183, type: !6)
!147 = !DILocalVariable(name: "m", scope: !134, file: !3, line: 183, type: !6)
!148 = !DILocalVariable(name: "n", scope: !134, file: !3, line: 183, type: !6)
!149 = !DILocation(line: 179, column: 4, scope: !134)
!150 = !DILocation(line: 179, column: 11, scope: !134)
!151 = !DILocation(line: 179, column: 13, scope: !134)
!152 = !DILocation(line: 179, column: 15, scope: !134)
!153 = !DILocation(line: 179, column: 17, scope: !134)
!154 = !DILocation(line: 179, column: 19, scope: !134)
!155 = !DILocation(line: 182, column: 4, scope: !134)
!156 = !DILocation(line: 182, column: 9, scope: !134)
!157 = !DILocation(line: 182, column: 16, scope: !134)
!158 = !DILocation(line: 183, column: 4, scope: !134)
!159 = !DILocation(line: 183, column: 18, scope: !134)
!160 = !DILocation(line: 183, column: 21, scope: !134)
!161 = !DILocation(line: 183, column: 24, scope: !134)
!162 = !DILocation(line: 185, column: 4, scope: !134)
!163 = !DILocation(line: 186, column: 4, scope: !134)
!164 = !DILocation(line: 189, column: 10, scope: !134, atomGroup: 1, atomRank: 1)
!165 = !{!166, !166, i64 0}
!166 = !{!"long", !132, i64 0}
!167 = !DILocation(line: 207, column: 11, scope: !134, atomGroup: 2, atomRank: 1)
!168 = !{!169, !169, i64 0}
!169 = !{!"double", !132, i64 0}
!170 = !DILocation(line: 208, column: 11, scope: !134, atomGroup: 3, atomRank: 1)
!171 = !DILocation(line: 210, column: 10, scope: !134, atomGroup: 4, atomRank: 1)
!172 = !DILocation(line: 211, column: 10, scope: !134, atomGroup: 5, atomRank: 1)
!173 = !DILocation(line: 212, column: 10, scope: !134, atomGroup: 6, atomRank: 1)
!174 = !DILocation(line: 213, column: 10, scope: !134, atomGroup: 7, atomRank: 1)
!175 = !DILocation(line: 214, column: 10, scope: !134, atomGroup: 8, atomRank: 1)
!176 = !DILocation(line: 215, column: 10, scope: !134, atomGroup: 9, atomRank: 1)
!177 = !DILocation(line: 216, column: 12, scope: !134, atomGroup: 10, atomRank: 2)
!178 = !DILocation(line: 216, column: 10, scope: !134, atomGroup: 10, atomRank: 1)
!179 = !DILocation(line: 218, column: 4, scope: !134)
!180 = !DILocation(line: 219, column: 4, scope: !134)
!181 = !DILocation(line: 233, column: 8, scope: !134)
!182 = !DILocation(line: 233, column: 13, scope: !134, atomGroup: 11, atomRank: 2)
!183 = !DILocation(line: 233, column: 6, scope: !134, atomGroup: 11, atomRank: 1)
!184 = !DILocation(line: 235, column: 10, scope: !134)
!185 = !DILocation(line: 235, column: 9, scope: !134, atomGroup: 12, atomRank: 2)
!186 = !DILocation(line: 235, column: 7, scope: !134, atomGroup: 12, atomRank: 1)
!187 = !DILocation(line: 236, column: 10, scope: !134)
!188 = !DILocation(line: 236, column: 9, scope: !134, atomGroup: 13, atomRank: 2)
!189 = !DILocation(line: 236, column: 7, scope: !134, atomGroup: 13, atomRank: 1)
!190 = !DILocation(line: 238, column: 12, scope: !191, atomGroup: 14, atomRank: 1)
!191 = distinct !DILexicalBlock(scope: !134, file: !3, line: 238, column: 4)
!192 = !DILocation(line: 238, column: 10, scope: !191)
!193 = !DILocation(line: 238, column: 18, scope: !194)
!194 = distinct !DILexicalBlock(scope: !191, file: !3, line: 238, column: 4)
!195 = !DILocation(line: 238, column: 23, scope: !194)
!196 = !DILocation(line: 238, column: 20, scope: !194, atomGroup: 15, atomRank: 1)
!197 = !DILocation(line: 238, column: 4, scope: !191, atomGroup: 16, atomRank: 1)
!198 = !DILocation(line: 240, column: 10, scope: !199)
!199 = distinct !DILexicalBlock(scope: !194, file: !3, line: 239, column: 4)
!200 = !DILocation(line: 240, column: 9, scope: !199, atomGroup: 17, atomRank: 2)
!201 = !DILocation(line: 240, column: 7, scope: !199, atomGroup: 17, atomRank: 1)
!202 = !DILocation(line: 241, column: 9, scope: !199)
!203 = !DILocation(line: 241, column: 14, scope: !199)
!204 = !DILocation(line: 241, column: 12, scope: !199, atomGroup: 18, atomRank: 2)
!205 = !DILocation(line: 241, column: 7, scope: !199, atomGroup: 18, atomRank: 1)
!206 = !DILocation(line: 242, column: 4, scope: !199, atomGroup: 20, atomRank: 1)
!207 = !DILocation(line: 238, column: 28, scope: !194)
!208 = !DILocation(line: 238, column: 28, scope: !194, atomGroup: 19, atomRank: 2)
!209 = !DILocation(line: 238, column: 28, scope: !194, atomGroup: 19, atomRank: 1)
!210 = !DILocation(line: 238, column: 4, scope: !194)
!211 = distinct !{!211, !212, !213, !214}
!212 = !DILocation(line: 238, column: 4, scope: !191)
!213 = !DILocation(line: 242, column: 4, scope: !191)
!214 = !{!"llvm.loop.mustprogress"}
!215 = !DILocation(line: 244, column: 19, scope: !134, atomGroup: 21, atomRank: 3)
!216 = !DILocation(line: 244, column: 11, scope: !134, atomGroup: 21, atomRank: 2)
!217 = !DILocation(line: 244, column: 9, scope: !134, atomGroup: 21, atomRank: 1)
!218 = !DILocation(line: 246, column: 8, scope: !134, atomGroup: 22, atomRank: 2)
!219 = !DILocation(line: 246, column: 6, scope: !134, atomGroup: 22, atomRank: 1)
!220 = !DILocation(line: 247, column: 6, scope: !134, atomGroup: 23, atomRank: 1)
!221 = !DILocation(line: 248, column: 6, scope: !134, atomGroup: 24, atomRank: 1)
!222 = !DILocation(line: 249, column: 6, scope: !134, atomGroup: 25, atomRank: 1)
!223 = !DILocation(line: 251, column: 12, scope: !224, atomGroup: 26, atomRank: 1)
!224 = distinct !DILexicalBlock(scope: !134, file: !3, line: 251, column: 4)
!225 = !DILocation(line: 251, column: 10, scope: !224)
!226 = !DILocation(line: 251, column: 18, scope: !227)
!227 = distinct !DILexicalBlock(scope: !224, file: !3, line: 251, column: 4)
!228 = !DILocation(line: 251, column: 23, scope: !227)
!229 = !DILocation(line: 251, column: 20, scope: !227, atomGroup: 27, atomRank: 1)
!230 = !DILocation(line: 251, column: 4, scope: !224, atomGroup: 28, atomRank: 1)
!231 = !DILocation(line: 253, column: 10, scope: !232)
!232 = distinct !DILexicalBlock(scope: !227, file: !3, line: 252, column: 4)
!233 = !DILocation(line: 253, column: 9, scope: !232, atomGroup: 29, atomRank: 2)
!234 = !DILocation(line: 253, column: 7, scope: !232, atomGroup: 29, atomRank: 1)
!235 = !DILocation(line: 254, column: 9, scope: !232)
!236 = !DILocation(line: 254, column: 14, scope: !232)
!237 = !DILocation(line: 254, column: 12, scope: !232, atomGroup: 30, atomRank: 2)
!238 = !DILocation(line: 254, column: 7, scope: !232, atomGroup: 30, atomRank: 1)
!239 = !DILocation(line: 255, column: 9, scope: !232)
!240 = !DILocation(line: 255, column: 13, scope: !232)
!241 = !DILocation(line: 255, column: 11, scope: !232, atomGroup: 31, atomRank: 2)
!242 = !DILocation(line: 255, column: 7, scope: !232, atomGroup: 31, atomRank: 1)
!243 = !DILocation(line: 256, column: 9, scope: !232)
!244 = !DILocation(line: 256, column: 13, scope: !232)
!245 = !DILocation(line: 256, column: 17, scope: !232)
!246 = !DILocation(line: 256, column: 15, scope: !232)
!247 = !DILocation(line: 256, column: 11, scope: !232, atomGroup: 32, atomRank: 2)
!248 = !DILocation(line: 256, column: 7, scope: !232, atomGroup: 32, atomRank: 1)
!249 = !DILocation(line: 257, column: 9, scope: !232)
!250 = !DILocation(line: 257, column: 13, scope: !232)
!251 = !DILocation(line: 257, column: 17, scope: !232)
!252 = !DILocation(line: 257, column: 11, scope: !232)
!253 = !DILocation(line: 257, column: 11, scope: !232, atomGroup: 33, atomRank: 2)
!254 = !DILocation(line: 257, column: 7, scope: !232, atomGroup: 33, atomRank: 1)
!255 = !DILocation(line: 258, column: 9, scope: !232)
!256 = !DILocation(line: 258, column: 13, scope: !232)
!257 = !DILocation(line: 258, column: 17, scope: !232)
!258 = !DILocation(line: 258, column: 15, scope: !232)
!259 = !DILocation(line: 258, column: 11, scope: !232, atomGroup: 34, atomRank: 2)
!260 = !DILocation(line: 258, column: 7, scope: !232, atomGroup: 34, atomRank: 1)
!261 = !DILocation(line: 259, column: 4, scope: !232, atomGroup: 36, atomRank: 1)
!262 = !DILocation(line: 251, column: 28, scope: !227)
!263 = !DILocation(line: 251, column: 28, scope: !227, atomGroup: 35, atomRank: 2)
!264 = !DILocation(line: 251, column: 28, scope: !227, atomGroup: 35, atomRank: 1)
!265 = !DILocation(line: 251, column: 4, scope: !227)
!266 = distinct !{!266, !267, !268, !214}
!267 = !DILocation(line: 251, column: 4, scope: !224)
!268 = !DILocation(line: 259, column: 4, scope: !224)
!269 = !DILocation(line: 261, column: 17, scope: !134)
!270 = !DILocation(line: 261, column: 22, scope: !134)
!271 = !DILocation(line: 261, column: 20, scope: !134)
!272 = !DILocation(line: 261, column: 27, scope: !134)
!273 = !DILocation(line: 261, column: 25, scope: !134, atomGroup: 37, atomRank: 3)
!274 = !DILocation(line: 261, column: 9, scope: !134, atomGroup: 37, atomRank: 2)
!275 = !DILocation(line: 261, column: 7, scope: !134, atomGroup: 37, atomRank: 1)
!276 = !DILocation(line: 262, column: 9, scope: !134)
!277 = !DILocation(line: 262, column: 16, scope: !134)
!278 = !DILocation(line: 262, column: 14, scope: !134)
!279 = !DILocation(line: 262, column: 20, scope: !134)
!280 = !DILocation(line: 262, column: 18, scope: !134, atomGroup: 38, atomRank: 2)
!281 = !DILocation(line: 262, column: 7, scope: !134, atomGroup: 38, atomRank: 1)
!282 = !DILocation(line: 263, column: 9, scope: !134)
!283 = !DILocation(line: 263, column: 14, scope: !134)
!284 = !DILocation(line: 263, column: 21, scope: !134)
!285 = !DILocation(line: 263, column: 19, scope: !134)
!286 = !DILocation(line: 263, column: 12, scope: !134, atomGroup: 39, atomRank: 2)
!287 = !DILocation(line: 263, column: 7, scope: !134, atomGroup: 39, atomRank: 1)
!288 = !DILocation(line: 264, column: 7, scope: !134, atomGroup: 40, atomRank: 1)
!289 = !DILocation(line: 265, column: 12, scope: !134)
!290 = !DILocation(line: 265, column: 17, scope: !134)
!291 = !DILocation(line: 265, column: 23, scope: !134)
!292 = !DILocation(line: 265, column: 27, scope: !134)
!293 = !DILocation(line: 265, column: 25, scope: !134)
!294 = !DILocation(line: 265, column: 31, scope: !134)
!295 = !DILocation(line: 265, column: 29, scope: !134)
!296 = !DILocation(line: 265, column: 20, scope: !134)
!297 = !DILocation(line: 265, column: 15, scope: !134, atomGroup: 41, atomRank: 2)
!298 = !DILocation(line: 265, column: 10, scope: !134, atomGroup: 41, atomRank: 1)
!299 = !DILocation(line: 266, column: 12, scope: !134)
!300 = !DILocation(line: 266, column: 20, scope: !134)
!301 = !DILocation(line: 266, column: 18, scope: !134, atomGroup: 42, atomRank: 2)
!302 = !DILocation(line: 266, column: 10, scope: !134, atomGroup: 42, atomRank: 1)
!303 = !DILocation(line: 269, column: 11, scope: !134)
!304 = !DILocation(line: 269, column: 16, scope: !134)
!305 = !DILocation(line: 268, column: 4, scope: !134)
!306 = !DILocation(line: 274, column: 1, scope: !134)
!307 = !DILocation(line: 273, column: 4, scope: !134, atomGroup: 44, atomRank: 1)
!308 = !DISubprogram(name: "printf", scope: !309, file: !309, line: 370, type: !310, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!309 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!310 = !DISubroutineType(types: !311)
!311 = !{!137, !312, null}
!312 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !313)
!313 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !314, size: 64)
!314 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !65)
