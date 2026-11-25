; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !19 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !25, !DIExpression(), !26)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !27, !DIExpression(), !28)
    #dbg_declare(ptr %6, !29, !DIExpression(), !30)
  %11 = load i32, ptr %4, align 4, !dbg !31
  %12 = icmp eq i32 %11, 2, !dbg !32
  br i1 %12, label %13, label %18, !dbg !33

13:                                               ; preds = %2
  %14 = load ptr, ptr %5, align 8, !dbg !34
  %15 = getelementptr inbounds ptr, ptr %14, i64 1, !dbg !34
  %16 = load ptr, ptr %15, align 8, !dbg !34
  %17 = call i32 @atoi(ptr noundef %16) #5, !dbg !35
  br label %19, !dbg !33

18:                                               ; preds = %2
  br label %19, !dbg !33

19:                                               ; preds = %18, %13
  %20 = phi i32 [ %17, %13 ], [ 1500000, %18 ], !dbg !33
  store i32 %20, ptr %6, align 4, !dbg !30
    #dbg_declare(ptr %7, !36, !DIExpression(), !37)
    #dbg_declare(ptr %8, !38, !DIExpression(), !39)
    #dbg_declare(ptr %9, !40, !DIExpression(), !41)
    #dbg_declare(ptr %10, !42, !DIExpression(), !43)
  %21 = load i32, ptr %6, align 4, !dbg !44
  %22 = sext i32 %21 to i64, !dbg !44
  %23 = call noalias ptr @calloc(i64 noundef %22, i64 noundef 4) #6, !dbg !45
  store ptr %23, ptr %9, align 8, !dbg !46
  %24 = load i32, ptr %6, align 4, !dbg !47
  %25 = sext i32 %24 to i64, !dbg !47
  %26 = call noalias ptr @calloc(i64 noundef %25, i64 noundef 4) #6, !dbg !48
  store ptr %26, ptr %10, align 8, !dbg !49
  store i32 0, ptr %7, align 4, !dbg !50
  br label %27, !dbg !52

27:                                               ; preds = %38, %19
  %28 = load i32, ptr %7, align 4, !dbg !53
  %29 = load i32, ptr %6, align 4, !dbg !55
  %30 = icmp slt i32 %28, %29, !dbg !56
  br i1 %30, label %31, label %41, !dbg !57

31:                                               ; preds = %27
  %32 = load i32, ptr %7, align 4, !dbg !58
  %33 = add nsw i32 %32, 1, !dbg !60
  %34 = load ptr, ptr %9, align 8, !dbg !61
  %35 = load i32, ptr %7, align 4, !dbg !62
  %36 = sext i32 %35 to i64, !dbg !61
  %37 = getelementptr inbounds i32, ptr %34, i64 %36, !dbg !61
  store i32 %33, ptr %37, align 4, !dbg !63
  br label %38, !dbg !64

38:                                               ; preds = %31
  %39 = load i32, ptr %7, align 4, !dbg !65
  %40 = add nsw i32 %39, 1, !dbg !65
  store i32 %40, ptr %7, align 4, !dbg !65
  br label %27, !dbg !66, !llvm.loop !67

41:                                               ; preds = %27
  store i32 0, ptr %8, align 4, !dbg !70
  br label %42, !dbg !72

42:                                               ; preds = %67, %41
  %43 = load i32, ptr %8, align 4, !dbg !73
  %44 = icmp slt i32 %43, 1000, !dbg !75
  br i1 %44, label %45, label %70, !dbg !76

45:                                               ; preds = %42
  %46 = load i32, ptr %6, align 4, !dbg !77
  %47 = sub nsw i32 %46, 1, !dbg !80
  store i32 %47, ptr %7, align 4, !dbg !81
  br label %48, !dbg !82

48:                                               ; preds = %63, %45
  %49 = load i32, ptr %7, align 4, !dbg !83
  %50 = icmp sge i32 %49, 0, !dbg !85
  br i1 %50, label %51, label %66, !dbg !86

51:                                               ; preds = %48
  %52 = load ptr, ptr %9, align 8, !dbg !87
  %53 = load i32, ptr %7, align 4, !dbg !89
  %54 = sext i32 %53 to i64, !dbg !87
  %55 = getelementptr inbounds i32, ptr %52, i64 %54, !dbg !87
  %56 = load i32, ptr %55, align 4, !dbg !87
  %57 = load ptr, ptr %10, align 8, !dbg !90
  %58 = load i32, ptr %7, align 4, !dbg !91
  %59 = sext i32 %58 to i64, !dbg !90
  %60 = getelementptr inbounds i32, ptr %57, i64 %59, !dbg !90
  %61 = load i32, ptr %60, align 4, !dbg !92
  %62 = add nsw i32 %61, %56, !dbg !92
  store i32 %62, ptr %60, align 4, !dbg !92
  br label %63, !dbg !93

63:                                               ; preds = %51
  %64 = load i32, ptr %7, align 4, !dbg !94
  %65 = add nsw i32 %64, -1, !dbg !94
  store i32 %65, ptr %7, align 4, !dbg !94
  br label %48, !dbg !95, !llvm.loop !96

66:                                               ; preds = %48
  br label %67, !dbg !98

67:                                               ; preds = %66
  %68 = load i32, ptr %8, align 4, !dbg !99
  %69 = add nsw i32 %68, 1, !dbg !99
  store i32 %69, ptr %8, align 4, !dbg !99
  br label %42, !dbg !100, !llvm.loop !101

70:                                               ; preds = %42
  %71 = load ptr, ptr %10, align 8, !dbg !103
  %72 = getelementptr inbounds i32, ptr %71, i64 0, !dbg !103
  %73 = load i32, ptr %72, align 4, !dbg !103
  %74 = load ptr, ptr %10, align 8, !dbg !104
  %75 = load i32, ptr %6, align 4, !dbg !105
  %76 = sub nsw i32 %75, 1, !dbg !106
  %77 = sext i32 %76 to i64, !dbg !104
  %78 = getelementptr inbounds i32, ptr %74, i64 %77, !dbg !104
  %79 = load i32, ptr %78, align 4, !dbg !104
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %73, i32 noundef %79), !dbg !107
  %81 = load ptr, ptr %9, align 8, !dbg !108
  call void @free(ptr noundef %81) #7, !dbg !109
  %82 = load ptr, ptr %10, align 8, !dbg !110
  call void @free(ptr noundef %82) #7, !dbg !111
  ret i32 0, !dbg !112
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

; Function Attrs: nounwind allocsize(0,1)
declare noalias ptr @calloc(i64 noundef, i64 noundef) #2

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind
declare void @free(ptr noundef) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind allocsize(0,1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind willreturn memory(read) }
attributes #6 = { nounwind allocsize(0,1) }
attributes #7 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!12, !13, !14, !15, !16, !17}
!llvm.ident = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ary3.c", directory: ".", checksumkind: CSK_MD5, checksum: "b74f559392ba941c64c9a558548118f5")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !11, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!10 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!11 = !{!0}
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{i32 7, !"frame-pointer", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !20, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!20 = !DISubroutineType(types: !21)
!21 = !{!10, !10, !22}
!22 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!24 = !{}
!25 = !DILocalVariable(name: "argc", arg: 1, scope: !19, file: !2, line: 17, type: !10)
!26 = !DILocation(line: 17, column: 14, scope: !19)
!27 = !DILocalVariable(name: "argv", arg: 2, scope: !19, file: !2, line: 17, type: !22)
!28 = !DILocation(line: 17, column: 26, scope: !19)
!29 = !DILocalVariable(name: "n", scope: !19, file: !2, line: 23, type: !10)
!30 = !DILocation(line: 23, column: 7, scope: !19)
!31 = !DILocation(line: 23, column: 13, scope: !19)
!32 = !DILocation(line: 23, column: 18, scope: !19)
!33 = !DILocation(line: 23, column: 12, scope: !19)
!34 = !DILocation(line: 23, column: 31, scope: !19)
!35 = !DILocation(line: 23, column: 26, scope: !19)
!36 = !DILocalVariable(name: "i", scope: !19, file: !2, line: 24, type: !10)
!37 = !DILocation(line: 24, column: 7, scope: !19)
!38 = !DILocalVariable(name: "k", scope: !19, file: !2, line: 24, type: !10)
!39 = !DILocation(line: 24, column: 10, scope: !19)
!40 = !DILocalVariable(name: "x", scope: !19, file: !2, line: 24, type: !9)
!41 = !DILocation(line: 24, column: 14, scope: !19)
!42 = !DILocalVariable(name: "y", scope: !19, file: !2, line: 24, type: !9)
!43 = !DILocation(line: 24, column: 18, scope: !19)
!44 = !DILocation(line: 26, column: 22, scope: !19)
!45 = !DILocation(line: 26, column: 15, scope: !19)
!46 = !DILocation(line: 26, column: 5, scope: !19)
!47 = !DILocation(line: 27, column: 22, scope: !19)
!48 = !DILocation(line: 27, column: 15, scope: !19)
!49 = !DILocation(line: 27, column: 5, scope: !19)
!50 = !DILocation(line: 29, column: 10, scope: !51)
!51 = distinct !DILexicalBlock(scope: !19, file: !2, line: 29, column: 3)
!52 = !DILocation(line: 29, column: 8, scope: !51)
!53 = !DILocation(line: 29, column: 15, scope: !54)
!54 = distinct !DILexicalBlock(scope: !51, file: !2, line: 29, column: 3)
!55 = !DILocation(line: 29, column: 19, scope: !54)
!56 = !DILocation(line: 29, column: 17, scope: !54)
!57 = !DILocation(line: 29, column: 3, scope: !51)
!58 = !DILocation(line: 30, column: 12, scope: !59)
!59 = distinct !DILexicalBlock(scope: !54, file: !2, line: 29, column: 27)
!60 = !DILocation(line: 30, column: 14, scope: !59)
!61 = !DILocation(line: 30, column: 5, scope: !59)
!62 = !DILocation(line: 30, column: 7, scope: !59)
!63 = !DILocation(line: 30, column: 10, scope: !59)
!64 = !DILocation(line: 31, column: 3, scope: !59)
!65 = !DILocation(line: 29, column: 23, scope: !54)
!66 = !DILocation(line: 29, column: 3, scope: !54)
!67 = distinct !{!67, !57, !68, !69}
!68 = !DILocation(line: 31, column: 3, scope: !51)
!69 = !{!"llvm.loop.mustprogress"}
!70 = !DILocation(line: 33, column: 9, scope: !71)
!71 = distinct !DILexicalBlock(scope: !19, file: !2, line: 33, column: 3)
!72 = !DILocation(line: 33, column: 8, scope: !71)
!73 = !DILocation(line: 33, column: 13, scope: !74)
!74 = distinct !DILexicalBlock(scope: !71, file: !2, line: 33, column: 3)
!75 = !DILocation(line: 33, column: 14, scope: !74)
!76 = !DILocation(line: 33, column: 3, scope: !71)
!77 = !DILocation(line: 34, column: 14, scope: !78)
!78 = distinct !DILexicalBlock(scope: !79, file: !2, line: 34, column: 5)
!79 = distinct !DILexicalBlock(scope: !74, file: !2, line: 33, column: 26)
!80 = !DILocation(line: 34, column: 15, scope: !78)
!81 = !DILocation(line: 34, column: 12, scope: !78)
!82 = !DILocation(line: 34, column: 10, scope: !78)
!83 = !DILocation(line: 34, column: 19, scope: !84)
!84 = distinct !DILexicalBlock(scope: !78, file: !2, line: 34, column: 5)
!85 = !DILocation(line: 34, column: 21, scope: !84)
!86 = !DILocation(line: 34, column: 5, scope: !78)
!87 = !DILocation(line: 35, column: 15, scope: !88)
!88 = distinct !DILexicalBlock(scope: !84, file: !2, line: 34, column: 32)
!89 = !DILocation(line: 35, column: 17, scope: !88)
!90 = !DILocation(line: 35, column: 7, scope: !88)
!91 = !DILocation(line: 35, column: 9, scope: !88)
!92 = !DILocation(line: 35, column: 12, scope: !88)
!93 = !DILocation(line: 36, column: 5, scope: !88)
!94 = !DILocation(line: 34, column: 28, scope: !84)
!95 = !DILocation(line: 34, column: 5, scope: !84)
!96 = distinct !{!96, !86, !97, !69}
!97 = !DILocation(line: 36, column: 5, scope: !78)
!98 = !DILocation(line: 37, column: 3, scope: !79)
!99 = !DILocation(line: 33, column: 22, scope: !74)
!100 = !DILocation(line: 33, column: 3, scope: !74)
!101 = distinct !{!101, !76, !102, !69}
!102 = !DILocation(line: 37, column: 3, scope: !71)
!103 = !DILocation(line: 39, column: 21, scope: !19)
!104 = !DILocation(line: 39, column: 27, scope: !19)
!105 = !DILocation(line: 39, column: 29, scope: !19)
!106 = !DILocation(line: 39, column: 30, scope: !19)
!107 = !DILocation(line: 39, column: 3, scope: !19)
!108 = !DILocation(line: 41, column: 8, scope: !19)
!109 = !DILocation(line: 41, column: 3, scope: !19)
!110 = !DILocation(line: 42, column: 8, scope: !19)
!111 = !DILocation(line: 42, column: 3, scope: !19)
!112 = !DILocation(line: 44, column: 3, scope: !19)
