; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@max_i = dso_local global i32 65536, align 4, !dbg !0
@.str = private unnamed_addr constant [2 x i8] c"*\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [2 x i8] c" \00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !13

; Function Attrs: nounwind uwtable
define dso_local double @sqr(double noundef %0) #0 !dbg !27 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !33
    #dbg_declare(ptr %2, !32, !DIExpression(), !35)
  %3 = load double, ptr %2, align 8, !dbg !36, !tbaa !33
  %4 = load double, ptr %2, align 8, !dbg !37, !tbaa !33
  %5 = fmul double %3, %4, !dbg !38
  ret double %5, !dbg !39
}

; Function Attrs: nounwind uwtable
define dso_local double @cnorm2(double noundef %0, double noundef %1) #0 !dbg !40 {
  %3 = alloca { double, double }, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !45, !DIExpression(), !46)
  %6 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !47
  %7 = load double, ptr %6, align 8, !dbg !47
  %8 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !47
  %9 = load double, ptr %8, align 8, !dbg !47
  %10 = call double @sqr(double noundef %7), !dbg !48
  %11 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !49
  %12 = load double, ptr %11, align 8, !dbg !49
  %13 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !49
  %14 = load double, ptr %13, align 8, !dbg !49
  %15 = call double @sqr(double noundef %14), !dbg !50
  %16 = fadd double %10, %15, !dbg !51
  ret double %16, !dbg !52
}

; Function Attrs: nounwind uwtable
define dso_local i32 @loop(double noundef %0, double noundef %1) #0 !dbg !53 {
  %3 = alloca { double, double }, align 8
  %4 = alloca { double, double }, align 8
  %5 = alloca i32, align 4
  %6 = alloca { double, double }, align 8
  %7 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %7, align 8
  %8 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %8, align 8
    #dbg_declare(ptr %3, !57, !DIExpression(), !60)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !61
    #dbg_declare(ptr %4, !58, !DIExpression(), !62)
  %9 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !63
  %10 = load double, ptr %9, align 8, !dbg !64
  %11 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !63
  %12 = load double, ptr %11, align 8, !dbg !64
  %13 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !62
  %14 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !62
  store double %10, ptr %13, align 8, !dbg !65
  store double %12, ptr %14, align 8, !dbg !65
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !66
    #dbg_declare(ptr %5, !59, !DIExpression(), !67)
  store i32 1, ptr %5, align 4, !dbg !68, !tbaa !69
  br label %15, !dbg !70

15:                                               ; preds = %57, %2
  %16 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !71
  %17 = load double, ptr %16, align 8, !dbg !71
  %18 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !71
  %19 = load double, ptr %18, align 8, !dbg !71
  %20 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !72
  %21 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !72
  store double %17, ptr %20, align 8, !dbg !72
  store double %19, ptr %21, align 8, !dbg !72
  %22 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0, !dbg !72
  %23 = load double, ptr %22, align 8, !dbg !72
  %24 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1, !dbg !72
  %25 = load double, ptr %24, align 8, !dbg !72
  %26 = call double @cnorm2(double noundef %23, double noundef %25), !dbg !72
  %27 = fcmp ole double %26, 4.000000e+00, !dbg !73
  br i1 %27, label %28, label %33, !dbg !74

28:                                               ; preds = %15
  %29 = load i32, ptr %5, align 4, !dbg !75, !tbaa !69
  %30 = add nsw i32 %29, 1, !dbg !76
  store i32 %30, ptr %5, align 4, !dbg !77, !tbaa !69
  %31 = load i32, ptr @max_i, align 4, !dbg !78, !tbaa !69
  %32 = icmp slt i32 %29, %31, !dbg !79
  br label %33

33:                                               ; preds = %28, %15
  %34 = phi i1 [ false, %15 ], [ %32, %28 ], !dbg !80
  br i1 %34, label %35, label %68, !dbg !81

35:                                               ; preds = %33
  %36 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !82
  %37 = load double, ptr %36, align 8, !dbg !82
  %38 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !82
  %39 = load double, ptr %38, align 8, !dbg !82
  %40 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !83
  %41 = load double, ptr %40, align 8, !dbg !83
  %42 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !83
  %43 = load double, ptr %42, align 8, !dbg !83
  %44 = fmul double %37, %41, !dbg !84
  %45 = fmul double %39, %43, !dbg !84
  %46 = fmul double %37, %43, !dbg !84
  %47 = fmul double %39, %41, !dbg !84
  %48 = fsub double %44, %45, !dbg !84
  %49 = fadd double %46, %47, !dbg !84
  %50 = fcmp uno double %48, %48, !dbg !84
  br i1 %50, label %51, label %57, !dbg !84, !prof !85

51:                                               ; preds = %35
  %52 = fcmp uno double %49, %49, !dbg !84
  br i1 %52, label %53, label %57, !dbg !84, !prof !85

53:                                               ; preds = %51
  %54 = call { double, double } @__muldc3(double noundef %37, double noundef %39, double noundef %41, double noundef %43) #3, !dbg !84
  %55 = extractvalue { double, double } %54, 0, !dbg !84
  %56 = extractvalue { double, double } %54, 1, !dbg !84
  br label %57, !dbg !84

57:                                               ; preds = %53, %51, %35
  %58 = phi double [ %48, %35 ], [ %48, %51 ], [ %55, %53 ], !dbg !84
  %59 = phi double [ %49, %35 ], [ %49, %51 ], [ %56, %53 ], !dbg !84
  %60 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !86
  %61 = load double, ptr %60, align 8, !dbg !86
  %62 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !86
  %63 = load double, ptr %62, align 8, !dbg !86
  %64 = fadd double %58, %61, !dbg !87
  %65 = fadd double %59, %63, !dbg !87
  %66 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !88
  %67 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !88
  store double %64, ptr %66, align 8, !dbg !89
  store double %65, ptr %67, align 8, !dbg !89
  br label %15, !dbg !70, !llvm.loop !90

68:                                               ; preds = %33
  %69 = load i32, ptr %5, align 4, !dbg !92, !tbaa !69
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !93
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !93
  ret i32 %69, !dbg !94
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare { double, double } @__muldc3(double, double, double, double)

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !95 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca { double, double }, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !101
    #dbg_declare(ptr %2, !99, !DIExpression(), !102)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !101
    #dbg_declare(ptr %3, !100, !DIExpression(), !103)
  store i32 -39, ptr %3, align 4, !dbg !104, !tbaa !69
  br label %5, !dbg !106

5:                                                ; preds = %40, %0
  %6 = load i32, ptr %3, align 4, !dbg !107, !tbaa !69
  %7 = icmp slt i32 %6, 39, !dbg !109
  br i1 %7, label %8, label %43, !dbg !110

8:                                                ; preds = %5
  store i32 -39, ptr %2, align 4, !dbg !111, !tbaa !69
  br label %9, !dbg !114

9:                                                ; preds = %35, %8
  %10 = load i32, ptr %2, align 4, !dbg !115, !tbaa !69
  %11 = icmp slt i32 %10, 39, !dbg !117
  br i1 %11, label %12, label %38, !dbg !118

12:                                               ; preds = %9
  %13 = load i32, ptr %3, align 4, !dbg !119, !tbaa !69
  %14 = sitofp i32 %13 to double, !dbg !119
  %15 = fdiv double %14, 4.000000e+01, !dbg !120
  %16 = fsub double %15, 5.000000e-01, !dbg !121
  %17 = load i32, ptr %2, align 4, !dbg !122, !tbaa !69
  %18 = sitofp i32 %17 to double, !dbg !122
  %19 = fdiv double %18, 4.000000e+01, !dbg !123
  %20 = fmul double %19, 0.000000e+00, !dbg !124
  %21 = fmul double %19, 1.000000e+00, !dbg !124
  %22 = fadd double %16, %20, !dbg !125
  %23 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !126
  %24 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !126
  store double %22, ptr %23, align 8, !dbg !126
  store double %21, ptr %24, align 8, !dbg !126
  %25 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 0, !dbg !126
  %26 = load double, ptr %25, align 8, !dbg !126
  %27 = getelementptr inbounds nuw { double, double }, ptr %4, i32 0, i32 1, !dbg !126
  %28 = load double, ptr %27, align 8, !dbg !126
  %29 = call i32 @loop(double noundef %26, double noundef %28), !dbg !126
  %30 = load i32, ptr @max_i, align 4, !dbg !127, !tbaa !69
  %31 = icmp sgt i32 %29, %30, !dbg !128
  %32 = zext i1 %31 to i64, !dbg !126
  %33 = select i1 %31, ptr @.str, ptr @.str.1, !dbg !126
  %34 = call i32 (ptr, ...) @printf(ptr noundef %33), !dbg !129
  br label %35, !dbg !130

35:                                               ; preds = %12
  %36 = load i32, ptr %2, align 4, !dbg !131, !tbaa !69
  %37 = add nsw i32 %36, 1, !dbg !132
  store i32 %37, ptr %2, align 4, !dbg !133, !tbaa !69
  br label %9, !dbg !134, !llvm.loop !135

38:                                               ; preds = %9
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !138
  br label %40, !dbg !139

40:                                               ; preds = %38
  %41 = load i32, ptr %3, align 4, !dbg !140, !tbaa !69
  %42 = add nsw i32 %41, 1, !dbg !141
  store i32 %42, ptr %3, align 4, !dbg !142, !tbaa !69
  br label %5, !dbg !143, !llvm.loop !144

43:                                               ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !147
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !147
  ret i32 0, !dbg !148
}

declare !dbg !149 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "max_i", scope: !2, file: !3, line: 5, type: !15, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/mandel-2.c", directory: ".", checksumkind: CSK_MD5, checksum: "c9c5d3b06c634da8f7a0aa301e23503f")
!4 = !{!0, !5, !11, !13}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 23, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 16, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 2)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 23, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 24, type: !7, isLocal: true, isDefinition: true)
!15 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "sqr", scope: !3, file: !3, line: 7, type: !28, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30, !30}
!30 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!31 = !{!32}
!32 = !DILocalVariable(name: "x", arg: 1, scope: !27, file: !3, line: 7, type: !30)
!33 = !{!34, !34, i64 0}
!34 = !{!"double", !25, i64 0}
!35 = !DILocation(line: 7, column: 19, scope: !27)
!36 = !DILocation(line: 7, column: 31, scope: !27)
!37 = !DILocation(line: 7, column: 33, scope: !27)
!38 = !DILocation(line: 7, column: 32, scope: !27, atomGroup: 1, atomRank: 2)
!39 = !DILocation(line: 7, column: 24, scope: !27, atomGroup: 1, atomRank: 1)
!40 = distinct !DISubprogram(name: "cnorm2", scope: !3, file: !3, line: 9, type: !41, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !44, keyInstructions: true)
!41 = !DISubroutineType(types: !42)
!42 = !{!30, !43}
!43 = !DIBasicType(name: "complex", size: 128, encoding: DW_ATE_complex_float)
!44 = !{!45}
!45 = !DILocalVariable(name: "z", arg: 1, scope: !40, file: !3, line: 9, type: !43)
!46 = !DILocation(line: 9, column: 30, scope: !40)
!47 = !DILocation(line: 9, column: 52, scope: !40)
!48 = !DILocation(line: 9, column: 42, scope: !40)
!49 = !DILocation(line: 9, column: 68, scope: !40)
!50 = !DILocation(line: 9, column: 58, scope: !40)
!51 = !DILocation(line: 9, column: 56, scope: !40, atomGroup: 1, atomRank: 2)
!52 = !DILocation(line: 9, column: 35, scope: !40, atomGroup: 1, atomRank: 1)
!53 = distinct !DISubprogram(name: "loop", scope: !3, file: !3, line: 11, type: !54, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !56, keyInstructions: true)
!54 = !DISubroutineType(types: !55)
!55 = !{!15, !43}
!56 = !{!57, !58, !59}
!57 = !DILocalVariable(name: "c", arg: 1, scope: !53, file: !3, line: 11, type: !43)
!58 = !DILocalVariable(name: "z", scope: !53, file: !3, line: 12, type: !43)
!59 = !DILocalVariable(name: "i", scope: !53, file: !3, line: 13, type: !15)
!60 = !DILocation(line: 11, column: 25, scope: !53)
!61 = !DILocation(line: 12, column: 5, scope: !53)
!62 = !DILocation(line: 12, column: 20, scope: !53)
!63 = !DILocation(line: 12, column: 22, scope: !53)
!64 = !DILocation(line: 12, column: 22, scope: !53, atomGroup: 1, atomRank: 2)
!65 = !DILocation(line: 12, column: 20, scope: !53, atomGroup: 1, atomRank: 1)
!66 = !DILocation(line: 13, column: 5, scope: !53)
!67 = !DILocation(line: 13, column: 9, scope: !53)
!68 = !DILocation(line: 13, column: 9, scope: !53, atomGroup: 2, atomRank: 1)
!69 = !{!24, !24, i64 0}
!70 = !DILocation(line: 14, column: 5, scope: !53)
!71 = !DILocation(line: 14, column: 19, scope: !53)
!72 = !DILocation(line: 14, column: 12, scope: !53)
!73 = !DILocation(line: 14, column: 22, scope: !53, atomGroup: 3, atomRank: 2)
!74 = !DILocation(line: 14, column: 29, scope: !53, atomGroup: 3, atomRank: 1)
!75 = !DILocation(line: 14, column: 33, scope: !53)
!76 = !DILocation(line: 14, column: 33, scope: !53, atomGroup: 4, atomRank: 2)
!77 = !DILocation(line: 14, column: 33, scope: !53, atomGroup: 4, atomRank: 1)
!78 = !DILocation(line: 14, column: 38, scope: !53)
!79 = !DILocation(line: 14, column: 36, scope: !53)
!80 = !DILocation(line: 0, scope: !53)
!81 = !DILocation(line: 14, column: 5, scope: !53, atomGroup: 5, atomRank: 1)
!82 = !DILocation(line: 15, column: 13, scope: !53)
!83 = !DILocation(line: 15, column: 15, scope: !53)
!84 = !DILocation(line: 15, column: 14, scope: !53)
!85 = !{!"branch_weights", i32 1, i32 1048575}
!86 = !DILocation(line: 15, column: 19, scope: !53)
!87 = !DILocation(line: 15, column: 17, scope: !53, atomGroup: 6, atomRank: 2)
!88 = !DILocation(line: 15, column: 11, scope: !53)
!89 = !DILocation(line: 15, column: 11, scope: !53, atomGroup: 6, atomRank: 1)
!90 = distinct !{!90, !70, !86, !91}
!91 = !{!"llvm.loop.mustprogress"}
!92 = !DILocation(line: 16, column: 12, scope: !53, atomGroup: 8, atomRank: 2)
!93 = !DILocation(line: 17, column: 1, scope: !53)
!94 = !DILocation(line: 16, column: 5, scope: !53, atomGroup: 8, atomRank: 1)
!95 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 19, type: !96, scopeLine: 19, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !98, keyInstructions: true)
!96 = !DISubroutineType(types: !97)
!97 = !{!15}
!98 = !{!99, !100}
!99 = !DILocalVariable(name: "i", scope: !95, file: !3, line: 20, type: !15)
!100 = !DILocalVariable(name: "j", scope: !95, file: !3, line: 20, type: !15)
!101 = !DILocation(line: 20, column: 3, scope: !95)
!102 = !DILocation(line: 20, column: 7, scope: !95)
!103 = !DILocation(line: 20, column: 10, scope: !95)
!104 = !DILocation(line: 21, column: 12, scope: !105, atomGroup: 1, atomRank: 1)
!105 = distinct !DILexicalBlock(scope: !95, file: !3, line: 21, column: 5)
!106 = !DILocation(line: 21, column: 10, scope: !105)
!107 = !DILocation(line: 21, column: 19, scope: !108)
!108 = distinct !DILexicalBlock(scope: !105, file: !3, line: 21, column: 5)
!109 = !DILocation(line: 21, column: 21, scope: !108, atomGroup: 2, atomRank: 1)
!110 = !DILocation(line: 21, column: 5, scope: !105, atomGroup: 3, atomRank: 1)
!111 = !DILocation(line: 22, column: 16, scope: !112, atomGroup: 4, atomRank: 1)
!112 = distinct !DILexicalBlock(scope: !113, file: !3, line: 22, column: 9)
!113 = distinct !DILexicalBlock(scope: !108, file: !3, line: 21, column: 32)
!114 = !DILocation(line: 22, column: 14, scope: !112)
!115 = !DILocation(line: 22, column: 23, scope: !116)
!116 = distinct !DILexicalBlock(scope: !112, file: !3, line: 22, column: 9)
!117 = !DILocation(line: 22, column: 25, scope: !116, atomGroup: 5, atomRank: 1)
!118 = !DILocation(line: 22, column: 9, scope: !112, atomGroup: 6, atomRank: 1)
!119 = !DILocation(line: 23, column: 25, scope: !116)
!120 = !DILocation(line: 23, column: 26, scope: !116)
!121 = !DILocation(line: 23, column: 31, scope: !116)
!122 = !DILocation(line: 23, column: 38, scope: !116)
!123 = !DILocation(line: 23, column: 39, scope: !116)
!124 = !DILocation(line: 23, column: 44, scope: !116)
!125 = !DILocation(line: 23, column: 36, scope: !116)
!126 = !DILocation(line: 23, column: 20, scope: !116)
!127 = !DILocation(line: 23, column: 50, scope: !116)
!128 = !DILocation(line: 23, column: 48, scope: !116)
!129 = !DILocation(line: 23, column: 13, scope: !116)
!130 = !DILocation(line: 23, column: 13, scope: !116, atomGroup: 8, atomRank: 1)
!131 = !DILocation(line: 22, column: 31, scope: !116)
!132 = !DILocation(line: 22, column: 31, scope: !116, atomGroup: 7, atomRank: 2)
!133 = !DILocation(line: 22, column: 31, scope: !116, atomGroup: 7, atomRank: 1)
!134 = !DILocation(line: 22, column: 9, scope: !116)
!135 = distinct !{!135, !136, !137, !91}
!136 = !DILocation(line: 22, column: 9, scope: !112)
!137 = !DILocation(line: 23, column: 67, scope: !112)
!138 = !DILocation(line: 24, column: 9, scope: !113)
!139 = !DILocation(line: 25, column: 5, scope: !113, atomGroup: 10, atomRank: 1)
!140 = !DILocation(line: 21, column: 27, scope: !108)
!141 = !DILocation(line: 21, column: 27, scope: !108, atomGroup: 9, atomRank: 2)
!142 = !DILocation(line: 21, column: 27, scope: !108, atomGroup: 9, atomRank: 1)
!143 = !DILocation(line: 21, column: 5, scope: !108)
!144 = distinct !{!144, !145, !146, !91}
!145 = !DILocation(line: 21, column: 5, scope: !105)
!146 = !DILocation(line: 25, column: 5, scope: !105)
!147 = !DILocation(line: 27, column: 1, scope: !95)
!148 = !DILocation(line: 26, column: 5, scope: !95, atomGroup: 12, atomRank: 1)
!149 = !DISubprogram(name: "printf", scope: !150, file: !150, line: 370, type: !151, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!150 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!151 = !DISubroutineType(types: !152)
!152 = !{!15, !153, null}
!153 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !154)
!154 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !155, size: 64)
!155 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
