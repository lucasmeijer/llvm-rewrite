; @source: tests/e2e/src/calls/function_pointers.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/function_pointers.c'
source_filename = "tests/e2e/src/calls/function_pointers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@table = internal global [3 x ptr] [ptr @add, ptr @sub, ptr @mul], align 16, !dbg !0
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !26 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !30, !DIExpression(), !31)
  store i32 1, ptr %2, align 4, !dbg !31
    #dbg_declare(ptr %3, !32, !DIExpression(), !34)
  store i32 0, ptr %3, align 4, !dbg !34
  br label %4, !dbg !35

4:                                                ; preds = %17, %0
  %5 = load i32, ptr %3, align 4, !dbg !36
  %6 = icmp slt i32 %5, 12, !dbg !38
  br i1 %6, label %7, label %20, !dbg !39

7:                                                ; preds = %4
  %8 = load i32, ptr %3, align 4, !dbg !40
  %9 = srem i32 %8, 3, !dbg !41
  %10 = sext i32 %9 to i64, !dbg !42
  %11 = getelementptr inbounds [3 x ptr], ptr @table, i64 0, i64 %10, !dbg !42
  %12 = load ptr, ptr %11, align 8, !dbg !42
  %13 = load i32, ptr %2, align 4, !dbg !43
  %14 = load i32, ptr %3, align 4, !dbg !44
  %15 = add nsw i32 %14, 2, !dbg !45
  %16 = call i32 @apply(ptr noundef %12, i32 noundef %13, i32 noundef %15), !dbg !46
  store i32 %16, ptr %2, align 4, !dbg !47
  br label %17, !dbg !48

17:                                               ; preds = %7
  %18 = load i32, ptr %3, align 4, !dbg !49
  %19 = add nsw i32 %18, 1, !dbg !49
  store i32 %19, ptr %3, align 4, !dbg !49
  br label %4, !dbg !50, !llvm.loop !51

20:                                               ; preds = %4
  %21 = load i32, ptr %2, align 4, !dbg !54
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21), !dbg !55
  ret i32 0, !dbg !56
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @apply(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !57 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !60, !DIExpression(), !61)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !62, !DIExpression(), !63)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !64, !DIExpression(), !65)
  %7 = load ptr, ptr %4, align 8, !dbg !66
  %8 = load i32, ptr %5, align 4, !dbg !67
  %9 = load i32, ptr %6, align 4, !dbg !68
  %10 = call i32 %7(i32 noundef %8, i32 noundef %9), !dbg !66
  ret i32 %10, !dbg !69
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @add(i32 noundef %0, i32 noundef %1) #0 !dbg !70 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !71, !DIExpression(), !72)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !73, !DIExpression(), !74)
  %5 = load i32, ptr %3, align 4, !dbg !75
  %6 = load i32, ptr %4, align 4, !dbg !76
  %7 = add nsw i32 %5, %6, !dbg !77
  ret i32 %7, !dbg !78
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @sub(i32 noundef %0, i32 noundef %1) #0 !dbg !79 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !80, !DIExpression(), !81)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !82, !DIExpression(), !83)
  %5 = load i32, ptr %3, align 4, !dbg !84
  %6 = load i32, ptr %4, align 4, !dbg !85
  %7 = sub nsw i32 %5, %6, !dbg !86
  ret i32 %7, !dbg !87
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @mul(i32 noundef %0, i32 noundef %1) #0 !dbg !88 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !89, !DIExpression(), !90)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !91, !DIExpression(), !92)
  %5 = load i32, ptr %3, align 4, !dbg !93
  %6 = load i32, ptr %4, align 4, !dbg !94
  %7 = mul nsw i32 %5, %6, !dbg !95
  ret i32 %7, !dbg !96
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "table", scope: !2, file: !3, line: 6, type: !11, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/calls/function_pointers.c", directory: ".", checksumkind: CSK_MD5, checksum: "7a44980535d76900197b1b59bf88ce80")
!4 = !{!5, !0}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 11, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 32, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 4)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 192, elements: !17)
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "op", file: !3, line: 5, baseType: !13)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16, !16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18}
!18 = !DISubrange(count: 3)
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 8, type: !27, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !29)
!27 = !DISubroutineType(types: !28)
!28 = !{!16}
!29 = !{}
!30 = !DILocalVariable(name: "acc", scope: !26, file: !3, line: 9, type: !16)
!31 = !DILocation(line: 9, column: 7, scope: !26)
!32 = !DILocalVariable(name: "i", scope: !33, file: !3, line: 10, type: !16)
!33 = distinct !DILexicalBlock(scope: !26, file: !3, line: 10, column: 3)
!34 = !DILocation(line: 10, column: 12, scope: !33)
!35 = !DILocation(line: 10, column: 8, scope: !33)
!36 = !DILocation(line: 10, column: 19, scope: !37)
!37 = distinct !DILexicalBlock(scope: !33, file: !3, line: 10, column: 3)
!38 = !DILocation(line: 10, column: 21, scope: !37)
!39 = !DILocation(line: 10, column: 3, scope: !33)
!40 = !DILocation(line: 10, column: 50, scope: !37)
!41 = !DILocation(line: 10, column: 52, scope: !37)
!42 = !DILocation(line: 10, column: 44, scope: !37)
!43 = !DILocation(line: 10, column: 58, scope: !37)
!44 = !DILocation(line: 10, column: 63, scope: !37)
!45 = !DILocation(line: 10, column: 65, scope: !37)
!46 = !DILocation(line: 10, column: 38, scope: !37)
!47 = !DILocation(line: 10, column: 36, scope: !37)
!48 = !DILocation(line: 10, column: 32, scope: !37)
!49 = !DILocation(line: 10, column: 28, scope: !37)
!50 = !DILocation(line: 10, column: 3, scope: !37)
!51 = distinct !{!51, !39, !52, !53}
!52 = !DILocation(line: 10, column: 68, scope: !33)
!53 = !{!"llvm.loop.mustprogress"}
!54 = !DILocation(line: 11, column: 18, scope: !26)
!55 = !DILocation(line: 11, column: 3, scope: !26)
!56 = !DILocation(line: 12, column: 3, scope: !26)
!57 = distinct !DISubprogram(name: "apply", scope: !3, file: !3, line: 7, type: !58, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !29)
!58 = !DISubroutineType(types: !59)
!59 = !{!16, !12, !16, !16}
!60 = !DILocalVariable(name: "f", arg: 1, scope: !57, file: !3, line: 7, type: !12)
!61 = !DILocation(line: 7, column: 21, scope: !57)
!62 = !DILocalVariable(name: "a", arg: 2, scope: !57, file: !3, line: 7, type: !16)
!63 = !DILocation(line: 7, column: 28, scope: !57)
!64 = !DILocalVariable(name: "b", arg: 3, scope: !57, file: !3, line: 7, type: !16)
!65 = !DILocation(line: 7, column: 35, scope: !57)
!66 = !DILocation(line: 7, column: 47, scope: !57)
!67 = !DILocation(line: 7, column: 49, scope: !57)
!68 = !DILocation(line: 7, column: 52, scope: !57)
!69 = !DILocation(line: 7, column: 40, scope: !57)
!70 = distinct !DISubprogram(name: "add", scope: !3, file: !3, line: 2, type: !14, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !29)
!71 = !DILocalVariable(name: "a", arg: 1, scope: !70, file: !3, line: 2, type: !16)
!72 = !DILocation(line: 2, column: 20, scope: !70)
!73 = !DILocalVariable(name: "b", arg: 2, scope: !70, file: !3, line: 2, type: !16)
!74 = !DILocation(line: 2, column: 27, scope: !70)
!75 = !DILocation(line: 2, column: 39, scope: !70)
!76 = !DILocation(line: 2, column: 43, scope: !70)
!77 = !DILocation(line: 2, column: 41, scope: !70)
!78 = !DILocation(line: 2, column: 32, scope: !70)
!79 = distinct !DISubprogram(name: "sub", scope: !3, file: !3, line: 3, type: !14, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !29)
!80 = !DILocalVariable(name: "a", arg: 1, scope: !79, file: !3, line: 3, type: !16)
!81 = !DILocation(line: 3, column: 20, scope: !79)
!82 = !DILocalVariable(name: "b", arg: 2, scope: !79, file: !3, line: 3, type: !16)
!83 = !DILocation(line: 3, column: 27, scope: !79)
!84 = !DILocation(line: 3, column: 39, scope: !79)
!85 = !DILocation(line: 3, column: 43, scope: !79)
!86 = !DILocation(line: 3, column: 41, scope: !79)
!87 = !DILocation(line: 3, column: 32, scope: !79)
!88 = distinct !DISubprogram(name: "mul", scope: !3, file: !3, line: 4, type: !14, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !29)
!89 = !DILocalVariable(name: "a", arg: 1, scope: !88, file: !3, line: 4, type: !16)
!90 = !DILocation(line: 4, column: 20, scope: !88)
!91 = !DILocalVariable(name: "b", arg: 2, scope: !88, file: !3, line: 4, type: !16)
!92 = !DILocation(line: 4, column: 27, scope: !88)
!93 = !DILocation(line: 4, column: 39, scope: !88)
!94 = !DILocation(line: 4, column: 43, scope: !88)
!95 = !DILocation(line: 4, column: 41, scope: !88)
!96 = !DILocation(line: 4, column: 32, scope: !88)
