; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"Sum is %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !16 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i16, align 2
  %8 = alloca i32, align 4
  %9 = trunc i32 %2 to i16
  store ptr %0, ptr %5, align 8
    #dbg_declare(ptr %5, !23, !DIExpression(), !24)
  store ptr %1, ptr %6, align 8
    #dbg_declare(ptr %6, !25, !DIExpression(), !26)
  store i16 %9, ptr %7, align 2
    #dbg_declare(ptr %7, !27, !DIExpression(), !28)
    #dbg_declare(ptr %8, !29, !DIExpression(), !30)
  store i32 0, ptr %8, align 4, !dbg !31
  br label %10, !dbg !33

10:                                               ; preds = %25, %3
  %11 = load i32, ptr %8, align 4, !dbg !34
  %12 = load i16, ptr %7, align 2, !dbg !36
  %13 = sext i16 %12 to i32, !dbg !36
  %14 = icmp ne i32 %11, %13, !dbg !37
  br i1 %14, label %15, label %28, !dbg !38

15:                                               ; preds = %10
  %16 = load ptr, ptr %6, align 8, !dbg !39
  %17 = getelementptr inbounds nuw i16, ptr %16, i32 1, !dbg !39
  store ptr %17, ptr %6, align 8, !dbg !39
  %18 = load i16, ptr %16, align 2, !dbg !40
  %19 = sext i16 %18 to i32, !dbg !40
  %20 = load ptr, ptr %5, align 8, !dbg !41
  %21 = load i16, ptr %20, align 2, !dbg !42
  %22 = sext i16 %21 to i32, !dbg !42
  %23 = add nsw i32 %22, %19, !dbg !42
  %24 = trunc i32 %23 to i16, !dbg !42
  store i16 %24, ptr %20, align 2, !dbg !42
  br label %25, !dbg !43

25:                                               ; preds = %15
  %26 = load i32, ptr %8, align 4, !dbg !44
  %27 = add nsw i32 %26, 1, !dbg !44
  store i32 %27, ptr %8, align 4, !dbg !44
  br label %10, !dbg !45, !llvm.loop !46

28:                                               ; preds = %10
  %29 = load i32, ptr %4, align 4, !dbg !49
  ret i32 %29, !dbg !49
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !50 {
  %1 = alloca i32, align 4
  %2 = alloca [2 x i16], align 2
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !53, !DIExpression(), !57)
    #dbg_declare(ptr %3, !58, !DIExpression(), !59)
  store i16 0, ptr %3, align 2, !dbg !59
    #dbg_declare(ptr %4, !60, !DIExpression(), !61)
  store i32 0, ptr %4, align 4, !dbg !62
  br label %5, !dbg !64

5:                                                ; preds = %14, %0
  %6 = load i32, ptr %4, align 4, !dbg !65
  %7 = icmp ne i32 %6, 2, !dbg !67
  br i1 %7, label %8, label %17, !dbg !68

8:                                                ; preds = %5
  %9 = load i32, ptr %4, align 4, !dbg !69
  %10 = trunc i32 %9 to i16, !dbg !69
  %11 = load i32, ptr %4, align 4, !dbg !70
  %12 = sext i32 %11 to i64, !dbg !71
  %13 = getelementptr inbounds [2 x i16], ptr %2, i64 0, i64 %12, !dbg !71
  store i16 %10, ptr %13, align 2, !dbg !72
  br label %14, !dbg !71

14:                                               ; preds = %8
  %15 = load i32, ptr %4, align 4, !dbg !73
  %16 = add nsw i32 %15, 1, !dbg !73
  store i32 %16, ptr %4, align 4, !dbg !73
  br label %5, !dbg !74, !llvm.loop !75

17:                                               ; preds = %5
  %18 = getelementptr inbounds [2 x i16], ptr %2, i64 0, i64 0, !dbg !77
  %19 = call i32 @sum(ptr noundef %3, ptr noundef %18, i32 noundef 2), !dbg !78
  %20 = load i16, ptr %3, align 2, !dbg !79
  %21 = sext i16 %20 to i32, !dbg !79
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21), !dbg !80
  ret i32 0, !dbg !81
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 23, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-12-13-MishaTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "0fd20d9b1b8587d9ec6cc58372f3c116")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "sum", scope: !2, file: !2, line: 3, type: !17, scopeLine: 6, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20, !20, !21}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!22 = !{}
!23 = !DILocalVariable(name: "to", arg: 1, scope: !16, file: !2, line: 4, type: !20)
!24 = !DILocation(line: 4, column: 13, scope: !16)
!25 = !DILocalVariable(name: "from", arg: 2, scope: !16, file: !2, line: 4, type: !20)
!26 = !DILocation(line: 4, column: 18, scope: !16)
!27 = !DILocalVariable(name: "count", arg: 3, scope: !16, file: !2, line: 5, type: !21)
!28 = !DILocation(line: 5, column: 12, scope: !16)
!29 = !DILocalVariable(name: "i", scope: !16, file: !2, line: 7, type: !19)
!30 = !DILocation(line: 7, column: 7, scope: !16)
!31 = !DILocation(line: 8, column: 10, scope: !32)
!32 = distinct !DILexicalBlock(scope: !16, file: !2, line: 8, column: 3)
!33 = !DILocation(line: 8, column: 8, scope: !32)
!34 = !DILocation(line: 8, column: 15, scope: !35)
!35 = distinct !DILexicalBlock(scope: !32, file: !2, line: 8, column: 3)
!36 = !DILocation(line: 8, column: 20, scope: !35)
!37 = !DILocation(line: 8, column: 17, scope: !35)
!38 = !DILocation(line: 8, column: 3, scope: !32)
!39 = !DILocation(line: 9, column: 17, scope: !35)
!40 = !DILocation(line: 9, column: 12, scope: !35)
!41 = !DILocation(line: 9, column: 6, scope: !35)
!42 = !DILocation(line: 9, column: 9, scope: !35)
!43 = !DILocation(line: 9, column: 5, scope: !35)
!44 = !DILocation(line: 8, column: 27, scope: !35)
!45 = !DILocation(line: 8, column: 3, scope: !35)
!46 = distinct !{!46, !38, !47, !48}
!47 = !DILocation(line: 9, column: 17, scope: !32)
!48 = !{!"llvm.loop.mustprogress"}
!49 = !DILocation(line: 10, column: 1, scope: !16)
!50 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !51, scopeLine: 13, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!51 = !DISubroutineType(types: !52)
!52 = !{!19}
!53 = !DILocalVariable(name: "Array", scope: !50, file: !2, line: 14, type: !54)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 32, elements: !55)
!55 = !{!56}
!56 = !DISubrange(count: 2)
!57 = !DILocation(line: 14, column: 9, scope: !50)
!58 = !DILocalVariable(name: "Sum", scope: !50, file: !2, line: 15, type: !21)
!59 = !DILocation(line: 15, column: 9, scope: !50)
!60 = !DILocalVariable(name: "i", scope: !50, file: !2, line: 16, type: !19)
!61 = !DILocation(line: 16, column: 7, scope: !50)
!62 = !DILocation(line: 18, column: 10, scope: !63)
!63 = distinct !DILexicalBlock(scope: !50, file: !2, line: 18, column: 3)
!64 = !DILocation(line: 18, column: 8, scope: !63)
!65 = !DILocation(line: 18, column: 15, scope: !66)
!66 = distinct !DILexicalBlock(scope: !63, file: !2, line: 18, column: 3)
!67 = !DILocation(line: 18, column: 17, scope: !66)
!68 = !DILocation(line: 18, column: 3, scope: !63)
!69 = !DILocation(line: 19, column: 16, scope: !66)
!70 = !DILocation(line: 19, column: 11, scope: !66)
!71 = !DILocation(line: 19, column: 5, scope: !66)
!72 = !DILocation(line: 19, column: 14, scope: !66)
!73 = !DILocation(line: 18, column: 25, scope: !66)
!74 = !DILocation(line: 18, column: 3, scope: !66)
!75 = distinct !{!75, !68, !76, !48}
!76 = !DILocation(line: 19, column: 16, scope: !63)
!77 = !DILocation(line: 21, column: 13, scope: !50)
!78 = !DILocation(line: 21, column: 3, scope: !50)
!79 = !DILocation(line: 23, column: 25, scope: !50)
!80 = !DILocation(line: 23, column: 3, scope: !50)
!81 = !DILocation(line: 24, column: 3, scope: !50)
