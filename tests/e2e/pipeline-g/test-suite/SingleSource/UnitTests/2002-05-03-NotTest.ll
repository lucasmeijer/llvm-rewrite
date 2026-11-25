; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [26 x i8] c"Bitwise Not: %d %d %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [32 x i8] c"Boolean Not: %d %d %d %d %d %d\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local void @testBitWiseNot(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !25 {
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %5, align 4, !tbaa !34
    #dbg_declare(ptr %5, !30, !DIExpression(), !35)
  store i32 %1, ptr %6, align 4, !tbaa !34
    #dbg_declare(ptr %6, !31, !DIExpression(), !36)
  store i32 %2, ptr %7, align 4, !tbaa !34
    #dbg_declare(ptr %7, !32, !DIExpression(), !37)
  store i32 %3, ptr %8, align 4, !tbaa !34
    #dbg_declare(ptr %8, !33, !DIExpression(), !38)
  %9 = load i32, ptr %5, align 4, !dbg !39, !tbaa !34
  %10 = xor i32 %9, -1, !dbg !40
  %11 = load i32, ptr %6, align 4, !dbg !41, !tbaa !34
  %12 = xor i32 %11, -1, !dbg !42
  %13 = load i32, ptr %7, align 4, !dbg !43, !tbaa !34
  %14 = xor i32 %13, -1, !dbg !44
  %15 = load i32, ptr %8, align 4, !dbg !45, !tbaa !34
  %16 = xor i32 %15, -1, !dbg !46
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10, i32 noundef %12, i32 noundef %14, i32 noundef %16), !dbg !47
  ret void, !dbg !48
}

declare !dbg !49 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local void @testBooleanNot(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !56 {
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %5, align 4, !tbaa !34
    #dbg_declare(ptr %5, !58, !DIExpression(), !62)
  store i32 %1, ptr %6, align 4, !tbaa !34
    #dbg_declare(ptr %6, !59, !DIExpression(), !63)
  store i32 %2, ptr %7, align 4, !tbaa !34
    #dbg_declare(ptr %7, !60, !DIExpression(), !64)
  store i32 %3, ptr %8, align 4, !tbaa !34
    #dbg_declare(ptr %8, !61, !DIExpression(), !65)
  %9 = load i32, ptr %5, align 4, !dbg !66, !tbaa !34
  %10 = icmp sgt i32 %9, 0, !dbg !67
  br i1 %10, label %11, label %14, !dbg !68

11:                                               ; preds = %4
  %12 = load i32, ptr %6, align 4, !dbg !69, !tbaa !34
  %13 = icmp sgt i32 %12, 0, !dbg !70
  br label %14

14:                                               ; preds = %11, %4
  %15 = phi i1 [ false, %4 ], [ %13, %11 ], !dbg !71
  %16 = xor i1 %15, true, !dbg !72
  %17 = zext i1 %16 to i32, !dbg !72
  %18 = load i32, ptr %5, align 4, !dbg !73, !tbaa !34
  %19 = icmp sgt i32 %18, 0, !dbg !74
  br i1 %19, label %20, label %23, !dbg !75

20:                                               ; preds = %14
  %21 = load i32, ptr %7, align 4, !dbg !76, !tbaa !34
  %22 = icmp sgt i32 %21, 0, !dbg !77
  br label %23

23:                                               ; preds = %20, %14
  %24 = phi i1 [ false, %14 ], [ %22, %20 ], !dbg !71
  %25 = xor i1 %24, true, !dbg !78
  %26 = zext i1 %25 to i32, !dbg !78
  %27 = load i32, ptr %5, align 4, !dbg !79, !tbaa !34
  %28 = icmp sgt i32 %27, 0, !dbg !80
  br i1 %28, label %29, label %32, !dbg !81

29:                                               ; preds = %23
  %30 = load i32, ptr %8, align 4, !dbg !82, !tbaa !34
  %31 = icmp sgt i32 %30, 0, !dbg !83
  br label %32

32:                                               ; preds = %29, %23
  %33 = phi i1 [ false, %23 ], [ %31, %29 ], !dbg !71
  %34 = xor i1 %33, true, !dbg !84
  %35 = zext i1 %34 to i32, !dbg !84
  %36 = load i32, ptr %6, align 4, !dbg !85, !tbaa !34
  %37 = icmp sgt i32 %36, 0, !dbg !86
  br i1 %37, label %38, label %41, !dbg !87

38:                                               ; preds = %32
  %39 = load i32, ptr %7, align 4, !dbg !88, !tbaa !34
  %40 = icmp sgt i32 %39, 0, !dbg !89
  br label %41

41:                                               ; preds = %38, %32
  %42 = phi i1 [ false, %32 ], [ %40, %38 ], !dbg !71
  %43 = xor i1 %42, true, !dbg !90
  %44 = zext i1 %43 to i32, !dbg !90
  %45 = load i32, ptr %6, align 4, !dbg !91, !tbaa !34
  %46 = icmp sgt i32 %45, 0, !dbg !92
  br i1 %46, label %47, label %50, !dbg !93

47:                                               ; preds = %41
  %48 = load i32, ptr %8, align 4, !dbg !94, !tbaa !34
  %49 = icmp sgt i32 %48, 0, !dbg !95
  br label %50

50:                                               ; preds = %47, %41
  %51 = phi i1 [ false, %41 ], [ %49, %47 ], !dbg !71
  %52 = xor i1 %51, true, !dbg !96
  %53 = zext i1 %52 to i32, !dbg !96
  %54 = load i32, ptr %7, align 4, !dbg !97, !tbaa !34
  %55 = icmp sgt i32 %54, 0, !dbg !98
  br i1 %55, label %56, label %59, !dbg !99

56:                                               ; preds = %50
  %57 = load i32, ptr %8, align 4, !dbg !100, !tbaa !34
  %58 = icmp sgt i32 %57, 0, !dbg !101
  br label %59

59:                                               ; preds = %56, %50
  %60 = phi i1 [ false, %50 ], [ %58, %56 ], !dbg !71
  %61 = xor i1 %60, true, !dbg !102
  %62 = zext i1 %61 to i32, !dbg !102
  %63 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %17, i32 noundef %26, i32 noundef %35, i32 noundef %44, i32 noundef %53, i32 noundef %62), !dbg !103
  ret void, !dbg !104
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !105 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @testBitWiseNot(i32 noundef 1, i32 noundef 2, i32 noundef -3, i32 noundef 5), !dbg !108
  call void @testBooleanNot(i32 noundef 1, i32 noundef 2, i32 noundef -3, i32 noundef 5), !dbg !109
  ret i32 0, !dbg !110
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "f0bcbe47b089532bd51bf3f417133283")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 208, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 26)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 256, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 32)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "testBitWiseNot", scope: !2, file: !2, line: 4, type: !26, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{null, !28, !28, !28, !28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !31, !32, !33}
!30 = !DILocalVariable(name: "A", arg: 1, scope: !25, file: !2, line: 4, type: !28)
!31 = !DILocalVariable(name: "B", arg: 2, scope: !25, file: !2, line: 4, type: !28)
!32 = !DILocalVariable(name: "C", arg: 3, scope: !25, file: !2, line: 4, type: !28)
!33 = !DILocalVariable(name: "D", arg: 4, scope: !25, file: !2, line: 4, type: !28)
!34 = !{!22, !22, i64 0}
!35 = !DILocation(line: 4, column: 25, scope: !25)
!36 = !DILocation(line: 4, column: 32, scope: !25)
!37 = !DILocation(line: 4, column: 39, scope: !25)
!38 = !DILocation(line: 4, column: 46, scope: !25)
!39 = !DILocation(line: 5, column: 41, scope: !25)
!40 = !DILocation(line: 5, column: 40, scope: !25)
!41 = !DILocation(line: 5, column: 45, scope: !25)
!42 = !DILocation(line: 5, column: 44, scope: !25)
!43 = !DILocation(line: 5, column: 49, scope: !25)
!44 = !DILocation(line: 5, column: 48, scope: !25)
!45 = !DILocation(line: 5, column: 53, scope: !25)
!46 = !DILocation(line: 5, column: 52, scope: !25)
!47 = !DILocation(line: 5, column: 3, scope: !25)
!48 = !DILocation(line: 6, column: 1, scope: !25, atomGroup: 1, atomRank: 1)
!49 = !DISubprogram(name: "printf", scope: !50, file: !50, line: 370, type: !51, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!50 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!51 = !DISubroutineType(types: !52)
!52 = !{!28, !53, null}
!53 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !54)
!54 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !55, size: 64)
!55 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!56 = distinct !DISubprogram(name: "testBooleanNot", scope: !2, file: !2, line: 8, type: !26, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !57, keyInstructions: true)
!57 = !{!58, !59, !60, !61}
!58 = !DILocalVariable(name: "A", arg: 1, scope: !56, file: !2, line: 8, type: !28)
!59 = !DILocalVariable(name: "B", arg: 2, scope: !56, file: !2, line: 8, type: !28)
!60 = !DILocalVariable(name: "C", arg: 3, scope: !56, file: !2, line: 8, type: !28)
!61 = !DILocalVariable(name: "D", arg: 4, scope: !56, file: !2, line: 8, type: !28)
!62 = !DILocation(line: 8, column: 25, scope: !56)
!63 = !DILocation(line: 8, column: 32, scope: !56)
!64 = !DILocation(line: 8, column: 39, scope: !56)
!65 = !DILocation(line: 8, column: 46, scope: !56)
!66 = !DILocation(line: 10, column: 12, scope: !56)
!67 = !DILocation(line: 10, column: 14, scope: !56, atomGroup: 1, atomRank: 2)
!68 = !DILocation(line: 10, column: 18, scope: !56, atomGroup: 1, atomRank: 1)
!69 = !DILocation(line: 10, column: 21, scope: !56)
!70 = !DILocation(line: 10, column: 23, scope: !56)
!71 = !DILocation(line: 0, scope: !56)
!72 = !DILocation(line: 10, column: 10, scope: !56)
!73 = !DILocation(line: 11, column: 12, scope: !56)
!74 = !DILocation(line: 11, column: 14, scope: !56, atomGroup: 2, atomRank: 2)
!75 = !DILocation(line: 11, column: 18, scope: !56, atomGroup: 2, atomRank: 1)
!76 = !DILocation(line: 11, column: 21, scope: !56)
!77 = !DILocation(line: 11, column: 23, scope: !56)
!78 = !DILocation(line: 11, column: 10, scope: !56)
!79 = !DILocation(line: 12, column: 12, scope: !56)
!80 = !DILocation(line: 12, column: 14, scope: !56, atomGroup: 3, atomRank: 2)
!81 = !DILocation(line: 12, column: 18, scope: !56, atomGroup: 3, atomRank: 1)
!82 = !DILocation(line: 12, column: 21, scope: !56)
!83 = !DILocation(line: 12, column: 23, scope: !56)
!84 = !DILocation(line: 12, column: 10, scope: !56)
!85 = !DILocation(line: 13, column: 12, scope: !56)
!86 = !DILocation(line: 13, column: 14, scope: !56, atomGroup: 4, atomRank: 2)
!87 = !DILocation(line: 13, column: 18, scope: !56, atomGroup: 4, atomRank: 1)
!88 = !DILocation(line: 13, column: 21, scope: !56)
!89 = !DILocation(line: 13, column: 23, scope: !56)
!90 = !DILocation(line: 13, column: 10, scope: !56)
!91 = !DILocation(line: 14, column: 12, scope: !56)
!92 = !DILocation(line: 14, column: 14, scope: !56, atomGroup: 5, atomRank: 2)
!93 = !DILocation(line: 14, column: 18, scope: !56, atomGroup: 5, atomRank: 1)
!94 = !DILocation(line: 14, column: 21, scope: !56)
!95 = !DILocation(line: 14, column: 23, scope: !56)
!96 = !DILocation(line: 14, column: 10, scope: !56)
!97 = !DILocation(line: 15, column: 12, scope: !56)
!98 = !DILocation(line: 15, column: 14, scope: !56, atomGroup: 6, atomRank: 2)
!99 = !DILocation(line: 15, column: 18, scope: !56, atomGroup: 6, atomRank: 1)
!100 = !DILocation(line: 15, column: 21, scope: !56)
!101 = !DILocation(line: 15, column: 23, scope: !56)
!102 = !DILocation(line: 15, column: 10, scope: !56)
!103 = !DILocation(line: 9, column: 3, scope: !56)
!104 = !DILocation(line: 17, column: 1, scope: !56, atomGroup: 7, atomRank: 1)
!105 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !106, scopeLine: 19, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!106 = !DISubroutineType(types: !107)
!107 = !{!28}
!108 = !DILocation(line: 20, column: 3, scope: !105)
!109 = !DILocation(line: 21, column: 3, scope: !105)
!110 = !DILocation(line: 22, column: 3, scope: !105, atomGroup: 1, atomRank: 1)
