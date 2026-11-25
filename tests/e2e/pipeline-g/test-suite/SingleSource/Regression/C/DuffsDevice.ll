; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"Sum is %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @sum(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !20 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %5, align 8, !tbaa !31
    #dbg_declare(ptr %5, !27, !DIExpression(), !34)
  store ptr %1, ptr %6, align 8, !tbaa !31
    #dbg_declare(ptr %6, !28, !DIExpression(), !35)
  store i32 %2, ptr %7, align 4, !tbaa !36
    #dbg_declare(ptr %7, !29, !DIExpression(), !37)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !38
    #dbg_declare(ptr %8, !30, !DIExpression(), !39)
  %9 = load i32, ptr %7, align 4, !dbg !40, !tbaa !36
  %10 = add nsw i32 %9, 7, !dbg !41
  %11 = sdiv i32 %10, 8, !dbg !42
  store i32 %11, ptr %8, align 4, !dbg !43, !tbaa !36
  %12 = load i32, ptr %7, align 4, !dbg !44, !tbaa !36
  %13 = srem i32 %12, 8, !dbg !45
  switch i32 %13, label %100 [
    i32 0, label %14
    i32 7, label %25
    i32 6, label %35
    i32 5, label %45
    i32 4, label %55
    i32 3, label %65
    i32 2, label %75
    i32 1, label %85
  ], !dbg !46

14:                                               ; preds = %3
  br label %15, !dbg !47

15:                                               ; preds = %95, %14
  %16 = load ptr, ptr %6, align 8, !dbg !49, !tbaa !31
  %17 = getelementptr inbounds nuw i16, ptr %16, i32 1, !dbg !51
  store ptr %17, ptr %6, align 8, !dbg !52, !tbaa !31
  %18 = load i16, ptr %16, align 2, !dbg !53, !tbaa !54
  %19 = sext i16 %18 to i32, !dbg !53
  %20 = load ptr, ptr %5, align 8, !dbg !56, !tbaa !31
  %21 = load i16, ptr %20, align 2, !dbg !57, !tbaa !54
  %22 = sext i16 %21 to i32, !dbg !57
  %23 = add nsw i32 %22, %19, !dbg !58
  %24 = trunc i32 %23 to i16, !dbg !59
  store i16 %24, ptr %20, align 2, !dbg !60, !tbaa !54
  br label %25, !dbg !61

25:                                               ; preds = %3, %15
  %26 = load ptr, ptr %6, align 8, !dbg !62, !tbaa !31
  %27 = getelementptr inbounds nuw i16, ptr %26, i32 1, !dbg !63
  store ptr %27, ptr %6, align 8, !dbg !64, !tbaa !31
  %28 = load i16, ptr %26, align 2, !dbg !65, !tbaa !54
  %29 = sext i16 %28 to i32, !dbg !65
  %30 = load ptr, ptr %5, align 8, !dbg !66, !tbaa !31
  %31 = load i16, ptr %30, align 2, !dbg !67, !tbaa !54
  %32 = sext i16 %31 to i32, !dbg !67
  %33 = add nsw i32 %32, %29, !dbg !68
  %34 = trunc i32 %33 to i16, !dbg !69
  store i16 %34, ptr %30, align 2, !dbg !70, !tbaa !54
  br label %35, !dbg !71

35:                                               ; preds = %3, %25
  %36 = load ptr, ptr %6, align 8, !dbg !72, !tbaa !31
  %37 = getelementptr inbounds nuw i16, ptr %36, i32 1, !dbg !73
  store ptr %37, ptr %6, align 8, !dbg !74, !tbaa !31
  %38 = load i16, ptr %36, align 2, !dbg !75, !tbaa !54
  %39 = sext i16 %38 to i32, !dbg !75
  %40 = load ptr, ptr %5, align 8, !dbg !76, !tbaa !31
  %41 = load i16, ptr %40, align 2, !dbg !77, !tbaa !54
  %42 = sext i16 %41 to i32, !dbg !77
  %43 = add nsw i32 %42, %39, !dbg !78
  %44 = trunc i32 %43 to i16, !dbg !79
  store i16 %44, ptr %40, align 2, !dbg !80, !tbaa !54
  br label %45, !dbg !81

45:                                               ; preds = %3, %35
  %46 = load ptr, ptr %6, align 8, !dbg !82, !tbaa !31
  %47 = getelementptr inbounds nuw i16, ptr %46, i32 1, !dbg !83
  store ptr %47, ptr %6, align 8, !dbg !84, !tbaa !31
  %48 = load i16, ptr %46, align 2, !dbg !85, !tbaa !54
  %49 = sext i16 %48 to i32, !dbg !85
  %50 = load ptr, ptr %5, align 8, !dbg !86, !tbaa !31
  %51 = load i16, ptr %50, align 2, !dbg !87, !tbaa !54
  %52 = sext i16 %51 to i32, !dbg !87
  %53 = add nsw i32 %52, %49, !dbg !88
  %54 = trunc i32 %53 to i16, !dbg !89
  store i16 %54, ptr %50, align 2, !dbg !90, !tbaa !54
  br label %55, !dbg !91

55:                                               ; preds = %3, %45
  %56 = load ptr, ptr %6, align 8, !dbg !92, !tbaa !31
  %57 = getelementptr inbounds nuw i16, ptr %56, i32 1, !dbg !93
  store ptr %57, ptr %6, align 8, !dbg !94, !tbaa !31
  %58 = load i16, ptr %56, align 2, !dbg !95, !tbaa !54
  %59 = sext i16 %58 to i32, !dbg !95
  %60 = load ptr, ptr %5, align 8, !dbg !96, !tbaa !31
  %61 = load i16, ptr %60, align 2, !dbg !97, !tbaa !54
  %62 = sext i16 %61 to i32, !dbg !97
  %63 = add nsw i32 %62, %59, !dbg !98
  %64 = trunc i32 %63 to i16, !dbg !99
  store i16 %64, ptr %60, align 2, !dbg !100, !tbaa !54
  br label %65, !dbg !101

65:                                               ; preds = %3, %55
  %66 = load ptr, ptr %6, align 8, !dbg !102, !tbaa !31
  %67 = getelementptr inbounds nuw i16, ptr %66, i32 1, !dbg !103
  store ptr %67, ptr %6, align 8, !dbg !104, !tbaa !31
  %68 = load i16, ptr %66, align 2, !dbg !105, !tbaa !54
  %69 = sext i16 %68 to i32, !dbg !105
  %70 = load ptr, ptr %5, align 8, !dbg !106, !tbaa !31
  %71 = load i16, ptr %70, align 2, !dbg !107, !tbaa !54
  %72 = sext i16 %71 to i32, !dbg !107
  %73 = add nsw i32 %72, %69, !dbg !108
  %74 = trunc i32 %73 to i16, !dbg !109
  store i16 %74, ptr %70, align 2, !dbg !110, !tbaa !54
  br label %75, !dbg !111

75:                                               ; preds = %3, %65
  %76 = load ptr, ptr %6, align 8, !dbg !112, !tbaa !31
  %77 = getelementptr inbounds nuw i16, ptr %76, i32 1, !dbg !113
  store ptr %77, ptr %6, align 8, !dbg !114, !tbaa !31
  %78 = load i16, ptr %76, align 2, !dbg !115, !tbaa !54
  %79 = sext i16 %78 to i32, !dbg !115
  %80 = load ptr, ptr %5, align 8, !dbg !116, !tbaa !31
  %81 = load i16, ptr %80, align 2, !dbg !117, !tbaa !54
  %82 = sext i16 %81 to i32, !dbg !117
  %83 = add nsw i32 %82, %79, !dbg !118
  %84 = trunc i32 %83 to i16, !dbg !119
  store i16 %84, ptr %80, align 2, !dbg !120, !tbaa !54
  br label %85, !dbg !121

85:                                               ; preds = %3, %75
  %86 = load ptr, ptr %6, align 8, !dbg !122, !tbaa !31
  %87 = getelementptr inbounds nuw i16, ptr %86, i32 1, !dbg !123
  store ptr %87, ptr %6, align 8, !dbg !124, !tbaa !31
  %88 = load i16, ptr %86, align 2, !dbg !125, !tbaa !54
  %89 = sext i16 %88 to i32, !dbg !125
  %90 = load ptr, ptr %5, align 8, !dbg !126, !tbaa !31
  %91 = load i16, ptr %90, align 2, !dbg !127, !tbaa !54
  %92 = sext i16 %91 to i32, !dbg !127
  %93 = add nsw i32 %92, %89, !dbg !128
  %94 = trunc i32 %93 to i16, !dbg !129
  store i16 %94, ptr %90, align 2, !dbg !130, !tbaa !54
  br label %95, !dbg !131

95:                                               ; preds = %85
  %96 = load i32, ptr %8, align 4, !dbg !132, !tbaa !36
  %97 = add nsw i32 %96, -1, !dbg !133
  store i32 %97, ptr %8, align 4, !dbg !134, !tbaa !36
  %98 = icmp sgt i32 %97, 0, !dbg !135
  br i1 %98, label %15, label %99, !dbg !136, !llvm.loop !137

99:                                               ; preds = %95
  br label %100, !dbg !140

100:                                              ; preds = %99, %3
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !141
  %101 = load i32, ptr %4, align 4, !dbg !142
  ret i32 %101, !dbg !143
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !144 {
  %1 = alloca i32, align 4
  %2 = alloca [100 x i16], align 16
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !154
    #dbg_declare(ptr %2, !148, !DIExpression(), !155)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !156
    #dbg_declare(ptr %3, !152, !DIExpression(), !157)
  store i16 0, ptr %3, align 2, !dbg !158, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !159
    #dbg_declare(ptr %4, !153, !DIExpression(), !160)
  store i32 0, ptr %4, align 4, !dbg !161, !tbaa !36
  br label %5, !dbg !163

5:                                                ; preds = %14, %0
  %6 = load i32, ptr %4, align 4, !dbg !164, !tbaa !36
  %7 = icmp ne i32 %6, 100, !dbg !166
  br i1 %7, label %8, label %17, !dbg !167

8:                                                ; preds = %5
  %9 = load i32, ptr %4, align 4, !dbg !168, !tbaa !36
  %10 = trunc i32 %9 to i16, !dbg !169
  %11 = load i32, ptr %4, align 4, !dbg !170, !tbaa !36
  %12 = sext i32 %11 to i64, !dbg !171
  %13 = getelementptr inbounds [100 x i16], ptr %2, i64 0, i64 %12, !dbg !171
  store i16 %10, ptr %13, align 2, !dbg !172, !tbaa !54
  br label %14, !dbg !173

14:                                               ; preds = %8
  %15 = load i32, ptr %4, align 4, !dbg !174, !tbaa !36
  %16 = add nsw i32 %15, 1, !dbg !175
  store i32 %16, ptr %4, align 4, !dbg !176, !tbaa !36
  br label %5, !dbg !177, !llvm.loop !178

17:                                               ; preds = %5
  %18 = getelementptr inbounds [100 x i16], ptr %2, i64 0, i64 0, !dbg !181
  %19 = call i32 @sum(ptr noundef %3, ptr noundef %18, i32 noundef 100), !dbg !182
  %20 = load i16, ptr %3, align 2, !dbg !183, !tbaa !54
  %21 = sext i16 %20 to i32, !dbg !183
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21), !dbg !184
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !185
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !185
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !185
  ret i32 0, !dbg !186
}

declare !dbg !187 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 37, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c", directory: ".", checksumkind: CSK_MD5, checksum: "977e19d94a6e98dd36cbfde9c867834e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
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
!20 = distinct !DISubprogram(name: "sum", scope: !2, file: !2, line: 9, type: !21, scopeLine: 12, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !24, !24, !23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!26 = !{!27, !28, !29, !30}
!27 = !DILocalVariable(name: "to", arg: 1, scope: !20, file: !2, line: 10, type: !24)
!28 = !DILocalVariable(name: "from", arg: 2, scope: !20, file: !2, line: 10, type: !24)
!29 = !DILocalVariable(name: "count", arg: 3, scope: !20, file: !2, line: 11, type: !23)
!30 = !DILocalVariable(name: "n", scope: !20, file: !2, line: 13, type: !23)
!31 = !{!32, !32, i64 0}
!32 = !{!"p1 short", !33, i64 0}
!33 = !{!"any pointer", !18, i64 0}
!34 = !DILocation(line: 10, column: 18, scope: !20)
!35 = !DILocation(line: 10, column: 23, scope: !20)
!36 = !{!17, !17, i64 0}
!37 = !DILocation(line: 11, column: 11, scope: !20)
!38 = !DILocation(line: 13, column: 3, scope: !20)
!39 = !DILocation(line: 13, column: 12, scope: !20)
!40 = !DILocation(line: 13, column: 15, scope: !20)
!41 = !DILocation(line: 13, column: 20, scope: !20)
!42 = !DILocation(line: 13, column: 23, scope: !20, atomGroup: 1, atomRank: 2)
!43 = !DILocation(line: 13, column: 12, scope: !20, atomGroup: 1, atomRank: 1)
!44 = !DILocation(line: 14, column: 10, scope: !20)
!45 = !DILocation(line: 14, column: 15, scope: !20, atomGroup: 2, atomRank: 2)
!46 = !DILocation(line: 14, column: 3, scope: !20, atomGroup: 2, atomRank: 1)
!47 = !DILocation(line: 15, column: 11, scope: !48)
!48 = distinct !DILexicalBlock(scope: !20, file: !2, line: 14, column: 18)
!49 = !DILocation(line: 15, column: 27, scope: !50)
!50 = distinct !DILexicalBlock(scope: !48, file: !2, line: 15, column: 13)
!51 = !DILocation(line: 15, column: 27, scope: !50, atomGroup: 4, atomRank: 2)
!52 = !DILocation(line: 15, column: 27, scope: !50, atomGroup: 4, atomRank: 1)
!53 = !DILocation(line: 15, column: 22, scope: !50)
!54 = !{!55, !55, i64 0}
!55 = !{!"short", !18, i64 0}
!56 = !DILocation(line: 15, column: 16, scope: !50)
!57 = !DILocation(line: 15, column: 19, scope: !50)
!58 = !DILocation(line: 15, column: 19, scope: !50, atomGroup: 3, atomRank: 3)
!59 = !DILocation(line: 15, column: 19, scope: !50, atomGroup: 3, atomRank: 2)
!60 = !DILocation(line: 15, column: 19, scope: !50, atomGroup: 3, atomRank: 1)
!61 = !DILocation(line: 15, column: 15, scope: !50)
!62 = !DILocation(line: 16, column: 24, scope: !50)
!63 = !DILocation(line: 16, column: 24, scope: !50, atomGroup: 6, atomRank: 2)
!64 = !DILocation(line: 16, column: 24, scope: !50, atomGroup: 6, atomRank: 1)
!65 = !DILocation(line: 16, column: 19, scope: !50)
!66 = !DILocation(line: 16, column: 13, scope: !50)
!67 = !DILocation(line: 16, column: 16, scope: !50)
!68 = !DILocation(line: 16, column: 16, scope: !50, atomGroup: 5, atomRank: 3)
!69 = !DILocation(line: 16, column: 16, scope: !50, atomGroup: 5, atomRank: 2)
!70 = !DILocation(line: 16, column: 16, scope: !50, atomGroup: 5, atomRank: 1)
!71 = !DILocation(line: 16, column: 12, scope: !50)
!72 = !DILocation(line: 17, column: 24, scope: !50)
!73 = !DILocation(line: 17, column: 24, scope: !50, atomGroup: 8, atomRank: 2)
!74 = !DILocation(line: 17, column: 24, scope: !50, atomGroup: 8, atomRank: 1)
!75 = !DILocation(line: 17, column: 19, scope: !50)
!76 = !DILocation(line: 17, column: 13, scope: !50)
!77 = !DILocation(line: 17, column: 16, scope: !50)
!78 = !DILocation(line: 17, column: 16, scope: !50, atomGroup: 7, atomRank: 3)
!79 = !DILocation(line: 17, column: 16, scope: !50, atomGroup: 7, atomRank: 2)
!80 = !DILocation(line: 17, column: 16, scope: !50, atomGroup: 7, atomRank: 1)
!81 = !DILocation(line: 17, column: 12, scope: !50)
!82 = !DILocation(line: 18, column: 24, scope: !50)
!83 = !DILocation(line: 18, column: 24, scope: !50, atomGroup: 10, atomRank: 2)
!84 = !DILocation(line: 18, column: 24, scope: !50, atomGroup: 10, atomRank: 1)
!85 = !DILocation(line: 18, column: 19, scope: !50)
!86 = !DILocation(line: 18, column: 13, scope: !50)
!87 = !DILocation(line: 18, column: 16, scope: !50)
!88 = !DILocation(line: 18, column: 16, scope: !50, atomGroup: 9, atomRank: 3)
!89 = !DILocation(line: 18, column: 16, scope: !50, atomGroup: 9, atomRank: 2)
!90 = !DILocation(line: 18, column: 16, scope: !50, atomGroup: 9, atomRank: 1)
!91 = !DILocation(line: 18, column: 12, scope: !50)
!92 = !DILocation(line: 19, column: 24, scope: !50)
!93 = !DILocation(line: 19, column: 24, scope: !50, atomGroup: 12, atomRank: 2)
!94 = !DILocation(line: 19, column: 24, scope: !50, atomGroup: 12, atomRank: 1)
!95 = !DILocation(line: 19, column: 19, scope: !50)
!96 = !DILocation(line: 19, column: 13, scope: !50)
!97 = !DILocation(line: 19, column: 16, scope: !50)
!98 = !DILocation(line: 19, column: 16, scope: !50, atomGroup: 11, atomRank: 3)
!99 = !DILocation(line: 19, column: 16, scope: !50, atomGroup: 11, atomRank: 2)
!100 = !DILocation(line: 19, column: 16, scope: !50, atomGroup: 11, atomRank: 1)
!101 = !DILocation(line: 19, column: 12, scope: !50)
!102 = !DILocation(line: 20, column: 24, scope: !50)
!103 = !DILocation(line: 20, column: 24, scope: !50, atomGroup: 14, atomRank: 2)
!104 = !DILocation(line: 20, column: 24, scope: !50, atomGroup: 14, atomRank: 1)
!105 = !DILocation(line: 20, column: 19, scope: !50)
!106 = !DILocation(line: 20, column: 13, scope: !50)
!107 = !DILocation(line: 20, column: 16, scope: !50)
!108 = !DILocation(line: 20, column: 16, scope: !50, atomGroup: 13, atomRank: 3)
!109 = !DILocation(line: 20, column: 16, scope: !50, atomGroup: 13, atomRank: 2)
!110 = !DILocation(line: 20, column: 16, scope: !50, atomGroup: 13, atomRank: 1)
!111 = !DILocation(line: 20, column: 12, scope: !50)
!112 = !DILocation(line: 21, column: 24, scope: !50)
!113 = !DILocation(line: 21, column: 24, scope: !50, atomGroup: 16, atomRank: 2)
!114 = !DILocation(line: 21, column: 24, scope: !50, atomGroup: 16, atomRank: 1)
!115 = !DILocation(line: 21, column: 19, scope: !50)
!116 = !DILocation(line: 21, column: 13, scope: !50)
!117 = !DILocation(line: 21, column: 16, scope: !50)
!118 = !DILocation(line: 21, column: 16, scope: !50, atomGroup: 15, atomRank: 3)
!119 = !DILocation(line: 21, column: 16, scope: !50, atomGroup: 15, atomRank: 2)
!120 = !DILocation(line: 21, column: 16, scope: !50, atomGroup: 15, atomRank: 1)
!121 = !DILocation(line: 21, column: 12, scope: !50)
!122 = !DILocation(line: 22, column: 24, scope: !50)
!123 = !DILocation(line: 22, column: 24, scope: !50, atomGroup: 18, atomRank: 2)
!124 = !DILocation(line: 22, column: 24, scope: !50, atomGroup: 18, atomRank: 1)
!125 = !DILocation(line: 22, column: 19, scope: !50)
!126 = !DILocation(line: 22, column: 13, scope: !50)
!127 = !DILocation(line: 22, column: 16, scope: !50)
!128 = !DILocation(line: 22, column: 16, scope: !50, atomGroup: 17, atomRank: 3)
!129 = !DILocation(line: 22, column: 16, scope: !50, atomGroup: 17, atomRank: 2)
!130 = !DILocation(line: 22, column: 16, scope: !50, atomGroup: 17, atomRank: 1)
!131 = !DILocation(line: 23, column: 4, scope: !50)
!132 = !DILocation(line: 23, column: 11, scope: !48)
!133 = !DILocation(line: 23, column: 11, scope: !48, atomGroup: 19, atomRank: 2)
!134 = !DILocation(line: 23, column: 11, scope: !48, atomGroup: 19, atomRank: 1)
!135 = !DILocation(line: 23, column: 14, scope: !48, atomGroup: 20, atomRank: 1)
!136 = !DILocation(line: 23, column: 4, scope: !50, atomGroup: 21, atomRank: 1)
!137 = distinct !{!137, !47, !138, !139}
!138 = !DILocation(line: 23, column: 16, scope: !48)
!139 = !{!"llvm.loop.mustprogress"}
!140 = !DILocation(line: 24, column: 3, scope: !48)
!141 = !DILocation(line: 25, column: 2, scope: !20)
!142 = !DILocation(line: 25, column: 2, scope: !20, atomGroup: 22, atomRank: 2)
!143 = !DILocation(line: 25, column: 2, scope: !20, atomGroup: 22, atomRank: 1)
!144 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 27, type: !145, scopeLine: 27, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !147, keyInstructions: true)
!145 = !DISubroutineType(types: !146)
!146 = !{!23}
!147 = !{!148, !152, !153}
!148 = !DILocalVariable(name: "Array", scope: !144, file: !2, line: 28, type: !149)
!149 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 1600, elements: !150)
!150 = !{!151}
!151 = !DISubrange(count: 100)
!152 = !DILocalVariable(name: "Sum", scope: !144, file: !2, line: 29, type: !25)
!153 = !DILocalVariable(name: "i", scope: !144, file: !2, line: 30, type: !23)
!154 = !DILocation(line: 28, column: 2, scope: !144)
!155 = !DILocation(line: 28, column: 8, scope: !144)
!156 = !DILocation(line: 29, column: 2, scope: !144)
!157 = !DILocation(line: 29, column: 8, scope: !144)
!158 = !DILocation(line: 29, column: 8, scope: !144, atomGroup: 1, atomRank: 1)
!159 = !DILocation(line: 30, column: 2, scope: !144)
!160 = !DILocation(line: 30, column: 6, scope: !144)
!161 = !DILocation(line: 32, column: 9, scope: !162, atomGroup: 2, atomRank: 1)
!162 = distinct !DILexicalBlock(scope: !144, file: !2, line: 32, column: 2)
!163 = !DILocation(line: 32, column: 7, scope: !162)
!164 = !DILocation(line: 32, column: 14, scope: !165)
!165 = distinct !DILexicalBlock(scope: !162, file: !2, line: 32, column: 2)
!166 = !DILocation(line: 32, column: 16, scope: !165, atomGroup: 3, atomRank: 1)
!167 = !DILocation(line: 32, column: 2, scope: !162, atomGroup: 4, atomRank: 1)
!168 = !DILocation(line: 33, column: 14, scope: !165, atomGroup: 5, atomRank: 3)
!169 = !DILocation(line: 33, column: 14, scope: !165, atomGroup: 5, atomRank: 2)
!170 = !DILocation(line: 33, column: 9, scope: !165)
!171 = !DILocation(line: 33, column: 3, scope: !165)
!172 = !DILocation(line: 33, column: 12, scope: !165, atomGroup: 5, atomRank: 1)
!173 = !DILocation(line: 33, column: 3, scope: !165, atomGroup: 7, atomRank: 1)
!174 = !DILocation(line: 32, column: 24, scope: !165)
!175 = !DILocation(line: 32, column: 24, scope: !165, atomGroup: 6, atomRank: 2)
!176 = !DILocation(line: 32, column: 24, scope: !165, atomGroup: 6, atomRank: 1)
!177 = !DILocation(line: 32, column: 2, scope: !165)
!178 = distinct !{!178, !179, !180, !139}
!179 = !DILocation(line: 32, column: 2, scope: !162)
!180 = !DILocation(line: 33, column: 14, scope: !162)
!181 = !DILocation(line: 35, column: 12, scope: !144)
!182 = !DILocation(line: 35, column: 2, scope: !144)
!183 = !DILocation(line: 37, column: 24, scope: !144)
!184 = !DILocation(line: 37, column: 2, scope: !144)
!185 = !DILocation(line: 39, column: 1, scope: !144)
!186 = !DILocation(line: 38, column: 9, scope: !144, atomGroup: 9, atomRank: 1)
!187 = !DISubprogram(name: "printf", scope: !188, file: !188, line: 370, type: !189, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!188 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!189 = !DISubroutineType(types: !190)
!190 = !{!23, !191, null}
!191 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !192)
!192 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !193, size: 64)
!193 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
