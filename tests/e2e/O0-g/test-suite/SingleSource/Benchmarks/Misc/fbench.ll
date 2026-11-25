; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fbench.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fbench.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fbench.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@niter = dso_local global i32 1000, align 4, !dbg !0
@spectral_line = internal global [9 x double] zeroinitializer, align 16, !dbg !113
@clear_aperture = internal global double 0.000000e+00, align 8, !dbg !94
@current_surfaces = internal global i16 0, align 2, !dbg !89
@testcase = internal global [4 x [4 x double]] [[4 x double] [double 2.705000e+01, double 1.513700e+00, double 6.360000e+01, double 5.200000e-01], [4 x double] [double -1.668000e+01, double 1.000000e+00, double 0.000000e+00, double 1.380000e-01], [4 x double] [double -1.668000e+01, double 1.616400e+00, double 3.670000e+01, double 3.800000e-01], [4 x double] [double -7.810000e+01, double 1.000000e+00, double 0.000000e+00, double 0.000000e+00]], align 16, !dbg !137
@s = internal global [10 x [5 x double]] zeroinitializer, align 16, !dbg !118
@.str = private unnamed_addr constant [54 x i8] c"Ready to begin John Walker's floating point accuracy\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [58 x i8] c"and performance benchmark.  %d iterations will be made.\0A\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [56 x i8] c"\0AMeasured run time in seconds should be divided by %.f\0A\00", align 1, !dbg !16
@.str.3 = private unnamed_addr constant [60 x i8] c"to normalise for reporting results.  For archival results,\0A\00", align 1, !dbg !21
@.str.4 = private unnamed_addr constant [67 x i8] c"adjust iteration count so the benchmark runs about five minutes.\0A\0A\00", align 1, !dbg !26
@itercount = dso_local global i32 0, align 4, !dbg !134
@paraxial = internal global i16 0, align 2, !dbg !92
@object_distance = internal global double 0.000000e+00, align 8, !dbg !109
@od_sa = internal global [2 x [2 x double]] zeroinitializer, align 16, !dbg !124
@axis_slope_angle = internal global double 0.000000e+00, align 8, !dbg !111
@aberr_lspher = internal global double 0.000000e+00, align 8, !dbg !97
@aberr_osc = internal global double 0.000000e+00, align 8, !dbg !99
@aberr_lchrom = internal global double 0.000000e+00, align 8, !dbg !101
@max_lspher = internal global double 0.000000e+00, align 8, !dbg !103
@max_osc = internal global double 0.000000e+00, align 8, !dbg !105
@max_lchrom = internal global double 0.000000e+00, align 8, !dbg !107
@outarr = internal global [8 x [80 x i8]] zeroinitializer, align 16, !dbg !128
@.str.5 = private unnamed_addr constant [24 x i8] c"%15s   %21.11f  %14.11f\00", align 1, !dbg !31
@.str.6 = private unnamed_addr constant [13 x i8] c"Marginal ray\00", align 1, !dbg !36
@.str.7 = private unnamed_addr constant [13 x i8] c"Paraxial ray\00", align 1, !dbg !41
@.str.8 = private unnamed_addr constant [48 x i8] c"Longitudinal spherical aberration:      %16.11f\00", align 1, !dbg !43
@.str.9 = private unnamed_addr constant [48 x i8] c"    (Maximum permissible):              %16.11f\00", align 1, !dbg !48
@.str.10 = private unnamed_addr constant [48 x i8] c"Offense against sine condition (coma):  %16.11f\00", align 1, !dbg !50
@.str.11 = private unnamed_addr constant [48 x i8] c"Axial chromatic aberration:             %16.11f\00", align 1, !dbg !52
@refarr = internal global [8 x ptr] [ptr @.str.22, ptr @.str.23, ptr @.str.24, ptr @.str.25, ptr @.str.26, ptr @.str.27, ptr @.str.28, ptr @.str.25], align 16, !dbg !167
@.str.12 = private unnamed_addr constant [33 x i8] c"\0AError in results on line %d...\0A\00", align 1, !dbg !54
@.str.13 = private unnamed_addr constant [17 x i8] c"Expected:  \22%s\22\0A\00", align 1, !dbg !59
@.str.14 = private unnamed_addr constant [17 x i8] c"Received:  \22%s\22\0A\00", align 1, !dbg !64
@.str.15 = private unnamed_addr constant [13 x i8] c"(Errors)    \00", align 1, !dbg !66
@.str.16 = private unnamed_addr constant [3 x i8] c"%c\00", align 1, !dbg !68
@.str.17 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !73
@.str.18 = private unnamed_addr constant [48 x i8] c"\0A%d error%s in results.  This is VERY SERIOUS.\0A\00", align 1, !dbg !78
@.str.19 = private unnamed_addr constant [2 x i8] c"s\00", align 1, !dbg !80
@.str.20 = private unnamed_addr constant [1 x i8] zeroinitializer, align 1, !dbg !82
@.str.21 = private unnamed_addr constant [24 x i8] c"\0ANo errors in results.\0A\00", align 1, !dbg !87
@ray_height = internal global double 0.000000e+00, align 8, !dbg !142
@from_index = internal global double 0.000000e+00, align 8, !dbg !144
@radius_of_curvature = internal global double 0.000000e+00, align 8, !dbg !146
@to_index = internal global double 0.000000e+00, align 8, !dbg !148
@.str.22 = private unnamed_addr constant [56 x i8] c"   Marginal ray          47.09479120920   0.04178472683\00", align 1, !dbg !150
@.str.23 = private unnamed_addr constant [56 x i8] c"   Paraxial ray          47.08372160249   0.04177864821\00", align 1, !dbg !152
@.str.24 = private unnamed_addr constant [57 x i8] c"Longitudinal spherical aberration:        -0.01106960671\00", align 1, !dbg !154
@.str.25 = private unnamed_addr constant [57 x i8] c"    (Maximum permissible):                 0.05306749907\00", align 1, !dbg !159
@.str.26 = private unnamed_addr constant [57 x i8] c"Offense against sine condition (coma):     0.00008954761\00", align 1, !dbg !161
@.str.27 = private unnamed_addr constant [57 x i8] c"    (Maximum permissible):                 0.00250000000\00", align 1, !dbg !163
@.str.28 = private unnamed_addr constant [57 x i8] c"Axial chromatic aberration:                0.00448229032\00", align 1, !dbg !165

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !179 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !184, !DIExpression(), !185)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !186, !DIExpression(), !187)
    #dbg_declare(ptr %6, !188, !DIExpression(), !189)
    #dbg_declare(ptr %7, !190, !DIExpression(), !191)
    #dbg_declare(ptr %8, !192, !DIExpression(), !193)
    #dbg_declare(ptr %9, !194, !DIExpression(), !195)
    #dbg_declare(ptr %10, !196, !DIExpression(), !197)
    #dbg_declare(ptr %11, !198, !DIExpression(), !199)
  store double 7.621000e+03, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 8), align 8, !dbg !200
  store double f0x40BAD5F47AE147AE, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 16), align 16, !dbg !201
  store double f0x40B9A2D0E5604189, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 24), align 8, !dbg !202
  store double f0x40B707F1A9FBE76D, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 32), align 16, !dbg !203
  store double f0x40B4958E978D4FDF, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 40), align 8, !dbg !204
  store double f0x40B2FD5810624DD3, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 48), align 16, !dbg !205
  store double f0x40B0F47A1CAC0831, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 56), align 8, !dbg !206
  store double f0x40AF00FCED916873, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 64), align 16, !dbg !207
  store i32 1000000, ptr @niter, align 4, !dbg !208
  store double 4.000000e+00, ptr @clear_aperture, align 8, !dbg !209
  store i16 4, ptr @current_surfaces, align 2, !dbg !210
  store i32 0, ptr %6, align 4, !dbg !211
  br label %12, !dbg !213

12:                                               ; preds = %41, %2
  %13 = load i32, ptr %6, align 4, !dbg !214
  %14 = load i16, ptr @current_surfaces, align 2, !dbg !216
  %15 = sext i16 %14 to i32, !dbg !216
  %16 = icmp slt i32 %13, %15, !dbg !217
  br i1 %16, label %17, label %44, !dbg !218

17:                                               ; preds = %12
  store i32 0, ptr %7, align 4, !dbg !219
  br label %18, !dbg !221

18:                                               ; preds = %37, %17
  %19 = load i32, ptr %7, align 4, !dbg !222
  %20 = icmp slt i32 %19, 4, !dbg !224
  br i1 %20, label %21, label %40, !dbg !225

21:                                               ; preds = %18
  %22 = load i32, ptr %6, align 4, !dbg !226
  %23 = sext i32 %22 to i64, !dbg !227
  %24 = getelementptr inbounds [4 x [4 x double]], ptr @testcase, i64 0, i64 %23, !dbg !227
  %25 = load i32, ptr %7, align 4, !dbg !228
  %26 = sext i32 %25 to i64, !dbg !227
  %27 = getelementptr inbounds [4 x double], ptr %24, i64 0, i64 %26, !dbg !227
  %28 = load double, ptr %27, align 8, !dbg !227
  %29 = load i32, ptr %6, align 4, !dbg !229
  %30 = add nsw i32 %29, 1, !dbg !230
  %31 = sext i32 %30 to i64, !dbg !231
  %32 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %31, !dbg !231
  %33 = load i32, ptr %7, align 4, !dbg !232
  %34 = add nsw i32 %33, 1, !dbg !233
  %35 = sext i32 %34 to i64, !dbg !231
  %36 = getelementptr inbounds [5 x double], ptr %32, i64 0, i64 %35, !dbg !231
  store double %28, ptr %36, align 8, !dbg !234
  br label %37, !dbg !231

37:                                               ; preds = %21
  %38 = load i32, ptr %7, align 4, !dbg !235
  %39 = add nsw i32 %38, 1, !dbg !235
  store i32 %39, ptr %7, align 4, !dbg !235
  br label %18, !dbg !236, !llvm.loop !237

40:                                               ; preds = %18
  br label %41, !dbg !238

41:                                               ; preds = %40
  %42 = load i32, ptr %6, align 4, !dbg !240
  %43 = add nsw i32 %42, 1, !dbg !240
  store i32 %43, ptr %6, align 4, !dbg !240
  br label %12, !dbg !241, !llvm.loop !242

44:                                               ; preds = %12
  %45 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !244
  %46 = load i32, ptr @niter, align 4, !dbg !245
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %46), !dbg !246
  %48 = load i32, ptr @niter, align 4, !dbg !247
  %49 = sitofp i32 %48 to double, !dbg !247
  %50 = fdiv double %49, 1.000000e+03, !dbg !248
  %51 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %50), !dbg !249
  %52 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !250
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !251
  store i32 0, ptr @itercount, align 4, !dbg !252
  br label %54, !dbg !254

54:                                               ; preds = %111, %44
  %55 = load i32, ptr @itercount, align 4, !dbg !255
  %56 = load i32, ptr @niter, align 4, !dbg !257
  %57 = icmp slt i32 %55, %56, !dbg !258
  br i1 %57, label %58, label %114, !dbg !259

58:                                               ; preds = %54
  store i16 0, ptr @paraxial, align 2, !dbg !260
  br label %59, !dbg !263

59:                                               ; preds = %77, %58
  %60 = load i16, ptr @paraxial, align 2, !dbg !264
  %61 = sext i16 %60 to i32, !dbg !264
  %62 = icmp sle i32 %61, 1, !dbg !266
  br i1 %62, label %63, label %80, !dbg !267

63:                                               ; preds = %59
  %64 = load double, ptr @clear_aperture, align 8, !dbg !268
  %65 = fdiv double %64, 2.000000e+00, !dbg !270
  %66 = call i32 @trace_line(i32 noundef 4, double noundef %65), !dbg !271
  %67 = load double, ptr @object_distance, align 8, !dbg !272
  %68 = load i16, ptr @paraxial, align 2, !dbg !273
  %69 = sext i16 %68 to i64, !dbg !274
  %70 = getelementptr inbounds [2 x [2 x double]], ptr @od_sa, i64 0, i64 %69, !dbg !274
  %71 = getelementptr inbounds [2 x double], ptr %70, i64 0, i64 0, !dbg !274
  store double %67, ptr %71, align 16, !dbg !275
  %72 = load double, ptr @axis_slope_angle, align 8, !dbg !276
  %73 = load i16, ptr @paraxial, align 2, !dbg !277
  %74 = sext i16 %73 to i64, !dbg !278
  %75 = getelementptr inbounds [2 x [2 x double]], ptr @od_sa, i64 0, i64 %74, !dbg !278
  %76 = getelementptr inbounds [2 x double], ptr %75, i64 0, i64 1, !dbg !278
  store double %72, ptr %76, align 8, !dbg !279
  br label %77, !dbg !280

77:                                               ; preds = %63
  %78 = load i16, ptr @paraxial, align 2, !dbg !281
  %79 = add i16 %78, 1, !dbg !281
  store i16 %79, ptr @paraxial, align 2, !dbg !281
  br label %59, !dbg !282, !llvm.loop !283

80:                                               ; preds = %59
  store i16 0, ptr @paraxial, align 2, !dbg !285
  %81 = load double, ptr @clear_aperture, align 8, !dbg !286
  %82 = fdiv double %81, 2.000000e+00, !dbg !287
  %83 = call i32 @trace_line(i32 noundef 3, double noundef %82), !dbg !288
  %84 = load double, ptr @object_distance, align 8, !dbg !289
  store double %84, ptr %11, align 8, !dbg !290
  %85 = load double, ptr @clear_aperture, align 8, !dbg !291
  %86 = fdiv double %85, 2.000000e+00, !dbg !292
  %87 = call i32 @trace_line(i32 noundef 6, double noundef %86), !dbg !293
  %88 = load double, ptr @object_distance, align 8, !dbg !294
  store double %88, ptr %10, align 8, !dbg !295
  %89 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 16), align 16, !dbg !296
  %90 = load double, ptr @od_sa, align 16, !dbg !297
  %91 = fsub double %89, %90, !dbg !298
  store double %91, ptr @aberr_lspher, align 8, !dbg !299
  %92 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 16), align 16, !dbg !300
  %93 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 24), align 8, !dbg !301
  %94 = fmul double %92, %93, !dbg !302
  %95 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 8), align 8, !dbg !303
  %96 = call double @sin(double noundef %95) #5, !dbg !304
  %97 = load double, ptr @od_sa, align 16, !dbg !305
  %98 = fmul double %96, %97, !dbg !306
  %99 = fdiv double %94, %98, !dbg !307
  %100 = fsub double 1.000000e+00, %99, !dbg !308
  store double %100, ptr @aberr_osc, align 8, !dbg !309
  %101 = load double, ptr %10, align 8, !dbg !310
  %102 = load double, ptr %11, align 8, !dbg !311
  %103 = fsub double %101, %102, !dbg !312
  store double %103, ptr @aberr_lchrom, align 8, !dbg !313
  %104 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 8), align 8, !dbg !314
  %105 = call double @sin(double noundef %104) #5, !dbg !315
  store double %105, ptr @max_lspher, align 8, !dbg !316
  %106 = load double, ptr @max_lspher, align 8, !dbg !317
  %107 = load double, ptr @max_lspher, align 8, !dbg !318
  %108 = fmul double %106, %107, !dbg !319
  %109 = fdiv double 9.260000e-05, %108, !dbg !320
  store double %109, ptr @max_lspher, align 8, !dbg !321
  store double 2.500000e-03, ptr @max_osc, align 8, !dbg !322
  %110 = load double, ptr @max_lspher, align 8, !dbg !323
  store double %110, ptr @max_lchrom, align 8, !dbg !324
  br label %111, !dbg !325

111:                                              ; preds = %80
  %112 = load i32, ptr @itercount, align 4, !dbg !326
  %113 = add nsw i32 %112, 1, !dbg !326
  store i32 %113, ptr @itercount, align 4, !dbg !326
  br label %54, !dbg !327, !llvm.loop !328

114:                                              ; preds = %54
  %115 = load double, ptr @od_sa, align 16, !dbg !330
  %116 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 8), align 8, !dbg !331
  %117 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef @outarr, ptr noundef @.str.5, ptr noundef @.str.6, double noundef %115, double noundef %116) #5, !dbg !332
  %118 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 16), align 16, !dbg !333
  %119 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 24), align 8, !dbg !334
  %120 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 80), ptr noundef @.str.5, ptr noundef @.str.7, double noundef %118, double noundef %119) #5, !dbg !335
  %121 = load double, ptr @aberr_lspher, align 8, !dbg !336
  %122 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 160), ptr noundef @.str.8, double noundef %121) #5, !dbg !337
  %123 = load double, ptr @max_lspher, align 8, !dbg !338
  %124 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 240), ptr noundef @.str.9, double noundef %123) #5, !dbg !339
  %125 = load double, ptr @aberr_osc, align 8, !dbg !340
  %126 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 320), ptr noundef @.str.10, double noundef %125) #5, !dbg !341
  %127 = load double, ptr @max_osc, align 8, !dbg !342
  %128 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 400), ptr noundef @.str.9, double noundef %127) #5, !dbg !343
  %129 = load double, ptr @aberr_lchrom, align 8, !dbg !344
  %130 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 480), ptr noundef @.str.11, double noundef %129) #5, !dbg !345
  %131 = load double, ptr @max_lchrom, align 8, !dbg !346
  %132 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 560), ptr noundef @.str.9, double noundef %131) #5, !dbg !347
  store i32 0, ptr %9, align 4, !dbg !348
  store i32 0, ptr %6, align 4, !dbg !349
  br label %133, !dbg !351

133:                                              ; preds = %222, %114
  %134 = load i32, ptr %6, align 4, !dbg !352
  %135 = icmp slt i32 %134, 8, !dbg !354
  br i1 %135, label %136, label %225, !dbg !355

136:                                              ; preds = %133
  %137 = load i32, ptr %6, align 4, !dbg !356
  %138 = sext i32 %137 to i64, !dbg !359
  %139 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %138, !dbg !359
  %140 = getelementptr inbounds [80 x i8], ptr %139, i64 0, i64 0, !dbg !359
  %141 = load i32, ptr %6, align 4, !dbg !360
  %142 = sext i32 %141 to i64, !dbg !361
  %143 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %142, !dbg !361
  %144 = load ptr, ptr %143, align 8, !dbg !361
  %145 = call i32 @strcmp(ptr noundef %140, ptr noundef %144) #6, !dbg !362
  %146 = icmp ne i32 %145, 0, !dbg !363
  br i1 %146, label %147, label %221, !dbg !363

147:                                              ; preds = %136
  %148 = load i32, ptr %6, align 4, !dbg !364
  %149 = add nsw i32 %148, 1, !dbg !366
  %150 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %149), !dbg !367
  %151 = load i32, ptr %6, align 4, !dbg !368
  %152 = sext i32 %151 to i64, !dbg !369
  %153 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %152, !dbg !369
  %154 = load ptr, ptr %153, align 8, !dbg !369
  %155 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, ptr noundef %154), !dbg !370
  %156 = load i32, ptr %6, align 4, !dbg !371
  %157 = sext i32 %156 to i64, !dbg !372
  %158 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %157, !dbg !372
  %159 = getelementptr inbounds [80 x i8], ptr %158, i64 0, i64 0, !dbg !372
  %160 = call i32 (ptr, ...) @printf(ptr noundef @.str.14, ptr noundef %159), !dbg !373
  %161 = call i32 (ptr, ...) @printf(ptr noundef @.str.15), !dbg !374
  %162 = load i32, ptr %6, align 4, !dbg !375
  %163 = sext i32 %162 to i64, !dbg !376
  %164 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %163, !dbg !376
  %165 = load ptr, ptr %164, align 8, !dbg !376
  %166 = call i64 @strlen(ptr noundef %165) #6, !dbg !377
  %167 = trunc i64 %166 to i32, !dbg !377
  store i32 %167, ptr %8, align 4, !dbg !378
  store i32 0, ptr %7, align 4, !dbg !379
  br label %168, !dbg !381

168:                                              ; preds = %216, %147
  %169 = load i32, ptr %7, align 4, !dbg !382
  %170 = load i32, ptr %8, align 4, !dbg !384
  %171 = icmp slt i32 %169, %170, !dbg !385
  br i1 %171, label %172, label %219, !dbg !386

172:                                              ; preds = %168
  %173 = load i32, ptr %6, align 4, !dbg !387
  %174 = sext i32 %173 to i64, !dbg !389
  %175 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %174, !dbg !389
  %176 = load ptr, ptr %175, align 8, !dbg !389
  %177 = load i32, ptr %7, align 4, !dbg !390
  %178 = sext i32 %177 to i64, !dbg !389
  %179 = getelementptr inbounds i8, ptr %176, i64 %178, !dbg !389
  %180 = load i8, ptr %179, align 1, !dbg !389
  %181 = sext i8 %180 to i32, !dbg !389
  %182 = load i32, ptr %6, align 4, !dbg !391
  %183 = sext i32 %182 to i64, !dbg !392
  %184 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %183, !dbg !392
  %185 = load i32, ptr %7, align 4, !dbg !393
  %186 = sext i32 %185 to i64, !dbg !392
  %187 = getelementptr inbounds [80 x i8], ptr %184, i64 0, i64 %186, !dbg !392
  %188 = load i8, ptr %187, align 1, !dbg !392
  %189 = sext i8 %188 to i32, !dbg !392
  %190 = icmp eq i32 %181, %189, !dbg !394
  %191 = zext i1 %190 to i64, !dbg !389
  %192 = select i1 %190, i32 32, i32 94, !dbg !389
  %193 = call i32 (ptr, ...) @printf(ptr noundef @.str.16, i32 noundef %192), !dbg !395
  %194 = load i32, ptr %6, align 4, !dbg !396
  %195 = sext i32 %194 to i64, !dbg !398
  %196 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %195, !dbg !398
  %197 = load ptr, ptr %196, align 8, !dbg !398
  %198 = load i32, ptr %7, align 4, !dbg !399
  %199 = sext i32 %198 to i64, !dbg !398
  %200 = getelementptr inbounds i8, ptr %197, i64 %199, !dbg !398
  %201 = load i8, ptr %200, align 1, !dbg !398
  %202 = sext i8 %201 to i32, !dbg !398
  %203 = load i32, ptr %6, align 4, !dbg !400
  %204 = sext i32 %203 to i64, !dbg !401
  %205 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %204, !dbg !401
  %206 = load i32, ptr %7, align 4, !dbg !402
  %207 = sext i32 %206 to i64, !dbg !401
  %208 = getelementptr inbounds [80 x i8], ptr %205, i64 0, i64 %207, !dbg !401
  %209 = load i8, ptr %208, align 1, !dbg !401
  %210 = sext i8 %209 to i32, !dbg !401
  %211 = icmp ne i32 %202, %210, !dbg !403
  br i1 %211, label %212, label %215, !dbg !403

212:                                              ; preds = %172
  %213 = load i32, ptr %9, align 4, !dbg !404
  %214 = add nsw i32 %213, 1, !dbg !404
  store i32 %214, ptr %9, align 4, !dbg !404
  br label %215, !dbg !405

215:                                              ; preds = %212, %172
  br label %216, !dbg !406

216:                                              ; preds = %215
  %217 = load i32, ptr %7, align 4, !dbg !407
  %218 = add nsw i32 %217, 1, !dbg !407
  store i32 %218, ptr %7, align 4, !dbg !407
  br label %168, !dbg !408, !llvm.loop !409

219:                                              ; preds = %168
  %220 = call i32 (ptr, ...) @printf(ptr noundef @.str.17), !dbg !411
  br label %221, !dbg !412

221:                                              ; preds = %219, %136
  br label %222, !dbg !413

222:                                              ; preds = %221
  %223 = load i32, ptr %6, align 4, !dbg !414
  %224 = add nsw i32 %223, 1, !dbg !414
  store i32 %224, ptr %6, align 4, !dbg !414
  br label %133, !dbg !415, !llvm.loop !416

225:                                              ; preds = %133
  %226 = load i32, ptr %9, align 4, !dbg !418
  %227 = icmp sgt i32 %226, 0, !dbg !420
  br i1 %227, label %228, label %235, !dbg !420

228:                                              ; preds = %225
  %229 = load i32, ptr %9, align 4, !dbg !421
  %230 = load i32, ptr %9, align 4, !dbg !423
  %231 = icmp sgt i32 %230, 1, !dbg !424
  %232 = zext i1 %231 to i64, !dbg !423
  %233 = select i1 %231, ptr @.str.19, ptr @.str.20, !dbg !423
  %234 = call i32 (ptr, ...) @printf(ptr noundef @.str.18, i32 noundef %229, ptr noundef %233), !dbg !425
  br label %237, !dbg !426

235:                                              ; preds = %225
  %236 = call i32 (ptr, ...) @printf(ptr noundef @.str.21), !dbg !427
  br label %237

237:                                              ; preds = %235, %228
  ret i32 0, !dbg !428
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @trace_line(i32 noundef %0, double noundef %1) #0 !dbg !429 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !432, !DIExpression(), !433)
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %5, !434, !DIExpression(), !435)
    #dbg_declare(ptr %6, !436, !DIExpression(), !437)
  store double 0.000000e+00, ptr @object_distance, align 8, !dbg !438
  %7 = load double, ptr %5, align 8, !dbg !439
  store double %7, ptr @ray_height, align 8, !dbg !440
  store double 1.000000e+00, ptr @from_index, align 8, !dbg !441
  store i32 1, ptr %6, align 4, !dbg !442
  br label %8, !dbg !444

8:                                                ; preds = %66, %2
  %9 = load i32, ptr %6, align 4, !dbg !445
  %10 = load i16, ptr @current_surfaces, align 2, !dbg !447
  %11 = sext i16 %10 to i32, !dbg !447
  %12 = icmp sle i32 %9, %11, !dbg !448
  br i1 %12, label %13, label %69, !dbg !449

13:                                               ; preds = %8
  %14 = load i32, ptr %6, align 4, !dbg !450
  %15 = sext i32 %14 to i64, !dbg !452
  %16 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %15, !dbg !452
  %17 = getelementptr inbounds [5 x double], ptr %16, i64 0, i64 1, !dbg !452
  %18 = load double, ptr %17, align 8, !dbg !452
  store double %18, ptr @radius_of_curvature, align 8, !dbg !453
  %19 = load i32, ptr %6, align 4, !dbg !454
  %20 = sext i32 %19 to i64, !dbg !455
  %21 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %20, !dbg !455
  %22 = getelementptr inbounds [5 x double], ptr %21, i64 0, i64 2, !dbg !455
  %23 = load double, ptr %22, align 8, !dbg !455
  store double %23, ptr @to_index, align 8, !dbg !456
  %24 = load double, ptr @to_index, align 8, !dbg !457
  %25 = fcmp ogt double %24, 1.000000e+00, !dbg !459
  br i1 %25, label %26, label %51, !dbg !459

26:                                               ; preds = %13
  %27 = load double, ptr @to_index, align 8, !dbg !460
  %28 = load double, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 32), align 16, !dbg !461
  %29 = load i32, ptr %4, align 4, !dbg !462
  %30 = sext i32 %29 to i64, !dbg !463
  %31 = getelementptr inbounds [9 x double], ptr @spectral_line, i64 0, i64 %30, !dbg !463
  %32 = load double, ptr %31, align 8, !dbg !463
  %33 = fsub double %28, %32, !dbg !464
  %34 = load double, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 24), align 8, !dbg !465
  %35 = load double, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 48), align 16, !dbg !466
  %36 = fsub double %34, %35, !dbg !467
  %37 = fdiv double %33, %36, !dbg !468
  %38 = load i32, ptr %6, align 4, !dbg !469
  %39 = sext i32 %38 to i64, !dbg !470
  %40 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %39, !dbg !470
  %41 = getelementptr inbounds [5 x double], ptr %40, i64 0, i64 2, !dbg !470
  %42 = load double, ptr %41, align 8, !dbg !470
  %43 = fsub double %42, 1.000000e+00, !dbg !471
  %44 = load i32, ptr %6, align 4, !dbg !472
  %45 = sext i32 %44 to i64, !dbg !473
  %46 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %45, !dbg !473
  %47 = getelementptr inbounds [5 x double], ptr %46, i64 0, i64 3, !dbg !473
  %48 = load double, ptr %47, align 8, !dbg !473
  %49 = fdiv double %43, %48, !dbg !474
  %50 = call double @llvm.fmuladd.f64(double %37, double %49, double %27), !dbg !475
  store double %50, ptr @to_index, align 8, !dbg !476
  br label %51, !dbg !477

51:                                               ; preds = %26, %13
  call void @transit_surface(), !dbg !478
  %52 = load double, ptr @to_index, align 8, !dbg !479
  store double %52, ptr @from_index, align 8, !dbg !480
  %53 = load i32, ptr %6, align 4, !dbg !481
  %54 = load i16, ptr @current_surfaces, align 2, !dbg !483
  %55 = sext i16 %54 to i32, !dbg !483
  %56 = icmp slt i32 %53, %55, !dbg !484
  br i1 %56, label %57, label %65, !dbg !484

57:                                               ; preds = %51
  %58 = load double, ptr @object_distance, align 8, !dbg !485
  %59 = load i32, ptr %6, align 4, !dbg !486
  %60 = sext i32 %59 to i64, !dbg !487
  %61 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %60, !dbg !487
  %62 = getelementptr inbounds [5 x double], ptr %61, i64 0, i64 4, !dbg !487
  %63 = load double, ptr %62, align 8, !dbg !487
  %64 = fsub double %58, %63, !dbg !488
  store double %64, ptr @object_distance, align 8, !dbg !489
  br label %65, !dbg !490

65:                                               ; preds = %57, %51
  br label %66, !dbg !491

66:                                               ; preds = %65
  %67 = load i32, ptr %6, align 4, !dbg !492
  %68 = add nsw i32 %67, 1, !dbg !492
  store i32 %68, ptr %6, align 4, !dbg !492
  br label %8, !dbg !493, !llvm.loop !494

69:                                               ; preds = %8
  %70 = load i32, ptr %3, align 4, !dbg !496
  ret i32 %70, !dbg !496
}

; Function Attrs: nounwind
declare double @sin(double noundef) #2

; Function Attrs: nounwind
declare i32 @sprintf(ptr noundef, ptr noundef, ...) #2

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #3

; Function Attrs: nounwind willreturn memory(read)
declare i64 @strlen(ptr noundef) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #4

; Function Attrs: noinline nounwind uwtable
define internal void @transit_surface() #0 !dbg !497 {
  %1 = alloca double, align 8
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
    #dbg_declare(ptr %1, !500, !DIExpression(), !501)
    #dbg_declare(ptr %2, !502, !DIExpression(), !503)
    #dbg_declare(ptr %3, !504, !DIExpression(), !505)
    #dbg_declare(ptr %4, !506, !DIExpression(), !507)
    #dbg_declare(ptr %5, !508, !DIExpression(), !509)
    #dbg_declare(ptr %6, !510, !DIExpression(), !511)
  %7 = load i16, ptr @paraxial, align 2, !dbg !512
  %8 = icmp ne i16 %7, 0, !dbg !512
  br i1 %8, label %9, label %60, !dbg !512

9:                                                ; preds = %0
  %10 = load double, ptr @radius_of_curvature, align 8, !dbg !514
  %11 = fcmp une double %10, 0.000000e+00, !dbg !517
  br i1 %11, label %12, label %49, !dbg !517

12:                                               ; preds = %9
  %13 = load double, ptr @object_distance, align 8, !dbg !518
  %14 = fcmp oeq double %13, 0.000000e+00, !dbg !521
  br i1 %14, label %15, label %19, !dbg !521

15:                                               ; preds = %12
  store double 0.000000e+00, ptr @axis_slope_angle, align 8, !dbg !522
  %16 = load double, ptr @ray_height, align 8, !dbg !524
  %17 = load double, ptr @radius_of_curvature, align 8, !dbg !525
  %18 = fdiv double %16, %17, !dbg !526
  store double %18, ptr %3, align 8, !dbg !527
  br label %27, !dbg !528

19:                                               ; preds = %12
  %20 = load double, ptr @object_distance, align 8, !dbg !529
  %21 = load double, ptr @radius_of_curvature, align 8, !dbg !530
  %22 = fsub double %20, %21, !dbg !531
  %23 = load double, ptr @radius_of_curvature, align 8, !dbg !532
  %24 = fdiv double %22, %23, !dbg !533
  %25 = load double, ptr @axis_slope_angle, align 8, !dbg !534
  %26 = fmul double %24, %25, !dbg !535
  store double %26, ptr %3, align 8, !dbg !536
  br label %27

27:                                               ; preds = %19, %15
  %28 = load double, ptr @from_index, align 8, !dbg !537
  %29 = load double, ptr @to_index, align 8, !dbg !538
  %30 = fdiv double %28, %29, !dbg !539
  %31 = load double, ptr %3, align 8, !dbg !540
  %32 = fmul double %30, %31, !dbg !541
  store double %32, ptr %4, align 8, !dbg !542
  %33 = load double, ptr @axis_slope_angle, align 8, !dbg !543
  store double %33, ptr %5, align 8, !dbg !544
  %34 = load double, ptr @axis_slope_angle, align 8, !dbg !545
  %35 = load double, ptr %3, align 8, !dbg !546
  %36 = fadd double %34, %35, !dbg !547
  %37 = load double, ptr %4, align 8, !dbg !548
  %38 = fsub double %36, %37, !dbg !549
  store double %38, ptr @axis_slope_angle, align 8, !dbg !550
  %39 = load double, ptr @object_distance, align 8, !dbg !551
  %40 = fcmp une double %39, 0.000000e+00, !dbg !553
  br i1 %40, label %41, label %45, !dbg !553

41:                                               ; preds = %27
  %42 = load double, ptr @object_distance, align 8, !dbg !554
  %43 = load double, ptr %5, align 8, !dbg !555
  %44 = fmul double %42, %43, !dbg !556
  store double %44, ptr @ray_height, align 8, !dbg !557
  br label %45, !dbg !558

45:                                               ; preds = %41, %27
  %46 = load double, ptr @ray_height, align 8, !dbg !559
  %47 = load double, ptr @axis_slope_angle, align 8, !dbg !560
  %48 = fdiv double %46, %47, !dbg !561
  store double %48, ptr @object_distance, align 8, !dbg !562
  br label %139, !dbg !563

49:                                               ; preds = %9
  %50 = load double, ptr @object_distance, align 8, !dbg !564
  %51 = load double, ptr @to_index, align 8, !dbg !565
  %52 = load double, ptr @from_index, align 8, !dbg !566
  %53 = fdiv double %51, %52, !dbg !567
  %54 = fmul double %50, %53, !dbg !568
  store double %54, ptr @object_distance, align 8, !dbg !569
  %55 = load double, ptr @axis_slope_angle, align 8, !dbg !570
  %56 = load double, ptr @from_index, align 8, !dbg !571
  %57 = load double, ptr @to_index, align 8, !dbg !572
  %58 = fdiv double %56, %57, !dbg !573
  %59 = fmul double %55, %58, !dbg !574
  store double %59, ptr @axis_slope_angle, align 8, !dbg !575
  br label %139, !dbg !576

60:                                               ; preds = %0
  %61 = load double, ptr @radius_of_curvature, align 8, !dbg !577
  %62 = fcmp une double %61, 0.000000e+00, !dbg !579
  br i1 %62, label %63, label %116, !dbg !579

63:                                               ; preds = %60
  %64 = load double, ptr @object_distance, align 8, !dbg !580
  %65 = fcmp oeq double %64, 0.000000e+00, !dbg !583
  br i1 %65, label %66, label %70, !dbg !583

66:                                               ; preds = %63
  store double 0.000000e+00, ptr @axis_slope_angle, align 8, !dbg !584
  %67 = load double, ptr @ray_height, align 8, !dbg !586
  %68 = load double, ptr @radius_of_curvature, align 8, !dbg !587
  %69 = fdiv double %67, %68, !dbg !588
  store double %69, ptr %3, align 8, !dbg !589
  br label %79, !dbg !590

70:                                               ; preds = %63
  %71 = load double, ptr @object_distance, align 8, !dbg !591
  %72 = load double, ptr @radius_of_curvature, align 8, !dbg !593
  %73 = fsub double %71, %72, !dbg !594
  %74 = load double, ptr @radius_of_curvature, align 8, !dbg !595
  %75 = fdiv double %73, %74, !dbg !596
  %76 = load double, ptr @axis_slope_angle, align 8, !dbg !597
  %77 = call double @sin(double noundef %76) #5, !dbg !598
  %78 = fmul double %75, %77, !dbg !599
  store double %78, ptr %3, align 8, !dbg !600
  br label %79

79:                                               ; preds = %70, %66
  %80 = load double, ptr %3, align 8, !dbg !601
  %81 = call double @asin(double noundef %80) #5, !dbg !602
  store double %81, ptr %1, align 8, !dbg !603
  %82 = load double, ptr @from_index, align 8, !dbg !604
  %83 = load double, ptr @to_index, align 8, !dbg !605
  %84 = fdiv double %82, %83, !dbg !606
  %85 = load double, ptr %3, align 8, !dbg !607
  %86 = fmul double %84, %85, !dbg !608
  store double %86, ptr %4, align 8, !dbg !609
  %87 = load double, ptr @axis_slope_angle, align 8, !dbg !610
  store double %87, ptr %5, align 8, !dbg !611
  %88 = load double, ptr @axis_slope_angle, align 8, !dbg !612
  %89 = load double, ptr %1, align 8, !dbg !613
  %90 = fadd double %88, %89, !dbg !614
  %91 = load double, ptr %4, align 8, !dbg !615
  %92 = call double @asin(double noundef %91) #5, !dbg !616
  %93 = fsub double %90, %92, !dbg !617
  store double %93, ptr @axis_slope_angle, align 8, !dbg !618
  %94 = load double, ptr %5, align 8, !dbg !619
  %95 = load double, ptr %1, align 8, !dbg !620
  %96 = fadd double %94, %95, !dbg !621
  %97 = fdiv double %96, 2.000000e+00, !dbg !622
  %98 = call double @sin(double noundef %97) #5, !dbg !623
  store double %98, ptr %6, align 8, !dbg !624
  %99 = load double, ptr @radius_of_curvature, align 8, !dbg !625
  %100 = fmul double 2.000000e+00, %99, !dbg !626
  %101 = load double, ptr %6, align 8, !dbg !627
  %102 = fmul double %100, %101, !dbg !628
  %103 = load double, ptr %6, align 8, !dbg !629
  %104 = fmul double %102, %103, !dbg !630
  store double %104, ptr %6, align 8, !dbg !631
  %105 = load double, ptr @radius_of_curvature, align 8, !dbg !632
  %106 = load double, ptr %5, align 8, !dbg !633
  %107 = load double, ptr %1, align 8, !dbg !634
  %108 = fadd double %106, %107, !dbg !635
  %109 = call double @sin(double noundef %108) #5, !dbg !636
  %110 = fmul double %105, %109, !dbg !637
  %111 = load double, ptr @axis_slope_angle, align 8, !dbg !638
  %112 = call double @tan(double noundef %111) #5, !dbg !639
  %113 = fdiv double 1.000000e+00, %112, !dbg !639
  %114 = load double, ptr %6, align 8, !dbg !640
  %115 = call double @llvm.fmuladd.f64(double %110, double %113, double %114), !dbg !641
  store double %115, ptr @object_distance, align 8, !dbg !642
  br label %139, !dbg !643

116:                                              ; preds = %60
  %117 = load double, ptr @from_index, align 8, !dbg !644
  %118 = load double, ptr @to_index, align 8, !dbg !645
  %119 = fdiv double %117, %118, !dbg !646
  %120 = load double, ptr @axis_slope_angle, align 8, !dbg !647
  %121 = call double @sin(double noundef %120) #5, !dbg !648
  %122 = fmul double %119, %121, !dbg !649
  %123 = call double @asin(double noundef %122) #5, !dbg !650
  %124 = fneg double %123, !dbg !651
  store double %124, ptr %2, align 8, !dbg !652
  %125 = load double, ptr @object_distance, align 8, !dbg !653
  %126 = load double, ptr @to_index, align 8, !dbg !654
  %127 = load double, ptr %2, align 8, !dbg !655
  %128 = fneg double %127, !dbg !656
  %129 = call double @cos(double noundef %128) #5, !dbg !657
  %130 = fmul double %126, %129, !dbg !658
  %131 = load double, ptr @from_index, align 8, !dbg !659
  %132 = load double, ptr @axis_slope_angle, align 8, !dbg !660
  %133 = call double @cos(double noundef %132) #5, !dbg !661
  %134 = fmul double %131, %133, !dbg !662
  %135 = fdiv double %130, %134, !dbg !663
  %136 = fmul double %125, %135, !dbg !664
  store double %136, ptr @object_distance, align 8, !dbg !665
  %137 = load double, ptr %2, align 8, !dbg !666
  %138 = fneg double %137, !dbg !667
  store double %138, ptr @axis_slope_angle, align 8, !dbg !668
  br label %139, !dbg !669

139:                                              ; preds = %116, %79, %49, %45
  ret void, !dbg !669
}

; Function Attrs: nounwind
declare double @asin(double noundef) #2

; Function Attrs: nounwind
declare double @tan(double noundef) #2

; Function Attrs: nounwind
declare double @cos(double noundef) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!172, !173, !174, !175, !176, !177}
!llvm.ident = !{!178}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "niter", scope: !2, file: !3, line: 283, type: !136, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fbench.c", directory: ".", checksumkind: CSK_MD5, checksum: "c7976ca78cdb77bde13c8e89042f27e5")
!4 = !{!0, !5, !11, !16, !21, !26, !31, !36, !41, !43, !48, !50, !52, !54, !59, !64, !66, !68, !73, !78, !80, !82, !87, !89, !92, !94, !97, !99, !101, !103, !105, !107, !109, !111, !113, !118, !124, !128, !134, !137, !142, !144, !146, !148, !150, !152, !154, !159, !161, !163, !165, !167}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 714, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 432, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 54)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 715, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 464, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 58)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 718, type: !18, isLocal: true, isDefinition: true)
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 448, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 56)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !3, line: 719, type: !23, isLocal: true, isDefinition: true)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 480, elements: !24)
!24 = !{!25}
!25 = !DISubrange(count: 60)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !3, line: 720, type: !28, isLocal: true, isDefinition: true)
!28 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 536, elements: !29)
!29 = !{!30}
!30 = !DISubrange(count: 67)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(scope: null, file: !3, line: 772, type: !33, isLocal: true, isDefinition: true)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 192, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 24)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !3, line: 773, type: !38, isLocal: true, isDefinition: true)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 104, elements: !39)
!39 = !{!40}
!40 = !DISubrange(count: 13)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(scope: null, file: !3, line: 775, type: !38, isLocal: true, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !3, line: 777, type: !45, isLocal: true, isDefinition: true)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 384, elements: !46)
!46 = !{!47}
!47 = !DISubrange(count: 48)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(scope: null, file: !3, line: 780, type: !45, isLocal: true, isDefinition: true)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(scope: null, file: !3, line: 783, type: !45, isLocal: true, isDefinition: true)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(scope: null, file: !3, line: 789, type: !45, isLocal: true, isDefinition: true)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(scope: null, file: !3, line: 805, type: !56, isLocal: true, isDefinition: true)
!56 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 264, elements: !57)
!57 = !{!58}
!58 = !DISubrange(count: 33)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(scope: null, file: !3, line: 807, type: !61, isLocal: true, isDefinition: true)
!61 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 136, elements: !62)
!62 = !{!63}
!63 = !DISubrange(count: 17)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(scope: null, file: !3, line: 808, type: !61, isLocal: true, isDefinition: true)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(scope: null, file: !3, line: 809, type: !38, isLocal: true, isDefinition: true)
!68 = !DIGlobalVariableExpression(var: !69, expr: !DIExpression())
!69 = distinct !DIGlobalVariable(scope: null, file: !3, line: 812, type: !70, isLocal: true, isDefinition: true)
!70 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 24, elements: !71)
!71 = !{!72}
!72 = !DISubrange(count: 3)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(scope: null, file: !3, line: 816, type: !75, isLocal: true, isDefinition: true)
!75 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 16, elements: !76)
!76 = !{!77}
!77 = !DISubrange(count: 2)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(scope: null, file: !3, line: 823, type: !45, isLocal: true, isDefinition: true)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(scope: null, file: !3, line: 824, type: !75, isLocal: true, isDefinition: true)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(scope: null, file: !3, line: 824, type: !84, isLocal: true, isDefinition: true)
!84 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 8, elements: !85)
!85 = !{!86}
!86 = !DISubrange(count: 1)
!87 = !DIGlobalVariableExpression(var: !88, expr: !DIExpression())
!88 = distinct !DIGlobalVariable(scope: null, file: !3, line: 826, type: !33, isLocal: true, isDefinition: true)
!89 = !DIGlobalVariableExpression(var: !90, expr: !DIExpression())
!90 = distinct !DIGlobalVariable(name: "current_surfaces", scope: !2, file: !3, line: 248, type: !91, isLocal: true, isDefinition: true)
!91 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!92 = !DIGlobalVariableExpression(var: !93, expr: !DIExpression())
!93 = distinct !DIGlobalVariable(name: "paraxial", scope: !2, file: !3, line: 249, type: !91, isLocal: true, isDefinition: true)
!94 = !DIGlobalVariableExpression(var: !95, expr: !DIExpression())
!95 = distinct !DIGlobalVariable(name: "clear_aperture", scope: !2, file: !3, line: 251, type: !96, isLocal: true, isDefinition: true)
!96 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!97 = !DIGlobalVariableExpression(var: !98, expr: !DIExpression())
!98 = distinct !DIGlobalVariable(name: "aberr_lspher", scope: !2, file: !3, line: 253, type: !96, isLocal: true, isDefinition: true)
!99 = !DIGlobalVariableExpression(var: !100, expr: !DIExpression())
!100 = distinct !DIGlobalVariable(name: "aberr_osc", scope: !2, file: !3, line: 254, type: !96, isLocal: true, isDefinition: true)
!101 = !DIGlobalVariableExpression(var: !102, expr: !DIExpression())
!102 = distinct !DIGlobalVariable(name: "aberr_lchrom", scope: !2, file: !3, line: 255, type: !96, isLocal: true, isDefinition: true)
!103 = !DIGlobalVariableExpression(var: !104, expr: !DIExpression())
!104 = distinct !DIGlobalVariable(name: "max_lspher", scope: !2, file: !3, line: 257, type: !96, isLocal: true, isDefinition: true)
!105 = !DIGlobalVariableExpression(var: !106, expr: !DIExpression())
!106 = distinct !DIGlobalVariable(name: "max_osc", scope: !2, file: !3, line: 258, type: !96, isLocal: true, isDefinition: true)
!107 = !DIGlobalVariableExpression(var: !108, expr: !DIExpression())
!108 = distinct !DIGlobalVariable(name: "max_lchrom", scope: !2, file: !3, line: 259, type: !96, isLocal: true, isDefinition: true)
!109 = !DIGlobalVariableExpression(var: !110, expr: !DIExpression())
!110 = distinct !DIGlobalVariable(name: "object_distance", scope: !2, file: !3, line: 262, type: !96, isLocal: true, isDefinition: true)
!111 = !DIGlobalVariableExpression(var: !112, expr: !DIExpression())
!112 = distinct !DIGlobalVariable(name: "axis_slope_angle", scope: !2, file: !3, line: 264, type: !96, isLocal: true, isDefinition: true)
!113 = !DIGlobalVariableExpression(var: !114, expr: !DIExpression())
!114 = distinct !DIGlobalVariable(name: "spectral_line", scope: !2, file: !3, line: 268, type: !115, isLocal: true, isDefinition: true)
!115 = !DICompositeType(tag: DW_TAG_array_type, baseType: !96, size: 576, elements: !116)
!116 = !{!117}
!117 = !DISubrange(count: 9)
!118 = !DIGlobalVariableExpression(var: !119, expr: !DIExpression())
!119 = distinct !DIGlobalVariable(name: "s", scope: !2, file: !3, line: 269, type: !120, isLocal: true, isDefinition: true)
!120 = !DICompositeType(tag: DW_TAG_array_type, baseType: !96, size: 3200, elements: !121)
!121 = !{!122, !123}
!122 = !DISubrange(count: 10)
!123 = !DISubrange(count: 5)
!124 = !DIGlobalVariableExpression(var: !125, expr: !DIExpression())
!125 = distinct !DIGlobalVariable(name: "od_sa", scope: !2, file: !3, line: 270, type: !126, isLocal: true, isDefinition: true)
!126 = !DICompositeType(tag: DW_TAG_array_type, baseType: !96, size: 256, elements: !127)
!127 = !{!77, !77}
!128 = !DIGlobalVariableExpression(var: !129, expr: !DIExpression())
!129 = distinct !DIGlobalVariable(name: "outarr", scope: !2, file: !3, line: 272, type: !130, isLocal: true, isDefinition: true)
!130 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 5120, elements: !131)
!131 = !{!132, !133}
!132 = !DISubrange(count: 8)
!133 = !DISubrange(count: 80)
!134 = !DIGlobalVariableExpression(var: !135, expr: !DIExpression())
!135 = distinct !DIGlobalVariable(name: "itercount", scope: !2, file: !3, line: 274, type: !136, isLocal: false, isDefinition: true)
!136 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!137 = !DIGlobalVariableExpression(var: !138, expr: !DIExpression())
!138 = distinct !DIGlobalVariable(name: "testcase", scope: !2, file: !3, line: 304, type: !139, isLocal: true, isDefinition: true)
!139 = !DICompositeType(tag: DW_TAG_array_type, baseType: !96, size: 1024, elements: !140)
!140 = !{!141, !141}
!141 = !DISubrange(count: 4)
!142 = !DIGlobalVariableExpression(var: !143, expr: !DIExpression())
!143 = distinct !DIGlobalVariable(name: "ray_height", scope: !2, file: !3, line: 263, type: !96, isLocal: true, isDefinition: true)
!144 = !DIGlobalVariableExpression(var: !145, expr: !DIExpression())
!145 = distinct !DIGlobalVariable(name: "from_index", scope: !2, file: !3, line: 265, type: !96, isLocal: true, isDefinition: true)
!146 = !DIGlobalVariableExpression(var: !147, expr: !DIExpression())
!147 = distinct !DIGlobalVariable(name: "radius_of_curvature", scope: !2, file: !3, line: 261, type: !96, isLocal: true, isDefinition: true)
!148 = !DIGlobalVariableExpression(var: !149, expr: !DIExpression())
!149 = distinct !DIGlobalVariable(name: "to_index", scope: !2, file: !3, line: 266, type: !96, isLocal: true, isDefinition: true)
!150 = !DIGlobalVariableExpression(var: !151, expr: !DIExpression())
!151 = distinct !DIGlobalVariable(scope: null, file: !3, line: 289, type: !18, isLocal: true, isDefinition: true)
!152 = !DIGlobalVariableExpression(var: !153, expr: !DIExpression())
!153 = distinct !DIGlobalVariable(scope: null, file: !3, line: 290, type: !18, isLocal: true, isDefinition: true)
!154 = !DIGlobalVariableExpression(var: !155, expr: !DIExpression())
!155 = distinct !DIGlobalVariable(scope: null, file: !3, line: 291, type: !156, isLocal: true, isDefinition: true)
!156 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 456, elements: !157)
!157 = !{!158}
!158 = !DISubrange(count: 57)
!159 = !DIGlobalVariableExpression(var: !160, expr: !DIExpression())
!160 = distinct !DIGlobalVariable(scope: null, file: !3, line: 292, type: !156, isLocal: true, isDefinition: true)
!161 = !DIGlobalVariableExpression(var: !162, expr: !DIExpression())
!162 = distinct !DIGlobalVariable(scope: null, file: !3, line: 293, type: !156, isLocal: true, isDefinition: true)
!163 = !DIGlobalVariableExpression(var: !164, expr: !DIExpression())
!164 = distinct !DIGlobalVariable(scope: null, file: !3, line: 294, type: !156, isLocal: true, isDefinition: true)
!165 = !DIGlobalVariableExpression(var: !166, expr: !DIExpression())
!166 = distinct !DIGlobalVariable(scope: null, file: !3, line: 295, type: !156, isLocal: true, isDefinition: true)
!167 = !DIGlobalVariableExpression(var: !168, expr: !DIExpression())
!168 = distinct !DIGlobalVariable(name: "refarr", scope: !2, file: !3, line: 285, type: !169, isLocal: true, isDefinition: true)
!169 = !DICompositeType(tag: DW_TAG_array_type, baseType: !170, size: 512, elements: !171)
!170 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!171 = !{!132}
!172 = !{i32 7, !"Dwarf Version", i32 5}
!173 = !{i32 2, !"Debug Info Version", i32 3}
!174 = !{i32 8, !"PIC Level", i32 2}
!175 = !{i32 7, !"PIE Level", i32 2}
!176 = !{i32 7, !"uwtable", i32 2}
!177 = !{i32 7, !"frame-pointer", i32 2}
!178 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!179 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 679, type: !180, scopeLine: 682, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !183)
!180 = !DISubroutineType(types: !181)
!181 = !{!136, !136, !182}
!182 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !170, size: 64)
!183 = !{}
!184 = !DILocalVariable(name: "argc", arg: 1, scope: !179, file: !3, line: 680, type: !136)
!185 = !DILocation(line: 680, column: 5, scope: !179)
!186 = !DILocalVariable(name: "argv", arg: 2, scope: !179, file: !3, line: 681, type: !182)
!187 = !DILocation(line: 681, column: 7, scope: !179)
!188 = !DILocalVariable(name: "i", scope: !179, file: !3, line: 683, type: !136)
!189 = !DILocation(line: 683, column: 6, scope: !179)
!190 = !DILocalVariable(name: "j", scope: !179, file: !3, line: 683, type: !136)
!191 = !DILocation(line: 683, column: 9, scope: !179)
!192 = !DILocalVariable(name: "k", scope: !179, file: !3, line: 683, type: !136)
!193 = !DILocation(line: 683, column: 12, scope: !179)
!194 = !DILocalVariable(name: "errors", scope: !179, file: !3, line: 683, type: !136)
!195 = !DILocation(line: 683, column: 15, scope: !179)
!196 = !DILocalVariable(name: "od_fline", scope: !179, file: !3, line: 684, type: !96)
!197 = !DILocation(line: 684, column: 9, scope: !179)
!198 = !DILocalVariable(name: "od_cline", scope: !179, file: !3, line: 684, type: !96)
!199 = !DILocation(line: 684, column: 19, scope: !179)
!200 = !DILocation(line: 689, column: 19, scope: !179)
!201 = !DILocation(line: 690, column: 19, scope: !179)
!202 = !DILocation(line: 691, column: 19, scope: !179)
!203 = !DILocation(line: 692, column: 19, scope: !179)
!204 = !DILocation(line: 693, column: 19, scope: !179)
!205 = !DILocation(line: 694, column: 19, scope: !179)
!206 = !DILocation(line: 695, column: 26, scope: !179)
!207 = !DILocation(line: 696, column: 19, scope: !179)
!208 = !DILocation(line: 700, column: 9, scope: !179)
!209 = !DILocation(line: 704, column: 17, scope: !179)
!210 = !DILocation(line: 705, column: 19, scope: !179)
!211 = !DILocation(line: 706, column: 9, scope: !212)
!212 = distinct !DILexicalBlock(scope: !179, file: !3, line: 706, column: 2)
!213 = !DILocation(line: 706, column: 7, scope: !212)
!214 = !DILocation(line: 706, column: 14, scope: !215)
!215 = distinct !DILexicalBlock(scope: !212, file: !3, line: 706, column: 2)
!216 = !DILocation(line: 706, column: 18, scope: !215)
!217 = !DILocation(line: 706, column: 16, scope: !215)
!218 = !DILocation(line: 706, column: 2, scope: !212)
!219 = !DILocation(line: 707, column: 12, scope: !220)
!220 = distinct !DILexicalBlock(scope: !215, file: !3, line: 707, column: 5)
!221 = !DILocation(line: 707, column: 10, scope: !220)
!222 = !DILocation(line: 707, column: 17, scope: !223)
!223 = distinct !DILexicalBlock(scope: !220, file: !3, line: 707, column: 5)
!224 = !DILocation(line: 707, column: 19, scope: !223)
!225 = !DILocation(line: 707, column: 5, scope: !220)
!226 = !DILocation(line: 708, column: 35, scope: !223)
!227 = !DILocation(line: 708, column: 26, scope: !223)
!228 = !DILocation(line: 708, column: 38, scope: !223)
!229 = !DILocation(line: 708, column: 10, scope: !223)
!230 = !DILocation(line: 708, column: 12, scope: !223)
!231 = !DILocation(line: 708, column: 8, scope: !223)
!232 = !DILocation(line: 708, column: 17, scope: !223)
!233 = !DILocation(line: 708, column: 19, scope: !223)
!234 = !DILocation(line: 708, column: 24, scope: !223)
!235 = !DILocation(line: 707, column: 25, scope: !223)
!236 = !DILocation(line: 707, column: 5, scope: !223)
!237 = distinct !{!237, !225, !238, !239}
!238 = !DILocation(line: 708, column: 39, scope: !220)
!239 = !{!"llvm.loop.mustprogress"}
!240 = !DILocation(line: 706, column: 37, scope: !215)
!241 = !DILocation(line: 706, column: 2, scope: !215)
!242 = distinct !{!242, !218, !243, !239}
!243 = !DILocation(line: 708, column: 39, scope: !212)
!244 = !DILocation(line: 714, column: 9, scope: !179)
!245 = !DILocation(line: 716, column: 5, scope: !179)
!246 = !DILocation(line: 715, column: 9, scope: !179)
!247 = !DILocation(line: 718, column: 77, scope: !179)
!248 = !DILocation(line: 718, column: 83, scope: !179)
!249 = !DILocation(line: 718, column: 9, scope: !179)
!250 = !DILocation(line: 719, column: 9, scope: !179)
!251 = !DILocation(line: 720, column: 9, scope: !179)
!252 = !DILocation(line: 732, column: 17, scope: !253)
!253 = distinct !DILexicalBlock(scope: !179, file: !3, line: 732, column: 2)
!254 = !DILocation(line: 732, column: 7, scope: !253)
!255 = !DILocation(line: 732, column: 22, scope: !256)
!256 = distinct !DILexicalBlock(scope: !253, file: !3, line: 732, column: 2)
!257 = !DILocation(line: 732, column: 34, scope: !256)
!258 = !DILocation(line: 732, column: 32, scope: !256)
!259 = !DILocation(line: 732, column: 2, scope: !253)
!260 = !DILocation(line: 735, column: 19, scope: !261)
!261 = distinct !DILexicalBlock(scope: !262, file: !3, line: 735, column: 5)
!262 = distinct !DILexicalBlock(scope: !256, file: !3, line: 732, column: 54)
!263 = !DILocation(line: 735, column: 10, scope: !261)
!264 = !DILocation(line: 735, column: 24, scope: !265)
!265 = distinct !DILexicalBlock(scope: !261, file: !3, line: 735, column: 5)
!266 = !DILocation(line: 735, column: 33, scope: !265)
!267 = !DILocation(line: 735, column: 5, scope: !261)
!268 = !DILocation(line: 739, column: 22, scope: !269)
!269 = distinct !DILexicalBlock(scope: !265, file: !3, line: 735, column: 51)
!270 = !DILocation(line: 739, column: 37, scope: !269)
!271 = !DILocation(line: 739, column: 8, scope: !269)
!272 = !DILocation(line: 740, column: 29, scope: !269)
!273 = !DILocation(line: 740, column: 14, scope: !269)
!274 = !DILocation(line: 740, column: 8, scope: !269)
!275 = !DILocation(line: 740, column: 27, scope: !269)
!276 = !DILocation(line: 741, column: 29, scope: !269)
!277 = !DILocation(line: 741, column: 14, scope: !269)
!278 = !DILocation(line: 741, column: 8, scope: !269)
!279 = !DILocation(line: 741, column: 27, scope: !269)
!280 = !DILocation(line: 742, column: 5, scope: !269)
!281 = !DILocation(line: 735, column: 47, scope: !265)
!282 = !DILocation(line: 735, column: 5, scope: !265)
!283 = distinct !{!283, !267, !284, !239}
!284 = !DILocation(line: 742, column: 5, scope: !261)
!285 = !DILocation(line: 743, column: 14, scope: !262)
!286 = !DILocation(line: 747, column: 19, scope: !262)
!287 = !DILocation(line: 747, column: 34, scope: !262)
!288 = !DILocation(line: 747, column: 5, scope: !262)
!289 = !DILocation(line: 748, column: 16, scope: !262)
!290 = !DILocation(line: 748, column: 14, scope: !262)
!291 = !DILocation(line: 752, column: 19, scope: !262)
!292 = !DILocation(line: 752, column: 34, scope: !262)
!293 = !DILocation(line: 752, column: 5, scope: !262)
!294 = !DILocation(line: 753, column: 16, scope: !262)
!295 = !DILocation(line: 753, column: 14, scope: !262)
!296 = !DILocation(line: 755, column: 20, scope: !262)
!297 = !DILocation(line: 755, column: 34, scope: !262)
!298 = !DILocation(line: 755, column: 32, scope: !262)
!299 = !DILocation(line: 755, column: 18, scope: !262)
!300 = !DILocation(line: 756, column: 24, scope: !262)
!301 = !DILocation(line: 756, column: 38, scope: !262)
!302 = !DILocation(line: 756, column: 36, scope: !262)
!303 = !DILocation(line: 757, column: 13, scope: !262)
!304 = !DILocation(line: 757, column: 9, scope: !262)
!305 = !DILocation(line: 757, column: 28, scope: !262)
!306 = !DILocation(line: 757, column: 26, scope: !262)
!307 = !DILocation(line: 756, column: 51, scope: !262)
!308 = !DILocation(line: 756, column: 21, scope: !262)
!309 = !DILocation(line: 756, column: 15, scope: !262)
!310 = !DILocation(line: 758, column: 20, scope: !262)
!311 = !DILocation(line: 758, column: 31, scope: !262)
!312 = !DILocation(line: 758, column: 29, scope: !262)
!313 = !DILocation(line: 758, column: 18, scope: !262)
!314 = !DILocation(line: 759, column: 22, scope: !262)
!315 = !DILocation(line: 759, column: 18, scope: !262)
!316 = !DILocation(line: 759, column: 16, scope: !262)
!317 = !DILocation(line: 763, column: 31, scope: !262)
!318 = !DILocation(line: 763, column: 44, scope: !262)
!319 = !DILocation(line: 763, column: 42, scope: !262)
!320 = !DILocation(line: 763, column: 28, scope: !262)
!321 = !DILocation(line: 763, column: 16, scope: !262)
!322 = !DILocation(line: 764, column: 13, scope: !262)
!323 = !DILocation(line: 765, column: 18, scope: !262)
!324 = !DILocation(line: 765, column: 16, scope: !262)
!325 = !DILocation(line: 767, column: 2, scope: !262)
!326 = !DILocation(line: 732, column: 50, scope: !256)
!327 = !DILocation(line: 732, column: 2, scope: !256)
!328 = distinct !{!328, !259, !329, !239}
!329 = !DILocation(line: 767, column: 2, scope: !253)
!330 = !DILocation(line: 773, column: 28, scope: !179)
!331 = !DILocation(line: 773, column: 41, scope: !179)
!332 = !DILocation(line: 772, column: 9, scope: !179)
!333 = !DILocation(line: 775, column: 28, scope: !179)
!334 = !DILocation(line: 775, column: 41, scope: !179)
!335 = !DILocation(line: 774, column: 9, scope: !179)
!336 = !DILocation(line: 778, column: 5, scope: !179)
!337 = !DILocation(line: 776, column: 2, scope: !179)
!338 = !DILocation(line: 781, column: 5, scope: !179)
!339 = !DILocation(line: 779, column: 2, scope: !179)
!340 = !DILocation(line: 784, column: 5, scope: !179)
!341 = !DILocation(line: 782, column: 2, scope: !179)
!342 = !DILocation(line: 787, column: 5, scope: !179)
!343 = !DILocation(line: 785, column: 2, scope: !179)
!344 = !DILocation(line: 790, column: 5, scope: !179)
!345 = !DILocation(line: 788, column: 2, scope: !179)
!346 = !DILocation(line: 793, column: 5, scope: !179)
!347 = !DILocation(line: 791, column: 2, scope: !179)
!348 = !DILocation(line: 798, column: 9, scope: !179)
!349 = !DILocation(line: 799, column: 9, scope: !350)
!350 = distinct !DILexicalBlock(scope: !179, file: !3, line: 799, column: 2)
!351 = !DILocation(line: 799, column: 7, scope: !350)
!352 = !DILocation(line: 799, column: 14, scope: !353)
!353 = distinct !DILexicalBlock(scope: !350, file: !3, line: 799, column: 2)
!354 = !DILocation(line: 799, column: 16, scope: !353)
!355 = !DILocation(line: 799, column: 2, scope: !350)
!356 = !DILocation(line: 800, column: 23, scope: !357)
!357 = distinct !DILexicalBlock(scope: !358, file: !3, line: 800, column: 9)
!358 = distinct !DILexicalBlock(scope: !353, file: !3, line: 799, column: 26)
!359 = !DILocation(line: 800, column: 16, scope: !357)
!360 = !DILocation(line: 800, column: 34, scope: !357)
!361 = !DILocation(line: 800, column: 27, scope: !357)
!362 = !DILocation(line: 800, column: 9, scope: !357)
!363 = !DILocation(line: 800, column: 38, scope: !357)
!364 = !DILocation(line: 805, column: 60, scope: !365)
!365 = distinct !DILexicalBlock(scope: !357, file: !3, line: 800, column: 44)
!366 = !DILocation(line: 805, column: 62, scope: !365)
!367 = !DILocation(line: 805, column: 15, scope: !365)
!368 = !DILocation(line: 807, column: 52, scope: !365)
!369 = !DILocation(line: 807, column: 45, scope: !365)
!370 = !DILocation(line: 807, column: 15, scope: !365)
!371 = !DILocation(line: 808, column: 52, scope: !365)
!372 = !DILocation(line: 808, column: 45, scope: !365)
!373 = !DILocation(line: 808, column: 15, scope: !365)
!374 = !DILocation(line: 809, column: 15, scope: !365)
!375 = !DILocation(line: 810, column: 26, scope: !365)
!376 = !DILocation(line: 810, column: 19, scope: !365)
!377 = !DILocation(line: 810, column: 12, scope: !365)
!378 = !DILocation(line: 810, column: 10, scope: !365)
!379 = !DILocation(line: 811, column: 15, scope: !380)
!380 = distinct !DILexicalBlock(scope: !365, file: !3, line: 811, column: 8)
!381 = !DILocation(line: 811, column: 13, scope: !380)
!382 = !DILocation(line: 811, column: 20, scope: !383)
!383 = distinct !DILexicalBlock(scope: !380, file: !3, line: 811, column: 8)
!384 = !DILocation(line: 811, column: 24, scope: !383)
!385 = !DILocation(line: 811, column: 22, scope: !383)
!386 = !DILocation(line: 811, column: 8, scope: !380)
!387 = !DILocation(line: 812, column: 38, scope: !388)
!388 = distinct !DILexicalBlock(scope: !383, file: !3, line: 811, column: 32)
!389 = !DILocation(line: 812, column: 31, scope: !388)
!390 = !DILocation(line: 812, column: 41, scope: !388)
!391 = !DILocation(line: 812, column: 54, scope: !388)
!392 = !DILocation(line: 812, column: 47, scope: !388)
!393 = !DILocation(line: 812, column: 57, scope: !388)
!394 = !DILocation(line: 812, column: 44, scope: !388)
!395 = !DILocation(line: 812, column: 18, scope: !388)
!396 = !DILocation(line: 813, column: 15, scope: !397)
!397 = distinct !DILexicalBlock(scope: !388, file: !3, line: 813, column: 8)
!398 = !DILocation(line: 813, column: 8, scope: !397)
!399 = !DILocation(line: 813, column: 18, scope: !397)
!400 = !DILocation(line: 813, column: 31, scope: !397)
!401 = !DILocation(line: 813, column: 24, scope: !397)
!402 = !DILocation(line: 813, column: 34, scope: !397)
!403 = !DILocation(line: 813, column: 21, scope: !397)
!404 = !DILocation(line: 814, column: 13, scope: !397)
!405 = !DILocation(line: 814, column: 7, scope: !397)
!406 = !DILocation(line: 815, column: 8, scope: !388)
!407 = !DILocation(line: 811, column: 28, scope: !383)
!408 = !DILocation(line: 811, column: 8, scope: !383)
!409 = distinct !{!409, !386, !410, !239}
!410 = !DILocation(line: 815, column: 8, scope: !380)
!411 = !DILocation(line: 816, column: 15, scope: !365)
!412 = !DILocation(line: 817, column: 5, scope: !365)
!413 = !DILocation(line: 818, column: 2, scope: !358)
!414 = !DILocation(line: 799, column: 22, scope: !353)
!415 = !DILocation(line: 799, column: 2, scope: !353)
!416 = distinct !{!416, !355, !417, !239}
!417 = !DILocation(line: 818, column: 2, scope: !350)
!418 = !DILocation(line: 822, column: 6, scope: !419)
!419 = distinct !DILexicalBlock(scope: !179, file: !3, line: 822, column: 6)
!420 = !DILocation(line: 822, column: 13, scope: !419)
!421 = !DILocation(line: 824, column: 15, scope: !422)
!422 = distinct !DILexicalBlock(scope: !419, file: !3, line: 822, column: 18)
!423 = !DILocation(line: 824, column: 23, scope: !422)
!424 = !DILocation(line: 824, column: 30, scope: !422)
!425 = !DILocation(line: 823, column: 12, scope: !422)
!426 = !DILocation(line: 825, column: 2, scope: !422)
!427 = !DILocation(line: 826, column: 12, scope: !419)
!428 = !DILocation(line: 828, column: 2, scope: !179)
!429 = distinct !DISubprogram(name: "trace_line", scope: !3, file: !3, line: 651, type: !430, scopeLine: 654, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !183)
!430 = !DISubroutineType(types: !431)
!431 = !{!136, !136, !96}
!432 = !DILocalVariable(name: "line", arg: 1, scope: !429, file: !3, line: 652, type: !136)
!433 = !DILocation(line: 652, column: 5, scope: !429)
!434 = !DILocalVariable(name: "ray_h", arg: 2, scope: !429, file: !3, line: 653, type: !96)
!435 = !DILocation(line: 653, column: 8, scope: !429)
!436 = !DILocalVariable(name: "i", scope: !429, file: !3, line: 655, type: !136)
!437 = !DILocation(line: 655, column: 6, scope: !429)
!438 = !DILocation(line: 657, column: 18, scope: !429)
!439 = !DILocation(line: 658, column: 15, scope: !429)
!440 = !DILocation(line: 658, column: 13, scope: !429)
!441 = !DILocation(line: 659, column: 13, scope: !429)
!442 = !DILocation(line: 661, column: 9, scope: !443)
!443 = distinct !DILexicalBlock(scope: !429, file: !3, line: 661, column: 2)
!444 = !DILocation(line: 661, column: 7, scope: !443)
!445 = !DILocation(line: 661, column: 14, scope: !446)
!446 = distinct !DILexicalBlock(scope: !443, file: !3, line: 661, column: 2)
!447 = !DILocation(line: 661, column: 19, scope: !446)
!448 = !DILocation(line: 661, column: 16, scope: !446)
!449 = !DILocation(line: 661, column: 2, scope: !443)
!450 = !DILocation(line: 662, column: 29, scope: !451)
!451 = distinct !DILexicalBlock(scope: !446, file: !3, line: 661, column: 42)
!452 = !DILocation(line: 662, column: 27, scope: !451)
!453 = !DILocation(line: 662, column: 25, scope: !451)
!454 = !DILocation(line: 663, column: 18, scope: !451)
!455 = !DILocation(line: 663, column: 16, scope: !451)
!456 = !DILocation(line: 663, column: 14, scope: !451)
!457 = !DILocation(line: 664, column: 9, scope: !458)
!458 = distinct !DILexicalBlock(scope: !451, file: !3, line: 664, column: 9)
!459 = !DILocation(line: 664, column: 18, scope: !458)
!460 = !DILocation(line: 665, column: 19, scope: !458)
!461 = !DILocation(line: 665, column: 32, scope: !458)
!462 = !DILocation(line: 666, column: 18, scope: !458)
!463 = !DILocation(line: 666, column: 4, scope: !458)
!464 = !DILocation(line: 665, column: 49, scope: !458)
!465 = !DILocation(line: 667, column: 5, scope: !458)
!466 = !DILocation(line: 667, column: 24, scope: !458)
!467 = !DILocation(line: 667, column: 22, scope: !458)
!468 = !DILocation(line: 666, column: 25, scope: !458)
!469 = !DILocation(line: 667, column: 49, scope: !458)
!470 = !DILocation(line: 667, column: 47, scope: !458)
!471 = !DILocation(line: 667, column: 55, scope: !458)
!472 = !DILocation(line: 668, column: 6, scope: !458)
!473 = !DILocation(line: 668, column: 4, scope: !458)
!474 = !DILocation(line: 667, column: 62, scope: !458)
!475 = !DILocation(line: 665, column: 28, scope: !458)
!476 = !DILocation(line: 665, column: 17, scope: !458)
!477 = !DILocation(line: 665, column: 8, scope: !458)
!478 = !DILocation(line: 669, column: 5, scope: !451)
!479 = !DILocation(line: 670, column: 18, scope: !451)
!480 = !DILocation(line: 670, column: 16, scope: !451)
!481 = !DILocation(line: 671, column: 9, scope: !482)
!482 = distinct !DILexicalBlock(scope: !451, file: !3, line: 671, column: 9)
!483 = !DILocation(line: 671, column: 13, scope: !482)
!484 = !DILocation(line: 671, column: 11, scope: !482)
!485 = !DILocation(line: 672, column: 26, scope: !482)
!486 = !DILocation(line: 672, column: 46, scope: !482)
!487 = !DILocation(line: 672, column: 44, scope: !482)
!488 = !DILocation(line: 672, column: 42, scope: !482)
!489 = !DILocation(line: 672, column: 24, scope: !482)
!490 = !DILocation(line: 672, column: 8, scope: !482)
!491 = !DILocation(line: 673, column: 2, scope: !451)
!492 = !DILocation(line: 661, column: 38, scope: !446)
!493 = !DILocation(line: 661, column: 2, scope: !446)
!494 = distinct !{!494, !449, !495, !239}
!495 = !DILocation(line: 673, column: 2, scope: !443)
!496 = !DILocation(line: 674, column: 1, scope: !429)
!497 = distinct !DISubprogram(name: "transit_surface", scope: !3, file: !3, line: 586, type: !498, scopeLine: 586, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !183)
!498 = !DISubroutineType(types: !499)
!499 = !{null}
!500 = !DILocalVariable(name: "iang", scope: !497, file: !3, line: 587, type: !96)
!501 = !DILocation(line: 587, column: 9, scope: !497)
!502 = !DILocalVariable(name: "rang", scope: !497, file: !3, line: 588, type: !96)
!503 = !DILocation(line: 588, column: 9, scope: !497)
!504 = !DILocalVariable(name: "iang_sin", scope: !497, file: !3, line: 589, type: !96)
!505 = !DILocation(line: 589, column: 9, scope: !497)
!506 = !DILocalVariable(name: "rang_sin", scope: !497, file: !3, line: 590, type: !96)
!507 = !DILocation(line: 590, column: 9, scope: !497)
!508 = !DILocalVariable(name: "old_axis_slope_angle", scope: !497, file: !3, line: 591, type: !96)
!509 = !DILocation(line: 591, column: 9, scope: !497)
!510 = !DILocalVariable(name: "sagitta", scope: !497, file: !3, line: 591, type: !96)
!511 = !DILocation(line: 591, column: 31, scope: !497)
!512 = !DILocation(line: 593, column: 6, scope: !513)
!513 = distinct !DILexicalBlock(scope: !497, file: !3, line: 593, column: 6)
!514 = !DILocation(line: 594, column: 9, scope: !515)
!515 = distinct !DILexicalBlock(scope: !516, file: !3, line: 594, column: 9)
!516 = distinct !DILexicalBlock(scope: !513, file: !3, line: 593, column: 16)
!517 = !DILocation(line: 594, column: 29, scope: !515)
!518 = !DILocation(line: 595, column: 12, scope: !519)
!519 = distinct !DILexicalBlock(scope: !520, file: !3, line: 595, column: 12)
!520 = distinct !DILexicalBlock(scope: !515, file: !3, line: 594, column: 37)
!521 = !DILocation(line: 595, column: 28, scope: !519)
!522 = !DILocation(line: 596, column: 21, scope: !523)
!523 = distinct !DILexicalBlock(scope: !519, file: !3, line: 595, column: 36)
!524 = !DILocation(line: 597, column: 15, scope: !523)
!525 = !DILocation(line: 597, column: 28, scope: !523)
!526 = !DILocation(line: 597, column: 26, scope: !523)
!527 = !DILocation(line: 597, column: 13, scope: !523)
!528 = !DILocation(line: 598, column: 8, scope: !523)
!529 = !DILocation(line: 599, column: 17, scope: !519)
!530 = !DILocation(line: 600, column: 7, scope: !519)
!531 = !DILocation(line: 599, column: 33, scope: !519)
!532 = !DILocation(line: 600, column: 30, scope: !519)
!533 = !DILocation(line: 600, column: 28, scope: !519)
!534 = !DILocation(line: 601, column: 7, scope: !519)
!535 = !DILocation(line: 600, column: 51, scope: !519)
!536 = !DILocation(line: 599, column: 13, scope: !519)
!537 = !DILocation(line: 603, column: 20, scope: !520)
!538 = !DILocation(line: 603, column: 33, scope: !520)
!539 = !DILocation(line: 603, column: 31, scope: !520)
!540 = !DILocation(line: 604, column: 4, scope: !520)
!541 = !DILocation(line: 603, column: 43, scope: !520)
!542 = !DILocation(line: 603, column: 17, scope: !520)
!543 = !DILocation(line: 605, column: 31, scope: !520)
!544 = !DILocation(line: 605, column: 29, scope: !520)
!545 = !DILocation(line: 606, column: 27, scope: !520)
!546 = !DILocation(line: 607, column: 4, scope: !520)
!547 = !DILocation(line: 606, column: 44, scope: !520)
!548 = !DILocation(line: 607, column: 15, scope: !520)
!549 = !DILocation(line: 607, column: 13, scope: !520)
!550 = !DILocation(line: 606, column: 25, scope: !520)
!551 = !DILocation(line: 608, column: 12, scope: !552)
!552 = distinct !DILexicalBlock(scope: !520, file: !3, line: 608, column: 12)
!553 = !DILocation(line: 608, column: 28, scope: !552)
!554 = !DILocation(line: 609, column: 17, scope: !552)
!555 = !DILocation(line: 609, column: 35, scope: !552)
!556 = !DILocation(line: 609, column: 33, scope: !552)
!557 = !DILocation(line: 609, column: 15, scope: !552)
!558 = !DILocation(line: 609, column: 4, scope: !552)
!559 = !DILocation(line: 610, column: 26, scope: !520)
!560 = !DILocation(line: 610, column: 39, scope: !520)
!561 = !DILocation(line: 610, column: 37, scope: !520)
!562 = !DILocation(line: 610, column: 24, scope: !520)
!563 = !DILocation(line: 611, column: 8, scope: !520)
!564 = !DILocation(line: 613, column: 23, scope: !516)
!565 = !DILocation(line: 613, column: 42, scope: !516)
!566 = !DILocation(line: 613, column: 53, scope: !516)
!567 = !DILocation(line: 613, column: 51, scope: !516)
!568 = !DILocation(line: 613, column: 39, scope: !516)
!569 = !DILocation(line: 613, column: 21, scope: !516)
!570 = !DILocation(line: 614, column: 24, scope: !516)
!571 = !DILocation(line: 614, column: 44, scope: !516)
!572 = !DILocation(line: 614, column: 57, scope: !516)
!573 = !DILocation(line: 614, column: 55, scope: !516)
!574 = !DILocation(line: 614, column: 41, scope: !516)
!575 = !DILocation(line: 614, column: 22, scope: !516)
!576 = !DILocation(line: 615, column: 5, scope: !516)
!577 = !DILocation(line: 618, column: 6, scope: !578)
!578 = distinct !DILexicalBlock(scope: !497, file: !3, line: 618, column: 6)
!579 = !DILocation(line: 618, column: 26, scope: !578)
!580 = !DILocation(line: 619, column: 9, scope: !581)
!581 = distinct !DILexicalBlock(scope: !582, file: !3, line: 619, column: 9)
!582 = distinct !DILexicalBlock(scope: !578, file: !3, line: 618, column: 34)
!583 = !DILocation(line: 619, column: 25, scope: !581)
!584 = !DILocation(line: 620, column: 25, scope: !585)
!585 = distinct !DILexicalBlock(scope: !581, file: !3, line: 619, column: 33)
!586 = !DILocation(line: 621, column: 19, scope: !585)
!587 = !DILocation(line: 621, column: 32, scope: !585)
!588 = !DILocation(line: 621, column: 30, scope: !585)
!589 = !DILocation(line: 621, column: 17, scope: !585)
!590 = !DILocation(line: 622, column: 5, scope: !585)
!591 = !DILocation(line: 623, column: 21, scope: !592)
!592 = distinct !DILexicalBlock(scope: !581, file: !3, line: 622, column: 12)
!593 = !DILocation(line: 624, column: 4, scope: !592)
!594 = !DILocation(line: 623, column: 37, scope: !592)
!595 = !DILocation(line: 624, column: 27, scope: !592)
!596 = !DILocation(line: 624, column: 25, scope: !592)
!597 = !DILocation(line: 625, column: 8, scope: !592)
!598 = !DILocation(line: 625, column: 4, scope: !592)
!599 = !DILocation(line: 624, column: 48, scope: !592)
!600 = !DILocation(line: 623, column: 17, scope: !592)
!601 = !DILocation(line: 627, column: 17, scope: !582)
!602 = !DILocation(line: 627, column: 12, scope: !582)
!603 = !DILocation(line: 627, column: 10, scope: !582)
!604 = !DILocation(line: 628, column: 17, scope: !582)
!605 = !DILocation(line: 628, column: 30, scope: !582)
!606 = !DILocation(line: 628, column: 28, scope: !582)
!607 = !DILocation(line: 629, column: 8, scope: !582)
!608 = !DILocation(line: 628, column: 40, scope: !582)
!609 = !DILocation(line: 628, column: 14, scope: !582)
!610 = !DILocation(line: 630, column: 28, scope: !582)
!611 = !DILocation(line: 630, column: 26, scope: !582)
!612 = !DILocation(line: 631, column: 24, scope: !582)
!613 = !DILocation(line: 632, column: 8, scope: !582)
!614 = !DILocation(line: 631, column: 41, scope: !582)
!615 = !DILocation(line: 632, column: 20, scope: !582)
!616 = !DILocation(line: 632, column: 15, scope: !582)
!617 = !DILocation(line: 632, column: 13, scope: !582)
!618 = !DILocation(line: 631, column: 22, scope: !582)
!619 = !DILocation(line: 633, column: 20, scope: !582)
!620 = !DILocation(line: 633, column: 43, scope: !582)
!621 = !DILocation(line: 633, column: 41, scope: !582)
!622 = !DILocation(line: 633, column: 49, scope: !582)
!623 = !DILocation(line: 633, column: 15, scope: !582)
!624 = !DILocation(line: 633, column: 13, scope: !582)
!625 = !DILocation(line: 634, column: 21, scope: !582)
!626 = !DILocation(line: 634, column: 19, scope: !582)
!627 = !DILocation(line: 634, column: 41, scope: !582)
!628 = !DILocation(line: 634, column: 40, scope: !582)
!629 = !DILocation(line: 634, column: 49, scope: !582)
!630 = !DILocation(line: 634, column: 48, scope: !582)
!631 = !DILocation(line: 634, column: 13, scope: !582)
!632 = !DILocation(line: 635, column: 25, scope: !582)
!633 = !DILocation(line: 636, column: 8, scope: !582)
!634 = !DILocation(line: 636, column: 31, scope: !582)
!635 = !DILocation(line: 636, column: 29, scope: !582)
!636 = !DILocation(line: 635, column: 47, scope: !582)
!637 = !DILocation(line: 635, column: 45, scope: !582)
!638 = !DILocation(line: 637, column: 12, scope: !582)
!639 = !DILocation(line: 637, column: 8, scope: !582)
!640 = !DILocation(line: 637, column: 33, scope: !582)
!641 = !DILocation(line: 637, column: 31, scope: !582)
!642 = !DILocation(line: 635, column: 21, scope: !582)
!643 = !DILocation(line: 638, column: 5, scope: !582)
!644 = !DILocation(line: 641, column: 16, scope: !497)
!645 = !DILocation(line: 641, column: 29, scope: !497)
!646 = !DILocation(line: 641, column: 27, scope: !497)
!647 = !DILocation(line: 642, column: 9, scope: !497)
!648 = !DILocation(line: 642, column: 5, scope: !497)
!649 = !DILocation(line: 641, column: 39, scope: !497)
!650 = !DILocation(line: 641, column: 10, scope: !497)
!651 = !DILocation(line: 641, column: 9, scope: !497)
!652 = !DILocation(line: 641, column: 7, scope: !497)
!653 = !DILocation(line: 643, column: 20, scope: !497)
!654 = !DILocation(line: 643, column: 40, scope: !497)
!655 = !DILocation(line: 644, column: 10, scope: !497)
!656 = !DILocation(line: 644, column: 9, scope: !497)
!657 = !DILocation(line: 644, column: 5, scope: !497)
!658 = !DILocation(line: 643, column: 49, scope: !497)
!659 = !DILocation(line: 644, column: 20, scope: !497)
!660 = !DILocation(line: 645, column: 9, scope: !497)
!661 = !DILocation(line: 645, column: 5, scope: !497)
!662 = !DILocation(line: 644, column: 31, scope: !497)
!663 = !DILocation(line: 644, column: 17, scope: !497)
!664 = !DILocation(line: 643, column: 36, scope: !497)
!665 = !DILocation(line: 643, column: 18, scope: !497)
!666 = !DILocation(line: 646, column: 22, scope: !497)
!667 = !DILocation(line: 646, column: 21, scope: !497)
!668 = !DILocation(line: 646, column: 19, scope: !497)
!669 = !DILocation(line: 647, column: 1, scope: !497)
