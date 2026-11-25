; @source: tests/e2e/src/misc/hash_table.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/hash_table.c'
source_filename = "tests/e2e/src/misc/hash_table.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.entry = type { [16 x i8], i32, i32 }

@.str = private unnamed_addr constant [6 x i8] c"key%d\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"key13\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [11 x i8] c"%ld %d %d\0A\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [5 x i8] c"nope\00", align 1, !dbg !14
@table = internal global [64 x %struct.entry] zeroinitializer, align 16, !dbg !19

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !44 {
  %1 = alloca i32, align 4
  %2 = alloca [16 x i8], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !48, !DIExpression(), !49)
    #dbg_declare(ptr %3, !50, !DIExpression(), !52)
  store i32 0, ptr %3, align 4, !dbg !52
  br label %6, !dbg !53

6:                                                ; preds = %18, %0
  %7 = load i32, ptr %3, align 4, !dbg !54
  %8 = icmp slt i32 %7, 40, !dbg !56
  br i1 %8, label %9, label %21, !dbg !57

9:                                                ; preds = %6
  %10 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !58
  %11 = load i32, ptr %3, align 4, !dbg !60
  %12 = mul nsw i32 %11, 13, !dbg !61
  %13 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef %10, i64 noundef 16, ptr noundef @.str, i32 noundef %12) #4, !dbg !62
  %14 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !63
  %15 = load i32, ptr %3, align 4, !dbg !64
  %16 = load i32, ptr %3, align 4, !dbg !65
  %17 = mul nsw i32 %15, %16, !dbg !66
  call void @put(ptr noundef %14, i32 noundef %17), !dbg !67
  br label %18, !dbg !68

18:                                               ; preds = %9
  %19 = load i32, ptr %3, align 4, !dbg !69
  %20 = add nsw i32 %19, 1, !dbg !69
  store i32 %20, ptr %3, align 4, !dbg !69
  br label %6, !dbg !70, !llvm.loop !71

21:                                               ; preds = %6
  call void @put(ptr noundef @.str.1, i32 noundef -5), !dbg !74
    #dbg_declare(ptr %4, !75, !DIExpression(), !77)
  store i64 0, ptr %4, align 8, !dbg !77
    #dbg_declare(ptr %5, !78, !DIExpression(), !80)
  store i32 0, ptr %5, align 4, !dbg !80
  br label %22, !dbg !81

22:                                               ; preds = %35, %21
  %23 = load i32, ptr %5, align 4, !dbg !82
  %24 = icmp slt i32 %23, 60, !dbg !84
  br i1 %24, label %25, label %38, !dbg !85

25:                                               ; preds = %22
  %26 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !86
  %27 = load i32, ptr %5, align 4, !dbg !88
  %28 = mul nsw i32 %27, 13, !dbg !89
  %29 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef %26, i64 noundef 16, ptr noundef @.str, i32 noundef %28) #4, !dbg !90
  %30 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !91
  %31 = call i32 @get(ptr noundef %30), !dbg !92
  %32 = sext i32 %31 to i64, !dbg !92
  %33 = load i64, ptr %4, align 8, !dbg !93
  %34 = add nsw i64 %33, %32, !dbg !93
  store i64 %34, ptr %4, align 8, !dbg !93
  br label %35, !dbg !94

35:                                               ; preds = %25
  %36 = load i32, ptr %5, align 4, !dbg !95
  %37 = add nsw i32 %36, 1, !dbg !95
  store i32 %37, ptr %5, align 4, !dbg !95
  br label %22, !dbg !96, !llvm.loop !97

38:                                               ; preds = %22
  %39 = load i64, ptr %4, align 8, !dbg !99
  %40 = call i32 @get(ptr noundef @.str.1), !dbg !100
  %41 = call i32 @get(ptr noundef @.str.3), !dbg !101
  %42 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %39, i32 noundef %40, i32 noundef %41), !dbg !102
  ret i32 0, !dbg !103
}

; Function Attrs: nounwind
declare i32 @snprintf(ptr noundef, i64 noundef, ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal void @put(ptr noundef %0, i32 noundef %1) #0 !dbg !104 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !109, !DIExpression(), !110)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !111, !DIExpression(), !112)
    #dbg_declare(ptr %5, !113, !DIExpression(), !115)
  %6 = load ptr, ptr %3, align 8, !dbg !116
  %7 = call i32 @hash(ptr noundef %6), !dbg !117
  %8 = urem i32 %7, 64, !dbg !118
  store i32 %8, ptr %5, align 4, !dbg !115
  br label %9, !dbg !119

9:                                                ; preds = %27, %2
  %10 = load i32, ptr %5, align 4, !dbg !120
  %11 = zext i32 %10 to i64, !dbg !121
  %12 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %11, !dbg !121
  %13 = getelementptr inbounds nuw %struct.entry, ptr %12, i32 0, i32 2, !dbg !122
  %14 = load i32, ptr %13, align 4, !dbg !122
  %15 = icmp ne i32 %14, 0, !dbg !121
  br i1 %15, label %16, label %25, !dbg !123

16:                                               ; preds = %9
  %17 = load i32, ptr %5, align 4, !dbg !124
  %18 = zext i32 %17 to i64, !dbg !125
  %19 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %18, !dbg !125
  %20 = getelementptr inbounds nuw %struct.entry, ptr %19, i32 0, i32 0, !dbg !126
  %21 = getelementptr inbounds [16 x i8], ptr %20, i64 0, i64 0, !dbg !125
  %22 = load ptr, ptr %3, align 8, !dbg !127
  %23 = call i32 @strcmp(ptr noundef %21, ptr noundef %22) #5, !dbg !128
  %24 = icmp ne i32 %23, 0, !dbg !123
  br label %25

25:                                               ; preds = %16, %9
  %26 = phi i1 [ false, %9 ], [ %24, %16 ], !dbg !129
  br i1 %26, label %27, label %31, !dbg !119

27:                                               ; preds = %25
  %28 = load i32, ptr %5, align 4, !dbg !130
  %29 = add i32 %28, 1, !dbg !131
  %30 = urem i32 %29, 64, !dbg !132
  store i32 %30, ptr %5, align 4, !dbg !133
  br label %9, !dbg !119, !llvm.loop !134

31:                                               ; preds = %25
  %32 = load i32, ptr %5, align 4, !dbg !136
  %33 = zext i32 %32 to i64, !dbg !137
  %34 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %33, !dbg !137
  %35 = getelementptr inbounds nuw %struct.entry, ptr %34, i32 0, i32 0, !dbg !138
  %36 = getelementptr inbounds [16 x i8], ptr %35, i64 0, i64 0, !dbg !137
  %37 = load ptr, ptr %3, align 8, !dbg !139
  %38 = call ptr @strcpy(ptr noundef %36, ptr noundef %37) #4, !dbg !140
  %39 = load i32, ptr %4, align 4, !dbg !141
  %40 = load i32, ptr %5, align 4, !dbg !142
  %41 = zext i32 %40 to i64, !dbg !143
  %42 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %41, !dbg !143
  %43 = getelementptr inbounds nuw %struct.entry, ptr %42, i32 0, i32 1, !dbg !144
  store i32 %39, ptr %43, align 8, !dbg !145
  %44 = load i32, ptr %5, align 4, !dbg !146
  %45 = zext i32 %44 to i64, !dbg !147
  %46 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %45, !dbg !147
  %47 = getelementptr inbounds nuw %struct.entry, ptr %46, i32 0, i32 2, !dbg !148
  store i32 1, ptr %47, align 4, !dbg !149
  ret void, !dbg !150
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @get(ptr noundef %0) #0 !dbg !151 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !154, !DIExpression(), !155)
    #dbg_declare(ptr %4, !156, !DIExpression(), !157)
  %5 = load ptr, ptr %3, align 8, !dbg !158
  %6 = call i32 @hash(ptr noundef %5), !dbg !159
  %7 = urem i32 %6, 64, !dbg !160
  store i32 %7, ptr %4, align 4, !dbg !157
  br label %8, !dbg !161

8:                                                ; preds = %30, %1
  %9 = load i32, ptr %4, align 4, !dbg !162
  %10 = zext i32 %9 to i64, !dbg !163
  %11 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %10, !dbg !163
  %12 = getelementptr inbounds nuw %struct.entry, ptr %11, i32 0, i32 2, !dbg !164
  %13 = load i32, ptr %12, align 4, !dbg !164
  %14 = icmp ne i32 %13, 0, !dbg !161
  br i1 %14, label %15, label %34, !dbg !161

15:                                               ; preds = %8
  %16 = load i32, ptr %4, align 4, !dbg !165
  %17 = zext i32 %16 to i64, !dbg !168
  %18 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %17, !dbg !168
  %19 = getelementptr inbounds nuw %struct.entry, ptr %18, i32 0, i32 0, !dbg !169
  %20 = getelementptr inbounds [16 x i8], ptr %19, i64 0, i64 0, !dbg !168
  %21 = load ptr, ptr %3, align 8, !dbg !170
  %22 = call i32 @strcmp(ptr noundef %20, ptr noundef %21) #5, !dbg !171
  %23 = icmp ne i32 %22, 0, !dbg !171
  br i1 %23, label %30, label %24, !dbg !172

24:                                               ; preds = %15
  %25 = load i32, ptr %4, align 4, !dbg !173
  %26 = zext i32 %25 to i64, !dbg !174
  %27 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %26, !dbg !174
  %28 = getelementptr inbounds nuw %struct.entry, ptr %27, i32 0, i32 1, !dbg !175
  %29 = load i32, ptr %28, align 8, !dbg !175
  store i32 %29, ptr %2, align 4, !dbg !176
  br label %35, !dbg !176

30:                                               ; preds = %15
  %31 = load i32, ptr %4, align 4, !dbg !177
  %32 = add i32 %31, 1, !dbg !178
  %33 = urem i32 %32, 64, !dbg !179
  store i32 %33, ptr %4, align 4, !dbg !180
  br label %8, !dbg !161, !llvm.loop !181

34:                                               ; preds = %8
  store i32 -1, ptr %2, align 4, !dbg !183
  br label %35, !dbg !183

35:                                               ; preds = %34, %24
  %36 = load i32, ptr %2, align 4, !dbg !184
  ret i32 %36, !dbg !184
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @hash(ptr noundef %0) #0 !dbg !185 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !188, !DIExpression(), !189)
    #dbg_declare(ptr %3, !190, !DIExpression(), !191)
  store i32 5381, ptr %3, align 4, !dbg !191
  br label %4, !dbg !192

4:                                                ; preds = %8, %1
  %5 = load ptr, ptr %2, align 8, !dbg !193
  %6 = load i8, ptr %5, align 1, !dbg !194
  %7 = icmp ne i8 %6, 0, !dbg !192
  br i1 %7, label %8, label %16, !dbg !192

8:                                                ; preds = %4
  %9 = load i32, ptr %3, align 4, !dbg !195
  %10 = mul i32 %9, 33, !dbg !196
  %11 = load ptr, ptr %2, align 8, !dbg !197
  %12 = getelementptr inbounds nuw i8, ptr %11, i32 1, !dbg !197
  store ptr %12, ptr %2, align 8, !dbg !197
  %13 = load i8, ptr %11, align 1, !dbg !198
  %14 = zext i8 %13 to i32, !dbg !199
  %15 = add i32 %10, %14, !dbg !200
  store i32 %15, ptr %3, align 4, !dbg !201
  br label %4, !dbg !192, !llvm.loop !202

16:                                               ; preds = %4
  %17 = load i32, ptr %3, align 4, !dbg !203
  ret i32 %17, !dbg !204
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #3

; Function Attrs: nounwind
declare ptr @strcpy(ptr noundef, ptr noundef) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!21}
!llvm.module.flags = !{!37, !38, !39, !40, !41, !42}
!llvm.ident = !{!43}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/hash_table.c", directory: ".", checksumkind: CSK_MD5, checksum: "06e320d116fe28c20ca5afeab03ee08d")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 21, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !12)
!12 = !{!13}
!13 = !DISubrange(count: 11)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 5)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(name: "table", scope: !21, file: !2, line: 6, type: !25, isLocal: true, isDefinition: true)
!21 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !22, globals: !24, splitDebugInlining: false, nameTableKind: None)
!22 = !{!23}
!23 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!24 = !{!0, !7, !9, !14, !19}
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 12288, elements: !35)
!26 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "entry", file: !2, line: 5, size: 192, elements: !27)
!27 = !{!28, !32, !34}
!28 = !DIDerivedType(tag: DW_TAG_member, name: "key", scope: !26, file: !2, line: 5, baseType: !29, size: 128)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 16)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "value", scope: !26, file: !2, line: 5, baseType: !33, size: 32, offset: 128)
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !DIDerivedType(tag: DW_TAG_member, name: "used", scope: !26, file: !2, line: 5, baseType: !33, size: 32, offset: 160)
!35 = !{!36}
!36 = !DISubrange(count: 64)
!37 = !{i32 7, !"Dwarf Version", i32 5}
!38 = !{i32 2, !"Debug Info Version", i32 3}
!39 = !{i32 8, !"PIC Level", i32 2}
!40 = !{i32 7, !"PIE Level", i32 2}
!41 = !{i32 7, !"uwtable", i32 2}
!42 = !{i32 7, !"frame-pointer", i32 2}
!43 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!44 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 18, type: !45, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !21, retainedNodes: !47)
!45 = !DISubroutineType(types: !46)
!46 = !{!33}
!47 = !{}
!48 = !DILocalVariable(name: "k", scope: !44, file: !2, line: 19, type: !29)
!49 = !DILocation(line: 19, column: 8, scope: !44)
!50 = !DILocalVariable(name: "i", scope: !51, file: !2, line: 20, type: !33)
!51 = distinct !DILexicalBlock(scope: !44, file: !2, line: 20, column: 3)
!52 = !DILocation(line: 20, column: 12, scope: !51)
!53 = !DILocation(line: 20, column: 8, scope: !51)
!54 = !DILocation(line: 20, column: 19, scope: !55)
!55 = distinct !DILexicalBlock(scope: !51, file: !2, line: 20, column: 3)
!56 = !DILocation(line: 20, column: 21, scope: !55)
!57 = !DILocation(line: 20, column: 3, scope: !51)
!58 = !DILocation(line: 20, column: 43, scope: !59)
!59 = distinct !DILexicalBlock(scope: !55, file: !2, line: 20, column: 32)
!60 = !DILocation(line: 20, column: 65, scope: !59)
!61 = !DILocation(line: 20, column: 67, scope: !59)
!62 = !DILocation(line: 20, column: 34, scope: !59)
!63 = !DILocation(line: 20, column: 78, scope: !59)
!64 = !DILocation(line: 20, column: 81, scope: !59)
!65 = !DILocation(line: 20, column: 85, scope: !59)
!66 = !DILocation(line: 20, column: 83, scope: !59)
!67 = !DILocation(line: 20, column: 74, scope: !59)
!68 = !DILocation(line: 20, column: 89, scope: !59)
!69 = !DILocation(line: 20, column: 28, scope: !55)
!70 = !DILocation(line: 20, column: 3, scope: !55)
!71 = distinct !{!71, !57, !72, !73}
!72 = !DILocation(line: 20, column: 89, scope: !51)
!73 = !{!"llvm.loop.mustprogress"}
!74 = !DILocation(line: 21, column: 3, scope: !44)
!75 = !DILocalVariable(name: "s", scope: !44, file: !2, line: 22, type: !76)
!76 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!77 = !DILocation(line: 22, column: 8, scope: !44)
!78 = !DILocalVariable(name: "i", scope: !79, file: !2, line: 23, type: !33)
!79 = distinct !DILexicalBlock(scope: !44, file: !2, line: 23, column: 3)
!80 = !DILocation(line: 23, column: 12, scope: !79)
!81 = !DILocation(line: 23, column: 8, scope: !79)
!82 = !DILocation(line: 23, column: 19, scope: !83)
!83 = distinct !DILexicalBlock(scope: !79, file: !2, line: 23, column: 3)
!84 = !DILocation(line: 23, column: 21, scope: !83)
!85 = !DILocation(line: 23, column: 3, scope: !79)
!86 = !DILocation(line: 23, column: 43, scope: !87)
!87 = distinct !DILexicalBlock(scope: !83, file: !2, line: 23, column: 32)
!88 = !DILocation(line: 23, column: 65, scope: !87)
!89 = !DILocation(line: 23, column: 67, scope: !87)
!90 = !DILocation(line: 23, column: 34, scope: !87)
!91 = !DILocation(line: 23, column: 83, scope: !87)
!92 = !DILocation(line: 23, column: 79, scope: !87)
!93 = !DILocation(line: 23, column: 76, scope: !87)
!94 = !DILocation(line: 23, column: 87, scope: !87)
!95 = !DILocation(line: 23, column: 28, scope: !83)
!96 = !DILocation(line: 23, column: 3, scope: !83)
!97 = distinct !{!97, !85, !98, !73}
!98 = !DILocation(line: 23, column: 87, scope: !79)
!99 = !DILocation(line: 24, column: 25, scope: !44)
!100 = !DILocation(line: 24, column: 28, scope: !44)
!101 = !DILocation(line: 24, column: 42, scope: !44)
!102 = !DILocation(line: 24, column: 3, scope: !44)
!103 = !DILocation(line: 25, column: 3, scope: !44)
!104 = distinct !DISubprogram(name: "put", scope: !2, file: !2, line: 8, type: !105, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !21, retainedNodes: !47)
!105 = !DISubroutineType(types: !106)
!106 = !{null, !107, !33}
!107 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !108, size: 64)
!108 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!109 = !DILocalVariable(name: "k", arg: 1, scope: !104, file: !2, line: 8, type: !107)
!110 = !DILocation(line: 8, column: 29, scope: !104)
!111 = !DILocalVariable(name: "v", arg: 2, scope: !104, file: !2, line: 8, type: !33)
!112 = !DILocation(line: 8, column: 36, scope: !104)
!113 = !DILocalVariable(name: "i", scope: !104, file: !2, line: 9, type: !114)
!114 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!115 = !DILocation(line: 9, column: 12, scope: !104)
!116 = !DILocation(line: 9, column: 21, scope: !104)
!117 = !DILocation(line: 9, column: 16, scope: !104)
!118 = !DILocation(line: 9, column: 24, scope: !104)
!119 = !DILocation(line: 10, column: 3, scope: !104)
!120 = !DILocation(line: 10, column: 16, scope: !104)
!121 = !DILocation(line: 10, column: 10, scope: !104)
!122 = !DILocation(line: 10, column: 19, scope: !104)
!123 = !DILocation(line: 10, column: 24, scope: !104)
!124 = !DILocation(line: 10, column: 40, scope: !104)
!125 = !DILocation(line: 10, column: 34, scope: !104)
!126 = !DILocation(line: 10, column: 43, scope: !104)
!127 = !DILocation(line: 10, column: 48, scope: !104)
!128 = !DILocation(line: 10, column: 27, scope: !104)
!129 = !DILocation(line: 0, scope: !104)
!130 = !DILocation(line: 10, column: 57, scope: !104)
!131 = !DILocation(line: 10, column: 59, scope: !104)
!132 = !DILocation(line: 10, column: 64, scope: !104)
!133 = !DILocation(line: 10, column: 54, scope: !104)
!134 = distinct !{!134, !119, !135, !73}
!135 = !DILocation(line: 10, column: 66, scope: !104)
!136 = !DILocation(line: 11, column: 16, scope: !104)
!137 = !DILocation(line: 11, column: 10, scope: !104)
!138 = !DILocation(line: 11, column: 19, scope: !104)
!139 = !DILocation(line: 11, column: 24, scope: !104)
!140 = !DILocation(line: 11, column: 3, scope: !104)
!141 = !DILocation(line: 11, column: 45, scope: !104)
!142 = !DILocation(line: 11, column: 34, scope: !104)
!143 = !DILocation(line: 11, column: 28, scope: !104)
!144 = !DILocation(line: 11, column: 37, scope: !104)
!145 = !DILocation(line: 11, column: 43, scope: !104)
!146 = !DILocation(line: 11, column: 54, scope: !104)
!147 = !DILocation(line: 11, column: 48, scope: !104)
!148 = !DILocation(line: 11, column: 57, scope: !104)
!149 = !DILocation(line: 11, column: 62, scope: !104)
!150 = !DILocation(line: 12, column: 1, scope: !104)
!151 = distinct !DISubprogram(name: "get", scope: !2, file: !2, line: 13, type: !152, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !21, retainedNodes: !47)
!152 = !DISubroutineType(types: !153)
!153 = !{!33, !107}
!154 = !DILocalVariable(name: "k", arg: 1, scope: !151, file: !2, line: 13, type: !107)
!155 = !DILocation(line: 13, column: 28, scope: !151)
!156 = !DILocalVariable(name: "i", scope: !151, file: !2, line: 14, type: !114)
!157 = !DILocation(line: 14, column: 12, scope: !151)
!158 = !DILocation(line: 14, column: 21, scope: !151)
!159 = !DILocation(line: 14, column: 16, scope: !151)
!160 = !DILocation(line: 14, column: 24, scope: !151)
!161 = !DILocation(line: 15, column: 3, scope: !151)
!162 = !DILocation(line: 15, column: 16, scope: !151)
!163 = !DILocation(line: 15, column: 10, scope: !151)
!164 = !DILocation(line: 15, column: 19, scope: !151)
!165 = !DILocation(line: 15, column: 45, scope: !166)
!166 = distinct !DILexicalBlock(scope: !167, file: !2, line: 15, column: 31)
!167 = distinct !DILexicalBlock(scope: !151, file: !2, line: 15, column: 25)
!168 = !DILocation(line: 15, column: 39, scope: !166)
!169 = !DILocation(line: 15, column: 48, scope: !166)
!170 = !DILocation(line: 15, column: 53, scope: !166)
!171 = !DILocation(line: 15, column: 32, scope: !166)
!172 = !DILocation(line: 15, column: 31, scope: !166)
!173 = !DILocation(line: 15, column: 70, scope: !166)
!174 = !DILocation(line: 15, column: 64, scope: !166)
!175 = !DILocation(line: 15, column: 73, scope: !166)
!176 = !DILocation(line: 15, column: 57, scope: !166)
!177 = !DILocation(line: 15, column: 85, scope: !167)
!178 = !DILocation(line: 15, column: 87, scope: !167)
!179 = !DILocation(line: 15, column: 92, scope: !167)
!180 = !DILocation(line: 15, column: 82, scope: !167)
!181 = distinct !{!181, !161, !182, !73}
!182 = !DILocation(line: 15, column: 99, scope: !151)
!183 = !DILocation(line: 16, column: 3, scope: !151)
!184 = !DILocation(line: 17, column: 1, scope: !151)
!185 = distinct !DISubprogram(name: "hash", scope: !2, file: !2, line: 7, type: !186, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !21, retainedNodes: !47)
!186 = !DISubroutineType(types: !187)
!187 = !{!114, !107}
!188 = !DILocalVariable(name: "s", arg: 1, scope: !185, file: !2, line: 7, type: !107)
!189 = !DILocation(line: 7, column: 34, scope: !185)
!190 = !DILocalVariable(name: "h", scope: !185, file: !2, line: 7, type: !114)
!191 = !DILocation(line: 7, column: 48, scope: !185)
!192 = !DILocation(line: 7, column: 58, scope: !185)
!193 = !DILocation(line: 7, column: 66, scope: !185)
!194 = !DILocation(line: 7, column: 65, scope: !185)
!195 = !DILocation(line: 7, column: 73, scope: !185)
!196 = !DILocation(line: 7, column: 75, scope: !185)
!197 = !DILocation(line: 7, column: 99, scope: !185)
!198 = !DILocation(line: 7, column: 97, scope: !185)
!199 = !DILocation(line: 7, column: 82, scope: !185)
!200 = !DILocation(line: 7, column: 80, scope: !185)
!201 = !DILocation(line: 7, column: 71, scope: !185)
!202 = distinct !{!202, !192, !197, !73}
!203 = !DILocation(line: 7, column: 110, scope: !185)
!204 = !DILocation(line: 7, column: 103, scope: !185)
