; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/casts.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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
@.str.37 = private unnamed_addr constant [28 x i8] c"double <- int64_t %ld = %f\0A\00", align 1, !dbg !135
@.str.38 = private unnamed_addr constant [29 x i8] c"double <- uint64_t %lu = %f\0A\00", align 1, !dbg !137

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !156 {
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
  store i32 %0, ptr %4, align 4, !tbaa !176
    #dbg_declare(ptr %4, !160, !DIExpression(), !177)
  store ptr %1, ptr %5, align 8, !tbaa !178
    #dbg_declare(ptr %5, !161, !DIExpression(), !182)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !183
    #dbg_declare(ptr %6, !162, !DIExpression(), !184)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !183
    #dbg_declare(ptr %7, !163, !DIExpression(), !185)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !186
    #dbg_declare(ptr %8, !164, !DIExpression(), !187)
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !188
    #dbg_declare(ptr %9, !165, !DIExpression(), !189)
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !188
    #dbg_declare(ptr %10, !166, !DIExpression(), !190)
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !191
    #dbg_declare(ptr %11, !167, !DIExpression(), !192)
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !193
    #dbg_declare(ptr %12, !168, !DIExpression(), !194)
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !193
    #dbg_declare(ptr %13, !169, !DIExpression(), !195)
  call void @llvm.lifetime.start.p0(ptr %14) #5, !dbg !196
    #dbg_declare(ptr %14, !170, !DIExpression(), !197)
  call void @llvm.lifetime.start.p0(ptr %15) #5, !dbg !198
    #dbg_declare(ptr %15, !171, !DIExpression(), !199)
  call void @llvm.lifetime.start.p0(ptr %16) #5, !dbg !198
    #dbg_declare(ptr %16, !172, !DIExpression(), !200)
  call void @llvm.lifetime.start.p0(ptr %17) #5, !dbg !201
    #dbg_declare(ptr %17, !173, !DIExpression(), !202)
  call void @llvm.lifetime.start.p0(ptr %18) #5, !dbg !203
    #dbg_declare(ptr %18, !174, !DIExpression(), !204)
  call void @llvm.lifetime.start.p0(ptr %19) #5, !dbg !205
    #dbg_declare(ptr %19, !175, !DIExpression(), !206)
  %20 = load i32, ptr %4, align 4, !dbg !207, !tbaa !176
  %21 = icmp sge i32 %20, 2, !dbg !208
  %22 = zext i1 %21 to i32, !dbg !208
  %23 = trunc i32 %22 to i8, !dbg !209
  %24 = sext i8 %23 to i32, !dbg !209
  %25 = icmp ne i32 %24, 0, !dbg !210
  br i1 %25, label %26, label %31, !dbg !211

26:                                               ; preds = %2
  %27 = load ptr, ptr %5, align 8, !dbg !212, !tbaa !178
  %28 = getelementptr inbounds ptr, ptr %27, i64 1, !dbg !212
  %29 = load ptr, ptr %28, align 8, !dbg !212, !tbaa !213
  %30 = call i32 @atoi(ptr noundef %29) #6, !dbg !215
  br label %32, !dbg !209

31:                                               ; preds = %2
  br label %32, !dbg !209

32:                                               ; preds = %31, %26
  %33 = phi i32 [ %30, %26 ], [ 100, %31 ], !dbg !216
  %34 = trunc i32 %33 to i8, !dbg !217
  store i8 %34, ptr %6, align 1, !dbg !218, !tbaa !219
  %35 = load i32, ptr %4, align 4, !dbg !220, !tbaa !176
  %36 = icmp sge i32 %35, 3, !dbg !221
  %37 = zext i1 %36 to i32, !dbg !221
  %38 = trunc i32 %37 to i16, !dbg !222
  %39 = sext i16 %38 to i32, !dbg !222
  %40 = icmp ne i32 %39, 0, !dbg !223
  br i1 %40, label %41, label %46, !dbg !224

41:                                               ; preds = %32
  %42 = load ptr, ptr %5, align 8, !dbg !225, !tbaa !178
  %43 = getelementptr inbounds ptr, ptr %42, i64 2, !dbg !225
  %44 = load ptr, ptr %43, align 8, !dbg !225, !tbaa !213
  %45 = call i32 @atoi(ptr noundef %44) #6, !dbg !226
  br label %47, !dbg !222

46:                                               ; preds = %32
  br label %47, !dbg !222

47:                                               ; preds = %46, %41
  %48 = phi i32 [ %45, %41 ], [ -769, %46 ], !dbg !227
  %49 = trunc i32 %48 to i16, !dbg !228
  store i16 %49, ptr %9, align 2, !dbg !229, !tbaa !230
  %50 = load i32, ptr %4, align 4, !dbg !232, !tbaa !176
  %51 = icmp sge i32 %50, 4, !dbg !233
  %52 = zext i1 %51 to i32, !dbg !233
  %53 = sext i32 %52 to i64, !dbg !234
  %54 = icmp ne i64 %53, 0, !dbg !235
  br i1 %54, label %55, label %61, !dbg !236

55:                                               ; preds = %47
  %56 = load ptr, ptr %5, align 8, !dbg !237, !tbaa !178
  %57 = getelementptr inbounds ptr, ptr %56, i64 3, !dbg !237
  %58 = load ptr, ptr %57, align 8, !dbg !237, !tbaa !213
  %59 = call i32 @atoi(ptr noundef %58) #6, !dbg !238
  %60 = sext i32 %59 to i64, !dbg !238
  br label %62, !dbg !234

61:                                               ; preds = %47
  br label %62, !dbg !234

62:                                               ; preds = %61, %55
  %63 = phi i64 [ %60, %55 ], [ 179923220407203, %61 ], !dbg !239
  store i64 %63, ptr %15, align 8, !dbg !240, !tbaa !241
  %64 = load i8, ptr %6, align 1, !dbg !243, !tbaa !219
  store i8 %64, ptr %8, align 1, !dbg !244, !tbaa !219
  %65 = load i8, ptr %6, align 1, !dbg !245, !tbaa !219
  %66 = sext i8 %65 to i16, !dbg !246
  store i16 %66, ptr %11, align 2, !dbg !247, !tbaa !230
  %67 = load i8, ptr %6, align 1, !dbg !248, !tbaa !219
  %68 = sext i8 %67 to i32, !dbg !249
  store i32 %68, ptr %14, align 4, !dbg !250, !tbaa !176
  %69 = load i8, ptr %6, align 1, !dbg !251, !tbaa !219
  %70 = sext i8 %69 to i64, !dbg !252
  store i64 %70, ptr %17, align 8, !dbg !253, !tbaa !241
  %71 = load i8, ptr %6, align 1, !dbg !254, !tbaa !219
  %72 = sext i8 %71 to i16, !dbg !255
  store i16 %72, ptr %10, align 2, !dbg !256, !tbaa !230
  %73 = load i8, ptr %6, align 1, !dbg !257, !tbaa !219
  %74 = sext i8 %73 to i32, !dbg !258
  store i32 %74, ptr %12, align 4, !dbg !259, !tbaa !176
  %75 = load i8, ptr %6, align 1, !dbg !260, !tbaa !219
  %76 = sext i8 %75 to i64, !dbg !261
  store i64 %76, ptr %16, align 8, !dbg !262, !tbaa !241
  %77 = load i8, ptr %6, align 1, !dbg !263, !tbaa !219
  %78 = sext i8 %77 to i32, !dbg !263
  %79 = load i8, ptr %6, align 1, !dbg !264, !tbaa !219
  %80 = sext i8 %79 to i32, !dbg !264
  %81 = load i8, ptr %6, align 1, !dbg !265, !tbaa !219
  %82 = sext i8 %81 to i32, !dbg !265
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %78, i32 noundef %80, i32 noundef %82), !dbg !266
  %84 = load i16, ptr %10, align 2, !dbg !267, !tbaa !230
  %85 = sext i16 %84 to i32, !dbg !267
  %86 = load i16, ptr %10, align 2, !dbg !268, !tbaa !230
  %87 = sext i16 %86 to i32, !dbg !268
  %88 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %85, i32 noundef %87), !dbg !269
  %89 = load i32, ptr %12, align 4, !dbg !270, !tbaa !176
  %90 = load i32, ptr %12, align 4, !dbg !271, !tbaa !176
  %91 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %89, i32 noundef %90), !dbg !272
  %92 = load i64, ptr %16, align 8, !dbg !273, !tbaa !241
  %93 = load i64, ptr %16, align 8, !dbg !274, !tbaa !241
  %94 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %92, i64 noundef %93), !dbg !275
  %95 = load i8, ptr %8, align 1, !dbg !276, !tbaa !219
  %96 = zext i8 %95 to i32, !dbg !276
  %97 = load i8, ptr %8, align 1, !dbg !277, !tbaa !219
  %98 = zext i8 %97 to i32, !dbg !277
  %99 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %96, i32 noundef %98), !dbg !278
  %100 = load i16, ptr %11, align 2, !dbg !279, !tbaa !230
  %101 = zext i16 %100 to i32, !dbg !279
  %102 = load i16, ptr %11, align 2, !dbg !280, !tbaa !230
  %103 = zext i16 %102 to i32, !dbg !280
  %104 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %101, i32 noundef %103), !dbg !281
  %105 = load i32, ptr %14, align 4, !dbg !282, !tbaa !176
  %106 = load i32, ptr %14, align 4, !dbg !283, !tbaa !176
  %107 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %105, i32 noundef %106), !dbg !284
  %108 = load i64, ptr %17, align 8, !dbg !285, !tbaa !241
  %109 = load i64, ptr %17, align 8, !dbg !286, !tbaa !241
  %110 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i64 noundef %108, i64 noundef %109), !dbg !287
  %111 = load i16, ptr %9, align 2, !dbg !288, !tbaa !230
  %112 = trunc i16 %111 to i8, !dbg !289
  store i8 %112, ptr %8, align 1, !dbg !290, !tbaa !219
  %113 = load i16, ptr %9, align 2, !dbg !291, !tbaa !230
  store i16 %113, ptr %11, align 2, !dbg !292, !tbaa !230
  %114 = load i16, ptr %9, align 2, !dbg !293, !tbaa !230
  %115 = sext i16 %114 to i32, !dbg !294
  store i32 %115, ptr %14, align 4, !dbg !295, !tbaa !176
  %116 = load i16, ptr %9, align 2, !dbg !296, !tbaa !230
  %117 = sext i16 %116 to i64, !dbg !297
  store i64 %117, ptr %17, align 8, !dbg !298, !tbaa !241
  %118 = load i16, ptr %9, align 2, !dbg !299, !tbaa !230
  %119 = trunc i16 %118 to i8, !dbg !300
  store i8 %119, ptr %7, align 1, !dbg !301, !tbaa !219
  %120 = load i16, ptr %9, align 2, !dbg !302, !tbaa !230
  %121 = sext i16 %120 to i32, !dbg !303
  store i32 %121, ptr %12, align 4, !dbg !304, !tbaa !176
  %122 = load i16, ptr %9, align 2, !dbg !305, !tbaa !230
  %123 = sext i16 %122 to i64, !dbg !306
  store i64 %123, ptr %16, align 8, !dbg !307, !tbaa !241
  %124 = load i16, ptr %9, align 2, !dbg !308, !tbaa !230
  %125 = sext i16 %124 to i32, !dbg !308
  %126 = load i16, ptr %9, align 2, !dbg !309, !tbaa !230
  %127 = sext i16 %126 to i32, !dbg !309
  %128 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %125, i32 noundef %127), !dbg !310
  %129 = load i8, ptr %7, align 1, !dbg !311, !tbaa !219
  %130 = sext i8 %129 to i32, !dbg !311
  %131 = load i8, ptr %7, align 1, !dbg !312, !tbaa !219
  %132 = sext i8 %131 to i32, !dbg !312
  %133 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %130, i32 noundef %132), !dbg !313
  %134 = load i32, ptr %12, align 4, !dbg !314, !tbaa !176
  %135 = load i32, ptr %12, align 4, !dbg !315, !tbaa !176
  %136 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %134, i32 noundef %135), !dbg !316
  %137 = load i64, ptr %16, align 8, !dbg !317, !tbaa !241
  %138 = load i64, ptr %16, align 8, !dbg !318, !tbaa !241
  %139 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, i64 noundef %137, i64 noundef %138), !dbg !319
  %140 = load i8, ptr %8, align 1, !dbg !320, !tbaa !219
  %141 = zext i8 %140 to i32, !dbg !320
  %142 = load i8, ptr %8, align 1, !dbg !321, !tbaa !219
  %143 = zext i8 %142 to i32, !dbg !321
  %144 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %141, i32 noundef %143), !dbg !322
  %145 = load i16, ptr %11, align 2, !dbg !323, !tbaa !230
  %146 = zext i16 %145 to i32, !dbg !323
  %147 = load i16, ptr %11, align 2, !dbg !324, !tbaa !230
  %148 = zext i16 %147 to i32, !dbg !324
  %149 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %146, i32 noundef %148), !dbg !325
  %150 = load i32, ptr %14, align 4, !dbg !326, !tbaa !176
  %151 = load i32, ptr %14, align 4, !dbg !327, !tbaa !176
  %152 = call i32 (ptr, ...) @printf(ptr noundef @.str.14, i32 noundef %150, i32 noundef %151), !dbg !328
  %153 = load i64, ptr %17, align 8, !dbg !329, !tbaa !241
  %154 = load i64, ptr %17, align 8, !dbg !330, !tbaa !241
  %155 = call i32 (ptr, ...) @printf(ptr noundef @.str.15, i64 noundef %153, i64 noundef %154), !dbg !331
  %156 = load i64, ptr %15, align 8, !dbg !332, !tbaa !241
  %157 = trunc i64 %156 to i8, !dbg !333
  store i8 %157, ptr %8, align 1, !dbg !334, !tbaa !219
  %158 = load i64, ptr %15, align 8, !dbg !335, !tbaa !241
  %159 = trunc i64 %158 to i8, !dbg !336
  store i8 %159, ptr %7, align 1, !dbg !337, !tbaa !219
  %160 = load i64, ptr %15, align 8, !dbg !338, !tbaa !241
  %161 = trunc i64 %160 to i16, !dbg !339
  store i16 %161, ptr %10, align 2, !dbg !340, !tbaa !230
  %162 = load i64, ptr %15, align 8, !dbg !341, !tbaa !241
  %163 = trunc i64 %162 to i16, !dbg !342
  store i16 %163, ptr %11, align 2, !dbg !343, !tbaa !230
  %164 = load i64, ptr %15, align 8, !dbg !344, !tbaa !241
  %165 = trunc i64 %164 to i32, !dbg !345
  store i32 %165, ptr %12, align 4, !dbg !346, !tbaa !176
  %166 = load i64, ptr %15, align 8, !dbg !347, !tbaa !241
  %167 = trunc i64 %166 to i32, !dbg !348
  store i32 %167, ptr %14, align 4, !dbg !349, !tbaa !176
  %168 = load i64, ptr %15, align 8, !dbg !350, !tbaa !241
  store i64 %168, ptr %17, align 8, !dbg !351, !tbaa !241
  %169 = load i64, ptr %15, align 8, !dbg !352, !tbaa !241
  %170 = load i64, ptr %15, align 8, !dbg !353, !tbaa !241
  %171 = call i32 (ptr, ...) @printf(ptr noundef @.str.16, i64 noundef %169, i64 noundef %170), !dbg !354
  %172 = load i8, ptr %7, align 1, !dbg !355, !tbaa !219
  %173 = sext i8 %172 to i32, !dbg !355
  %174 = load i8, ptr %7, align 1, !dbg !356, !tbaa !219
  %175 = sext i8 %174 to i32, !dbg !356
  %176 = call i32 (ptr, ...) @printf(ptr noundef @.str.17, i32 noundef %173, i32 noundef %175), !dbg !357
  %177 = load i16, ptr %10, align 2, !dbg !358, !tbaa !230
  %178 = sext i16 %177 to i32, !dbg !358
  %179 = load i16, ptr %10, align 2, !dbg !359, !tbaa !230
  %180 = sext i16 %179 to i32, !dbg !359
  %181 = call i32 (ptr, ...) @printf(ptr noundef @.str.18, i32 noundef %178, i32 noundef %180), !dbg !360
  %182 = load i32, ptr %12, align 4, !dbg !361, !tbaa !176
  %183 = load i32, ptr %12, align 4, !dbg !362, !tbaa !176
  %184 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %182, i32 noundef %183), !dbg !363
  %185 = load i8, ptr %8, align 1, !dbg !364, !tbaa !219
  %186 = zext i8 %185 to i32, !dbg !364
  %187 = load i8, ptr %8, align 1, !dbg !365, !tbaa !219
  %188 = zext i8 %187 to i32, !dbg !365
  %189 = call i32 (ptr, ...) @printf(ptr noundef @.str.20, i32 noundef %186, i32 noundef %188), !dbg !366
  %190 = load i16, ptr %11, align 2, !dbg !367, !tbaa !230
  %191 = zext i16 %190 to i32, !dbg !367
  %192 = load i16, ptr %11, align 2, !dbg !368, !tbaa !230
  %193 = zext i16 %192 to i32, !dbg !368
  %194 = call i32 (ptr, ...) @printf(ptr noundef @.str.21, i32 noundef %191, i32 noundef %193), !dbg !369
  %195 = load i32, ptr %14, align 4, !dbg !370, !tbaa !176
  %196 = load i32, ptr %14, align 4, !dbg !371, !tbaa !176
  %197 = call i32 (ptr, ...) @printf(ptr noundef @.str.22, i32 noundef %195, i32 noundef %196), !dbg !372
  %198 = load i64, ptr %17, align 8, !dbg !373, !tbaa !241
  %199 = load i64, ptr %17, align 8, !dbg !374, !tbaa !241
  %200 = call i32 (ptr, ...) @printf(ptr noundef @.str.23, i64 noundef %198, i64 noundef %199), !dbg !375
  %201 = load i32, ptr %4, align 4, !dbg !376, !tbaa !176
  %202 = icmp sge i32 %201, 4, !dbg !377
  %203 = zext i1 %202 to i32, !dbg !377
  %204 = sitofp i32 %203 to float, !dbg !378
  %205 = fcmp une float %204, 0.000000e+00, !dbg !379
  br i1 %205, label %206, label %211, !dbg !380

206:                                              ; preds = %62
  %207 = load ptr, ptr %5, align 8, !dbg !381, !tbaa !178
  %208 = getelementptr inbounds ptr, ptr %207, i64 3, !dbg !381
  %209 = load ptr, ptr %208, align 8, !dbg !381, !tbaa !213
  %210 = call double @atof(ptr noundef %209) #6, !dbg !382
  br label %212, !dbg !378

211:                                              ; preds = %62
  br label %212, !dbg !378

212:                                              ; preds = %211, %206
  %213 = phi double [ %210, %206 ], [ 1.000000e+00, %211 ], !dbg !383
  %214 = fptrunc double %213 to float, !dbg !384
  store float %214, ptr %18, align 4, !dbg !385, !tbaa !386
  %215 = load i32, ptr %4, align 4, !dbg !388, !tbaa !176
  %216 = icmp sge i32 %215, 5, !dbg !389
  br i1 %216, label %217, label %222, !dbg !390

217:                                              ; preds = %212
  %218 = load ptr, ptr %5, align 8, !dbg !391, !tbaa !178
  %219 = getelementptr inbounds ptr, ptr %218, i64 4, !dbg !391
  %220 = load ptr, ptr %219, align 8, !dbg !391, !tbaa !213
  %221 = call double @atof(ptr noundef %220) #6, !dbg !392
  br label %223, !dbg !393

222:                                              ; preds = %212
  br label %223, !dbg !393

223:                                              ; preds = %222, %217
  %224 = phi double [ %221, %217 ], [ 2.000000e+00, %222 ], !dbg !394
  store double %224, ptr %19, align 8, !dbg !395, !tbaa !396
  %225 = load float, ptr %18, align 4, !dbg !398, !tbaa !386
  %226 = fptoui float %225 to i16, !dbg !399
  store i16 %226, ptr %11, align 2, !dbg !400, !tbaa !230
  %227 = load float, ptr %18, align 4, !dbg !401, !tbaa !386
  %228 = fptoui float %227 to i32, !dbg !402
  store i32 %228, ptr %14, align 4, !dbg !403, !tbaa !176
  %229 = load float, ptr %18, align 4, !dbg !404, !tbaa !386
  %230 = fptoui float %229 to i64, !dbg !405
  store i64 %230, ptr %17, align 8, !dbg !406, !tbaa !241
  %231 = load float, ptr %18, align 4, !dbg !407, !tbaa !386
  %232 = fptosi float %231 to i16, !dbg !408
  store i16 %232, ptr %10, align 2, !dbg !409, !tbaa !230
  %233 = load float, ptr %18, align 4, !dbg !410, !tbaa !386
  %234 = fptosi float %233 to i32, !dbg !411
  store i32 %234, ptr %12, align 4, !dbg !412, !tbaa !176
  %235 = load float, ptr %18, align 4, !dbg !413, !tbaa !386
  %236 = fptosi float %235 to i64, !dbg !414
  store i64 %236, ptr %16, align 8, !dbg !415, !tbaa !241
  %237 = load float, ptr %18, align 4, !dbg !416, !tbaa !386
  %238 = fpext float %237 to double, !dbg !416
  %239 = call i32 (ptr, ...) @printf(ptr noundef @.str.24, double noundef %238), !dbg !417
  %240 = load i16, ptr %10, align 2, !dbg !418, !tbaa !230
  %241 = sext i16 %240 to i32, !dbg !418
  %242 = load i16, ptr %10, align 2, !dbg !419, !tbaa !230
  %243 = sext i16 %242 to i32, !dbg !419
  %244 = call i32 (ptr, ...) @printf(ptr noundef @.str.25, i32 noundef %241, i32 noundef %243), !dbg !420
  %245 = load i32, ptr %12, align 4, !dbg !421, !tbaa !176
  %246 = load i32, ptr %12, align 4, !dbg !422, !tbaa !176
  %247 = call i32 (ptr, ...) @printf(ptr noundef @.str.26, i32 noundef %245, i32 noundef %246), !dbg !423
  %248 = load i16, ptr %11, align 2, !dbg !424, !tbaa !230
  %249 = zext i16 %248 to i32, !dbg !424
  %250 = load i16, ptr %11, align 2, !dbg !425, !tbaa !230
  %251 = zext i16 %250 to i32, !dbg !425
  %252 = call i32 (ptr, ...) @printf(ptr noundef @.str.27, i32 noundef %249, i32 noundef %251), !dbg !426
  %253 = load i32, ptr %14, align 4, !dbg !427, !tbaa !176
  %254 = load i32, ptr %14, align 4, !dbg !428, !tbaa !176
  %255 = call i32 (ptr, ...) @printf(ptr noundef @.str.28, i32 noundef %253, i32 noundef %254), !dbg !429
  %256 = load i64, ptr %17, align 8, !dbg !430, !tbaa !241
  %257 = load i64, ptr %17, align 8, !dbg !431, !tbaa !241
  %258 = call i32 (ptr, ...) @printf(ptr noundef @.str.29, i64 noundef %256, i64 noundef %257), !dbg !432
  %259 = load double, ptr %19, align 8, !dbg !433, !tbaa !396
  %260 = fptoui double %259 to i16, !dbg !434
  store i16 %260, ptr %11, align 2, !dbg !435, !tbaa !230
  %261 = load double, ptr %19, align 8, !dbg !436, !tbaa !396
  %262 = fptoui double %261 to i32, !dbg !437
  store i32 %262, ptr %14, align 4, !dbg !438, !tbaa !176
  %263 = load double, ptr %19, align 8, !dbg !439, !tbaa !396
  %264 = fptoui double %263 to i64, !dbg !440
  store i64 %264, ptr %17, align 8, !dbg !441, !tbaa !241
  %265 = load double, ptr %19, align 8, !dbg !442, !tbaa !396
  %266 = fptosi double %265 to i16, !dbg !443
  store i16 %266, ptr %10, align 2, !dbg !444, !tbaa !230
  %267 = load double, ptr %19, align 8, !dbg !445, !tbaa !396
  %268 = fptosi double %267 to i32, !dbg !446
  store i32 %268, ptr %12, align 4, !dbg !447, !tbaa !176
  %269 = load double, ptr %19, align 8, !dbg !448, !tbaa !396
  %270 = fptosi double %269 to i64, !dbg !449
  store i64 %270, ptr %16, align 8, !dbg !450, !tbaa !241
  %271 = load double, ptr %19, align 8, !dbg !451, !tbaa !396
  %272 = call i32 (ptr, ...) @printf(ptr noundef @.str.30, double noundef %271), !dbg !452
  %273 = load i16, ptr %10, align 2, !dbg !453, !tbaa !230
  %274 = sext i16 %273 to i32, !dbg !453
  %275 = load i16, ptr %10, align 2, !dbg !454, !tbaa !230
  %276 = sext i16 %275 to i32, !dbg !454
  %277 = call i32 (ptr, ...) @printf(ptr noundef @.str.31, i32 noundef %274, i32 noundef %276), !dbg !455
  %278 = load i32, ptr %12, align 4, !dbg !456, !tbaa !176
  %279 = load i32, ptr %12, align 4, !dbg !457, !tbaa !176
  %280 = call i32 (ptr, ...) @printf(ptr noundef @.str.32, i32 noundef %278, i32 noundef %279), !dbg !458
  %281 = load i64, ptr %16, align 8, !dbg !459, !tbaa !241
  %282 = load i64, ptr %16, align 8, !dbg !460, !tbaa !241
  %283 = call i32 (ptr, ...) @printf(ptr noundef @.str.33, i64 noundef %281, i64 noundef %282), !dbg !461
  %284 = load i16, ptr %11, align 2, !dbg !462, !tbaa !230
  %285 = zext i16 %284 to i32, !dbg !462
  %286 = load i16, ptr %11, align 2, !dbg !463, !tbaa !230
  %287 = zext i16 %286 to i32, !dbg !463
  %288 = call i32 (ptr, ...) @printf(ptr noundef @.str.34, i32 noundef %285, i32 noundef %287), !dbg !464
  %289 = load i32, ptr %14, align 4, !dbg !465, !tbaa !176
  %290 = load i32, ptr %14, align 4, !dbg !466, !tbaa !176
  %291 = call i32 (ptr, ...) @printf(ptr noundef @.str.35, i32 noundef %289, i32 noundef %290), !dbg !467
  %292 = load i64, ptr %17, align 8, !dbg !468, !tbaa !241
  %293 = load i64, ptr %17, align 8, !dbg !469, !tbaa !241
  %294 = call i32 (ptr, ...) @printf(ptr noundef @.str.36, i64 noundef %292, i64 noundef %293), !dbg !470
  store i32 0, ptr %13, align 4, !dbg !471, !tbaa !176
  br label %295, !dbg !473

295:                                              ; preds = %322, %223
  %296 = load i32, ptr %13, align 4, !dbg !474, !tbaa !176
  %297 = sext i32 %296 to i64, !dbg !476
  %298 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %297, !dbg !476
  %299 = load i64, ptr %298, align 8, !dbg !476, !tbaa !241
  %300 = icmp ne i64 %299, 0, !dbg !477
  br i1 %300, label %301, label %325, !dbg !478

301:                                              ; preds = %295
  %302 = load i32, ptr %13, align 4, !dbg !479, !tbaa !176
  %303 = sext i32 %302 to i64, !dbg !481
  %304 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %303, !dbg !481
  %305 = load i64, ptr %304, align 8, !dbg !481, !tbaa !241
  %306 = load i32, ptr %13, align 4, !dbg !482, !tbaa !176
  %307 = sext i32 %306 to i64, !dbg !483
  %308 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %307, !dbg !483
  %309 = load i64, ptr %308, align 8, !dbg !483, !tbaa !241
  %310 = sitofp i64 %309 to double, !dbg !484
  %311 = call i32 (ptr, ...) @printf(ptr noundef @.str.37, i64 noundef %305, double noundef %310), !dbg !485
  %312 = load i32, ptr %13, align 4, !dbg !486, !tbaa !176
  %313 = sext i32 %312 to i64, !dbg !487
  %314 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %313, !dbg !487
  %315 = load i64, ptr %314, align 8, !dbg !487, !tbaa !241
  %316 = load i32, ptr %13, align 4, !dbg !488, !tbaa !176
  %317 = sext i32 %316 to i64, !dbg !489
  %318 = getelementptr inbounds [6 x i64], ptr @lls, i64 0, i64 %317, !dbg !489
  %319 = load i64, ptr %318, align 8, !dbg !489, !tbaa !241
  %320 = uitofp i64 %319 to double, !dbg !490
  %321 = call i32 (ptr, ...) @printf(ptr noundef @.str.38, i64 noundef %315, double noundef %320), !dbg !491
  br label %322, !dbg !492

322:                                              ; preds = %301
  %323 = load i32, ptr %13, align 4, !dbg !493, !tbaa !176
  %324 = add nsw i32 %323, 1, !dbg !494
  store i32 %324, ptr %13, align 4, !dbg !495, !tbaa !176
  br label %295, !dbg !496, !llvm.loop !497

325:                                              ; preds = %295
  call void @llvm.lifetime.end.p0(ptr %19) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %18) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %17) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %16) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %15) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %14) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !501
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !501
  ret i32 0, !dbg !502
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !503 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !213
    #dbg_declare(ptr %2, !510, !DIExpression(), !511)
  %3 = load ptr, ptr %2, align 8, !dbg !512, !tbaa !213
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #5, !dbg !513
  %5 = trunc i64 %4 to i32, !dbg !514
  ret i32 %5, !dbg !515
}

declare !dbg !516 i32 @printf(ptr noundef, ...) #3

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally double @atof(ptr noundef nonnull %0) #2 !dbg !521 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !213
    #dbg_declare(ptr %2, !526, !DIExpression(), !527)
  %3 = load ptr, ptr %2, align 8, !dbg !528, !tbaa !213
  %4 = call double @strtod(ptr noundef %3, ptr noundef null) #5, !dbg !529
  ret double %4, !dbg !530
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !531 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #4

; Function Attrs: nounwind
declare !dbg !535 double @strtod(ptr noundef, ptr noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!108}
!llvm.module.flags = !{!145, !146, !147, !148, !149}
!llvm.ident = !{!150}
!llvm.errno.tbaa = !{!151}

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
!107 = distinct !DIGlobalVariable(name: "lls", scope: !108, file: !2, line: 14, type: !142, isLocal: true, isDefinition: true)
!108 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !109, globals: !134, splitDebugInlining: false, nameTableKind: None)
!109 = !{!4, !110, !111, !116, !120, !121, !122, !125, !126, !119, !129, !130, !131, !133}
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
!131 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !132, size: 64)
!132 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!133 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!134 = !{!0, !7, !12, !14, !19, !24, !26, !28, !33, !35, !37, !39, !44, !46, !48, !50, !55, !57, !59, !61, !63, !65, !67, !69, !71, !76, !78, !80, !82, !84, !86, !91, !93, !95, !97, !99, !101, !135, !137, !106}
!135 = !DIGlobalVariableExpression(var: !136, expr: !DIExpression())
!136 = distinct !DIGlobalVariable(scope: null, file: !2, line: 136, type: !88, isLocal: true, isDefinition: true)
!137 = !DIGlobalVariableExpression(var: !138, expr: !DIExpression())
!138 = distinct !DIGlobalVariable(scope: null, file: !2, line: 137, type: !139, isLocal: true, isDefinition: true)
!139 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !140)
!140 = !{!141}
!141 = !DISubrange(count: 29)
!142 = !DICompositeType(tag: DW_TAG_array_type, baseType: !111, size: 384, elements: !143)
!143 = !{!144}
!144 = !DISubrange(count: 6)
!145 = !{i32 7, !"Dwarf Version", i32 5}
!146 = !{i32 2, !"Debug Info Version", i32 3}
!147 = !{i32 8, !"PIC Level", i32 2}
!148 = !{i32 7, !"PIE Level", i32 2}
!149 = !{i32 7, !"uwtable", i32 2}
!150 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!151 = !{!152, !153, i64 0}
!152 = !{!"__libc_errno", !153, i64 0}
!153 = !{!"int", !154, i64 0}
!154 = !{!"omnipotent char", !155, i64 0}
!155 = !{!"Simple C/C++ TBAA"}
!156 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !157, scopeLine: 20, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !108, retainedNodes: !159, keyInstructions: true)
!157 = !DISubroutineType(types: !158)
!158 = !{!125, !125, !131}
!159 = !{!160, !161, !162, !163, !164, !165, !166, !167, !168, !169, !170, !171, !172, !173, !174, !175}
!160 = !DILocalVariable(name: "argc", arg: 1, scope: !156, file: !2, line: 19, type: !125)
!161 = !DILocalVariable(name: "argv", arg: 2, scope: !156, file: !2, line: 19, type: !131)
!162 = !DILocalVariable(name: "C", scope: !156, file: !2, line: 21, type: !126)
!163 = !DILocalVariable(name: "c1", scope: !156, file: !2, line: 21, type: !126)
!164 = !DILocalVariable(name: "uc1", scope: !156, file: !2, line: 22, type: !116)
!165 = !DILocalVariable(name: "S", scope: !156, file: !2, line: 24, type: !110)
!166 = !DILocalVariable(name: "s1", scope: !156, file: !2, line: 24, type: !110)
!167 = !DILocalVariable(name: "us1", scope: !156, file: !2, line: 25, type: !120)
!168 = !DILocalVariable(name: "i1", scope: !156, file: !2, line: 27, type: !125)
!169 = !DILocalVariable(name: "i", scope: !156, file: !2, line: 27, type: !125)
!170 = !DILocalVariable(name: "ui1", scope: !156, file: !2, line: 28, type: !121)
!171 = !DILocalVariable(name: "L", scope: !156, file: !2, line: 30, type: !111)
!172 = !DILocalVariable(name: "l1", scope: !156, file: !2, line: 30, type: !111)
!173 = !DILocalVariable(name: "ul1", scope: !156, file: !2, line: 31, type: !122)
!174 = !DILocalVariable(name: "F", scope: !156, file: !2, line: 33, type: !129)
!175 = !DILocalVariable(name: "D", scope: !156, file: !2, line: 34, type: !130)
!176 = !{!153, !153, i64 0}
!177 = !DILocation(line: 19, column: 10, scope: !156)
!178 = !{!179, !179, i64 0}
!179 = !{!"p2 omnipotent char", !180, i64 0}
!180 = !{!"any p2 pointer", !181, i64 0}
!181 = !{!"any pointer", !154, i64 0}
!182 = !DILocation(line: 19, column: 23, scope: !156)
!183 = !DILocation(line: 21, column: 3, scope: !156)
!184 = !DILocation(line: 21, column: 17, scope: !156)
!185 = !DILocation(line: 21, column: 20, scope: !156)
!186 = !DILocation(line: 22, column: 3, scope: !156)
!187 = !DILocation(line: 22, column: 17, scope: !156)
!188 = !DILocation(line: 24, column: 3, scope: !156)
!189 = !DILocation(line: 24, column: 17, scope: !156)
!190 = !DILocation(line: 24, column: 20, scope: !156)
!191 = !DILocation(line: 25, column: 3, scope: !156)
!192 = !DILocation(line: 25, column: 18, scope: !156)
!193 = !DILocation(line: 27, column: 3, scope: !156)
!194 = !DILocation(line: 27, column: 17, scope: !156)
!195 = !DILocation(line: 27, column: 21, scope: !156)
!196 = !DILocation(line: 28, column: 3, scope: !156)
!197 = !DILocation(line: 28, column: 17, scope: !156)
!198 = !DILocation(line: 30, column: 3, scope: !156)
!199 = !DILocation(line: 30, column: 17, scope: !156)
!200 = !DILocation(line: 30, column: 20, scope: !156)
!201 = !DILocation(line: 31, column: 3, scope: !156)
!202 = !DILocation(line: 31, column: 17, scope: !156)
!203 = !DILocation(line: 33, column: 3, scope: !156)
!204 = !DILocation(line: 33, column: 17, scope: !156)
!205 = !DILocation(line: 34, column: 3, scope: !156)
!206 = !DILocation(line: 34, column: 17, scope: !156)
!207 = !DILocation(line: 37, column: 16, scope: !156)
!208 = !DILocation(line: 37, column: 21, scope: !156)
!209 = !DILocation(line: 37, column: 7, scope: !156)
!210 = !DILocation(line: 37, column: 7, scope: !156, atomGroup: 2, atomRank: 2)
!211 = !DILocation(line: 37, column: 7, scope: !156, atomGroup: 2, atomRank: 1)
!212 = !DILocation(line: 37, column: 33, scope: !156)
!213 = !{!214, !214, i64 0}
!214 = !{!"p1 omnipotent char", !181, i64 0}
!215 = !DILocation(line: 37, column: 28, scope: !156)
!216 = !DILocation(line: 37, column: 7, scope: !156, atomGroup: 1, atomRank: 3)
!217 = !DILocation(line: 37, column: 7, scope: !156, atomGroup: 1, atomRank: 2)
!218 = !DILocation(line: 37, column: 5, scope: !156, atomGroup: 1, atomRank: 1)
!219 = !{!154, !154, i64 0}
!220 = !DILocation(line: 38, column: 16, scope: !156)
!221 = !DILocation(line: 38, column: 21, scope: !156)
!222 = !DILocation(line: 38, column: 7, scope: !156)
!223 = !DILocation(line: 38, column: 7, scope: !156, atomGroup: 4, atomRank: 2)
!224 = !DILocation(line: 38, column: 7, scope: !156, atomGroup: 4, atomRank: 1)
!225 = !DILocation(line: 38, column: 33, scope: !156)
!226 = !DILocation(line: 38, column: 28, scope: !156)
!227 = !DILocation(line: 38, column: 7, scope: !156, atomGroup: 3, atomRank: 3)
!228 = !DILocation(line: 38, column: 7, scope: !156, atomGroup: 3, atomRank: 2)
!229 = !DILocation(line: 38, column: 5, scope: !156, atomGroup: 3, atomRank: 1)
!230 = !{!231, !231, i64 0}
!231 = !{!"short", !154, i64 0}
!232 = !DILocation(line: 39, column: 18, scope: !156)
!233 = !DILocation(line: 39, column: 23, scope: !156)
!234 = !DILocation(line: 39, column: 7, scope: !156)
!235 = !DILocation(line: 39, column: 7, scope: !156, atomGroup: 6, atomRank: 2)
!236 = !DILocation(line: 39, column: 7, scope: !156, atomGroup: 6, atomRank: 1)
!237 = !DILocation(line: 39, column: 35, scope: !156)
!238 = !DILocation(line: 39, column: 30, scope: !156)
!239 = !DILocation(line: 39, column: 7, scope: !156, atomGroup: 5, atomRank: 2)
!240 = !DILocation(line: 39, column: 5, scope: !156, atomGroup: 5, atomRank: 1)
!241 = !{!242, !242, i64 0}
!242 = !{!"long", !154, i64 0}
!243 = !DILocation(line: 42, column: 19, scope: !156, atomGroup: 7, atomRank: 2)
!244 = !DILocation(line: 42, column: 7, scope: !156, atomGroup: 7, atomRank: 1)
!245 = !DILocation(line: 43, column: 26, scope: !156, atomGroup: 8, atomRank: 3)
!246 = !DILocation(line: 43, column: 9, scope: !156, atomGroup: 8, atomRank: 2)
!247 = !DILocation(line: 43, column: 7, scope: !156, atomGroup: 8, atomRank: 1)
!248 = !DILocation(line: 44, column: 24, scope: !156, atomGroup: 9, atomRank: 3)
!249 = !DILocation(line: 44, column: 9, scope: !156, atomGroup: 9, atomRank: 2)
!250 = !DILocation(line: 44, column: 7, scope: !156, atomGroup: 9, atomRank: 1)
!251 = !DILocation(line: 45, column: 20, scope: !156, atomGroup: 10, atomRank: 3)
!252 = !DILocation(line: 45, column: 9, scope: !156, atomGroup: 10, atomRank: 2)
!253 = !DILocation(line: 45, column: 7, scope: !156, atomGroup: 10, atomRank: 1)
!254 = !DILocation(line: 47, column: 17, scope: !156, atomGroup: 11, atomRank: 3)
!255 = !DILocation(line: 47, column: 9, scope: !156, atomGroup: 11, atomRank: 2)
!256 = !DILocation(line: 47, column: 7, scope: !156, atomGroup: 11, atomRank: 1)
!257 = !DILocation(line: 48, column: 15, scope: !156, atomGroup: 12, atomRank: 3)
!258 = !DILocation(line: 48, column: 9, scope: !156, atomGroup: 12, atomRank: 2)
!259 = !DILocation(line: 48, column: 7, scope: !156, atomGroup: 12, atomRank: 1)
!260 = !DILocation(line: 49, column: 19, scope: !156, atomGroup: 13, atomRank: 3)
!261 = !DILocation(line: 49, column: 9, scope: !156, atomGroup: 13, atomRank: 2)
!262 = !DILocation(line: 49, column: 7, scope: !156, atomGroup: 13, atomRank: 1)
!263 = !DILocation(line: 51, column: 58, scope: !156)
!264 = !DILocation(line: 51, column: 61, scope: !156)
!265 = !DILocation(line: 51, column: 64, scope: !156)
!266 = !DILocation(line: 51, column: 3, scope: !156)
!267 = !DILocation(line: 52, column: 49, scope: !156)
!268 = !DILocation(line: 52, column: 53, scope: !156)
!269 = !DILocation(line: 52, column: 3, scope: !156)
!270 = !DILocation(line: 53, column: 49, scope: !156)
!271 = !DILocation(line: 53, column: 53, scope: !156)
!272 = !DILocation(line: 53, column: 3, scope: !156)
!273 = !DILocation(line: 54, column: 63, scope: !156)
!274 = !DILocation(line: 54, column: 67, scope: !156)
!275 = !DILocation(line: 54, column: 3, scope: !156)
!276 = !DILocation(line: 56, column: 51, scope: !156)
!277 = !DILocation(line: 56, column: 56, scope: !156)
!278 = !DILocation(line: 56, column: 3, scope: !156)
!279 = !DILocation(line: 57, column: 49, scope: !156)
!280 = !DILocation(line: 57, column: 54, scope: !156)
!281 = !DILocation(line: 57, column: 3, scope: !156)
!282 = !DILocation(line: 58, column: 49, scope: !156)
!283 = !DILocation(line: 58, column: 54, scope: !156)
!284 = !DILocation(line: 58, column: 3, scope: !156)
!285 = !DILocation(line: 59, column: 65, scope: !156)
!286 = !DILocation(line: 59, column: 70, scope: !156)
!287 = !DILocation(line: 59, column: 3, scope: !156)
!288 = !DILocation(line: 61, column: 19, scope: !156, atomGroup: 14, atomRank: 3)
!289 = !DILocation(line: 61, column: 9, scope: !156, atomGroup: 14, atomRank: 2)
!290 = !DILocation(line: 61, column: 7, scope: !156, atomGroup: 14, atomRank: 1)
!291 = !DILocation(line: 62, column: 26, scope: !156, atomGroup: 15, atomRank: 2)
!292 = !DILocation(line: 62, column: 7, scope: !156, atomGroup: 15, atomRank: 1)
!293 = !DILocation(line: 63, column: 24, scope: !156, atomGroup: 16, atomRank: 3)
!294 = !DILocation(line: 63, column: 9, scope: !156, atomGroup: 16, atomRank: 2)
!295 = !DILocation(line: 63, column: 7, scope: !156, atomGroup: 16, atomRank: 1)
!296 = !DILocation(line: 64, column: 20, scope: !156, atomGroup: 17, atomRank: 3)
!297 = !DILocation(line: 64, column: 9, scope: !156, atomGroup: 17, atomRank: 2)
!298 = !DILocation(line: 64, column: 7, scope: !156, atomGroup: 17, atomRank: 1)
!299 = !DILocation(line: 66, column: 18, scope: !156, atomGroup: 18, atomRank: 3)
!300 = !DILocation(line: 66, column: 9, scope: !156, atomGroup: 18, atomRank: 2)
!301 = !DILocation(line: 66, column: 7, scope: !156, atomGroup: 18, atomRank: 1)
!302 = !DILocation(line: 67, column: 15, scope: !156, atomGroup: 19, atomRank: 3)
!303 = !DILocation(line: 67, column: 9, scope: !156, atomGroup: 19, atomRank: 2)
!304 = !DILocation(line: 67, column: 7, scope: !156, atomGroup: 19, atomRank: 1)
!305 = !DILocation(line: 68, column: 19, scope: !156, atomGroup: 20, atomRank: 3)
!306 = !DILocation(line: 68, column: 9, scope: !156, atomGroup: 20, atomRank: 2)
!307 = !DILocation(line: 68, column: 7, scope: !156, atomGroup: 20, atomRank: 1)
!308 = !DILocation(line: 70, column: 53, scope: !156)
!309 = !DILocation(line: 70, column: 56, scope: !156)
!310 = !DILocation(line: 70, column: 3, scope: !156)
!311 = !DILocation(line: 71, column: 50, scope: !156)
!312 = !DILocation(line: 71, column: 54, scope: !156)
!313 = !DILocation(line: 71, column: 3, scope: !156)
!314 = !DILocation(line: 72, column: 50, scope: !156)
!315 = !DILocation(line: 72, column: 54, scope: !156)
!316 = !DILocation(line: 72, column: 3, scope: !156)
!317 = !DILocation(line: 73, column: 64, scope: !156)
!318 = !DILocation(line: 73, column: 68, scope: !156)
!319 = !DILocation(line: 73, column: 3, scope: !156)
!320 = !DILocation(line: 75, column: 52, scope: !156)
!321 = !DILocation(line: 75, column: 57, scope: !156)
!322 = !DILocation(line: 75, column: 3, scope: !156)
!323 = !DILocation(line: 76, column: 50, scope: !156)
!324 = !DILocation(line: 76, column: 55, scope: !156)
!325 = !DILocation(line: 76, column: 3, scope: !156)
!326 = !DILocation(line: 77, column: 50, scope: !156)
!327 = !DILocation(line: 77, column: 55, scope: !156)
!328 = !DILocation(line: 77, column: 3, scope: !156)
!329 = !DILocation(line: 78, column: 66, scope: !156)
!330 = !DILocation(line: 78, column: 71, scope: !156)
!331 = !DILocation(line: 78, column: 3, scope: !156)
!332 = !DILocation(line: 80, column: 25, scope: !156, atomGroup: 21, atomRank: 3)
!333 = !DILocation(line: 80, column: 9, scope: !156, atomGroup: 21, atomRank: 2)
!334 = !DILocation(line: 80, column: 7, scope: !156, atomGroup: 21, atomRank: 1)
!335 = !DILocation(line: 81, column: 18, scope: !156, atomGroup: 22, atomRank: 3)
!336 = !DILocation(line: 81, column: 9, scope: !156, atomGroup: 22, atomRank: 2)
!337 = !DILocation(line: 81, column: 7, scope: !156, atomGroup: 22, atomRank: 1)
!338 = !DILocation(line: 82, column: 17, scope: !156, atomGroup: 23, atomRank: 3)
!339 = !DILocation(line: 82, column: 9, scope: !156, atomGroup: 23, atomRank: 2)
!340 = !DILocation(line: 82, column: 7, scope: !156, atomGroup: 23, atomRank: 1)
!341 = !DILocation(line: 83, column: 26, scope: !156, atomGroup: 24, atomRank: 3)
!342 = !DILocation(line: 83, column: 9, scope: !156, atomGroup: 24, atomRank: 2)
!343 = !DILocation(line: 83, column: 7, scope: !156, atomGroup: 24, atomRank: 1)
!344 = !DILocation(line: 84, column: 15, scope: !156, atomGroup: 25, atomRank: 3)
!345 = !DILocation(line: 84, column: 9, scope: !156, atomGroup: 25, atomRank: 2)
!346 = !DILocation(line: 84, column: 7, scope: !156, atomGroup: 25, atomRank: 1)
!347 = !DILocation(line: 85, column: 24, scope: !156, atomGroup: 26, atomRank: 3)
!348 = !DILocation(line: 85, column: 9, scope: !156, atomGroup: 26, atomRank: 2)
!349 = !DILocation(line: 85, column: 7, scope: !156, atomGroup: 26, atomRank: 1)
!350 = !DILocation(line: 86, column: 20, scope: !156, atomGroup: 27, atomRank: 2)
!351 = !DILocation(line: 86, column: 7, scope: !156, atomGroup: 27, atomRank: 1)
!352 = !DILocation(line: 88, column: 66, scope: !156)
!353 = !DILocation(line: 88, column: 69, scope: !156)
!354 = !DILocation(line: 88, column: 3, scope: !156)
!355 = !DILocation(line: 89, column: 49, scope: !156)
!356 = !DILocation(line: 89, column: 53, scope: !156)
!357 = !DILocation(line: 89, column: 3, scope: !156)
!358 = !DILocation(line: 90, column: 49, scope: !156)
!359 = !DILocation(line: 90, column: 53, scope: !156)
!360 = !DILocation(line: 90, column: 3, scope: !156)
!361 = !DILocation(line: 91, column: 49, scope: !156)
!362 = !DILocation(line: 91, column: 53, scope: !156)
!363 = !DILocation(line: 91, column: 3, scope: !156)
!364 = !DILocation(line: 93, column: 51, scope: !156)
!365 = !DILocation(line: 93, column: 56, scope: !156)
!366 = !DILocation(line: 93, column: 3, scope: !156)
!367 = !DILocation(line: 94, column: 49, scope: !156)
!368 = !DILocation(line: 94, column: 54, scope: !156)
!369 = !DILocation(line: 94, column: 3, scope: !156)
!370 = !DILocation(line: 95, column: 49, scope: !156)
!371 = !DILocation(line: 95, column: 54, scope: !156)
!372 = !DILocation(line: 95, column: 3, scope: !156)
!373 = !DILocation(line: 96, column: 65, scope: !156)
!374 = !DILocation(line: 96, column: 70, scope: !156)
!375 = !DILocation(line: 96, column: 3, scope: !156)
!376 = !DILocation(line: 99, column: 17, scope: !156)
!377 = !DILocation(line: 99, column: 22, scope: !156)
!378 = !DILocation(line: 99, column: 7, scope: !156)
!379 = !DILocation(line: 99, column: 7, scope: !156, atomGroup: 29, atomRank: 2)
!380 = !DILocation(line: 99, column: 7, scope: !156, atomGroup: 29, atomRank: 1)
!381 = !DILocation(line: 99, column: 34, scope: !156)
!382 = !DILocation(line: 99, column: 29, scope: !156)
!383 = !DILocation(line: 99, column: 7, scope: !156, atomGroup: 28, atomRank: 3)
!384 = !DILocation(line: 99, column: 7, scope: !156, atomGroup: 28, atomRank: 2)
!385 = !DILocation(line: 99, column: 5, scope: !156, atomGroup: 28, atomRank: 1)
!386 = !{!387, !387, i64 0}
!387 = !{!"float", !154, i64 0}
!388 = !DILocation(line: 100, column: 17, scope: !156)
!389 = !DILocation(line: 100, column: 22, scope: !156, atomGroup: 31, atomRank: 2)
!390 = !DILocation(line: 100, column: 16, scope: !156, atomGroup: 31, atomRank: 1)
!391 = !DILocation(line: 100, column: 34, scope: !156)
!392 = !DILocation(line: 100, column: 29, scope: !156)
!393 = !DILocation(line: 100, column: 16, scope: !156)
!394 = !DILocation(line: 100, column: 16, scope: !156, atomGroup: 30, atomRank: 2)
!395 = !DILocation(line: 100, column: 5, scope: !156, atomGroup: 30, atomRank: 1)
!396 = !{!397, !397, i64 0}
!397 = !{!"double", !154, i64 0}
!398 = !DILocation(line: 102, column: 26, scope: !156, atomGroup: 32, atomRank: 3)
!399 = !DILocation(line: 102, column: 9, scope: !156, atomGroup: 32, atomRank: 2)
!400 = !DILocation(line: 102, column: 7, scope: !156, atomGroup: 32, atomRank: 1)
!401 = !DILocation(line: 103, column: 24, scope: !156, atomGroup: 33, atomRank: 3)
!402 = !DILocation(line: 103, column: 9, scope: !156, atomGroup: 33, atomRank: 2)
!403 = !DILocation(line: 103, column: 7, scope: !156, atomGroup: 33, atomRank: 1)
!404 = !DILocation(line: 104, column: 20, scope: !156, atomGroup: 34, atomRank: 3)
!405 = !DILocation(line: 104, column: 9, scope: !156, atomGroup: 34, atomRank: 2)
!406 = !DILocation(line: 104, column: 7, scope: !156, atomGroup: 34, atomRank: 1)
!407 = !DILocation(line: 106, column: 17, scope: !156, atomGroup: 35, atomRank: 3)
!408 = !DILocation(line: 106, column: 9, scope: !156, atomGroup: 35, atomRank: 2)
!409 = !DILocation(line: 106, column: 7, scope: !156, atomGroup: 35, atomRank: 1)
!410 = !DILocation(line: 107, column: 15, scope: !156, atomGroup: 36, atomRank: 3)
!411 = !DILocation(line: 107, column: 9, scope: !156, atomGroup: 36, atomRank: 2)
!412 = !DILocation(line: 107, column: 7, scope: !156, atomGroup: 36, atomRank: 1)
!413 = !DILocation(line: 108, column: 19, scope: !156, atomGroup: 37, atomRank: 3)
!414 = !DILocation(line: 108, column: 9, scope: !156, atomGroup: 37, atomRank: 2)
!415 = !DILocation(line: 108, column: 7, scope: !156, atomGroup: 37, atomRank: 1)
!416 = !DILocation(line: 110, column: 43, scope: !156)
!417 = !DILocation(line: 110, column: 3, scope: !156)
!418 = !DILocation(line: 111, column: 50, scope: !156)
!419 = !DILocation(line: 111, column: 54, scope: !156)
!420 = !DILocation(line: 111, column: 3, scope: !156)
!421 = !DILocation(line: 112, column: 50, scope: !156)
!422 = !DILocation(line: 112, column: 54, scope: !156)
!423 = !DILocation(line: 112, column: 3, scope: !156)
!424 = !DILocation(line: 114, column: 50, scope: !156)
!425 = !DILocation(line: 114, column: 55, scope: !156)
!426 = !DILocation(line: 114, column: 3, scope: !156)
!427 = !DILocation(line: 115, column: 50, scope: !156)
!428 = !DILocation(line: 115, column: 55, scope: !156)
!429 = !DILocation(line: 115, column: 3, scope: !156)
!430 = !DILocation(line: 116, column: 66, scope: !156)
!431 = !DILocation(line: 116, column: 71, scope: !156)
!432 = !DILocation(line: 116, column: 3, scope: !156)
!433 = !DILocation(line: 118, column: 26, scope: !156, atomGroup: 38, atomRank: 3)
!434 = !DILocation(line: 118, column: 9, scope: !156, atomGroup: 38, atomRank: 2)
!435 = !DILocation(line: 118, column: 7, scope: !156, atomGroup: 38, atomRank: 1)
!436 = !DILocation(line: 119, column: 24, scope: !156, atomGroup: 39, atomRank: 3)
!437 = !DILocation(line: 119, column: 9, scope: !156, atomGroup: 39, atomRank: 2)
!438 = !DILocation(line: 119, column: 7, scope: !156, atomGroup: 39, atomRank: 1)
!439 = !DILocation(line: 120, column: 20, scope: !156, atomGroup: 40, atomRank: 3)
!440 = !DILocation(line: 120, column: 9, scope: !156, atomGroup: 40, atomRank: 2)
!441 = !DILocation(line: 120, column: 7, scope: !156, atomGroup: 40, atomRank: 1)
!442 = !DILocation(line: 122, column: 17, scope: !156, atomGroup: 41, atomRank: 3)
!443 = !DILocation(line: 122, column: 9, scope: !156, atomGroup: 41, atomRank: 2)
!444 = !DILocation(line: 122, column: 7, scope: !156, atomGroup: 41, atomRank: 1)
!445 = !DILocation(line: 123, column: 15, scope: !156, atomGroup: 42, atomRank: 3)
!446 = !DILocation(line: 123, column: 9, scope: !156, atomGroup: 42, atomRank: 2)
!447 = !DILocation(line: 123, column: 7, scope: !156, atomGroup: 42, atomRank: 1)
!448 = !DILocation(line: 124, column: 19, scope: !156, atomGroup: 43, atomRank: 3)
!449 = !DILocation(line: 124, column: 9, scope: !156, atomGroup: 43, atomRank: 2)
!450 = !DILocation(line: 124, column: 7, scope: !156, atomGroup: 43, atomRank: 1)
!451 = !DILocation(line: 126, column: 44, scope: !156)
!452 = !DILocation(line: 126, column: 3, scope: !156)
!453 = !DILocation(line: 127, column: 51, scope: !156)
!454 = !DILocation(line: 127, column: 55, scope: !156)
!455 = !DILocation(line: 127, column: 3, scope: !156)
!456 = !DILocation(line: 128, column: 51, scope: !156)
!457 = !DILocation(line: 128, column: 55, scope: !156)
!458 = !DILocation(line: 128, column: 3, scope: !156)
!459 = !DILocation(line: 129, column: 65, scope: !156)
!460 = !DILocation(line: 129, column: 69, scope: !156)
!461 = !DILocation(line: 129, column: 3, scope: !156)
!462 = !DILocation(line: 131, column: 51, scope: !156)
!463 = !DILocation(line: 131, column: 56, scope: !156)
!464 = !DILocation(line: 131, column: 3, scope: !156)
!465 = !DILocation(line: 132, column: 51, scope: !156)
!466 = !DILocation(line: 132, column: 56, scope: !156)
!467 = !DILocation(line: 132, column: 3, scope: !156)
!468 = !DILocation(line: 133, column: 67, scope: !156)
!469 = !DILocation(line: 133, column: 72, scope: !156)
!470 = !DILocation(line: 133, column: 3, scope: !156)
!471 = !DILocation(line: 135, column: 10, scope: !472, atomGroup: 44, atomRank: 1)
!472 = distinct !DILexicalBlock(scope: !156, file: !2, line: 135, column: 3)
!473 = !DILocation(line: 135, column: 8, scope: !472)
!474 = !DILocation(line: 135, column: 19, scope: !475)
!475 = distinct !DILexicalBlock(scope: !472, file: !2, line: 135, column: 3)
!476 = !DILocation(line: 135, column: 15, scope: !475)
!477 = !DILocation(line: 135, column: 3, scope: !472, atomGroup: 45, atomRank: 1)
!478 = !DILocation(line: 135, column: 3, scope: !472, atomGroup: 46, atomRank: 1)
!479 = !DILocation(line: 136, column: 54, scope: !480)
!480 = distinct !DILexicalBlock(scope: !475, file: !2, line: 135, column: 28)
!481 = !DILocation(line: 136, column: 50, scope: !480)
!482 = !DILocation(line: 136, column: 70, scope: !480)
!483 = !DILocation(line: 136, column: 66, scope: !480)
!484 = !DILocation(line: 136, column: 58, scope: !480)
!485 = !DILocation(line: 136, column: 5, scope: !480)
!486 = !DILocation(line: 138, column: 26, scope: !480)
!487 = !DILocation(line: 138, column: 22, scope: !480)
!488 = !DILocation(line: 138, column: 52, scope: !480)
!489 = !DILocation(line: 138, column: 48, scope: !480)
!490 = !DILocation(line: 138, column: 30, scope: !480)
!491 = !DILocation(line: 137, column: 5, scope: !480)
!492 = !DILocation(line: 139, column: 3, scope: !480, atomGroup: 48, atomRank: 1)
!493 = !DILocation(line: 135, column: 23, scope: !475)
!494 = !DILocation(line: 135, column: 23, scope: !475, atomGroup: 47, atomRank: 2)
!495 = !DILocation(line: 135, column: 23, scope: !475, atomGroup: 47, atomRank: 1)
!496 = !DILocation(line: 135, column: 3, scope: !475)
!497 = distinct !{!497, !498, !499, !500}
!498 = !DILocation(line: 135, column: 3, scope: !472)
!499 = !DILocation(line: 139, column: 3, scope: !472)
!500 = !{!"llvm.loop.mustprogress"}
!501 = !DILocation(line: 142, column: 1, scope: !156)
!502 = !DILocation(line: 141, column: 3, scope: !156, atomGroup: 50, atomRank: 1)
!503 = distinct !DISubprogram(name: "atoi", scope: !504, file: !504, line: 485, type: !505, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !108, retainedNodes: !509, keyInstructions: true)
!504 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!505 = !DISubroutineType(types: !506)
!506 = !{!125, !507}
!507 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !508, size: 64)
!508 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!509 = !{!510}
!510 = !DILocalVariable(name: "__nptr", arg: 1, scope: !503, file: !504, line: 485, type: !507)
!511 = !DILocation(line: 485, column: 26, scope: !503)
!512 = !DILocation(line: 487, column: 24, scope: !503)
!513 = !DILocation(line: 487, column: 16, scope: !503, atomGroup: 1, atomRank: 3)
!514 = !DILocation(line: 487, column: 10, scope: !503, atomGroup: 1, atomRank: 2)
!515 = !DILocation(line: 487, column: 3, scope: !503, atomGroup: 1, atomRank: 1)
!516 = !DISubprogram(name: "printf", scope: !517, file: !517, line: 370, type: !518, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!517 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!518 = !DISubroutineType(types: !519)
!519 = !{!125, !520, null}
!520 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !507)
!521 = distinct !DISubprogram(name: "atof", scope: !522, file: !522, line: 25, type: !523, scopeLine: 26, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !108, retainedNodes: !525, keyInstructions: true)
!522 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdlib-float.h", directory: "", checksumkind: CSK_MD5, checksum: "8efb8dc246a800b695ff1f1121d80fe8")
!523 = !DISubroutineType(types: !524)
!524 = !{!130, !507}
!525 = !{!526}
!526 = !DILocalVariable(name: "__nptr", arg: 1, scope: !521, file: !522, line: 25, type: !507)
!527 = !DILocation(line: 25, column: 26, scope: !521)
!528 = !DILocation(line: 27, column: 18, scope: !521)
!529 = !DILocation(line: 27, column: 10, scope: !521, atomGroup: 1, atomRank: 2)
!530 = !DILocation(line: 27, column: 3, scope: !521, atomGroup: 1, atomRank: 1)
!531 = !DISubprogram(name: "strtol", scope: !504, file: !504, line: 181, type: !532, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!532 = !DISubroutineType(types: !533)
!533 = !{!115, !520, !534, !125}
!534 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !131)
!535 = !DISubprogram(name: "strtod", scope: !504, file: !504, line: 122, type: !536, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!536 = !DISubroutineType(types: !537)
!537 = !{!130, !520, !534}
