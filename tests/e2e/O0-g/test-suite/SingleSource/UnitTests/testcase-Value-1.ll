; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Value-1.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Value-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Value-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@b = dso_local global i16 1, align 2, !dbg !0
@d = dso_local global i16 5, align 2, !dbg !5
@h = dso_local global i16 1, align 2, !dbg !8
@e = dso_local global i32 1, align 4, !dbg !10
@f = dso_local global i32 20, align 4, !dbg !17
@g = dso_local global i32 1, align 4, !dbg !19
@j = dso_local global i32 1, align 4, !dbg !21
@c = dso_local global [6 x i8] zeroinitializer, align 1, !dbg !31
@a = dso_local global i8 0, align 1, !dbg !29
@.str = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !23

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !43 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !47, !DIExpression(), !48)
  store i32 8, ptr %2, align 4, !dbg !48
  br label %3, !dbg !49

3:                                                ; preds = %41, %0
  %4 = load i32, ptr @f, align 4, !dbg !50
  %5 = icmp ne i32 %4, 0, !dbg !53
  br i1 %5, label %6, label %44, !dbg !53

6:                                                ; preds = %3
  store i32 5, ptr @g, align 4, !dbg !54
  br label %7, !dbg !56

7:                                                ; preds = %37, %6
  %8 = load i32, ptr @g, align 4, !dbg !57
  %9 = icmp sle i32 %8, 32, !dbg !60
  br i1 %9, label %10, label %40, !dbg !61

10:                                               ; preds = %7
  store i32 6, ptr %2, align 4, !dbg !62
  br label %11, !dbg !64

11:                                               ; preds = %28, %10
  %12 = load i32, ptr %2, align 4, !dbg !65
  %13 = icmp slt i32 %12, -4, !dbg !68
  br i1 %13, label %14, label %31, !dbg !69

14:                                               ; preds = %11
  br label %15, !dbg !70

15:                                               ; preds = %26, %14
  %16 = load i16, ptr @d, align 2, !dbg !71
  %17 = sext i16 %16 to i32, !dbg !71
  %18 = icmp sgt i32 7, %17, !dbg !72
  br i1 %18, label %19, label %27, !dbg !70

19:                                               ; preds = %15
  %20 = load i16, ptr @b, align 2, !dbg !73
  %21 = sext i16 %20 to i64, !dbg !75
  %22 = getelementptr inbounds [6 x i8], ptr @c, i64 0, i64 %21, !dbg !75
  %23 = load i8, ptr %22, align 1, !dbg !75
  %24 = icmp ne i8 %23, 0, !dbg !75
  br i1 %24, label %25, label %26, !dbg !75

25:                                               ; preds = %19
  br label %27, !dbg !76

26:                                               ; preds = %19
  br label %15, !dbg !70, !llvm.loop !78

27:                                               ; preds = %25, %15
  br label %28, !dbg !70

28:                                               ; preds = %27
  %29 = load i32, ptr %2, align 4, !dbg !81
  %30 = add nsw i32 %29, 1, !dbg !81
  store i32 %30, ptr %2, align 4, !dbg !81
  br label %11, !dbg !82, !llvm.loop !83

31:                                               ; preds = %11
  br label %32, !dbg !84

32:                                               ; preds = %54, %31
    #dbg_label(!85, !86)
  %33 = load i32, ptr @j, align 4, !dbg !87
  %34 = icmp ne i32 %33, 0, !dbg !87
  br i1 %34, label %35, label %36, !dbg !87

35:                                               ; preds = %32
  br label %40, !dbg !89

36:                                               ; preds = %32
  br label %37, !dbg !91

37:                                               ; preds = %36
  %38 = load i32, ptr @g, align 4, !dbg !92
  %39 = add nsw i32 %38, 1, !dbg !92
  store i32 %39, ptr @g, align 4, !dbg !92
  br label %7, !dbg !93, !llvm.loop !94

40:                                               ; preds = %35, %7
  br label %41, !dbg !96

41:                                               ; preds = %40
  %42 = load i8, ptr @a, align 1, !dbg !97
  %43 = sext i8 %42 to i32, !dbg !97
  store i32 %43, ptr @f, align 4, !dbg !98
  br label %3, !dbg !99, !llvm.loop !100

44:                                               ; preds = %3
  store i32 0, ptr @e, align 4, !dbg !102
  br label %45, !dbg !103

45:                                               ; preds = %56, %44
  %46 = load i32, ptr @e, align 4, !dbg !104
  %47 = icmp ne i32 %46, 0, !dbg !107
  br i1 %47, label %48, label %57, !dbg !107

48:                                               ; preds = %45
  %49 = load i16, ptr @d, align 2, !dbg !108
  %50 = add i16 %49, 1, !dbg !108
  store i16 %50, ptr @d, align 2, !dbg !108
  br label %51, !dbg !110

51:                                               ; preds = %48
  %52 = load i16, ptr @h, align 2, !dbg !111
  %53 = icmp ne i16 %52, 0, !dbg !114
  br i1 %53, label %54, label %55, !dbg !114

54:                                               ; preds = %51
  br label %32, !dbg !115

55:                                               ; preds = %51
  br label %56, !dbg !116

56:                                               ; preds = %55
  store i32 900, ptr @e, align 4, !dbg !117
  br label %45, !dbg !118, !llvm.loop !119

57:                                               ; preds = %45
  %58 = load i32, ptr @e, align 4, !dbg !121
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %58), !dbg !122
  ret i32 0, !dbg !123
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!36, !37, !38, !39, !40, !41}
!llvm.ident = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 8, type: !7, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Value-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "7145e072293b0b25975c2de729af644b")
!4 = !{!0, !5, !8, !10, !17, !19, !21, !23, !29, !31}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 8, type: !7, isLocal: false, isDefinition: true)
!7 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!8 = !DIGlobalVariableExpression(var: !9, expr: !DIExpression())
!9 = distinct !DIGlobalVariable(name: "h", scope: !2, file: !3, line: 8, type: !7, isLocal: false, isDefinition: true)
!10 = !DIGlobalVariableExpression(var: !11, expr: !DIExpression())
!11 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 10, type: !12, isLocal: false, isDefinition: true)
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !13, line: 26, baseType: !14)
!13 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !15, line: 41, baseType: !16)
!15 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 10, type: !12, isLocal: false, isDefinition: true)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(name: "g", scope: !2, file: !3, line: 10, type: !12, isLocal: false, isDefinition: true)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(name: "j", scope: !2, file: !3, line: 10, type: !12, isLocal: false, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !3, line: 34, type: !25, isLocal: true, isDefinition: true)
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 24, elements: !27)
!26 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!27 = !{!28}
!28 = !DISubrange(count: 3)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 7, type: !26, isLocal: false, isDefinition: true)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 9, type: !33, isLocal: false, isDefinition: true)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 48, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 6)
!36 = !{i32 7, !"Dwarf Version", i32 5}
!37 = !{i32 2, !"Debug Info Version", i32 3}
!38 = !{i32 8, !"PIC Level", i32 2}
!39 = !{i32 7, !"PIE Level", i32 2}
!40 = !{i32 7, !"uwtable", i32 2}
!41 = !{i32 7, !"frame-pointer", i32 2}
!42 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!43 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 11, type: !44, scopeLine: 11, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !46)
!44 = !DISubroutineType(types: !45)
!45 = !{!12}
!46 = !{}
!47 = !DILocalVariable(name: "i", scope: !43, file: !3, line: 12, type: !12)
!48 = !DILocation(line: 12, column: 11, scope: !43)
!49 = !DILocation(line: 13, column: 3, scope: !43)
!50 = !DILocation(line: 13, column: 10, scope: !51)
!51 = distinct !DILexicalBlock(scope: !52, file: !3, line: 13, column: 3)
!52 = distinct !DILexicalBlock(scope: !43, file: !3, line: 13, column: 3)
!53 = !DILocation(line: 13, column: 3, scope: !52)
!54 = !DILocation(line: 14, column: 7, scope: !55)
!55 = distinct !DILexicalBlock(scope: !51, file: !3, line: 13, column: 20)
!56 = !DILocation(line: 15, column: 5, scope: !55)
!57 = !DILocation(line: 15, column: 12, scope: !58)
!58 = distinct !DILexicalBlock(scope: !59, file: !3, line: 15, column: 5)
!59 = distinct !DILexicalBlock(scope: !55, file: !3, line: 15, column: 5)
!60 = !DILocation(line: 15, column: 14, scope: !58)
!61 = !DILocation(line: 15, column: 5, scope: !59)
!62 = !DILocation(line: 16, column: 9, scope: !63)
!63 = distinct !DILexicalBlock(scope: !58, file: !3, line: 15, column: 26)
!64 = !DILocation(line: 17, column: 7, scope: !63)
!65 = !DILocation(line: 17, column: 14, scope: !66)
!66 = distinct !DILexicalBlock(scope: !67, file: !3, line: 17, column: 7)
!67 = distinct !DILexicalBlock(scope: !63, file: !3, line: 17, column: 7)
!68 = !DILocation(line: 17, column: 16, scope: !66)
!69 = !DILocation(line: 17, column: 7, scope: !67)
!70 = !DILocation(line: 18, column: 9, scope: !66)
!71 = !DILocation(line: 18, column: 20, scope: !66)
!72 = !DILocation(line: 18, column: 18, scope: !66)
!73 = !DILocation(line: 19, column: 17, scope: !74)
!74 = distinct !DILexicalBlock(scope: !66, file: !3, line: 19, column: 15)
!75 = !DILocation(line: 19, column: 15, scope: !74)
!76 = !DILocation(line: 20, column: 13, scope: !77)
!77 = distinct !DILexicalBlock(scope: !74, file: !3, line: 19, column: 21)
!78 = distinct !{!78, !70, !79, !80}
!79 = !DILocation(line: 21, column: 11, scope: !66)
!80 = !{!"llvm.loop.mustprogress"}
!81 = !DILocation(line: 17, column: 23, scope: !66)
!82 = !DILocation(line: 17, column: 7, scope: !66)
!83 = distinct !{!83, !69, !84, !80}
!84 = !DILocation(line: 21, column: 11, scope: !67)
!85 = !DILabel(scope: !63, name: "L", file: !3, line: 22, column: 5)
!86 = !DILocation(line: 22, column: 5, scope: !63)
!87 = !DILocation(line: 23, column: 11, scope: !88)
!88 = distinct !DILexicalBlock(scope: !63, file: !3, line: 23, column: 11)
!89 = !DILocation(line: 24, column: 9, scope: !90)
!90 = distinct !DILexicalBlock(scope: !88, file: !3, line: 23, column: 14)
!91 = !DILocation(line: 26, column: 5, scope: !63)
!92 = !DILocation(line: 15, column: 21, scope: !58)
!93 = !DILocation(line: 15, column: 5, scope: !58)
!94 = distinct !{!94, !61, !95, !80}
!95 = !DILocation(line: 26, column: 5, scope: !59)
!96 = !DILocation(line: 27, column: 3, scope: !55)
!97 = !DILocation(line: 13, column: 17, scope: !51)
!98 = !DILocation(line: 13, column: 15, scope: !51)
!99 = !DILocation(line: 13, column: 3, scope: !51)
!100 = distinct !{!100, !53, !101, !80}
!101 = !DILocation(line: 27, column: 3, scope: !52)
!102 = !DILocation(line: 28, column: 5, scope: !43)
!103 = !DILocation(line: 29, column: 3, scope: !43)
!104 = !DILocation(line: 29, column: 10, scope: !105)
!105 = distinct !DILexicalBlock(scope: !106, file: !3, line: 29, column: 3)
!106 = distinct !DILexicalBlock(scope: !43, file: !3, line: 29, column: 3)
!107 = !DILocation(line: 29, column: 3, scope: !106)
!108 = !DILocation(line: 30, column: 6, scope: !109)
!109 = distinct !DILexicalBlock(scope: !105, file: !3, line: 29, column: 22)
!110 = !DILocation(line: 31, column: 5, scope: !109)
!111 = !DILocation(line: 31, column: 12, scope: !112)
!112 = distinct !DILexicalBlock(scope: !113, file: !3, line: 31, column: 5)
!113 = distinct !DILexicalBlock(scope: !109, file: !3, line: 31, column: 5)
!114 = !DILocation(line: 31, column: 5, scope: !113)
!115 = !DILocation(line: 32, column: 7, scope: !112)
!116 = !DILocation(line: 33, column: 3, scope: !109)
!117 = !DILocation(line: 29, column: 15, scope: !105)
!118 = !DILocation(line: 29, column: 3, scope: !105)
!119 = distinct !{!119, !107, !120, !80}
!120 = !DILocation(line: 33, column: 3, scope: !106)
!121 = !DILocation(line: 34, column: 22, scope: !43)
!122 = !DILocation(line: 34, column: 3, scope: !43)
!123 = !DILocation(line: 35, column: 3, scope: !43)
