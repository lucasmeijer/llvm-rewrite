; @source: tests/e2e/src/memory/vla_alloca.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/vla_alloca.c'
source_filename = "tests/e2e/src/memory/vla_alloca.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !22)
  store i32 0, ptr %2, align 4, !dbg !22
    #dbg_declare(ptr %3, !23, !DIExpression(), !25)
  store i32 1, ptr %3, align 4, !dbg !25
  br label %4, !dbg !26

4:                                                ; preds = %15, %0
  %5 = load i32, ptr %3, align 4, !dbg !27
  %6 = icmp slt i32 %5, 40, !dbg !29
  br i1 %6, label %7, label %18, !dbg !30

7:                                                ; preds = %4
  %8 = load i32, ptr %3, align 4, !dbg !31
  %9 = call i32 @f(i32 noundef %8), !dbg !33
  %10 = load i32, ptr %2, align 4, !dbg !34
  %11 = add nsw i32 %10, %9, !dbg !34
  store i32 %11, ptr %2, align 4, !dbg !34
  %12 = load i32, ptr %3, align 4, !dbg !35
  %13 = call i32 @f(i32 noundef %12), !dbg !36
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %13), !dbg !37
  br label %15, !dbg !38

15:                                               ; preds = %7
  %16 = load i32, ptr %3, align 4, !dbg !39
  %17 = add nsw i32 %16, 5, !dbg !39
  store i32 %17, ptr %3, align 4, !dbg !39
  br label %4, !dbg !40, !llvm.loop !41

18:                                               ; preds = %4
  %19 = load i32, ptr %2, align 4, !dbg !44
  %20 = and i32 %19, 255, !dbg !45
  ret i32 %20, !dbg !46
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f(i32 noundef %0) #0 !dbg !47 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !50, !DIExpression(), !51)
  %8 = load i32, ptr %2, align 4, !dbg !52
  %9 = zext i32 %8 to i64, !dbg !53
  %10 = call ptr @llvm.stacksave.p0(), !dbg !53
  store ptr %10, ptr %3, align 8, !dbg !53
  %11 = alloca i32, i64 %9, align 16, !dbg !53
  store i64 %9, ptr %4, align 8, !dbg !53
    #dbg_declare(ptr %4, !54, !DIExpression(), !56)
    #dbg_declare(ptr %11, !57, !DIExpression(), !61)
    #dbg_declare(ptr %5, !62, !DIExpression(), !64)
  store i32 0, ptr %5, align 4, !dbg !64
  br label %12, !dbg !65

12:                                               ; preds = %22, %1
  %13 = load i32, ptr %5, align 4, !dbg !66
  %14 = load i32, ptr %2, align 4, !dbg !68
  %15 = icmp slt i32 %13, %14, !dbg !69
  br i1 %15, label %16, label %25, !dbg !70

16:                                               ; preds = %12
  %17 = load i32, ptr %5, align 4, !dbg !71
  %18 = mul nsw i32 %17, 3, !dbg !72
  %19 = load i32, ptr %5, align 4, !dbg !73
  %20 = sext i32 %19 to i64, !dbg !74
  %21 = getelementptr inbounds i32, ptr %11, i64 %20, !dbg !74
  store i32 %18, ptr %21, align 4, !dbg !75
  br label %22, !dbg !74

22:                                               ; preds = %16
  %23 = load i32, ptr %5, align 4, !dbg !76
  %24 = add nsw i32 %23, 1, !dbg !76
  store i32 %24, ptr %5, align 4, !dbg !76
  br label %12, !dbg !77, !llvm.loop !78

25:                                               ; preds = %12
    #dbg_declare(ptr %6, !80, !DIExpression(), !81)
  store i32 0, ptr %6, align 4, !dbg !81
    #dbg_declare(ptr %7, !82, !DIExpression(), !84)
  store i32 0, ptr %7, align 4, !dbg !84
  br label %26, !dbg !85

26:                                               ; preds = %42, %25
  %27 = load i32, ptr %7, align 4, !dbg !86
  %28 = load i32, ptr %2, align 4, !dbg !88
  %29 = icmp slt i32 %27, %28, !dbg !89
  br i1 %29, label %30, label %45, !dbg !90

30:                                               ; preds = %26
  %31 = load i32, ptr %2, align 4, !dbg !91
  %32 = sub nsw i32 %31, 1, !dbg !92
  %33 = load i32, ptr %7, align 4, !dbg !93
  %34 = sub nsw i32 %32, %33, !dbg !94
  %35 = sext i32 %34 to i64, !dbg !95
  %36 = getelementptr inbounds i32, ptr %11, i64 %35, !dbg !95
  %37 = load i32, ptr %36, align 4, !dbg !95
  %38 = load i32, ptr %7, align 4, !dbg !96
  %39 = mul nsw i32 %37, %38, !dbg !97
  %40 = load i32, ptr %6, align 4, !dbg !98
  %41 = add nsw i32 %40, %39, !dbg !98
  store i32 %41, ptr %6, align 4, !dbg !98
  br label %42, !dbg !99

42:                                               ; preds = %30
  %43 = load i32, ptr %7, align 4, !dbg !100
  %44 = add nsw i32 %43, 1, !dbg !100
  store i32 %44, ptr %7, align 4, !dbg !100
  br label %26, !dbg !101, !llvm.loop !102

45:                                               ; preds = %26
  %46 = load i32, ptr %6, align 4, !dbg !104
  %47 = load ptr, ptr %3, align 8, !dbg !105
  call void @llvm.stackrestore.p0(ptr %47), !dbg !105
  ret i32 %46, !dbg !105
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/vla_alloca.c", directory: ".", checksumkind: CSK_MD5, checksum: "29d34de56abf050abe94f56fbe4260da")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !17, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "t", scope: !16, file: !2, line: 10, type: !19)
!22 = !DILocation(line: 10, column: 7, scope: !16)
!23 = !DILocalVariable(name: "n", scope: !24, file: !2, line: 11, type: !19)
!24 = distinct !DILexicalBlock(scope: !16, file: !2, line: 11, column: 3)
!25 = !DILocation(line: 11, column: 12, scope: !24)
!26 = !DILocation(line: 11, column: 8, scope: !24)
!27 = !DILocation(line: 11, column: 19, scope: !28)
!28 = distinct !DILexicalBlock(scope: !24, file: !2, line: 11, column: 3)
!29 = !DILocation(line: 11, column: 21, scope: !28)
!30 = !DILocation(line: 11, column: 3, scope: !24)
!31 = !DILocation(line: 11, column: 44, scope: !32)
!32 = distinct !DILexicalBlock(scope: !28, file: !2, line: 11, column: 35)
!33 = !DILocation(line: 11, column: 42, scope: !32)
!34 = !DILocation(line: 11, column: 39, scope: !32)
!35 = !DILocation(line: 11, column: 65, scope: !32)
!36 = !DILocation(line: 11, column: 63, scope: !32)
!37 = !DILocation(line: 11, column: 48, scope: !32)
!38 = !DILocation(line: 11, column: 70, scope: !32)
!39 = !DILocation(line: 11, column: 29, scope: !28)
!40 = !DILocation(line: 11, column: 3, scope: !28)
!41 = distinct !{!41, !30, !42, !43}
!42 = !DILocation(line: 11, column: 70, scope: !24)
!43 = !{!"llvm.loop.mustprogress"}
!44 = !DILocation(line: 12, column: 10, scope: !16)
!45 = !DILocation(line: 12, column: 12, scope: !16)
!46 = !DILocation(line: 12, column: 3, scope: !16)
!47 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !48, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!48 = !DISubroutineType(types: !49)
!49 = !{!19, !19}
!50 = !DILocalVariable(name: "n", arg: 1, scope: !47, file: !2, line: 2, type: !19)
!51 = !DILocation(line: 2, column: 18, scope: !47)
!52 = !DILocation(line: 3, column: 11, scope: !47)
!53 = !DILocation(line: 3, column: 3, scope: !47)
!54 = !DILocalVariable(name: "__vla_expr0", scope: !47, type: !55, flags: DIFlagArtificial)
!55 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!56 = !DILocation(line: 0, scope: !47)
!57 = !DILocalVariable(name: "vla", scope: !47, file: !2, line: 3, type: !58)
!58 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, elements: !59)
!59 = !{!60}
!60 = !DISubrange(count: !54)
!61 = !DILocation(line: 3, column: 7, scope: !47)
!62 = !DILocalVariable(name: "i", scope: !63, file: !2, line: 4, type: !19)
!63 = distinct !DILexicalBlock(scope: !47, file: !2, line: 4, column: 3)
!64 = !DILocation(line: 4, column: 12, scope: !63)
!65 = !DILocation(line: 4, column: 8, scope: !63)
!66 = !DILocation(line: 4, column: 19, scope: !67)
!67 = distinct !DILexicalBlock(scope: !63, file: !2, line: 4, column: 3)
!68 = !DILocation(line: 4, column: 23, scope: !67)
!69 = !DILocation(line: 4, column: 21, scope: !67)
!70 = !DILocation(line: 4, column: 3, scope: !63)
!71 = !DILocation(line: 4, column: 40, scope: !67)
!72 = !DILocation(line: 4, column: 42, scope: !67)
!73 = !DILocation(line: 4, column: 35, scope: !67)
!74 = !DILocation(line: 4, column: 31, scope: !67)
!75 = !DILocation(line: 4, column: 38, scope: !67)
!76 = !DILocation(line: 4, column: 27, scope: !67)
!77 = !DILocation(line: 4, column: 3, scope: !67)
!78 = distinct !{!78, !70, !79, !43}
!79 = !DILocation(line: 4, column: 44, scope: !63)
!80 = !DILocalVariable(name: "s", scope: !47, file: !2, line: 5, type: !19)
!81 = !DILocation(line: 5, column: 7, scope: !47)
!82 = !DILocalVariable(name: "i", scope: !83, file: !2, line: 6, type: !19)
!83 = distinct !DILexicalBlock(scope: !47, file: !2, line: 6, column: 3)
!84 = !DILocation(line: 6, column: 12, scope: !83)
!85 = !DILocation(line: 6, column: 8, scope: !83)
!86 = !DILocation(line: 6, column: 19, scope: !87)
!87 = distinct !DILexicalBlock(scope: !83, file: !2, line: 6, column: 3)
!88 = !DILocation(line: 6, column: 23, scope: !87)
!89 = !DILocation(line: 6, column: 21, scope: !87)
!90 = !DILocation(line: 6, column: 3, scope: !83)
!91 = !DILocation(line: 6, column: 40, scope: !87)
!92 = !DILocation(line: 6, column: 42, scope: !87)
!93 = !DILocation(line: 6, column: 48, scope: !87)
!94 = !DILocation(line: 6, column: 46, scope: !87)
!95 = !DILocation(line: 6, column: 36, scope: !87)
!96 = !DILocation(line: 6, column: 53, scope: !87)
!97 = !DILocation(line: 6, column: 51, scope: !87)
!98 = !DILocation(line: 6, column: 33, scope: !87)
!99 = !DILocation(line: 6, column: 31, scope: !87)
!100 = !DILocation(line: 6, column: 27, scope: !87)
!101 = !DILocation(line: 6, column: 3, scope: !87)
!102 = distinct !{!102, !90, !103, !43}
!103 = !DILocation(line: 6, column: 53, scope: !83)
!104 = !DILocation(line: 7, column: 10, scope: !47)
!105 = !DILocation(line: 8, column: 1, scope: !47)
