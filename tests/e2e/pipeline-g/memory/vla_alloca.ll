; @source: tests/e2e/src/memory/vla_alloca.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/vla_alloca.c'
source_filename = "tests/e2e/src/memory/vla_alloca.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !28
    #dbg_declare(ptr %2, !25, !DIExpression(), !29)
  store i32 0, ptr %2, align 4, !dbg !30, !tbaa !31
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !32
    #dbg_declare(ptr %3, !26, !DIExpression(), !33)
  store i32 1, ptr %3, align 4, !dbg !34, !tbaa !31
  br label %4, !dbg !32

4:                                                ; preds = %16, %0
  %5 = load i32, ptr %3, align 4, !dbg !35, !tbaa !31
  %6 = icmp slt i32 %5, 40, !dbg !37
  br i1 %6, label %8, label %7, !dbg !38

7:                                                ; preds = %4
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !39
  br label %19

8:                                                ; preds = %4
  %9 = load i32, ptr %3, align 4, !dbg !40, !tbaa !31
  %10 = call i32 @f(i32 noundef %9), !dbg !42
  %11 = load i32, ptr %2, align 4, !dbg !43, !tbaa !31
  %12 = add nsw i32 %11, %10, !dbg !44
  store i32 %12, ptr %2, align 4, !dbg !45, !tbaa !31
  %13 = load i32, ptr %3, align 4, !dbg !46, !tbaa !31
  %14 = call i32 @f(i32 noundef %13), !dbg !47
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14), !dbg !48
  br label %16, !dbg !49

16:                                               ; preds = %8
  %17 = load i32, ptr %3, align 4, !dbg !50, !tbaa !31
  %18 = add nsw i32 %17, 5, !dbg !51
  store i32 %18, ptr %3, align 4, !dbg !52, !tbaa !31
  br label %4, !dbg !39, !llvm.loop !53

19:                                               ; preds = %7
  %20 = load i32, ptr %2, align 4, !dbg !57, !tbaa !31
  %21 = and i32 %20, 255, !dbg !58
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !59
  ret i32 %21, !dbg !60
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @f(i32 noundef %0) #0 !dbg !61 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !31
    #dbg_declare(ptr %2, !65, !DIExpression(), !77)
  %8 = load i32, ptr %2, align 4, !dbg !78, !tbaa !31
  %9 = zext i32 %8 to i64, !dbg !79
  %10 = call ptr @llvm.stacksave.p0(), !dbg !79
  store ptr %10, ptr %3, align 8, !dbg !79
  %11 = alloca i32, i64 %9, align 16, !dbg !79
  store i64 %9, ptr %4, align 8, !dbg !79
    #dbg_declare(ptr %4, !66, !DIExpression(), !80)
    #dbg_declare(ptr %11, !68, !DIExpression(), !81)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !82
    #dbg_declare(ptr %5, !72, !DIExpression(), !83)
  store i32 0, ptr %5, align 4, !dbg !84, !tbaa !31
  br label %12, !dbg !82

12:                                               ; preds = %23, %1
  %13 = load i32, ptr %5, align 4, !dbg !85, !tbaa !31
  %14 = load i32, ptr %2, align 4, !dbg !87, !tbaa !31
  %15 = icmp slt i32 %13, %14, !dbg !88
  br i1 %15, label %17, label %16, !dbg !89

16:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !90
  br label %26

17:                                               ; preds = %12
  %18 = load i32, ptr %5, align 4, !dbg !91, !tbaa !31
  %19 = mul nsw i32 %18, 3, !dbg !92
  %20 = load i32, ptr %5, align 4, !dbg !93, !tbaa !31
  %21 = sext i32 %20 to i64, !dbg !94
  %22 = getelementptr inbounds i32, ptr %11, i64 %21, !dbg !94
  store i32 %19, ptr %22, align 4, !dbg !95, !tbaa !31
  br label %23, !dbg !96

23:                                               ; preds = %17
  %24 = load i32, ptr %5, align 4, !dbg !97, !tbaa !31
  %25 = add nsw i32 %24, 1, !dbg !98
  store i32 %25, ptr %5, align 4, !dbg !99, !tbaa !31
  br label %12, !dbg !90, !llvm.loop !100

26:                                               ; preds = %16
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !103
    #dbg_declare(ptr %6, !74, !DIExpression(), !104)
  store i32 0, ptr %6, align 4, !dbg !105, !tbaa !31
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !106
    #dbg_declare(ptr %7, !75, !DIExpression(), !107)
  store i32 0, ptr %7, align 4, !dbg !108, !tbaa !31
  br label %27, !dbg !106

27:                                               ; preds = %44, %26
  %28 = load i32, ptr %7, align 4, !dbg !109, !tbaa !31
  %29 = load i32, ptr %2, align 4, !dbg !111, !tbaa !31
  %30 = icmp slt i32 %28, %29, !dbg !112
  br i1 %30, label %32, label %31, !dbg !113

31:                                               ; preds = %27
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !114
  br label %47

32:                                               ; preds = %27
  %33 = load i32, ptr %2, align 4, !dbg !115, !tbaa !31
  %34 = sub nsw i32 %33, 1, !dbg !116
  %35 = load i32, ptr %7, align 4, !dbg !117, !tbaa !31
  %36 = sub nsw i32 %34, %35, !dbg !118
  %37 = sext i32 %36 to i64, !dbg !119
  %38 = getelementptr inbounds i32, ptr %11, i64 %37, !dbg !119
  %39 = load i32, ptr %38, align 4, !dbg !119, !tbaa !31
  %40 = load i32, ptr %7, align 4, !dbg !120, !tbaa !31
  %41 = mul nsw i32 %39, %40, !dbg !121
  %42 = load i32, ptr %6, align 4, !dbg !122, !tbaa !31
  %43 = add nsw i32 %42, %41, !dbg !123
  store i32 %43, ptr %6, align 4, !dbg !124, !tbaa !31
  br label %44, !dbg !125

44:                                               ; preds = %32
  %45 = load i32, ptr %7, align 4, !dbg !126, !tbaa !31
  %46 = add nsw i32 %45, 1, !dbg !127
  store i32 %46, ptr %7, align 4, !dbg !128, !tbaa !31
  br label %27, !dbg !114, !llvm.loop !129

47:                                               ; preds = %31
  %48 = load i32, ptr %6, align 4, !dbg !132, !tbaa !31
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !133
  %49 = load ptr, ptr %3, align 8, !dbg !133
  call void @llvm.stackrestore.p0(ptr %49), !dbg !133
  ret i32 %48, !dbg !134
}

declare !dbg !135 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #3

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/vla_alloca.c", directory: ".", checksumkind: CSK_MD5, checksum: "29d34de56abf050abe94f56fbe4260da")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !21, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26}
!25 = !DILocalVariable(name: "t", scope: !20, file: !2, line: 10, type: !23)
!26 = !DILocalVariable(name: "n", scope: !27, file: !2, line: 11, type: !23)
!27 = distinct !DILexicalBlock(scope: !20, file: !2, line: 11, column: 3)
!28 = !DILocation(line: 10, column: 3, scope: !20)
!29 = !DILocation(line: 10, column: 7, scope: !20)
!30 = !DILocation(line: 10, column: 7, scope: !20, atomGroup: 1, atomRank: 1)
!31 = !{!17, !17, i64 0}
!32 = !DILocation(line: 11, column: 8, scope: !27)
!33 = !DILocation(line: 11, column: 12, scope: !27)
!34 = !DILocation(line: 11, column: 12, scope: !27, atomGroup: 2, atomRank: 1)
!35 = !DILocation(line: 11, column: 19, scope: !36)
!36 = distinct !DILexicalBlock(scope: !27, file: !2, line: 11, column: 3)
!37 = !DILocation(line: 11, column: 21, scope: !36, atomGroup: 3, atomRank: 1)
!38 = !DILocation(line: 11, column: 3, scope: !27, atomGroup: 4, atomRank: 1)
!39 = !DILocation(line: 11, column: 3, scope: !36)
!40 = !DILocation(line: 11, column: 44, scope: !41)
!41 = distinct !DILexicalBlock(scope: !36, file: !2, line: 11, column: 35)
!42 = !DILocation(line: 11, column: 42, scope: !41)
!43 = !DILocation(line: 11, column: 39, scope: !41)
!44 = !DILocation(line: 11, column: 39, scope: !41, atomGroup: 5, atomRank: 2)
!45 = !DILocation(line: 11, column: 39, scope: !41, atomGroup: 5, atomRank: 1)
!46 = !DILocation(line: 11, column: 65, scope: !41)
!47 = !DILocation(line: 11, column: 63, scope: !41)
!48 = !DILocation(line: 11, column: 48, scope: !41)
!49 = !DILocation(line: 11, column: 70, scope: !41, atomGroup: 7, atomRank: 1)
!50 = !DILocation(line: 11, column: 29, scope: !36)
!51 = !DILocation(line: 11, column: 29, scope: !36, atomGroup: 6, atomRank: 2)
!52 = !DILocation(line: 11, column: 29, scope: !36, atomGroup: 6, atomRank: 1)
!53 = distinct !{!53, !54, !55, !56}
!54 = !DILocation(line: 11, column: 3, scope: !27)
!55 = !DILocation(line: 11, column: 70, scope: !27)
!56 = !{!"llvm.loop.mustprogress"}
!57 = !DILocation(line: 12, column: 10, scope: !20)
!58 = !DILocation(line: 12, column: 12, scope: !20, atomGroup: 9, atomRank: 2)
!59 = !DILocation(line: 13, column: 1, scope: !20)
!60 = !DILocation(line: 12, column: 3, scope: !20, atomGroup: 9, atomRank: 1)
!61 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !62, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !64, keyInstructions: true)
!62 = !DISubroutineType(types: !63)
!63 = !{!23, !23}
!64 = !{!65, !66, !68, !72, !74, !75}
!65 = !DILocalVariable(name: "n", arg: 1, scope: !61, file: !2, line: 2, type: !23)
!66 = !DILocalVariable(name: "__vla_expr0", scope: !61, type: !67, flags: DIFlagArtificial)
!67 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!68 = !DILocalVariable(name: "vla", scope: !61, file: !2, line: 3, type: !69)
!69 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, elements: !70)
!70 = !{!71}
!71 = !DISubrange(count: !66)
!72 = !DILocalVariable(name: "i", scope: !73, file: !2, line: 4, type: !23)
!73 = distinct !DILexicalBlock(scope: !61, file: !2, line: 4, column: 3)
!74 = !DILocalVariable(name: "s", scope: !61, file: !2, line: 5, type: !23)
!75 = !DILocalVariable(name: "i", scope: !76, file: !2, line: 6, type: !23)
!76 = distinct !DILexicalBlock(scope: !61, file: !2, line: 6, column: 3)
!77 = !DILocation(line: 2, column: 18, scope: !61)
!78 = !DILocation(line: 3, column: 11, scope: !61)
!79 = !DILocation(line: 3, column: 3, scope: !61)
!80 = !DILocation(line: 0, scope: !61)
!81 = !DILocation(line: 3, column: 7, scope: !61)
!82 = !DILocation(line: 4, column: 8, scope: !73)
!83 = !DILocation(line: 4, column: 12, scope: !73)
!84 = !DILocation(line: 4, column: 12, scope: !73, atomGroup: 1, atomRank: 1)
!85 = !DILocation(line: 4, column: 19, scope: !86)
!86 = distinct !DILexicalBlock(scope: !73, file: !2, line: 4, column: 3)
!87 = !DILocation(line: 4, column: 23, scope: !86)
!88 = !DILocation(line: 4, column: 21, scope: !86, atomGroup: 2, atomRank: 1)
!89 = !DILocation(line: 4, column: 3, scope: !73, atomGroup: 3, atomRank: 1)
!90 = !DILocation(line: 4, column: 3, scope: !86)
!91 = !DILocation(line: 4, column: 40, scope: !86)
!92 = !DILocation(line: 4, column: 42, scope: !86, atomGroup: 4, atomRank: 2)
!93 = !DILocation(line: 4, column: 35, scope: !86)
!94 = !DILocation(line: 4, column: 31, scope: !86)
!95 = !DILocation(line: 4, column: 38, scope: !86, atomGroup: 4, atomRank: 1)
!96 = !DILocation(line: 4, column: 31, scope: !86, atomGroup: 6, atomRank: 1)
!97 = !DILocation(line: 4, column: 27, scope: !86)
!98 = !DILocation(line: 4, column: 27, scope: !86, atomGroup: 5, atomRank: 2)
!99 = !DILocation(line: 4, column: 27, scope: !86, atomGroup: 5, atomRank: 1)
!100 = distinct !{!100, !101, !102, !56}
!101 = !DILocation(line: 4, column: 3, scope: !73)
!102 = !DILocation(line: 4, column: 44, scope: !73)
!103 = !DILocation(line: 5, column: 3, scope: !61)
!104 = !DILocation(line: 5, column: 7, scope: !61)
!105 = !DILocation(line: 5, column: 7, scope: !61, atomGroup: 7, atomRank: 1)
!106 = !DILocation(line: 6, column: 8, scope: !76)
!107 = !DILocation(line: 6, column: 12, scope: !76)
!108 = !DILocation(line: 6, column: 12, scope: !76, atomGroup: 8, atomRank: 1)
!109 = !DILocation(line: 6, column: 19, scope: !110)
!110 = distinct !DILexicalBlock(scope: !76, file: !2, line: 6, column: 3)
!111 = !DILocation(line: 6, column: 23, scope: !110)
!112 = !DILocation(line: 6, column: 21, scope: !110, atomGroup: 9, atomRank: 1)
!113 = !DILocation(line: 6, column: 3, scope: !76, atomGroup: 10, atomRank: 1)
!114 = !DILocation(line: 6, column: 3, scope: !110)
!115 = !DILocation(line: 6, column: 40, scope: !110)
!116 = !DILocation(line: 6, column: 42, scope: !110)
!117 = !DILocation(line: 6, column: 48, scope: !110)
!118 = !DILocation(line: 6, column: 46, scope: !110)
!119 = !DILocation(line: 6, column: 36, scope: !110)
!120 = !DILocation(line: 6, column: 53, scope: !110)
!121 = !DILocation(line: 6, column: 51, scope: !110)
!122 = !DILocation(line: 6, column: 33, scope: !110)
!123 = !DILocation(line: 6, column: 33, scope: !110, atomGroup: 11, atomRank: 2)
!124 = !DILocation(line: 6, column: 33, scope: !110, atomGroup: 11, atomRank: 1)
!125 = !DILocation(line: 6, column: 31, scope: !110, atomGroup: 13, atomRank: 1)
!126 = !DILocation(line: 6, column: 27, scope: !110)
!127 = !DILocation(line: 6, column: 27, scope: !110, atomGroup: 12, atomRank: 2)
!128 = !DILocation(line: 6, column: 27, scope: !110, atomGroup: 12, atomRank: 1)
!129 = distinct !{!129, !130, !131, !56}
!130 = !DILocation(line: 6, column: 3, scope: !76)
!131 = !DILocation(line: 6, column: 53, scope: !76)
!132 = !DILocation(line: 7, column: 10, scope: !61, atomGroup: 15, atomRank: 2)
!133 = !DILocation(line: 8, column: 1, scope: !61)
!134 = !DILocation(line: 8, column: 1, scope: !61, atomGroup: 15, atomRank: 1)
!135 = !DISubprogram(name: "printf", scope: !136, file: !136, line: 370, type: !137, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!136 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!137 = !DISubroutineType(types: !138)
!138 = !{!23, !139, null}
!139 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !140)
!140 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !141, size: 64)
!141 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
