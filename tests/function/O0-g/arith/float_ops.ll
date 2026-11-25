; @source: tests/function/src/arith/float_ops.c
; @llc: -O0
; @driver: tests/function/src/arith/float_ops.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/arith/float_ops.c'
source_filename = "tests/function/src/arith/float_ops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local float @fadd(float noundef %0, float noundef %1) #0 !dbg !15 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4
    #dbg_declare(ptr %3, !19, !DIExpression(), !20)
  store float %1, ptr %4, align 4
    #dbg_declare(ptr %4, !21, !DIExpression(), !22)
  %5 = load float, ptr %3, align 4, !dbg !23
  %6 = load float, ptr %4, align 4, !dbg !24
  %7 = fadd float %5, %6, !dbg !25
  ret float %7, !dbg !26
}

; Function Attrs: noinline nounwind uwtable
define dso_local float @fmul(float noundef %0, float noundef %1) #0 !dbg !27 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4
    #dbg_declare(ptr %3, !28, !DIExpression(), !29)
  store float %1, ptr %4, align 4
    #dbg_declare(ptr %4, !30, !DIExpression(), !31)
  %5 = load float, ptr %3, align 4, !dbg !32
  %6 = load float, ptr %4, align 4, !dbg !33
  %7 = fmul float %5, %6, !dbg !34
  ret float %7, !dbg !35
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @ddiv(double noundef %0, double noundef %1) #0 !dbg !36 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !39, !DIExpression(), !40)
  store double %1, ptr %4, align 8
    #dbg_declare(ptr %4, !41, !DIExpression(), !42)
  %5 = load double, ptr %3, align 8, !dbg !43
  %6 = load double, ptr %4, align 8, !dbg !44
  %7 = fdiv double %5, %6, !dbg !45
  ret double %7, !dbg !46
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @dsub(double noundef %0, double noundef %1) #0 !dbg !47 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !48, !DIExpression(), !49)
  store double %1, ptr %4, align 8
    #dbg_declare(ptr %4, !50, !DIExpression(), !51)
  %5 = load double, ptr %3, align 8, !dbg !52
  %6 = load double, ptr %4, align 8, !dbg !53
  %7 = fsub double %5, %6, !dbg !54
  ret double %7, !dbg !55
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @fma_like(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !56 {
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  store double %0, ptr %4, align 8
    #dbg_declare(ptr %4, !59, !DIExpression(), !60)
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %5, !61, !DIExpression(), !62)
  store double %2, ptr %6, align 8
    #dbg_declare(ptr %6, !63, !DIExpression(), !64)
  %7 = load double, ptr %4, align 8, !dbg !65
  %8 = load double, ptr %5, align 8, !dbg !66
  %9 = load double, ptr %6, align 8, !dbg !67
  %10 = call double @llvm.fmuladd.f64(double %7, double %8, double %9), !dbg !68
  ret double %10, !dbg !69
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @fcmp_all(double noundef %0, double noundef %1) #0 !dbg !70 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !73, !DIExpression(), !74)
  store double %1, ptr %4, align 8
    #dbg_declare(ptr %4, !75, !DIExpression(), !76)
  %5 = load double, ptr %3, align 8, !dbg !77
  %6 = load double, ptr %4, align 8, !dbg !78
  %7 = fcmp olt double %5, %6, !dbg !79
  %8 = zext i1 %7 to i32, !dbg !79
  %9 = load double, ptr %3, align 8, !dbg !80
  %10 = load double, ptr %4, align 8, !dbg !81
  %11 = fcmp ole double %9, %10, !dbg !82
  %12 = zext i1 %11 to i32, !dbg !82
  %13 = shl i32 %12, 1, !dbg !83
  %14 = or i32 %8, %13, !dbg !84
  %15 = load double, ptr %3, align 8, !dbg !85
  %16 = load double, ptr %4, align 8, !dbg !86
  %17 = fcmp ogt double %15, %16, !dbg !87
  %18 = zext i1 %17 to i32, !dbg !87
  %19 = shl i32 %18, 2, !dbg !88
  %20 = or i32 %14, %19, !dbg !89
  %21 = load double, ptr %3, align 8, !dbg !90
  %22 = load double, ptr %4, align 8, !dbg !91
  %23 = fcmp oge double %21, %22, !dbg !92
  %24 = zext i1 %23 to i32, !dbg !92
  %25 = shl i32 %24, 3, !dbg !93
  %26 = or i32 %20, %25, !dbg !94
  %27 = load double, ptr %3, align 8, !dbg !95
  %28 = load double, ptr %4, align 8, !dbg !96
  %29 = fcmp oeq double %27, %28, !dbg !97
  %30 = zext i1 %29 to i32, !dbg !97
  %31 = shl i32 %30, 4, !dbg !98
  %32 = or i32 %26, %31, !dbg !99
  %33 = load double, ptr %3, align 8, !dbg !100
  %34 = load double, ptr %4, align 8, !dbg !101
  %35 = fcmp une double %33, %34, !dbg !102
  %36 = zext i1 %35 to i32, !dbg !102
  %37 = shl i32 %36, 5, !dbg !103
  %38 = or i32 %32, %37, !dbg !104
  ret i32 %38, !dbg !105
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @neg(double noundef %0) #0 !dbg !106 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !109, !DIExpression(), !110)
  %3 = load double, ptr %2, align 8, !dbg !111
  %4 = fneg double %3, !dbg !112
  ret double %4, !dbg !113
}

; Function Attrs: noinline nounwind uwtable
define dso_local float @to_float(double noundef %0) #0 !dbg !114 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !117, !DIExpression(), !118)
  %3 = load double, ptr %2, align 8, !dbg !119
  %4 = fptrunc double %3 to float, !dbg !120
  ret float %4, !dbg !121
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @to_double(float noundef %0) #0 !dbg !122 {
  %2 = alloca float, align 4
  store float %0, ptr %2, align 4
    #dbg_declare(ptr %2, !125, !DIExpression(), !126)
  %3 = load float, ptr %2, align 4, !dbg !127
  %4 = fpext float %3 to double, !dbg !127
  ret double %4, !dbg !128
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @d2i(double noundef %0) #0 !dbg !129 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !132, !DIExpression(), !133)
  %3 = load double, ptr %2, align 8, !dbg !134
  %4 = fptosi double %3 to i32, !dbg !135
  ret i32 %4, !dbg !136
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @d2ll(double noundef %0) #0 !dbg !137 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !140, !DIExpression(), !141)
  %3 = load double, ptr %2, align 8, !dbg !142
  %4 = fptosi double %3 to i64, !dbg !143
  ret i64 %4, !dbg !144
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @d2u(double noundef %0) #0 !dbg !145 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !148, !DIExpression(), !149)
  %3 = load double, ptr %2, align 8, !dbg !150
  %4 = fptoui double %3 to i32, !dbg !151
  ret i32 %4, !dbg !152
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @i2d(i32 noundef %0) #0 !dbg !153 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !156, !DIExpression(), !157)
  %3 = load i32, ptr %2, align 4, !dbg !158
  %4 = sitofp i32 %3 to double, !dbg !158
  ret double %4, !dbg !159
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @u2d(i32 noundef %0) #0 !dbg !160 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !163, !DIExpression(), !164)
  %3 = load i32, ptr %2, align 4, !dbg !165
  %4 = uitofp i32 %3 to double, !dbg !165
  ret double %4, !dbg !166
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @ull2d(i64 noundef %0) #0 !dbg !167 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !171, !DIExpression(), !172)
  %3 = load i64, ptr %2, align 8, !dbg !173
  %4 = uitofp i64 %3 to double, !dbg !174
  ret double %4, !dbg !175
}

; Function Attrs: noinline nounwind uwtable
define dso_local float @ll2f(i64 noundef %0) #0 !dbg !176 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !179, !DIExpression(), !180)
  %3 = load i64, ptr %2, align 8, !dbg !181
  %4 = sitofp i64 %3 to float, !dbg !182
  ret float %4, !dbg !183
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!8, !9, !10, !11, !12, !13}
!llvm.ident = !{!14}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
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
!13 = !{i32 7, !"frame-pointer", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = distinct !DISubprogram(name: "fadd", scope: !1, file: !1, line: 1, type: !16, scopeLine: 1, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!16 = !DISubroutineType(types: !17)
!17 = !{!3, !3, !3}
!18 = !{}
!19 = !DILocalVariable(name: "a", arg: 1, scope: !15, file: !1, line: 1, type: !3)
!20 = !DILocation(line: 1, column: 18, scope: !15)
!21 = !DILocalVariable(name: "b", arg: 2, scope: !15, file: !1, line: 1, type: !3)
!22 = !DILocation(line: 1, column: 27, scope: !15)
!23 = !DILocation(line: 1, column: 39, scope: !15)
!24 = !DILocation(line: 1, column: 43, scope: !15)
!25 = !DILocation(line: 1, column: 41, scope: !15)
!26 = !DILocation(line: 1, column: 32, scope: !15)
!27 = distinct !DISubprogram(name: "fmul", scope: !1, file: !1, line: 2, type: !16, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!28 = !DILocalVariable(name: "a", arg: 1, scope: !27, file: !1, line: 2, type: !3)
!29 = !DILocation(line: 2, column: 18, scope: !27)
!30 = !DILocalVariable(name: "b", arg: 2, scope: !27, file: !1, line: 2, type: !3)
!31 = !DILocation(line: 2, column: 27, scope: !27)
!32 = !DILocation(line: 2, column: 39, scope: !27)
!33 = !DILocation(line: 2, column: 43, scope: !27)
!34 = !DILocation(line: 2, column: 41, scope: !27)
!35 = !DILocation(line: 2, column: 32, scope: !27)
!36 = distinct !DISubprogram(name: "ddiv", scope: !1, file: !1, line: 3, type: !37, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!37 = !DISubroutineType(types: !38)
!38 = !{!7, !7, !7}
!39 = !DILocalVariable(name: "a", arg: 1, scope: !36, file: !1, line: 3, type: !7)
!40 = !DILocation(line: 3, column: 20, scope: !36)
!41 = !DILocalVariable(name: "b", arg: 2, scope: !36, file: !1, line: 3, type: !7)
!42 = !DILocation(line: 3, column: 30, scope: !36)
!43 = !DILocation(line: 3, column: 42, scope: !36)
!44 = !DILocation(line: 3, column: 46, scope: !36)
!45 = !DILocation(line: 3, column: 44, scope: !36)
!46 = !DILocation(line: 3, column: 35, scope: !36)
!47 = distinct !DISubprogram(name: "dsub", scope: !1, file: !1, line: 4, type: !37, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!48 = !DILocalVariable(name: "a", arg: 1, scope: !47, file: !1, line: 4, type: !7)
!49 = !DILocation(line: 4, column: 20, scope: !47)
!50 = !DILocalVariable(name: "b", arg: 2, scope: !47, file: !1, line: 4, type: !7)
!51 = !DILocation(line: 4, column: 30, scope: !47)
!52 = !DILocation(line: 4, column: 42, scope: !47)
!53 = !DILocation(line: 4, column: 46, scope: !47)
!54 = !DILocation(line: 4, column: 44, scope: !47)
!55 = !DILocation(line: 4, column: 35, scope: !47)
!56 = distinct !DISubprogram(name: "fma_like", scope: !1, file: !1, line: 5, type: !57, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!57 = !DISubroutineType(types: !58)
!58 = !{!7, !7, !7, !7}
!59 = !DILocalVariable(name: "a", arg: 1, scope: !56, file: !1, line: 5, type: !7)
!60 = !DILocation(line: 5, column: 24, scope: !56)
!61 = !DILocalVariable(name: "b", arg: 2, scope: !56, file: !1, line: 5, type: !7)
!62 = !DILocation(line: 5, column: 34, scope: !56)
!63 = !DILocalVariable(name: "c", arg: 3, scope: !56, file: !1, line: 5, type: !7)
!64 = !DILocation(line: 5, column: 44, scope: !56)
!65 = !DILocation(line: 5, column: 56, scope: !56)
!66 = !DILocation(line: 5, column: 60, scope: !56)
!67 = !DILocation(line: 5, column: 64, scope: !56)
!68 = !DILocation(line: 5, column: 62, scope: !56)
!69 = !DILocation(line: 5, column: 49, scope: !56)
!70 = distinct !DISubprogram(name: "fcmp_all", scope: !1, file: !1, line: 6, type: !71, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!71 = !DISubroutineType(types: !72)
!72 = !{!4, !7, !7}
!73 = !DILocalVariable(name: "a", arg: 1, scope: !70, file: !1, line: 6, type: !7)
!74 = !DILocation(line: 6, column: 21, scope: !70)
!75 = !DILocalVariable(name: "b", arg: 2, scope: !70, file: !1, line: 6, type: !7)
!76 = !DILocation(line: 6, column: 31, scope: !70)
!77 = !DILocation(line: 6, column: 44, scope: !70)
!78 = !DILocation(line: 6, column: 48, scope: !70)
!79 = !DILocation(line: 6, column: 46, scope: !70)
!80 = !DILocation(line: 6, column: 54, scope: !70)
!81 = !DILocation(line: 6, column: 59, scope: !70)
!82 = !DILocation(line: 6, column: 56, scope: !70)
!83 = !DILocation(line: 6, column: 62, scope: !70)
!84 = !DILocation(line: 6, column: 51, scope: !70)
!85 = !DILocation(line: 6, column: 70, scope: !70)
!86 = !DILocation(line: 6, column: 74, scope: !70)
!87 = !DILocation(line: 6, column: 72, scope: !70)
!88 = !DILocation(line: 6, column: 77, scope: !70)
!89 = !DILocation(line: 6, column: 67, scope: !70)
!90 = !DILocation(line: 6, column: 85, scope: !70)
!91 = !DILocation(line: 6, column: 90, scope: !70)
!92 = !DILocation(line: 6, column: 87, scope: !70)
!93 = !DILocation(line: 6, column: 93, scope: !70)
!94 = !DILocation(line: 6, column: 82, scope: !70)
!95 = !DILocation(line: 6, column: 101, scope: !70)
!96 = !DILocation(line: 6, column: 106, scope: !70)
!97 = !DILocation(line: 6, column: 103, scope: !70)
!98 = !DILocation(line: 6, column: 109, scope: !70)
!99 = !DILocation(line: 6, column: 98, scope: !70)
!100 = !DILocation(line: 6, column: 117, scope: !70)
!101 = !DILocation(line: 6, column: 122, scope: !70)
!102 = !DILocation(line: 6, column: 119, scope: !70)
!103 = !DILocation(line: 6, column: 125, scope: !70)
!104 = !DILocation(line: 6, column: 114, scope: !70)
!105 = !DILocation(line: 6, column: 36, scope: !70)
!106 = distinct !DISubprogram(name: "neg", scope: !1, file: !1, line: 7, type: !107, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!107 = !DISubroutineType(types: !108)
!108 = !{!7, !7}
!109 = !DILocalVariable(name: "a", arg: 1, scope: !106, file: !1, line: 7, type: !7)
!110 = !DILocation(line: 7, column: 19, scope: !106)
!111 = !DILocation(line: 7, column: 32, scope: !106)
!112 = !DILocation(line: 7, column: 31, scope: !106)
!113 = !DILocation(line: 7, column: 24, scope: !106)
!114 = distinct !DISubprogram(name: "to_float", scope: !1, file: !1, line: 8, type: !115, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!115 = !DISubroutineType(types: !116)
!116 = !{!3, !7}
!117 = !DILocalVariable(name: "a", arg: 1, scope: !114, file: !1, line: 8, type: !7)
!118 = !DILocation(line: 8, column: 23, scope: !114)
!119 = !DILocation(line: 8, column: 42, scope: !114)
!120 = !DILocation(line: 8, column: 35, scope: !114)
!121 = !DILocation(line: 8, column: 28, scope: !114)
!122 = distinct !DISubprogram(name: "to_double", scope: !1, file: !1, line: 9, type: !123, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!123 = !DISubroutineType(types: !124)
!124 = !{!7, !3}
!125 = !DILocalVariable(name: "a", arg: 1, scope: !122, file: !1, line: 9, type: !3)
!126 = !DILocation(line: 9, column: 24, scope: !122)
!127 = !DILocation(line: 9, column: 36, scope: !122)
!128 = !DILocation(line: 9, column: 29, scope: !122)
!129 = distinct !DISubprogram(name: "d2i", scope: !1, file: !1, line: 10, type: !130, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!130 = !DISubroutineType(types: !131)
!131 = !{!4, !7}
!132 = !DILocalVariable(name: "a", arg: 1, scope: !129, file: !1, line: 10, type: !7)
!133 = !DILocation(line: 10, column: 16, scope: !129)
!134 = !DILocation(line: 10, column: 33, scope: !129)
!135 = !DILocation(line: 10, column: 28, scope: !129)
!136 = !DILocation(line: 10, column: 21, scope: !129)
!137 = distinct !DISubprogram(name: "d2ll", scope: !1, file: !1, line: 11, type: !138, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!138 = !DISubroutineType(types: !139)
!139 = !{!5, !7}
!140 = !DILocalVariable(name: "a", arg: 1, scope: !137, file: !1, line: 11, type: !7)
!141 = !DILocation(line: 11, column: 23, scope: !137)
!142 = !DILocation(line: 11, column: 46, scope: !137)
!143 = !DILocation(line: 11, column: 35, scope: !137)
!144 = !DILocation(line: 11, column: 28, scope: !137)
!145 = distinct !DISubprogram(name: "d2u", scope: !1, file: !1, line: 12, type: !146, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!146 = !DISubroutineType(types: !147)
!147 = !{!6, !7}
!148 = !DILocalVariable(name: "a", arg: 1, scope: !145, file: !1, line: 12, type: !7)
!149 = !DILocation(line: 12, column: 21, scope: !145)
!150 = !DILocation(line: 12, column: 43, scope: !145)
!151 = !DILocation(line: 12, column: 33, scope: !145)
!152 = !DILocation(line: 12, column: 26, scope: !145)
!153 = distinct !DISubprogram(name: "i2d", scope: !1, file: !1, line: 13, type: !154, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!154 = !DISubroutineType(types: !155)
!155 = !{!7, !4}
!156 = !DILocalVariable(name: "a", arg: 1, scope: !153, file: !1, line: 13, type: !4)
!157 = !DILocation(line: 13, column: 16, scope: !153)
!158 = !DILocation(line: 13, column: 28, scope: !153)
!159 = !DILocation(line: 13, column: 21, scope: !153)
!160 = distinct !DISubprogram(name: "u2d", scope: !1, file: !1, line: 14, type: !161, scopeLine: 14, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!161 = !DISubroutineType(types: !162)
!162 = !{!7, !6}
!163 = !DILocalVariable(name: "a", arg: 1, scope: !160, file: !1, line: 14, type: !6)
!164 = !DILocation(line: 14, column: 21, scope: !160)
!165 = !DILocation(line: 14, column: 33, scope: !160)
!166 = !DILocation(line: 14, column: 26, scope: !160)
!167 = distinct !DISubprogram(name: "ull2d", scope: !1, file: !1, line: 15, type: !168, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!168 = !DISubroutineType(types: !169)
!169 = !{!7, !170}
!170 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!171 = !DILocalVariable(name: "a", arg: 1, scope: !167, file: !1, line: 15, type: !170)
!172 = !DILocation(line: 15, column: 33, scope: !167)
!173 = !DILocation(line: 15, column: 53, scope: !167)
!174 = !DILocation(line: 15, column: 45, scope: !167)
!175 = !DILocation(line: 15, column: 38, scope: !167)
!176 = distinct !DISubprogram(name: "ll2f", scope: !1, file: !1, line: 16, type: !177, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!177 = !DISubroutineType(types: !178)
!178 = !{!3, !5}
!179 = !DILocalVariable(name: "a", arg: 1, scope: !176, file: !1, line: 16, type: !5)
!180 = !DILocation(line: 16, column: 22, scope: !176)
!181 = !DILocation(line: 16, column: 41, scope: !176)
!182 = !DILocation(line: 16, column: 34, scope: !176)
!183 = !DILocation(line: 16, column: 27, scope: !176)
