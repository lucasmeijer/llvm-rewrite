; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [8 x i8] c"All ok\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @foo(i32 noundef %0) #0 !dbg !18 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !22, !DIExpression(), !23)
  %3 = load i32, ptr %2, align 4, !dbg !24
  %4 = and i32 %3, -2130706433, !dbg !26
  %5 = icmp ne i32 %4, -2147418114, !dbg !27
  br i1 %5, label %6, label %7, !dbg !27

6:                                                ; preds = %1
  call void @abort() #3, !dbg !28
  unreachable, !dbg !28

7:                                                ; preds = %1
  ret i32 0, !dbg !29
}

; Function Attrs: noreturn nounwind
declare void @abort() #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !30 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @foo(i32 noundef -2147418114), !dbg !32
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !33
  ret i32 0, !dbg !34
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15, !16}
!llvm.ident = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c", directory: ".", checksumkind: CSK_MD5, checksum: "b130a27c0c6f8952592d3fde72becd55")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 8)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{i32 7, !"frame-pointer", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 7, type: !19, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!19 = !DISubroutineType(types: !20)
!20 = !{!9, !9}
!21 = !{}
!22 = !DILocalVariable(name: "x", arg: 1, scope: !18, file: !2, line: 7, type: !9)
!23 = !DILocation(line: 7, column: 10, scope: !18)
!24 = !DILocation(line: 9, column: 14, scope: !25)
!25 = distinct !DILexicalBlock(scope: !18, file: !2, line: 9, column: 7)
!26 = !DILocation(line: 9, column: 16, scope: !25)
!27 = !DILocation(line: 9, column: 30, scope: !25)
!28 = !DILocation(line: 10, column: 5, scope: !25)
!29 = !DILocation(line: 12, column: 3, scope: !18)
!30 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 14, type: !31, scopeLine: 14, spFlags: DISPFlagDefinition, unit: !7)
!31 = !DISubroutineType(types: !8)
!32 = !DILocation(line: 15, column: 3, scope: !30)
!33 = !DILocation(line: 16, column: 3, scope: !30)
!34 = !DILocation(line: 17, column: 3, scope: !30)
