; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c"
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
  store i32 3, ptr %5, align 4, !dbg !28
  br label %6, !dbg !29

6:                                                ; preds = %19, %2
  %7 = load ptr, ptr %4, align 8, !dbg !30
  %8 = load i32, ptr %5, align 4, !dbg !32
  %9 = sub i32 %8, 1, !dbg !33
  %10 = zext i32 %9 to i64, !dbg !30
  %11 = getelementptr inbounds nuw i32, ptr %7, i64 %10, !dbg !30
  %12 = load i32, ptr %11, align 4, !dbg !30
  %13 = load ptr, ptr %4, align 8, !dbg !34
  %14 = load i32, ptr %5, align 4, !dbg !35
  %15 = zext i32 %14 to i64, !dbg !34
  %16 = getelementptr inbounds nuw i32, ptr %13, i64 %15, !dbg !34
  store i32 %12, ptr %16, align 4, !dbg !36
  %17 = load i32, ptr %5, align 4, !dbg !37
  %18 = add i32 %17, -1, !dbg !37
  store i32 %18, ptr %5, align 4, !dbg !37
  br label %19, !dbg !38

19:                                               ; preds = %6
  %20 = load i32, ptr %5, align 4, !dbg !39
  %21 = load i32, ptr %3, align 4, !dbg !40
  %22 = icmp ugt i32 %20, %21, !dbg !41
  br i1 %22, label %6, label %23, !dbg !38, !llvm.loop !42

23:                                               ; preds = %19
  %24 = load i32, ptr %3, align 4, !dbg !45
  %25 = load ptr, ptr %4, align 8, !dbg !46
  %26 = getelementptr inbounds i32, ptr %25, i64 0, !dbg !46
  %27 = load i32, ptr %26, align 4, !dbg !46
  %28 = load ptr, ptr %4, align 8, !dbg !47
  %29 = getelementptr inbounds i32, ptr %28, i64 1, !dbg !47
  %30 = load i32, ptr %29, align 4, !dbg !47
  %31 = load ptr, ptr %4, align 8, !dbg !48
  %32 = getelementptr inbounds i32, ptr %31, i64 2, !dbg !48
  %33 = load i32, ptr %32, align 4, !dbg !48
  %34 = load ptr, ptr %4, align 8, !dbg !49
  %35 = getelementptr inbounds i32, ptr %34, i64 3, !dbg !49
  %36 = load i32, ptr %35, align 4, !dbg !49
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %24, i32 noundef %27, i32 noundef %30, i32 noundef %33, i32 noundef %36), !dbg !50
  ret void, !dbg !51
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !52 {
  %1 = alloca i32, align 4
  %2 = alloca [4 x i32], align 16
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !55, !DIExpression(), !59)
    #dbg_declare(ptr %3, !60, !DIExpression(), !61)
  store i32 0, ptr %3, align 4, !dbg !62
  br label %4, !dbg !64

4:                                                ; preds = %14, %0
  %5 = load i32, ptr %3, align 4, !dbg !65
  %6 = icmp slt i32 %5, 5, !dbg !67
  br i1 %6, label %7, label %17, !dbg !68

7:                                                ; preds = %4
  %8 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !69
  store i32 5, ptr %8, align 16, !dbg !71
  %9 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !72
  store i32 6, ptr %9, align 4, !dbg !73
  %10 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !74
  store i32 7, ptr %10, align 8, !dbg !75
  %11 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !76
  store i32 8, ptr %11, align 4, !dbg !77
  %12 = load i32, ptr %3, align 4, !dbg !78
  %13 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !79
  call void @foo(i32 noundef %12, ptr noundef %13), !dbg !80
  br label %14, !dbg !81

14:                                               ; preds = %7
  %15 = load i32, ptr %3, align 4, !dbg !82
  %16 = add nsw i32 %15, 1, !dbg !82
  store i32 %16, ptr %3, align 4, !dbg !82
  br label %4, !dbg !83, !llvm.loop !84

17:                                               ; preds = %4
  %18 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !86
  store i32 5, ptr %18, align 16, !dbg !87
  %19 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 1, !dbg !88
  store i32 6, ptr %19, align 4, !dbg !89
  %20 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 2, !dbg !90
  store i32 7, ptr %20, align 8, !dbg !91
  %21 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 3, !dbg !92
  store i32 8, ptr %21, align 4, !dbg !93
  %22 = getelementptr inbounds [4 x i32], ptr %2, i64 0, i64 0, !dbg !94
  call void @foo(i32 noundef -1, ptr noundef %22), !dbg !95
  ret i32 0, !dbg !96
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-04-20-LoopBug2.c", directory: ".", checksumkind: CSK_MD5, checksum: "a3b5aa3c9559876fc2473f99d3c59527")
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
!29 = !DILocation(line: 5, column: 3, scope: !16)
!30 = !DILocation(line: 6, column: 16, scope: !31)
!31 = distinct !DILexicalBlock(scope: !16, file: !2, line: 5, column: 6)
!32 = !DILocation(line: 6, column: 22, scope: !31)
!33 = !DILocation(line: 6, column: 23, scope: !31)
!34 = !DILocation(line: 6, column: 5, scope: !31)
!35 = !DILocation(line: 6, column: 11, scope: !31)
!36 = !DILocation(line: 6, column: 14, scope: !31)
!37 = !DILocation(line: 7, column: 6, scope: !31)
!38 = !DILocation(line: 8, column: 3, scope: !31)
!39 = !DILocation(line: 8, column: 13, scope: !16)
!40 = !DILocation(line: 8, column: 15, scope: !16)
!41 = !DILocation(line: 8, column: 14, scope: !16)
!42 = distinct !{!42, !29, !43, !44}
!43 = !DILocation(line: 8, column: 16, scope: !16)
!44 = !{!"llvm.loop.mustprogress"}
!45 = !DILocation(line: 9, column: 30, scope: !16)
!46 = !DILocation(line: 9, column: 33, scope: !16)
!47 = !DILocation(line: 9, column: 43, scope: !16)
!48 = !DILocation(line: 9, column: 53, scope: !16)
!49 = !DILocation(line: 9, column: 63, scope: !16)
!50 = !DILocation(line: 9, column: 3, scope: !16)
!51 = !DILocation(line: 10, column: 1, scope: !16)
!52 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !53, scopeLine: 11, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!53 = !DISubroutineType(types: !54)
!54 = !{!21}
!55 = !DILocalVariable(name: "array", scope: !52, file: !2, line: 12, type: !56)
!56 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 128, elements: !57)
!57 = !{!58}
!58 = !DISubrange(count: 4)
!59 = !DILocation(line: 12, column: 7, scope: !52)
!60 = !DILocalVariable(name: "i", scope: !52, file: !2, line: 12, type: !21)
!61 = !DILocation(line: 12, column: 17, scope: !52)
!62 = !DILocation(line: 13, column: 9, scope: !63)
!63 = distinct !DILexicalBlock(scope: !52, file: !2, line: 13, column: 3)
!64 = !DILocation(line: 13, column: 8, scope: !63)
!65 = !DILocation(line: 13, column: 13, scope: !66)
!66 = distinct !DILexicalBlock(scope: !63, file: !2, line: 13, column: 3)
!67 = !DILocation(line: 13, column: 14, scope: !66)
!68 = !DILocation(line: 13, column: 3, scope: !63)
!69 = !DILocation(line: 14, column: 5, scope: !70)
!70 = distinct !DILexicalBlock(scope: !66, file: !2, line: 13, column: 23)
!71 = !DILocation(line: 14, column: 14, scope: !70)
!72 = !DILocation(line: 14, column: 19, scope: !70)
!73 = !DILocation(line: 14, column: 28, scope: !70)
!74 = !DILocation(line: 14, column: 33, scope: !70)
!75 = !DILocation(line: 14, column: 42, scope: !70)
!76 = !DILocation(line: 14, column: 47, scope: !70)
!77 = !DILocation(line: 14, column: 56, scope: !70)
!78 = !DILocation(line: 15, column: 9, scope: !70)
!79 = !DILocation(line: 15, column: 12, scope: !70)
!80 = !DILocation(line: 15, column: 5, scope: !70)
!81 = !DILocation(line: 16, column: 3, scope: !70)
!82 = !DILocation(line: 13, column: 19, scope: !66)
!83 = !DILocation(line: 13, column: 3, scope: !66)
!84 = distinct !{!84, !68, !85, !44}
!85 = !DILocation(line: 16, column: 3, scope: !63)
!86 = !DILocation(line: 17, column: 3, scope: !52)
!87 = !DILocation(line: 17, column: 12, scope: !52)
!88 = !DILocation(line: 17, column: 17, scope: !52)
!89 = !DILocation(line: 17, column: 26, scope: !52)
!90 = !DILocation(line: 17, column: 31, scope: !52)
!91 = !DILocation(line: 17, column: 40, scope: !52)
!92 = !DILocation(line: 17, column: 45, scope: !52)
!93 = !DILocation(line: 17, column: 54, scope: !52)
!94 = !DILocation(line: 18, column: 20, scope: !52)
!95 = !DILocation(line: 18, column: 3, scope: !52)
!96 = !DILocation(line: 19, column: 3, scope: !52)
