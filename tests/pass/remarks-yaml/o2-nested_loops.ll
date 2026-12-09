; YAML optimization-remark files of the whole -O2 / -O3 pipelines on a clang -g module (a copy of tests/e2e/pipeline-g/control/nested_loops.ll).
; @opt-files: -O2 -pass-remarks-output=lit-tmp.yaml
; @opt-files: '-passes=default<O3>' -pass-remarks-output=lit-tmp.yaml -pass-remarks-with-hotness
; ModuleID = 'tests/e2e/src/control/nested_loops.c'
source_filename = "tests/e2e/src/control/nested_loops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !41
    #dbg_declare(ptr %2, !30, !DIExpression(), !42)
  store i64 0, ptr %2, align 8, !dbg !43, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !46
    #dbg_declare(ptr %3, !32, !DIExpression(), !47)
  store i32 0, ptr %3, align 4, !dbg !48, !tbaa !49
  br label %8, !dbg !46

8:                                                ; preds = %41, %0
  %9 = load i32, ptr %3, align 4, !dbg !50, !tbaa !49
  %10 = icmp slt i32 %9, 20, !dbg !51
  br i1 %10, label %12, label %11, !dbg !52

11:                                               ; preds = %8
  store i32 2, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !53
  br label %44

12:                                               ; preds = %8
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !54
    #dbg_declare(ptr %5, !34, !DIExpression(), !55)
  %13 = load i32, ptr %3, align 4, !dbg !56, !tbaa !49
  store i32 %13, ptr %5, align 4, !dbg !57, !tbaa !49
  br label %14, !dbg !54

14:                                               ; preds = %37, %12
  %15 = load i32, ptr %5, align 4, !dbg !58, !tbaa !49
  %16 = icmp slt i32 %15, 20, !dbg !59
  br i1 %16, label %18, label %17, !dbg !60

17:                                               ; preds = %14
  store i32 5, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !61
  br label %40

18:                                               ; preds = %14
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !62
    #dbg_declare(ptr %6, !37, !DIExpression(), !63)
  store i32 0, ptr %6, align 4, !dbg !64, !tbaa !49
  br label %19, !dbg !62

19:                                               ; preds = %33, %18
  %20 = load i32, ptr %6, align 4, !dbg !65, !tbaa !49
  %21 = load i32, ptr %5, align 4, !dbg !67, !tbaa !49
  %22 = icmp slt i32 %20, %21, !dbg !68
  br i1 %22, label %24, label %23, !dbg !69

23:                                               ; preds = %19
  store i32 8, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !70
  br label %36

24:                                               ; preds = %19
  %25 = load i32, ptr %3, align 4, !dbg !71, !tbaa !49
  %26 = load i32, ptr %5, align 4, !dbg !72, !tbaa !49
  %27 = mul nsw i32 %25, %26, !dbg !73
  %28 = load i32, ptr %6, align 4, !dbg !74, !tbaa !49
  %29 = sub nsw i32 %27, %28, !dbg !75
  %30 = sext i32 %29 to i64, !dbg !71
  %31 = load i64, ptr %2, align 8, !dbg !76, !tbaa !44
  %32 = add nsw i64 %31, %30, !dbg !77
  store i64 %32, ptr %2, align 8, !dbg !78, !tbaa !44
  br label %33, !dbg !79

33:                                               ; preds = %24
  %34 = load i32, ptr %6, align 4, !dbg !80, !tbaa !49
  %35 = add nsw i32 %34, 2, !dbg !81
  store i32 %35, ptr %6, align 4, !dbg !82, !tbaa !49
  br label %19, !dbg !70, !llvm.loop !83

36:                                               ; preds = %23
  br label %37, !dbg !87

37:                                               ; preds = %36
  %38 = load i32, ptr %5, align 4, !dbg !88, !tbaa !49
  %39 = add nsw i32 %38, 1, !dbg !89
  store i32 %39, ptr %5, align 4, !dbg !90, !tbaa !49
  br label %14, !dbg !61, !llvm.loop !91

40:                                               ; preds = %17
  br label %41, !dbg !94

41:                                               ; preds = %40
  %42 = load i32, ptr %3, align 4, !dbg !95, !tbaa !49
  %43 = add nsw i32 %42, 1, !dbg !96
  store i32 %43, ptr %3, align 4, !dbg !97, !tbaa !49
  br label %8, !dbg !53, !llvm.loop !98

44:                                               ; preds = %11
  %45 = load i64, ptr %2, align 8, !dbg !101, !tbaa !44
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %45), !dbg !102
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !103
    #dbg_declare(ptr %7, !40, !DIExpression(), !104)
  store i32 0, ptr %7, align 4, !dbg !105, !tbaa !49
  br label %47, !dbg !106

47:                                               ; preds = %50, %44
  %48 = load i32, ptr %7, align 4, !dbg !107, !tbaa !49
  %49 = add nsw i32 %48, 3, !dbg !109
  store i32 %49, ptr %7, align 4, !dbg !110, !tbaa !49
  br label %50, !dbg !111

50:                                               ; preds = %47
  %51 = load i32, ptr %7, align 4, !dbg !112, !tbaa !49
  %52 = icmp slt i32 %51, 100, !dbg !113
  br i1 %52, label %47, label %53, !dbg !114, !llvm.loop !115

53:                                               ; preds = %50
  %54 = load i32, ptr %7, align 4, !dbg !117, !tbaa !49
  %55 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %54), !dbg !118
  store i32 0, ptr %1, align 4, !dbg !119
  store i32 1, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !120
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !120
  %56 = load i32, ptr %1, align 4, !dbg !121
  ret i32 %56, !dbg !122
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !123 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/nested_loops.c", directory: ".", checksumkind: CSK_MD5, checksum: "984a0b20e02e702a9ca867613bc790fd")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 4)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !26, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !32, !34, !37, !40}
!30 = !DILocalVariable(name: "total", scope: !25, file: !2, line: 3, type: !31)
!31 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!32 = !DILocalVariable(name: "i", scope: !33, file: !2, line: 4, type: !28)
!33 = distinct !DILexicalBlock(scope: !25, file: !2, line: 4, column: 3)
!34 = !DILocalVariable(name: "j", scope: !35, file: !2, line: 5, type: !28)
!35 = distinct !DILexicalBlock(scope: !36, file: !2, line: 5, column: 5)
!36 = distinct !DILexicalBlock(scope: !33, file: !2, line: 4, column: 3)
!37 = !DILocalVariable(name: "k", scope: !38, file: !2, line: 6, type: !28)
!38 = distinct !DILexicalBlock(scope: !39, file: !2, line: 6, column: 7)
!39 = distinct !DILexicalBlock(scope: !35, file: !2, line: 5, column: 5)
!40 = !DILocalVariable(name: "d", scope: !25, file: !2, line: 9, type: !28)
!41 = !DILocation(line: 3, column: 3, scope: !25)
!42 = !DILocation(line: 3, column: 8, scope: !25)
!43 = !DILocation(line: 3, column: 8, scope: !25, atomGroup: 1, atomRank: 1)
!44 = !{!45, !45, i64 0}
!45 = !{!"long", !23, i64 0}
!46 = !DILocation(line: 4, column: 8, scope: !33)
!47 = !DILocation(line: 4, column: 12, scope: !33)
!48 = !DILocation(line: 4, column: 12, scope: !33, atomGroup: 2, atomRank: 1)
!49 = !{!22, !22, i64 0}
!50 = !DILocation(line: 4, column: 19, scope: !36)
!51 = !DILocation(line: 4, column: 21, scope: !36, atomGroup: 3, atomRank: 1)
!52 = !DILocation(line: 4, column: 3, scope: !33, atomGroup: 4, atomRank: 1)
!53 = !DILocation(line: 4, column: 3, scope: !36)
!54 = !DILocation(line: 5, column: 10, scope: !35)
!55 = !DILocation(line: 5, column: 14, scope: !35)
!56 = !DILocation(line: 5, column: 18, scope: !35, atomGroup: 5, atomRank: 2)
!57 = !DILocation(line: 5, column: 14, scope: !35, atomGroup: 5, atomRank: 1)
!58 = !DILocation(line: 5, column: 21, scope: !39)
!59 = !DILocation(line: 5, column: 23, scope: !39, atomGroup: 6, atomRank: 1)
!60 = !DILocation(line: 5, column: 5, scope: !35, atomGroup: 7, atomRank: 1)
!61 = !DILocation(line: 5, column: 5, scope: !39)
!62 = !DILocation(line: 6, column: 12, scope: !38)
!63 = !DILocation(line: 6, column: 16, scope: !38)
!64 = !DILocation(line: 6, column: 16, scope: !38, atomGroup: 8, atomRank: 1)
!65 = !DILocation(line: 6, column: 23, scope: !66)
!66 = distinct !DILexicalBlock(scope: !38, file: !2, line: 6, column: 7)
!67 = !DILocation(line: 6, column: 27, scope: !66)
!68 = !DILocation(line: 6, column: 25, scope: !66, atomGroup: 9, atomRank: 1)
!69 = !DILocation(line: 6, column: 7, scope: !38, atomGroup: 10, atomRank: 1)
!70 = !DILocation(line: 6, column: 7, scope: !66)
!71 = !DILocation(line: 7, column: 18, scope: !66)
!72 = !DILocation(line: 7, column: 22, scope: !66)
!73 = !DILocation(line: 7, column: 20, scope: !66)
!74 = !DILocation(line: 7, column: 26, scope: !66)
!75 = !DILocation(line: 7, column: 24, scope: !66)
!76 = !DILocation(line: 7, column: 15, scope: !66)
!77 = !DILocation(line: 7, column: 15, scope: !66, atomGroup: 11, atomRank: 2)
!78 = !DILocation(line: 7, column: 15, scope: !66, atomGroup: 11, atomRank: 1)
!79 = !DILocation(line: 7, column: 9, scope: !66, atomGroup: 13, atomRank: 1)
!80 = !DILocation(line: 6, column: 32, scope: !66)
!81 = !DILocation(line: 6, column: 32, scope: !66, atomGroup: 12, atomRank: 2)
!82 = !DILocation(line: 6, column: 32, scope: !66, atomGroup: 12, atomRank: 1)
!83 = distinct !{!83, !84, !85, !86}
!84 = !DILocation(line: 6, column: 7, scope: !38)
!85 = !DILocation(line: 7, column: 26, scope: !38)
!86 = !{!"llvm.loop.mustprogress"}
!87 = !DILocation(line: 7, column: 26, scope: !38, atomGroup: 15, atomRank: 1)
!88 = !DILocation(line: 5, column: 30, scope: !39)
!89 = !DILocation(line: 5, column: 30, scope: !39, atomGroup: 14, atomRank: 2)
!90 = !DILocation(line: 5, column: 30, scope: !39, atomGroup: 14, atomRank: 1)
!91 = distinct !{!91, !92, !93, !86}
!92 = !DILocation(line: 5, column: 5, scope: !35)
!93 = !DILocation(line: 7, column: 26, scope: !35)
!94 = !DILocation(line: 7, column: 26, scope: !35, atomGroup: 17, atomRank: 1)
!95 = !DILocation(line: 4, column: 28, scope: !36)
!96 = !DILocation(line: 4, column: 28, scope: !36, atomGroup: 16, atomRank: 2)
!97 = !DILocation(line: 4, column: 28, scope: !36, atomGroup: 16, atomRank: 1)
!98 = distinct !{!98, !99, !100, !86}
!99 = !DILocation(line: 4, column: 3, scope: !33)
!100 = !DILocation(line: 7, column: 26, scope: !33)
!101 = !DILocation(line: 8, column: 19, scope: !25)
!102 = !DILocation(line: 8, column: 3, scope: !25)
!103 = !DILocation(line: 9, column: 3, scope: !25)
!104 = !DILocation(line: 9, column: 7, scope: !25)
!105 = !DILocation(line: 9, column: 7, scope: !25, atomGroup: 18, atomRank: 1)
!106 = !DILocation(line: 10, column: 3, scope: !25)
!107 = !DILocation(line: 10, column: 10, scope: !108)
!108 = distinct !DILexicalBlock(scope: !25, file: !2, line: 10, column: 6)
!109 = !DILocation(line: 10, column: 10, scope: !108, atomGroup: 19, atomRank: 2)
!110 = !DILocation(line: 10, column: 10, scope: !108, atomGroup: 19, atomRank: 1)
!111 = !DILocation(line: 10, column: 16, scope: !108)
!112 = !DILocation(line: 10, column: 25, scope: !25)
!113 = !DILocation(line: 10, column: 27, scope: !25, atomGroup: 20, atomRank: 1)
!114 = !DILocation(line: 10, column: 16, scope: !108, atomGroup: 21, atomRank: 1)
!115 = distinct !{!115, !106, !116, !86}
!116 = !DILocation(line: 10, column: 32, scope: !25)
!117 = !DILocation(line: 11, column: 18, scope: !25)
!118 = !DILocation(line: 11, column: 3, scope: !25)
!119 = !DILocation(line: 12, column: 3, scope: !25, atomGroup: 22, atomRank: 1)
!120 = !DILocation(line: 13, column: 1, scope: !25)
!121 = !DILocation(line: 13, column: 1, scope: !25, atomGroup: 23, atomRank: 2)
!122 = !DILocation(line: 13, column: 1, scope: !25, atomGroup: 23, atomRank: 1)
!123 = !DISubprogram(name: "printf", scope: !124, file: !124, line: 370, type: !125, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!124 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!125 = !DISubroutineType(types: !126)
!126 = !{!28, !127, null}
!127 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !128)
!128 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !129, size: 64)
!129 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
