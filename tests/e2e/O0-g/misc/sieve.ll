; @source: tests/e2e/src/misc/sieve.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/sieve.c'
source_filename = "tests/e2e/src/misc/sieve.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@main.composite = internal global [10001 x i8] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !9

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !2 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.memset.p0.i64(ptr align 16 @main.composite, i8 0, i64 10001, i1 false), !dbg !26
    #dbg_declare(ptr %2, !27, !DIExpression(), !28)
  store i32 0, ptr %2, align 4, !dbg !28
    #dbg_declare(ptr %3, !29, !DIExpression(), !30)
  store i32 0, ptr %3, align 4, !dbg !30
    #dbg_declare(ptr %4, !31, !DIExpression(), !33)
  store i32 2, ptr %4, align 4, !dbg !33
  br label %6, !dbg !34

6:                                                ; preds = %34, %0
  %7 = load i32, ptr %4, align 4, !dbg !35
  %8 = icmp sle i32 %7, 10000, !dbg !37
  br i1 %8, label %9, label %37, !dbg !38

9:                                                ; preds = %6
  %10 = load i32, ptr %4, align 4, !dbg !39
  %11 = sext i32 %10 to i64, !dbg !42
  %12 = getelementptr inbounds [10001 x i8], ptr @main.composite, i64 0, i64 %11, !dbg !42
  %13 = load i8, ptr %12, align 1, !dbg !42
  %14 = icmp ne i8 %13, 0, !dbg !42
  br i1 %14, label %15, label %16, !dbg !42

15:                                               ; preds = %9
  br label %34, !dbg !43

16:                                               ; preds = %9
  %17 = load i32, ptr %2, align 4, !dbg !44
  %18 = add nsw i32 %17, 1, !dbg !44
  store i32 %18, ptr %2, align 4, !dbg !44
  %19 = load i32, ptr %4, align 4, !dbg !45
  store i32 %19, ptr %3, align 4, !dbg !46
    #dbg_declare(ptr %5, !47, !DIExpression(), !49)
  %20 = load i32, ptr %4, align 4, !dbg !50
  %21 = mul nsw i32 %20, 2, !dbg !51
  store i32 %21, ptr %5, align 4, !dbg !49
  br label %22, !dbg !52

22:                                               ; preds = %29, %16
  %23 = load i32, ptr %5, align 4, !dbg !53
  %24 = icmp sle i32 %23, 10000, !dbg !55
  br i1 %24, label %25, label %33, !dbg !56

25:                                               ; preds = %22
  %26 = load i32, ptr %5, align 4, !dbg !57
  %27 = sext i32 %26 to i64, !dbg !58
  %28 = getelementptr inbounds [10001 x i8], ptr @main.composite, i64 0, i64 %27, !dbg !58
  store i8 1, ptr %28, align 1, !dbg !59
  br label %29, !dbg !58

29:                                               ; preds = %25
  %30 = load i32, ptr %4, align 4, !dbg !60
  %31 = load i32, ptr %5, align 4, !dbg !61
  %32 = add nsw i32 %31, %30, !dbg !61
  store i32 %32, ptr %5, align 4, !dbg !61
  br label %22, !dbg !62, !llvm.loop !63

33:                                               ; preds = %22
  br label %34, !dbg !66

34:                                               ; preds = %33, %15
  %35 = load i32, ptr %4, align 4, !dbg !67
  %36 = add nsw i32 %35, 1, !dbg !67
  store i32 %36, ptr %4, align 4, !dbg !67
  br label %6, !dbg !68, !llvm.loop !69

37:                                               ; preds = %6
  %38 = load i32, ptr %2, align 4, !dbg !71
  %39 = load i32, ptr %3, align 4, !dbg !72
  %40 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %38, i32 noundef %39), !dbg !73
  ret i32 0, !dbg !74
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "composite", scope: !2, file: !3, line: 4, type: !16, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 3, type: !4, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !15)
!3 = !DIFile(filename: "tests/e2e/src/misc/sieve.c", directory: ".", checksumkind: CSK_MD5, checksum: "78211921a7d6def9470c7288da6e44a3")
!4 = !DISubroutineType(types: !5)
!5 = !{!6}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !3, line: 12, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 56, elements: !13)
!12 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!13 = !{!14}
!14 = !DISubrange(count: 7)
!15 = !{!0}
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 80008, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 10001)
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = !DILocation(line: 5, column: 3, scope: !2)
!27 = !DILocalVariable(name: "count", scope: !2, file: !3, line: 6, type: !6)
!28 = !DILocation(line: 6, column: 7, scope: !2)
!29 = !DILocalVariable(name: "last", scope: !2, file: !3, line: 6, type: !6)
!30 = !DILocation(line: 6, column: 18, scope: !2)
!31 = !DILocalVariable(name: "i", scope: !32, file: !3, line: 7, type: !6)
!32 = distinct !DILexicalBlock(scope: !2, file: !3, line: 7, column: 3)
!33 = !DILocation(line: 7, column: 12, scope: !32)
!34 = !DILocation(line: 7, column: 8, scope: !32)
!35 = !DILocation(line: 7, column: 19, scope: !36)
!36 = distinct !DILexicalBlock(scope: !32, file: !3, line: 7, column: 3)
!37 = !DILocation(line: 7, column: 21, scope: !36)
!38 = !DILocation(line: 7, column: 3, scope: !32)
!39 = !DILocation(line: 8, column: 19, scope: !40)
!40 = distinct !DILexicalBlock(scope: !41, file: !3, line: 8, column: 9)
!41 = distinct !DILexicalBlock(scope: !36, file: !3, line: 7, column: 36)
!42 = !DILocation(line: 8, column: 9, scope: !40)
!43 = !DILocation(line: 8, column: 23, scope: !40)
!44 = !DILocation(line: 9, column: 10, scope: !41)
!45 = !DILocation(line: 9, column: 21, scope: !41)
!46 = !DILocation(line: 9, column: 19, scope: !41)
!47 = !DILocalVariable(name: "j", scope: !48, file: !3, line: 10, type: !6)
!48 = distinct !DILexicalBlock(scope: !41, file: !3, line: 10, column: 5)
!49 = !DILocation(line: 10, column: 14, scope: !48)
!50 = !DILocation(line: 10, column: 18, scope: !48)
!51 = !DILocation(line: 10, column: 20, scope: !48)
!52 = !DILocation(line: 10, column: 10, scope: !48)
!53 = !DILocation(line: 10, column: 25, scope: !54)
!54 = distinct !DILexicalBlock(scope: !48, file: !3, line: 10, column: 5)
!55 = !DILocation(line: 10, column: 27, scope: !54)
!56 = !DILocation(line: 10, column: 5, scope: !48)
!57 = !DILocation(line: 10, column: 55, scope: !54)
!58 = !DILocation(line: 10, column: 45, scope: !54)
!59 = !DILocation(line: 10, column: 58, scope: !54)
!60 = !DILocation(line: 10, column: 42, scope: !54)
!61 = !DILocation(line: 10, column: 39, scope: !54)
!62 = !DILocation(line: 10, column: 5, scope: !54)
!63 = distinct !{!63, !56, !64, !65}
!64 = !DILocation(line: 10, column: 60, scope: !48)
!65 = !{!"llvm.loop.mustprogress"}
!66 = !DILocation(line: 11, column: 3, scope: !41)
!67 = !DILocation(line: 7, column: 32, scope: !36)
!68 = !DILocation(line: 7, column: 3, scope: !36)
!69 = distinct !{!69, !38, !70, !65}
!70 = !DILocation(line: 11, column: 3, scope: !32)
!71 = !DILocation(line: 12, column: 21, scope: !2)
!72 = !DILocation(line: 12, column: 28, scope: !2)
!73 = !DILocation(line: 12, column: 3, scope: !2)
!74 = !DILocation(line: 13, column: 3, scope: !2)
