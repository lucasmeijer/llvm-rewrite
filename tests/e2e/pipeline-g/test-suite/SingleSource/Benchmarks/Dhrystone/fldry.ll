; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/fldry.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !85 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !93
    #dbg_declare(ptr %4, !91, !DIExpression(), !94)
  store ptr %1, ptr %5, align 8, !tbaa !95
    #dbg_declare(ptr %5, !92, !DIExpression(), !99)
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef 8), !dbg !100
  %7 = call i32 @Proc0(), !dbg !101
  ret i32 0, !dbg !102
}

declare !dbg !103 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc0() #0 !dbg !110 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #7, !dbg !127
    #dbg_declare(ptr %2, !114, !DIExpression(), !128)
  call void @llvm.lifetime.start.p0(ptr %3) #7, !dbg !129
    #dbg_declare(ptr %3, !115, !DIExpression(), !130)
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !131
    #dbg_declare(ptr %4, !116, !DIExpression(), !132)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !133
    #dbg_declare(ptr %5, !117, !DIExpression(), !134)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !135
    #dbg_declare(ptr %6, !118, !DIExpression(), !136)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !137
    #dbg_declare(ptr %7, !119, !DIExpression(), !138)
  call void @llvm.lifetime.start.p0(ptr %8) #7, !dbg !139
    #dbg_declare(ptr %8, !120, !DIExpression(), !140)
  call void @llvm.lifetime.start.p0(ptr %9) #7, !dbg !141
    #dbg_declare(ptr %9, !121, !DIExpression(), !142)
  call void @llvm.lifetime.start.p0(ptr %10) #7, !dbg !143
    #dbg_declare(ptr %10, !122, !DIExpression(), !144)
  call void @llvm.lifetime.start.p0(ptr %11) #7, !dbg !145
    #dbg_declare(ptr %11, !123, !DIExpression(), !146)
  call void @llvm.lifetime.start.p0(ptr %12) #7, !dbg !147
    #dbg_declare(ptr %12, !125, !DIExpression(), !148)
  call void @llvm.lifetime.start.p0(ptr %13) #7, !dbg !149
    #dbg_declare(ptr %13, !126, !DIExpression(), !150)
  %14 = call i64 @clock() #7, !dbg !151
  store i64 %14, ptr %11, align 8, !dbg !152, !tbaa !153
  store i32 0, ptr %10, align 4, !dbg !155, !tbaa !93
  br label %15, !dbg !157

15:                                               ; preds = %19, %0
  %16 = load i32, ptr %10, align 4, !dbg !158, !tbaa !93
  %17 = icmp ult i32 %16, 100000000, !dbg !160
  br i1 %17, label %18, label %22, !dbg !161

18:                                               ; preds = %15
  br label %19, !dbg !162

19:                                               ; preds = %18
  %20 = load i32, ptr %10, align 4, !dbg !163, !tbaa !93
  %21 = add i32 %20, 1, !dbg !164
  store i32 %21, ptr %10, align 4, !dbg !165, !tbaa !93
  br label %15, !dbg !166, !llvm.loop !167

22:                                               ; preds = %15
  %23 = call i64 @clock() #7, !dbg !171
  %24 = load i64, ptr %11, align 8, !dbg !172, !tbaa !153
  %25 = sub nsw i64 %23, %24, !dbg !173
  store i64 %25, ptr %13, align 8, !dbg !174, !tbaa !153
  %26 = call noalias ptr @malloc(i64 noundef 56) #8, !dbg !175
  store ptr %26, ptr @PtrGlbNext, align 8, !dbg !176, !tbaa !177
  %27 = call noalias ptr @malloc(i64 noundef 56) #8, !dbg !179
  store ptr %27, ptr @PtrGlb, align 8, !dbg !180, !tbaa !177
  %28 = load ptr, ptr @PtrGlbNext, align 8, !dbg !181, !tbaa !177
  %29 = load ptr, ptr @PtrGlb, align 8, !dbg !182, !tbaa !177
  %30 = getelementptr inbounds nuw %struct.Record, ptr %29, i32 0, i32 0, !dbg !183
  store ptr %28, ptr %30, align 8, !dbg !184, !tbaa !185
  %31 = load ptr, ptr @PtrGlb, align 8, !dbg !188, !tbaa !177
  %32 = getelementptr inbounds nuw %struct.Record, ptr %31, i32 0, i32 1, !dbg !189
  store i32 0, ptr %32, align 8, !dbg !190, !tbaa !191
  %33 = load ptr, ptr @PtrGlb, align 8, !dbg !192, !tbaa !177
  %34 = getelementptr inbounds nuw %struct.Record, ptr %33, i32 0, i32 2, !dbg !193
  store i32 10001, ptr %34, align 4, !dbg !194, !tbaa !195
  %35 = load ptr, ptr @PtrGlb, align 8, !dbg !196, !tbaa !177
  %36 = getelementptr inbounds nuw %struct.Record, ptr %35, i32 0, i32 3, !dbg !197
  store double 4.000000e+01, ptr %36, align 8, !dbg !198, !tbaa !199
  %37 = load ptr, ptr @PtrGlb, align 8, !dbg !200, !tbaa !177
  %38 = getelementptr inbounds nuw %struct.Record, ptr %37, i32 0, i32 4, !dbg !201
  %39 = getelementptr inbounds [31 x i8], ptr %38, i64 0, i64 0, !dbg !200
  %40 = call ptr @strcpy(ptr noundef %39, ptr noundef @.str.1) #7, !dbg !202
  %41 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !203
  %42 = call ptr @strcpy(ptr noundef %41, ptr noundef @.str.2) #7, !dbg !204
  store double 1.000000e+01, ptr getelementptr inbounds nuw (i8, ptr @Array2Glob, i64 3320), align 8, !dbg !205, !tbaa !206
  %43 = call i64 @clock() #7, !dbg !207
  store i64 %43, ptr %11, align 8, !dbg !208, !tbaa !153
  store i32 0, ptr %10, align 4, !dbg !209, !tbaa !93
  br label %44, !dbg !211

44:                                               ; preds = %110, %22
  %45 = load i32, ptr %10, align 4, !dbg !212, !tbaa !93
  %46 = icmp ult i32 %45, 100000000, !dbg !214
  br i1 %46, label %47, label %113, !dbg !215

47:                                               ; preds = %44
  %48 = call i32 @Proc5(), !dbg !216
  %49 = call i32 @Proc4(), !dbg !218
  store double 2.000000e+00, ptr %2, align 8, !dbg !219, !tbaa !206
  store double 3.000000e+00, ptr %3, align 8, !dbg !220, !tbaa !206
  %50 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !221
  %51 = call ptr @strcpy(ptr noundef %50, ptr noundef @.str.3) #7, !dbg !222
  store i32 10000, ptr %7, align 4, !dbg !223, !tbaa !93
  %52 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !224
  %53 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !225
  %54 = call i32 @Func2(ptr noundef %52, ptr noundef %53), !dbg !226
  %55 = icmp ne i32 %54, 0, !dbg !227
  %56 = xor i1 %55, true, !dbg !228
  %57 = zext i1 %56 to i32, !dbg !229
  store i32 %57, ptr @BoolGlob, align 4, !dbg !230, !tbaa !93
  br label %58, !dbg !231

58:                                               ; preds = %62, %47
  %59 = load double, ptr %2, align 8, !dbg !232, !tbaa !206
  %60 = load double, ptr %3, align 8, !dbg !233, !tbaa !206
  %61 = fcmp olt double %59, %60, !dbg !234
  br i1 %61, label %62, label %72, !dbg !235

62:                                               ; preds = %58
  %63 = load double, ptr %2, align 8, !dbg !236, !tbaa !206
  %64 = load double, ptr %3, align 8, !dbg !238, !tbaa !206
  %65 = fneg double %64, !dbg !239
  %66 = call double @llvm.fmuladd.f64(double 5.000000e+00, double %63, double %65), !dbg !240
  store double %66, ptr %4, align 8, !dbg !241, !tbaa !206
  %67 = load double, ptr %2, align 8, !dbg !242, !tbaa !206
  %68 = load double, ptr %3, align 8, !dbg !243, !tbaa !206
  %69 = call i32 @Proc7(double noundef %67, double noundef %68, ptr noundef %4), !dbg !244
  %70 = load double, ptr %2, align 8, !dbg !245, !tbaa !206
  %71 = fadd double %70, 1.000000e+00, !dbg !246
  store double %71, ptr %2, align 8, !dbg !247, !tbaa !206
  br label %58, !dbg !231, !llvm.loop !248

72:                                               ; preds = %58
  %73 = load double, ptr %2, align 8, !dbg !250, !tbaa !206
  %74 = load double, ptr %4, align 8, !dbg !251, !tbaa !206
  %75 = call i32 @Proc8(ptr noundef @Array1Glob, ptr noundef @Array2Glob, double noundef %73, double noundef %74), !dbg !252
  %76 = load ptr, ptr @PtrGlb, align 8, !dbg !253, !tbaa !177
  %77 = call i32 @Proc1(ptr noundef %76), !dbg !254
  store i8 65, ptr %6, align 1, !dbg !255, !tbaa !257
  br label %78, !dbg !258

78:                                               ; preds = %93, %72
  %79 = load i8, ptr %6, align 1, !dbg !259, !tbaa !257
  %80 = sext i8 %79 to i32, !dbg !259
  %81 = load i8, ptr @Char2Glob, align 1, !dbg !261, !tbaa !257
  %82 = sext i8 %81 to i32, !dbg !261
  %83 = icmp sle i32 %80, %82, !dbg !262
  br i1 %83, label %84, label %96, !dbg !263

84:                                               ; preds = %78
  %85 = load i32, ptr %7, align 4, !dbg !264, !tbaa !93
  %86 = load i8, ptr %6, align 1, !dbg !266, !tbaa !257
  %87 = sext i8 %86 to i32, !dbg !266
  %88 = call i32 @Func1(i32 noundef %87, i32 noundef 67), !dbg !267
  %89 = icmp eq i32 %85, %88, !dbg !268
  br i1 %89, label %90, label %92, !dbg !269

90:                                               ; preds = %84
  %91 = call i32 @Proc6(i32 noundef 0, ptr noundef %7), !dbg !270
  br label %92, !dbg !270

92:                                               ; preds = %90, %84
  br label %93, !dbg !271

93:                                               ; preds = %92
  %94 = load i8, ptr %6, align 1, !dbg !272, !tbaa !257
  %95 = add i8 %94, 1, !dbg !273
  store i8 %95, ptr %6, align 1, !dbg !274, !tbaa !257
  br label %78, !dbg !275, !llvm.loop !276

96:                                               ; preds = %78
  %97 = load double, ptr %3, align 8, !dbg !279, !tbaa !206
  %98 = load double, ptr %2, align 8, !dbg !280, !tbaa !206
  %99 = fmul double %97, %98, !dbg !281
  store double %99, ptr %4, align 8, !dbg !282, !tbaa !206
  %100 = load double, ptr %4, align 8, !dbg !283, !tbaa !206
  %101 = load double, ptr %2, align 8, !dbg !284, !tbaa !206
  %102 = fdiv double %100, %101, !dbg !285
  store double %102, ptr %3, align 8, !dbg !286, !tbaa !206
  %103 = load double, ptr %4, align 8, !dbg !287, !tbaa !206
  %104 = load double, ptr %3, align 8, !dbg !288, !tbaa !206
  %105 = fsub double %103, %104, !dbg !289
  %106 = load double, ptr %2, align 8, !dbg !290, !tbaa !206
  %107 = fneg double %106, !dbg !291
  %108 = call double @llvm.fmuladd.f64(double 7.000000e+00, double %105, double %107), !dbg !292
  store double %108, ptr %3, align 8, !dbg !293, !tbaa !206
  %109 = call i32 @Proc2(ptr noundef %2), !dbg !294
  br label %110, !dbg !295

110:                                              ; preds = %96
  %111 = load i32, ptr %10, align 4, !dbg !296, !tbaa !93
  %112 = add i32 %111, 1, !dbg !297
  store i32 %112, ptr %10, align 4, !dbg !298, !tbaa !93
  br label %44, !dbg !299, !llvm.loop !300

113:                                              ; preds = %44
  call void @llvm.lifetime.end.p0(ptr %13) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %12) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %11) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %10) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %9) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %8) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %3) #7, !dbg !303
  call void @llvm.lifetime.end.p0(ptr %2) #7, !dbg !303
  %114 = load i32, ptr %1, align 4, !dbg !304
  ret i32 %114, !dbg !305
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nounwind
declare !dbg !306 i64 @clock() #3

; Function Attrs: nounwind allocsize(0)
declare !dbg !314 noalias ptr @malloc(i64 noundef) #4

; Function Attrs: nounwind
declare !dbg !321 ptr @strcpy(ptr noundef, ptr noundef) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc1(ptr noundef %0) #0 !dbg !326 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !177
    #dbg_declare(ptr %3, !330, !DIExpression(), !331)
  %4 = load ptr, ptr %3, align 8, !dbg !332, !tbaa !177
  %5 = getelementptr inbounds nuw %struct.Record, ptr %4, i32 0, i32 3, !dbg !333
  store double 5.000000e+00, ptr %5, align 8, !dbg !334, !tbaa !199
  %6 = load ptr, ptr %3, align 8, !dbg !335, !tbaa !177
  %7 = getelementptr inbounds nuw %struct.Record, ptr %6, i32 0, i32 3, !dbg !336
  %8 = load double, ptr %7, align 8, !dbg !337, !tbaa !199
  %9 = load ptr, ptr %3, align 8, !dbg !338, !tbaa !177
  %10 = getelementptr inbounds nuw %struct.Record, ptr %9, i32 0, i32 0, !dbg !338
  %11 = load ptr, ptr %10, align 8, !dbg !338, !tbaa !185
  %12 = getelementptr inbounds nuw %struct.Record, ptr %11, i32 0, i32 3, !dbg !339
  store double %8, ptr %12, align 8, !dbg !340, !tbaa !199
  %13 = load ptr, ptr %3, align 8, !dbg !341, !tbaa !177
  %14 = getelementptr inbounds nuw %struct.Record, ptr %13, i32 0, i32 0, !dbg !342
  %15 = load ptr, ptr %14, align 8, !dbg !343, !tbaa !185
  %16 = load ptr, ptr %3, align 8, !dbg !344, !tbaa !177
  %17 = getelementptr inbounds nuw %struct.Record, ptr %16, i32 0, i32 0, !dbg !344
  %18 = load ptr, ptr %17, align 8, !dbg !344, !tbaa !185
  %19 = getelementptr inbounds nuw %struct.Record, ptr %18, i32 0, i32 0, !dbg !345
  store ptr %15, ptr %19, align 8, !dbg !346, !tbaa !185
  %20 = load i32, ptr %2, align 4, !dbg !347
  ret i32 %20, !dbg !348
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc2(ptr noundef %0) #0 !dbg !349 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca double, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !357
    #dbg_declare(ptr %3, !354, !DIExpression(), !359)
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !360
    #dbg_declare(ptr %4, !355, !DIExpression(), !361)
  call void @llvm.lifetime.start.p0(ptr %5) #7, !dbg !362
    #dbg_declare(ptr %5, !356, !DIExpression(), !363)
  %6 = load ptr, ptr %3, align 8, !dbg !364, !tbaa !357
  %7 = load double, ptr %6, align 8, !dbg !365, !tbaa !206
  %8 = fadd double %7, 1.000000e+01, !dbg !366
  store double %8, ptr %4, align 8, !dbg !367, !tbaa !206
  br label %9, !dbg !368

9:                                                ; preds = %24, %1
  %10 = load i8, ptr @Char1Glob, align 1, !dbg !369, !tbaa !257
  %11 = sext i8 %10 to i32, !dbg !369
  %12 = icmp eq i32 %11, 65, !dbg !374
  br i1 %12, label %13, label %20, !dbg !375

13:                                               ; preds = %9
  %14 = load double, ptr %4, align 8, !dbg !376, !tbaa !206
  %15 = fadd double %14, -1.000000e+00, !dbg !378
  store double %15, ptr %4, align 8, !dbg !379, !tbaa !206
  %16 = load double, ptr %4, align 8, !dbg !380, !tbaa !206
  %17 = load double, ptr @IntGlob, align 8, !dbg !381, !tbaa !206
  %18 = fsub double %16, %17, !dbg !382
  %19 = load ptr, ptr %3, align 8, !dbg !383, !tbaa !357
  store double %18, ptr %19, align 8, !dbg !384, !tbaa !206
  store i32 0, ptr %5, align 4, !dbg !385, !tbaa !93
  br label %20, !dbg !386

20:                                               ; preds = %13, %9
  %21 = load i32, ptr %5, align 4, !dbg !387, !tbaa !93
  %22 = icmp eq i32 %21, 0, !dbg !389
  br i1 %22, label %23, label %24, !dbg !390

23:                                               ; preds = %20
  br label %25, !dbg !391

24:                                               ; preds = %20
  br label %9, !dbg !392, !llvm.loop !393

25:                                               ; preds = %23
  call void @llvm.lifetime.end.p0(ptr %5) #7, !dbg !396
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !396
  %26 = load i32, ptr %2, align 4, !dbg !397
  ret i32 %26, !dbg !398
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc3(ptr noundef %0) #0 !dbg !399 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !405
    #dbg_declare(ptr %3, !404, !DIExpression(), !407)
  %4 = load ptr, ptr @PtrGlb, align 8, !dbg !408, !tbaa !177
  %5 = icmp ne ptr %4, null, !dbg !410
  br i1 %5, label %6, label %11, !dbg !411

6:                                                ; preds = %1
  %7 = load ptr, ptr @PtrGlb, align 8, !dbg !412, !tbaa !177
  %8 = getelementptr inbounds nuw %struct.Record, ptr %7, i32 0, i32 0, !dbg !413
  %9 = load ptr, ptr %8, align 8, !dbg !414, !tbaa !185
  %10 = load ptr, ptr %3, align 8, !dbg !415, !tbaa !405
  store ptr %9, ptr %10, align 8, !dbg !416, !tbaa !177
  br label %12, !dbg !417

11:                                               ; preds = %1
  store double 1.000000e+02, ptr @IntGlob, align 8, !dbg !418, !tbaa !206
  br label %12

12:                                               ; preds = %11, %6
  %13 = load double, ptr @IntGlob, align 8, !dbg !419, !tbaa !206
  %14 = load ptr, ptr @PtrGlb, align 8, !dbg !420, !tbaa !177
  %15 = getelementptr inbounds nuw %struct.Record, ptr %14, i32 0, i32 3, !dbg !421
  %16 = call i32 (i32, double, ptr, ...) @Proc7(i32 noundef 10, double noundef %13, ptr noundef %15), !dbg !422
  %17 = load i32, ptr %2, align 4, !dbg !423
  ret i32 %17, !dbg !424
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc4() #0 !dbg !425 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #7, !dbg !428
    #dbg_declare(ptr %2, !427, !DIExpression(), !429)
  %3 = load i8, ptr @Char1Glob, align 1, !dbg !430, !tbaa !257
  %4 = sext i8 %3 to i32, !dbg !430
  %5 = icmp eq i32 %4, 65, !dbg !431
  %6 = zext i1 %5 to i32, !dbg !432
  store i32 %6, ptr %2, align 4, !dbg !433, !tbaa !93
  %7 = load i32, ptr @BoolGlob, align 4, !dbg !434, !tbaa !93
  %8 = load i32, ptr %2, align 4, !dbg !435, !tbaa !93
  %9 = or i32 %8, %7, !dbg !436
  store i32 %9, ptr %2, align 4, !dbg !437, !tbaa !93
  store i8 66, ptr @Char2Glob, align 1, !dbg !438, !tbaa !257
  call void @llvm.lifetime.end.p0(ptr %2) #7, !dbg !439
  %10 = load i32, ptr %1, align 4, !dbg !440
  ret i32 %10, !dbg !441
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc5() #0 !dbg !442 {
  %1 = alloca i32, align 4
  store i8 65, ptr @Char1Glob, align 1, !dbg !443, !tbaa !257
  store i32 0, ptr @BoolGlob, align 4, !dbg !444, !tbaa !93
  %2 = load i32, ptr %1, align 4, !dbg !445
  ret i32 %2, !dbg !446
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc6(i32 noundef %0, ptr noundef %1) #0 !dbg !447 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4, !tbaa !93
    #dbg_declare(ptr %4, !452, !DIExpression(), !454)
  store ptr %1, ptr %5, align 8, !tbaa !455
    #dbg_declare(ptr %5, !453, !DIExpression(), !456)
  %6 = load i32, ptr %4, align 4, !dbg !457, !tbaa !93
  %7 = load ptr, ptr %5, align 8, !dbg !458, !tbaa !455
  store i32 %6, ptr %7, align 4, !dbg !459, !tbaa !93
  %8 = load i32, ptr %4, align 4, !dbg !460, !tbaa !93
  %9 = call i32 @Func3(i32 noundef %8), !dbg !462
  %10 = icmp ne i32 %9, 0, !dbg !463
  br i1 %10, label %13, label %11, !dbg !464

11:                                               ; preds = %2
  %12 = load ptr, ptr %5, align 8, !dbg !465, !tbaa !455
  store i32 10002, ptr %12, align 4, !dbg !466, !tbaa !93
  br label %13, !dbg !467

13:                                               ; preds = %11, %2
  %14 = load i32, ptr %4, align 4, !dbg !468, !tbaa !93
  switch i32 %14, label %29 [
    i32 0, label %15
    i32 10000, label %17
    i32 10001, label %25
    i32 10002, label %29
    i32 10003, label %27
  ], !dbg !469

15:                                               ; preds = %13
  %16 = load ptr, ptr %5, align 8, !dbg !470, !tbaa !455
  store i32 0, ptr %16, align 4, !dbg !472, !tbaa !93
  br label %29, !dbg !473

17:                                               ; preds = %13
  %18 = load double, ptr @IntGlob, align 8, !dbg !474, !tbaa !206
  %19 = fcmp ogt double %18, 1.000000e+02, !dbg !476
  br i1 %19, label %20, label %22, !dbg !477

20:                                               ; preds = %17
  %21 = load ptr, ptr %5, align 8, !dbg !478, !tbaa !455
  store i32 0, ptr %21, align 4, !dbg !479, !tbaa !93
  br label %24, !dbg !480

22:                                               ; preds = %17
  %23 = load ptr, ptr %5, align 8, !dbg !481, !tbaa !455
  store i32 10002, ptr %23, align 4, !dbg !482, !tbaa !93
  br label %24

24:                                               ; preds = %22, %20
  br label %29, !dbg !483

25:                                               ; preds = %13
  %26 = load ptr, ptr %5, align 8, !dbg !484, !tbaa !455
  store i32 10000, ptr %26, align 4, !dbg !485, !tbaa !93
  br label %29, !dbg !486

27:                                               ; preds = %13
  %28 = load ptr, ptr %5, align 8, !dbg !487, !tbaa !455
  store i32 10001, ptr %28, align 4, !dbg !488, !tbaa !93
  br label %29, !dbg !489

29:                                               ; preds = %27, %13, %13, %25, %24, %15
  %30 = load i32, ptr %3, align 4, !dbg !490
  ret i32 %30, !dbg !491
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc7(double noundef %0, double noundef %1, ptr noundef %2) #0 !dbg !492 {
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca ptr, align 8
  %8 = alloca double, align 8
  store double %0, ptr %5, align 8, !tbaa !206
    #dbg_declare(ptr %5, !496, !DIExpression(), !500)
  store double %1, ptr %6, align 8, !tbaa !206
    #dbg_declare(ptr %6, !497, !DIExpression(), !501)
  store ptr %2, ptr %7, align 8, !tbaa !357
    #dbg_declare(ptr %7, !498, !DIExpression(), !502)
  call void @llvm.lifetime.start.p0(ptr %8) #7, !dbg !503
    #dbg_declare(ptr %8, !499, !DIExpression(), !504)
  %9 = load double, ptr %5, align 8, !dbg !505, !tbaa !206
  %10 = fadd double %9, 2.000000e+00, !dbg !506
  store double %10, ptr %8, align 8, !dbg !507, !tbaa !206
  %11 = load double, ptr %6, align 8, !dbg !508, !tbaa !206
  %12 = load double, ptr %8, align 8, !dbg !509, !tbaa !206
  %13 = fadd double %11, %12, !dbg !510
  %14 = load ptr, ptr %7, align 8, !dbg !511, !tbaa !357
  store double %13, ptr %14, align 8, !dbg !512, !tbaa !206
  call void @llvm.lifetime.end.p0(ptr %8) #7, !dbg !513
  %15 = load i32, ptr %4, align 4, !dbg !514
  ret i32 %15, !dbg !515
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc8(ptr noundef %0, ptr noundef %1, double noundef %2, double noundef %3) #0 !dbg !516 {
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca double, align 8
  %9 = alloca double, align 8
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  store ptr %0, ptr %6, align 8, !tbaa !357
    #dbg_declare(ptr %6, !522, !DIExpression(), !528)
  store ptr %1, ptr %7, align 8, !tbaa !357
    #dbg_declare(ptr %7, !523, !DIExpression(), !529)
  store double %2, ptr %8, align 8, !tbaa !206
    #dbg_declare(ptr %8, !524, !DIExpression(), !530)
  store double %3, ptr %9, align 8, !tbaa !206
    #dbg_declare(ptr %9, !525, !DIExpression(), !531)
  call void @llvm.lifetime.start.p0(ptr %10) #7, !dbg !532
    #dbg_declare(ptr %10, !526, !DIExpression(), !533)
  call void @llvm.lifetime.start.p0(ptr %11) #7, !dbg !534
    #dbg_declare(ptr %11, !527, !DIExpression(), !535)
  %12 = load double, ptr %8, align 8, !dbg !536, !tbaa !206
  %13 = fadd double %12, 5.000000e+00, !dbg !537
  store double %13, ptr %10, align 8, !dbg !538, !tbaa !206
  %14 = load double, ptr %9, align 8, !dbg !539, !tbaa !206
  %15 = load ptr, ptr %6, align 8, !dbg !540, !tbaa !357
  %16 = load double, ptr %10, align 8, !dbg !541, !tbaa !206
  %17 = fptosi double %16 to i32, !dbg !542
  %18 = sext i32 %17 to i64, !dbg !540
  %19 = getelementptr inbounds double, ptr %15, i64 %18, !dbg !540
  store double %14, ptr %19, align 8, !dbg !543, !tbaa !206
  %20 = load ptr, ptr %6, align 8, !dbg !544, !tbaa !357
  %21 = load double, ptr %10, align 8, !dbg !545, !tbaa !206
  %22 = fptosi double %21 to i32, !dbg !546
  %23 = sext i32 %22 to i64, !dbg !544
  %24 = getelementptr inbounds double, ptr %20, i64 %23, !dbg !544
  %25 = load double, ptr %24, align 8, !dbg !547, !tbaa !206
  %26 = load ptr, ptr %6, align 8, !dbg !548, !tbaa !357
  %27 = load double, ptr %10, align 8, !dbg !549, !tbaa !206
  %28 = fptosi double %27 to i32, !dbg !550
  %29 = add nsw i32 %28, 1, !dbg !551
  %30 = sext i32 %29 to i64, !dbg !548
  %31 = getelementptr inbounds double, ptr %26, i64 %30, !dbg !548
  store double %25, ptr %31, align 8, !dbg !552, !tbaa !206
  %32 = load double, ptr %10, align 8, !dbg !553, !tbaa !206
  %33 = load ptr, ptr %6, align 8, !dbg !554, !tbaa !357
  %34 = load double, ptr %10, align 8, !dbg !555, !tbaa !206
  %35 = fptosi double %34 to i32, !dbg !556
  %36 = add nsw i32 %35, 30, !dbg !557
  %37 = sext i32 %36 to i64, !dbg !554
  %38 = getelementptr inbounds double, ptr %33, i64 %37, !dbg !554
  store double %32, ptr %38, align 8, !dbg !558, !tbaa !206
  %39 = load double, ptr %10, align 8, !dbg !559, !tbaa !206
  store double %39, ptr %11, align 8, !dbg !561, !tbaa !206
  br label %40, !dbg !562

40:                                               ; preds = %56, %4
  %41 = load double, ptr %11, align 8, !dbg !563, !tbaa !206
  %42 = load double, ptr %10, align 8, !dbg !565, !tbaa !206
  %43 = fadd double %42, 1.000000e+00, !dbg !566
  %44 = fcmp ole double %41, %43, !dbg !567
  br i1 %44, label %45, label %59, !dbg !568

45:                                               ; preds = %40
  %46 = load double, ptr %10, align 8, !dbg !569, !tbaa !206
  %47 = load ptr, ptr %7, align 8, !dbg !570, !tbaa !357
  %48 = load double, ptr %10, align 8, !dbg !571, !tbaa !206
  %49 = fptosi double %48 to i32, !dbg !572
  %50 = sext i32 %49 to i64, !dbg !570
  %51 = getelementptr inbounds [51 x double], ptr %47, i64 %50, !dbg !570
  %52 = load double, ptr %11, align 8, !dbg !573, !tbaa !206
  %53 = fptosi double %52 to i32, !dbg !574
  %54 = sext i32 %53 to i64, !dbg !570
  %55 = getelementptr inbounds [51 x double], ptr %51, i64 0, i64 %54, !dbg !570
  store double %46, ptr %55, align 8, !dbg !575, !tbaa !206
  br label %56, !dbg !576

56:                                               ; preds = %45
  %57 = load double, ptr %11, align 8, !dbg !577, !tbaa !206
  %58 = fadd double %57, 1.000000e+00, !dbg !578
  store double %58, ptr %11, align 8, !dbg !579, !tbaa !206
  br label %40, !dbg !580, !llvm.loop !581

59:                                               ; preds = %40
  %60 = load ptr, ptr %7, align 8, !dbg !584, !tbaa !357
  %61 = load double, ptr %10, align 8, !dbg !585, !tbaa !206
  %62 = fptosi double %61 to i32, !dbg !586
  %63 = sext i32 %62 to i64, !dbg !584
  %64 = getelementptr inbounds [51 x double], ptr %60, i64 %63, !dbg !584
  %65 = load double, ptr %10, align 8, !dbg !587, !tbaa !206
  %66 = fptosi double %65 to i32, !dbg !588
  %67 = sub nsw i32 %66, 1, !dbg !589
  %68 = sext i32 %67 to i64, !dbg !584
  %69 = getelementptr inbounds [51 x double], ptr %64, i64 0, i64 %68, !dbg !584
  %70 = load double, ptr %69, align 8, !dbg !590, !tbaa !206
  %71 = fadd double %70, 1.000000e+00, !dbg !591
  store double %71, ptr %69, align 8, !dbg !592, !tbaa !206
  %72 = load ptr, ptr %6, align 8, !dbg !593, !tbaa !357
  %73 = load double, ptr %10, align 8, !dbg !594, !tbaa !206
  %74 = fptosi double %73 to i32, !dbg !595
  %75 = sext i32 %74 to i64, !dbg !593
  %76 = getelementptr inbounds double, ptr %72, i64 %75, !dbg !593
  %77 = load double, ptr %76, align 8, !dbg !596, !tbaa !206
  %78 = load ptr, ptr %7, align 8, !dbg !597, !tbaa !357
  %79 = load double, ptr %10, align 8, !dbg !598, !tbaa !206
  %80 = fptosi double %79 to i32, !dbg !599
  %81 = add nsw i32 %80, 20, !dbg !600
  %82 = sext i32 %81 to i64, !dbg !597
  %83 = getelementptr inbounds [51 x double], ptr %78, i64 %82, !dbg !597
  %84 = load double, ptr %10, align 8, !dbg !601, !tbaa !206
  %85 = fptosi double %84 to i32, !dbg !602
  %86 = sext i32 %85 to i64, !dbg !597
  %87 = getelementptr inbounds [51 x double], ptr %83, i64 0, i64 %86, !dbg !597
  store double %77, ptr %87, align 8, !dbg !603, !tbaa !206
  store double 5.000000e+00, ptr @IntGlob, align 8, !dbg !604, !tbaa !206
  call void @llvm.lifetime.end.p0(ptr %11) #7, !dbg !605
  call void @llvm.lifetime.end.p0(ptr %10) #7, !dbg !605
  %88 = load i32, ptr %5, align 4, !dbg !606
  ret i32 %88, !dbg !607
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Func1(i32 noundef %0, i32 noundef %1) #0 !dbg !608 {
  %3 = alloca i32, align 4
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = alloca i32, align 4
  %9 = trunc i32 %0 to i8
  %10 = trunc i32 %1 to i8
  store i8 %9, ptr %4, align 1, !tbaa !257
    #dbg_declare(ptr %4, !613, !DIExpression(), !617)
  store i8 %10, ptr %5, align 1, !tbaa !257
    #dbg_declare(ptr %5, !614, !DIExpression(), !618)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !619
    #dbg_declare(ptr %6, !615, !DIExpression(), !620)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !621
    #dbg_declare(ptr %7, !616, !DIExpression(), !622)
  %11 = load i8, ptr %4, align 1, !dbg !623, !tbaa !257
  store i8 %11, ptr %6, align 1, !dbg !624, !tbaa !257
  %12 = load i8, ptr %6, align 1, !dbg !625, !tbaa !257
  store i8 %12, ptr %7, align 1, !dbg !626, !tbaa !257
  %13 = load i8, ptr %7, align 1, !dbg !627, !tbaa !257
  %14 = sext i8 %13 to i32, !dbg !627
  %15 = load i8, ptr %5, align 1, !dbg !629, !tbaa !257
  %16 = sext i8 %15 to i32, !dbg !629
  %17 = icmp ne i32 %14, %16, !dbg !630
  br i1 %17, label %18, label %19, !dbg !631

18:                                               ; preds = %2
  store i32 0, ptr %3, align 4, !dbg !632
  store i32 1, ptr %8, align 4
  br label %20, !dbg !632

19:                                               ; preds = %2
  store i32 10000, ptr %3, align 4, !dbg !633
  store i32 1, ptr %8, align 4
  br label %20, !dbg !633

20:                                               ; preds = %19, %18
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !634
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !634
  %21 = load i32, ptr %3, align 4, !dbg !635
  ret i32 %21, !dbg !636
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Func2(ptr noundef %0, ptr noundef %1) #0 !dbg !637 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca double, align 8
  %7 = alloca i8, align 1
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !646
    #dbg_declare(ptr %4, !641, !DIExpression(), !648)
  store ptr %1, ptr %5, align 8, !tbaa !646
    #dbg_declare(ptr %5, !642, !DIExpression(), !649)
  call void @llvm.lifetime.start.p0(ptr %6) #7, !dbg !650
    #dbg_declare(ptr %6, !643, !DIExpression(), !651)
  call void @llvm.lifetime.start.p0(ptr %7) #7, !dbg !652
    #dbg_declare(ptr %7, !645, !DIExpression(), !653)
  store double 1.000000e+00, ptr %6, align 8, !dbg !654, !tbaa !206
  br label %9, !dbg !655

9:                                                ; preds = %33, %2
  %10 = load double, ptr %6, align 8, !dbg !656, !tbaa !206
  %11 = fcmp ole double %10, 1.000000e+00, !dbg !657
  br i1 %11, label %12, label %34, !dbg !658

12:                                               ; preds = %9
  %13 = load ptr, ptr %4, align 8, !dbg !659, !tbaa !646
  %14 = load double, ptr %6, align 8, !dbg !661, !tbaa !206
  %15 = fptosi double %14 to i32, !dbg !662
  %16 = sext i32 %15 to i64, !dbg !659
  %17 = getelementptr inbounds i8, ptr %13, i64 %16, !dbg !659
  %18 = load i8, ptr %17, align 1, !dbg !659, !tbaa !257
  %19 = sext i8 %18 to i32, !dbg !659
  %20 = load ptr, ptr %5, align 8, !dbg !663, !tbaa !646
  %21 = load double, ptr %6, align 8, !dbg !664, !tbaa !206
  %22 = fptosi double %21 to i32, !dbg !665
  %23 = add nsw i32 %22, 1, !dbg !666
  %24 = sext i32 %23 to i64, !dbg !663
  %25 = getelementptr inbounds i8, ptr %20, i64 %24, !dbg !663
  %26 = load i8, ptr %25, align 1, !dbg !663, !tbaa !257
  %27 = sext i8 %26 to i32, !dbg !663
  %28 = call i32 @Func1(i32 noundef %19, i32 noundef %27), !dbg !667
  %29 = icmp eq i32 %28, 0, !dbg !668
  br i1 %29, label %30, label %33, !dbg !669

30:                                               ; preds = %12
  store i8 65, ptr %7, align 1, !dbg !670, !tbaa !257
  %31 = load double, ptr %6, align 8, !dbg !672, !tbaa !206
  %32 = fadd double %31, 1.000000e+00, !dbg !673
  store double %32, ptr %6, align 8, !dbg !674, !tbaa !206
  br label %33, !dbg !675

33:                                               ; preds = %30, %12
  br label %9, !dbg !655, !llvm.loop !676

34:                                               ; preds = %9
  %35 = load i8, ptr %7, align 1, !dbg !678, !tbaa !257
  %36 = sext i8 %35 to i32, !dbg !678
  %37 = icmp sge i32 %36, 87, !dbg !680
  br i1 %37, label %38, label %43, !dbg !681

38:                                               ; preds = %34
  %39 = load i8, ptr %7, align 1, !dbg !682, !tbaa !257
  %40 = sext i8 %39 to i32, !dbg !682
  %41 = icmp sle i32 %40, 90, !dbg !683
  br i1 %41, label %42, label %43, !dbg !684

42:                                               ; preds = %38
  store double 7.000000e+00, ptr %6, align 8, !dbg !685, !tbaa !206
  br label %43, !dbg !686

43:                                               ; preds = %42, %38, %34
  %44 = load i8, ptr %7, align 1, !dbg !687, !tbaa !257
  %45 = sext i8 %44 to i32, !dbg !687
  %46 = icmp eq i32 %45, 88, !dbg !689
  br i1 %46, label %47, label %48, !dbg !690

47:                                               ; preds = %43
  store i32 1, ptr %3, align 4, !dbg !691
  store i32 1, ptr %8, align 4
  br label %57, !dbg !691

48:                                               ; preds = %43
  %49 = load ptr, ptr %4, align 8, !dbg !692, !tbaa !646
  %50 = load ptr, ptr %5, align 8, !dbg !695, !tbaa !646
  %51 = call i32 @strcmp(ptr noundef %49, ptr noundef %50) #9, !dbg !696
  %52 = icmp sgt i32 %51, 0, !dbg !697
  br i1 %52, label %53, label %56, !dbg !698

53:                                               ; preds = %48
  %54 = load double, ptr %6, align 8, !dbg !699, !tbaa !206
  %55 = fadd double %54, 7.000000e+00, !dbg !701
  store double %55, ptr %6, align 8, !dbg !702, !tbaa !206
  store i32 1, ptr %3, align 4, !dbg !703
  store i32 1, ptr %8, align 4
  br label %57, !dbg !703

56:                                               ; preds = %48
  store i32 0, ptr %3, align 4, !dbg !704
  store i32 1, ptr %8, align 4
  br label %57, !dbg !704

57:                                               ; preds = %56, %53, %47
  call void @llvm.lifetime.end.p0(ptr %7) #7, !dbg !705
  call void @llvm.lifetime.end.p0(ptr %6) #7, !dbg !705
  %58 = load i32, ptr %3, align 4, !dbg !706
  ret i32 %58, !dbg !707
}

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !708 i32 @strcmp(ptr noundef, ptr noundef) #6

; Function Attrs: nounwind uwtable
define dso_local i32 @Func3(i32 noundef %0) #0 !dbg !711 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !93
    #dbg_declare(ptr %3, !715, !DIExpression(), !717)
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !718
    #dbg_declare(ptr %4, !716, !DIExpression(), !719)
  %6 = load i32, ptr %3, align 4, !dbg !720, !tbaa !93
  store i32 %6, ptr %4, align 4, !dbg !721, !tbaa !93
  %7 = load i32, ptr %4, align 4, !dbg !722, !tbaa !93
  %8 = icmp eq i32 %7, 10001, !dbg !724
  br i1 %8, label %9, label %10, !dbg !725

9:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !726
  store i32 1, ptr %5, align 4
  br label %11, !dbg !726

10:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !727
  store i32 1, ptr %5, align 4
  br label %11, !dbg !727

11:                                               ; preds = %10, %9
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !728
  %12 = load i32, ptr %2, align 4, !dbg !729
  ret i32 %12, !dbg !730
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nounwind }
attributes #8 = { nounwind allocsize(0) }
attributes #9 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!74, !75, !76, !77, !78}
!llvm.ident = !{!79}
!llvm.errno.tbaa = !{!80}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Version", scope: !2, file: !3, line: 117, type: !71, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, enums: !4, retainedTypes: !13, globals: !35, splitDebugInlining: false, nameTableKind: None)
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
!79 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!80 = !{!81, !82, i64 0}
!81 = !{!"__libc_errno", !82, i64 0}
!82 = !{!"int", !83, i64 0}
!83 = !{!"omnipotent char", !84, i64 0}
!84 = !{!"Simple C/C++ TBAA"}
!85 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 187, type: !86, scopeLine: 190, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !90, keyInstructions: true)
!86 = !DISubroutineType(types: !87)
!87 = !{!34, !34, !88}
!88 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !89, size: 64)
!89 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!90 = !{!91, !92}
!91 = !DILocalVariable(name: "argc", arg: 1, scope: !85, file: !3, line: 188, type: !34)
!92 = !DILocalVariable(name: "argv", arg: 2, scope: !85, file: !3, line: 189, type: !88)
!93 = !{!82, !82, i64 0}
!94 = !DILocation(line: 188, column: 5, scope: !85)
!95 = !{!96, !96, i64 0}
!96 = !{!"p2 omnipotent char", !97, i64 0}
!97 = !{!"any p2 pointer", !98, i64 0}
!98 = !{!"any pointer", !83, i64 0}
!99 = !DILocation(line: 189, column: 8, scope: !85)
!100 = !DILocation(line: 191, column: 3, scope: !85)
!101 = !DILocation(line: 194, column: 2, scope: !85)
!102 = !DILocation(line: 195, column: 9, scope: !85, atomGroup: 1, atomRank: 1)
!103 = !DISubprogram(name: "printf", scope: !104, file: !104, line: 370, type: !105, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!104 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!105 = !DISubroutineType(types: !106)
!106 = !{!34, !107, null}
!107 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !108)
!108 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !109, size: 64)
!109 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !30)
!110 = distinct !DISubprogram(name: "Proc0", scope: !3, file: !3, line: 210, type: !111, scopeLine: 211, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !113, keyInstructions: true)
!111 = !DISubroutineType(types: !112)
!112 = !{!34}
!113 = !{!114, !115, !116, !117, !118, !119, !120, !121, !122, !123, !125, !126}
!114 = !DILocalVariable(name: "IntLoc1", scope: !110, file: !3, line: 212, type: !25)
!115 = !DILocalVariable(name: "IntLoc2", scope: !110, file: !3, line: 213, type: !25)
!116 = !DILocalVariable(name: "IntLoc3", scope: !110, file: !3, line: 214, type: !25)
!117 = !DILocalVariable(name: "CharLoc", scope: !110, file: !3, line: 215, type: !30)
!118 = !DILocalVariable(name: "CharIndex", scope: !110, file: !3, line: 216, type: !30)
!119 = !DILocalVariable(name: "EnumLoc", scope: !110, file: !3, line: 217, type: !22)
!120 = !DILocalVariable(name: "String1Loc", scope: !110, file: !3, line: 218, type: !28)
!121 = !DILocalVariable(name: "String2Loc", scope: !110, file: !3, line: 219, type: !28)
!122 = !DILocalVariable(name: "i", scope: !110, file: !3, line: 220, type: !6)
!123 = !DILocalVariable(name: "starttime", scope: !110, file: !3, line: 223, type: !124)
!124 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!125 = !DILocalVariable(name: "benchtime", scope: !110, file: !3, line: 224, type: !124)
!126 = !DILocalVariable(name: "nulltime", scope: !110, file: !3, line: 225, type: !124)
!127 = !DILocation(line: 212, column: 2, scope: !110)
!128 = !DILocation(line: 212, column: 14, scope: !110)
!129 = !DILocation(line: 213, column: 6, scope: !110)
!130 = !DILocation(line: 213, column: 18, scope: !110)
!131 = !DILocation(line: 214, column: 2, scope: !110)
!132 = !DILocation(line: 214, column: 14, scope: !110)
!133 = !DILocation(line: 215, column: 6, scope: !110)
!134 = !DILocation(line: 215, column: 12, scope: !110)
!135 = !DILocation(line: 216, column: 6, scope: !110)
!136 = !DILocation(line: 216, column: 12, scope: !110)
!137 = !DILocation(line: 217, column: 2, scope: !110)
!138 = !DILocation(line: 217, column: 16, scope: !110)
!139 = !DILocation(line: 218, column: 2, scope: !110)
!140 = !DILocation(line: 218, column: 12, scope: !110)
!141 = !DILocation(line: 219, column: 2, scope: !110)
!142 = !DILocation(line: 219, column: 12, scope: !110)
!143 = !DILocation(line: 220, column: 2, scope: !110)
!144 = !DILocation(line: 220, column: 24, scope: !110)
!145 = !DILocation(line: 223, column: 2, scope: !110)
!146 = !DILocation(line: 223, column: 9, scope: !110)
!147 = !DILocation(line: 224, column: 2, scope: !110)
!148 = !DILocation(line: 224, column: 9, scope: !110)
!149 = !DILocation(line: 225, column: 2, scope: !110)
!150 = !DILocation(line: 225, column: 9, scope: !110)
!151 = !DILocation(line: 227, column: 14, scope: !110, atomGroup: 1, atomRank: 2)
!152 = !DILocation(line: 227, column: 12, scope: !110, atomGroup: 1, atomRank: 1)
!153 = !{!154, !154, i64 0}
!154 = !{!"long", !83, i64 0}
!155 = !DILocation(line: 228, column: 9, scope: !156, atomGroup: 2, atomRank: 1)
!156 = distinct !DILexicalBlock(scope: !110, file: !3, line: 228, column: 2)
!157 = !DILocation(line: 228, column: 7, scope: !156)
!158 = !DILocation(line: 228, column: 14, scope: !159)
!159 = distinct !DILexicalBlock(scope: !156, file: !3, line: 228, column: 2)
!160 = !DILocation(line: 228, column: 16, scope: !159, atomGroup: 3, atomRank: 1)
!161 = !DILocation(line: 228, column: 2, scope: !156, atomGroup: 4, atomRank: 1)
!162 = !DILocation(line: 228, column: 2, scope: !156, atomGroup: 6, atomRank: 1)
!163 = !DILocation(line: 228, column: 25, scope: !159)
!164 = !DILocation(line: 228, column: 25, scope: !159, atomGroup: 5, atomRank: 2)
!165 = !DILocation(line: 228, column: 25, scope: !159, atomGroup: 5, atomRank: 1)
!166 = !DILocation(line: 228, column: 2, scope: !159)
!167 = distinct !{!167, !168, !169, !170}
!168 = !DILocation(line: 228, column: 2, scope: !156)
!169 = !DILocation(line: 228, column: 29, scope: !156)
!170 = !{!"llvm.loop.mustprogress"}
!171 = !DILocation(line: 229, column: 13, scope: !110)
!172 = !DILocation(line: 229, column: 23, scope: !110)
!173 = !DILocation(line: 229, column: 21, scope: !110, atomGroup: 7, atomRank: 2)
!174 = !DILocation(line: 229, column: 11, scope: !110, atomGroup: 7, atomRank: 1)
!175 = !DILocation(line: 253, column: 27, scope: !110, atomGroup: 8, atomRank: 2)
!176 = !DILocation(line: 253, column: 13, scope: !110, atomGroup: 8, atomRank: 1)
!177 = !{!178, !178, i64 0}
!178 = !{!"p1 _ZTS6Record", !98, i64 0}
!179 = !DILocation(line: 254, column: 23, scope: !110, atomGroup: 9, atomRank: 2)
!180 = !DILocation(line: 254, column: 9, scope: !110, atomGroup: 9, atomRank: 1)
!181 = !DILocation(line: 255, column: 20, scope: !110, atomGroup: 10, atomRank: 2)
!182 = !DILocation(line: 255, column: 2, scope: !110)
!183 = !DILocation(line: 255, column: 10, scope: !110)
!184 = !DILocation(line: 255, column: 18, scope: !110, atomGroup: 10, atomRank: 1)
!185 = !{!186, !178, i64 0}
!186 = !{!"Record", !178, i64 0, !82, i64 8, !82, i64 12, !187, i64 16, !83, i64 24}
!187 = !{!"double", !83, i64 0}
!188 = !DILocation(line: 256, column: 2, scope: !110)
!189 = !DILocation(line: 256, column: 10, scope: !110)
!190 = !DILocation(line: 256, column: 16, scope: !110, atomGroup: 11, atomRank: 1)
!191 = !{!186, !82, i64 8}
!192 = !DILocation(line: 257, column: 2, scope: !110)
!193 = !DILocation(line: 257, column: 10, scope: !110)
!194 = !DILocation(line: 257, column: 19, scope: !110, atomGroup: 12, atomRank: 1)
!195 = !{!186, !82, i64 12}
!196 = !DILocation(line: 258, column: 2, scope: !110)
!197 = !DILocation(line: 258, column: 10, scope: !110)
!198 = !DILocation(line: 258, column: 18, scope: !110, atomGroup: 13, atomRank: 1)
!199 = !{!186, !187, i64 16}
!200 = !DILocation(line: 259, column: 9, scope: !110)
!201 = !DILocation(line: 259, column: 17, scope: !110)
!202 = !DILocation(line: 259, column: 2, scope: !110)
!203 = !DILocation(line: 261, column: 9, scope: !110)
!204 = !DILocation(line: 261, column: 2, scope: !110)
!205 = !DILocation(line: 263, column: 19, scope: !110, atomGroup: 14, atomRank: 1)
!206 = !{!187, !187, i64 0}
!207 = !DILocation(line: 269, column: 14, scope: !110, atomGroup: 15, atomRank: 2)
!208 = !DILocation(line: 269, column: 12, scope: !110, atomGroup: 15, atomRank: 1)
!209 = !DILocation(line: 277, column: 9, scope: !210, atomGroup: 16, atomRank: 1)
!210 = distinct !DILexicalBlock(scope: !110, file: !3, line: 277, column: 2)
!211 = !DILocation(line: 277, column: 7, scope: !210)
!212 = !DILocation(line: 277, column: 14, scope: !213)
!213 = distinct !DILexicalBlock(scope: !210, file: !3, line: 277, column: 2)
!214 = !DILocation(line: 277, column: 16, scope: !213, atomGroup: 17, atomRank: 1)
!215 = !DILocation(line: 277, column: 2, scope: !210, atomGroup: 18, atomRank: 1)
!216 = !DILocation(line: 279, column: 3, scope: !217)
!217 = distinct !DILexicalBlock(scope: !213, file: !3, line: 278, column: 2)
!218 = !DILocation(line: 280, column: 3, scope: !217)
!219 = !DILocation(line: 281, column: 11, scope: !217, atomGroup: 19, atomRank: 1)
!220 = !DILocation(line: 282, column: 11, scope: !217, atomGroup: 20, atomRank: 1)
!221 = !DILocation(line: 283, column: 10, scope: !217)
!222 = !DILocation(line: 283, column: 3, scope: !217)
!223 = !DILocation(line: 284, column: 11, scope: !217, atomGroup: 21, atomRank: 1)
!224 = !DILocation(line: 285, column: 22, scope: !217)
!225 = !DILocation(line: 285, column: 34, scope: !217)
!226 = !DILocation(line: 285, column: 16, scope: !217)
!227 = !DILocation(line: 285, column: 14, scope: !217)
!228 = !DILocation(line: 285, column: 14, scope: !217, atomGroup: 22, atomRank: 3)
!229 = !DILocation(line: 285, column: 14, scope: !217, atomGroup: 22, atomRank: 2)
!230 = !DILocation(line: 285, column: 12, scope: !217, atomGroup: 22, atomRank: 1)
!231 = !DILocation(line: 286, column: 3, scope: !217)
!232 = !DILocation(line: 286, column: 10, scope: !217)
!233 = !DILocation(line: 286, column: 20, scope: !217)
!234 = !DILocation(line: 286, column: 18, scope: !217, atomGroup: 23, atomRank: 1)
!235 = !DILocation(line: 286, column: 3, scope: !217, atomGroup: 24, atomRank: 1)
!236 = !DILocation(line: 288, column: 20, scope: !237)
!237 = distinct !DILexicalBlock(scope: !217, file: !3, line: 287, column: 3)
!238 = !DILocation(line: 288, column: 30, scope: !237)
!239 = !DILocation(line: 288, column: 28, scope: !237)
!240 = !DILocation(line: 288, column: 28, scope: !237, atomGroup: 25, atomRank: 2)
!241 = !DILocation(line: 288, column: 12, scope: !237, atomGroup: 25, atomRank: 1)
!242 = !DILocation(line: 289, column: 10, scope: !237)
!243 = !DILocation(line: 289, column: 19, scope: !237)
!244 = !DILocation(line: 289, column: 4, scope: !237)
!245 = !DILocation(line: 290, column: 4, scope: !237)
!246 = !DILocation(line: 290, column: 4, scope: !237, atomGroup: 26, atomRank: 2)
!247 = !DILocation(line: 290, column: 4, scope: !237, atomGroup: 26, atomRank: 1)
!248 = distinct !{!248, !231, !249, !170}
!249 = !DILocation(line: 291, column: 3, scope: !217)
!250 = !DILocation(line: 292, column: 33, scope: !217)
!251 = !DILocation(line: 292, column: 42, scope: !217)
!252 = !DILocation(line: 292, column: 3, scope: !217)
!253 = !DILocation(line: 293, column: 9, scope: !217)
!254 = !DILocation(line: 293, column: 3, scope: !217)
!255 = !DILocation(line: 294, column: 18, scope: !256, atomGroup: 27, atomRank: 1)
!256 = distinct !DILexicalBlock(scope: !217, file: !3, line: 294, column: 3)
!257 = !{!83, !83, i64 0}
!258 = !DILocation(line: 294, column: 8, scope: !256)
!259 = !DILocation(line: 294, column: 25, scope: !260)
!260 = distinct !DILexicalBlock(scope: !256, file: !3, line: 294, column: 3)
!261 = !DILocation(line: 294, column: 38, scope: !260)
!262 = !DILocation(line: 294, column: 35, scope: !260, atomGroup: 28, atomRank: 1)
!263 = !DILocation(line: 294, column: 3, scope: !256, atomGroup: 29, atomRank: 1)
!264 = !DILocation(line: 295, column: 8, scope: !265)
!265 = distinct !DILexicalBlock(scope: !260, file: !3, line: 295, column: 8)
!266 = !DILocation(line: 295, column: 25, scope: !265)
!267 = !DILocation(line: 295, column: 19, scope: !265)
!268 = !DILocation(line: 295, column: 16, scope: !265, atomGroup: 30, atomRank: 2)
!269 = !DILocation(line: 295, column: 16, scope: !265, atomGroup: 30, atomRank: 1)
!270 = !DILocation(line: 296, column: 5, scope: !265)
!271 = !DILocation(line: 295, column: 39, scope: !265, atomGroup: 32, atomRank: 1)
!272 = !DILocation(line: 294, column: 49, scope: !260)
!273 = !DILocation(line: 294, column: 49, scope: !260, atomGroup: 31, atomRank: 2)
!274 = !DILocation(line: 294, column: 49, scope: !260, atomGroup: 31, atomRank: 1)
!275 = !DILocation(line: 294, column: 3, scope: !260)
!276 = distinct !{!276, !277, !278, !170}
!277 = !DILocation(line: 294, column: 3, scope: !256)
!278 = !DILocation(line: 296, column: 27, scope: !256)
!279 = !DILocation(line: 297, column: 13, scope: !217)
!280 = !DILocation(line: 297, column: 23, scope: !217)
!281 = !DILocation(line: 297, column: 21, scope: !217, atomGroup: 33, atomRank: 2)
!282 = !DILocation(line: 297, column: 11, scope: !217, atomGroup: 33, atomRank: 1)
!283 = !DILocation(line: 298, column: 13, scope: !217)
!284 = !DILocation(line: 298, column: 23, scope: !217)
!285 = !DILocation(line: 298, column: 21, scope: !217, atomGroup: 34, atomRank: 2)
!286 = !DILocation(line: 298, column: 11, scope: !217, atomGroup: 34, atomRank: 1)
!287 = !DILocation(line: 299, column: 20, scope: !217)
!288 = !DILocation(line: 299, column: 30, scope: !217)
!289 = !DILocation(line: 299, column: 28, scope: !217)
!290 = !DILocation(line: 299, column: 41, scope: !217)
!291 = !DILocation(line: 299, column: 39, scope: !217)
!292 = !DILocation(line: 299, column: 39, scope: !217, atomGroup: 35, atomRank: 2)
!293 = !DILocation(line: 299, column: 11, scope: !217, atomGroup: 35, atomRank: 1)
!294 = !DILocation(line: 300, column: 3, scope: !217)
!295 = !DILocation(line: 301, column: 2, scope: !217, atomGroup: 37, atomRank: 1)
!296 = !DILocation(line: 277, column: 25, scope: !213)
!297 = !DILocation(line: 277, column: 25, scope: !213, atomGroup: 36, atomRank: 2)
!298 = !DILocation(line: 277, column: 25, scope: !213, atomGroup: 36, atomRank: 1)
!299 = !DILocation(line: 277, column: 2, scope: !213)
!300 = distinct !{!300, !301, !302, !170}
!301 = !DILocation(line: 277, column: 2, scope: !210)
!302 = !DILocation(line: 301, column: 2, scope: !210)
!303 = !DILocation(line: 335, column: 1, scope: !110)
!304 = !DILocation(line: 335, column: 1, scope: !110, atomGroup: 38, atomRank: 2)
!305 = !DILocation(line: 335, column: 1, scope: !110, atomGroup: 38, atomRank: 1)
!306 = !DISubprogram(name: "clock", scope: !307, file: !307, line: 81, type: !308, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!307 = !DIFile(filename: "/usr/include/time.h", directory: "", checksumkind: CSK_MD5, checksum: "76901d42113d78fcd31949a25b853122")
!308 = !DISubroutineType(types: !309)
!309 = !{!310}
!310 = !DIDerivedType(tag: DW_TAG_typedef, name: "clock_t", file: !311, line: 7, baseType: !312)
!311 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/clock_t.h", directory: "", checksumkind: CSK_MD5, checksum: "1aade99fd778d1551600c7ca1410b9f1")
!312 = !DIDerivedType(tag: DW_TAG_typedef, name: "__clock_t", file: !313, line: 156, baseType: !124)
!313 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!314 = !DISubprogram(name: "malloc", scope: !315, file: !315, line: 676, type: !316, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!315 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!316 = !DISubroutineType(types: !317)
!317 = !{!33, !318}
!318 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !319, line: 18, baseType: !320)
!319 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!320 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!321 = !DISubprogram(name: "strcpy", scope: !322, file: !322, line: 156, type: !323, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!322 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!323 = !DISubroutineType(types: !324)
!324 = !{!89, !325, !107}
!325 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !89)
!326 = distinct !DISubprogram(name: "Proc1", scope: !3, file: !3, line: 337, type: !327, scopeLine: 339, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !329, keyInstructions: true)
!327 = !DISubroutineType(types: !328)
!328 = !{!34, !14}
!329 = !{!330}
!330 = !DILocalVariable(name: "PtrParIn", arg: 1, scope: !326, file: !3, line: 338, type: !14)
!331 = !DILocation(line: 338, column: 15, scope: !326)
!332 = !DILocation(line: 343, column: 2, scope: !326)
!333 = !DILocation(line: 343, column: 12, scope: !326)
!334 = !DILocation(line: 343, column: 20, scope: !326, atomGroup: 1, atomRank: 1)
!335 = !DILocation(line: 344, column: 23, scope: !326)
!336 = !DILocation(line: 344, column: 33, scope: !326)
!337 = !DILocation(line: 344, column: 33, scope: !326, atomGroup: 2, atomRank: 2)
!338 = !DILocation(line: 344, column: 2, scope: !326)
!339 = !DILocation(line: 344, column: 13, scope: !326)
!340 = !DILocation(line: 344, column: 21, scope: !326, atomGroup: 2, atomRank: 1)
!341 = !DILocation(line: 345, column: 23, scope: !326)
!342 = !DILocation(line: 345, column: 33, scope: !326)
!343 = !DILocation(line: 345, column: 33, scope: !326, atomGroup: 3, atomRank: 2)
!344 = !DILocation(line: 345, column: 2, scope: !326)
!345 = !DILocation(line: 345, column: 13, scope: !326)
!346 = !DILocation(line: 345, column: 21, scope: !326, atomGroup: 3, atomRank: 1)
!347 = !DILocation(line: 359, column: 1, scope: !326, atomGroup: 4, atomRank: 2)
!348 = !DILocation(line: 359, column: 1, scope: !326, atomGroup: 4, atomRank: 1)
!349 = distinct !DISubprogram(name: "Proc2", scope: !3, file: !3, line: 361, type: !350, scopeLine: 363, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !353, keyInstructions: true)
!350 = !DISubroutineType(types: !351)
!351 = !{!34, !352}
!352 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!353 = !{!354, !355, !356}
!354 = !DILocalVariable(name: "IntParIO", arg: 1, scope: !349, file: !3, line: 362, type: !352)
!355 = !DILocalVariable(name: "IntLoc", scope: !349, file: !3, line: 364, type: !25)
!356 = !DILocalVariable(name: "EnumLoc", scope: !349, file: !3, line: 365, type: !22)
!357 = !{!358, !358, i64 0}
!358 = !{!"p1 double", !98, i64 0}
!359 = !DILocation(line: 362, column: 13, scope: !349)
!360 = !DILocation(line: 364, column: 6, scope: !349)
!361 = !DILocation(line: 364, column: 18, scope: !349)
!362 = !DILocation(line: 365, column: 6, scope: !349)
!363 = !DILocation(line: 365, column: 19, scope: !349)
!364 = !DILocation(line: 367, column: 12, scope: !349)
!365 = !DILocation(line: 367, column: 11, scope: !349)
!366 = !DILocation(line: 367, column: 21, scope: !349, atomGroup: 1, atomRank: 2)
!367 = !DILocation(line: 367, column: 9, scope: !349, atomGroup: 1, atomRank: 1)
!368 = !DILocation(line: 368, column: 2, scope: !349)
!369 = !DILocation(line: 370, column: 7, scope: !370)
!370 = distinct !DILexicalBlock(scope: !371, file: !3, line: 370, column: 7)
!371 = distinct !DILexicalBlock(scope: !372, file: !3, line: 369, column: 2)
!372 = distinct !DILexicalBlock(scope: !373, file: !3, line: 368, column: 2)
!373 = distinct !DILexicalBlock(scope: !349, file: !3, line: 368, column: 2)
!374 = !DILocation(line: 370, column: 17, scope: !370, atomGroup: 2, atomRank: 2)
!375 = !DILocation(line: 370, column: 17, scope: !370, atomGroup: 2, atomRank: 1)
!376 = !DILocation(line: 372, column: 4, scope: !377)
!377 = distinct !DILexicalBlock(scope: !370, file: !3, line: 371, column: 3)
!378 = !DILocation(line: 372, column: 4, scope: !377, atomGroup: 3, atomRank: 2)
!379 = !DILocation(line: 372, column: 4, scope: !377, atomGroup: 3, atomRank: 1)
!380 = !DILocation(line: 373, column: 16, scope: !377)
!381 = !DILocation(line: 373, column: 25, scope: !377)
!382 = !DILocation(line: 373, column: 23, scope: !377, atomGroup: 4, atomRank: 2)
!383 = !DILocation(line: 373, column: 5, scope: !377)
!384 = !DILocation(line: 373, column: 14, scope: !377, atomGroup: 4, atomRank: 1)
!385 = !DILocation(line: 374, column: 12, scope: !377, atomGroup: 5, atomRank: 1)
!386 = !DILocation(line: 375, column: 3, scope: !377)
!387 = !DILocation(line: 376, column: 7, scope: !388)
!388 = distinct !DILexicalBlock(scope: !371, file: !3, line: 376, column: 7)
!389 = !DILocation(line: 376, column: 15, scope: !388, atomGroup: 6, atomRank: 2)
!390 = !DILocation(line: 376, column: 15, scope: !388, atomGroup: 6, atomRank: 1)
!391 = !DILocation(line: 377, column: 4, scope: !388, atomGroup: 7, atomRank: 1)
!392 = !DILocation(line: 368, column: 2, scope: !372, atomGroup: 8, atomRank: 1)
!393 = distinct !{!393, !394, !395}
!394 = !DILocation(line: 368, column: 2, scope: !373)
!395 = !DILocation(line: 378, column: 2, scope: !373)
!396 = !DILocation(line: 379, column: 1, scope: !349)
!397 = !DILocation(line: 379, column: 1, scope: !349, atomGroup: 9, atomRank: 2)
!398 = !DILocation(line: 379, column: 1, scope: !349, atomGroup: 9, atomRank: 1)
!399 = distinct !DISubprogram(name: "Proc3", scope: !3, file: !3, line: 381, type: !400, scopeLine: 383, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !403, keyInstructions: true)
!400 = !DISubroutineType(types: !401)
!401 = !{!34, !402}
!402 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!403 = !{!404}
!404 = !DILocalVariable(name: "PtrParOut", arg: 1, scope: !399, file: !3, line: 382, type: !402)
!405 = !{!406, !406, i64 0}
!406 = !{!"p2 _ZTS6Record", !97, i64 0}
!407 = !DILocation(line: 382, column: 12, scope: !399)
!408 = !DILocation(line: 384, column: 6, scope: !409)
!409 = distinct !DILexicalBlock(scope: !399, file: !3, line: 384, column: 6)
!410 = !DILocation(line: 384, column: 13, scope: !409, atomGroup: 1, atomRank: 2)
!411 = !DILocation(line: 384, column: 13, scope: !409, atomGroup: 1, atomRank: 1)
!412 = !DILocation(line: 385, column: 16, scope: !409)
!413 = !DILocation(line: 385, column: 24, scope: !409)
!414 = !DILocation(line: 385, column: 24, scope: !409, atomGroup: 2, atomRank: 2)
!415 = !DILocation(line: 385, column: 4, scope: !409)
!416 = !DILocation(line: 385, column: 14, scope: !409, atomGroup: 2, atomRank: 1)
!417 = !DILocation(line: 385, column: 3, scope: !409)
!418 = !DILocation(line: 387, column: 11, scope: !409, atomGroup: 3, atomRank: 1)
!419 = !DILocation(line: 388, column: 12, scope: !399)
!420 = !DILocation(line: 388, column: 22, scope: !399)
!421 = !DILocation(line: 388, column: 30, scope: !399)
!422 = !DILocation(line: 388, column: 2, scope: !399)
!423 = !DILocation(line: 389, column: 1, scope: !399, atomGroup: 4, atomRank: 2)
!424 = !DILocation(line: 389, column: 1, scope: !399, atomGroup: 4, atomRank: 1)
!425 = distinct !DISubprogram(name: "Proc4", scope: !3, file: !3, line: 391, type: !111, scopeLine: 392, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !426, keyInstructions: true)
!426 = !{!427}
!427 = !DILocalVariable(name: "BoolLoc", scope: !425, file: !3, line: 393, type: !51)
!428 = !DILocation(line: 393, column: 6, scope: !425)
!429 = !DILocation(line: 393, column: 14, scope: !425)
!430 = !DILocation(line: 395, column: 12, scope: !425)
!431 = !DILocation(line: 395, column: 22, scope: !425, atomGroup: 1, atomRank: 3)
!432 = !DILocation(line: 395, column: 22, scope: !425, atomGroup: 1, atomRank: 2)
!433 = !DILocation(line: 395, column: 10, scope: !425, atomGroup: 1, atomRank: 1)
!434 = !DILocation(line: 396, column: 13, scope: !425)
!435 = !DILocation(line: 396, column: 10, scope: !425)
!436 = !DILocation(line: 396, column: 10, scope: !425, atomGroup: 2, atomRank: 2)
!437 = !DILocation(line: 396, column: 10, scope: !425, atomGroup: 2, atomRank: 1)
!438 = !DILocation(line: 397, column: 12, scope: !425, atomGroup: 3, atomRank: 1)
!439 = !DILocation(line: 398, column: 1, scope: !425)
!440 = !DILocation(line: 398, column: 1, scope: !425, atomGroup: 4, atomRank: 2)
!441 = !DILocation(line: 398, column: 1, scope: !425, atomGroup: 4, atomRank: 1)
!442 = distinct !DISubprogram(name: "Proc5", scope: !3, file: !3, line: 400, type: !111, scopeLine: 401, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!443 = !DILocation(line: 402, column: 12, scope: !442, atomGroup: 1, atomRank: 1)
!444 = !DILocation(line: 403, column: 11, scope: !442, atomGroup: 2, atomRank: 1)
!445 = !DILocation(line: 404, column: 1, scope: !442, atomGroup: 3, atomRank: 2)
!446 = !DILocation(line: 404, column: 1, scope: !442, atomGroup: 3, atomRank: 1)
!447 = distinct !DISubprogram(name: "Proc6", scope: !3, file: !3, line: 408, type: !448, scopeLine: 411, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !451, keyInstructions: true)
!448 = !DISubroutineType(types: !449)
!449 = !{!34, !22, !450}
!450 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!451 = !{!452, !453}
!452 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !447, file: !3, line: 409, type: !22)
!453 = !DILocalVariable(name: "EnumParOut", arg: 2, scope: !447, file: !3, line: 410, type: !450)
!454 = !DILocation(line: 409, column: 17, scope: !447)
!455 = !{!98, !98, i64 0}
!456 = !DILocation(line: 410, column: 18, scope: !447)
!457 = !DILocation(line: 412, column: 16, scope: !447, atomGroup: 1, atomRank: 2)
!458 = !DILocation(line: 412, column: 3, scope: !447)
!459 = !DILocation(line: 412, column: 14, scope: !447, atomGroup: 1, atomRank: 1)
!460 = !DILocation(line: 413, column: 14, scope: !461)
!461 = distinct !DILexicalBlock(scope: !447, file: !3, line: 413, column: 6)
!462 = !DILocation(line: 413, column: 8, scope: !461)
!463 = !DILocation(line: 413, column: 8, scope: !461, atomGroup: 2, atomRank: 2)
!464 = !DILocation(line: 413, column: 6, scope: !461, atomGroup: 2, atomRank: 1)
!465 = !DILocation(line: 414, column: 4, scope: !461)
!466 = !DILocation(line: 414, column: 15, scope: !461, atomGroup: 3, atomRank: 1)
!467 = !DILocation(line: 414, column: 3, scope: !461)
!468 = !DILocation(line: 415, column: 10, scope: !447, atomGroup: 4, atomRank: 2)
!469 = !DILocation(line: 415, column: 2, scope: !447, atomGroup: 4, atomRank: 1)
!470 = !DILocation(line: 417, column: 16, scope: !471)
!471 = distinct !DILexicalBlock(scope: !447, file: !3, line: 416, column: 2)
!472 = !DILocation(line: 417, column: 27, scope: !471, atomGroup: 5, atomRank: 1)
!473 = !DILocation(line: 417, column: 37, scope: !471, atomGroup: 6, atomRank: 1)
!474 = !DILocation(line: 418, column: 19, scope: !475)
!475 = distinct !DILexicalBlock(scope: !471, file: !3, line: 418, column: 19)
!476 = !DILocation(line: 418, column: 27, scope: !475, atomGroup: 7, atomRank: 2)
!477 = !DILocation(line: 418, column: 27, scope: !475, atomGroup: 7, atomRank: 1)
!478 = !DILocation(line: 418, column: 35, scope: !475)
!479 = !DILocation(line: 418, column: 46, scope: !475, atomGroup: 8, atomRank: 1)
!480 = !DILocation(line: 418, column: 34, scope: !475)
!481 = !DILocation(line: 419, column: 10, scope: !475)
!482 = !DILocation(line: 419, column: 21, scope: !475, atomGroup: 9, atomRank: 1)
!483 = !DILocation(line: 420, column: 4, scope: !471, atomGroup: 10, atomRank: 1)
!484 = !DILocation(line: 421, column: 16, scope: !471)
!485 = !DILocation(line: 421, column: 27, scope: !471, atomGroup: 11, atomRank: 1)
!486 = !DILocation(line: 421, column: 37, scope: !471, atomGroup: 12, atomRank: 1)
!487 = !DILocation(line: 423, column: 16, scope: !471)
!488 = !DILocation(line: 423, column: 27, scope: !471, atomGroup: 13, atomRank: 1)
!489 = !DILocation(line: 424, column: 2, scope: !471)
!490 = !DILocation(line: 425, column: 1, scope: !447, atomGroup: 14, atomRank: 2)
!491 = !DILocation(line: 425, column: 1, scope: !447, atomGroup: 14, atomRank: 1)
!492 = distinct !DISubprogram(name: "Proc7", scope: !3, file: !3, line: 427, type: !493, scopeLine: 431, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !495, keyInstructions: true)
!493 = !DISubroutineType(types: !494)
!494 = !{!34, !25, !25, !352}
!495 = !{!496, !497, !498, !499}
!496 = !DILocalVariable(name: "IntParI1", arg: 1, scope: !492, file: !3, line: 428, type: !25)
!497 = !DILocalVariable(name: "IntParI2", arg: 2, scope: !492, file: !3, line: 429, type: !25)
!498 = !DILocalVariable(name: "IntParOut", arg: 3, scope: !492, file: !3, line: 430, type: !352)
!499 = !DILocalVariable(name: "IntLoc", scope: !492, file: !3, line: 432, type: !25)
!500 = !DILocation(line: 428, column: 12, scope: !492)
!501 = !DILocation(line: 429, column: 12, scope: !492)
!502 = !DILocation(line: 430, column: 13, scope: !492)
!503 = !DILocation(line: 432, column: 6, scope: !492)
!504 = !DILocation(line: 432, column: 17, scope: !492)
!505 = !DILocation(line: 434, column: 11, scope: !492)
!506 = !DILocation(line: 434, column: 20, scope: !492, atomGroup: 1, atomRank: 2)
!507 = !DILocation(line: 434, column: 9, scope: !492, atomGroup: 1, atomRank: 1)
!508 = !DILocation(line: 435, column: 15, scope: !492)
!509 = !DILocation(line: 435, column: 26, scope: !492)
!510 = !DILocation(line: 435, column: 24, scope: !492, atomGroup: 2, atomRank: 2)
!511 = !DILocation(line: 435, column: 3, scope: !492)
!512 = !DILocation(line: 435, column: 13, scope: !492, atomGroup: 2, atomRank: 1)
!513 = !DILocation(line: 436, column: 1, scope: !492)
!514 = !DILocation(line: 436, column: 1, scope: !492, atomGroup: 3, atomRank: 2)
!515 = !DILocation(line: 436, column: 1, scope: !492, atomGroup: 3, atomRank: 1)
!516 = distinct !DISubprogram(name: "Proc8", scope: !3, file: !3, line: 438, type: !517, scopeLine: 443, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !521, keyInstructions: true)
!517 = !DISubroutineType(types: !518)
!518 = !{!34, !519, !520, !25, !25}
!519 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!520 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !59, size: 64)
!521 = !{!522, !523, !524, !525, !526, !527}
!522 = !DILocalVariable(name: "Array1Par", arg: 1, scope: !516, file: !3, line: 439, type: !519)
!523 = !DILocalVariable(name: "Array2Par", arg: 2, scope: !516, file: !3, line: 440, type: !520)
!524 = !DILocalVariable(name: "IntParI1", arg: 3, scope: !516, file: !3, line: 441, type: !25)
!525 = !DILocalVariable(name: "IntParI2", arg: 4, scope: !516, file: !3, line: 442, type: !25)
!526 = !DILocalVariable(name: "IntLoc", scope: !516, file: !3, line: 444, type: !25)
!527 = !DILocalVariable(name: "IntIndex", scope: !516, file: !3, line: 445, type: !25)
!528 = !DILocation(line: 439, column: 11, scope: !516)
!529 = !DILocation(line: 440, column: 11, scope: !516)
!530 = !DILocation(line: 441, column: 12, scope: !516)
!531 = !DILocation(line: 442, column: 12, scope: !516)
!532 = !DILocation(line: 444, column: 6, scope: !516)
!533 = !DILocation(line: 444, column: 17, scope: !516)
!534 = !DILocation(line: 445, column: 6, scope: !516)
!535 = !DILocation(line: 445, column: 17, scope: !516)
!536 = !DILocation(line: 447, column: 11, scope: !516)
!537 = !DILocation(line: 447, column: 20, scope: !516, atomGroup: 1, atomRank: 2)
!538 = !DILocation(line: 447, column: 9, scope: !516, atomGroup: 1, atomRank: 1)
!539 = !DILocation(line: 448, column: 27, scope: !516, atomGroup: 2, atomRank: 2)
!540 = !DILocation(line: 448, column: 2, scope: !516)
!541 = !DILocation(line: 448, column: 17, scope: !516)
!542 = !DILocation(line: 448, column: 12, scope: !516)
!543 = !DILocation(line: 448, column: 25, scope: !516, atomGroup: 2, atomRank: 1)
!544 = !DILocation(line: 449, column: 29, scope: !516)
!545 = !DILocation(line: 449, column: 44, scope: !516)
!546 = !DILocation(line: 449, column: 39, scope: !516)
!547 = !DILocation(line: 449, column: 29, scope: !516, atomGroup: 3, atomRank: 2)
!548 = !DILocation(line: 449, column: 2, scope: !516)
!549 = !DILocation(line: 449, column: 17, scope: !516)
!550 = !DILocation(line: 449, column: 12, scope: !516)
!551 = !DILocation(line: 449, column: 23, scope: !516)
!552 = !DILocation(line: 449, column: 27, scope: !516, atomGroup: 3, atomRank: 1)
!553 = !DILocation(line: 450, column: 30, scope: !516, atomGroup: 4, atomRank: 2)
!554 = !DILocation(line: 450, column: 2, scope: !516)
!555 = !DILocation(line: 450, column: 17, scope: !516)
!556 = !DILocation(line: 450, column: 12, scope: !516)
!557 = !DILocation(line: 450, column: 23, scope: !516)
!558 = !DILocation(line: 450, column: 28, scope: !516, atomGroup: 4, atomRank: 1)
!559 = !DILocation(line: 451, column: 18, scope: !560, atomGroup: 5, atomRank: 2)
!560 = distinct !DILexicalBlock(scope: !516, file: !3, line: 451, column: 2)
!561 = !DILocation(line: 451, column: 16, scope: !560, atomGroup: 5, atomRank: 1)
!562 = !DILocation(line: 451, column: 7, scope: !560)
!563 = !DILocation(line: 451, column: 26, scope: !564)
!564 = distinct !DILexicalBlock(scope: !560, file: !3, line: 451, column: 2)
!565 = !DILocation(line: 451, column: 39, scope: !564)
!566 = !DILocation(line: 451, column: 45, scope: !564)
!567 = !DILocation(line: 451, column: 35, scope: !564, atomGroup: 6, atomRank: 1)
!568 = !DILocation(line: 451, column: 2, scope: !560, atomGroup: 7, atomRank: 1)
!569 = !DILocation(line: 452, column: 43, scope: !564, atomGroup: 8, atomRank: 2)
!570 = !DILocation(line: 452, column: 3, scope: !564)
!571 = !DILocation(line: 452, column: 18, scope: !564)
!572 = !DILocation(line: 452, column: 13, scope: !564)
!573 = !DILocation(line: 452, column: 31, scope: !564)
!574 = !DILocation(line: 452, column: 26, scope: !564)
!575 = !DILocation(line: 452, column: 41, scope: !564, atomGroup: 8, atomRank: 1)
!576 = !DILocation(line: 452, column: 3, scope: !564, atomGroup: 10, atomRank: 1)
!577 = !DILocation(line: 451, column: 50, scope: !564)
!578 = !DILocation(line: 451, column: 50, scope: !564, atomGroup: 9, atomRank: 2)
!579 = !DILocation(line: 451, column: 50, scope: !564, atomGroup: 9, atomRank: 1)
!580 = !DILocation(line: 451, column: 2, scope: !564)
!581 = distinct !{!581, !582, !583, !170}
!582 = !DILocation(line: 451, column: 2, scope: !560)
!583 = !DILocation(line: 452, column: 43, scope: !560)
!584 = !DILocation(line: 453, column: 4, scope: !516)
!585 = !DILocation(line: 453, column: 19, scope: !516)
!586 = !DILocation(line: 453, column: 14, scope: !516)
!587 = !DILocation(line: 453, column: 32, scope: !516)
!588 = !DILocation(line: 453, column: 27, scope: !516)
!589 = !DILocation(line: 453, column: 38, scope: !516)
!590 = !DILocation(line: 453, column: 2, scope: !516)
!591 = !DILocation(line: 453, column: 2, scope: !516, atomGroup: 11, atomRank: 2)
!592 = !DILocation(line: 453, column: 2, scope: !516, atomGroup: 11, atomRank: 1)
!593 = !DILocation(line: 454, column: 43, scope: !516)
!594 = !DILocation(line: 454, column: 58, scope: !516)
!595 = !DILocation(line: 454, column: 53, scope: !516)
!596 = !DILocation(line: 454, column: 43, scope: !516, atomGroup: 12, atomRank: 2)
!597 = !DILocation(line: 454, column: 2, scope: !516)
!598 = !DILocation(line: 454, column: 17, scope: !516)
!599 = !DILocation(line: 454, column: 12, scope: !516)
!600 = !DILocation(line: 454, column: 23, scope: !516)
!601 = !DILocation(line: 454, column: 33, scope: !516)
!602 = !DILocation(line: 454, column: 28, scope: !516)
!603 = !DILocation(line: 454, column: 41, scope: !516, atomGroup: 12, atomRank: 1)
!604 = !DILocation(line: 455, column: 10, scope: !516, atomGroup: 13, atomRank: 1)
!605 = !DILocation(line: 456, column: 1, scope: !516)
!606 = !DILocation(line: 456, column: 1, scope: !516, atomGroup: 14, atomRank: 2)
!607 = !DILocation(line: 456, column: 1, scope: !516, atomGroup: 14, atomRank: 1)
!608 = distinct !DISubprogram(name: "Func1", scope: !3, file: !3, line: 458, type: !609, scopeLine: 461, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !612, keyInstructions: true)
!609 = !DISubroutineType(types: !610)
!610 = !{!22, !611, !611}
!611 = !DIDerivedType(tag: DW_TAG_typedef, name: "CapitalLetter", file: !3, line: 139, baseType: !30)
!612 = !{!613, !614, !615, !616}
!613 = !DILocalVariable(name: "CharPar1", arg: 1, scope: !608, file: !3, line: 459, type: !611)
!614 = !DILocalVariable(name: "CharPar2", arg: 2, scope: !608, file: !3, line: 460, type: !611)
!615 = !DILocalVariable(name: "CharLoc1", scope: !608, file: !3, line: 462, type: !611)
!616 = !DILocalVariable(name: "CharLoc2", scope: !608, file: !3, line: 463, type: !611)
!617 = !DILocation(line: 459, column: 15, scope: !608)
!618 = !DILocation(line: 460, column: 15, scope: !608)
!619 = !DILocation(line: 462, column: 6, scope: !608)
!620 = !DILocation(line: 462, column: 20, scope: !608)
!621 = !DILocation(line: 463, column: 6, scope: !608)
!622 = !DILocation(line: 463, column: 20, scope: !608)
!623 = !DILocation(line: 465, column: 13, scope: !608, atomGroup: 1, atomRank: 2)
!624 = !DILocation(line: 465, column: 11, scope: !608, atomGroup: 1, atomRank: 1)
!625 = !DILocation(line: 466, column: 13, scope: !608, atomGroup: 2, atomRank: 2)
!626 = !DILocation(line: 466, column: 11, scope: !608, atomGroup: 2, atomRank: 1)
!627 = !DILocation(line: 467, column: 6, scope: !628)
!628 = distinct !DILexicalBlock(scope: !608, file: !3, line: 467, column: 6)
!629 = !DILocation(line: 467, column: 18, scope: !628)
!630 = !DILocation(line: 467, column: 15, scope: !628, atomGroup: 3, atomRank: 2)
!631 = !DILocation(line: 467, column: 15, scope: !628, atomGroup: 3, atomRank: 1)
!632 = !DILocation(line: 468, column: 3, scope: !628, atomGroup: 4, atomRank: 1)
!633 = !DILocation(line: 470, column: 3, scope: !628, atomGroup: 5, atomRank: 1)
!634 = !DILocation(line: 471, column: 1, scope: !608)
!635 = !DILocation(line: 471, column: 1, scope: !608, atomGroup: 6, atomRank: 2)
!636 = !DILocation(line: 471, column: 1, scope: !608, atomGroup: 6, atomRank: 1)
!637 = distinct !DISubprogram(name: "Func2", scope: !3, file: !3, line: 473, type: !638, scopeLine: 476, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !640, keyInstructions: true)
!638 = !DISubroutineType(types: !639)
!639 = !{!51, !89, !89}
!640 = !{!641, !642, !643, !645}
!641 = !DILocalVariable(name: "StrParI1", arg: 1, scope: !637, file: !3, line: 474, type: !89)
!642 = !DILocalVariable(name: "StrParI2", arg: 2, scope: !637, file: !3, line: 475, type: !89)
!643 = !DILocalVariable(name: "IntLoc", scope: !637, file: !3, line: 477, type: !644)
!644 = !DIDerivedType(tag: DW_TAG_typedef, name: "OneToThirty", file: !3, line: 137, baseType: !26)
!645 = !DILocalVariable(name: "CharLoc", scope: !637, file: !3, line: 478, type: !611)
!646 = !{!647, !647, i64 0}
!647 = !{!"p1 omnipotent char", !98, i64 0}
!648 = !DILocation(line: 474, column: 10, scope: !637)
!649 = !DILocation(line: 475, column: 10, scope: !637)
!650 = !DILocation(line: 477, column: 6, scope: !637)
!651 = !DILocation(line: 477, column: 19, scope: !637)
!652 = !DILocation(line: 478, column: 6, scope: !637)
!653 = !DILocation(line: 478, column: 20, scope: !637)
!654 = !DILocation(line: 480, column: 9, scope: !637, atomGroup: 1, atomRank: 1)
!655 = !DILocation(line: 481, column: 2, scope: !637)
!656 = !DILocation(line: 481, column: 9, scope: !637)
!657 = !DILocation(line: 481, column: 16, scope: !637, atomGroup: 2, atomRank: 1)
!658 = !DILocation(line: 481, column: 2, scope: !637, atomGroup: 3, atomRank: 1)
!659 = !DILocation(line: 482, column: 13, scope: !660)
!660 = distinct !DILexicalBlock(scope: !637, file: !3, line: 482, column: 7)
!661 = !DILocation(line: 482, column: 27, scope: !660)
!662 = !DILocation(line: 482, column: 22, scope: !660)
!663 = !DILocation(line: 482, column: 36, scope: !660)
!664 = !DILocation(line: 482, column: 50, scope: !660)
!665 = !DILocation(line: 482, column: 45, scope: !660)
!666 = !DILocation(line: 482, column: 56, scope: !660)
!667 = !DILocation(line: 482, column: 7, scope: !660)
!668 = !DILocation(line: 482, column: 61, scope: !660, atomGroup: 4, atomRank: 2)
!669 = !DILocation(line: 482, column: 61, scope: !660, atomGroup: 4, atomRank: 1)
!670 = !DILocation(line: 484, column: 12, scope: !671, atomGroup: 5, atomRank: 1)
!671 = distinct !DILexicalBlock(scope: !660, file: !3, line: 483, column: 3)
!672 = !DILocation(line: 485, column: 4, scope: !671)
!673 = !DILocation(line: 485, column: 4, scope: !671, atomGroup: 6, atomRank: 2)
!674 = !DILocation(line: 485, column: 4, scope: !671, atomGroup: 6, atomRank: 1)
!675 = !DILocation(line: 486, column: 3, scope: !671)
!676 = distinct !{!676, !655, !677, !170}
!677 = !DILocation(line: 486, column: 3, scope: !637)
!678 = !DILocation(line: 487, column: 6, scope: !679)
!679 = distinct !DILexicalBlock(scope: !637, file: !3, line: 487, column: 6)
!680 = !DILocation(line: 487, column: 14, scope: !679, atomGroup: 7, atomRank: 2)
!681 = !DILocation(line: 487, column: 21, scope: !679, atomGroup: 7, atomRank: 1)
!682 = !DILocation(line: 487, column: 24, scope: !679)
!683 = !DILocation(line: 487, column: 32, scope: !679, atomGroup: 8, atomRank: 2)
!684 = !DILocation(line: 487, column: 21, scope: !679, atomGroup: 8, atomRank: 1)
!685 = !DILocation(line: 488, column: 10, scope: !679, atomGroup: 9, atomRank: 1)
!686 = !DILocation(line: 488, column: 3, scope: !679)
!687 = !DILocation(line: 489, column: 6, scope: !688)
!688 = distinct !DILexicalBlock(scope: !637, file: !3, line: 489, column: 6)
!689 = !DILocation(line: 489, column: 14, scope: !688, atomGroup: 10, atomRank: 2)
!690 = !DILocation(line: 489, column: 14, scope: !688, atomGroup: 10, atomRank: 1)
!691 = !DILocation(line: 490, column: 3, scope: !688, atomGroup: 11, atomRank: 1)
!692 = !DILocation(line: 493, column: 14, scope: !693)
!693 = distinct !DILexicalBlock(scope: !694, file: !3, line: 493, column: 7)
!694 = distinct !DILexicalBlock(scope: !688, file: !3, line: 492, column: 2)
!695 = !DILocation(line: 493, column: 24, scope: !693)
!696 = !DILocation(line: 493, column: 7, scope: !693)
!697 = !DILocation(line: 493, column: 34, scope: !693, atomGroup: 12, atomRank: 2)
!698 = !DILocation(line: 493, column: 34, scope: !693, atomGroup: 12, atomRank: 1)
!699 = !DILocation(line: 495, column: 11, scope: !700)
!700 = distinct !DILexicalBlock(scope: !693, file: !3, line: 494, column: 3)
!701 = !DILocation(line: 495, column: 11, scope: !700, atomGroup: 13, atomRank: 2)
!702 = !DILocation(line: 495, column: 11, scope: !700, atomGroup: 13, atomRank: 1)
!703 = !DILocation(line: 496, column: 4, scope: !700, atomGroup: 14, atomRank: 1)
!704 = !DILocation(line: 499, column: 4, scope: !693, atomGroup: 15, atomRank: 1)
!705 = !DILocation(line: 501, column: 1, scope: !637)
!706 = !DILocation(line: 501, column: 1, scope: !637, atomGroup: 16, atomRank: 2)
!707 = !DILocation(line: 501, column: 1, scope: !637, atomGroup: 16, atomRank: 1)
!708 = !DISubprogram(name: "strcmp", scope: !322, file: !322, line: 171, type: !709, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!709 = !DISubroutineType(types: !710)
!710 = !{!34, !108, !108}
!711 = distinct !DISubprogram(name: "Func3", scope: !3, file: !3, line: 503, type: !712, scopeLine: 505, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !714, keyInstructions: true)
!712 = !DISubroutineType(types: !713)
!713 = !{!51, !22}
!714 = !{!715, !716}
!715 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !711, file: !3, line: 504, type: !22)
!716 = !DILocalVariable(name: "EnumLoc", scope: !711, file: !3, line: 506, type: !22)
!717 = !DILocation(line: 504, column: 17, scope: !711)
!718 = !DILocation(line: 506, column: 6, scope: !711)
!719 = !DILocation(line: 506, column: 18, scope: !711)
!720 = !DILocation(line: 508, column: 12, scope: !711, atomGroup: 1, atomRank: 2)
!721 = !DILocation(line: 508, column: 10, scope: !711, atomGroup: 1, atomRank: 1)
!722 = !DILocation(line: 509, column: 6, scope: !723)
!723 = distinct !DILexicalBlock(scope: !711, file: !3, line: 509, column: 6)
!724 = !DILocation(line: 509, column: 14, scope: !723, atomGroup: 2, atomRank: 2)
!725 = !DILocation(line: 509, column: 14, scope: !723, atomGroup: 2, atomRank: 1)
!726 = !DILocation(line: 509, column: 25, scope: !723, atomGroup: 3, atomRank: 1)
!727 = !DILocation(line: 510, column: 2, scope: !711, atomGroup: 4, atomRank: 1)
!728 = !DILocation(line: 511, column: 1, scope: !711)
!729 = !DILocation(line: 511, column: 1, scope: !711, atomGroup: 5, atomRank: 2)
!730 = !DILocation(line: 511, column: 1, scope: !711, atomGroup: 5, atomRank: 1)
