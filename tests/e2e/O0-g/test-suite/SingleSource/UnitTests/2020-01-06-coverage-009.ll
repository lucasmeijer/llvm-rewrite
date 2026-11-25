; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-009.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-009.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-009.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@d = dso_local global i8 8, align 1, !dbg !0
@e = dso_local constant ptr @d, align 8, !dbg !5
@c = dso_local global i16 0, align 2, !dbg !45
@g = dso_local global i16 0, align 2, !dbg !51
@b = dso_local global i32 0, align 4, !dbg !41
@a = dso_local global i32 0, align 4, !dbg !36
@h = dso_local global i32 0, align 4, !dbg !43
@f = dso_local global ptr null, align 8, !dbg !53
@.str = private unnamed_addr constant [8 x i8] c"a = %u\0A\00", align 1, !dbg !14
@.str.1 = private unnamed_addr constant [8 x i8] c"b = %u\0A\00", align 1, !dbg !20
@.str.2 = private unnamed_addr constant [9 x i8] c"c = %hi\0A\00", align 1, !dbg !22
@.str.3 = private unnamed_addr constant [10 x i8] c"d = %hhu\0A\00", align 1, !dbg !27
@.str.4 = private unnamed_addr constant [9 x i8] c"g = %hi\0A\00", align 1, !dbg !32
@.str.5 = private unnamed_addr constant [8 x i8] c"h = %u\0A\00", align 1, !dbg !34

; Function Attrs: noinline nounwind uwtable
define dso_local void @i() #0 !dbg !66 {
  br label %1, !dbg !69

1:                                                ; preds = %34, %0
  %2 = load i16, ptr @c, align 2, !dbg !70
  %3 = icmp ne i16 %2, 0, !dbg !73
  br i1 %3, label %4, label %37, !dbg !73

4:                                                ; preds = %1
  store i16 0, ptr @g, align 2, !dbg !74
  br label %5, !dbg !76

5:                                                ; preds = %30, %4
  %6 = load i16, ptr @g, align 2, !dbg !77
  %7 = sext i16 %6 to i32, !dbg !77
  %8 = icmp sle i32 %7, 8, !dbg !80
  br i1 %8, label %9, label %33, !dbg !81

9:                                                ; preds = %5
  %10 = load i32, ptr @b, align 4, !dbg !82
  %11 = load i32, ptr @a, align 4, !dbg !84
  %12 = and i32 %10, %11, !dbg !85
  %13 = load i32, ptr @a, align 4, !dbg !86
  %14 = xor i32 %12, %13, !dbg !87
  %15 = load i32, ptr @b, align 4, !dbg !88
  %16 = load i32, ptr @a, align 4, !dbg !89
  %17 = and i32 %15, %16, !dbg !90
  %18 = xor i32 %14, %17, !dbg !91
  %19 = load i32, ptr @b, align 4, !dbg !92
  %20 = xor i32 %18, %19, !dbg !93
  %21 = load i32, ptr @b, align 4, !dbg !94
  %22 = icmp ult i32 %20, %21, !dbg !95
  %23 = zext i1 %22 to i32, !dbg !95
  store i32 %23, ptr @h, align 4, !dbg !96
  %24 = load i32, ptr @h, align 4, !dbg !97
  %25 = load i8, ptr @d, align 1, !dbg !98
  %26 = zext i8 %25 to i32, !dbg !98
  %27 = xor i32 %26, %24, !dbg !98
  %28 = trunc i32 %27 to i8, !dbg !98
  store i8 %28, ptr @d, align 1, !dbg !98
  %29 = load ptr, ptr @f, align 8, !dbg !99
  store i32 0, ptr %29, align 4, !dbg !100
  br label %30, !dbg !101

30:                                               ; preds = %9
  %31 = load i16, ptr @g, align 2, !dbg !102
  %32 = add i16 %31, 1, !dbg !102
  store i16 %32, ptr @g, align 2, !dbg !102
  br label %5, !dbg !103, !llvm.loop !104

33:                                               ; preds = %5
  br label %34, !dbg !107

34:                                               ; preds = %33
  %35 = load i16, ptr @c, align 2, !dbg !108
  %36 = add i16 %35, -1, !dbg !108
  store i16 %36, ptr @c, align 2, !dbg !108
  br label %1, !dbg !109, !llvm.loop !110

37:                                               ; preds = %1
  ret void, !dbg !112
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !113 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !117, !DIExpression(), !118)
    #dbg_declare(ptr %3, !119, !DIExpression(), !120)
    #dbg_declare(ptr %4, !121, !DIExpression(), !122)
    #dbg_declare(ptr %5, !123, !DIExpression(), !124)
    #dbg_declare(ptr %6, !125, !DIExpression(), !126)
    #dbg_declare(ptr %7, !127, !DIExpression(), !128)
    #dbg_declare(ptr %8, !129, !DIExpression(), !130)
  store i32 0, ptr %8, align 4, !dbg !131
  store i32 1, ptr %7, align 4, !dbg !132
  store i32 -1, ptr %6, align 4, !dbg !133
  store i16 -32767, ptr %5, align 2, !dbg !134
  store i16 -32767, ptr %4, align 2, !dbg !135
  store i32 -2130706432, ptr %2, align 4, !dbg !136
  %9 = load i32, ptr %2, align 4, !dbg !137
  store i32 %9, ptr %3, align 4, !dbg !138
  store ptr %3, ptr @f, align 8, !dbg !139
  %10 = load i16, ptr %4, align 2, !dbg !140
  store i16 %10, ptr @g, align 2, !dbg !141
  %11 = load i16, ptr %5, align 2, !dbg !142
  store i16 %11, ptr @c, align 2, !dbg !143
  %12 = load i32, ptr %6, align 4, !dbg !144
  store i32 %12, ptr @h, align 4, !dbg !145
  %13 = load i32, ptr %7, align 4, !dbg !146
  store i32 %13, ptr @b, align 4, !dbg !147
  %14 = load i32, ptr %8, align 4, !dbg !148
  store i32 %14, ptr @a, align 4, !dbg !149
  call void @i(), !dbg !150
  %15 = load i32, ptr @a, align 4, !dbg !151
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %15), !dbg !152
  %17 = load i32, ptr @b, align 4, !dbg !153
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %17), !dbg !154
  %19 = load i16, ptr @c, align 2, !dbg !155
  %20 = sext i16 %19 to i32, !dbg !155
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %20), !dbg !156
  %22 = load i8, ptr @d, align 1, !dbg !157
  %23 = zext i8 %22 to i32, !dbg !157
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %23), !dbg !158
  %25 = load i16, ptr @g, align 2, !dbg !159
  %26 = sext i16 %25 to i32, !dbg !159
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %26), !dbg !160
  %28 = load i32, ptr @h, align 4, !dbg !161
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %28), !dbg !162
  ret i32 0, !dbg !163
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!59, !60, !61, !62, !63, !64}
!llvm.ident = !{!65}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 7, type: !9, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-009.c", directory: ".", checksumkind: CSK_MD5, checksum: "c867a2047941b2a02aae56a15809f163")
!4 = !{!0, !5, !14, !20, !22, !27, !32, !34, !36, !41, !43, !45, !51, !53}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 8, type: !7, isLocal: false, isDefinition: true)
!7 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!8 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!9 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint8_t", file: !10, line: 24, baseType: !11)
!10 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!11 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint8_t", file: !12, line: 38, baseType: !13)
!12 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!13 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !3, line: 47, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !17, size: 64, elements: !18)
!17 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!18 = !{!19}
!19 = !DISubrange(count: 8)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(scope: null, file: !3, line: 48, type: !16, isLocal: true, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !3, line: 49, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !17, size: 72, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 9)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !3, line: 50, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !17, size: 80, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 10)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !3, line: 51, type: !24, isLocal: true, isDefinition: true)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !3, line: 52, type: !16, isLocal: true, isDefinition: true)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !38, isLocal: false, isDefinition: true)
!38 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !10, line: 26, baseType: !39)
!39 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !12, line: 42, baseType: !40)
!40 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 5, type: !38, isLocal: false, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(name: "h", scope: !2, file: !3, line: 5, type: !38, isLocal: false, isDefinition: true)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 6, type: !47, isLocal: false, isDefinition: true)
!47 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !48, line: 25, baseType: !49)
!48 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!49 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !12, line: 39, baseType: !50)
!50 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(name: "g", scope: !2, file: !3, line: 6, type: !47, isLocal: false, isDefinition: true)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 9, type: !55, isLocal: false, isDefinition: true)
!55 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !56, size: 64)
!56 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !48, line: 26, baseType: !57)
!57 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !12, line: 41, baseType: !58)
!58 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!59 = !{i32 7, !"Dwarf Version", i32 5}
!60 = !{i32 2, !"Debug Info Version", i32 3}
!61 = !{i32 8, !"PIC Level", i32 2}
!62 = !{i32 7, !"PIE Level", i32 2}
!63 = !{i32 7, !"uwtable", i32 2}
!64 = !{i32 7, !"frame-pointer", i32 2}
!65 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!66 = distinct !DISubprogram(name: "i", scope: !3, file: !3, line: 11, type: !67, scopeLine: 11, spFlags: DISPFlagDefinition, unit: !2)
!67 = !DISubroutineType(types: !68)
!68 = !{null}
!69 = !DILocation(line: 12, column: 3, scope: !66)
!70 = !DILocation(line: 12, column: 10, scope: !71)
!71 = distinct !DILexicalBlock(scope: !72, file: !3, line: 12, column: 3)
!72 = distinct !DILexicalBlock(scope: !66, file: !3, line: 12, column: 3)
!73 = !DILocation(line: 12, column: 3, scope: !72)
!74 = !DILocation(line: 13, column: 7, scope: !75)
!75 = distinct !DILexicalBlock(scope: !71, file: !3, line: 12, column: 18)
!76 = !DILocation(line: 14, column: 5, scope: !75)
!77 = !DILocation(line: 14, column: 12, scope: !78)
!78 = distinct !DILexicalBlock(scope: !79, file: !3, line: 14, column: 5)
!79 = distinct !DILexicalBlock(scope: !75, file: !3, line: 14, column: 5)
!80 = !DILocation(line: 14, column: 14, scope: !78)
!81 = !DILocation(line: 14, column: 5, scope: !79)
!82 = !DILocation(line: 15, column: 13, scope: !83)
!83 = distinct !DILexicalBlock(scope: !78, file: !3, line: 14, column: 25)
!84 = !DILocation(line: 15, column: 17, scope: !83)
!85 = !DILocation(line: 15, column: 15, scope: !83)
!86 = !DILocation(line: 15, column: 22, scope: !83)
!87 = !DILocation(line: 15, column: 20, scope: !83)
!88 = !DILocation(line: 15, column: 27, scope: !83)
!89 = !DILocation(line: 15, column: 31, scope: !83)
!90 = !DILocation(line: 15, column: 29, scope: !83)
!91 = !DILocation(line: 15, column: 24, scope: !83)
!92 = !DILocation(line: 15, column: 36, scope: !83)
!93 = !DILocation(line: 15, column: 34, scope: !83)
!94 = !DILocation(line: 15, column: 41, scope: !83)
!95 = !DILocation(line: 15, column: 39, scope: !83)
!96 = !DILocation(line: 15, column: 9, scope: !83)
!97 = !DILocation(line: 16, column: 13, scope: !83)
!98 = !DILocation(line: 16, column: 10, scope: !83)
!99 = !DILocation(line: 17, column: 8, scope: !83)
!100 = !DILocation(line: 17, column: 10, scope: !83)
!101 = !DILocation(line: 18, column: 5, scope: !83)
!102 = !DILocation(line: 14, column: 21, scope: !78)
!103 = !DILocation(line: 14, column: 5, scope: !78)
!104 = distinct !{!104, !81, !105, !106}
!105 = !DILocation(line: 18, column: 5, scope: !79)
!106 = !{!"llvm.loop.mustprogress"}
!107 = !DILocation(line: 19, column: 3, scope: !75)
!108 = !DILocation(line: 12, column: 14, scope: !71)
!109 = !DILocation(line: 12, column: 3, scope: !71)
!110 = distinct !{!110, !73, !111, !106}
!111 = !DILocation(line: 19, column: 3, scope: !72)
!112 = !DILocation(line: 20, column: 1, scope: !66)
!113 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 22, type: !114, scopeLine: 22, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !116)
!114 = !DISubroutineType(types: !115)
!115 = !{!58}
!116 = !{}
!117 = !DILocalVariable(name: "val_6", scope: !113, file: !3, line: 23, type: !56)
!118 = !DILocation(line: 23, column: 11, scope: !113)
!119 = !DILocalVariable(name: "temp_1", scope: !113, file: !3, line: 24, type: !56)
!120 = !DILocation(line: 24, column: 11, scope: !113)
!121 = !DILocalVariable(name: "val_5", scope: !113, file: !3, line: 25, type: !47)
!122 = !DILocation(line: 25, column: 11, scope: !113)
!123 = !DILocalVariable(name: "val_4", scope: !113, file: !3, line: 26, type: !47)
!124 = !DILocation(line: 26, column: 11, scope: !113)
!125 = !DILocalVariable(name: "val_3", scope: !113, file: !3, line: 27, type: !38)
!126 = !DILocation(line: 27, column: 12, scope: !113)
!127 = !DILocalVariable(name: "val_2", scope: !113, file: !3, line: 28, type: !38)
!128 = !DILocation(line: 28, column: 12, scope: !113)
!129 = !DILocalVariable(name: "val_1", scope: !113, file: !3, line: 29, type: !38)
!130 = !DILocation(line: 29, column: 12, scope: !113)
!131 = !DILocation(line: 31, column: 9, scope: !113)
!132 = !DILocation(line: 32, column: 9, scope: !113)
!133 = !DILocation(line: 33, column: 9, scope: !113)
!134 = !DILocation(line: 34, column: 9, scope: !113)
!135 = !DILocation(line: 35, column: 9, scope: !113)
!136 = !DILocation(line: 36, column: 9, scope: !113)
!137 = !DILocation(line: 37, column: 12, scope: !113)
!138 = !DILocation(line: 37, column: 10, scope: !113)
!139 = !DILocation(line: 39, column: 5, scope: !113)
!140 = !DILocation(line: 40, column: 7, scope: !113)
!141 = !DILocation(line: 40, column: 5, scope: !113)
!142 = !DILocation(line: 41, column: 7, scope: !113)
!143 = !DILocation(line: 41, column: 5, scope: !113)
!144 = !DILocation(line: 42, column: 7, scope: !113)
!145 = !DILocation(line: 42, column: 5, scope: !113)
!146 = !DILocation(line: 43, column: 7, scope: !113)
!147 = !DILocation(line: 43, column: 5, scope: !113)
!148 = !DILocation(line: 44, column: 7, scope: !113)
!149 = !DILocation(line: 44, column: 5, scope: !113)
!150 = !DILocation(line: 45, column: 3, scope: !113)
!151 = !DILocation(line: 47, column: 31, scope: !113)
!152 = !DILocation(line: 47, column: 3, scope: !113)
!153 = !DILocation(line: 48, column: 31, scope: !113)
!154 = !DILocation(line: 48, column: 3, scope: !113)
!155 = !DILocation(line: 49, column: 31, scope: !113)
!156 = !DILocation(line: 49, column: 3, scope: !113)
!157 = !DILocation(line: 50, column: 30, scope: !113)
!158 = !DILocation(line: 50, column: 3, scope: !113)
!159 = !DILocation(line: 51, column: 31, scope: !113)
!160 = !DILocation(line: 51, column: 3, scope: !113)
!161 = !DILocation(line: 52, column: 31, scope: !113)
!162 = !DILocation(line: 52, column: 3, scope: !113)
!163 = !DILocation(line: 54, column: 3, scope: !113)
