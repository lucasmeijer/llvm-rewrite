; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.u = type { i16 }

@a = dso_local global i32 0, align 4, !dbg !0
@x = dso_local global i64 0, align 8, !dbg !52
@d = dso_local global %union.u zeroinitializer, align 2, !dbg !37
@g = internal global ptr @f, align 8, !dbg !58
@e = internal global ptr @b, align 8, !dbg !61
@y = dso_local global i64 0, align 8, !dbg !56
@h_call_argument_1 = dso_local global i32 0, align 4, !dbg !54
@f = dso_local global ptr null, align 8, !dbg !46
@b = dso_local global i32 0, align 4, !dbg !30
@.str = private unnamed_addr constant [8 x i8] c"a = %i\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"b = %i\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [11 x i8] c"d.c = %hu\0A\00", align 1, !dbg !13
@.str.3 = private unnamed_addr constant [9 x i8] c"y = %li\0A\00", align 1, !dbg !18
@.str.4 = private unnamed_addr constant [24 x i8] c"h_call_argument_1 = %i\0A\00", align 1, !dbg !23
@.str.5 = private unnamed_addr constant [9 x i8] c"x = %li\0A\00", align 1, !dbg !28

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @h(i32 noundef %0) #0 !dbg !71 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !75, !DIExpression(), !76)
  %3 = load i32, ptr %2, align 4, !dbg !77
  %4 = icmp ne i32 %3, 0, !dbg !77
  br i1 %4, label %5, label %13, !dbg !79

5:                                                ; preds = %1
  %6 = load i32, ptr @a, align 4, !dbg !80
  %7 = sext i32 %6 to i64, !dbg !80
  %8 = sdiv i64 2036854775807, %7, !dbg !81
  %9 = icmp ne i64 %8, 0, !dbg !81
  br i1 %9, label %10, label %13, !dbg !82

10:                                               ; preds = %5
  %11 = load i32, ptr %2, align 4, !dbg !83
  %12 = icmp ne i32 %11, 0, !dbg !82
  br label %13

13:                                               ; preds = %10, %5, %1
  %14 = phi i1 [ false, %5 ], [ false, %1 ], [ %12, %10 ], !dbg !84
  %15 = zext i1 %14 to i32, !dbg !82
  %16 = sext i32 %15 to i64, !dbg !77
  store i64 %16, ptr @x, align 8, !dbg !85
  %17 = load i64, ptr @x, align 8, !dbg !86
  ret i64 %17, !dbg !87
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @j() #0 !dbg !88 {
  br label %1, !dbg !91

1:                                                ; preds = %12, %0
  %2 = load i16, ptr @d, align 2, !dbg !92
  %3 = icmp ne i16 %2, 0, !dbg !95
  br i1 %3, label %4, label %15, !dbg !95

4:                                                ; preds = %1
  %5 = load ptr, ptr @g, align 8, !dbg !96
  %6 = load ptr, ptr %5, align 8, !dbg !97
  %7 = load i64, ptr %6, align 8, !dbg !98
  %8 = trunc i64 %7 to i32, !dbg !98
  %9 = call i64 @h(i32 noundef %8), !dbg !99
  %10 = trunc i64 %9 to i32, !dbg !99
  %11 = load ptr, ptr @e, align 8, !dbg !100
  store i32 %10, ptr %11, align 4, !dbg !101
  br label %12, !dbg !102

12:                                               ; preds = %4
  %13 = load i16, ptr @d, align 2, !dbg !103
  %14 = add i16 %13, 1, !dbg !103
  store i16 %14, ptr @d, align 2, !dbg !103
  br label %1, !dbg !104, !llvm.loop !105

15:                                               ; preds = %1
  ret void, !dbg !108
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !109 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i16, align 2
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !112, !DIExpression(), !113)
    #dbg_declare(ptr %3, !114, !DIExpression(), !115)
    #dbg_declare(ptr %4, !116, !DIExpression(), !117)
    #dbg_declare(ptr %5, !118, !DIExpression(), !119)
    #dbg_declare(ptr %6, !120, !DIExpression(), !121)
    #dbg_declare(ptr %7, !122, !DIExpression(), !123)
    #dbg_declare(ptr %8, !124, !DIExpression(), !125)
    #dbg_declare(ptr %9, !126, !DIExpression(), !127)
  store i32 251, ptr %9, align 4, !dbg !128
  store i32 -2113601536, ptr %8, align 4, !dbg !129
  store i16 12027, ptr %7, align 2, !dbg !130
  store i64 0, ptr %5, align 8, !dbg !131
  store i64 70651297207679744, ptr %4, align 8, !dbg !132
  store i32 -7, ptr %3, align 4, !dbg !133
  store i64 2089739496336261183, ptr %2, align 8, !dbg !134
  %10 = load i64, ptr %5, align 8, !dbg !135
  store i64 %10, ptr %6, align 8, !dbg !136
  %11 = load i64, ptr %2, align 8, !dbg !137
  store i64 %11, ptr @y, align 8, !dbg !138
  %12 = load i32, ptr %3, align 4, !dbg !139
  store i32 %12, ptr @h_call_argument_1, align 4, !dbg !140
  %13 = load i64, ptr %4, align 8, !dbg !141
  store i64 %13, ptr @x, align 8, !dbg !142
  store ptr %6, ptr @f, align 8, !dbg !143
  %14 = load i16, ptr %7, align 2, !dbg !144
  store i16 %14, ptr @d, align 2, !dbg !145
  %15 = load i32, ptr %8, align 4, !dbg !146
  store i32 %15, ptr @b, align 4, !dbg !147
  %16 = load i32, ptr %9, align 4, !dbg !148
  store i32 %16, ptr @a, align 4, !dbg !149
  call void @j(), !dbg !150
  %17 = load i32, ptr @h_call_argument_1, align 4, !dbg !151
  %18 = call i64 @h(i32 noundef %17), !dbg !152
  store i64 %18, ptr @y, align 8, !dbg !153
  %19 = load i32, ptr @a, align 4, !dbg !154
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %19), !dbg !155
  %21 = load i32, ptr @b, align 4, !dbg !156
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21), !dbg !157
  %23 = load i16, ptr @d, align 2, !dbg !158
  %24 = zext i16 %23 to i32, !dbg !159
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %24), !dbg !160
  %26 = load i64, ptr @y, align 8, !dbg !161
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %26), !dbg !162
  %28 = load i32, ptr @h_call_argument_1, align 4, !dbg !163
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %28), !dbg !164
  %30 = load i64, ptr @x, align 8, !dbg !165
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %30), !dbg !166
  ret i32 0, !dbg !167
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!64, !65, !66, !67, !68, !69}
!llvm.ident = !{!70}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !32, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c", directory: ".", checksumkind: CSK_MD5, checksum: "b97f66fdf4eb13354b4442103b885597")
!4 = !{!5, !11, !13, !18, !23, !28, !0, !30, !37, !46, !52, !54, !56, !58, !61}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 60, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 61, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 62, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 88, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 11)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 63, type: !20, isLocal: true, isDefinition: true)
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !21)
!21 = !{!22}
!22 = !DISubrange(count: 9)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !3, line: 64, type: !25, isLocal: true, isDefinition: true)
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 192, elements: !26)
!26 = !{!27}
!27 = !DISubrange(count: 24)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !3, line: 65, type: !20, isLocal: true, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 5, type: !32, isLocal: false, isDefinition: true)
!32 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !33, line: 26, baseType: !34)
!33 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!34 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !35, line: 41, baseType: !36)
!35 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!36 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 9, type: !39, isLocal: false, isDefinition: true)
!39 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "u", file: !3, line: 7, size: 16, elements: !40)
!40 = !{!41}
!41 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !39, file: !3, line: 8, baseType: !42, size: 16)
!42 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint16_t", file: !43, line: 25, baseType: !44)
!43 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!44 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint16_t", file: !35, line: 40, baseType: !45)
!45 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 12, type: !48, isLocal: false, isDefinition: true)
!48 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !49, size: 64)
!49 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !33, line: 27, baseType: !50)
!50 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !35, line: 44, baseType: !51)
!51 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 14, type: !49, isLocal: false, isDefinition: true)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(name: "h_call_argument_1", scope: !2, file: !3, line: 28, type: !32, isLocal: false, isDefinition: true)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "y", scope: !2, file: !3, line: 29, type: !49, isLocal: false, isDefinition: true)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(name: "g", scope: !2, file: !3, line: 13, type: !60, isLocal: true, isDefinition: true)
!60 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !48, size: 64)
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 11, type: !63, isLocal: true, isDefinition: true)
!63 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!64 = !{i32 7, !"Dwarf Version", i32 5}
!65 = !{i32 2, !"Debug Info Version", i32 3}
!66 = !{i32 8, !"PIC Level", i32 2}
!67 = !{i32 7, !"PIE Level", i32 2}
!68 = !{i32 7, !"uwtable", i32 2}
!69 = !{i32 7, !"frame-pointer", i32 2}
!70 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!71 = distinct !DISubprogram(name: "h", scope: !3, file: !3, line: 16, type: !72, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !74)
!72 = !DISubroutineType(types: !73)
!73 = !{!49, !32}
!74 = !{}
!75 = !DILocalVariable(name: "i", arg: 1, scope: !71, file: !3, line: 16, type: !32)
!76 = !DILocation(line: 16, column: 19, scope: !71)
!77 = !DILocation(line: 18, column: 9, scope: !78)
!78 = distinct !DILexicalBlock(scope: !71, file: !3, line: 17, column: 3)
!79 = !DILocation(line: 18, column: 11, scope: !78)
!80 = !DILocation(line: 18, column: 31, scope: !78)
!81 = !DILocation(line: 18, column: 29, scope: !78)
!82 = !DILocation(line: 18, column: 34, scope: !78)
!83 = !DILocation(line: 18, column: 37, scope: !78)
!84 = !DILocation(line: 0, scope: !78)
!85 = !DILocation(line: 18, column: 7, scope: !78)
!86 = !DILocation(line: 19, column: 12, scope: !78)
!87 = !DILocation(line: 19, column: 5, scope: !78)
!88 = distinct !DISubprogram(name: "j", scope: !3, file: !3, line: 23, type: !89, scopeLine: 23, spFlags: DISPFlagDefinition, unit: !2)
!89 = !DISubroutineType(types: !90)
!90 = !{null}
!91 = !DILocation(line: 24, column: 3, scope: !88)
!92 = !DILocation(line: 24, column: 12, scope: !93)
!93 = distinct !DILexicalBlock(scope: !94, file: !3, line: 24, column: 3)
!94 = distinct !DILexicalBlock(scope: !88, file: !3, line: 24, column: 3)
!95 = !DILocation(line: 24, column: 3, scope: !94)
!96 = !DILocation(line: 25, column: 14, scope: !93)
!97 = !DILocation(line: 25, column: 13, scope: !93)
!98 = !DILocation(line: 25, column: 12, scope: !93)
!99 = !DILocation(line: 25, column: 10, scope: !93)
!100 = !DILocation(line: 25, column: 6, scope: !93)
!101 = !DILocation(line: 25, column: 8, scope: !93)
!102 = !DILocation(line: 25, column: 5, scope: !93)
!103 = !DILocation(line: 24, column: 15, scope: !93)
!104 = !DILocation(line: 24, column: 3, scope: !93)
!105 = distinct !{!105, !95, !106, !107}
!106 = !DILocation(line: 25, column: 15, scope: !94)
!107 = !{!"llvm.loop.mustprogress"}
!108 = !DILocation(line: 26, column: 1, scope: !88)
!109 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 31, type: !110, scopeLine: 31, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !74)
!110 = !DISubroutineType(types: !111)
!111 = !{!36}
!112 = !DILocalVariable(name: "val_7", scope: !109, file: !3, line: 32, type: !49)
!113 = !DILocation(line: 32, column: 11, scope: !109)
!114 = !DILocalVariable(name: "val_6", scope: !109, file: !3, line: 33, type: !32)
!115 = !DILocation(line: 33, column: 11, scope: !109)
!116 = !DILocalVariable(name: "val_5", scope: !109, file: !3, line: 34, type: !49)
!117 = !DILocation(line: 34, column: 11, scope: !109)
!118 = !DILocalVariable(name: "val_4", scope: !109, file: !3, line: 35, type: !49)
!119 = !DILocation(line: 35, column: 11, scope: !109)
!120 = !DILocalVariable(name: "temp_1", scope: !109, file: !3, line: 36, type: !49)
!121 = !DILocation(line: 36, column: 11, scope: !109)
!122 = !DILocalVariable(name: "val_3", scope: !109, file: !3, line: 37, type: !42)
!123 = !DILocation(line: 37, column: 12, scope: !109)
!124 = !DILocalVariable(name: "val_2", scope: !109, file: !3, line: 38, type: !32)
!125 = !DILocation(line: 38, column: 11, scope: !109)
!126 = !DILocalVariable(name: "val_1", scope: !109, file: !3, line: 39, type: !32)
!127 = !DILocation(line: 39, column: 11, scope: !109)
!128 = !DILocation(line: 41, column: 9, scope: !109)
!129 = !DILocation(line: 42, column: 9, scope: !109)
!130 = !DILocation(line: 43, column: 9, scope: !109)
!131 = !DILocation(line: 44, column: 9, scope: !109)
!132 = !DILocation(line: 45, column: 9, scope: !109)
!133 = !DILocation(line: 46, column: 9, scope: !109)
!134 = !DILocation(line: 47, column: 9, scope: !109)
!135 = !DILocation(line: 48, column: 12, scope: !109)
!136 = !DILocation(line: 48, column: 10, scope: !109)
!137 = !DILocation(line: 50, column: 7, scope: !109)
!138 = !DILocation(line: 50, column: 5, scope: !109)
!139 = !DILocation(line: 51, column: 23, scope: !109)
!140 = !DILocation(line: 51, column: 21, scope: !109)
!141 = !DILocation(line: 52, column: 7, scope: !109)
!142 = !DILocation(line: 52, column: 5, scope: !109)
!143 = !DILocation(line: 53, column: 5, scope: !109)
!144 = !DILocation(line: 54, column: 9, scope: !109)
!145 = !DILocation(line: 54, column: 7, scope: !109)
!146 = !DILocation(line: 55, column: 7, scope: !109)
!147 = !DILocation(line: 55, column: 5, scope: !109)
!148 = !DILocation(line: 56, column: 7, scope: !109)
!149 = !DILocation(line: 56, column: 5, scope: !109)
!150 = !DILocation(line: 57, column: 3, scope: !109)
!151 = !DILocation(line: 58, column: 9, scope: !109)
!152 = !DILocation(line: 58, column: 7, scope: !109)
!153 = !DILocation(line: 58, column: 5, scope: !109)
!154 = !DILocation(line: 60, column: 31, scope: !109)
!155 = !DILocation(line: 60, column: 3, scope: !109)
!156 = !DILocation(line: 61, column: 31, scope: !109)
!157 = !DILocation(line: 61, column: 3, scope: !109)
!158 = !DILocation(line: 62, column: 35, scope: !109)
!159 = !DILocation(line: 62, column: 33, scope: !109)
!160 = !DILocation(line: 62, column: 3, scope: !109)
!161 = !DILocation(line: 63, column: 31, scope: !109)
!162 = !DILocation(line: 63, column: 3, scope: !109)
!163 = !DILocation(line: 64, column: 47, scope: !109)
!164 = !DILocation(line: 64, column: 3, scope: !109)
!165 = !DILocation(line: 65, column: 31, scope: !109)
!166 = !DILocation(line: 65, column: 3, scope: !109)
!167 = !DILocation(line: 67, column: 3, scope: !109)
