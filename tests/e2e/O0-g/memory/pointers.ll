; @source: tests/e2e/src/memory/pointers.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/pointers.c'
source_filename = "tests/e2e/src/memory/pointers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.arr = private unnamed_addr constant [8 x i32] [i32 5, i32 3, i32 8, i32 1, i32 9, i32 2, i32 7, i32 4], align 16
@.str = private unnamed_addr constant [4 x i8] c"%d \00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca [8 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i64, align 8
  %8 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !32)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.arr, i64 32, i1 false), !dbg !32
    #dbg_declare(ptr %3, !33, !DIExpression(), !35)
  store i32 0, ptr %3, align 4, !dbg !35
  br label %9, !dbg !36

9:                                                ; preds = %43, %0
  %10 = load i32, ptr %3, align 4, !dbg !37
  %11 = icmp slt i32 %10, 8, !dbg !39
  br i1 %11, label %12, label %46, !dbg !40

12:                                               ; preds = %9
    #dbg_declare(ptr %4, !41, !DIExpression(), !43)
  store i32 0, ptr %4, align 4, !dbg !43
  br label %13, !dbg !44

13:                                               ; preds = %39, %12
  %14 = load i32, ptr %4, align 4, !dbg !45
  %15 = add nsw i32 %14, 1, !dbg !47
  %16 = load i32, ptr %3, align 4, !dbg !48
  %17 = sub nsw i32 8, %16, !dbg !49
  %18 = icmp slt i32 %15, %17, !dbg !50
  br i1 %18, label %19, label %42, !dbg !51

19:                                               ; preds = %13
  %20 = load i32, ptr %4, align 4, !dbg !52
  %21 = sext i32 %20 to i64, !dbg !54
  %22 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %21, !dbg !54
  %23 = load i32, ptr %22, align 4, !dbg !54
  %24 = load i32, ptr %4, align 4, !dbg !55
  %25 = add nsw i32 %24, 1, !dbg !56
  %26 = sext i32 %25 to i64, !dbg !57
  %27 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %26, !dbg !57
  %28 = load i32, ptr %27, align 4, !dbg !57
  %29 = icmp sgt i32 %23, %28, !dbg !58
  br i1 %29, label %30, label %38, !dbg !58

30:                                               ; preds = %19
  %31 = load i32, ptr %4, align 4, !dbg !59
  %32 = sext i32 %31 to i64, !dbg !60
  %33 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %32, !dbg !60
  %34 = load i32, ptr %4, align 4, !dbg !61
  %35 = add nsw i32 %34, 1, !dbg !62
  %36 = sext i32 %35 to i64, !dbg !63
  %37 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 %36, !dbg !63
  call void @swap(ptr noundef %33, ptr noundef %37), !dbg !64
  br label %38, !dbg !64

38:                                               ; preds = %30, %19
  br label %39, !dbg !65

39:                                               ; preds = %38
  %40 = load i32, ptr %4, align 4, !dbg !66
  %41 = add nsw i32 %40, 1, !dbg !66
  store i32 %41, ptr %4, align 4, !dbg !66
  br label %13, !dbg !67, !llvm.loop !68

42:                                               ; preds = %13
  br label %43, !dbg !69

43:                                               ; preds = %42
  %44 = load i32, ptr %3, align 4, !dbg !71
  %45 = add nsw i32 %44, 1, !dbg !71
  store i32 %45, ptr %3, align 4, !dbg !71
  br label %9, !dbg !72, !llvm.loop !73

46:                                               ; preds = %9
    #dbg_declare(ptr %5, !75, !DIExpression(), !77)
  %47 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 0, !dbg !78
  store ptr %47, ptr %5, align 8, !dbg !77
    #dbg_declare(ptr %6, !79, !DIExpression(), !80)
  %48 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 0, !dbg !81
  %49 = getelementptr inbounds i32, ptr %48, i64 8, !dbg !82
  store ptr %49, ptr %6, align 8, !dbg !80
    #dbg_declare(ptr %7, !83, !DIExpression(), !85)
  %50 = load ptr, ptr %6, align 8, !dbg !86
  %51 = load ptr, ptr %5, align 8, !dbg !87
  %52 = ptrtoint ptr %50 to i64, !dbg !88
  %53 = ptrtoint ptr %51 to i64, !dbg !88
  %54 = sub i64 %52, %53, !dbg !88
  %55 = sdiv exact i64 %54, 4, !dbg !88
  store i64 %55, ptr %7, align 8, !dbg !85
  br label %56, !dbg !89

56:                                               ; preds = %60, %46
  %57 = load ptr, ptr %5, align 8, !dbg !90
  %58 = load ptr, ptr %6, align 8, !dbg !91
  %59 = icmp ult ptr %57, %58, !dbg !92
  br i1 %59, label %60, label %65, !dbg !89

60:                                               ; preds = %56
  %61 = load ptr, ptr %5, align 8, !dbg !93
  %62 = getelementptr inbounds nuw i32, ptr %61, i32 1, !dbg !93
  store ptr %62, ptr %5, align 8, !dbg !93
  %63 = load i32, ptr %61, align 4, !dbg !94
  %64 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %63), !dbg !95
  br label %56, !dbg !89, !llvm.loop !96

65:                                               ; preds = %56
  %66 = load i64, ptr %7, align 8, !dbg !98
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %66), !dbg !99
    #dbg_declare(ptr %8, !100, !DIExpression(), !102)
  store ptr %5, ptr %8, align 8, !dbg !102
  %68 = getelementptr inbounds [8 x i32], ptr %2, i64 0, i64 0, !dbg !103
  %69 = getelementptr inbounds i32, ptr %68, i64 3, !dbg !104
  %70 = load ptr, ptr %8, align 8, !dbg !105
  store ptr %69, ptr %70, align 8, !dbg !106
  %71 = load ptr, ptr %8, align 8, !dbg !107
  %72 = load ptr, ptr %71, align 8, !dbg !108
  %73 = load i32, ptr %72, align 4, !dbg !109
  %74 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %73), !dbg !110
  ret i32 0, !dbg !111
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define internal void @swap(ptr noundef %0, ptr noundef %1) #0 !dbg !112 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !115, !DIExpression(), !116)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !117, !DIExpression(), !118)
    #dbg_declare(ptr %5, !119, !DIExpression(), !120)
  %6 = load ptr, ptr %3, align 8, !dbg !121
  %7 = load i32, ptr %6, align 4, !dbg !122
  store i32 %7, ptr %5, align 4, !dbg !120
  %8 = load ptr, ptr %4, align 8, !dbg !123
  %9 = load i32, ptr %8, align 4, !dbg !124
  %10 = load ptr, ptr %3, align 8, !dbg !125
  store i32 %9, ptr %10, align 4, !dbg !126
  %11 = load i32, ptr %5, align 4, !dbg !127
  %12 = load ptr, ptr %4, align 8, !dbg !128
  store i32 %11, ptr %12, align 4, !dbg !129
  ret void, !dbg !130
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/pointers.c", directory: ".", checksumkind: CSK_MD5, checksum: "3723e28367a65ea808baaff34919f6ab")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !15, splitDebugInlining: false, nameTableKind: None)
!15 = !{!0, !7, !12}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !24, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{!26}
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !{}
!28 = !DILocalVariable(name: "arr", scope: !23, file: !2, line: 4, type: !29)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 256, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 8)
!32 = !DILocation(line: 4, column: 7, scope: !23)
!33 = !DILocalVariable(name: "i", scope: !34, file: !2, line: 5, type: !26)
!34 = distinct !DILexicalBlock(scope: !23, file: !2, line: 5, column: 3)
!35 = !DILocation(line: 5, column: 12, scope: !34)
!36 = !DILocation(line: 5, column: 8, scope: !34)
!37 = !DILocation(line: 5, column: 19, scope: !38)
!38 = distinct !DILexicalBlock(scope: !34, file: !2, line: 5, column: 3)
!39 = !DILocation(line: 5, column: 21, scope: !38)
!40 = !DILocation(line: 5, column: 3, scope: !34)
!41 = !DILocalVariable(name: "j", scope: !42, file: !2, line: 6, type: !26)
!42 = distinct !DILexicalBlock(scope: !38, file: !2, line: 6, column: 5)
!43 = !DILocation(line: 6, column: 14, scope: !42)
!44 = !DILocation(line: 6, column: 10, scope: !42)
!45 = !DILocation(line: 6, column: 21, scope: !46)
!46 = distinct !DILexicalBlock(scope: !42, file: !2, line: 6, column: 5)
!47 = !DILocation(line: 6, column: 23, scope: !46)
!48 = !DILocation(line: 6, column: 33, scope: !46)
!49 = !DILocation(line: 6, column: 31, scope: !46)
!50 = !DILocation(line: 6, column: 27, scope: !46)
!51 = !DILocation(line: 6, column: 5, scope: !42)
!52 = !DILocation(line: 7, column: 15, scope: !53)
!53 = distinct !DILexicalBlock(scope: !46, file: !2, line: 7, column: 11)
!54 = !DILocation(line: 7, column: 11, scope: !53)
!55 = !DILocation(line: 7, column: 24, scope: !53)
!56 = !DILocation(line: 7, column: 26, scope: !53)
!57 = !DILocation(line: 7, column: 20, scope: !53)
!58 = !DILocation(line: 7, column: 18, scope: !53)
!59 = !DILocation(line: 7, column: 42, scope: !53)
!60 = !DILocation(line: 7, column: 38, scope: !53)
!61 = !DILocation(line: 7, column: 51, scope: !53)
!62 = !DILocation(line: 7, column: 53, scope: !53)
!63 = !DILocation(line: 7, column: 47, scope: !53)
!64 = !DILocation(line: 7, column: 32, scope: !53)
!65 = !DILocation(line: 7, column: 29, scope: !53)
!66 = !DILocation(line: 6, column: 37, scope: !46)
!67 = !DILocation(line: 6, column: 5, scope: !46)
!68 = distinct !{!68, !51, !69, !70}
!69 = !DILocation(line: 7, column: 57, scope: !42)
!70 = !{!"llvm.loop.mustprogress"}
!71 = !DILocation(line: 5, column: 27, scope: !38)
!72 = !DILocation(line: 5, column: 3, scope: !38)
!73 = distinct !{!73, !40, !74, !70}
!74 = !DILocation(line: 7, column: 57, scope: !34)
!75 = !DILocalVariable(name: "p", scope: !23, file: !2, line: 8, type: !76)
!76 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!77 = !DILocation(line: 8, column: 8, scope: !23)
!78 = !DILocation(line: 8, column: 12, scope: !23)
!79 = !DILocalVariable(name: "end", scope: !23, file: !2, line: 8, type: !76)
!80 = !DILocation(line: 8, column: 18, scope: !23)
!81 = !DILocation(line: 8, column: 24, scope: !23)
!82 = !DILocation(line: 8, column: 28, scope: !23)
!83 = !DILocalVariable(name: "d", scope: !23, file: !2, line: 9, type: !84)
!84 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!85 = !DILocation(line: 9, column: 8, scope: !23)
!86 = !DILocation(line: 9, column: 12, scope: !23)
!87 = !DILocation(line: 9, column: 18, scope: !23)
!88 = !DILocation(line: 9, column: 16, scope: !23)
!89 = !DILocation(line: 10, column: 3, scope: !23)
!90 = !DILocation(line: 10, column: 10, scope: !23)
!91 = !DILocation(line: 10, column: 14, scope: !23)
!92 = !DILocation(line: 10, column: 12, scope: !23)
!93 = !DILocation(line: 10, column: 35, scope: !23)
!94 = !DILocation(line: 10, column: 33, scope: !23)
!95 = !DILocation(line: 10, column: 19, scope: !23)
!96 = distinct !{!96, !89, !97, !70}
!97 = !DILocation(line: 10, column: 37, scope: !23)
!98 = !DILocation(line: 11, column: 19, scope: !23)
!99 = !DILocation(line: 11, column: 3, scope: !23)
!100 = !DILocalVariable(name: "pp", scope: !23, file: !2, line: 12, type: !101)
!101 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !76, size: 64)
!102 = !DILocation(line: 12, column: 9, scope: !23)
!103 = !DILocation(line: 13, column: 9, scope: !23)
!104 = !DILocation(line: 13, column: 13, scope: !23)
!105 = !DILocation(line: 13, column: 4, scope: !23)
!106 = !DILocation(line: 13, column: 7, scope: !23)
!107 = !DILocation(line: 14, column: 20, scope: !23)
!108 = !DILocation(line: 14, column: 19, scope: !23)
!109 = !DILocation(line: 14, column: 18, scope: !23)
!110 = !DILocation(line: 14, column: 3, scope: !23)
!111 = !DILocation(line: 15, column: 3, scope: !23)
!112 = distinct !DISubprogram(name: "swap", scope: !2, file: !2, line: 2, type: !113, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !27)
!113 = !DISubroutineType(types: !114)
!114 = !{null, !76, !76}
!115 = !DILocalVariable(name: "a", arg: 1, scope: !112, file: !2, line: 2, type: !76)
!116 = !DILocation(line: 2, column: 23, scope: !112)
!117 = !DILocalVariable(name: "b", arg: 2, scope: !112, file: !2, line: 2, type: !76)
!118 = !DILocation(line: 2, column: 31, scope: !112)
!119 = !DILocalVariable(name: "t", scope: !112, file: !2, line: 2, type: !26)
!120 = !DILocation(line: 2, column: 40, scope: !112)
!121 = !DILocation(line: 2, column: 45, scope: !112)
!122 = !DILocation(line: 2, column: 44, scope: !112)
!123 = !DILocation(line: 2, column: 54, scope: !112)
!124 = !DILocation(line: 2, column: 53, scope: !112)
!125 = !DILocation(line: 2, column: 49, scope: !112)
!126 = !DILocation(line: 2, column: 51, scope: !112)
!127 = !DILocation(line: 2, column: 62, scope: !112)
!128 = !DILocation(line: 2, column: 58, scope: !112)
!129 = !DILocation(line: 2, column: 60, scope: !112)
!130 = !DILocation(line: 2, column: 65, scope: !112)
