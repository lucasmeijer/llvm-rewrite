; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@x = dso_local global i32 0, align 4, !dbg !0
@.str = private unnamed_addr constant [8 x i8] c"%d, %d\0A\00", align 1, !dbg !7
@.str.1 = private unnamed_addr constant [11 x i8] c"test = %d\0A\00", align 1, !dbg !13

; Function Attrs: nounwind uwtable
define dso_local i32 @foo(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !30 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !39
    #dbg_declare(ptr %4, !35, !DIExpression(), !42)
  store i32 %1, ptr %5, align 4, !tbaa !43
    #dbg_declare(ptr %5, !36, !DIExpression(), !44)
  store i32 %2, ptr %6, align 4, !tbaa !43
    #dbg_declare(ptr %6, !37, !DIExpression(), !45)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !46
    #dbg_declare(ptr %7, !38, !DIExpression(), !47)
  %8 = load ptr, ptr %4, align 8, !dbg !48, !tbaa !39
  %9 = load i32, ptr %5, align 4, !dbg !49, !tbaa !43
  %10 = atomicrmw add ptr %8, i32 %9 seq_cst, align 4, !dbg !50
  store i32 %10, ptr %7, align 4, !dbg !51, !tbaa !43
  %11 = load i32, ptr %7, align 4, !dbg !52, !tbaa !43
  %12 = load i32, ptr %6, align 4, !dbg !53, !tbaa !43
  %13 = add nsw i32 %11, %12, !dbg !54
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !55
  ret i32 %13, !dbg !56
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !57 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !64
    #dbg_declare(ptr %2, !60, !DIExpression(), !65)
  store i64 0, ptr %2, align 8, !dbg !66, !tbaa !67
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !69
    #dbg_declare(ptr %3, !62, !DIExpression(), !70)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !71
    #dbg_declare(ptr %4, !63, !DIExpression(), !72)
  %5 = call i32 @foo(ptr noundef @x, i32 noundef 1, i32 noundef 2), !dbg !73
  store i32 %5, ptr %4, align 4, !dbg !74, !tbaa !43
  %6 = load i32, ptr %4, align 4, !dbg !75, !tbaa !43
  %7 = load volatile i32, ptr @x, align 4, !dbg !76, !tbaa !43
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %6, i32 noundef %7), !dbg !77
  %9 = cmpxchg ptr @x, i32 1, i32 2 seq_cst seq_cst, align 4, !dbg !78
  %10 = extractvalue { i32, i1 } %9, 0, !dbg !79
  store i32 %10, ptr %4, align 4, !dbg !80, !tbaa !43
  %11 = load i32, ptr %4, align 4, !dbg !81, !tbaa !43
  %12 = load volatile i32, ptr @x, align 4, !dbg !82, !tbaa !43
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %11, i32 noundef %12), !dbg !83
  %14 = atomicrmw xchg ptr @x, i32 1 seq_cst, align 4, !dbg !84
  store i32 %14, ptr %4, align 4, !dbg !85, !tbaa !43
  %15 = load i32, ptr %4, align 4, !dbg !86, !tbaa !43
  %16 = load volatile i32, ptr @x, align 4, !dbg !87, !tbaa !43
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %15, i32 noundef %16), !dbg !88
  store i32 0, ptr %3, align 4, !dbg !89, !tbaa !43
  br label %18, !dbg !91

18:                                               ; preds = %27, %0
  %19 = load i32, ptr %3, align 4, !dbg !92, !tbaa !43
  %20 = icmp slt i32 %19, 5, !dbg !94
  br i1 %20, label %21, label %30, !dbg !95

21:                                               ; preds = %18
  %22 = atomicrmw add ptr %2, i64 1 seq_cst, align 8, !dbg !96
  %23 = add i64 %22, 1, !dbg !96
  %24 = load i64, ptr %2, align 8, !dbg !98, !tbaa !67
  %25 = trunc i64 %24 to i32, !dbg !99
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %25), !dbg !100
  br label %27, !dbg !101

27:                                               ; preds = %21
  %28 = load i32, ptr %3, align 4, !dbg !102, !tbaa !43
  %29 = add nsw i32 %28, 1, !dbg !103
  store i32 %29, ptr %3, align 4, !dbg !104, !tbaa !43
  br label %18, !dbg !105, !llvm.loop !106

30:                                               ; preds = %18
  store i32 0, ptr %3, align 4, !dbg !110, !tbaa !43
  br label %31, !dbg !112

31:                                               ; preds = %39, %30
  %32 = load i32, ptr %3, align 4, !dbg !113, !tbaa !43
  %33 = icmp slt i32 %32, 5, !dbg !115
  br i1 %33, label %34, label %42, !dbg !116

34:                                               ; preds = %31
  %35 = atomicrmw sub ptr %2, i64 1 seq_cst, align 8, !dbg !117
  %36 = load i64, ptr %2, align 8, !dbg !119, !tbaa !67
  %37 = trunc i64 %36 to i32, !dbg !120
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %37), !dbg !121
  br label %39, !dbg !122

39:                                               ; preds = %34
  %40 = load i32, ptr %3, align 4, !dbg !123, !tbaa !43
  %41 = add nsw i32 %40, 1, !dbg !124
  store i32 %41, ptr %3, align 4, !dbg !125, !tbaa !43
  br label %31, !dbg !126, !llvm.loop !127

42:                                               ; preds = %31
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !130
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !130
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !130
  ret i32 0, !dbg !131
}

declare !dbg !132 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 8, type: !18, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c", directory: ".", checksumkind: CSK_MD5, checksum: "9018f0291c76405731cfda8e9b05d229")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!0, !7, !13}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 13, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 64, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 8)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 21, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 88, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 11)
!18 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !5)
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "foo", scope: !3, file: !3, line: 3, type: !31, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !34, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!5, !33, !5, !5}
!33 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!34 = !{!35, !36, !37, !38}
!35 = !DILocalVariable(name: "mem", arg: 1, scope: !30, file: !3, line: 3, type: !33)
!36 = !DILocalVariable(name: "val", arg: 2, scope: !30, file: !3, line: 3, type: !5)
!37 = !DILocalVariable(name: "c", arg: 3, scope: !30, file: !3, line: 3, type: !5)
!38 = !DILocalVariable(name: "oldval", scope: !30, file: !3, line: 4, type: !5)
!39 = !{!40, !40, i64 0}
!40 = !{!"p1 int", !41, i64 0}
!41 = !{!"any pointer", !28, i64 0}
!42 = !DILocation(line: 3, column: 19, scope: !30)
!43 = !{!27, !27, i64 0}
!44 = !DILocation(line: 3, column: 28, scope: !30)
!45 = !DILocation(line: 3, column: 37, scope: !30)
!46 = !DILocation(line: 4, column: 3, scope: !30)
!47 = !DILocation(line: 4, column: 7, scope: !30)
!48 = !DILocation(line: 4, column: 37, scope: !30)
!49 = !DILocation(line: 4, column: 42, scope: !30)
!50 = !DILocation(line: 4, column: 16, scope: !30, atomGroup: 1, atomRank: 2)
!51 = !DILocation(line: 4, column: 7, scope: !30, atomGroup: 1, atomRank: 1)
!52 = !DILocation(line: 5, column: 10, scope: !30)
!53 = !DILocation(line: 5, column: 19, scope: !30)
!54 = !DILocation(line: 5, column: 17, scope: !30, atomGroup: 3, atomRank: 2)
!55 = !DILocation(line: 6, column: 1, scope: !30)
!56 = !DILocation(line: 5, column: 3, scope: !30, atomGroup: 3, atomRank: 1)
!57 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 9, type: !58, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !59, keyInstructions: true)
!58 = !DISubroutineType(types: !4)
!59 = !{!60, !62, !63}
!60 = !DILocalVariable(name: "test", scope: !57, file: !3, line: 10, type: !61)
!61 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!62 = !DILocalVariable(name: "i", scope: !57, file: !3, line: 11, type: !5)
!63 = !DILocalVariable(name: "y", scope: !57, file: !3, line: 12, type: !5)
!64 = !DILocation(line: 10, column: 3, scope: !57)
!65 = !DILocation(line: 10, column: 13, scope: !57)
!66 = !DILocation(line: 10, column: 13, scope: !57, atomGroup: 1, atomRank: 1)
!67 = !{!68, !68, i64 0}
!68 = !{!"long long", !28, i64 0}
!69 = !DILocation(line: 11, column: 3, scope: !57)
!70 = !DILocation(line: 11, column: 7, scope: !57)
!71 = !DILocation(line: 12, column: 3, scope: !57)
!72 = !DILocation(line: 12, column: 7, scope: !57)
!73 = !DILocation(line: 12, column: 11, scope: !57, atomGroup: 2, atomRank: 2)
!74 = !DILocation(line: 12, column: 7, scope: !57, atomGroup: 2, atomRank: 1)
!75 = !DILocation(line: 13, column: 22, scope: !57)
!76 = !DILocation(line: 13, column: 25, scope: !57)
!77 = !DILocation(line: 13, column: 3, scope: !57)
!78 = !DILocation(line: 14, column: 7, scope: !57)
!79 = !DILocation(line: 14, column: 7, scope: !57, atomGroup: 3, atomRank: 2)
!80 = !DILocation(line: 14, column: 5, scope: !57, atomGroup: 3, atomRank: 1)
!81 = !DILocation(line: 15, column: 22, scope: !57)
!82 = !DILocation(line: 15, column: 25, scope: !57)
!83 = !DILocation(line: 15, column: 3, scope: !57)
!84 = !DILocation(line: 16, column: 7, scope: !57, atomGroup: 4, atomRank: 2)
!85 = !DILocation(line: 16, column: 5, scope: !57, atomGroup: 4, atomRank: 1)
!86 = !DILocation(line: 17, column: 22, scope: !57)
!87 = !DILocation(line: 17, column: 25, scope: !57)
!88 = !DILocation(line: 17, column: 3, scope: !57)
!89 = !DILocation(line: 19, column: 10, scope: !90, atomGroup: 5, atomRank: 1)
!90 = distinct !DILexicalBlock(scope: !57, file: !3, line: 19, column: 3)
!91 = !DILocation(line: 19, column: 8, scope: !90)
!92 = !DILocation(line: 19, column: 15, scope: !93)
!93 = distinct !DILexicalBlock(scope: !90, file: !3, line: 19, column: 3)
!94 = !DILocation(line: 19, column: 17, scope: !93, atomGroup: 6, atomRank: 1)
!95 = !DILocation(line: 19, column: 3, scope: !90, atomGroup: 7, atomRank: 1)
!96 = !DILocation(line: 20, column: 5, scope: !97)
!97 = distinct !DILexicalBlock(scope: !93, file: !3, line: 19, column: 27)
!98 = !DILocation(line: 21, column: 32, scope: !97)
!99 = !DILocation(line: 21, column: 27, scope: !97)
!100 = !DILocation(line: 21, column: 5, scope: !97)
!101 = !DILocation(line: 22, column: 3, scope: !97, atomGroup: 9, atomRank: 1)
!102 = !DILocation(line: 19, column: 23, scope: !93)
!103 = !DILocation(line: 19, column: 23, scope: !93, atomGroup: 8, atomRank: 2)
!104 = !DILocation(line: 19, column: 23, scope: !93, atomGroup: 8, atomRank: 1)
!105 = !DILocation(line: 19, column: 3, scope: !93)
!106 = distinct !{!106, !107, !108, !109}
!107 = !DILocation(line: 19, column: 3, scope: !90)
!108 = !DILocation(line: 22, column: 3, scope: !90)
!109 = !{!"llvm.loop.mustprogress"}
!110 = !DILocation(line: 24, column: 10, scope: !111, atomGroup: 10, atomRank: 1)
!111 = distinct !DILexicalBlock(scope: !57, file: !3, line: 24, column: 3)
!112 = !DILocation(line: 24, column: 8, scope: !111)
!113 = !DILocation(line: 24, column: 15, scope: !114)
!114 = distinct !DILexicalBlock(scope: !111, file: !3, line: 24, column: 3)
!115 = !DILocation(line: 24, column: 17, scope: !114, atomGroup: 11, atomRank: 1)
!116 = !DILocation(line: 24, column: 3, scope: !111, atomGroup: 12, atomRank: 1)
!117 = !DILocation(line: 25, column: 5, scope: !118)
!118 = distinct !DILexicalBlock(scope: !114, file: !3, line: 24, column: 27)
!119 = !DILocation(line: 26, column: 32, scope: !118)
!120 = !DILocation(line: 26, column: 27, scope: !118)
!121 = !DILocation(line: 26, column: 5, scope: !118)
!122 = !DILocation(line: 27, column: 3, scope: !118, atomGroup: 14, atomRank: 1)
!123 = !DILocation(line: 24, column: 23, scope: !114)
!124 = !DILocation(line: 24, column: 23, scope: !114, atomGroup: 13, atomRank: 2)
!125 = !DILocation(line: 24, column: 23, scope: !114, atomGroup: 13, atomRank: 1)
!126 = !DILocation(line: 24, column: 3, scope: !114)
!127 = distinct !{!127, !128, !129, !109}
!128 = !DILocation(line: 24, column: 3, scope: !111)
!129 = !DILocation(line: 27, column: 3, scope: !111)
!130 = !DILocation(line: 30, column: 1, scope: !57)
!131 = !DILocation(line: 29, column: 3, scope: !57, atomGroup: 16, atomRank: 1)
!132 = !DISubprogram(name: "printf", scope: !133, file: !133, line: 370, type: !134, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!133 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!134 = !DISubroutineType(types: !135)
!135 = !{!5, !136, null}
!136 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !137)
!137 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !138, size: 64)
!138 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
