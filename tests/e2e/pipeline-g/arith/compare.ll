; @source: tests/e2e/src/arith/compare.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/compare.c'
source_filename = "tests/e2e/src/arith/compare.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.vals = private unnamed_addr constant [6 x i32] [i32 -3, i32 -1, i32 0, i32 1, i32 2, i32 2147483647], align 16
@.str = private unnamed_addr constant [23 x i8] c"%d%d%d%d%d%d %d%d%d%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !22 {
  %1 = alloca i32, align 4
  %2 = alloca [6 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !42
    #dbg_declare(ptr %2, !27, !DIExpression(), !43)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.vals, i64 24, i1 false), !dbg !44
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !45
    #dbg_declare(ptr %3, !31, !DIExpression(), !46)
  store i32 0, ptr %3, align 4, !dbg !47, !tbaa !48
  br label %10, !dbg !45

10:                                               ; preds = %75, %0
  %11 = load i32, ptr %3, align 4, !dbg !49, !tbaa !48
  %12 = icmp slt i32 %11, 6, !dbg !50
  br i1 %12, label %14, label %13, !dbg !51

13:                                               ; preds = %10
  store i32 2, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !52
  br label %78

14:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !53
    #dbg_declare(ptr %5, !33, !DIExpression(), !54)
  store i32 0, ptr %5, align 4, !dbg !55, !tbaa !48
  br label %15, !dbg !53

15:                                               ; preds = %71, %14
  %16 = load i32, ptr %5, align 4, !dbg !56, !tbaa !48
  %17 = icmp slt i32 %16, 6, !dbg !57
  br i1 %17, label %19, label %18, !dbg !58

18:                                               ; preds = %15
  store i32 5, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !59
  br label %74

19:                                               ; preds = %15
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !60
    #dbg_declare(ptr %6, !36, !DIExpression(), !61)
  %20 = load i32, ptr %3, align 4, !dbg !62, !tbaa !48
  %21 = sext i32 %20 to i64, !dbg !63
  %22 = getelementptr inbounds [6 x i32], ptr %2, i64 0, i64 %21, !dbg !63
  %23 = load i32, ptr %22, align 4, !dbg !64, !tbaa !48
  store i32 %23, ptr %6, align 4, !dbg !65, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !60
    #dbg_declare(ptr %7, !39, !DIExpression(), !66)
  %24 = load i32, ptr %5, align 4, !dbg !67, !tbaa !48
  %25 = sext i32 %24 to i64, !dbg !68
  %26 = getelementptr inbounds [6 x i32], ptr %2, i64 0, i64 %25, !dbg !68
  %27 = load i32, ptr %26, align 4, !dbg !69, !tbaa !48
  store i32 %27, ptr %7, align 4, !dbg !70, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !71
    #dbg_declare(ptr %8, !40, !DIExpression(), !72)
  %28 = load i32, ptr %6, align 4, !dbg !73, !tbaa !48
  store i32 %28, ptr %8, align 4, !dbg !74, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !71
    #dbg_declare(ptr %9, !41, !DIExpression(), !75)
  %29 = load i32, ptr %7, align 4, !dbg !76, !tbaa !48
  store i32 %29, ptr %9, align 4, !dbg !77, !tbaa !48
  %30 = load i32, ptr %6, align 4, !dbg !78, !tbaa !48
  %31 = load i32, ptr %7, align 4, !dbg !79, !tbaa !48
  %32 = icmp slt i32 %30, %31, !dbg !80
  %33 = zext i1 %32 to i32, !dbg !80
  %34 = load i32, ptr %6, align 4, !dbg !81, !tbaa !48
  %35 = load i32, ptr %7, align 4, !dbg !82, !tbaa !48
  %36 = icmp sle i32 %34, %35, !dbg !83
  %37 = zext i1 %36 to i32, !dbg !83
  %38 = load i32, ptr %6, align 4, !dbg !84, !tbaa !48
  %39 = load i32, ptr %7, align 4, !dbg !85, !tbaa !48
  %40 = icmp sgt i32 %38, %39, !dbg !86
  %41 = zext i1 %40 to i32, !dbg !86
  %42 = load i32, ptr %6, align 4, !dbg !87, !tbaa !48
  %43 = load i32, ptr %7, align 4, !dbg !88, !tbaa !48
  %44 = icmp sge i32 %42, %43, !dbg !89
  %45 = zext i1 %44 to i32, !dbg !89
  %46 = load i32, ptr %6, align 4, !dbg !90, !tbaa !48
  %47 = load i32, ptr %7, align 4, !dbg !91, !tbaa !48
  %48 = icmp eq i32 %46, %47, !dbg !92
  %49 = zext i1 %48 to i32, !dbg !92
  %50 = load i32, ptr %6, align 4, !dbg !93, !tbaa !48
  %51 = load i32, ptr %7, align 4, !dbg !94, !tbaa !48
  %52 = icmp ne i32 %50, %51, !dbg !95
  %53 = zext i1 %52 to i32, !dbg !95
  %54 = load i32, ptr %8, align 4, !dbg !96, !tbaa !48
  %55 = load i32, ptr %9, align 4, !dbg !97, !tbaa !48
  %56 = icmp ult i32 %54, %55, !dbg !98
  %57 = zext i1 %56 to i32, !dbg !98
  %58 = load i32, ptr %8, align 4, !dbg !99, !tbaa !48
  %59 = load i32, ptr %9, align 4, !dbg !100, !tbaa !48
  %60 = icmp ule i32 %58, %59, !dbg !101
  %61 = zext i1 %60 to i32, !dbg !101
  %62 = load i32, ptr %8, align 4, !dbg !102, !tbaa !48
  %63 = load i32, ptr %9, align 4, !dbg !103, !tbaa !48
  %64 = icmp ugt i32 %62, %63, !dbg !104
  %65 = zext i1 %64 to i32, !dbg !104
  %66 = load i32, ptr %8, align 4, !dbg !105, !tbaa !48
  %67 = load i32, ptr %9, align 4, !dbg !106, !tbaa !48
  %68 = icmp uge i32 %66, %67, !dbg !107
  %69 = zext i1 %68 to i32, !dbg !107
  %70 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %33, i32 noundef %37, i32 noundef %41, i32 noundef %45, i32 noundef %49, i32 noundef %53, i32 noundef %57, i32 noundef %61, i32 noundef %65, i32 noundef %69), !dbg !108
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !109
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !109
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !109
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !109
  br label %71, !dbg !110

71:                                               ; preds = %19
  %72 = load i32, ptr %5, align 4, !dbg !111, !tbaa !48
  %73 = add nsw i32 %72, 1, !dbg !112
  store i32 %73, ptr %5, align 4, !dbg !113, !tbaa !48
  br label %15, !dbg !59, !llvm.loop !114

74:                                               ; preds = %18
  br label %75, !dbg !118

75:                                               ; preds = %74
  %76 = load i32, ptr %3, align 4, !dbg !119, !tbaa !48
  %77 = add nsw i32 %76, 1, !dbg !120
  store i32 %77, ptr %3, align 4, !dbg !121, !tbaa !48
  br label %10, !dbg !52, !llvm.loop !122

78:                                               ; preds = %13
  store i32 0, ptr %1, align 4, !dbg !125
  store i32 1, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !126
  %79 = load i32, ptr %1, align 4, !dbg !127
  ret i32 %79, !dbg !128
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !129 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15}
!llvm.ident = !{!16}
!llvm.errno.tbaa = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/compare.c", directory: ".", checksumkind: CSK_MD5, checksum: "12a500d9cbae4edb53a0583cdf500bef")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 23)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!17 = !{!18, !19, i64 0}
!18 = !{!"__libc_errno", !19, i64 0}
!19 = !{!"int", !20, i64 0}
!20 = !{!"omnipotent char", !21, i64 0}
!21 = !{!"Simple C/C++ TBAA"}
!22 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !23, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!23 = !DISubroutineType(types: !24)
!24 = !{!25}
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !{!27, !31, !33, !36, !39, !40, !41}
!27 = !DILocalVariable(name: "vals", scope: !22, file: !2, line: 3, type: !28)
!28 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 192, elements: !29)
!29 = !{!30}
!30 = !DISubrange(count: 6)
!31 = !DILocalVariable(name: "i", scope: !32, file: !2, line: 4, type: !25)
!32 = distinct !DILexicalBlock(scope: !22, file: !2, line: 4, column: 3)
!33 = !DILocalVariable(name: "j", scope: !34, file: !2, line: 5, type: !25)
!34 = distinct !DILexicalBlock(scope: !35, file: !2, line: 5, column: 5)
!35 = distinct !DILexicalBlock(scope: !32, file: !2, line: 4, column: 3)
!36 = !DILocalVariable(name: "a", scope: !37, file: !2, line: 6, type: !25)
!37 = distinct !DILexicalBlock(scope: !38, file: !2, line: 5, column: 33)
!38 = distinct !DILexicalBlock(scope: !34, file: !2, line: 5, column: 5)
!39 = !DILocalVariable(name: "b", scope: !37, file: !2, line: 6, type: !25)
!40 = !DILocalVariable(name: "ua", scope: !37, file: !2, line: 7, type: !9)
!41 = !DILocalVariable(name: "ub", scope: !37, file: !2, line: 7, type: !9)
!42 = !DILocation(line: 3, column: 3, scope: !22)
!43 = !DILocation(line: 3, column: 7, scope: !22)
!44 = !DILocation(line: 3, column: 7, scope: !22, atomGroup: 1, atomRank: 1)
!45 = !DILocation(line: 4, column: 8, scope: !32)
!46 = !DILocation(line: 4, column: 12, scope: !32)
!47 = !DILocation(line: 4, column: 12, scope: !32, atomGroup: 2, atomRank: 1)
!48 = !{!19, !19, i64 0}
!49 = !DILocation(line: 4, column: 19, scope: !35)
!50 = !DILocation(line: 4, column: 21, scope: !35, atomGroup: 3, atomRank: 1)
!51 = !DILocation(line: 4, column: 3, scope: !32, atomGroup: 4, atomRank: 1)
!52 = !DILocation(line: 4, column: 3, scope: !35)
!53 = !DILocation(line: 5, column: 10, scope: !34)
!54 = !DILocation(line: 5, column: 14, scope: !34)
!55 = !DILocation(line: 5, column: 14, scope: !34, atomGroup: 5, atomRank: 1)
!56 = !DILocation(line: 5, column: 21, scope: !38)
!57 = !DILocation(line: 5, column: 23, scope: !38, atomGroup: 6, atomRank: 1)
!58 = !DILocation(line: 5, column: 5, scope: !34, atomGroup: 7, atomRank: 1)
!59 = !DILocation(line: 5, column: 5, scope: !38)
!60 = !DILocation(line: 6, column: 7, scope: !37)
!61 = !DILocation(line: 6, column: 11, scope: !37)
!62 = !DILocation(line: 6, column: 20, scope: !37)
!63 = !DILocation(line: 6, column: 15, scope: !37)
!64 = !DILocation(line: 6, column: 15, scope: !37, atomGroup: 8, atomRank: 2)
!65 = !DILocation(line: 6, column: 11, scope: !37, atomGroup: 8, atomRank: 1)
!66 = !DILocation(line: 6, column: 24, scope: !37)
!67 = !DILocation(line: 6, column: 33, scope: !37)
!68 = !DILocation(line: 6, column: 28, scope: !37)
!69 = !DILocation(line: 6, column: 28, scope: !37, atomGroup: 9, atomRank: 2)
!70 = !DILocation(line: 6, column: 24, scope: !37, atomGroup: 9, atomRank: 1)
!71 = !DILocation(line: 7, column: 7, scope: !37)
!72 = !DILocation(line: 7, column: 16, scope: !37)
!73 = !DILocation(line: 7, column: 31, scope: !37, atomGroup: 10, atomRank: 2)
!74 = !DILocation(line: 7, column: 16, scope: !37, atomGroup: 10, atomRank: 1)
!75 = !DILocation(line: 7, column: 34, scope: !37)
!76 = !DILocation(line: 7, column: 49, scope: !37, atomGroup: 11, atomRank: 2)
!77 = !DILocation(line: 7, column: 34, scope: !37, atomGroup: 11, atomRank: 1)
!78 = !DILocation(line: 8, column: 41, scope: !37)
!79 = !DILocation(line: 8, column: 45, scope: !37)
!80 = !DILocation(line: 8, column: 43, scope: !37)
!81 = !DILocation(line: 8, column: 48, scope: !37)
!82 = !DILocation(line: 8, column: 53, scope: !37)
!83 = !DILocation(line: 8, column: 50, scope: !37)
!84 = !DILocation(line: 8, column: 56, scope: !37)
!85 = !DILocation(line: 8, column: 60, scope: !37)
!86 = !DILocation(line: 8, column: 58, scope: !37)
!87 = !DILocation(line: 8, column: 63, scope: !37)
!88 = !DILocation(line: 8, column: 68, scope: !37)
!89 = !DILocation(line: 8, column: 65, scope: !37)
!90 = !DILocation(line: 8, column: 71, scope: !37)
!91 = !DILocation(line: 8, column: 76, scope: !37)
!92 = !DILocation(line: 8, column: 73, scope: !37)
!93 = !DILocation(line: 8, column: 79, scope: !37)
!94 = !DILocation(line: 8, column: 84, scope: !37)
!95 = !DILocation(line: 8, column: 81, scope: !37)
!96 = !DILocation(line: 9, column: 14, scope: !37)
!97 = !DILocation(line: 9, column: 19, scope: !37)
!98 = !DILocation(line: 9, column: 17, scope: !37)
!99 = !DILocation(line: 9, column: 23, scope: !37)
!100 = !DILocation(line: 9, column: 29, scope: !37)
!101 = !DILocation(line: 9, column: 26, scope: !37)
!102 = !DILocation(line: 9, column: 33, scope: !37)
!103 = !DILocation(line: 9, column: 38, scope: !37)
!104 = !DILocation(line: 9, column: 36, scope: !37)
!105 = !DILocation(line: 9, column: 42, scope: !37)
!106 = !DILocation(line: 9, column: 48, scope: !37)
!107 = !DILocation(line: 9, column: 45, scope: !37)
!108 = !DILocation(line: 8, column: 7, scope: !37)
!109 = !DILocation(line: 10, column: 5, scope: !38)
!110 = !DILocation(line: 10, column: 5, scope: !37, atomGroup: 13, atomRank: 1)
!111 = !DILocation(line: 5, column: 29, scope: !38)
!112 = !DILocation(line: 5, column: 29, scope: !38, atomGroup: 12, atomRank: 2)
!113 = !DILocation(line: 5, column: 29, scope: !38, atomGroup: 12, atomRank: 1)
!114 = distinct !{!114, !115, !116, !117}
!115 = !DILocation(line: 5, column: 5, scope: !34)
!116 = !DILocation(line: 10, column: 5, scope: !34)
!117 = !{!"llvm.loop.mustprogress"}
!118 = !DILocation(line: 10, column: 5, scope: !34, atomGroup: 15, atomRank: 1)
!119 = !DILocation(line: 4, column: 27, scope: !35)
!120 = !DILocation(line: 4, column: 27, scope: !35, atomGroup: 14, atomRank: 2)
!121 = !DILocation(line: 4, column: 27, scope: !35, atomGroup: 14, atomRank: 1)
!122 = distinct !{!122, !123, !124, !117}
!123 = !DILocation(line: 4, column: 3, scope: !32)
!124 = !DILocation(line: 10, column: 5, scope: !32)
!125 = !DILocation(line: 11, column: 3, scope: !22, atomGroup: 16, atomRank: 1)
!126 = !DILocation(line: 12, column: 1, scope: !22)
!127 = !DILocation(line: 12, column: 1, scope: !22, atomGroup: 17, atomRank: 2)
!128 = !DILocation(line: 12, column: 1, scope: !22, atomGroup: 17, atomRank: 1)
!129 = !DISubprogram(name: "printf", scope: !130, file: !130, line: 370, type: !131, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!130 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!131 = !DISubroutineType(types: !132)
!132 = !{!25, !133, null}
!133 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !134)
!134 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !135, size: 64)
!135 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
