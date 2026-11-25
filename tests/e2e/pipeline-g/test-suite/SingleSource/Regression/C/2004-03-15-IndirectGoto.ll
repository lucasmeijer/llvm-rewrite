; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2004-03-15-IndirectGoto.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2004-03-15-IndirectGoto.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-03-15-IndirectGoto.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@main.L = internal global [5 x ptr] [ptr blockaddress(@main, %4), ptr blockaddress(@main, %6), ptr blockaddress(@main, %8), ptr blockaddress(@main, %15), ptr null], align 16, !dbg !0
@.str = private unnamed_addr constant [3 x i8] c"A\0A\00", align 1, !dbg !9
@.str.1 = private unnamed_addr constant [3 x i8] c"B\0A\00", align 1, !dbg !15
@.str.2 = private unnamed_addr constant [3 x i8] c"C\0A\00", align 1, !dbg !17
@.str.3 = private unnamed_addr constant [3 x i8] c"D\0A\00", align 1, !dbg !19
@.str.4 = private unnamed_addr constant [3 x i8] c"E\0A\00", align 1, !dbg !21

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !2 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !24, !DIExpression(), !46)
  store i32 0, ptr %2, align 4, !dbg !47, !tbaa !48
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !49
  br label %4, !dbg !49

4:                                                ; preds = %0, %17
    #dbg_label(!26, !50)
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !51
  br label %6, !dbg !51

6:                                                ; preds = %4, %17
    #dbg_label(!27, !52)
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !53
  br label %8, !dbg !53

8:                                                ; preds = %6, %17
    #dbg_label(!28, !54)
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !55
  %10 = load i32, ptr %2, align 4, !dbg !56, !tbaa !48
  %11 = add i32 %10, 1, !dbg !57
  store i32 %11, ptr %2, align 4, !dbg !58, !tbaa !48
  %12 = zext i32 %10 to i64, !dbg !59
  %13 = getelementptr inbounds nuw [5 x ptr], ptr @main.L, i64 0, i64 %12, !dbg !59
  %14 = load ptr, ptr %13, align 8, !dbg !59, !tbaa !60
  br label %17, !dbg !62

15:                                               ; preds = %17
    #dbg_label(!29, !63)
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !64
  ret i32 0, !dbg !65

17:                                               ; preds = %8
  %18 = phi ptr [ %14, %8 ]
  indirectbr ptr %18, [label %4, label %6, label %8, label %15]
}

declare !dbg !66 i32 @printf(ptr noundef, ...) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!35, !36, !37, !38, !39}
!llvm.ident = !{!40}
!llvm.errno.tbaa = !{!41}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "L", scope: !2, file: !3, line: 3, type: !30, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 2, type: !4, scopeLine: 2, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !23, keyInstructions: true)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-03-15-IndirectGoto.c", directory: ".", checksumkind: CSK_MD5, checksum: "cb3a0d8e639789813a6700764ba757b2")
!4 = !DISubroutineType(types: !5)
!5 = !{!6}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !15, !17, !19, !21}
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !3, line: 5, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 24, elements: !13)
!12 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!13 = !{!14}
!14 = !DISubrange(count: 3)
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression())
!16 = distinct !DIGlobalVariable(scope: null, file: !3, line: 7, type: !11, isLocal: true, isDefinition: true)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !3, line: 9, type: !11, isLocal: true, isDefinition: true)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !3, line: 11, type: !11, isLocal: true, isDefinition: true)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !3, line: 14, type: !11, isLocal: true, isDefinition: true)
!23 = !{!0, !24, !26, !27, !28, !29}
!24 = !DILocalVariable(name: "i", scope: !2, file: !3, line: 4, type: !25)
!25 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!26 = !DILabel(scope: !2, name: "L1", file: !3, line: 6, column: 1)
!27 = !DILabel(scope: !2, name: "L2", file: !3, line: 8, column: 1)
!28 = !DILabel(scope: !2, name: "L3", file: !3, line: 10, column: 1)
!29 = !DILabel(scope: !2, name: "L4", file: !3, line: 13, column: 1)
!30 = !DICompositeType(tag: DW_TAG_array_type, baseType: !31, size: 320, elements: !33)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!32 = !DIDerivedType(tag: DW_TAG_const_type, baseType: null)
!33 = !{!34}
!34 = !DISubrange(count: 5)
!35 = !{i32 7, !"Dwarf Version", i32 5}
!36 = !{i32 2, !"Debug Info Version", i32 3}
!37 = !{i32 8, !"PIC Level", i32 2}
!38 = !{i32 7, !"PIE Level", i32 2}
!39 = !{i32 7, !"uwtable", i32 2}
!40 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!41 = !{!42, !43, i64 0}
!42 = !{!"__libc_errno", !43, i64 0}
!43 = !{!"int", !44, i64 0}
!44 = !{!"omnipotent char", !45, i64 0}
!45 = !{!"Simple C/C++ TBAA"}
!46 = !DILocation(line: 4, column: 12, scope: !2)
!47 = !DILocation(line: 4, column: 12, scope: !2, atomGroup: 1, atomRank: 1)
!48 = !{!43, !43, i64 0}
!49 = !DILocation(line: 5, column: 3, scope: !2)
!50 = !DILocation(line: 6, column: 1, scope: !2)
!51 = !DILocation(line: 7, column: 3, scope: !2)
!52 = !DILocation(line: 8, column: 1, scope: !2)
!53 = !DILocation(line: 9, column: 3, scope: !2)
!54 = !DILocation(line: 10, column: 1, scope: !2)
!55 = !DILocation(line: 11, column: 3, scope: !2)
!56 = !DILocation(line: 12, column: 12, scope: !2)
!57 = !DILocation(line: 12, column: 12, scope: !2, atomGroup: 3, atomRank: 2)
!58 = !DILocation(line: 12, column: 12, scope: !2, atomGroup: 3, atomRank: 1)
!59 = !DILocation(line: 12, column: 9, scope: !2)
!60 = !{!61, !61, i64 0}
!61 = !{!"any pointer", !44, i64 0}
!62 = !DILocation(line: 12, column: 3, scope: !2, atomGroup: 2, atomRank: 1)
!63 = !DILocation(line: 13, column: 1, scope: !2)
!64 = !DILocation(line: 14, column: 3, scope: !2)
!65 = !DILocation(line: 15, column: 3, scope: !2, atomGroup: 4, atomRank: 1)
!66 = !DISubprogram(name: "printf", scope: !67, file: !67, line: 370, type: !68, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!67 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!68 = !DISubroutineType(types: !69)
!69 = !{!6, !70, null}
!70 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !71)
!71 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !72, size: 64)
!72 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !12)
