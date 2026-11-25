; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [16 x i8] c"%d %d %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @foo(i32 noundef %0, ptr noundef %1) #0 !dbg !16 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !23, !DIExpression(), !24)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !25, !DIExpression(), !26)
    #dbg_declare(ptr %5, !27, !DIExpression(), !28)
  store i32 3, ptr %5, align 4, !dbg !29
  br label %6, !dbg !31

6:                                                ; preds = %21, %2
  %7 = load i32, ptr %5, align 4, !dbg !32
  %8 = load i32, ptr %3, align 4, !dbg !34
  %9 = icmp ugt i32 %7, %8, !dbg !35
  br i1 %9, label %10, label %24, !dbg !36

10:                                               ; preds = %6
  %11 = load ptr, ptr %4, align 8, !dbg !37
  %12 = load i32, ptr %5, align 4, !dbg !38
  %13 = sub i32 %12, 1, !dbg !39
  %14 = zext i32 %13 to i64, !dbg !37
  %15 = getelementptr inbounds nuw i32, ptr %11, i64 %14, !dbg !37
  %16 = load i32, ptr %15, align 4, !dbg !37
  %17 = load ptr, ptr %4, align 8, !dbg !40
  %18 = load i32, ptr %5, align 4, !dbg !41
  %19 = zext i32 %18 to i64, !dbg !40
  %20 = getelementptr inbounds nuw i32, ptr %17, i64 %19, !dbg !40
  store i32 %16, ptr %20, align 4, !dbg !42
  br label %21, !dbg !40

21:                                               ; preds = %10
  %22 = load i32, ptr %5, align 4, !dbg !43
  %23 = add i32 %22, -1, !dbg !43
  store i32 %23, ptr %5, align 4, !dbg !43
  br label %6, !dbg !44, !llvm.loop !45

24:                                               ; preds = %6
  %25 = load i32, ptr %3, align 4, !dbg !48
  %26 = load ptr, ptr %4, align 8, !dbg !49
  %27 = getelementptr inbounds i32, ptr %26, i64 0, !dbg !49
  %28 = load i32, ptr %27, align 4, !dbg !49
  %29 = load ptr, ptr %4, align 8, !dbg !50
  %30 = getelementptr inbounds i32, ptr %29, i64 1, !dbg !50
  %31 = load i32, ptr %30, align 4, !dbg !50
  %32 = load ptr, ptr %4, align 8, !dbg !51
  %33 = getelementptr inbounds i32, ptr %32, i64 2, !dbg !51
  %34 = load i32, ptr %33, align 4, !dbg !51
  %35 = load ptr, ptr %4, align 8, !dbg !52
  %36 = getelementptr inbounds i32, ptr %35, i64 3, !dbg !52
  %37 = load i32, ptr %36, align 4, !dbg !52
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25, i32 noundef %28, i32 noundef %31, i32 noundef %34, i32 noundef %37), !dbg !53
  ret void, !dbg !54
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !55 {
  %1 = alloca i32, align 4
  %2 = alloca [4 x i32], align 16
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !58, !DIExpression(), !62)
    #dbg_declare(ptr %3, !63, !DIExpression(), !64)
  store i32 0, ptr %3, align 4, !dbg !65
  br label %4, !dbg !67

4:                                                ; preds = %14, %0
  %5 = load i32, ptr %3, align 4, !dbg !68
  %6 = icmp slt i32 %5, 5, !dbg !70
  br i1 %6, label %7, label %17, !dbg !71

7:                                                ; preds = %4
  %8 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !72
  store i32 5, ptr %8, align 16, !dbg !74
  %9 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !75
  store i32 6, ptr %9, align 4, !dbg !76
  %10 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !77
  store i32 7, ptr %10, align 8, !dbg !78
  %11 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !79
  store i32 8, ptr %11, align 4, !dbg !80
  %12 = load i32, ptr %3, align 4, !dbg !81
  %13 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !82
  call void @foo(i32 noundef %12, ptr noundef %13), !dbg !83
  br label %14, !dbg !84

14:                                               ; preds = %7
  %15 = load i32, ptr %3, align 4, !dbg !85
  %16 = add nsw i32 %15, 1, !dbg !85
  store i32 %16, ptr %3, align 4, !dbg !85
  br label %4, !dbg !86, !llvm.loop !87

17:                                               ; preds = %4
  %18 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !89
  store i32 5, ptr %18, align 16, !dbg !90
  %19 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !91
  store i32 6, ptr %19, align 4, !dbg !92
  %20 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !93
  store i32 7, ptr %20, align 8, !dbg !94
  %21 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !95
  store i32 8, ptr %21, align 4, !dbg !96
  %22 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !97
  call void @foo(i32 noundef -1, ptr noundef %22), !dbg !98
  ret i32 0, !dbg !99
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-18-LoopBug.c", directory: ".", checksumkind: CSK_MD5, checksum: "6629e67c29e6bebaab1299075480e473")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19, !20}
!19 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !{}
!23 = !DILocalVariable(name: "i", arg: 1, scope: !16, file: !2, line: 3, type: !19)
!24 = !DILocation(line: 3, column: 24, scope: !16)
!25 = !DILocalVariable(name: "array", arg: 2, scope: !16, file: !2, line: 3, type: !20)
!26 = !DILocation(line: 3, column: 31, scope: !16)
!27 = !DILocalVariable(name: "j", scope: !16, file: !2, line: 4, type: !19)
!28 = !DILocation(line: 4, column: 16, scope: !16)
!29 = !DILocation(line: 5, column: 9, scope: !30)
!30 = distinct !DILexicalBlock(scope: !16, file: !2, line: 5, column: 3)
!31 = !DILocation(line: 5, column: 8, scope: !30)
!32 = !DILocation(line: 5, column: 13, scope: !33)
!33 = distinct !DILexicalBlock(scope: !30, file: !2, line: 5, column: 3)
!34 = !DILocation(line: 5, column: 15, scope: !33)
!35 = !DILocation(line: 5, column: 14, scope: !33)
!36 = !DILocation(line: 5, column: 3, scope: !30)
!37 = !DILocation(line: 6, column: 16, scope: !33)
!38 = !DILocation(line: 6, column: 22, scope: !33)
!39 = !DILocation(line: 6, column: 23, scope: !33)
!40 = !DILocation(line: 6, column: 5, scope: !33)
!41 = !DILocation(line: 6, column: 11, scope: !33)
!42 = !DILocation(line: 6, column: 14, scope: !33)
!43 = !DILocation(line: 5, column: 19, scope: !33)
!44 = !DILocation(line: 5, column: 3, scope: !33)
!45 = distinct !{!45, !36, !46, !47}
!46 = !DILocation(line: 6, column: 25, scope: !30)
!47 = !{!"llvm.loop.mustprogress"}
!48 = !DILocation(line: 7, column: 30, scope: !16)
!49 = !DILocation(line: 7, column: 33, scope: !16)
!50 = !DILocation(line: 7, column: 43, scope: !16)
!51 = !DILocation(line: 7, column: 53, scope: !16)
!52 = !DILocation(line: 7, column: 63, scope: !16)
!53 = !DILocation(line: 7, column: 3, scope: !16)
!54 = !DILocation(line: 8, column: 1, scope: !16)
!55 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !56, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!56 = !DISubroutineType(types: !57)
!57 = !{!21}
!58 = !DILocalVariable(name: "array", scope: !55, file: !2, line: 10, type: !59)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 128, elements: !60)
!60 = !{!61}
!61 = !DISubrange(count: 4)
!62 = !DILocation(line: 10, column: 7, scope: !55)
!63 = !DILocalVariable(name: "i", scope: !55, file: !2, line: 10, type: !21)
!64 = !DILocation(line: 10, column: 17, scope: !55)
!65 = !DILocation(line: 11, column: 9, scope: !66)
!66 = distinct !DILexicalBlock(scope: !55, file: !2, line: 11, column: 3)
!67 = !DILocation(line: 11, column: 8, scope: !66)
!68 = !DILocation(line: 11, column: 13, scope: !69)
!69 = distinct !DILexicalBlock(scope: !66, file: !2, line: 11, column: 3)
!70 = !DILocation(line: 11, column: 14, scope: !69)
!71 = !DILocation(line: 11, column: 3, scope: !66)
!72 = !DILocation(line: 12, column: 5, scope: !73)
!73 = distinct !DILexicalBlock(scope: !69, file: !2, line: 11, column: 23)
!74 = !DILocation(line: 12, column: 14, scope: !73)
!75 = !DILocation(line: 12, column: 19, scope: !73)
!76 = !DILocation(line: 12, column: 28, scope: !73)
!77 = !DILocation(line: 12, column: 33, scope: !73)
!78 = !DILocation(line: 12, column: 42, scope: !73)
!79 = !DILocation(line: 12, column: 47, scope: !73)
!80 = !DILocation(line: 12, column: 56, scope: !73)
!81 = !DILocation(line: 13, column: 9, scope: !73)
!82 = !DILocation(line: 13, column: 12, scope: !73)
!83 = !DILocation(line: 13, column: 5, scope: !73)
!84 = !DILocation(line: 14, column: 3, scope: !73)
!85 = !DILocation(line: 11, column: 19, scope: !69)
!86 = !DILocation(line: 11, column: 3, scope: !69)
!87 = distinct !{!87, !71, !88, !47}
!88 = !DILocation(line: 14, column: 3, scope: !66)
!89 = !DILocation(line: 15, column: 3, scope: !55)
!90 = !DILocation(line: 15, column: 12, scope: !55)
!91 = !DILocation(line: 15, column: 17, scope: !55)
!92 = !DILocation(line: 15, column: 26, scope: !55)
!93 = !DILocation(line: 15, column: 31, scope: !55)
!94 = !DILocation(line: 15, column: 40, scope: !55)
!95 = !DILocation(line: 15, column: 45, scope: !55)
!96 = !DILocation(line: 15, column: 54, scope: !55)
!97 = !DILocation(line: 16, column: 20, scope: !55)
!98 = !DILocation(line: 16, column: 3, scope: !55)
!99 = !DILocation(line: 17, column: 3, scope: !55)
