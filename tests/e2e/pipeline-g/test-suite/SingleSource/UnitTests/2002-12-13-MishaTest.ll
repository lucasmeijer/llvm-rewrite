; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"Sum is %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @sum(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !20 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i16, align 2
  %8 = alloca i32, align 4
  %9 = trunc i32 %2 to i16
  store ptr %0, ptr %5, align 8, !tbaa !31
    #dbg_declare(ptr %5, !27, !DIExpression(), !34)
  store ptr %1, ptr %6, align 8, !tbaa !31
    #dbg_declare(ptr %6, !28, !DIExpression(), !35)
  store i16 %9, ptr %7, align 2, !tbaa !36
    #dbg_declare(ptr %7, !29, !DIExpression(), !38)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !39
    #dbg_declare(ptr %8, !30, !DIExpression(), !40)
  store i32 0, ptr %8, align 4, !dbg !41, !tbaa !43
  br label %10, !dbg !44

10:                                               ; preds = %25, %3
  %11 = load i32, ptr %8, align 4, !dbg !45, !tbaa !43
  %12 = load i16, ptr %7, align 2, !dbg !47, !tbaa !36
  %13 = sext i16 %12 to i32, !dbg !47
  %14 = icmp ne i32 %11, %13, !dbg !48
  br i1 %14, label %15, label %28, !dbg !49

15:                                               ; preds = %10
  %16 = load ptr, ptr %6, align 8, !dbg !50, !tbaa !31
  %17 = getelementptr inbounds nuw i16, ptr %16, i32 1, !dbg !51
  store ptr %17, ptr %6, align 8, !dbg !52, !tbaa !31
  %18 = load i16, ptr %16, align 2, !dbg !53, !tbaa !36
  %19 = sext i16 %18 to i32, !dbg !53
  %20 = load ptr, ptr %5, align 8, !dbg !54, !tbaa !31
  %21 = load i16, ptr %20, align 2, !dbg !55, !tbaa !36
  %22 = sext i16 %21 to i32, !dbg !55
  %23 = add nsw i32 %22, %19, !dbg !56
  %24 = trunc i32 %23 to i16, !dbg !57
  store i16 %24, ptr %20, align 2, !dbg !58, !tbaa !36
  br label %25, !dbg !59

25:                                               ; preds = %15
  %26 = load i32, ptr %8, align 4, !dbg !60, !tbaa !43
  %27 = add nsw i32 %26, 1, !dbg !61
  store i32 %27, ptr %8, align 4, !dbg !62, !tbaa !43
  br label %10, !dbg !63, !llvm.loop !64

28:                                               ; preds = %10
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !68
  %29 = load i32, ptr %4, align 4, !dbg !69
  ret i32 %29, !dbg !70
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !71 {
  %1 = alloca i32, align 4
  %2 = alloca [2 x i16], align 2
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !81
    #dbg_declare(ptr %2, !75, !DIExpression(), !82)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !83
    #dbg_declare(ptr %3, !79, !DIExpression(), !84)
  store i16 0, ptr %3, align 2, !dbg !85, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !86
    #dbg_declare(ptr %4, !80, !DIExpression(), !87)
  store i32 0, ptr %4, align 4, !dbg !88, !tbaa !43
  br label %5, !dbg !90

5:                                                ; preds = %14, %0
  %6 = load i32, ptr %4, align 4, !dbg !91, !tbaa !43
  %7 = icmp ne i32 %6, 2, !dbg !93
  br i1 %7, label %8, label %17, !dbg !94

8:                                                ; preds = %5
  %9 = load i32, ptr %4, align 4, !dbg !95, !tbaa !43
  %10 = trunc i32 %9 to i16, !dbg !96
  %11 = load i32, ptr %4, align 4, !dbg !97, !tbaa !43
  %12 = sext i32 %11 to i64, !dbg !98
  %13 = getelementptr inbounds [2 x i16], ptr %2, i64 0, i64 %12, !dbg !98
  store i16 %10, ptr %13, align 2, !dbg !99, !tbaa !36
  br label %14, !dbg !100

14:                                               ; preds = %8
  %15 = load i32, ptr %4, align 4, !dbg !101, !tbaa !43
  %16 = add nsw i32 %15, 1, !dbg !102
  store i32 %16, ptr %4, align 4, !dbg !103, !tbaa !43
  br label %5, !dbg !104, !llvm.loop !105

17:                                               ; preds = %5
  %18 = getelementptr inbounds [2 x i16], ptr %2, i64 0, i64 0, !dbg !108
  %19 = call i32 @sum(ptr noundef %3, ptr noundef %18, i32 noundef 2), !dbg !109
  %20 = load i16, ptr %3, align 2, !dbg !110, !tbaa !36
  %21 = sext i16 %20 to i32, !dbg !110
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21), !dbg !111
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !112
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !112
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !112
  ret i32 0, !dbg !113
}

declare !dbg !114 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 23, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "0fd20d9b1b8587d9ec6cc58372f3c116")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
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
!20 = distinct !DISubprogram(name: "sum", scope: !2, file: !2, line: 3, type: !21, scopeLine: 6, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !24, !24, !25}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!26 = !{!27, !28, !29, !30}
!27 = !DILocalVariable(name: "to", arg: 1, scope: !20, file: !2, line: 4, type: !24)
!28 = !DILocalVariable(name: "from", arg: 2, scope: !20, file: !2, line: 4, type: !24)
!29 = !DILocalVariable(name: "count", arg: 3, scope: !20, file: !2, line: 5, type: !25)
!30 = !DILocalVariable(name: "i", scope: !20, file: !2, line: 7, type: !23)
!31 = !{!32, !32, i64 0}
!32 = !{!"p1 short", !33, i64 0}
!33 = !{!"any pointer", !18, i64 0}
!34 = !DILocation(line: 4, column: 13, scope: !20)
!35 = !DILocation(line: 4, column: 18, scope: !20)
!36 = !{!37, !37, i64 0}
!37 = !{!"short", !18, i64 0}
!38 = !DILocation(line: 5, column: 12, scope: !20)
!39 = !DILocation(line: 7, column: 3, scope: !20)
!40 = !DILocation(line: 7, column: 7, scope: !20)
!41 = !DILocation(line: 8, column: 10, scope: !42, atomGroup: 1, atomRank: 1)
!42 = distinct !DILexicalBlock(scope: !20, file: !2, line: 8, column: 3)
!43 = !{!17, !17, i64 0}
!44 = !DILocation(line: 8, column: 8, scope: !42)
!45 = !DILocation(line: 8, column: 15, scope: !46)
!46 = distinct !DILexicalBlock(scope: !42, file: !2, line: 8, column: 3)
!47 = !DILocation(line: 8, column: 20, scope: !46)
!48 = !DILocation(line: 8, column: 17, scope: !46, atomGroup: 2, atomRank: 1)
!49 = !DILocation(line: 8, column: 3, scope: !42, atomGroup: 3, atomRank: 1)
!50 = !DILocation(line: 9, column: 17, scope: !46)
!51 = !DILocation(line: 9, column: 17, scope: !46, atomGroup: 5, atomRank: 2)
!52 = !DILocation(line: 9, column: 17, scope: !46, atomGroup: 5, atomRank: 1)
!53 = !DILocation(line: 9, column: 12, scope: !46)
!54 = !DILocation(line: 9, column: 6, scope: !46)
!55 = !DILocation(line: 9, column: 9, scope: !46)
!56 = !DILocation(line: 9, column: 9, scope: !46, atomGroup: 4, atomRank: 3)
!57 = !DILocation(line: 9, column: 9, scope: !46, atomGroup: 4, atomRank: 2)
!58 = !DILocation(line: 9, column: 9, scope: !46, atomGroup: 4, atomRank: 1)
!59 = !DILocation(line: 9, column: 5, scope: !46, atomGroup: 7, atomRank: 1)
!60 = !DILocation(line: 8, column: 27, scope: !46)
!61 = !DILocation(line: 8, column: 27, scope: !46, atomGroup: 6, atomRank: 2)
!62 = !DILocation(line: 8, column: 27, scope: !46, atomGroup: 6, atomRank: 1)
!63 = !DILocation(line: 8, column: 3, scope: !46)
!64 = distinct !{!64, !65, !66, !67}
!65 = !DILocation(line: 8, column: 3, scope: !42)
!66 = !DILocation(line: 9, column: 17, scope: !42)
!67 = !{!"llvm.loop.mustprogress"}
!68 = !DILocation(line: 10, column: 1, scope: !20)
!69 = !DILocation(line: 10, column: 1, scope: !20, atomGroup: 8, atomRank: 2)
!70 = !DILocation(line: 10, column: 1, scope: !20, atomGroup: 8, atomRank: 1)
!71 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !72, scopeLine: 13, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !74, keyInstructions: true)
!72 = !DISubroutineType(types: !73)
!73 = !{!23}
!74 = !{!75, !79, !80}
!75 = !DILocalVariable(name: "Array", scope: !71, file: !2, line: 14, type: !76)
!76 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 32, elements: !77)
!77 = !{!78}
!78 = !DISubrange(count: 2)
!79 = !DILocalVariable(name: "Sum", scope: !71, file: !2, line: 15, type: !25)
!80 = !DILocalVariable(name: "i", scope: !71, file: !2, line: 16, type: !23)
!81 = !DILocation(line: 14, column: 3, scope: !71)
!82 = !DILocation(line: 14, column: 9, scope: !71)
!83 = !DILocation(line: 15, column: 3, scope: !71)
!84 = !DILocation(line: 15, column: 9, scope: !71)
!85 = !DILocation(line: 15, column: 9, scope: !71, atomGroup: 1, atomRank: 1)
!86 = !DILocation(line: 16, column: 3, scope: !71)
!87 = !DILocation(line: 16, column: 7, scope: !71)
!88 = !DILocation(line: 18, column: 10, scope: !89, atomGroup: 2, atomRank: 1)
!89 = distinct !DILexicalBlock(scope: !71, file: !2, line: 18, column: 3)
!90 = !DILocation(line: 18, column: 8, scope: !89)
!91 = !DILocation(line: 18, column: 15, scope: !92)
!92 = distinct !DILexicalBlock(scope: !89, file: !2, line: 18, column: 3)
!93 = !DILocation(line: 18, column: 17, scope: !92, atomGroup: 3, atomRank: 1)
!94 = !DILocation(line: 18, column: 3, scope: !89, atomGroup: 4, atomRank: 1)
!95 = !DILocation(line: 19, column: 16, scope: !92, atomGroup: 5, atomRank: 3)
!96 = !DILocation(line: 19, column: 16, scope: !92, atomGroup: 5, atomRank: 2)
!97 = !DILocation(line: 19, column: 11, scope: !92)
!98 = !DILocation(line: 19, column: 5, scope: !92)
!99 = !DILocation(line: 19, column: 14, scope: !92, atomGroup: 5, atomRank: 1)
!100 = !DILocation(line: 19, column: 5, scope: !92, atomGroup: 7, atomRank: 1)
!101 = !DILocation(line: 18, column: 25, scope: !92)
!102 = !DILocation(line: 18, column: 25, scope: !92, atomGroup: 6, atomRank: 2)
!103 = !DILocation(line: 18, column: 25, scope: !92, atomGroup: 6, atomRank: 1)
!104 = !DILocation(line: 18, column: 3, scope: !92)
!105 = distinct !{!105, !106, !107, !67}
!106 = !DILocation(line: 18, column: 3, scope: !89)
!107 = !DILocation(line: 19, column: 16, scope: !89)
!108 = !DILocation(line: 21, column: 13, scope: !71)
!109 = !DILocation(line: 21, column: 3, scope: !71)
!110 = !DILocation(line: 23, column: 25, scope: !71)
!111 = !DILocation(line: 23, column: 3, scope: !71)
!112 = !DILocation(line: 25, column: 1, scope: !71)
!113 = !DILocation(line: 24, column: 3, scope: !71, atomGroup: 9, atomRank: 1)
!114 = !DISubprogram(name: "printf", scope: !115, file: !115, line: 370, type: !116, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!115 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!116 = !DISubroutineType(types: !117)
!117 = !{!23, !118, null}
!118 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !119)
!119 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !120, size: 64)
!120 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
