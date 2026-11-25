; @source: tests/e2e/src/control/if_else.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/if_else.c'
source_filename = "tests/e2e/src/control/if_else.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @classify(i32 noundef %0) #0 !dbg !13 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !19
    #dbg_declare(ptr %3, !18, !DIExpression(), !20)
  %4 = load i32, ptr %3, align 4, !dbg !21, !tbaa !19
  %5 = icmp slt i32 %4, 0, !dbg !23
  br i1 %5, label %6, label %7, !dbg !24

6:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !25
  br label %18, !dbg !25

7:                                                ; preds = %1
  %8 = load i32, ptr %3, align 4, !dbg !26, !tbaa !19
  %9 = icmp eq i32 %8, 0, !dbg !28
  br i1 %9, label %10, label %11, !dbg !29

10:                                               ; preds = %7
  store i32 2, ptr %2, align 4, !dbg !30
  br label %18, !dbg !30

11:                                               ; preds = %7
  %12 = load i32, ptr %3, align 4, !dbg !31, !tbaa !19
  %13 = icmp slt i32 %12, 10, !dbg !33
  br i1 %13, label %14, label %15, !dbg !34

14:                                               ; preds = %11
  store i32 3, ptr %2, align 4, !dbg !35
  br label %18, !dbg !35

15:                                               ; preds = %11
  br label %16

16:                                               ; preds = %15
  br label %17

17:                                               ; preds = %16
  store i32 4, ptr %2, align 4, !dbg !36
  br label %18, !dbg !36

18:                                               ; preds = %17, %14, %10, %6
  %19 = load i32, ptr %2, align 4, !dbg !37
  ret i32 %19, !dbg !38
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !39 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @classify(i32 noundef -5), !dbg !42
  %3 = call i32 @classify(i32 noundef 0), !dbg !43
  %4 = mul nsw i32 %3, 10, !dbg !44
  %5 = add nsw i32 %2, %4, !dbg !45
  %6 = call i32 @classify(i32 noundef 7), !dbg !46
  %7 = mul nsw i32 %6, 100, !dbg !47
  %8 = srem i32 %7, 256, !dbg !48
  %9 = add nsw i32 %5, %8, !dbg !49
  %10 = call i32 @classify(i32 noundef 99), !dbg !50
  %11 = add nsw i32 %9, %10, !dbg !51
  ret i32 %11, !dbg !52
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/control/if_else.c", directory: ".", checksumkind: CSK_MD5, checksum: "c390a143083f546e1f6629d01e67c8b8")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "classify", scope: !1, file: !1, line: 1, type: !14, scopeLine: 1, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18}
!18 = !DILocalVariable(name: "x", arg: 1, scope: !13, file: !1, line: 1, type: !16)
!19 = !{!10, !10, i64 0}
!20 = !DILocation(line: 1, column: 18, scope: !13)
!21 = !DILocation(line: 2, column: 7, scope: !22)
!22 = distinct !DILexicalBlock(scope: !13, file: !1, line: 2, column: 7)
!23 = !DILocation(line: 2, column: 9, scope: !22, atomGroup: 1, atomRank: 2)
!24 = !DILocation(line: 2, column: 9, scope: !22, atomGroup: 1, atomRank: 1)
!25 = !DILocation(line: 2, column: 14, scope: !22, atomGroup: 2, atomRank: 1)
!26 = !DILocation(line: 3, column: 12, scope: !27)
!27 = distinct !DILexicalBlock(scope: !22, file: !1, line: 3, column: 12)
!28 = !DILocation(line: 3, column: 14, scope: !27, atomGroup: 3, atomRank: 2)
!29 = !DILocation(line: 3, column: 14, scope: !27, atomGroup: 3, atomRank: 1)
!30 = !DILocation(line: 3, column: 20, scope: !27, atomGroup: 4, atomRank: 1)
!31 = !DILocation(line: 4, column: 12, scope: !32)
!32 = distinct !DILexicalBlock(scope: !27, file: !1, line: 4, column: 12)
!33 = !DILocation(line: 4, column: 14, scope: !32, atomGroup: 5, atomRank: 2)
!34 = !DILocation(line: 4, column: 14, scope: !32, atomGroup: 5, atomRank: 1)
!35 = !DILocation(line: 4, column: 20, scope: !32, atomGroup: 6, atomRank: 1)
!36 = !DILocation(line: 5, column: 3, scope: !13, atomGroup: 7, atomRank: 1)
!37 = !DILocation(line: 6, column: 1, scope: !13, atomGroup: 8, atomRank: 2)
!38 = !DILocation(line: 6, column: 1, scope: !13, atomGroup: 8, atomRank: 1)
!39 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 7, type: !40, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, keyInstructions: true)
!40 = !DISubroutineType(types: !41)
!41 = !{!16}
!42 = !DILocation(line: 8, column: 10, scope: !39)
!43 = !DILocation(line: 8, column: 25, scope: !39)
!44 = !DILocation(line: 8, column: 37, scope: !39)
!45 = !DILocation(line: 8, column: 23, scope: !39)
!46 = !DILocation(line: 8, column: 44, scope: !39)
!47 = !DILocation(line: 8, column: 56, scope: !39)
!48 = !DILocation(line: 8, column: 62, scope: !39)
!49 = !DILocation(line: 8, column: 42, scope: !39)
!50 = !DILocation(line: 8, column: 70, scope: !39)
!51 = !DILocation(line: 8, column: 68, scope: !39, atomGroup: 1, atomRank: 2)
!52 = !DILocation(line: 8, column: 3, scope: !39, atomGroup: 1, atomRank: 1)
