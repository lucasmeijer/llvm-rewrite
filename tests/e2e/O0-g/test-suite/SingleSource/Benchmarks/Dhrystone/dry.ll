; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/dry.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/dry.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/dry.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.Record = type { ptr, i32, i32, i32, [31 x i8] }

@Version = dso_local global [4 x i8] c"1.1\00", align 1, !dbg !0
@PtrGlbNext = dso_local global ptr null, align 8, !dbg !63
@PtrGlb = dso_local global ptr null, align 8, !dbg !61
@.str = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, SOME STRING\00", align 1, !dbg !35
@.str.1 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 1'ST STRING\00", align 1, !dbg !37
@Array2Glob = dso_local global [51 x [51 x i32]] zeroinitializer, align 16, !dbg !56
@.str.2 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 2'ND STRING\00", align 1, !dbg !39
@BoolGlob = dso_local global i32 0, align 4, !dbg !43
@Array1Glob = dso_local global [51 x i32] zeroinitializer, align 16, !dbg !50
@Char2Glob = dso_local global i8 0, align 1, !dbg !48
@Char1Glob = dso_local global i8 0, align 1, !dbg !46
@IntGlob = dso_local global i32 0, align 4, !dbg !41

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !75 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @Proc0(), !dbg !78
  ret i32 0, !dbg !79
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc0() #0 !dbg !80 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  %7 = alloca i32, align 4
  %8 = alloca [31 x i8], align 16
  %9 = alloca [31 x i8], align 16
  %10 = alloca i32, align 4
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
    #dbg_declare(ptr %2, !82, !DIExpression(), !83)
    #dbg_declare(ptr %3, !84, !DIExpression(), !85)
    #dbg_declare(ptr %4, !86, !DIExpression(), !87)
    #dbg_declare(ptr %5, !88, !DIExpression(), !89)
    #dbg_declare(ptr %6, !90, !DIExpression(), !91)
    #dbg_declare(ptr %7, !92, !DIExpression(), !93)
    #dbg_declare(ptr %8, !94, !DIExpression(), !95)
    #dbg_declare(ptr %9, !96, !DIExpression(), !97)
    #dbg_declare(ptr %10, !98, !DIExpression(), !99)
    #dbg_declare(ptr %11, !100, !DIExpression(), !102)
    #dbg_declare(ptr %12, !103, !DIExpression(), !104)
    #dbg_declare(ptr %13, !105, !DIExpression(), !106)
  %14 = call i64 @clock() #4, !dbg !107
  store i64 %14, ptr %11, align 8, !dbg !108
  store i32 0, ptr %10, align 4, !dbg !109
  br label %15, !dbg !111

15:                                               ; preds = %19, %0
  %16 = load i32, ptr %10, align 4, !dbg !112
  %17 = icmp ult i32 %16, 100000000, !dbg !114
  br i1 %17, label %18, label %22, !dbg !115

18:                                               ; preds = %15
  br label %19, !dbg !115

19:                                               ; preds = %18
  %20 = load i32, ptr %10, align 4, !dbg !116
  %21 = add i32 %20, 1, !dbg !116
  store i32 %21, ptr %10, align 4, !dbg !116
  br label %15, !dbg !117, !llvm.loop !118

22:                                               ; preds = %15
  %23 = call i64 @clock() #4, !dbg !121
  %24 = load i64, ptr %11, align 8, !dbg !122
  %25 = sub nsw i64 %23, %24, !dbg !123
  store i64 %25, ptr %13, align 8, !dbg !124
  %26 = call noalias ptr @malloc(i64 noundef 56) #5, !dbg !125
  store ptr %26, ptr @PtrGlbNext, align 8, !dbg !126
  %27 = call noalias ptr @malloc(i64 noundef 56) #5, !dbg !127
  store ptr %27, ptr @PtrGlb, align 8, !dbg !128
  %28 = load ptr, ptr @PtrGlbNext, align 8, !dbg !129
  %29 = load ptr, ptr @PtrGlb, align 8, !dbg !130
  %30 = getelementptr inbounds nuw %struct.Record, ptr %29, i32 0, i32 0, !dbg !131
  store ptr %28, ptr %30, align 8, !dbg !132
  %31 = load ptr, ptr @PtrGlb, align 8, !dbg !133
  %32 = getelementptr inbounds nuw %struct.Record, ptr %31, i32 0, i32 1, !dbg !134
  store i32 0, ptr %32, align 8, !dbg !135
  %33 = load ptr, ptr @PtrGlb, align 8, !dbg !136
  %34 = getelementptr inbounds nuw %struct.Record, ptr %33, i32 0, i32 2, !dbg !137
  store i32 10001, ptr %34, align 4, !dbg !138
  %35 = load ptr, ptr @PtrGlb, align 8, !dbg !139
  %36 = getelementptr inbounds nuw %struct.Record, ptr %35, i32 0, i32 3, !dbg !140
  store i32 40, ptr %36, align 8, !dbg !141
  %37 = load ptr, ptr @PtrGlb, align 8, !dbg !142
  %38 = getelementptr inbounds nuw %struct.Record, ptr %37, i32 0, i32 4, !dbg !143
  %39 = getelementptr inbounds [31 x i8], ptr %38, i64 0, i64 0, !dbg !142
  %40 = call ptr @strcpy(ptr noundef %39, ptr noundef @.str) #4, !dbg !144
  %41 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !145
  %42 = call ptr @strcpy(ptr noundef %41, ptr noundef @.str.1) #4, !dbg !146
  store i32 10, ptr getelementptr inbounds nuw (i8, ptr @Array2Glob, i64 1660), align 4, !dbg !147
  %43 = call i64 @clock() #4, !dbg !148
  store i64 %43, ptr %11, align 8, !dbg !149
  store i32 0, ptr %10, align 4, !dbg !150
  br label %44, !dbg !152

44:                                               ; preds = %110, %22
  %45 = load i32, ptr %10, align 4, !dbg !153
  %46 = icmp ult i32 %45, 100000000, !dbg !155
  br i1 %46, label %47, label %113, !dbg !156

47:                                               ; preds = %44
  %48 = call i32 @Proc5(), !dbg !157
  %49 = call i32 @Proc4(), !dbg !159
  store i32 2, ptr %2, align 4, !dbg !160
  store i32 3, ptr %3, align 4, !dbg !161
  %50 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !162
  %51 = call ptr @strcpy(ptr noundef %50, ptr noundef @.str.2) #4, !dbg !163
  store i32 10000, ptr %7, align 4, !dbg !164
  %52 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !165
  %53 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !166
  %54 = call i32 @Func2(ptr noundef %52, ptr noundef %53), !dbg !167
  %55 = icmp ne i32 %54, 0, !dbg !168
  %56 = xor i1 %55, true, !dbg !168
  %57 = zext i1 %56 to i32, !dbg !168
  store i32 %57, ptr @BoolGlob, align 4, !dbg !169
  br label %58, !dbg !170

58:                                               ; preds = %62, %47
  %59 = load i32, ptr %2, align 4, !dbg !171
  %60 = load i32, ptr %3, align 4, !dbg !172
  %61 = icmp slt i32 %59, %60, !dbg !173
  br i1 %61, label %62, label %72, !dbg !170

62:                                               ; preds = %58
  %63 = load i32, ptr %2, align 4, !dbg !174
  %64 = mul nsw i32 5, %63, !dbg !176
  %65 = load i32, ptr %3, align 4, !dbg !177
  %66 = sub nsw i32 %64, %65, !dbg !178
  store i32 %66, ptr %4, align 4, !dbg !179
  %67 = load i32, ptr %2, align 4, !dbg !180
  %68 = load i32, ptr %3, align 4, !dbg !181
  %69 = call i32 @Proc7(i32 noundef %67, i32 noundef %68, ptr noundef %4), !dbg !182
  %70 = load i32, ptr %2, align 4, !dbg !183
  %71 = add nsw i32 %70, 1, !dbg !183
  store i32 %71, ptr %2, align 4, !dbg !183
  br label %58, !dbg !170, !llvm.loop !184

72:                                               ; preds = %58
  %73 = load i32, ptr %2, align 4, !dbg !186
  %74 = load i32, ptr %4, align 4, !dbg !187
  %75 = call i32 @Proc8(ptr noundef @Array1Glob, ptr noundef @Array2Glob, i32 noundef %73, i32 noundef %74), !dbg !188
  %76 = load ptr, ptr @PtrGlb, align 8, !dbg !189
  %77 = call i32 @Proc1(ptr noundef %76), !dbg !190
  store i8 65, ptr %6, align 1, !dbg !191
  br label %78, !dbg !193

78:                                               ; preds = %93, %72
  %79 = load i8, ptr %6, align 1, !dbg !194
  %80 = sext i8 %79 to i32, !dbg !194
  %81 = load i8, ptr @Char2Glob, align 1, !dbg !196
  %82 = sext i8 %81 to i32, !dbg !196
  %83 = icmp sle i32 %80, %82, !dbg !197
  br i1 %83, label %84, label %96, !dbg !198

84:                                               ; preds = %78
  %85 = load i32, ptr %7, align 4, !dbg !199
  %86 = load i8, ptr %6, align 1, !dbg !201
  %87 = sext i8 %86 to i32, !dbg !201
  %88 = call i32 @Func1(i32 noundef %87, i32 noundef 67), !dbg !202
  %89 = icmp eq i32 %85, %88, !dbg !203
  br i1 %89, label %90, label %92, !dbg !203

90:                                               ; preds = %84
  %91 = call i32 @Proc6(i32 noundef 0, ptr noundef %7), !dbg !204
  br label %92, !dbg !204

92:                                               ; preds = %90, %84
  br label %93, !dbg !205

93:                                               ; preds = %92
  %94 = load i8, ptr %6, align 1, !dbg !206
  %95 = add i8 %94, 1, !dbg !206
  store i8 %95, ptr %6, align 1, !dbg !206
  br label %78, !dbg !207, !llvm.loop !208

96:                                               ; preds = %78
  %97 = load i32, ptr %3, align 4, !dbg !210
  %98 = load i32, ptr %2, align 4, !dbg !211
  %99 = mul nsw i32 %97, %98, !dbg !212
  store i32 %99, ptr %4, align 4, !dbg !213
  %100 = load i32, ptr %4, align 4, !dbg !214
  %101 = load i32, ptr %2, align 4, !dbg !215
  %102 = sdiv i32 %100, %101, !dbg !216
  store i32 %102, ptr %3, align 4, !dbg !217
  %103 = load i32, ptr %4, align 4, !dbg !218
  %104 = load i32, ptr %3, align 4, !dbg !219
  %105 = sub nsw i32 %103, %104, !dbg !220
  %106 = mul nsw i32 7, %105, !dbg !221
  %107 = load i32, ptr %2, align 4, !dbg !222
  %108 = sub nsw i32 %106, %107, !dbg !223
  store i32 %108, ptr %3, align 4, !dbg !224
  %109 = call i32 @Proc2(ptr noundef %2), !dbg !225
  br label %110, !dbg !226

110:                                              ; preds = %96
  %111 = load i32, ptr %10, align 4, !dbg !227
  %112 = add i32 %111, 1, !dbg !227
  store i32 %112, ptr %10, align 4, !dbg !227
  br label %44, !dbg !228, !llvm.loop !229

113:                                              ; preds = %44
  %114 = load i32, ptr %1, align 4, !dbg !231
  ret i32 %114, !dbg !231
}

; Function Attrs: nounwind
declare i64 @clock() #1

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #2

; Function Attrs: nounwind
declare ptr @strcpy(ptr noundef, ptr noundef) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc1(ptr noundef %0) #0 !dbg !232 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !235, !DIExpression(), !236)
  %4 = load ptr, ptr %3, align 8, !dbg !237
  %5 = getelementptr inbounds nuw %struct.Record, ptr %4, i32 0, i32 3, !dbg !238
  store i32 5, ptr %5, align 8, !dbg !239
  %6 = load ptr, ptr %3, align 8, !dbg !240
  %7 = getelementptr inbounds nuw %struct.Record, ptr %6, i32 0, i32 3, !dbg !241
  %8 = load i32, ptr %7, align 8, !dbg !241
  %9 = load ptr, ptr %3, align 8, !dbg !242
  %10 = getelementptr inbounds nuw %struct.Record, ptr %9, i32 0, i32 0, !dbg !242
  %11 = load ptr, ptr %10, align 8, !dbg !242
  %12 = getelementptr inbounds nuw %struct.Record, ptr %11, i32 0, i32 3, !dbg !243
  store i32 %8, ptr %12, align 8, !dbg !244
  %13 = load ptr, ptr %3, align 8, !dbg !245
  %14 = getelementptr inbounds nuw %struct.Record, ptr %13, i32 0, i32 0, !dbg !246
  %15 = load ptr, ptr %14, align 8, !dbg !246
  %16 = load ptr, ptr %3, align 8, !dbg !247
  %17 = getelementptr inbounds nuw %struct.Record, ptr %16, i32 0, i32 0, !dbg !247
  %18 = load ptr, ptr %17, align 8, !dbg !247
  %19 = getelementptr inbounds nuw %struct.Record, ptr %18, i32 0, i32 0, !dbg !248
  store ptr %15, ptr %19, align 8, !dbg !249
  %20 = load i32, ptr %2, align 4, !dbg !250
  ret i32 %20, !dbg !250
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc2(ptr noundef %0) #0 !dbg !251 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !255, !DIExpression(), !256)
    #dbg_declare(ptr %4, !257, !DIExpression(), !258)
    #dbg_declare(ptr %5, !259, !DIExpression(), !260)
  %6 = load ptr, ptr %3, align 8, !dbg !261
  %7 = load i32, ptr %6, align 4, !dbg !262
  %8 = add nsw i32 %7, 10, !dbg !263
  store i32 %8, ptr %4, align 4, !dbg !264
  br label %9, !dbg !265

9:                                                ; preds = %24, %1
  %10 = load i8, ptr @Char1Glob, align 1, !dbg !266
  %11 = sext i8 %10 to i32, !dbg !266
  %12 = icmp eq i32 %11, 65, !dbg !271
  br i1 %12, label %13, label %20, !dbg !271

13:                                               ; preds = %9
  %14 = load i32, ptr %4, align 4, !dbg !272
  %15 = add nsw i32 %14, -1, !dbg !272
  store i32 %15, ptr %4, align 4, !dbg !272
  %16 = load i32, ptr %4, align 4, !dbg !274
  %17 = load i32, ptr @IntGlob, align 4, !dbg !275
  %18 = sub nsw i32 %16, %17, !dbg !276
  %19 = load ptr, ptr %3, align 8, !dbg !277
  store i32 %18, ptr %19, align 4, !dbg !278
  store i32 0, ptr %5, align 4, !dbg !279
  br label %20, !dbg !280

20:                                               ; preds = %13, %9
  %21 = load i32, ptr %5, align 4, !dbg !281
  %22 = icmp eq i32 %21, 0, !dbg !283
  br i1 %22, label %23, label %24, !dbg !283

23:                                               ; preds = %20
  br label %25, !dbg !284

24:                                               ; preds = %20
  br label %9, !dbg !285, !llvm.loop !286

25:                                               ; preds = %23
  %26 = load i32, ptr %2, align 4, !dbg !289
  ret i32 %26, !dbg !289
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc3(ptr noundef %0) #0 !dbg !290 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !294, !DIExpression(), !295)
  %4 = load ptr, ptr @PtrGlb, align 8, !dbg !296
  %5 = icmp ne ptr %4, null, !dbg !298
  br i1 %5, label %6, label %11, !dbg !298

6:                                                ; preds = %1
  %7 = load ptr, ptr @PtrGlb, align 8, !dbg !299
  %8 = getelementptr inbounds nuw %struct.Record, ptr %7, i32 0, i32 0, !dbg !300
  %9 = load ptr, ptr %8, align 8, !dbg !300
  %10 = load ptr, ptr %3, align 8, !dbg !301
  store ptr %9, ptr %10, align 8, !dbg !302
  br label %12, !dbg !303

11:                                               ; preds = %1
  store i32 100, ptr @IntGlob, align 4, !dbg !304
  br label %12

12:                                               ; preds = %11, %6
  %13 = load i32, ptr @IntGlob, align 4, !dbg !305
  %14 = load ptr, ptr @PtrGlb, align 8, !dbg !306
  %15 = getelementptr inbounds nuw %struct.Record, ptr %14, i32 0, i32 3, !dbg !307
  %16 = call i32 @Proc7(i32 noundef 10, i32 noundef %13, ptr noundef %15), !dbg !308
  %17 = load i32, ptr %2, align 4, !dbg !309
  ret i32 %17, !dbg !309
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc4() #0 !dbg !310 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
    #dbg_declare(ptr %2, !311, !DIExpression(), !312)
  %3 = load i8, ptr @Char1Glob, align 1, !dbg !313
  %4 = sext i8 %3 to i32, !dbg !313
  %5 = icmp eq i32 %4, 65, !dbg !314
  %6 = zext i1 %5 to i32, !dbg !314
  store i32 %6, ptr %2, align 4, !dbg !315
  %7 = load i32, ptr @BoolGlob, align 4, !dbg !316
  %8 = load i32, ptr %2, align 4, !dbg !317
  %9 = or i32 %8, %7, !dbg !317
  store i32 %9, ptr %2, align 4, !dbg !317
  store i8 66, ptr @Char2Glob, align 1, !dbg !318
  %10 = load i32, ptr %1, align 4, !dbg !319
  ret i32 %10, !dbg !319
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc5() #0 !dbg !320 {
  %1 = alloca i32, align 4
  store i8 65, ptr @Char1Glob, align 1, !dbg !321
  store i32 0, ptr @BoolGlob, align 4, !dbg !322
  %2 = load i32, ptr %1, align 4, !dbg !323
  ret i32 %2, !dbg !323
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc6(i32 noundef %0, ptr noundef %1) #0 !dbg !324 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !328, !DIExpression(), !329)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !330, !DIExpression(), !331)
  %6 = load i32, ptr %4, align 4, !dbg !332
  %7 = load ptr, ptr %5, align 8, !dbg !333
  store i32 %6, ptr %7, align 4, !dbg !334
  %8 = load i32, ptr %4, align 4, !dbg !335
  %9 = call i32 @Func3(i32 noundef %8), !dbg !337
  %10 = icmp ne i32 %9, 0, !dbg !337
  br i1 %10, label %13, label %11, !dbg !338

11:                                               ; preds = %2
  %12 = load ptr, ptr %5, align 8, !dbg !339
  store i32 10002, ptr %12, align 4, !dbg !340
  br label %13, !dbg !341

13:                                               ; preds = %11, %2
  %14 = load i32, ptr %4, align 4, !dbg !342
  switch i32 %14, label %30 [
    i32 0, label %15
    i32 10000, label %17
    i32 10001, label %25
    i32 10002, label %27
    i32 10003, label %28
  ], !dbg !343

15:                                               ; preds = %13
  %16 = load ptr, ptr %5, align 8, !dbg !344
  store i32 0, ptr %16, align 4, !dbg !346
  br label %30, !dbg !347

17:                                               ; preds = %13
  %18 = load i32, ptr @IntGlob, align 4, !dbg !348
  %19 = icmp sgt i32 %18, 100, !dbg !350
  br i1 %19, label %20, label %22, !dbg !350

20:                                               ; preds = %17
  %21 = load ptr, ptr %5, align 8, !dbg !351
  store i32 0, ptr %21, align 4, !dbg !352
  br label %24, !dbg !353

22:                                               ; preds = %17
  %23 = load ptr, ptr %5, align 8, !dbg !354
  store i32 10002, ptr %23, align 4, !dbg !355
  br label %24

24:                                               ; preds = %22, %20
  br label %30, !dbg !356

25:                                               ; preds = %13
  %26 = load ptr, ptr %5, align 8, !dbg !357
  store i32 10000, ptr %26, align 4, !dbg !358
  br label %30, !dbg !359

27:                                               ; preds = %13
  br label %30, !dbg !360

28:                                               ; preds = %13
  %29 = load ptr, ptr %5, align 8, !dbg !361
  store i32 10001, ptr %29, align 4, !dbg !362
  br label %30, !dbg !363

30:                                               ; preds = %28, %13, %27, %25, %24, %15
  %31 = load i32, ptr %3, align 4, !dbg !364
  ret i32 %31, !dbg !364
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc7(i32 noundef %0, i32 noundef %1, ptr noundef %2) #0 !dbg !365 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store i32 %0, ptr %5, align 4
    #dbg_declare(ptr %5, !368, !DIExpression(), !369)
  store i32 %1, ptr %6, align 4
    #dbg_declare(ptr %6, !370, !DIExpression(), !371)
  store ptr %2, ptr %7, align 8
    #dbg_declare(ptr %7, !372, !DIExpression(), !373)
    #dbg_declare(ptr %8, !374, !DIExpression(), !375)
  %9 = load i32, ptr %5, align 4, !dbg !376
  %10 = add nsw i32 %9, 2, !dbg !377
  store i32 %10, ptr %8, align 4, !dbg !378
  %11 = load i32, ptr %6, align 4, !dbg !379
  %12 = load i32, ptr %8, align 4, !dbg !380
  %13 = add nsw i32 %11, %12, !dbg !381
  %14 = load ptr, ptr %7, align 8, !dbg !382
  store i32 %13, ptr %14, align 4, !dbg !383
  %15 = load i32, ptr %4, align 4, !dbg !384
  ret i32 %15, !dbg !384
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc8(ptr noundef %0, ptr noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !385 {
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  store ptr %0, ptr %6, align 8
    #dbg_declare(ptr %6, !390, !DIExpression(), !391)
  store ptr %1, ptr %7, align 8
    #dbg_declare(ptr %7, !392, !DIExpression(), !393)
  store i32 %2, ptr %8, align 4
    #dbg_declare(ptr %8, !394, !DIExpression(), !395)
  store i32 %3, ptr %9, align 4
    #dbg_declare(ptr %9, !396, !DIExpression(), !397)
    #dbg_declare(ptr %10, !398, !DIExpression(), !399)
    #dbg_declare(ptr %11, !400, !DIExpression(), !401)
  %12 = load i32, ptr %8, align 4, !dbg !402
  %13 = add nsw i32 %12, 5, !dbg !403
  store i32 %13, ptr %10, align 4, !dbg !404
  %14 = load i32, ptr %9, align 4, !dbg !405
  %15 = load ptr, ptr %6, align 8, !dbg !406
  %16 = load i32, ptr %10, align 4, !dbg !407
  %17 = sext i32 %16 to i64, !dbg !406
  %18 = getelementptr inbounds i32, ptr %15, i64 %17, !dbg !406
  store i32 %14, ptr %18, align 4, !dbg !408
  %19 = load ptr, ptr %6, align 8, !dbg !409
  %20 = load i32, ptr %10, align 4, !dbg !410
  %21 = sext i32 %20 to i64, !dbg !409
  %22 = getelementptr inbounds i32, ptr %19, i64 %21, !dbg !409
  %23 = load i32, ptr %22, align 4, !dbg !409
  %24 = load ptr, ptr %6, align 8, !dbg !411
  %25 = load i32, ptr %10, align 4, !dbg !412
  %26 = add nsw i32 %25, 1, !dbg !413
  %27 = sext i32 %26 to i64, !dbg !411
  %28 = getelementptr inbounds i32, ptr %24, i64 %27, !dbg !411
  store i32 %23, ptr %28, align 4, !dbg !414
  %29 = load i32, ptr %10, align 4, !dbg !415
  %30 = load ptr, ptr %6, align 8, !dbg !416
  %31 = load i32, ptr %10, align 4, !dbg !417
  %32 = add nsw i32 %31, 30, !dbg !418
  %33 = sext i32 %32 to i64, !dbg !416
  %34 = getelementptr inbounds i32, ptr %30, i64 %33, !dbg !416
  store i32 %29, ptr %34, align 4, !dbg !419
  %35 = load i32, ptr %10, align 4, !dbg !420
  store i32 %35, ptr %11, align 4, !dbg !422
  br label %36, !dbg !423

36:                                               ; preds = %50, %4
  %37 = load i32, ptr %11, align 4, !dbg !424
  %38 = load i32, ptr %10, align 4, !dbg !426
  %39 = add nsw i32 %38, 1, !dbg !427
  %40 = icmp sle i32 %37, %39, !dbg !428
  br i1 %40, label %41, label %53, !dbg !429

41:                                               ; preds = %36
  %42 = load i32, ptr %10, align 4, !dbg !430
  %43 = load ptr, ptr %7, align 8, !dbg !431
  %44 = load i32, ptr %10, align 4, !dbg !432
  %45 = sext i32 %44 to i64, !dbg !431
  %46 = getelementptr inbounds [51 x i32], ptr %43, i64 %45, !dbg !431
  %47 = load i32, ptr %11, align 4, !dbg !433
  %48 = sext i32 %47 to i64, !dbg !431
  %49 = getelementptr inbounds [51 x i32], ptr %46, i64 0, i64 %48, !dbg !431
  store i32 %42, ptr %49, align 4, !dbg !434
  br label %50, !dbg !431

50:                                               ; preds = %41
  %51 = load i32, ptr %11, align 4, !dbg !435
  %52 = add nsw i32 %51, 1, !dbg !435
  store i32 %52, ptr %11, align 4, !dbg !435
  br label %36, !dbg !436, !llvm.loop !437

53:                                               ; preds = %36
  %54 = load ptr, ptr %7, align 8, !dbg !439
  %55 = load i32, ptr %10, align 4, !dbg !440
  %56 = sext i32 %55 to i64, !dbg !439
  %57 = getelementptr inbounds [51 x i32], ptr %54, i64 %56, !dbg !439
  %58 = load i32, ptr %10, align 4, !dbg !441
  %59 = sub nsw i32 %58, 1, !dbg !442
  %60 = sext i32 %59 to i64, !dbg !439
  %61 = getelementptr inbounds [51 x i32], ptr %57, i64 0, i64 %60, !dbg !439
  %62 = load i32, ptr %61, align 4, !dbg !443
  %63 = add nsw i32 %62, 1, !dbg !443
  store i32 %63, ptr %61, align 4, !dbg !443
  %64 = load ptr, ptr %6, align 8, !dbg !444
  %65 = load i32, ptr %10, align 4, !dbg !445
  %66 = sext i32 %65 to i64, !dbg !444
  %67 = getelementptr inbounds i32, ptr %64, i64 %66, !dbg !444
  %68 = load i32, ptr %67, align 4, !dbg !444
  %69 = load ptr, ptr %7, align 8, !dbg !446
  %70 = load i32, ptr %10, align 4, !dbg !447
  %71 = add nsw i32 %70, 20, !dbg !448
  %72 = sext i32 %71 to i64, !dbg !446
  %73 = getelementptr inbounds [51 x i32], ptr %69, i64 %72, !dbg !446
  %74 = load i32, ptr %10, align 4, !dbg !449
  %75 = sext i32 %74 to i64, !dbg !446
  %76 = getelementptr inbounds [51 x i32], ptr %73, i64 0, i64 %75, !dbg !446
  store i32 %68, ptr %76, align 4, !dbg !450
  store i32 5, ptr @IntGlob, align 4, !dbg !451
  %77 = load i32, ptr %5, align 4, !dbg !452
  ret i32 %77, !dbg !452
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Func1(i32 noundef %0, i32 noundef %1) #0 !dbg !453 {
  %3 = alloca i32, align 4
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = trunc i32 %0 to i8
  %9 = trunc i32 %1 to i8
  store i8 %8, ptr %4, align 1
    #dbg_declare(ptr %4, !457, !DIExpression(), !458)
  store i8 %9, ptr %5, align 1
    #dbg_declare(ptr %5, !459, !DIExpression(), !460)
    #dbg_declare(ptr %6, !461, !DIExpression(), !462)
    #dbg_declare(ptr %7, !463, !DIExpression(), !464)
  %10 = load i8, ptr %4, align 1, !dbg !465
  store i8 %10, ptr %6, align 1, !dbg !466
  %11 = load i8, ptr %6, align 1, !dbg !467
  store i8 %11, ptr %7, align 1, !dbg !468
  %12 = load i8, ptr %7, align 1, !dbg !469
  %13 = sext i8 %12 to i32, !dbg !469
  %14 = load i8, ptr %5, align 1, !dbg !471
  %15 = sext i8 %14 to i32, !dbg !471
  %16 = icmp ne i32 %13, %15, !dbg !472
  br i1 %16, label %17, label %18, !dbg !472

17:                                               ; preds = %2
  store i32 0, ptr %3, align 4, !dbg !473
  br label %19, !dbg !473

18:                                               ; preds = %2
  store i32 10000, ptr %3, align 4, !dbg !474
  br label %19, !dbg !474

19:                                               ; preds = %18, %17
  %20 = load i32, ptr %3, align 4, !dbg !475
  ret i32 %20, !dbg !475
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Func2(ptr noundef %0, ptr noundef %1) #0 !dbg !476 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i8, align 1
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !480, !DIExpression(), !481)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !482, !DIExpression(), !483)
    #dbg_declare(ptr %6, !484, !DIExpression(), !486)
    #dbg_declare(ptr %7, !487, !DIExpression(), !488)
  store i32 1, ptr %6, align 4, !dbg !489
  br label %8, !dbg !490

8:                                                ; preds = %30, %2
  %9 = load i32, ptr %6, align 4, !dbg !491
  %10 = icmp sle i32 %9, 1, !dbg !492
  br i1 %10, label %11, label %31, !dbg !490

11:                                               ; preds = %8
  %12 = load ptr, ptr %4, align 8, !dbg !493
  %13 = load i32, ptr %6, align 4, !dbg !495
  %14 = sext i32 %13 to i64, !dbg !493
  %15 = getelementptr inbounds i8, ptr %12, i64 %14, !dbg !493
  %16 = load i8, ptr %15, align 1, !dbg !493
  %17 = sext i8 %16 to i32, !dbg !493
  %18 = load ptr, ptr %5, align 8, !dbg !496
  %19 = load i32, ptr %6, align 4, !dbg !497
  %20 = add nsw i32 %19, 1, !dbg !498
  %21 = sext i32 %20 to i64, !dbg !496
  %22 = getelementptr inbounds i8, ptr %18, i64 %21, !dbg !496
  %23 = load i8, ptr %22, align 1, !dbg !496
  %24 = sext i8 %23 to i32, !dbg !496
  %25 = call i32 @Func1(i32 noundef %17, i32 noundef %24), !dbg !499
  %26 = icmp eq i32 %25, 0, !dbg !500
  br i1 %26, label %27, label %30, !dbg !500

27:                                               ; preds = %11
  store i8 65, ptr %7, align 1, !dbg !501
  %28 = load i32, ptr %6, align 4, !dbg !503
  %29 = add nsw i32 %28, 1, !dbg !503
  store i32 %29, ptr %6, align 4, !dbg !503
  br label %30, !dbg !504

30:                                               ; preds = %27, %11
  br label %8, !dbg !490, !llvm.loop !505

31:                                               ; preds = %8
  %32 = load i8, ptr %7, align 1, !dbg !507
  %33 = sext i8 %32 to i32, !dbg !507
  %34 = icmp sge i32 %33, 87, !dbg !509
  br i1 %34, label %35, label %40, !dbg !510

35:                                               ; preds = %31
  %36 = load i8, ptr %7, align 1, !dbg !511
  %37 = sext i8 %36 to i32, !dbg !511
  %38 = icmp sle i32 %37, 90, !dbg !512
  br i1 %38, label %39, label %40, !dbg !510

39:                                               ; preds = %35
  store i32 7, ptr %6, align 4, !dbg !513
  br label %40, !dbg !514

40:                                               ; preds = %39, %35, %31
  %41 = load i8, ptr %7, align 1, !dbg !515
  %42 = sext i8 %41 to i32, !dbg !515
  %43 = icmp eq i32 %42, 88, !dbg !517
  br i1 %43, label %44, label %45, !dbg !517

44:                                               ; preds = %40
  store i32 1, ptr %3, align 4, !dbg !518
  br label %54, !dbg !518

45:                                               ; preds = %40
  %46 = load ptr, ptr %4, align 8, !dbg !519
  %47 = load ptr, ptr %5, align 8, !dbg !522
  %48 = call i32 @strcmp(ptr noundef %46, ptr noundef %47) #6, !dbg !523
  %49 = icmp sgt i32 %48, 0, !dbg !524
  br i1 %49, label %50, label %53, !dbg !524

50:                                               ; preds = %45
  %51 = load i32, ptr %6, align 4, !dbg !525
  %52 = add nsw i32 %51, 7, !dbg !525
  store i32 %52, ptr %6, align 4, !dbg !525
  store i32 1, ptr %3, align 4, !dbg !527
  br label %54, !dbg !527

53:                                               ; preds = %45
  store i32 0, ptr %3, align 4, !dbg !528
  br label %54, !dbg !528

54:                                               ; preds = %53, %50, %44
  %55 = load i32, ptr %3, align 4, !dbg !529
  ret i32 %55, !dbg !529
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #3

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Func3(i32 noundef %0) #0 !dbg !530 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !533, !DIExpression(), !534)
    #dbg_declare(ptr %4, !535, !DIExpression(), !536)
  %5 = load i32, ptr %3, align 4, !dbg !537
  store i32 %5, ptr %4, align 4, !dbg !538
  %6 = load i32, ptr %4, align 4, !dbg !539
  %7 = icmp eq i32 %6, 10001, !dbg !541
  br i1 %7, label %8, label %9, !dbg !541

8:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !542
  br label %10, !dbg !542

9:                                                ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !543
  br label %10, !dbg !543

10:                                               ; preds = %9, %8
  %11 = load i32, ptr %2, align 4, !dbg !544
  ret i32 %11, !dbg !544
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { nounwind allocsize(0) }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!68, !69, !70, !71, !72, !73}
!llvm.ident = !{!74}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Version", scope: !2, file: !3, line: 117, type: !65, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, enums: !4, retainedTypes: !13, globals: !34, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/dry.c", directory: ".", checksumkind: CSK_MD5, checksum: "82c60faeb376d15d6827da45b0402d5a")
!4 = !{!5}
!5 = !DICompositeType(tag: DW_TAG_enumeration_type, file: !3, line: 134, baseType: !6, size: 32, elements: !7)
!6 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!7 = !{!8, !9, !10, !11, !12}
!8 = !DIEnumerator(name: "Ident1", value: 0)
!9 = !DIEnumerator(name: "Ident2", value: 10000)
!10 = !DIEnumerator(name: "Ident3", value: 10001)
!11 = !DIEnumerator(name: "Ident4", value: 10002)
!12 = !DIEnumerator(name: "Ident5", value: 10003)
!13 = !{!14, !33}
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "RecordPtr", file: !3, line: 154, baseType: !15)
!15 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !16, size: 64)
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "RecordType", file: !3, line: 153, baseType: !17)
!17 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Record", file: !3, line: 144, size: 448, elements: !18)
!18 = !{!19, !21, !23, !24, !27}
!19 = !DIDerivedType(tag: DW_TAG_member, name: "PtrComp", scope: !17, file: !3, line: 146, baseType: !20, size: 64)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !17, size: 64)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "Discr", scope: !17, file: !3, line: 147, baseType: !22, size: 32, offset: 64)
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "Enumeration", file: !3, line: 134, baseType: !5)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "EnumComp", scope: !17, file: !3, line: 148, baseType: !22, size: 32, offset: 96)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "IntComp", scope: !17, file: !3, line: 149, baseType: !25, size: 32, offset: 128)
!25 = !DIDerivedType(tag: DW_TAG_typedef, name: "OneToFifty", file: !3, line: 138, baseType: !26)
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "StringComp", scope: !17, file: !3, line: 150, baseType: !28, size: 248, offset: 160)
!28 = !DIDerivedType(tag: DW_TAG_typedef, name: "String30", file: !3, line: 140, baseType: !29)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 248, elements: !31)
!30 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!31 = !{!32}
!32 = !DISubrange(count: 31)
!33 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!34 = !{!0, !35, !37, !39, !41, !43, !46, !48, !50, !56, !61, !63}
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(scope: null, file: !3, line: 251, type: !29, isLocal: true, isDefinition: true)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(scope: null, file: !3, line: 253, type: !29, isLocal: true, isDefinition: true)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !3, line: 275, type: !29, isLocal: true, isDefinition: true)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "IntGlob", scope: !2, file: !3, line: 193, type: !26, isLocal: false, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(name: "BoolGlob", scope: !2, file: !3, line: 194, type: !45, isLocal: false, isDefinition: true)
!45 = !DIDerivedType(tag: DW_TAG_typedef, name: "boolean", file: !3, line: 155, baseType: !26)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "Char1Glob", scope: !2, file: !3, line: 195, type: !30, isLocal: false, isDefinition: true)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(name: "Char2Glob", scope: !2, file: !3, line: 196, type: !30, isLocal: false, isDefinition: true)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(name: "Array1Glob", scope: !2, file: !3, line: 197, type: !52, isLocal: false, isDefinition: true)
!52 = !DIDerivedType(tag: DW_TAG_typedef, name: "Array1Dim", file: !3, line: 141, baseType: !53)
!53 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 1632, elements: !54)
!54 = !{!55}
!55 = !DISubrange(count: 51)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "Array2Glob", scope: !2, file: !3, line: 198, type: !58, isLocal: false, isDefinition: true)
!58 = !DIDerivedType(tag: DW_TAG_typedef, name: "Array2Dim", file: !3, line: 142, baseType: !59)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 83232, elements: !60)
!60 = !{!55, !55}
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(name: "PtrGlb", scope: !2, file: !3, line: 199, type: !14, isLocal: false, isDefinition: true)
!63 = !DIGlobalVariableExpression(var: !64, expr: !DIExpression())
!64 = distinct !DIGlobalVariable(name: "PtrGlbNext", scope: !2, file: !3, line: 200, type: !14, isLocal: false, isDefinition: true)
!65 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 32, elements: !66)
!66 = !{!67}
!67 = !DISubrange(count: 4)
!68 = !{i32 7, !"Dwarf Version", i32 5}
!69 = !{i32 2, !"Debug Info Version", i32 3}
!70 = !{i32 8, !"PIC Level", i32 2}
!71 = !{i32 7, !"PIE Level", i32 2}
!72 = !{i32 7, !"uwtable", i32 2}
!73 = !{i32 7, !"frame-pointer", i32 2}
!74 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!75 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 184, type: !76, scopeLine: 185, spFlags: DISPFlagDefinition, unit: !2)
!76 = !DISubroutineType(types: !77)
!77 = !{!26}
!78 = !DILocation(line: 186, column: 2, scope: !75)
!79 = !DILocation(line: 187, column: 9, scope: !75)
!80 = distinct !DISubprogram(name: "Proc0", scope: !3, file: !3, line: 202, type: !76, scopeLine: 203, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!81 = !{}
!82 = !DILocalVariable(name: "IntLoc1", scope: !80, file: !3, line: 204, type: !25)
!83 = !DILocation(line: 204, column: 14, scope: !80)
!84 = !DILocalVariable(name: "IntLoc2", scope: !80, file: !3, line: 205, type: !25)
!85 = !DILocation(line: 205, column: 18, scope: !80)
!86 = !DILocalVariable(name: "IntLoc3", scope: !80, file: !3, line: 206, type: !25)
!87 = !DILocation(line: 206, column: 14, scope: !80)
!88 = !DILocalVariable(name: "CharLoc", scope: !80, file: !3, line: 207, type: !30)
!89 = !DILocation(line: 207, column: 12, scope: !80)
!90 = !DILocalVariable(name: "CharIndex", scope: !80, file: !3, line: 208, type: !30)
!91 = !DILocation(line: 208, column: 12, scope: !80)
!92 = !DILocalVariable(name: "EnumLoc", scope: !80, file: !3, line: 209, type: !22)
!93 = !DILocation(line: 209, column: 16, scope: !80)
!94 = !DILocalVariable(name: "String1Loc", scope: !80, file: !3, line: 210, type: !28)
!95 = !DILocation(line: 210, column: 12, scope: !80)
!96 = !DILocalVariable(name: "String2Loc", scope: !80, file: !3, line: 211, type: !28)
!97 = !DILocation(line: 211, column: 12, scope: !80)
!98 = !DILocalVariable(name: "i", scope: !80, file: !3, line: 212, type: !6)
!99 = !DILocation(line: 212, column: 24, scope: !80)
!100 = !DILocalVariable(name: "starttime", scope: !80, file: !3, line: 215, type: !101)
!101 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!102 = !DILocation(line: 215, column: 9, scope: !80)
!103 = !DILocalVariable(name: "benchtime", scope: !80, file: !3, line: 216, type: !101)
!104 = !DILocation(line: 216, column: 9, scope: !80)
!105 = !DILocalVariable(name: "nulltime", scope: !80, file: !3, line: 217, type: !101)
!106 = !DILocation(line: 217, column: 9, scope: !80)
!107 = !DILocation(line: 219, column: 14, scope: !80)
!108 = !DILocation(line: 219, column: 12, scope: !80)
!109 = !DILocation(line: 220, column: 9, scope: !110)
!110 = distinct !DILexicalBlock(scope: !80, file: !3, line: 220, column: 2)
!111 = !DILocation(line: 220, column: 7, scope: !110)
!112 = !DILocation(line: 220, column: 14, scope: !113)
!113 = distinct !DILexicalBlock(scope: !110, file: !3, line: 220, column: 2)
!114 = !DILocation(line: 220, column: 16, scope: !113)
!115 = !DILocation(line: 220, column: 2, scope: !110)
!116 = !DILocation(line: 220, column: 25, scope: !113)
!117 = !DILocation(line: 220, column: 2, scope: !113)
!118 = distinct !{!118, !115, !119, !120}
!119 = !DILocation(line: 220, column: 29, scope: !110)
!120 = !{!"llvm.loop.mustprogress"}
!121 = !DILocation(line: 221, column: 13, scope: !80)
!122 = !DILocation(line: 221, column: 23, scope: !80)
!123 = !DILocation(line: 221, column: 21, scope: !80)
!124 = !DILocation(line: 221, column: 11, scope: !80)
!125 = !DILocation(line: 245, column: 27, scope: !80)
!126 = !DILocation(line: 245, column: 13, scope: !80)
!127 = !DILocation(line: 246, column: 23, scope: !80)
!128 = !DILocation(line: 246, column: 9, scope: !80)
!129 = !DILocation(line: 247, column: 20, scope: !80)
!130 = !DILocation(line: 247, column: 2, scope: !80)
!131 = !DILocation(line: 247, column: 10, scope: !80)
!132 = !DILocation(line: 247, column: 18, scope: !80)
!133 = !DILocation(line: 248, column: 2, scope: !80)
!134 = !DILocation(line: 248, column: 10, scope: !80)
!135 = !DILocation(line: 248, column: 16, scope: !80)
!136 = !DILocation(line: 249, column: 2, scope: !80)
!137 = !DILocation(line: 249, column: 10, scope: !80)
!138 = !DILocation(line: 249, column: 19, scope: !80)
!139 = !DILocation(line: 250, column: 2, scope: !80)
!140 = !DILocation(line: 250, column: 10, scope: !80)
!141 = !DILocation(line: 250, column: 18, scope: !80)
!142 = !DILocation(line: 251, column: 9, scope: !80)
!143 = !DILocation(line: 251, column: 17, scope: !80)
!144 = !DILocation(line: 251, column: 2, scope: !80)
!145 = !DILocation(line: 253, column: 9, scope: !80)
!146 = !DILocation(line: 253, column: 2, scope: !80)
!147 = !DILocation(line: 255, column: 19, scope: !80)
!148 = !DILocation(line: 261, column: 14, scope: !80)
!149 = !DILocation(line: 261, column: 12, scope: !80)
!150 = !DILocation(line: 269, column: 9, scope: !151)
!151 = distinct !DILexicalBlock(scope: !80, file: !3, line: 269, column: 2)
!152 = !DILocation(line: 269, column: 7, scope: !151)
!153 = !DILocation(line: 269, column: 14, scope: !154)
!154 = distinct !DILexicalBlock(scope: !151, file: !3, line: 269, column: 2)
!155 = !DILocation(line: 269, column: 16, scope: !154)
!156 = !DILocation(line: 269, column: 2, scope: !151)
!157 = !DILocation(line: 271, column: 3, scope: !158)
!158 = distinct !DILexicalBlock(scope: !154, file: !3, line: 270, column: 2)
!159 = !DILocation(line: 272, column: 3, scope: !158)
!160 = !DILocation(line: 273, column: 11, scope: !158)
!161 = !DILocation(line: 274, column: 11, scope: !158)
!162 = !DILocation(line: 275, column: 10, scope: !158)
!163 = !DILocation(line: 275, column: 3, scope: !158)
!164 = !DILocation(line: 276, column: 11, scope: !158)
!165 = !DILocation(line: 277, column: 22, scope: !158)
!166 = !DILocation(line: 277, column: 34, scope: !158)
!167 = !DILocation(line: 277, column: 16, scope: !158)
!168 = !DILocation(line: 277, column: 14, scope: !158)
!169 = !DILocation(line: 277, column: 12, scope: !158)
!170 = !DILocation(line: 278, column: 3, scope: !158)
!171 = !DILocation(line: 278, column: 10, scope: !158)
!172 = !DILocation(line: 278, column: 20, scope: !158)
!173 = !DILocation(line: 278, column: 18, scope: !158)
!174 = !DILocation(line: 280, column: 18, scope: !175)
!175 = distinct !DILexicalBlock(scope: !158, file: !3, line: 279, column: 3)
!176 = !DILocation(line: 280, column: 16, scope: !175)
!177 = !DILocation(line: 280, column: 28, scope: !175)
!178 = !DILocation(line: 280, column: 26, scope: !175)
!179 = !DILocation(line: 280, column: 12, scope: !175)
!180 = !DILocation(line: 281, column: 10, scope: !175)
!181 = !DILocation(line: 281, column: 19, scope: !175)
!182 = !DILocation(line: 281, column: 4, scope: !175)
!183 = !DILocation(line: 282, column: 4, scope: !175)
!184 = distinct !{!184, !170, !185, !120}
!185 = !DILocation(line: 283, column: 3, scope: !158)
!186 = !DILocation(line: 284, column: 33, scope: !158)
!187 = !DILocation(line: 284, column: 42, scope: !158)
!188 = !DILocation(line: 284, column: 3, scope: !158)
!189 = !DILocation(line: 285, column: 9, scope: !158)
!190 = !DILocation(line: 285, column: 3, scope: !158)
!191 = !DILocation(line: 286, column: 18, scope: !192)
!192 = distinct !DILexicalBlock(scope: !158, file: !3, line: 286, column: 3)
!193 = !DILocation(line: 286, column: 8, scope: !192)
!194 = !DILocation(line: 286, column: 25, scope: !195)
!195 = distinct !DILexicalBlock(scope: !192, file: !3, line: 286, column: 3)
!196 = !DILocation(line: 286, column: 38, scope: !195)
!197 = !DILocation(line: 286, column: 35, scope: !195)
!198 = !DILocation(line: 286, column: 3, scope: !192)
!199 = !DILocation(line: 287, column: 8, scope: !200)
!200 = distinct !DILexicalBlock(scope: !195, file: !3, line: 287, column: 8)
!201 = !DILocation(line: 287, column: 25, scope: !200)
!202 = !DILocation(line: 287, column: 19, scope: !200)
!203 = !DILocation(line: 287, column: 16, scope: !200)
!204 = !DILocation(line: 288, column: 5, scope: !200)
!205 = !DILocation(line: 287, column: 39, scope: !200)
!206 = !DILocation(line: 286, column: 49, scope: !195)
!207 = !DILocation(line: 286, column: 3, scope: !195)
!208 = distinct !{!208, !198, !209, !120}
!209 = !DILocation(line: 288, column: 27, scope: !192)
!210 = !DILocation(line: 289, column: 13, scope: !158)
!211 = !DILocation(line: 289, column: 23, scope: !158)
!212 = !DILocation(line: 289, column: 21, scope: !158)
!213 = !DILocation(line: 289, column: 11, scope: !158)
!214 = !DILocation(line: 290, column: 13, scope: !158)
!215 = !DILocation(line: 290, column: 23, scope: !158)
!216 = !DILocation(line: 290, column: 21, scope: !158)
!217 = !DILocation(line: 290, column: 11, scope: !158)
!218 = !DILocation(line: 291, column: 18, scope: !158)
!219 = !DILocation(line: 291, column: 28, scope: !158)
!220 = !DILocation(line: 291, column: 26, scope: !158)
!221 = !DILocation(line: 291, column: 15, scope: !158)
!222 = !DILocation(line: 291, column: 39, scope: !158)
!223 = !DILocation(line: 291, column: 37, scope: !158)
!224 = !DILocation(line: 291, column: 11, scope: !158)
!225 = !DILocation(line: 292, column: 3, scope: !158)
!226 = !DILocation(line: 293, column: 2, scope: !158)
!227 = !DILocation(line: 269, column: 25, scope: !154)
!228 = !DILocation(line: 269, column: 2, scope: !154)
!229 = distinct !{!229, !156, !230, !120}
!230 = !DILocation(line: 293, column: 2, scope: !151)
!231 = !DILocation(line: 327, column: 1, scope: !80)
!232 = distinct !DISubprogram(name: "Proc1", scope: !3, file: !3, line: 329, type: !233, scopeLine: 331, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!233 = !DISubroutineType(types: !234)
!234 = !{!26, !14}
!235 = !DILocalVariable(name: "PtrParIn", arg: 1, scope: !232, file: !3, line: 330, type: !14)
!236 = !DILocation(line: 330, column: 15, scope: !232)
!237 = !DILocation(line: 335, column: 2, scope: !232)
!238 = !DILocation(line: 335, column: 12, scope: !232)
!239 = !DILocation(line: 335, column: 20, scope: !232)
!240 = !DILocation(line: 336, column: 23, scope: !232)
!241 = !DILocation(line: 336, column: 33, scope: !232)
!242 = !DILocation(line: 336, column: 2, scope: !232)
!243 = !DILocation(line: 336, column: 13, scope: !232)
!244 = !DILocation(line: 336, column: 21, scope: !232)
!245 = !DILocation(line: 337, column: 23, scope: !232)
!246 = !DILocation(line: 337, column: 33, scope: !232)
!247 = !DILocation(line: 337, column: 2, scope: !232)
!248 = !DILocation(line: 337, column: 13, scope: !232)
!249 = !DILocation(line: 337, column: 21, scope: !232)
!250 = !DILocation(line: 351, column: 1, scope: !232)
!251 = distinct !DISubprogram(name: "Proc2", scope: !3, file: !3, line: 353, type: !252, scopeLine: 355, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!252 = !DISubroutineType(types: !253)
!253 = !{!26, !254}
!254 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!255 = !DILocalVariable(name: "IntParIO", arg: 1, scope: !251, file: !3, line: 354, type: !254)
!256 = !DILocation(line: 354, column: 13, scope: !251)
!257 = !DILocalVariable(name: "IntLoc", scope: !251, file: !3, line: 356, type: !25)
!258 = !DILocation(line: 356, column: 18, scope: !251)
!259 = !DILocalVariable(name: "EnumLoc", scope: !251, file: !3, line: 357, type: !22)
!260 = !DILocation(line: 357, column: 19, scope: !251)
!261 = !DILocation(line: 359, column: 12, scope: !251)
!262 = !DILocation(line: 359, column: 11, scope: !251)
!263 = !DILocation(line: 359, column: 21, scope: !251)
!264 = !DILocation(line: 359, column: 9, scope: !251)
!265 = !DILocation(line: 360, column: 2, scope: !251)
!266 = !DILocation(line: 362, column: 7, scope: !267)
!267 = distinct !DILexicalBlock(scope: !268, file: !3, line: 362, column: 7)
!268 = distinct !DILexicalBlock(scope: !269, file: !3, line: 361, column: 2)
!269 = distinct !DILexicalBlock(scope: !270, file: !3, line: 360, column: 2)
!270 = distinct !DILexicalBlock(scope: !251, file: !3, line: 360, column: 2)
!271 = !DILocation(line: 362, column: 17, scope: !267)
!272 = !DILocation(line: 364, column: 4, scope: !273)
!273 = distinct !DILexicalBlock(scope: !267, file: !3, line: 363, column: 3)
!274 = !DILocation(line: 365, column: 16, scope: !273)
!275 = !DILocation(line: 365, column: 25, scope: !273)
!276 = !DILocation(line: 365, column: 23, scope: !273)
!277 = !DILocation(line: 365, column: 5, scope: !273)
!278 = !DILocation(line: 365, column: 14, scope: !273)
!279 = !DILocation(line: 366, column: 12, scope: !273)
!280 = !DILocation(line: 367, column: 3, scope: !273)
!281 = !DILocation(line: 368, column: 7, scope: !282)
!282 = distinct !DILexicalBlock(scope: !268, file: !3, line: 368, column: 7)
!283 = !DILocation(line: 368, column: 15, scope: !282)
!284 = !DILocation(line: 369, column: 4, scope: !282)
!285 = !DILocation(line: 360, column: 2, scope: !269)
!286 = distinct !{!286, !287, !288}
!287 = !DILocation(line: 360, column: 2, scope: !270)
!288 = !DILocation(line: 370, column: 2, scope: !270)
!289 = !DILocation(line: 371, column: 1, scope: !251)
!290 = distinct !DISubprogram(name: "Proc3", scope: !3, file: !3, line: 373, type: !291, scopeLine: 375, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!291 = !DISubroutineType(types: !292)
!292 = !{!26, !293}
!293 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!294 = !DILocalVariable(name: "PtrParOut", arg: 1, scope: !290, file: !3, line: 374, type: !293)
!295 = !DILocation(line: 374, column: 12, scope: !290)
!296 = !DILocation(line: 376, column: 6, scope: !297)
!297 = distinct !DILexicalBlock(scope: !290, file: !3, line: 376, column: 6)
!298 = !DILocation(line: 376, column: 13, scope: !297)
!299 = !DILocation(line: 377, column: 16, scope: !297)
!300 = !DILocation(line: 377, column: 24, scope: !297)
!301 = !DILocation(line: 377, column: 4, scope: !297)
!302 = !DILocation(line: 377, column: 14, scope: !297)
!303 = !DILocation(line: 377, column: 3, scope: !297)
!304 = !DILocation(line: 379, column: 11, scope: !297)
!305 = !DILocation(line: 380, column: 12, scope: !290)
!306 = !DILocation(line: 380, column: 22, scope: !290)
!307 = !DILocation(line: 380, column: 30, scope: !290)
!308 = !DILocation(line: 380, column: 2, scope: !290)
!309 = !DILocation(line: 381, column: 1, scope: !290)
!310 = distinct !DISubprogram(name: "Proc4", scope: !3, file: !3, line: 383, type: !76, scopeLine: 384, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!311 = !DILocalVariable(name: "BoolLoc", scope: !310, file: !3, line: 385, type: !45)
!312 = !DILocation(line: 385, column: 14, scope: !310)
!313 = !DILocation(line: 387, column: 12, scope: !310)
!314 = !DILocation(line: 387, column: 22, scope: !310)
!315 = !DILocation(line: 387, column: 10, scope: !310)
!316 = !DILocation(line: 388, column: 13, scope: !310)
!317 = !DILocation(line: 388, column: 10, scope: !310)
!318 = !DILocation(line: 389, column: 12, scope: !310)
!319 = !DILocation(line: 390, column: 1, scope: !310)
!320 = distinct !DISubprogram(name: "Proc5", scope: !3, file: !3, line: 392, type: !76, scopeLine: 393, spFlags: DISPFlagDefinition, unit: !2)
!321 = !DILocation(line: 394, column: 12, scope: !320)
!322 = !DILocation(line: 395, column: 11, scope: !320)
!323 = !DILocation(line: 396, column: 1, scope: !320)
!324 = distinct !DISubprogram(name: "Proc6", scope: !3, file: !3, line: 400, type: !325, scopeLine: 403, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!325 = !DISubroutineType(types: !326)
!326 = !{!26, !22, !327}
!327 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!328 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !324, file: !3, line: 401, type: !22)
!329 = !DILocation(line: 401, column: 17, scope: !324)
!330 = !DILocalVariable(name: "EnumParOut", arg: 2, scope: !324, file: !3, line: 402, type: !327)
!331 = !DILocation(line: 402, column: 18, scope: !324)
!332 = !DILocation(line: 404, column: 16, scope: !324)
!333 = !DILocation(line: 404, column: 3, scope: !324)
!334 = !DILocation(line: 404, column: 14, scope: !324)
!335 = !DILocation(line: 405, column: 14, scope: !336)
!336 = distinct !DILexicalBlock(scope: !324, file: !3, line: 405, column: 6)
!337 = !DILocation(line: 405, column: 8, scope: !336)
!338 = !DILocation(line: 405, column: 6, scope: !336)
!339 = !DILocation(line: 406, column: 4, scope: !336)
!340 = !DILocation(line: 406, column: 15, scope: !336)
!341 = !DILocation(line: 406, column: 3, scope: !336)
!342 = !DILocation(line: 407, column: 10, scope: !324)
!343 = !DILocation(line: 407, column: 2, scope: !324)
!344 = !DILocation(line: 409, column: 16, scope: !345)
!345 = distinct !DILexicalBlock(scope: !324, file: !3, line: 408, column: 2)
!346 = !DILocation(line: 409, column: 27, scope: !345)
!347 = !DILocation(line: 409, column: 37, scope: !345)
!348 = !DILocation(line: 410, column: 19, scope: !349)
!349 = distinct !DILexicalBlock(scope: !345, file: !3, line: 410, column: 19)
!350 = !DILocation(line: 410, column: 27, scope: !349)
!351 = !DILocation(line: 410, column: 35, scope: !349)
!352 = !DILocation(line: 410, column: 46, scope: !349)
!353 = !DILocation(line: 410, column: 34, scope: !349)
!354 = !DILocation(line: 411, column: 10, scope: !349)
!355 = !DILocation(line: 411, column: 21, scope: !349)
!356 = !DILocation(line: 412, column: 4, scope: !345)
!357 = !DILocation(line: 413, column: 16, scope: !345)
!358 = !DILocation(line: 413, column: 27, scope: !345)
!359 = !DILocation(line: 413, column: 37, scope: !345)
!360 = !DILocation(line: 414, column: 15, scope: !345)
!361 = !DILocation(line: 415, column: 16, scope: !345)
!362 = !DILocation(line: 415, column: 27, scope: !345)
!363 = !DILocation(line: 416, column: 2, scope: !345)
!364 = !DILocation(line: 417, column: 1, scope: !324)
!365 = distinct !DISubprogram(name: "Proc7", scope: !3, file: !3, line: 419, type: !366, scopeLine: 423, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!366 = !DISubroutineType(types: !367)
!367 = !{!26, !25, !25, !254}
!368 = !DILocalVariable(name: "IntParI1", arg: 1, scope: !365, file: !3, line: 420, type: !25)
!369 = !DILocation(line: 420, column: 12, scope: !365)
!370 = !DILocalVariable(name: "IntParI2", arg: 2, scope: !365, file: !3, line: 421, type: !25)
!371 = !DILocation(line: 421, column: 12, scope: !365)
!372 = !DILocalVariable(name: "IntParOut", arg: 3, scope: !365, file: !3, line: 422, type: !254)
!373 = !DILocation(line: 422, column: 13, scope: !365)
!374 = !DILocalVariable(name: "IntLoc", scope: !365, file: !3, line: 424, type: !25)
!375 = !DILocation(line: 424, column: 17, scope: !365)
!376 = !DILocation(line: 426, column: 11, scope: !365)
!377 = !DILocation(line: 426, column: 20, scope: !365)
!378 = !DILocation(line: 426, column: 9, scope: !365)
!379 = !DILocation(line: 427, column: 15, scope: !365)
!380 = !DILocation(line: 427, column: 26, scope: !365)
!381 = !DILocation(line: 427, column: 24, scope: !365)
!382 = !DILocation(line: 427, column: 3, scope: !365)
!383 = !DILocation(line: 427, column: 13, scope: !365)
!384 = !DILocation(line: 428, column: 1, scope: !365)
!385 = distinct !DISubprogram(name: "Proc8", scope: !3, file: !3, line: 430, type: !386, scopeLine: 435, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!386 = !DISubroutineType(types: !387)
!387 = !{!26, !388, !389, !25, !25}
!388 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!389 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !53, size: 64)
!390 = !DILocalVariable(name: "Array1Par", arg: 1, scope: !385, file: !3, line: 431, type: !388)
!391 = !DILocation(line: 431, column: 11, scope: !385)
!392 = !DILocalVariable(name: "Array2Par", arg: 2, scope: !385, file: !3, line: 432, type: !389)
!393 = !DILocation(line: 432, column: 11, scope: !385)
!394 = !DILocalVariable(name: "IntParI1", arg: 3, scope: !385, file: !3, line: 433, type: !25)
!395 = !DILocation(line: 433, column: 12, scope: !385)
!396 = !DILocalVariable(name: "IntParI2", arg: 4, scope: !385, file: !3, line: 434, type: !25)
!397 = !DILocation(line: 434, column: 12, scope: !385)
!398 = !DILocalVariable(name: "IntLoc", scope: !385, file: !3, line: 436, type: !25)
!399 = !DILocation(line: 436, column: 17, scope: !385)
!400 = !DILocalVariable(name: "IntIndex", scope: !385, file: !3, line: 437, type: !25)
!401 = !DILocation(line: 437, column: 17, scope: !385)
!402 = !DILocation(line: 439, column: 11, scope: !385)
!403 = !DILocation(line: 439, column: 20, scope: !385)
!404 = !DILocation(line: 439, column: 9, scope: !385)
!405 = !DILocation(line: 440, column: 22, scope: !385)
!406 = !DILocation(line: 440, column: 2, scope: !385)
!407 = !DILocation(line: 440, column: 12, scope: !385)
!408 = !DILocation(line: 440, column: 20, scope: !385)
!409 = !DILocation(line: 441, column: 24, scope: !385)
!410 = !DILocation(line: 441, column: 34, scope: !385)
!411 = !DILocation(line: 441, column: 2, scope: !385)
!412 = !DILocation(line: 441, column: 12, scope: !385)
!413 = !DILocation(line: 441, column: 18, scope: !385)
!414 = !DILocation(line: 441, column: 22, scope: !385)
!415 = !DILocation(line: 442, column: 25, scope: !385)
!416 = !DILocation(line: 442, column: 2, scope: !385)
!417 = !DILocation(line: 442, column: 12, scope: !385)
!418 = !DILocation(line: 442, column: 18, scope: !385)
!419 = !DILocation(line: 442, column: 23, scope: !385)
!420 = !DILocation(line: 443, column: 18, scope: !421)
!421 = distinct !DILexicalBlock(scope: !385, file: !3, line: 443, column: 2)
!422 = !DILocation(line: 443, column: 16, scope: !421)
!423 = !DILocation(line: 443, column: 7, scope: !421)
!424 = !DILocation(line: 443, column: 26, scope: !425)
!425 = distinct !DILexicalBlock(scope: !421, file: !3, line: 443, column: 2)
!426 = !DILocation(line: 443, column: 39, scope: !425)
!427 = !DILocation(line: 443, column: 45, scope: !425)
!428 = !DILocation(line: 443, column: 35, scope: !425)
!429 = !DILocation(line: 443, column: 2, scope: !421)
!430 = !DILocation(line: 444, column: 33, scope: !425)
!431 = !DILocation(line: 444, column: 3, scope: !425)
!432 = !DILocation(line: 444, column: 13, scope: !425)
!433 = !DILocation(line: 444, column: 21, scope: !425)
!434 = !DILocation(line: 444, column: 31, scope: !425)
!435 = !DILocation(line: 443, column: 50, scope: !425)
!436 = !DILocation(line: 443, column: 2, scope: !425)
!437 = distinct !{!437, !429, !438, !120}
!438 = !DILocation(line: 444, column: 33, scope: !421)
!439 = !DILocation(line: 445, column: 4, scope: !385)
!440 = !DILocation(line: 445, column: 14, scope: !385)
!441 = !DILocation(line: 445, column: 22, scope: !385)
!442 = !DILocation(line: 445, column: 28, scope: !385)
!443 = !DILocation(line: 445, column: 2, scope: !385)
!444 = !DILocation(line: 446, column: 33, scope: !385)
!445 = !DILocation(line: 446, column: 43, scope: !385)
!446 = !DILocation(line: 446, column: 2, scope: !385)
!447 = !DILocation(line: 446, column: 12, scope: !385)
!448 = !DILocation(line: 446, column: 18, scope: !385)
!449 = !DILocation(line: 446, column: 23, scope: !385)
!450 = !DILocation(line: 446, column: 31, scope: !385)
!451 = !DILocation(line: 447, column: 10, scope: !385)
!452 = !DILocation(line: 448, column: 1, scope: !385)
!453 = distinct !DISubprogram(name: "Func1", scope: !3, file: !3, line: 450, type: !454, scopeLine: 453, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!454 = !DISubroutineType(types: !455)
!455 = !{!22, !456, !456}
!456 = !DIDerivedType(tag: DW_TAG_typedef, name: "CapitalLetter", file: !3, line: 139, baseType: !30)
!457 = !DILocalVariable(name: "CharPar1", arg: 1, scope: !453, file: !3, line: 451, type: !456)
!458 = !DILocation(line: 451, column: 15, scope: !453)
!459 = !DILocalVariable(name: "CharPar2", arg: 2, scope: !453, file: !3, line: 452, type: !456)
!460 = !DILocation(line: 452, column: 15, scope: !453)
!461 = !DILocalVariable(name: "CharLoc1", scope: !453, file: !3, line: 454, type: !456)
!462 = !DILocation(line: 454, column: 20, scope: !453)
!463 = !DILocalVariable(name: "CharLoc2", scope: !453, file: !3, line: 455, type: !456)
!464 = !DILocation(line: 455, column: 20, scope: !453)
!465 = !DILocation(line: 457, column: 13, scope: !453)
!466 = !DILocation(line: 457, column: 11, scope: !453)
!467 = !DILocation(line: 458, column: 13, scope: !453)
!468 = !DILocation(line: 458, column: 11, scope: !453)
!469 = !DILocation(line: 459, column: 6, scope: !470)
!470 = distinct !DILexicalBlock(scope: !453, file: !3, line: 459, column: 6)
!471 = !DILocation(line: 459, column: 18, scope: !470)
!472 = !DILocation(line: 459, column: 15, scope: !470)
!473 = !DILocation(line: 460, column: 3, scope: !470)
!474 = !DILocation(line: 462, column: 3, scope: !470)
!475 = !DILocation(line: 463, column: 1, scope: !453)
!476 = distinct !DISubprogram(name: "Func2", scope: !3, file: !3, line: 465, type: !477, scopeLine: 468, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!477 = !DISubroutineType(types: !478)
!478 = !{!45, !479, !479}
!479 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!480 = !DILocalVariable(name: "StrParI1", arg: 1, scope: !476, file: !3, line: 466, type: !479)
!481 = !DILocation(line: 466, column: 10, scope: !476)
!482 = !DILocalVariable(name: "StrParI2", arg: 2, scope: !476, file: !3, line: 467, type: !479)
!483 = !DILocation(line: 467, column: 10, scope: !476)
!484 = !DILocalVariable(name: "IntLoc", scope: !476, file: !3, line: 469, type: !485)
!485 = !DIDerivedType(tag: DW_TAG_typedef, name: "OneToThirty", file: !3, line: 137, baseType: !26)
!486 = !DILocation(line: 469, column: 19, scope: !476)
!487 = !DILocalVariable(name: "CharLoc", scope: !476, file: !3, line: 470, type: !456)
!488 = !DILocation(line: 470, column: 20, scope: !476)
!489 = !DILocation(line: 472, column: 9, scope: !476)
!490 = !DILocation(line: 473, column: 2, scope: !476)
!491 = !DILocation(line: 473, column: 9, scope: !476)
!492 = !DILocation(line: 473, column: 16, scope: !476)
!493 = !DILocation(line: 474, column: 13, scope: !494)
!494 = distinct !DILexicalBlock(scope: !476, file: !3, line: 474, column: 7)
!495 = !DILocation(line: 474, column: 22, scope: !494)
!496 = !DILocation(line: 474, column: 31, scope: !494)
!497 = !DILocation(line: 474, column: 40, scope: !494)
!498 = !DILocation(line: 474, column: 46, scope: !494)
!499 = !DILocation(line: 474, column: 7, scope: !494)
!500 = !DILocation(line: 474, column: 51, scope: !494)
!501 = !DILocation(line: 476, column: 12, scope: !502)
!502 = distinct !DILexicalBlock(scope: !494, file: !3, line: 475, column: 3)
!503 = !DILocation(line: 477, column: 4, scope: !502)
!504 = !DILocation(line: 478, column: 3, scope: !502)
!505 = distinct !{!505, !490, !506, !120}
!506 = !DILocation(line: 478, column: 3, scope: !476)
!507 = !DILocation(line: 479, column: 6, scope: !508)
!508 = distinct !DILexicalBlock(scope: !476, file: !3, line: 479, column: 6)
!509 = !DILocation(line: 479, column: 14, scope: !508)
!510 = !DILocation(line: 479, column: 21, scope: !508)
!511 = !DILocation(line: 479, column: 24, scope: !508)
!512 = !DILocation(line: 479, column: 32, scope: !508)
!513 = !DILocation(line: 480, column: 10, scope: !508)
!514 = !DILocation(line: 480, column: 3, scope: !508)
!515 = !DILocation(line: 481, column: 6, scope: !516)
!516 = distinct !DILexicalBlock(scope: !476, file: !3, line: 481, column: 6)
!517 = !DILocation(line: 481, column: 14, scope: !516)
!518 = !DILocation(line: 482, column: 3, scope: !516)
!519 = !DILocation(line: 485, column: 14, scope: !520)
!520 = distinct !DILexicalBlock(scope: !521, file: !3, line: 485, column: 7)
!521 = distinct !DILexicalBlock(scope: !516, file: !3, line: 484, column: 2)
!522 = !DILocation(line: 485, column: 24, scope: !520)
!523 = !DILocation(line: 485, column: 7, scope: !520)
!524 = !DILocation(line: 485, column: 34, scope: !520)
!525 = !DILocation(line: 487, column: 11, scope: !526)
!526 = distinct !DILexicalBlock(scope: !520, file: !3, line: 486, column: 3)
!527 = !DILocation(line: 488, column: 4, scope: !526)
!528 = !DILocation(line: 491, column: 4, scope: !520)
!529 = !DILocation(line: 493, column: 1, scope: !476)
!530 = distinct !DISubprogram(name: "Func3", scope: !3, file: !3, line: 495, type: !531, scopeLine: 497, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !81)
!531 = !DISubroutineType(types: !532)
!532 = !{!45, !22}
!533 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !530, file: !3, line: 496, type: !22)
!534 = !DILocation(line: 496, column: 17, scope: !530)
!535 = !DILocalVariable(name: "EnumLoc", scope: !530, file: !3, line: 498, type: !22)
!536 = !DILocation(line: 498, column: 18, scope: !530)
!537 = !DILocation(line: 500, column: 12, scope: !530)
!538 = !DILocation(line: 500, column: 10, scope: !530)
!539 = !DILocation(line: 501, column: 6, scope: !540)
!540 = distinct !DILexicalBlock(scope: !530, file: !3, line: 501, column: 6)
!541 = !DILocation(line: 501, column: 14, scope: !540)
!542 = !DILocation(line: 501, column: 25, scope: !540)
!543 = !DILocation(line: 502, column: 2, scope: !530)
!544 = !DILocation(line: 503, column: 1, scope: !530)
