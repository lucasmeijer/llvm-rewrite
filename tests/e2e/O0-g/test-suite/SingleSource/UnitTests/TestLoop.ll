; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @foo(i32 noundef %0, i32 noundef %1) #0 !dbg !16 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !21, !DIExpression(), !22)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !23, !DIExpression(), !24)
  %5 = load i32, ptr %4, align 4, !dbg !25
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5), !dbg !26
  %7 = load i32, ptr %4, align 4, !dbg !27
  ret i32 %7, !dbg !28
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0) #0 !dbg !29 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca [4 x i32], align 16
  store i32 0, ptr %2, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !32, !DIExpression(), !33)
    #dbg_declare(ptr %4, !34, !DIExpression(), !35)
    #dbg_declare(ptr %5, !36, !DIExpression(), !38)
  store i32 3, ptr %4, align 4, !dbg !39
  br label %6, !dbg !41

6:                                                ; preds = %21, %1
  %7 = load i32, ptr %4, align 4, !dbg !42
  %8 = icmp sge i32 %7, 0, !dbg !44
  br i1 %8, label %9, label %24, !dbg !45

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4, !dbg !46
  %11 = sub nsw i32 %10, 1, !dbg !47
  %12 = load i32, ptr %3, align 4, !dbg !48
  %13 = mul nsw i32 %12, 4, !dbg !49
  %14 = load i32, ptr %4, align 4, !dbg !50
  %15 = add nsw i32 %13, %14, !dbg !51
  %16 = add nsw i32 %15, 1, !dbg !52
  %17 = call i32 @foo(i32 noundef %11, i32 noundef %16), !dbg !53
  %18 = load i32, ptr %4, align 4, !dbg !54
  %19 = sext i32 %18 to i64, !dbg !55
  %20 = getelementptr inbounds [4 x i32], ptr %5, i64 0, i64 %19, !dbg !55
  store i32 %17, ptr %20, align 4, !dbg !56
  br label %21, !dbg !55

21:                                               ; preds = %9
  %22 = load i32, ptr %4, align 4, !dbg !57
  %23 = add nsw i32 %22, -1, !dbg !57
  store i32 %23, ptr %4, align 4, !dbg !57
  br label %6, !dbg !58, !llvm.loop !59

24:                                               ; preds = %6
  store i32 0, ptr %4, align 4, !dbg !62
  br label %25, !dbg !64

25:                                               ; preds = %34, %24
  %26 = load i32, ptr %4, align 4, !dbg !65
  %27 = icmp slt i32 %26, 4, !dbg !67
  br i1 %27, label %28, label %37, !dbg !68

28:                                               ; preds = %25
  %29 = load i32, ptr %4, align 4, !dbg !69
  %30 = sext i32 %29 to i64, !dbg !70
  %31 = getelementptr inbounds [4 x i32], ptr %5, i64 0, i64 %30, !dbg !70
  %32 = load i32, ptr %31, align 4, !dbg !70
  %33 = call i32 @foo(i32 noundef 0, i32 noundef %32), !dbg !71
  br label %34, !dbg !71

34:                                               ; preds = %28
  %35 = load i32, ptr %4, align 4, !dbg !72
  %36 = add nsw i32 %35, 1, !dbg !72
  store i32 %36, ptr %4, align 4, !dbg !72
  br label %25, !dbg !73, !llvm.loop !74

37:                                               ; preds = %25
  ret i32 0, !dbg !76
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c", directory: ".", checksumkind: CSK_MD5, checksum: "728622df3f66de7a94dddc70e82cd265")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !19, !19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "i", arg: 1, scope: !16, file: !2, line: 3, type: !19)
!22 = !DILocation(line: 3, column: 13, scope: !16)
!23 = !DILocalVariable(name: "j", arg: 2, scope: !16, file: !2, line: 3, type: !19)
!24 = !DILocation(line: 3, column: 20, scope: !16)
!25 = !DILocation(line: 4, column: 18, scope: !16)
!26 = !DILocation(line: 4, column: 3, scope: !16)
!27 = !DILocation(line: 5, column: 10, scope: !16)
!28 = !DILocation(line: 5, column: 3, scope: !16)
!29 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !30, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!30 = !DISubroutineType(types: !31)
!31 = !{!19, !19}
!32 = !DILocalVariable(name: "level", arg: 1, scope: !29, file: !2, line: 9, type: !19)
!33 = !DILocation(line: 9, column: 14, scope: !29)
!34 = !DILocalVariable(name: "i", scope: !29, file: !2, line: 10, type: !19)
!35 = !DILocation(line: 10, column: 9, scope: !29)
!36 = !DILocalVariable(name: "fval", scope: !29, file: !2, line: 11, type: !37)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, size: 128, elements: !5)
!38 = !DILocation(line: 11, column: 9, scope: !29)
!39 = !DILocation(line: 14, column: 12, scope: !40)
!40 = distinct !DILexicalBlock(scope: !29, file: !2, line: 14, column: 5)
!41 = !DILocation(line: 14, column: 10, scope: !40)
!42 = !DILocation(line: 14, column: 17, scope: !43)
!43 = distinct !DILexicalBlock(scope: !40, file: !2, line: 14, column: 5)
!44 = !DILocation(line: 14, column: 19, scope: !43)
!45 = !DILocation(line: 14, column: 5, scope: !40)
!46 = !DILocation(line: 15, column: 21, scope: !43)
!47 = !DILocation(line: 15, column: 27, scope: !43)
!48 = !DILocation(line: 15, column: 32, scope: !43)
!49 = !DILocation(line: 15, column: 37, scope: !43)
!50 = !DILocation(line: 15, column: 42, scope: !43)
!51 = !DILocation(line: 15, column: 40, scope: !43)
!52 = !DILocation(line: 15, column: 44, scope: !43)
!53 = !DILocation(line: 15, column: 17, scope: !43)
!54 = !DILocation(line: 15, column: 12, scope: !43)
!55 = !DILocation(line: 15, column: 7, scope: !43)
!56 = !DILocation(line: 15, column: 15, scope: !43)
!57 = !DILocation(line: 14, column: 26, scope: !43)
!58 = !DILocation(line: 14, column: 5, scope: !43)
!59 = distinct !{!59, !45, !60, !61}
!60 = !DILocation(line: 15, column: 47, scope: !40)
!61 = !{!"llvm.loop.mustprogress"}
!62 = !DILocation(line: 17, column: 12, scope: !63)
!63 = distinct !DILexicalBlock(scope: !29, file: !2, line: 17, column: 5)
!64 = !DILocation(line: 17, column: 10, scope: !63)
!65 = !DILocation(line: 17, column: 17, scope: !66)
!66 = distinct !DILexicalBlock(scope: !63, file: !2, line: 17, column: 5)
!67 = !DILocation(line: 17, column: 19, scope: !66)
!68 = !DILocation(line: 17, column: 5, scope: !63)
!69 = !DILocation(line: 18, column: 19, scope: !66)
!70 = !DILocation(line: 18, column: 14, scope: !66)
!71 = !DILocation(line: 18, column: 7, scope: !66)
!72 = !DILocation(line: 17, column: 24, scope: !66)
!73 = !DILocation(line: 17, column: 5, scope: !66)
!74 = distinct !{!74, !68, !75, !61}
!75 = !DILocation(line: 18, column: 21, scope: !63)
!76 = !DILocation(line: 19, column: 5, scope: !29)
