; @source: tests/e2e/src/arith/add_sub.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/add_sub.c'
source_filename = "tests/e2e/src/arith/add_sub.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !9 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !14, !DIExpression(), !15)
  store i32 100, ptr %2, align 4, !dbg !15
    #dbg_declare(ptr %3, !16, !DIExpression(), !17)
  store i32 58, ptr %3, align 4, !dbg !17
    #dbg_declare(ptr %4, !18, !DIExpression(), !19)
  store i32 -7, ptr %4, align 4, !dbg !19
    #dbg_declare(ptr %5, !20, !DIExpression(), !21)
  %6 = load i32, ptr %2, align 4, !dbg !22
  %7 = load i32, ptr %3, align 4, !dbg !23
  %8 = sub nsw i32 %6, %7, !dbg !24
  %9 = load i32, ptr %4, align 4, !dbg !25
  %10 = add nsw i32 %8, %9, !dbg !26
  store i32 %10, ptr %5, align 4, !dbg !21
  %11 = load i32, ptr %5, align 4, !dbg !27
  %12 = load i32, ptr %2, align 4, !dbg !28
  %13 = load i32, ptr %3, align 4, !dbg !29
  %14 = add nsw i32 %12, %13, !dbg !30
  %15 = sdiv i32 %14, 2, !dbg !31
  %16 = add nsw i32 %11, %15, !dbg !32
  store i32 %16, ptr %5, align 4, !dbg !33
  %17 = load i32, ptr %5, align 4, !dbg !34
  %18 = sub nsw i32 %17, 100, !dbg !35
  ret i32 %18, !dbg !36
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/arith/add_sub.c", directory: ".", checksumkind: CSK_MD5, checksum: "56031f9fdcad9a3db5bcbbd14ce942f4")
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
!14 = !DILocalVariable(name: "a", scope: !9, file: !1, line: 2, type: !12)
!15 = !DILocation(line: 2, column: 7, scope: !9)
!16 = !DILocalVariable(name: "b", scope: !9, file: !1, line: 2, type: !12)
!17 = !DILocation(line: 2, column: 16, scope: !9)
!18 = !DILocalVariable(name: "c", scope: !9, file: !1, line: 2, type: !12)
!19 = !DILocation(line: 2, column: 24, scope: !9)
!20 = !DILocalVariable(name: "r", scope: !9, file: !1, line: 3, type: !12)
!21 = !DILocation(line: 3, column: 7, scope: !9)
!22 = !DILocation(line: 3, column: 11, scope: !9)
!23 = !DILocation(line: 3, column: 15, scope: !9)
!24 = !DILocation(line: 3, column: 13, scope: !9)
!25 = !DILocation(line: 3, column: 19, scope: !9)
!26 = !DILocation(line: 3, column: 17, scope: !9)
!27 = !DILocation(line: 4, column: 7, scope: !9)
!28 = !DILocation(line: 4, column: 12, scope: !9)
!29 = !DILocation(line: 4, column: 16, scope: !9)
!30 = !DILocation(line: 4, column: 14, scope: !9)
!31 = !DILocation(line: 4, column: 19, scope: !9)
!32 = !DILocation(line: 4, column: 9, scope: !9)
!33 = !DILocation(line: 4, column: 5, scope: !9)
!34 = !DILocation(line: 5, column: 10, scope: !9)
!35 = !DILocation(line: 5, column: 12, scope: !9)
!36 = !DILocation(line: 5, column: 3, scope: !9)
