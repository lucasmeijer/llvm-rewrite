; @source: tests/e2e/src/intrinsics/saturating.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/saturating.c'
source_filename = "tests/e2e/src/intrinsics/saturating.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [35 x i8] c"%d %d %u %u %d %d %llu %llu %d %d\0A\00", align 1, !dbg !0
@s8 = internal global [7 x i8] c"\00\01\FF\7F\80d\9C", align 1, !dbg !7
@u8 = internal global [7 x i8] c"\00\01\FF\80\C87\03", align 1, !dbg !11
@s32 = internal global [7 x i32] [i32 0, i32 1, i32 -1, i32 2147483647, i32 -2147483648, i32 2000000000, i32 -2000000000], align 16, !dbg !17
@u64 = internal global [7 x i64] [i64 0, i64 1, i64 -1, i64 -9223372036854775808, i64 12345678901234, i64 5, i64 3], align 16, !dbg !21
@s16 = internal global [7 x i16] [i16 0, i16 1, i16 -1, i16 32767, i16 -32768, i16 30000, i16 -30000], align 2, !dbg !25

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !38 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !42, !DIExpression(), !44)
  store i32 0, ptr %2, align 4, !dbg !44
  br label %4, !dbg !45

4:                                                ; preds = %113, %0
  %5 = load i32, ptr %2, align 4, !dbg !46
  %6 = icmp slt i32 %5, 7, !dbg !48
  br i1 %6, label %7, label %116, !dbg !49

7:                                                ; preds = %4
    #dbg_declare(ptr %3, !50, !DIExpression(), !52)
  store i32 0, ptr %3, align 4, !dbg !52
  br label %8, !dbg !53

8:                                                ; preds = %109, %7
  %9 = load i32, ptr %3, align 4, !dbg !54
  %10 = icmp slt i32 %9, 7, !dbg !56
  br i1 %10, label %11, label %112, !dbg !57

11:                                               ; preds = %8
  %12 = load i32, ptr %2, align 4, !dbg !58
  %13 = sext i32 %12 to i64, !dbg !59
  %14 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %13, !dbg !59
  %15 = load i8, ptr %14, align 1, !dbg !59
  %16 = load i32, ptr %3, align 4, !dbg !60
  %17 = sext i32 %16 to i64, !dbg !61
  %18 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %17, !dbg !61
  %19 = load i8, ptr %18, align 1, !dbg !61
  %20 = call i8 @llvm.sadd.sat.i8(i8 %15, i8 %19), !dbg !62
  %21 = sext i8 %20 to i32, !dbg !62
  %22 = load i32, ptr %2, align 4, !dbg !63
  %23 = sext i32 %22 to i64, !dbg !64
  %24 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %23, !dbg !64
  %25 = load i8, ptr %24, align 1, !dbg !64
  %26 = load i32, ptr %3, align 4, !dbg !65
  %27 = sext i32 %26 to i64, !dbg !66
  %28 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %27, !dbg !66
  %29 = load i8, ptr %28, align 1, !dbg !66
  %30 = call i8 @llvm.ssub.sat.i8(i8 %25, i8 %29), !dbg !67
  %31 = sext i8 %30 to i32, !dbg !67
  %32 = load i32, ptr %2, align 4, !dbg !68
  %33 = sext i32 %32 to i64, !dbg !69
  %34 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %33, !dbg !69
  %35 = load i8, ptr %34, align 1, !dbg !69
  %36 = load i32, ptr %3, align 4, !dbg !70
  %37 = sext i32 %36 to i64, !dbg !71
  %38 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %37, !dbg !71
  %39 = load i8, ptr %38, align 1, !dbg !71
  %40 = call i8 @llvm.uadd.sat.i8(i8 %35, i8 %39), !dbg !72
  %41 = zext i8 %40 to i32, !dbg !72
  %42 = load i32, ptr %2, align 4, !dbg !73
  %43 = sext i32 %42 to i64, !dbg !74
  %44 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %43, !dbg !74
  %45 = load i8, ptr %44, align 1, !dbg !74
  %46 = load i32, ptr %3, align 4, !dbg !75
  %47 = sext i32 %46 to i64, !dbg !76
  %48 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %47, !dbg !76
  %49 = load i8, ptr %48, align 1, !dbg !76
  %50 = call i8 @llvm.usub.sat.i8(i8 %45, i8 %49), !dbg !77
  %51 = zext i8 %50 to i32, !dbg !77
  %52 = load i32, ptr %2, align 4, !dbg !78
  %53 = sext i32 %52 to i64, !dbg !79
  %54 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %53, !dbg !79
  %55 = load i32, ptr %54, align 4, !dbg !79
  %56 = load i32, ptr %3, align 4, !dbg !80
  %57 = sext i32 %56 to i64, !dbg !81
  %58 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %57, !dbg !81
  %59 = load i32, ptr %58, align 4, !dbg !81
  %60 = call i32 @llvm.sadd.sat.i32(i32 %55, i32 %59), !dbg !82
  %61 = load i32, ptr %2, align 4, !dbg !83
  %62 = sext i32 %61 to i64, !dbg !84
  %63 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %62, !dbg !84
  %64 = load i32, ptr %63, align 4, !dbg !84
  %65 = load i32, ptr %3, align 4, !dbg !85
  %66 = sext i32 %65 to i64, !dbg !86
  %67 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %66, !dbg !86
  %68 = load i32, ptr %67, align 4, !dbg !86
  %69 = call i32 @llvm.ssub.sat.i32(i32 %64, i32 %68), !dbg !87
  %70 = load i32, ptr %2, align 4, !dbg !88
  %71 = sext i32 %70 to i64, !dbg !89
  %72 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %71, !dbg !89
  %73 = load i64, ptr %72, align 8, !dbg !89
  %74 = load i32, ptr %3, align 4, !dbg !90
  %75 = sext i32 %74 to i64, !dbg !91
  %76 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %75, !dbg !91
  %77 = load i64, ptr %76, align 8, !dbg !91
  %78 = call i64 @llvm.uadd.sat.i64(i64 %73, i64 %77), !dbg !92
  %79 = load i32, ptr %2, align 4, !dbg !93
  %80 = sext i32 %79 to i64, !dbg !94
  %81 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %80, !dbg !94
  %82 = load i64, ptr %81, align 8, !dbg !94
  %83 = load i32, ptr %3, align 4, !dbg !95
  %84 = sext i32 %83 to i64, !dbg !96
  %85 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %84, !dbg !96
  %86 = load i64, ptr %85, align 8, !dbg !96
  %87 = call i64 @llvm.usub.sat.i64(i64 %82, i64 %86), !dbg !97
  %88 = load i32, ptr %2, align 4, !dbg !98
  %89 = sext i32 %88 to i64, !dbg !99
  %90 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %89, !dbg !99
  %91 = load i16, ptr %90, align 2, !dbg !99
  %92 = load i32, ptr %3, align 4, !dbg !100
  %93 = sext i32 %92 to i64, !dbg !101
  %94 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %93, !dbg !101
  %95 = load i16, ptr %94, align 2, !dbg !101
  %96 = call i16 @llvm.sadd.sat.i16(i16 %91, i16 %95), !dbg !102
  %97 = sext i16 %96 to i32, !dbg !102
  %98 = load i32, ptr %2, align 4, !dbg !103
  %99 = sext i32 %98 to i64, !dbg !104
  %100 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %99, !dbg !104
  %101 = load i16, ptr %100, align 2, !dbg !104
  %102 = load i32, ptr %3, align 4, !dbg !105
  %103 = sext i32 %102 to i64, !dbg !106
  %104 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %103, !dbg !106
  %105 = load i16, ptr %104, align 2, !dbg !106
  %106 = call i16 @llvm.ssub.sat.i16(i16 %101, i16 %105), !dbg !107
  %107 = sext i16 %106 to i32, !dbg !107
  %108 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21, i32 noundef %31, i32 noundef %41, i32 noundef %51, i32 noundef %60, i32 noundef %69, i64 noundef %78, i64 noundef %87, i32 noundef %97, i32 noundef %107), !dbg !108
  br label %109, !dbg !108

109:                                              ; preds = %11
  %110 = load i32, ptr %3, align 4, !dbg !109
  %111 = add nsw i32 %110, 1, !dbg !109
  store i32 %111, ptr %3, align 4, !dbg !109
  br label %8, !dbg !110, !llvm.loop !111

112:                                              ; preds = %8
  br label %113, !dbg !112

113:                                              ; preds = %112
  %114 = load i32, ptr %2, align 4, !dbg !114
  %115 = add nsw i32 %114, 1, !dbg !114
  store i32 %115, ptr %2, align 4, !dbg !114
  br label %4, !dbg !115, !llvm.loop !116

116:                                              ; preds = %4
  ret i32 0, !dbg !118
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.sadd.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ssub.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.uadd.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.usub.sat.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.sadd.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.sadd.sat.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ssub.sat.i16(i16, i16) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!31, !32, !33, !34, !35, !36}
!llvm.ident = !{!37}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/saturating.c", directory: ".", checksumkind: CSK_MD5, checksum: "2c6ec739934f689a11b105f36dbfad9e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 280, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 35)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "s8", scope: !9, file: !2, line: 3, type: !29, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
!10 = !{!0, !7, !11, !17, !21, !25}
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(name: "u8", scope: !9, file: !2, line: 4, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 56, elements: !15)
!14 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(name: "s32", scope: !9, file: !2, line: 5, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 224, elements: !15)
!20 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(name: "u64", scope: !9, file: !2, line: 6, type: !23, isLocal: true, isDefinition: true)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !24, size: 448, elements: !15)
!24 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(name: "s16", scope: !9, file: !2, line: 7, type: !27, isLocal: true, isDefinition: true)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, size: 112, elements: !15)
!28 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 56, elements: !15)
!30 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!31 = !{i32 7, !"Dwarf Version", i32 5}
!32 = !{i32 2, !"Debug Info Version", i32 3}
!33 = !{i32 8, !"PIC Level", i32 2}
!34 = !{i32 7, !"PIE Level", i32 2}
!35 = !{i32 7, !"uwtable", i32 2}
!36 = !{i32 7, !"frame-pointer", i32 2}
!37 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!38 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !39, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !41)
!39 = !DISubroutineType(types: !40)
!40 = !{!20}
!41 = !{}
!42 = !DILocalVariable(name: "i", scope: !43, file: !2, line: 9, type: !20)
!43 = distinct !DILexicalBlock(scope: !38, file: !2, line: 9, column: 3)
!44 = !DILocation(line: 9, column: 12, scope: !43)
!45 = !DILocation(line: 9, column: 8, scope: !43)
!46 = !DILocation(line: 9, column: 19, scope: !47)
!47 = distinct !DILexicalBlock(scope: !43, file: !2, line: 9, column: 3)
!48 = !DILocation(line: 9, column: 21, scope: !47)
!49 = !DILocation(line: 9, column: 3, scope: !43)
!50 = !DILocalVariable(name: "j", scope: !51, file: !2, line: 10, type: !20)
!51 = distinct !DILexicalBlock(scope: !47, file: !2, line: 10, column: 5)
!52 = !DILocation(line: 10, column: 14, scope: !51)
!53 = !DILocation(line: 10, column: 10, scope: !51)
!54 = !DILocation(line: 10, column: 21, scope: !55)
!55 = distinct !DILexicalBlock(scope: !51, file: !2, line: 10, column: 5)
!56 = !DILocation(line: 10, column: 23, scope: !55)
!57 = !DILocation(line: 10, column: 5, scope: !51)
!58 = !DILocation(line: 12, column: 47, scope: !55)
!59 = !DILocation(line: 12, column: 44, scope: !55)
!60 = !DILocation(line: 12, column: 54, scope: !55)
!61 = !DILocation(line: 12, column: 51, scope: !55)
!62 = !DILocation(line: 12, column: 14, scope: !55)
!63 = !DILocation(line: 12, column: 92, scope: !55)
!64 = !DILocation(line: 12, column: 89, scope: !55)
!65 = !DILocation(line: 12, column: 99, scope: !55)
!66 = !DILocation(line: 12, column: 96, scope: !55)
!67 = !DILocation(line: 12, column: 59, scope: !55)
!68 = !DILocation(line: 13, column: 47, scope: !55)
!69 = !DILocation(line: 13, column: 44, scope: !55)
!70 = !DILocation(line: 13, column: 54, scope: !55)
!71 = !DILocation(line: 13, column: 51, scope: !55)
!72 = !DILocation(line: 13, column: 14, scope: !55)
!73 = !DILocation(line: 13, column: 92, scope: !55)
!74 = !DILocation(line: 13, column: 89, scope: !55)
!75 = !DILocation(line: 13, column: 99, scope: !55)
!76 = !DILocation(line: 13, column: 96, scope: !55)
!77 = !DILocation(line: 13, column: 59, scope: !55)
!78 = !DILocation(line: 14, column: 48, scope: !55)
!79 = !DILocation(line: 14, column: 44, scope: !55)
!80 = !DILocation(line: 14, column: 56, scope: !55)
!81 = !DILocation(line: 14, column: 52, scope: !55)
!82 = !DILocation(line: 14, column: 14, scope: !55)
!83 = !DILocation(line: 14, column: 95, scope: !55)
!84 = !DILocation(line: 14, column: 91, scope: !55)
!85 = !DILocation(line: 14, column: 103, scope: !55)
!86 = !DILocation(line: 14, column: 99, scope: !55)
!87 = !DILocation(line: 14, column: 61, scope: !55)
!88 = !DILocation(line: 15, column: 48, scope: !55)
!89 = !DILocation(line: 15, column: 44, scope: !55)
!90 = !DILocation(line: 15, column: 56, scope: !55)
!91 = !DILocation(line: 15, column: 52, scope: !55)
!92 = !DILocation(line: 15, column: 14, scope: !55)
!93 = !DILocation(line: 15, column: 95, scope: !55)
!94 = !DILocation(line: 15, column: 91, scope: !55)
!95 = !DILocation(line: 15, column: 103, scope: !55)
!96 = !DILocation(line: 15, column: 99, scope: !55)
!97 = !DILocation(line: 15, column: 61, scope: !55)
!98 = !DILocation(line: 16, column: 48, scope: !55)
!99 = !DILocation(line: 16, column: 44, scope: !55)
!100 = !DILocation(line: 16, column: 56, scope: !55)
!101 = !DILocation(line: 16, column: 52, scope: !55)
!102 = !DILocation(line: 16, column: 14, scope: !55)
!103 = !DILocation(line: 16, column: 95, scope: !55)
!104 = !DILocation(line: 16, column: 91, scope: !55)
!105 = !DILocation(line: 16, column: 103, scope: !55)
!106 = !DILocation(line: 16, column: 99, scope: !55)
!107 = !DILocation(line: 16, column: 61, scope: !55)
!108 = !DILocation(line: 11, column: 7, scope: !55)
!109 = !DILocation(line: 10, column: 29, scope: !55)
!110 = !DILocation(line: 10, column: 5, scope: !55)
!111 = distinct !{!111, !57, !112, !113}
!112 = !DILocation(line: 16, column: 106, scope: !51)
!113 = !{!"llvm.loop.mustprogress"}
!114 = !DILocation(line: 9, column: 27, scope: !47)
!115 = !DILocation(line: 9, column: 3, scope: !47)
!116 = distinct !{!116, !49, !117, !113}
!117 = !DILocation(line: 16, column: 106, scope: !43)
!118 = !DILocation(line: 17, column: 3, scope: !38)
