; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@getComplex.count = internal global i32 0, align 4, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @getComplex(i64 noundef %0) #0 !dbg !2 {
  %2 = alloca { i32, i32 }, align 4
  %3 = alloca { i32, i32 }, align 4
  store i64 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !17, !DIExpression(), !18)
  %4 = load i32, ptr @getComplex.count, align 4, !dbg !19
  %5 = add nsw i32 %4, 1, !dbg !19
  store i32 %5, ptr @getComplex.count, align 4, !dbg !19
  %6 = icmp ne i32 %4, 0, !dbg !19
  br i1 %6, label %7, label %8, !dbg !19

7:                                                ; preds = %1
  call void @abort() #2, !dbg !21
  unreachable, !dbg !21

8:                                                ; preds = %1
  %9 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 0, !dbg !22
  %10 = load i32, ptr %9, align 4, !dbg !22
  %11 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 1, !dbg !22
  %12 = load i32, ptr %11, align 4, !dbg !22
  %13 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 0, !dbg !23
  %14 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 1, !dbg !23
  store i32 %10, ptr %13, align 4, !dbg !23
  store i32 %12, ptr %14, align 4, !dbg !23
  %15 = load i64, ptr %2, align 4, !dbg !23
  ret i64 %15, !dbg !23
}

; Function Attrs: noreturn nounwind
declare void @abort() #1

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @doo() #0 !dbg !24 {
  %1 = alloca { i32, i32 }, align 4
  %2 = alloca { i32, i32 }, align 4
  %3 = alloca { i32, i32 }, align 4
  %4 = alloca { i32, i32 }, align 4
  %5 = alloca { i32, i32 }, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !29)
    #dbg_declare(ptr %3, !30, !DIExpression(), !31)
  %6 = getelementptr inbounds nuw { i32, i32 }, ptr %4, i32 0, i32 0, !dbg !32
  %7 = getelementptr inbounds nuw { i32, i32 }, ptr %4, i32 0, i32 1, !dbg !32
  store i32 1, ptr %6, align 4, !dbg !32
  store i32 2, ptr %7, align 4, !dbg !32
  %8 = load i64, ptr %4, align 4, !dbg !32
  %9 = call i64 @getComplex(i64 noundef %8), !dbg !32
  store i64 %9, ptr %5, align 4, !dbg !32
  %10 = getelementptr inbounds nuw { i32, i32 }, ptr %5, i32 0, i32 0, !dbg !32
  %11 = load i32, ptr %10, align 4, !dbg !32
  %12 = getelementptr inbounds nuw { i32, i32 }, ptr %5, i32 0, i32 1, !dbg !32
  %13 = load i32, ptr %12, align 4, !dbg !32
  %14 = icmp ne i32 %11, 0, !dbg !32
  %15 = icmp ne i32 %13, 0, !dbg !32
  %16 = or i1 %14, %15, !dbg !32
  br i1 %16, label %17, label %18, !dbg !32

17:                                               ; preds = %0
  br label %23, !dbg !32

18:                                               ; preds = %0
  %19 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 0, !dbg !33
  %20 = load i32, ptr %19, align 4, !dbg !33
  %21 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 1, !dbg !33
  %22 = load i32, ptr %21, align 4, !dbg !33
  br label %23, !dbg !32

23:                                               ; preds = %18, %17
  %24 = phi i32 [ %11, %17 ], [ %20, %18 ], !dbg !32
  %25 = phi i32 [ %13, %17 ], [ %22, %18 ], !dbg !32
  %26 = getelementptr inbounds nuw { i32, i32 }, ptr %1, i32 0, i32 0, !dbg !34
  %27 = getelementptr inbounds nuw { i32, i32 }, ptr %1, i32 0, i32 1, !dbg !34
  store i32 %24, ptr %26, align 4, !dbg !34
  store i32 %25, ptr %27, align 4, !dbg !34
  %28 = load i64, ptr %1, align 4, !dbg !34
  ret i64 %28, !dbg !34
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
  %1 = alloca i32, align 4
  %2 = alloca { i32, i32 }, align 4
  store i32 0, ptr %1, align 4
  %3 = call i64 @doo(), !dbg !38
  store i64 %3, ptr %2, align 4, !dbg !38
  %4 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 0, !dbg !38
  %5 = load i32, ptr %4, align 4, !dbg !38
  %6 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 1, !dbg !38
  %7 = load i32, ptr %6, align 4, !dbg !38
  ret i32 0, !dbg !39
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { noreturn nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!10, !11, !12, !13, !14, !15}
!llvm.ident = !{!16}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "count", scope: !2, file: !3, line: 5, type: !9, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "getComplex", scope: !3, file: !3, line: 4, type: !4, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !8)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c", directory: ".", checksumkind: CSK_MD5, checksum: "36d653be534cacd03bdd10435701f71f")
!4 = !DISubroutineType(types: !5)
!5 = !{!6, !6}
!6 = !DIBasicType(name: "complex", size: 64, encoding: 128)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !{i32 7, !"Dwarf Version", i32 5}
!11 = !{i32 2, !"Debug Info Version", i32 3}
!12 = !{i32 8, !"PIC Level", i32 2}
!13 = !{i32 7, !"PIE Level", i32 2}
!14 = !{i32 7, !"uwtable", i32 2}
!15 = !{i32 7, !"frame-pointer", i32 2}
!16 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!17 = !DILocalVariable(name: "val", arg: 1, scope: !2, file: !3, line: 4, type: !6)
!18 = !DILocation(line: 4, column: 38, scope: !2)
!19 = !DILocation(line: 6, column: 12, scope: !20)
!20 = distinct !DILexicalBlock(scope: !2, file: !3, line: 6, column: 7)
!21 = !DILocation(line: 7, column: 5, scope: !20)
!22 = !DILocation(line: 8, column: 10, scope: !2)
!23 = !DILocation(line: 8, column: 3, scope: !2)
!24 = distinct !DISubprogram(name: "doo", scope: !3, file: !3, line: 11, type: !25, scopeLine: 11, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !27)
!25 = !DISubroutineType(types: !26)
!26 = !{!6}
!27 = !{}
!28 = !DILocalVariable(name: "cond", scope: !24, file: !3, line: 12, type: !6)
!29 = !DILocation(line: 12, column: 18, scope: !24)
!30 = !DILocalVariable(name: "rhs", scope: !24, file: !3, line: 13, type: !6)
!31 = !DILocation(line: 13, column: 18, scope: !24)
!32 = !DILocation(line: 15, column: 12, scope: !24)
!33 = !DILocation(line: 15, column: 33, scope: !24)
!34 = !DILocation(line: 15, column: 5, scope: !24)
!35 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 18, type: !36, scopeLine: 18, spFlags: DISPFlagDefinition, unit: !7)
!36 = !DISubroutineType(types: !37)
!37 = !{!9}
!38 = !DILocation(line: 19, column: 3, scope: !35)
!39 = !DILocation(line: 20, column: 3, scope: !35)
