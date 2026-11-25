; @source: tests/e2e/src/control/switch_sparse.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/switch_sparse.c'
source_filename = "tests/e2e/src/control/switch_sparse.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.xs = private unnamed_addr constant [9 x i32] [i32 -1000, i32 3, i32 4, i32 77, i32 1024, i32 65536, i32 2000000000, i32 0, i32 -1], align 16
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca [9 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !32
    #dbg_declare(ptr %2, !25, !DIExpression(), !33)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.xs, i64 36, i1 false), !dbg !34
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !35
    #dbg_declare(ptr %3, !29, !DIExpression(), !36)
  store i32 0, ptr %3, align 4, !dbg !37, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !39
    #dbg_declare(ptr %4, !30, !DIExpression(), !40)
  store i32 0, ptr %4, align 4, !dbg !41, !tbaa !38
  br label %5, !dbg !39

5:                                                ; preds = %24, %0
  %6 = load i32, ptr %4, align 4, !dbg !42, !tbaa !38
  %7 = icmp slt i32 %6, 9, !dbg !44
  br i1 %7, label %9, label %8, !dbg !45

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !46
  br label %27

9:                                                ; preds = %5
  %10 = load i32, ptr %4, align 4, !dbg !47, !tbaa !38
  %11 = sext i32 %10 to i64, !dbg !49
  %12 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 %11, !dbg !49
  %13 = load i32, ptr %12, align 4, !dbg !49, !tbaa !38
  %14 = call i32 @f(i32 noundef %13), !dbg !50
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14), !dbg !51
  %16 = load i32, ptr %3, align 4, !dbg !52, !tbaa !38
  %17 = mul nsw i32 %16, 7, !dbg !53
  %18 = load i32, ptr %4, align 4, !dbg !54, !tbaa !38
  %19 = sext i32 %18 to i64, !dbg !55
  %20 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 %19, !dbg !55
  %21 = load i32, ptr %20, align 4, !dbg !55, !tbaa !38
  %22 = call i32 @f(i32 noundef %21), !dbg !56
  %23 = add nsw i32 %17, %22, !dbg !57
  store i32 %23, ptr %3, align 4, !dbg !58, !tbaa !38
  br label %24, !dbg !59

24:                                               ; preds = %9
  %25 = load i32, ptr %4, align 4, !dbg !60, !tbaa !38
  %26 = add nsw i32 %25, 1, !dbg !61
  store i32 %26, ptr %4, align 4, !dbg !62, !tbaa !38
  br label %5, !dbg !46, !llvm.loop !63

27:                                               ; preds = %8
  %28 = load i32, ptr %3, align 4, !dbg !67, !tbaa !38
  %29 = and i32 %28, 255, !dbg !68
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !69
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !69
  ret i32 %29, !dbg !70
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !71 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @f(i32 noundef %0) #0 !dbg !78 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !38
    #dbg_declare(ptr %3, !82, !DIExpression(), !83)
  %4 = load i32, ptr %3, align 4, !dbg !84, !tbaa !38
  switch i32 %4, label %11 [
    i32 -1000, label %5
    i32 3, label %6
    i32 77, label %7
    i32 1024, label %8
    i32 65536, label %9
    i32 2000000000, label %10
  ], !dbg !85

5:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !86
  br label %12, !dbg !86

6:                                                ; preds = %1
  store i32 2, ptr %2, align 4, !dbg !88
  br label %12, !dbg !88

7:                                                ; preds = %1
  store i32 3, ptr %2, align 4, !dbg !89
  br label %12, !dbg !89

8:                                                ; preds = %1
  store i32 4, ptr %2, align 4, !dbg !90
  br label %12, !dbg !90

9:                                                ; preds = %1
  store i32 5, ptr %2, align 4, !dbg !91
  br label %12, !dbg !91

10:                                               ; preds = %1
  store i32 6, ptr %2, align 4, !dbg !92
  br label %12, !dbg !92

11:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !93
  br label %12, !dbg !93

12:                                               ; preds = %11, %10, %9, %8, %7, %6, %5
  %13 = load i32, ptr %2, align 4, !dbg !94
  ret i32 %13, !dbg !95
}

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
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/switch_sparse.c", directory: ".", checksumkind: CSK_MD5, checksum: "20e583a73013a043063f9640a4e3b02f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !21, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !29, !30}
!25 = !DILocalVariable(name: "xs", scope: !20, file: !2, line: 14, type: !26)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 288, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 9)
!29 = !DILocalVariable(name: "s", scope: !20, file: !2, line: 15, type: !23)
!30 = !DILocalVariable(name: "i", scope: !31, file: !2, line: 16, type: !23)
!31 = distinct !DILexicalBlock(scope: !20, file: !2, line: 16, column: 3)
!32 = !DILocation(line: 14, column: 3, scope: !20)
!33 = !DILocation(line: 14, column: 7, scope: !20)
!34 = !DILocation(line: 14, column: 7, scope: !20, atomGroup: 1, atomRank: 1)
!35 = !DILocation(line: 15, column: 3, scope: !20)
!36 = !DILocation(line: 15, column: 7, scope: !20)
!37 = !DILocation(line: 15, column: 7, scope: !20, atomGroup: 2, atomRank: 1)
!38 = !{!17, !17, i64 0}
!39 = !DILocation(line: 16, column: 8, scope: !31)
!40 = !DILocation(line: 16, column: 12, scope: !31)
!41 = !DILocation(line: 16, column: 12, scope: !31, atomGroup: 3, atomRank: 1)
!42 = !DILocation(line: 16, column: 19, scope: !43)
!43 = distinct !DILexicalBlock(scope: !31, file: !2, line: 16, column: 3)
!44 = !DILocation(line: 16, column: 21, scope: !43, atomGroup: 4, atomRank: 1)
!45 = !DILocation(line: 16, column: 3, scope: !31, atomGroup: 5, atomRank: 1)
!46 = !DILocation(line: 16, column: 3, scope: !43)
!47 = !DILocation(line: 16, column: 53, scope: !48)
!48 = distinct !DILexicalBlock(scope: !43, file: !2, line: 16, column: 31)
!49 = !DILocation(line: 16, column: 50, scope: !48)
!50 = !DILocation(line: 16, column: 48, scope: !48)
!51 = !DILocation(line: 16, column: 33, scope: !48)
!52 = !DILocation(line: 16, column: 63, scope: !48)
!53 = !DILocation(line: 16, column: 65, scope: !48)
!54 = !DILocation(line: 16, column: 76, scope: !48)
!55 = !DILocation(line: 16, column: 73, scope: !48)
!56 = !DILocation(line: 16, column: 71, scope: !48)
!57 = !DILocation(line: 16, column: 69, scope: !48, atomGroup: 6, atomRank: 2)
!58 = !DILocation(line: 16, column: 61, scope: !48, atomGroup: 6, atomRank: 1)
!59 = !DILocation(line: 16, column: 81, scope: !48, atomGroup: 8, atomRank: 1)
!60 = !DILocation(line: 16, column: 27, scope: !43)
!61 = !DILocation(line: 16, column: 27, scope: !43, atomGroup: 7, atomRank: 2)
!62 = !DILocation(line: 16, column: 27, scope: !43, atomGroup: 7, atomRank: 1)
!63 = distinct !{!63, !64, !65, !66}
!64 = !DILocation(line: 16, column: 3, scope: !31)
!65 = !DILocation(line: 16, column: 81, scope: !31)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 17, column: 10, scope: !20)
!68 = !DILocation(line: 17, column: 12, scope: !20, atomGroup: 10, atomRank: 2)
!69 = !DILocation(line: 18, column: 1, scope: !20)
!70 = !DILocation(line: 17, column: 3, scope: !20, atomGroup: 10, atomRank: 1)
!71 = !DISubprogram(name: "printf", scope: !72, file: !72, line: 370, type: !73, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!72 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!73 = !DISubroutineType(types: !74)
!74 = !{!23, !75, null}
!75 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !76)
!76 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !77, size: 64)
!77 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!78 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !79, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !81, keyInstructions: true)
!79 = !DISubroutineType(types: !80)
!80 = !{!23, !23}
!81 = !{!82}
!82 = !DILocalVariable(name: "x", arg: 1, scope: !78, file: !2, line: 2, type: !23)
!83 = !DILocation(line: 2, column: 18, scope: !78)
!84 = !DILocation(line: 3, column: 11, scope: !78, atomGroup: 1, atomRank: 2)
!85 = !DILocation(line: 3, column: 3, scope: !78, atomGroup: 1, atomRank: 1)
!86 = !DILocation(line: 4, column: 15, scope: !87, atomGroup: 2, atomRank: 1)
!87 = distinct !DILexicalBlock(scope: !78, file: !2, line: 3, column: 14)
!88 = !DILocation(line: 5, column: 11, scope: !87, atomGroup: 3, atomRank: 1)
!89 = !DILocation(line: 6, column: 12, scope: !87, atomGroup: 4, atomRank: 1)
!90 = !DILocation(line: 7, column: 14, scope: !87, atomGroup: 5, atomRank: 1)
!91 = !DILocation(line: 8, column: 15, scope: !87, atomGroup: 6, atomRank: 1)
!92 = !DILocation(line: 9, column: 20, scope: !87, atomGroup: 7, atomRank: 1)
!93 = !DILocation(line: 10, column: 12, scope: !87, atomGroup: 8, atomRank: 1)
!94 = !DILocation(line: 12, column: 1, scope: !78, atomGroup: 9, atomRank: 2)
!95 = !DILocation(line: 12, column: 1, scope: !78, atomGroup: 9, atomRank: 1)
