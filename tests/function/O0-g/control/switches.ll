; @source: tests/function/src/control/switches.c
; @llc: -O0
; @driver: tests/function/src/control/switches.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/control/switches.c'
source_filename = "tests/function/src/control/switches.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"digit\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"lower\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [6 x i8] c"upper\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [6 x i8] c"space\00", align 1, !dbg !11
@.str.4 = private unnamed_addr constant [6 x i8] c"other\00", align 1, !dbg !13

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @dense(i32 noundef %0) #0 !dbg !24 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !29, !DIExpression(), !30)
  %4 = load i32, ptr %3, align 4, !dbg !31
  switch i32 %4, label %14 [
    i32 0, label %5
    i32 1, label %6
    i32 2, label %7
    i32 3, label %8
    i32 4, label %9
    i32 5, label %10
    i32 6, label %11
    i32 7, label %12
    i32 9, label %13
  ], !dbg !32

5:                                                ; preds = %1
  store i32 10, ptr %2, align 4, !dbg !33
  br label %15, !dbg !33

6:                                                ; preds = %1
  store i32 11, ptr %2, align 4, !dbg !35
  br label %15, !dbg !35

7:                                                ; preds = %1
  store i32 13, ptr %2, align 4, !dbg !36
  br label %15, !dbg !36

8:                                                ; preds = %1
  store i32 17, ptr %2, align 4, !dbg !37
  br label %15, !dbg !37

9:                                                ; preds = %1
  store i32 19, ptr %2, align 4, !dbg !38
  br label %15, !dbg !38

10:                                               ; preds = %1
  store i32 23, ptr %2, align 4, !dbg !39
  br label %15, !dbg !39

11:                                               ; preds = %1
  store i32 29, ptr %2, align 4, !dbg !40
  br label %15, !dbg !40

12:                                               ; preds = %1
  store i32 31, ptr %2, align 4, !dbg !41
  br label %15, !dbg !41

13:                                               ; preds = %1
  store i32 37, ptr %2, align 4, !dbg !42
  br label %15, !dbg !42

14:                                               ; preds = %1
  store i32 -1, ptr %2, align 4, !dbg !43
  br label %15, !dbg !43

15:                                               ; preds = %14, %13, %12, %11, %10, %9, %8, %7, %6, %5
  %16 = load i32, ptr %2, align 4, !dbg !44
  ret i32 %16, !dbg !44
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sparse(i64 noundef %0) #0 !dbg !45 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !49, !DIExpression(), !50)
  %4 = load i64, ptr %3, align 8, !dbg !51
  switch i64 %4, label %11 [
    i64 -5000000000, label %5
    i64 -1, label %6
    i64 100, label %7
    i64 101, label %8
    i64 4096, label %9
    i64 1099511627776, label %10
  ], !dbg !52

5:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !53
  br label %12, !dbg !53

6:                                                ; preds = %1
  store i32 2, ptr %2, align 4, !dbg !55
  br label %12, !dbg !55

7:                                                ; preds = %1
  store i32 3, ptr %2, align 4, !dbg !56
  br label %12, !dbg !56

8:                                                ; preds = %1
  store i32 4, ptr %2, align 4, !dbg !57
  br label %12, !dbg !57

9:                                                ; preds = %1
  store i32 5, ptr %2, align 4, !dbg !58
  br label %12, !dbg !58

10:                                               ; preds = %1
  store i32 6, ptr %2, align 4, !dbg !59
  br label %12, !dbg !59

11:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !60
  br label %12, !dbg !60

12:                                               ; preds = %11, %10, %9, %8, %7, %6, %5
  %13 = load i32, ptr %2, align 4, !dbg !61
  ret i32 %13, !dbg !61
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @ranges(i8 noundef zeroext %0) #0 !dbg !62 {
  %2 = alloca ptr, align 8
  %3 = alloca i8, align 1
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %3, !68, !DIExpression(), !69)
  %4 = load i8, ptr %3, align 1, !dbg !70
  %5 = zext i8 %4 to i32, !dbg !70
  switch i32 %5, label %10 [
    i32 48, label %6
    i32 49, label %6
    i32 50, label %6
    i32 51, label %6
    i32 52, label %6
    i32 53, label %6
    i32 54, label %6
    i32 55, label %6
    i32 56, label %6
    i32 57, label %6
    i32 97, label %7
    i32 98, label %7
    i32 99, label %7
    i32 100, label %7
    i32 101, label %7
    i32 102, label %7
    i32 103, label %7
    i32 104, label %7
    i32 105, label %7
    i32 106, label %7
    i32 107, label %7
    i32 108, label %7
    i32 109, label %7
    i32 110, label %7
    i32 111, label %7
    i32 112, label %7
    i32 113, label %7
    i32 114, label %7
    i32 115, label %7
    i32 116, label %7
    i32 117, label %7
    i32 118, label %7
    i32 119, label %7
    i32 120, label %7
    i32 121, label %7
    i32 122, label %7
    i32 65, label %8
    i32 66, label %8
    i32 67, label %8
    i32 68, label %8
    i32 69, label %8
    i32 70, label %8
    i32 71, label %8
    i32 72, label %8
    i32 73, label %8
    i32 74, label %8
    i32 75, label %8
    i32 76, label %8
    i32 77, label %8
    i32 78, label %8
    i32 79, label %8
    i32 80, label %8
    i32 81, label %8
    i32 82, label %8
    i32 83, label %8
    i32 84, label %8
    i32 85, label %8
    i32 86, label %8
    i32 87, label %8
    i32 88, label %8
    i32 89, label %8
    i32 90, label %8
    i32 32, label %9
    i32 9, label %9
    i32 10, label %9
  ], !dbg !71

6:                                                ; preds = %1, %1, %1, %1, %1, %1, %1, %1, %1, %1
  store ptr @.str, ptr %2, align 8, !dbg !72
  br label %11, !dbg !72

7:                                                ; preds = %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1
  store ptr @.str.1, ptr %2, align 8, !dbg !74
  br label %11, !dbg !74

8:                                                ; preds = %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1
  store ptr @.str.2, ptr %2, align 8, !dbg !75
  br label %11, !dbg !75

9:                                                ; preds = %1, %1, %1
  store ptr @.str.3, ptr %2, align 8, !dbg !76
  br label %11, !dbg !76

10:                                               ; preds = %1
  store ptr @.str.4, ptr %2, align 8, !dbg !77
  br label %11, !dbg !77

11:                                               ; preds = %10, %9, %8, %7, %6
  %12 = load ptr, ptr %2, align 8, !dbg !78
  ret ptr %12, !dbg !78
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!15}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/function/src/control/switches.c", directory: ".", checksumkind: CSK_MD5, checksum: "69c896d619b0a9d349989d9321c22eb1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!15 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !16, splitDebugInlining: false, nameTableKind: None)
!16 = !{!0, !7, !9, !11, !13}
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "dense", scope: !2, file: !2, line: 1, type: !25, scopeLine: 1, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !15, retainedNodes: !28)
!25 = !DISubroutineType(types: !26)
!26 = !{!27, !27}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !{}
!29 = !DILocalVariable(name: "x", arg: 1, scope: !24, file: !2, line: 1, type: !27)
!30 = !DILocation(line: 1, column: 15, scope: !24)
!31 = !DILocation(line: 2, column: 11, scope: !24)
!32 = !DILocation(line: 2, column: 3, scope: !24)
!33 = !DILocation(line: 2, column: 24, scope: !34)
!34 = distinct !DILexicalBlock(scope: !24, file: !2, line: 2, column: 14)
!35 = !DILocation(line: 2, column: 43, scope: !34)
!36 = !DILocation(line: 2, column: 62, scope: !34)
!37 = !DILocation(line: 2, column: 81, scope: !34)
!38 = !DILocation(line: 2, column: 100, scope: !34)
!39 = !DILocation(line: 3, column: 24, scope: !34)
!40 = !DILocation(line: 3, column: 43, scope: !34)
!41 = !DILocation(line: 3, column: 62, scope: !34)
!42 = !DILocation(line: 3, column: 81, scope: !34)
!43 = !DILocation(line: 3, column: 101, scope: !34)
!44 = !DILocation(line: 4, column: 1, scope: !24)
!45 = distinct !DISubprogram(name: "sparse", scope: !2, file: !2, line: 5, type: !46, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !15, retainedNodes: !28)
!46 = !DISubroutineType(types: !47)
!47 = !{!27, !48}
!48 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!49 = !DILocalVariable(name: "x", arg: 1, scope: !45, file: !2, line: 5, type: !48)
!50 = !DILocation(line: 5, column: 17, scope: !45)
!51 = !DILocation(line: 6, column: 11, scope: !45)
!52 = !DILocation(line: 6, column: 3, scope: !45)
!53 = !DILocation(line: 6, column: 35, scope: !54)
!54 = distinct !DILexicalBlock(scope: !45, file: !2, line: 6, column: 14)
!55 = !DILocation(line: 6, column: 54, scope: !54)
!56 = !DILocation(line: 6, column: 74, scope: !54)
!57 = !DILocation(line: 6, column: 94, scope: !54)
!58 = !DILocation(line: 6, column: 115, scope: !54)
!59 = !DILocation(line: 7, column: 31, scope: !54)
!60 = !DILocation(line: 7, column: 50, scope: !54)
!61 = !DILocation(line: 8, column: 1, scope: !45)
!62 = distinct !DISubprogram(name: "ranges", scope: !2, file: !2, line: 9, type: !63, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !15, retainedNodes: !28)
!63 = !DISubroutineType(types: !64)
!64 = !{!65, !67}
!65 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !66, size: 64)
!66 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!67 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!68 = !DILocalVariable(name: "c", arg: 1, scope: !62, file: !2, line: 9, type: !67)
!69 = !DILocation(line: 9, column: 34, scope: !62)
!70 = !DILocation(line: 10, column: 11, scope: !62)
!71 = !DILocation(line: 10, column: 3, scope: !62)
!72 = !DILocation(line: 10, column: 34, scope: !73)
!73 = distinct !DILexicalBlock(scope: !62, file: !2, line: 10, column: 14)
!74 = !DILocation(line: 10, column: 68, scope: !73)
!75 = !DILocation(line: 10, column: 102, scope: !73)
!76 = !DILocation(line: 11, column: 48, scope: !73)
!77 = !DILocation(line: 11, column: 73, scope: !73)
!78 = !DILocation(line: 12, column: 1, scope: !62)
