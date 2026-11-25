; @source: tests/e2e/src/control/switch_dense.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/switch_dense.c'
source_filename = "tests/e2e/src/control/switch_dense.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %s\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"zero\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"one\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [4 x i8] c"two\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [6 x i8] c"three\00", align 1, !dbg !19
@.str.5 = private unnamed_addr constant [5 x i8] c"four\00", align 1, !dbg !24
@.str.6 = private unnamed_addr constant [5 x i8] c"five\00", align 1, !dbg !26
@.str.7 = private unnamed_addr constant [4 x i8] c"six\00", align 1, !dbg !28
@.str.8 = private unnamed_addr constant [6 x i8] c"seven\00", align 1, !dbg !30
@.str.9 = private unnamed_addr constant [5 x i8] c"many\00", align 1, !dbg !32

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !47 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !54
    #dbg_declare(ptr %2, !52, !DIExpression(), !55)
  store i32 -1, ptr %2, align 4, !dbg !56, !tbaa !57
  br label %3, !dbg !54

3:                                                ; preds = %12, %0
  %4 = load i32, ptr %2, align 4, !dbg !58, !tbaa !57
  %5 = icmp slt i32 %4, 10, !dbg !60
  br i1 %5, label %7, label %6, !dbg !61

6:                                                ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !62
  br label %15

7:                                                ; preds = %3
  %8 = load i32, ptr %2, align 4, !dbg !63, !tbaa !57
  %9 = load i32, ptr %2, align 4, !dbg !64, !tbaa !57
  %10 = call ptr @name(i32 noundef %9), !dbg !65
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, ptr noundef %10), !dbg !66
  br label %12, !dbg !67

12:                                               ; preds = %7
  %13 = load i32, ptr %2, align 4, !dbg !68, !tbaa !57
  %14 = add nsw i32 %13, 1, !dbg !69
  store i32 %14, ptr %2, align 4, !dbg !70, !tbaa !57
  br label %3, !dbg !62, !llvm.loop !71

15:                                               ; preds = %6
  ret i32 0, !dbg !75
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !76 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal ptr @name(i32 noundef %0) #0 !dbg !83 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !57
    #dbg_declare(ptr %3, !87, !DIExpression(), !88)
  %4 = load i32, ptr %3, align 4, !dbg !89, !tbaa !57
  switch i32 %4, label %13 [
    i32 0, label %5
    i32 1, label %6
    i32 2, label %7
    i32 3, label %8
    i32 4, label %9
    i32 5, label %10
    i32 6, label %11
    i32 7, label %12
  ], !dbg !90

5:                                                ; preds = %1
  store ptr @.str.1, ptr %2, align 8, !dbg !91
  br label %14, !dbg !91

6:                                                ; preds = %1
  store ptr @.str.2, ptr %2, align 8, !dbg !93
  br label %14, !dbg !93

7:                                                ; preds = %1
  store ptr @.str.3, ptr %2, align 8, !dbg !94
  br label %14, !dbg !94

8:                                                ; preds = %1
  store ptr @.str.4, ptr %2, align 8, !dbg !95
  br label %14, !dbg !95

9:                                                ; preds = %1
  store ptr @.str.5, ptr %2, align 8, !dbg !96
  br label %14, !dbg !96

10:                                               ; preds = %1
  store ptr @.str.6, ptr %2, align 8, !dbg !97
  br label %14, !dbg !97

11:                                               ; preds = %1
  store ptr @.str.7, ptr %2, align 8, !dbg !98
  br label %14, !dbg !98

12:                                               ; preds = %1
  store ptr @.str.8, ptr %2, align 8, !dbg !99
  br label %14, !dbg !99

13:                                               ; preds = %1
  store ptr @.str.9, ptr %2, align 8, !dbg !100
  br label %14, !dbg !100

14:                                               ; preds = %13, %12, %11, %10, %9, %8, %7, %6, %5
  %15 = load ptr, ptr %2, align 8, !dbg !101
  ret ptr %15, !dbg !102
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!34}
!llvm.module.flags = !{!36, !37, !38, !39, !40}
!llvm.ident = !{!41}
!llvm.errno.tbaa = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/switch_dense.c", directory: ".", checksumkind: CSK_MD5, checksum: "0f61c14370f9a0731f81f6db93f750d2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 4)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !14, isLocal: true, isDefinition: true)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 6)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !9, isLocal: true, isDefinition: true)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !14, isLocal: true, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !21, isLocal: true, isDefinition: true)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !9, isLocal: true, isDefinition: true)
!34 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !35, splitDebugInlining: false, nameTableKind: None)
!35 = !{!0, !7, !12, !17, !19, !24, !26, !28, !30, !32}
!36 = !{i32 7, !"Dwarf Version", i32 5}
!37 = !{i32 2, !"Debug Info Version", i32 3}
!38 = !{i32 8, !"PIC Level", i32 2}
!39 = !{i32 7, !"PIE Level", i32 2}
!40 = !{i32 7, !"uwtable", i32 2}
!41 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!42 = !{!43, !44, i64 0}
!43 = !{!"__libc_errno", !44, i64 0}
!44 = !{!"int", !45, i64 0}
!45 = !{!"omnipotent char", !46, i64 0}
!46 = !{!"Simple C/C++ TBAA"}
!47 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !48, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !34, retainedNodes: !51, keyInstructions: true)
!48 = !DISubroutineType(types: !49)
!49 = !{!50}
!50 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!51 = !{!52}
!52 = !DILocalVariable(name: "i", scope: !53, file: !2, line: 16, type: !50)
!53 = distinct !DILexicalBlock(scope: !47, file: !2, line: 16, column: 3)
!54 = !DILocation(line: 16, column: 8, scope: !53)
!55 = !DILocation(line: 16, column: 12, scope: !53)
!56 = !DILocation(line: 16, column: 12, scope: !53, atomGroup: 1, atomRank: 1)
!57 = !{!44, !44, i64 0}
!58 = !DILocation(line: 16, column: 20, scope: !59)
!59 = distinct !DILexicalBlock(scope: !53, file: !2, line: 16, column: 3)
!60 = !DILocation(line: 16, column: 22, scope: !59, atomGroup: 2, atomRank: 1)
!61 = !DILocation(line: 16, column: 3, scope: !53, atomGroup: 3, atomRank: 1)
!62 = !DILocation(line: 16, column: 3, scope: !59)
!63 = !DILocation(line: 16, column: 51, scope: !59)
!64 = !DILocation(line: 16, column: 59, scope: !59)
!65 = !DILocation(line: 16, column: 54, scope: !59)
!66 = !DILocation(line: 16, column: 33, scope: !59)
!67 = !DILocation(line: 16, column: 33, scope: !59, atomGroup: 5, atomRank: 1)
!68 = !DILocation(line: 16, column: 29, scope: !59)
!69 = !DILocation(line: 16, column: 29, scope: !59, atomGroup: 4, atomRank: 2)
!70 = !DILocation(line: 16, column: 29, scope: !59, atomGroup: 4, atomRank: 1)
!71 = distinct !{!71, !72, !73, !74}
!72 = !DILocation(line: 16, column: 3, scope: !53)
!73 = !DILocation(line: 16, column: 61, scope: !53)
!74 = !{!"llvm.loop.mustprogress"}
!75 = !DILocation(line: 17, column: 3, scope: !47, atomGroup: 6, atomRank: 1)
!76 = !DISubprogram(name: "printf", scope: !77, file: !77, line: 370, type: !78, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!77 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!78 = !DISubroutineType(types: !79)
!79 = !{!50, !80, null}
!80 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !81)
!81 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !82, size: 64)
!82 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!83 = distinct !DISubprogram(name: "name", scope: !2, file: !2, line: 2, type: !84, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !34, retainedNodes: !86, keyInstructions: true)
!84 = !DISubroutineType(types: !85)
!85 = !{!81, !50}
!86 = !{!87}
!87 = !DILocalVariable(name: "d", arg: 1, scope: !83, file: !2, line: 2, type: !50)
!88 = !DILocation(line: 2, column: 29, scope: !83)
!89 = !DILocation(line: 3, column: 11, scope: !83, atomGroup: 1, atomRank: 2)
!90 = !DILocation(line: 3, column: 3, scope: !83, atomGroup: 1, atomRank: 1)
!91 = !DILocation(line: 4, column: 11, scope: !92, atomGroup: 2, atomRank: 1)
!92 = distinct !DILexicalBlock(scope: !83, file: !2, line: 3, column: 14)
!93 = !DILocation(line: 5, column: 11, scope: !92, atomGroup: 3, atomRank: 1)
!94 = !DILocation(line: 6, column: 11, scope: !92, atomGroup: 4, atomRank: 1)
!95 = !DILocation(line: 7, column: 11, scope: !92, atomGroup: 5, atomRank: 1)
!96 = !DILocation(line: 8, column: 11, scope: !92, atomGroup: 6, atomRank: 1)
!97 = !DILocation(line: 9, column: 11, scope: !92, atomGroup: 7, atomRank: 1)
!98 = !DILocation(line: 10, column: 11, scope: !92, atomGroup: 8, atomRank: 1)
!99 = !DILocation(line: 11, column: 11, scope: !92, atomGroup: 9, atomRank: 1)
!100 = !DILocation(line: 12, column: 12, scope: !92, atomGroup: 10, atomRank: 1)
!101 = !DILocation(line: 14, column: 1, scope: !83, atomGroup: 11, atomRank: 2)
!102 = !DILocation(line: 14, column: 1, scope: !83, atomGroup: 11, atomRank: 1)
