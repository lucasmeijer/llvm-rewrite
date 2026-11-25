; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"GOOD\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"BAD\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !21 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !29, !DIExpression(), !30)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !31, !DIExpression(), !32)
  %6 = load i32, ptr %4, align 4, !dbg !33
  switch i32 %6, label %7 [
    i32 100, label %9
    i32 101, label %9
    i32 1023, label %9
  ], !dbg !34

7:                                                ; preds = %2
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !35
  store i32 0, ptr %3, align 4, !dbg !37
  br label %11, !dbg !37

9:                                                ; preds = %2, %2, %2
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !38
  store i32 1, ptr %3, align 4, !dbg !39
  br label %11, !dbg !39

11:                                               ; preds = %9, %7
  %12 = load i32, ptr %3, align 4, !dbg !40
  ret i32 %12, !dbg !40
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "31b6d9ea13e3d6679725c4ae046de6d7")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !22, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !28)
!22 = !DISubroutineType(types: !23)
!23 = !{!24, !24, !25}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!27 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!28 = !{}
!29 = !DILocalVariable(name: "argc", arg: 1, scope: !21, file: !2, line: 3, type: !24)
!30 = !DILocation(line: 3, column: 14, scope: !21)
!31 = !DILocalVariable(name: "argv", arg: 2, scope: !21, file: !2, line: 3, type: !25)
!32 = !DILocation(line: 3, column: 33, scope: !21)
!33 = !DILocation(line: 4, column: 12, scope: !21)
!34 = !DILocation(line: 4, column: 4, scope: !21)
!35 = !DILocation(line: 6, column: 6, scope: !36)
!36 = distinct !DILexicalBlock(scope: !21, file: !2, line: 4, column: 18)
!37 = !DILocation(line: 7, column: 6, scope: !36)
!38 = !DILocation(line: 11, column: 6, scope: !36)
!39 = !DILocation(line: 12, column: 6, scope: !36)
!40 = !DILocation(line: 14, column: 1, scope: !21)
