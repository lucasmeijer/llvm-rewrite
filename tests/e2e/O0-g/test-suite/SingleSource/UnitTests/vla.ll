; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@bork = dso_local global [4 x [3 x i32]] [[3 x i32] [i32 1, i32 2, i32 3], [3 x i32] [i32 4, i32 5, i32 6], [3 x i32] [i32 7, i32 8, i32 9], [3 x i32] [i32 10, i32 11, i32 12]], align 16, !dbg !0
@bork2 = dso_local global [2 x [3 x [4 x i32]]] [[3 x [4 x i32]] [[4 x i32] [i32 1, i32 2, i32 3, i32 4], [4 x i32] [i32 5, i32 6, i32 7, i32 8], [4 x i32] [i32 9, i32 10, i32 11, i32 12]], [3 x [4 x i32]] [[4 x i32] [i32 13, i32 14, i32 15, i32 16], [4 x i32] [i32 17, i32 18, i32 19, i32 20], [4 x i32] [i32 21, i32 22, i32 23, i32 24]]], align 16, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local void @function(i16 noundef signext %0, ptr noundef %1) #0 !dbg !22 {
  %3 = alloca i16, align 2
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i16 %0, ptr %3, align 2
    #dbg_declare(ptr %3, !31, !DIExpression(), !32)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !33, !DIExpression(), !34)
  %7 = load i16, ptr %3, align 2, !dbg !35
  %8 = zext i16 %7 to i64
    #dbg_declare(ptr %5, !36, !DIExpression(), !37)
    #dbg_declare(ptr %6, !38, !DIExpression(), !39)
  store i32 0, ptr %5, align 4, !dbg !40
  br label %9, !dbg !42

9:                                                ; preds = %42, %2
  %10 = load i32, ptr %5, align 4, !dbg !43
  %11 = icmp slt i32 %10, 4, !dbg !45
  br i1 %11, label %12, label %45, !dbg !46

12:                                               ; preds = %9
  store i32 0, ptr %6, align 4, !dbg !47
  br label %13, !dbg !49

13:                                               ; preds = %38, %12
  %14 = load i32, ptr %6, align 4, !dbg !50
  %15 = load i16, ptr %3, align 2, !dbg !52
  %16 = sext i16 %15 to i32, !dbg !52
  %17 = icmp slt i32 %14, %16, !dbg !53
  br i1 %17, label %18, label %41, !dbg !54

18:                                               ; preds = %13
  %19 = load i32, ptr %5, align 4, !dbg !55
  %20 = sext i32 %19 to i64, !dbg !57
  %21 = getelementptr inbounds [4 x [3 x i32]], ptr @bork, i64 0, i64 %20, !dbg !57
  %22 = load i32, ptr %6, align 4, !dbg !58
  %23 = sext i32 %22 to i64, !dbg !57
  %24 = getelementptr inbounds [3 x i32], ptr %21, i64 0, i64 %23, !dbg !57
  %25 = load i32, ptr %24, align 4, !dbg !57
  %26 = load ptr, ptr %4, align 8, !dbg !59
  %27 = load i32, ptr %5, align 4, !dbg !60
  %28 = sext i32 %27 to i64, !dbg !59
  %29 = mul nsw i64 %28, %8, !dbg !59
  %30 = getelementptr inbounds i32, ptr %26, i64 %29, !dbg !59
  %31 = load i32, ptr %6, align 4, !dbg !61
  %32 = sext i32 %31 to i64, !dbg !59
  %33 = getelementptr inbounds i32, ptr %30, i64 %32, !dbg !59
  %34 = load i32, ptr %33, align 4, !dbg !59
  %35 = icmp ne i32 %25, %34, !dbg !62
  br i1 %35, label %36, label %37, !dbg !62

36:                                               ; preds = %18
  call void @abort() #2, !dbg !63
  unreachable, !dbg !63

37:                                               ; preds = %18
  br label %38, !dbg !64

38:                                               ; preds = %37
  %39 = load i32, ptr %6, align 4, !dbg !65
  %40 = add nsw i32 %39, 1, !dbg !65
  store i32 %40, ptr %6, align 4, !dbg !65
  br label %13, !dbg !66, !llvm.loop !67

41:                                               ; preds = %13
  br label %42, !dbg !68

42:                                               ; preds = %41
  %43 = load i32, ptr %5, align 4, !dbg !70
  %44 = add nsw i32 %43, 1, !dbg !70
  store i32 %44, ptr %5, align 4, !dbg !70
  br label %9, !dbg !71, !llvm.loop !72

45:                                               ; preds = %9
  ret void, !dbg !74
}

; Function Attrs: noreturn nounwind
declare void @abort() #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @test() #0 !dbg !75 {
  call void @function(i16 noundef signext 3, ptr noundef @bork), !dbg !78
  ret void, !dbg !79
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @function2(i16 noundef signext %0, i16 noundef signext %1, ptr noundef %2) #0 !dbg !80 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i16 %0, ptr %4, align 2
    #dbg_declare(ptr %4, !86, !DIExpression(), !87)
  store i16 %1, ptr %5, align 2
    #dbg_declare(ptr %5, !88, !DIExpression(), !89)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !90, !DIExpression(), !91)
  %10 = load i16, ptr %4, align 2, !dbg !92
  %11 = zext i16 %10 to i64
  %12 = load i16, ptr %5, align 2, !dbg !93
  %13 = zext i16 %12 to i64
    #dbg_declare(ptr %7, !94, !DIExpression(), !95)
    #dbg_declare(ptr %8, !96, !DIExpression(), !97)
    #dbg_declare(ptr %9, !98, !DIExpression(), !99)
  store i32 0, ptr %7, align 4, !dbg !100
  br label %14, !dbg !102

14:                                               ; preds = %65, %3
  %15 = load i32, ptr %7, align 4, !dbg !103
  %16 = icmp slt i32 %15, 2, !dbg !105
  br i1 %16, label %17, label %68, !dbg !106

17:                                               ; preds = %14
  store i32 0, ptr %8, align 4, !dbg !107
  br label %18, !dbg !109

18:                                               ; preds = %61, %17
  %19 = load i32, ptr %8, align 4, !dbg !110
  %20 = load i16, ptr %4, align 2, !dbg !112
  %21 = sext i16 %20 to i32, !dbg !112
  %22 = icmp slt i32 %19, %21, !dbg !113
  br i1 %22, label %23, label %64, !dbg !114

23:                                               ; preds = %18
  store i32 0, ptr %9, align 4, !dbg !115
  br label %24, !dbg !117

24:                                               ; preds = %57, %23
  %25 = load i32, ptr %9, align 4, !dbg !118
  %26 = load i16, ptr %5, align 2, !dbg !120
  %27 = sext i16 %26 to i32, !dbg !120
  %28 = icmp slt i32 %25, %27, !dbg !121
  br i1 %28, label %29, label %60, !dbg !122

29:                                               ; preds = %24
  %30 = load i32, ptr %7, align 4, !dbg !123
  %31 = sext i32 %30 to i64, !dbg !125
  %32 = getelementptr inbounds [2 x [3 x [4 x i32]]], ptr @bork2, i64 0, i64 %31, !dbg !125
  %33 = load i32, ptr %8, align 4, !dbg !126
  %34 = sext i32 %33 to i64, !dbg !125
  %35 = getelementptr inbounds [3 x [4 x i32]], ptr %32, i64 0, i64 %34, !dbg !125
  %36 = load i32, ptr %9, align 4, !dbg !127
  %37 = sext i32 %36 to i64, !dbg !125
  %38 = getelementptr inbounds [4 x i32], ptr %35, i64 0, i64 %37, !dbg !125
  %39 = load i32, ptr %38, align 4, !dbg !125
  %40 = load ptr, ptr %6, align 8, !dbg !128
  %41 = load i32, ptr %7, align 4, !dbg !129
  %42 = sext i32 %41 to i64, !dbg !128
  %43 = mul nuw i64 %11, %13, !dbg !128
  %44 = mul nsw i64 %42, %43, !dbg !128
  %45 = getelementptr inbounds i32, ptr %40, i64 %44, !dbg !128
  %46 = load i32, ptr %8, align 4, !dbg !130
  %47 = sext i32 %46 to i64, !dbg !128
  %48 = mul nsw i64 %47, %13, !dbg !128
  %49 = getelementptr inbounds i32, ptr %45, i64 %48, !dbg !128
  %50 = load i32, ptr %9, align 4, !dbg !131
  %51 = sext i32 %50 to i64, !dbg !128
  %52 = getelementptr inbounds i32, ptr %49, i64 %51, !dbg !128
  %53 = load i32, ptr %52, align 4, !dbg !128
  %54 = icmp ne i32 %39, %53, !dbg !132
  br i1 %54, label %55, label %56, !dbg !132

55:                                               ; preds = %29
  call void @abort() #2, !dbg !133
  unreachable, !dbg !133

56:                                               ; preds = %29
  br label %57, !dbg !134

57:                                               ; preds = %56
  %58 = load i32, ptr %9, align 4, !dbg !135
  %59 = add nsw i32 %58, 1, !dbg !135
  store i32 %59, ptr %9, align 4, !dbg !135
  br label %24, !dbg !136, !llvm.loop !137

60:                                               ; preds = %24
  br label %61, !dbg !138

61:                                               ; preds = %60
  %62 = load i32, ptr %8, align 4, !dbg !139
  %63 = add nsw i32 %62, 1, !dbg !139
  store i32 %63, ptr %8, align 4, !dbg !139
  br label %18, !dbg !140, !llvm.loop !141

64:                                               ; preds = %18
  br label %65, !dbg !142

65:                                               ; preds = %64
  %66 = load i32, ptr %7, align 4, !dbg !143
  %67 = add nsw i32 %66, 1, !dbg !143
  store i32 %67, ptr %7, align 4, !dbg !143
  br label %14, !dbg !144, !llvm.loop !145

68:                                               ; preds = %14
  ret void, !dbg !147
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @test2() #0 !dbg !148 {
  call void @function2(i16 noundef signext 3, i16 noundef signext 4, ptr noundef @bork2), !dbg !149
  ret void, !dbg !150
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !151 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(), !dbg !154
  call void @test2(), !dbg !155
  ret i32 0, !dbg !156
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!15, !16, !17, !18, !19, !20}
!llvm.ident = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "bork", scope: !2, file: !3, line: 4, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c", directory: ".", checksumkind: CSK_MD5, checksum: "f37adb0be6b70f32261e08a8183cdd9c")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "bork2", scope: !2, file: !3, line: 18, type: !7, isLocal: false, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 768, elements: !9)
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !{!10, !11, !12}
!10 = !DISubrange(count: 2)
!11 = !DISubrange(count: 3)
!12 = !DISubrange(count: 4)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 384, elements: !14)
!14 = !{!12, !11}
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{i32 7, !"frame-pointer", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = distinct !DISubprogram(name: "function", scope: !3, file: !3, line: 5, type: !23, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!23 = !DISubroutineType(types: !24)
!24 = !{null, !25, !26}
!25 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, elements: !28)
!28 = !{!29}
!29 = !DISubrange(count: -1)
!30 = !{}
!31 = !DILocalVariable(name: "width", arg: 1, scope: !22, file: !3, line: 5, type: !25)
!32 = !DILocation(line: 5, column: 21, scope: !22)
!33 = !DILocalVariable(name: "data", arg: 2, scope: !22, file: !3, line: 5, type: !26)
!34 = !DILocation(line: 5, column: 32, scope: !22)
!35 = !DILocation(line: 5, column: 39, scope: !22)
!36 = !DILocalVariable(name: "i", scope: !22, file: !3, line: 6, type: !8)
!37 = !DILocation(line: 6, column: 7, scope: !22)
!38 = !DILocalVariable(name: "j", scope: !22, file: !3, line: 6, type: !8)
!39 = !DILocation(line: 6, column: 9, scope: !22)
!40 = !DILocation(line: 7, column: 10, scope: !41)
!41 = distinct !DILexicalBlock(scope: !22, file: !3, line: 7, column: 3)
!42 = !DILocation(line: 7, column: 8, scope: !41)
!43 = !DILocation(line: 7, column: 15, scope: !44)
!44 = distinct !DILexicalBlock(scope: !41, file: !3, line: 7, column: 3)
!45 = !DILocation(line: 7, column: 17, scope: !44)
!46 = !DILocation(line: 7, column: 3, scope: !41)
!47 = !DILocation(line: 8, column: 12, scope: !48)
!48 = distinct !DILexicalBlock(scope: !44, file: !3, line: 8, column: 5)
!49 = !DILocation(line: 8, column: 10, scope: !48)
!50 = !DILocation(line: 8, column: 17, scope: !51)
!51 = distinct !DILexicalBlock(scope: !48, file: !3, line: 8, column: 5)
!52 = !DILocation(line: 8, column: 21, scope: !51)
!53 = !DILocation(line: 8, column: 19, scope: !51)
!54 = !DILocation(line: 8, column: 5, scope: !48)
!55 = !DILocation(line: 9, column: 16, scope: !56)
!56 = distinct !DILexicalBlock(scope: !51, file: !3, line: 9, column: 11)
!57 = !DILocation(line: 9, column: 11, scope: !56)
!58 = !DILocation(line: 9, column: 19, scope: !56)
!59 = !DILocation(line: 9, column: 25, scope: !56)
!60 = !DILocation(line: 9, column: 30, scope: !56)
!61 = !DILocation(line: 9, column: 33, scope: !56)
!62 = !DILocation(line: 9, column: 22, scope: !56)
!63 = !DILocation(line: 10, column: 2, scope: !56)
!64 = !DILocation(line: 9, column: 34, scope: !56)
!65 = !DILocation(line: 8, column: 29, scope: !51)
!66 = !DILocation(line: 8, column: 5, scope: !51)
!67 = distinct !{!67, !54, !68, !69}
!68 = !DILocation(line: 10, column: 8, scope: !48)
!69 = !{!"llvm.loop.mustprogress"}
!70 = !DILocation(line: 7, column: 23, scope: !44)
!71 = !DILocation(line: 7, column: 3, scope: !44)
!72 = distinct !{!72, !46, !73, !69}
!73 = !DILocation(line: 10, column: 8, scope: !41)
!74 = !DILocation(line: 11, column: 1, scope: !22)
!75 = distinct !DISubprogram(name: "test", scope: !3, file: !3, line: 14, type: !76, scopeLine: 14, spFlags: DISPFlagDefinition, unit: !2)
!76 = !DISubroutineType(types: !77)
!77 = !{null}
!78 = !DILocation(line: 15, column: 6, scope: !75)
!79 = !DILocation(line: 16, column: 1, scope: !75)
!80 = distinct !DISubprogram(name: "function2", scope: !3, file: !3, line: 19, type: !81, scopeLine: 19, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!81 = !DISubroutineType(types: !82)
!82 = !{null, !25, !25, !83}
!83 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !84, size: 64)
!84 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, elements: !85)
!85 = !{!29, !29}
!86 = !DILocalVariable(name: "width", arg: 1, scope: !80, file: !3, line: 19, type: !25)
!87 = !DILocation(line: 19, column: 22, scope: !80)
!88 = !DILocalVariable(name: "width2", arg: 2, scope: !80, file: !3, line: 19, type: !25)
!89 = !DILocation(line: 19, column: 35, scope: !80)
!90 = !DILocalVariable(name: "data", arg: 3, scope: !80, file: !3, line: 19, type: !83)
!91 = !DILocation(line: 19, column: 47, scope: !80)
!92 = !DILocation(line: 19, column: 54, scope: !80)
!93 = !DILocation(line: 19, column: 61, scope: !80)
!94 = !DILocalVariable(name: "i", scope: !80, file: !3, line: 20, type: !8)
!95 = !DILocation(line: 20, column: 7, scope: !80)
!96 = !DILocalVariable(name: "j", scope: !80, file: !3, line: 20, type: !8)
!97 = !DILocation(line: 20, column: 9, scope: !80)
!98 = !DILocalVariable(name: "k", scope: !80, file: !3, line: 20, type: !8)
!99 = !DILocation(line: 20, column: 11, scope: !80)
!100 = !DILocation(line: 21, column: 10, scope: !101)
!101 = distinct !DILexicalBlock(scope: !80, file: !3, line: 21, column: 3)
!102 = !DILocation(line: 21, column: 8, scope: !101)
!103 = !DILocation(line: 21, column: 15, scope: !104)
!104 = distinct !DILexicalBlock(scope: !101, file: !3, line: 21, column: 3)
!105 = !DILocation(line: 21, column: 17, scope: !104)
!106 = !DILocation(line: 21, column: 3, scope: !101)
!107 = !DILocation(line: 22, column: 12, scope: !108)
!108 = distinct !DILexicalBlock(scope: !104, file: !3, line: 22, column: 5)
!109 = !DILocation(line: 22, column: 10, scope: !108)
!110 = !DILocation(line: 22, column: 17, scope: !111)
!111 = distinct !DILexicalBlock(scope: !108, file: !3, line: 22, column: 5)
!112 = !DILocation(line: 22, column: 21, scope: !111)
!113 = !DILocation(line: 22, column: 19, scope: !111)
!114 = !DILocation(line: 22, column: 5, scope: !108)
!115 = !DILocation(line: 23, column: 14, scope: !116)
!116 = distinct !DILexicalBlock(scope: !111, file: !3, line: 23, column: 7)
!117 = !DILocation(line: 23, column: 12, scope: !116)
!118 = !DILocation(line: 23, column: 19, scope: !119)
!119 = distinct !DILexicalBlock(scope: !116, file: !3, line: 23, column: 7)
!120 = !DILocation(line: 23, column: 23, scope: !119)
!121 = !DILocation(line: 23, column: 21, scope: !119)
!122 = !DILocation(line: 23, column: 7, scope: !116)
!123 = !DILocation(line: 24, column: 19, scope: !124)
!124 = distinct !DILexicalBlock(scope: !119, file: !3, line: 24, column: 13)
!125 = !DILocation(line: 24, column: 13, scope: !124)
!126 = !DILocation(line: 24, column: 22, scope: !124)
!127 = !DILocation(line: 24, column: 25, scope: !124)
!128 = !DILocation(line: 24, column: 31, scope: !124)
!129 = !DILocation(line: 24, column: 36, scope: !124)
!130 = !DILocation(line: 24, column: 39, scope: !124)
!131 = !DILocation(line: 24, column: 42, scope: !124)
!132 = !DILocation(line: 24, column: 28, scope: !124)
!133 = !DILocation(line: 25, column: 11, scope: !124)
!134 = !DILocation(line: 24, column: 43, scope: !124)
!135 = !DILocation(line: 23, column: 32, scope: !119)
!136 = !DILocation(line: 23, column: 7, scope: !119)
!137 = distinct !{!137, !122, !138, !69}
!138 = !DILocation(line: 25, column: 17, scope: !116)
!139 = !DILocation(line: 22, column: 29, scope: !111)
!140 = !DILocation(line: 22, column: 5, scope: !111)
!141 = distinct !{!141, !114, !142, !69}
!142 = !DILocation(line: 25, column: 17, scope: !108)
!143 = !DILocation(line: 21, column: 23, scope: !104)
!144 = !DILocation(line: 21, column: 3, scope: !104)
!145 = distinct !{!145, !106, !146, !69}
!146 = !DILocation(line: 25, column: 17, scope: !101)
!147 = !DILocation(line: 26, column: 1, scope: !80)
!148 = distinct !DISubprogram(name: "test2", scope: !3, file: !3, line: 29, type: !76, scopeLine: 29, spFlags: DISPFlagDefinition, unit: !2)
!149 = !DILocation(line: 30, column: 6, scope: !148)
!150 = !DILocation(line: 31, column: 1, scope: !148)
!151 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 32, type: !152, scopeLine: 32, spFlags: DISPFlagDefinition, unit: !2)
!152 = !DISubroutineType(types: !153)
!153 = !{!8}
!154 = !DILocation(line: 33, column: 3, scope: !151)
!155 = !DILocation(line: 34, column: 3, scope: !151)
!156 = !DILocation(line: 35, column: 3, scope: !151)
