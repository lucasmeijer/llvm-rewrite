; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-009.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local void @i() #0 !dbg !70 {
  br label %1, !dbg !73

1:                                                ; preds = %34, %0
  %2 = load i16, ptr @c, align 2, !dbg !74, !tbaa !77
  %3 = icmp ne i16 %2, 0, !dbg !79
  br i1 %3, label %4, label %37, !dbg !80

4:                                                ; preds = %1
  store i16 0, ptr @g, align 2, !dbg !81, !tbaa !77
  br label %5, !dbg !83

5:                                                ; preds = %30, %4
  %6 = load i16, ptr @g, align 2, !dbg !84, !tbaa !77
  %7 = sext i16 %6 to i32, !dbg !84
  %8 = icmp sle i32 %7, 8, !dbg !87
  br i1 %8, label %9, label %33, !dbg !88

9:                                                ; preds = %5
  %10 = load i32, ptr @b, align 4, !dbg !89, !tbaa !91
  %11 = load i32, ptr @a, align 4, !dbg !92, !tbaa !91
  %12 = and i32 %10, %11, !dbg !93
  %13 = load i32, ptr @a, align 4, !dbg !94, !tbaa !91
  %14 = xor i32 %12, %13, !dbg !95
  %15 = load i32, ptr @b, align 4, !dbg !96, !tbaa !91
  %16 = load i32, ptr @a, align 4, !dbg !97, !tbaa !91
  %17 = and i32 %15, %16, !dbg !98
  %18 = xor i32 %14, %17, !dbg !99
  %19 = load i32, ptr @b, align 4, !dbg !100, !tbaa !91
  %20 = xor i32 %18, %19, !dbg !101
  %21 = load i32, ptr @b, align 4, !dbg !102, !tbaa !91
  %22 = icmp ult i32 %20, %21, !dbg !103
  %23 = zext i1 %22 to i32, !dbg !104
  store i32 %23, ptr @h, align 4, !dbg !105, !tbaa !91
  %24 = load i32, ptr @h, align 4, !dbg !106, !tbaa !91
  %25 = load i8, ptr @d, align 1, !dbg !107, !tbaa !108
  %26 = zext i8 %25 to i32, !dbg !107
  %27 = xor i32 %26, %24, !dbg !109
  %28 = trunc i32 %27 to i8, !dbg !110
  store i8 %28, ptr @d, align 1, !dbg !111, !tbaa !108
  %29 = load ptr, ptr @f, align 8, !dbg !112, !tbaa !113
  store i32 0, ptr %29, align 4, !dbg !116, !tbaa !91
  br label %30, !dbg !117

30:                                               ; preds = %9
  %31 = load i16, ptr @g, align 2, !dbg !118, !tbaa !77
  %32 = add i16 %31, 1, !dbg !119
  store i16 %32, ptr @g, align 2, !dbg !120, !tbaa !77
  br label %5, !dbg !121, !llvm.loop !122

33:                                               ; preds = %5
  br label %34, !dbg !126

34:                                               ; preds = %33
  %35 = load i16, ptr @c, align 2, !dbg !127, !tbaa !77
  %36 = add i16 %35, -1, !dbg !128
  store i16 %36, ptr @c, align 2, !dbg !129, !tbaa !77
  br label %1, !dbg !130, !llvm.loop !131

37:                                               ; preds = %1
  ret void, !dbg !134
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !135 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !146
    #dbg_declare(ptr %2, !139, !DIExpression(), !147)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !148
    #dbg_declare(ptr %3, !140, !DIExpression(), !149)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !150
    #dbg_declare(ptr %4, !141, !DIExpression(), !151)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !152
    #dbg_declare(ptr %5, !142, !DIExpression(), !153)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !154
    #dbg_declare(ptr %6, !143, !DIExpression(), !155)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !156
    #dbg_declare(ptr %7, !144, !DIExpression(), !157)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !158
    #dbg_declare(ptr %8, !145, !DIExpression(), !159)
  store i32 0, ptr %8, align 4, !dbg !160, !tbaa !91
  store i32 1, ptr %7, align 4, !dbg !161, !tbaa !91
  store i32 -1, ptr %6, align 4, !dbg !162, !tbaa !91
  store i16 -32767, ptr %5, align 2, !dbg !163, !tbaa !77
  store i16 -32767, ptr %4, align 2, !dbg !164, !tbaa !77
  store i32 -2130706432, ptr %2, align 4, !dbg !165, !tbaa !91
  %9 = load i32, ptr %2, align 4, !dbg !166, !tbaa !91
  store i32 %9, ptr %3, align 4, !dbg !167, !tbaa !91
  store ptr %3, ptr @f, align 8, !dbg !168, !tbaa !113
  %10 = load i16, ptr %4, align 2, !dbg !169, !tbaa !77
  store i16 %10, ptr @g, align 2, !dbg !170, !tbaa !77
  %11 = load i16, ptr %5, align 2, !dbg !171, !tbaa !77
  store i16 %11, ptr @c, align 2, !dbg !172, !tbaa !77
  %12 = load i32, ptr %6, align 4, !dbg !173, !tbaa !91
  store i32 %12, ptr @h, align 4, !dbg !174, !tbaa !91
  %13 = load i32, ptr %7, align 4, !dbg !175, !tbaa !91
  store i32 %13, ptr @b, align 4, !dbg !176, !tbaa !91
  %14 = load i32, ptr %8, align 4, !dbg !177, !tbaa !91
  store i32 %14, ptr @a, align 4, !dbg !178, !tbaa !91
  call void @i(), !dbg !179
  %15 = load i32, ptr @a, align 4, !dbg !180, !tbaa !91
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %15), !dbg !181
  %17 = load i32, ptr @b, align 4, !dbg !182, !tbaa !91
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %17), !dbg !183
  %19 = load i16, ptr @c, align 2, !dbg !184, !tbaa !77
  %20 = sext i16 %19 to i32, !dbg !184
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %20), !dbg !185
  %22 = load i8, ptr @d, align 1, !dbg !186, !tbaa !108
  %23 = zext i8 %22 to i32, !dbg !186
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %23), !dbg !187
  %25 = load i16, ptr @g, align 2, !dbg !188, !tbaa !77
  %26 = sext i16 %25 to i32, !dbg !188
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %26), !dbg !189
  %28 = load i32, ptr @h, align 4, !dbg !190, !tbaa !91
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %28), !dbg !191
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !192
  ret i32 0, !dbg !193
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !194 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!59, !60, !61, !62, !63}
!llvm.ident = !{!64}
!llvm.errno.tbaa = !{!65}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 7, type: !9, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!64 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!65 = !{!66, !67, i64 0}
!66 = !{!"__libc_errno", !67, i64 0}
!67 = !{!"int", !68, i64 0}
!68 = !{!"omnipotent char", !69, i64 0}
!69 = !{!"Simple C/C++ TBAA"}
!70 = distinct !DISubprogram(name: "i", scope: !3, file: !3, line: 11, type: !71, scopeLine: 11, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!71 = !DISubroutineType(types: !72)
!72 = !{null}
!73 = !DILocation(line: 12, column: 3, scope: !70)
!74 = !DILocation(line: 12, column: 10, scope: !75)
!75 = distinct !DILexicalBlock(scope: !76, file: !3, line: 12, column: 3)
!76 = distinct !DILexicalBlock(scope: !70, file: !3, line: 12, column: 3)
!77 = !{!78, !78, i64 0}
!78 = !{!"short", !68, i64 0}
!79 = !DILocation(line: 12, column: 3, scope: !76, atomGroup: 1, atomRank: 1)
!80 = !DILocation(line: 12, column: 3, scope: !76, atomGroup: 2, atomRank: 1)
!81 = !DILocation(line: 13, column: 7, scope: !82, atomGroup: 3, atomRank: 1)
!82 = distinct !DILexicalBlock(scope: !75, file: !3, line: 12, column: 18)
!83 = !DILocation(line: 14, column: 5, scope: !82)
!84 = !DILocation(line: 14, column: 12, scope: !85)
!85 = distinct !DILexicalBlock(scope: !86, file: !3, line: 14, column: 5)
!86 = distinct !DILexicalBlock(scope: !82, file: !3, line: 14, column: 5)
!87 = !DILocation(line: 14, column: 14, scope: !85, atomGroup: 4, atomRank: 1)
!88 = !DILocation(line: 14, column: 5, scope: !86, atomGroup: 5, atomRank: 1)
!89 = !DILocation(line: 15, column: 13, scope: !90)
!90 = distinct !DILexicalBlock(scope: !85, file: !3, line: 14, column: 25)
!91 = !{!67, !67, i64 0}
!92 = !DILocation(line: 15, column: 17, scope: !90)
!93 = !DILocation(line: 15, column: 15, scope: !90)
!94 = !DILocation(line: 15, column: 22, scope: !90)
!95 = !DILocation(line: 15, column: 20, scope: !90)
!96 = !DILocation(line: 15, column: 27, scope: !90)
!97 = !DILocation(line: 15, column: 31, scope: !90)
!98 = !DILocation(line: 15, column: 29, scope: !90)
!99 = !DILocation(line: 15, column: 24, scope: !90)
!100 = !DILocation(line: 15, column: 36, scope: !90)
!101 = !DILocation(line: 15, column: 34, scope: !90)
!102 = !DILocation(line: 15, column: 41, scope: !90)
!103 = !DILocation(line: 15, column: 39, scope: !90, atomGroup: 6, atomRank: 3)
!104 = !DILocation(line: 15, column: 39, scope: !90, atomGroup: 6, atomRank: 2)
!105 = !DILocation(line: 15, column: 9, scope: !90, atomGroup: 6, atomRank: 1)
!106 = !DILocation(line: 16, column: 13, scope: !90)
!107 = !DILocation(line: 16, column: 10, scope: !90)
!108 = !{!68, !68, i64 0}
!109 = !DILocation(line: 16, column: 10, scope: !90, atomGroup: 7, atomRank: 3)
!110 = !DILocation(line: 16, column: 10, scope: !90, atomGroup: 7, atomRank: 2)
!111 = !DILocation(line: 16, column: 10, scope: !90, atomGroup: 7, atomRank: 1)
!112 = !DILocation(line: 17, column: 8, scope: !90)
!113 = !{!114, !114, i64 0}
!114 = !{!"p1 int", !115, i64 0}
!115 = !{!"any pointer", !68, i64 0}
!116 = !DILocation(line: 17, column: 10, scope: !90, atomGroup: 8, atomRank: 1)
!117 = !DILocation(line: 18, column: 5, scope: !90, atomGroup: 10, atomRank: 1)
!118 = !DILocation(line: 14, column: 21, scope: !85)
!119 = !DILocation(line: 14, column: 21, scope: !85, atomGroup: 9, atomRank: 2)
!120 = !DILocation(line: 14, column: 21, scope: !85, atomGroup: 9, atomRank: 1)
!121 = !DILocation(line: 14, column: 5, scope: !85)
!122 = distinct !{!122, !123, !124, !125}
!123 = !DILocation(line: 14, column: 5, scope: !86)
!124 = !DILocation(line: 18, column: 5, scope: !86)
!125 = !{!"llvm.loop.mustprogress"}
!126 = !DILocation(line: 19, column: 3, scope: !82, atomGroup: 12, atomRank: 1)
!127 = !DILocation(line: 12, column: 14, scope: !75)
!128 = !DILocation(line: 12, column: 14, scope: !75, atomGroup: 11, atomRank: 2)
!129 = !DILocation(line: 12, column: 14, scope: !75, atomGroup: 11, atomRank: 1)
!130 = !DILocation(line: 12, column: 3, scope: !75)
!131 = distinct !{!131, !132, !133, !125}
!132 = !DILocation(line: 12, column: 3, scope: !76)
!133 = !DILocation(line: 19, column: 3, scope: !76)
!134 = !DILocation(line: 20, column: 1, scope: !70, atomGroup: 13, atomRank: 1)
!135 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 22, type: !136, scopeLine: 22, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !138, keyInstructions: true)
!136 = !DISubroutineType(types: !137)
!137 = !{!58}
!138 = !{!139, !140, !141, !142, !143, !144, !145}
!139 = !DILocalVariable(name: "val_6", scope: !135, file: !3, line: 23, type: !56)
!140 = !DILocalVariable(name: "temp_1", scope: !135, file: !3, line: 24, type: !56)
!141 = !DILocalVariable(name: "val_5", scope: !135, file: !3, line: 25, type: !47)
!142 = !DILocalVariable(name: "val_4", scope: !135, file: !3, line: 26, type: !47)
!143 = !DILocalVariable(name: "val_3", scope: !135, file: !3, line: 27, type: !38)
!144 = !DILocalVariable(name: "val_2", scope: !135, file: !3, line: 28, type: !38)
!145 = !DILocalVariable(name: "val_1", scope: !135, file: !3, line: 29, type: !38)
!146 = !DILocation(line: 23, column: 3, scope: !135)
!147 = !DILocation(line: 23, column: 11, scope: !135)
!148 = !DILocation(line: 24, column: 3, scope: !135)
!149 = !DILocation(line: 24, column: 11, scope: !135)
!150 = !DILocation(line: 25, column: 3, scope: !135)
!151 = !DILocation(line: 25, column: 11, scope: !135)
!152 = !DILocation(line: 26, column: 3, scope: !135)
!153 = !DILocation(line: 26, column: 11, scope: !135)
!154 = !DILocation(line: 27, column: 3, scope: !135)
!155 = !DILocation(line: 27, column: 12, scope: !135)
!156 = !DILocation(line: 28, column: 3, scope: !135)
!157 = !DILocation(line: 28, column: 12, scope: !135)
!158 = !DILocation(line: 29, column: 3, scope: !135)
!159 = !DILocation(line: 29, column: 12, scope: !135)
!160 = !DILocation(line: 31, column: 9, scope: !135, atomGroup: 1, atomRank: 1)
!161 = !DILocation(line: 32, column: 9, scope: !135, atomGroup: 2, atomRank: 1)
!162 = !DILocation(line: 33, column: 9, scope: !135, atomGroup: 3, atomRank: 1)
!163 = !DILocation(line: 34, column: 9, scope: !135, atomGroup: 4, atomRank: 1)
!164 = !DILocation(line: 35, column: 9, scope: !135, atomGroup: 5, atomRank: 1)
!165 = !DILocation(line: 36, column: 9, scope: !135, atomGroup: 6, atomRank: 1)
!166 = !DILocation(line: 37, column: 12, scope: !135, atomGroup: 7, atomRank: 2)
!167 = !DILocation(line: 37, column: 10, scope: !135, atomGroup: 7, atomRank: 1)
!168 = !DILocation(line: 39, column: 5, scope: !135, atomGroup: 8, atomRank: 1)
!169 = !DILocation(line: 40, column: 7, scope: !135, atomGroup: 9, atomRank: 2)
!170 = !DILocation(line: 40, column: 5, scope: !135, atomGroup: 9, atomRank: 1)
!171 = !DILocation(line: 41, column: 7, scope: !135, atomGroup: 10, atomRank: 2)
!172 = !DILocation(line: 41, column: 5, scope: !135, atomGroup: 10, atomRank: 1)
!173 = !DILocation(line: 42, column: 7, scope: !135, atomGroup: 11, atomRank: 2)
!174 = !DILocation(line: 42, column: 5, scope: !135, atomGroup: 11, atomRank: 1)
!175 = !DILocation(line: 43, column: 7, scope: !135, atomGroup: 12, atomRank: 2)
!176 = !DILocation(line: 43, column: 5, scope: !135, atomGroup: 12, atomRank: 1)
!177 = !DILocation(line: 44, column: 7, scope: !135, atomGroup: 13, atomRank: 2)
!178 = !DILocation(line: 44, column: 5, scope: !135, atomGroup: 13, atomRank: 1)
!179 = !DILocation(line: 45, column: 3, scope: !135)
!180 = !DILocation(line: 47, column: 31, scope: !135)
!181 = !DILocation(line: 47, column: 3, scope: !135)
!182 = !DILocation(line: 48, column: 31, scope: !135)
!183 = !DILocation(line: 48, column: 3, scope: !135)
!184 = !DILocation(line: 49, column: 31, scope: !135)
!185 = !DILocation(line: 49, column: 3, scope: !135)
!186 = !DILocation(line: 50, column: 30, scope: !135)
!187 = !DILocation(line: 50, column: 3, scope: !135)
!188 = !DILocation(line: 51, column: 31, scope: !135)
!189 = !DILocation(line: 51, column: 3, scope: !135)
!190 = !DILocation(line: 52, column: 31, scope: !135)
!191 = !DILocation(line: 52, column: 3, scope: !135)
!192 = !DILocation(line: 55, column: 1, scope: !135)
!193 = !DILocation(line: 54, column: 3, scope: !135, atomGroup: 15, atomRank: 1)
!194 = !DISubprogram(name: "printf", scope: !195, file: !195, line: 370, type: !196, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!195 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!196 = !DISubroutineType(types: !197)
!197 = !{!58, !198, null}
!198 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !199)
!199 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !200, size: 64)
!200 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !17)
