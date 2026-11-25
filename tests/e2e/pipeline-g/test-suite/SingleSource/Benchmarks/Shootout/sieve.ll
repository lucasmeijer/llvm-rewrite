; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@main.flags = internal global [8193 x i8] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [11 x i8] c"Count: %d\0A\00", align 1, !dbg !14

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !2 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !41
    #dbg_declare(ptr %4, !20, !DIExpression(), !42)
  store ptr %1, ptr %5, align 8, !tbaa !43
    #dbg_declare(ptr %5, !21, !DIExpression(), !47)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !48
    #dbg_declare(ptr %6, !22, !DIExpression(), !49)
  %10 = load i32, ptr %4, align 4, !dbg !50, !tbaa !41
  %11 = icmp eq i32 %10, 2, !dbg !51
  br i1 %11, label %12, label %17, !dbg !52

12:                                               ; preds = %2
  %13 = load ptr, ptr %5, align 8, !dbg !53, !tbaa !43
  %14 = getelementptr inbounds ptr, ptr %13, i64 1, !dbg !53
  %15 = load ptr, ptr %14, align 8, !dbg !53, !tbaa !54
  %16 = call i32 @atoi(ptr noundef %15) #6, !dbg !56
  br label %18, !dbg !57

17:                                               ; preds = %2
  br label %18, !dbg !57

18:                                               ; preds = %17, %12
  %19 = phi i32 [ %16, %12 ], [ 170000, %17 ], !dbg !58
  store i32 %19, ptr %6, align 4, !dbg !59, !tbaa !41
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !60
    #dbg_declare(ptr %7, !23, !DIExpression(), !61)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !60
    #dbg_declare(ptr %8, !25, !DIExpression(), !62)
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !63
    #dbg_declare(ptr %9, !26, !DIExpression(), !64)
  store i32 0, ptr %9, align 4, !dbg !65, !tbaa !41
  br label %20, !dbg !66

20:                                               ; preds = %64, %18
  %21 = load i32, ptr %6, align 4, !dbg !67, !tbaa !41
  %22 = add nsw i32 %21, -1, !dbg !68
  store i32 %22, ptr %6, align 4, !dbg !69, !tbaa !41
  %23 = icmp ne i32 %21, 0, !dbg !70
  br i1 %23, label %24, label %65, !dbg !71

24:                                               ; preds = %20
  store i32 0, ptr %9, align 4, !dbg !72, !tbaa !41
  store i64 2, ptr %7, align 8, !dbg !74, !tbaa !76
  br label %25, !dbg !78

25:                                               ; preds = %31, %24
  %26 = load i64, ptr %7, align 8, !dbg !79, !tbaa !76
  %27 = icmp sle i64 %26, 8192, !dbg !81
  br i1 %27, label %28, label %34, !dbg !82

28:                                               ; preds = %25
  %29 = load i64, ptr %7, align 8, !dbg !83, !tbaa !76
  %30 = getelementptr inbounds [8193 x i8], ptr @main.flags, i64 0, i64 %29, !dbg !85
  store i8 1, ptr %30, align 1, !dbg !86, !tbaa !87
  br label %31, !dbg !88

31:                                               ; preds = %28
  %32 = load i64, ptr %7, align 8, !dbg !89, !tbaa !76
  %33 = add nsw i64 %32, 1, !dbg !90
  store i64 %33, ptr %7, align 8, !dbg !91, !tbaa !76
  br label %25, !dbg !92, !llvm.loop !93

34:                                               ; preds = %25
  store i64 2, ptr %7, align 8, !dbg !97, !tbaa !76
  br label %35, !dbg !99

35:                                               ; preds = %61, %34
  %36 = load i64, ptr %7, align 8, !dbg !100, !tbaa !76
  %37 = icmp sle i64 %36, 8192, !dbg !102
  br i1 %37, label %38, label %64, !dbg !103

38:                                               ; preds = %35
  %39 = load i64, ptr %7, align 8, !dbg !104, !tbaa !76
  %40 = getelementptr inbounds [8193 x i8], ptr @main.flags, i64 0, i64 %39, !dbg !107
  %41 = load i8, ptr %40, align 1, !dbg !107, !tbaa !87
  %42 = icmp ne i8 %41, 0, !dbg !108
  br i1 %42, label %43, label %60, !dbg !109

43:                                               ; preds = %38
  %44 = load i64, ptr %7, align 8, !dbg !110, !tbaa !76
  %45 = load i64, ptr %7, align 8, !dbg !113, !tbaa !76
  %46 = add nsw i64 %44, %45, !dbg !114
  store i64 %46, ptr %8, align 8, !dbg !115, !tbaa !76
  br label %47, !dbg !116

47:                                               ; preds = %53, %43
  %48 = load i64, ptr %8, align 8, !dbg !117, !tbaa !76
  %49 = icmp sle i64 %48, 8192, !dbg !119
  br i1 %49, label %50, label %57, !dbg !120

50:                                               ; preds = %47
  %51 = load i64, ptr %8, align 8, !dbg !121, !tbaa !76
  %52 = getelementptr inbounds [8193 x i8], ptr @main.flags, i64 0, i64 %51, !dbg !123
  store i8 0, ptr %52, align 1, !dbg !124, !tbaa !87
  br label %53, !dbg !125

53:                                               ; preds = %50
  %54 = load i64, ptr %7, align 8, !dbg !126, !tbaa !76
  %55 = load i64, ptr %8, align 8, !dbg !127, !tbaa !76
  %56 = add nsw i64 %55, %54, !dbg !128
  store i64 %56, ptr %8, align 8, !dbg !129, !tbaa !76
  br label %47, !dbg !130, !llvm.loop !131

57:                                               ; preds = %47
  %58 = load i32, ptr %9, align 4, !dbg !134, !tbaa !41
  %59 = add nsw i32 %58, 1, !dbg !135
  store i32 %59, ptr %9, align 4, !dbg !136, !tbaa !41
  br label %60, !dbg !137

60:                                               ; preds = %57, %38
  br label %61, !dbg !138

61:                                               ; preds = %60
  %62 = load i64, ptr %7, align 8, !dbg !139, !tbaa !76
  %63 = add nsw i64 %62, 1, !dbg !140
  store i64 %63, ptr %7, align 8, !dbg !141, !tbaa !76
  br label %35, !dbg !142, !llvm.loop !143

64:                                               ; preds = %35
  br label %20, !dbg !66, !llvm.loop !146

65:                                               ; preds = %20
  %66 = load i32, ptr %9, align 4, !dbg !148, !tbaa !41
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %66), !dbg !149
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !150
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !150
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !150
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !150
  ret i32 0, !dbg !151
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !152 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !54
    #dbg_declare(ptr %2, !159, !DIExpression(), !160)
  %3 = load ptr, ptr %2, align 8, !dbg !161, !tbaa !54
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #5, !dbg !162
  %5 = trunc i64 %4 to i32, !dbg !163
  ret i32 %5, !dbg !164
}

declare !dbg !165 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !170 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!10}
!llvm.module.flags = !{!30, !31, !32, !33, !34}
!llvm.ident = !{!35}
!llvm.errno.tbaa = !{!36}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "flags", scope: !2, file: !3, line: 17, type: !27, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 10, type: !4, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !10, retainedNodes: !19, keyInstructions: true)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c", directory: ".", checksumkind: CSK_MD5, checksum: "8601ff111fcc6d46409de892b309b41b")
!4 = !DISubroutineType(types: !5)
!5 = !{!6, !6, !7}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!8 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!9 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!10 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !11, globals: !13, splitDebugInlining: false, nameTableKind: None)
!11 = !{!6, !7, !12}
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!13 = !{!14}
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, size: 88, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 11)
!19 = !{!20, !21, !22, !0, !23, !25, !26}
!20 = !DILocalVariable(name: "argc", arg: 1, scope: !2, file: !3, line: 10, type: !6)
!21 = !DILocalVariable(name: "argv", arg: 2, scope: !2, file: !3, line: 10, type: !7)
!22 = !DILocalVariable(name: "NUM", scope: !2, file: !3, line: 16, type: !6)
!23 = !DILocalVariable(name: "i", scope: !2, file: !3, line: 18, type: !24)
!24 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!25 = !DILocalVariable(name: "k", scope: !2, file: !3, line: 18, type: !24)
!26 = !DILocalVariable(name: "count", scope: !2, file: !3, line: 19, type: !6)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, size: 65544, elements: !28)
!28 = !{!29}
!29 = !DISubrange(count: 8193)
!30 = !{i32 7, !"Dwarf Version", i32 5}
!31 = !{i32 2, !"Debug Info Version", i32 3}
!32 = !{i32 8, !"PIC Level", i32 2}
!33 = !{i32 7, !"PIE Level", i32 2}
!34 = !{i32 7, !"uwtable", i32 2}
!35 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!36 = !{!37, !38, i64 0}
!37 = !{!"__libc_errno", !38, i64 0}
!38 = !{!"int", !39, i64 0}
!39 = !{!"omnipotent char", !40, i64 0}
!40 = !{!"Simple C/C++ TBAA"}
!41 = !{!38, !38, i64 0}
!42 = !DILocation(line: 10, column: 10, scope: !2)
!43 = !{!44, !44, i64 0}
!44 = !{!"p2 omnipotent char", !45, i64 0}
!45 = !{!"any p2 pointer", !46, i64 0}
!46 = !{!"any pointer", !39, i64 0}
!47 = !DILocation(line: 10, column: 22, scope: !2)
!48 = !DILocation(line: 16, column: 5, scope: !2)
!49 = !DILocation(line: 16, column: 9, scope: !2)
!50 = !DILocation(line: 16, column: 17, scope: !2)
!51 = !DILocation(line: 16, column: 22, scope: !2, atomGroup: 2, atomRank: 2)
!52 = !DILocation(line: 16, column: 16, scope: !2, atomGroup: 2, atomRank: 1)
!53 = !DILocation(line: 16, column: 35, scope: !2)
!54 = !{!55, !55, i64 0}
!55 = !{!"p1 omnipotent char", !46, i64 0}
!56 = !DILocation(line: 16, column: 30, scope: !2)
!57 = !DILocation(line: 16, column: 16, scope: !2)
!58 = !DILocation(line: 16, column: 16, scope: !2, atomGroup: 1, atomRank: 2)
!59 = !DILocation(line: 16, column: 9, scope: !2, atomGroup: 1, atomRank: 1)
!60 = !DILocation(line: 18, column: 5, scope: !2)
!61 = !DILocation(line: 18, column: 10, scope: !2)
!62 = !DILocation(line: 18, column: 13, scope: !2)
!63 = !DILocation(line: 19, column: 5, scope: !2)
!64 = !DILocation(line: 19, column: 9, scope: !2)
!65 = !DILocation(line: 19, column: 9, scope: !2, atomGroup: 3, atomRank: 1)
!66 = !DILocation(line: 21, column: 5, scope: !2)
!67 = !DILocation(line: 21, column: 15, scope: !2)
!68 = !DILocation(line: 21, column: 15, scope: !2, atomGroup: 4, atomRank: 2)
!69 = !DILocation(line: 21, column: 15, scope: !2, atomGroup: 4, atomRank: 1)
!70 = !DILocation(line: 21, column: 5, scope: !2, atomGroup: 5, atomRank: 1)
!71 = !DILocation(line: 21, column: 5, scope: !2, atomGroup: 6, atomRank: 1)
!72 = !DILocation(line: 22, column: 8, scope: !73, atomGroup: 7, atomRank: 1)
!73 = distinct !DILexicalBlock(scope: !2, file: !3, line: 21, column: 19)
!74 = !DILocation(line: 23, column: 8, scope: !75, atomGroup: 8, atomRank: 1)
!75 = distinct !DILexicalBlock(scope: !73, file: !3, line: 23, column: 2)
!76 = !{!77, !77, i64 0}
!77 = !{!"long", !39, i64 0}
!78 = !DILocation(line: 23, column: 7, scope: !75)
!79 = !DILocation(line: 23, column: 12, scope: !80)
!80 = distinct !DILexicalBlock(scope: !75, file: !3, line: 23, column: 2)
!81 = !DILocation(line: 23, column: 14, scope: !80, atomGroup: 9, atomRank: 1)
!82 = !DILocation(line: 23, column: 2, scope: !75, atomGroup: 10, atomRank: 1)
!83 = !DILocation(line: 24, column: 12, scope: !84)
!84 = distinct !DILexicalBlock(scope: !80, file: !3, line: 23, column: 28)
!85 = !DILocation(line: 24, column: 6, scope: !84)
!86 = !DILocation(line: 24, column: 15, scope: !84, atomGroup: 11, atomRank: 1)
!87 = !{!39, !39, i64 0}
!88 = !DILocation(line: 25, column: 2, scope: !84, atomGroup: 13, atomRank: 1)
!89 = !DILocation(line: 23, column: 24, scope: !80)
!90 = !DILocation(line: 23, column: 24, scope: !80, atomGroup: 12, atomRank: 2)
!91 = !DILocation(line: 23, column: 24, scope: !80, atomGroup: 12, atomRank: 1)
!92 = !DILocation(line: 23, column: 2, scope: !80)
!93 = distinct !{!93, !94, !95, !96}
!94 = !DILocation(line: 23, column: 2, scope: !75)
!95 = !DILocation(line: 25, column: 2, scope: !75)
!96 = !{!"llvm.loop.mustprogress"}
!97 = !DILocation(line: 26, column: 8, scope: !98, atomGroup: 14, atomRank: 1)
!98 = distinct !DILexicalBlock(scope: !73, file: !3, line: 26, column: 2)
!99 = !DILocation(line: 26, column: 7, scope: !98)
!100 = !DILocation(line: 26, column: 12, scope: !101)
!101 = distinct !DILexicalBlock(scope: !98, file: !3, line: 26, column: 2)
!102 = !DILocation(line: 26, column: 14, scope: !101, atomGroup: 15, atomRank: 1)
!103 = !DILocation(line: 26, column: 2, scope: !98, atomGroup: 16, atomRank: 1)
!104 = !DILocation(line: 27, column: 16, scope: !105)
!105 = distinct !DILexicalBlock(scope: !106, file: !3, line: 27, column: 10)
!106 = distinct !DILexicalBlock(scope: !101, file: !3, line: 26, column: 28)
!107 = !DILocation(line: 27, column: 10, scope: !105)
!108 = !DILocation(line: 27, column: 10, scope: !105, atomGroup: 17, atomRank: 2)
!109 = !DILocation(line: 27, column: 10, scope: !105, atomGroup: 17, atomRank: 1)
!110 = !DILocation(line: 29, column: 10, scope: !111)
!111 = distinct !DILexicalBlock(scope: !112, file: !3, line: 29, column: 3)
!112 = distinct !DILexicalBlock(scope: !105, file: !3, line: 27, column: 20)
!113 = !DILocation(line: 29, column: 12, scope: !111)
!114 = !DILocation(line: 29, column: 11, scope: !111, atomGroup: 18, atomRank: 2)
!115 = !DILocation(line: 29, column: 9, scope: !111, atomGroup: 18, atomRank: 1)
!116 = !DILocation(line: 29, column: 8, scope: !111)
!117 = !DILocation(line: 29, column: 15, scope: !118)
!118 = distinct !DILexicalBlock(scope: !111, file: !3, line: 29, column: 3)
!119 = !DILocation(line: 29, column: 17, scope: !118, atomGroup: 19, atomRank: 1)
!120 = !DILocation(line: 29, column: 3, scope: !111, atomGroup: 20, atomRank: 1)
!121 = !DILocation(line: 30, column: 13, scope: !122)
!122 = distinct !DILexicalBlock(scope: !118, file: !3, line: 29, column: 32)
!123 = !DILocation(line: 30, column: 7, scope: !122)
!124 = !DILocation(line: 30, column: 16, scope: !122, atomGroup: 21, atomRank: 1)
!125 = !DILocation(line: 31, column: 3, scope: !122, atomGroup: 23, atomRank: 1)
!126 = !DILocation(line: 29, column: 29, scope: !118)
!127 = !DILocation(line: 29, column: 27, scope: !118)
!128 = !DILocation(line: 29, column: 27, scope: !118, atomGroup: 22, atomRank: 2)
!129 = !DILocation(line: 29, column: 27, scope: !118, atomGroup: 22, atomRank: 1)
!130 = !DILocation(line: 29, column: 3, scope: !118)
!131 = distinct !{!131, !132, !133, !96}
!132 = !DILocation(line: 29, column: 3, scope: !111)
!133 = !DILocation(line: 31, column: 3, scope: !111)
!134 = !DILocation(line: 32, column: 8, scope: !112)
!135 = !DILocation(line: 32, column: 8, scope: !112, atomGroup: 24, atomRank: 2)
!136 = !DILocation(line: 32, column: 8, scope: !112, atomGroup: 24, atomRank: 1)
!137 = !DILocation(line: 33, column: 6, scope: !112)
!138 = !DILocation(line: 34, column: 2, scope: !106, atomGroup: 26, atomRank: 1)
!139 = !DILocation(line: 26, column: 24, scope: !101)
!140 = !DILocation(line: 26, column: 24, scope: !101, atomGroup: 25, atomRank: 2)
!141 = !DILocation(line: 26, column: 24, scope: !101, atomGroup: 25, atomRank: 1)
!142 = !DILocation(line: 26, column: 2, scope: !101)
!143 = distinct !{!143, !144, !145, !96}
!144 = !DILocation(line: 26, column: 2, scope: !98)
!145 = !DILocation(line: 34, column: 2, scope: !98)
!146 = distinct !{!146, !66, !147, !96}
!147 = !DILocation(line: 35, column: 5, scope: !2)
!148 = !DILocation(line: 36, column: 27, scope: !2)
!149 = !DILocation(line: 36, column: 5, scope: !2)
!150 = !DILocation(line: 38, column: 1, scope: !2)
!151 = !DILocation(line: 37, column: 5, scope: !2, atomGroup: 28, atomRank: 1)
!152 = distinct !DISubprogram(name: "atoi", scope: !153, file: !153, line: 485, type: !154, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !10, retainedNodes: !158, keyInstructions: true)
!153 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!154 = !DISubroutineType(types: !155)
!155 = !{!6, !156}
!156 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !157, size: 64)
!157 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !9)
!158 = !{!159}
!159 = !DILocalVariable(name: "__nptr", arg: 1, scope: !152, file: !153, line: 485, type: !156)
!160 = !DILocation(line: 485, column: 26, scope: !152)
!161 = !DILocation(line: 487, column: 24, scope: !152)
!162 = !DILocation(line: 487, column: 16, scope: !152, atomGroup: 1, atomRank: 3)
!163 = !DILocation(line: 487, column: 10, scope: !152, atomGroup: 1, atomRank: 2)
!164 = !DILocation(line: 487, column: 3, scope: !152, atomGroup: 1, atomRank: 1)
!165 = !DISubprogram(name: "printf", scope: !166, file: !166, line: 370, type: !167, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!166 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!167 = !DISubroutineType(types: !168)
!168 = !{!6, !169, null}
!169 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !156)
!170 = !DISubprogram(name: "strtol", scope: !153, file: !153, line: 181, type: !171, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!171 = !DISubroutineType(types: !172)
!172 = !{!24, !169, !173, !6}
!173 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !7)
