; @source: tests/e2e/src/misc/complex_numbers.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/complex_numbers.c'
source_filename = "tests/e2e/src/misc/complex_numbers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%.6f %.6f %.6f %.6f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"%.6f %.6f\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca { double, double }, align 8
  %3 = alloca { double, double }, align 8
  %4 = alloca { double, double }, align 8
  %5 = alloca { double, double }, align 8
  %6 = alloca { float, float }, align 4
  %7 = alloca i32, align 4
  %8 = alloca { float, float }, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !39
    #dbg_declare(ptr %2, !30, !DIExpression(), !40)
  %9 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !40
  %10 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !40
  store double 1.000000e+00, ptr %9, align 8, !dbg !41
  store double 2.000000e+00, ptr %10, align 8, !dbg !41
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !42
    #dbg_declare(ptr %3, !32, !DIExpression(), !43)
  %11 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !43
  %12 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !43
  store double 3.000000e+00, ptr %11, align 8, !dbg !44
  store double -1.000000e+00, ptr %12, align 8, !dbg !44
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !45
    #dbg_declare(ptr %4, !33, !DIExpression(), !46)
  %13 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !47
  %14 = load double, ptr %13, align 8, !dbg !47
  %15 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !47
  %16 = load double, ptr %15, align 8, !dbg !47
  %17 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !48
  %18 = load double, ptr %17, align 8, !dbg !48
  %19 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !48
  %20 = load double, ptr %19, align 8, !dbg !48
  %21 = fmul double %14, %18, !dbg !49
  %22 = fmul double %16, %20, !dbg !49
  %23 = fmul double %14, %20, !dbg !49
  %24 = fmul double %16, %18, !dbg !49
  %25 = fsub double %21, %22, !dbg !49
  %26 = fadd double %23, %24, !dbg !49
  %27 = fcmp uno double %25, %25, !dbg !49
  br i1 %27, label %28, label %34, !dbg !49, !prof !50

28:                                               ; preds = %0
  %29 = fcmp uno double %26, %26, !dbg !49
  br i1 %29, label %30, label %34, !dbg !49, !prof !50

30:                                               ; preds = %28
  %31 = call { double, double } @__muldc3(double noundef %14, double noundef %16, double noundef %18, double noundef %20) #3, !dbg !49
  %32 = extractvalue { double, double } %31, 0, !dbg !49
  %33 = extractvalue { double, double } %31, 1, !dbg !49
  br label %34, !dbg !49

34:                                               ; preds = %30, %28, %0
  %35 = phi double [ %25, %0 ], [ %25, %28 ], [ %32, %30 ], !dbg !51
  %36 = phi double [ %26, %0 ], [ %26, %28 ], [ %33, %30 ], !dbg !51
  %37 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !46
  %38 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !46
  store double %35, ptr %37, align 8, !dbg !52
  store double %36, ptr %38, align 8, !dbg !52
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !45
    #dbg_declare(ptr %5, !34, !DIExpression(), !53)
  %39 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !54
  %40 = load double, ptr %39, align 8, !dbg !54
  %41 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !54
  %42 = load double, ptr %41, align 8, !dbg !54
  %43 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !55
  %44 = load double, ptr %43, align 8, !dbg !55
  %45 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !55
  %46 = load double, ptr %45, align 8, !dbg !55
  %47 = call { double, double } @__divdc3(double noundef %40, double noundef %42, double noundef %44, double noundef %46) #3, !dbg !56
  %48 = extractvalue { double, double } %47, 0, !dbg !57
  %49 = extractvalue { double, double } %47, 1, !dbg !57
  %50 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !53
  %51 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !53
  store double %48, ptr %50, align 8, !dbg !58
  store double %49, ptr %51, align 8, !dbg !58
  %52 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !59
  %53 = load double, ptr %52, align 8, !dbg !59
  %54 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !59
  %55 = load double, ptr %54, align 8, !dbg !59
  %56 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !60
  %57 = load double, ptr %56, align 8, !dbg !60
  %58 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !60
  %59 = load double, ptr %58, align 8, !dbg !60
  %60 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !61
  %61 = load double, ptr %60, align 8, !dbg !61
  %62 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !61
  %63 = load double, ptr %62, align 8, !dbg !61
  %64 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !62
  %65 = load double, ptr %64, align 8, !dbg !62
  %66 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !62
  %67 = load double, ptr %66, align 8, !dbg !62
  %68 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %53, double noundef %59, double noundef %61, double noundef %67), !dbg !63
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !64
    #dbg_declare(ptr %6, !35, !DIExpression(), !65)
  %69 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !65
  %70 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !65
  store float 5.000000e-01, ptr %69, align 4, !dbg !66
  store float 5.000000e-01, ptr %70, align 4, !dbg !66
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !67
    #dbg_declare(ptr %7, !37, !DIExpression(), !68)
  store i32 0, ptr %7, align 4, !dbg !69, !tbaa !70
  br label %71, !dbg !67

71:                                               ; preds = %106, %34
  %72 = load i32, ptr %7, align 4, !dbg !71, !tbaa !70
  %73 = icmp slt i32 %72, 5, !dbg !73
  br i1 %73, label %75, label %74, !dbg !74

74:                                               ; preds = %71
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !75
  br label %109

75:                                               ; preds = %71
  %76 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !76
  %77 = load float, ptr %76, align 4, !dbg !76
  %78 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !76
  %79 = load float, ptr %78, align 4, !dbg !76
  %80 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !77
  %81 = load float, ptr %80, align 4, !dbg !77
  %82 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !77
  %83 = load float, ptr %82, align 4, !dbg !77
  %84 = fmul float %77, %81, !dbg !78
  %85 = fmul float %79, %83, !dbg !78
  %86 = fmul float %77, %83, !dbg !78
  %87 = fmul float %79, %81, !dbg !78
  %88 = fsub float %84, %85, !dbg !78
  %89 = fadd float %86, %87, !dbg !78
  %90 = fcmp uno float %88, %88, !dbg !78
  br i1 %90, label %91, label %99, !dbg !78, !prof !50

91:                                               ; preds = %75
  %92 = fcmp uno float %89, %89, !dbg !78
  br i1 %92, label %93, label %99, !dbg !78, !prof !50

93:                                               ; preds = %91
  %94 = call <2 x float> @__mulsc3(float noundef %77, float noundef %79, float noundef %81, float noundef %83) #3, !dbg !79
  store <2 x float> %94, ptr %8, align 4, !dbg !80
  %95 = getelementptr inbounds nuw { float, float }, ptr %8, i32 0, i32 0, !dbg !78
  %96 = load float, ptr %95, align 4, !dbg !78
  %97 = getelementptr inbounds nuw { float, float }, ptr %8, i32 0, i32 1, !dbg !78
  %98 = load float, ptr %97, align 4, !dbg !78
  br label %99, !dbg !78

99:                                               ; preds = %93, %91, %75
  %100 = phi float [ %88, %75 ], [ %88, %91 ], [ %96, %93 ], !dbg !78
  %101 = phi float [ %89, %75 ], [ %89, %91 ], [ %98, %93 ], !dbg !78
  %102 = fadd float %100, 1.000000e-01, !dbg !81
  %103 = fadd float %101, 2.000000e-01, !dbg !81
  %104 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !82
  %105 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !82
  store float %102, ptr %104, align 4, !dbg !83
  store float %103, ptr %105, align 4, !dbg !83
  br label %106, !dbg !84

106:                                              ; preds = %99
  %107 = load i32, ptr %7, align 4, !dbg !85, !tbaa !70
  %108 = add nsw i32 %107, 1, !dbg !86
  store i32 %108, ptr %7, align 4, !dbg !87, !tbaa !70
  br label %71, !dbg !75, !llvm.loop !88

109:                                              ; preds = %74
  %110 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !92
  %111 = load float, ptr %110, align 4, !dbg !92
  %112 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !92
  %113 = load float, ptr %112, align 4, !dbg !92
  %114 = fpext float %111 to double, !dbg !93
  %115 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !94
  %116 = load float, ptr %115, align 4, !dbg !94
  %117 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !94
  %118 = load float, ptr %117, align 4, !dbg !94
  %119 = fpext float %118 to double, !dbg !95
  %120 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %114, double noundef %119), !dbg !96
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !97
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !97
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !97
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !97
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !97
  ret i32 0, !dbg !98
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare { double, double } @__muldc3(double, double, double, double)

declare { double, double } @__divdc3(double, double, double, double)

declare !dbg !99 i32 @printf(ptr noundef, ...) #2

declare <2 x float> @__mulsc3(float, float, float, float)

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/complex_numbers.c", directory: ".", checksumkind: CSK_MD5, checksum: "dfbe4a8b7c69f55703662e7ae6a924eb")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 21)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 11)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !26, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !32, !33, !34, !35, !37}
!30 = !DILocalVariable(name: "z", scope: !25, file: !2, line: 4, type: !31)
!31 = !DIBasicType(name: "complex", size: 128, encoding: DW_ATE_complex_float)
!32 = !DILocalVariable(name: "w", scope: !25, file: !2, line: 5, type: !31)
!33 = !DILocalVariable(name: "p", scope: !25, file: !2, line: 6, type: !31)
!34 = !DILocalVariable(name: "q", scope: !25, file: !2, line: 6, type: !31)
!35 = !DILocalVariable(name: "f", scope: !25, file: !2, line: 8, type: !36)
!36 = !DIBasicType(name: "complex", size: 64, encoding: DW_ATE_complex_float)
!37 = !DILocalVariable(name: "i", scope: !38, file: !2, line: 9, type: !28)
!38 = distinct !DILexicalBlock(scope: !25, file: !2, line: 9, column: 3)
!39 = !DILocation(line: 4, column: 3, scope: !25)
!40 = !DILocation(line: 4, column: 18, scope: !25)
!41 = !DILocation(line: 4, column: 18, scope: !25, atomGroup: 1, atomRank: 1)
!42 = !DILocation(line: 5, column: 3, scope: !25)
!43 = !DILocation(line: 5, column: 18, scope: !25)
!44 = !DILocation(line: 5, column: 18, scope: !25, atomGroup: 2, atomRank: 1)
!45 = !DILocation(line: 6, column: 3, scope: !25)
!46 = !DILocation(line: 6, column: 18, scope: !25)
!47 = !DILocation(line: 6, column: 22, scope: !25)
!48 = !DILocation(line: 6, column: 26, scope: !25)
!49 = !DILocation(line: 6, column: 24, scope: !25)
!50 = !{!"branch_weights", i32 1, i32 1048575}
!51 = !DILocation(line: 6, column: 24, scope: !25, atomGroup: 3, atomRank: 2)
!52 = !DILocation(line: 6, column: 18, scope: !25, atomGroup: 3, atomRank: 1)
!53 = !DILocation(line: 6, column: 29, scope: !25)
!54 = !DILocation(line: 6, column: 33, scope: !25)
!55 = !DILocation(line: 6, column: 37, scope: !25)
!56 = !DILocation(line: 6, column: 35, scope: !25)
!57 = !DILocation(line: 6, column: 35, scope: !25, atomGroup: 4, atomRank: 2)
!58 = !DILocation(line: 6, column: 29, scope: !25, atomGroup: 4, atomRank: 1)
!59 = !DILocation(line: 7, column: 41, scope: !25)
!60 = !DILocation(line: 7, column: 51, scope: !25)
!61 = !DILocation(line: 7, column: 61, scope: !25)
!62 = !DILocation(line: 7, column: 71, scope: !25)
!63 = !DILocation(line: 7, column: 3, scope: !25)
!64 = !DILocation(line: 8, column: 3, scope: !25)
!65 = !DILocation(line: 8, column: 17, scope: !25)
!66 = !DILocation(line: 8, column: 17, scope: !25, atomGroup: 5, atomRank: 1)
!67 = !DILocation(line: 9, column: 8, scope: !38)
!68 = !DILocation(line: 9, column: 12, scope: !38)
!69 = !DILocation(line: 9, column: 12, scope: !38, atomGroup: 6, atomRank: 1)
!70 = !{!22, !22, i64 0}
!71 = !DILocation(line: 9, column: 19, scope: !72)
!72 = distinct !DILexicalBlock(scope: !38, file: !2, line: 9, column: 3)
!73 = !DILocation(line: 9, column: 21, scope: !72, atomGroup: 7, atomRank: 1)
!74 = !DILocation(line: 9, column: 3, scope: !38, atomGroup: 8, atomRank: 1)
!75 = !DILocation(line: 9, column: 3, scope: !72)
!76 = !DILocation(line: 9, column: 35, scope: !72)
!77 = !DILocation(line: 9, column: 39, scope: !72)
!78 = !DILocation(line: 9, column: 37, scope: !72)
!79 = !DILocation(line: 9, column: 37, scope: !72, atomGroup: 9, atomRank: 2)
!80 = !DILocation(line: 9, column: 37, scope: !72, atomGroup: 9, atomRank: 1)
!81 = !DILocation(line: 9, column: 41, scope: !72, atomGroup: 9, atomRank: 2)
!82 = !DILocation(line: 9, column: 33, scope: !72)
!83 = !DILocation(line: 9, column: 33, scope: !72, atomGroup: 9, atomRank: 1)
!84 = !DILocation(line: 9, column: 31, scope: !72, atomGroup: 11, atomRank: 1)
!85 = !DILocation(line: 9, column: 27, scope: !72)
!86 = !DILocation(line: 9, column: 27, scope: !72, atomGroup: 10, atomRank: 2)
!87 = !DILocation(line: 9, column: 27, scope: !72, atomGroup: 10, atomRank: 1)
!88 = distinct !{!88, !89, !90, !91}
!89 = !DILocation(line: 9, column: 3, scope: !38)
!90 = !DILocation(line: 9, column: 59, scope: !38)
!91 = !{!"llvm.loop.mustprogress"}
!92 = !DILocation(line: 10, column: 32, scope: !25)
!93 = !DILocation(line: 10, column: 25, scope: !25)
!94 = !DILocation(line: 10, column: 43, scope: !25)
!95 = !DILocation(line: 10, column: 36, scope: !25)
!96 = !DILocation(line: 10, column: 3, scope: !25)
!97 = !DILocation(line: 12, column: 1, scope: !25)
!98 = !DILocation(line: 11, column: 3, scope: !25, atomGroup: 13, atomRank: 1)
!99 = !DISubprogram(name: "printf", scope: !100, file: !100, line: 370, type: !101, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!100 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!101 = !DISubroutineType(types: !102)
!102 = !{!28, !103, null}
!103 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !104)
!104 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !105, size: 64)
!105 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
