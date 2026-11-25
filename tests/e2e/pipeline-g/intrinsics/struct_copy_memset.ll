; @source: tests/e2e/src/intrinsics/struct_copy_memset.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/struct_copy_memset.c'
source_filename = "tests/e2e/src/intrinsics/struct_copy_memset.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.big = type { [20 x i64], [13 x i8] }

@.str = private unnamed_addr constant [19 x i8] c"%ld %ld %s %zu %c\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"made\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !27 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.big, align 8
  %3 = alloca %struct.big, align 8
  %4 = alloca [100 x i8], align 16
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !48
    #dbg_declare(ptr %2, !32, !DIExpression(), !49)
  call void @make(ptr dead_on_unwind writable sret(%struct.big) align 8 %2, i32 noundef 3), !dbg !50
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !51
    #dbg_declare(ptr %3, !43, !DIExpression(), !52)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 8 %2, i64 176, i1 false), !dbg !53, !tbaa.struct !54
  %5 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !56
  %6 = getelementptr inbounds [20 x i64], ptr %5, i64 0, i64 5, !dbg !57
  store i64 -1, ptr %6, align 8, !dbg !58, !tbaa !59
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !61
    #dbg_declare(ptr %4, !44, !DIExpression(), !62)
  %7 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !63
  call void @llvm.memset.p0.i64(ptr align 16 %7, i8 97, i64 100, i1 false), !dbg !64
  %8 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !65
  %9 = getelementptr inbounds i8, ptr %8, i64 10, !dbg !65
  %10 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !65
  call void @llvm.memmove.p0.p0.i64(ptr align 2 %9, ptr align 16 %10, i64 50, i1 false), !dbg !66
  %11 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 99, !dbg !67
  store i8 0, ptr %11, align 1, !dbg !68, !tbaa !55
  %12 = getelementptr inbounds nuw %struct.big, ptr %2, i32 0, i32 0, !dbg !69
  %13 = getelementptr inbounds [20 x i64], ptr %12, i64 0, i64 5, !dbg !70
  %14 = load i64, ptr %13, align 8, !dbg !70, !tbaa !59
  %15 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !71
  %16 = getelementptr inbounds [20 x i64], ptr %15, i64 0, i64 5, !dbg !72
  %17 = load i64, ptr %16, align 8, !dbg !72, !tbaa !59
  %18 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !73
  %19 = getelementptr inbounds [20 x i64], ptr %18, i64 0, i64 19, !dbg !74
  %20 = load i64, ptr %19, align 8, !dbg !74, !tbaa !59
  %21 = add nsw i64 %17, %20, !dbg !75
  %22 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 1, !dbg !76
  %23 = getelementptr inbounds [13 x i8], ptr %22, i64 0, i64 0, !dbg !77
  %24 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !78
  %25 = call i64 @strlen(ptr noundef %24) #7, !dbg !79
  %26 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 60, !dbg !80
  %27 = load i8, ptr %26, align 4, !dbg !80, !tbaa !55
  %28 = sext i8 %27 to i32, !dbg !80
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %14, i64 noundef %21, ptr noundef %23, i64 noundef %25, i32 noundef %28), !dbg !81
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !82
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !82
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !82
  ret i32 0, !dbg !83
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal void @make(ptr dead_on_unwind noalias writable sret(%struct.big) align 8 %0, i32 noundef %1) #0 !dbg !84 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4, !tbaa !92
    #dbg_declare(ptr %3, !88, !DIExpression(), !93)
    #dbg_declare(ptr %0, !89, !DIExpression(), !94)
  call void @llvm.memset.p0.i64(ptr align 8 %0, i8 0, i64 176, i1 false), !dbg !95
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !96
    #dbg_declare(ptr %4, !90, !DIExpression(), !97)
  store i32 0, ptr %4, align 4, !dbg !98, !tbaa !92
  br label %5, !dbg !96

5:                                                ; preds = %19, %2
  %6 = load i32, ptr %4, align 4, !dbg !99, !tbaa !92
  %7 = icmp slt i32 %6, 20, !dbg !101
  br i1 %7, label %9, label %8, !dbg !102

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !103
  br label %22

9:                                                ; preds = %5
  %10 = load i32, ptr %4, align 4, !dbg !104, !tbaa !92
  %11 = sext i32 %10 to i64, !dbg !105
  %12 = load i32, ptr %3, align 4, !dbg !106, !tbaa !92
  %13 = sext i32 %12 to i64, !dbg !106
  %14 = mul nsw i64 %11, %13, !dbg !107
  %15 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !108
  %16 = load i32, ptr %4, align 4, !dbg !109, !tbaa !92
  %17 = sext i32 %16 to i64, !dbg !110
  %18 = getelementptr inbounds [20 x i64], ptr %15, i64 0, i64 %17, !dbg !110
  store i64 %14, ptr %18, align 8, !dbg !111, !tbaa !59
  br label %19, !dbg !112

19:                                               ; preds = %9
  %20 = load i32, ptr %4, align 4, !dbg !113, !tbaa !92
  %21 = add nsw i32 %20, 1, !dbg !114
  store i32 %21, ptr %4, align 4, !dbg !115, !tbaa !92
  br label %5, !dbg !103, !llvm.loop !116

22:                                               ; preds = %8
  %23 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1, !dbg !120
  %24 = getelementptr inbounds [13 x i8], ptr %23, i64 0, i64 0, !dbg !121
  %25 = call ptr @strcpy(ptr noundef %24, ptr noundef @.str.1) #6, !dbg !122
  ret void, !dbg !123
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memmove.p0.p0.i64(ptr writeonly captures(none), ptr readonly captures(none), i64, i1 immarg) #1

declare !dbg !124 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !131 i64 @strlen(ptr noundef) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !136 ptr @strcpy(ptr noundef, ptr noundef) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }
attributes #7 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/struct_copy_memset.c", directory: ".", checksumkind: CSK_MD5, checksum: "8cb4d1094c54847ab2a6eb90bdf9b392")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !{!0, !7}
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
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !28, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !{!32, !43, !44}
!32 = !DILocalVariable(name: "x", scope: !27, file: !2, line: 12, type: !33)
!33 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "big", file: !2, line: 3, size: 1408, elements: !34)
!34 = !{!35, !39}
!35 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !33, file: !2, line: 3, baseType: !36, size: 1280)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 1280, elements: !37)
!37 = !{!38}
!38 = !DISubrange(count: 20)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "tag", scope: !33, file: !2, line: 3, baseType: !40, size: 104, offset: 1280)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 13)
!43 = !DILocalVariable(name: "y", scope: !27, file: !2, line: 13, type: !33)
!44 = !DILocalVariable(name: "buf", scope: !27, file: !2, line: 15, type: !45)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 800, elements: !46)
!46 = !{!47}
!47 = !DISubrange(count: 100)
!48 = !DILocation(line: 12, column: 3, scope: !27)
!49 = !DILocation(line: 12, column: 14, scope: !27)
!50 = !DILocation(line: 12, column: 18, scope: !27)
!51 = !DILocation(line: 13, column: 3, scope: !27)
!52 = !DILocation(line: 13, column: 14, scope: !27)
!53 = !DILocation(line: 13, column: 18, scope: !27, atomGroup: 1, atomRank: 1)
!54 = !{i64 0, i64 160, !55, i64 160, i64 13, !55}
!55 = !{!25, !25, i64 0}
!56 = !DILocation(line: 14, column: 5, scope: !27)
!57 = !DILocation(line: 14, column: 3, scope: !27)
!58 = !DILocation(line: 14, column: 10, scope: !27, atomGroup: 2, atomRank: 1)
!59 = !{!60, !60, i64 0}
!60 = !{!"long", !25, i64 0}
!61 = !DILocation(line: 15, column: 3, scope: !27)
!62 = !DILocation(line: 15, column: 8, scope: !27)
!63 = !DILocation(line: 16, column: 3, scope: !27)
!64 = !DILocation(line: 16, column: 3, scope: !27, atomGroup: 3, atomRank: 1)
!65 = !DILocation(line: 17, column: 3, scope: !27)
!66 = !DILocation(line: 17, column: 3, scope: !27, atomGroup: 4, atomRank: 1)
!67 = !DILocation(line: 18, column: 3, scope: !27)
!68 = !DILocation(line: 18, column: 11, scope: !27, atomGroup: 5, atomRank: 1)
!69 = !DILocation(line: 19, column: 35, scope: !27)
!70 = !DILocation(line: 19, column: 33, scope: !27)
!71 = !DILocation(line: 19, column: 43, scope: !27)
!72 = !DILocation(line: 19, column: 41, scope: !27)
!73 = !DILocation(line: 19, column: 52, scope: !27)
!74 = !DILocation(line: 19, column: 50, scope: !27)
!75 = !DILocation(line: 19, column: 48, scope: !27)
!76 = !DILocation(line: 19, column: 61, scope: !27)
!77 = !DILocation(line: 19, column: 59, scope: !27)
!78 = !DILocation(line: 19, column: 73, scope: !27)
!79 = !DILocation(line: 19, column: 66, scope: !27)
!80 = !DILocation(line: 19, column: 79, scope: !27)
!81 = !DILocation(line: 19, column: 3, scope: !27)
!82 = !DILocation(line: 21, column: 1, scope: !27)
!83 = !DILocation(line: 20, column: 3, scope: !27, atomGroup: 7, atomRank: 1)
!84 = distinct !DISubprogram(name: "make", scope: !2, file: !2, line: 4, type: !85, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !87, keyInstructions: true)
!85 = !DISubroutineType(types: !86)
!86 = !{!33, !30}
!87 = !{!88, !89, !90}
!88 = !DILocalVariable(name: "k", arg: 1, scope: !84, file: !2, line: 4, type: !30)
!89 = !DILocalVariable(name: "b", scope: !84, file: !2, line: 5, type: !33)
!90 = !DILocalVariable(name: "i", scope: !91, file: !2, line: 7, type: !30)
!91 = distinct !DILexicalBlock(scope: !84, file: !2, line: 7, column: 3)
!92 = !{!24, !24, i64 0}
!93 = !DILocation(line: 4, column: 28, scope: !84)
!94 = !DILocation(line: 5, column: 14, scope: !84)
!95 = !DILocation(line: 6, column: 3, scope: !84, atomGroup: 1, atomRank: 1)
!96 = !DILocation(line: 7, column: 8, scope: !91)
!97 = !DILocation(line: 7, column: 12, scope: !91)
!98 = !DILocation(line: 7, column: 12, scope: !91, atomGroup: 2, atomRank: 1)
!99 = !DILocation(line: 7, column: 19, scope: !100)
!100 = distinct !DILexicalBlock(scope: !91, file: !2, line: 7, column: 3)
!101 = !DILocation(line: 7, column: 21, scope: !100, atomGroup: 3, atomRank: 1)
!102 = !DILocation(line: 7, column: 3, scope: !91, atomGroup: 4, atomRank: 1)
!103 = !DILocation(line: 7, column: 3, scope: !100)
!104 = !DILocation(line: 7, column: 47, scope: !100)
!105 = !DILocation(line: 7, column: 41, scope: !100)
!106 = !DILocation(line: 7, column: 51, scope: !100)
!107 = !DILocation(line: 7, column: 49, scope: !100, atomGroup: 5, atomRank: 2)
!108 = !DILocation(line: 7, column: 34, scope: !100)
!109 = !DILocation(line: 7, column: 36, scope: !100)
!110 = !DILocation(line: 7, column: 32, scope: !100)
!111 = !DILocation(line: 7, column: 39, scope: !100, atomGroup: 5, atomRank: 1)
!112 = !DILocation(line: 7, column: 32, scope: !100, atomGroup: 7, atomRank: 1)
!113 = !DILocation(line: 7, column: 28, scope: !100)
!114 = !DILocation(line: 7, column: 28, scope: !100, atomGroup: 6, atomRank: 2)
!115 = !DILocation(line: 7, column: 28, scope: !100, atomGroup: 6, atomRank: 1)
!116 = distinct !{!116, !117, !118, !119}
!117 = !DILocation(line: 7, column: 3, scope: !91)
!118 = !DILocation(line: 7, column: 51, scope: !91)
!119 = !{!"llvm.loop.mustprogress"}
!120 = !DILocation(line: 8, column: 12, scope: !84)
!121 = !DILocation(line: 8, column: 10, scope: !84)
!122 = !DILocation(line: 8, column: 3, scope: !84)
!123 = !DILocation(line: 9, column: 3, scope: !84, atomGroup: 8, atomRank: 1)
!124 = !DISubprogram(name: "printf", scope: !125, file: !125, line: 370, type: !126, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!125 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!126 = !DISubroutineType(types: !127)
!127 = !{!30, !128, null}
!128 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !129)
!129 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !130, size: 64)
!130 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!131 = !DISubprogram(name: "strlen", scope: !132, file: !132, line: 439, type: !133, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!132 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!133 = !DISubroutineType(types: !134)
!134 = !{!135, !129}
!135 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!136 = !DISubprogram(name: "strcpy", scope: !132, file: !132, line: 156, type: !137, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!137 = !DISubroutineType(types: !138)
!138 = !{!139, !140, !128}
!139 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!140 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !139)
