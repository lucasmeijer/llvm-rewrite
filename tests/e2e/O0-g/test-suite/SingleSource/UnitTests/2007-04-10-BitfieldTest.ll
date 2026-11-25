; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.u = type { %struct.anon }
%struct.anon = type { i64 }

@.str = private unnamed_addr constant [12 x i8] c"p = 0x%02X\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !16 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca %union.u, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !23, !DIExpression(), !24)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !25, !DIExpression(), !26)
    #dbg_declare(ptr %6, !27, !DIExpression(), !49)
  store i64 82351535429844991, ptr %6, align 8, !dbg !50
  %7 = load i64, ptr %6, align 8, !dbg !51
  %8 = lshr i64 %7, 48, !dbg !51
  %9 = and i64 %8, 255, !dbg !51
  %10 = trunc i64 %9 to i32, !dbg !51
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !52
  ret i32 0, !dbg !53
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 28, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "f3fde0b7b63d8d93651eeba000c57803")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 24, type: !17, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !19, !20}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!22 = !{}
!23 = !DILocalVariable(name: "argc", arg: 1, scope: !16, file: !2, line: 24, type: !19)
!24 = !DILocation(line: 24, column: 14, scope: !16)
!25 = !DILocalVariable(name: "argv", arg: 2, scope: !16, file: !2, line: 24, type: !20)
!26 = !DILocation(line: 24, column: 26, scope: !16)
!27 = !DILocalVariable(name: "uu", scope: !16, file: !2, line: 26, type: !28)
!28 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "u", file: !2, line: 4, size: 64, elements: !29)
!29 = !{!30, !47}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "s", scope: !28, file: !2, line: 20, baseType: !31, size: 64)
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !28, file: !2, line: 5, size: 64, elements: !32)
!32 = !{!33, !35, !36, !37, !38, !39, !40, !41, !42, !43, !44, !45, !46}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !31, file: !2, line: 6, baseType: !34, size: 8, flags: DIFlagBitField, extraData: i64 0)
!34 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !31, file: !2, line: 7, baseType: !34, size: 3, offset: 8, flags: DIFlagBitField, extraData: i64 0)
!36 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !31, file: !2, line: 8, baseType: !34, size: 3, offset: 11, flags: DIFlagBitField, extraData: i64 0)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !31, file: !2, line: 9, baseType: !34, size: 3, offset: 14, flags: DIFlagBitField, extraData: i64 0)
!38 = !DIDerivedType(tag: DW_TAG_member, name: "e", scope: !31, file: !2, line: 10, baseType: !34, size: 3, offset: 17, flags: DIFlagBitField, extraData: i64 0)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "f", scope: !31, file: !2, line: 11, baseType: !34, size: 3, offset: 20, flags: DIFlagBitField, extraData: i64 0)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "g", scope: !31, file: !2, line: 12, baseType: !34, size: 3, offset: 23, flags: DIFlagBitField, extraData: i64 0)
!41 = !DIDerivedType(tag: DW_TAG_member, name: "h", scope: !31, file: !2, line: 13, baseType: !34, size: 3, offset: 26, flags: DIFlagBitField, extraData: i64 0)
!42 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !31, file: !2, line: 14, baseType: !34, size: 3, offset: 29, flags: DIFlagBitField, extraData: i64 0)
!43 = !DIDerivedType(tag: DW_TAG_member, name: "n", scope: !31, file: !2, line: 16, baseType: !34, size: 8, offset: 32, flags: DIFlagBitField, extraData: i64 0)
!44 = !DIDerivedType(tag: DW_TAG_member, name: "o", scope: !31, file: !2, line: 17, baseType: !34, size: 8, offset: 40, flags: DIFlagBitField, extraData: i64 0)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "p", scope: !31, file: !2, line: 18, baseType: !34, size: 8, offset: 48, flags: DIFlagBitField, extraData: i64 0)
!46 = !DIDerivedType(tag: DW_TAG_member, name: "q", scope: !31, file: !2, line: 19, baseType: !34, size: 8, offset: 56, flags: DIFlagBitField, extraData: i64 0)
!47 = !DIDerivedType(tag: DW_TAG_member, name: "token", scope: !28, file: !2, line: 21, baseType: !48, size: 64)
!48 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!49 = !DILocation(line: 26, column: 17, scope: !16)
!50 = !DILocation(line: 27, column: 18, scope: !16)
!51 = !DILocation(line: 28, column: 37, scope: !16)
!52 = !DILocation(line: 28, column: 9, scope: !16)
!53 = !DILocation(line: 29, column: 9, scope: !16)
