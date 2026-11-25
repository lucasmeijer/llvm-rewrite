; @source: tests/e2e/src/misc/vectors.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/vectors.c'
source_filename = "tests/e2e/src/misc/vectors.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [21 x i8] c"%.3f %.3f %.3f %.3f\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [11 x i8] c"%.3f %.3f\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !26 {
  %1 = alloca i32, align 4
  %2 = alloca <4 x i32>, align 16
  %3 = alloca <4 x i32>, align 16
  %4 = alloca <4 x i32>, align 16
  %5 = alloca <4 x float>, align 16
  %6 = alloca <4 x float>, align 16
  %7 = alloca <2 x double>, align 16
  %8 = alloca <4 x i32>, align 16
  %9 = alloca <4 x i32>, align 16
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !31, !DIExpression(), !36)
  store <4 x i32> <i32 1, i32 2, i32 3, i32 4>, ptr %2, align 16, !dbg !36
    #dbg_declare(ptr %3, !37, !DIExpression(), !38)
  store <4 x i32> <i32 10, i32 20, i32 30, i32 40>, ptr %3, align 16, !dbg !38
    #dbg_declare(ptr %4, !39, !DIExpression(), !40)
  %10 = load <4 x i32>, ptr %2, align 16, !dbg !41
  %11 = load <4 x i32>, ptr %3, align 16, !dbg !42
  %12 = mul <4 x i32> %10, %11, !dbg !43
  %13 = load <4 x i32>, ptr %3, align 16, !dbg !44
  %14 = ashr <4 x i32> %13, splat (i32 1), !dbg !45
  %15 = add <4 x i32> %12, %14, !dbg !46
  %16 = load <4 x i32>, ptr %2, align 16, !dbg !47
  %17 = and <4 x i32> %16, splat (i32 1), !dbg !48
  %18 = sub <4 x i32> %15, %17, !dbg !49
  store <4 x i32> %18, ptr %4, align 16, !dbg !40
    #dbg_declare(ptr %5, !50, !DIExpression(), !54)
  store <4 x float> <float 1.500000e+00, float -2.000000e+00, float 2.500000e-01, float 8.000000e+00>, ptr %5, align 16, !dbg !54
    #dbg_declare(ptr %6, !55, !DIExpression(), !56)
  %19 = load <4 x float>, ptr %5, align 16, !dbg !57
  %20 = load <4 x float>, ptr %5, align 16, !dbg !58
  %21 = call <4 x float> @llvm.fmuladd.v4f32(<4 x float> %19, <4 x float> %20, <4 x float> splat (float 1.000000e+00)), !dbg !59
  store <4 x float> %21, ptr %6, align 16, !dbg !56
    #dbg_declare(ptr %7, !60, !DIExpression(), !66)
  store <2 x double> <double 3.000000e+00, double 4.000000e+00>, ptr %7, align 16, !dbg !66
  %22 = load <2 x double>, ptr %7, align 16, !dbg !67
  %23 = fdiv <2 x double> %22, splat (double 2.000000e+00), !dbg !68
  store <2 x double> %23, ptr %7, align 16, !dbg !69
  %24 = load <4 x i32>, ptr %4, align 16, !dbg !70
  %25 = extractelement <4 x i32> %24, i32 0, !dbg !70
  %26 = load <4 x i32>, ptr %4, align 16, !dbg !71
  %27 = extractelement <4 x i32> %26, i32 1, !dbg !71
  %28 = load <4 x i32>, ptr %4, align 16, !dbg !72
  %29 = extractelement <4 x i32> %28, i32 2, !dbg !72
  %30 = load <4 x i32>, ptr %4, align 16, !dbg !73
  %31 = extractelement <4 x i32> %30, i32 3, !dbg !73
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25, i32 noundef %27, i32 noundef %29, i32 noundef %31), !dbg !74
  %33 = load <4 x float>, ptr %6, align 16, !dbg !75
  %34 = extractelement <4 x float> %33, i32 0, !dbg !75
  %35 = fpext float %34 to double, !dbg !75
  %36 = load <4 x float>, ptr %6, align 16, !dbg !76
  %37 = extractelement <4 x float> %36, i32 1, !dbg !76
  %38 = fpext float %37 to double, !dbg !76
  %39 = load <4 x float>, ptr %6, align 16, !dbg !77
  %40 = extractelement <4 x float> %39, i32 2, !dbg !77
  %41 = fpext float %40 to double, !dbg !77
  %42 = load <4 x float>, ptr %6, align 16, !dbg !78
  %43 = extractelement <4 x float> %42, i32 3, !dbg !78
  %44 = fpext float %43 to double, !dbg !78
  %45 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %35, double noundef %38, double noundef %41, double noundef %44), !dbg !79
  %46 = load <2 x double>, ptr %7, align 16, !dbg !80
  %47 = extractelement <2 x double> %46, i32 0, !dbg !80
  %48 = load <2 x double>, ptr %7, align 16, !dbg !81
  %49 = extractelement <2 x double> %48, i32 1, !dbg !81
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %47, double noundef %49), !dbg !82
    #dbg_declare(ptr %8, !83, !DIExpression(), !84)
  %51 = load <4 x i32>, ptr %2, align 16, !dbg !85
  store <4 x i32> splat (i32 2), ptr %9, align 16, !dbg !86
  %52 = load <4 x i32>, ptr %9, align 16, !dbg !86
  %53 = icmp sgt <4 x i32> %51, %52, !dbg !87
  %54 = sext <4 x i1> %53 to <4 x i32>, !dbg !87
  store <4 x i32> %54, ptr %8, align 16, !dbg !84
  %55 = load <4 x i32>, ptr %8, align 16, !dbg !88
  %56 = extractelement <4 x i32> %55, i32 0, !dbg !88
  %57 = load <4 x i32>, ptr %8, align 16, !dbg !89
  %58 = extractelement <4 x i32> %57, i32 1, !dbg !89
  %59 = load <4 x i32>, ptr %8, align 16, !dbg !90
  %60 = extractelement <4 x i32> %59, i32 2, !dbg !90
  %61 = load <4 x i32>, ptr %8, align 16, !dbg !91
  %62 = extractelement <4 x i32> %61, i32 3, !dbg !91
  %63 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %56, i32 noundef %58, i32 noundef %60, i32 noundef %62), !dbg !92
  ret i32 0, !dbg !93
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x float> @llvm.fmuladd.v4f32(<4 x float>, <4 x float>, <4 x float>) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/vectors.c", directory: ".", checksumkind: CSK_MD5, checksum: "5c86e249d3a6e58fbce808259c36aa5d")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 21)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 11)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !27, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !30)
!27 = !DISubroutineType(types: !28)
!28 = !{!29}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{}
!31 = !DILocalVariable(name: "a", scope: !26, file: !2, line: 6, type: !32)
!32 = !DIDerivedType(tag: DW_TAG_typedef, name: "v4i", file: !2, line: 2, baseType: !33)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !29, size: 128, flags: DIFlagVector, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 4)
!36 = !DILocation(line: 6, column: 7, scope: !26)
!37 = !DILocalVariable(name: "b", scope: !26, file: !2, line: 6, type: !32)
!38 = !DILocation(line: 6, column: 25, scope: !26)
!39 = !DILocalVariable(name: "c", scope: !26, file: !2, line: 7, type: !32)
!40 = !DILocation(line: 7, column: 7, scope: !26)
!41 = !DILocation(line: 7, column: 11, scope: !26)
!42 = !DILocation(line: 7, column: 15, scope: !26)
!43 = !DILocation(line: 7, column: 13, scope: !26)
!44 = !DILocation(line: 7, column: 20, scope: !26)
!45 = !DILocation(line: 7, column: 22, scope: !26)
!46 = !DILocation(line: 7, column: 17, scope: !26)
!47 = !DILocation(line: 7, column: 31, scope: !26)
!48 = !DILocation(line: 7, column: 33, scope: !26)
!49 = !DILocation(line: 7, column: 28, scope: !26)
!50 = !DILocalVariable(name: "f", scope: !26, file: !2, line: 8, type: !51)
!51 = !DIDerivedType(tag: DW_TAG_typedef, name: "v4f", file: !2, line: 3, baseType: !52)
!52 = !DICompositeType(tag: DW_TAG_array_type, baseType: !53, size: 128, flags: DIFlagVector, elements: !34)
!53 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!54 = !DILocation(line: 8, column: 7, scope: !26)
!55 = !DILocalVariable(name: "g", scope: !26, file: !2, line: 9, type: !51)
!56 = !DILocation(line: 9, column: 7, scope: !26)
!57 = !DILocation(line: 9, column: 11, scope: !26)
!58 = !DILocation(line: 9, column: 15, scope: !26)
!59 = !DILocation(line: 9, column: 17, scope: !26)
!60 = !DILocalVariable(name: "d", scope: !26, file: !2, line: 10, type: !61)
!61 = !DIDerivedType(tag: DW_TAG_typedef, name: "v2d", file: !2, line: 4, baseType: !62)
!62 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 128, flags: DIFlagVector, elements: !64)
!63 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!64 = !{!65}
!65 = !DISubrange(count: 2)
!66 = !DILocation(line: 10, column: 7, scope: !26)
!67 = !DILocation(line: 11, column: 7, scope: !26)
!68 = !DILocation(line: 11, column: 9, scope: !26)
!69 = !DILocation(line: 11, column: 5, scope: !26)
!70 = !DILocation(line: 12, column: 27, scope: !26)
!71 = !DILocation(line: 12, column: 33, scope: !26)
!72 = !DILocation(line: 12, column: 39, scope: !26)
!73 = !DILocation(line: 12, column: 45, scope: !26)
!74 = !DILocation(line: 12, column: 3, scope: !26)
!75 = !DILocation(line: 13, column: 35, scope: !26)
!76 = !DILocation(line: 13, column: 41, scope: !26)
!77 = !DILocation(line: 13, column: 47, scope: !26)
!78 = !DILocation(line: 13, column: 53, scope: !26)
!79 = !DILocation(line: 13, column: 3, scope: !26)
!80 = !DILocation(line: 14, column: 25, scope: !26)
!81 = !DILocation(line: 14, column: 31, scope: !26)
!82 = !DILocation(line: 14, column: 3, scope: !26)
!83 = !DILocalVariable(name: "m", scope: !26, file: !2, line: 15, type: !32)
!84 = !DILocation(line: 15, column: 7, scope: !26)
!85 = !DILocation(line: 15, column: 11, scope: !26)
!86 = !DILocation(line: 15, column: 15, scope: !26)
!87 = !DILocation(line: 15, column: 13, scope: !26)
!88 = !DILocation(line: 16, column: 27, scope: !26)
!89 = !DILocation(line: 16, column: 33, scope: !26)
!90 = !DILocation(line: 16, column: 39, scope: !26)
!91 = !DILocation(line: 16, column: 45, scope: !26)
!92 = !DILocation(line: 16, column: 3, scope: !26)
!93 = !DILocation(line: 17, column: 3, scope: !26)
