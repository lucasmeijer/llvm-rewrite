; @source: tests/e2e/src/misc/vectors.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/vectors.c'
source_filename = "tests/e2e/src/misc/vectors.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [21 x i8] c"%.3f %.3f %.3f %.3f\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [11 x i8] c"%.3f %.3f\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !30 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !54
    #dbg_declare(ptr %2, !35, !DIExpression(), !55)
  store <4 x i32> <i32 1, i32 2, i32 3, i32 4>, ptr %2, align 16, !dbg !56, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !54
    #dbg_declare(ptr %3, !40, !DIExpression(), !58)
  store <4 x i32> <i32 10, i32 20, i32 30, i32 40>, ptr %3, align 16, !dbg !59, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !60
    #dbg_declare(ptr %4, !41, !DIExpression(), !61)
  %10 = load <4 x i32>, ptr %2, align 16, !dbg !62, !tbaa !57
  %11 = load <4 x i32>, ptr %3, align 16, !dbg !63, !tbaa !57
  %12 = mul <4 x i32> %10, %11, !dbg !64
  %13 = load <4 x i32>, ptr %3, align 16, !dbg !65, !tbaa !57
  %14 = ashr <4 x i32> %13, splat (i32 1), !dbg !66
  %15 = add <4 x i32> %12, %14, !dbg !67
  %16 = load <4 x i32>, ptr %2, align 16, !dbg !68, !tbaa !57
  %17 = and <4 x i32> %16, splat (i32 1), !dbg !69
  %18 = sub <4 x i32> %15, %17, !dbg !70
  store <4 x i32> %18, ptr %4, align 16, !dbg !71, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !72
    #dbg_declare(ptr %5, !42, !DIExpression(), !73)
  store <4 x float> <float 1.500000e+00, float -2.000000e+00, float 2.500000e-01, float 8.000000e+00>, ptr %5, align 16, !dbg !74, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !75
    #dbg_declare(ptr %6, !46, !DIExpression(), !76)
  %19 = load <4 x float>, ptr %5, align 16, !dbg !77, !tbaa !57
  %20 = load <4 x float>, ptr %5, align 16, !dbg !78, !tbaa !57
  %21 = call <4 x float> @llvm.fmuladd.v4f32(<4 x float> %19, <4 x float> %20, <4 x float> splat (float 1.000000e+00)), !dbg !79
  store <4 x float> %21, ptr %6, align 16, !dbg !80, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !81
    #dbg_declare(ptr %7, !47, !DIExpression(), !82)
  store <2 x double> <double 3.000000e+00, double 4.000000e+00>, ptr %7, align 16, !dbg !83, !tbaa !57
  %22 = load <2 x double>, ptr %7, align 16, !dbg !84, !tbaa !57
  %23 = fdiv <2 x double> %22, splat (double 2.000000e+00), !dbg !85
  store <2 x double> %23, ptr %7, align 16, !dbg !86, !tbaa !57
  %24 = load <4 x i32>, ptr %4, align 16, !dbg !87, !tbaa !57
  %25 = extractelement <4 x i32> %24, i32 0, !dbg !87
  %26 = load <4 x i32>, ptr %4, align 16, !dbg !88, !tbaa !57
  %27 = extractelement <4 x i32> %26, i32 1, !dbg !88
  %28 = load <4 x i32>, ptr %4, align 16, !dbg !89, !tbaa !57
  %29 = extractelement <4 x i32> %28, i32 2, !dbg !89
  %30 = load <4 x i32>, ptr %4, align 16, !dbg !90, !tbaa !57
  %31 = extractelement <4 x i32> %30, i32 3, !dbg !90
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25, i32 noundef %27, i32 noundef %29, i32 noundef %31), !dbg !91
  %33 = load <4 x float>, ptr %6, align 16, !dbg !92, !tbaa !57
  %34 = extractelement <4 x float> %33, i32 0, !dbg !92
  %35 = fpext float %34 to double, !dbg !92
  %36 = load <4 x float>, ptr %6, align 16, !dbg !93, !tbaa !57
  %37 = extractelement <4 x float> %36, i32 1, !dbg !93
  %38 = fpext float %37 to double, !dbg !93
  %39 = load <4 x float>, ptr %6, align 16, !dbg !94, !tbaa !57
  %40 = extractelement <4 x float> %39, i32 2, !dbg !94
  %41 = fpext float %40 to double, !dbg !94
  %42 = load <4 x float>, ptr %6, align 16, !dbg !95, !tbaa !57
  %43 = extractelement <4 x float> %42, i32 3, !dbg !95
  %44 = fpext float %43 to double, !dbg !95
  %45 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %35, double noundef %38, double noundef %41, double noundef %44), !dbg !96
  %46 = load <2 x double>, ptr %7, align 16, !dbg !97, !tbaa !57
  %47 = extractelement <2 x double> %46, i32 0, !dbg !97
  %48 = load <2 x double>, ptr %7, align 16, !dbg !98, !tbaa !57
  %49 = extractelement <2 x double> %48, i32 1, !dbg !98
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %47, double noundef %49), !dbg !99
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !100
    #dbg_declare(ptr %8, !53, !DIExpression(), !101)
  %51 = load <4 x i32>, ptr %2, align 16, !dbg !102, !tbaa !57
  store <4 x i32> splat (i32 2), ptr %9, align 16, !dbg !103, !tbaa !57
  %52 = load <4 x i32>, ptr %9, align 16, !dbg !104, !tbaa !57
  %53 = icmp sgt <4 x i32> %51, %52, !dbg !105
  %54 = sext <4 x i1> %53 to <4 x i32>, !dbg !106
  store <4 x i32> %54, ptr %8, align 16, !dbg !107, !tbaa !57
  %55 = load <4 x i32>, ptr %8, align 16, !dbg !108, !tbaa !57
  %56 = extractelement <4 x i32> %55, i32 0, !dbg !108
  %57 = load <4 x i32>, ptr %8, align 16, !dbg !109, !tbaa !57
  %58 = extractelement <4 x i32> %57, i32 1, !dbg !109
  %59 = load <4 x i32>, ptr %8, align 16, !dbg !110, !tbaa !57
  %60 = extractelement <4 x i32> %59, i32 2, !dbg !110
  %61 = load <4 x i32>, ptr %8, align 16, !dbg !111, !tbaa !57
  %62 = extractelement <4 x i32> %61, i32 3, !dbg !111
  %63 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %56, i32 noundef %58, i32 noundef %60, i32 noundef %62), !dbg !112
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !113
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !113
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !113
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !113
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !113
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !113
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !113
  ret i32 0, !dbg !114
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x float> @llvm.fmuladd.v4f32(<4 x float>, <4 x float>, <4 x float>) #2

declare !dbg !115 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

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
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !31, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !34, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!33}
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !{!35, !40, !41, !42, !46, !47, !53}
!35 = !DILocalVariable(name: "a", scope: !30, file: !2, line: 6, type: !36)
!36 = !DIDerivedType(tag: DW_TAG_typedef, name: "v4i", file: !2, line: 2, baseType: !37)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !33, size: 128, flags: DIFlagVector, elements: !38)
!38 = !{!39}
!39 = !DISubrange(count: 4)
!40 = !DILocalVariable(name: "b", scope: !30, file: !2, line: 6, type: !36)
!41 = !DILocalVariable(name: "c", scope: !30, file: !2, line: 7, type: !36)
!42 = !DILocalVariable(name: "f", scope: !30, file: !2, line: 8, type: !43)
!43 = !DIDerivedType(tag: DW_TAG_typedef, name: "v4f", file: !2, line: 3, baseType: !44)
!44 = !DICompositeType(tag: DW_TAG_array_type, baseType: !45, size: 128, flags: DIFlagVector, elements: !38)
!45 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!46 = !DILocalVariable(name: "g", scope: !30, file: !2, line: 9, type: !43)
!47 = !DILocalVariable(name: "d", scope: !30, file: !2, line: 10, type: !48)
!48 = !DIDerivedType(tag: DW_TAG_typedef, name: "v2d", file: !2, line: 4, baseType: !49)
!49 = !DICompositeType(tag: DW_TAG_array_type, baseType: !50, size: 128, flags: DIFlagVector, elements: !51)
!50 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!51 = !{!52}
!52 = !DISubrange(count: 2)
!53 = !DILocalVariable(name: "m", scope: !30, file: !2, line: 15, type: !36)
!54 = !DILocation(line: 6, column: 3, scope: !30)
!55 = !DILocation(line: 6, column: 7, scope: !30)
!56 = !DILocation(line: 6, column: 7, scope: !30, atomGroup: 1, atomRank: 1)
!57 = !{!28, !28, i64 0}
!58 = !DILocation(line: 6, column: 25, scope: !30)
!59 = !DILocation(line: 6, column: 25, scope: !30, atomGroup: 2, atomRank: 1)
!60 = !DILocation(line: 7, column: 3, scope: !30)
!61 = !DILocation(line: 7, column: 7, scope: !30)
!62 = !DILocation(line: 7, column: 11, scope: !30)
!63 = !DILocation(line: 7, column: 15, scope: !30)
!64 = !DILocation(line: 7, column: 13, scope: !30)
!65 = !DILocation(line: 7, column: 20, scope: !30)
!66 = !DILocation(line: 7, column: 22, scope: !30)
!67 = !DILocation(line: 7, column: 17, scope: !30)
!68 = !DILocation(line: 7, column: 31, scope: !30)
!69 = !DILocation(line: 7, column: 33, scope: !30)
!70 = !DILocation(line: 7, column: 28, scope: !30, atomGroup: 3, atomRank: 2)
!71 = !DILocation(line: 7, column: 7, scope: !30, atomGroup: 3, atomRank: 1)
!72 = !DILocation(line: 8, column: 3, scope: !30)
!73 = !DILocation(line: 8, column: 7, scope: !30)
!74 = !DILocation(line: 8, column: 7, scope: !30, atomGroup: 4, atomRank: 1)
!75 = !DILocation(line: 9, column: 3, scope: !30)
!76 = !DILocation(line: 9, column: 7, scope: !30)
!77 = !DILocation(line: 9, column: 11, scope: !30)
!78 = !DILocation(line: 9, column: 15, scope: !30)
!79 = !DILocation(line: 9, column: 17, scope: !30, atomGroup: 5, atomRank: 2)
!80 = !DILocation(line: 9, column: 7, scope: !30, atomGroup: 5, atomRank: 1)
!81 = !DILocation(line: 10, column: 3, scope: !30)
!82 = !DILocation(line: 10, column: 7, scope: !30)
!83 = !DILocation(line: 10, column: 7, scope: !30, atomGroup: 6, atomRank: 1)
!84 = !DILocation(line: 11, column: 7, scope: !30)
!85 = !DILocation(line: 11, column: 9, scope: !30, atomGroup: 7, atomRank: 2)
!86 = !DILocation(line: 11, column: 5, scope: !30, atomGroup: 7, atomRank: 1)
!87 = !DILocation(line: 12, column: 27, scope: !30)
!88 = !DILocation(line: 12, column: 33, scope: !30)
!89 = !DILocation(line: 12, column: 39, scope: !30)
!90 = !DILocation(line: 12, column: 45, scope: !30)
!91 = !DILocation(line: 12, column: 3, scope: !30)
!92 = !DILocation(line: 13, column: 35, scope: !30)
!93 = !DILocation(line: 13, column: 41, scope: !30)
!94 = !DILocation(line: 13, column: 47, scope: !30)
!95 = !DILocation(line: 13, column: 53, scope: !30)
!96 = !DILocation(line: 13, column: 3, scope: !30)
!97 = !DILocation(line: 14, column: 25, scope: !30)
!98 = !DILocation(line: 14, column: 31, scope: !30)
!99 = !DILocation(line: 14, column: 3, scope: !30)
!100 = !DILocation(line: 15, column: 3, scope: !30)
!101 = !DILocation(line: 15, column: 7, scope: !30)
!102 = !DILocation(line: 15, column: 11, scope: !30)
!103 = !DILocation(line: 15, column: 15, scope: !30, atomGroup: 8, atomRank: 1)
!104 = !DILocation(line: 15, column: 15, scope: !30)
!105 = !DILocation(line: 15, column: 13, scope: !30, atomGroup: 8, atomRank: 3)
!106 = !DILocation(line: 15, column: 13, scope: !30, atomGroup: 8, atomRank: 2)
!107 = !DILocation(line: 15, column: 7, scope: !30, atomGroup: 8, atomRank: 1)
!108 = !DILocation(line: 16, column: 27, scope: !30)
!109 = !DILocation(line: 16, column: 33, scope: !30)
!110 = !DILocation(line: 16, column: 39, scope: !30)
!111 = !DILocation(line: 16, column: 45, scope: !30)
!112 = !DILocation(line: 16, column: 3, scope: !30)
!113 = !DILocation(line: 18, column: 1, scope: !30)
!114 = !DILocation(line: 17, column: 3, scope: !30, atomGroup: 10, atomRank: 1)
!115 = !DISubprogram(name: "printf", scope: !116, file: !116, line: 370, type: !117, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!116 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!117 = !DISubroutineType(types: !118)
!118 = !{!33, !119, null}
!119 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !120)
!120 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !121, size: 64)
!121 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
