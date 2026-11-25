; @source: tests/e2e/src/float/float_compare.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/float_compare.c'
source_filename = "tests/e2e/src/float/float_compare.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d%d%d%d%d%d\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [9 x i8] c" %d%d%d\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca [6 x double], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca float, align 4
  %8 = alloca float, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !33)
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 48, i1 false), !dbg !33
  %9 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 0, !dbg !33
  store double -1.000000e+00, ptr %9, align 16, !dbg !33
  %10 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 2, !dbg !33
  store double -0.000000e+00, ptr %10, align 16, !dbg !33
  %11 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 3, !dbg !33
  store double 1.000000e+00, ptr %11, align 8, !dbg !33
  %12 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 4, !dbg !33
  store double +inf, ptr %12, align 16, !dbg !33
  %13 = getelementptr inbounds [6 x double], ptr %2, i32 0, i32 5, !dbg !33
  store double +qnan, ptr %13, align 8, !dbg !33
    #dbg_declare(ptr %3, !34, !DIExpression(), !36)
  store i32 0, ptr %3, align 4, !dbg !36
  br label %14, !dbg !37

14:                                               ; preds = %80, %0
  %15 = load i32, ptr %3, align 4, !dbg !38
  %16 = icmp slt i32 %15, 6, !dbg !40
  br i1 %16, label %17, label %83, !dbg !41

17:                                               ; preds = %14
    #dbg_declare(ptr %4, !42, !DIExpression(), !44)
  store i32 0, ptr %4, align 4, !dbg !44
  br label %18, !dbg !45

18:                                               ; preds = %76, %17
  %19 = load i32, ptr %4, align 4, !dbg !46
  %20 = icmp slt i32 %19, 6, !dbg !48
  br i1 %20, label %21, label %79, !dbg !49

21:                                               ; preds = %18
    #dbg_declare(ptr %5, !50, !DIExpression(), !52)
  %22 = load i32, ptr %3, align 4, !dbg !53
  %23 = sext i32 %22 to i64, !dbg !54
  %24 = getelementptr inbounds [6 x double], ptr %2, i64 0, i64 %23, !dbg !54
  %25 = load double, ptr %24, align 8, !dbg !54
  store double %25, ptr %5, align 8, !dbg !52
    #dbg_declare(ptr %6, !55, !DIExpression(), !56)
  %26 = load i32, ptr %4, align 4, !dbg !57
  %27 = sext i32 %26 to i64, !dbg !58
  %28 = getelementptr inbounds [6 x double], ptr %2, i64 0, i64 %27, !dbg !58
  %29 = load double, ptr %28, align 8, !dbg !58
  store double %29, ptr %6, align 8, !dbg !56
  %30 = load double, ptr %5, align 8, !dbg !59
  %31 = load double, ptr %6, align 8, !dbg !60
  %32 = fcmp olt double %30, %31, !dbg !61
  %33 = zext i1 %32 to i32, !dbg !61
  %34 = load double, ptr %5, align 8, !dbg !62
  %35 = load double, ptr %6, align 8, !dbg !63
  %36 = fcmp ole double %34, %35, !dbg !64
  %37 = zext i1 %36 to i32, !dbg !64
  %38 = load double, ptr %5, align 8, !dbg !65
  %39 = load double, ptr %6, align 8, !dbg !66
  %40 = fcmp ogt double %38, %39, !dbg !67
  %41 = zext i1 %40 to i32, !dbg !67
  %42 = load double, ptr %5, align 8, !dbg !68
  %43 = load double, ptr %6, align 8, !dbg !69
  %44 = fcmp oge double %42, %43, !dbg !70
  %45 = zext i1 %44 to i32, !dbg !70
  %46 = load double, ptr %5, align 8, !dbg !71
  %47 = load double, ptr %6, align 8, !dbg !72
  %48 = fcmp oeq double %46, %47, !dbg !73
  %49 = zext i1 %48 to i32, !dbg !73
  %50 = load double, ptr %5, align 8, !dbg !74
  %51 = load double, ptr %6, align 8, !dbg !75
  %52 = fcmp une double %50, %51, !dbg !76
  %53 = zext i1 %52 to i32, !dbg !76
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %33, i32 noundef %37, i32 noundef %41, i32 noundef %45, i32 noundef %49, i32 noundef %53), !dbg !77
    #dbg_declare(ptr %7, !78, !DIExpression(), !79)
  %55 = load double, ptr %5, align 8, !dbg !80
  %56 = fptrunc double %55 to float, !dbg !81
  store float %56, ptr %7, align 4, !dbg !79
    #dbg_declare(ptr %8, !82, !DIExpression(), !83)
  %57 = load double, ptr %6, align 8, !dbg !84
  %58 = fptrunc double %57 to float, !dbg !85
  store float %58, ptr %8, align 4, !dbg !83
  %59 = load float, ptr %7, align 4, !dbg !86
  %60 = load float, ptr %8, align 4, !dbg !87
  %61 = fcmp olt float %59, %60, !dbg !88
  %62 = zext i1 %61 to i32, !dbg !88
  %63 = load float, ptr %7, align 4, !dbg !89
  %64 = load float, ptr %8, align 4, !dbg !90
  %65 = fcmp oeq float %63, %64, !dbg !91
  %66 = zext i1 %65 to i32, !dbg !91
  %67 = load float, ptr %7, align 4, !dbg !92
  %68 = call i1 @llvm.is.fpclass.f32(float %67, /* (nan) */ i32 3), !dbg !93
  br i1 %68, label %72, label %69, !dbg !94

69:                                               ; preds = %21
  %70 = load float, ptr %8, align 4, !dbg !95
  %71 = call i1 @llvm.is.fpclass.f32(float %70, /* (nan) */ i32 3), !dbg !96
  br label %72, !dbg !94

72:                                               ; preds = %69, %21
  %73 = phi i1 [ true, %21 ], [ %71, %69 ]
  %74 = zext i1 %73 to i32, !dbg !94
  %75 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %62, i32 noundef %66, i32 noundef %74), !dbg !97
  br label %76, !dbg !98

76:                                               ; preds = %72
  %77 = load i32, ptr %4, align 4, !dbg !99
  %78 = add nsw i32 %77, 1, !dbg !99
  store i32 %78, ptr %4, align 4, !dbg !99
  br label %18, !dbg !100, !llvm.loop !101

79:                                               ; preds = %18
  br label %80, !dbg !102

80:                                               ; preds = %79
  %81 = load i32, ptr %3, align 4, !dbg !104
  %82 = add nsw i32 %81, 1, !dbg !104
  store i32 %82, ptr %3, align 4, !dbg !104
  br label %14, !dbg !105, !llvm.loop !106

83:                                               ; preds = %14
  ret i32 0, !dbg !108
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f32(float, i32 immarg) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !24, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{!26}
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !{}
!28 = !DILocalVariable(name: "vals", scope: !23, file: !2, line: 4, type: !29)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 384, elements: !31)
!30 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!31 = !{!32}
!32 = !DISubrange(count: 6)
!33 = !DILocation(line: 4, column: 10, scope: !23)
!34 = !DILocalVariable(name: "i", scope: !35, file: !2, line: 5, type: !26)
!35 = distinct !DILexicalBlock(scope: !23, file: !2, line: 5, column: 3)
!36 = !DILocation(line: 5, column: 12, scope: !35)
!37 = !DILocation(line: 5, column: 8, scope: !35)
!38 = !DILocation(line: 5, column: 19, scope: !39)
!39 = distinct !DILexicalBlock(scope: !35, file: !2, line: 5, column: 3)
!40 = !DILocation(line: 5, column: 21, scope: !39)
!41 = !DILocation(line: 5, column: 3, scope: !35)
!42 = !DILocalVariable(name: "j", scope: !43, file: !2, line: 6, type: !26)
!43 = distinct !DILexicalBlock(scope: !39, file: !2, line: 6, column: 5)
!44 = !DILocation(line: 6, column: 14, scope: !43)
!45 = !DILocation(line: 6, column: 10, scope: !43)
!46 = !DILocation(line: 6, column: 21, scope: !47)
!47 = distinct !DILexicalBlock(scope: !43, file: !2, line: 6, column: 5)
!48 = !DILocation(line: 6, column: 23, scope: !47)
!49 = !DILocation(line: 6, column: 5, scope: !43)
!50 = !DILocalVariable(name: "a", scope: !51, file: !2, line: 7, type: !30)
!51 = distinct !DILexicalBlock(scope: !47, file: !2, line: 6, column: 33)
!52 = !DILocation(line: 7, column: 14, scope: !51)
!53 = !DILocation(line: 7, column: 23, scope: !51)
!54 = !DILocation(line: 7, column: 18, scope: !51)
!55 = !DILocalVariable(name: "b", scope: !51, file: !2, line: 7, type: !30)
!56 = !DILocation(line: 7, column: 27, scope: !51)
!57 = !DILocation(line: 7, column: 36, scope: !51)
!58 = !DILocation(line: 7, column: 31, scope: !51)
!59 = !DILocation(line: 8, column: 30, scope: !51)
!60 = !DILocation(line: 8, column: 34, scope: !51)
!61 = !DILocation(line: 8, column: 32, scope: !51)
!62 = !DILocation(line: 8, column: 37, scope: !51)
!63 = !DILocation(line: 8, column: 42, scope: !51)
!64 = !DILocation(line: 8, column: 39, scope: !51)
!65 = !DILocation(line: 8, column: 45, scope: !51)
!66 = !DILocation(line: 8, column: 49, scope: !51)
!67 = !DILocation(line: 8, column: 47, scope: !51)
!68 = !DILocation(line: 8, column: 52, scope: !51)
!69 = !DILocation(line: 8, column: 57, scope: !51)
!70 = !DILocation(line: 8, column: 54, scope: !51)
!71 = !DILocation(line: 8, column: 60, scope: !51)
!72 = !DILocation(line: 8, column: 65, scope: !51)
!73 = !DILocation(line: 8, column: 62, scope: !51)
!74 = !DILocation(line: 8, column: 68, scope: !51)
!75 = !DILocation(line: 8, column: 73, scope: !51)
!76 = !DILocation(line: 8, column: 70, scope: !51)
!77 = !DILocation(line: 8, column: 7, scope: !51)
!78 = !DILocalVariable(name: "fa", scope: !51, file: !2, line: 9, type: !14)
!79 = !DILocation(line: 9, column: 13, scope: !51)
!80 = !DILocation(line: 9, column: 25, scope: !51)
!81 = !DILocation(line: 9, column: 18, scope: !51)
!82 = !DILocalVariable(name: "fb", scope: !51, file: !2, line: 9, type: !14)
!83 = !DILocation(line: 9, column: 28, scope: !51)
!84 = !DILocation(line: 9, column: 40, scope: !51)
!85 = !DILocation(line: 9, column: 33, scope: !51)
!86 = !DILocation(line: 10, column: 27, scope: !51)
!87 = !DILocation(line: 10, column: 32, scope: !51)
!88 = !DILocation(line: 10, column: 30, scope: !51)
!89 = !DILocation(line: 10, column: 36, scope: !51)
!90 = !DILocation(line: 10, column: 42, scope: !51)
!91 = !DILocation(line: 10, column: 39, scope: !51)
!92 = !DILocation(line: 10, column: 52, scope: !51)
!93 = !DILocation(line: 10, column: 46, scope: !51)
!94 = !DILocation(line: 10, column: 56, scope: !51)
!95 = !DILocation(line: 10, column: 65, scope: !51)
!96 = !DILocation(line: 10, column: 59, scope: !51)
!97 = !DILocation(line: 10, column: 7, scope: !51)
!98 = !DILocation(line: 11, column: 5, scope: !51)
!99 = !DILocation(line: 6, column: 29, scope: !47)
!100 = !DILocation(line: 6, column: 5, scope: !47)
!101 = distinct !{!101, !49, !102, !103}
!102 = !DILocation(line: 11, column: 5, scope: !43)
!103 = !{!"llvm.loop.mustprogress"}
!104 = !DILocation(line: 5, column: 27, scope: !39)
!105 = !DILocation(line: 5, column: 3, scope: !39)
!106 = distinct !{!106, !41, !107, !103}
!107 = !DILocation(line: 11, column: 5, scope: !35)
!108 = !DILocation(line: 12, column: 3, scope: !23)
