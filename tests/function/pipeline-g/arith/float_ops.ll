; @source: tests/function/src/arith/float_ops.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/arith/float_ops.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/arith/float_ops.c'
source_filename = "tests/function/src/arith/float_ops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local float @fadd(float noundef %0, float noundef %1) #0 !dbg !19 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4, !tbaa !25
    #dbg_declare(ptr %3, !23, !DIExpression(), !27)
  store float %1, ptr %4, align 4, !tbaa !25
    #dbg_declare(ptr %4, !24, !DIExpression(), !28)
  %5 = load float, ptr %3, align 4, !dbg !29, !tbaa !25
  %6 = load float, ptr %4, align 4, !dbg !30, !tbaa !25
  %7 = fadd float %5, %6, !dbg !31
  ret float %7, !dbg !32
}

; Function Attrs: nounwind uwtable
define dso_local float @fmul(float noundef %0, float noundef %1) #0 !dbg !33 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4, !tbaa !25
    #dbg_declare(ptr %3, !35, !DIExpression(), !37)
  store float %1, ptr %4, align 4, !tbaa !25
    #dbg_declare(ptr %4, !36, !DIExpression(), !38)
  %5 = load float, ptr %3, align 4, !dbg !39, !tbaa !25
  %6 = load float, ptr %4, align 4, !dbg !40, !tbaa !25
  %7 = fmul float %5, %6, !dbg !41
  ret float %7, !dbg !42
}

; Function Attrs: nounwind uwtable
define dso_local double @ddiv(double noundef %0, double noundef %1) #0 !dbg !43 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !49
    #dbg_declare(ptr %3, !47, !DIExpression(), !51)
  store double %1, ptr %4, align 8, !tbaa !49
    #dbg_declare(ptr %4, !48, !DIExpression(), !52)
  %5 = load double, ptr %3, align 8, !dbg !53, !tbaa !49
  %6 = load double, ptr %4, align 8, !dbg !54, !tbaa !49
  %7 = fdiv double %5, %6, !dbg !55
  ret double %7, !dbg !56
}

; Function Attrs: nounwind uwtable
define dso_local double @dsub(double noundef %0, double noundef %1) #0 !dbg !57 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !49
    #dbg_declare(ptr %3, !59, !DIExpression(), !61)
  store double %1, ptr %4, align 8, !tbaa !49
    #dbg_declare(ptr %4, !60, !DIExpression(), !62)
  %5 = load double, ptr %3, align 8, !dbg !63, !tbaa !49
  %6 = load double, ptr %4, align 8, !dbg !64, !tbaa !49
  %7 = fsub double %5, %6, !dbg !65
  ret double %7, !dbg !66
}

; Function Attrs: nounwind uwtable
define dso_local double @fma_like(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !67 {
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  store double %0, ptr %4, align 8, !tbaa !49
    #dbg_declare(ptr %4, !71, !DIExpression(), !74)
  store double %1, ptr %5, align 8, !tbaa !49
    #dbg_declare(ptr %5, !72, !DIExpression(), !75)
  store double %2, ptr %6, align 8, !tbaa !49
    #dbg_declare(ptr %6, !73, !DIExpression(), !76)
  %7 = load double, ptr %4, align 8, !dbg !77, !tbaa !49
  %8 = load double, ptr %5, align 8, !dbg !78, !tbaa !49
  %9 = load double, ptr %6, align 8, !dbg !79, !tbaa !49
  %10 = call double @llvm.fmuladd.f64(double %7, double %8, double %9), !dbg !80
  ret double %10, !dbg !81
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @fcmp_all(double noundef %0, double noundef %1) #0 !dbg !82 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !49
    #dbg_declare(ptr %3, !86, !DIExpression(), !88)
  store double %1, ptr %4, align 8, !tbaa !49
    #dbg_declare(ptr %4, !87, !DIExpression(), !89)
  %5 = load double, ptr %3, align 8, !dbg !90, !tbaa !49
  %6 = load double, ptr %4, align 8, !dbg !91, !tbaa !49
  %7 = fcmp olt double %5, %6, !dbg !92
  %8 = zext i1 %7 to i32, !dbg !92
  %9 = load double, ptr %3, align 8, !dbg !93, !tbaa !49
  %10 = load double, ptr %4, align 8, !dbg !94, !tbaa !49
  %11 = fcmp ole double %9, %10, !dbg !95
  %12 = zext i1 %11 to i32, !dbg !95
  %13 = shl i32 %12, 1, !dbg !96
  %14 = or i32 %8, %13, !dbg !97
  %15 = load double, ptr %3, align 8, !dbg !98, !tbaa !49
  %16 = load double, ptr %4, align 8, !dbg !99, !tbaa !49
  %17 = fcmp ogt double %15, %16, !dbg !100
  %18 = zext i1 %17 to i32, !dbg !100
  %19 = shl i32 %18, 2, !dbg !101
  %20 = or i32 %14, %19, !dbg !102
  %21 = load double, ptr %3, align 8, !dbg !103, !tbaa !49
  %22 = load double, ptr %4, align 8, !dbg !104, !tbaa !49
  %23 = fcmp oge double %21, %22, !dbg !105
  %24 = zext i1 %23 to i32, !dbg !105
  %25 = shl i32 %24, 3, !dbg !106
  %26 = or i32 %20, %25, !dbg !107
  %27 = load double, ptr %3, align 8, !dbg !108, !tbaa !49
  %28 = load double, ptr %4, align 8, !dbg !109, !tbaa !49
  %29 = fcmp oeq double %27, %28, !dbg !110
  %30 = zext i1 %29 to i32, !dbg !110
  %31 = shl i32 %30, 4, !dbg !111
  %32 = or i32 %26, %31, !dbg !112
  %33 = load double, ptr %3, align 8, !dbg !113, !tbaa !49
  %34 = load double, ptr %4, align 8, !dbg !114, !tbaa !49
  %35 = fcmp une double %33, %34, !dbg !115
  %36 = zext i1 %35 to i32, !dbg !115
  %37 = shl i32 %36, 5, !dbg !116
  %38 = or i32 %32, %37, !dbg !117
  ret i32 %38, !dbg !118
}

; Function Attrs: nounwind uwtable
define dso_local double @neg(double noundef %0) #0 !dbg !119 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !49
    #dbg_declare(ptr %2, !123, !DIExpression(), !124)
  %3 = load double, ptr %2, align 8, !dbg !125, !tbaa !49
  %4 = fneg double %3, !dbg !126
  ret double %4, !dbg !127
}

; Function Attrs: nounwind uwtable
define dso_local float @to_float(double noundef %0) #0 !dbg !128 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !49
    #dbg_declare(ptr %2, !132, !DIExpression(), !133)
  %3 = load double, ptr %2, align 8, !dbg !134, !tbaa !49
  %4 = fptrunc double %3 to float, !dbg !135
  ret float %4, !dbg !136
}

; Function Attrs: nounwind uwtable
define dso_local double @to_double(float noundef %0) #0 !dbg !137 {
  %2 = alloca float, align 4
  store float %0, ptr %2, align 4, !tbaa !25
    #dbg_declare(ptr %2, !141, !DIExpression(), !142)
  %3 = load float, ptr %2, align 4, !dbg !143, !tbaa !25
  %4 = fpext float %3 to double, !dbg !144
  ret double %4, !dbg !145
}

; Function Attrs: nounwind uwtable
define dso_local i32 @d2i(double noundef %0) #0 !dbg !146 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !49
    #dbg_declare(ptr %2, !150, !DIExpression(), !151)
  %3 = load double, ptr %2, align 8, !dbg !152, !tbaa !49
  %4 = fptosi double %3 to i32, !dbg !153
  ret i32 %4, !dbg !154
}

; Function Attrs: nounwind uwtable
define dso_local i64 @d2ll(double noundef %0) #0 !dbg !155 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !49
    #dbg_declare(ptr %2, !159, !DIExpression(), !160)
  %3 = load double, ptr %2, align 8, !dbg !161, !tbaa !49
  %4 = fptosi double %3 to i64, !dbg !162
  ret i64 %4, !dbg !163
}

; Function Attrs: nounwind uwtable
define dso_local i32 @d2u(double noundef %0) #0 !dbg !164 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !49
    #dbg_declare(ptr %2, !168, !DIExpression(), !169)
  %3 = load double, ptr %2, align 8, !dbg !170, !tbaa !49
  %4 = fptoui double %3 to i32, !dbg !171
  ret i32 %4, !dbg !172
}

; Function Attrs: nounwind uwtable
define dso_local double @i2d(i32 noundef %0) #0 !dbg !173 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !178
    #dbg_declare(ptr %2, !177, !DIExpression(), !179)
  %3 = load i32, ptr %2, align 4, !dbg !180, !tbaa !178
  %4 = sitofp i32 %3 to double, !dbg !181
  ret double %4, !dbg !182
}

; Function Attrs: nounwind uwtable
define dso_local double @u2d(i32 noundef %0) #0 !dbg !183 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !178
    #dbg_declare(ptr %2, !187, !DIExpression(), !188)
  %3 = load i32, ptr %2, align 4, !dbg !189, !tbaa !178
  %4 = uitofp i32 %3 to double, !dbg !190
  ret double %4, !dbg !191
}

; Function Attrs: nounwind uwtable
define dso_local double @ull2d(i64 noundef %0) #0 !dbg !192 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !198
    #dbg_declare(ptr %2, !197, !DIExpression(), !200)
  %3 = load i64, ptr %2, align 8, !dbg !201, !tbaa !198
  %4 = uitofp i64 %3 to double, !dbg !202
  ret double %4, !dbg !203
}

; Function Attrs: nounwind uwtable
define dso_local float @ll2f(i64 noundef %0) #0 !dbg !204 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !198
    #dbg_declare(ptr %2, !208, !DIExpression(), !209)
  %3 = load i64, ptr %2, align 8, !dbg !210, !tbaa !198
  %4 = sitofp i64 %3 to float, !dbg !211
  ret float %4, !dbg !212
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!8, !9, !10, !11, !12}
!llvm.ident = !{!13}
!llvm.errno.tbaa = !{!14}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/arith/float_ops.c", directory: ".", checksumkind: CSK_MD5, checksum: "53c20442688b3ca138126bea257bab0b")
!2 = !{!3, !4, !5, !6, !7}
!3 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!4 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!5 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!6 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!7 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!8 = !{i32 7, !"Dwarf Version", i32 5}
!9 = !{i32 2, !"Debug Info Version", i32 3}
!10 = !{i32 8, !"PIC Level", i32 2}
!11 = !{i32 7, !"PIE Level", i32 2}
!12 = !{i32 7, !"uwtable", i32 2}
!13 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!14 = !{!15, !16, i64 0}
!15 = !{!"__libc_errno", !16, i64 0}
!16 = !{!"int", !17, i64 0}
!17 = !{!"omnipotent char", !18, i64 0}
!18 = !{!"Simple C/C++ TBAA"}
!19 = distinct !DISubprogram(name: "fadd", scope: !1, file: !1, line: 1, type: !20, scopeLine: 1, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !22, keyInstructions: true)
!20 = !DISubroutineType(types: !21)
!21 = !{!3, !3, !3}
!22 = !{!23, !24}
!23 = !DILocalVariable(name: "a", arg: 1, scope: !19, file: !1, line: 1, type: !3)
!24 = !DILocalVariable(name: "b", arg: 2, scope: !19, file: !1, line: 1, type: !3)
!25 = !{!26, !26, i64 0}
!26 = !{!"float", !17, i64 0}
!27 = !DILocation(line: 1, column: 18, scope: !19)
!28 = !DILocation(line: 1, column: 27, scope: !19)
!29 = !DILocation(line: 1, column: 39, scope: !19)
!30 = !DILocation(line: 1, column: 43, scope: !19)
!31 = !DILocation(line: 1, column: 41, scope: !19, atomGroup: 1, atomRank: 2)
!32 = !DILocation(line: 1, column: 32, scope: !19, atomGroup: 1, atomRank: 1)
!33 = distinct !DISubprogram(name: "fmul", scope: !1, file: !1, line: 2, type: !20, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !34, keyInstructions: true)
!34 = !{!35, !36}
!35 = !DILocalVariable(name: "a", arg: 1, scope: !33, file: !1, line: 2, type: !3)
!36 = !DILocalVariable(name: "b", arg: 2, scope: !33, file: !1, line: 2, type: !3)
!37 = !DILocation(line: 2, column: 18, scope: !33)
!38 = !DILocation(line: 2, column: 27, scope: !33)
!39 = !DILocation(line: 2, column: 39, scope: !33)
!40 = !DILocation(line: 2, column: 43, scope: !33)
!41 = !DILocation(line: 2, column: 41, scope: !33, atomGroup: 1, atomRank: 2)
!42 = !DILocation(line: 2, column: 32, scope: !33, atomGroup: 1, atomRank: 1)
!43 = distinct !DISubprogram(name: "ddiv", scope: !1, file: !1, line: 3, type: !44, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !46, keyInstructions: true)
!44 = !DISubroutineType(types: !45)
!45 = !{!7, !7, !7}
!46 = !{!47, !48}
!47 = !DILocalVariable(name: "a", arg: 1, scope: !43, file: !1, line: 3, type: !7)
!48 = !DILocalVariable(name: "b", arg: 2, scope: !43, file: !1, line: 3, type: !7)
!49 = !{!50, !50, i64 0}
!50 = !{!"double", !17, i64 0}
!51 = !DILocation(line: 3, column: 20, scope: !43)
!52 = !DILocation(line: 3, column: 30, scope: !43)
!53 = !DILocation(line: 3, column: 42, scope: !43)
!54 = !DILocation(line: 3, column: 46, scope: !43)
!55 = !DILocation(line: 3, column: 44, scope: !43, atomGroup: 1, atomRank: 2)
!56 = !DILocation(line: 3, column: 35, scope: !43, atomGroup: 1, atomRank: 1)
!57 = distinct !DISubprogram(name: "dsub", scope: !1, file: !1, line: 4, type: !44, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !58, keyInstructions: true)
!58 = !{!59, !60}
!59 = !DILocalVariable(name: "a", arg: 1, scope: !57, file: !1, line: 4, type: !7)
!60 = !DILocalVariable(name: "b", arg: 2, scope: !57, file: !1, line: 4, type: !7)
!61 = !DILocation(line: 4, column: 20, scope: !57)
!62 = !DILocation(line: 4, column: 30, scope: !57)
!63 = !DILocation(line: 4, column: 42, scope: !57)
!64 = !DILocation(line: 4, column: 46, scope: !57)
!65 = !DILocation(line: 4, column: 44, scope: !57, atomGroup: 1, atomRank: 2)
!66 = !DILocation(line: 4, column: 35, scope: !57, atomGroup: 1, atomRank: 1)
!67 = distinct !DISubprogram(name: "fma_like", scope: !1, file: !1, line: 5, type: !68, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !70, keyInstructions: true)
!68 = !DISubroutineType(types: !69)
!69 = !{!7, !7, !7, !7}
!70 = !{!71, !72, !73}
!71 = !DILocalVariable(name: "a", arg: 1, scope: !67, file: !1, line: 5, type: !7)
!72 = !DILocalVariable(name: "b", arg: 2, scope: !67, file: !1, line: 5, type: !7)
!73 = !DILocalVariable(name: "c", arg: 3, scope: !67, file: !1, line: 5, type: !7)
!74 = !DILocation(line: 5, column: 24, scope: !67)
!75 = !DILocation(line: 5, column: 34, scope: !67)
!76 = !DILocation(line: 5, column: 44, scope: !67)
!77 = !DILocation(line: 5, column: 56, scope: !67)
!78 = !DILocation(line: 5, column: 60, scope: !67)
!79 = !DILocation(line: 5, column: 64, scope: !67)
!80 = !DILocation(line: 5, column: 62, scope: !67, atomGroup: 1, atomRank: 2)
!81 = !DILocation(line: 5, column: 49, scope: !67, atomGroup: 1, atomRank: 1)
!82 = distinct !DISubprogram(name: "fcmp_all", scope: !1, file: !1, line: 6, type: !83, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !85, keyInstructions: true)
!83 = !DISubroutineType(types: !84)
!84 = !{!4, !7, !7}
!85 = !{!86, !87}
!86 = !DILocalVariable(name: "a", arg: 1, scope: !82, file: !1, line: 6, type: !7)
!87 = !DILocalVariable(name: "b", arg: 2, scope: !82, file: !1, line: 6, type: !7)
!88 = !DILocation(line: 6, column: 21, scope: !82)
!89 = !DILocation(line: 6, column: 31, scope: !82)
!90 = !DILocation(line: 6, column: 44, scope: !82)
!91 = !DILocation(line: 6, column: 48, scope: !82)
!92 = !DILocation(line: 6, column: 46, scope: !82)
!93 = !DILocation(line: 6, column: 54, scope: !82)
!94 = !DILocation(line: 6, column: 59, scope: !82)
!95 = !DILocation(line: 6, column: 56, scope: !82)
!96 = !DILocation(line: 6, column: 62, scope: !82)
!97 = !DILocation(line: 6, column: 51, scope: !82)
!98 = !DILocation(line: 6, column: 70, scope: !82)
!99 = !DILocation(line: 6, column: 74, scope: !82)
!100 = !DILocation(line: 6, column: 72, scope: !82)
!101 = !DILocation(line: 6, column: 77, scope: !82)
!102 = !DILocation(line: 6, column: 67, scope: !82)
!103 = !DILocation(line: 6, column: 85, scope: !82)
!104 = !DILocation(line: 6, column: 90, scope: !82)
!105 = !DILocation(line: 6, column: 87, scope: !82)
!106 = !DILocation(line: 6, column: 93, scope: !82)
!107 = !DILocation(line: 6, column: 82, scope: !82)
!108 = !DILocation(line: 6, column: 101, scope: !82)
!109 = !DILocation(line: 6, column: 106, scope: !82)
!110 = !DILocation(line: 6, column: 103, scope: !82)
!111 = !DILocation(line: 6, column: 109, scope: !82)
!112 = !DILocation(line: 6, column: 98, scope: !82)
!113 = !DILocation(line: 6, column: 117, scope: !82)
!114 = !DILocation(line: 6, column: 122, scope: !82)
!115 = !DILocation(line: 6, column: 119, scope: !82)
!116 = !DILocation(line: 6, column: 125, scope: !82)
!117 = !DILocation(line: 6, column: 114, scope: !82, atomGroup: 1, atomRank: 2)
!118 = !DILocation(line: 6, column: 36, scope: !82, atomGroup: 1, atomRank: 1)
!119 = distinct !DISubprogram(name: "neg", scope: !1, file: !1, line: 7, type: !120, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !122, keyInstructions: true)
!120 = !DISubroutineType(types: !121)
!121 = !{!7, !7}
!122 = !{!123}
!123 = !DILocalVariable(name: "a", arg: 1, scope: !119, file: !1, line: 7, type: !7)
!124 = !DILocation(line: 7, column: 19, scope: !119)
!125 = !DILocation(line: 7, column: 32, scope: !119)
!126 = !DILocation(line: 7, column: 31, scope: !119, atomGroup: 1, atomRank: 2)
!127 = !DILocation(line: 7, column: 24, scope: !119, atomGroup: 1, atomRank: 1)
!128 = distinct !DISubprogram(name: "to_float", scope: !1, file: !1, line: 8, type: !129, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !131, keyInstructions: true)
!129 = !DISubroutineType(types: !130)
!130 = !{!3, !7}
!131 = !{!132}
!132 = !DILocalVariable(name: "a", arg: 1, scope: !128, file: !1, line: 8, type: !7)
!133 = !DILocation(line: 8, column: 23, scope: !128)
!134 = !DILocation(line: 8, column: 42, scope: !128, atomGroup: 1, atomRank: 3)
!135 = !DILocation(line: 8, column: 35, scope: !128, atomGroup: 1, atomRank: 2)
!136 = !DILocation(line: 8, column: 28, scope: !128, atomGroup: 1, atomRank: 1)
!137 = distinct !DISubprogram(name: "to_double", scope: !1, file: !1, line: 9, type: !138, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !140, keyInstructions: true)
!138 = !DISubroutineType(types: !139)
!139 = !{!7, !3}
!140 = !{!141}
!141 = !DILocalVariable(name: "a", arg: 1, scope: !137, file: !1, line: 9, type: !3)
!142 = !DILocation(line: 9, column: 24, scope: !137)
!143 = !DILocation(line: 9, column: 36, scope: !137, atomGroup: 1, atomRank: 3)
!144 = !DILocation(line: 9, column: 36, scope: !137, atomGroup: 1, atomRank: 2)
!145 = !DILocation(line: 9, column: 29, scope: !137, atomGroup: 1, atomRank: 1)
!146 = distinct !DISubprogram(name: "d2i", scope: !1, file: !1, line: 10, type: !147, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !149, keyInstructions: true)
!147 = !DISubroutineType(types: !148)
!148 = !{!4, !7}
!149 = !{!150}
!150 = !DILocalVariable(name: "a", arg: 1, scope: !146, file: !1, line: 10, type: !7)
!151 = !DILocation(line: 10, column: 16, scope: !146)
!152 = !DILocation(line: 10, column: 33, scope: !146, atomGroup: 1, atomRank: 3)
!153 = !DILocation(line: 10, column: 28, scope: !146, atomGroup: 1, atomRank: 2)
!154 = !DILocation(line: 10, column: 21, scope: !146, atomGroup: 1, atomRank: 1)
!155 = distinct !DISubprogram(name: "d2ll", scope: !1, file: !1, line: 11, type: !156, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !158, keyInstructions: true)
!156 = !DISubroutineType(types: !157)
!157 = !{!5, !7}
!158 = !{!159}
!159 = !DILocalVariable(name: "a", arg: 1, scope: !155, file: !1, line: 11, type: !7)
!160 = !DILocation(line: 11, column: 23, scope: !155)
!161 = !DILocation(line: 11, column: 46, scope: !155, atomGroup: 1, atomRank: 3)
!162 = !DILocation(line: 11, column: 35, scope: !155, atomGroup: 1, atomRank: 2)
!163 = !DILocation(line: 11, column: 28, scope: !155, atomGroup: 1, atomRank: 1)
!164 = distinct !DISubprogram(name: "d2u", scope: !1, file: !1, line: 12, type: !165, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !167, keyInstructions: true)
!165 = !DISubroutineType(types: !166)
!166 = !{!6, !7}
!167 = !{!168}
!168 = !DILocalVariable(name: "a", arg: 1, scope: !164, file: !1, line: 12, type: !7)
!169 = !DILocation(line: 12, column: 21, scope: !164)
!170 = !DILocation(line: 12, column: 43, scope: !164, atomGroup: 1, atomRank: 3)
!171 = !DILocation(line: 12, column: 33, scope: !164, atomGroup: 1, atomRank: 2)
!172 = !DILocation(line: 12, column: 26, scope: !164, atomGroup: 1, atomRank: 1)
!173 = distinct !DISubprogram(name: "i2d", scope: !1, file: !1, line: 13, type: !174, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !176, keyInstructions: true)
!174 = !DISubroutineType(types: !175)
!175 = !{!7, !4}
!176 = !{!177}
!177 = !DILocalVariable(name: "a", arg: 1, scope: !173, file: !1, line: 13, type: !4)
!178 = !{!16, !16, i64 0}
!179 = !DILocation(line: 13, column: 16, scope: !173)
!180 = !DILocation(line: 13, column: 28, scope: !173, atomGroup: 1, atomRank: 3)
!181 = !DILocation(line: 13, column: 28, scope: !173, atomGroup: 1, atomRank: 2)
!182 = !DILocation(line: 13, column: 21, scope: !173, atomGroup: 1, atomRank: 1)
!183 = distinct !DISubprogram(name: "u2d", scope: !1, file: !1, line: 14, type: !184, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !186, keyInstructions: true)
!184 = !DISubroutineType(types: !185)
!185 = !{!7, !6}
!186 = !{!187}
!187 = !DILocalVariable(name: "a", arg: 1, scope: !183, file: !1, line: 14, type: !6)
!188 = !DILocation(line: 14, column: 21, scope: !183)
!189 = !DILocation(line: 14, column: 33, scope: !183, atomGroup: 1, atomRank: 3)
!190 = !DILocation(line: 14, column: 33, scope: !183, atomGroup: 1, atomRank: 2)
!191 = !DILocation(line: 14, column: 26, scope: !183, atomGroup: 1, atomRank: 1)
!192 = distinct !DISubprogram(name: "ull2d", scope: !1, file: !1, line: 15, type: !193, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !196, keyInstructions: true)
!193 = !DISubroutineType(types: !194)
!194 = !{!7, !195}
!195 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!196 = !{!197}
!197 = !DILocalVariable(name: "a", arg: 1, scope: !192, file: !1, line: 15, type: !195)
!198 = !{!199, !199, i64 0}
!199 = !{!"long long", !17, i64 0}
!200 = !DILocation(line: 15, column: 33, scope: !192)
!201 = !DILocation(line: 15, column: 53, scope: !192, atomGroup: 1, atomRank: 3)
!202 = !DILocation(line: 15, column: 45, scope: !192, atomGroup: 1, atomRank: 2)
!203 = !DILocation(line: 15, column: 38, scope: !192, atomGroup: 1, atomRank: 1)
!204 = distinct !DISubprogram(name: "ll2f", scope: !1, file: !1, line: 16, type: !205, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !207, keyInstructions: true)
!205 = !DISubroutineType(types: !206)
!206 = !{!3, !5}
!207 = !{!208}
!208 = !DILocalVariable(name: "a", arg: 1, scope: !204, file: !1, line: 16, type: !5)
!209 = !DILocation(line: 16, column: 22, scope: !204)
!210 = !DILocation(line: 16, column: 41, scope: !204, atomGroup: 1, atomRank: 3)
!211 = !DILocation(line: 16, column: 34, scope: !204, atomGroup: 1, atomRank: 2)
!212 = !DILocation(line: 16, column: 27, scope: !204, atomGroup: 1, atomRank: 1)
