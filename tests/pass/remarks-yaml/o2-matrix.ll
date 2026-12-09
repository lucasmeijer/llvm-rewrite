; YAML optimization-remark files of the whole -O2 / -O3 pipelines on a clang -g module (a copy of tests/e2e/pipeline-g/memory/matrix.ll).
; @opt-files: -O2 -pass-remarks-output=lit-tmp.yaml
; @opt-files: '-passes=default<O3>' -pass-remarks-output=lit-tmp.yaml -pass-remarks-with-hotness
; ModuleID = 'tests/e2e/src/memory/matrix.c'
source_filename = "tests/e2e/src/memory/matrix.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@a = internal global [12 x [12 x double]] zeroinitializer, align 16, !dbg !0
@b = internal global [12 x [12 x double]] zeroinitializer, align 16, !dbg !11
@c = internal global [12 x [12 x double]] zeroinitializer, align 16, !dbg !17
@.str = private unnamed_addr constant [11 x i8] c"%.3f %.3f\0A\00", align 1, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !30 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca double, align 8
  %8 = alloca i32, align 4
  %9 = alloca double, align 8
  %10 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !53
    #dbg_declare(ptr %2, !35, !DIExpression(), !54)
  store i32 0, ptr %2, align 4, !dbg !55, !tbaa !56
  br label %11, !dbg !53

11:                                               ; preds = %47, %0
  %12 = load i32, ptr %2, align 4, !dbg !57, !tbaa !56
  %13 = icmp slt i32 %12, 12, !dbg !58
  br i1 %13, label %15, label %14, !dbg !59

14:                                               ; preds = %11
  store i32 2, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !60
  br label %50

15:                                               ; preds = %11
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !61
    #dbg_declare(ptr %4, !37, !DIExpression(), !62)
  store i32 0, ptr %4, align 4, !dbg !63, !tbaa !56
  br label %16, !dbg !61

16:                                               ; preds = %43, %15
  %17 = load i32, ptr %4, align 4, !dbg !64, !tbaa !56
  %18 = icmp slt i32 %17, 12, !dbg !66
  br i1 %18, label %20, label %19, !dbg !67

19:                                               ; preds = %16
  store i32 5, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !68
  br label %46

20:                                               ; preds = %16
  %21 = load i32, ptr %2, align 4, !dbg !69, !tbaa !56
  %22 = sitofp i32 %21 to double, !dbg !69
  %23 = load i32, ptr %4, align 4, !dbg !71, !tbaa !56
  %24 = sitofp i32 %23 to double, !dbg !71
  %25 = call double @llvm.fmuladd.f64(double %24, double 5.000000e-01, double %22), !dbg !72
  %26 = load i32, ptr %2, align 4, !dbg !73, !tbaa !56
  %27 = sext i32 %26 to i64, !dbg !74
  %28 = getelementptr inbounds [12 x [12 x double]], ptr @a, i64 0, i64 %27, !dbg !74
  %29 = load i32, ptr %4, align 4, !dbg !75, !tbaa !56
  %30 = sext i32 %29 to i64, !dbg !74
  %31 = getelementptr inbounds [12 x double], ptr %28, i64 0, i64 %30, !dbg !74
  store double %25, ptr %31, align 8, !dbg !76, !tbaa !77
  %32 = load i32, ptr %2, align 4, !dbg !79, !tbaa !56
  %33 = load i32, ptr %4, align 4, !dbg !80, !tbaa !56
  %34 = icmp eq i32 %32, %33, !dbg !81
  %35 = zext i1 %34 to i64, !dbg !82
  %36 = select i1 %34, double 2.000000e+00, double 2.500000e-01, !dbg !83
  %37 = load i32, ptr %2, align 4, !dbg !84, !tbaa !56
  %38 = sext i32 %37 to i64, !dbg !85
  %39 = getelementptr inbounds [12 x [12 x double]], ptr @b, i64 0, i64 %38, !dbg !85
  %40 = load i32, ptr %4, align 4, !dbg !86, !tbaa !56
  %41 = sext i32 %40 to i64, !dbg !85
  %42 = getelementptr inbounds [12 x double], ptr %39, i64 0, i64 %41, !dbg !85
  store double %36, ptr %42, align 8, !dbg !87, !tbaa !77
  br label %43, !dbg !88

43:                                               ; preds = %20
  %44 = load i32, ptr %4, align 4, !dbg !89, !tbaa !56
  %45 = add nsw i32 %44, 1, !dbg !90
  store i32 %45, ptr %4, align 4, !dbg !91, !tbaa !56
  br label %16, !dbg !68, !llvm.loop !92

46:                                               ; preds = %19
  br label %47, !dbg !96

47:                                               ; preds = %46
  %48 = load i32, ptr %2, align 4, !dbg !97, !tbaa !56
  %49 = add nsw i32 %48, 1, !dbg !98
  store i32 %49, ptr %2, align 4, !dbg !99, !tbaa !56
  br label %11, !dbg !60, !llvm.loop !100

50:                                               ; preds = %14
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !103
    #dbg_declare(ptr %5, !40, !DIExpression(), !104)
  store i32 0, ptr %5, align 4, !dbg !105, !tbaa !56
  br label %51, !dbg !103

51:                                               ; preds = %97, %50
  %52 = load i32, ptr %5, align 4, !dbg !106, !tbaa !56
  %53 = icmp slt i32 %52, 12, !dbg !107
  br i1 %53, label %55, label %54, !dbg !108

54:                                               ; preds = %51
  store i32 8, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !109
  br label %100

55:                                               ; preds = %51
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !110
    #dbg_declare(ptr %6, !42, !DIExpression(), !111)
  store i32 0, ptr %6, align 4, !dbg !112, !tbaa !56
  br label %56, !dbg !110

56:                                               ; preds = %93, %55
  %57 = load i32, ptr %6, align 4, !dbg !113, !tbaa !56
  %58 = icmp slt i32 %57, 12, !dbg !114
  br i1 %58, label %60, label %59, !dbg !115

59:                                               ; preds = %56
  store i32 11, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !116
  br label %96

60:                                               ; preds = %56
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !117
    #dbg_declare(ptr %7, !45, !DIExpression(), !118)
  store double 0.000000e+00, ptr %7, align 8, !dbg !119, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !120
    #dbg_declare(ptr %8, !48, !DIExpression(), !121)
  store i32 0, ptr %8, align 4, !dbg !122, !tbaa !56
  br label %61, !dbg !120

61:                                               ; preds = %82, %60
  %62 = load i32, ptr %8, align 4, !dbg !123, !tbaa !56
  %63 = icmp slt i32 %62, 12, !dbg !125
  br i1 %63, label %65, label %64, !dbg !126

64:                                               ; preds = %61
  store i32 14, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !127
  br label %85

65:                                               ; preds = %61
  %66 = load i32, ptr %5, align 4, !dbg !128, !tbaa !56
  %67 = sext i32 %66 to i64, !dbg !129
  %68 = getelementptr inbounds [12 x [12 x double]], ptr @a, i64 0, i64 %67, !dbg !129
  %69 = load i32, ptr %8, align 4, !dbg !130, !tbaa !56
  %70 = sext i32 %69 to i64, !dbg !129
  %71 = getelementptr inbounds [12 x double], ptr %68, i64 0, i64 %70, !dbg !129
  %72 = load double, ptr %71, align 8, !dbg !129, !tbaa !77
  %73 = load i32, ptr %8, align 4, !dbg !131, !tbaa !56
  %74 = sext i32 %73 to i64, !dbg !132
  %75 = getelementptr inbounds [12 x [12 x double]], ptr @b, i64 0, i64 %74, !dbg !132
  %76 = load i32, ptr %6, align 4, !dbg !133, !tbaa !56
  %77 = sext i32 %76 to i64, !dbg !132
  %78 = getelementptr inbounds [12 x double], ptr %75, i64 0, i64 %77, !dbg !132
  %79 = load double, ptr %78, align 8, !dbg !132, !tbaa !77
  %80 = load double, ptr %7, align 8, !dbg !134, !tbaa !77
  %81 = call double @llvm.fmuladd.f64(double %72, double %79, double %80), !dbg !135
  store double %81, ptr %7, align 8, !dbg !136, !tbaa !77
  br label %82, !dbg !137

82:                                               ; preds = %65
  %83 = load i32, ptr %8, align 4, !dbg !138, !tbaa !56
  %84 = add nsw i32 %83, 1, !dbg !139
  store i32 %84, ptr %8, align 4, !dbg !140, !tbaa !56
  br label %61, !dbg !127, !llvm.loop !141

85:                                               ; preds = %64
  %86 = load double, ptr %7, align 8, !dbg !144, !tbaa !77
  %87 = load i32, ptr %5, align 4, !dbg !145, !tbaa !56
  %88 = sext i32 %87 to i64, !dbg !146
  %89 = getelementptr inbounds [12 x [12 x double]], ptr @c, i64 0, i64 %88, !dbg !146
  %90 = load i32, ptr %6, align 4, !dbg !147, !tbaa !56
  %91 = sext i32 %90 to i64, !dbg !146
  %92 = getelementptr inbounds [12 x double], ptr %89, i64 0, i64 %91, !dbg !146
  store double %86, ptr %92, align 8, !dbg !148, !tbaa !77
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !149
  br label %93, !dbg !150

93:                                               ; preds = %85
  %94 = load i32, ptr %6, align 4, !dbg !151, !tbaa !56
  %95 = add nsw i32 %94, 1, !dbg !152
  store i32 %95, ptr %6, align 4, !dbg !153, !tbaa !56
  br label %56, !dbg !116, !llvm.loop !154

96:                                               ; preds = %59
  br label %97, !dbg !157

97:                                               ; preds = %96
  %98 = load i32, ptr %5, align 4, !dbg !158, !tbaa !56
  %99 = add nsw i32 %98, 1, !dbg !159
  store i32 %99, ptr %5, align 4, !dbg !160, !tbaa !56
  br label %51, !dbg !109, !llvm.loop !161

100:                                              ; preds = %54
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !164
    #dbg_declare(ptr %9, !50, !DIExpression(), !165)
  store double 0.000000e+00, ptr %9, align 8, !dbg !166, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !167
    #dbg_declare(ptr %10, !51, !DIExpression(), !168)
  store i32 0, ptr %10, align 4, !dbg !169, !tbaa !56
  br label %101, !dbg !167

101:                                              ; preds = %115, %100
  %102 = load i32, ptr %10, align 4, !dbg !170, !tbaa !56
  %103 = icmp slt i32 %102, 12, !dbg !172
  br i1 %103, label %105, label %104, !dbg !173

104:                                              ; preds = %101
  store i32 17, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !174
  br label %118

105:                                              ; preds = %101
  %106 = load i32, ptr %10, align 4, !dbg !175, !tbaa !56
  %107 = sext i32 %106 to i64, !dbg !176
  %108 = getelementptr inbounds [12 x [12 x double]], ptr @c, i64 0, i64 %107, !dbg !176
  %109 = load i32, ptr %10, align 4, !dbg !177, !tbaa !56
  %110 = sext i32 %109 to i64, !dbg !176
  %111 = getelementptr inbounds [12 x double], ptr %108, i64 0, i64 %110, !dbg !176
  %112 = load double, ptr %111, align 8, !dbg !176, !tbaa !77
  %113 = load double, ptr %9, align 8, !dbg !178, !tbaa !77
  %114 = fadd double %113, %112, !dbg !179
  store double %114, ptr %9, align 8, !dbg !180, !tbaa !77
  br label %115, !dbg !181

115:                                              ; preds = %105
  %116 = load i32, ptr %10, align 4, !dbg !182, !tbaa !56
  %117 = add nsw i32 %116, 1, !dbg !183
  store i32 %117, ptr %10, align 4, !dbg !184, !tbaa !56
  br label %101, !dbg !174, !llvm.loop !185

118:                                              ; preds = %104
  %119 = load double, ptr %9, align 8, !dbg !188, !tbaa !77
  %120 = load double, ptr getelementptr inbounds nuw (i8, ptr @c, i64 344), align 8, !dbg !189, !tbaa !77
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %119, double noundef %120), !dbg !190
  store i32 0, ptr %1, align 4, !dbg !191
  store i32 1, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !192
  %122 = load i32, ptr %1, align 4, !dbg !193
  ret i32 %122, !dbg !194
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !195 i32 @printf(ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 3, type: !13, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 4, type: !31, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !34, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!33}
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !{!35, !37, !40, !42, !45, !48, !50, !51}
!35 = !DILocalVariable(name: "i", scope: !36, file: !3, line: 5, type: !33)
!36 = distinct !DILexicalBlock(scope: !30, file: !3, line: 5, column: 3)
!37 = !DILocalVariable(name: "j", scope: !38, file: !3, line: 6, type: !33)
!38 = distinct !DILexicalBlock(scope: !39, file: !3, line: 6, column: 5)
!39 = distinct !DILexicalBlock(scope: !36, file: !3, line: 5, column: 3)
!40 = !DILocalVariable(name: "i", scope: !41, file: !3, line: 7, type: !33)
!41 = distinct !DILexicalBlock(scope: !30, file: !3, line: 7, column: 3)
!42 = !DILocalVariable(name: "j", scope: !43, file: !3, line: 8, type: !33)
!43 = distinct !DILexicalBlock(scope: !44, file: !3, line: 8, column: 5)
!44 = distinct !DILexicalBlock(scope: !41, file: !3, line: 7, column: 3)
!45 = !DILocalVariable(name: "s", scope: !46, file: !3, line: 9, type: !14)
!46 = distinct !DILexicalBlock(scope: !47, file: !3, line: 8, column: 33)
!47 = distinct !DILexicalBlock(scope: !43, file: !3, line: 8, column: 5)
!48 = !DILocalVariable(name: "k", scope: !49, file: !3, line: 10, type: !33)
!49 = distinct !DILexicalBlock(scope: !46, file: !3, line: 10, column: 7)
!50 = !DILocalVariable(name: "tr", scope: !30, file: !3, line: 13, type: !14)
!51 = !DILocalVariable(name: "i", scope: !52, file: !3, line: 14, type: !33)
!52 = distinct !DILexicalBlock(scope: !30, file: !3, line: 14, column: 3)
!53 = !DILocation(line: 5, column: 8, scope: !36)
!54 = !DILocation(line: 5, column: 12, scope: !36)
!55 = !DILocation(line: 5, column: 12, scope: !36, atomGroup: 1, atomRank: 1)
!56 = !{!27, !27, i64 0}
!57 = !DILocation(line: 5, column: 19, scope: !39)
!58 = !DILocation(line: 5, column: 21, scope: !39, atomGroup: 2, atomRank: 1)
!59 = !DILocation(line: 5, column: 3, scope: !36, atomGroup: 3, atomRank: 1)
!60 = !DILocation(line: 5, column: 3, scope: !39)
!61 = !DILocation(line: 6, column: 10, scope: !38)
!62 = !DILocation(line: 6, column: 14, scope: !38)
!63 = !DILocation(line: 6, column: 14, scope: !38, atomGroup: 4, atomRank: 1)
!64 = !DILocation(line: 6, column: 21, scope: !65)
!65 = distinct !DILexicalBlock(scope: !38, file: !3, line: 6, column: 5)
!66 = !DILocation(line: 6, column: 23, scope: !65, atomGroup: 5, atomRank: 1)
!67 = !DILocation(line: 6, column: 5, scope: !38, atomGroup: 6, atomRank: 1)
!68 = !DILocation(line: 6, column: 5, scope: !65)
!69 = !DILocation(line: 6, column: 45, scope: !70)
!70 = distinct !DILexicalBlock(scope: !65, file: !3, line: 6, column: 33)
!71 = !DILocation(line: 6, column: 49, scope: !70)
!72 = !DILocation(line: 6, column: 47, scope: !70, atomGroup: 7, atomRank: 2)
!73 = !DILocation(line: 6, column: 37, scope: !70)
!74 = !DILocation(line: 6, column: 35, scope: !70)
!75 = !DILocation(line: 6, column: 40, scope: !70)
!76 = !DILocation(line: 6, column: 43, scope: !70, atomGroup: 7, atomRank: 1)
!77 = !{!78, !78, i64 0}
!78 = !{!"double", !28, i64 0}
!79 = !DILocation(line: 6, column: 69, scope: !70)
!80 = !DILocation(line: 6, column: 74, scope: !70)
!81 = !DILocation(line: 6, column: 71, scope: !70)
!82 = !DILocation(line: 6, column: 68, scope: !70)
!83 = !DILocation(line: 6, column: 68, scope: !70, atomGroup: 8, atomRank: 2)
!84 = !DILocation(line: 6, column: 60, scope: !70)
!85 = !DILocation(line: 6, column: 58, scope: !70)
!86 = !DILocation(line: 6, column: 63, scope: !70)
!87 = !DILocation(line: 6, column: 66, scope: !70, atomGroup: 8, atomRank: 1)
!88 = !DILocation(line: 6, column: 91, scope: !70, atomGroup: 10, atomRank: 1)
!89 = !DILocation(line: 6, column: 29, scope: !65)
!90 = !DILocation(line: 6, column: 29, scope: !65, atomGroup: 9, atomRank: 2)
!91 = !DILocation(line: 6, column: 29, scope: !65, atomGroup: 9, atomRank: 1)
!92 = distinct !{!92, !93, !94, !95}
!93 = !DILocation(line: 6, column: 5, scope: !38)
!94 = !DILocation(line: 6, column: 91, scope: !38)
!95 = !{!"llvm.loop.mustprogress"}
!96 = !DILocation(line: 6, column: 91, scope: !38, atomGroup: 12, atomRank: 1)
!97 = !DILocation(line: 5, column: 27, scope: !39)
!98 = !DILocation(line: 5, column: 27, scope: !39, atomGroup: 11, atomRank: 2)
!99 = !DILocation(line: 5, column: 27, scope: !39, atomGroup: 11, atomRank: 1)
!100 = distinct !{!100, !101, !102, !95}
!101 = !DILocation(line: 5, column: 3, scope: !36)
!102 = !DILocation(line: 6, column: 91, scope: !36)
!103 = !DILocation(line: 7, column: 8, scope: !41)
!104 = !DILocation(line: 7, column: 12, scope: !41)
!105 = !DILocation(line: 7, column: 12, scope: !41, atomGroup: 13, atomRank: 1)
!106 = !DILocation(line: 7, column: 19, scope: !44)
!107 = !DILocation(line: 7, column: 21, scope: !44, atomGroup: 14, atomRank: 1)
!108 = !DILocation(line: 7, column: 3, scope: !41, atomGroup: 15, atomRank: 1)
!109 = !DILocation(line: 7, column: 3, scope: !44)
!110 = !DILocation(line: 8, column: 10, scope: !43)
!111 = !DILocation(line: 8, column: 14, scope: !43)
!112 = !DILocation(line: 8, column: 14, scope: !43, atomGroup: 16, atomRank: 1)
!113 = !DILocation(line: 8, column: 21, scope: !47)
!114 = !DILocation(line: 8, column: 23, scope: !47, atomGroup: 17, atomRank: 1)
!115 = !DILocation(line: 8, column: 5, scope: !43, atomGroup: 18, atomRank: 1)
!116 = !DILocation(line: 8, column: 5, scope: !47)
!117 = !DILocation(line: 9, column: 7, scope: !46)
!118 = !DILocation(line: 9, column: 14, scope: !46)
!119 = !DILocation(line: 9, column: 14, scope: !46, atomGroup: 19, atomRank: 1)
!120 = !DILocation(line: 10, column: 12, scope: !49)
!121 = !DILocation(line: 10, column: 16, scope: !49)
!122 = !DILocation(line: 10, column: 16, scope: !49, atomGroup: 20, atomRank: 1)
!123 = !DILocation(line: 10, column: 23, scope: !124)
!124 = distinct !DILexicalBlock(scope: !49, file: !3, line: 10, column: 7)
!125 = !DILocation(line: 10, column: 25, scope: !124, atomGroup: 21, atomRank: 1)
!126 = !DILocation(line: 10, column: 7, scope: !49, atomGroup: 22, atomRank: 1)
!127 = !DILocation(line: 10, column: 7, scope: !124)
!128 = !DILocation(line: 10, column: 42, scope: !124)
!129 = !DILocation(line: 10, column: 40, scope: !124)
!130 = !DILocation(line: 10, column: 45, scope: !124)
!131 = !DILocation(line: 10, column: 52, scope: !124)
!132 = !DILocation(line: 10, column: 50, scope: !124)
!133 = !DILocation(line: 10, column: 55, scope: !124)
!134 = !DILocation(line: 10, column: 37, scope: !124)
!135 = !DILocation(line: 10, column: 37, scope: !124, atomGroup: 23, atomRank: 2)
!136 = !DILocation(line: 10, column: 37, scope: !124, atomGroup: 23, atomRank: 1)
!137 = !DILocation(line: 10, column: 35, scope: !124, atomGroup: 25, atomRank: 1)
!138 = !DILocation(line: 10, column: 31, scope: !124)
!139 = !DILocation(line: 10, column: 31, scope: !124, atomGroup: 24, atomRank: 2)
!140 = !DILocation(line: 10, column: 31, scope: !124, atomGroup: 24, atomRank: 1)
!141 = distinct !{!141, !142, !143, !95}
!142 = !DILocation(line: 10, column: 7, scope: !49)
!143 = !DILocation(line: 10, column: 56, scope: !49)
!144 = !DILocation(line: 11, column: 17, scope: !46, atomGroup: 26, atomRank: 2)
!145 = !DILocation(line: 11, column: 9, scope: !46)
!146 = !DILocation(line: 11, column: 7, scope: !46)
!147 = !DILocation(line: 11, column: 12, scope: !46)
!148 = !DILocation(line: 11, column: 15, scope: !46, atomGroup: 26, atomRank: 1)
!149 = !DILocation(line: 12, column: 5, scope: !47)
!150 = !DILocation(line: 12, column: 5, scope: !46, atomGroup: 28, atomRank: 1)
!151 = !DILocation(line: 8, column: 29, scope: !47)
!152 = !DILocation(line: 8, column: 29, scope: !47, atomGroup: 27, atomRank: 2)
!153 = !DILocation(line: 8, column: 29, scope: !47, atomGroup: 27, atomRank: 1)
!154 = distinct !{!154, !155, !156, !95}
!155 = !DILocation(line: 8, column: 5, scope: !43)
!156 = !DILocation(line: 12, column: 5, scope: !43)
!157 = !DILocation(line: 12, column: 5, scope: !43, atomGroup: 30, atomRank: 1)
!158 = !DILocation(line: 7, column: 27, scope: !44)
!159 = !DILocation(line: 7, column: 27, scope: !44, atomGroup: 29, atomRank: 2)
!160 = !DILocation(line: 7, column: 27, scope: !44, atomGroup: 29, atomRank: 1)
!161 = distinct !{!161, !162, !163, !95}
!162 = !DILocation(line: 7, column: 3, scope: !41)
!163 = !DILocation(line: 12, column: 5, scope: !41)
!164 = !DILocation(line: 13, column: 3, scope: !30)
!165 = !DILocation(line: 13, column: 10, scope: !30)
!166 = !DILocation(line: 13, column: 10, scope: !30, atomGroup: 31, atomRank: 1)
!167 = !DILocation(line: 14, column: 8, scope: !52)
!168 = !DILocation(line: 14, column: 12, scope: !52)
!169 = !DILocation(line: 14, column: 12, scope: !52, atomGroup: 32, atomRank: 1)
!170 = !DILocation(line: 14, column: 19, scope: !171)
!171 = distinct !DILexicalBlock(scope: !52, file: !3, line: 14, column: 3)
!172 = !DILocation(line: 14, column: 21, scope: !171, atomGroup: 33, atomRank: 1)
!173 = !DILocation(line: 14, column: 3, scope: !52, atomGroup: 34, atomRank: 1)
!174 = !DILocation(line: 14, column: 3, scope: !171)
!175 = !DILocation(line: 14, column: 39, scope: !171)
!176 = !DILocation(line: 14, column: 37, scope: !171)
!177 = !DILocation(line: 14, column: 42, scope: !171)
!178 = !DILocation(line: 14, column: 34, scope: !171)
!179 = !DILocation(line: 14, column: 34, scope: !171, atomGroup: 35, atomRank: 2)
!180 = !DILocation(line: 14, column: 34, scope: !171, atomGroup: 35, atomRank: 1)
!181 = !DILocation(line: 14, column: 31, scope: !171, atomGroup: 37, atomRank: 1)
!182 = !DILocation(line: 14, column: 27, scope: !171)
!183 = !DILocation(line: 14, column: 27, scope: !171, atomGroup: 36, atomRank: 2)
!184 = !DILocation(line: 14, column: 27, scope: !171, atomGroup: 36, atomRank: 1)
!185 = distinct !{!185, !186, !187, !95}
!186 = !DILocation(line: 14, column: 3, scope: !52)
!187 = !DILocation(line: 14, column: 43, scope: !52)
!188 = !DILocation(line: 15, column: 25, scope: !30)
!189 = !DILocation(line: 15, column: 29, scope: !30)
!190 = !DILocation(line: 15, column: 3, scope: !30)
!191 = !DILocation(line: 16, column: 3, scope: !30, atomGroup: 38, atomRank: 1)
!192 = !DILocation(line: 17, column: 1, scope: !30)
!193 = !DILocation(line: 17, column: 1, scope: !30, atomGroup: 39, atomRank: 2)
!194 = !DILocation(line: 17, column: 1, scope: !30, atomGroup: 39, atomRank: 1)
!195 = !DISubprogram(name: "printf", scope: !196, file: !196, line: 370, type: !197, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!196 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!197 = !DISubroutineType(types: !198)
!198 = !{!33, !199, null}
!199 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !200)
!200 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !201, size: 64)
!201 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
