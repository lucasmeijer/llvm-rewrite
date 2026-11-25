; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init-1.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.anon.0 = type { i8, i8, i8, i8 }
%struct.anon.1 = type { i8, i8, i8, i8 }
%struct.anon.2 = type { i8, i8, i8, i8 }
%struct.anon.3 = type { i8, i8, i8, i8 }
%struct.anon.4 = type { i8, [3 x i8], i8, [3 x i8] }
%struct.anon.5 = type { i8, i8, i8, i8 }
%struct.anon.6 = type { i8, i8 }
%struct.anon.7 = type { i8, [3 x i8] }

@t1 = dso_local global { i8, i8, [2 x i8], i8, i8, [2 x i8] } { i8 1, i8 0, [2 x i8] zeroinitializer, i8 2, i8 0, [2 x i8] zeroinitializer }, align 4, !dbg !0
@t2 = dso_local global %struct.anon.0 { i8 3, i8 0, i8 4, i8 0 }, align 2, !dbg !5
@t3 = dso_local global %struct.anon.1 { i8 5, i8 0, i8 6, i8 0 }, align 2, !dbg !12
@t5 = dso_local global %struct.anon.2 { i8 7, i8 0, i8 8, i8 0 }, align 2, !dbg !18
@t6 = dso_local global %struct.anon.3 { i8 5, i8 0, i8 10, i8 0 }, align 2, !dbg !24
@t7 = dso_local global %struct.anon.4 { i8 5, [3 x i8] zeroinitializer, i8 10, [3 x i8] zeroinitializer }, align 4, !dbg !30
@t8 = dso_local global %struct.anon.5 { i8 5, i8 0, i8 10, i8 0 }, align 2, !dbg !36
@t10 = dso_local global %struct.anon.6 { i8 5, i8 10 }, align 1, !dbg !42
@t4 = dso_local global %struct.anon.7 zeroinitializer, align 4, !dbg !48

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !69 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load i32, ptr @t1, align 4, !dbg !73
  %3 = and i32 %2, 4095, !dbg !73
  %4 = icmp ne i32 %3, 1, !dbg !75
  br i1 %4, label %9, label %5, !dbg !76

5:                                                ; preds = %0
  %6 = load i32, ptr getelementptr inbounds nuw (i8, ptr @t1, i64 4), align 4, !dbg !77
  %7 = and i32 %6, 4095, !dbg !77
  %8 = icmp ne i32 %7, 2, !dbg !78
  br i1 %8, label %9, label %10, !dbg !79

9:                                                ; preds = %5, %0
  call void @abort() #2, !dbg !80
  unreachable, !dbg !80

10:                                               ; preds = %5
  %11 = load i8, ptr @t2, align 2, !dbg !81
  %12 = shl i8 %11, 4, !dbg !81
  %13 = ashr i8 %12, 4, !dbg !81
  %14 = sext i8 %13 to i32, !dbg !83
  %15 = icmp ne i32 %14, 3, !dbg !84
  br i1 %15, label %20, label %16, !dbg !85

16:                                               ; preds = %10
  %17 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t2, i64 2), align 2, !dbg !86, !tbaa !87
  %18 = sext i8 %17 to i32, !dbg !89
  %19 = icmp ne i32 %18, 4, !dbg !90
  br i1 %19, label %20, label %21, !dbg !91

20:                                               ; preds = %16, %10
  call void @abort() #2, !dbg !92
  unreachable, !dbg !92

21:                                               ; preds = %16
  %22 = load i8, ptr @t3, align 2, !dbg !93
  %23 = shl i8 %22, 4, !dbg !93
  %24 = ashr i8 %23, 4, !dbg !93
  %25 = sext i8 %24 to i32, !dbg !95
  %26 = icmp ne i32 %25, 5, !dbg !96
  br i1 %26, label %31, label %27, !dbg !97

27:                                               ; preds = %21
  %28 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t3, i64 2), align 2, !dbg !98, !tbaa !87
  %29 = sext i8 %28 to i32, !dbg !99
  %30 = icmp ne i32 %29, 6, !dbg !100
  br i1 %30, label %31, label %32, !dbg !101

31:                                               ; preds = %27, %21
  call void @abort() #2, !dbg !102
  unreachable, !dbg !102

32:                                               ; preds = %27
  %33 = load i8, ptr @t5, align 2, !dbg !103
  %34 = shl i8 %33, 4, !dbg !103
  %35 = ashr i8 %34, 4, !dbg !103
  %36 = sext i8 %35 to i32, !dbg !105
  %37 = icmp ne i32 %36, 7, !dbg !106
  br i1 %37, label %42, label %38, !dbg !107

38:                                               ; preds = %32
  %39 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t5, i64 2), align 2, !dbg !108
  %40 = sext i8 %39 to i32, !dbg !109
  %41 = icmp ne i32 %40, 8, !dbg !110
  br i1 %41, label %42, label %43, !dbg !111

42:                                               ; preds = %38, %32
  call void @abort() #2, !dbg !112
  unreachable, !dbg !112

43:                                               ; preds = %38
  %44 = load i8, ptr @t6, align 2, !dbg !113
  %45 = shl i8 %44, 4, !dbg !113
  %46 = ashr i8 %45, 4, !dbg !113
  %47 = sext i8 %46 to i32, !dbg !115
  %48 = icmp ne i32 %47, 5, !dbg !116
  br i1 %48, label %53, label %49, !dbg !117

49:                                               ; preds = %43
  %50 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t6, i64 2), align 2, !dbg !118, !tbaa !87
  %51 = sext i8 %50 to i32, !dbg !119
  %52 = icmp ne i32 %51, 10, !dbg !120
  br i1 %52, label %53, label %54, !dbg !121

53:                                               ; preds = %49, %43
  call void @abort() #2, !dbg !122
  unreachable, !dbg !122

54:                                               ; preds = %49
  %55 = load i8, ptr @t7, align 4, !dbg !123
  %56 = shl i8 %55, 4, !dbg !123
  %57 = ashr i8 %56, 4, !dbg !123
  %58 = sext i8 %57 to i32, !dbg !125
  %59 = icmp ne i32 %58, 5, !dbg !126
  br i1 %59, label %64, label %60, !dbg !127

60:                                               ; preds = %54
  %61 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t7, i64 4), align 4, !dbg !128, !tbaa !129
  %62 = sext i8 %61 to i32, !dbg !131
  %63 = icmp ne i32 %62, 10, !dbg !132
  br i1 %63, label %64, label %65, !dbg !133

64:                                               ; preds = %60, %54
  call void @abort() #2, !dbg !134
  unreachable, !dbg !134

65:                                               ; preds = %60
  %66 = load i8, ptr @t8, align 2, !dbg !135
  %67 = shl i8 %66, 4, !dbg !135
  %68 = ashr i8 %67, 4, !dbg !135
  %69 = sext i8 %68 to i32, !dbg !137
  %70 = icmp ne i32 %69, 5, !dbg !138
  br i1 %70, label %77, label %71, !dbg !139

71:                                               ; preds = %65
  %72 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t8, i64 2), align 2, !dbg !140
  %73 = shl i8 %72, 1, !dbg !140
  %74 = ashr i8 %73, 1, !dbg !140
  %75 = sext i8 %74 to i32, !dbg !141
  %76 = icmp ne i32 %75, 10, !dbg !142
  br i1 %76, label %77, label %78, !dbg !143

77:                                               ; preds = %71, %65
  call void @abort() #2, !dbg !144
  unreachable, !dbg !144

78:                                               ; preds = %71
  %79 = load i8, ptr @t10, align 1, !dbg !145
  %80 = shl i8 %79, 4, !dbg !145
  %81 = ashr i8 %80, 4, !dbg !145
  %82 = sext i8 %81 to i32, !dbg !147
  %83 = icmp ne i32 %82, 5, !dbg !148
  br i1 %83, label %88, label %84, !dbg !149

84:                                               ; preds = %78
  %85 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t10, i64 1), align 1, !dbg !150, !tbaa !151
  %86 = sext i8 %85 to i32, !dbg !153
  %87 = icmp ne i32 %86, 10, !dbg !154
  br i1 %87, label %88, label %89, !dbg !155

88:                                               ; preds = %84, %78
  call void @abort() #2, !dbg !156
  unreachable, !dbg !156

89:                                               ; preds = %84
  ret i32 0, !dbg !157
}

; Function Attrs: cold noreturn nounwind
declare void @abort() #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { cold noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { cold noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!58, !59, !60, !61, !62}
!llvm.ident = !{!63}
!llvm.errno.tbaa = !{!64}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "t1", scope: !2, file: !3, line: 12, type: !53, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "31ea6f650fe196851c76dc8d1fab9d7f")
!4 = !{!0, !5, !12, !18, !24, !30, !36, !42, !48}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "t2", scope: !2, file: !3, line: 20, type: !7, isLocal: false, isDefinition: true)
!7 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 15, size: 32, elements: !8)
!8 = !{!9, !11}
!9 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !7, file: !3, line: 17, baseType: !10, size: 4, flags: DIFlagBitField, extraData: i64 0)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !7, file: !3, line: 19, baseType: !10, size: 8, offset: 16)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(name: "t3", scope: !2, file: !3, line: 30, type: !14, isLocal: false, isDefinition: true)
!14 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 25, size: 32, elements: !15)
!15 = !{!16, !17}
!16 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !14, file: !3, line: 27, baseType: !10, size: 4, flags: DIFlagBitField, extraData: i64 0)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !14, file: !3, line: 29, baseType: !10, size: 8, offset: 16)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "t5", scope: !2, file: !3, line: 47, type: !20, isLocal: false, isDefinition: true)
!20 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 42, size: 32, elements: !21)
!21 = !{!22, !23}
!22 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !20, file: !3, line: 44, baseType: !10, size: 4, flags: DIFlagBitField, extraData: i64 0)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !20, file: !3, line: 46, baseType: !10, size: 8, offset: 16, flags: DIFlagBitField, extraData: i64 16)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(name: "t6", scope: !2, file: !3, line: 56, type: !26, isLocal: false, isDefinition: true)
!26 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 50, size: 32, elements: !27)
!27 = !{!28, !29}
!28 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !26, file: !3, line: 52, baseType: !10, size: 4, flags: DIFlagBitField, extraData: i64 0)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !26, file: !3, line: 55, baseType: !10, size: 8, offset: 16)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "t7", scope: !2, file: !3, line: 65, type: !32, isLocal: false, isDefinition: true)
!32 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 59, size: 64, elements: !33)
!33 = !{!34, !35}
!34 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !32, file: !3, line: 61, baseType: !10, size: 4, flags: DIFlagBitField, extraData: i64 0)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !32, file: !3, line: 64, baseType: !10, size: 8, offset: 32)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(name: "t8", scope: !2, file: !3, line: 74, type: !38, isLocal: false, isDefinition: true)
!38 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 68, size: 32, elements: !39)
!39 = !{!40, !41}
!40 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !38, file: !3, line: 70, baseType: !10, size: 4, flags: DIFlagBitField, extraData: i64 0)
!41 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !38, file: !3, line: 73, baseType: !10, size: 7, offset: 16, flags: DIFlagBitField, extraData: i64 16)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(name: "t10", scope: !2, file: !3, line: 85, type: !44, isLocal: false, isDefinition: true)
!44 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 77, size: 16, elements: !45)
!45 = !{!46, !47}
!46 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !44, file: !3, line: 79, baseType: !10, size: 4, flags: DIFlagBitField, extraData: i64 0)
!47 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !44, file: !3, line: 84, baseType: !10, size: 8, offset: 8)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(name: "t4", scope: !2, file: !3, line: 39, type: !50, isLocal: false, isDefinition: true)
!50 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 35, size: 32, elements: !51)
!51 = !{!52}
!52 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !50, file: !3, line: 37, baseType: !10, size: 6, flags: DIFlagBitField, extraData: i64 0)
!53 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 8, size: 64, elements: !54)
!54 = !{!55, !57}
!55 = !DIDerivedType(tag: DW_TAG_member, name: "bf_1", scope: !53, file: !3, line: 9, baseType: !56, size: 12, flags: DIFlagBitField, extraData: i64 0)
!56 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!57 = !DIDerivedType(tag: DW_TAG_member, name: "bf_2", scope: !53, file: !3, line: 11, baseType: !56, size: 12, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!58 = !{i32 7, !"Dwarf Version", i32 5}
!59 = !{i32 2, !"Debug Info Version", i32 3}
!60 = !{i32 8, !"PIC Level", i32 2}
!61 = !{i32 7, !"PIE Level", i32 2}
!62 = !{i32 7, !"uwtable", i32 2}
!63 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!64 = !{!65, !66, i64 0}
!65 = !{!"__libc_errno", !66, i64 0}
!66 = !{!"int", !67, i64 0}
!67 = !{!"omnipotent char", !68, i64 0}
!68 = !{!"Simple C/C++ TBAA"}
!69 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 88, type: !70, scopeLine: 88, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!70 = !DISubroutineType(types: !71)
!71 = !{!72}
!72 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!73 = !DILocation(line: 89, column: 10, scope: !74)
!74 = distinct !DILexicalBlock(scope: !69, file: !3, line: 89, column: 7)
!75 = !DILocation(line: 89, column: 15, scope: !74, atomGroup: 1, atomRank: 2)
!76 = !DILocation(line: 89, column: 20, scope: !74, atomGroup: 1, atomRank: 1)
!77 = !DILocation(line: 89, column: 26, scope: !74)
!78 = !DILocation(line: 89, column: 31, scope: !74, atomGroup: 2, atomRank: 2)
!79 = !DILocation(line: 89, column: 20, scope: !74, atomGroup: 2, atomRank: 1)
!80 = !DILocation(line: 90, column: 5, scope: !74)
!81 = !DILocation(line: 91, column: 10, scope: !82)
!82 = distinct !DILexicalBlock(scope: !69, file: !3, line: 91, column: 7)
!83 = !DILocation(line: 91, column: 7, scope: !82)
!84 = !DILocation(line: 91, column: 14, scope: !82, atomGroup: 3, atomRank: 2)
!85 = !DILocation(line: 91, column: 19, scope: !82, atomGroup: 3, atomRank: 1)
!86 = !DILocation(line: 91, column: 25, scope: !82)
!87 = !{!88, !67, i64 2}
!88 = !{!"", !67, i64 0, !67, i64 2}
!89 = !DILocation(line: 91, column: 22, scope: !82)
!90 = !DILocation(line: 91, column: 29, scope: !82, atomGroup: 4, atomRank: 2)
!91 = !DILocation(line: 91, column: 19, scope: !82, atomGroup: 4, atomRank: 1)
!92 = !DILocation(line: 92, column: 5, scope: !82)
!93 = !DILocation(line: 94, column: 10, scope: !94)
!94 = distinct !DILexicalBlock(scope: !69, file: !3, line: 94, column: 7)
!95 = !DILocation(line: 94, column: 7, scope: !94)
!96 = !DILocation(line: 94, column: 14, scope: !94, atomGroup: 5, atomRank: 2)
!97 = !DILocation(line: 94, column: 19, scope: !94, atomGroup: 5, atomRank: 1)
!98 = !DILocation(line: 94, column: 25, scope: !94)
!99 = !DILocation(line: 94, column: 22, scope: !94)
!100 = !DILocation(line: 94, column: 29, scope: !94, atomGroup: 6, atomRank: 2)
!101 = !DILocation(line: 94, column: 19, scope: !94, atomGroup: 6, atomRank: 1)
!102 = !DILocation(line: 95, column: 5, scope: !94)
!103 = !DILocation(line: 97, column: 10, scope: !104)
!104 = distinct !DILexicalBlock(scope: !69, file: !3, line: 97, column: 7)
!105 = !DILocation(line: 97, column: 7, scope: !104)
!106 = !DILocation(line: 97, column: 14, scope: !104, atomGroup: 7, atomRank: 2)
!107 = !DILocation(line: 97, column: 19, scope: !104, atomGroup: 7, atomRank: 1)
!108 = !DILocation(line: 97, column: 25, scope: !104)
!109 = !DILocation(line: 97, column: 22, scope: !104)
!110 = !DILocation(line: 97, column: 29, scope: !104, atomGroup: 8, atomRank: 2)
!111 = !DILocation(line: 97, column: 19, scope: !104, atomGroup: 8, atomRank: 1)
!112 = !DILocation(line: 98, column: 5, scope: !104)
!113 = !DILocation(line: 99, column: 10, scope: !114)
!114 = distinct !DILexicalBlock(scope: !69, file: !3, line: 99, column: 7)
!115 = !DILocation(line: 99, column: 7, scope: !114)
!116 = !DILocation(line: 99, column: 14, scope: !114, atomGroup: 9, atomRank: 2)
!117 = !DILocation(line: 99, column: 19, scope: !114, atomGroup: 9, atomRank: 1)
!118 = !DILocation(line: 99, column: 25, scope: !114)
!119 = !DILocation(line: 99, column: 22, scope: !114)
!120 = !DILocation(line: 99, column: 29, scope: !114, atomGroup: 10, atomRank: 2)
!121 = !DILocation(line: 99, column: 19, scope: !114, atomGroup: 10, atomRank: 1)
!122 = !DILocation(line: 100, column: 5, scope: !114)
!123 = !DILocation(line: 101, column: 10, scope: !124)
!124 = distinct !DILexicalBlock(scope: !69, file: !3, line: 101, column: 7)
!125 = !DILocation(line: 101, column: 7, scope: !124)
!126 = !DILocation(line: 101, column: 14, scope: !124, atomGroup: 11, atomRank: 2)
!127 = !DILocation(line: 101, column: 19, scope: !124, atomGroup: 11, atomRank: 1)
!128 = !DILocation(line: 101, column: 25, scope: !124)
!129 = !{!130, !67, i64 4}
!130 = !{!"", !67, i64 0, !67, i64 4}
!131 = !DILocation(line: 101, column: 22, scope: !124)
!132 = !DILocation(line: 101, column: 29, scope: !124, atomGroup: 12, atomRank: 2)
!133 = !DILocation(line: 101, column: 19, scope: !124, atomGroup: 12, atomRank: 1)
!134 = !DILocation(line: 102, column: 5, scope: !124)
!135 = !DILocation(line: 103, column: 10, scope: !136)
!136 = distinct !DILexicalBlock(scope: !69, file: !3, line: 103, column: 7)
!137 = !DILocation(line: 103, column: 7, scope: !136)
!138 = !DILocation(line: 103, column: 14, scope: !136, atomGroup: 13, atomRank: 2)
!139 = !DILocation(line: 103, column: 19, scope: !136, atomGroup: 13, atomRank: 1)
!140 = !DILocation(line: 103, column: 25, scope: !136)
!141 = !DILocation(line: 103, column: 22, scope: !136)
!142 = !DILocation(line: 103, column: 29, scope: !136, atomGroup: 14, atomRank: 2)
!143 = !DILocation(line: 103, column: 19, scope: !136, atomGroup: 14, atomRank: 1)
!144 = !DILocation(line: 104, column: 5, scope: !136)
!145 = !DILocation(line: 105, column: 11, scope: !146)
!146 = distinct !DILexicalBlock(scope: !69, file: !3, line: 105, column: 7)
!147 = !DILocation(line: 105, column: 7, scope: !146)
!148 = !DILocation(line: 105, column: 15, scope: !146, atomGroup: 15, atomRank: 2)
!149 = !DILocation(line: 105, column: 20, scope: !146, atomGroup: 15, atomRank: 1)
!150 = !DILocation(line: 105, column: 27, scope: !146)
!151 = !{!152, !67, i64 1}
!152 = !{!"", !67, i64 0, !67, i64 1}
!153 = !DILocation(line: 105, column: 23, scope: !146)
!154 = !DILocation(line: 105, column: 31, scope: !146, atomGroup: 16, atomRank: 2)
!155 = !DILocation(line: 105, column: 20, scope: !146, atomGroup: 16, atomRank: 1)
!156 = !DILocation(line: 106, column: 5, scope: !146)
!157 = !DILocation(line: 107, column: 3, scope: !69, atomGroup: 17, atomRank: 1)
