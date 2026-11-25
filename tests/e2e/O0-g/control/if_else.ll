; @source: tests/e2e/src/control/if_else.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/if_else.c'
source_filename = "tests/e2e/src/control/if_else.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @classify(i32 noundef %0) #0 !dbg !9 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !14, !DIExpression(), !15)
  %4 = load i32, ptr %3, align 4, !dbg !16
  %5 = icmp slt i32 %4, 0, !dbg !18
  br i1 %5, label %6, label %7, !dbg !18

6:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !19
  br label %18, !dbg !19

7:                                                ; preds = %1
  %8 = load i32, ptr %3, align 4, !dbg !20
  %9 = icmp eq i32 %8, 0, !dbg !22
  br i1 %9, label %10, label %11, !dbg !22

10:                                               ; preds = %7
  store i32 2, ptr %2, align 4, !dbg !23
  br label %18, !dbg !23

11:                                               ; preds = %7
  %12 = load i32, ptr %3, align 4, !dbg !24
  %13 = icmp slt i32 %12, 10, !dbg !26
  br i1 %13, label %14, label %15, !dbg !26

14:                                               ; preds = %11
  store i32 3, ptr %2, align 4, !dbg !27
  br label %18, !dbg !27

15:                                               ; preds = %11
  br label %16

16:                                               ; preds = %15
  br label %17

17:                                               ; preds = %16
  store i32 4, ptr %2, align 4, !dbg !28
  br label %18, !dbg !28

18:                                               ; preds = %17, %14, %10, %6
  %19 = load i32, ptr %2, align 4, !dbg !29
  ret i32 %19, !dbg !29
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !30 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @classify(i32 noundef -5), !dbg !33
  %3 = call i32 @classify(i32 noundef 0), !dbg !34
  %4 = mul nsw i32 %3, 10, !dbg !35
  %5 = add nsw i32 %2, %4, !dbg !36
  %6 = call i32 @classify(i32 noundef 7), !dbg !37
  %7 = mul nsw i32 %6, 100, !dbg !38
  %8 = srem i32 %7, 256, !dbg !39
  %9 = add nsw i32 %5, %8, !dbg !40
  %10 = call i32 @classify(i32 noundef 99), !dbg !41
  %11 = add nsw i32 %9, %10, !dbg !42
  ret i32 %11, !dbg !43
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/control/if_else.c", directory: ".", checksumkind: CSK_MD5, checksum: "c390a143083f546e1f6629d01e67c8b8")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "classify", scope: !1, file: !1, line: 1, type: !10, scopeLine: 1, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "x", arg: 1, scope: !9, file: !1, line: 1, type: !12)
!15 = !DILocation(line: 1, column: 18, scope: !9)
!16 = !DILocation(line: 2, column: 7, scope: !17)
!17 = distinct !DILexicalBlock(scope: !9, file: !1, line: 2, column: 7)
!18 = !DILocation(line: 2, column: 9, scope: !17)
!19 = !DILocation(line: 2, column: 14, scope: !17)
!20 = !DILocation(line: 3, column: 12, scope: !21)
!21 = distinct !DILexicalBlock(scope: !17, file: !1, line: 3, column: 12)
!22 = !DILocation(line: 3, column: 14, scope: !21)
!23 = !DILocation(line: 3, column: 20, scope: !21)
!24 = !DILocation(line: 4, column: 12, scope: !25)
!25 = distinct !DILexicalBlock(scope: !21, file: !1, line: 4, column: 12)
!26 = !DILocation(line: 4, column: 14, scope: !25)
!27 = !DILocation(line: 4, column: 20, scope: !25)
!28 = !DILocation(line: 5, column: 3, scope: !9)
!29 = !DILocation(line: 6, column: 1, scope: !9)
!30 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 7, type: !31, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0)
!31 = !DISubroutineType(types: !32)
!32 = !{!12}
!33 = !DILocation(line: 8, column: 10, scope: !30)
!34 = !DILocation(line: 8, column: 25, scope: !30)
!35 = !DILocation(line: 8, column: 37, scope: !30)
!36 = !DILocation(line: 8, column: 23, scope: !30)
!37 = !DILocation(line: 8, column: 44, scope: !30)
!38 = !DILocation(line: 8, column: 56, scope: !30)
!39 = !DILocation(line: 8, column: 62, scope: !30)
!40 = !DILocation(line: 8, column: 42, scope: !30)
!41 = !DILocation(line: 8, column: 70, scope: !30)
!42 = !DILocation(line: 8, column: 68, scope: !30)
!43 = !DILocation(line: 8, column: 3, scope: !30)
