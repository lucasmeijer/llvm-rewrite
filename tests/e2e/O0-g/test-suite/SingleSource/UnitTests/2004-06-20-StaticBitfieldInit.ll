; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2004-06-20-StaticBitfieldInit.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2004-06-20-StaticBitfieldInit.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-06-20-StaticBitfieldInit.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@GV = dso_local global { i8, i8, [2 x i8] } { i8 -95, i8 8, [2 x i8] zeroinitializer }, align 4, !dbg !0
@.str = private unnamed_addr constant [10 x i8] c"%d %d %d\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !24 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load i16, ptr @GV, align 4, !dbg !28
  %3 = and i16 %2, 31, !dbg !28
  %4 = zext i16 %3 to i32, !dbg !28
  %5 = load i16, ptr @GV, align 4, !dbg !29
  %6 = lshr i16 %5, 5, !dbg !29
  %7 = and i16 %6, 63, !dbg !29
  %8 = zext i16 %7 to i32, !dbg !29
  %9 = load i16, ptr @GV, align 4, !dbg !30
  %10 = lshr i16 %9, 11, !dbg !30
  %11 = zext i16 %10 to i32, !dbg !30
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4, i32 noundef %8, i32 noundef %11), !dbg !31
  ret i32 0, !dbg !32
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "GV", scope: !2, file: !3, line: 9, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-06-20-StaticBitfieldInit.c", directory: ".", checksumkind: CSK_MD5, checksum: "feca618c8f0709886e2bbf467fe25dc8")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 12, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 10)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "T", file: !3, line: 3, size: 32, elements: !12)
!12 = !{!13, !15, !16}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !11, file: !3, line: 4, baseType: !14, size: 5, flags: DIFlagBitField, extraData: i64 0)
!14 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!15 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !11, file: !3, line: 5, baseType: !14, size: 6, offset: 5, flags: DIFlagBitField, extraData: i64 0)
!16 = !DIDerivedType(tag: DW_TAG_member, name: "Z", scope: !11, file: !3, line: 6, baseType: !14, size: 5, offset: 11, flags: DIFlagBitField, extraData: i64 0)
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 11, type: !25, scopeLine: 11, spFlags: DISPFlagDefinition, unit: !2)
!25 = !DISubroutineType(types: !26)
!26 = !{!27}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !DILocation(line: 12, column: 27, scope: !24)
!29 = !DILocation(line: 12, column: 33, scope: !24)
!30 = !DILocation(line: 12, column: 39, scope: !24)
!31 = !DILocation(line: 12, column: 3, scope: !24)
!32 = !DILocation(line: 13, column: 3, scope: !24)
