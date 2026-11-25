; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"Ack(3,%d): %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Ack(i32 noundef %0, i32 noundef %1) #0 !dbg !16 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !21, !DIExpression(), !22)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !23, !DIExpression(), !24)
  %6 = load i32, ptr %4, align 4, !dbg !25
  %7 = icmp eq i32 %6, 0, !dbg !27
  br i1 %7, label %8, label %11, !dbg !27

8:                                                ; preds = %2
  %9 = load i32, ptr %5, align 4, !dbg !28
  %10 = add nsw i32 %9, 1, !dbg !29
  store i32 %10, ptr %3, align 4, !dbg !30
  br label %26, !dbg !30

11:                                               ; preds = %2
  %12 = load i32, ptr %5, align 4, !dbg !31
  %13 = icmp eq i32 %12, 0, !dbg !33
  br i1 %13, label %14, label %18, !dbg !33

14:                                               ; preds = %11
  %15 = load i32, ptr %4, align 4, !dbg !34
  %16 = sub nsw i32 %15, 1, !dbg !35
  %17 = call i32 @Ack(i32 noundef %16, i32 noundef 1), !dbg !36
  store i32 %17, ptr %3, align 4, !dbg !37
  br label %26, !dbg !37

18:                                               ; preds = %11
  %19 = load i32, ptr %4, align 4, !dbg !38
  %20 = sub nsw i32 %19, 1, !dbg !39
  %21 = load i32, ptr %4, align 4, !dbg !40
  %22 = load i32, ptr %5, align 4, !dbg !41
  %23 = sub nsw i32 %22, 1, !dbg !42
  %24 = call i32 @Ack(i32 noundef %21, i32 noundef %23), !dbg !43
  %25 = call i32 @Ack(i32 noundef %20, i32 noundef %24), !dbg !44
  store i32 %25, ptr %3, align 4, !dbg !45
  br label %26, !dbg !45

26:                                               ; preds = %18, %14, %8
  %27 = load i32, ptr %3, align 4, !dbg !46
  ret i32 %27, !dbg !46
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !47 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !52, !DIExpression(), !53)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !54, !DIExpression(), !55)
    #dbg_declare(ptr %6, !56, !DIExpression(), !57)
  %7 = load i32, ptr %4, align 4, !dbg !58
  %8 = icmp eq i32 %7, 2, !dbg !59
  br i1 %8, label %9, label %14, !dbg !60

9:                                                ; preds = %2
  %10 = load ptr, ptr %5, align 8, !dbg !61
  %11 = getelementptr inbounds ptr, ptr %10, i64 1, !dbg !61
  %12 = load ptr, ptr %11, align 8, !dbg !61
  %13 = call i32 @atoi(ptr noundef %12) #3, !dbg !62
  br label %15, !dbg !60

14:                                               ; preds = %2
  br label %15, !dbg !60

15:                                               ; preds = %14, %9
  %16 = phi i32 [ %13, %9 ], [ 8, %14 ], !dbg !60
  store i32 %16, ptr %6, align 4, !dbg !57
  %17 = load i32, ptr %6, align 4, !dbg !63
  %18 = load i32, ptr %6, align 4, !dbg !64
  %19 = call i32 @Ack(i32 noundef 3, i32 noundef %18), !dbg !65
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %17, i32 noundef %19), !dbg !66
  ret i32 0, !dbg !67
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c", directory: ".", checksumkind: CSK_MD5, checksum: "9dab9f056dc9fdbba5c5a316cc65164a")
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
!16 = distinct !DISubprogram(name: "Ack", scope: !2, file: !2, line: 10, type: !17, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !19, !19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "M", arg: 1, scope: !16, file: !2, line: 10, type: !19)
!22 = !DILocation(line: 10, column: 9, scope: !16)
!23 = !DILocalVariable(name: "N", arg: 2, scope: !16, file: !2, line: 10, type: !19)
!24 = !DILocation(line: 10, column: 16, scope: !16)
!25 = !DILocation(line: 11, column: 9, scope: !26)
!26 = distinct !DILexicalBlock(scope: !16, file: !2, line: 11, column: 9)
!27 = !DILocation(line: 11, column: 11, scope: !26)
!28 = !DILocation(line: 11, column: 25, scope: !26)
!29 = !DILocation(line: 11, column: 27, scope: !26)
!30 = !DILocation(line: 11, column: 17, scope: !26)
!31 = !DILocation(line: 12, column: 9, scope: !32)
!32 = distinct !DILexicalBlock(scope: !16, file: !2, line: 12, column: 9)
!33 = !DILocation(line: 12, column: 11, scope: !32)
!34 = !DILocation(line: 12, column: 29, scope: !32)
!35 = !DILocation(line: 12, column: 31, scope: !32)
!36 = !DILocation(line: 12, column: 25, scope: !32)
!37 = !DILocation(line: 12, column: 17, scope: !32)
!38 = !DILocation(line: 13, column: 17, scope: !16)
!39 = !DILocation(line: 13, column: 19, scope: !16)
!40 = !DILocation(line: 13, column: 28, scope: !16)
!41 = !DILocation(line: 13, column: 32, scope: !16)
!42 = !DILocation(line: 13, column: 34, scope: !16)
!43 = !DILocation(line: 13, column: 24, scope: !16)
!44 = !DILocation(line: 13, column: 13, scope: !16)
!45 = !DILocation(line: 13, column: 5, scope: !16)
!46 = !DILocation(line: 14, column: 1, scope: !16)
!47 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !48, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!48 = !DISubroutineType(types: !49)
!49 = !{!19, !19, !50}
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !51, size: 64)
!51 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!52 = !DILocalVariable(name: "argc", arg: 1, scope: !47, file: !2, line: 17, type: !19)
!53 = !DILocation(line: 17, column: 10, scope: !47)
!54 = !DILocalVariable(name: "argv", arg: 2, scope: !47, file: !2, line: 17, type: !50)
!55 = !DILocation(line: 17, column: 22, scope: !47)
!56 = !DILocalVariable(name: "n", scope: !47, file: !2, line: 18, type: !19)
!57 = !DILocation(line: 18, column: 9, scope: !47)
!58 = !DILocation(line: 18, column: 15, scope: !47)
!59 = !DILocation(line: 18, column: 20, scope: !47)
!60 = !DILocation(line: 18, column: 14, scope: !47)
!61 = !DILocation(line: 18, column: 33, scope: !47)
!62 = !DILocation(line: 18, column: 28, scope: !47)
!63 = !DILocation(line: 20, column: 31, scope: !47)
!64 = !DILocation(line: 20, column: 41, scope: !47)
!65 = !DILocation(line: 20, column: 34, scope: !47)
!66 = !DILocation(line: 20, column: 5, scope: !47)
!67 = !DILocation(line: 21, column: 5, scope: !47)
