; @source: tests/e2e/src/misc/complex_numbers.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/complex_numbers.c'
source_filename = "tests/e2e/src/misc/complex_numbers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%.6f %.6f %.6f %.6f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"%.6f %.6f\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
  %1 = alloca i32, align 4
  %2 = alloca { double, double }, align 8
  %3 = alloca { double, double }, align 8
  %4 = alloca { double, double }, align 8
  %5 = alloca { double, double }, align 8
  %6 = alloca { float, float }, align 4
  %7 = alloca i32, align 4
  %8 = alloca { float, float }, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !26, !DIExpression(), !28)
  %9 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !28
  %10 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !28
  store double 1.000000e+00, ptr %9, align 8, !dbg !28
  store double 2.000000e+00, ptr %10, align 8, !dbg !28
    #dbg_declare(ptr %3, !29, !DIExpression(), !30)
  %11 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !30
  %12 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !30
  store double 3.000000e+00, ptr %11, align 8, !dbg !30
  store double -1.000000e+00, ptr %12, align 8, !dbg !30
    #dbg_declare(ptr %4, !31, !DIExpression(), !32)
  %13 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !33
  %14 = load double, ptr %13, align 8, !dbg !33
  %15 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !33
  %16 = load double, ptr %15, align 8, !dbg !33
  %17 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !34
  %18 = load double, ptr %17, align 8, !dbg !34
  %19 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !34
  %20 = load double, ptr %19, align 8, !dbg !34
  %21 = fmul double %14, %18, !dbg !35
  %22 = fmul double %16, %20, !dbg !35
  %23 = fmul double %14, %20, !dbg !35
  %24 = fmul double %16, %18, !dbg !35
  %25 = fsub double %21, %22, !dbg !35
  %26 = fadd double %23, %24, !dbg !35
  %27 = fcmp uno double %25, %25, !dbg !35
  br i1 %27, label %28, label %34, !dbg !35, !prof !36

28:                                               ; preds = %0
  %29 = fcmp uno double %26, %26, !dbg !35
  br i1 %29, label %30, label %34, !dbg !35, !prof !36

30:                                               ; preds = %28
  %31 = call { double, double } @__muldc3(double noundef %14, double noundef %16, double noundef %18, double noundef %20) #2, !dbg !35
  %32 = extractvalue { double, double } %31, 0, !dbg !35
  %33 = extractvalue { double, double } %31, 1, !dbg !35
  br label %34, !dbg !35

34:                                               ; preds = %30, %28, %0
  %35 = phi double [ %25, %0 ], [ %25, %28 ], [ %32, %30 ], !dbg !35
  %36 = phi double [ %26, %0 ], [ %26, %28 ], [ %33, %30 ], !dbg !35
  %37 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !32
  %38 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !32
  store double %35, ptr %37, align 8, !dbg !32
  store double %36, ptr %38, align 8, !dbg !32
    #dbg_declare(ptr %5, !37, !DIExpression(), !38)
  %39 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !39
  %40 = load double, ptr %39, align 8, !dbg !39
  %41 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !39
  %42 = load double, ptr %41, align 8, !dbg !39
  %43 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !40
  %44 = load double, ptr %43, align 8, !dbg !40
  %45 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !40
  %46 = load double, ptr %45, align 8, !dbg !40
  %47 = call { double, double } @__divdc3(double noundef %40, double noundef %42, double noundef %44, double noundef %46) #2, !dbg !41
  %48 = extractvalue { double, double } %47, 0, !dbg !41
  %49 = extractvalue { double, double } %47, 1, !dbg !41
  %50 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !38
  %51 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !38
  store double %48, ptr %50, align 8, !dbg !38
  store double %49, ptr %51, align 8, !dbg !38
  %52 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !42
  %53 = load double, ptr %52, align 8, !dbg !42
  %54 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !42
  %55 = load double, ptr %54, align 8, !dbg !42
  %56 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !43
  %57 = load double, ptr %56, align 8, !dbg !43
  %58 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !43
  %59 = load double, ptr %58, align 8, !dbg !43
  %60 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !44
  %61 = load double, ptr %60, align 8, !dbg !44
  %62 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !44
  %63 = load double, ptr %62, align 8, !dbg !44
  %64 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0, !dbg !45
  %65 = load double, ptr %64, align 8, !dbg !45
  %66 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1, !dbg !45
  %67 = load double, ptr %66, align 8, !dbg !45
  %68 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %53, double noundef %59, double noundef %61, double noundef %67), !dbg !46
    #dbg_declare(ptr %6, !47, !DIExpression(), !49)
  %69 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !49
  %70 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !49
  store float 5.000000e-01, ptr %69, align 4, !dbg !49
  store float 5.000000e-01, ptr %70, align 4, !dbg !49
    #dbg_declare(ptr %7, !50, !DIExpression(), !52)
  store i32 0, ptr %7, align 4, !dbg !52
  br label %71, !dbg !53

71:                                               ; preds = %105, %34
  %72 = load i32, ptr %7, align 4, !dbg !54
  %73 = icmp slt i32 %72, 5, !dbg !56
  br i1 %73, label %74, label %108, !dbg !57

74:                                               ; preds = %71
  %75 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !58
  %76 = load float, ptr %75, align 4, !dbg !58
  %77 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !58
  %78 = load float, ptr %77, align 4, !dbg !58
  %79 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !59
  %80 = load float, ptr %79, align 4, !dbg !59
  %81 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !59
  %82 = load float, ptr %81, align 4, !dbg !59
  %83 = fmul float %76, %80, !dbg !60
  %84 = fmul float %78, %82, !dbg !60
  %85 = fmul float %76, %82, !dbg !60
  %86 = fmul float %78, %80, !dbg !60
  %87 = fsub float %83, %84, !dbg !60
  %88 = fadd float %85, %86, !dbg !60
  %89 = fcmp uno float %87, %87, !dbg !60
  br i1 %89, label %90, label %98, !dbg !60, !prof !36

90:                                               ; preds = %74
  %91 = fcmp uno float %88, %88, !dbg !60
  br i1 %91, label %92, label %98, !dbg !60, !prof !36

92:                                               ; preds = %90
  %93 = call <2 x float> @__mulsc3(float noundef %76, float noundef %78, float noundef %80, float noundef %82) #2, !dbg !60
  store <2 x float> %93, ptr %8, align 4, !dbg !60
  %94 = getelementptr inbounds nuw { float, float }, ptr %8, i32 0, i32 0, !dbg !60
  %95 = load float, ptr %94, align 4, !dbg !60
  %96 = getelementptr inbounds nuw { float, float }, ptr %8, i32 0, i32 1, !dbg !60
  %97 = load float, ptr %96, align 4, !dbg !60
  br label %98, !dbg !60

98:                                               ; preds = %92, %90, %74
  %99 = phi float [ %87, %74 ], [ %87, %90 ], [ %95, %92 ], !dbg !60
  %100 = phi float [ %88, %74 ], [ %88, %90 ], [ %97, %92 ], !dbg !60
  %101 = fadd float %99, 1.000000e-01, !dbg !61
  %102 = fadd float %100, 2.000000e-01, !dbg !61
  %103 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !62
  %104 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !62
  store float %101, ptr %103, align 4, !dbg !62
  store float %102, ptr %104, align 4, !dbg !62
  br label %105, !dbg !63

105:                                              ; preds = %98
  %106 = load i32, ptr %7, align 4, !dbg !64
  %107 = add nsw i32 %106, 1, !dbg !64
  store i32 %107, ptr %7, align 4, !dbg !64
  br label %71, !dbg !65, !llvm.loop !66

108:                                              ; preds = %71
  %109 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !69
  %110 = load float, ptr %109, align 4, !dbg !69
  %111 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !69
  %112 = load float, ptr %111, align 4, !dbg !69
  %113 = fpext float %110 to double, !dbg !70
  %114 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 0, !dbg !71
  %115 = load float, ptr %114, align 4, !dbg !71
  %116 = getelementptr inbounds nuw { float, float }, ptr %6, i32 0, i32 1, !dbg !71
  %117 = load float, ptr %116, align 4, !dbg !71
  %118 = fpext float %117 to double, !dbg !72
  %119 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %113, double noundef %118), !dbg !73
  ret i32 0, !dbg !74
}

declare { double, double } @__muldc3(double, double, double, double)

declare { double, double } @__divdc3(double, double, double, double)

declare i32 @printf(ptr noundef, ...) #1

declare <2 x float> @__mulsc3(float, float, float, float)

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !22, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{}
!26 = !DILocalVariable(name: "z", scope: !21, file: !2, line: 4, type: !27)
!27 = !DIBasicType(name: "complex", size: 128, encoding: DW_ATE_complex_float)
!28 = !DILocation(line: 4, column: 18, scope: !21)
!29 = !DILocalVariable(name: "w", scope: !21, file: !2, line: 5, type: !27)
!30 = !DILocation(line: 5, column: 18, scope: !21)
!31 = !DILocalVariable(name: "p", scope: !21, file: !2, line: 6, type: !27)
!32 = !DILocation(line: 6, column: 18, scope: !21)
!33 = !DILocation(line: 6, column: 22, scope: !21)
!34 = !DILocation(line: 6, column: 26, scope: !21)
!35 = !DILocation(line: 6, column: 24, scope: !21)
!36 = !{!"branch_weights", i32 1, i32 1048575}
!37 = !DILocalVariable(name: "q", scope: !21, file: !2, line: 6, type: !27)
!38 = !DILocation(line: 6, column: 29, scope: !21)
!39 = !DILocation(line: 6, column: 33, scope: !21)
!40 = !DILocation(line: 6, column: 37, scope: !21)
!41 = !DILocation(line: 6, column: 35, scope: !21)
!42 = !DILocation(line: 7, column: 41, scope: !21)
!43 = !DILocation(line: 7, column: 51, scope: !21)
!44 = !DILocation(line: 7, column: 61, scope: !21)
!45 = !DILocation(line: 7, column: 71, scope: !21)
!46 = !DILocation(line: 7, column: 3, scope: !21)
!47 = !DILocalVariable(name: "f", scope: !21, file: !2, line: 8, type: !48)
!48 = !DIBasicType(name: "complex", size: 64, encoding: DW_ATE_complex_float)
!49 = !DILocation(line: 8, column: 17, scope: !21)
!50 = !DILocalVariable(name: "i", scope: !51, file: !2, line: 9, type: !24)
!51 = distinct !DILexicalBlock(scope: !21, file: !2, line: 9, column: 3)
!52 = !DILocation(line: 9, column: 12, scope: !51)
!53 = !DILocation(line: 9, column: 8, scope: !51)
!54 = !DILocation(line: 9, column: 19, scope: !55)
!55 = distinct !DILexicalBlock(scope: !51, file: !2, line: 9, column: 3)
!56 = !DILocation(line: 9, column: 21, scope: !55)
!57 = !DILocation(line: 9, column: 3, scope: !51)
!58 = !DILocation(line: 9, column: 35, scope: !55)
!59 = !DILocation(line: 9, column: 39, scope: !55)
!60 = !DILocation(line: 9, column: 37, scope: !55)
!61 = !DILocation(line: 9, column: 41, scope: !55)
!62 = !DILocation(line: 9, column: 33, scope: !55)
!63 = !DILocation(line: 9, column: 31, scope: !55)
!64 = !DILocation(line: 9, column: 27, scope: !55)
!65 = !DILocation(line: 9, column: 3, scope: !55)
!66 = distinct !{!66, !57, !67, !68}
!67 = !DILocation(line: 9, column: 59, scope: !51)
!68 = !{!"llvm.loop.mustprogress"}
!69 = !DILocation(line: 10, column: 32, scope: !21)
!70 = !DILocation(line: 10, column: 25, scope: !21)
!71 = !DILocation(line: 10, column: 43, scope: !21)
!72 = !DILocation(line: 10, column: 36, scope: !21)
!73 = !DILocation(line: 10, column: 3, scope: !21)
!74 = !DILocation(line: 11, column: 3, scope: !21)
