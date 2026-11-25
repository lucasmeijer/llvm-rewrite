; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.ht_node = type { ptr, i32, ptr }
%struct.ht_ht = type { i32, ptr, i32, ptr, i32 }

@.str = private unnamed_addr constant [15 x i8] c"malloc ht_node\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [14 x i8] c"strdup newkey\00", align 1, !dbg !7
@ht_prime_list = internal global [28 x i64] [i64 53, i64 97, i64 193, i64 389, i64 769, i64 1543, i64 3079, i64 6151, i64 12289, i64 24593, i64 49157, i64 98317, i64 196613, i64 393241, i64 786433, i64 1572869, i64 3145739, i64 6291469, i64 12582917, i64 25165843, i64 50331653, i64 100663319, i64 201326611, i64 402653189, i64 805306457, i64 1610612741, i64 3221225473, i64 4294967291], align 16, !dbg !12
@.str.2 = private unnamed_addr constant [3 x i8] c"%x\00", align 1, !dbg !37
@.str.3 = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !42
@.str.4 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !44

; Function Attrs: nounwind uwtable
define dso_local ptr @ht_node_create(ptr noundef %0) #0 !dbg !64 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !71
    #dbg_declare(ptr %2, !68, !DIExpression(), !74)
  call void @llvm.lifetime.start.p0(ptr %3) #10, !dbg !75
    #dbg_declare(ptr %3, !69, !DIExpression(), !76)
  call void @llvm.lifetime.start.p0(ptr %4) #10, !dbg !77
    #dbg_declare(ptr %4, !70, !DIExpression(), !78)
  %5 = call noalias ptr @malloc(i64 noundef 24) #11, !dbg !79
  store ptr %5, ptr %4, align 8, !dbg !81, !tbaa !82
  %6 = icmp eq ptr %5, null, !dbg !84
  br i1 %6, label %7, label %8, !dbg !85

7:                                                ; preds = %1
  call void @perror(ptr noundef @.str) #12, !dbg !86
  call void @exit(i32 noundef 1) #13, !dbg !88
  unreachable, !dbg !88

8:                                                ; preds = %1
  %9 = load ptr, ptr %2, align 8, !dbg !89, !tbaa !71
  %10 = call noalias ptr @strdup(ptr noundef %9) #10, !dbg !91
  store ptr %10, ptr %3, align 8, !dbg !92, !tbaa !71
  %11 = icmp eq ptr %10, null, !dbg !93
  br i1 %11, label %12, label %13, !dbg !94

12:                                               ; preds = %8
  call void @perror(ptr noundef @.str.1) #12, !dbg !95
  call void @exit(i32 noundef 1) #13, !dbg !97
  unreachable, !dbg !97

13:                                               ; preds = %8
  %14 = load ptr, ptr %3, align 8, !dbg !98, !tbaa !71
  %15 = load ptr, ptr %4, align 8, !dbg !99, !tbaa !82
  %16 = getelementptr inbounds nuw %struct.ht_node, ptr %15, i32 0, i32 0, !dbg !100
  store ptr %14, ptr %16, align 8, !dbg !101, !tbaa !102
  %17 = load ptr, ptr %4, align 8, !dbg !104, !tbaa !82
  %18 = getelementptr inbounds nuw %struct.ht_node, ptr %17, i32 0, i32 1, !dbg !105
  store i32 0, ptr %18, align 8, !dbg !106, !tbaa !107
  %19 = load ptr, ptr %4, align 8, !dbg !108, !tbaa !82
  %20 = getelementptr inbounds nuw %struct.ht_node, ptr %19, i32 0, i32 2, !dbg !109
  store ptr null, ptr %20, align 8, !dbg !110, !tbaa !111
  %21 = load ptr, ptr %4, align 8, !dbg !112, !tbaa !82
  call void @llvm.lifetime.end.p0(ptr %4) #10, !dbg !113
  call void @llvm.lifetime.end.p0(ptr %3) #10, !dbg !113
  ret ptr %21, !dbg !114
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind allocsize(0)
declare !dbg !115 noalias ptr @malloc(i64 noundef) #2

; Function Attrs: cold
declare !dbg !121 void @perror(ptr noundef) #3

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #4

; Function Attrs: nounwind
declare !dbg !127 noalias ptr @strdup(ptr noundef) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local ptr @ht_create(i32 noundef %0) #0 !dbg !131 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4, !tbaa !138
    #dbg_declare(ptr %2, !135, !DIExpression(), !139)
  call void @llvm.lifetime.start.p0(ptr %3) #10, !dbg !140
    #dbg_declare(ptr %3, !136, !DIExpression(), !141)
  store i32 0, ptr %3, align 4, !dbg !142, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %4) #10, !dbg !143
    #dbg_declare(ptr %4, !137, !DIExpression(), !144)
  %5 = call noalias ptr @malloc(i64 noundef 40) #11, !dbg !145
  store ptr %5, ptr %4, align 8, !dbg !146, !tbaa !147
  br label %6, !dbg !149

6:                                                ; preds = %14, %1
  %7 = load i32, ptr %3, align 4, !dbg !150, !tbaa !138
  %8 = sext i32 %7 to i64, !dbg !151
  %9 = getelementptr inbounds [28 x i64], ptr @ht_prime_list, i64 0, i64 %8, !dbg !151
  %10 = load i64, ptr %9, align 8, !dbg !151, !tbaa !152
  %11 = load i32, ptr %2, align 4, !dbg !154, !tbaa !138
  %12 = sext i32 %11 to i64, !dbg !154
  %13 = icmp ult i64 %10, %12, !dbg !155
  br i1 %13, label %14, label %17, !dbg !156

14:                                               ; preds = %6
  %15 = load i32, ptr %3, align 4, !dbg !157, !tbaa !138
  %16 = add nsw i32 %15, 1, !dbg !159
  store i32 %16, ptr %3, align 4, !dbg !160, !tbaa !138
  br label %6, !dbg !149, !llvm.loop !161

17:                                               ; preds = %6
  %18 = load i32, ptr %3, align 4, !dbg !164, !tbaa !138
  %19 = sext i32 %18 to i64, !dbg !165
  %20 = getelementptr inbounds [28 x i64], ptr @ht_prime_list, i64 0, i64 %19, !dbg !165
  %21 = load i64, ptr %20, align 8, !dbg !166, !tbaa !152
  %22 = trunc i64 %21 to i32, !dbg !167
  %23 = load ptr, ptr %4, align 8, !dbg !168, !tbaa !147
  %24 = getelementptr inbounds nuw %struct.ht_ht, ptr %23, i32 0, i32 0, !dbg !169
  store i32 %22, ptr %24, align 8, !dbg !170, !tbaa !171
  %25 = load ptr, ptr %4, align 8, !dbg !175, !tbaa !147
  %26 = getelementptr inbounds nuw %struct.ht_ht, ptr %25, i32 0, i32 0, !dbg !176
  %27 = load i32, ptr %26, align 8, !dbg !176, !tbaa !171
  %28 = sext i32 %27 to i64, !dbg !175
  %29 = call noalias ptr @calloc(i64 noundef %28, i64 noundef 8) #14, !dbg !177
  %30 = load ptr, ptr %4, align 8, !dbg !178, !tbaa !147
  %31 = getelementptr inbounds nuw %struct.ht_ht, ptr %30, i32 0, i32 1, !dbg !179
  store ptr %29, ptr %31, align 8, !dbg !180, !tbaa !181
  %32 = load ptr, ptr %4, align 8, !dbg !182, !tbaa !147
  %33 = getelementptr inbounds nuw %struct.ht_ht, ptr %32, i32 0, i32 2, !dbg !183
  store i32 0, ptr %33, align 8, !dbg !184, !tbaa !185
  %34 = load ptr, ptr %4, align 8, !dbg !186, !tbaa !147
  %35 = getelementptr inbounds nuw %struct.ht_ht, ptr %34, i32 0, i32 3, !dbg !187
  store ptr null, ptr %35, align 8, !dbg !188, !tbaa !189
  %36 = load ptr, ptr %4, align 8, !dbg !190, !tbaa !147
  %37 = getelementptr inbounds nuw %struct.ht_ht, ptr %36, i32 0, i32 4, !dbg !191
  store i32 0, ptr %37, align 8, !dbg !192, !tbaa !193
  %38 = load ptr, ptr %4, align 8, !dbg !194, !tbaa !147
  call void @llvm.lifetime.end.p0(ptr %4) #10, !dbg !195
  call void @llvm.lifetime.end.p0(ptr %3) #10, !dbg !195
  ret ptr %38, !dbg !196
}

; Function Attrs: nounwind allocsize(0,1)
declare !dbg !197 noalias ptr @calloc(i64 noundef, i64 noundef) #6

; Function Attrs: nounwind uwtable
define dso_local void @ht_destroy(ptr noundef %0) #0 !dbg !200 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %2, align 8, !tbaa !147
    #dbg_declare(ptr %2, !204, !DIExpression(), !208)
  call void @llvm.lifetime.start.p0(ptr %3) #10, !dbg !209
    #dbg_declare(ptr %3, !205, !DIExpression(), !210)
  call void @llvm.lifetime.start.p0(ptr %4) #10, !dbg !209
    #dbg_declare(ptr %4, !206, !DIExpression(), !211)
  call void @llvm.lifetime.start.p0(ptr %5) #10, !dbg !212
    #dbg_declare(ptr %5, !207, !DIExpression(), !213)
  store i32 0, ptr %5, align 4, !dbg !214, !tbaa !138
  br label %6, !dbg !216

6:                                                ; preds = %33, %1
  %7 = load i32, ptr %5, align 4, !dbg !217, !tbaa !138
  %8 = load ptr, ptr %2, align 8, !dbg !219, !tbaa !147
  %9 = getelementptr inbounds nuw %struct.ht_ht, ptr %8, i32 0, i32 0, !dbg !220
  %10 = load i32, ptr %9, align 8, !dbg !220, !tbaa !171
  %11 = icmp slt i32 %7, %10, !dbg !221
  br i1 %11, label %12, label %36, !dbg !222

12:                                               ; preds = %6
  %13 = load ptr, ptr %2, align 8, !dbg !223, !tbaa !147
  %14 = getelementptr inbounds nuw %struct.ht_ht, ptr %13, i32 0, i32 1, !dbg !225
  %15 = load ptr, ptr %14, align 8, !dbg !225, !tbaa !181
  %16 = load i32, ptr %5, align 4, !dbg !226, !tbaa !138
  %17 = sext i32 %16 to i64, !dbg !223
  %18 = getelementptr inbounds ptr, ptr %15, i64 %17, !dbg !223
  %19 = load ptr, ptr %18, align 8, !dbg !227, !tbaa !82
  store ptr %19, ptr %4, align 8, !dbg !228, !tbaa !82
  br label %20, !dbg !229

20:                                               ; preds = %23, %12
  %21 = load ptr, ptr %4, align 8, !dbg !230, !tbaa !82
  %22 = icmp ne ptr %21, null, !dbg !231
  br i1 %22, label %23, label %32, !dbg !232

23:                                               ; preds = %20
  %24 = load ptr, ptr %4, align 8, !dbg !233, !tbaa !82
  store ptr %24, ptr %3, align 8, !dbg !235, !tbaa !82
  %25 = load ptr, ptr %4, align 8, !dbg !236, !tbaa !82
  %26 = getelementptr inbounds nuw %struct.ht_node, ptr %25, i32 0, i32 2, !dbg !237
  %27 = load ptr, ptr %26, align 8, !dbg !238, !tbaa !111
  store ptr %27, ptr %4, align 8, !dbg !239, !tbaa !82
  %28 = load ptr, ptr %3, align 8, !dbg !240, !tbaa !82
  %29 = getelementptr inbounds nuw %struct.ht_node, ptr %28, i32 0, i32 0, !dbg !241
  %30 = load ptr, ptr %29, align 8, !dbg !241, !tbaa !102
  call void @free(ptr noundef %30) #10, !dbg !242
  %31 = load ptr, ptr %3, align 8, !dbg !243, !tbaa !82
  call void @free(ptr noundef %31) #10, !dbg !244
  br label %20, !dbg !229, !llvm.loop !245

32:                                               ; preds = %20
  br label %33, !dbg !247

33:                                               ; preds = %32
  %34 = load i32, ptr %5, align 4, !dbg !248, !tbaa !138
  %35 = add nsw i32 %34, 1, !dbg !249
  store i32 %35, ptr %5, align 4, !dbg !250, !tbaa !138
  br label %6, !dbg !251, !llvm.loop !252

36:                                               ; preds = %6
  %37 = load ptr, ptr %2, align 8, !dbg !255, !tbaa !147
  %38 = getelementptr inbounds nuw %struct.ht_ht, ptr %37, i32 0, i32 1, !dbg !256
  %39 = load ptr, ptr %38, align 8, !dbg !256, !tbaa !181
  call void @free(ptr noundef %39) #10, !dbg !257
  %40 = load ptr, ptr %2, align 8, !dbg !258, !tbaa !147
  call void @free(ptr noundef %40) #10, !dbg !259
  call void @llvm.lifetime.end.p0(ptr %5) #10, !dbg !260
  call void @llvm.lifetime.end.p0(ptr %4) #10, !dbg !260
  call void @llvm.lifetime.end.p0(ptr %3) #10, !dbg !260
  ret void, !dbg !261
}

; Function Attrs: nounwind
declare !dbg !262 void @free(ptr noundef) #5

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !265 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca [32 x i8], align 16
  %10 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !138
    #dbg_declare(ptr %4, !269, !DIExpression(), !279)
  store ptr %1, ptr %5, align 8, !tbaa !280
    #dbg_declare(ptr %5, !270, !DIExpression(), !282)
  call void @llvm.lifetime.start.p0(ptr %6) #10, !dbg !283
    #dbg_declare(ptr %6, !271, !DIExpression(), !284)
  call void @llvm.lifetime.start.p0(ptr %7) #10, !dbg !283
    #dbg_declare(ptr %7, !272, !DIExpression(), !285)
  store i32 0, ptr %7, align 4, !dbg !286, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %8) #10, !dbg !283
    #dbg_declare(ptr %8, !273, !DIExpression(), !287)
  %11 = load i32, ptr %4, align 4, !dbg !288, !tbaa !138
  %12 = icmp eq i32 %11, 2, !dbg !289
  br i1 %12, label %13, label %18, !dbg !290

13:                                               ; preds = %2
  %14 = load ptr, ptr %5, align 8, !dbg !291, !tbaa !280
  %15 = getelementptr inbounds ptr, ptr %14, i64 1, !dbg !291
  %16 = load ptr, ptr %15, align 8, !dbg !291, !tbaa !71
  %17 = call i32 @atoi(ptr noundef %16) #15, !dbg !292
  br label %19, !dbg !293

18:                                               ; preds = %2
  br label %19, !dbg !293

19:                                               ; preds = %18, %13
  %20 = phi i32 [ %17, %13 ], [ 3500000, %18 ], !dbg !294
  store i32 %20, ptr %8, align 4, !dbg !295, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %9) #10, !dbg !296
    #dbg_declare(ptr %9, !274, !DIExpression(), !297)
  call void @llvm.lifetime.start.p0(ptr %10) #10, !dbg !298
    #dbg_declare(ptr %10, !278, !DIExpression(), !299)
  %21 = load i32, ptr %8, align 4, !dbg !300, !tbaa !138
  %22 = call ptr @ht_create(i32 noundef %21), !dbg !301
  store ptr %22, ptr %10, align 8, !dbg !302, !tbaa !147
  store i32 1, ptr %6, align 4, !dbg !303, !tbaa !138
  br label %23, !dbg !305

23:                                               ; preds = %36, %19
  %24 = load i32, ptr %6, align 4, !dbg !306, !tbaa !138
  %25 = load i32, ptr %8, align 4, !dbg !308, !tbaa !138
  %26 = icmp sle i32 %24, %25, !dbg !309
  br i1 %26, label %27, label %39, !dbg !310

27:                                               ; preds = %23
  %28 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !311
  %29 = load i32, ptr %6, align 4, !dbg !313, !tbaa !138
  %30 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef %28, ptr noundef @.str.2, i32 noundef %29) #10, !dbg !314
  %31 = load i32, ptr %6, align 4, !dbg !315, !tbaa !138
  %32 = load ptr, ptr %10, align 8, !dbg !316, !tbaa !147
  %33 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !317
  %34 = call ptr @ht_find_new(ptr noundef %32, ptr noundef %33), !dbg !318
  %35 = getelementptr inbounds nuw %struct.ht_node, ptr %34, i32 0, i32 1, !dbg !319
  store i32 %31, ptr %35, align 8, !dbg !320, !tbaa !107
  br label %36, !dbg !321

36:                                               ; preds = %27
  %37 = load i32, ptr %6, align 4, !dbg !322, !tbaa !138
  %38 = add nsw i32 %37, 1, !dbg !323
  store i32 %38, ptr %6, align 4, !dbg !324, !tbaa !138
  br label %23, !dbg !325, !llvm.loop !326

39:                                               ; preds = %23
  %40 = load i32, ptr %8, align 4, !dbg !329, !tbaa !138
  store i32 %40, ptr %6, align 4, !dbg !331, !tbaa !138
  br label %41, !dbg !332

41:                                               ; preds = %56, %39
  %42 = load i32, ptr %6, align 4, !dbg !333, !tbaa !138
  %43 = icmp sgt i32 %42, 0, !dbg !335
  br i1 %43, label %44, label %59, !dbg !336

44:                                               ; preds = %41
  %45 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !337
  %46 = load i32, ptr %6, align 4, !dbg !339, !tbaa !138
  %47 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef %45, ptr noundef @.str.3, i32 noundef %46) #10, !dbg !340
  %48 = load ptr, ptr %10, align 8, !dbg !341, !tbaa !147
  %49 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !343
  %50 = call ptr @ht_find(ptr noundef %48, ptr noundef %49), !dbg !344
  %51 = icmp ne ptr %50, null, !dbg !345
  br i1 %51, label %52, label %55, !dbg !346

52:                                               ; preds = %44
  %53 = load i32, ptr %7, align 4, !dbg !347, !tbaa !138
  %54 = add nsw i32 %53, 1, !dbg !348
  store i32 %54, ptr %7, align 4, !dbg !349, !tbaa !138
  br label %55, !dbg !350

55:                                               ; preds = %52, %44
  br label %56, !dbg !351

56:                                               ; preds = %55
  %57 = load i32, ptr %6, align 4, !dbg !352, !tbaa !138
  %58 = add nsw i32 %57, -1, !dbg !353
  store i32 %58, ptr %6, align 4, !dbg !354, !tbaa !138
  br label %41, !dbg !355, !llvm.loop !356

59:                                               ; preds = %41
  %60 = load ptr, ptr %10, align 8, !dbg !359, !tbaa !147
  call void @ht_destroy(ptr noundef %60), !dbg !360
  %61 = load i32, ptr %7, align 4, !dbg !361, !tbaa !138
  %62 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %61), !dbg !362
  call void @llvm.lifetime.end.p0(ptr %10) #10, !dbg !363
  call void @llvm.lifetime.end.p0(ptr %9) #10, !dbg !363
  call void @llvm.lifetime.end.p0(ptr %8) #10, !dbg !363
  call void @llvm.lifetime.end.p0(ptr %7) #10, !dbg !363
  call void @llvm.lifetime.end.p0(ptr %6) #10, !dbg !363
  ret i32 0, !dbg !364
}

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #7 !dbg !365 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !71
    #dbg_declare(ptr %2, !369, !DIExpression(), !370)
  %3 = load ptr, ptr %2, align 8, !dbg !371, !tbaa !71
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #10, !dbg !372
  %5 = trunc i64 %4 to i32, !dbg !373
  ret i32 %5, !dbg !374
}

; Function Attrs: nounwind
declare !dbg !375 i32 @sprintf(ptr noundef, ptr noundef, ...) #5

; Function Attrs: nounwind uwtable
define internal ptr @ht_find_new(ptr noundef %0, ptr noundef %1) #0 !dbg !380 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !147
    #dbg_declare(ptr %4, !384, !DIExpression(), !389)
  store ptr %1, ptr %5, align 8, !tbaa !71
    #dbg_declare(ptr %5, !385, !DIExpression(), !390)
  call void @llvm.lifetime.start.p0(ptr %6) #10, !dbg !391
    #dbg_declare(ptr %6, !386, !DIExpression(), !392)
  %10 = load ptr, ptr %4, align 8, !dbg !393, !tbaa !147
  %11 = load ptr, ptr %5, align 8, !dbg !394, !tbaa !71
  %12 = call i32 @ht_hashcode(ptr noundef %10, ptr noundef %11), !dbg !395
  store i32 %12, ptr %6, align 4, !dbg !396, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %7) #10, !dbg !397
    #dbg_declare(ptr %7, !387, !DIExpression(), !398)
  store ptr null, ptr %7, align 8, !dbg !399, !tbaa !82
  call void @llvm.lifetime.start.p0(ptr %8) #10, !dbg !397
    #dbg_declare(ptr %8, !388, !DIExpression(), !400)
  %13 = load ptr, ptr %4, align 8, !dbg !401, !tbaa !147
  %14 = getelementptr inbounds nuw %struct.ht_ht, ptr %13, i32 0, i32 1, !dbg !402
  %15 = load ptr, ptr %14, align 8, !dbg !402, !tbaa !181
  %16 = load i32, ptr %6, align 4, !dbg !403, !tbaa !138
  %17 = sext i32 %16 to i64, !dbg !401
  %18 = getelementptr inbounds ptr, ptr %15, i64 %17, !dbg !401
  %19 = load ptr, ptr %18, align 8, !dbg !404, !tbaa !82
  store ptr %19, ptr %8, align 8, !dbg !405, !tbaa !82
  br label %20, !dbg !406

20:                                               ; preds = %32, %2
  %21 = load ptr, ptr %8, align 8, !dbg !407, !tbaa !82
  %22 = icmp ne ptr %21, null, !dbg !408
  br i1 %22, label %23, label %37, !dbg !409

23:                                               ; preds = %20
  %24 = load ptr, ptr %5, align 8, !dbg !410, !tbaa !71
  %25 = load ptr, ptr %8, align 8, !dbg !413, !tbaa !82
  %26 = getelementptr inbounds nuw %struct.ht_node, ptr %25, i32 0, i32 0, !dbg !414
  %27 = load ptr, ptr %26, align 8, !dbg !414, !tbaa !102
  %28 = call i32 @strcmp(ptr noundef %24, ptr noundef %27) #15, !dbg !415
  %29 = icmp eq i32 %28, 0, !dbg !416
  br i1 %29, label %30, label %32, !dbg !417

30:                                               ; preds = %23
  %31 = load ptr, ptr %8, align 8, !dbg !418, !tbaa !82
  store ptr %31, ptr %3, align 8, !dbg !419
  store i32 1, ptr %9, align 4
  br label %58, !dbg !419

32:                                               ; preds = %23
  %33 = load ptr, ptr %8, align 8, !dbg !420, !tbaa !82
  store ptr %33, ptr %7, align 8, !dbg !421, !tbaa !82
  %34 = load ptr, ptr %8, align 8, !dbg !422, !tbaa !82
  %35 = getelementptr inbounds nuw %struct.ht_node, ptr %34, i32 0, i32 2, !dbg !423
  %36 = load ptr, ptr %35, align 8, !dbg !424, !tbaa !111
  store ptr %36, ptr %8, align 8, !dbg !425, !tbaa !82
  br label %20, !dbg !406, !llvm.loop !426

37:                                               ; preds = %20
  %38 = load ptr, ptr %4, align 8, !dbg !428, !tbaa !147
  %39 = getelementptr inbounds nuw %struct.ht_ht, ptr %38, i32 0, i32 4, !dbg !429
  %40 = load i32, ptr %39, align 8, !dbg !430, !tbaa !193
  %41 = add nsw i32 %40, 1, !dbg !431
  store i32 %41, ptr %39, align 8, !dbg !432, !tbaa !193
  %42 = load ptr, ptr %7, align 8, !dbg !433, !tbaa !82
  %43 = icmp ne ptr %42, null, !dbg !435
  br i1 %43, label %44, label %49, !dbg !436

44:                                               ; preds = %37
  %45 = load ptr, ptr %5, align 8, !dbg !437, !tbaa !71
  %46 = call ptr @ht_node_create(ptr noundef %45), !dbg !439
  %47 = load ptr, ptr %7, align 8, !dbg !440, !tbaa !82
  %48 = getelementptr inbounds nuw %struct.ht_node, ptr %47, i32 0, i32 2, !dbg !441
  store ptr %46, ptr %48, align 8, !dbg !442, !tbaa !111
  store ptr %46, ptr %3, align 8, !dbg !443
  store i32 1, ptr %9, align 4
  br label %58, !dbg !443

49:                                               ; preds = %37
  %50 = load ptr, ptr %5, align 8, !dbg !444, !tbaa !71
  %51 = call ptr @ht_node_create(ptr noundef %50), !dbg !446
  %52 = load ptr, ptr %4, align 8, !dbg !447, !tbaa !147
  %53 = getelementptr inbounds nuw %struct.ht_ht, ptr %52, i32 0, i32 1, !dbg !448
  %54 = load ptr, ptr %53, align 8, !dbg !448, !tbaa !181
  %55 = load i32, ptr %6, align 4, !dbg !449, !tbaa !138
  %56 = sext i32 %55 to i64, !dbg !447
  %57 = getelementptr inbounds ptr, ptr %54, i64 %56, !dbg !447
  store ptr %51, ptr %57, align 8, !dbg !450, !tbaa !82
  store ptr %51, ptr %3, align 8, !dbg !451
  store i32 1, ptr %9, align 4
  br label %58, !dbg !451

58:                                               ; preds = %49, %44, %30
  call void @llvm.lifetime.end.p0(ptr %8) #10, !dbg !452
  call void @llvm.lifetime.end.p0(ptr %7) #10, !dbg !452
  call void @llvm.lifetime.end.p0(ptr %6) #10, !dbg !452
  %59 = load ptr, ptr %3, align 8, !dbg !453
  ret ptr %59, !dbg !454
}

; Function Attrs: nounwind uwtable
define internal ptr @ht_find(ptr noundef %0, ptr noundef %1) #0 !dbg !455 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !147
    #dbg_declare(ptr %4, !457, !DIExpression(), !461)
  store ptr %1, ptr %5, align 8, !tbaa !71
    #dbg_declare(ptr %5, !458, !DIExpression(), !462)
  call void @llvm.lifetime.start.p0(ptr %6) #10, !dbg !463
    #dbg_declare(ptr %6, !459, !DIExpression(), !464)
  %9 = load ptr, ptr %4, align 8, !dbg !465, !tbaa !147
  %10 = load ptr, ptr %5, align 8, !dbg !466, !tbaa !71
  %11 = call i32 @ht_hashcode(ptr noundef %9, ptr noundef %10), !dbg !467
  store i32 %11, ptr %6, align 4, !dbg !468, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %7) #10, !dbg !469
    #dbg_declare(ptr %7, !460, !DIExpression(), !470)
  %12 = load ptr, ptr %4, align 8, !dbg !471, !tbaa !147
  %13 = getelementptr inbounds nuw %struct.ht_ht, ptr %12, i32 0, i32 1, !dbg !472
  %14 = load ptr, ptr %13, align 8, !dbg !472, !tbaa !181
  %15 = load i32, ptr %6, align 4, !dbg !473, !tbaa !138
  %16 = sext i32 %15 to i64, !dbg !471
  %17 = getelementptr inbounds ptr, ptr %14, i64 %16, !dbg !471
  %18 = load ptr, ptr %17, align 8, !dbg !474, !tbaa !82
  store ptr %18, ptr %7, align 8, !dbg !475, !tbaa !82
  br label %19, !dbg !476

19:                                               ; preds = %31, %2
  %20 = load ptr, ptr %7, align 8, !dbg !477, !tbaa !82
  %21 = icmp ne ptr %20, null, !dbg !478
  br i1 %21, label %22, label %35, !dbg !479

22:                                               ; preds = %19
  %23 = load ptr, ptr %5, align 8, !dbg !480, !tbaa !71
  %24 = load ptr, ptr %7, align 8, !dbg !483, !tbaa !82
  %25 = getelementptr inbounds nuw %struct.ht_node, ptr %24, i32 0, i32 0, !dbg !484
  %26 = load ptr, ptr %25, align 8, !dbg !484, !tbaa !102
  %27 = call i32 @strcmp(ptr noundef %23, ptr noundef %26) #15, !dbg !485
  %28 = icmp eq i32 %27, 0, !dbg !486
  br i1 %28, label %29, label %31, !dbg !487

29:                                               ; preds = %22
  %30 = load ptr, ptr %7, align 8, !dbg !488, !tbaa !82
  store ptr %30, ptr %3, align 8, !dbg !489
  store i32 1, ptr %8, align 4
  br label %36, !dbg !489

31:                                               ; preds = %22
  %32 = load ptr, ptr %7, align 8, !dbg !490, !tbaa !82
  %33 = getelementptr inbounds nuw %struct.ht_node, ptr %32, i32 0, i32 2, !dbg !491
  %34 = load ptr, ptr %33, align 8, !dbg !492, !tbaa !111
  store ptr %34, ptr %7, align 8, !dbg !493, !tbaa !82
  br label %19, !dbg !476, !llvm.loop !494

35:                                               ; preds = %19
  store ptr null, ptr %3, align 8, !dbg !496
  store i32 1, ptr %8, align 4
  br label %36, !dbg !496

36:                                               ; preds = %35, %29
  call void @llvm.lifetime.end.p0(ptr %7) #10, !dbg !497
  call void @llvm.lifetime.end.p0(ptr %6) #10, !dbg !497
  %37 = load ptr, ptr %3, align 8, !dbg !498
  ret ptr %37, !dbg !499
}

declare !dbg !500 i32 @printf(ptr noundef, ...) #8

; Function Attrs: nounwind
declare !dbg !503 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #5

; Function Attrs: nounwind uwtable
define internal i32 @ht_hashcode(ptr noundef %0, ptr noundef %1) #0 !dbg !508 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  store ptr %0, ptr %3, align 8, !tbaa !147
    #dbg_declare(ptr %3, !512, !DIExpression(), !515)
  store ptr %1, ptr %4, align 8, !tbaa !71
    #dbg_declare(ptr %4, !513, !DIExpression(), !516)
  call void @llvm.lifetime.start.p0(ptr %5) #10, !dbg !517
    #dbg_declare(ptr %5, !514, !DIExpression(), !518)
  store i64 0, ptr %5, align 8, !dbg !519, !tbaa !152
  br label %6, !dbg !520

6:                                                ; preds = %17, %2
  %7 = load ptr, ptr %4, align 8, !dbg !521, !tbaa !71
  %8 = load i8, ptr %7, align 1, !dbg !524, !tbaa !525
  %9 = icmp ne i8 %8, 0, !dbg !526
  br i1 %9, label %10, label %20, !dbg !527

10:                                               ; preds = %6
  %11 = load i64, ptr %5, align 8, !dbg !528, !tbaa !152
  %12 = mul i64 5, %11, !dbg !529
  %13 = load ptr, ptr %4, align 8, !dbg !530, !tbaa !71
  %14 = load i8, ptr %13, align 1, !dbg !531, !tbaa !525
  %15 = sext i8 %14 to i64, !dbg !531
  %16 = add i64 %12, %15, !dbg !532
  store i64 %16, ptr %5, align 8, !dbg !533, !tbaa !152
  br label %17, !dbg !534

17:                                               ; preds = %10
  %18 = load ptr, ptr %4, align 8, !dbg !535, !tbaa !71
  %19 = getelementptr inbounds nuw i8, ptr %18, i32 1, !dbg !536
  store ptr %19, ptr %4, align 8, !dbg !537, !tbaa !71
  br label %6, !dbg !538, !llvm.loop !539

20:                                               ; preds = %6
  %21 = load i64, ptr %5, align 8, !dbg !542, !tbaa !152
  %22 = load ptr, ptr %3, align 8, !dbg !543, !tbaa !147
  %23 = getelementptr inbounds nuw %struct.ht_ht, ptr %22, i32 0, i32 0, !dbg !544
  %24 = load i32, ptr %23, align 8, !dbg !544, !tbaa !171
  %25 = sext i32 %24 to i64, !dbg !543
  %26 = urem i64 %21, %25, !dbg !545
  %27 = trunc i64 %26 to i32, !dbg !546
  call void @llvm.lifetime.end.p0(ptr %5) #10, !dbg !547
  ret i32 %27, !dbg !548
}

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !549 i32 @strcmp(ptr noundef, ptr noundef) #9

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { cold "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind allocsize(0,1) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { nounwind }
attributes #11 = { nounwind allocsize(0) }
attributes #12 = { cold }
attributes #13 = { noreturn nounwind }
attributes #14 = { nounwind allocsize(0,1) }
attributes #15 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!53, !54, !55, !56, !57}
!llvm.ident = !{!58}
!llvm.errno.tbaa = !{!59}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 56, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/simple_hash.h", directory: ".", checksumkind: CSK_MD5, checksum: "178deb2016c5fe467c93140cdf74f126")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 60, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 14)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(name: "ht_prime_list", scope: !14, file: !2, line: 12, type: !49, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !15, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !16, globals: !36, splitDebugInlining: false, nameTableKind: None)
!15 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c", directory: ".", checksumkind: CSK_MD5, checksum: "10376f0607bb1d97a26ccff3ad9d266f")
!16 = !{!17, !21, !25, !26, !31, !23, !35}
!17 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!18 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ht_node", file: !2, line: 21, size: 192, elements: !19)
!19 = !{!20, !22, !24}
!20 = !DIDerivedType(tag: DW_TAG_member, name: "key", scope: !18, file: !2, line: 22, baseType: !21, size: 64)
!21 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!22 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !18, file: !2, line: 23, baseType: !23, size: 32, offset: 64)
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !18, file: !2, line: 24, baseType: !17, size: 64, offset: 128)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!27 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ht_ht", file: !2, line: 27, size: 320, elements: !28)
!28 = !{!29, !30, !32, !33, !34}
!29 = !DIDerivedType(tag: DW_TAG_member, name: "size", scope: !27, file: !2, line: 28, baseType: !23, size: 32)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "tbl", scope: !27, file: !2, line: 29, baseType: !31, size: 64, offset: 64)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !17, size: 64)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "iter_index", scope: !27, file: !2, line: 30, baseType: !23, size: 32, offset: 128)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "iter_next", scope: !27, file: !2, line: 31, baseType: !17, size: 64, offset: 192)
!34 = !DIDerivedType(tag: DW_TAG_member, name: "items", scope: !27, file: !2, line: 32, baseType: !23, size: 32, offset: 256)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!36 = !{!0, !7, !37, !42, !44, !12}
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(scope: null, file: !15, line: 23, type: !39, isLocal: true, isDefinition: true)
!39 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !40)
!40 = !{!41}
!41 = !DISubrange(count: 3)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(scope: null, file: !15, line: 28, type: !39, isLocal: true, isDefinition: true)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(scope: null, file: !15, line: 34, type: !46, isLocal: true, isDefinition: true)
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !47)
!47 = !{!48}
!48 = !DISubrange(count: 4)
!49 = !DICompositeType(tag: DW_TAG_array_type, baseType: !50, size: 1792, elements: !51)
!50 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!51 = !{!52}
!52 = !DISubrange(count: 28)
!53 = !{i32 7, !"Dwarf Version", i32 5}
!54 = !{i32 2, !"Debug Info Version", i32 3}
!55 = !{i32 8, !"PIC Level", i32 2}
!56 = !{i32 7, !"PIE Level", i32 2}
!57 = !{i32 7, !"uwtable", i32 2}
!58 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!59 = !{!60, !61, i64 0}
!60 = !{!"__libc_errno", !61, i64 0}
!61 = !{!"int", !62, i64 0}
!62 = !{!"omnipotent char", !63, i64 0}
!63 = !{!"Simple C/C++ TBAA"}
!64 = distinct !DISubprogram(name: "ht_node_create", scope: !2, file: !2, line: 52, type: !65, scopeLine: 52, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !67, keyInstructions: true)
!65 = !DISubroutineType(types: !66)
!66 = !{!17, !21}
!67 = !{!68, !69, !70}
!68 = !DILocalVariable(name: "key", arg: 1, scope: !64, file: !2, line: 52, type: !21)
!69 = !DILocalVariable(name: "newkey", scope: !64, file: !2, line: 53, type: !21)
!70 = !DILocalVariable(name: "node", scope: !64, file: !2, line: 54, type: !17)
!71 = !{!72, !72, i64 0}
!72 = !{!"p1 omnipotent char", !73, i64 0}
!73 = !{!"any pointer", !62, i64 0}
!74 = !DILocation(line: 52, column: 38, scope: !64)
!75 = !DILocation(line: 53, column: 5, scope: !64)
!76 = !DILocation(line: 53, column: 11, scope: !64)
!77 = !DILocation(line: 54, column: 5, scope: !64)
!78 = !DILocation(line: 54, column: 21, scope: !64)
!79 = !DILocation(line: 55, column: 35, scope: !80, atomGroup: 1, atomRank: 2)
!80 = distinct !DILexicalBlock(scope: !64, file: !2, line: 55, column: 9)
!81 = !DILocation(line: 55, column: 15, scope: !80, atomGroup: 1, atomRank: 1)
!82 = !{!83, !83, i64 0}
!83 = !{!"p1 _ZTS7ht_node", !73, i64 0}
!84 = !DILocation(line: 55, column: 67, scope: !80, atomGroup: 2, atomRank: 2)
!85 = !DILocation(line: 55, column: 67, scope: !80, atomGroup: 2, atomRank: 1)
!86 = !DILocation(line: 56, column: 2, scope: !87)
!87 = distinct !DILexicalBlock(scope: !80, file: !2, line: 55, column: 73)
!88 = !DILocation(line: 57, column: 2, scope: !87)
!89 = !DILocation(line: 59, column: 34, scope: !90)
!90 = distinct !DILexicalBlock(scope: !64, file: !2, line: 59, column: 9)
!91 = !DILocation(line: 59, column: 27, scope: !90, atomGroup: 3, atomRank: 2)
!92 = !DILocation(line: 59, column: 17, scope: !90, atomGroup: 3, atomRank: 1)
!93 = !DILocation(line: 59, column: 40, scope: !90, atomGroup: 4, atomRank: 2)
!94 = !DILocation(line: 59, column: 40, scope: !90, atomGroup: 4, atomRank: 1)
!95 = !DILocation(line: 60, column: 2, scope: !96)
!96 = distinct !DILexicalBlock(scope: !90, file: !2, line: 59, column: 46)
!97 = !DILocation(line: 61, column: 2, scope: !96)
!98 = !DILocation(line: 63, column: 17, scope: !64, atomGroup: 5, atomRank: 2)
!99 = !DILocation(line: 63, column: 5, scope: !64)
!100 = !DILocation(line: 63, column: 11, scope: !64)
!101 = !DILocation(line: 63, column: 15, scope: !64, atomGroup: 5, atomRank: 1)
!102 = !{!103, !72, i64 0}
!103 = !{!"ht_node", !72, i64 0, !61, i64 8, !83, i64 16}
!104 = !DILocation(line: 64, column: 5, scope: !64)
!105 = !DILocation(line: 64, column: 11, scope: !64)
!106 = !DILocation(line: 64, column: 15, scope: !64, atomGroup: 6, atomRank: 1)
!107 = !{!103, !61, i64 8}
!108 = !DILocation(line: 65, column: 5, scope: !64)
!109 = !DILocation(line: 65, column: 11, scope: !64)
!110 = !DILocation(line: 65, column: 16, scope: !64, atomGroup: 7, atomRank: 1)
!111 = !{!103, !83, i64 16}
!112 = !DILocation(line: 66, column: 12, scope: !64, atomGroup: 9, atomRank: 2)
!113 = !DILocation(line: 67, column: 1, scope: !64)
!114 = !DILocation(line: 66, column: 5, scope: !64, atomGroup: 9, atomRank: 1)
!115 = !DISubprogram(name: "malloc", scope: !116, file: !116, line: 676, type: !117, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!116 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!117 = !DISubroutineType(types: !118)
!118 = !{!25, !119}
!119 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !120, line: 18, baseType: !50)
!120 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!121 = !DISubprogram(name: "perror", scope: !122, file: !122, line: 872, type: !123, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!122 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!123 = !DISubroutineType(types: !124)
!124 = !{null, !125}
!125 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !126, size: 64)
!126 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!127 = !DISubprogram(name: "strdup", scope: !128, file: !128, line: 202, type: !129, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!128 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!129 = !DISubroutineType(types: !130)
!130 = !{!21, !125}
!131 = distinct !DISubprogram(name: "ht_create", scope: !2, file: !2, line: 69, type: !132, scopeLine: 69, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !134, keyInstructions: true)
!132 = !DISubroutineType(types: !133)
!133 = !{!26, !23}
!134 = !{!135, !136, !137}
!135 = !DILocalVariable(name: "size", arg: 1, scope: !131, file: !2, line: 69, type: !23)
!136 = !DILocalVariable(name: "i", scope: !131, file: !2, line: 70, type: !23)
!137 = !DILocalVariable(name: "ht", scope: !131, file: !2, line: 71, type: !26)
!138 = !{!61, !61, i64 0}
!139 = !DILocation(line: 69, column: 29, scope: !131)
!140 = !DILocation(line: 70, column: 5, scope: !131)
!141 = !DILocation(line: 70, column: 9, scope: !131)
!142 = !DILocation(line: 70, column: 9, scope: !131, atomGroup: 1, atomRank: 1)
!143 = !DILocation(line: 71, column: 5, scope: !131)
!144 = !DILocation(line: 71, column: 19, scope: !131)
!145 = !DILocation(line: 71, column: 40, scope: !131, atomGroup: 2, atomRank: 2)
!146 = !DILocation(line: 71, column: 19, scope: !131, atomGroup: 2, atomRank: 1)
!147 = !{!148, !148, i64 0}
!148 = !{!"p1 _ZTS5ht_ht", !73, i64 0}
!149 = !DILocation(line: 72, column: 5, scope: !131)
!150 = !DILocation(line: 72, column: 26, scope: !131)
!151 = !DILocation(line: 72, column: 12, scope: !131)
!152 = !{!153, !153, i64 0}
!153 = !{!"long", !62, i64 0}
!154 = !DILocation(line: 72, column: 31, scope: !131)
!155 = !DILocation(line: 72, column: 29, scope: !131, atomGroup: 3, atomRank: 1)
!156 = !DILocation(line: 72, column: 5, scope: !131, atomGroup: 4, atomRank: 1)
!157 = !DILocation(line: 72, column: 40, scope: !158)
!158 = distinct !DILexicalBlock(scope: !131, file: !2, line: 72, column: 37)
!159 = !DILocation(line: 72, column: 40, scope: !158, atomGroup: 5, atomRank: 2)
!160 = !DILocation(line: 72, column: 40, scope: !158, atomGroup: 5, atomRank: 1)
!161 = distinct !{!161, !149, !162, !163}
!162 = !DILocation(line: 72, column: 44, scope: !131)
!163 = !{!"llvm.loop.mustprogress"}
!164 = !DILocation(line: 73, column: 30, scope: !131)
!165 = !DILocation(line: 73, column: 16, scope: !131)
!166 = !DILocation(line: 73, column: 16, scope: !131, atomGroup: 6, atomRank: 3)
!167 = !DILocation(line: 73, column: 16, scope: !131, atomGroup: 6, atomRank: 2)
!168 = !DILocation(line: 73, column: 5, scope: !131)
!169 = !DILocation(line: 73, column: 9, scope: !131)
!170 = !DILocation(line: 73, column: 14, scope: !131, atomGroup: 6, atomRank: 1)
!171 = !{!172, !61, i64 0}
!172 = !{!"ht_ht", !61, i64 0, !173, i64 8, !61, i64 16, !83, i64 24, !61, i64 32}
!173 = !{!"p2 _ZTS7ht_node", !174, i64 0}
!174 = !{!"any p2 pointer", !73, i64 0}
!175 = !DILocation(line: 74, column: 41, scope: !131)
!176 = !DILocation(line: 74, column: 45, scope: !131)
!177 = !DILocation(line: 74, column: 34, scope: !131, atomGroup: 7, atomRank: 2)
!178 = !DILocation(line: 74, column: 5, scope: !131)
!179 = !DILocation(line: 74, column: 9, scope: !131)
!180 = !DILocation(line: 74, column: 13, scope: !131, atomGroup: 7, atomRank: 1)
!181 = !{!172, !173, i64 8}
!182 = !DILocation(line: 75, column: 5, scope: !131)
!183 = !DILocation(line: 75, column: 9, scope: !131)
!184 = !DILocation(line: 75, column: 20, scope: !131, atomGroup: 8, atomRank: 1)
!185 = !{!172, !61, i64 16}
!186 = !DILocation(line: 76, column: 5, scope: !131)
!187 = !DILocation(line: 76, column: 9, scope: !131)
!188 = !DILocation(line: 76, column: 19, scope: !131, atomGroup: 9, atomRank: 1)
!189 = !{!172, !83, i64 24}
!190 = !DILocation(line: 77, column: 5, scope: !131)
!191 = !DILocation(line: 77, column: 9, scope: !131)
!192 = !DILocation(line: 77, column: 15, scope: !131, atomGroup: 10, atomRank: 1)
!193 = !{!172, !61, i64 32}
!194 = !DILocation(line: 81, column: 12, scope: !131, atomGroup: 12, atomRank: 2)
!195 = !DILocation(line: 82, column: 1, scope: !131)
!196 = !DILocation(line: 81, column: 5, scope: !131, atomGroup: 12, atomRank: 1)
!197 = !DISubprogram(name: "calloc", scope: !116, file: !116, line: 679, type: !198, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!198 = !DISubroutineType(types: !199)
!199 = !{!25, !119, !119}
!200 = distinct !DISubprogram(name: "ht_destroy", scope: !2, file: !2, line: 84, type: !201, scopeLine: 84, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !203, keyInstructions: true)
!201 = !DISubroutineType(types: !202)
!202 = !{null, !26}
!203 = !{!204, !205, !206, !207}
!204 = !DILocalVariable(name: "ht", arg: 1, scope: !200, file: !2, line: 84, type: !26)
!205 = !DILocalVariable(name: "cur", scope: !200, file: !2, line: 85, type: !17)
!206 = !DILocalVariable(name: "next", scope: !200, file: !2, line: 85, type: !17)
!207 = !DILocalVariable(name: "i", scope: !200, file: !2, line: 86, type: !23)
!208 = !DILocation(line: 84, column: 31, scope: !200)
!209 = !DILocation(line: 85, column: 5, scope: !200)
!210 = !DILocation(line: 85, column: 21, scope: !200)
!211 = !DILocation(line: 85, column: 27, scope: !200)
!212 = !DILocation(line: 86, column: 5, scope: !200)
!213 = !DILocation(line: 86, column: 9, scope: !200)
!214 = !DILocation(line: 95, column: 11, scope: !215, atomGroup: 1, atomRank: 1)
!215 = distinct !DILexicalBlock(scope: !200, file: !2, line: 95, column: 5)
!216 = !DILocation(line: 95, column: 10, scope: !215)
!217 = !DILocation(line: 95, column: 15, scope: !218)
!218 = distinct !DILexicalBlock(scope: !215, file: !2, line: 95, column: 5)
!219 = !DILocation(line: 95, column: 17, scope: !218)
!220 = !DILocation(line: 95, column: 21, scope: !218)
!221 = !DILocation(line: 95, column: 16, scope: !218, atomGroup: 2, atomRank: 1)
!222 = !DILocation(line: 95, column: 5, scope: !215, atomGroup: 3, atomRank: 1)
!223 = !DILocation(line: 96, column: 9, scope: !224)
!224 = distinct !DILexicalBlock(scope: !218, file: !2, line: 95, column: 32)
!225 = !DILocation(line: 96, column: 13, scope: !224)
!226 = !DILocation(line: 96, column: 17, scope: !224)
!227 = !DILocation(line: 96, column: 9, scope: !224, atomGroup: 4, atomRank: 2)
!228 = !DILocation(line: 96, column: 7, scope: !224, atomGroup: 4, atomRank: 1)
!229 = !DILocation(line: 103, column: 2, scope: !224)
!230 = !DILocation(line: 103, column: 9, scope: !224)
!231 = !DILocation(line: 103, column: 2, scope: !224, atomGroup: 5, atomRank: 1)
!232 = !DILocation(line: 103, column: 2, scope: !224, atomGroup: 6, atomRank: 1)
!233 = !DILocation(line: 104, column: 12, scope: !234, atomGroup: 7, atomRank: 2)
!234 = distinct !DILexicalBlock(scope: !224, file: !2, line: 103, column: 15)
!235 = !DILocation(line: 104, column: 10, scope: !234, atomGroup: 7, atomRank: 1)
!236 = !DILocation(line: 105, column: 13, scope: !234)
!237 = !DILocation(line: 105, column: 19, scope: !234)
!238 = !DILocation(line: 105, column: 19, scope: !234, atomGroup: 8, atomRank: 2)
!239 = !DILocation(line: 105, column: 11, scope: !234, atomGroup: 8, atomRank: 1)
!240 = !DILocation(line: 106, column: 11, scope: !234)
!241 = !DILocation(line: 106, column: 16, scope: !234)
!242 = !DILocation(line: 106, column: 6, scope: !234)
!243 = !DILocation(line: 107, column: 11, scope: !234)
!244 = !DILocation(line: 107, column: 6, scope: !234)
!245 = distinct !{!245, !229, !246, !163}
!246 = !DILocation(line: 111, column: 2, scope: !224)
!247 = !DILocation(line: 116, column: 5, scope: !224, atomGroup: 10, atomRank: 1)
!248 = !DILocation(line: 95, column: 28, scope: !218)
!249 = !DILocation(line: 95, column: 28, scope: !218, atomGroup: 9, atomRank: 2)
!250 = !DILocation(line: 95, column: 28, scope: !218, atomGroup: 9, atomRank: 1)
!251 = !DILocation(line: 95, column: 5, scope: !218)
!252 = distinct !{!252, !253, !254, !163}
!253 = !DILocation(line: 95, column: 5, scope: !215)
!254 = !DILocation(line: 116, column: 5, scope: !215)
!255 = !DILocation(line: 117, column: 10, scope: !200)
!256 = !DILocation(line: 117, column: 14, scope: !200)
!257 = !DILocation(line: 117, column: 5, scope: !200)
!258 = !DILocation(line: 118, column: 10, scope: !200)
!259 = !DILocation(line: 118, column: 5, scope: !200)
!260 = !DILocation(line: 123, column: 1, scope: !200)
!261 = !DILocation(line: 123, column: 1, scope: !200, atomGroup: 11, atomRank: 1)
!262 = !DISubprogram(name: "free", scope: !116, file: !116, line: 691, type: !263, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!263 = !DISubroutineType(types: !264)
!264 = !{null, !25}
!265 = distinct !DISubprogram(name: "main", scope: !15, file: !15, line: 11, type: !266, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !268, keyInstructions: true)
!266 = !DISubroutineType(types: !267)
!267 = !{!23, !23, !35}
!268 = !{!269, !270, !271, !272, !273, !274, !278}
!269 = !DILocalVariable(name: "argc", arg: 1, scope: !265, file: !15, line: 11, type: !23)
!270 = !DILocalVariable(name: "argv", arg: 2, scope: !265, file: !15, line: 11, type: !35)
!271 = !DILocalVariable(name: "i", scope: !265, file: !15, line: 17, type: !23)
!272 = !DILocalVariable(name: "c", scope: !265, file: !15, line: 17, type: !23)
!273 = !DILocalVariable(name: "n", scope: !265, file: !15, line: 17, type: !23)
!274 = !DILocalVariable(name: "buf", scope: !265, file: !15, line: 18, type: !275)
!275 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 256, elements: !276)
!276 = !{!277}
!277 = !DISubrange(count: 32)
!278 = !DILocalVariable(name: "ht", scope: !265, file: !15, line: 20, type: !26)
!279 = !DILocation(line: 11, column: 14, scope: !265)
!280 = !{!281, !281, i64 0}
!281 = !{!"p2 omnipotent char", !174, i64 0}
!282 = !DILocation(line: 11, column: 26, scope: !265)
!283 = !DILocation(line: 17, column: 5, scope: !265)
!284 = !DILocation(line: 17, column: 9, scope: !265)
!285 = !DILocation(line: 17, column: 12, scope: !265)
!286 = !DILocation(line: 17, column: 12, scope: !265, atomGroup: 1, atomRank: 1)
!287 = !DILocation(line: 17, column: 17, scope: !265)
!288 = !DILocation(line: 17, column: 23, scope: !265)
!289 = !DILocation(line: 17, column: 28, scope: !265, atomGroup: 3, atomRank: 2)
!290 = !DILocation(line: 17, column: 22, scope: !265, atomGroup: 3, atomRank: 1)
!291 = !DILocation(line: 17, column: 41, scope: !265)
!292 = !DILocation(line: 17, column: 36, scope: !265)
!293 = !DILocation(line: 17, column: 22, scope: !265)
!294 = !DILocation(line: 17, column: 22, scope: !265, atomGroup: 2, atomRank: 2)
!295 = !DILocation(line: 17, column: 17, scope: !265, atomGroup: 2, atomRank: 1)
!296 = !DILocation(line: 18, column: 5, scope: !265)
!297 = !DILocation(line: 18, column: 10, scope: !265)
!298 = !DILocation(line: 20, column: 5, scope: !265)
!299 = !DILocation(line: 20, column: 19, scope: !265)
!300 = !DILocation(line: 20, column: 34, scope: !265)
!301 = !DILocation(line: 20, column: 24, scope: !265, atomGroup: 4, atomRank: 2)
!302 = !DILocation(line: 20, column: 19, scope: !265, atomGroup: 4, atomRank: 1)
!303 = !DILocation(line: 22, column: 11, scope: !304, atomGroup: 5, atomRank: 1)
!304 = distinct !DILexicalBlock(scope: !265, file: !15, line: 22, column: 5)
!305 = !DILocation(line: 22, column: 10, scope: !304)
!306 = !DILocation(line: 22, column: 15, scope: !307)
!307 = distinct !DILexicalBlock(scope: !304, file: !15, line: 22, column: 5)
!308 = !DILocation(line: 22, column: 18, scope: !307)
!309 = !DILocation(line: 22, column: 16, scope: !307, atomGroup: 6, atomRank: 1)
!310 = !DILocation(line: 22, column: 5, scope: !304, atomGroup: 7, atomRank: 1)
!311 = !DILocation(line: 23, column: 10, scope: !312)
!312 = distinct !DILexicalBlock(scope: !307, file: !15, line: 22, column: 26)
!313 = !DILocation(line: 23, column: 21, scope: !312)
!314 = !DILocation(line: 23, column: 2, scope: !312)
!315 = !DILocation(line: 24, column: 32, scope: !312, atomGroup: 8, atomRank: 2)
!316 = !DILocation(line: 24, column: 15, scope: !312)
!317 = !DILocation(line: 24, column: 19, scope: !312)
!318 = !DILocation(line: 24, column: 3, scope: !312)
!319 = !DILocation(line: 24, column: 26, scope: !312)
!320 = !DILocation(line: 24, column: 30, scope: !312, atomGroup: 8, atomRank: 1)
!321 = !DILocation(line: 25, column: 5, scope: !312, atomGroup: 10, atomRank: 1)
!322 = !DILocation(line: 22, column: 22, scope: !307)
!323 = !DILocation(line: 22, column: 22, scope: !307, atomGroup: 9, atomRank: 2)
!324 = !DILocation(line: 22, column: 22, scope: !307, atomGroup: 9, atomRank: 1)
!325 = !DILocation(line: 22, column: 5, scope: !307)
!326 = distinct !{!326, !327, !328, !163}
!327 = !DILocation(line: 22, column: 5, scope: !304)
!328 = !DILocation(line: 25, column: 5, scope: !304)
!329 = !DILocation(line: 27, column: 12, scope: !330, atomGroup: 11, atomRank: 2)
!330 = distinct !DILexicalBlock(scope: !265, file: !15, line: 27, column: 5)
!331 = !DILocation(line: 27, column: 11, scope: !330, atomGroup: 11, atomRank: 1)
!332 = !DILocation(line: 27, column: 10, scope: !330)
!333 = !DILocation(line: 27, column: 15, scope: !334)
!334 = distinct !DILexicalBlock(scope: !330, file: !15, line: 27, column: 5)
!335 = !DILocation(line: 27, column: 16, scope: !334, atomGroup: 12, atomRank: 1)
!336 = !DILocation(line: 27, column: 5, scope: !330, atomGroup: 13, atomRank: 1)
!337 = !DILocation(line: 28, column: 10, scope: !338)
!338 = distinct !DILexicalBlock(scope: !334, file: !15, line: 27, column: 25)
!339 = !DILocation(line: 28, column: 21, scope: !338)
!340 = !DILocation(line: 28, column: 2, scope: !338)
!341 = !DILocation(line: 29, column: 14, scope: !342)
!342 = distinct !DILexicalBlock(scope: !338, file: !15, line: 29, column: 6)
!343 = !DILocation(line: 29, column: 18, scope: !342)
!344 = !DILocation(line: 29, column: 6, scope: !342)
!345 = !DILocation(line: 29, column: 6, scope: !342, atomGroup: 14, atomRank: 2)
!346 = !DILocation(line: 29, column: 6, scope: !342, atomGroup: 14, atomRank: 1)
!347 = !DILocation(line: 29, column: 25, scope: !342)
!348 = !DILocation(line: 29, column: 25, scope: !342, atomGroup: 15, atomRank: 2)
!349 = !DILocation(line: 29, column: 25, scope: !342, atomGroup: 15, atomRank: 1)
!350 = !DILocation(line: 29, column: 24, scope: !342)
!351 = !DILocation(line: 30, column: 5, scope: !338, atomGroup: 17, atomRank: 1)
!352 = !DILocation(line: 27, column: 21, scope: !334)
!353 = !DILocation(line: 27, column: 21, scope: !334, atomGroup: 16, atomRank: 2)
!354 = !DILocation(line: 27, column: 21, scope: !334, atomGroup: 16, atomRank: 1)
!355 = !DILocation(line: 27, column: 5, scope: !334)
!356 = distinct !{!356, !357, !358, !163}
!357 = !DILocation(line: 27, column: 5, scope: !330)
!358 = !DILocation(line: 30, column: 5, scope: !330)
!359 = !DILocation(line: 32, column: 16, scope: !265)
!360 = !DILocation(line: 32, column: 5, scope: !265)
!361 = !DILocation(line: 34, column: 20, scope: !265)
!362 = !DILocation(line: 34, column: 5, scope: !265)
!363 = !DILocation(line: 36, column: 1, scope: !265)
!364 = !DILocation(line: 35, column: 5, scope: !265, atomGroup: 19, atomRank: 1)
!365 = distinct !DISubprogram(name: "atoi", scope: !116, file: !116, line: 485, type: !366, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !368, keyInstructions: true)
!366 = !DISubroutineType(types: !367)
!367 = !{!23, !125}
!368 = !{!369}
!369 = !DILocalVariable(name: "__nptr", arg: 1, scope: !365, file: !116, line: 485, type: !125)
!370 = !DILocation(line: 485, column: 26, scope: !365)
!371 = !DILocation(line: 487, column: 24, scope: !365)
!372 = !DILocation(line: 487, column: 16, scope: !365, atomGroup: 1, atomRank: 3)
!373 = !DILocation(line: 487, column: 10, scope: !365, atomGroup: 1, atomRank: 2)
!374 = !DILocation(line: 487, column: 3, scope: !365, atomGroup: 1, atomRank: 1)
!375 = !DISubprogram(name: "sprintf", scope: !122, file: !122, line: 372, type: !376, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!376 = !DISubroutineType(types: !377)
!377 = !{!23, !378, !379, null}
!378 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !21)
!379 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !125)
!380 = distinct !DISubprogram(name: "ht_find_new", scope: !2, file: !2, line: 135, type: !381, scopeLine: 135, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !383, keyInstructions: true)
!381 = !DISubroutineType(types: !382)
!382 = !{!17, !26, !21}
!383 = !{!384, !385, !386, !387, !388}
!384 = !DILocalVariable(name: "ht", arg: 1, scope: !380, file: !2, line: 135, type: !26)
!385 = !DILocalVariable(name: "key", arg: 2, scope: !380, file: !2, line: 135, type: !21)
!386 = !DILocalVariable(name: "hash_code", scope: !380, file: !2, line: 136, type: !23)
!387 = !DILocalVariable(name: "prev", scope: !380, file: !2, line: 137, type: !17)
!388 = !DILocalVariable(name: "node", scope: !380, file: !2, line: 137, type: !17)
!389 = !DILocation(line: 135, column: 50, scope: !380)
!390 = !DILocation(line: 135, column: 60, scope: !380)
!391 = !DILocation(line: 136, column: 5, scope: !380)
!392 = !DILocation(line: 136, column: 9, scope: !380)
!393 = !DILocation(line: 136, column: 33, scope: !380)
!394 = !DILocation(line: 136, column: 37, scope: !380)
!395 = !DILocation(line: 136, column: 21, scope: !380, atomGroup: 1, atomRank: 2)
!396 = !DILocation(line: 136, column: 9, scope: !380, atomGroup: 1, atomRank: 1)
!397 = !DILocation(line: 137, column: 5, scope: !380)
!398 = !DILocation(line: 137, column: 21, scope: !380)
!399 = !DILocation(line: 137, column: 21, scope: !380, atomGroup: 2, atomRank: 1)
!400 = !DILocation(line: 137, column: 32, scope: !380)
!401 = !DILocation(line: 137, column: 39, scope: !380)
!402 = !DILocation(line: 137, column: 43, scope: !380)
!403 = !DILocation(line: 137, column: 47, scope: !380)
!404 = !DILocation(line: 137, column: 39, scope: !380, atomGroup: 3, atomRank: 2)
!405 = !DILocation(line: 137, column: 32, scope: !380, atomGroup: 3, atomRank: 1)
!406 = !DILocation(line: 138, column: 5, scope: !380)
!407 = !DILocation(line: 138, column: 12, scope: !380)
!408 = !DILocation(line: 138, column: 5, scope: !380, atomGroup: 4, atomRank: 1)
!409 = !DILocation(line: 138, column: 5, scope: !380, atomGroup: 5, atomRank: 1)
!410 = !DILocation(line: 139, column: 13, scope: !411)
!411 = distinct !DILexicalBlock(scope: !412, file: !2, line: 139, column: 6)
!412 = distinct !DILexicalBlock(scope: !380, file: !2, line: 138, column: 18)
!413 = !DILocation(line: 139, column: 18, scope: !411)
!414 = !DILocation(line: 139, column: 24, scope: !411)
!415 = !DILocation(line: 139, column: 6, scope: !411)
!416 = !DILocation(line: 139, column: 29, scope: !411, atomGroup: 6, atomRank: 2)
!417 = !DILocation(line: 139, column: 29, scope: !411, atomGroup: 6, atomRank: 1)
!418 = !DILocation(line: 139, column: 42, scope: !411, atomGroup: 7, atomRank: 2)
!419 = !DILocation(line: 139, column: 35, scope: !411, atomGroup: 7, atomRank: 1)
!420 = !DILocation(line: 140, column: 9, scope: !412, atomGroup: 8, atomRank: 2)
!421 = !DILocation(line: 140, column: 7, scope: !412, atomGroup: 8, atomRank: 1)
!422 = !DILocation(line: 141, column: 9, scope: !412)
!423 = !DILocation(line: 141, column: 15, scope: !412)
!424 = !DILocation(line: 141, column: 15, scope: !412, atomGroup: 9, atomRank: 2)
!425 = !DILocation(line: 141, column: 7, scope: !412, atomGroup: 9, atomRank: 1)
!426 = distinct !{!426, !406, !427, !163}
!427 = !DILocation(line: 145, column: 5, scope: !380)
!428 = !DILocation(line: 146, column: 5, scope: !380)
!429 = !DILocation(line: 146, column: 9, scope: !380)
!430 = !DILocation(line: 146, column: 14, scope: !380)
!431 = !DILocation(line: 146, column: 14, scope: !380, atomGroup: 10, atomRank: 2)
!432 = !DILocation(line: 146, column: 14, scope: !380, atomGroup: 10, atomRank: 1)
!433 = !DILocation(line: 147, column: 9, scope: !434)
!434 = distinct !DILexicalBlock(scope: !380, file: !2, line: 147, column: 9)
!435 = !DILocation(line: 147, column: 9, scope: !434, atomGroup: 11, atomRank: 2)
!436 = !DILocation(line: 147, column: 9, scope: !434, atomGroup: 11, atomRank: 1)
!437 = !DILocation(line: 148, column: 37, scope: !438)
!438 = distinct !DILexicalBlock(scope: !434, file: !2, line: 147, column: 15)
!439 = !DILocation(line: 148, column: 22, scope: !438, atomGroup: 12, atomRank: 2)
!440 = !DILocation(line: 148, column: 9, scope: !438)
!441 = !DILocation(line: 148, column: 15, scope: !438)
!442 = !DILocation(line: 148, column: 20, scope: !438, atomGroup: 13, atomRank: 1)
!443 = !DILocation(line: 148, column: 2, scope: !438, atomGroup: 12, atomRank: 1)
!444 = !DILocation(line: 150, column: 45, scope: !445)
!445 = distinct !DILexicalBlock(scope: !434, file: !2, line: 149, column: 12)
!446 = !DILocation(line: 150, column: 30, scope: !445, atomGroup: 14, atomRank: 2)
!447 = !DILocation(line: 150, column: 9, scope: !445)
!448 = !DILocation(line: 150, column: 13, scope: !445)
!449 = !DILocation(line: 150, column: 17, scope: !445)
!450 = !DILocation(line: 150, column: 28, scope: !445, atomGroup: 15, atomRank: 1)
!451 = !DILocation(line: 150, column: 2, scope: !445, atomGroup: 14, atomRank: 1)
!452 = !DILocation(line: 152, column: 1, scope: !380)
!453 = !DILocation(line: 152, column: 1, scope: !380, atomGroup: 16, atomRank: 2)
!454 = !DILocation(line: 152, column: 1, scope: !380, atomGroup: 16, atomRank: 1)
!455 = distinct !DISubprogram(name: "ht_find", scope: !2, file: !2, line: 125, type: !381, scopeLine: 125, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !456, keyInstructions: true)
!456 = !{!457, !458, !459, !460}
!457 = !DILocalVariable(name: "ht", arg: 1, scope: !455, file: !2, line: 125, type: !26)
!458 = !DILocalVariable(name: "key", arg: 2, scope: !455, file: !2, line: 125, type: !21)
!459 = !DILocalVariable(name: "hash_code", scope: !455, file: !2, line: 126, type: !23)
!460 = !DILocalVariable(name: "node", scope: !455, file: !2, line: 127, type: !17)
!461 = !DILocation(line: 125, column: 46, scope: !455)
!462 = !DILocation(line: 125, column: 56, scope: !455)
!463 = !DILocation(line: 126, column: 5, scope: !455)
!464 = !DILocation(line: 126, column: 9, scope: !455)
!465 = !DILocation(line: 126, column: 33, scope: !455)
!466 = !DILocation(line: 126, column: 37, scope: !455)
!467 = !DILocation(line: 126, column: 21, scope: !455, atomGroup: 1, atomRank: 2)
!468 = !DILocation(line: 126, column: 9, scope: !455, atomGroup: 1, atomRank: 1)
!469 = !DILocation(line: 127, column: 5, scope: !455)
!470 = !DILocation(line: 127, column: 21, scope: !455)
!471 = !DILocation(line: 127, column: 28, scope: !455)
!472 = !DILocation(line: 127, column: 32, scope: !455)
!473 = !DILocation(line: 127, column: 36, scope: !455)
!474 = !DILocation(line: 127, column: 28, scope: !455, atomGroup: 2, atomRank: 2)
!475 = !DILocation(line: 127, column: 21, scope: !455, atomGroup: 2, atomRank: 1)
!476 = !DILocation(line: 128, column: 5, scope: !455)
!477 = !DILocation(line: 128, column: 12, scope: !455)
!478 = !DILocation(line: 128, column: 5, scope: !455, atomGroup: 3, atomRank: 1)
!479 = !DILocation(line: 128, column: 5, scope: !455, atomGroup: 4, atomRank: 1)
!480 = !DILocation(line: 129, column: 13, scope: !481)
!481 = distinct !DILexicalBlock(scope: !482, file: !2, line: 129, column: 6)
!482 = distinct !DILexicalBlock(scope: !455, file: !2, line: 128, column: 18)
!483 = !DILocation(line: 129, column: 18, scope: !481)
!484 = !DILocation(line: 129, column: 24, scope: !481)
!485 = !DILocation(line: 129, column: 6, scope: !481)
!486 = !DILocation(line: 129, column: 29, scope: !481, atomGroup: 5, atomRank: 2)
!487 = !DILocation(line: 129, column: 29, scope: !481, atomGroup: 5, atomRank: 1)
!488 = !DILocation(line: 129, column: 42, scope: !481, atomGroup: 6, atomRank: 2)
!489 = !DILocation(line: 129, column: 35, scope: !481, atomGroup: 6, atomRank: 1)
!490 = !DILocation(line: 130, column: 9, scope: !482)
!491 = !DILocation(line: 130, column: 15, scope: !482)
!492 = !DILocation(line: 130, column: 15, scope: !482, atomGroup: 7, atomRank: 2)
!493 = !DILocation(line: 130, column: 7, scope: !482, atomGroup: 7, atomRank: 1)
!494 = distinct !{!494, !476, !495, !163}
!495 = !DILocation(line: 131, column: 5, scope: !455)
!496 = !DILocation(line: 132, column: 5, scope: !455, atomGroup: 8, atomRank: 1)
!497 = !DILocation(line: 133, column: 1, scope: !455)
!498 = !DILocation(line: 133, column: 1, scope: !455, atomGroup: 9, atomRank: 2)
!499 = !DILocation(line: 133, column: 1, scope: !455, atomGroup: 9, atomRank: 1)
!500 = !DISubprogram(name: "printf", scope: !122, file: !122, line: 370, type: !501, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!501 = !DISubroutineType(types: !502)
!502 = !{!23, !379, null}
!503 = !DISubprogram(name: "strtol", scope: !116, file: !116, line: 181, type: !504, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!504 = !DISubroutineType(types: !505)
!505 = !{!506, !379, !507, !23}
!506 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!507 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !35)
!508 = distinct !DISubprogram(name: "ht_hashcode", scope: !2, file: !2, line: 46, type: !509, scopeLine: 46, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !511, keyInstructions: true)
!509 = !DISubroutineType(types: !510)
!510 = !{!23, !26, !21}
!511 = !{!512, !513, !514}
!512 = !DILocalVariable(name: "ht", arg: 1, scope: !508, file: !2, line: 46, type: !26)
!513 = !DILocalVariable(name: "key", arg: 2, scope: !508, file: !2, line: 46, type: !21)
!514 = !DILocalVariable(name: "val", scope: !508, file: !2, line: 47, type: !50)
!515 = !DILocation(line: 46, column: 38, scope: !508)
!516 = !DILocation(line: 46, column: 48, scope: !508)
!517 = !DILocation(line: 47, column: 5, scope: !508)
!518 = !DILocation(line: 47, column: 19, scope: !508)
!519 = !DILocation(line: 47, column: 19, scope: !508, atomGroup: 1, atomRank: 1)
!520 = !DILocation(line: 48, column: 5, scope: !508)
!521 = !DILocation(line: 48, column: 13, scope: !522)
!522 = distinct !DILexicalBlock(scope: !523, file: !2, line: 48, column: 5)
!523 = distinct !DILexicalBlock(scope: !508, file: !2, line: 48, column: 5)
!524 = !DILocation(line: 48, column: 12, scope: !522)
!525 = !{!62, !62, i64 0}
!526 = !DILocation(line: 48, column: 5, scope: !523, atomGroup: 2, atomRank: 1)
!527 = !DILocation(line: 48, column: 5, scope: !523, atomGroup: 3, atomRank: 1)
!528 = !DILocation(line: 48, column: 35, scope: !522)
!529 = !DILocation(line: 48, column: 33, scope: !522)
!530 = !DILocation(line: 48, column: 42, scope: !522)
!531 = !DILocation(line: 48, column: 41, scope: !522)
!532 = !DILocation(line: 48, column: 39, scope: !522, atomGroup: 4, atomRank: 2)
!533 = !DILocation(line: 48, column: 29, scope: !522, atomGroup: 4, atomRank: 1)
!534 = !DILocation(line: 48, column: 25, scope: !522, atomGroup: 6, atomRank: 1)
!535 = !DILocation(line: 48, column: 18, scope: !522)
!536 = !DILocation(line: 48, column: 18, scope: !522, atomGroup: 5, atomRank: 2)
!537 = !DILocation(line: 48, column: 18, scope: !522, atomGroup: 5, atomRank: 1)
!538 = !DILocation(line: 48, column: 5, scope: !522)
!539 = distinct !{!539, !540, !541, !163}
!540 = !DILocation(line: 48, column: 5, scope: !523)
!541 = !DILocation(line: 48, column: 42, scope: !523)
!542 = !DILocation(line: 49, column: 12, scope: !508)
!543 = !DILocation(line: 49, column: 18, scope: !508)
!544 = !DILocation(line: 49, column: 22, scope: !508)
!545 = !DILocation(line: 49, column: 16, scope: !508, atomGroup: 8, atomRank: 3)
!546 = !DILocation(line: 49, column: 11, scope: !508, atomGroup: 8, atomRank: 2)
!547 = !DILocation(line: 50, column: 1, scope: !508)
!548 = !DILocation(line: 49, column: 5, scope: !508, atomGroup: 8, atomRank: 1)
!549 = !DISubprogram(name: "strcmp", scope: !128, file: !128, line: 171, type: !550, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!550 = !DISubroutineType(types: !551)
!551 = !{!23, !125, !125}
