; @source: tests/function/src/abi/int128.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/int128.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/int128.c'
source_filename = "tests/function/src/abi/int128.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i128 @add3(i128 noundef %0, i128 noundef %1, i128 noundef %2) #0 !dbg !17 {
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  %6 = alloca i128, align 16
  store i128 %0, ptr %4, align 16, !tbaa !26
    #dbg_declare(ptr %4, !23, !DIExpression(), !28)
  store i128 %1, ptr %5, align 16, !tbaa !26
    #dbg_declare(ptr %5, !24, !DIExpression(), !29)
  store i128 %2, ptr %6, align 16, !tbaa !26
    #dbg_declare(ptr %6, !25, !DIExpression(), !30)
  %7 = load i128, ptr %4, align 16, !dbg !31, !tbaa !26
  %8 = load i128, ptr %5, align 16, !dbg !32, !tbaa !26
  %9 = add nsw i128 %7, %8, !dbg !33
  %10 = load i128, ptr %6, align 16, !dbg !34, !tbaa !26
  %11 = add nsw i128 %9, %10, !dbg !35
  ret i128 %11, !dbg !36
}

; Function Attrs: nounwind uwtable
define dso_local i128 @mul_wide(i64 noundef %0, i64 noundef %1) #0 !dbg !37 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !44
    #dbg_declare(ptr %3, !42, !DIExpression(), !46)
  store i64 %1, ptr %4, align 8, !tbaa !44
    #dbg_declare(ptr %4, !43, !DIExpression(), !47)
  %5 = load i64, ptr %3, align 8, !dbg !48, !tbaa !44
  %6 = zext i64 %5 to i128, !dbg !49
  %7 = load i64, ptr %4, align 8, !dbg !50, !tbaa !44
  %8 = zext i64 %7 to i128, !dbg !50
  %9 = mul i128 %6, %8, !dbg !51
  ret i128 %9, !dbg !52
}

; Function Attrs: nounwind uwtable
define dso_local i128 @neg128(i128 noundef %0) #0 !dbg !53 {
  %2 = alloca i128, align 16
  store i128 %0, ptr %2, align 16, !tbaa !26
    #dbg_declare(ptr %2, !57, !DIExpression(), !58)
  %3 = load i128, ptr %2, align 16, !dbg !59, !tbaa !26
  %4 = sub nsw i128 0, %3, !dbg !60
  ret i128 %4, !dbg !61
}

; Function Attrs: nounwind uwtable
define dso_local i64 @after5(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i128 noundef %5, i64 noundef %6) #0 !dbg !62 {
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i128, align 16
  %14 = alloca i64, align 8
  store i64 %0, ptr %8, align 8, !tbaa !44
    #dbg_declare(ptr %8, !66, !DIExpression(), !73)
  store i64 %1, ptr %9, align 8, !tbaa !44
    #dbg_declare(ptr %9, !67, !DIExpression(), !74)
  store i64 %2, ptr %10, align 8, !tbaa !44
    #dbg_declare(ptr %10, !68, !DIExpression(), !75)
  store i64 %3, ptr %11, align 8, !tbaa !44
    #dbg_declare(ptr %11, !69, !DIExpression(), !76)
  store i64 %4, ptr %12, align 8, !tbaa !44
    #dbg_declare(ptr %12, !70, !DIExpression(), !77)
  store i128 %5, ptr %13, align 16, !tbaa !26
    #dbg_declare(ptr %13, !71, !DIExpression(), !78)
  store i64 %6, ptr %14, align 8, !tbaa !44
    #dbg_declare(ptr %14, !72, !DIExpression(), !79)
  %15 = load i64, ptr %8, align 8, !dbg !80, !tbaa !44
  %16 = load i64, ptr %9, align 8, !dbg !81, !tbaa !44
  %17 = add nsw i64 %15, %16, !dbg !82
  %18 = load i64, ptr %10, align 8, !dbg !83, !tbaa !44
  %19 = add nsw i64 %17, %18, !dbg !84
  %20 = load i64, ptr %11, align 8, !dbg !85, !tbaa !44
  %21 = add nsw i64 %19, %20, !dbg !86
  %22 = load i64, ptr %12, align 8, !dbg !87, !tbaa !44
  %23 = add nsw i64 %21, %22, !dbg !88
  %24 = load i128, ptr %13, align 16, !dbg !89, !tbaa !26
  %25 = trunc i128 %24 to i64, !dbg !90
  %26 = add nsw i64 %23, %25, !dbg !91
  %27 = load i128, ptr %13, align 16, !dbg !92, !tbaa !26
  %28 = ashr i128 %27, 64, !dbg !93
  %29 = trunc i128 %28 to i64, !dbg !94
  %30 = add nsw i64 %26, %29, !dbg !95
  %31 = load i64, ptr %14, align 8, !dbg !96, !tbaa !44
  %32 = add nsw i64 %30, %31, !dbg !97
  ret i64 %32, !dbg !98
}

; Function Attrs: nounwind uwtable
define dso_local i64 @after4(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i128 noundef %4, i64 noundef %5) #0 !dbg !99 {
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i128, align 16
  %12 = alloca i64, align 8
  store i64 %0, ptr %7, align 8, !tbaa !44
    #dbg_declare(ptr %7, !103, !DIExpression(), !109)
  store i64 %1, ptr %8, align 8, !tbaa !44
    #dbg_declare(ptr %8, !104, !DIExpression(), !110)
  store i64 %2, ptr %9, align 8, !tbaa !44
    #dbg_declare(ptr %9, !105, !DIExpression(), !111)
  store i64 %3, ptr %10, align 8, !tbaa !44
    #dbg_declare(ptr %10, !106, !DIExpression(), !112)
  store i128 %4, ptr %11, align 16, !tbaa !26
    #dbg_declare(ptr %11, !107, !DIExpression(), !113)
  store i64 %5, ptr %12, align 8, !tbaa !44
    #dbg_declare(ptr %12, !108, !DIExpression(), !114)
  %13 = load i64, ptr %7, align 8, !dbg !115, !tbaa !44
  %14 = load i64, ptr %8, align 8, !dbg !116, !tbaa !44
  %15 = add nsw i64 %13, %14, !dbg !117
  %16 = load i64, ptr %9, align 8, !dbg !118, !tbaa !44
  %17 = add nsw i64 %15, %16, !dbg !119
  %18 = load i64, ptr %10, align 8, !dbg !120, !tbaa !44
  %19 = add nsw i64 %17, %18, !dbg !121
  %20 = load i128, ptr %11, align 16, !dbg !122, !tbaa !26
  %21 = trunc i128 %20 to i64, !dbg !123
  %22 = add nsw i64 %19, %21, !dbg !124
  %23 = load i128, ptr %11, align 16, !dbg !125, !tbaa !26
  %24 = ashr i128 %23, 64, !dbg !126
  %25 = trunc i128 %24 to i64, !dbg !127
  %26 = sub nsw i64 %22, %25, !dbg !128
  %27 = load i64, ptr %12, align 8, !dbg !129, !tbaa !44
  %28 = add nsw i64 %26, %27, !dbg !130
  ret i64 %28, !dbg !131
}

; Function Attrs: nounwind uwtable
define dso_local i128 @pick(i32 noundef %0, i128 noundef %1, i128 noundef %2, i128 noundef %3, i128 noundef %4) #0 !dbg !132 {
  %6 = alloca i32, align 4
  %7 = alloca i128, align 16
  %8 = alloca i128, align 16
  %9 = alloca i128, align 16
  %10 = alloca i128, align 16
  store i32 %0, ptr %6, align 4, !tbaa !142
    #dbg_declare(ptr %6, !137, !DIExpression(), !143)
  store i128 %1, ptr %7, align 16, !tbaa !26
    #dbg_declare(ptr %7, !138, !DIExpression(), !144)
  store i128 %2, ptr %8, align 16, !tbaa !26
    #dbg_declare(ptr %8, !139, !DIExpression(), !145)
  store i128 %3, ptr %9, align 16, !tbaa !26
    #dbg_declare(ptr %9, !140, !DIExpression(), !146)
  store i128 %4, ptr %10, align 16, !tbaa !26
    #dbg_declare(ptr %10, !141, !DIExpression(), !147)
  %11 = load i32, ptr %6, align 4, !dbg !148, !tbaa !142
  %12 = icmp eq i32 %11, 0, !dbg !149
  br i1 %12, label %13, label %15, !dbg !150

13:                                               ; preds = %5
  %14 = load i128, ptr %7, align 16, !dbg !151, !tbaa !26
  br label %31, !dbg !148

15:                                               ; preds = %5
  %16 = load i32, ptr %6, align 4, !dbg !152, !tbaa !142
  %17 = icmp eq i32 %16, 1, !dbg !153
  br i1 %17, label %18, label %20, !dbg !154

18:                                               ; preds = %15
  %19 = load i128, ptr %8, align 16, !dbg !155, !tbaa !26
  br label %29, !dbg !152

20:                                               ; preds = %15
  %21 = load i32, ptr %6, align 4, !dbg !156, !tbaa !142
  %22 = icmp eq i32 %21, 2, !dbg !157
  br i1 %22, label %23, label %25, !dbg !158

23:                                               ; preds = %20
  %24 = load i128, ptr %9, align 16, !dbg !159, !tbaa !26
  br label %27, !dbg !156

25:                                               ; preds = %20
  %26 = load i128, ptr %10, align 16, !dbg !160, !tbaa !26
  br label %27, !dbg !156

27:                                               ; preds = %25, %23
  %28 = phi i128 [ %24, %23 ], [ %26, %25 ], !dbg !156
  br label %29, !dbg !152

29:                                               ; preds = %27, %18
  %30 = phi i128 [ %19, %18 ], [ %28, %27 ], !dbg !152
  br label %31, !dbg !148

31:                                               ; preds = %29, %13
  %32 = phi i128 [ %14, %13 ], [ %30, %29 ], !dbg !161
  ret i128 %32, !dbg !162
}

; Function Attrs: nounwind uwtable
define dso_local i128 @call_back(ptr noundef %0, i128 noundef %1) #0 !dbg !163 {
  %3 = alloca ptr, align 8
  %4 = alloca i128, align 16
  store ptr %0, ptr %3, align 8, !tbaa !172
    #dbg_declare(ptr %3, !170, !DIExpression(), !174)
  store i128 %1, ptr %4, align 16, !tbaa !26
    #dbg_declare(ptr %4, !171, !DIExpression(), !175)
  %5 = load ptr, ptr %3, align 8, !dbg !176, !tbaa !172
  %6 = load i128, ptr %4, align 16, !dbg !177, !tbaa !26
  %7 = call i128 %5(i128 noundef %6, i64 noundef 3), !dbg !176
  %8 = load ptr, ptr %3, align 8, !dbg !178, !tbaa !172
  %9 = load i128, ptr %4, align 16, !dbg !179, !tbaa !26
  %10 = add nsw i128 %9, 1, !dbg !180
  %11 = call i128 %8(i128 noundef %10, i64 noundef -2), !dbg !178
  %12 = add nsw i128 %7, %11, !dbg !181
  ret i128 %12, !dbg !182
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!6, !7, !8, !9, !10}
!llvm.ident = !{!11}
!llvm.errno.tbaa = !{!12}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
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
!11 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!12 = !{!13, !14, i64 0}
!13 = !{!"__libc_errno", !14, i64 0}
!14 = !{!"int", !15, i64 0}
!15 = !{!"omnipotent char", !16, i64 0}
!16 = !{!"Simple C/C++ TBAA"}
!17 = distinct !DISubprogram(name: "add3", scope: !1, file: !1, line: 3, type: !18, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !22, keyInstructions: true)
!18 = !DISubroutineType(types: !19)
!19 = !{!20, !20, !20, !20}
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "i128", file: !1, line: 1, baseType: !21)
!21 = !DIBasicType(name: "__int128", size: 128, encoding: DW_ATE_signed)
!22 = !{!23, !24, !25}
!23 = !DILocalVariable(name: "a", arg: 1, scope: !17, file: !1, line: 3, type: !20)
!24 = !DILocalVariable(name: "b", arg: 2, scope: !17, file: !1, line: 3, type: !20)
!25 = !DILocalVariable(name: "c", arg: 3, scope: !17, file: !1, line: 3, type: !20)
!26 = !{!27, !27, i64 0}
!27 = !{!"__int128", !15, i64 0}
!28 = !DILocation(line: 3, column: 16, scope: !17)
!29 = !DILocation(line: 3, column: 24, scope: !17)
!30 = !DILocation(line: 3, column: 32, scope: !17)
!31 = !DILocation(line: 3, column: 44, scope: !17)
!32 = !DILocation(line: 3, column: 48, scope: !17)
!33 = !DILocation(line: 3, column: 46, scope: !17)
!34 = !DILocation(line: 3, column: 52, scope: !17)
!35 = !DILocation(line: 3, column: 50, scope: !17, atomGroup: 1, atomRank: 2)
!36 = !DILocation(line: 3, column: 37, scope: !17, atomGroup: 1, atomRank: 1)
!37 = distinct !DISubprogram(name: "mul_wide", scope: !1, file: !1, line: 4, type: !38, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !41, keyInstructions: true)
!38 = !DISubroutineType(types: !39)
!39 = !{!3, !40, !40}
!40 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!41 = !{!42, !43}
!42 = !DILocalVariable(name: "a", arg: 1, scope: !37, file: !1, line: 4, type: !40)
!43 = !DILocalVariable(name: "b", arg: 2, scope: !37, file: !1, line: 4, type: !40)
!44 = !{!45, !45, i64 0}
!45 = !{!"long", !15, i64 0}
!46 = !DILocation(line: 4, column: 29, scope: !37)
!47 = !DILocation(line: 4, column: 46, scope: !37)
!48 = !DILocation(line: 4, column: 64, scope: !37)
!49 = !DILocation(line: 4, column: 58, scope: !37)
!50 = !DILocation(line: 4, column: 68, scope: !37)
!51 = !DILocation(line: 4, column: 66, scope: !37, atomGroup: 1, atomRank: 2)
!52 = !DILocation(line: 4, column: 51, scope: !37, atomGroup: 1, atomRank: 1)
!53 = distinct !DISubprogram(name: "neg128", scope: !1, file: !1, line: 5, type: !54, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !56, keyInstructions: true)
!54 = !DISubroutineType(types: !55)
!55 = !{!20, !20}
!56 = !{!57}
!57 = !DILocalVariable(name: "a", arg: 1, scope: !53, file: !1, line: 5, type: !20)
!58 = !DILocation(line: 5, column: 18, scope: !53)
!59 = !DILocation(line: 5, column: 31, scope: !53)
!60 = !DILocation(line: 5, column: 30, scope: !53, atomGroup: 1, atomRank: 2)
!61 = !DILocation(line: 5, column: 23, scope: !53, atomGroup: 1, atomRank: 1)
!62 = distinct !DISubprogram(name: "after5", scope: !1, file: !1, line: 7, type: !63, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !65, keyInstructions: true)
!63 = !DISubroutineType(types: !64)
!64 = !{!5, !5, !5, !5, !5, !5, !20, !5}
!65 = !{!66, !67, !68, !69, !70, !71, !72}
!66 = !DILocalVariable(name: "a", arg: 1, scope: !62, file: !1, line: 7, type: !5)
!67 = !DILocalVariable(name: "b", arg: 2, scope: !62, file: !1, line: 7, type: !5)
!68 = !DILocalVariable(name: "c", arg: 3, scope: !62, file: !1, line: 7, type: !5)
!69 = !DILocalVariable(name: "d", arg: 4, scope: !62, file: !1, line: 7, type: !5)
!70 = !DILocalVariable(name: "e", arg: 5, scope: !62, file: !1, line: 7, type: !5)
!71 = !DILocalVariable(name: "f", arg: 6, scope: !62, file: !1, line: 7, type: !20)
!72 = !DILocalVariable(name: "g", arg: 7, scope: !62, file: !1, line: 7, type: !5)
!73 = !DILocation(line: 7, column: 18, scope: !62)
!74 = !DILocation(line: 7, column: 26, scope: !62)
!75 = !DILocation(line: 7, column: 34, scope: !62)
!76 = !DILocation(line: 7, column: 42, scope: !62)
!77 = !DILocation(line: 7, column: 50, scope: !62)
!78 = !DILocation(line: 7, column: 58, scope: !62)
!79 = !DILocation(line: 7, column: 66, scope: !62)
!80 = !DILocation(line: 7, column: 78, scope: !62)
!81 = !DILocation(line: 7, column: 82, scope: !62)
!82 = !DILocation(line: 7, column: 80, scope: !62)
!83 = !DILocation(line: 7, column: 86, scope: !62)
!84 = !DILocation(line: 7, column: 84, scope: !62)
!85 = !DILocation(line: 7, column: 90, scope: !62)
!86 = !DILocation(line: 7, column: 88, scope: !62)
!87 = !DILocation(line: 7, column: 94, scope: !62)
!88 = !DILocation(line: 7, column: 92, scope: !62)
!89 = !DILocation(line: 7, column: 104, scope: !62)
!90 = !DILocation(line: 7, column: 98, scope: !62)
!91 = !DILocation(line: 7, column: 96, scope: !62)
!92 = !DILocation(line: 7, column: 115, scope: !62)
!93 = !DILocation(line: 7, column: 117, scope: !62)
!94 = !DILocation(line: 7, column: 108, scope: !62)
!95 = !DILocation(line: 7, column: 106, scope: !62)
!96 = !DILocation(line: 7, column: 126, scope: !62)
!97 = !DILocation(line: 7, column: 124, scope: !62, atomGroup: 1, atomRank: 2)
!98 = !DILocation(line: 7, column: 71, scope: !62, atomGroup: 1, atomRank: 1)
!99 = distinct !DISubprogram(name: "after4", scope: !1, file: !1, line: 9, type: !100, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !102, keyInstructions: true)
!100 = !DISubroutineType(types: !101)
!101 = !{!5, !5, !5, !5, !5, !20, !5}
!102 = !{!103, !104, !105, !106, !107, !108}
!103 = !DILocalVariable(name: "a", arg: 1, scope: !99, file: !1, line: 9, type: !5)
!104 = !DILocalVariable(name: "b", arg: 2, scope: !99, file: !1, line: 9, type: !5)
!105 = !DILocalVariable(name: "c", arg: 3, scope: !99, file: !1, line: 9, type: !5)
!106 = !DILocalVariable(name: "d", arg: 4, scope: !99, file: !1, line: 9, type: !5)
!107 = !DILocalVariable(name: "e", arg: 5, scope: !99, file: !1, line: 9, type: !20)
!108 = !DILocalVariable(name: "f", arg: 6, scope: !99, file: !1, line: 9, type: !5)
!109 = !DILocation(line: 9, column: 18, scope: !99)
!110 = !DILocation(line: 9, column: 26, scope: !99)
!111 = !DILocation(line: 9, column: 34, scope: !99)
!112 = !DILocation(line: 9, column: 42, scope: !99)
!113 = !DILocation(line: 9, column: 50, scope: !99)
!114 = !DILocation(line: 9, column: 58, scope: !99)
!115 = !DILocation(line: 9, column: 70, scope: !99)
!116 = !DILocation(line: 9, column: 74, scope: !99)
!117 = !DILocation(line: 9, column: 72, scope: !99)
!118 = !DILocation(line: 9, column: 78, scope: !99)
!119 = !DILocation(line: 9, column: 76, scope: !99)
!120 = !DILocation(line: 9, column: 82, scope: !99)
!121 = !DILocation(line: 9, column: 80, scope: !99)
!122 = !DILocation(line: 9, column: 92, scope: !99)
!123 = !DILocation(line: 9, column: 86, scope: !99)
!124 = !DILocation(line: 9, column: 84, scope: !99)
!125 = !DILocation(line: 9, column: 103, scope: !99)
!126 = !DILocation(line: 9, column: 105, scope: !99)
!127 = !DILocation(line: 9, column: 96, scope: !99)
!128 = !DILocation(line: 9, column: 94, scope: !99)
!129 = !DILocation(line: 9, column: 114, scope: !99)
!130 = !DILocation(line: 9, column: 112, scope: !99, atomGroup: 1, atomRank: 2)
!131 = !DILocation(line: 9, column: 63, scope: !99, atomGroup: 1, atomRank: 1)
!132 = distinct !DISubprogram(name: "pick", scope: !1, file: !1, line: 10, type: !133, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !136, keyInstructions: true)
!133 = !DISubroutineType(types: !134)
!134 = !{!20, !135, !20, !20, !20, !20}
!135 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!136 = !{!137, !138, !139, !140, !141}
!137 = !DILocalVariable(name: "k", arg: 1, scope: !132, file: !1, line: 10, type: !135)
!138 = !DILocalVariable(name: "a", arg: 2, scope: !132, file: !1, line: 10, type: !20)
!139 = !DILocalVariable(name: "b", arg: 3, scope: !132, file: !1, line: 10, type: !20)
!140 = !DILocalVariable(name: "c", arg: 4, scope: !132, file: !1, line: 10, type: !20)
!141 = !DILocalVariable(name: "d", arg: 5, scope: !132, file: !1, line: 10, type: !20)
!142 = !{!14, !14, i64 0}
!143 = !DILocation(line: 10, column: 15, scope: !132)
!144 = !DILocation(line: 10, column: 23, scope: !132)
!145 = !DILocation(line: 10, column: 31, scope: !132)
!146 = !DILocation(line: 10, column: 39, scope: !132)
!147 = !DILocation(line: 10, column: 47, scope: !132)
!148 = !DILocation(line: 10, column: 59, scope: !132)
!149 = !DILocation(line: 10, column: 61, scope: !132, atomGroup: 2, atomRank: 2)
!150 = !DILocation(line: 10, column: 59, scope: !132, atomGroup: 2, atomRank: 1)
!151 = !DILocation(line: 10, column: 68, scope: !132)
!152 = !DILocation(line: 10, column: 72, scope: !132)
!153 = !DILocation(line: 10, column: 74, scope: !132, atomGroup: 3, atomRank: 2)
!154 = !DILocation(line: 10, column: 72, scope: !132, atomGroup: 3, atomRank: 1)
!155 = !DILocation(line: 10, column: 81, scope: !132)
!156 = !DILocation(line: 10, column: 85, scope: !132)
!157 = !DILocation(line: 10, column: 87, scope: !132, atomGroup: 4, atomRank: 2)
!158 = !DILocation(line: 10, column: 85, scope: !132, atomGroup: 4, atomRank: 1)
!159 = !DILocation(line: 10, column: 94, scope: !132)
!160 = !DILocation(line: 10, column: 98, scope: !132)
!161 = !DILocation(line: 10, column: 59, scope: !132, atomGroup: 1, atomRank: 2)
!162 = !DILocation(line: 10, column: 52, scope: !132, atomGroup: 1, atomRank: 1)
!163 = distinct !DISubprogram(name: "call_back", scope: !1, file: !1, line: 11, type: !164, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !169, keyInstructions: true)
!164 = !DISubroutineType(types: !165)
!165 = !{!20, !166, !20}
!166 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !167, size: 64)
!167 = !DISubroutineType(types: !168)
!168 = !{!20, !20, !5}
!169 = !{!170, !171}
!170 = !DILocalVariable(name: "f", arg: 1, scope: !163, file: !1, line: 11, type: !166)
!171 = !DILocalVariable(name: "x", arg: 2, scope: !163, file: !1, line: 11, type: !20)
!172 = !{!173, !173, i64 0}
!173 = !{!"any pointer", !15, i64 0}
!174 = !DILocation(line: 11, column: 23, scope: !163)
!175 = !DILocation(line: 11, column: 44, scope: !163)
!176 = !DILocation(line: 11, column: 56, scope: !163)
!177 = !DILocation(line: 11, column: 58, scope: !163)
!178 = !DILocation(line: 11, column: 66, scope: !163)
!179 = !DILocation(line: 11, column: 68, scope: !163)
!180 = !DILocation(line: 11, column: 70, scope: !163)
!181 = !DILocation(line: 11, column: 64, scope: !163, atomGroup: 1, atomRank: 2)
!182 = !DILocation(line: 11, column: 49, scope: !163, atomGroup: 1, atomRank: 1)
