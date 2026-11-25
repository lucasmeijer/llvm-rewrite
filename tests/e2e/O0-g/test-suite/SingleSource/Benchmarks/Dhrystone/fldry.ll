; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/fldry.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/fldry.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/fldry.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.Record = type { ptr, i32, i32, double, [31 x i8] }

@Version = dso_local global [4 x i8] c"1.1\00", align 1, !dbg !0
@.str = private unnamed_addr constant [53 x i8] c"calculate floating dhrystones using doubles size %d\0A\00", align 1, !dbg !36
@PtrGlbNext = dso_local global ptr null, align 8, !dbg !69
@PtrGlb = dso_local global ptr null, align 8, !dbg !67
@.str.1 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, SOME STRING\00", align 1, !dbg !41
@.str.2 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 1'ST STRING\00", align 1, !dbg !43
@Array2Glob = dso_local global [51 x [51 x double]] zeroinitializer, align 16, !dbg !62
@.str.3 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 2'ND STRING\00", align 1, !dbg !45
@BoolGlob = dso_local global i32 0, align 4, !dbg !49
@Array1Glob = dso_local global [51 x double] zeroinitializer, align 16, !dbg !56
@Char2Glob = dso_local global i8 0, align 1, !dbg !54
@Char1Glob = dso_local global i8 0, align 1, !dbg !52
@IntGlob = dso_local global double 0.000000e+00, align 8, !dbg !47

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !81 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !87, !DIExpression(), !88)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !89, !DIExpression(), !90)
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef 8), !dbg !91
  %7 = call i32 @Proc0(), !dbg !92
  ret i32 0, !dbg !93
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc0() #0 !dbg !94 {
  %1 = alloca i32, align 4
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  %7 = alloca i32, align 4
  %8 = alloca [31 x i8], align 16
  %9 = alloca [31 x i8], align 16
  %10 = alloca i32, align 4
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
    #dbg_declare(ptr %2, !97, !DIExpression(), !98)
    #dbg_declare(ptr %3, !99, !DIExpression(), !100)
    #dbg_declare(ptr %4, !101, !DIExpression(), !102)
    #dbg_declare(ptr %5, !103, !DIExpression(), !104)
    #dbg_declare(ptr %6, !105, !DIExpression(), !106)
    #dbg_declare(ptr %7, !107, !DIExpression(), !108)
    #dbg_declare(ptr %8, !109, !DIExpression(), !110)
    #dbg_declare(ptr %9, !111, !DIExpression(), !112)
    #dbg_declare(ptr %10, !113, !DIExpression(), !114)
    #dbg_declare(ptr %11, !115, !DIExpression(), !117)
    #dbg_declare(ptr %12, !118, !DIExpression(), !119)
    #dbg_declare(ptr %13, !120, !DIExpression(), !121)
  %14 = call i64 @clock() #6, !dbg !122
  store i64 %14, ptr %11, align 8, !dbg !123
  store i32 0, ptr %10, align 4, !dbg !124
  br label %15, !dbg !126

15:                                               ; preds = %19, %0
  %16 = load i32, ptr %10, align 4, !dbg !127
  %17 = icmp ult i32 %16, 100000000, !dbg !129
  br i1 %17, label %18, label %22, !dbg !130

18:                                               ; preds = %15
  br label %19, !dbg !130

19:                                               ; preds = %18
  %20 = load i32, ptr %10, align 4, !dbg !131
  %21 = add i32 %20, 1, !dbg !131
  store i32 %21, ptr %10, align 4, !dbg !131
  br label %15, !dbg !132, !llvm.loop !133

22:                                               ; preds = %15
  %23 = call i64 @clock() #6, !dbg !136
  %24 = load i64, ptr %11, align 8, !dbg !137
  %25 = sub nsw i64 %23, %24, !dbg !138
  store i64 %25, ptr %13, align 8, !dbg !139
  %26 = call noalias ptr @malloc(i64 noundef 56) #7, !dbg !140
  store ptr %26, ptr @PtrGlbNext, align 8, !dbg !141
  %27 = call noalias ptr @malloc(i64 noundef 56) #7, !dbg !142
  store ptr %27, ptr @PtrGlb, align 8, !dbg !143
  %28 = load ptr, ptr @PtrGlbNext, align 8, !dbg !144
  %29 = load ptr, ptr @PtrGlb, align 8, !dbg !145
  %30 = getelementptr inbounds nuw %struct.Record, ptr %29, i32 0, i32 0, !dbg !146
  store ptr %28, ptr %30, align 8, !dbg !147
  %31 = load ptr, ptr @PtrGlb, align 8, !dbg !148
  %32 = getelementptr inbounds nuw %struct.Record, ptr %31, i32 0, i32 1, !dbg !149
  store i32 0, ptr %32, align 8, !dbg !150
  %33 = load ptr, ptr @PtrGlb, align 8, !dbg !151
  %34 = getelementptr inbounds nuw %struct.Record, ptr %33, i32 0, i32 2, !dbg !152
  store i32 10001, ptr %34, align 4, !dbg !153
  %35 = load ptr, ptr @PtrGlb, align 8, !dbg !154
  %36 = getelementptr inbounds nuw %struct.Record, ptr %35, i32 0, i32 3, !dbg !155
  store double 4.000000e+01, ptr %36, align 8, !dbg !156
  %37 = load ptr, ptr @PtrGlb, align 8, !dbg !157
  %38 = getelementptr inbounds nuw %struct.Record, ptr %37, i32 0, i32 4, !dbg !158
  %39 = getelementptr inbounds [31 x i8], ptr %38, i64 0, i64 0, !dbg !157
  %40 = call ptr @strcpy(ptr noundef %39, ptr noundef @.str.1) #6, !dbg !159
  %41 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !160
  %42 = call ptr @strcpy(ptr noundef %41, ptr noundef @.str.2) #6, !dbg !161
  store double 1.000000e+01, ptr getelementptr inbounds nuw (i8, ptr @Array2Glob, i64 3320), align 8, !dbg !162
  %43 = call i64 @clock() #6, !dbg !163
  store i64 %43, ptr %11, align 8, !dbg !164
  store i32 0, ptr %10, align 4, !dbg !165
  br label %44, !dbg !167

44:                                               ; preds = %110, %22
  %45 = load i32, ptr %10, align 4, !dbg !168
  %46 = icmp ult i32 %45, 100000000, !dbg !170
  br i1 %46, label %47, label %113, !dbg !171

47:                                               ; preds = %44
  %48 = call i32 @Proc5(), !dbg !172
  %49 = call i32 @Proc4(), !dbg !174
  store double 2.000000e+00, ptr %2, align 8, !dbg !175
  store double 3.000000e+00, ptr %3, align 8, !dbg !176
  %50 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !177
  %51 = call ptr @strcpy(ptr noundef %50, ptr noundef @.str.3) #6, !dbg !178
  store i32 10000, ptr %7, align 4, !dbg !179
  %52 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !180
  %53 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !181
  %54 = call i32 @Func2(ptr noundef %52, ptr noundef %53), !dbg !182
  %55 = icmp ne i32 %54, 0, !dbg !183
  %56 = xor i1 %55, true, !dbg !183
  %57 = zext i1 %56 to i32, !dbg !183
  store i32 %57, ptr @BoolGlob, align 4, !dbg !184
  br label %58, !dbg !185

58:                                               ; preds = %62, %47
  %59 = load double, ptr %2, align 8, !dbg !186
  %60 = load double, ptr %3, align 8, !dbg !187
  %61 = fcmp olt double %59, %60, !dbg !188
  br i1 %61, label %62, label %72, !dbg !185

62:                                               ; preds = %58
  %63 = load double, ptr %2, align 8, !dbg !189
  %64 = load double, ptr %3, align 8, !dbg !191
  %65 = fneg double %64, !dbg !192
  %66 = call double @llvm.fmuladd.f64(double 5.000000e+00, double %63, double %65), !dbg !192
  store double %66, ptr %4, align 8, !dbg !193
  %67 = load double, ptr %2, align 8, !dbg !194
  %68 = load double, ptr %3, align 8, !dbg !195
  %69 = call i32 @Proc7(double noundef %67, double noundef %68, ptr noundef %4), !dbg !196
  %70 = load double, ptr %2, align 8, !dbg !197
  %71 = fadd double %70, 1.000000e+00, !dbg !197
  store double %71, ptr %2, align 8, !dbg !197
  br label %58, !dbg !185, !llvm.loop !198

72:                                               ; preds = %58
  %73 = load double, ptr %2, align 8, !dbg !200
  %74 = load double, ptr %4, align 8, !dbg !201
  %75 = call i32 @Proc8(ptr noundef @Array1Glob, ptr noundef @Array2Glob, double noundef %73, double noundef %74), !dbg !202
  %76 = load ptr, ptr @PtrGlb, align 8, !dbg !203
  %77 = call i32 @Proc1(ptr noundef %76), !dbg !204
  store i8 65, ptr %6, align 1, !dbg !205
  br label %78, !dbg !207

78:                                               ; preds = %93, %72
  %79 = load i8, ptr %6, align 1, !dbg !208
  %80 = sext i8 %79 to i32, !dbg !208
  %81 = load i8, ptr @Char2Glob, align 1, !dbg !210
  %82 = sext i8 %81 to i32, !dbg !210
  %83 = icmp sle i32 %80, %82, !dbg !211
  br i1 %83, label %84, label %96, !dbg !212

84:                                               ; preds = %78
  %85 = load i32, ptr %7, align 4, !dbg !213
  %86 = load i8, ptr %6, align 1, !dbg !215
  %87 = sext i8 %86 to i32, !dbg !215
  %88 = call i32 @Func1(i32 noundef %87, i32 noundef 67), !dbg !216
  %89 = icmp eq i32 %85, %88, !dbg !217
  br i1 %89, label %90, label %92, !dbg !217

90:                                               ; preds = %84
  %91 = call i32 @Proc6(i32 noundef 0, ptr noundef %7), !dbg !218
  br label %92, !dbg !218

92:                                               ; preds = %90, %84
  br label %93, !dbg !219

93:                                               ; preds = %92
  %94 = load i8, ptr %6, align 1, !dbg !220
  %95 = add i8 %94, 1, !dbg !220
  store i8 %95, ptr %6, align 1, !dbg !220
  br label %78, !dbg !221, !llvm.loop !222

96:                                               ; preds = %78
  %97 = load double, ptr %3, align 8, !dbg !224
  %98 = load double, ptr %2, align 8, !dbg !225
  %99 = fmul double %97, %98, !dbg !226
  store double %99, ptr %4, align 8, !dbg !227
  %100 = load double, ptr %4, align 8, !dbg !228
  %101 = load double, ptr %2, align 8, !dbg !229
  %102 = fdiv double %100, %101, !dbg !230
  store double %102, ptr %3, align 8, !dbg !231
  %103 = load double, ptr %4, align 8, !dbg !232
  %104 = load double, ptr %3, align 8, !dbg !233
  %105 = fsub double %103, %104, !dbg !234
  %106 = load double, ptr %2, align 8, !dbg !235
  %107 = fneg double %106, !dbg !236
  %108 = call double @llvm.fmuladd.f64(double 7.000000e+00, double %105, double %107), !dbg !236
  store double %108, ptr %3, align 8, !dbg !237
  %109 = call i32 @Proc2(ptr noundef %2), !dbg !238
  br label %110, !dbg !239

110:                                              ; preds = %96
  %111 = load i32, ptr %10, align 4, !dbg !240
  %112 = add i32 %111, 1, !dbg !240
  store i32 %112, ptr %10, align 4, !dbg !240
  br label %44, !dbg !241, !llvm.loop !242

113:                                              ; preds = %44
  %114 = load i32, ptr %1, align 4, !dbg !244
  ret i32 %114, !dbg !244
}

; Function Attrs: nounwind
declare i64 @clock() #2

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #3

; Function Attrs: nounwind
declare ptr @strcpy(ptr noundef, ptr noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #4

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc1(ptr noundef %0) #0 !dbg !245 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !248, !DIExpression(), !249)
  %4 = load ptr, ptr %3, align 8, !dbg !250
  %5 = getelementptr inbounds nuw %struct.Record, ptr %4, i32 0, i32 3, !dbg !251
  store double 5.000000e+00, ptr %5, align 8, !dbg !252
  %6 = load ptr, ptr %3, align 8, !dbg !253
  %7 = getelementptr inbounds nuw %struct.Record, ptr %6, i32 0, i32 3, !dbg !254
  %8 = load double, ptr %7, align 8, !dbg !254
  %9 = load ptr, ptr %3, align 8, !dbg !255
  %10 = getelementptr inbounds nuw %struct.Record, ptr %9, i32 0, i32 0, !dbg !255
  %11 = load ptr, ptr %10, align 8, !dbg !255
  %12 = getelementptr inbounds nuw %struct.Record, ptr %11, i32 0, i32 3, !dbg !256
  store double %8, ptr %12, align 8, !dbg !257
  %13 = load ptr, ptr %3, align 8, !dbg !258
  %14 = getelementptr inbounds nuw %struct.Record, ptr %13, i32 0, i32 0, !dbg !259
  %15 = load ptr, ptr %14, align 8, !dbg !259
  %16 = load ptr, ptr %3, align 8, !dbg !260
  %17 = getelementptr inbounds nuw %struct.Record, ptr %16, i32 0, i32 0, !dbg !260
  %18 = load ptr, ptr %17, align 8, !dbg !260
  %19 = getelementptr inbounds nuw %struct.Record, ptr %18, i32 0, i32 0, !dbg !261
  store ptr %15, ptr %19, align 8, !dbg !262
  %20 = load i32, ptr %2, align 4, !dbg !263
  ret i32 %20, !dbg !263
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc2(ptr noundef %0) #0 !dbg !264 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca double, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !268, !DIExpression(), !269)
    #dbg_declare(ptr %4, !270, !DIExpression(), !271)
    #dbg_declare(ptr %5, !272, !DIExpression(), !273)
  %6 = load ptr, ptr %3, align 8, !dbg !274
  %7 = load double, ptr %6, align 8, !dbg !275
  %8 = fadd double %7, 1.000000e+01, !dbg !276
  store double %8, ptr %4, align 8, !dbg !277
  br label %9, !dbg !278

9:                                                ; preds = %24, %1
  %10 = load i8, ptr @Char1Glob, align 1, !dbg !279
  %11 = sext i8 %10 to i32, !dbg !279
  %12 = icmp eq i32 %11, 65, !dbg !284
  br i1 %12, label %13, label %20, !dbg !284

13:                                               ; preds = %9
  %14 = load double, ptr %4, align 8, !dbg !285
  %15 = fadd double %14, -1.000000e+00, !dbg !285
  store double %15, ptr %4, align 8, !dbg !285
  %16 = load double, ptr %4, align 8, !dbg !287
  %17 = load double, ptr @IntGlob, align 8, !dbg !288
  %18 = fsub double %16, %17, !dbg !289
  %19 = load ptr, ptr %3, align 8, !dbg !290
  store double %18, ptr %19, align 8, !dbg !291
  store i32 0, ptr %5, align 4, !dbg !292
  br label %20, !dbg !293

20:                                               ; preds = %13, %9
  %21 = load i32, ptr %5, align 4, !dbg !294
  %22 = icmp eq i32 %21, 0, !dbg !296
  br i1 %22, label %23, label %24, !dbg !296

23:                                               ; preds = %20
  br label %25, !dbg !297

24:                                               ; preds = %20
  br label %9, !dbg !298, !llvm.loop !299

25:                                               ; preds = %23
  %26 = load i32, ptr %2, align 4, !dbg !302
  ret i32 %26, !dbg !302
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc3(ptr noundef %0) #0 !dbg !303 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !307, !DIExpression(), !308)
  %4 = load ptr, ptr @PtrGlb, align 8, !dbg !309
  %5 = icmp ne ptr %4, null, !dbg !311
  br i1 %5, label %6, label %11, !dbg !311

6:                                                ; preds = %1
  %7 = load ptr, ptr @PtrGlb, align 8, !dbg !312
  %8 = getelementptr inbounds nuw %struct.Record, ptr %7, i32 0, i32 0, !dbg !313
  %9 = load ptr, ptr %8, align 8, !dbg !313
  %10 = load ptr, ptr %3, align 8, !dbg !314
  store ptr %9, ptr %10, align 8, !dbg !315
  br label %12, !dbg !316

11:                                               ; preds = %1
  store double 1.000000e+02, ptr @IntGlob, align 8, !dbg !317
  br label %12

12:                                               ; preds = %11, %6
  %13 = load double, ptr @IntGlob, align 8, !dbg !318
  %14 = load ptr, ptr @PtrGlb, align 8, !dbg !319
  %15 = getelementptr inbounds nuw %struct.Record, ptr %14, i32 0, i32 3, !dbg !320
  %16 = call i32 (i32, double, ptr, ...) @Proc7(i32 noundef 10, double noundef %13, ptr noundef %15), !dbg !321
  %17 = load i32, ptr %2, align 4, !dbg !322
  ret i32 %17, !dbg !322
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc4() #0 !dbg !323 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
    #dbg_declare(ptr %2, !324, !DIExpression(), !325)
  %3 = load i8, ptr @Char1Glob, align 1, !dbg !326
  %4 = sext i8 %3 to i32, !dbg !326
  %5 = icmp eq i32 %4, 65, !dbg !327
  %6 = zext i1 %5 to i32, !dbg !327
  store i32 %6, ptr %2, align 4, !dbg !328
  %7 = load i32, ptr @BoolGlob, align 4, !dbg !329
  %8 = load i32, ptr %2, align 4, !dbg !330
  %9 = or i32 %8, %7, !dbg !330
  store i32 %9, ptr %2, align 4, !dbg !330
  store i8 66, ptr @Char2Glob, align 1, !dbg !331
  %10 = load i32, ptr %1, align 4, !dbg !332
  ret i32 %10, !dbg !332
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc5() #0 !dbg !333 {
  %1 = alloca i32, align 4
  store i8 65, ptr @Char1Glob, align 1, !dbg !334
  store i32 0, ptr @BoolGlob, align 4, !dbg !335
  %2 = load i32, ptr %1, align 4, !dbg !336
  ret i32 %2, !dbg !336
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc6(i32 noundef %0, ptr noundef %1) #0 !dbg !337 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !341, !DIExpression(), !342)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !343, !DIExpression(), !344)
  %6 = load i32, ptr %4, align 4, !dbg !345
  %7 = load ptr, ptr %5, align 8, !dbg !346
  store i32 %6, ptr %7, align 4, !dbg !347
  %8 = load i32, ptr %4, align 4, !dbg !348
  %9 = call i32 @Func3(i32 noundef %8), !dbg !350
  %10 = icmp ne i32 %9, 0, !dbg !350
  br i1 %10, label %13, label %11, !dbg !351

11:                                               ; preds = %2
  %12 = load ptr, ptr %5, align 8, !dbg !352
  store i32 10002, ptr %12, align 4, !dbg !353
  br label %13, !dbg !354

13:                                               ; preds = %11, %2
  %14 = load i32, ptr %4, align 4, !dbg !355
  switch i32 %14, label %30 [
    i32 0, label %15
    i32 10000, label %17
    i32 10001, label %25
    i32 10002, label %27
    i32 10003, label %28
  ], !dbg !356

15:                                               ; preds = %13
  %16 = load ptr, ptr %5, align 8, !dbg !357
  store i32 0, ptr %16, align 4, !dbg !359
  br label %30, !dbg !360

17:                                               ; preds = %13
  %18 = load double, ptr @IntGlob, align 8, !dbg !361
  %19 = fcmp ogt double %18, 1.000000e+02, !dbg !363
  br i1 %19, label %20, label %22, !dbg !363

20:                                               ; preds = %17
  %21 = load ptr, ptr %5, align 8, !dbg !364
  store i32 0, ptr %21, align 4, !dbg !365
  br label %24, !dbg !366

22:                                               ; preds = %17
  %23 = load ptr, ptr %5, align 8, !dbg !367
  store i32 10002, ptr %23, align 4, !dbg !368
  br label %24

24:                                               ; preds = %22, %20
  br label %30, !dbg !369

25:                                               ; preds = %13
  %26 = load ptr, ptr %5, align 8, !dbg !370
  store i32 10000, ptr %26, align 4, !dbg !371
  br label %30, !dbg !372

27:                                               ; preds = %13
  br label %30, !dbg !373

28:                                               ; preds = %13
  %29 = load ptr, ptr %5, align 8, !dbg !374
  store i32 10001, ptr %29, align 4, !dbg !375
  br label %30, !dbg !376

30:                                               ; preds = %28, %13, %27, %25, %24, %15
  %31 = load i32, ptr %3, align 4, !dbg !377
  ret i32 %31, !dbg !377
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc7(double noundef %0, double noundef %1, ptr noundef %2) #0 !dbg !378 {
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca ptr, align 8
  %8 = alloca double, align 8
  store double %0, ptr %5, align 8
    #dbg_declare(ptr %5, !381, !DIExpression(), !382)
  store double %1, ptr %6, align 8
    #dbg_declare(ptr %6, !383, !DIExpression(), !384)
  store ptr %2, ptr %7, align 8
    #dbg_declare(ptr %7, !385, !DIExpression(), !386)
    #dbg_declare(ptr %8, !387, !DIExpression(), !388)
  %9 = load double, ptr %5, align 8, !dbg !389
  %10 = fadd double %9, 2.000000e+00, !dbg !390
  store double %10, ptr %8, align 8, !dbg !391
  %11 = load double, ptr %6, align 8, !dbg !392
  %12 = load double, ptr %8, align 8, !dbg !393
  %13 = fadd double %11, %12, !dbg !394
  %14 = load ptr, ptr %7, align 8, !dbg !395
  store double %13, ptr %14, align 8, !dbg !396
  %15 = load i32, ptr %4, align 4, !dbg !397
  ret i32 %15, !dbg !397
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Proc8(ptr noundef %0, ptr noundef %1, double noundef %2, double noundef %3) #0 !dbg !398 {
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca double, align 8
  %9 = alloca double, align 8
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  store ptr %0, ptr %6, align 8
    #dbg_declare(ptr %6, !403, !DIExpression(), !404)
  store ptr %1, ptr %7, align 8
    #dbg_declare(ptr %7, !405, !DIExpression(), !406)
  store double %2, ptr %8, align 8
    #dbg_declare(ptr %8, !407, !DIExpression(), !408)
  store double %3, ptr %9, align 8
    #dbg_declare(ptr %9, !409, !DIExpression(), !410)
    #dbg_declare(ptr %10, !411, !DIExpression(), !412)
    #dbg_declare(ptr %11, !413, !DIExpression(), !414)
  %12 = load double, ptr %8, align 8, !dbg !415
  %13 = fadd double %12, 5.000000e+00, !dbg !416
  store double %13, ptr %10, align 8, !dbg !417
  %14 = load double, ptr %9, align 8, !dbg !418
  %15 = load ptr, ptr %6, align 8, !dbg !419
  %16 = load double, ptr %10, align 8, !dbg !420
  %17 = fptosi double %16 to i32, !dbg !421
  %18 = sext i32 %17 to i64, !dbg !419
  %19 = getelementptr inbounds double, ptr %15, i64 %18, !dbg !419
  store double %14, ptr %19, align 8, !dbg !422
  %20 = load ptr, ptr %6, align 8, !dbg !423
  %21 = load double, ptr %10, align 8, !dbg !424
  %22 = fptosi double %21 to i32, !dbg !425
  %23 = sext i32 %22 to i64, !dbg !423
  %24 = getelementptr inbounds double, ptr %20, i64 %23, !dbg !423
  %25 = load double, ptr %24, align 8, !dbg !423
  %26 = load ptr, ptr %6, align 8, !dbg !426
  %27 = load double, ptr %10, align 8, !dbg !427
  %28 = fptosi double %27 to i32, !dbg !428
  %29 = add nsw i32 %28, 1, !dbg !429
  %30 = sext i32 %29 to i64, !dbg !426
  %31 = getelementptr inbounds double, ptr %26, i64 %30, !dbg !426
  store double %25, ptr %31, align 8, !dbg !430
  %32 = load double, ptr %10, align 8, !dbg !431
  %33 = load ptr, ptr %6, align 8, !dbg !432
  %34 = load double, ptr %10, align 8, !dbg !433
  %35 = fptosi double %34 to i32, !dbg !434
  %36 = add nsw i32 %35, 30, !dbg !435
  %37 = sext i32 %36 to i64, !dbg !432
  %38 = getelementptr inbounds double, ptr %33, i64 %37, !dbg !432
  store double %32, ptr %38, align 8, !dbg !436
  %39 = load double, ptr %10, align 8, !dbg !437
  store double %39, ptr %11, align 8, !dbg !439
  br label %40, !dbg !440

40:                                               ; preds = %56, %4
  %41 = load double, ptr %11, align 8, !dbg !441
  %42 = load double, ptr %10, align 8, !dbg !443
  %43 = fadd double %42, 1.000000e+00, !dbg !444
  %44 = fcmp ole double %41, %43, !dbg !445
  br i1 %44, label %45, label %59, !dbg !446

45:                                               ; preds = %40
  %46 = load double, ptr %10, align 8, !dbg !447
  %47 = load ptr, ptr %7, align 8, !dbg !448
  %48 = load double, ptr %10, align 8, !dbg !449
  %49 = fptosi double %48 to i32, !dbg !450
  %50 = sext i32 %49 to i64, !dbg !448
  %51 = getelementptr inbounds [51 x double], ptr %47, i64 %50, !dbg !448
  %52 = load double, ptr %11, align 8, !dbg !451
  %53 = fptosi double %52 to i32, !dbg !452
  %54 = sext i32 %53 to i64, !dbg !448
  %55 = getelementptr inbounds [51 x double], ptr %51, i64 0, i64 %54, !dbg !448
  store double %46, ptr %55, align 8, !dbg !453
  br label %56, !dbg !448

56:                                               ; preds = %45
  %57 = load double, ptr %11, align 8, !dbg !454
  %58 = fadd double %57, 1.000000e+00, !dbg !454
  store double %58, ptr %11, align 8, !dbg !454
  br label %40, !dbg !455, !llvm.loop !456

59:                                               ; preds = %40
  %60 = load ptr, ptr %7, align 8, !dbg !458
  %61 = load double, ptr %10, align 8, !dbg !459
  %62 = fptosi double %61 to i32, !dbg !460
  %63 = sext i32 %62 to i64, !dbg !458
  %64 = getelementptr inbounds [51 x double], ptr %60, i64 %63, !dbg !458
  %65 = load double, ptr %10, align 8, !dbg !461
  %66 = fptosi double %65 to i32, !dbg !462
  %67 = sub nsw i32 %66, 1, !dbg !463
  %68 = sext i32 %67 to i64, !dbg !458
  %69 = getelementptr inbounds [51 x double], ptr %64, i64 0, i64 %68, !dbg !458
  %70 = load double, ptr %69, align 8, !dbg !464
  %71 = fadd double %70, 1.000000e+00, !dbg !464
  store double %71, ptr %69, align 8, !dbg !464
  %72 = load ptr, ptr %6, align 8, !dbg !465
  %73 = load double, ptr %10, align 8, !dbg !466
  %74 = fptosi double %73 to i32, !dbg !467
  %75 = sext i32 %74 to i64, !dbg !465
  %76 = getelementptr inbounds double, ptr %72, i64 %75, !dbg !465
  %77 = load double, ptr %76, align 8, !dbg !465
  %78 = load ptr, ptr %7, align 8, !dbg !468
  %79 = load double, ptr %10, align 8, !dbg !469
  %80 = fptosi double %79 to i32, !dbg !470
  %81 = add nsw i32 %80, 20, !dbg !471
  %82 = sext i32 %81 to i64, !dbg !468
  %83 = getelementptr inbounds [51 x double], ptr %78, i64 %82, !dbg !468
  %84 = load double, ptr %10, align 8, !dbg !472
  %85 = fptosi double %84 to i32, !dbg !473
  %86 = sext i32 %85 to i64, !dbg !468
  %87 = getelementptr inbounds [51 x double], ptr %83, i64 0, i64 %86, !dbg !468
  store double %77, ptr %87, align 8, !dbg !474
  store double 5.000000e+00, ptr @IntGlob, align 8, !dbg !475
  %88 = load i32, ptr %5, align 4, !dbg !476
  ret i32 %88, !dbg !476
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Func1(i32 noundef %0, i32 noundef %1) #0 !dbg !477 {
  %3 = alloca i32, align 4
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = trunc i32 %0 to i8
  %9 = trunc i32 %1 to i8
  store i8 %8, ptr %4, align 1
    #dbg_declare(ptr %4, !481, !DIExpression(), !482)
  store i8 %9, ptr %5, align 1
    #dbg_declare(ptr %5, !483, !DIExpression(), !484)
    #dbg_declare(ptr %6, !485, !DIExpression(), !486)
    #dbg_declare(ptr %7, !487, !DIExpression(), !488)
  %10 = load i8, ptr %4, align 1, !dbg !489
  store i8 %10, ptr %6, align 1, !dbg !490
  %11 = load i8, ptr %6, align 1, !dbg !491
  store i8 %11, ptr %7, align 1, !dbg !492
  %12 = load i8, ptr %7, align 1, !dbg !493
  %13 = sext i8 %12 to i32, !dbg !493
  %14 = load i8, ptr %5, align 1, !dbg !495
  %15 = sext i8 %14 to i32, !dbg !495
  %16 = icmp ne i32 %13, %15, !dbg !496
  br i1 %16, label %17, label %18, !dbg !496

17:                                               ; preds = %2
  store i32 0, ptr %3, align 4, !dbg !497
  br label %19, !dbg !497

18:                                               ; preds = %2
  store i32 10000, ptr %3, align 4, !dbg !498
  br label %19, !dbg !498

19:                                               ; preds = %18, %17
  %20 = load i32, ptr %3, align 4, !dbg !499
  ret i32 %20, !dbg !499
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Func2(ptr noundef %0, ptr noundef %1) #0 !dbg !500 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca double, align 8
  %7 = alloca i8, align 1
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !503, !DIExpression(), !504)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !505, !DIExpression(), !506)
    #dbg_declare(ptr %6, !507, !DIExpression(), !509)
    #dbg_declare(ptr %7, !510, !DIExpression(), !511)
  store double 1.000000e+00, ptr %6, align 8, !dbg !512
  br label %8, !dbg !513

8:                                                ; preds = %32, %2
  %9 = load double, ptr %6, align 8, !dbg !514
  %10 = fcmp ole double %9, 1.000000e+00, !dbg !515
  br i1 %10, label %11, label %33, !dbg !513

11:                                               ; preds = %8
  %12 = load ptr, ptr %4, align 8, !dbg !516
  %13 = load double, ptr %6, align 8, !dbg !518
  %14 = fptosi double %13 to i32, !dbg !519
  %15 = sext i32 %14 to i64, !dbg !516
  %16 = getelementptr inbounds i8, ptr %12, i64 %15, !dbg !516
  %17 = load i8, ptr %16, align 1, !dbg !516
  %18 = sext i8 %17 to i32, !dbg !516
  %19 = load ptr, ptr %5, align 8, !dbg !520
  %20 = load double, ptr %6, align 8, !dbg !521
  %21 = fptosi double %20 to i32, !dbg !522
  %22 = add nsw i32 %21, 1, !dbg !523
  %23 = sext i32 %22 to i64, !dbg !520
  %24 = getelementptr inbounds i8, ptr %19, i64 %23, !dbg !520
  %25 = load i8, ptr %24, align 1, !dbg !520
  %26 = sext i8 %25 to i32, !dbg !520
  %27 = call i32 @Func1(i32 noundef %18, i32 noundef %26), !dbg !524
  %28 = icmp eq i32 %27, 0, !dbg !525
  br i1 %28, label %29, label %32, !dbg !525

29:                                               ; preds = %11
  store i8 65, ptr %7, align 1, !dbg !526
  %30 = load double, ptr %6, align 8, !dbg !528
  %31 = fadd double %30, 1.000000e+00, !dbg !528
  store double %31, ptr %6, align 8, !dbg !528
  br label %32, !dbg !529

32:                                               ; preds = %29, %11
  br label %8, !dbg !513, !llvm.loop !530

33:                                               ; preds = %8
  %34 = load i8, ptr %7, align 1, !dbg !532
  %35 = sext i8 %34 to i32, !dbg !532
  %36 = icmp sge i32 %35, 87, !dbg !534
  br i1 %36, label %37, label %42, !dbg !535

37:                                               ; preds = %33
  %38 = load i8, ptr %7, align 1, !dbg !536
  %39 = sext i8 %38 to i32, !dbg !536
  %40 = icmp sle i32 %39, 90, !dbg !537
  br i1 %40, label %41, label %42, !dbg !535

41:                                               ; preds = %37
  store double 7.000000e+00, ptr %6, align 8, !dbg !538
  br label %42, !dbg !539

42:                                               ; preds = %41, %37, %33
  %43 = load i8, ptr %7, align 1, !dbg !540
  %44 = sext i8 %43 to i32, !dbg !540
  %45 = icmp eq i32 %44, 88, !dbg !542
  br i1 %45, label %46, label %47, !dbg !542

46:                                               ; preds = %42
  store i32 1, ptr %3, align 4, !dbg !543
  br label %56, !dbg !543

47:                                               ; preds = %42
  %48 = load ptr, ptr %4, align 8, !dbg !544
  %49 = load ptr, ptr %5, align 8, !dbg !547
  %50 = call i32 @strcmp(ptr noundef %48, ptr noundef %49) #8, !dbg !548
  %51 = icmp sgt i32 %50, 0, !dbg !549
  br i1 %51, label %52, label %55, !dbg !549

52:                                               ; preds = %47
  %53 = load double, ptr %6, align 8, !dbg !550
  %54 = fadd double %53, 7.000000e+00, !dbg !550
  store double %54, ptr %6, align 8, !dbg !550
  store i32 1, ptr %3, align 4, !dbg !552
  br label %56, !dbg !552

55:                                               ; preds = %47
  store i32 0, ptr %3, align 4, !dbg !553
  br label %56, !dbg !553

56:                                               ; preds = %55, %52, %46
  %57 = load i32, ptr %3, align 4, !dbg !554
  ret i32 %57, !dbg !554
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Func3(i32 noundef %0) #0 !dbg !555 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !558, !DIExpression(), !559)
    #dbg_declare(ptr %4, !560, !DIExpression(), !561)
  %5 = load i32, ptr %3, align 4, !dbg !562
  store i32 %5, ptr %4, align 4, !dbg !563
  %6 = load i32, ptr %4, align 4, !dbg !564
  %7 = icmp eq i32 %6, 10001, !dbg !566
  br i1 %7, label %8, label %9, !dbg !566

8:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !567
  br label %10, !dbg !567

9:                                                ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !568
  br label %10, !dbg !568

10:                                               ; preds = %9, %8
  %11 = load i32, ptr %2, align 4, !dbg !569
  ret i32 %11, !dbg !569
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }
attributes #7 = { nounwind allocsize(0) }
attributes #8 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!74, !75, !76, !77, !78, !79}
!llvm.ident = !{!80}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Version", scope: !2, file: !3, line: 117, type: !71, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, enums: !4, retainedTypes: !13, globals: !35, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/fldry.c", directory: ".", checksumkind: CSK_MD5, checksum: "00e90dbbdc6413ffccf7ac295298289d")
!4 = !{!5}
!5 = !DICompositeType(tag: DW_TAG_enumeration_type, file: !3, line: 134, baseType: !6, size: 32, elements: !7)
!6 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!7 = !{!8, !9, !10, !11, !12}
!8 = !DIEnumerator(name: "Ident1", value: 0)
!9 = !DIEnumerator(name: "Ident2", value: 10000)
!10 = !DIEnumerator(name: "Ident3", value: 10001)
!11 = !DIEnumerator(name: "Ident4", value: 10002)
!12 = !DIEnumerator(name: "Ident5", value: 10003)
!13 = !{!14, !33, !34}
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
!24 = !DIDerivedType(tag: DW_TAG_member, name: "IntComp", scope: !17, file: !3, line: 149, baseType: !25, size: 64, offset: 128)
!25 = !DIDerivedType(tag: DW_TAG_typedef, name: "OneToFifty", file: !3, line: 138, baseType: !26)
!26 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "StringComp", scope: !17, file: !3, line: 150, baseType: !28, size: 248, offset: 192)
!28 = !DIDerivedType(tag: DW_TAG_typedef, name: "String30", file: !3, line: 140, baseType: !29)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 248, elements: !31)
!30 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!31 = !{!32}
!32 = !DISubrange(count: 31)
!33 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !{!0, !36, !41, !43, !45, !47, !49, !52, !54, !56, !62, !67, !69}
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !3, line: 191, type: !38, isLocal: true, isDefinition: true)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 424, elements: !39)
!39 = !{!40}
!40 = !DISubrange(count: 53)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(scope: null, file: !3, line: 259, type: !29, isLocal: true, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !3, line: 261, type: !29, isLocal: true, isDefinition: true)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(scope: null, file: !3, line: 283, type: !29, isLocal: true, isDefinition: true)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "IntGlob", scope: !2, file: !3, line: 201, type: !26, isLocal: false, isDefinition: true)
!49 = !DIGlobalVariableExpression(var: !50, expr: !DIExpression())
!50 = distinct !DIGlobalVariable(name: "BoolGlob", scope: !2, file: !3, line: 202, type: !51, isLocal: false, isDefinition: true)
!51 = !DIDerivedType(tag: DW_TAG_typedef, name: "boolean", file: !3, line: 155, baseType: !34)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "Char1Glob", scope: !2, file: !3, line: 203, type: !30, isLocal: false, isDefinition: true)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(name: "Char2Glob", scope: !2, file: !3, line: 204, type: !30, isLocal: false, isDefinition: true)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "Array1Glob", scope: !2, file: !3, line: 205, type: !58, isLocal: false, isDefinition: true)
!58 = !DIDerivedType(tag: DW_TAG_typedef, name: "Array1Dim", file: !3, line: 141, baseType: !59)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 3264, elements: !60)
!60 = !{!61}
!61 = !DISubrange(count: 51)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(name: "Array2Glob", scope: !2, file: !3, line: 206, type: !64, isLocal: false, isDefinition: true)
!64 = !DIDerivedType(tag: DW_TAG_typedef, name: "Array2Dim", file: !3, line: 142, baseType: !65)
!65 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 166464, elements: !66)
!66 = !{!61, !61}
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(name: "PtrGlb", scope: !2, file: !3, line: 207, type: !14, isLocal: false, isDefinition: true)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(name: "PtrGlbNext", scope: !2, file: !3, line: 208, type: !14, isLocal: false, isDefinition: true)
!71 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 32, elements: !72)
!72 = !{!73}
!73 = !DISubrange(count: 4)
!74 = !{i32 7, !"Dwarf Version", i32 5}
!75 = !{i32 2, !"Debug Info Version", i32 3}
!76 = !{i32 8, !"PIC Level", i32 2}
!77 = !{i32 7, !"PIE Level", i32 2}
!78 = !{i32 7, !"uwtable", i32 2}
!79 = !{i32 7, !"frame-pointer", i32 2}
!80 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!81 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 187, type: !82, scopeLine: 190, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!82 = !DISubroutineType(types: !83)
!83 = !{!34, !34, !84}
!84 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !85, size: 64)
!85 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!86 = !{}
!87 = !DILocalVariable(name: "argc", arg: 1, scope: !81, file: !3, line: 188, type: !34)
!88 = !DILocation(line: 188, column: 5, scope: !81)
!89 = !DILocalVariable(name: "argv", arg: 2, scope: !81, file: !3, line: 189, type: !84)
!90 = !DILocation(line: 189, column: 8, scope: !81)
!91 = !DILocation(line: 191, column: 3, scope: !81)
!92 = !DILocation(line: 194, column: 2, scope: !81)
!93 = !DILocation(line: 195, column: 9, scope: !81)
!94 = distinct !DISubprogram(name: "Proc0", scope: !3, file: !3, line: 210, type: !95, scopeLine: 211, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!95 = !DISubroutineType(types: !96)
!96 = !{!34}
!97 = !DILocalVariable(name: "IntLoc1", scope: !94, file: !3, line: 212, type: !25)
!98 = !DILocation(line: 212, column: 14, scope: !94)
!99 = !DILocalVariable(name: "IntLoc2", scope: !94, file: !3, line: 213, type: !25)
!100 = !DILocation(line: 213, column: 18, scope: !94)
!101 = !DILocalVariable(name: "IntLoc3", scope: !94, file: !3, line: 214, type: !25)
!102 = !DILocation(line: 214, column: 14, scope: !94)
!103 = !DILocalVariable(name: "CharLoc", scope: !94, file: !3, line: 215, type: !30)
!104 = !DILocation(line: 215, column: 12, scope: !94)
!105 = !DILocalVariable(name: "CharIndex", scope: !94, file: !3, line: 216, type: !30)
!106 = !DILocation(line: 216, column: 12, scope: !94)
!107 = !DILocalVariable(name: "EnumLoc", scope: !94, file: !3, line: 217, type: !22)
!108 = !DILocation(line: 217, column: 16, scope: !94)
!109 = !DILocalVariable(name: "String1Loc", scope: !94, file: !3, line: 218, type: !28)
!110 = !DILocation(line: 218, column: 12, scope: !94)
!111 = !DILocalVariable(name: "String2Loc", scope: !94, file: !3, line: 219, type: !28)
!112 = !DILocation(line: 219, column: 12, scope: !94)
!113 = !DILocalVariable(name: "i", scope: !94, file: !3, line: 220, type: !6)
!114 = !DILocation(line: 220, column: 24, scope: !94)
!115 = !DILocalVariable(name: "starttime", scope: !94, file: !3, line: 223, type: !116)
!116 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!117 = !DILocation(line: 223, column: 9, scope: !94)
!118 = !DILocalVariable(name: "benchtime", scope: !94, file: !3, line: 224, type: !116)
!119 = !DILocation(line: 224, column: 9, scope: !94)
!120 = !DILocalVariable(name: "nulltime", scope: !94, file: !3, line: 225, type: !116)
!121 = !DILocation(line: 225, column: 9, scope: !94)
!122 = !DILocation(line: 227, column: 14, scope: !94)
!123 = !DILocation(line: 227, column: 12, scope: !94)
!124 = !DILocation(line: 228, column: 9, scope: !125)
!125 = distinct !DILexicalBlock(scope: !94, file: !3, line: 228, column: 2)
!126 = !DILocation(line: 228, column: 7, scope: !125)
!127 = !DILocation(line: 228, column: 14, scope: !128)
!128 = distinct !DILexicalBlock(scope: !125, file: !3, line: 228, column: 2)
!129 = !DILocation(line: 228, column: 16, scope: !128)
!130 = !DILocation(line: 228, column: 2, scope: !125)
!131 = !DILocation(line: 228, column: 25, scope: !128)
!132 = !DILocation(line: 228, column: 2, scope: !128)
!133 = distinct !{!133, !130, !134, !135}
!134 = !DILocation(line: 228, column: 29, scope: !125)
!135 = !{!"llvm.loop.mustprogress"}
!136 = !DILocation(line: 229, column: 13, scope: !94)
!137 = !DILocation(line: 229, column: 23, scope: !94)
!138 = !DILocation(line: 229, column: 21, scope: !94)
!139 = !DILocation(line: 229, column: 11, scope: !94)
!140 = !DILocation(line: 253, column: 27, scope: !94)
!141 = !DILocation(line: 253, column: 13, scope: !94)
!142 = !DILocation(line: 254, column: 23, scope: !94)
!143 = !DILocation(line: 254, column: 9, scope: !94)
!144 = !DILocation(line: 255, column: 20, scope: !94)
!145 = !DILocation(line: 255, column: 2, scope: !94)
!146 = !DILocation(line: 255, column: 10, scope: !94)
!147 = !DILocation(line: 255, column: 18, scope: !94)
!148 = !DILocation(line: 256, column: 2, scope: !94)
!149 = !DILocation(line: 256, column: 10, scope: !94)
!150 = !DILocation(line: 256, column: 16, scope: !94)
!151 = !DILocation(line: 257, column: 2, scope: !94)
!152 = !DILocation(line: 257, column: 10, scope: !94)
!153 = !DILocation(line: 257, column: 19, scope: !94)
!154 = !DILocation(line: 258, column: 2, scope: !94)
!155 = !DILocation(line: 258, column: 10, scope: !94)
!156 = !DILocation(line: 258, column: 18, scope: !94)
!157 = !DILocation(line: 259, column: 9, scope: !94)
!158 = !DILocation(line: 259, column: 17, scope: !94)
!159 = !DILocation(line: 259, column: 2, scope: !94)
!160 = !DILocation(line: 261, column: 9, scope: !94)
!161 = !DILocation(line: 261, column: 2, scope: !94)
!162 = !DILocation(line: 263, column: 19, scope: !94)
!163 = !DILocation(line: 269, column: 14, scope: !94)
!164 = !DILocation(line: 269, column: 12, scope: !94)
!165 = !DILocation(line: 277, column: 9, scope: !166)
!166 = distinct !DILexicalBlock(scope: !94, file: !3, line: 277, column: 2)
!167 = !DILocation(line: 277, column: 7, scope: !166)
!168 = !DILocation(line: 277, column: 14, scope: !169)
!169 = distinct !DILexicalBlock(scope: !166, file: !3, line: 277, column: 2)
!170 = !DILocation(line: 277, column: 16, scope: !169)
!171 = !DILocation(line: 277, column: 2, scope: !166)
!172 = !DILocation(line: 279, column: 3, scope: !173)
!173 = distinct !DILexicalBlock(scope: !169, file: !3, line: 278, column: 2)
!174 = !DILocation(line: 280, column: 3, scope: !173)
!175 = !DILocation(line: 281, column: 11, scope: !173)
!176 = !DILocation(line: 282, column: 11, scope: !173)
!177 = !DILocation(line: 283, column: 10, scope: !173)
!178 = !DILocation(line: 283, column: 3, scope: !173)
!179 = !DILocation(line: 284, column: 11, scope: !173)
!180 = !DILocation(line: 285, column: 22, scope: !173)
!181 = !DILocation(line: 285, column: 34, scope: !173)
!182 = !DILocation(line: 285, column: 16, scope: !173)
!183 = !DILocation(line: 285, column: 14, scope: !173)
!184 = !DILocation(line: 285, column: 12, scope: !173)
!185 = !DILocation(line: 286, column: 3, scope: !173)
!186 = !DILocation(line: 286, column: 10, scope: !173)
!187 = !DILocation(line: 286, column: 20, scope: !173)
!188 = !DILocation(line: 286, column: 18, scope: !173)
!189 = !DILocation(line: 288, column: 20, scope: !190)
!190 = distinct !DILexicalBlock(scope: !173, file: !3, line: 287, column: 3)
!191 = !DILocation(line: 288, column: 30, scope: !190)
!192 = !DILocation(line: 288, column: 28, scope: !190)
!193 = !DILocation(line: 288, column: 12, scope: !190)
!194 = !DILocation(line: 289, column: 10, scope: !190)
!195 = !DILocation(line: 289, column: 19, scope: !190)
!196 = !DILocation(line: 289, column: 4, scope: !190)
!197 = !DILocation(line: 290, column: 4, scope: !190)
!198 = distinct !{!198, !185, !199, !135}
!199 = !DILocation(line: 291, column: 3, scope: !173)
!200 = !DILocation(line: 292, column: 33, scope: !173)
!201 = !DILocation(line: 292, column: 42, scope: !173)
!202 = !DILocation(line: 292, column: 3, scope: !173)
!203 = !DILocation(line: 293, column: 9, scope: !173)
!204 = !DILocation(line: 293, column: 3, scope: !173)
!205 = !DILocation(line: 294, column: 18, scope: !206)
!206 = distinct !DILexicalBlock(scope: !173, file: !3, line: 294, column: 3)
!207 = !DILocation(line: 294, column: 8, scope: !206)
!208 = !DILocation(line: 294, column: 25, scope: !209)
!209 = distinct !DILexicalBlock(scope: !206, file: !3, line: 294, column: 3)
!210 = !DILocation(line: 294, column: 38, scope: !209)
!211 = !DILocation(line: 294, column: 35, scope: !209)
!212 = !DILocation(line: 294, column: 3, scope: !206)
!213 = !DILocation(line: 295, column: 8, scope: !214)
!214 = distinct !DILexicalBlock(scope: !209, file: !3, line: 295, column: 8)
!215 = !DILocation(line: 295, column: 25, scope: !214)
!216 = !DILocation(line: 295, column: 19, scope: !214)
!217 = !DILocation(line: 295, column: 16, scope: !214)
!218 = !DILocation(line: 296, column: 5, scope: !214)
!219 = !DILocation(line: 295, column: 39, scope: !214)
!220 = !DILocation(line: 294, column: 49, scope: !209)
!221 = !DILocation(line: 294, column: 3, scope: !209)
!222 = distinct !{!222, !212, !223, !135}
!223 = !DILocation(line: 296, column: 27, scope: !206)
!224 = !DILocation(line: 297, column: 13, scope: !173)
!225 = !DILocation(line: 297, column: 23, scope: !173)
!226 = !DILocation(line: 297, column: 21, scope: !173)
!227 = !DILocation(line: 297, column: 11, scope: !173)
!228 = !DILocation(line: 298, column: 13, scope: !173)
!229 = !DILocation(line: 298, column: 23, scope: !173)
!230 = !DILocation(line: 298, column: 21, scope: !173)
!231 = !DILocation(line: 298, column: 11, scope: !173)
!232 = !DILocation(line: 299, column: 20, scope: !173)
!233 = !DILocation(line: 299, column: 30, scope: !173)
!234 = !DILocation(line: 299, column: 28, scope: !173)
!235 = !DILocation(line: 299, column: 41, scope: !173)
!236 = !DILocation(line: 299, column: 39, scope: !173)
!237 = !DILocation(line: 299, column: 11, scope: !173)
!238 = !DILocation(line: 300, column: 3, scope: !173)
!239 = !DILocation(line: 301, column: 2, scope: !173)
!240 = !DILocation(line: 277, column: 25, scope: !169)
!241 = !DILocation(line: 277, column: 2, scope: !169)
!242 = distinct !{!242, !171, !243, !135}
!243 = !DILocation(line: 301, column: 2, scope: !166)
!244 = !DILocation(line: 335, column: 1, scope: !94)
!245 = distinct !DISubprogram(name: "Proc1", scope: !3, file: !3, line: 337, type: !246, scopeLine: 339, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!246 = !DISubroutineType(types: !247)
!247 = !{!34, !14}
!248 = !DILocalVariable(name: "PtrParIn", arg: 1, scope: !245, file: !3, line: 338, type: !14)
!249 = !DILocation(line: 338, column: 15, scope: !245)
!250 = !DILocation(line: 343, column: 2, scope: !245)
!251 = !DILocation(line: 343, column: 12, scope: !245)
!252 = !DILocation(line: 343, column: 20, scope: !245)
!253 = !DILocation(line: 344, column: 23, scope: !245)
!254 = !DILocation(line: 344, column: 33, scope: !245)
!255 = !DILocation(line: 344, column: 2, scope: !245)
!256 = !DILocation(line: 344, column: 13, scope: !245)
!257 = !DILocation(line: 344, column: 21, scope: !245)
!258 = !DILocation(line: 345, column: 23, scope: !245)
!259 = !DILocation(line: 345, column: 33, scope: !245)
!260 = !DILocation(line: 345, column: 2, scope: !245)
!261 = !DILocation(line: 345, column: 13, scope: !245)
!262 = !DILocation(line: 345, column: 21, scope: !245)
!263 = !DILocation(line: 359, column: 1, scope: !245)
!264 = distinct !DISubprogram(name: "Proc2", scope: !3, file: !3, line: 361, type: !265, scopeLine: 363, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!265 = !DISubroutineType(types: !266)
!266 = !{!34, !267}
!267 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!268 = !DILocalVariable(name: "IntParIO", arg: 1, scope: !264, file: !3, line: 362, type: !267)
!269 = !DILocation(line: 362, column: 13, scope: !264)
!270 = !DILocalVariable(name: "IntLoc", scope: !264, file: !3, line: 364, type: !25)
!271 = !DILocation(line: 364, column: 18, scope: !264)
!272 = !DILocalVariable(name: "EnumLoc", scope: !264, file: !3, line: 365, type: !22)
!273 = !DILocation(line: 365, column: 19, scope: !264)
!274 = !DILocation(line: 367, column: 12, scope: !264)
!275 = !DILocation(line: 367, column: 11, scope: !264)
!276 = !DILocation(line: 367, column: 21, scope: !264)
!277 = !DILocation(line: 367, column: 9, scope: !264)
!278 = !DILocation(line: 368, column: 2, scope: !264)
!279 = !DILocation(line: 370, column: 7, scope: !280)
!280 = distinct !DILexicalBlock(scope: !281, file: !3, line: 370, column: 7)
!281 = distinct !DILexicalBlock(scope: !282, file: !3, line: 369, column: 2)
!282 = distinct !DILexicalBlock(scope: !283, file: !3, line: 368, column: 2)
!283 = distinct !DILexicalBlock(scope: !264, file: !3, line: 368, column: 2)
!284 = !DILocation(line: 370, column: 17, scope: !280)
!285 = !DILocation(line: 372, column: 4, scope: !286)
!286 = distinct !DILexicalBlock(scope: !280, file: !3, line: 371, column: 3)
!287 = !DILocation(line: 373, column: 16, scope: !286)
!288 = !DILocation(line: 373, column: 25, scope: !286)
!289 = !DILocation(line: 373, column: 23, scope: !286)
!290 = !DILocation(line: 373, column: 5, scope: !286)
!291 = !DILocation(line: 373, column: 14, scope: !286)
!292 = !DILocation(line: 374, column: 12, scope: !286)
!293 = !DILocation(line: 375, column: 3, scope: !286)
!294 = !DILocation(line: 376, column: 7, scope: !295)
!295 = distinct !DILexicalBlock(scope: !281, file: !3, line: 376, column: 7)
!296 = !DILocation(line: 376, column: 15, scope: !295)
!297 = !DILocation(line: 377, column: 4, scope: !295)
!298 = !DILocation(line: 368, column: 2, scope: !282)
!299 = distinct !{!299, !300, !301}
!300 = !DILocation(line: 368, column: 2, scope: !283)
!301 = !DILocation(line: 378, column: 2, scope: !283)
!302 = !DILocation(line: 379, column: 1, scope: !264)
!303 = distinct !DISubprogram(name: "Proc3", scope: !3, file: !3, line: 381, type: !304, scopeLine: 383, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!304 = !DISubroutineType(types: !305)
!305 = !{!34, !306}
!306 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!307 = !DILocalVariable(name: "PtrParOut", arg: 1, scope: !303, file: !3, line: 382, type: !306)
!308 = !DILocation(line: 382, column: 12, scope: !303)
!309 = !DILocation(line: 384, column: 6, scope: !310)
!310 = distinct !DILexicalBlock(scope: !303, file: !3, line: 384, column: 6)
!311 = !DILocation(line: 384, column: 13, scope: !310)
!312 = !DILocation(line: 385, column: 16, scope: !310)
!313 = !DILocation(line: 385, column: 24, scope: !310)
!314 = !DILocation(line: 385, column: 4, scope: !310)
!315 = !DILocation(line: 385, column: 14, scope: !310)
!316 = !DILocation(line: 385, column: 3, scope: !310)
!317 = !DILocation(line: 387, column: 11, scope: !310)
!318 = !DILocation(line: 388, column: 12, scope: !303)
!319 = !DILocation(line: 388, column: 22, scope: !303)
!320 = !DILocation(line: 388, column: 30, scope: !303)
!321 = !DILocation(line: 388, column: 2, scope: !303)
!322 = !DILocation(line: 389, column: 1, scope: !303)
!323 = distinct !DISubprogram(name: "Proc4", scope: !3, file: !3, line: 391, type: !95, scopeLine: 392, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!324 = !DILocalVariable(name: "BoolLoc", scope: !323, file: !3, line: 393, type: !51)
!325 = !DILocation(line: 393, column: 14, scope: !323)
!326 = !DILocation(line: 395, column: 12, scope: !323)
!327 = !DILocation(line: 395, column: 22, scope: !323)
!328 = !DILocation(line: 395, column: 10, scope: !323)
!329 = !DILocation(line: 396, column: 13, scope: !323)
!330 = !DILocation(line: 396, column: 10, scope: !323)
!331 = !DILocation(line: 397, column: 12, scope: !323)
!332 = !DILocation(line: 398, column: 1, scope: !323)
!333 = distinct !DISubprogram(name: "Proc5", scope: !3, file: !3, line: 400, type: !95, scopeLine: 401, spFlags: DISPFlagDefinition, unit: !2)
!334 = !DILocation(line: 402, column: 12, scope: !333)
!335 = !DILocation(line: 403, column: 11, scope: !333)
!336 = !DILocation(line: 404, column: 1, scope: !333)
!337 = distinct !DISubprogram(name: "Proc6", scope: !3, file: !3, line: 408, type: !338, scopeLine: 411, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!338 = !DISubroutineType(types: !339)
!339 = !{!34, !22, !340}
!340 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!341 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !337, file: !3, line: 409, type: !22)
!342 = !DILocation(line: 409, column: 17, scope: !337)
!343 = !DILocalVariable(name: "EnumParOut", arg: 2, scope: !337, file: !3, line: 410, type: !340)
!344 = !DILocation(line: 410, column: 18, scope: !337)
!345 = !DILocation(line: 412, column: 16, scope: !337)
!346 = !DILocation(line: 412, column: 3, scope: !337)
!347 = !DILocation(line: 412, column: 14, scope: !337)
!348 = !DILocation(line: 413, column: 14, scope: !349)
!349 = distinct !DILexicalBlock(scope: !337, file: !3, line: 413, column: 6)
!350 = !DILocation(line: 413, column: 8, scope: !349)
!351 = !DILocation(line: 413, column: 6, scope: !349)
!352 = !DILocation(line: 414, column: 4, scope: !349)
!353 = !DILocation(line: 414, column: 15, scope: !349)
!354 = !DILocation(line: 414, column: 3, scope: !349)
!355 = !DILocation(line: 415, column: 10, scope: !337)
!356 = !DILocation(line: 415, column: 2, scope: !337)
!357 = !DILocation(line: 417, column: 16, scope: !358)
!358 = distinct !DILexicalBlock(scope: !337, file: !3, line: 416, column: 2)
!359 = !DILocation(line: 417, column: 27, scope: !358)
!360 = !DILocation(line: 417, column: 37, scope: !358)
!361 = !DILocation(line: 418, column: 19, scope: !362)
!362 = distinct !DILexicalBlock(scope: !358, file: !3, line: 418, column: 19)
!363 = !DILocation(line: 418, column: 27, scope: !362)
!364 = !DILocation(line: 418, column: 35, scope: !362)
!365 = !DILocation(line: 418, column: 46, scope: !362)
!366 = !DILocation(line: 418, column: 34, scope: !362)
!367 = !DILocation(line: 419, column: 10, scope: !362)
!368 = !DILocation(line: 419, column: 21, scope: !362)
!369 = !DILocation(line: 420, column: 4, scope: !358)
!370 = !DILocation(line: 421, column: 16, scope: !358)
!371 = !DILocation(line: 421, column: 27, scope: !358)
!372 = !DILocation(line: 421, column: 37, scope: !358)
!373 = !DILocation(line: 422, column: 15, scope: !358)
!374 = !DILocation(line: 423, column: 16, scope: !358)
!375 = !DILocation(line: 423, column: 27, scope: !358)
!376 = !DILocation(line: 424, column: 2, scope: !358)
!377 = !DILocation(line: 425, column: 1, scope: !337)
!378 = distinct !DISubprogram(name: "Proc7", scope: !3, file: !3, line: 427, type: !379, scopeLine: 431, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!379 = !DISubroutineType(types: !380)
!380 = !{!34, !25, !25, !267}
!381 = !DILocalVariable(name: "IntParI1", arg: 1, scope: !378, file: !3, line: 428, type: !25)
!382 = !DILocation(line: 428, column: 12, scope: !378)
!383 = !DILocalVariable(name: "IntParI2", arg: 2, scope: !378, file: !3, line: 429, type: !25)
!384 = !DILocation(line: 429, column: 12, scope: !378)
!385 = !DILocalVariable(name: "IntParOut", arg: 3, scope: !378, file: !3, line: 430, type: !267)
!386 = !DILocation(line: 430, column: 13, scope: !378)
!387 = !DILocalVariable(name: "IntLoc", scope: !378, file: !3, line: 432, type: !25)
!388 = !DILocation(line: 432, column: 17, scope: !378)
!389 = !DILocation(line: 434, column: 11, scope: !378)
!390 = !DILocation(line: 434, column: 20, scope: !378)
!391 = !DILocation(line: 434, column: 9, scope: !378)
!392 = !DILocation(line: 435, column: 15, scope: !378)
!393 = !DILocation(line: 435, column: 26, scope: !378)
!394 = !DILocation(line: 435, column: 24, scope: !378)
!395 = !DILocation(line: 435, column: 3, scope: !378)
!396 = !DILocation(line: 435, column: 13, scope: !378)
!397 = !DILocation(line: 436, column: 1, scope: !378)
!398 = distinct !DISubprogram(name: "Proc8", scope: !3, file: !3, line: 438, type: !399, scopeLine: 443, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!399 = !DISubroutineType(types: !400)
!400 = !{!34, !401, !402, !25, !25}
!401 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!402 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !59, size: 64)
!403 = !DILocalVariable(name: "Array1Par", arg: 1, scope: !398, file: !3, line: 439, type: !401)
!404 = !DILocation(line: 439, column: 11, scope: !398)
!405 = !DILocalVariable(name: "Array2Par", arg: 2, scope: !398, file: !3, line: 440, type: !402)
!406 = !DILocation(line: 440, column: 11, scope: !398)
!407 = !DILocalVariable(name: "IntParI1", arg: 3, scope: !398, file: !3, line: 441, type: !25)
!408 = !DILocation(line: 441, column: 12, scope: !398)
!409 = !DILocalVariable(name: "IntParI2", arg: 4, scope: !398, file: !3, line: 442, type: !25)
!410 = !DILocation(line: 442, column: 12, scope: !398)
!411 = !DILocalVariable(name: "IntLoc", scope: !398, file: !3, line: 444, type: !25)
!412 = !DILocation(line: 444, column: 17, scope: !398)
!413 = !DILocalVariable(name: "IntIndex", scope: !398, file: !3, line: 445, type: !25)
!414 = !DILocation(line: 445, column: 17, scope: !398)
!415 = !DILocation(line: 447, column: 11, scope: !398)
!416 = !DILocation(line: 447, column: 20, scope: !398)
!417 = !DILocation(line: 447, column: 9, scope: !398)
!418 = !DILocation(line: 448, column: 27, scope: !398)
!419 = !DILocation(line: 448, column: 2, scope: !398)
!420 = !DILocation(line: 448, column: 17, scope: !398)
!421 = !DILocation(line: 448, column: 12, scope: !398)
!422 = !DILocation(line: 448, column: 25, scope: !398)
!423 = !DILocation(line: 449, column: 29, scope: !398)
!424 = !DILocation(line: 449, column: 44, scope: !398)
!425 = !DILocation(line: 449, column: 39, scope: !398)
!426 = !DILocation(line: 449, column: 2, scope: !398)
!427 = !DILocation(line: 449, column: 17, scope: !398)
!428 = !DILocation(line: 449, column: 12, scope: !398)
!429 = !DILocation(line: 449, column: 23, scope: !398)
!430 = !DILocation(line: 449, column: 27, scope: !398)
!431 = !DILocation(line: 450, column: 30, scope: !398)
!432 = !DILocation(line: 450, column: 2, scope: !398)
!433 = !DILocation(line: 450, column: 17, scope: !398)
!434 = !DILocation(line: 450, column: 12, scope: !398)
!435 = !DILocation(line: 450, column: 23, scope: !398)
!436 = !DILocation(line: 450, column: 28, scope: !398)
!437 = !DILocation(line: 451, column: 18, scope: !438)
!438 = distinct !DILexicalBlock(scope: !398, file: !3, line: 451, column: 2)
!439 = !DILocation(line: 451, column: 16, scope: !438)
!440 = !DILocation(line: 451, column: 7, scope: !438)
!441 = !DILocation(line: 451, column: 26, scope: !442)
!442 = distinct !DILexicalBlock(scope: !438, file: !3, line: 451, column: 2)
!443 = !DILocation(line: 451, column: 39, scope: !442)
!444 = !DILocation(line: 451, column: 45, scope: !442)
!445 = !DILocation(line: 451, column: 35, scope: !442)
!446 = !DILocation(line: 451, column: 2, scope: !438)
!447 = !DILocation(line: 452, column: 43, scope: !442)
!448 = !DILocation(line: 452, column: 3, scope: !442)
!449 = !DILocation(line: 452, column: 18, scope: !442)
!450 = !DILocation(line: 452, column: 13, scope: !442)
!451 = !DILocation(line: 452, column: 31, scope: !442)
!452 = !DILocation(line: 452, column: 26, scope: !442)
!453 = !DILocation(line: 452, column: 41, scope: !442)
!454 = !DILocation(line: 451, column: 50, scope: !442)
!455 = !DILocation(line: 451, column: 2, scope: !442)
!456 = distinct !{!456, !446, !457, !135}
!457 = !DILocation(line: 452, column: 43, scope: !438)
!458 = !DILocation(line: 453, column: 4, scope: !398)
!459 = !DILocation(line: 453, column: 19, scope: !398)
!460 = !DILocation(line: 453, column: 14, scope: !398)
!461 = !DILocation(line: 453, column: 32, scope: !398)
!462 = !DILocation(line: 453, column: 27, scope: !398)
!463 = !DILocation(line: 453, column: 38, scope: !398)
!464 = !DILocation(line: 453, column: 2, scope: !398)
!465 = !DILocation(line: 454, column: 43, scope: !398)
!466 = !DILocation(line: 454, column: 58, scope: !398)
!467 = !DILocation(line: 454, column: 53, scope: !398)
!468 = !DILocation(line: 454, column: 2, scope: !398)
!469 = !DILocation(line: 454, column: 17, scope: !398)
!470 = !DILocation(line: 454, column: 12, scope: !398)
!471 = !DILocation(line: 454, column: 23, scope: !398)
!472 = !DILocation(line: 454, column: 33, scope: !398)
!473 = !DILocation(line: 454, column: 28, scope: !398)
!474 = !DILocation(line: 454, column: 41, scope: !398)
!475 = !DILocation(line: 455, column: 10, scope: !398)
!476 = !DILocation(line: 456, column: 1, scope: !398)
!477 = distinct !DISubprogram(name: "Func1", scope: !3, file: !3, line: 458, type: !478, scopeLine: 461, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!478 = !DISubroutineType(types: !479)
!479 = !{!22, !480, !480}
!480 = !DIDerivedType(tag: DW_TAG_typedef, name: "CapitalLetter", file: !3, line: 139, baseType: !30)
!481 = !DILocalVariable(name: "CharPar1", arg: 1, scope: !477, file: !3, line: 459, type: !480)
!482 = !DILocation(line: 459, column: 15, scope: !477)
!483 = !DILocalVariable(name: "CharPar2", arg: 2, scope: !477, file: !3, line: 460, type: !480)
!484 = !DILocation(line: 460, column: 15, scope: !477)
!485 = !DILocalVariable(name: "CharLoc1", scope: !477, file: !3, line: 462, type: !480)
!486 = !DILocation(line: 462, column: 20, scope: !477)
!487 = !DILocalVariable(name: "CharLoc2", scope: !477, file: !3, line: 463, type: !480)
!488 = !DILocation(line: 463, column: 20, scope: !477)
!489 = !DILocation(line: 465, column: 13, scope: !477)
!490 = !DILocation(line: 465, column: 11, scope: !477)
!491 = !DILocation(line: 466, column: 13, scope: !477)
!492 = !DILocation(line: 466, column: 11, scope: !477)
!493 = !DILocation(line: 467, column: 6, scope: !494)
!494 = distinct !DILexicalBlock(scope: !477, file: !3, line: 467, column: 6)
!495 = !DILocation(line: 467, column: 18, scope: !494)
!496 = !DILocation(line: 467, column: 15, scope: !494)
!497 = !DILocation(line: 468, column: 3, scope: !494)
!498 = !DILocation(line: 470, column: 3, scope: !494)
!499 = !DILocation(line: 471, column: 1, scope: !477)
!500 = distinct !DISubprogram(name: "Func2", scope: !3, file: !3, line: 473, type: !501, scopeLine: 476, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!501 = !DISubroutineType(types: !502)
!502 = !{!51, !85, !85}
!503 = !DILocalVariable(name: "StrParI1", arg: 1, scope: !500, file: !3, line: 474, type: !85)
!504 = !DILocation(line: 474, column: 10, scope: !500)
!505 = !DILocalVariable(name: "StrParI2", arg: 2, scope: !500, file: !3, line: 475, type: !85)
!506 = !DILocation(line: 475, column: 10, scope: !500)
!507 = !DILocalVariable(name: "IntLoc", scope: !500, file: !3, line: 477, type: !508)
!508 = !DIDerivedType(tag: DW_TAG_typedef, name: "OneToThirty", file: !3, line: 137, baseType: !26)
!509 = !DILocation(line: 477, column: 19, scope: !500)
!510 = !DILocalVariable(name: "CharLoc", scope: !500, file: !3, line: 478, type: !480)
!511 = !DILocation(line: 478, column: 20, scope: !500)
!512 = !DILocation(line: 480, column: 9, scope: !500)
!513 = !DILocation(line: 481, column: 2, scope: !500)
!514 = !DILocation(line: 481, column: 9, scope: !500)
!515 = !DILocation(line: 481, column: 16, scope: !500)
!516 = !DILocation(line: 482, column: 13, scope: !517)
!517 = distinct !DILexicalBlock(scope: !500, file: !3, line: 482, column: 7)
!518 = !DILocation(line: 482, column: 27, scope: !517)
!519 = !DILocation(line: 482, column: 22, scope: !517)
!520 = !DILocation(line: 482, column: 36, scope: !517)
!521 = !DILocation(line: 482, column: 50, scope: !517)
!522 = !DILocation(line: 482, column: 45, scope: !517)
!523 = !DILocation(line: 482, column: 56, scope: !517)
!524 = !DILocation(line: 482, column: 7, scope: !517)
!525 = !DILocation(line: 482, column: 61, scope: !517)
!526 = !DILocation(line: 484, column: 12, scope: !527)
!527 = distinct !DILexicalBlock(scope: !517, file: !3, line: 483, column: 3)
!528 = !DILocation(line: 485, column: 4, scope: !527)
!529 = !DILocation(line: 486, column: 3, scope: !527)
!530 = distinct !{!530, !513, !531, !135}
!531 = !DILocation(line: 486, column: 3, scope: !500)
!532 = !DILocation(line: 487, column: 6, scope: !533)
!533 = distinct !DILexicalBlock(scope: !500, file: !3, line: 487, column: 6)
!534 = !DILocation(line: 487, column: 14, scope: !533)
!535 = !DILocation(line: 487, column: 21, scope: !533)
!536 = !DILocation(line: 487, column: 24, scope: !533)
!537 = !DILocation(line: 487, column: 32, scope: !533)
!538 = !DILocation(line: 488, column: 10, scope: !533)
!539 = !DILocation(line: 488, column: 3, scope: !533)
!540 = !DILocation(line: 489, column: 6, scope: !541)
!541 = distinct !DILexicalBlock(scope: !500, file: !3, line: 489, column: 6)
!542 = !DILocation(line: 489, column: 14, scope: !541)
!543 = !DILocation(line: 490, column: 3, scope: !541)
!544 = !DILocation(line: 493, column: 14, scope: !545)
!545 = distinct !DILexicalBlock(scope: !546, file: !3, line: 493, column: 7)
!546 = distinct !DILexicalBlock(scope: !541, file: !3, line: 492, column: 2)
!547 = !DILocation(line: 493, column: 24, scope: !545)
!548 = !DILocation(line: 493, column: 7, scope: !545)
!549 = !DILocation(line: 493, column: 34, scope: !545)
!550 = !DILocation(line: 495, column: 11, scope: !551)
!551 = distinct !DILexicalBlock(scope: !545, file: !3, line: 494, column: 3)
!552 = !DILocation(line: 496, column: 4, scope: !551)
!553 = !DILocation(line: 499, column: 4, scope: !545)
!554 = !DILocation(line: 501, column: 1, scope: !500)
!555 = distinct !DISubprogram(name: "Func3", scope: !3, file: !3, line: 503, type: !556, scopeLine: 505, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !86)
!556 = !DISubroutineType(types: !557)
!557 = !{!51, !22}
!558 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !555, file: !3, line: 504, type: !22)
!559 = !DILocation(line: 504, column: 17, scope: !555)
!560 = !DILocalVariable(name: "EnumLoc", scope: !555, file: !3, line: 506, type: !22)
!561 = !DILocation(line: 506, column: 18, scope: !555)
!562 = !DILocation(line: 508, column: 12, scope: !555)
!563 = !DILocation(line: 508, column: 10, scope: !555)
!564 = !DILocation(line: 509, column: 6, scope: !565)
!565 = distinct !DILexicalBlock(scope: !555, file: !3, line: 509, column: 6)
!566 = !DILocation(line: 509, column: 14, scope: !565)
!567 = !DILocation(line: 509, column: 25, scope: !565)
!568 = !DILocation(line: 510, column: 2, scope: !555)
!569 = !DILocation(line: 511, column: 1, scope: !555)
