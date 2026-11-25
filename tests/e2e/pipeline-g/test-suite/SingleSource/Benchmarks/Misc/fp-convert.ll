; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"Total is %g\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local double @loop(ptr noundef %0, ptr noundef %1, i64 noundef %2) #0 !dbg !23 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca double, align 8
  store ptr %0, ptr %4, align 8, !tbaa !34
    #dbg_declare(ptr %4, !29, !DIExpression(), !37)
  store ptr %1, ptr %5, align 8, !tbaa !34
    #dbg_declare(ptr %5, !30, !DIExpression(), !38)
  store i64 %2, ptr %6, align 8, !tbaa !39
    #dbg_declare(ptr %6, !31, !DIExpression(), !41)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !42
    #dbg_declare(ptr %7, !32, !DIExpression(), !43)
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !44
    #dbg_declare(ptr %8, !33, !DIExpression(), !45)
  store double 0.000000e+00, ptr %8, align 8, !dbg !46, !tbaa !47
  store i64 0, ptr %7, align 8, !dbg !49, !tbaa !39
  br label %9, !dbg !51

9:                                                ; preds = %26, %3
  %10 = load i64, ptr %7, align 8, !dbg !52, !tbaa !39
  %11 = load i64, ptr %6, align 8, !dbg !54, !tbaa !39
  %12 = icmp slt i64 %10, %11, !dbg !55
  br i1 %12, label %13, label %29, !dbg !56

13:                                               ; preds = %9
  %14 = load ptr, ptr %4, align 8, !dbg !57, !tbaa !34
  %15 = load i64, ptr %7, align 8, !dbg !59, !tbaa !39
  %16 = getelementptr inbounds float, ptr %14, i64 %15, !dbg !57
  %17 = load float, ptr %16, align 4, !dbg !57, !tbaa !60
  %18 = fpext float %17 to double, !dbg !62
  %19 = load ptr, ptr %5, align 8, !dbg !63, !tbaa !34
  %20 = load i64, ptr %7, align 8, !dbg !64, !tbaa !39
  %21 = getelementptr inbounds float, ptr %19, i64 %20, !dbg !63
  %22 = load float, ptr %21, align 4, !dbg !63, !tbaa !60
  %23 = fpext float %22 to double, !dbg !65
  %24 = load double, ptr %8, align 8, !dbg !66, !tbaa !47
  %25 = call double @llvm.fmuladd.f64(double %18, double %23, double %24), !dbg !67
  store double %25, ptr %8, align 8, !dbg !68, !tbaa !47
  br label %26, !dbg !69

26:                                               ; preds = %13
  %27 = load i64, ptr %7, align 8, !dbg !70, !tbaa !39
  %28 = add nsw i64 %27, 1, !dbg !71
  store i64 %28, ptr %7, align 8, !dbg !72, !tbaa !39
  br label %9, !dbg !73, !llvm.loop !74

29:                                               ; preds = %9
  %30 = load double, ptr %8, align 8, !dbg !78, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !79
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !79
  ret double %30, !dbg !80
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !81 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca [2048 x float], align 16
  %9 = alloca [2048 x float], align 16
  %10 = alloca double, align 8
  %11 = alloca float, align 4
  %12 = alloca float, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !100
    #dbg_declare(ptr %4, !88, !DIExpression(), !101)
  store ptr %1, ptr %5, align 8, !tbaa !102
    #dbg_declare(ptr %5, !89, !DIExpression(), !105)
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !106
    #dbg_declare(ptr %6, !90, !DIExpression(), !107)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !106
    #dbg_declare(ptr %7, !91, !DIExpression(), !108)
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !109
    #dbg_declare(ptr %8, !92, !DIExpression(), !110)
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !111
    #dbg_declare(ptr %9, !96, !DIExpression(), !112)
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !113
    #dbg_declare(ptr %10, !97, !DIExpression(), !114)
  store double 0.000000e+00, ptr %10, align 8, !dbg !115, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !116
    #dbg_declare(ptr %11, !98, !DIExpression(), !117)
  store float 0.000000e+00, ptr %11, align 4, !dbg !118, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %12) #4, !dbg !119
    #dbg_declare(ptr %12, !99, !DIExpression(), !120)
  store float 1.000000e+00, ptr %12, align 4, !dbg !121, !tbaa !60
  store i32 0, ptr %6, align 4, !dbg !122, !tbaa !100
  br label %13, !dbg !124

13:                                               ; preds = %54, %2
  %14 = load i32, ptr %6, align 4, !dbg !125, !tbaa !100
  %15 = icmp slt i32 %14, 500000, !dbg !127
  br i1 %15, label %16, label %57, !dbg !128

16:                                               ; preds = %13
  %17 = load i32, ptr %6, align 4, !dbg !129, !tbaa !100
  %18 = srem i32 %17, 10, !dbg !132
  %19 = icmp ne i32 %18, 0, !dbg !133
  br i1 %19, label %20, label %21, !dbg !134

20:                                               ; preds = %16
  store float 0.000000e+00, ptr %11, align 4, !dbg !135, !tbaa !60
  store float 1.000000e+00, ptr %12, align 4, !dbg !137, !tbaa !60
  br label %26, !dbg !138

21:                                               ; preds = %16
  %22 = load float, ptr %11, align 4, !dbg !139, !tbaa !60
  %23 = fadd float %22, 1.000000e-01, !dbg !141
  store float %23, ptr %11, align 4, !dbg !142, !tbaa !60
  %24 = load float, ptr %12, align 4, !dbg !143, !tbaa !60
  %25 = fadd float %24, 2.000000e-01, !dbg !144
  store float %25, ptr %12, align 4, !dbg !145, !tbaa !60
  br label %26

26:                                               ; preds = %21, %20
  store i32 0, ptr %7, align 4, !dbg !146, !tbaa !100
  br label %27, !dbg !148

27:                                               ; preds = %45, %26
  %28 = load i32, ptr %7, align 4, !dbg !149, !tbaa !100
  %29 = icmp slt i32 %28, 2048, !dbg !151
  br i1 %29, label %30, label %48, !dbg !152

30:                                               ; preds = %27
  %31 = load float, ptr %11, align 4, !dbg !153, !tbaa !60
  %32 = load i32, ptr %7, align 4, !dbg !155, !tbaa !100
  %33 = sitofp i32 %32 to float, !dbg !156
  %34 = fadd float %31, %33, !dbg !157
  %35 = load i32, ptr %7, align 4, !dbg !158, !tbaa !100
  %36 = sext i32 %35 to i64, !dbg !159
  %37 = getelementptr inbounds [2048 x float], ptr %8, i64 0, i64 %36, !dbg !159
  store float %34, ptr %37, align 4, !dbg !160, !tbaa !60
  %38 = load float, ptr %12, align 4, !dbg !161, !tbaa !60
  %39 = load i32, ptr %7, align 4, !dbg !162, !tbaa !100
  %40 = sitofp i32 %39 to float, !dbg !163
  %41 = fadd float %38, %40, !dbg !164
  %42 = load i32, ptr %7, align 4, !dbg !165, !tbaa !100
  %43 = sext i32 %42 to i64, !dbg !166
  %44 = getelementptr inbounds [2048 x float], ptr %9, i64 0, i64 %43, !dbg !166
  store float %41, ptr %44, align 4, !dbg !167, !tbaa !60
  br label %45, !dbg !168

45:                                               ; preds = %30
  %46 = load i32, ptr %7, align 4, !dbg !169, !tbaa !100
  %47 = add nsw i32 %46, 1, !dbg !170
  store i32 %47, ptr %7, align 4, !dbg !171, !tbaa !100
  br label %27, !dbg !172, !llvm.loop !173

48:                                               ; preds = %27
  %49 = getelementptr inbounds [2048 x float], ptr %8, i64 0, i64 0, !dbg !176
  %50 = getelementptr inbounds [2048 x float], ptr %9, i64 0, i64 0, !dbg !177
  %51 = call double @loop(ptr noundef %49, ptr noundef %50, i64 noundef 2048), !dbg !178
  %52 = load double, ptr %10, align 8, !dbg !179, !tbaa !47
  %53 = fadd double %52, %51, !dbg !180
  store double %53, ptr %10, align 8, !dbg !181, !tbaa !47
  br label %54, !dbg !182

54:                                               ; preds = %48
  %55 = load i32, ptr %6, align 4, !dbg !183, !tbaa !100
  %56 = add nsw i32 %55, 1, !dbg !184
  store i32 %56, ptr %6, align 4, !dbg !185, !tbaa !100
  br label %13, !dbg !186, !llvm.loop !187

57:                                               ; preds = %13
  %58 = load double, ptr %10, align 8, !dbg !190, !tbaa !47
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %58), !dbg !191
  call void @llvm.lifetime.end.p0(ptr %12) #4, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !192
  ret i32 0, !dbg !193
}

declare !dbg !194 i32 @printf(ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!12, !13, !14, !15, !16}
!llvm.ident = !{!17}
!llvm.errno.tbaa = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 42, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fp-convert.c", directory: ".", checksumkind: CSK_MD5, checksum: "93d23dbab67005c142094c988bd9c9c6")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !11, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10}
!9 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!10 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!11 = !{!0}
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = !{!19, !20, i64 0}
!19 = !{!"__libc_errno", !20, i64 0}
!20 = !{!"int", !21, i64 0}
!21 = !{!"omnipotent char", !22, i64 0}
!22 = !{!"Simple C/C++ TBAA"}
!23 = distinct !DISubprogram(name: "loop", scope: !2, file: !2, line: 4, type: !24, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !28, keyInstructions: true)
!24 = !DISubroutineType(types: !25)
!25 = !{!9, !26, !26, !27}
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!27 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!28 = !{!29, !30, !31, !32, !33}
!29 = !DILocalVariable(name: "x", arg: 1, scope: !23, file: !2, line: 4, type: !26)
!30 = !DILocalVariable(name: "y", arg: 2, scope: !23, file: !2, line: 4, type: !26)
!31 = !DILocalVariable(name: "length", arg: 3, scope: !23, file: !2, line: 4, type: !27)
!32 = !DILocalVariable(name: "i", scope: !23, file: !2, line: 5, type: !27)
!33 = !DILocalVariable(name: "accumulator", scope: !23, file: !2, line: 6, type: !9)
!34 = !{!35, !35, i64 0}
!35 = !{!"p1 float", !36, i64 0}
!36 = !{!"any pointer", !21, i64 0}
!37 = !DILocation(line: 4, column: 20, scope: !23)
!38 = !DILocation(line: 4, column: 30, scope: !23)
!39 = !{!40, !40, i64 0}
!40 = !{!"long", !21, i64 0}
!41 = !DILocation(line: 4, column: 38, scope: !23)
!42 = !DILocation(line: 5, column: 3, scope: !23)
!43 = !DILocation(line: 5, column: 8, scope: !23)
!44 = !DILocation(line: 6, column: 3, scope: !23)
!45 = !DILocation(line: 6, column: 10, scope: !23)
!46 = !DILocation(line: 6, column: 10, scope: !23, atomGroup: 1, atomRank: 1)
!47 = !{!48, !48, i64 0}
!48 = !{!"double", !21, i64 0}
!49 = !DILocation(line: 7, column: 9, scope: !50, atomGroup: 2, atomRank: 1)
!50 = distinct !DILexicalBlock(scope: !23, file: !2, line: 7, column: 3)
!51 = !DILocation(line: 7, column: 8, scope: !50)
!52 = !DILocation(line: 7, column: 13, scope: !53)
!53 = distinct !DILexicalBlock(scope: !50, file: !2, line: 7, column: 3)
!54 = !DILocation(line: 7, column: 15, scope: !53)
!55 = !DILocation(line: 7, column: 14, scope: !53, atomGroup: 3, atomRank: 1)
!56 = !DILocation(line: 7, column: 3, scope: !50, atomGroup: 4, atomRank: 1)
!57 = !DILocation(line: 8, column: 28, scope: !58)
!58 = distinct !DILexicalBlock(scope: !53, file: !2, line: 7, column: 28)
!59 = !DILocation(line: 8, column: 30, scope: !58)
!60 = !{!61, !61, i64 0}
!61 = !{!"float", !21, i64 0}
!62 = !DILocation(line: 8, column: 20, scope: !58)
!63 = !DILocation(line: 8, column: 43, scope: !58)
!64 = !DILocation(line: 8, column: 45, scope: !58)
!65 = !DILocation(line: 8, column: 35, scope: !58)
!66 = !DILocation(line: 8, column: 17, scope: !58)
!67 = !DILocation(line: 8, column: 17, scope: !58, atomGroup: 5, atomRank: 2)
!68 = !DILocation(line: 8, column: 17, scope: !58, atomGroup: 5, atomRank: 1)
!69 = !DILocation(line: 9, column: 3, scope: !58, atomGroup: 7, atomRank: 1)
!70 = !DILocation(line: 7, column: 23, scope: !53)
!71 = !DILocation(line: 7, column: 23, scope: !53, atomGroup: 6, atomRank: 2)
!72 = !DILocation(line: 7, column: 23, scope: !53, atomGroup: 6, atomRank: 1)
!73 = !DILocation(line: 7, column: 3, scope: !53)
!74 = distinct !{!74, !75, !76, !77}
!75 = !DILocation(line: 7, column: 3, scope: !50)
!76 = !DILocation(line: 9, column: 3, scope: !50)
!77 = !{!"llvm.loop.mustprogress"}
!78 = !DILocation(line: 10, column: 10, scope: !23, atomGroup: 9, atomRank: 2)
!79 = !DILocation(line: 11, column: 1, scope: !23)
!80 = !DILocation(line: 10, column: 3, scope: !23, atomGroup: 9, atomRank: 1)
!81 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !82, scopeLine: 19, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !87, keyInstructions: true)
!82 = !DISubroutineType(types: !83)
!83 = !{!84, !84, !85}
!84 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!85 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !86, size: 64)
!86 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!87 = !{!88, !89, !90, !91, !92, !96, !97, !98, !99}
!88 = !DILocalVariable(name: "argc", arg: 1, scope: !81, file: !2, line: 19, type: !84)
!89 = !DILocalVariable(name: "argv", arg: 2, scope: !81, file: !2, line: 19, type: !85)
!90 = !DILocalVariable(name: "i", scope: !81, file: !2, line: 20, type: !84)
!91 = !DILocalVariable(name: "j", scope: !81, file: !2, line: 20, type: !84)
!92 = !DILocalVariable(name: "x", scope: !81, file: !2, line: 21, type: !93)
!93 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 65536, elements: !94)
!94 = !{!95}
!95 = !DISubrange(count: 2048)
!96 = !DILocalVariable(name: "y", scope: !81, file: !2, line: 22, type: !93)
!97 = !DILocalVariable(name: "total", scope: !81, file: !2, line: 23, type: !9)
!98 = !DILocalVariable(name: "a", scope: !81, file: !2, line: 24, type: !10)
!99 = !DILocalVariable(name: "b", scope: !81, file: !2, line: 25, type: !10)
!100 = !{!20, !20, i64 0}
!101 = !DILocation(line: 19, column: 14, scope: !81)
!102 = !{!103, !103, i64 0}
!103 = !{!"p2 omnipotent char", !104, i64 0}
!104 = !{!"any p2 pointer", !36, i64 0}
!105 = !DILocation(line: 19, column: 26, scope: !81)
!106 = !DILocation(line: 20, column: 3, scope: !81)
!107 = !DILocation(line: 20, column: 7, scope: !81)
!108 = !DILocation(line: 20, column: 10, scope: !81)
!109 = !DILocation(line: 21, column: 3, scope: !81)
!110 = !DILocation(line: 21, column: 9, scope: !81)
!111 = !DILocation(line: 22, column: 3, scope: !81)
!112 = !DILocation(line: 22, column: 9, scope: !81)
!113 = !DILocation(line: 23, column: 3, scope: !81)
!114 = !DILocation(line: 23, column: 10, scope: !81)
!115 = !DILocation(line: 23, column: 10, scope: !81, atomGroup: 1, atomRank: 1)
!116 = !DILocation(line: 24, column: 3, scope: !81)
!117 = !DILocation(line: 24, column: 9, scope: !81)
!118 = !DILocation(line: 24, column: 9, scope: !81, atomGroup: 2, atomRank: 1)
!119 = !DILocation(line: 25, column: 3, scope: !81)
!120 = !DILocation(line: 25, column: 9, scope: !81)
!121 = !DILocation(line: 25, column: 9, scope: !81, atomGroup: 3, atomRank: 1)
!122 = !DILocation(line: 27, column: 9, scope: !123, atomGroup: 4, atomRank: 1)
!123 = distinct !DILexicalBlock(scope: !81, file: !2, line: 27, column: 3)
!124 = !DILocation(line: 27, column: 8, scope: !123)
!125 = !DILocation(line: 27, column: 13, scope: !126)
!126 = distinct !DILexicalBlock(scope: !123, file: !2, line: 27, column: 3)
!127 = !DILocation(line: 27, column: 14, scope: !126, atomGroup: 5, atomRank: 1)
!128 = !DILocation(line: 27, column: 3, scope: !123, atomGroup: 6, atomRank: 1)
!129 = !DILocation(line: 28, column: 9, scope: !130)
!130 = distinct !DILexicalBlock(scope: !131, file: !2, line: 28, column: 9)
!131 = distinct !DILexicalBlock(scope: !126, file: !2, line: 27, column: 27)
!132 = !DILocation(line: 28, column: 11, scope: !130)
!133 = !DILocation(line: 28, column: 11, scope: !130, atomGroup: 7, atomRank: 2)
!134 = !DILocation(line: 28, column: 11, scope: !130, atomGroup: 7, atomRank: 1)
!135 = !DILocation(line: 29, column: 9, scope: !136, atomGroup: 8, atomRank: 1)
!136 = distinct !DILexicalBlock(scope: !130, file: !2, line: 28, column: 17)
!137 = !DILocation(line: 30, column: 9, scope: !136, atomGroup: 9, atomRank: 1)
!138 = !DILocation(line: 31, column: 5, scope: !136)
!139 = !DILocation(line: 32, column: 9, scope: !140)
!140 = distinct !DILexicalBlock(scope: !130, file: !2, line: 31, column: 12)
!141 = !DILocation(line: 32, column: 9, scope: !140, atomGroup: 10, atomRank: 2)
!142 = !DILocation(line: 32, column: 9, scope: !140, atomGroup: 10, atomRank: 1)
!143 = !DILocation(line: 33, column: 9, scope: !140)
!144 = !DILocation(line: 33, column: 9, scope: !140, atomGroup: 11, atomRank: 2)
!145 = !DILocation(line: 33, column: 9, scope: !140, atomGroup: 11, atomRank: 1)
!146 = !DILocation(line: 35, column: 11, scope: !147, atomGroup: 12, atomRank: 1)
!147 = distinct !DILexicalBlock(scope: !131, file: !2, line: 35, column: 5)
!148 = !DILocation(line: 35, column: 10, scope: !147)
!149 = !DILocation(line: 35, column: 15, scope: !150)
!150 = distinct !DILexicalBlock(scope: !147, file: !2, line: 35, column: 5)
!151 = !DILocation(line: 35, column: 16, scope: !150, atomGroup: 13, atomRank: 1)
!152 = !DILocation(line: 35, column: 5, scope: !147, atomGroup: 14, atomRank: 1)
!153 = !DILocation(line: 36, column: 14, scope: !154)
!154 = distinct !DILexicalBlock(scope: !150, file: !2, line: 35, column: 28)
!155 = !DILocation(line: 36, column: 25, scope: !154)
!156 = !DILocation(line: 36, column: 18, scope: !154)
!157 = !DILocation(line: 36, column: 16, scope: !154, atomGroup: 15, atomRank: 2)
!158 = !DILocation(line: 36, column: 9, scope: !154)
!159 = !DILocation(line: 36, column: 7, scope: !154)
!160 = !DILocation(line: 36, column: 12, scope: !154, atomGroup: 15, atomRank: 1)
!161 = !DILocation(line: 37, column: 14, scope: !154)
!162 = !DILocation(line: 37, column: 25, scope: !154)
!163 = !DILocation(line: 37, column: 18, scope: !154)
!164 = !DILocation(line: 37, column: 16, scope: !154, atomGroup: 16, atomRank: 2)
!165 = !DILocation(line: 37, column: 9, scope: !154)
!166 = !DILocation(line: 37, column: 7, scope: !154)
!167 = !DILocation(line: 37, column: 12, scope: !154, atomGroup: 16, atomRank: 1)
!168 = !DILocation(line: 38, column: 5, scope: !154, atomGroup: 18, atomRank: 1)
!169 = !DILocation(line: 35, column: 23, scope: !150)
!170 = !DILocation(line: 35, column: 23, scope: !150, atomGroup: 17, atomRank: 2)
!171 = !DILocation(line: 35, column: 23, scope: !150, atomGroup: 17, atomRank: 1)
!172 = !DILocation(line: 35, column: 5, scope: !150)
!173 = distinct !{!173, !174, !175, !77}
!174 = !DILocation(line: 35, column: 5, scope: !147)
!175 = !DILocation(line: 38, column: 5, scope: !147)
!176 = !DILocation(line: 39, column: 19, scope: !131)
!177 = !DILocation(line: 39, column: 22, scope: !131)
!178 = !DILocation(line: 39, column: 14, scope: !131)
!179 = !DILocation(line: 39, column: 11, scope: !131)
!180 = !DILocation(line: 39, column: 11, scope: !131, atomGroup: 19, atomRank: 2)
!181 = !DILocation(line: 39, column: 11, scope: !131, atomGroup: 19, atomRank: 1)
!182 = !DILocation(line: 40, column: 3, scope: !131, atomGroup: 21, atomRank: 1)
!183 = !DILocation(line: 27, column: 22, scope: !126)
!184 = !DILocation(line: 27, column: 22, scope: !126, atomGroup: 20, atomRank: 2)
!185 = !DILocation(line: 27, column: 22, scope: !126, atomGroup: 20, atomRank: 1)
!186 = !DILocation(line: 27, column: 3, scope: !126)
!187 = distinct !{!187, !188, !189, !77}
!188 = !DILocation(line: 27, column: 3, scope: !123)
!189 = !DILocation(line: 40, column: 3, scope: !123)
!190 = !DILocation(line: 42, column: 27, scope: !81)
!191 = !DILocation(line: 42, column: 3, scope: !81)
!192 = !DILocation(line: 45, column: 1, scope: !81)
!193 = !DILocation(line: 44, column: 3, scope: !81, atomGroup: 23, atomRank: 1)
!194 = !DISubprogram(name: "printf", scope: !195, file: !195, line: 370, type: !196, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!195 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!196 = !DISubroutineType(types: !197)
!197 = !{!84, !198, null}
!198 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !199)
!199 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !200, size: 64)
!200 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
