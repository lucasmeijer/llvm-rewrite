; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-31-CastToBool.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local void @testCastOps(i32 noundef %0) #0 !dbg !44 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !50
    #dbg_declare(ptr %2, !49, !DIExpression(), !51)
  %3 = load i32, ptr %2, align 4, !dbg !52, !tbaa !50
  %4 = load i32, ptr %2, align 4, !dbg !53, !tbaa !50
  %5 = icmp eq i32 %4, 2, !dbg !54
  br i1 %5, label %9, label %6, !dbg !55

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !56, !tbaa !50
  %8 = icmp eq i32 %7, 0, !dbg !57
  br label %9, !dbg !58

9:                                                ; preds = %6, %1
  %10 = phi i1 [ true, %1 ], [ %8, %6 ]
  %11 = zext i1 %10 to i32, !dbg !58
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %3, i32 noundef %11), !dbg !59
  %13 = load i32, ptr %2, align 4, !dbg !60, !tbaa !50
  %14 = load i32, ptr %2, align 4, !dbg !61, !tbaa !50
  %15 = icmp slt i32 %14, 2, !dbg !62
  br i1 %15, label %16, label %19, !dbg !63

16:                                               ; preds = %9
  %17 = load i32, ptr %2, align 4, !dbg !64, !tbaa !50
  %18 = icmp sgt i32 %17, -10, !dbg !65
  br label %19

19:                                               ; preds = %16, %9
  %20 = phi i1 [ false, %9 ], [ %18, %16 ], !dbg !66
  %21 = zext i1 %20 to i32, !dbg !67
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %13, i32 noundef %21), !dbg !68
  %23 = load i32, ptr %2, align 4, !dbg !69, !tbaa !50
  %24 = load i32, ptr %2, align 4, !dbg !70, !tbaa !50
  %25 = xor i32 %24, 2, !dbg !71
  %26 = xor i32 %25, -6, !dbg !72
  %27 = icmp ne i32 %26, 0, !dbg !73
  %28 = zext i1 %27 to i32, !dbg !73
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %23, i32 noundef %28), !dbg !74
  ret void, !dbg !75
}

declare !dbg !76 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local void @testBool(i1 noundef zeroext %0) #0 !dbg !83 {
  %2 = alloca i8, align 1
  %3 = zext i1 %0 to i8
  store i8 %3, ptr %2, align 1, !tbaa !88
    #dbg_declare(ptr %2, !87, !DIExpression(), !90)
  %4 = load i8, ptr %2, align 1, !dbg !91, !tbaa !88, !range !92, !noundef !93
  %5 = trunc i8 %4 to i1, !dbg !91
  %6 = zext i1 %5 to i32, !dbg !91
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %6), !dbg !94
  ret void, !dbg !95
}

; Function Attrs: nounwind uwtable
define dso_local void @testByte(i8 noundef signext %0) #0 !dbg !96 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1, !tbaa !101
    #dbg_declare(ptr %2, !100, !DIExpression(), !102)
  %3 = load i8, ptr %2, align 1, !dbg !103, !tbaa !101
  %4 = sext i8 %3 to i32, !dbg !103
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %4), !dbg !104
  %6 = load i8, ptr %2, align 1, !dbg !105, !tbaa !101
  %7 = sext i8 %6 to i32, !dbg !105
  %8 = icmp ne i32 %7, 0, !dbg !106
  call void @testBool(i1 noundef zeroext %8), !dbg !107
  ret void, !dbg !108
}

; Function Attrs: nounwind uwtable
define dso_local void @testShort(i16 noundef signext %0) #0 !dbg !109 {
  %2 = alloca i16, align 2
  store i16 %0, ptr %2, align 2, !tbaa !115
    #dbg_declare(ptr %2, !114, !DIExpression(), !117)
  %3 = load i16, ptr %2, align 2, !dbg !118, !tbaa !115
  %4 = sext i16 %3 to i32, !dbg !118
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %4), !dbg !119
  %6 = load i16, ptr %2, align 2, !dbg !120, !tbaa !115
  %7 = sext i16 %6 to i32, !dbg !120
  %8 = icmp ne i32 %7, 0, !dbg !121
  call void @testBool(i1 noundef zeroext %8), !dbg !122
  ret void, !dbg !123
}

; Function Attrs: nounwind uwtable
define dso_local void @testInt(i32 noundef %0) #0 !dbg !124 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !50
    #dbg_declare(ptr %2, !126, !DIExpression(), !127)
  %3 = load i32, ptr %2, align 4, !dbg !128, !tbaa !50
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %3), !dbg !129
  %5 = load i32, ptr %2, align 4, !dbg !130, !tbaa !50
  %6 = icmp ne i32 %5, 0, !dbg !131
  call void @testBool(i1 noundef zeroext %6), !dbg !132
  ret void, !dbg !133
}

; Function Attrs: nounwind uwtable
define dso_local void @testLong(i64 noundef %0) #0 !dbg !134 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !140
    #dbg_declare(ptr %2, !139, !DIExpression(), !142)
  %3 = load i64, ptr %2, align 8, !dbg !143, !tbaa !140
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %3), !dbg !144
  %5 = load i64, ptr %2, align 8, !dbg !145, !tbaa !140
  %6 = icmp ne i64 %5, 0, !dbg !146
  call void @testBool(i1 noundef zeroext %6), !dbg !147
  ret void, !dbg !148
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !149 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @testByte(i8 noundef signext 0), !dbg !152
  call void @testByte(i8 noundef signext 123), !dbg !153
  call void @testShort(i16 noundef signext 0), !dbg !154
  call void @testShort(i16 noundef signext 1234), !dbg !155
  call void @testInt(i32 noundef 0), !dbg !156
  call void @testInt(i32 noundef 1234), !dbg !157
  call void @testLong(i64 noundef 0), !dbg !158
  call void @testLong(i64 noundef 123121231231231), !dbg !159
  call void @testLong(i64 noundef 1230098424783699968), !dbg !160
  call void @testLong(i64 noundef 69920), !dbg !161
  call void @testCastOps(i32 noundef 2), !dbg !162
  ret i32 0, !dbg !163
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!29}
!llvm.module.flags = !{!33, !34, !35, !36, !37}
!llvm.ident = !{!38}
!llvm.errno.tbaa = !{!39}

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
!29 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !30, globals: !32, splitDebugInlining: false, nameTableKind: None)
!30 = !{!31}
!31 = !DIBasicType(name: "_Bool", size: 8, encoding: DW_ATE_boolean)
!32 = !{!0, !7, !12, !17, !22, !24}
!33 = !{i32 7, !"Dwarf Version", i32 5}
!34 = !{i32 2, !"Debug Info Version", i32 3}
!35 = !{i32 8, !"PIC Level", i32 2}
!36 = !{i32 7, !"PIE Level", i32 2}
!37 = !{i32 7, !"uwtable", i32 2}
!38 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!39 = !{!40, !41, i64 0}
!40 = !{!"__libc_errno", !41, i64 0}
!41 = !{!"int", !42, i64 0}
!42 = !{!"omnipotent char", !43, i64 0}
!43 = !{!"Simple C/C++ TBAA"}
!44 = distinct !DISubprogram(name: "testCastOps", scope: !2, file: !2, line: 3, type: !45, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !29, retainedNodes: !48, keyInstructions: true)
!45 = !DISubroutineType(types: !46)
!46 = !{null, !47}
!47 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!48 = !{!49}
!49 = !DILocalVariable(name: "y", arg: 1, scope: !44, file: !2, line: 3, type: !47)
!50 = !{!41, !41, i64 0}
!51 = !DILocation(line: 3, column: 22, scope: !44)
!52 = !DILocation(line: 5, column: 10, scope: !44)
!53 = !DILocation(line: 5, column: 23, scope: !44)
!54 = !DILocation(line: 5, column: 25, scope: !44, atomGroup: 1, atomRank: 2)
!55 = !DILocation(line: 5, column: 32, scope: !44, atomGroup: 1, atomRank: 1)
!56 = !DILocation(line: 5, column: 45, scope: !44)
!57 = !DILocation(line: 5, column: 47, scope: !44)
!58 = !DILocation(line: 5, column: 32, scope: !44)
!59 = !DILocation(line: 4, column: 3, scope: !44)
!60 = !DILocation(line: 7, column: 10, scope: !44)
!61 = !DILocation(line: 7, column: 23, scope: !44)
!62 = !DILocation(line: 7, column: 25, scope: !44, atomGroup: 2, atomRank: 2)
!63 = !DILocation(line: 7, column: 31, scope: !44, atomGroup: 2, atomRank: 1)
!64 = !DILocation(line: 7, column: 44, scope: !44)
!65 = !DILocation(line: 7, column: 46, scope: !44)
!66 = !DILocation(line: 0, scope: !44)
!67 = !DILocation(line: 7, column: 31, scope: !44)
!68 = !DILocation(line: 6, column: 3, scope: !44)
!69 = !DILocation(line: 9, column: 10, scope: !44)
!70 = !DILocation(line: 9, column: 22, scope: !44)
!71 = !DILocation(line: 9, column: 24, scope: !44)
!72 = !DILocation(line: 9, column: 28, scope: !44)
!73 = !DILocation(line: 9, column: 13, scope: !44)
!74 = !DILocation(line: 8, column: 3, scope: !44)
!75 = !DILocation(line: 10, column: 1, scope: !44, atomGroup: 3, atomRank: 1)
!76 = !DISubprogram(name: "printf", scope: !77, file: !77, line: 370, type: !78, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!77 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!78 = !DISubroutineType(types: !79)
!79 = !{!47, !80, null}
!80 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !81)
!81 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !82, size: 64)
!82 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!83 = distinct !DISubprogram(name: "testBool", scope: !2, file: !2, line: 12, type: !84, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !29, retainedNodes: !86, keyInstructions: true)
!84 = !DISubroutineType(types: !85)
!85 = !{null, !31}
!86 = !{!87}
!87 = !DILocalVariable(name: "X", arg: 1, scope: !83, file: !2, line: 12, type: !31)
!88 = !{!89, !89, i64 0}
!89 = !{!"_Bool", !42, i64 0}
!90 = !DILocation(line: 12, column: 21, scope: !83)
!91 = !DILocation(line: 13, column: 18, scope: !83)
!92 = !{i8 0, i8 2}
!93 = !{}
!94 = !DILocation(line: 13, column: 3, scope: !83)
!95 = !DILocation(line: 14, column: 1, scope: !83, atomGroup: 1, atomRank: 1)
!96 = distinct !DISubprogram(name: "testByte", scope: !2, file: !2, line: 16, type: !97, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !29, retainedNodes: !99, keyInstructions: true)
!97 = !DISubroutineType(types: !98)
!98 = !{null, !4}
!99 = !{!100}
!100 = !DILocalVariable(name: "X", arg: 1, scope: !96, file: !2, line: 16, type: !4)
!101 = !{!42, !42, i64 0}
!102 = !DILocation(line: 16, column: 20, scope: !96)
!103 = !DILocation(line: 17, column: 17, scope: !96)
!104 = !DILocation(line: 17, column: 3, scope: !96)
!105 = !DILocation(line: 18, column: 12, scope: !96)
!106 = !DILocation(line: 18, column: 14, scope: !96)
!107 = !DILocation(line: 18, column: 3, scope: !96)
!108 = !DILocation(line: 19, column: 1, scope: !96, atomGroup: 1, atomRank: 1)
!109 = distinct !DISubprogram(name: "testShort", scope: !2, file: !2, line: 21, type: !110, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !29, retainedNodes: !113, keyInstructions: true)
!110 = !DISubroutineType(types: !111)
!111 = !{null, !112}
!112 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!113 = !{!114}
!114 = !DILocalVariable(name: "X", arg: 1, scope: !109, file: !2, line: 21, type: !112)
!115 = !{!116, !116, i64 0}
!116 = !{!"short", !42, i64 0}
!117 = !DILocation(line: 21, column: 22, scope: !109)
!118 = !DILocation(line: 22, column: 17, scope: !109)
!119 = !DILocation(line: 22, column: 3, scope: !109)
!120 = !DILocation(line: 23, column: 12, scope: !109)
!121 = !DILocation(line: 23, column: 14, scope: !109)
!122 = !DILocation(line: 23, column: 3, scope: !109)
!123 = !DILocation(line: 24, column: 1, scope: !109, atomGroup: 1, atomRank: 1)
!124 = distinct !DISubprogram(name: "testInt", scope: !2, file: !2, line: 26, type: !45, scopeLine: 26, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !29, retainedNodes: !125, keyInstructions: true)
!125 = !{!126}
!126 = !DILocalVariable(name: "X", arg: 1, scope: !124, file: !2, line: 26, type: !47)
!127 = !DILocation(line: 26, column: 18, scope: !124)
!128 = !DILocation(line: 27, column: 17, scope: !124)
!129 = !DILocation(line: 27, column: 3, scope: !124)
!130 = !DILocation(line: 28, column: 12, scope: !124)
!131 = !DILocation(line: 28, column: 14, scope: !124)
!132 = !DILocation(line: 28, column: 3, scope: !124)
!133 = !DILocation(line: 29, column: 1, scope: !124, atomGroup: 1, atomRank: 1)
!134 = distinct !DISubprogram(name: "testLong", scope: !2, file: !2, line: 31, type: !135, scopeLine: 31, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !29, retainedNodes: !138, keyInstructions: true)
!135 = !DISubroutineType(types: !136)
!136 = !{null, !137}
!137 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!138 = !{!139}
!139 = !DILocalVariable(name: "X", arg: 1, scope: !134, file: !2, line: 31, type: !137)
!140 = !{!141, !141, i64 0}
!141 = !{!"long long", !42, i64 0}
!142 = !DILocation(line: 31, column: 25, scope: !134)
!143 = !DILocation(line: 32, column: 19, scope: !134)
!144 = !DILocation(line: 32, column: 3, scope: !134)
!145 = !DILocation(line: 33, column: 12, scope: !134)
!146 = !DILocation(line: 33, column: 14, scope: !134)
!147 = !DILocation(line: 33, column: 3, scope: !134)
!148 = !DILocation(line: 34, column: 1, scope: !134, atomGroup: 1, atomRank: 1)
!149 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 36, type: !150, scopeLine: 36, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !29, keyInstructions: true)
!150 = !DISubroutineType(types: !151)
!151 = !{!47}
!152 = !DILocation(line: 37, column: 3, scope: !149)
!153 = !DILocation(line: 38, column: 3, scope: !149)
!154 = !DILocation(line: 39, column: 3, scope: !149)
!155 = !DILocation(line: 40, column: 3, scope: !149)
!156 = !DILocation(line: 41, column: 3, scope: !149)
!157 = !DILocation(line: 42, column: 3, scope: !149)
!158 = !DILocation(line: 43, column: 3, scope: !149)
!159 = !DILocation(line: 44, column: 3, scope: !149)
!160 = !DILocation(line: 45, column: 3, scope: !149)
!161 = !DILocation(line: 46, column: 3, scope: !149)
!162 = !DILocation(line: 47, column: 3, scope: !149)
!163 = !DILocation(line: 48, column: 3, scope: !149, atomGroup: 1, atomRank: 1)
