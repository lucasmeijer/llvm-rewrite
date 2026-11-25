; @source: tests/e2e/src/calls/simple_call.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/simple_call.c'
source_filename = "tests/e2e/src/calls/simple_call.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @twice(i32 noundef %0) #0 !dbg !13 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !19
    #dbg_declare(ptr %2, !18, !DIExpression(), !20)
  %3 = load i32, ptr %2, align 4, !dbg !21, !tbaa !19
  %4 = load i32, ptr %2, align 4, !dbg !22, !tbaa !19
  %5 = call i32 @add(i32 noundef %3, i32 noundef %4), !dbg !23
  ret i32 %5, !dbg !24
}

; Function Attrs: nounwind uwtable
define internal i32 @add(i32 noundef %0, i32 noundef %1) #0 !dbg !25 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !19
    #dbg_declare(ptr %3, !29, !DIExpression(), !31)
  store i32 %1, ptr %4, align 4, !tbaa !19
    #dbg_declare(ptr %4, !30, !DIExpression(), !32)
  %5 = load i32, ptr %3, align 4, !dbg !33, !tbaa !19
  %6 = load i32, ptr %4, align 4, !dbg !34, !tbaa !19
  %7 = add nsw i32 %5, %6, !dbg !35
  ret i32 %7, !dbg !36
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !37 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @add(i32 noundef 10, i32 noundef 11), !dbg !40
  %3 = call i32 @twice(i32 noundef %2), !dbg !41
  ret i32 %3, !dbg !42
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/calls/simple_call.c", directory: ".", checksumkind: CSK_MD5, checksum: "8f04a4a8bb4fd32e163bc34113cc9b67")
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
!13 = distinct !DISubprogram(name: "twice", scope: !1, file: !1, line: 2, type: !14, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18}
!18 = !DILocalVariable(name: "x", arg: 1, scope: !13, file: !1, line: 2, type: !16)
!19 = !{!10, !10, i64 0}
!20 = !DILocation(line: 2, column: 15, scope: !13)
!21 = !DILocation(line: 2, column: 31, scope: !13)
!22 = !DILocation(line: 2, column: 34, scope: !13)
!23 = !DILocation(line: 2, column: 27, scope: !13, atomGroup: 1, atomRank: 2)
!24 = !DILocation(line: 2, column: 20, scope: !13, atomGroup: 1, atomRank: 1)
!25 = distinct !DISubprogram(name: "add", scope: !1, file: !1, line: 1, type: !26, scopeLine: 1, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !28, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!16, !16, !16}
!28 = !{!29, !30}
!29 = !DILocalVariable(name: "a", arg: 1, scope: !25, file: !1, line: 1, type: !16)
!30 = !DILocalVariable(name: "b", arg: 2, scope: !25, file: !1, line: 1, type: !16)
!31 = !DILocation(line: 1, column: 20, scope: !25)
!32 = !DILocation(line: 1, column: 27, scope: !25)
!33 = !DILocation(line: 1, column: 39, scope: !25)
!34 = !DILocation(line: 1, column: 43, scope: !25)
!35 = !DILocation(line: 1, column: 41, scope: !25, atomGroup: 1, atomRank: 2)
!36 = !DILocation(line: 1, column: 32, scope: !25, atomGroup: 1, atomRank: 1)
!37 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 3, type: !38, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, keyInstructions: true)
!38 = !DISubroutineType(types: !39)
!39 = !{!16}
!40 = !DILocation(line: 3, column: 31, scope: !37)
!41 = !DILocation(line: 3, column: 25, scope: !37, atomGroup: 1, atomRank: 2)
!42 = !DILocation(line: 3, column: 18, scope: !37, atomGroup: 1, atomRank: 1)
