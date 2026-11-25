; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.rtx_def = type { i8, [3 x i8] }

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @i2(ptr noundef %0) #0 !dbg !16 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !26, !DIExpression(), !27)
  %3 = load ptr, ptr %2, align 8, !dbg !28
  %4 = load i8, ptr %3, align 4, !dbg !29
  %5 = and i8 %4, -2, !dbg !29
  %6 = or i8 %5, 0, !dbg !29
  store i8 %6, ptr %3, align 4, !dbg !29
  ret void, !dbg !30
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !31 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.rtx_def, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !35, !DIExpression(), !36)
  %3 = load i8, ptr %2, align 4, !dbg !37
  %4 = and i8 %3, -3, !dbg !37
  %5 = or i8 %4, 2, !dbg !37
  store i8 %5, ptr %2, align 4, !dbg !37
  call void @i2(ptr noundef %2), !dbg !38
  %6 = load i8, ptr %2, align 4, !dbg !39
  %7 = and i8 %6, 1, !dbg !39
  %8 = zext i8 %7 to i32, !dbg !39
  %9 = load i8, ptr %2, align 4, !dbg !40
  %10 = lshr i8 %9, 1, !dbg !40
  %11 = and i8 %10, 1, !dbg !40
  %12 = zext i8 %11 to i32, !dbg !40
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %12), !dbg !41
  ret i32 0, !dbg !42
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "b02e2998888488a9ddbc998106355fa0")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "i2", scope: !2, file: !2, line: 8, type: !17, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !25)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19}
!19 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !20, size: 64)
!20 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "rtx_def", file: !2, line: 3, size: 32, elements: !21)
!21 = !{!22, !24}
!22 = !DIDerivedType(tag: DW_TAG_member, name: "jump", scope: !20, file: !2, line: 4, baseType: !23, size: 1, flags: DIFlagBitField, extraData: i64 0)
!23 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "call", scope: !20, file: !2, line: 5, baseType: !23, size: 1, offset: 1, flags: DIFlagBitField, extraData: i64 0)
!25 = !{}
!26 = !DILocalVariable(name: "d", arg: 1, scope: !16, file: !2, line: 8, type: !19)
!27 = !DILocation(line: 8, column: 25, scope: !16)
!28 = !DILocation(line: 9, column: 3, scope: !16)
!29 = !DILocation(line: 9, column: 11, scope: !16)
!30 = !DILocation(line: 10, column: 1, scope: !16)
!31 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 12, type: !32, scopeLine: 12, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !25)
!32 = !DISubroutineType(types: !33)
!33 = !{!34}
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !DILocalVariable(name: "D", scope: !31, file: !2, line: 13, type: !20)
!36 = !DILocation(line: 13, column: 18, scope: !31)
!37 = !DILocation(line: 14, column: 10, scope: !31)
!38 = !DILocation(line: 15, column: 3, scope: !31)
!39 = !DILocation(line: 16, column: 23, scope: !31)
!40 = !DILocation(line: 16, column: 31, scope: !31)
!41 = !DILocation(line: 16, column: 3, scope: !31)
!42 = !DILocation(line: 17, column: 3, scope: !31)
