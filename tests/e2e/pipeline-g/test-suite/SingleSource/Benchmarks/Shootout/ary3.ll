; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !26 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !37
    #dbg_declare(ptr %4, !30, !DIExpression(), !38)
  store ptr %1, ptr %5, align 8, !tbaa !39
    #dbg_declare(ptr %5, !31, !DIExpression(), !43)
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !44
    #dbg_declare(ptr %6, !32, !DIExpression(), !45)
  %11 = load i32, ptr %4, align 4, !dbg !46, !tbaa !37
  %12 = icmp eq i32 %11, 2, !dbg !47
  br i1 %12, label %13, label %18, !dbg !48

13:                                               ; preds = %2
  %14 = load ptr, ptr %5, align 8, !dbg !49, !tbaa !39
  %15 = getelementptr inbounds ptr, ptr %14, i64 1, !dbg !49
  %16 = load ptr, ptr %15, align 8, !dbg !49, !tbaa !50
  %17 = call i32 @atoi(ptr noundef %16) #7, !dbg !52
  br label %19, !dbg !53

18:                                               ; preds = %2
  br label %19, !dbg !53

19:                                               ; preds = %18, %13
  %20 = phi i32 [ %17, %13 ], [ 1500000, %18 ], !dbg !54
  store i32 %20, ptr %6, align 4, !dbg !55, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !56
    #dbg_declare(ptr %7, !33, !DIExpression(), !57)
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !56
    #dbg_declare(ptr %8, !34, !DIExpression(), !58)
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !56
    #dbg_declare(ptr %9, !35, !DIExpression(), !59)
  call void @llvm.lifetime.start.p0(ptr %10) #6, !dbg !56
    #dbg_declare(ptr %10, !36, !DIExpression(), !60)
  %21 = load i32, ptr %6, align 4, !dbg !61, !tbaa !37
  %22 = sext i32 %21 to i64, !dbg !61
  %23 = call noalias ptr @calloc(i64 noundef %22, i64 noundef 4) #8, !dbg !62
  store ptr %23, ptr %9, align 8, !dbg !63, !tbaa !64
  %24 = load i32, ptr %6, align 4, !dbg !66, !tbaa !37
  %25 = sext i32 %24 to i64, !dbg !66
  %26 = call noalias ptr @calloc(i64 noundef %25, i64 noundef 4) #8, !dbg !67
  store ptr %26, ptr %10, align 8, !dbg !68, !tbaa !64
  store i32 0, ptr %7, align 4, !dbg !69, !tbaa !37
  br label %27, !dbg !71

27:                                               ; preds = %38, %19
  %28 = load i32, ptr %7, align 4, !dbg !72, !tbaa !37
  %29 = load i32, ptr %6, align 4, !dbg !74, !tbaa !37
  %30 = icmp slt i32 %28, %29, !dbg !75
  br i1 %30, label %31, label %41, !dbg !76

31:                                               ; preds = %27
  %32 = load i32, ptr %7, align 4, !dbg !77, !tbaa !37
  %33 = add nsw i32 %32, 1, !dbg !79
  %34 = load ptr, ptr %9, align 8, !dbg !80, !tbaa !64
  %35 = load i32, ptr %7, align 4, !dbg !81, !tbaa !37
  %36 = sext i32 %35 to i64, !dbg !80
  %37 = getelementptr inbounds i32, ptr %34, i64 %36, !dbg !80
  store i32 %33, ptr %37, align 4, !dbg !82, !tbaa !37
  br label %38, !dbg !83

38:                                               ; preds = %31
  %39 = load i32, ptr %7, align 4, !dbg !84, !tbaa !37
  %40 = add nsw i32 %39, 1, !dbg !85
  store i32 %40, ptr %7, align 4, !dbg !86, !tbaa !37
  br label %27, !dbg !87, !llvm.loop !88

41:                                               ; preds = %27
  store i32 0, ptr %8, align 4, !dbg !92, !tbaa !37
  br label %42, !dbg !94

42:                                               ; preds = %67, %41
  %43 = load i32, ptr %8, align 4, !dbg !95, !tbaa !37
  %44 = icmp slt i32 %43, 1000, !dbg !97
  br i1 %44, label %45, label %70, !dbg !98

45:                                               ; preds = %42
  %46 = load i32, ptr %6, align 4, !dbg !99, !tbaa !37
  %47 = sub nsw i32 %46, 1, !dbg !102
  store i32 %47, ptr %7, align 4, !dbg !103, !tbaa !37
  br label %48, !dbg !104

48:                                               ; preds = %63, %45
  %49 = load i32, ptr %7, align 4, !dbg !105, !tbaa !37
  %50 = icmp sge i32 %49, 0, !dbg !107
  br i1 %50, label %51, label %66, !dbg !108

51:                                               ; preds = %48
  %52 = load ptr, ptr %9, align 8, !dbg !109, !tbaa !64
  %53 = load i32, ptr %7, align 4, !dbg !111, !tbaa !37
  %54 = sext i32 %53 to i64, !dbg !109
  %55 = getelementptr inbounds i32, ptr %52, i64 %54, !dbg !109
  %56 = load i32, ptr %55, align 4, !dbg !109, !tbaa !37
  %57 = load ptr, ptr %10, align 8, !dbg !112, !tbaa !64
  %58 = load i32, ptr %7, align 4, !dbg !113, !tbaa !37
  %59 = sext i32 %58 to i64, !dbg !112
  %60 = getelementptr inbounds i32, ptr %57, i64 %59, !dbg !112
  %61 = load i32, ptr %60, align 4, !dbg !114, !tbaa !37
  %62 = add nsw i32 %61, %56, !dbg !115
  store i32 %62, ptr %60, align 4, !dbg !116, !tbaa !37
  br label %63, !dbg !117

63:                                               ; preds = %51
  %64 = load i32, ptr %7, align 4, !dbg !118, !tbaa !37
  %65 = add nsw i32 %64, -1, !dbg !119
  store i32 %65, ptr %7, align 4, !dbg !120, !tbaa !37
  br label %48, !dbg !121, !llvm.loop !122

66:                                               ; preds = %48
  br label %67, !dbg !125

67:                                               ; preds = %66
  %68 = load i32, ptr %8, align 4, !dbg !126, !tbaa !37
  %69 = add nsw i32 %68, 1, !dbg !127
  store i32 %69, ptr %8, align 4, !dbg !128, !tbaa !37
  br label %42, !dbg !129, !llvm.loop !130

70:                                               ; preds = %42
  %71 = load ptr, ptr %10, align 8, !dbg !133, !tbaa !64
  %72 = getelementptr inbounds i32, ptr %71, i64 0, !dbg !133
  %73 = load i32, ptr %72, align 4, !dbg !133, !tbaa !37
  %74 = load ptr, ptr %10, align 8, !dbg !134, !tbaa !64
  %75 = load i32, ptr %6, align 4, !dbg !135, !tbaa !37
  %76 = sub nsw i32 %75, 1, !dbg !136
  %77 = sext i32 %76 to i64, !dbg !134
  %78 = getelementptr inbounds i32, ptr %74, i64 %77, !dbg !134
  %79 = load i32, ptr %78, align 4, !dbg !134, !tbaa !37
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %73, i32 noundef %79), !dbg !137
  %81 = load ptr, ptr %9, align 8, !dbg !138, !tbaa !64
  call void @free(ptr noundef %81) #6, !dbg !139
  %82 = load ptr, ptr %10, align 8, !dbg !140, !tbaa !64
  call void @free(ptr noundef %82) #6, !dbg !141
  call void @llvm.lifetime.end.p0(ptr %10) #6, !dbg !142
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !142
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !142
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !142
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !142
  ret i32 0, !dbg !143
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !144 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !50
    #dbg_declare(ptr %2, !151, !DIExpression(), !152)
  %3 = load ptr, ptr %2, align 8, !dbg !153, !tbaa !50
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #6, !dbg !154
  %5 = trunc i64 %4 to i32, !dbg !155
  ret i32 %5, !dbg !156
}

; Function Attrs: nounwind allocsize(0,1)
declare !dbg !157 noalias ptr @calloc(i64 noundef, i64 noundef) #3

declare !dbg !163 i32 @printf(ptr noundef, ...) #4

; Function Attrs: nounwind
declare !dbg !168 void @free(ptr noundef) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !171 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0,1) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }
attributes #7 = { nounwind willreturn memory(read) }
attributes #8 = { nounwind allocsize(0,1) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!15, !16, !17, !18, !19}
!llvm.ident = !{!20}
!llvm.errno.tbaa = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c", directory: ".", checksumkind: CSK_MD5, checksum: "b74f559392ba941c64c9a558548118f5")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !14, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10, !11, !13}
!9 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!10 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !12, size: 64)
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!14 = !{!0}
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = !{!22, !23, i64 0}
!22 = !{!"__libc_errno", !23, i64 0}
!23 = !{!"int", !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C/C++ TBAA"}
!26 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !27, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !29, keyInstructions: true)
!27 = !DISubroutineType(types: !28)
!28 = !{!10, !10, !11}
!29 = !{!30, !31, !32, !33, !34, !35, !36}
!30 = !DILocalVariable(name: "argc", arg: 1, scope: !26, file: !2, line: 17, type: !10)
!31 = !DILocalVariable(name: "argv", arg: 2, scope: !26, file: !2, line: 17, type: !11)
!32 = !DILocalVariable(name: "n", scope: !26, file: !2, line: 23, type: !10)
!33 = !DILocalVariable(name: "i", scope: !26, file: !2, line: 24, type: !10)
!34 = !DILocalVariable(name: "k", scope: !26, file: !2, line: 24, type: !10)
!35 = !DILocalVariable(name: "x", scope: !26, file: !2, line: 24, type: !9)
!36 = !DILocalVariable(name: "y", scope: !26, file: !2, line: 24, type: !9)
!37 = !{!23, !23, i64 0}
!38 = !DILocation(line: 17, column: 14, scope: !26)
!39 = !{!40, !40, i64 0}
!40 = !{!"p2 omnipotent char", !41, i64 0}
!41 = !{!"any p2 pointer", !42, i64 0}
!42 = !{!"any pointer", !24, i64 0}
!43 = !DILocation(line: 17, column: 26, scope: !26)
!44 = !DILocation(line: 23, column: 3, scope: !26)
!45 = !DILocation(line: 23, column: 7, scope: !26)
!46 = !DILocation(line: 23, column: 13, scope: !26)
!47 = !DILocation(line: 23, column: 18, scope: !26, atomGroup: 2, atomRank: 2)
!48 = !DILocation(line: 23, column: 12, scope: !26, atomGroup: 2, atomRank: 1)
!49 = !DILocation(line: 23, column: 31, scope: !26)
!50 = !{!51, !51, i64 0}
!51 = !{!"p1 omnipotent char", !42, i64 0}
!52 = !DILocation(line: 23, column: 26, scope: !26)
!53 = !DILocation(line: 23, column: 12, scope: !26)
!54 = !DILocation(line: 23, column: 12, scope: !26, atomGroup: 1, atomRank: 2)
!55 = !DILocation(line: 23, column: 7, scope: !26, atomGroup: 1, atomRank: 1)
!56 = !DILocation(line: 24, column: 3, scope: !26)
!57 = !DILocation(line: 24, column: 7, scope: !26)
!58 = !DILocation(line: 24, column: 10, scope: !26)
!59 = !DILocation(line: 24, column: 14, scope: !26)
!60 = !DILocation(line: 24, column: 18, scope: !26)
!61 = !DILocation(line: 26, column: 22, scope: !26)
!62 = !DILocation(line: 26, column: 15, scope: !26, atomGroup: 3, atomRank: 2)
!63 = !DILocation(line: 26, column: 5, scope: !26, atomGroup: 3, atomRank: 1)
!64 = !{!65, !65, i64 0}
!65 = !{!"p1 int", !42, i64 0}
!66 = !DILocation(line: 27, column: 22, scope: !26)
!67 = !DILocation(line: 27, column: 15, scope: !26, atomGroup: 4, atomRank: 2)
!68 = !DILocation(line: 27, column: 5, scope: !26, atomGroup: 4, atomRank: 1)
!69 = !DILocation(line: 29, column: 10, scope: !70, atomGroup: 5, atomRank: 1)
!70 = distinct !DILexicalBlock(scope: !26, file: !2, line: 29, column: 3)
!71 = !DILocation(line: 29, column: 8, scope: !70)
!72 = !DILocation(line: 29, column: 15, scope: !73)
!73 = distinct !DILexicalBlock(scope: !70, file: !2, line: 29, column: 3)
!74 = !DILocation(line: 29, column: 19, scope: !73)
!75 = !DILocation(line: 29, column: 17, scope: !73, atomGroup: 6, atomRank: 1)
!76 = !DILocation(line: 29, column: 3, scope: !70, atomGroup: 7, atomRank: 1)
!77 = !DILocation(line: 30, column: 12, scope: !78)
!78 = distinct !DILexicalBlock(scope: !73, file: !2, line: 29, column: 27)
!79 = !DILocation(line: 30, column: 14, scope: !78, atomGroup: 8, atomRank: 2)
!80 = !DILocation(line: 30, column: 5, scope: !78)
!81 = !DILocation(line: 30, column: 7, scope: !78)
!82 = !DILocation(line: 30, column: 10, scope: !78, atomGroup: 8, atomRank: 1)
!83 = !DILocation(line: 31, column: 3, scope: !78, atomGroup: 10, atomRank: 1)
!84 = !DILocation(line: 29, column: 23, scope: !73)
!85 = !DILocation(line: 29, column: 23, scope: !73, atomGroup: 9, atomRank: 2)
!86 = !DILocation(line: 29, column: 23, scope: !73, atomGroup: 9, atomRank: 1)
!87 = !DILocation(line: 29, column: 3, scope: !73)
!88 = distinct !{!88, !89, !90, !91}
!89 = !DILocation(line: 29, column: 3, scope: !70)
!90 = !DILocation(line: 31, column: 3, scope: !70)
!91 = !{!"llvm.loop.mustprogress"}
!92 = !DILocation(line: 33, column: 9, scope: !93, atomGroup: 11, atomRank: 1)
!93 = distinct !DILexicalBlock(scope: !26, file: !2, line: 33, column: 3)
!94 = !DILocation(line: 33, column: 8, scope: !93)
!95 = !DILocation(line: 33, column: 13, scope: !96)
!96 = distinct !DILexicalBlock(scope: !93, file: !2, line: 33, column: 3)
!97 = !DILocation(line: 33, column: 14, scope: !96, atomGroup: 12, atomRank: 1)
!98 = !DILocation(line: 33, column: 3, scope: !93, atomGroup: 13, atomRank: 1)
!99 = !DILocation(line: 34, column: 14, scope: !100)
!100 = distinct !DILexicalBlock(scope: !101, file: !2, line: 34, column: 5)
!101 = distinct !DILexicalBlock(scope: !96, file: !2, line: 33, column: 26)
!102 = !DILocation(line: 34, column: 15, scope: !100, atomGroup: 14, atomRank: 2)
!103 = !DILocation(line: 34, column: 12, scope: !100, atomGroup: 14, atomRank: 1)
!104 = !DILocation(line: 34, column: 10, scope: !100)
!105 = !DILocation(line: 34, column: 19, scope: !106)
!106 = distinct !DILexicalBlock(scope: !100, file: !2, line: 34, column: 5)
!107 = !DILocation(line: 34, column: 21, scope: !106, atomGroup: 15, atomRank: 1)
!108 = !DILocation(line: 34, column: 5, scope: !100, atomGroup: 16, atomRank: 1)
!109 = !DILocation(line: 35, column: 15, scope: !110)
!110 = distinct !DILexicalBlock(scope: !106, file: !2, line: 34, column: 32)
!111 = !DILocation(line: 35, column: 17, scope: !110)
!112 = !DILocation(line: 35, column: 7, scope: !110)
!113 = !DILocation(line: 35, column: 9, scope: !110)
!114 = !DILocation(line: 35, column: 12, scope: !110)
!115 = !DILocation(line: 35, column: 12, scope: !110, atomGroup: 17, atomRank: 2)
!116 = !DILocation(line: 35, column: 12, scope: !110, atomGroup: 17, atomRank: 1)
!117 = !DILocation(line: 36, column: 5, scope: !110, atomGroup: 19, atomRank: 1)
!118 = !DILocation(line: 34, column: 28, scope: !106)
!119 = !DILocation(line: 34, column: 28, scope: !106, atomGroup: 18, atomRank: 2)
!120 = !DILocation(line: 34, column: 28, scope: !106, atomGroup: 18, atomRank: 1)
!121 = !DILocation(line: 34, column: 5, scope: !106)
!122 = distinct !{!122, !123, !124, !91}
!123 = !DILocation(line: 34, column: 5, scope: !100)
!124 = !DILocation(line: 36, column: 5, scope: !100)
!125 = !DILocation(line: 37, column: 3, scope: !101, atomGroup: 21, atomRank: 1)
!126 = !DILocation(line: 33, column: 22, scope: !96)
!127 = !DILocation(line: 33, column: 22, scope: !96, atomGroup: 20, atomRank: 2)
!128 = !DILocation(line: 33, column: 22, scope: !96, atomGroup: 20, atomRank: 1)
!129 = !DILocation(line: 33, column: 3, scope: !96)
!130 = distinct !{!130, !131, !132, !91}
!131 = !DILocation(line: 33, column: 3, scope: !93)
!132 = !DILocation(line: 37, column: 3, scope: !93)
!133 = !DILocation(line: 39, column: 21, scope: !26)
!134 = !DILocation(line: 39, column: 27, scope: !26)
!135 = !DILocation(line: 39, column: 29, scope: !26)
!136 = !DILocation(line: 39, column: 30, scope: !26)
!137 = !DILocation(line: 39, column: 3, scope: !26)
!138 = !DILocation(line: 41, column: 8, scope: !26)
!139 = !DILocation(line: 41, column: 3, scope: !26)
!140 = !DILocation(line: 42, column: 8, scope: !26)
!141 = !DILocation(line: 42, column: 3, scope: !26)
!142 = !DILocation(line: 45, column: 1, scope: !26)
!143 = !DILocation(line: 44, column: 3, scope: !26, atomGroup: 23, atomRank: 1)
!144 = distinct !DISubprogram(name: "atoi", scope: !145, file: !145, line: 485, type: !146, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !150, keyInstructions: true)
!145 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!146 = !DISubroutineType(types: !147)
!147 = !{!10, !148}
!148 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !149, size: 64)
!149 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!150 = !{!151}
!151 = !DILocalVariable(name: "__nptr", arg: 1, scope: !144, file: !145, line: 485, type: !148)
!152 = !DILocation(line: 485, column: 26, scope: !144)
!153 = !DILocation(line: 487, column: 24, scope: !144)
!154 = !DILocation(line: 487, column: 16, scope: !144, atomGroup: 1, atomRank: 3)
!155 = !DILocation(line: 487, column: 10, scope: !144, atomGroup: 1, atomRank: 2)
!156 = !DILocation(line: 487, column: 3, scope: !144, atomGroup: 1, atomRank: 1)
!157 = !DISubprogram(name: "calloc", scope: !145, file: !145, line: 679, type: !158, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!158 = !DISubroutineType(types: !159)
!159 = !{!13, !160, !160}
!160 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !161, line: 18, baseType: !162)
!161 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!162 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!163 = !DISubprogram(name: "printf", scope: !164, file: !164, line: 370, type: !165, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!164 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!165 = !DISubroutineType(types: !166)
!166 = !{!10, !167, null}
!167 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !148)
!168 = !DISubprogram(name: "free", scope: !145, file: !145, line: 691, type: !169, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!169 = !DISubroutineType(types: !170)
!170 = !{null, !13}
!171 = !DISubprogram(name: "strtol", scope: !145, file: !145, line: 181, type: !172, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!172 = !DISubroutineType(types: !173)
!173 = !{!174, !167, !175, !10}
!174 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!175 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !11)
