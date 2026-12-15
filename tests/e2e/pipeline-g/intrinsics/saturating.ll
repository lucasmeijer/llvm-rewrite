; @source: tests/e2e/src/intrinsics/saturating.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !42 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !51
    #dbg_declare(ptr %2, !46, !DIExpression(), !52)
  store i32 0, ptr %2, align 4, !dbg !53, !tbaa !54
  br label %5, !dbg !51

5:                                                ; preds = %116, %0
  %6 = load i32, ptr %2, align 4, !dbg !55, !tbaa !54
  %7 = icmp slt i32 %6, 7, !dbg !56
  br i1 %7, label %9, label %8, !dbg !57

8:                                                ; preds = %5
  store i32 2, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !58
  br label %119

9:                                                ; preds = %5
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !59
    #dbg_declare(ptr %4, !48, !DIExpression(), !60)
  store i32 0, ptr %4, align 4, !dbg !61, !tbaa !54
  br label %10, !dbg !59

10:                                               ; preds = %112, %9
  %11 = load i32, ptr %4, align 4, !dbg !62, !tbaa !54
  %12 = icmp slt i32 %11, 7, !dbg !64
  br i1 %12, label %14, label %13, !dbg !65

13:                                               ; preds = %10
  store i32 5, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !66
  br label %115

14:                                               ; preds = %10
  %15 = load i32, ptr %2, align 4, !dbg !67, !tbaa !54
  %16 = sext i32 %15 to i64, !dbg !68
  %17 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %16, !dbg !68
  %18 = load i8, ptr %17, align 1, !dbg !68, !tbaa !69
  %19 = load i32, ptr %4, align 4, !dbg !70, !tbaa !54
  %20 = sext i32 %19 to i64, !dbg !71
  %21 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %20, !dbg !71
  %22 = load i8, ptr %21, align 1, !dbg !71, !tbaa !69
  %23 = call i8 @llvm.sadd.sat.i8(i8 %18, i8 %22), !dbg !72
  %24 = sext i8 %23 to i32, !dbg !72
  %25 = load i32, ptr %2, align 4, !dbg !73, !tbaa !54
  %26 = sext i32 %25 to i64, !dbg !74
  %27 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %26, !dbg !74
  %28 = load i8, ptr %27, align 1, !dbg !74, !tbaa !69
  %29 = load i32, ptr %4, align 4, !dbg !75, !tbaa !54
  %30 = sext i32 %29 to i64, !dbg !76
  %31 = getelementptr inbounds [7 x i8], ptr @s8, i64 0, i64 %30, !dbg !76
  %32 = load i8, ptr %31, align 1, !dbg !76, !tbaa !69
  %33 = call i8 @llvm.ssub.sat.i8(i8 %28, i8 %32), !dbg !77
  %34 = sext i8 %33 to i32, !dbg !77
  %35 = load i32, ptr %2, align 4, !dbg !78, !tbaa !54
  %36 = sext i32 %35 to i64, !dbg !79
  %37 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %36, !dbg !79
  %38 = load i8, ptr %37, align 1, !dbg !79, !tbaa !69
  %39 = load i32, ptr %4, align 4, !dbg !80, !tbaa !54
  %40 = sext i32 %39 to i64, !dbg !81
  %41 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %40, !dbg !81
  %42 = load i8, ptr %41, align 1, !dbg !81, !tbaa !69
  %43 = call i8 @llvm.uadd.sat.i8(i8 %38, i8 %42), !dbg !82
  %44 = zext i8 %43 to i32, !dbg !82
  %45 = load i32, ptr %2, align 4, !dbg !83, !tbaa !54
  %46 = sext i32 %45 to i64, !dbg !84
  %47 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %46, !dbg !84
  %48 = load i8, ptr %47, align 1, !dbg !84, !tbaa !69
  %49 = load i32, ptr %4, align 4, !dbg !85, !tbaa !54
  %50 = sext i32 %49 to i64, !dbg !86
  %51 = getelementptr inbounds [7 x i8], ptr @u8, i64 0, i64 %50, !dbg !86
  %52 = load i8, ptr %51, align 1, !dbg !86, !tbaa !69
  %53 = call i8 @llvm.usub.sat.i8(i8 %48, i8 %52), !dbg !87
  %54 = zext i8 %53 to i32, !dbg !87
  %55 = load i32, ptr %2, align 4, !dbg !88, !tbaa !54
  %56 = sext i32 %55 to i64, !dbg !89
  %57 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %56, !dbg !89
  %58 = load i32, ptr %57, align 4, !dbg !89, !tbaa !54
  %59 = load i32, ptr %4, align 4, !dbg !90, !tbaa !54
  %60 = sext i32 %59 to i64, !dbg !91
  %61 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %60, !dbg !91
  %62 = load i32, ptr %61, align 4, !dbg !91, !tbaa !54
  %63 = call i32 @llvm.sadd.sat.i32(i32 %58, i32 %62), !dbg !92
  %64 = load i32, ptr %2, align 4, !dbg !93, !tbaa !54
  %65 = sext i32 %64 to i64, !dbg !94
  %66 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %65, !dbg !94
  %67 = load i32, ptr %66, align 4, !dbg !94, !tbaa !54
  %68 = load i32, ptr %4, align 4, !dbg !95, !tbaa !54
  %69 = sext i32 %68 to i64, !dbg !96
  %70 = getelementptr inbounds [7 x i32], ptr @s32, i64 0, i64 %69, !dbg !96
  %71 = load i32, ptr %70, align 4, !dbg !96, !tbaa !54
  %72 = call i32 @llvm.ssub.sat.i32(i32 %67, i32 %71), !dbg !97
  %73 = load i32, ptr %2, align 4, !dbg !98, !tbaa !54
  %74 = sext i32 %73 to i64, !dbg !99
  %75 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %74, !dbg !99
  %76 = load i64, ptr %75, align 8, !dbg !99, !tbaa !100
  %77 = load i32, ptr %4, align 4, !dbg !102, !tbaa !54
  %78 = sext i32 %77 to i64, !dbg !103
  %79 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %78, !dbg !103
  %80 = load i64, ptr %79, align 8, !dbg !103, !tbaa !100
  %81 = call i64 @llvm.uadd.sat.i64(i64 %76, i64 %80), !dbg !104
  %82 = load i32, ptr %2, align 4, !dbg !105, !tbaa !54
  %83 = sext i32 %82 to i64, !dbg !106
  %84 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %83, !dbg !106
  %85 = load i64, ptr %84, align 8, !dbg !106, !tbaa !100
  %86 = load i32, ptr %4, align 4, !dbg !107, !tbaa !54
  %87 = sext i32 %86 to i64, !dbg !108
  %88 = getelementptr inbounds [7 x i64], ptr @u64, i64 0, i64 %87, !dbg !108
  %89 = load i64, ptr %88, align 8, !dbg !108, !tbaa !100
  %90 = call i64 @llvm.usub.sat.i64(i64 %85, i64 %89), !dbg !109
  %91 = load i32, ptr %2, align 4, !dbg !110, !tbaa !54
  %92 = sext i32 %91 to i64, !dbg !111
  %93 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %92, !dbg !111
  %94 = load i16, ptr %93, align 2, !dbg !111, !tbaa !112
  %95 = load i32, ptr %4, align 4, !dbg !114, !tbaa !54
  %96 = sext i32 %95 to i64, !dbg !115
  %97 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %96, !dbg !115
  %98 = load i16, ptr %97, align 2, !dbg !115, !tbaa !112
  %99 = call i16 @llvm.sadd.sat.i16(i16 %94, i16 %98), !dbg !116
  %100 = sext i16 %99 to i32, !dbg !116
  %101 = load i32, ptr %2, align 4, !dbg !117, !tbaa !54
  %102 = sext i32 %101 to i64, !dbg !118
  %103 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %102, !dbg !118
  %104 = load i16, ptr %103, align 2, !dbg !118, !tbaa !112
  %105 = load i32, ptr %4, align 4, !dbg !119, !tbaa !54
  %106 = sext i32 %105 to i64, !dbg !120
  %107 = getelementptr inbounds [7 x i16], ptr @s16, i64 0, i64 %106, !dbg !120
  %108 = load i16, ptr %107, align 2, !dbg !120, !tbaa !112
  %109 = call i16 @llvm.ssub.sat.i16(i16 %104, i16 %108), !dbg !121
  %110 = sext i16 %109 to i32, !dbg !121
  %111 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %24, i32 noundef %34, i32 noundef %44, i32 noundef %54, i32 noundef %63, i32 noundef %72, i64 noundef %81, i64 noundef %90, i32 noundef %100, i32 noundef %110), !dbg !122
  br label %112, !dbg !123

112:                                              ; preds = %14
  %113 = load i32, ptr %4, align 4, !dbg !124, !tbaa !54
  %114 = add nsw i32 %113, 1, !dbg !125
  store i32 %114, ptr %4, align 4, !dbg !126, !tbaa !54
  br label %10, !dbg !66, !llvm.loop !127

115:                                              ; preds = %13
  br label %116, !dbg !131

116:                                              ; preds = %115
  %117 = load i32, ptr %2, align 4, !dbg !132, !tbaa !54
  %118 = add nsw i32 %117, 1, !dbg !133
  store i32 %118, ptr %2, align 4, !dbg !134, !tbaa !54
  br label %5, !dbg !58, !llvm.loop !135

119:                                              ; preds = %8
  ret i32 0, !dbg !138
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !139 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.sadd.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ssub.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.uadd.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.usub.sat.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.sadd.sat.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.sadd.sat.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ssub.sat.i16(i16, i16) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!31, !32, !33, !34, !35}
!llvm.ident = !{!36}
!llvm.errno.tbaa = !{!37}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/saturating.c", directory: ".", checksumkind: CSK_MD5, checksum: "2c6ec739934f689a11b105f36dbfad9e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 280, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 35)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "s8", scope: !9, file: !2, line: 3, type: !29, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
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
!36 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!37 = !{!38, !39, i64 0}
!38 = !{!"__libc_errno", !39, i64 0}
!39 = !{!"int", !40, i64 0}
!40 = !{!"omnipotent char", !41, i64 0}
!41 = !{!"Simple C/C++ TBAA"}
!42 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !43, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !45, keyInstructions: true)
!43 = !DISubroutineType(types: !44)
!44 = !{!20}
!45 = !{!46, !48}
!46 = !DILocalVariable(name: "i", scope: !47, file: !2, line: 9, type: !20)
!47 = distinct !DILexicalBlock(scope: !42, file: !2, line: 9, column: 3)
!48 = !DILocalVariable(name: "j", scope: !49, file: !2, line: 10, type: !20)
!49 = distinct !DILexicalBlock(scope: !50, file: !2, line: 10, column: 5)
!50 = distinct !DILexicalBlock(scope: !47, file: !2, line: 9, column: 3)
!51 = !DILocation(line: 9, column: 8, scope: !47)
!52 = !DILocation(line: 9, column: 12, scope: !47)
!53 = !DILocation(line: 9, column: 12, scope: !47, atomGroup: 1, atomRank: 1)
!54 = !{!39, !39, i64 0}
!55 = !DILocation(line: 9, column: 19, scope: !50)
!56 = !DILocation(line: 9, column: 21, scope: !50, atomGroup: 2, atomRank: 1)
!57 = !DILocation(line: 9, column: 3, scope: !47, atomGroup: 3, atomRank: 1)
!58 = !DILocation(line: 9, column: 3, scope: !50)
!59 = !DILocation(line: 10, column: 10, scope: !49)
!60 = !DILocation(line: 10, column: 14, scope: !49)
!61 = !DILocation(line: 10, column: 14, scope: !49, atomGroup: 4, atomRank: 1)
!62 = !DILocation(line: 10, column: 21, scope: !63)
!63 = distinct !DILexicalBlock(scope: !49, file: !2, line: 10, column: 5)
!64 = !DILocation(line: 10, column: 23, scope: !63, atomGroup: 5, atomRank: 1)
!65 = !DILocation(line: 10, column: 5, scope: !49, atomGroup: 6, atomRank: 1)
!66 = !DILocation(line: 10, column: 5, scope: !63)
!67 = !DILocation(line: 12, column: 47, scope: !63)
!68 = !DILocation(line: 12, column: 44, scope: !63)
!69 = !{!40, !40, i64 0}
!70 = !DILocation(line: 12, column: 54, scope: !63)
!71 = !DILocation(line: 12, column: 51, scope: !63)
!72 = !DILocation(line: 12, column: 14, scope: !63)
!73 = !DILocation(line: 12, column: 92, scope: !63)
!74 = !DILocation(line: 12, column: 89, scope: !63)
!75 = !DILocation(line: 12, column: 99, scope: !63)
!76 = !DILocation(line: 12, column: 96, scope: !63)
!77 = !DILocation(line: 12, column: 59, scope: !63)
!78 = !DILocation(line: 13, column: 47, scope: !63)
!79 = !DILocation(line: 13, column: 44, scope: !63)
!80 = !DILocation(line: 13, column: 54, scope: !63)
!81 = !DILocation(line: 13, column: 51, scope: !63)
!82 = !DILocation(line: 13, column: 14, scope: !63)
!83 = !DILocation(line: 13, column: 92, scope: !63)
!84 = !DILocation(line: 13, column: 89, scope: !63)
!85 = !DILocation(line: 13, column: 99, scope: !63)
!86 = !DILocation(line: 13, column: 96, scope: !63)
!87 = !DILocation(line: 13, column: 59, scope: !63)
!88 = !DILocation(line: 14, column: 48, scope: !63)
!89 = !DILocation(line: 14, column: 44, scope: !63)
!90 = !DILocation(line: 14, column: 56, scope: !63)
!91 = !DILocation(line: 14, column: 52, scope: !63)
!92 = !DILocation(line: 14, column: 14, scope: !63)
!93 = !DILocation(line: 14, column: 95, scope: !63)
!94 = !DILocation(line: 14, column: 91, scope: !63)
!95 = !DILocation(line: 14, column: 103, scope: !63)
!96 = !DILocation(line: 14, column: 99, scope: !63)
!97 = !DILocation(line: 14, column: 61, scope: !63)
!98 = !DILocation(line: 15, column: 48, scope: !63)
!99 = !DILocation(line: 15, column: 44, scope: !63)
!100 = !{!101, !101, i64 0}
!101 = !{!"long long", !40, i64 0}
!102 = !DILocation(line: 15, column: 56, scope: !63)
!103 = !DILocation(line: 15, column: 52, scope: !63)
!104 = !DILocation(line: 15, column: 14, scope: !63)
!105 = !DILocation(line: 15, column: 95, scope: !63)
!106 = !DILocation(line: 15, column: 91, scope: !63)
!107 = !DILocation(line: 15, column: 103, scope: !63)
!108 = !DILocation(line: 15, column: 99, scope: !63)
!109 = !DILocation(line: 15, column: 61, scope: !63)
!110 = !DILocation(line: 16, column: 48, scope: !63)
!111 = !DILocation(line: 16, column: 44, scope: !63)
!112 = !{!113, !113, i64 0}
!113 = !{!"short", !40, i64 0}
!114 = !DILocation(line: 16, column: 56, scope: !63)
!115 = !DILocation(line: 16, column: 52, scope: !63)
!116 = !DILocation(line: 16, column: 14, scope: !63)
!117 = !DILocation(line: 16, column: 95, scope: !63)
!118 = !DILocation(line: 16, column: 91, scope: !63)
!119 = !DILocation(line: 16, column: 103, scope: !63)
!120 = !DILocation(line: 16, column: 99, scope: !63)
!121 = !DILocation(line: 16, column: 61, scope: !63)
!122 = !DILocation(line: 11, column: 7, scope: !63)
!123 = !DILocation(line: 11, column: 7, scope: !63, atomGroup: 8, atomRank: 1)
!124 = !DILocation(line: 10, column: 29, scope: !63)
!125 = !DILocation(line: 10, column: 29, scope: !63, atomGroup: 7, atomRank: 2)
!126 = !DILocation(line: 10, column: 29, scope: !63, atomGroup: 7, atomRank: 1)
!127 = distinct !{!127, !128, !129, !130}
!128 = !DILocation(line: 10, column: 5, scope: !49)
!129 = !DILocation(line: 16, column: 106, scope: !49)
!130 = !{!"llvm.loop.mustprogress"}
!131 = !DILocation(line: 16, column: 106, scope: !49, atomGroup: 10, atomRank: 1)
!132 = !DILocation(line: 9, column: 27, scope: !50)
!133 = !DILocation(line: 9, column: 27, scope: !50, atomGroup: 9, atomRank: 2)
!134 = !DILocation(line: 9, column: 27, scope: !50, atomGroup: 9, atomRank: 1)
!135 = distinct !{!135, !136, !137, !130}
!136 = !DILocation(line: 9, column: 3, scope: !47)
!137 = !DILocation(line: 16, column: 106, scope: !47)
!138 = !DILocation(line: 17, column: 3, scope: !42, atomGroup: 11, atomRank: 1)
!139 = !DISubprogram(name: "printf", scope: !140, file: !140, line: 370, type: !141, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!140 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!141 = !DISubroutineType(types: !142)
!142 = !{!20, !143, null}
!143 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !144)
!144 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !145, size: 64)
!145 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
