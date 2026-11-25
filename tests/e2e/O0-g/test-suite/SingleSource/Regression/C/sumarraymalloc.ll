; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"Sum1 = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"Sum2 = %d\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !18 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !25, !DIExpression(), !26)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !27, !DIExpression(), !28)
    #dbg_declare(ptr %6, !29, !DIExpression(), !30)
    #dbg_declare(ptr %7, !31, !DIExpression(), !33)
  %8 = load i32, ptr %4, align 4, !dbg !34
  %9 = icmp slt i32 %8, 2, !dbg !35
  br i1 %9, label %10, label %11, !dbg !36

10:                                               ; preds = %2
  br label %16, !dbg !36

11:                                               ; preds = %2
  %12 = load ptr, ptr %5, align 8, !dbg !37
  %13 = getelementptr inbounds ptr, ptr %12, i64 1, !dbg !37
  %14 = load ptr, ptr %13, align 8, !dbg !37
  %15 = call i32 @atoi(ptr noundef %14) #5, !dbg !38
  br label %16, !dbg !36

16:                                               ; preds = %11, %10
  %17 = phi i32 [ 100, %10 ], [ %15, %11 ], !dbg !36
  store i32 %17, ptr %6, align 4, !dbg !39
  %18 = load i32, ptr %6, align 4, !dbg !40
  %19 = sext i32 %18 to i64, !dbg !40
  %20 = mul i64 4, %19, !dbg !41
  %21 = call noalias ptr @malloc(i64 noundef %20) #6, !dbg !42
  store ptr %21, ptr %7, align 8, !dbg !43
  %22 = load ptr, ptr %7, align 8, !dbg !44
  %23 = load i32, ptr %6, align 4, !dbg !45
  call void @FillArray(ptr noundef %22, i32 noundef %23), !dbg !46
  %24 = load ptr, ptr %7, align 8, !dbg !47
  %25 = call i32 @SumArray(ptr noundef %24, i32 noundef 100), !dbg !48
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25), !dbg !49
  %27 = load ptr, ptr %7, align 8, !dbg !50
  %28 = call i32 @SumArray2(ptr noundef %27, i32 noundef 100), !dbg !51
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %28), !dbg !52
  %30 = load ptr, ptr %7, align 8, !dbg !53
  call void @free(ptr noundef %30) #7, !dbg !54
  ret i32 0, !dbg !55
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #2

; Function Attrs: noinline nounwind uwtable
define internal void @FillArray(ptr noundef %0, i32 noundef %1) #0 !dbg !56 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !60, !DIExpression(), !61)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !62, !DIExpression(), !63)
    #dbg_declare(ptr %5, !64, !DIExpression(), !65)
  store i32 0, ptr %5, align 4, !dbg !66
  br label %6, !dbg !68

6:                                                ; preds = %16, %2
  %7 = load i32, ptr %5, align 4, !dbg !69
  %8 = load i32, ptr %4, align 4, !dbg !71
  %9 = icmp ult i32 %7, %8, !dbg !72
  br i1 %9, label %10, label %19, !dbg !73

10:                                               ; preds = %6
  %11 = load i32, ptr %5, align 4, !dbg !74
  %12 = load ptr, ptr %3, align 8, !dbg !75
  %13 = load i32, ptr %5, align 4, !dbg !76
  %14 = zext i32 %13 to i64, !dbg !75
  %15 = getelementptr inbounds nuw i32, ptr %12, i64 %14, !dbg !75
  store i32 %11, ptr %15, align 4, !dbg !77
  br label %16, !dbg !75

16:                                               ; preds = %10
  %17 = load i32, ptr %5, align 4, !dbg !78
  %18 = add i32 %17, 1, !dbg !78
  store i32 %18, ptr %5, align 4, !dbg !78
  br label %6, !dbg !79, !llvm.loop !80

19:                                               ; preds = %6
  ret void, !dbg !83
}

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: noinline nounwind uwtable
define internal i32 @SumArray(ptr noundef %0, i32 noundef %1) #0 !dbg !84 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !87, !DIExpression(), !88)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !89, !DIExpression(), !90)
    #dbg_declare(ptr %5, !91, !DIExpression(), !92)
  store i32 0, ptr %5, align 4, !dbg !92
    #dbg_declare(ptr %6, !93, !DIExpression(), !94)
  store i32 0, ptr %6, align 4, !dbg !95
  br label %7, !dbg !97

7:                                                ; preds = %19, %2
  %8 = load i32, ptr %6, align 4, !dbg !98
  %9 = load i32, ptr %4, align 4, !dbg !100
  %10 = icmp ult i32 %8, %9, !dbg !101
  br i1 %10, label %11, label %22, !dbg !102

11:                                               ; preds = %7
  %12 = load ptr, ptr %3, align 8, !dbg !103
  %13 = load i32, ptr %6, align 4, !dbg !104
  %14 = zext i32 %13 to i64, !dbg !103
  %15 = getelementptr inbounds nuw i32, ptr %12, i64 %14, !dbg !103
  %16 = load i32, ptr %15, align 4, !dbg !103
  %17 = load i32, ptr %5, align 4, !dbg !105
  %18 = add nsw i32 %17, %16, !dbg !105
  store i32 %18, ptr %5, align 4, !dbg !105
  br label %19, !dbg !106

19:                                               ; preds = %11
  %20 = load i32, ptr %6, align 4, !dbg !107
  %21 = add i32 %20, 1, !dbg !107
  store i32 %21, ptr %6, align 4, !dbg !107
  br label %7, !dbg !108, !llvm.loop !109

22:                                               ; preds = %7
  %23 = load i32, ptr %5, align 4, !dbg !111
  ret i32 %23, !dbg !112
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @SumArray2(ptr noundef %0, i32 noundef %1) #0 !dbg !113 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !114, !DIExpression(), !115)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !116, !DIExpression(), !117)
    #dbg_declare(ptr %5, !118, !DIExpression(), !119)
  store i32 0, ptr %5, align 4, !dbg !119
    #dbg_declare(ptr %6, !120, !DIExpression(), !121)
  store i32 0, ptr %6, align 4, !dbg !122
  br label %7, !dbg !124

7:                                                ; preds = %17, %2
  %8 = load i32, ptr %6, align 4, !dbg !125
  %9 = load i32, ptr %4, align 4, !dbg !127
  %10 = icmp ult i32 %8, %9, !dbg !128
  br i1 %10, label %11, label %20, !dbg !129

11:                                               ; preds = %7
  %12 = load ptr, ptr %3, align 8, !dbg !130
  %13 = getelementptr inbounds nuw i32, ptr %12, i32 1, !dbg !130
  store ptr %13, ptr %3, align 8, !dbg !130
  %14 = load i32, ptr %12, align 4, !dbg !131
  %15 = load i32, ptr %5, align 4, !dbg !132
  %16 = add nsw i32 %15, %14, !dbg !132
  store i32 %16, ptr %5, align 4, !dbg !132
  br label %17, !dbg !133

17:                                               ; preds = %11
  %18 = load i32, ptr %6, align 4, !dbg !134
  %19 = add i32 %18, 1, !dbg !134
  store i32 %19, ptr %6, align 4, !dbg !134
  br label %7, !dbg !135, !llvm.loop !136

20:                                               ; preds = %7
  %21 = load i32, ptr %5, align 4, !dbg !138
  ret i32 %21, !dbg !139
}

; Function Attrs: nounwind
declare void @free(ptr noundef) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind willreturn memory(read) }
attributes #6 = { nounwind allocsize(0) }
attributes #7 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!11, !12, !13, !14, !15, !16}
!llvm.ident = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 40, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c", directory: ".", checksumkind: CSK_MD5, checksum: "1de952081d771fcdc9b32899aff20057")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 41, type: !3, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
!10 = !{!0, !7}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{i32 7, !"frame-pointer", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 31, type: !19, scopeLine: 32, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !24)
!19 = !DISubroutineType(types: !20)
!20 = !{!21, !21, !22}
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!24 = !{}
!25 = !DILocalVariable(name: "argc", arg: 1, scope: !18, file: !2, line: 31, type: !21)
!26 = !DILocation(line: 31, column: 10, scope: !18)
!27 = !DILocalVariable(name: "argv", arg: 2, scope: !18, file: !2, line: 31, type: !22)
!28 = !DILocation(line: 31, column: 23, scope: !18)
!29 = !DILocalVariable(name: "size", scope: !18, file: !2, line: 33, type: !21)
!30 = !DILocation(line: 33, column: 7, scope: !18)
!31 = !DILocalVariable(name: "MyArray", scope: !18, file: !2, line: 34, type: !32)
!32 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!33 = !DILocation(line: 34, column: 8, scope: !18)
!34 = !DILocation(line: 36, column: 11, scope: !18)
!35 = !DILocation(line: 36, column: 16, scope: !18)
!36 = !DILocation(line: 36, column: 10, scope: !18)
!37 = !DILocation(line: 36, column: 34, scope: !18)
!38 = !DILocation(line: 36, column: 29, scope: !18)
!39 = !DILocation(line: 36, column: 8, scope: !18)
!40 = !DILocation(line: 37, column: 33, scope: !18)
!41 = !DILocation(line: 37, column: 31, scope: !18)
!42 = !DILocation(line: 37, column: 13, scope: !18)
!43 = !DILocation(line: 37, column: 11, scope: !18)
!44 = !DILocation(line: 39, column: 13, scope: !18)
!45 = !DILocation(line: 39, column: 22, scope: !18)
!46 = !DILocation(line: 39, column: 3, scope: !18)
!47 = !DILocation(line: 40, column: 34, scope: !18)
!48 = !DILocation(line: 40, column: 25, scope: !18)
!49 = !DILocation(line: 40, column: 3, scope: !18)
!50 = !DILocation(line: 41, column: 35, scope: !18)
!51 = !DILocation(line: 41, column: 25, scope: !18)
!52 = !DILocation(line: 41, column: 3, scope: !18)
!53 = !DILocation(line: 42, column: 8, scope: !18)
!54 = !DILocation(line: 42, column: 3, scope: !18)
!55 = !DILocation(line: 43, column: 3, scope: !18)
!56 = distinct !DISubprogram(name: "FillArray", scope: !2, file: !2, line: 24, type: !57, scopeLine: 24, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !24)
!57 = !DISubroutineType(types: !58)
!58 = !{null, !32, !59}
!59 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!60 = !DILocalVariable(name: "Array", arg: 1, scope: !56, file: !2, line: 24, type: !32)
!61 = !DILocation(line: 24, column: 28, scope: !56)
!62 = !DILocalVariable(name: "Num", arg: 2, scope: !56, file: !2, line: 24, type: !59)
!63 = !DILocation(line: 24, column: 44, scope: !56)
!64 = !DILocalVariable(name: "i", scope: !56, file: !2, line: 25, type: !59)
!65 = !DILocation(line: 25, column: 12, scope: !56)
!66 = !DILocation(line: 26, column: 10, scope: !67)
!67 = distinct !DILexicalBlock(scope: !56, file: !2, line: 26, column: 3)
!68 = !DILocation(line: 26, column: 8, scope: !67)
!69 = !DILocation(line: 26, column: 15, scope: !70)
!70 = distinct !DILexicalBlock(scope: !67, file: !2, line: 26, column: 3)
!71 = !DILocation(line: 26, column: 19, scope: !70)
!72 = !DILocation(line: 26, column: 17, scope: !70)
!73 = !DILocation(line: 26, column: 3, scope: !67)
!74 = !DILocation(line: 27, column: 16, scope: !70)
!75 = !DILocation(line: 27, column: 5, scope: !70)
!76 = !DILocation(line: 27, column: 11, scope: !70)
!77 = !DILocation(line: 27, column: 14, scope: !70)
!78 = !DILocation(line: 26, column: 24, scope: !70)
!79 = !DILocation(line: 26, column: 3, scope: !70)
!80 = distinct !{!80, !73, !81, !82}
!81 = !DILocation(line: 27, column: 16, scope: !67)
!82 = !{!"llvm.loop.mustprogress"}
!83 = !DILocation(line: 28, column: 1, scope: !56)
!84 = distinct !DISubprogram(name: "SumArray", scope: !2, file: !2, line: 6, type: !85, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !24)
!85 = !DISubroutineType(types: !86)
!86 = !{!21, !32, !59}
!87 = !DILocalVariable(name: "Array", arg: 1, scope: !84, file: !2, line: 6, type: !32)
!88 = !DILocation(line: 6, column: 26, scope: !84)
!89 = !DILocalVariable(name: "Num", arg: 2, scope: !84, file: !2, line: 6, type: !59)
!90 = !DILocation(line: 6, column: 42, scope: !84)
!91 = !DILocalVariable(name: "Result", scope: !84, file: !2, line: 7, type: !21)
!92 = !DILocation(line: 7, column: 7, scope: !84)
!93 = !DILocalVariable(name: "i", scope: !84, file: !2, line: 8, type: !59)
!94 = !DILocation(line: 8, column: 12, scope: !84)
!95 = !DILocation(line: 9, column: 10, scope: !96)
!96 = distinct !DILexicalBlock(scope: !84, file: !2, line: 9, column: 3)
!97 = !DILocation(line: 9, column: 8, scope: !96)
!98 = !DILocation(line: 9, column: 15, scope: !99)
!99 = distinct !DILexicalBlock(scope: !96, file: !2, line: 9, column: 3)
!100 = !DILocation(line: 9, column: 19, scope: !99)
!101 = !DILocation(line: 9, column: 17, scope: !99)
!102 = !DILocation(line: 9, column: 3, scope: !96)
!103 = !DILocation(line: 10, column: 15, scope: !99)
!104 = !DILocation(line: 10, column: 21, scope: !99)
!105 = !DILocation(line: 10, column: 12, scope: !99)
!106 = !DILocation(line: 10, column: 5, scope: !99)
!107 = !DILocation(line: 9, column: 24, scope: !99)
!108 = !DILocation(line: 9, column: 3, scope: !99)
!109 = distinct !{!109, !102, !110, !82}
!110 = !DILocation(line: 10, column: 22, scope: !96)
!111 = !DILocation(line: 12, column: 10, scope: !84)
!112 = !DILocation(line: 12, column: 3, scope: !84)
!113 = distinct !DISubprogram(name: "SumArray2", scope: !2, file: !2, line: 15, type: !85, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !24)
!114 = !DILocalVariable(name: "Array", arg: 1, scope: !113, file: !2, line: 15, type: !32)
!115 = !DILocation(line: 15, column: 27, scope: !113)
!116 = !DILocalVariable(name: "Num", arg: 2, scope: !113, file: !2, line: 15, type: !59)
!117 = !DILocation(line: 15, column: 43, scope: !113)
!118 = !DILocalVariable(name: "Result", scope: !113, file: !2, line: 16, type: !21)
!119 = !DILocation(line: 16, column: 7, scope: !113)
!120 = !DILocalVariable(name: "i", scope: !113, file: !2, line: 17, type: !59)
!121 = !DILocation(line: 17, column: 12, scope: !113)
!122 = !DILocation(line: 18, column: 10, scope: !123)
!123 = distinct !DILexicalBlock(scope: !113, file: !2, line: 18, column: 3)
!124 = !DILocation(line: 18, column: 8, scope: !123)
!125 = !DILocation(line: 18, column: 15, scope: !126)
!126 = distinct !DILexicalBlock(scope: !123, file: !2, line: 18, column: 3)
!127 = !DILocation(line: 18, column: 19, scope: !126)
!128 = !DILocation(line: 18, column: 17, scope: !126)
!129 = !DILocation(line: 18, column: 3, scope: !123)
!130 = !DILocation(line: 19, column: 21, scope: !126)
!131 = !DILocation(line: 19, column: 15, scope: !126)
!132 = !DILocation(line: 19, column: 12, scope: !126)
!133 = !DILocation(line: 19, column: 5, scope: !126)
!134 = !DILocation(line: 18, column: 24, scope: !126)
!135 = !DILocation(line: 18, column: 3, scope: !126)
!136 = distinct !{!136, !129, !137, !82}
!137 = !DILocation(line: 19, column: 21, scope: !123)
!138 = !DILocation(line: 21, column: 10, scope: !113)
!139 = !DILocation(line: 21, column: 3, scope: !113)
