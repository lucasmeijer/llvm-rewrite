; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Dhrystone/dry.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !79 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @Proc0(), !dbg !82
  ret i32 0, !dbg !83
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc0() #0 !dbg !84 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !99
    #dbg_declare(ptr %2, !86, !DIExpression(), !100)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !101
    #dbg_declare(ptr %3, !87, !DIExpression(), !102)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !103
    #dbg_declare(ptr %4, !88, !DIExpression(), !104)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !105
    #dbg_declare(ptr %5, !89, !DIExpression(), !106)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !107
    #dbg_declare(ptr %6, !90, !DIExpression(), !108)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !109
    #dbg_declare(ptr %7, !91, !DIExpression(), !110)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !111
    #dbg_declare(ptr %8, !92, !DIExpression(), !112)
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !113
    #dbg_declare(ptr %9, !93, !DIExpression(), !114)
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !115
    #dbg_declare(ptr %10, !94, !DIExpression(), !116)
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !117
    #dbg_declare(ptr %11, !95, !DIExpression(), !118)
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !119
    #dbg_declare(ptr %12, !97, !DIExpression(), !120)
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !121
    #dbg_declare(ptr %13, !98, !DIExpression(), !122)
  %14 = call i64 @clock() #5, !dbg !123
  store i64 %14, ptr %11, align 8, !dbg !124, !tbaa !125
  store i32 0, ptr %10, align 4, !dbg !127, !tbaa !129
  br label %15, !dbg !130

15:                                               ; preds = %19, %0
  %16 = load i32, ptr %10, align 4, !dbg !131, !tbaa !129
  %17 = icmp ult i32 %16, 100000000, !dbg !133
  br i1 %17, label %18, label %22, !dbg !134

18:                                               ; preds = %15
  br label %19, !dbg !135

19:                                               ; preds = %18
  %20 = load i32, ptr %10, align 4, !dbg !136, !tbaa !129
  %21 = add i32 %20, 1, !dbg !137
  store i32 %21, ptr %10, align 4, !dbg !138, !tbaa !129
  br label %15, !dbg !139, !llvm.loop !140

22:                                               ; preds = %15
  %23 = call i64 @clock() #5, !dbg !144
  %24 = load i64, ptr %11, align 8, !dbg !145, !tbaa !125
  %25 = sub nsw i64 %23, %24, !dbg !146
  store i64 %25, ptr %13, align 8, !dbg !147, !tbaa !125
  %26 = call noalias ptr @malloc(i64 noundef 56) #6, !dbg !148
  store ptr %26, ptr @PtrGlbNext, align 8, !dbg !149, !tbaa !150
  %27 = call noalias ptr @malloc(i64 noundef 56) #6, !dbg !153
  store ptr %27, ptr @PtrGlb, align 8, !dbg !154, !tbaa !150
  %28 = load ptr, ptr @PtrGlbNext, align 8, !dbg !155, !tbaa !150
  %29 = load ptr, ptr @PtrGlb, align 8, !dbg !156, !tbaa !150
  %30 = getelementptr inbounds nuw %struct.Record, ptr %29, i32 0, i32 0, !dbg !157
  store ptr %28, ptr %30, align 8, !dbg !158, !tbaa !159
  %31 = load ptr, ptr @PtrGlb, align 8, !dbg !161, !tbaa !150
  %32 = getelementptr inbounds nuw %struct.Record, ptr %31, i32 0, i32 1, !dbg !162
  store i32 0, ptr %32, align 8, !dbg !163, !tbaa !164
  %33 = load ptr, ptr @PtrGlb, align 8, !dbg !165, !tbaa !150
  %34 = getelementptr inbounds nuw %struct.Record, ptr %33, i32 0, i32 2, !dbg !166
  store i32 10001, ptr %34, align 4, !dbg !167, !tbaa !168
  %35 = load ptr, ptr @PtrGlb, align 8, !dbg !169, !tbaa !150
  %36 = getelementptr inbounds nuw %struct.Record, ptr %35, i32 0, i32 3, !dbg !170
  store i32 40, ptr %36, align 8, !dbg !171, !tbaa !172
  %37 = load ptr, ptr @PtrGlb, align 8, !dbg !173, !tbaa !150
  %38 = getelementptr inbounds nuw %struct.Record, ptr %37, i32 0, i32 4, !dbg !174
  %39 = getelementptr inbounds [31 x i8], ptr %38, i64 0, i64 0, !dbg !173
  %40 = call ptr @strcpy(ptr noundef %39, ptr noundef @.str) #5, !dbg !175
  %41 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !176
  %42 = call ptr @strcpy(ptr noundef %41, ptr noundef @.str.1) #5, !dbg !177
  store i32 10, ptr getelementptr inbounds nuw (i8, ptr @Array2Glob, i64 1660), align 4, !dbg !178, !tbaa !129
  %43 = call i64 @clock() #5, !dbg !179
  store i64 %43, ptr %11, align 8, !dbg !180, !tbaa !125
  store i32 0, ptr %10, align 4, !dbg !181, !tbaa !129
  br label %44, !dbg !183

44:                                               ; preds = %110, %22
  %45 = load i32, ptr %10, align 4, !dbg !184, !tbaa !129
  %46 = icmp ult i32 %45, 100000000, !dbg !186
  br i1 %46, label %47, label %113, !dbg !187

47:                                               ; preds = %44
  %48 = call i32 @Proc5(), !dbg !188
  %49 = call i32 @Proc4(), !dbg !190
  store i32 2, ptr %2, align 4, !dbg !191, !tbaa !129
  store i32 3, ptr %3, align 4, !dbg !192, !tbaa !129
  %50 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !193
  %51 = call ptr @strcpy(ptr noundef %50, ptr noundef @.str.2) #5, !dbg !194
  store i32 10000, ptr %7, align 4, !dbg !195, !tbaa !129
  %52 = getelementptr inbounds [31 x i8], ptr %8, i64 0, i64 0, !dbg !196
  %53 = getelementptr inbounds [31 x i8], ptr %9, i64 0, i64 0, !dbg !197
  %54 = call i32 @Func2(ptr noundef %52, ptr noundef %53), !dbg !198
  %55 = icmp ne i32 %54, 0, !dbg !199
  %56 = xor i1 %55, true, !dbg !200
  %57 = zext i1 %56 to i32, !dbg !201
  store i32 %57, ptr @BoolGlob, align 4, !dbg !202, !tbaa !129
  br label %58, !dbg !203

58:                                               ; preds = %62, %47
  %59 = load i32, ptr %2, align 4, !dbg !204, !tbaa !129
  %60 = load i32, ptr %3, align 4, !dbg !205, !tbaa !129
  %61 = icmp slt i32 %59, %60, !dbg !206
  br i1 %61, label %62, label %72, !dbg !207

62:                                               ; preds = %58
  %63 = load i32, ptr %2, align 4, !dbg !208, !tbaa !129
  %64 = mul nsw i32 5, %63, !dbg !210
  %65 = load i32, ptr %3, align 4, !dbg !211, !tbaa !129
  %66 = sub nsw i32 %64, %65, !dbg !212
  store i32 %66, ptr %4, align 4, !dbg !213, !tbaa !129
  %67 = load i32, ptr %2, align 4, !dbg !214, !tbaa !129
  %68 = load i32, ptr %3, align 4, !dbg !215, !tbaa !129
  %69 = call i32 @Proc7(i32 noundef %67, i32 noundef %68, ptr noundef %4), !dbg !216
  %70 = load i32, ptr %2, align 4, !dbg !217, !tbaa !129
  %71 = add nsw i32 %70, 1, !dbg !218
  store i32 %71, ptr %2, align 4, !dbg !219, !tbaa !129
  br label %58, !dbg !203, !llvm.loop !220

72:                                               ; preds = %58
  %73 = load i32, ptr %2, align 4, !dbg !222, !tbaa !129
  %74 = load i32, ptr %4, align 4, !dbg !223, !tbaa !129
  %75 = call i32 @Proc8(ptr noundef @Array1Glob, ptr noundef @Array2Glob, i32 noundef %73, i32 noundef %74), !dbg !224
  %76 = load ptr, ptr @PtrGlb, align 8, !dbg !225, !tbaa !150
  %77 = call i32 @Proc1(ptr noundef %76), !dbg !226
  store i8 65, ptr %6, align 1, !dbg !227, !tbaa !229
  br label %78, !dbg !230

78:                                               ; preds = %93, %72
  %79 = load i8, ptr %6, align 1, !dbg !231, !tbaa !229
  %80 = sext i8 %79 to i32, !dbg !231
  %81 = load i8, ptr @Char2Glob, align 1, !dbg !233, !tbaa !229
  %82 = sext i8 %81 to i32, !dbg !233
  %83 = icmp sle i32 %80, %82, !dbg !234
  br i1 %83, label %84, label %96, !dbg !235

84:                                               ; preds = %78
  %85 = load i32, ptr %7, align 4, !dbg !236, !tbaa !129
  %86 = load i8, ptr %6, align 1, !dbg !238, !tbaa !229
  %87 = sext i8 %86 to i32, !dbg !238
  %88 = call i32 @Func1(i32 noundef %87, i32 noundef 67), !dbg !239
  %89 = icmp eq i32 %85, %88, !dbg !240
  br i1 %89, label %90, label %92, !dbg !241

90:                                               ; preds = %84
  %91 = call i32 @Proc6(i32 noundef 0, ptr noundef %7), !dbg !242
  br label %92, !dbg !242

92:                                               ; preds = %90, %84
  br label %93, !dbg !243

93:                                               ; preds = %92
  %94 = load i8, ptr %6, align 1, !dbg !244, !tbaa !229
  %95 = add i8 %94, 1, !dbg !245
  store i8 %95, ptr %6, align 1, !dbg !246, !tbaa !229
  br label %78, !dbg !247, !llvm.loop !248

96:                                               ; preds = %78
  %97 = load i32, ptr %3, align 4, !dbg !251, !tbaa !129
  %98 = load i32, ptr %2, align 4, !dbg !252, !tbaa !129
  %99 = mul nsw i32 %97, %98, !dbg !253
  store i32 %99, ptr %4, align 4, !dbg !254, !tbaa !129
  %100 = load i32, ptr %4, align 4, !dbg !255, !tbaa !129
  %101 = load i32, ptr %2, align 4, !dbg !256, !tbaa !129
  %102 = sdiv i32 %100, %101, !dbg !257
  store i32 %102, ptr %3, align 4, !dbg !258, !tbaa !129
  %103 = load i32, ptr %4, align 4, !dbg !259, !tbaa !129
  %104 = load i32, ptr %3, align 4, !dbg !260, !tbaa !129
  %105 = sub nsw i32 %103, %104, !dbg !261
  %106 = mul nsw i32 7, %105, !dbg !262
  %107 = load i32, ptr %2, align 4, !dbg !263, !tbaa !129
  %108 = sub nsw i32 %106, %107, !dbg !264
  store i32 %108, ptr %3, align 4, !dbg !265, !tbaa !129
  %109 = call i32 @Proc2(ptr noundef %2), !dbg !266
  br label %110, !dbg !267

110:                                              ; preds = %96
  %111 = load i32, ptr %10, align 4, !dbg !268, !tbaa !129
  %112 = add i32 %111, 1, !dbg !269
  store i32 %112, ptr %10, align 4, !dbg !270, !tbaa !129
  br label %44, !dbg !271, !llvm.loop !272

113:                                              ; preds = %44
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !275
  %114 = load i32, ptr %1, align 4, !dbg !276
  ret i32 %114, !dbg !277
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !278 i64 @clock() #2

; Function Attrs: nounwind allocsize(0)
declare !dbg !286 noalias ptr @malloc(i64 noundef) #3

; Function Attrs: nounwind
declare !dbg !293 ptr @strcpy(ptr noundef, ptr noundef) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc1(ptr noundef %0) #0 !dbg !302 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !150
    #dbg_declare(ptr %3, !306, !DIExpression(), !307)
  %4 = load ptr, ptr %3, align 8, !dbg !308, !tbaa !150
  %5 = getelementptr inbounds nuw %struct.Record, ptr %4, i32 0, i32 3, !dbg !309
  store i32 5, ptr %5, align 8, !dbg !310, !tbaa !172
  %6 = load ptr, ptr %3, align 8, !dbg !311, !tbaa !150
  %7 = getelementptr inbounds nuw %struct.Record, ptr %6, i32 0, i32 3, !dbg !312
  %8 = load i32, ptr %7, align 8, !dbg !313, !tbaa !172
  %9 = load ptr, ptr %3, align 8, !dbg !314, !tbaa !150
  %10 = getelementptr inbounds nuw %struct.Record, ptr %9, i32 0, i32 0, !dbg !314
  %11 = load ptr, ptr %10, align 8, !dbg !314, !tbaa !159
  %12 = getelementptr inbounds nuw %struct.Record, ptr %11, i32 0, i32 3, !dbg !315
  store i32 %8, ptr %12, align 8, !dbg !316, !tbaa !172
  %13 = load ptr, ptr %3, align 8, !dbg !317, !tbaa !150
  %14 = getelementptr inbounds nuw %struct.Record, ptr %13, i32 0, i32 0, !dbg !318
  %15 = load ptr, ptr %14, align 8, !dbg !319, !tbaa !159
  %16 = load ptr, ptr %3, align 8, !dbg !320, !tbaa !150
  %17 = getelementptr inbounds nuw %struct.Record, ptr %16, i32 0, i32 0, !dbg !320
  %18 = load ptr, ptr %17, align 8, !dbg !320, !tbaa !159
  %19 = getelementptr inbounds nuw %struct.Record, ptr %18, i32 0, i32 0, !dbg !321
  store ptr %15, ptr %19, align 8, !dbg !322, !tbaa !159
  %20 = load i32, ptr %2, align 4, !dbg !323
  ret i32 %20, !dbg !324
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc2(ptr noundef %0) #0 !dbg !325 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !333
    #dbg_declare(ptr %3, !330, !DIExpression(), !335)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !336
    #dbg_declare(ptr %4, !331, !DIExpression(), !337)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !338
    #dbg_declare(ptr %5, !332, !DIExpression(), !339)
  %6 = load ptr, ptr %3, align 8, !dbg !340, !tbaa !333
  %7 = load i32, ptr %6, align 4, !dbg !341, !tbaa !129
  %8 = add nsw i32 %7, 10, !dbg !342
  store i32 %8, ptr %4, align 4, !dbg !343, !tbaa !129
  br label %9, !dbg !344

9:                                                ; preds = %24, %1
  %10 = load i8, ptr @Char1Glob, align 1, !dbg !345, !tbaa !229
  %11 = sext i8 %10 to i32, !dbg !345
  %12 = icmp eq i32 %11, 65, !dbg !350
  br i1 %12, label %13, label %20, !dbg !351

13:                                               ; preds = %9
  %14 = load i32, ptr %4, align 4, !dbg !352, !tbaa !129
  %15 = add nsw i32 %14, -1, !dbg !354
  store i32 %15, ptr %4, align 4, !dbg !355, !tbaa !129
  %16 = load i32, ptr %4, align 4, !dbg !356, !tbaa !129
  %17 = load i32, ptr @IntGlob, align 4, !dbg !357, !tbaa !129
  %18 = sub nsw i32 %16, %17, !dbg !358
  %19 = load ptr, ptr %3, align 8, !dbg !359, !tbaa !333
  store i32 %18, ptr %19, align 4, !dbg !360, !tbaa !129
  store i32 0, ptr %5, align 4, !dbg !361, !tbaa !129
  br label %20, !dbg !362

20:                                               ; preds = %13, %9
  %21 = load i32, ptr %5, align 4, !dbg !363, !tbaa !129
  %22 = icmp eq i32 %21, 0, !dbg !365
  br i1 %22, label %23, label %24, !dbg !366

23:                                               ; preds = %20
  br label %25, !dbg !367

24:                                               ; preds = %20
  br label %9, !dbg !368, !llvm.loop !369

25:                                               ; preds = %23
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !372
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !372
  %26 = load i32, ptr %2, align 4, !dbg !373
  ret i32 %26, !dbg !374
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc3(ptr noundef %0) #0 !dbg !375 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !381
    #dbg_declare(ptr %3, !380, !DIExpression(), !384)
  %4 = load ptr, ptr @PtrGlb, align 8, !dbg !385, !tbaa !150
  %5 = icmp ne ptr %4, null, !dbg !387
  br i1 %5, label %6, label %11, !dbg !388

6:                                                ; preds = %1
  %7 = load ptr, ptr @PtrGlb, align 8, !dbg !389, !tbaa !150
  %8 = getelementptr inbounds nuw %struct.Record, ptr %7, i32 0, i32 0, !dbg !390
  %9 = load ptr, ptr %8, align 8, !dbg !391, !tbaa !159
  %10 = load ptr, ptr %3, align 8, !dbg !392, !tbaa !381
  store ptr %9, ptr %10, align 8, !dbg !393, !tbaa !150
  br label %12, !dbg !394

11:                                               ; preds = %1
  store i32 100, ptr @IntGlob, align 4, !dbg !395, !tbaa !129
  br label %12

12:                                               ; preds = %11, %6
  %13 = load i32, ptr @IntGlob, align 4, !dbg !396, !tbaa !129
  %14 = load ptr, ptr @PtrGlb, align 8, !dbg !397, !tbaa !150
  %15 = getelementptr inbounds nuw %struct.Record, ptr %14, i32 0, i32 3, !dbg !398
  %16 = call i32 @Proc7(i32 noundef 10, i32 noundef %13, ptr noundef %15), !dbg !399
  %17 = load i32, ptr %2, align 4, !dbg !400
  ret i32 %17, !dbg !401
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc4() #0 !dbg !402 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !405
    #dbg_declare(ptr %2, !404, !DIExpression(), !406)
  %3 = load i8, ptr @Char1Glob, align 1, !dbg !407, !tbaa !229
  %4 = sext i8 %3 to i32, !dbg !407
  %5 = icmp eq i32 %4, 65, !dbg !408
  %6 = zext i1 %5 to i32, !dbg !409
  store i32 %6, ptr %2, align 4, !dbg !410, !tbaa !129
  %7 = load i32, ptr @BoolGlob, align 4, !dbg !411, !tbaa !129
  %8 = load i32, ptr %2, align 4, !dbg !412, !tbaa !129
  %9 = or i32 %8, %7, !dbg !413
  store i32 %9, ptr %2, align 4, !dbg !414, !tbaa !129
  store i8 66, ptr @Char2Glob, align 1, !dbg !415, !tbaa !229
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !416
  %10 = load i32, ptr %1, align 4, !dbg !417
  ret i32 %10, !dbg !418
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc5() #0 !dbg !419 {
  %1 = alloca i32, align 4
  store i8 65, ptr @Char1Glob, align 1, !dbg !420, !tbaa !229
  store i32 0, ptr @BoolGlob, align 4, !dbg !421, !tbaa !129
  %2 = load i32, ptr %1, align 4, !dbg !422
  ret i32 %2, !dbg !423
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc6(i32 noundef %0, ptr noundef %1) #0 !dbg !424 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4, !tbaa !129
    #dbg_declare(ptr %4, !429, !DIExpression(), !431)
  store ptr %1, ptr %5, align 8, !tbaa !432
    #dbg_declare(ptr %5, !430, !DIExpression(), !433)
  %6 = load i32, ptr %4, align 4, !dbg !434, !tbaa !129
  %7 = load ptr, ptr %5, align 8, !dbg !435, !tbaa !432
  store i32 %6, ptr %7, align 4, !dbg !436, !tbaa !129
  %8 = load i32, ptr %4, align 4, !dbg !437, !tbaa !129
  %9 = call i32 @Func3(i32 noundef %8), !dbg !439
  %10 = icmp ne i32 %9, 0, !dbg !440
  br i1 %10, label %13, label %11, !dbg !441

11:                                               ; preds = %2
  %12 = load ptr, ptr %5, align 8, !dbg !442, !tbaa !432
  store i32 10002, ptr %12, align 4, !dbg !443, !tbaa !129
  br label %13, !dbg !444

13:                                               ; preds = %11, %2
  %14 = load i32, ptr %4, align 4, !dbg !445, !tbaa !129
  switch i32 %14, label %29 [
    i32 0, label %15
    i32 10000, label %17
    i32 10001, label %25
    i32 10002, label %29
    i32 10003, label %27
  ], !dbg !446

15:                                               ; preds = %13
  %16 = load ptr, ptr %5, align 8, !dbg !447, !tbaa !432
  store i32 0, ptr %16, align 4, !dbg !449, !tbaa !129
  br label %29, !dbg !450

17:                                               ; preds = %13
  %18 = load i32, ptr @IntGlob, align 4, !dbg !451, !tbaa !129
  %19 = icmp sgt i32 %18, 100, !dbg !453
  br i1 %19, label %20, label %22, !dbg !454

20:                                               ; preds = %17
  %21 = load ptr, ptr %5, align 8, !dbg !455, !tbaa !432
  store i32 0, ptr %21, align 4, !dbg !456, !tbaa !129
  br label %24, !dbg !457

22:                                               ; preds = %17
  %23 = load ptr, ptr %5, align 8, !dbg !458, !tbaa !432
  store i32 10002, ptr %23, align 4, !dbg !459, !tbaa !129
  br label %24

24:                                               ; preds = %22, %20
  br label %29, !dbg !460

25:                                               ; preds = %13
  %26 = load ptr, ptr %5, align 8, !dbg !461, !tbaa !432
  store i32 10000, ptr %26, align 4, !dbg !462, !tbaa !129
  br label %29, !dbg !463

27:                                               ; preds = %13
  %28 = load ptr, ptr %5, align 8, !dbg !464, !tbaa !432
  store i32 10001, ptr %28, align 4, !dbg !465, !tbaa !129
  br label %29, !dbg !466

29:                                               ; preds = %27, %13, %13, %25, %24, %15
  %30 = load i32, ptr %3, align 4, !dbg !467
  ret i32 %30, !dbg !468
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc7(i32 noundef %0, i32 noundef %1, ptr noundef %2) #0 !dbg !469 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store i32 %0, ptr %5, align 4, !tbaa !129
    #dbg_declare(ptr %5, !473, !DIExpression(), !477)
  store i32 %1, ptr %6, align 4, !tbaa !129
    #dbg_declare(ptr %6, !474, !DIExpression(), !478)
  store ptr %2, ptr %7, align 8, !tbaa !333
    #dbg_declare(ptr %7, !475, !DIExpression(), !479)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !480
    #dbg_declare(ptr %8, !476, !DIExpression(), !481)
  %9 = load i32, ptr %5, align 4, !dbg !482, !tbaa !129
  %10 = add nsw i32 %9, 2, !dbg !483
  store i32 %10, ptr %8, align 4, !dbg !484, !tbaa !129
  %11 = load i32, ptr %6, align 4, !dbg !485, !tbaa !129
  %12 = load i32, ptr %8, align 4, !dbg !486, !tbaa !129
  %13 = add nsw i32 %11, %12, !dbg !487
  %14 = load ptr, ptr %7, align 8, !dbg !488, !tbaa !333
  store i32 %13, ptr %14, align 4, !dbg !489, !tbaa !129
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !490
  %15 = load i32, ptr %4, align 4, !dbg !491
  ret i32 %15, !dbg !492
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Proc8(ptr noundef %0, ptr noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !493 {
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  store ptr %0, ptr %6, align 8, !tbaa !333
    #dbg_declare(ptr %6, !499, !DIExpression(), !505)
  store ptr %1, ptr %7, align 8, !tbaa !333
    #dbg_declare(ptr %7, !500, !DIExpression(), !506)
  store i32 %2, ptr %8, align 4, !tbaa !129
    #dbg_declare(ptr %8, !501, !DIExpression(), !507)
  store i32 %3, ptr %9, align 4, !tbaa !129
    #dbg_declare(ptr %9, !502, !DIExpression(), !508)
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !509
    #dbg_declare(ptr %10, !503, !DIExpression(), !510)
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !511
    #dbg_declare(ptr %11, !504, !DIExpression(), !512)
  %12 = load i32, ptr %8, align 4, !dbg !513, !tbaa !129
  %13 = add nsw i32 %12, 5, !dbg !514
  store i32 %13, ptr %10, align 4, !dbg !515, !tbaa !129
  %14 = load i32, ptr %9, align 4, !dbg !516, !tbaa !129
  %15 = load ptr, ptr %6, align 8, !dbg !517, !tbaa !333
  %16 = load i32, ptr %10, align 4, !dbg !518, !tbaa !129
  %17 = sext i32 %16 to i64, !dbg !517
  %18 = getelementptr inbounds i32, ptr %15, i64 %17, !dbg !517
  store i32 %14, ptr %18, align 4, !dbg !519, !tbaa !129
  %19 = load ptr, ptr %6, align 8, !dbg !520, !tbaa !333
  %20 = load i32, ptr %10, align 4, !dbg !521, !tbaa !129
  %21 = sext i32 %20 to i64, !dbg !520
  %22 = getelementptr inbounds i32, ptr %19, i64 %21, !dbg !520
  %23 = load i32, ptr %22, align 4, !dbg !522, !tbaa !129
  %24 = load ptr, ptr %6, align 8, !dbg !523, !tbaa !333
  %25 = load i32, ptr %10, align 4, !dbg !524, !tbaa !129
  %26 = add nsw i32 %25, 1, !dbg !525
  %27 = sext i32 %26 to i64, !dbg !523
  %28 = getelementptr inbounds i32, ptr %24, i64 %27, !dbg !523
  store i32 %23, ptr %28, align 4, !dbg !526, !tbaa !129
  %29 = load i32, ptr %10, align 4, !dbg !527, !tbaa !129
  %30 = load ptr, ptr %6, align 8, !dbg !528, !tbaa !333
  %31 = load i32, ptr %10, align 4, !dbg !529, !tbaa !129
  %32 = add nsw i32 %31, 30, !dbg !530
  %33 = sext i32 %32 to i64, !dbg !528
  %34 = getelementptr inbounds i32, ptr %30, i64 %33, !dbg !528
  store i32 %29, ptr %34, align 4, !dbg !531, !tbaa !129
  %35 = load i32, ptr %10, align 4, !dbg !532, !tbaa !129
  store i32 %35, ptr %11, align 4, !dbg !534, !tbaa !129
  br label %36, !dbg !535

36:                                               ; preds = %50, %4
  %37 = load i32, ptr %11, align 4, !dbg !536, !tbaa !129
  %38 = load i32, ptr %10, align 4, !dbg !538, !tbaa !129
  %39 = add nsw i32 %38, 1, !dbg !539
  %40 = icmp sle i32 %37, %39, !dbg !540
  br i1 %40, label %41, label %53, !dbg !541

41:                                               ; preds = %36
  %42 = load i32, ptr %10, align 4, !dbg !542, !tbaa !129
  %43 = load ptr, ptr %7, align 8, !dbg !543, !tbaa !333
  %44 = load i32, ptr %10, align 4, !dbg !544, !tbaa !129
  %45 = sext i32 %44 to i64, !dbg !543
  %46 = getelementptr inbounds [51 x i32], ptr %43, i64 %45, !dbg !543
  %47 = load i32, ptr %11, align 4, !dbg !545, !tbaa !129
  %48 = sext i32 %47 to i64, !dbg !543
  %49 = getelementptr inbounds [51 x i32], ptr %46, i64 0, i64 %48, !dbg !543
  store i32 %42, ptr %49, align 4, !dbg !546, !tbaa !129
  br label %50, !dbg !547

50:                                               ; preds = %41
  %51 = load i32, ptr %11, align 4, !dbg !548, !tbaa !129
  %52 = add nsw i32 %51, 1, !dbg !549
  store i32 %52, ptr %11, align 4, !dbg !550, !tbaa !129
  br label %36, !dbg !551, !llvm.loop !552

53:                                               ; preds = %36
  %54 = load ptr, ptr %7, align 8, !dbg !555, !tbaa !333
  %55 = load i32, ptr %10, align 4, !dbg !556, !tbaa !129
  %56 = sext i32 %55 to i64, !dbg !555
  %57 = getelementptr inbounds [51 x i32], ptr %54, i64 %56, !dbg !555
  %58 = load i32, ptr %10, align 4, !dbg !557, !tbaa !129
  %59 = sub nsw i32 %58, 1, !dbg !558
  %60 = sext i32 %59 to i64, !dbg !555
  %61 = getelementptr inbounds [51 x i32], ptr %57, i64 0, i64 %60, !dbg !555
  %62 = load i32, ptr %61, align 4, !dbg !559, !tbaa !129
  %63 = add nsw i32 %62, 1, !dbg !560
  store i32 %63, ptr %61, align 4, !dbg !561, !tbaa !129
  %64 = load ptr, ptr %6, align 8, !dbg !562, !tbaa !333
  %65 = load i32, ptr %10, align 4, !dbg !563, !tbaa !129
  %66 = sext i32 %65 to i64, !dbg !562
  %67 = getelementptr inbounds i32, ptr %64, i64 %66, !dbg !562
  %68 = load i32, ptr %67, align 4, !dbg !564, !tbaa !129
  %69 = load ptr, ptr %7, align 8, !dbg !565, !tbaa !333
  %70 = load i32, ptr %10, align 4, !dbg !566, !tbaa !129
  %71 = add nsw i32 %70, 20, !dbg !567
  %72 = sext i32 %71 to i64, !dbg !565
  %73 = getelementptr inbounds [51 x i32], ptr %69, i64 %72, !dbg !565
  %74 = load i32, ptr %10, align 4, !dbg !568, !tbaa !129
  %75 = sext i32 %74 to i64, !dbg !565
  %76 = getelementptr inbounds [51 x i32], ptr %73, i64 0, i64 %75, !dbg !565
  store i32 %68, ptr %76, align 4, !dbg !569, !tbaa !129
  store i32 5, ptr @IntGlob, align 4, !dbg !570, !tbaa !129
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !571
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !571
  %77 = load i32, ptr %5, align 4, !dbg !572
  ret i32 %77, !dbg !573
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Func1(i32 noundef %0, i32 noundef %1) #0 !dbg !574 {
  %3 = alloca i32, align 4
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = alloca i32, align 4
  %9 = trunc i32 %0 to i8
  %10 = trunc i32 %1 to i8
  store i8 %9, ptr %4, align 1, !tbaa !229
    #dbg_declare(ptr %4, !579, !DIExpression(), !583)
  store i8 %10, ptr %5, align 1, !tbaa !229
    #dbg_declare(ptr %5, !580, !DIExpression(), !584)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !585
    #dbg_declare(ptr %6, !581, !DIExpression(), !586)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !587
    #dbg_declare(ptr %7, !582, !DIExpression(), !588)
  %11 = load i8, ptr %4, align 1, !dbg !589, !tbaa !229
  store i8 %11, ptr %6, align 1, !dbg !590, !tbaa !229
  %12 = load i8, ptr %6, align 1, !dbg !591, !tbaa !229
  store i8 %12, ptr %7, align 1, !dbg !592, !tbaa !229
  %13 = load i8, ptr %7, align 1, !dbg !593, !tbaa !229
  %14 = sext i8 %13 to i32, !dbg !593
  %15 = load i8, ptr %5, align 1, !dbg !595, !tbaa !229
  %16 = sext i8 %15 to i32, !dbg !595
  %17 = icmp ne i32 %14, %16, !dbg !596
  br i1 %17, label %18, label %19, !dbg !597

18:                                               ; preds = %2
  store i32 0, ptr %3, align 4, !dbg !598
  store i32 1, ptr %8, align 4
  br label %20, !dbg !598

19:                                               ; preds = %2
  store i32 10000, ptr %3, align 4, !dbg !599
  store i32 1, ptr %8, align 4
  br label %20, !dbg !599

20:                                               ; preds = %19, %18
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !600
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !600
  %21 = load i32, ptr %3, align 4, !dbg !601
  ret i32 %21, !dbg !602
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Func2(ptr noundef %0, ptr noundef %1) #0 !dbg !603 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i8, align 1
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !612
    #dbg_declare(ptr %4, !607, !DIExpression(), !614)
  store ptr %1, ptr %5, align 8, !tbaa !612
    #dbg_declare(ptr %5, !608, !DIExpression(), !615)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !616
    #dbg_declare(ptr %6, !609, !DIExpression(), !617)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !618
    #dbg_declare(ptr %7, !611, !DIExpression(), !619)
  store i32 1, ptr %6, align 4, !dbg !620, !tbaa !129
  br label %9, !dbg !621

9:                                                ; preds = %31, %2
  %10 = load i32, ptr %6, align 4, !dbg !622, !tbaa !129
  %11 = icmp sle i32 %10, 1, !dbg !623
  br i1 %11, label %12, label %32, !dbg !624

12:                                               ; preds = %9
  %13 = load ptr, ptr %4, align 8, !dbg !625, !tbaa !612
  %14 = load i32, ptr %6, align 4, !dbg !627, !tbaa !129
  %15 = sext i32 %14 to i64, !dbg !625
  %16 = getelementptr inbounds i8, ptr %13, i64 %15, !dbg !625
  %17 = load i8, ptr %16, align 1, !dbg !625, !tbaa !229
  %18 = sext i8 %17 to i32, !dbg !625
  %19 = load ptr, ptr %5, align 8, !dbg !628, !tbaa !612
  %20 = load i32, ptr %6, align 4, !dbg !629, !tbaa !129
  %21 = add nsw i32 %20, 1, !dbg !630
  %22 = sext i32 %21 to i64, !dbg !628
  %23 = getelementptr inbounds i8, ptr %19, i64 %22, !dbg !628
  %24 = load i8, ptr %23, align 1, !dbg !628, !tbaa !229
  %25 = sext i8 %24 to i32, !dbg !628
  %26 = call i32 @Func1(i32 noundef %18, i32 noundef %25), !dbg !631
  %27 = icmp eq i32 %26, 0, !dbg !632
  br i1 %27, label %28, label %31, !dbg !633

28:                                               ; preds = %12
  store i8 65, ptr %7, align 1, !dbg !634, !tbaa !229
  %29 = load i32, ptr %6, align 4, !dbg !636, !tbaa !129
  %30 = add nsw i32 %29, 1, !dbg !637
  store i32 %30, ptr %6, align 4, !dbg !638, !tbaa !129
  br label %31, !dbg !639

31:                                               ; preds = %28, %12
  br label %9, !dbg !621, !llvm.loop !640

32:                                               ; preds = %9
  %33 = load i8, ptr %7, align 1, !dbg !642, !tbaa !229
  %34 = sext i8 %33 to i32, !dbg !642
  %35 = icmp sge i32 %34, 87, !dbg !644
  br i1 %35, label %36, label %41, !dbg !645

36:                                               ; preds = %32
  %37 = load i8, ptr %7, align 1, !dbg !646, !tbaa !229
  %38 = sext i8 %37 to i32, !dbg !646
  %39 = icmp sle i32 %38, 90, !dbg !647
  br i1 %39, label %40, label %41, !dbg !648

40:                                               ; preds = %36
  store i32 7, ptr %6, align 4, !dbg !649, !tbaa !129
  br label %41, !dbg !650

41:                                               ; preds = %40, %36, %32
  %42 = load i8, ptr %7, align 1, !dbg !651, !tbaa !229
  %43 = sext i8 %42 to i32, !dbg !651
  %44 = icmp eq i32 %43, 88, !dbg !653
  br i1 %44, label %45, label %46, !dbg !654

45:                                               ; preds = %41
  store i32 1, ptr %3, align 4, !dbg !655
  store i32 1, ptr %8, align 4
  br label %55, !dbg !655

46:                                               ; preds = %41
  %47 = load ptr, ptr %4, align 8, !dbg !656, !tbaa !612
  %48 = load ptr, ptr %5, align 8, !dbg !659, !tbaa !612
  %49 = call i32 @strcmp(ptr noundef %47, ptr noundef %48) #7, !dbg !660
  %50 = icmp sgt i32 %49, 0, !dbg !661
  br i1 %50, label %51, label %54, !dbg !662

51:                                               ; preds = %46
  %52 = load i32, ptr %6, align 4, !dbg !663, !tbaa !129
  %53 = add nsw i32 %52, 7, !dbg !665
  store i32 %53, ptr %6, align 4, !dbg !666, !tbaa !129
  store i32 1, ptr %3, align 4, !dbg !667
  store i32 1, ptr %8, align 4
  br label %55, !dbg !667

54:                                               ; preds = %46
  store i32 0, ptr %3, align 4, !dbg !668
  store i32 1, ptr %8, align 4
  br label %55, !dbg !668

55:                                               ; preds = %54, %51, %45
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !669
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !669
  %56 = load i32, ptr %3, align 4, !dbg !670
  ret i32 %56, !dbg !671
}

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !672 i32 @strcmp(ptr noundef, ptr noundef) #4

; Function Attrs: nounwind uwtable
define dso_local i32 @Func3(i32 noundef %0) #0 !dbg !675 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !129
    #dbg_declare(ptr %3, !679, !DIExpression(), !681)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !682
    #dbg_declare(ptr %4, !680, !DIExpression(), !683)
  %6 = load i32, ptr %3, align 4, !dbg !684, !tbaa !129
  store i32 %6, ptr %4, align 4, !dbg !685, !tbaa !129
  %7 = load i32, ptr %4, align 4, !dbg !686, !tbaa !129
  %8 = icmp eq i32 %7, 10001, !dbg !688
  br i1 %8, label %9, label %10, !dbg !689

9:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !690
  store i32 1, ptr %5, align 4
  br label %11, !dbg !690

10:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !691
  store i32 1, ptr %5, align 4
  br label %11, !dbg !691

11:                                               ; preds = %10, %9
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !692
  %12 = load i32, ptr %2, align 4, !dbg !693
  ret i32 %12, !dbg !694
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind allocsize(0) }
attributes #7 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!68, !69, !70, !71, !72}
!llvm.ident = !{!73}
!llvm.errno.tbaa = !{!74}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Version", scope: !2, file: !3, line: 117, type: !65, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, enums: !4, retainedTypes: !13, globals: !34, splitDebugInlining: false, nameTableKind: None)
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
!73 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!74 = !{!75, !76, i64 0}
!75 = !{!"__libc_errno", !76, i64 0}
!76 = !{!"int", !77, i64 0}
!77 = !{!"omnipotent char", !78, i64 0}
!78 = !{!"Simple C/C++ TBAA"}
!79 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 184, type: !80, scopeLine: 185, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!80 = !DISubroutineType(types: !81)
!81 = !{!26}
!82 = !DILocation(line: 186, column: 2, scope: !79)
!83 = !DILocation(line: 187, column: 9, scope: !79, atomGroup: 1, atomRank: 1)
!84 = distinct !DISubprogram(name: "Proc0", scope: !3, file: !3, line: 202, type: !80, scopeLine: 203, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !85, keyInstructions: true)
!85 = !{!86, !87, !88, !89, !90, !91, !92, !93, !94, !95, !97, !98}
!86 = !DILocalVariable(name: "IntLoc1", scope: !84, file: !3, line: 204, type: !25)
!87 = !DILocalVariable(name: "IntLoc2", scope: !84, file: !3, line: 205, type: !25)
!88 = !DILocalVariable(name: "IntLoc3", scope: !84, file: !3, line: 206, type: !25)
!89 = !DILocalVariable(name: "CharLoc", scope: !84, file: !3, line: 207, type: !30)
!90 = !DILocalVariable(name: "CharIndex", scope: !84, file: !3, line: 208, type: !30)
!91 = !DILocalVariable(name: "EnumLoc", scope: !84, file: !3, line: 209, type: !22)
!92 = !DILocalVariable(name: "String1Loc", scope: !84, file: !3, line: 210, type: !28)
!93 = !DILocalVariable(name: "String2Loc", scope: !84, file: !3, line: 211, type: !28)
!94 = !DILocalVariable(name: "i", scope: !84, file: !3, line: 212, type: !6)
!95 = !DILocalVariable(name: "starttime", scope: !84, file: !3, line: 215, type: !96)
!96 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!97 = !DILocalVariable(name: "benchtime", scope: !84, file: !3, line: 216, type: !96)
!98 = !DILocalVariable(name: "nulltime", scope: !84, file: !3, line: 217, type: !96)
!99 = !DILocation(line: 204, column: 2, scope: !84)
!100 = !DILocation(line: 204, column: 14, scope: !84)
!101 = !DILocation(line: 205, column: 6, scope: !84)
!102 = !DILocation(line: 205, column: 18, scope: !84)
!103 = !DILocation(line: 206, column: 2, scope: !84)
!104 = !DILocation(line: 206, column: 14, scope: !84)
!105 = !DILocation(line: 207, column: 6, scope: !84)
!106 = !DILocation(line: 207, column: 12, scope: !84)
!107 = !DILocation(line: 208, column: 6, scope: !84)
!108 = !DILocation(line: 208, column: 12, scope: !84)
!109 = !DILocation(line: 209, column: 2, scope: !84)
!110 = !DILocation(line: 209, column: 16, scope: !84)
!111 = !DILocation(line: 210, column: 2, scope: !84)
!112 = !DILocation(line: 210, column: 12, scope: !84)
!113 = !DILocation(line: 211, column: 2, scope: !84)
!114 = !DILocation(line: 211, column: 12, scope: !84)
!115 = !DILocation(line: 212, column: 2, scope: !84)
!116 = !DILocation(line: 212, column: 24, scope: !84)
!117 = !DILocation(line: 215, column: 2, scope: !84)
!118 = !DILocation(line: 215, column: 9, scope: !84)
!119 = !DILocation(line: 216, column: 2, scope: !84)
!120 = !DILocation(line: 216, column: 9, scope: !84)
!121 = !DILocation(line: 217, column: 2, scope: !84)
!122 = !DILocation(line: 217, column: 9, scope: !84)
!123 = !DILocation(line: 219, column: 14, scope: !84, atomGroup: 1, atomRank: 2)
!124 = !DILocation(line: 219, column: 12, scope: !84, atomGroup: 1, atomRank: 1)
!125 = !{!126, !126, i64 0}
!126 = !{!"long", !77, i64 0}
!127 = !DILocation(line: 220, column: 9, scope: !128, atomGroup: 2, atomRank: 1)
!128 = distinct !DILexicalBlock(scope: !84, file: !3, line: 220, column: 2)
!129 = !{!76, !76, i64 0}
!130 = !DILocation(line: 220, column: 7, scope: !128)
!131 = !DILocation(line: 220, column: 14, scope: !132)
!132 = distinct !DILexicalBlock(scope: !128, file: !3, line: 220, column: 2)
!133 = !DILocation(line: 220, column: 16, scope: !132, atomGroup: 3, atomRank: 1)
!134 = !DILocation(line: 220, column: 2, scope: !128, atomGroup: 4, atomRank: 1)
!135 = !DILocation(line: 220, column: 2, scope: !128, atomGroup: 6, atomRank: 1)
!136 = !DILocation(line: 220, column: 25, scope: !132)
!137 = !DILocation(line: 220, column: 25, scope: !132, atomGroup: 5, atomRank: 2)
!138 = !DILocation(line: 220, column: 25, scope: !132, atomGroup: 5, atomRank: 1)
!139 = !DILocation(line: 220, column: 2, scope: !132)
!140 = distinct !{!140, !141, !142, !143}
!141 = !DILocation(line: 220, column: 2, scope: !128)
!142 = !DILocation(line: 220, column: 29, scope: !128)
!143 = !{!"llvm.loop.mustprogress"}
!144 = !DILocation(line: 221, column: 13, scope: !84)
!145 = !DILocation(line: 221, column: 23, scope: !84)
!146 = !DILocation(line: 221, column: 21, scope: !84, atomGroup: 7, atomRank: 2)
!147 = !DILocation(line: 221, column: 11, scope: !84, atomGroup: 7, atomRank: 1)
!148 = !DILocation(line: 245, column: 27, scope: !84, atomGroup: 8, atomRank: 2)
!149 = !DILocation(line: 245, column: 13, scope: !84, atomGroup: 8, atomRank: 1)
!150 = !{!151, !151, i64 0}
!151 = !{!"p1 _ZTS6Record", !152, i64 0}
!152 = !{!"any pointer", !77, i64 0}
!153 = !DILocation(line: 246, column: 23, scope: !84, atomGroup: 9, atomRank: 2)
!154 = !DILocation(line: 246, column: 9, scope: !84, atomGroup: 9, atomRank: 1)
!155 = !DILocation(line: 247, column: 20, scope: !84, atomGroup: 10, atomRank: 2)
!156 = !DILocation(line: 247, column: 2, scope: !84)
!157 = !DILocation(line: 247, column: 10, scope: !84)
!158 = !DILocation(line: 247, column: 18, scope: !84, atomGroup: 10, atomRank: 1)
!159 = !{!160, !151, i64 0}
!160 = !{!"Record", !151, i64 0, !76, i64 8, !76, i64 12, !76, i64 16, !77, i64 20}
!161 = !DILocation(line: 248, column: 2, scope: !84)
!162 = !DILocation(line: 248, column: 10, scope: !84)
!163 = !DILocation(line: 248, column: 16, scope: !84, atomGroup: 11, atomRank: 1)
!164 = !{!160, !76, i64 8}
!165 = !DILocation(line: 249, column: 2, scope: !84)
!166 = !DILocation(line: 249, column: 10, scope: !84)
!167 = !DILocation(line: 249, column: 19, scope: !84, atomGroup: 12, atomRank: 1)
!168 = !{!160, !76, i64 12}
!169 = !DILocation(line: 250, column: 2, scope: !84)
!170 = !DILocation(line: 250, column: 10, scope: !84)
!171 = !DILocation(line: 250, column: 18, scope: !84, atomGroup: 13, atomRank: 1)
!172 = !{!160, !76, i64 16}
!173 = !DILocation(line: 251, column: 9, scope: !84)
!174 = !DILocation(line: 251, column: 17, scope: !84)
!175 = !DILocation(line: 251, column: 2, scope: !84)
!176 = !DILocation(line: 253, column: 9, scope: !84)
!177 = !DILocation(line: 253, column: 2, scope: !84)
!178 = !DILocation(line: 255, column: 19, scope: !84, atomGroup: 14, atomRank: 1)
!179 = !DILocation(line: 261, column: 14, scope: !84, atomGroup: 15, atomRank: 2)
!180 = !DILocation(line: 261, column: 12, scope: !84, atomGroup: 15, atomRank: 1)
!181 = !DILocation(line: 269, column: 9, scope: !182, atomGroup: 16, atomRank: 1)
!182 = distinct !DILexicalBlock(scope: !84, file: !3, line: 269, column: 2)
!183 = !DILocation(line: 269, column: 7, scope: !182)
!184 = !DILocation(line: 269, column: 14, scope: !185)
!185 = distinct !DILexicalBlock(scope: !182, file: !3, line: 269, column: 2)
!186 = !DILocation(line: 269, column: 16, scope: !185, atomGroup: 17, atomRank: 1)
!187 = !DILocation(line: 269, column: 2, scope: !182, atomGroup: 18, atomRank: 1)
!188 = !DILocation(line: 271, column: 3, scope: !189)
!189 = distinct !DILexicalBlock(scope: !185, file: !3, line: 270, column: 2)
!190 = !DILocation(line: 272, column: 3, scope: !189)
!191 = !DILocation(line: 273, column: 11, scope: !189, atomGroup: 19, atomRank: 1)
!192 = !DILocation(line: 274, column: 11, scope: !189, atomGroup: 20, atomRank: 1)
!193 = !DILocation(line: 275, column: 10, scope: !189)
!194 = !DILocation(line: 275, column: 3, scope: !189)
!195 = !DILocation(line: 276, column: 11, scope: !189, atomGroup: 21, atomRank: 1)
!196 = !DILocation(line: 277, column: 22, scope: !189)
!197 = !DILocation(line: 277, column: 34, scope: !189)
!198 = !DILocation(line: 277, column: 16, scope: !189)
!199 = !DILocation(line: 277, column: 14, scope: !189)
!200 = !DILocation(line: 277, column: 14, scope: !189, atomGroup: 22, atomRank: 3)
!201 = !DILocation(line: 277, column: 14, scope: !189, atomGroup: 22, atomRank: 2)
!202 = !DILocation(line: 277, column: 12, scope: !189, atomGroup: 22, atomRank: 1)
!203 = !DILocation(line: 278, column: 3, scope: !189)
!204 = !DILocation(line: 278, column: 10, scope: !189)
!205 = !DILocation(line: 278, column: 20, scope: !189)
!206 = !DILocation(line: 278, column: 18, scope: !189, atomGroup: 23, atomRank: 1)
!207 = !DILocation(line: 278, column: 3, scope: !189, atomGroup: 24, atomRank: 1)
!208 = !DILocation(line: 280, column: 18, scope: !209)
!209 = distinct !DILexicalBlock(scope: !189, file: !3, line: 279, column: 3)
!210 = !DILocation(line: 280, column: 16, scope: !209)
!211 = !DILocation(line: 280, column: 28, scope: !209)
!212 = !DILocation(line: 280, column: 26, scope: !209, atomGroup: 25, atomRank: 2)
!213 = !DILocation(line: 280, column: 12, scope: !209, atomGroup: 25, atomRank: 1)
!214 = !DILocation(line: 281, column: 10, scope: !209)
!215 = !DILocation(line: 281, column: 19, scope: !209)
!216 = !DILocation(line: 281, column: 4, scope: !209)
!217 = !DILocation(line: 282, column: 4, scope: !209)
!218 = !DILocation(line: 282, column: 4, scope: !209, atomGroup: 26, atomRank: 2)
!219 = !DILocation(line: 282, column: 4, scope: !209, atomGroup: 26, atomRank: 1)
!220 = distinct !{!220, !203, !221, !143}
!221 = !DILocation(line: 283, column: 3, scope: !189)
!222 = !DILocation(line: 284, column: 33, scope: !189)
!223 = !DILocation(line: 284, column: 42, scope: !189)
!224 = !DILocation(line: 284, column: 3, scope: !189)
!225 = !DILocation(line: 285, column: 9, scope: !189)
!226 = !DILocation(line: 285, column: 3, scope: !189)
!227 = !DILocation(line: 286, column: 18, scope: !228, atomGroup: 27, atomRank: 1)
!228 = distinct !DILexicalBlock(scope: !189, file: !3, line: 286, column: 3)
!229 = !{!77, !77, i64 0}
!230 = !DILocation(line: 286, column: 8, scope: !228)
!231 = !DILocation(line: 286, column: 25, scope: !232)
!232 = distinct !DILexicalBlock(scope: !228, file: !3, line: 286, column: 3)
!233 = !DILocation(line: 286, column: 38, scope: !232)
!234 = !DILocation(line: 286, column: 35, scope: !232, atomGroup: 28, atomRank: 1)
!235 = !DILocation(line: 286, column: 3, scope: !228, atomGroup: 29, atomRank: 1)
!236 = !DILocation(line: 287, column: 8, scope: !237)
!237 = distinct !DILexicalBlock(scope: !232, file: !3, line: 287, column: 8)
!238 = !DILocation(line: 287, column: 25, scope: !237)
!239 = !DILocation(line: 287, column: 19, scope: !237)
!240 = !DILocation(line: 287, column: 16, scope: !237, atomGroup: 30, atomRank: 2)
!241 = !DILocation(line: 287, column: 16, scope: !237, atomGroup: 30, atomRank: 1)
!242 = !DILocation(line: 288, column: 5, scope: !237)
!243 = !DILocation(line: 287, column: 39, scope: !237, atomGroup: 32, atomRank: 1)
!244 = !DILocation(line: 286, column: 49, scope: !232)
!245 = !DILocation(line: 286, column: 49, scope: !232, atomGroup: 31, atomRank: 2)
!246 = !DILocation(line: 286, column: 49, scope: !232, atomGroup: 31, atomRank: 1)
!247 = !DILocation(line: 286, column: 3, scope: !232)
!248 = distinct !{!248, !249, !250, !143}
!249 = !DILocation(line: 286, column: 3, scope: !228)
!250 = !DILocation(line: 288, column: 27, scope: !228)
!251 = !DILocation(line: 289, column: 13, scope: !189)
!252 = !DILocation(line: 289, column: 23, scope: !189)
!253 = !DILocation(line: 289, column: 21, scope: !189, atomGroup: 33, atomRank: 2)
!254 = !DILocation(line: 289, column: 11, scope: !189, atomGroup: 33, atomRank: 1)
!255 = !DILocation(line: 290, column: 13, scope: !189)
!256 = !DILocation(line: 290, column: 23, scope: !189)
!257 = !DILocation(line: 290, column: 21, scope: !189, atomGroup: 34, atomRank: 2)
!258 = !DILocation(line: 290, column: 11, scope: !189, atomGroup: 34, atomRank: 1)
!259 = !DILocation(line: 291, column: 18, scope: !189)
!260 = !DILocation(line: 291, column: 28, scope: !189)
!261 = !DILocation(line: 291, column: 26, scope: !189)
!262 = !DILocation(line: 291, column: 15, scope: !189)
!263 = !DILocation(line: 291, column: 39, scope: !189)
!264 = !DILocation(line: 291, column: 37, scope: !189, atomGroup: 35, atomRank: 2)
!265 = !DILocation(line: 291, column: 11, scope: !189, atomGroup: 35, atomRank: 1)
!266 = !DILocation(line: 292, column: 3, scope: !189)
!267 = !DILocation(line: 293, column: 2, scope: !189, atomGroup: 37, atomRank: 1)
!268 = !DILocation(line: 269, column: 25, scope: !185)
!269 = !DILocation(line: 269, column: 25, scope: !185, atomGroup: 36, atomRank: 2)
!270 = !DILocation(line: 269, column: 25, scope: !185, atomGroup: 36, atomRank: 1)
!271 = !DILocation(line: 269, column: 2, scope: !185)
!272 = distinct !{!272, !273, !274, !143}
!273 = !DILocation(line: 269, column: 2, scope: !182)
!274 = !DILocation(line: 293, column: 2, scope: !182)
!275 = !DILocation(line: 327, column: 1, scope: !84)
!276 = !DILocation(line: 327, column: 1, scope: !84, atomGroup: 38, atomRank: 2)
!277 = !DILocation(line: 327, column: 1, scope: !84, atomGroup: 38, atomRank: 1)
!278 = !DISubprogram(name: "clock", scope: !279, file: !279, line: 81, type: !280, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!279 = !DIFile(filename: "/usr/include/time.h", directory: "", checksumkind: CSK_MD5, checksum: "76901d42113d78fcd31949a25b853122")
!280 = !DISubroutineType(types: !281)
!281 = !{!282}
!282 = !DIDerivedType(tag: DW_TAG_typedef, name: "clock_t", file: !283, line: 7, baseType: !284)
!283 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/clock_t.h", directory: "", checksumkind: CSK_MD5, checksum: "1aade99fd778d1551600c7ca1410b9f1")
!284 = !DIDerivedType(tag: DW_TAG_typedef, name: "__clock_t", file: !285, line: 156, baseType: !96)
!285 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!286 = !DISubprogram(name: "malloc", scope: !287, file: !287, line: 676, type: !288, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!287 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!288 = !DISubroutineType(types: !289)
!289 = !{!33, !290}
!290 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !291, line: 18, baseType: !292)
!291 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!292 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!293 = !DISubprogram(name: "strcpy", scope: !294, file: !294, line: 156, type: !295, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!294 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!295 = !DISubroutineType(types: !296)
!296 = !{!297, !298, !299}
!297 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!298 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !297)
!299 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !300)
!300 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !301, size: 64)
!301 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !30)
!302 = distinct !DISubprogram(name: "Proc1", scope: !3, file: !3, line: 329, type: !303, scopeLine: 331, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !305, keyInstructions: true)
!303 = !DISubroutineType(types: !304)
!304 = !{!26, !14}
!305 = !{!306}
!306 = !DILocalVariable(name: "PtrParIn", arg: 1, scope: !302, file: !3, line: 330, type: !14)
!307 = !DILocation(line: 330, column: 15, scope: !302)
!308 = !DILocation(line: 335, column: 2, scope: !302)
!309 = !DILocation(line: 335, column: 12, scope: !302)
!310 = !DILocation(line: 335, column: 20, scope: !302, atomGroup: 1, atomRank: 1)
!311 = !DILocation(line: 336, column: 23, scope: !302)
!312 = !DILocation(line: 336, column: 33, scope: !302)
!313 = !DILocation(line: 336, column: 33, scope: !302, atomGroup: 2, atomRank: 2)
!314 = !DILocation(line: 336, column: 2, scope: !302)
!315 = !DILocation(line: 336, column: 13, scope: !302)
!316 = !DILocation(line: 336, column: 21, scope: !302, atomGroup: 2, atomRank: 1)
!317 = !DILocation(line: 337, column: 23, scope: !302)
!318 = !DILocation(line: 337, column: 33, scope: !302)
!319 = !DILocation(line: 337, column: 33, scope: !302, atomGroup: 3, atomRank: 2)
!320 = !DILocation(line: 337, column: 2, scope: !302)
!321 = !DILocation(line: 337, column: 13, scope: !302)
!322 = !DILocation(line: 337, column: 21, scope: !302, atomGroup: 3, atomRank: 1)
!323 = !DILocation(line: 351, column: 1, scope: !302, atomGroup: 4, atomRank: 2)
!324 = !DILocation(line: 351, column: 1, scope: !302, atomGroup: 4, atomRank: 1)
!325 = distinct !DISubprogram(name: "Proc2", scope: !3, file: !3, line: 353, type: !326, scopeLine: 355, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !329, keyInstructions: true)
!326 = !DISubroutineType(types: !327)
!327 = !{!26, !328}
!328 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!329 = !{!330, !331, !332}
!330 = !DILocalVariable(name: "IntParIO", arg: 1, scope: !325, file: !3, line: 354, type: !328)
!331 = !DILocalVariable(name: "IntLoc", scope: !325, file: !3, line: 356, type: !25)
!332 = !DILocalVariable(name: "EnumLoc", scope: !325, file: !3, line: 357, type: !22)
!333 = !{!334, !334, i64 0}
!334 = !{!"p1 int", !152, i64 0}
!335 = !DILocation(line: 354, column: 13, scope: !325)
!336 = !DILocation(line: 356, column: 6, scope: !325)
!337 = !DILocation(line: 356, column: 18, scope: !325)
!338 = !DILocation(line: 357, column: 6, scope: !325)
!339 = !DILocation(line: 357, column: 19, scope: !325)
!340 = !DILocation(line: 359, column: 12, scope: !325)
!341 = !DILocation(line: 359, column: 11, scope: !325)
!342 = !DILocation(line: 359, column: 21, scope: !325, atomGroup: 1, atomRank: 2)
!343 = !DILocation(line: 359, column: 9, scope: !325, atomGroup: 1, atomRank: 1)
!344 = !DILocation(line: 360, column: 2, scope: !325)
!345 = !DILocation(line: 362, column: 7, scope: !346)
!346 = distinct !DILexicalBlock(scope: !347, file: !3, line: 362, column: 7)
!347 = distinct !DILexicalBlock(scope: !348, file: !3, line: 361, column: 2)
!348 = distinct !DILexicalBlock(scope: !349, file: !3, line: 360, column: 2)
!349 = distinct !DILexicalBlock(scope: !325, file: !3, line: 360, column: 2)
!350 = !DILocation(line: 362, column: 17, scope: !346, atomGroup: 2, atomRank: 2)
!351 = !DILocation(line: 362, column: 17, scope: !346, atomGroup: 2, atomRank: 1)
!352 = !DILocation(line: 364, column: 4, scope: !353)
!353 = distinct !DILexicalBlock(scope: !346, file: !3, line: 363, column: 3)
!354 = !DILocation(line: 364, column: 4, scope: !353, atomGroup: 3, atomRank: 2)
!355 = !DILocation(line: 364, column: 4, scope: !353, atomGroup: 3, atomRank: 1)
!356 = !DILocation(line: 365, column: 16, scope: !353)
!357 = !DILocation(line: 365, column: 25, scope: !353)
!358 = !DILocation(line: 365, column: 23, scope: !353, atomGroup: 4, atomRank: 2)
!359 = !DILocation(line: 365, column: 5, scope: !353)
!360 = !DILocation(line: 365, column: 14, scope: !353, atomGroup: 4, atomRank: 1)
!361 = !DILocation(line: 366, column: 12, scope: !353, atomGroup: 5, atomRank: 1)
!362 = !DILocation(line: 367, column: 3, scope: !353)
!363 = !DILocation(line: 368, column: 7, scope: !364)
!364 = distinct !DILexicalBlock(scope: !347, file: !3, line: 368, column: 7)
!365 = !DILocation(line: 368, column: 15, scope: !364, atomGroup: 6, atomRank: 2)
!366 = !DILocation(line: 368, column: 15, scope: !364, atomGroup: 6, atomRank: 1)
!367 = !DILocation(line: 369, column: 4, scope: !364, atomGroup: 7, atomRank: 1)
!368 = !DILocation(line: 360, column: 2, scope: !348, atomGroup: 8, atomRank: 1)
!369 = distinct !{!369, !370, !371}
!370 = !DILocation(line: 360, column: 2, scope: !349)
!371 = !DILocation(line: 370, column: 2, scope: !349)
!372 = !DILocation(line: 371, column: 1, scope: !325)
!373 = !DILocation(line: 371, column: 1, scope: !325, atomGroup: 9, atomRank: 2)
!374 = !DILocation(line: 371, column: 1, scope: !325, atomGroup: 9, atomRank: 1)
!375 = distinct !DISubprogram(name: "Proc3", scope: !3, file: !3, line: 373, type: !376, scopeLine: 375, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !379, keyInstructions: true)
!376 = !DISubroutineType(types: !377)
!377 = !{!26, !378}
!378 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!379 = !{!380}
!380 = !DILocalVariable(name: "PtrParOut", arg: 1, scope: !375, file: !3, line: 374, type: !378)
!381 = !{!382, !382, i64 0}
!382 = !{!"p2 _ZTS6Record", !383, i64 0}
!383 = !{!"any p2 pointer", !152, i64 0}
!384 = !DILocation(line: 374, column: 12, scope: !375)
!385 = !DILocation(line: 376, column: 6, scope: !386)
!386 = distinct !DILexicalBlock(scope: !375, file: !3, line: 376, column: 6)
!387 = !DILocation(line: 376, column: 13, scope: !386, atomGroup: 1, atomRank: 2)
!388 = !DILocation(line: 376, column: 13, scope: !386, atomGroup: 1, atomRank: 1)
!389 = !DILocation(line: 377, column: 16, scope: !386)
!390 = !DILocation(line: 377, column: 24, scope: !386)
!391 = !DILocation(line: 377, column: 24, scope: !386, atomGroup: 2, atomRank: 2)
!392 = !DILocation(line: 377, column: 4, scope: !386)
!393 = !DILocation(line: 377, column: 14, scope: !386, atomGroup: 2, atomRank: 1)
!394 = !DILocation(line: 377, column: 3, scope: !386)
!395 = !DILocation(line: 379, column: 11, scope: !386, atomGroup: 3, atomRank: 1)
!396 = !DILocation(line: 380, column: 12, scope: !375)
!397 = !DILocation(line: 380, column: 22, scope: !375)
!398 = !DILocation(line: 380, column: 30, scope: !375)
!399 = !DILocation(line: 380, column: 2, scope: !375)
!400 = !DILocation(line: 381, column: 1, scope: !375, atomGroup: 4, atomRank: 2)
!401 = !DILocation(line: 381, column: 1, scope: !375, atomGroup: 4, atomRank: 1)
!402 = distinct !DISubprogram(name: "Proc4", scope: !3, file: !3, line: 383, type: !80, scopeLine: 384, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !403, keyInstructions: true)
!403 = !{!404}
!404 = !DILocalVariable(name: "BoolLoc", scope: !402, file: !3, line: 385, type: !45)
!405 = !DILocation(line: 385, column: 6, scope: !402)
!406 = !DILocation(line: 385, column: 14, scope: !402)
!407 = !DILocation(line: 387, column: 12, scope: !402)
!408 = !DILocation(line: 387, column: 22, scope: !402, atomGroup: 1, atomRank: 3)
!409 = !DILocation(line: 387, column: 22, scope: !402, atomGroup: 1, atomRank: 2)
!410 = !DILocation(line: 387, column: 10, scope: !402, atomGroup: 1, atomRank: 1)
!411 = !DILocation(line: 388, column: 13, scope: !402)
!412 = !DILocation(line: 388, column: 10, scope: !402)
!413 = !DILocation(line: 388, column: 10, scope: !402, atomGroup: 2, atomRank: 2)
!414 = !DILocation(line: 388, column: 10, scope: !402, atomGroup: 2, atomRank: 1)
!415 = !DILocation(line: 389, column: 12, scope: !402, atomGroup: 3, atomRank: 1)
!416 = !DILocation(line: 390, column: 1, scope: !402)
!417 = !DILocation(line: 390, column: 1, scope: !402, atomGroup: 4, atomRank: 2)
!418 = !DILocation(line: 390, column: 1, scope: !402, atomGroup: 4, atomRank: 1)
!419 = distinct !DISubprogram(name: "Proc5", scope: !3, file: !3, line: 392, type: !80, scopeLine: 393, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!420 = !DILocation(line: 394, column: 12, scope: !419, atomGroup: 1, atomRank: 1)
!421 = !DILocation(line: 395, column: 11, scope: !419, atomGroup: 2, atomRank: 1)
!422 = !DILocation(line: 396, column: 1, scope: !419, atomGroup: 3, atomRank: 2)
!423 = !DILocation(line: 396, column: 1, scope: !419, atomGroup: 3, atomRank: 1)
!424 = distinct !DISubprogram(name: "Proc6", scope: !3, file: !3, line: 400, type: !425, scopeLine: 403, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !428, keyInstructions: true)
!425 = !DISubroutineType(types: !426)
!426 = !{!26, !22, !427}
!427 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!428 = !{!429, !430}
!429 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !424, file: !3, line: 401, type: !22)
!430 = !DILocalVariable(name: "EnumParOut", arg: 2, scope: !424, file: !3, line: 402, type: !427)
!431 = !DILocation(line: 401, column: 17, scope: !424)
!432 = !{!152, !152, i64 0}
!433 = !DILocation(line: 402, column: 18, scope: !424)
!434 = !DILocation(line: 404, column: 16, scope: !424, atomGroup: 1, atomRank: 2)
!435 = !DILocation(line: 404, column: 3, scope: !424)
!436 = !DILocation(line: 404, column: 14, scope: !424, atomGroup: 1, atomRank: 1)
!437 = !DILocation(line: 405, column: 14, scope: !438)
!438 = distinct !DILexicalBlock(scope: !424, file: !3, line: 405, column: 6)
!439 = !DILocation(line: 405, column: 8, scope: !438)
!440 = !DILocation(line: 405, column: 8, scope: !438, atomGroup: 2, atomRank: 2)
!441 = !DILocation(line: 405, column: 6, scope: !438, atomGroup: 2, atomRank: 1)
!442 = !DILocation(line: 406, column: 4, scope: !438)
!443 = !DILocation(line: 406, column: 15, scope: !438, atomGroup: 3, atomRank: 1)
!444 = !DILocation(line: 406, column: 3, scope: !438)
!445 = !DILocation(line: 407, column: 10, scope: !424, atomGroup: 4, atomRank: 2)
!446 = !DILocation(line: 407, column: 2, scope: !424, atomGroup: 4, atomRank: 1)
!447 = !DILocation(line: 409, column: 16, scope: !448)
!448 = distinct !DILexicalBlock(scope: !424, file: !3, line: 408, column: 2)
!449 = !DILocation(line: 409, column: 27, scope: !448, atomGroup: 5, atomRank: 1)
!450 = !DILocation(line: 409, column: 37, scope: !448, atomGroup: 6, atomRank: 1)
!451 = !DILocation(line: 410, column: 19, scope: !452)
!452 = distinct !DILexicalBlock(scope: !448, file: !3, line: 410, column: 19)
!453 = !DILocation(line: 410, column: 27, scope: !452, atomGroup: 7, atomRank: 2)
!454 = !DILocation(line: 410, column: 27, scope: !452, atomGroup: 7, atomRank: 1)
!455 = !DILocation(line: 410, column: 35, scope: !452)
!456 = !DILocation(line: 410, column: 46, scope: !452, atomGroup: 8, atomRank: 1)
!457 = !DILocation(line: 410, column: 34, scope: !452)
!458 = !DILocation(line: 411, column: 10, scope: !452)
!459 = !DILocation(line: 411, column: 21, scope: !452, atomGroup: 9, atomRank: 1)
!460 = !DILocation(line: 412, column: 4, scope: !448, atomGroup: 10, atomRank: 1)
!461 = !DILocation(line: 413, column: 16, scope: !448)
!462 = !DILocation(line: 413, column: 27, scope: !448, atomGroup: 11, atomRank: 1)
!463 = !DILocation(line: 413, column: 37, scope: !448, atomGroup: 12, atomRank: 1)
!464 = !DILocation(line: 415, column: 16, scope: !448)
!465 = !DILocation(line: 415, column: 27, scope: !448, atomGroup: 13, atomRank: 1)
!466 = !DILocation(line: 416, column: 2, scope: !448)
!467 = !DILocation(line: 417, column: 1, scope: !424, atomGroup: 14, atomRank: 2)
!468 = !DILocation(line: 417, column: 1, scope: !424, atomGroup: 14, atomRank: 1)
!469 = distinct !DISubprogram(name: "Proc7", scope: !3, file: !3, line: 419, type: !470, scopeLine: 423, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !472, keyInstructions: true)
!470 = !DISubroutineType(types: !471)
!471 = !{!26, !25, !25, !328}
!472 = !{!473, !474, !475, !476}
!473 = !DILocalVariable(name: "IntParI1", arg: 1, scope: !469, file: !3, line: 420, type: !25)
!474 = !DILocalVariable(name: "IntParI2", arg: 2, scope: !469, file: !3, line: 421, type: !25)
!475 = !DILocalVariable(name: "IntParOut", arg: 3, scope: !469, file: !3, line: 422, type: !328)
!476 = !DILocalVariable(name: "IntLoc", scope: !469, file: !3, line: 424, type: !25)
!477 = !DILocation(line: 420, column: 12, scope: !469)
!478 = !DILocation(line: 421, column: 12, scope: !469)
!479 = !DILocation(line: 422, column: 13, scope: !469)
!480 = !DILocation(line: 424, column: 6, scope: !469)
!481 = !DILocation(line: 424, column: 17, scope: !469)
!482 = !DILocation(line: 426, column: 11, scope: !469)
!483 = !DILocation(line: 426, column: 20, scope: !469, atomGroup: 1, atomRank: 2)
!484 = !DILocation(line: 426, column: 9, scope: !469, atomGroup: 1, atomRank: 1)
!485 = !DILocation(line: 427, column: 15, scope: !469)
!486 = !DILocation(line: 427, column: 26, scope: !469)
!487 = !DILocation(line: 427, column: 24, scope: !469, atomGroup: 2, atomRank: 2)
!488 = !DILocation(line: 427, column: 3, scope: !469)
!489 = !DILocation(line: 427, column: 13, scope: !469, atomGroup: 2, atomRank: 1)
!490 = !DILocation(line: 428, column: 1, scope: !469)
!491 = !DILocation(line: 428, column: 1, scope: !469, atomGroup: 3, atomRank: 2)
!492 = !DILocation(line: 428, column: 1, scope: !469, atomGroup: 3, atomRank: 1)
!493 = distinct !DISubprogram(name: "Proc8", scope: !3, file: !3, line: 430, type: !494, scopeLine: 435, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !498, keyInstructions: true)
!494 = !DISubroutineType(types: !495)
!495 = !{!26, !496, !497, !25, !25}
!496 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!497 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !53, size: 64)
!498 = !{!499, !500, !501, !502, !503, !504}
!499 = !DILocalVariable(name: "Array1Par", arg: 1, scope: !493, file: !3, line: 431, type: !496)
!500 = !DILocalVariable(name: "Array2Par", arg: 2, scope: !493, file: !3, line: 432, type: !497)
!501 = !DILocalVariable(name: "IntParI1", arg: 3, scope: !493, file: !3, line: 433, type: !25)
!502 = !DILocalVariable(name: "IntParI2", arg: 4, scope: !493, file: !3, line: 434, type: !25)
!503 = !DILocalVariable(name: "IntLoc", scope: !493, file: !3, line: 436, type: !25)
!504 = !DILocalVariable(name: "IntIndex", scope: !493, file: !3, line: 437, type: !25)
!505 = !DILocation(line: 431, column: 11, scope: !493)
!506 = !DILocation(line: 432, column: 11, scope: !493)
!507 = !DILocation(line: 433, column: 12, scope: !493)
!508 = !DILocation(line: 434, column: 12, scope: !493)
!509 = !DILocation(line: 436, column: 6, scope: !493)
!510 = !DILocation(line: 436, column: 17, scope: !493)
!511 = !DILocation(line: 437, column: 6, scope: !493)
!512 = !DILocation(line: 437, column: 17, scope: !493)
!513 = !DILocation(line: 439, column: 11, scope: !493)
!514 = !DILocation(line: 439, column: 20, scope: !493, atomGroup: 1, atomRank: 2)
!515 = !DILocation(line: 439, column: 9, scope: !493, atomGroup: 1, atomRank: 1)
!516 = !DILocation(line: 440, column: 22, scope: !493, atomGroup: 2, atomRank: 2)
!517 = !DILocation(line: 440, column: 2, scope: !493)
!518 = !DILocation(line: 440, column: 12, scope: !493)
!519 = !DILocation(line: 440, column: 20, scope: !493, atomGroup: 2, atomRank: 1)
!520 = !DILocation(line: 441, column: 24, scope: !493)
!521 = !DILocation(line: 441, column: 34, scope: !493)
!522 = !DILocation(line: 441, column: 24, scope: !493, atomGroup: 3, atomRank: 2)
!523 = !DILocation(line: 441, column: 2, scope: !493)
!524 = !DILocation(line: 441, column: 12, scope: !493)
!525 = !DILocation(line: 441, column: 18, scope: !493)
!526 = !DILocation(line: 441, column: 22, scope: !493, atomGroup: 3, atomRank: 1)
!527 = !DILocation(line: 442, column: 25, scope: !493, atomGroup: 4, atomRank: 2)
!528 = !DILocation(line: 442, column: 2, scope: !493)
!529 = !DILocation(line: 442, column: 12, scope: !493)
!530 = !DILocation(line: 442, column: 18, scope: !493)
!531 = !DILocation(line: 442, column: 23, scope: !493, atomGroup: 4, atomRank: 1)
!532 = !DILocation(line: 443, column: 18, scope: !533, atomGroup: 5, atomRank: 2)
!533 = distinct !DILexicalBlock(scope: !493, file: !3, line: 443, column: 2)
!534 = !DILocation(line: 443, column: 16, scope: !533, atomGroup: 5, atomRank: 1)
!535 = !DILocation(line: 443, column: 7, scope: !533)
!536 = !DILocation(line: 443, column: 26, scope: !537)
!537 = distinct !DILexicalBlock(scope: !533, file: !3, line: 443, column: 2)
!538 = !DILocation(line: 443, column: 39, scope: !537)
!539 = !DILocation(line: 443, column: 45, scope: !537)
!540 = !DILocation(line: 443, column: 35, scope: !537, atomGroup: 6, atomRank: 1)
!541 = !DILocation(line: 443, column: 2, scope: !533, atomGroup: 7, atomRank: 1)
!542 = !DILocation(line: 444, column: 33, scope: !537, atomGroup: 8, atomRank: 2)
!543 = !DILocation(line: 444, column: 3, scope: !537)
!544 = !DILocation(line: 444, column: 13, scope: !537)
!545 = !DILocation(line: 444, column: 21, scope: !537)
!546 = !DILocation(line: 444, column: 31, scope: !537, atomGroup: 8, atomRank: 1)
!547 = !DILocation(line: 444, column: 3, scope: !537, atomGroup: 10, atomRank: 1)
!548 = !DILocation(line: 443, column: 50, scope: !537)
!549 = !DILocation(line: 443, column: 50, scope: !537, atomGroup: 9, atomRank: 2)
!550 = !DILocation(line: 443, column: 50, scope: !537, atomGroup: 9, atomRank: 1)
!551 = !DILocation(line: 443, column: 2, scope: !537)
!552 = distinct !{!552, !553, !554, !143}
!553 = !DILocation(line: 443, column: 2, scope: !533)
!554 = !DILocation(line: 444, column: 33, scope: !533)
!555 = !DILocation(line: 445, column: 4, scope: !493)
!556 = !DILocation(line: 445, column: 14, scope: !493)
!557 = !DILocation(line: 445, column: 22, scope: !493)
!558 = !DILocation(line: 445, column: 28, scope: !493)
!559 = !DILocation(line: 445, column: 2, scope: !493)
!560 = !DILocation(line: 445, column: 2, scope: !493, atomGroup: 11, atomRank: 2)
!561 = !DILocation(line: 445, column: 2, scope: !493, atomGroup: 11, atomRank: 1)
!562 = !DILocation(line: 446, column: 33, scope: !493)
!563 = !DILocation(line: 446, column: 43, scope: !493)
!564 = !DILocation(line: 446, column: 33, scope: !493, atomGroup: 12, atomRank: 2)
!565 = !DILocation(line: 446, column: 2, scope: !493)
!566 = !DILocation(line: 446, column: 12, scope: !493)
!567 = !DILocation(line: 446, column: 18, scope: !493)
!568 = !DILocation(line: 446, column: 23, scope: !493)
!569 = !DILocation(line: 446, column: 31, scope: !493, atomGroup: 12, atomRank: 1)
!570 = !DILocation(line: 447, column: 10, scope: !493, atomGroup: 13, atomRank: 1)
!571 = !DILocation(line: 448, column: 1, scope: !493)
!572 = !DILocation(line: 448, column: 1, scope: !493, atomGroup: 14, atomRank: 2)
!573 = !DILocation(line: 448, column: 1, scope: !493, atomGroup: 14, atomRank: 1)
!574 = distinct !DISubprogram(name: "Func1", scope: !3, file: !3, line: 450, type: !575, scopeLine: 453, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !578, keyInstructions: true)
!575 = !DISubroutineType(types: !576)
!576 = !{!22, !577, !577}
!577 = !DIDerivedType(tag: DW_TAG_typedef, name: "CapitalLetter", file: !3, line: 139, baseType: !30)
!578 = !{!579, !580, !581, !582}
!579 = !DILocalVariable(name: "CharPar1", arg: 1, scope: !574, file: !3, line: 451, type: !577)
!580 = !DILocalVariable(name: "CharPar2", arg: 2, scope: !574, file: !3, line: 452, type: !577)
!581 = !DILocalVariable(name: "CharLoc1", scope: !574, file: !3, line: 454, type: !577)
!582 = !DILocalVariable(name: "CharLoc2", scope: !574, file: !3, line: 455, type: !577)
!583 = !DILocation(line: 451, column: 15, scope: !574)
!584 = !DILocation(line: 452, column: 15, scope: !574)
!585 = !DILocation(line: 454, column: 6, scope: !574)
!586 = !DILocation(line: 454, column: 20, scope: !574)
!587 = !DILocation(line: 455, column: 6, scope: !574)
!588 = !DILocation(line: 455, column: 20, scope: !574)
!589 = !DILocation(line: 457, column: 13, scope: !574, atomGroup: 1, atomRank: 2)
!590 = !DILocation(line: 457, column: 11, scope: !574, atomGroup: 1, atomRank: 1)
!591 = !DILocation(line: 458, column: 13, scope: !574, atomGroup: 2, atomRank: 2)
!592 = !DILocation(line: 458, column: 11, scope: !574, atomGroup: 2, atomRank: 1)
!593 = !DILocation(line: 459, column: 6, scope: !594)
!594 = distinct !DILexicalBlock(scope: !574, file: !3, line: 459, column: 6)
!595 = !DILocation(line: 459, column: 18, scope: !594)
!596 = !DILocation(line: 459, column: 15, scope: !594, atomGroup: 3, atomRank: 2)
!597 = !DILocation(line: 459, column: 15, scope: !594, atomGroup: 3, atomRank: 1)
!598 = !DILocation(line: 460, column: 3, scope: !594, atomGroup: 4, atomRank: 1)
!599 = !DILocation(line: 462, column: 3, scope: !594, atomGroup: 5, atomRank: 1)
!600 = !DILocation(line: 463, column: 1, scope: !574)
!601 = !DILocation(line: 463, column: 1, scope: !574, atomGroup: 6, atomRank: 2)
!602 = !DILocation(line: 463, column: 1, scope: !574, atomGroup: 6, atomRank: 1)
!603 = distinct !DISubprogram(name: "Func2", scope: !3, file: !3, line: 465, type: !604, scopeLine: 468, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !606, keyInstructions: true)
!604 = !DISubroutineType(types: !605)
!605 = !{!45, !297, !297}
!606 = !{!607, !608, !609, !611}
!607 = !DILocalVariable(name: "StrParI1", arg: 1, scope: !603, file: !3, line: 466, type: !297)
!608 = !DILocalVariable(name: "StrParI2", arg: 2, scope: !603, file: !3, line: 467, type: !297)
!609 = !DILocalVariable(name: "IntLoc", scope: !603, file: !3, line: 469, type: !610)
!610 = !DIDerivedType(tag: DW_TAG_typedef, name: "OneToThirty", file: !3, line: 137, baseType: !26)
!611 = !DILocalVariable(name: "CharLoc", scope: !603, file: !3, line: 470, type: !577)
!612 = !{!613, !613, i64 0}
!613 = !{!"p1 omnipotent char", !152, i64 0}
!614 = !DILocation(line: 466, column: 10, scope: !603)
!615 = !DILocation(line: 467, column: 10, scope: !603)
!616 = !DILocation(line: 469, column: 6, scope: !603)
!617 = !DILocation(line: 469, column: 19, scope: !603)
!618 = !DILocation(line: 470, column: 6, scope: !603)
!619 = !DILocation(line: 470, column: 20, scope: !603)
!620 = !DILocation(line: 472, column: 9, scope: !603, atomGroup: 1, atomRank: 1)
!621 = !DILocation(line: 473, column: 2, scope: !603)
!622 = !DILocation(line: 473, column: 9, scope: !603)
!623 = !DILocation(line: 473, column: 16, scope: !603, atomGroup: 2, atomRank: 1)
!624 = !DILocation(line: 473, column: 2, scope: !603, atomGroup: 3, atomRank: 1)
!625 = !DILocation(line: 474, column: 13, scope: !626)
!626 = distinct !DILexicalBlock(scope: !603, file: !3, line: 474, column: 7)
!627 = !DILocation(line: 474, column: 22, scope: !626)
!628 = !DILocation(line: 474, column: 31, scope: !626)
!629 = !DILocation(line: 474, column: 40, scope: !626)
!630 = !DILocation(line: 474, column: 46, scope: !626)
!631 = !DILocation(line: 474, column: 7, scope: !626)
!632 = !DILocation(line: 474, column: 51, scope: !626, atomGroup: 4, atomRank: 2)
!633 = !DILocation(line: 474, column: 51, scope: !626, atomGroup: 4, atomRank: 1)
!634 = !DILocation(line: 476, column: 12, scope: !635, atomGroup: 5, atomRank: 1)
!635 = distinct !DILexicalBlock(scope: !626, file: !3, line: 475, column: 3)
!636 = !DILocation(line: 477, column: 4, scope: !635)
!637 = !DILocation(line: 477, column: 4, scope: !635, atomGroup: 6, atomRank: 2)
!638 = !DILocation(line: 477, column: 4, scope: !635, atomGroup: 6, atomRank: 1)
!639 = !DILocation(line: 478, column: 3, scope: !635)
!640 = distinct !{!640, !621, !641, !143}
!641 = !DILocation(line: 478, column: 3, scope: !603)
!642 = !DILocation(line: 479, column: 6, scope: !643)
!643 = distinct !DILexicalBlock(scope: !603, file: !3, line: 479, column: 6)
!644 = !DILocation(line: 479, column: 14, scope: !643, atomGroup: 7, atomRank: 2)
!645 = !DILocation(line: 479, column: 21, scope: !643, atomGroup: 7, atomRank: 1)
!646 = !DILocation(line: 479, column: 24, scope: !643)
!647 = !DILocation(line: 479, column: 32, scope: !643, atomGroup: 8, atomRank: 2)
!648 = !DILocation(line: 479, column: 21, scope: !643, atomGroup: 8, atomRank: 1)
!649 = !DILocation(line: 480, column: 10, scope: !643, atomGroup: 9, atomRank: 1)
!650 = !DILocation(line: 480, column: 3, scope: !643)
!651 = !DILocation(line: 481, column: 6, scope: !652)
!652 = distinct !DILexicalBlock(scope: !603, file: !3, line: 481, column: 6)
!653 = !DILocation(line: 481, column: 14, scope: !652, atomGroup: 10, atomRank: 2)
!654 = !DILocation(line: 481, column: 14, scope: !652, atomGroup: 10, atomRank: 1)
!655 = !DILocation(line: 482, column: 3, scope: !652, atomGroup: 11, atomRank: 1)
!656 = !DILocation(line: 485, column: 14, scope: !657)
!657 = distinct !DILexicalBlock(scope: !658, file: !3, line: 485, column: 7)
!658 = distinct !DILexicalBlock(scope: !652, file: !3, line: 484, column: 2)
!659 = !DILocation(line: 485, column: 24, scope: !657)
!660 = !DILocation(line: 485, column: 7, scope: !657)
!661 = !DILocation(line: 485, column: 34, scope: !657, atomGroup: 12, atomRank: 2)
!662 = !DILocation(line: 485, column: 34, scope: !657, atomGroup: 12, atomRank: 1)
!663 = !DILocation(line: 487, column: 11, scope: !664)
!664 = distinct !DILexicalBlock(scope: !657, file: !3, line: 486, column: 3)
!665 = !DILocation(line: 487, column: 11, scope: !664, atomGroup: 13, atomRank: 2)
!666 = !DILocation(line: 487, column: 11, scope: !664, atomGroup: 13, atomRank: 1)
!667 = !DILocation(line: 488, column: 4, scope: !664, atomGroup: 14, atomRank: 1)
!668 = !DILocation(line: 491, column: 4, scope: !657, atomGroup: 15, atomRank: 1)
!669 = !DILocation(line: 493, column: 1, scope: !603)
!670 = !DILocation(line: 493, column: 1, scope: !603, atomGroup: 16, atomRank: 2)
!671 = !DILocation(line: 493, column: 1, scope: !603, atomGroup: 16, atomRank: 1)
!672 = !DISubprogram(name: "strcmp", scope: !294, file: !294, line: 171, type: !673, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!673 = !DISubroutineType(types: !674)
!674 = !{!26, !300, !300}
!675 = distinct !DISubprogram(name: "Func3", scope: !3, file: !3, line: 495, type: !676, scopeLine: 497, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !678, keyInstructions: true)
!676 = !DISubroutineType(types: !677)
!677 = !{!45, !22}
!678 = !{!679, !680}
!679 = !DILocalVariable(name: "EnumParIn", arg: 1, scope: !675, file: !3, line: 496, type: !22)
!680 = !DILocalVariable(name: "EnumLoc", scope: !675, file: !3, line: 498, type: !22)
!681 = !DILocation(line: 496, column: 17, scope: !675)
!682 = !DILocation(line: 498, column: 6, scope: !675)
!683 = !DILocation(line: 498, column: 18, scope: !675)
!684 = !DILocation(line: 500, column: 12, scope: !675, atomGroup: 1, atomRank: 2)
!685 = !DILocation(line: 500, column: 10, scope: !675, atomGroup: 1, atomRank: 1)
!686 = !DILocation(line: 501, column: 6, scope: !687)
!687 = distinct !DILexicalBlock(scope: !675, file: !3, line: 501, column: 6)
!688 = !DILocation(line: 501, column: 14, scope: !687, atomGroup: 2, atomRank: 2)
!689 = !DILocation(line: 501, column: 14, scope: !687, atomGroup: 2, atomRank: 1)
!690 = !DILocation(line: 501, column: 25, scope: !687, atomGroup: 3, atomRank: 1)
!691 = !DILocation(line: 502, column: 2, scope: !675, atomGroup: 4, atomRank: 1)
!692 = !DILocation(line: 503, column: 1, scope: !675)
!693 = !DILocation(line: 503, column: 1, scope: !675, atomGroup: 5, atomRank: 2)
!694 = !DILocation(line: 503, column: 1, scope: !675, atomGroup: 5, atomRank: 1)
