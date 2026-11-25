; @source: tests/function/src/abi/many_args.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/many_args.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/many_args.c'
source_filename = "tests/function/src/abi/many_args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local double @mixed20(i32 noundef %0, double noundef %1, i8 noundef signext %2, float noundef %3, i64 noundef %4, double noundef %5, i16 noundef signext %6, float noundef %7, i32 noundef %8, double noundef %9, i64 noundef %10, float noundef %11, i32 noundef %12, double noundef %13, i8 noundef signext %14, double noundef %15, i64 noundef %16, float noundef %17, i32 noundef %18, double noundef %19) #0 !dbg !15 {
  %21 = alloca i32, align 4
  %22 = alloca double, align 8
  %23 = alloca i8, align 1
  %24 = alloca float, align 4
  %25 = alloca i64, align 8
  %26 = alloca double, align 8
  %27 = alloca i16, align 2
  %28 = alloca float, align 4
  %29 = alloca i32, align 4
  %30 = alloca double, align 8
  %31 = alloca i64, align 8
  %32 = alloca float, align 4
  %33 = alloca i32, align 4
  %34 = alloca double, align 8
  %35 = alloca i8, align 1
  %36 = alloca double, align 8
  %37 = alloca i64, align 8
  %38 = alloca float, align 4
  %39 = alloca i32, align 4
  %40 = alloca double, align 8
  store i32 %0, ptr %21, align 4, !tbaa !45
    #dbg_declare(ptr %21, !25, !DIExpression(), !46)
  store double %1, ptr %22, align 8, !tbaa !47
    #dbg_declare(ptr %22, !26, !DIExpression(), !49)
  store i8 %2, ptr %23, align 1, !tbaa !50
    #dbg_declare(ptr %23, !27, !DIExpression(), !51)
  store float %3, ptr %24, align 4, !tbaa !52
    #dbg_declare(ptr %24, !28, !DIExpression(), !54)
  store i64 %4, ptr %25, align 8, !tbaa !55
    #dbg_declare(ptr %25, !29, !DIExpression(), !57)
  store double %5, ptr %26, align 8, !tbaa !47
    #dbg_declare(ptr %26, !30, !DIExpression(), !58)
  store i16 %6, ptr %27, align 2, !tbaa !59
    #dbg_declare(ptr %27, !31, !DIExpression(), !61)
  store float %7, ptr %28, align 4, !tbaa !52
    #dbg_declare(ptr %28, !32, !DIExpression(), !62)
  store i32 %8, ptr %29, align 4, !tbaa !45
    #dbg_declare(ptr %29, !33, !DIExpression(), !63)
  store double %9, ptr %30, align 8, !tbaa !47
    #dbg_declare(ptr %30, !34, !DIExpression(), !64)
  store i64 %10, ptr %31, align 8, !tbaa !55
    #dbg_declare(ptr %31, !35, !DIExpression(), !65)
  store float %11, ptr %32, align 4, !tbaa !52
    #dbg_declare(ptr %32, !36, !DIExpression(), !66)
  store i32 %12, ptr %33, align 4, !tbaa !45
    #dbg_declare(ptr %33, !37, !DIExpression(), !67)
  store double %13, ptr %34, align 8, !tbaa !47
    #dbg_declare(ptr %34, !38, !DIExpression(), !68)
  store i8 %14, ptr %35, align 1, !tbaa !50
    #dbg_declare(ptr %35, !39, !DIExpression(), !69)
  store double %15, ptr %36, align 8, !tbaa !47
    #dbg_declare(ptr %36, !40, !DIExpression(), !70)
  store i64 %16, ptr %37, align 8, !tbaa !55
    #dbg_declare(ptr %37, !41, !DIExpression(), !71)
  store float %17, ptr %38, align 4, !tbaa !52
    #dbg_declare(ptr %38, !42, !DIExpression(), !72)
  store i32 %18, ptr %39, align 4, !tbaa !45
    #dbg_declare(ptr %39, !43, !DIExpression(), !73)
  store double %19, ptr %40, align 8, !tbaa !47
    #dbg_declare(ptr %40, !44, !DIExpression(), !74)
  %41 = load i32, ptr %21, align 4, !dbg !75, !tbaa !45
  %42 = sitofp i32 %41 to double, !dbg !75
  %43 = load double, ptr %22, align 8, !dbg !76, !tbaa !47
  %44 = call double @llvm.fmuladd.f64(double %43, double 2.000000e+00, double %42), !dbg !77
  %45 = load i8, ptr %23, align 1, !dbg !78, !tbaa !50
  %46 = sext i8 %45 to i32, !dbg !78
  %47 = mul nsw i32 %46, 3, !dbg !79
  %48 = sitofp i32 %47 to double, !dbg !78
  %49 = fadd double %44, %48, !dbg !80
  %50 = load float, ptr %24, align 4, !dbg !81, !tbaa !52
  %51 = fmul float %50, 4.000000e+00, !dbg !82
  %52 = fpext float %51 to double, !dbg !81
  %53 = fadd double %49, %52, !dbg !83
  %54 = load i64, ptr %25, align 8, !dbg !84, !tbaa !55
  %55 = mul nsw i64 %54, 5, !dbg !85
  %56 = sitofp i64 %55 to double, !dbg !84
  %57 = fadd double %53, %56, !dbg !86
  %58 = load double, ptr %26, align 8, !dbg !87, !tbaa !47
  %59 = call double @llvm.fmuladd.f64(double %58, double 6.000000e+00, double %57), !dbg !88
  %60 = load i16, ptr %27, align 2, !dbg !89, !tbaa !59
  %61 = sext i16 %60 to i32, !dbg !89
  %62 = mul nsw i32 %61, 7, !dbg !90
  %63 = sitofp i32 %62 to double, !dbg !89
  %64 = fadd double %59, %63, !dbg !91
  %65 = load float, ptr %28, align 4, !dbg !92, !tbaa !52
  %66 = fmul float %65, 8.000000e+00, !dbg !93
  %67 = fpext float %66 to double, !dbg !92
  %68 = fadd double %64, %67, !dbg !94
  %69 = load i32, ptr %29, align 4, !dbg !95, !tbaa !45
  %70 = mul nsw i32 %69, 9, !dbg !96
  %71 = sitofp i32 %70 to double, !dbg !95
  %72 = fadd double %68, %71, !dbg !97
  %73 = load double, ptr %30, align 8, !dbg !98, !tbaa !47
  %74 = call double @llvm.fmuladd.f64(double %73, double 1.000000e+01, double %72), !dbg !99
  %75 = load i64, ptr %31, align 8, !dbg !100, !tbaa !55
  %76 = mul nsw i64 %75, 11, !dbg !101
  %77 = sitofp i64 %76 to double, !dbg !100
  %78 = fadd double %74, %77, !dbg !102
  %79 = load float, ptr %32, align 4, !dbg !103, !tbaa !52
  %80 = fmul float %79, 1.200000e+01, !dbg !104
  %81 = fpext float %80 to double, !dbg !103
  %82 = fadd double %78, %81, !dbg !105
  %83 = load i32, ptr %33, align 4, !dbg !106, !tbaa !45
  %84 = mul nsw i32 %83, 13, !dbg !107
  %85 = sitofp i32 %84 to double, !dbg !106
  %86 = fadd double %82, %85, !dbg !108
  %87 = load double, ptr %34, align 8, !dbg !109, !tbaa !47
  %88 = call double @llvm.fmuladd.f64(double %87, double 1.400000e+01, double %86), !dbg !110
  %89 = load i8, ptr %35, align 1, !dbg !111, !tbaa !50
  %90 = sext i8 %89 to i32, !dbg !111
  %91 = mul nsw i32 %90, 15, !dbg !112
  %92 = sitofp i32 %91 to double, !dbg !111
  %93 = fadd double %88, %92, !dbg !113
  %94 = load double, ptr %36, align 8, !dbg !114, !tbaa !47
  %95 = call double @llvm.fmuladd.f64(double %94, double 1.600000e+01, double %93), !dbg !115
  %96 = load i64, ptr %37, align 8, !dbg !116, !tbaa !55
  %97 = mul nsw i64 %96, 17, !dbg !117
  %98 = sitofp i64 %97 to double, !dbg !116
  %99 = fadd double %95, %98, !dbg !118
  %100 = load float, ptr %38, align 4, !dbg !119, !tbaa !52
  %101 = fmul float %100, 1.800000e+01, !dbg !120
  %102 = fpext float %101 to double, !dbg !119
  %103 = fadd double %99, %102, !dbg !121
  %104 = load i32, ptr %39, align 4, !dbg !122, !tbaa !45
  %105 = mul nsw i32 %104, 19, !dbg !123
  %106 = sitofp i32 %105 to double, !dbg !122
  %107 = fadd double %103, %106, !dbg !124
  %108 = load double, ptr %40, align 8, !dbg !125, !tbaa !47
  %109 = call double @llvm.fmuladd.f64(double %108, double 2.000000e+01, double %107), !dbg !126
  ret double %109, !dbg !127
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: nounwind uwtable
define dso_local i64 @ints12(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7, i64 noundef %8, i64 noundef %9, i64 noundef %10, i64 noundef %11) #0 !dbg !128 {
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca i64, align 8
  %20 = alloca i64, align 8
  %21 = alloca i64, align 8
  %22 = alloca i64, align 8
  %23 = alloca i64, align 8
  %24 = alloca i64, align 8
  store i64 %0, ptr %13, align 8, !tbaa !55
    #dbg_declare(ptr %13, !132, !DIExpression(), !144)
  store i64 %1, ptr %14, align 8, !tbaa !55
    #dbg_declare(ptr %14, !133, !DIExpression(), !145)
  store i64 %2, ptr %15, align 8, !tbaa !55
    #dbg_declare(ptr %15, !134, !DIExpression(), !146)
  store i64 %3, ptr %16, align 8, !tbaa !55
    #dbg_declare(ptr %16, !135, !DIExpression(), !147)
  store i64 %4, ptr %17, align 8, !tbaa !55
    #dbg_declare(ptr %17, !136, !DIExpression(), !148)
  store i64 %5, ptr %18, align 8, !tbaa !55
    #dbg_declare(ptr %18, !137, !DIExpression(), !149)
  store i64 %6, ptr %19, align 8, !tbaa !55
    #dbg_declare(ptr %19, !138, !DIExpression(), !150)
  store i64 %7, ptr %20, align 8, !tbaa !55
    #dbg_declare(ptr %20, !139, !DIExpression(), !151)
  store i64 %8, ptr %21, align 8, !tbaa !55
    #dbg_declare(ptr %21, !140, !DIExpression(), !152)
  store i64 %9, ptr %22, align 8, !tbaa !55
    #dbg_declare(ptr %22, !141, !DIExpression(), !153)
  store i64 %10, ptr %23, align 8, !tbaa !55
    #dbg_declare(ptr %23, !142, !DIExpression(), !154)
  store i64 %11, ptr %24, align 8, !tbaa !55
    #dbg_declare(ptr %24, !143, !DIExpression(), !155)
  %25 = load i64, ptr %13, align 8, !dbg !156, !tbaa !55
  %26 = load i64, ptr %14, align 8, !dbg !157, !tbaa !55
  %27 = sub nsw i64 %25, %26, !dbg !158
  %28 = load i64, ptr %15, align 8, !dbg !159, !tbaa !55
  %29 = add nsw i64 %27, %28, !dbg !160
  %30 = load i64, ptr %16, align 8, !dbg !161, !tbaa !55
  %31 = sub nsw i64 %29, %30, !dbg !162
  %32 = load i64, ptr %17, align 8, !dbg !163, !tbaa !55
  %33 = add nsw i64 %31, %32, !dbg !164
  %34 = load i64, ptr %18, align 8, !dbg !165, !tbaa !55
  %35 = sub nsw i64 %33, %34, !dbg !166
  %36 = load i64, ptr %19, align 8, !dbg !167, !tbaa !55
  %37 = add nsw i64 %35, %36, !dbg !168
  %38 = load i64, ptr %20, align 8, !dbg !169, !tbaa !55
  %39 = sub nsw i64 %37, %38, !dbg !170
  %40 = load i64, ptr %21, align 8, !dbg !171, !tbaa !55
  %41 = add nsw i64 %39, %40, !dbg !172
  %42 = load i64, ptr %22, align 8, !dbg !173, !tbaa !55
  %43 = sub nsw i64 %41, %42, !dbg !174
  %44 = load i64, ptr %23, align 8, !dbg !175, !tbaa !55
  %45 = add nsw i64 %43, %44, !dbg !176
  %46 = load i64, ptr %24, align 8, !dbg !177, !tbaa !55
  %47 = mul nsw i64 %46, 3, !dbg !178
  %48 = sub nsw i64 %45, %47, !dbg !179
  ret i64 %48, !dbg !180
}

; Function Attrs: nounwind uwtable
define dso_local float @floats10(float noundef %0, float noundef %1, float noundef %2, float noundef %3, float noundef %4, float noundef %5, float noundef %6, float noundef %7, float noundef %8, float noundef %9) #0 !dbg !181 {
  %11 = alloca float, align 4
  %12 = alloca float, align 4
  %13 = alloca float, align 4
  %14 = alloca float, align 4
  %15 = alloca float, align 4
  %16 = alloca float, align 4
  %17 = alloca float, align 4
  %18 = alloca float, align 4
  %19 = alloca float, align 4
  %20 = alloca float, align 4
  store float %0, ptr %11, align 4, !tbaa !52
    #dbg_declare(ptr %11, !185, !DIExpression(), !195)
  store float %1, ptr %12, align 4, !tbaa !52
    #dbg_declare(ptr %12, !186, !DIExpression(), !196)
  store float %2, ptr %13, align 4, !tbaa !52
    #dbg_declare(ptr %13, !187, !DIExpression(), !197)
  store float %3, ptr %14, align 4, !tbaa !52
    #dbg_declare(ptr %14, !188, !DIExpression(), !198)
  store float %4, ptr %15, align 4, !tbaa !52
    #dbg_declare(ptr %15, !189, !DIExpression(), !199)
  store float %5, ptr %16, align 4, !tbaa !52
    #dbg_declare(ptr %16, !190, !DIExpression(), !200)
  store float %6, ptr %17, align 4, !tbaa !52
    #dbg_declare(ptr %17, !191, !DIExpression(), !201)
  store float %7, ptr %18, align 4, !tbaa !52
    #dbg_declare(ptr %18, !192, !DIExpression(), !202)
  store float %8, ptr %19, align 4, !tbaa !52
    #dbg_declare(ptr %19, !193, !DIExpression(), !203)
  store float %9, ptr %20, align 4, !tbaa !52
    #dbg_declare(ptr %20, !194, !DIExpression(), !204)
  %21 = load float, ptr %11, align 4, !dbg !205, !tbaa !52
  %22 = load float, ptr %12, align 4, !dbg !206, !tbaa !52
  %23 = fadd float %21, %22, !dbg !207
  %24 = load float, ptr %13, align 4, !dbg !208, !tbaa !52
  %25 = fsub float %23, %24, !dbg !209
  %26 = load float, ptr %14, align 4, !dbg !210, !tbaa !52
  %27 = fadd float %25, %26, !dbg !211
  %28 = load float, ptr %15, align 4, !dbg !212, !tbaa !52
  %29 = fsub float %27, %28, !dbg !213
  %30 = load float, ptr %16, align 4, !dbg !214, !tbaa !52
  %31 = fadd float %29, %30, !dbg !215
  %32 = load float, ptr %17, align 4, !dbg !216, !tbaa !52
  %33 = fsub float %31, %32, !dbg !217
  %34 = load float, ptr %18, align 4, !dbg !218, !tbaa !52
  %35 = fadd float %33, %34, !dbg !219
  %36 = load float, ptr %19, align 4, !dbg !220, !tbaa !52
  %37 = fsub float %35, %36, !dbg !221
  %38 = load float, ptr %20, align 4, !dbg !222, !tbaa !52
  %39 = call float @llvm.fmuladd.f32(float %38, float 5.000000e-01, float %37), !dbg !223
  ret float %39, !dbg !224
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #1

; Function Attrs: nounwind uwtable
define dso_local zeroext i8 @small_args(i8 noundef zeroext %0, i8 noundef signext %1, i16 noundef zeroext %2, i16 noundef signext %3, i1 noundef zeroext %4) #0 !dbg !225 {
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = alloca i16, align 2
  %9 = alloca i16, align 2
  %10 = alloca i8, align 1
  store i8 %0, ptr %6, align 1, !tbaa !50
    #dbg_declare(ptr %6, !232, !DIExpression(), !237)
  store i8 %1, ptr %7, align 1, !tbaa !50
    #dbg_declare(ptr %7, !233, !DIExpression(), !238)
  store i16 %2, ptr %8, align 2, !tbaa !59
    #dbg_declare(ptr %8, !234, !DIExpression(), !239)
  store i16 %3, ptr %9, align 2, !tbaa !59
    #dbg_declare(ptr %9, !235, !DIExpression(), !240)
  %11 = zext i1 %4 to i8
  store i8 %11, ptr %10, align 1, !tbaa !241
    #dbg_declare(ptr %10, !236, !DIExpression(), !243)
  %12 = load i8, ptr %6, align 1, !dbg !244, !tbaa !50
  %13 = zext i8 %12 to i32, !dbg !244
  %14 = load i8, ptr %7, align 1, !dbg !245, !tbaa !50
  %15 = sext i8 %14 to i32, !dbg !245
  %16 = add nsw i32 %13, %15, !dbg !246
  %17 = load i16, ptr %8, align 2, !dbg !247, !tbaa !59
  %18 = zext i16 %17 to i32, !dbg !247
  %19 = add nsw i32 %16, %18, !dbg !248
  %20 = load i16, ptr %9, align 2, !dbg !249, !tbaa !59
  %21 = sext i16 %20 to i32, !dbg !249
  %22 = add nsw i32 %19, %21, !dbg !250
  %23 = load i8, ptr %10, align 1, !dbg !251, !tbaa !241, !range !252, !noundef !253
  %24 = trunc i8 %23 to i1, !dbg !251
  %25 = zext i1 %24 to i32, !dbg !251
  %26 = add nsw i32 %22, %25, !dbg !254
  %27 = trunc i32 %26 to i8, !dbg !255
  ret i8 %27, !dbg !256
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!llvm.errno.tbaa = !{!10}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/many_args.c", directory: ".", checksumkind: CSK_MD5, checksum: "3551495d77f1063c10b66103bab390de")
!2 = !{!3}
!3 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!4 = !{i32 7, !"Dwarf Version", i32 5}
!5 = !{i32 2, !"Debug Info Version", i32 3}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"PIE Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!10 = !{!11, !12, i64 0}
!11 = !{!"__libc_errno", !12, i64 0}
!12 = !{!"int", !13, i64 0}
!13 = !{!"omnipotent char", !14, i64 0}
!14 = !{!"Simple C/C++ TBAA"}
!15 = distinct !DISubprogram(name: "mixed20", scope: !1, file: !1, line: 1, type: !16, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !24, keyInstructions: true)
!16 = !DISubroutineType(types: !17)
!17 = !{!18, !19, !18, !20, !21, !22, !18, !23, !21, !19, !18, !22, !21, !19, !18, !20, !18, !22, !21, !19, !18}
!18 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!21 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!22 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!23 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!24 = !{!25, !26, !27, !28, !29, !30, !31, !32, !33, !34, !35, !36, !37, !38, !39, !40, !41, !42, !43, !44}
!25 = !DILocalVariable(name: "a", arg: 1, scope: !15, file: !1, line: 1, type: !19)
!26 = !DILocalVariable(name: "b", arg: 2, scope: !15, file: !1, line: 1, type: !18)
!27 = !DILocalVariable(name: "c", arg: 3, scope: !15, file: !1, line: 1, type: !20)
!28 = !DILocalVariable(name: "d", arg: 4, scope: !15, file: !1, line: 1, type: !21)
!29 = !DILocalVariable(name: "e", arg: 5, scope: !15, file: !1, line: 1, type: !22)
!30 = !DILocalVariable(name: "f", arg: 6, scope: !15, file: !1, line: 1, type: !18)
!31 = !DILocalVariable(name: "g", arg: 7, scope: !15, file: !1, line: 1, type: !23)
!32 = !DILocalVariable(name: "h", arg: 8, scope: !15, file: !1, line: 1, type: !21)
!33 = !DILocalVariable(name: "i", arg: 9, scope: !15, file: !1, line: 1, type: !19)
!34 = !DILocalVariable(name: "j", arg: 10, scope: !15, file: !1, line: 1, type: !18)
!35 = !DILocalVariable(name: "k", arg: 11, scope: !15, file: !1, line: 2, type: !22)
!36 = !DILocalVariable(name: "l", arg: 12, scope: !15, file: !1, line: 2, type: !21)
!37 = !DILocalVariable(name: "m", arg: 13, scope: !15, file: !1, line: 2, type: !19)
!38 = !DILocalVariable(name: "n", arg: 14, scope: !15, file: !1, line: 2, type: !18)
!39 = !DILocalVariable(name: "o", arg: 15, scope: !15, file: !1, line: 2, type: !20)
!40 = !DILocalVariable(name: "p", arg: 16, scope: !15, file: !1, line: 2, type: !18)
!41 = !DILocalVariable(name: "q", arg: 17, scope: !15, file: !1, line: 2, type: !22)
!42 = !DILocalVariable(name: "r", arg: 18, scope: !15, file: !1, line: 2, type: !21)
!43 = !DILocalVariable(name: "s", arg: 19, scope: !15, file: !1, line: 2, type: !19)
!44 = !DILocalVariable(name: "t", arg: 20, scope: !15, file: !1, line: 2, type: !18)
!45 = !{!12, !12, i64 0}
!46 = !DILocation(line: 1, column: 20, scope: !15)
!47 = !{!48, !48, i64 0}
!48 = !{!"double", !13, i64 0}
!49 = !DILocation(line: 1, column: 30, scope: !15)
!50 = !{!13, !13, i64 0}
!51 = !DILocation(line: 1, column: 38, scope: !15)
!52 = !{!53, !53, i64 0}
!53 = !{!"float", !13, i64 0}
!54 = !DILocation(line: 1, column: 47, scope: !15)
!55 = !{!56, !56, i64 0}
!56 = !{!"long", !13, i64 0}
!57 = !DILocation(line: 1, column: 55, scope: !15)
!58 = !DILocation(line: 1, column: 65, scope: !15)
!59 = !{!60, !60, i64 0}
!60 = !{!"short", !13, i64 0}
!61 = !DILocation(line: 1, column: 74, scope: !15)
!62 = !DILocation(line: 1, column: 83, scope: !15)
!63 = !DILocation(line: 1, column: 90, scope: !15)
!64 = !DILocation(line: 1, column: 100, scope: !15)
!65 = !DILocation(line: 2, column: 21, scope: !15)
!66 = !DILocation(line: 2, column: 30, scope: !15)
!67 = !DILocation(line: 2, column: 37, scope: !15)
!68 = !DILocation(line: 2, column: 47, scope: !15)
!69 = !DILocation(line: 2, column: 55, scope: !15)
!70 = !DILocation(line: 2, column: 65, scope: !15)
!71 = !DILocation(line: 2, column: 73, scope: !15)
!72 = !DILocation(line: 2, column: 82, scope: !15)
!73 = !DILocation(line: 2, column: 89, scope: !15)
!74 = !DILocation(line: 2, column: 99, scope: !15)
!75 = !DILocation(line: 3, column: 10, scope: !15)
!76 = !DILocation(line: 3, column: 14, scope: !15)
!77 = !DILocation(line: 3, column: 12, scope: !15)
!78 = !DILocation(line: 3, column: 22, scope: !15)
!79 = !DILocation(line: 3, column: 24, scope: !15)
!80 = !DILocation(line: 3, column: 20, scope: !15)
!81 = !DILocation(line: 3, column: 30, scope: !15)
!82 = !DILocation(line: 3, column: 32, scope: !15)
!83 = !DILocation(line: 3, column: 28, scope: !15)
!84 = !DILocation(line: 3, column: 38, scope: !15)
!85 = !DILocation(line: 3, column: 40, scope: !15)
!86 = !DILocation(line: 3, column: 36, scope: !15)
!87 = !DILocation(line: 3, column: 46, scope: !15)
!88 = !DILocation(line: 3, column: 44, scope: !15)
!89 = !DILocation(line: 3, column: 54, scope: !15)
!90 = !DILocation(line: 3, column: 56, scope: !15)
!91 = !DILocation(line: 3, column: 52, scope: !15)
!92 = !DILocation(line: 3, column: 62, scope: !15)
!93 = !DILocation(line: 3, column: 64, scope: !15)
!94 = !DILocation(line: 3, column: 60, scope: !15)
!95 = !DILocation(line: 3, column: 70, scope: !15)
!96 = !DILocation(line: 3, column: 72, scope: !15)
!97 = !DILocation(line: 3, column: 68, scope: !15)
!98 = !DILocation(line: 3, column: 78, scope: !15)
!99 = !DILocation(line: 3, column: 76, scope: !15)
!100 = !DILocation(line: 3, column: 87, scope: !15)
!101 = !DILocation(line: 3, column: 89, scope: !15)
!102 = !DILocation(line: 3, column: 85, scope: !15)
!103 = !DILocation(line: 3, column: 96, scope: !15)
!104 = !DILocation(line: 3, column: 98, scope: !15)
!105 = !DILocation(line: 3, column: 94, scope: !15)
!106 = !DILocation(line: 3, column: 105, scope: !15)
!107 = !DILocation(line: 3, column: 107, scope: !15)
!108 = !DILocation(line: 3, column: 103, scope: !15)
!109 = !DILocation(line: 4, column: 10, scope: !15)
!110 = !DILocation(line: 3, column: 112, scope: !15)
!111 = !DILocation(line: 4, column: 19, scope: !15)
!112 = !DILocation(line: 4, column: 21, scope: !15)
!113 = !DILocation(line: 4, column: 17, scope: !15)
!114 = !DILocation(line: 4, column: 28, scope: !15)
!115 = !DILocation(line: 4, column: 26, scope: !15)
!116 = !DILocation(line: 4, column: 37, scope: !15)
!117 = !DILocation(line: 4, column: 39, scope: !15)
!118 = !DILocation(line: 4, column: 35, scope: !15)
!119 = !DILocation(line: 4, column: 46, scope: !15)
!120 = !DILocation(line: 4, column: 48, scope: !15)
!121 = !DILocation(line: 4, column: 44, scope: !15)
!122 = !DILocation(line: 4, column: 55, scope: !15)
!123 = !DILocation(line: 4, column: 57, scope: !15)
!124 = !DILocation(line: 4, column: 53, scope: !15)
!125 = !DILocation(line: 4, column: 64, scope: !15)
!126 = !DILocation(line: 4, column: 62, scope: !15, atomGroup: 1, atomRank: 2)
!127 = !DILocation(line: 3, column: 3, scope: !15, atomGroup: 1, atomRank: 1)
!128 = distinct !DISubprogram(name: "ints12", scope: !1, file: !1, line: 6, type: !129, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !131, keyInstructions: true)
!129 = !DISubroutineType(types: !130)
!130 = !{!22, !22, !22, !22, !22, !22, !22, !22, !22, !22, !22, !22, !22}
!131 = !{!132, !133, !134, !135, !136, !137, !138, !139, !140, !141, !142, !143}
!132 = !DILocalVariable(name: "a", arg: 1, scope: !128, file: !1, line: 6, type: !22)
!133 = !DILocalVariable(name: "b", arg: 2, scope: !128, file: !1, line: 6, type: !22)
!134 = !DILocalVariable(name: "c", arg: 3, scope: !128, file: !1, line: 6, type: !22)
!135 = !DILocalVariable(name: "d", arg: 4, scope: !128, file: !1, line: 6, type: !22)
!136 = !DILocalVariable(name: "e", arg: 5, scope: !128, file: !1, line: 6, type: !22)
!137 = !DILocalVariable(name: "f", arg: 6, scope: !128, file: !1, line: 6, type: !22)
!138 = !DILocalVariable(name: "g", arg: 7, scope: !128, file: !1, line: 6, type: !22)
!139 = !DILocalVariable(name: "h", arg: 8, scope: !128, file: !1, line: 6, type: !22)
!140 = !DILocalVariable(name: "i", arg: 9, scope: !128, file: !1, line: 6, type: !22)
!141 = !DILocalVariable(name: "j", arg: 10, scope: !128, file: !1, line: 6, type: !22)
!142 = !DILocalVariable(name: "k", arg: 11, scope: !128, file: !1, line: 6, type: !22)
!143 = !DILocalVariable(name: "l", arg: 12, scope: !128, file: !1, line: 6, type: !22)
!144 = !DILocation(line: 6, column: 18, scope: !128)
!145 = !DILocation(line: 6, column: 26, scope: !128)
!146 = !DILocation(line: 6, column: 34, scope: !128)
!147 = !DILocation(line: 6, column: 42, scope: !128)
!148 = !DILocation(line: 6, column: 50, scope: !128)
!149 = !DILocation(line: 6, column: 58, scope: !128)
!150 = !DILocation(line: 6, column: 66, scope: !128)
!151 = !DILocation(line: 6, column: 74, scope: !128)
!152 = !DILocation(line: 6, column: 82, scope: !128)
!153 = !DILocation(line: 6, column: 90, scope: !128)
!154 = !DILocation(line: 6, column: 98, scope: !128)
!155 = !DILocation(line: 6, column: 106, scope: !128)
!156 = !DILocation(line: 7, column: 10, scope: !128)
!157 = !DILocation(line: 7, column: 14, scope: !128)
!158 = !DILocation(line: 7, column: 12, scope: !128)
!159 = !DILocation(line: 7, column: 18, scope: !128)
!160 = !DILocation(line: 7, column: 16, scope: !128)
!161 = !DILocation(line: 7, column: 22, scope: !128)
!162 = !DILocation(line: 7, column: 20, scope: !128)
!163 = !DILocation(line: 7, column: 26, scope: !128)
!164 = !DILocation(line: 7, column: 24, scope: !128)
!165 = !DILocation(line: 7, column: 30, scope: !128)
!166 = !DILocation(line: 7, column: 28, scope: !128)
!167 = !DILocation(line: 7, column: 34, scope: !128)
!168 = !DILocation(line: 7, column: 32, scope: !128)
!169 = !DILocation(line: 7, column: 38, scope: !128)
!170 = !DILocation(line: 7, column: 36, scope: !128)
!171 = !DILocation(line: 7, column: 42, scope: !128)
!172 = !DILocation(line: 7, column: 40, scope: !128)
!173 = !DILocation(line: 7, column: 46, scope: !128)
!174 = !DILocation(line: 7, column: 44, scope: !128)
!175 = !DILocation(line: 7, column: 50, scope: !128)
!176 = !DILocation(line: 7, column: 48, scope: !128)
!177 = !DILocation(line: 7, column: 54, scope: !128)
!178 = !DILocation(line: 7, column: 56, scope: !128)
!179 = !DILocation(line: 7, column: 52, scope: !128, atomGroup: 1, atomRank: 2)
!180 = !DILocation(line: 7, column: 3, scope: !128, atomGroup: 1, atomRank: 1)
!181 = distinct !DISubprogram(name: "floats10", scope: !1, file: !1, line: 9, type: !182, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !184, keyInstructions: true)
!182 = !DISubroutineType(types: !183)
!183 = !{!21, !21, !21, !21, !21, !21, !21, !21, !21, !21, !21}
!184 = !{!185, !186, !187, !188, !189, !190, !191, !192, !193, !194}
!185 = !DILocalVariable(name: "a", arg: 1, scope: !181, file: !1, line: 9, type: !21)
!186 = !DILocalVariable(name: "b", arg: 2, scope: !181, file: !1, line: 9, type: !21)
!187 = !DILocalVariable(name: "c", arg: 3, scope: !181, file: !1, line: 9, type: !21)
!188 = !DILocalVariable(name: "d", arg: 4, scope: !181, file: !1, line: 9, type: !21)
!189 = !DILocalVariable(name: "e", arg: 5, scope: !181, file: !1, line: 9, type: !21)
!190 = !DILocalVariable(name: "f", arg: 6, scope: !181, file: !1, line: 9, type: !21)
!191 = !DILocalVariable(name: "g", arg: 7, scope: !181, file: !1, line: 9, type: !21)
!192 = !DILocalVariable(name: "h", arg: 8, scope: !181, file: !1, line: 9, type: !21)
!193 = !DILocalVariable(name: "i", arg: 9, scope: !181, file: !1, line: 9, type: !21)
!194 = !DILocalVariable(name: "j", arg: 10, scope: !181, file: !1, line: 9, type: !21)
!195 = !DILocation(line: 9, column: 22, scope: !181)
!196 = !DILocation(line: 9, column: 31, scope: !181)
!197 = !DILocation(line: 9, column: 40, scope: !181)
!198 = !DILocation(line: 9, column: 49, scope: !181)
!199 = !DILocation(line: 9, column: 58, scope: !181)
!200 = !DILocation(line: 9, column: 67, scope: !181)
!201 = !DILocation(line: 9, column: 76, scope: !181)
!202 = !DILocation(line: 9, column: 85, scope: !181)
!203 = !DILocation(line: 9, column: 94, scope: !181)
!204 = !DILocation(line: 9, column: 103, scope: !181)
!205 = !DILocation(line: 10, column: 10, scope: !181)
!206 = !DILocation(line: 10, column: 14, scope: !181)
!207 = !DILocation(line: 10, column: 12, scope: !181)
!208 = !DILocation(line: 10, column: 18, scope: !181)
!209 = !DILocation(line: 10, column: 16, scope: !181)
!210 = !DILocation(line: 10, column: 22, scope: !181)
!211 = !DILocation(line: 10, column: 20, scope: !181)
!212 = !DILocation(line: 10, column: 26, scope: !181)
!213 = !DILocation(line: 10, column: 24, scope: !181)
!214 = !DILocation(line: 10, column: 30, scope: !181)
!215 = !DILocation(line: 10, column: 28, scope: !181)
!216 = !DILocation(line: 10, column: 34, scope: !181)
!217 = !DILocation(line: 10, column: 32, scope: !181)
!218 = !DILocation(line: 10, column: 38, scope: !181)
!219 = !DILocation(line: 10, column: 36, scope: !181)
!220 = !DILocation(line: 10, column: 42, scope: !181)
!221 = !DILocation(line: 10, column: 40, scope: !181)
!222 = !DILocation(line: 10, column: 46, scope: !181)
!223 = !DILocation(line: 10, column: 44, scope: !181, atomGroup: 1, atomRank: 2)
!224 = !DILocation(line: 10, column: 3, scope: !181, atomGroup: 1, atomRank: 1)
!225 = distinct !DISubprogram(name: "small_args", scope: !1, file: !1, line: 12, type: !226, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !231, keyInstructions: true)
!226 = !DISubroutineType(types: !227)
!227 = !{!3, !3, !228, !229, !23, !230}
!228 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!229 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!230 = !DIBasicType(name: "_Bool", size: 8, encoding: DW_ATE_boolean)
!231 = !{!232, !233, !234, !235, !236}
!232 = !DILocalVariable(name: "a", arg: 1, scope: !225, file: !1, line: 12, type: !3)
!233 = !DILocalVariable(name: "b", arg: 2, scope: !225, file: !1, line: 12, type: !228)
!234 = !DILocalVariable(name: "c", arg: 3, scope: !225, file: !1, line: 12, type: !229)
!235 = !DILocalVariable(name: "d", arg: 4, scope: !225, file: !1, line: 12, type: !23)
!236 = !DILocalVariable(name: "e", arg: 5, scope: !225, file: !1, line: 12, type: !230)
!237 = !DILocation(line: 12, column: 40, scope: !225)
!238 = !DILocation(line: 12, column: 55, scope: !225)
!239 = !DILocation(line: 12, column: 73, scope: !225)
!240 = !DILocation(line: 12, column: 82, scope: !225)
!241 = !{!242, !242, i64 0}
!242 = !{!"_Bool", !13, i64 0}
!243 = !DILocation(line: 12, column: 91, scope: !225)
!244 = !DILocation(line: 13, column: 26, scope: !225)
!245 = !DILocation(line: 13, column: 30, scope: !225)
!246 = !DILocation(line: 13, column: 28, scope: !225)
!247 = !DILocation(line: 13, column: 34, scope: !225)
!248 = !DILocation(line: 13, column: 32, scope: !225)
!249 = !DILocation(line: 13, column: 38, scope: !225)
!250 = !DILocation(line: 13, column: 36, scope: !225)
!251 = !DILocation(line: 13, column: 42, scope: !225)
!252 = !{i8 0, i8 2}
!253 = !{}
!254 = !DILocation(line: 13, column: 40, scope: !225, atomGroup: 1, atomRank: 3)
!255 = !DILocation(line: 13, column: 10, scope: !225, atomGroup: 1, atomRank: 2)
!256 = !DILocation(line: 13, column: 3, scope: !225, atomGroup: 1, atomRank: 1)
