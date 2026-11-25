; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@max_i = dso_local global i32 65536, align 4, !dbg !0
@.str = private unnamed_addr constant [2 x i8] c"*\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [2 x i8] c" \00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !13

; Function Attrs: noinline nounwind uwtable
define dso_local double @sqr(double noundef %0) #0 !dbg !23 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !28, !DIExpression(), !29)
  %3 = load double, ptr %2, align 8, !dbg !30
  %4 = load double, ptr %2, align 8, !dbg !31
  %5 = fmul double %3, %4, !dbg !32
  ret double %5, !dbg !33
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @cnorm2(double noundef %0, double noundef %1) #0 !dbg !34 {
  %3 = alloca { double, double }, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !38, !DIExpression(), !39)
  %6 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !40
  %7 = load double, ptr %6, align 8, !dbg !40
  %8 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !40
  %9 = load double, ptr %8, align 8, !dbg !40
  %10 = call double @sqr(double noundef %7), !dbg !41
  %11 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !42
  %12 = load double, ptr %11, align 8, !dbg !42
  %13 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !42
  %14 = load double, ptr %13, align 8, !dbg !42
  %15 = call double @sqr(double noundef %14), !dbg !43
  %16 = fadd double %10, %15, !dbg !44
  ret double %16, !dbg !45
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @loop(double noundef %0, double noundef %1) #0 !dbg !46 {
  %3 = alloca { double, double }, align 8
  %4 = alloca { double, double }, align 8
  %5 = alloca i32, align 4
  %6 = alloca { double, double }, align 8
  %7 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %7, align 8
  %8 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %8, align 8
    #dbg_declare(ptr %3, !49, !DIExpression(), !50)
    #dbg_declare(ptr %4, !51, !DIExpression(), !52)
  %9 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !53
  %10 = load double, ptr %9, align 8, !dbg !53
  %11 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !53
  %12 = load double, ptr %11, align 8, !dbg !53
  %13 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !52
  %14 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !52
  store double %10, ptr %13, align 8, !dbg !52
  store double %12, ptr %14, align 8, !dbg !52
    #dbg_declare(ptr %5, !54, !DIExpression(), !55)
  store i32 1, ptr %5, align 4, !dbg !55
  br label %15, !dbg !56

15:                                               ; preds = %57, %2
  %16 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !57
  %17 = load double, ptr %16, align 8, !dbg !57
  %18 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !57
  %19 = load double, ptr %18, align 8, !dbg !57
  %20 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !58
  %21 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !58
  store double %17, ptr %20, align 8, !dbg !58
  store double %19, ptr %21, align 8, !dbg !58
  %22 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !58
  %23 = load double, ptr %22, align 8, !dbg !58
  %24 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !58
  %25 = load double, ptr %24, align 8, !dbg !58
  %26 = call double @cnorm2(double noundef %23, double noundef %25), !dbg !58
  %27 = fcmp ole double %26, 4.000000e+00, !dbg !59
  br i1 %27, label %28, label %33, !dbg !60

28:                                               ; preds = %15
  %29 = load i32, ptr %5, align 4, !dbg !61
  %30 = add nsw i32 %29, 1, !dbg !61
  store i32 %30, ptr %5, align 4, !dbg !61
  %31 = load i32, ptr @max_i, align 4, !dbg !62
  %32 = icmp slt i32 %29, %31, !dbg !63
  br label %33

33:                                               ; preds = %28, %15
  %34 = phi i1 [ false, %15 ], [ %32, %28 ], !dbg !64
  br i1 %34, label %35, label %68, !dbg !56

35:                                               ; preds = %33
  %36 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !65
  %37 = load double, ptr %36, align 8, !dbg !65
  %38 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !65
  %39 = load double, ptr %38, align 8, !dbg !65
  %40 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !66
  %41 = load double, ptr %40, align 8, !dbg !66
  %42 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !66
  %43 = load double, ptr %42, align 8, !dbg !66
  %44 = fmul double %37, %41, !dbg !67
  %45 = fmul double %39, %43, !dbg !67
  %46 = fmul double %37, %43, !dbg !67
  %47 = fmul double %39, %41, !dbg !67
  %48 = fsub double %44, %45, !dbg !67
  %49 = fadd double %46, %47, !dbg !67
  %50 = fcmp uno double %48, %48, !dbg !67
  br i1 %50, label %51, label %57, !dbg !67, !prof !68

51:                                               ; preds = %35
  %52 = fcmp uno double %49, %49, !dbg !67
  br i1 %52, label %53, label %57, !dbg !67, !prof !68

53:                                               ; preds = %51
  %54 = call { double, double } @__muldc3(double noundef %37, double noundef %39, double noundef %41, double noundef %43) #2, !dbg !67
  %55 = extractvalue { double, double } %54, 0, !dbg !67
  %56 = extractvalue { double, double } %54, 1, !dbg !67
  br label %57, !dbg !67

57:                                               ; preds = %53, %51, %35
  %58 = phi double [ %48, %35 ], [ %48, %51 ], [ %55, %53 ], !dbg !67
  %59 = phi double [ %49, %35 ], [ %49, %51 ], [ %56, %53 ], !dbg !67
  %60 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !69
  %61 = load double, ptr %60, align 8, !dbg !69
  %62 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !69
  %63 = load double, ptr %62, align 8, !dbg !69
  %64 = fadd double %58, %61, !dbg !70
  %65 = fadd double %59, %63, !dbg !70
  %66 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !71
  %67 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !71
  store double %64, ptr %66, align 8, !dbg !71
  store double %65, ptr %67, align 8, !dbg !71
  br label %15, !dbg !56, !llvm.loop !72

68:                                               ; preds = %33
  %69 = load i32, ptr %5, align 4, !dbg !74
  ret i32 %69, !dbg !75
}

declare { double, double } @__muldc3(double, double, double, double)

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !76 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca { double, double }, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !79, !DIExpression(), !80)
    #dbg_declare(ptr %3, !81, !DIExpression(), !82)
  store i32 -39, ptr %3, align 4, !dbg !83
  br label %5, !dbg !85

5:                                                ; preds = %40, %0
  %6 = load i32, ptr %3, align 4, !dbg !86
  %7 = icmp slt i32 %6, 39, !dbg !88
  br i1 %7, label %8, label %43, !dbg !89

8:                                                ; preds = %5
  store i32 -39, ptr %2, align 4, !dbg !90
  br label %9, !dbg !93

9:                                                ; preds = %35, %8
  %10 = load i32, ptr %2, align 4, !dbg !94
  %11 = icmp slt i32 %10, 39, !dbg !96
  br i1 %11, label %12, label %38, !dbg !97

12:                                               ; preds = %9
  %13 = load i32, ptr %3, align 4, !dbg !98
  %14 = sitofp i32 %13 to double, !dbg !98
  %15 = fdiv double %14, 4.000000e+01, !dbg !99
  %16 = fsub double %15, 5.000000e-01, !dbg !100
  %17 = load i32, ptr %2, align 4, !dbg !101
  %18 = sitofp i32 %17 to double, !dbg !101
  %19 = fdiv double %18, 4.000000e+01, !dbg !102
  %20 = fmul double %19, 0.000000e+00, !dbg !103
  %21 = fmul double %19, 1.000000e+00, !dbg !103
  %22 = fadd double %16, %20, !dbg !104
  %23 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !105
  %24 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !105
  store double %22, ptr %23, align 8, !dbg !105
  store double %21, ptr %24, align 8, !dbg !105
  %25 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !105
  %26 = load double, ptr %25, align 8, !dbg !105
  %27 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !105
  %28 = load double, ptr %27, align 8, !dbg !105
  %29 = call i32 @loop(double noundef %26, double noundef %28), !dbg !105
  %30 = load i32, ptr @max_i, align 4, !dbg !106
  %31 = icmp sgt i32 %29, %30, !dbg !107
  %32 = zext i1 %31 to i64, !dbg !105
  %33 = select i1 %31, ptr @.str, ptr @.str.1, !dbg !105
  %34 = call i32 (ptr, ...) @printf(ptr noundef %33), !dbg !108
  br label %35, !dbg !108

35:                                               ; preds = %12
  %36 = load i32, ptr %2, align 4, !dbg !109
  %37 = add nsw i32 %36, 1, !dbg !109
  store i32 %37, ptr %2, align 4, !dbg !109
  br label %9, !dbg !110, !llvm.loop !111

38:                                               ; preds = %9
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !113
  br label %40, !dbg !114

40:                                               ; preds = %38
  %41 = load i32, ptr %3, align 4, !dbg !115
  %42 = add nsw i32 %41, 1, !dbg !115
  store i32 %42, ptr %3, align 4, !dbg !115
  br label %5, !dbg !116, !llvm.loop !117

43:                                               ; preds = %5
  ret i32 0, !dbg !119
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "max_i", scope: !2, file: !3, line: 5, type: !15, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c", directory: ".", checksumkind: CSK_MD5, checksum: "c9c5d3b06c634da8f7a0aa301e23503f")
!4 = !{!0, !5, !11, !13}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 23, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 16, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 2)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 23, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 24, type: !7, isLocal: true, isDefinition: true)
!15 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "sqr", scope: !3, file: !3, line: 7, type: !24, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{!26, !26}
!26 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!27 = !{}
!28 = !DILocalVariable(name: "x", arg: 1, scope: !23, file: !3, line: 7, type: !26)
!29 = !DILocation(line: 7, column: 19, scope: !23)
!30 = !DILocation(line: 7, column: 31, scope: !23)
!31 = !DILocation(line: 7, column: 33, scope: !23)
!32 = !DILocation(line: 7, column: 32, scope: !23)
!33 = !DILocation(line: 7, column: 24, scope: !23)
!34 = distinct !DISubprogram(name: "cnorm2", scope: !3, file: !3, line: 9, type: !35, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !27)
!35 = !DISubroutineType(types: !36)
!36 = !{!26, !37}
!37 = !DIBasicType(name: "complex", size: 128, encoding: DW_ATE_complex_float)
!38 = !DILocalVariable(name: "z", arg: 1, scope: !34, file: !3, line: 9, type: !37)
!39 = !DILocation(line: 9, column: 30, scope: !34)
!40 = !DILocation(line: 9, column: 52, scope: !34)
!41 = !DILocation(line: 9, column: 42, scope: !34)
!42 = !DILocation(line: 9, column: 68, scope: !34)
!43 = !DILocation(line: 9, column: 58, scope: !34)
!44 = !DILocation(line: 9, column: 56, scope: !34)
!45 = !DILocation(line: 9, column: 35, scope: !34)
!46 = distinct !DISubprogram(name: "loop", scope: !3, file: !3, line: 11, type: !47, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !27)
!47 = !DISubroutineType(types: !48)
!48 = !{!15, !37}
!49 = !DILocalVariable(name: "c", arg: 1, scope: !46, file: !3, line: 11, type: !37)
!50 = !DILocation(line: 11, column: 25, scope: !46)
!51 = !DILocalVariable(name: "z", scope: !46, file: !3, line: 12, type: !37)
!52 = !DILocation(line: 12, column: 20, scope: !46)
!53 = !DILocation(line: 12, column: 22, scope: !46)
!54 = !DILocalVariable(name: "i", scope: !46, file: !3, line: 13, type: !15)
!55 = !DILocation(line: 13, column: 9, scope: !46)
!56 = !DILocation(line: 14, column: 5, scope: !46)
!57 = !DILocation(line: 14, column: 19, scope: !46)
!58 = !DILocation(line: 14, column: 12, scope: !46)
!59 = !DILocation(line: 14, column: 22, scope: !46)
!60 = !DILocation(line: 14, column: 29, scope: !46)
!61 = !DILocation(line: 14, column: 33, scope: !46)
!62 = !DILocation(line: 14, column: 38, scope: !46)
!63 = !DILocation(line: 14, column: 36, scope: !46)
!64 = !DILocation(line: 0, scope: !46)
!65 = !DILocation(line: 15, column: 13, scope: !46)
!66 = !DILocation(line: 15, column: 15, scope: !46)
!67 = !DILocation(line: 15, column: 14, scope: !46)
!68 = !{!"branch_weights", i32 1, i32 1048575}
!69 = !DILocation(line: 15, column: 19, scope: !46)
!70 = !DILocation(line: 15, column: 17, scope: !46)
!71 = !DILocation(line: 15, column: 11, scope: !46)
!72 = distinct !{!72, !56, !69, !73}
!73 = !{!"llvm.loop.mustprogress"}
!74 = !DILocation(line: 16, column: 12, scope: !46)
!75 = !DILocation(line: 16, column: 5, scope: !46)
!76 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 19, type: !77, scopeLine: 19, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !27)
!77 = !DISubroutineType(types: !78)
!78 = !{!15}
!79 = !DILocalVariable(name: "i", scope: !76, file: !3, line: 20, type: !15)
!80 = !DILocation(line: 20, column: 7, scope: !76)
!81 = !DILocalVariable(name: "j", scope: !76, file: !3, line: 20, type: !15)
!82 = !DILocation(line: 20, column: 10, scope: !76)
!83 = !DILocation(line: 21, column: 12, scope: !84)
!84 = distinct !DILexicalBlock(scope: !76, file: !3, line: 21, column: 5)
!85 = !DILocation(line: 21, column: 10, scope: !84)
!86 = !DILocation(line: 21, column: 19, scope: !87)
!87 = distinct !DILexicalBlock(scope: !84, file: !3, line: 21, column: 5)
!88 = !DILocation(line: 21, column: 21, scope: !87)
!89 = !DILocation(line: 21, column: 5, scope: !84)
!90 = !DILocation(line: 22, column: 16, scope: !91)
!91 = distinct !DILexicalBlock(scope: !92, file: !3, line: 22, column: 9)
!92 = distinct !DILexicalBlock(scope: !87, file: !3, line: 21, column: 32)
!93 = !DILocation(line: 22, column: 14, scope: !91)
!94 = !DILocation(line: 22, column: 23, scope: !95)
!95 = distinct !DILexicalBlock(scope: !91, file: !3, line: 22, column: 9)
!96 = !DILocation(line: 22, column: 25, scope: !95)
!97 = !DILocation(line: 22, column: 9, scope: !91)
!98 = !DILocation(line: 23, column: 25, scope: !95)
!99 = !DILocation(line: 23, column: 26, scope: !95)
!100 = !DILocation(line: 23, column: 31, scope: !95)
!101 = !DILocation(line: 23, column: 38, scope: !95)
!102 = !DILocation(line: 23, column: 39, scope: !95)
!103 = !DILocation(line: 23, column: 44, scope: !95)
!104 = !DILocation(line: 23, column: 36, scope: !95)
!105 = !DILocation(line: 23, column: 20, scope: !95)
!106 = !DILocation(line: 23, column: 50, scope: !95)
!107 = !DILocation(line: 23, column: 48, scope: !95)
!108 = !DILocation(line: 23, column: 13, scope: !95)
!109 = !DILocation(line: 22, column: 31, scope: !95)
!110 = !DILocation(line: 22, column: 9, scope: !95)
!111 = distinct !{!111, !97, !112, !73}
!112 = !DILocation(line: 23, column: 67, scope: !91)
!113 = !DILocation(line: 24, column: 9, scope: !92)
!114 = !DILocation(line: 25, column: 5, scope: !92)
!115 = !DILocation(line: 21, column: 27, scope: !87)
!116 = !DILocation(line: 21, column: 5, scope: !87)
!117 = distinct !{!117, !89, !118, !73}
!118 = !DILocation(line: 25, column: 5, scope: !84)
!119 = !DILocation(line: 26, column: 5, scope: !76)
