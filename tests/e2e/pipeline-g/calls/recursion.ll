; @source: tests/e2e/src/calls/recursion.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/recursion.c'
source_filename = "tests/e2e/src/calls/recursion.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"%d %d %d %llu\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @fib(i32 noundef 24), !dbg !24
  %3 = call i32 @is_even(i32 noundef 101), !dbg !25
  %4 = call i32 @is_odd(i32 noundef 77), !dbg !26
  %5 = call i64 @fact(i32 noundef 20), !dbg !27
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2, i32 noundef %3, i32 noundef %4, i64 noundef %5), !dbg !28
  ret i32 0, !dbg !29
}

declare !dbg !30 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define internal i32 @fib(i32 noundef %0) #0 !dbg !37 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !42
    #dbg_declare(ptr %2, !41, !DIExpression(), !43)
  %3 = load i32, ptr %2, align 4, !dbg !44, !tbaa !42
  %4 = icmp slt i32 %3, 2, !dbg !45
  br i1 %4, label %5, label %7, !dbg !46

5:                                                ; preds = %1
  %6 = load i32, ptr %2, align 4, !dbg !47, !tbaa !42
  br label %15, !dbg !44

7:                                                ; preds = %1
  %8 = load i32, ptr %2, align 4, !dbg !48, !tbaa !42
  %9 = sub nsw i32 %8, 1, !dbg !49
  %10 = call i32 @fib(i32 noundef %9), !dbg !50
  %11 = load i32, ptr %2, align 4, !dbg !51, !tbaa !42
  %12 = sub nsw i32 %11, 2, !dbg !52
  %13 = call i32 @fib(i32 noundef %12), !dbg !53
  %14 = add nsw i32 %10, %13, !dbg !54
  br label %15, !dbg !44

15:                                               ; preds = %7, %5
  %16 = phi i32 [ %6, %5 ], [ %14, %7 ], !dbg !55
  ret i32 %16, !dbg !56
}

; Function Attrs: nounwind uwtable
define internal i32 @is_even(i32 noundef %0) #0 !dbg !57 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !42
    #dbg_declare(ptr %2, !59, !DIExpression(), !60)
  %3 = load i32, ptr %2, align 4, !dbg !61, !tbaa !42
  %4 = icmp eq i32 %3, 0, !dbg !62
  br i1 %4, label %5, label %6, !dbg !63

5:                                                ; preds = %1
  br label %10, !dbg !61

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !64, !tbaa !42
  %8 = sub nsw i32 %7, 1, !dbg !65
  %9 = call i32 @is_odd(i32 noundef %8), !dbg !66
  br label %10, !dbg !61

10:                                               ; preds = %6, %5
  %11 = phi i32 [ 1, %5 ], [ %9, %6 ], !dbg !67
  ret i32 %11, !dbg !68
}

; Function Attrs: nounwind uwtable
define internal i32 @is_odd(i32 noundef %0) #0 !dbg !69 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !42
    #dbg_declare(ptr %2, !71, !DIExpression(), !72)
  %3 = load i32, ptr %2, align 4, !dbg !73, !tbaa !42
  %4 = icmp eq i32 %3, 0, !dbg !74
  br i1 %4, label %5, label %6, !dbg !75

5:                                                ; preds = %1
  br label %10, !dbg !73

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !76, !tbaa !42
  %8 = sub nsw i32 %7, 1, !dbg !77
  %9 = call i32 @is_even(i32 noundef %8), !dbg !78
  br label %10, !dbg !73

10:                                               ; preds = %6, %5
  %11 = phi i32 [ 0, %5 ], [ %9, %6 ], !dbg !79
  ret i32 %11, !dbg !80
}

; Function Attrs: nounwind uwtable
define internal i64 @fact(i32 noundef %0) #0 !dbg !81 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !42
    #dbg_declare(ptr %2, !87, !DIExpression(), !88)
  %3 = load i32, ptr %2, align 4, !dbg !89, !tbaa !42
  %4 = icmp ne i32 %3, 0, !dbg !90
  br i1 %4, label %5, label %12, !dbg !91

5:                                                ; preds = %1
  %6 = load i32, ptr %2, align 4, !dbg !92, !tbaa !42
  %7 = zext i32 %6 to i64, !dbg !92
  %8 = load i32, ptr %2, align 4, !dbg !93, !tbaa !42
  %9 = sub i32 %8, 1, !dbg !94
  %10 = call i64 @fact(i32 noundef %9), !dbg !95
  %11 = mul i64 %7, %10, !dbg !96
  br label %13, !dbg !89

12:                                               ; preds = %1
  br label %13, !dbg !89

13:                                               ; preds = %12, %5
  %14 = phi i64 [ %11, %5 ], [ 1, %12 ], !dbg !97
  ret i64 %14, !dbg !98
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/recursion.c", directory: ".", checksumkind: CSK_MD5, checksum: "45e96f82ef34e88d0bf1b1c428aa760b")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !21, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DILocation(line: 8, column: 29, scope: !20)
!25 = !DILocation(line: 8, column: 38, scope: !20)
!26 = !DILocation(line: 8, column: 52, scope: !20)
!27 = !DILocation(line: 8, column: 64, scope: !20)
!28 = !DILocation(line: 8, column: 3, scope: !20)
!29 = !DILocation(line: 9, column: 3, scope: !20, atomGroup: 1, atomRank: 1)
!30 = !DISubprogram(name: "printf", scope: !31, file: !31, line: 370, type: !32, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!31 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!32 = !DISubroutineType(types: !33)
!33 = !{!23, !34, null}
!34 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !35)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!36 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!37 = distinct !DISubprogram(name: "fib", scope: !2, file: !2, line: 2, type: !38, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !40, keyInstructions: true)
!38 = !DISubroutineType(types: !39)
!39 = !{!23, !23}
!40 = !{!41}
!41 = !DILocalVariable(name: "n", arg: 1, scope: !37, file: !2, line: 2, type: !23)
!42 = !{!17, !17, i64 0}
!43 = !DILocation(line: 2, column: 20, scope: !37)
!44 = !DILocation(line: 2, column: 32, scope: !37)
!45 = !DILocation(line: 2, column: 34, scope: !37, atomGroup: 2, atomRank: 2)
!46 = !DILocation(line: 2, column: 32, scope: !37, atomGroup: 2, atomRank: 1)
!47 = !DILocation(line: 2, column: 40, scope: !37)
!48 = !DILocation(line: 2, column: 48, scope: !37)
!49 = !DILocation(line: 2, column: 50, scope: !37)
!50 = !DILocation(line: 2, column: 44, scope: !37)
!51 = !DILocation(line: 2, column: 61, scope: !37)
!52 = !DILocation(line: 2, column: 63, scope: !37)
!53 = !DILocation(line: 2, column: 57, scope: !37)
!54 = !DILocation(line: 2, column: 55, scope: !37)
!55 = !DILocation(line: 2, column: 32, scope: !37, atomGroup: 1, atomRank: 2)
!56 = !DILocation(line: 2, column: 25, scope: !37, atomGroup: 1, atomRank: 1)
!57 = distinct !DISubprogram(name: "is_even", scope: !2, file: !2, line: 5, type: !38, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !58, keyInstructions: true)
!58 = !{!59}
!59 = !DILocalVariable(name: "n", arg: 1, scope: !57, file: !2, line: 5, type: !23)
!60 = !DILocation(line: 5, column: 24, scope: !57)
!61 = !DILocation(line: 5, column: 36, scope: !57)
!62 = !DILocation(line: 5, column: 38, scope: !57, atomGroup: 2, atomRank: 2)
!63 = !DILocation(line: 5, column: 36, scope: !57, atomGroup: 2, atomRank: 1)
!64 = !DILocation(line: 5, column: 56, scope: !57)
!65 = !DILocation(line: 5, column: 58, scope: !57)
!66 = !DILocation(line: 5, column: 49, scope: !57)
!67 = !DILocation(line: 5, column: 36, scope: !57, atomGroup: 1, atomRank: 2)
!68 = !DILocation(line: 5, column: 29, scope: !57, atomGroup: 1, atomRank: 1)
!69 = distinct !DISubprogram(name: "is_odd", scope: !2, file: !2, line: 4, type: !38, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !70, keyInstructions: true)
!70 = !{!71}
!71 = !DILocalVariable(name: "n", arg: 1, scope: !69, file: !2, line: 4, type: !23)
!72 = !DILocation(line: 4, column: 23, scope: !69)
!73 = !DILocation(line: 4, column: 35, scope: !69)
!74 = !DILocation(line: 4, column: 37, scope: !69, atomGroup: 2, atomRank: 2)
!75 = !DILocation(line: 4, column: 35, scope: !69, atomGroup: 2, atomRank: 1)
!76 = !DILocation(line: 4, column: 56, scope: !69)
!77 = !DILocation(line: 4, column: 58, scope: !69)
!78 = !DILocation(line: 4, column: 48, scope: !69)
!79 = !DILocation(line: 4, column: 35, scope: !69, atomGroup: 1, atomRank: 2)
!80 = !DILocation(line: 4, column: 28, scope: !69, atomGroup: 1, atomRank: 1)
!81 = distinct !DISubprogram(name: "fact", scope: !2, file: !2, line: 6, type: !82, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !86, keyInstructions: true)
!82 = !DISubroutineType(types: !83)
!83 = !{!84, !85}
!84 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!85 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!86 = !{!87}
!87 = !DILocalVariable(name: "n", arg: 1, scope: !81, file: !2, line: 6, type: !85)
!88 = !DILocation(line: 6, column: 41, scope: !81)
!89 = !DILocation(line: 6, column: 53, scope: !81)
!90 = !DILocation(line: 6, column: 53, scope: !81, atomGroup: 2, atomRank: 2)
!91 = !DILocation(line: 6, column: 53, scope: !81, atomGroup: 2, atomRank: 1)
!92 = !DILocation(line: 6, column: 57, scope: !81)
!93 = !DILocation(line: 6, column: 66, scope: !81)
!94 = !DILocation(line: 6, column: 68, scope: !81)
!95 = !DILocation(line: 6, column: 61, scope: !81)
!96 = !DILocation(line: 6, column: 59, scope: !81)
!97 = !DILocation(line: 6, column: 53, scope: !81, atomGroup: 1, atomRank: 2)
!98 = !DILocation(line: 6, column: 46, scope: !81, atomGroup: 1, atomRank: 1)
