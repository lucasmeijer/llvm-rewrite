; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@next = internal global i64 1, align 8, !dbg !0
@.str = private unnamed_addr constant [21 x i8] c"Found duplicate: %d\0A\00", align 1, !dbg !9

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @rand() #0 !dbg !23 {
  %1 = load i64, ptr @next, align 8, !dbg !26
  %2 = mul i64 %1, 1103515245, !dbg !27
  %3 = add i64 %2, 12345, !dbg !28
  store i64 %3, ptr @next, align 8, !dbg !29
  %4 = load i64, ptr @next, align 8, !dbg !30
  %5 = udiv i64 %4, 65536, !dbg !31
  %6 = trunc i64 %5 to i32, !dbg !32
  %7 = urem i32 %6, 32767, !dbg !33
  %8 = add i32 %7, 1, !dbg !34
  ret i32 %8, !dbg !35
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @srand(i32 noundef %0) #0 !dbg !36 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !40, !DIExpression(), !41)
  %3 = load i32, ptr %2, align 4, !dbg !42
  %4 = zext i32 %3 to i64, !dbg !42
  store i64 %4, ptr @next, align 8, !dbg !43
  ret void, !dbg !44
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @randInt(i32 noundef %0, i32 noundef %1) #0 !dbg !45 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !48, !DIExpression(), !49)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !50, !DIExpression(), !51)
    #dbg_declare(ptr %5, !52, !DIExpression(), !53)
    #dbg_declare(ptr %6, !54, !DIExpression(), !55)
  %7 = load i32, ptr %4, align 4, !dbg !56
  %8 = load i32, ptr %3, align 4, !dbg !57
  %9 = sub nsw i32 %7, %8, !dbg !58
  %10 = add nsw i32 %9, 1, !dbg !59
  store i32 %10, ptr %6, align 4, !dbg !60
  %11 = load i32, ptr %6, align 4, !dbg !61
  %12 = sitofp i32 %11 to double, !dbg !61
  %13 = call i32 @rand() #4, !dbg !62
  %14 = sitofp i32 %13 to double, !dbg !62
  %15 = fdiv double %14, 3.276800e+04, !dbg !63
  %16 = fmul double %12, %15, !dbg !64
  %17 = fptosi double %16 to i32, !dbg !65
  store i32 %17, ptr %5, align 4, !dbg !66
  %18 = load i32, ptr %5, align 4, !dbg !67
  %19 = load i32, ptr %6, align 4, !dbg !68
  %20 = icmp eq i32 %18, %19, !dbg !69
  br i1 %20, label %21, label %26, !dbg !70

21:                                               ; preds = %2
  %22 = load i32, ptr %5, align 4, !dbg !71
  %23 = load i32, ptr %3, align 4, !dbg !72
  %24 = add nsw i32 %22, %23, !dbg !73
  %25 = sub nsw i32 %24, 1, !dbg !74
  br label %30, !dbg !70

26:                                               ; preds = %2
  %27 = load i32, ptr %5, align 4, !dbg !75
  %28 = load i32, ptr %3, align 4, !dbg !76
  %29 = add nsw i32 %27, %28, !dbg !77
  br label %30, !dbg !70

30:                                               ; preds = %26, %21
  %31 = phi i32 [ %25, %21 ], [ %29, %26 ], !dbg !70
  ret i32 %31, !dbg !78
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @shuffle(ptr noundef %0, i32 noundef %1) #0 !dbg !79 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !82, !DIExpression(), !83)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !84, !DIExpression(), !85)
    #dbg_declare(ptr %5, !86, !DIExpression(), !90)
    #dbg_declare(ptr %6, !91, !DIExpression(), !92)
    #dbg_declare(ptr %7, !93, !DIExpression(), !94)
    #dbg_declare(ptr %8, !95, !DIExpression(), !96)
  %9 = load i32, ptr %4, align 4, !dbg !97
  %10 = sub nsw i32 %9, 1, !dbg !99
  %11 = sext i32 %10 to i64, !dbg !97
  store i64 %11, ptr %7, align 8, !dbg !100
  br label %12, !dbg !101

12:                                               ; preds = %51, %2
  %13 = load i64, ptr %7, align 8, !dbg !102
  %14 = icmp ugt i64 %13, 0, !dbg !104
  br i1 %14, label %15, label %54, !dbg !105

15:                                               ; preds = %12
  %16 = load i64, ptr %7, align 8, !dbg !106
  %17 = add i64 %16, 1, !dbg !108
  %18 = uitofp i64 %17 to double, !dbg !109
  %19 = call i32 @rand() #4, !dbg !110
  %20 = sitofp i32 %19 to double, !dbg !110
  %21 = fdiv double %20, 3.276800e+04, !dbg !111
  %22 = fmul double %18, %21, !dbg !112
  %23 = fptosi double %22 to i32, !dbg !113
  %24 = sext i32 %23 to i64, !dbg !113
  store i64 %24, ptr %6, align 8, !dbg !114
  %25 = load i64, ptr %6, align 8, !dbg !115
  %26 = load i64, ptr %7, align 8, !dbg !116
  %27 = add i64 %26, 1, !dbg !117
  %28 = icmp eq i64 %25, %27, !dbg !118
  br i1 %28, label %29, label %32, !dbg !119

29:                                               ; preds = %15
  %30 = load i64, ptr %6, align 8, !dbg !120
  %31 = sub i64 %30, 1, !dbg !121
  br label %34, !dbg !119

32:                                               ; preds = %15
  %33 = load i64, ptr %6, align 8, !dbg !122
  br label %34, !dbg !119

34:                                               ; preds = %32, %29
  %35 = phi i64 [ %31, %29 ], [ %33, %32 ], !dbg !119
  store i64 %35, ptr %5, align 8, !dbg !123
  %36 = load ptr, ptr %3, align 8, !dbg !124
  %37 = load i64, ptr %7, align 8, !dbg !125
  %38 = getelementptr inbounds nuw i32, ptr %36, i64 %37, !dbg !124
  %39 = load i32, ptr %38, align 4, !dbg !124
  store i32 %39, ptr %8, align 4, !dbg !126
  %40 = load ptr, ptr %3, align 8, !dbg !127
  %41 = load i64, ptr %5, align 8, !dbg !128
  %42 = getelementptr inbounds nuw i32, ptr %40, i64 %41, !dbg !127
  %43 = load i32, ptr %42, align 4, !dbg !127
  %44 = load ptr, ptr %3, align 8, !dbg !129
  %45 = load i64, ptr %7, align 8, !dbg !130
  %46 = getelementptr inbounds nuw i32, ptr %44, i64 %45, !dbg !129
  store i32 %43, ptr %46, align 4, !dbg !131
  %47 = load i32, ptr %8, align 4, !dbg !132
  %48 = load ptr, ptr %3, align 8, !dbg !133
  %49 = load i64, ptr %5, align 8, !dbg !134
  %50 = getelementptr inbounds nuw i32, ptr %48, i64 %49, !dbg !133
  store i32 %47, ptr %50, align 4, !dbg !135
  br label %51, !dbg !136

51:                                               ; preds = %34
  %52 = load i64, ptr %7, align 8, !dbg !137
  %53 = add i64 %52, -1, !dbg !137
  store i64 %53, ptr %7, align 8, !dbg !137
  br label %12, !dbg !138, !llvm.loop !139

54:                                               ; preds = %12
  ret void, !dbg !142
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @createRandomArray(i32 noundef %0) #0 !dbg !143 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !146, !DIExpression(), !147)
    #dbg_declare(ptr %3, !148, !DIExpression(), !149)
    #dbg_declare(ptr %4, !150, !DIExpression(), !151)
    #dbg_declare(ptr %5, !152, !DIExpression(), !153)
  %6 = load i32, ptr %2, align 4, !dbg !154
  %7 = add nsw i32 %6, 1, !dbg !155
  store i32 %7, ptr %4, align 4, !dbg !156
  %8 = load i32, ptr %4, align 4, !dbg !157
  %9 = sext i32 %8 to i64, !dbg !157
  %10 = mul i64 %9, 4, !dbg !158
  %11 = call noalias ptr @malloc(i64 noundef %10) #5, !dbg !159
  store ptr %11, ptr %5, align 8, !dbg !160
  store i32 0, ptr %3, align 4, !dbg !161
  br label %12, !dbg !163

12:                                               ; preds = %22, %1
  %13 = load i32, ptr %3, align 4, !dbg !164
  %14 = load i32, ptr %4, align 4, !dbg !166
  %15 = icmp slt i32 %13, %14, !dbg !167
  br i1 %15, label %16, label %25, !dbg !168

16:                                               ; preds = %12
  %17 = load i32, ptr %3, align 4, !dbg !169
  %18 = load ptr, ptr %5, align 8, !dbg !170
  %19 = load i32, ptr %3, align 4, !dbg !171
  %20 = sext i32 %19 to i64, !dbg !170
  %21 = getelementptr inbounds i32, ptr %18, i64 %20, !dbg !170
  store i32 %17, ptr %21, align 4, !dbg !172
  br label %22, !dbg !170

22:                                               ; preds = %16
  %23 = load i32, ptr %3, align 4, !dbg !173
  %24 = add nsw i32 %23, 1, !dbg !173
  store i32 %24, ptr %3, align 4, !dbg !173
  br label %12, !dbg !174, !llvm.loop !175

25:                                               ; preds = %12
  %26 = load i32, ptr %2, align 4, !dbg !177
  %27 = call i32 @randInt(i32 noundef 1, i32 noundef %26), !dbg !178
  %28 = load ptr, ptr %5, align 8, !dbg !179
  %29 = getelementptr inbounds i32, ptr %28, i64 0, !dbg !179
  store i32 %27, ptr %29, align 4, !dbg !180
  %30 = load ptr, ptr %5, align 8, !dbg !181
  %31 = load i32, ptr %4, align 4, !dbg !182
  call void @shuffle(ptr noundef %30, i32 noundef %31), !dbg !183
  %32 = load ptr, ptr %5, align 8, !dbg !184
  ret ptr %32, !dbg !185
}

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @findDuplicate(ptr noundef %0, i32 noundef %1) #0 !dbg !186 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !189, !DIExpression(), !190)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !191, !DIExpression(), !192)
    #dbg_declare(ptr %5, !193, !DIExpression(), !194)
    #dbg_declare(ptr %6, !195, !DIExpression(), !196)
  store i32 0, ptr %6, align 4, !dbg !196
  store i32 0, ptr %5, align 4, !dbg !197
  br label %7, !dbg !199

7:                                                ; preds = %22, %2
  %8 = load i32, ptr %5, align 4, !dbg !200
  %9 = load i32, ptr %4, align 4, !dbg !202
  %10 = icmp slt i32 %8, %9, !dbg !203
  br i1 %10, label %11, label %25, !dbg !204

11:                                               ; preds = %7
  %12 = load i32, ptr %6, align 4, !dbg !205
  %13 = load i32, ptr %5, align 4, !dbg !206
  %14 = add nsw i32 %13, 1, !dbg !207
  %15 = xor i32 %12, %14, !dbg !208
  %16 = load ptr, ptr %3, align 8, !dbg !209
  %17 = load i32, ptr %5, align 4, !dbg !210
  %18 = sext i32 %17 to i64, !dbg !209
  %19 = getelementptr inbounds i32, ptr %16, i64 %18, !dbg !209
  %20 = load i32, ptr %19, align 4, !dbg !209
  %21 = xor i32 %15, %20, !dbg !211
  store i32 %21, ptr %6, align 4, !dbg !212
  br label %22, !dbg !213

22:                                               ; preds = %11
  %23 = load i32, ptr %5, align 4, !dbg !214
  %24 = add nsw i32 %23, 1, !dbg !214
  store i32 %24, ptr %5, align 4, !dbg !214
  br label %7, !dbg !215, !llvm.loop !216

25:                                               ; preds = %7
  %26 = load i32, ptr %4, align 4, !dbg !218
  %27 = load i32, ptr %6, align 4, !dbg !219
  %28 = xor i32 %27, %26, !dbg !219
  store i32 %28, ptr %6, align 4, !dbg !219
  %29 = load i32, ptr %6, align 4, !dbg !220
  ret i32 %29, !dbg !221
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !222 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !223, !DIExpression(), !224)
    #dbg_declare(ptr %3, !225, !DIExpression(), !226)
    #dbg_declare(ptr %4, !227, !DIExpression(), !228)
    #dbg_declare(ptr %5, !229, !DIExpression(), !230)
  call void @srand(i32 noundef 1) #4, !dbg !231
  store i32 0, ptr %2, align 4, !dbg !232
  br label %6, !dbg !234

6:                                                ; preds = %24, %0
  %7 = load i32, ptr %2, align 4, !dbg !235
  %8 = icmp slt i32 %7, 5, !dbg !237
  br i1 %8, label %9, label %27, !dbg !238

9:                                                ; preds = %6
  %10 = call ptr @createRandomArray(i32 noundef 500000), !dbg !239
  store ptr %10, ptr %5, align 8, !dbg !241
  store i32 0, ptr %3, align 4, !dbg !242
  br label %11, !dbg !244

11:                                               ; preds = %17, %9
  %12 = load i32, ptr %3, align 4, !dbg !245
  %13 = icmp slt i32 %12, 200, !dbg !247
  br i1 %13, label %14, label %20, !dbg !248

14:                                               ; preds = %11
  %15 = load ptr, ptr %5, align 8, !dbg !249
  %16 = call i32 @findDuplicate(ptr noundef %15, i32 noundef 500001), !dbg !250
  store i32 %16, ptr %4, align 4, !dbg !251
  br label %17, !dbg !252

17:                                               ; preds = %14
  %18 = load i32, ptr %3, align 4, !dbg !253
  %19 = add nsw i32 %18, 1, !dbg !253
  store i32 %19, ptr %3, align 4, !dbg !253
  br label %11, !dbg !254, !llvm.loop !255

20:                                               ; preds = %11
  %21 = load ptr, ptr %5, align 8, !dbg !257
  call void @free(ptr noundef %21) #4, !dbg !258
  %22 = load i32, ptr %4, align 4, !dbg !259
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %22), !dbg !260
  br label %24, !dbg !261

24:                                               ; preds = %20
  %25 = load i32, ptr %2, align 4, !dbg !262
  %26 = add nsw i32 %25, 1, !dbg !262
  store i32 %26, ptr %2, align 4, !dbg !262
  br label %6, !dbg !263, !llvm.loop !264

27:                                               ; preds = %6
  ret i32 0, !dbg !266
}

; Function Attrs: nounwind
declare void @free(ptr noundef) #2

declare i32 @printf(ptr noundef, ...) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { nounwind allocsize(0) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "next", scope: !2, file: !3, line: 13, type: !15, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !8, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c", directory: ".", checksumkind: CSK_MD5, checksum: "491c94ca8577a4da560228ecb99f2abc")
!4 = !{!5, !6, !7}
!5 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !6, size: 64)
!8 = !{!9, !0}
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !3, line: 80, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 168, elements: !13)
!12 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!13 = !{!14}
!14 = !DISubrange(count: 21)
!15 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "rand", scope: !3, file: !3, line: 15, type: !24, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2)
!24 = !DISubroutineType(types: !25)
!25 = !{!6}
!26 = !DILocation(line: 16, column: 12, scope: !23)
!27 = !DILocation(line: 16, column: 17, scope: !23)
!28 = !DILocation(line: 16, column: 30, scope: !23)
!29 = !DILocation(line: 16, column: 10, scope: !23)
!30 = !DILocation(line: 17, column: 27, scope: !23)
!31 = !DILocation(line: 17, column: 32, scope: !23)
!32 = !DILocation(line: 17, column: 12, scope: !23)
!33 = !DILocation(line: 17, column: 41, scope: !23)
!34 = !DILocation(line: 17, column: 51, scope: !23)
!35 = !DILocation(line: 17, column: 5, scope: !23)
!36 = distinct !DISubprogram(name: "srand", scope: !3, file: !3, line: 20, type: !37, scopeLine: 20, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !39)
!37 = !DISubroutineType(types: !38)
!38 = !{null, !5}
!39 = !{}
!40 = !DILocalVariable(name: "seed", arg: 1, scope: !36, file: !3, line: 20, type: !5)
!41 = !DILocation(line: 20, column: 26, scope: !36)
!42 = !DILocation(line: 21, column: 12, scope: !36)
!43 = !DILocation(line: 21, column: 10, scope: !36)
!44 = !DILocation(line: 22, column: 1, scope: !36)
!45 = distinct !DISubprogram(name: "randInt", scope: !3, file: !3, line: 25, type: !46, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !39)
!46 = !DISubroutineType(types: !47)
!47 = !{!6, !6, !6}
!48 = !DILocalVariable(name: "min", arg: 1, scope: !45, file: !3, line: 25, type: !6)
!49 = !DILocation(line: 25, column: 17, scope: !45)
!50 = !DILocalVariable(name: "max", arg: 2, scope: !45, file: !3, line: 25, type: !6)
!51 = !DILocation(line: 25, column: 26, scope: !45)
!52 = !DILocalVariable(name: "k", scope: !45, file: !3, line: 26, type: !6)
!53 = !DILocation(line: 26, column: 9, scope: !45)
!54 = !DILocalVariable(name: "n", scope: !45, file: !3, line: 26, type: !6)
!55 = !DILocation(line: 26, column: 12, scope: !45)
!56 = !DILocation(line: 27, column: 10, scope: !45)
!57 = !DILocation(line: 27, column: 16, scope: !45)
!58 = !DILocation(line: 27, column: 14, scope: !45)
!59 = !DILocation(line: 27, column: 21, scope: !45)
!60 = !DILocation(line: 27, column: 7, scope: !45)
!61 = !DILocation(line: 28, column: 15, scope: !45)
!62 = !DILocation(line: 28, column: 20, scope: !45)
!63 = !DILocation(line: 28, column: 27, scope: !45)
!64 = !DILocation(line: 28, column: 17, scope: !45)
!65 = !DILocation(line: 28, column: 9, scope: !45)
!66 = !DILocation(line: 28, column: 7, scope: !45)
!67 = !DILocation(line: 29, column: 13, scope: !45)
!68 = !DILocation(line: 29, column: 18, scope: !45)
!69 = !DILocation(line: 29, column: 15, scope: !45)
!70 = !DILocation(line: 29, column: 12, scope: !45)
!71 = !DILocation(line: 29, column: 23, scope: !45)
!72 = !DILocation(line: 29, column: 27, scope: !45)
!73 = !DILocation(line: 29, column: 25, scope: !45)
!74 = !DILocation(line: 29, column: 31, scope: !45)
!75 = !DILocation(line: 29, column: 37, scope: !45)
!76 = !DILocation(line: 29, column: 41, scope: !45)
!77 = !DILocation(line: 29, column: 39, scope: !45)
!78 = !DILocation(line: 29, column: 5, scope: !45)
!79 = distinct !DISubprogram(name: "shuffle", scope: !3, file: !3, line: 32, type: !80, scopeLine: 32, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !39)
!80 = !DISubroutineType(types: !81)
!81 = !{null, !7, !6}
!82 = !DILocalVariable(name: "items", arg: 1, scope: !79, file: !3, line: 32, type: !7)
!83 = !DILocation(line: 32, column: 19, scope: !79)
!84 = !DILocalVariable(name: "len", arg: 2, scope: !79, file: !3, line: 32, type: !6)
!85 = !DILocation(line: 32, column: 30, scope: !79)
!86 = !DILocalVariable(name: "j", scope: !79, file: !3, line: 33, type: !87)
!87 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !88, line: 18, baseType: !89)
!88 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!89 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!90 = !DILocation(line: 33, column: 12, scope: !79)
!91 = !DILocalVariable(name: "k", scope: !79, file: !3, line: 33, type: !87)
!92 = !DILocation(line: 33, column: 15, scope: !79)
!93 = !DILocalVariable(name: "i", scope: !79, file: !3, line: 33, type: !87)
!94 = !DILocation(line: 33, column: 18, scope: !79)
!95 = !DILocalVariable(name: "aux", scope: !79, file: !3, line: 34, type: !6)
!96 = !DILocation(line: 34, column: 9, scope: !79)
!97 = !DILocation(line: 36, column: 13, scope: !98)
!98 = distinct !DILexicalBlock(scope: !79, file: !3, line: 36, column: 5)
!99 = !DILocation(line: 36, column: 16, scope: !98)
!100 = !DILocation(line: 36, column: 11, scope: !98)
!101 = !DILocation(line: 36, column: 9, scope: !98)
!102 = !DILocation(line: 36, column: 20, scope: !103)
!103 = distinct !DILexicalBlock(scope: !98, file: !3, line: 36, column: 5)
!104 = !DILocation(line: 36, column: 22, scope: !103)
!105 = !DILocation(line: 36, column: 5, scope: !98)
!106 = !DILocation(line: 37, column: 20, scope: !107)
!107 = distinct !DILexicalBlock(scope: !103, file: !3, line: 36, column: 32)
!108 = !DILocation(line: 37, column: 22, scope: !107)
!109 = !DILocation(line: 37, column: 19, scope: !107)
!110 = !DILocation(line: 37, column: 30, scope: !107)
!111 = !DILocation(line: 37, column: 37, scope: !107)
!112 = !DILocation(line: 37, column: 27, scope: !107)
!113 = !DILocation(line: 37, column: 13, scope: !107)
!114 = !DILocation(line: 37, column: 11, scope: !107)
!115 = !DILocation(line: 38, column: 14, scope: !107)
!116 = !DILocation(line: 38, column: 20, scope: !107)
!117 = !DILocation(line: 38, column: 22, scope: !107)
!118 = !DILocation(line: 38, column: 16, scope: !107)
!119 = !DILocation(line: 38, column: 13, scope: !107)
!120 = !DILocation(line: 38, column: 30, scope: !107)
!121 = !DILocation(line: 38, column: 32, scope: !107)
!122 = !DILocation(line: 38, column: 38, scope: !107)
!123 = !DILocation(line: 38, column: 11, scope: !107)
!124 = !DILocation(line: 40, column: 15, scope: !107)
!125 = !DILocation(line: 40, column: 21, scope: !107)
!126 = !DILocation(line: 40, column: 13, scope: !107)
!127 = !DILocation(line: 41, column: 20, scope: !107)
!128 = !DILocation(line: 41, column: 26, scope: !107)
!129 = !DILocation(line: 41, column: 9, scope: !107)
!130 = !DILocation(line: 41, column: 15, scope: !107)
!131 = !DILocation(line: 41, column: 18, scope: !107)
!132 = !DILocation(line: 42, column: 20, scope: !107)
!133 = !DILocation(line: 42, column: 9, scope: !107)
!134 = !DILocation(line: 42, column: 15, scope: !107)
!135 = !DILocation(line: 42, column: 18, scope: !107)
!136 = !DILocation(line: 43, column: 5, scope: !107)
!137 = !DILocation(line: 36, column: 27, scope: !103)
!138 = !DILocation(line: 36, column: 5, scope: !103)
!139 = distinct !{!139, !105, !140, !141}
!140 = !DILocation(line: 43, column: 5, scope: !98)
!141 = !{!"llvm.loop.mustprogress"}
!142 = !DILocation(line: 44, column: 1, scope: !79)
!143 = distinct !DISubprogram(name: "createRandomArray", scope: !3, file: !3, line: 46, type: !144, scopeLine: 46, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !39)
!144 = !DISubroutineType(types: !145)
!145 = !{!7, !6}
!146 = !DILocalVariable(name: "size", arg: 1, scope: !143, file: !3, line: 46, type: !6)
!147 = !DILocation(line: 46, column: 28, scope: !143)
!148 = !DILocalVariable(name: "i", scope: !143, file: !3, line: 47, type: !6)
!149 = !DILocation(line: 47, column: 9, scope: !143)
!150 = !DILocalVariable(name: "len", scope: !143, file: !3, line: 47, type: !6)
!151 = !DILocation(line: 47, column: 12, scope: !143)
!152 = !DILocalVariable(name: "result", scope: !143, file: !3, line: 48, type: !7)
!153 = !DILocation(line: 48, column: 10, scope: !143)
!154 = !DILocation(line: 50, column: 11, scope: !143)
!155 = !DILocation(line: 50, column: 16, scope: !143)
!156 = !DILocation(line: 50, column: 9, scope: !143)
!157 = !DILocation(line: 51, column: 27, scope: !143)
!158 = !DILocation(line: 51, column: 31, scope: !143)
!159 = !DILocation(line: 51, column: 20, scope: !143)
!160 = !DILocation(line: 51, column: 12, scope: !143)
!161 = !DILocation(line: 52, column: 12, scope: !162)
!162 = distinct !DILexicalBlock(scope: !143, file: !3, line: 52, column: 5)
!163 = !DILocation(line: 52, column: 10, scope: !162)
!164 = !DILocation(line: 52, column: 17, scope: !165)
!165 = distinct !DILexicalBlock(scope: !162, file: !3, line: 52, column: 5)
!166 = !DILocation(line: 52, column: 21, scope: !165)
!167 = !DILocation(line: 52, column: 19, scope: !165)
!168 = !DILocation(line: 52, column: 5, scope: !162)
!169 = !DILocation(line: 53, column: 21, scope: !165)
!170 = !DILocation(line: 53, column: 9, scope: !165)
!171 = !DILocation(line: 53, column: 16, scope: !165)
!172 = !DILocation(line: 53, column: 19, scope: !165)
!173 = !DILocation(line: 52, column: 27, scope: !165)
!174 = !DILocation(line: 52, column: 5, scope: !165)
!175 = distinct !{!175, !168, !176, !141}
!176 = !DILocation(line: 53, column: 21, scope: !162)
!177 = !DILocation(line: 54, column: 28, scope: !143)
!178 = !DILocation(line: 54, column: 17, scope: !143)
!179 = !DILocation(line: 54, column: 5, scope: !143)
!180 = !DILocation(line: 54, column: 15, scope: !143)
!181 = !DILocation(line: 55, column: 13, scope: !143)
!182 = !DILocation(line: 55, column: 21, scope: !143)
!183 = !DILocation(line: 55, column: 5, scope: !143)
!184 = !DILocation(line: 56, column: 12, scope: !143)
!185 = !DILocation(line: 56, column: 5, scope: !143)
!186 = distinct !DISubprogram(name: "findDuplicate", scope: !3, file: !3, line: 59, type: !187, scopeLine: 59, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !39)
!187 = !DISubroutineType(types: !188)
!188 = !{!6, !7, !6}
!189 = !DILocalVariable(name: "data", arg: 1, scope: !186, file: !3, line: 59, type: !7)
!190 = !DILocation(line: 59, column: 24, scope: !186)
!191 = !DILocalVariable(name: "len", arg: 2, scope: !186, file: !3, line: 59, type: !6)
!192 = !DILocation(line: 59, column: 34, scope: !186)
!193 = !DILocalVariable(name: "i", scope: !186, file: !3, line: 60, type: !6)
!194 = !DILocation(line: 60, column: 9, scope: !186)
!195 = !DILocalVariable(name: "result", scope: !186, file: !3, line: 61, type: !6)
!196 = !DILocation(line: 61, column: 9, scope: !186)
!197 = !DILocation(line: 63, column: 12, scope: !198)
!198 = distinct !DILexicalBlock(scope: !186, file: !3, line: 63, column: 5)
!199 = !DILocation(line: 63, column: 10, scope: !198)
!200 = !DILocation(line: 63, column: 17, scope: !201)
!201 = distinct !DILexicalBlock(scope: !198, file: !3, line: 63, column: 5)
!202 = !DILocation(line: 63, column: 21, scope: !201)
!203 = !DILocation(line: 63, column: 19, scope: !201)
!204 = !DILocation(line: 63, column: 5, scope: !198)
!205 = !DILocation(line: 64, column: 18, scope: !201)
!206 = !DILocation(line: 64, column: 28, scope: !201)
!207 = !DILocation(line: 64, column: 30, scope: !201)
!208 = !DILocation(line: 64, column: 25, scope: !201)
!209 = !DILocation(line: 64, column: 37, scope: !201)
!210 = !DILocation(line: 64, column: 42, scope: !201)
!211 = !DILocation(line: 64, column: 35, scope: !201)
!212 = !DILocation(line: 64, column: 16, scope: !201)
!213 = !DILocation(line: 64, column: 9, scope: !201)
!214 = !DILocation(line: 63, column: 27, scope: !201)
!215 = !DILocation(line: 63, column: 5, scope: !201)
!216 = distinct !{!216, !204, !217, !141}
!217 = !DILocation(line: 64, column: 43, scope: !198)
!218 = !DILocation(line: 65, column: 15, scope: !186)
!219 = !DILocation(line: 65, column: 12, scope: !186)
!220 = !DILocation(line: 66, column: 12, scope: !186)
!221 = !DILocation(line: 66, column: 5, scope: !186)
!222 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 69, type: !24, scopeLine: 69, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !39)
!223 = !DILocalVariable(name: "i", scope: !222, file: !3, line: 70, type: !6)
!224 = !DILocation(line: 70, column: 9, scope: !222)
!225 = !DILocalVariable(name: "j", scope: !222, file: !3, line: 70, type: !6)
!226 = !DILocation(line: 70, column: 12, scope: !222)
!227 = !DILocalVariable(name: "duplicate", scope: !222, file: !3, line: 70, type: !6)
!228 = !DILocation(line: 70, column: 15, scope: !222)
!229 = !DILocalVariable(name: "rndArr", scope: !222, file: !3, line: 71, type: !7)
!230 = !DILocation(line: 71, column: 10, scope: !222)
!231 = !DILocation(line: 73, column: 5, scope: !222)
!232 = !DILocation(line: 75, column: 9, scope: !233)
!233 = distinct !DILexicalBlock(scope: !222, file: !3, line: 75, column: 2)
!234 = !DILocation(line: 75, column: 7, scope: !233)
!235 = !DILocation(line: 75, column: 14, scope: !236)
!236 = distinct !DILexicalBlock(scope: !233, file: !3, line: 75, column: 2)
!237 = !DILocation(line: 75, column: 16, scope: !236)
!238 = !DILocation(line: 75, column: 2, scope: !233)
!239 = !DILocation(line: 76, column: 12, scope: !240)
!240 = distinct !DILexicalBlock(scope: !236, file: !3, line: 75, column: 32)
!241 = !DILocation(line: 76, column: 10, scope: !240)
!242 = !DILocation(line: 77, column: 10, scope: !243)
!243 = distinct !DILexicalBlock(scope: !240, file: !3, line: 77, column: 3)
!244 = !DILocation(line: 77, column: 8, scope: !243)
!245 = !DILocation(line: 77, column: 15, scope: !246)
!246 = distinct !DILexicalBlock(scope: !243, file: !3, line: 77, column: 3)
!247 = !DILocation(line: 77, column: 17, scope: !246)
!248 = !DILocation(line: 77, column: 3, scope: !243)
!249 = !DILocation(line: 78, column: 30, scope: !246)
!250 = !DILocation(line: 78, column: 16, scope: !246)
!251 = !DILocation(line: 78, column: 14, scope: !246)
!252 = !DILocation(line: 78, column: 4, scope: !246)
!253 = !DILocation(line: 77, column: 29, scope: !246)
!254 = !DILocation(line: 77, column: 3, scope: !246)
!255 = distinct !{!255, !248, !256, !141}
!256 = !DILocation(line: 78, column: 50, scope: !243)
!257 = !DILocation(line: 79, column: 8, scope: !240)
!258 = !DILocation(line: 79, column: 3, scope: !240)
!259 = !DILocation(line: 80, column: 35, scope: !240)
!260 = !DILocation(line: 80, column: 3, scope: !240)
!261 = !DILocation(line: 81, column: 2, scope: !240)
!262 = !DILocation(line: 75, column: 28, scope: !236)
!263 = !DILocation(line: 75, column: 2, scope: !236)
!264 = distinct !{!264, !238, !265, !141}
!265 = !DILocation(line: 81, column: 2, scope: !233)
!266 = !DILocation(line: 83, column: 5, scope: !222)
