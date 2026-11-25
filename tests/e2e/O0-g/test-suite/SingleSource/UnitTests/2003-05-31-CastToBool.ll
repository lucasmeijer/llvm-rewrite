; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-31-CastToBool.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-31-CastToBool.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-31-CastToBool.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [34 x i8] c"y = %d, (y == 2 || y == 0) == %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [32 x i8] c"y = %d, (y > 2 || y < 5) == %d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [28 x i8] c"y = %d, (y ^ 2 ^ ~y) == %d\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [4 x i8] c"%d \00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [6 x i8] c"%lld \00", align 1, !dbg !24

; Function Attrs: noinline nounwind uwtable
define dso_local void @testCastOps(i32 noundef %0) #0 !dbg !40 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !45, !DIExpression(), !46)
  %3 = load i32, ptr %2, align 4, !dbg !47
  %4 = load i32, ptr %2, align 4, !dbg !48
  %5 = icmp eq i32 %4, 2, !dbg !49
  br i1 %5, label %9, label %6, !dbg !50

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !51
  %8 = icmp eq i32 %7, 0, !dbg !52
  br label %9, !dbg !50

9:                                                ; preds = %6, %1
  %10 = phi i1 [ true, %1 ], [ %8, %6 ]
  %11 = zext i1 %10 to i32, !dbg !50
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %3, i32 noundef %11), !dbg !53
  %13 = load i32, ptr %2, align 4, !dbg !54
  %14 = load i32, ptr %2, align 4, !dbg !55
  %15 = icmp slt i32 %14, 2, !dbg !56
  br i1 %15, label %16, label %19, !dbg !57

16:                                               ; preds = %9
  %17 = load i32, ptr %2, align 4, !dbg !58
  %18 = icmp sgt i32 %17, -10, !dbg !59
  br label %19

19:                                               ; preds = %16, %9
  %20 = phi i1 [ false, %9 ], [ %18, %16 ], !dbg !60
  %21 = zext i1 %20 to i32, !dbg !57
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %13, i32 noundef %21), !dbg !61
  %23 = load i32, ptr %2, align 4, !dbg !62
  %24 = load i32, ptr %2, align 4, !dbg !63
  %25 = xor i32 %24, 2, !dbg !64
  %26 = xor i32 %25, -6, !dbg !65
  %27 = icmp ne i32 %26, 0, !dbg !66
  %28 = zext i1 %27 to i32, !dbg !66
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %23, i32 noundef %28), !dbg !67
  ret void, !dbg !68
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @testBool(i1 noundef zeroext %0) #0 !dbg !69 {
  %2 = alloca i8, align 1
  %3 = zext i1 %0 to i8
  store i8 %3, ptr %2, align 1
    #dbg_declare(ptr %2, !72, !DIExpression(), !73)
  %4 = load i8, ptr %2, align 1, !dbg !74
  %5 = icmp ne i8 %4, 0, !dbg !74
  %6 = zext i1 %5 to i32, !dbg !74
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %6), !dbg !75
  ret void, !dbg !76
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @testByte(i8 noundef signext %0) #0 !dbg !77 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1
    #dbg_declare(ptr %2, !80, !DIExpression(), !81)
  %3 = load i8, ptr %2, align 1, !dbg !82
  %4 = sext i8 %3 to i32, !dbg !82
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %4), !dbg !83
  %6 = load i8, ptr %2, align 1, !dbg !84
  %7 = sext i8 %6 to i32, !dbg !84
  %8 = icmp ne i32 %7, 0, !dbg !85
  call void @testBool(i1 noundef zeroext %8), !dbg !86
  ret void, !dbg !87
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @testShort(i16 noundef signext %0) #0 !dbg !88 {
  %2 = alloca i16, align 2
  store i16 %0, ptr %2, align 2
    #dbg_declare(ptr %2, !92, !DIExpression(), !93)
  %3 = load i16, ptr %2, align 2, !dbg !94
  %4 = sext i16 %3 to i32, !dbg !94
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %4), !dbg !95
  %6 = load i16, ptr %2, align 2, !dbg !96
  %7 = sext i16 %6 to i32, !dbg !96
  %8 = icmp ne i32 %7, 0, !dbg !97
  call void @testBool(i1 noundef zeroext %8), !dbg !98
  ret void, !dbg !99
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @testInt(i32 noundef %0) #0 !dbg !100 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !101, !DIExpression(), !102)
  %3 = load i32, ptr %2, align 4, !dbg !103
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %3), !dbg !104
  %5 = load i32, ptr %2, align 4, !dbg !105
  %6 = icmp ne i32 %5, 0, !dbg !106
  call void @testBool(i1 noundef zeroext %6), !dbg !107
  ret void, !dbg !108
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @testLong(i64 noundef %0) #0 !dbg !109 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !113, !DIExpression(), !114)
  %3 = load i64, ptr %2, align 8, !dbg !115
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %3), !dbg !116
  %5 = load i64, ptr %2, align 8, !dbg !117
  %6 = icmp ne i64 %5, 0, !dbg !118
  call void @testBool(i1 noundef zeroext %6), !dbg !119
  ret void, !dbg !120
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !121 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @testByte(i8 noundef signext 0), !dbg !124
  call void @testByte(i8 noundef signext 123), !dbg !125
  call void @testShort(i16 noundef signext 0), !dbg !126
  call void @testShort(i16 noundef signext 1234), !dbg !127
  call void @testInt(i32 noundef 0), !dbg !128
  call void @testInt(i32 noundef 1234), !dbg !129
  call void @testLong(i64 noundef 0), !dbg !130
  call void @testLong(i64 noundef 123121231231231), !dbg !131
  call void @testLong(i64 noundef 1230098424783699968), !dbg !132
  call void @testLong(i64 noundef 69920), !dbg !133
  call void @testCastOps(i32 noundef 2), !dbg !134
  ret i32 0, !dbg !135
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!29}
!llvm.module.flags = !{!33, !34, !35, !36, !37, !38}
!llvm.ident = !{!39}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-31-CastToBool.c", directory: ".", checksumkind: CSK_MD5, checksum: "7b34bc069410ecbc93a9f018d7421bef")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 272, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 34)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 256, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 32)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 28)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 4)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 17, type: !19, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 32, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 6)
!29 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !30, globals: !32, splitDebugInlining: false, nameTableKind: None)
!30 = !{!31}
!31 = !DIBasicType(name: "_Bool", size: 8, encoding: DW_ATE_boolean)
!32 = !{!0, !7, !12, !17, !22, !24}
!33 = !{i32 7, !"Dwarf Version", i32 5}
!34 = !{i32 2, !"Debug Info Version", i32 3}
!35 = !{i32 8, !"PIC Level", i32 2}
!36 = !{i32 7, !"PIE Level", i32 2}
!37 = !{i32 7, !"uwtable", i32 2}
!38 = !{i32 7, !"frame-pointer", i32 2}
!39 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!40 = distinct !DISubprogram(name: "testCastOps", scope: !2, file: !2, line: 3, type: !41, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !29, retainedNodes: !44)
!41 = !DISubroutineType(types: !42)
!42 = !{null, !43}
!43 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!44 = !{}
!45 = !DILocalVariable(name: "y", arg: 1, scope: !40, file: !2, line: 3, type: !43)
!46 = !DILocation(line: 3, column: 22, scope: !40)
!47 = !DILocation(line: 5, column: 10, scope: !40)
!48 = !DILocation(line: 5, column: 23, scope: !40)
!49 = !DILocation(line: 5, column: 25, scope: !40)
!50 = !DILocation(line: 5, column: 32, scope: !40)
!51 = !DILocation(line: 5, column: 45, scope: !40)
!52 = !DILocation(line: 5, column: 47, scope: !40)
!53 = !DILocation(line: 4, column: 3, scope: !40)
!54 = !DILocation(line: 7, column: 10, scope: !40)
!55 = !DILocation(line: 7, column: 23, scope: !40)
!56 = !DILocation(line: 7, column: 25, scope: !40)
!57 = !DILocation(line: 7, column: 31, scope: !40)
!58 = !DILocation(line: 7, column: 44, scope: !40)
!59 = !DILocation(line: 7, column: 46, scope: !40)
!60 = !DILocation(line: 0, scope: !40)
!61 = !DILocation(line: 6, column: 3, scope: !40)
!62 = !DILocation(line: 9, column: 10, scope: !40)
!63 = !DILocation(line: 9, column: 22, scope: !40)
!64 = !DILocation(line: 9, column: 24, scope: !40)
!65 = !DILocation(line: 9, column: 28, scope: !40)
!66 = !DILocation(line: 9, column: 13, scope: !40)
!67 = !DILocation(line: 8, column: 3, scope: !40)
!68 = !DILocation(line: 10, column: 1, scope: !40)
!69 = distinct !DISubprogram(name: "testBool", scope: !2, file: !2, line: 12, type: !70, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !29, retainedNodes: !44)
!70 = !DISubroutineType(types: !71)
!71 = !{null, !31}
!72 = !DILocalVariable(name: "X", arg: 1, scope: !69, file: !2, line: 12, type: !31)
!73 = !DILocation(line: 12, column: 21, scope: !69)
!74 = !DILocation(line: 13, column: 18, scope: !69)
!75 = !DILocation(line: 13, column: 3, scope: !69)
!76 = !DILocation(line: 14, column: 1, scope: !69)
!77 = distinct !DISubprogram(name: "testByte", scope: !2, file: !2, line: 16, type: !78, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !29, retainedNodes: !44)
!78 = !DISubroutineType(types: !79)
!79 = !{null, !4}
!80 = !DILocalVariable(name: "X", arg: 1, scope: !77, file: !2, line: 16, type: !4)
!81 = !DILocation(line: 16, column: 20, scope: !77)
!82 = !DILocation(line: 17, column: 17, scope: !77)
!83 = !DILocation(line: 17, column: 3, scope: !77)
!84 = !DILocation(line: 18, column: 12, scope: !77)
!85 = !DILocation(line: 18, column: 14, scope: !77)
!86 = !DILocation(line: 18, column: 3, scope: !77)
!87 = !DILocation(line: 19, column: 1, scope: !77)
!88 = distinct !DISubprogram(name: "testShort", scope: !2, file: !2, line: 21, type: !89, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !29, retainedNodes: !44)
!89 = !DISubroutineType(types: !90)
!90 = !{null, !91}
!91 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!92 = !DILocalVariable(name: "X", arg: 1, scope: !88, file: !2, line: 21, type: !91)
!93 = !DILocation(line: 21, column: 22, scope: !88)
!94 = !DILocation(line: 22, column: 17, scope: !88)
!95 = !DILocation(line: 22, column: 3, scope: !88)
!96 = !DILocation(line: 23, column: 12, scope: !88)
!97 = !DILocation(line: 23, column: 14, scope: !88)
!98 = !DILocation(line: 23, column: 3, scope: !88)
!99 = !DILocation(line: 24, column: 1, scope: !88)
!100 = distinct !DISubprogram(name: "testInt", scope: !2, file: !2, line: 26, type: !41, scopeLine: 26, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !29, retainedNodes: !44)
!101 = !DILocalVariable(name: "X", arg: 1, scope: !100, file: !2, line: 26, type: !43)
!102 = !DILocation(line: 26, column: 18, scope: !100)
!103 = !DILocation(line: 27, column: 17, scope: !100)
!104 = !DILocation(line: 27, column: 3, scope: !100)
!105 = !DILocation(line: 28, column: 12, scope: !100)
!106 = !DILocation(line: 28, column: 14, scope: !100)
!107 = !DILocation(line: 28, column: 3, scope: !100)
!108 = !DILocation(line: 29, column: 1, scope: !100)
!109 = distinct !DISubprogram(name: "testLong", scope: !2, file: !2, line: 31, type: !110, scopeLine: 31, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !29, retainedNodes: !44)
!110 = !DISubroutineType(types: !111)
!111 = !{null, !112}
!112 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!113 = !DILocalVariable(name: "X", arg: 1, scope: !109, file: !2, line: 31, type: !112)
!114 = !DILocation(line: 31, column: 25, scope: !109)
!115 = !DILocation(line: 32, column: 19, scope: !109)
!116 = !DILocation(line: 32, column: 3, scope: !109)
!117 = !DILocation(line: 33, column: 12, scope: !109)
!118 = !DILocation(line: 33, column: 14, scope: !109)
!119 = !DILocation(line: 33, column: 3, scope: !109)
!120 = !DILocation(line: 34, column: 1, scope: !109)
!121 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 36, type: !122, scopeLine: 36, spFlags: DISPFlagDefinition, unit: !29)
!122 = !DISubroutineType(types: !123)
!123 = !{!43}
!124 = !DILocation(line: 37, column: 3, scope: !121)
!125 = !DILocation(line: 38, column: 3, scope: !121)
!126 = !DILocation(line: 39, column: 3, scope: !121)
!127 = !DILocation(line: 40, column: 3, scope: !121)
!128 = !DILocation(line: 41, column: 3, scope: !121)
!129 = !DILocation(line: 42, column: 3, scope: !121)
!130 = !DILocation(line: 43, column: 3, scope: !121)
!131 = !DILocation(line: 44, column: 3, scope: !121)
!132 = !DILocation(line: 45, column: 3, scope: !121)
!133 = !DILocation(line: 46, column: 3, scope: !121)
!134 = !DILocation(line: 47, column: 3, scope: !121)
!135 = !DILocation(line: 48, column: 3, scope: !121)
