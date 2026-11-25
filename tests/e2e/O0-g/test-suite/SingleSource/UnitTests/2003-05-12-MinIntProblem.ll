; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [9 x i8] c"success\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @foo(i32 noundef %0) #0 !dbg !16 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !22)
  %3 = load i32, ptr %2, align 4, !dbg !23
  %4 = add nsw i32 %3, 1, !dbg !25
  %5 = icmp slt i32 %4, 0, !dbg !26
  br i1 %5, label %6, label %8, !dbg !26

6:                                                ; preds = %1
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !27
  br label %8, !dbg !27

8:                                                ; preds = %6, %1
  ret void, !dbg !28
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !29 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @foo(i32 noundef -2147483648), !dbg !32
  ret i32 0, !dbg !33
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c", directory: ".", checksumkind: CSK_MD5, checksum: "ff5654b983868bb6c051c12a913240ac")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 9)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "X", arg: 1, scope: !16, file: !2, line: 3, type: !19)
!22 = !DILocation(line: 3, column: 14, scope: !16)
!23 = !DILocation(line: 4, column: 7, scope: !24)
!24 = distinct !DILexicalBlock(scope: !16, file: !2, line: 4, column: 7)
!25 = !DILocation(line: 4, column: 8, scope: !24)
!26 = !DILocation(line: 4, column: 11, scope: !24)
!27 = !DILocation(line: 5, column: 5, scope: !24)
!28 = !DILocation(line: 6, column: 1, scope: !16)
!29 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !30, scopeLine: 7, spFlags: DISPFlagDefinition, unit: !7)
!30 = !DISubroutineType(types: !31)
!31 = !{!19}
!32 = !DILocation(line: 8, column: 2, scope: !29)
!33 = !DILocation(line: 9, column: 2, scope: !29)
