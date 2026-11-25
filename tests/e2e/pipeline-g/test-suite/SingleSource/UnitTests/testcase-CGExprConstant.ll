; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-CGExprConstant.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-CGExprConstant.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-CGExprConstant.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S1 = type { i32, i32 }
%struct.S2 = type { %struct.S1, ptr, [2 x i32] }

@gs1 = dso_local global %struct.S1 { i32 1, i32 2 }, align 4, !dbg !0
@.compoundliteral = internal global %struct.S2 { %struct.S1 { i32 1, i32 2 }, ptr @gs1, [2 x i32] [i32 1, i32 2] }, align 8
@s = dso_local global ptr @.compoundliteral, align 8, !dbg !5
@.str = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !26

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !43 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load ptr, ptr @s, align 8, !dbg !46, !tbaa !48
  %3 = getelementptr inbounds nuw %struct.S2, ptr %2, i32 0, i32 0, !dbg !51
  %4 = getelementptr inbounds nuw %struct.S1, ptr %3, i32 0, i32 1, !dbg !52
  %5 = load i32, ptr %4, align 4, !dbg !52, !tbaa !53
  %6 = icmp ne i32 %5, 2, !dbg !57
  br i1 %6, label %7, label %8, !dbg !58

7:                                                ; preds = %0
  store i32 2, ptr %1, align 4, !dbg !59
  br label %21, !dbg !59

8:                                                ; preds = %0
  %9 = load ptr, ptr @s, align 8, !dbg !60, !tbaa !48
  %10 = getelementptr inbounds nuw %struct.S2, ptr %9, i32 0, i32 2, !dbg !62
  %11 = getelementptr inbounds [2 x i32], ptr %10, i64 0, i64 1, !dbg !60
  %12 = load i32, ptr %11, align 4, !dbg !60, !tbaa !63
  %13 = icmp ne i32 %12, 2, !dbg !64
  br i1 %13, label %14, label %15, !dbg !65

14:                                               ; preds = %8
  store i32 6, ptr %1, align 4, !dbg !66
  br label %21, !dbg !66

15:                                               ; preds = %8
  %16 = load ptr, ptr @s, align 8, !dbg !67, !tbaa !48
  %17 = getelementptr inbounds nuw %struct.S2, ptr %16, i32 0, i32 2, !dbg !68
  %18 = getelementptr inbounds [2 x i32], ptr %17, i64 0, i64 1, !dbg !67
  %19 = load i32, ptr %18, align 4, !dbg !67, !tbaa !63
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %19), !dbg !69
  store i32 0, ptr %1, align 4, !dbg !70
  br label %21, !dbg !70

21:                                               ; preds = %15, %14, %7
  %22 = load i32, ptr %1, align 4, !dbg !71
  ret i32 %22, !dbg !72
}

declare !dbg !73 i32 @printf(ptr noundef, ...) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!32, !33, !34, !35, !36}
!llvm.ident = !{!37}
!llvm.errno.tbaa = !{!38}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "gs1", scope: !2, file: !3, line: 21, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-CGExprConstant.c", directory: ".", checksumkind: CSK_MD5, checksum: "c472d84657ea7642487e3f7ccc254499")
!4 = !{!0, !5, !26}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "s", scope: !2, file: !3, line: 22, type: !7, isLocal: false, isDefinition: true)
!7 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!8 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "S2", file: !3, line: 16, size: 192, elements: !9)
!9 = !{!10, !20, !22}
!10 = !DIDerivedType(tag: DW_TAG_member, name: "s1", scope: !8, file: !3, line: 17, baseType: !11, size: 64)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "S1", file: !3, line: 12, size: 64, elements: !12)
!12 = !{!13, !19}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !11, file: !3, line: 13, baseType: !14, size: 32)
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !15, line: 26, baseType: !16)
!15 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !17, line: 41, baseType: !18)
!17 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!18 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !11, file: !3, line: 14, baseType: !14, size: 32, offset: 32)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "ps1", scope: !8, file: !3, line: 18, baseType: !21, size: 64, offset: 64)
!21 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !11, size: 64)
!22 = !DIDerivedType(tag: DW_TAG_member, name: "arr", scope: !8, file: !3, line: 19, baseType: !23, size: 64, offset: 128)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 64, elements: !24)
!24 = !{!25}
!25 = !DISubrange(count: 2)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !3, line: 37, type: !28, isLocal: true, isDefinition: true)
!28 = !DICompositeType(tag: DW_TAG_array_type, baseType: !29, size: 24, elements: !30)
!29 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!30 = !{!31}
!31 = !DISubrange(count: 3)
!32 = !{i32 7, !"Dwarf Version", i32 5}
!33 = !{i32 2, !"Debug Info Version", i32 3}
!34 = !{i32 8, !"PIC Level", i32 2}
!35 = !{i32 7, !"PIE Level", i32 2}
!36 = !{i32 7, !"uwtable", i32 2}
!37 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!38 = !{!39, !40, i64 0}
!39 = !{!"__libc_errno", !40, i64 0}
!40 = !{!"int", !41, i64 0}
!41 = !{!"omnipotent char", !42, i64 0}
!42 = !{!"Simple C/C++ TBAA"}
!43 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 24, type: !44, scopeLine: 24, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!44 = !DISubroutineType(types: !45)
!45 = !{!18}
!46 = !DILocation(line: 27, column: 7, scope: !47)
!47 = distinct !DILexicalBlock(scope: !43, file: !3, line: 27, column: 7)
!48 = !{!49, !49, i64 0}
!49 = !{!"p1 _ZTS2S2", !50, i64 0}
!50 = !{!"any pointer", !41, i64 0}
!51 = !DILocation(line: 27, column: 10, scope: !47)
!52 = !DILocation(line: 27, column: 13, scope: !47)
!53 = !{!54, !40, i64 4}
!54 = !{!"S2", !55, i64 0, !56, i64 8, !41, i64 16}
!55 = !{!"S1", !40, i64 0, !40, i64 4}
!56 = !{!"p1 _ZTS2S1", !50, i64 0}
!57 = !DILocation(line: 27, column: 15, scope: !47, atomGroup: 1, atomRank: 2)
!58 = !DILocation(line: 27, column: 15, scope: !47, atomGroup: 1, atomRank: 1)
!59 = !DILocation(line: 28, column: 5, scope: !47, atomGroup: 2, atomRank: 1)
!60 = !DILocation(line: 35, column: 7, scope: !61)
!61 = distinct !DILexicalBlock(scope: !43, file: !3, line: 35, column: 7)
!62 = !DILocation(line: 35, column: 10, scope: !61)
!63 = !{!40, !40, i64 0}
!64 = !DILocation(line: 35, column: 17, scope: !61, atomGroup: 3, atomRank: 2)
!65 = !DILocation(line: 35, column: 17, scope: !61, atomGroup: 3, atomRank: 1)
!66 = !DILocation(line: 36, column: 5, scope: !61, atomGroup: 4, atomRank: 1)
!67 = !DILocation(line: 37, column: 22, scope: !43)
!68 = !DILocation(line: 37, column: 25, scope: !43)
!69 = !DILocation(line: 37, column: 3, scope: !43)
!70 = !DILocation(line: 38, column: 3, scope: !43, atomGroup: 5, atomRank: 1)
!71 = !DILocation(line: 39, column: 1, scope: !43, atomGroup: 6, atomRank: 2)
!72 = !DILocation(line: 39, column: 1, scope: !43, atomGroup: 6, atomRank: 1)
!73 = !DISubprogram(name: "printf", scope: !74, file: !74, line: 370, type: !75, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!74 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!75 = !DISubroutineType(types: !76)
!76 = !{!18, !77, null}
!77 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !78)
!78 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !79, size: 64)
!79 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !29)
