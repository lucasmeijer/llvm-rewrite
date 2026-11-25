; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.test = type { i32, %struct.anon, i32, ptr }
%struct.anon = type { i32, i32 }

@TestArray = dso_local global [10 x %struct.test] zeroinitializer, align 16, !dbg !0
@TestArrayPtr = dso_local global ptr getelementptr (i8, ptr @TestArray, i64 72), align 8, !dbg !8
@Test1 = dso_local global %struct.test zeroinitializer, align 8, !dbg !58
@Aptr = dso_local global ptr @Test1, align 8, !dbg !22
@Yptr = dso_local global ptr getelementptr (i8, ptr @Test1, i64 8), align 8, !dbg !26
@NextPtr = dso_local global ptr getelementptr (i8, ptr @Test1, i64 16), align 8, !dbg !29
@.str = private unnamed_addr constant [4 x i8] c" %d\00", align 1, !dbg !32
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !38
@.str.2 = private unnamed_addr constant [35 x i8] c"&TestArray[3] - TestArray = 0x%lx\0A\00", align 1, !dbg !43
@.str.3 = private unnamed_addr constant [30 x i8] c"Xptr - Aptr          = 0x%lx\0A\00", align 1, !dbg !48
@.str.4 = private unnamed_addr constant [31 x i8] c"NextPtr - Xptr       = 0x%lx\0A\0A\00", align 1, !dbg !53

; Function Attrs: noinline nounwind uwtable
define dso_local void @printdiff(ptr noundef %0, ptr noundef %1) #0 !dbg !70 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !75, !DIExpression(), !76)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !77, !DIExpression(), !78)
  %5 = load ptr, ptr %3, align 8, !dbg !79
  %6 = ptrtoint ptr %5 to i64, !dbg !80
  %7 = load ptr, ptr %4, align 8, !dbg !81
  %8 = ptrtoint ptr %7 to i64, !dbg !82
  %9 = sub i64 %6, %8, !dbg !83
  %10 = trunc i64 %9 to i32, !dbg !84
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !85
  ret void, !dbg !86
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !87 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !92, !DIExpression(), !93)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !94, !DIExpression(), !95)
    #dbg_declare(ptr %6, !96, !DIExpression(), !97)
    #dbg_declare(ptr %7, !98, !DIExpression(), !99)
    #dbg_declare(ptr %8, !100, !DIExpression(), !101)
    #dbg_declare(ptr %9, !102, !DIExpression(), !103)
  call void @printdiff(ptr noundef getelementptr inbounds nuw (i8, ptr @Test1, i64 8), ptr noundef @Test1), !dbg !104
  call void @printdiff(ptr noundef getelementptr inbounds nuw (i8, ptr @Test1, i64 16), ptr noundef getelementptr inbounds nuw (i8, ptr @Test1, i64 8)), !dbg !105
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !106
  store i64 72, ptr %6, align 8, !dbg !107
  store i64 8, ptr %8, align 8, !dbg !108
  store i64 8, ptr %9, align 8, !dbg !109
  %11 = load i64, ptr %6, align 8, !dbg !110
  %12 = load i64, ptr %6, align 8, !dbg !112
  %13 = udiv i64 %12, 24, !dbg !113
  %14 = mul i64 %13, 24, !dbg !114
  %15 = icmp ne i64 %11, %14, !dbg !115
  br i1 %15, label %16, label %17, !dbg !115

16:                                               ; preds = %2
  store i32 1, ptr %3, align 4, !dbg !116
  br label %52, !dbg !116

17:                                               ; preds = %2
  %18 = load i64, ptr %6, align 8, !dbg !117
  %19 = udiv i64 %18, 24, !dbg !118
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %19), !dbg !119
  %21 = load i64, ptr %8, align 8, !dbg !120
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %21), !dbg !121
  %23 = load i64, ptr %9, align 8, !dbg !122
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %23), !dbg !123
  %25 = load ptr, ptr @TestArrayPtr, align 8, !dbg !124
  %26 = ptrtoint ptr %25 to i64, !dbg !125
  %27 = sub i64 %26, ptrtoint (ptr @TestArray to i64), !dbg !126
  store i64 %27, ptr %6, align 8, !dbg !127
  %28 = load ptr, ptr @Yptr, align 8, !dbg !128
  %29 = ptrtoint ptr %28 to i64, !dbg !129
  %30 = load ptr, ptr @Aptr, align 8, !dbg !130
  %31 = ptrtoint ptr %30 to i64, !dbg !131
  %32 = sub i64 %29, %31, !dbg !132
  store i64 %32, ptr %8, align 8, !dbg !133
  %33 = load ptr, ptr @NextPtr, align 8, !dbg !134
  %34 = ptrtoint ptr %33 to i64, !dbg !135
  %35 = load ptr, ptr @Yptr, align 8, !dbg !136
  %36 = ptrtoint ptr %35 to i64, !dbg !137
  %37 = sub i64 %34, %36, !dbg !138
  store i64 %37, ptr %9, align 8, !dbg !139
  %38 = load i64, ptr %6, align 8, !dbg !140
  %39 = load i64, ptr %6, align 8, !dbg !142
  %40 = udiv i64 %39, 24, !dbg !143
  %41 = mul i64 %40, 24, !dbg !144
  %42 = icmp ne i64 %38, %41, !dbg !145
  br i1 %42, label %43, label %44, !dbg !145

43:                                               ; preds = %17
  store i32 1, ptr %3, align 4, !dbg !146
  br label %52, !dbg !146

44:                                               ; preds = %17
  %45 = load i64, ptr %6, align 8, !dbg !147
  %46 = udiv i64 %45, 24, !dbg !148
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %46), !dbg !149
  %48 = load i64, ptr %8, align 8, !dbg !150
  %49 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %48), !dbg !151
  %50 = load i64, ptr %9, align 8, !dbg !152
  %51 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %50), !dbg !153
  store i32 0, ptr %3, align 4, !dbg !154
  br label %52, !dbg !154

52:                                               ; preds = %44, %43, %16
  %53 = load i32, ptr %3, align 4, !dbg !155
  ret i32 %53, !dbg !155
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!63, !64, !65, !66, !67, !68}
!llvm.ident = !{!69}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "TestArray", scope: !2, file: !3, line: 20, type: !60, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !7, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c", directory: ".", checksumkind: CSK_MD5, checksum: "7534d76dfa325e778c4b197ea4491598")
!4 = !{!5, !6}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!7 = !{!8, !22, !26, !29, !32, !38, !43, !48, !53, !0, !58}
!8 = !DIGlobalVariableExpression(var: !9, expr: !DIExpression())
!9 = distinct !DIGlobalVariable(name: "TestArrayPtr", scope: !2, file: !3, line: 25, type: !10, isLocal: false, isDefinition: true)
!10 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !11, size: 64)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "test", file: !3, line: 13, size: 192, elements: !12)
!12 = !{!13, !14, !20, !21}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !11, file: !3, line: 14, baseType: !5, size: 32)
!14 = !DIDerivedType(tag: DW_TAG_member, name: "S", scope: !11, file: !3, line: 15, baseType: !15, size: 64, offset: 32)
!15 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !11, file: !3, line: 15, size: 64, elements: !16)
!16 = !{!17, !19}
!17 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !15, file: !3, line: 15, baseType: !18, size: 32)
!18 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !15, file: !3, line: 15, baseType: !18, size: 32, offset: 32)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !11, file: !3, line: 16, baseType: !5, size: 32, offset: 96)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !11, file: !3, line: 17, baseType: !10, size: 64, offset: 128)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(name: "Aptr", scope: !2, file: !3, line: 26, type: !24, isLocal: false, isDefinition: true)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(name: "Yptr", scope: !2, file: !3, line: 27, type: !28, isLocal: false, isDefinition: true)
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(name: "NextPtr", scope: !2, file: !3, line: 28, type: !31, isLocal: false, isDefinition: true)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !3, line: 33, type: !34, isLocal: true, isDefinition: true)
!34 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 32, elements: !36)
!35 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!36 = !{!37}
!37 = !DISubrange(count: 4)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(scope: null, file: !3, line: 43, type: !40, isLocal: true, isDefinition: true)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 16, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 2)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !3, line: 51, type: !45, isLocal: true, isDefinition: true)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 280, elements: !46)
!46 = !{!47}
!47 = !DISubrange(count: 35)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(scope: null, file: !3, line: 52, type: !50, isLocal: true, isDefinition: true)
!50 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 240, elements: !51)
!51 = !{!52}
!52 = !DISubrange(count: 30)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(scope: null, file: !3, line: 53, type: !55, isLocal: true, isDefinition: true)
!55 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 248, elements: !56)
!56 = !{!57}
!57 = !DISubrange(count: 31)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(name: "Test1", scope: !2, file: !3, line: 21, type: !11, isLocal: false, isDefinition: true)
!60 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 1920, elements: !61)
!61 = !{!62}
!62 = !DISubrange(count: 10)
!63 = !{i32 7, !"Dwarf Version", i32 5}
!64 = !{i32 2, !"Debug Info Version", i32 3}
!65 = !{i32 8, !"PIC Level", i32 2}
!66 = !{i32 7, !"PIE Level", i32 2}
!67 = !{i32 7, !"uwtable", i32 2}
!68 = !{i32 7, !"frame-pointer", i32 2}
!69 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!70 = distinct !DISubprogram(name: "printdiff", scope: !3, file: !3, line: 31, type: !71, scopeLine: 32, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !74)
!71 = !DISubroutineType(types: !72)
!72 = !{null, !73, !73}
!73 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!74 = !{}
!75 = !DILocalVariable(name: "p1", arg: 1, scope: !70, file: !3, line: 31, type: !73)
!76 = !DILocation(line: 31, column: 17, scope: !70)
!77 = !DILocalVariable(name: "p2", arg: 2, scope: !70, file: !3, line: 31, type: !73)
!78 = !DILocation(line: 31, column: 27, scope: !70)
!79 = !DILocation(line: 33, column: 39, scope: !70)
!80 = !DILocation(line: 33, column: 23, scope: !70)
!81 = !DILocation(line: 33, column: 60, scope: !70)
!82 = !DILocation(line: 33, column: 44, scope: !70)
!83 = !DILocation(line: 33, column: 42, scope: !70)
!84 = !DILocation(line: 33, column: 17, scope: !70)
!85 = !DILocation(line: 33, column: 3, scope: !70)
!86 = !DILocation(line: 34, column: 1, scope: !70)
!87 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 37, type: !88, scopeLine: 38, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !74)
!88 = !DISubroutineType(types: !89)
!89 = !{!5, !5, !90}
!90 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !91, size: 64)
!91 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !35, size: 64)
!92 = !DILocalVariable(name: "argc", arg: 1, scope: !87, file: !3, line: 37, type: !5)
!93 = !DILocation(line: 37, column: 10, scope: !87)
!94 = !DILocalVariable(name: "argv", arg: 2, scope: !87, file: !3, line: 37, type: !90)
!95 = !DILocation(line: 37, column: 23, scope: !87)
!96 = !DILocalVariable(name: "diff1", scope: !87, file: !3, line: 39, type: !6)
!97 = !DILocation(line: 39, column: 17, scope: !87)
!98 = !DILocalVariable(name: "diff2", scope: !87, file: !3, line: 39, type: !6)
!99 = !DILocation(line: 39, column: 24, scope: !87)
!100 = !DILocalVariable(name: "diff3", scope: !87, file: !3, line: 39, type: !6)
!101 = !DILocation(line: 39, column: 31, scope: !87)
!102 = !DILocalVariable(name: "diff4", scope: !87, file: !3, line: 39, type: !6)
!103 = !DILocation(line: 39, column: 38, scope: !87)
!104 = !DILocation(line: 41, column: 3, scope: !87)
!105 = !DILocation(line: 42, column: 3, scope: !87)
!106 = !DILocation(line: 43, column: 3, scope: !87)
!107 = !DILocation(line: 45, column: 9, scope: !87)
!108 = !DILocation(line: 46, column: 9, scope: !87)
!109 = !DILocation(line: 47, column: 9, scope: !87)
!110 = !DILocation(line: 49, column: 7, scope: !111)
!111 = distinct !DILexicalBlock(scope: !87, file: !3, line: 49, column: 7)
!112 = !DILocation(line: 49, column: 17, scope: !111)
!113 = !DILocation(line: 49, column: 23, scope: !111)
!114 = !DILocation(line: 49, column: 45, scope: !111)
!115 = !DILocation(line: 49, column: 13, scope: !111)
!116 = !DILocation(line: 50, column: 5, scope: !111)
!117 = !DILocation(line: 51, column: 49, scope: !87)
!118 = !DILocation(line: 51, column: 55, scope: !87)
!119 = !DILocation(line: 51, column: 3, scope: !87)
!120 = !DILocation(line: 52, column: 44, scope: !87)
!121 = !DILocation(line: 52, column: 3, scope: !87)
!122 = !DILocation(line: 53, column: 46, scope: !87)
!123 = !DILocation(line: 53, column: 3, scope: !87)
!124 = !DILocation(line: 55, column: 27, scope: !87)
!125 = !DILocation(line: 55, column: 11, scope: !87)
!126 = !DILocation(line: 55, column: 40, scope: !87)
!127 = !DILocation(line: 55, column: 9, scope: !87)
!128 = !DILocation(line: 56, column: 27, scope: !87)
!129 = !DILocation(line: 56, column: 11, scope: !87)
!130 = !DILocation(line: 56, column: 50, scope: !87)
!131 = !DILocation(line: 56, column: 34, scope: !87)
!132 = !DILocation(line: 56, column: 32, scope: !87)
!133 = !DILocation(line: 56, column: 9, scope: !87)
!134 = !DILocation(line: 57, column: 27, scope: !87)
!135 = !DILocation(line: 57, column: 11, scope: !87)
!136 = !DILocation(line: 57, column: 53, scope: !87)
!137 = !DILocation(line: 57, column: 37, scope: !87)
!138 = !DILocation(line: 57, column: 35, scope: !87)
!139 = !DILocation(line: 57, column: 9, scope: !87)
!140 = !DILocation(line: 59, column: 7, scope: !141)
!141 = distinct !DILexicalBlock(scope: !87, file: !3, line: 59, column: 7)
!142 = !DILocation(line: 59, column: 17, scope: !141)
!143 = !DILocation(line: 59, column: 23, scope: !141)
!144 = !DILocation(line: 59, column: 45, scope: !141)
!145 = !DILocation(line: 59, column: 13, scope: !141)
!146 = !DILocation(line: 60, column: 5, scope: !141)
!147 = !DILocation(line: 61, column: 49, scope: !87)
!148 = !DILocation(line: 61, column: 55, scope: !87)
!149 = !DILocation(line: 61, column: 3, scope: !87)
!150 = !DILocation(line: 62, column: 44, scope: !87)
!151 = !DILocation(line: 62, column: 3, scope: !87)
!152 = !DILocation(line: 63, column: 46, scope: !87)
!153 = !DILocation(line: 63, column: 3, scope: !87)
!154 = !DILocation(line: 65, column: 3, scope: !87)
!155 = !DILocation(line: 66, column: 1, scope: !87)
