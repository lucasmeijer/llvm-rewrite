; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/revertBits.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/revertBits.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/revertBits.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"0x12345678\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [19 x i8] c"0x0123456789012345\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [14 x i8] c"0x%x -> 0x%x\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [18 x i8] c"0x%llx -> 0x%llx\0A\00", align 1, !dbg !17

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @ReverseBits32(i32 noundef %0) #0 !dbg !31 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !36, !DIExpression(), !37)
  %3 = load i32, ptr %2, align 4, !dbg !38
  %4 = lshr i32 %3, 1, !dbg !39
  %5 = and i32 %4, 1431655765, !dbg !40
  %6 = load i32, ptr %2, align 4, !dbg !41
  %7 = and i32 %6, 1431655765, !dbg !42
  %8 = shl i32 %7, 1, !dbg !43
  %9 = or i32 %5, %8, !dbg !44
  store i32 %9, ptr %2, align 4, !dbg !45
  %10 = load i32, ptr %2, align 4, !dbg !46
  %11 = lshr i32 %10, 2, !dbg !47
  %12 = and i32 %11, 858993459, !dbg !48
  %13 = load i32, ptr %2, align 4, !dbg !49
  %14 = and i32 %13, 858993459, !dbg !50
  %15 = shl i32 %14, 2, !dbg !51
  %16 = or i32 %12, %15, !dbg !52
  store i32 %16, ptr %2, align 4, !dbg !53
  %17 = load i32, ptr %2, align 4, !dbg !54
  %18 = lshr i32 %17, 4, !dbg !55
  %19 = and i32 %18, 252645135, !dbg !56
  %20 = load i32, ptr %2, align 4, !dbg !57
  %21 = and i32 %20, 252645135, !dbg !58
  %22 = shl i32 %21, 4, !dbg !59
  %23 = or i32 %19, %22, !dbg !60
  store i32 %23, ptr %2, align 4, !dbg !61
  %24 = load i32, ptr %2, align 4, !dbg !62
  %25 = and i32 %24, -16777216, !dbg !63
  %26 = lshr i32 %25, 24, !dbg !64
  %27 = load i32, ptr %2, align 4, !dbg !65
  %28 = and i32 %27, 16711680, !dbg !66
  %29 = lshr i32 %28, 8, !dbg !67
  %30 = or i32 %26, %29, !dbg !68
  %31 = load i32, ptr %2, align 4, !dbg !69
  %32 = and i32 %31, 65280, !dbg !70
  %33 = shl i32 %32, 8, !dbg !71
  %34 = or i32 %30, %33, !dbg !72
  %35 = load i32, ptr %2, align 4, !dbg !73
  %36 = and i32 %35, 255, !dbg !74
  %37 = shl i32 %36, 24, !dbg !75
  %38 = or i32 %34, %37, !dbg !76
  ret i32 %38, !dbg !77
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @ReverseBits64(i64 noundef %0) #0 !dbg !78 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !82, !DIExpression(), !83)
  %3 = load i64, ptr %2, align 8, !dbg !84
  %4 = lshr i64 %3, 1, !dbg !85
  %5 = and i64 %4, 6148914691236517205, !dbg !86
  %6 = load i64, ptr %2, align 8, !dbg !87
  %7 = and i64 %6, 6148914691236517205, !dbg !88
  %8 = shl i64 %7, 1, !dbg !89
  %9 = or i64 %5, %8, !dbg !90
  store i64 %9, ptr %2, align 8, !dbg !91
  %10 = load i64, ptr %2, align 8, !dbg !92
  %11 = lshr i64 %10, 2, !dbg !93
  %12 = and i64 %11, 3689348814741910323, !dbg !94
  %13 = load i64, ptr %2, align 8, !dbg !95
  %14 = and i64 %13, 3689348814741910323, !dbg !96
  %15 = shl i64 %14, 2, !dbg !97
  %16 = or i64 %12, %15, !dbg !98
  store i64 %16, ptr %2, align 8, !dbg !99
  %17 = load i64, ptr %2, align 8, !dbg !100
  %18 = lshr i64 %17, 4, !dbg !101
  %19 = and i64 %18, 1085102592571150095, !dbg !102
  %20 = load i64, ptr %2, align 8, !dbg !103
  %21 = and i64 %20, 1085102592571150095, !dbg !104
  %22 = shl i64 %21, 4, !dbg !105
  %23 = or i64 %19, %22, !dbg !106
  store i64 %23, ptr %2, align 8, !dbg !107
  %24 = load i64, ptr %2, align 8, !dbg !108
  %25 = and i64 %24, -72057594037927936, !dbg !109
  %26 = lshr i64 %25, 56, !dbg !110
  %27 = load i64, ptr %2, align 8, !dbg !111
  %28 = and i64 %27, 71776119061217280, !dbg !112
  %29 = lshr i64 %28, 40, !dbg !113
  %30 = or i64 %26, %29, !dbg !114
  %31 = load i64, ptr %2, align 8, !dbg !115
  %32 = and i64 %31, 280375465082880, !dbg !116
  %33 = lshr i64 %32, 24, !dbg !117
  %34 = or i64 %30, %33, !dbg !118
  %35 = load i64, ptr %2, align 8, !dbg !119
  %36 = and i64 %35, 1095216660480, !dbg !120
  %37 = lshr i64 %36, 8, !dbg !121
  %38 = or i64 %34, %37, !dbg !122
  %39 = load i64, ptr %2, align 8, !dbg !123
  %40 = and i64 %39, 255, !dbg !124
  %41 = shl i64 %40, 56, !dbg !125
  %42 = or i64 %38, %41, !dbg !126
  %43 = load i64, ptr %2, align 8, !dbg !127
  %44 = and i64 %43, 65280, !dbg !128
  %45 = shl i64 %44, 40, !dbg !129
  %46 = or i64 %42, %45, !dbg !130
  %47 = load i64, ptr %2, align 8, !dbg !131
  %48 = and i64 %47, 16711680, !dbg !132
  %49 = shl i64 %48, 24, !dbg !133
  %50 = or i64 %46, %49, !dbg !134
  %51 = load i64, ptr %2, align 8, !dbg !135
  %52 = and i64 %51, 4278190080, !dbg !136
  %53 = shl i64 %52, 8, !dbg !137
  %54 = or i64 %50, %53, !dbg !138
  ret i64 %54, !dbg !139
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !140 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !144, !DIExpression(), !145)
  store i64 0, ptr %2, align 8, !dbg !145
    #dbg_declare(ptr %3, !146, !DIExpression(), !147)
  store i64 0, ptr %3, align 8, !dbg !147
    #dbg_declare(ptr %4, !148, !DIExpression(), !149)
  %8 = call i64 @strtoll(ptr noundef @.str, ptr noundef null, i32 noundef 16) #4, !dbg !150
  %9 = trunc i64 %8 to i32, !dbg !150
  store i32 %9, ptr %4, align 4, !dbg !149
    #dbg_declare(ptr %5, !151, !DIExpression(), !152)
  %10 = call i64 @strtoll(ptr noundef @.str.1, ptr noundef null, i32 noundef 16) #4, !dbg !153
  store i64 %10, ptr %5, align 8, !dbg !152
    #dbg_declare(ptr %6, !154, !DIExpression(), !156)
  store i32 0, ptr %6, align 4, !dbg !156
  br label %11, !dbg !157

11:                                               ; preds = %25, %0
  %12 = load i32, ptr %6, align 4, !dbg !158
  %13 = icmp slt i32 %12, 16777216, !dbg !160
  br i1 %13, label %14, label %28, !dbg !161

14:                                               ; preds = %11
  %15 = load i32, ptr %6, align 4, !dbg !162
  %16 = call i32 @ReverseBits32(i32 noundef %15), !dbg !164
  %17 = zext i32 %16 to i64, !dbg !164
  %18 = load i64, ptr %2, align 8, !dbg !165
  %19 = add i64 %18, %17, !dbg !165
  store i64 %19, ptr %2, align 8, !dbg !165
  %20 = load i32, ptr %6, align 4, !dbg !166
  %21 = sext i32 %20 to i64, !dbg !166
  %22 = call i64 @ReverseBits64(i64 noundef %21), !dbg !167
  %23 = load i64, ptr %3, align 8, !dbg !168
  %24 = add i64 %23, %22, !dbg !168
  store i64 %24, ptr %3, align 8, !dbg !168
  br label %25, !dbg !169

25:                                               ; preds = %14
  %26 = load i32, ptr %6, align 4, !dbg !170
  %27 = add nsw i32 %26, 1, !dbg !170
  store i32 %27, ptr %6, align 4, !dbg !170
  br label %11, !dbg !171, !llvm.loop !172

28:                                               ; preds = %11
    #dbg_declare(ptr %7, !175, !DIExpression(), !177)
  store i32 0, ptr %7, align 4, !dbg !177
  br label %29, !dbg !178

29:                                               ; preds = %43, %28
  %30 = load i32, ptr %7, align 4, !dbg !179
  %31 = icmp slt i32 %30, 16777216, !dbg !181
  br i1 %31, label %32, label %46, !dbg !182

32:                                               ; preds = %29
  %33 = load i32, ptr %7, align 4, !dbg !183
  %34 = call i32 @llvm.bitreverse.i32(i32 %33), !dbg !185
  %35 = zext i32 %34 to i64, !dbg !185
  %36 = load i64, ptr %2, align 8, !dbg !186
  %37 = sub i64 %36, %35, !dbg !186
  store i64 %37, ptr %2, align 8, !dbg !186
  %38 = load i32, ptr %7, align 4, !dbg !187
  %39 = sext i32 %38 to i64, !dbg !187
  %40 = call i64 @llvm.bitreverse.i64(i64 %39), !dbg !188
  %41 = load i64, ptr %3, align 8, !dbg !189
  %42 = sub i64 %41, %40, !dbg !189
  store i64 %42, ptr %3, align 8, !dbg !189
  br label %43, !dbg !190

43:                                               ; preds = %32
  %44 = load i32, ptr %7, align 4, !dbg !191
  %45 = add nsw i32 %44, 1, !dbg !191
  store i32 %45, ptr %7, align 4, !dbg !191
  br label %29, !dbg !192, !llvm.loop !193

46:                                               ; preds = %29
  %47 = load i32, ptr %4, align 4, !dbg !195
  %48 = load i32, ptr %4, align 4, !dbg !196
  %49 = call i32 @llvm.bitreverse.i32(i32 %48), !dbg !197
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %47, i32 noundef %49), !dbg !198
  %51 = load i64, ptr %5, align 8, !dbg !199
  %52 = load i64, ptr %5, align 8, !dbg !200
  %53 = call i64 @llvm.bitreverse.i64(i64 %52), !dbg !201
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %51, i64 noundef %53), !dbg !202
  %55 = load i64, ptr %2, align 8, !dbg !203
  %56 = icmp eq i64 %55, 0, !dbg !204
  br i1 %56, label %57, label %60, !dbg !205

57:                                               ; preds = %46
  %58 = load i64, ptr %3, align 8, !dbg !206
  %59 = icmp eq i64 %58, 0, !dbg !207
  br label %60

60:                                               ; preds = %57, %46
  %61 = phi i1 [ false, %46 ], [ %59, %57 ], !dbg !208
  %62 = zext i1 %61 to i64, !dbg !203
  %63 = select i1 %61, i32 0, i32 1, !dbg !203
  ret i32 %63, !dbg !209
}

; Function Attrs: nounwind
declare i64 @strtoll(ptr noundef, ptr noundef, i32 noundef) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

declare i32 @printf(ptr noundef, ...) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!24, !25, !26, !27, !28, !29}
!llvm.ident = !{!30}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/revertBits.c", directory: ".", checksumkind: CSK_MD5, checksum: "1c81ac6a9f25819bb478d0ab19ffb764")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 40, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 19)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 63, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 14)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 64, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 18)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !23, splitDebugInlining: false, nameTableKind: None)
!23 = !{!0, !7, !12, !17}
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{i32 7, !"frame-pointer", i32 2}
!30 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!31 = distinct !DISubprogram(name: "ReverseBits32", scope: !2, file: !2, line: 15, type: !32, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !22, retainedNodes: !35)
!32 = !DISubroutineType(types: !33)
!33 = !{!34, !34}
!34 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!35 = !{}
!36 = !DILocalVariable(name: "n", arg: 1, scope: !31, file: !2, line: 15, type: !34)
!37 = !DILocation(line: 15, column: 59, scope: !31)
!38 = !DILocation(line: 16, column: 9, scope: !31)
!39 = !DILocation(line: 16, column: 11, scope: !31)
!40 = !DILocation(line: 16, column: 17, scope: !31)
!41 = !DILocation(line: 16, column: 36, scope: !31)
!42 = !DILocation(line: 16, column: 38, scope: !31)
!43 = !DILocation(line: 16, column: 53, scope: !31)
!44 = !DILocation(line: 16, column: 32, scope: !31)
!45 = !DILocation(line: 16, column: 5, scope: !31)
!46 = !DILocation(line: 17, column: 9, scope: !31)
!47 = !DILocation(line: 17, column: 11, scope: !31)
!48 = !DILocation(line: 17, column: 17, scope: !31)
!49 = !DILocation(line: 17, column: 36, scope: !31)
!50 = !DILocation(line: 17, column: 38, scope: !31)
!51 = !DILocation(line: 17, column: 53, scope: !31)
!52 = !DILocation(line: 17, column: 32, scope: !31)
!53 = !DILocation(line: 17, column: 5, scope: !31)
!54 = !DILocation(line: 18, column: 9, scope: !31)
!55 = !DILocation(line: 18, column: 11, scope: !31)
!56 = !DILocation(line: 18, column: 17, scope: !31)
!57 = !DILocation(line: 18, column: 36, scope: !31)
!58 = !DILocation(line: 18, column: 38, scope: !31)
!59 = !DILocation(line: 18, column: 53, scope: !31)
!60 = !DILocation(line: 18, column: 32, scope: !31)
!61 = !DILocation(line: 18, column: 5, scope: !31)
!62 = !DILocation(line: 19, column: 12, scope: !31)
!63 = !DILocation(line: 19, column: 14, scope: !31)
!64 = !DILocation(line: 19, column: 29, scope: !31)
!65 = !DILocation(line: 19, column: 40, scope: !31)
!66 = !DILocation(line: 19, column: 42, scope: !31)
!67 = !DILocation(line: 19, column: 57, scope: !31)
!68 = !DILocation(line: 19, column: 36, scope: !31)
!69 = !DILocation(line: 20, column: 12, scope: !31)
!70 = !DILocation(line: 20, column: 14, scope: !31)
!71 = !DILocation(line: 20, column: 29, scope: !31)
!72 = !DILocation(line: 19, column: 63, scope: !31)
!73 = !DILocation(line: 20, column: 39, scope: !31)
!74 = !DILocation(line: 20, column: 41, scope: !31)
!75 = !DILocation(line: 20, column: 56, scope: !31)
!76 = !DILocation(line: 20, column: 35, scope: !31)
!77 = !DILocation(line: 19, column: 3, scope: !31)
!78 = distinct !DISubprogram(name: "ReverseBits64", scope: !2, file: !2, line: 23, type: !79, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !22, retainedNodes: !35)
!79 = !DISubroutineType(types: !80)
!80 = !{!81, !81}
!81 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!82 = !DILocalVariable(name: "n", arg: 1, scope: !78, file: !2, line: 23, type: !81)
!83 = !DILocation(line: 23, column: 79, scope: !78)
!84 = !DILocation(line: 24, column: 9, scope: !78)
!85 = !DILocation(line: 24, column: 11, scope: !78)
!86 = !DILocation(line: 24, column: 17, scope: !78)
!87 = !DILocation(line: 24, column: 46, scope: !78)
!88 = !DILocation(line: 24, column: 48, scope: !78)
!89 = !DILocation(line: 24, column: 73, scope: !78)
!90 = !DILocation(line: 24, column: 42, scope: !78)
!91 = !DILocation(line: 24, column: 5, scope: !78)
!92 = !DILocation(line: 25, column: 9, scope: !78)
!93 = !DILocation(line: 25, column: 11, scope: !78)
!94 = !DILocation(line: 25, column: 17, scope: !78)
!95 = !DILocation(line: 25, column: 46, scope: !78)
!96 = !DILocation(line: 25, column: 48, scope: !78)
!97 = !DILocation(line: 25, column: 73, scope: !78)
!98 = !DILocation(line: 25, column: 42, scope: !78)
!99 = !DILocation(line: 25, column: 5, scope: !78)
!100 = !DILocation(line: 26, column: 9, scope: !78)
!101 = !DILocation(line: 26, column: 11, scope: !78)
!102 = !DILocation(line: 26, column: 17, scope: !78)
!103 = !DILocation(line: 26, column: 46, scope: !78)
!104 = !DILocation(line: 26, column: 48, scope: !78)
!105 = !DILocation(line: 26, column: 73, scope: !78)
!106 = !DILocation(line: 26, column: 42, scope: !78)
!107 = !DILocation(line: 26, column: 5, scope: !78)
!108 = !DILocation(line: 27, column: 12, scope: !78)
!109 = !DILocation(line: 27, column: 14, scope: !78)
!110 = !DILocation(line: 27, column: 39, scope: !78)
!111 = !DILocation(line: 28, column: 12, scope: !78)
!112 = !DILocation(line: 28, column: 14, scope: !78)
!113 = !DILocation(line: 28, column: 39, scope: !78)
!114 = !DILocation(line: 27, column: 46, scope: !78)
!115 = !DILocation(line: 29, column: 12, scope: !78)
!116 = !DILocation(line: 29, column: 14, scope: !78)
!117 = !DILocation(line: 29, column: 39, scope: !78)
!118 = !DILocation(line: 28, column: 46, scope: !78)
!119 = !DILocation(line: 30, column: 12, scope: !78)
!120 = !DILocation(line: 30, column: 14, scope: !78)
!121 = !DILocation(line: 30, column: 39, scope: !78)
!122 = !DILocation(line: 29, column: 46, scope: !78)
!123 = !DILocation(line: 31, column: 12, scope: !78)
!124 = !DILocation(line: 31, column: 14, scope: !78)
!125 = !DILocation(line: 31, column: 39, scope: !78)
!126 = !DILocation(line: 30, column: 46, scope: !78)
!127 = !DILocation(line: 32, column: 12, scope: !78)
!128 = !DILocation(line: 32, column: 14, scope: !78)
!129 = !DILocation(line: 32, column: 39, scope: !78)
!130 = !DILocation(line: 31, column: 46, scope: !78)
!131 = !DILocation(line: 33, column: 12, scope: !78)
!132 = !DILocation(line: 33, column: 14, scope: !78)
!133 = !DILocation(line: 33, column: 39, scope: !78)
!134 = !DILocation(line: 32, column: 46, scope: !78)
!135 = !DILocation(line: 34, column: 12, scope: !78)
!136 = !DILocation(line: 34, column: 14, scope: !78)
!137 = !DILocation(line: 34, column: 39, scope: !78)
!138 = !DILocation(line: 33, column: 46, scope: !78)
!139 = !DILocation(line: 27, column: 3, scope: !78)
!140 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 37, type: !141, scopeLine: 37, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !22, retainedNodes: !35)
!141 = !DISubroutineType(types: !142)
!142 = !{!143}
!143 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!144 = !DILocalVariable(name: "sum32", scope: !140, file: !2, line: 38, type: !81)
!145 = !DILocation(line: 38, column: 22, scope: !140)
!146 = !DILocalVariable(name: "sum64", scope: !140, file: !2, line: 38, type: !81)
!147 = !DILocation(line: 38, column: 33, scope: !140)
!148 = !DILocalVariable(name: "rev32", scope: !140, file: !2, line: 39, type: !34)
!149 = !DILocation(line: 39, column: 16, scope: !140)
!150 = !DILocation(line: 39, column: 24, scope: !140)
!151 = !DILocalVariable(name: "rev64", scope: !140, file: !2, line: 40, type: !81)
!152 = !DILocation(line: 40, column: 22, scope: !140)
!153 = !DILocation(line: 40, column: 30, scope: !140)
!154 = !DILocalVariable(name: "i", scope: !155, file: !2, line: 55, type: !143)
!155 = distinct !DILexicalBlock(scope: !140, file: !2, line: 55, column: 3)
!156 = !DILocation(line: 55, column: 12, scope: !155)
!157 = !DILocation(line: 55, column: 8, scope: !155)
!158 = !DILocation(line: 55, column: 19, scope: !159)
!159 = distinct !DILexicalBlock(scope: !155, file: !2, line: 55, column: 3)
!160 = !DILocation(line: 55, column: 21, scope: !159)
!161 = !DILocation(line: 55, column: 3, scope: !155)
!162 = !DILocation(line: 56, column: 28, scope: !163)
!163 = distinct !DILexicalBlock(scope: !159, file: !2, line: 55, column: 33)
!164 = !DILocation(line: 56, column: 14, scope: !163)
!165 = !DILocation(line: 56, column: 11, scope: !163)
!166 = !DILocation(line: 57, column: 28, scope: !163)
!167 = !DILocation(line: 57, column: 14, scope: !163)
!168 = !DILocation(line: 57, column: 11, scope: !163)
!169 = !DILocation(line: 58, column: 3, scope: !163)
!170 = !DILocation(line: 55, column: 28, scope: !159)
!171 = !DILocation(line: 55, column: 3, scope: !159)
!172 = distinct !{!172, !161, !173, !174}
!173 = !DILocation(line: 58, column: 3, scope: !155)
!174 = !{!"llvm.loop.mustprogress"}
!175 = !DILocalVariable(name: "i", scope: !176, file: !2, line: 59, type: !143)
!176 = distinct !DILexicalBlock(scope: !140, file: !2, line: 59, column: 3)
!177 = !DILocation(line: 59, column: 12, scope: !176)
!178 = !DILocation(line: 59, column: 8, scope: !176)
!179 = !DILocation(line: 59, column: 19, scope: !180)
!180 = distinct !DILexicalBlock(scope: !176, file: !2, line: 59, column: 3)
!181 = !DILocation(line: 59, column: 21, scope: !180)
!182 = !DILocation(line: 59, column: 3, scope: !176)
!183 = !DILocation(line: 60, column: 37, scope: !184)
!184 = distinct !DILexicalBlock(scope: !180, file: !2, line: 59, column: 33)
!185 = !DILocation(line: 60, column: 14, scope: !184)
!186 = !DILocation(line: 60, column: 11, scope: !184)
!187 = !DILocation(line: 61, column: 37, scope: !184)
!188 = !DILocation(line: 61, column: 14, scope: !184)
!189 = !DILocation(line: 61, column: 11, scope: !184)
!190 = !DILocation(line: 62, column: 3, scope: !184)
!191 = !DILocation(line: 59, column: 28, scope: !180)
!192 = !DILocation(line: 59, column: 3, scope: !180)
!193 = distinct !{!193, !182, !194, !174}
!194 = !DILocation(line: 62, column: 3, scope: !176)
!195 = !DILocation(line: 63, column: 28, scope: !140)
!196 = !DILocation(line: 63, column: 58, scope: !140)
!197 = !DILocation(line: 63, column: 35, scope: !140)
!198 = !DILocation(line: 63, column: 3, scope: !140)
!199 = !DILocation(line: 64, column: 32, scope: !140)
!200 = !DILocation(line: 64, column: 62, scope: !140)
!201 = !DILocation(line: 64, column: 39, scope: !140)
!202 = !DILocation(line: 64, column: 3, scope: !140)
!203 = !DILocation(line: 65, column: 10, scope: !140)
!204 = !DILocation(line: 65, column: 16, scope: !140)
!205 = !DILocation(line: 65, column: 21, scope: !140)
!206 = !DILocation(line: 65, column: 24, scope: !140)
!207 = !DILocation(line: 65, column: 30, scope: !140)
!208 = !DILocation(line: 0, scope: !140)
!209 = !DILocation(line: 65, column: 3, scope: !140)
