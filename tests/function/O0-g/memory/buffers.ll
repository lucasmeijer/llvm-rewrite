; @source: tests/function/src/memory/buffers.c
; @llc: -O0
; @driver: tests/function/src/memory/buffers.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/memory/buffers.c'
source_filename = "tests/function/src/memory/buffers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.pair = type { i32, i64 }

; Function Attrs: noinline nounwind uwtable
define dso_local void @reverse(ptr noundef %0, i64 noundef %1) #0 !dbg !9 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !18, !DIExpression(), !19)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !20, !DIExpression(), !21)
    #dbg_declare(ptr %5, !22, !DIExpression(), !24)
  store i64 0, ptr %5, align 8, !dbg !24
    #dbg_declare(ptr %6, !25, !DIExpression(), !26)
  %8 = load i64, ptr %4, align 8, !dbg !27
  %9 = icmp ne i64 %8, 0, !dbg !27
  br i1 %9, label %10, label %13, !dbg !27

10:                                               ; preds = %2
  %11 = load i64, ptr %4, align 8, !dbg !28
  %12 = sub i64 %11, 1, !dbg !29
  br label %14, !dbg !27

13:                                               ; preds = %2
  br label %14, !dbg !27

14:                                               ; preds = %13, %10
  %15 = phi i64 [ %12, %10 ], [ 0, %13 ], !dbg !27
  store i64 %15, ptr %6, align 8, !dbg !26
  br label %16, !dbg !30

16:                                               ; preds = %36, %14
  %17 = load i64, ptr %5, align 8, !dbg !31
  %18 = load i64, ptr %6, align 8, !dbg !33
  %19 = icmp ult i64 %17, %18, !dbg !34
  br i1 %19, label %20, label %41, !dbg !35

20:                                               ; preds = %16
    #dbg_declare(ptr %7, !36, !DIExpression(), !38)
  %21 = load ptr, ptr %3, align 8, !dbg !39
  %22 = load i64, ptr %5, align 8, !dbg !40
  %23 = getelementptr inbounds nuw i32, ptr %21, i64 %22, !dbg !39
  %24 = load i32, ptr %23, align 4, !dbg !39
  store i32 %24, ptr %7, align 4, !dbg !38
  %25 = load ptr, ptr %3, align 8, !dbg !41
  %26 = load i64, ptr %6, align 8, !dbg !42
  %27 = getelementptr inbounds nuw i32, ptr %25, i64 %26, !dbg !41
  %28 = load i32, ptr %27, align 4, !dbg !41
  %29 = load ptr, ptr %3, align 8, !dbg !43
  %30 = load i64, ptr %5, align 8, !dbg !44
  %31 = getelementptr inbounds nuw i32, ptr %29, i64 %30, !dbg !43
  store i32 %28, ptr %31, align 4, !dbg !45
  %32 = load i32, ptr %7, align 4, !dbg !46
  %33 = load ptr, ptr %3, align 8, !dbg !47
  %34 = load i64, ptr %6, align 8, !dbg !48
  %35 = getelementptr inbounds nuw i32, ptr %33, i64 %34, !dbg !47
  store i32 %32, ptr %35, align 4, !dbg !49
  br label %36, !dbg !50

36:                                               ; preds = %20
  %37 = load i64, ptr %5, align 8, !dbg !51
  %38 = add i64 %37, 1, !dbg !51
  store i64 %38, ptr %5, align 8, !dbg !51
  %39 = load i64, ptr %6, align 8, !dbg !52
  %40 = add i64 %39, -1, !dbg !52
  store i64 %40, ptr %6, align 8, !dbg !52
  br label %16, !dbg !53, !llvm.loop !54

41:                                               ; preds = %16
  ret void, !dbg !57
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @dot(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !58 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !65, !DIExpression(), !66)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !67, !DIExpression(), !68)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !69, !DIExpression(), !70)
    #dbg_declare(ptr %7, !71, !DIExpression(), !72)
  store i64 0, ptr %7, align 8, !dbg !72
    #dbg_declare(ptr %8, !73, !DIExpression(), !75)
  store i32 0, ptr %8, align 4, !dbg !75
  br label %9, !dbg !76

9:                                                ; preds = %30, %3
  %10 = load i32, ptr %8, align 4, !dbg !77
  %11 = load i32, ptr %6, align 4, !dbg !79
  %12 = icmp slt i32 %10, %11, !dbg !80
  br i1 %12, label %13, label %33, !dbg !81

13:                                               ; preds = %9
  %14 = load ptr, ptr %4, align 8, !dbg !82
  %15 = load i32, ptr %8, align 4, !dbg !83
  %16 = sext i32 %15 to i64, !dbg !82
  %17 = getelementptr inbounds i16, ptr %14, i64 %16, !dbg !82
  %18 = load i16, ptr %17, align 2, !dbg !82
  %19 = sext i16 %18 to i32, !dbg !82
  %20 = load ptr, ptr %5, align 8, !dbg !84
  %21 = load i32, ptr %8, align 4, !dbg !85
  %22 = sext i32 %21 to i64, !dbg !84
  %23 = getelementptr inbounds i16, ptr %20, i64 %22, !dbg !84
  %24 = load i16, ptr %23, align 2, !dbg !84
  %25 = sext i16 %24 to i32, !dbg !84
  %26 = mul nsw i32 %19, %25, !dbg !86
  %27 = sext i32 %26 to i64, !dbg !82
  %28 = load i64, ptr %7, align 8, !dbg !87
  %29 = add nsw i64 %28, %27, !dbg !87
  store i64 %29, ptr %7, align 8, !dbg !87
  br label %30, !dbg !88

30:                                               ; preds = %13
  %31 = load i32, ptr %8, align 4, !dbg !89
  %32 = add nsw i32 %31, 1, !dbg !89
  store i32 %32, ptr %8, align 4, !dbg !89
  br label %9, !dbg !90, !llvm.loop !91

33:                                               ; preds = %9
  %34 = load i64, ptr %7, align 8, !dbg !93
  ret i64 %34, !dbg !94
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @prefix_sum(ptr noundef %0, i32 noundef %1) #0 !dbg !95 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !100, !DIExpression(), !101)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !102, !DIExpression(), !103)
    #dbg_declare(ptr %5, !104, !DIExpression(), !106)
  store i32 1, ptr %5, align 4, !dbg !106
  br label %6, !dbg !107

6:                                                ; preds = %23, %2
  %7 = load i32, ptr %5, align 4, !dbg !108
  %8 = load i32, ptr %4, align 4, !dbg !110
  %9 = icmp slt i32 %7, %8, !dbg !111
  br i1 %9, label %10, label %26, !dbg !112

10:                                               ; preds = %6
  %11 = load ptr, ptr %3, align 8, !dbg !113
  %12 = load i32, ptr %5, align 4, !dbg !114
  %13 = sub nsw i32 %12, 1, !dbg !115
  %14 = sext i32 %13 to i64, !dbg !113
  %15 = getelementptr inbounds double, ptr %11, i64 %14, !dbg !113
  %16 = load double, ptr %15, align 8, !dbg !113
  %17 = load ptr, ptr %3, align 8, !dbg !116
  %18 = load i32, ptr %5, align 4, !dbg !117
  %19 = sext i32 %18 to i64, !dbg !116
  %20 = getelementptr inbounds double, ptr %17, i64 %19, !dbg !116
  %21 = load double, ptr %20, align 8, !dbg !118
  %22 = fadd double %21, %16, !dbg !118
  store double %22, ptr %20, align 8, !dbg !118
  br label %23, !dbg !116

23:                                               ; preds = %10
  %24 = load i32, ptr %5, align 4, !dbg !119
  %25 = add nsw i32 %24, 1, !dbg !119
  store i32 %25, ptr %5, align 4, !dbg !119
  br label %6, !dbg !120, !llvm.loop !121

26:                                               ; preds = %6
  ret void, !dbg !123
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @count_byte(ptr noundef %0, i64 noundef %1, i8 noundef zeroext %2) #0 !dbg !124 {
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i8, align 1
  %7 = alloca i64, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !130, !DIExpression(), !131)
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %5, !132, !DIExpression(), !133)
  store i8 %2, ptr %6, align 1
    #dbg_declare(ptr %6, !134, !DIExpression(), !135)
    #dbg_declare(ptr %7, !136, !DIExpression(), !137)
  store i64 0, ptr %7, align 8, !dbg !137
  br label %8, !dbg !138

8:                                                ; preds = %12, %3
  %9 = load i64, ptr %5, align 8, !dbg !139
  %10 = add i64 %9, -1, !dbg !139
  store i64 %10, ptr %5, align 8, !dbg !139
  %11 = icmp ne i64 %9, 0, !dbg !138
  br i1 %11, label %12, label %24, !dbg !138

12:                                               ; preds = %8
  %13 = load ptr, ptr %4, align 8, !dbg !140
  %14 = getelementptr inbounds nuw i8, ptr %13, i32 1, !dbg !140
  store ptr %14, ptr %4, align 8, !dbg !140
  %15 = load i8, ptr %13, align 1, !dbg !141
  %16 = zext i8 %15 to i32, !dbg !141
  %17 = load i8, ptr %6, align 1, !dbg !142
  %18 = zext i8 %17 to i32, !dbg !142
  %19 = icmp eq i32 %16, %18, !dbg !143
  %20 = zext i1 %19 to i32, !dbg !143
  %21 = sext i32 %20 to i64, !dbg !141
  %22 = load i64, ptr %7, align 8, !dbg !144
  %23 = add i64 %22, %21, !dbg !144
  store i64 %23, ptr %7, align 8, !dbg !144
  br label %8, !dbg !138, !llvm.loop !145

24:                                               ; preds = %8
  %25 = load i64, ptr %7, align 8, !dbg !146
  ret i64 %25, !dbg !147
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @transpose4(ptr noundef %0) #0 !dbg !148 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca float, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !156, !DIExpression(), !157)
    #dbg_declare(ptr %3, !158, !DIExpression(), !160)
  store i32 0, ptr %3, align 4, !dbg !160
  br label %6, !dbg !161

6:                                                ; preds = %51, %1
  %7 = load i32, ptr %3, align 4, !dbg !162
  %8 = icmp slt i32 %7, 4, !dbg !164
  br i1 %8, label %9, label %54, !dbg !165

9:                                                ; preds = %6
    #dbg_declare(ptr %4, !166, !DIExpression(), !168)
  %10 = load i32, ptr %3, align 4, !dbg !169
  %11 = add nsw i32 %10, 1, !dbg !170
  store i32 %11, ptr %4, align 4, !dbg !168
  br label %12, !dbg !171

12:                                               ; preds = %47, %9
  %13 = load i32, ptr %4, align 4, !dbg !172
  %14 = icmp slt i32 %13, 4, !dbg !174
  br i1 %14, label %15, label %50, !dbg !175

15:                                               ; preds = %12
    #dbg_declare(ptr %5, !176, !DIExpression(), !178)
  %16 = load ptr, ptr %2, align 8, !dbg !179
  %17 = load i32, ptr %3, align 4, !dbg !180
  %18 = sext i32 %17 to i64, !dbg !179
  %19 = getelementptr inbounds [4 x float], ptr %16, i64 %18, !dbg !179
  %20 = load i32, ptr %4, align 4, !dbg !181
  %21 = sext i32 %20 to i64, !dbg !179
  %22 = getelementptr inbounds [4 x float], ptr %19, i64 0, i64 %21, !dbg !179
  %23 = load float, ptr %22, align 4, !dbg !179
  store float %23, ptr %5, align 4, !dbg !178
  %24 = load ptr, ptr %2, align 8, !dbg !182
  %25 = load i32, ptr %4, align 4, !dbg !183
  %26 = sext i32 %25 to i64, !dbg !182
  %27 = getelementptr inbounds [4 x float], ptr %24, i64 %26, !dbg !182
  %28 = load i32, ptr %3, align 4, !dbg !184
  %29 = sext i32 %28 to i64, !dbg !182
  %30 = getelementptr inbounds [4 x float], ptr %27, i64 0, i64 %29, !dbg !182
  %31 = load float, ptr %30, align 4, !dbg !182
  %32 = load ptr, ptr %2, align 8, !dbg !185
  %33 = load i32, ptr %3, align 4, !dbg !186
  %34 = sext i32 %33 to i64, !dbg !185
  %35 = getelementptr inbounds [4 x float], ptr %32, i64 %34, !dbg !185
  %36 = load i32, ptr %4, align 4, !dbg !187
  %37 = sext i32 %36 to i64, !dbg !185
  %38 = getelementptr inbounds [4 x float], ptr %35, i64 0, i64 %37, !dbg !185
  store float %31, ptr %38, align 4, !dbg !188
  %39 = load float, ptr %5, align 4, !dbg !189
  %40 = load ptr, ptr %2, align 8, !dbg !190
  %41 = load i32, ptr %4, align 4, !dbg !191
  %42 = sext i32 %41 to i64, !dbg !190
  %43 = getelementptr inbounds [4 x float], ptr %40, i64 %42, !dbg !190
  %44 = load i32, ptr %3, align 4, !dbg !192
  %45 = sext i32 %44 to i64, !dbg !190
  %46 = getelementptr inbounds [4 x float], ptr %43, i64 0, i64 %45, !dbg !190
  store float %39, ptr %46, align 4, !dbg !193
  br label %47, !dbg !194

47:                                               ; preds = %15
  %48 = load i32, ptr %4, align 4, !dbg !195
  %49 = add nsw i32 %48, 1, !dbg !195
  store i32 %49, ptr %4, align 4, !dbg !195
  br label %12, !dbg !196, !llvm.loop !197

50:                                               ; preds = %12
  br label %51, !dbg !198

51:                                               ; preds = %50
  %52 = load i32, ptr %3, align 4, !dbg !199
  %53 = add nsw i32 %52, 1, !dbg !199
  store i32 %53, ptr %3, align 4, !dbg !199
  br label %6, !dbg !200, !llvm.loop !201

54:                                               ; preds = %6
  ret void, !dbg !203
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @find(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !204 {
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
    #dbg_declare(ptr %5, !213, !DIExpression(), !214)
  store i32 %1, ptr %6, align 4
    #dbg_declare(ptr %6, !215, !DIExpression(), !216)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !217, !DIExpression(), !218)
    #dbg_declare(ptr %8, !219, !DIExpression(), !221)
  store i32 0, ptr %8, align 4, !dbg !221
  br label %9, !dbg !222

9:                                                ; preds = %30, %3
  %10 = load i32, ptr %8, align 4, !dbg !223
  %11 = load i32, ptr %6, align 4, !dbg !225
  %12 = icmp slt i32 %10, %11, !dbg !226
  br i1 %12, label %13, label %33, !dbg !227

13:                                               ; preds = %9
  %14 = load ptr, ptr %5, align 8, !dbg !228
  %15 = load i32, ptr %8, align 4, !dbg !230
  %16 = sext i32 %15 to i64, !dbg !228
  %17 = getelementptr inbounds %struct.pair, ptr %14, i64 %16, !dbg !228
  %18 = getelementptr inbounds nuw %struct.pair, ptr %17, i32 0, i32 0, !dbg !231
  %19 = load i32, ptr %18, align 8, !dbg !231
  %20 = load i32, ptr %7, align 4, !dbg !232
  %21 = icmp eq i32 %19, %20, !dbg !233
  br i1 %21, label %22, label %29, !dbg !233

22:                                               ; preds = %13
  %23 = load ptr, ptr %5, align 8, !dbg !234
  %24 = load i32, ptr %8, align 4, !dbg !235
  %25 = sext i32 %24 to i64, !dbg !234
  %26 = getelementptr inbounds %struct.pair, ptr %23, i64 %25, !dbg !234
  %27 = getelementptr inbounds nuw %struct.pair, ptr %26, i32 0, i32 1, !dbg !236
  %28 = load i64, ptr %27, align 8, !dbg !236
  store i64 %28, ptr %4, align 8, !dbg !237
  br label %34, !dbg !237

29:                                               ; preds = %13
  br label %30, !dbg !232

30:                                               ; preds = %29
  %31 = load i32, ptr %8, align 4, !dbg !238
  %32 = add nsw i32 %31, 1, !dbg !238
  store i32 %32, ptr %8, align 4, !dbg !238
  br label %9, !dbg !239, !llvm.loop !240

33:                                               ; preds = %9
  store i64 -1, ptr %4, align 8, !dbg !242
  br label %34, !dbg !242

34:                                               ; preds = %33, %22
  %35 = load i64, ptr %4, align 8, !dbg !243
  ret i64 %35, !dbg !243
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/memory/buffers.c", directory: ".", checksumkind: CSK_MD5, checksum: "8285d6ed30acbee4c2c0fba744e80745")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "reverse", scope: !1, file: !1, line: 2, type: !10, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!10 = !DISubroutineType(types: !11)
!11 = !{null, !12, !14}
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !13, size: 64)
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !15, line: 18, baseType: !16)
!15 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!16 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!17 = !{}
!18 = !DILocalVariable(name: "a", arg: 1, scope: !9, file: !1, line: 2, type: !12)
!19 = !DILocation(line: 2, column: 19, scope: !9)
!20 = !DILocalVariable(name: "n", arg: 2, scope: !9, file: !1, line: 2, type: !14)
!21 = !DILocation(line: 2, column: 29, scope: !9)
!22 = !DILocalVariable(name: "i", scope: !23, file: !1, line: 2, type: !14)
!23 = distinct !DILexicalBlock(scope: !9, file: !1, line: 2, column: 34)
!24 = !DILocation(line: 2, column: 46, scope: !23)
!25 = !DILocalVariable(name: "j", scope: !23, file: !1, line: 2, type: !14)
!26 = !DILocation(line: 2, column: 53, scope: !23)
!27 = !DILocation(line: 2, column: 57, scope: !23)
!28 = !DILocation(line: 2, column: 61, scope: !23)
!29 = !DILocation(line: 2, column: 63, scope: !23)
!30 = !DILocation(line: 2, column: 39, scope: !23)
!31 = !DILocation(line: 2, column: 72, scope: !32)
!32 = distinct !DILexicalBlock(scope: !23, file: !1, line: 2, column: 34)
!33 = !DILocation(line: 2, column: 76, scope: !32)
!34 = !DILocation(line: 2, column: 74, scope: !32)
!35 = !DILocation(line: 2, column: 34, scope: !23)
!36 = !DILocalVariable(name: "t", scope: !37, file: !1, line: 2, type: !13)
!37 = distinct !DILexicalBlock(scope: !32, file: !1, line: 2, column: 89)
!38 = !DILocation(line: 2, column: 95, scope: !37)
!39 = !DILocation(line: 2, column: 99, scope: !37)
!40 = !DILocation(line: 2, column: 101, scope: !37)
!41 = !DILocation(line: 2, column: 112, scope: !37)
!42 = !DILocation(line: 2, column: 114, scope: !37)
!43 = !DILocation(line: 2, column: 105, scope: !37)
!44 = !DILocation(line: 2, column: 107, scope: !37)
!45 = !DILocation(line: 2, column: 110, scope: !37)
!46 = !DILocation(line: 2, column: 125, scope: !37)
!47 = !DILocation(line: 2, column: 118, scope: !37)
!48 = !DILocation(line: 2, column: 120, scope: !37)
!49 = !DILocation(line: 2, column: 123, scope: !37)
!50 = !DILocation(line: 2, column: 128, scope: !37)
!51 = !DILocation(line: 2, column: 80, scope: !32)
!52 = !DILocation(line: 2, column: 85, scope: !32)
!53 = !DILocation(line: 2, column: 34, scope: !32)
!54 = distinct !{!54, !35, !55, !56}
!55 = !DILocation(line: 2, column: 128, scope: !23)
!56 = !{!"llvm.loop.mustprogress"}
!57 = !DILocation(line: 2, column: 130, scope: !9)
!58 = distinct !DISubprogram(name: "dot", scope: !1, file: !1, line: 3, type: !59, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!59 = !DISubroutineType(types: !60)
!60 = !{!61, !62, !62, !13}
!61 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!62 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !63, size: 64)
!63 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !64)
!64 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!65 = !DILocalVariable(name: "a", arg: 1, scope: !58, file: !1, line: 3, type: !62)
!66 = !DILocation(line: 3, column: 23, scope: !58)
!67 = !DILocalVariable(name: "b", arg: 2, scope: !58, file: !1, line: 3, type: !62)
!68 = !DILocation(line: 3, column: 39, scope: !58)
!69 = !DILocalVariable(name: "n", arg: 3, scope: !58, file: !1, line: 3, type: !13)
!70 = !DILocation(line: 3, column: 46, scope: !58)
!71 = !DILocalVariable(name: "s", scope: !58, file: !1, line: 3, type: !61)
!72 = !DILocation(line: 3, column: 56, scope: !58)
!73 = !DILocalVariable(name: "i", scope: !74, file: !1, line: 3, type: !13)
!74 = distinct !DILexicalBlock(scope: !58, file: !1, line: 3, column: 63)
!75 = !DILocation(line: 3, column: 72, scope: !74)
!76 = !DILocation(line: 3, column: 68, scope: !74)
!77 = !DILocation(line: 3, column: 79, scope: !78)
!78 = distinct !DILexicalBlock(scope: !74, file: !1, line: 3, column: 63)
!79 = !DILocation(line: 3, column: 83, scope: !78)
!80 = !DILocation(line: 3, column: 81, scope: !78)
!81 = !DILocation(line: 3, column: 63, scope: !74)
!82 = !DILocation(line: 3, column: 96, scope: !78)
!83 = !DILocation(line: 3, column: 98, scope: !78)
!84 = !DILocation(line: 3, column: 103, scope: !78)
!85 = !DILocation(line: 3, column: 105, scope: !78)
!86 = !DILocation(line: 3, column: 101, scope: !78)
!87 = !DILocation(line: 3, column: 93, scope: !78)
!88 = !DILocation(line: 3, column: 91, scope: !78)
!89 = !DILocation(line: 3, column: 87, scope: !78)
!90 = !DILocation(line: 3, column: 63, scope: !78)
!91 = distinct !{!91, !81, !92, !56}
!92 = !DILocation(line: 3, column: 106, scope: !74)
!93 = !DILocation(line: 3, column: 116, scope: !58)
!94 = !DILocation(line: 3, column: 109, scope: !58)
!95 = distinct !DISubprogram(name: "prefix_sum", scope: !1, file: !1, line: 4, type: !96, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!96 = !DISubroutineType(types: !97)
!97 = !{null, !98, !13}
!98 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !99, size: 64)
!99 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!100 = !DILocalVariable(name: "a", arg: 1, scope: !95, file: !1, line: 4, type: !98)
!101 = !DILocation(line: 4, column: 25, scope: !95)
!102 = !DILocalVariable(name: "n", arg: 2, scope: !95, file: !1, line: 4, type: !13)
!103 = !DILocation(line: 4, column: 32, scope: !95)
!104 = !DILocalVariable(name: "i", scope: !105, file: !1, line: 4, type: !13)
!105 = distinct !DILexicalBlock(scope: !95, file: !1, line: 4, column: 37)
!106 = !DILocation(line: 4, column: 46, scope: !105)
!107 = !DILocation(line: 4, column: 42, scope: !105)
!108 = !DILocation(line: 4, column: 53, scope: !109)
!109 = distinct !DILexicalBlock(scope: !105, file: !1, line: 4, column: 37)
!110 = !DILocation(line: 4, column: 57, scope: !109)
!111 = !DILocation(line: 4, column: 55, scope: !109)
!112 = !DILocation(line: 4, column: 37, scope: !105)
!113 = !DILocation(line: 4, column: 73, scope: !109)
!114 = !DILocation(line: 4, column: 75, scope: !109)
!115 = !DILocation(line: 4, column: 77, scope: !109)
!116 = !DILocation(line: 4, column: 65, scope: !109)
!117 = !DILocation(line: 4, column: 67, scope: !109)
!118 = !DILocation(line: 4, column: 70, scope: !109)
!119 = !DILocation(line: 4, column: 61, scope: !109)
!120 = !DILocation(line: 4, column: 37, scope: !109)
!121 = distinct !{!121, !112, !122, !56}
!122 = !DILocation(line: 4, column: 80, scope: !105)
!123 = !DILocation(line: 4, column: 83, scope: !95)
!124 = distinct !DISubprogram(name: "count_byte", scope: !1, file: !1, line: 5, type: !125, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!125 = !DISubroutineType(types: !126)
!126 = !{!14, !127, !14, !129}
!127 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !128, size: 64)
!128 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !129)
!129 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!130 = !DILocalVariable(name: "p", arg: 1, scope: !124, file: !1, line: 5, type: !127)
!131 = !DILocation(line: 5, column: 40, scope: !124)
!132 = !DILocalVariable(name: "n", arg: 2, scope: !124, file: !1, line: 5, type: !14)
!133 = !DILocation(line: 5, column: 50, scope: !124)
!134 = !DILocalVariable(name: "c", arg: 3, scope: !124, file: !1, line: 5, type: !129)
!135 = !DILocation(line: 5, column: 67, scope: !124)
!136 = !DILocalVariable(name: "k", scope: !124, file: !1, line: 5, type: !14)
!137 = !DILocation(line: 5, column: 79, scope: !124)
!138 = !DILocation(line: 5, column: 86, scope: !124)
!139 = !DILocation(line: 5, column: 94, scope: !124)
!140 = !DILocation(line: 5, column: 105, scope: !124)
!141 = !DILocation(line: 5, column: 103, scope: !124)
!142 = !DILocation(line: 5, column: 111, scope: !124)
!143 = !DILocation(line: 5, column: 108, scope: !124)
!144 = !DILocation(line: 5, column: 100, scope: !124)
!145 = distinct !{!145, !138, !142, !56}
!146 = !DILocation(line: 5, column: 121, scope: !124)
!147 = !DILocation(line: 5, column: 114, scope: !124)
!148 = distinct !DISubprogram(name: "transpose4", scope: !1, file: !1, line: 6, type: !149, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!149 = !DISubroutineType(types: !150)
!150 = !{null, !151}
!151 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !152, size: 64)
!152 = !DICompositeType(tag: DW_TAG_array_type, baseType: !153, size: 128, elements: !154)
!153 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!154 = !{!155}
!155 = !DISubrange(count: 4)
!156 = !DILocalVariable(name: "m", arg: 1, scope: !148, file: !1, line: 6, type: !151)
!157 = !DILocation(line: 6, column: 23, scope: !148)
!158 = !DILocalVariable(name: "i", scope: !159, file: !1, line: 6, type: !13)
!159 = distinct !DILexicalBlock(scope: !148, file: !1, line: 6, column: 34)
!160 = !DILocation(line: 6, column: 43, scope: !159)
!161 = !DILocation(line: 6, column: 39, scope: !159)
!162 = !DILocation(line: 6, column: 50, scope: !163)
!163 = distinct !DILexicalBlock(scope: !159, file: !1, line: 6, column: 34)
!164 = !DILocation(line: 6, column: 52, scope: !163)
!165 = !DILocation(line: 6, column: 34, scope: !159)
!166 = !DILocalVariable(name: "j", scope: !167, file: !1, line: 6, type: !13)
!167 = distinct !DILexicalBlock(scope: !163, file: !1, line: 6, column: 62)
!168 = !DILocation(line: 6, column: 71, scope: !167)
!169 = !DILocation(line: 6, column: 75, scope: !167)
!170 = !DILocation(line: 6, column: 77, scope: !167)
!171 = !DILocation(line: 6, column: 67, scope: !167)
!172 = !DILocation(line: 6, column: 82, scope: !173)
!173 = distinct !DILexicalBlock(scope: !167, file: !1, line: 6, column: 62)
!174 = !DILocation(line: 6, column: 84, scope: !173)
!175 = !DILocation(line: 6, column: 62, scope: !167)
!176 = !DILocalVariable(name: "t", scope: !177, file: !1, line: 6, type: !153)
!177 = distinct !DILexicalBlock(scope: !173, file: !1, line: 6, column: 94)
!178 = !DILocation(line: 6, column: 102, scope: !177)
!179 = !DILocation(line: 6, column: 106, scope: !177)
!180 = !DILocation(line: 6, column: 108, scope: !177)
!181 = !DILocation(line: 6, column: 111, scope: !177)
!182 = !DILocation(line: 6, column: 125, scope: !177)
!183 = !DILocation(line: 6, column: 127, scope: !177)
!184 = !DILocation(line: 6, column: 130, scope: !177)
!185 = !DILocation(line: 6, column: 115, scope: !177)
!186 = !DILocation(line: 6, column: 117, scope: !177)
!187 = !DILocation(line: 6, column: 120, scope: !177)
!188 = !DILocation(line: 6, column: 123, scope: !177)
!189 = !DILocation(line: 6, column: 144, scope: !177)
!190 = !DILocation(line: 6, column: 134, scope: !177)
!191 = !DILocation(line: 6, column: 136, scope: !177)
!192 = !DILocation(line: 6, column: 139, scope: !177)
!193 = !DILocation(line: 6, column: 142, scope: !177)
!194 = !DILocation(line: 6, column: 147, scope: !177)
!195 = !DILocation(line: 6, column: 90, scope: !173)
!196 = !DILocation(line: 6, column: 62, scope: !173)
!197 = distinct !{!197, !175, !198, !56}
!198 = !DILocation(line: 6, column: 147, scope: !167)
!199 = !DILocation(line: 6, column: 58, scope: !163)
!200 = !DILocation(line: 6, column: 34, scope: !163)
!201 = distinct !{!201, !165, !202, !56}
!202 = !DILocation(line: 6, column: 147, scope: !159)
!203 = !DILocation(line: 6, column: 149, scope: !148)
!204 = distinct !DISubprogram(name: "find", scope: !1, file: !1, line: 8, type: !205, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!205 = !DISubroutineType(types: !206)
!206 = !{!61, !207, !13, !13}
!207 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !208, size: 64)
!208 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !209)
!209 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "pair", file: !1, line: 7, size: 128, elements: !210)
!210 = !{!211, !212}
!211 = !DIDerivedType(tag: DW_TAG_member, name: "key", scope: !209, file: !1, line: 7, baseType: !13, size: 32)
!212 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !209, file: !1, line: 7, baseType: !61, size: 64, offset: 64)
!213 = !DILocalVariable(name: "ps", arg: 1, scope: !204, file: !1, line: 8, type: !207)
!214 = !DILocation(line: 8, column: 30, scope: !204)
!215 = !DILocalVariable(name: "n", arg: 2, scope: !204, file: !1, line: 8, type: !13)
!216 = !DILocation(line: 8, column: 38, scope: !204)
!217 = !DILocalVariable(name: "key", arg: 3, scope: !204, file: !1, line: 8, type: !13)
!218 = !DILocation(line: 8, column: 45, scope: !204)
!219 = !DILocalVariable(name: "i", scope: !220, file: !1, line: 8, type: !13)
!220 = distinct !DILexicalBlock(scope: !204, file: !1, line: 8, column: 52)
!221 = !DILocation(line: 8, column: 61, scope: !220)
!222 = !DILocation(line: 8, column: 57, scope: !220)
!223 = !DILocation(line: 8, column: 68, scope: !224)
!224 = distinct !DILexicalBlock(scope: !220, file: !1, line: 8, column: 52)
!225 = !DILocation(line: 8, column: 72, scope: !224)
!226 = !DILocation(line: 8, column: 70, scope: !224)
!227 = !DILocation(line: 8, column: 52, scope: !220)
!228 = !DILocation(line: 8, column: 84, scope: !229)
!229 = distinct !DILexicalBlock(scope: !224, file: !1, line: 8, column: 84)
!230 = !DILocation(line: 8, column: 87, scope: !229)
!231 = !DILocation(line: 8, column: 90, scope: !229)
!232 = !DILocation(line: 8, column: 97, scope: !229)
!233 = !DILocation(line: 8, column: 94, scope: !229)
!234 = !DILocation(line: 8, column: 109, scope: !229)
!235 = !DILocation(line: 8, column: 112, scope: !229)
!236 = !DILocation(line: 8, column: 115, scope: !229)
!237 = !DILocation(line: 8, column: 102, scope: !229)
!238 = !DILocation(line: 8, column: 76, scope: !224)
!239 = !DILocation(line: 8, column: 52, scope: !224)
!240 = distinct !{!240, !227, !241, !56}
!241 = !DILocation(line: 8, column: 115, scope: !220)
!242 = !DILocation(line: 8, column: 120, scope: !204)
!243 = !DILocation(line: 8, column: 131, scope: !204)
