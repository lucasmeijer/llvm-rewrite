; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Expr-1.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Expr-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-Expr-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@arr = dso_local global [3 x i32] [i32 0, i32 1, i32 2], align 4, !dbg !0
@.str = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !28 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load i32, ptr getelementptr inbounds nuw (i8, ptr @arr, i64 4), align 4, !dbg !31, !tbaa !32
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2), !dbg !33
  %4 = load i32, ptr getelementptr inbounds nuw (i8, ptr @arr, i64 4), align 4, !dbg !34, !tbaa !32
  %5 = icmp ne i32 %4, -5, !dbg !36
  br i1 %5, label %6, label %7, !dbg !37

6:                                                ; preds = %0
  store i32 2, ptr %1, align 4, !dbg !38
  br label %12, !dbg !38

7:                                                ; preds = %0
  %8 = load i32, ptr getelementptr inbounds nuw (i8, ptr @arr, i64 8), align 4, !dbg !39, !tbaa !32
  %9 = icmp ne i32 %8, 2, !dbg !41
  br i1 %9, label %10, label %11, !dbg !42

10:                                               ; preds = %7
  store i32 3, ptr %1, align 4, !dbg !43
  br label %12, !dbg !43

11:                                               ; preds = %7
  store i32 0, ptr %1, align 4, !dbg !44
  br label %12, !dbg !44

12:                                               ; preds = %11, %10, %6
  %13 = load i32, ptr %1, align 4, !dbg !45
  ret i32 %13, !dbg !46
}

declare !dbg !47 i32 @printf(ptr noundef, ...) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21}
!llvm.ident = !{!22}
!llvm.errno.tbaa = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "arr", scope: !2, file: !3, line: 11, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = !{!24, !25, i64 0}
!24 = !{!"__libc_errno", !25, i64 0}
!25 = !{!"int", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C/C++ TBAA"}
!28 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 13, type: !29, scopeLine: 13, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!29 = !DISubroutineType(types: !30)
!30 = !{!16}
!31 = !DILocation(line: 14, column: 22, scope: !28)
!32 = !{!25, !25, i64 0}
!33 = !DILocation(line: 14, column: 3, scope: !28)
!34 = !DILocation(line: 17, column: 7, scope: !35)
!35 = distinct !DILexicalBlock(scope: !28, file: !3, line: 17, column: 7)
!36 = !DILocation(line: 17, column: 14, scope: !35, atomGroup: 1, atomRank: 2)
!37 = !DILocation(line: 17, column: 14, scope: !35, atomGroup: 1, atomRank: 1)
!38 = !DILocation(line: 18, column: 5, scope: !35, atomGroup: 2, atomRank: 1)
!39 = !DILocation(line: 19, column: 7, scope: !40)
!40 = distinct !DILexicalBlock(scope: !28, file: !3, line: 19, column: 7)
!41 = !DILocation(line: 19, column: 14, scope: !40, atomGroup: 3, atomRank: 2)
!42 = !DILocation(line: 19, column: 14, scope: !40, atomGroup: 3, atomRank: 1)
!43 = !DILocation(line: 20, column: 5, scope: !40, atomGroup: 4, atomRank: 1)
!44 = !DILocation(line: 21, column: 3, scope: !28, atomGroup: 5, atomRank: 1)
!45 = !DILocation(line: 22, column: 1, scope: !28, atomGroup: 6, atomRank: 2)
!46 = !DILocation(line: 22, column: 1, scope: !28, atomGroup: 6, atomRank: 1)
!47 = !DISubprogram(name: "printf", scope: !48, file: !48, line: 370, type: !49, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!48 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!49 = !DISubroutineType(types: !50)
!50 = !{!16, !51, null}
!51 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !52)
!52 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !53, size: 64)
!53 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
