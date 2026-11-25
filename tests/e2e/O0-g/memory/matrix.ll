; @source: tests/e2e/src/memory/matrix.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/matrix.c'
source_filename = "tests/e2e/src/memory/matrix.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@a = internal global [12 x [12 x double]] zeroinitializer, align 16, !dbg !0
@b = internal global [12 x [12 x double]] zeroinitializer, align 16, !dbg !11
@c = internal global [12 x [12 x double]] zeroinitializer, align 16, !dbg !17
@.str = private unnamed_addr constant [11 x i8] c"%.3f %.3f\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !26 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca i32, align 4
  %8 = alloca double, align 8
  %9 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !31, !DIExpression(), !33)
  store i32 0, ptr %2, align 4, !dbg !33
  br label %10, !dbg !34

10:                                               ; preds = %44, %0
  %11 = load i32, ptr %2, align 4, !dbg !35
  %12 = icmp slt i32 %11, 12, !dbg !37
  br i1 %12, label %13, label %47, !dbg !38

13:                                               ; preds = %10
    #dbg_declare(ptr %3, !39, !DIExpression(), !41)
  store i32 0, ptr %3, align 4, !dbg !41
  br label %14, !dbg !42

14:                                               ; preds = %40, %13
  %15 = load i32, ptr %3, align 4, !dbg !43
  %16 = icmp slt i32 %15, 12, !dbg !45
  br i1 %16, label %17, label %43, !dbg !46

17:                                               ; preds = %14
  %18 = load i32, ptr %2, align 4, !dbg !47
  %19 = sitofp i32 %18 to double, !dbg !47
  %20 = load i32, ptr %3, align 4, !dbg !49
  %21 = sitofp i32 %20 to double, !dbg !49
  %22 = call double @llvm.fmuladd.f64(double %21, double 5.000000e-01, double %19), !dbg !50
  %23 = load i32, ptr %2, align 4, !dbg !51
  %24 = sext i32 %23 to i64, !dbg !52
  %25 = getelementptr inbounds [12 x [12 x double]], ptr @a, i64 0, i64 %24, !dbg !52
  %26 = load i32, ptr %3, align 4, !dbg !53
  %27 = sext i32 %26 to i64, !dbg !52
  %28 = getelementptr inbounds [12 x double], ptr %25, i64 0, i64 %27, !dbg !52
  store double %22, ptr %28, align 8, !dbg !54
  %29 = load i32, ptr %2, align 4, !dbg !55
  %30 = load i32, ptr %3, align 4, !dbg !56
  %31 = icmp eq i32 %29, %30, !dbg !57
  %32 = zext i1 %31 to i64, !dbg !58
  %33 = select i1 %31, double 2.000000e+00, double 2.500000e-01, !dbg !58
  %34 = load i32, ptr %2, align 4, !dbg !59
  %35 = sext i32 %34 to i64, !dbg !60
  %36 = getelementptr inbounds [12 x [12 x double]], ptr @b, i64 0, i64 %35, !dbg !60
  %37 = load i32, ptr %3, align 4, !dbg !61
  %38 = sext i32 %37 to i64, !dbg !60
  %39 = getelementptr inbounds [12 x double], ptr %36, i64 0, i64 %38, !dbg !60
  store double %33, ptr %39, align 8, !dbg !62
  br label %40, !dbg !63

40:                                               ; preds = %17
  %41 = load i32, ptr %3, align 4, !dbg !64
  %42 = add nsw i32 %41, 1, !dbg !64
  store i32 %42, ptr %3, align 4, !dbg !64
  br label %14, !dbg !65, !llvm.loop !66

43:                                               ; preds = %14
  br label %44, !dbg !67

44:                                               ; preds = %43
  %45 = load i32, ptr %2, align 4, !dbg !69
  %46 = add nsw i32 %45, 1, !dbg !69
  store i32 %46, ptr %2, align 4, !dbg !69
  br label %10, !dbg !70, !llvm.loop !71

47:                                               ; preds = %10
    #dbg_declare(ptr %4, !73, !DIExpression(), !75)
  store i32 0, ptr %4, align 4, !dbg !75
  br label %48, !dbg !76

48:                                               ; preds = %91, %47
  %49 = load i32, ptr %4, align 4, !dbg !77
  %50 = icmp slt i32 %49, 12, !dbg !79
  br i1 %50, label %51, label %94, !dbg !80

51:                                               ; preds = %48
    #dbg_declare(ptr %5, !81, !DIExpression(), !83)
  store i32 0, ptr %5, align 4, !dbg !83
  br label %52, !dbg !84

52:                                               ; preds = %87, %51
  %53 = load i32, ptr %5, align 4, !dbg !85
  %54 = icmp slt i32 %53, 12, !dbg !87
  br i1 %54, label %55, label %90, !dbg !88

55:                                               ; preds = %52
    #dbg_declare(ptr %6, !89, !DIExpression(), !91)
  store double 0.000000e+00, ptr %6, align 8, !dbg !91
    #dbg_declare(ptr %7, !92, !DIExpression(), !94)
  store i32 0, ptr %7, align 4, !dbg !94
  br label %56, !dbg !95

56:                                               ; preds = %76, %55
  %57 = load i32, ptr %7, align 4, !dbg !96
  %58 = icmp slt i32 %57, 12, !dbg !98
  br i1 %58, label %59, label %79, !dbg !99

59:                                               ; preds = %56
  %60 = load i32, ptr %4, align 4, !dbg !100
  %61 = sext i32 %60 to i64, !dbg !101
  %62 = getelementptr inbounds [12 x [12 x double]], ptr @a, i64 0, i64 %61, !dbg !101
  %63 = load i32, ptr %7, align 4, !dbg !102
  %64 = sext i32 %63 to i64, !dbg !101
  %65 = getelementptr inbounds [12 x double], ptr %62, i64 0, i64 %64, !dbg !101
  %66 = load double, ptr %65, align 8, !dbg !101
  %67 = load i32, ptr %7, align 4, !dbg !103
  %68 = sext i32 %67 to i64, !dbg !104
  %69 = getelementptr inbounds [12 x [12 x double]], ptr @b, i64 0, i64 %68, !dbg !104
  %70 = load i32, ptr %5, align 4, !dbg !105
  %71 = sext i32 %70 to i64, !dbg !104
  %72 = getelementptr inbounds [12 x double], ptr %69, i64 0, i64 %71, !dbg !104
  %73 = load double, ptr %72, align 8, !dbg !104
  %74 = load double, ptr %6, align 8, !dbg !106
  %75 = call double @llvm.fmuladd.f64(double %66, double %73, double %74), !dbg !106
  store double %75, ptr %6, align 8, !dbg !106
  br label %76, !dbg !107

76:                                               ; preds = %59
  %77 = load i32, ptr %7, align 4, !dbg !108
  %78 = add nsw i32 %77, 1, !dbg !108
  store i32 %78, ptr %7, align 4, !dbg !108
  br label %56, !dbg !109, !llvm.loop !110

79:                                               ; preds = %56
  %80 = load double, ptr %6, align 8, !dbg !112
  %81 = load i32, ptr %4, align 4, !dbg !113
  %82 = sext i32 %81 to i64, !dbg !114
  %83 = getelementptr inbounds [12 x [12 x double]], ptr @c, i64 0, i64 %82, !dbg !114
  %84 = load i32, ptr %5, align 4, !dbg !115
  %85 = sext i32 %84 to i64, !dbg !114
  %86 = getelementptr inbounds [12 x double], ptr %83, i64 0, i64 %85, !dbg !114
  store double %80, ptr %86, align 8, !dbg !116
  br label %87, !dbg !117

87:                                               ; preds = %79
  %88 = load i32, ptr %5, align 4, !dbg !118
  %89 = add nsw i32 %88, 1, !dbg !118
  store i32 %89, ptr %5, align 4, !dbg !118
  br label %52, !dbg !119, !llvm.loop !120

90:                                               ; preds = %52
  br label %91, !dbg !121

91:                                               ; preds = %90
  %92 = load i32, ptr %4, align 4, !dbg !122
  %93 = add nsw i32 %92, 1, !dbg !122
  store i32 %93, ptr %4, align 4, !dbg !122
  br label %48, !dbg !123, !llvm.loop !124

94:                                               ; preds = %48
    #dbg_declare(ptr %8, !126, !DIExpression(), !127)
  store double 0.000000e+00, ptr %8, align 8, !dbg !127
    #dbg_declare(ptr %9, !128, !DIExpression(), !130)
  store i32 0, ptr %9, align 4, !dbg !130
  br label %95, !dbg !131

95:                                               ; preds = %108, %94
  %96 = load i32, ptr %9, align 4, !dbg !132
  %97 = icmp slt i32 %96, 12, !dbg !134
  br i1 %97, label %98, label %111, !dbg !135

98:                                               ; preds = %95
  %99 = load i32, ptr %9, align 4, !dbg !136
  %100 = sext i32 %99 to i64, !dbg !137
  %101 = getelementptr inbounds [12 x [12 x double]], ptr @c, i64 0, i64 %100, !dbg !137
  %102 = load i32, ptr %9, align 4, !dbg !138
  %103 = sext i32 %102 to i64, !dbg !137
  %104 = getelementptr inbounds [12 x double], ptr %101, i64 0, i64 %103, !dbg !137
  %105 = load double, ptr %104, align 8, !dbg !137
  %106 = load double, ptr %8, align 8, !dbg !139
  %107 = fadd double %106, %105, !dbg !139
  store double %107, ptr %8, align 8, !dbg !139
  br label %108, !dbg !140

108:                                              ; preds = %98
  %109 = load i32, ptr %9, align 4, !dbg !141
  %110 = add nsw i32 %109, 1, !dbg !141
  store i32 %110, ptr %9, align 4, !dbg !141
  br label %95, !dbg !142, !llvm.loop !143

111:                                              ; preds = %95
  %112 = load double, ptr %8, align 8, !dbg !145
  %113 = load double, ptr getelementptr inbounds nuw (i8, ptr @c, i64 344), align 8, !dbg !146
  %114 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %112, double noundef %113), !dbg !147
  ret i32 0, !dbg !148
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 3, type: !13, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/memory/matrix.c", directory: ".", checksumkind: CSK_MD5, checksum: "bac984519bcd9a9a618bc88dc22bb87f")
!4 = !{!5, !0, !11, !17}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 15, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 88, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 11)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 3, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 9216, elements: !15)
!14 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!15 = !{!16, !16}
!16 = !DISubrange(count: 12)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 3, type: !13, isLocal: true, isDefinition: true)
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 4, type: !27, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!27 = !DISubroutineType(types: !28)
!28 = !{!29}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{}
!31 = !DILocalVariable(name: "i", scope: !32, file: !3, line: 5, type: !29)
!32 = distinct !DILexicalBlock(scope: !26, file: !3, line: 5, column: 3)
!33 = !DILocation(line: 5, column: 12, scope: !32)
!34 = !DILocation(line: 5, column: 8, scope: !32)
!35 = !DILocation(line: 5, column: 19, scope: !36)
!36 = distinct !DILexicalBlock(scope: !32, file: !3, line: 5, column: 3)
!37 = !DILocation(line: 5, column: 21, scope: !36)
!38 = !DILocation(line: 5, column: 3, scope: !32)
!39 = !DILocalVariable(name: "j", scope: !40, file: !3, line: 6, type: !29)
!40 = distinct !DILexicalBlock(scope: !36, file: !3, line: 6, column: 5)
!41 = !DILocation(line: 6, column: 14, scope: !40)
!42 = !DILocation(line: 6, column: 10, scope: !40)
!43 = !DILocation(line: 6, column: 21, scope: !44)
!44 = distinct !DILexicalBlock(scope: !40, file: !3, line: 6, column: 5)
!45 = !DILocation(line: 6, column: 23, scope: !44)
!46 = !DILocation(line: 6, column: 5, scope: !40)
!47 = !DILocation(line: 6, column: 45, scope: !48)
!48 = distinct !DILexicalBlock(scope: !44, file: !3, line: 6, column: 33)
!49 = !DILocation(line: 6, column: 49, scope: !48)
!50 = !DILocation(line: 6, column: 47, scope: !48)
!51 = !DILocation(line: 6, column: 37, scope: !48)
!52 = !DILocation(line: 6, column: 35, scope: !48)
!53 = !DILocation(line: 6, column: 40, scope: !48)
!54 = !DILocation(line: 6, column: 43, scope: !48)
!55 = !DILocation(line: 6, column: 69, scope: !48)
!56 = !DILocation(line: 6, column: 74, scope: !48)
!57 = !DILocation(line: 6, column: 71, scope: !48)
!58 = !DILocation(line: 6, column: 68, scope: !48)
!59 = !DILocation(line: 6, column: 60, scope: !48)
!60 = !DILocation(line: 6, column: 58, scope: !48)
!61 = !DILocation(line: 6, column: 63, scope: !48)
!62 = !DILocation(line: 6, column: 66, scope: !48)
!63 = !DILocation(line: 6, column: 91, scope: !48)
!64 = !DILocation(line: 6, column: 29, scope: !44)
!65 = !DILocation(line: 6, column: 5, scope: !44)
!66 = distinct !{!66, !46, !67, !68}
!67 = !DILocation(line: 6, column: 91, scope: !40)
!68 = !{!"llvm.loop.mustprogress"}
!69 = !DILocation(line: 5, column: 27, scope: !36)
!70 = !DILocation(line: 5, column: 3, scope: !36)
!71 = distinct !{!71, !38, !72, !68}
!72 = !DILocation(line: 6, column: 91, scope: !32)
!73 = !DILocalVariable(name: "i", scope: !74, file: !3, line: 7, type: !29)
!74 = distinct !DILexicalBlock(scope: !26, file: !3, line: 7, column: 3)
!75 = !DILocation(line: 7, column: 12, scope: !74)
!76 = !DILocation(line: 7, column: 8, scope: !74)
!77 = !DILocation(line: 7, column: 19, scope: !78)
!78 = distinct !DILexicalBlock(scope: !74, file: !3, line: 7, column: 3)
!79 = !DILocation(line: 7, column: 21, scope: !78)
!80 = !DILocation(line: 7, column: 3, scope: !74)
!81 = !DILocalVariable(name: "j", scope: !82, file: !3, line: 8, type: !29)
!82 = distinct !DILexicalBlock(scope: !78, file: !3, line: 8, column: 5)
!83 = !DILocation(line: 8, column: 14, scope: !82)
!84 = !DILocation(line: 8, column: 10, scope: !82)
!85 = !DILocation(line: 8, column: 21, scope: !86)
!86 = distinct !DILexicalBlock(scope: !82, file: !3, line: 8, column: 5)
!87 = !DILocation(line: 8, column: 23, scope: !86)
!88 = !DILocation(line: 8, column: 5, scope: !82)
!89 = !DILocalVariable(name: "s", scope: !90, file: !3, line: 9, type: !14)
!90 = distinct !DILexicalBlock(scope: !86, file: !3, line: 8, column: 33)
!91 = !DILocation(line: 9, column: 14, scope: !90)
!92 = !DILocalVariable(name: "k", scope: !93, file: !3, line: 10, type: !29)
!93 = distinct !DILexicalBlock(scope: !90, file: !3, line: 10, column: 7)
!94 = !DILocation(line: 10, column: 16, scope: !93)
!95 = !DILocation(line: 10, column: 12, scope: !93)
!96 = !DILocation(line: 10, column: 23, scope: !97)
!97 = distinct !DILexicalBlock(scope: !93, file: !3, line: 10, column: 7)
!98 = !DILocation(line: 10, column: 25, scope: !97)
!99 = !DILocation(line: 10, column: 7, scope: !93)
!100 = !DILocation(line: 10, column: 42, scope: !97)
!101 = !DILocation(line: 10, column: 40, scope: !97)
!102 = !DILocation(line: 10, column: 45, scope: !97)
!103 = !DILocation(line: 10, column: 52, scope: !97)
!104 = !DILocation(line: 10, column: 50, scope: !97)
!105 = !DILocation(line: 10, column: 55, scope: !97)
!106 = !DILocation(line: 10, column: 37, scope: !97)
!107 = !DILocation(line: 10, column: 35, scope: !97)
!108 = !DILocation(line: 10, column: 31, scope: !97)
!109 = !DILocation(line: 10, column: 7, scope: !97)
!110 = distinct !{!110, !99, !111, !68}
!111 = !DILocation(line: 10, column: 56, scope: !93)
!112 = !DILocation(line: 11, column: 17, scope: !90)
!113 = !DILocation(line: 11, column: 9, scope: !90)
!114 = !DILocation(line: 11, column: 7, scope: !90)
!115 = !DILocation(line: 11, column: 12, scope: !90)
!116 = !DILocation(line: 11, column: 15, scope: !90)
!117 = !DILocation(line: 12, column: 5, scope: !90)
!118 = !DILocation(line: 8, column: 29, scope: !86)
!119 = !DILocation(line: 8, column: 5, scope: !86)
!120 = distinct !{!120, !88, !121, !68}
!121 = !DILocation(line: 12, column: 5, scope: !82)
!122 = !DILocation(line: 7, column: 27, scope: !78)
!123 = !DILocation(line: 7, column: 3, scope: !78)
!124 = distinct !{!124, !80, !125, !68}
!125 = !DILocation(line: 12, column: 5, scope: !74)
!126 = !DILocalVariable(name: "tr", scope: !26, file: !3, line: 13, type: !14)
!127 = !DILocation(line: 13, column: 10, scope: !26)
!128 = !DILocalVariable(name: "i", scope: !129, file: !3, line: 14, type: !29)
!129 = distinct !DILexicalBlock(scope: !26, file: !3, line: 14, column: 3)
!130 = !DILocation(line: 14, column: 12, scope: !129)
!131 = !DILocation(line: 14, column: 8, scope: !129)
!132 = !DILocation(line: 14, column: 19, scope: !133)
!133 = distinct !DILexicalBlock(scope: !129, file: !3, line: 14, column: 3)
!134 = !DILocation(line: 14, column: 21, scope: !133)
!135 = !DILocation(line: 14, column: 3, scope: !129)
!136 = !DILocation(line: 14, column: 39, scope: !133)
!137 = !DILocation(line: 14, column: 37, scope: !133)
!138 = !DILocation(line: 14, column: 42, scope: !133)
!139 = !DILocation(line: 14, column: 34, scope: !133)
!140 = !DILocation(line: 14, column: 31, scope: !133)
!141 = !DILocation(line: 14, column: 27, scope: !133)
!142 = !DILocation(line: 14, column: 3, scope: !133)
!143 = distinct !{!143, !135, !144, !68}
!144 = !DILocation(line: 14, column: 43, scope: !129)
!145 = !DILocation(line: 15, column: 25, scope: !26)
!146 = !DILocation(line: 15, column: 29, scope: !26)
!147 = !DILocation(line: 15, column: 3, scope: !26)
!148 = !DILocation(line: 16, column: 3, scope: !26)
