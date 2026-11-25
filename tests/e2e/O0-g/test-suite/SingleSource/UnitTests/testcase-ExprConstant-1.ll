; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca [66 x i32], align 16
  %3 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !29)
    #dbg_declare(ptr %3, !30, !DIExpression(), !32)
  %4 = getelementptr inbounds [66 x i32], ptr %2, i64 0, i64 2, !dbg !33
  store i32 5, ptr %4, align 8, !dbg !34
  %5 = getelementptr inbounds [66 x i32], ptr %2, i64 0, i64 5, !dbg !35
  store ptr %5, ptr %3, align 8, !dbg !36
  %6 = getelementptr inbounds [66 x i32], ptr %2, i64 0, i64 2, !dbg !37
  %7 = load i32, ptr %6, align 8, !dbg !37
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7), !dbg !38
  ret i32 1, !dbg !39
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 15, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "663daa95d26fed479059e5e1048718e1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 3)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !17, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "x", scope: !16, file: !2, line: 10, type: !22)
!22 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 2112, elements: !27)
!23 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !24, line: 26, baseType: !25)
!24 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!25 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !26, line: 41, baseType: !19)
!26 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!27 = !{!28}
!28 = !DISubrange(count: 66)
!29 = !DILocation(line: 10, column: 11, scope: !16)
!30 = !DILocalVariable(name: "p", scope: !16, file: !2, line: 11, type: !31)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!32 = !DILocation(line: 11, column: 12, scope: !16)
!33 = !DILocation(line: 13, column: 3, scope: !16)
!34 = !DILocation(line: 13, column: 8, scope: !16)
!35 = !DILocation(line: 14, column: 8, scope: !16)
!36 = !DILocation(line: 14, column: 5, scope: !16)
!37 = !DILocation(line: 15, column: 22, scope: !16)
!38 = !DILocation(line: 15, column: 3, scope: !16)
!39 = !DILocation(line: 17, column: 5, scope: !40)
!40 = distinct !DILexicalBlock(scope: !41, file: !2, line: 16, column: 28)
!41 = distinct !DILexicalBlock(scope: !16, file: !2, line: 16, column: 7)
