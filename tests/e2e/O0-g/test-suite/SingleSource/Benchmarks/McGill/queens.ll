; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/queens.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/queens.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/queens.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@printing = dso_local global i32 1, align 4, !dbg !0
@findall = dso_local global i32 0, align 4, !dbg !7
@solutions = dso_local global i64 0, align 8, !dbg !10
@progname = dso_local global ptr null, align 8, !dbg !13
@.str = private unnamed_addr constant [168 x i8] c"Usage:  %s [-ac] n\0A\09n\09Number of queens (rows and columns). An integer from 1 to 100.\0A\09-a\09Find and print all solutions.\0A\09-c\09Count all solutions, but do not print them.\0A\00", align 1, !dbg !17
@queens = dso_local global i32 0, align 4, !dbg !76
@stderr = external global ptr, align 8
@.str.1 = private unnamed_addr constant [25 x i8] c"%s: Illegal option '%s'\0A\00", align 1, !dbg !22
@.str.2 = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !27
@.str.3 = private unnamed_addr constant [31 x i8] c"%s: Non-integer argument '%s'\0A\00", align 1, !dbg !32
@.str.4 = private unnamed_addr constant [32 x i8] c"%s: n must be positive integer\0A\00", align 1, !dbg !37
@.str.5 = private unnamed_addr constant [36 x i8] c"%s: Can't have more than %d queens\0A\00", align 1, !dbg !42
@.str.6 = private unnamed_addr constant [24 x i8] c"%s: Missing n argument\0A\00", align 1, !dbg !47
@files = dso_local global i32 0, align 4, !dbg !80
@ranks = dso_local global i32 0, align 4, !dbg !78
@.str.7 = private unnamed_addr constant [32 x i8] c"%d queen%s on a %dx%d board...\0A\00", align 1, !dbg !52
@.str.8 = private unnamed_addr constant [2 x i8] c"s\00", align 1, !dbg !54
@.str.9 = private unnamed_addr constant [1 x i8] zeroinitializer, align 1, !dbg !59
@stdout = external global ptr, align 8
@file = dso_local global [100 x i32] zeroinitializer, align 16, !dbg !87
@bakdiag = dso_local global [199 x i32] zeroinitializer, align 16, !dbg !94
@fordiag = dso_local global [199 x i32] zeroinitializer, align 16, !dbg !89
@.str.10 = private unnamed_addr constant [24 x i8] c"...there is 1 solution\0A\00", align 1, !dbg !64
@.str.11 = private unnamed_addr constant [28 x i8] c"...there are %ld solutions\0A\00", align 1, !dbg !66
@.str.12 = private unnamed_addr constant [17 x i8] c"\0ASolution #%lu:\0A\00", align 1, !dbg !71
@queen = dso_local global [100 x i32] zeroinitializer, align 16, !dbg !82

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !103 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !108, !DIExpression(), !109)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !110, !DIExpression(), !111)
    #dbg_declare(ptr %6, !112, !DIExpression(), !113)
    #dbg_declare(ptr %7, !114, !DIExpression(), !115)
    #dbg_declare(ptr %8, !116, !DIExpression(), !117)
  store ptr @.str, ptr %8, align 8, !dbg !117
  %9 = load ptr, ptr %5, align 8, !dbg !118
  %10 = getelementptr inbounds ptr, ptr %9, i64 0, !dbg !118
  %11 = load ptr, ptr %10, align 8, !dbg !118
  store ptr %11, ptr @progname, align 8, !dbg !119
  store i32 0, ptr @printing, align 4, !dbg !120
  store i32 14, ptr @queens, align 4, !dbg !121
  store i32 1, ptr @findall, align 4, !dbg !122
  store i32 1, ptr %6, align 4, !dbg !123
  br label %12, !dbg !125

12:                                               ; preds = %78, %2
  %13 = load i32, ptr %6, align 4, !dbg !126
  %14 = load i32, ptr %4, align 4, !dbg !128
  %15 = icmp slt i32 %13, %14, !dbg !129
  br i1 %15, label %16, label %81, !dbg !130

16:                                               ; preds = %12
  %17 = load ptr, ptr %5, align 8, !dbg !131
  %18 = load i32, ptr %6, align 4, !dbg !133
  %19 = sext i32 %18 to i64, !dbg !131
  %20 = getelementptr inbounds ptr, ptr %17, i64 %19, !dbg !131
  %21 = load ptr, ptr %20, align 8, !dbg !131
  store ptr %21, ptr %7, align 8, !dbg !134
  %22 = load ptr, ptr %7, align 8, !dbg !135
  %23 = load i8, ptr %22, align 1, !dbg !137
  %24 = sext i8 %23 to i32, !dbg !137
  %25 = icmp eq i32 %24, 45, !dbg !138
  br i1 %25, label %26, label %53, !dbg !138

26:                                               ; preds = %16
  br label %27, !dbg !139

27:                                               ; preds = %51, %26
  %28 = load ptr, ptr %7, align 8, !dbg !141
  %29 = getelementptr inbounds nuw i8, ptr %28, i32 1, !dbg !141
  store ptr %29, ptr %7, align 8, !dbg !141
  %30 = load i8, ptr %29, align 1, !dbg !142
  %31 = icmp ne i8 %30, 0, !dbg !139
  br i1 %31, label %32, label %52, !dbg !139

32:                                               ; preds = %27
  %33 = load ptr, ptr %7, align 8, !dbg !143
  %34 = load i8, ptr %33, align 1, !dbg !145
  %35 = sext i8 %34 to i32, !dbg !145
  switch i32 %35, label %38 [
    i32 99, label %36
    i32 97, label %37
  ], !dbg !146

36:                                               ; preds = %32
  store i32 0, ptr @printing, align 4, !dbg !147
  br label %37, !dbg !149

37:                                               ; preds = %32, %36
  store i32 1, ptr @findall, align 4, !dbg !150
  br label %51, !dbg !151

38:                                               ; preds = %32
  %39 = load ptr, ptr @stderr, align 8, !dbg !152
  %40 = load ptr, ptr @progname, align 8, !dbg !153
  %41 = load ptr, ptr %5, align 8, !dbg !154
  %42 = load i32, ptr %6, align 4, !dbg !155
  %43 = sext i32 %42 to i64, !dbg !154
  %44 = getelementptr inbounds ptr, ptr %41, i64 %43, !dbg !154
  %45 = load ptr, ptr %44, align 8, !dbg !154
  %46 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %39, ptr noundef @.str.1, ptr noundef %40, ptr noundef %45) #4, !dbg !156
  %47 = load ptr, ptr @stderr, align 8, !dbg !157
  %48 = load ptr, ptr %8, align 8, !dbg !158
  %49 = load ptr, ptr @progname, align 8, !dbg !159
  %50 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %47, ptr noundef %48, ptr noundef %49) #4, !dbg !160
  call void @exit(i32 noundef -1) #5, !dbg !161
  unreachable, !dbg !161

51:                                               ; preds = %37
  br label %27, !dbg !139, !llvm.loop !162

52:                                               ; preds = %27
  br label %77, !dbg !165

53:                                               ; preds = %16
  %54 = load ptr, ptr %7, align 8, !dbg !166
  %55 = call i32 (ptr, ptr, ...) @__isoc99_sscanf(ptr noundef %54, ptr noundef @.str.2, ptr noundef @queens) #4, !dbg !169
  %56 = icmp ne i32 %55, 1, !dbg !170
  br i1 %56, label %57, label %62, !dbg !170

57:                                               ; preds = %53
  %58 = load ptr, ptr @stderr, align 8, !dbg !171
  %59 = load ptr, ptr @progname, align 8, !dbg !173
  %60 = load ptr, ptr %7, align 8, !dbg !174
  %61 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %58, ptr noundef @.str.3, ptr noundef %59, ptr noundef %60) #4, !dbg !175
  call void @exit(i32 noundef -1) #5, !dbg !176
  unreachable, !dbg !176

62:                                               ; preds = %53
  %63 = load i32, ptr @queens, align 4, !dbg !177
  %64 = icmp sle i32 %63, 0, !dbg !179
  br i1 %64, label %65, label %69, !dbg !179

65:                                               ; preds = %62
  %66 = load ptr, ptr @stderr, align 8, !dbg !180
  %67 = load ptr, ptr @progname, align 8, !dbg !182
  %68 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %66, ptr noundef @.str.4, ptr noundef %67) #4, !dbg !183
  call void @exit(i32 noundef -1) #5, !dbg !184
  unreachable, !dbg !184

69:                                               ; preds = %62
  %70 = load i32, ptr @queens, align 4, !dbg !185
  %71 = icmp sgt i32 %70, 100, !dbg !187
  br i1 %71, label %72, label %76, !dbg !187

72:                                               ; preds = %69
  %73 = load ptr, ptr @stderr, align 8, !dbg !188
  %74 = load ptr, ptr @progname, align 8, !dbg !190
  %75 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %73, ptr noundef @.str.5, ptr noundef %74, i32 noundef 100) #4, !dbg !191
  call void @exit(i32 noundef -1) #5, !dbg !192
  unreachable, !dbg !192

76:                                               ; preds = %69
  br label %77

77:                                               ; preds = %76, %52
  br label %78, !dbg !193

78:                                               ; preds = %77
  %79 = load i32, ptr %6, align 4, !dbg !194
  %80 = add nsw i32 %79, 1, !dbg !194
  store i32 %80, ptr %6, align 4, !dbg !194
  br label %12, !dbg !195, !llvm.loop !196

81:                                               ; preds = %12
  %82 = load i32, ptr @queens, align 4, !dbg !198
  %83 = icmp ne i32 %82, 0, !dbg !198
  br i1 %83, label %92, label %84, !dbg !200

84:                                               ; preds = %81
  %85 = load ptr, ptr @stderr, align 8, !dbg !201
  %86 = load ptr, ptr @progname, align 8, !dbg !203
  %87 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %85, ptr noundef @.str.6, ptr noundef %86) #4, !dbg !204
  %88 = load ptr, ptr @stderr, align 8, !dbg !205
  %89 = load ptr, ptr %8, align 8, !dbg !206
  %90 = load ptr, ptr @progname, align 8, !dbg !207
  %91 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %88, ptr noundef %89, ptr noundef %90) #4, !dbg !208
  call void @exit(i32 noundef -1) #5, !dbg !209
  unreachable, !dbg !209

92:                                               ; preds = %81
  %93 = load i32, ptr @queens, align 4, !dbg !210
  store i32 %93, ptr @files, align 4, !dbg !211
  store i32 %93, ptr @ranks, align 4, !dbg !212
  %94 = load i32, ptr @queens, align 4, !dbg !213
  %95 = load i32, ptr @queens, align 4, !dbg !214
  %96 = icmp sgt i32 %95, 1, !dbg !215
  %97 = zext i1 %96 to i64, !dbg !214
  %98 = select i1 %96, ptr @.str.8, ptr @.str.9, !dbg !214
  %99 = load i32, ptr @ranks, align 4, !dbg !216
  %100 = load i32, ptr @files, align 4, !dbg !217
  %101 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %94, ptr noundef %98, i32 noundef %99, i32 noundef %100), !dbg !218
  %102 = load ptr, ptr @stdout, align 8, !dbg !219
  %103 = call i32 @fflush(ptr noundef %102), !dbg !220
  store i64 0, ptr @solutions, align 8, !dbg !221
  store i32 0, ptr %6, align 4, !dbg !222
  br label %104, !dbg !224

104:                                              ; preds = %111, %92
  %105 = load i32, ptr %6, align 4, !dbg !225
  %106 = icmp slt i32 %105, 100, !dbg !227
  br i1 %106, label %107, label %114, !dbg !228

107:                                              ; preds = %104
  %108 = load i32, ptr %6, align 4, !dbg !229
  %109 = sext i32 %108 to i64, !dbg !230
  %110 = getelementptr inbounds [100 x i32], ptr @file, i64 0, i64 %109, !dbg !230
  store i32 101, ptr %110, align 4, !dbg !231
  br label %111, !dbg !230

111:                                              ; preds = %107
  %112 = load i32, ptr %6, align 4, !dbg !232
  %113 = add nsw i32 %112, 1, !dbg !232
  store i32 %113, ptr %6, align 4, !dbg !232
  br label %104, !dbg !233, !llvm.loop !234

114:                                              ; preds = %104
  store i32 0, ptr %6, align 4, !dbg !236
  br label %115, !dbg !238

115:                                              ; preds = %125, %114
  %116 = load i32, ptr %6, align 4, !dbg !239
  %117 = icmp slt i32 %116, 199, !dbg !241
  br i1 %117, label %118, label %128, !dbg !242

118:                                              ; preds = %115
  %119 = load i32, ptr %6, align 4, !dbg !243
  %120 = sext i32 %119 to i64, !dbg !244
  %121 = getelementptr inbounds [199 x i32], ptr @bakdiag, i64 0, i64 %120, !dbg !244
  store i32 101, ptr %121, align 4, !dbg !245
  %122 = load i32, ptr %6, align 4, !dbg !246
  %123 = sext i32 %122 to i64, !dbg !247
  %124 = getelementptr inbounds [199 x i32], ptr @fordiag, i64 0, i64 %123, !dbg !247
  store i32 101, ptr %124, align 4, !dbg !248
  br label %125, !dbg !247

125:                                              ; preds = %118
  %126 = load i32, ptr %6, align 4, !dbg !249
  %127 = add nsw i32 %126, 1, !dbg !249
  store i32 %127, ptr %6, align 4, !dbg !249
  br label %115, !dbg !250, !llvm.loop !251

128:                                              ; preds = %115
  call void @find(i32 noundef 0), !dbg !253
  %129 = load i32, ptr @printing, align 4, !dbg !254
  %130 = icmp ne i32 %129, 0, !dbg !254
  br i1 %130, label %131, label %136, !dbg !256

131:                                              ; preds = %128
  %132 = load i64, ptr @solutions, align 8, !dbg !257
  %133 = icmp ne i64 %132, 0, !dbg !257
  br i1 %133, label %134, label %136, !dbg !256

134:                                              ; preds = %131
  %135 = call i32 @putchar(i32 noundef 10), !dbg !258
  br label %136, !dbg !258

136:                                              ; preds = %134, %131, %128
  %137 = load i64, ptr @solutions, align 8, !dbg !259
  %138 = icmp eq i64 %137, 1, !dbg !261
  br i1 %138, label %139, label %141, !dbg !261

139:                                              ; preds = %136
  %140 = call i32 (ptr, ...) @printf(ptr noundef @.str.10), !dbg !262
  br label %144, !dbg !262

141:                                              ; preds = %136
  %142 = load i64, ptr @solutions, align 8, !dbg !263
  %143 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, i64 noundef %142), !dbg !264
  br label %144

144:                                              ; preds = %141, %139
  call void @exit(i32 noundef 0) #5, !dbg !265
  unreachable, !dbg !265
}

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #2

; Function Attrs: nounwind
declare i32 @__isoc99_sscanf(ptr noundef, ptr noundef, ...) #1

declare i32 @printf(ptr noundef, ...) #3

declare i32 @fflush(ptr noundef) #3

; Function Attrs: noinline nounwind uwtable
define dso_local void @find(i32 noundef %0) #0 !dbg !266 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !269, !DIExpression(), !270)
    #dbg_declare(ptr %3, !271, !DIExpression(), !272)
    #dbg_declare(ptr %4, !273, !DIExpression(), !275)
    #dbg_declare(ptr %5, !276, !DIExpression(), !277)
    #dbg_declare(ptr %6, !278, !DIExpression(), !279)
  %7 = load i32, ptr %2, align 4, !dbg !280
  %8 = load i32, ptr @queens, align 4, !dbg !282
  %9 = icmp eq i32 %7, %8, !dbg !283
  br i1 %9, label %10, label %21, !dbg !283

10:                                               ; preds = %1
  %11 = load i64, ptr @solutions, align 8, !dbg !284
  %12 = add i64 %11, 1, !dbg !284
  store i64 %12, ptr @solutions, align 8, !dbg !284
  %13 = load i32, ptr @printing, align 4, !dbg !286
  %14 = icmp ne i32 %13, 0, !dbg !286
  br i1 %14, label %15, label %16, !dbg !286

15:                                               ; preds = %10
  call void @pboard(), !dbg !288
  br label %16, !dbg !288

16:                                               ; preds = %15, %10
  %17 = load i32, ptr @findall, align 4, !dbg !289
  %18 = icmp ne i32 %17, 0, !dbg !289
  br i1 %18, label %20, label %19, !dbg !291

19:                                               ; preds = %16
  call void @exit(i32 noundef 0) #5, !dbg !292
  unreachable, !dbg !292

20:                                               ; preds = %16
  br label %75, !dbg !293

21:                                               ; preds = %1
  store i32 0, ptr %3, align 4, !dbg !294
  store ptr @file, ptr %4, align 8, !dbg !297
  %22 = load i32, ptr %2, align 4, !dbg !298
  %23 = sext i32 %22 to i64, !dbg !299
  %24 = getelementptr inbounds [199 x i32], ptr @fordiag, i64 0, i64 %23, !dbg !299
  store ptr %24, ptr %5, align 8, !dbg !300
  %25 = load i32, ptr %2, align 4, !dbg !301
  %26 = load i32, ptr @files, align 4, !dbg !302
  %27 = add nsw i32 %25, %26, !dbg !303
  %28 = sub nsw i32 %27, 1, !dbg !304
  %29 = sext i32 %28 to i64, !dbg !305
  %30 = getelementptr inbounds [199 x i32], ptr @bakdiag, i64 0, i64 %29, !dbg !305
  store ptr %30, ptr %6, align 8, !dbg !306
  br label %31, !dbg !307

31:                                               ; preds = %65, %21
  %32 = load i32, ptr %3, align 4, !dbg !308
  %33 = load i32, ptr @files, align 4, !dbg !310
  %34 = icmp slt i32 %32, %33, !dbg !311
  br i1 %34, label %35, label %74, !dbg !312

35:                                               ; preds = %31
  %36 = load ptr, ptr %4, align 8, !dbg !313
  %37 = load i32, ptr %36, align 4, !dbg !316
  %38 = load i32, ptr %2, align 4, !dbg !317
  %39 = icmp sge i32 %37, %38, !dbg !318
  br i1 %39, label %40, label %64, !dbg !319

40:                                               ; preds = %35
  %41 = load ptr, ptr %5, align 8, !dbg !320
  %42 = load i32, ptr %41, align 4, !dbg !321
  %43 = load i32, ptr %2, align 4, !dbg !322
  %44 = icmp sge i32 %42, %43, !dbg !323
  br i1 %44, label %45, label %64, !dbg !324

45:                                               ; preds = %40
  %46 = load ptr, ptr %6, align 8, !dbg !325
  %47 = load i32, ptr %46, align 4, !dbg !326
  %48 = load i32, ptr %2, align 4, !dbg !327
  %49 = icmp sge i32 %47, %48, !dbg !328
  br i1 %49, label %50, label %64, !dbg !324

50:                                               ; preds = %45
  %51 = load i32, ptr %3, align 4, !dbg !329
  %52 = load i32, ptr %2, align 4, !dbg !331
  %53 = sext i32 %52 to i64, !dbg !332
  %54 = getelementptr inbounds [100 x i32], ptr @queen, i64 0, i64 %53, !dbg !332
  store i32 %51, ptr %54, align 4, !dbg !333
  %55 = load i32, ptr %2, align 4, !dbg !334
  %56 = load ptr, ptr %6, align 8, !dbg !335
  store i32 %55, ptr %56, align 4, !dbg !336
  %57 = load ptr, ptr %5, align 8, !dbg !337
  store i32 %55, ptr %57, align 4, !dbg !338
  %58 = load ptr, ptr %4, align 8, !dbg !339
  store i32 %55, ptr %58, align 4, !dbg !340
  %59 = load i32, ptr %2, align 4, !dbg !341
  %60 = add nsw i32 %59, 1, !dbg !342
  call void @find(i32 noundef %60), !dbg !343
  %61 = load ptr, ptr %6, align 8, !dbg !344
  store i32 101, ptr %61, align 4, !dbg !345
  %62 = load ptr, ptr %5, align 8, !dbg !346
  store i32 101, ptr %62, align 4, !dbg !347
  %63 = load ptr, ptr %4, align 8, !dbg !348
  store i32 101, ptr %63, align 4, !dbg !349
  br label %64, !dbg !350

64:                                               ; preds = %50, %45, %40, %35
  br label %65, !dbg !351

65:                                               ; preds = %64
  %66 = load i32, ptr %3, align 4, !dbg !352
  %67 = add nsw i32 %66, 1, !dbg !352
  store i32 %67, ptr %3, align 4, !dbg !352
  %68 = load ptr, ptr %4, align 8, !dbg !353
  %69 = getelementptr inbounds nuw i32, ptr %68, i32 1, !dbg !353
  store ptr %69, ptr %4, align 8, !dbg !353
  %70 = load ptr, ptr %5, align 8, !dbg !354
  %71 = getelementptr inbounds nuw i32, ptr %70, i32 1, !dbg !354
  store ptr %71, ptr %5, align 8, !dbg !354
  %72 = load ptr, ptr %6, align 8, !dbg !355
  %73 = getelementptr inbounds i32, ptr %72, i32 -1, !dbg !355
  store ptr %73, ptr %6, align 8, !dbg !355
  br label %31, !dbg !356, !llvm.loop !357

74:                                               ; preds = %31
  br label %75

75:                                               ; preds = %74, %20
  ret void, !dbg !359
}

declare i32 @putchar(i32 noundef) #3

; Function Attrs: noinline nounwind uwtable
define dso_local void @pboard() #0 !dbg !360 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
    #dbg_declare(ptr %1, !363, !DIExpression(), !364)
    #dbg_declare(ptr %2, !365, !DIExpression(), !366)
  %3 = load i32, ptr @findall, align 4, !dbg !367
  %4 = icmp ne i32 %3, 0, !dbg !367
  br i1 %4, label %5, label %8, !dbg !367

5:                                                ; preds = %0
  %6 = load i64, ptr @solutions, align 8, !dbg !369
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i64 noundef %6), !dbg !370
  br label %8, !dbg !370

8:                                                ; preds = %5, %0
  store i32 0, ptr %1, align 4, !dbg !371
  br label %9, !dbg !373

9:                                                ; preds = %36, %8
  %10 = load i32, ptr %1, align 4, !dbg !374
  %11 = load i32, ptr @ranks, align 4, !dbg !376
  %12 = icmp slt i32 %10, %11, !dbg !377
  br i1 %12, label %13, label %39, !dbg !378

13:                                               ; preds = %9
  store i32 0, ptr %2, align 4, !dbg !379
  br label %14, !dbg !382

14:                                               ; preds = %31, %13
  %15 = load i32, ptr %2, align 4, !dbg !383
  %16 = load i32, ptr @files, align 4, !dbg !385
  %17 = icmp slt i32 %15, %16, !dbg !386
  br i1 %17, label %18, label %34, !dbg !387

18:                                               ; preds = %14
  %19 = call i32 @putchar(i32 noundef 32), !dbg !388
  %20 = load i32, ptr %2, align 4, !dbg !390
  %21 = load i32, ptr %1, align 4, !dbg !392
  %22 = sext i32 %21 to i64, !dbg !393
  %23 = getelementptr inbounds [100 x i32], ptr @queen, i64 0, i64 %22, !dbg !393
  %24 = load i32, ptr %23, align 4, !dbg !393
  %25 = icmp eq i32 %20, %24, !dbg !394
  br i1 %25, label %26, label %28, !dbg !394

26:                                               ; preds = %18
  %27 = call i32 @putchar(i32 noundef 81), !dbg !395
  br label %30, !dbg !395

28:                                               ; preds = %18
  %29 = call i32 @putchar(i32 noundef 45), !dbg !396
  br label %30

30:                                               ; preds = %28, %26
  br label %31, !dbg !397

31:                                               ; preds = %30
  %32 = load i32, ptr %2, align 4, !dbg !398
  %33 = add nsw i32 %32, 1, !dbg !398
  store i32 %33, ptr %2, align 4, !dbg !398
  br label %14, !dbg !399, !llvm.loop !400

34:                                               ; preds = %14
  %35 = call i32 @putchar(i32 noundef 10), !dbg !402
  br label %36, !dbg !403

36:                                               ; preds = %34
  %37 = load i32, ptr %1, align 4, !dbg !404
  %38 = add nsw i32 %37, 1, !dbg !404
  store i32 %38, ptr %1, align 4, !dbg !404
  br label %9, !dbg !405, !llvm.loop !406

39:                                               ; preds = %9
  %40 = load ptr, ptr @stdout, align 8, !dbg !408
  %41 = call i32 @fflush(ptr noundef %40), !dbg !409
  ret void, !dbg !410
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!96, !97, !98, !99, !100, !101}
!llvm.ident = !{!102}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "printing", scope: !2, file: !3, line: 183, type: !9, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/McGill/queens.c", directory: ".", checksumkind: CSK_MD5, checksum: "99e3ef409c8d2b3718ed7222f16e8f67")
!4 = !{!5}
!5 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!6 = !{!0, !7, !10, !13, !17, !22, !27, !32, !37, !42, !47, !52, !54, !59, !64, !66, !71, !76, !78, !80, !82, !87, !89, !94}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "findall", scope: !2, file: !3, line: 184, type: !9, isLocal: false, isDefinition: true)
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !DIGlobalVariableExpression(var: !11, expr: !DIExpression())
!11 = distinct !DIGlobalVariable(name: "solutions", scope: !2, file: !3, line: 186, type: !12, isLocal: false, isDefinition: true)
!12 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(name: "progname", scope: !2, file: !3, line: 191, type: !15, isLocal: false, isDefinition: true)
!15 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !16, size: 64)
!16 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !3, line: 210, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 1344, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 168)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !3, line: 241, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 200, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 25)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !3, line: 248, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 24, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 3)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !3, line: 249, type: !34, isLocal: true, isDefinition: true)
!34 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 248, elements: !35)
!35 = !{!36}
!36 = !DISubrange(count: 31)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(scope: null, file: !3, line: 253, type: !39, isLocal: true, isDefinition: true)
!39 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 256, elements: !40)
!40 = !{!41}
!41 = !DISubrange(count: 32)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(scope: null, file: !3, line: 257, type: !44, isLocal: true, isDefinition: true)
!44 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 288, elements: !45)
!45 = !{!46}
!46 = !DISubrange(count: 36)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(scope: null, file: !3, line: 264, type: !49, isLocal: true, isDefinition: true)
!49 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 192, elements: !50)
!50 = !{!51}
!51 = !DISubrange(count: 24)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(scope: null, file: !3, line: 270, type: !39, isLocal: true, isDefinition: true)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(scope: null, file: !3, line: 271, type: !56, isLocal: true, isDefinition: true)
!56 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 16, elements: !57)
!57 = !{!58}
!58 = !DISubrange(count: 2)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(scope: null, file: !3, line: 271, type: !61, isLocal: true, isDefinition: true)
!61 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 8, elements: !62)
!62 = !{!63}
!63 = !DISubrange(count: 1)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(scope: null, file: !3, line: 284, type: !49, isLocal: true, isDefinition: true)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(scope: null, file: !3, line: 285, type: !68, isLocal: true, isDefinition: true)
!68 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 224, elements: !69)
!69 = !{!70}
!70 = !DISubrange(count: 28)
!71 = !DIGlobalVariableExpression(var: !72, expr: !DIExpression())
!72 = distinct !DIGlobalVariable(scope: null, file: !3, line: 304, type: !73, isLocal: true, isDefinition: true)
!73 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 136, elements: !74)
!74 = !{!75}
!75 = !DISubrange(count: 17)
!76 = !DIGlobalVariableExpression(var: !77, expr: !DIExpression())
!77 = distinct !DIGlobalVariable(name: "queens", scope: !2, file: !3, line: 180, type: !9, isLocal: false, isDefinition: true)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(name: "ranks", scope: !2, file: !3, line: 181, type: !9, isLocal: false, isDefinition: true)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(name: "files", scope: !2, file: !3, line: 182, type: !9, isLocal: false, isDefinition: true)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(name: "queen", scope: !2, file: !3, line: 187, type: !84, isLocal: false, isDefinition: true)
!84 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, size: 3200, elements: !85)
!85 = !{!86}
!86 = !DISubrange(count: 100)
!87 = !DIGlobalVariableExpression(var: !88, expr: !DIExpression())
!88 = distinct !DIGlobalVariable(name: "file", scope: !2, file: !3, line: 188, type: !84, isLocal: false, isDefinition: true)
!89 = !DIGlobalVariableExpression(var: !90, expr: !DIExpression())
!90 = distinct !DIGlobalVariable(name: "fordiag", scope: !2, file: !3, line: 189, type: !91, isLocal: false, isDefinition: true)
!91 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, size: 6368, elements: !92)
!92 = !{!93}
!93 = !DISubrange(count: 199)
!94 = !DIGlobalVariableExpression(var: !95, expr: !DIExpression())
!95 = distinct !DIGlobalVariable(name: "bakdiag", scope: !2, file: !3, line: 190, type: !91, isLocal: false, isDefinition: true)
!96 = !{i32 7, !"Dwarf Version", i32 5}
!97 = !{i32 2, !"Debug Info Version", i32 3}
!98 = !{i32 8, !"PIC Level", i32 2}
!99 = !{i32 7, !"PIE Level", i32 2}
!100 = !{i32 7, !"uwtable", i32 2}
!101 = !{i32 7, !"frame-pointer", i32 2}
!102 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!103 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 205, type: !104, scopeLine: 206, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !107)
!104 = !DISubroutineType(types: !105)
!105 = !{!9, !9, !106}
!106 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !15, size: 64)
!107 = !{}
!108 = !DILocalVariable(name: "argc", arg: 1, scope: !103, file: !3, line: 205, type: !9)
!109 = !DILocation(line: 205, column: 14, scope: !103)
!110 = !DILocalVariable(name: "argv", arg: 2, scope: !103, file: !3, line: 205, type: !106)
!111 = !DILocation(line: 205, column: 27, scope: !103)
!112 = !DILocalVariable(name: "i", scope: !103, file: !3, line: 207, type: !9)
!113 = !DILocation(line: 207, column: 18, scope: !103)
!114 = !DILocalVariable(name: "p", scope: !103, file: !3, line: 208, type: !15)
!115 = !DILocation(line: 208, column: 19, scope: !103)
!116 = !DILocalVariable(name: "usage", scope: !103, file: !3, line: 209, type: !15)
!117 = !DILocation(line: 209, column: 10, scope: !103)
!118 = !DILocation(line: 219, column: 15, scope: !103)
!119 = !DILocation(line: 219, column: 13, scope: !103)
!120 = !DILocation(line: 222, column: 13, scope: !103)
!121 = !DILocation(line: 226, column: 11, scope: !103)
!122 = !DILocation(line: 228, column: 12, scope: !103)
!123 = !DILocation(line: 230, column: 10, scope: !124)
!124 = distinct !DILexicalBlock(scope: !103, file: !3, line: 230, column: 4)
!125 = !DILocation(line: 230, column: 8, scope: !124)
!126 = !DILocation(line: 230, column: 15, scope: !127)
!127 = distinct !DILexicalBlock(scope: !124, file: !3, line: 230, column: 4)
!128 = !DILocation(line: 230, column: 19, scope: !127)
!129 = !DILocation(line: 230, column: 17, scope: !127)
!130 = !DILocation(line: 230, column: 4, scope: !124)
!131 = !DILocation(line: 231, column: 11, scope: !132)
!132 = distinct !DILexicalBlock(scope: !127, file: !3, line: 230, column: 30)
!133 = !DILocation(line: 231, column: 16, scope: !132)
!134 = !DILocation(line: 231, column: 9, scope: !132)
!135 = !DILocation(line: 232, column: 11, scope: !136)
!136 = distinct !DILexicalBlock(scope: !132, file: !3, line: 232, column: 10)
!137 = !DILocation(line: 232, column: 10, scope: !136)
!138 = !DILocation(line: 232, column: 13, scope: !136)
!139 = !DILocation(line: 233, column: 10, scope: !140)
!140 = distinct !DILexicalBlock(scope: !136, file: !3, line: 232, column: 21)
!141 = !DILocation(line: 233, column: 17, scope: !140)
!142 = !DILocation(line: 233, column: 16, scope: !140)
!143 = !DILocation(line: 234, column: 21, scope: !144)
!144 = distinct !DILexicalBlock(scope: !140, file: !3, line: 233, column: 22)
!145 = !DILocation(line: 234, column: 20, scope: !144)
!146 = !DILocation(line: 234, column: 13, scope: !144)
!147 = !DILocation(line: 236, column: 28, scope: !148)
!148 = distinct !DILexicalBlock(scope: !144, file: !3, line: 234, column: 24)
!149 = !DILocation(line: 236, column: 19, scope: !148)
!150 = !DILocation(line: 238, column: 27, scope: !148)
!151 = !DILocation(line: 239, column: 19, scope: !148)
!152 = !DILocation(line: 241, column: 27, scope: !148)
!153 = !DILocation(line: 241, column: 62, scope: !148)
!154 = !DILocation(line: 241, column: 71, scope: !148)
!155 = !DILocation(line: 241, column: 76, scope: !148)
!156 = !DILocation(line: 241, column: 19, scope: !148)
!157 = !DILocation(line: 242, column: 27, scope: !148)
!158 = !DILocation(line: 242, column: 34, scope: !148)
!159 = !DILocation(line: 242, column: 40, scope: !148)
!160 = !DILocation(line: 242, column: 19, scope: !148)
!161 = !DILocation(line: 243, column: 19, scope: !148)
!162 = distinct !{!162, !139, !163, !164}
!163 = !DILocation(line: 245, column: 10, scope: !140)
!164 = !{!"llvm.loop.mustprogress"}
!165 = !DILocation(line: 246, column: 7, scope: !140)
!166 = !DILocation(line: 248, column: 20, scope: !167)
!167 = distinct !DILexicalBlock(scope: !168, file: !3, line: 248, column: 13)
!168 = distinct !DILexicalBlock(scope: !136, file: !3, line: 247, column: 12)
!169 = !DILocation(line: 248, column: 13, scope: !167)
!170 = !DILocation(line: 248, column: 36, scope: !167)
!171 = !DILocation(line: 249, column: 21, scope: !172)
!172 = distinct !DILexicalBlock(scope: !167, file: !3, line: 248, column: 42)
!173 = !DILocation(line: 249, column: 62, scope: !172)
!174 = !DILocation(line: 249, column: 71, scope: !172)
!175 = !DILocation(line: 249, column: 13, scope: !172)
!176 = !DILocation(line: 250, column: 13, scope: !172)
!177 = !DILocation(line: 252, column: 13, scope: !178)
!178 = distinct !DILexicalBlock(scope: !168, file: !3, line: 252, column: 13)
!179 = !DILocation(line: 252, column: 20, scope: !178)
!180 = !DILocation(line: 253, column: 21, scope: !181)
!181 = distinct !DILexicalBlock(scope: !178, file: !3, line: 252, column: 26)
!182 = !DILocation(line: 253, column: 63, scope: !181)
!183 = !DILocation(line: 253, column: 13, scope: !181)
!184 = !DILocation(line: 254, column: 13, scope: !181)
!185 = !DILocation(line: 256, column: 13, scope: !186)
!186 = distinct !DILexicalBlock(scope: !168, file: !3, line: 256, column: 13)
!187 = !DILocation(line: 256, column: 20, scope: !186)
!188 = !DILocation(line: 257, column: 21, scope: !189)
!189 = distinct !DILexicalBlock(scope: !186, file: !3, line: 256, column: 33)
!190 = !DILocation(line: 258, column: 16, scope: !189)
!191 = !DILocation(line: 257, column: 13, scope: !189)
!192 = !DILocation(line: 259, column: 13, scope: !189)
!193 = !DILocation(line: 262, column: 4, scope: !132)
!194 = !DILocation(line: 230, column: 25, scope: !127)
!195 = !DILocation(line: 230, column: 4, scope: !127)
!196 = distinct !{!196, !130, !197, !164}
!197 = !DILocation(line: 262, column: 4, scope: !124)
!198 = !DILocation(line: 263, column: 8, scope: !199)
!199 = distinct !DILexicalBlock(scope: !103, file: !3, line: 263, column: 7)
!200 = !DILocation(line: 263, column: 7, scope: !199)
!201 = !DILocation(line: 264, column: 15, scope: !202)
!202 = distinct !DILexicalBlock(scope: !199, file: !3, line: 263, column: 16)
!203 = !DILocation(line: 264, column: 49, scope: !202)
!204 = !DILocation(line: 264, column: 7, scope: !202)
!205 = !DILocation(line: 265, column: 15, scope: !202)
!206 = !DILocation(line: 265, column: 22, scope: !202)
!207 = !DILocation(line: 265, column: 28, scope: !202)
!208 = !DILocation(line: 265, column: 7, scope: !202)
!209 = !DILocation(line: 266, column: 7, scope: !202)
!210 = !DILocation(line: 269, column: 20, scope: !103)
!211 = !DILocation(line: 269, column: 18, scope: !103)
!212 = !DILocation(line: 269, column: 10, scope: !103)
!213 = !DILocation(line: 271, column: 7, scope: !103)
!214 = !DILocation(line: 271, column: 15, scope: !103)
!215 = !DILocation(line: 271, column: 22, scope: !103)
!216 = !DILocation(line: 271, column: 38, scope: !103)
!217 = !DILocation(line: 271, column: 45, scope: !103)
!218 = !DILocation(line: 270, column: 4, scope: !103)
!219 = !DILocation(line: 272, column: 11, scope: !103)
!220 = !DILocation(line: 272, column: 4, scope: !103)
!221 = !DILocation(line: 275, column: 14, scope: !103)
!222 = !DILocation(line: 276, column: 10, scope: !223)
!223 = distinct !DILexicalBlock(scope: !103, file: !3, line: 276, column: 4)
!224 = !DILocation(line: 276, column: 8, scope: !223)
!225 = !DILocation(line: 276, column: 15, scope: !226)
!226 = distinct !DILexicalBlock(scope: !223, file: !3, line: 276, column: 4)
!227 = !DILocation(line: 276, column: 17, scope: !226)
!228 = !DILocation(line: 276, column: 4, scope: !223)
!229 = !DILocation(line: 276, column: 39, scope: !226)
!230 = !DILocation(line: 276, column: 34, scope: !226)
!231 = !DILocation(line: 276, column: 42, scope: !226)
!232 = !DILocation(line: 276, column: 29, scope: !226)
!233 = !DILocation(line: 276, column: 4, scope: !226)
!234 = distinct !{!234, !228, !235, !164}
!235 = !DILocation(line: 276, column: 44, scope: !223)
!236 = !DILocation(line: 277, column: 10, scope: !237)
!237 = distinct !DILexicalBlock(scope: !103, file: !3, line: 277, column: 4)
!238 = !DILocation(line: 277, column: 8, scope: !237)
!239 = !DILocation(line: 277, column: 15, scope: !240)
!240 = distinct !DILexicalBlock(scope: !237, file: !3, line: 277, column: 4)
!241 = !DILocation(line: 277, column: 17, scope: !240)
!242 = !DILocation(line: 277, column: 4, scope: !237)
!243 = !DILocation(line: 277, column: 55, scope: !240)
!244 = !DILocation(line: 277, column: 47, scope: !240)
!245 = !DILocation(line: 277, column: 58, scope: !240)
!246 = !DILocation(line: 277, column: 42, scope: !240)
!247 = !DILocation(line: 277, column: 34, scope: !240)
!248 = !DILocation(line: 277, column: 45, scope: !240)
!249 = !DILocation(line: 277, column: 29, scope: !240)
!250 = !DILocation(line: 277, column: 4, scope: !240)
!251 = distinct !{!251, !242, !252, !164}
!252 = !DILocation(line: 277, column: 60, scope: !237)
!253 = !DILocation(line: 280, column: 4, scope: !103)
!254 = !DILocation(line: 281, column: 7, scope: !255)
!255 = distinct !DILexicalBlock(scope: !103, file: !3, line: 281, column: 7)
!256 = !DILocation(line: 281, column: 16, scope: !255)
!257 = !DILocation(line: 281, column: 19, scope: !255)
!258 = !DILocation(line: 281, column: 30, scope: !255)
!259 = !DILocation(line: 284, column: 7, scope: !260)
!260 = distinct !DILexicalBlock(scope: !103, file: !3, line: 284, column: 7)
!261 = !DILocation(line: 284, column: 17, scope: !260)
!262 = !DILocation(line: 284, column: 23, scope: !260)
!263 = !DILocation(line: 285, column: 48, scope: !260)
!264 = !DILocation(line: 285, column: 9, scope: !260)
!265 = !DILocation(line: 287, column: 4, scope: !103)
!266 = distinct !DISubprogram(name: "find", scope: !3, file: !3, line: 328, type: !267, scopeLine: 329, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !107)
!267 = !DISubroutineType(types: !268)
!268 = !{null, !9}
!269 = !DILocalVariable(name: "level", arg: 1, scope: !266, file: !3, line: 328, type: !9)
!270 = !DILocation(line: 328, column: 24, scope: !266)
!271 = !DILocalVariable(name: "f", scope: !266, file: !3, line: 330, type: !9)
!272 = !DILocation(line: 330, column: 17, scope: !266)
!273 = !DILocalVariable(name: "fp", scope: !266, file: !3, line: 331, type: !274)
!274 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!275 = !DILocation(line: 331, column: 18, scope: !266)
!276 = !DILocalVariable(name: "fdp", scope: !266, file: !3, line: 331, type: !274)
!277 = !DILocation(line: 331, column: 23, scope: !266)
!278 = !DILocalVariable(name: "bdp", scope: !266, file: !3, line: 331, type: !274)
!279 = !DILocation(line: 331, column: 29, scope: !266)
!280 = !DILocation(line: 338, column: 7, scope: !281)
!281 = distinct !DILexicalBlock(scope: !266, file: !3, line: 338, column: 7)
!282 = !DILocation(line: 338, column: 16, scope: !281)
!283 = !DILocation(line: 338, column: 13, scope: !281)
!284 = !DILocation(line: 339, column: 7, scope: !285)
!285 = distinct !DILexicalBlock(scope: !281, file: !3, line: 338, column: 24)
!286 = !DILocation(line: 340, column: 10, scope: !287)
!287 = distinct !DILexicalBlock(scope: !285, file: !3, line: 340, column: 10)
!288 = !DILocation(line: 340, column: 20, scope: !287)
!289 = !DILocation(line: 341, column: 11, scope: !290)
!290 = distinct !DILexicalBlock(scope: !285, file: !3, line: 341, column: 10)
!291 = !DILocation(line: 341, column: 10, scope: !290)
!292 = !DILocation(line: 341, column: 20, scope: !290)
!293 = !DILocation(line: 345, column: 4, scope: !285)
!294 = !DILocation(line: 348, column: 12, scope: !295)
!295 = distinct !DILexicalBlock(scope: !296, file: !3, line: 347, column: 7)
!296 = distinct !DILexicalBlock(scope: !281, file: !3, line: 346, column: 9)
!297 = !DILocation(line: 349, column: 13, scope: !295)
!298 = !DILocation(line: 350, column: 25, scope: !295)
!299 = !DILocation(line: 350, column: 17, scope: !295)
!300 = !DILocation(line: 350, column: 14, scope: !295)
!301 = !DILocation(line: 351, column: 25, scope: !295)
!302 = !DILocation(line: 351, column: 31, scope: !295)
!303 = !DILocation(line: 351, column: 30, scope: !295)
!304 = !DILocation(line: 351, column: 36, scope: !295)
!305 = !DILocation(line: 351, column: 17, scope: !295)
!306 = !DILocation(line: 351, column: 14, scope: !295)
!307 = !DILocation(line: 348, column: 10, scope: !295)
!308 = !DILocation(line: 353, column: 10, scope: !309)
!309 = distinct !DILexicalBlock(scope: !295, file: !3, line: 347, column: 7)
!310 = !DILocation(line: 353, column: 14, scope: !309)
!311 = !DILocation(line: 353, column: 12, scope: !309)
!312 = !DILocation(line: 347, column: 7, scope: !295)
!313 = !DILocation(line: 358, column: 14, scope: !314)
!314 = distinct !DILexicalBlock(scope: !315, file: !3, line: 358, column: 13)
!315 = distinct !DILexicalBlock(scope: !309, file: !3, line: 357, column: 9)
!316 = !DILocation(line: 358, column: 13, scope: !314)
!317 = !DILocation(line: 358, column: 20, scope: !314)
!318 = !DILocation(line: 358, column: 17, scope: !314)
!319 = !DILocation(line: 358, column: 26, scope: !314)
!320 = !DILocation(line: 359, column: 14, scope: !314)
!321 = !DILocation(line: 359, column: 13, scope: !314)
!322 = !DILocation(line: 359, column: 21, scope: !314)
!323 = !DILocation(line: 359, column: 18, scope: !314)
!324 = !DILocation(line: 359, column: 27, scope: !314)
!325 = !DILocation(line: 359, column: 31, scope: !314)
!326 = !DILocation(line: 359, column: 30, scope: !314)
!327 = !DILocation(line: 359, column: 38, scope: !314)
!328 = !DILocation(line: 359, column: 35, scope: !314)
!329 = !DILocation(line: 361, column: 28, scope: !330)
!330 = distinct !DILexicalBlock(scope: !314, file: !3, line: 360, column: 5)
!331 = !DILocation(line: 361, column: 19, scope: !330)
!332 = !DILocation(line: 361, column: 13, scope: !330)
!333 = !DILocation(line: 361, column: 26, scope: !330)
!334 = !DILocation(line: 362, column: 33, scope: !330)
!335 = !DILocation(line: 362, column: 27, scope: !330)
!336 = !DILocation(line: 362, column: 31, scope: !330)
!337 = !DILocation(line: 362, column: 20, scope: !330)
!338 = !DILocation(line: 362, column: 24, scope: !330)
!339 = !DILocation(line: 362, column: 14, scope: !330)
!340 = !DILocation(line: 362, column: 17, scope: !330)
!341 = !DILocation(line: 363, column: 18, scope: !330)
!342 = !DILocation(line: 363, column: 23, scope: !330)
!343 = !DILocation(line: 363, column: 13, scope: !330)
!344 = !DILocation(line: 364, column: 27, scope: !330)
!345 = !DILocation(line: 364, column: 31, scope: !330)
!346 = !DILocation(line: 364, column: 20, scope: !330)
!347 = !DILocation(line: 364, column: 24, scope: !330)
!348 = !DILocation(line: 364, column: 14, scope: !330)
!349 = !DILocation(line: 364, column: 17, scope: !330)
!350 = !DILocation(line: 365, column: 10, scope: !330)
!351 = !DILocation(line: 366, column: 7, scope: !315)
!352 = !DILocation(line: 355, column: 10, scope: !309)
!353 = !DILocation(line: 356, column: 10, scope: !309)
!354 = !DILocation(line: 356, column: 16, scope: !309)
!355 = !DILocation(line: 356, column: 23, scope: !309)
!356 = !DILocation(line: 347, column: 7, scope: !309)
!357 = distinct !{!357, !312, !358, !164}
!358 = !DILocation(line: 366, column: 7, scope: !295)
!359 = !DILocation(line: 368, column: 1, scope: !266)
!360 = distinct !DISubprogram(name: "pboard", scope: !3, file: !3, line: 299, type: !361, scopeLine: 300, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !107)
!361 = !DISubroutineType(types: !362)
!362 = !{null}
!363 = !DILocalVariable(name: "i", scope: !360, file: !3, line: 301, type: !9)
!364 = !DILocation(line: 301, column: 17, scope: !360)
!365 = !DILocalVariable(name: "j", scope: !360, file: !3, line: 301, type: !9)
!366 = !DILocation(line: 301, column: 20, scope: !360)
!367 = !DILocation(line: 303, column: 7, scope: !368)
!368 = distinct !DILexicalBlock(scope: !360, file: !3, line: 303, column: 7)
!369 = !DILocation(line: 304, column: 35, scope: !368)
!370 = !DILocation(line: 304, column: 7, scope: !368)
!371 = !DILocation(line: 306, column: 10, scope: !372)
!372 = distinct !DILexicalBlock(scope: !360, file: !3, line: 306, column: 4)
!373 = !DILocation(line: 306, column: 8, scope: !372)
!374 = !DILocation(line: 306, column: 15, scope: !375)
!375 = distinct !DILexicalBlock(scope: !372, file: !3, line: 306, column: 4)
!376 = !DILocation(line: 306, column: 19, scope: !375)
!377 = !DILocation(line: 306, column: 17, scope: !375)
!378 = !DILocation(line: 306, column: 4, scope: !372)
!379 = !DILocation(line: 307, column: 13, scope: !380)
!380 = distinct !DILexicalBlock(scope: !381, file: !3, line: 307, column: 7)
!381 = distinct !DILexicalBlock(scope: !375, file: !3, line: 306, column: 31)
!382 = !DILocation(line: 307, column: 11, scope: !380)
!383 = !DILocation(line: 307, column: 18, scope: !384)
!384 = distinct !DILexicalBlock(scope: !380, file: !3, line: 307, column: 7)
!385 = !DILocation(line: 307, column: 22, scope: !384)
!386 = !DILocation(line: 307, column: 20, scope: !384)
!387 = !DILocation(line: 307, column: 7, scope: !380)
!388 = !DILocation(line: 308, column: 10, scope: !389)
!389 = distinct !DILexicalBlock(scope: !384, file: !3, line: 307, column: 34)
!390 = !DILocation(line: 309, column: 13, scope: !391)
!391 = distinct !DILexicalBlock(scope: !389, file: !3, line: 309, column: 13)
!392 = !DILocation(line: 309, column: 24, scope: !391)
!393 = !DILocation(line: 309, column: 18, scope: !391)
!394 = !DILocation(line: 309, column: 15, scope: !391)
!395 = !DILocation(line: 309, column: 28, scope: !391)
!396 = !DILocation(line: 310, column: 15, scope: !391)
!397 = !DILocation(line: 311, column: 7, scope: !389)
!398 = !DILocation(line: 307, column: 29, scope: !384)
!399 = !DILocation(line: 307, column: 7, scope: !384)
!400 = distinct !{!400, !387, !401, !164}
!401 = !DILocation(line: 311, column: 7, scope: !380)
!402 = !DILocation(line: 312, column: 7, scope: !381)
!403 = !DILocation(line: 313, column: 4, scope: !381)
!404 = !DILocation(line: 306, column: 26, scope: !375)
!405 = !DILocation(line: 306, column: 4, scope: !375)
!406 = distinct !{!406, !378, !407, !164}
!407 = !DILocation(line: 313, column: 4, scope: !372)
!408 = !DILocation(line: 314, column: 11, scope: !360)
!409 = !DILocation(line: 314, column: 4, scope: !360)
!410 = !DILocation(line: 315, column: 1, scope: !360)
