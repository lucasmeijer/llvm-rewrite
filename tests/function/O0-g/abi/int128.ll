; @source: tests/function/src/abi/int128.c
; @llc: -O0
; @driver: tests/function/src/abi/int128.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/int128.c'
source_filename = "tests/function/src/abi/int128.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @add3(i128 noundef %0, i128 noundef %1, i128 noundef %2) #0 !dbg !13 {
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  %6 = alloca i128, align 16
  store i128 %0, ptr %4, align 16
    #dbg_declare(ptr %4, !19, !DIExpression(), !20)
  store i128 %1, ptr %5, align 16
    #dbg_declare(ptr %5, !21, !DIExpression(), !22)
  store i128 %2, ptr %6, align 16
    #dbg_declare(ptr %6, !23, !DIExpression(), !24)
  %7 = load i128, ptr %4, align 16, !dbg !25
  %8 = load i128, ptr %5, align 16, !dbg !26
  %9 = add nsw i128 %7, %8, !dbg !27
  %10 = load i128, ptr %6, align 16, !dbg !28
  %11 = add nsw i128 %9, %10, !dbg !29
  ret i128 %11, !dbg !30
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @mul_wide(i64 noundef %0, i64 noundef %1) #0 !dbg !31 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !35, !DIExpression(), !36)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !37, !DIExpression(), !38)
  %5 = load i64, ptr %3, align 8, !dbg !39
  %6 = zext i64 %5 to i128, !dbg !40
  %7 = load i64, ptr %4, align 8, !dbg !41
  %8 = zext i64 %7 to i128, !dbg !41
  %9 = mul i128 %6, %8, !dbg !42
  ret i128 %9, !dbg !43
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @neg128(i128 noundef %0) #0 !dbg !44 {
  %2 = alloca i128, align 16
  store i128 %0, ptr %2, align 16
    #dbg_declare(ptr %2, !47, !DIExpression(), !48)
  %3 = load i128, ptr %2, align 16, !dbg !49
  %4 = sub nsw i128 0, %3, !dbg !50
  ret i128 %4, !dbg !51
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @after5(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i128 noundef %5, i64 noundef %6) #0 !dbg !52 {
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i128, align 16
  %14 = alloca i64, align 8
  store i64 %0, ptr %8, align 8
    #dbg_declare(ptr %8, !55, !DIExpression(), !56)
  store i64 %1, ptr %9, align 8
    #dbg_declare(ptr %9, !57, !DIExpression(), !58)
  store i64 %2, ptr %10, align 8
    #dbg_declare(ptr %10, !59, !DIExpression(), !60)
  store i64 %3, ptr %11, align 8
    #dbg_declare(ptr %11, !61, !DIExpression(), !62)
  store i64 %4, ptr %12, align 8
    #dbg_declare(ptr %12, !63, !DIExpression(), !64)
  store i128 %5, ptr %13, align 16
    #dbg_declare(ptr %13, !65, !DIExpression(), !66)
  store i64 %6, ptr %14, align 8
    #dbg_declare(ptr %14, !67, !DIExpression(), !68)
  %15 = load i64, ptr %8, align 8, !dbg !69
  %16 = load i64, ptr %9, align 8, !dbg !70
  %17 = add nsw i64 %15, %16, !dbg !71
  %18 = load i64, ptr %10, align 8, !dbg !72
  %19 = add nsw i64 %17, %18, !dbg !73
  %20 = load i64, ptr %11, align 8, !dbg !74
  %21 = add nsw i64 %19, %20, !dbg !75
  %22 = load i64, ptr %12, align 8, !dbg !76
  %23 = add nsw i64 %21, %22, !dbg !77
  %24 = load i128, ptr %13, align 16, !dbg !78
  %25 = trunc i128 %24 to i64, !dbg !79
  %26 = add nsw i64 %23, %25, !dbg !80
  %27 = load i128, ptr %13, align 16, !dbg !81
  %28 = ashr i128 %27, 64, !dbg !82
  %29 = trunc i128 %28 to i64, !dbg !83
  %30 = add nsw i64 %26, %29, !dbg !84
  %31 = load i64, ptr %14, align 8, !dbg !85
  %32 = add nsw i64 %30, %31, !dbg !86
  ret i64 %32, !dbg !87
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @after4(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i128 noundef %4, i64 noundef %5) #0 !dbg !88 {
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i128, align 16
  %12 = alloca i64, align 8
  store i64 %0, ptr %7, align 8
    #dbg_declare(ptr %7, !91, !DIExpression(), !92)
  store i64 %1, ptr %8, align 8
    #dbg_declare(ptr %8, !93, !DIExpression(), !94)
  store i64 %2, ptr %9, align 8
    #dbg_declare(ptr %9, !95, !DIExpression(), !96)
  store i64 %3, ptr %10, align 8
    #dbg_declare(ptr %10, !97, !DIExpression(), !98)
  store i128 %4, ptr %11, align 16
    #dbg_declare(ptr %11, !99, !DIExpression(), !100)
  store i64 %5, ptr %12, align 8
    #dbg_declare(ptr %12, !101, !DIExpression(), !102)
  %13 = load i64, ptr %7, align 8, !dbg !103
  %14 = load i64, ptr %8, align 8, !dbg !104
  %15 = add nsw i64 %13, %14, !dbg !105
  %16 = load i64, ptr %9, align 8, !dbg !106
  %17 = add nsw i64 %15, %16, !dbg !107
  %18 = load i64, ptr %10, align 8, !dbg !108
  %19 = add nsw i64 %17, %18, !dbg !109
  %20 = load i128, ptr %11, align 16, !dbg !110
  %21 = trunc i128 %20 to i64, !dbg !111
  %22 = add nsw i64 %19, %21, !dbg !112
  %23 = load i128, ptr %11, align 16, !dbg !113
  %24 = ashr i128 %23, 64, !dbg !114
  %25 = trunc i128 %24 to i64, !dbg !115
  %26 = sub nsw i64 %22, %25, !dbg !116
  %27 = load i64, ptr %12, align 8, !dbg !117
  %28 = add nsw i64 %26, %27, !dbg !118
  ret i64 %28, !dbg !119
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @pick(i32 noundef %0, i128 noundef %1, i128 noundef %2, i128 noundef %3, i128 noundef %4) #0 !dbg !120 {
  %6 = alloca i32, align 4
  %7 = alloca i128, align 16
  %8 = alloca i128, align 16
  %9 = alloca i128, align 16
  %10 = alloca i128, align 16
  store i32 %0, ptr %6, align 4
    #dbg_declare(ptr %6, !124, !DIExpression(), !125)
  store i128 %1, ptr %7, align 16
    #dbg_declare(ptr %7, !126, !DIExpression(), !127)
  store i128 %2, ptr %8, align 16
    #dbg_declare(ptr %8, !128, !DIExpression(), !129)
  store i128 %3, ptr %9, align 16
    #dbg_declare(ptr %9, !130, !DIExpression(), !131)
  store i128 %4, ptr %10, align 16
    #dbg_declare(ptr %10, !132, !DIExpression(), !133)
  %11 = load i32, ptr %6, align 4, !dbg !134
  %12 = icmp eq i32 %11, 0, !dbg !135
  br i1 %12, label %13, label %15, !dbg !134

13:                                               ; preds = %5
  %14 = load i128, ptr %7, align 16, !dbg !136
  br label %31, !dbg !134

15:                                               ; preds = %5
  %16 = load i32, ptr %6, align 4, !dbg !137
  %17 = icmp eq i32 %16, 1, !dbg !138
  br i1 %17, label %18, label %20, !dbg !137

18:                                               ; preds = %15
  %19 = load i128, ptr %8, align 16, !dbg !139
  br label %29, !dbg !137

20:                                               ; preds = %15
  %21 = load i32, ptr %6, align 4, !dbg !140
  %22 = icmp eq i32 %21, 2, !dbg !141
  br i1 %22, label %23, label %25, !dbg !140

23:                                               ; preds = %20
  %24 = load i128, ptr %9, align 16, !dbg !142
  br label %27, !dbg !140

25:                                               ; preds = %20
  %26 = load i128, ptr %10, align 16, !dbg !143
  br label %27, !dbg !140

27:                                               ; preds = %25, %23
  %28 = phi i128 [ %24, %23 ], [ %26, %25 ], !dbg !140
  br label %29, !dbg !137

29:                                               ; preds = %27, %18
  %30 = phi i128 [ %19, %18 ], [ %28, %27 ], !dbg !137
  br label %31, !dbg !134

31:                                               ; preds = %29, %13
  %32 = phi i128 [ %14, %13 ], [ %30, %29 ], !dbg !134
  ret i128 %32, !dbg !144
}

; Function Attrs: noinline nounwind uwtable
define dso_local i128 @call_back(ptr noundef %0, i128 noundef %1) #0 !dbg !145 {
  %3 = alloca ptr, align 8
  %4 = alloca i128, align 16
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !151, !DIExpression(), !152)
  store i128 %1, ptr %4, align 16
    #dbg_declare(ptr %4, !153, !DIExpression(), !154)
  %5 = load ptr, ptr %3, align 8, !dbg !155
  %6 = load i128, ptr %4, align 16, !dbg !156
  %7 = call i128 %5(i128 noundef %6, i64 noundef 3), !dbg !155
  %8 = load ptr, ptr %3, align 8, !dbg !157
  %9 = load i128, ptr %4, align 16, !dbg !158
  %10 = add nsw i128 %9, 1, !dbg !159
  %11 = call i128 %8(i128 noundef %10, i64 noundef -2), !dbg !157
  %12 = add nsw i128 %7, %11, !dbg !160
  ret i128 %12, !dbg !161
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!6, !7, !8, !9, !10, !11}
!llvm.ident = !{!12}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/int128.c", directory: ".", checksumkind: CSK_MD5, checksum: "2728d960f82fa137dcaa2632efa2fec4")
!2 = !{!3, !5}
!3 = !DIDerivedType(tag: DW_TAG_typedef, name: "u128", file: !1, line: 2, baseType: !4)
!4 = !DIBasicType(name: "unsigned __int128", size: 128, encoding: DW_ATE_unsigned)
!5 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!6 = !{i32 7, !"Dwarf Version", i32 5}
!7 = !{i32 2, !"Debug Info Version", i32 3}
!8 = !{i32 8, !"PIC Level", i32 2}
!9 = !{i32 7, !"PIE Level", i32 2}
!10 = !{i32 7, !"uwtable", i32 2}
!11 = !{i32 7, !"frame-pointer", i32 2}
!12 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!13 = distinct !DISubprogram(name: "add3", scope: !1, file: !1, line: 3, type: !14, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16, !16, !16}
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "i128", file: !1, line: 1, baseType: !17)
!17 = !DIBasicType(name: "__int128", size: 128, encoding: DW_ATE_signed)
!18 = !{}
!19 = !DILocalVariable(name: "a", arg: 1, scope: !13, file: !1, line: 3, type: !16)
!20 = !DILocation(line: 3, column: 16, scope: !13)
!21 = !DILocalVariable(name: "b", arg: 2, scope: !13, file: !1, line: 3, type: !16)
!22 = !DILocation(line: 3, column: 24, scope: !13)
!23 = !DILocalVariable(name: "c", arg: 3, scope: !13, file: !1, line: 3, type: !16)
!24 = !DILocation(line: 3, column: 32, scope: !13)
!25 = !DILocation(line: 3, column: 44, scope: !13)
!26 = !DILocation(line: 3, column: 48, scope: !13)
!27 = !DILocation(line: 3, column: 46, scope: !13)
!28 = !DILocation(line: 3, column: 52, scope: !13)
!29 = !DILocation(line: 3, column: 50, scope: !13)
!30 = !DILocation(line: 3, column: 37, scope: !13)
!31 = distinct !DISubprogram(name: "mul_wide", scope: !1, file: !1, line: 4, type: !32, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!32 = !DISubroutineType(types: !33)
!33 = !{!3, !34, !34}
!34 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!35 = !DILocalVariable(name: "a", arg: 1, scope: !31, file: !1, line: 4, type: !34)
!36 = !DILocation(line: 4, column: 29, scope: !31)
!37 = !DILocalVariable(name: "b", arg: 2, scope: !31, file: !1, line: 4, type: !34)
!38 = !DILocation(line: 4, column: 46, scope: !31)
!39 = !DILocation(line: 4, column: 64, scope: !31)
!40 = !DILocation(line: 4, column: 58, scope: !31)
!41 = !DILocation(line: 4, column: 68, scope: !31)
!42 = !DILocation(line: 4, column: 66, scope: !31)
!43 = !DILocation(line: 4, column: 51, scope: !31)
!44 = distinct !DISubprogram(name: "neg128", scope: !1, file: !1, line: 5, type: !45, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!45 = !DISubroutineType(types: !46)
!46 = !{!16, !16}
!47 = !DILocalVariable(name: "a", arg: 1, scope: !44, file: !1, line: 5, type: !16)
!48 = !DILocation(line: 5, column: 18, scope: !44)
!49 = !DILocation(line: 5, column: 31, scope: !44)
!50 = !DILocation(line: 5, column: 30, scope: !44)
!51 = !DILocation(line: 5, column: 23, scope: !44)
!52 = distinct !DISubprogram(name: "after5", scope: !1, file: !1, line: 7, type: !53, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!53 = !DISubroutineType(types: !54)
!54 = !{!5, !5, !5, !5, !5, !5, !16, !5}
!55 = !DILocalVariable(name: "a", arg: 1, scope: !52, file: !1, line: 7, type: !5)
!56 = !DILocation(line: 7, column: 18, scope: !52)
!57 = !DILocalVariable(name: "b", arg: 2, scope: !52, file: !1, line: 7, type: !5)
!58 = !DILocation(line: 7, column: 26, scope: !52)
!59 = !DILocalVariable(name: "c", arg: 3, scope: !52, file: !1, line: 7, type: !5)
!60 = !DILocation(line: 7, column: 34, scope: !52)
!61 = !DILocalVariable(name: "d", arg: 4, scope: !52, file: !1, line: 7, type: !5)
!62 = !DILocation(line: 7, column: 42, scope: !52)
!63 = !DILocalVariable(name: "e", arg: 5, scope: !52, file: !1, line: 7, type: !5)
!64 = !DILocation(line: 7, column: 50, scope: !52)
!65 = !DILocalVariable(name: "f", arg: 6, scope: !52, file: !1, line: 7, type: !16)
!66 = !DILocation(line: 7, column: 58, scope: !52)
!67 = !DILocalVariable(name: "g", arg: 7, scope: !52, file: !1, line: 7, type: !5)
!68 = !DILocation(line: 7, column: 66, scope: !52)
!69 = !DILocation(line: 7, column: 78, scope: !52)
!70 = !DILocation(line: 7, column: 82, scope: !52)
!71 = !DILocation(line: 7, column: 80, scope: !52)
!72 = !DILocation(line: 7, column: 86, scope: !52)
!73 = !DILocation(line: 7, column: 84, scope: !52)
!74 = !DILocation(line: 7, column: 90, scope: !52)
!75 = !DILocation(line: 7, column: 88, scope: !52)
!76 = !DILocation(line: 7, column: 94, scope: !52)
!77 = !DILocation(line: 7, column: 92, scope: !52)
!78 = !DILocation(line: 7, column: 104, scope: !52)
!79 = !DILocation(line: 7, column: 98, scope: !52)
!80 = !DILocation(line: 7, column: 96, scope: !52)
!81 = !DILocation(line: 7, column: 115, scope: !52)
!82 = !DILocation(line: 7, column: 117, scope: !52)
!83 = !DILocation(line: 7, column: 108, scope: !52)
!84 = !DILocation(line: 7, column: 106, scope: !52)
!85 = !DILocation(line: 7, column: 126, scope: !52)
!86 = !DILocation(line: 7, column: 124, scope: !52)
!87 = !DILocation(line: 7, column: 71, scope: !52)
!88 = distinct !DISubprogram(name: "after4", scope: !1, file: !1, line: 9, type: !89, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!89 = !DISubroutineType(types: !90)
!90 = !{!5, !5, !5, !5, !5, !16, !5}
!91 = !DILocalVariable(name: "a", arg: 1, scope: !88, file: !1, line: 9, type: !5)
!92 = !DILocation(line: 9, column: 18, scope: !88)
!93 = !DILocalVariable(name: "b", arg: 2, scope: !88, file: !1, line: 9, type: !5)
!94 = !DILocation(line: 9, column: 26, scope: !88)
!95 = !DILocalVariable(name: "c", arg: 3, scope: !88, file: !1, line: 9, type: !5)
!96 = !DILocation(line: 9, column: 34, scope: !88)
!97 = !DILocalVariable(name: "d", arg: 4, scope: !88, file: !1, line: 9, type: !5)
!98 = !DILocation(line: 9, column: 42, scope: !88)
!99 = !DILocalVariable(name: "e", arg: 5, scope: !88, file: !1, line: 9, type: !16)
!100 = !DILocation(line: 9, column: 50, scope: !88)
!101 = !DILocalVariable(name: "f", arg: 6, scope: !88, file: !1, line: 9, type: !5)
!102 = !DILocation(line: 9, column: 58, scope: !88)
!103 = !DILocation(line: 9, column: 70, scope: !88)
!104 = !DILocation(line: 9, column: 74, scope: !88)
!105 = !DILocation(line: 9, column: 72, scope: !88)
!106 = !DILocation(line: 9, column: 78, scope: !88)
!107 = !DILocation(line: 9, column: 76, scope: !88)
!108 = !DILocation(line: 9, column: 82, scope: !88)
!109 = !DILocation(line: 9, column: 80, scope: !88)
!110 = !DILocation(line: 9, column: 92, scope: !88)
!111 = !DILocation(line: 9, column: 86, scope: !88)
!112 = !DILocation(line: 9, column: 84, scope: !88)
!113 = !DILocation(line: 9, column: 103, scope: !88)
!114 = !DILocation(line: 9, column: 105, scope: !88)
!115 = !DILocation(line: 9, column: 96, scope: !88)
!116 = !DILocation(line: 9, column: 94, scope: !88)
!117 = !DILocation(line: 9, column: 114, scope: !88)
!118 = !DILocation(line: 9, column: 112, scope: !88)
!119 = !DILocation(line: 9, column: 63, scope: !88)
!120 = distinct !DISubprogram(name: "pick", scope: !1, file: !1, line: 10, type: !121, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!121 = !DISubroutineType(types: !122)
!122 = !{!16, !123, !16, !16, !16, !16}
!123 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!124 = !DILocalVariable(name: "k", arg: 1, scope: !120, file: !1, line: 10, type: !123)
!125 = !DILocation(line: 10, column: 15, scope: !120)
!126 = !DILocalVariable(name: "a", arg: 2, scope: !120, file: !1, line: 10, type: !16)
!127 = !DILocation(line: 10, column: 23, scope: !120)
!128 = !DILocalVariable(name: "b", arg: 3, scope: !120, file: !1, line: 10, type: !16)
!129 = !DILocation(line: 10, column: 31, scope: !120)
!130 = !DILocalVariable(name: "c", arg: 4, scope: !120, file: !1, line: 10, type: !16)
!131 = !DILocation(line: 10, column: 39, scope: !120)
!132 = !DILocalVariable(name: "d", arg: 5, scope: !120, file: !1, line: 10, type: !16)
!133 = !DILocation(line: 10, column: 47, scope: !120)
!134 = !DILocation(line: 10, column: 59, scope: !120)
!135 = !DILocation(line: 10, column: 61, scope: !120)
!136 = !DILocation(line: 10, column: 68, scope: !120)
!137 = !DILocation(line: 10, column: 72, scope: !120)
!138 = !DILocation(line: 10, column: 74, scope: !120)
!139 = !DILocation(line: 10, column: 81, scope: !120)
!140 = !DILocation(line: 10, column: 85, scope: !120)
!141 = !DILocation(line: 10, column: 87, scope: !120)
!142 = !DILocation(line: 10, column: 94, scope: !120)
!143 = !DILocation(line: 10, column: 98, scope: !120)
!144 = !DILocation(line: 10, column: 52, scope: !120)
!145 = distinct !DISubprogram(name: "call_back", scope: !1, file: !1, line: 11, type: !146, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!146 = !DISubroutineType(types: !147)
!147 = !{!16, !148, !16}
!148 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !149, size: 64)
!149 = !DISubroutineType(types: !150)
!150 = !{!16, !16, !5}
!151 = !DILocalVariable(name: "f", arg: 1, scope: !145, file: !1, line: 11, type: !148)
!152 = !DILocation(line: 11, column: 23, scope: !145)
!153 = !DILocalVariable(name: "x", arg: 2, scope: !145, file: !1, line: 11, type: !16)
!154 = !DILocation(line: 11, column: 44, scope: !145)
!155 = !DILocation(line: 11, column: 56, scope: !145)
!156 = !DILocation(line: 11, column: 58, scope: !145)
!157 = !DILocation(line: 11, column: 66, scope: !145)
!158 = !DILocation(line: 11, column: 68, scope: !145)
!159 = !DILocation(line: 11, column: 70, scope: !145)
!160 = !DILocation(line: 11, column: 64, scope: !145)
!161 = !DILocation(line: 11, column: 49, scope: !145)
