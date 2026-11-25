; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"GOOD\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"BAD\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !25 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !35
    #dbg_declare(ptr %4, !33, !DIExpression(), !36)
  store ptr %1, ptr %5, align 8, !tbaa !37
    #dbg_declare(ptr %5, !34, !DIExpression(), !41)
  %6 = load i32, ptr %4, align 4, !dbg !42, !tbaa !35
  switch i32 %6, label %7 [
    i32 100, label %9
    i32 101, label %9
    i32 1023, label %9
  ], !dbg !43

7:                                                ; preds = %2
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !44
  store i32 0, ptr %3, align 4, !dbg !46
  br label %11, !dbg !46

9:                                                ; preds = %2, %2, %2
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !47
  store i32 1, ptr %3, align 4, !dbg !48
  br label %11, !dbg !48

11:                                               ; preds = %9, %7
  %12 = load i32, ptr %3, align 4, !dbg !49
  ret i32 %12, !dbg !50
}

declare !dbg !51 i32 @printf(ptr noundef, ...) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-13-SwitchTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "31b6d9ea13e3d6679725c4ae046de6d7")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !26, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !32, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28, !28, !29}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!31 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!32 = !{!33, !34}
!33 = !DILocalVariable(name: "argc", arg: 1, scope: !25, file: !2, line: 3, type: !28)
!34 = !DILocalVariable(name: "argv", arg: 2, scope: !25, file: !2, line: 3, type: !29)
!35 = !{!22, !22, i64 0}
!36 = !DILocation(line: 3, column: 14, scope: !25)
!37 = !{!38, !38, i64 0}
!38 = !{!"p2 omnipotent char", !39, i64 0}
!39 = !{!"any p2 pointer", !40, i64 0}
!40 = !{!"any pointer", !23, i64 0}
!41 = !DILocation(line: 3, column: 33, scope: !25)
!42 = !DILocation(line: 4, column: 12, scope: !25, atomGroup: 1, atomRank: 2)
!43 = !DILocation(line: 4, column: 4, scope: !25, atomGroup: 1, atomRank: 1)
!44 = !DILocation(line: 6, column: 6, scope: !45)
!45 = distinct !DILexicalBlock(scope: !25, file: !2, line: 4, column: 18)
!46 = !DILocation(line: 7, column: 6, scope: !45, atomGroup: 2, atomRank: 1)
!47 = !DILocation(line: 11, column: 6, scope: !45)
!48 = !DILocation(line: 12, column: 6, scope: !45, atomGroup: 3, atomRank: 1)
!49 = !DILocation(line: 14, column: 1, scope: !25, atomGroup: 4, atomRank: 2)
!50 = !DILocation(line: 14, column: 1, scope: !25, atomGroup: 4, atomRank: 1)
!51 = !DISubprogram(name: "printf", scope: !52, file: !52, line: 370, type: !53, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!52 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!53 = !DISubroutineType(types: !54)
!54 = !{!28, !55, null}
!55 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !30)
