; @source: tests/e2e/src/libc/qsort_strings.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/libc/qsort_strings.c'
source_filename = "tests/e2e/src/libc/qsort_strings.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.xs = private unnamed_addr constant [9 x i32] [i32 42, i32 -7, i32 19, i32 0, i32 1000, i32 3, i32 3, i32 -100, i32 55], align 16
@.str = private unnamed_addr constant [4 x i8] c"%d \00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [5 x i8] c"pear\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [6 x i8] c"apple\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [4 x i8] c"fig\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [7 x i8] c"banana\00", align 1, !dbg !24
@.str.6 = private unnamed_addr constant [7 x i8] c"cherry\00", align 1, !dbg !29
@.str.7 = private unnamed_addr constant [5 x i8] c"date\00", align 1, !dbg !31
@__const.main.words = private unnamed_addr constant [6 x ptr] [ptr @.str.2, ptr @.str.3, ptr @.str.4, ptr @.str.5, ptr @.str.6, ptr @.str.7], align 16
@.str.8 = private unnamed_addr constant [4 x i8] c"%s \00", align 1, !dbg !33
@__const.main.s = private unnamed_addr constant [32 x i8] c"hello\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00", align 16
@.str.9 = private unnamed_addr constant [8 x i8] c", world\00", align 1, !dbg !35
@.str.10 = private unnamed_addr constant [15 x i8] c"%s %zu %ld %d\0A\00", align 1, !dbg !40

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !66 {
  %1 = alloca i32, align 4
  %2 = alloca [9 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca [6 x ptr], align 16
  %5 = alloca i32, align 4
  %6 = alloca [32 x i8], align 16
  %7 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !86
    #dbg_declare(ptr %2, !70, !DIExpression(), !87)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.xs, i64 36, i1 false), !dbg !88
  %8 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 0, !dbg !89
  call void @qsort(ptr noundef %8, i64 noundef 9, i64 noundef 4, ptr noundef @cmp_int), !dbg !90
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !91
    #dbg_declare(ptr %3, !74, !DIExpression(), !92)
  store i32 0, ptr %3, align 4, !dbg !93, !tbaa !94
  br label %9, !dbg !91

9:                                                ; preds = %19, %0
  %10 = load i32, ptr %3, align 4, !dbg !95, !tbaa !94
  %11 = icmp slt i32 %10, 9, !dbg !97
  br i1 %11, label %13, label %12, !dbg !98

12:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !99
  br label %22

13:                                               ; preds = %9
  %14 = load i32, ptr %3, align 4, !dbg !100, !tbaa !94
  %15 = sext i32 %14 to i64, !dbg !101
  %16 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 %15, !dbg !101
  %17 = load i32, ptr %16, align 4, !dbg !101, !tbaa !94
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %17), !dbg !102
  br label %19, !dbg !103

19:                                               ; preds = %13
  %20 = load i32, ptr %3, align 4, !dbg !104, !tbaa !94
  %21 = add nsw i32 %20, 1, !dbg !105
  store i32 %21, ptr %3, align 4, !dbg !106, !tbaa !94
  br label %9, !dbg !99, !llvm.loop !107

22:                                               ; preds = %12
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !111
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !112
    #dbg_declare(ptr %4, !76, !DIExpression(), !113)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %4, ptr align 16 @__const.main.words, i64 48, i1 false), !dbg !114
  %24 = getelementptr inbounds [6 x ptr], ptr %4, i64 0, i64 0, !dbg !115
  call void @qsort(ptr noundef %24, i64 noundef 6, i64 noundef 8, ptr noundef @cmp_str), !dbg !116
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !117
    #dbg_declare(ptr %5, !78, !DIExpression(), !118)
  store i32 0, ptr %5, align 4, !dbg !119, !tbaa !94
  br label %25, !dbg !117

25:                                               ; preds = %35, %22
  %26 = load i32, ptr %5, align 4, !dbg !120, !tbaa !94
  %27 = icmp slt i32 %26, 6, !dbg !122
  br i1 %27, label %29, label %28, !dbg !123

28:                                               ; preds = %25
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !124
  br label %38

29:                                               ; preds = %25
  %30 = load i32, ptr %5, align 4, !dbg !125, !tbaa !94
  %31 = sext i32 %30 to i64, !dbg !126
  %32 = getelementptr inbounds [6 x ptr], ptr %4, i64 0, i64 %31, !dbg !126
  %33 = load ptr, ptr %32, align 8, !dbg !126, !tbaa !127
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, ptr noundef %33), !dbg !130
  br label %35, !dbg !131

35:                                               ; preds = %29
  %36 = load i32, ptr %5, align 4, !dbg !132, !tbaa !94
  %37 = add nsw i32 %36, 1, !dbg !133
  store i32 %37, ptr %5, align 4, !dbg !134, !tbaa !94
  br label %25, !dbg !124, !llvm.loop !135

38:                                               ; preds = %28
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !138
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !139
    #dbg_declare(ptr %6, !80, !DIExpression(), !140)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %6, ptr align 16 @__const.main.s, i64 32, i1 false), !dbg !141
  %40 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !142
  %41 = call ptr @strcat(ptr noundef %40, ptr noundef @.str.9) #5, !dbg !143
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !144
    #dbg_declare(ptr %7, !84, !DIExpression(), !145)
  %42 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !146
  %43 = call ptr @strchr(ptr noundef %42, i32 noundef 119) #6, !dbg !147
  store ptr %43, ptr %7, align 8, !dbg !148, !tbaa !127
  %44 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !149
  %45 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !150
  %46 = call i64 @strlen(ptr noundef %45) #6, !dbg !151
  %47 = load ptr, ptr %7, align 8, !dbg !152, !tbaa !127
  %48 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !153
  %49 = ptrtoint ptr %47 to i64, !dbg !154
  %50 = ptrtoint ptr %48 to i64, !dbg !154
  %51 = sub i64 %49, %50, !dbg !154
  %52 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, ptr noundef %44, i64 noundef %46, i64 noundef %51, i32 noundef 1), !dbg !155
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !156
  ret i32 0, !dbg !157
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !158 void @qsort(ptr noundef, i64 noundef, i64 noundef, ptr noundef) #2

; Function Attrs: nounwind uwtable
define internal i32 @cmp_int(ptr noundef %0, ptr noundef %1) #0 !dbg !172 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !178
    #dbg_declare(ptr %3, !174, !DIExpression(), !179)
  store ptr %1, ptr %4, align 8, !tbaa !178
    #dbg_declare(ptr %4, !175, !DIExpression(), !180)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !181
    #dbg_declare(ptr %5, !176, !DIExpression(), !182)
  %7 = load ptr, ptr %3, align 8, !dbg !183, !tbaa !178
  %8 = load i32, ptr %7, align 4, !dbg !184, !tbaa !94
  store i32 %8, ptr %5, align 4, !dbg !185, !tbaa !94
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !181
    #dbg_declare(ptr %6, !177, !DIExpression(), !186)
  %9 = load ptr, ptr %4, align 8, !dbg !187, !tbaa !178
  %10 = load i32, ptr %9, align 4, !dbg !188, !tbaa !94
  store i32 %10, ptr %6, align 4, !dbg !189, !tbaa !94
  %11 = load i32, ptr %5, align 4, !dbg !190, !tbaa !94
  %12 = load i32, ptr %6, align 4, !dbg !191, !tbaa !94
  %13 = icmp sgt i32 %11, %12, !dbg !192
  %14 = zext i1 %13 to i32, !dbg !192
  %15 = load i32, ptr %5, align 4, !dbg !193, !tbaa !94
  %16 = load i32, ptr %6, align 4, !dbg !194, !tbaa !94
  %17 = icmp slt i32 %15, %16, !dbg !195
  %18 = zext i1 %17 to i32, !dbg !195
  %19 = sub nsw i32 %14, %18, !dbg !196
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !197
  ret i32 %19, !dbg !198
}

declare !dbg !199 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @cmp_str(ptr noundef %0, ptr noundef %1) #0 !dbg !204 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !178
    #dbg_declare(ptr %3, !206, !DIExpression(), !208)
  store ptr %1, ptr %4, align 8, !tbaa !178
    #dbg_declare(ptr %4, !207, !DIExpression(), !209)
  %5 = load ptr, ptr %3, align 8, !dbg !210, !tbaa !178
  %6 = load ptr, ptr %5, align 8, !dbg !211, !tbaa !127
  %7 = load ptr, ptr %4, align 8, !dbg !212, !tbaa !178
  %8 = load ptr, ptr %7, align 8, !dbg !213, !tbaa !127
  %9 = call i32 @strcmp(ptr noundef %6, ptr noundef %8) #6, !dbg !214
  ret i32 %9, !dbg !215
}

; Function Attrs: nounwind
declare !dbg !216 ptr @strcat(ptr noundef, ptr noundef) #3

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !221 ptr @strchr(ptr noundef, i32 noundef) #4

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !224 i64 @strlen(ptr noundef) #4

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !227 i32 @strcmp(ptr noundef, ptr noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!45}
!llvm.module.flags = !{!55, !56, !57, !58, !59}
!llvm.ident = !{!60}
!llvm.errno.tbaa = !{!61}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/libc/qsort_strings.c", directory: ".", checksumkind: CSK_MD5, checksum: "06da8122421a878df69b95c3ef0bee8b")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 2)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 5)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 6)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 7)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !26, isLocal: true, isDefinition: true)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !14, isLocal: true, isDefinition: true)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !3, isLocal: true, isDefinition: true)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !37, isLocal: true, isDefinition: true)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !38)
!38 = !{!39}
!39 = !DISubrange(count: 8)
!40 = !DIGlobalVariableExpression(var: !41, expr: !DIExpression())
!41 = distinct !DIGlobalVariable(scope: null, file: !2, line: 18, type: !42, isLocal: true, isDefinition: true)
!42 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !43)
!43 = !{!44}
!44 = !DISubrange(count: 15)
!45 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !46, globals: !54, splitDebugInlining: false, nameTableKind: None)
!46 = !{!47, !50}
!47 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !48, size: 64)
!48 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !49)
!49 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !51, size: 64)
!51 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !52)
!52 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !53, size: 64)
!53 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!54 = !{!0, !7, !12, !17, !22, !24, !29, !31, !33, !35, !40}
!55 = !{i32 7, !"Dwarf Version", i32 5}
!56 = !{i32 2, !"Debug Info Version", i32 3}
!57 = !{i32 8, !"PIC Level", i32 2}
!58 = !{i32 7, !"PIE Level", i32 2}
!59 = !{i32 7, !"uwtable", i32 2}
!60 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!61 = !{!62, !63, i64 0}
!62 = !{!"__libc_errno", !63, i64 0}
!63 = !{!"int", !64, i64 0}
!64 = !{!"omnipotent char", !65, i64 0}
!65 = !{!"Simple C/C++ TBAA"}
!66 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 6, type: !67, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !45, retainedNodes: !69, keyInstructions: true)
!67 = !DISubroutineType(types: !68)
!68 = !{!49}
!69 = !{!70, !74, !76, !78, !80, !84}
!70 = !DILocalVariable(name: "xs", scope: !66, file: !2, line: 7, type: !71)
!71 = !DICompositeType(tag: DW_TAG_array_type, baseType: !49, size: 288, elements: !72)
!72 = !{!73}
!73 = !DISubrange(count: 9)
!74 = !DILocalVariable(name: "i", scope: !75, file: !2, line: 9, type: !49)
!75 = distinct !DILexicalBlock(scope: !66, file: !2, line: 9, column: 3)
!76 = !DILocalVariable(name: "words", scope: !66, file: !2, line: 11, type: !77)
!77 = !DICompositeType(tag: DW_TAG_array_type, baseType: !52, size: 384, elements: !20)
!78 = !DILocalVariable(name: "i", scope: !79, file: !2, line: 13, type: !49)
!79 = distinct !DILexicalBlock(scope: !66, file: !2, line: 13, column: 3)
!80 = !DILocalVariable(name: "s", scope: !66, file: !2, line: 15, type: !81)
!81 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 256, elements: !82)
!82 = !{!83}
!83 = !DISubrange(count: 32)
!84 = !DILocalVariable(name: "p", scope: !66, file: !2, line: 17, type: !85)
!85 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!86 = !DILocation(line: 7, column: 3, scope: !66)
!87 = !DILocation(line: 7, column: 7, scope: !66)
!88 = !DILocation(line: 7, column: 7, scope: !66, atomGroup: 1, atomRank: 1)
!89 = !DILocation(line: 8, column: 9, scope: !66)
!90 = !DILocation(line: 8, column: 3, scope: !66)
!91 = !DILocation(line: 9, column: 8, scope: !75)
!92 = !DILocation(line: 9, column: 12, scope: !75)
!93 = !DILocation(line: 9, column: 12, scope: !75, atomGroup: 2, atomRank: 1)
!94 = !{!63, !63, i64 0}
!95 = !DILocation(line: 9, column: 19, scope: !96)
!96 = distinct !DILexicalBlock(scope: !75, file: !2, line: 9, column: 3)
!97 = !DILocation(line: 9, column: 21, scope: !96, atomGroup: 3, atomRank: 1)
!98 = !DILocation(line: 9, column: 3, scope: !75, atomGroup: 4, atomRank: 1)
!99 = !DILocation(line: 9, column: 3, scope: !96)
!100 = !DILocation(line: 9, column: 48, scope: !96)
!101 = !DILocation(line: 9, column: 45, scope: !96)
!102 = !DILocation(line: 9, column: 31, scope: !96)
!103 = !DILocation(line: 9, column: 31, scope: !96, atomGroup: 6, atomRank: 1)
!104 = !DILocation(line: 9, column: 27, scope: !96)
!105 = !DILocation(line: 9, column: 27, scope: !96, atomGroup: 5, atomRank: 2)
!106 = !DILocation(line: 9, column: 27, scope: !96, atomGroup: 5, atomRank: 1)
!107 = distinct !{!107, !108, !109, !110}
!108 = !DILocation(line: 9, column: 3, scope: !75)
!109 = !DILocation(line: 9, column: 50, scope: !75)
!110 = !{!"llvm.loop.mustprogress"}
!111 = !DILocation(line: 10, column: 3, scope: !66)
!112 = !DILocation(line: 11, column: 3, scope: !66)
!113 = !DILocation(line: 11, column: 15, scope: !66)
!114 = !DILocation(line: 11, column: 15, scope: !66, atomGroup: 7, atomRank: 1)
!115 = !DILocation(line: 12, column: 9, scope: !66)
!116 = !DILocation(line: 12, column: 3, scope: !66)
!117 = !DILocation(line: 13, column: 8, scope: !79)
!118 = !DILocation(line: 13, column: 12, scope: !79)
!119 = !DILocation(line: 13, column: 12, scope: !79, atomGroup: 8, atomRank: 1)
!120 = !DILocation(line: 13, column: 19, scope: !121)
!121 = distinct !DILexicalBlock(scope: !79, file: !2, line: 13, column: 3)
!122 = !DILocation(line: 13, column: 21, scope: !121, atomGroup: 9, atomRank: 1)
!123 = !DILocation(line: 13, column: 3, scope: !79, atomGroup: 10, atomRank: 1)
!124 = !DILocation(line: 13, column: 3, scope: !121)
!125 = !DILocation(line: 13, column: 51, scope: !121)
!126 = !DILocation(line: 13, column: 45, scope: !121)
!127 = !{!128, !128, i64 0}
!128 = !{!"p1 omnipotent char", !129, i64 0}
!129 = !{!"any pointer", !64, i64 0}
!130 = !DILocation(line: 13, column: 31, scope: !121)
!131 = !DILocation(line: 13, column: 31, scope: !121, atomGroup: 12, atomRank: 1)
!132 = !DILocation(line: 13, column: 27, scope: !121)
!133 = !DILocation(line: 13, column: 27, scope: !121, atomGroup: 11, atomRank: 2)
!134 = !DILocation(line: 13, column: 27, scope: !121, atomGroup: 11, atomRank: 1)
!135 = distinct !{!135, !136, !137, !110}
!136 = !DILocation(line: 13, column: 3, scope: !79)
!137 = !DILocation(line: 13, column: 53, scope: !79)
!138 = !DILocation(line: 14, column: 3, scope: !66)
!139 = !DILocation(line: 15, column: 3, scope: !66)
!140 = !DILocation(line: 15, column: 8, scope: !66)
!141 = !DILocation(line: 15, column: 8, scope: !66, atomGroup: 13, atomRank: 1)
!142 = !DILocation(line: 16, column: 10, scope: !66)
!143 = !DILocation(line: 16, column: 3, scope: !66)
!144 = !DILocation(line: 17, column: 3, scope: !66)
!145 = !DILocation(line: 17, column: 9, scope: !66)
!146 = !DILocation(line: 17, column: 20, scope: !66)
!147 = !DILocation(line: 17, column: 13, scope: !66, atomGroup: 14, atomRank: 2)
!148 = !DILocation(line: 17, column: 9, scope: !66, atomGroup: 14, atomRank: 1)
!149 = !DILocation(line: 18, column: 29, scope: !66)
!150 = !DILocation(line: 18, column: 39, scope: !66)
!151 = !DILocation(line: 18, column: 32, scope: !66)
!152 = !DILocation(line: 18, column: 43, scope: !66)
!153 = !DILocation(line: 18, column: 47, scope: !66)
!154 = !DILocation(line: 18, column: 45, scope: !66)
!155 = !DILocation(line: 18, column: 3, scope: !66)
!156 = !DILocation(line: 20, column: 1, scope: !66)
!157 = !DILocation(line: 19, column: 3, scope: !66, atomGroup: 16, atomRank: 1)
!158 = !DISubprogram(name: "qsort", scope: !159, file: !159, line: 998, type: !160, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!159 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!160 = !DISubroutineType(types: !161)
!161 = !{null, !162, !163, !163, !166}
!162 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!163 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !164, line: 18, baseType: !165)
!164 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!165 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!166 = !DIDerivedType(tag: DW_TAG_typedef, name: "__compar_fn_t", file: !159, line: 970, baseType: !167)
!167 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !168, size: 64)
!168 = !DISubroutineType(types: !169)
!169 = !{!49, !170, !170}
!170 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !171, size: 64)
!171 = !DIDerivedType(tag: DW_TAG_const_type, baseType: null)
!172 = distinct !DISubprogram(name: "cmp_int", scope: !2, file: !2, line: 4, type: !168, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !45, retainedNodes: !173, keyInstructions: true)
!173 = !{!174, !175, !176, !177}
!174 = !DILocalVariable(name: "a", arg: 1, scope: !172, file: !2, line: 4, type: !170)
!175 = !DILocalVariable(name: "b", arg: 2, scope: !172, file: !2, line: 4, type: !170)
!176 = !DILocalVariable(name: "x", scope: !172, file: !2, line: 4, type: !49)
!177 = !DILocalVariable(name: "y", scope: !172, file: !2, line: 4, type: !49)
!178 = !{!129, !129, i64 0}
!179 = !DILocation(line: 4, column: 32, scope: !172)
!180 = !DILocation(line: 4, column: 47, scope: !172)
!181 = !DILocation(line: 4, column: 52, scope: !172)
!182 = !DILocation(line: 4, column: 56, scope: !172)
!183 = !DILocation(line: 4, column: 74, scope: !172)
!184 = !DILocation(line: 4, column: 60, scope: !172, atomGroup: 1, atomRank: 2)
!185 = !DILocation(line: 4, column: 56, scope: !172, atomGroup: 1, atomRank: 1)
!186 = !DILocation(line: 4, column: 77, scope: !172)
!187 = !DILocation(line: 4, column: 95, scope: !172)
!188 = !DILocation(line: 4, column: 81, scope: !172, atomGroup: 2, atomRank: 2)
!189 = !DILocation(line: 4, column: 77, scope: !172, atomGroup: 2, atomRank: 1)
!190 = !DILocation(line: 4, column: 106, scope: !172)
!191 = !DILocation(line: 4, column: 110, scope: !172)
!192 = !DILocation(line: 4, column: 108, scope: !172)
!193 = !DILocation(line: 4, column: 116, scope: !172)
!194 = !DILocation(line: 4, column: 120, scope: !172)
!195 = !DILocation(line: 4, column: 118, scope: !172)
!196 = !DILocation(line: 4, column: 113, scope: !172, atomGroup: 4, atomRank: 2)
!197 = !DILocation(line: 4, column: 124, scope: !172)
!198 = !DILocation(line: 4, column: 98, scope: !172, atomGroup: 4, atomRank: 1)
!199 = !DISubprogram(name: "printf", scope: !200, file: !200, line: 370, type: !201, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!200 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!201 = !DISubroutineType(types: !202)
!202 = !{!49, !203, null}
!203 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !52)
!204 = distinct !DISubprogram(name: "cmp_str", scope: !2, file: !2, line: 5, type: !168, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !45, retainedNodes: !205, keyInstructions: true)
!205 = !{!206, !207}
!206 = !DILocalVariable(name: "a", arg: 1, scope: !204, file: !2, line: 5, type: !170)
!207 = !DILocalVariable(name: "b", arg: 2, scope: !204, file: !2, line: 5, type: !170)
!208 = !DILocation(line: 5, column: 32, scope: !204)
!209 = !DILocation(line: 5, column: 47, scope: !204)
!210 = !DILocation(line: 5, column: 88, scope: !204)
!211 = !DILocation(line: 5, column: 66, scope: !204)
!212 = !DILocation(line: 5, column: 113, scope: !204)
!213 = !DILocation(line: 5, column: 91, scope: !204)
!214 = !DILocation(line: 5, column: 59, scope: !204, atomGroup: 1, atomRank: 2)
!215 = !DILocation(line: 5, column: 52, scope: !204, atomGroup: 1, atomRank: 1)
!216 = !DISubprogram(name: "strcat", scope: !217, file: !217, line: 164, type: !218, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!217 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!218 = !DISubroutineType(types: !219)
!219 = !{!85, !220, !203}
!220 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !85)
!221 = !DISubprogram(name: "strchr", scope: !217, file: !217, line: 261, type: !222, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!222 = !DISubroutineType(types: !223)
!223 = !{!85, !52, !49}
!224 = !DISubprogram(name: "strlen", scope: !217, file: !217, line: 439, type: !225, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!225 = !DISubroutineType(types: !226)
!226 = !{!165, !52}
!227 = !DISubprogram(name: "strcmp", scope: !217, file: !217, line: 171, type: !228, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!228 = !DISubroutineType(types: !229)
!229 = !{!49, !52, !52}
