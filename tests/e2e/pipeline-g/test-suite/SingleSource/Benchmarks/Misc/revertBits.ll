; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/revertBits.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/revertBits.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/revertBits.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"0x12345678\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [19 x i8] c"0x0123456789012345\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [14 x i8] c"0x%x -> 0x%x\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [18 x i8] c"0x%llx -> 0x%llx\0A\00", align 1, !dbg !17

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @ReverseBits32(i32 noundef %0) #0 !dbg !35 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !41
    #dbg_declare(ptr %2, !40, !DIExpression(), !42)
  %3 = load i32, ptr %2, align 4, !dbg !43, !tbaa !41
  %4 = lshr i32 %3, 1, !dbg !44
  %5 = and i32 %4, 1431655765, !dbg !45
  %6 = load i32, ptr %2, align 4, !dbg !46, !tbaa !41
  %7 = and i32 %6, 1431655765, !dbg !47
  %8 = shl i32 %7, 1, !dbg !48
  %9 = or i32 %5, %8, !dbg !49
  store i32 %9, ptr %2, align 4, !dbg !50, !tbaa !41
  %10 = load i32, ptr %2, align 4, !dbg !51, !tbaa !41
  %11 = lshr i32 %10, 2, !dbg !52
  %12 = and i32 %11, 858993459, !dbg !53
  %13 = load i32, ptr %2, align 4, !dbg !54, !tbaa !41
  %14 = and i32 %13, 858993459, !dbg !55
  %15 = shl i32 %14, 2, !dbg !56
  %16 = or i32 %12, %15, !dbg !57
  store i32 %16, ptr %2, align 4, !dbg !58, !tbaa !41
  %17 = load i32, ptr %2, align 4, !dbg !59, !tbaa !41
  %18 = lshr i32 %17, 4, !dbg !60
  %19 = and i32 %18, 252645135, !dbg !61
  %20 = load i32, ptr %2, align 4, !dbg !62, !tbaa !41
  %21 = and i32 %20, 252645135, !dbg !63
  %22 = shl i32 %21, 4, !dbg !64
  %23 = or i32 %19, %22, !dbg !65
  store i32 %23, ptr %2, align 4, !dbg !66, !tbaa !41
  %24 = load i32, ptr %2, align 4, !dbg !67, !tbaa !41
  %25 = and i32 %24, -16777216, !dbg !68
  %26 = lshr i32 %25, 24, !dbg !69
  %27 = load i32, ptr %2, align 4, !dbg !70, !tbaa !41
  %28 = and i32 %27, 16711680, !dbg !71
  %29 = lshr i32 %28, 8, !dbg !72
  %30 = or i32 %26, %29, !dbg !73
  %31 = load i32, ptr %2, align 4, !dbg !74, !tbaa !41
  %32 = and i32 %31, 65280, !dbg !75
  %33 = shl i32 %32, 8, !dbg !76
  %34 = or i32 %30, %33, !dbg !77
  %35 = load i32, ptr %2, align 4, !dbg !78, !tbaa !41
  %36 = and i32 %35, 255, !dbg !79
  %37 = shl i32 %36, 24, !dbg !80
  %38 = or i32 %34, %37, !dbg !81
  ret i32 %38, !dbg !82
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @ReverseBits64(i64 noundef %0) #0 !dbg !83 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !89
    #dbg_declare(ptr %2, !88, !DIExpression(), !91)
  %3 = load i64, ptr %2, align 8, !dbg !92, !tbaa !89
  %4 = lshr i64 %3, 1, !dbg !93
  %5 = and i64 %4, 6148914691236517205, !dbg !94
  %6 = load i64, ptr %2, align 8, !dbg !95, !tbaa !89
  %7 = and i64 %6, 6148914691236517205, !dbg !96
  %8 = shl i64 %7, 1, !dbg !97
  %9 = or i64 %5, %8, !dbg !98
  store i64 %9, ptr %2, align 8, !dbg !99, !tbaa !89
  %10 = load i64, ptr %2, align 8, !dbg !100, !tbaa !89
  %11 = lshr i64 %10, 2, !dbg !101
  %12 = and i64 %11, 3689348814741910323, !dbg !102
  %13 = load i64, ptr %2, align 8, !dbg !103, !tbaa !89
  %14 = and i64 %13, 3689348814741910323, !dbg !104
  %15 = shl i64 %14, 2, !dbg !105
  %16 = or i64 %12, %15, !dbg !106
  store i64 %16, ptr %2, align 8, !dbg !107, !tbaa !89
  %17 = load i64, ptr %2, align 8, !dbg !108, !tbaa !89
  %18 = lshr i64 %17, 4, !dbg !109
  %19 = and i64 %18, 1085102592571150095, !dbg !110
  %20 = load i64, ptr %2, align 8, !dbg !111, !tbaa !89
  %21 = and i64 %20, 1085102592571150095, !dbg !112
  %22 = shl i64 %21, 4, !dbg !113
  %23 = or i64 %19, %22, !dbg !114
  store i64 %23, ptr %2, align 8, !dbg !115, !tbaa !89
  %24 = load i64, ptr %2, align 8, !dbg !116, !tbaa !89
  %25 = and i64 %24, -72057594037927936, !dbg !117
  %26 = lshr i64 %25, 56, !dbg !118
  %27 = load i64, ptr %2, align 8, !dbg !119, !tbaa !89
  %28 = and i64 %27, 71776119061217280, !dbg !120
  %29 = lshr i64 %28, 40, !dbg !121
  %30 = or i64 %26, %29, !dbg !122
  %31 = load i64, ptr %2, align 8, !dbg !123, !tbaa !89
  %32 = and i64 %31, 280375465082880, !dbg !124
  %33 = lshr i64 %32, 24, !dbg !125
  %34 = or i64 %30, %33, !dbg !126
  %35 = load i64, ptr %2, align 8, !dbg !127, !tbaa !89
  %36 = and i64 %35, 1095216660480, !dbg !128
  %37 = lshr i64 %36, 8, !dbg !129
  %38 = or i64 %34, %37, !dbg !130
  %39 = load i64, ptr %2, align 8, !dbg !131, !tbaa !89
  %40 = and i64 %39, 255, !dbg !132
  %41 = shl i64 %40, 56, !dbg !133
  %42 = or i64 %38, %41, !dbg !134
  %43 = load i64, ptr %2, align 8, !dbg !135, !tbaa !89
  %44 = and i64 %43, 65280, !dbg !136
  %45 = shl i64 %44, 40, !dbg !137
  %46 = or i64 %42, %45, !dbg !138
  %47 = load i64, ptr %2, align 8, !dbg !139, !tbaa !89
  %48 = and i64 %47, 16711680, !dbg !140
  %49 = shl i64 %48, 24, !dbg !141
  %50 = or i64 %46, %49, !dbg !142
  %51 = load i64, ptr %2, align 8, !dbg !143, !tbaa !89
  %52 = and i64 %51, 4278190080, !dbg !144
  %53 = shl i64 %52, 8, !dbg !145
  %54 = or i64 %50, %53, !dbg !146
  ret i64 %54, !dbg !147
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #1 !dbg !148 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !161
    #dbg_declare(ptr %2, !153, !DIExpression(), !162)
  store i64 0, ptr %2, align 8, !dbg !163, !tbaa !89
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !161
    #dbg_declare(ptr %3, !154, !DIExpression(), !164)
  store i64 0, ptr %3, align 8, !dbg !165, !tbaa !89
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !166
    #dbg_declare(ptr %4, !155, !DIExpression(), !167)
  %8 = call i64 @strtoll(ptr noundef @.str, ptr noundef null, i32 noundef 16) #6, !dbg !168
  %9 = trunc i64 %8 to i32, !dbg !169
  store i32 %9, ptr %4, align 4, !dbg !170, !tbaa !41
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !171
    #dbg_declare(ptr %5, !156, !DIExpression(), !172)
  %10 = call i64 @strtoll(ptr noundef @.str.1, ptr noundef null, i32 noundef 16) #6, !dbg !173
  store i64 %10, ptr %5, align 8, !dbg !174, !tbaa !89
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !175
    #dbg_declare(ptr %6, !157, !DIExpression(), !176)
  store i32 0, ptr %6, align 4, !dbg !177, !tbaa !41
  br label %11, !dbg !175

11:                                               ; preds = %26, %0
  %12 = load i32, ptr %6, align 4, !dbg !178, !tbaa !41
  %13 = icmp slt i32 %12, 16777216, !dbg !180
  br i1 %13, label %15, label %14, !dbg !181

14:                                               ; preds = %11
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !182
  br label %29

15:                                               ; preds = %11
  %16 = load i32, ptr %6, align 4, !dbg !183, !tbaa !41
  %17 = call i32 @ReverseBits32(i32 noundef %16), !dbg !185
  %18 = zext i32 %17 to i64, !dbg !185
  %19 = load i64, ptr %2, align 8, !dbg !186, !tbaa !89
  %20 = add i64 %19, %18, !dbg !187
  store i64 %20, ptr %2, align 8, !dbg !188, !tbaa !89
  %21 = load i32, ptr %6, align 4, !dbg !189, !tbaa !41
  %22 = sext i32 %21 to i64, !dbg !189
  %23 = call i64 @ReverseBits64(i64 noundef %22), !dbg !190
  %24 = load i64, ptr %3, align 8, !dbg !191, !tbaa !89
  %25 = add i64 %24, %23, !dbg !192
  store i64 %25, ptr %3, align 8, !dbg !193, !tbaa !89
  br label %26, !dbg !194

26:                                               ; preds = %15
  %27 = load i32, ptr %6, align 4, !dbg !195, !tbaa !41
  %28 = add nsw i32 %27, 1, !dbg !196
  store i32 %28, ptr %6, align 4, !dbg !197, !tbaa !41
  br label %11, !dbg !182, !llvm.loop !198

29:                                               ; preds = %14
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !202
    #dbg_declare(ptr %7, !159, !DIExpression(), !203)
  store i32 0, ptr %7, align 4, !dbg !204, !tbaa !41
  br label %30, !dbg !202

30:                                               ; preds = %45, %29
  %31 = load i32, ptr %7, align 4, !dbg !205, !tbaa !41
  %32 = icmp slt i32 %31, 16777216, !dbg !207
  br i1 %32, label %34, label %33, !dbg !208

33:                                               ; preds = %30
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !209
  br label %48

34:                                               ; preds = %30
  %35 = load i32, ptr %7, align 4, !dbg !210, !tbaa !41
  %36 = call i32 @llvm.bitreverse.i32(i32 %35), !dbg !212
  %37 = zext i32 %36 to i64, !dbg !212
  %38 = load i64, ptr %2, align 8, !dbg !213, !tbaa !89
  %39 = sub i64 %38, %37, !dbg !214
  store i64 %39, ptr %2, align 8, !dbg !215, !tbaa !89
  %40 = load i32, ptr %7, align 4, !dbg !216, !tbaa !41
  %41 = sext i32 %40 to i64, !dbg !216
  %42 = call i64 @llvm.bitreverse.i64(i64 %41), !dbg !217
  %43 = load i64, ptr %3, align 8, !dbg !218, !tbaa !89
  %44 = sub i64 %43, %42, !dbg !219
  store i64 %44, ptr %3, align 8, !dbg !220, !tbaa !89
  br label %45, !dbg !221

45:                                               ; preds = %34
  %46 = load i32, ptr %7, align 4, !dbg !222, !tbaa !41
  %47 = add nsw i32 %46, 1, !dbg !223
  store i32 %47, ptr %7, align 4, !dbg !224, !tbaa !41
  br label %30, !dbg !209, !llvm.loop !225

48:                                               ; preds = %33
  %49 = load i32, ptr %4, align 4, !dbg !228, !tbaa !41
  %50 = load i32, ptr %4, align 4, !dbg !229, !tbaa !41
  %51 = call i32 @llvm.bitreverse.i32(i32 %50), !dbg !230
  %52 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %49, i32 noundef %51), !dbg !231
  %53 = load i64, ptr %5, align 8, !dbg !232, !tbaa !89
  %54 = load i64, ptr %5, align 8, !dbg !233, !tbaa !89
  %55 = call i64 @llvm.bitreverse.i64(i64 %54), !dbg !234
  %56 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %53, i64 noundef %55), !dbg !235
  %57 = load i64, ptr %2, align 8, !dbg !236, !tbaa !89
  %58 = icmp eq i64 %57, 0, !dbg !237
  br i1 %58, label %59, label %62, !dbg !238

59:                                               ; preds = %48
  %60 = load i64, ptr %3, align 8, !dbg !239, !tbaa !89
  %61 = icmp eq i64 %60, 0, !dbg !240
  br label %62

62:                                               ; preds = %59, %48
  %63 = phi i1 [ false, %48 ], [ %61, %59 ], !dbg !241
  %64 = zext i1 %63 to i64, !dbg !236
  %65 = select i1 %63, i32 0, i32 1, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !243
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !243
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !243
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !243
  ret i32 %65, !dbg !244
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nounwind
declare !dbg !245 i64 @strtoll(ptr noundef, ptr noundef, i32 noundef) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #4

declare !dbg !256 i32 @printf(ptr noundef, ...) #5

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!24, !25, !26, !27, !28}
!llvm.ident = !{!29}
!llvm.errno.tbaa = !{!30}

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
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !23, splitDebugInlining: false, nameTableKind: None)
!23 = !{!0, !7, !12, !17}
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"__libc_errno", !32, i64 0}
!32 = !{!"int", !33, i64 0}
!33 = !{!"omnipotent char", !34, i64 0}
!34 = !{!"Simple C/C++ TBAA"}
!35 = distinct !DISubprogram(name: "ReverseBits32", scope: !2, file: !2, line: 15, type: !36, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !39, keyInstructions: true)
!36 = !DISubroutineType(types: !37)
!37 = !{!38, !38}
!38 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!39 = !{!40}
!40 = !DILocalVariable(name: "n", arg: 1, scope: !35, file: !2, line: 15, type: !38)
!41 = !{!32, !32, i64 0}
!42 = !DILocation(line: 15, column: 59, scope: !35)
!43 = !DILocation(line: 16, column: 9, scope: !35)
!44 = !DILocation(line: 16, column: 11, scope: !35)
!45 = !DILocation(line: 16, column: 17, scope: !35)
!46 = !DILocation(line: 16, column: 36, scope: !35)
!47 = !DILocation(line: 16, column: 38, scope: !35)
!48 = !DILocation(line: 16, column: 53, scope: !35)
!49 = !DILocation(line: 16, column: 32, scope: !35, atomGroup: 1, atomRank: 2)
!50 = !DILocation(line: 16, column: 5, scope: !35, atomGroup: 1, atomRank: 1)
!51 = !DILocation(line: 17, column: 9, scope: !35)
!52 = !DILocation(line: 17, column: 11, scope: !35)
!53 = !DILocation(line: 17, column: 17, scope: !35)
!54 = !DILocation(line: 17, column: 36, scope: !35)
!55 = !DILocation(line: 17, column: 38, scope: !35)
!56 = !DILocation(line: 17, column: 53, scope: !35)
!57 = !DILocation(line: 17, column: 32, scope: !35, atomGroup: 2, atomRank: 2)
!58 = !DILocation(line: 17, column: 5, scope: !35, atomGroup: 2, atomRank: 1)
!59 = !DILocation(line: 18, column: 9, scope: !35)
!60 = !DILocation(line: 18, column: 11, scope: !35)
!61 = !DILocation(line: 18, column: 17, scope: !35)
!62 = !DILocation(line: 18, column: 36, scope: !35)
!63 = !DILocation(line: 18, column: 38, scope: !35)
!64 = !DILocation(line: 18, column: 53, scope: !35)
!65 = !DILocation(line: 18, column: 32, scope: !35, atomGroup: 3, atomRank: 2)
!66 = !DILocation(line: 18, column: 5, scope: !35, atomGroup: 3, atomRank: 1)
!67 = !DILocation(line: 19, column: 12, scope: !35)
!68 = !DILocation(line: 19, column: 14, scope: !35)
!69 = !DILocation(line: 19, column: 29, scope: !35)
!70 = !DILocation(line: 19, column: 40, scope: !35)
!71 = !DILocation(line: 19, column: 42, scope: !35)
!72 = !DILocation(line: 19, column: 57, scope: !35)
!73 = !DILocation(line: 19, column: 36, scope: !35)
!74 = !DILocation(line: 20, column: 12, scope: !35)
!75 = !DILocation(line: 20, column: 14, scope: !35)
!76 = !DILocation(line: 20, column: 29, scope: !35)
!77 = !DILocation(line: 19, column: 63, scope: !35)
!78 = !DILocation(line: 20, column: 39, scope: !35)
!79 = !DILocation(line: 20, column: 41, scope: !35)
!80 = !DILocation(line: 20, column: 56, scope: !35)
!81 = !DILocation(line: 20, column: 35, scope: !35, atomGroup: 4, atomRank: 2)
!82 = !DILocation(line: 19, column: 3, scope: !35, atomGroup: 4, atomRank: 1)
!83 = distinct !DISubprogram(name: "ReverseBits64", scope: !2, file: !2, line: 23, type: !84, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !87, keyInstructions: true)
!84 = !DISubroutineType(types: !85)
!85 = !{!86, !86}
!86 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!87 = !{!88}
!88 = !DILocalVariable(name: "n", arg: 1, scope: !83, file: !2, line: 23, type: !86)
!89 = !{!90, !90, i64 0}
!90 = !{!"long long", !33, i64 0}
!91 = !DILocation(line: 23, column: 79, scope: !83)
!92 = !DILocation(line: 24, column: 9, scope: !83)
!93 = !DILocation(line: 24, column: 11, scope: !83)
!94 = !DILocation(line: 24, column: 17, scope: !83)
!95 = !DILocation(line: 24, column: 46, scope: !83)
!96 = !DILocation(line: 24, column: 48, scope: !83)
!97 = !DILocation(line: 24, column: 73, scope: !83)
!98 = !DILocation(line: 24, column: 42, scope: !83, atomGroup: 1, atomRank: 2)
!99 = !DILocation(line: 24, column: 5, scope: !83, atomGroup: 1, atomRank: 1)
!100 = !DILocation(line: 25, column: 9, scope: !83)
!101 = !DILocation(line: 25, column: 11, scope: !83)
!102 = !DILocation(line: 25, column: 17, scope: !83)
!103 = !DILocation(line: 25, column: 46, scope: !83)
!104 = !DILocation(line: 25, column: 48, scope: !83)
!105 = !DILocation(line: 25, column: 73, scope: !83)
!106 = !DILocation(line: 25, column: 42, scope: !83, atomGroup: 2, atomRank: 2)
!107 = !DILocation(line: 25, column: 5, scope: !83, atomGroup: 2, atomRank: 1)
!108 = !DILocation(line: 26, column: 9, scope: !83)
!109 = !DILocation(line: 26, column: 11, scope: !83)
!110 = !DILocation(line: 26, column: 17, scope: !83)
!111 = !DILocation(line: 26, column: 46, scope: !83)
!112 = !DILocation(line: 26, column: 48, scope: !83)
!113 = !DILocation(line: 26, column: 73, scope: !83)
!114 = !DILocation(line: 26, column: 42, scope: !83, atomGroup: 3, atomRank: 2)
!115 = !DILocation(line: 26, column: 5, scope: !83, atomGroup: 3, atomRank: 1)
!116 = !DILocation(line: 27, column: 12, scope: !83)
!117 = !DILocation(line: 27, column: 14, scope: !83)
!118 = !DILocation(line: 27, column: 39, scope: !83)
!119 = !DILocation(line: 28, column: 12, scope: !83)
!120 = !DILocation(line: 28, column: 14, scope: !83)
!121 = !DILocation(line: 28, column: 39, scope: !83)
!122 = !DILocation(line: 27, column: 46, scope: !83)
!123 = !DILocation(line: 29, column: 12, scope: !83)
!124 = !DILocation(line: 29, column: 14, scope: !83)
!125 = !DILocation(line: 29, column: 39, scope: !83)
!126 = !DILocation(line: 28, column: 46, scope: !83)
!127 = !DILocation(line: 30, column: 12, scope: !83)
!128 = !DILocation(line: 30, column: 14, scope: !83)
!129 = !DILocation(line: 30, column: 39, scope: !83)
!130 = !DILocation(line: 29, column: 46, scope: !83)
!131 = !DILocation(line: 31, column: 12, scope: !83)
!132 = !DILocation(line: 31, column: 14, scope: !83)
!133 = !DILocation(line: 31, column: 39, scope: !83)
!134 = !DILocation(line: 30, column: 46, scope: !83)
!135 = !DILocation(line: 32, column: 12, scope: !83)
!136 = !DILocation(line: 32, column: 14, scope: !83)
!137 = !DILocation(line: 32, column: 39, scope: !83)
!138 = !DILocation(line: 31, column: 46, scope: !83)
!139 = !DILocation(line: 33, column: 12, scope: !83)
!140 = !DILocation(line: 33, column: 14, scope: !83)
!141 = !DILocation(line: 33, column: 39, scope: !83)
!142 = !DILocation(line: 32, column: 46, scope: !83)
!143 = !DILocation(line: 34, column: 12, scope: !83)
!144 = !DILocation(line: 34, column: 14, scope: !83)
!145 = !DILocation(line: 34, column: 39, scope: !83)
!146 = !DILocation(line: 33, column: 46, scope: !83, atomGroup: 4, atomRank: 2)
!147 = !DILocation(line: 27, column: 3, scope: !83, atomGroup: 4, atomRank: 1)
!148 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 37, type: !149, scopeLine: 37, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !152, keyInstructions: true)
!149 = !DISubroutineType(types: !150)
!150 = !{!151}
!151 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!152 = !{!153, !154, !155, !156, !157, !159}
!153 = !DILocalVariable(name: "sum32", scope: !148, file: !2, line: 38, type: !86)
!154 = !DILocalVariable(name: "sum64", scope: !148, file: !2, line: 38, type: !86)
!155 = !DILocalVariable(name: "rev32", scope: !148, file: !2, line: 39, type: !38)
!156 = !DILocalVariable(name: "rev64", scope: !148, file: !2, line: 40, type: !86)
!157 = !DILocalVariable(name: "i", scope: !158, file: !2, line: 55, type: !151)
!158 = distinct !DILexicalBlock(scope: !148, file: !2, line: 55, column: 3)
!159 = !DILocalVariable(name: "i", scope: !160, file: !2, line: 59, type: !151)
!160 = distinct !DILexicalBlock(scope: !148, file: !2, line: 59, column: 3)
!161 = !DILocation(line: 38, column: 3, scope: !148)
!162 = !DILocation(line: 38, column: 22, scope: !148)
!163 = !DILocation(line: 38, column: 22, scope: !148, atomGroup: 1, atomRank: 1)
!164 = !DILocation(line: 38, column: 33, scope: !148)
!165 = !DILocation(line: 38, column: 33, scope: !148, atomGroup: 2, atomRank: 1)
!166 = !DILocation(line: 39, column: 3, scope: !148)
!167 = !DILocation(line: 39, column: 16, scope: !148)
!168 = !DILocation(line: 39, column: 24, scope: !148, atomGroup: 3, atomRank: 3)
!169 = !DILocation(line: 39, column: 24, scope: !148, atomGroup: 3, atomRank: 2)
!170 = !DILocation(line: 39, column: 16, scope: !148, atomGroup: 3, atomRank: 1)
!171 = !DILocation(line: 40, column: 3, scope: !148)
!172 = !DILocation(line: 40, column: 22, scope: !148)
!173 = !DILocation(line: 40, column: 30, scope: !148, atomGroup: 4, atomRank: 2)
!174 = !DILocation(line: 40, column: 22, scope: !148, atomGroup: 4, atomRank: 1)
!175 = !DILocation(line: 55, column: 8, scope: !158)
!176 = !DILocation(line: 55, column: 12, scope: !158)
!177 = !DILocation(line: 55, column: 12, scope: !158, atomGroup: 5, atomRank: 1)
!178 = !DILocation(line: 55, column: 19, scope: !179)
!179 = distinct !DILexicalBlock(scope: !158, file: !2, line: 55, column: 3)
!180 = !DILocation(line: 55, column: 21, scope: !179, atomGroup: 6, atomRank: 1)
!181 = !DILocation(line: 55, column: 3, scope: !158, atomGroup: 7, atomRank: 1)
!182 = !DILocation(line: 55, column: 3, scope: !179)
!183 = !DILocation(line: 56, column: 28, scope: !184)
!184 = distinct !DILexicalBlock(scope: !179, file: !2, line: 55, column: 33)
!185 = !DILocation(line: 56, column: 14, scope: !184)
!186 = !DILocation(line: 56, column: 11, scope: !184)
!187 = !DILocation(line: 56, column: 11, scope: !184, atomGroup: 8, atomRank: 2)
!188 = !DILocation(line: 56, column: 11, scope: !184, atomGroup: 8, atomRank: 1)
!189 = !DILocation(line: 57, column: 28, scope: !184)
!190 = !DILocation(line: 57, column: 14, scope: !184)
!191 = !DILocation(line: 57, column: 11, scope: !184)
!192 = !DILocation(line: 57, column: 11, scope: !184, atomGroup: 9, atomRank: 2)
!193 = !DILocation(line: 57, column: 11, scope: !184, atomGroup: 9, atomRank: 1)
!194 = !DILocation(line: 58, column: 3, scope: !184, atomGroup: 11, atomRank: 1)
!195 = !DILocation(line: 55, column: 28, scope: !179)
!196 = !DILocation(line: 55, column: 28, scope: !179, atomGroup: 10, atomRank: 2)
!197 = !DILocation(line: 55, column: 28, scope: !179, atomGroup: 10, atomRank: 1)
!198 = distinct !{!198, !199, !200, !201}
!199 = !DILocation(line: 55, column: 3, scope: !158)
!200 = !DILocation(line: 58, column: 3, scope: !158)
!201 = !{!"llvm.loop.mustprogress"}
!202 = !DILocation(line: 59, column: 8, scope: !160)
!203 = !DILocation(line: 59, column: 12, scope: !160)
!204 = !DILocation(line: 59, column: 12, scope: !160, atomGroup: 12, atomRank: 1)
!205 = !DILocation(line: 59, column: 19, scope: !206)
!206 = distinct !DILexicalBlock(scope: !160, file: !2, line: 59, column: 3)
!207 = !DILocation(line: 59, column: 21, scope: !206, atomGroup: 13, atomRank: 1)
!208 = !DILocation(line: 59, column: 3, scope: !160, atomGroup: 14, atomRank: 1)
!209 = !DILocation(line: 59, column: 3, scope: !206)
!210 = !DILocation(line: 60, column: 37, scope: !211)
!211 = distinct !DILexicalBlock(scope: !206, file: !2, line: 59, column: 33)
!212 = !DILocation(line: 60, column: 14, scope: !211)
!213 = !DILocation(line: 60, column: 11, scope: !211)
!214 = !DILocation(line: 60, column: 11, scope: !211, atomGroup: 15, atomRank: 2)
!215 = !DILocation(line: 60, column: 11, scope: !211, atomGroup: 15, atomRank: 1)
!216 = !DILocation(line: 61, column: 37, scope: !211)
!217 = !DILocation(line: 61, column: 14, scope: !211)
!218 = !DILocation(line: 61, column: 11, scope: !211)
!219 = !DILocation(line: 61, column: 11, scope: !211, atomGroup: 16, atomRank: 2)
!220 = !DILocation(line: 61, column: 11, scope: !211, atomGroup: 16, atomRank: 1)
!221 = !DILocation(line: 62, column: 3, scope: !211, atomGroup: 18, atomRank: 1)
!222 = !DILocation(line: 59, column: 28, scope: !206)
!223 = !DILocation(line: 59, column: 28, scope: !206, atomGroup: 17, atomRank: 2)
!224 = !DILocation(line: 59, column: 28, scope: !206, atomGroup: 17, atomRank: 1)
!225 = distinct !{!225, !226, !227, !201}
!226 = !DILocation(line: 59, column: 3, scope: !160)
!227 = !DILocation(line: 62, column: 3, scope: !160)
!228 = !DILocation(line: 63, column: 28, scope: !148)
!229 = !DILocation(line: 63, column: 58, scope: !148)
!230 = !DILocation(line: 63, column: 35, scope: !148)
!231 = !DILocation(line: 63, column: 3, scope: !148)
!232 = !DILocation(line: 64, column: 32, scope: !148)
!233 = !DILocation(line: 64, column: 62, scope: !148)
!234 = !DILocation(line: 64, column: 39, scope: !148)
!235 = !DILocation(line: 64, column: 3, scope: !148)
!236 = !DILocation(line: 65, column: 10, scope: !148)
!237 = !DILocation(line: 65, column: 16, scope: !148, atomGroup: 20, atomRank: 2)
!238 = !DILocation(line: 65, column: 21, scope: !148, atomGroup: 20, atomRank: 1)
!239 = !DILocation(line: 65, column: 24, scope: !148)
!240 = !DILocation(line: 65, column: 30, scope: !148)
!241 = !DILocation(line: 0, scope: !148)
!242 = !DILocation(line: 65, column: 10, scope: !148, atomGroup: 21, atomRank: 2)
!243 = !DILocation(line: 67, column: 1, scope: !148)
!244 = !DILocation(line: 65, column: 3, scope: !148, atomGroup: 21, atomRank: 1)
!245 = !DISubprogram(name: "strtoll", scope: !246, file: !246, line: 205, type: !247, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!246 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!247 = !DISubroutineType(types: !248)
!248 = !{!249, !250, !253, !151}
!249 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!250 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !251)
!251 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !252, size: 64)
!252 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!253 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !254)
!254 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !255, size: 64)
!255 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!256 = !DISubprogram(name: "printf", scope: !257, file: !257, line: 370, type: !258, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!257 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!258 = !DISubroutineType(types: !259)
!259 = !{!151, !250, null}
