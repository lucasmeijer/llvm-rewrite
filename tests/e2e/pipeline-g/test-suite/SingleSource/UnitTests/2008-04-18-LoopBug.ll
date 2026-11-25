; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [16 x i8] c"%d %d %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @foo(i32 noundef %0, ptr noundef %1) #0 !dbg !20 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !30
    #dbg_declare(ptr %3, !27, !DIExpression(), !31)
  store ptr %1, ptr %4, align 8, !tbaa !32
    #dbg_declare(ptr %4, !28, !DIExpression(), !35)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !36
    #dbg_declare(ptr %5, !29, !DIExpression(), !37)
  store i32 3, ptr %5, align 4, !dbg !38, !tbaa !30
  br label %6, !dbg !40

6:                                                ; preds = %21, %2
  %7 = load i32, ptr %5, align 4, !dbg !41, !tbaa !30
  %8 = load i32, ptr %3, align 4, !dbg !43, !tbaa !30
  %9 = icmp ugt i32 %7, %8, !dbg !44
  br i1 %9, label %10, label %24, !dbg !45

10:                                               ; preds = %6
  %11 = load ptr, ptr %4, align 8, !dbg !46, !tbaa !32
  %12 = load i32, ptr %5, align 4, !dbg !47, !tbaa !30
  %13 = sub i32 %12, 1, !dbg !48
  %14 = zext i32 %13 to i64, !dbg !46
  %15 = getelementptr inbounds nuw i32, ptr %11, i64 %14, !dbg !46
  %16 = load i32, ptr %15, align 4, !dbg !49, !tbaa !30
  %17 = load ptr, ptr %4, align 8, !dbg !50, !tbaa !32
  %18 = load i32, ptr %5, align 4, !dbg !51, !tbaa !30
  %19 = zext i32 %18 to i64, !dbg !50
  %20 = getelementptr inbounds nuw i32, ptr %17, i64 %19, !dbg !50
  store i32 %16, ptr %20, align 4, !dbg !52, !tbaa !30
  br label %21, !dbg !53

21:                                               ; preds = %10
  %22 = load i32, ptr %5, align 4, !dbg !54, !tbaa !30
  %23 = add i32 %22, -1, !dbg !55
  store i32 %23, ptr %5, align 4, !dbg !56, !tbaa !30
  br label %6, !dbg !57, !llvm.loop !58

24:                                               ; preds = %6
  %25 = load i32, ptr %3, align 4, !dbg !62, !tbaa !30
  %26 = load ptr, ptr %4, align 8, !dbg !63, !tbaa !32
  %27 = getelementptr inbounds i32, ptr %26, i64 0, !dbg !63
  %28 = load i32, ptr %27, align 4, !dbg !63, !tbaa !30
  %29 = load ptr, ptr %4, align 8, !dbg !64, !tbaa !32
  %30 = getelementptr inbounds i32, ptr %29, i64 1, !dbg !64
  %31 = load i32, ptr %30, align 4, !dbg !64, !tbaa !30
  %32 = load ptr, ptr %4, align 8, !dbg !65, !tbaa !32
  %33 = getelementptr inbounds i32, ptr %32, i64 2, !dbg !65
  %34 = load i32, ptr %33, align 4, !dbg !65, !tbaa !30
  %35 = load ptr, ptr %4, align 8, !dbg !66, !tbaa !32
  %36 = getelementptr inbounds i32, ptr %35, i64 3, !dbg !66
  %37 = load i32, ptr %36, align 4, !dbg !66, !tbaa !30
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25, i32 noundef %28, i32 noundef %31, i32 noundef %34, i32 noundef %37), !dbg !67
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !68
  ret void, !dbg !69
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !70 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #3 !dbg !75 {
  %1 = alloca i32, align 4
  %2 = alloca [4 x i32], align 16
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !84
    #dbg_declare(ptr %2, !79, !DIExpression(), !85)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !84
    #dbg_declare(ptr %3, !83, !DIExpression(), !86)
  store i32 0, ptr %3, align 4, !dbg !87, !tbaa !30
  br label %4, !dbg !89

4:                                                ; preds = %14, %0
  %5 = load i32, ptr %3, align 4, !dbg !90, !tbaa !30
  %6 = icmp slt i32 %5, 5, !dbg !92
  br i1 %6, label %7, label %17, !dbg !93

7:                                                ; preds = %4
  %8 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !94
  store i32 5, ptr %8, align 16, !dbg !96, !tbaa !30
  %9 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !97
  store i32 6, ptr %9, align 4, !dbg !98, !tbaa !30
  %10 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !99
  store i32 7, ptr %10, align 8, !dbg !100, !tbaa !30
  %11 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !101
  store i32 8, ptr %11, align 4, !dbg !102, !tbaa !30
  %12 = load i32, ptr %3, align 4, !dbg !103, !tbaa !30
  %13 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !104
  call void @foo(i32 noundef %12, ptr noundef %13), !dbg !105
  br label %14, !dbg !106

14:                                               ; preds = %7
  %15 = load i32, ptr %3, align 4, !dbg !107, !tbaa !30
  %16 = add nsw i32 %15, 1, !dbg !108
  store i32 %16, ptr %3, align 4, !dbg !109, !tbaa !30
  br label %4, !dbg !110, !llvm.loop !111

17:                                               ; preds = %4
  %18 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !114
  store i32 5, ptr %18, align 16, !dbg !115, !tbaa !30
  %19 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !116
  store i32 6, ptr %19, align 4, !dbg !117, !tbaa !30
  %20 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !118
  store i32 7, ptr %20, align 8, !dbg !119, !tbaa !30
  %21 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !120
  store i32 8, ptr %21, align 4, !dbg !121, !tbaa !30
  %22 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !122
  call void @foo(i32 noundef -1, ptr noundef %22), !dbg !123
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !124
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !124
  ret i32 0, !dbg !125
}

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c", directory: ".", checksumkind: CSK_MD5, checksum: "6629e67c29e6bebaab1299075480e473")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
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
!20 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23, !24}
!23 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !{!27, !28, !29}
!27 = !DILocalVariable(name: "i", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!28 = !DILocalVariable(name: "array", arg: 2, scope: !20, file: !2, line: 3, type: !24)
!29 = !DILocalVariable(name: "j", scope: !20, file: !2, line: 4, type: !23)
!30 = !{!17, !17, i64 0}
!31 = !DILocation(line: 3, column: 24, scope: !20)
!32 = !{!33, !33, i64 0}
!33 = !{!"p1 int", !34, i64 0}
!34 = !{!"any pointer", !18, i64 0}
!35 = !DILocation(line: 3, column: 31, scope: !20)
!36 = !DILocation(line: 4, column: 3, scope: !20)
!37 = !DILocation(line: 4, column: 16, scope: !20)
!38 = !DILocation(line: 5, column: 9, scope: !39, atomGroup: 1, atomRank: 1)
!39 = distinct !DILexicalBlock(scope: !20, file: !2, line: 5, column: 3)
!40 = !DILocation(line: 5, column: 8, scope: !39)
!41 = !DILocation(line: 5, column: 13, scope: !42)
!42 = distinct !DILexicalBlock(scope: !39, file: !2, line: 5, column: 3)
!43 = !DILocation(line: 5, column: 15, scope: !42)
!44 = !DILocation(line: 5, column: 14, scope: !42, atomGroup: 2, atomRank: 1)
!45 = !DILocation(line: 5, column: 3, scope: !39, atomGroup: 3, atomRank: 1)
!46 = !DILocation(line: 6, column: 16, scope: !42)
!47 = !DILocation(line: 6, column: 22, scope: !42)
!48 = !DILocation(line: 6, column: 23, scope: !42)
!49 = !DILocation(line: 6, column: 16, scope: !42, atomGroup: 4, atomRank: 2)
!50 = !DILocation(line: 6, column: 5, scope: !42)
!51 = !DILocation(line: 6, column: 11, scope: !42)
!52 = !DILocation(line: 6, column: 14, scope: !42, atomGroup: 4, atomRank: 1)
!53 = !DILocation(line: 6, column: 5, scope: !42, atomGroup: 6, atomRank: 1)
!54 = !DILocation(line: 5, column: 19, scope: !42)
!55 = !DILocation(line: 5, column: 19, scope: !42, atomGroup: 5, atomRank: 2)
!56 = !DILocation(line: 5, column: 19, scope: !42, atomGroup: 5, atomRank: 1)
!57 = !DILocation(line: 5, column: 3, scope: !42)
!58 = distinct !{!58, !59, !60, !61}
!59 = !DILocation(line: 5, column: 3, scope: !39)
!60 = !DILocation(line: 6, column: 25, scope: !39)
!61 = !{!"llvm.loop.mustprogress"}
!62 = !DILocation(line: 7, column: 30, scope: !20)
!63 = !DILocation(line: 7, column: 33, scope: !20)
!64 = !DILocation(line: 7, column: 43, scope: !20)
!65 = !DILocation(line: 7, column: 53, scope: !20)
!66 = !DILocation(line: 7, column: 63, scope: !20)
!67 = !DILocation(line: 7, column: 3, scope: !20)
!68 = !DILocation(line: 8, column: 1, scope: !20)
!69 = !DILocation(line: 8, column: 1, scope: !20, atomGroup: 7, atomRank: 1)
!70 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 1, type: !71, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!71 = !DISubroutineType(types: !72)
!72 = !{!25, !73, null}
!73 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !74, size: 64)
!74 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!75 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !76, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !78, keyInstructions: true)
!76 = !DISubroutineType(types: !77)
!77 = !{!25}
!78 = !{!79, !83}
!79 = !DILocalVariable(name: "array", scope: !75, file: !2, line: 10, type: !80)
!80 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 128, elements: !81)
!81 = !{!82}
!82 = !DISubrange(count: 4)
!83 = !DILocalVariable(name: "i", scope: !75, file: !2, line: 10, type: !25)
!84 = !DILocation(line: 10, column: 3, scope: !75)
!85 = !DILocation(line: 10, column: 7, scope: !75)
!86 = !DILocation(line: 10, column: 17, scope: !75)
!87 = !DILocation(line: 11, column: 9, scope: !88, atomGroup: 1, atomRank: 1)
!88 = distinct !DILexicalBlock(scope: !75, file: !2, line: 11, column: 3)
!89 = !DILocation(line: 11, column: 8, scope: !88)
!90 = !DILocation(line: 11, column: 13, scope: !91)
!91 = distinct !DILexicalBlock(scope: !88, file: !2, line: 11, column: 3)
!92 = !DILocation(line: 11, column: 14, scope: !91, atomGroup: 2, atomRank: 1)
!93 = !DILocation(line: 11, column: 3, scope: !88, atomGroup: 3, atomRank: 1)
!94 = !DILocation(line: 12, column: 5, scope: !95)
!95 = distinct !DILexicalBlock(scope: !91, file: !2, line: 11, column: 23)
!96 = !DILocation(line: 12, column: 14, scope: !95, atomGroup: 4, atomRank: 1)
!97 = !DILocation(line: 12, column: 19, scope: !95)
!98 = !DILocation(line: 12, column: 28, scope: !95, atomGroup: 5, atomRank: 1)
!99 = !DILocation(line: 12, column: 33, scope: !95)
!100 = !DILocation(line: 12, column: 42, scope: !95, atomGroup: 6, atomRank: 1)
!101 = !DILocation(line: 12, column: 47, scope: !95)
!102 = !DILocation(line: 12, column: 56, scope: !95, atomGroup: 7, atomRank: 1)
!103 = !DILocation(line: 13, column: 9, scope: !95)
!104 = !DILocation(line: 13, column: 12, scope: !95)
!105 = !DILocation(line: 13, column: 5, scope: !95)
!106 = !DILocation(line: 14, column: 3, scope: !95, atomGroup: 9, atomRank: 1)
!107 = !DILocation(line: 11, column: 19, scope: !91)
!108 = !DILocation(line: 11, column: 19, scope: !91, atomGroup: 8, atomRank: 2)
!109 = !DILocation(line: 11, column: 19, scope: !91, atomGroup: 8, atomRank: 1)
!110 = !DILocation(line: 11, column: 3, scope: !91)
!111 = distinct !{!111, !112, !113, !61}
!112 = !DILocation(line: 11, column: 3, scope: !88)
!113 = !DILocation(line: 14, column: 3, scope: !88)
!114 = !DILocation(line: 15, column: 3, scope: !75)
!115 = !DILocation(line: 15, column: 12, scope: !75, atomGroup: 10, atomRank: 1)
!116 = !DILocation(line: 15, column: 17, scope: !75)
!117 = !DILocation(line: 15, column: 26, scope: !75, atomGroup: 11, atomRank: 1)
!118 = !DILocation(line: 15, column: 31, scope: !75)
!119 = !DILocation(line: 15, column: 40, scope: !75, atomGroup: 12, atomRank: 1)
!120 = !DILocation(line: 15, column: 45, scope: !75)
!121 = !DILocation(line: 15, column: 54, scope: !75, atomGroup: 13, atomRank: 1)
!122 = !DILocation(line: 16, column: 20, scope: !75)
!123 = !DILocation(line: 16, column: 3, scope: !75)
!124 = !DILocation(line: 18, column: 1, scope: !75)
!125 = !DILocation(line: 17, column: 3, scope: !75, atomGroup: 15, atomRank: 1)
