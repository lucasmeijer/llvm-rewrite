; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@x = dso_local global i32 0, align 4, !dbg !0
@.str = private unnamed_addr constant [8 x i8] c"%d, %d\0A\00", align 1, !dbg !7
@.str.1 = private unnamed_addr constant [11 x i8] c"test = %d\0A\00", align 1, !dbg !13

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @foo(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !26 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !31, !DIExpression(), !32)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !33, !DIExpression(), !34)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !35, !DIExpression(), !36)
    #dbg_declare(ptr %7, !37, !DIExpression(), !38)
  %8 = load ptr, ptr %4, align 8, !dbg !39
  %9 = load i32, ptr %5, align 4, !dbg !40
  %10 = atomicrmw add ptr %8, i32 %9 seq_cst, align 4, !dbg !41
  store i32 %10, ptr %7, align 4, !dbg !38
  %11 = load i32, ptr %7, align 4, !dbg !42
  %12 = load i32, ptr %6, align 4, !dbg !43
  %13 = add nsw i32 %11, %12, !dbg !44
  ret i32 %13, !dbg !45
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !46 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !48, !DIExpression(), !50)
  store i64 0, ptr %2, align 8, !dbg !50
    #dbg_declare(ptr %3, !51, !DIExpression(), !52)
    #dbg_declare(ptr %4, !53, !DIExpression(), !54)
  %5 = call i32 @foo(ptr noundef @x, i32 noundef 1, i32 noundef 2), !dbg !55
  store i32 %5, ptr %4, align 4, !dbg !54
  %6 = load i32, ptr %4, align 4, !dbg !56
  %7 = load volatile i32, ptr @x, align 4, !dbg !57
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %6, i32 noundef %7), !dbg !58
  %9 = cmpxchg ptr @x, i32 1, i32 2 seq_cst seq_cst, align 4, !dbg !59
  %10 = extractvalue { i32, i1 } %9, 0, !dbg !59
  store i32 %10, ptr %4, align 4, !dbg !60
  %11 = load i32, ptr %4, align 4, !dbg !61
  %12 = load volatile i32, ptr @x, align 4, !dbg !62
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %11, i32 noundef %12), !dbg !63
  %14 = atomicrmw xchg ptr @x, i32 1 seq_cst, align 4, !dbg !64
  store i32 %14, ptr %4, align 4, !dbg !65
  %15 = load i32, ptr %4, align 4, !dbg !66
  %16 = load volatile i32, ptr @x, align 4, !dbg !67
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %15, i32 noundef %16), !dbg !68
  store i32 0, ptr %3, align 4, !dbg !69
  br label %18, !dbg !71

18:                                               ; preds = %27, %0
  %19 = load i32, ptr %3, align 4, !dbg !72
  %20 = icmp slt i32 %19, 5, !dbg !74
  br i1 %20, label %21, label %30, !dbg !75

21:                                               ; preds = %18
  %22 = atomicrmw add ptr %2, i64 1 seq_cst, align 8, !dbg !76
  %23 = add i64 %22, 1, !dbg !76
  %24 = load i64, ptr %2, align 8, !dbg !78
  %25 = trunc i64 %24 to i32, !dbg !79
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %25), !dbg !80
  br label %27, !dbg !81

27:                                               ; preds = %21
  %28 = load i32, ptr %3, align 4, !dbg !82
  %29 = add nsw i32 %28, 1, !dbg !82
  store i32 %29, ptr %3, align 4, !dbg !82
  br label %18, !dbg !83, !llvm.loop !84

30:                                               ; preds = %18
  store i32 0, ptr %3, align 4, !dbg !87
  br label %31, !dbg !89

31:                                               ; preds = %39, %30
  %32 = load i32, ptr %3, align 4, !dbg !90
  %33 = icmp slt i32 %32, 5, !dbg !92
  br i1 %33, label %34, label %42, !dbg !93

34:                                               ; preds = %31
  %35 = atomicrmw sub ptr %2, i64 1 seq_cst, align 8, !dbg !94
  %36 = load i64, ptr %2, align 8, !dbg !96
  %37 = trunc i64 %36 to i32, !dbg !97
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %37), !dbg !98
  br label %39, !dbg !99

39:                                               ; preds = %34
  %40 = load i32, ptr %3, align 4, !dbg !100
  %41 = add nsw i32 %40, 1, !dbg !100
  store i32 %41, ptr %3, align 4, !dbg !100
  br label %31, !dbg !101, !llvm.loop !102

42:                                               ; preds = %31
  ret i32 0, !dbg !104
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 8, type: !18, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/AtomicOps.c", directory: ".", checksumkind: CSK_MD5, checksum: "9018f0291c76405731cfda8e9b05d229")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!0, !7, !13}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 13, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 64, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 8)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 21, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 88, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 11)
!18 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !5)
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "foo", scope: !3, file: !3, line: 3, type: !27, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!27 = !DISubroutineType(types: !28)
!28 = !{!5, !29, !5, !5}
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!30 = !{}
!31 = !DILocalVariable(name: "mem", arg: 1, scope: !26, file: !3, line: 3, type: !29)
!32 = !DILocation(line: 3, column: 19, scope: !26)
!33 = !DILocalVariable(name: "val", arg: 2, scope: !26, file: !3, line: 3, type: !5)
!34 = !DILocation(line: 3, column: 28, scope: !26)
!35 = !DILocalVariable(name: "c", arg: 3, scope: !26, file: !3, line: 3, type: !5)
!36 = !DILocation(line: 3, column: 37, scope: !26)
!37 = !DILocalVariable(name: "oldval", scope: !26, file: !3, line: 4, type: !5)
!38 = !DILocation(line: 4, column: 7, scope: !26)
!39 = !DILocation(line: 4, column: 37, scope: !26)
!40 = !DILocation(line: 4, column: 42, scope: !26)
!41 = !DILocation(line: 4, column: 16, scope: !26)
!42 = !DILocation(line: 5, column: 10, scope: !26)
!43 = !DILocation(line: 5, column: 19, scope: !26)
!44 = !DILocation(line: 5, column: 17, scope: !26)
!45 = !DILocation(line: 5, column: 3, scope: !26)
!46 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 9, type: !47, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!47 = !DISubroutineType(types: !4)
!48 = !DILocalVariable(name: "test", scope: !46, file: !3, line: 10, type: !49)
!49 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!50 = !DILocation(line: 10, column: 13, scope: !46)
!51 = !DILocalVariable(name: "i", scope: !46, file: !3, line: 11, type: !5)
!52 = !DILocation(line: 11, column: 7, scope: !46)
!53 = !DILocalVariable(name: "y", scope: !46, file: !3, line: 12, type: !5)
!54 = !DILocation(line: 12, column: 7, scope: !46)
!55 = !DILocation(line: 12, column: 11, scope: !46)
!56 = !DILocation(line: 13, column: 22, scope: !46)
!57 = !DILocation(line: 13, column: 25, scope: !46)
!58 = !DILocation(line: 13, column: 3, scope: !46)
!59 = !DILocation(line: 14, column: 7, scope: !46)
!60 = !DILocation(line: 14, column: 5, scope: !46)
!61 = !DILocation(line: 15, column: 22, scope: !46)
!62 = !DILocation(line: 15, column: 25, scope: !46)
!63 = !DILocation(line: 15, column: 3, scope: !46)
!64 = !DILocation(line: 16, column: 7, scope: !46)
!65 = !DILocation(line: 16, column: 5, scope: !46)
!66 = !DILocation(line: 17, column: 22, scope: !46)
!67 = !DILocation(line: 17, column: 25, scope: !46)
!68 = !DILocation(line: 17, column: 3, scope: !46)
!69 = !DILocation(line: 19, column: 10, scope: !70)
!70 = distinct !DILexicalBlock(scope: !46, file: !3, line: 19, column: 3)
!71 = !DILocation(line: 19, column: 8, scope: !70)
!72 = !DILocation(line: 19, column: 15, scope: !73)
!73 = distinct !DILexicalBlock(scope: !70, file: !3, line: 19, column: 3)
!74 = !DILocation(line: 19, column: 17, scope: !73)
!75 = !DILocation(line: 19, column: 3, scope: !70)
!76 = !DILocation(line: 20, column: 5, scope: !77)
!77 = distinct !DILexicalBlock(scope: !73, file: !3, line: 19, column: 27)
!78 = !DILocation(line: 21, column: 32, scope: !77)
!79 = !DILocation(line: 21, column: 27, scope: !77)
!80 = !DILocation(line: 21, column: 5, scope: !77)
!81 = !DILocation(line: 22, column: 3, scope: !77)
!82 = !DILocation(line: 19, column: 23, scope: !73)
!83 = !DILocation(line: 19, column: 3, scope: !73)
!84 = distinct !{!84, !75, !85, !86}
!85 = !DILocation(line: 22, column: 3, scope: !70)
!86 = !{!"llvm.loop.mustprogress"}
!87 = !DILocation(line: 24, column: 10, scope: !88)
!88 = distinct !DILexicalBlock(scope: !46, file: !3, line: 24, column: 3)
!89 = !DILocation(line: 24, column: 8, scope: !88)
!90 = !DILocation(line: 24, column: 15, scope: !91)
!91 = distinct !DILexicalBlock(scope: !88, file: !3, line: 24, column: 3)
!92 = !DILocation(line: 24, column: 17, scope: !91)
!93 = !DILocation(line: 24, column: 3, scope: !88)
!94 = !DILocation(line: 25, column: 5, scope: !95)
!95 = distinct !DILexicalBlock(scope: !91, file: !3, line: 24, column: 27)
!96 = !DILocation(line: 26, column: 32, scope: !95)
!97 = !DILocation(line: 26, column: 27, scope: !95)
!98 = !DILocation(line: 26, column: 5, scope: !95)
!99 = !DILocation(line: 27, column: 3, scope: !95)
!100 = !DILocation(line: 24, column: 23, scope: !91)
!101 = !DILocation(line: 24, column: 3, scope: !91)
!102 = distinct !{!102, !93, !103, !86}
!103 = !DILocation(line: 27, column: 3, scope: !88)
!104 = !DILocation(line: 29, column: 3, scope: !46)
