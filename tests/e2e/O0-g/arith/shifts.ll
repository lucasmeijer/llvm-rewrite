; @source: tests/e2e/src/arith/shifts.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/shifts.c'
source_filename = "tests/e2e/src/arith/shifts.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %u %u\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [16 x i8] c"%lld %llu %llu\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !26, !DIExpression(), !27)
  store i32 -12345, ptr %2, align 4, !dbg !27
    #dbg_declare(ptr %3, !28, !DIExpression(), !30)
  store i32 -559038737, ptr %3, align 4, !dbg !30
    #dbg_declare(ptr %4, !31, !DIExpression(), !33)
  store i64 -9876543210, ptr %4, align 8, !dbg !33
    #dbg_declare(ptr %5, !34, !DIExpression(), !36)
  store i64 -81985529216486896, ptr %5, align 8, !dbg !36
    #dbg_declare(ptr %6, !37, !DIExpression(), !39)
  store i32 0, ptr %6, align 4, !dbg !39
  br label %8, !dbg !40

8:                                                ; preds = %27, %0
  %9 = load i32, ptr %6, align 4, !dbg !41
  %10 = icmp slt i32 %9, 32, !dbg !43
  br i1 %10, label %11, label %30, !dbg !44

11:                                               ; preds = %8
  %12 = load i32, ptr %2, align 4, !dbg !45
  %13 = load i32, ptr %6, align 4, !dbg !46
  %14 = ashr i32 %12, %13, !dbg !47
  %15 = load i32, ptr %2, align 4, !dbg !48
  %16 = and i32 %15, 65535, !dbg !49
  %17 = load i32, ptr %6, align 4, !dbg !50
  %18 = srem i32 %17, 15, !dbg !51
  %19 = shl i32 %16, %18, !dbg !52
  %20 = load i32, ptr %3, align 4, !dbg !53
  %21 = load i32, ptr %6, align 4, !dbg !54
  %22 = lshr i32 %20, %21, !dbg !55
  %23 = load i32, ptr %3, align 4, !dbg !56
  %24 = load i32, ptr %6, align 4, !dbg !57
  %25 = shl i32 %23, %24, !dbg !58
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14, i32 noundef %19, i32 noundef %22, i32 noundef %25), !dbg !59
  br label %27, !dbg !59

27:                                               ; preds = %11
  %28 = load i32, ptr %6, align 4, !dbg !60
  %29 = add nsw i32 %28, 3, !dbg !60
  store i32 %29, ptr %6, align 4, !dbg !60
  br label %8, !dbg !61, !llvm.loop !62

30:                                               ; preds = %8
    #dbg_declare(ptr %7, !65, !DIExpression(), !67)
  store i32 0, ptr %7, align 4, !dbg !67
  br label %31, !dbg !68

31:                                               ; preds = %48, %30
  %32 = load i32, ptr %7, align 4, !dbg !69
  %33 = icmp slt i32 %32, 64, !dbg !71
  br i1 %33, label %34, label %51, !dbg !72

34:                                               ; preds = %31
  %35 = load i64, ptr %4, align 8, !dbg !73
  %36 = load i32, ptr %7, align 4, !dbg !74
  %37 = zext i32 %36 to i64, !dbg !75
  %38 = ashr i64 %35, %37, !dbg !75
  %39 = load i64, ptr %5, align 8, !dbg !76
  %40 = load i32, ptr %7, align 4, !dbg !77
  %41 = zext i32 %40 to i64, !dbg !78
  %42 = lshr i64 %39, %41, !dbg !78
  %43 = load i64, ptr %5, align 8, !dbg !79
  %44 = load i32, ptr %7, align 4, !dbg !80
  %45 = zext i32 %44 to i64, !dbg !81
  %46 = shl i64 %43, %45, !dbg !81
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %38, i64 noundef %42, i64 noundef %46), !dbg !82
  br label %48, !dbg !82

48:                                               ; preds = %34
  %49 = load i32, ptr %7, align 4, !dbg !83
  %50 = add nsw i32 %49, 7, !dbg !83
  store i32 %50, ptr %7, align 4, !dbg !83
  br label %31, !dbg !84, !llvm.loop !85

51:                                               ; preds = %31
  ret i32 0, !dbg !87
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/shifts.c", directory: ".", checksumkind: CSK_MD5, checksum: "dc51c2ed1eb6785cc238e962ff9395df")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 16)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !22, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{}
!26 = !DILocalVariable(name: "s", scope: !21, file: !2, line: 3, type: !24)
!27 = !DILocation(line: 3, column: 7, scope: !21)
!28 = !DILocalVariable(name: "u", scope: !21, file: !2, line: 4, type: !29)
!29 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!30 = !DILocation(line: 4, column: 12, scope: !21)
!31 = !DILocalVariable(name: "l", scope: !21, file: !2, line: 5, type: !32)
!32 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!33 = !DILocation(line: 5, column: 13, scope: !21)
!34 = !DILocalVariable(name: "ul", scope: !21, file: !2, line: 6, type: !35)
!35 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!36 = !DILocation(line: 6, column: 22, scope: !21)
!37 = !DILocalVariable(name: "k", scope: !38, file: !2, line: 7, type: !24)
!38 = distinct !DILexicalBlock(scope: !21, file: !2, line: 7, column: 3)
!39 = !DILocation(line: 7, column: 12, scope: !38)
!40 = !DILocation(line: 7, column: 8, scope: !38)
!41 = !DILocation(line: 7, column: 19, scope: !42)
!42 = distinct !DILexicalBlock(scope: !38, file: !2, line: 7, column: 3)
!43 = !DILocation(line: 7, column: 21, scope: !42)
!44 = !DILocation(line: 7, column: 3, scope: !38)
!45 = !DILocation(line: 8, column: 29, scope: !42)
!46 = !DILocation(line: 8, column: 34, scope: !42)
!47 = !DILocation(line: 8, column: 31, scope: !42)
!48 = !DILocation(line: 8, column: 38, scope: !42)
!49 = !DILocation(line: 8, column: 40, scope: !42)
!50 = !DILocation(line: 8, column: 54, scope: !42)
!51 = !DILocation(line: 8, column: 56, scope: !42)
!52 = !DILocation(line: 8, column: 50, scope: !42)
!53 = !DILocation(line: 8, column: 63, scope: !42)
!54 = !DILocation(line: 8, column: 68, scope: !42)
!55 = !DILocation(line: 8, column: 65, scope: !42)
!56 = !DILocation(line: 8, column: 71, scope: !42)
!57 = !DILocation(line: 8, column: 76, scope: !42)
!58 = !DILocation(line: 8, column: 73, scope: !42)
!59 = !DILocation(line: 8, column: 5, scope: !42)
!60 = !DILocation(line: 7, column: 29, scope: !42)
!61 = !DILocation(line: 7, column: 3, scope: !42)
!62 = distinct !{!62, !44, !63, !64}
!63 = !DILocation(line: 8, column: 77, scope: !38)
!64 = !{!"llvm.loop.mustprogress"}
!65 = !DILocalVariable(name: "k", scope: !66, file: !2, line: 9, type: !24)
!66 = distinct !DILexicalBlock(scope: !21, file: !2, line: 9, column: 3)
!67 = !DILocation(line: 9, column: 12, scope: !66)
!68 = !DILocation(line: 9, column: 8, scope: !66)
!69 = !DILocation(line: 9, column: 19, scope: !70)
!70 = distinct !DILexicalBlock(scope: !66, file: !2, line: 9, column: 3)
!71 = !DILocation(line: 9, column: 21, scope: !70)
!72 = !DILocation(line: 9, column: 3, scope: !66)
!73 = !DILocation(line: 10, column: 32, scope: !70)
!74 = !DILocation(line: 10, column: 37, scope: !70)
!75 = !DILocation(line: 10, column: 34, scope: !70)
!76 = !DILocation(line: 10, column: 40, scope: !70)
!77 = !DILocation(line: 10, column: 46, scope: !70)
!78 = !DILocation(line: 10, column: 43, scope: !70)
!79 = !DILocation(line: 10, column: 49, scope: !70)
!80 = !DILocation(line: 10, column: 55, scope: !70)
!81 = !DILocation(line: 10, column: 52, scope: !70)
!82 = !DILocation(line: 10, column: 5, scope: !70)
!83 = !DILocation(line: 9, column: 29, scope: !70)
!84 = !DILocation(line: 9, column: 3, scope: !70)
!85 = distinct !{!85, !72, !86, !64}
!86 = !DILocation(line: 10, column: 56, scope: !66)
!87 = !DILocation(line: 11, column: 3, scope: !21)
