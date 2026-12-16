; @source: tests/e2e/src/calls/stack_args_noreturn.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/stack_args_noreturn.c'
source_filename = "tests/e2e/src/calls/stack_args_noreturn.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [8 x i8] c"%d %lu\0A\00", align 1, !dbg !0
@seed = dso_local global i64 81985529216486895, align 8, !dbg !7
@stdout = external global ptr, align 8

; Function Attrs: noinline nounwind uwtable
define dso_local void @show(i32 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7, i64 noundef %8) #0 !dbg !22 {
  %10 = alloca i32, align 4
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca [8 x i64], align 16
  %20 = alloca i64, align 8
  %21 = alloca i32, align 4
  store i32 %0, ptr %10, align 4
    #dbg_declare(ptr %10, !27, !DIExpression(), !28)
  store i64 %1, ptr %11, align 8
    #dbg_declare(ptr %11, !29, !DIExpression(), !30)
  store i64 %2, ptr %12, align 8
    #dbg_declare(ptr %12, !31, !DIExpression(), !32)
  store i64 %3, ptr %13, align 8
    #dbg_declare(ptr %13, !33, !DIExpression(), !34)
  store i64 %4, ptr %14, align 8
    #dbg_declare(ptr %14, !35, !DIExpression(), !36)
  store i64 %5, ptr %15, align 8
    #dbg_declare(ptr %15, !37, !DIExpression(), !38)
  store i64 %6, ptr %16, align 8
    #dbg_declare(ptr %16, !39, !DIExpression(), !40)
  store i64 %7, ptr %17, align 8
    #dbg_declare(ptr %17, !41, !DIExpression(), !42)
  store i64 %8, ptr %18, align 8
    #dbg_declare(ptr %18, !43, !DIExpression(), !44)
    #dbg_declare(ptr %19, !45, !DIExpression(), !47)
  %22 = load i64, ptr %11, align 8, !dbg !48
  store i64 %22, ptr %19, align 8, !dbg !49
  %23 = getelementptr inbounds i64, ptr %19, i64 1, !dbg !49
  %24 = load i64, ptr %12, align 8, !dbg !50
  store i64 %24, ptr %23, align 8, !dbg !49
  %25 = getelementptr inbounds i64, ptr %19, i64 2, !dbg !49
  %26 = load i64, ptr %13, align 8, !dbg !51
  store i64 %26, ptr %25, align 8, !dbg !49
  %27 = getelementptr inbounds i64, ptr %19, i64 3, !dbg !49
  %28 = load i64, ptr %14, align 8, !dbg !52
  store i64 %28, ptr %27, align 8, !dbg !49
  %29 = getelementptr inbounds i64, ptr %19, i64 4, !dbg !49
  %30 = load i64, ptr %15, align 8, !dbg !53
  store i64 %30, ptr %29, align 8, !dbg !49
  %31 = getelementptr inbounds i64, ptr %19, i64 5, !dbg !49
  %32 = load i64, ptr %16, align 8, !dbg !54
  store i64 %32, ptr %31, align 8, !dbg !49
  %33 = getelementptr inbounds i64, ptr %19, i64 6, !dbg !49
  %34 = load i64, ptr %17, align 8, !dbg !55
  store i64 %34, ptr %33, align 8, !dbg !49
  %35 = getelementptr inbounds i64, ptr %19, i64 7, !dbg !49
  %36 = load i64, ptr %18, align 8, !dbg !56
  store i64 %36, ptr %35, align 8, !dbg !49
    #dbg_declare(ptr %20, !57, !DIExpression(), !58)
  store i64 0, ptr %20, align 8, !dbg !58
    #dbg_declare(ptr %21, !59, !DIExpression(), !61)
  store i32 0, ptr %21, align 4, !dbg !61
  br label %37, !dbg !62

37:                                               ; preds = %54, %9
  %38 = load i32, ptr %21, align 4, !dbg !63
  %39 = load i32, ptr %10, align 4, !dbg !65
  %40 = icmp slt i32 %38, %39, !dbg !66
  br i1 %40, label %41, label %44, !dbg !67

41:                                               ; preds = %37
  %42 = load i32, ptr %21, align 4, !dbg !68
  %43 = icmp slt i32 %42, 8, !dbg !69
  br label %44

44:                                               ; preds = %41, %37
  %45 = phi i1 [ false, %37 ], [ %43, %41 ], !dbg !70
  br i1 %45, label %46, label %57, !dbg !71

46:                                               ; preds = %44
  %47 = load i64, ptr %20, align 8, !dbg !72
  %48 = mul i64 %47, 31, !dbg !73
  %49 = load i32, ptr %21, align 4, !dbg !74
  %50 = sext i32 %49 to i64, !dbg !75
  %51 = getelementptr inbounds [8 x i64], ptr %19, i64 0, i64 %50, !dbg !75
  %52 = load i64, ptr %51, align 8, !dbg !75
  %53 = add i64 %48, %52, !dbg !76
  store i64 %53, ptr %20, align 8, !dbg !77
  br label %54, !dbg !78

54:                                               ; preds = %46
  %55 = load i32, ptr %21, align 4, !dbg !79
  %56 = add nsw i32 %55, 1, !dbg !79
  store i32 %56, ptr %21, align 4, !dbg !79
  br label %37, !dbg !80, !llvm.loop !81

57:                                               ; preds = %44
  %58 = load i32, ptr %10, align 4, !dbg !84
  %59 = load i64, ptr %20, align 8, !dbg !85
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %58, i64 noundef %59), !dbg !86
  ret void, !dbg !87
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !88 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !91, !DIExpression(), !92)
  %4 = load volatile i64, ptr @seed, align 8, !dbg !93
  store i64 %4, ptr %2, align 8, !dbg !92
  call void @show(i32 noundef 6, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 0, i64 noundef 0), !dbg !94
  %5 = load i64, ptr %2, align 8, !dbg !95
  call void @show(i32 noundef 7, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %5, i64 noundef 0), !dbg !96
  %6 = load i64, ptr %2, align 8, !dbg !97
  call void @show(i32 noundef 8, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %6), !dbg !98
  %7 = load i64, ptr %2, align 8, !dbg !99
  %8 = load i64, ptr %2, align 8, !dbg !100
  %9 = load i64, ptr %2, align 8, !dbg !101
  %10 = load i64, ptr %2, align 8, !dbg !102
  %11 = load i64, ptr %2, align 8, !dbg !103
  %12 = load i64, ptr %2, align 8, !dbg !104
  %13 = load i64, ptr %2, align 8, !dbg !105
  %14 = load i64, ptr %2, align 8, !dbg !106
  call void @show(i32 noundef 8, i64 noundef %7, i64 noundef %8, i64 noundef %9, i64 noundef %10, i64 noundef %11, i64 noundef %12, i64 noundef %13, i64 noundef %14), !dbg !107
    #dbg_declare(ptr %3, !108, !DIExpression(), !109)
  %15 = load volatile i64, ptr @seed, align 8, !dbg !110
  %16 = add nsw i64 %15, 42, !dbg !111
  store i64 %16, ptr %3, align 8, !dbg !109
  %17 = load i64, ptr %3, align 8, !dbg !112
  %18 = load i64, ptr %3, align 8, !dbg !113
  %19 = add nsw i64 %18, 1, !dbg !114
  %20 = load i64, ptr %3, align 8, !dbg !115
  %21 = add nsw i64 %20, 2, !dbg !116
  call void @show(i32 noundef 8, i64 noundef %17, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %19, i64 noundef %21), !dbg !117
  %22 = load ptr, ptr @stdout, align 8, !dbg !118
  %23 = call i32 @fflush(ptr noundef %22), !dbg !119
  call void @exit(i32 noundef 0) #3, !dbg !120
  unreachable, !dbg !120
}

declare i32 @fflush(ptr noundef) #1

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!15, !16, !17, !18, !19, !20}
!llvm.ident = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/stack_args_noreturn.c", directory: ".", checksumkind: CSK_MD5, checksum: "702632e6cf7281bdc60584dbf35f46c6")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 8)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "seed", scope: !9, file: !2, line: 13, type: !13, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !12, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11}
!11 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!12 = !{!0, !7}
!13 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !14)
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{i32 7, !"frame-pointer", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = distinct !DISubprogram(name: "show", scope: !2, file: !2, line: 6, type: !23, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !26)
!23 = !DISubroutineType(types: !24)
!24 = !{null, !25, !14, !14, !14, !14, !14, !14, !14, !14}
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !{}
!27 = !DILocalVariable(name: "n", arg: 1, scope: !22, file: !2, line: 6, type: !25)
!28 = !DILocation(line: 6, column: 41, scope: !22)
!29 = !DILocalVariable(name: "a", arg: 2, scope: !22, file: !2, line: 6, type: !14)
!30 = !DILocation(line: 6, column: 49, scope: !22)
!31 = !DILocalVariable(name: "b", arg: 3, scope: !22, file: !2, line: 6, type: !14)
!32 = !DILocation(line: 6, column: 57, scope: !22)
!33 = !DILocalVariable(name: "c", arg: 4, scope: !22, file: !2, line: 6, type: !14)
!34 = !DILocation(line: 6, column: 65, scope: !22)
!35 = !DILocalVariable(name: "d", arg: 5, scope: !22, file: !2, line: 6, type: !14)
!36 = !DILocation(line: 6, column: 73, scope: !22)
!37 = !DILocalVariable(name: "e", arg: 6, scope: !22, file: !2, line: 6, type: !14)
!38 = !DILocation(line: 6, column: 81, scope: !22)
!39 = !DILocalVariable(name: "f", arg: 7, scope: !22, file: !2, line: 6, type: !14)
!40 = !DILocation(line: 6, column: 89, scope: !22)
!41 = !DILocalVariable(name: "g", arg: 8, scope: !22, file: !2, line: 6, type: !14)
!42 = !DILocation(line: 6, column: 97, scope: !22)
!43 = !DILocalVariable(name: "h", arg: 9, scope: !22, file: !2, line: 6, type: !14)
!44 = !DILocation(line: 6, column: 105, scope: !22)
!45 = !DILocalVariable(name: "v", scope: !22, file: !2, line: 7, type: !46)
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 512, elements: !5)
!47 = !DILocation(line: 7, column: 10, scope: !22)
!48 = !DILocation(line: 7, column: 18, scope: !22)
!49 = !DILocation(line: 7, column: 17, scope: !22)
!50 = !DILocation(line: 7, column: 21, scope: !22)
!51 = !DILocation(line: 7, column: 24, scope: !22)
!52 = !DILocation(line: 7, column: 27, scope: !22)
!53 = !DILocation(line: 7, column: 30, scope: !22)
!54 = !DILocation(line: 7, column: 33, scope: !22)
!55 = !DILocation(line: 7, column: 36, scope: !22)
!56 = !DILocation(line: 7, column: 39, scope: !22)
!57 = !DILocalVariable(name: "s", scope: !22, file: !2, line: 8, type: !11)
!58 = !DILocation(line: 8, column: 19, scope: !22)
!59 = !DILocalVariable(name: "i", scope: !60, file: !2, line: 9, type: !25)
!60 = distinct !DILexicalBlock(scope: !22, file: !2, line: 9, column: 5)
!61 = !DILocation(line: 9, column: 14, scope: !60)
!62 = !DILocation(line: 9, column: 10, scope: !60)
!63 = !DILocation(line: 9, column: 21, scope: !64)
!64 = distinct !DILexicalBlock(scope: !60, file: !2, line: 9, column: 5)
!65 = !DILocation(line: 9, column: 25, scope: !64)
!66 = !DILocation(line: 9, column: 23, scope: !64)
!67 = !DILocation(line: 9, column: 27, scope: !64)
!68 = !DILocation(line: 9, column: 30, scope: !64)
!69 = !DILocation(line: 9, column: 32, scope: !64)
!70 = !DILocation(line: 0, scope: !64)
!71 = !DILocation(line: 9, column: 5, scope: !60)
!72 = !DILocation(line: 9, column: 46, scope: !64)
!73 = !DILocation(line: 9, column: 48, scope: !64)
!74 = !DILocation(line: 9, column: 74, scope: !64)
!75 = !DILocation(line: 9, column: 72, scope: !64)
!76 = !DILocation(line: 9, column: 54, scope: !64)
!77 = !DILocation(line: 9, column: 44, scope: !64)
!78 = !DILocation(line: 9, column: 42, scope: !64)
!79 = !DILocation(line: 9, column: 38, scope: !64)
!80 = !DILocation(line: 9, column: 5, scope: !64)
!81 = distinct !{!81, !71, !82, !83}
!82 = !DILocation(line: 9, column: 75, scope: !60)
!83 = !{!"llvm.loop.mustprogress"}
!84 = !DILocation(line: 10, column: 24, scope: !22)
!85 = !DILocation(line: 10, column: 27, scope: !22)
!86 = !DILocation(line: 10, column: 5, scope: !22)
!87 = !DILocation(line: 11, column: 1, scope: !22)
!88 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !89, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !26)
!89 = !DISubroutineType(types: !90)
!90 = !{!25}
!91 = !DILocalVariable(name: "k", scope: !88, file: !2, line: 16, type: !14)
!92 = !DILocation(line: 16, column: 10, scope: !88)
!93 = !DILocation(line: 16, column: 14, scope: !88)
!94 = !DILocation(line: 17, column: 5, scope: !88)
!95 = !DILocation(line: 18, column: 31, scope: !88)
!96 = !DILocation(line: 18, column: 5, scope: !88)
!97 = !DILocation(line: 19, column: 34, scope: !88)
!98 = !DILocation(line: 19, column: 5, scope: !88)
!99 = !DILocation(line: 20, column: 13, scope: !88)
!100 = !DILocation(line: 20, column: 16, scope: !88)
!101 = !DILocation(line: 20, column: 19, scope: !88)
!102 = !DILocation(line: 20, column: 22, scope: !88)
!103 = !DILocation(line: 20, column: 25, scope: !88)
!104 = !DILocation(line: 20, column: 28, scope: !88)
!105 = !DILocation(line: 20, column: 31, scope: !88)
!106 = !DILocation(line: 20, column: 34, scope: !88)
!107 = !DILocation(line: 20, column: 5, scope: !88)
!108 = !DILocalVariable(name: "local", scope: !88, file: !2, line: 21, type: !14)
!109 = !DILocation(line: 21, column: 10, scope: !88)
!110 = !DILocation(line: 21, column: 18, scope: !88)
!111 = !DILocation(line: 21, column: 23, scope: !88)
!112 = !DILocation(line: 22, column: 13, scope: !88)
!113 = !DILocation(line: 22, column: 35, scope: !88)
!114 = !DILocation(line: 22, column: 41, scope: !88)
!115 = !DILocation(line: 22, column: 46, scope: !88)
!116 = !DILocation(line: 22, column: 52, scope: !88)
!117 = !DILocation(line: 22, column: 5, scope: !88)
!118 = !DILocation(line: 23, column: 12, scope: !88)
!119 = !DILocation(line: 23, column: 5, scope: !88)
!120 = !DILocation(line: 24, column: 5, scope: !88)
