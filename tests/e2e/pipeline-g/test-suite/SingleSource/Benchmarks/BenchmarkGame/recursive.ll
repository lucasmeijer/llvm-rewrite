; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"Ack(3,%d): %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"Fib(%.1f): %.1f\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [19 x i8] c"Tak(%d,%d,%d): %d\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [12 x i8] c"Fib(3): %d\0A\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [24 x i8] c"Tak(3.0,2.0,1.0): %.1f\0A\00", align 1, !dbg !22

; Function Attrs: nounwind uwtable
define dso_local i32 @ack(i32 noundef %0, i32 noundef %1) #0 !dbg !40 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !45, !DIExpression(), !48)
  store i32 %1, ptr %5, align 4, !tbaa !47
    #dbg_declare(ptr %5, !46, !DIExpression(), !49)
  %6 = load i32, ptr %4, align 4, !dbg !50, !tbaa !47
  %7 = icmp eq i32 %6, 0, !dbg !52
  br i1 %7, label %8, label %11, !dbg !53

8:                                                ; preds = %2
  %9 = load i32, ptr %5, align 4, !dbg !54, !tbaa !47
  %10 = add nsw i32 %9, 1, !dbg !56
  store i32 %10, ptr %3, align 4, !dbg !57
  br label %26, !dbg !57

11:                                               ; preds = %2
  %12 = load i32, ptr %4, align 4, !dbg !58, !tbaa !47
  %13 = sub nsw i32 %12, 1, !dbg !59
  %14 = load i32, ptr %5, align 4, !dbg !60, !tbaa !47
  %15 = or i32 %14, 0, !dbg !61
  %16 = icmp ne i32 %15, 0, !dbg !62
  br i1 %16, label %17, label %22, !dbg !63

17:                                               ; preds = %11
  %18 = load i32, ptr %4, align 4, !dbg !64, !tbaa !47
  %19 = load i32, ptr %5, align 4, !dbg !65, !tbaa !47
  %20 = sub nsw i32 %19, 1, !dbg !66
  %21 = call i32 @ack(i32 noundef %18, i32 noundef %20), !dbg !67
  br label %23, !dbg !68

22:                                               ; preds = %11
  br label %23, !dbg !68

23:                                               ; preds = %22, %17
  %24 = phi i32 [ %21, %17 ], [ 1, %22 ], !dbg !68
  %25 = call i32 @ack(i32 noundef %13, i32 noundef %24), !dbg !69
  store i32 %25, ptr %3, align 4, !dbg !70
  br label %26, !dbg !70

26:                                               ; preds = %23, %8
  %27 = load i32, ptr %3, align 4, !dbg !71
  ret i32 %27, !dbg !72
}

; Function Attrs: nounwind uwtable
define dso_local i32 @fib(i32 noundef %0) #0 !dbg !73 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !47
    #dbg_declare(ptr %3, !77, !DIExpression(), !78)
  %4 = load i32, ptr %3, align 4, !dbg !79, !tbaa !47
  %5 = icmp slt i32 %4, 2, !dbg !81
  br i1 %5, label %6, label %7, !dbg !82

6:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !83
  br label %15, !dbg !83

7:                                                ; preds = %1
  %8 = load i32, ptr %3, align 4, !dbg !85, !tbaa !47
  %9 = sub nsw i32 %8, 2, !dbg !86
  %10 = call i32 @fib(i32 noundef %9), !dbg !87
  %11 = load i32, ptr %3, align 4, !dbg !88, !tbaa !47
  %12 = sub nsw i32 %11, 1, !dbg !89
  %13 = call i32 @fib(i32 noundef %12), !dbg !90
  %14 = add nsw i32 %10, %13, !dbg !91
  store i32 %14, ptr %2, align 4, !dbg !92
  br label %15, !dbg !92

15:                                               ; preds = %7, %6
  %16 = load i32, ptr %2, align 4, !dbg !93
  ret i32 %16, !dbg !94
}

; Function Attrs: nounwind uwtable
define dso_local double @fibFP(double noundef %0) #0 !dbg !95 {
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !101
    #dbg_declare(ptr %3, !100, !DIExpression(), !103)
  %4 = load double, ptr %3, align 8, !dbg !104, !tbaa !101
  %5 = fcmp olt double %4, 2.000000e+00, !dbg !106
  br i1 %5, label %6, label %7, !dbg !107

6:                                                ; preds = %1
  store double 1.000000e+00, ptr %2, align 8, !dbg !108
  br label %15, !dbg !108

7:                                                ; preds = %1
  %8 = load double, ptr %3, align 8, !dbg !110, !tbaa !101
  %9 = fsub double %8, 2.000000e+00, !dbg !111
  %10 = call double @fibFP(double noundef %9), !dbg !112
  %11 = load double, ptr %3, align 8, !dbg !113, !tbaa !101
  %12 = fsub double %11, 1.000000e+00, !dbg !114
  %13 = call double @fibFP(double noundef %12), !dbg !115
  %14 = fadd double %10, %13, !dbg !116
  store double %14, ptr %2, align 8, !dbg !117
  br label %15, !dbg !117

15:                                               ; preds = %7, %6
  %16 = load double, ptr %2, align 8, !dbg !118
  ret double %16, !dbg !119
}

; Function Attrs: nounwind uwtable
define dso_local i32 @tak(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !120 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 %0, ptr %5, align 4, !tbaa !47
    #dbg_declare(ptr %5, !124, !DIExpression(), !127)
  store i32 %1, ptr %6, align 4, !tbaa !47
    #dbg_declare(ptr %6, !125, !DIExpression(), !128)
  store i32 %2, ptr %7, align 4, !tbaa !47
    #dbg_declare(ptr %7, !126, !DIExpression(), !129)
  %8 = load i32, ptr %6, align 4, !dbg !130, !tbaa !47
  %9 = load i32, ptr %5, align 4, !dbg !132, !tbaa !47
  %10 = icmp slt i32 %8, %9, !dbg !133
  br i1 %10, label %11, label %28, !dbg !134

11:                                               ; preds = %3
  %12 = load i32, ptr %5, align 4, !dbg !135, !tbaa !47
  %13 = sub nsw i32 %12, 1, !dbg !137
  %14 = load i32, ptr %6, align 4, !dbg !138, !tbaa !47
  %15 = load i32, ptr %7, align 4, !dbg !139, !tbaa !47
  %16 = call i32 @tak(i32 noundef %13, i32 noundef %14, i32 noundef %15), !dbg !140
  %17 = load i32, ptr %6, align 4, !dbg !141, !tbaa !47
  %18 = sub nsw i32 %17, 1, !dbg !142
  %19 = load i32, ptr %7, align 4, !dbg !143, !tbaa !47
  %20 = load i32, ptr %5, align 4, !dbg !144, !tbaa !47
  %21 = call i32 @tak(i32 noundef %18, i32 noundef %19, i32 noundef %20), !dbg !145
  %22 = load i32, ptr %7, align 4, !dbg !146, !tbaa !47
  %23 = sub nsw i32 %22, 1, !dbg !147
  %24 = load i32, ptr %5, align 4, !dbg !148, !tbaa !47
  %25 = load i32, ptr %6, align 4, !dbg !149, !tbaa !47
  %26 = call i32 @tak(i32 noundef %23, i32 noundef %24, i32 noundef %25), !dbg !150
  %27 = call i32 @tak(i32 noundef %16, i32 noundef %21, i32 noundef %26), !dbg !151
  store i32 %27, ptr %4, align 4, !dbg !152
  br label %30, !dbg !152

28:                                               ; preds = %3
  %29 = load i32, ptr %7, align 4, !dbg !153, !tbaa !47
  store i32 %29, ptr %4, align 4, !dbg !154
  br label %30, !dbg !154

30:                                               ; preds = %28, %11
  %31 = load i32, ptr %4, align 4, !dbg !155
  ret i32 %31, !dbg !156
}

; Function Attrs: nounwind uwtable
define dso_local double @takFP(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !157 {
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  store double %0, ptr %5, align 8, !tbaa !101
    #dbg_declare(ptr %5, !161, !DIExpression(), !164)
  store double %1, ptr %6, align 8, !tbaa !101
    #dbg_declare(ptr %6, !162, !DIExpression(), !165)
  store double %2, ptr %7, align 8, !tbaa !101
    #dbg_declare(ptr %7, !163, !DIExpression(), !166)
  %8 = load double, ptr %6, align 8, !dbg !167, !tbaa !101
  %9 = load double, ptr %5, align 8, !dbg !169, !tbaa !101
  %10 = fcmp olt double %8, %9, !dbg !170
  br i1 %10, label %11, label %28, !dbg !171

11:                                               ; preds = %3
  %12 = load double, ptr %5, align 8, !dbg !172, !tbaa !101
  %13 = fsub double %12, 1.000000e+00, !dbg !173
  %14 = load double, ptr %6, align 8, !dbg !174, !tbaa !101
  %15 = load double, ptr %7, align 8, !dbg !175, !tbaa !101
  %16 = call double @takFP(double noundef %13, double noundef %14, double noundef %15), !dbg !176
  %17 = load double, ptr %6, align 8, !dbg !177, !tbaa !101
  %18 = fsub double %17, 1.000000e+00, !dbg !178
  %19 = load double, ptr %7, align 8, !dbg !179, !tbaa !101
  %20 = load double, ptr %5, align 8, !dbg !180, !tbaa !101
  %21 = call double @takFP(double noundef %18, double noundef %19, double noundef %20), !dbg !181
  %22 = load double, ptr %7, align 8, !dbg !182, !tbaa !101
  %23 = fsub double %22, 1.000000e+00, !dbg !183
  %24 = load double, ptr %5, align 8, !dbg !184, !tbaa !101
  %25 = load double, ptr %6, align 8, !dbg !185, !tbaa !101
  %26 = call double @takFP(double noundef %23, double noundef %24, double noundef %25), !dbg !186
  %27 = call double @takFP(double noundef %16, double noundef %21, double noundef %26), !dbg !187
  store double %27, ptr %4, align 8, !dbg !188
  br label %30, !dbg !188

28:                                               ; preds = %3
  %29 = load double, ptr %7, align 8, !dbg !189, !tbaa !101
  store double %29, ptr %4, align 8, !dbg !190
  br label %30, !dbg !190

30:                                               ; preds = %28, %11
  %31 = load double, ptr %4, align 8, !dbg !191
  ret double %31, !dbg !192
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !193 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !199, !DIExpression(), !202)
  store ptr %1, ptr %5, align 8, !tbaa !203
    #dbg_declare(ptr %5, !200, !DIExpression(), !207)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !208
    #dbg_declare(ptr %6, !201, !DIExpression(), !209)
  store i32 10, ptr %6, align 4, !dbg !210, !tbaa !47
  %7 = load i32, ptr %6, align 4, !dbg !211, !tbaa !47
  %8 = add nsw i32 %7, 1, !dbg !212
  %9 = load i32, ptr %6, align 4, !dbg !213, !tbaa !47
  %10 = add nsw i32 %9, 1, !dbg !214
  %11 = call i32 @ack(i32 noundef 3, i32 noundef %10), !dbg !215
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %11), !dbg !216
  %13 = load i32, ptr %6, align 4, !dbg !217, !tbaa !47
  %14 = sitofp i32 %13 to double, !dbg !217
  %15 = fadd double 2.800000e+01, %14, !dbg !218
  %16 = load i32, ptr %6, align 4, !dbg !219, !tbaa !47
  %17 = sitofp i32 %16 to double, !dbg !219
  %18 = fadd double 2.800000e+01, %17, !dbg !220
  %19 = call double @fibFP(double noundef %18), !dbg !221
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %15, double noundef %19), !dbg !222
  %21 = load i32, ptr %6, align 4, !dbg !223, !tbaa !47
  %22 = mul nsw i32 3, %21, !dbg !224
  %23 = load i32, ptr %6, align 4, !dbg !225, !tbaa !47
  %24 = mul nsw i32 2, %23, !dbg !226
  %25 = load i32, ptr %6, align 4, !dbg !227, !tbaa !47
  %26 = load i32, ptr %6, align 4, !dbg !228, !tbaa !47
  %27 = mul nsw i32 3, %26, !dbg !229
  %28 = load i32, ptr %6, align 4, !dbg !230, !tbaa !47
  %29 = mul nsw i32 2, %28, !dbg !231
  %30 = load i32, ptr %6, align 4, !dbg !232, !tbaa !47
  %31 = call i32 @tak(i32 noundef %27, i32 noundef %29, i32 noundef %30), !dbg !233
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %22, i32 noundef %24, i32 noundef %25, i32 noundef %31), !dbg !234
  %33 = call i32 @fib(i32 noundef 3), !dbg !235
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %33), !dbg !236
  %35 = call double @takFP(double noundef 3.000000e+00, double noundef 2.000000e+00, double noundef 1.000000e+00), !dbg !237
  %36 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, double noundef %35), !dbg !238
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !239
  ret i32 0, !dbg !240
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !241 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!27}
!llvm.module.flags = !{!29, !30, !31, !32, !33}
!llvm.ident = !{!34}
!llvm.errno.tbaa = !{!35}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 48, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/recursive.c", directory: ".", checksumkind: CSK_MD5, checksum: "6d38cc1bde4931daadbed086abef48d3")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 49, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 50, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 19)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 51, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 12)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 52, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 192, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 24)
!27 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !28, splitDebugInlining: false, nameTableKind: None)
!28 = !{!0, !7, !12, !17, !22}
!29 = !{i32 7, !"Dwarf Version", i32 5}
!30 = !{i32 2, !"Debug Info Version", i32 3}
!31 = !{i32 8, !"PIC Level", i32 2}
!32 = !{i32 7, !"PIE Level", i32 2}
!33 = !{i32 7, !"uwtable", i32 2}
!34 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!35 = !{!36, !37, i64 0}
!36 = !{!"__libc_errno", !37, i64 0}
!37 = !{!"int", !38, i64 0}
!38 = !{!"omnipotent char", !39, i64 0}
!39 = !{!"Simple C/C++ TBAA"}
!40 = distinct !DISubprogram(name: "ack", scope: !2, file: !2, line: 10, type: !41, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !27, retainedNodes: !44, keyInstructions: true)
!41 = !DISubroutineType(types: !42)
!42 = !{!43, !43, !43}
!43 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!44 = !{!45, !46}
!45 = !DILocalVariable(name: "x", arg: 1, scope: !40, file: !2, line: 10, type: !43)
!46 = !DILocalVariable(name: "y", arg: 2, scope: !40, file: !2, line: 10, type: !43)
!47 = !{!37, !37, i64 0}
!48 = !DILocation(line: 10, column: 13, scope: !40)
!49 = !DILocation(line: 10, column: 20, scope: !40)
!50 = !DILocation(line: 11, column: 7, scope: !51)
!51 = distinct !DILexicalBlock(scope: !40, file: !2, line: 11, column: 7)
!52 = !DILocation(line: 11, column: 9, scope: !51, atomGroup: 1, atomRank: 2)
!53 = !DILocation(line: 11, column: 9, scope: !51, atomGroup: 1, atomRank: 1)
!54 = !DILocation(line: 12, column: 12, scope: !55)
!55 = distinct !DILexicalBlock(scope: !51, file: !2, line: 11, column: 15)
!56 = !DILocation(line: 12, column: 14, scope: !55, atomGroup: 2, atomRank: 2)
!57 = !DILocation(line: 12, column: 5, scope: !55, atomGroup: 2, atomRank: 1)
!58 = !DILocation(line: 15, column: 14, scope: !40)
!59 = !DILocation(line: 15, column: 16, scope: !40)
!60 = !DILocation(line: 15, column: 23, scope: !40)
!61 = !DILocation(line: 15, column: 25, scope: !40)
!62 = !DILocation(line: 15, column: 25, scope: !40, atomGroup: 4, atomRank: 2)
!63 = !DILocation(line: 15, column: 22, scope: !40, atomGroup: 4, atomRank: 1)
!64 = !DILocation(line: 15, column: 36, scope: !40)
!65 = !DILocation(line: 15, column: 39, scope: !40)
!66 = !DILocation(line: 15, column: 41, scope: !40)
!67 = !DILocation(line: 15, column: 32, scope: !40)
!68 = !DILocation(line: 15, column: 22, scope: !40)
!69 = !DILocation(line: 15, column: 10, scope: !40, atomGroup: 3, atomRank: 2)
!70 = !DILocation(line: 15, column: 3, scope: !40, atomGroup: 3, atomRank: 1)
!71 = !DILocation(line: 16, column: 1, scope: !40, atomGroup: 5, atomRank: 2)
!72 = !DILocation(line: 16, column: 1, scope: !40, atomGroup: 5, atomRank: 1)
!73 = distinct !DISubprogram(name: "fib", scope: !2, file: !2, line: 18, type: !74, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !27, retainedNodes: !76, keyInstructions: true)
!74 = !DISubroutineType(types: !75)
!75 = !{!43, !43}
!76 = !{!77}
!77 = !DILocalVariable(name: "n", arg: 1, scope: !73, file: !2, line: 18, type: !43)
!78 = !DILocation(line: 18, column: 13, scope: !73)
!79 = !DILocation(line: 19, column: 7, scope: !80)
!80 = distinct !DILexicalBlock(scope: !73, file: !2, line: 19, column: 7)
!81 = !DILocation(line: 19, column: 9, scope: !80, atomGroup: 1, atomRank: 2)
!82 = !DILocation(line: 19, column: 9, scope: !80, atomGroup: 1, atomRank: 1)
!83 = !DILocation(line: 20, column: 5, scope: !84, atomGroup: 2, atomRank: 1)
!84 = distinct !DILexicalBlock(scope: !80, file: !2, line: 19, column: 14)
!85 = !DILocation(line: 22, column: 14, scope: !73)
!86 = !DILocation(line: 22, column: 16, scope: !73)
!87 = !DILocation(line: 22, column: 10, scope: !73)
!88 = !DILocation(line: 22, column: 27, scope: !73)
!89 = !DILocation(line: 22, column: 29, scope: !73)
!90 = !DILocation(line: 22, column: 23, scope: !73)
!91 = !DILocation(line: 22, column: 21, scope: !73, atomGroup: 3, atomRank: 2)
!92 = !DILocation(line: 22, column: 3, scope: !73, atomGroup: 3, atomRank: 1)
!93 = !DILocation(line: 23, column: 1, scope: !73, atomGroup: 4, atomRank: 2)
!94 = !DILocation(line: 23, column: 1, scope: !73, atomGroup: 4, atomRank: 1)
!95 = distinct !DISubprogram(name: "fibFP", scope: !2, file: !2, line: 25, type: !96, scopeLine: 25, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !27, retainedNodes: !99, keyInstructions: true)
!96 = !DISubroutineType(types: !97)
!97 = !{!98, !98}
!98 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!99 = !{!100}
!100 = !DILocalVariable(name: "n", arg: 1, scope: !95, file: !2, line: 25, type: !98)
!101 = !{!102, !102, i64 0}
!102 = !{!"double", !38, i64 0}
!103 = !DILocation(line: 25, column: 21, scope: !95)
!104 = !DILocation(line: 26, column: 7, scope: !105)
!105 = distinct !DILexicalBlock(scope: !95, file: !2, line: 26, column: 7)
!106 = !DILocation(line: 26, column: 9, scope: !105, atomGroup: 1, atomRank: 2)
!107 = !DILocation(line: 26, column: 9, scope: !105, atomGroup: 1, atomRank: 1)
!108 = !DILocation(line: 27, column: 5, scope: !109, atomGroup: 2, atomRank: 1)
!109 = distinct !DILexicalBlock(scope: !105, file: !2, line: 26, column: 16)
!110 = !DILocation(line: 29, column: 16, scope: !95)
!111 = !DILocation(line: 29, column: 18, scope: !95)
!112 = !DILocation(line: 29, column: 10, scope: !95)
!113 = !DILocation(line: 29, column: 33, scope: !95)
!114 = !DILocation(line: 29, column: 35, scope: !95)
!115 = !DILocation(line: 29, column: 27, scope: !95)
!116 = !DILocation(line: 29, column: 25, scope: !95, atomGroup: 3, atomRank: 2)
!117 = !DILocation(line: 29, column: 3, scope: !95, atomGroup: 3, atomRank: 1)
!118 = !DILocation(line: 30, column: 1, scope: !95, atomGroup: 4, atomRank: 2)
!119 = !DILocation(line: 30, column: 1, scope: !95, atomGroup: 4, atomRank: 1)
!120 = distinct !DISubprogram(name: "tak", scope: !2, file: !2, line: 32, type: !121, scopeLine: 32, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !27, retainedNodes: !123, keyInstructions: true)
!121 = !DISubroutineType(types: !122)
!122 = !{!43, !43, !43, !43}
!123 = !{!124, !125, !126}
!124 = !DILocalVariable(name: "x", arg: 1, scope: !120, file: !2, line: 32, type: !43)
!125 = !DILocalVariable(name: "y", arg: 2, scope: !120, file: !2, line: 32, type: !43)
!126 = !DILocalVariable(name: "z", arg: 3, scope: !120, file: !2, line: 32, type: !43)
!127 = !DILocation(line: 32, column: 13, scope: !120)
!128 = !DILocation(line: 32, column: 20, scope: !120)
!129 = !DILocation(line: 32, column: 27, scope: !120)
!130 = !DILocation(line: 33, column: 7, scope: !131)
!131 = distinct !DILexicalBlock(scope: !120, file: !2, line: 33, column: 7)
!132 = !DILocation(line: 33, column: 11, scope: !131)
!133 = !DILocation(line: 33, column: 9, scope: !131, atomGroup: 1, atomRank: 2)
!134 = !DILocation(line: 33, column: 9, scope: !131, atomGroup: 1, atomRank: 1)
!135 = !DILocation(line: 34, column: 20, scope: !136)
!136 = distinct !DILexicalBlock(scope: !131, file: !2, line: 33, column: 14)
!137 = !DILocation(line: 34, column: 22, scope: !136)
!138 = !DILocation(line: 34, column: 27, scope: !136)
!139 = !DILocation(line: 34, column: 30, scope: !136)
!140 = !DILocation(line: 34, column: 16, scope: !136)
!141 = !DILocation(line: 34, column: 38, scope: !136)
!142 = !DILocation(line: 34, column: 40, scope: !136)
!143 = !DILocation(line: 34, column: 45, scope: !136)
!144 = !DILocation(line: 34, column: 48, scope: !136)
!145 = !DILocation(line: 34, column: 34, scope: !136)
!146 = !DILocation(line: 34, column: 56, scope: !136)
!147 = !DILocation(line: 34, column: 58, scope: !136)
!148 = !DILocation(line: 34, column: 63, scope: !136)
!149 = !DILocation(line: 34, column: 66, scope: !136)
!150 = !DILocation(line: 34, column: 52, scope: !136)
!151 = !DILocation(line: 34, column: 12, scope: !136, atomGroup: 2, atomRank: 2)
!152 = !DILocation(line: 34, column: 5, scope: !136, atomGroup: 2, atomRank: 1)
!153 = !DILocation(line: 36, column: 10, scope: !120, atomGroup: 3, atomRank: 2)
!154 = !DILocation(line: 36, column: 3, scope: !120, atomGroup: 3, atomRank: 1)
!155 = !DILocation(line: 37, column: 1, scope: !120, atomGroup: 4, atomRank: 2)
!156 = !DILocation(line: 37, column: 1, scope: !120, atomGroup: 4, atomRank: 1)
!157 = distinct !DISubprogram(name: "takFP", scope: !2, file: !2, line: 39, type: !158, scopeLine: 39, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !27, retainedNodes: !160, keyInstructions: true)
!158 = !DISubroutineType(types: !159)
!159 = !{!98, !98, !98, !98}
!160 = !{!161, !162, !163}
!161 = !DILocalVariable(name: "x", arg: 1, scope: !157, file: !2, line: 39, type: !98)
!162 = !DILocalVariable(name: "y", arg: 2, scope: !157, file: !2, line: 39, type: !98)
!163 = !DILocalVariable(name: "z", arg: 3, scope: !157, file: !2, line: 39, type: !98)
!164 = !DILocation(line: 39, column: 21, scope: !157)
!165 = !DILocation(line: 39, column: 31, scope: !157)
!166 = !DILocation(line: 39, column: 41, scope: !157)
!167 = !DILocation(line: 40, column: 9, scope: !168)
!168 = distinct !DILexicalBlock(scope: !157, file: !2, line: 40, column: 9)
!169 = !DILocation(line: 40, column: 13, scope: !168)
!170 = !DILocation(line: 40, column: 11, scope: !168, atomGroup: 1, atomRank: 2)
!171 = !DILocation(line: 40, column: 11, scope: !168, atomGroup: 1, atomRank: 1)
!172 = !DILocation(line: 41, column: 29, scope: !168)
!173 = !DILocation(line: 41, column: 30, scope: !168)
!174 = !DILocation(line: 41, column: 36, scope: !168)
!175 = !DILocation(line: 41, column: 39, scope: !168)
!176 = !DILocation(line: 41, column: 23, scope: !168)
!177 = !DILocation(line: 41, column: 49, scope: !168)
!178 = !DILocation(line: 41, column: 50, scope: !168)
!179 = !DILocation(line: 41, column: 56, scope: !168)
!180 = !DILocation(line: 41, column: 59, scope: !168)
!181 = !DILocation(line: 41, column: 43, scope: !168)
!182 = !DILocation(line: 41, column: 69, scope: !168)
!183 = !DILocation(line: 41, column: 70, scope: !168)
!184 = !DILocation(line: 41, column: 76, scope: !168)
!185 = !DILocation(line: 41, column: 79, scope: !168)
!186 = !DILocation(line: 41, column: 63, scope: !168)
!187 = !DILocation(line: 41, column: 16, scope: !168, atomGroup: 2, atomRank: 2)
!188 = !DILocation(line: 41, column: 9, scope: !168, atomGroup: 2, atomRank: 1)
!189 = !DILocation(line: 42, column: 12, scope: !157, atomGroup: 3, atomRank: 2)
!190 = !DILocation(line: 42, column: 5, scope: !157, atomGroup: 3, atomRank: 1)
!191 = !DILocation(line: 43, column: 1, scope: !157, atomGroup: 4, atomRank: 2)
!192 = !DILocation(line: 43, column: 1, scope: !157, atomGroup: 4, atomRank: 1)
!193 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 45, type: !194, scopeLine: 45, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !27, retainedNodes: !198, keyInstructions: true)
!194 = !DISubroutineType(types: !195)
!195 = !{!43, !43, !196}
!196 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !197, size: 64)
!197 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!198 = !{!199, !200, !201}
!199 = !DILocalVariable(name: "argc", arg: 1, scope: !193, file: !2, line: 45, type: !43)
!200 = !DILocalVariable(name: "argv", arg: 2, scope: !193, file: !2, line: 45, type: !196)
!201 = !DILocalVariable(name: "n", scope: !193, file: !2, line: 46, type: !43)
!202 = !DILocation(line: 45, column: 14, scope: !193)
!203 = !{!204, !204, i64 0}
!204 = !{!"p2 omnipotent char", !205, i64 0}
!205 = !{!"any p2 pointer", !206, i64 0}
!206 = !{!"any pointer", !38, i64 0}
!207 = !DILocation(line: 45, column: 28, scope: !193)
!208 = !DILocation(line: 46, column: 3, scope: !193)
!209 = !DILocation(line: 46, column: 7, scope: !193)
!210 = !DILocation(line: 46, column: 7, scope: !193, atomGroup: 1, atomRank: 1)
!211 = !DILocation(line: 48, column: 29, scope: !193)
!212 = !DILocation(line: 48, column: 31, scope: !193)
!213 = !DILocation(line: 48, column: 43, scope: !193)
!214 = !DILocation(line: 48, column: 44, scope: !193)
!215 = !DILocation(line: 48, column: 36, scope: !193)
!216 = !DILocation(line: 48, column: 3, scope: !193)
!217 = !DILocation(line: 49, column: 38, scope: !193)
!218 = !DILocation(line: 49, column: 36, scope: !193)
!219 = !DILocation(line: 49, column: 52, scope: !193)
!220 = !DILocation(line: 49, column: 51, scope: !193)
!221 = !DILocation(line: 49, column: 41, scope: !193)
!222 = !DILocation(line: 49, column: 3, scope: !193)
!223 = !DILocation(line: 50, column: 37, scope: !193)
!224 = !DILocation(line: 50, column: 35, scope: !193)
!225 = !DILocation(line: 50, column: 44, scope: !193)
!226 = !DILocation(line: 50, column: 42, scope: !193)
!227 = !DILocation(line: 50, column: 47, scope: !193)
!228 = !DILocation(line: 50, column: 56, scope: !193)
!229 = !DILocation(line: 50, column: 55, scope: !193)
!230 = !DILocation(line: 50, column: 61, scope: !193)
!231 = !DILocation(line: 50, column: 60, scope: !193)
!232 = !DILocation(line: 50, column: 64, scope: !193)
!233 = !DILocation(line: 50, column: 50, scope: !193)
!234 = !DILocation(line: 50, column: 3, scope: !193)
!235 = !DILocation(line: 51, column: 26, scope: !193)
!236 = !DILocation(line: 51, column: 3, scope: !193)
!237 = !DILocation(line: 52, column: 38, scope: !193)
!238 = !DILocation(line: 52, column: 3, scope: !193)
!239 = !DILocation(line: 55, column: 1, scope: !193)
!240 = !DILocation(line: 54, column: 3, scope: !193, atomGroup: 3, atomRank: 1)
!241 = !DISubprogram(name: "printf", scope: !242, file: !242, line: 370, type: !243, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!242 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!243 = !DISubroutineType(types: !244)
!244 = !{!43, !245, null}
!245 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !246)
!246 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !247, size: 64)
!247 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
