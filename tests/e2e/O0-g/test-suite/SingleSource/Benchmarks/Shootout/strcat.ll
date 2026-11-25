; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [14 x i8] c"calloc strbuf\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [15 x i8] c"realloc strbuf\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [7 x i8] c"hello\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !17

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !33 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !39, !DIExpression(), !40)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !41, !DIExpression(), !42)
    #dbg_declare(ptr %6, !43, !DIExpression(), !44)
  %12 = load i32, ptr %4, align 4, !dbg !45
  %13 = icmp eq i32 %12, 2, !dbg !46
  br i1 %13, label %14, label %19, !dbg !47

14:                                               ; preds = %2
  %15 = load ptr, ptr %5, align 8, !dbg !48
  %16 = getelementptr inbounds ptr, ptr %15, i64 1, !dbg !48
  %17 = load ptr, ptr %16, align 8, !dbg !48
  %18 = call i32 @atoi(ptr noundef %17) #8, !dbg !49
  br label %20, !dbg !47

19:                                               ; preds = %2
  br label %20, !dbg !47

20:                                               ; preds = %19, %14
  %21 = phi i32 [ %18, %14 ], [ 10000000, %19 ], !dbg !47
  store i32 %21, ptr %6, align 4, !dbg !44
    #dbg_declare(ptr %7, !50, !DIExpression(), !51)
    #dbg_declare(ptr %8, !52, !DIExpression(), !53)
  store i32 32, ptr %8, align 4, !dbg !53
    #dbg_declare(ptr %9, !54, !DIExpression(), !55)
  %22 = load i32, ptr %8, align 4, !dbg !56
  %23 = sext i32 %22 to i64, !dbg !56
  %24 = call noalias ptr @calloc(i64 noundef 1, i64 noundef %23) #9, !dbg !57
  store ptr %24, ptr %9, align 8, !dbg !55
    #dbg_declare(ptr %10, !58, !DIExpression(), !59)
  %25 = load ptr, ptr %9, align 8, !dbg !60
  store ptr %25, ptr %10, align 8, !dbg !59
    #dbg_declare(ptr %11, !61, !DIExpression(), !62)
  store i32 6, ptr %11, align 4, !dbg !62
  %26 = load ptr, ptr %9, align 8, !dbg !63
  %27 = icmp ne ptr %26, null, !dbg !63
  br i1 %27, label %29, label %28, !dbg !65

28:                                               ; preds = %20
  call void @perror(ptr noundef @.str) #10, !dbg !66
  call void @exit(i32 noundef 1) #11, !dbg !68
  unreachable, !dbg !68

29:                                               ; preds = %20
  store i32 0, ptr %7, align 4, !dbg !69
  br label %30, !dbg !71

30:                                               ; preds = %69, %29
  %31 = load i32, ptr %7, align 4, !dbg !72
  %32 = load i32, ptr %6, align 4, !dbg !74
  %33 = icmp slt i32 %31, %32, !dbg !75
  br i1 %33, label %34, label %72, !dbg !76

34:                                               ; preds = %30
  %35 = load ptr, ptr %9, align 8, !dbg !77
  %36 = load i32, ptr %8, align 4, !dbg !80
  %37 = sext i32 %36 to i64, !dbg !81
  %38 = getelementptr inbounds i8, ptr %35, i64 %37, !dbg !81
  %39 = load ptr, ptr %10, align 8, !dbg !82
  %40 = ptrtoint ptr %38 to i64, !dbg !83
  %41 = ptrtoint ptr %39 to i64, !dbg !83
  %42 = sub i64 %40, %41, !dbg !83
  %43 = load i32, ptr %11, align 4, !dbg !84
  %44 = add nsw i32 %43, 1, !dbg !85
  %45 = sext i32 %44 to i64, !dbg !86
  %46 = icmp slt i64 %42, %45, !dbg !87
  br i1 %46, label %47, label %62, !dbg !87

47:                                               ; preds = %34
  %48 = load i32, ptr %8, align 4, !dbg !88
  %49 = mul nsw i32 2, %48, !dbg !90
  store i32 %49, ptr %8, align 4, !dbg !91
  %50 = load ptr, ptr %9, align 8, !dbg !92
  %51 = load i32, ptr %8, align 4, !dbg !93
  %52 = sext i32 %51 to i64, !dbg !93
  %53 = call ptr @realloc(ptr noundef %50, i64 noundef %52) #12, !dbg !94
  store ptr %53, ptr %9, align 8, !dbg !95
  %54 = load ptr, ptr %9, align 8, !dbg !96
  %55 = icmp ne ptr %54, null, !dbg !96
  br i1 %55, label %57, label %56, !dbg !98

56:                                               ; preds = %47
  call void @perror(ptr noundef @.str.1) #10, !dbg !99
  call void @exit(i32 noundef 1) #11, !dbg !101
  unreachable, !dbg !101

57:                                               ; preds = %47
  %58 = load ptr, ptr %9, align 8, !dbg !102
  %59 = load ptr, ptr %9, align 8, !dbg !103
  %60 = call i64 @strlen(ptr noundef %59) #8, !dbg !104
  %61 = getelementptr inbounds nuw i8, ptr %58, i64 %60, !dbg !105
  store ptr %61, ptr %10, align 8, !dbg !106
  br label %62, !dbg !107

62:                                               ; preds = %57, %34
  %63 = load ptr, ptr %10, align 8, !dbg !108
  %64 = call ptr @strcat(ptr noundef %63, ptr noundef @.str.2) #13, !dbg !109
  %65 = load i32, ptr %11, align 4, !dbg !110
  %66 = load ptr, ptr %10, align 8, !dbg !111
  %67 = sext i32 %65 to i64, !dbg !111
  %68 = getelementptr inbounds i8, ptr %66, i64 %67, !dbg !111
  store ptr %68, ptr %10, align 8, !dbg !111
  br label %69, !dbg !112

69:                                               ; preds = %62
  %70 = load i32, ptr %7, align 4, !dbg !113
  %71 = add nsw i32 %70, 1, !dbg !113
  store i32 %71, ptr %7, align 4, !dbg !113
  br label %30, !dbg !114, !llvm.loop !115

72:                                               ; preds = %30
  %73 = load ptr, ptr %9, align 8, !dbg !118
  %74 = call i64 @strlen(ptr noundef %73) #8, !dbg !119
  %75 = trunc i64 %74 to i32, !dbg !120
  %76 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %75), !dbg !121
  %77 = load ptr, ptr %9, align 8, !dbg !122
  call void @free(ptr noundef %77) #13, !dbg !123
  ret i32 0, !dbg !124
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

; Function Attrs: nounwind allocsize(0,1)
declare noalias ptr @calloc(i64 noundef, i64 noundef) #2

; Function Attrs: cold
declare void @perror(ptr noundef) #3

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #4

; Function Attrs: nounwind allocsize(1)
declare ptr @realloc(ptr noundef, i64 noundef) #5

; Function Attrs: nounwind willreturn memory(read)
declare i64 @strlen(ptr noundef) #1

; Function Attrs: nounwind
declare ptr @strcat(ptr noundef, ptr noundef) #6

declare i32 @printf(ptr noundef, ...) #7

; Function Attrs: nounwind
declare void @free(ptr noundef) #6

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind allocsize(0,1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { cold "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind allocsize(1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nounwind willreturn memory(read) }
attributes #9 = { nounwind allocsize(0,1) }
attributes #10 = { cold }
attributes #11 = { noreturn nounwind }
attributes #12 = { nounwind allocsize(1) }
attributes #13 = { nounwind }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!26, !27, !28, !29, !30, !31}
!llvm.ident = !{!32}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c", directory: ".", checksumkind: CSK_MD5, checksum: "0589f3960eb00cd1ac7866f577da1c82")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 15)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 29, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 32, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 4)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !23, globals: !25, splitDebugInlining: false, nameTableKind: None)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{!0, !7, !12, !17}
!26 = !{i32 7, !"Dwarf Version", i32 5}
!27 = !{i32 2, !"Debug Info Version", i32 3}
!28 = !{i32 8, !"PIC Level", i32 2}
!29 = !{i32 7, !"PIE Level", i32 2}
!30 = !{i32 7, !"uwtable", i32 2}
!31 = !{i32 7, !"frame-pointer", i32 2}
!32 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!33 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !34, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !22, retainedNodes: !38)
!34 = !DISubroutineType(types: !35)
!35 = !{!24, !24, !36}
!36 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !37, size: 64)
!37 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!38 = !{}
!39 = !DILocalVariable(name: "argc", arg: 1, scope: !33, file: !2, line: 13, type: !24)
!40 = !DILocation(line: 13, column: 10, scope: !33)
!41 = !DILocalVariable(name: "argv", arg: 2, scope: !33, file: !2, line: 13, type: !36)
!42 = !DILocation(line: 13, column: 22, scope: !33)
!43 = !DILocalVariable(name: "n", scope: !33, file: !2, line: 14, type: !24)
!44 = !DILocation(line: 14, column: 9, scope: !33)
!45 = !DILocation(line: 14, column: 15, scope: !33)
!46 = !DILocation(line: 14, column: 20, scope: !33)
!47 = !DILocation(line: 14, column: 14, scope: !33)
!48 = !DILocation(line: 14, column: 33, scope: !33)
!49 = !DILocation(line: 14, column: 28, scope: !33)
!50 = !DILocalVariable(name: "i", scope: !33, file: !2, line: 15, type: !24)
!51 = !DILocation(line: 15, column: 9, scope: !33)
!52 = !DILocalVariable(name: "buflen", scope: !33, file: !2, line: 15, type: !24)
!53 = !DILocation(line: 15, column: 12, scope: !33)
!54 = !DILocalVariable(name: "strbuf", scope: !33, file: !2, line: 16, type: !37)
!55 = !DILocation(line: 16, column: 11, scope: !33)
!56 = !DILocation(line: 16, column: 41, scope: !33)
!57 = !DILocation(line: 16, column: 20, scope: !33)
!58 = !DILocalVariable(name: "strend", scope: !33, file: !2, line: 17, type: !37)
!59 = !DILocation(line: 17, column: 11, scope: !33)
!60 = !DILocation(line: 17, column: 20, scope: !33)
!61 = !DILocalVariable(name: "stufflen", scope: !33, file: !2, line: 18, type: !24)
!62 = !DILocation(line: 18, column: 9, scope: !33)
!63 = !DILocation(line: 20, column: 10, scope: !64)
!64 = distinct !DILexicalBlock(scope: !33, file: !2, line: 20, column: 9)
!65 = !DILocation(line: 20, column: 9, scope: !64)
!66 = !DILocation(line: 20, column: 20, scope: !67)
!67 = distinct !DILexicalBlock(scope: !64, file: !2, line: 20, column: 18)
!68 = !DILocation(line: 20, column: 45, scope: !67)
!69 = !DILocation(line: 21, column: 11, scope: !70)
!70 = distinct !DILexicalBlock(scope: !33, file: !2, line: 21, column: 5)
!71 = !DILocation(line: 21, column: 10, scope: !70)
!72 = !DILocation(line: 21, column: 15, scope: !73)
!73 = distinct !DILexicalBlock(scope: !70, file: !2, line: 21, column: 5)
!74 = !DILocation(line: 21, column: 17, scope: !73)
!75 = !DILocation(line: 21, column: 16, scope: !73)
!76 = !DILocation(line: 21, column: 5, scope: !70)
!77 = !DILocation(line: 22, column: 8, scope: !78)
!78 = distinct !DILexicalBlock(scope: !79, file: !2, line: 22, column: 6)
!79 = distinct !DILexicalBlock(scope: !73, file: !2, line: 21, column: 25)
!80 = !DILocation(line: 22, column: 15, scope: !78)
!81 = !DILocation(line: 22, column: 14, scope: !78)
!82 = !DILocation(line: 22, column: 23, scope: !78)
!83 = !DILocation(line: 22, column: 22, scope: !78)
!84 = !DILocation(line: 22, column: 34, scope: !78)
!85 = !DILocation(line: 22, column: 42, scope: !78)
!86 = !DILocation(line: 22, column: 33, scope: !78)
!87 = !DILocation(line: 22, column: 31, scope: !78)
!88 = !DILocation(line: 23, column: 17, scope: !89)
!89 = distinct !DILexicalBlock(scope: !78, file: !2, line: 22, column: 47)
!90 = !DILocation(line: 23, column: 16, scope: !89)
!91 = !DILocation(line: 23, column: 13, scope: !89)
!92 = !DILocation(line: 24, column: 23, scope: !89)
!93 = !DILocation(line: 24, column: 31, scope: !89)
!94 = !DILocation(line: 24, column: 15, scope: !89)
!95 = !DILocation(line: 24, column: 13, scope: !89)
!96 = !DILocation(line: 25, column: 11, scope: !97)
!97 = distinct !DILexicalBlock(scope: !89, file: !2, line: 25, column: 10)
!98 = !DILocation(line: 25, column: 10, scope: !97)
!99 = !DILocation(line: 25, column: 21, scope: !100)
!100 = distinct !DILexicalBlock(scope: !97, file: !2, line: 25, column: 19)
!101 = !DILocation(line: 25, column: 47, scope: !100)
!102 = !DILocation(line: 26, column: 15, scope: !89)
!103 = !DILocation(line: 26, column: 31, scope: !89)
!104 = !DILocation(line: 26, column: 24, scope: !89)
!105 = !DILocation(line: 26, column: 22, scope: !89)
!106 = !DILocation(line: 26, column: 13, scope: !89)
!107 = !DILocation(line: 27, column: 2, scope: !89)
!108 = !DILocation(line: 29, column: 9, scope: !79)
!109 = !DILocation(line: 29, column: 2, scope: !79)
!110 = !DILocation(line: 30, column: 12, scope: !79)
!111 = !DILocation(line: 30, column: 9, scope: !79)
!112 = !DILocation(line: 31, column: 5, scope: !79)
!113 = !DILocation(line: 21, column: 21, scope: !73)
!114 = !DILocation(line: 21, column: 5, scope: !73)
!115 = distinct !{!115, !76, !116, !117}
!116 = !DILocation(line: 31, column: 5, scope: !70)
!117 = !{!"llvm.loop.mustprogress"}
!118 = !DILocation(line: 32, column: 32, scope: !33)
!119 = !DILocation(line: 32, column: 25, scope: !33)
!120 = !DILocation(line: 32, column: 20, scope: !33)
!121 = !DILocation(line: 32, column: 5, scope: !33)
!122 = !DILocation(line: 33, column: 10, scope: !33)
!123 = !DILocation(line: 33, column: 5, scope: !33)
!124 = !DILocation(line: 35, column: 5, scope: !33)
