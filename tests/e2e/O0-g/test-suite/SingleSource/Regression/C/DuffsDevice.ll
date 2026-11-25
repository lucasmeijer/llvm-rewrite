; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"Sum is %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !16 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
    #dbg_declare(ptr %5, !23, !DIExpression(), !24)
  store ptr %1, ptr %6, align 8
    #dbg_declare(ptr %6, !25, !DIExpression(), !26)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !27, !DIExpression(), !28)
    #dbg_declare(ptr %8, !29, !DIExpression(), !30)
  %9 = load i32, ptr %7, align 4, !dbg !31
  %10 = add nsw i32 %9, 7, !dbg !32
  %11 = sdiv i32 %10, 8, !dbg !33
  store i32 %11, ptr %8, align 4, !dbg !30
  %12 = load i32, ptr %7, align 4, !dbg !34
  %13 = srem i32 %12, 8, !dbg !35
  switch i32 %13, label %100 [
    i32 0, label %14
    i32 7, label %25
    i32 6, label %35
    i32 5, label %45
    i32 4, label %55
    i32 3, label %65
    i32 2, label %75
    i32 1, label %85
  ], !dbg !36

14:                                               ; preds = %3
  br label %15, !dbg !37

15:                                               ; preds = %95, %14
  %16 = load ptr, ptr %6, align 8, !dbg !39
  %17 = getelementptr inbounds nuw i16, ptr %16, i32 1, !dbg !39
  store ptr %17, ptr %6, align 8, !dbg !39
  %18 = load i16, ptr %16, align 2, !dbg !41
  %19 = sext i16 %18 to i32, !dbg !41
  %20 = load ptr, ptr %5, align 8, !dbg !42
  %21 = load i16, ptr %20, align 2, !dbg !43
  %22 = sext i16 %21 to i32, !dbg !43
  %23 = add nsw i32 %22, %19, !dbg !43
  %24 = trunc i32 %23 to i16, !dbg !43
  store i16 %24, ptr %20, align 2, !dbg !43
  br label %25, !dbg !44

25:                                               ; preds = %3, %15
  %26 = load ptr, ptr %6, align 8, !dbg !45
  %27 = getelementptr inbounds nuw i16, ptr %26, i32 1, !dbg !45
  store ptr %27, ptr %6, align 8, !dbg !45
  %28 = load i16, ptr %26, align 2, !dbg !46
  %29 = sext i16 %28 to i32, !dbg !46
  %30 = load ptr, ptr %5, align 8, !dbg !47
  %31 = load i16, ptr %30, align 2, !dbg !48
  %32 = sext i16 %31 to i32, !dbg !48
  %33 = add nsw i32 %32, %29, !dbg !48
  %34 = trunc i32 %33 to i16, !dbg !48
  store i16 %34, ptr %30, align 2, !dbg !48
  br label %35, !dbg !49

35:                                               ; preds = %3, %25
  %36 = load ptr, ptr %6, align 8, !dbg !50
  %37 = getelementptr inbounds nuw i16, ptr %36, i32 1, !dbg !50
  store ptr %37, ptr %6, align 8, !dbg !50
  %38 = load i16, ptr %36, align 2, !dbg !51
  %39 = sext i16 %38 to i32, !dbg !51
  %40 = load ptr, ptr %5, align 8, !dbg !52
  %41 = load i16, ptr %40, align 2, !dbg !53
  %42 = sext i16 %41 to i32, !dbg !53
  %43 = add nsw i32 %42, %39, !dbg !53
  %44 = trunc i32 %43 to i16, !dbg !53
  store i16 %44, ptr %40, align 2, !dbg !53
  br label %45, !dbg !54

45:                                               ; preds = %3, %35
  %46 = load ptr, ptr %6, align 8, !dbg !55
  %47 = getelementptr inbounds nuw i16, ptr %46, i32 1, !dbg !55
  store ptr %47, ptr %6, align 8, !dbg !55
  %48 = load i16, ptr %46, align 2, !dbg !56
  %49 = sext i16 %48 to i32, !dbg !56
  %50 = load ptr, ptr %5, align 8, !dbg !57
  %51 = load i16, ptr %50, align 2, !dbg !58
  %52 = sext i16 %51 to i32, !dbg !58
  %53 = add nsw i32 %52, %49, !dbg !58
  %54 = trunc i32 %53 to i16, !dbg !58
  store i16 %54, ptr %50, align 2, !dbg !58
  br label %55, !dbg !59

55:                                               ; preds = %3, %45
  %56 = load ptr, ptr %6, align 8, !dbg !60
  %57 = getelementptr inbounds nuw i16, ptr %56, i32 1, !dbg !60
  store ptr %57, ptr %6, align 8, !dbg !60
  %58 = load i16, ptr %56, align 2, !dbg !61
  %59 = sext i16 %58 to i32, !dbg !61
  %60 = load ptr, ptr %5, align 8, !dbg !62
  %61 = load i16, ptr %60, align 2, !dbg !63
  %62 = sext i16 %61 to i32, !dbg !63
  %63 = add nsw i32 %62, %59, !dbg !63
  %64 = trunc i32 %63 to i16, !dbg !63
  store i16 %64, ptr %60, align 2, !dbg !63
  br label %65, !dbg !64

65:                                               ; preds = %3, %55
  %66 = load ptr, ptr %6, align 8, !dbg !65
  %67 = getelementptr inbounds nuw i16, ptr %66, i32 1, !dbg !65
  store ptr %67, ptr %6, align 8, !dbg !65
  %68 = load i16, ptr %66, align 2, !dbg !66
  %69 = sext i16 %68 to i32, !dbg !66
  %70 = load ptr, ptr %5, align 8, !dbg !67
  %71 = load i16, ptr %70, align 2, !dbg !68
  %72 = sext i16 %71 to i32, !dbg !68
  %73 = add nsw i32 %72, %69, !dbg !68
  %74 = trunc i32 %73 to i16, !dbg !68
  store i16 %74, ptr %70, align 2, !dbg !68
  br label %75, !dbg !69

75:                                               ; preds = %3, %65
  %76 = load ptr, ptr %6, align 8, !dbg !70
  %77 = getelementptr inbounds nuw i16, ptr %76, i32 1, !dbg !70
  store ptr %77, ptr %6, align 8, !dbg !70
  %78 = load i16, ptr %76, align 2, !dbg !71
  %79 = sext i16 %78 to i32, !dbg !71
  %80 = load ptr, ptr %5, align 8, !dbg !72
  %81 = load i16, ptr %80, align 2, !dbg !73
  %82 = sext i16 %81 to i32, !dbg !73
  %83 = add nsw i32 %82, %79, !dbg !73
  %84 = trunc i32 %83 to i16, !dbg !73
  store i16 %84, ptr %80, align 2, !dbg !73
  br label %85, !dbg !74

85:                                               ; preds = %3, %75
  %86 = load ptr, ptr %6, align 8, !dbg !75
  %87 = getelementptr inbounds nuw i16, ptr %86, i32 1, !dbg !75
  store ptr %87, ptr %6, align 8, !dbg !75
  %88 = load i16, ptr %86, align 2, !dbg !76
  %89 = sext i16 %88 to i32, !dbg !76
  %90 = load ptr, ptr %5, align 8, !dbg !77
  %91 = load i16, ptr %90, align 2, !dbg !78
  %92 = sext i16 %91 to i32, !dbg !78
  %93 = add nsw i32 %92, %89, !dbg !78
  %94 = trunc i32 %93 to i16, !dbg !78
  store i16 %94, ptr %90, align 2, !dbg !78
  br label %95, !dbg !79

95:                                               ; preds = %85
  %96 = load i32, ptr %8, align 4, !dbg !80
  %97 = add nsw i32 %96, -1, !dbg !80
  store i32 %97, ptr %8, align 4, !dbg !80
  %98 = icmp sgt i32 %97, 0, !dbg !81
  br i1 %98, label %15, label %99, !dbg !79, !llvm.loop !82

99:                                               ; preds = %95
  br label %100, !dbg !85

100:                                              ; preds = %99, %3
  %101 = load i32, ptr %4, align 4, !dbg !86
  ret i32 %101, !dbg !86
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !87 {
  %1 = alloca i32, align 4
  %2 = alloca [100 x i16], align 16
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !90, !DIExpression(), !94)
    #dbg_declare(ptr %3, !95, !DIExpression(), !96)
  store i16 0, ptr %3, align 2, !dbg !96
    #dbg_declare(ptr %4, !97, !DIExpression(), !98)
  store i32 0, ptr %4, align 4, !dbg !99
  br label %5, !dbg !101

5:                                                ; preds = %14, %0
  %6 = load i32, ptr %4, align 4, !dbg !102
  %7 = icmp ne i32 %6, 100, !dbg !104
  br i1 %7, label %8, label %17, !dbg !105

8:                                                ; preds = %5
  %9 = load i32, ptr %4, align 4, !dbg !106
  %10 = trunc i32 %9 to i16, !dbg !106
  %11 = load i32, ptr %4, align 4, !dbg !107
  %12 = sext i32 %11 to i64, !dbg !108
  %13 = getelementptr inbounds [100 x i16], ptr %2, i64 0, i64 %12, !dbg !108
  store i16 %10, ptr %13, align 2, !dbg !109
  br label %14, !dbg !108

14:                                               ; preds = %8
  %15 = load i32, ptr %4, align 4, !dbg !110
  %16 = add nsw i32 %15, 1, !dbg !110
  store i32 %16, ptr %4, align 4, !dbg !110
  br label %5, !dbg !111, !llvm.loop !112

17:                                               ; preds = %5
  %18 = getelementptr inbounds [100 x i16], ptr %2, i64 0, i64 0, !dbg !114
  %19 = call i32 @sum(ptr noundef %3, ptr noundef %18, i32 noundef 100), !dbg !115
  %20 = load i16, ptr %3, align 2, !dbg !116
  %21 = sext i16 %20 to i32, !dbg !116
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21), !dbg !117
  ret i32 0, !dbg !118
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 37, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/DuffsDevice.c", directory: ".", checksumkind: CSK_MD5, checksum: "977e19d94a6e98dd36cbfde9c867834e")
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
!16 = distinct !DISubprogram(name: "sum", scope: !2, file: !2, line: 9, type: !17, scopeLine: 12, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20, !20, !19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!22 = !{}
!23 = !DILocalVariable(name: "to", arg: 1, scope: !16, file: !2, line: 10, type: !20)
!24 = !DILocation(line: 10, column: 18, scope: !16)
!25 = !DILocalVariable(name: "from", arg: 2, scope: !16, file: !2, line: 10, type: !20)
!26 = !DILocation(line: 10, column: 23, scope: !16)
!27 = !DILocalVariable(name: "count", arg: 3, scope: !16, file: !2, line: 11, type: !19)
!28 = !DILocation(line: 11, column: 11, scope: !16)
!29 = !DILocalVariable(name: "n", scope: !16, file: !2, line: 13, type: !19)
!30 = !DILocation(line: 13, column: 12, scope: !16)
!31 = !DILocation(line: 13, column: 15, scope: !16)
!32 = !DILocation(line: 13, column: 20, scope: !16)
!33 = !DILocation(line: 13, column: 23, scope: !16)
!34 = !DILocation(line: 14, column: 10, scope: !16)
!35 = !DILocation(line: 14, column: 15, scope: !16)
!36 = !DILocation(line: 14, column: 3, scope: !16)
!37 = !DILocation(line: 15, column: 11, scope: !38)
!38 = distinct !DILexicalBlock(scope: !16, file: !2, line: 14, column: 18)
!39 = !DILocation(line: 15, column: 27, scope: !40)
!40 = distinct !DILexicalBlock(scope: !38, file: !2, line: 15, column: 13)
!41 = !DILocation(line: 15, column: 22, scope: !40)
!42 = !DILocation(line: 15, column: 16, scope: !40)
!43 = !DILocation(line: 15, column: 19, scope: !40)
!44 = !DILocation(line: 15, column: 15, scope: !40)
!45 = !DILocation(line: 16, column: 24, scope: !40)
!46 = !DILocation(line: 16, column: 19, scope: !40)
!47 = !DILocation(line: 16, column: 13, scope: !40)
!48 = !DILocation(line: 16, column: 16, scope: !40)
!49 = !DILocation(line: 16, column: 12, scope: !40)
!50 = !DILocation(line: 17, column: 24, scope: !40)
!51 = !DILocation(line: 17, column: 19, scope: !40)
!52 = !DILocation(line: 17, column: 13, scope: !40)
!53 = !DILocation(line: 17, column: 16, scope: !40)
!54 = !DILocation(line: 17, column: 12, scope: !40)
!55 = !DILocation(line: 18, column: 24, scope: !40)
!56 = !DILocation(line: 18, column: 19, scope: !40)
!57 = !DILocation(line: 18, column: 13, scope: !40)
!58 = !DILocation(line: 18, column: 16, scope: !40)
!59 = !DILocation(line: 18, column: 12, scope: !40)
!60 = !DILocation(line: 19, column: 24, scope: !40)
!61 = !DILocation(line: 19, column: 19, scope: !40)
!62 = !DILocation(line: 19, column: 13, scope: !40)
!63 = !DILocation(line: 19, column: 16, scope: !40)
!64 = !DILocation(line: 19, column: 12, scope: !40)
!65 = !DILocation(line: 20, column: 24, scope: !40)
!66 = !DILocation(line: 20, column: 19, scope: !40)
!67 = !DILocation(line: 20, column: 13, scope: !40)
!68 = !DILocation(line: 20, column: 16, scope: !40)
!69 = !DILocation(line: 20, column: 12, scope: !40)
!70 = !DILocation(line: 21, column: 24, scope: !40)
!71 = !DILocation(line: 21, column: 19, scope: !40)
!72 = !DILocation(line: 21, column: 13, scope: !40)
!73 = !DILocation(line: 21, column: 16, scope: !40)
!74 = !DILocation(line: 21, column: 12, scope: !40)
!75 = !DILocation(line: 22, column: 24, scope: !40)
!76 = !DILocation(line: 22, column: 19, scope: !40)
!77 = !DILocation(line: 22, column: 13, scope: !40)
!78 = !DILocation(line: 22, column: 16, scope: !40)
!79 = !DILocation(line: 23, column: 4, scope: !40)
!80 = !DILocation(line: 23, column: 11, scope: !38)
!81 = !DILocation(line: 23, column: 14, scope: !38)
!82 = distinct !{!82, !37, !83, !84}
!83 = !DILocation(line: 23, column: 16, scope: !38)
!84 = !{!"llvm.loop.mustprogress"}
!85 = !DILocation(line: 24, column: 3, scope: !38)
!86 = !DILocation(line: 25, column: 2, scope: !16)
!87 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 27, type: !88, scopeLine: 27, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!88 = !DISubroutineType(types: !89)
!89 = !{!19}
!90 = !DILocalVariable(name: "Array", scope: !87, file: !2, line: 28, type: !91)
!91 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 1600, elements: !92)
!92 = !{!93}
!93 = !DISubrange(count: 100)
!94 = !DILocation(line: 28, column: 8, scope: !87)
!95 = !DILocalVariable(name: "Sum", scope: !87, file: !2, line: 29, type: !21)
!96 = !DILocation(line: 29, column: 8, scope: !87)
!97 = !DILocalVariable(name: "i", scope: !87, file: !2, line: 30, type: !19)
!98 = !DILocation(line: 30, column: 6, scope: !87)
!99 = !DILocation(line: 32, column: 9, scope: !100)
!100 = distinct !DILexicalBlock(scope: !87, file: !2, line: 32, column: 2)
!101 = !DILocation(line: 32, column: 7, scope: !100)
!102 = !DILocation(line: 32, column: 14, scope: !103)
!103 = distinct !DILexicalBlock(scope: !100, file: !2, line: 32, column: 2)
!104 = !DILocation(line: 32, column: 16, scope: !103)
!105 = !DILocation(line: 32, column: 2, scope: !100)
!106 = !DILocation(line: 33, column: 14, scope: !103)
!107 = !DILocation(line: 33, column: 9, scope: !103)
!108 = !DILocation(line: 33, column: 3, scope: !103)
!109 = !DILocation(line: 33, column: 12, scope: !103)
!110 = !DILocation(line: 32, column: 24, scope: !103)
!111 = !DILocation(line: 32, column: 2, scope: !103)
!112 = distinct !{!112, !105, !113, !84}
!113 = !DILocation(line: 33, column: 14, scope: !100)
!114 = !DILocation(line: 35, column: 12, scope: !87)
!115 = !DILocation(line: 35, column: 2, scope: !87)
!116 = !DILocation(line: 37, column: 24, scope: !87)
!117 = !DILocation(line: 37, column: 2, scope: !87)
!118 = !DILocation(line: 38, column: 9, scope: !87)
