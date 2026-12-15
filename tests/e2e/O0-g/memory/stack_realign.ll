; @source: tests/e2e/src/memory/stack_realign.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/stack_realign.c'
source_filename = "tests/e2e/src/memory/stack_realign.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !18 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !23, !DIExpression(), !25)
  store i64 0, ptr %2, align 8, !dbg !25
    #dbg_declare(ptr %3, !26, !DIExpression(), !28)
  store i32 1, ptr %3, align 4, !dbg !28
  br label %4, !dbg !29

4:                                                ; preds = %23, %0
  %5 = load i32, ptr %3, align 4, !dbg !30
  %6 = icmp slt i32 %5, 10, !dbg !32
  br i1 %6, label %7, label %26, !dbg !33

7:                                                ; preds = %4
  %8 = load i32, ptr %3, align 4, !dbg !34
  %9 = call i32 @f32(i32 noundef %8), !dbg !35
  %10 = load i32, ptr %3, align 4, !dbg !36
  %11 = call i32 @f64v(i32 noundef %10), !dbg !37
  %12 = add nsw i32 %9, %11, !dbg !38
  %13 = sext i32 %12 to i64, !dbg !35
  %14 = load i32, ptr %3, align 4, !dbg !39
  %15 = sext i32 %14 to i64, !dbg !39
  %16 = load i32, ptr %3, align 4, !dbg !40
  %17 = mul nsw i32 %16, 3, !dbg !41
  %18 = sext i32 %17 to i64, !dbg !40
  %19 = call i64 @many(i64 noundef %15, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %18), !dbg !42
  %20 = add nsw i64 %13, %19, !dbg !43
  %21 = load i64, ptr %2, align 8, !dbg !44
  %22 = add nsw i64 %21, %20, !dbg !44
  store i64 %22, ptr %2, align 8, !dbg !44
  br label %23, !dbg !45

23:                                               ; preds = %7
  %24 = load i32, ptr %3, align 4, !dbg !46
  %25 = add nsw i32 %24, 1, !dbg !46
  store i32 %25, ptr %3, align 4, !dbg !46
  br label %4, !dbg !47, !llvm.loop !48

26:                                               ; preds = %4
  %27 = load i64, ptr %2, align 8, !dbg !51
  %28 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %27), !dbg !52
  ret i32 0, !dbg !53
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f32(i32 noundef %0) #0 !dbg !54 {
  %2 = alloca i32, align 4
  %3 = alloca [40 x i8], align 32
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !57, !DIExpression(), !58)
    #dbg_declare(ptr %3, !59, !DIExpression(), !63)
    #dbg_declare(ptr %4, !64, !DIExpression(), !65)
  %6 = load i32, ptr %2, align 4, !dbg !66
  store i32 %6, ptr %4, align 4, !dbg !65
    #dbg_declare(ptr %5, !67, !DIExpression(), !70)
  store i32 0, ptr %5, align 4, !dbg !70
  br label %7, !dbg !71

7:                                                ; preds = %17, %1
  %8 = load i32, ptr %5, align 4, !dbg !72
  %9 = zext i32 %8 to i64, !dbg !72
  %10 = icmp ult i64 %9, 40, !dbg !74
  br i1 %10, label %11, label %20, !dbg !75

11:                                               ; preds = %7
  %12 = load i32, ptr %2, align 4, !dbg !76
  %13 = trunc i32 %12 to i8, !dbg !77
  %14 = load i32, ptr %5, align 4, !dbg !78
  %15 = zext i32 %14 to i64, !dbg !79
  %16 = getelementptr inbounds nuw [40 x i8], ptr %3, i64 0, i64 %15, !dbg !79
  store i8 %13, ptr %16, align 1, !dbg !80
  br label %17, !dbg !79

17:                                               ; preds = %11
  %18 = load i32, ptr %5, align 4, !dbg !81
  %19 = add i32 %18, 1, !dbg !81
  store i32 %19, ptr %5, align 4, !dbg !81
  br label %7, !dbg !82, !llvm.loop !83

20:                                               ; preds = %7
  %21 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 0, !dbg !85
  %22 = call i32 @check(ptr noundef %21, i64 noundef 32), !dbg !86
  %23 = mul nsw i32 %22, 1000, !dbg !87
  %24 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 39, !dbg !88
  %25 = load i8, ptr %24, align 1, !dbg !88
  %26 = sext i8 %25 to i32, !dbg !88
  %27 = add nsw i32 %23, %26, !dbg !89
  %28 = load i32, ptr %4, align 4, !dbg !90
  %29 = add nsw i32 %27, %28, !dbg !91
  ret i32 %29, !dbg !92
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f64v(i32 noundef %0) #0 !dbg !93 {
  %2 = alloca i32, align 4
  %3 = alloca [3 x i32], align 64
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !94, !DIExpression(), !95)
    #dbg_declare(ptr %3, !96, !DIExpression(), !100)
  %8 = load i32, ptr %2, align 4, !dbg !101
  %9 = zext i32 %8 to i64, !dbg !102
  %10 = call ptr @llvm.stacksave.p0(), !dbg !102
  store ptr %10, ptr %4, align 8, !dbg !102
  %11 = alloca i32, i64 %9, align 16, !dbg !102
  store i64 %9, ptr %5, align 8, !dbg !102
    #dbg_declare(ptr %5, !103, !DIExpression(), !104)
    #dbg_declare(ptr %11, !105, !DIExpression(), !109)
    #dbg_declare(ptr %6, !110, !DIExpression(), !112)
  store i32 0, ptr %6, align 4, !dbg !112
  br label %12, !dbg !113

12:                                               ; preds = %21, %1
  %13 = load i32, ptr %6, align 4, !dbg !114
  %14 = load i32, ptr %2, align 4, !dbg !116
  %15 = icmp slt i32 %13, %14, !dbg !117
  br i1 %15, label %16, label %24, !dbg !118

16:                                               ; preds = %12
  %17 = load i32, ptr %6, align 4, !dbg !119
  %18 = load i32, ptr %6, align 4, !dbg !120
  %19 = sext i32 %18 to i64, !dbg !121
  %20 = getelementptr inbounds i32, ptr %11, i64 %19, !dbg !121
  store i32 %17, ptr %20, align 4, !dbg !122
  br label %21, !dbg !121

21:                                               ; preds = %16
  %22 = load i32, ptr %6, align 4, !dbg !123
  %23 = add nsw i32 %22, 1, !dbg !123
  store i32 %23, ptr %6, align 4, !dbg !123
  br label %12, !dbg !124, !llvm.loop !125

24:                                               ; preds = %12
  %25 = load i32, ptr %2, align 4, !dbg !127
  %26 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0, !dbg !128
  store i32 %25, ptr %26, align 64, !dbg !129
  %27 = load i32, ptr %2, align 4, !dbg !130
  %28 = sub nsw i32 %27, 1, !dbg !131
  %29 = sext i32 %28 to i64, !dbg !132
  %30 = getelementptr inbounds i32, ptr %11, i64 %29, !dbg !132
  %31 = load i32, ptr %30, align 4, !dbg !132
  %32 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1, !dbg !133
  store i32 %31, ptr %32, align 4, !dbg !134
  %33 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0, !dbg !135
  %34 = call i32 @check(ptr noundef %33, i64 noundef 64), !dbg !136
  %35 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2, !dbg !137
  store i32 %34, ptr %35, align 8, !dbg !138
  %36 = load i32, ptr %2, align 4, !dbg !139
  %37 = mul nsw i32 %36, 2, !dbg !140
  %38 = zext i32 %37 to i64, !dbg !141
  %39 = alloca i32, i64 %38, align 16, !dbg !141
  store i64 %38, ptr %7, align 8, !dbg !141
    #dbg_declare(ptr %7, !142, !DIExpression(), !104)
    #dbg_declare(ptr %39, !143, !DIExpression(), !147)
  %40 = load i32, ptr %2, align 4, !dbg !148
  %41 = mul nsw i32 %40, 2, !dbg !149
  %42 = sub nsw i32 %41, 1, !dbg !150
  %43 = sext i32 %42 to i64, !dbg !151
  %44 = getelementptr inbounds i32, ptr %39, i64 %43, !dbg !151
  store i32 7, ptr %44, align 4, !dbg !152
  %45 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0, !dbg !153
  %46 = load i32, ptr %45, align 64, !dbg !153
  %47 = mul nsw i32 %46, 100, !dbg !154
  %48 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1, !dbg !155
  %49 = load i32, ptr %48, align 4, !dbg !155
  %50 = mul nsw i32 %49, 10, !dbg !156
  %51 = add nsw i32 %47, %50, !dbg !157
  %52 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2, !dbg !158
  %53 = load i32, ptr %52, align 8, !dbg !158
  %54 = add nsw i32 %51, %53, !dbg !159
  %55 = load i32, ptr %2, align 4, !dbg !160
  %56 = mul nsw i32 %55, 2, !dbg !161
  %57 = sub nsw i32 %56, 1, !dbg !162
  %58 = sext i32 %57 to i64, !dbg !163
  %59 = getelementptr inbounds i32, ptr %39, i64 %58, !dbg !163
  %60 = load i32, ptr %59, align 4, !dbg !163
  %61 = mul nsw i32 %60, 1000, !dbg !164
  %62 = add nsw i32 %54, %61, !dbg !165
  %63 = call i32 @check(ptr noundef %11, i64 noundef 4), !dbg !166
  %64 = mul nsw i32 %63, 10000, !dbg !167
  %65 = add nsw i32 %62, %64, !dbg !168
  %66 = load ptr, ptr %4, align 8, !dbg !169
  call void @llvm.stackrestore.p0(ptr %66), !dbg !169
  ret i32 %65, !dbg !169
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @many(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7) #0 !dbg !170 {
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca [4 x i64], align 128
  store i64 %0, ptr %9, align 8
    #dbg_declare(ptr %9, !173, !DIExpression(), !174)
  store i64 %1, ptr %10, align 8
    #dbg_declare(ptr %10, !175, !DIExpression(), !176)
  store i64 %2, ptr %11, align 8
    #dbg_declare(ptr %11, !177, !DIExpression(), !178)
  store i64 %3, ptr %12, align 8
    #dbg_declare(ptr %12, !179, !DIExpression(), !180)
  store i64 %4, ptr %13, align 8
    #dbg_declare(ptr %13, !181, !DIExpression(), !182)
  store i64 %5, ptr %14, align 8
    #dbg_declare(ptr %14, !183, !DIExpression(), !184)
  store i64 %6, ptr %15, align 8
    #dbg_declare(ptr %15, !185, !DIExpression(), !186)
  store i64 %7, ptr %16, align 8
    #dbg_declare(ptr %16, !187, !DIExpression(), !188)
    #dbg_declare(ptr %17, !189, !DIExpression(), !193)
  %18 = load i64, ptr %9, align 8, !dbg !194
  %19 = load i64, ptr %13, align 8, !dbg !195
  %20 = add nsw i64 %18, %19, !dbg !196
  store i64 %20, ptr %17, align 8, !dbg !197
  %21 = getelementptr inbounds i64, ptr %17, i64 1, !dbg !197
  %22 = load i64, ptr %10, align 8, !dbg !198
  %23 = load i64, ptr %14, align 8, !dbg !199
  %24 = add nsw i64 %22, %23, !dbg !200
  store i64 %24, ptr %21, align 8, !dbg !197
  %25 = getelementptr inbounds i64, ptr %17, i64 2, !dbg !197
  %26 = load i64, ptr %11, align 8, !dbg !201
  %27 = load i64, ptr %15, align 8, !dbg !202
  %28 = add nsw i64 %26, %27, !dbg !203
  store i64 %28, ptr %25, align 8, !dbg !197
  %29 = getelementptr inbounds i64, ptr %17, i64 3, !dbg !197
  %30 = load i64, ptr %12, align 8, !dbg !204
  %31 = load i64, ptr %16, align 8, !dbg !205
  %32 = add nsw i64 %30, %31, !dbg !206
  store i64 %32, ptr %29, align 8, !dbg !197
  %33 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0, !dbg !207
  %34 = load i64, ptr %33, align 128, !dbg !207
  %35 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 1, !dbg !208
  %36 = load i64, ptr %35, align 8, !dbg !208
  %37 = mul nsw i64 %34, %36, !dbg !209
  %38 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 2, !dbg !210
  %39 = load i64, ptr %38, align 16, !dbg !210
  %40 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 3, !dbg !211
  %41 = load i64, ptr %40, align 8, !dbg !211
  %42 = mul nsw i64 %39, %41, !dbg !212
  %43 = add nsw i64 %37, %42, !dbg !213
  %44 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0, !dbg !214
  %45 = call i32 @check(ptr noundef %44, i64 noundef 128), !dbg !215
  %46 = sext i32 %45 to i64, !dbg !215
  %47 = add nsw i64 %43, %46, !dbg !216
  ret i64 %47, !dbg !217
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @check(ptr noundef %0, i64 noundef %1) #0 !dbg !218 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !222, !DIExpression(), !223)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !224, !DIExpression(), !225)
  %5 = load ptr, ptr %3, align 8, !dbg !226
  %6 = ptrtoint ptr %5 to i64, !dbg !227
  %7 = load i64, ptr %4, align 8, !dbg !228
  %8 = urem i64 %6, %7, !dbg !229
  %9 = icmp eq i64 %8, 0, !dbg !230
  %10 = zext i1 %9 to i32, !dbg !230
  ret i32 %10, !dbg !231
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15, !16}
!llvm.ident = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 27, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/stack_realign.c", directory: ".", checksumkind: CSK_MD5, checksum: "1c78c58431243fb547f47b090f5166d2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!4, !9}
!9 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{i32 7, !"frame-pointer", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 24, type: !19, scopeLine: 24, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!19 = !DISubroutineType(types: !20)
!20 = !{!21}
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !{}
!23 = !DILocalVariable(name: "s", scope: !18, file: !2, line: 25, type: !24)
!24 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!25 = !DILocation(line: 25, column: 8, scope: !18)
!26 = !DILocalVariable(name: "i", scope: !27, file: !2, line: 26, type: !21)
!27 = distinct !DILexicalBlock(scope: !18, file: !2, line: 26, column: 3)
!28 = !DILocation(line: 26, column: 12, scope: !27)
!29 = !DILocation(line: 26, column: 8, scope: !27)
!30 = !DILocation(line: 26, column: 19, scope: !31)
!31 = distinct !DILexicalBlock(scope: !27, file: !2, line: 26, column: 3)
!32 = !DILocation(line: 26, column: 21, scope: !31)
!33 = !DILocation(line: 26, column: 3, scope: !27)
!34 = !DILocation(line: 26, column: 41, scope: !31)
!35 = !DILocation(line: 26, column: 37, scope: !31)
!36 = !DILocation(line: 26, column: 51, scope: !31)
!37 = !DILocation(line: 26, column: 46, scope: !31)
!38 = !DILocation(line: 26, column: 44, scope: !31)
!39 = !DILocation(line: 26, column: 61, scope: !31)
!40 = !DILocation(line: 26, column: 82, scope: !31)
!41 = !DILocation(line: 26, column: 84, scope: !31)
!42 = !DILocation(line: 26, column: 56, scope: !31)
!43 = !DILocation(line: 26, column: 54, scope: !31)
!44 = !DILocation(line: 26, column: 34, scope: !31)
!45 = !DILocation(line: 26, column: 32, scope: !31)
!46 = !DILocation(line: 26, column: 28, scope: !31)
!47 = !DILocation(line: 26, column: 3, scope: !31)
!48 = distinct !{!48, !33, !49, !50}
!49 = !DILocation(line: 26, column: 87, scope: !27)
!50 = !{!"llvm.loop.mustprogress"}
!51 = !DILocation(line: 27, column: 19, scope: !18)
!52 = !DILocation(line: 27, column: 3, scope: !18)
!53 = !DILocation(line: 28, column: 3, scope: !18)
!54 = distinct !DISubprogram(name: "f32", scope: !2, file: !2, line: 5, type: !55, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !22)
!55 = !DISubroutineType(types: !56)
!56 = !{!21, !21}
!57 = !DILocalVariable(name: "k", arg: 1, scope: !54, file: !2, line: 5, type: !21)
!58 = !DILocation(line: 5, column: 46, scope: !54)
!59 = !DILocalVariable(name: "buf", scope: !54, file: !2, line: 6, type: !60, align: 256)
!60 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 320, elements: !61)
!61 = !{!62}
!62 = !DISubrange(count: 40)
!63 = !DILocation(line: 6, column: 21, scope: !54)
!64 = !DILocalVariable(name: "x", scope: !54, file: !2, line: 7, type: !21)
!65 = !DILocation(line: 7, column: 7, scope: !54)
!66 = !DILocation(line: 7, column: 11, scope: !54)
!67 = !DILocalVariable(name: "i", scope: !68, file: !2, line: 8, type: !69)
!68 = distinct !DILexicalBlock(scope: !54, file: !2, line: 8, column: 3)
!69 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!70 = !DILocation(line: 8, column: 17, scope: !68)
!71 = !DILocation(line: 8, column: 8, scope: !68)
!72 = !DILocation(line: 8, column: 24, scope: !73)
!73 = distinct !DILexicalBlock(scope: !68, file: !2, line: 8, column: 3)
!74 = !DILocation(line: 8, column: 26, scope: !73)
!75 = !DILocation(line: 8, column: 3, scope: !68)
!76 = !DILocation(line: 8, column: 60, scope: !73)
!77 = !DILocation(line: 8, column: 54, scope: !73)
!78 = !DILocation(line: 8, column: 49, scope: !73)
!79 = !DILocation(line: 8, column: 45, scope: !73)
!80 = !DILocation(line: 8, column: 52, scope: !73)
!81 = !DILocation(line: 8, column: 41, scope: !73)
!82 = !DILocation(line: 8, column: 3, scope: !73)
!83 = distinct !{!83, !75, !84, !50}
!84 = !DILocation(line: 8, column: 60, scope: !68)
!85 = !DILocation(line: 9, column: 16, scope: !54)
!86 = !DILocation(line: 9, column: 10, scope: !54)
!87 = !DILocation(line: 9, column: 25, scope: !54)
!88 = !DILocation(line: 9, column: 34, scope: !54)
!89 = !DILocation(line: 9, column: 32, scope: !54)
!90 = !DILocation(line: 9, column: 44, scope: !54)
!91 = !DILocation(line: 9, column: 42, scope: !54)
!92 = !DILocation(line: 9, column: 3, scope: !54)
!93 = distinct !DISubprogram(name: "f64v", scope: !2, file: !2, line: 11, type: !55, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !22)
!94 = !DILocalVariable(name: "n", arg: 1, scope: !93, file: !2, line: 11, type: !21)
!95 = !DILocation(line: 11, column: 47, scope: !93)
!96 = !DILocalVariable(name: "a", scope: !93, file: !2, line: 12, type: !97, align: 512)
!97 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 96, elements: !98)
!98 = !{!99}
!99 = !DISubrange(count: 3)
!100 = !DILocation(line: 12, column: 20, scope: !93)
!101 = !DILocation(line: 13, column: 9, scope: !93)
!102 = !DILocation(line: 13, column: 3, scope: !93)
!103 = !DILocalVariable(name: "__vla_expr0", scope: !93, type: !9, flags: DIFlagArtificial)
!104 = !DILocation(line: 0, scope: !93)
!105 = !DILocalVariable(name: "v", scope: !93, file: !2, line: 13, type: !106)
!106 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, elements: !107)
!107 = !{!108}
!108 = !DISubrange(count: !103)
!109 = !DILocation(line: 13, column: 7, scope: !93)
!110 = !DILocalVariable(name: "i", scope: !111, file: !2, line: 14, type: !21)
!111 = distinct !DILexicalBlock(scope: !93, file: !2, line: 14, column: 3)
!112 = !DILocation(line: 14, column: 12, scope: !111)
!113 = !DILocation(line: 14, column: 8, scope: !111)
!114 = !DILocation(line: 14, column: 19, scope: !115)
!115 = distinct !DILexicalBlock(scope: !111, file: !2, line: 14, column: 3)
!116 = !DILocation(line: 14, column: 23, scope: !115)
!117 = !DILocation(line: 14, column: 21, scope: !115)
!118 = !DILocation(line: 14, column: 3, scope: !111)
!119 = !DILocation(line: 14, column: 38, scope: !115)
!120 = !DILocation(line: 14, column: 33, scope: !115)
!121 = !DILocation(line: 14, column: 31, scope: !115)
!122 = !DILocation(line: 14, column: 36, scope: !115)
!123 = !DILocation(line: 14, column: 27, scope: !115)
!124 = !DILocation(line: 14, column: 3, scope: !115)
!125 = distinct !{!125, !118, !126, !50}
!126 = !DILocation(line: 14, column: 38, scope: !111)
!127 = !DILocation(line: 15, column: 10, scope: !93)
!128 = !DILocation(line: 15, column: 3, scope: !93)
!129 = !DILocation(line: 15, column: 8, scope: !93)
!130 = !DILocation(line: 15, column: 22, scope: !93)
!131 = !DILocation(line: 15, column: 24, scope: !93)
!132 = !DILocation(line: 15, column: 20, scope: !93)
!133 = !DILocation(line: 15, column: 13, scope: !93)
!134 = !DILocation(line: 15, column: 18, scope: !93)
!135 = !DILocation(line: 15, column: 43, scope: !93)
!136 = !DILocation(line: 15, column: 37, scope: !93)
!137 = !DILocation(line: 15, column: 30, scope: !93)
!138 = !DILocation(line: 15, column: 35, scope: !93)
!139 = !DILocation(line: 16, column: 9, scope: !93)
!140 = !DILocation(line: 16, column: 11, scope: !93)
!141 = !DILocation(line: 16, column: 3, scope: !93)
!142 = !DILocalVariable(name: "__vla_expr1", scope: !93, type: !9, flags: DIFlagArtificial)
!143 = !DILocalVariable(name: "w", scope: !93, file: !2, line: 16, type: !144)
!144 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, elements: !145)
!145 = !{!146}
!146 = !DISubrange(count: !142)
!147 = !DILocation(line: 16, column: 7, scope: !93)
!148 = !DILocation(line: 17, column: 5, scope: !93)
!149 = !DILocation(line: 17, column: 7, scope: !93)
!150 = !DILocation(line: 17, column: 11, scope: !93)
!151 = !DILocation(line: 17, column: 3, scope: !93)
!152 = !DILocation(line: 17, column: 16, scope: !93)
!153 = !DILocation(line: 18, column: 10, scope: !93)
!154 = !DILocation(line: 18, column: 15, scope: !93)
!155 = !DILocation(line: 18, column: 23, scope: !93)
!156 = !DILocation(line: 18, column: 28, scope: !93)
!157 = !DILocation(line: 18, column: 21, scope: !93)
!158 = !DILocation(line: 18, column: 35, scope: !93)
!159 = !DILocation(line: 18, column: 33, scope: !93)
!160 = !DILocation(line: 18, column: 44, scope: !93)
!161 = !DILocation(line: 18, column: 46, scope: !93)
!162 = !DILocation(line: 18, column: 50, scope: !93)
!163 = !DILocation(line: 18, column: 42, scope: !93)
!164 = !DILocation(line: 18, column: 55, scope: !93)
!165 = !DILocation(line: 18, column: 40, scope: !93)
!166 = !DILocation(line: 18, column: 64, scope: !93)
!167 = !DILocation(line: 18, column: 76, scope: !93)
!168 = !DILocation(line: 18, column: 62, scope: !93)
!169 = !DILocation(line: 19, column: 1, scope: !93)
!170 = distinct !DISubprogram(name: "many", scope: !2, file: !2, line: 20, type: !171, scopeLine: 20, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !22)
!171 = !DISubroutineType(types: !172)
!172 = !{!24, !24, !24, !24, !24, !24, !24, !24, !24}
!173 = !DILocalVariable(name: "a", arg: 1, scope: !170, file: !2, line: 20, type: !24)
!174 = !DILocation(line: 20, column: 49, scope: !170)
!175 = !DILocalVariable(name: "b", arg: 2, scope: !170, file: !2, line: 20, type: !24)
!176 = !DILocation(line: 20, column: 57, scope: !170)
!177 = !DILocalVariable(name: "c", arg: 3, scope: !170, file: !2, line: 20, type: !24)
!178 = !DILocation(line: 20, column: 65, scope: !170)
!179 = !DILocalVariable(name: "d", arg: 4, scope: !170, file: !2, line: 20, type: !24)
!180 = !DILocation(line: 20, column: 73, scope: !170)
!181 = !DILocalVariable(name: "e", arg: 5, scope: !170, file: !2, line: 20, type: !24)
!182 = !DILocation(line: 20, column: 81, scope: !170)
!183 = !DILocalVariable(name: "f", arg: 6, scope: !170, file: !2, line: 20, type: !24)
!184 = !DILocation(line: 20, column: 89, scope: !170)
!185 = !DILocalVariable(name: "g", arg: 7, scope: !170, file: !2, line: 20, type: !24)
!186 = !DILocation(line: 20, column: 97, scope: !170)
!187 = !DILocalVariable(name: "h", arg: 8, scope: !170, file: !2, line: 20, type: !24)
!188 = !DILocation(line: 20, column: 105, scope: !170)
!189 = !DILocalVariable(name: "t", scope: !170, file: !2, line: 21, type: !190, align: 1024)
!190 = !DICompositeType(tag: DW_TAG_array_type, baseType: !24, size: 256, elements: !191)
!191 = !{!192}
!192 = !DISubrange(count: 4)
!193 = !DILocation(line: 21, column: 22, scope: !170)
!194 = !DILocation(line: 21, column: 30, scope: !170)
!195 = !DILocation(line: 21, column: 34, scope: !170)
!196 = !DILocation(line: 21, column: 32, scope: !170)
!197 = !DILocation(line: 21, column: 29, scope: !170)
!198 = !DILocation(line: 21, column: 37, scope: !170)
!199 = !DILocation(line: 21, column: 41, scope: !170)
!200 = !DILocation(line: 21, column: 39, scope: !170)
!201 = !DILocation(line: 21, column: 44, scope: !170)
!202 = !DILocation(line: 21, column: 48, scope: !170)
!203 = !DILocation(line: 21, column: 46, scope: !170)
!204 = !DILocation(line: 21, column: 51, scope: !170)
!205 = !DILocation(line: 21, column: 55, scope: !170)
!206 = !DILocation(line: 21, column: 53, scope: !170)
!207 = !DILocation(line: 22, column: 10, scope: !170)
!208 = !DILocation(line: 22, column: 17, scope: !170)
!209 = !DILocation(line: 22, column: 15, scope: !170)
!210 = !DILocation(line: 22, column: 24, scope: !170)
!211 = !DILocation(line: 22, column: 31, scope: !170)
!212 = !DILocation(line: 22, column: 29, scope: !170)
!213 = !DILocation(line: 22, column: 22, scope: !170)
!214 = !DILocation(line: 22, column: 44, scope: !170)
!215 = !DILocation(line: 22, column: 38, scope: !170)
!216 = !DILocation(line: 22, column: 36, scope: !170)
!217 = !DILocation(line: 22, column: 3, scope: !170)
!218 = distinct !DISubprogram(name: "check", scope: !2, file: !2, line: 4, type: !219, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !22)
!219 = !DISubroutineType(types: !220)
!220 = !{!21, !221, !9}
!221 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!222 = !DILocalVariable(name: "p", arg: 1, scope: !218, file: !2, line: 4, type: !221)
!223 = !DILocation(line: 4, column: 24, scope: !218)
!224 = !DILocalVariable(name: "a", arg: 2, scope: !218, file: !2, line: 4, type: !9)
!225 = !DILocation(line: 4, column: 41, scope: !218)
!226 = !DILocation(line: 4, column: 69, scope: !218)
!227 = !DILocation(line: 4, column: 54, scope: !218)
!228 = !DILocation(line: 4, column: 73, scope: !218)
!229 = !DILocation(line: 4, column: 71, scope: !218)
!230 = !DILocation(line: 4, column: 76, scope: !218)
!231 = !DILocation(line: 4, column: 46, scope: !218)
