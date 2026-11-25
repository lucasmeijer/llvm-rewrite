; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S1Ty = type { i32, float, double, i64 }
%struct.S2Ty = type { %struct.S1Ty, %struct.S1Ty }

@.str = private unnamed_addr constant [18 x i8] c"%d, %f, %f, %lld\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @printS1(ptr noundef %0) #0 !dbg !20 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !37
    #dbg_declare(ptr %2, !36, !DIExpression(), !39)
  %3 = load ptr, ptr %2, align 8, !dbg !40, !tbaa !37
  %4 = getelementptr inbounds nuw %struct.S1Ty, ptr %3, i32 0, i32 0, !dbg !41
  %5 = load i32, ptr %4, align 8, !dbg !41, !tbaa !42
  %6 = load ptr, ptr %2, align 8, !dbg !47, !tbaa !37
  %7 = getelementptr inbounds nuw %struct.S1Ty, ptr %6, i32 0, i32 1, !dbg !48
  %8 = load float, ptr %7, align 4, !dbg !48, !tbaa !49
  %9 = fpext float %8 to double, !dbg !47
  %10 = load ptr, ptr %2, align 8, !dbg !50, !tbaa !37
  %11 = getelementptr inbounds nuw %struct.S1Ty, ptr %10, i32 0, i32 2, !dbg !51
  %12 = load double, ptr %11, align 8, !dbg !51, !tbaa !52
  %13 = load ptr, ptr %2, align 8, !dbg !53, !tbaa !37
  %14 = getelementptr inbounds nuw %struct.S1Ty, ptr %13, i32 0, i32 3, !dbg !54
  %15 = load i64, ptr %14, align 8, !dbg !54, !tbaa !55
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5, double noundef %9, double noundef %12, i64 noundef %15), !dbg !56
  ret void, !dbg !57
}

declare !dbg !58 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !63 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.S2Ty, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !73
    #dbg_declare(ptr %2, !67, !DIExpression(), !74)
  %3 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !75
  %4 = getelementptr inbounds nuw %struct.S1Ty, ptr %3, i32 0, i32 0, !dbg !76
  store i32 1, ptr %4, align 8, !dbg !77, !tbaa !78
  %5 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !80
  %6 = getelementptr inbounds nuw %struct.S1Ty, ptr %5, i32 0, i32 1, !dbg !81
  store float 1.234200e+02, ptr %6, align 4, !dbg !82, !tbaa !83
  %7 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !84
  %8 = getelementptr inbounds nuw %struct.S1Ty, ptr %7, i32 0, i32 2, !dbg !85
  store double 1.900000e+01, ptr %8, align 8, !dbg !86, !tbaa !87
  %9 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !88
  %10 = getelementptr inbounds nuw %struct.S1Ty, ptr %9, i32 0, i32 3, !dbg !89
  store i64 123455678902, ptr %10, align 8, !dbg !90, !tbaa !91
  %11 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !92
  %12 = getelementptr inbounds nuw %struct.S1Ty, ptr %11, i32 0, i32 0, !dbg !93
  store i32 2, ptr %12, align 8, !dbg !94, !tbaa !95
  %13 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !96
  %14 = getelementptr inbounds nuw %struct.S1Ty, ptr %13, i32 0, i32 1, !dbg !97
  store float 2.342000e+01, ptr %14, align 4, !dbg !98, !tbaa !99
  %15 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !100
  %16 = getelementptr inbounds nuw %struct.S1Ty, ptr %15, i32 0, i32 2, !dbg !101
  store double 2.900000e+01, ptr %16, align 8, !dbg !102, !tbaa !103
  %17 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !104
  %18 = getelementptr inbounds nuw %struct.S1Ty, ptr %17, i32 0, i32 3, !dbg !105
  store i64 23455678902, ptr %18, align 8, !dbg !106, !tbaa !107
  %19 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !108
  call void @printS1(ptr noundef %19), !dbg !109
  %20 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !110
  call void @printS1(ptr noundef %20), !dbg !111
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !112
  ret i32 0, !dbg !113
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "5b010a31371ecea94fe52ba78b800296")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 18)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "printS1", scope: !2, file: !2, line: 13, type: !21, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !35, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23}
!23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !24, size: 64)
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "S1Ty", file: !2, line: 6, baseType: !25)
!25 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 1, size: 192, elements: !26)
!26 = !{!27, !29, !31, !33}
!27 = !DIDerivedType(tag: DW_TAG_member, name: "w", scope: !25, file: !2, line: 2, baseType: !28, size: 32)
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !25, file: !2, line: 3, baseType: !30, size: 32, offset: 32)
!30 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !25, file: !2, line: 4, baseType: !32, size: 64, offset: 64)
!32 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "z", scope: !25, file: !2, line: 5, baseType: !34, size: 64, offset: 128)
!34 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!35 = !{!36}
!36 = !DILocalVariable(name: "V", arg: 1, scope: !20, file: !2, line: 13, type: !23)
!37 = !{!38, !38, i64 0}
!38 = !{!"any pointer", !18, i64 0}
!39 = !DILocation(line: 13, column: 20, scope: !20)
!40 = !DILocation(line: 14, column: 32, scope: !20)
!41 = !DILocation(line: 14, column: 35, scope: !20)
!42 = !{!43, !17, i64 0}
!43 = !{!"", !17, i64 0, !44, i64 4, !45, i64 8, !46, i64 16}
!44 = !{!"float", !18, i64 0}
!45 = !{!"double", !18, i64 0}
!46 = !{!"long long", !18, i64 0}
!47 = !DILocation(line: 14, column: 38, scope: !20)
!48 = !DILocation(line: 14, column: 41, scope: !20)
!49 = !{!43, !44, i64 4}
!50 = !DILocation(line: 14, column: 44, scope: !20)
!51 = !DILocation(line: 14, column: 47, scope: !20)
!52 = !{!43, !45, i64 8}
!53 = !DILocation(line: 14, column: 50, scope: !20)
!54 = !DILocation(line: 14, column: 53, scope: !20)
!55 = !{!43, !46, i64 16}
!56 = !DILocation(line: 14, column: 3, scope: !20)
!57 = !DILocation(line: 15, column: 1, scope: !20, atomGroup: 1, atomRank: 1)
!58 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 12, type: !59, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!59 = !DISubroutineType(types: !60)
!60 = !{!28, !61, null}
!61 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !62, size: 64)
!62 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!63 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !64, scopeLine: 17, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !66, keyInstructions: true)
!64 = !DISubroutineType(types: !65)
!65 = !{!28}
!66 = !{!67}
!67 = !DILocalVariable(name: "E", scope: !63, file: !2, line: 18, type: !68)
!68 = !DIDerivedType(tag: DW_TAG_typedef, name: "S2Ty", file: !2, line: 10, baseType: !69)
!69 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 8, size: 384, elements: !70)
!70 = !{!71, !72}
!71 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !69, file: !2, line: 9, baseType: !24, size: 192)
!72 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !69, file: !2, line: 9, baseType: !24, size: 192, offset: 192)
!73 = !DILocation(line: 18, column: 3, scope: !63)
!74 = !DILocation(line: 18, column: 8, scope: !63)
!75 = !DILocation(line: 19, column: 5, scope: !63)
!76 = !DILocation(line: 19, column: 7, scope: !63)
!77 = !DILocation(line: 19, column: 9, scope: !63, atomGroup: 1, atomRank: 1)
!78 = !{!79, !17, i64 0}
!79 = !{!"", !43, i64 0, !43, i64 24}
!80 = !DILocation(line: 20, column: 5, scope: !63)
!81 = !DILocation(line: 20, column: 7, scope: !63)
!82 = !DILocation(line: 20, column: 9, scope: !63, atomGroup: 2, atomRank: 1)
!83 = !{!79, !44, i64 4}
!84 = !DILocation(line: 21, column: 5, scope: !63)
!85 = !DILocation(line: 21, column: 7, scope: !63)
!86 = !DILocation(line: 21, column: 9, scope: !63, atomGroup: 3, atomRank: 1)
!87 = !{!79, !45, i64 8}
!88 = !DILocation(line: 22, column: 5, scope: !63)
!89 = !DILocation(line: 22, column: 7, scope: !63)
!90 = !DILocation(line: 22, column: 9, scope: !63, atomGroup: 4, atomRank: 1)
!91 = !{!79, !46, i64 16}
!92 = !DILocation(line: 23, column: 5, scope: !63)
!93 = !DILocation(line: 23, column: 7, scope: !63)
!94 = !DILocation(line: 23, column: 9, scope: !63, atomGroup: 5, atomRank: 1)
!95 = !{!79, !17, i64 24}
!96 = !DILocation(line: 24, column: 5, scope: !63)
!97 = !DILocation(line: 24, column: 7, scope: !63)
!98 = !DILocation(line: 24, column: 9, scope: !63, atomGroup: 6, atomRank: 1)
!99 = !{!79, !44, i64 28}
!100 = !DILocation(line: 25, column: 5, scope: !63)
!101 = !DILocation(line: 25, column: 7, scope: !63)
!102 = !DILocation(line: 25, column: 9, scope: !63, atomGroup: 7, atomRank: 1)
!103 = !{!79, !45, i64 32}
!104 = !DILocation(line: 26, column: 5, scope: !63)
!105 = !DILocation(line: 26, column: 7, scope: !63)
!106 = !DILocation(line: 26, column: 9, scope: !63, atomGroup: 8, atomRank: 1)
!107 = !{!79, !46, i64 40}
!108 = !DILocation(line: 28, column: 14, scope: !63)
!109 = !DILocation(line: 28, column: 3, scope: !63)
!110 = !DILocation(line: 29, column: 14, scope: !63)
!111 = !DILocation(line: 29, column: 3, scope: !63)
!112 = !DILocation(line: 31, column: 1, scope: !63)
!113 = !DILocation(line: 30, column: 3, scope: !63, atomGroup: 10, atomRank: 1)
