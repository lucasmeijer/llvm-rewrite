; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"Total is %g\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local double @loop(ptr noundef %0, ptr noundef %1, i64 noundef %2) #0 !dbg !19 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca double, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !25, !DIExpression(), !26)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !27, !DIExpression(), !28)
  store i64 %2, ptr %6, align 8
    #dbg_declare(ptr %6, !29, !DIExpression(), !30)
    #dbg_declare(ptr %7, !31, !DIExpression(), !32)
    #dbg_declare(ptr %8, !33, !DIExpression(), !34)
  store double 0.000000e+00, ptr %8, align 8, !dbg !34
  store i64 0, ptr %7, align 8, !dbg !35
  br label %9, !dbg !37

9:                                                ; preds = %26, %3
  %10 = load i64, ptr %7, align 8, !dbg !38
  %11 = load i64, ptr %6, align 8, !dbg !40
  %12 = icmp slt i64 %10, %11, !dbg !41
  br i1 %12, label %13, label %29, !dbg !42

13:                                               ; preds = %9
  %14 = load ptr, ptr %4, align 8, !dbg !43
  %15 = load i64, ptr %7, align 8, !dbg !45
  %16 = getelementptr inbounds float, ptr %14, i64 %15, !dbg !43
  %17 = load float, ptr %16, align 4, !dbg !43
  %18 = fpext float %17 to double, !dbg !46
  %19 = load ptr, ptr %5, align 8, !dbg !47
  %20 = load i64, ptr %7, align 8, !dbg !48
  %21 = getelementptr inbounds float, ptr %19, i64 %20, !dbg !47
  %22 = load float, ptr %21, align 4, !dbg !47
  %23 = fpext float %22 to double, !dbg !49
  %24 = load double, ptr %8, align 8, !dbg !50
  %25 = call double @llvm.fmuladd.f64(double %18, double %23, double %24), !dbg !50
  store double %25, ptr %8, align 8, !dbg !50
  br label %26, !dbg !51

26:                                               ; preds = %13
  %27 = load i64, ptr %7, align 8, !dbg !52
  %28 = add nsw i64 %27, 1, !dbg !52
  store i64 %28, ptr %7, align 8, !dbg !52
  br label %9, !dbg !53, !llvm.loop !54

29:                                               ; preds = %9
  %30 = load double, ptr %8, align 8, !dbg !57
  ret double %30, !dbg !58
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !59 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca [2048 x float], align 16
  %9 = alloca [2048 x float], align 16
  %10 = alloca double, align 8
  %11 = alloca float, align 4
  %12 = alloca float, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !65, !DIExpression(), !66)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !67, !DIExpression(), !68)
    #dbg_declare(ptr %6, !69, !DIExpression(), !70)
    #dbg_declare(ptr %7, !71, !DIExpression(), !72)
    #dbg_declare(ptr %8, !73, !DIExpression(), !77)
    #dbg_declare(ptr %9, !78, !DIExpression(), !79)
    #dbg_declare(ptr %10, !80, !DIExpression(), !81)
  store double 0.000000e+00, ptr %10, align 8, !dbg !81
    #dbg_declare(ptr %11, !82, !DIExpression(), !83)
  store float 0.000000e+00, ptr %11, align 4, !dbg !83
    #dbg_declare(ptr %12, !84, !DIExpression(), !85)
  store float 1.000000e+00, ptr %12, align 4, !dbg !85
  store i32 0, ptr %6, align 4, !dbg !86
  br label %13, !dbg !88

13:                                               ; preds = %54, %2
  %14 = load i32, ptr %6, align 4, !dbg !89
  %15 = icmp slt i32 %14, 500000, !dbg !91
  br i1 %15, label %16, label %57, !dbg !92

16:                                               ; preds = %13
  %17 = load i32, ptr %6, align 4, !dbg !93
  %18 = srem i32 %17, 10, !dbg !96
  %19 = icmp ne i32 %18, 0, !dbg !96
  br i1 %19, label %20, label %21, !dbg !96

20:                                               ; preds = %16
  store float 0.000000e+00, ptr %11, align 4, !dbg !97
  store float 1.000000e+00, ptr %12, align 4, !dbg !99
  br label %26, !dbg !100

21:                                               ; preds = %16
  %22 = load float, ptr %11, align 4, !dbg !101
  %23 = fadd float %22, 1.000000e-01, !dbg !101
  store float %23, ptr %11, align 4, !dbg !101
  %24 = load float, ptr %12, align 4, !dbg !103
  %25 = fadd float %24, 2.000000e-01, !dbg !103
  store float %25, ptr %12, align 4, !dbg !103
  br label %26

26:                                               ; preds = %21, %20
  store i32 0, ptr %7, align 4, !dbg !104
  br label %27, !dbg !106

27:                                               ; preds = %45, %26
  %28 = load i32, ptr %7, align 4, !dbg !107
  %29 = icmp slt i32 %28, 2048, !dbg !109
  br i1 %29, label %30, label %48, !dbg !110

30:                                               ; preds = %27
  %31 = load float, ptr %11, align 4, !dbg !111
  %32 = load i32, ptr %7, align 4, !dbg !113
  %33 = sitofp i32 %32 to float, !dbg !114
  %34 = fadd float %31, %33, !dbg !115
  %35 = load i32, ptr %7, align 4, !dbg !116
  %36 = sext i32 %35 to i64, !dbg !117
  %37 = getelementptr inbounds [2048 x float], ptr %8, i64 0, i64 %36, !dbg !117
  store float %34, ptr %37, align 4, !dbg !118
  %38 = load float, ptr %12, align 4, !dbg !119
  %39 = load i32, ptr %7, align 4, !dbg !120
  %40 = sitofp i32 %39 to float, !dbg !121
  %41 = fadd float %38, %40, !dbg !122
  %42 = load i32, ptr %7, align 4, !dbg !123
  %43 = sext i32 %42 to i64, !dbg !124
  %44 = getelementptr inbounds [2048 x float], ptr %9, i64 0, i64 %43, !dbg !124
  store float %41, ptr %44, align 4, !dbg !125
  br label %45, !dbg !126

45:                                               ; preds = %30
  %46 = load i32, ptr %7, align 4, !dbg !127
  %47 = add nsw i32 %46, 1, !dbg !127
  store i32 %47, ptr %7, align 4, !dbg !127
  br label %27, !dbg !128, !llvm.loop !129

48:                                               ; preds = %27
  %49 = getelementptr inbounds [2048 x float], ptr %8, i64 0, i64 0, !dbg !131
  %50 = getelementptr inbounds [2048 x float], ptr %9, i64 0, i64 0, !dbg !132
  %51 = call double @loop(ptr noundef %49, ptr noundef %50, i64 noundef 2048), !dbg !133
  %52 = load double, ptr %10, align 8, !dbg !134
  %53 = fadd double %52, %51, !dbg !134
  store double %53, ptr %10, align 8, !dbg !134
  br label %54, !dbg !135

54:                                               ; preds = %48
  %55 = load i32, ptr %6, align 4, !dbg !136
  %56 = add nsw i32 %55, 1, !dbg !136
  store i32 %56, ptr %6, align 4, !dbg !136
  br label %13, !dbg !137, !llvm.loop !138

57:                                               ; preds = %13
  %58 = load double, ptr %10, align 8, !dbg !140
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %58), !dbg !141
  ret i32 0, !dbg !142
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!12, !13, !14, !15, !16, !17}
!llvm.ident = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 42, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c", directory: ".", checksumkind: CSK_MD5, checksum: "93d23dbab67005c142094c988bd9c9c6")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !11, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10}
!9 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!10 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!11 = !{!0}
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{i32 7, !"frame-pointer", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = distinct !DISubprogram(name: "loop", scope: !2, file: !2, line: 4, type: !20, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!20 = !DISubroutineType(types: !21)
!21 = !{!9, !22, !22, !23}
!22 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!23 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!24 = !{}
!25 = !DILocalVariable(name: "x", arg: 1, scope: !19, file: !2, line: 4, type: !22)
!26 = !DILocation(line: 4, column: 20, scope: !19)
!27 = !DILocalVariable(name: "y", arg: 2, scope: !19, file: !2, line: 4, type: !22)
!28 = !DILocation(line: 4, column: 30, scope: !19)
!29 = !DILocalVariable(name: "length", arg: 3, scope: !19, file: !2, line: 4, type: !23)
!30 = !DILocation(line: 4, column: 38, scope: !19)
!31 = !DILocalVariable(name: "i", scope: !19, file: !2, line: 5, type: !23)
!32 = !DILocation(line: 5, column: 8, scope: !19)
!33 = !DILocalVariable(name: "accumulator", scope: !19, file: !2, line: 6, type: !9)
!34 = !DILocation(line: 6, column: 10, scope: !19)
!35 = !DILocation(line: 7, column: 9, scope: !36)
!36 = distinct !DILexicalBlock(scope: !19, file: !2, line: 7, column: 3)
!37 = !DILocation(line: 7, column: 8, scope: !36)
!38 = !DILocation(line: 7, column: 13, scope: !39)
!39 = distinct !DILexicalBlock(scope: !36, file: !2, line: 7, column: 3)
!40 = !DILocation(line: 7, column: 15, scope: !39)
!41 = !DILocation(line: 7, column: 14, scope: !39)
!42 = !DILocation(line: 7, column: 3, scope: !36)
!43 = !DILocation(line: 8, column: 28, scope: !44)
!44 = distinct !DILexicalBlock(scope: !39, file: !2, line: 7, column: 28)
!45 = !DILocation(line: 8, column: 30, scope: !44)
!46 = !DILocation(line: 8, column: 20, scope: !44)
!47 = !DILocation(line: 8, column: 43, scope: !44)
!48 = !DILocation(line: 8, column: 45, scope: !44)
!49 = !DILocation(line: 8, column: 35, scope: !44)
!50 = !DILocation(line: 8, column: 17, scope: !44)
!51 = !DILocation(line: 9, column: 3, scope: !44)
!52 = !DILocation(line: 7, column: 23, scope: !39)
!53 = !DILocation(line: 7, column: 3, scope: !39)
!54 = distinct !{!54, !42, !55, !56}
!55 = !DILocation(line: 9, column: 3, scope: !36)
!56 = !{!"llvm.loop.mustprogress"}
!57 = !DILocation(line: 10, column: 10, scope: !19)
!58 = !DILocation(line: 10, column: 3, scope: !19)
!59 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !60, scopeLine: 19, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!60 = !DISubroutineType(types: !61)
!61 = !{!62, !62, !63}
!62 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!63 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !64, size: 64)
!64 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!65 = !DILocalVariable(name: "argc", arg: 1, scope: !59, file: !2, line: 19, type: !62)
!66 = !DILocation(line: 19, column: 14, scope: !59)
!67 = !DILocalVariable(name: "argv", arg: 2, scope: !59, file: !2, line: 19, type: !63)
!68 = !DILocation(line: 19, column: 26, scope: !59)
!69 = !DILocalVariable(name: "i", scope: !59, file: !2, line: 20, type: !62)
!70 = !DILocation(line: 20, column: 7, scope: !59)
!71 = !DILocalVariable(name: "j", scope: !59, file: !2, line: 20, type: !62)
!72 = !DILocation(line: 20, column: 10, scope: !59)
!73 = !DILocalVariable(name: "x", scope: !59, file: !2, line: 21, type: !74)
!74 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 65536, elements: !75)
!75 = !{!76}
!76 = !DISubrange(count: 2048)
!77 = !DILocation(line: 21, column: 9, scope: !59)
!78 = !DILocalVariable(name: "y", scope: !59, file: !2, line: 22, type: !74)
!79 = !DILocation(line: 22, column: 9, scope: !59)
!80 = !DILocalVariable(name: "total", scope: !59, file: !2, line: 23, type: !9)
!81 = !DILocation(line: 23, column: 10, scope: !59)
!82 = !DILocalVariable(name: "a", scope: !59, file: !2, line: 24, type: !10)
!83 = !DILocation(line: 24, column: 9, scope: !59)
!84 = !DILocalVariable(name: "b", scope: !59, file: !2, line: 25, type: !10)
!85 = !DILocation(line: 25, column: 9, scope: !59)
!86 = !DILocation(line: 27, column: 9, scope: !87)
!87 = distinct !DILexicalBlock(scope: !59, file: !2, line: 27, column: 3)
!88 = !DILocation(line: 27, column: 8, scope: !87)
!89 = !DILocation(line: 27, column: 13, scope: !90)
!90 = distinct !DILexicalBlock(scope: !87, file: !2, line: 27, column: 3)
!91 = !DILocation(line: 27, column: 14, scope: !90)
!92 = !DILocation(line: 27, column: 3, scope: !87)
!93 = !DILocation(line: 28, column: 9, scope: !94)
!94 = distinct !DILexicalBlock(scope: !95, file: !2, line: 28, column: 9)
!95 = distinct !DILexicalBlock(scope: !90, file: !2, line: 27, column: 27)
!96 = !DILocation(line: 28, column: 11, scope: !94)
!97 = !DILocation(line: 29, column: 9, scope: !98)
!98 = distinct !DILexicalBlock(scope: !94, file: !2, line: 28, column: 17)
!99 = !DILocation(line: 30, column: 9, scope: !98)
!100 = !DILocation(line: 31, column: 5, scope: !98)
!101 = !DILocation(line: 32, column: 9, scope: !102)
!102 = distinct !DILexicalBlock(scope: !94, file: !2, line: 31, column: 12)
!103 = !DILocation(line: 33, column: 9, scope: !102)
!104 = !DILocation(line: 35, column: 11, scope: !105)
!105 = distinct !DILexicalBlock(scope: !95, file: !2, line: 35, column: 5)
!106 = !DILocation(line: 35, column: 10, scope: !105)
!107 = !DILocation(line: 35, column: 15, scope: !108)
!108 = distinct !DILexicalBlock(scope: !105, file: !2, line: 35, column: 5)
!109 = !DILocation(line: 35, column: 16, scope: !108)
!110 = !DILocation(line: 35, column: 5, scope: !105)
!111 = !DILocation(line: 36, column: 14, scope: !112)
!112 = distinct !DILexicalBlock(scope: !108, file: !2, line: 35, column: 28)
!113 = !DILocation(line: 36, column: 25, scope: !112)
!114 = !DILocation(line: 36, column: 18, scope: !112)
!115 = !DILocation(line: 36, column: 16, scope: !112)
!116 = !DILocation(line: 36, column: 9, scope: !112)
!117 = !DILocation(line: 36, column: 7, scope: !112)
!118 = !DILocation(line: 36, column: 12, scope: !112)
!119 = !DILocation(line: 37, column: 14, scope: !112)
!120 = !DILocation(line: 37, column: 25, scope: !112)
!121 = !DILocation(line: 37, column: 18, scope: !112)
!122 = !DILocation(line: 37, column: 16, scope: !112)
!123 = !DILocation(line: 37, column: 9, scope: !112)
!124 = !DILocation(line: 37, column: 7, scope: !112)
!125 = !DILocation(line: 37, column: 12, scope: !112)
!126 = !DILocation(line: 38, column: 5, scope: !112)
!127 = !DILocation(line: 35, column: 23, scope: !108)
!128 = !DILocation(line: 35, column: 5, scope: !108)
!129 = distinct !{!129, !110, !130, !56}
!130 = !DILocation(line: 38, column: 5, scope: !105)
!131 = !DILocation(line: 39, column: 19, scope: !95)
!132 = !DILocation(line: 39, column: 22, scope: !95)
!133 = !DILocation(line: 39, column: 14, scope: !95)
!134 = !DILocation(line: 39, column: 11, scope: !95)
!135 = !DILocation(line: 40, column: 3, scope: !95)
!136 = !DILocation(line: 27, column: 22, scope: !90)
!137 = !DILocation(line: 27, column: 3, scope: !90)
!138 = distinct !{!138, !92, !139, !56}
!139 = !DILocation(line: 40, column: 3, scope: !87)
!140 = !DILocation(line: 42, column: 27, scope: !59)
!141 = !DILocation(line: 42, column: 3, scope: !59)
!142 = !DILocation(line: 44, column: 3, scope: !59)
