; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Value-1.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !47 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !59
    #dbg_declare(ptr %2, !51, !DIExpression(), !60)
  store i32 8, ptr %2, align 4, !dbg !61, !tbaa !62
  br label %3, !dbg !63

3:                                                ; preds = %41, %0
  %4 = load i32, ptr @f, align 4, !dbg !64, !tbaa !62
  %5 = icmp ne i32 %4, 0, !dbg !65
  br i1 %5, label %6, label %44, !dbg !66

6:                                                ; preds = %3
  store i32 5, ptr @g, align 4, !dbg !67, !tbaa !62
  br label %7, !dbg !68

7:                                                ; preds = %37, %6
  %8 = load i32, ptr @g, align 4, !dbg !69, !tbaa !62
  %9 = icmp sle i32 %8, 32, !dbg !70
  br i1 %9, label %10, label %40, !dbg !71

10:                                               ; preds = %7
  store i32 6, ptr %2, align 4, !dbg !72, !tbaa !62
  br label %11, !dbg !73

11:                                               ; preds = %28, %10
  %12 = load i32, ptr %2, align 4, !dbg !74, !tbaa !62
  %13 = icmp slt i32 %12, -4, !dbg !77
  br i1 %13, label %14, label %31, !dbg !78

14:                                               ; preds = %11
  br label %15, !dbg !79

15:                                               ; preds = %26, %14
  %16 = load i16, ptr @d, align 2, !dbg !80, !tbaa !81
  %17 = sext i16 %16 to i32, !dbg !80
  %18 = icmp sgt i32 7, %17, !dbg !83
  br i1 %18, label %19, label %27, !dbg !84

19:                                               ; preds = %15
  %20 = load i16, ptr @b, align 2, !dbg !85, !tbaa !81
  %21 = sext i16 %20 to i64, !dbg !87
  %22 = getelementptr inbounds [6 x i8], ptr @c, i64 0, i64 %21, !dbg !87
  %23 = load i8, ptr %22, align 1, !dbg !87, !tbaa !88
  %24 = icmp ne i8 %23, 0, !dbg !89
  br i1 %24, label %25, label %26, !dbg !90

25:                                               ; preds = %19
  br label %27, !dbg !91

26:                                               ; preds = %19
  br label %15, !dbg !79, !llvm.loop !93

27:                                               ; preds = %25, %15
  br label %28, !dbg !96

28:                                               ; preds = %27
  %29 = load i32, ptr %2, align 4, !dbg !97, !tbaa !62
  %30 = add nsw i32 %29, 1, !dbg !98
  store i32 %30, ptr %2, align 4, !dbg !99, !tbaa !62
  br label %11, !dbg !100, !llvm.loop !101

31:                                               ; preds = %11
  br label %32, !dbg !103

32:                                               ; preds = %54, %31
    #dbg_label(!52, !104)
  %33 = load i32, ptr @j, align 4, !dbg !105, !tbaa !62
  %34 = icmp ne i32 %33, 0, !dbg !107
  br i1 %34, label %35, label %36, !dbg !108

35:                                               ; preds = %32
  br label %40, !dbg !109

36:                                               ; preds = %32
  br label %37, !dbg !111

37:                                               ; preds = %36
  %38 = load i32, ptr @g, align 4, !dbg !112, !tbaa !62
  %39 = add nsw i32 %38, 1, !dbg !113
  store i32 %39, ptr @g, align 4, !dbg !114, !tbaa !62
  br label %7, !dbg !115, !llvm.loop !116

40:                                               ; preds = %35, %7
  br label %41, !dbg !119

41:                                               ; preds = %40
  %42 = load i8, ptr @a, align 1, !dbg !120, !tbaa !88
  %43 = sext i8 %42 to i32, !dbg !121
  store i32 %43, ptr @f, align 4, !dbg !122, !tbaa !62
  br label %3, !dbg !123, !llvm.loop !124

44:                                               ; preds = %3
  store i32 0, ptr @e, align 4, !dbg !127, !tbaa !62
  br label %45, !dbg !128

45:                                               ; preds = %56, %44
  %46 = load i32, ptr @e, align 4, !dbg !129, !tbaa !62
  %47 = icmp ne i32 %46, 0, !dbg !132
  br i1 %47, label %48, label %57, !dbg !133

48:                                               ; preds = %45
  %49 = load i16, ptr @d, align 2, !dbg !134, !tbaa !81
  %50 = add i16 %49, 1, !dbg !136
  store i16 %50, ptr @d, align 2, !dbg !137, !tbaa !81
  br label %51, !dbg !138

51:                                               ; preds = %48
  %52 = load i16, ptr @h, align 2, !dbg !139, !tbaa !81
  %53 = icmp ne i16 %52, 0, !dbg !142
  br i1 %53, label %54, label %55, !dbg !143

54:                                               ; preds = %51
  br label %32, !dbg !144

55:                                               ; preds = %51
  br label %56, !dbg !145

56:                                               ; preds = %55
  store i32 900, ptr @e, align 4, !dbg !146, !tbaa !62
  br label %45, !dbg !147, !llvm.loop !148

57:                                               ; preds = %45
  %58 = load i32, ptr @e, align 4, !dbg !151, !tbaa !62
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %58), !dbg !152
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !153
  ret i32 0, !dbg !154
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !155 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!36, !37, !38, !39, !40}
!llvm.ident = !{!41}
!llvm.errno.tbaa = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 8, type: !7, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!41 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!42 = !{!43, !44, i64 0}
!43 = !{!"__libc_errno", !44, i64 0}
!44 = !{!"int", !45, i64 0}
!45 = !{!"omnipotent char", !46, i64 0}
!46 = !{!"Simple C/C++ TBAA"}
!47 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 11, type: !48, scopeLine: 11, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !50, keyInstructions: true)
!48 = !DISubroutineType(types: !49)
!49 = !{!12}
!50 = !{!51, !52}
!51 = !DILocalVariable(name: "i", scope: !47, file: !3, line: 12, type: !12)
!52 = !DILabel(scope: !53, name: "L", file: !3, line: 22, column: 5)
!53 = distinct !DILexicalBlock(scope: !54, file: !3, line: 15, column: 26)
!54 = distinct !DILexicalBlock(scope: !55, file: !3, line: 15, column: 5)
!55 = distinct !DILexicalBlock(scope: !56, file: !3, line: 15, column: 5)
!56 = distinct !DILexicalBlock(scope: !57, file: !3, line: 13, column: 20)
!57 = distinct !DILexicalBlock(scope: !58, file: !3, line: 13, column: 3)
!58 = distinct !DILexicalBlock(scope: !47, file: !3, line: 13, column: 3)
!59 = !DILocation(line: 12, column: 3, scope: !47)
!60 = !DILocation(line: 12, column: 11, scope: !47)
!61 = !DILocation(line: 12, column: 11, scope: !47, atomGroup: 1, atomRank: 1)
!62 = !{!44, !44, i64 0}
!63 = !DILocation(line: 13, column: 3, scope: !47)
!64 = !DILocation(line: 13, column: 10, scope: !57)
!65 = !DILocation(line: 13, column: 3, scope: !58, atomGroup: 2, atomRank: 1)
!66 = !DILocation(line: 13, column: 3, scope: !58, atomGroup: 3, atomRank: 1)
!67 = !DILocation(line: 14, column: 7, scope: !56, atomGroup: 4, atomRank: 1)
!68 = !DILocation(line: 15, column: 5, scope: !56)
!69 = !DILocation(line: 15, column: 12, scope: !54)
!70 = !DILocation(line: 15, column: 14, scope: !54, atomGroup: 5, atomRank: 1)
!71 = !DILocation(line: 15, column: 5, scope: !55, atomGroup: 6, atomRank: 1)
!72 = !DILocation(line: 16, column: 9, scope: !53, atomGroup: 7, atomRank: 1)
!73 = !DILocation(line: 17, column: 7, scope: !53)
!74 = !DILocation(line: 17, column: 14, scope: !75)
!75 = distinct !DILexicalBlock(scope: !76, file: !3, line: 17, column: 7)
!76 = distinct !DILexicalBlock(scope: !53, file: !3, line: 17, column: 7)
!77 = !DILocation(line: 17, column: 16, scope: !75, atomGroup: 8, atomRank: 1)
!78 = !DILocation(line: 17, column: 7, scope: !76, atomGroup: 9, atomRank: 1)
!79 = !DILocation(line: 18, column: 9, scope: !75)
!80 = !DILocation(line: 18, column: 20, scope: !75)
!81 = !{!82, !82, i64 0}
!82 = !{!"short", !45, i64 0}
!83 = !DILocation(line: 18, column: 18, scope: !75, atomGroup: 10, atomRank: 1)
!84 = !DILocation(line: 18, column: 9, scope: !75, atomGroup: 11, atomRank: 1)
!85 = !DILocation(line: 19, column: 17, scope: !86)
!86 = distinct !DILexicalBlock(scope: !75, file: !3, line: 19, column: 15)
!87 = !DILocation(line: 19, column: 15, scope: !86)
!88 = !{!45, !45, i64 0}
!89 = !DILocation(line: 19, column: 15, scope: !86, atomGroup: 12, atomRank: 2)
!90 = !DILocation(line: 19, column: 15, scope: !86, atomGroup: 12, atomRank: 1)
!91 = !DILocation(line: 20, column: 13, scope: !92, atomGroup: 13, atomRank: 1)
!92 = distinct !DILexicalBlock(scope: !86, file: !3, line: 19, column: 21)
!93 = distinct !{!93, !79, !94, !95}
!94 = !DILocation(line: 21, column: 11, scope: !75)
!95 = !{!"llvm.loop.mustprogress"}
!96 = !DILocation(line: 18, column: 9, scope: !75, atomGroup: 15, atomRank: 1)
!97 = !DILocation(line: 17, column: 23, scope: !75)
!98 = !DILocation(line: 17, column: 23, scope: !75, atomGroup: 14, atomRank: 2)
!99 = !DILocation(line: 17, column: 23, scope: !75, atomGroup: 14, atomRank: 1)
!100 = !DILocation(line: 17, column: 7, scope: !75)
!101 = distinct !{!101, !102, !103, !95}
!102 = !DILocation(line: 17, column: 7, scope: !76)
!103 = !DILocation(line: 21, column: 11, scope: !76)
!104 = !DILocation(line: 22, column: 5, scope: !53)
!105 = !DILocation(line: 23, column: 11, scope: !106)
!106 = distinct !DILexicalBlock(scope: !53, file: !3, line: 23, column: 11)
!107 = !DILocation(line: 23, column: 11, scope: !106, atomGroup: 16, atomRank: 2)
!108 = !DILocation(line: 23, column: 11, scope: !106, atomGroup: 16, atomRank: 1)
!109 = !DILocation(line: 24, column: 9, scope: !110, atomGroup: 17, atomRank: 1)
!110 = distinct !DILexicalBlock(scope: !106, file: !3, line: 23, column: 14)
!111 = !DILocation(line: 26, column: 5, scope: !53, atomGroup: 19, atomRank: 1)
!112 = !DILocation(line: 15, column: 21, scope: !54)
!113 = !DILocation(line: 15, column: 21, scope: !54, atomGroup: 18, atomRank: 2)
!114 = !DILocation(line: 15, column: 21, scope: !54, atomGroup: 18, atomRank: 1)
!115 = !DILocation(line: 15, column: 5, scope: !54)
!116 = distinct !{!116, !117, !118, !95}
!117 = !DILocation(line: 15, column: 5, scope: !55)
!118 = !DILocation(line: 26, column: 5, scope: !55)
!119 = !DILocation(line: 27, column: 3, scope: !56, atomGroup: 21, atomRank: 1)
!120 = !DILocation(line: 13, column: 17, scope: !57, atomGroup: 20, atomRank: 3)
!121 = !DILocation(line: 13, column: 17, scope: !57, atomGroup: 20, atomRank: 2)
!122 = !DILocation(line: 13, column: 15, scope: !57, atomGroup: 20, atomRank: 1)
!123 = !DILocation(line: 13, column: 3, scope: !57)
!124 = distinct !{!124, !125, !126, !95}
!125 = !DILocation(line: 13, column: 3, scope: !58)
!126 = !DILocation(line: 27, column: 3, scope: !58)
!127 = !DILocation(line: 28, column: 5, scope: !47, atomGroup: 22, atomRank: 1)
!128 = !DILocation(line: 29, column: 3, scope: !47)
!129 = !DILocation(line: 29, column: 10, scope: !130)
!130 = distinct !DILexicalBlock(scope: !131, file: !3, line: 29, column: 3)
!131 = distinct !DILexicalBlock(scope: !47, file: !3, line: 29, column: 3)
!132 = !DILocation(line: 29, column: 3, scope: !131, atomGroup: 23, atomRank: 1)
!133 = !DILocation(line: 29, column: 3, scope: !131, atomGroup: 24, atomRank: 1)
!134 = !DILocation(line: 30, column: 6, scope: !135)
!135 = distinct !DILexicalBlock(scope: !130, file: !3, line: 29, column: 22)
!136 = !DILocation(line: 30, column: 6, scope: !135, atomGroup: 25, atomRank: 2)
!137 = !DILocation(line: 30, column: 6, scope: !135, atomGroup: 25, atomRank: 1)
!138 = !DILocation(line: 31, column: 5, scope: !135)
!139 = !DILocation(line: 31, column: 12, scope: !140)
!140 = distinct !DILexicalBlock(scope: !141, file: !3, line: 31, column: 5)
!141 = distinct !DILexicalBlock(scope: !135, file: !3, line: 31, column: 5)
!142 = !DILocation(line: 31, column: 5, scope: !141, atomGroup: 26, atomRank: 1)
!143 = !DILocation(line: 31, column: 5, scope: !141, atomGroup: 27, atomRank: 1)
!144 = !DILocation(line: 32, column: 7, scope: !140, atomGroup: 28, atomRank: 1)
!145 = !DILocation(line: 33, column: 3, scope: !135, atomGroup: 30, atomRank: 1)
!146 = !DILocation(line: 29, column: 15, scope: !130, atomGroup: 29, atomRank: 1)
!147 = !DILocation(line: 29, column: 3, scope: !130)
!148 = distinct !{!148, !149, !150, !95}
!149 = !DILocation(line: 29, column: 3, scope: !131)
!150 = !DILocation(line: 33, column: 3, scope: !131)
!151 = !DILocation(line: 34, column: 22, scope: !47)
!152 = !DILocation(line: 34, column: 3, scope: !47)
!153 = !DILocation(line: 36, column: 1, scope: !47)
!154 = !DILocation(line: 35, column: 3, scope: !47, atomGroup: 32, atomRank: 1)
!155 = !DISubprogram(name: "printf", scope: !156, file: !156, line: 370, type: !157, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!156 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!157 = !DISubroutineType(types: !158)
!158 = !{!16, !159, null}
!159 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !160)
!160 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !161, size: 64)
!161 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !26)
