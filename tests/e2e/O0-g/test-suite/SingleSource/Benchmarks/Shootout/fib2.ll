; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @fib(i64 noundef %0) #0 !dbg !16 {
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !21, !DIExpression(), !22)
  %4 = load i64, ptr %3, align 8, !dbg !23
  %5 = icmp ult i64 %4, 2, !dbg !25
  br i1 %5, label %6, label %7, !dbg !25

6:                                                ; preds = %1
  store i64 1, ptr %2, align 8, !dbg !26
  br label %15, !dbg !26

7:                                                ; preds = %1
  %8 = load i64, ptr %3, align 8, !dbg !27
  %9 = sub i64 %8, 2, !dbg !28
  %10 = call i64 @fib(i64 noundef %9), !dbg !29
  %11 = load i64, ptr %3, align 8, !dbg !30
  %12 = sub i64 %11, 1, !dbg !31
  %13 = call i64 @fib(i64 noundef %12), !dbg !32
  %14 = add i64 %10, %13, !dbg !33
  store i64 %14, ptr %2, align 8, !dbg !34
  br label %15, !dbg !34

15:                                               ; preds = %7, %6
  %16 = load i64, ptr %2, align 8, !dbg !35
  ret i64 %16, !dbg !35
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !36 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !42, !DIExpression(), !43)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !44, !DIExpression(), !45)
    #dbg_declare(ptr %6, !46, !DIExpression(), !47)
  %7 = load i32, ptr %4, align 4, !dbg !48
  %8 = icmp eq i32 %7, 2, !dbg !49
  br i1 %8, label %9, label %14, !dbg !50

9:                                                ; preds = %2
  %10 = load ptr, ptr %5, align 8, !dbg !51
  %11 = getelementptr inbounds ptr, ptr %10, i64 1, !dbg !51
  %12 = load ptr, ptr %11, align 8, !dbg !51
  %13 = call i32 @atoi(ptr noundef %12), !dbg !52
  br label %15, !dbg !50

14:                                               ; preds = %2
  br label %15, !dbg !50

15:                                               ; preds = %14, %9
  %16 = phi i32 [ %13, %9 ], [ 43, %14 ], !dbg !50
  store i32 %16, ptr %6, align 4, !dbg !47
  %17 = load i32, ptr %6, align 4, !dbg !53
  %18 = sext i32 %17 to i64, !dbg !53
  %19 = call i64 @fib(i64 noundef %18), !dbg !54
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %19), !dbg !55
  ret i32 0, !dbg !56
}

declare i32 @atoi(ptr noundef) #1

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c", directory: ".", checksumkind: CSK_MD5, checksum: "0f3769cf51ea52a6a682404d36ca5941")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "fib", scope: !2, file: !2, line: 10, type: !17, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !19}
!19 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!20 = !{}
!21 = !DILocalVariable(name: "n", arg: 1, scope: !16, file: !2, line: 10, type: !19)
!22 = !DILocation(line: 10, column: 19, scope: !16)
!23 = !DILocation(line: 11, column: 9, scope: !24)
!24 = distinct !DILexicalBlock(scope: !16, file: !2, line: 11, column: 9)
!25 = !DILocation(line: 11, column: 11, scope: !24)
!26 = !DILocation(line: 12, column: 2, scope: !24)
!27 = !DILocation(line: 14, column: 13, scope: !24)
!28 = !DILocation(line: 14, column: 14, scope: !24)
!29 = !DILocation(line: 14, column: 9, scope: !24)
!30 = !DILocation(line: 14, column: 24, scope: !24)
!31 = !DILocation(line: 14, column: 25, scope: !24)
!32 = !DILocation(line: 14, column: 20, scope: !24)
!33 = !DILocation(line: 14, column: 18, scope: !24)
!34 = !DILocation(line: 14, column: 2, scope: !24)
!35 = !DILocation(line: 15, column: 1, scope: !16)
!36 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 18, type: !37, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!37 = !DISubroutineType(types: !38)
!38 = !{!39, !39, !40}
!39 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!40 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !41, size: 64)
!41 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!42 = !DILocalVariable(name: "argc", arg: 1, scope: !36, file: !2, line: 18, type: !39)
!43 = !DILocation(line: 18, column: 10, scope: !36)
!44 = !DILocalVariable(name: "argv", arg: 2, scope: !36, file: !2, line: 18, type: !40)
!45 = !DILocation(line: 18, column: 22, scope: !36)
!46 = !DILocalVariable(name: "N", scope: !36, file: !2, line: 24, type: !39)
!47 = !DILocation(line: 24, column: 9, scope: !36)
!48 = !DILocation(line: 24, column: 15, scope: !36)
!49 = !DILocation(line: 24, column: 20, scope: !36)
!50 = !DILocation(line: 24, column: 14, scope: !36)
!51 = !DILocation(line: 24, column: 33, scope: !36)
!52 = !DILocation(line: 24, column: 28, scope: !36)
!53 = !DILocation(line: 25, column: 25, scope: !36)
!54 = !DILocation(line: 25, column: 21, scope: !36)
!55 = !DILocation(line: 25, column: 5, scope: !36)
!56 = !DILocation(line: 26, column: 5, scope: !36)
