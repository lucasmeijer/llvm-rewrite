; @source: tests/e2e/src/control/while_loop.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/while_loop.c'
source_filename = "tests/e2e/src/control/while_loop.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !9 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !14, !DIExpression(), !15)
  store i32 27, ptr %2, align 4, !dbg !15
    #dbg_declare(ptr %3, !16, !DIExpression(), !17)
  store i32 0, ptr %3, align 4, !dbg !17
  br label %4, !dbg !18

4:                                                ; preds = %18, %0
  %5 = load i32, ptr %2, align 4, !dbg !19
  %6 = icmp ne i32 %5, 1, !dbg !20
  br i1 %6, label %7, label %22, !dbg !18

7:                                                ; preds = %4
  %8 = load i32, ptr %2, align 4, !dbg !21
  %9 = srem i32 %8, 2, !dbg !23
  %10 = icmp ne i32 %9, 0, !dbg !23
  br i1 %10, label %11, label %15, !dbg !24

11:                                               ; preds = %7
  %12 = load i32, ptr %2, align 4, !dbg !25
  %13 = mul nsw i32 3, %12, !dbg !26
  %14 = add nsw i32 %13, 1, !dbg !27
  br label %18, !dbg !24

15:                                               ; preds = %7
  %16 = load i32, ptr %2, align 4, !dbg !28
  %17 = sdiv i32 %16, 2, !dbg !29
  br label %18, !dbg !24

18:                                               ; preds = %15, %11
  %19 = phi i32 [ %14, %11 ], [ %17, %15 ], !dbg !24
  store i32 %19, ptr %2, align 4, !dbg !30
  %20 = load i32, ptr %3, align 4, !dbg !31
  %21 = add nsw i32 %20, 1, !dbg !31
  store i32 %21, ptr %3, align 4, !dbg !31
  br label %4, !dbg !18, !llvm.loop !32

22:                                               ; preds = %4
  %23 = load i32, ptr %3, align 4, !dbg !35
  ret i32 %23, !dbg !36
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/control/while_loop.c", directory: ".", checksumkind: CSK_MD5, checksum: "faefa3e952723c351b7b51fe997b8945")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 1, type: !10, scopeLine: 1, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!10 = !DISubroutineType(types: !11)
!11 = !{!12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "n", scope: !9, file: !1, line: 2, type: !12)
!15 = !DILocation(line: 2, column: 7, scope: !9)
!16 = !DILocalVariable(name: "steps", scope: !9, file: !1, line: 2, type: !12)
!17 = !DILocation(line: 2, column: 15, scope: !9)
!18 = !DILocation(line: 3, column: 3, scope: !9)
!19 = !DILocation(line: 3, column: 10, scope: !9)
!20 = !DILocation(line: 3, column: 12, scope: !9)
!21 = !DILocation(line: 4, column: 10, scope: !22)
!22 = distinct !DILexicalBlock(scope: !9, file: !1, line: 3, column: 18)
!23 = !DILocation(line: 4, column: 12, scope: !22)
!24 = !DILocation(line: 4, column: 9, scope: !22)
!25 = !DILocation(line: 4, column: 23, scope: !22)
!26 = !DILocation(line: 4, column: 21, scope: !22)
!27 = !DILocation(line: 4, column: 25, scope: !22)
!28 = !DILocation(line: 4, column: 31, scope: !22)
!29 = !DILocation(line: 4, column: 33, scope: !22)
!30 = !DILocation(line: 4, column: 7, scope: !22)
!31 = !DILocation(line: 5, column: 10, scope: !22)
!32 = distinct !{!32, !18, !33, !34}
!33 = !DILocation(line: 6, column: 3, scope: !9)
!34 = !{!"llvm.loop.mustprogress"}
!35 = !DILocation(line: 7, column: 10, scope: !9)
!36 = !DILocation(line: 7, column: 3, scope: !9)
