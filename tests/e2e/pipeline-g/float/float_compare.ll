; @source: tests/e2e/src/float/float_compare.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/float_compare.c'
source_filename = "tests/e2e/src/float/float_compare.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d%d%d%d%d%d\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [9 x i8] c" %d%d%d\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !27 {
  %1 = alloca i32, align 4
  %2 = alloca [6 x double], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca float, align 4
  %9 = alloca float, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !48
    #dbg_declare(ptr %2, !32, !DIExpression(), !49)
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 48, i1 false), !dbg !50
  %10 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 0, !dbg !49
  store double -1.000000e+00, ptr %10, align 16, !dbg !50
  %11 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 2, !dbg !49
  store double -0.000000e+00, ptr %11, align 16, !dbg !50
  %12 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 3, !dbg !49
  store double 1.000000e+00, ptr %12, align 8, !dbg !50
  %13 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 4, !dbg !49
  store double +inf, ptr %13, align 16, !dbg !50
  %14 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 5, !dbg !49
  store double +qnan, ptr %14, align 8, !dbg !50
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !51
    #dbg_declare(ptr %3, !37, !DIExpression(), !52)
  store i32 0, ptr %3, align 4, !dbg !53, !tbaa !54
  br label %15, !dbg !51

15:                                               ; preds = %83, %0
  %16 = load i32, ptr %3, align 4, !dbg !55, !tbaa !54
  %17 = icmp slt i32 %16, 6, !dbg !56
  br i1 %17, label %19, label %18, !dbg !57

18:                                               ; preds = %15
  store i32 2, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !58
  br label %86

19:                                               ; preds = %15
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !59
    #dbg_declare(ptr %5, !39, !DIExpression(), !60)
  store i32 0, ptr %5, align 4, !dbg !61, !tbaa !54
  br label %20, !dbg !59

20:                                               ; preds = %79, %19
  %21 = load i32, ptr %5, align 4, !dbg !62, !tbaa !54
  %22 = icmp slt i32 %21, 6, !dbg !63
  br i1 %22, label %24, label %23, !dbg !64

23:                                               ; preds = %20
  store i32 5, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !65
  br label %82

24:                                               ; preds = %20
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !66
    #dbg_declare(ptr %6, !42, !DIExpression(), !67)
  %25 = load i32, ptr %3, align 4, !dbg !68, !tbaa !54
  %26 = sext i32 %25 to i64, !dbg !69
  %27 = getelementptr inbounds [6 x double], ptr %2, i64 0, i64 %26, !dbg !69
  %28 = load double, ptr %27, align 8, !dbg !70, !tbaa !71
  store double %28, ptr %6, align 8, !dbg !73, !tbaa !71
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !66
    #dbg_declare(ptr %7, !45, !DIExpression(), !74)
  %29 = load i32, ptr %5, align 4, !dbg !75, !tbaa !54
  %30 = sext i32 %29 to i64, !dbg !76
  %31 = getelementptr inbounds [6 x double], ptr %2, i64 0, i64 %30, !dbg !76
  %32 = load double, ptr %31, align 8, !dbg !77, !tbaa !71
  store double %32, ptr %7, align 8, !dbg !78, !tbaa !71
  %33 = load double, ptr %6, align 8, !dbg !79, !tbaa !71
  %34 = load double, ptr %7, align 8, !dbg !80, !tbaa !71
  %35 = fcmp olt double %33, %34, !dbg !81
  %36 = zext i1 %35 to i32, !dbg !81
  %37 = load double, ptr %6, align 8, !dbg !82, !tbaa !71
  %38 = load double, ptr %7, align 8, !dbg !83, !tbaa !71
  %39 = fcmp ole double %37, %38, !dbg !84
  %40 = zext i1 %39 to i32, !dbg !84
  %41 = load double, ptr %6, align 8, !dbg !85, !tbaa !71
  %42 = load double, ptr %7, align 8, !dbg !86, !tbaa !71
  %43 = fcmp ogt double %41, %42, !dbg !87
  %44 = zext i1 %43 to i32, !dbg !87
  %45 = load double, ptr %6, align 8, !dbg !88, !tbaa !71
  %46 = load double, ptr %7, align 8, !dbg !89, !tbaa !71
  %47 = fcmp oge double %45, %46, !dbg !90
  %48 = zext i1 %47 to i32, !dbg !90
  %49 = load double, ptr %6, align 8, !dbg !91, !tbaa !71
  %50 = load double, ptr %7, align 8, !dbg !92, !tbaa !71
  %51 = fcmp oeq double %49, %50, !dbg !93
  %52 = zext i1 %51 to i32, !dbg !93
  %53 = load double, ptr %6, align 8, !dbg !94, !tbaa !71
  %54 = load double, ptr %7, align 8, !dbg !95, !tbaa !71
  %55 = fcmp une double %53, %54, !dbg !96
  %56 = zext i1 %55 to i32, !dbg !96
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %36, i32 noundef %40, i32 noundef %44, i32 noundef %48, i32 noundef %52, i32 noundef %56), !dbg !97
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !98
    #dbg_declare(ptr %8, !46, !DIExpression(), !99)
  %58 = load double, ptr %6, align 8, !dbg !100, !tbaa !71
  %59 = fptrunc double %58 to float, !dbg !101
  store float %59, ptr %8, align 4, !dbg !102, !tbaa !103
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !98
    #dbg_declare(ptr %9, !47, !DIExpression(), !105)
  %60 = load double, ptr %7, align 8, !dbg !106, !tbaa !71
  %61 = fptrunc double %60 to float, !dbg !107
  store float %61, ptr %9, align 4, !dbg !108, !tbaa !103
  %62 = load float, ptr %8, align 4, !dbg !109, !tbaa !103
  %63 = load float, ptr %9, align 4, !dbg !110, !tbaa !103
  %64 = fcmp olt float %62, %63, !dbg !111
  %65 = zext i1 %64 to i32, !dbg !111
  %66 = load float, ptr %8, align 4, !dbg !112, !tbaa !103
  %67 = load float, ptr %9, align 4, !dbg !113, !tbaa !103
  %68 = fcmp oeq float %66, %67, !dbg !114
  %69 = zext i1 %68 to i32, !dbg !114
  %70 = load float, ptr %8, align 4, !dbg !115, !tbaa !103
  %71 = call i1 @llvm.is.fpclass.f32(float %70, /* (nan) */ i32 3), !dbg !116
  br i1 %71, label %75, label %72, !dbg !117

72:                                               ; preds = %24
  %73 = load float, ptr %9, align 4, !dbg !118, !tbaa !103
  %74 = call i1 @llvm.is.fpclass.f32(float %73, /* (nan) */ i32 3), !dbg !119
  br label %75, !dbg !120

75:                                               ; preds = %72, %24
  %76 = phi i1 [ true, %24 ], [ %74, %72 ]
  %77 = zext i1 %76 to i32, !dbg !120
  %78 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %65, i32 noundef %69, i32 noundef %77), !dbg !121
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !122
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !122
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !122
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !122
  br label %79, !dbg !123

79:                                               ; preds = %75
  %80 = load i32, ptr %5, align 4, !dbg !124, !tbaa !54
  %81 = add nsw i32 %80, 1, !dbg !125
  store i32 %81, ptr %5, align 4, !dbg !126, !tbaa !54
  br label %20, !dbg !65, !llvm.loop !127

82:                                               ; preds = %23
  br label %83, !dbg !131

83:                                               ; preds = %82
  %84 = load i32, ptr %3, align 4, !dbg !132, !tbaa !54
  %85 = add nsw i32 %84, 1, !dbg !133
  store i32 %85, ptr %3, align 4, !dbg !134, !tbaa !54
  br label %15, !dbg !58, !llvm.loop !135

86:                                               ; preds = %18
  store i32 0, ptr %1, align 4, !dbg !138
  store i32 1, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !139
  %87 = load i32, ptr %1, align 4, !dbg !140
  ret i32 %87, !dbg !141
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

declare !dbg !142 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f32(float, i32 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/float_compare.c", directory: ".", checksumkind: CSK_MD5, checksum: "c6256903a738c4cb6973f93fd48bbab1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 9)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !28, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !{!32, !37, !39, !42, !45, !46, !47}
!32 = !DILocalVariable(name: "vals", scope: !27, file: !2, line: 4, type: !33)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 384, elements: !35)
!34 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!35 = !{!36}
!36 = !DISubrange(count: 6)
!37 = !DILocalVariable(name: "i", scope: !38, file: !2, line: 5, type: !30)
!38 = distinct !DILexicalBlock(scope: !27, file: !2, line: 5, column: 3)
!39 = !DILocalVariable(name: "j", scope: !40, file: !2, line: 6, type: !30)
!40 = distinct !DILexicalBlock(scope: !41, file: !2, line: 6, column: 5)
!41 = distinct !DILexicalBlock(scope: !38, file: !2, line: 5, column: 3)
!42 = !DILocalVariable(name: "a", scope: !43, file: !2, line: 7, type: !34)
!43 = distinct !DILexicalBlock(scope: !44, file: !2, line: 6, column: 33)
!44 = distinct !DILexicalBlock(scope: !40, file: !2, line: 6, column: 5)
!45 = !DILocalVariable(name: "b", scope: !43, file: !2, line: 7, type: !34)
!46 = !DILocalVariable(name: "fa", scope: !43, file: !2, line: 9, type: !14)
!47 = !DILocalVariable(name: "fb", scope: !43, file: !2, line: 9, type: !14)
!48 = !DILocation(line: 4, column: 3, scope: !27)
!49 = !DILocation(line: 4, column: 10, scope: !27)
!50 = !DILocation(line: 4, column: 10, scope: !27, atomGroup: 1, atomRank: 1)
!51 = !DILocation(line: 5, column: 8, scope: !38)
!52 = !DILocation(line: 5, column: 12, scope: !38)
!53 = !DILocation(line: 5, column: 12, scope: !38, atomGroup: 2, atomRank: 1)
!54 = !{!24, !24, i64 0}
!55 = !DILocation(line: 5, column: 19, scope: !41)
!56 = !DILocation(line: 5, column: 21, scope: !41, atomGroup: 3, atomRank: 1)
!57 = !DILocation(line: 5, column: 3, scope: !38, atomGroup: 4, atomRank: 1)
!58 = !DILocation(line: 5, column: 3, scope: !41)
!59 = !DILocation(line: 6, column: 10, scope: !40)
!60 = !DILocation(line: 6, column: 14, scope: !40)
!61 = !DILocation(line: 6, column: 14, scope: !40, atomGroup: 5, atomRank: 1)
!62 = !DILocation(line: 6, column: 21, scope: !44)
!63 = !DILocation(line: 6, column: 23, scope: !44, atomGroup: 6, atomRank: 1)
!64 = !DILocation(line: 6, column: 5, scope: !40, atomGroup: 7, atomRank: 1)
!65 = !DILocation(line: 6, column: 5, scope: !44)
!66 = !DILocation(line: 7, column: 7, scope: !43)
!67 = !DILocation(line: 7, column: 14, scope: !43)
!68 = !DILocation(line: 7, column: 23, scope: !43)
!69 = !DILocation(line: 7, column: 18, scope: !43)
!70 = !DILocation(line: 7, column: 18, scope: !43, atomGroup: 8, atomRank: 2)
!71 = !{!72, !72, i64 0}
!72 = !{!"double", !25, i64 0}
!73 = !DILocation(line: 7, column: 14, scope: !43, atomGroup: 8, atomRank: 1)
!74 = !DILocation(line: 7, column: 27, scope: !43)
!75 = !DILocation(line: 7, column: 36, scope: !43)
!76 = !DILocation(line: 7, column: 31, scope: !43)
!77 = !DILocation(line: 7, column: 31, scope: !43, atomGroup: 9, atomRank: 2)
!78 = !DILocation(line: 7, column: 27, scope: !43, atomGroup: 9, atomRank: 1)
!79 = !DILocation(line: 8, column: 30, scope: !43)
!80 = !DILocation(line: 8, column: 34, scope: !43)
!81 = !DILocation(line: 8, column: 32, scope: !43)
!82 = !DILocation(line: 8, column: 37, scope: !43)
!83 = !DILocation(line: 8, column: 42, scope: !43)
!84 = !DILocation(line: 8, column: 39, scope: !43)
!85 = !DILocation(line: 8, column: 45, scope: !43)
!86 = !DILocation(line: 8, column: 49, scope: !43)
!87 = !DILocation(line: 8, column: 47, scope: !43)
!88 = !DILocation(line: 8, column: 52, scope: !43)
!89 = !DILocation(line: 8, column: 57, scope: !43)
!90 = !DILocation(line: 8, column: 54, scope: !43)
!91 = !DILocation(line: 8, column: 60, scope: !43)
!92 = !DILocation(line: 8, column: 65, scope: !43)
!93 = !DILocation(line: 8, column: 62, scope: !43)
!94 = !DILocation(line: 8, column: 68, scope: !43)
!95 = !DILocation(line: 8, column: 73, scope: !43)
!96 = !DILocation(line: 8, column: 70, scope: !43)
!97 = !DILocation(line: 8, column: 7, scope: !43)
!98 = !DILocation(line: 9, column: 7, scope: !43)
!99 = !DILocation(line: 9, column: 13, scope: !43)
!100 = !DILocation(line: 9, column: 25, scope: !43, atomGroup: 10, atomRank: 3)
!101 = !DILocation(line: 9, column: 18, scope: !43, atomGroup: 10, atomRank: 2)
!102 = !DILocation(line: 9, column: 13, scope: !43, atomGroup: 10, atomRank: 1)
!103 = !{!104, !104, i64 0}
!104 = !{!"float", !25, i64 0}
!105 = !DILocation(line: 9, column: 28, scope: !43)
!106 = !DILocation(line: 9, column: 40, scope: !43, atomGroup: 11, atomRank: 3)
!107 = !DILocation(line: 9, column: 33, scope: !43, atomGroup: 11, atomRank: 2)
!108 = !DILocation(line: 9, column: 28, scope: !43, atomGroup: 11, atomRank: 1)
!109 = !DILocation(line: 10, column: 27, scope: !43)
!110 = !DILocation(line: 10, column: 32, scope: !43)
!111 = !DILocation(line: 10, column: 30, scope: !43)
!112 = !DILocation(line: 10, column: 36, scope: !43)
!113 = !DILocation(line: 10, column: 42, scope: !43)
!114 = !DILocation(line: 10, column: 39, scope: !43)
!115 = !DILocation(line: 10, column: 52, scope: !43)
!116 = !DILocation(line: 10, column: 46, scope: !43, atomGroup: 12, atomRank: 2)
!117 = !DILocation(line: 10, column: 56, scope: !43, atomGroup: 12, atomRank: 1)
!118 = !DILocation(line: 10, column: 65, scope: !43)
!119 = !DILocation(line: 10, column: 59, scope: !43)
!120 = !DILocation(line: 10, column: 56, scope: !43)
!121 = !DILocation(line: 10, column: 7, scope: !43)
!122 = !DILocation(line: 11, column: 5, scope: !44)
!123 = !DILocation(line: 11, column: 5, scope: !43, atomGroup: 14, atomRank: 1)
!124 = !DILocation(line: 6, column: 29, scope: !44)
!125 = !DILocation(line: 6, column: 29, scope: !44, atomGroup: 13, atomRank: 2)
!126 = !DILocation(line: 6, column: 29, scope: !44, atomGroup: 13, atomRank: 1)
!127 = distinct !{!127, !128, !129, !130}
!128 = !DILocation(line: 6, column: 5, scope: !40)
!129 = !DILocation(line: 11, column: 5, scope: !40)
!130 = !{!"llvm.loop.mustprogress"}
!131 = !DILocation(line: 11, column: 5, scope: !40, atomGroup: 16, atomRank: 1)
!132 = !DILocation(line: 5, column: 27, scope: !41)
!133 = !DILocation(line: 5, column: 27, scope: !41, atomGroup: 15, atomRank: 2)
!134 = !DILocation(line: 5, column: 27, scope: !41, atomGroup: 15, atomRank: 1)
!135 = distinct !{!135, !136, !137, !130}
!136 = !DILocation(line: 5, column: 3, scope: !38)
!137 = !DILocation(line: 11, column: 5, scope: !38)
!138 = !DILocation(line: 12, column: 3, scope: !27, atomGroup: 17, atomRank: 1)
!139 = !DILocation(line: 13, column: 1, scope: !27)
!140 = !DILocation(line: 13, column: 1, scope: !27, atomGroup: 18, atomRank: 2)
!141 = !DILocation(line: 13, column: 1, scope: !27, atomGroup: 18, atomRank: 1)
!142 = !DISubprogram(name: "printf", scope: !143, file: !143, line: 370, type: !144, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!143 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!144 = !DISubroutineType(types: !145)
!145 = !{!30, !146, null}
!146 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !147)
!147 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !148, size: 64)
!148 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
