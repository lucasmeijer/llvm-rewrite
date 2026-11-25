; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !9 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !17, !DIExpression(), !18)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !19, !DIExpression(), !20)
    #dbg_declare(ptr %6, !21, !DIExpression(), !22)
  store i32 40, ptr %6, align 4, !dbg !22
    #dbg_declare(ptr %7, !23, !DIExpression(), !24)
  store i32 8, ptr %7, align 4, !dbg !24
    #dbg_declare(ptr %8, !25, !DIExpression(), !26)
  store i32 32, ptr %8, align 4, !dbg !26
  %9 = load i32, ptr %6, align 4, !dbg !27
  %10 = icmp ne i32 %9, 40, !dbg !29
  br i1 %10, label %11, label %12, !dbg !29

11:                                               ; preds = %2
  call void @abort() #2, !dbg !30
  unreachable, !dbg !30

12:                                               ; preds = %2
  %13 = load i32, ptr %7, align 4, !dbg !31
  %14 = icmp ne i32 %13, 8, !dbg !33
  br i1 %14, label %15, label %16, !dbg !33

15:                                               ; preds = %12
  call void @abort() #2, !dbg !34
  unreachable, !dbg !34

16:                                               ; preds = %12
  %17 = load i32, ptr %8, align 4, !dbg !35
  %18 = icmp ne i32 %17, 32, !dbg !37
  br i1 %18, label %19, label %20, !dbg !37

19:                                               ; preds = %16
  call void @abort() #2, !dbg !38
  unreachable, !dbg !38

20:                                               ; preds = %16
  ret i32 0, !dbg !39
}

; Function Attrs: noreturn nounwind
declare void @abort() #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { noreturn nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "53f77652ed94b3a02a5da47de753737b")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 22, type: !10, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !16)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !12, !13}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !15, size: 64)
!15 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!16 = !{}
!17 = !DILocalVariable(name: "argc", arg: 1, scope: !9, file: !1, line: 22, type: !12)
!18 = !DILocation(line: 22, column: 14, scope: !9)
!19 = !DILocalVariable(name: "argv", arg: 2, scope: !9, file: !1, line: 22, type: !13)
!20 = !DILocation(line: 22, column: 26, scope: !9)
!21 = !DILocalVariable(name: "sizeof_packoddity", scope: !9, file: !1, line: 25, type: !12)
!22 = !DILocation(line: 25, column: 6, scope: !9)
!23 = !DILocalVariable(name: "offsetof_foo", scope: !9, file: !1, line: 26, type: !12)
!24 = !DILocation(line: 26, column: 6, scope: !9)
!25 = !DILocalVariable(name: "offsetof_pv2", scope: !9, file: !1, line: 27, type: !12)
!26 = !DILocation(line: 27, column: 6, scope: !9)
!27 = !DILocation(line: 28, column: 13, scope: !28)
!28 = distinct !DILexicalBlock(scope: !9, file: !1, line: 28, column: 13)
!29 = !DILocation(line: 28, column: 31, scope: !28)
!30 = !DILocation(line: 29, column: 10, scope: !28)
!31 = !DILocation(line: 30, column: 13, scope: !32)
!32 = distinct !DILexicalBlock(scope: !9, file: !1, line: 30, column: 13)
!33 = !DILocation(line: 30, column: 26, scope: !32)
!34 = !DILocation(line: 31, column: 11, scope: !32)
!35 = !DILocation(line: 32, column: 13, scope: !36)
!36 = distinct !DILexicalBlock(scope: !9, file: !1, line: 32, column: 13)
!37 = !DILocation(line: 32, column: 26, scope: !36)
!38 = !DILocation(line: 33, column: 11, scope: !36)
!39 = !DILocation(line: 34, column: 2, scope: !9)
