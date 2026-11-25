; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [10 x i8] c"foo = %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @foo(i64 noundef %0) #0 !dbg !16 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !22, !DIExpression(), !23)
  %4 = load i64, ptr %3, align 8, !dbg !24
  switch i64 %4, label %7 [
    i64 0, label %5
    i64 -1, label %6
  ], !dbg !25

5:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !26
  br label %8, !dbg !26

6:                                                ; preds = %1
  store i32 2, ptr %2, align 4, !dbg !28
  br label %8, !dbg !28

7:                                                ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !29
  br label %8, !dbg !29

8:                                                ; preds = %7, %6, %5
  %9 = load i32, ptr %2, align 4, !dbg !30
  ret i32 %9, !dbg !30
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !31 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !34, !DIExpression(), !35)
  %3 = call i32 @foo(i64 noundef 4294967295), !dbg !36
  store i32 %3, ptr %2, align 4, !dbg !35
  %4 = load i32, ptr %2, align 4, !dbg !37
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !38
  %6 = load i32, ptr %2, align 4, !dbg !39
  ret i32 %6, !dbg !40
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 17, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c", directory: ".", checksumkind: CSK_MD5, checksum: "c1d14a2d4109b7df4520c507bd8d5ef1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 10)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 5, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!21 = !{}
!22 = !DILocalVariable(name: "v", arg: 1, scope: !16, file: !2, line: 5, type: !20)
!23 = !DILocation(line: 5, column: 19, scope: !16)
!24 = !DILocation(line: 6, column: 13, scope: !16)
!25 = !DILocation(line: 6, column: 5, scope: !16)
!26 = !DILocation(line: 8, column: 9, scope: !27)
!27 = distinct !DILexicalBlock(scope: !16, file: !2, line: 6, column: 16)
!28 = !DILocation(line: 10, column: 9, scope: !27)
!29 = !DILocation(line: 12, column: 5, scope: !16)
!30 = !DILocation(line: 13, column: 1, scope: !16)
!31 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !32, scopeLine: 15, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!32 = !DISubroutineType(types: !33)
!33 = !{!19}
!34 = !DILocalVariable(name: "r", scope: !31, file: !2, line: 16, type: !19)
!35 = !DILocation(line: 16, column: 9, scope: !31)
!36 = !DILocation(line: 16, column: 13, scope: !31)
!37 = !DILocation(line: 17, column: 26, scope: !31)
!38 = !DILocation(line: 17, column: 5, scope: !31)
!39 = !DILocation(line: 18, column: 12, scope: !31)
!40 = !DILocation(line: 18, column: 5, scope: !31)
