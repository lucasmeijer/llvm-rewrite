; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/casts.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/casts.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/casts.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [41 x i8] c"\0ACHAR             C = '%c' (%d)\09\09(0x%x)\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [33 x i8] c"char to short   s1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [33 x i8] c"char to int     i1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [35 x i8] c"char to int64_t l1 = %ld\09\09(0x%lx)\0A\00", align 1, !dbg !14
@.str.4 = private unnamed_addr constant [34 x i8] c"\0Achar to ubyte  uc1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !19
@.str.5 = private unnamed_addr constant [33 x i8] c"char to ushort us1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !24
@.str.6 = private unnamed_addr constant [33 x i8] c"char to uint   ui1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !26
@.str.7 = private unnamed_addr constant [37 x i8] c"char to uint64_t ul1 = %lu\09\09(0x%lx)\0A\00", align 1, !dbg !28
@.str.8 = private unnamed_addr constant [35 x i8] c"\0A\0ASHORT            S = %d\09\09(0x%x)\0A\00", align 1, !dbg !33
@.str.9 = private unnamed_addr constant [34 x i8] c"short to byte    c1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !35
@.str.10 = private unnamed_addr constant [34 x i8] c"short to int     i1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !37
@.str.11 = private unnamed_addr constant [36 x i8] c"short to int64_t l1 = %ld\09\09(0x%lx)\0A\00", align 1, !dbg !39
@.str.12 = private unnamed_addr constant [35 x i8] c"\0Ashort to ubyte  uc1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !44
@.str.13 = private unnamed_addr constant [34 x i8] c"short to ushort us1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !46
@.str.14 = private unnamed_addr constant [34 x i8] c"short to uint   ui1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !48
@.str.15 = private unnamed_addr constant [38 x i8] c"short to uint64_t ul1 = %lu\09\09(0x%lx)\0A\00", align 1, !dbg !50
@.str.16 = private unnamed_addr constant [36 x i8] c"\0A\0ALONG            L = %ld\09\09(0x%lx)\0A\00", align 1, !dbg !55
@.str.17 = private unnamed_addr constant [33 x i8] c"long to byte    c1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !57
@.str.18 = private unnamed_addr constant [33 x i8] c"long to short   s1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !59
@.str.19 = private unnamed_addr constant [33 x i8] c"long to int     i1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !61
@.str.20 = private unnamed_addr constant [34 x i8] c"\0Along to ubyte  uc1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !63
@.str.21 = private unnamed_addr constant [33 x i8] c"long to ushort us1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !65
@.str.22 = private unnamed_addr constant [33 x i8] c"long to uint   ui1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !67
@.str.23 = private unnamed_addr constant [37 x i8] c"long to uint64_t ul1 = %lu\09\09(0x%lx)\0A\00", align 1, !dbg !69
@.str.24 = private unnamed_addr constant [27 x i8] c"\0A\0AFLOAT            F = %f\0A\00", align 1, !dbg !71
@.str.25 = private unnamed_addr constant [34 x i8] c"float to short   s1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !76
@.str.26 = private unnamed_addr constant [34 x i8] c"float to int     i1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !78
@.str.27 = private unnamed_addr constant [34 x i8] c"float to ushort us1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !80
@.str.28 = private unnamed_addr constant [34 x i8] c"float to uint   ui1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !82
@.str.29 = private unnamed_addr constant [38 x i8] c"float to uint64_t ul1 = %lu\09\09(0x%lx)\0A\00", align 1, !dbg !84
@.str.30 = private unnamed_addr constant [28 x i8] c"\0A\0ADOUBLE            D = %f\0A\00", align 1, !dbg !86
@.str.31 = private unnamed_addr constant [35 x i8] c"double to short   s1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !91
@.str.32 = private unnamed_addr constant [35 x i8] c"double to int     i1 = %d\09\09(0x%x)\0A\00", align 1, !dbg !93
@.str.33 = private unnamed_addr constant [37 x i8] c"double to int64_t l1 = %ld\09\09(0x%lx)\0A\00", align 1, !dbg !95
@.str.34 = private unnamed_addr constant [35 x i8] c"double to ushort us1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !97
@.str.35 = private unnamed_addr constant [35 x i8] c"double to uint   ui1 = %u\09\09(0x%x)\0A\00", align 1, !dbg !99
@.str.36 = private unnamed_addr constant [39 x i8] c"double to uint64_t ul1 = %lu\09\09(0x%lx)\0A\00", align 1, !dbg !101
@lls = internal global [6 x i64] [i64 123, i64 -1, i64 -14, i64 14, i64 -9223372036854775808, i64 0], align 16, !dbg !106
@.str.37 = private unnamed_addr constant [28 x i8] c"double <- int64_t %ld = %f\0A\00", align 1, !dbg !132
@.str.38 = private unnamed_addr constant [29 x i8] c"double <- uint64_t %lu = %f\0A\00", align 1, !dbg !134

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !149 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = alloca i8, align 1
  %9 = alloca i16, align 2
  %10 = alloca i16, align 2
  %11 = alloca i16, align 2
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca float, align 4
  %19 = alloca double, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !155, !DIExpression(), !156)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !157, !DIExpression(), !158)
    #dbg_declare(ptr %6, !159, !DIExpression(), !160)
    #dbg_declare(ptr %7, !161, !DIExpression(), !162)
    #dbg_declare(ptr %8, !163, !DIExpression(), !164)
    #dbg_declare(ptr %9, !165, !DIExpression(), !166)
    #dbg_declare(ptr %10, !167, !DIExpression(), !168)
    #dbg_declare(ptr %11, !169, !DIExpression(), !170)
    #dbg_declare(ptr %12, !171, !DIExpression(), !172)
    #dbg_declare(ptr %13, !173, !DIExpression(), !174)
    #dbg_declare(ptr %14, !175, !DIExpression(), !176)
    #dbg_declare(ptr %15, !177, !DIExpression(), !178)
    #dbg_declare(ptr %16, !179, !DIExpression(), !180)
    #dbg_declare(ptr %17, !181, !DIExpression(), !182)
    #dbg_declare(ptr %18, !183, !DIExpression(), !184)
    #dbg_declare(ptr %19, !185, !DIExpression(), !186)
  %20 = load i32, ptr %4, align 4, !dbg !187
  %21 = icmp sge i32 %20, 2, !dbg !188
  %22 = zext i1 %21 to i32, !dbg !188
  %23 = trunc i32 %22 to i8, !dbg !189
  %24 = sext i8 %23 to i32, !dbg !189
  %25 = icmp ne i32 %24, 0, !dbg !189
  br i1 %25, label %26, label %31, !dbg !189

26:                                               ; preds = %2
  %27 = load ptr, ptr %5, align 8, !dbg !190
  %28 = getelementptr inbounds ptr, ptr %27, i64 1, !dbg !190
  %29 = load ptr, ptr %28, align 8, !dbg !190
  %30 = call i32 @atoi(ptr noundef %29) #3, !dbg !191
  br label %32, !dbg !189

31:                                               ; preds = %2
  br label %32, !dbg !189

32:                                               ; preds = %31, %26
  %33 = phi i32 [ %30, %26 ], [ 100, %31 ], !dbg !189
  %34 = trunc i32 %33 to i8, !dbg !189
  store i8 %34, ptr %6, align 1, !dbg !192
  %35 = load i32, ptr %4, align 4, !dbg !193
  %36 = icmp sge i32 %35, 3, !dbg !194
  %37 = zext i1 %36 to i32, !dbg !194
  %38 = trunc i32 %37 to i16, !dbg !195
  %39 = sext i16 %38 to i32, !dbg !195
  %40 = icmp ne i32 %39, 0, !dbg !195
  br i1 %40, label %41, label %46, !dbg !195

41:                                               ; preds = %32
  %42 = load ptr, ptr %5, align 8, !dbg !196
  %43 = getelementptr inbounds ptr, ptr %42, i64 2, !dbg !196
  %44 = load ptr, ptr %43, align 8, !dbg !196
  %45 = call i32 @atoi(ptr noundef %44) #3, !dbg !197
  br label %47, !dbg !195

46:                                               ; preds = %32
  br label %47, !dbg !195

47:                                               ; preds = %46, %41
  %48 = phi i32 [ %45, %41 ], [ -769, %46 ], !dbg !195
  %49 = trunc i32 %48 to i16, !dbg !195
  store i16 %49, ptr %9, align 2, !dbg !198
  %50 = load i32, ptr %4, align 4, !dbg !199
  %51 = icmp sge i32 %50, 4, !dbg !200
  %52 = zext i1 %51 to i32, !dbg !200
  %53 = sext i32 %52 to i64, !dbg !201
  %54 = icmp ne i64 %53, 0, !dbg !201
  br i1 %54, label %55, label %61, !dbg !201

55:                                               ; preds = %47
  %56 = load ptr, ptr %5, align 8, !dbg !202
  %57 = getelementptr inbounds ptr, ptr %56, i64 3, !dbg !202
  %58 = load ptr, ptr %57, align 8, !dbg !202
  %59 = call i32 @atoi(ptr noundef %58) #3, !dbg !203
  %60 = sext i32 %59 to i64, !dbg !203
  br label %62, !dbg !201

61:                                               ; preds = %47
  br label %62, !dbg !201

62:                                               ; preds = %61, %55
  %63 = phi i64 [ %60, %55 ], [ 179923220407203, %61 ], !dbg !201
  store i64 %63, ptr %15, align 8, !dbg !204
  %64 = load i8, ptr %6, align 1, !dbg !205
  store i8 %64, ptr %8, align 1, !dbg !206
  %65 = load i8, ptr %6, align 1, !dbg !207
  %66 = sext i8 %65 to i16, !dbg !208
  store i16 %66, ptr %11, align 2, !dbg !209
  %67 = load i8, ptr %6, align 1, !dbg !210
  %68 = sext i8 %67 to i32, !dbg !211
  store i32 %68, ptr %14, align 4, !dbg !212
  %69 = load i8, ptr %6, align 1, !dbg !213
  %70 = sext i8 %69 to i64, !dbg !214
  store i64 %70, ptr %17, align 8, !dbg !215
  %71 = load i8, ptr %6, align 1, !dbg !216
  %72 = sext i8 %71 to i16, !dbg !217
  store i16 %72, ptr %10, align 2, !dbg !218
  %73 = load i8, ptr %6, align 1, !dbg !219
  %74 = sext i8 %73 to i32, !dbg !220
  store i32 %74, ptr %12, align 4, !dbg !221
  %75 = load i8, ptr %6, align 1, !dbg !222
  %76 = sext i8 %75 to i64, !dbg !223
  store i64 %76, ptr %16, align 8, !dbg !224
  %77 = load i8, ptr %6, align 1, !dbg !225
  %78 = sext i8 %77 to i32, !dbg !225
  %79 = load i8, ptr %6, align 1, !dbg !226
  %80 = sext i8 %79 to i32, !dbg !226
  %81 = load i8, ptr %6, align 1, !dbg !227
  %82 = sext i8 %81 to i32, !dbg !227
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %78, i32 noundef %80, i32 noundef %82), !dbg !228
  %84 = load i16, ptr %10, align 2, !dbg !229
  %85 = sext i16 %84 to i32, !dbg !229
  %86 = load i16, ptr %10, align 2, !dbg !230
  %87 = sext i16 %86 to i32, !dbg !230
  %88 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %85, i32 noundef %87), !dbg !231
  %89 = load i32, ptr %12, align 4, !dbg !232
  %90 = load i32, ptr %12, align 4, !dbg !233
  %91 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %89, i32 noundef %90), !dbg !234
  %92 = load i64, ptr %16, align 8, !dbg !235
  %93 = load i64, ptr %16, align 8, !dbg !236
  %94 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %92, i64 noundef %93), !dbg !237
  %95 = load i8, ptr %8, align 1, !dbg !238
  %96 = zext i8 %95 to i32, !dbg !238
  %97 = load i8, ptr %8, align 1, !dbg !239
  %98 = zext i8 %97 to i32, !dbg !239
  %99 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %96, i32 noundef %98), !dbg !240
  %100 = load i16, ptr %11, align 2, !dbg !241
  %101 = zext i16 %100 to i32, !dbg !241
  %102 = load i16, ptr %11, align 2, !dbg !242
  %103 = zext i16 %102 to i32, !dbg !242
  %104 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %101, i32 noundef %103), !dbg !243
  %105 = load i32, ptr %14, align 4, !dbg !244
  %106 = load i32, ptr %14, align 4, !dbg !245
  %107 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %105, i32 noundef %106), !dbg !246
  %108 = load i64, ptr %17, align 8, !dbg !247
  %109 = load i64, ptr %17, align 8, !dbg !248
  %110 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i64 noundef %108, i64 noundef %109), !dbg !249
  %111 = load i16, ptr %9, align 2, !dbg !250
  %112 = trunc i16 %111 to i8, !dbg !251
  store i8 %112, ptr %8, align 1, !dbg !252
  %113 = load i16, ptr %9, align 2, !dbg !253
  store i16 %113, ptr %11, align 2, !dbg !254
  %114 = load i16, ptr %9, align 2, !dbg !255
  %115 = sext i16 %114 to i32, !dbg !256
  store i32 %115, ptr %14, align 4, !dbg !257
  %116 = load i16, ptr %9, align 2, !dbg !258
  %117 = sext i16 %116 to i64, !dbg !259
  store i64 %117, ptr %17, align 8, !dbg !260
  %118 = load i16, ptr %9, align 2, !dbg !261
  %119 = trunc i16 %118 to i8, !dbg !262
  store i8 %119, ptr %7, align 1, !dbg !263
  %120 = load i16, ptr %9, align 2, !dbg !264
  %121 = sext i16 %120 to i32, !dbg !265
  store i32 %121, ptr %12, align 4, !dbg !266
  %122 = load i16, ptr %9, align 2, !dbg !267
  %123 = sext i16 %122 to i64, !dbg !268
  store i64 %123, ptr %16, align 8, !dbg !269
  %124 = load i16, ptr %9, align 2, !dbg !270
  %125 = sext i16 %124 to i32, !dbg !270
  %126 = load i16, ptr %9, align 2, !dbg !271
  %127 = sext i16 %126 to i32, !dbg !271
  %128 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %125, i32 noundef %127), !dbg !272
  %129 = load i8, ptr %7, align 1, !dbg !273
  %130 = sext i8 %129 to i32, !dbg !273
  %131 = load i8, ptr %7, align 1, !dbg !274
  %132 = sext i8 %131 to i32, !dbg !274
  %133 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %130, i32 noundef %132), !dbg !275
  %134 = load i32, ptr %12, align 4, !dbg !276
  %135 = load i32, ptr %12, align 4, !dbg !277
  %136 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %134, i32 noundef %135), !dbg !278
  %137 = load i64, ptr %16, align 8, !dbg !279
  %138 = load i64, ptr %16, align 8, !dbg !280
  %139 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, i64 noundef %137, i64 noundef %138), !dbg !281
  %140 = load i8, ptr %8, align 1, !dbg !282
  %141 = zext i8 %140 to i32, !dbg !282
  %142 = load i8, ptr %8, align 1, !dbg !283
  %143 = zext i8 %142 to i32, !dbg !283
  %144 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %141, i32 noundef %143), !dbg !284
  %145 = load i16, ptr %11, align 2, !dbg !285
  %146 = zext i16 %145 to i32, !dbg !285
  %147 = load i16, ptr %11, align 2, !dbg !286
  %148 = zext i16 %147 to i32, !dbg !286
  %149 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %146, i32 noundef %148), !dbg !287
  %150 = load i32, ptr %14, align 4, !dbg !288
  %151 = load i32, ptr %14, align 4, !dbg !289
  %152 = call i32 (ptr, ...) @printf(ptr noundef @.str.14, i32 noundef %150, i32 noundef %151), !dbg !290
  %153 = load i64, ptr %17, align 8, !dbg !291
  %154 = load i64, ptr %17, align 8, !dbg !292
  %155 = call i32 (ptr, ...) @printf(ptr noundef @.str.15, i64 noundef %153, i64 noundef %154), !dbg !293
  %156 = load i64, ptr %15, align 8, !dbg !294
  %157 = trunc i64 %156 to i8, !dbg !295
  store i8 %157, ptr %8, align 1, !dbg !296
  %158 = load i64, ptr %15, align 8, !dbg !297
  %159 = trunc i64 %158 to i8, !dbg !298
  store i8 %159, ptr %7, align 1, !dbg !299
  %160 = load i64, ptr %15, align 8, !dbg !300
  %161 = trunc i64 %160 to i16, !dbg !301
  store i16 %161, ptr %10, align 2, !dbg !302
  %162 = load i64, ptr %15, align 8, !dbg !303
  %163 = trunc i64 %162 to i16, !dbg !304
  store i16 %163, ptr %11, align 2, !dbg !305
  %164 = load i64, ptr %15, align 8, !dbg !306
  %165 = trunc i64 %164 to i32, !dbg !307
  store i32 %165, ptr %12, align 4, !dbg !308
  %166 = load i64, ptr %15, align 8, !dbg !309
  %167 = trunc i64 %166 to i32, !dbg !310
  store i32 %167, ptr %14, align 4, !dbg !311
  %168 = load i64, ptr %15, align 8, !dbg !312
  store i64 %168, ptr %17, align 8, !dbg !313
  %169 = load i64, ptr %15, align 8, !dbg !314
  %170 = load i64, ptr %15, align 8, !dbg !315
  %171 = call i32 (ptr, ...) @printf(ptr noundef @.str.16, i64 noundef %169, i64 noundef %170), !dbg !316
  %172 = load i8, ptr %7, align 1, !dbg !317
  %173 = sext i8 %172 to i32, !dbg !317
  %174 = load i8, ptr %7, align 1, !dbg !318
  %175 = sext i8 %174 to i32, !dbg !318
  %176 = call i32 (ptr, ...) @printf(ptr noundef @.str.17, i32 noundef %173, i32 noundef %175), !dbg !319
  %177 = load i16, ptr %10, align 2, !dbg !320
  %178 = sext i16 %177 to i32, !dbg !320
  %179 = load i16, ptr %10, align 2, !dbg !321
  %180 = sext i16 %179 to i32, !dbg !321
  %181 = call i32 (ptr, ...) @printf(ptr noundef @.str.18, i32 noundef %178, i32 noundef %180), !dbg !322
  %182 = load i32, ptr %12, align 4, !dbg !323
  %183 = load i32, ptr %12, align 4, !dbg !324
  %184 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %182, i32 noundef %183), !dbg !325
  %185 = load i8, ptr %8, align 1, !dbg !326
  %186 = zext i8 %185 to i32, !dbg !326
  %187 = load i8, ptr %8, align 1, !dbg !327
  %188 = zext i8 %187 to i32, !dbg !327
  %189 = call i32 (ptr, ...) @printf(ptr noundef @.str.20, i32 noundef %186, i32 noundef %188), !dbg !328
  %190 = load i16, ptr %11, align 2, !dbg !329
  %191 = zext i16 %190 to i32, !dbg !329
  %192 = load i16, ptr %11, align 2, !dbg !330
  %193 = zext i16 %192 to i32, !dbg !330
  %194 = call i32 (ptr, ...) @printf(ptr noundef @.str.21, i32 noundef %191, i32 noundef %193), !dbg !331
  %195 = load i32, ptr %14, align 4, !dbg !332
  %196 = load i32, ptr %14, align 4, !dbg !333
  %197 = call i32 (ptr, ...) @printf(ptr noundef @.str.22, i32 noundef %195, i32 noundef %196), !dbg !334
  %198 = load i64, ptr %17, align 8, !dbg !335
  %199 = load i64, ptr %17, align 8, !dbg !336
  %200 = call i32 (ptr, ...) @printf(ptr noundef @.str.23, i64 noundef %198, i64 noundef %199), !dbg !337
  %201 = load i32, ptr %4, align 4, !dbg !338
  %202 = icmp sge i32 %201, 4, !dbg !339
  %203 = zext i1 %202 to i32, !dbg !339
  %204 = sitofp i32 %203 to float, !dbg !340
  %205 = fcmp une float %204, 0.000000e+00, !dbg !340
  br i1 %205, label %206, label %211, !dbg !340

206:                                              ; preds = %62
  %207 = load ptr, ptr %5, align 8, !dbg !341
  %208 = getelementptr inbounds ptr, ptr %207, i64 3, !dbg !341
  %209 = load ptr, ptr %208, align 8, !dbg !341
  %210 = call double @atof(ptr noundef %209) #3, !dbg !342
  br label %212, !dbg !340

211:                                              ; preds = %62
  br label %212, !dbg !340

212:                                              ; preds = %211, %206
  %213 = phi double [ %210, %206 ], [ 1.000000e+00, %211 ], !dbg !340
  %214 = fptrunc double %213 to float, !dbg !340
  store float %214, ptr %18, align 4, !dbg !343
  %215 = load i32, ptr %4, align 4, !dbg !344
  %216 = icmp sge i32 %215, 5, !dbg !345
  br i1 %216, label %217, label %222, !dbg !346

217:                                              ; preds = %212
  %218 = load ptr, ptr %5, align 8, !dbg !347
  %219 = getelementptr inbounds ptr, ptr %218, i64 4, !dbg !347
  %220 = load ptr, ptr %219, align 8, !dbg !347
  %221 = call double @atof(ptr noundef %220) #3, !dbg !348
  br label %223, !dbg !346

222:                                              ; preds = %212
  br label %223, !dbg !346

223:                                              ; preds = %222, %217
  %224 = phi double [ %221, %217 ], [ 2.000000e+00, %222 ], !dbg !346
  store double %224, ptr %19, align 8, !dbg !349
  %225 = load float, ptr %18, align 4, !dbg !350
  %226 = fptoui float %225 to i16, !dbg !351
  store i16 %226, ptr %11, align 2, !dbg !352
  %227 = load float, ptr %18, align 4, !dbg !353
  %228 = fptoui float %227 to i32, !dbg !354
  store i32 %228, ptr %14, align 4, !dbg !355
  %229 = load float, ptr %18, align 4, !dbg !356
  %230 = fptoui float %229 to i64, !dbg !357
  store i64 %230, ptr %17, align 8, !dbg !358
  %231 = load float, ptr %18, align 4, !dbg !359
  %232 = fptosi float %231 to i16, !dbg !360
  store i16 %232, ptr %10, align 2, !dbg !361
  %233 = load float, ptr %18, align 4, !dbg !362
  %234 = fptosi float %233 to i32, !dbg !363
  store i32 %234, ptr %12, align 4, !dbg !364
  %235 = load float, ptr %18, align 4, !dbg !365
  %236 = fptosi float %235 to i64, !dbg !366
  store i64 %236, ptr %16, align 8, !dbg !367
  %237 = load float, ptr %18, align 4, !dbg !368
  %238 = fpext float %237 to double, !dbg !368
  %239 = call i32 (ptr, ...) @printf(ptr noundef @.str.24, double noundef %238), !dbg !369
  %240 = load i16, ptr %10, align 2, !dbg !370
  %241 = sext i16 %240 to i32, !dbg !370
  %242 = load i16, ptr %10, align 2, !dbg !371
  %243 = sext i16 %242 to i32, !dbg !371
  %244 = call i32 (ptr, ...) @printf(ptr noundef @.str.25, i32 noundef %241, i32 noundef %243), !dbg !372
  %245 = load i32, ptr %12, align 4, !dbg !373
  %246 = load i32, ptr %12, align 4, !dbg !374
  %247 = call i32 (ptr, ...) @printf(ptr noundef @.str.26, i32 noundef %245, i32 noundef %246), !dbg !375
  %248 = load i16, ptr %11, align 2, !dbg !376
  %249 = zext i16 %248 to i32, !dbg !376
  %250 = load i16, ptr %11, align 2, !dbg !377
  %251 = zext i16 %250 to i32, !dbg !377
  %252 = call i32 (ptr, ...) @printf(ptr noundef @.str.27, i32 noundef %249, i32 noundef %251), !dbg !378
  %253 = load i32, ptr %14, align 4, !dbg !379
  %254 = load i32, ptr %14, align 4, !dbg !380
  %255 = call i32 (ptr, ...) @printf(ptr noundef @.str.28, i32 noundef %253, i32 noundef %254), !dbg !381
  %256 = load i64, ptr %17, align 8, !dbg !382
  %257 = load i64, ptr %17, align 8, !dbg !383
  %258 = call i32 (ptr, ...) @printf(ptr noundef @.str.29, i64 noundef %256, i64 noundef %257), !dbg !384
  %259 = load double, ptr %19, align 8, !dbg !385
  %260 = fptoui double %259 to i16, !dbg !386
  store i16 %260, ptr %11, align 2, !dbg !387
  %261 = load double, ptr %19, align 8, !dbg !388
  %262 = fptoui double %261 to i32, !dbg !389
  store i32 %262, ptr %14, align 4, !dbg !390
  %263 = load double, ptr %19, align 8, !dbg !391
  %264 = fptoui double %263 to i64, !dbg !392
  store i64 %264, ptr %17, align 8, !dbg !393
  %265 = load double, ptr %19, align 8, !dbg !394
  %266 = fptosi double %265 to i16, !dbg !395
  store i16 %266, ptr %10, align 2, !dbg !396
  %267 = load double, ptr %19, align 8, !dbg !397
  %268 = fptosi double %267 to i32, !dbg !398
  store i32 %268, ptr %12, align 4, !dbg !399
  %269 = load double, ptr %19, align 8, !dbg !400
  %270 = fptosi double %269 to i64, !dbg !401
  store i64 %270, ptr %16, align 8, !dbg !402
  %271 = load double, ptr %19, align 8, !dbg !403
  %272 = call i32 (ptr, ...) @printf(ptr noundef @.str.30, double noundef %271), !dbg !404
  %273 = load i16, ptr %10, align 2, !dbg !405
  %274 = sext i16 %273 to i32, !dbg !405
  %275 = load i16, ptr %10, align 2, !dbg !406
  %276 = sext i16 %275 to i32, !dbg !406
  %277 = call i32 (ptr, ...) @printf(ptr noundef @.str.31, i32 noundef %274, i32 noundef %276), !dbg !407
  %278 = load i32, ptr %12, align 4, !dbg !408
  %279 = load i32, ptr %12, align 4, !dbg !409
  %280 = call i32 (ptr, ...) @printf(ptr noundef @.str.32, i32 noundef %278, i32 noundef %279), !dbg !410
  %281 = load i64, ptr %16, align 8, !dbg !411
  %282 = load i64, ptr %16, align 8, !dbg !412
  %283 = call i32 (ptr, ...) @printf(ptr noundef @.str.33, i64 noundef %281, i64 noundef %282), !dbg !413
  %284 = load i16, ptr %11, align 2, !dbg !414
  %285 = zext i16 %284 to i32, !dbg !414
  %286 = load i16, ptr %11, align 2, !dbg !415
  %287 = zext i16 %286 to i32, !dbg !415
  %288 = call i32 (ptr, ...) @printf(ptr noundef @.str.34, i32 noundef %285, i32 noundef %287), !dbg !416
  %289 = load i32, ptr %14, align 4, !dbg !417
  %290 = load i32, ptr %14, align 4, !dbg !418
  %291 = call i32 (ptr, ...) @printf(ptr noundef @.str.35, i32 noundef %289, i32 noundef %290), !dbg !419
  %292 = load i64, ptr %17, align 8, !dbg !420
  %293 = load i64, ptr %17, align 8, !dbg !421
  %294 = call i32 (ptr, ...) @printf(ptr noundef @.str.36, i64 noundef %292, i64 noundef %293), !dbg !422
  store i32 0, ptr %13, align 4, !dbg !423
  br label %295, !dbg !425

295:                                              ; preds = %322, %223
  %296 = load i32, ptr %13, align 4, !dbg !426
  %297 = sext i32 %296 to i64, !dbg !428
  %298 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %297, !dbg !428
  %299 = load i64, ptr %298, align 8, !dbg !428
  %300 = icmp ne i64 %299, 0, !dbg !429
  br i1 %300, label %301, label %325, !dbg !429

301:                                              ; preds = %295
  %302 = load i32, ptr %13, align 4, !dbg !430
  %303 = sext i32 %302 to i64, !dbg !432
  %304 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %303, !dbg !432
  %305 = load i64, ptr %304, align 8, !dbg !432
  %306 = load i32, ptr %13, align 4, !dbg !433
  %307 = sext i32 %306 to i64, !dbg !434
  %308 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %307, !dbg !434
  %309 = load i64, ptr %308, align 8, !dbg !434
  %310 = sitofp i64 %309 to double, !dbg !435
  %311 = call i32 (ptr, ...) @printf(ptr noundef @.str.37, i64 noundef %305, double noundef %310), !dbg !436
  %312 = load i32, ptr %13, align 4, !dbg !437
  %313 = sext i32 %312 to i64, !dbg !438
  %314 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %313, !dbg !438
  %315 = load i64, ptr %314, align 8, !dbg !438
  %316 = load i32, ptr %13, align 4, !dbg !439
  %317 = sext i32 %316 to i64, !dbg !440
  %318 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %317, !dbg !440
  %319 = load i64, ptr %318, align 8, !dbg !440
  %320 = uitofp i64 %319 to double, !dbg !441
  %321 = call i32 (ptr, ...) @printf(ptr noundef @.str.38, i64 noundef %315, double noundef %320), !dbg !442
  br label %322, !dbg !443

322:                                              ; preds = %301
  %323 = load i32, ptr %13, align 4, !dbg !444
  %324 = add nsw i32 %323, 1, !dbg !444
  store i32 %324, ptr %13, align 4, !dbg !444
  br label %295, !dbg !445, !llvm.loop !446

325:                                              ; preds = %295
  ret i32 0, !dbg !449
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind willreturn memory(read)
declare double @atof(ptr noundef) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!108}
!llvm.module.flags = !{!142, !143, !144, !145, !146, !147}
!llvm.ident = !{!148}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 51, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/casts.c", directory: ".", checksumkind: CSK_MD5, checksum: "372115a692a814f61f3b82550d8073b2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 328, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 41)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 52, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 264, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 33)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 53, type: !9, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 54, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 280, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 35)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 56, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 272, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 34)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 57, type: !9, isLocal: true, isDefinition: true)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !2, line: 58, type: !9, isLocal: true, isDefinition: true)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !2, line: 59, type: !30, isLocal: true, isDefinition: true)
!30 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 296, elements: !31)
!31 = !{!32}
!32 = !DISubrange(count: 37)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(scope: null, file: !2, line: 70, type: !16, isLocal: true, isDefinition: true)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(scope: null, file: !2, line: 71, type: !21, isLocal: true, isDefinition: true)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(scope: null, file: !2, line: 72, type: !21, isLocal: true, isDefinition: true)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !2, line: 73, type: !41, isLocal: true, isDefinition: true)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 288, elements: !42)
!42 = !{!43}
!43 = !DISubrange(count: 36)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(scope: null, file: !2, line: 75, type: !16, isLocal: true, isDefinition: true)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(scope: null, file: !2, line: 76, type: !21, isLocal: true, isDefinition: true)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(scope: null, file: !2, line: 77, type: !21, isLocal: true, isDefinition: true)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(scope: null, file: !2, line: 78, type: !52, isLocal: true, isDefinition: true)
!52 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 304, elements: !53)
!53 = !{!54}
!54 = !DISubrange(count: 38)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(scope: null, file: !2, line: 88, type: !41, isLocal: true, isDefinition: true)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(scope: null, file: !2, line: 89, type: !9, isLocal: true, isDefinition: true)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(scope: null, file: !2, line: 90, type: !9, isLocal: true, isDefinition: true)
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(scope: null, file: !2, line: 91, type: !9, isLocal: true, isDefinition: true)
!63 = !DIGlobalVariableExpression(var: !64, expr: !DIExpression())
!64 = distinct !DIGlobalVariable(scope: null, file: !2, line: 93, type: !21, isLocal: true, isDefinition: true)
!65 = !DIGlobalVariableExpression(var: !66, expr: !DIExpression())
!66 = distinct !DIGlobalVariable(scope: null, file: !2, line: 94, type: !9, isLocal: true, isDefinition: true)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(scope: null, file: !2, line: 95, type: !9, isLocal: true, isDefinition: true)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(scope: null, file: !2, line: 96, type: !30, isLocal: true, isDefinition: true)
!71 = !DIGlobalVariableExpression(var: !72, expr: !DIExpression())
!72 = distinct !DIGlobalVariable(scope: null, file: !2, line: 110, type: !73, isLocal: true, isDefinition: true)
!73 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 216, elements: !74)
!74 = !{!75}
!75 = !DISubrange(count: 27)
!76 = !DIGlobalVariableExpression(var: !77, expr: !DIExpression())
!77 = distinct !DIGlobalVariable(scope: null, file: !2, line: 111, type: !21, isLocal: true, isDefinition: true)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(scope: null, file: !2, line: 112, type: !21, isLocal: true, isDefinition: true)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(scope: null, file: !2, line: 114, type: !21, isLocal: true, isDefinition: true)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(scope: null, file: !2, line: 115, type: !21, isLocal: true, isDefinition: true)
!84 = !DIGlobalVariableExpression(var: !85, expr: !DIExpression())
!85 = distinct !DIGlobalVariable(scope: null, file: !2, line: 116, type: !52, isLocal: true, isDefinition: true)
!86 = !DIGlobalVariableExpression(var: !87, expr: !DIExpression())
!87 = distinct !DIGlobalVariable(scope: null, file: !2, line: 126, type: !88, isLocal: true, isDefinition: true)
!88 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !89)
!89 = !{!90}
!90 = !DISubrange(count: 28)
!91 = !DIGlobalVariableExpression(var: !92, expr: !DIExpression())
!92 = distinct !DIGlobalVariable(scope: null, file: !2, line: 127, type: !16, isLocal: true, isDefinition: true)
!93 = !DIGlobalVariableExpression(var: !94, expr: !DIExpression())
!94 = distinct !DIGlobalVariable(scope: null, file: !2, line: 128, type: !16, isLocal: true, isDefinition: true)
!95 = !DIGlobalVariableExpression(var: !96, expr: !DIExpression())
!96 = distinct !DIGlobalVariable(scope: null, file: !2, line: 129, type: !30, isLocal: true, isDefinition: true)
!97 = !DIGlobalVariableExpression(var: !98, expr: !DIExpression())
!98 = distinct !DIGlobalVariable(scope: null, file: !2, line: 131, type: !16, isLocal: true, isDefinition: true)
!99 = !DIGlobalVariableExpression(var: !100, expr: !DIExpression())
!100 = distinct !DIGlobalVariable(scope: null, file: !2, line: 132, type: !16, isLocal: true, isDefinition: true)
!101 = !DIGlobalVariableExpression(var: !102, expr: !DIExpression())
!102 = distinct !DIGlobalVariable(scope: null, file: !2, line: 133, type: !103, isLocal: true, isDefinition: true)
!103 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 312, elements: !104)
!104 = !{!105}
!105 = !DISubrange(count: 39)
!106 = !DIGlobalVariableExpression(var: !107, expr: !DIExpression())
!107 = distinct !DIGlobalVariable(name: "lls", scope: !108, file: !2, line: 14, type: !139, isLocal: true, isDefinition: true)
!108 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !109, globals: !131, splitDebugInlining: false, nameTableKind: None)
!109 = !{!4, !110, !111, !116, !120, !121, !122, !125, !126, !119, !129, !130}
!110 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!111 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !112, line: 27, baseType: !113)
!112 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!113 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !114, line: 44, baseType: !115)
!114 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!115 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!116 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint8_t", file: !117, line: 24, baseType: !118)
!117 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!118 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint8_t", file: !114, line: 38, baseType: !119)
!119 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!120 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!121 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!122 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !117, line: 27, baseType: !123)
!123 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !114, line: 45, baseType: !124)
!124 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!125 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!126 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8_t", file: !112, line: 24, baseType: !127)
!127 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int8_t", file: !114, line: 37, baseType: !128)
!128 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!129 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!130 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!131 = !{!0, !7, !12, !14, !19, !24, !26, !28, !33, !35, !37, !39, !44, !46, !48, !50, !55, !57, !59, !61, !63, !65, !67, !69, !71, !76, !78, !80, !82, !84, !86, !91, !93, !95, !97, !99, !101, !132, !134, !106}
!132 = !DIGlobalVariableExpression(var: !133, expr: !DIExpression())
!133 = distinct !DIGlobalVariable(scope: null, file: !2, line: 136, type: !88, isLocal: true, isDefinition: true)
!134 = !DIGlobalVariableExpression(var: !135, expr: !DIExpression())
!135 = distinct !DIGlobalVariable(scope: null, file: !2, line: 137, type: !136, isLocal: true, isDefinition: true)
!136 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !137)
!137 = !{!138}
!138 = !DISubrange(count: 29)
!139 = !DICompositeType(tag: DW_TAG_array_type, baseType: !111, size: 384, elements: !140)
!140 = !{!141}
!141 = !DISubrange(count: 6)
!142 = !{i32 7, !"Dwarf Version", i32 5}
!143 = !{i32 2, !"Debug Info Version", i32 3}
!144 = !{i32 8, !"PIC Level", i32 2}
!145 = !{i32 7, !"PIE Level", i32 2}
!146 = !{i32 7, !"uwtable", i32 2}
!147 = !{i32 7, !"frame-pointer", i32 2}
!148 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!149 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !150, scopeLine: 20, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !108, retainedNodes: !154)
!150 = !DISubroutineType(types: !151)
!151 = !{!125, !125, !152}
!152 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !153, size: 64)
!153 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!154 = !{}
!155 = !DILocalVariable(name: "argc", arg: 1, scope: !149, file: !2, line: 19, type: !125)
!156 = !DILocation(line: 19, column: 10, scope: !149)
!157 = !DILocalVariable(name: "argv", arg: 2, scope: !149, file: !2, line: 19, type: !152)
!158 = !DILocation(line: 19, column: 23, scope: !149)
!159 = !DILocalVariable(name: "C", scope: !149, file: !2, line: 21, type: !126)
!160 = !DILocation(line: 21, column: 17, scope: !149)
!161 = !DILocalVariable(name: "c1", scope: !149, file: !2, line: 21, type: !126)
!162 = !DILocation(line: 21, column: 20, scope: !149)
!163 = !DILocalVariable(name: "uc1", scope: !149, file: !2, line: 22, type: !116)
!164 = !DILocation(line: 22, column: 17, scope: !149)
!165 = !DILocalVariable(name: "S", scope: !149, file: !2, line: 24, type: !110)
!166 = !DILocation(line: 24, column: 17, scope: !149)
!167 = !DILocalVariable(name: "s1", scope: !149, file: !2, line: 24, type: !110)
!168 = !DILocation(line: 24, column: 20, scope: !149)
!169 = !DILocalVariable(name: "us1", scope: !149, file: !2, line: 25, type: !120)
!170 = !DILocation(line: 25, column: 18, scope: !149)
!171 = !DILocalVariable(name: "i1", scope: !149, file: !2, line: 27, type: !125)
!172 = !DILocation(line: 27, column: 17, scope: !149)
!173 = !DILocalVariable(name: "i", scope: !149, file: !2, line: 27, type: !125)
!174 = !DILocation(line: 27, column: 21, scope: !149)
!175 = !DILocalVariable(name: "ui1", scope: !149, file: !2, line: 28, type: !121)
!176 = !DILocation(line: 28, column: 17, scope: !149)
!177 = !DILocalVariable(name: "L", scope: !149, file: !2, line: 30, type: !111)
!178 = !DILocation(line: 30, column: 17, scope: !149)
!179 = !DILocalVariable(name: "l1", scope: !149, file: !2, line: 30, type: !111)
!180 = !DILocation(line: 30, column: 20, scope: !149)
!181 = !DILocalVariable(name: "ul1", scope: !149, file: !2, line: 31, type: !122)
!182 = !DILocation(line: 31, column: 17, scope: !149)
!183 = !DILocalVariable(name: "F", scope: !149, file: !2, line: 33, type: !129)
!184 = !DILocation(line: 33, column: 17, scope: !149)
!185 = !DILocalVariable(name: "D", scope: !149, file: !2, line: 34, type: !130)
!186 = !DILocation(line: 34, column: 17, scope: !149)
!187 = !DILocation(line: 37, column: 16, scope: !149)
!188 = !DILocation(line: 37, column: 21, scope: !149)
!189 = !DILocation(line: 37, column: 7, scope: !149)
!190 = !DILocation(line: 37, column: 33, scope: !149)
!191 = !DILocation(line: 37, column: 28, scope: !149)
!192 = !DILocation(line: 37, column: 5, scope: !149)
!193 = !DILocation(line: 38, column: 16, scope: !149)
!194 = !DILocation(line: 38, column: 21, scope: !149)
!195 = !DILocation(line: 38, column: 7, scope: !149)
!196 = !DILocation(line: 38, column: 33, scope: !149)
!197 = !DILocation(line: 38, column: 28, scope: !149)
!198 = !DILocation(line: 38, column: 5, scope: !149)
!199 = !DILocation(line: 39, column: 18, scope: !149)
!200 = !DILocation(line: 39, column: 23, scope: !149)
!201 = !DILocation(line: 39, column: 7, scope: !149)
!202 = !DILocation(line: 39, column: 35, scope: !149)
!203 = !DILocation(line: 39, column: 30, scope: !149)
!204 = !DILocation(line: 39, column: 5, scope: !149)
!205 = !DILocation(line: 42, column: 19, scope: !149)
!206 = !DILocation(line: 42, column: 7, scope: !149)
!207 = !DILocation(line: 43, column: 26, scope: !149)
!208 = !DILocation(line: 43, column: 9, scope: !149)
!209 = !DILocation(line: 43, column: 7, scope: !149)
!210 = !DILocation(line: 44, column: 24, scope: !149)
!211 = !DILocation(line: 44, column: 9, scope: !149)
!212 = !DILocation(line: 44, column: 7, scope: !149)
!213 = !DILocation(line: 45, column: 20, scope: !149)
!214 = !DILocation(line: 45, column: 9, scope: !149)
!215 = !DILocation(line: 45, column: 7, scope: !149)
!216 = !DILocation(line: 47, column: 17, scope: !149)
!217 = !DILocation(line: 47, column: 9, scope: !149)
!218 = !DILocation(line: 47, column: 7, scope: !149)
!219 = !DILocation(line: 48, column: 15, scope: !149)
!220 = !DILocation(line: 48, column: 9, scope: !149)
!221 = !DILocation(line: 48, column: 7, scope: !149)
!222 = !DILocation(line: 49, column: 19, scope: !149)
!223 = !DILocation(line: 49, column: 9, scope: !149)
!224 = !DILocation(line: 49, column: 7, scope: !149)
!225 = !DILocation(line: 51, column: 58, scope: !149)
!226 = !DILocation(line: 51, column: 61, scope: !149)
!227 = !DILocation(line: 51, column: 64, scope: !149)
!228 = !DILocation(line: 51, column: 3, scope: !149)
!229 = !DILocation(line: 52, column: 49, scope: !149)
!230 = !DILocation(line: 52, column: 53, scope: !149)
!231 = !DILocation(line: 52, column: 3, scope: !149)
!232 = !DILocation(line: 53, column: 49, scope: !149)
!233 = !DILocation(line: 53, column: 53, scope: !149)
!234 = !DILocation(line: 53, column: 3, scope: !149)
!235 = !DILocation(line: 54, column: 63, scope: !149)
!236 = !DILocation(line: 54, column: 67, scope: !149)
!237 = !DILocation(line: 54, column: 3, scope: !149)
!238 = !DILocation(line: 56, column: 51, scope: !149)
!239 = !DILocation(line: 56, column: 56, scope: !149)
!240 = !DILocation(line: 56, column: 3, scope: !149)
!241 = !DILocation(line: 57, column: 49, scope: !149)
!242 = !DILocation(line: 57, column: 54, scope: !149)
!243 = !DILocation(line: 57, column: 3, scope: !149)
!244 = !DILocation(line: 58, column: 49, scope: !149)
!245 = !DILocation(line: 58, column: 54, scope: !149)
!246 = !DILocation(line: 58, column: 3, scope: !149)
!247 = !DILocation(line: 59, column: 65, scope: !149)
!248 = !DILocation(line: 59, column: 70, scope: !149)
!249 = !DILocation(line: 59, column: 3, scope: !149)
!250 = !DILocation(line: 61, column: 19, scope: !149)
!251 = !DILocation(line: 61, column: 9, scope: !149)
!252 = !DILocation(line: 61, column: 7, scope: !149)
!253 = !DILocation(line: 62, column: 26, scope: !149)
!254 = !DILocation(line: 62, column: 7, scope: !149)
!255 = !DILocation(line: 63, column: 24, scope: !149)
!256 = !DILocation(line: 63, column: 9, scope: !149)
!257 = !DILocation(line: 63, column: 7, scope: !149)
!258 = !DILocation(line: 64, column: 20, scope: !149)
!259 = !DILocation(line: 64, column: 9, scope: !149)
!260 = !DILocation(line: 64, column: 7, scope: !149)
!261 = !DILocation(line: 66, column: 18, scope: !149)
!262 = !DILocation(line: 66, column: 9, scope: !149)
!263 = !DILocation(line: 66, column: 7, scope: !149)
!264 = !DILocation(line: 67, column: 15, scope: !149)
!265 = !DILocation(line: 67, column: 9, scope: !149)
!266 = !DILocation(line: 67, column: 7, scope: !149)
!267 = !DILocation(line: 68, column: 19, scope: !149)
!268 = !DILocation(line: 68, column: 9, scope: !149)
!269 = !DILocation(line: 68, column: 7, scope: !149)
!270 = !DILocation(line: 70, column: 53, scope: !149)
!271 = !DILocation(line: 70, column: 56, scope: !149)
!272 = !DILocation(line: 70, column: 3, scope: !149)
!273 = !DILocation(line: 71, column: 50, scope: !149)
!274 = !DILocation(line: 71, column: 54, scope: !149)
!275 = !DILocation(line: 71, column: 3, scope: !149)
!276 = !DILocation(line: 72, column: 50, scope: !149)
!277 = !DILocation(line: 72, column: 54, scope: !149)
!278 = !DILocation(line: 72, column: 3, scope: !149)
!279 = !DILocation(line: 73, column: 64, scope: !149)
!280 = !DILocation(line: 73, column: 68, scope: !149)
!281 = !DILocation(line: 73, column: 3, scope: !149)
!282 = !DILocation(line: 75, column: 52, scope: !149)
!283 = !DILocation(line: 75, column: 57, scope: !149)
!284 = !DILocation(line: 75, column: 3, scope: !149)
!285 = !DILocation(line: 76, column: 50, scope: !149)
!286 = !DILocation(line: 76, column: 55, scope: !149)
!287 = !DILocation(line: 76, column: 3, scope: !149)
!288 = !DILocation(line: 77, column: 50, scope: !149)
!289 = !DILocation(line: 77, column: 55, scope: !149)
!290 = !DILocation(line: 77, column: 3, scope: !149)
!291 = !DILocation(line: 78, column: 66, scope: !149)
!292 = !DILocation(line: 78, column: 71, scope: !149)
!293 = !DILocation(line: 78, column: 3, scope: !149)
!294 = !DILocation(line: 80, column: 25, scope: !149)
!295 = !DILocation(line: 80, column: 9, scope: !149)
!296 = !DILocation(line: 80, column: 7, scope: !149)
!297 = !DILocation(line: 81, column: 18, scope: !149)
!298 = !DILocation(line: 81, column: 9, scope: !149)
!299 = !DILocation(line: 81, column: 7, scope: !149)
!300 = !DILocation(line: 82, column: 17, scope: !149)
!301 = !DILocation(line: 82, column: 9, scope: !149)
!302 = !DILocation(line: 82, column: 7, scope: !149)
!303 = !DILocation(line: 83, column: 26, scope: !149)
!304 = !DILocation(line: 83, column: 9, scope: !149)
!305 = !DILocation(line: 83, column: 7, scope: !149)
!306 = !DILocation(line: 84, column: 15, scope: !149)
!307 = !DILocation(line: 84, column: 9, scope: !149)
!308 = !DILocation(line: 84, column: 7, scope: !149)
!309 = !DILocation(line: 85, column: 24, scope: !149)
!310 = !DILocation(line: 85, column: 9, scope: !149)
!311 = !DILocation(line: 85, column: 7, scope: !149)
!312 = !DILocation(line: 86, column: 20, scope: !149)
!313 = !DILocation(line: 86, column: 7, scope: !149)
!314 = !DILocation(line: 88, column: 66, scope: !149)
!315 = !DILocation(line: 88, column: 69, scope: !149)
!316 = !DILocation(line: 88, column: 3, scope: !149)
!317 = !DILocation(line: 89, column: 49, scope: !149)
!318 = !DILocation(line: 89, column: 53, scope: !149)
!319 = !DILocation(line: 89, column: 3, scope: !149)
!320 = !DILocation(line: 90, column: 49, scope: !149)
!321 = !DILocation(line: 90, column: 53, scope: !149)
!322 = !DILocation(line: 90, column: 3, scope: !149)
!323 = !DILocation(line: 91, column: 49, scope: !149)
!324 = !DILocation(line: 91, column: 53, scope: !149)
!325 = !DILocation(line: 91, column: 3, scope: !149)
!326 = !DILocation(line: 93, column: 51, scope: !149)
!327 = !DILocation(line: 93, column: 56, scope: !149)
!328 = !DILocation(line: 93, column: 3, scope: !149)
!329 = !DILocation(line: 94, column: 49, scope: !149)
!330 = !DILocation(line: 94, column: 54, scope: !149)
!331 = !DILocation(line: 94, column: 3, scope: !149)
!332 = !DILocation(line: 95, column: 49, scope: !149)
!333 = !DILocation(line: 95, column: 54, scope: !149)
!334 = !DILocation(line: 95, column: 3, scope: !149)
!335 = !DILocation(line: 96, column: 65, scope: !149)
!336 = !DILocation(line: 96, column: 70, scope: !149)
!337 = !DILocation(line: 96, column: 3, scope: !149)
!338 = !DILocation(line: 99, column: 17, scope: !149)
!339 = !DILocation(line: 99, column: 22, scope: !149)
!340 = !DILocation(line: 99, column: 7, scope: !149)
!341 = !DILocation(line: 99, column: 34, scope: !149)
!342 = !DILocation(line: 99, column: 29, scope: !149)
!343 = !DILocation(line: 99, column: 5, scope: !149)
!344 = !DILocation(line: 100, column: 17, scope: !149)
!345 = !DILocation(line: 100, column: 22, scope: !149)
!346 = !DILocation(line: 100, column: 16, scope: !149)
!347 = !DILocation(line: 100, column: 34, scope: !149)
!348 = !DILocation(line: 100, column: 29, scope: !149)
!349 = !DILocation(line: 100, column: 5, scope: !149)
!350 = !DILocation(line: 102, column: 26, scope: !149)
!351 = !DILocation(line: 102, column: 9, scope: !149)
!352 = !DILocation(line: 102, column: 7, scope: !149)
!353 = !DILocation(line: 103, column: 24, scope: !149)
!354 = !DILocation(line: 103, column: 9, scope: !149)
!355 = !DILocation(line: 103, column: 7, scope: !149)
!356 = !DILocation(line: 104, column: 20, scope: !149)
!357 = !DILocation(line: 104, column: 9, scope: !149)
!358 = !DILocation(line: 104, column: 7, scope: !149)
!359 = !DILocation(line: 106, column: 17, scope: !149)
!360 = !DILocation(line: 106, column: 9, scope: !149)
!361 = !DILocation(line: 106, column: 7, scope: !149)
!362 = !DILocation(line: 107, column: 15, scope: !149)
!363 = !DILocation(line: 107, column: 9, scope: !149)
!364 = !DILocation(line: 107, column: 7, scope: !149)
!365 = !DILocation(line: 108, column: 19, scope: !149)
!366 = !DILocation(line: 108, column: 9, scope: !149)
!367 = !DILocation(line: 108, column: 7, scope: !149)
!368 = !DILocation(line: 110, column: 43, scope: !149)
!369 = !DILocation(line: 110, column: 3, scope: !149)
!370 = !DILocation(line: 111, column: 50, scope: !149)
!371 = !DILocation(line: 111, column: 54, scope: !149)
!372 = !DILocation(line: 111, column: 3, scope: !149)
!373 = !DILocation(line: 112, column: 50, scope: !149)
!374 = !DILocation(line: 112, column: 54, scope: !149)
!375 = !DILocation(line: 112, column: 3, scope: !149)
!376 = !DILocation(line: 114, column: 50, scope: !149)
!377 = !DILocation(line: 114, column: 55, scope: !149)
!378 = !DILocation(line: 114, column: 3, scope: !149)
!379 = !DILocation(line: 115, column: 50, scope: !149)
!380 = !DILocation(line: 115, column: 55, scope: !149)
!381 = !DILocation(line: 115, column: 3, scope: !149)
!382 = !DILocation(line: 116, column: 66, scope: !149)
!383 = !DILocation(line: 116, column: 71, scope: !149)
!384 = !DILocation(line: 116, column: 3, scope: !149)
!385 = !DILocation(line: 118, column: 26, scope: !149)
!386 = !DILocation(line: 118, column: 9, scope: !149)
!387 = !DILocation(line: 118, column: 7, scope: !149)
!388 = !DILocation(line: 119, column: 24, scope: !149)
!389 = !DILocation(line: 119, column: 9, scope: !149)
!390 = !DILocation(line: 119, column: 7, scope: !149)
!391 = !DILocation(line: 120, column: 20, scope: !149)
!392 = !DILocation(line: 120, column: 9, scope: !149)
!393 = !DILocation(line: 120, column: 7, scope: !149)
!394 = !DILocation(line: 122, column: 17, scope: !149)
!395 = !DILocation(line: 122, column: 9, scope: !149)
!396 = !DILocation(line: 122, column: 7, scope: !149)
!397 = !DILocation(line: 123, column: 15, scope: !149)
!398 = !DILocation(line: 123, column: 9, scope: !149)
!399 = !DILocation(line: 123, column: 7, scope: !149)
!400 = !DILocation(line: 124, column: 19, scope: !149)
!401 = !DILocation(line: 124, column: 9, scope: !149)
!402 = !DILocation(line: 124, column: 7, scope: !149)
!403 = !DILocation(line: 126, column: 44, scope: !149)
!404 = !DILocation(line: 126, column: 3, scope: !149)
!405 = !DILocation(line: 127, column: 51, scope: !149)
!406 = !DILocation(line: 127, column: 55, scope: !149)
!407 = !DILocation(line: 127, column: 3, scope: !149)
!408 = !DILocation(line: 128, column: 51, scope: !149)
!409 = !DILocation(line: 128, column: 55, scope: !149)
!410 = !DILocation(line: 128, column: 3, scope: !149)
!411 = !DILocation(line: 129, column: 65, scope: !149)
!412 = !DILocation(line: 129, column: 69, scope: !149)
!413 = !DILocation(line: 129, column: 3, scope: !149)
!414 = !DILocation(line: 131, column: 51, scope: !149)
!415 = !DILocation(line: 131, column: 56, scope: !149)
!416 = !DILocation(line: 131, column: 3, scope: !149)
!417 = !DILocation(line: 132, column: 51, scope: !149)
!418 = !DILocation(line: 132, column: 56, scope: !149)
!419 = !DILocation(line: 132, column: 3, scope: !149)
!420 = !DILocation(line: 133, column: 67, scope: !149)
!421 = !DILocation(line: 133, column: 72, scope: !149)
!422 = !DILocation(line: 133, column: 3, scope: !149)
!423 = !DILocation(line: 135, column: 10, scope: !424)
!424 = distinct !DILexicalBlock(scope: !149, file: !2, line: 135, column: 3)
!425 = !DILocation(line: 135, column: 8, scope: !424)
!426 = !DILocation(line: 135, column: 19, scope: !427)
!427 = distinct !DILexicalBlock(scope: !424, file: !2, line: 135, column: 3)
!428 = !DILocation(line: 135, column: 15, scope: !427)
!429 = !DILocation(line: 135, column: 3, scope: !424)
!430 = !DILocation(line: 136, column: 54, scope: !431)
!431 = distinct !DILexicalBlock(scope: !427, file: !2, line: 135, column: 28)
!432 = !DILocation(line: 136, column: 50, scope: !431)
!433 = !DILocation(line: 136, column: 70, scope: !431)
!434 = !DILocation(line: 136, column: 66, scope: !431)
!435 = !DILocation(line: 136, column: 58, scope: !431)
!436 = !DILocation(line: 136, column: 5, scope: !431)
!437 = !DILocation(line: 138, column: 26, scope: !431)
!438 = !DILocation(line: 138, column: 22, scope: !431)
!439 = !DILocation(line: 138, column: 52, scope: !431)
!440 = !DILocation(line: 138, column: 48, scope: !431)
!441 = !DILocation(line: 138, column: 30, scope: !431)
!442 = !DILocation(line: 137, column: 5, scope: !431)
!443 = !DILocation(line: 139, column: 3, scope: !431)
!444 = !DILocation(line: 135, column: 23, scope: !427)
!445 = !DILocation(line: 135, column: 3, scope: !427)
!446 = distinct !{!446, !429, !447, !448}
!447 = !DILocation(line: 139, column: 3, scope: !424)
!448 = !{!"llvm.loop.mustprogress"}
!449 = !DILocation(line: 141, column: 3, scope: !149)
