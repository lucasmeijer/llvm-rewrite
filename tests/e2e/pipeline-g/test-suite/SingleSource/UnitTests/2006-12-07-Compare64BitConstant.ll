; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@Large = dso_local global i64 1407374883553280, align 8, !dbg !0
@.str = private unnamed_addr constant [8 x i8] c"Works.\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [10 x i8] c"Doesn't.\0A\00", align 1, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !28 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !38
    #dbg_declare(ptr %4, !36, !DIExpression(), !39)
  store ptr %1, ptr %5, align 8, !tbaa !40
    #dbg_declare(ptr %5, !37, !DIExpression(), !44)
  %6 = load i64, ptr @Large, align 8, !dbg !45, !tbaa !47
  %7 = ashr i64 %6, 48, !dbg !49
  %8 = and i64 %7, 7, !dbg !50
  %9 = icmp eq i64 %8, 5, !dbg !51
  br i1 %9, label %10, label %12, !dbg !52

10:                                               ; preds = %2
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !53
  br label %14, !dbg !55

12:                                               ; preds = %2
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !56
  br label %14

14:                                               ; preds = %12, %10
  ret i32 0, !dbg !58
}

declare !dbg !59 i32 @printf(ptr noundef, ...) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21}
!llvm.ident = !{!22}
!llvm.errno.tbaa = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Large", scope: !2, file: !3, line: 3, type: !16, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c", directory: ".", checksumkind: CSK_MD5, checksum: "41db61f0e77dba8bebb52c752dbbf913")
!4 = !{!0, !5, !11}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 8, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 10, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 10)
!16 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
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
!28 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 5, type: !29, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !35, keyInstructions: true)
!29 = !DISubroutineType(types: !30)
!30 = !{!31, !31, !32}
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !33, size: 64)
!33 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !34, size: 64)
!34 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!35 = !{!36, !37}
!36 = !DILocalVariable(name: "argc", arg: 1, scope: !28, file: !3, line: 5, type: !31)
!37 = !DILocalVariable(name: "argv", arg: 2, scope: !28, file: !3, line: 5, type: !32)
!38 = !{!25, !25, i64 0}
!39 = !DILocation(line: 5, column: 14, scope: !28)
!40 = !{!41, !41, i64 0}
!41 = !{!"p2 omnipotent char", !42, i64 0}
!42 = !{!"any p2 pointer", !43, i64 0}
!43 = !{!"any pointer", !26, i64 0}
!44 = !DILocation(line: 5, column: 32, scope: !28)
!45 = !DILocation(line: 7, column: 9, scope: !46)
!46 = distinct !DILexicalBlock(scope: !28, file: !3, line: 7, column: 7)
!47 = !{!48, !48, i64 0}
!48 = !{!"long long", !26, i64 0}
!49 = !DILocation(line: 7, column: 15, scope: !46)
!50 = !DILocation(line: 7, column: 22, scope: !46)
!51 = !DILocation(line: 7, column: 29, scope: !46, atomGroup: 1, atomRank: 2)
!52 = !DILocation(line: 7, column: 29, scope: !46, atomGroup: 1, atomRank: 1)
!53 = !DILocation(line: 8, column: 5, scope: !54)
!54 = distinct !DILexicalBlock(scope: !46, file: !3, line: 7, column: 37)
!55 = !DILocation(line: 9, column: 3, scope: !54)
!56 = !DILocation(line: 10, column: 5, scope: !57)
!57 = distinct !DILexicalBlock(scope: !46, file: !3, line: 9, column: 10)
!58 = !DILocation(line: 12, column: 3, scope: !28, atomGroup: 2, atomRank: 1)
!59 = !DISubprogram(name: "printf", scope: !60, file: !60, line: 370, type: !61, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!60 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!61 = !DISubroutineType(types: !62)
!62 = !{!31, !63, null}
!63 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !33)
