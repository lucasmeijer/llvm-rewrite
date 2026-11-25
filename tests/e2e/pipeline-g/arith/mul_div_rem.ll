; @source: tests/e2e/src/arith/mul_div_rem.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/mul_div_rem.c'
source_filename = "tests/e2e/src/arith/mul_div_rem.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.xs = private unnamed_addr constant [6 x i32] [i32 17, i32 -17, i32 1000003, i32 -5, i32 0, i32 2147483647], align 16
@__const.main.ds = private unnamed_addr constant [6 x i32] [i32 3, i32 -3, i32 7, i32 1, i32 -1, i32 100], align 16
@.str = private unnamed_addr constant [19 x i8] c"%d %d: %lld %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [10 x i8] c"%u %u %u\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !27 {
  %1 = alloca i32, align 4
  %2 = alloca [6 x i32], align 16
  %3 = alloca [6 x i32], align 16
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !48
    #dbg_declare(ptr %2, !32, !DIExpression(), !49)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.xs, i64 24, i1 false), !dbg !50
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !51
    #dbg_declare(ptr %3, !36, !DIExpression(), !52)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %3, ptr align 16 @__const.main.ds, i64 24, i1 false), !dbg !53
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !54
    #dbg_declare(ptr %4, !37, !DIExpression(), !55)
  store i32 0, ptr %4, align 4, !dbg !56, !tbaa !57
  br label %10, !dbg !54

10:                                               ; preds = %57, %0
  %11 = load i32, ptr %4, align 4, !dbg !58, !tbaa !57
  %12 = icmp slt i32 %11, 6, !dbg !59
  br i1 %12, label %14, label %13, !dbg !60

13:                                               ; preds = %10
  store i32 2, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !61
  br label %60

14:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !62
    #dbg_declare(ptr %6, !39, !DIExpression(), !63)
  store i32 0, ptr %6, align 4, !dbg !64, !tbaa !57
  br label %15, !dbg !62

15:                                               ; preds = %53, %14
  %16 = load i32, ptr %6, align 4, !dbg !65, !tbaa !57
  %17 = icmp slt i32 %16, 6, !dbg !66
  br i1 %17, label %19, label %18, !dbg !67

18:                                               ; preds = %15
  store i32 5, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !68
  br label %56

19:                                               ; preds = %15
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !69
    #dbg_declare(ptr %7, !42, !DIExpression(), !70)
  %20 = load i32, ptr %4, align 4, !dbg !71, !tbaa !57
  %21 = sext i32 %20 to i64, !dbg !72
  %22 = getelementptr inbounds [6 x i32], ptr %2, i64 0, i64 %21, !dbg !72
  %23 = load i32, ptr %22, align 4, !dbg !73, !tbaa !57
  store i32 %23, ptr %7, align 4, !dbg !74, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !69
    #dbg_declare(ptr %8, !45, !DIExpression(), !75)
  %24 = load i32, ptr %6, align 4, !dbg !76, !tbaa !57
  %25 = sext i32 %24 to i64, !dbg !77
  %26 = getelementptr inbounds [6 x i32], ptr %3, i64 0, i64 %25, !dbg !77
  %27 = load i32, ptr %26, align 4, !dbg !78, !tbaa !57
  store i32 %27, ptr %8, align 4, !dbg !79, !tbaa !57
  %28 = load i32, ptr %7, align 4, !dbg !80, !tbaa !57
  %29 = icmp eq i32 %28, -2147483648, !dbg !82
  br i1 %29, label %30, label %34, !dbg !83

30:                                               ; preds = %19
  %31 = load i32, ptr %8, align 4, !dbg !84, !tbaa !57
  %32 = icmp eq i32 %31, -1, !dbg !85
  br i1 %32, label %33, label %34, !dbg !86

33:                                               ; preds = %30
  store i32 7, ptr %5, align 4
  br label %50, !dbg !87

34:                                               ; preds = %30, %19
  %35 = load i32, ptr %7, align 4, !dbg !88, !tbaa !57
  %36 = load i32, ptr %8, align 4, !dbg !89, !tbaa !57
  %37 = load i32, ptr %7, align 4, !dbg !90, !tbaa !57
  %38 = sext i32 %37 to i64, !dbg !91
  %39 = load i32, ptr %8, align 4, !dbg !92, !tbaa !57
  %40 = sext i32 %39 to i64, !dbg !92
  %41 = mul nsw i64 %38, %40, !dbg !93
  %42 = sdiv i64 %41, 3, !dbg !94
  %43 = load i32, ptr %7, align 4, !dbg !95, !tbaa !57
  %44 = load i32, ptr %8, align 4, !dbg !96, !tbaa !57
  %45 = sdiv i32 %43, %44, !dbg !97
  %46 = load i32, ptr %7, align 4, !dbg !98, !tbaa !57
  %47 = load i32, ptr %8, align 4, !dbg !99, !tbaa !57
  %48 = srem i32 %46, %47, !dbg !100
  %49 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %35, i32 noundef %36, i64 noundef %42, i32 noundef %45, i32 noundef %48), !dbg !101
  store i32 0, ptr %5, align 4, !dbg !102
  br label %50, !dbg !102

50:                                               ; preds = %34, %33
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !102
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !102
  %51 = load i32, ptr %5, align 4
  switch i32 %51, label %69 [
    i32 0, label %52
    i32 7, label %53
  ]

52:                                               ; preds = %50
  br label %53, !dbg !103

53:                                               ; preds = %52, %50
  %54 = load i32, ptr %6, align 4, !dbg !104, !tbaa !57
  %55 = add nsw i32 %54, 1, !dbg !105
  store i32 %55, ptr %6, align 4, !dbg !106, !tbaa !57
  br label %15, !dbg !68, !llvm.loop !107

56:                                               ; preds = %18
  br label %57, !dbg !111

57:                                               ; preds = %56
  %58 = load i32, ptr %4, align 4, !dbg !112, !tbaa !57
  %59 = add nsw i32 %58, 1, !dbg !113
  store i32 %59, ptr %4, align 4, !dbg !114, !tbaa !57
  br label %10, !dbg !61, !llvm.loop !115

60:                                               ; preds = %13
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !118
    #dbg_declare(ptr %9, !46, !DIExpression(), !119)
  store i32 -294967296, ptr %9, align 4, !dbg !120, !tbaa !57
  %61 = load i32, ptr %9, align 4, !dbg !121, !tbaa !57
  %62 = udiv i32 %61, 7, !dbg !122
  %63 = load i32, ptr %9, align 4, !dbg !123, !tbaa !57
  %64 = urem i32 %63, 7, !dbg !124
  %65 = load i32, ptr %9, align 4, !dbg !125, !tbaa !57
  %66 = mul i32 %65, 3, !dbg !126
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %62, i32 noundef %64, i32 noundef %66), !dbg !127
  store i32 0, ptr %1, align 4, !dbg !128
  store i32 1, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !129
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !129
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !129
  %68 = load i32, ptr %1, align 4, !dbg !130
  ret i32 %68, !dbg !131

69:                                               ; preds = %50
  unreachable
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !132 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/mul_div_rem.c", directory: ".", checksumkind: CSK_MD5, checksum: "7af286fc96053ed63e0655b9a5e770f1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 10)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !28, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !{!32, !36, !37, !39, !42, !45, !46}
!32 = !DILocalVariable(name: "xs", scope: !27, file: !2, line: 3, type: !33)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 192, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 6)
!36 = !DILocalVariable(name: "ds", scope: !27, file: !2, line: 4, type: !33)
!37 = !DILocalVariable(name: "i", scope: !38, file: !2, line: 5, type: !30)
!38 = distinct !DILexicalBlock(scope: !27, file: !2, line: 5, column: 3)
!39 = !DILocalVariable(name: "j", scope: !40, file: !2, line: 6, type: !30)
!40 = distinct !DILexicalBlock(scope: !41, file: !2, line: 6, column: 5)
!41 = distinct !DILexicalBlock(scope: !38, file: !2, line: 5, column: 3)
!42 = !DILocalVariable(name: "x", scope: !43, file: !2, line: 7, type: !30)
!43 = distinct !DILexicalBlock(scope: !44, file: !2, line: 6, column: 33)
!44 = distinct !DILexicalBlock(scope: !40, file: !2, line: 6, column: 5)
!45 = !DILocalVariable(name: "d", scope: !43, file: !2, line: 7, type: !30)
!46 = !DILocalVariable(name: "u", scope: !27, file: !2, line: 11, type: !47)
!47 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!48 = !DILocation(line: 3, column: 3, scope: !27)
!49 = !DILocation(line: 3, column: 7, scope: !27)
!50 = !DILocation(line: 3, column: 7, scope: !27, atomGroup: 1, atomRank: 1)
!51 = !DILocation(line: 4, column: 3, scope: !27)
!52 = !DILocation(line: 4, column: 7, scope: !27)
!53 = !DILocation(line: 4, column: 7, scope: !27, atomGroup: 2, atomRank: 1)
!54 = !DILocation(line: 5, column: 8, scope: !38)
!55 = !DILocation(line: 5, column: 12, scope: !38)
!56 = !DILocation(line: 5, column: 12, scope: !38, atomGroup: 3, atomRank: 1)
!57 = !{!24, !24, i64 0}
!58 = !DILocation(line: 5, column: 19, scope: !41)
!59 = !DILocation(line: 5, column: 21, scope: !41, atomGroup: 4, atomRank: 1)
!60 = !DILocation(line: 5, column: 3, scope: !38, atomGroup: 5, atomRank: 1)
!61 = !DILocation(line: 5, column: 3, scope: !41)
!62 = !DILocation(line: 6, column: 10, scope: !40)
!63 = !DILocation(line: 6, column: 14, scope: !40)
!64 = !DILocation(line: 6, column: 14, scope: !40, atomGroup: 6, atomRank: 1)
!65 = !DILocation(line: 6, column: 21, scope: !44)
!66 = !DILocation(line: 6, column: 23, scope: !44, atomGroup: 7, atomRank: 1)
!67 = !DILocation(line: 6, column: 5, scope: !40, atomGroup: 8, atomRank: 1)
!68 = !DILocation(line: 6, column: 5, scope: !44)
!69 = !DILocation(line: 7, column: 7, scope: !43)
!70 = !DILocation(line: 7, column: 11, scope: !43)
!71 = !DILocation(line: 7, column: 18, scope: !43)
!72 = !DILocation(line: 7, column: 15, scope: !43)
!73 = !DILocation(line: 7, column: 15, scope: !43, atomGroup: 9, atomRank: 2)
!74 = !DILocation(line: 7, column: 11, scope: !43, atomGroup: 9, atomRank: 1)
!75 = !DILocation(line: 7, column: 22, scope: !43)
!76 = !DILocation(line: 7, column: 29, scope: !43)
!77 = !DILocation(line: 7, column: 26, scope: !43)
!78 = !DILocation(line: 7, column: 26, scope: !43, atomGroup: 10, atomRank: 2)
!79 = !DILocation(line: 7, column: 22, scope: !43, atomGroup: 10, atomRank: 1)
!80 = !DILocation(line: 8, column: 11, scope: !81)
!81 = distinct !DILexicalBlock(scope: !43, file: !2, line: 8, column: 11)
!82 = !DILocation(line: 8, column: 13, scope: !81, atomGroup: 11, atomRank: 2)
!83 = !DILocation(line: 8, column: 32, scope: !81, atomGroup: 11, atomRank: 1)
!84 = !DILocation(line: 8, column: 35, scope: !81)
!85 = !DILocation(line: 8, column: 37, scope: !81, atomGroup: 12, atomRank: 2)
!86 = !DILocation(line: 8, column: 32, scope: !81, atomGroup: 12, atomRank: 1)
!87 = !DILocation(line: 8, column: 44, scope: !81, atomGroup: 13, atomRank: 1)
!88 = !DILocation(line: 9, column: 37, scope: !43)
!89 = !DILocation(line: 9, column: 40, scope: !43)
!90 = !DILocation(line: 9, column: 54, scope: !43)
!91 = !DILocation(line: 9, column: 43, scope: !43)
!92 = !DILocation(line: 9, column: 58, scope: !43)
!93 = !DILocation(line: 9, column: 56, scope: !43)
!94 = !DILocation(line: 9, column: 60, scope: !43)
!95 = !DILocation(line: 9, column: 65, scope: !43)
!96 = !DILocation(line: 9, column: 69, scope: !43)
!97 = !DILocation(line: 9, column: 67, scope: !43)
!98 = !DILocation(line: 9, column: 72, scope: !43)
!99 = !DILocation(line: 9, column: 76, scope: !43)
!100 = !DILocation(line: 9, column: 74, scope: !43)
!101 = !DILocation(line: 9, column: 7, scope: !43)
!102 = !DILocation(line: 10, column: 5, scope: !44)
!103 = !DILocation(line: 10, column: 5, scope: !43, atomGroup: 15, atomRank: 1)
!104 = !DILocation(line: 6, column: 29, scope: !44)
!105 = !DILocation(line: 6, column: 29, scope: !44, atomGroup: 14, atomRank: 2)
!106 = !DILocation(line: 6, column: 29, scope: !44, atomGroup: 14, atomRank: 1)
!107 = distinct !{!107, !108, !109, !110}
!108 = !DILocation(line: 6, column: 5, scope: !40)
!109 = !DILocation(line: 10, column: 5, scope: !40)
!110 = !{!"llvm.loop.mustprogress"}
!111 = !DILocation(line: 10, column: 5, scope: !40, atomGroup: 17, atomRank: 1)
!112 = !DILocation(line: 5, column: 27, scope: !41)
!113 = !DILocation(line: 5, column: 27, scope: !41, atomGroup: 16, atomRank: 2)
!114 = !DILocation(line: 5, column: 27, scope: !41, atomGroup: 16, atomRank: 1)
!115 = distinct !{!115, !116, !117, !110}
!116 = !DILocation(line: 5, column: 3, scope: !38)
!117 = !DILocation(line: 10, column: 5, scope: !38)
!118 = !DILocation(line: 11, column: 3, scope: !27)
!119 = !DILocation(line: 11, column: 12, scope: !27)
!120 = !DILocation(line: 11, column: 12, scope: !27, atomGroup: 18, atomRank: 1)
!121 = !DILocation(line: 12, column: 24, scope: !27)
!122 = !DILocation(line: 12, column: 26, scope: !27)
!123 = !DILocation(line: 12, column: 32, scope: !27)
!124 = !DILocation(line: 12, column: 34, scope: !27)
!125 = !DILocation(line: 12, column: 40, scope: !27)
!126 = !DILocation(line: 12, column: 42, scope: !27)
!127 = !DILocation(line: 12, column: 3, scope: !27)
!128 = !DILocation(line: 13, column: 3, scope: !27, atomGroup: 19, atomRank: 1)
!129 = !DILocation(line: 14, column: 1, scope: !27)
!130 = !DILocation(line: 14, column: 1, scope: !27, atomGroup: 20, atomRank: 2)
!131 = !DILocation(line: 14, column: 1, scope: !27, atomGroup: 20, atomRank: 1)
!132 = !DISubprogram(name: "printf", scope: !133, file: !133, line: 370, type: !134, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!133 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!134 = !DISubroutineType(types: !135)
!135 = !{!30, !136, null}
!136 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !137)
!137 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !138, size: 64)
!138 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
