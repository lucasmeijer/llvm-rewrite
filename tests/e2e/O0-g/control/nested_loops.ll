; @source: tests/e2e/src/control/nested_loops.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/nested_loops.c'
source_filename = "tests/e2e/src/control/nested_loops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !26, !DIExpression(), !28)
  store i64 0, ptr %2, align 8, !dbg !28
    #dbg_declare(ptr %3, !29, !DIExpression(), !31)
  store i32 0, ptr %3, align 4, !dbg !31
  br label %7, !dbg !32

7:                                                ; preds = %37, %0
  %8 = load i32, ptr %3, align 4, !dbg !33
  %9 = icmp slt i32 %8, 20, !dbg !35
  br i1 %9, label %10, label %40, !dbg !36

10:                                               ; preds = %7
    #dbg_declare(ptr %4, !37, !DIExpression(), !39)
  %11 = load i32, ptr %3, align 4, !dbg !40
  store i32 %11, ptr %4, align 4, !dbg !39
  br label %12, !dbg !41

12:                                               ; preds = %33, %10
  %13 = load i32, ptr %4, align 4, !dbg !42
  %14 = icmp slt i32 %13, 20, !dbg !44
  br i1 %14, label %15, label %36, !dbg !45

15:                                               ; preds = %12
    #dbg_declare(ptr %5, !46, !DIExpression(), !48)
  store i32 0, ptr %5, align 4, !dbg !48
  br label %16, !dbg !49

16:                                               ; preds = %29, %15
  %17 = load i32, ptr %5, align 4, !dbg !50
  %18 = load i32, ptr %4, align 4, !dbg !52
  %19 = icmp slt i32 %17, %18, !dbg !53
  br i1 %19, label %20, label %32, !dbg !54

20:                                               ; preds = %16
  %21 = load i32, ptr %3, align 4, !dbg !55
  %22 = load i32, ptr %4, align 4, !dbg !56
  %23 = mul nsw i32 %21, %22, !dbg !57
  %24 = load i32, ptr %5, align 4, !dbg !58
  %25 = sub nsw i32 %23, %24, !dbg !59
  %26 = sext i32 %25 to i64, !dbg !55
  %27 = load i64, ptr %2, align 8, !dbg !60
  %28 = add nsw i64 %27, %26, !dbg !60
  store i64 %28, ptr %2, align 8, !dbg !60
  br label %29, !dbg !61

29:                                               ; preds = %20
  %30 = load i32, ptr %5, align 4, !dbg !62
  %31 = add nsw i32 %30, 2, !dbg !62
  store i32 %31, ptr %5, align 4, !dbg !62
  br label %16, !dbg !63, !llvm.loop !64

32:                                               ; preds = %16
  br label %33, !dbg !65

33:                                               ; preds = %32
  %34 = load i32, ptr %4, align 4, !dbg !67
  %35 = add nsw i32 %34, 1, !dbg !67
  store i32 %35, ptr %4, align 4, !dbg !67
  br label %12, !dbg !68, !llvm.loop !69

36:                                               ; preds = %12
  br label %37, !dbg !70

37:                                               ; preds = %36
  %38 = load i32, ptr %3, align 4, !dbg !71
  %39 = add nsw i32 %38, 1, !dbg !71
  store i32 %39, ptr %3, align 4, !dbg !71
  br label %7, !dbg !72, !llvm.loop !73

40:                                               ; preds = %7
  %41 = load i64, ptr %2, align 8, !dbg !75
  %42 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %41), !dbg !76
    #dbg_declare(ptr %6, !77, !DIExpression(), !78)
  store i32 0, ptr %6, align 4, !dbg !78
  br label %43, !dbg !79

43:                                               ; preds = %46, %40
  %44 = load i32, ptr %6, align 4, !dbg !80
  %45 = add nsw i32 %44, 3, !dbg !80
  store i32 %45, ptr %6, align 4, !dbg !80
  br label %46, !dbg !82

46:                                               ; preds = %43
  %47 = load i32, ptr %6, align 4, !dbg !83
  %48 = icmp slt i32 %47, 100, !dbg !84
  br i1 %48, label %43, label %49, !dbg !82, !llvm.loop !85

49:                                               ; preds = %46
  %50 = load i32, ptr %6, align 4, !dbg !87
  %51 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %50), !dbg !88
  ret i32 0, !dbg !89
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/nested_loops.c", directory: ".", checksumkind: CSK_MD5, checksum: "984a0b20e02e702a9ca867613bc790fd")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 4)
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
!26 = !DILocalVariable(name: "total", scope: !21, file: !2, line: 3, type: !27)
!27 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!28 = !DILocation(line: 3, column: 8, scope: !21)
!29 = !DILocalVariable(name: "i", scope: !30, file: !2, line: 4, type: !24)
!30 = distinct !DILexicalBlock(scope: !21, file: !2, line: 4, column: 3)
!31 = !DILocation(line: 4, column: 12, scope: !30)
!32 = !DILocation(line: 4, column: 8, scope: !30)
!33 = !DILocation(line: 4, column: 19, scope: !34)
!34 = distinct !DILexicalBlock(scope: !30, file: !2, line: 4, column: 3)
!35 = !DILocation(line: 4, column: 21, scope: !34)
!36 = !DILocation(line: 4, column: 3, scope: !30)
!37 = !DILocalVariable(name: "j", scope: !38, file: !2, line: 5, type: !24)
!38 = distinct !DILexicalBlock(scope: !34, file: !2, line: 5, column: 5)
!39 = !DILocation(line: 5, column: 14, scope: !38)
!40 = !DILocation(line: 5, column: 18, scope: !38)
!41 = !DILocation(line: 5, column: 10, scope: !38)
!42 = !DILocation(line: 5, column: 21, scope: !43)
!43 = distinct !DILexicalBlock(scope: !38, file: !2, line: 5, column: 5)
!44 = !DILocation(line: 5, column: 23, scope: !43)
!45 = !DILocation(line: 5, column: 5, scope: !38)
!46 = !DILocalVariable(name: "k", scope: !47, file: !2, line: 6, type: !24)
!47 = distinct !DILexicalBlock(scope: !43, file: !2, line: 6, column: 7)
!48 = !DILocation(line: 6, column: 16, scope: !47)
!49 = !DILocation(line: 6, column: 12, scope: !47)
!50 = !DILocation(line: 6, column: 23, scope: !51)
!51 = distinct !DILexicalBlock(scope: !47, file: !2, line: 6, column: 7)
!52 = !DILocation(line: 6, column: 27, scope: !51)
!53 = !DILocation(line: 6, column: 25, scope: !51)
!54 = !DILocation(line: 6, column: 7, scope: !47)
!55 = !DILocation(line: 7, column: 18, scope: !51)
!56 = !DILocation(line: 7, column: 22, scope: !51)
!57 = !DILocation(line: 7, column: 20, scope: !51)
!58 = !DILocation(line: 7, column: 26, scope: !51)
!59 = !DILocation(line: 7, column: 24, scope: !51)
!60 = !DILocation(line: 7, column: 15, scope: !51)
!61 = !DILocation(line: 7, column: 9, scope: !51)
!62 = !DILocation(line: 6, column: 32, scope: !51)
!63 = !DILocation(line: 6, column: 7, scope: !51)
!64 = distinct !{!64, !54, !65, !66}
!65 = !DILocation(line: 7, column: 26, scope: !47)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 5, column: 30, scope: !43)
!68 = !DILocation(line: 5, column: 5, scope: !43)
!69 = distinct !{!69, !45, !70, !66}
!70 = !DILocation(line: 7, column: 26, scope: !38)
!71 = !DILocation(line: 4, column: 28, scope: !34)
!72 = !DILocation(line: 4, column: 3, scope: !34)
!73 = distinct !{!73, !36, !74, !66}
!74 = !DILocation(line: 7, column: 26, scope: !30)
!75 = !DILocation(line: 8, column: 19, scope: !21)
!76 = !DILocation(line: 8, column: 3, scope: !21)
!77 = !DILocalVariable(name: "d", scope: !21, file: !2, line: 9, type: !24)
!78 = !DILocation(line: 9, column: 7, scope: !21)
!79 = !DILocation(line: 10, column: 3, scope: !21)
!80 = !DILocation(line: 10, column: 10, scope: !81)
!81 = distinct !DILexicalBlock(scope: !21, file: !2, line: 10, column: 6)
!82 = !DILocation(line: 10, column: 16, scope: !81)
!83 = !DILocation(line: 10, column: 25, scope: !21)
!84 = !DILocation(line: 10, column: 27, scope: !21)
!85 = distinct !{!85, !79, !86, !66}
!86 = !DILocation(line: 10, column: 32, scope: !21)
!87 = !DILocation(line: 11, column: 18, scope: !21)
!88 = !DILocation(line: 11, column: 3, scope: !21)
!89 = !DILocation(line: 12, column: 3, scope: !21)
