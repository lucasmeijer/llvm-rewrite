; @source: tests/e2e/src/intrinsics/builtins.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/builtins.c'
source_filename = "tests/e2e/src/intrinsics/builtins.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.vals = private unnamed_addr constant [5 x i32] [i32 1, i32 -2147483648, i32 -252645136, i32 12345, i32 -1], align 16
@.str = private unnamed_addr constant [18 x i8] c"%d %d %d %08x %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [15 x i8] c"%d %d %016llx\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [14 x i8] c"%d %d %d %ld\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [10 x i8] c"%d %d %d\0A\00", align 1, !dbg !17

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
  %1 = alloca i32, align 4
  %2 = alloca [5 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !58
    #dbg_declare(ptr %2, !40, !DIExpression(), !59)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.vals, i64 20, i1 false), !dbg !60
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !61
    #dbg_declare(ptr %3, !45, !DIExpression(), !62)
  store i32 0, ptr %3, align 4, !dbg !63, !tbaa !64
  br label %11, !dbg !61

11:                                               ; preds = %32, %0
  %12 = load i32, ptr %3, align 4, !dbg !65, !tbaa !64
  %13 = icmp slt i32 %12, 5, !dbg !66
  br i1 %13, label %15, label %14, !dbg !67

14:                                               ; preds = %11
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !68
  br label %35

15:                                               ; preds = %11
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !69
    #dbg_declare(ptr %4, !47, !DIExpression(), !70)
  %16 = load i32, ptr %3, align 4, !dbg !71, !tbaa !64
  %17 = sext i32 %16 to i64, !dbg !72
  %18 = getelementptr inbounds [5 x i32], ptr %2, i64 0, i64 %17, !dbg !72
  %19 = load i32, ptr %18, align 4, !dbg !73, !tbaa !64
  store i32 %19, ptr %4, align 4, !dbg !74, !tbaa !64
  %20 = load i32, ptr %4, align 4, !dbg !75, !tbaa !64
  %21 = call i32 @llvm.ctpop.i32(i32 %20), !dbg !76
  %22 = load i32, ptr %4, align 4, !dbg !77, !tbaa !64
  %23 = call i32 @llvm.ctlz.i32(i32 %22, i1 true), !dbg !78
  %24 = load i32, ptr %4, align 4, !dbg !79, !tbaa !64
  %25 = call i32 @llvm.cttz.i32(i32 %24, i1 true), !dbg !80
  %26 = load i32, ptr %4, align 4, !dbg !81, !tbaa !64
  %27 = call i32 @llvm.bswap.i32(i32 %26), !dbg !82
  %28 = load i32, ptr %4, align 4, !dbg !83, !tbaa !64
  %29 = call i32 @llvm.ctpop.i32(i32 %28), !dbg !84
  %30 = and i32 %29, 1, !dbg !84
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21, i32 noundef %23, i32 noundef %25, i32 noundef %27, i32 noundef %30), !dbg !85
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !86
  br label %32, !dbg !87

32:                                               ; preds = %15
  %33 = load i32, ptr %3, align 4, !dbg !88, !tbaa !64
  %34 = add nsw i32 %33, 1, !dbg !89
  store i32 %34, ptr %3, align 4, !dbg !90, !tbaa !64
  br label %11, !dbg !68, !llvm.loop !91

35:                                               ; preds = %14
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !95
    #dbg_declare(ptr %5, !50, !DIExpression(), !96)
  store i64 81985529216486895, ptr %5, align 8, !dbg !97, !tbaa !98
  %36 = load i64, ptr %5, align 8, !dbg !100, !tbaa !98
  %37 = call i64 @llvm.ctpop.i64(i64 %36), !dbg !101
  %38 = trunc i64 %37 to i32, !dbg !101
  %39 = load i64, ptr %5, align 8, !dbg !102, !tbaa !98
  %40 = call i64 @llvm.ctlz.i64(i64 %39, i1 true), !dbg !103
  %41 = trunc i64 %40 to i32, !dbg !103
  %42 = load i64, ptr %5, align 8, !dbg !104, !tbaa !98
  %43 = call i64 @llvm.bswap.i64(i64 %42), !dbg !105
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %38, i32 noundef %41, i64 noundef %43), !dbg !106
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !107
    #dbg_declare(ptr %6, !52, !DIExpression(), !108)
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !109
    #dbg_declare(ptr %7, !53, !DIExpression(), !110)
  %45 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 2147483600, i32 100), !dbg !111
  %46 = extractvalue { i32, i1 } %45, 1, !dbg !112
  %47 = extractvalue { i32, i1 } %45, 0, !dbg !111
  store i32 %47, ptr %6, align 4, !dbg !111
  %48 = zext i1 %46 to i32, !dbg !113
  store i32 %48, ptr %7, align 4, !dbg !114, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !115
    #dbg_declare(ptr %8, !54, !DIExpression(), !116)
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !117
    #dbg_declare(ptr %9, !56, !DIExpression(), !118)
  %49 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 3037000500, i64 3037000500), !dbg !119
  %50 = extractvalue { i64, i1 } %49, 1, !dbg !120
  %51 = extractvalue { i64, i1 } %49, 0, !dbg !119
  store i64 %51, ptr %8, align 8, !dbg !119
  %52 = zext i1 %50 to i32, !dbg !121
  store i32 %52, ptr %9, align 4, !dbg !122, !tbaa !64
  %53 = load i32, ptr %7, align 4, !dbg !123, !tbaa !64
  %54 = load i32, ptr %6, align 4, !dbg !124, !tbaa !64
  %55 = load i32, ptr %9, align 4, !dbg !125, !tbaa !64
  %56 = load i64, ptr %8, align 8, !dbg !126, !tbaa !127
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %53, i32 noundef %54, i32 noundef %55, i64 noundef %56), !dbg !129
  call void @llvm.lifetime.start.p0(ptr %10) #6, !dbg !130
    #dbg_declare(ptr %10, !57, !DIExpression(), !131)
  store i32 -17, ptr %10, align 4, !dbg !132, !tbaa !64
  %58 = load i32, ptr %10, align 4, !dbg !133, !tbaa !64
  %59 = call i32 @llvm.abs.i32(i32 %58, i1 true), !dbg !134
  %60 = load i32, ptr %10, align 4, !dbg !135, !tbaa !64
  %61 = sext i32 %60 to i64, !dbg !135
  %62 = call i64 @llvm.expect.i64(i64 %61, i64 0), !dbg !136
  %63 = icmp slt i64 %62, 0, !dbg !137
  %64 = zext i1 %63 to i32, !dbg !137
  %65 = load i32, ptr %10, align 4, !dbg !138, !tbaa !64
  %66 = icmp slt i32 %65, 0, !dbg !139
  br i1 %66, label %67, label %70, !dbg !140

67:                                               ; preds = %35
  %68 = load i32, ptr %10, align 4, !dbg !141, !tbaa !64
  %69 = sub nsw i32 0, %68, !dbg !142
  br label %72, !dbg !138

70:                                               ; preds = %35
  %71 = load i32, ptr %10, align 4, !dbg !143, !tbaa !64
  br label %72, !dbg !138

72:                                               ; preds = %70, %67
  %73 = phi i32 [ %69, %67 ], [ %71, %70 ], !dbg !138
  %74 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %59, i32 noundef %64, i32 noundef %73), !dbg !144
  call void @llvm.lifetime.end.p0(ptr %10) #6, !dbg !145
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !145
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !145
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !145
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !145
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !145
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !145
  ret i32 0, !dbg !146
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !147 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare i64 @llvm.expect.i64(i64, i64) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(none) }
attributes #6 = { nounwind }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!24, !25, !26, !27, !28}
!llvm.ident = !{!29}
!llvm.errno.tbaa = !{!30}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/builtins.c", directory: ".", checksumkind: CSK_MD5, checksum: "b53d303ea844588fd882dbb4a5efd42b")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 18)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 15)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 14)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 10)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !23, splitDebugInlining: false, nameTableKind: None)
!23 = !{!0, !7, !12, !17}
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"__libc_errno", !32, i64 0}
!32 = !{!"int", !33, i64 0}
!33 = !{!"omnipotent char", !34, i64 0}
!34 = !{!"Simple C/C++ TBAA"}
!35 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !36, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !39, keyInstructions: true)
!36 = !DISubroutineType(types: !37)
!37 = !{!38}
!38 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!39 = !{!40, !45, !47, !50, !52, !53, !54, !56, !57}
!40 = !DILocalVariable(name: "vals", scope: !35, file: !2, line: 3, type: !41)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !42, size: 160, elements: !43)
!42 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!43 = !{!44}
!44 = !DISubrange(count: 5)
!45 = !DILocalVariable(name: "i", scope: !46, file: !2, line: 4, type: !38)
!46 = distinct !DILexicalBlock(scope: !35, file: !2, line: 4, column: 3)
!47 = !DILocalVariable(name: "v", scope: !48, file: !2, line: 5, type: !42)
!48 = distinct !DILexicalBlock(scope: !49, file: !2, line: 4, column: 31)
!49 = distinct !DILexicalBlock(scope: !46, file: !2, line: 4, column: 3)
!50 = !DILocalVariable(name: "w", scope: !35, file: !2, line: 8, type: !51)
!51 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!52 = !DILocalVariable(name: "r", scope: !35, file: !2, line: 10, type: !38)
!53 = !DILocalVariable(name: "of", scope: !35, file: !2, line: 11, type: !38)
!54 = !DILocalVariable(name: "m", scope: !35, file: !2, line: 12, type: !55)
!55 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!56 = !DILocalVariable(name: "of2", scope: !35, file: !2, line: 13, type: !38)
!57 = !DILocalVariable(name: "a", scope: !35, file: !2, line: 15, type: !38)
!58 = !DILocation(line: 3, column: 3, scope: !35)
!59 = !DILocation(line: 3, column: 12, scope: !35)
!60 = !DILocation(line: 3, column: 12, scope: !35, atomGroup: 1, atomRank: 1)
!61 = !DILocation(line: 4, column: 8, scope: !46)
!62 = !DILocation(line: 4, column: 12, scope: !46)
!63 = !DILocation(line: 4, column: 12, scope: !46, atomGroup: 2, atomRank: 1)
!64 = !{!32, !32, i64 0}
!65 = !DILocation(line: 4, column: 19, scope: !49)
!66 = !DILocation(line: 4, column: 21, scope: !49, atomGroup: 3, atomRank: 1)
!67 = !DILocation(line: 4, column: 3, scope: !46, atomGroup: 4, atomRank: 1)
!68 = !DILocation(line: 4, column: 3, scope: !49)
!69 = !DILocation(line: 5, column: 5, scope: !48)
!70 = !DILocation(line: 5, column: 14, scope: !48)
!71 = !DILocation(line: 5, column: 23, scope: !48)
!72 = !DILocation(line: 5, column: 18, scope: !48)
!73 = !DILocation(line: 5, column: 18, scope: !48, atomGroup: 5, atomRank: 2)
!74 = !DILocation(line: 5, column: 14, scope: !48, atomGroup: 5, atomRank: 1)
!75 = !DILocation(line: 6, column: 53, scope: !48)
!76 = !DILocation(line: 6, column: 34, scope: !48)
!77 = !DILocation(line: 6, column: 71, scope: !48)
!78 = !DILocation(line: 6, column: 57, scope: !48)
!79 = !DILocation(line: 6, column: 89, scope: !48)
!80 = !DILocation(line: 6, column: 75, scope: !48)
!81 = !DILocation(line: 6, column: 111, scope: !48)
!82 = !DILocation(line: 6, column: 93, scope: !48)
!83 = !DILocation(line: 6, column: 132, scope: !48)
!84 = !DILocation(line: 6, column: 115, scope: !48)
!85 = !DILocation(line: 6, column: 5, scope: !48)
!86 = !DILocation(line: 7, column: 3, scope: !49)
!87 = !DILocation(line: 7, column: 3, scope: !48, atomGroup: 7, atomRank: 1)
!88 = !DILocation(line: 4, column: 27, scope: !49)
!89 = !DILocation(line: 4, column: 27, scope: !49, atomGroup: 6, atomRank: 2)
!90 = !DILocation(line: 4, column: 27, scope: !49, atomGroup: 6, atomRank: 1)
!91 = distinct !{!91, !92, !93, !94}
!92 = !DILocation(line: 4, column: 3, scope: !46)
!93 = !DILocation(line: 7, column: 3, scope: !46)
!94 = !{!"llvm.loop.mustprogress"}
!95 = !DILocation(line: 8, column: 3, scope: !35)
!96 = !DILocation(line: 8, column: 22, scope: !35)
!97 = !DILocation(line: 8, column: 22, scope: !35, atomGroup: 8, atomRank: 1)
!98 = !{!99, !99, i64 0}
!99 = !{!"long long", !33, i64 0}
!100 = !DILocation(line: 9, column: 50, scope: !35)
!101 = !DILocation(line: 9, column: 29, scope: !35)
!102 = !DILocation(line: 9, column: 70, scope: !35)
!103 = !DILocation(line: 9, column: 54, scope: !35)
!104 = !DILocation(line: 9, column: 92, scope: !35)
!105 = !DILocation(line: 9, column: 74, scope: !35)
!106 = !DILocation(line: 9, column: 3, scope: !35)
!107 = !DILocation(line: 10, column: 3, scope: !35)
!108 = !DILocation(line: 10, column: 7, scope: !35)
!109 = !DILocation(line: 11, column: 3, scope: !35)
!110 = !DILocation(line: 11, column: 7, scope: !35)
!111 = !DILocation(line: 11, column: 12, scope: !35)
!112 = !DILocation(line: 11, column: 12, scope: !35, atomGroup: 9, atomRank: 3)
!113 = !DILocation(line: 11, column: 12, scope: !35, atomGroup: 9, atomRank: 2)
!114 = !DILocation(line: 11, column: 7, scope: !35, atomGroup: 9, atomRank: 1)
!115 = !DILocation(line: 12, column: 3, scope: !35)
!116 = !DILocation(line: 12, column: 8, scope: !35)
!117 = !DILocation(line: 13, column: 3, scope: !35)
!118 = !DILocation(line: 13, column: 7, scope: !35)
!119 = !DILocation(line: 13, column: 13, scope: !35)
!120 = !DILocation(line: 13, column: 13, scope: !35, atomGroup: 10, atomRank: 3)
!121 = !DILocation(line: 13, column: 13, scope: !35, atomGroup: 10, atomRank: 2)
!122 = !DILocation(line: 13, column: 7, scope: !35, atomGroup: 10, atomRank: 1)
!123 = !DILocation(line: 14, column: 28, scope: !35)
!124 = !DILocation(line: 14, column: 32, scope: !35)
!125 = !DILocation(line: 14, column: 35, scope: !35)
!126 = !DILocation(line: 14, column: 40, scope: !35)
!127 = !{!128, !128, i64 0}
!128 = !{!"long", !33, i64 0}
!129 = !DILocation(line: 14, column: 3, scope: !35)
!130 = !DILocation(line: 15, column: 3, scope: !35)
!131 = !DILocation(line: 15, column: 7, scope: !35)
!132 = !DILocation(line: 15, column: 7, scope: !35, atomGroup: 11, atomRank: 1)
!133 = !DILocation(line: 16, column: 38, scope: !35)
!134 = !DILocation(line: 16, column: 24, scope: !35)
!135 = !DILocation(line: 16, column: 59, scope: !35)
!136 = !DILocation(line: 16, column: 42, scope: !35)
!137 = !DILocation(line: 16, column: 65, scope: !35)
!138 = !DILocation(line: 16, column: 70, scope: !35)
!139 = !DILocation(line: 16, column: 72, scope: !35, atomGroup: 12, atomRank: 2)
!140 = !DILocation(line: 16, column: 70, scope: !35, atomGroup: 12, atomRank: 1)
!141 = !DILocation(line: 16, column: 79, scope: !35)
!142 = !DILocation(line: 16, column: 78, scope: !35)
!143 = !DILocation(line: 16, column: 83, scope: !35)
!144 = !DILocation(line: 16, column: 3, scope: !35)
!145 = !DILocation(line: 18, column: 1, scope: !35)
!146 = !DILocation(line: 17, column: 3, scope: !35, atomGroup: 14, atomRank: 1)
!147 = !DISubprogram(name: "printf", scope: !148, file: !148, line: 370, type: !149, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!148 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!149 = !DISubroutineType(types: !150)
!150 = !{!38, !151, null}
!151 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !152)
!152 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !153, size: 64)
!153 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
