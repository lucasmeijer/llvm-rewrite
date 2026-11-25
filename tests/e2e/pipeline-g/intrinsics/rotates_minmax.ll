; @source: tests/e2e/src/intrinsics/rotates_minmax.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/rotates_minmax.c'
source_filename = "tests/e2e/src/intrinsics/rotates_minmax.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"%08x \00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [7 x i8] c"%d %u\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !32 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !44
    #dbg_declare(ptr %2, !37, !DIExpression(), !45)
  store i32 305419896, ptr %2, align 4, !dbg !46, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !48
    #dbg_declare(ptr %3, !38, !DIExpression(), !49)
  store i32 1, ptr %3, align 4, !dbg !50, !tbaa !47
  br label %7, !dbg !48

7:                                                ; preds = %16, %0
  %8 = load i32, ptr %3, align 4, !dbg !51, !tbaa !47
  %9 = icmp slt i32 %8, 32, !dbg !53
  br i1 %9, label %11, label %10, !dbg !54

10:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !55
  br label %19

11:                                               ; preds = %7
  %12 = load i32, ptr %2, align 4, !dbg !56, !tbaa !47
  %13 = load i32, ptr %3, align 4, !dbg !57, !tbaa !47
  %14 = call i32 @rotl(i32 noundef %12, i32 noundef %13), !dbg !58
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14), !dbg !59
  br label %16, !dbg !60

16:                                               ; preds = %11
  %17 = load i32, ptr %3, align 4, !dbg !61, !tbaa !47
  %18 = add nsw i32 %17, 5, !dbg !62
  store i32 %18, ptr %3, align 4, !dbg !63, !tbaa !47
  br label %7, !dbg !55, !llvm.loop !64

19:                                               ; preds = %10
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !68
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !69
    #dbg_declare(ptr %4, !40, !DIExpression(), !70)
  store i32 1000, ptr %4, align 4, !dbg !71, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !72
    #dbg_declare(ptr %5, !41, !DIExpression(), !73)
  store i32 0, ptr %5, align 4, !dbg !74, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !75
    #dbg_declare(ptr %6, !42, !DIExpression(), !76)
  store i32 -50, ptr %6, align 4, !dbg !77, !tbaa !47
  br label %21, !dbg !75

21:                                               ; preds = %36, %19
  %22 = load i32, ptr %6, align 4, !dbg !78, !tbaa !47
  %23 = icmp slt i32 %22, 50, !dbg !80
  br i1 %23, label %25, label %24, !dbg !81

24:                                               ; preds = %21
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !82
  br label %39

25:                                               ; preds = %21
  %26 = load i32, ptr %4, align 4, !dbg !83, !tbaa !47
  %27 = load i32, ptr %6, align 4, !dbg !85, !tbaa !47
  %28 = load i32, ptr %6, align 4, !dbg !86, !tbaa !47
  %29 = mul nsw i32 %27, %28, !dbg !87
  %30 = sub nsw i32 %29, 40, !dbg !88
  %31 = call i32 @imin(i32 noundef %26, i32 noundef %30), !dbg !89
  store i32 %31, ptr %4, align 4, !dbg !90, !tbaa !47
  %32 = load i32, ptr %5, align 4, !dbg !91, !tbaa !47
  %33 = load i32, ptr %6, align 4, !dbg !92, !tbaa !47
  %34 = mul nsw i32 %33, 31, !dbg !93
  %35 = call i32 @umax(i32 noundef %32, i32 noundef %34), !dbg !94
  store i32 %35, ptr %5, align 4, !dbg !95, !tbaa !47
  br label %36, !dbg !96

36:                                               ; preds = %25
  %37 = load i32, ptr %6, align 4, !dbg !97, !tbaa !47
  %38 = add nsw i32 %37, 7, !dbg !98
  store i32 %38, ptr %6, align 4, !dbg !99, !tbaa !47
  br label %21, !dbg !82, !llvm.loop !100

39:                                               ; preds = %24
  %40 = load i32, ptr %4, align 4, !dbg !103, !tbaa !47
  %41 = load i32, ptr %5, align 4, !dbg !104, !tbaa !47
  %42 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %40, i32 noundef %41), !dbg !105
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !106
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !106
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !106
  ret i32 0, !dbg !107
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !108 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @rotl(i32 noundef %0, i32 noundef %1) #0 !dbg !115 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !47
    #dbg_declare(ptr %3, !119, !DIExpression(), !121)
  store i32 %1, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !120, !DIExpression(), !122)
  %5 = load i32, ptr %3, align 4, !dbg !123, !tbaa !47
  %6 = load i32, ptr %4, align 4, !dbg !124, !tbaa !47
  %7 = shl i32 %5, %6, !dbg !125
  %8 = load i32, ptr %3, align 4, !dbg !126, !tbaa !47
  %9 = load i32, ptr %4, align 4, !dbg !127, !tbaa !47
  %10 = sub nsw i32 32, %9, !dbg !128
  %11 = and i32 %10, 31, !dbg !129
  %12 = lshr i32 %8, %11, !dbg !130
  %13 = or i32 %7, %12, !dbg !131
  ret i32 %13, !dbg !132
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @imin(i32 noundef %0, i32 noundef %1) #0 !dbg !133 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !47
    #dbg_declare(ptr %3, !137, !DIExpression(), !139)
  store i32 %1, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !138, !DIExpression(), !140)
  %5 = load i32, ptr %3, align 4, !dbg !141, !tbaa !47
  %6 = load i32, ptr %4, align 4, !dbg !142, !tbaa !47
  %7 = icmp slt i32 %5, %6, !dbg !143
  br i1 %7, label %8, label %10, !dbg !144

8:                                                ; preds = %2
  %9 = load i32, ptr %3, align 4, !dbg !145, !tbaa !47
  br label %12, !dbg !141

10:                                               ; preds = %2
  %11 = load i32, ptr %4, align 4, !dbg !146, !tbaa !47
  br label %12, !dbg !141

12:                                               ; preds = %10, %8
  %13 = phi i32 [ %9, %8 ], [ %11, %10 ], !dbg !147
  ret i32 %13, !dbg !148
}

; Function Attrs: nounwind uwtable
define internal i32 @umax(i32 noundef %0, i32 noundef %1) #0 !dbg !149 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !47
    #dbg_declare(ptr %3, !153, !DIExpression(), !155)
  store i32 %1, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !154, !DIExpression(), !156)
  %5 = load i32, ptr %3, align 4, !dbg !157, !tbaa !47
  %6 = load i32, ptr %4, align 4, !dbg !158, !tbaa !47
  %7 = icmp ugt i32 %5, %6, !dbg !159
  br i1 %7, label %8, label %10, !dbg !160

8:                                                ; preds = %2
  %9 = load i32, ptr %3, align 4, !dbg !161, !tbaa !47
  br label %12, !dbg !157

10:                                               ; preds = %2
  %11 = load i32, ptr %4, align 4, !dbg !162, !tbaa !47
  br label %12, !dbg !157

12:                                               ; preds = %10, %8
  %13 = phi i32 [ %9, %8 ], [ %11, %10 ], !dbg !163
  ret i32 %13, !dbg !164
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!21, !22, !23, !24, !25}
!llvm.ident = !{!26}
!llvm.errno.tbaa = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/rotates_minmax.c", directory: ".", checksumkind: CSK_MD5, checksum: "f4933f18def324c8701e8bb3f0149c90")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 2)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !18, globals: !20, splitDebugInlining: false, nameTableKind: None)
!18 = !{!19}
!19 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!20 = !{!0, !7, !12}
!21 = !{i32 7, !"Dwarf Version", i32 5}
!22 = !{i32 2, !"Debug Info Version", i32 3}
!23 = !{i32 8, !"PIC Level", i32 2}
!24 = !{i32 7, !"PIE Level", i32 2}
!25 = !{i32 7, !"uwtable", i32 2}
!26 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!27 = !{!28, !29, i64 0}
!28 = !{!"__libc_errno", !29, i64 0}
!29 = !{!"int", !30, i64 0}
!30 = !{!"omnipotent char", !31, i64 0}
!31 = !{!"Simple C/C++ TBAA"}
!32 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !33, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !36, keyInstructions: true)
!33 = !DISubroutineType(types: !34)
!34 = !{!35}
!35 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!36 = !{!37, !38, !40, !41, !42}
!37 = !DILocalVariable(name: "x", scope: !32, file: !2, line: 6, type: !19)
!38 = !DILocalVariable(name: "k", scope: !39, file: !2, line: 7, type: !35)
!39 = distinct !DILexicalBlock(scope: !32, file: !2, line: 7, column: 3)
!40 = !DILocalVariable(name: "m", scope: !32, file: !2, line: 9, type: !35)
!41 = !DILocalVariable(name: "M", scope: !32, file: !2, line: 9, type: !19)
!42 = !DILocalVariable(name: "i", scope: !43, file: !2, line: 10, type: !35)
!43 = distinct !DILexicalBlock(scope: !32, file: !2, line: 10, column: 3)
!44 = !DILocation(line: 6, column: 3, scope: !32)
!45 = !DILocation(line: 6, column: 12, scope: !32)
!46 = !DILocation(line: 6, column: 12, scope: !32, atomGroup: 1, atomRank: 1)
!47 = !{!29, !29, i64 0}
!48 = !DILocation(line: 7, column: 8, scope: !39)
!49 = !DILocation(line: 7, column: 12, scope: !39)
!50 = !DILocation(line: 7, column: 12, scope: !39, atomGroup: 2, atomRank: 1)
!51 = !DILocation(line: 7, column: 19, scope: !52)
!52 = distinct !DILexicalBlock(scope: !39, file: !2, line: 7, column: 3)
!53 = !DILocation(line: 7, column: 21, scope: !52, atomGroup: 3, atomRank: 1)
!54 = !DILocation(line: 7, column: 3, scope: !39, atomGroup: 4, atomRank: 1)
!55 = !DILocation(line: 7, column: 3, scope: !52)
!56 = !DILocation(line: 7, column: 56, scope: !52)
!57 = !DILocation(line: 7, column: 59, scope: !52)
!58 = !DILocation(line: 7, column: 51, scope: !52)
!59 = !DILocation(line: 7, column: 35, scope: !52)
!60 = !DILocation(line: 7, column: 35, scope: !52, atomGroup: 6, atomRank: 1)
!61 = !DILocation(line: 7, column: 29, scope: !52)
!62 = !DILocation(line: 7, column: 29, scope: !52, atomGroup: 5, atomRank: 2)
!63 = !DILocation(line: 7, column: 29, scope: !52, atomGroup: 5, atomRank: 1)
!64 = distinct !{!64, !65, !66, !67}
!65 = !DILocation(line: 7, column: 3, scope: !39)
!66 = !DILocation(line: 7, column: 61, scope: !39)
!67 = !{!"llvm.loop.mustprogress"}
!68 = !DILocation(line: 8, column: 3, scope: !32)
!69 = !DILocation(line: 9, column: 3, scope: !32)
!70 = !DILocation(line: 9, column: 7, scope: !32)
!71 = !DILocation(line: 9, column: 7, scope: !32, atomGroup: 7, atomRank: 1)
!72 = !DILocation(line: 9, column: 17, scope: !32)
!73 = !DILocation(line: 9, column: 26, scope: !32)
!74 = !DILocation(line: 9, column: 26, scope: !32, atomGroup: 8, atomRank: 1)
!75 = !DILocation(line: 10, column: 8, scope: !43)
!76 = !DILocation(line: 10, column: 12, scope: !43)
!77 = !DILocation(line: 10, column: 12, scope: !43, atomGroup: 9, atomRank: 1)
!78 = !DILocation(line: 10, column: 21, scope: !79)
!79 = distinct !DILexicalBlock(scope: !43, file: !2, line: 10, column: 3)
!80 = !DILocation(line: 10, column: 23, scope: !79, atomGroup: 10, atomRank: 1)
!81 = !DILocation(line: 10, column: 3, scope: !43, atomGroup: 11, atomRank: 1)
!82 = !DILocation(line: 10, column: 3, scope: !79)
!83 = !DILocation(line: 10, column: 48, scope: !84)
!84 = distinct !DILexicalBlock(scope: !79, file: !2, line: 10, column: 37)
!85 = !DILocation(line: 10, column: 51, scope: !84)
!86 = !DILocation(line: 10, column: 55, scope: !84)
!87 = !DILocation(line: 10, column: 53, scope: !84)
!88 = !DILocation(line: 10, column: 57, scope: !84)
!89 = !DILocation(line: 10, column: 43, scope: !84, atomGroup: 12, atomRank: 2)
!90 = !DILocation(line: 10, column: 41, scope: !84, atomGroup: 12, atomRank: 1)
!91 = !DILocation(line: 10, column: 73, scope: !84)
!92 = !DILocation(line: 10, column: 87, scope: !84)
!93 = !DILocation(line: 10, column: 89, scope: !84)
!94 = !DILocation(line: 10, column: 68, scope: !84, atomGroup: 13, atomRank: 2)
!95 = !DILocation(line: 10, column: 66, scope: !84, atomGroup: 13, atomRank: 1)
!96 = !DILocation(line: 10, column: 97, scope: !84, atomGroup: 15, atomRank: 1)
!97 = !DILocation(line: 10, column: 31, scope: !79)
!98 = !DILocation(line: 10, column: 31, scope: !79, atomGroup: 14, atomRank: 2)
!99 = !DILocation(line: 10, column: 31, scope: !79, atomGroup: 14, atomRank: 1)
!100 = distinct !{!100, !101, !102, !67}
!101 = !DILocation(line: 10, column: 3, scope: !43)
!102 = !DILocation(line: 10, column: 97, scope: !43)
!103 = !DILocation(line: 11, column: 21, scope: !32)
!104 = !DILocation(line: 11, column: 24, scope: !32)
!105 = !DILocation(line: 11, column: 3, scope: !32)
!106 = !DILocation(line: 13, column: 1, scope: !32)
!107 = !DILocation(line: 12, column: 3, scope: !32, atomGroup: 17, atomRank: 1)
!108 = !DISubprogram(name: "printf", scope: !109, file: !109, line: 370, type: !110, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!109 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!110 = !DISubroutineType(types: !111)
!111 = !{!35, !112, null}
!112 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !113)
!113 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !114, size: 64)
!114 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!115 = distinct !DISubprogram(name: "rotl", scope: !2, file: !2, line: 2, type: !116, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !118, keyInstructions: true)
!116 = !DISubroutineType(types: !117)
!117 = !{!19, !19, !35}
!118 = !{!119, !120}
!119 = !DILocalVariable(name: "x", arg: 1, scope: !115, file: !2, line: 2, type: !19)
!120 = !DILocalVariable(name: "k", arg: 2, scope: !115, file: !2, line: 2, type: !35)
!121 = !DILocation(line: 2, column: 31, scope: !115)
!122 = !DILocation(line: 2, column: 38, scope: !115)
!123 = !DILocation(line: 2, column: 51, scope: !115)
!124 = !DILocation(line: 2, column: 56, scope: !115)
!125 = !DILocation(line: 2, column: 53, scope: !115)
!126 = !DILocation(line: 2, column: 62, scope: !115)
!127 = !DILocation(line: 2, column: 74, scope: !115)
!128 = !DILocation(line: 2, column: 72, scope: !115)
!129 = !DILocation(line: 2, column: 77, scope: !115)
!130 = !DILocation(line: 2, column: 64, scope: !115)
!131 = !DILocation(line: 2, column: 59, scope: !115, atomGroup: 1, atomRank: 2)
!132 = !DILocation(line: 2, column: 43, scope: !115, atomGroup: 1, atomRank: 1)
!133 = distinct !DISubprogram(name: "imin", scope: !2, file: !2, line: 3, type: !134, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !136, keyInstructions: true)
!134 = !DISubroutineType(types: !135)
!135 = !{!35, !35, !35}
!136 = !{!137, !138}
!137 = !DILocalVariable(name: "a", arg: 1, scope: !133, file: !2, line: 3, type: !35)
!138 = !DILocalVariable(name: "b", arg: 2, scope: !133, file: !2, line: 3, type: !35)
!139 = !DILocation(line: 3, column: 21, scope: !133)
!140 = !DILocation(line: 3, column: 28, scope: !133)
!141 = !DILocation(line: 3, column: 40, scope: !133)
!142 = !DILocation(line: 3, column: 44, scope: !133)
!143 = !DILocation(line: 3, column: 42, scope: !133, atomGroup: 2, atomRank: 2)
!144 = !DILocation(line: 3, column: 40, scope: !133, atomGroup: 2, atomRank: 1)
!145 = !DILocation(line: 3, column: 48, scope: !133)
!146 = !DILocation(line: 3, column: 52, scope: !133)
!147 = !DILocation(line: 3, column: 40, scope: !133, atomGroup: 1, atomRank: 2)
!148 = !DILocation(line: 3, column: 33, scope: !133, atomGroup: 1, atomRank: 1)
!149 = distinct !DISubprogram(name: "umax", scope: !2, file: !2, line: 4, type: !150, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !152, keyInstructions: true)
!150 = !DISubroutineType(types: !151)
!151 = !{!19, !19, !19}
!152 = !{!153, !154}
!153 = !DILocalVariable(name: "a", arg: 1, scope: !149, file: !2, line: 4, type: !19)
!154 = !DILocalVariable(name: "b", arg: 2, scope: !149, file: !2, line: 4, type: !19)
!155 = !DILocation(line: 4, column: 31, scope: !149)
!156 = !DILocation(line: 4, column: 43, scope: !149)
!157 = !DILocation(line: 4, column: 55, scope: !149)
!158 = !DILocation(line: 4, column: 59, scope: !149)
!159 = !DILocation(line: 4, column: 57, scope: !149, atomGroup: 2, atomRank: 2)
!160 = !DILocation(line: 4, column: 55, scope: !149, atomGroup: 2, atomRank: 1)
!161 = !DILocation(line: 4, column: 63, scope: !149)
!162 = !DILocation(line: 4, column: 67, scope: !149)
!163 = !DILocation(line: 4, column: 55, scope: !149, atomGroup: 1, atomRank: 2)
!164 = !DILocation(line: 4, column: 48, scope: !149, atomGroup: 1, atomRank: 1)
