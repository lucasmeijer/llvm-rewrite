; @source: tests/function/src/control/switches.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/control/switches.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/control/switches.c'
source_filename = "tests/function/src/control/switches.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"digit\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"lower\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [6 x i8] c"upper\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [6 x i8] c"space\00", align 1, !dbg !11
@.str.4 = private unnamed_addr constant [6 x i8] c"other\00", align 1, !dbg !13

; Function Attrs: nounwind uwtable
define dso_local i32 @dense(i32 noundef %0) #0 !dbg !28 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !34
    #dbg_declare(ptr %3, !33, !DIExpression(), !35)
  %4 = load i32, ptr %3, align 4, !dbg !36, !tbaa !34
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
  ], !dbg !37

5:                                                ; preds = %1
  store i32 10, ptr %2, align 4, !dbg !38
  br label %15, !dbg !38

6:                                                ; preds = %1
  store i32 11, ptr %2, align 4, !dbg !40
  br label %15, !dbg !40

7:                                                ; preds = %1
  store i32 13, ptr %2, align 4, !dbg !41
  br label %15, !dbg !41

8:                                                ; preds = %1
  store i32 17, ptr %2, align 4, !dbg !42
  br label %15, !dbg !42

9:                                                ; preds = %1
  store i32 19, ptr %2, align 4, !dbg !43
  br label %15, !dbg !43

10:                                               ; preds = %1
  store i32 23, ptr %2, align 4, !dbg !44
  br label %15, !dbg !44

11:                                               ; preds = %1
  store i32 29, ptr %2, align 4, !dbg !45
  br label %15, !dbg !45

12:                                               ; preds = %1
  store i32 31, ptr %2, align 4, !dbg !46
  br label %15, !dbg !46

13:                                               ; preds = %1
  store i32 37, ptr %2, align 4, !dbg !47
  br label %15, !dbg !47

14:                                               ; preds = %1
  store i32 -1, ptr %2, align 4, !dbg !48
  br label %15, !dbg !48

15:                                               ; preds = %14, %13, %12, %11, %10, %9, %8, %7, %6, %5
  %16 = load i32, ptr %2, align 4, !dbg !49
  ret i32 %16, !dbg !50
}

; Function Attrs: nounwind uwtable
define dso_local i32 @sparse(i64 noundef %0) #0 !dbg !51 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !57
    #dbg_declare(ptr %3, !56, !DIExpression(), !59)
  %4 = load i64, ptr %3, align 8, !dbg !60, !tbaa !57
  switch i64 %4, label %11 [
    i64 -5000000000, label %5
    i64 -1, label %6
    i64 100, label %7
    i64 101, label %8
    i64 4096, label %9
    i64 1099511627776, label %10
  ], !dbg !61

5:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !62
  br label %12, !dbg !62

6:                                                ; preds = %1
  store i32 2, ptr %2, align 4, !dbg !64
  br label %12, !dbg !64

7:                                                ; preds = %1
  store i32 3, ptr %2, align 4, !dbg !65
  br label %12, !dbg !65

8:                                                ; preds = %1
  store i32 4, ptr %2, align 4, !dbg !66
  br label %12, !dbg !66

9:                                                ; preds = %1
  store i32 5, ptr %2, align 4, !dbg !67
  br label %12, !dbg !67

10:                                               ; preds = %1
  store i32 6, ptr %2, align 4, !dbg !68
  br label %12, !dbg !68

11:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !69
  br label %12, !dbg !69

12:                                               ; preds = %11, %10, %9, %8, %7, %6, %5
  %13 = load i32, ptr %2, align 4, !dbg !70
  ret i32 %13, !dbg !71
}

; Function Attrs: nounwind uwtable
define dso_local ptr @ranges(i8 noundef zeroext %0) #0 !dbg !72 {
  %2 = alloca ptr, align 8
  %3 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !80
    #dbg_declare(ptr %3, !79, !DIExpression(), !81)
  %4 = load i8, ptr %3, align 1, !dbg !82, !tbaa !80
  %5 = zext i8 %4 to i32, !dbg !83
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
  ], !dbg !84

6:                                                ; preds = %1, %1, %1, %1, %1, %1, %1, %1, %1, %1
  store ptr @.str, ptr %2, align 8, !dbg !85
  br label %11, !dbg !85

7:                                                ; preds = %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1
  store ptr @.str.1, ptr %2, align 8, !dbg !87
  br label %11, !dbg !87

8:                                                ; preds = %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1, %1
  store ptr @.str.2, ptr %2, align 8, !dbg !88
  br label %11, !dbg !88

9:                                                ; preds = %1, %1, %1
  store ptr @.str.3, ptr %2, align 8, !dbg !89
  br label %11, !dbg !89

10:                                               ; preds = %1
  store ptr @.str.4, ptr %2, align 8, !dbg !90
  br label %11, !dbg !90

11:                                               ; preds = %10, %9, %8, %7, %6
  %12 = load ptr, ptr %2, align 8, !dbg !91
  ret ptr %12, !dbg !92
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!15}
!llvm.module.flags = !{!17, !18, !19, !20, !21}
!llvm.ident = !{!22}
!llvm.errno.tbaa = !{!23}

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
!15 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !16, splitDebugInlining: false, nameTableKind: None)
!16 = !{!0, !7, !9, !11, !13}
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
!28 = distinct !DISubprogram(name: "dense", scope: !2, file: !2, line: 1, type: !29, scopeLine: 1, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !15, retainedNodes: !32, keyInstructions: true)
!29 = !DISubroutineType(types: !30)
!30 = !{!31, !31}
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !{!33}
!33 = !DILocalVariable(name: "x", arg: 1, scope: !28, file: !2, line: 1, type: !31)
!34 = !{!25, !25, i64 0}
!35 = !DILocation(line: 1, column: 15, scope: !28)
!36 = !DILocation(line: 2, column: 11, scope: !28, atomGroup: 1, atomRank: 2)
!37 = !DILocation(line: 2, column: 3, scope: !28, atomGroup: 1, atomRank: 1)
!38 = !DILocation(line: 2, column: 24, scope: !39, atomGroup: 2, atomRank: 1)
!39 = distinct !DILexicalBlock(scope: !28, file: !2, line: 2, column: 14)
!40 = !DILocation(line: 2, column: 43, scope: !39, atomGroup: 3, atomRank: 1)
!41 = !DILocation(line: 2, column: 62, scope: !39, atomGroup: 4, atomRank: 1)
!42 = !DILocation(line: 2, column: 81, scope: !39, atomGroup: 5, atomRank: 1)
!43 = !DILocation(line: 2, column: 100, scope: !39, atomGroup: 6, atomRank: 1)
!44 = !DILocation(line: 3, column: 24, scope: !39, atomGroup: 7, atomRank: 1)
!45 = !DILocation(line: 3, column: 43, scope: !39, atomGroup: 8, atomRank: 1)
!46 = !DILocation(line: 3, column: 62, scope: !39, atomGroup: 9, atomRank: 1)
!47 = !DILocation(line: 3, column: 81, scope: !39, atomGroup: 10, atomRank: 1)
!48 = !DILocation(line: 3, column: 101, scope: !39, atomGroup: 11, atomRank: 1)
!49 = !DILocation(line: 4, column: 1, scope: !28, atomGroup: 12, atomRank: 2)
!50 = !DILocation(line: 4, column: 1, scope: !28, atomGroup: 12, atomRank: 1)
!51 = distinct !DISubprogram(name: "sparse", scope: !2, file: !2, line: 5, type: !52, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !15, retainedNodes: !55, keyInstructions: true)
!52 = !DISubroutineType(types: !53)
!53 = !{!31, !54}
!54 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!55 = !{!56}
!56 = !DILocalVariable(name: "x", arg: 1, scope: !51, file: !2, line: 5, type: !54)
!57 = !{!58, !58, i64 0}
!58 = !{!"long", !26, i64 0}
!59 = !DILocation(line: 5, column: 17, scope: !51)
!60 = !DILocation(line: 6, column: 11, scope: !51, atomGroup: 1, atomRank: 2)
!61 = !DILocation(line: 6, column: 3, scope: !51, atomGroup: 1, atomRank: 1)
!62 = !DILocation(line: 6, column: 35, scope: !63, atomGroup: 2, atomRank: 1)
!63 = distinct !DILexicalBlock(scope: !51, file: !2, line: 6, column: 14)
!64 = !DILocation(line: 6, column: 54, scope: !63, atomGroup: 3, atomRank: 1)
!65 = !DILocation(line: 6, column: 74, scope: !63, atomGroup: 4, atomRank: 1)
!66 = !DILocation(line: 6, column: 94, scope: !63, atomGroup: 5, atomRank: 1)
!67 = !DILocation(line: 6, column: 115, scope: !63, atomGroup: 6, atomRank: 1)
!68 = !DILocation(line: 7, column: 31, scope: !63, atomGroup: 7, atomRank: 1)
!69 = !DILocation(line: 7, column: 50, scope: !63, atomGroup: 8, atomRank: 1)
!70 = !DILocation(line: 8, column: 1, scope: !51, atomGroup: 9, atomRank: 2)
!71 = !DILocation(line: 8, column: 1, scope: !51, atomGroup: 9, atomRank: 1)
!72 = distinct !DISubprogram(name: "ranges", scope: !2, file: !2, line: 9, type: !73, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !15, retainedNodes: !78, keyInstructions: true)
!73 = !DISubroutineType(types: !74)
!74 = !{!75, !77}
!75 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !76, size: 64)
!76 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!77 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!78 = !{!79}
!79 = !DILocalVariable(name: "c", arg: 1, scope: !72, file: !2, line: 9, type: !77)
!80 = !{!26, !26, i64 0}
!81 = !DILocation(line: 9, column: 34, scope: !72)
!82 = !DILocation(line: 10, column: 11, scope: !72, atomGroup: 1, atomRank: 3)
!83 = !DILocation(line: 10, column: 11, scope: !72, atomGroup: 1, atomRank: 2)
!84 = !DILocation(line: 10, column: 3, scope: !72, atomGroup: 1, atomRank: 1)
!85 = !DILocation(line: 10, column: 34, scope: !86, atomGroup: 2, atomRank: 1)
!86 = distinct !DILexicalBlock(scope: !72, file: !2, line: 10, column: 14)
!87 = !DILocation(line: 10, column: 68, scope: !86, atomGroup: 3, atomRank: 1)
!88 = !DILocation(line: 10, column: 102, scope: !86, atomGroup: 4, atomRank: 1)
!89 = !DILocation(line: 11, column: 48, scope: !86, atomGroup: 5, atomRank: 1)
!90 = !DILocation(line: 11, column: 73, scope: !86, atomGroup: 6, atomRank: 1)
!91 = !DILocation(line: 12, column: 1, scope: !72, atomGroup: 7, atomRank: 2)
!92 = !DILocation(line: 12, column: 1, scope: !72, atomGroup: 7, atomRank: 1)
