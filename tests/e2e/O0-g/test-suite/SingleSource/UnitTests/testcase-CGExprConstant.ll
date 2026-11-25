; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-CGExprConstant.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !39 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load ptr, ptr @s, align 8, !dbg !42
  %3 = getelementptr inbounds nuw %struct.S2, ptr %2, i32 0, i32 0, !dbg !44
  %4 = getelementptr inbounds nuw %struct.S1, ptr %3, i32 0, i32 1, !dbg !45
  %5 = load i32, ptr %4, align 4, !dbg !45
  %6 = icmp ne i32 %5, 2, !dbg !46
  br i1 %6, label %7, label %8, !dbg !46

7:                                                ; preds = %0
  store i32 2, ptr %1, align 4, !dbg !47
  br label %21, !dbg !47

8:                                                ; preds = %0
  %9 = load ptr, ptr @s, align 8, !dbg !48
  %10 = getelementptr inbounds nuw %struct.S2, ptr %9, i32 0, i32 2, !dbg !50
  %11 = getelementptr inbounds [2 x i32], ptr %10, i64 0, i64 1, !dbg !48
  %12 = load i32, ptr %11, align 4, !dbg !48
  %13 = icmp ne i32 %12, 2, !dbg !51
  br i1 %13, label %14, label %15, !dbg !51

14:                                               ; preds = %8
  store i32 6, ptr %1, align 4, !dbg !52
  br label %21, !dbg !52

15:                                               ; preds = %8
  %16 = load ptr, ptr @s, align 8, !dbg !53
  %17 = getelementptr inbounds nuw %struct.S2, ptr %16, i32 0, i32 2, !dbg !54
  %18 = getelementptr inbounds [2 x i32], ptr %17, i64 0, i64 1, !dbg !53
  %19 = load i32, ptr %18, align 4, !dbg !53
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %19), !dbg !55
  store i32 0, ptr %1, align 4, !dbg !56
  br label %21, !dbg !56

21:                                               ; preds = %15, %14, %7
  %22 = load i32, ptr %1, align 4, !dbg !57
  ret i32 %22, !dbg !57
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!32, !33, !34, !35, !36, !37}
!llvm.ident = !{!38}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "gs1", scope: !2, file: !3, line: 21, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!37 = !{i32 7, !"frame-pointer", i32 2}
!38 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!39 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 24, type: !40, scopeLine: 24, spFlags: DISPFlagDefinition, unit: !2)
!40 = !DISubroutineType(types: !41)
!41 = !{!18}
!42 = !DILocation(line: 27, column: 7, scope: !43)
!43 = distinct !DILexicalBlock(scope: !39, file: !3, line: 27, column: 7)
!44 = !DILocation(line: 27, column: 10, scope: !43)
!45 = !DILocation(line: 27, column: 13, scope: !43)
!46 = !DILocation(line: 27, column: 15, scope: !43)
!47 = !DILocation(line: 28, column: 5, scope: !43)
!48 = !DILocation(line: 35, column: 7, scope: !49)
!49 = distinct !DILexicalBlock(scope: !39, file: !3, line: 35, column: 7)
!50 = !DILocation(line: 35, column: 10, scope: !49)
!51 = !DILocation(line: 35, column: 17, scope: !49)
!52 = !DILocation(line: 36, column: 5, scope: !49)
!53 = !DILocation(line: 37, column: 22, scope: !39)
!54 = !DILocation(line: 37, column: 25, scope: !39)
!55 = !DILocation(line: 37, column: 3, scope: !39)
!56 = !DILocation(line: 38, column: 3, scope: !39)
!57 = !DILocation(line: 39, column: 1, scope: !39)
