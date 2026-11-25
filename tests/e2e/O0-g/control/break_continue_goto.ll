; @source: tests/e2e/src/control/break_continue_goto.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/break_continue_goto.c'
source_filename = "tests/e2e/src/control/break_continue_goto.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !26, !DIExpression(), !27)
  store i32 0, ptr %2, align 4, !dbg !27
    #dbg_declare(ptr %3, !28, !DIExpression(), !30)
  store i32 0, ptr %3, align 4, !dbg !30
  br label %6, !dbg !31

6:                                                ; preds = %22, %0
  %7 = load i32, ptr %3, align 4, !dbg !32
  %8 = icmp slt i32 %7, 100, !dbg !34
  br i1 %8, label %9, label %25, !dbg !35

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4, !dbg !36
  %11 = srem i32 %10, 3, !dbg !39
  %12 = icmp eq i32 %11, 0, !dbg !40
  br i1 %12, label %13, label %14, !dbg !40

13:                                               ; preds = %9
  br label %22, !dbg !41

14:                                               ; preds = %9
  %15 = load i32, ptr %3, align 4, !dbg !42
  %16 = icmp sgt i32 %15, 50, !dbg !44
  br i1 %16, label %17, label %18, !dbg !44

17:                                               ; preds = %14
  br label %25, !dbg !45

18:                                               ; preds = %14
  %19 = load i32, ptr %3, align 4, !dbg !46
  %20 = load i32, ptr %2, align 4, !dbg !47
  %21 = add nsw i32 %20, %19, !dbg !47
  store i32 %21, ptr %2, align 4, !dbg !47
  br label %22, !dbg !48

22:                                               ; preds = %18, %13
  %23 = load i32, ptr %3, align 4, !dbg !49
  %24 = add nsw i32 %23, 1, !dbg !49
  store i32 %24, ptr %3, align 4, !dbg !49
  br label %6, !dbg !50, !llvm.loop !51

25:                                               ; preds = %17, %6
  %26 = load i32, ptr %2, align 4, !dbg !54
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %26), !dbg !55
    #dbg_declare(ptr %4, !56, !DIExpression(), !57)
  store i32 0, ptr %4, align 4, !dbg !57
    #dbg_declare(ptr %5, !58, !DIExpression(), !59)
  store i32 0, ptr %4, align 4, !dbg !60
  br label %28, !dbg !62

28:                                               ; preds = %46, %25
  %29 = load i32, ptr %4, align 4, !dbg !63
  %30 = icmp slt i32 %29, 10, !dbg !65
  br i1 %30, label %31, label %49, !dbg !66

31:                                               ; preds = %28
  store i32 0, ptr %5, align 4, !dbg !67
  br label %32, !dbg !69

32:                                               ; preds = %42, %31
  %33 = load i32, ptr %5, align 4, !dbg !70
  %34 = icmp slt i32 %33, 10, !dbg !72
  br i1 %34, label %35, label %45, !dbg !73

35:                                               ; preds = %32
  %36 = load i32, ptr %4, align 4, !dbg !74
  %37 = load i32, ptr %5, align 4, !dbg !76
  %38 = mul nsw i32 %36, %37, !dbg !77
  %39 = icmp eq i32 %38, 42, !dbg !78
  br i1 %39, label %40, label %41, !dbg !78

40:                                               ; preds = %35
  br label %50, !dbg !79

41:                                               ; preds = %35
  br label %42, !dbg !80

42:                                               ; preds = %41
  %43 = load i32, ptr %5, align 4, !dbg !81
  %44 = add nsw i32 %43, 1, !dbg !81
  store i32 %44, ptr %5, align 4, !dbg !81
  br label %32, !dbg !82, !llvm.loop !83

45:                                               ; preds = %32
  br label %46, !dbg !84

46:                                               ; preds = %45
  %47 = load i32, ptr %4, align 4, !dbg !85
  %48 = add nsw i32 %47, 1, !dbg !85
  store i32 %48, ptr %4, align 4, !dbg !85
  br label %28, !dbg !86, !llvm.loop !87

49:                                               ; preds = %28
  store i32 1, ptr %1, align 4, !dbg !89
  br label %54, !dbg !89

50:                                               ; preds = %40
    #dbg_label(!90, !91)
  %51 = load i32, ptr %4, align 4, !dbg !92
  %52 = load i32, ptr %5, align 4, !dbg !93
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %51, i32 noundef %52), !dbg !94
  store i32 0, ptr %1, align 4, !dbg !95
  br label %54, !dbg !95

54:                                               ; preds = %50, %49
  %55 = load i32, ptr %1, align 4, !dbg !96
  ret i32 %55, !dbg !96
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/break_continue_goto.c", directory: ".", checksumkind: CSK_MD5, checksum: "eff56db19803eea6b2b20b8367c088e1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 7)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !22, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{}
!26 = !DILocalVariable(name: "s", scope: !21, file: !2, line: 3, type: !24)
!27 = !DILocation(line: 3, column: 7, scope: !21)
!28 = !DILocalVariable(name: "i", scope: !29, file: !2, line: 4, type: !24)
!29 = distinct !DILexicalBlock(scope: !21, file: !2, line: 4, column: 3)
!30 = !DILocation(line: 4, column: 12, scope: !29)
!31 = !DILocation(line: 4, column: 8, scope: !29)
!32 = !DILocation(line: 4, column: 19, scope: !33)
!33 = distinct !DILexicalBlock(scope: !29, file: !2, line: 4, column: 3)
!34 = !DILocation(line: 4, column: 21, scope: !33)
!35 = !DILocation(line: 4, column: 3, scope: !29)
!36 = !DILocation(line: 5, column: 9, scope: !37)
!37 = distinct !DILexicalBlock(scope: !38, file: !2, line: 5, column: 9)
!38 = distinct !DILexicalBlock(scope: !33, file: !2, line: 4, column: 33)
!39 = !DILocation(line: 5, column: 11, scope: !37)
!40 = !DILocation(line: 5, column: 15, scope: !37)
!41 = !DILocation(line: 5, column: 21, scope: !37)
!42 = !DILocation(line: 6, column: 9, scope: !43)
!43 = distinct !DILexicalBlock(scope: !38, file: !2, line: 6, column: 9)
!44 = !DILocation(line: 6, column: 11, scope: !43)
!45 = !DILocation(line: 6, column: 17, scope: !43)
!46 = !DILocation(line: 7, column: 10, scope: !38)
!47 = !DILocation(line: 7, column: 7, scope: !38)
!48 = !DILocation(line: 8, column: 3, scope: !38)
!49 = !DILocation(line: 4, column: 29, scope: !33)
!50 = !DILocation(line: 4, column: 3, scope: !33)
!51 = distinct !{!51, !35, !52, !53}
!52 = !DILocation(line: 8, column: 3, scope: !29)
!53 = !{!"llvm.loop.mustprogress"}
!54 = !DILocation(line: 9, column: 18, scope: !21)
!55 = !DILocation(line: 9, column: 3, scope: !21)
!56 = !DILocalVariable(name: "i", scope: !21, file: !2, line: 10, type: !24)
!57 = !DILocation(line: 10, column: 7, scope: !21)
!58 = !DILocalVariable(name: "j", scope: !21, file: !2, line: 10, type: !24)
!59 = !DILocation(line: 10, column: 14, scope: !21)
!60 = !DILocation(line: 11, column: 10, scope: !61)
!61 = distinct !DILexicalBlock(scope: !21, file: !2, line: 11, column: 3)
!62 = !DILocation(line: 11, column: 8, scope: !61)
!63 = !DILocation(line: 11, column: 15, scope: !64)
!64 = distinct !DILexicalBlock(scope: !61, file: !2, line: 11, column: 3)
!65 = !DILocation(line: 11, column: 17, scope: !64)
!66 = !DILocation(line: 11, column: 3, scope: !61)
!67 = !DILocation(line: 12, column: 12, scope: !68)
!68 = distinct !DILexicalBlock(scope: !64, file: !2, line: 12, column: 5)
!69 = !DILocation(line: 12, column: 10, scope: !68)
!70 = !DILocation(line: 12, column: 17, scope: !71)
!71 = distinct !DILexicalBlock(scope: !68, file: !2, line: 12, column: 5)
!72 = !DILocation(line: 12, column: 19, scope: !71)
!73 = !DILocation(line: 12, column: 5, scope: !68)
!74 = !DILocation(line: 13, column: 11, scope: !75)
!75 = distinct !DILexicalBlock(scope: !71, file: !2, line: 13, column: 11)
!76 = !DILocation(line: 13, column: 15, scope: !75)
!77 = !DILocation(line: 13, column: 13, scope: !75)
!78 = !DILocation(line: 13, column: 17, scope: !75)
!79 = !DILocation(line: 13, column: 24, scope: !75)
!80 = !DILocation(line: 13, column: 20, scope: !75)
!81 = !DILocation(line: 12, column: 26, scope: !71)
!82 = !DILocation(line: 12, column: 5, scope: !71)
!83 = distinct !{!83, !73, !84, !53}
!84 = !DILocation(line: 13, column: 29, scope: !68)
!85 = !DILocation(line: 11, column: 24, scope: !64)
!86 = !DILocation(line: 11, column: 3, scope: !64)
!87 = distinct !{!87, !66, !88, !53}
!88 = !DILocation(line: 13, column: 29, scope: !61)
!89 = !DILocation(line: 14, column: 3, scope: !21)
!90 = !DILabel(scope: !21, name: "found", file: !2, line: 15, column: 1)
!91 = !DILocation(line: 15, column: 1, scope: !21)
!92 = !DILocation(line: 16, column: 21, scope: !21)
!93 = !DILocation(line: 16, column: 24, scope: !21)
!94 = !DILocation(line: 16, column: 3, scope: !21)
!95 = !DILocation(line: 17, column: 3, scope: !21)
!96 = !DILocation(line: 18, column: 1, scope: !21)
