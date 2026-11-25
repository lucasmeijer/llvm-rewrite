; @source: tests/e2e/src/structs/array_of_structs.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !48 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca %struct.item, align 8
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !57
    #dbg_declare(ptr %2, !52, !DIExpression(), !58)
  store i32 0, ptr %2, align 4, !dbg !59, !tbaa !60
  br label %5, !dbg !57

5:                                                ; preds = %17, %0
  %6 = load i32, ptr %2, align 4, !dbg !61, !tbaa !60
  %7 = icmp slt i32 %6, 4, !dbg !63
  br i1 %7, label %9, label %8, !dbg !64

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !65
  br label %20

9:                                                ; preds = %5
  %10 = load i32, ptr %2, align 4, !dbg !66, !tbaa !60
  %11 = load i32, ptr %2, align 4, !dbg !67, !tbaa !60
  %12 = sext i32 %11 to i64, !dbg !68
  %13 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %12, !dbg !68
  %14 = getelementptr inbounds nuw %struct.item, ptr %13, i32 0, i32 1, !dbg !69
  %15 = load i32, ptr %14, align 8, !dbg !70, !tbaa !71
  %16 = add nsw i32 %15, %10, !dbg !76
  store i32 %16, ptr %14, align 8, !dbg !77, !tbaa !71
  br label %17, !dbg !78

17:                                               ; preds = %9
  %18 = load i32, ptr %2, align 4, !dbg !79, !tbaa !60
  %19 = add nsw i32 %18, 1, !dbg !80
  store i32 %19, ptr %2, align 4, !dbg !81, !tbaa !60
  br label %5, !dbg !65, !llvm.loop !82

20:                                               ; preds = %8
  %21 = call double @total(ptr noundef @inv, i32 noundef 4), !dbg !86
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %21), !dbg !87
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !88
    #dbg_declare(ptr %3, !54, !DIExpression(), !89)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 16 @inv, i64 24, i1 false), !dbg !90, !tbaa.struct !91
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !94
    #dbg_declare(ptr %4, !55, !DIExpression(), !95)
  store i32 1, ptr %4, align 4, !dbg !96, !tbaa !60
  br label %23, !dbg !94

23:                                               ; preds = %52, %20
  %24 = load i32, ptr %4, align 4, !dbg !97, !tbaa !60
  %25 = icmp slt i32 %24, 4, !dbg !99
  br i1 %25, label %27, label %26, !dbg !100

26:                                               ; preds = %23
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !101
  br label %55

27:                                               ; preds = %23
  %28 = load i32, ptr %4, align 4, !dbg !102, !tbaa !60
  %29 = sext i32 %28 to i64, !dbg !104
  %30 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %29, !dbg !104
  %31 = getelementptr inbounds nuw %struct.item, ptr %30, i32 0, i32 1, !dbg !105
  %32 = load i32, ptr %31, align 8, !dbg !105, !tbaa !71
  %33 = sitofp i32 %32 to double, !dbg !104
  %34 = load i32, ptr %4, align 4, !dbg !106, !tbaa !60
  %35 = sext i32 %34 to i64, !dbg !107
  %36 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %35, !dbg !107
  %37 = getelementptr inbounds nuw %struct.item, ptr %36, i32 0, i32 2, !dbg !108
  %38 = load double, ptr %37, align 8, !dbg !108, !tbaa !109
  %39 = fmul double %33, %38, !dbg !110
  %40 = getelementptr inbounds nuw %struct.item, ptr %3, i32 0, i32 1, !dbg !111
  %41 = load i32, ptr %40, align 8, !dbg !111, !tbaa !71
  %42 = sitofp i32 %41 to double, !dbg !112
  %43 = getelementptr inbounds nuw %struct.item, ptr %3, i32 0, i32 2, !dbg !113
  %44 = load double, ptr %43, align 8, !dbg !113, !tbaa !109
  %45 = fmul double %42, %44, !dbg !114
  %46 = fcmp ogt double %39, %45, !dbg !115
  br i1 %46, label %47, label %51, !dbg !116

47:                                               ; preds = %27
  %48 = load i32, ptr %4, align 4, !dbg !117, !tbaa !60
  %49 = sext i32 %48 to i64, !dbg !118
  %50 = getelementptr inbounds [4 x %struct.item], ptr @inv, i64 0, i64 %49, !dbg !118
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 8 %50, i64 24, i1 false), !dbg !119, !tbaa.struct !91
  br label %51, !dbg !120

51:                                               ; preds = %47, %27
  br label %52, !dbg !121

52:                                               ; preds = %51
  %53 = load i32, ptr %4, align 4, !dbg !122, !tbaa !60
  %54 = add nsw i32 %53, 1, !dbg !123
  store i32 %54, ptr %4, align 4, !dbg !124, !tbaa !60
  br label %23, !dbg !101, !llvm.loop !125

55:                                               ; preds = %26
  %56 = getelementptr inbounds nuw %struct.item, ptr %3, i32 0, i32 0, !dbg !128
  %57 = load ptr, ptr %56, align 8, !dbg !128, !tbaa !129
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, ptr noundef %57), !dbg !130
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !131
  ret i32 0, !dbg !132
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !133 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal double @total(ptr noundef %0, i32 noundef %1) #0 !dbg !138 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !149
    #dbg_declare(ptr %3, !144, !DIExpression(), !151)
  store i32 %1, ptr %4, align 4, !tbaa !60
    #dbg_declare(ptr %4, !145, !DIExpression(), !152)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !153
    #dbg_declare(ptr %5, !146, !DIExpression(), !154)
  store double 0.000000e+00, ptr %5, align 8, !dbg !155, !tbaa !93
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !156
    #dbg_declare(ptr %6, !147, !DIExpression(), !157)
  store i32 0, ptr %6, align 4, !dbg !158, !tbaa !60
  br label %7, !dbg !156

7:                                                ; preds = %28, %2
  %8 = load i32, ptr %6, align 4, !dbg !159, !tbaa !60
  %9 = load i32, ptr %4, align 4, !dbg !161, !tbaa !60
  %10 = icmp slt i32 %8, %9, !dbg !162
  br i1 %10, label %12, label %11, !dbg !163

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !164
  br label %31

12:                                               ; preds = %7
  %13 = load ptr, ptr %3, align 8, !dbg !165, !tbaa !149
  %14 = load i32, ptr %6, align 4, !dbg !166, !tbaa !60
  %15 = sext i32 %14 to i64, !dbg !165
  %16 = getelementptr inbounds %struct.item, ptr %13, i64 %15, !dbg !165
  %17 = getelementptr inbounds nuw %struct.item, ptr %16, i32 0, i32 1, !dbg !167
  %18 = load i32, ptr %17, align 8, !dbg !167, !tbaa !71
  %19 = sitofp i32 %18 to double, !dbg !165
  %20 = load ptr, ptr %3, align 8, !dbg !168, !tbaa !149
  %21 = load i32, ptr %6, align 4, !dbg !169, !tbaa !60
  %22 = sext i32 %21 to i64, !dbg !168
  %23 = getelementptr inbounds %struct.item, ptr %20, i64 %22, !dbg !168
  %24 = getelementptr inbounds nuw %struct.item, ptr %23, i32 0, i32 2, !dbg !170
  %25 = load double, ptr %24, align 8, !dbg !170, !tbaa !109
  %26 = load double, ptr %5, align 8, !dbg !171, !tbaa !93
  %27 = call double @llvm.fmuladd.f64(double %19, double %25, double %26), !dbg !172
  store double %27, ptr %5, align 8, !dbg !173, !tbaa !93
  br label %28, !dbg !174

28:                                               ; preds = %12
  %29 = load i32, ptr %6, align 4, !dbg !175, !tbaa !60
  %30 = add nsw i32 %29, 1, !dbg !176
  store i32 %30, ptr %6, align 4, !dbg !177, !tbaa !60
  br label %7, !dbg !164, !llvm.loop !178

31:                                               ; preds = %11
  %32 = load double, ptr %5, align 8, !dbg !181, !tbaa !93
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !182
  ret double %32, !dbg !183
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!25}
!llvm.module.flags = !{!37, !38, !39, !40, !41}
!llvm.ident = !{!42}
!llvm.errno.tbaa = !{!43}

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
!25 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !26, splitDebugInlining: false, nameTableKind: None)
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
!42 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!43 = !{!44, !45, i64 0}
!44 = !{!"__libc_errno", !45, i64 0}
!45 = !{!"int", !46, i64 0}
!46 = !{!"omnipotent char", !47, i64 0}
!47 = !{!"Simple C/C++ TBAA"}
!48 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !49, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !25, retainedNodes: !51, keyInstructions: true)
!49 = !DISubroutineType(types: !50)
!50 = !{!34}
!51 = !{!52, !54, !55}
!52 = !DILocalVariable(name: "i", scope: !53, file: !2, line: 10, type: !34)
!53 = distinct !DILexicalBlock(scope: !48, file: !2, line: 10, column: 3)
!54 = !DILocalVariable(name: "best", scope: !48, file: !2, line: 12, type: !28)
!55 = !DILocalVariable(name: "i", scope: !56, file: !2, line: 13, type: !34)
!56 = distinct !DILexicalBlock(scope: !48, file: !2, line: 13, column: 3)
!57 = !DILocation(line: 10, column: 8, scope: !53)
!58 = !DILocation(line: 10, column: 12, scope: !53)
!59 = !DILocation(line: 10, column: 12, scope: !53, atomGroup: 1, atomRank: 1)
!60 = !{!45, !45, i64 0}
!61 = !DILocation(line: 10, column: 19, scope: !62)
!62 = distinct !DILexicalBlock(scope: !53, file: !2, line: 10, column: 3)
!63 = !DILocation(line: 10, column: 21, scope: !62, atomGroup: 2, atomRank: 1)
!64 = !DILocation(line: 10, column: 3, scope: !53, atomGroup: 3, atomRank: 1)
!65 = !DILocation(line: 10, column: 3, scope: !62)
!66 = !DILocation(line: 10, column: 45, scope: !62)
!67 = !DILocation(line: 10, column: 35, scope: !62)
!68 = !DILocation(line: 10, column: 31, scope: !62)
!69 = !DILocation(line: 10, column: 38, scope: !62)
!70 = !DILocation(line: 10, column: 42, scope: !62)
!71 = !{!72, !45, i64 8}
!72 = !{!"item", !73, i64 0, !45, i64 8, !75, i64 16}
!73 = !{!"p1 omnipotent char", !74, i64 0}
!74 = !{!"any pointer", !46, i64 0}
!75 = !{!"double", !46, i64 0}
!76 = !DILocation(line: 10, column: 42, scope: !62, atomGroup: 4, atomRank: 2)
!77 = !DILocation(line: 10, column: 42, scope: !62, atomGroup: 4, atomRank: 1)
!78 = !DILocation(line: 10, column: 31, scope: !62, atomGroup: 6, atomRank: 1)
!79 = !DILocation(line: 10, column: 27, scope: !62)
!80 = !DILocation(line: 10, column: 27, scope: !62, atomGroup: 5, atomRank: 2)
!81 = !DILocation(line: 10, column: 27, scope: !62, atomGroup: 5, atomRank: 1)
!82 = distinct !{!82, !83, !84, !85}
!83 = !DILocation(line: 10, column: 3, scope: !53)
!84 = !DILocation(line: 10, column: 45, scope: !53)
!85 = !{!"llvm.loop.mustprogress"}
!86 = !DILocation(line: 11, column: 20, scope: !48)
!87 = !DILocation(line: 11, column: 3, scope: !48)
!88 = !DILocation(line: 12, column: 3, scope: !48)
!89 = !DILocation(line: 12, column: 15, scope: !48)
!90 = !DILocation(line: 12, column: 22, scope: !48, atomGroup: 7, atomRank: 1)
!91 = !{i64 0, i64 8, !92, i64 8, i64 4, !60, i64 16, i64 8, !93}
!92 = !{!73, !73, i64 0}
!93 = !{!75, !75, i64 0}
!94 = !DILocation(line: 13, column: 8, scope: !56)
!95 = !DILocation(line: 13, column: 12, scope: !56)
!96 = !DILocation(line: 13, column: 12, scope: !56, atomGroup: 8, atomRank: 1)
!97 = !DILocation(line: 13, column: 19, scope: !98)
!98 = distinct !DILexicalBlock(scope: !56, file: !2, line: 13, column: 3)
!99 = !DILocation(line: 13, column: 21, scope: !98, atomGroup: 9, atomRank: 1)
!100 = !DILocation(line: 13, column: 3, scope: !56, atomGroup: 10, atomRank: 1)
!101 = !DILocation(line: 13, column: 3, scope: !98)
!102 = !DILocation(line: 13, column: 39, scope: !103)
!103 = distinct !DILexicalBlock(scope: !98, file: !2, line: 13, column: 35)
!104 = !DILocation(line: 13, column: 35, scope: !103)
!105 = !DILocation(line: 13, column: 42, scope: !103)
!106 = !DILocation(line: 13, column: 52, scope: !103)
!107 = !DILocation(line: 13, column: 48, scope: !103)
!108 = !DILocation(line: 13, column: 55, scope: !103)
!109 = !{!72, !75, i64 16}
!110 = !DILocation(line: 13, column: 46, scope: !103)
!111 = !DILocation(line: 13, column: 68, scope: !103)
!112 = !DILocation(line: 13, column: 63, scope: !103)
!113 = !DILocation(line: 13, column: 79, scope: !103)
!114 = !DILocation(line: 13, column: 72, scope: !103)
!115 = !DILocation(line: 13, column: 61, scope: !103, atomGroup: 11, atomRank: 2)
!116 = !DILocation(line: 13, column: 61, scope: !103, atomGroup: 11, atomRank: 1)
!117 = !DILocation(line: 13, column: 97, scope: !103)
!118 = !DILocation(line: 13, column: 93, scope: !103)
!119 = !DILocation(line: 13, column: 93, scope: !103, atomGroup: 12, atomRank: 1)
!120 = !DILocation(line: 13, column: 86, scope: !103)
!121 = !DILocation(line: 13, column: 79, scope: !103, atomGroup: 14, atomRank: 1)
!122 = !DILocation(line: 13, column: 27, scope: !98)
!123 = !DILocation(line: 13, column: 27, scope: !98, atomGroup: 13, atomRank: 2)
!124 = !DILocation(line: 13, column: 27, scope: !98, atomGroup: 13, atomRank: 1)
!125 = distinct !{!125, !126, !127, !85}
!126 = !DILocation(line: 13, column: 3, scope: !56)
!127 = !DILocation(line: 13, column: 98, scope: !56)
!128 = !DILocation(line: 14, column: 23, scope: !48)
!129 = !{!72, !73, i64 0}
!130 = !DILocation(line: 14, column: 3, scope: !48)
!131 = !DILocation(line: 16, column: 1, scope: !48)
!132 = !DILocation(line: 15, column: 3, scope: !48, atomGroup: 16, atomRank: 1)
!133 = !DISubprogram(name: "printf", scope: !134, file: !134, line: 370, type: !135, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!134 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!135 = !DISubroutineType(types: !136)
!136 = !{!34, !137, null}
!137 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !31)
!138 = distinct !DISubprogram(name: "total", scope: !2, file: !2, line: 4, type: !139, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !25, retainedNodes: !143, keyInstructions: true)
!139 = !DISubroutineType(types: !140)
!140 = !{!36, !141, !34}
!141 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !142, size: 64)
!142 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !28)
!143 = !{!144, !145, !146, !147}
!144 = !DILocalVariable(name: "it", arg: 1, scope: !138, file: !2, line: 4, type: !141)
!145 = !DILocalVariable(name: "n", arg: 2, scope: !138, file: !2, line: 4, type: !34)
!146 = !DILocalVariable(name: "t", scope: !138, file: !2, line: 5, type: !36)
!147 = !DILocalVariable(name: "i", scope: !148, file: !2, line: 6, type: !34)
!148 = distinct !DILexicalBlock(scope: !138, file: !2, line: 6, column: 3)
!149 = !{!150, !150, i64 0}
!150 = !{!"p1 _ZTS4item", !74, i64 0}
!151 = !DILocation(line: 4, column: 40, scope: !138)
!152 = !DILocation(line: 4, column: 48, scope: !138)
!153 = !DILocation(line: 5, column: 3, scope: !138)
!154 = !DILocation(line: 5, column: 10, scope: !138)
!155 = !DILocation(line: 5, column: 10, scope: !138, atomGroup: 1, atomRank: 1)
!156 = !DILocation(line: 6, column: 8, scope: !148)
!157 = !DILocation(line: 6, column: 12, scope: !148)
!158 = !DILocation(line: 6, column: 12, scope: !148, atomGroup: 2, atomRank: 1)
!159 = !DILocation(line: 6, column: 19, scope: !160)
!160 = distinct !DILexicalBlock(scope: !148, file: !2, line: 6, column: 3)
!161 = !DILocation(line: 6, column: 23, scope: !160)
!162 = !DILocation(line: 6, column: 21, scope: !160, atomGroup: 3, atomRank: 1)
!163 = !DILocation(line: 6, column: 3, scope: !148, atomGroup: 4, atomRank: 1)
!164 = !DILocation(line: 6, column: 3, scope: !160)
!165 = !DILocation(line: 6, column: 36, scope: !160)
!166 = !DILocation(line: 6, column: 39, scope: !160)
!167 = !DILocation(line: 6, column: 42, scope: !160)
!168 = !DILocation(line: 6, column: 48, scope: !160)
!169 = !DILocation(line: 6, column: 51, scope: !160)
!170 = !DILocation(line: 6, column: 54, scope: !160)
!171 = !DILocation(line: 6, column: 33, scope: !160)
!172 = !DILocation(line: 6, column: 33, scope: !160, atomGroup: 5, atomRank: 2)
!173 = !DILocation(line: 6, column: 33, scope: !160, atomGroup: 5, atomRank: 1)
!174 = !DILocation(line: 6, column: 31, scope: !160, atomGroup: 7, atomRank: 1)
!175 = !DILocation(line: 6, column: 27, scope: !160)
!176 = !DILocation(line: 6, column: 27, scope: !160, atomGroup: 6, atomRank: 2)
!177 = !DILocation(line: 6, column: 27, scope: !160, atomGroup: 6, atomRank: 1)
!178 = distinct !{!178, !179, !180, !85}
!179 = !DILocation(line: 6, column: 3, scope: !148)
!180 = !DILocation(line: 6, column: 54, scope: !148)
!181 = !DILocation(line: 7, column: 10, scope: !138, atomGroup: 9, atomRank: 2)
!182 = !DILocation(line: 8, column: 1, scope: !138)
!183 = !DILocation(line: 7, column: 3, scope: !138, atomGroup: 9, atomRank: 1)
