; @source: tests/e2e/src/control/short_circuit.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/short_circuit.c'
source_filename = "tests/e2e/src/control/short_circuit.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0
@calls = internal global i32 0, align 4, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !19 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !23, !DIExpression(), !24)
  store i32 0, ptr %2, align 4, !dbg !24
    #dbg_declare(ptr %3, !25, !DIExpression(), !27)
  store i32 0, ptr %3, align 4, !dbg !27
  br label %7, !dbg !28

7:                                                ; preds = %52, %0
  %8 = load i32, ptr %3, align 4, !dbg !29
  %9 = icmp slt i32 %8, 8, !dbg !31
  br i1 %9, label %10, label %55, !dbg !32

10:                                               ; preds = %7
    #dbg_declare(ptr %4, !33, !DIExpression(), !35)
  %11 = load i32, ptr %3, align 4, !dbg !36
  %12 = and i32 %11, 1, !dbg !37
  store i32 %12, ptr %4, align 4, !dbg !35
    #dbg_declare(ptr %5, !38, !DIExpression(), !39)
  %13 = load i32, ptr %3, align 4, !dbg !40
  %14 = ashr i32 %13, 1, !dbg !41
  %15 = and i32 %14, 1, !dbg !42
  store i32 %15, ptr %5, align 4, !dbg !39
    #dbg_declare(ptr %6, !43, !DIExpression(), !44)
  %16 = load i32, ptr %3, align 4, !dbg !45
  %17 = ashr i32 %16, 2, !dbg !46
  %18 = and i32 %17, 1, !dbg !47
  store i32 %18, ptr %6, align 4, !dbg !44
  %19 = load i32, ptr %4, align 4, !dbg !48
  %20 = call i32 @t(i32 noundef %19), !dbg !49
  %21 = icmp ne i32 %20, 0, !dbg !49
  br i1 %21, label %22, label %26, !dbg !50

22:                                               ; preds = %10
  %23 = load i32, ptr %5, align 4, !dbg !51
  %24 = call i32 @t(i32 noundef %23), !dbg !52
  %25 = icmp ne i32 %24, 0, !dbg !52
  br i1 %25, label %30, label %26, !dbg !53

26:                                               ; preds = %22, %10
  %27 = load i32, ptr %6, align 4, !dbg !54
  %28 = call i32 @t(i32 noundef %27), !dbg !55
  %29 = icmp ne i32 %28, 0, !dbg !53
  br label %30, !dbg !53

30:                                               ; preds = %26, %22
  %31 = phi i1 [ true, %22 ], [ %29, %26 ]
  %32 = zext i1 %31 to i32, !dbg !53
  %33 = load i32, ptr %2, align 4, !dbg !56
  %34 = add nsw i32 %33, %32, !dbg !56
  store i32 %34, ptr %2, align 4, !dbg !56
  %35 = load i32, ptr %4, align 4, !dbg !57
  %36 = call i32 @t(i32 noundef %35), !dbg !58
  %37 = icmp ne i32 %36, 0, !dbg !58
  br i1 %37, label %42, label %38, !dbg !59

38:                                               ; preds = %30
  %39 = load i32, ptr %5, align 4, !dbg !60
  %40 = call i32 @t(i32 noundef %39), !dbg !61
  %41 = icmp ne i32 %40, 0, !dbg !61
  br i1 %41, label %42, label %47, !dbg !62

42:                                               ; preds = %38, %30
  %43 = load i32, ptr %6, align 4, !dbg !63
  %44 = call i32 @t(i32 noundef %43), !dbg !64
  %45 = icmp ne i32 %44, 0, !dbg !65
  %46 = xor i1 %45, true, !dbg !65
  br label %47

47:                                               ; preds = %42, %38
  %48 = phi i1 [ false, %38 ], [ %46, %42 ], !dbg !66
  %49 = zext i1 %48 to i32, !dbg !62
  %50 = load i32, ptr %2, align 4, !dbg !67
  %51 = add nsw i32 %50, %49, !dbg !67
  store i32 %51, ptr %2, align 4, !dbg !67
  br label %52, !dbg !68

52:                                               ; preds = %47
  %53 = load i32, ptr %3, align 4, !dbg !69
  %54 = add nsw i32 %53, 1, !dbg !69
  store i32 %54, ptr %3, align 4, !dbg !69
  br label %7, !dbg !70, !llvm.loop !71

55:                                               ; preds = %7
  %56 = load i32, ptr %2, align 4, !dbg !74
  %57 = load i32, ptr @calls, align 4, !dbg !75
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %56, i32 noundef %57), !dbg !76
  ret i32 0, !dbg !77
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @t(i32 noundef %0) #0 !dbg !78 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !81, !DIExpression(), !82)
  %3 = load i32, ptr @calls, align 4, !dbg !83
  %4 = add nsw i32 %3, 1, !dbg !83
  store i32 %4, ptr @calls, align 4, !dbg !83
  %5 = load i32, ptr %2, align 4, !dbg !84
  ret i32 %5, !dbg !85
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!12, !13, !14, !15, !16, !17}
!llvm.ident = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/short_circuit.c", directory: ".", checksumkind: CSK_MD5, checksum: "2b088035ed328747f7a4347ec67c88e1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "calls", scope: !9, file: !2, line: 2, type: !11, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
!10 = !{!0, !7}
!11 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{i32 7, !"frame-pointer", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 4, type: !20, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !22)
!20 = !DISubroutineType(types: !21)
!21 = !{!11}
!22 = !{}
!23 = !DILocalVariable(name: "r", scope: !19, file: !2, line: 5, type: !11)
!24 = !DILocation(line: 5, column: 7, scope: !19)
!25 = !DILocalVariable(name: "i", scope: !26, file: !2, line: 6, type: !11)
!26 = distinct !DILexicalBlock(scope: !19, file: !2, line: 6, column: 3)
!27 = !DILocation(line: 6, column: 12, scope: !26)
!28 = !DILocation(line: 6, column: 8, scope: !26)
!29 = !DILocation(line: 6, column: 19, scope: !30)
!30 = distinct !DILexicalBlock(scope: !26, file: !2, line: 6, column: 3)
!31 = !DILocation(line: 6, column: 21, scope: !30)
!32 = !DILocation(line: 6, column: 3, scope: !26)
!33 = !DILocalVariable(name: "a", scope: !34, file: !2, line: 7, type: !11)
!34 = distinct !DILexicalBlock(scope: !30, file: !2, line: 6, column: 31)
!35 = !DILocation(line: 7, column: 9, scope: !34)
!36 = !DILocation(line: 7, column: 13, scope: !34)
!37 = !DILocation(line: 7, column: 15, scope: !34)
!38 = !DILocalVariable(name: "b", scope: !34, file: !2, line: 7, type: !11)
!39 = !DILocation(line: 7, column: 20, scope: !34)
!40 = !DILocation(line: 7, column: 25, scope: !34)
!41 = !DILocation(line: 7, column: 27, scope: !34)
!42 = !DILocation(line: 7, column: 33, scope: !34)
!43 = !DILocalVariable(name: "c", scope: !34, file: !2, line: 7, type: !11)
!44 = !DILocation(line: 7, column: 38, scope: !34)
!45 = !DILocation(line: 7, column: 43, scope: !34)
!46 = !DILocation(line: 7, column: 45, scope: !34)
!47 = !DILocation(line: 7, column: 51, scope: !34)
!48 = !DILocation(line: 8, column: 13, scope: !34)
!49 = !DILocation(line: 8, column: 11, scope: !34)
!50 = !DILocation(line: 8, column: 16, scope: !34)
!51 = !DILocation(line: 8, column: 21, scope: !34)
!52 = !DILocation(line: 8, column: 19, scope: !34)
!53 = !DILocation(line: 8, column: 25, scope: !34)
!54 = !DILocation(line: 8, column: 30, scope: !34)
!55 = !DILocation(line: 8, column: 28, scope: !34)
!56 = !DILocation(line: 8, column: 7, scope: !34)
!57 = !DILocation(line: 9, column: 13, scope: !34)
!58 = !DILocation(line: 9, column: 11, scope: !34)
!59 = !DILocation(line: 9, column: 16, scope: !34)
!60 = !DILocation(line: 9, column: 21, scope: !34)
!61 = !DILocation(line: 9, column: 19, scope: !34)
!62 = !DILocation(line: 9, column: 25, scope: !34)
!63 = !DILocation(line: 9, column: 31, scope: !34)
!64 = !DILocation(line: 9, column: 29, scope: !34)
!65 = !DILocation(line: 9, column: 28, scope: !34)
!66 = !DILocation(line: 0, scope: !34)
!67 = !DILocation(line: 9, column: 7, scope: !34)
!68 = !DILocation(line: 10, column: 3, scope: !34)
!69 = !DILocation(line: 6, column: 27, scope: !30)
!70 = !DILocation(line: 6, column: 3, scope: !30)
!71 = distinct !{!71, !32, !72, !73}
!72 = !DILocation(line: 10, column: 3, scope: !26)
!73 = !{!"llvm.loop.mustprogress"}
!74 = !DILocation(line: 11, column: 21, scope: !19)
!75 = !DILocation(line: 11, column: 24, scope: !19)
!76 = !DILocation(line: 11, column: 3, scope: !19)
!77 = !DILocation(line: 12, column: 3, scope: !19)
!78 = distinct !DISubprogram(name: "t", scope: !2, file: !2, line: 3, type: !79, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !22)
!79 = !DISubroutineType(types: !80)
!80 = !{!11, !11}
!81 = !DILocalVariable(name: "v", arg: 1, scope: !78, file: !2, line: 3, type: !11)
!82 = !DILocation(line: 3, column: 18, scope: !78)
!83 = !DILocation(line: 3, column: 28, scope: !78)
!84 = !DILocation(line: 3, column: 39, scope: !78)
!85 = !DILocation(line: 3, column: 32, scope: !78)
