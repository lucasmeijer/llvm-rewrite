; @source: tests/e2e/src/intrinsics/builtins.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/builtins.c'
source_filename = "tests/e2e/src/intrinsics/builtins.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.vals = private unnamed_addr constant [5 x i32] [i32 1, i32 -2147483648, i32 -252645136, i32 12345, i32 -1], align 16
@.str = private unnamed_addr constant [18 x i8] c"%d %d %d %08x %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [15 x i8] c"%d %d %016llx\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [14 x i8] c"%d %d %d %ld\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [10 x i8] c"%d %d %d\0A\00", align 1, !dbg !17

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !31 {
  %1 = alloca i32, align 4
  %2 = alloca [5 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !36, !DIExpression(), !41)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.vals, i64 20, i1 false), !dbg !41
    #dbg_declare(ptr %3, !42, !DIExpression(), !44)
  store i32 0, ptr %3, align 4, !dbg !44
  br label %11, !dbg !45

11:                                               ; preds = %31, %0
  %12 = load i32, ptr %3, align 4, !dbg !46
  %13 = icmp slt i32 %12, 5, !dbg !48
  br i1 %13, label %14, label %34, !dbg !49

14:                                               ; preds = %11
    #dbg_declare(ptr %4, !50, !DIExpression(), !52)
  %15 = load i32, ptr %3, align 4, !dbg !53
  %16 = sext i32 %15 to i64, !dbg !54
  %17 = getelementptr inbounds [5 x i32], ptr %2, i64 0, i64 %16, !dbg !54
  %18 = load i32, ptr %17, align 4, !dbg !54
  store i32 %18, ptr %4, align 4, !dbg !52
  %19 = load i32, ptr %4, align 4, !dbg !55
  %20 = call i32 @llvm.ctpop.i32(i32 %19), !dbg !56
  %21 = load i32, ptr %4, align 4, !dbg !57
  %22 = call i32 @llvm.ctlz.i32(i32 %21, i1 true), !dbg !58
  %23 = load i32, ptr %4, align 4, !dbg !59
  %24 = call i32 @llvm.cttz.i32(i32 %23, i1 true), !dbg !60
  %25 = load i32, ptr %4, align 4, !dbg !61
  %26 = call i32 @llvm.bswap.i32(i32 %25), !dbg !62
  %27 = load i32, ptr %4, align 4, !dbg !63
  %28 = call i32 @llvm.ctpop.i32(i32 %27), !dbg !64
  %29 = and i32 %28, 1, !dbg !64
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %20, i32 noundef %22, i32 noundef %24, i32 noundef %26, i32 noundef %29), !dbg !65
  br label %31, !dbg !66

31:                                               ; preds = %14
  %32 = load i32, ptr %3, align 4, !dbg !67
  %33 = add nsw i32 %32, 1, !dbg !67
  store i32 %33, ptr %3, align 4, !dbg !67
  br label %11, !dbg !68, !llvm.loop !69

34:                                               ; preds = %11
    #dbg_declare(ptr %5, !72, !DIExpression(), !74)
  store i64 81985529216486895, ptr %5, align 8, !dbg !74
  %35 = load i64, ptr %5, align 8, !dbg !75
  %36 = call i64 @llvm.ctpop.i64(i64 %35), !dbg !76
  %37 = trunc i64 %36 to i32, !dbg !76
  %38 = load i64, ptr %5, align 8, !dbg !77
  %39 = call i64 @llvm.ctlz.i64(i64 %38, i1 true), !dbg !78
  %40 = trunc i64 %39 to i32, !dbg !78
  %41 = load i64, ptr %5, align 8, !dbg !79
  %42 = call i64 @llvm.bswap.i64(i64 %41), !dbg !80
  %43 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %37, i32 noundef %40, i64 noundef %42), !dbg !81
    #dbg_declare(ptr %6, !82, !DIExpression(), !83)
    #dbg_declare(ptr %7, !84, !DIExpression(), !85)
  %44 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 2147483600, i32 100), !dbg !86
  %45 = extractvalue { i32, i1 } %44, 1, !dbg !86
  %46 = extractvalue { i32, i1 } %44, 0, !dbg !86
  store i32 %46, ptr %6, align 4, !dbg !86
  %47 = zext i1 %45 to i32, !dbg !86
  store i32 %47, ptr %7, align 4, !dbg !85
    #dbg_declare(ptr %8, !87, !DIExpression(), !89)
    #dbg_declare(ptr %9, !90, !DIExpression(), !91)
  %48 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 3037000500, i64 3037000500), !dbg !92
  %49 = extractvalue { i64, i1 } %48, 1, !dbg !92
  %50 = extractvalue { i64, i1 } %48, 0, !dbg !92
  store i64 %50, ptr %8, align 8, !dbg !92
  %51 = zext i1 %49 to i32, !dbg !92
  store i32 %51, ptr %9, align 4, !dbg !91
  %52 = load i32, ptr %7, align 4, !dbg !93
  %53 = load i32, ptr %6, align 4, !dbg !94
  %54 = load i32, ptr %9, align 4, !dbg !95
  %55 = load i64, ptr %8, align 8, !dbg !96
  %56 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %52, i32 noundef %53, i32 noundef %54, i64 noundef %55), !dbg !97
    #dbg_declare(ptr %10, !98, !DIExpression(), !99)
  store i32 -17, ptr %10, align 4, !dbg !99
  %57 = load i32, ptr %10, align 4, !dbg !100
  %58 = call i32 @llvm.abs.i32(i32 %57, i1 true), !dbg !101
  %59 = load i32, ptr %10, align 4, !dbg !102
  %60 = sext i32 %59 to i64, !dbg !102
  %61 = icmp slt i64 %60, 0, !dbg !103
  %62 = zext i1 %61 to i32, !dbg !103
  %63 = load i32, ptr %10, align 4, !dbg !104
  %64 = icmp slt i32 %63, 0, !dbg !105
  br i1 %64, label %65, label %68, !dbg !104

65:                                               ; preds = %34
  %66 = load i32, ptr %10, align 4, !dbg !106
  %67 = sub nsw i32 0, %66, !dbg !107
  br label %70, !dbg !104

68:                                               ; preds = %34
  %69 = load i32, ptr %10, align 4, !dbg !108
  br label %70, !dbg !104

70:                                               ; preds = %68, %65
  %71 = phi i32 [ %67, %65 ], [ %69, %68 ], !dbg !104
  %72 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %58, i32 noundef %62, i32 noundef %71), !dbg !109
  ret i32 0, !dbg !110
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!24, !25, !26, !27, !28, !29}
!llvm.ident = !{!30}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/builtins.c", directory: ".", checksumkind: CSK_MD5, checksum: "b53d303ea844588fd882dbb4a5efd42b")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 18)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 15)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 14)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 10)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !23, splitDebugInlining: false, nameTableKind: None)
!23 = !{!0, !7, !12, !17}
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{i32 7, !"frame-pointer", i32 2}
!30 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!31 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !32, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !22, retainedNodes: !35)
!32 = !DISubroutineType(types: !33)
!33 = !{!34}
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !{}
!36 = !DILocalVariable(name: "vals", scope: !31, file: !2, line: 3, type: !37)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !38, size: 160, elements: !39)
!38 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!39 = !{!40}
!40 = !DISubrange(count: 5)
!41 = !DILocation(line: 3, column: 12, scope: !31)
!42 = !DILocalVariable(name: "i", scope: !43, file: !2, line: 4, type: !34)
!43 = distinct !DILexicalBlock(scope: !31, file: !2, line: 4, column: 3)
!44 = !DILocation(line: 4, column: 12, scope: !43)
!45 = !DILocation(line: 4, column: 8, scope: !43)
!46 = !DILocation(line: 4, column: 19, scope: !47)
!47 = distinct !DILexicalBlock(scope: !43, file: !2, line: 4, column: 3)
!48 = !DILocation(line: 4, column: 21, scope: !47)
!49 = !DILocation(line: 4, column: 3, scope: !43)
!50 = !DILocalVariable(name: "v", scope: !51, file: !2, line: 5, type: !38)
!51 = distinct !DILexicalBlock(scope: !47, file: !2, line: 4, column: 31)
!52 = !DILocation(line: 5, column: 14, scope: !51)
!53 = !DILocation(line: 5, column: 23, scope: !51)
!54 = !DILocation(line: 5, column: 18, scope: !51)
!55 = !DILocation(line: 6, column: 53, scope: !51)
!56 = !DILocation(line: 6, column: 34, scope: !51)
!57 = !DILocation(line: 6, column: 71, scope: !51)
!58 = !DILocation(line: 6, column: 57, scope: !51)
!59 = !DILocation(line: 6, column: 89, scope: !51)
!60 = !DILocation(line: 6, column: 75, scope: !51)
!61 = !DILocation(line: 6, column: 111, scope: !51)
!62 = !DILocation(line: 6, column: 93, scope: !51)
!63 = !DILocation(line: 6, column: 132, scope: !51)
!64 = !DILocation(line: 6, column: 115, scope: !51)
!65 = !DILocation(line: 6, column: 5, scope: !51)
!66 = !DILocation(line: 7, column: 3, scope: !51)
!67 = !DILocation(line: 4, column: 27, scope: !47)
!68 = !DILocation(line: 4, column: 3, scope: !47)
!69 = distinct !{!69, !49, !70, !71}
!70 = !DILocation(line: 7, column: 3, scope: !43)
!71 = !{!"llvm.loop.mustprogress"}
!72 = !DILocalVariable(name: "w", scope: !31, file: !2, line: 8, type: !73)
!73 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!74 = !DILocation(line: 8, column: 22, scope: !31)
!75 = !DILocation(line: 9, column: 50, scope: !31)
!76 = !DILocation(line: 9, column: 29, scope: !31)
!77 = !DILocation(line: 9, column: 70, scope: !31)
!78 = !DILocation(line: 9, column: 54, scope: !31)
!79 = !DILocation(line: 9, column: 92, scope: !31)
!80 = !DILocation(line: 9, column: 74, scope: !31)
!81 = !DILocation(line: 9, column: 3, scope: !31)
!82 = !DILocalVariable(name: "r", scope: !31, file: !2, line: 10, type: !34)
!83 = !DILocation(line: 10, column: 7, scope: !31)
!84 = !DILocalVariable(name: "of", scope: !31, file: !2, line: 11, type: !34)
!85 = !DILocation(line: 11, column: 7, scope: !31)
!86 = !DILocation(line: 11, column: 12, scope: !31)
!87 = !DILocalVariable(name: "m", scope: !31, file: !2, line: 12, type: !88)
!88 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!89 = !DILocation(line: 12, column: 8, scope: !31)
!90 = !DILocalVariable(name: "of2", scope: !31, file: !2, line: 13, type: !34)
!91 = !DILocation(line: 13, column: 7, scope: !31)
!92 = !DILocation(line: 13, column: 13, scope: !31)
!93 = !DILocation(line: 14, column: 28, scope: !31)
!94 = !DILocation(line: 14, column: 32, scope: !31)
!95 = !DILocation(line: 14, column: 35, scope: !31)
!96 = !DILocation(line: 14, column: 40, scope: !31)
!97 = !DILocation(line: 14, column: 3, scope: !31)
!98 = !DILocalVariable(name: "a", scope: !31, file: !2, line: 15, type: !34)
!99 = !DILocation(line: 15, column: 7, scope: !31)
!100 = !DILocation(line: 16, column: 38, scope: !31)
!101 = !DILocation(line: 16, column: 24, scope: !31)
!102 = !DILocation(line: 16, column: 59, scope: !31)
!103 = !DILocation(line: 16, column: 65, scope: !31)
!104 = !DILocation(line: 16, column: 70, scope: !31)
!105 = !DILocation(line: 16, column: 72, scope: !31)
!106 = !DILocation(line: 16, column: 79, scope: !31)
!107 = !DILocation(line: 16, column: 78, scope: !31)
!108 = !DILocation(line: 16, column: 83, scope: !31)
!109 = !DILocation(line: 16, column: 3, scope: !31)
!110 = !DILocation(line: 17, column: 3, scope: !31)
