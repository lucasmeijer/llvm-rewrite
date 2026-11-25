; @source: tests/e2e/src/float/float_arith.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/float_arith.c'
source_filename = "tests/e2e/src/float/float_arith.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%.6f %.6f %.6f %.6f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"%.6e %.6e %.17g\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [6 x i8] c"%.7f\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [12 x i8] c"%.17g %.6f\0A\00", align 1, !dbg !17

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !31 {
  %1 = alloca i32, align 4
  %2 = alloca float, align 4
  %3 = alloca float, align 4
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca float, align 4
  %7 = alloca i32, align 4
  %8 = alloca double, align 8
  %9 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !36, !DIExpression(), !38)
  store float 1.250000e+00, ptr %2, align 4, !dbg !38
    #dbg_declare(ptr %3, !39, !DIExpression(), !40)
  store float -3.500000e+00, ptr %3, align 4, !dbg !40
    #dbg_declare(ptr %4, !41, !DIExpression(), !43)
  store double 1.000000e+100, ptr %4, align 8, !dbg !43
    #dbg_declare(ptr %5, !44, !DIExpression(), !45)
  store double 3.000000e+00, ptr %5, align 8, !dbg !45
  %10 = load float, ptr %2, align 4, !dbg !46
  %11 = load float, ptr %3, align 4, !dbg !47
  %12 = fadd float %10, %11, !dbg !48
  %13 = fpext float %12 to double, !dbg !46
  %14 = load float, ptr %2, align 4, !dbg !49
  %15 = load float, ptr %3, align 4, !dbg !50
  %16 = fsub float %14, %15, !dbg !51
  %17 = fpext float %16 to double, !dbg !49
  %18 = load float, ptr %2, align 4, !dbg !52
  %19 = load float, ptr %3, align 4, !dbg !53
  %20 = fmul float %18, %19, !dbg !54
  %21 = fpext float %20 to double, !dbg !52
  %22 = load float, ptr %2, align 4, !dbg !55
  %23 = load float, ptr %3, align 4, !dbg !56
  %24 = fdiv float %22, %23, !dbg !57
  %25 = fpext float %24 to double, !dbg !55
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %13, double noundef %17, double noundef %21, double noundef %25), !dbg !58
  %27 = load double, ptr %4, align 8, !dbg !59
  %28 = load double, ptr %5, align 8, !dbg !60
  %29 = fmul double %27, %28, !dbg !61
  %30 = load double, ptr %4, align 8, !dbg !62
  %31 = load double, ptr %5, align 8, !dbg !63
  %32 = fdiv double %30, %31, !dbg !64
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %29, double noundef %32, double noundef f0x3FD5555555555555), !dbg !65
    #dbg_declare(ptr %6, !66, !DIExpression(), !67)
  store float 0.000000e+00, ptr %6, align 4, !dbg !67
    #dbg_declare(ptr %7, !68, !DIExpression(), !70)
  store i32 1, ptr %7, align 4, !dbg !70
  br label %34, !dbg !71

34:                                               ; preds = %43, %0
  %35 = load i32, ptr %7, align 4, !dbg !72
  %36 = icmp sle i32 %35, 100, !dbg !74
  br i1 %36, label %37, label %46, !dbg !75

37:                                               ; preds = %34
  %38 = load i32, ptr %7, align 4, !dbg !76
  %39 = sitofp i32 %38 to float, !dbg !76
  %40 = fdiv float 1.000000e+00, %39, !dbg !77
  %41 = load float, ptr %6, align 4, !dbg !78
  %42 = fadd float %41, %40, !dbg !78
  store float %42, ptr %6, align 4, !dbg !78
  br label %43, !dbg !79

43:                                               ; preds = %37
  %44 = load i32, ptr %7, align 4, !dbg !80
  %45 = add nsw i32 %44, 1, !dbg !80
  store i32 %45, ptr %7, align 4, !dbg !80
  br label %34, !dbg !81, !llvm.loop !82

46:                                               ; preds = %34
  %47 = load float, ptr %6, align 4, !dbg !85
  %48 = fpext float %47 to double, !dbg !85
  %49 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %48), !dbg !86
    #dbg_declare(ptr %8, !87, !DIExpression(), !88)
  store double 2.000000e+00, ptr %8, align 8, !dbg !88
    #dbg_declare(ptr %9, !89, !DIExpression(), !91)
  store i32 0, ptr %9, align 4, !dbg !91
  br label %50, !dbg !92

50:                                               ; preds = %59, %46
  %51 = load i32, ptr %9, align 4, !dbg !93
  %52 = icmp slt i32 %51, 6, !dbg !95
  br i1 %52, label %53, label %62, !dbg !96

53:                                               ; preds = %50
  %54 = load double, ptr %8, align 8, !dbg !97
  %55 = load double, ptr %8, align 8, !dbg !98
  %56 = fdiv double 2.000000e+00, %55, !dbg !99
  %57 = fadd double %54, %56, !dbg !100
  %58 = fdiv double %57, 2.000000e+00, !dbg !101
  store double %58, ptr %8, align 8, !dbg !102
  br label %59, !dbg !103

59:                                               ; preds = %53
  %60 = load i32, ptr %9, align 4, !dbg !104
  %61 = add nsw i32 %60, 1, !dbg !104
  store i32 %61, ptr %9, align 4, !dbg !104
  br label %50, !dbg !105, !llvm.loop !106

62:                                               ; preds = %50
  %63 = load double, ptr %8, align 8, !dbg !108
  %64 = load float, ptr %2, align 4, !dbg !109
  %65 = fneg float %64, !dbg !110
  %66 = fpext float %65 to double, !dbg !110
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %63, double noundef %66), !dbg !111
  ret i32 0, !dbg !112
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!24, !25, !26, !27, !28, !29}
!llvm.ident = !{!30}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/float_arith.c", directory: ".", checksumkind: CSK_MD5, checksum: "dc09705ca19629ab30f8d8976a50cd4b")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 21)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 6)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 12)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !23, splitDebugInlining: false, nameTableKind: None)
!23 = !{!0, !7, !12, !17}
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{i32 7, !"frame-pointer", i32 2}
!30 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!31 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !32, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !22, retainedNodes: !35)
!32 = !DISubroutineType(types: !33)
!33 = !{!34}
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !{}
!36 = !DILocalVariable(name: "a", scope: !31, file: !2, line: 3, type: !37)
!37 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!38 = !DILocation(line: 3, column: 9, scope: !31)
!39 = !DILocalVariable(name: "b", scope: !31, file: !2, line: 3, type: !37)
!40 = !DILocation(line: 3, column: 20, scope: !31)
!41 = !DILocalVariable(name: "c", scope: !31, file: !2, line: 4, type: !42)
!42 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!43 = !DILocation(line: 4, column: 10, scope: !31)
!44 = !DILocalVariable(name: "d", scope: !31, file: !2, line: 4, type: !42)
!45 = !DILocation(line: 4, column: 21, scope: !31)
!46 = !DILocation(line: 5, column: 35, scope: !31)
!47 = !DILocation(line: 5, column: 39, scope: !31)
!48 = !DILocation(line: 5, column: 37, scope: !31)
!49 = !DILocation(line: 5, column: 42, scope: !31)
!50 = !DILocation(line: 5, column: 46, scope: !31)
!51 = !DILocation(line: 5, column: 44, scope: !31)
!52 = !DILocation(line: 5, column: 49, scope: !31)
!53 = !DILocation(line: 5, column: 53, scope: !31)
!54 = !DILocation(line: 5, column: 51, scope: !31)
!55 = !DILocation(line: 5, column: 56, scope: !31)
!56 = !DILocation(line: 5, column: 60, scope: !31)
!57 = !DILocation(line: 5, column: 58, scope: !31)
!58 = !DILocation(line: 5, column: 3, scope: !31)
!59 = !DILocation(line: 6, column: 31, scope: !31)
!60 = !DILocation(line: 6, column: 35, scope: !31)
!61 = !DILocation(line: 6, column: 33, scope: !31)
!62 = !DILocation(line: 6, column: 38, scope: !31)
!63 = !DILocation(line: 6, column: 42, scope: !31)
!64 = !DILocation(line: 6, column: 40, scope: !31)
!65 = !DILocation(line: 6, column: 3, scope: !31)
!66 = !DILocalVariable(name: "acc", scope: !31, file: !2, line: 7, type: !37)
!67 = !DILocation(line: 7, column: 9, scope: !31)
!68 = !DILocalVariable(name: "i", scope: !69, file: !2, line: 8, type: !34)
!69 = distinct !DILexicalBlock(scope: !31, file: !2, line: 8, column: 3)
!70 = !DILocation(line: 8, column: 12, scope: !69)
!71 = !DILocation(line: 8, column: 8, scope: !69)
!72 = !DILocation(line: 8, column: 19, scope: !73)
!73 = distinct !DILexicalBlock(scope: !69, file: !2, line: 8, column: 3)
!74 = !DILocation(line: 8, column: 21, scope: !73)
!75 = !DILocation(line: 8, column: 3, scope: !69)
!76 = !DILocation(line: 8, column: 48, scope: !73)
!77 = !DILocation(line: 8, column: 46, scope: !73)
!78 = !DILocation(line: 8, column: 38, scope: !73)
!79 = !DILocation(line: 8, column: 34, scope: !73)
!80 = !DILocation(line: 8, column: 30, scope: !73)
!81 = !DILocation(line: 8, column: 3, scope: !73)
!82 = distinct !{!82, !75, !83, !84}
!83 = !DILocation(line: 8, column: 48, scope: !69)
!84 = !{!"llvm.loop.mustprogress"}
!85 = !DILocation(line: 9, column: 20, scope: !31)
!86 = !DILocation(line: 9, column: 3, scope: !31)
!87 = !DILocalVariable(name: "x", scope: !31, file: !2, line: 10, type: !42)
!88 = !DILocation(line: 10, column: 10, scope: !31)
!89 = !DILocalVariable(name: "i", scope: !90, file: !2, line: 11, type: !34)
!90 = distinct !DILexicalBlock(scope: !31, file: !2, line: 11, column: 3)
!91 = !DILocation(line: 11, column: 12, scope: !90)
!92 = !DILocation(line: 11, column: 8, scope: !90)
!93 = !DILocation(line: 11, column: 19, scope: !94)
!94 = distinct !DILexicalBlock(scope: !90, file: !2, line: 11, column: 3)
!95 = !DILocation(line: 11, column: 21, scope: !94)
!96 = !DILocation(line: 11, column: 3, scope: !90)
!97 = !DILocation(line: 11, column: 36, scope: !94)
!98 = !DILocation(line: 11, column: 46, scope: !94)
!99 = !DILocation(line: 11, column: 44, scope: !94)
!100 = !DILocation(line: 11, column: 38, scope: !94)
!101 = !DILocation(line: 11, column: 49, scope: !94)
!102 = !DILocation(line: 11, column: 33, scope: !94)
!103 = !DILocation(line: 11, column: 31, scope: !94)
!104 = !DILocation(line: 11, column: 27, scope: !94)
!105 = !DILocation(line: 11, column: 3, scope: !94)
!106 = distinct !{!106, !96, !107, !84}
!107 = !DILocation(line: 11, column: 51, scope: !90)
!108 = !DILocation(line: 12, column: 26, scope: !31)
!109 = !DILocation(line: 12, column: 30, scope: !31)
!110 = !DILocation(line: 12, column: 29, scope: !31)
!111 = !DILocation(line: 12, column: 3, scope: !31)
!112 = !DILocation(line: 13, column: 3, scope: !31)
