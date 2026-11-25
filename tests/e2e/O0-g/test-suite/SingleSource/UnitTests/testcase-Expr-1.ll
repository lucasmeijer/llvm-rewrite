; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Expr-1.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Expr-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Expr-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@arr = dso_local global [3 x i32] [i32 0, i32 1, i32 2], align 4, !dbg !0
@.str = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !24 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load i32, ptr getelementptr inbounds nuw (i8, ptr @arr, i64 4), align 4, !dbg !27
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2), !dbg !28
  %4 = load i32, ptr getelementptr inbounds nuw (i8, ptr @arr, i64 4), align 4, !dbg !29
  %5 = icmp ne i32 %4, -5, !dbg !31
  br i1 %5, label %6, label %7, !dbg !31

6:                                                ; preds = %0
  store i32 2, ptr %1, align 4, !dbg !32
  br label %12, !dbg !32

7:                                                ; preds = %0
  %8 = load i32, ptr getelementptr inbounds nuw (i8, ptr @arr, i64 8), align 4, !dbg !33
  %9 = icmp ne i32 %8, 2, !dbg !35
  br i1 %9, label %10, label %11, !dbg !35

10:                                               ; preds = %7
  store i32 3, ptr %1, align 4, !dbg !36
  br label %12, !dbg !36

11:                                               ; preds = %7
  store i32 0, ptr %1, align 4, !dbg !37
  br label %12, !dbg !37

12:                                               ; preds = %11, %10, %6
  %13 = load i32, ptr %1, align 4, !dbg !38
  ret i32 %13, !dbg !38
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "arr", scope: !2, file: !3, line: 11, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Expr-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "4f50c5deb1d6b2a1a94ee50084e24d2f")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 14, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 24, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 3)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 96, elements: !9)
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !13, line: 26, baseType: !14)
!13 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !15, line: 41, baseType: !16)
!15 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 13, type: !25, scopeLine: 13, spFlags: DISPFlagDefinition, unit: !2)
!25 = !DISubroutineType(types: !26)
!26 = !{!16}
!27 = !DILocation(line: 14, column: 22, scope: !24)
!28 = !DILocation(line: 14, column: 3, scope: !24)
!29 = !DILocation(line: 17, column: 7, scope: !30)
!30 = distinct !DILexicalBlock(scope: !24, file: !3, line: 17, column: 7)
!31 = !DILocation(line: 17, column: 14, scope: !30)
!32 = !DILocation(line: 18, column: 5, scope: !30)
!33 = !DILocation(line: 19, column: 7, scope: !34)
!34 = distinct !DILexicalBlock(scope: !24, file: !3, line: 19, column: 7)
!35 = !DILocation(line: 19, column: 14, scope: !34)
!36 = !DILocation(line: 20, column: 5, scope: !34)
!37 = !DILocation(line: 21, column: 3, scope: !24)
!38 = !DILocation(line: 22, column: 1, scope: !24)
