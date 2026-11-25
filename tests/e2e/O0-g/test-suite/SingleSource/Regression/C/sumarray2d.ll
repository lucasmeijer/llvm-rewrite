; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/sumarray2d.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/sumarray2d.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/sumarray2d.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [23 x i8] c"Sum(Array[%d,%d] = %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @SumArray(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !16 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !26, !DIExpression(), !27)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !28, !DIExpression(), !29)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !30, !DIExpression(), !31)
    #dbg_declare(ptr %7, !32, !DIExpression(), !33)
    #dbg_declare(ptr %8, !34, !DIExpression(), !35)
    #dbg_declare(ptr %9, !36, !DIExpression(), !37)
  store i32 0, ptr %9, align 4, !dbg !37
  store i32 0, ptr %7, align 4, !dbg !38
  br label %10, !dbg !40

10:                                               ; preds = %34, %3
  %11 = load i32, ptr %7, align 4, !dbg !41
  %12 = load i32, ptr %5, align 4, !dbg !43
  %13 = icmp ult i32 %11, %12, !dbg !44
  br i1 %13, label %14, label %37, !dbg !45

14:                                               ; preds = %10
  store i32 0, ptr %8, align 4, !dbg !46
  br label %15, !dbg !48

15:                                               ; preds = %30, %14
  %16 = load i32, ptr %8, align 4, !dbg !49
  %17 = load i32, ptr %6, align 4, !dbg !51
  %18 = icmp ult i32 %16, %17, !dbg !52
  br i1 %18, label %19, label %33, !dbg !53

19:                                               ; preds = %15
  %20 = load ptr, ptr %4, align 8, !dbg !54
  %21 = load i32, ptr %7, align 4, !dbg !55
  %22 = zext i32 %21 to i64, !dbg !54
  %23 = getelementptr inbounds nuw [100 x i32], ptr %20, i64 %22, !dbg !54
  %24 = load i32, ptr %8, align 4, !dbg !56
  %25 = zext i32 %24 to i64, !dbg !54
  %26 = getelementptr inbounds nuw [100 x i32], ptr %23, i64 0, i64 %25, !dbg !54
  %27 = load i32, ptr %26, align 4, !dbg !54
  %28 = load i32, ptr %9, align 4, !dbg !57
  %29 = add nsw i32 %28, %27, !dbg !57
  store i32 %29, ptr %9, align 4, !dbg !57
  br label %30, !dbg !58

30:                                               ; preds = %19
  %31 = load i32, ptr %8, align 4, !dbg !59
  %32 = add i32 %31, 1, !dbg !59
  store i32 %32, ptr %8, align 4, !dbg !59
  br label %15, !dbg !60, !llvm.loop !61

33:                                               ; preds = %15
  br label %34, !dbg !62

34:                                               ; preds = %33
  %35 = load i32, ptr %7, align 4, !dbg !64
  %36 = add i32 %35, 1, !dbg !64
  store i32 %36, ptr %7, align 4, !dbg !64
  br label %10, !dbg !65, !llvm.loop !66

37:                                               ; preds = %10
  %38 = load i32, ptr %9, align 4, !dbg !68
  ret i32 %38, !dbg !69
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !70 {
  %1 = alloca i32, align 4
  %2 = alloca [100 x [100 x i32]], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !73, !DIExpression(), !76)
    #dbg_declare(ptr %3, !77, !DIExpression(), !78)
    #dbg_declare(ptr %4, !79, !DIExpression(), !80)
  store i32 0, ptr %3, align 4, !dbg !81
  br label %5, !dbg !83

5:                                                ; preds = %17, %0
  %6 = load i32, ptr %3, align 4, !dbg !84
  %7 = icmp ult i32 %6, 100, !dbg !86
  br i1 %7, label %8, label %20, !dbg !87

8:                                                ; preds = %5
  %9 = load i32, ptr %3, align 4, !dbg !88
  %10 = sub i32 0, %9, !dbg !89
  %11 = load i32, ptr %3, align 4, !dbg !90
  %12 = zext i32 %11 to i64, !dbg !91
  %13 = getelementptr inbounds nuw [100 x [100 x i32]], ptr %2, i64 0, i64 %12, !dbg !91
  %14 = load i32, ptr %3, align 4, !dbg !92
  %15 = zext i32 %14 to i64, !dbg !91
  %16 = getelementptr inbounds nuw [100 x i32], ptr %13, i64 0, i64 %15, !dbg !91
  store i32 %10, ptr %16, align 4, !dbg !93
  br label %17, !dbg !91

17:                                               ; preds = %8
  %18 = load i32, ptr %3, align 4, !dbg !94
  %19 = add i32 %18, 1, !dbg !94
  store i32 %19, ptr %3, align 4, !dbg !94
  br label %5, !dbg !95, !llvm.loop !96

20:                                               ; preds = %5
  store i32 0, ptr %3, align 4, !dbg !98
  br label %21, !dbg !100

21:                                               ; preds = %47, %20
  %22 = load i32, ptr %3, align 4, !dbg !101
  %23 = icmp ult i32 %22, 100, !dbg !103
  br i1 %23, label %24, label %50, !dbg !104

24:                                               ; preds = %21
  store i32 0, ptr %4, align 4, !dbg !105
  br label %25, !dbg !107

25:                                               ; preds = %43, %24
  %26 = load i32, ptr %4, align 4, !dbg !108
  %27 = icmp ult i32 %26, 100, !dbg !110
  br i1 %27, label %28, label %46, !dbg !111

28:                                               ; preds = %25
  %29 = load i32, ptr %4, align 4, !dbg !112
  %30 = load i32, ptr %3, align 4, !dbg !114
  %31 = icmp ne i32 %29, %30, !dbg !115
  br i1 %31, label %32, label %42, !dbg !115

32:                                               ; preds = %28
  %33 = load i32, ptr %3, align 4, !dbg !116
  %34 = load i32, ptr %4, align 4, !dbg !117
  %35 = add i32 %33, %34, !dbg !118
  %36 = load i32, ptr %3, align 4, !dbg !119
  %37 = zext i32 %36 to i64, !dbg !120
  %38 = getelementptr inbounds nuw [100 x [100 x i32]], ptr %2, i64 0, i64 %37, !dbg !120
  %39 = load i32, ptr %4, align 4, !dbg !121
  %40 = zext i32 %39 to i64, !dbg !120
  %41 = getelementptr inbounds nuw [100 x i32], ptr %38, i64 0, i64 %40, !dbg !120
  store i32 %35, ptr %41, align 4, !dbg !122
  br label %42, !dbg !120

42:                                               ; preds = %32, %28
  br label %43, !dbg !114

43:                                               ; preds = %42
  %44 = load i32, ptr %4, align 4, !dbg !123
  %45 = add i32 %44, 1, !dbg !123
  store i32 %45, ptr %4, align 4, !dbg !123
  br label %25, !dbg !124, !llvm.loop !125

46:                                               ; preds = %25
  br label %47, !dbg !126

47:                                               ; preds = %46
  %48 = load i32, ptr %3, align 4, !dbg !127
  %49 = add i32 %48, 1, !dbg !127
  store i32 %49, ptr %3, align 4, !dbg !127
  br label %21, !dbg !128, !llvm.loop !129

50:                                               ; preds = %21
  %51 = getelementptr inbounds [100 x [100 x i32]], ptr %2, i64 0, i64 0, !dbg !131
  %52 = call i32 @SumArray(ptr noundef %51, i32 noundef 100, i32 noundef 100), !dbg !132
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef 100, i32 noundef 100, i32 noundef %52), !dbg !133
  ret i32 0, !dbg !134
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 27, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/sumarray2d.c", directory: ".", checksumkind: CSK_MD5, checksum: "ed6540a7bad9edaf7394114cad7df14a")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 23)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "SumArray", scope: !2, file: !2, line: 4, type: !17, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !25)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20, !24, !24}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, size: 3200, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 100)
!24 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!25 = !{}
!26 = !DILocalVariable(name: "Array", arg: 1, scope: !16, file: !2, line: 4, type: !20)
!27 = !DILocation(line: 4, column: 18, scope: !16)
!28 = !DILocalVariable(name: "NumI", arg: 2, scope: !16, file: !2, line: 4, type: !24)
!29 = !DILocation(line: 4, column: 45, scope: !16)
!30 = !DILocalVariable(name: "NumJ", arg: 3, scope: !16, file: !2, line: 4, type: !24)
!31 = !DILocation(line: 4, column: 64, scope: !16)
!32 = !DILocalVariable(name: "i", scope: !16, file: !2, line: 5, type: !24)
!33 = !DILocation(line: 5, column: 12, scope: !16)
!34 = !DILocalVariable(name: "j", scope: !16, file: !2, line: 5, type: !24)
!35 = !DILocation(line: 5, column: 15, scope: !16)
!36 = !DILocalVariable(name: "Result", scope: !16, file: !2, line: 6, type: !19)
!37 = !DILocation(line: 6, column: 7, scope: !16)
!38 = !DILocation(line: 8, column: 10, scope: !39)
!39 = distinct !DILexicalBlock(scope: !16, file: !2, line: 8, column: 3)
!40 = !DILocation(line: 8, column: 8, scope: !39)
!41 = !DILocation(line: 8, column: 15, scope: !42)
!42 = distinct !DILexicalBlock(scope: !39, file: !2, line: 8, column: 3)
!43 = !DILocation(line: 8, column: 19, scope: !42)
!44 = !DILocation(line: 8, column: 17, scope: !42)
!45 = !DILocation(line: 8, column: 3, scope: !39)
!46 = !DILocation(line: 9, column: 12, scope: !47)
!47 = distinct !DILexicalBlock(scope: !42, file: !2, line: 9, column: 5)
!48 = !DILocation(line: 9, column: 10, scope: !47)
!49 = !DILocation(line: 9, column: 17, scope: !50)
!50 = distinct !DILexicalBlock(scope: !47, file: !2, line: 9, column: 5)
!51 = !DILocation(line: 9, column: 21, scope: !50)
!52 = !DILocation(line: 9, column: 19, scope: !50)
!53 = !DILocation(line: 9, column: 5, scope: !47)
!54 = !DILocation(line: 10, column: 17, scope: !50)
!55 = !DILocation(line: 10, column: 23, scope: !50)
!56 = !DILocation(line: 10, column: 26, scope: !50)
!57 = !DILocation(line: 10, column: 14, scope: !50)
!58 = !DILocation(line: 10, column: 7, scope: !50)
!59 = !DILocation(line: 9, column: 28, scope: !50)
!60 = !DILocation(line: 9, column: 5, scope: !50)
!61 = distinct !{!61, !53, !62, !63}
!62 = !DILocation(line: 10, column: 27, scope: !47)
!63 = !{!"llvm.loop.mustprogress"}
!64 = !DILocation(line: 8, column: 26, scope: !42)
!65 = !DILocation(line: 8, column: 3, scope: !42)
!66 = distinct !{!66, !45, !67, !63}
!67 = !DILocation(line: 10, column: 27, scope: !39)
!68 = !DILocation(line: 12, column: 10, scope: !16)
!69 = !DILocation(line: 12, column: 3, scope: !16)
!70 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !71, scopeLine: 15, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !25)
!71 = !DISubroutineType(types: !72)
!72 = !{!19}
!73 = !DILocalVariable(name: "Array", scope: !70, file: !2, line: 16, type: !74)
!74 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, size: 320000, elements: !75)
!75 = !{!23, !23}
!76 = !DILocation(line: 16, column: 7, scope: !70)
!77 = !DILocalVariable(name: "i", scope: !70, file: !2, line: 17, type: !24)
!78 = !DILocation(line: 17, column: 16, scope: !70)
!79 = !DILocalVariable(name: "j", scope: !70, file: !2, line: 17, type: !24)
!80 = !DILocation(line: 17, column: 19, scope: !70)
!81 = !DILocation(line: 19, column: 10, scope: !82)
!82 = distinct !DILexicalBlock(scope: !70, file: !2, line: 19, column: 3)
!83 = !DILocation(line: 19, column: 8, scope: !82)
!84 = !DILocation(line: 19, column: 15, scope: !85)
!85 = distinct !DILexicalBlock(scope: !82, file: !2, line: 19, column: 3)
!86 = !DILocation(line: 19, column: 17, scope: !85)
!87 = !DILocation(line: 19, column: 3, scope: !82)
!88 = !DILocation(line: 20, column: 20, scope: !85)
!89 = !DILocation(line: 20, column: 19, scope: !85)
!90 = !DILocation(line: 20, column: 11, scope: !85)
!91 = !DILocation(line: 20, column: 5, scope: !85)
!92 = !DILocation(line: 20, column: 14, scope: !85)
!93 = !DILocation(line: 20, column: 17, scope: !85)
!94 = !DILocation(line: 19, column: 25, scope: !85)
!95 = !DILocation(line: 19, column: 3, scope: !85)
!96 = distinct !{!96, !87, !97, !63}
!97 = !DILocation(line: 20, column: 20, scope: !82)
!98 = !DILocation(line: 22, column: 10, scope: !99)
!99 = distinct !DILexicalBlock(scope: !70, file: !2, line: 22, column: 3)
!100 = !DILocation(line: 22, column: 8, scope: !99)
!101 = !DILocation(line: 22, column: 15, scope: !102)
!102 = distinct !DILexicalBlock(scope: !99, file: !2, line: 22, column: 3)
!103 = !DILocation(line: 22, column: 17, scope: !102)
!104 = !DILocation(line: 22, column: 3, scope: !99)
!105 = !DILocation(line: 23, column: 12, scope: !106)
!106 = distinct !DILexicalBlock(scope: !102, file: !2, line: 23, column: 5)
!107 = !DILocation(line: 23, column: 10, scope: !106)
!108 = !DILocation(line: 23, column: 17, scope: !109)
!109 = distinct !DILexicalBlock(scope: !106, file: !2, line: 23, column: 5)
!110 = !DILocation(line: 23, column: 19, scope: !109)
!111 = !DILocation(line: 23, column: 5, scope: !106)
!112 = !DILocation(line: 24, column: 11, scope: !113)
!113 = distinct !DILexicalBlock(scope: !109, file: !2, line: 24, column: 11)
!114 = !DILocation(line: 24, column: 16, scope: !113)
!115 = !DILocation(line: 24, column: 13, scope: !113)
!116 = !DILocation(line: 25, column: 23, scope: !113)
!117 = !DILocation(line: 25, column: 25, scope: !113)
!118 = !DILocation(line: 25, column: 24, scope: !113)
!119 = !DILocation(line: 25, column: 15, scope: !113)
!120 = !DILocation(line: 25, column: 9, scope: !113)
!121 = !DILocation(line: 25, column: 18, scope: !113)
!122 = !DILocation(line: 25, column: 21, scope: !113)
!123 = !DILocation(line: 23, column: 27, scope: !109)
!124 = !DILocation(line: 23, column: 5, scope: !109)
!125 = distinct !{!125, !111, !126, !63}
!126 = !DILocation(line: 25, column: 25, scope: !106)
!127 = !DILocation(line: 22, column: 25, scope: !102)
!128 = !DILocation(line: 22, column: 3, scope: !102)
!129 = distinct !{!129, !104, !130, !63}
!130 = !DILocation(line: 25, column: 25, scope: !99)
!131 = !DILocation(line: 27, column: 56, scope: !70)
!132 = !DILocation(line: 27, column: 47, scope: !70)
!133 = !DILocation(line: 27, column: 3, scope: !70)
!134 = !DILocation(line: 29, column: 3, scope: !70)
