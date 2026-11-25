; @source: tests/e2e/src/memory/local_array.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/local_array.c'
source_filename = "tests/e2e/src/memory/local_array.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !9 {
  %1 = alloca i32, align 4
  %2 = alloca [16 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !14, !DIExpression(), !18)
    #dbg_declare(ptr %3, !19, !DIExpression(), !21)
  store i32 0, ptr %3, align 4, !dbg !21
  br label %6, !dbg !22

6:                                                ; preds = %16, %0
  %7 = load i32, ptr %3, align 4, !dbg !23
  %8 = icmp slt i32 %7, 16, !dbg !25
  br i1 %8, label %9, label %19, !dbg !26

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4, !dbg !27
  %11 = load i32, ptr %3, align 4, !dbg !28
  %12 = mul nsw i32 %10, %11, !dbg !29
  %13 = load i32, ptr %3, align 4, !dbg !30
  %14 = sext i32 %13 to i64, !dbg !31
  %15 = getelementptr inbounds [16 x i32], ptr %2, i64 0, i64 %14, !dbg !31
  store i32 %12, ptr %15, align 4, !dbg !32
  br label %16, !dbg !31

16:                                               ; preds = %9
  %17 = load i32, ptr %3, align 4, !dbg !33
  %18 = add nsw i32 %17, 1, !dbg !33
  store i32 %18, ptr %3, align 4, !dbg !33
  br label %6, !dbg !34, !llvm.loop !35

19:                                               ; preds = %6
    #dbg_declare(ptr %4, !38, !DIExpression(), !39)
  store i32 0, ptr %4, align 4, !dbg !39
    #dbg_declare(ptr %5, !40, !DIExpression(), !42)
  store i32 15, ptr %5, align 4, !dbg !42
  br label %20, !dbg !43

20:                                               ; preds = %30, %19
  %21 = load i32, ptr %5, align 4, !dbg !44
  %22 = icmp sge i32 %21, 0, !dbg !46
  br i1 %22, label %23, label %33, !dbg !47

23:                                               ; preds = %20
  %24 = load i32, ptr %5, align 4, !dbg !48
  %25 = sext i32 %24 to i64, !dbg !49
  %26 = getelementptr inbounds [16 x i32], ptr %2, i64 0, i64 %25, !dbg !49
  %27 = load i32, ptr %26, align 4, !dbg !49
  %28 = load i32, ptr %4, align 4, !dbg !50
  %29 = add nsw i32 %28, %27, !dbg !50
  store i32 %29, ptr %4, align 4, !dbg !50
  br label %30, !dbg !51

30:                                               ; preds = %23
  %31 = load i32, ptr %5, align 4, !dbg !52
  %32 = sub nsw i32 %31, 2, !dbg !52
  store i32 %32, ptr %5, align 4, !dbg !52
  br label %20, !dbg !53, !llvm.loop !54

33:                                               ; preds = %20
  %34 = load i32, ptr %4, align 4, !dbg !56
  %35 = srem i32 %34, 256, !dbg !57
  ret i32 %35, !dbg !58
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/memory/local_array.c", directory: ".", checksumkind: CSK_MD5, checksum: "43bb24fbbdb82c6b6f5d923a7499209a")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 1, type: !10, scopeLine: 1, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!10 = !DISubroutineType(types: !11)
!11 = !{!12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "a", scope: !9, file: !1, line: 2, type: !15)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 512, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 16)
!18 = !DILocation(line: 2, column: 7, scope: !9)
!19 = !DILocalVariable(name: "i", scope: !20, file: !1, line: 3, type: !12)
!20 = distinct !DILexicalBlock(scope: !9, file: !1, line: 3, column: 3)
!21 = !DILocation(line: 3, column: 12, scope: !20)
!22 = !DILocation(line: 3, column: 8, scope: !20)
!23 = !DILocation(line: 3, column: 19, scope: !24)
!24 = distinct !DILexicalBlock(scope: !20, file: !1, line: 3, column: 3)
!25 = !DILocation(line: 3, column: 21, scope: !24)
!26 = !DILocation(line: 3, column: 3, scope: !20)
!27 = !DILocation(line: 3, column: 39, scope: !24)
!28 = !DILocation(line: 3, column: 43, scope: !24)
!29 = !DILocation(line: 3, column: 41, scope: !24)
!30 = !DILocation(line: 3, column: 34, scope: !24)
!31 = !DILocation(line: 3, column: 32, scope: !24)
!32 = !DILocation(line: 3, column: 37, scope: !24)
!33 = !DILocation(line: 3, column: 28, scope: !24)
!34 = !DILocation(line: 3, column: 3, scope: !24)
!35 = distinct !{!35, !26, !36, !37}
!36 = !DILocation(line: 3, column: 43, scope: !20)
!37 = !{!"llvm.loop.mustprogress"}
!38 = !DILocalVariable(name: "s", scope: !9, file: !1, line: 4, type: !12)
!39 = !DILocation(line: 4, column: 7, scope: !9)
!40 = !DILocalVariable(name: "i", scope: !41, file: !1, line: 5, type: !12)
!41 = distinct !DILexicalBlock(scope: !9, file: !1, line: 5, column: 3)
!42 = !DILocation(line: 5, column: 12, scope: !41)
!43 = !DILocation(line: 5, column: 8, scope: !41)
!44 = !DILocation(line: 5, column: 20, scope: !45)
!45 = distinct !DILexicalBlock(scope: !41, file: !1, line: 5, column: 3)
!46 = !DILocation(line: 5, column: 22, scope: !45)
!47 = !DILocation(line: 5, column: 3, scope: !41)
!48 = !DILocation(line: 5, column: 43, scope: !45)
!49 = !DILocation(line: 5, column: 41, scope: !45)
!50 = !DILocation(line: 5, column: 38, scope: !45)
!51 = !DILocation(line: 5, column: 36, scope: !45)
!52 = !DILocation(line: 5, column: 30, scope: !45)
!53 = !DILocation(line: 5, column: 3, scope: !45)
!54 = distinct !{!54, !47, !55, !37}
!55 = !DILocation(line: 5, column: 44, scope: !41)
!56 = !DILocation(line: 6, column: 10, scope: !9)
!57 = !DILocation(line: 6, column: 12, scope: !9)
!58 = !DILocation(line: 6, column: 3, scope: !9)
