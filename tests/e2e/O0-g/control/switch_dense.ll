; @source: tests/e2e/src/control/switch_dense.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/switch_dense.c'
source_filename = "tests/e2e/src/control/switch_dense.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %s\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"zero\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"one\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [4 x i8] c"two\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [6 x i8] c"three\00", align 1, !dbg !19
@.str.5 = private unnamed_addr constant [5 x i8] c"four\00", align 1, !dbg !24
@.str.6 = private unnamed_addr constant [5 x i8] c"five\00", align 1, !dbg !26
@.str.7 = private unnamed_addr constant [4 x i8] c"six\00", align 1, !dbg !28
@.str.8 = private unnamed_addr constant [6 x i8] c"seven\00", align 1, !dbg !30
@.str.9 = private unnamed_addr constant [5 x i8] c"many\00", align 1, !dbg !32

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !43 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !48, !DIExpression(), !50)
  store i32 -1, ptr %2, align 4, !dbg !50
  br label %3, !dbg !51

3:                                                ; preds = %11, %0
  %4 = load i32, ptr %2, align 4, !dbg !52
  %5 = icmp slt i32 %4, 10, !dbg !54
  br i1 %5, label %6, label %14, !dbg !55

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !56
  %8 = load i32, ptr %2, align 4, !dbg !57
  %9 = call ptr @name(i32 noundef %8), !dbg !58
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7, ptr noundef %9), !dbg !59
  br label %11, !dbg !59

11:                                               ; preds = %6
  %12 = load i32, ptr %2, align 4, !dbg !60
  %13 = add nsw i32 %12, 1, !dbg !60
  store i32 %13, ptr %2, align 4, !dbg !60
  br label %3, !dbg !61, !llvm.loop !62

14:                                               ; preds = %3
  ret i32 0, !dbg !65
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal ptr @name(i32 noundef %0) #0 !dbg !66 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !71, !DIExpression(), !72)
  %4 = load i32, ptr %3, align 4, !dbg !73
  switch i32 %4, label %13 [
    i32 0, label %5
    i32 1, label %6
    i32 2, label %7
    i32 3, label %8
    i32 4, label %9
    i32 5, label %10
    i32 6, label %11
    i32 7, label %12
  ], !dbg !74

5:                                                ; preds = %1
  store ptr @.str.1, ptr %2, align 8, !dbg !75
  br label %14, !dbg !75

6:                                                ; preds = %1
  store ptr @.str.2, ptr %2, align 8, !dbg !77
  br label %14, !dbg !77

7:                                                ; preds = %1
  store ptr @.str.3, ptr %2, align 8, !dbg !78
  br label %14, !dbg !78

8:                                                ; preds = %1
  store ptr @.str.4, ptr %2, align 8, !dbg !79
  br label %14, !dbg !79

9:                                                ; preds = %1
  store ptr @.str.5, ptr %2, align 8, !dbg !80
  br label %14, !dbg !80

10:                                               ; preds = %1
  store ptr @.str.6, ptr %2, align 8, !dbg !81
  br label %14, !dbg !81

11:                                               ; preds = %1
  store ptr @.str.7, ptr %2, align 8, !dbg !82
  br label %14, !dbg !82

12:                                               ; preds = %1
  store ptr @.str.8, ptr %2, align 8, !dbg !83
  br label %14, !dbg !83

13:                                               ; preds = %1
  store ptr @.str.9, ptr %2, align 8, !dbg !84
  br label %14, !dbg !84

14:                                               ; preds = %13, %12, %11, %10, %9, %8, %7, %6, %5
  %15 = load ptr, ptr %2, align 8, !dbg !85
  ret ptr %15, !dbg !85
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!34}
!llvm.module.flags = !{!36, !37, !38, !39, !40, !41}
!llvm.ident = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/switch_dense.c", directory: ".", checksumkind: CSK_MD5, checksum: "0f61c14370f9a0731f81f6db93f750d2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 4)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !14, isLocal: true, isDefinition: true)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 6)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !9, isLocal: true, isDefinition: true)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !14, isLocal: true, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !21, isLocal: true, isDefinition: true)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !9, isLocal: true, isDefinition: true)
!34 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !35, splitDebugInlining: false, nameTableKind: None)
!35 = !{!0, !7, !12, !17, !19, !24, !26, !28, !30, !32}
!36 = !{i32 7, !"Dwarf Version", i32 5}
!37 = !{i32 2, !"Debug Info Version", i32 3}
!38 = !{i32 8, !"PIC Level", i32 2}
!39 = !{i32 7, !"PIE Level", i32 2}
!40 = !{i32 7, !"uwtable", i32 2}
!41 = !{i32 7, !"frame-pointer", i32 2}
!42 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!43 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !44, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !34, retainedNodes: !47)
!44 = !DISubroutineType(types: !45)
!45 = !{!46}
!46 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!47 = !{}
!48 = !DILocalVariable(name: "i", scope: !49, file: !2, line: 16, type: !46)
!49 = distinct !DILexicalBlock(scope: !43, file: !2, line: 16, column: 3)
!50 = !DILocation(line: 16, column: 12, scope: !49)
!51 = !DILocation(line: 16, column: 8, scope: !49)
!52 = !DILocation(line: 16, column: 20, scope: !53)
!53 = distinct !DILexicalBlock(scope: !49, file: !2, line: 16, column: 3)
!54 = !DILocation(line: 16, column: 22, scope: !53)
!55 = !DILocation(line: 16, column: 3, scope: !49)
!56 = !DILocation(line: 16, column: 51, scope: !53)
!57 = !DILocation(line: 16, column: 59, scope: !53)
!58 = !DILocation(line: 16, column: 54, scope: !53)
!59 = !DILocation(line: 16, column: 33, scope: !53)
!60 = !DILocation(line: 16, column: 29, scope: !53)
!61 = !DILocation(line: 16, column: 3, scope: !53)
!62 = distinct !{!62, !55, !63, !64}
!63 = !DILocation(line: 16, column: 61, scope: !49)
!64 = !{!"llvm.loop.mustprogress"}
!65 = !DILocation(line: 17, column: 3, scope: !43)
!66 = distinct !DISubprogram(name: "name", scope: !2, file: !2, line: 2, type: !67, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !34, retainedNodes: !47)
!67 = !DISubroutineType(types: !68)
!68 = !{!69, !46}
!69 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !70, size: 64)
!70 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!71 = !DILocalVariable(name: "d", arg: 1, scope: !66, file: !2, line: 2, type: !46)
!72 = !DILocation(line: 2, column: 29, scope: !66)
!73 = !DILocation(line: 3, column: 11, scope: !66)
!74 = !DILocation(line: 3, column: 3, scope: !66)
!75 = !DILocation(line: 4, column: 11, scope: !76)
!76 = distinct !DILexicalBlock(scope: !66, file: !2, line: 3, column: 14)
!77 = !DILocation(line: 5, column: 11, scope: !76)
!78 = !DILocation(line: 6, column: 11, scope: !76)
!79 = !DILocation(line: 7, column: 11, scope: !76)
!80 = !DILocation(line: 8, column: 11, scope: !76)
!81 = !DILocation(line: 9, column: 11, scope: !76)
!82 = !DILocation(line: 10, column: 11, scope: !76)
!83 = !DILocation(line: 11, column: 11, scope: !76)
!84 = !DILocation(line: 12, column: 12, scope: !76)
!85 = !DILocation(line: 14, column: 1, scope: !66)
