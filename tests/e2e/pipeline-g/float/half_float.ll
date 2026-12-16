; @source: tests/e2e/src/float/half_float.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/half_float.c'
source_filename = "tests/e2e/src/float/half_float.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@fs = internal global [10 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float 3.333330e-01, float -2.750000e+00, float 6.550400e+04, float 7.000000e+04, float f0x3727C5AC, float 6.100000e-05, float f0x322BCC77], align 16, !dbg !0
@.str = private unnamed_addr constant [20 x i8] c"%d: %a %a %a %d %d\0A\00", align 1, !dbg !10
@.str.1 = private unnamed_addr constant [8 x i8] c"acc %a\0A\00", align 1, !dbg !16
@.str.2 = private unnamed_addr constant [15 x i8] c"i %d %a %a %a\0A\00", align 1, !dbg !21

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !42 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca half, align 2
  %4 = alloca i32, align 4
  %5 = alloca half, align 2
  %6 = alloca i32, align 4
  %7 = alloca half, align 2
  %8 = alloca half, align 2
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !59
    #dbg_declare(ptr %2, !46, !DIExpression(), !60)
  store i32 10, ptr %2, align 4, !dbg !61, !tbaa !62
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !63
    #dbg_declare(ptr %3, !47, !DIExpression(), !64)
  store half 0.000000e+00, ptr %3, align 2, !dbg !65, !tbaa !66
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !68
    #dbg_declare(ptr %4, !48, !DIExpression(), !69)
  store i32 0, ptr %4, align 4, !dbg !70, !tbaa !62
  br label %9, !dbg !68

9:                                                ; preds = %48, %0
  %10 = load i32, ptr %4, align 4, !dbg !71, !tbaa !62
  %11 = load i32, ptr %2, align 4, !dbg !72, !tbaa !62
  %12 = icmp slt i32 %10, %11, !dbg !73
  br i1 %12, label %14, label %13, !dbg !74

13:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !75
  br label %51

14:                                               ; preds = %9
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !76
    #dbg_declare(ptr %5, !50, !DIExpression(), !77)
  %15 = load i32, ptr %4, align 4, !dbg !78, !tbaa !62
  %16 = sext i32 %15 to i64, !dbg !79
  %17 = getelementptr inbounds [10 x float], ptr @fs, i64 0, i64 %16, !dbg !79
  %18 = load volatile float, ptr %17, align 4, !dbg !80, !tbaa !81
  %19 = fptrunc float %18 to half, !dbg !83
  store half %19, ptr %5, align 2, !dbg !84, !tbaa !66
  %20 = load half, ptr %5, align 2, !dbg !85, !tbaa !66
  %21 = load half, ptr %3, align 2, !dbg !86, !tbaa !66
  %22 = call half @mad(half noundef %20, half noundef 5.000000e-01, half noundef %21), !dbg !87
  store half %22, ptr %3, align 2, !dbg !88, !tbaa !66
  %23 = load i32, ptr %4, align 4, !dbg !89, !tbaa !62
  %24 = load half, ptr %5, align 2, !dbg !90, !tbaa !66
  %25 = fpext half %24 to double, !dbg !91
  %26 = load half, ptr %5, align 2, !dbg !92, !tbaa !66
  %27 = call half @neg(half noundef %26), !dbg !93
  %28 = fpext half %27 to double, !dbg !94
  %29 = load half, ptr %5, align 2, !dbg !95, !tbaa !66
  %30 = fpext half %29 to float, !dbg !96
  %31 = fdiv float %30, 3.000000e+00, !dbg !96
  %32 = fptrunc float %31 to half, !dbg !96
  %33 = fpext half %32 to double, !dbg !97
  %34 = load half, ptr %5, align 2, !dbg !98, !tbaa !66
  %35 = fcmp olt half %34, 3.000000e+04, !dbg !99
  br i1 %35, label %36, label %42, !dbg !100

36:                                               ; preds = %14
  %37 = load half, ptr %5, align 2, !dbg !101, !tbaa !66
  %38 = fcmp ogt half %37, -3.000000e+04, !dbg !102
  br i1 %38, label %39, label %42, !dbg !103

39:                                               ; preds = %36
  %40 = load half, ptr %5, align 2, !dbg !104, !tbaa !66
  %41 = fptosi half %40 to i32, !dbg !105
  br label %43, !dbg !106

42:                                               ; preds = %36, %14
  br label %43, !dbg !106

43:                                               ; preds = %42, %39
  %44 = phi i32 [ %41, %39 ], [ 0, %42 ], !dbg !106
  %45 = load half, ptr %5, align 2, !dbg !107, !tbaa !66
  %46 = call i32 @less(half noundef %45, half noundef 1.000000e+00), !dbg !108
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, double noundef %25, double noundef %28, double noundef %33, i32 noundef %44, i32 noundef %46), !dbg !109
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !110
  br label %48, !dbg !111

48:                                               ; preds = %43
  %49 = load i32, ptr %4, align 4, !dbg !112, !tbaa !62
  %50 = add nsw i32 %49, 1, !dbg !113
  store i32 %50, ptr %4, align 4, !dbg !114, !tbaa !62
  br label %9, !dbg !75, !llvm.loop !115

51:                                               ; preds = %13
  %52 = load half, ptr %3, align 2, !dbg !119, !tbaa !66
  %53 = fpext half %52 to double, !dbg !120
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %53), !dbg !121
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !122
    #dbg_declare(ptr %6, !53, !DIExpression(), !123)
  store i32 -3, ptr %6, align 4, !dbg !124, !tbaa !62
  br label %55, !dbg !122

55:                                               ; preds = %77, %51
  %56 = load i32, ptr %6, align 4, !dbg !125, !tbaa !62
  %57 = icmp sle i32 %56, 3, !dbg !126
  br i1 %57, label %59, label %58, !dbg !127

58:                                               ; preds = %55
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !128
  br label %80

59:                                               ; preds = %55
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !129
    #dbg_declare(ptr %7, !55, !DIExpression(), !130)
  %60 = load i32, ptr %6, align 4, !dbg !131, !tbaa !62
  %61 = mul nsw i32 %60, 1000, !dbg !132
  %62 = sitofp i32 %61 to half, !dbg !133
  store half %62, ptr %7, align 2, !dbg !134, !tbaa !66
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !135
    #dbg_declare(ptr %8, !58, !DIExpression(), !136)
  %63 = load i32, ptr %6, align 4, !dbg !137, !tbaa !62
  %64 = sitofp i32 %63 to double, !dbg !137
  %65 = fmul double %64, 1.000000e-01, !dbg !138
  %66 = fptrunc double %65 to half, !dbg !139
  store half %66, ptr %8, align 2, !dbg !140, !tbaa !66
  %67 = load i32, ptr %6, align 4, !dbg !141, !tbaa !62
  %68 = load half, ptr %7, align 2, !dbg !142, !tbaa !66
  %69 = fpext half %68 to double, !dbg !143
  %70 = load half, ptr %8, align 2, !dbg !144, !tbaa !66
  %71 = fpext half %70 to double, !dbg !145
  %72 = load i32, ptr %6, align 4, !dbg !146, !tbaa !62
  %73 = add nsw i32 %72, 3, !dbg !147
  %74 = uitofp i32 %73 to half, !dbg !148
  %75 = fpext half %74 to double, !dbg !149
  %76 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %67, double noundef %69, double noundef %71, double noundef %75), !dbg !150
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !151
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !151
  br label %77, !dbg !152

77:                                               ; preds = %59
  %78 = load i32, ptr %6, align 4, !dbg !153, !tbaa !62
  %79 = add nsw i32 %78, 1, !dbg !154
  store i32 %79, ptr %6, align 4, !dbg !155, !tbaa !62
  br label %55, !dbg !128, !llvm.loop !156

80:                                               ; preds = %58
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !159
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !159
  ret i32 0, !dbg !160
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal half @mad(half noundef %0, half noundef %1, half noundef %2) #0 !dbg !161 {
  %4 = alloca half, align 2
  %5 = alloca half, align 2
  %6 = alloca half, align 2
  store half %0, ptr %4, align 2, !tbaa !66
    #dbg_declare(ptr %4, !165, !DIExpression(), !168)
  store half %1, ptr %5, align 2, !tbaa !66
    #dbg_declare(ptr %5, !166, !DIExpression(), !169)
  store half %2, ptr %6, align 2, !tbaa !66
    #dbg_declare(ptr %6, !167, !DIExpression(), !170)
  %7 = load half, ptr %4, align 2, !dbg !171, !tbaa !66
  %8 = fpext half %7 to float, !dbg !172
  %9 = load half, ptr %5, align 2, !dbg !173, !tbaa !66
  %10 = fpext half %9 to float, !dbg !172
  %11 = load half, ptr %6, align 2, !dbg !174, !tbaa !66
  %12 = fpext half %11 to float, !dbg !172
  %13 = call float @llvm.fmuladd.f32(float %8, float %10, float %12), !dbg !175
  %14 = fptrunc float %13 to half, !dbg !176
  ret half %14, !dbg !177
}

declare !dbg !178 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal half @neg(half noundef %0) #0 !dbg !185 {
  %2 = alloca half, align 2
  store half %0, ptr %2, align 2, !tbaa !66
    #dbg_declare(ptr %2, !189, !DIExpression(), !190)
  %3 = load half, ptr %2, align 2, !dbg !191, !tbaa !66
  %4 = fpext half %3 to float, !dbg !192
  %5 = fneg float %4, !dbg !193
  %6 = fptrunc float %5 to half, !dbg !194
  ret half %6, !dbg !195
}

; Function Attrs: nounwind uwtable
define internal i32 @less(half noundef %0, half noundef %1) #0 !dbg !196 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2, !tbaa !66
    #dbg_declare(ptr %3, !200, !DIExpression(), !202)
  store half %1, ptr %4, align 2, !tbaa !66
    #dbg_declare(ptr %4, !201, !DIExpression(), !203)
  %5 = load half, ptr %3, align 2, !dbg !204, !tbaa !66
  %6 = load half, ptr %4, align 2, !dbg !205, !tbaa !66
  %7 = fcmp olt half %5, %6, !dbg !206
  %8 = zext i1 %7 to i32, !dbg !207
  ret i32 %8, !dbg !208
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!31, !32, !33, !34, !35}
!llvm.ident = !{!36}
!llvm.errno.tbaa = !{!37}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "fs", scope: !2, file: !3, line: 9, type: !26, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !9, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/float/half_float.c", directory: ".", checksumkind: CSK_MD5, checksum: "2d7244914aeb801fad3818ca38825cf3")
!4 = !{!5, !6, !7, !8}
!5 = !DIBasicType(name: "_Float16", size: 16, encoding: DW_ATE_float)
!6 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!7 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!8 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!9 = !{!10, !16, !21, !0}
!10 = !DIGlobalVariableExpression(var: !11, expr: !DIExpression())
!11 = distinct !DIGlobalVariable(scope: null, file: !3, line: 17, type: !12, isLocal: true, isDefinition: true)
!12 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 160, elements: !14)
!13 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!14 = !{!15}
!15 = !DISubrange(count: 20)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 20, type: !18, isLocal: true, isDefinition: true)
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 64, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 8)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !3, line: 24, type: !23, isLocal: true, isDefinition: true)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 120, elements: !24)
!24 = !{!25}
!25 = !DISubrange(count: 15)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !27, size: 320, elements: !29)
!27 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !28)
!28 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!29 = !{!30}
!30 = !DISubrange(count: 10)
!31 = !{i32 7, !"Dwarf Version", i32 5}
!32 = !{i32 2, !"Debug Info Version", i32 3}
!33 = !{i32 8, !"PIC Level", i32 2}
!34 = !{i32 7, !"PIE Level", i32 2}
!35 = !{i32 7, !"uwtable", i32 2}
!36 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!37 = !{!38, !39, i64 0}
!38 = !{!"__libc_errno", !39, i64 0}
!39 = !{!"int", !40, i64 0}
!40 = !{!"omnipotent char", !41, i64 0}
!41 = !{!"Simple C/C++ TBAA"}
!42 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 11, type: !43, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !45, keyInstructions: true)
!43 = !DISubroutineType(types: !44)
!44 = !{!7}
!45 = !{!46, !47, !48, !50, !53, !55, !58}
!46 = !DILocalVariable(name: "n", scope: !42, file: !3, line: 12, type: !7)
!47 = !DILocalVariable(name: "acc", scope: !42, file: !3, line: 13, type: !5)
!48 = !DILocalVariable(name: "i", scope: !49, file: !3, line: 14, type: !7)
!49 = distinct !DILexicalBlock(scope: !42, file: !3, line: 14, column: 5)
!50 = !DILocalVariable(name: "h", scope: !51, file: !3, line: 15, type: !5)
!51 = distinct !DILexicalBlock(scope: !52, file: !3, line: 14, column: 33)
!52 = distinct !DILexicalBlock(scope: !49, file: !3, line: 14, column: 5)
!53 = !DILocalVariable(name: "i", scope: !54, file: !3, line: 21, type: !7)
!54 = distinct !DILexicalBlock(scope: !42, file: !3, line: 21, column: 5)
!55 = !DILocalVariable(name: "h", scope: !56, file: !3, line: 22, type: !5)
!56 = distinct !DILexicalBlock(scope: !57, file: !3, line: 21, column: 35)
!57 = distinct !DILexicalBlock(scope: !54, file: !3, line: 21, column: 5)
!58 = !DILocalVariable(name: "d", scope: !56, file: !3, line: 23, type: !5)
!59 = !DILocation(line: 12, column: 5, scope: !42)
!60 = !DILocation(line: 12, column: 9, scope: !42)
!61 = !DILocation(line: 12, column: 9, scope: !42, atomGroup: 1, atomRank: 1)
!62 = !{!39, !39, i64 0}
!63 = !DILocation(line: 13, column: 5, scope: !42)
!64 = !DILocation(line: 13, column: 14, scope: !42)
!65 = !DILocation(line: 13, column: 14, scope: !42, atomGroup: 2, atomRank: 1)
!66 = !{!67, !67, i64 0}
!67 = !{!"_Float16", !40, i64 0}
!68 = !DILocation(line: 14, column: 10, scope: !49)
!69 = !DILocation(line: 14, column: 14, scope: !49)
!70 = !DILocation(line: 14, column: 14, scope: !49, atomGroup: 3, atomRank: 1)
!71 = !DILocation(line: 14, column: 21, scope: !52)
!72 = !DILocation(line: 14, column: 25, scope: !52)
!73 = !DILocation(line: 14, column: 23, scope: !52, atomGroup: 4, atomRank: 1)
!74 = !DILocation(line: 14, column: 5, scope: !49, atomGroup: 5, atomRank: 1)
!75 = !DILocation(line: 14, column: 5, scope: !52)
!76 = !DILocation(line: 15, column: 9, scope: !51)
!77 = !DILocation(line: 15, column: 18, scope: !51)
!78 = !DILocation(line: 15, column: 35, scope: !51)
!79 = !DILocation(line: 15, column: 32, scope: !51)
!80 = !DILocation(line: 15, column: 32, scope: !51, atomGroup: 6, atomRank: 3)
!81 = !{!82, !82, i64 0}
!82 = !{!"float", !40, i64 0}
!83 = !DILocation(line: 15, column: 22, scope: !51, atomGroup: 6, atomRank: 2)
!84 = !DILocation(line: 15, column: 18, scope: !51, atomGroup: 6, atomRank: 1)
!85 = !DILocation(line: 16, column: 19, scope: !51)
!86 = !DILocation(line: 16, column: 38, scope: !51)
!87 = !DILocation(line: 16, column: 15, scope: !51, atomGroup: 7, atomRank: 2)
!88 = !DILocation(line: 16, column: 13, scope: !51, atomGroup: 7, atomRank: 1)
!89 = !DILocation(line: 17, column: 40, scope: !51)
!90 = !DILocation(line: 17, column: 51, scope: !51)
!91 = !DILocation(line: 17, column: 43, scope: !51)
!92 = !DILocation(line: 17, column: 66, scope: !51)
!93 = !DILocation(line: 17, column: 62, scope: !51)
!94 = !DILocation(line: 17, column: 54, scope: !51)
!95 = !DILocation(line: 17, column: 79, scope: !51)
!96 = !DILocation(line: 17, column: 81, scope: !51)
!97 = !DILocation(line: 17, column: 70, scope: !51)
!98 = !DILocation(line: 17, column: 101, scope: !51)
!99 = !DILocation(line: 17, column: 103, scope: !51, atomGroup: 8, atomRank: 2)
!100 = !DILocation(line: 17, column: 124, scope: !51, atomGroup: 8, atomRank: 1)
!101 = !DILocation(line: 17, column: 127, scope: !51)
!102 = !DILocation(line: 17, column: 129, scope: !51, atomGroup: 9, atomRank: 2)
!103 = !DILocation(line: 17, column: 100, scope: !51, atomGroup: 9, atomRank: 1)
!104 = !DILocation(line: 17, column: 159, scope: !51)
!105 = !DILocation(line: 17, column: 154, scope: !51)
!106 = !DILocation(line: 17, column: 100, scope: !51)
!107 = !DILocation(line: 18, column: 21, scope: !51)
!108 = !DILocation(line: 18, column: 16, scope: !51)
!109 = !DILocation(line: 17, column: 9, scope: !51)
!110 = !DILocation(line: 19, column: 5, scope: !52)
!111 = !DILocation(line: 19, column: 5, scope: !51, atomGroup: 11, atomRank: 1)
!112 = !DILocation(line: 14, column: 29, scope: !52)
!113 = !DILocation(line: 14, column: 29, scope: !52, atomGroup: 10, atomRank: 2)
!114 = !DILocation(line: 14, column: 29, scope: !52, atomGroup: 10, atomRank: 1)
!115 = distinct !{!115, !116, !117, !118}
!116 = !DILocation(line: 14, column: 5, scope: !49)
!117 = !DILocation(line: 19, column: 5, scope: !49)
!118 = !{!"llvm.loop.mustprogress"}
!119 = !DILocation(line: 20, column: 32, scope: !42)
!120 = !DILocation(line: 20, column: 24, scope: !42)
!121 = !DILocation(line: 20, column: 5, scope: !42)
!122 = !DILocation(line: 21, column: 10, scope: !54)
!123 = !DILocation(line: 21, column: 14, scope: !54)
!124 = !DILocation(line: 21, column: 14, scope: !54, atomGroup: 12, atomRank: 1)
!125 = !DILocation(line: 21, column: 22, scope: !57)
!126 = !DILocation(line: 21, column: 24, scope: !57, atomGroup: 13, atomRank: 1)
!127 = !DILocation(line: 21, column: 5, scope: !54, atomGroup: 14, atomRank: 1)
!128 = !DILocation(line: 21, column: 5, scope: !57)
!129 = !DILocation(line: 22, column: 9, scope: !56)
!130 = !DILocation(line: 22, column: 18, scope: !56)
!131 = !DILocation(line: 22, column: 33, scope: !56)
!132 = !DILocation(line: 22, column: 35, scope: !56, atomGroup: 15, atomRank: 3)
!133 = !DILocation(line: 22, column: 22, scope: !56, atomGroup: 15, atomRank: 2)
!134 = !DILocation(line: 22, column: 18, scope: !56, atomGroup: 15, atomRank: 1)
!135 = !DILocation(line: 23, column: 9, scope: !56)
!136 = !DILocation(line: 23, column: 18, scope: !56)
!137 = !DILocation(line: 23, column: 33, scope: !56)
!138 = !DILocation(line: 23, column: 35, scope: !56, atomGroup: 16, atomRank: 3)
!139 = !DILocation(line: 23, column: 22, scope: !56, atomGroup: 16, atomRank: 2)
!140 = !DILocation(line: 23, column: 18, scope: !56, atomGroup: 16, atomRank: 1)
!141 = !DILocation(line: 24, column: 35, scope: !56)
!142 = !DILocation(line: 24, column: 46, scope: !56)
!143 = !DILocation(line: 24, column: 38, scope: !56)
!144 = !DILocation(line: 24, column: 57, scope: !56)
!145 = !DILocation(line: 24, column: 49, scope: !56)
!146 = !DILocation(line: 24, column: 89, scope: !56)
!147 = !DILocation(line: 24, column: 91, scope: !56)
!148 = !DILocation(line: 24, column: 68, scope: !56)
!149 = !DILocation(line: 24, column: 60, scope: !56)
!150 = !DILocation(line: 24, column: 9, scope: !56)
!151 = !DILocation(line: 25, column: 5, scope: !57)
!152 = !DILocation(line: 25, column: 5, scope: !56, atomGroup: 18, atomRank: 1)
!153 = !DILocation(line: 21, column: 31, scope: !57)
!154 = !DILocation(line: 21, column: 31, scope: !57, atomGroup: 17, atomRank: 2)
!155 = !DILocation(line: 21, column: 31, scope: !57, atomGroup: 17, atomRank: 1)
!156 = distinct !{!156, !157, !158, !118}
!157 = !DILocation(line: 21, column: 5, scope: !54)
!158 = !DILocation(line: 25, column: 5, scope: !54)
!159 = !DILocation(line: 27, column: 1, scope: !42)
!160 = !DILocation(line: 26, column: 5, scope: !42, atomGroup: 20, atomRank: 1)
!161 = distinct !DISubprogram(name: "mad", scope: !3, file: !3, line: 5, type: !162, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !164, keyInstructions: true)
!162 = !DISubroutineType(types: !163)
!163 = !{!5, !5, !5, !5}
!164 = !{!165, !166, !167}
!165 = !DILocalVariable(name: "a", arg: 1, scope: !161, file: !3, line: 5, type: !5)
!166 = !DILocalVariable(name: "b", arg: 2, scope: !161, file: !3, line: 5, type: !5)
!167 = !DILocalVariable(name: "c", arg: 3, scope: !161, file: !3, line: 5, type: !5)
!168 = !DILocation(line: 5, column: 30, scope: !161)
!169 = !DILocation(line: 5, column: 42, scope: !161)
!170 = !DILocation(line: 5, column: 54, scope: !161)
!171 = !DILocation(line: 5, column: 66, scope: !161)
!172 = !DILocation(line: 5, column: 72, scope: !161)
!173 = !DILocation(line: 5, column: 70, scope: !161)
!174 = !DILocation(line: 5, column: 74, scope: !161)
!175 = !DILocation(line: 5, column: 72, scope: !161, atomGroup: 1, atomRank: 3)
!176 = !DILocation(line: 5, column: 72, scope: !161, atomGroup: 1, atomRank: 2)
!177 = !DILocation(line: 5, column: 59, scope: !161, atomGroup: 1, atomRank: 1)
!178 = !DISubprogram(name: "printf", scope: !179, file: !179, line: 370, type: !180, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!179 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!180 = !DISubroutineType(types: !181)
!181 = !{!7, !182, null}
!182 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !183)
!183 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !184, size: 64)
!184 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !13)
!185 = distinct !DISubprogram(name: "neg", scope: !3, file: !3, line: 6, type: !186, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !188, keyInstructions: true)
!186 = !DISubroutineType(types: !187)
!187 = !{!5, !5}
!188 = !{!189}
!189 = !DILocalVariable(name: "a", arg: 1, scope: !185, file: !3, line: 6, type: !5)
!190 = !DILocation(line: 6, column: 30, scope: !185)
!191 = !DILocation(line: 6, column: 43, scope: !185)
!192 = !DILocation(line: 6, column: 42, scope: !185)
!193 = !DILocation(line: 6, column: 42, scope: !185, atomGroup: 1, atomRank: 3)
!194 = !DILocation(line: 6, column: 42, scope: !185, atomGroup: 1, atomRank: 2)
!195 = !DILocation(line: 6, column: 35, scope: !185, atomGroup: 1, atomRank: 1)
!196 = distinct !DISubprogram(name: "less", scope: !3, file: !3, line: 7, type: !197, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !199, keyInstructions: true)
!197 = !DISubroutineType(types: !198)
!198 = !{!7, !5, !5}
!199 = !{!200, !201}
!200 = !DILocalVariable(name: "a", arg: 1, scope: !196, file: !3, line: 7, type: !5)
!201 = !DILocalVariable(name: "b", arg: 2, scope: !196, file: !3, line: 7, type: !5)
!202 = !DILocation(line: 7, column: 26, scope: !196)
!203 = !DILocation(line: 7, column: 38, scope: !196)
!204 = !DILocation(line: 7, column: 50, scope: !196)
!205 = !DILocation(line: 7, column: 54, scope: !196)
!206 = !DILocation(line: 7, column: 52, scope: !196, atomGroup: 1, atomRank: 3)
!207 = !DILocation(line: 7, column: 52, scope: !196, atomGroup: 1, atomRank: 2)
!208 = !DILocation(line: 7, column: 43, scope: !196, atomGroup: 1, atomRank: 1)
