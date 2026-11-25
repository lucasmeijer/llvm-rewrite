; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [3 x i8] c"C\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [3 x i8] c"A\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [3 x i8] c"B\0A\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [3 x i8] c"D\0A\00", align 1, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !22 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !27, !DIExpression(), !29)
  store i32 0, ptr %2, align 4, !dbg !30
  br label %3, !dbg !32

3:                                                ; preds = %9, %0
  %4 = load i32, ptr %2, align 4, !dbg !33
  %5 = icmp ult i32 %4, 10, !dbg !35
  br i1 %5, label %6, label %12, !dbg !36

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !37
  %8 = call i32 @func(i32 noundef %7), !dbg !38
  br label %9, !dbg !38

9:                                                ; preds = %6
  %10 = load i32, ptr %2, align 4, !dbg !39
  %11 = add i32 %10, 1, !dbg !39
  store i32 %11, ptr %2, align 4, !dbg !39
  br label %3, !dbg !40, !llvm.loop !41

12:                                               ; preds = %3
  ret i32 0, !dbg !44
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @func(i32 noundef %0) #0 !dbg !45 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !48, !DIExpression(), !49)
    #dbg_declare(ptr %3, !50, !DIExpression(), !51)
  store i32 4, ptr %3, align 4, !dbg !51
  %4 = load i32, ptr %2, align 4, !dbg !52
  switch i32 %4, label %12 [
    i32 8, label %5
    i32 0, label %7
    i32 3, label %7
    i32 2, label %7
    i32 1, label %9
    i32 7, label %9
    i32 9, label %10
  ], !dbg !53

5:                                                ; preds = %1
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !54
  store i32 6, ptr %3, align 4, !dbg !56
  br label %7, !dbg !57

7:                                                ; preds = %1, %1, %1, %5
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !58
  br label %14, !dbg !59

9:                                                ; preds = %1, %1
  store i32 7, ptr %3, align 4, !dbg !60
  br label %10, !dbg !61

10:                                               ; preds = %1, %9
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !62
  br label %14, !dbg !63

12:                                               ; preds = %1
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !64
  store i32 1, ptr %3, align 4, !dbg !65
  br label %14, !dbg !66

14:                                               ; preds = %12, %10, %7
  %15 = load i32, ptr %3, align 4, !dbg !67
  ret i32 %15, !dbg !68
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!15, !16, !17, !18, !19, !20}
!llvm.ident = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c", directory: ".", checksumkind: CSK_MD5, checksum: "fca961b76dce28c456cb9ffdc957234c")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 3)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !3, isLocal: true, isDefinition: true)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !14, splitDebugInlining: false, nameTableKind: None)
!14 = !{!0, !7, !9, !11}
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{i32 7, !"frame-pointer", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 20, type: !23, scopeLine: 20, spFlags: DISPFlagDefinition, unit: !13, retainedNodes: !26)
!23 = !DISubroutineType(types: !24)
!24 = !{!25}
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !{}
!27 = !DILocalVariable(name: "i", scope: !22, file: !2, line: 21, type: !28)
!28 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!29 = !DILocation(line: 21, column: 12, scope: !22)
!30 = !DILocation(line: 22, column: 10, scope: !31)
!31 = distinct !DILexicalBlock(scope: !22, file: !2, line: 22, column: 3)
!32 = !DILocation(line: 22, column: 8, scope: !31)
!33 = !DILocation(line: 22, column: 15, scope: !34)
!34 = distinct !DILexicalBlock(scope: !31, file: !2, line: 22, column: 3)
!35 = !DILocation(line: 22, column: 17, scope: !34)
!36 = !DILocation(line: 22, column: 3, scope: !31)
!37 = !DILocation(line: 23, column: 10, scope: !34)
!38 = !DILocation(line: 23, column: 5, scope: !34)
!39 = !DILocation(line: 22, column: 23, scope: !34)
!40 = !DILocation(line: 22, column: 3, scope: !34)
!41 = distinct !{!41, !36, !42, !43}
!42 = !DILocation(line: 23, column: 11, scope: !31)
!43 = !{!"llvm.loop.mustprogress"}
!44 = !DILocation(line: 24, column: 3, scope: !22)
!45 = distinct !DISubprogram(name: "func", scope: !2, file: !2, line: 4, type: !46, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !13, retainedNodes: !26)
!46 = !DISubroutineType(types: !47)
!47 = !{!25, !28}
!48 = !DILocalVariable(name: "i", arg: 1, scope: !45, file: !2, line: 4, type: !28)
!49 = !DILocation(line: 4, column: 26, scope: !45)
!50 = !DILocalVariable(name: "X", scope: !45, file: !2, line: 5, type: !25)
!51 = !DILocation(line: 5, column: 7, scope: !45)
!52 = !DILocation(line: 6, column: 11, scope: !45)
!53 = !DILocation(line: 6, column: 3, scope: !45)
!54 = !DILocation(line: 7, column: 11, scope: !55)
!55 = distinct !DILexicalBlock(scope: !45, file: !2, line: 6, column: 14)
!56 = !DILocation(line: 7, column: 49, scope: !55)
!57 = !DILocation(line: 7, column: 47, scope: !55)
!58 = !DILocation(line: 10, column: 11, scope: !55)
!59 = !DILocation(line: 10, column: 26, scope: !55)
!60 = !DILocation(line: 12, column: 13, scope: !55)
!61 = !DILocation(line: 12, column: 11, scope: !55)
!62 = !DILocation(line: 13, column: 11, scope: !55)
!63 = !DILocation(line: 13, column: 26, scope: !55)
!64 = !DILocation(line: 14, column: 12, scope: !55)
!65 = !DILocation(line: 14, column: 29, scope: !55)
!66 = !DILocation(line: 15, column: 3, scope: !55)
!67 = !DILocation(line: 16, column: 10, scope: !45)
!68 = !DILocation(line: 16, column: 3, scope: !45)
