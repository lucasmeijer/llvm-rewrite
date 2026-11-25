; @source: tests/e2e/src/calls/recursion.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/recursion.c'
source_filename = "tests/e2e/src/calls/recursion.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"%d %d %d %llu\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @fib(i32 noundef 24), !dbg !20
  %3 = call i32 @is_even(i32 noundef 101), !dbg !21
  %4 = call i32 @is_odd(i32 noundef 77), !dbg !22
  %5 = call i64 @fact(i32 noundef 20), !dbg !23
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2, i32 noundef %3, i32 noundef %4, i64 noundef %5), !dbg !24
  ret i32 0, !dbg !25
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @fib(i32 noundef %0) #0 !dbg !26 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !30, !DIExpression(), !31)
  %3 = load i32, ptr %2, align 4, !dbg !32
  %4 = icmp slt i32 %3, 2, !dbg !33
  br i1 %4, label %5, label %7, !dbg !32

5:                                                ; preds = %1
  %6 = load i32, ptr %2, align 4, !dbg !34
  br label %15, !dbg !32

7:                                                ; preds = %1
  %8 = load i32, ptr %2, align 4, !dbg !35
  %9 = sub nsw i32 %8, 1, !dbg !36
  %10 = call i32 @fib(i32 noundef %9), !dbg !37
  %11 = load i32, ptr %2, align 4, !dbg !38
  %12 = sub nsw i32 %11, 2, !dbg !39
  %13 = call i32 @fib(i32 noundef %12), !dbg !40
  %14 = add nsw i32 %10, %13, !dbg !41
  br label %15, !dbg !32

15:                                               ; preds = %7, %5
  %16 = phi i32 [ %6, %5 ], [ %14, %7 ], !dbg !32
  ret i32 %16, !dbg !42
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @is_even(i32 noundef %0) #0 !dbg !43 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !44, !DIExpression(), !45)
  %3 = load i32, ptr %2, align 4, !dbg !46
  %4 = icmp eq i32 %3, 0, !dbg !47
  br i1 %4, label %5, label %6, !dbg !46

5:                                                ; preds = %1
  br label %10, !dbg !46

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !48
  %8 = sub nsw i32 %7, 1, !dbg !49
  %9 = call i32 @is_odd(i32 noundef %8), !dbg !50
  br label %10, !dbg !46

10:                                               ; preds = %6, %5
  %11 = phi i32 [ 1, %5 ], [ %9, %6 ], !dbg !46
  ret i32 %11, !dbg !51
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @is_odd(i32 noundef %0) #0 !dbg !52 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !53, !DIExpression(), !54)
  %3 = load i32, ptr %2, align 4, !dbg !55
  %4 = icmp eq i32 %3, 0, !dbg !56
  br i1 %4, label %5, label %6, !dbg !55

5:                                                ; preds = %1
  br label %10, !dbg !55

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !57
  %8 = sub nsw i32 %7, 1, !dbg !58
  %9 = call i32 @is_even(i32 noundef %8), !dbg !59
  br label %10, !dbg !55

10:                                               ; preds = %6, %5
  %11 = phi i32 [ 0, %5 ], [ %9, %6 ], !dbg !55
  ret i32 %11, !dbg !60
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @fact(i32 noundef %0) #0 !dbg !61 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !66, !DIExpression(), !67)
  %3 = load i32, ptr %2, align 4, !dbg !68
  %4 = icmp ne i32 %3, 0, !dbg !68
  br i1 %4, label %5, label %12, !dbg !68

5:                                                ; preds = %1
  %6 = load i32, ptr %2, align 4, !dbg !69
  %7 = zext i32 %6 to i64, !dbg !69
  %8 = load i32, ptr %2, align 4, !dbg !70
  %9 = sub i32 %8, 1, !dbg !71
  %10 = call i64 @fact(i32 noundef %9), !dbg !72
  %11 = mul i64 %7, %10, !dbg !73
  br label %13, !dbg !68

12:                                               ; preds = %1
  br label %13, !dbg !68

13:                                               ; preds = %12, %5
  %14 = phi i64 [ %11, %5 ], [ 1, %12 ], !dbg !68
  ret i64 %14, !dbg !74
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/recursion.c", directory: ".", checksumkind: CSK_MD5, checksum: "45e96f82ef34e88d0bf1b1c428aa760b")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !17, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DILocation(line: 8, column: 29, scope: !16)
!21 = !DILocation(line: 8, column: 38, scope: !16)
!22 = !DILocation(line: 8, column: 52, scope: !16)
!23 = !DILocation(line: 8, column: 64, scope: !16)
!24 = !DILocation(line: 8, column: 3, scope: !16)
!25 = !DILocation(line: 9, column: 3, scope: !16)
!26 = distinct !DISubprogram(name: "fib", scope: !2, file: !2, line: 2, type: !27, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !29)
!27 = !DISubroutineType(types: !28)
!28 = !{!19, !19}
!29 = !{}
!30 = !DILocalVariable(name: "n", arg: 1, scope: !26, file: !2, line: 2, type: !19)
!31 = !DILocation(line: 2, column: 20, scope: !26)
!32 = !DILocation(line: 2, column: 32, scope: !26)
!33 = !DILocation(line: 2, column: 34, scope: !26)
!34 = !DILocation(line: 2, column: 40, scope: !26)
!35 = !DILocation(line: 2, column: 48, scope: !26)
!36 = !DILocation(line: 2, column: 50, scope: !26)
!37 = !DILocation(line: 2, column: 44, scope: !26)
!38 = !DILocation(line: 2, column: 61, scope: !26)
!39 = !DILocation(line: 2, column: 63, scope: !26)
!40 = !DILocation(line: 2, column: 57, scope: !26)
!41 = !DILocation(line: 2, column: 55, scope: !26)
!42 = !DILocation(line: 2, column: 25, scope: !26)
!43 = distinct !DISubprogram(name: "is_even", scope: !2, file: !2, line: 5, type: !27, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !29)
!44 = !DILocalVariable(name: "n", arg: 1, scope: !43, file: !2, line: 5, type: !19)
!45 = !DILocation(line: 5, column: 24, scope: !43)
!46 = !DILocation(line: 5, column: 36, scope: !43)
!47 = !DILocation(line: 5, column: 38, scope: !43)
!48 = !DILocation(line: 5, column: 56, scope: !43)
!49 = !DILocation(line: 5, column: 58, scope: !43)
!50 = !DILocation(line: 5, column: 49, scope: !43)
!51 = !DILocation(line: 5, column: 29, scope: !43)
!52 = distinct !DISubprogram(name: "is_odd", scope: !2, file: !2, line: 4, type: !27, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !29)
!53 = !DILocalVariable(name: "n", arg: 1, scope: !52, file: !2, line: 4, type: !19)
!54 = !DILocation(line: 4, column: 23, scope: !52)
!55 = !DILocation(line: 4, column: 35, scope: !52)
!56 = !DILocation(line: 4, column: 37, scope: !52)
!57 = !DILocation(line: 4, column: 56, scope: !52)
!58 = !DILocation(line: 4, column: 58, scope: !52)
!59 = !DILocation(line: 4, column: 48, scope: !52)
!60 = !DILocation(line: 4, column: 28, scope: !52)
!61 = distinct !DISubprogram(name: "fact", scope: !2, file: !2, line: 6, type: !62, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !29)
!62 = !DISubroutineType(types: !63)
!63 = !{!64, !65}
!64 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!65 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!66 = !DILocalVariable(name: "n", arg: 1, scope: !61, file: !2, line: 6, type: !65)
!67 = !DILocation(line: 6, column: 41, scope: !61)
!68 = !DILocation(line: 6, column: 53, scope: !61)
!69 = !DILocation(line: 6, column: 57, scope: !61)
!70 = !DILocation(line: 6, column: 66, scope: !61)
!71 = !DILocation(line: 6, column: 68, scope: !61)
!72 = !DILocation(line: 6, column: 61, scope: !61)
!73 = !DILocation(line: 6, column: 59, scope: !61)
!74 = !DILocation(line: 6, column: 46, scope: !61)
