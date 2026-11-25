; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c"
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
  br label %6, !dbg !39

6:                                                ; preds = %19, %2
  %7 = load ptr, ptr %4, align 8, !dbg !40, !tbaa !32
  %8 = load i32, ptr %5, align 4, !dbg !42, !tbaa !30
  %9 = sub i32 %8, 1, !dbg !43
  %10 = zext i32 %9 to i64, !dbg !40
  %11 = getelementptr inbounds nuw i32, ptr %7, i64 %10, !dbg !40
  %12 = load i32, ptr %11, align 4, !dbg !44, !tbaa !30
  %13 = load ptr, ptr %4, align 8, !dbg !45, !tbaa !32
  %14 = load i32, ptr %5, align 4, !dbg !46, !tbaa !30
  %15 = zext i32 %14 to i64, !dbg !45
  %16 = getelementptr inbounds nuw i32, ptr %13, i64 %15, !dbg !45
  store i32 %12, ptr %16, align 4, !dbg !47, !tbaa !30
  %17 = load i32, ptr %5, align 4, !dbg !48, !tbaa !30
  %18 = add i32 %17, -1, !dbg !49
  store i32 %18, ptr %5, align 4, !dbg !50, !tbaa !30
  br label %19, !dbg !51

19:                                               ; preds = %6
  %20 = load i32, ptr %5, align 4, !dbg !52, !tbaa !30
  %21 = load i32, ptr %3, align 4, !dbg !53, !tbaa !30
  %22 = icmp ugt i32 %20, %21, !dbg !54
  br i1 %22, label %6, label %23, !dbg !55, !llvm.loop !56

23:                                               ; preds = %19
  %24 = load i32, ptr %3, align 4, !dbg !59, !tbaa !30
  %25 = load ptr, ptr %4, align 8, !dbg !60, !tbaa !32
  %26 = getelementptr inbounds i32, ptr %25, i64 0, !dbg !60
  %27 = load i32, ptr %26, align 4, !dbg !60, !tbaa !30
  %28 = load ptr, ptr %4, align 8, !dbg !61, !tbaa !32
  %29 = getelementptr inbounds i32, ptr %28, i64 1, !dbg !61
  %30 = load i32, ptr %29, align 4, !dbg !61, !tbaa !30
  %31 = load ptr, ptr %4, align 8, !dbg !62, !tbaa !32
  %32 = getelementptr inbounds i32, ptr %31, i64 2, !dbg !62
  %33 = load i32, ptr %32, align 4, !dbg !62, !tbaa !30
  %34 = load ptr, ptr %4, align 8, !dbg !63, !tbaa !32
  %35 = getelementptr inbounds i32, ptr %34, i64 3, !dbg !63
  %36 = load i32, ptr %35, align 4, !dbg !63, !tbaa !30
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %24, i32 noundef %27, i32 noundef %30, i32 noundef %33, i32 noundef %36), !dbg !64
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !65
  ret void, !dbg !66
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !67 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #3 !dbg !72 {
  %1 = alloca i32, align 4
  %2 = alloca [4 x i32], align 16
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !81
    #dbg_declare(ptr %2, !76, !DIExpression(), !82)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !81
    #dbg_declare(ptr %3, !80, !DIExpression(), !83)
  store i32 0, ptr %3, align 4, !dbg !84, !tbaa !30
  br label %4, !dbg !86

4:                                                ; preds = %14, %0
  %5 = load i32, ptr %3, align 4, !dbg !87, !tbaa !30
  %6 = icmp slt i32 %5, 5, !dbg !89
  br i1 %6, label %7, label %17, !dbg !90

7:                                                ; preds = %4
  %8 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !91
  store i32 5, ptr %8, align 16, !dbg !93, !tbaa !30
  %9 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !94
  store i32 6, ptr %9, align 4, !dbg !95, !tbaa !30
  %10 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !96
  store i32 7, ptr %10, align 8, !dbg !97, !tbaa !30
  %11 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !98
  store i32 8, ptr %11, align 4, !dbg !99, !tbaa !30
  %12 = load i32, ptr %3, align 4, !dbg !100, !tbaa !30
  %13 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !101
  call void @foo(i32 noundef %12, ptr noundef %13), !dbg !102
  br label %14, !dbg !103

14:                                               ; preds = %7
  %15 = load i32, ptr %3, align 4, !dbg !104, !tbaa !30
  %16 = add nsw i32 %15, 1, !dbg !105
  store i32 %16, ptr %3, align 4, !dbg !106, !tbaa !30
  br label %4, !dbg !107, !llvm.loop !108

17:                                               ; preds = %4
  %18 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !111
  store i32 5, ptr %18, align 16, !dbg !112, !tbaa !30
  %19 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !113
  store i32 6, ptr %19, align 4, !dbg !114, !tbaa !30
  %20 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !115
  store i32 7, ptr %20, align 8, !dbg !116, !tbaa !30
  %21 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !117
  store i32 8, ptr %21, align 4, !dbg !118, !tbaa !30
  %22 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !119
  call void @foo(i32 noundef -1, ptr noundef %22), !dbg !120
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !121
  ret i32 0, !dbg !122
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
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c", directory: ".", checksumkind: CSK_MD5, checksum: "a3b5aa3c9559876fc2473f99d3c59527")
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
!38 = !DILocation(line: 4, column: 16, scope: !20, atomGroup: 1, atomRank: 1)
!39 = !DILocation(line: 5, column: 3, scope: !20)
!40 = !DILocation(line: 6, column: 16, scope: !41)
!41 = distinct !DILexicalBlock(scope: !20, file: !2, line: 5, column: 6)
!42 = !DILocation(line: 6, column: 22, scope: !41)
!43 = !DILocation(line: 6, column: 23, scope: !41)
!44 = !DILocation(line: 6, column: 16, scope: !41, atomGroup: 2, atomRank: 2)
!45 = !DILocation(line: 6, column: 5, scope: !41)
!46 = !DILocation(line: 6, column: 11, scope: !41)
!47 = !DILocation(line: 6, column: 14, scope: !41, atomGroup: 2, atomRank: 1)
!48 = !DILocation(line: 7, column: 6, scope: !41)
!49 = !DILocation(line: 7, column: 6, scope: !41, atomGroup: 3, atomRank: 2)
!50 = !DILocation(line: 7, column: 6, scope: !41, atomGroup: 3, atomRank: 1)
!51 = !DILocation(line: 8, column: 3, scope: !41)
!52 = !DILocation(line: 8, column: 13, scope: !20)
!53 = !DILocation(line: 8, column: 15, scope: !20)
!54 = !DILocation(line: 8, column: 14, scope: !20, atomGroup: 4, atomRank: 1)
!55 = !DILocation(line: 8, column: 3, scope: !41, atomGroup: 5, atomRank: 1)
!56 = distinct !{!56, !39, !57, !58}
!57 = !DILocation(line: 8, column: 16, scope: !20)
!58 = !{!"llvm.loop.mustprogress"}
!59 = !DILocation(line: 9, column: 30, scope: !20)
!60 = !DILocation(line: 9, column: 33, scope: !20)
!61 = !DILocation(line: 9, column: 43, scope: !20)
!62 = !DILocation(line: 9, column: 53, scope: !20)
!63 = !DILocation(line: 9, column: 63, scope: !20)
!64 = !DILocation(line: 9, column: 3, scope: !20)
!65 = !DILocation(line: 10, column: 1, scope: !20)
!66 = !DILocation(line: 10, column: 1, scope: !20, atomGroup: 6, atomRank: 1)
!67 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 1, type: !68, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!68 = !DISubroutineType(types: !69)
!69 = !{!25, !70, null}
!70 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !71, size: 64)
!71 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!72 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !73, scopeLine: 11, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !75, keyInstructions: true)
!73 = !DISubroutineType(types: !74)
!74 = !{!25}
!75 = !{!76, !80}
!76 = !DILocalVariable(name: "array", scope: !72, file: !2, line: 12, type: !77)
!77 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 128, elements: !78)
!78 = !{!79}
!79 = !DISubrange(count: 4)
!80 = !DILocalVariable(name: "i", scope: !72, file: !2, line: 12, type: !25)
!81 = !DILocation(line: 12, column: 3, scope: !72)
!82 = !DILocation(line: 12, column: 7, scope: !72)
!83 = !DILocation(line: 12, column: 17, scope: !72)
!84 = !DILocation(line: 13, column: 9, scope: !85, atomGroup: 1, atomRank: 1)
!85 = distinct !DILexicalBlock(scope: !72, file: !2, line: 13, column: 3)
!86 = !DILocation(line: 13, column: 8, scope: !85)
!87 = !DILocation(line: 13, column: 13, scope: !88)
!88 = distinct !DILexicalBlock(scope: !85, file: !2, line: 13, column: 3)
!89 = !DILocation(line: 13, column: 14, scope: !88, atomGroup: 2, atomRank: 1)
!90 = !DILocation(line: 13, column: 3, scope: !85, atomGroup: 3, atomRank: 1)
!91 = !DILocation(line: 14, column: 5, scope: !92)
!92 = distinct !DILexicalBlock(scope: !88, file: !2, line: 13, column: 23)
!93 = !DILocation(line: 14, column: 14, scope: !92, atomGroup: 4, atomRank: 1)
!94 = !DILocation(line: 14, column: 19, scope: !92)
!95 = !DILocation(line: 14, column: 28, scope: !92, atomGroup: 5, atomRank: 1)
!96 = !DILocation(line: 14, column: 33, scope: !92)
!97 = !DILocation(line: 14, column: 42, scope: !92, atomGroup: 6, atomRank: 1)
!98 = !DILocation(line: 14, column: 47, scope: !92)
!99 = !DILocation(line: 14, column: 56, scope: !92, atomGroup: 7, atomRank: 1)
!100 = !DILocation(line: 15, column: 9, scope: !92)
!101 = !DILocation(line: 15, column: 12, scope: !92)
!102 = !DILocation(line: 15, column: 5, scope: !92)
!103 = !DILocation(line: 16, column: 3, scope: !92, atomGroup: 9, atomRank: 1)
!104 = !DILocation(line: 13, column: 19, scope: !88)
!105 = !DILocation(line: 13, column: 19, scope: !88, atomGroup: 8, atomRank: 2)
!106 = !DILocation(line: 13, column: 19, scope: !88, atomGroup: 8, atomRank: 1)
!107 = !DILocation(line: 13, column: 3, scope: !88)
!108 = distinct !{!108, !109, !110, !58}
!109 = !DILocation(line: 13, column: 3, scope: !85)
!110 = !DILocation(line: 16, column: 3, scope: !85)
!111 = !DILocation(line: 17, column: 3, scope: !72)
!112 = !DILocation(line: 17, column: 12, scope: !72, atomGroup: 10, atomRank: 1)
!113 = !DILocation(line: 17, column: 17, scope: !72)
!114 = !DILocation(line: 17, column: 26, scope: !72, atomGroup: 11, atomRank: 1)
!115 = !DILocation(line: 17, column: 31, scope: !72)
!116 = !DILocation(line: 17, column: 40, scope: !72, atomGroup: 12, atomRank: 1)
!117 = !DILocation(line: 17, column: 45, scope: !72)
!118 = !DILocation(line: 17, column: 54, scope: !72, atomGroup: 13, atomRank: 1)
!119 = !DILocation(line: 18, column: 20, scope: !72)
!120 = !DILocation(line: 18, column: 3, scope: !72)
!121 = !DILocation(line: 20, column: 1, scope: !72)
!122 = !DILocation(line: 19, column: 3, scope: !72, atomGroup: 15, atomRank: 1)
