; @source: tests/e2e/src/structs/array_of_structs.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/array_of_structs.c'
source_filename = "tests/e2e/src/structs/array_of_structs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.item = type { ptr, i32, double }

@.str = private unnamed_addr constant [6 x i8] c"%.2f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"%s\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [6 x i8] c"apple\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [5 x i8] c"pear\00", align 1, !dbg !14
@.str.4 = private unnamed_addr constant [4 x i8] c"fig\00", align 1, !dbg !19
@.str.5 = private unnamed_addr constant [5 x i8] c"kiwi\00", align 1, !dbg !21
@inv = internal global [4 x { ptr, i32, [4 x i8], double }] [{ ptr, i32, [4 x i8], double } { ptr @.str.2, i32 3, [4 x i8] zeroinitializer, double 5.000000e-01 }, { ptr, i32, [4 x i8], double } { ptr @.str.3, i32 10, [4 x i8] zeroinitializer, double 7.500000e-01 }, { ptr, i32, [4 x i8], double } { ptr @.str.4, i32 2, [4 x i8] zeroinitializer, double 2.250000e+00 }, { ptr, i32, [4 x i8], double } { ptr @.str.5, i32 7, [4 x i8] zeroinitializer, double 3.000000e-01 }], align 16, !dbg !23

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !44 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca %struct.item, align 8
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !48, !DIExpression(), !50)
  store i32 0, ptr %2, align 4, !dbg !50
  br label %5, !dbg !51

5:                                                ; preds = %16, %0
  %6 = load i32, ptr %2, align 4, !dbg !52
  %7 = icmp slt i32 %6, 4, !dbg !54
  br i1 %7, label %8, label %19, !dbg !55

8:                                                ; preds = %5
  %9 = load i32, ptr %2, align 4, !dbg !56
  %10 = load i32, ptr %2, align 4, !dbg !57
  %11 = sext i32 %10 to i64, !dbg !58
  %12 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %11, !dbg !58
  %13 = getelementptr inbounds nuw %struct.item, ptr %12, i32 0, i32 1, !dbg !59
  %14 = load i32, ptr %13, align 8, !dbg !60
  %15 = add nsw i32 %14, %9, !dbg !60
  store i32 %15, ptr %13, align 8, !dbg !60
  br label %16, !dbg !58

16:                                               ; preds = %8
  %17 = load i32, ptr %2, align 4, !dbg !61
  %18 = add nsw i32 %17, 1, !dbg !61
  store i32 %18, ptr %2, align 4, !dbg !61
  br label %5, !dbg !62, !llvm.loop !63

19:                                               ; preds = %5
  %20 = call double @total(ptr noundef @inv, i32 noundef 4), !dbg !66
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %20), !dbg !67
    #dbg_declare(ptr %3, !68, !DIExpression(), !69)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 16 @inv, i64 24, i1 false), !dbg !70
    #dbg_declare(ptr %4, !71, !DIExpression(), !73)
  store i32 1, ptr %4, align 4, !dbg !73
  br label %22, !dbg !74

22:                                               ; preds = %50, %19
  %23 = load i32, ptr %4, align 4, !dbg !75
  %24 = icmp slt i32 %23, 4, !dbg !77
  br i1 %24, label %25, label %53, !dbg !78

25:                                               ; preds = %22
  %26 = load i32, ptr %4, align 4, !dbg !79
  %27 = sext i32 %26 to i64, !dbg !81
  %28 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %27, !dbg !81
  %29 = getelementptr inbounds nuw %struct.item, ptr %28, i32 0, i32 1, !dbg !82
  %30 = load i32, ptr %29, align 8, !dbg !82
  %31 = sitofp i32 %30 to double, !dbg !81
  %32 = load i32, ptr %4, align 4, !dbg !83
  %33 = sext i32 %32 to i64, !dbg !84
  %34 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %33, !dbg !84
  %35 = getelementptr inbounds nuw %struct.item, ptr %34, i32 0, i32 2, !dbg !85
  %36 = load double, ptr %35, align 8, !dbg !85
  %37 = fmul double %31, %36, !dbg !86
  %38 = getelementptr inbounds nuw %struct.item, ptr %3, i32 0, i32 1, !dbg !87
  %39 = load i32, ptr %38, align 8, !dbg !87
  %40 = sitofp i32 %39 to double, !dbg !88
  %41 = getelementptr inbounds nuw %struct.item, ptr %3, i32 0, i32 2, !dbg !89
  %42 = load double, ptr %41, align 8, !dbg !89
  %43 = fmul double %40, %42, !dbg !90
  %44 = fcmp ogt double %37, %43, !dbg !91
  br i1 %44, label %45, label %49, !dbg !91

45:                                               ; preds = %25
  %46 = load i32, ptr %4, align 4, !dbg !92
  %47 = sext i32 %46 to i64, !dbg !93
  %48 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %47, !dbg !93
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 8 %48, i64 24, i1 false), !dbg !93
  br label %49, !dbg !94

49:                                               ; preds = %45, %25
  br label %50, !dbg !89

50:                                               ; preds = %49
  %51 = load i32, ptr %4, align 4, !dbg !95
  %52 = add nsw i32 %51, 1, !dbg !95
  store i32 %52, ptr %4, align 4, !dbg !95
  br label %22, !dbg !96, !llvm.loop !97

53:                                               ; preds = %22
  %54 = getelementptr inbounds nuw %struct.item, ptr %3, i32 0, i32 0, !dbg !99
  %55 = load ptr, ptr %54, align 8, !dbg !99
  %56 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, ptr noundef %55), !dbg !100
  ret i32 0, !dbg !101
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal double @total(ptr noundef %0, i32 noundef %1) #0 !dbg !102 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !107, !DIExpression(), !108)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !109, !DIExpression(), !110)
    #dbg_declare(ptr %5, !111, !DIExpression(), !112)
  store double 0.000000e+00, ptr %5, align 8, !dbg !112
    #dbg_declare(ptr %6, !113, !DIExpression(), !115)
  store i32 0, ptr %6, align 4, !dbg !115
  br label %7, !dbg !116

7:                                                ; preds = %27, %2
  %8 = load i32, ptr %6, align 4, !dbg !117
  %9 = load i32, ptr %4, align 4, !dbg !119
  %10 = icmp slt i32 %8, %9, !dbg !120
  br i1 %10, label %11, label %30, !dbg !121

11:                                               ; preds = %7
  %12 = load ptr, ptr %3, align 8, !dbg !122
  %13 = load i32, ptr %6, align 4, !dbg !123
  %14 = sext i32 %13 to i64, !dbg !122
  %15 = getelementptr inbounds %struct.item, ptr %12, i64 %14, !dbg !122
  %16 = getelementptr inbounds nuw %struct.item, ptr %15, i32 0, i32 1, !dbg !124
  %17 = load i32, ptr %16, align 8, !dbg !124
  %18 = sitofp i32 %17 to double, !dbg !122
  %19 = load ptr, ptr %3, align 8, !dbg !125
  %20 = load i32, ptr %6, align 4, !dbg !126
  %21 = sext i32 %20 to i64, !dbg !125
  %22 = getelementptr inbounds %struct.item, ptr %19, i64 %21, !dbg !125
  %23 = getelementptr inbounds nuw %struct.item, ptr %22, i32 0, i32 2, !dbg !127
  %24 = load double, ptr %23, align 8, !dbg !127
  %25 = load double, ptr %5, align 8, !dbg !128
  %26 = call double @llvm.fmuladd.f64(double %18, double %24, double %25), !dbg !128
  store double %26, ptr %5, align 8, !dbg !128
  br label %27, !dbg !129

27:                                               ; preds = %11
  %28 = load i32, ptr %6, align 4, !dbg !130
  %29 = add nsw i32 %28, 1, !dbg !130
  store i32 %29, ptr %6, align 4, !dbg !130
  br label %7, !dbg !131, !llvm.loop !132

30:                                               ; preds = %7
  %31 = load double, ptr %5, align 8, !dbg !134
  ret double %31, !dbg !135
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!25}
!llvm.module.flags = !{!37, !38, !39, !40, !41, !42}
!llvm.ident = !{!43}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/structs/array_of_structs.c", directory: ".", checksumkind: CSK_MD5, checksum: "7a9300502516891df3aad9d248a4ce52")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 4)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 3, type: !3, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 3, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 5)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 3, type: !9, isLocal: true, isDefinition: true)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !2, line: 3, type: !16, isLocal: true, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(name: "inv", scope: !25, file: !2, line: 3, type: !27, isLocal: true, isDefinition: true)
!25 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !26, splitDebugInlining: false, nameTableKind: None)
!26 = !{!0, !7, !12, !14, !19, !21, !23}
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, size: 768, elements: !10)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "item", file: !2, line: 2, size: 192, elements: !29)
!29 = !{!30, !33, !35}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "name", scope: !28, file: !2, line: 2, baseType: !31, size: 64)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!32 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "qty", scope: !28, file: !2, line: 2, baseType: !34, size: 32, offset: 64)
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "price", scope: !28, file: !2, line: 2, baseType: !36, size: 64, offset: 128)
!36 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!37 = !{i32 7, !"Dwarf Version", i32 5}
!38 = !{i32 2, !"Debug Info Version", i32 3}
!39 = !{i32 8, !"PIC Level", i32 2}
!40 = !{i32 7, !"PIE Level", i32 2}
!41 = !{i32 7, !"uwtable", i32 2}
!42 = !{i32 7, !"frame-pointer", i32 2}
!43 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!44 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !45, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !25, retainedNodes: !47)
!45 = !DISubroutineType(types: !46)
!46 = !{!34}
!47 = !{}
!48 = !DILocalVariable(name: "i", scope: !49, file: !2, line: 10, type: !34)
!49 = distinct !DILexicalBlock(scope: !44, file: !2, line: 10, column: 3)
!50 = !DILocation(line: 10, column: 12, scope: !49)
!51 = !DILocation(line: 10, column: 8, scope: !49)
!52 = !DILocation(line: 10, column: 19, scope: !53)
!53 = distinct !DILexicalBlock(scope: !49, file: !2, line: 10, column: 3)
!54 = !DILocation(line: 10, column: 21, scope: !53)
!55 = !DILocation(line: 10, column: 3, scope: !49)
!56 = !DILocation(line: 10, column: 45, scope: !53)
!57 = !DILocation(line: 10, column: 35, scope: !53)
!58 = !DILocation(line: 10, column: 31, scope: !53)
!59 = !DILocation(line: 10, column: 38, scope: !53)
!60 = !DILocation(line: 10, column: 42, scope: !53)
!61 = !DILocation(line: 10, column: 27, scope: !53)
!62 = !DILocation(line: 10, column: 3, scope: !53)
!63 = distinct !{!63, !55, !64, !65}
!64 = !DILocation(line: 10, column: 45, scope: !49)
!65 = !{!"llvm.loop.mustprogress"}
!66 = !DILocation(line: 11, column: 20, scope: !44)
!67 = !DILocation(line: 11, column: 3, scope: !44)
!68 = !DILocalVariable(name: "best", scope: !44, file: !2, line: 12, type: !28)
!69 = !DILocation(line: 12, column: 15, scope: !44)
!70 = !DILocation(line: 12, column: 22, scope: !44)
!71 = !DILocalVariable(name: "i", scope: !72, file: !2, line: 13, type: !34)
!72 = distinct !DILexicalBlock(scope: !44, file: !2, line: 13, column: 3)
!73 = !DILocation(line: 13, column: 12, scope: !72)
!74 = !DILocation(line: 13, column: 8, scope: !72)
!75 = !DILocation(line: 13, column: 19, scope: !76)
!76 = distinct !DILexicalBlock(scope: !72, file: !2, line: 13, column: 3)
!77 = !DILocation(line: 13, column: 21, scope: !76)
!78 = !DILocation(line: 13, column: 3, scope: !72)
!79 = !DILocation(line: 13, column: 39, scope: !80)
!80 = distinct !DILexicalBlock(scope: !76, file: !2, line: 13, column: 35)
!81 = !DILocation(line: 13, column: 35, scope: !80)
!82 = !DILocation(line: 13, column: 42, scope: !80)
!83 = !DILocation(line: 13, column: 52, scope: !80)
!84 = !DILocation(line: 13, column: 48, scope: !80)
!85 = !DILocation(line: 13, column: 55, scope: !80)
!86 = !DILocation(line: 13, column: 46, scope: !80)
!87 = !DILocation(line: 13, column: 68, scope: !80)
!88 = !DILocation(line: 13, column: 63, scope: !80)
!89 = !DILocation(line: 13, column: 79, scope: !80)
!90 = !DILocation(line: 13, column: 72, scope: !80)
!91 = !DILocation(line: 13, column: 61, scope: !80)
!92 = !DILocation(line: 13, column: 97, scope: !80)
!93 = !DILocation(line: 13, column: 93, scope: !80)
!94 = !DILocation(line: 13, column: 86, scope: !80)
!95 = !DILocation(line: 13, column: 27, scope: !76)
!96 = !DILocation(line: 13, column: 3, scope: !76)
!97 = distinct !{!97, !78, !98, !65}
!98 = !DILocation(line: 13, column: 98, scope: !72)
!99 = !DILocation(line: 14, column: 23, scope: !44)
!100 = !DILocation(line: 14, column: 3, scope: !44)
!101 = !DILocation(line: 15, column: 3, scope: !44)
!102 = distinct !DISubprogram(name: "total", scope: !2, file: !2, line: 4, type: !103, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !25, retainedNodes: !47)
!103 = !DISubroutineType(types: !104)
!104 = !{!36, !105, !34}
!105 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !106, size: 64)
!106 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !28)
!107 = !DILocalVariable(name: "it", arg: 1, scope: !102, file: !2, line: 4, type: !105)
!108 = !DILocation(line: 4, column: 40, scope: !102)
!109 = !DILocalVariable(name: "n", arg: 2, scope: !102, file: !2, line: 4, type: !34)
!110 = !DILocation(line: 4, column: 48, scope: !102)
!111 = !DILocalVariable(name: "t", scope: !102, file: !2, line: 5, type: !36)
!112 = !DILocation(line: 5, column: 10, scope: !102)
!113 = !DILocalVariable(name: "i", scope: !114, file: !2, line: 6, type: !34)
!114 = distinct !DILexicalBlock(scope: !102, file: !2, line: 6, column: 3)
!115 = !DILocation(line: 6, column: 12, scope: !114)
!116 = !DILocation(line: 6, column: 8, scope: !114)
!117 = !DILocation(line: 6, column: 19, scope: !118)
!118 = distinct !DILexicalBlock(scope: !114, file: !2, line: 6, column: 3)
!119 = !DILocation(line: 6, column: 23, scope: !118)
!120 = !DILocation(line: 6, column: 21, scope: !118)
!121 = !DILocation(line: 6, column: 3, scope: !114)
!122 = !DILocation(line: 6, column: 36, scope: !118)
!123 = !DILocation(line: 6, column: 39, scope: !118)
!124 = !DILocation(line: 6, column: 42, scope: !118)
!125 = !DILocation(line: 6, column: 48, scope: !118)
!126 = !DILocation(line: 6, column: 51, scope: !118)
!127 = !DILocation(line: 6, column: 54, scope: !118)
!128 = !DILocation(line: 6, column: 33, scope: !118)
!129 = !DILocation(line: 6, column: 31, scope: !118)
!130 = !DILocation(line: 6, column: 27, scope: !118)
!131 = !DILocation(line: 6, column: 3, scope: !118)
!132 = distinct !{!132, !121, !133, !65}
!133 = !DILocation(line: 6, column: 54, scope: !114)
!134 = !DILocation(line: 7, column: 10, scope: !102)
!135 = !DILocation(line: 7, column: 3, scope: !102)
