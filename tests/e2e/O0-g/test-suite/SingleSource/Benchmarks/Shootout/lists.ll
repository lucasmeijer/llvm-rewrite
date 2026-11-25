; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.DLL = type { i32, ptr, ptr }

@.str = private unnamed_addr constant [12 x i8] c"length: %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [28 x i8] c"i:%3d  v:%3d  n:%3d  p:%3d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [34 x i8] c"[last entry points to list head]\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [31 x i8] c"[val of next of tail is:  %d]\0A\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [27 x i8] c"li2 and li1 are not equal\0A\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [25 x i8] c"li2 should be empty now\0A\00", align 1, !dbg !27
@.str.6 = private unnamed_addr constant [25 x i8] c"li3 should be empty now\0A\00", align 1, !dbg !32
@.str.7 = private unnamed_addr constant [42 x i8] c"li1 first value wrong, wanted %d, got %d\0A\00", align 1, !dbg !34
@.str.8 = private unnamed_addr constant [37 x i8] c"last value wrong, wanted %d, got %d\0A\00", align 1, !dbg !39
@.str.9 = private unnamed_addr constant [42 x i8] c"li2 first value wrong, wanted %d, got %d\0A\00", align 1, !dbg !44
@.str.10 = private unnamed_addr constant [35 x i8] c"li1 size wrong, wanted %d, got %d\0A\00", align 1, !dbg !46
@.str.11 = private unnamed_addr constant [27 x i8] c"li1 and li2 are not equal\0A\00", align 1, !dbg !51
@.str.12 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !53

; Function Attrs: noinline nounwind uwtable
define dso_local void @list_push_tail(ptr noundef %0, ptr noundef %1) #0 !dbg !77 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !81, !DIExpression(), !82)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !83, !DIExpression(), !84)
    #dbg_declare(ptr %5, !85, !DIExpression(), !86)
  %6 = load ptr, ptr %3, align 8, !dbg !87
  %7 = getelementptr inbounds nuw %struct.DLL, ptr %6, i32 0, i32 2, !dbg !88
  %8 = load ptr, ptr %7, align 8, !dbg !88
  store ptr %8, ptr %5, align 8, !dbg !86
  %9 = load ptr, ptr %4, align 8, !dbg !89
  %10 = load ptr, ptr %5, align 8, !dbg !90
  %11 = getelementptr inbounds nuw %struct.DLL, ptr %10, i32 0, i32 1, !dbg !91
  store ptr %9, ptr %11, align 8, !dbg !92
  %12 = load ptr, ptr %3, align 8, !dbg !93
  %13 = load ptr, ptr %4, align 8, !dbg !94
  %14 = getelementptr inbounds nuw %struct.DLL, ptr %13, i32 0, i32 1, !dbg !95
  store ptr %12, ptr %14, align 8, !dbg !96
  %15 = load ptr, ptr %4, align 8, !dbg !97
  %16 = load ptr, ptr %3, align 8, !dbg !98
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 2, !dbg !99
  store ptr %15, ptr %17, align 8, !dbg !100
  %18 = load ptr, ptr %5, align 8, !dbg !101
  %19 = load ptr, ptr %4, align 8, !dbg !102
  %20 = getelementptr inbounds nuw %struct.DLL, ptr %19, i32 0, i32 2, !dbg !103
  store ptr %18, ptr %20, align 8, !dbg !104
  %21 = load ptr, ptr %3, align 8, !dbg !105
  %22 = getelementptr inbounds nuw %struct.DLL, ptr %21, i32 0, i32 0, !dbg !106
  %23 = load i32, ptr %22, align 8, !dbg !107
  %24 = add nsw i32 %23, 1, !dbg !107
  store i32 %24, ptr %22, align 8, !dbg !107
  ret void, !dbg !108
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @list_pop_tail(ptr noundef %0) #0 !dbg !109 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !112, !DIExpression(), !113)
    #dbg_declare(ptr %4, !114, !DIExpression(), !115)
    #dbg_declare(ptr %5, !116, !DIExpression(), !117)
  %6 = load ptr, ptr %3, align 8, !dbg !118
  %7 = call i32 @list_empty(ptr noundef %6), !dbg !120
  %8 = icmp ne i32 %7, 0, !dbg !120
  br i1 %8, label %9, label %10, !dbg !120

9:                                                ; preds = %1
  store ptr null, ptr %2, align 8, !dbg !121
  br label %28, !dbg !121

10:                                               ; preds = %1
  %11 = load ptr, ptr %3, align 8, !dbg !122
  %12 = getelementptr inbounds nuw %struct.DLL, ptr %11, i32 0, i32 2, !dbg !123
  %13 = load ptr, ptr %12, align 8, !dbg !123
  store ptr %13, ptr %5, align 8, !dbg !124
  %14 = load ptr, ptr %5, align 8, !dbg !125
  %15 = getelementptr inbounds nuw %struct.DLL, ptr %14, i32 0, i32 2, !dbg !126
  %16 = load ptr, ptr %15, align 8, !dbg !126
  store ptr %16, ptr %4, align 8, !dbg !127
  %17 = load ptr, ptr %3, align 8, !dbg !128
  %18 = load ptr, ptr %4, align 8, !dbg !129
  %19 = getelementptr inbounds nuw %struct.DLL, ptr %18, i32 0, i32 1, !dbg !130
  store ptr %17, ptr %19, align 8, !dbg !131
  %20 = load ptr, ptr %4, align 8, !dbg !132
  %21 = load ptr, ptr %3, align 8, !dbg !133
  %22 = getelementptr inbounds nuw %struct.DLL, ptr %21, i32 0, i32 2, !dbg !134
  store ptr %20, ptr %22, align 8, !dbg !135
  %23 = load ptr, ptr %3, align 8, !dbg !136
  %24 = getelementptr inbounds nuw %struct.DLL, ptr %23, i32 0, i32 0, !dbg !137
  %25 = load i32, ptr %24, align 8, !dbg !138
  %26 = add nsw i32 %25, -1, !dbg !138
  store i32 %26, ptr %24, align 8, !dbg !138
  %27 = load ptr, ptr %5, align 8, !dbg !139
  store ptr %27, ptr %2, align 8, !dbg !140
  br label %28, !dbg !140

28:                                               ; preds = %10, %9
  %29 = load ptr, ptr %2, align 8, !dbg !141
  ret ptr %29, !dbg !141
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @list_empty(ptr noundef %0) #0 !dbg !142 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !145, !DIExpression(), !146)
  %3 = load ptr, ptr %2, align 8, !dbg !147
  %4 = call i32 @list_length(ptr noundef %3), !dbg !148
  %5 = icmp eq i32 %4, 0, !dbg !149
  %6 = zext i1 %5 to i32, !dbg !149
  ret i32 %6, !dbg !150
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @list_push_head(ptr noundef %0, ptr noundef %1) #0 !dbg !151 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !152, !DIExpression(), !153)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !154, !DIExpression(), !155)
    #dbg_declare(ptr %5, !156, !DIExpression(), !157)
  %6 = load ptr, ptr %3, align 8, !dbg !158
  %7 = getelementptr inbounds nuw %struct.DLL, ptr %6, i32 0, i32 1, !dbg !159
  %8 = load ptr, ptr %7, align 8, !dbg !159
  store ptr %8, ptr %5, align 8, !dbg !157
  %9 = load ptr, ptr %4, align 8, !dbg !160
  %10 = load ptr, ptr %3, align 8, !dbg !161
  %11 = getelementptr inbounds nuw %struct.DLL, ptr %10, i32 0, i32 1, !dbg !162
  store ptr %9, ptr %11, align 8, !dbg !163
  %12 = load ptr, ptr %4, align 8, !dbg !164
  %13 = load ptr, ptr %5, align 8, !dbg !165
  %14 = getelementptr inbounds nuw %struct.DLL, ptr %13, i32 0, i32 2, !dbg !166
  store ptr %12, ptr %14, align 8, !dbg !167
  %15 = load ptr, ptr %5, align 8, !dbg !168
  %16 = load ptr, ptr %4, align 8, !dbg !169
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 1, !dbg !170
  store ptr %15, ptr %17, align 8, !dbg !171
  %18 = load ptr, ptr %3, align 8, !dbg !172
  %19 = load ptr, ptr %4, align 8, !dbg !173
  %20 = getelementptr inbounds nuw %struct.DLL, ptr %19, i32 0, i32 2, !dbg !174
  store ptr %18, ptr %20, align 8, !dbg !175
  %21 = load ptr, ptr %3, align 8, !dbg !176
  %22 = getelementptr inbounds nuw %struct.DLL, ptr %21, i32 0, i32 0, !dbg !177
  %23 = load i32, ptr %22, align 8, !dbg !178
  %24 = add nsw i32 %23, 1, !dbg !178
  store i32 %24, ptr %22, align 8, !dbg !178
  ret void, !dbg !179
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @list_pop_head(ptr noundef %0) #0 !dbg !180 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !181, !DIExpression(), !182)
    #dbg_declare(ptr %4, !183, !DIExpression(), !184)
  %5 = load ptr, ptr %3, align 8, !dbg !185
  %6 = call i32 @list_empty(ptr noundef %5), !dbg !187
  %7 = icmp ne i32 %6, 0, !dbg !187
  br i1 %7, label %8, label %9, !dbg !187

8:                                                ; preds = %1
  store ptr null, ptr %2, align 8, !dbg !188
  br label %28, !dbg !188

9:                                                ; preds = %1
  %10 = load ptr, ptr %3, align 8, !dbg !189
  %11 = getelementptr inbounds nuw %struct.DLL, ptr %10, i32 0, i32 1, !dbg !190
  %12 = load ptr, ptr %11, align 8, !dbg !190
  store ptr %12, ptr %4, align 8, !dbg !191
  %13 = load ptr, ptr %4, align 8, !dbg !192
  %14 = getelementptr inbounds nuw %struct.DLL, ptr %13, i32 0, i32 1, !dbg !193
  %15 = load ptr, ptr %14, align 8, !dbg !193
  %16 = load ptr, ptr %3, align 8, !dbg !194
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 1, !dbg !195
  store ptr %15, ptr %17, align 8, !dbg !196
  %18 = load ptr, ptr %3, align 8, !dbg !197
  %19 = load ptr, ptr %4, align 8, !dbg !198
  %20 = getelementptr inbounds nuw %struct.DLL, ptr %19, i32 0, i32 1, !dbg !199
  %21 = load ptr, ptr %20, align 8, !dbg !199
  %22 = getelementptr inbounds nuw %struct.DLL, ptr %21, i32 0, i32 2, !dbg !200
  store ptr %18, ptr %22, align 8, !dbg !201
  %23 = load ptr, ptr %3, align 8, !dbg !202
  %24 = getelementptr inbounds nuw %struct.DLL, ptr %23, i32 0, i32 0, !dbg !203
  %25 = load i32, ptr %24, align 8, !dbg !204
  %26 = add nsw i32 %25, -1, !dbg !204
  store i32 %26, ptr %24, align 8, !dbg !204
  %27 = load ptr, ptr %4, align 8, !dbg !205
  store ptr %27, ptr %2, align 8, !dbg !206
  br label %28, !dbg !206

28:                                               ; preds = %9, %8
  %29 = load ptr, ptr %2, align 8, !dbg !207
  ret ptr %29, !dbg !207
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @list_equal(ptr noundef %0, ptr noundef %1) #0 !dbg !208 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !211, !DIExpression(), !212)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !213, !DIExpression(), !214)
    #dbg_declare(ptr %6, !215, !DIExpression(), !216)
    #dbg_declare(ptr %7, !217, !DIExpression(), !218)
  %8 = load ptr, ptr %4, align 8, !dbg !219
  store ptr %8, ptr %6, align 8, !dbg !221
  %9 = load ptr, ptr %5, align 8, !dbg !222
  store ptr %9, ptr %7, align 8, !dbg !223
  br label %10, !dbg !224

10:                                               ; preds = %26, %2
  %11 = load ptr, ptr %6, align 8, !dbg !225
  %12 = getelementptr inbounds nuw %struct.DLL, ptr %11, i32 0, i32 1, !dbg !227
  %13 = load ptr, ptr %12, align 8, !dbg !227
  %14 = load ptr, ptr %4, align 8, !dbg !228
  %15 = icmp ne ptr %13, %14, !dbg !229
  br i1 %15, label %16, label %33, !dbg !230

16:                                               ; preds = %10
  %17 = load ptr, ptr %6, align 8, !dbg !231
  %18 = getelementptr inbounds nuw %struct.DLL, ptr %17, i32 0, i32 0, !dbg !234
  %19 = load i32, ptr %18, align 8, !dbg !234
  %20 = load ptr, ptr %7, align 8, !dbg !235
  %21 = getelementptr inbounds nuw %struct.DLL, ptr %20, i32 0, i32 0, !dbg !236
  %22 = load i32, ptr %21, align 8, !dbg !236
  %23 = icmp ne i32 %19, %22, !dbg !237
  br i1 %23, label %24, label %25, !dbg !237

24:                                               ; preds = %16
  store i32 0, ptr %3, align 4, !dbg !238
  br label %49, !dbg !238

25:                                               ; preds = %16
  br label %26, !dbg !239

26:                                               ; preds = %25
  %27 = load ptr, ptr %6, align 8, !dbg !240
  %28 = getelementptr inbounds nuw %struct.DLL, ptr %27, i32 0, i32 1, !dbg !241
  %29 = load ptr, ptr %28, align 8, !dbg !241
  store ptr %29, ptr %6, align 8, !dbg !242
  %30 = load ptr, ptr %7, align 8, !dbg !243
  %31 = getelementptr inbounds nuw %struct.DLL, ptr %30, i32 0, i32 1, !dbg !244
  %32 = load ptr, ptr %31, align 8, !dbg !244
  store ptr %32, ptr %7, align 8, !dbg !245
  br label %10, !dbg !246, !llvm.loop !247

33:                                               ; preds = %10
  %34 = load ptr, ptr %6, align 8, !dbg !250
  %35 = getelementptr inbounds nuw %struct.DLL, ptr %34, i32 0, i32 0, !dbg !252
  %36 = load i32, ptr %35, align 8, !dbg !252
  %37 = load ptr, ptr %7, align 8, !dbg !253
  %38 = getelementptr inbounds nuw %struct.DLL, ptr %37, i32 0, i32 0, !dbg !254
  %39 = load i32, ptr %38, align 8, !dbg !254
  %40 = icmp ne i32 %36, %39, !dbg !255
  br i1 %40, label %41, label %42, !dbg !255

41:                                               ; preds = %33
  store i32 0, ptr %3, align 4, !dbg !256
  br label %49, !dbg !256

42:                                               ; preds = %33
  %43 = load ptr, ptr %7, align 8, !dbg !257
  %44 = getelementptr inbounds nuw %struct.DLL, ptr %43, i32 0, i32 1, !dbg !258
  %45 = load ptr, ptr %44, align 8, !dbg !258
  %46 = load ptr, ptr %5, align 8, !dbg !259
  %47 = icmp eq ptr %45, %46, !dbg !260
  %48 = zext i1 %47 to i32, !dbg !260
  store i32 %48, ptr %3, align 4, !dbg !261
  br label %49, !dbg !261

49:                                               ; preds = %42, %41, %24
  %50 = load i32, ptr %3, align 4, !dbg !262
  ret i32 %50, !dbg !262
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @list_print(ptr noundef %0, ptr noundef %1) #0 !dbg !263 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !267, !DIExpression(), !268)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !269, !DIExpression(), !270)
    #dbg_declare(ptr %5, !271, !DIExpression(), !272)
    #dbg_declare(ptr %6, !273, !DIExpression(), !274)
  %8 = load ptr, ptr %4, align 8, !dbg !275
  %9 = getelementptr inbounds nuw %struct.DLL, ptr %8, i32 0, i32 1, !dbg !276
  %10 = load ptr, ptr %9, align 8, !dbg !276
  store ptr %10, ptr %6, align 8, !dbg !274
    #dbg_declare(ptr %7, !277, !DIExpression(), !278)
  store i32 0, ptr %7, align 4, !dbg !278
  %11 = load ptr, ptr %3, align 8, !dbg !279
  %12 = call i32 @puts(ptr noundef %11), !dbg !280
  %13 = load ptr, ptr %4, align 8, !dbg !281
  %14 = call i32 @list_length(ptr noundef %13), !dbg !282
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14), !dbg !283
  %16 = load ptr, ptr %4, align 8, !dbg !284
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 1, !dbg !286
  %18 = load ptr, ptr %17, align 8, !dbg !286
  store ptr %18, ptr %5, align 8, !dbg !287
  br label %19, !dbg !288

19:                                               ; preds = %42, %2
  %20 = load ptr, ptr %5, align 8, !dbg !289
  %21 = getelementptr inbounds nuw %struct.DLL, ptr %20, i32 0, i32 1, !dbg !291
  %22 = load ptr, ptr %21, align 8, !dbg !291
  %23 = load ptr, ptr %6, align 8, !dbg !292
  %24 = icmp ne ptr %22, %23, !dbg !293
  br i1 %24, label %25, label %46, !dbg !294

25:                                               ; preds = %19
  %26 = load i32, ptr %7, align 4, !dbg !295
  %27 = add nsw i32 %26, 1, !dbg !295
  store i32 %27, ptr %7, align 4, !dbg !295
  %28 = load ptr, ptr %5, align 8, !dbg !297
  %29 = getelementptr inbounds nuw %struct.DLL, ptr %28, i32 0, i32 0, !dbg !298
  %30 = load i32, ptr %29, align 8, !dbg !298
  %31 = load ptr, ptr %5, align 8, !dbg !299
  %32 = getelementptr inbounds nuw %struct.DLL, ptr %31, i32 0, i32 1, !dbg !300
  %33 = load ptr, ptr %32, align 8, !dbg !300
  %34 = getelementptr inbounds nuw %struct.DLL, ptr %33, i32 0, i32 0, !dbg !301
  %35 = load i32, ptr %34, align 8, !dbg !301
  %36 = load ptr, ptr %5, align 8, !dbg !302
  %37 = getelementptr inbounds nuw %struct.DLL, ptr %36, i32 0, i32 2, !dbg !303
  %38 = load ptr, ptr %37, align 8, !dbg !303
  %39 = getelementptr inbounds nuw %struct.DLL, ptr %38, i32 0, i32 0, !dbg !304
  %40 = load i32, ptr %39, align 8, !dbg !304
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %27, i32 noundef %30, i32 noundef %35, i32 noundef %40), !dbg !305
  br label %42, !dbg !306

42:                                               ; preds = %25
  %43 = load ptr, ptr %5, align 8, !dbg !307
  %44 = getelementptr inbounds nuw %struct.DLL, ptr %43, i32 0, i32 1, !dbg !308
  %45 = load ptr, ptr %44, align 8, !dbg !308
  store ptr %45, ptr %5, align 8, !dbg !309
  br label %19, !dbg !310, !llvm.loop !311

46:                                               ; preds = %19
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !313
  %48 = load ptr, ptr %5, align 8, !dbg !314
  %49 = getelementptr inbounds nuw %struct.DLL, ptr %48, i32 0, i32 1, !dbg !315
  %50 = load ptr, ptr %49, align 8, !dbg !315
  %51 = getelementptr inbounds nuw %struct.DLL, ptr %50, i32 0, i32 0, !dbg !316
  %52 = load i32, ptr %51, align 8, !dbg !316
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %52), !dbg !317
  ret void, !dbg !318
}

declare i32 @puts(ptr noundef) #1

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @list_length(ptr noundef %0) #0 !dbg !319 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !320, !DIExpression(), !321)
  %3 = load ptr, ptr %2, align 8, !dbg !322
  %4 = getelementptr inbounds nuw %struct.DLL, ptr %3, i32 0, i32 0, !dbg !323
  %5 = load i32, ptr %4, align 8, !dbg !323
  ret i32 %5, !dbg !324
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @list_new() #0 !dbg !325 {
  %1 = alloca ptr, align 8
    #dbg_declare(ptr %1, !327, !DIExpression(), !328)
  %2 = call noalias ptr @malloc(i64 noundef 24) #6, !dbg !329
  store ptr %2, ptr %1, align 8, !dbg !328
  %3 = load ptr, ptr %1, align 8, !dbg !330
  %4 = load ptr, ptr %1, align 8, !dbg !331
  %5 = getelementptr inbounds nuw %struct.DLL, ptr %4, i32 0, i32 1, !dbg !332
  store ptr %3, ptr %5, align 8, !dbg !333
  %6 = load ptr, ptr %1, align 8, !dbg !334
  %7 = load ptr, ptr %1, align 8, !dbg !335
  %8 = getelementptr inbounds nuw %struct.DLL, ptr %7, i32 0, i32 2, !dbg !336
  store ptr %6, ptr %8, align 8, !dbg !337
  %9 = load ptr, ptr %1, align 8, !dbg !338
  %10 = getelementptr inbounds nuw %struct.DLL, ptr %9, i32 0, i32 0, !dbg !339
  store i32 0, ptr %10, align 8, !dbg !340
  %11 = load ptr, ptr %1, align 8, !dbg !341
  ret ptr %11, !dbg !342
}

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #2

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @list_sequence(i32 noundef %0, i32 noundef %1) #0 !dbg !343 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !346, !DIExpression(), !347)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !348, !DIExpression(), !349)
    #dbg_declare(ptr %5, !350, !DIExpression(), !351)
    #dbg_declare(ptr %6, !352, !DIExpression(), !353)
    #dbg_declare(ptr %7, !354, !DIExpression(), !355)
    #dbg_declare(ptr %8, !356, !DIExpression(), !357)
    #dbg_declare(ptr %9, !358, !DIExpression(), !359)
  %10 = load i32, ptr %3, align 4, !dbg !360
  %11 = load i32, ptr %4, align 4, !dbg !362
  %12 = icmp sgt i32 %10, %11, !dbg !363
  br i1 %12, label %13, label %17, !dbg !363

13:                                               ; preds = %2
  %14 = load i32, ptr %3, align 4, !dbg !364
  store i32 %14, ptr %6, align 4, !dbg !366
  %15 = load i32, ptr %4, align 4, !dbg !367
  store i32 %15, ptr %3, align 4, !dbg !368
  %16 = load i32, ptr %6, align 4, !dbg !369
  store i32 %16, ptr %4, align 4, !dbg !370
  br label %17, !dbg !371

17:                                               ; preds = %13, %2
  %18 = load i32, ptr %4, align 4, !dbg !372
  %19 = load i32, ptr %3, align 4, !dbg !373
  %20 = sub nsw i32 %18, %19, !dbg !374
  %21 = add nsw i32 %20, 1, !dbg !375
  store i32 %21, ptr %5, align 4, !dbg !376
  %22 = load i32, ptr %5, align 4, !dbg !377
  %23 = add nsw i32 %22, 1, !dbg !378
  %24 = sext i32 %23 to i64, !dbg !379
  %25 = mul i64 %24, 24, !dbg !380
  %26 = call noalias ptr @malloc(i64 noundef %25) #6, !dbg !381
  store ptr %26, ptr %9, align 8, !dbg !382
  %27 = load i32, ptr %3, align 4, !dbg !383
  %28 = add nsw i32 %27, -1, !dbg !383
  store i32 %28, ptr %3, align 4, !dbg !383
  store i32 0, ptr %7, align 4, !dbg !384
  store i32 1, ptr %8, align 4, !dbg !386
  br label %29, !dbg !387

29:                                               ; preds = %61, %17
  %30 = load i32, ptr %7, align 4, !dbg !388
  %31 = load i32, ptr %5, align 4, !dbg !390
  %32 = icmp slt i32 %30, %31, !dbg !391
  br i1 %32, label %33, label %66, !dbg !392

33:                                               ; preds = %29
  %34 = load ptr, ptr %9, align 8, !dbg !393
  %35 = load i32, ptr %7, align 4, !dbg !395
  %36 = add nsw i32 %35, 1, !dbg !396
  %37 = sext i32 %36 to i64, !dbg !393
  %38 = getelementptr inbounds %struct.DLL, ptr %34, i64 %37, !dbg !393
  %39 = load ptr, ptr %9, align 8, !dbg !397
  %40 = load i32, ptr %7, align 4, !dbg !398
  %41 = sext i32 %40 to i64, !dbg !397
  %42 = getelementptr inbounds %struct.DLL, ptr %39, i64 %41, !dbg !397
  %43 = getelementptr inbounds nuw %struct.DLL, ptr %42, i32 0, i32 1, !dbg !399
  store ptr %38, ptr %43, align 8, !dbg !400
  %44 = load ptr, ptr %9, align 8, !dbg !401
  %45 = load i32, ptr %8, align 4, !dbg !402
  %46 = sub nsw i32 %45, 1, !dbg !403
  %47 = sext i32 %46 to i64, !dbg !401
  %48 = getelementptr inbounds %struct.DLL, ptr %44, i64 %47, !dbg !401
  %49 = load ptr, ptr %9, align 8, !dbg !404
  %50 = load i32, ptr %8, align 4, !dbg !405
  %51 = sext i32 %50 to i64, !dbg !404
  %52 = getelementptr inbounds %struct.DLL, ptr %49, i64 %51, !dbg !404
  %53 = getelementptr inbounds nuw %struct.DLL, ptr %52, i32 0, i32 2, !dbg !406
  store ptr %48, ptr %53, align 8, !dbg !407
  %54 = load i32, ptr %3, align 4, !dbg !408
  %55 = add nsw i32 %54, 1, !dbg !408
  store i32 %55, ptr %3, align 4, !dbg !408
  %56 = load ptr, ptr %9, align 8, !dbg !409
  %57 = load i32, ptr %7, align 4, !dbg !410
  %58 = sext i32 %57 to i64, !dbg !409
  %59 = getelementptr inbounds %struct.DLL, ptr %56, i64 %58, !dbg !409
  %60 = getelementptr inbounds nuw %struct.DLL, ptr %59, i32 0, i32 0, !dbg !411
  store i32 %54, ptr %60, align 8, !dbg !412
  br label %61, !dbg !413

61:                                               ; preds = %33
  %62 = load i32, ptr %7, align 4, !dbg !414
  %63 = add nsw i32 %62, 1, !dbg !414
  store i32 %63, ptr %7, align 4, !dbg !414
  %64 = load i32, ptr %8, align 4, !dbg !415
  %65 = add nsw i32 %64, 1, !dbg !415
  store i32 %65, ptr %8, align 4, !dbg !415
  br label %29, !dbg !416, !llvm.loop !417

66:                                               ; preds = %29
  %67 = load ptr, ptr %9, align 8, !dbg !419
  %68 = load i32, ptr %5, align 4, !dbg !420
  %69 = sext i32 %68 to i64, !dbg !419
  %70 = getelementptr inbounds %struct.DLL, ptr %67, i64 %69, !dbg !419
  %71 = load ptr, ptr %9, align 8, !dbg !421
  %72 = getelementptr inbounds %struct.DLL, ptr %71, i64 0, !dbg !421
  %73 = getelementptr inbounds nuw %struct.DLL, ptr %72, i32 0, i32 2, !dbg !422
  store ptr %70, ptr %73, align 8, !dbg !423
  %74 = load ptr, ptr %9, align 8, !dbg !424
  %75 = getelementptr inbounds %struct.DLL, ptr %74, i64 0, !dbg !424
  %76 = load ptr, ptr %9, align 8, !dbg !425
  %77 = load i32, ptr %5, align 4, !dbg !426
  %78 = sext i32 %77 to i64, !dbg !425
  %79 = getelementptr inbounds %struct.DLL, ptr %76, i64 %78, !dbg !425
  %80 = getelementptr inbounds nuw %struct.DLL, ptr %79, i32 0, i32 1, !dbg !427
  store ptr %75, ptr %80, align 8, !dbg !428
  %81 = load ptr, ptr %9, align 8, !dbg !429
  %82 = load i32, ptr %5, align 4, !dbg !430
  %83 = sub nsw i32 %82, 1, !dbg !431
  %84 = sext i32 %83 to i64, !dbg !429
  %85 = getelementptr inbounds %struct.DLL, ptr %81, i64 %84, !dbg !429
  %86 = load ptr, ptr %9, align 8, !dbg !432
  %87 = load i32, ptr %5, align 4, !dbg !433
  %88 = sext i32 %87 to i64, !dbg !432
  %89 = getelementptr inbounds %struct.DLL, ptr %86, i64 %88, !dbg !432
  %90 = getelementptr inbounds nuw %struct.DLL, ptr %89, i32 0, i32 2, !dbg !434
  store ptr %85, ptr %90, align 8, !dbg !435
  %91 = load i32, ptr %3, align 4, !dbg !436
  %92 = load ptr, ptr %9, align 8, !dbg !437
  %93 = load i32, ptr %5, align 4, !dbg !438
  %94 = sext i32 %93 to i64, !dbg !437
  %95 = getelementptr inbounds %struct.DLL, ptr %92, i64 %94, !dbg !437
  %96 = getelementptr inbounds nuw %struct.DLL, ptr %95, i32 0, i32 0, !dbg !439
  store i32 %91, ptr %96, align 8, !dbg !440
  %97 = load i32, ptr %5, align 4, !dbg !441
  %98 = load ptr, ptr %9, align 8, !dbg !442
  %99 = getelementptr inbounds %struct.DLL, ptr %98, i64 0, !dbg !442
  %100 = getelementptr inbounds nuw %struct.DLL, ptr %99, i32 0, i32 0, !dbg !443
  store i32 %97, ptr %100, align 8, !dbg !444
  %101 = load ptr, ptr %9, align 8, !dbg !445
  ret ptr %101, !dbg !446
}

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @list_copy(ptr noundef %0) #0 !dbg !447 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !448, !DIExpression(), !449)
    #dbg_declare(ptr %3, !450, !DIExpression(), !451)
    #dbg_declare(ptr %4, !452, !DIExpression(), !453)
    #dbg_declare(ptr %5, !454, !DIExpression(), !455)
  %8 = load ptr, ptr %2, align 8, !dbg !456
  %9 = call i32 @list_length(ptr noundef %8), !dbg !457
  store i32 %9, ptr %5, align 4, !dbg !455
    #dbg_declare(ptr %6, !458, !DIExpression(), !459)
    #dbg_declare(ptr %7, !460, !DIExpression(), !461)
  %10 = load i32, ptr %5, align 4, !dbg !462
  %11 = add nsw i32 %10, 1, !dbg !463
  %12 = sext i32 %11 to i64, !dbg !464
  %13 = mul i64 %12, 24, !dbg !465
  %14 = call noalias ptr @malloc(i64 noundef %13) #6, !dbg !466
  store ptr %14, ptr %7, align 8, !dbg !461
  store i32 0, ptr %3, align 4, !dbg !467
  store i32 1, ptr %4, align 4, !dbg !469
  %15 = load ptr, ptr %2, align 8, !dbg !470
  store ptr %15, ptr %6, align 8, !dbg !471
  br label %16, !dbg !472

16:                                               ; preds = %47, %1
  %17 = load i32, ptr %3, align 4, !dbg !473
  %18 = load i32, ptr %5, align 4, !dbg !475
  %19 = icmp slt i32 %17, %18, !dbg !476
  br i1 %19, label %20, label %55, !dbg !477

20:                                               ; preds = %16
  %21 = load ptr, ptr %7, align 8, !dbg !478
  %22 = load i32, ptr %4, align 4, !dbg !480
  %23 = sext i32 %22 to i64, !dbg !478
  %24 = getelementptr inbounds %struct.DLL, ptr %21, i64 %23, !dbg !478
  %25 = load ptr, ptr %7, align 8, !dbg !481
  %26 = load i32, ptr %3, align 4, !dbg !482
  %27 = sext i32 %26 to i64, !dbg !481
  %28 = getelementptr inbounds %struct.DLL, ptr %25, i64 %27, !dbg !481
  %29 = getelementptr inbounds nuw %struct.DLL, ptr %28, i32 0, i32 1, !dbg !483
  store ptr %24, ptr %29, align 8, !dbg !484
  %30 = load ptr, ptr %7, align 8, !dbg !485
  %31 = load i32, ptr %3, align 4, !dbg !486
  %32 = sext i32 %31 to i64, !dbg !485
  %33 = getelementptr inbounds %struct.DLL, ptr %30, i64 %32, !dbg !485
  %34 = load ptr, ptr %7, align 8, !dbg !487
  %35 = load i32, ptr %4, align 4, !dbg !488
  %36 = sext i32 %35 to i64, !dbg !487
  %37 = getelementptr inbounds %struct.DLL, ptr %34, i64 %36, !dbg !487
  %38 = getelementptr inbounds nuw %struct.DLL, ptr %37, i32 0, i32 2, !dbg !489
  store ptr %33, ptr %38, align 8, !dbg !490
  %39 = load ptr, ptr %6, align 8, !dbg !491
  %40 = getelementptr inbounds nuw %struct.DLL, ptr %39, i32 0, i32 0, !dbg !492
  %41 = load i32, ptr %40, align 8, !dbg !492
  %42 = load ptr, ptr %7, align 8, !dbg !493
  %43 = load i32, ptr %3, align 4, !dbg !494
  %44 = sext i32 %43 to i64, !dbg !493
  %45 = getelementptr inbounds %struct.DLL, ptr %42, i64 %44, !dbg !493
  %46 = getelementptr inbounds nuw %struct.DLL, ptr %45, i32 0, i32 0, !dbg !495
  store i32 %41, ptr %46, align 8, !dbg !496
  br label %47, !dbg !497

47:                                               ; preds = %20
  %48 = load i32, ptr %3, align 4, !dbg !498
  %49 = add nsw i32 %48, 1, !dbg !498
  store i32 %49, ptr %3, align 4, !dbg !498
  %50 = load i32, ptr %4, align 4, !dbg !499
  %51 = add nsw i32 %50, 1, !dbg !499
  store i32 %51, ptr %4, align 4, !dbg !499
  %52 = load ptr, ptr %6, align 8, !dbg !500
  %53 = getelementptr inbounds nuw %struct.DLL, ptr %52, i32 0, i32 1, !dbg !501
  %54 = load ptr, ptr %53, align 8, !dbg !501
  store ptr %54, ptr %6, align 8, !dbg !502
  br label %16, !dbg !503, !llvm.loop !504

55:                                               ; preds = %16
  %56 = load ptr, ptr %7, align 8, !dbg !506
  %57 = load i32, ptr %5, align 4, !dbg !507
  %58 = sext i32 %57 to i64, !dbg !506
  %59 = getelementptr inbounds %struct.DLL, ptr %56, i64 %58, !dbg !506
  %60 = load ptr, ptr %7, align 8, !dbg !508
  %61 = getelementptr inbounds %struct.DLL, ptr %60, i64 0, !dbg !508
  %62 = getelementptr inbounds nuw %struct.DLL, ptr %61, i32 0, i32 2, !dbg !509
  store ptr %59, ptr %62, align 8, !dbg !510
  %63 = load ptr, ptr %7, align 8, !dbg !511
  %64 = getelementptr inbounds %struct.DLL, ptr %63, i64 0, !dbg !511
  %65 = load ptr, ptr %7, align 8, !dbg !512
  %66 = load i32, ptr %5, align 4, !dbg !513
  %67 = sext i32 %66 to i64, !dbg !512
  %68 = getelementptr inbounds %struct.DLL, ptr %65, i64 %67, !dbg !512
  %69 = getelementptr inbounds nuw %struct.DLL, ptr %68, i32 0, i32 1, !dbg !514
  store ptr %64, ptr %69, align 8, !dbg !515
  %70 = load ptr, ptr %2, align 8, !dbg !516
  %71 = call ptr @list_last(ptr noundef %70), !dbg !517
  %72 = getelementptr inbounds nuw %struct.DLL, ptr %71, i32 0, i32 0, !dbg !518
  %73 = load i32, ptr %72, align 8, !dbg !518
  %74 = load ptr, ptr %7, align 8, !dbg !519
  %75 = load i32, ptr %5, align 4, !dbg !520
  %76 = sext i32 %75 to i64, !dbg !519
  %77 = getelementptr inbounds %struct.DLL, ptr %74, i64 %76, !dbg !519
  %78 = getelementptr inbounds nuw %struct.DLL, ptr %77, i32 0, i32 0, !dbg !521
  store i32 %73, ptr %78, align 8, !dbg !522
  %79 = load ptr, ptr %7, align 8, !dbg !523
  ret ptr %79, !dbg !524
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @list_last(ptr noundef %0) #0 !dbg !525 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !526, !DIExpression(), !527)
  %3 = load ptr, ptr %2, align 8, !dbg !528
  %4 = getelementptr inbounds nuw %struct.DLL, ptr %3, i32 0, i32 2, !dbg !529
  %5 = load ptr, ptr %4, align 8, !dbg !529
  ret ptr %5, !dbg !530
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @list_reverse(ptr noundef %0) #0 !dbg !531 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !534, !DIExpression(), !535)
    #dbg_declare(ptr %3, !536, !DIExpression(), !537)
    #dbg_declare(ptr %4, !538, !DIExpression(), !539)
  %5 = load ptr, ptr %2, align 8, !dbg !540
  store ptr %5, ptr %4, align 8, !dbg !539
  br label %6, !dbg !541

6:                                                ; preds = %19, %1
  %7 = load ptr, ptr %4, align 8, !dbg !542
  %8 = getelementptr inbounds nuw %struct.DLL, ptr %7, i32 0, i32 1, !dbg !544
  %9 = load ptr, ptr %8, align 8, !dbg !544
  store ptr %9, ptr %3, align 8, !dbg !545
  %10 = load ptr, ptr %4, align 8, !dbg !546
  %11 = getelementptr inbounds nuw %struct.DLL, ptr %10, i32 0, i32 2, !dbg !547
  %12 = load ptr, ptr %11, align 8, !dbg !547
  %13 = load ptr, ptr %4, align 8, !dbg !548
  %14 = getelementptr inbounds nuw %struct.DLL, ptr %13, i32 0, i32 1, !dbg !549
  store ptr %12, ptr %14, align 8, !dbg !550
  %15 = load ptr, ptr %3, align 8, !dbg !551
  %16 = load ptr, ptr %4, align 8, !dbg !552
  %17 = getelementptr inbounds nuw %struct.DLL, ptr %16, i32 0, i32 2, !dbg !553
  store ptr %15, ptr %17, align 8, !dbg !554
  %18 = load ptr, ptr %3, align 8, !dbg !555
  store ptr %18, ptr %4, align 8, !dbg !556
  br label %19, !dbg !557

19:                                               ; preds = %6
  %20 = load ptr, ptr %4, align 8, !dbg !558
  %21 = load ptr, ptr %2, align 8, !dbg !559
  %22 = icmp ne ptr %20, %21, !dbg !560
  br i1 %22, label %6, label %23, !dbg !557, !llvm.loop !561

23:                                               ; preds = %19
  ret void, !dbg !563
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test_lists() #0 !dbg !564 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
    #dbg_declare(ptr %1, !567, !DIExpression(), !568)
  store i32 0, ptr %1, align 4, !dbg !568
    #dbg_declare(ptr %2, !569, !DIExpression(), !570)
  %5 = call ptr @list_sequence(i32 noundef 1, i32 noundef 100), !dbg !571
  store ptr %5, ptr %2, align 8, !dbg !570
    #dbg_declare(ptr %3, !572, !DIExpression(), !573)
  %6 = load ptr, ptr %2, align 8, !dbg !574
  %7 = call ptr @list_copy(ptr noundef %6), !dbg !575
  store ptr %7, ptr %3, align 8, !dbg !573
    #dbg_declare(ptr %4, !576, !DIExpression(), !577)
  %8 = call ptr @list_new(), !dbg !578
  store ptr %8, ptr %4, align 8, !dbg !577
  %9 = load ptr, ptr %3, align 8, !dbg !579
  %10 = load ptr, ptr %2, align 8, !dbg !581
  %11 = call i32 @list_equal(ptr noundef %9, ptr noundef %10), !dbg !582
  %12 = icmp ne i32 %11, 0, !dbg !582
  br i1 %12, label %15, label %13, !dbg !583

13:                                               ; preds = %0
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !584
  call void @exit(i32 noundef 1) #7, !dbg !586
  unreachable, !dbg !586

15:                                               ; preds = %0
  br label %16, !dbg !587

16:                                               ; preds = %21, %15
  %17 = load ptr, ptr %3, align 8, !dbg !588
  %18 = call i32 @list_empty(ptr noundef %17), !dbg !589
  %19 = icmp ne i32 %18, 0, !dbg !590
  %20 = xor i1 %19, true, !dbg !590
  br i1 %20, label %21, label %25, !dbg !587

21:                                               ; preds = %16
  %22 = load ptr, ptr %4, align 8, !dbg !591
  %23 = load ptr, ptr %3, align 8, !dbg !593
  %24 = call ptr @list_pop_head(ptr noundef %23), !dbg !594
  call void @list_push_tail(ptr noundef %22, ptr noundef %24), !dbg !595
  br label %16, !dbg !587, !llvm.loop !596

25:                                               ; preds = %16
  %26 = load ptr, ptr %3, align 8, !dbg !598
  %27 = call i32 @list_empty(ptr noundef %26), !dbg !600
  %28 = icmp ne i32 %27, 0, !dbg !600
  br i1 %28, label %31, label %29, !dbg !601

29:                                               ; preds = %25
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.5), !dbg !602
  call void @exit(i32 noundef 1) #7, !dbg !604
  unreachable, !dbg !604

31:                                               ; preds = %25
  br label %32, !dbg !605

32:                                               ; preds = %37, %31
  %33 = load ptr, ptr %4, align 8, !dbg !606
  %34 = call i32 @list_empty(ptr noundef %33), !dbg !607
  %35 = icmp ne i32 %34, 0, !dbg !608
  %36 = xor i1 %35, true, !dbg !608
  br i1 %36, label %37, label %41, !dbg !605

37:                                               ; preds = %32
  %38 = load ptr, ptr %3, align 8, !dbg !609
  %39 = load ptr, ptr %4, align 8, !dbg !611
  %40 = call ptr @list_pop_tail(ptr noundef %39), !dbg !612
  call void @list_push_tail(ptr noundef %38, ptr noundef %40), !dbg !613
  br label %32, !dbg !605, !llvm.loop !614

41:                                               ; preds = %32
  %42 = load ptr, ptr %4, align 8, !dbg !616
  %43 = call i32 @list_empty(ptr noundef %42), !dbg !618
  %44 = icmp ne i32 %43, 0, !dbg !618
  br i1 %44, label %47, label %45, !dbg !619

45:                                               ; preds = %41
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str.6), !dbg !620
  call void @exit(i32 noundef 1) #7, !dbg !622
  unreachable, !dbg !622

47:                                               ; preds = %41
  %48 = load ptr, ptr %2, align 8, !dbg !623
  call void @list_reverse(ptr noundef %48), !dbg !624
  %49 = load ptr, ptr %2, align 8, !dbg !625
  %50 = call ptr @list_first(ptr noundef %49), !dbg !627
  %51 = getelementptr inbounds nuw %struct.DLL, ptr %50, i32 0, i32 0, !dbg !628
  %52 = load i32, ptr %51, align 8, !dbg !628
  %53 = icmp ne i32 %52, 100, !dbg !629
  br i1 %53, label %54, label %60, !dbg !629

54:                                               ; preds = %47
  %55 = load ptr, ptr %2, align 8, !dbg !630
  %56 = call ptr @list_first(ptr noundef %55), !dbg !632
  %57 = getelementptr inbounds nuw %struct.DLL, ptr %56, i32 0, i32 0, !dbg !633
  %58 = load i32, ptr %57, align 8, !dbg !633
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef 100, i32 noundef %58), !dbg !634
  call void @exit(i32 noundef 1) #7, !dbg !635
  unreachable, !dbg !635

60:                                               ; preds = %47
  %61 = load ptr, ptr %2, align 8, !dbg !636
  %62 = call ptr @list_last(ptr noundef %61), !dbg !638
  %63 = getelementptr inbounds nuw %struct.DLL, ptr %62, i32 0, i32 0, !dbg !639
  %64 = load i32, ptr %63, align 8, !dbg !639
  %65 = icmp ne i32 %64, 1, !dbg !640
  br i1 %65, label %66, label %72, !dbg !640

66:                                               ; preds = %60
  %67 = load ptr, ptr %2, align 8, !dbg !641
  %68 = call ptr @list_last(ptr noundef %67), !dbg !643
  %69 = getelementptr inbounds nuw %struct.DLL, ptr %68, i32 0, i32 0, !dbg !644
  %70 = load i32, ptr %69, align 8, !dbg !644
  %71 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef 100, i32 noundef %70), !dbg !645
  call void @exit(i32 noundef 1) #7, !dbg !646
  unreachable, !dbg !646

72:                                               ; preds = %60
  %73 = load ptr, ptr %3, align 8, !dbg !647
  %74 = call ptr @list_first(ptr noundef %73), !dbg !649
  %75 = getelementptr inbounds nuw %struct.DLL, ptr %74, i32 0, i32 0, !dbg !650
  %76 = load i32, ptr %75, align 8, !dbg !650
  %77 = icmp ne i32 %76, 100, !dbg !651
  br i1 %77, label %78, label %84, !dbg !651

78:                                               ; preds = %72
  %79 = load ptr, ptr %3, align 8, !dbg !652
  %80 = call ptr @list_first(ptr noundef %79), !dbg !654
  %81 = getelementptr inbounds nuw %struct.DLL, ptr %80, i32 0, i32 0, !dbg !655
  %82 = load i32, ptr %81, align 8, !dbg !655
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef 100, i32 noundef %82), !dbg !656
  call void @exit(i32 noundef 1) #7, !dbg !657
  unreachable, !dbg !657

84:                                               ; preds = %72
  %85 = load ptr, ptr %3, align 8, !dbg !658
  %86 = call ptr @list_last(ptr noundef %85), !dbg !660
  %87 = getelementptr inbounds nuw %struct.DLL, ptr %86, i32 0, i32 0, !dbg !661
  %88 = load i32, ptr %87, align 8, !dbg !661
  %89 = icmp ne i32 %88, 1, !dbg !662
  br i1 %89, label %90, label %96, !dbg !662

90:                                               ; preds = %84
  %91 = load ptr, ptr %3, align 8, !dbg !663
  %92 = call ptr @list_last(ptr noundef %91), !dbg !665
  %93 = getelementptr inbounds nuw %struct.DLL, ptr %92, i32 0, i32 0, !dbg !666
  %94 = load i32, ptr %93, align 8, !dbg !666
  %95 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef 100, i32 noundef %94), !dbg !667
  call void @exit(i32 noundef 1) #7, !dbg !668
  unreachable, !dbg !668

96:                                               ; preds = %84
  %97 = load ptr, ptr %2, align 8, !dbg !669
  %98 = call i32 @list_length(ptr noundef %97), !dbg !671
  %99 = icmp ne i32 %98, 100, !dbg !672
  br i1 %99, label %100, label %104, !dbg !672

100:                                              ; preds = %96
  %101 = load ptr, ptr %2, align 8, !dbg !673
  %102 = call i32 @list_length(ptr noundef %101), !dbg !675
  %103 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef 100, i32 noundef %102), !dbg !676
  call void @exit(i32 noundef 1) #7, !dbg !677
  unreachable, !dbg !677

104:                                              ; preds = %96
  %105 = load ptr, ptr %2, align 8, !dbg !678
  %106 = load ptr, ptr %3, align 8, !dbg !680
  %107 = call i32 @list_equal(ptr noundef %105, ptr noundef %106), !dbg !681
  %108 = icmp ne i32 %107, 0, !dbg !681
  br i1 %108, label %111, label %109, !dbg !682

109:                                              ; preds = %104
  %110 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !683
  call void @exit(i32 noundef 1) #7, !dbg !685
  unreachable, !dbg !685

111:                                              ; preds = %104
  %112 = load ptr, ptr %2, align 8, !dbg !686
  %113 = call i32 @list_length(ptr noundef %112), !dbg !687
  store i32 %113, ptr %1, align 4, !dbg !688
  %114 = load ptr, ptr %2, align 8, !dbg !689
  call void @free(ptr noundef %114) #8, !dbg !690
  %115 = load ptr, ptr %3, align 8, !dbg !691
  call void @free(ptr noundef %115) #8, !dbg !692
  %116 = load ptr, ptr %4, align 8, !dbg !693
  call void @free(ptr noundef %116) #8, !dbg !694
  %117 = load i32, ptr %1, align 4, !dbg !695
  ret i32 %117, !dbg !696
}

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #3

; Function Attrs: noinline nounwind uwtable
define internal ptr @list_first(ptr noundef %0) #0 !dbg !697 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !698, !DIExpression(), !699)
  %3 = load ptr, ptr %2, align 8, !dbg !700
  %4 = getelementptr inbounds nuw %struct.DLL, ptr %3, i32 0, i32 1, !dbg !701
  %5 = load ptr, ptr %4, align 8, !dbg !701
  ret ptr %5, !dbg !702
}

; Function Attrs: nounwind
declare void @free(ptr noundef) #4

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !703 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !707, !DIExpression(), !708)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !709, !DIExpression(), !710)
    #dbg_declare(ptr %6, !711, !DIExpression(), !712)
  %8 = load i32, ptr %4, align 4, !dbg !713
  %9 = icmp eq i32 %8, 2, !dbg !714
  br i1 %9, label %10, label %15, !dbg !715

10:                                               ; preds = %2
  %11 = load ptr, ptr %5, align 8, !dbg !716
  %12 = getelementptr inbounds ptr, ptr %11, i64 1, !dbg !716
  %13 = load ptr, ptr %12, align 8, !dbg !716
  %14 = call i32 @atoi(ptr noundef %13) #9, !dbg !717
  br label %16, !dbg !715

15:                                               ; preds = %2
  br label %16, !dbg !715

16:                                               ; preds = %15, %10
  %17 = phi i32 [ %14, %10 ], [ 3000000, %15 ], !dbg !715
  store i32 %17, ptr %6, align 4, !dbg !712
    #dbg_declare(ptr %7, !718, !DIExpression(), !719)
  store i32 0, ptr %7, align 4, !dbg !719
  br label %18, !dbg !720

18:                                               ; preds = %22, %16
  %19 = load i32, ptr %6, align 4, !dbg !721
  %20 = add nsw i32 %19, -1, !dbg !721
  store i32 %20, ptr %6, align 4, !dbg !721
  %21 = icmp ne i32 %19, 0, !dbg !720
  br i1 %21, label %22, label %24, !dbg !720

22:                                               ; preds = %18
  %23 = call i32 @test_lists(), !dbg !722
  store i32 %23, ptr %7, align 4, !dbg !723
  br label %18, !dbg !720, !llvm.loop !724

24:                                               ; preds = %18
  %25 = load i32, ptr %7, align 4, !dbg !726
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %25), !dbg !727
  ret i32 0, !dbg !728
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #5

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind allocsize(0) }
attributes #7 = { noreturn nounwind }
attributes #8 = { nounwind }
attributes #9 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!58}
!llvm.module.flags = !{!70, !71, !72, !73, !74, !75}
!llvm.ident = !{!76}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 79, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/lists.c", directory: ".", checksumkind: CSK_MD5, checksum: "753652da08de2ced3f8754569e524eb1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 81, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 28)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 84, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 272, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 34)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 85, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 248, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 31)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 153, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 216, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 27)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !2, line: 161, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 200, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 25)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !2, line: 171, type: !29, isLocal: true, isDefinition: true)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !2, line: 178, type: !36, isLocal: true, isDefinition: true)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 336, elements: !37)
!37 = !{!38}
!38 = !DISubrange(count: 42)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !2, line: 184, type: !41, isLocal: true, isDefinition: true)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 296, elements: !42)
!42 = !{!43}
!43 = !DISubrange(count: 37)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(scope: null, file: !2, line: 190, type: !36, isLocal: true, isDefinition: true)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(scope: null, file: !2, line: 202, type: !48, isLocal: true, isDefinition: true)
!48 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 280, elements: !49)
!49 = !{!50}
!50 = !DISubrange(count: 35)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(scope: null, file: !2, line: 208, type: !24, isLocal: true, isDefinition: true)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(scope: null, file: !2, line: 228, type: !55, isLocal: true, isDefinition: true)
!55 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !56)
!56 = !{!57}
!57 = !DISubrange(count: 4)
!58 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !59, globals: !69, splitDebugInlining: false, nameTableKind: None)
!59 = !{!60}
!60 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !61, size: 64)
!61 = !DIDerivedType(tag: DW_TAG_typedef, name: "DLL", file: !2, line: 19, baseType: !62)
!62 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "DLL", file: !2, line: 15, size: 192, elements: !63)
!63 = !{!64, !66, !68}
!64 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !62, file: !2, line: 16, baseType: !65, size: 32)
!65 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!66 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !62, file: !2, line: 17, baseType: !67, size: 64, offset: 64)
!67 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !62, size: 64)
!68 = !DIDerivedType(tag: DW_TAG_member, name: "prev", scope: !62, file: !2, line: 18, baseType: !67, size: 64, offset: 128)
!69 = !{!0, !7, !12, !17, !22, !27, !32, !34, !39, !44, !46, !51, !53}
!70 = !{i32 7, !"Dwarf Version", i32 5}
!71 = !{i32 2, !"Debug Info Version", i32 3}
!72 = !{i32 8, !"PIC Level", i32 2}
!73 = !{i32 7, !"PIE Level", i32 2}
!74 = !{i32 7, !"uwtable", i32 2}
!75 = !{i32 7, !"frame-pointer", i32 2}
!76 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!77 = distinct !DISubprogram(name: "list_push_tail", scope: !2, file: !2, line: 26, type: !78, scopeLine: 26, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!78 = !DISubroutineType(types: !79)
!79 = !{null, !60, !60}
!80 = !{}
!81 = !DILocalVariable(name: "head", arg: 1, scope: !77, file: !2, line: 26, type: !60)
!82 = !DILocation(line: 26, column: 26, scope: !77)
!83 = !DILocalVariable(name: "item", arg: 2, scope: !77, file: !2, line: 26, type: !60)
!84 = !DILocation(line: 26, column: 37, scope: !77)
!85 = !DILocalVariable(name: "tail", scope: !77, file: !2, line: 27, type: !60)
!86 = !DILocation(line: 27, column: 8, scope: !77)
!87 = !DILocation(line: 27, column: 15, scope: !77)
!88 = !DILocation(line: 27, column: 21, scope: !77)
!89 = !DILocation(line: 28, column: 16, scope: !77)
!90 = !DILocation(line: 28, column: 3, scope: !77)
!91 = !DILocation(line: 28, column: 9, scope: !77)
!92 = !DILocation(line: 28, column: 14, scope: !77)
!93 = !DILocation(line: 29, column: 16, scope: !77)
!94 = !DILocation(line: 29, column: 3, scope: !77)
!95 = !DILocation(line: 29, column: 9, scope: !77)
!96 = !DILocation(line: 29, column: 14, scope: !77)
!97 = !DILocation(line: 30, column: 16, scope: !77)
!98 = !DILocation(line: 30, column: 3, scope: !77)
!99 = !DILocation(line: 30, column: 9, scope: !77)
!100 = !DILocation(line: 30, column: 14, scope: !77)
!101 = !DILocation(line: 31, column: 16, scope: !77)
!102 = !DILocation(line: 31, column: 3, scope: !77)
!103 = !DILocation(line: 31, column: 9, scope: !77)
!104 = !DILocation(line: 31, column: 14, scope: !77)
!105 = !DILocation(line: 32, column: 3, scope: !77)
!106 = !DILocation(line: 32, column: 9, scope: !77)
!107 = !DILocation(line: 32, column: 12, scope: !77)
!108 = !DILocation(line: 33, column: 1, scope: !77)
!109 = distinct !DISubprogram(name: "list_pop_tail", scope: !2, file: !2, line: 35, type: !110, scopeLine: 35, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!110 = !DISubroutineType(types: !111)
!111 = !{!60, !60}
!112 = !DILocalVariable(name: "head", arg: 1, scope: !109, file: !2, line: 35, type: !60)
!113 = !DILocation(line: 35, column: 25, scope: !109)
!114 = !DILocalVariable(name: "prev", scope: !109, file: !2, line: 36, type: !60)
!115 = !DILocation(line: 36, column: 8, scope: !109)
!116 = !DILocalVariable(name: "tail", scope: !109, file: !2, line: 36, type: !60)
!117 = !DILocation(line: 36, column: 15, scope: !109)
!118 = !DILocation(line: 37, column: 18, scope: !119)
!119 = distinct !DILexicalBlock(scope: !109, file: !2, line: 37, column: 7)
!120 = !DILocation(line: 37, column: 7, scope: !119)
!121 = !DILocation(line: 37, column: 25, scope: !119)
!122 = !DILocation(line: 38, column: 10, scope: !109)
!123 = !DILocation(line: 38, column: 16, scope: !109)
!124 = !DILocation(line: 38, column: 8, scope: !109)
!125 = !DILocation(line: 39, column: 10, scope: !109)
!126 = !DILocation(line: 39, column: 16, scope: !109)
!127 = !DILocation(line: 39, column: 8, scope: !109)
!128 = !DILocation(line: 40, column: 16, scope: !109)
!129 = !DILocation(line: 40, column: 3, scope: !109)
!130 = !DILocation(line: 40, column: 9, scope: !109)
!131 = !DILocation(line: 40, column: 14, scope: !109)
!132 = !DILocation(line: 41, column: 16, scope: !109)
!133 = !DILocation(line: 41, column: 3, scope: !109)
!134 = !DILocation(line: 41, column: 9, scope: !109)
!135 = !DILocation(line: 41, column: 14, scope: !109)
!136 = !DILocation(line: 42, column: 3, scope: !109)
!137 = !DILocation(line: 42, column: 9, scope: !109)
!138 = !DILocation(line: 42, column: 12, scope: !109)
!139 = !DILocation(line: 43, column: 10, scope: !109)
!140 = !DILocation(line: 43, column: 3, scope: !109)
!141 = !DILocation(line: 44, column: 1, scope: !109)
!142 = distinct !DISubprogram(name: "list_empty", scope: !2, file: !2, line: 22, type: !143, scopeLine: 22, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !58, retainedNodes: !80)
!143 = !DISubroutineType(types: !144)
!144 = !{!65, !60}
!145 = !DILocalVariable(name: "head", arg: 1, scope: !142, file: !2, line: 22, type: !60)
!146 = !DILocation(line: 22, column: 28, scope: !142)
!147 = !DILocation(line: 22, column: 55, scope: !142)
!148 = !DILocation(line: 22, column: 43, scope: !142)
!149 = !DILocation(line: 22, column: 61, scope: !142)
!150 = !DILocation(line: 22, column: 36, scope: !142)
!151 = distinct !DISubprogram(name: "list_push_head", scope: !2, file: !2, line: 46, type: !78, scopeLine: 46, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!152 = !DILocalVariable(name: "head", arg: 1, scope: !151, file: !2, line: 46, type: !60)
!153 = !DILocation(line: 46, column: 26, scope: !151)
!154 = !DILocalVariable(name: "item", arg: 2, scope: !151, file: !2, line: 46, type: !60)
!155 = !DILocation(line: 46, column: 37, scope: !151)
!156 = !DILocalVariable(name: "next", scope: !151, file: !2, line: 47, type: !60)
!157 = !DILocation(line: 47, column: 8, scope: !151)
!158 = !DILocation(line: 47, column: 15, scope: !151)
!159 = !DILocation(line: 47, column: 21, scope: !151)
!160 = !DILocation(line: 48, column: 16, scope: !151)
!161 = !DILocation(line: 48, column: 3, scope: !151)
!162 = !DILocation(line: 48, column: 9, scope: !151)
!163 = !DILocation(line: 48, column: 14, scope: !151)
!164 = !DILocation(line: 49, column: 16, scope: !151)
!165 = !DILocation(line: 49, column: 3, scope: !151)
!166 = !DILocation(line: 49, column: 9, scope: !151)
!167 = !DILocation(line: 49, column: 14, scope: !151)
!168 = !DILocation(line: 50, column: 16, scope: !151)
!169 = !DILocation(line: 50, column: 3, scope: !151)
!170 = !DILocation(line: 50, column: 9, scope: !151)
!171 = !DILocation(line: 50, column: 14, scope: !151)
!172 = !DILocation(line: 51, column: 16, scope: !151)
!173 = !DILocation(line: 51, column: 3, scope: !151)
!174 = !DILocation(line: 51, column: 9, scope: !151)
!175 = !DILocation(line: 51, column: 14, scope: !151)
!176 = !DILocation(line: 52, column: 3, scope: !151)
!177 = !DILocation(line: 52, column: 9, scope: !151)
!178 = !DILocation(line: 52, column: 12, scope: !151)
!179 = !DILocation(line: 53, column: 1, scope: !151)
!180 = distinct !DISubprogram(name: "list_pop_head", scope: !2, file: !2, line: 55, type: !110, scopeLine: 55, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!181 = !DILocalVariable(name: "head", arg: 1, scope: !180, file: !2, line: 55, type: !60)
!182 = !DILocation(line: 55, column: 25, scope: !180)
!183 = !DILocalVariable(name: "next", scope: !180, file: !2, line: 56, type: !60)
!184 = !DILocation(line: 56, column: 8, scope: !180)
!185 = !DILocation(line: 57, column: 18, scope: !186)
!186 = distinct !DILexicalBlock(scope: !180, file: !2, line: 57, column: 7)
!187 = !DILocation(line: 57, column: 7, scope: !186)
!188 = !DILocation(line: 57, column: 25, scope: !186)
!189 = !DILocation(line: 58, column: 10, scope: !180)
!190 = !DILocation(line: 58, column: 16, scope: !180)
!191 = !DILocation(line: 58, column: 8, scope: !180)
!192 = !DILocation(line: 59, column: 16, scope: !180)
!193 = !DILocation(line: 59, column: 22, scope: !180)
!194 = !DILocation(line: 59, column: 3, scope: !180)
!195 = !DILocation(line: 59, column: 9, scope: !180)
!196 = !DILocation(line: 59, column: 14, scope: !180)
!197 = !DILocation(line: 60, column: 22, scope: !180)
!198 = !DILocation(line: 60, column: 3, scope: !180)
!199 = !DILocation(line: 60, column: 9, scope: !180)
!200 = !DILocation(line: 60, column: 15, scope: !180)
!201 = !DILocation(line: 60, column: 20, scope: !180)
!202 = !DILocation(line: 61, column: 3, scope: !180)
!203 = !DILocation(line: 61, column: 9, scope: !180)
!204 = !DILocation(line: 61, column: 12, scope: !180)
!205 = !DILocation(line: 62, column: 10, scope: !180)
!206 = !DILocation(line: 62, column: 3, scope: !180)
!207 = !DILocation(line: 63, column: 1, scope: !180)
!208 = distinct !DISubprogram(name: "list_equal", scope: !2, file: !2, line: 65, type: !209, scopeLine: 65, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!209 = !DISubroutineType(types: !210)
!210 = !{!65, !60, !60}
!211 = !DILocalVariable(name: "x", arg: 1, scope: !208, file: !2, line: 65, type: !60)
!212 = !DILocation(line: 65, column: 21, scope: !208)
!213 = !DILocalVariable(name: "y", arg: 2, scope: !208, file: !2, line: 65, type: !60)
!214 = !DILocation(line: 65, column: 29, scope: !208)
!215 = !DILocalVariable(name: "xp", scope: !208, file: !2, line: 66, type: !60)
!216 = !DILocation(line: 66, column: 8, scope: !208)
!217 = !DILocalVariable(name: "yp", scope: !208, file: !2, line: 66, type: !60)
!218 = !DILocation(line: 66, column: 13, scope: !208)
!219 = !DILocation(line: 68, column: 11, scope: !220)
!220 = distinct !DILexicalBlock(scope: !208, file: !2, line: 68, column: 3)
!221 = !DILocation(line: 68, column: 10, scope: !220)
!222 = !DILocation(line: 68, column: 17, scope: !220)
!223 = !DILocation(line: 68, column: 16, scope: !220)
!224 = !DILocation(line: 68, column: 8, scope: !220)
!225 = !DILocation(line: 68, column: 20, scope: !226)
!226 = distinct !DILexicalBlock(scope: !220, file: !2, line: 68, column: 3)
!227 = !DILocation(line: 68, column: 24, scope: !226)
!228 = !DILocation(line: 68, column: 32, scope: !226)
!229 = !DILocation(line: 68, column: 29, scope: !226)
!230 = !DILocation(line: 68, column: 3, scope: !220)
!231 = !DILocation(line: 69, column: 9, scope: !232)
!232 = distinct !DILexicalBlock(scope: !233, file: !2, line: 69, column: 9)
!233 = distinct !DILexicalBlock(scope: !226, file: !2, line: 68, column: 61)
!234 = !DILocation(line: 69, column: 13, scope: !232)
!235 = !DILocation(line: 69, column: 20, scope: !232)
!236 = !DILocation(line: 69, column: 24, scope: !232)
!237 = !DILocation(line: 69, column: 17, scope: !232)
!238 = !DILocation(line: 69, column: 29, scope: !232)
!239 = !DILocation(line: 70, column: 3, scope: !233)
!240 = !DILocation(line: 68, column: 38, scope: !226)
!241 = !DILocation(line: 68, column: 42, scope: !226)
!242 = !DILocation(line: 68, column: 37, scope: !226)
!243 = !DILocation(line: 68, column: 51, scope: !226)
!244 = !DILocation(line: 68, column: 55, scope: !226)
!245 = !DILocation(line: 68, column: 50, scope: !226)
!246 = !DILocation(line: 68, column: 3, scope: !226)
!247 = distinct !{!247, !230, !248, !249}
!248 = !DILocation(line: 70, column: 3, scope: !220)
!249 = !{!"llvm.loop.mustprogress"}
!250 = !DILocation(line: 71, column: 7, scope: !251)
!251 = distinct !DILexicalBlock(scope: !208, file: !2, line: 71, column: 7)
!252 = !DILocation(line: 71, column: 11, scope: !251)
!253 = !DILocation(line: 71, column: 18, scope: !251)
!254 = !DILocation(line: 71, column: 22, scope: !251)
!255 = !DILocation(line: 71, column: 15, scope: !251)
!256 = !DILocation(line: 71, column: 27, scope: !251)
!257 = !DILocation(line: 72, column: 10, scope: !208)
!258 = !DILocation(line: 72, column: 14, scope: !208)
!259 = !DILocation(line: 72, column: 22, scope: !208)
!260 = !DILocation(line: 72, column: 19, scope: !208)
!261 = !DILocation(line: 72, column: 3, scope: !208)
!262 = !DILocation(line: 73, column: 1, scope: !208)
!263 = distinct !DISubprogram(name: "list_print", scope: !2, file: !2, line: 75, type: !264, scopeLine: 75, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!264 = !DISubroutineType(types: !265)
!265 = !{null, !266, !60}
!266 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!267 = !DILocalVariable(name: "msg", arg: 1, scope: !263, file: !2, line: 75, type: !266)
!268 = !DILocation(line: 75, column: 23, scope: !263)
!269 = !DILocalVariable(name: "x", arg: 2, scope: !263, file: !2, line: 75, type: !60)
!270 = !DILocation(line: 75, column: 33, scope: !263)
!271 = !DILocalVariable(name: "xp", scope: !263, file: !2, line: 76, type: !60)
!272 = !DILocation(line: 76, column: 8, scope: !263)
!273 = !DILocalVariable(name: "first", scope: !263, file: !2, line: 76, type: !60)
!274 = !DILocation(line: 76, column: 13, scope: !263)
!275 = !DILocation(line: 76, column: 21, scope: !263)
!276 = !DILocation(line: 76, column: 24, scope: !263)
!277 = !DILocalVariable(name: "i", scope: !263, file: !2, line: 77, type: !65)
!278 = !DILocation(line: 77, column: 7, scope: !263)
!279 = !DILocation(line: 78, column: 8, scope: !263)
!280 = !DILocation(line: 78, column: 3, scope: !263)
!281 = !DILocation(line: 79, column: 38, scope: !263)
!282 = !DILocation(line: 79, column: 26, scope: !263)
!283 = !DILocation(line: 79, column: 3, scope: !263)
!284 = !DILocation(line: 80, column: 11, scope: !285)
!285 = distinct !DILexicalBlock(scope: !263, file: !2, line: 80, column: 3)
!286 = !DILocation(line: 80, column: 14, scope: !285)
!287 = !DILocation(line: 80, column: 10, scope: !285)
!288 = !DILocation(line: 80, column: 8, scope: !285)
!289 = !DILocation(line: 80, column: 20, scope: !290)
!290 = distinct !DILexicalBlock(scope: !285, file: !2, line: 80, column: 3)
!291 = !DILocation(line: 80, column: 24, scope: !290)
!292 = !DILocation(line: 80, column: 32, scope: !290)
!293 = !DILocation(line: 80, column: 29, scope: !290)
!294 = !DILocation(line: 80, column: 3, scope: !285)
!295 = !DILocation(line: 81, column: 44, scope: !296)
!296 = distinct !DILexicalBlock(scope: !290, file: !2, line: 80, column: 52)
!297 = !DILocation(line: 82, column: 12, scope: !296)
!298 = !DILocation(line: 82, column: 16, scope: !296)
!299 = !DILocation(line: 82, column: 21, scope: !296)
!300 = !DILocation(line: 82, column: 25, scope: !296)
!301 = !DILocation(line: 82, column: 31, scope: !296)
!302 = !DILocation(line: 82, column: 36, scope: !296)
!303 = !DILocation(line: 82, column: 40, scope: !296)
!304 = !DILocation(line: 82, column: 46, scope: !296)
!305 = !DILocation(line: 81, column: 5, scope: !296)
!306 = !DILocation(line: 83, column: 3, scope: !296)
!307 = !DILocation(line: 80, column: 42, scope: !290)
!308 = !DILocation(line: 80, column: 46, scope: !290)
!309 = !DILocation(line: 80, column: 41, scope: !290)
!310 = !DILocation(line: 80, column: 3, scope: !290)
!311 = distinct !{!311, !294, !312, !249}
!312 = !DILocation(line: 83, column: 3, scope: !285)
!313 = !DILocation(line: 84, column: 3, scope: !263)
!314 = !DILocation(line: 85, column: 45, scope: !263)
!315 = !DILocation(line: 85, column: 49, scope: !263)
!316 = !DILocation(line: 85, column: 55, scope: !263)
!317 = !DILocation(line: 85, column: 3, scope: !263)
!318 = !DILocation(line: 86, column: 1, scope: !263)
!319 = distinct !DISubprogram(name: "list_length", scope: !2, file: !2, line: 21, type: !143, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !58, retainedNodes: !80)
!320 = !DILocalVariable(name: "head", arg: 1, scope: !319, file: !2, line: 21, type: !60)
!321 = !DILocation(line: 21, column: 29, scope: !319)
!322 = !DILocation(line: 21, column: 44, scope: !319)
!323 = !DILocation(line: 21, column: 50, scope: !319)
!324 = !DILocation(line: 21, column: 37, scope: !319)
!325 = distinct !DISubprogram(name: "list_new", scope: !2, file: !2, line: 88, type: !326, scopeLine: 88, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!326 = !DISubroutineType(types: !59)
!327 = !DILocalVariable(name: "l", scope: !325, file: !2, line: 89, type: !60)
!328 = !DILocation(line: 89, column: 8, scope: !325)
!329 = !DILocation(line: 89, column: 19, scope: !325)
!330 = !DILocation(line: 90, column: 13, scope: !325)
!331 = !DILocation(line: 90, column: 3, scope: !325)
!332 = !DILocation(line: 90, column: 6, scope: !325)
!333 = !DILocation(line: 90, column: 11, scope: !325)
!334 = !DILocation(line: 91, column: 13, scope: !325)
!335 = !DILocation(line: 91, column: 3, scope: !325)
!336 = !DILocation(line: 91, column: 6, scope: !325)
!337 = !DILocation(line: 91, column: 11, scope: !325)
!338 = !DILocation(line: 92, column: 3, scope: !325)
!339 = !DILocation(line: 92, column: 6, scope: !325)
!340 = !DILocation(line: 92, column: 10, scope: !325)
!341 = !DILocation(line: 93, column: 10, scope: !325)
!342 = !DILocation(line: 93, column: 3, scope: !325)
!343 = distinct !DISubprogram(name: "list_sequence", scope: !2, file: !2, line: 97, type: !344, scopeLine: 97, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!344 = !DISubroutineType(types: !345)
!345 = !{!60, !65, !65}
!346 = !DILocalVariable(name: "from", arg: 1, scope: !343, file: !2, line: 97, type: !65)
!347 = !DILocation(line: 97, column: 24, scope: !343)
!348 = !DILocalVariable(name: "to", arg: 2, scope: !343, file: !2, line: 97, type: !65)
!349 = !DILocation(line: 97, column: 34, scope: !343)
!350 = !DILocalVariable(name: "size", scope: !343, file: !2, line: 98, type: !65)
!351 = !DILocation(line: 98, column: 7, scope: !343)
!352 = !DILocalVariable(name: "tmp", scope: !343, file: !2, line: 98, type: !65)
!353 = !DILocation(line: 98, column: 13, scope: !343)
!354 = !DILocalVariable(name: "i", scope: !343, file: !2, line: 98, type: !65)
!355 = !DILocation(line: 98, column: 18, scope: !343)
!356 = !DILocalVariable(name: "j", scope: !343, file: !2, line: 98, type: !65)
!357 = !DILocation(line: 98, column: 21, scope: !343)
!358 = !DILocalVariable(name: "l", scope: !343, file: !2, line: 99, type: !60)
!359 = !DILocation(line: 99, column: 8, scope: !343)
!360 = !DILocation(line: 100, column: 7, scope: !361)
!361 = distinct !DILexicalBlock(scope: !343, file: !2, line: 100, column: 7)
!362 = !DILocation(line: 100, column: 14, scope: !361)
!363 = !DILocation(line: 100, column: 12, scope: !361)
!364 = !DILocation(line: 101, column: 11, scope: !365)
!365 = distinct !DILexicalBlock(scope: !361, file: !2, line: 100, column: 18)
!366 = !DILocation(line: 101, column: 9, scope: !365)
!367 = !DILocation(line: 101, column: 24, scope: !365)
!368 = !DILocation(line: 101, column: 22, scope: !365)
!369 = !DILocation(line: 101, column: 33, scope: !365)
!370 = !DILocation(line: 101, column: 31, scope: !365)
!371 = !DILocation(line: 102, column: 3, scope: !365)
!372 = !DILocation(line: 103, column: 10, scope: !343)
!373 = !DILocation(line: 103, column: 15, scope: !343)
!374 = !DILocation(line: 103, column: 13, scope: !343)
!375 = !DILocation(line: 103, column: 20, scope: !343)
!376 = !DILocation(line: 103, column: 8, scope: !343)
!377 = !DILocation(line: 104, column: 22, scope: !343)
!378 = !DILocation(line: 104, column: 26, scope: !343)
!379 = !DILocation(line: 104, column: 21, scope: !343)
!380 = !DILocation(line: 104, column: 30, scope: !343)
!381 = !DILocation(line: 104, column: 14, scope: !343)
!382 = !DILocation(line: 104, column: 5, scope: !343)
!383 = !DILocation(line: 105, column: 7, scope: !343)
!384 = !DILocation(line: 106, column: 9, scope: !385)
!385 = distinct !DILexicalBlock(scope: !343, file: !2, line: 106, column: 3)
!386 = !DILocation(line: 106, column: 14, scope: !385)
!387 = !DILocation(line: 106, column: 8, scope: !385)
!388 = !DILocation(line: 106, column: 18, scope: !389)
!389 = distinct !DILexicalBlock(scope: !385, file: !2, line: 106, column: 3)
!390 = !DILocation(line: 106, column: 20, scope: !389)
!391 = !DILocation(line: 106, column: 19, scope: !389)
!392 = !DILocation(line: 106, column: 3, scope: !385)
!393 = !DILocation(line: 107, column: 18, scope: !394)
!394 = distinct !DILexicalBlock(scope: !389, file: !2, line: 106, column: 36)
!395 = !DILocation(line: 107, column: 20, scope: !394)
!396 = !DILocation(line: 107, column: 21, scope: !394)
!397 = !DILocation(line: 107, column: 5, scope: !394)
!398 = !DILocation(line: 107, column: 7, scope: !394)
!399 = !DILocation(line: 107, column: 10, scope: !394)
!400 = !DILocation(line: 107, column: 15, scope: !394)
!401 = !DILocation(line: 108, column: 18, scope: !394)
!402 = !DILocation(line: 108, column: 20, scope: !394)
!403 = !DILocation(line: 108, column: 21, scope: !394)
!404 = !DILocation(line: 108, column: 5, scope: !394)
!405 = !DILocation(line: 108, column: 7, scope: !394)
!406 = !DILocation(line: 108, column: 10, scope: !394)
!407 = !DILocation(line: 108, column: 15, scope: !394)
!408 = !DILocation(line: 109, column: 20, scope: !394)
!409 = !DILocation(line: 109, column: 5, scope: !394)
!410 = !DILocation(line: 109, column: 7, scope: !394)
!411 = !DILocation(line: 109, column: 10, scope: !394)
!412 = !DILocation(line: 109, column: 14, scope: !394)
!413 = !DILocation(line: 110, column: 3, scope: !394)
!414 = !DILocation(line: 106, column: 26, scope: !389)
!415 = !DILocation(line: 106, column: 31, scope: !389)
!416 = !DILocation(line: 106, column: 3, scope: !389)
!417 = distinct !{!417, !392, !418, !249}
!418 = !DILocation(line: 110, column: 3, scope: !385)
!419 = !DILocation(line: 111, column: 16, scope: !343)
!420 = !DILocation(line: 111, column: 18, scope: !343)
!421 = !DILocation(line: 111, column: 3, scope: !343)
!422 = !DILocation(line: 111, column: 8, scope: !343)
!423 = !DILocation(line: 111, column: 13, scope: !343)
!424 = !DILocation(line: 112, column: 19, scope: !343)
!425 = !DILocation(line: 112, column: 3, scope: !343)
!426 = !DILocation(line: 112, column: 5, scope: !343)
!427 = !DILocation(line: 112, column: 11, scope: !343)
!428 = !DILocation(line: 112, column: 16, scope: !343)
!429 = !DILocation(line: 113, column: 19, scope: !343)
!430 = !DILocation(line: 113, column: 21, scope: !343)
!431 = !DILocation(line: 113, column: 25, scope: !343)
!432 = !DILocation(line: 113, column: 3, scope: !343)
!433 = !DILocation(line: 113, column: 5, scope: !343)
!434 = !DILocation(line: 113, column: 11, scope: !343)
!435 = !DILocation(line: 113, column: 16, scope: !343)
!436 = !DILocation(line: 114, column: 17, scope: !343)
!437 = !DILocation(line: 114, column: 3, scope: !343)
!438 = !DILocation(line: 114, column: 5, scope: !343)
!439 = !DILocation(line: 114, column: 11, scope: !343)
!440 = !DILocation(line: 114, column: 15, scope: !343)
!441 = !DILocation(line: 115, column: 14, scope: !343)
!442 = !DILocation(line: 115, column: 3, scope: !343)
!443 = !DILocation(line: 115, column: 8, scope: !343)
!444 = !DILocation(line: 115, column: 12, scope: !343)
!445 = !DILocation(line: 116, column: 10, scope: !343)
!446 = !DILocation(line: 116, column: 3, scope: !343)
!447 = distinct !DISubprogram(name: "list_copy", scope: !2, file: !2, line: 118, type: !110, scopeLine: 118, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!448 = !DILocalVariable(name: "x", arg: 1, scope: !447, file: !2, line: 118, type: !60)
!449 = !DILocation(line: 118, column: 21, scope: !447)
!450 = !DILocalVariable(name: "i", scope: !447, file: !2, line: 119, type: !65)
!451 = !DILocation(line: 119, column: 7, scope: !447)
!452 = !DILocalVariable(name: "j", scope: !447, file: !2, line: 119, type: !65)
!453 = !DILocation(line: 119, column: 10, scope: !447)
!454 = !DILocalVariable(name: "size", scope: !447, file: !2, line: 119, type: !65)
!455 = !DILocation(line: 119, column: 13, scope: !447)
!456 = !DILocation(line: 119, column: 32, scope: !447)
!457 = !DILocation(line: 119, column: 20, scope: !447)
!458 = !DILocalVariable(name: "xp", scope: !447, file: !2, line: 120, type: !60)
!459 = !DILocation(line: 120, column: 8, scope: !447)
!460 = !DILocalVariable(name: "l", scope: !447, file: !2, line: 120, type: !60)
!461 = !DILocation(line: 120, column: 13, scope: !447)
!462 = !DILocation(line: 120, column: 32, scope: !447)
!463 = !DILocation(line: 120, column: 36, scope: !447)
!464 = !DILocation(line: 120, column: 31, scope: !447)
!465 = !DILocation(line: 120, column: 40, scope: !447)
!466 = !DILocation(line: 120, column: 24, scope: !447)
!467 = !DILocation(line: 121, column: 9, scope: !468)
!468 = distinct !DILexicalBlock(scope: !447, file: !2, line: 121, column: 3)
!469 = !DILocation(line: 121, column: 14, scope: !468)
!470 = !DILocation(line: 121, column: 21, scope: !468)
!471 = !DILocation(line: 121, column: 20, scope: !468)
!472 = !DILocation(line: 121, column: 8, scope: !468)
!473 = !DILocation(line: 121, column: 24, scope: !474)
!474 = distinct !DILexicalBlock(scope: !468, file: !2, line: 121, column: 3)
!475 = !DILocation(line: 121, column: 26, scope: !474)
!476 = !DILocation(line: 121, column: 25, scope: !474)
!477 = !DILocation(line: 121, column: 3, scope: !468)
!478 = !DILocation(line: 122, column: 18, scope: !479)
!479 = distinct !DILexicalBlock(scope: !474, file: !2, line: 121, column: 55)
!480 = !DILocation(line: 122, column: 20, scope: !479)
!481 = !DILocation(line: 122, column: 5, scope: !479)
!482 = !DILocation(line: 122, column: 7, scope: !479)
!483 = !DILocation(line: 122, column: 10, scope: !479)
!484 = !DILocation(line: 122, column: 15, scope: !479)
!485 = !DILocation(line: 123, column: 18, scope: !479)
!486 = !DILocation(line: 123, column: 20, scope: !479)
!487 = !DILocation(line: 123, column: 5, scope: !479)
!488 = !DILocation(line: 123, column: 7, scope: !479)
!489 = !DILocation(line: 123, column: 10, scope: !479)
!490 = !DILocation(line: 123, column: 15, scope: !479)
!491 = !DILocation(line: 124, column: 16, scope: !479)
!492 = !DILocation(line: 124, column: 20, scope: !479)
!493 = !DILocation(line: 124, column: 5, scope: !479)
!494 = !DILocation(line: 124, column: 7, scope: !479)
!495 = !DILocation(line: 124, column: 10, scope: !479)
!496 = !DILocation(line: 124, column: 14, scope: !479)
!497 = !DILocation(line: 125, column: 3, scope: !479)
!498 = !DILocation(line: 121, column: 33, scope: !474)
!499 = !DILocation(line: 121, column: 38, scope: !474)
!500 = !DILocation(line: 121, column: 45, scope: !474)
!501 = !DILocation(line: 121, column: 49, scope: !474)
!502 = !DILocation(line: 121, column: 44, scope: !474)
!503 = !DILocation(line: 121, column: 3, scope: !474)
!504 = distinct !{!504, !477, !505, !249}
!505 = !DILocation(line: 125, column: 3, scope: !468)
!506 = !DILocation(line: 126, column: 16, scope: !447)
!507 = !DILocation(line: 126, column: 18, scope: !447)
!508 = !DILocation(line: 126, column: 3, scope: !447)
!509 = !DILocation(line: 126, column: 8, scope: !447)
!510 = !DILocation(line: 126, column: 13, scope: !447)
!511 = !DILocation(line: 127, column: 19, scope: !447)
!512 = !DILocation(line: 127, column: 3, scope: !447)
!513 = !DILocation(line: 127, column: 5, scope: !447)
!514 = !DILocation(line: 127, column: 11, scope: !447)
!515 = !DILocation(line: 127, column: 16, scope: !447)
!516 = !DILocation(line: 128, column: 27, scope: !447)
!517 = !DILocation(line: 128, column: 17, scope: !447)
!518 = !DILocation(line: 128, column: 31, scope: !447)
!519 = !DILocation(line: 128, column: 3, scope: !447)
!520 = !DILocation(line: 128, column: 5, scope: !447)
!521 = !DILocation(line: 128, column: 11, scope: !447)
!522 = !DILocation(line: 128, column: 15, scope: !447)
!523 = !DILocation(line: 129, column: 10, scope: !447)
!524 = !DILocation(line: 129, column: 3, scope: !447)
!525 = distinct !DISubprogram(name: "list_last", scope: !2, file: !2, line: 24, type: !110, scopeLine: 24, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !58, retainedNodes: !80)
!526 = !DILocalVariable(name: "head", arg: 1, scope: !525, file: !2, line: 24, type: !60)
!527 = !DILocation(line: 24, column: 28, scope: !525)
!528 = !DILocation(line: 24, column: 43, scope: !525)
!529 = !DILocation(line: 24, column: 49, scope: !525)
!530 = !DILocation(line: 24, column: 36, scope: !525)
!531 = distinct !DISubprogram(name: "list_reverse", scope: !2, file: !2, line: 132, type: !532, scopeLine: 132, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!532 = !DISubroutineType(types: !533)
!533 = !{null, !60}
!534 = !DILocalVariable(name: "head", arg: 1, scope: !531, file: !2, line: 132, type: !60)
!535 = !DILocation(line: 132, column: 25, scope: !531)
!536 = !DILocalVariable(name: "tmp", scope: !531, file: !2, line: 133, type: !60)
!537 = !DILocation(line: 133, column: 8, scope: !531)
!538 = !DILocalVariable(name: "p", scope: !531, file: !2, line: 133, type: !60)
!539 = !DILocation(line: 133, column: 14, scope: !531)
!540 = !DILocation(line: 133, column: 18, scope: !531)
!541 = !DILocation(line: 134, column: 3, scope: !531)
!542 = !DILocation(line: 135, column: 11, scope: !543)
!543 = distinct !DILexicalBlock(scope: !531, file: !2, line: 134, column: 6)
!544 = !DILocation(line: 135, column: 14, scope: !543)
!545 = !DILocation(line: 135, column: 9, scope: !543)
!546 = !DILocation(line: 136, column: 15, scope: !543)
!547 = !DILocation(line: 136, column: 18, scope: !543)
!548 = !DILocation(line: 136, column: 5, scope: !543)
!549 = !DILocation(line: 136, column: 8, scope: !543)
!550 = !DILocation(line: 136, column: 13, scope: !543)
!551 = !DILocation(line: 137, column: 15, scope: !543)
!552 = !DILocation(line: 137, column: 5, scope: !543)
!553 = !DILocation(line: 137, column: 8, scope: !543)
!554 = !DILocation(line: 137, column: 13, scope: !543)
!555 = !DILocation(line: 138, column: 9, scope: !543)
!556 = !DILocation(line: 138, column: 7, scope: !543)
!557 = !DILocation(line: 139, column: 3, scope: !543)
!558 = !DILocation(line: 139, column: 12, scope: !531)
!559 = !DILocation(line: 139, column: 17, scope: !531)
!560 = !DILocation(line: 139, column: 14, scope: !531)
!561 = distinct !{!561, !541, !562, !249}
!562 = !DILocation(line: 139, column: 21, scope: !531)
!563 = !DILocation(line: 140, column: 1, scope: !531)
!564 = distinct !DISubprogram(name: "test_lists", scope: !2, file: !2, line: 142, type: !565, scopeLine: 142, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!565 = !DISubroutineType(types: !566)
!566 = !{!65}
!567 = !DILocalVariable(name: "len", scope: !564, file: !2, line: 143, type: !65)
!568 = !DILocation(line: 143, column: 7, scope: !564)
!569 = !DILocalVariable(name: "li1", scope: !564, file: !2, line: 145, type: !60)
!570 = !DILocation(line: 145, column: 8, scope: !564)
!571 = !DILocation(line: 145, column: 14, scope: !564)
!572 = !DILocalVariable(name: "li2", scope: !564, file: !2, line: 147, type: !60)
!573 = !DILocation(line: 147, column: 8, scope: !564)
!574 = !DILocation(line: 147, column: 24, scope: !564)
!575 = !DILocation(line: 147, column: 14, scope: !564)
!576 = !DILocalVariable(name: "li3", scope: !564, file: !2, line: 150, type: !60)
!577 = !DILocation(line: 150, column: 8, scope: !564)
!578 = !DILocation(line: 150, column: 14, scope: !564)
!579 = !DILocation(line: 152, column: 19, scope: !580)
!580 = distinct !DILexicalBlock(scope: !564, file: !2, line: 152, column: 7)
!581 = !DILocation(line: 152, column: 24, scope: !580)
!582 = !DILocation(line: 152, column: 8, scope: !580)
!583 = !DILocation(line: 152, column: 7, scope: !580)
!584 = !DILocation(line: 153, column: 5, scope: !585)
!585 = distinct !DILexicalBlock(scope: !580, file: !2, line: 152, column: 30)
!586 = !DILocation(line: 154, column: 5, scope: !585)
!587 = !DILocation(line: 156, column: 3, scope: !564)
!588 = !DILocation(line: 156, column: 22, scope: !564)
!589 = !DILocation(line: 156, column: 11, scope: !564)
!590 = !DILocation(line: 156, column: 10, scope: !564)
!591 = !DILocation(line: 157, column: 20, scope: !592)
!592 = distinct !DILexicalBlock(scope: !564, file: !2, line: 156, column: 28)
!593 = !DILocation(line: 157, column: 39, scope: !592)
!594 = !DILocation(line: 157, column: 25, scope: !592)
!595 = !DILocation(line: 157, column: 5, scope: !592)
!596 = distinct !{!596, !587, !597, !249}
!597 = !DILocation(line: 158, column: 3, scope: !564)
!598 = !DILocation(line: 160, column: 19, scope: !599)
!599 = distinct !DILexicalBlock(scope: !564, file: !2, line: 160, column: 7)
!600 = !DILocation(line: 160, column: 8, scope: !599)
!601 = !DILocation(line: 160, column: 7, scope: !599)
!602 = !DILocation(line: 161, column: 5, scope: !603)
!603 = distinct !DILexicalBlock(scope: !599, file: !2, line: 160, column: 25)
!604 = !DILocation(line: 162, column: 5, scope: !603)
!605 = !DILocation(line: 166, column: 3, scope: !564)
!606 = !DILocation(line: 166, column: 22, scope: !564)
!607 = !DILocation(line: 166, column: 11, scope: !564)
!608 = !DILocation(line: 166, column: 10, scope: !564)
!609 = !DILocation(line: 167, column: 20, scope: !610)
!610 = distinct !DILexicalBlock(scope: !564, file: !2, line: 166, column: 28)
!611 = !DILocation(line: 167, column: 39, scope: !610)
!612 = !DILocation(line: 167, column: 25, scope: !610)
!613 = !DILocation(line: 167, column: 5, scope: !610)
!614 = distinct !{!614, !605, !615, !249}
!615 = !DILocation(line: 168, column: 3, scope: !564)
!616 = !DILocation(line: 170, column: 19, scope: !617)
!617 = distinct !DILexicalBlock(scope: !564, file: !2, line: 170, column: 7)
!618 = !DILocation(line: 170, column: 8, scope: !617)
!619 = !DILocation(line: 170, column: 7, scope: !617)
!620 = !DILocation(line: 171, column: 5, scope: !621)
!621 = distinct !DILexicalBlock(scope: !617, file: !2, line: 170, column: 25)
!622 = !DILocation(line: 172, column: 5, scope: !621)
!623 = !DILocation(line: 175, column: 16, scope: !564)
!624 = !DILocation(line: 175, column: 3, scope: !564)
!625 = !DILocation(line: 177, column: 18, scope: !626)
!626 = distinct !DILexicalBlock(scope: !564, file: !2, line: 177, column: 7)
!627 = !DILocation(line: 177, column: 7, scope: !626)
!628 = !DILocation(line: 177, column: 24, scope: !626)
!629 = !DILocation(line: 177, column: 28, scope: !626)
!630 = !DILocation(line: 179, column: 29, scope: !631)
!631 = distinct !DILexicalBlock(scope: !626, file: !2, line: 177, column: 37)
!632 = !DILocation(line: 179, column: 18, scope: !631)
!633 = !DILocation(line: 179, column: 35, scope: !631)
!634 = !DILocation(line: 178, column: 5, scope: !631)
!635 = !DILocation(line: 180, column: 5, scope: !631)
!636 = !DILocation(line: 183, column: 17, scope: !637)
!637 = distinct !DILexicalBlock(scope: !564, file: !2, line: 183, column: 7)
!638 = !DILocation(line: 183, column: 7, scope: !637)
!639 = !DILocation(line: 183, column: 23, scope: !637)
!640 = !DILocation(line: 183, column: 27, scope: !637)
!641 = !DILocation(line: 185, column: 28, scope: !642)
!642 = distinct !DILexicalBlock(scope: !637, file: !2, line: 183, column: 33)
!643 = !DILocation(line: 185, column: 18, scope: !642)
!644 = !DILocation(line: 185, column: 34, scope: !642)
!645 = !DILocation(line: 184, column: 5, scope: !642)
!646 = !DILocation(line: 186, column: 5, scope: !642)
!647 = !DILocation(line: 189, column: 18, scope: !648)
!648 = distinct !DILexicalBlock(scope: !564, file: !2, line: 189, column: 7)
!649 = !DILocation(line: 189, column: 7, scope: !648)
!650 = !DILocation(line: 189, column: 24, scope: !648)
!651 = !DILocation(line: 189, column: 28, scope: !648)
!652 = !DILocation(line: 191, column: 29, scope: !653)
!653 = distinct !DILexicalBlock(scope: !648, file: !2, line: 189, column: 37)
!654 = !DILocation(line: 191, column: 18, scope: !653)
!655 = !DILocation(line: 191, column: 35, scope: !653)
!656 = !DILocation(line: 190, column: 5, scope: !653)
!657 = !DILocation(line: 192, column: 5, scope: !653)
!658 = !DILocation(line: 195, column: 17, scope: !659)
!659 = distinct !DILexicalBlock(scope: !564, file: !2, line: 195, column: 7)
!660 = !DILocation(line: 195, column: 7, scope: !659)
!661 = !DILocation(line: 195, column: 23, scope: !659)
!662 = !DILocation(line: 195, column: 27, scope: !659)
!663 = !DILocation(line: 197, column: 28, scope: !664)
!664 = distinct !DILexicalBlock(scope: !659, file: !2, line: 195, column: 33)
!665 = !DILocation(line: 197, column: 18, scope: !664)
!666 = !DILocation(line: 197, column: 34, scope: !664)
!667 = !DILocation(line: 196, column: 5, scope: !664)
!668 = !DILocation(line: 198, column: 5, scope: !664)
!669 = !DILocation(line: 201, column: 19, scope: !670)
!670 = distinct !DILexicalBlock(scope: !564, file: !2, line: 201, column: 7)
!671 = !DILocation(line: 201, column: 7, scope: !670)
!672 = !DILocation(line: 201, column: 24, scope: !670)
!673 = !DILocation(line: 203, column: 30, scope: !674)
!674 = distinct !DILexicalBlock(scope: !670, file: !2, line: 201, column: 33)
!675 = !DILocation(line: 203, column: 18, scope: !674)
!676 = !DILocation(line: 202, column: 5, scope: !674)
!677 = !DILocation(line: 204, column: 5, scope: !674)
!678 = !DILocation(line: 207, column: 19, scope: !679)
!679 = distinct !DILexicalBlock(scope: !564, file: !2, line: 207, column: 7)
!680 = !DILocation(line: 207, column: 24, scope: !679)
!681 = !DILocation(line: 207, column: 8, scope: !679)
!682 = !DILocation(line: 207, column: 7, scope: !679)
!683 = !DILocation(line: 208, column: 5, scope: !684)
!684 = distinct !DILexicalBlock(scope: !679, file: !2, line: 207, column: 30)
!685 = !DILocation(line: 209, column: 5, scope: !684)
!686 = !DILocation(line: 211, column: 21, scope: !564)
!687 = !DILocation(line: 211, column: 9, scope: !564)
!688 = !DILocation(line: 211, column: 7, scope: !564)
!689 = !DILocation(line: 212, column: 8, scope: !564)
!690 = !DILocation(line: 212, column: 3, scope: !564)
!691 = !DILocation(line: 213, column: 8, scope: !564)
!692 = !DILocation(line: 213, column: 3, scope: !564)
!693 = !DILocation(line: 214, column: 8, scope: !564)
!694 = !DILocation(line: 214, column: 3, scope: !564)
!695 = !DILocation(line: 216, column: 10, scope: !564)
!696 = !DILocation(line: 216, column: 3, scope: !564)
!697 = distinct !DISubprogram(name: "list_first", scope: !2, file: !2, line: 23, type: !110, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !58, retainedNodes: !80)
!698 = !DILocalVariable(name: "head", arg: 1, scope: !697, file: !2, line: 23, type: !60)
!699 = !DILocation(line: 23, column: 29, scope: !697)
!700 = !DILocation(line: 23, column: 44, scope: !697)
!701 = !DILocation(line: 23, column: 50, scope: !697)
!702 = !DILocation(line: 23, column: 37, scope: !697)
!703 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 219, type: !704, scopeLine: 219, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !58, retainedNodes: !80)
!704 = !DISubroutineType(types: !705)
!705 = !{!65, !65, !706}
!706 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !266, size: 64)
!707 = !DILocalVariable(name: "argc", arg: 1, scope: !703, file: !2, line: 219, type: !65)
!708 = !DILocation(line: 219, column: 14, scope: !703)
!709 = !DILocalVariable(name: "argv", arg: 2, scope: !703, file: !2, line: 219, type: !706)
!710 = !DILocation(line: 219, column: 26, scope: !703)
!711 = !DILocalVariable(name: "n", scope: !703, file: !2, line: 225, type: !65)
!712 = !DILocation(line: 225, column: 7, scope: !703)
!713 = !DILocation(line: 225, column: 13, scope: !703)
!714 = !DILocation(line: 225, column: 18, scope: !703)
!715 = !DILocation(line: 225, column: 12, scope: !703)
!716 = !DILocation(line: 225, column: 31, scope: !703)
!717 = !DILocation(line: 225, column: 26, scope: !703)
!718 = !DILocalVariable(name: "result", scope: !703, file: !2, line: 226, type: !65)
!719 = !DILocation(line: 226, column: 7, scope: !703)
!720 = !DILocation(line: 227, column: 3, scope: !703)
!721 = !DILocation(line: 227, column: 10, scope: !703)
!722 = !DILocation(line: 227, column: 23, scope: !703)
!723 = !DILocation(line: 227, column: 21, scope: !703)
!724 = distinct !{!724, !720, !725, !249}
!725 = !DILocation(line: 227, column: 34, scope: !703)
!726 = !DILocation(line: 228, column: 18, scope: !703)
!727 = !DILocation(line: 228, column: 3, scope: !703)
!728 = !DILocation(line: 229, column: 3, scope: !703)
