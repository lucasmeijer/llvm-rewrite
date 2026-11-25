; @source: tests/e2e/src/calls/simple_call.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/simple_call.c'
source_filename = "tests/e2e/src/calls/simple_call.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @twice(i32 noundef %0) #0 !dbg !9 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !14, !DIExpression(), !15)
  %3 = load i32, ptr %2, align 4, !dbg !16
  %4 = load i32, ptr %2, align 4, !dbg !17
  %5 = call i32 @add(i32 noundef %3, i32 noundef %4), !dbg !18
  ret i32 %5, !dbg !19
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @add(i32 noundef %0, i32 noundef %1) #0 !dbg !20 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !23, !DIExpression(), !24)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !25, !DIExpression(), !26)
  %5 = load i32, ptr %3, align 4, !dbg !27
  %6 = load i32, ptr %4, align 4, !dbg !28
  %7 = add nsw i32 %5, %6, !dbg !29
  ret i32 %7, !dbg !30
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !31 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @add(i32 noundef 10, i32 noundef 11), !dbg !34
  %3 = call i32 @twice(i32 noundef %2), !dbg !35
  ret i32 %3, !dbg !36
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/calls/simple_call.c", directory: ".", checksumkind: CSK_MD5, checksum: "8f04a4a8bb4fd32e163bc34113cc9b67")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "twice", scope: !1, file: !1, line: 2, type: !10, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "x", arg: 1, scope: !9, file: !1, line: 2, type: !12)
!15 = !DILocation(line: 2, column: 15, scope: !9)
!16 = !DILocation(line: 2, column: 31, scope: !9)
!17 = !DILocation(line: 2, column: 34, scope: !9)
!18 = !DILocation(line: 2, column: 27, scope: !9)
!19 = !DILocation(line: 2, column: 20, scope: !9)
!20 = distinct !DISubprogram(name: "add", scope: !1, file: !1, line: 1, type: !21, scopeLine: 1, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !0, retainedNodes: !13)
!21 = !DISubroutineType(types: !22)
!22 = !{!12, !12, !12}
!23 = !DILocalVariable(name: "a", arg: 1, scope: !20, file: !1, line: 1, type: !12)
!24 = !DILocation(line: 1, column: 20, scope: !20)
!25 = !DILocalVariable(name: "b", arg: 2, scope: !20, file: !1, line: 1, type: !12)
!26 = !DILocation(line: 1, column: 27, scope: !20)
!27 = !DILocation(line: 1, column: 39, scope: !20)
!28 = !DILocation(line: 1, column: 43, scope: !20)
!29 = !DILocation(line: 1, column: 41, scope: !20)
!30 = !DILocation(line: 1, column: 32, scope: !20)
!31 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 3, type: !32, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0)
!32 = !DISubroutineType(types: !33)
!33 = !{!12}
!34 = !DILocation(line: 3, column: 31, scope: !31)
!35 = !DILocation(line: 3, column: 25, scope: !31)
!36 = !DILocation(line: 3, column: 18, scope: !31)
