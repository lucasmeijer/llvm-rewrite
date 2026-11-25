; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [8 x i8] c"All ok\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @foo(i32 noundef %0) #0 !dbg !22 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !27
    #dbg_declare(ptr %2, !26, !DIExpression(), !28)
  %3 = load i32, ptr %2, align 4, !dbg !29, !tbaa !27
  %4 = and i32 %3, -2130706433, !dbg !31
  %5 = icmp ne i32 %4, -2147418114, !dbg !32
  br i1 %5, label %6, label %7, !dbg !33

6:                                                ; preds = %1
  call void @abort() #3, !dbg !34
  unreachable, !dbg !34

7:                                                ; preds = %1
  ret i32 0, !dbg !35
}

; Function Attrs: noreturn nounwind
declare void @abort() #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !36 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @foo(i32 noundef -2147418114), !dbg !38
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !39
  ret i32 0, !dbg !40
}

declare !dbg !41 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15}
!llvm.ident = !{!16}
!llvm.errno.tbaa = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-20-FoldBug.c", directory: ".", checksumkind: CSK_MD5, checksum: "b130a27c0c6f8952592d3fde72becd55")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 8)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!17 = !{!18, !19, i64 0}
!18 = !{!"__libc_errno", !19, i64 0}
!19 = !{!"int", !20, i64 0}
!20 = !{!"omnipotent char", !21, i64 0}
!21 = !{!"Simple C/C++ TBAA"}
!22 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 7, type: !23, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !25, keyInstructions: true)
!23 = !DISubroutineType(types: !24)
!24 = !{!9, !9}
!25 = !{!26}
!26 = !DILocalVariable(name: "x", arg: 1, scope: !22, file: !2, line: 7, type: !9)
!27 = !{!19, !19, i64 0}
!28 = !DILocation(line: 7, column: 10, scope: !22)
!29 = !DILocation(line: 9, column: 14, scope: !30)
!30 = distinct !DILexicalBlock(scope: !22, file: !2, line: 9, column: 7)
!31 = !DILocation(line: 9, column: 16, scope: !30)
!32 = !DILocation(line: 9, column: 30, scope: !30, atomGroup: 1, atomRank: 2)
!33 = !DILocation(line: 9, column: 30, scope: !30, atomGroup: 1, atomRank: 1)
!34 = !DILocation(line: 10, column: 5, scope: !30)
!35 = !DILocation(line: 12, column: 3, scope: !22, atomGroup: 2, atomRank: 1)
!36 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 14, type: !37, scopeLine: 14, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!37 = !DISubroutineType(types: !8)
!38 = !DILocation(line: 15, column: 3, scope: !36)
!39 = !DILocation(line: 16, column: 3, scope: !36)
!40 = !DILocation(line: 17, column: 3, scope: !36, atomGroup: 1, atomRank: 1)
!41 = !DISubprogram(name: "printf", scope: !42, file: !42, line: 370, type: !43, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!42 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!43 = !DISubroutineType(types: !44)
!44 = !{!9, !45, null}
!45 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !46)
!46 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !47, size: 64)
!47 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
