; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.ht_node = type { ptr, i32, ptr }
%struct.ht_ht = type { i32, ptr, i32, ptr, i32 }

@.str = private unnamed_addr constant [15 x i8] c"malloc ht_node\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [14 x i8] c"strdup newkey\00", align 1, !dbg !7
@ht_prime_list = internal global [28 x i64] [i64 53, i64 97, i64 193, i64 389, i64 769, i64 1543, i64 3079, i64 6151, i64 12289, i64 24593, i64 49157, i64 98317, i64 196613, i64 393241, i64 786433, i64 1572869, i64 3145739, i64 6291469, i64 12582917, i64 25165843, i64 50331653, i64 100663319, i64 201326611, i64 402653189, i64 805306457, i64 1610612741, i64 3221225473, i64 4294967291], align 16, !dbg !12
@.str.2 = private unnamed_addr constant [3 x i8] c"%x\00", align 1, !dbg !36
@.str.3 = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !41
@.str.4 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !43

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @ht_node_create(ptr noundef %0) #0 !dbg !59 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !63, !DIExpression(), !64)
    #dbg_declare(ptr %3, !65, !DIExpression(), !66)
    #dbg_declare(ptr %4, !67, !DIExpression(), !68)
  %5 = call noalias ptr @malloc(i64 noundef 24) #8, !dbg !69
  store ptr %5, ptr %4, align 8, !dbg !71
  %6 = icmp eq ptr %5, null, !dbg !72
  br i1 %6, label %7, label %8, !dbg !72

7:                                                ; preds = %1
  call void @perror(ptr noundef @.str) #9, !dbg !73
  call void @exit(i32 noundef 1) #10, !dbg !75
  unreachable, !dbg !75

8:                                                ; preds = %1
  %9 = load ptr, ptr %2, align 8, !dbg !76
  %10 = call noalias ptr @strdup(ptr noundef %9) #11, !dbg !78
  store ptr %10, ptr %3, align 8, !dbg !79
  %11 = icmp eq ptr %10, null, !dbg !80
  br i1 %11, label %12, label %13, !dbg !80

12:                                               ; preds = %8
  call void @perror(ptr noundef @.str.1) #9, !dbg !81
  call void @exit(i32 noundef 1) #10, !dbg !83
  unreachable, !dbg !83

13:                                               ; preds = %8
  %14 = load ptr, ptr %3, align 8, !dbg !84
  %15 = load ptr, ptr %4, align 8, !dbg !85
  %16 = getelementptr inbounds nuw %struct.ht_node, ptr %15, i32 0, i32 0, !dbg !86
  store ptr %14, ptr %16, align 8, !dbg !87
  %17 = load ptr, ptr %4, align 8, !dbg !88
  %18 = getelementptr inbounds nuw %struct.ht_node, ptr %17, i32 0, i32 1, !dbg !89
  store i32 0, ptr %18, align 8, !dbg !90
  %19 = load ptr, ptr %4, align 8, !dbg !91
  %20 = getelementptr inbounds nuw %struct.ht_node, ptr %19, i32 0, i32 2, !dbg !92
  store ptr null, ptr %20, align 8, !dbg !93
  %21 = load ptr, ptr %4, align 8, !dbg !94
  ret ptr %21, !dbg !95
}

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #1

; Function Attrs: cold
declare void @perror(ptr noundef) #2

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #3

; Function Attrs: nounwind
declare noalias ptr @strdup(ptr noundef) #4

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @ht_create(i32 noundef %0) #0 !dbg !96 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !99, !DIExpression(), !100)
    #dbg_declare(ptr %3, !101, !DIExpression(), !102)
  store i32 0, ptr %3, align 4, !dbg !102
    #dbg_declare(ptr %4, !103, !DIExpression(), !104)
  %5 = call noalias ptr @malloc(i64 noundef 40) #8, !dbg !105
  store ptr %5, ptr %4, align 8, !dbg !104
  br label %6, !dbg !106

6:                                                ; preds = %14, %1
  %7 = load i32, ptr %3, align 4, !dbg !107
  %8 = sext i32 %7 to i64, !dbg !108
  %9 = getelementptr inbounds [28 x i64], ptr @ht_prime_list, i64 0, i64 %8, !dbg !108
  %10 = load i64, ptr %9, align 8, !dbg !108
  %11 = load i32, ptr %2, align 4, !dbg !109
  %12 = sext i32 %11 to i64, !dbg !109
  %13 = icmp ult i64 %10, %12, !dbg !110
  br i1 %13, label %14, label %17, !dbg !106

14:                                               ; preds = %6
  %15 = load i32, ptr %3, align 4, !dbg !111
  %16 = add nsw i32 %15, 1, !dbg !111
  store i32 %16, ptr %3, align 4, !dbg !111
  br label %6, !dbg !106, !llvm.loop !113

17:                                               ; preds = %6
  %18 = load i32, ptr %3, align 4, !dbg !116
  %19 = sext i32 %18 to i64, !dbg !117
  %20 = getelementptr inbounds [28 x i64], ptr @ht_prime_list, i64 0, i64 %19, !dbg !117
  %21 = load i64, ptr %20, align 8, !dbg !117
  %22 = trunc i64 %21 to i32, !dbg !117
  %23 = load ptr, ptr %4, align 8, !dbg !118
  %24 = getelementptr inbounds nuw %struct.ht_ht, ptr %23, i32 0, i32 0, !dbg !119
  store i32 %22, ptr %24, align 8, !dbg !120
  %25 = load ptr, ptr %4, align 8, !dbg !121
  %26 = getelementptr inbounds nuw %struct.ht_ht, ptr %25, i32 0, i32 0, !dbg !122
  %27 = load i32, ptr %26, align 8, !dbg !122
  %28 = sext i32 %27 to i64, !dbg !121
  %29 = call noalias ptr @calloc(i64 noundef %28, i64 noundef 8) #12, !dbg !123
  %30 = load ptr, ptr %4, align 8, !dbg !124
  %31 = getelementptr inbounds nuw %struct.ht_ht, ptr %30, i32 0, i32 1, !dbg !125
  store ptr %29, ptr %31, align 8, !dbg !126
  %32 = load ptr, ptr %4, align 8, !dbg !127
  %33 = getelementptr inbounds nuw %struct.ht_ht, ptr %32, i32 0, i32 2, !dbg !128
  store i32 0, ptr %33, align 8, !dbg !129
  %34 = load ptr, ptr %4, align 8, !dbg !130
  %35 = getelementptr inbounds nuw %struct.ht_ht, ptr %34, i32 0, i32 3, !dbg !131
  store ptr null, ptr %35, align 8, !dbg !132
  %36 = load ptr, ptr %4, align 8, !dbg !133
  %37 = getelementptr inbounds nuw %struct.ht_ht, ptr %36, i32 0, i32 4, !dbg !134
  store i32 0, ptr %37, align 8, !dbg !135
  %38 = load ptr, ptr %4, align 8, !dbg !136
  ret ptr %38, !dbg !137
}

; Function Attrs: nounwind allocsize(0,1)
declare noalias ptr @calloc(i64 noundef, i64 noundef) #5

; Function Attrs: noinline nounwind uwtable
define dso_local void @ht_destroy(ptr noundef %0) #0 !dbg !138 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !141, !DIExpression(), !142)
    #dbg_declare(ptr %3, !143, !DIExpression(), !144)
    #dbg_declare(ptr %4, !145, !DIExpression(), !146)
    #dbg_declare(ptr %5, !147, !DIExpression(), !148)
  store i32 0, ptr %5, align 4, !dbg !149
  br label %6, !dbg !151

6:                                                ; preds = %33, %1
  %7 = load i32, ptr %5, align 4, !dbg !152
  %8 = load ptr, ptr %2, align 8, !dbg !154
  %9 = getelementptr inbounds nuw %struct.ht_ht, ptr %8, i32 0, i32 0, !dbg !155
  %10 = load i32, ptr %9, align 8, !dbg !155
  %11 = icmp slt i32 %7, %10, !dbg !156
  br i1 %11, label %12, label %36, !dbg !157

12:                                               ; preds = %6
  %13 = load ptr, ptr %2, align 8, !dbg !158
  %14 = getelementptr inbounds nuw %struct.ht_ht, ptr %13, i32 0, i32 1, !dbg !160
  %15 = load ptr, ptr %14, align 8, !dbg !160
  %16 = load i32, ptr %5, align 4, !dbg !161
  %17 = sext i32 %16 to i64, !dbg !158
  %18 = getelementptr inbounds ptr, ptr %15, i64 %17, !dbg !158
  %19 = load ptr, ptr %18, align 8, !dbg !158
  store ptr %19, ptr %4, align 8, !dbg !162
  br label %20, !dbg !163

20:                                               ; preds = %23, %12
  %21 = load ptr, ptr %4, align 8, !dbg !164
  %22 = icmp ne ptr %21, null, !dbg !163
  br i1 %22, label %23, label %32, !dbg !163

23:                                               ; preds = %20
  %24 = load ptr, ptr %4, align 8, !dbg !165
  store ptr %24, ptr %3, align 8, !dbg !167
  %25 = load ptr, ptr %4, align 8, !dbg !168
  %26 = getelementptr inbounds nuw %struct.ht_node, ptr %25, i32 0, i32 2, !dbg !169
  %27 = load ptr, ptr %26, align 8, !dbg !169
  store ptr %27, ptr %4, align 8, !dbg !170
  %28 = load ptr, ptr %3, align 8, !dbg !171
  %29 = getelementptr inbounds nuw %struct.ht_node, ptr %28, i32 0, i32 0, !dbg !172
  %30 = load ptr, ptr %29, align 8, !dbg !172
  call void @free(ptr noundef %30) #11, !dbg !173
  %31 = load ptr, ptr %3, align 8, !dbg !174
  call void @free(ptr noundef %31) #11, !dbg !175
  br label %20, !dbg !163, !llvm.loop !176

32:                                               ; preds = %20
  br label %33, !dbg !178

33:                                               ; preds = %32
  %34 = load i32, ptr %5, align 4, !dbg !179
  %35 = add nsw i32 %34, 1, !dbg !179
  store i32 %35, ptr %5, align 4, !dbg !179
  br label %6, !dbg !180, !llvm.loop !181

36:                                               ; preds = %6
  %37 = load ptr, ptr %2, align 8, !dbg !183
  %38 = getelementptr inbounds nuw %struct.ht_ht, ptr %37, i32 0, i32 1, !dbg !184
  %39 = load ptr, ptr %38, align 8, !dbg !184
  call void @free(ptr noundef %39) #11, !dbg !185
  %40 = load ptr, ptr %2, align 8, !dbg !186
  call void @free(ptr noundef %40) #11, !dbg !187
  ret void, !dbg !188
}

; Function Attrs: nounwind
declare void @free(ptr noundef) #4

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !189 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca [32 x i8], align 16
  %10 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !193, !DIExpression(), !194)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !195, !DIExpression(), !196)
    #dbg_declare(ptr %6, !197, !DIExpression(), !198)
    #dbg_declare(ptr %7, !199, !DIExpression(), !200)
  store i32 0, ptr %7, align 4, !dbg !200
    #dbg_declare(ptr %8, !201, !DIExpression(), !202)
  %11 = load i32, ptr %4, align 4, !dbg !203
  %12 = icmp eq i32 %11, 2, !dbg !204
  br i1 %12, label %13, label %18, !dbg !205

13:                                               ; preds = %2
  %14 = load ptr, ptr %5, align 8, !dbg !206
  %15 = getelementptr inbounds ptr, ptr %14, i64 1, !dbg !206
  %16 = load ptr, ptr %15, align 8, !dbg !206
  %17 = call i32 @atoi(ptr noundef %16) #13, !dbg !207
  br label %19, !dbg !205

18:                                               ; preds = %2
  br label %19, !dbg !205

19:                                               ; preds = %18, %13
  %20 = phi i32 [ %17, %13 ], [ 3500000, %18 ], !dbg !205
  store i32 %20, ptr %8, align 4, !dbg !202
    #dbg_declare(ptr %9, !208, !DIExpression(), !212)
    #dbg_declare(ptr %10, !213, !DIExpression(), !214)
  %21 = load i32, ptr %8, align 4, !dbg !215
  %22 = call ptr @ht_create(i32 noundef %21), !dbg !216
  store ptr %22, ptr %10, align 8, !dbg !214
  store i32 1, ptr %6, align 4, !dbg !217
  br label %23, !dbg !219

23:                                               ; preds = %36, %19
  %24 = load i32, ptr %6, align 4, !dbg !220
  %25 = load i32, ptr %8, align 4, !dbg !222
  %26 = icmp sle i32 %24, %25, !dbg !223
  br i1 %26, label %27, label %39, !dbg !224

27:                                               ; preds = %23
  %28 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !225
  %29 = load i32, ptr %6, align 4, !dbg !227
  %30 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef %28, ptr noundef @.str.2, i32 noundef %29) #11, !dbg !228
  %31 = load i32, ptr %6, align 4, !dbg !229
  %32 = load ptr, ptr %10, align 8, !dbg !230
  %33 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !231
  %34 = call ptr @ht_find_new(ptr noundef %32, ptr noundef %33), !dbg !232
  %35 = getelementptr inbounds nuw %struct.ht_node, ptr %34, i32 0, i32 1, !dbg !233
  store i32 %31, ptr %35, align 8, !dbg !234
  br label %36, !dbg !235

36:                                               ; preds = %27
  %37 = load i32, ptr %6, align 4, !dbg !236
  %38 = add nsw i32 %37, 1, !dbg !236
  store i32 %38, ptr %6, align 4, !dbg !236
  br label %23, !dbg !237, !llvm.loop !238

39:                                               ; preds = %23
  %40 = load i32, ptr %8, align 4, !dbg !240
  store i32 %40, ptr %6, align 4, !dbg !242
  br label %41, !dbg !243

41:                                               ; preds = %56, %39
  %42 = load i32, ptr %6, align 4, !dbg !244
  %43 = icmp sgt i32 %42, 0, !dbg !246
  br i1 %43, label %44, label %59, !dbg !247

44:                                               ; preds = %41
  %45 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !248
  %46 = load i32, ptr %6, align 4, !dbg !250
  %47 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef %45, ptr noundef @.str.3, i32 noundef %46) #11, !dbg !251
  %48 = load ptr, ptr %10, align 8, !dbg !252
  %49 = getelementptr inbounds [32 x i8], ptr %9, i64 0, i64 0, !dbg !254
  %50 = call ptr @ht_find(ptr noundef %48, ptr noundef %49), !dbg !255
  %51 = icmp ne ptr %50, null, !dbg !255
  br i1 %51, label %52, label %55, !dbg !255

52:                                               ; preds = %44
  %53 = load i32, ptr %7, align 4, !dbg !256
  %54 = add nsw i32 %53, 1, !dbg !256
  store i32 %54, ptr %7, align 4, !dbg !256
  br label %55, !dbg !257

55:                                               ; preds = %52, %44
  br label %56, !dbg !258

56:                                               ; preds = %55
  %57 = load i32, ptr %6, align 4, !dbg !259
  %58 = add nsw i32 %57, -1, !dbg !259
  store i32 %58, ptr %6, align 4, !dbg !259
  br label %41, !dbg !260, !llvm.loop !261

59:                                               ; preds = %41
  %60 = load ptr, ptr %10, align 8, !dbg !263
  call void @ht_destroy(ptr noundef %60), !dbg !264
  %61 = load i32, ptr %7, align 4, !dbg !265
  %62 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %61), !dbg !266
  ret i32 0, !dbg !267
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #6

; Function Attrs: nounwind
declare i32 @sprintf(ptr noundef, ptr noundef, ...) #4

; Function Attrs: noinline nounwind uwtable
define internal ptr @ht_find_new(ptr noundef %0, ptr noundef %1) #0 !dbg !268 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !271, !DIExpression(), !272)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !273, !DIExpression(), !274)
    #dbg_declare(ptr %6, !275, !DIExpression(), !276)
  %9 = load ptr, ptr %4, align 8, !dbg !277
  %10 = load ptr, ptr %5, align 8, !dbg !278
  %11 = call i32 @ht_hashcode(ptr noundef %9, ptr noundef %10), !dbg !279
  store i32 %11, ptr %6, align 4, !dbg !276
    #dbg_declare(ptr %7, !280, !DIExpression(), !281)
  store ptr null, ptr %7, align 8, !dbg !281
    #dbg_declare(ptr %8, !282, !DIExpression(), !283)
  %12 = load ptr, ptr %4, align 8, !dbg !284
  %13 = getelementptr inbounds nuw %struct.ht_ht, ptr %12, i32 0, i32 1, !dbg !285
  %14 = load ptr, ptr %13, align 8, !dbg !285
  %15 = load i32, ptr %6, align 4, !dbg !286
  %16 = sext i32 %15 to i64, !dbg !284
  %17 = getelementptr inbounds ptr, ptr %14, i64 %16, !dbg !284
  %18 = load ptr, ptr %17, align 8, !dbg !284
  store ptr %18, ptr %8, align 8, !dbg !283
  br label %19, !dbg !287

19:                                               ; preds = %31, %2
  %20 = load ptr, ptr %8, align 8, !dbg !288
  %21 = icmp ne ptr %20, null, !dbg !287
  br i1 %21, label %22, label %36, !dbg !287

22:                                               ; preds = %19
  %23 = load ptr, ptr %5, align 8, !dbg !289
  %24 = load ptr, ptr %8, align 8, !dbg !292
  %25 = getelementptr inbounds nuw %struct.ht_node, ptr %24, i32 0, i32 0, !dbg !293
  %26 = load ptr, ptr %25, align 8, !dbg !293
  %27 = call i32 @strcmp(ptr noundef %23, ptr noundef %26) #13, !dbg !294
  %28 = icmp eq i32 %27, 0, !dbg !295
  br i1 %28, label %29, label %31, !dbg !295

29:                                               ; preds = %22
  %30 = load ptr, ptr %8, align 8, !dbg !296
  store ptr %30, ptr %3, align 8, !dbg !297
  br label %57, !dbg !297

31:                                               ; preds = %22
  %32 = load ptr, ptr %8, align 8, !dbg !298
  store ptr %32, ptr %7, align 8, !dbg !299
  %33 = load ptr, ptr %8, align 8, !dbg !300
  %34 = getelementptr inbounds nuw %struct.ht_node, ptr %33, i32 0, i32 2, !dbg !301
  %35 = load ptr, ptr %34, align 8, !dbg !301
  store ptr %35, ptr %8, align 8, !dbg !302
  br label %19, !dbg !287, !llvm.loop !303

36:                                               ; preds = %19
  %37 = load ptr, ptr %4, align 8, !dbg !305
  %38 = getelementptr inbounds nuw %struct.ht_ht, ptr %37, i32 0, i32 4, !dbg !306
  %39 = load i32, ptr %38, align 8, !dbg !307
  %40 = add nsw i32 %39, 1, !dbg !307
  store i32 %40, ptr %38, align 8, !dbg !307
  %41 = load ptr, ptr %7, align 8, !dbg !308
  %42 = icmp ne ptr %41, null, !dbg !308
  br i1 %42, label %43, label %48, !dbg !308

43:                                               ; preds = %36
  %44 = load ptr, ptr %5, align 8, !dbg !310
  %45 = call ptr @ht_node_create(ptr noundef %44), !dbg !312
  %46 = load ptr, ptr %7, align 8, !dbg !313
  %47 = getelementptr inbounds nuw %struct.ht_node, ptr %46, i32 0, i32 2, !dbg !314
  store ptr %45, ptr %47, align 8, !dbg !315
  store ptr %45, ptr %3, align 8, !dbg !316
  br label %57, !dbg !316

48:                                               ; preds = %36
  %49 = load ptr, ptr %5, align 8, !dbg !317
  %50 = call ptr @ht_node_create(ptr noundef %49), !dbg !319
  %51 = load ptr, ptr %4, align 8, !dbg !320
  %52 = getelementptr inbounds nuw %struct.ht_ht, ptr %51, i32 0, i32 1, !dbg !321
  %53 = load ptr, ptr %52, align 8, !dbg !321
  %54 = load i32, ptr %6, align 4, !dbg !322
  %55 = sext i32 %54 to i64, !dbg !320
  %56 = getelementptr inbounds ptr, ptr %53, i64 %55, !dbg !320
  store ptr %50, ptr %56, align 8, !dbg !323
  store ptr %50, ptr %3, align 8, !dbg !324
  br label %57, !dbg !324

57:                                               ; preds = %48, %43, %29
  %58 = load ptr, ptr %3, align 8, !dbg !325
  ret ptr %58, !dbg !325
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @ht_find(ptr noundef %0, ptr noundef %1) #0 !dbg !326 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !327, !DIExpression(), !328)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !329, !DIExpression(), !330)
    #dbg_declare(ptr %6, !331, !DIExpression(), !332)
  %8 = load ptr, ptr %4, align 8, !dbg !333
  %9 = load ptr, ptr %5, align 8, !dbg !334
  %10 = call i32 @ht_hashcode(ptr noundef %8, ptr noundef %9), !dbg !335
  store i32 %10, ptr %6, align 4, !dbg !332
    #dbg_declare(ptr %7, !336, !DIExpression(), !337)
  %11 = load ptr, ptr %4, align 8, !dbg !338
  %12 = getelementptr inbounds nuw %struct.ht_ht, ptr %11, i32 0, i32 1, !dbg !339
  %13 = load ptr, ptr %12, align 8, !dbg !339
  %14 = load i32, ptr %6, align 4, !dbg !340
  %15 = sext i32 %14 to i64, !dbg !338
  %16 = getelementptr inbounds ptr, ptr %13, i64 %15, !dbg !338
  %17 = load ptr, ptr %16, align 8, !dbg !338
  store ptr %17, ptr %7, align 8, !dbg !337
  br label %18, !dbg !341

18:                                               ; preds = %30, %2
  %19 = load ptr, ptr %7, align 8, !dbg !342
  %20 = icmp ne ptr %19, null, !dbg !341
  br i1 %20, label %21, label %34, !dbg !341

21:                                               ; preds = %18
  %22 = load ptr, ptr %5, align 8, !dbg !343
  %23 = load ptr, ptr %7, align 8, !dbg !346
  %24 = getelementptr inbounds nuw %struct.ht_node, ptr %23, i32 0, i32 0, !dbg !347
  %25 = load ptr, ptr %24, align 8, !dbg !347
  %26 = call i32 @strcmp(ptr noundef %22, ptr noundef %25) #13, !dbg !348
  %27 = icmp eq i32 %26, 0, !dbg !349
  br i1 %27, label %28, label %30, !dbg !349

28:                                               ; preds = %21
  %29 = load ptr, ptr %7, align 8, !dbg !350
  store ptr %29, ptr %3, align 8, !dbg !351
  br label %35, !dbg !351

30:                                               ; preds = %21
  %31 = load ptr, ptr %7, align 8, !dbg !352
  %32 = getelementptr inbounds nuw %struct.ht_node, ptr %31, i32 0, i32 2, !dbg !353
  %33 = load ptr, ptr %32, align 8, !dbg !353
  store ptr %33, ptr %7, align 8, !dbg !354
  br label %18, !dbg !341, !llvm.loop !355

34:                                               ; preds = %18
  store ptr null, ptr %3, align 8, !dbg !357
  br label %35, !dbg !357

35:                                               ; preds = %34, %28
  %36 = load ptr, ptr %3, align 8, !dbg !358
  ret ptr %36, !dbg !358
}

declare i32 @printf(ptr noundef, ...) #7

; Function Attrs: noinline nounwind uwtable
define internal i32 @ht_hashcode(ptr noundef %0, ptr noundef %1) #0 !dbg !359 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !362, !DIExpression(), !363)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !364, !DIExpression(), !365)
    #dbg_declare(ptr %5, !366, !DIExpression(), !367)
  store i64 0, ptr %5, align 8, !dbg !367
  br label %6, !dbg !368

6:                                                ; preds = %17, %2
  %7 = load ptr, ptr %4, align 8, !dbg !369
  %8 = load i8, ptr %7, align 1, !dbg !372
  %9 = icmp ne i8 %8, 0, !dbg !373
  br i1 %9, label %10, label %20, !dbg !373

10:                                               ; preds = %6
  %11 = load i64, ptr %5, align 8, !dbg !374
  %12 = mul i64 5, %11, !dbg !375
  %13 = load ptr, ptr %4, align 8, !dbg !376
  %14 = load i8, ptr %13, align 1, !dbg !377
  %15 = sext i8 %14 to i64, !dbg !377
  %16 = add i64 %12, %15, !dbg !378
  store i64 %16, ptr %5, align 8, !dbg !379
  br label %17, !dbg !380

17:                                               ; preds = %10
  %18 = load ptr, ptr %4, align 8, !dbg !381
  %19 = getelementptr inbounds nuw i8, ptr %18, i32 1, !dbg !381
  store ptr %19, ptr %4, align 8, !dbg !381
  br label %6, !dbg !382, !llvm.loop !383

20:                                               ; preds = %6
  %21 = load i64, ptr %5, align 8, !dbg !385
  %22 = load ptr, ptr %3, align 8, !dbg !386
  %23 = getelementptr inbounds nuw %struct.ht_ht, ptr %22, i32 0, i32 0, !dbg !387
  %24 = load i32, ptr %23, align 8, !dbg !387
  %25 = sext i32 %24 to i64, !dbg !386
  %26 = urem i64 %21, %25, !dbg !388
  %27 = trunc i64 %26 to i32, !dbg !389
  ret i32 %27, !dbg !390
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #6

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { cold "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind allocsize(0,1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nounwind allocsize(0) }
attributes #9 = { cold }
attributes #10 = { noreturn nounwind }
attributes #11 = { nounwind }
attributes #12 = { nounwind allocsize(0,1) }
attributes #13 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!52, !53, !54, !55, !56, !57}
!llvm.ident = !{!58}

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
!13 = distinct !DIGlobalVariable(name: "ht_prime_list", scope: !14, file: !2, line: 12, type: !48, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !15, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !16, globals: !35, splitDebugInlining: false, nameTableKind: None)
!15 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/hash.c", directory: ".", checksumkind: CSK_MD5, checksum: "10376f0607bb1d97a26ccff3ad9d266f")
!16 = !{!17, !21, !25, !26, !31}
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
!35 = !{!0, !7, !36, !41, !43, !12}
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !15, line: 23, type: !38, isLocal: true, isDefinition: true)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !39)
!39 = !{!40}
!40 = !DISubrange(count: 3)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(scope: null, file: !15, line: 28, type: !38, isLocal: true, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !15, line: 34, type: !45, isLocal: true, isDefinition: true)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !46)
!46 = !{!47}
!47 = !DISubrange(count: 4)
!48 = !DICompositeType(tag: DW_TAG_array_type, baseType: !49, size: 1792, elements: !50)
!49 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!50 = !{!51}
!51 = !DISubrange(count: 28)
!52 = !{i32 7, !"Dwarf Version", i32 5}
!53 = !{i32 2, !"Debug Info Version", i32 3}
!54 = !{i32 8, !"PIC Level", i32 2}
!55 = !{i32 7, !"PIE Level", i32 2}
!56 = !{i32 7, !"uwtable", i32 2}
!57 = !{i32 7, !"frame-pointer", i32 2}
!58 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!59 = distinct !DISubprogram(name: "ht_node_create", scope: !2, file: !2, line: 52, type: !60, scopeLine: 52, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !62)
!60 = !DISubroutineType(types: !61)
!61 = !{!17, !21}
!62 = !{}
!63 = !DILocalVariable(name: "key", arg: 1, scope: !59, file: !2, line: 52, type: !21)
!64 = !DILocation(line: 52, column: 38, scope: !59)
!65 = !DILocalVariable(name: "newkey", scope: !59, file: !2, line: 53, type: !21)
!66 = !DILocation(line: 53, column: 11, scope: !59)
!67 = !DILocalVariable(name: "node", scope: !59, file: !2, line: 54, type: !17)
!68 = !DILocation(line: 54, column: 21, scope: !59)
!69 = !DILocation(line: 55, column: 35, scope: !70)
!70 = distinct !DILexicalBlock(scope: !59, file: !2, line: 55, column: 9)
!71 = !DILocation(line: 55, column: 15, scope: !70)
!72 = !DILocation(line: 55, column: 67, scope: !70)
!73 = !DILocation(line: 56, column: 2, scope: !74)
!74 = distinct !DILexicalBlock(scope: !70, file: !2, line: 55, column: 73)
!75 = !DILocation(line: 57, column: 2, scope: !74)
!76 = !DILocation(line: 59, column: 34, scope: !77)
!77 = distinct !DILexicalBlock(scope: !59, file: !2, line: 59, column: 9)
!78 = !DILocation(line: 59, column: 27, scope: !77)
!79 = !DILocation(line: 59, column: 17, scope: !77)
!80 = !DILocation(line: 59, column: 40, scope: !77)
!81 = !DILocation(line: 60, column: 2, scope: !82)
!82 = distinct !DILexicalBlock(scope: !77, file: !2, line: 59, column: 46)
!83 = !DILocation(line: 61, column: 2, scope: !82)
!84 = !DILocation(line: 63, column: 17, scope: !59)
!85 = !DILocation(line: 63, column: 5, scope: !59)
!86 = !DILocation(line: 63, column: 11, scope: !59)
!87 = !DILocation(line: 63, column: 15, scope: !59)
!88 = !DILocation(line: 64, column: 5, scope: !59)
!89 = !DILocation(line: 64, column: 11, scope: !59)
!90 = !DILocation(line: 64, column: 15, scope: !59)
!91 = !DILocation(line: 65, column: 5, scope: !59)
!92 = !DILocation(line: 65, column: 11, scope: !59)
!93 = !DILocation(line: 65, column: 16, scope: !59)
!94 = !DILocation(line: 66, column: 12, scope: !59)
!95 = !DILocation(line: 66, column: 5, scope: !59)
!96 = distinct !DISubprogram(name: "ht_create", scope: !2, file: !2, line: 69, type: !97, scopeLine: 69, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !62)
!97 = !DISubroutineType(types: !98)
!98 = !{!26, !23}
!99 = !DILocalVariable(name: "size", arg: 1, scope: !96, file: !2, line: 69, type: !23)
!100 = !DILocation(line: 69, column: 29, scope: !96)
!101 = !DILocalVariable(name: "i", scope: !96, file: !2, line: 70, type: !23)
!102 = !DILocation(line: 70, column: 9, scope: !96)
!103 = !DILocalVariable(name: "ht", scope: !96, file: !2, line: 71, type: !26)
!104 = !DILocation(line: 71, column: 19, scope: !96)
!105 = !DILocation(line: 71, column: 40, scope: !96)
!106 = !DILocation(line: 72, column: 5, scope: !96)
!107 = !DILocation(line: 72, column: 26, scope: !96)
!108 = !DILocation(line: 72, column: 12, scope: !96)
!109 = !DILocation(line: 72, column: 31, scope: !96)
!110 = !DILocation(line: 72, column: 29, scope: !96)
!111 = !DILocation(line: 72, column: 40, scope: !112)
!112 = distinct !DILexicalBlock(scope: !96, file: !2, line: 72, column: 37)
!113 = distinct !{!113, !106, !114, !115}
!114 = !DILocation(line: 72, column: 44, scope: !96)
!115 = !{!"llvm.loop.mustprogress"}
!116 = !DILocation(line: 73, column: 30, scope: !96)
!117 = !DILocation(line: 73, column: 16, scope: !96)
!118 = !DILocation(line: 73, column: 5, scope: !96)
!119 = !DILocation(line: 73, column: 9, scope: !96)
!120 = !DILocation(line: 73, column: 14, scope: !96)
!121 = !DILocation(line: 74, column: 41, scope: !96)
!122 = !DILocation(line: 74, column: 45, scope: !96)
!123 = !DILocation(line: 74, column: 34, scope: !96)
!124 = !DILocation(line: 74, column: 5, scope: !96)
!125 = !DILocation(line: 74, column: 9, scope: !96)
!126 = !DILocation(line: 74, column: 13, scope: !96)
!127 = !DILocation(line: 75, column: 5, scope: !96)
!128 = !DILocation(line: 75, column: 9, scope: !96)
!129 = !DILocation(line: 75, column: 20, scope: !96)
!130 = !DILocation(line: 76, column: 5, scope: !96)
!131 = !DILocation(line: 76, column: 9, scope: !96)
!132 = !DILocation(line: 76, column: 19, scope: !96)
!133 = !DILocation(line: 77, column: 5, scope: !96)
!134 = !DILocation(line: 77, column: 9, scope: !96)
!135 = !DILocation(line: 77, column: 15, scope: !96)
!136 = !DILocation(line: 81, column: 12, scope: !96)
!137 = !DILocation(line: 81, column: 5, scope: !96)
!138 = distinct !DISubprogram(name: "ht_destroy", scope: !2, file: !2, line: 84, type: !139, scopeLine: 84, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !62)
!139 = !DISubroutineType(types: !140)
!140 = !{null, !26}
!141 = !DILocalVariable(name: "ht", arg: 1, scope: !138, file: !2, line: 84, type: !26)
!142 = !DILocation(line: 84, column: 31, scope: !138)
!143 = !DILocalVariable(name: "cur", scope: !138, file: !2, line: 85, type: !17)
!144 = !DILocation(line: 85, column: 21, scope: !138)
!145 = !DILocalVariable(name: "next", scope: !138, file: !2, line: 85, type: !17)
!146 = !DILocation(line: 85, column: 27, scope: !138)
!147 = !DILocalVariable(name: "i", scope: !138, file: !2, line: 86, type: !23)
!148 = !DILocation(line: 86, column: 9, scope: !138)
!149 = !DILocation(line: 95, column: 11, scope: !150)
!150 = distinct !DILexicalBlock(scope: !138, file: !2, line: 95, column: 5)
!151 = !DILocation(line: 95, column: 10, scope: !150)
!152 = !DILocation(line: 95, column: 15, scope: !153)
!153 = distinct !DILexicalBlock(scope: !150, file: !2, line: 95, column: 5)
!154 = !DILocation(line: 95, column: 17, scope: !153)
!155 = !DILocation(line: 95, column: 21, scope: !153)
!156 = !DILocation(line: 95, column: 16, scope: !153)
!157 = !DILocation(line: 95, column: 5, scope: !150)
!158 = !DILocation(line: 96, column: 9, scope: !159)
!159 = distinct !DILexicalBlock(scope: !153, file: !2, line: 95, column: 32)
!160 = !DILocation(line: 96, column: 13, scope: !159)
!161 = !DILocation(line: 96, column: 17, scope: !159)
!162 = !DILocation(line: 96, column: 7, scope: !159)
!163 = !DILocation(line: 103, column: 2, scope: !159)
!164 = !DILocation(line: 103, column: 9, scope: !159)
!165 = !DILocation(line: 104, column: 12, scope: !166)
!166 = distinct !DILexicalBlock(scope: !159, file: !2, line: 103, column: 15)
!167 = !DILocation(line: 104, column: 10, scope: !166)
!168 = !DILocation(line: 105, column: 13, scope: !166)
!169 = !DILocation(line: 105, column: 19, scope: !166)
!170 = !DILocation(line: 105, column: 11, scope: !166)
!171 = !DILocation(line: 106, column: 11, scope: !166)
!172 = !DILocation(line: 106, column: 16, scope: !166)
!173 = !DILocation(line: 106, column: 6, scope: !166)
!174 = !DILocation(line: 107, column: 11, scope: !166)
!175 = !DILocation(line: 107, column: 6, scope: !166)
!176 = distinct !{!176, !163, !177, !115}
!177 = !DILocation(line: 111, column: 2, scope: !159)
!178 = !DILocation(line: 116, column: 5, scope: !159)
!179 = !DILocation(line: 95, column: 28, scope: !153)
!180 = !DILocation(line: 95, column: 5, scope: !153)
!181 = distinct !{!181, !157, !182, !115}
!182 = !DILocation(line: 116, column: 5, scope: !150)
!183 = !DILocation(line: 117, column: 10, scope: !138)
!184 = !DILocation(line: 117, column: 14, scope: !138)
!185 = !DILocation(line: 117, column: 5, scope: !138)
!186 = !DILocation(line: 118, column: 10, scope: !138)
!187 = !DILocation(line: 118, column: 5, scope: !138)
!188 = !DILocation(line: 123, column: 1, scope: !138)
!189 = distinct !DISubprogram(name: "main", scope: !15, file: !15, line: 11, type: !190, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !62)
!190 = !DISubroutineType(types: !191)
!191 = !{!23, !23, !192}
!192 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!193 = !DILocalVariable(name: "argc", arg: 1, scope: !189, file: !15, line: 11, type: !23)
!194 = !DILocation(line: 11, column: 14, scope: !189)
!195 = !DILocalVariable(name: "argv", arg: 2, scope: !189, file: !15, line: 11, type: !192)
!196 = !DILocation(line: 11, column: 26, scope: !189)
!197 = !DILocalVariable(name: "i", scope: !189, file: !15, line: 17, type: !23)
!198 = !DILocation(line: 17, column: 9, scope: !189)
!199 = !DILocalVariable(name: "c", scope: !189, file: !15, line: 17, type: !23)
!200 = !DILocation(line: 17, column: 12, scope: !189)
!201 = !DILocalVariable(name: "n", scope: !189, file: !15, line: 17, type: !23)
!202 = !DILocation(line: 17, column: 17, scope: !189)
!203 = !DILocation(line: 17, column: 23, scope: !189)
!204 = !DILocation(line: 17, column: 28, scope: !189)
!205 = !DILocation(line: 17, column: 22, scope: !189)
!206 = !DILocation(line: 17, column: 41, scope: !189)
!207 = !DILocation(line: 17, column: 36, scope: !189)
!208 = !DILocalVariable(name: "buf", scope: !189, file: !15, line: 18, type: !209)
!209 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 256, elements: !210)
!210 = !{!211}
!211 = !DISubrange(count: 32)
!212 = !DILocation(line: 18, column: 10, scope: !189)
!213 = !DILocalVariable(name: "ht", scope: !189, file: !15, line: 20, type: !26)
!214 = !DILocation(line: 20, column: 19, scope: !189)
!215 = !DILocation(line: 20, column: 34, scope: !189)
!216 = !DILocation(line: 20, column: 24, scope: !189)
!217 = !DILocation(line: 22, column: 11, scope: !218)
!218 = distinct !DILexicalBlock(scope: !189, file: !15, line: 22, column: 5)
!219 = !DILocation(line: 22, column: 10, scope: !218)
!220 = !DILocation(line: 22, column: 15, scope: !221)
!221 = distinct !DILexicalBlock(scope: !218, file: !15, line: 22, column: 5)
!222 = !DILocation(line: 22, column: 18, scope: !221)
!223 = !DILocation(line: 22, column: 16, scope: !221)
!224 = !DILocation(line: 22, column: 5, scope: !218)
!225 = !DILocation(line: 23, column: 10, scope: !226)
!226 = distinct !DILexicalBlock(scope: !221, file: !15, line: 22, column: 26)
!227 = !DILocation(line: 23, column: 21, scope: !226)
!228 = !DILocation(line: 23, column: 2, scope: !226)
!229 = !DILocation(line: 24, column: 32, scope: !226)
!230 = !DILocation(line: 24, column: 15, scope: !226)
!231 = !DILocation(line: 24, column: 19, scope: !226)
!232 = !DILocation(line: 24, column: 3, scope: !226)
!233 = !DILocation(line: 24, column: 26, scope: !226)
!234 = !DILocation(line: 24, column: 30, scope: !226)
!235 = !DILocation(line: 25, column: 5, scope: !226)
!236 = !DILocation(line: 22, column: 22, scope: !221)
!237 = !DILocation(line: 22, column: 5, scope: !221)
!238 = distinct !{!238, !224, !239, !115}
!239 = !DILocation(line: 25, column: 5, scope: !218)
!240 = !DILocation(line: 27, column: 12, scope: !241)
!241 = distinct !DILexicalBlock(scope: !189, file: !15, line: 27, column: 5)
!242 = !DILocation(line: 27, column: 11, scope: !241)
!243 = !DILocation(line: 27, column: 10, scope: !241)
!244 = !DILocation(line: 27, column: 15, scope: !245)
!245 = distinct !DILexicalBlock(scope: !241, file: !15, line: 27, column: 5)
!246 = !DILocation(line: 27, column: 16, scope: !245)
!247 = !DILocation(line: 27, column: 5, scope: !241)
!248 = !DILocation(line: 28, column: 10, scope: !249)
!249 = distinct !DILexicalBlock(scope: !245, file: !15, line: 27, column: 25)
!250 = !DILocation(line: 28, column: 21, scope: !249)
!251 = !DILocation(line: 28, column: 2, scope: !249)
!252 = !DILocation(line: 29, column: 14, scope: !253)
!253 = distinct !DILexicalBlock(scope: !249, file: !15, line: 29, column: 6)
!254 = !DILocation(line: 29, column: 18, scope: !253)
!255 = !DILocation(line: 29, column: 6, scope: !253)
!256 = !DILocation(line: 29, column: 25, scope: !253)
!257 = !DILocation(line: 29, column: 24, scope: !253)
!258 = !DILocation(line: 30, column: 5, scope: !249)
!259 = !DILocation(line: 27, column: 21, scope: !245)
!260 = !DILocation(line: 27, column: 5, scope: !245)
!261 = distinct !{!261, !247, !262, !115}
!262 = !DILocation(line: 30, column: 5, scope: !241)
!263 = !DILocation(line: 32, column: 16, scope: !189)
!264 = !DILocation(line: 32, column: 5, scope: !189)
!265 = !DILocation(line: 34, column: 20, scope: !189)
!266 = !DILocation(line: 34, column: 5, scope: !189)
!267 = !DILocation(line: 35, column: 5, scope: !189)
!268 = distinct !DISubprogram(name: "ht_find_new", scope: !2, file: !2, line: 135, type: !269, scopeLine: 135, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !62)
!269 = !DISubroutineType(types: !270)
!270 = !{!17, !26, !21}
!271 = !DILocalVariable(name: "ht", arg: 1, scope: !268, file: !2, line: 135, type: !26)
!272 = !DILocation(line: 135, column: 50, scope: !268)
!273 = !DILocalVariable(name: "key", arg: 2, scope: !268, file: !2, line: 135, type: !21)
!274 = !DILocation(line: 135, column: 60, scope: !268)
!275 = !DILocalVariable(name: "hash_code", scope: !268, file: !2, line: 136, type: !23)
!276 = !DILocation(line: 136, column: 9, scope: !268)
!277 = !DILocation(line: 136, column: 33, scope: !268)
!278 = !DILocation(line: 136, column: 37, scope: !268)
!279 = !DILocation(line: 136, column: 21, scope: !268)
!280 = !DILocalVariable(name: "prev", scope: !268, file: !2, line: 137, type: !17)
!281 = !DILocation(line: 137, column: 21, scope: !268)
!282 = !DILocalVariable(name: "node", scope: !268, file: !2, line: 137, type: !17)
!283 = !DILocation(line: 137, column: 32, scope: !268)
!284 = !DILocation(line: 137, column: 39, scope: !268)
!285 = !DILocation(line: 137, column: 43, scope: !268)
!286 = !DILocation(line: 137, column: 47, scope: !268)
!287 = !DILocation(line: 138, column: 5, scope: !268)
!288 = !DILocation(line: 138, column: 12, scope: !268)
!289 = !DILocation(line: 139, column: 13, scope: !290)
!290 = distinct !DILexicalBlock(scope: !291, file: !2, line: 139, column: 6)
!291 = distinct !DILexicalBlock(scope: !268, file: !2, line: 138, column: 18)
!292 = !DILocation(line: 139, column: 18, scope: !290)
!293 = !DILocation(line: 139, column: 24, scope: !290)
!294 = !DILocation(line: 139, column: 6, scope: !290)
!295 = !DILocation(line: 139, column: 29, scope: !290)
!296 = !DILocation(line: 139, column: 42, scope: !290)
!297 = !DILocation(line: 139, column: 35, scope: !290)
!298 = !DILocation(line: 140, column: 9, scope: !291)
!299 = !DILocation(line: 140, column: 7, scope: !291)
!300 = !DILocation(line: 141, column: 9, scope: !291)
!301 = !DILocation(line: 141, column: 15, scope: !291)
!302 = !DILocation(line: 141, column: 7, scope: !291)
!303 = distinct !{!303, !287, !304, !115}
!304 = !DILocation(line: 145, column: 5, scope: !268)
!305 = !DILocation(line: 146, column: 5, scope: !268)
!306 = !DILocation(line: 146, column: 9, scope: !268)
!307 = !DILocation(line: 146, column: 14, scope: !268)
!308 = !DILocation(line: 147, column: 9, scope: !309)
!309 = distinct !DILexicalBlock(scope: !268, file: !2, line: 147, column: 9)
!310 = !DILocation(line: 148, column: 37, scope: !311)
!311 = distinct !DILexicalBlock(scope: !309, file: !2, line: 147, column: 15)
!312 = !DILocation(line: 148, column: 22, scope: !311)
!313 = !DILocation(line: 148, column: 9, scope: !311)
!314 = !DILocation(line: 148, column: 15, scope: !311)
!315 = !DILocation(line: 148, column: 20, scope: !311)
!316 = !DILocation(line: 148, column: 2, scope: !311)
!317 = !DILocation(line: 150, column: 45, scope: !318)
!318 = distinct !DILexicalBlock(scope: !309, file: !2, line: 149, column: 12)
!319 = !DILocation(line: 150, column: 30, scope: !318)
!320 = !DILocation(line: 150, column: 9, scope: !318)
!321 = !DILocation(line: 150, column: 13, scope: !318)
!322 = !DILocation(line: 150, column: 17, scope: !318)
!323 = !DILocation(line: 150, column: 28, scope: !318)
!324 = !DILocation(line: 150, column: 2, scope: !318)
!325 = !DILocation(line: 152, column: 1, scope: !268)
!326 = distinct !DISubprogram(name: "ht_find", scope: !2, file: !2, line: 125, type: !269, scopeLine: 125, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !62)
!327 = !DILocalVariable(name: "ht", arg: 1, scope: !326, file: !2, line: 125, type: !26)
!328 = !DILocation(line: 125, column: 46, scope: !326)
!329 = !DILocalVariable(name: "key", arg: 2, scope: !326, file: !2, line: 125, type: !21)
!330 = !DILocation(line: 125, column: 56, scope: !326)
!331 = !DILocalVariable(name: "hash_code", scope: !326, file: !2, line: 126, type: !23)
!332 = !DILocation(line: 126, column: 9, scope: !326)
!333 = !DILocation(line: 126, column: 33, scope: !326)
!334 = !DILocation(line: 126, column: 37, scope: !326)
!335 = !DILocation(line: 126, column: 21, scope: !326)
!336 = !DILocalVariable(name: "node", scope: !326, file: !2, line: 127, type: !17)
!337 = !DILocation(line: 127, column: 21, scope: !326)
!338 = !DILocation(line: 127, column: 28, scope: !326)
!339 = !DILocation(line: 127, column: 32, scope: !326)
!340 = !DILocation(line: 127, column: 36, scope: !326)
!341 = !DILocation(line: 128, column: 5, scope: !326)
!342 = !DILocation(line: 128, column: 12, scope: !326)
!343 = !DILocation(line: 129, column: 13, scope: !344)
!344 = distinct !DILexicalBlock(scope: !345, file: !2, line: 129, column: 6)
!345 = distinct !DILexicalBlock(scope: !326, file: !2, line: 128, column: 18)
!346 = !DILocation(line: 129, column: 18, scope: !344)
!347 = !DILocation(line: 129, column: 24, scope: !344)
!348 = !DILocation(line: 129, column: 6, scope: !344)
!349 = !DILocation(line: 129, column: 29, scope: !344)
!350 = !DILocation(line: 129, column: 42, scope: !344)
!351 = !DILocation(line: 129, column: 35, scope: !344)
!352 = !DILocation(line: 130, column: 9, scope: !345)
!353 = !DILocation(line: 130, column: 15, scope: !345)
!354 = !DILocation(line: 130, column: 7, scope: !345)
!355 = distinct !{!355, !341, !356, !115}
!356 = !DILocation(line: 131, column: 5, scope: !326)
!357 = !DILocation(line: 132, column: 5, scope: !326)
!358 = !DILocation(line: 133, column: 1, scope: !326)
!359 = distinct !DISubprogram(name: "ht_hashcode", scope: !2, file: !2, line: 46, type: !360, scopeLine: 46, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !62)
!360 = !DISubroutineType(types: !361)
!361 = !{!23, !26, !21}
!362 = !DILocalVariable(name: "ht", arg: 1, scope: !359, file: !2, line: 46, type: !26)
!363 = !DILocation(line: 46, column: 38, scope: !359)
!364 = !DILocalVariable(name: "key", arg: 2, scope: !359, file: !2, line: 46, type: !21)
!365 = !DILocation(line: 46, column: 48, scope: !359)
!366 = !DILocalVariable(name: "val", scope: !359, file: !2, line: 47, type: !49)
!367 = !DILocation(line: 47, column: 19, scope: !359)
!368 = !DILocation(line: 48, column: 5, scope: !359)
!369 = !DILocation(line: 48, column: 13, scope: !370)
!370 = distinct !DILexicalBlock(scope: !371, file: !2, line: 48, column: 5)
!371 = distinct !DILexicalBlock(scope: !359, file: !2, line: 48, column: 5)
!372 = !DILocation(line: 48, column: 12, scope: !370)
!373 = !DILocation(line: 48, column: 5, scope: !371)
!374 = !DILocation(line: 48, column: 35, scope: !370)
!375 = !DILocation(line: 48, column: 33, scope: !370)
!376 = !DILocation(line: 48, column: 42, scope: !370)
!377 = !DILocation(line: 48, column: 41, scope: !370)
!378 = !DILocation(line: 48, column: 39, scope: !370)
!379 = !DILocation(line: 48, column: 29, scope: !370)
!380 = !DILocation(line: 48, column: 25, scope: !370)
!381 = !DILocation(line: 48, column: 18, scope: !370)
!382 = !DILocation(line: 48, column: 5, scope: !370)
!383 = distinct !{!383, !373, !384, !115}
!384 = !DILocation(line: 48, column: 42, scope: !371)
!385 = !DILocation(line: 49, column: 12, scope: !359)
!386 = !DILocation(line: 49, column: 18, scope: !359)
!387 = !DILocation(line: 49, column: 22, scope: !359)
!388 = !DILocation(line: 49, column: 16, scope: !359)
!389 = !DILocation(line: 49, column: 11, scope: !359)
!390 = !DILocation(line: 49, column: 5, scope: !359)
