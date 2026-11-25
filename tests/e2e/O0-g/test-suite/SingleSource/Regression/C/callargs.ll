; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/callargs.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/callargs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/callargs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [36 x i8] c"\0AprintArgsNoRet with 15 arguments:\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [29 x i8] c"\09Args 1-5  : %d %f %c %f %c\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [29 x i8] c"\09Args 6-10 : %d %f %c %f %c\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [29 x i8] c"\09Args 11-14: %d %f %c %f %c\0A\00", align 1, !dbg !14
@.str.4 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !16
@.str.5 = private unnamed_addr constant [2 x i8] c"e\00", align 1, !dbg !21
@.str.6 = private unnamed_addr constant [2 x i8] c"j\00", align 1, !dbg !23
@.str.7 = private unnamed_addr constant [2 x i8] c"o\00", align 1, !dbg !25

; Function Attrs: noinline nounwind uwtable
define dso_local void @printArgsNoRet(i32 noundef %0, float noundef %1, i8 noundef signext %2, double noundef %3, ptr noundef %4, i32 noundef %5, float noundef %6, i8 noundef signext %7, double noundef %8, ptr noundef %9, i32 noundef %10, float noundef %11, i8 noundef signext %12, double noundef %13, ptr noundef %14) #0 !dbg !36 {
  %16 = alloca i32, align 4
  %17 = alloca float, align 4
  %18 = alloca i8, align 1
  %19 = alloca double, align 8
  %20 = alloca ptr, align 8
  %21 = alloca i32, align 4
  %22 = alloca float, align 4
  %23 = alloca i8, align 1
  %24 = alloca double, align 8
  %25 = alloca ptr, align 8
  %26 = alloca i32, align 4
  %27 = alloca float, align 4
  %28 = alloca i8, align 1
  %29 = alloca double, align 8
  %30 = alloca ptr, align 8
  store i32 %0, ptr %16, align 4
    #dbg_declare(ptr %16, !44, !DIExpression(), !45)
  store float %1, ptr %17, align 4
    #dbg_declare(ptr %17, !46, !DIExpression(), !47)
  store i8 %2, ptr %18, align 1
    #dbg_declare(ptr %18, !48, !DIExpression(), !49)
  store double %3, ptr %19, align 8
    #dbg_declare(ptr %19, !50, !DIExpression(), !51)
  store ptr %4, ptr %20, align 8
    #dbg_declare(ptr %20, !52, !DIExpression(), !53)
  store i32 %5, ptr %21, align 4
    #dbg_declare(ptr %21, !54, !DIExpression(), !55)
  store float %6, ptr %22, align 4
    #dbg_declare(ptr %22, !56, !DIExpression(), !57)
  store i8 %7, ptr %23, align 1
    #dbg_declare(ptr %23, !58, !DIExpression(), !59)
  store double %8, ptr %24, align 8
    #dbg_declare(ptr %24, !60, !DIExpression(), !61)
  store ptr %9, ptr %25, align 8
    #dbg_declare(ptr %25, !62, !DIExpression(), !63)
  store i32 %10, ptr %26, align 4
    #dbg_declare(ptr %26, !64, !DIExpression(), !65)
  store float %11, ptr %27, align 4
    #dbg_declare(ptr %27, !66, !DIExpression(), !67)
  store i8 %12, ptr %28, align 1
    #dbg_declare(ptr %28, !68, !DIExpression(), !69)
  store double %13, ptr %29, align 8
    #dbg_declare(ptr %29, !70, !DIExpression(), !71)
  store ptr %14, ptr %30, align 8
    #dbg_declare(ptr %30, !72, !DIExpression(), !73)
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !74
  %32 = load i32, ptr %16, align 4, !dbg !75
  %33 = load float, ptr %17, align 4, !dbg !76
  %34 = fpext float %33 to double, !dbg !76
  %35 = load i8, ptr %18, align 1, !dbg !77
  %36 = sext i8 %35 to i32, !dbg !77
  %37 = load double, ptr %19, align 8, !dbg !78
  %38 = load ptr, ptr %20, align 8, !dbg !79
  %39 = load i8, ptr %38, align 1, !dbg !80
  %40 = sext i8 %39 to i32, !dbg !80
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32, double noundef %34, i32 noundef %36, double noundef %37, i32 noundef %40), !dbg !81
  %42 = load i32, ptr %21, align 4, !dbg !82
  %43 = load float, ptr %22, align 4, !dbg !83
  %44 = fpext float %43 to double, !dbg !83
  %45 = load i8, ptr %23, align 1, !dbg !84
  %46 = sext i8 %45 to i32, !dbg !84
  %47 = load double, ptr %24, align 8, !dbg !85
  %48 = load ptr, ptr %25, align 8, !dbg !86
  %49 = load i8, ptr %48, align 1, !dbg !87
  %50 = sext i8 %49 to i32, !dbg !87
  %51 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %42, double noundef %44, i32 noundef %46, double noundef %47, i32 noundef %50), !dbg !88
  %52 = load i32, ptr %26, align 4, !dbg !89
  %53 = load float, ptr %27, align 4, !dbg !90
  %54 = fpext float %53 to double, !dbg !90
  %55 = load i8, ptr %28, align 1, !dbg !91
  %56 = sext i8 %55 to i32, !dbg !91
  %57 = load double, ptr %29, align 8, !dbg !92
  %58 = load ptr, ptr %30, align 8, !dbg !93
  %59 = load i8, ptr %58, align 1, !dbg !94
  %60 = sext i8 %59 to i32, !dbg !94
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %52, double noundef %54, i32 noundef %56, double noundef %57, i32 noundef %60), !dbg !95
  %62 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !96
  ret void, !dbg !97
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !98 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !102, !DIExpression(), !103)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !104, !DIExpression(), !105)
  call void @printArgsNoRet(i32 noundef 1, float noundef 2.100000e+00, i8 noundef signext 99, double noundef 4.100000e+00, ptr noundef @.str.5, i32 noundef 6, float noundef 7.100000e+00, i8 noundef signext 104, double noundef 9.100000e+00, ptr noundef @.str.6, i32 noundef 11, float noundef 1.210000e+01, i8 noundef signext 109, double noundef 1.410000e+01, ptr noundef @.str.7), !dbg !106
  ret i32 0, !dbg !107
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!27}
!llvm.module.flags = !{!29, !30, !31, !32, !33, !34}
!llvm.ident = !{!35}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 96, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/callargs.c", directory: ".", checksumkind: CSK_MD5, checksum: "5f768b696e7a2aba7b2657c06d1a3a20")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 288, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 36)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 97, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 29)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 98, type: !9, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 99, type: !9, isLocal: true, isDefinition: true)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !2, line: 100, type: !18, isLocal: true, isDefinition: true)
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 2)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !2, line: 113, type: !18, isLocal: true, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !2, line: 114, type: !18, isLocal: true, isDefinition: true)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(scope: null, file: !2, line: 115, type: !18, isLocal: true, isDefinition: true)
!27 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !28, splitDebugInlining: false, nameTableKind: None)
!28 = !{!0, !7, !12, !14, !16, !21, !23, !25}
!29 = !{i32 7, !"Dwarf Version", i32 5}
!30 = !{i32 2, !"Debug Info Version", i32 3}
!31 = !{i32 8, !"PIC Level", i32 2}
!32 = !{i32 7, !"PIE Level", i32 2}
!33 = !{i32 7, !"uwtable", i32 2}
!34 = !{i32 7, !"frame-pointer", i32 2}
!35 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!36 = distinct !DISubprogram(name: "printArgsNoRet", scope: !2, file: !2, line: 92, type: !37, scopeLine: 95, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !43)
!37 = !DISubroutineType(types: !38)
!38 = !{null, !39, !40, !4, !41, !42, !39, !40, !4, !41, !42, !39, !40, !4, !41, !42}
!39 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!40 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!41 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!42 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!43 = !{}
!44 = !DILocalVariable(name: "a1", arg: 1, scope: !36, file: !2, line: 92, type: !39)
!45 = !DILocation(line: 92, column: 20, scope: !36)
!46 = !DILocalVariable(name: "a2", arg: 2, scope: !36, file: !2, line: 92, type: !40)
!47 = !DILocation(line: 92, column: 31, scope: !36)
!48 = !DILocalVariable(name: "a3", arg: 3, scope: !36, file: !2, line: 92, type: !4)
!49 = !DILocation(line: 92, column: 41, scope: !36)
!50 = !DILocalVariable(name: "a4", arg: 4, scope: !36, file: !2, line: 92, type: !41)
!51 = !DILocation(line: 92, column: 53, scope: !36)
!52 = !DILocalVariable(name: "a5", arg: 5, scope: !36, file: !2, line: 92, type: !42)
!53 = !DILocation(line: 92, column: 64, scope: !36)
!54 = !DILocalVariable(name: "a6", arg: 6, scope: !36, file: !2, line: 93, type: !39)
!55 = !DILocation(line: 93, column: 20, scope: !36)
!56 = !DILocalVariable(name: "a7", arg: 7, scope: !36, file: !2, line: 93, type: !40)
!57 = !DILocation(line: 93, column: 31, scope: !36)
!58 = !DILocalVariable(name: "a8", arg: 8, scope: !36, file: !2, line: 93, type: !4)
!59 = !DILocation(line: 93, column: 41, scope: !36)
!60 = !DILocalVariable(name: "a9", arg: 9, scope: !36, file: !2, line: 93, type: !41)
!61 = !DILocation(line: 93, column: 53, scope: !36)
!62 = !DILocalVariable(name: "a10", arg: 10, scope: !36, file: !2, line: 93, type: !42)
!63 = !DILocation(line: 93, column: 64, scope: !36)
!64 = !DILocalVariable(name: "a11", arg: 11, scope: !36, file: !2, line: 94, type: !39)
!65 = !DILocation(line: 94, column: 20, scope: !36)
!66 = !DILocalVariable(name: "a12", arg: 12, scope: !36, file: !2, line: 94, type: !40)
!67 = !DILocation(line: 94, column: 31, scope: !36)
!68 = !DILocalVariable(name: "a13", arg: 13, scope: !36, file: !2, line: 94, type: !4)
!69 = !DILocation(line: 94, column: 41, scope: !36)
!70 = !DILocalVariable(name: "a14", arg: 14, scope: !36, file: !2, line: 94, type: !41)
!71 = !DILocation(line: 94, column: 53, scope: !36)
!72 = !DILocalVariable(name: "a15", arg: 15, scope: !36, file: !2, line: 94, type: !42)
!73 = !DILocation(line: 94, column: 64, scope: !36)
!74 = !DILocation(line: 96, column: 3, scope: !36)
!75 = !DILocation(line: 97, column: 44, scope: !36)
!76 = !DILocation(line: 97, column: 49, scope: !36)
!77 = !DILocation(line: 97, column: 54, scope: !36)
!78 = !DILocation(line: 97, column: 59, scope: !36)
!79 = !DILocation(line: 97, column: 65, scope: !36)
!80 = !DILocation(line: 97, column: 64, scope: !36)
!81 = !DILocation(line: 97, column: 3, scope: !36)
!82 = !DILocation(line: 98, column: 44, scope: !36)
!83 = !DILocation(line: 98, column: 49, scope: !36)
!84 = !DILocation(line: 98, column: 54, scope: !36)
!85 = !DILocation(line: 98, column: 59, scope: !36)
!86 = !DILocation(line: 98, column: 65, scope: !36)
!87 = !DILocation(line: 98, column: 64, scope: !36)
!88 = !DILocation(line: 98, column: 3, scope: !36)
!89 = !DILocation(line: 99, column: 44, scope: !36)
!90 = !DILocation(line: 99, column: 49, scope: !36)
!91 = !DILocation(line: 99, column: 54, scope: !36)
!92 = !DILocation(line: 99, column: 59, scope: !36)
!93 = !DILocation(line: 99, column: 65, scope: !36)
!94 = !DILocation(line: 99, column: 64, scope: !36)
!95 = !DILocation(line: 99, column: 3, scope: !36)
!96 = !DILocation(line: 100, column: 3, scope: !36)
!97 = !DILocation(line: 101, column: 3, scope: !36)
!98 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 106, type: !99, scopeLine: 107, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !27, retainedNodes: !43)
!99 = !DISubroutineType(types: !100)
!100 = !{!39, !39, !101}
!101 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !42, size: 64)
!102 = !DILocalVariable(name: "argc", arg: 1, scope: !98, file: !2, line: 106, type: !39)
!103 = !DILocation(line: 106, column: 10, scope: !98)
!104 = !DILocalVariable(name: "argv", arg: 2, scope: !98, file: !2, line: 106, type: !101)
!105 = !DILocation(line: 106, column: 23, scope: !98)
!106 = !DILocation(line: 113, column: 3, scope: !98)
!107 = !DILocation(line: 155, column: 3, scope: !98)
