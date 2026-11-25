; @source: tests/e2e/src/libc/qsort_strings.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !62 {
  %1 = alloca i32, align 4
  %2 = alloca [9 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca [6 x ptr], align 16
  %5 = alloca i32, align 4
  %6 = alloca [32 x i8], align 16
  %7 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !66, !DIExpression(), !70)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.xs, i64 36, i1 false), !dbg !70
  %8 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 0, !dbg !71
  call void @qsort(ptr noundef %8, i64 noundef 9, i64 noundef 4, ptr noundef @cmp_int), !dbg !72
    #dbg_declare(ptr %3, !73, !DIExpression(), !75)
  store i32 0, ptr %3, align 4, !dbg !75
  br label %9, !dbg !76

9:                                                ; preds = %18, %0
  %10 = load i32, ptr %3, align 4, !dbg !77
  %11 = icmp slt i32 %10, 9, !dbg !79
  br i1 %11, label %12, label %21, !dbg !80

12:                                               ; preds = %9
  %13 = load i32, ptr %3, align 4, !dbg !81
  %14 = sext i32 %13 to i64, !dbg !82
  %15 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 %14, !dbg !82
  %16 = load i32, ptr %15, align 4, !dbg !82
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %16), !dbg !83
  br label %18, !dbg !83

18:                                               ; preds = %12
  %19 = load i32, ptr %3, align 4, !dbg !84
  %20 = add nsw i32 %19, 1, !dbg !84
  store i32 %20, ptr %3, align 4, !dbg !84
  br label %9, !dbg !85, !llvm.loop !86

21:                                               ; preds = %9
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !89
    #dbg_declare(ptr %4, !90, !DIExpression(), !92)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %4, ptr align 16 @__const.main.words, i64 48, i1 false), !dbg !92
  %23 = getelementptr inbounds [6 x ptr], ptr %4, i64 0, i64 0, !dbg !93
  call void @qsort(ptr noundef %23, i64 noundef 6, i64 noundef 8, ptr noundef @cmp_str), !dbg !94
    #dbg_declare(ptr %5, !95, !DIExpression(), !97)
  store i32 0, ptr %5, align 4, !dbg !97
  br label %24, !dbg !98

24:                                               ; preds = %33, %21
  %25 = load i32, ptr %5, align 4, !dbg !99
  %26 = icmp slt i32 %25, 6, !dbg !101
  br i1 %26, label %27, label %36, !dbg !102

27:                                               ; preds = %24
  %28 = load i32, ptr %5, align 4, !dbg !103
  %29 = sext i32 %28 to i64, !dbg !104
  %30 = getelementptr inbounds [6 x ptr], ptr %4, i64 0, i64 %29, !dbg !104
  %31 = load ptr, ptr %30, align 8, !dbg !104
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, ptr noundef %31), !dbg !105
  br label %33, !dbg !105

33:                                               ; preds = %27
  %34 = load i32, ptr %5, align 4, !dbg !106
  %35 = add nsw i32 %34, 1, !dbg !106
  store i32 %35, ptr %5, align 4, !dbg !106
  br label %24, !dbg !107, !llvm.loop !108

36:                                               ; preds = %24
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !110
    #dbg_declare(ptr %6, !111, !DIExpression(), !115)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %6, ptr align 16 @__const.main.s, i64 32, i1 false), !dbg !115
  %38 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !116
  %39 = call ptr @strcat(ptr noundef %38, ptr noundef @.str.9) #5, !dbg !117
    #dbg_declare(ptr %7, !118, !DIExpression(), !120)
  %40 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !121
  %41 = call ptr @strchr(ptr noundef %40, i32 noundef 119) #6, !dbg !122
  store ptr %41, ptr %7, align 8, !dbg !120
  %42 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !123
  %43 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !124
  %44 = call i64 @strlen(ptr noundef %43) #6, !dbg !125
  %45 = load ptr, ptr %7, align 8, !dbg !126
  %46 = getelementptr inbounds [32 x i8], ptr %6, i64 0, i64 0, !dbg !127
  %47 = ptrtoint ptr %45 to i64, !dbg !128
  %48 = ptrtoint ptr %46 to i64, !dbg !128
  %49 = sub i64 %47, %48, !dbg !128
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, ptr noundef %42, i64 noundef %44, i64 noundef %49, i32 noundef 1), !dbg !129
  ret i32 0, !dbg !130
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare void @qsort(ptr noundef, i64 noundef, i64 noundef, ptr noundef) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp_int(ptr noundef %0, ptr noundef %1) #0 !dbg !131 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !136, !DIExpression(), !137)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !138, !DIExpression(), !139)
    #dbg_declare(ptr %5, !140, !DIExpression(), !141)
  %7 = load ptr, ptr %3, align 8, !dbg !142
  %8 = load i32, ptr %7, align 4, !dbg !143
  store i32 %8, ptr %5, align 4, !dbg !141
    #dbg_declare(ptr %6, !144, !DIExpression(), !145)
  %9 = load ptr, ptr %4, align 8, !dbg !146
  %10 = load i32, ptr %9, align 4, !dbg !147
  store i32 %10, ptr %6, align 4, !dbg !145
  %11 = load i32, ptr %5, align 4, !dbg !148
  %12 = load i32, ptr %6, align 4, !dbg !149
  %13 = icmp sgt i32 %11, %12, !dbg !150
  %14 = zext i1 %13 to i32, !dbg !150
  %15 = load i32, ptr %5, align 4, !dbg !151
  %16 = load i32, ptr %6, align 4, !dbg !152
  %17 = icmp slt i32 %15, %16, !dbg !153
  %18 = zext i1 %17 to i32, !dbg !153
  %19 = sub nsw i32 %14, %18, !dbg !154
  ret i32 %19, !dbg !155
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp_str(ptr noundef %0, ptr noundef %1) #0 !dbg !156 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !157, !DIExpression(), !158)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !159, !DIExpression(), !160)
  %5 = load ptr, ptr %3, align 8, !dbg !161
  %6 = load ptr, ptr %5, align 8, !dbg !162
  %7 = load ptr, ptr %4, align 8, !dbg !163
  %8 = load ptr, ptr %7, align 8, !dbg !164
  %9 = call i32 @strcmp(ptr noundef %6, ptr noundef %8) #6, !dbg !165
  ret i32 %9, !dbg !166
}

; Function Attrs: nounwind
declare ptr @strcat(ptr noundef, ptr noundef) #3

; Function Attrs: nounwind willreturn memory(read)
declare ptr @strchr(ptr noundef, i32 noundef) #4

; Function Attrs: nounwind willreturn memory(read)
declare i64 @strlen(ptr noundef) #4

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!45}
!llvm.module.flags = !{!55, !56, !57, !58, !59, !60}
!llvm.ident = !{!61}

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
!45 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !46, globals: !54, splitDebugInlining: false, nameTableKind: None)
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
!60 = !{i32 7, !"frame-pointer", i32 2}
!61 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!62 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 6, type: !63, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !45, retainedNodes: !65)
!63 = !DISubroutineType(types: !64)
!64 = !{!49}
!65 = !{}
!66 = !DILocalVariable(name: "xs", scope: !62, file: !2, line: 7, type: !67)
!67 = !DICompositeType(tag: DW_TAG_array_type, baseType: !49, size: 288, elements: !68)
!68 = !{!69}
!69 = !DISubrange(count: 9)
!70 = !DILocation(line: 7, column: 7, scope: !62)
!71 = !DILocation(line: 8, column: 9, scope: !62)
!72 = !DILocation(line: 8, column: 3, scope: !62)
!73 = !DILocalVariable(name: "i", scope: !74, file: !2, line: 9, type: !49)
!74 = distinct !DILexicalBlock(scope: !62, file: !2, line: 9, column: 3)
!75 = !DILocation(line: 9, column: 12, scope: !74)
!76 = !DILocation(line: 9, column: 8, scope: !74)
!77 = !DILocation(line: 9, column: 19, scope: !78)
!78 = distinct !DILexicalBlock(scope: !74, file: !2, line: 9, column: 3)
!79 = !DILocation(line: 9, column: 21, scope: !78)
!80 = !DILocation(line: 9, column: 3, scope: !74)
!81 = !DILocation(line: 9, column: 48, scope: !78)
!82 = !DILocation(line: 9, column: 45, scope: !78)
!83 = !DILocation(line: 9, column: 31, scope: !78)
!84 = !DILocation(line: 9, column: 27, scope: !78)
!85 = !DILocation(line: 9, column: 3, scope: !78)
!86 = distinct !{!86, !80, !87, !88}
!87 = !DILocation(line: 9, column: 50, scope: !74)
!88 = !{!"llvm.loop.mustprogress"}
!89 = !DILocation(line: 10, column: 3, scope: !62)
!90 = !DILocalVariable(name: "words", scope: !62, file: !2, line: 11, type: !91)
!91 = !DICompositeType(tag: DW_TAG_array_type, baseType: !52, size: 384, elements: !20)
!92 = !DILocation(line: 11, column: 15, scope: !62)
!93 = !DILocation(line: 12, column: 9, scope: !62)
!94 = !DILocation(line: 12, column: 3, scope: !62)
!95 = !DILocalVariable(name: "i", scope: !96, file: !2, line: 13, type: !49)
!96 = distinct !DILexicalBlock(scope: !62, file: !2, line: 13, column: 3)
!97 = !DILocation(line: 13, column: 12, scope: !96)
!98 = !DILocation(line: 13, column: 8, scope: !96)
!99 = !DILocation(line: 13, column: 19, scope: !100)
!100 = distinct !DILexicalBlock(scope: !96, file: !2, line: 13, column: 3)
!101 = !DILocation(line: 13, column: 21, scope: !100)
!102 = !DILocation(line: 13, column: 3, scope: !96)
!103 = !DILocation(line: 13, column: 51, scope: !100)
!104 = !DILocation(line: 13, column: 45, scope: !100)
!105 = !DILocation(line: 13, column: 31, scope: !100)
!106 = !DILocation(line: 13, column: 27, scope: !100)
!107 = !DILocation(line: 13, column: 3, scope: !100)
!108 = distinct !{!108, !102, !109, !88}
!109 = !DILocation(line: 13, column: 53, scope: !96)
!110 = !DILocation(line: 14, column: 3, scope: !62)
!111 = !DILocalVariable(name: "s", scope: !62, file: !2, line: 15, type: !112)
!112 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 256, elements: !113)
!113 = !{!114}
!114 = !DISubrange(count: 32)
!115 = !DILocation(line: 15, column: 8, scope: !62)
!116 = !DILocation(line: 16, column: 10, scope: !62)
!117 = !DILocation(line: 16, column: 3, scope: !62)
!118 = !DILocalVariable(name: "p", scope: !62, file: !2, line: 17, type: !119)
!119 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!120 = !DILocation(line: 17, column: 9, scope: !62)
!121 = !DILocation(line: 17, column: 20, scope: !62)
!122 = !DILocation(line: 17, column: 13, scope: !62)
!123 = !DILocation(line: 18, column: 29, scope: !62)
!124 = !DILocation(line: 18, column: 39, scope: !62)
!125 = !DILocation(line: 18, column: 32, scope: !62)
!126 = !DILocation(line: 18, column: 43, scope: !62)
!127 = !DILocation(line: 18, column: 47, scope: !62)
!128 = !DILocation(line: 18, column: 45, scope: !62)
!129 = !DILocation(line: 18, column: 3, scope: !62)
!130 = !DILocation(line: 19, column: 3, scope: !62)
!131 = distinct !DISubprogram(name: "cmp_int", scope: !2, file: !2, line: 4, type: !132, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !45, retainedNodes: !65)
!132 = !DISubroutineType(types: !133)
!133 = !{!49, !134, !134}
!134 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !135, size: 64)
!135 = !DIDerivedType(tag: DW_TAG_const_type, baseType: null)
!136 = !DILocalVariable(name: "a", arg: 1, scope: !131, file: !2, line: 4, type: !134)
!137 = !DILocation(line: 4, column: 32, scope: !131)
!138 = !DILocalVariable(name: "b", arg: 2, scope: !131, file: !2, line: 4, type: !134)
!139 = !DILocation(line: 4, column: 47, scope: !131)
!140 = !DILocalVariable(name: "x", scope: !131, file: !2, line: 4, type: !49)
!141 = !DILocation(line: 4, column: 56, scope: !131)
!142 = !DILocation(line: 4, column: 74, scope: !131)
!143 = !DILocation(line: 4, column: 60, scope: !131)
!144 = !DILocalVariable(name: "y", scope: !131, file: !2, line: 4, type: !49)
!145 = !DILocation(line: 4, column: 77, scope: !131)
!146 = !DILocation(line: 4, column: 95, scope: !131)
!147 = !DILocation(line: 4, column: 81, scope: !131)
!148 = !DILocation(line: 4, column: 106, scope: !131)
!149 = !DILocation(line: 4, column: 110, scope: !131)
!150 = !DILocation(line: 4, column: 108, scope: !131)
!151 = !DILocation(line: 4, column: 116, scope: !131)
!152 = !DILocation(line: 4, column: 120, scope: !131)
!153 = !DILocation(line: 4, column: 118, scope: !131)
!154 = !DILocation(line: 4, column: 113, scope: !131)
!155 = !DILocation(line: 4, column: 98, scope: !131)
!156 = distinct !DISubprogram(name: "cmp_str", scope: !2, file: !2, line: 5, type: !132, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !45, retainedNodes: !65)
!157 = !DILocalVariable(name: "a", arg: 1, scope: !156, file: !2, line: 5, type: !134)
!158 = !DILocation(line: 5, column: 32, scope: !156)
!159 = !DILocalVariable(name: "b", arg: 2, scope: !156, file: !2, line: 5, type: !134)
!160 = !DILocation(line: 5, column: 47, scope: !156)
!161 = !DILocation(line: 5, column: 88, scope: !156)
!162 = !DILocation(line: 5, column: 66, scope: !156)
!163 = !DILocation(line: 5, column: 113, scope: !156)
!164 = !DILocation(line: 5, column: 91, scope: !156)
!165 = !DILocation(line: 5, column: 59, scope: !156)
!166 = !DILocation(line: 5, column: 52, scope: !156)
