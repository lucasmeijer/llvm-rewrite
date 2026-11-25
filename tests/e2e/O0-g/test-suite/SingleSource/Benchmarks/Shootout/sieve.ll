; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@main.flags = internal global [8193 x i8] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [11 x i8] c"Count: %d\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !2 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !28, !DIExpression(), !29)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !30, !DIExpression(), !31)
    #dbg_declare(ptr %6, !32, !DIExpression(), !33)
  %10 = load i32, ptr %4, align 4, !dbg !34
  %11 = icmp eq i32 %10, 2, !dbg !35
  br i1 %11, label %12, label %17, !dbg !36

12:                                               ; preds = %2
  %13 = load ptr, ptr %5, align 8, !dbg !37
  %14 = getelementptr inbounds ptr, ptr %13, i64 1, !dbg !37
  %15 = load ptr, ptr %14, align 8, !dbg !37
  %16 = call i32 @atoi(ptr noundef %15) #3, !dbg !38
  br label %18, !dbg !36

17:                                               ; preds = %2
  br label %18, !dbg !36

18:                                               ; preds = %17, %12
  %19 = phi i32 [ %16, %12 ], [ 170000, %17 ], !dbg !36
  store i32 %19, ptr %6, align 4, !dbg !33
    #dbg_declare(ptr %7, !39, !DIExpression(), !41)
    #dbg_declare(ptr %8, !42, !DIExpression(), !43)
    #dbg_declare(ptr %9, !44, !DIExpression(), !45)
  store i32 0, ptr %9, align 4, !dbg !45
  br label %20, !dbg !46

20:                                               ; preds = %64, %18
  %21 = load i32, ptr %6, align 4, !dbg !47
  %22 = add nsw i32 %21, -1, !dbg !47
  store i32 %22, ptr %6, align 4, !dbg !47
  %23 = icmp ne i32 %21, 0, !dbg !46
  br i1 %23, label %24, label %65, !dbg !46

24:                                               ; preds = %20
  store i32 0, ptr %9, align 4, !dbg !48
  store i64 2, ptr %7, align 8, !dbg !50
  br label %25, !dbg !52

25:                                               ; preds = %31, %24
  %26 = load i64, ptr %7, align 8, !dbg !53
  %27 = icmp sle i64 %26, 8192, !dbg !55
  br i1 %27, label %28, label %34, !dbg !56

28:                                               ; preds = %25
  %29 = load i64, ptr %7, align 8, !dbg !57
  %30 = getelementptr inbounds [8193 x i8], ptr @main.flags, i64 0, i64 %29, !dbg !59
  store i8 1, ptr %30, align 1, !dbg !60
  br label %31, !dbg !61

31:                                               ; preds = %28
  %32 = load i64, ptr %7, align 8, !dbg !62
  %33 = add nsw i64 %32, 1, !dbg !62
  store i64 %33, ptr %7, align 8, !dbg !62
  br label %25, !dbg !63, !llvm.loop !64

34:                                               ; preds = %25
  store i64 2, ptr %7, align 8, !dbg !67
  br label %35, !dbg !69

35:                                               ; preds = %61, %34
  %36 = load i64, ptr %7, align 8, !dbg !70
  %37 = icmp sle i64 %36, 8192, !dbg !72
  br i1 %37, label %38, label %64, !dbg !73

38:                                               ; preds = %35
  %39 = load i64, ptr %7, align 8, !dbg !74
  %40 = getelementptr inbounds [8193 x i8], ptr @main.flags, i64 0, i64 %39, !dbg !77
  %41 = load i8, ptr %40, align 1, !dbg !77
  %42 = icmp ne i8 %41, 0, !dbg !77
  br i1 %42, label %43, label %60, !dbg !77

43:                                               ; preds = %38
  %44 = load i64, ptr %7, align 8, !dbg !78
  %45 = load i64, ptr %7, align 8, !dbg !81
  %46 = add nsw i64 %44, %45, !dbg !82
  store i64 %46, ptr %8, align 8, !dbg !83
  br label %47, !dbg !84

47:                                               ; preds = %53, %43
  %48 = load i64, ptr %8, align 8, !dbg !85
  %49 = icmp sle i64 %48, 8192, !dbg !87
  br i1 %49, label %50, label %57, !dbg !88

50:                                               ; preds = %47
  %51 = load i64, ptr %8, align 8, !dbg !89
  %52 = getelementptr inbounds [8193 x i8], ptr @main.flags, i64 0, i64 %51, !dbg !91
  store i8 0, ptr %52, align 1, !dbg !92
  br label %53, !dbg !93

53:                                               ; preds = %50
  %54 = load i64, ptr %7, align 8, !dbg !94
  %55 = load i64, ptr %8, align 8, !dbg !95
  %56 = add nsw i64 %55, %54, !dbg !95
  store i64 %56, ptr %8, align 8, !dbg !95
  br label %47, !dbg !96, !llvm.loop !97

57:                                               ; preds = %47
  %58 = load i32, ptr %9, align 4, !dbg !99
  %59 = add nsw i32 %58, 1, !dbg !99
  store i32 %59, ptr %9, align 4, !dbg !99
  br label %60, !dbg !100

60:                                               ; preds = %57, %38
  br label %61, !dbg !101

61:                                               ; preds = %60
  %62 = load i64, ptr %7, align 8, !dbg !102
  %63 = add nsw i64 %62, 1, !dbg !102
  store i64 %63, ptr %7, align 8, !dbg !102
  br label %35, !dbg !103, !llvm.loop !104

64:                                               ; preds = %35
  br label %20, !dbg !46, !llvm.loop !106

65:                                               ; preds = %20
  %66 = load i32, ptr %9, align 4, !dbg !108
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %66), !dbg !109
  ret i32 0, !dbg !110
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!10}
!llvm.module.flags = !{!21, !22, !23, !24, !25, !26}
!llvm.ident = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "flags", scope: !2, file: !3, line: 17, type: !18, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 10, type: !4, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !10, retainedNodes: !17)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/sieve.c", directory: ".", checksumkind: CSK_MD5, checksum: "8601ff111fcc6d46409de892b309b41b")
!4 = !DISubroutineType(types: !5)
!5 = !{!6, !6, !7}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!8 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!9 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!10 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !11, splitDebugInlining: false, nameTableKind: None)
!11 = !{!12}
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, size: 88, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 11)
!17 = !{!0}
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, size: 65544, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 8193)
!21 = !{i32 7, !"Dwarf Version", i32 5}
!22 = !{i32 2, !"Debug Info Version", i32 3}
!23 = !{i32 8, !"PIC Level", i32 2}
!24 = !{i32 7, !"PIE Level", i32 2}
!25 = !{i32 7, !"uwtable", i32 2}
!26 = !{i32 7, !"frame-pointer", i32 2}
!27 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!28 = !DILocalVariable(name: "argc", arg: 1, scope: !2, file: !3, line: 10, type: !6)
!29 = !DILocation(line: 10, column: 10, scope: !2)
!30 = !DILocalVariable(name: "argv", arg: 2, scope: !2, file: !3, line: 10, type: !7)
!31 = !DILocation(line: 10, column: 22, scope: !2)
!32 = !DILocalVariable(name: "NUM", scope: !2, file: !3, line: 16, type: !6)
!33 = !DILocation(line: 16, column: 9, scope: !2)
!34 = !DILocation(line: 16, column: 17, scope: !2)
!35 = !DILocation(line: 16, column: 22, scope: !2)
!36 = !DILocation(line: 16, column: 16, scope: !2)
!37 = !DILocation(line: 16, column: 35, scope: !2)
!38 = !DILocation(line: 16, column: 30, scope: !2)
!39 = !DILocalVariable(name: "i", scope: !2, file: !3, line: 18, type: !40)
!40 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!41 = !DILocation(line: 18, column: 10, scope: !2)
!42 = !DILocalVariable(name: "k", scope: !2, file: !3, line: 18, type: !40)
!43 = !DILocation(line: 18, column: 13, scope: !2)
!44 = !DILocalVariable(name: "count", scope: !2, file: !3, line: 19, type: !6)
!45 = !DILocation(line: 19, column: 9, scope: !2)
!46 = !DILocation(line: 21, column: 5, scope: !2)
!47 = !DILocation(line: 21, column: 15, scope: !2)
!48 = !DILocation(line: 22, column: 8, scope: !49)
!49 = distinct !DILexicalBlock(scope: !2, file: !3, line: 21, column: 19)
!50 = !DILocation(line: 23, column: 8, scope: !51)
!51 = distinct !DILexicalBlock(scope: !49, file: !3, line: 23, column: 2)
!52 = !DILocation(line: 23, column: 7, scope: !51)
!53 = !DILocation(line: 23, column: 12, scope: !54)
!54 = distinct !DILexicalBlock(scope: !51, file: !3, line: 23, column: 2)
!55 = !DILocation(line: 23, column: 14, scope: !54)
!56 = !DILocation(line: 23, column: 2, scope: !51)
!57 = !DILocation(line: 24, column: 12, scope: !58)
!58 = distinct !DILexicalBlock(scope: !54, file: !3, line: 23, column: 28)
!59 = !DILocation(line: 24, column: 6, scope: !58)
!60 = !DILocation(line: 24, column: 15, scope: !58)
!61 = !DILocation(line: 25, column: 2, scope: !58)
!62 = !DILocation(line: 23, column: 24, scope: !54)
!63 = !DILocation(line: 23, column: 2, scope: !54)
!64 = distinct !{!64, !56, !65, !66}
!65 = !DILocation(line: 25, column: 2, scope: !51)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 26, column: 8, scope: !68)
!68 = distinct !DILexicalBlock(scope: !49, file: !3, line: 26, column: 2)
!69 = !DILocation(line: 26, column: 7, scope: !68)
!70 = !DILocation(line: 26, column: 12, scope: !71)
!71 = distinct !DILexicalBlock(scope: !68, file: !3, line: 26, column: 2)
!72 = !DILocation(line: 26, column: 14, scope: !71)
!73 = !DILocation(line: 26, column: 2, scope: !68)
!74 = !DILocation(line: 27, column: 16, scope: !75)
!75 = distinct !DILexicalBlock(scope: !76, file: !3, line: 27, column: 10)
!76 = distinct !DILexicalBlock(scope: !71, file: !3, line: 26, column: 28)
!77 = !DILocation(line: 27, column: 10, scope: !75)
!78 = !DILocation(line: 29, column: 10, scope: !79)
!79 = distinct !DILexicalBlock(scope: !80, file: !3, line: 29, column: 3)
!80 = distinct !DILexicalBlock(scope: !75, file: !3, line: 27, column: 20)
!81 = !DILocation(line: 29, column: 12, scope: !79)
!82 = !DILocation(line: 29, column: 11, scope: !79)
!83 = !DILocation(line: 29, column: 9, scope: !79)
!84 = !DILocation(line: 29, column: 8, scope: !79)
!85 = !DILocation(line: 29, column: 15, scope: !86)
!86 = distinct !DILexicalBlock(scope: !79, file: !3, line: 29, column: 3)
!87 = !DILocation(line: 29, column: 17, scope: !86)
!88 = !DILocation(line: 29, column: 3, scope: !79)
!89 = !DILocation(line: 30, column: 13, scope: !90)
!90 = distinct !DILexicalBlock(scope: !86, file: !3, line: 29, column: 32)
!91 = !DILocation(line: 30, column: 7, scope: !90)
!92 = !DILocation(line: 30, column: 16, scope: !90)
!93 = !DILocation(line: 31, column: 3, scope: !90)
!94 = !DILocation(line: 29, column: 29, scope: !86)
!95 = !DILocation(line: 29, column: 27, scope: !86)
!96 = !DILocation(line: 29, column: 3, scope: !86)
!97 = distinct !{!97, !88, !98, !66}
!98 = !DILocation(line: 31, column: 3, scope: !79)
!99 = !DILocation(line: 32, column: 8, scope: !80)
!100 = !DILocation(line: 33, column: 6, scope: !80)
!101 = !DILocation(line: 34, column: 2, scope: !76)
!102 = !DILocation(line: 26, column: 24, scope: !71)
!103 = !DILocation(line: 26, column: 2, scope: !71)
!104 = distinct !{!104, !73, !105, !66}
!105 = !DILocation(line: 34, column: 2, scope: !68)
!106 = distinct !{!106, !46, !107, !66}
!107 = !DILocation(line: 35, column: 5, scope: !2)
!108 = !DILocation(line: 36, column: 27, scope: !2)
!109 = !DILocation(line: 36, column: 5, scope: !2)
!110 = !DILocation(line: 37, column: 5, scope: !2)
