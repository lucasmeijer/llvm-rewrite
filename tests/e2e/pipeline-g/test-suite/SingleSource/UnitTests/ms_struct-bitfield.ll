; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct._struct_0 = type { i8 }
%struct._struct_7 = type { double }

@test_struct_0 = dso_local global %struct._struct_0 { i8 123 }, align 1, !dbg !0
@test_struct_1 = dso_local global { i8, i8, i8, i8 } { i8 82, i8 0, i8 57, i8 4 }, align 2, !dbg !5
@test_struct_2 = dso_local global { double, i8, [3 x i8], i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, [2 x i8] } { double 2.000000e+01, i8 31, [3 x i8] zeroinitializer, i8 -48, i8 56, i8 6, i8 0, i8 1, i8 0, i8 68, i8 58, i8 56, i8 26, [2 x i8] zeroinitializer }, align 8, !dbg !14
@test_struct_3 = dso_local global { i8, i8, i8, i8, i8, [3 x i8] } { i8 39, i8 -6, i8 -39, i8 3, i8 1, [3 x i8] zeroinitializer }, align 4, !dbg !28
@test_struct_4 = dso_local global { i8, [7 x i8], double, double, i8, i8, i8, [5 x i8] } { i8 61, [7 x i8] zeroinitializer, double 2.000000e+01, double 2.000000e+01, i8 12, i8 0, i8 0, [5 x i8] zeroinitializer }, align 8, !dbg !36
@test_struct_5 = dso_local global { i8, i8, [2 x i8], i8, [3 x i8], i8, [3 x i8] } { i8 -115, i8 3, [2 x i8] zeroinitializer, i8 1, [3 x i8] zeroinitializer, i8 57, [3 x i8] zeroinitializer }, align 4, !dbg !46
@test_struct_6 = dso_local global { i8, [3 x i8], i8, i8, i8, i8, i8, [7 x i8], double, i8, i8, [6 x i8], double } { i8 12, [3 x i8] zeroinitializer, i8 20, i8 -35, i8 69, i8 1, i8 0, [7 x i8] zeroinitializer, double 2.000000e+01, i8 -45, i8 1, [6 x i8] zeroinitializer, double 2.000000e+01 }, align 8, !dbg !55
@test_struct_7 = dso_local global %struct._struct_7 { double 2.000000e+01 }, align 8, !dbg !66
@test_struct_8 = dso_local global { i8, [3 x i8], i8, i8, [2 x i8], i8, i8, i8, i8, i8, [3 x i8], i8, i8, i8, i8 } { i8 126, [3 x i8] zeroinitializer, i8 29, i8 -73, [2 x i8] zeroinitializer, i8 125, i8 0, i8 6, i8 0, i8 0, [3 x i8] zeroinitializer, i8 126, i8 30, i8 37, i8 0 }, align 4, !dbg !72
@test_struct_9 = dso_local global { double, i8, i8, i8, [5 x i8], double, i8, i8, i8, [5 x i8] } { double 2.000000e+01, i8 67, i8 101, i8 23, [5 x i8] zeroinitializer, double 2.000000e+01, i8 -97, i8 72, i8 15, [5 x i8] zeroinitializer }, align 8, !dbg !84

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !109 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  ret i32 0, !dbg !112
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!98, !99, !100, !101, !102}
!llvm.ident = !{!103}
!llvm.errno.tbaa = !{!104}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "test_struct_0", scope: !2, file: !3, line: 113, type: !94, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield.c", directory: ".", checksumkind: CSK_MD5, checksum: "dc78d5ffe7cd35090561cb6fc96bd1b5")
!4 = !{!0, !5, !14, !28, !36, !46, !55, !66, !72, !84}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "test_struct_1", scope: !2, file: !3, line: 114, type: !7, isLocal: false, isDefinition: true)
!7 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_1", file: !3, line: 27, baseType: !8)
!8 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_1", file: !3, line: 22, size: 32, elements: !9)
!9 = !{!10, !12}
!10 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !8, file: !3, line: 24, baseType: !11, size: 8)
!11 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!12 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !8, file: !3, line: 25, baseType: !13, size: 13, offset: 16, flags: DIFlagBitField, extraData: i64 16)
!13 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(name: "test_struct_2", scope: !2, file: !3, line: 115, type: !16, isLocal: false, isDefinition: true)
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_2", file: !3, line: 39, baseType: !17)
!17 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_2", file: !3, line: 29, size: 192, elements: !18)
!18 = !{!19, !21, !23, !25, !26, !27}
!19 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !17, file: !3, line: 31, baseType: !20, size: 64)
!20 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !17, file: !3, line: 32, baseType: !22, size: 8, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!22 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "member_2", scope: !17, file: !3, line: 33, baseType: !24, size: 32, offset: 96, flags: DIFlagBitField, extraData: i64 96)
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "member_3", scope: !17, file: !3, line: 34, baseType: !22, size: 5, offset: 128, flags: DIFlagBitField, extraData: i64 128)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "member_4", scope: !17, file: !3, line: 35, baseType: !13, size: 14, offset: 144, flags: DIFlagBitField, extraData: i64 144)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "member_5", scope: !17, file: !3, line: 36, baseType: !13, size: 13, offset: 160, flags: DIFlagBitField, extraData: i64 160)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(name: "test_struct_3", scope: !2, file: !3, line: 116, type: !30, isLocal: false, isDefinition: true)
!30 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_3", file: !3, line: 47, baseType: !31)
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_3", file: !3, line: 41, size: 64, elements: !32)
!32 = !{!33, !35}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !31, file: !3, line: 43, baseType: !34, size: 26, flags: DIFlagBitField, extraData: i64 0)
!34 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !31, file: !3, line: 44, baseType: !22, size: 2, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(name: "test_struct_4", scope: !2, file: !3, line: 117, type: !38, isLocal: false, isDefinition: true)
!38 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_4", file: !3, line: 58, baseType: !39)
!39 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_4", file: !3, line: 49, size: 256, elements: !40)
!40 = !{!41, !42, !43, !44, !45}
!41 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !39, file: !3, line: 51, baseType: !22, size: 7, flags: DIFlagBitField, extraData: i64 0)
!42 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !39, file: !3, line: 52, baseType: !20, size: 64, offset: 64)
!43 = !DIDerivedType(tag: DW_TAG_member, name: "member_2", scope: !39, file: !3, line: 53, baseType: !20, size: 64, offset: 128)
!44 = !DIDerivedType(tag: DW_TAG_member, name: "member_3", scope: !39, file: !3, line: 54, baseType: !13, size: 5, offset: 192, flags: DIFlagBitField, extraData: i64 192)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "member_4", scope: !39, file: !3, line: 55, baseType: !11, size: 2, offset: 208, flags: DIFlagBitField, extraData: i64 208)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "test_struct_5", scope: !2, file: !3, line: 118, type: !48, isLocal: false, isDefinition: true)
!48 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_5", file: !3, line: 67, baseType: !49)
!49 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_5", file: !3, line: 60, size: 96, elements: !50)
!50 = !{!51, !53, !54}
!51 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !49, file: !3, line: 62, baseType: !52, size: 12, flags: DIFlagBitField, extraData: i64 0)
!52 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !49, file: !3, line: 63, baseType: !24, size: 1, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!54 = !DIDerivedType(tag: DW_TAG_member, name: "member_2", scope: !49, file: !3, line: 64, baseType: !52, size: 6, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "test_struct_6", scope: !2, file: !3, line: 119, type: !57, isLocal: false, isDefinition: true)
!57 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_6", file: !3, line: 79, baseType: !58)
!58 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_6", file: !3, line: 69, size: 320, elements: !59)
!59 = !{!60, !61, !62, !63, !64, !65}
!60 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !58, file: !3, line: 71, baseType: !22, size: 7, flags: DIFlagBitField, extraData: i64 0)
!61 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !58, file: !3, line: 72, baseType: !34, size: 25, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!62 = !DIDerivedType(tag: DW_TAG_member, name: "member_2", scope: !58, file: !3, line: 73, baseType: !11, size: 1, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!63 = !DIDerivedType(tag: DW_TAG_member, name: "member_3", scope: !58, file: !3, line: 74, baseType: !20, size: 64, offset: 128)
!64 = !DIDerivedType(tag: DW_TAG_member, name: "member_4", scope: !58, file: !3, line: 75, baseType: !13, size: 9, offset: 192, flags: DIFlagBitField, extraData: i64 192)
!65 = !DIDerivedType(tag: DW_TAG_member, name: "member_5", scope: !58, file: !3, line: 76, baseType: !20, size: 64, offset: 256)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(name: "test_struct_7", scope: !2, file: !3, line: 120, type: !68, isLocal: false, isDefinition: true)
!68 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_7", file: !3, line: 86, baseType: !69)
!69 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_7", file: !3, line: 81, size: 64, elements: !70)
!70 = !{!71}
!71 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !69, file: !3, line: 83, baseType: !20, size: 64)
!72 = !DIGlobalVariableExpression(var: !73, expr: !DIExpression())
!73 = distinct !DIGlobalVariable(name: "test_struct_8", scope: !2, file: !3, line: 121, type: !74, isLocal: false, isDefinition: true)
!74 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_8", file: !3, line: 100, baseType: !75)
!75 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_8", file: !3, line: 88, size: 160, elements: !76)
!76 = !{!77, !78, !79, !80, !81, !82, !83}
!77 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !75, file: !3, line: 90, baseType: !22, size: 7, flags: DIFlagBitField, extraData: i64 0)
!78 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !75, file: !3, line: 91, baseType: !24, size: 11, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!79 = !DIDerivedType(tag: DW_TAG_member, name: "member_2", scope: !75, file: !3, line: 92, baseType: !24, size: 5, offset: 43, flags: DIFlagBitField, extraData: i64 32)
!80 = !DIDerivedType(tag: DW_TAG_member, name: "member_4", scope: !75, file: !3, line: 94, baseType: !11, size: 8, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!81 = !DIDerivedType(tag: DW_TAG_member, name: "member_5", scope: !75, file: !3, line: 95, baseType: !52, size: 4, offset: 80, flags: DIFlagBitField, extraData: i64 80)
!82 = !DIDerivedType(tag: DW_TAG_member, name: "member_6", scope: !75, file: !3, line: 96, baseType: !22, size: 3, offset: 96, flags: DIFlagBitField, extraData: i64 96)
!83 = !DIDerivedType(tag: DW_TAG_member, name: "member_7", scope: !75, file: !3, line: 97, baseType: !24, size: 23, offset: 128, flags: DIFlagBitField, extraData: i64 128)
!84 = !DIGlobalVariableExpression(var: !85, expr: !DIExpression())
!85 = distinct !DIGlobalVariable(name: "test_struct_9", scope: !2, file: !3, line: 122, type: !86, isLocal: false, isDefinition: true)
!86 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_9", file: !3, line: 111, baseType: !87)
!87 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_9", file: !3, line: 102, size: 256, elements: !88)
!88 = !{!89, !90, !91, !92, !93}
!89 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !87, file: !3, line: 104, baseType: !20, size: 64)
!90 = !DIDerivedType(tag: DW_TAG_member, name: "member_1", scope: !87, file: !3, line: 105, baseType: !34, size: 6, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!91 = !DIDerivedType(tag: DW_TAG_member, name: "member_2", scope: !87, file: !3, line: 106, baseType: !24, size: 17, offset: 70, flags: DIFlagBitField, extraData: i64 64)
!92 = !DIDerivedType(tag: DW_TAG_member, name: "member_3", scope: !87, file: !3, line: 107, baseType: !20, size: 64, offset: 128)
!93 = !DIDerivedType(tag: DW_TAG_member, name: "member_4", scope: !87, file: !3, line: 108, baseType: !34, size: 22, offset: 192, flags: DIFlagBitField, extraData: i64 192)
!94 = !DIDerivedType(tag: DW_TAG_typedef, name: "struct_0", file: !3, line: 20, baseType: !95)
!95 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_struct_0", file: !3, line: 16, size: 8, elements: !96)
!96 = !{!97}
!97 = !DIDerivedType(tag: DW_TAG_member, name: "member_0", scope: !95, file: !3, line: 18, baseType: !11, size: 8)
!98 = !{i32 7, !"Dwarf Version", i32 5}
!99 = !{i32 2, !"Debug Info Version", i32 3}
!100 = !{i32 8, !"PIC Level", i32 2}
!101 = !{i32 7, !"PIE Level", i32 2}
!102 = !{i32 7, !"uwtable", i32 2}
!103 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!104 = !{!105, !106, i64 0}
!105 = !{!"__libc_errno", !106, i64 0}
!106 = !{!"int", !107, i64 0}
!107 = !{!"omnipotent char", !108, i64 0}
!108 = !{!"Simple C/C++ TBAA"}
!109 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 126, type: !110, scopeLine: 127, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!110 = !DISubroutineType(types: !111)
!111 = !{!24}
!112 = !DILocation(line: 159, column: 3, scope: !109, atomGroup: 1, atomRank: 1)
