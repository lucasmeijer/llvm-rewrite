; @source: tests/e2e/src/control/short_circuit.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/short_circuit.c'
source_filename = "tests/e2e/src/control/short_circuit.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0
@calls = internal global i32 0, align 4, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !35
    #dbg_declare(ptr %2, !27, !DIExpression(), !36)
  store i32 0, ptr %2, align 4, !dbg !37, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !39
    #dbg_declare(ptr %3, !28, !DIExpression(), !40)
  store i32 0, ptr %3, align 4, !dbg !41, !tbaa !38
  br label %7, !dbg !39

7:                                                ; preds = %53, %0
  %8 = load i32, ptr %3, align 4, !dbg !42, !tbaa !38
  %9 = icmp slt i32 %8, 8, !dbg !43
  br i1 %9, label %11, label %10, !dbg !44

10:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !45
  br label %56

11:                                               ; preds = %7
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !46
    #dbg_declare(ptr %4, !30, !DIExpression(), !47)
  %12 = load i32, ptr %3, align 4, !dbg !48, !tbaa !38
  %13 = and i32 %12, 1, !dbg !49
  store i32 %13, ptr %4, align 4, !dbg !50, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !46
    #dbg_declare(ptr %5, !33, !DIExpression(), !51)
  %14 = load i32, ptr %3, align 4, !dbg !52, !tbaa !38
  %15 = ashr i32 %14, 1, !dbg !53
  %16 = and i32 %15, 1, !dbg !54
  store i32 %16, ptr %5, align 4, !dbg !55, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !46
    #dbg_declare(ptr %6, !34, !DIExpression(), !56)
  %17 = load i32, ptr %3, align 4, !dbg !57, !tbaa !38
  %18 = ashr i32 %17, 2, !dbg !58
  %19 = and i32 %18, 1, !dbg !59
  store i32 %19, ptr %6, align 4, !dbg !60, !tbaa !38
  %20 = load i32, ptr %4, align 4, !dbg !61, !tbaa !38
  %21 = call i32 @t(i32 noundef %20), !dbg !62
  %22 = icmp ne i32 %21, 0, !dbg !63
  br i1 %22, label %23, label %27, !dbg !64

23:                                               ; preds = %11
  %24 = load i32, ptr %5, align 4, !dbg !65, !tbaa !38
  %25 = call i32 @t(i32 noundef %24), !dbg !66
  %26 = icmp ne i32 %25, 0, !dbg !67
  br i1 %26, label %31, label %27, !dbg !68

27:                                               ; preds = %23, %11
  %28 = load i32, ptr %6, align 4, !dbg !69, !tbaa !38
  %29 = call i32 @t(i32 noundef %28), !dbg !70
  %30 = icmp ne i32 %29, 0, !dbg !71
  br label %31, !dbg !71

31:                                               ; preds = %27, %23
  %32 = phi i1 [ true, %23 ], [ %30, %27 ]
  %33 = zext i1 %32 to i32, !dbg !71
  %34 = load i32, ptr %2, align 4, !dbg !72, !tbaa !38
  %35 = add nsw i32 %34, %33, !dbg !73
  store i32 %35, ptr %2, align 4, !dbg !74, !tbaa !38
  %36 = load i32, ptr %4, align 4, !dbg !75, !tbaa !38
  %37 = call i32 @t(i32 noundef %36), !dbg !76
  %38 = icmp ne i32 %37, 0, !dbg !77
  br i1 %38, label %43, label %39, !dbg !78

39:                                               ; preds = %31
  %40 = load i32, ptr %5, align 4, !dbg !79, !tbaa !38
  %41 = call i32 @t(i32 noundef %40), !dbg !80
  %42 = icmp ne i32 %41, 0, !dbg !81
  br i1 %42, label %43, label %48, !dbg !82

43:                                               ; preds = %39, %31
  %44 = load i32, ptr %6, align 4, !dbg !83, !tbaa !38
  %45 = call i32 @t(i32 noundef %44), !dbg !84
  %46 = icmp ne i32 %45, 0, !dbg !85
  %47 = xor i1 %46, true, !dbg !85
  br label %48

48:                                               ; preds = %43, %39
  %49 = phi i1 [ false, %39 ], [ %47, %43 ], !dbg !86
  %50 = zext i1 %49 to i32, !dbg !87
  %51 = load i32, ptr %2, align 4, !dbg !88, !tbaa !38
  %52 = add nsw i32 %51, %50, !dbg !89
  store i32 %52, ptr %2, align 4, !dbg !90, !tbaa !38
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !91
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !91
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !91
  br label %53, !dbg !92

53:                                               ; preds = %48
  %54 = load i32, ptr %3, align 4, !dbg !93, !tbaa !38
  %55 = add nsw i32 %54, 1, !dbg !94
  store i32 %55, ptr %3, align 4, !dbg !95, !tbaa !38
  br label %7, !dbg !45, !llvm.loop !96

56:                                               ; preds = %10
  %57 = load i32, ptr %2, align 4, !dbg !100, !tbaa !38
  %58 = load i32, ptr @calls, align 4, !dbg !101, !tbaa !38
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %57, i32 noundef %58), !dbg !102
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !103
  ret i32 0, !dbg !104
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @t(i32 noundef %0) #0 !dbg !105 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !38
    #dbg_declare(ptr %2, !109, !DIExpression(), !110)
  %3 = load i32, ptr @calls, align 4, !dbg !111, !tbaa !38
  %4 = add nsw i32 %3, 1, !dbg !112
  store i32 %4, ptr @calls, align 4, !dbg !113, !tbaa !38
  %5 = load i32, ptr %2, align 4, !dbg !114, !tbaa !38
  ret i32 %5, !dbg !115
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !116 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!12, !13, !14, !15, !16}
!llvm.ident = !{!17}
!llvm.errno.tbaa = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/short_circuit.c", directory: ".", checksumkind: CSK_MD5, checksum: "2b088035ed328747f7a4347ec67c88e1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "calls", scope: !9, file: !2, line: 2, type: !11, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
!10 = !{!0, !7}
!11 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = !{!19, !20, i64 0}
!19 = !{!"__libc_errno", !20, i64 0}
!20 = !{!"int", !21, i64 0}
!21 = !{!"omnipotent char", !22, i64 0}
!22 = !{!"Simple C/C++ TBAA"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 4, type: !24, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !26, keyInstructions: true)
!24 = !DISubroutineType(types: !25)
!25 = !{!11}
!26 = !{!27, !28, !30, !33, !34}
!27 = !DILocalVariable(name: "r", scope: !23, file: !2, line: 5, type: !11)
!28 = !DILocalVariable(name: "i", scope: !29, file: !2, line: 6, type: !11)
!29 = distinct !DILexicalBlock(scope: !23, file: !2, line: 6, column: 3)
!30 = !DILocalVariable(name: "a", scope: !31, file: !2, line: 7, type: !11)
!31 = distinct !DILexicalBlock(scope: !32, file: !2, line: 6, column: 31)
!32 = distinct !DILexicalBlock(scope: !29, file: !2, line: 6, column: 3)
!33 = !DILocalVariable(name: "b", scope: !31, file: !2, line: 7, type: !11)
!34 = !DILocalVariable(name: "c", scope: !31, file: !2, line: 7, type: !11)
!35 = !DILocation(line: 5, column: 3, scope: !23)
!36 = !DILocation(line: 5, column: 7, scope: !23)
!37 = !DILocation(line: 5, column: 7, scope: !23, atomGroup: 1, atomRank: 1)
!38 = !{!20, !20, i64 0}
!39 = !DILocation(line: 6, column: 8, scope: !29)
!40 = !DILocation(line: 6, column: 12, scope: !29)
!41 = !DILocation(line: 6, column: 12, scope: !29, atomGroup: 2, atomRank: 1)
!42 = !DILocation(line: 6, column: 19, scope: !32)
!43 = !DILocation(line: 6, column: 21, scope: !32, atomGroup: 3, atomRank: 1)
!44 = !DILocation(line: 6, column: 3, scope: !29, atomGroup: 4, atomRank: 1)
!45 = !DILocation(line: 6, column: 3, scope: !32)
!46 = !DILocation(line: 7, column: 5, scope: !31)
!47 = !DILocation(line: 7, column: 9, scope: !31)
!48 = !DILocation(line: 7, column: 13, scope: !31)
!49 = !DILocation(line: 7, column: 15, scope: !31, atomGroup: 5, atomRank: 2)
!50 = !DILocation(line: 7, column: 9, scope: !31, atomGroup: 5, atomRank: 1)
!51 = !DILocation(line: 7, column: 20, scope: !31)
!52 = !DILocation(line: 7, column: 25, scope: !31)
!53 = !DILocation(line: 7, column: 27, scope: !31)
!54 = !DILocation(line: 7, column: 33, scope: !31, atomGroup: 6, atomRank: 2)
!55 = !DILocation(line: 7, column: 20, scope: !31, atomGroup: 6, atomRank: 1)
!56 = !DILocation(line: 7, column: 38, scope: !31)
!57 = !DILocation(line: 7, column: 43, scope: !31)
!58 = !DILocation(line: 7, column: 45, scope: !31)
!59 = !DILocation(line: 7, column: 51, scope: !31, atomGroup: 7, atomRank: 2)
!60 = !DILocation(line: 7, column: 38, scope: !31, atomGroup: 7, atomRank: 1)
!61 = !DILocation(line: 8, column: 13, scope: !31)
!62 = !DILocation(line: 8, column: 11, scope: !31)
!63 = !DILocation(line: 8, column: 11, scope: !31, atomGroup: 9, atomRank: 2)
!64 = !DILocation(line: 8, column: 16, scope: !31, atomGroup: 9, atomRank: 1)
!65 = !DILocation(line: 8, column: 21, scope: !31)
!66 = !DILocation(line: 8, column: 19, scope: !31)
!67 = !DILocation(line: 8, column: 19, scope: !31, atomGroup: 10, atomRank: 2)
!68 = !DILocation(line: 8, column: 25, scope: !31, atomGroup: 10, atomRank: 1)
!69 = !DILocation(line: 8, column: 30, scope: !31)
!70 = !DILocation(line: 8, column: 28, scope: !31)
!71 = !DILocation(line: 8, column: 25, scope: !31)
!72 = !DILocation(line: 8, column: 7, scope: !31)
!73 = !DILocation(line: 8, column: 7, scope: !31, atomGroup: 8, atomRank: 2)
!74 = !DILocation(line: 8, column: 7, scope: !31, atomGroup: 8, atomRank: 1)
!75 = !DILocation(line: 9, column: 13, scope: !31)
!76 = !DILocation(line: 9, column: 11, scope: !31)
!77 = !DILocation(line: 9, column: 11, scope: !31, atomGroup: 12, atomRank: 2)
!78 = !DILocation(line: 9, column: 16, scope: !31, atomGroup: 12, atomRank: 1)
!79 = !DILocation(line: 9, column: 21, scope: !31)
!80 = !DILocation(line: 9, column: 19, scope: !31)
!81 = !DILocation(line: 9, column: 19, scope: !31, atomGroup: 13, atomRank: 2)
!82 = !DILocation(line: 9, column: 25, scope: !31, atomGroup: 13, atomRank: 1)
!83 = !DILocation(line: 9, column: 31, scope: !31)
!84 = !DILocation(line: 9, column: 29, scope: !31)
!85 = !DILocation(line: 9, column: 28, scope: !31)
!86 = !DILocation(line: 0, scope: !31)
!87 = !DILocation(line: 9, column: 25, scope: !31)
!88 = !DILocation(line: 9, column: 7, scope: !31)
!89 = !DILocation(line: 9, column: 7, scope: !31, atomGroup: 11, atomRank: 2)
!90 = !DILocation(line: 9, column: 7, scope: !31, atomGroup: 11, atomRank: 1)
!91 = !DILocation(line: 10, column: 3, scope: !32)
!92 = !DILocation(line: 10, column: 3, scope: !31, atomGroup: 15, atomRank: 1)
!93 = !DILocation(line: 6, column: 27, scope: !32)
!94 = !DILocation(line: 6, column: 27, scope: !32, atomGroup: 14, atomRank: 2)
!95 = !DILocation(line: 6, column: 27, scope: !32, atomGroup: 14, atomRank: 1)
!96 = distinct !{!96, !97, !98, !99}
!97 = !DILocation(line: 6, column: 3, scope: !29)
!98 = !DILocation(line: 10, column: 3, scope: !29)
!99 = !{!"llvm.loop.mustprogress"}
!100 = !DILocation(line: 11, column: 21, scope: !23)
!101 = !DILocation(line: 11, column: 24, scope: !23)
!102 = !DILocation(line: 11, column: 3, scope: !23)
!103 = !DILocation(line: 13, column: 1, scope: !23)
!104 = !DILocation(line: 12, column: 3, scope: !23, atomGroup: 17, atomRank: 1)
!105 = distinct !DISubprogram(name: "t", scope: !2, file: !2, line: 3, type: !106, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !108, keyInstructions: true)
!106 = !DISubroutineType(types: !107)
!107 = !{!11, !11}
!108 = !{!109}
!109 = !DILocalVariable(name: "v", arg: 1, scope: !105, file: !2, line: 3, type: !11)
!110 = !DILocation(line: 3, column: 18, scope: !105)
!111 = !DILocation(line: 3, column: 28, scope: !105)
!112 = !DILocation(line: 3, column: 28, scope: !105, atomGroup: 1, atomRank: 2)
!113 = !DILocation(line: 3, column: 28, scope: !105, atomGroup: 1, atomRank: 1)
!114 = !DILocation(line: 3, column: 39, scope: !105, atomGroup: 2, atomRank: 2)
!115 = !DILocation(line: 3, column: 32, scope: !105, atomGroup: 2, atomRank: 1)
!116 = !DISubprogram(name: "printf", scope: !117, file: !117, line: 370, type: !118, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!117 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!118 = !DISubroutineType(types: !119)
!119 = !{!11, !120, null}
!120 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !121)
!121 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !122, size: 64)
!122 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
