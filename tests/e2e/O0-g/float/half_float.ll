; @source: tests/e2e/src/float/half_float.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/half_float.c'
source_filename = "tests/e2e/src/float/half_float.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@fs = internal global [10 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float 3.333330e-01, float -2.750000e+00, float 6.550400e+04, float 7.000000e+04, float f0x3727C5AC, float 6.100000e-05, float f0x322BCC77], align 16, !dbg !0
@.str = private unnamed_addr constant [20 x i8] c"%d: %a %a %a %d %d\0A\00", align 1, !dbg !10
@.str.1 = private unnamed_addr constant [8 x i8] c"acc %a\0A\00", align 1, !dbg !16
@.str.2 = private unnamed_addr constant [15 x i8] c"i %d %a %a %a\0A\00", align 1, !dbg !21

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !38 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca half, align 2
  %4 = alloca i32, align 4
  %5 = alloca half, align 2
  %6 = alloca i32, align 4
  %7 = alloca half, align 2
  %8 = alloca half, align 2
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !42, !DIExpression(), !43)
  store i32 10, ptr %2, align 4, !dbg !43
    #dbg_declare(ptr %3, !44, !DIExpression(), !45)
  store half 0.000000e+00, ptr %3, align 2, !dbg !45
    #dbg_declare(ptr %4, !46, !DIExpression(), !48)
  store i32 0, ptr %4, align 4, !dbg !48
  br label %9, !dbg !49

9:                                                ; preds = %47, %0
  %10 = load i32, ptr %4, align 4, !dbg !50
  %11 = load i32, ptr %2, align 4, !dbg !52
  %12 = icmp slt i32 %10, %11, !dbg !53
  br i1 %12, label %13, label %50, !dbg !54

13:                                               ; preds = %9
    #dbg_declare(ptr %5, !55, !DIExpression(), !57)
  %14 = load i32, ptr %4, align 4, !dbg !58
  %15 = sext i32 %14 to i64, !dbg !59
  %16 = getelementptr inbounds [10 x float], ptr @fs, i64 0, i64 %15, !dbg !59
  %17 = load volatile float, ptr %16, align 4, !dbg !59
  %18 = fptrunc float %17 to half, !dbg !60
  store half %18, ptr %5, align 2, !dbg !57
  %19 = load half, ptr %5, align 2, !dbg !61
  %20 = load half, ptr %3, align 2, !dbg !62
  %21 = call half @mad(half noundef %19, half noundef 5.000000e-01, half noundef %20), !dbg !63
  store half %21, ptr %3, align 2, !dbg !64
  %22 = load i32, ptr %4, align 4, !dbg !65
  %23 = load half, ptr %5, align 2, !dbg !66
  %24 = fpext half %23 to double, !dbg !67
  %25 = load half, ptr %5, align 2, !dbg !68
  %26 = call half @neg(half noundef %25), !dbg !69
  %27 = fpext half %26 to double, !dbg !70
  %28 = load half, ptr %5, align 2, !dbg !71
  %29 = fpext half %28 to float, !dbg !72
  %30 = fdiv float %29, 3.000000e+00, !dbg !72
  %31 = fptrunc float %30 to half, !dbg !72
  %32 = fpext half %31 to double, !dbg !73
  %33 = load half, ptr %5, align 2, !dbg !74
  %34 = fcmp olt half %33, 3.000000e+04, !dbg !75
  br i1 %34, label %35, label %41, !dbg !76

35:                                               ; preds = %13
  %36 = load half, ptr %5, align 2, !dbg !77
  %37 = fcmp ogt half %36, -3.000000e+04, !dbg !78
  br i1 %37, label %38, label %41, !dbg !79

38:                                               ; preds = %35
  %39 = load half, ptr %5, align 2, !dbg !80
  %40 = fptosi half %39 to i32, !dbg !81
  br label %42, !dbg !79

41:                                               ; preds = %35, %13
  br label %42, !dbg !79

42:                                               ; preds = %41, %38
  %43 = phi i32 [ %40, %38 ], [ 0, %41 ], !dbg !79
  %44 = load half, ptr %5, align 2, !dbg !82
  %45 = call i32 @less(half noundef %44, half noundef 1.000000e+00), !dbg !83
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %22, double noundef %24, double noundef %27, double noundef %32, i32 noundef %43, i32 noundef %45), !dbg !84
  br label %47, !dbg !85

47:                                               ; preds = %42
  %48 = load i32, ptr %4, align 4, !dbg !86
  %49 = add nsw i32 %48, 1, !dbg !86
  store i32 %49, ptr %4, align 4, !dbg !86
  br label %9, !dbg !87, !llvm.loop !88

50:                                               ; preds = %9
  %51 = load half, ptr %3, align 2, !dbg !91
  %52 = fpext half %51 to double, !dbg !92
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %52), !dbg !93
    #dbg_declare(ptr %6, !94, !DIExpression(), !96)
  store i32 -3, ptr %6, align 4, !dbg !96
  br label %54, !dbg !97

54:                                               ; preds = %75, %50
  %55 = load i32, ptr %6, align 4, !dbg !98
  %56 = icmp sle i32 %55, 3, !dbg !100
  br i1 %56, label %57, label %78, !dbg !101

57:                                               ; preds = %54
    #dbg_declare(ptr %7, !102, !DIExpression(), !104)
  %58 = load i32, ptr %6, align 4, !dbg !105
  %59 = mul nsw i32 %58, 1000, !dbg !106
  %60 = sitofp i32 %59 to half, !dbg !107
  store half %60, ptr %7, align 2, !dbg !104
    #dbg_declare(ptr %8, !108, !DIExpression(), !109)
  %61 = load i32, ptr %6, align 4, !dbg !110
  %62 = sitofp i32 %61 to double, !dbg !110
  %63 = fmul double %62, 1.000000e-01, !dbg !111
  %64 = fptrunc double %63 to half, !dbg !112
  store half %64, ptr %8, align 2, !dbg !109
  %65 = load i32, ptr %6, align 4, !dbg !113
  %66 = load half, ptr %7, align 2, !dbg !114
  %67 = fpext half %66 to double, !dbg !115
  %68 = load half, ptr %8, align 2, !dbg !116
  %69 = fpext half %68 to double, !dbg !117
  %70 = load i32, ptr %6, align 4, !dbg !118
  %71 = add nsw i32 %70, 3, !dbg !119
  %72 = uitofp i32 %71 to half, !dbg !120
  %73 = fpext half %72 to double, !dbg !121
  %74 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %65, double noundef %67, double noundef %69, double noundef %73), !dbg !122
  br label %75, !dbg !123

75:                                               ; preds = %57
  %76 = load i32, ptr %6, align 4, !dbg !124
  %77 = add nsw i32 %76, 1, !dbg !124
  store i32 %77, ptr %6, align 4, !dbg !124
  br label %54, !dbg !125, !llvm.loop !126

78:                                               ; preds = %54
  ret i32 0, !dbg !128
}

; Function Attrs: noinline nounwind uwtable
define internal half @mad(half noundef %0, half noundef %1, half noundef %2) #0 !dbg !129 {
  %4 = alloca half, align 2
  %5 = alloca half, align 2
  %6 = alloca half, align 2
  store half %0, ptr %4, align 2
    #dbg_declare(ptr %4, !132, !DIExpression(), !133)
  store half %1, ptr %5, align 2
    #dbg_declare(ptr %5, !134, !DIExpression(), !135)
  store half %2, ptr %6, align 2
    #dbg_declare(ptr %6, !136, !DIExpression(), !137)
  %7 = load half, ptr %4, align 2, !dbg !138
  %8 = fpext half %7 to float, !dbg !139
  %9 = load half, ptr %5, align 2, !dbg !140
  %10 = fpext half %9 to float, !dbg !139
  %11 = load half, ptr %6, align 2, !dbg !141
  %12 = fpext half %11 to float, !dbg !139
  %13 = call float @llvm.fmuladd.f32(float %8, float %10, float %12), !dbg !139
  %14 = fptrunc float %13 to half, !dbg !139
  ret half %14, !dbg !142
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal half @neg(half noundef %0) #0 !dbg !143 {
  %2 = alloca half, align 2
  store half %0, ptr %2, align 2
    #dbg_declare(ptr %2, !146, !DIExpression(), !147)
  %3 = load half, ptr %2, align 2, !dbg !148
  %4 = fpext half %3 to float, !dbg !149
  %5 = fneg float %4, !dbg !149
  %6 = fptrunc float %5 to half, !dbg !149
  ret half %6, !dbg !150
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @less(half noundef %0, half noundef %1) #0 !dbg !151 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2
    #dbg_declare(ptr %3, !154, !DIExpression(), !155)
  store half %1, ptr %4, align 2
    #dbg_declare(ptr %4, !156, !DIExpression(), !157)
  %5 = load half, ptr %3, align 2, !dbg !158
  %6 = load half, ptr %4, align 2, !dbg !159
  %7 = fcmp olt half %5, %6, !dbg !160
  %8 = zext i1 %7 to i32, !dbg !160
  ret i32 %8, !dbg !161
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!31, !32, !33, !34, !35, !36}
!llvm.ident = !{!37}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "fs", scope: !2, file: !3, line: 9, type: !26, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !9, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/float/half_float.c", directory: ".", checksumkind: CSK_MD5, checksum: "2d7244914aeb801fad3818ca38825cf3")
!4 = !{!5, !6, !7, !8}
!5 = !DIBasicType(name: "_Float16", size: 16, encoding: DW_ATE_float)
!6 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!7 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!8 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!9 = !{!10, !16, !21, !0}
!10 = !DIGlobalVariableExpression(var: !11, expr: !DIExpression())
!11 = distinct !DIGlobalVariable(scope: null, file: !3, line: 17, type: !12, isLocal: true, isDefinition: true)
!12 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 160, elements: !14)
!13 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!14 = !{!15}
!15 = !DISubrange(count: 20)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 20, type: !18, isLocal: true, isDefinition: true)
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 64, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 8)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !3, line: 24, type: !23, isLocal: true, isDefinition: true)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 120, elements: !24)
!24 = !{!25}
!25 = !DISubrange(count: 15)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !27, size: 320, elements: !29)
!27 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !28)
!28 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!29 = !{!30}
!30 = !DISubrange(count: 10)
!31 = !{i32 7, !"Dwarf Version", i32 5}
!32 = !{i32 2, !"Debug Info Version", i32 3}
!33 = !{i32 8, !"PIC Level", i32 2}
!34 = !{i32 7, !"PIE Level", i32 2}
!35 = !{i32 7, !"uwtable", i32 2}
!36 = !{i32 7, !"frame-pointer", i32 2}
!37 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!38 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 11, type: !39, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !41)
!39 = !DISubroutineType(types: !40)
!40 = !{!7}
!41 = !{}
!42 = !DILocalVariable(name: "n", scope: !38, file: !3, line: 12, type: !7)
!43 = !DILocation(line: 12, column: 9, scope: !38)
!44 = !DILocalVariable(name: "acc", scope: !38, file: !3, line: 13, type: !5)
!45 = !DILocation(line: 13, column: 14, scope: !38)
!46 = !DILocalVariable(name: "i", scope: !47, file: !3, line: 14, type: !7)
!47 = distinct !DILexicalBlock(scope: !38, file: !3, line: 14, column: 5)
!48 = !DILocation(line: 14, column: 14, scope: !47)
!49 = !DILocation(line: 14, column: 10, scope: !47)
!50 = !DILocation(line: 14, column: 21, scope: !51)
!51 = distinct !DILexicalBlock(scope: !47, file: !3, line: 14, column: 5)
!52 = !DILocation(line: 14, column: 25, scope: !51)
!53 = !DILocation(line: 14, column: 23, scope: !51)
!54 = !DILocation(line: 14, column: 5, scope: !47)
!55 = !DILocalVariable(name: "h", scope: !56, file: !3, line: 15, type: !5)
!56 = distinct !DILexicalBlock(scope: !51, file: !3, line: 14, column: 33)
!57 = !DILocation(line: 15, column: 18, scope: !56)
!58 = !DILocation(line: 15, column: 35, scope: !56)
!59 = !DILocation(line: 15, column: 32, scope: !56)
!60 = !DILocation(line: 15, column: 22, scope: !56)
!61 = !DILocation(line: 16, column: 19, scope: !56)
!62 = !DILocation(line: 16, column: 38, scope: !56)
!63 = !DILocation(line: 16, column: 15, scope: !56)
!64 = !DILocation(line: 16, column: 13, scope: !56)
!65 = !DILocation(line: 17, column: 40, scope: !56)
!66 = !DILocation(line: 17, column: 51, scope: !56)
!67 = !DILocation(line: 17, column: 43, scope: !56)
!68 = !DILocation(line: 17, column: 66, scope: !56)
!69 = !DILocation(line: 17, column: 62, scope: !56)
!70 = !DILocation(line: 17, column: 54, scope: !56)
!71 = !DILocation(line: 17, column: 79, scope: !56)
!72 = !DILocation(line: 17, column: 81, scope: !56)
!73 = !DILocation(line: 17, column: 70, scope: !56)
!74 = !DILocation(line: 17, column: 101, scope: !56)
!75 = !DILocation(line: 17, column: 103, scope: !56)
!76 = !DILocation(line: 17, column: 124, scope: !56)
!77 = !DILocation(line: 17, column: 127, scope: !56)
!78 = !DILocation(line: 17, column: 129, scope: !56)
!79 = !DILocation(line: 17, column: 100, scope: !56)
!80 = !DILocation(line: 17, column: 159, scope: !56)
!81 = !DILocation(line: 17, column: 154, scope: !56)
!82 = !DILocation(line: 18, column: 21, scope: !56)
!83 = !DILocation(line: 18, column: 16, scope: !56)
!84 = !DILocation(line: 17, column: 9, scope: !56)
!85 = !DILocation(line: 19, column: 5, scope: !56)
!86 = !DILocation(line: 14, column: 29, scope: !51)
!87 = !DILocation(line: 14, column: 5, scope: !51)
!88 = distinct !{!88, !54, !89, !90}
!89 = !DILocation(line: 19, column: 5, scope: !47)
!90 = !{!"llvm.loop.mustprogress"}
!91 = !DILocation(line: 20, column: 32, scope: !38)
!92 = !DILocation(line: 20, column: 24, scope: !38)
!93 = !DILocation(line: 20, column: 5, scope: !38)
!94 = !DILocalVariable(name: "i", scope: !95, file: !3, line: 21, type: !7)
!95 = distinct !DILexicalBlock(scope: !38, file: !3, line: 21, column: 5)
!96 = !DILocation(line: 21, column: 14, scope: !95)
!97 = !DILocation(line: 21, column: 10, scope: !95)
!98 = !DILocation(line: 21, column: 22, scope: !99)
!99 = distinct !DILexicalBlock(scope: !95, file: !3, line: 21, column: 5)
!100 = !DILocation(line: 21, column: 24, scope: !99)
!101 = !DILocation(line: 21, column: 5, scope: !95)
!102 = !DILocalVariable(name: "h", scope: !103, file: !3, line: 22, type: !5)
!103 = distinct !DILexicalBlock(scope: !99, file: !3, line: 21, column: 35)
!104 = !DILocation(line: 22, column: 18, scope: !103)
!105 = !DILocation(line: 22, column: 33, scope: !103)
!106 = !DILocation(line: 22, column: 35, scope: !103)
!107 = !DILocation(line: 22, column: 22, scope: !103)
!108 = !DILocalVariable(name: "d", scope: !103, file: !3, line: 23, type: !5)
!109 = !DILocation(line: 23, column: 18, scope: !103)
!110 = !DILocation(line: 23, column: 33, scope: !103)
!111 = !DILocation(line: 23, column: 35, scope: !103)
!112 = !DILocation(line: 23, column: 22, scope: !103)
!113 = !DILocation(line: 24, column: 35, scope: !103)
!114 = !DILocation(line: 24, column: 46, scope: !103)
!115 = !DILocation(line: 24, column: 38, scope: !103)
!116 = !DILocation(line: 24, column: 57, scope: !103)
!117 = !DILocation(line: 24, column: 49, scope: !103)
!118 = !DILocation(line: 24, column: 89, scope: !103)
!119 = !DILocation(line: 24, column: 91, scope: !103)
!120 = !DILocation(line: 24, column: 68, scope: !103)
!121 = !DILocation(line: 24, column: 60, scope: !103)
!122 = !DILocation(line: 24, column: 9, scope: !103)
!123 = !DILocation(line: 25, column: 5, scope: !103)
!124 = !DILocation(line: 21, column: 31, scope: !99)
!125 = !DILocation(line: 21, column: 5, scope: !99)
!126 = distinct !{!126, !101, !127, !90}
!127 = !DILocation(line: 25, column: 5, scope: !95)
!128 = !DILocation(line: 26, column: 5, scope: !38)
!129 = distinct !DISubprogram(name: "mad", scope: !3, file: !3, line: 5, type: !130, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !41)
!130 = !DISubroutineType(types: !131)
!131 = !{!5, !5, !5, !5}
!132 = !DILocalVariable(name: "a", arg: 1, scope: !129, file: !3, line: 5, type: !5)
!133 = !DILocation(line: 5, column: 30, scope: !129)
!134 = !DILocalVariable(name: "b", arg: 2, scope: !129, file: !3, line: 5, type: !5)
!135 = !DILocation(line: 5, column: 42, scope: !129)
!136 = !DILocalVariable(name: "c", arg: 3, scope: !129, file: !3, line: 5, type: !5)
!137 = !DILocation(line: 5, column: 54, scope: !129)
!138 = !DILocation(line: 5, column: 66, scope: !129)
!139 = !DILocation(line: 5, column: 72, scope: !129)
!140 = !DILocation(line: 5, column: 70, scope: !129)
!141 = !DILocation(line: 5, column: 74, scope: !129)
!142 = !DILocation(line: 5, column: 59, scope: !129)
!143 = distinct !DISubprogram(name: "neg", scope: !3, file: !3, line: 6, type: !144, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !41)
!144 = !DISubroutineType(types: !145)
!145 = !{!5, !5}
!146 = !DILocalVariable(name: "a", arg: 1, scope: !143, file: !3, line: 6, type: !5)
!147 = !DILocation(line: 6, column: 30, scope: !143)
!148 = !DILocation(line: 6, column: 43, scope: !143)
!149 = !DILocation(line: 6, column: 42, scope: !143)
!150 = !DILocation(line: 6, column: 35, scope: !143)
!151 = distinct !DISubprogram(name: "less", scope: !3, file: !3, line: 7, type: !152, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !41)
!152 = !DISubroutineType(types: !153)
!153 = !{!7, !5, !5}
!154 = !DILocalVariable(name: "a", arg: 1, scope: !151, file: !3, line: 7, type: !5)
!155 = !DILocation(line: 7, column: 26, scope: !151)
!156 = !DILocalVariable(name: "b", arg: 2, scope: !151, file: !3, line: 7, type: !5)
!157 = !DILocation(line: 7, column: 38, scope: !151)
!158 = !DILocation(line: 7, column: 50, scope: !151)
!159 = !DILocation(line: 7, column: 54, scope: !151)
!160 = !DILocation(line: 7, column: 52, scope: !151)
!161 = !DILocation(line: 7, column: 43, scope: !151)
