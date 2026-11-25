; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !18 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !23, !DIExpression(), !24)
  store i32 0, ptr %2, align 4, !dbg !25
  br label %3, !dbg !27

3:                                                ; preds = %12, %0
  %4 = load i32, ptr %2, align 4, !dbg !28
  %5 = icmp ne i32 %4, 258, !dbg !30
  br i1 %5, label %6, label %15, !dbg !31

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !32
  %8 = trunc i32 %7 to i8, !dbg !34
  %9 = sext i8 %8 to i32, !dbg !35
  %10 = sdiv i32 %9, 2, !dbg !36
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !37
  br label %12, !dbg !38

12:                                               ; preds = %6
  %13 = load i32, ptr %2, align 4, !dbg !39
  %14 = add nsw i32 %13, 1, !dbg !39
  store i32 %14, ptr %2, align 4, !dbg !39
  br label %3, !dbg !40, !llvm.loop !41

15:                                               ; preds = %3
  ret i32 0, !dbg !44
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15, !16}
!llvm.ident = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c", directory: ".", checksumkind: CSK_MD5, checksum: "d47e0758cd971db721799ea05dbd6432")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{i32 7, !"frame-pointer", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !19, scopeLine: 3, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!19 = !DISubroutineType(types: !20)
!20 = !{!21}
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !{}
!23 = !DILocalVariable(name: "i", scope: !18, file: !2, line: 4, type: !21)
!24 = !DILocation(line: 4, column: 7, scope: !18)
!25 = !DILocation(line: 5, column: 10, scope: !26)
!26 = distinct !DILexicalBlock(scope: !18, file: !2, line: 5, column: 3)
!27 = !DILocation(line: 5, column: 8, scope: !26)
!28 = !DILocation(line: 5, column: 15, scope: !29)
!29 = distinct !DILexicalBlock(scope: !26, file: !2, line: 5, column: 3)
!30 = !DILocation(line: 5, column: 17, scope: !29)
!31 = !DILocation(line: 5, column: 3, scope: !26)
!32 = !DILocation(line: 6, column: 34, scope: !33)
!33 = distinct !DILexicalBlock(scope: !29, file: !2, line: 5, column: 30)
!34 = !DILocation(line: 6, column: 21, scope: !33)
!35 = !DILocation(line: 6, column: 20, scope: !33)
!36 = !DILocation(line: 6, column: 37, scope: !33)
!37 = !DILocation(line: 6, column: 5, scope: !33)
!38 = !DILocation(line: 7, column: 3, scope: !33)
!39 = !DILocation(line: 5, column: 25, scope: !29)
!40 = !DILocation(line: 5, column: 3, scope: !29)
!41 = distinct !{!41, !31, !42, !43}
!42 = !DILocation(line: 7, column: 3, scope: !26)
!43 = !{!"llvm.loop.mustprogress"}
!44 = !DILocation(line: 8, column: 3, scope: !18)
