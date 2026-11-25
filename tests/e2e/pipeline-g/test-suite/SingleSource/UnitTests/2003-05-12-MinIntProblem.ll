; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [9 x i8] c"success\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @foo(i32 noundef %0) #0 !dbg !20 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !26
    #dbg_declare(ptr %2, !25, !DIExpression(), !27)
  %3 = load i32, ptr %2, align 4, !dbg !28, !tbaa !26
  %4 = add nsw i32 %3, 1, !dbg !30
  %5 = icmp slt i32 %4, 0, !dbg !31
  br i1 %5, label %6, label %8, !dbg !32

6:                                                ; preds = %1
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !33
  br label %8, !dbg !33

8:                                                ; preds = %6, %1
  ret void, !dbg !34
}

declare !dbg !35 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !42 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @foo(i32 noundef -2147483648), !dbg !45
  ret i32 0, !dbg !46
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-12-MinIntProblem.c", directory: ".", checksumkind: CSK_MD5, checksum: "ff5654b983868bb6c051c12a913240ac")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 9)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25}
!25 = !DILocalVariable(name: "X", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!26 = !{!17, !17, i64 0}
!27 = !DILocation(line: 3, column: 14, scope: !20)
!28 = !DILocation(line: 4, column: 7, scope: !29)
!29 = distinct !DILexicalBlock(scope: !20, file: !2, line: 4, column: 7)
!30 = !DILocation(line: 4, column: 8, scope: !29)
!31 = !DILocation(line: 4, column: 11, scope: !29, atomGroup: 1, atomRank: 2)
!32 = !DILocation(line: 4, column: 11, scope: !29, atomGroup: 1, atomRank: 1)
!33 = !DILocation(line: 5, column: 5, scope: !29)
!34 = !DILocation(line: 6, column: 1, scope: !20, atomGroup: 2, atomRank: 1)
!35 = !DISubprogram(name: "printf", scope: !36, file: !36, line: 370, type: !37, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!36 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!37 = !DISubroutineType(types: !38)
!38 = !{!23, !39, null}
!39 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !40)
!40 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !41, size: 64)
!41 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!42 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !43, scopeLine: 7, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!43 = !DISubroutineType(types: !44)
!44 = !{!23}
!45 = !DILocation(line: 8, column: 2, scope: !42)
!46 = !DILocation(line: 9, column: 2, scope: !42, atomGroup: 1, atomRank: 1)
