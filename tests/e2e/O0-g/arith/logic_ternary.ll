; @source: tests/e2e/src/arith/logic_ternary.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/logic_ternary.c'
source_filename = "tests/e2e/src/arith/logic_ternary.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !22)
  store i32 0, ptr %2, align 4, !dbg !22
    #dbg_declare(ptr %3, !23, !DIExpression(), !25)
  store i32 -5, ptr %3, align 4, !dbg !25
  br label %7, !dbg !26

7:                                                ; preds = %50, %0
  %8 = load i32, ptr %3, align 4, !dbg !27
  %9 = icmp sle i32 %8, 5, !dbg !29
  br i1 %9, label %10, label %53, !dbg !30

10:                                               ; preds = %7
    #dbg_declare(ptr %4, !31, !DIExpression(), !33)
  %11 = load i32, ptr %3, align 4, !dbg !34
  %12 = icmp sgt i32 %11, 0, !dbg !35
  br i1 %12, label %13, label %17, !dbg !36

13:                                               ; preds = %10
  %14 = load i32, ptr %3, align 4, !dbg !37
  %15 = srem i32 %14, 2, !dbg !38
  %16 = icmp eq i32 %15, 0, !dbg !39
  br label %17

17:                                               ; preds = %13, %10
  %18 = phi i1 [ false, %10 ], [ %16, %13 ], !dbg !40
  %19 = zext i1 %18 to i32, !dbg !36
  store i32 %19, ptr %4, align 4, !dbg !33
    #dbg_declare(ptr %5, !41, !DIExpression(), !42)
  %20 = load i32, ptr %3, align 4, !dbg !43
  %21 = icmp slt i32 %20, -2, !dbg !44
  br i1 %21, label %25, label %22, !dbg !45

22:                                               ; preds = %17
  %23 = load i32, ptr %3, align 4, !dbg !46
  %24 = icmp eq i32 %23, 3, !dbg !47
  br label %25, !dbg !45

25:                                               ; preds = %22, %17
  %26 = phi i1 [ true, %17 ], [ %24, %22 ]
  %27 = zext i1 %26 to i32, !dbg !45
  store i32 %27, ptr %5, align 4, !dbg !42
    #dbg_declare(ptr %6, !48, !DIExpression(), !49)
  %28 = load i32, ptr %3, align 4, !dbg !50
  %29 = icmp ne i32 %28, 0, !dbg !51
  %30 = xor i1 %29, true, !dbg !51
  %31 = zext i1 %30 to i32, !dbg !51
  store i32 %31, ptr %6, align 4, !dbg !49
  %32 = load i32, ptr %4, align 4, !dbg !52
  %33 = mul nsw i32 %32, 100, !dbg !53
  %34 = load i32, ptr %5, align 4, !dbg !54
  %35 = mul nsw i32 %34, 10, !dbg !55
  %36 = add nsw i32 %33, %35, !dbg !56
  %37 = load i32, ptr %6, align 4, !dbg !57
  %38 = add nsw i32 %36, %37, !dbg !58
  %39 = load i32, ptr %3, align 4, !dbg !59
  %40 = call i32 @pick(i32 noundef %39, i32 noundef 2), !dbg !60
  %41 = add nsw i32 %38, %40, !dbg !61
  %42 = load i32, ptr %2, align 4, !dbg !62
  %43 = add nsw i32 %42, %41, !dbg !62
  store i32 %43, ptr %2, align 4, !dbg !62
  %44 = load i32, ptr %4, align 4, !dbg !63
  %45 = load i32, ptr %5, align 4, !dbg !64
  %46 = load i32, ptr %6, align 4, !dbg !65
  %47 = load i32, ptr %3, align 4, !dbg !66
  %48 = call i32 @pick(i32 noundef %47, i32 noundef 2), !dbg !67
  %49 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %44, i32 noundef %45, i32 noundef %46, i32 noundef %48), !dbg !68
  br label %50, !dbg !69

50:                                               ; preds = %25
  %51 = load i32, ptr %3, align 4, !dbg !70
  %52 = add nsw i32 %51, 1, !dbg !70
  store i32 %52, ptr %3, align 4, !dbg !70
  br label %7, !dbg !71, !llvm.loop !72

53:                                               ; preds = %7
  %54 = load i32, ptr %2, align 4, !dbg !75
  %55 = and i32 %54, 127, !dbg !76
  ret i32 %55, !dbg !77
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @pick(i32 noundef %0, i32 noundef %1) #0 !dbg !78 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !81, !DIExpression(), !82)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !83, !DIExpression(), !84)
  %5 = load i32, ptr %3, align 4, !dbg !85
  %6 = load i32, ptr %4, align 4, !dbg !86
  %7 = icmp sgt i32 %5, %6, !dbg !87
  br i1 %7, label %8, label %12, !dbg !85

8:                                                ; preds = %2
  %9 = load i32, ptr %3, align 4, !dbg !88
  %10 = load i32, ptr %4, align 4, !dbg !89
  %11 = sub nsw i32 %9, %10, !dbg !90
  br label %16, !dbg !85

12:                                               ; preds = %2
  %13 = load i32, ptr %4, align 4, !dbg !91
  %14 = load i32, ptr %3, align 4, !dbg !92
  %15 = sub nsw i32 %13, %14, !dbg !93
  br label %16, !dbg !85

16:                                               ; preds = %12, %8
  %17 = phi i32 [ %11, %8 ], [ %15, %12 ], !dbg !85
  ret i32 %17, !dbg !94
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/logic_ternary.c", directory: ".", checksumkind: CSK_MD5, checksum: "e7c96fc3e078868d551ac30f1c985ac2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "t", scope: !16, file: !2, line: 4, type: !19)
!22 = !DILocation(line: 4, column: 7, scope: !16)
!23 = !DILocalVariable(name: "i", scope: !24, file: !2, line: 5, type: !19)
!24 = distinct !DILexicalBlock(scope: !16, file: !2, line: 5, column: 3)
!25 = !DILocation(line: 5, column: 12, scope: !24)
!26 = !DILocation(line: 5, column: 8, scope: !24)
!27 = !DILocation(line: 5, column: 20, scope: !28)
!28 = distinct !DILexicalBlock(scope: !24, file: !2, line: 5, column: 3)
!29 = !DILocation(line: 5, column: 22, scope: !28)
!30 = !DILocation(line: 5, column: 3, scope: !24)
!31 = !DILocalVariable(name: "x", scope: !32, file: !2, line: 6, type: !19)
!32 = distinct !DILexicalBlock(scope: !28, file: !2, line: 5, column: 33)
!33 = !DILocation(line: 6, column: 9, scope: !32)
!34 = !DILocation(line: 6, column: 14, scope: !32)
!35 = !DILocation(line: 6, column: 16, scope: !32)
!36 = !DILocation(line: 6, column: 21, scope: !32)
!37 = !DILocation(line: 6, column: 25, scope: !32)
!38 = !DILocation(line: 6, column: 27, scope: !32)
!39 = !DILocation(line: 6, column: 31, scope: !32)
!40 = !DILocation(line: 0, scope: !32)
!41 = !DILocalVariable(name: "y", scope: !32, file: !2, line: 7, type: !19)
!42 = !DILocation(line: 7, column: 9, scope: !32)
!43 = !DILocation(line: 7, column: 14, scope: !32)
!44 = !DILocation(line: 7, column: 16, scope: !32)
!45 = !DILocation(line: 7, column: 22, scope: !32)
!46 = !DILocation(line: 7, column: 26, scope: !32)
!47 = !DILocation(line: 7, column: 28, scope: !32)
!48 = !DILocalVariable(name: "z", scope: !32, file: !2, line: 8, type: !19)
!49 = !DILocation(line: 8, column: 9, scope: !32)
!50 = !DILocation(line: 8, column: 14, scope: !32)
!51 = !DILocation(line: 8, column: 13, scope: !32)
!52 = !DILocation(line: 9, column: 10, scope: !32)
!53 = !DILocation(line: 9, column: 12, scope: !32)
!54 = !DILocation(line: 9, column: 20, scope: !32)
!55 = !DILocation(line: 9, column: 22, scope: !32)
!56 = !DILocation(line: 9, column: 18, scope: !32)
!57 = !DILocation(line: 9, column: 29, scope: !32)
!58 = !DILocation(line: 9, column: 27, scope: !32)
!59 = !DILocation(line: 9, column: 38, scope: !32)
!60 = !DILocation(line: 9, column: 33, scope: !32)
!61 = !DILocation(line: 9, column: 31, scope: !32)
!62 = !DILocation(line: 9, column: 7, scope: !32)
!63 = !DILocation(line: 10, column: 29, scope: !32)
!64 = !DILocation(line: 10, column: 32, scope: !32)
!65 = !DILocation(line: 10, column: 35, scope: !32)
!66 = !DILocation(line: 10, column: 43, scope: !32)
!67 = !DILocation(line: 10, column: 38, scope: !32)
!68 = !DILocation(line: 10, column: 5, scope: !32)
!69 = !DILocation(line: 11, column: 3, scope: !32)
!70 = !DILocation(line: 5, column: 29, scope: !28)
!71 = !DILocation(line: 5, column: 3, scope: !28)
!72 = distinct !{!72, !30, !73, !74}
!73 = !DILocation(line: 11, column: 3, scope: !24)
!74 = !{!"llvm.loop.mustprogress"}
!75 = !DILocation(line: 12, column: 10, scope: !16)
!76 = !DILocation(line: 12, column: 12, scope: !16)
!77 = !DILocation(line: 12, column: 3, scope: !16)
!78 = distinct !DISubprogram(name: "pick", scope: !2, file: !2, line: 2, type: !79, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!79 = !DISubroutineType(types: !80)
!80 = !{!19, !19, !19}
!81 = !DILocalVariable(name: "a", arg: 1, scope: !78, file: !2, line: 2, type: !19)
!82 = !DILocation(line: 2, column: 21, scope: !78)
!83 = !DILocalVariable(name: "b", arg: 2, scope: !78, file: !2, line: 2, type: !19)
!84 = !DILocation(line: 2, column: 28, scope: !78)
!85 = !DILocation(line: 2, column: 40, scope: !78)
!86 = !DILocation(line: 2, column: 44, scope: !78)
!87 = !DILocation(line: 2, column: 42, scope: !78)
!88 = !DILocation(line: 2, column: 48, scope: !78)
!89 = !DILocation(line: 2, column: 52, scope: !78)
!90 = !DILocation(line: 2, column: 50, scope: !78)
!91 = !DILocation(line: 2, column: 56, scope: !78)
!92 = !DILocation(line: 2, column: 60, scope: !78)
!93 = !DILocation(line: 2, column: 58, scope: !78)
!94 = !DILocation(line: 2, column: 33, scope: !78)
