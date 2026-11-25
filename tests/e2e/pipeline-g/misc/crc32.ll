; @source: tests/e2e/src/misc/crc32.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/crc32.c'
source_filename = "tests/e2e/src/misc/crc32.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [44 x i8] c"The quick brown fox jumps over the lazy dog\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"%08x\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !29 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca [256 x i8], align 16
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !43
    #dbg_declare(ptr %2, !34, !DIExpression(), !44)
  store ptr @.str, ptr %2, align 8, !dbg !45, !tbaa !46
  %5 = load ptr, ptr %2, align 8, !dbg !49, !tbaa !46
  %6 = load ptr, ptr %2, align 8, !dbg !50, !tbaa !46
  %7 = call i64 @strlen(ptr noundef %6) #5, !dbg !51
  %8 = call i32 @crc32(ptr noundef %5, i64 noundef %7), !dbg !52
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %8), !dbg !53
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !54
    #dbg_declare(ptr %3, !37, !DIExpression(), !55)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !56
    #dbg_declare(ptr %4, !41, !DIExpression(), !57)
  store i32 0, ptr %4, align 4, !dbg !58, !tbaa !59
  br label %10, !dbg !56

10:                                               ; preds = %22, %0
  %11 = load i32, ptr %4, align 4, !dbg !60, !tbaa !59
  %12 = icmp slt i32 %11, 256, !dbg !62
  br i1 %12, label %14, label %13, !dbg !63

13:                                               ; preds = %10
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !64
  br label %25

14:                                               ; preds = %10
  %15 = load i32, ptr %4, align 4, !dbg !65, !tbaa !59
  %16 = mul nsw i32 %15, 37, !dbg !66
  %17 = add nsw i32 %16, 11, !dbg !67
  %18 = trunc i32 %17 to i8, !dbg !68
  %19 = load i32, ptr %4, align 4, !dbg !69, !tbaa !59
  %20 = sext i32 %19 to i64, !dbg !70
  %21 = getelementptr inbounds [256 x i8], ptr %3, i64 0, i64 %20, !dbg !70
  store i8 %18, ptr %21, align 1, !dbg !71, !tbaa !72
  br label %22, !dbg !73

22:                                               ; preds = %14
  %23 = load i32, ptr %4, align 4, !dbg !74, !tbaa !59
  %24 = add nsw i32 %23, 1, !dbg !75
  store i32 %24, ptr %4, align 4, !dbg !76, !tbaa !59
  br label %10, !dbg !64, !llvm.loop !77

25:                                               ; preds = %13
  %26 = getelementptr inbounds [256 x i8], ptr %3, i64 0, i64 0, !dbg !81
  %27 = call i32 @crc32(ptr noundef %26, i64 noundef 256), !dbg !82
  %28 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %27), !dbg !83
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !84
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !84
  ret i32 0, !dbg !85
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !86 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @crc32(ptr noundef %0, i64 noundef %1) #0 !dbg !91 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !46
    #dbg_declare(ptr %3, !99, !DIExpression(), !108)
  store i64 %1, ptr %4, align 8, !tbaa !109
    #dbg_declare(ptr %4, !100, !DIExpression(), !111)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !112
    #dbg_declare(ptr %5, !101, !DIExpression(), !113)
  store i32 -1, ptr %5, align 4, !dbg !114, !tbaa !59
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !115
    #dbg_declare(ptr %6, !102, !DIExpression(), !116)
  store i64 0, ptr %6, align 8, !dbg !117, !tbaa !109
  br label %9, !dbg !115

9:                                                ; preds = %38, %2
  %10 = load i64, ptr %6, align 8, !dbg !118, !tbaa !109
  %11 = load i64, ptr %4, align 8, !dbg !119, !tbaa !109
  %12 = icmp ult i64 %10, %11, !dbg !120
  br i1 %12, label %14, label %13, !dbg !121

13:                                               ; preds = %9
  store i32 2, ptr %7, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !122
  br label %41

14:                                               ; preds = %9
  %15 = load ptr, ptr %3, align 8, !dbg !123, !tbaa !46
  %16 = load i64, ptr %6, align 8, !dbg !124, !tbaa !109
  %17 = getelementptr inbounds nuw i8, ptr %15, i64 %16, !dbg !123
  %18 = load i8, ptr %17, align 1, !dbg !123, !tbaa !72
  %19 = zext i8 %18 to i32, !dbg !123
  %20 = load i32, ptr %5, align 4, !dbg !125, !tbaa !59
  %21 = xor i32 %20, %19, !dbg !126
  store i32 %21, ptr %5, align 4, !dbg !127, !tbaa !59
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !128
    #dbg_declare(ptr %8, !104, !DIExpression(), !129)
  store i32 0, ptr %8, align 4, !dbg !130, !tbaa !59
  br label %22, !dbg !128

22:                                               ; preds = %34, %14
  %23 = load i32, ptr %8, align 4, !dbg !131, !tbaa !59
  %24 = icmp slt i32 %23, 8, !dbg !133
  br i1 %24, label %26, label %25, !dbg !134

25:                                               ; preds = %22
  store i32 5, ptr %7, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !135
  br label %37

26:                                               ; preds = %22
  %27 = load i32, ptr %5, align 4, !dbg !136, !tbaa !59
  %28 = lshr i32 %27, 1, !dbg !137
  %29 = load i32, ptr %5, align 4, !dbg !138, !tbaa !59
  %30 = and i32 %29, 1, !dbg !139
  %31 = sub i32 0, %30, !dbg !140
  %32 = and i32 -306674912, %31, !dbg !141
  %33 = xor i32 %28, %32, !dbg !142
  store i32 %33, ptr %5, align 4, !dbg !143, !tbaa !59
  br label %34, !dbg !144

34:                                               ; preds = %26
  %35 = load i32, ptr %8, align 4, !dbg !145, !tbaa !59
  %36 = add nsw i32 %35, 1, !dbg !146
  store i32 %36, ptr %8, align 4, !dbg !147, !tbaa !59
  br label %22, !dbg !135, !llvm.loop !148

37:                                               ; preds = %25
  br label %38, !dbg !151

38:                                               ; preds = %37
  %39 = load i64, ptr %6, align 8, !dbg !152, !tbaa !109
  %40 = add i64 %39, 1, !dbg !153
  store i64 %40, ptr %6, align 8, !dbg !154, !tbaa !109
  br label %9, !dbg !122, !llvm.loop !155

41:                                               ; preds = %13
  %42 = load i32, ptr %5, align 4, !dbg !158, !tbaa !59
  %43 = xor i32 %42, -1, !dbg !159
  store i32 1, ptr %7, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !160
  ret i32 %43, !dbg !161
}

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !162 i64 @strlen(ptr noundef) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!18, !19, !20, !21, !22}
!llvm.ident = !{!23}
!llvm.errno.tbaa = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/crc32.c", directory: ".", checksumkind: CSK_MD5, checksum: "139296ab448fe3704d2ec00dae5ded1e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 352, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 44)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 6)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !17, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14, !16}
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !15, size: 64)
!15 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !16)
!16 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!17 = !{!0, !7}
!18 = !{i32 7, !"Dwarf Version", i32 5}
!19 = !{i32 2, !"Debug Info Version", i32 3}
!20 = !{i32 8, !"PIC Level", i32 2}
!21 = !{i32 7, !"PIE Level", i32 2}
!22 = !{i32 7, !"uwtable", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = !{!25, !26, i64 0}
!25 = !{!"__libc_errno", !26, i64 0}
!26 = !{!"int", !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C/C++ TBAA"}
!29 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !30, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !33, keyInstructions: true)
!30 = !DISubroutineType(types: !31)
!31 = !{!32}
!32 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!33 = !{!34, !37, !41}
!34 = !DILocalVariable(name: "s", scope: !29, file: !2, line: 12, type: !35)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!36 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!37 = !DILocalVariable(name: "buf", scope: !29, file: !2, line: 14, type: !38)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 2048, elements: !39)
!39 = !{!40}
!40 = !DISubrange(count: 256)
!41 = !DILocalVariable(name: "i", scope: !42, file: !2, line: 15, type: !32)
!42 = distinct !DILexicalBlock(scope: !29, file: !2, line: 15, column: 3)
!43 = !DILocation(line: 12, column: 3, scope: !29)
!44 = !DILocation(line: 12, column: 15, scope: !29)
!45 = !DILocation(line: 12, column: 15, scope: !29, atomGroup: 1, atomRank: 1)
!46 = !{!47, !47, i64 0}
!47 = !{!"p1 omnipotent char", !48, i64 0}
!48 = !{!"any pointer", !27, i64 0}
!49 = !DILocation(line: 13, column: 49, scope: !29)
!50 = !DILocation(line: 13, column: 59, scope: !29)
!51 = !DILocation(line: 13, column: 52, scope: !29)
!52 = !DILocation(line: 13, column: 20, scope: !29)
!53 = !DILocation(line: 13, column: 3, scope: !29)
!54 = !DILocation(line: 14, column: 3, scope: !29)
!55 = !DILocation(line: 14, column: 17, scope: !29)
!56 = !DILocation(line: 15, column: 8, scope: !42)
!57 = !DILocation(line: 15, column: 12, scope: !42)
!58 = !DILocation(line: 15, column: 12, scope: !42, atomGroup: 2, atomRank: 1)
!59 = !{!26, !26, i64 0}
!60 = !DILocation(line: 15, column: 19, scope: !61)
!61 = distinct !DILexicalBlock(scope: !42, file: !2, line: 15, column: 3)
!62 = !DILocation(line: 15, column: 21, scope: !61, atomGroup: 3, atomRank: 1)
!63 = !DILocation(line: 15, column: 3, scope: !42, atomGroup: 4, atomRank: 1)
!64 = !DILocation(line: 15, column: 3, scope: !61)
!65 = !DILocation(line: 15, column: 58, scope: !61)
!66 = !DILocation(line: 15, column: 60, scope: !61)
!67 = !DILocation(line: 15, column: 65, scope: !61, atomGroup: 5, atomRank: 3)
!68 = !DILocation(line: 15, column: 42, scope: !61, atomGroup: 5, atomRank: 2)
!69 = !DILocation(line: 15, column: 37, scope: !61)
!70 = !DILocation(line: 15, column: 33, scope: !61)
!71 = !DILocation(line: 15, column: 40, scope: !61, atomGroup: 5, atomRank: 1)
!72 = !{!27, !27, i64 0}
!73 = !DILocation(line: 15, column: 33, scope: !61, atomGroup: 7, atomRank: 1)
!74 = !DILocation(line: 15, column: 29, scope: !61)
!75 = !DILocation(line: 15, column: 29, scope: !61, atomGroup: 6, atomRank: 2)
!76 = !DILocation(line: 15, column: 29, scope: !61, atomGroup: 6, atomRank: 1)
!77 = distinct !{!77, !78, !79, !80}
!78 = !DILocation(line: 15, column: 3, scope: !42)
!79 = !DILocation(line: 15, column: 69, scope: !42)
!80 = !{!"llvm.loop.mustprogress"}
!81 = !DILocation(line: 16, column: 26, scope: !29)
!82 = !DILocation(line: 16, column: 20, scope: !29)
!83 = !DILocation(line: 16, column: 3, scope: !29)
!84 = !DILocation(line: 18, column: 1, scope: !29)
!85 = !DILocation(line: 17, column: 3, scope: !29, atomGroup: 9, atomRank: 1)
!86 = !DISubprogram(name: "printf", scope: !87, file: !87, line: 370, type: !88, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!87 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!88 = !DISubroutineType(types: !89)
!89 = !{!32, !90, null}
!90 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !35)
!91 = distinct !DISubprogram(name: "crc32", scope: !2, file: !2, line: 3, type: !92, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !98, keyInstructions: true)
!92 = !DISubroutineType(types: !93)
!93 = !{!94, !14, !95}
!94 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!95 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !96, line: 18, baseType: !97)
!96 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!97 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!98 = !{!99, !100, !101, !102, !104}
!99 = !DILocalVariable(name: "p", arg: 1, scope: !91, file: !2, line: 3, type: !14)
!100 = !DILocalVariable(name: "n", arg: 2, scope: !91, file: !2, line: 3, type: !95)
!101 = !DILocalVariable(name: "c", scope: !91, file: !2, line: 4, type: !94)
!102 = !DILocalVariable(name: "i", scope: !103, file: !2, line: 5, type: !95)
!103 = distinct !DILexicalBlock(scope: !91, file: !2, line: 5, column: 3)
!104 = !DILocalVariable(name: "k", scope: !105, file: !2, line: 7, type: !32)
!105 = distinct !DILexicalBlock(scope: !106, file: !2, line: 7, column: 5)
!106 = distinct !DILexicalBlock(scope: !107, file: !2, line: 5, column: 34)
!107 = distinct !DILexicalBlock(scope: !103, file: !2, line: 5, column: 3)
!108 = !DILocation(line: 3, column: 44, scope: !91)
!109 = !{!110, !110, i64 0}
!110 = !{!"long", !27, i64 0}
!111 = !DILocation(line: 3, column: 54, scope: !91)
!112 = !DILocation(line: 4, column: 3, scope: !91)
!113 = !DILocation(line: 4, column: 12, scope: !91)
!114 = !DILocation(line: 4, column: 12, scope: !91, atomGroup: 1, atomRank: 1)
!115 = !DILocation(line: 5, column: 8, scope: !103)
!116 = !DILocation(line: 5, column: 15, scope: !103)
!117 = !DILocation(line: 5, column: 15, scope: !103, atomGroup: 2, atomRank: 1)
!118 = !DILocation(line: 5, column: 22, scope: !107)
!119 = !DILocation(line: 5, column: 26, scope: !107)
!120 = !DILocation(line: 5, column: 24, scope: !107, atomGroup: 3, atomRank: 1)
!121 = !DILocation(line: 5, column: 3, scope: !103, atomGroup: 4, atomRank: 1)
!122 = !DILocation(line: 5, column: 3, scope: !107)
!123 = !DILocation(line: 6, column: 10, scope: !106)
!124 = !DILocation(line: 6, column: 12, scope: !106)
!125 = !DILocation(line: 6, column: 7, scope: !106)
!126 = !DILocation(line: 6, column: 7, scope: !106, atomGroup: 5, atomRank: 2)
!127 = !DILocation(line: 6, column: 7, scope: !106, atomGroup: 5, atomRank: 1)
!128 = !DILocation(line: 7, column: 10, scope: !105)
!129 = !DILocation(line: 7, column: 14, scope: !105)
!130 = !DILocation(line: 7, column: 14, scope: !105, atomGroup: 6, atomRank: 1)
!131 = !DILocation(line: 7, column: 21, scope: !132)
!132 = distinct !DILexicalBlock(scope: !105, file: !2, line: 7, column: 5)
!133 = !DILocation(line: 7, column: 23, scope: !132, atomGroup: 7, atomRank: 1)
!134 = !DILocation(line: 7, column: 5, scope: !105, atomGroup: 8, atomRank: 1)
!135 = !DILocation(line: 7, column: 5, scope: !132)
!136 = !DILocation(line: 7, column: 38, scope: !132)
!137 = !DILocation(line: 7, column: 40, scope: !132)
!138 = !DILocation(line: 7, column: 70, scope: !132)
!139 = !DILocation(line: 7, column: 72, scope: !132)
!140 = !DILocation(line: 7, column: 67, scope: !132)
!141 = !DILocation(line: 7, column: 61, scope: !132)
!142 = !DILocation(line: 7, column: 46, scope: !132, atomGroup: 9, atomRank: 2)
!143 = !DILocation(line: 7, column: 35, scope: !132, atomGroup: 9, atomRank: 1)
!144 = !DILocation(line: 7, column: 33, scope: !132, atomGroup: 11, atomRank: 1)
!145 = !DILocation(line: 7, column: 29, scope: !132)
!146 = !DILocation(line: 7, column: 29, scope: !132, atomGroup: 10, atomRank: 2)
!147 = !DILocation(line: 7, column: 29, scope: !132, atomGroup: 10, atomRank: 1)
!148 = distinct !{!148, !149, !150, !80}
!149 = !DILocation(line: 7, column: 5, scope: !105)
!150 = !DILocation(line: 7, column: 77, scope: !105)
!151 = !DILocation(line: 8, column: 3, scope: !106, atomGroup: 13, atomRank: 1)
!152 = !DILocation(line: 5, column: 30, scope: !107)
!153 = !DILocation(line: 5, column: 30, scope: !107, atomGroup: 12, atomRank: 2)
!154 = !DILocation(line: 5, column: 30, scope: !107, atomGroup: 12, atomRank: 1)
!155 = distinct !{!155, !156, !157, !80}
!156 = !DILocation(line: 5, column: 3, scope: !103)
!157 = !DILocation(line: 8, column: 3, scope: !103)
!158 = !DILocation(line: 9, column: 11, scope: !91)
!159 = !DILocation(line: 9, column: 10, scope: !91, atomGroup: 15, atomRank: 2)
!160 = !DILocation(line: 10, column: 1, scope: !91)
!161 = !DILocation(line: 9, column: 3, scope: !91, atomGroup: 15, atomRank: 1)
!162 = !DISubprogram(name: "strlen", scope: !163, file: !163, line: 439, type: !164, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!163 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!164 = !DISubroutineType(types: !165)
!165 = !{!97, !35}
