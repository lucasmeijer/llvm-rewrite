; @source: tests/e2e/src/calls/varargs.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/varargs.c'
source_filename = "tests/e2e/src/calls/varargs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"%.3f\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i64 (i32, ...) @sum(i32 noundef 10, i32 noundef 1, i32 noundef 2, i32 noundef 3, i32 noundef 4, i32 noundef 5, i32 noundef 6, i32 noundef 7, i32 noundef 8, i32 noundef 9, i32 noundef 10), !dbg !29
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %2), !dbg !30
  %4 = call double (i32, ...) @mixed(i32 noundef 8, i64 noundef 1, double noundef 5.000000e-01, i64 noundef 2, double noundef 2.500000e-01, i64 noundef 3, double noundef 1.250000e-01, i64 noundef 4, double noundef 1.000000e+10), !dbg !31
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %4), !dbg !32
  ret i32 0, !dbg !33
}

declare !dbg !34 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define internal i64 @sum(i32 noundef %0, ...) #0 !dbg !41 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !66
    #dbg_declare(ptr %2, !46, !DIExpression(), !67)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !68
    #dbg_declare(ptr %3, !47, !DIExpression(), !69)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !70
  call void @llvm.va_start.p0(ptr %6), !dbg !70
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !71
    #dbg_declare(ptr %4, !63, !DIExpression(), !72)
  store i64 0, ptr %4, align 8, !dbg !73, !tbaa !74
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !76
    #dbg_declare(ptr %5, !64, !DIExpression(), !77)
  store i32 0, ptr %5, align 4, !dbg !78, !tbaa !66
  br label %7, !dbg !76

7:                                                ; preds = %32, %1
  %8 = load i32, ptr %5, align 4, !dbg !79, !tbaa !66
  %9 = load i32, ptr %2, align 4, !dbg !81, !tbaa !66
  %10 = icmp slt i32 %8, %9, !dbg !82
  br i1 %10, label %12, label %11, !dbg !83

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !84
  br label %35

12:                                               ; preds = %7
  %13 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !85
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 0, !dbg !85
  %15 = load i32, ptr %14, align 16, !dbg !85
  %16 = icmp ule i32 %15, 40, !dbg !85
  br i1 %16, label %17, label %22, !dbg !85

17:                                               ; preds = %12
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 3, !dbg !85
  %19 = load ptr, ptr %18, align 16, !dbg !85
  %20 = getelementptr i8, ptr %19, i32 %15, !dbg !85
  %21 = add i32 %15, 8, !dbg !85
  store i32 %21, ptr %14, align 16, !dbg !85
  br label %26, !dbg !85

22:                                               ; preds = %12
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 2, !dbg !85
  %24 = load ptr, ptr %23, align 8, !dbg !85
  %25 = getelementptr i8, ptr %24, i32 8, !dbg !85
  store ptr %25, ptr %23, align 8, !dbg !85
  br label %26, !dbg !85

26:                                               ; preds = %22, %17
  %27 = phi ptr [ %20, %17 ], [ %24, %22 ], !dbg !85
  %28 = load i32, ptr %27, align 4, !dbg !85, !tbaa !66
  %29 = sext i32 %28 to i64, !dbg !85
  %30 = load i64, ptr %4, align 8, !dbg !86, !tbaa !74
  %31 = add nsw i64 %30, %29, !dbg !87
  store i64 %31, ptr %4, align 8, !dbg !88, !tbaa !74
  br label %32, !dbg !89

32:                                               ; preds = %26
  %33 = load i32, ptr %5, align 4, !dbg !90, !tbaa !66
  %34 = add nsw i32 %33, 1, !dbg !91
  store i32 %34, ptr %5, align 4, !dbg !92, !tbaa !66
  br label %7, !dbg !84, !llvm.loop !93

35:                                               ; preds = %11
  %36 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !97
  call void @llvm.va_end.p0(ptr %36), !dbg !97
  %37 = load i64, ptr %4, align 8, !dbg !98, !tbaa !74
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !99
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !99
  ret i64 %37, !dbg !100
}

; Function Attrs: nounwind uwtable
define internal double @mixed(i32 noundef %0, ...) #0 !dbg !101 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca double, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !66
    #dbg_declare(ptr %2, !106, !DIExpression(), !111)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !112
    #dbg_declare(ptr %3, !107, !DIExpression(), !113)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !114
  call void @llvm.va_start.p0(ptr %6), !dbg !114
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !115
    #dbg_declare(ptr %4, !108, !DIExpression(), !116)
  store double 0.000000e+00, ptr %4, align 8, !dbg !117, !tbaa !118
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !120
    #dbg_declare(ptr %5, !109, !DIExpression(), !121)
  store i32 0, ptr %5, align 4, !dbg !122, !tbaa !66
  br label %7, !dbg !120

7:                                                ; preds = %56, %1
  %8 = load i32, ptr %5, align 4, !dbg !123, !tbaa !66
  %9 = load i32, ptr %2, align 4, !dbg !125, !tbaa !66
  %10 = icmp slt i32 %8, %9, !dbg !126
  br i1 %10, label %12, label %11, !dbg !127

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !128
  br label %59

12:                                               ; preds = %7
  %13 = load i32, ptr %5, align 4, !dbg !129, !tbaa !66
  %14 = srem i32 %13, 2, !dbg !132
  %15 = icmp ne i32 %14, 0, !dbg !133
  br i1 %15, label %16, label %35, !dbg !134

16:                                               ; preds = %12
  %17 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !135
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 1, !dbg !135
  %19 = load i32, ptr %18, align 4, !dbg !135
  %20 = icmp ule i32 %19, 160, !dbg !135
  br i1 %20, label %21, label %26, !dbg !135

21:                                               ; preds = %16
  %22 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 3, !dbg !135
  %23 = load ptr, ptr %22, align 16, !dbg !135
  %24 = getelementptr i8, ptr %23, i32 %19, !dbg !135
  %25 = add i32 %19, 16, !dbg !135
  store i32 %25, ptr %18, align 4, !dbg !135
  br label %30, !dbg !135

26:                                               ; preds = %16
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 2, !dbg !135
  %28 = load ptr, ptr %27, align 8, !dbg !135
  %29 = getelementptr i8, ptr %28, i32 8, !dbg !135
  store ptr %29, ptr %27, align 8, !dbg !135
  br label %30, !dbg !135

30:                                               ; preds = %26, %21
  %31 = phi ptr [ %24, %21 ], [ %28, %26 ], !dbg !135
  %32 = load double, ptr %31, align 8, !dbg !135, !tbaa !118
  %33 = load double, ptr %4, align 8, !dbg !136, !tbaa !118
  %34 = fadd double %33, %32, !dbg !137
  store double %34, ptr %4, align 8, !dbg !138, !tbaa !118
  br label %55, !dbg !139

35:                                               ; preds = %12
  %36 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !140
  %37 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %36, i32 0, i32 0, !dbg !140
  %38 = load i32, ptr %37, align 16, !dbg !140
  %39 = icmp ule i32 %38, 40, !dbg !140
  br i1 %39, label %40, label %45, !dbg !140

40:                                               ; preds = %35
  %41 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %36, i32 0, i32 3, !dbg !140
  %42 = load ptr, ptr %41, align 16, !dbg !140
  %43 = getelementptr i8, ptr %42, i32 %38, !dbg !140
  %44 = add i32 %38, 8, !dbg !140
  store i32 %44, ptr %37, align 16, !dbg !140
  br label %49, !dbg !140

45:                                               ; preds = %35
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %36, i32 0, i32 2, !dbg !140
  %47 = load ptr, ptr %46, align 8, !dbg !140
  %48 = getelementptr i8, ptr %47, i32 8, !dbg !140
  store ptr %48, ptr %46, align 8, !dbg !140
  br label %49, !dbg !140

49:                                               ; preds = %45, %40
  %50 = phi ptr [ %43, %40 ], [ %47, %45 ], !dbg !140
  %51 = load i64, ptr %50, align 8, !dbg !140, !tbaa !74
  %52 = sitofp i64 %51 to double, !dbg !140
  %53 = load double, ptr %4, align 8, !dbg !141, !tbaa !118
  %54 = fadd double %53, %52, !dbg !142
  store double %54, ptr %4, align 8, !dbg !143, !tbaa !118
  br label %55

55:                                               ; preds = %49, %30
  br label %56, !dbg !144

56:                                               ; preds = %55
  %57 = load i32, ptr %5, align 4, !dbg !145, !tbaa !66
  %58 = add nsw i32 %57, 1, !dbg !146
  store i32 %58, ptr %5, align 4, !dbg !147, !tbaa !66
  br label %7, !dbg !128, !llvm.loop !148

59:                                               ; preds = %11
  %60 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !151
  call void @llvm.va_end.p0(ptr %60), !dbg !151
  %61 = load double, ptr %4, align 8, !dbg !152, !tbaa !118
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !153
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !153
  ret double %61, !dbg !154
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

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
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 22, type: !26, scopeLine: 22, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !DILocation(line: 23, column: 19, scope: !25)
!30 = !DILocation(line: 23, column: 3, scope: !25)
!31 = !DILocation(line: 24, column: 20, scope: !25)
!32 = !DILocation(line: 24, column: 3, scope: !25)
!33 = !DILocation(line: 25, column: 3, scope: !25, atomGroup: 1, atomRank: 1)
!34 = !DISubprogram(name: "printf", scope: !35, file: !35, line: 370, type: !36, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!35 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!36 = !DISubroutineType(types: !37)
!37 = !{!28, !38, null}
!38 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !39)
!39 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !40, size: 64)
!40 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!41 = distinct !DISubprogram(name: "sum", scope: !2, file: !2, line: 3, type: !42, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !45, keyInstructions: true)
!42 = !DISubroutineType(types: !43)
!43 = !{!44, !28, null}
!44 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!45 = !{!46, !47, !63, !64}
!46 = !DILocalVariable(name: "n", arg: 1, scope: !41, file: !2, line: 3, type: !28)
!47 = !DILocalVariable(name: "ap", scope: !41, file: !2, line: 4, type: !48)
!48 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !35, line: 57, baseType: !49)
!49 = !DIDerivedType(tag: DW_TAG_typedef, name: "__gnuc_va_list", file: !50, line: 12, baseType: !51)
!50 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg___gnuc_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "edb3f2eab991638e4dc94f6e55e3530f")
!51 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !52)
!52 = !DICompositeType(tag: DW_TAG_array_type, baseType: !53, size: 192, elements: !61)
!53 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !54)
!54 = !{!55, !57, !58, !60}
!55 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !53, file: !2, line: 4, baseType: !56, size: 32)
!56 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!57 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !53, file: !2, line: 4, baseType: !56, size: 32, offset: 32)
!58 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !53, file: !2, line: 4, baseType: !59, size: 64, offset: 64)
!59 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!60 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !53, file: !2, line: 4, baseType: !59, size: 64, offset: 128)
!61 = !{!62}
!62 = !DISubrange(count: 1)
!63 = !DILocalVariable(name: "s", scope: !41, file: !2, line: 6, type: !44)
!64 = !DILocalVariable(name: "i", scope: !65, file: !2, line: 7, type: !28)
!65 = distinct !DILexicalBlock(scope: !41, file: !2, line: 7, column: 3)
!66 = !{!22, !22, i64 0}
!67 = !DILocation(line: 3, column: 21, scope: !41)
!68 = !DILocation(line: 4, column: 3, scope: !41)
!69 = !DILocation(line: 4, column: 11, scope: !41)
!70 = !DILocation(line: 5, column: 3, scope: !41)
!71 = !DILocation(line: 6, column: 3, scope: !41)
!72 = !DILocation(line: 6, column: 8, scope: !41)
!73 = !DILocation(line: 6, column: 8, scope: !41, atomGroup: 1, atomRank: 1)
!74 = !{!75, !75, i64 0}
!75 = !{!"long", !23, i64 0}
!76 = !DILocation(line: 7, column: 8, scope: !65)
!77 = !DILocation(line: 7, column: 12, scope: !65)
!78 = !DILocation(line: 7, column: 12, scope: !65, atomGroup: 2, atomRank: 1)
!79 = !DILocation(line: 7, column: 19, scope: !80)
!80 = distinct !DILexicalBlock(scope: !65, file: !2, line: 7, column: 3)
!81 = !DILocation(line: 7, column: 23, scope: !80)
!82 = !DILocation(line: 7, column: 21, scope: !80, atomGroup: 3, atomRank: 1)
!83 = !DILocation(line: 7, column: 3, scope: !65, atomGroup: 4, atomRank: 1)
!84 = !DILocation(line: 7, column: 3, scope: !80)
!85 = !DILocation(line: 7, column: 36, scope: !80)
!86 = !DILocation(line: 7, column: 33, scope: !80)
!87 = !DILocation(line: 7, column: 33, scope: !80, atomGroup: 5, atomRank: 2)
!88 = !DILocation(line: 7, column: 33, scope: !80, atomGroup: 5, atomRank: 1)
!89 = !DILocation(line: 7, column: 31, scope: !80, atomGroup: 7, atomRank: 1)
!90 = !DILocation(line: 7, column: 27, scope: !80)
!91 = !DILocation(line: 7, column: 27, scope: !80, atomGroup: 6, atomRank: 2)
!92 = !DILocation(line: 7, column: 27, scope: !80, atomGroup: 6, atomRank: 1)
!93 = distinct !{!93, !94, !95, !96}
!94 = !DILocation(line: 7, column: 3, scope: !65)
!95 = !DILocation(line: 7, column: 36, scope: !65)
!96 = !{!"llvm.loop.mustprogress"}
!97 = !DILocation(line: 8, column: 3, scope: !41)
!98 = !DILocation(line: 9, column: 10, scope: !41, atomGroup: 9, atomRank: 2)
!99 = !DILocation(line: 10, column: 1, scope: !41)
!100 = !DILocation(line: 9, column: 3, scope: !41, atomGroup: 9, atomRank: 1)
!101 = distinct !DISubprogram(name: "mixed", scope: !2, file: !2, line: 11, type: !102, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !105, keyInstructions: true)
!102 = !DISubroutineType(types: !103)
!103 = !{!104, !28, null}
!104 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!105 = !{!106, !107, !108, !109}
!106 = !DILocalVariable(name: "n", arg: 1, scope: !101, file: !2, line: 11, type: !28)
!107 = !DILocalVariable(name: "ap", scope: !101, file: !2, line: 12, type: !48)
!108 = !DILocalVariable(name: "s", scope: !101, file: !2, line: 14, type: !104)
!109 = !DILocalVariable(name: "i", scope: !110, file: !2, line: 15, type: !28)
!110 = distinct !DILexicalBlock(scope: !101, file: !2, line: 15, column: 3)
!111 = !DILocation(line: 11, column: 25, scope: !101)
!112 = !DILocation(line: 12, column: 3, scope: !101)
!113 = !DILocation(line: 12, column: 11, scope: !101)
!114 = !DILocation(line: 13, column: 3, scope: !101)
!115 = !DILocation(line: 14, column: 3, scope: !101)
!116 = !DILocation(line: 14, column: 10, scope: !101)
!117 = !DILocation(line: 14, column: 10, scope: !101, atomGroup: 1, atomRank: 1)
!118 = !{!119, !119, i64 0}
!119 = !{!"double", !23, i64 0}
!120 = !DILocation(line: 15, column: 8, scope: !110)
!121 = !DILocation(line: 15, column: 12, scope: !110)
!122 = !DILocation(line: 15, column: 12, scope: !110, atomGroup: 2, atomRank: 1)
!123 = !DILocation(line: 15, column: 19, scope: !124)
!124 = distinct !DILexicalBlock(scope: !110, file: !2, line: 15, column: 3)
!125 = !DILocation(line: 15, column: 23, scope: !124)
!126 = !DILocation(line: 15, column: 21, scope: !124, atomGroup: 3, atomRank: 1)
!127 = !DILocation(line: 15, column: 3, scope: !110, atomGroup: 4, atomRank: 1)
!128 = !DILocation(line: 15, column: 3, scope: !124)
!129 = !DILocation(line: 16, column: 9, scope: !130)
!130 = distinct !DILexicalBlock(scope: !131, file: !2, line: 16, column: 9)
!131 = distinct !DILexicalBlock(scope: !124, file: !2, line: 15, column: 31)
!132 = !DILocation(line: 16, column: 11, scope: !130)
!133 = !DILocation(line: 16, column: 11, scope: !130, atomGroup: 5, atomRank: 2)
!134 = !DILocation(line: 16, column: 11, scope: !130, atomGroup: 5, atomRank: 1)
!135 = !DILocation(line: 16, column: 21, scope: !130)
!136 = !DILocation(line: 16, column: 18, scope: !130)
!137 = !DILocation(line: 16, column: 18, scope: !130, atomGroup: 6, atomRank: 2)
!138 = !DILocation(line: 16, column: 18, scope: !130, atomGroup: 6, atomRank: 1)
!139 = !DILocation(line: 16, column: 16, scope: !130)
!140 = !DILocation(line: 17, column: 15, scope: !130)
!141 = !DILocation(line: 17, column: 12, scope: !130)
!142 = !DILocation(line: 17, column: 12, scope: !130, atomGroup: 7, atomRank: 2)
!143 = !DILocation(line: 17, column: 12, scope: !130, atomGroup: 7, atomRank: 1)
!144 = !DILocation(line: 18, column: 3, scope: !131, atomGroup: 9, atomRank: 1)
!145 = !DILocation(line: 15, column: 27, scope: !124)
!146 = !DILocation(line: 15, column: 27, scope: !124, atomGroup: 8, atomRank: 2)
!147 = !DILocation(line: 15, column: 27, scope: !124, atomGroup: 8, atomRank: 1)
!148 = distinct !{!148, !149, !150, !96}
!149 = !DILocation(line: 15, column: 3, scope: !110)
!150 = !DILocation(line: 18, column: 3, scope: !110)
!151 = !DILocation(line: 19, column: 3, scope: !101)
!152 = !DILocation(line: 20, column: 10, scope: !101, atomGroup: 11, atomRank: 2)
!153 = !DILocation(line: 21, column: 1, scope: !101)
!154 = !DILocation(line: 20, column: 3, scope: !101, atomGroup: 11, atomRank: 1)
