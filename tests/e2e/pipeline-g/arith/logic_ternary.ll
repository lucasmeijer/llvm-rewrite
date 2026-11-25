; @source: tests/e2e/src/arith/logic_ternary.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/logic_ternary.c'
source_filename = "tests/e2e/src/arith/logic_ternary.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !33
    #dbg_declare(ptr %2, !25, !DIExpression(), !34)
  store i32 0, ptr %2, align 4, !dbg !35, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !37
    #dbg_declare(ptr %3, !26, !DIExpression(), !38)
  store i32 -5, ptr %3, align 4, !dbg !39, !tbaa !36
  br label %7, !dbg !37

7:                                                ; preds = %51, %0
  %8 = load i32, ptr %3, align 4, !dbg !40, !tbaa !36
  %9 = icmp sle i32 %8, 5, !dbg !41
  br i1 %9, label %11, label %10, !dbg !42

10:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !43
  br label %54

11:                                               ; preds = %7
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !44
    #dbg_declare(ptr %4, !28, !DIExpression(), !45)
  %12 = load i32, ptr %3, align 4, !dbg !46, !tbaa !36
  %13 = icmp sgt i32 %12, 0, !dbg !47
  br i1 %13, label %14, label %18, !dbg !48

14:                                               ; preds = %11
  %15 = load i32, ptr %3, align 4, !dbg !49, !tbaa !36
  %16 = srem i32 %15, 2, !dbg !50
  %17 = icmp eq i32 %16, 0, !dbg !51
  br label %18

18:                                               ; preds = %14, %11
  %19 = phi i1 [ false, %11 ], [ %17, %14 ], !dbg !52
  %20 = zext i1 %19 to i32, !dbg !53
  store i32 %20, ptr %4, align 4, !dbg !54, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !55
    #dbg_declare(ptr %5, !31, !DIExpression(), !56)
  %21 = load i32, ptr %3, align 4, !dbg !57, !tbaa !36
  %22 = icmp slt i32 %21, -2, !dbg !58
  br i1 %22, label %26, label %23, !dbg !59

23:                                               ; preds = %18
  %24 = load i32, ptr %3, align 4, !dbg !60, !tbaa !36
  %25 = icmp eq i32 %24, 3, !dbg !61
  br label %26, !dbg !62

26:                                               ; preds = %23, %18
  %27 = phi i1 [ true, %18 ], [ %25, %23 ]
  %28 = zext i1 %27 to i32, !dbg !63
  store i32 %28, ptr %5, align 4, !dbg !64, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !65
    #dbg_declare(ptr %6, !32, !DIExpression(), !66)
  %29 = load i32, ptr %3, align 4, !dbg !67, !tbaa !36
  %30 = icmp ne i32 %29, 0, !dbg !68
  %31 = xor i1 %30, true, !dbg !69
  %32 = zext i1 %31 to i32, !dbg !70
  store i32 %32, ptr %6, align 4, !dbg !71, !tbaa !36
  %33 = load i32, ptr %4, align 4, !dbg !72, !tbaa !36
  %34 = mul nsw i32 %33, 100, !dbg !73
  %35 = load i32, ptr %5, align 4, !dbg !74, !tbaa !36
  %36 = mul nsw i32 %35, 10, !dbg !75
  %37 = add nsw i32 %34, %36, !dbg !76
  %38 = load i32, ptr %6, align 4, !dbg !77, !tbaa !36
  %39 = add nsw i32 %37, %38, !dbg !78
  %40 = load i32, ptr %3, align 4, !dbg !79, !tbaa !36
  %41 = call i32 @pick(i32 noundef %40, i32 noundef 2), !dbg !80
  %42 = add nsw i32 %39, %41, !dbg !81
  %43 = load i32, ptr %2, align 4, !dbg !82, !tbaa !36
  %44 = add nsw i32 %43, %42, !dbg !83
  store i32 %44, ptr %2, align 4, !dbg !84, !tbaa !36
  %45 = load i32, ptr %4, align 4, !dbg !85, !tbaa !36
  %46 = load i32, ptr %5, align 4, !dbg !86, !tbaa !36
  %47 = load i32, ptr %6, align 4, !dbg !87, !tbaa !36
  %48 = load i32, ptr %3, align 4, !dbg !88, !tbaa !36
  %49 = call i32 @pick(i32 noundef %48, i32 noundef 2), !dbg !89
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %45, i32 noundef %46, i32 noundef %47, i32 noundef %49), !dbg !90
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !91
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !91
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !91
  br label %51, !dbg !92

51:                                               ; preds = %26
  %52 = load i32, ptr %3, align 4, !dbg !93, !tbaa !36
  %53 = add nsw i32 %52, 1, !dbg !94
  store i32 %53, ptr %3, align 4, !dbg !95, !tbaa !36
  br label %7, !dbg !43, !llvm.loop !96

54:                                               ; preds = %10
  %55 = load i32, ptr %2, align 4, !dbg !100, !tbaa !36
  %56 = and i32 %55, 127, !dbg !101
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !102
  ret i32 %56, !dbg !103
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @pick(i32 noundef %0, i32 noundef %1) #0 !dbg !104 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !36
    #dbg_declare(ptr %3, !108, !DIExpression(), !110)
  store i32 %1, ptr %4, align 4, !tbaa !36
    #dbg_declare(ptr %4, !109, !DIExpression(), !111)
  %5 = load i32, ptr %3, align 4, !dbg !112, !tbaa !36
  %6 = load i32, ptr %4, align 4, !dbg !113, !tbaa !36
  %7 = icmp sgt i32 %5, %6, !dbg !114
  br i1 %7, label %8, label %12, !dbg !115

8:                                                ; preds = %2
  %9 = load i32, ptr %3, align 4, !dbg !116, !tbaa !36
  %10 = load i32, ptr %4, align 4, !dbg !117, !tbaa !36
  %11 = sub nsw i32 %9, %10, !dbg !118
  br label %16, !dbg !112

12:                                               ; preds = %2
  %13 = load i32, ptr %4, align 4, !dbg !119, !tbaa !36
  %14 = load i32, ptr %3, align 4, !dbg !120, !tbaa !36
  %15 = sub nsw i32 %13, %14, !dbg !121
  br label %16, !dbg !112

16:                                               ; preds = %12, %8
  %17 = phi i32 [ %11, %8 ], [ %15, %12 ], !dbg !122
  ret i32 %17, !dbg !123
}

declare !dbg !124 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/logic_ternary.c", directory: ".", checksumkind: CSK_MD5, checksum: "e7c96fc3e078868d551ac30f1c985ac2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26, !28, !31, !32}
!25 = !DILocalVariable(name: "t", scope: !20, file: !2, line: 4, type: !23)
!26 = !DILocalVariable(name: "i", scope: !27, file: !2, line: 5, type: !23)
!27 = distinct !DILexicalBlock(scope: !20, file: !2, line: 5, column: 3)
!28 = !DILocalVariable(name: "x", scope: !29, file: !2, line: 6, type: !23)
!29 = distinct !DILexicalBlock(scope: !30, file: !2, line: 5, column: 33)
!30 = distinct !DILexicalBlock(scope: !27, file: !2, line: 5, column: 3)
!31 = !DILocalVariable(name: "y", scope: !29, file: !2, line: 7, type: !23)
!32 = !DILocalVariable(name: "z", scope: !29, file: !2, line: 8, type: !23)
!33 = !DILocation(line: 4, column: 3, scope: !20)
!34 = !DILocation(line: 4, column: 7, scope: !20)
!35 = !DILocation(line: 4, column: 7, scope: !20, atomGroup: 1, atomRank: 1)
!36 = !{!17, !17, i64 0}
!37 = !DILocation(line: 5, column: 8, scope: !27)
!38 = !DILocation(line: 5, column: 12, scope: !27)
!39 = !DILocation(line: 5, column: 12, scope: !27, atomGroup: 2, atomRank: 1)
!40 = !DILocation(line: 5, column: 20, scope: !30)
!41 = !DILocation(line: 5, column: 22, scope: !30, atomGroup: 3, atomRank: 1)
!42 = !DILocation(line: 5, column: 3, scope: !27, atomGroup: 4, atomRank: 1)
!43 = !DILocation(line: 5, column: 3, scope: !30)
!44 = !DILocation(line: 6, column: 5, scope: !29)
!45 = !DILocation(line: 6, column: 9, scope: !29)
!46 = !DILocation(line: 6, column: 14, scope: !29)
!47 = !DILocation(line: 6, column: 16, scope: !29, atomGroup: 6, atomRank: 2)
!48 = !DILocation(line: 6, column: 21, scope: !29, atomGroup: 6, atomRank: 1)
!49 = !DILocation(line: 6, column: 25, scope: !29)
!50 = !DILocation(line: 6, column: 27, scope: !29)
!51 = !DILocation(line: 6, column: 31, scope: !29)
!52 = !DILocation(line: 0, scope: !29)
!53 = !DILocation(line: 6, column: 21, scope: !29, atomGroup: 5, atomRank: 2)
!54 = !DILocation(line: 6, column: 9, scope: !29, atomGroup: 5, atomRank: 1)
!55 = !DILocation(line: 7, column: 5, scope: !29)
!56 = !DILocation(line: 7, column: 9, scope: !29)
!57 = !DILocation(line: 7, column: 14, scope: !29)
!58 = !DILocation(line: 7, column: 16, scope: !29, atomGroup: 8, atomRank: 2)
!59 = !DILocation(line: 7, column: 22, scope: !29, atomGroup: 8, atomRank: 1)
!60 = !DILocation(line: 7, column: 26, scope: !29)
!61 = !DILocation(line: 7, column: 28, scope: !29)
!62 = !DILocation(line: 7, column: 22, scope: !29)
!63 = !DILocation(line: 7, column: 22, scope: !29, atomGroup: 7, atomRank: 2)
!64 = !DILocation(line: 7, column: 9, scope: !29, atomGroup: 7, atomRank: 1)
!65 = !DILocation(line: 8, column: 5, scope: !29)
!66 = !DILocation(line: 8, column: 9, scope: !29)
!67 = !DILocation(line: 8, column: 14, scope: !29)
!68 = !DILocation(line: 8, column: 13, scope: !29)
!69 = !DILocation(line: 8, column: 13, scope: !29, atomGroup: 9, atomRank: 3)
!70 = !DILocation(line: 8, column: 13, scope: !29, atomGroup: 9, atomRank: 2)
!71 = !DILocation(line: 8, column: 9, scope: !29, atomGroup: 9, atomRank: 1)
!72 = !DILocation(line: 9, column: 10, scope: !29)
!73 = !DILocation(line: 9, column: 12, scope: !29)
!74 = !DILocation(line: 9, column: 20, scope: !29)
!75 = !DILocation(line: 9, column: 22, scope: !29)
!76 = !DILocation(line: 9, column: 18, scope: !29)
!77 = !DILocation(line: 9, column: 29, scope: !29)
!78 = !DILocation(line: 9, column: 27, scope: !29)
!79 = !DILocation(line: 9, column: 38, scope: !29)
!80 = !DILocation(line: 9, column: 33, scope: !29)
!81 = !DILocation(line: 9, column: 31, scope: !29)
!82 = !DILocation(line: 9, column: 7, scope: !29)
!83 = !DILocation(line: 9, column: 7, scope: !29, atomGroup: 10, atomRank: 2)
!84 = !DILocation(line: 9, column: 7, scope: !29, atomGroup: 10, atomRank: 1)
!85 = !DILocation(line: 10, column: 29, scope: !29)
!86 = !DILocation(line: 10, column: 32, scope: !29)
!87 = !DILocation(line: 10, column: 35, scope: !29)
!88 = !DILocation(line: 10, column: 43, scope: !29)
!89 = !DILocation(line: 10, column: 38, scope: !29)
!90 = !DILocation(line: 10, column: 5, scope: !29)
!91 = !DILocation(line: 11, column: 3, scope: !30)
!92 = !DILocation(line: 11, column: 3, scope: !29, atomGroup: 12, atomRank: 1)
!93 = !DILocation(line: 5, column: 29, scope: !30)
!94 = !DILocation(line: 5, column: 29, scope: !30, atomGroup: 11, atomRank: 2)
!95 = !DILocation(line: 5, column: 29, scope: !30, atomGroup: 11, atomRank: 1)
!96 = distinct !{!96, !97, !98, !99}
!97 = !DILocation(line: 5, column: 3, scope: !27)
!98 = !DILocation(line: 11, column: 3, scope: !27)
!99 = !{!"llvm.loop.mustprogress"}
!100 = !DILocation(line: 12, column: 10, scope: !20)
!101 = !DILocation(line: 12, column: 12, scope: !20, atomGroup: 14, atomRank: 2)
!102 = !DILocation(line: 13, column: 1, scope: !20)
!103 = !DILocation(line: 12, column: 3, scope: !20, atomGroup: 14, atomRank: 1)
!104 = distinct !DISubprogram(name: "pick", scope: !2, file: !2, line: 2, type: !105, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !107, keyInstructions: true)
!105 = !DISubroutineType(types: !106)
!106 = !{!23, !23, !23}
!107 = !{!108, !109}
!108 = !DILocalVariable(name: "a", arg: 1, scope: !104, file: !2, line: 2, type: !23)
!109 = !DILocalVariable(name: "b", arg: 2, scope: !104, file: !2, line: 2, type: !23)
!110 = !DILocation(line: 2, column: 21, scope: !104)
!111 = !DILocation(line: 2, column: 28, scope: !104)
!112 = !DILocation(line: 2, column: 40, scope: !104)
!113 = !DILocation(line: 2, column: 44, scope: !104)
!114 = !DILocation(line: 2, column: 42, scope: !104, atomGroup: 2, atomRank: 2)
!115 = !DILocation(line: 2, column: 40, scope: !104, atomGroup: 2, atomRank: 1)
!116 = !DILocation(line: 2, column: 48, scope: !104)
!117 = !DILocation(line: 2, column: 52, scope: !104)
!118 = !DILocation(line: 2, column: 50, scope: !104)
!119 = !DILocation(line: 2, column: 56, scope: !104)
!120 = !DILocation(line: 2, column: 60, scope: !104)
!121 = !DILocation(line: 2, column: 58, scope: !104)
!122 = !DILocation(line: 2, column: 40, scope: !104, atomGroup: 1, atomRank: 2)
!123 = !DILocation(line: 2, column: 33, scope: !104, atomGroup: 1, atomRank: 1)
!124 = !DISubprogram(name: "printf", scope: !125, file: !125, line: 370, type: !126, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!125 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!126 = !DISubroutineType(types: !127)
!127 = !{!23, !128, null}
!128 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !129)
!129 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !130, size: 64)
!130 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
