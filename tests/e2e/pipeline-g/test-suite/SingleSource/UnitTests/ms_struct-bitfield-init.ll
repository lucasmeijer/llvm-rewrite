; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.anon = type { i8, i8 }
%struct.anon.0 = type { i8, i8, i8, i8, i8, i8, i8, i8, i8 }
%struct.anon.1 = type { i32, i32, i32, i32 }

@t1 = dso_local global %struct.anon { i8 97, i8 98 }, align 1, !dbg !0
@t2 = dso_local global %struct.anon.0 { i8 97, i8 98, i8 99, i8 100, i8 101, i8 102, i8 103, i8 104, i8 105 }, align 1, !dbg !5
@t3 = dso_local global %struct.anon.1 { i32 1, i32 2, i32 3, i32 4 }, align 4, !dbg !19

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !43 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load i8, ptr @t1, align 1, !dbg !46, !tbaa !48
  %3 = sext i8 %2 to i32, !dbg !50
  %4 = icmp ne i32 %3, 97, !dbg !51
  br i1 %4, label %5, label %6, !dbg !52

5:                                                ; preds = %0
  call void @abort() #2, !dbg !53
  unreachable, !dbg !53

6:                                                ; preds = %0
  %7 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t1, i64 1), align 1, !dbg !54, !tbaa !56
  %8 = sext i8 %7 to i32, !dbg !57
  %9 = icmp ne i32 %8, 98, !dbg !58
  br i1 %9, label %10, label %11, !dbg !59

10:                                               ; preds = %6
  call void @abort() #2, !dbg !60
  unreachable, !dbg !60

11:                                               ; preds = %6
  store i8 99, ptr @t1, align 1, !dbg !61, !tbaa !48
  store i8 100, ptr getelementptr inbounds nuw (i8, ptr @t1, i64 1), align 1, !dbg !62, !tbaa !56
  %12 = load i8, ptr @t1, align 1, !dbg !63, !tbaa !48
  %13 = sext i8 %12 to i32, !dbg !65
  %14 = icmp ne i32 %13, 99, !dbg !66
  br i1 %14, label %15, label %16, !dbg !67

15:                                               ; preds = %11
  call void @abort() #2, !dbg !68
  unreachable, !dbg !68

16:                                               ; preds = %11
  %17 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t1, i64 1), align 1, !dbg !69, !tbaa !56
  %18 = sext i8 %17 to i32, !dbg !71
  %19 = icmp ne i32 %18, 100, !dbg !72
  br i1 %19, label %20, label %21, !dbg !73

20:                                               ; preds = %16
  call void @abort() #2, !dbg !74
  unreachable, !dbg !74

21:                                               ; preds = %16
  %22 = load i8, ptr @t2, align 1, !dbg !75, !tbaa !77
  %23 = sext i8 %22 to i32, !dbg !79
  %24 = icmp ne i32 %23, 97, !dbg !80
  br i1 %24, label %29, label %25, !dbg !81

25:                                               ; preds = %21
  %26 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t2, i64 8), align 1, !dbg !82, !tbaa !83
  %27 = sext i8 %26 to i32, !dbg !84
  %28 = icmp ne i32 %27, 105, !dbg !85
  br i1 %28, label %29, label %30, !dbg !86

29:                                               ; preds = %25, %21
  call void @abort() #2, !dbg !87
  unreachable, !dbg !87

30:                                               ; preds = %25
  %31 = load i32, ptr @t3, align 4, !dbg !88, !tbaa !90
  %32 = icmp ne i32 %31, 1, !dbg !92
  br i1 %32, label %36, label %33, !dbg !93

33:                                               ; preds = %30
  %34 = load i32, ptr getelementptr inbounds nuw (i8, ptr @t3, i64 12), align 4, !dbg !94, !tbaa !95
  %35 = icmp ne i32 %34, 4, !dbg !96
  br i1 %35, label %36, label %37, !dbg !97

36:                                               ; preds = %33, %30
  call void @abort() #2, !dbg !98
  unreachable, !dbg !98

37:                                               ; preds = %33
  ret i32 0, !dbg !99
}

; Function Attrs: cold noreturn nounwind
declare void @abort() #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { cold noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { cold noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!32, !33, !34, !35, !36}
!llvm.ident = !{!37}
!llvm.errno.tbaa = !{!38}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "t1", scope: !2, file: !3, line: 12, type: !28, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c", directory: ".", checksumkind: CSK_MD5, checksum: "23afff7faad2b9ee5c7b4f762a22fe39")
!4 = !{!0, !5, !19}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "t2", scope: !2, file: !3, line: 30, type: !7, isLocal: false, isDefinition: true)
!7 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 14, size: 72, elements: !8)
!8 = !{!9, !11, !12, !13, !14, !15, !16, !17, !18}
!9 = !DIDerivedType(tag: DW_TAG_member, name: "bar0", scope: !7, file: !3, line: 16, baseType: !10, size: 8)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !DIDerivedType(tag: DW_TAG_member, name: "bar1", scope: !7, file: !3, line: 19, baseType: !10, size: 8, offset: 8)
!12 = !DIDerivedType(tag: DW_TAG_member, name: "bar2", scope: !7, file: !3, line: 20, baseType: !10, size: 8, offset: 16)
!13 = !DIDerivedType(tag: DW_TAG_member, name: "bar3", scope: !7, file: !3, line: 22, baseType: !10, size: 8, offset: 24)
!14 = !DIDerivedType(tag: DW_TAG_member, name: "bar4", scope: !7, file: !3, line: 23, baseType: !10, size: 8, offset: 32)
!15 = !DIDerivedType(tag: DW_TAG_member, name: "bar5", scope: !7, file: !3, line: 25, baseType: !10, size: 8, offset: 40)
!16 = !DIDerivedType(tag: DW_TAG_member, name: "bar6", scope: !7, file: !3, line: 26, baseType: !10, size: 8, offset: 48)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "bar7", scope: !7, file: !3, line: 28, baseType: !10, size: 8, offset: 56)
!18 = !DIDerivedType(tag: DW_TAG_member, name: "bar8", scope: !7, file: !3, line: 29, baseType: !10, size: 8, offset: 64)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(name: "t3", scope: !2, file: !3, line: 41, type: !21, isLocal: false, isDefinition: true)
!21 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 32, size: 128, elements: !22)
!22 = !{!23, !25, !26, !27}
!23 = !DIDerivedType(tag: DW_TAG_member, name: "i1", scope: !21, file: !3, line: 34, baseType: !24, size: 32)
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "i2", scope: !21, file: !3, line: 36, baseType: !24, size: 32, offset: 32)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "i3", scope: !21, file: !3, line: 38, baseType: !24, size: 32, offset: 64)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "i4", scope: !21, file: !3, line: 40, baseType: !24, size: 32, offset: 96)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 5, size: 16, elements: !29)
!29 = !{!30, !31}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !28, file: !3, line: 7, baseType: !10, size: 8)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !28, file: !3, line: 11, baseType: !10, size: 8, offset: 8)
!32 = !{i32 7, !"Dwarf Version", i32 5}
!33 = !{i32 2, !"Debug Info Version", i32 3}
!34 = !{i32 8, !"PIC Level", i32 2}
!35 = !{i32 7, !"PIE Level", i32 2}
!36 = !{i32 7, !"uwtable", i32 2}
!37 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!38 = !{!39, !40, i64 0}
!39 = !{!"__libc_errno", !40, i64 0}
!40 = !{!"int", !41, i64 0}
!41 = !{!"omnipotent char", !42, i64 0}
!42 = !{!"Simple C/C++ TBAA"}
!43 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 43, type: !44, scopeLine: 43, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!44 = !DISubroutineType(types: !45)
!45 = !{!24}
!46 = !DILocation(line: 46, column: 10, scope: !47)
!47 = distinct !DILexicalBlock(scope: !43, file: !3, line: 46, column: 7)
!48 = !{!49, !41, i64 0}
!49 = !{!"", !41, i64 0, !41, i64 1}
!50 = !DILocation(line: 46, column: 7, scope: !47)
!51 = !DILocation(line: 46, column: 14, scope: !47, atomGroup: 1, atomRank: 2)
!52 = !DILocation(line: 46, column: 14, scope: !47, atomGroup: 1, atomRank: 1)
!53 = !DILocation(line: 47, column: 5, scope: !47)
!54 = !DILocation(line: 48, column: 10, scope: !55)
!55 = distinct !DILexicalBlock(scope: !43, file: !3, line: 48, column: 7)
!56 = !{!49, !41, i64 1}
!57 = !DILocation(line: 48, column: 7, scope: !55)
!58 = !DILocation(line: 48, column: 14, scope: !55, atomGroup: 2, atomRank: 2)
!59 = !DILocation(line: 48, column: 14, scope: !55, atomGroup: 2, atomRank: 1)
!60 = !DILocation(line: 49, column: 5, scope: !55)
!61 = !DILocation(line: 50, column: 10, scope: !43, atomGroup: 3, atomRank: 1)
!62 = !DILocation(line: 51, column: 10, scope: !43, atomGroup: 4, atomRank: 1)
!63 = !DILocation(line: 52, column: 10, scope: !64)
!64 = distinct !DILexicalBlock(scope: !43, file: !3, line: 52, column: 7)
!65 = !DILocation(line: 52, column: 7, scope: !64)
!66 = !DILocation(line: 52, column: 14, scope: !64, atomGroup: 5, atomRank: 2)
!67 = !DILocation(line: 52, column: 14, scope: !64, atomGroup: 5, atomRank: 1)
!68 = !DILocation(line: 53, column: 5, scope: !64)
!69 = !DILocation(line: 54, column: 10, scope: !70)
!70 = distinct !DILexicalBlock(scope: !43, file: !3, line: 54, column: 7)
!71 = !DILocation(line: 54, column: 7, scope: !70)
!72 = !DILocation(line: 54, column: 14, scope: !70, atomGroup: 6, atomRank: 2)
!73 = !DILocation(line: 54, column: 14, scope: !70, atomGroup: 6, atomRank: 1)
!74 = !DILocation(line: 55, column: 5, scope: !70)
!75 = !DILocation(line: 58, column: 10, scope: !76)
!76 = distinct !DILexicalBlock(scope: !43, file: !3, line: 58, column: 7)
!77 = !{!78, !41, i64 0}
!78 = !{!"", !41, i64 0, !41, i64 1, !41, i64 2, !41, i64 3, !41, i64 4, !41, i64 5, !41, i64 6, !41, i64 7, !41, i64 8}
!79 = !DILocation(line: 58, column: 7, scope: !76)
!80 = !DILocation(line: 58, column: 15, scope: !76, atomGroup: 7, atomRank: 2)
!81 = !DILocation(line: 58, column: 22, scope: !76, atomGroup: 7, atomRank: 1)
!82 = !DILocation(line: 58, column: 28, scope: !76)
!83 = !{!78, !41, i64 8}
!84 = !DILocation(line: 58, column: 25, scope: !76)
!85 = !DILocation(line: 58, column: 33, scope: !76, atomGroup: 8, atomRank: 2)
!86 = !DILocation(line: 58, column: 22, scope: !76, atomGroup: 8, atomRank: 1)
!87 = !DILocation(line: 59, column: 5, scope: !76)
!88 = !DILocation(line: 62, column: 10, scope: !89)
!89 = distinct !DILexicalBlock(scope: !43, file: !3, line: 62, column: 7)
!90 = !{!91, !40, i64 0}
!91 = !{!"", !40, i64 0, !40, i64 4, !40, i64 8, !40, i64 12}
!92 = !DILocation(line: 62, column: 13, scope: !89, atomGroup: 9, atomRank: 2)
!93 = !DILocation(line: 62, column: 18, scope: !89, atomGroup: 9, atomRank: 1)
!94 = !DILocation(line: 62, column: 24, scope: !89)
!95 = !{!91, !40, i64 12}
!96 = !DILocation(line: 62, column: 27, scope: !89, atomGroup: 10, atomRank: 2)
!97 = !DILocation(line: 62, column: 18, scope: !89, atomGroup: 10, atomRank: 1)
!98 = !DILocation(line: 63, column: 5, scope: !89)
!99 = !DILocation(line: 64, column: 3, scope: !43, atomGroup: 11, atomRank: 1)
