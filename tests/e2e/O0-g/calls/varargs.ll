; @source: tests/e2e/src/calls/varargs.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/varargs.c'
source_filename = "tests/e2e/src/calls/varargs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"%.3f\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i64 (i32, ...) @sum(i32 noundef 10, i32 noundef 1, i32 noundef 2, i32 noundef 3, i32 noundef 4, i32 noundef 5, i32 noundef 6, i32 noundef 7, i32 noundef 8, i32 noundef 9, i32 noundef 10), !dbg !25
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %2), !dbg !26
  %4 = call double (i32, ...) @mixed(i32 noundef 8, i64 noundef 1, double noundef 5.000000e-01, i64 noundef 2, double noundef 2.500000e-01, i64 noundef 3, double noundef 1.250000e-01, i64 noundef 4, double noundef 1.000000e+10), !dbg !27
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %4), !dbg !28
  ret i32 0, !dbg !29
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i64 @sum(i32 noundef %0, ...) #0 !dbg !30 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !35, !DIExpression(), !36)
    #dbg_declare(ptr %3, !37, !DIExpression(), !54)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !55
  call void @llvm.va_start.p0(ptr %6), !dbg !55
    #dbg_declare(ptr %4, !56, !DIExpression(), !57)
  store i64 0, ptr %4, align 8, !dbg !57
    #dbg_declare(ptr %5, !58, !DIExpression(), !60)
  store i32 0, ptr %5, align 4, !dbg !60
  br label %7, !dbg !61

7:                                                ; preds = %31, %1
  %8 = load i32, ptr %5, align 4, !dbg !62
  %9 = load i32, ptr %2, align 4, !dbg !64
  %10 = icmp slt i32 %8, %9, !dbg !65
  br i1 %10, label %11, label %34, !dbg !66

11:                                               ; preds = %7
  %12 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !67
  %13 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 0, !dbg !67
  %14 = load i32, ptr %13, align 16, !dbg !67
  %15 = icmp ule i32 %14, 40, !dbg !67
  br i1 %15, label %16, label %21, !dbg !67

16:                                               ; preds = %11
  %17 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 3, !dbg !67
  %18 = load ptr, ptr %17, align 16, !dbg !67
  %19 = getelementptr i8, ptr %18, i32 %14, !dbg !67
  %20 = add i32 %14, 8, !dbg !67
  store i32 %20, ptr %13, align 16, !dbg !67
  br label %25, !dbg !67

21:                                               ; preds = %11
  %22 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 2, !dbg !67
  %23 = load ptr, ptr %22, align 8, !dbg !67
  %24 = getelementptr i8, ptr %23, i32 8, !dbg !67
  store ptr %24, ptr %22, align 8, !dbg !67
  br label %25, !dbg !67

25:                                               ; preds = %21, %16
  %26 = phi ptr [ %19, %16 ], [ %23, %21 ], !dbg !67
  %27 = load i32, ptr %26, align 4, !dbg !67
  %28 = sext i32 %27 to i64, !dbg !67
  %29 = load i64, ptr %4, align 8, !dbg !68
  %30 = add nsw i64 %29, %28, !dbg !68
  store i64 %30, ptr %4, align 8, !dbg !68
  br label %31, !dbg !69

31:                                               ; preds = %25
  %32 = load i32, ptr %5, align 4, !dbg !70
  %33 = add nsw i32 %32, 1, !dbg !70
  store i32 %33, ptr %5, align 4, !dbg !70
  br label %7, !dbg !71, !llvm.loop !72

34:                                               ; preds = %7
  %35 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !75
  call void @llvm.va_end.p0(ptr %35), !dbg !75
  %36 = load i64, ptr %4, align 8, !dbg !76
  ret i64 %36, !dbg !77
}

; Function Attrs: noinline nounwind uwtable
define internal double @mixed(i32 noundef %0, ...) #0 !dbg !78 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca double, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !82, !DIExpression(), !83)
    #dbg_declare(ptr %3, !84, !DIExpression(), !85)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !86
  call void @llvm.va_start.p0(ptr %6), !dbg !86
    #dbg_declare(ptr %4, !87, !DIExpression(), !88)
  store double 0.000000e+00, ptr %4, align 8, !dbg !88
    #dbg_declare(ptr %5, !89, !DIExpression(), !91)
  store i32 0, ptr %5, align 4, !dbg !91
  br label %7, !dbg !92

7:                                                ; preds = %55, %1
  %8 = load i32, ptr %5, align 4, !dbg !93
  %9 = load i32, ptr %2, align 4, !dbg !95
  %10 = icmp slt i32 %8, %9, !dbg !96
  br i1 %10, label %11, label %58, !dbg !97

11:                                               ; preds = %7
  %12 = load i32, ptr %5, align 4, !dbg !98
  %13 = srem i32 %12, 2, !dbg !101
  %14 = icmp ne i32 %13, 0, !dbg !101
  br i1 %14, label %15, label %34, !dbg !101

15:                                               ; preds = %11
  %16 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !102
  %17 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %16, i32 0, i32 1, !dbg !102
  %18 = load i32, ptr %17, align 4, !dbg !102
  %19 = icmp ule i32 %18, 160, !dbg !102
  br i1 %19, label %20, label %25, !dbg !102

20:                                               ; preds = %15
  %21 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %16, i32 0, i32 3, !dbg !102
  %22 = load ptr, ptr %21, align 16, !dbg !102
  %23 = getelementptr i8, ptr %22, i32 %18, !dbg !102
  %24 = add i32 %18, 16, !dbg !102
  store i32 %24, ptr %17, align 4, !dbg !102
  br label %29, !dbg !102

25:                                               ; preds = %15
  %26 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %16, i32 0, i32 2, !dbg !102
  %27 = load ptr, ptr %26, align 8, !dbg !102
  %28 = getelementptr i8, ptr %27, i32 8, !dbg !102
  store ptr %28, ptr %26, align 8, !dbg !102
  br label %29, !dbg !102

29:                                               ; preds = %25, %20
  %30 = phi ptr [ %23, %20 ], [ %27, %25 ], !dbg !102
  %31 = load double, ptr %30, align 8, !dbg !102
  %32 = load double, ptr %4, align 8, !dbg !103
  %33 = fadd double %32, %31, !dbg !103
  store double %33, ptr %4, align 8, !dbg !103
  br label %54, !dbg !104

34:                                               ; preds = %11
  %35 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !105
  %36 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %35, i32 0, i32 0, !dbg !105
  %37 = load i32, ptr %36, align 16, !dbg !105
  %38 = icmp ule i32 %37, 40, !dbg !105
  br i1 %38, label %39, label %44, !dbg !105

39:                                               ; preds = %34
  %40 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %35, i32 0, i32 3, !dbg !105
  %41 = load ptr, ptr %40, align 16, !dbg !105
  %42 = getelementptr i8, ptr %41, i32 %37, !dbg !105
  %43 = add i32 %37, 8, !dbg !105
  store i32 %43, ptr %36, align 16, !dbg !105
  br label %48, !dbg !105

44:                                               ; preds = %34
  %45 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %35, i32 0, i32 2, !dbg !105
  %46 = load ptr, ptr %45, align 8, !dbg !105
  %47 = getelementptr i8, ptr %46, i32 8, !dbg !105
  store ptr %47, ptr %45, align 8, !dbg !105
  br label %48, !dbg !105

48:                                               ; preds = %44, %39
  %49 = phi ptr [ %42, %39 ], [ %46, %44 ], !dbg !105
  %50 = load i64, ptr %49, align 8, !dbg !105
  %51 = sitofp i64 %50 to double, !dbg !105
  %52 = load double, ptr %4, align 8, !dbg !106
  %53 = fadd double %52, %51, !dbg !106
  store double %53, ptr %4, align 8, !dbg !106
  br label %54

54:                                               ; preds = %48, %29
  br label %55, !dbg !107

55:                                               ; preds = %54
  %56 = load i32, ptr %5, align 4, !dbg !108
  %57 = add nsw i32 %56, 1, !dbg !108
  store i32 %57, ptr %5, align 4, !dbg !108
  br label %7, !dbg !109, !llvm.loop !110

58:                                               ; preds = %7
  %59 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !112
  call void @llvm.va_end.p0(ptr %59), !dbg !112
  %60 = load double, ptr %4, align 8, !dbg !113
  ret double %60, !dbg !114
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 23, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/varargs.c", directory: ".", checksumkind: CSK_MD5, checksum: "880e478241c7c08ebabaf2488afdd9f3")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 6)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 22, type: !22, scopeLine: 22, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12)
!22 = !DISubroutineType(types: !23)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DILocation(line: 23, column: 19, scope: !21)
!26 = !DILocation(line: 23, column: 3, scope: !21)
!27 = !DILocation(line: 24, column: 20, scope: !21)
!28 = !DILocation(line: 24, column: 3, scope: !21)
!29 = !DILocation(line: 25, column: 3, scope: !21)
!30 = distinct !DISubprogram(name: "sum", scope: !2, file: !2, line: 3, type: !31, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !34)
!31 = !DISubroutineType(types: !32)
!32 = !{!33, !24, null}
!33 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!34 = !{}
!35 = !DILocalVariable(name: "n", arg: 1, scope: !30, file: !2, line: 3, type: !24)
!36 = !DILocation(line: 3, column: 21, scope: !30)
!37 = !DILocalVariable(name: "ap", scope: !30, file: !2, line: 4, type: !38)
!38 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !39, line: 57, baseType: !40)
!39 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!40 = !DIDerivedType(tag: DW_TAG_typedef, name: "__gnuc_va_list", file: !41, line: 12, baseType: !42)
!41 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg___gnuc_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "edb3f2eab991638e4dc94f6e55e3530f")
!42 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !43)
!43 = !DICompositeType(tag: DW_TAG_array_type, baseType: !44, size: 192, elements: !52)
!44 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !45)
!45 = !{!46, !48, !49, !51}
!46 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !44, file: !2, line: 4, baseType: !47, size: 32)
!47 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !44, file: !2, line: 4, baseType: !47, size: 32, offset: 32)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !44, file: !2, line: 4, baseType: !50, size: 64, offset: 64)
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!51 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !44, file: !2, line: 4, baseType: !50, size: 64, offset: 128)
!52 = !{!53}
!53 = !DISubrange(count: 1)
!54 = !DILocation(line: 4, column: 11, scope: !30)
!55 = !DILocation(line: 5, column: 3, scope: !30)
!56 = !DILocalVariable(name: "s", scope: !30, file: !2, line: 6, type: !33)
!57 = !DILocation(line: 6, column: 8, scope: !30)
!58 = !DILocalVariable(name: "i", scope: !59, file: !2, line: 7, type: !24)
!59 = distinct !DILexicalBlock(scope: !30, file: !2, line: 7, column: 3)
!60 = !DILocation(line: 7, column: 12, scope: !59)
!61 = !DILocation(line: 7, column: 8, scope: !59)
!62 = !DILocation(line: 7, column: 19, scope: !63)
!63 = distinct !DILexicalBlock(scope: !59, file: !2, line: 7, column: 3)
!64 = !DILocation(line: 7, column: 23, scope: !63)
!65 = !DILocation(line: 7, column: 21, scope: !63)
!66 = !DILocation(line: 7, column: 3, scope: !59)
!67 = !DILocation(line: 7, column: 36, scope: !63)
!68 = !DILocation(line: 7, column: 33, scope: !63)
!69 = !DILocation(line: 7, column: 31, scope: !63)
!70 = !DILocation(line: 7, column: 27, scope: !63)
!71 = !DILocation(line: 7, column: 3, scope: !63)
!72 = distinct !{!72, !66, !73, !74}
!73 = !DILocation(line: 7, column: 36, scope: !59)
!74 = !{!"llvm.loop.mustprogress"}
!75 = !DILocation(line: 8, column: 3, scope: !30)
!76 = !DILocation(line: 9, column: 10, scope: !30)
!77 = !DILocation(line: 9, column: 3, scope: !30)
!78 = distinct !DISubprogram(name: "mixed", scope: !2, file: !2, line: 11, type: !79, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !34)
!79 = !DISubroutineType(types: !80)
!80 = !{!81, !24, null}
!81 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!82 = !DILocalVariable(name: "n", arg: 1, scope: !78, file: !2, line: 11, type: !24)
!83 = !DILocation(line: 11, column: 25, scope: !78)
!84 = !DILocalVariable(name: "ap", scope: !78, file: !2, line: 12, type: !38)
!85 = !DILocation(line: 12, column: 11, scope: !78)
!86 = !DILocation(line: 13, column: 3, scope: !78)
!87 = !DILocalVariable(name: "s", scope: !78, file: !2, line: 14, type: !81)
!88 = !DILocation(line: 14, column: 10, scope: !78)
!89 = !DILocalVariable(name: "i", scope: !90, file: !2, line: 15, type: !24)
!90 = distinct !DILexicalBlock(scope: !78, file: !2, line: 15, column: 3)
!91 = !DILocation(line: 15, column: 12, scope: !90)
!92 = !DILocation(line: 15, column: 8, scope: !90)
!93 = !DILocation(line: 15, column: 19, scope: !94)
!94 = distinct !DILexicalBlock(scope: !90, file: !2, line: 15, column: 3)
!95 = !DILocation(line: 15, column: 23, scope: !94)
!96 = !DILocation(line: 15, column: 21, scope: !94)
!97 = !DILocation(line: 15, column: 3, scope: !90)
!98 = !DILocation(line: 16, column: 9, scope: !99)
!99 = distinct !DILexicalBlock(scope: !100, file: !2, line: 16, column: 9)
!100 = distinct !DILexicalBlock(scope: !94, file: !2, line: 15, column: 31)
!101 = !DILocation(line: 16, column: 11, scope: !99)
!102 = !DILocation(line: 16, column: 21, scope: !99)
!103 = !DILocation(line: 16, column: 18, scope: !99)
!104 = !DILocation(line: 16, column: 16, scope: !99)
!105 = !DILocation(line: 17, column: 15, scope: !99)
!106 = !DILocation(line: 17, column: 12, scope: !99)
!107 = !DILocation(line: 18, column: 3, scope: !100)
!108 = !DILocation(line: 15, column: 27, scope: !94)
!109 = !DILocation(line: 15, column: 3, scope: !94)
!110 = distinct !{!110, !97, !111, !74}
!111 = !DILocation(line: 18, column: 3, scope: !90)
!112 = !DILocation(line: 19, column: 3, scope: !78)
!113 = !DILocation(line: 20, column: 10, scope: !78)
!114 = !DILocation(line: 20, column: 3, scope: !78)
