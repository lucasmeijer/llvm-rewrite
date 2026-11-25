; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@accum = dso_local global { double, double } zeroinitializer, align 8, !dbg !0
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local void @emit(double noundef %0, double noundef %1) #0 !dbg !26 {
  %3 = alloca { double, double }, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !30, !DIExpression(), !31)
  %6 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !32
  %7 = load double, ptr %6, align 8, !dbg !32
  %8 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !32
  %9 = load double, ptr %8, align 8, !dbg !32
  %10 = load volatile double, ptr @accum, align 8, !dbg !33
  %11 = load volatile double, ptr getelementptr inbounds nuw (i8, ptr @accum, i64 8), align 8, !dbg !33
  %12 = fadd double %10, %7, !dbg !34
  %13 = fadd double %11, %9, !dbg !34
  store volatile double %12, ptr @accum, align 8, !dbg !35
  store volatile double %13, ptr getelementptr inbounds nuw (i8, ptr @accum, i64 8), align 8, !dbg !35
  ret void, !dbg !36
}

; Function Attrs: nounwind uwtable
define dso_local void @mandel() #0 !dbg !37 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca { double, double }, align 8
  %5 = alloca { double, double }, align 8
  %6 = alloca { double, double }, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #4, !dbg !52
    #dbg_declare(ptr %1, !41, !DIExpression(), !53)
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !52
    #dbg_declare(ptr %2, !42, !DIExpression(), !54)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !52
    #dbg_declare(ptr %3, !43, !DIExpression(), !55)
  store i32 0, ptr %1, align 4, !dbg !56, !tbaa !57
  br label %7, !dbg !58

7:                                                ; preds = %94, %0
  %8 = load i32, ptr %1, align 4, !dbg !59, !tbaa !57
  %9 = icmp slt i32 %8, 5000, !dbg !60
  br i1 %9, label %10, label %97, !dbg !61

10:                                               ; preds = %7
  store i32 0, ptr %2, align 4, !dbg !62, !tbaa !57
  br label %11, !dbg !63

11:                                               ; preds = %90, %10
  %12 = load i32, ptr %2, align 4, !dbg !64, !tbaa !57
  %13 = icmp slt i32 %12, 5000, !dbg !65
  br i1 %13, label %14, label %93, !dbg !66

14:                                               ; preds = %11
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !67
    #dbg_declare(ptr %4, !44, !DIExpression(), !68)
  %15 = load i32, ptr %1, align 4, !dbg !69, !tbaa !57
  %16 = sitofp i32 %15 to double, !dbg !69
  %17 = fmul double %16, 4.000000e+00, !dbg !70
  %18 = fdiv double %17, 5.000000e+03, !dbg !71
  %19 = fadd double -2.000000e+00, %18, !dbg !72
  %20 = load i32, ptr %2, align 4, !dbg !73, !tbaa !57
  %21 = sitofp i32 %20 to double, !dbg !73
  %22 = fmul double %21, 4.000000e+00, !dbg !74
  %23 = fdiv double %22, 5.000000e+03, !dbg !75
  %24 = fsub double -2.000000e+00, %23, !dbg !76
  %25 = fmul double %24, 0.000000e+00, !dbg !77
  %26 = fmul double %24, 1.000000e+00, !dbg !78
  %27 = fadd double %19, %25, !dbg !79
  %28 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !68
  %29 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !68
  store double %27, ptr %28, align 8, !dbg !80
  store double %26, ptr %29, align 8, !dbg !80
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !81
    #dbg_declare(ptr %5, !51, !DIExpression(), !82)
  %30 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !82
  %31 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !82
  store double 0.000000e+00, ptr %30, align 8, !dbg !83
  store double 0.000000e+00, ptr %31, align 8, !dbg !83
  store i32 0, ptr %3, align 4, !dbg !84, !tbaa !57
  br label %32, !dbg !86

32:                                               ; preds = %76, %14
  %33 = load i32, ptr %3, align 4, !dbg !87, !tbaa !57
  %34 = icmp slt i32 %33, 10, !dbg !89
  br i1 %34, label %35, label %79, !dbg !90

35:                                               ; preds = %32
  %36 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !91
  %37 = load double, ptr %36, align 8, !dbg !91
  %38 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !91
  %39 = load double, ptr %38, align 8, !dbg !91
  %40 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !93
  %41 = load double, ptr %40, align 8, !dbg !93
  %42 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !93
  %43 = load double, ptr %42, align 8, !dbg !93
  %44 = fmul double %37, %41, !dbg !94
  %45 = fmul double %39, %43, !dbg !94
  %46 = fmul double %37, %43, !dbg !94
  %47 = fmul double %39, %41, !dbg !94
  %48 = fsub double %44, %45, !dbg !94
  %49 = fadd double %46, %47, !dbg !94
  %50 = fcmp uno double %48, %48, !dbg !94
  br i1 %50, label %51, label %57, !dbg !94, !prof !95

51:                                               ; preds = %35
  %52 = fcmp uno double %49, %49, !dbg !94
  br i1 %52, label %53, label %57, !dbg !94, !prof !95

53:                                               ; preds = %51
  %54 = call { double, double } @__muldc3(double noundef %37, double noundef %39, double noundef %41, double noundef %43) #4, !dbg !94
  %55 = extractvalue { double, double } %54, 0, !dbg !94
  %56 = extractvalue { double, double } %54, 1, !dbg !94
  br label %57, !dbg !94

57:                                               ; preds = %53, %51, %35
  %58 = phi double [ %48, %35 ], [ %48, %51 ], [ %55, %53 ], !dbg !94
  %59 = phi double [ %49, %35 ], [ %49, %51 ], [ %56, %53 ], !dbg !94
  %60 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !96
  %61 = load double, ptr %60, align 8, !dbg !96
  %62 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !96
  %63 = load double, ptr %62, align 8, !dbg !96
  %64 = fadd double %58, %61, !dbg !97
  %65 = fadd double %59, %63, !dbg !97
  %66 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !98
  %67 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !98
  store double %64, ptr %66, align 8, !dbg !99
  store double %65, ptr %67, align 8, !dbg !99
  %68 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !100
  %69 = load double, ptr %68, align 8, !dbg !100, !tbaa !102
  %70 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !104
  %71 = load double, ptr %70, align 8, !dbg !104, !tbaa !102
  %72 = call double @hypot(double noundef %69, double noundef %71) #4, !dbg !105
  %73 = fcmp oge double %72, 2.000000e+00, !dbg !106
  br i1 %73, label %74, label %75, !dbg !107

74:                                               ; preds = %57
  br label %79, !dbg !108

75:                                               ; preds = %57
  br label %76, !dbg !109

76:                                               ; preds = %75
  %77 = load i32, ptr %3, align 4, !dbg !110, !tbaa !57
  %78 = add nsw i32 %77, 1, !dbg !111
  store i32 %78, ptr %3, align 4, !dbg !112, !tbaa !57
  br label %32, !dbg !113, !llvm.loop !114

79:                                               ; preds = %74, %32
  %80 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !118
  %81 = load double, ptr %80, align 8, !dbg !118
  %82 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !118
  %83 = load double, ptr %82, align 8, !dbg !118
  %84 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !119
  %85 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !119
  store double %81, ptr %84, align 8, !dbg !119
  store double %83, ptr %85, align 8, !dbg !119
  %86 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !119
  %87 = load double, ptr %86, align 8, !dbg !119
  %88 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !119
  %89 = load double, ptr %88, align 8, !dbg !119
  call void @emit(double noundef %87, double noundef %89), !dbg !119
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !120
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !120
  br label %90, !dbg !121

90:                                               ; preds = %79
  %91 = load i32, ptr %2, align 4, !dbg !122, !tbaa !57
  %92 = add nsw i32 %91, 1, !dbg !123
  store i32 %92, ptr %2, align 4, !dbg !124, !tbaa !57
  br label %11, !dbg !125, !llvm.loop !126

93:                                               ; preds = %11
  br label %94, !dbg !129

94:                                               ; preds = %93
  %95 = load i32, ptr %1, align 4, !dbg !130, !tbaa !57
  %96 = add nsw i32 %95, 1, !dbg !131
  store i32 %96, ptr %1, align 4, !dbg !132, !tbaa !57
  br label %7, !dbg !133, !llvm.loop !134

97:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !137
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !137
  call void @llvm.lifetime.end.p0(ptr %1) #4, !dbg !137
  ret void, !dbg !138
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare { double, double } @__muldc3(double, double, double, double)

; Function Attrs: nounwind
declare !dbg !139 double @hypot(double noundef, double noundef) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !144 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @mandel(), !dbg !146
  %2 = load volatile double, ptr @accum, align 8, !dbg !147
  %3 = load volatile double, ptr getelementptr inbounds nuw (i8, ptr @accum, i64 8), align 8, !dbg !147
  %4 = fptosi double %2 to i32, !dbg !148
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !149
  ret i32 0, !dbg !150
}

declare !dbg !151 i32 @printf(ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!15, !16, !17, !18, !19}
!llvm.ident = !{!20}
!llvm.errno.tbaa = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "accum", scope: !2, file: !3, line: 22, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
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
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = !{!22, !23, i64 0}
!22 = !{!"__libc_errno", !23, i64 0}
!23 = !{!"int", !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C/C++ TBAA"}
!26 = distinct !DISubprogram(name: "emit", scope: !3, file: !3, line: 23, type: !27, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !29, keyInstructions: true)
!27 = !DISubroutineType(types: !28)
!28 = !{null, !14}
!29 = !{!30}
!30 = !DILocalVariable(name: "X", arg: 1, scope: !26, file: !3, line: 23, type: !14)
!31 = !DILocation(line: 23, column: 30, scope: !26)
!32 = !DILocation(line: 24, column: 12, scope: !26)
!33 = !DILocation(line: 24, column: 9, scope: !26)
!34 = !DILocation(line: 24, column: 9, scope: !26, atomGroup: 1, atomRank: 2)
!35 = !DILocation(line: 24, column: 9, scope: !26, atomGroup: 1, atomRank: 1)
!36 = !DILocation(line: 25, column: 1, scope: !26, atomGroup: 2, atomRank: 1)
!37 = distinct !DISubprogram(name: "mandel", scope: !3, file: !3, line: 27, type: !38, scopeLine: 27, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !40, keyInstructions: true)
!38 = !DISubroutineType(types: !39)
!39 = !{null}
!40 = !{!41, !42, !43, !44, !51}
!41 = !DILocalVariable(name: "x", scope: !37, file: !3, line: 28, type: !5)
!42 = !DILocalVariable(name: "y", scope: !37, file: !3, line: 28, type: !5)
!43 = !DILocalVariable(name: "n", scope: !37, file: !3, line: 28, type: !5)
!44 = !DILocalVariable(name: "c", scope: !45, file: !3, line: 31, type: !14)
!45 = distinct !DILexicalBlock(scope: !46, file: !3, line: 30, column: 38)
!46 = distinct !DILexicalBlock(scope: !47, file: !3, line: 30, column: 5)
!47 = distinct !DILexicalBlock(scope: !48, file: !3, line: 30, column: 5)
!48 = distinct !DILexicalBlock(scope: !49, file: !3, line: 29, column: 36)
!49 = distinct !DILexicalBlock(scope: !50, file: !3, line: 29, column: 3)
!50 = distinct !DILexicalBlock(scope: !37, file: !3, line: 29, column: 3)
!51 = !DILocalVariable(name: "z", scope: !45, file: !3, line: 32, type: !14)
!52 = !DILocation(line: 28, column: 3, scope: !37)
!53 = !DILocation(line: 28, column: 7, scope: !37)
!54 = !DILocation(line: 28, column: 10, scope: !37)
!55 = !DILocation(line: 28, column: 13, scope: !37)
!56 = !DILocation(line: 29, column: 10, scope: !50, atomGroup: 1, atomRank: 1)
!57 = !{!23, !23, i64 0}
!58 = !DILocation(line: 29, column: 8, scope: !50)
!59 = !DILocation(line: 29, column: 15, scope: !49)
!60 = !DILocation(line: 29, column: 17, scope: !49, atomGroup: 2, atomRank: 1)
!61 = !DILocation(line: 29, column: 3, scope: !50, atomGroup: 3, atomRank: 1)
!62 = !DILocation(line: 30, column: 12, scope: !47, atomGroup: 4, atomRank: 1)
!63 = !DILocation(line: 30, column: 10, scope: !47)
!64 = !DILocation(line: 30, column: 17, scope: !46)
!65 = !DILocation(line: 30, column: 19, scope: !46, atomGroup: 5, atomRank: 1)
!66 = !DILocation(line: 30, column: 5, scope: !47, atomGroup: 6, atomRank: 1)
!67 = !DILocation(line: 31, column: 7, scope: !45)
!68 = !DILocation(line: 31, column: 26, scope: !45)
!69 = !DILocation(line: 31, column: 39, scope: !45)
!70 = !DILocation(line: 31, column: 40, scope: !45)
!71 = !DILocation(line: 31, column: 41, scope: !45)
!72 = !DILocation(line: 31, column: 38, scope: !45)
!73 = !DILocation(line: 31, column: 58, scope: !45)
!74 = !DILocation(line: 31, column: 59, scope: !45)
!75 = !DILocation(line: 31, column: 60, scope: !45)
!76 = !DILocation(line: 31, column: 57, scope: !45)
!77 = !DILocation(line: 31, column: 66, scope: !45)
!78 = !DILocation(line: 31, column: 66, scope: !45, atomGroup: 7, atomRank: 2)
!79 = !DILocation(line: 31, column: 47, scope: !45, atomGroup: 7, atomRank: 2)
!80 = !DILocation(line: 31, column: 26, scope: !45, atomGroup: 7, atomRank: 1)
!81 = !DILocation(line: 32, column: 7, scope: !45)
!82 = !DILocation(line: 32, column: 26, scope: !45)
!83 = !DILocation(line: 32, column: 26, scope: !45, atomGroup: 8, atomRank: 1)
!84 = !DILocation(line: 34, column: 14, scope: !85, atomGroup: 9, atomRank: 1)
!85 = distinct !DILexicalBlock(scope: !45, file: !3, line: 34, column: 7)
!86 = !DILocation(line: 34, column: 12, scope: !85)
!87 = !DILocation(line: 34, column: 19, scope: !88)
!88 = distinct !DILexicalBlock(scope: !85, file: !3, line: 34, column: 7)
!89 = !DILocation(line: 34, column: 21, scope: !88, atomGroup: 10, atomRank: 1)
!90 = !DILocation(line: 34, column: 7, scope: !85, atomGroup: 11, atomRank: 1)
!91 = !DILocation(line: 35, column: 13, scope: !92)
!92 = distinct !DILexicalBlock(scope: !88, file: !3, line: 34, column: 38)
!93 = !DILocation(line: 35, column: 17, scope: !92)
!94 = !DILocation(line: 35, column: 15, scope: !92)
!95 = !{!"branch_weights", i32 1, i32 1048575}
!96 = !DILocation(line: 35, column: 21, scope: !92)
!97 = !DILocation(line: 35, column: 19, scope: !92, atomGroup: 12, atomRank: 2)
!98 = !DILocation(line: 35, column: 11, scope: !92)
!99 = !DILocation(line: 35, column: 11, scope: !92, atomGroup: 12, atomRank: 1)
!100 = !DILocation(line: 36, column: 19, scope: !101)
!101 = distinct !DILexicalBlock(scope: !92, file: !3, line: 36, column: 13)
!102 = !{!103, !103, i64 0}
!103 = !{!"double", !24, i64 0}
!104 = !DILocation(line: 36, column: 31, scope: !101)
!105 = !DILocation(line: 36, column: 13, scope: !101)
!106 = !DILocation(line: 36, column: 43, scope: !101, atomGroup: 13, atomRank: 2)
!107 = !DILocation(line: 36, column: 43, scope: !101, atomGroup: 13, atomRank: 1)
!108 = !DILocation(line: 37, column: 11, scope: !101, atomGroup: 14, atomRank: 1)
!109 = !DILocation(line: 38, column: 7, scope: !92, atomGroup: 16, atomRank: 1)
!110 = !DILocation(line: 34, column: 33, scope: !88)
!111 = !DILocation(line: 34, column: 33, scope: !88, atomGroup: 15, atomRank: 2)
!112 = !DILocation(line: 34, column: 33, scope: !88, atomGroup: 15, atomRank: 1)
!113 = !DILocation(line: 34, column: 7, scope: !88)
!114 = distinct !{!114, !115, !116, !117}
!115 = !DILocation(line: 34, column: 7, scope: !85)
!116 = !DILocation(line: 38, column: 7, scope: !85)
!117 = !{!"llvm.loop.mustprogress"}
!118 = !DILocation(line: 39, column: 12, scope: !45)
!119 = !DILocation(line: 39, column: 7, scope: !45)
!120 = !DILocation(line: 40, column: 5, scope: !46)
!121 = !DILocation(line: 40, column: 5, scope: !45, atomGroup: 18, atomRank: 1)
!122 = !DILocation(line: 30, column: 33, scope: !46)
!123 = !DILocation(line: 30, column: 33, scope: !46, atomGroup: 17, atomRank: 2)
!124 = !DILocation(line: 30, column: 33, scope: !46, atomGroup: 17, atomRank: 1)
!125 = !DILocation(line: 30, column: 5, scope: !46)
!126 = distinct !{!126, !127, !128, !117}
!127 = !DILocation(line: 30, column: 5, scope: !47)
!128 = !DILocation(line: 40, column: 5, scope: !47)
!129 = !DILocation(line: 41, column: 3, scope: !48, atomGroup: 20, atomRank: 1)
!130 = !DILocation(line: 29, column: 31, scope: !49)
!131 = !DILocation(line: 29, column: 31, scope: !49, atomGroup: 19, atomRank: 2)
!132 = !DILocation(line: 29, column: 31, scope: !49, atomGroup: 19, atomRank: 1)
!133 = !DILocation(line: 29, column: 3, scope: !49)
!134 = distinct !{!134, !135, !136, !117}
!135 = !DILocation(line: 29, column: 3, scope: !50)
!136 = !DILocation(line: 41, column: 3, scope: !50)
!137 = !DILocation(line: 42, column: 1, scope: !37)
!138 = !DILocation(line: 42, column: 1, scope: !37, atomGroup: 21, atomRank: 1)
!139 = !DISubprogram(name: "hypot", scope: !140, file: !140, line: 184, type: !141, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!140 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!141 = !DISubroutineType(types: !142)
!142 = !{!143, !143, !143}
!143 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!144 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 44, type: !145, scopeLine: 44, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!145 = !DISubroutineType(types: !4)
!146 = !DILocation(line: 45, column: 3, scope: !144)
!147 = !DILocation(line: 46, column: 23, scope: !144)
!148 = !DILocation(line: 46, column: 18, scope: !144)
!149 = !DILocation(line: 46, column: 3, scope: !144)
!150 = !DILocation(line: 47, column: 3, scope: !144, atomGroup: 1, atomRank: 1)
!151 = !DISubprogram(name: "printf", scope: !152, file: !152, line: 370, type: !153, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!152 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!153 = !DISubroutineType(types: !154)
!154 = !{!5, !155, null}
!155 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !156)
!156 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !157, size: 64)
!157 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
