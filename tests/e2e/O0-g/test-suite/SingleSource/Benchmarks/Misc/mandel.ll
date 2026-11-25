; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@accum = dso_local global { double, double } zeroinitializer, align 8, !dbg !0
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @emit(double noundef %0, double noundef %1) #0 !dbg !22 {
  %3 = alloca { double, double }, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !26, !DIExpression(), !27)
  %6 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !28
  %7 = load double, ptr %6, align 8, !dbg !28
  %8 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !28
  %9 = load double, ptr %8, align 8, !dbg !28
  %10 = load volatile double, ptr @accum, align 8, !dbg !29
  %11 = load volatile double, ptr getelementptr inbounds nuw (i8, ptr @accum, i64 8), align 8, !dbg !29
  %12 = fadd double %10, %7, !dbg !29
  %13 = fadd double %11, %9, !dbg !29
  store volatile double %12, ptr @accum, align 8, !dbg !29
  store volatile double %13, ptr getelementptr inbounds nuw (i8, ptr @accum, i64 8), align 8, !dbg !29
  ret void, !dbg !30
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @mandel() #0 !dbg !31 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca { double, double }, align 8
  %5 = alloca { double, double }, align 8
  %6 = alloca { double, double }, align 8
    #dbg_declare(ptr %1, !34, !DIExpression(), !35)
    #dbg_declare(ptr %2, !36, !DIExpression(), !37)
    #dbg_declare(ptr %3, !38, !DIExpression(), !39)
  store i32 0, ptr %1, align 4, !dbg !40
  br label %7, !dbg !42

7:                                                ; preds = %94, %0
  %8 = load i32, ptr %1, align 4, !dbg !43
  %9 = icmp slt i32 %8, 5000, !dbg !45
  br i1 %9, label %10, label %97, !dbg !46

10:                                               ; preds = %7
  store i32 0, ptr %2, align 4, !dbg !47
  br label %11, !dbg !50

11:                                               ; preds = %90, %10
  %12 = load i32, ptr %2, align 4, !dbg !51
  %13 = icmp slt i32 %12, 5000, !dbg !53
  br i1 %13, label %14, label %93, !dbg !54

14:                                               ; preds = %11
    #dbg_declare(ptr %4, !55, !DIExpression(), !57)
  %15 = load i32, ptr %1, align 4, !dbg !58
  %16 = sitofp i32 %15 to double, !dbg !58
  %17 = fmul double %16, 4.000000e+00, !dbg !59
  %18 = fdiv double %17, 5.000000e+03, !dbg !60
  %19 = fadd double -2.000000e+00, %18, !dbg !61
  %20 = load i32, ptr %2, align 4, !dbg !62
  %21 = sitofp i32 %20 to double, !dbg !62
  %22 = fmul double %21, 4.000000e+00, !dbg !63
  %23 = fdiv double %22, 5.000000e+03, !dbg !64
  %24 = fsub double -2.000000e+00, %23, !dbg !65
  %25 = fmul double %24, 0.000000e+00, !dbg !66
  %26 = fmul double %24, 1.000000e+00, !dbg !66
  %27 = fadd double %19, %25, !dbg !67
  %28 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !57
  %29 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !57
  store double %27, ptr %28, align 8, !dbg !57
  store double %26, ptr %29, align 8, !dbg !57
    #dbg_declare(ptr %5, !68, !DIExpression(), !69)
  %30 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !69
  %31 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !69
  store double 0.000000e+00, ptr %30, align 8, !dbg !69
  store double 0.000000e+00, ptr %31, align 8, !dbg !69
  store i32 0, ptr %3, align 4, !dbg !70
  br label %32, !dbg !72

32:                                               ; preds = %76, %14
  %33 = load i32, ptr %3, align 4, !dbg !73
  %34 = icmp slt i32 %33, 10, !dbg !75
  br i1 %34, label %35, label %79, !dbg !76

35:                                               ; preds = %32
  %36 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !77
  %37 = load double, ptr %36, align 8, !dbg !77
  %38 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !77
  %39 = load double, ptr %38, align 8, !dbg !77
  %40 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !79
  %41 = load double, ptr %40, align 8, !dbg !79
  %42 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !79
  %43 = load double, ptr %42, align 8, !dbg !79
  %44 = fmul double %37, %41, !dbg !80
  %45 = fmul double %39, %43, !dbg !80
  %46 = fmul double %37, %43, !dbg !80
  %47 = fmul double %39, %41, !dbg !80
  %48 = fsub double %44, %45, !dbg !80
  %49 = fadd double %46, %47, !dbg !80
  %50 = fcmp uno double %48, %48, !dbg !80
  br i1 %50, label %51, label %57, !dbg !80, !prof !81

51:                                               ; preds = %35
  %52 = fcmp uno double %49, %49, !dbg !80
  br i1 %52, label %53, label %57, !dbg !80, !prof !81

53:                                               ; preds = %51
  %54 = call { double, double } @__muldc3(double noundef %37, double noundef %39, double noundef %41, double noundef %43) #3, !dbg !80
  %55 = extractvalue { double, double } %54, 0, !dbg !80
  %56 = extractvalue { double, double } %54, 1, !dbg !80
  br label %57, !dbg !80

57:                                               ; preds = %53, %51, %35
  %58 = phi double [ %48, %35 ], [ %48, %51 ], [ %55, %53 ], !dbg !80
  %59 = phi double [ %49, %35 ], [ %49, %51 ], [ %56, %53 ], !dbg !80
  %60 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !82
  %61 = load double, ptr %60, align 8, !dbg !82
  %62 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !82
  %63 = load double, ptr %62, align 8, !dbg !82
  %64 = fadd double %58, %61, !dbg !83
  %65 = fadd double %59, %63, !dbg !83
  %66 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !84
  %67 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !84
  store double %64, ptr %66, align 8, !dbg !84
  store double %65, ptr %67, align 8, !dbg !84
  %68 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !85
  %69 = load double, ptr %68, align 8, !dbg !85
  %70 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !87
  %71 = load double, ptr %70, align 8, !dbg !87
  %72 = call double @hypot(double noundef %69, double noundef %71) #3, !dbg !88
  %73 = fcmp oge double %72, 2.000000e+00, !dbg !89
  br i1 %73, label %74, label %75, !dbg !89

74:                                               ; preds = %57
  br label %79, !dbg !90

75:                                               ; preds = %57
  br label %76, !dbg !91

76:                                               ; preds = %75
  %77 = load i32, ptr %3, align 4, !dbg !92
  %78 = add nsw i32 %77, 1, !dbg !92
  store i32 %78, ptr %3, align 4, !dbg !92
  br label %32, !dbg !93, !llvm.loop !94

79:                                               ; preds = %74, %32
  %80 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !97
  %81 = load double, ptr %80, align 8, !dbg !97
  %82 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !97
  %83 = load double, ptr %82, align 8, !dbg !97
  %84 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !98
  %85 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !98
  store double %81, ptr %84, align 8, !dbg !98
  store double %83, ptr %85, align 8, !dbg !98
  %86 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !98
  %87 = load double, ptr %86, align 8, !dbg !98
  %88 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !98
  %89 = load double, ptr %88, align 8, !dbg !98
  call void @emit(double noundef %87, double noundef %89), !dbg !98
  br label %90, !dbg !99

90:                                               ; preds = %79
  %91 = load i32, ptr %2, align 4, !dbg !100
  %92 = add nsw i32 %91, 1, !dbg !100
  store i32 %92, ptr %2, align 4, !dbg !100
  br label %11, !dbg !101, !llvm.loop !102

93:                                               ; preds = %11
  br label %94, !dbg !104

94:                                               ; preds = %93
  %95 = load i32, ptr %1, align 4, !dbg !105
  %96 = add nsw i32 %95, 1, !dbg !105
  store i32 %96, ptr %1, align 4, !dbg !105
  br label %7, !dbg !106, !llvm.loop !107

97:                                               ; preds = %7
  ret void, !dbg !109
}

declare { double, double } @__muldc3(double, double, double, double)

; Function Attrs: nounwind
declare double @hypot(double noundef, double noundef) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !110 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @mandel(), !dbg !112
  %2 = load volatile double, ptr @accum, align 8, !dbg !113
  %3 = load volatile double, ptr getelementptr inbounds nuw (i8, ptr @accum, i64 8), align 8, !dbg !113
  %4 = fptosi double %2 to i32, !dbg !114
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !115
  ret i32 0, !dbg !116
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!15, !16, !17, !18, !19, !20}
!llvm.ident = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "accum", scope: !2, file: !3, line: 22, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel.c", directory: ".", checksumkind: CSK_MD5, checksum: "821b4fab4cf72bdd8eb19533c896eb92")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!7, !0}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 46, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 32, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 4)
!13 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !14)
!14 = !DIBasicType(name: "complex", size: 128, encoding: DW_ATE_complex_float)
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{i32 7, !"frame-pointer", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = distinct !DISubprogram(name: "emit", scope: !3, file: !3, line: 23, type: !23, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !25)
!23 = !DISubroutineType(types: !24)
!24 = !{null, !14}
!25 = !{}
!26 = !DILocalVariable(name: "X", arg: 1, scope: !22, file: !3, line: 23, type: !14)
!27 = !DILocation(line: 23, column: 30, scope: !22)
!28 = !DILocation(line: 24, column: 12, scope: !22)
!29 = !DILocation(line: 24, column: 9, scope: !22)
!30 = !DILocation(line: 25, column: 1, scope: !22)
!31 = distinct !DISubprogram(name: "mandel", scope: !3, file: !3, line: 27, type: !32, scopeLine: 27, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !25)
!32 = !DISubroutineType(types: !33)
!33 = !{null}
!34 = !DILocalVariable(name: "x", scope: !31, file: !3, line: 28, type: !5)
!35 = !DILocation(line: 28, column: 7, scope: !31)
!36 = !DILocalVariable(name: "y", scope: !31, file: !3, line: 28, type: !5)
!37 = !DILocation(line: 28, column: 10, scope: !31)
!38 = !DILocalVariable(name: "n", scope: !31, file: !3, line: 28, type: !5)
!39 = !DILocation(line: 28, column: 13, scope: !31)
!40 = !DILocation(line: 29, column: 10, scope: !41)
!41 = distinct !DILexicalBlock(scope: !31, file: !3, line: 29, column: 3)
!42 = !DILocation(line: 29, column: 8, scope: !41)
!43 = !DILocation(line: 29, column: 15, scope: !44)
!44 = distinct !DILexicalBlock(scope: !41, file: !3, line: 29, column: 3)
!45 = !DILocation(line: 29, column: 17, scope: !44)
!46 = !DILocation(line: 29, column: 3, scope: !41)
!47 = !DILocation(line: 30, column: 12, scope: !48)
!48 = distinct !DILexicalBlock(scope: !49, file: !3, line: 30, column: 5)
!49 = distinct !DILexicalBlock(scope: !44, file: !3, line: 29, column: 36)
!50 = !DILocation(line: 30, column: 10, scope: !48)
!51 = !DILocation(line: 30, column: 17, scope: !52)
!52 = distinct !DILexicalBlock(scope: !48, file: !3, line: 30, column: 5)
!53 = !DILocation(line: 30, column: 19, scope: !52)
!54 = !DILocation(line: 30, column: 5, scope: !48)
!55 = !DILocalVariable(name: "c", scope: !56, file: !3, line: 31, type: !14)
!56 = distinct !DILexicalBlock(scope: !52, file: !3, line: 30, column: 38)
!57 = !DILocation(line: 31, column: 26, scope: !56)
!58 = !DILocation(line: 31, column: 39, scope: !56)
!59 = !DILocation(line: 31, column: 40, scope: !56)
!60 = !DILocation(line: 31, column: 41, scope: !56)
!61 = !DILocation(line: 31, column: 38, scope: !56)
!62 = !DILocation(line: 31, column: 58, scope: !56)
!63 = !DILocation(line: 31, column: 59, scope: !56)
!64 = !DILocation(line: 31, column: 60, scope: !56)
!65 = !DILocation(line: 31, column: 57, scope: !56)
!66 = !DILocation(line: 31, column: 66, scope: !56)
!67 = !DILocation(line: 31, column: 47, scope: !56)
!68 = !DILocalVariable(name: "z", scope: !56, file: !3, line: 32, type: !14)
!69 = !DILocation(line: 32, column: 26, scope: !56)
!70 = !DILocation(line: 34, column: 14, scope: !71)
!71 = distinct !DILexicalBlock(scope: !56, file: !3, line: 34, column: 7)
!72 = !DILocation(line: 34, column: 12, scope: !71)
!73 = !DILocation(line: 34, column: 19, scope: !74)
!74 = distinct !DILexicalBlock(scope: !71, file: !3, line: 34, column: 7)
!75 = !DILocation(line: 34, column: 21, scope: !74)
!76 = !DILocation(line: 34, column: 7, scope: !71)
!77 = !DILocation(line: 35, column: 13, scope: !78)
!78 = distinct !DILexicalBlock(scope: !74, file: !3, line: 34, column: 38)
!79 = !DILocation(line: 35, column: 17, scope: !78)
!80 = !DILocation(line: 35, column: 15, scope: !78)
!81 = !{!"branch_weights", i32 1, i32 1048575}
!82 = !DILocation(line: 35, column: 21, scope: !78)
!83 = !DILocation(line: 35, column: 19, scope: !78)
!84 = !DILocation(line: 35, column: 11, scope: !78)
!85 = !DILocation(line: 36, column: 19, scope: !86)
!86 = distinct !DILexicalBlock(scope: !78, file: !3, line: 36, column: 13)
!87 = !DILocation(line: 36, column: 31, scope: !86)
!88 = !DILocation(line: 36, column: 13, scope: !86)
!89 = !DILocation(line: 36, column: 43, scope: !86)
!90 = !DILocation(line: 37, column: 11, scope: !86)
!91 = !DILocation(line: 38, column: 7, scope: !78)
!92 = !DILocation(line: 34, column: 33, scope: !74)
!93 = !DILocation(line: 34, column: 7, scope: !74)
!94 = distinct !{!94, !76, !95, !96}
!95 = !DILocation(line: 38, column: 7, scope: !71)
!96 = !{!"llvm.loop.mustprogress"}
!97 = !DILocation(line: 39, column: 12, scope: !56)
!98 = !DILocation(line: 39, column: 7, scope: !56)
!99 = !DILocation(line: 40, column: 5, scope: !56)
!100 = !DILocation(line: 30, column: 33, scope: !52)
!101 = !DILocation(line: 30, column: 5, scope: !52)
!102 = distinct !{!102, !54, !103, !96}
!103 = !DILocation(line: 40, column: 5, scope: !48)
!104 = !DILocation(line: 41, column: 3, scope: !49)
!105 = !DILocation(line: 29, column: 31, scope: !44)
!106 = !DILocation(line: 29, column: 3, scope: !44)
!107 = distinct !{!107, !46, !108, !96}
!108 = !DILocation(line: 41, column: 3, scope: !41)
!109 = !DILocation(line: 42, column: 1, scope: !31)
!110 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 44, type: !111, scopeLine: 44, spFlags: DISPFlagDefinition, unit: !2)
!111 = !DISubroutineType(types: !4)
!112 = !DILocation(line: 45, column: 3, scope: !110)
!113 = !DILocation(line: 46, column: 23, scope: !110)
!114 = !DILocation(line: 46, column: 18, scope: !110)
!115 = !DILocation(line: 46, column: 3, scope: !110)
!116 = !DILocation(line: 47, column: 3, scope: !110)
