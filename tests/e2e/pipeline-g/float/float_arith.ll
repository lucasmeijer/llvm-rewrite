; @source: tests/e2e/src/float/float_arith.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/float_arith.c'
source_filename = "tests/e2e/src/float/float_arith.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%.6f %.6f %.6f %.6f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"%.6e %.6e %.17g\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [6 x i8] c"%.7f\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [12 x i8] c"%.17g %.6f\0A\00", align 1, !dbg !17

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !52
    #dbg_declare(ptr %2, !40, !DIExpression(), !53)
  store float 1.250000e+00, ptr %2, align 4, !dbg !54, !tbaa !55
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !52
    #dbg_declare(ptr %3, !42, !DIExpression(), !57)
  store float -3.500000e+00, ptr %3, align 4, !dbg !58, !tbaa !55
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !59
    #dbg_declare(ptr %4, !43, !DIExpression(), !60)
  store double 1.000000e+100, ptr %4, align 8, !dbg !61, !tbaa !62
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !59
    #dbg_declare(ptr %5, !45, !DIExpression(), !64)
  store double 3.000000e+00, ptr %5, align 8, !dbg !65, !tbaa !62
  %10 = load float, ptr %2, align 4, !dbg !66, !tbaa !55
  %11 = load float, ptr %3, align 4, !dbg !67, !tbaa !55
  %12 = fadd float %10, %11, !dbg !68
  %13 = fpext float %12 to double, !dbg !66
  %14 = load float, ptr %2, align 4, !dbg !69, !tbaa !55
  %15 = load float, ptr %3, align 4, !dbg !70, !tbaa !55
  %16 = fsub float %14, %15, !dbg !71
  %17 = fpext float %16 to double, !dbg !69
  %18 = load float, ptr %2, align 4, !dbg !72, !tbaa !55
  %19 = load float, ptr %3, align 4, !dbg !73, !tbaa !55
  %20 = fmul float %18, %19, !dbg !74
  %21 = fpext float %20 to double, !dbg !72
  %22 = load float, ptr %2, align 4, !dbg !75, !tbaa !55
  %23 = load float, ptr %3, align 4, !dbg !76, !tbaa !55
  %24 = fdiv float %22, %23, !dbg !77
  %25 = fpext float %24 to double, !dbg !75
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %13, double noundef %17, double noundef %21, double noundef %25), !dbg !78
  %27 = load double, ptr %4, align 8, !dbg !79, !tbaa !62
  %28 = load double, ptr %5, align 8, !dbg !80, !tbaa !62
  %29 = fmul double %27, %28, !dbg !81
  %30 = load double, ptr %4, align 8, !dbg !82, !tbaa !62
  %31 = load double, ptr %5, align 8, !dbg !83, !tbaa !62
  %32 = fdiv double %30, %31, !dbg !84
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %29, double noundef %32, double noundef f0x3FD5555555555555), !dbg !85
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !86
    #dbg_declare(ptr %6, !46, !DIExpression(), !87)
  store float 0.000000e+00, ptr %6, align 4, !dbg !88, !tbaa !55
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !89
    #dbg_declare(ptr %7, !47, !DIExpression(), !90)
  store i32 1, ptr %7, align 4, !dbg !91, !tbaa !92
  br label %34, !dbg !89

34:                                               ; preds = %44, %0
  %35 = load i32, ptr %7, align 4, !dbg !93, !tbaa !92
  %36 = icmp sle i32 %35, 100, !dbg !95
  br i1 %36, label %38, label %37, !dbg !96

37:                                               ; preds = %34
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !97
  br label %47

38:                                               ; preds = %34
  %39 = load i32, ptr %7, align 4, !dbg !98, !tbaa !92
  %40 = sitofp i32 %39 to float, !dbg !98
  %41 = fdiv float 1.000000e+00, %40, !dbg !99
  %42 = load float, ptr %6, align 4, !dbg !100, !tbaa !55
  %43 = fadd float %42, %41, !dbg !101
  store float %43, ptr %6, align 4, !dbg !102, !tbaa !55
  br label %44, !dbg !103

44:                                               ; preds = %38
  %45 = load i32, ptr %7, align 4, !dbg !104, !tbaa !92
  %46 = add nsw i32 %45, 1, !dbg !105
  store i32 %46, ptr %7, align 4, !dbg !106, !tbaa !92
  br label %34, !dbg !97, !llvm.loop !107

47:                                               ; preds = %37
  %48 = load float, ptr %6, align 4, !dbg !111, !tbaa !55
  %49 = fpext float %48 to double, !dbg !111
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %49), !dbg !112
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !113
    #dbg_declare(ptr %8, !49, !DIExpression(), !114)
  store double 2.000000e+00, ptr %8, align 8, !dbg !115, !tbaa !62
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !116
    #dbg_declare(ptr %9, !50, !DIExpression(), !117)
  store i32 0, ptr %9, align 4, !dbg !118, !tbaa !92
  br label %51, !dbg !116

51:                                               ; preds = %61, %47
  %52 = load i32, ptr %9, align 4, !dbg !119, !tbaa !92
  %53 = icmp slt i32 %52, 6, !dbg !121
  br i1 %53, label %55, label %54, !dbg !122

54:                                               ; preds = %51
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !123
  br label %64

55:                                               ; preds = %51
  %56 = load double, ptr %8, align 8, !dbg !124, !tbaa !62
  %57 = load double, ptr %8, align 8, !dbg !125, !tbaa !62
  %58 = fdiv double 2.000000e+00, %57, !dbg !126
  %59 = fadd double %56, %58, !dbg !127
  %60 = fdiv double %59, 2.000000e+00, !dbg !128
  store double %60, ptr %8, align 8, !dbg !129, !tbaa !62
  br label %61, !dbg !130

61:                                               ; preds = %55
  %62 = load i32, ptr %9, align 4, !dbg !131, !tbaa !92
  %63 = add nsw i32 %62, 1, !dbg !132
  store i32 %63, ptr %9, align 4, !dbg !133, !tbaa !92
  br label %51, !dbg !123, !llvm.loop !134

64:                                               ; preds = %54
  %65 = load double, ptr %8, align 8, !dbg !137, !tbaa !62
  %66 = load float, ptr %2, align 4, !dbg !138, !tbaa !55
  %67 = fneg float %66, !dbg !139
  %68 = fpext float %67 to double, !dbg !139
  %69 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %65, double noundef %68), !dbg !140
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !141
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !141
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !141
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !141
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !141
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !141
  ret i32 0, !dbg !142
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !143 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!24, !25, !26, !27, !28}
!llvm.ident = !{!29}
!llvm.errno.tbaa = !{!30}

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
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !23, splitDebugInlining: false, nameTableKind: None)
!23 = !{!0, !7, !12, !17}
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"__libc_errno", !32, i64 0}
!32 = !{!"int", !33, i64 0}
!33 = !{!"omnipotent char", !34, i64 0}
!34 = !{!"Simple C/C++ TBAA"}
!35 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !36, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !39, keyInstructions: true)
!36 = !DISubroutineType(types: !37)
!37 = !{!38}
!38 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!39 = !{!40, !42, !43, !45, !46, !47, !49, !50}
!40 = !DILocalVariable(name: "a", scope: !35, file: !2, line: 3, type: !41)
!41 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!42 = !DILocalVariable(name: "b", scope: !35, file: !2, line: 3, type: !41)
!43 = !DILocalVariable(name: "c", scope: !35, file: !2, line: 4, type: !44)
!44 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!45 = !DILocalVariable(name: "d", scope: !35, file: !2, line: 4, type: !44)
!46 = !DILocalVariable(name: "acc", scope: !35, file: !2, line: 7, type: !41)
!47 = !DILocalVariable(name: "i", scope: !48, file: !2, line: 8, type: !38)
!48 = distinct !DILexicalBlock(scope: !35, file: !2, line: 8, column: 3)
!49 = !DILocalVariable(name: "x", scope: !35, file: !2, line: 10, type: !44)
!50 = !DILocalVariable(name: "i", scope: !51, file: !2, line: 11, type: !38)
!51 = distinct !DILexicalBlock(scope: !35, file: !2, line: 11, column: 3)
!52 = !DILocation(line: 3, column: 3, scope: !35)
!53 = !DILocation(line: 3, column: 9, scope: !35)
!54 = !DILocation(line: 3, column: 9, scope: !35, atomGroup: 1, atomRank: 1)
!55 = !{!56, !56, i64 0}
!56 = !{!"float", !33, i64 0}
!57 = !DILocation(line: 3, column: 20, scope: !35)
!58 = !DILocation(line: 3, column: 20, scope: !35, atomGroup: 2, atomRank: 1)
!59 = !DILocation(line: 4, column: 3, scope: !35)
!60 = !DILocation(line: 4, column: 10, scope: !35)
!61 = !DILocation(line: 4, column: 10, scope: !35, atomGroup: 3, atomRank: 1)
!62 = !{!63, !63, i64 0}
!63 = !{!"double", !33, i64 0}
!64 = !DILocation(line: 4, column: 21, scope: !35)
!65 = !DILocation(line: 4, column: 21, scope: !35, atomGroup: 4, atomRank: 1)
!66 = !DILocation(line: 5, column: 35, scope: !35)
!67 = !DILocation(line: 5, column: 39, scope: !35)
!68 = !DILocation(line: 5, column: 37, scope: !35)
!69 = !DILocation(line: 5, column: 42, scope: !35)
!70 = !DILocation(line: 5, column: 46, scope: !35)
!71 = !DILocation(line: 5, column: 44, scope: !35)
!72 = !DILocation(line: 5, column: 49, scope: !35)
!73 = !DILocation(line: 5, column: 53, scope: !35)
!74 = !DILocation(line: 5, column: 51, scope: !35)
!75 = !DILocation(line: 5, column: 56, scope: !35)
!76 = !DILocation(line: 5, column: 60, scope: !35)
!77 = !DILocation(line: 5, column: 58, scope: !35)
!78 = !DILocation(line: 5, column: 3, scope: !35)
!79 = !DILocation(line: 6, column: 31, scope: !35)
!80 = !DILocation(line: 6, column: 35, scope: !35)
!81 = !DILocation(line: 6, column: 33, scope: !35)
!82 = !DILocation(line: 6, column: 38, scope: !35)
!83 = !DILocation(line: 6, column: 42, scope: !35)
!84 = !DILocation(line: 6, column: 40, scope: !35)
!85 = !DILocation(line: 6, column: 3, scope: !35)
!86 = !DILocation(line: 7, column: 3, scope: !35)
!87 = !DILocation(line: 7, column: 9, scope: !35)
!88 = !DILocation(line: 7, column: 9, scope: !35, atomGroup: 5, atomRank: 1)
!89 = !DILocation(line: 8, column: 8, scope: !48)
!90 = !DILocation(line: 8, column: 12, scope: !48)
!91 = !DILocation(line: 8, column: 12, scope: !48, atomGroup: 6, atomRank: 1)
!92 = !{!32, !32, i64 0}
!93 = !DILocation(line: 8, column: 19, scope: !94)
!94 = distinct !DILexicalBlock(scope: !48, file: !2, line: 8, column: 3)
!95 = !DILocation(line: 8, column: 21, scope: !94, atomGroup: 7, atomRank: 1)
!96 = !DILocation(line: 8, column: 3, scope: !48, atomGroup: 8, atomRank: 1)
!97 = !DILocation(line: 8, column: 3, scope: !94)
!98 = !DILocation(line: 8, column: 48, scope: !94)
!99 = !DILocation(line: 8, column: 46, scope: !94)
!100 = !DILocation(line: 8, column: 38, scope: !94)
!101 = !DILocation(line: 8, column: 38, scope: !94, atomGroup: 9, atomRank: 2)
!102 = !DILocation(line: 8, column: 38, scope: !94, atomGroup: 9, atomRank: 1)
!103 = !DILocation(line: 8, column: 34, scope: !94, atomGroup: 11, atomRank: 1)
!104 = !DILocation(line: 8, column: 30, scope: !94)
!105 = !DILocation(line: 8, column: 30, scope: !94, atomGroup: 10, atomRank: 2)
!106 = !DILocation(line: 8, column: 30, scope: !94, atomGroup: 10, atomRank: 1)
!107 = distinct !{!107, !108, !109, !110}
!108 = !DILocation(line: 8, column: 3, scope: !48)
!109 = !DILocation(line: 8, column: 48, scope: !48)
!110 = !{!"llvm.loop.mustprogress"}
!111 = !DILocation(line: 9, column: 20, scope: !35)
!112 = !DILocation(line: 9, column: 3, scope: !35)
!113 = !DILocation(line: 10, column: 3, scope: !35)
!114 = !DILocation(line: 10, column: 10, scope: !35)
!115 = !DILocation(line: 10, column: 10, scope: !35, atomGroup: 12, atomRank: 1)
!116 = !DILocation(line: 11, column: 8, scope: !51)
!117 = !DILocation(line: 11, column: 12, scope: !51)
!118 = !DILocation(line: 11, column: 12, scope: !51, atomGroup: 13, atomRank: 1)
!119 = !DILocation(line: 11, column: 19, scope: !120)
!120 = distinct !DILexicalBlock(scope: !51, file: !2, line: 11, column: 3)
!121 = !DILocation(line: 11, column: 21, scope: !120, atomGroup: 14, atomRank: 1)
!122 = !DILocation(line: 11, column: 3, scope: !51, atomGroup: 15, atomRank: 1)
!123 = !DILocation(line: 11, column: 3, scope: !120)
!124 = !DILocation(line: 11, column: 36, scope: !120)
!125 = !DILocation(line: 11, column: 46, scope: !120)
!126 = !DILocation(line: 11, column: 44, scope: !120)
!127 = !DILocation(line: 11, column: 38, scope: !120)
!128 = !DILocation(line: 11, column: 49, scope: !120, atomGroup: 16, atomRank: 2)
!129 = !DILocation(line: 11, column: 33, scope: !120, atomGroup: 16, atomRank: 1)
!130 = !DILocation(line: 11, column: 31, scope: !120, atomGroup: 18, atomRank: 1)
!131 = !DILocation(line: 11, column: 27, scope: !120)
!132 = !DILocation(line: 11, column: 27, scope: !120, atomGroup: 17, atomRank: 2)
!133 = !DILocation(line: 11, column: 27, scope: !120, atomGroup: 17, atomRank: 1)
!134 = distinct !{!134, !135, !136, !110}
!135 = !DILocation(line: 11, column: 3, scope: !51)
!136 = !DILocation(line: 11, column: 51, scope: !51)
!137 = !DILocation(line: 12, column: 26, scope: !35)
!138 = !DILocation(line: 12, column: 30, scope: !35)
!139 = !DILocation(line: 12, column: 29, scope: !35)
!140 = !DILocation(line: 12, column: 3, scope: !35)
!141 = !DILocation(line: 14, column: 1, scope: !35)
!142 = !DILocation(line: 13, column: 3, scope: !35, atomGroup: 20, atomRank: 1)
!143 = !DISubprogram(name: "printf", scope: !144, file: !144, line: 370, type: !145, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!144 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!145 = !DISubroutineType(types: !146)
!146 = !{!38, !147, null}
!147 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !148)
!148 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !149, size: 64)
!149 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
