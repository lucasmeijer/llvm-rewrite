; @source: tests/e2e/src/intrinsics/rotates_minmax.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/rotates_minmax.c'
source_filename = "tests/e2e/src/intrinsics/rotates_minmax.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"%08x \00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [7 x i8] c"%d %u\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !28 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
  store i32 305419896, ptr %2, align 4, !dbg !34
    #dbg_declare(ptr %3, !35, !DIExpression(), !37)
  store i32 1, ptr %3, align 4, !dbg !37
  br label %7, !dbg !38

7:                                                ; preds = %15, %0
  %8 = load i32, ptr %3, align 4, !dbg !39
  %9 = icmp slt i32 %8, 32, !dbg !41
  br i1 %9, label %10, label %18, !dbg !42

10:                                               ; preds = %7
  %11 = load i32, ptr %2, align 4, !dbg !43
  %12 = load i32, ptr %3, align 4, !dbg !44
  %13 = call i32 @rotl(i32 noundef %11, i32 noundef %12), !dbg !45
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %13), !dbg !46
  br label %15, !dbg !46

15:                                               ; preds = %10
  %16 = load i32, ptr %3, align 4, !dbg !47
  %17 = add nsw i32 %16, 5, !dbg !47
  store i32 %17, ptr %3, align 4, !dbg !47
  br label %7, !dbg !48, !llvm.loop !49

18:                                               ; preds = %7
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !52
    #dbg_declare(ptr %4, !53, !DIExpression(), !54)
  store i32 1000, ptr %4, align 4, !dbg !54
    #dbg_declare(ptr %5, !55, !DIExpression(), !56)
  store i32 0, ptr %5, align 4, !dbg !56
    #dbg_declare(ptr %6, !57, !DIExpression(), !59)
  store i32 -50, ptr %6, align 4, !dbg !59
  br label %20, !dbg !60

20:                                               ; preds = %34, %18
  %21 = load i32, ptr %6, align 4, !dbg !61
  %22 = icmp slt i32 %21, 50, !dbg !63
  br i1 %22, label %23, label %37, !dbg !64

23:                                               ; preds = %20
  %24 = load i32, ptr %4, align 4, !dbg !65
  %25 = load i32, ptr %6, align 4, !dbg !67
  %26 = load i32, ptr %6, align 4, !dbg !68
  %27 = mul nsw i32 %25, %26, !dbg !69
  %28 = sub nsw i32 %27, 40, !dbg !70
  %29 = call i32 @imin(i32 noundef %24, i32 noundef %28), !dbg !71
  store i32 %29, ptr %4, align 4, !dbg !72
  %30 = load i32, ptr %5, align 4, !dbg !73
  %31 = load i32, ptr %6, align 4, !dbg !74
  %32 = mul nsw i32 %31, 31, !dbg !75
  %33 = call i32 @umax(i32 noundef %30, i32 noundef %32), !dbg !76
  store i32 %33, ptr %5, align 4, !dbg !77
  br label %34, !dbg !78

34:                                               ; preds = %23
  %35 = load i32, ptr %6, align 4, !dbg !79
  %36 = add nsw i32 %35, 7, !dbg !79
  store i32 %36, ptr %6, align 4, !dbg !79
  br label %20, !dbg !80, !llvm.loop !81

37:                                               ; preds = %20
  %38 = load i32, ptr %4, align 4, !dbg !83
  %39 = load i32, ptr %5, align 4, !dbg !84
  %40 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %38, i32 noundef %39), !dbg !85
  ret i32 0, !dbg !86
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @rotl(i32 noundef %0, i32 noundef %1) #0 !dbg !87 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !90, !DIExpression(), !91)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !92, !DIExpression(), !93)
  %5 = load i32, ptr %3, align 4, !dbg !94
  %6 = load i32, ptr %4, align 4, !dbg !95
  %7 = shl i32 %5, %6, !dbg !96
  %8 = load i32, ptr %3, align 4, !dbg !97
  %9 = load i32, ptr %4, align 4, !dbg !98
  %10 = sub nsw i32 32, %9, !dbg !99
  %11 = and i32 %10, 31, !dbg !100
  %12 = lshr i32 %8, %11, !dbg !101
  %13 = or i32 %7, %12, !dbg !102
  ret i32 %13, !dbg !103
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @imin(i32 noundef %0, i32 noundef %1) #0 !dbg !104 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !107, !DIExpression(), !108)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !109, !DIExpression(), !110)
  %5 = load i32, ptr %3, align 4, !dbg !111
  %6 = load i32, ptr %4, align 4, !dbg !112
  %7 = icmp slt i32 %5, %6, !dbg !113
  br i1 %7, label %8, label %10, !dbg !111

8:                                                ; preds = %2
  %9 = load i32, ptr %3, align 4, !dbg !114
  br label %12, !dbg !111

10:                                               ; preds = %2
  %11 = load i32, ptr %4, align 4, !dbg !115
  br label %12, !dbg !111

12:                                               ; preds = %10, %8
  %13 = phi i32 [ %9, %8 ], [ %11, %10 ], !dbg !111
  ret i32 %13, !dbg !116
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @umax(i32 noundef %0, i32 noundef %1) #0 !dbg !117 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !120, !DIExpression(), !121)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !122, !DIExpression(), !123)
  %5 = load i32, ptr %3, align 4, !dbg !124
  %6 = load i32, ptr %4, align 4, !dbg !125
  %7 = icmp ugt i32 %5, %6, !dbg !126
  br i1 %7, label %8, label %10, !dbg !124

8:                                                ; preds = %2
  %9 = load i32, ptr %3, align 4, !dbg !127
  br label %12, !dbg !124

10:                                               ; preds = %2
  %11 = load i32, ptr %4, align 4, !dbg !128
  br label %12, !dbg !124

12:                                               ; preds = %10, %8
  %13 = phi i32 [ %9, %8 ], [ %11, %10 ], !dbg !124
  ret i32 %13, !dbg !129
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!21, !22, !23, !24, !25, !26}
!llvm.ident = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/rotates_minmax.c", directory: ".", checksumkind: CSK_MD5, checksum: "f4933f18def324c8701e8bb3f0149c90")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 2)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !18, globals: !20, splitDebugInlining: false, nameTableKind: None)
!18 = !{!19}
!19 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!20 = !{!0, !7, !12}
!21 = !{i32 7, !"Dwarf Version", i32 5}
!22 = !{i32 2, !"Debug Info Version", i32 3}
!23 = !{i32 8, !"PIC Level", i32 2}
!24 = !{i32 7, !"PIE Level", i32 2}
!25 = !{i32 7, !"uwtable", i32 2}
!26 = !{i32 7, !"frame-pointer", i32 2}
!27 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!28 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !29, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !32)
!29 = !DISubroutineType(types: !30)
!30 = !{!31}
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !{}
!33 = !DILocalVariable(name: "x", scope: !28, file: !2, line: 6, type: !19)
!34 = !DILocation(line: 6, column: 12, scope: !28)
!35 = !DILocalVariable(name: "k", scope: !36, file: !2, line: 7, type: !31)
!36 = distinct !DILexicalBlock(scope: !28, file: !2, line: 7, column: 3)
!37 = !DILocation(line: 7, column: 12, scope: !36)
!38 = !DILocation(line: 7, column: 8, scope: !36)
!39 = !DILocation(line: 7, column: 19, scope: !40)
!40 = distinct !DILexicalBlock(scope: !36, file: !2, line: 7, column: 3)
!41 = !DILocation(line: 7, column: 21, scope: !40)
!42 = !DILocation(line: 7, column: 3, scope: !36)
!43 = !DILocation(line: 7, column: 56, scope: !40)
!44 = !DILocation(line: 7, column: 59, scope: !40)
!45 = !DILocation(line: 7, column: 51, scope: !40)
!46 = !DILocation(line: 7, column: 35, scope: !40)
!47 = !DILocation(line: 7, column: 29, scope: !40)
!48 = !DILocation(line: 7, column: 3, scope: !40)
!49 = distinct !{!49, !42, !50, !51}
!50 = !DILocation(line: 7, column: 61, scope: !36)
!51 = !{!"llvm.loop.mustprogress"}
!52 = !DILocation(line: 8, column: 3, scope: !28)
!53 = !DILocalVariable(name: "m", scope: !28, file: !2, line: 9, type: !31)
!54 = !DILocation(line: 9, column: 7, scope: !28)
!55 = !DILocalVariable(name: "M", scope: !28, file: !2, line: 9, type: !19)
!56 = !DILocation(line: 9, column: 26, scope: !28)
!57 = !DILocalVariable(name: "i", scope: !58, file: !2, line: 10, type: !31)
!58 = distinct !DILexicalBlock(scope: !28, file: !2, line: 10, column: 3)
!59 = !DILocation(line: 10, column: 12, scope: !58)
!60 = !DILocation(line: 10, column: 8, scope: !58)
!61 = !DILocation(line: 10, column: 21, scope: !62)
!62 = distinct !DILexicalBlock(scope: !58, file: !2, line: 10, column: 3)
!63 = !DILocation(line: 10, column: 23, scope: !62)
!64 = !DILocation(line: 10, column: 3, scope: !58)
!65 = !DILocation(line: 10, column: 48, scope: !66)
!66 = distinct !DILexicalBlock(scope: !62, file: !2, line: 10, column: 37)
!67 = !DILocation(line: 10, column: 51, scope: !66)
!68 = !DILocation(line: 10, column: 55, scope: !66)
!69 = !DILocation(line: 10, column: 53, scope: !66)
!70 = !DILocation(line: 10, column: 57, scope: !66)
!71 = !DILocation(line: 10, column: 43, scope: !66)
!72 = !DILocation(line: 10, column: 41, scope: !66)
!73 = !DILocation(line: 10, column: 73, scope: !66)
!74 = !DILocation(line: 10, column: 87, scope: !66)
!75 = !DILocation(line: 10, column: 89, scope: !66)
!76 = !DILocation(line: 10, column: 68, scope: !66)
!77 = !DILocation(line: 10, column: 66, scope: !66)
!78 = !DILocation(line: 10, column: 97, scope: !66)
!79 = !DILocation(line: 10, column: 31, scope: !62)
!80 = !DILocation(line: 10, column: 3, scope: !62)
!81 = distinct !{!81, !64, !82, !51}
!82 = !DILocation(line: 10, column: 97, scope: !58)
!83 = !DILocation(line: 11, column: 21, scope: !28)
!84 = !DILocation(line: 11, column: 24, scope: !28)
!85 = !DILocation(line: 11, column: 3, scope: !28)
!86 = !DILocation(line: 12, column: 3, scope: !28)
!87 = distinct !DISubprogram(name: "rotl", scope: !2, file: !2, line: 2, type: !88, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !17, retainedNodes: !32)
!88 = !DISubroutineType(types: !89)
!89 = !{!19, !19, !31}
!90 = !DILocalVariable(name: "x", arg: 1, scope: !87, file: !2, line: 2, type: !19)
!91 = !DILocation(line: 2, column: 31, scope: !87)
!92 = !DILocalVariable(name: "k", arg: 2, scope: !87, file: !2, line: 2, type: !31)
!93 = !DILocation(line: 2, column: 38, scope: !87)
!94 = !DILocation(line: 2, column: 51, scope: !87)
!95 = !DILocation(line: 2, column: 56, scope: !87)
!96 = !DILocation(line: 2, column: 53, scope: !87)
!97 = !DILocation(line: 2, column: 62, scope: !87)
!98 = !DILocation(line: 2, column: 74, scope: !87)
!99 = !DILocation(line: 2, column: 72, scope: !87)
!100 = !DILocation(line: 2, column: 77, scope: !87)
!101 = !DILocation(line: 2, column: 64, scope: !87)
!102 = !DILocation(line: 2, column: 59, scope: !87)
!103 = !DILocation(line: 2, column: 43, scope: !87)
!104 = distinct !DISubprogram(name: "imin", scope: !2, file: !2, line: 3, type: !105, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !17, retainedNodes: !32)
!105 = !DISubroutineType(types: !106)
!106 = !{!31, !31, !31}
!107 = !DILocalVariable(name: "a", arg: 1, scope: !104, file: !2, line: 3, type: !31)
!108 = !DILocation(line: 3, column: 21, scope: !104)
!109 = !DILocalVariable(name: "b", arg: 2, scope: !104, file: !2, line: 3, type: !31)
!110 = !DILocation(line: 3, column: 28, scope: !104)
!111 = !DILocation(line: 3, column: 40, scope: !104)
!112 = !DILocation(line: 3, column: 44, scope: !104)
!113 = !DILocation(line: 3, column: 42, scope: !104)
!114 = !DILocation(line: 3, column: 48, scope: !104)
!115 = !DILocation(line: 3, column: 52, scope: !104)
!116 = !DILocation(line: 3, column: 33, scope: !104)
!117 = distinct !DISubprogram(name: "umax", scope: !2, file: !2, line: 4, type: !118, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !17, retainedNodes: !32)
!118 = !DISubroutineType(types: !119)
!119 = !{!19, !19, !19}
!120 = !DILocalVariable(name: "a", arg: 1, scope: !117, file: !2, line: 4, type: !19)
!121 = !DILocation(line: 4, column: 31, scope: !117)
!122 = !DILocalVariable(name: "b", arg: 2, scope: !117, file: !2, line: 4, type: !19)
!123 = !DILocation(line: 4, column: 43, scope: !117)
!124 = !DILocation(line: 4, column: 55, scope: !117)
!125 = !DILocation(line: 4, column: 59, scope: !117)
!126 = !DILocation(line: 4, column: 57, scope: !117)
!127 = !DILocation(line: 4, column: 63, scope: !117)
!128 = !DILocation(line: 4, column: 67, scope: !117)
!129 = !DILocation(line: 4, column: 48, scope: !117)
