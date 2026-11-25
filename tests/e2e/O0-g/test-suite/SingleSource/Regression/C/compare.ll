; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"x = %d (0x%x)\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [23 x i8] c"test_1(x) = %d (0x%x)\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [23 x i8] c"test_2(x) = %d (0x%x)\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test_1(i32 noundef %0) #0 !dbg !23 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !29)
  %3 = load i32, ptr %2, align 4, !dbg !30
  %4 = icmp sle i32 %3, -2147483648, !dbg !32
  br i1 %4, label %5, label %6, !dbg !32

5:                                                ; preds = %1
  store i32 -2147483647, ptr %2, align 4, !dbg !33
  br label %6, !dbg !34

6:                                                ; preds = %5, %1
  %7 = load i32, ptr %2, align 4, !dbg !35
  ret i32 %7, !dbg !36
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test_2(i32 noundef %0) #0 !dbg !37 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !38, !DIExpression(), !39)
  %3 = load i32, ptr %2, align 4, !dbg !40
  %4 = icmp sge i32 -2147483648, %3, !dbg !42
  br i1 %4, label %5, label %6, !dbg !42

5:                                                ; preds = %1
  store i32 -2147483647, ptr %2, align 4, !dbg !43
  br label %6, !dbg !44

6:                                                ; preds = %5, %1
  %7 = load i32, ptr %2, align 4, !dbg !45
  ret i32 %7, !dbg !46
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !47 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !50, !DIExpression(), !51)
  store i32 37, ptr %2, align 4, !dbg !51
  %5 = load i32, ptr %2, align 4, !dbg !52
  %6 = load i32, ptr %2, align 4, !dbg !53
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5, i32 noundef %6), !dbg !54
    #dbg_declare(ptr %3, !55, !DIExpression(), !56)
  %8 = load i32, ptr %2, align 4, !dbg !57
  %9 = call i32 @test_1(i32 noundef %8), !dbg !58
  store i32 %9, ptr %3, align 4, !dbg !56
  %10 = load i32, ptr %3, align 4, !dbg !59
  %11 = load i32, ptr %3, align 4, !dbg !60
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %10, i32 noundef %11), !dbg !61
    #dbg_declare(ptr %4, !62, !DIExpression(), !63)
  %13 = load i32, ptr %2, align 4, !dbg !64
  %14 = call i32 @test_2(i32 noundef %13), !dbg !65
  store i32 %14, ptr %4, align 4, !dbg !63
  %15 = load i32, ptr %4, align 4, !dbg !66
  %16 = load i32, ptr %4, align 4, !dbg !67
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %15, i32 noundef %16), !dbg !68
  ret i32 0, !dbg !69
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c", directory: ".", checksumkind: CSK_MD5, checksum: "360bfc2b957be3ab193521df5977a4bc")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 28, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 23)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 31, type: !9, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !15, splitDebugInlining: false, nameTableKind: None)
!15 = !{!0, !7, !12}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "test_1", scope: !2, file: !2, line: 7, type: !24, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{!26, !26}
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !{}
!28 = !DILocalVariable(name: "ly", arg: 1, scope: !23, file: !2, line: 7, type: !26)
!29 = !DILocation(line: 7, column: 16, scope: !23)
!30 = !DILocation(line: 8, column: 7, scope: !31)
!31 = distinct !DILexicalBlock(scope: !23, file: !2, line: 8, column: 7)
!32 = !DILocation(line: 8, column: 10, scope: !31)
!33 = !DILocation(line: 9, column: 8, scope: !31)
!34 = !DILocation(line: 9, column: 5, scope: !31)
!35 = !DILocation(line: 11, column: 10, scope: !23)
!36 = !DILocation(line: 11, column: 3, scope: !23)
!37 = distinct !DISubprogram(name: "test_2", scope: !2, file: !2, line: 15, type: !24, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !27)
!38 = !DILocalVariable(name: "ly", arg: 1, scope: !37, file: !2, line: 15, type: !26)
!39 = !DILocation(line: 15, column: 16, scope: !37)
!40 = !DILocation(line: 16, column: 20, scope: !41)
!41 = distinct !DILexicalBlock(scope: !37, file: !2, line: 16, column: 7)
!42 = !DILocation(line: 16, column: 17, scope: !41)
!43 = !DILocation(line: 17, column: 8, scope: !41)
!44 = !DILocation(line: 17, column: 5, scope: !41)
!45 = !DILocation(line: 19, column: 10, scope: !37)
!46 = !DILocation(line: 19, column: 3, scope: !37)
!47 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 22, type: !48, scopeLine: 22, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !27)
!48 = !DISubroutineType(types: !49)
!49 = !{!26}
!50 = !DILocalVariable(name: "x", scope: !47, file: !2, line: 23, type: !26)
!51 = !DILocation(line: 23, column: 7, scope: !47)
!52 = !DILocation(line: 25, column: 30, scope: !47)
!53 = !DILocation(line: 25, column: 33, scope: !47)
!54 = !DILocation(line: 25, column: 3, scope: !47)
!55 = !DILocalVariable(name: "r1", scope: !47, file: !2, line: 27, type: !26)
!56 = !DILocation(line: 27, column: 7, scope: !47)
!57 = !DILocation(line: 27, column: 19, scope: !47)
!58 = !DILocation(line: 27, column: 12, scope: !47)
!59 = !DILocation(line: 28, column: 38, scope: !47)
!60 = !DILocation(line: 28, column: 42, scope: !47)
!61 = !DILocation(line: 28, column: 3, scope: !47)
!62 = !DILocalVariable(name: "r2", scope: !47, file: !2, line: 30, type: !26)
!63 = !DILocation(line: 30, column: 7, scope: !47)
!64 = !DILocation(line: 30, column: 19, scope: !47)
!65 = !DILocation(line: 30, column: 12, scope: !47)
!66 = !DILocation(line: 31, column: 38, scope: !47)
!67 = !DILocation(line: 31, column: 42, scope: !47)
!68 = !DILocation(line: 31, column: 3, scope: !47)
!69 = !DILocation(line: 33, column: 3, scope: !47)
