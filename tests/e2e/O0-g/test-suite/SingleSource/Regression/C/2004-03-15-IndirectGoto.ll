; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2004-03-15-IndirectGoto.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !2 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !36, !DIExpression(), !38)
  store i32 0, ptr %2, align 4, !dbg !38
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !39
  br label %4, !dbg !39

4:                                                ; preds = %0, %17
    #dbg_label(!40, !41)
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !42
  br label %6, !dbg !42

6:                                                ; preds = %4, %17
    #dbg_label(!43, !44)
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !45
  br label %8, !dbg !45

8:                                                ; preds = %6, %17
    #dbg_label(!46, !47)
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !48
  %10 = load i32, ptr %2, align 4, !dbg !49
  %11 = add i32 %10, 1, !dbg !49
  store i32 %11, ptr %2, align 4, !dbg !49
  %12 = zext i32 %10 to i64, !dbg !50
  %13 = getelementptr inbounds nuw [5 x ptr], ptr @main.L, i64 0, i64 %12, !dbg !50
  %14 = load ptr, ptr %13, align 8, !dbg !50
  br label %17, !dbg !51

15:                                               ; preds = %17
    #dbg_label(!52, !53)
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !54
  ret i32 0, !dbg !55

17:                                               ; preds = %8
  %18 = phi ptr [ %14, %8 ]
  indirectbr ptr %18, [label %4, label %6, label %8, label %15]
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!29, !30, !31, !32, !33, !34}
!llvm.ident = !{!35}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "L", scope: !2, file: !3, line: 3, type: !24, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 2, type: !4, scopeLine: 2, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !23)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-03-15-IndirectGoto.c", directory: ".", checksumkind: CSK_MD5, checksum: "cb3a0d8e639789813a6700764ba757b2")
!4 = !DISubroutineType(types: !5)
!5 = !{!6}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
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
!23 = !{!0}
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 320, elements: !27)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!26 = !DIDerivedType(tag: DW_TAG_const_type, baseType: null)
!27 = !{!28}
!28 = !DISubrange(count: 5)
!29 = !{i32 7, !"Dwarf Version", i32 5}
!30 = !{i32 2, !"Debug Info Version", i32 3}
!31 = !{i32 8, !"PIC Level", i32 2}
!32 = !{i32 7, !"PIE Level", i32 2}
!33 = !{i32 7, !"uwtable", i32 2}
!34 = !{i32 7, !"frame-pointer", i32 2}
!35 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!36 = !DILocalVariable(name: "i", scope: !2, file: !3, line: 4, type: !37)
!37 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!38 = !DILocation(line: 4, column: 12, scope: !2)
!39 = !DILocation(line: 5, column: 3, scope: !2)
!40 = !DILabel(scope: !2, name: "L1", file: !3, line: 6, column: 1)
!41 = !DILocation(line: 6, column: 1, scope: !2)
!42 = !DILocation(line: 7, column: 3, scope: !2)
!43 = !DILabel(scope: !2, name: "L2", file: !3, line: 8, column: 1)
!44 = !DILocation(line: 8, column: 1, scope: !2)
!45 = !DILocation(line: 9, column: 3, scope: !2)
!46 = !DILabel(scope: !2, name: "L3", file: !3, line: 10, column: 1)
!47 = !DILocation(line: 10, column: 1, scope: !2)
!48 = !DILocation(line: 11, column: 3, scope: !2)
!49 = !DILocation(line: 12, column: 12, scope: !2)
!50 = !DILocation(line: 12, column: 9, scope: !2)
!51 = !DILocation(line: 12, column: 3, scope: !2)
!52 = !DILabel(scope: !2, name: "L4", file: !3, line: 13, column: 1)
!53 = !DILocation(line: 13, column: 1, scope: !2)
!54 = !DILocation(line: 14, column: 3, scope: !2)
!55 = !DILocation(line: 15, column: 3, scope: !2)
