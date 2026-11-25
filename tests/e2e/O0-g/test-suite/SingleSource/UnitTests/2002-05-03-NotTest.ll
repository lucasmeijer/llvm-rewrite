; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [26 x i8] c"Bitwise Not: %d %d %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [32 x i8] c"Boolean Not: %d %d %d %d %d %d\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @testBitWiseNot(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !21 {
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %5, align 4
    #dbg_declare(ptr %5, !26, !DIExpression(), !27)
  store i32 %1, ptr %6, align 4
    #dbg_declare(ptr %6, !28, !DIExpression(), !29)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !30, !DIExpression(), !31)
  store i32 %3, ptr %8, align 4
    #dbg_declare(ptr %8, !32, !DIExpression(), !33)
  %9 = load i32, ptr %5, align 4, !dbg !34
  %10 = xor i32 %9, -1, !dbg !35
  %11 = load i32, ptr %6, align 4, !dbg !36
  %12 = xor i32 %11, -1, !dbg !37
  %13 = load i32, ptr %7, align 4, !dbg !38
  %14 = xor i32 %13, -1, !dbg !39
  %15 = load i32, ptr %8, align 4, !dbg !40
  %16 = xor i32 %15, -1, !dbg !41
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10, i32 noundef %12, i32 noundef %14, i32 noundef %16), !dbg !42
  ret void, !dbg !43
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @testBooleanNot(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !44 {
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %5, align 4
    #dbg_declare(ptr %5, !45, !DIExpression(), !46)
  store i32 %1, ptr %6, align 4
    #dbg_declare(ptr %6, !47, !DIExpression(), !48)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !49, !DIExpression(), !50)
  store i32 %3, ptr %8, align 4
    #dbg_declare(ptr %8, !51, !DIExpression(), !52)
  %9 = load i32, ptr %5, align 4, !dbg !53
  %10 = icmp sgt i32 %9, 0, !dbg !54
  br i1 %10, label %11, label %14, !dbg !55

11:                                               ; preds = %4
  %12 = load i32, ptr %6, align 4, !dbg !56
  %13 = icmp sgt i32 %12, 0, !dbg !57
  br label %14

14:                                               ; preds = %11, %4
  %15 = phi i1 [ false, %4 ], [ %13, %11 ], !dbg !58
  %16 = xor i1 %15, true, !dbg !59
  %17 = zext i1 %16 to i32, !dbg !59
  %18 = load i32, ptr %5, align 4, !dbg !60
  %19 = icmp sgt i32 %18, 0, !dbg !61
  br i1 %19, label %20, label %23, !dbg !62

20:                                               ; preds = %14
  %21 = load i32, ptr %7, align 4, !dbg !63
  %22 = icmp sgt i32 %21, 0, !dbg !64
  br label %23

23:                                               ; preds = %20, %14
  %24 = phi i1 [ false, %14 ], [ %22, %20 ], !dbg !58
  %25 = xor i1 %24, true, !dbg !65
  %26 = zext i1 %25 to i32, !dbg !65
  %27 = load i32, ptr %5, align 4, !dbg !66
  %28 = icmp sgt i32 %27, 0, !dbg !67
  br i1 %28, label %29, label %32, !dbg !68

29:                                               ; preds = %23
  %30 = load i32, ptr %8, align 4, !dbg !69
  %31 = icmp sgt i32 %30, 0, !dbg !70
  br label %32

32:                                               ; preds = %29, %23
  %33 = phi i1 [ false, %23 ], [ %31, %29 ], !dbg !58
  %34 = xor i1 %33, true, !dbg !71
  %35 = zext i1 %34 to i32, !dbg !71
  %36 = load i32, ptr %6, align 4, !dbg !72
  %37 = icmp sgt i32 %36, 0, !dbg !73
  br i1 %37, label %38, label %41, !dbg !74

38:                                               ; preds = %32
  %39 = load i32, ptr %7, align 4, !dbg !75
  %40 = icmp sgt i32 %39, 0, !dbg !76
  br label %41

41:                                               ; preds = %38, %32
  %42 = phi i1 [ false, %32 ], [ %40, %38 ], !dbg !58
  %43 = xor i1 %42, true, !dbg !77
  %44 = zext i1 %43 to i32, !dbg !77
  %45 = load i32, ptr %6, align 4, !dbg !78
  %46 = icmp sgt i32 %45, 0, !dbg !79
  br i1 %46, label %47, label %50, !dbg !80

47:                                               ; preds = %41
  %48 = load i32, ptr %8, align 4, !dbg !81
  %49 = icmp sgt i32 %48, 0, !dbg !82
  br label %50

50:                                               ; preds = %47, %41
  %51 = phi i1 [ false, %41 ], [ %49, %47 ], !dbg !58
  %52 = xor i1 %51, true, !dbg !83
  %53 = zext i1 %52 to i32, !dbg !83
  %54 = load i32, ptr %7, align 4, !dbg !84
  %55 = icmp sgt i32 %54, 0, !dbg !85
  br i1 %55, label %56, label %59, !dbg !86

56:                                               ; preds = %50
  %57 = load i32, ptr %8, align 4, !dbg !87
  %58 = icmp sgt i32 %57, 0, !dbg !88
  br label %59

59:                                               ; preds = %56, %50
  %60 = phi i1 [ false, %50 ], [ %58, %56 ], !dbg !58
  %61 = xor i1 %60, true, !dbg !89
  %62 = zext i1 %61 to i32, !dbg !89
  %63 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %17, i32 noundef %26, i32 noundef %35, i32 noundef %44, i32 noundef %53, i32 noundef %62), !dbg !90
  ret void, !dbg !91
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !92 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @testBitWiseNot(i32 noundef 1, i32 noundef 2, i32 noundef -3, i32 noundef 5), !dbg !95
  call void @testBooleanNot(i32 noundef 1, i32 noundef 2, i32 noundef -3, i32 noundef 5), !dbg !96
  ret i32 0, !dbg !97
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-03-NotTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "f0bcbe47b089532bd51bf3f417133283")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 208, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 26)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 256, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 32)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "testBitWiseNot", scope: !2, file: !2, line: 4, type: !22, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{null, !24, !24, !24, !24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{}
!26 = !DILocalVariable(name: "A", arg: 1, scope: !21, file: !2, line: 4, type: !24)
!27 = !DILocation(line: 4, column: 25, scope: !21)
!28 = !DILocalVariable(name: "B", arg: 2, scope: !21, file: !2, line: 4, type: !24)
!29 = !DILocation(line: 4, column: 32, scope: !21)
!30 = !DILocalVariable(name: "C", arg: 3, scope: !21, file: !2, line: 4, type: !24)
!31 = !DILocation(line: 4, column: 39, scope: !21)
!32 = !DILocalVariable(name: "D", arg: 4, scope: !21, file: !2, line: 4, type: !24)
!33 = !DILocation(line: 4, column: 46, scope: !21)
!34 = !DILocation(line: 5, column: 41, scope: !21)
!35 = !DILocation(line: 5, column: 40, scope: !21)
!36 = !DILocation(line: 5, column: 45, scope: !21)
!37 = !DILocation(line: 5, column: 44, scope: !21)
!38 = !DILocation(line: 5, column: 49, scope: !21)
!39 = !DILocation(line: 5, column: 48, scope: !21)
!40 = !DILocation(line: 5, column: 53, scope: !21)
!41 = !DILocation(line: 5, column: 52, scope: !21)
!42 = !DILocation(line: 5, column: 3, scope: !21)
!43 = !DILocation(line: 6, column: 1, scope: !21)
!44 = distinct !DISubprogram(name: "testBooleanNot", scope: !2, file: !2, line: 8, type: !22, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!45 = !DILocalVariable(name: "A", arg: 1, scope: !44, file: !2, line: 8, type: !24)
!46 = !DILocation(line: 8, column: 25, scope: !44)
!47 = !DILocalVariable(name: "B", arg: 2, scope: !44, file: !2, line: 8, type: !24)
!48 = !DILocation(line: 8, column: 32, scope: !44)
!49 = !DILocalVariable(name: "C", arg: 3, scope: !44, file: !2, line: 8, type: !24)
!50 = !DILocation(line: 8, column: 39, scope: !44)
!51 = !DILocalVariable(name: "D", arg: 4, scope: !44, file: !2, line: 8, type: !24)
!52 = !DILocation(line: 8, column: 46, scope: !44)
!53 = !DILocation(line: 10, column: 12, scope: !44)
!54 = !DILocation(line: 10, column: 14, scope: !44)
!55 = !DILocation(line: 10, column: 18, scope: !44)
!56 = !DILocation(line: 10, column: 21, scope: !44)
!57 = !DILocation(line: 10, column: 23, scope: !44)
!58 = !DILocation(line: 0, scope: !44)
!59 = !DILocation(line: 10, column: 10, scope: !44)
!60 = !DILocation(line: 11, column: 12, scope: !44)
!61 = !DILocation(line: 11, column: 14, scope: !44)
!62 = !DILocation(line: 11, column: 18, scope: !44)
!63 = !DILocation(line: 11, column: 21, scope: !44)
!64 = !DILocation(line: 11, column: 23, scope: !44)
!65 = !DILocation(line: 11, column: 10, scope: !44)
!66 = !DILocation(line: 12, column: 12, scope: !44)
!67 = !DILocation(line: 12, column: 14, scope: !44)
!68 = !DILocation(line: 12, column: 18, scope: !44)
!69 = !DILocation(line: 12, column: 21, scope: !44)
!70 = !DILocation(line: 12, column: 23, scope: !44)
!71 = !DILocation(line: 12, column: 10, scope: !44)
!72 = !DILocation(line: 13, column: 12, scope: !44)
!73 = !DILocation(line: 13, column: 14, scope: !44)
!74 = !DILocation(line: 13, column: 18, scope: !44)
!75 = !DILocation(line: 13, column: 21, scope: !44)
!76 = !DILocation(line: 13, column: 23, scope: !44)
!77 = !DILocation(line: 13, column: 10, scope: !44)
!78 = !DILocation(line: 14, column: 12, scope: !44)
!79 = !DILocation(line: 14, column: 14, scope: !44)
!80 = !DILocation(line: 14, column: 18, scope: !44)
!81 = !DILocation(line: 14, column: 21, scope: !44)
!82 = !DILocation(line: 14, column: 23, scope: !44)
!83 = !DILocation(line: 14, column: 10, scope: !44)
!84 = !DILocation(line: 15, column: 12, scope: !44)
!85 = !DILocation(line: 15, column: 14, scope: !44)
!86 = !DILocation(line: 15, column: 18, scope: !44)
!87 = !DILocation(line: 15, column: 21, scope: !44)
!88 = !DILocation(line: 15, column: 23, scope: !44)
!89 = !DILocation(line: 15, column: 10, scope: !44)
!90 = !DILocation(line: 9, column: 3, scope: !44)
!91 = !DILocation(line: 17, column: 1, scope: !44)
!92 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !93, scopeLine: 19, spFlags: DISPFlagDefinition, unit: !12)
!93 = !DISubroutineType(types: !94)
!94 = !{!24}
!95 = !DILocation(line: 20, column: 3, scope: !92)
!96 = !DILocation(line: 21, column: 3, scope: !92)
!97 = !DILocation(line: 22, column: 3, scope: !92)
