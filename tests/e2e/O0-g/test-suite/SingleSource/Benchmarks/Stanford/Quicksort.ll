; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Quicksort.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Quicksort.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Quicksort.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.element = type { i32, i32 }
%struct.complex = type { float, float }

@seed = dso_local global i64 0, align 8, !dbg !0
@biggest = dso_local global i32 0, align 4, !dbg !100
@littlest = dso_local global i32 0, align 4, !dbg !102
@sortlist = dso_local global [5001 x i32] zeroinitializer, align 16, !dbg !95
@.str = private unnamed_addr constant [18 x i8] c" Error in Quick.\0A\00", align 1, !dbg !7
@.str.1 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !13
@value = dso_local global float 0.000000e+00, align 4, !dbg !18
@fixed = dso_local global float 0.000000e+00, align 4, !dbg !21
@floated = dso_local global float 0.000000e+00, align 4, !dbg !23
@permarray = dso_local global [11 x i32] zeroinitializer, align 16, !dbg !25
@pctr = dso_local global i32 0, align 4, !dbg !30
@tree = dso_local global ptr null, align 8, !dbg !33
@stack = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !41
@cellspace = dso_local global [19 x %struct.element] zeroinitializer, align 16, !dbg !44
@freelist = dso_local global i32 0, align 4, !dbg !53
@movesdone = dso_local global i32 0, align 4, !dbg !55
@ima = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !57
@imb = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !62
@imr = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !64
@rma = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !66
@rmb = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !69
@rmr = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !71
@piececount = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !73
@class = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !75
@piecemax = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !80
@puzzl = dso_local global [512 x i32] zeroinitializer, align 16, !dbg !82
@p = dso_local global [13 x [512 x i32]] zeroinitializer, align 16, !dbg !87
@n = dso_local global i32 0, align 4, !dbg !91
@kount = dso_local global i32 0, align 4, !dbg !93
@top = dso_local global i32 0, align 4, !dbg !104
@z = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !106
@w = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !115
@e = dso_local global [130 x %struct.complex] zeroinitializer, align 16, !dbg !117
@zr = dso_local global float 0.000000e+00, align 4, !dbg !122
@zi = dso_local global float 0.000000e+00, align 4, !dbg !124

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initrand() #0 !dbg !134 {
  store i64 74755, ptr @seed, align 8, !dbg !137
  ret void, !dbg !138
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !139 {
  %1 = load i64, ptr @seed, align 8, !dbg !141
  %2 = mul nsw i64 %1, 1309, !dbg !142
  %3 = add nsw i64 %2, 13849, !dbg !143
  %4 = and i64 %3, 65535, !dbg !144
  store i64 %4, ptr @seed, align 8, !dbg !145
  %5 = load i64, ptr @seed, align 8, !dbg !146
  %6 = trunc i64 %5 to i32, !dbg !147
  ret i32 %6, !dbg !148
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initarr() #0 !dbg !149 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
    #dbg_declare(ptr %1, !151, !DIExpression(), !152)
    #dbg_declare(ptr %2, !153, !DIExpression(), !154)
  call void @Initrand(), !dbg !155
  store i32 0, ptr @biggest, align 4, !dbg !156
  store i32 0, ptr @littlest, align 4, !dbg !157
  store i32 1, ptr %1, align 4, !dbg !158
  br label %3, !dbg !160

3:                                                ; preds = %44, %0
  %4 = load i32, ptr %1, align 4, !dbg !161
  %5 = icmp sle i32 %4, 5000, !dbg !163
  br i1 %5, label %6, label %47, !dbg !164

6:                                                ; preds = %3
  %7 = call i32 @Rand(), !dbg !165
  %8 = sext i32 %7 to i64, !dbg !165
  store i64 %8, ptr %2, align 8, !dbg !167
  %9 = load i64, ptr %2, align 8, !dbg !168
  %10 = load i64, ptr %2, align 8, !dbg !169
  %11 = sdiv i64 %10, 100000, !dbg !170
  %12 = mul nsw i64 %11, 100000, !dbg !171
  %13 = sub nsw i64 %9, %12, !dbg !172
  %14 = sub nsw i64 %13, 50000, !dbg !173
  %15 = trunc i64 %14 to i32, !dbg !174
  %16 = load i32, ptr %1, align 4, !dbg !175
  %17 = sext i32 %16 to i64, !dbg !176
  %18 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %17, !dbg !176
  store i32 %15, ptr %18, align 4, !dbg !177
  %19 = load i32, ptr %1, align 4, !dbg !178
  %20 = sext i32 %19 to i64, !dbg !180
  %21 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %20, !dbg !180
  %22 = load i32, ptr %21, align 4, !dbg !180
  %23 = load i32, ptr @biggest, align 4, !dbg !181
  %24 = icmp sgt i32 %22, %23, !dbg !182
  br i1 %24, label %25, label %30, !dbg !182

25:                                               ; preds = %6
  %26 = load i32, ptr %1, align 4, !dbg !183
  %27 = sext i32 %26 to i64, !dbg !184
  %28 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %27, !dbg !184
  %29 = load i32, ptr %28, align 4, !dbg !184
  store i32 %29, ptr @biggest, align 4, !dbg !185
  br label %43, !dbg !186

30:                                               ; preds = %6
  %31 = load i32, ptr %1, align 4, !dbg !187
  %32 = sext i32 %31 to i64, !dbg !189
  %33 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %32, !dbg !189
  %34 = load i32, ptr %33, align 4, !dbg !189
  %35 = load i32, ptr @littlest, align 4, !dbg !190
  %36 = icmp slt i32 %34, %35, !dbg !191
  br i1 %36, label %37, label %42, !dbg !191

37:                                               ; preds = %30
  %38 = load i32, ptr %1, align 4, !dbg !192
  %39 = sext i32 %38 to i64, !dbg !193
  %40 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %39, !dbg !193
  %41 = load i32, ptr %40, align 4, !dbg !193
  store i32 %41, ptr @littlest, align 4, !dbg !194
  br label %42, !dbg !195

42:                                               ; preds = %37, %30
  br label %43

43:                                               ; preds = %42, %25
  br label %44, !dbg !196

44:                                               ; preds = %43
  %45 = load i32, ptr %1, align 4, !dbg !197
  %46 = add nsw i32 %45, 1, !dbg !197
  store i32 %46, ptr %1, align 4, !dbg !197
  br label %3, !dbg !198, !llvm.loop !199

47:                                               ; preds = %3
  ret void, !dbg !202
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Quicksort(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !203 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !207, !DIExpression(), !208)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !209, !DIExpression(), !210)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !211, !DIExpression(), !212)
    #dbg_declare(ptr %7, !213, !DIExpression(), !214)
    #dbg_declare(ptr %8, !215, !DIExpression(), !216)
    #dbg_declare(ptr %9, !217, !DIExpression(), !218)
    #dbg_declare(ptr %10, !219, !DIExpression(), !220)
  %11 = load i32, ptr %5, align 4, !dbg !221
  store i32 %11, ptr %7, align 4, !dbg !222
  %12 = load i32, ptr %6, align 4, !dbg !223
  store i32 %12, ptr %8, align 4, !dbg !224
  %13 = load ptr, ptr %4, align 8, !dbg !225
  %14 = load i32, ptr %5, align 4, !dbg !226
  %15 = load i32, ptr %6, align 4, !dbg !227
  %16 = add nsw i32 %14, %15, !dbg !228
  %17 = sdiv i32 %16, 2, !dbg !229
  %18 = sext i32 %17 to i64, !dbg !225
  %19 = getelementptr inbounds i32, ptr %13, i64 %18, !dbg !225
  %20 = load i32, ptr %19, align 4, !dbg !225
  store i32 %20, ptr %9, align 4, !dbg !230
  br label %21, !dbg !231

21:                                               ; preds = %74, %3
  br label %22, !dbg !232

22:                                               ; preds = %30, %21
  %23 = load ptr, ptr %4, align 8, !dbg !234
  %24 = load i32, ptr %7, align 4, !dbg !235
  %25 = sext i32 %24 to i64, !dbg !234
  %26 = getelementptr inbounds i32, ptr %23, i64 %25, !dbg !234
  %27 = load i32, ptr %26, align 4, !dbg !234
  %28 = load i32, ptr %9, align 4, !dbg !236
  %29 = icmp slt i32 %27, %28, !dbg !237
  br i1 %29, label %30, label %33, !dbg !232

30:                                               ; preds = %22
  %31 = load i32, ptr %7, align 4, !dbg !238
  %32 = add nsw i32 %31, 1, !dbg !239
  store i32 %32, ptr %7, align 4, !dbg !240
  br label %22, !dbg !232, !llvm.loop !241

33:                                               ; preds = %22
  br label %34, !dbg !243

34:                                               ; preds = %42, %33
  %35 = load i32, ptr %9, align 4, !dbg !244
  %36 = load ptr, ptr %4, align 8, !dbg !245
  %37 = load i32, ptr %8, align 4, !dbg !246
  %38 = sext i32 %37 to i64, !dbg !245
  %39 = getelementptr inbounds i32, ptr %36, i64 %38, !dbg !245
  %40 = load i32, ptr %39, align 4, !dbg !245
  %41 = icmp slt i32 %35, %40, !dbg !247
  br i1 %41, label %42, label %45, !dbg !243

42:                                               ; preds = %34
  %43 = load i32, ptr %8, align 4, !dbg !248
  %44 = sub nsw i32 %43, 1, !dbg !249
  store i32 %44, ptr %8, align 4, !dbg !250
  br label %34, !dbg !243, !llvm.loop !251

45:                                               ; preds = %34
  %46 = load i32, ptr %7, align 4, !dbg !253
  %47 = load i32, ptr %8, align 4, !dbg !255
  %48 = icmp sle i32 %46, %47, !dbg !256
  br i1 %48, label %49, label %73, !dbg !256

49:                                               ; preds = %45
  %50 = load ptr, ptr %4, align 8, !dbg !257
  %51 = load i32, ptr %7, align 4, !dbg !259
  %52 = sext i32 %51 to i64, !dbg !257
  %53 = getelementptr inbounds i32, ptr %50, i64 %52, !dbg !257
  %54 = load i32, ptr %53, align 4, !dbg !257
  store i32 %54, ptr %10, align 4, !dbg !260
  %55 = load ptr, ptr %4, align 8, !dbg !261
  %56 = load i32, ptr %8, align 4, !dbg !262
  %57 = sext i32 %56 to i64, !dbg !261
  %58 = getelementptr inbounds i32, ptr %55, i64 %57, !dbg !261
  %59 = load i32, ptr %58, align 4, !dbg !261
  %60 = load ptr, ptr %4, align 8, !dbg !263
  %61 = load i32, ptr %7, align 4, !dbg !264
  %62 = sext i32 %61 to i64, !dbg !263
  %63 = getelementptr inbounds i32, ptr %60, i64 %62, !dbg !263
  store i32 %59, ptr %63, align 4, !dbg !265
  %64 = load i32, ptr %10, align 4, !dbg !266
  %65 = load ptr, ptr %4, align 8, !dbg !267
  %66 = load i32, ptr %8, align 4, !dbg !268
  %67 = sext i32 %66 to i64, !dbg !267
  %68 = getelementptr inbounds i32, ptr %65, i64 %67, !dbg !267
  store i32 %64, ptr %68, align 4, !dbg !269
  %69 = load i32, ptr %7, align 4, !dbg !270
  %70 = add nsw i32 %69, 1, !dbg !271
  store i32 %70, ptr %7, align 4, !dbg !272
  %71 = load i32, ptr %8, align 4, !dbg !273
  %72 = sub nsw i32 %71, 1, !dbg !274
  store i32 %72, ptr %8, align 4, !dbg !275
  br label %73, !dbg !276

73:                                               ; preds = %49, %45
  br label %74, !dbg !277

74:                                               ; preds = %73
  %75 = load i32, ptr %7, align 4, !dbg !278
  %76 = load i32, ptr %8, align 4, !dbg !279
  %77 = icmp sle i32 %75, %76, !dbg !280
  br i1 %77, label %21, label %78, !dbg !277, !llvm.loop !281

78:                                               ; preds = %74
  %79 = load i32, ptr %5, align 4, !dbg !283
  %80 = load i32, ptr %8, align 4, !dbg !285
  %81 = icmp slt i32 %79, %80, !dbg !286
  br i1 %81, label %82, label %86, !dbg !286

82:                                               ; preds = %78
  %83 = load ptr, ptr %4, align 8, !dbg !287
  %84 = load i32, ptr %5, align 4, !dbg !288
  %85 = load i32, ptr %8, align 4, !dbg !289
  call void @Quicksort(ptr noundef %83, i32 noundef %84, i32 noundef %85), !dbg !290
  br label %86, !dbg !290

86:                                               ; preds = %82, %78
  %87 = load i32, ptr %7, align 4, !dbg !291
  %88 = load i32, ptr %6, align 4, !dbg !293
  %89 = icmp slt i32 %87, %88, !dbg !294
  br i1 %89, label %90, label %94, !dbg !294

90:                                               ; preds = %86
  %91 = load ptr, ptr %4, align 8, !dbg !295
  %92 = load i32, ptr %7, align 4, !dbg !296
  %93 = load i32, ptr %6, align 4, !dbg !297
  call void @Quicksort(ptr noundef %91, i32 noundef %92, i32 noundef %93), !dbg !298
  br label %94, !dbg !298

94:                                               ; preds = %90, %86
  ret void, !dbg !299
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Quick(i32 noundef %0) #0 !dbg !300 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !303, !DIExpression(), !304)
  call void @Initarr(), !dbg !305
  call void @Quicksort(ptr noundef @sortlist, i32 noundef 1, i32 noundef 5000), !dbg !306
  %3 = load i32, ptr getelementptr inbounds nuw (i8, ptr @sortlist, i64 4), align 4, !dbg !307
  %4 = load i32, ptr @littlest, align 4, !dbg !309
  %5 = icmp ne i32 %3, %4, !dbg !310
  br i1 %5, label %10, label %6, !dbg !311

6:                                                ; preds = %1
  %7 = load i32, ptr getelementptr inbounds nuw (i8, ptr @sortlist, i64 20000), align 16, !dbg !312
  %8 = load i32, ptr @biggest, align 4, !dbg !313
  %9 = icmp ne i32 %7, %8, !dbg !314
  br i1 %9, label %10, label %12, !dbg !311

10:                                               ; preds = %6, %1
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !315
  br label %12, !dbg !315

12:                                               ; preds = %10, %6
  %13 = load i32, ptr %2, align 4, !dbg !316
  %14 = add nsw i32 %13, 1, !dbg !317
  %15 = sext i32 %14 to i64, !dbg !318
  %16 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %15, !dbg !318
  %17 = load i32, ptr %16, align 4, !dbg !318
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %17), !dbg !319
  ret void, !dbg !320
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !321 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !322, !DIExpression(), !323)
  store i32 0, ptr %2, align 4, !dbg !324
  br label %3, !dbg !326

3:                                                ; preds = %8, %0
  %4 = load i32, ptr %2, align 4, !dbg !327
  %5 = icmp slt i32 %4, 100, !dbg !329
  br i1 %5, label %6, label %11, !dbg !330

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !331
  call void @Quick(i32 noundef %7), !dbg !332
  br label %8, !dbg !332

8:                                                ; preds = %6
  %9 = load i32, ptr %2, align 4, !dbg !333
  %10 = add nsw i32 %9, 1, !dbg !333
  store i32 %10, ptr %2, align 4, !dbg !333
  br label %3, !dbg !334, !llvm.loop !335

11:                                               ; preds = %3
  ret i32 0, !dbg !337
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!127, !128, !129, !130, !131, !132}
!llvm.ident = !{!133}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !126, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Quicksort.c", directory: ".", checksumkind: CSK_MD5, checksum: "89feb68840504a7374a9220e2db687e5")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!7, !13, !18, !21, !23, !0, !25, !30, !33, !41, !44, !53, !55, !57, !62, !64, !66, !69, !71, !73, !75, !80, !82, !87, !91, !93, !95, !100, !102, !104, !106, !115, !117, !122, !124}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 164, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 144, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 18)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 165, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 32, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 4)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "value", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!20 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(name: "fixed", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(name: "floated", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(name: "permarray", scope: !2, file: !3, line: 87, type: !27, isLocal: false, isDefinition: true)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 352, elements: !28)
!28 = !{!29}
!29 = !DISubrange(count: 11)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "pctr", scope: !2, file: !3, line: 89, type: !32, isLocal: false, isDefinition: true)
!32 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "tree", scope: !2, file: !3, line: 92, type: !35, isLocal: false, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!36 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "node", file: !3, line: 45, size: 192, elements: !37)
!37 = !{!38, !39, !40}
!38 = !DIDerivedType(tag: DW_TAG_member, name: "left", scope: !36, file: !3, line: 46, baseType: !35, size: 64)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "right", scope: !36, file: !3, line: 46, baseType: !35, size: 64, offset: 64)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !36, file: !3, line: 47, baseType: !5, size: 32, offset: 128)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "stack", scope: !2, file: !3, line: 95, type: !43, isLocal: false, isDefinition: true)
!43 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 128, elements: !16)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "cellspace", scope: !2, file: !3, line: 96, type: !46, isLocal: false, isDefinition: true)
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !47, size: 1216, elements: !51)
!47 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "element", file: !3, line: 54, size: 64, elements: !48)
!48 = !{!49, !50}
!49 = !DIDerivedType(tag: DW_TAG_member, name: "discsize", scope: !47, file: !3, line: 55, baseType: !5, size: 32)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !47, file: !3, line: 56, baseType: !5, size: 32, offset: 32)
!51 = !{!52}
!52 = !DISubrange(count: 19)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(name: "freelist", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "movesdone", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(name: "ima", scope: !2, file: !3, line: 101, type: !59, isLocal: false, isDefinition: true)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 53792, elements: !60)
!60 = !{!61, !61}
!61 = !DISubrange(count: 41)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(name: "imb", scope: !2, file: !3, line: 101, type: !59, isLocal: false, isDefinition: true)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(name: "imr", scope: !2, file: !3, line: 101, type: !59, isLocal: false, isDefinition: true)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(name: "rma", scope: !2, file: !3, line: 102, type: !68, isLocal: false, isDefinition: true)
!68 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 53792, elements: !60)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(name: "rmb", scope: !2, file: !3, line: 102, type: !68, isLocal: false, isDefinition: true)
!71 = !DIGlobalVariableExpression(var: !72, expr: !DIExpression())
!72 = distinct !DIGlobalVariable(name: "rmr", scope: !2, file: !3, line: 102, type: !68, isLocal: false, isDefinition: true)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(name: "piececount", scope: !2, file: !3, line: 105, type: !43, isLocal: false, isDefinition: true)
!75 = !DIGlobalVariableExpression(var: !76, expr: !DIExpression())
!76 = distinct !DIGlobalVariable(name: "class", scope: !2, file: !3, line: 105, type: !77, isLocal: false, isDefinition: true)
!77 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 416, elements: !78)
!78 = !{!79}
!79 = !DISubrange(count: 13)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(name: "piecemax", scope: !2, file: !3, line: 105, type: !77, isLocal: false, isDefinition: true)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(name: "puzzl", scope: !2, file: !3, line: 106, type: !84, isLocal: false, isDefinition: true)
!84 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 16384, elements: !85)
!85 = !{!86}
!86 = !DISubrange(count: 512)
!87 = !DIGlobalVariableExpression(var: !88, expr: !DIExpression())
!88 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 106, type: !89, isLocal: false, isDefinition: true)
!89 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 212992, elements: !90)
!90 = !{!79, !86}
!91 = !DIGlobalVariableExpression(var: !92, expr: !DIExpression())
!92 = distinct !DIGlobalVariable(name: "n", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!93 = !DIGlobalVariableExpression(var: !94, expr: !DIExpression())
!94 = distinct !DIGlobalVariable(name: "kount", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!95 = !DIGlobalVariableExpression(var: !96, expr: !DIExpression())
!96 = distinct !DIGlobalVariable(name: "sortlist", scope: !2, file: !3, line: 109, type: !97, isLocal: false, isDefinition: true)
!97 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 160032, elements: !98)
!98 = !{!99}
!99 = !DISubrange(count: 5001)
!100 = !DIGlobalVariableExpression(var: !101, expr: !DIExpression())
!101 = distinct !DIGlobalVariable(name: "biggest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!102 = !DIGlobalVariableExpression(var: !103, expr: !DIExpression())
!103 = distinct !DIGlobalVariable(name: "littlest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!104 = !DIGlobalVariableExpression(var: !105, expr: !DIExpression())
!105 = distinct !DIGlobalVariable(name: "top", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!106 = !DIGlobalVariableExpression(var: !107, expr: !DIExpression())
!107 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 112, type: !108, isLocal: false, isDefinition: true)
!108 = !DICompositeType(tag: DW_TAG_array_type, baseType: !109, size: 16448, elements: !113)
!109 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "complex", file: !3, line: 75, size: 64, elements: !110)
!110 = !{!111, !112}
!111 = !DIDerivedType(tag: DW_TAG_member, name: "rp", scope: !109, file: !3, line: 75, baseType: !20, size: 32)
!112 = !DIDerivedType(tag: DW_TAG_member, name: "ip", scope: !109, file: !3, line: 75, baseType: !20, size: 32, offset: 32)
!113 = !{!114}
!114 = !DISubrange(count: 257)
!115 = !DIGlobalVariableExpression(var: !116, expr: !DIExpression())
!116 = distinct !DIGlobalVariable(name: "w", scope: !2, file: !3, line: 112, type: !108, isLocal: false, isDefinition: true)
!117 = !DIGlobalVariableExpression(var: !118, expr: !DIExpression())
!118 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 112, type: !119, isLocal: false, isDefinition: true)
!119 = !DICompositeType(tag: DW_TAG_array_type, baseType: !109, size: 8320, elements: !120)
!120 = !{!121}
!121 = !DISubrange(count: 130)
!122 = !DIGlobalVariableExpression(var: !123, expr: !DIExpression())
!123 = distinct !DIGlobalVariable(name: "zr", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!124 = !DIGlobalVariableExpression(var: !125, expr: !DIExpression())
!125 = distinct !DIGlobalVariable(name: "zi", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!126 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!127 = !{i32 7, !"Dwarf Version", i32 5}
!128 = !{i32 2, !"Debug Info Version", i32 3}
!129 = !{i32 8, !"PIC Level", i32 2}
!130 = !{i32 7, !"PIE Level", i32 2}
!131 = !{i32 7, !"uwtable", i32 2}
!132 = !{i32 7, !"frame-pointer", i32 2}
!133 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!134 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !135, scopeLine: 115, spFlags: DISPFlagDefinition, unit: !2)
!135 = !DISubroutineType(types: !136)
!136 = !{null}
!137 = !DILocation(line: 116, column: 10, scope: !134)
!138 = !DILocation(line: 117, column: 1, scope: !134)
!139 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !140, scopeLine: 119, spFlags: DISPFlagDefinition, unit: !2)
!140 = !DISubroutineType(types: !4)
!141 = !DILocation(line: 120, column: 13, scope: !139)
!142 = !DILocation(line: 120, column: 18, scope: !139)
!143 = !DILocation(line: 120, column: 26, scope: !139)
!144 = !DILocation(line: 120, column: 36, scope: !139)
!145 = !DILocation(line: 120, column: 10, scope: !139)
!146 = !DILocation(line: 121, column: 18, scope: !139)
!147 = !DILocation(line: 121, column: 13, scope: !139)
!148 = !DILocation(line: 121, column: 5, scope: !139)
!149 = distinct !DISubprogram(name: "Initarr", scope: !3, file: !3, line: 126, type: !135, scopeLine: 126, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!150 = !{}
!151 = !DILocalVariable(name: "i", scope: !149, file: !3, line: 127, type: !5)
!152 = !DILocation(line: 127, column: 6, scope: !149)
!153 = !DILocalVariable(name: "temp", scope: !149, file: !3, line: 128, type: !126)
!154 = !DILocation(line: 128, column: 7, scope: !149)
!155 = !DILocation(line: 129, column: 2, scope: !149)
!156 = !DILocation(line: 130, column: 10, scope: !149)
!157 = !DILocation(line: 130, column: 24, scope: !149)
!158 = !DILocation(line: 131, column: 10, scope: !159)
!159 = distinct !DILexicalBlock(scope: !149, file: !3, line: 131, column: 2)
!160 = !DILocation(line: 131, column: 8, scope: !159)
!161 = !DILocation(line: 131, column: 15, scope: !162)
!162 = distinct !DILexicalBlock(scope: !159, file: !3, line: 131, column: 2)
!163 = !DILocation(line: 131, column: 17, scope: !162)
!164 = !DILocation(line: 131, column: 2, scope: !159)
!165 = !DILocation(line: 132, column: 13, scope: !166)
!166 = distinct !DILexicalBlock(scope: !162, file: !3, line: 131, column: 40)
!167 = !DILocation(line: 132, column: 11, scope: !166)
!168 = !DILocation(line: 134, column: 26, scope: !166)
!169 = !DILocation(line: 134, column: 34, scope: !166)
!170 = !DILocation(line: 134, column: 38, scope: !166)
!171 = !DILocation(line: 134, column: 47, scope: !166)
!172 = !DILocation(line: 134, column: 31, scope: !166)
!173 = !DILocation(line: 134, column: 56, scope: !166)
!174 = !DILocation(line: 134, column: 20, scope: !166)
!175 = !DILocation(line: 134, column: 15, scope: !166)
!176 = !DILocation(line: 134, column: 6, scope: !166)
!177 = !DILocation(line: 134, column: 18, scope: !166)
!178 = !DILocation(line: 135, column: 20, scope: !179)
!179 = distinct !DILexicalBlock(scope: !166, file: !3, line: 135, column: 11)
!180 = !DILocation(line: 135, column: 11, scope: !179)
!181 = !DILocation(line: 135, column: 25, scope: !179)
!182 = !DILocation(line: 135, column: 23, scope: !179)
!183 = !DILocation(line: 135, column: 54, scope: !179)
!184 = !DILocation(line: 135, column: 45, scope: !179)
!185 = !DILocation(line: 135, column: 43, scope: !179)
!186 = !DILocation(line: 135, column: 35, scope: !179)
!187 = !DILocation(line: 136, column: 25, scope: !188)
!188 = distinct !DILexicalBlock(scope: !179, file: !3, line: 136, column: 16)
!189 = !DILocation(line: 136, column: 16, scope: !188)
!190 = !DILocation(line: 136, column: 30, scope: !188)
!191 = !DILocation(line: 136, column: 28, scope: !188)
!192 = !DILocation(line: 136, column: 61, scope: !188)
!193 = !DILocation(line: 136, column: 52, scope: !188)
!194 = !DILocation(line: 136, column: 50, scope: !188)
!195 = !DILocation(line: 136, column: 41, scope: !188)
!196 = !DILocation(line: 137, column: 2, scope: !166)
!197 = !DILocation(line: 131, column: 35, scope: !162)
!198 = !DILocation(line: 131, column: 2, scope: !162)
!199 = distinct !{!199, !164, !200, !201}
!200 = !DILocation(line: 137, column: 2, scope: !159)
!201 = !{!"llvm.loop.mustprogress"}
!202 = !DILocation(line: 138, column: 1, scope: !149)
!203 = distinct !DISubprogram(name: "Quicksort", scope: !3, file: !3, line: 140, type: !204, scopeLine: 140, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!204 = !DISubroutineType(types: !205)
!205 = !{null, !206, !5, !5}
!206 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !5, size: 64)
!207 = !DILocalVariable(name: "a", arg: 1, scope: !203, file: !3, line: 140, type: !206)
!208 = !DILocation(line: 140, column: 21, scope: !203)
!209 = !DILocalVariable(name: "l", arg: 2, scope: !203, file: !3, line: 140, type: !5)
!210 = !DILocation(line: 140, column: 30, scope: !203)
!211 = !DILocalVariable(name: "r", arg: 3, scope: !203, file: !3, line: 140, type: !5)
!212 = !DILocation(line: 140, column: 37, scope: !203)
!213 = !DILocalVariable(name: "i", scope: !203, file: !3, line: 142, type: !5)
!214 = !DILocation(line: 142, column: 6, scope: !203)
!215 = !DILocalVariable(name: "j", scope: !203, file: !3, line: 142, type: !5)
!216 = !DILocation(line: 142, column: 8, scope: !203)
!217 = !DILocalVariable(name: "x", scope: !203, file: !3, line: 142, type: !5)
!218 = !DILocation(line: 142, column: 10, scope: !203)
!219 = !DILocalVariable(name: "w", scope: !203, file: !3, line: 142, type: !5)
!220 = !DILocation(line: 142, column: 12, scope: !203)
!221 = !DILocation(line: 144, column: 4, scope: !203)
!222 = !DILocation(line: 144, column: 3, scope: !203)
!223 = !DILocation(line: 144, column: 9, scope: !203)
!224 = !DILocation(line: 144, column: 8, scope: !203)
!225 = !DILocation(line: 145, column: 4, scope: !203)
!226 = !DILocation(line: 145, column: 7, scope: !203)
!227 = !DILocation(line: 145, column: 9, scope: !203)
!228 = !DILocation(line: 145, column: 8, scope: !203)
!229 = !DILocation(line: 145, column: 12, scope: !203)
!230 = !DILocation(line: 145, column: 3, scope: !203)
!231 = !DILocation(line: 146, column: 2, scope: !203)
!232 = !DILocation(line: 147, column: 6, scope: !233)
!233 = distinct !DILexicalBlock(scope: !203, file: !3, line: 146, column: 5)
!234 = !DILocation(line: 147, column: 14, scope: !233)
!235 = !DILocation(line: 147, column: 16, scope: !233)
!236 = !DILocation(line: 147, column: 19, scope: !233)
!237 = !DILocation(line: 147, column: 18, scope: !233)
!238 = !DILocation(line: 147, column: 27, scope: !233)
!239 = !DILocation(line: 147, column: 28, scope: !233)
!240 = !DILocation(line: 147, column: 25, scope: !233)
!241 = distinct !{!241, !232, !242, !201}
!242 = !DILocation(line: 147, column: 29, scope: !233)
!243 = !DILocation(line: 148, column: 6, scope: !233)
!244 = !DILocation(line: 148, column: 14, scope: !233)
!245 = !DILocation(line: 148, column: 16, scope: !233)
!246 = !DILocation(line: 148, column: 18, scope: !233)
!247 = !DILocation(line: 148, column: 15, scope: !233)
!248 = !DILocation(line: 148, column: 27, scope: !233)
!249 = !DILocation(line: 148, column: 28, scope: !233)
!250 = !DILocation(line: 148, column: 25, scope: !233)
!251 = distinct !{!251, !243, !252, !201}
!252 = !DILocation(line: 148, column: 29, scope: !233)
!253 = !DILocation(line: 149, column: 11, scope: !254)
!254 = distinct !DILexicalBlock(scope: !233, file: !3, line: 149, column: 11)
!255 = !DILocation(line: 149, column: 14, scope: !254)
!256 = !DILocation(line: 149, column: 12, scope: !254)
!257 = !DILocation(line: 150, column: 8, scope: !258)
!258 = distinct !DILexicalBlock(scope: !254, file: !3, line: 149, column: 18)
!259 = !DILocation(line: 150, column: 10, scope: !258)
!260 = !DILocation(line: 150, column: 6, scope: !258)
!261 = !DILocation(line: 151, column: 11, scope: !258)
!262 = !DILocation(line: 151, column: 13, scope: !258)
!263 = !DILocation(line: 151, column: 4, scope: !258)
!264 = !DILocation(line: 151, column: 6, scope: !258)
!265 = !DILocation(line: 151, column: 9, scope: !258)
!266 = !DILocation(line: 152, column: 11, scope: !258)
!267 = !DILocation(line: 152, column: 4, scope: !258)
!268 = !DILocation(line: 152, column: 6, scope: !258)
!269 = !DILocation(line: 152, column: 9, scope: !258)
!270 = !DILocation(line: 153, column: 8, scope: !258)
!271 = !DILocation(line: 153, column: 9, scope: !258)
!272 = !DILocation(line: 153, column: 6, scope: !258)
!273 = !DILocation(line: 153, column: 19, scope: !258)
!274 = !DILocation(line: 153, column: 20, scope: !258)
!275 = !DILocation(line: 153, column: 17, scope: !258)
!276 = !DILocation(line: 154, column: 3, scope: !258)
!277 = !DILocation(line: 155, column: 2, scope: !233)
!278 = !DILocation(line: 155, column: 12, scope: !203)
!279 = !DILocation(line: 155, column: 15, scope: !203)
!280 = !DILocation(line: 155, column: 13, scope: !203)
!281 = distinct !{!281, !231, !282, !201}
!282 = !DILocation(line: 155, column: 17, scope: !203)
!283 = !DILocation(line: 156, column: 7, scope: !284)
!284 = distinct !DILexicalBlock(scope: !203, file: !3, line: 156, column: 7)
!285 = !DILocation(line: 156, column: 10, scope: !284)
!286 = !DILocation(line: 156, column: 9, scope: !284)
!287 = !DILocation(line: 156, column: 24, scope: !284)
!288 = !DILocation(line: 156, column: 26, scope: !284)
!289 = !DILocation(line: 156, column: 28, scope: !284)
!290 = !DILocation(line: 156, column: 14, scope: !284)
!291 = !DILocation(line: 157, column: 7, scope: !292)
!292 = distinct !DILexicalBlock(scope: !203, file: !3, line: 157, column: 7)
!293 = !DILocation(line: 157, column: 9, scope: !292)
!294 = !DILocation(line: 157, column: 8, scope: !292)
!295 = !DILocation(line: 157, column: 23, scope: !292)
!296 = !DILocation(line: 157, column: 25, scope: !292)
!297 = !DILocation(line: 157, column: 27, scope: !292)
!298 = !DILocation(line: 157, column: 13, scope: !292)
!299 = !DILocation(line: 158, column: 1, scope: !203)
!300 = distinct !DISubprogram(name: "Quick", scope: !3, file: !3, line: 161, type: !301, scopeLine: 161, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!301 = !DISubroutineType(types: !302)
!302 = !{null, !5}
!303 = !DILocalVariable(name: "run", arg: 1, scope: !300, file: !3, line: 161, type: !5)
!304 = !DILocation(line: 161, column: 17, scope: !300)
!305 = !DILocation(line: 162, column: 5, scope: !300)
!306 = !DILocation(line: 163, column: 5, scope: !300)
!307 = !DILocation(line: 164, column: 11, scope: !308)
!308 = distinct !DILexicalBlock(scope: !300, file: !3, line: 164, column: 10)
!309 = !DILocation(line: 164, column: 26, scope: !308)
!310 = !DILocation(line: 164, column: 23, scope: !308)
!311 = !DILocation(line: 164, column: 36, scope: !308)
!312 = !DILocation(line: 164, column: 40, scope: !308)
!313 = !DILocation(line: 164, column: 66, scope: !308)
!314 = !DILocation(line: 164, column: 63, scope: !308)
!315 = !DILocation(line: 164, column: 77, scope: !308)
!316 = !DILocation(line: 165, column: 28, scope: !300)
!317 = !DILocation(line: 165, column: 32, scope: !300)
!318 = !DILocation(line: 165, column: 19, scope: !300)
!319 = !DILocation(line: 165, column: 4, scope: !300)
!320 = !DILocation(line: 166, column: 1, scope: !300)
!321 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 168, type: !140, scopeLine: 169, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!322 = !DILocalVariable(name: "i", scope: !321, file: !3, line: 170, type: !5)
!323 = !DILocation(line: 170, column: 6, scope: !321)
!324 = !DILocation(line: 171, column: 9, scope: !325)
!325 = distinct !DILexicalBlock(scope: !321, file: !3, line: 171, column: 2)
!326 = !DILocation(line: 171, column: 7, scope: !325)
!327 = !DILocation(line: 171, column: 14, scope: !328)
!328 = distinct !DILexicalBlock(scope: !325, file: !3, line: 171, column: 2)
!329 = !DILocation(line: 171, column: 16, scope: !328)
!330 = !DILocation(line: 171, column: 2, scope: !325)
!331 = !DILocation(line: 171, column: 34, scope: !328)
!332 = !DILocation(line: 171, column: 28, scope: !328)
!333 = !DILocation(line: 171, column: 24, scope: !328)
!334 = !DILocation(line: 171, column: 2, scope: !328)
!335 = distinct !{!335, !330, !336, !201}
!336 = !DILocation(line: 171, column: 35, scope: !325)
!337 = !DILocation(line: 172, column: 2, scope: !321)
