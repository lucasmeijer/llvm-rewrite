; @source: tests/e2e/src/control/break_continue_goto.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/break_continue_goto.c'
source_filename = "tests/e2e/src/control/break_continue_goto.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !36
    #dbg_declare(ptr %2, !30, !DIExpression(), !37)
  store i32 0, ptr %2, align 4, !dbg !38, !tbaa !39
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !40
    #dbg_declare(ptr %3, !31, !DIExpression(), !41)
  store i32 0, ptr %3, align 4, !dbg !42, !tbaa !39
  br label %7, !dbg !40

7:                                                ; preds = %24, %0
  %8 = load i32, ptr %3, align 4, !dbg !43, !tbaa !39
  %9 = icmp slt i32 %8, 100, !dbg !45
  br i1 %9, label %11, label %10, !dbg !46

10:                                               ; preds = %7
  store i32 2, ptr %4, align 4
  br label %27, !dbg !47

11:                                               ; preds = %7
  %12 = load i32, ptr %3, align 4, !dbg !48, !tbaa !39
  %13 = srem i32 %12, 3, !dbg !51
  %14 = icmp eq i32 %13, 0, !dbg !52
  br i1 %14, label %15, label %16, !dbg !53

15:                                               ; preds = %11
  br label %24, !dbg !54

16:                                               ; preds = %11
  %17 = load i32, ptr %3, align 4, !dbg !55, !tbaa !39
  %18 = icmp sgt i32 %17, 50, !dbg !57
  br i1 %18, label %19, label %20, !dbg !58

19:                                               ; preds = %16
  store i32 2, ptr %4, align 4
  br label %27, !dbg !59

20:                                               ; preds = %16
  %21 = load i32, ptr %3, align 4, !dbg !60, !tbaa !39
  %22 = load i32, ptr %2, align 4, !dbg !61, !tbaa !39
  %23 = add nsw i32 %22, %21, !dbg !62
  store i32 %23, ptr %2, align 4, !dbg !63, !tbaa !39
  br label %24, !dbg !64

24:                                               ; preds = %20, %15
  %25 = load i32, ptr %3, align 4, !dbg !65, !tbaa !39
  %26 = add nsw i32 %25, 1, !dbg !66
  store i32 %26, ptr %3, align 4, !dbg !67, !tbaa !39
  br label %7, !dbg !68, !llvm.loop !69

27:                                               ; preds = %19, %10
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !68
  br label %28

28:                                               ; preds = %27
  %29 = load i32, ptr %2, align 4, !dbg !72, !tbaa !39
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %29), !dbg !73
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !74
    #dbg_declare(ptr %5, !33, !DIExpression(), !75)
  store i32 0, ptr %5, align 4, !dbg !76, !tbaa !39
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !74
    #dbg_declare(ptr %6, !34, !DIExpression(), !77)
  store i32 0, ptr %5, align 4, !dbg !78, !tbaa !39
  br label %31, !dbg !80

31:                                               ; preds = %49, %28
  %32 = load i32, ptr %5, align 4, !dbg !81, !tbaa !39
  %33 = icmp slt i32 %32, 10, !dbg !83
  br i1 %33, label %34, label %52, !dbg !84

34:                                               ; preds = %31
  store i32 0, ptr %6, align 4, !dbg !85, !tbaa !39
  br label %35, !dbg !87

35:                                               ; preds = %45, %34
  %36 = load i32, ptr %6, align 4, !dbg !88, !tbaa !39
  %37 = icmp slt i32 %36, 10, !dbg !90
  br i1 %37, label %38, label %48, !dbg !91

38:                                               ; preds = %35
  %39 = load i32, ptr %5, align 4, !dbg !92, !tbaa !39
  %40 = load i32, ptr %6, align 4, !dbg !94, !tbaa !39
  %41 = mul nsw i32 %39, %40, !dbg !95
  %42 = icmp eq i32 %41, 42, !dbg !96
  br i1 %42, label %43, label %44, !dbg !97

43:                                               ; preds = %38
  br label %53, !dbg !98

44:                                               ; preds = %38
  br label %45, !dbg !99

45:                                               ; preds = %44
  %46 = load i32, ptr %6, align 4, !dbg !100, !tbaa !39
  %47 = add nsw i32 %46, 1, !dbg !101
  store i32 %47, ptr %6, align 4, !dbg !102, !tbaa !39
  br label %35, !dbg !103, !llvm.loop !104

48:                                               ; preds = %35
  br label %49, !dbg !107

49:                                               ; preds = %48
  %50 = load i32, ptr %5, align 4, !dbg !108, !tbaa !39
  %51 = add nsw i32 %50, 1, !dbg !109
  store i32 %51, ptr %5, align 4, !dbg !110, !tbaa !39
  br label %31, !dbg !111, !llvm.loop !112

52:                                               ; preds = %31
  store i32 1, ptr %1, align 4, !dbg !115
  store i32 1, ptr %4, align 4
  br label %57, !dbg !115

53:                                               ; preds = %43
    #dbg_label(!35, !116)
  %54 = load i32, ptr %5, align 4, !dbg !117, !tbaa !39
  %55 = load i32, ptr %6, align 4, !dbg !118, !tbaa !39
  %56 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %54, i32 noundef %55), !dbg !119
  store i32 0, ptr %1, align 4, !dbg !120
  store i32 1, ptr %4, align 4
  br label %57, !dbg !120

57:                                               ; preds = %53, %52
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !121
  %58 = load i32, ptr %1, align 4, !dbg !122
  ret i32 %58, !dbg !123
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !124 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/break_continue_goto.c", directory: ".", checksumkind: CSK_MD5, checksum: "eff56db19803eea6b2b20b8367c088e1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 7)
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
!29 = !{!30, !31, !33, !34, !35}
!30 = !DILocalVariable(name: "s", scope: !25, file: !2, line: 3, type: !28)
!31 = !DILocalVariable(name: "i", scope: !32, file: !2, line: 4, type: !28)
!32 = distinct !DILexicalBlock(scope: !25, file: !2, line: 4, column: 3)
!33 = !DILocalVariable(name: "i", scope: !25, file: !2, line: 10, type: !28)
!34 = !DILocalVariable(name: "j", scope: !25, file: !2, line: 10, type: !28)
!35 = !DILabel(scope: !25, name: "found", file: !2, line: 15, column: 1)
!36 = !DILocation(line: 3, column: 3, scope: !25)
!37 = !DILocation(line: 3, column: 7, scope: !25)
!38 = !DILocation(line: 3, column: 7, scope: !25, atomGroup: 1, atomRank: 1)
!39 = !{!22, !22, i64 0}
!40 = !DILocation(line: 4, column: 8, scope: !32)
!41 = !DILocation(line: 4, column: 12, scope: !32)
!42 = !DILocation(line: 4, column: 12, scope: !32, atomGroup: 2, atomRank: 1)
!43 = !DILocation(line: 4, column: 19, scope: !44)
!44 = distinct !DILexicalBlock(scope: !32, file: !2, line: 4, column: 3)
!45 = !DILocation(line: 4, column: 21, scope: !44, atomGroup: 3, atomRank: 1)
!46 = !DILocation(line: 4, column: 3, scope: !32, atomGroup: 4, atomRank: 1)
!47 = !DILocation(line: 4, column: 3, scope: !32)
!48 = !DILocation(line: 5, column: 9, scope: !49)
!49 = distinct !DILexicalBlock(scope: !50, file: !2, line: 5, column: 9)
!50 = distinct !DILexicalBlock(scope: !44, file: !2, line: 4, column: 33)
!51 = !DILocation(line: 5, column: 11, scope: !49)
!52 = !DILocation(line: 5, column: 15, scope: !49, atomGroup: 5, atomRank: 2)
!53 = !DILocation(line: 5, column: 15, scope: !49, atomGroup: 5, atomRank: 1)
!54 = !DILocation(line: 5, column: 21, scope: !49, atomGroup: 6, atomRank: 1)
!55 = !DILocation(line: 6, column: 9, scope: !56)
!56 = distinct !DILexicalBlock(scope: !50, file: !2, line: 6, column: 9)
!57 = !DILocation(line: 6, column: 11, scope: !56, atomGroup: 7, atomRank: 2)
!58 = !DILocation(line: 6, column: 11, scope: !56, atomGroup: 7, atomRank: 1)
!59 = !DILocation(line: 6, column: 17, scope: !56, atomGroup: 8, atomRank: 1)
!60 = !DILocation(line: 7, column: 10, scope: !50)
!61 = !DILocation(line: 7, column: 7, scope: !50)
!62 = !DILocation(line: 7, column: 7, scope: !50, atomGroup: 9, atomRank: 2)
!63 = !DILocation(line: 7, column: 7, scope: !50, atomGroup: 9, atomRank: 1)
!64 = !DILocation(line: 8, column: 3, scope: !50, atomGroup: 11, atomRank: 1)
!65 = !DILocation(line: 4, column: 29, scope: !44)
!66 = !DILocation(line: 4, column: 29, scope: !44, atomGroup: 10, atomRank: 2)
!67 = !DILocation(line: 4, column: 29, scope: !44, atomGroup: 10, atomRank: 1)
!68 = !DILocation(line: 4, column: 3, scope: !44)
!69 = distinct !{!69, !47, !70, !71}
!70 = !DILocation(line: 8, column: 3, scope: !32)
!71 = !{!"llvm.loop.mustprogress"}
!72 = !DILocation(line: 9, column: 18, scope: !25)
!73 = !DILocation(line: 9, column: 3, scope: !25)
!74 = !DILocation(line: 10, column: 3, scope: !25)
!75 = !DILocation(line: 10, column: 7, scope: !25)
!76 = !DILocation(line: 10, column: 7, scope: !25, atomGroup: 12, atomRank: 1)
!77 = !DILocation(line: 10, column: 14, scope: !25)
!78 = !DILocation(line: 11, column: 10, scope: !79, atomGroup: 13, atomRank: 1)
!79 = distinct !DILexicalBlock(scope: !25, file: !2, line: 11, column: 3)
!80 = !DILocation(line: 11, column: 8, scope: !79)
!81 = !DILocation(line: 11, column: 15, scope: !82)
!82 = distinct !DILexicalBlock(scope: !79, file: !2, line: 11, column: 3)
!83 = !DILocation(line: 11, column: 17, scope: !82, atomGroup: 14, atomRank: 1)
!84 = !DILocation(line: 11, column: 3, scope: !79, atomGroup: 15, atomRank: 1)
!85 = !DILocation(line: 12, column: 12, scope: !86, atomGroup: 16, atomRank: 1)
!86 = distinct !DILexicalBlock(scope: !82, file: !2, line: 12, column: 5)
!87 = !DILocation(line: 12, column: 10, scope: !86)
!88 = !DILocation(line: 12, column: 17, scope: !89)
!89 = distinct !DILexicalBlock(scope: !86, file: !2, line: 12, column: 5)
!90 = !DILocation(line: 12, column: 19, scope: !89, atomGroup: 17, atomRank: 1)
!91 = !DILocation(line: 12, column: 5, scope: !86, atomGroup: 18, atomRank: 1)
!92 = !DILocation(line: 13, column: 11, scope: !93)
!93 = distinct !DILexicalBlock(scope: !89, file: !2, line: 13, column: 11)
!94 = !DILocation(line: 13, column: 15, scope: !93)
!95 = !DILocation(line: 13, column: 13, scope: !93)
!96 = !DILocation(line: 13, column: 17, scope: !93, atomGroup: 19, atomRank: 2)
!97 = !DILocation(line: 13, column: 17, scope: !93, atomGroup: 19, atomRank: 1)
!98 = !DILocation(line: 13, column: 24, scope: !93, atomGroup: 20, atomRank: 1)
!99 = !DILocation(line: 13, column: 20, scope: !93, atomGroup: 22, atomRank: 1)
!100 = !DILocation(line: 12, column: 26, scope: !89)
!101 = !DILocation(line: 12, column: 26, scope: !89, atomGroup: 21, atomRank: 2)
!102 = !DILocation(line: 12, column: 26, scope: !89, atomGroup: 21, atomRank: 1)
!103 = !DILocation(line: 12, column: 5, scope: !89)
!104 = distinct !{!104, !105, !106, !71}
!105 = !DILocation(line: 12, column: 5, scope: !86)
!106 = !DILocation(line: 13, column: 29, scope: !86)
!107 = !DILocation(line: 13, column: 29, scope: !86, atomGroup: 24, atomRank: 1)
!108 = !DILocation(line: 11, column: 24, scope: !82)
!109 = !DILocation(line: 11, column: 24, scope: !82, atomGroup: 23, atomRank: 2)
!110 = !DILocation(line: 11, column: 24, scope: !82, atomGroup: 23, atomRank: 1)
!111 = !DILocation(line: 11, column: 3, scope: !82)
!112 = distinct !{!112, !113, !114, !71}
!113 = !DILocation(line: 11, column: 3, scope: !79)
!114 = !DILocation(line: 13, column: 29, scope: !79)
!115 = !DILocation(line: 14, column: 3, scope: !25, atomGroup: 25, atomRank: 1)
!116 = !DILocation(line: 15, column: 1, scope: !25)
!117 = !DILocation(line: 16, column: 21, scope: !25)
!118 = !DILocation(line: 16, column: 24, scope: !25)
!119 = !DILocation(line: 16, column: 3, scope: !25)
!120 = !DILocation(line: 17, column: 3, scope: !25, atomGroup: 26, atomRank: 1)
!121 = !DILocation(line: 18, column: 1, scope: !25)
!122 = !DILocation(line: 18, column: 1, scope: !25, atomGroup: 27, atomRank: 2)
!123 = !DILocation(line: 18, column: 1, scope: !25, atomGroup: 27, atomRank: 1)
!124 = !DISubprogram(name: "printf", scope: !125, file: !125, line: 370, type: !126, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!125 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!126 = !DISubroutineType(types: !127)
!127 = !{!28, !128, null}
!128 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !129)
!129 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !130, size: 64)
!130 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
