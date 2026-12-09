; YAML optimization-remark files of the whole -O2 / -O3 pipelines on a clang -g module (a copy of tests/e2e/pipeline-g/memory/pointers.ll).
; @opt-files: -O2 -pass-remarks-output=lit-tmp.yaml
; @opt-files: '-passes=default<O3>' -pass-remarks-output=lit-tmp.yaml -pass-remarks-with-hotness
; ModuleID = 'tests/e2e/src/memory/pointers.c'
source_filename = "tests/e2e/src/memory/pointers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.arr = private unnamed_addr constant [8 x i32] [i32 5, i32 3, i32 8, i32 1, i32 9, i32 2, i32 7, i32 4], align 16
@.str = private unnamed_addr constant [4 x i8] c"%d \00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !27 {
  %1 = alloca i32, align 4
  %2 = alloca [8 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i64, align 8
  %9 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !48
    #dbg_declare(ptr %2, !32, !DIExpression(), !49)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.arr, i64 32, i1 false), !dbg !50
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !51
    #dbg_declare(ptr %3, !36, !DIExpression(), !52)
  store i32 0, ptr %3, align 4, !dbg !53, !tbaa !54
  br label %10, !dbg !51

10:                                               ; preds = %46, %0
  %11 = load i32, ptr %3, align 4, !dbg !55, !tbaa !54
  %12 = icmp slt i32 %11, 8, !dbg !56
  br i1 %12, label %14, label %13, !dbg !57

13:                                               ; preds = %10
  store i32 2, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !58
  br label %49

14:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !59
    #dbg_declare(ptr %5, !38, !DIExpression(), !60)
  store i32 0, ptr %5, align 4, !dbg !61, !tbaa !54
  br label %15, !dbg !59

15:                                               ; preds = %42, %14
  %16 = load i32, ptr %5, align 4, !dbg !62, !tbaa !54
  %17 = add nsw i32 %16, 1, !dbg !64
  %18 = load i32, ptr %3, align 4, !dbg !65, !tbaa !54
  %19 = sub nsw i32 8, %18, !dbg !66
  %20 = icmp slt i32 %17, %19, !dbg !67
  br i1 %20, label %22, label %21, !dbg !68

21:                                               ; preds = %15
  store i32 5, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !69
  br label %45

22:                                               ; preds = %15
  %23 = load i32, ptr %5, align 4, !dbg !70, !tbaa !54
  %24 = sext i32 %23 to i64, !dbg !72
  %25 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %24, !dbg !72
  %26 = load i32, ptr %25, align 4, !dbg !72, !tbaa !54
  %27 = load i32, ptr %5, align 4, !dbg !73, !tbaa !54
  %28 = add nsw i32 %27, 1, !dbg !74
  %29 = sext i32 %28 to i64, !dbg !75
  %30 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %29, !dbg !75
  %31 = load i32, ptr %30, align 4, !dbg !75, !tbaa !54
  %32 = icmp sgt i32 %26, %31, !dbg !76
  br i1 %32, label %33, label %41, !dbg !77

33:                                               ; preds = %22
  %34 = load i32, ptr %5, align 4, !dbg !78, !tbaa !54
  %35 = sext i32 %34 to i64, !dbg !79
  %36 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %35, !dbg !79
  %37 = load i32, ptr %5, align 4, !dbg !80, !tbaa !54
  %38 = add nsw i32 %37, 1, !dbg !81
  %39 = sext i32 %38 to i64, !dbg !82
  %40 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %39, !dbg !82
  call void @swap(ptr noundef %36, ptr noundef %40), !dbg !83
  br label %41, !dbg !83

41:                                               ; preds = %33, %22
  br label %42, !dbg !84

42:                                               ; preds = %41
  %43 = load i32, ptr %5, align 4, !dbg !85, !tbaa !54
  %44 = add nsw i32 %43, 1, !dbg !86
  store i32 %44, ptr %5, align 4, !dbg !87, !tbaa !54
  br label %15, !dbg !69, !llvm.loop !88

45:                                               ; preds = %21
  br label %46, !dbg !92

46:                                               ; preds = %45
  %47 = load i32, ptr %3, align 4, !dbg !93, !tbaa !54
  %48 = add nsw i32 %47, 1, !dbg !94
  store i32 %48, ptr %3, align 4, !dbg !95, !tbaa !54
  br label %10, !dbg !58, !llvm.loop !96

49:                                               ; preds = %13
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !99
    #dbg_declare(ptr %6, !41, !DIExpression(), !100)
  %50 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 0, !dbg !101
  store ptr %50, ptr %6, align 8, !dbg !102, !tbaa !103
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !99
    #dbg_declare(ptr %7, !43, !DIExpression(), !106)
  %51 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 0, !dbg !107
  %52 = getelementptr inbounds i32, ptr %51, i64 8, !dbg !108
  store ptr %52, ptr %7, align 8, !dbg !109, !tbaa !103
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !110
    #dbg_declare(ptr %8, !44, !DIExpression(), !111)
  %53 = load ptr, ptr %7, align 8, !dbg !112, !tbaa !103
  %54 = load ptr, ptr %6, align 8, !dbg !113, !tbaa !103
  %55 = ptrtoint ptr %53 to i64, !dbg !114
  %56 = ptrtoint ptr %54 to i64, !dbg !114
  %57 = sub i64 %55, %56, !dbg !114
  %58 = sdiv exact i64 %57, 4, !dbg !115
  store i64 %58, ptr %8, align 8, !dbg !116, !tbaa !117
  br label %59, !dbg !119

59:                                               ; preds = %63, %49
  %60 = load ptr, ptr %6, align 8, !dbg !120, !tbaa !103
  %61 = load ptr, ptr %7, align 8, !dbg !121, !tbaa !103
  %62 = icmp ult ptr %60, %61, !dbg !122
  br i1 %62, label %63, label %68, !dbg !123

63:                                               ; preds = %59
  %64 = load ptr, ptr %6, align 8, !dbg !124, !tbaa !103
  %65 = getelementptr inbounds nuw i32, ptr %64, i32 1, !dbg !125
  store ptr %65, ptr %6, align 8, !dbg !126, !tbaa !103
  %66 = load i32, ptr %64, align 4, !dbg !127, !tbaa !54
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %66), !dbg !128
  br label %59, !dbg !119, !llvm.loop !129

68:                                               ; preds = %59
  %69 = load i64, ptr %8, align 8, !dbg !131, !tbaa !117
  %70 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %69), !dbg !132
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !133
    #dbg_declare(ptr %9, !46, !DIExpression(), !134)
  store ptr %6, ptr %9, align 8, !dbg !135, !tbaa !136
  %71 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 0, !dbg !139
  %72 = getelementptr inbounds i32, ptr %71, i64 3, !dbg !140
  %73 = load ptr, ptr %9, align 8, !dbg !141, !tbaa !136
  store ptr %72, ptr %73, align 8, !dbg !142, !tbaa !103
  %74 = load ptr, ptr %9, align 8, !dbg !143, !tbaa !136
  %75 = load ptr, ptr %74, align 8, !dbg !144, !tbaa !103
  %76 = load i32, ptr %75, align 4, !dbg !145, !tbaa !54
  %77 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %76), !dbg !146
  store i32 0, ptr %1, align 4, !dbg !147
  store i32 1, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !148
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !148
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !148
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !148
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !148
  %78 = load i32, ptr %1, align 4, !dbg !149
  ret i32 %78, !dbg !150
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind uwtable
define internal void @swap(ptr noundef %0, ptr noundef %1) #0 !dbg !151 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !103
    #dbg_declare(ptr %3, !155, !DIExpression(), !158)
  store ptr %1, ptr %4, align 8, !tbaa !103
    #dbg_declare(ptr %4, !156, !DIExpression(), !159)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !160
    #dbg_declare(ptr %5, !157, !DIExpression(), !161)
  %6 = load ptr, ptr %3, align 8, !dbg !162, !tbaa !103
  %7 = load i32, ptr %6, align 4, !dbg !163, !tbaa !54
  store i32 %7, ptr %5, align 4, !dbg !164, !tbaa !54
  %8 = load ptr, ptr %4, align 8, !dbg !165, !tbaa !103
  %9 = load i32, ptr %8, align 4, !dbg !166, !tbaa !54
  %10 = load ptr, ptr %3, align 8, !dbg !167, !tbaa !103
  store i32 %9, ptr %10, align 4, !dbg !168, !tbaa !54
  %11 = load i32, ptr %5, align 4, !dbg !169, !tbaa !54
  %12 = load ptr, ptr %4, align 8, !dbg !170, !tbaa !103
  store i32 %11, ptr %12, align 4, !dbg !171, !tbaa !54
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !172
  ret void, !dbg !173
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !174 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/pointers.c", directory: ".", checksumkind: CSK_MD5, checksum: "3723e28367a65ea808baaff34919f6ab")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !15, splitDebugInlining: false, nameTableKind: None)
!15 = !{!0, !7, !12}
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
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !28, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !{!32, !36, !38, !41, !43, !44, !46}
!32 = !DILocalVariable(name: "arr", scope: !27, file: !2, line: 4, type: !33)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 256, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 8)
!36 = !DILocalVariable(name: "i", scope: !37, file: !2, line: 5, type: !30)
!37 = distinct !DILexicalBlock(scope: !27, file: !2, line: 5, column: 3)
!38 = !DILocalVariable(name: "j", scope: !39, file: !2, line: 6, type: !30)
!39 = distinct !DILexicalBlock(scope: !40, file: !2, line: 6, column: 5)
!40 = distinct !DILexicalBlock(scope: !37, file: !2, line: 5, column: 3)
!41 = !DILocalVariable(name: "p", scope: !27, file: !2, line: 8, type: !42)
!42 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!43 = !DILocalVariable(name: "end", scope: !27, file: !2, line: 8, type: !42)
!44 = !DILocalVariable(name: "d", scope: !27, file: !2, line: 9, type: !45)
!45 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!46 = !DILocalVariable(name: "pp", scope: !27, file: !2, line: 12, type: !47)
!47 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !42, size: 64)
!48 = !DILocation(line: 4, column: 3, scope: !27)
!49 = !DILocation(line: 4, column: 7, scope: !27)
!50 = !DILocation(line: 4, column: 7, scope: !27, atomGroup: 1, atomRank: 1)
!51 = !DILocation(line: 5, column: 8, scope: !37)
!52 = !DILocation(line: 5, column: 12, scope: !37)
!53 = !DILocation(line: 5, column: 12, scope: !37, atomGroup: 2, atomRank: 1)
!54 = !{!24, !24, i64 0}
!55 = !DILocation(line: 5, column: 19, scope: !40)
!56 = !DILocation(line: 5, column: 21, scope: !40, atomGroup: 3, atomRank: 1)
!57 = !DILocation(line: 5, column: 3, scope: !37, atomGroup: 4, atomRank: 1)
!58 = !DILocation(line: 5, column: 3, scope: !40)
!59 = !DILocation(line: 6, column: 10, scope: !39)
!60 = !DILocation(line: 6, column: 14, scope: !39)
!61 = !DILocation(line: 6, column: 14, scope: !39, atomGroup: 5, atomRank: 1)
!62 = !DILocation(line: 6, column: 21, scope: !63)
!63 = distinct !DILexicalBlock(scope: !39, file: !2, line: 6, column: 5)
!64 = !DILocation(line: 6, column: 23, scope: !63)
!65 = !DILocation(line: 6, column: 33, scope: !63)
!66 = !DILocation(line: 6, column: 31, scope: !63)
!67 = !DILocation(line: 6, column: 27, scope: !63, atomGroup: 6, atomRank: 1)
!68 = !DILocation(line: 6, column: 5, scope: !39, atomGroup: 7, atomRank: 1)
!69 = !DILocation(line: 6, column: 5, scope: !63)
!70 = !DILocation(line: 7, column: 15, scope: !71)
!71 = distinct !DILexicalBlock(scope: !63, file: !2, line: 7, column: 11)
!72 = !DILocation(line: 7, column: 11, scope: !71)
!73 = !DILocation(line: 7, column: 24, scope: !71)
!74 = !DILocation(line: 7, column: 26, scope: !71)
!75 = !DILocation(line: 7, column: 20, scope: !71)
!76 = !DILocation(line: 7, column: 18, scope: !71, atomGroup: 8, atomRank: 2)
!77 = !DILocation(line: 7, column: 18, scope: !71, atomGroup: 8, atomRank: 1)
!78 = !DILocation(line: 7, column: 42, scope: !71)
!79 = !DILocation(line: 7, column: 38, scope: !71)
!80 = !DILocation(line: 7, column: 51, scope: !71)
!81 = !DILocation(line: 7, column: 53, scope: !71)
!82 = !DILocation(line: 7, column: 47, scope: !71)
!83 = !DILocation(line: 7, column: 32, scope: !71)
!84 = !DILocation(line: 7, column: 29, scope: !71, atomGroup: 10, atomRank: 1)
!85 = !DILocation(line: 6, column: 37, scope: !63)
!86 = !DILocation(line: 6, column: 37, scope: !63, atomGroup: 9, atomRank: 2)
!87 = !DILocation(line: 6, column: 37, scope: !63, atomGroup: 9, atomRank: 1)
!88 = distinct !{!88, !89, !90, !91}
!89 = !DILocation(line: 6, column: 5, scope: !39)
!90 = !DILocation(line: 7, column: 57, scope: !39)
!91 = !{!"llvm.loop.mustprogress"}
!92 = !DILocation(line: 7, column: 57, scope: !39, atomGroup: 12, atomRank: 1)
!93 = !DILocation(line: 5, column: 27, scope: !40)
!94 = !DILocation(line: 5, column: 27, scope: !40, atomGroup: 11, atomRank: 2)
!95 = !DILocation(line: 5, column: 27, scope: !40, atomGroup: 11, atomRank: 1)
!96 = distinct !{!96, !97, !98, !91}
!97 = !DILocation(line: 5, column: 3, scope: !37)
!98 = !DILocation(line: 7, column: 57, scope: !37)
!99 = !DILocation(line: 8, column: 3, scope: !27)
!100 = !DILocation(line: 8, column: 8, scope: !27)
!101 = !DILocation(line: 8, column: 12, scope: !27, atomGroup: 13, atomRank: 2)
!102 = !DILocation(line: 8, column: 8, scope: !27, atomGroup: 13, atomRank: 1)
!103 = !{!104, !104, i64 0}
!104 = !{!"p1 int", !105, i64 0}
!105 = !{!"any pointer", !25, i64 0}
!106 = !DILocation(line: 8, column: 18, scope: !27)
!107 = !DILocation(line: 8, column: 24, scope: !27)
!108 = !DILocation(line: 8, column: 28, scope: !27, atomGroup: 14, atomRank: 2)
!109 = !DILocation(line: 8, column: 18, scope: !27, atomGroup: 14, atomRank: 1)
!110 = !DILocation(line: 9, column: 3, scope: !27)
!111 = !DILocation(line: 9, column: 8, scope: !27)
!112 = !DILocation(line: 9, column: 12, scope: !27)
!113 = !DILocation(line: 9, column: 18, scope: !27)
!114 = !DILocation(line: 9, column: 16, scope: !27)
!115 = !DILocation(line: 9, column: 16, scope: !27, atomGroup: 15, atomRank: 2)
!116 = !DILocation(line: 9, column: 8, scope: !27, atomGroup: 15, atomRank: 1)
!117 = !{!118, !118, i64 0}
!118 = !{!"long", !25, i64 0}
!119 = !DILocation(line: 10, column: 3, scope: !27)
!120 = !DILocation(line: 10, column: 10, scope: !27)
!121 = !DILocation(line: 10, column: 14, scope: !27)
!122 = !DILocation(line: 10, column: 12, scope: !27, atomGroup: 16, atomRank: 1)
!123 = !DILocation(line: 10, column: 3, scope: !27, atomGroup: 17, atomRank: 1)
!124 = !DILocation(line: 10, column: 35, scope: !27)
!125 = !DILocation(line: 10, column: 35, scope: !27, atomGroup: 18, atomRank: 2)
!126 = !DILocation(line: 10, column: 35, scope: !27, atomGroup: 18, atomRank: 1)
!127 = !DILocation(line: 10, column: 33, scope: !27)
!128 = !DILocation(line: 10, column: 19, scope: !27)
!129 = distinct !{!129, !119, !130, !91}
!130 = !DILocation(line: 10, column: 37, scope: !27)
!131 = !DILocation(line: 11, column: 19, scope: !27)
!132 = !DILocation(line: 11, column: 3, scope: !27)
!133 = !DILocation(line: 12, column: 3, scope: !27)
!134 = !DILocation(line: 12, column: 9, scope: !27)
!135 = !DILocation(line: 12, column: 9, scope: !27, atomGroup: 19, atomRank: 1)
!136 = !{!137, !137, i64 0}
!137 = !{!"p2 int", !138, i64 0}
!138 = !{!"any p2 pointer", !105, i64 0}
!139 = !DILocation(line: 13, column: 9, scope: !27)
!140 = !DILocation(line: 13, column: 13, scope: !27, atomGroup: 20, atomRank: 2)
!141 = !DILocation(line: 13, column: 4, scope: !27)
!142 = !DILocation(line: 13, column: 7, scope: !27, atomGroup: 20, atomRank: 1)
!143 = !DILocation(line: 14, column: 20, scope: !27)
!144 = !DILocation(line: 14, column: 19, scope: !27)
!145 = !DILocation(line: 14, column: 18, scope: !27)
!146 = !DILocation(line: 14, column: 3, scope: !27)
!147 = !DILocation(line: 15, column: 3, scope: !27, atomGroup: 21, atomRank: 1)
!148 = !DILocation(line: 16, column: 1, scope: !27)
!149 = !DILocation(line: 16, column: 1, scope: !27, atomGroup: 22, atomRank: 2)
!150 = !DILocation(line: 16, column: 1, scope: !27, atomGroup: 22, atomRank: 1)
!151 = distinct !DISubprogram(name: "swap", scope: !2, file: !2, line: 2, type: !152, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !154, keyInstructions: true)
!152 = !DISubroutineType(types: !153)
!153 = !{null, !42, !42}
!154 = !{!155, !156, !157}
!155 = !DILocalVariable(name: "a", arg: 1, scope: !151, file: !2, line: 2, type: !42)
!156 = !DILocalVariable(name: "b", arg: 2, scope: !151, file: !2, line: 2, type: !42)
!157 = !DILocalVariable(name: "t", scope: !151, file: !2, line: 2, type: !30)
!158 = !DILocation(line: 2, column: 23, scope: !151)
!159 = !DILocation(line: 2, column: 31, scope: !151)
!160 = !DILocation(line: 2, column: 36, scope: !151)
!161 = !DILocation(line: 2, column: 40, scope: !151)
!162 = !DILocation(line: 2, column: 45, scope: !151)
!163 = !DILocation(line: 2, column: 44, scope: !151, atomGroup: 1, atomRank: 2)
!164 = !DILocation(line: 2, column: 40, scope: !151, atomGroup: 1, atomRank: 1)
!165 = !DILocation(line: 2, column: 54, scope: !151)
!166 = !DILocation(line: 2, column: 53, scope: !151, atomGroup: 2, atomRank: 2)
!167 = !DILocation(line: 2, column: 49, scope: !151)
!168 = !DILocation(line: 2, column: 51, scope: !151, atomGroup: 2, atomRank: 1)
!169 = !DILocation(line: 2, column: 62, scope: !151, atomGroup: 3, atomRank: 2)
!170 = !DILocation(line: 2, column: 58, scope: !151)
!171 = !DILocation(line: 2, column: 60, scope: !151, atomGroup: 3, atomRank: 1)
!172 = !DILocation(line: 2, column: 65, scope: !151)
!173 = !DILocation(line: 2, column: 65, scope: !151, atomGroup: 4, atomRank: 1)
!174 = !DISubprogram(name: "printf", scope: !175, file: !175, line: 370, type: !176, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!175 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!176 = !DISubroutineType(types: !177)
!177 = !{!30, !178, null}
!178 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !179)
!179 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !180, size: 64)
!180 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
