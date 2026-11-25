; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"Ack(3,%d): %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"Fib(%.1f): %.1f\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [19 x i8] c"Tak(%d,%d,%d): %d\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [12 x i8] c"Fib(3): %d\0A\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [24 x i8] c"Tak(3.0,2.0,1.0): %.1f\0A\00", align 1, !dbg !22

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @ack(i32 noundef %0, i32 noundef %1) #0 !dbg !36 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !41, !DIExpression(), !42)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !43, !DIExpression(), !44)
  %6 = load i32, ptr %4, align 4, !dbg !45
  %7 = icmp eq i32 %6, 0, !dbg !47
  br i1 %7, label %8, label %11, !dbg !47

8:                                                ; preds = %2
  %9 = load i32, ptr %5, align 4, !dbg !48
  %10 = add nsw i32 %9, 1, !dbg !50
  store i32 %10, ptr %3, align 4, !dbg !51
  br label %26, !dbg !51

11:                                               ; preds = %2
  %12 = load i32, ptr %4, align 4, !dbg !52
  %13 = sub nsw i32 %12, 1, !dbg !53
  %14 = load i32, ptr %5, align 4, !dbg !54
  %15 = or i32 %14, 0, !dbg !55
  %16 = icmp ne i32 %15, 0, !dbg !55
  br i1 %16, label %17, label %22, !dbg !56

17:                                               ; preds = %11
  %18 = load i32, ptr %4, align 4, !dbg !57
  %19 = load i32, ptr %5, align 4, !dbg !58
  %20 = sub nsw i32 %19, 1, !dbg !59
  %21 = call i32 @ack(i32 noundef %18, i32 noundef %20), !dbg !60
  br label %23, !dbg !56

22:                                               ; preds = %11
  br label %23, !dbg !56

23:                                               ; preds = %22, %17
  %24 = phi i32 [ %21, %17 ], [ 1, %22 ], !dbg !56
  %25 = call i32 @ack(i32 noundef %13, i32 noundef %24), !dbg !61
  store i32 %25, ptr %3, align 4, !dbg !62
  br label %26, !dbg !62

26:                                               ; preds = %23, %8
  %27 = load i32, ptr %3, align 4, !dbg !63
  ret i32 %27, !dbg !63
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @fib(i32 noundef %0) #0 !dbg !64 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !67, !DIExpression(), !68)
  %4 = load i32, ptr %3, align 4, !dbg !69
  %5 = icmp slt i32 %4, 2, !dbg !71
  br i1 %5, label %6, label %7, !dbg !71

6:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !72
  br label %15, !dbg !72

7:                                                ; preds = %1
  %8 = load i32, ptr %3, align 4, !dbg !74
  %9 = sub nsw i32 %8, 2, !dbg !75
  %10 = call i32 @fib(i32 noundef %9), !dbg !76
  %11 = load i32, ptr %3, align 4, !dbg !77
  %12 = sub nsw i32 %11, 1, !dbg !78
  %13 = call i32 @fib(i32 noundef %12), !dbg !79
  %14 = add nsw i32 %10, %13, !dbg !80
  store i32 %14, ptr %2, align 4, !dbg !81
  br label %15, !dbg !81

15:                                               ; preds = %7, %6
  %16 = load i32, ptr %2, align 4, !dbg !82
  ret i32 %16, !dbg !82
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @fibFP(double noundef %0) #0 !dbg !83 {
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !87, !DIExpression(), !88)
  %4 = load double, ptr %3, align 8, !dbg !89
  %5 = fcmp olt double %4, 2.000000e+00, !dbg !91
  br i1 %5, label %6, label %7, !dbg !91

6:                                                ; preds = %1
  store double 1.000000e+00, ptr %2, align 8, !dbg !92
  br label %15, !dbg !92

7:                                                ; preds = %1
  %8 = load double, ptr %3, align 8, !dbg !94
  %9 = fsub double %8, 2.000000e+00, !dbg !95
  %10 = call double @fibFP(double noundef %9), !dbg !96
  %11 = load double, ptr %3, align 8, !dbg !97
  %12 = fsub double %11, 1.000000e+00, !dbg !98
  %13 = call double @fibFP(double noundef %12), !dbg !99
  %14 = fadd double %10, %13, !dbg !100
  store double %14, ptr %2, align 8, !dbg !101
  br label %15, !dbg !101

15:                                               ; preds = %7, %6
  %16 = load double, ptr %2, align 8, !dbg !102
  ret double %16, !dbg !102
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @tak(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !103 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 %0, ptr %5, align 4
    #dbg_declare(ptr %5, !106, !DIExpression(), !107)
  store i32 %1, ptr %6, align 4
    #dbg_declare(ptr %6, !108, !DIExpression(), !109)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !110, !DIExpression(), !111)
  %8 = load i32, ptr %6, align 4, !dbg !112
  %9 = load i32, ptr %5, align 4, !dbg !114
  %10 = icmp slt i32 %8, %9, !dbg !115
  br i1 %10, label %11, label %28, !dbg !115

11:                                               ; preds = %3
  %12 = load i32, ptr %5, align 4, !dbg !116
  %13 = sub nsw i32 %12, 1, !dbg !118
  %14 = load i32, ptr %6, align 4, !dbg !119
  %15 = load i32, ptr %7, align 4, !dbg !120
  %16 = call i32 @tak(i32 noundef %13, i32 noundef %14, i32 noundef %15), !dbg !121
  %17 = load i32, ptr %6, align 4, !dbg !122
  %18 = sub nsw i32 %17, 1, !dbg !123
  %19 = load i32, ptr %7, align 4, !dbg !124
  %20 = load i32, ptr %5, align 4, !dbg !125
  %21 = call i32 @tak(i32 noundef %18, i32 noundef %19, i32 noundef %20), !dbg !126
  %22 = load i32, ptr %7, align 4, !dbg !127
  %23 = sub nsw i32 %22, 1, !dbg !128
  %24 = load i32, ptr %5, align 4, !dbg !129
  %25 = load i32, ptr %6, align 4, !dbg !130
  %26 = call i32 @tak(i32 noundef %23, i32 noundef %24, i32 noundef %25), !dbg !131
  %27 = call i32 @tak(i32 noundef %16, i32 noundef %21, i32 noundef %26), !dbg !132
  store i32 %27, ptr %4, align 4, !dbg !133
  br label %30, !dbg !133

28:                                               ; preds = %3
  %29 = load i32, ptr %7, align 4, !dbg !134
  store i32 %29, ptr %4, align 4, !dbg !135
  br label %30, !dbg !135

30:                                               ; preds = %28, %11
  %31 = load i32, ptr %4, align 4, !dbg !136
  ret i32 %31, !dbg !136
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @takFP(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !137 {
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  store double %0, ptr %5, align 8
    #dbg_declare(ptr %5, !140, !DIExpression(), !141)
  store double %1, ptr %6, align 8
    #dbg_declare(ptr %6, !142, !DIExpression(), !143)
  store double %2, ptr %7, align 8
    #dbg_declare(ptr %7, !144, !DIExpression(), !145)
  %8 = load double, ptr %6, align 8, !dbg !146
  %9 = load double, ptr %5, align 8, !dbg !148
  %10 = fcmp olt double %8, %9, !dbg !149
  br i1 %10, label %11, label %28, !dbg !149

11:                                               ; preds = %3
  %12 = load double, ptr %5, align 8, !dbg !150
  %13 = fsub double %12, 1.000000e+00, !dbg !151
  %14 = load double, ptr %6, align 8, !dbg !152
  %15 = load double, ptr %7, align 8, !dbg !153
  %16 = call double @takFP(double noundef %13, double noundef %14, double noundef %15), !dbg !154
  %17 = load double, ptr %6, align 8, !dbg !155
  %18 = fsub double %17, 1.000000e+00, !dbg !156
  %19 = load double, ptr %7, align 8, !dbg !157
  %20 = load double, ptr %5, align 8, !dbg !158
  %21 = call double @takFP(double noundef %18, double noundef %19, double noundef %20), !dbg !159
  %22 = load double, ptr %7, align 8, !dbg !160
  %23 = fsub double %22, 1.000000e+00, !dbg !161
  %24 = load double, ptr %5, align 8, !dbg !162
  %25 = load double, ptr %6, align 8, !dbg !163
  %26 = call double @takFP(double noundef %23, double noundef %24, double noundef %25), !dbg !164
  %27 = call double @takFP(double noundef %16, double noundef %21, double noundef %26), !dbg !165
  store double %27, ptr %4, align 8, !dbg !166
  br label %30, !dbg !166

28:                                               ; preds = %3
  %29 = load double, ptr %7, align 8, !dbg !167
  store double %29, ptr %4, align 8, !dbg !168
  br label %30, !dbg !168

30:                                               ; preds = %28, %11
  %31 = load double, ptr %4, align 8, !dbg !169
  ret double %31, !dbg !169
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !170 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !175, !DIExpression(), !176)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !177, !DIExpression(), !178)
    #dbg_declare(ptr %6, !179, !DIExpression(), !180)
  store i32 10, ptr %6, align 4, !dbg !180
  %7 = load i32, ptr %6, align 4, !dbg !181
  %8 = add nsw i32 %7, 1, !dbg !182
  %9 = load i32, ptr %6, align 4, !dbg !183
  %10 = add nsw i32 %9, 1, !dbg !184
  %11 = call i32 @ack(i32 noundef 3, i32 noundef %10), !dbg !185
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %11), !dbg !186
  %13 = load i32, ptr %6, align 4, !dbg !187
  %14 = sitofp i32 %13 to double, !dbg !187
  %15 = fadd double 2.800000e+01, %14, !dbg !188
  %16 = load i32, ptr %6, align 4, !dbg !189
  %17 = sitofp i32 %16 to double, !dbg !189
  %18 = fadd double 2.800000e+01, %17, !dbg !190
  %19 = call double @fibFP(double noundef %18), !dbg !191
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %15, double noundef %19), !dbg !192
  %21 = load i32, ptr %6, align 4, !dbg !193
  %22 = mul nsw i32 3, %21, !dbg !194
  %23 = load i32, ptr %6, align 4, !dbg !195
  %24 = mul nsw i32 2, %23, !dbg !196
  %25 = load i32, ptr %6, align 4, !dbg !197
  %26 = load i32, ptr %6, align 4, !dbg !198
  %27 = mul nsw i32 3, %26, !dbg !199
  %28 = load i32, ptr %6, align 4, !dbg !200
  %29 = mul nsw i32 2, %28, !dbg !201
  %30 = load i32, ptr %6, align 4, !dbg !202
  %31 = call i32 @tak(i32 noundef %27, i32 noundef %29, i32 noundef %30), !dbg !203
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %22, i32 noundef %24, i32 noundef %25, i32 noundef %31), !dbg !204
  %33 = call i32 @fib(i32 noundef 3), !dbg !205
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %33), !dbg !206
  %35 = call double @takFP(double noundef 3.000000e+00, double noundef 2.000000e+00, double noundef 1.000000e+00), !dbg !207
  %36 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, double noundef %35), !dbg !208
  ret i32 0, !dbg !209
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!27}
!llvm.module.flags = !{!29, !30, !31, !32, !33, !34}
!llvm.ident = !{!35}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 48, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c", directory: ".", checksumkind: CSK_MD5, checksum: "6d38cc1bde4931daadbed086abef48d3")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 49, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 50, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 19)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 51, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 12)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 52, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 192, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 24)
!27 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !28, splitDebugInlining: false, nameTableKind: None)
!28 = !{!0, !7, !12, !17, !22}
!29 = !{i32 7, !"Dwarf Version", i32 5}
!30 = !{i32 2, !"Debug Info Version", i32 3}
!31 = !{i32 8, !"PIC Level", i32 2}
!32 = !{i32 7, !"PIE Level", i32 2}
!33 = !{i32 7, !"uwtable", i32 2}
!34 = !{i32 7, !"frame-pointer", i32 2}
!35 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!36 = distinct !DISubprogram(name: "ack", scope: !2, file: !2, line: 10, type: !37, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !40)
!37 = !DISubroutineType(types: !38)
!38 = !{!39, !39, !39}
!39 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!40 = !{}
!41 = !DILocalVariable(name: "x", arg: 1, scope: !36, file: !2, line: 10, type: !39)
!42 = !DILocation(line: 10, column: 13, scope: !36)
!43 = !DILocalVariable(name: "y", arg: 2, scope: !36, file: !2, line: 10, type: !39)
!44 = !DILocation(line: 10, column: 20, scope: !36)
!45 = !DILocation(line: 11, column: 7, scope: !46)
!46 = distinct !DILexicalBlock(scope: !36, file: !2, line: 11, column: 7)
!47 = !DILocation(line: 11, column: 9, scope: !46)
!48 = !DILocation(line: 12, column: 12, scope: !49)
!49 = distinct !DILexicalBlock(scope: !46, file: !2, line: 11, column: 15)
!50 = !DILocation(line: 12, column: 14, scope: !49)
!51 = !DILocation(line: 12, column: 5, scope: !49)
!52 = !DILocation(line: 15, column: 14, scope: !36)
!53 = !DILocation(line: 15, column: 16, scope: !36)
!54 = !DILocation(line: 15, column: 23, scope: !36)
!55 = !DILocation(line: 15, column: 25, scope: !36)
!56 = !DILocation(line: 15, column: 22, scope: !36)
!57 = !DILocation(line: 15, column: 36, scope: !36)
!58 = !DILocation(line: 15, column: 39, scope: !36)
!59 = !DILocation(line: 15, column: 41, scope: !36)
!60 = !DILocation(line: 15, column: 32, scope: !36)
!61 = !DILocation(line: 15, column: 10, scope: !36)
!62 = !DILocation(line: 15, column: 3, scope: !36)
!63 = !DILocation(line: 16, column: 1, scope: !36)
!64 = distinct !DISubprogram(name: "fib", scope: !2, file: !2, line: 18, type: !65, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !40)
!65 = !DISubroutineType(types: !66)
!66 = !{!39, !39}
!67 = !DILocalVariable(name: "n", arg: 1, scope: !64, file: !2, line: 18, type: !39)
!68 = !DILocation(line: 18, column: 13, scope: !64)
!69 = !DILocation(line: 19, column: 7, scope: !70)
!70 = distinct !DILexicalBlock(scope: !64, file: !2, line: 19, column: 7)
!71 = !DILocation(line: 19, column: 9, scope: !70)
!72 = !DILocation(line: 20, column: 5, scope: !73)
!73 = distinct !DILexicalBlock(scope: !70, file: !2, line: 19, column: 14)
!74 = !DILocation(line: 22, column: 14, scope: !64)
!75 = !DILocation(line: 22, column: 16, scope: !64)
!76 = !DILocation(line: 22, column: 10, scope: !64)
!77 = !DILocation(line: 22, column: 27, scope: !64)
!78 = !DILocation(line: 22, column: 29, scope: !64)
!79 = !DILocation(line: 22, column: 23, scope: !64)
!80 = !DILocation(line: 22, column: 21, scope: !64)
!81 = !DILocation(line: 22, column: 3, scope: !64)
!82 = !DILocation(line: 23, column: 1, scope: !64)
!83 = distinct !DISubprogram(name: "fibFP", scope: !2, file: !2, line: 25, type: !84, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !40)
!84 = !DISubroutineType(types: !85)
!85 = !{!86, !86}
!86 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!87 = !DILocalVariable(name: "n", arg: 1, scope: !83, file: !2, line: 25, type: !86)
!88 = !DILocation(line: 25, column: 21, scope: !83)
!89 = !DILocation(line: 26, column: 7, scope: !90)
!90 = distinct !DILexicalBlock(scope: !83, file: !2, line: 26, column: 7)
!91 = !DILocation(line: 26, column: 9, scope: !90)
!92 = !DILocation(line: 27, column: 5, scope: !93)
!93 = distinct !DILexicalBlock(scope: !90, file: !2, line: 26, column: 16)
!94 = !DILocation(line: 29, column: 16, scope: !83)
!95 = !DILocation(line: 29, column: 18, scope: !83)
!96 = !DILocation(line: 29, column: 10, scope: !83)
!97 = !DILocation(line: 29, column: 33, scope: !83)
!98 = !DILocation(line: 29, column: 35, scope: !83)
!99 = !DILocation(line: 29, column: 27, scope: !83)
!100 = !DILocation(line: 29, column: 25, scope: !83)
!101 = !DILocation(line: 29, column: 3, scope: !83)
!102 = !DILocation(line: 30, column: 1, scope: !83)
!103 = distinct !DISubprogram(name: "tak", scope: !2, file: !2, line: 32, type: !104, scopeLine: 32, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !40)
!104 = !DISubroutineType(types: !105)
!105 = !{!39, !39, !39, !39}
!106 = !DILocalVariable(name: "x", arg: 1, scope: !103, file: !2, line: 32, type: !39)
!107 = !DILocation(line: 32, column: 13, scope: !103)
!108 = !DILocalVariable(name: "y", arg: 2, scope: !103, file: !2, line: 32, type: !39)
!109 = !DILocation(line: 32, column: 20, scope: !103)
!110 = !DILocalVariable(name: "z", arg: 3, scope: !103, file: !2, line: 32, type: !39)
!111 = !DILocation(line: 32, column: 27, scope: !103)
!112 = !DILocation(line: 33, column: 7, scope: !113)
!113 = distinct !DILexicalBlock(scope: !103, file: !2, line: 33, column: 7)
!114 = !DILocation(line: 33, column: 11, scope: !113)
!115 = !DILocation(line: 33, column: 9, scope: !113)
!116 = !DILocation(line: 34, column: 20, scope: !117)
!117 = distinct !DILexicalBlock(scope: !113, file: !2, line: 33, column: 14)
!118 = !DILocation(line: 34, column: 22, scope: !117)
!119 = !DILocation(line: 34, column: 27, scope: !117)
!120 = !DILocation(line: 34, column: 30, scope: !117)
!121 = !DILocation(line: 34, column: 16, scope: !117)
!122 = !DILocation(line: 34, column: 38, scope: !117)
!123 = !DILocation(line: 34, column: 40, scope: !117)
!124 = !DILocation(line: 34, column: 45, scope: !117)
!125 = !DILocation(line: 34, column: 48, scope: !117)
!126 = !DILocation(line: 34, column: 34, scope: !117)
!127 = !DILocation(line: 34, column: 56, scope: !117)
!128 = !DILocation(line: 34, column: 58, scope: !117)
!129 = !DILocation(line: 34, column: 63, scope: !117)
!130 = !DILocation(line: 34, column: 66, scope: !117)
!131 = !DILocation(line: 34, column: 52, scope: !117)
!132 = !DILocation(line: 34, column: 12, scope: !117)
!133 = !DILocation(line: 34, column: 5, scope: !117)
!134 = !DILocation(line: 36, column: 10, scope: !103)
!135 = !DILocation(line: 36, column: 3, scope: !103)
!136 = !DILocation(line: 37, column: 1, scope: !103)
!137 = distinct !DISubprogram(name: "takFP", scope: !2, file: !2, line: 39, type: !138, scopeLine: 39, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !40)
!138 = !DISubroutineType(types: !139)
!139 = !{!86, !86, !86, !86}
!140 = !DILocalVariable(name: "x", arg: 1, scope: !137, file: !2, line: 39, type: !86)
!141 = !DILocation(line: 39, column: 21, scope: !137)
!142 = !DILocalVariable(name: "y", arg: 2, scope: !137, file: !2, line: 39, type: !86)
!143 = !DILocation(line: 39, column: 31, scope: !137)
!144 = !DILocalVariable(name: "z", arg: 3, scope: !137, file: !2, line: 39, type: !86)
!145 = !DILocation(line: 39, column: 41, scope: !137)
!146 = !DILocation(line: 40, column: 9, scope: !147)
!147 = distinct !DILexicalBlock(scope: !137, file: !2, line: 40, column: 9)
!148 = !DILocation(line: 40, column: 13, scope: !147)
!149 = !DILocation(line: 40, column: 11, scope: !147)
!150 = !DILocation(line: 41, column: 29, scope: !147)
!151 = !DILocation(line: 41, column: 30, scope: !147)
!152 = !DILocation(line: 41, column: 36, scope: !147)
!153 = !DILocation(line: 41, column: 39, scope: !147)
!154 = !DILocation(line: 41, column: 23, scope: !147)
!155 = !DILocation(line: 41, column: 49, scope: !147)
!156 = !DILocation(line: 41, column: 50, scope: !147)
!157 = !DILocation(line: 41, column: 56, scope: !147)
!158 = !DILocation(line: 41, column: 59, scope: !147)
!159 = !DILocation(line: 41, column: 43, scope: !147)
!160 = !DILocation(line: 41, column: 69, scope: !147)
!161 = !DILocation(line: 41, column: 70, scope: !147)
!162 = !DILocation(line: 41, column: 76, scope: !147)
!163 = !DILocation(line: 41, column: 79, scope: !147)
!164 = !DILocation(line: 41, column: 63, scope: !147)
!165 = !DILocation(line: 41, column: 16, scope: !147)
!166 = !DILocation(line: 41, column: 9, scope: !147)
!167 = !DILocation(line: 42, column: 12, scope: !137)
!168 = !DILocation(line: 42, column: 5, scope: !137)
!169 = !DILocation(line: 43, column: 1, scope: !137)
!170 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 45, type: !171, scopeLine: 45, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !40)
!171 = !DISubroutineType(types: !172)
!172 = !{!39, !39, !173}
!173 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !174, size: 64)
!174 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!175 = !DILocalVariable(name: "argc", arg: 1, scope: !170, file: !2, line: 45, type: !39)
!176 = !DILocation(line: 45, column: 14, scope: !170)
!177 = !DILocalVariable(name: "argv", arg: 2, scope: !170, file: !2, line: 45, type: !173)
!178 = !DILocation(line: 45, column: 28, scope: !170)
!179 = !DILocalVariable(name: "n", scope: !170, file: !2, line: 46, type: !39)
!180 = !DILocation(line: 46, column: 7, scope: !170)
!181 = !DILocation(line: 48, column: 29, scope: !170)
!182 = !DILocation(line: 48, column: 31, scope: !170)
!183 = !DILocation(line: 48, column: 43, scope: !170)
!184 = !DILocation(line: 48, column: 44, scope: !170)
!185 = !DILocation(line: 48, column: 36, scope: !170)
!186 = !DILocation(line: 48, column: 3, scope: !170)
!187 = !DILocation(line: 49, column: 38, scope: !170)
!188 = !DILocation(line: 49, column: 36, scope: !170)
!189 = !DILocation(line: 49, column: 52, scope: !170)
!190 = !DILocation(line: 49, column: 51, scope: !170)
!191 = !DILocation(line: 49, column: 41, scope: !170)
!192 = !DILocation(line: 49, column: 3, scope: !170)
!193 = !DILocation(line: 50, column: 37, scope: !170)
!194 = !DILocation(line: 50, column: 35, scope: !170)
!195 = !DILocation(line: 50, column: 44, scope: !170)
!196 = !DILocation(line: 50, column: 42, scope: !170)
!197 = !DILocation(line: 50, column: 47, scope: !170)
!198 = !DILocation(line: 50, column: 56, scope: !170)
!199 = !DILocation(line: 50, column: 55, scope: !170)
!200 = !DILocation(line: 50, column: 61, scope: !170)
!201 = !DILocation(line: 50, column: 60, scope: !170)
!202 = !DILocation(line: 50, column: 64, scope: !170)
!203 = !DILocation(line: 50, column: 50, scope: !170)
!204 = !DILocation(line: 50, column: 3, scope: !170)
!205 = !DILocation(line: 51, column: 26, scope: !170)
!206 = !DILocation(line: 51, column: 3, scope: !170)
!207 = !DILocation(line: 52, column: 38, scope: !170)
!208 = !DILocation(line: 52, column: 3, scope: !170)
!209 = !DILocation(line: 54, column: 3, scope: !170)
